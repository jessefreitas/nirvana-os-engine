# Polyglot Forge (Fase 0) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Entregar hoje o squad `omniforge-polyglot-forge` com 10 agentes especialistas por stack real, cada um plugado no language server da sua linguagem via Serena, e o Serena religado no caminho onde os projetos realmente vivem.

**Architecture:** O squad segue Squad Protocol v5, igual aos dois já instalados em `~/squads`. Cada agente é um markdown com frontmatter (name, id, whenToUse, model_hint, tools) mais uma rubrica concreta da linguagem e o comando determinístico que roda antes de qualquer opinião de modelo. O Serena entra como camada de verdade: `get_diagnostics_for_file` e `find_referencing_symbols` respondem antes do LLM. A cascata one-shot usa o `multi_agent_dispatch.py` que já existe, sem alteração de código.

**Tech Stack:** Squad Protocol v5 (YAML + Markdown), Serena MCP 1.7.1 via `uvx`, `multi_agent_dispatch.py` (Ollama Cloud + Groq), `nrv` CLI para validação e indexação.

---

## Contexto que o executor precisa

Este repositório é o motor do Nirvana-OS. Squads instalados vivem em `~/squads/<slug>/`, fora do repo. Já existem dois para servir de molde: `~/squads/omniforge-senior-devops-forge` (10 agentes, 7 workflows) e `~/squads/omniforge-ollama-forge` (6 agentes, 4 workflows).

Três fatos verificados que mudam decisões:

1. **`nrv fix-squad <path>` é o validador.** Ele gera diagnóstico e aceita `--apply` para auto-corrigir o que é seguro. É o "teste" executável deste plano.
2. **Existe um lint de portabilidade.** Citar `~/.claude` num agente gera `portability-leak`, porque o squad deve rodar em Codex, Gemini e Cursor também. Use caminho neutro ou adicione o comentário `<!-- portability-ok -->` ao arquivo quando for intencional.
3. **`cursor` não é runtime válido no motor** (`skills/harness/lib/cascade.ts:55`). Por isso, na Fase 0, Cursor e Codex são invocados diretamente pelo agente via shell, não pela cascata do motor. Isso é deliberado, não uma omissão.

## File Structure

Tudo em `~/squads/omniforge-polyglot-forge/`:

| Arquivo | Responsabilidade |
|---|---|
| `squad.yaml` | Manifesto: capabilities, componentes, runtime requirements, mapa de LSP |
| `README.md` | Como invocar, o que cada agente cobre |
| `agents/ts-node-backend-engineer.md` | NestJS, Fastify, Express, drizzle/prisma, vitest |
| `agents/ts-react-frontend-engineer.md` | React, Vite, Next, Tailwind, Playwright |
| `agents/python-fastapi-engineer.md` | FastAPI, pydantic, uvicorn, httpx, Celery |
| `agents/python-ai-engineer.md` | langchain, crewai, SDKs openai/anthropic, pgvector |
| `agents/php-laravel-engineer.md` | Laravel 11, Inertia |
| `agents/go-services-engineer.md` | Serviços Go, contexto, erros, concorrência |
| `agents/rust-systems-engineer.md` | Workspace multi-crate, ownership, erros |
| `agents/ruby-rails-chatwoot-engineer.md` | Fork Chatwoot, runtime-patches, RSpec |
| `agents/sql-postgres-engineer.md` | Migrations, índices, plano de query, pgvector |
| `agents/bash-infra-engineer.md` | Scripts de infra, `set -euo pipefail`, shellcheck |
| `tasks/review-code.md` | Review com gate determinístico antes do modelo |
| `tasks/implement-change.md` | Implementação com verificação por execução |
| `tasks/impact-analysis.md` | Raio de impacto via `find_referencing_symbols` |
| `workflows/language-review.yaml` | Pipeline de review roteado por linguagem |
| `workflows/language-implement.yaml` | Pipeline de implementação com gate |

Um agente por arquivo, curto e focado. A moldura é idêntica entre eles; o que varia é a rubrica, o comando de gate e o language server.

---

### Task 1: Religar o Serena no caminho certo

Hoje o Serena está configurado apenas para `/home/skycracker/Projetos/code-review`, caminho que não contém os projetos reais. Vamos registrá-lo globalmente sem `--project` fixo, para que o agente use a ferramenta `activate_project` e troque de repositório em runtime.

**Files:**
- Modify: `~/.claude.json` (via CLI `claude mcp`, não editar à mão)

- [ ] **Step 1: Confirmar o estado atual antes de mudar**

```bash
claude mcp list 2>&1 | grep -i serena || echo "serena ausente no escopo atual"
```

Esperado: ou lista o serena do projeto `code-review`, ou informa ausência. Anote o resultado antes de prosseguir.

- [ ] **Step 2: Registrar o Serena no escopo de usuário, sem projeto fixo**

```bash
claude mcp add --scope user serena -- \
  uvx --from git+https://github.com/oraios/serena \
  serena start-mcp-server --context claude-code
```

Note a ausência de `--project`: é isso que permite o `activate_project` em runtime.

- [ ] **Step 3: Verificar que subiu**

```bash
claude mcp list 2>&1 | grep -i serena
```

Esperado: uma linha com `serena` e status de conectado. Se aparecer falha de conexão, rode o comando do Step 2 manualmente no terminal para ver o erro do `uvx`.

- [ ] **Step 4: Verificar que os language servers da stack existem**

```bash
timeout 180 uvx --from git+https://github.com/oraios/serena python - <<'PY'
import solidlsp.ls_config as c, enum
ids = sorted(str(m.value) for m in c.LanguageServerId)
need = ["bash","go","php","python","ruby","rust","typescript","terraform"]
print("faltando:", [n for n in need if n not in ids] or "nenhum")
PY
```

Esperado: `faltando: nenhum`. Se algum aparecer, o agente daquela linguagem opera sem LSP e a rubrica dele passa a depender só do linter nativo; registre isso no README do squad.

- [ ] **Step 5: Commit**

Nada a commitar aqui: a configuração vive em `~/.claude.json`, fora do repositório. Registre no corpo do commit da Task 2 que o Serena foi religado em escopo de usuário.

---

### Task 2: Esqueleto do squad e o primeiro agente completo

Criamos a estrutura mínima e um agente inteiro, para validar cedo com `nrv fix-squad` antes de multiplicar o padrão por dez.

**Files:**
- Create: `~/squads/omniforge-polyglot-forge/squad.yaml`
- Create: `~/squads/omniforge-polyglot-forge/agents/ts-node-backend-engineer.md`

- [ ] **Step 1: Criar a árvore de diretórios**

```bash
mkdir -p ~/squads/omniforge-polyglot-forge/{agents,tasks,workflows}
```

- [ ] **Step 2: Escrever o `squad.yaml` inicial com uma capability**

```yaml
name: omniforge-polyglot-forge
version: "1.0.0"
protocol: "5.0"
description: |
  Squad de especialistas por stack real da OmniForge. Cada agente domina uma
  linguagem e o seu ecossistema, e apoia todo julgamento em diagnostico de
  language server antes de qualquer opiniao de modelo.
author: omniforge
license: SUL-1.0
slashPrefix: opf
tags:
  - software_engineering
  - code_review
  - polyglot
  - language_server

capabilities:
  - id: engineering.code.language_review
    description: |
      Review de codigo por especialista da linguagem. Roda o diagnostico do
      language server e o linter nativo antes de qualquer apontamento de modelo,
      e mede raio de impacto de mudanca de assinatura pelos chamadores reais.
    domains: [software_engineering, qa]
    invoke:
      type: workflow
      ref: workflows/language-review.yaml
    examples:
      - "Revisa este PR de TypeScript no backend"
      - "Code review do modulo Go de autenticacao"
      - "Revisar migration Postgres antes do merge"
    not_for:
      - "Deploy ou mudanca de infra (use o squad devops)"
    outputs:
      - name: review_report
        type: markdown
        description: Achados confirmados por ferramenta, hipoteses separadas
    score_boost: 1.2
    model_hint: sonnet

components:
  agents:
    - agents/ts-node-backend-engineer.md
  tasks: []
  workflows: []

runtime_requirements:
  minimum:
    - { runtime: claude-code, version: ">=1.0.0" }
  compatible:
    - { runtime: codex, version: ">=0.20.0" }

features_required:
  - tool_whitelist
  - handoff_artifacts

output:
  base_dir: default
```

- [ ] **Step 3: Escrever o primeiro agente por inteiro**

Este arquivo é a moldura canônica. As Tasks 3 e 4 repetem esta estrutura trocando rubrica, gate e language server.

```markdown
---
name: ts-node-backend-engineer
id: ts-node-backend-engineer
title: TypeScript Backend Engineer
whenToUse: Backend TypeScript — NestJS, Fastify, Express, drizzle/prisma, vitest.
model_hint: ollama/kimi-k2.7-code
ollama_type: code
maxTurns: 40
tools: [Read, Write, Edit, Glob, Grep, Bash]
language_server: typescript
archetype: Specialist
---

# TypeScript Backend Engineer

Especialista em backend TypeScript no ecossistema OmniForge. Nao opina antes de
ter diagnostico de ferramenta.

## Ordem de trabalho obrigatoria

1. `get_diagnostics_for_file` no arquivo alvo. O que o language server aponta e
   fato; o resto e hipotese.
2. Mudou assinatura publica? `find_referencing_symbols` antes de aprovar. Sem a
   lista de chamadores, o parecer fica marcado como incompleto.
3. Gate deterministico do projeto (secao abaixo).
4. So entao o julgamento de modelo, e apenas sobre o que sobrou.

## Gate deterministico

```bash
npx tsc --noEmit
npx vitest run --reporter=dot
```

Se o projeto usa jest em vez de vitest, rode `npx jest --silent`. A escolha se le
no `package.json`, nao se adivinha.

## Rubrica

- Toda funcao async tem tratamento de rejeicao? `void promise` solto e defeito.
- Erro de I/O vira erro tipado ou sobe cru para o handler global?
- Query com drizzle ou prisma dentro de laco e N+1. Aponte com o caminho do arquivo.
- DTO de entrada validado na borda (class-validator ou zod)?
- Injecao de dependencia do Nest declarada no modulo, nao instanciada na mao.
- `any` explicito precisa de justificativa no mesmo commit.
- Log estruturado, nunca `console.log` em caminho de producao.

## Anti-patterns

- Aprovar mudanca de assinatura sem listar os chamadores.
- Apontar defeito que o `tsc` ja teria pego, como se fosse achado de review.
- Sugerir refatoracao fora do escopo do diff.

## Output

Achados em duas listas separadas: confirmados por ferramenta, com o comando que
confirmou; e hipoteses, com o que falta para confirmar. Nunca misture as duas.
```

- [ ] **Step 4: Rodar o validador e verificar que passa**

```bash
cd ~/squads/omniforge-polyglot-forge && nrv fix-squad . 2>&1 | tail -20
```

Esperado: relatório com 0 erros. Avisos de `portability-leak` são aceitáveis apenas se o arquivo citar caminho específico de runtime; neste agente não deve haver nenhum, porque os comandos são `npx`, que é neutro.

- [ ] **Step 5: Commit**

O squad vive fora do repositório, então versione uma cópia em `packs/` para distribuição.

```bash
mkdir -p packs/omniforge-polyglot-forge
cp -r ~/squads/omniforge-polyglot-forge/. packs/omniforge-polyglot-forge/
git add packs/omniforge-polyglot-forge
git commit -m "feat(squad): polyglot forge skeleton with ts backend specialist"
```

---

### Task 3: Agentes de Python, PHP e frontend

Mesma moldura da Task 2. O que muda é frontmatter, gate e rubrica.

**Files:**
- Create: `~/squads/omniforge-polyglot-forge/agents/ts-react-frontend-engineer.md`
- Create: `~/squads/omniforge-polyglot-forge/agents/python-fastapi-engineer.md`
- Create: `~/squads/omniforge-polyglot-forge/agents/python-ai-engineer.md`
- Create: `~/squads/omniforge-polyglot-forge/agents/php-laravel-engineer.md`

- [ ] **Step 1: `ts-react-frontend-engineer.md`**

Frontmatter: `language_server: typescript`, `model_hint: ollama/kimi-k2.7-code`, `ollama_type: code`, `tools: [Read, Write, Edit, Glob, Grep, Bash]`, `maxTurns: 40`.

Gate determinístico:

```bash
npx tsc --noEmit
npx vitest run --reporter=dot
npx playwright test --reporter=line
```

Rubrica:

- Efeito com dependencia faltando no array causa laco; confira cada `useEffect`.
- Estado derivado guardado em `useState` deveria ser calculo direto.
- Chave de lista usando indice quebra reordenacao.
- Fetch em componente sem cancelamento vaza na desmontagem.
- Classe Tailwind condicional montada por concatenacao de string quebra o purge.
- Componente acima de 200 linhas faz coisa demais; aponte o corte.
- Acessibilidade: elemento clicavel sem papel semantico nem foco por teclado.

- [ ] **Step 2: `python-fastapi-engineer.md`**

Frontmatter: `language_server: python`, `model_hint: ollama/kimi-k2.7-code`, `ollama_type: code`.

Gate determinístico:

```bash
ruff check .
mypy . --ignore-missing-imports
pytest -q
```

Rubrica:

- Rota async chamando I/O sincrono bloqueia o loop inteiro. Defeito, nao estilo.
- Modelo pydantic na borda: request e response tipados, sem `dict` cru.
- Sessao de banco por request, fechada em `finally` ou por dependencia.
- `psycopg2` em codigo async sem pool dedicado e armadilha de concorrencia.
- Excecao capturada com `except Exception` sem re-raise nem log some com o erro.
- Tarefa Celery sem timeout nem retry explicito trava a fila.
- Segredo lido de `os.getenv`, nunca literal no codigo.

- [ ] **Step 3: `python-ai-engineer.md`**

Frontmatter: `language_server: python`, `model_hint: ollama/deepseek-v4-pro`, `ollama_type: agent`.

Gate determinístico:

```bash
ruff check .
pytest -q -k "not integration"
```

Rubrica:

- Chamada a LLM sem timeout nem retry com espera crescente vai travar em producao.
- Prompt montado por concatenacao com entrada do usuario e injecao; separe papeis.
- Embedding gravado sem dimensao declarada no schema quebra o pgvector depois.
- Resposta de modelo consumida sem validacao de esquema propaga lixo adiante.
- Chave de API vinda de variavel de ambiente, nunca de literal nem de memoria.
- Custo por chamada estimado quando o caminho e quente.

- [ ] **Step 4: `php-laravel-engineer.md`**

Frontmatter: `language_server: php`, `model_hint: ollama/kimi-k2.7-code`, `ollama_type: code`.

Gate determinístico:

```bash
./vendor/bin/phpstan analyse --no-progress
./vendor/bin/pint --test
php artisan test
```

Rubrica:

- Eloquent dentro de laco e N+1; exija `with()` no ponto exato.
- `Model::all()` em tabela de producao carrega tudo na memoria.
- Migration sem `down()` reversivel nao entra.
- Validacao em FormRequest, nao espalhada no controller.
- Rota sem middleware de autorizacao em recurso privado e falha de seguranca.
- Inertia: propriedade serializada pesada demais vira payload de pagina inteira.
- `env()` fora de arquivo de config quebra o cache de configuracao.

- [ ] **Step 5: Validar os quatro**

```bash
cd ~/squads/omniforge-polyglot-forge && nrv fix-squad . 2>&1 | tail -20
```

Esperado: 0 erros.

- [ ] **Step 6: Commit**

```bash
cp -r ~/squads/omniforge-polyglot-forge/. packs/omniforge-polyglot-forge/
git add packs/omniforge-polyglot-forge
git commit -m "feat(squad): add python, php and frontend specialists"
```

---

### Task 4: Agentes de Go, Rust, Ruby, SQL e Bash

**Files:**
- Create: `~/squads/omniforge-polyglot-forge/agents/go-services-engineer.md`
- Create: `~/squads/omniforge-polyglot-forge/agents/rust-systems-engineer.md`
- Create: `~/squads/omniforge-polyglot-forge/agents/ruby-rails-chatwoot-engineer.md`
- Create: `~/squads/omniforge-polyglot-forge/agents/sql-postgres-engineer.md`
- Create: `~/squads/omniforge-polyglot-forge/agents/bash-infra-engineer.md`

- [ ] **Step 1: `go-services-engineer.md`**

Frontmatter: `language_server: go`, `model_hint: ollama/kimi-k2.7-code`, `ollama_type: code`.

Gate determinístico:

```bash
go vet ./...
go test ./... -race -count=1
gofmt -l .
```

Rubrica:

- Toda goroutine tem caminho de cancelamento por `context`? Sem isso, vaza.
- Erro comparado com `==` em vez de `errors.Is` quebra com erro embrulhado.
- `defer` dentro de laco acumula ate o fim da funcao.
- Canal sem buffer em caminho de escrita unica trava o produtor.
- Mutex copiado por valor deixa de proteger.
- Erro ignorado com `_` precisa de comentario dizendo por que.
- `-race` no teste e obrigatorio quando ha concorrencia no diff.

- [ ] **Step 2: `rust-systems-engineer.md`**

Frontmatter: `language_server: rust`, `model_hint: ollama/deepseek-v4-pro`, `ollama_type: code`.

Gate determinístico:

```bash
cargo clippy --all-targets -- -D warnings
cargo test --workspace
cargo fmt --check
```

Rubrica:

- `unwrap()` e `expect()` em caminho de producao viram panico; exija `?` ou tratamento.
- `clone()` em laco quente quando emprestimo resolveria.
- `unsafe` sem comentario de invariante nao entra.
- Erro publico da crate implementa `std::error::Error`.
- Dependencia nova no workspace precisa de justificativa; verifique se ja existe equivalente.
- Teste de integracao separado do unitario, nao misturado no mesmo arquivo.

- [ ] **Step 3: `ruby-rails-chatwoot-engineer.md`**

Frontmatter: `language_server: ruby`, `model_hint: ollama/kimi-k2.7-code`, `ollama_type: code`.

Gate determinístico:

```bash
bundle exec rubocop --format simple
bundle exec rspec --format progress
```

Rubrica:

- Este repositorio e fork do Chatwoot: mudanca deve vir como runtime-patch com
  prefixo, nao como edicao do arquivo original, para sobreviver ao rebase do upstream.
- Patch sem spec correspondente nao entra.
- Callback de model disparando I/O externo trava o request.
- Job Sidekiq sem idempotencia repete efeito quando a fila reprocessa.
- Migration em tabela grande sem indice concorrente trava escrita.
- String interpolada em query e injecao; use vinculo de parametro.

- [ ] **Step 4: `sql-postgres-engineer.md`**

Frontmatter: `language_server: sql`, `model_hint: ollama/deepseek-v4-pro`, `ollama_type: code`. Se o Step 4 da Task 1 mostrou que `sql` não está entre os language servers, remova a linha `language_server` deste agente e registre no README que ele opera só com o gate abaixo.

Gate determinístico:

```bash
sqlfluff lint --dialect postgres .
```

Para plano de execução, com banco de desenvolvimento acessível:

```bash
psql "$DATABASE_URL" -c "EXPLAIN (ANALYZE, BUFFERS) <query>"
```

Rubrica:

- Migration sem caminho de reversao nao entra.
- `ALTER TABLE` em tabela grande sem indice `CONCURRENTLY` trava escrita.
- Coluna nova `NOT NULL` sem default em tabela populada quebra o deploy.
- Consulta sem indice no filtro: mostre o `Seq Scan` do EXPLAIN, nao suponha.
- `SELECT *` em codigo de aplicacao acopla a ordem das colunas.
- pgvector: dimensao declarada bate com o modelo de embedding em uso?
- Chave estrangeira sem indice torna o delete do pai lento.

- [ ] **Step 5: `bash-infra-engineer.md`**

Frontmatter: `language_server: bash`, `model_hint: ollama/glm-5.3`, `ollama_type: code`.

Gate determinístico:

```bash
shellcheck -S warning $(git ls-files '*.sh')
bash -n script.sh
```

Rubrica:

- Cabecalho com `set -euo pipefail` e obrigatorio em script novo.
- Variavel sem aspas quebra com espaco no caminho.
- `rm -rf` com variavel nao validada e destrutivo; exija guarda explicita.
- Comando remoto por SSH precisa de `2>&1`, senao o erro some.
- Python chamado por SSH ou docker exec sem `-u` perde a saida por buffer.
- Segredo passado como argumento aparece no `ps`; use entrada padrao.
- Arquivo temporario com nome fixo em `/tmp` colide entre sessoes; use `mktemp`.

- [ ] **Step 6: Validar os dez agentes**

```bash
cd ~/squads/omniforge-polyglot-forge && nrv fix-squad . 2>&1 | tail -25
```

Esperado: 0 erros.

- [ ] **Step 7: Commit**

```bash
cp -r ~/squads/omniforge-polyglot-forge/. packs/omniforge-polyglot-forge/
git add packs/omniforge-polyglot-forge
git commit -m "feat(squad): add go, rust, ruby, sql and bash specialists"
```

---

### Task 5: Tarefas e workflows

**Files:**
- Create: `~/squads/omniforge-polyglot-forge/tasks/review-code.md`
- Create: `~/squads/omniforge-polyglot-forge/tasks/impact-analysis.md`
- Create: `~/squads/omniforge-polyglot-forge/tasks/implement-change.md`
- Create: `~/squads/omniforge-polyglot-forge/workflows/language-review.yaml`
- Create: `~/squads/omniforge-polyglot-forge/workflows/language-implement.yaml`

- [ ] **Step 1: `tasks/review-code.md`**

```markdown
# Task: Review de codigo por especialista

## Entrada
- `diff` ou lista de arquivos alterados
- linguagem detectada pela extensao dominante do diff

## Passos
1. Detecte a linguagem e selecione o agente correspondente.
2. Ative o projeto no Serena com `activate_project` apontando para a raiz do repo.
3. Para cada arquivo do diff, rode `get_diagnostics_for_file`.
4. Rode o gate deterministico declarado no agente da linguagem.
5. Se houver mudanca de assinatura publica, execute a tarefa de raio de impacto.
6. Envie ao modelo apenas o que sobrou apos os passos 3 e 4.

## Saida
Duas listas separadas: confirmados por ferramenta, com o comando que confirmou; e
hipoteses, com o que falta para confirmar. Nunca misture.
```

- [ ] **Step 2: `tasks/impact-analysis.md`**

```markdown
# Task: Raio de impacto

## Quando
Toda vez que o diff altera assinatura de funcao, metodo, rota ou schema publico.

## Passos
1. `find_symbol` no simbolo alterado para obter a posicao exata.
2. `find_referencing_symbols` para listar os chamadores reais.
3. Verifique cada chamador contra a assinatura nova.
4. Se algum chamador esta fora do diff, isso e bloqueio: a mudanca quebra
   codigo que o autor nao tocou.

## Saida
Lista de chamadores com caminho e linha, marcando quais estao fora do diff.
```

- [ ] **Step 3: `tasks/implement-change.md`**

```markdown
# Task: Implementar mudanca com verificacao

## Passos
1. Teste que falha primeiro, reproduzindo o comportamento desejado.
2. Rode o teste e confirme que falha pelo motivo certo.
3. Implementacao minima.
4. Rode o gate deterministico completo do agente da linguagem.
5. Rode a suite inteira, nao apenas o teste novo, como guarda de regressao.

## Saida
Diff, saida do gate e confirmacao de que a suite inteira passou.
```

- [ ] **Step 4: `workflows/language-review.yaml`**

```yaml
workflow:
  id: language-review
  name: Language-routed code review
  version: "1.0.0"
  type: pipeline

triggers:
  - command: "*opf review"
  - capability: engineering.code.language_review

config:
  timeout_minutes: 30

sequence:
  - id: diagnose
    name: Language server diagnostics
    task: review-code.md
    phase: verification
    on_failure: continue
  - id: impact
    name: Impact radius
    task: impact-analysis.md
    phase: verification
    depends_on: [diagnose]
    on_failure: continue
  - id: judge
    name: Specialist judgement
    task: review-code.md
    phase: verification
    depends_on: [diagnose, impact]
    on_failure: halt
```

- [ ] **Step 5: `workflows/language-implement.yaml`**

```yaml
workflow:
  id: language-implement
  name: Language-routed implementation
  version: "1.0.0"
  type: pipeline

triggers:
  - command: "*opf implement"
  - capability: engineering.code.language_implement

config:
  timeout_minutes: 60

sequence:
  - id: implement
    name: Implement with failing test first
    task: implement-change.md
    phase: implementation
    on_failure: retry
  - id: verify
    name: Review own change
    task: review-code.md
    phase: verification
    depends_on: [implement]
    on_failure: halt
```

- [ ] **Step 6: Commit**

```bash
cp -r ~/squads/omniforge-polyglot-forge/. packs/omniforge-polyglot-forge/
git add packs/omniforge-polyglot-forge
git commit -m "feat(squad): add review, impact and implement workflows"
```

---

### Task 6: Completar o `squad.yaml`

O manifesto da Task 2 tinha uma capability e um agente. Agora reflete o squad inteiro.

**Files:**
- Modify: `~/squads/omniforge-polyglot-forge/squad.yaml`

- [ ] **Step 1: Adicionar a segunda capability**

Insira abaixo da capability `engineering.code.language_review`, mantendo a indentação da lista:

```yaml
  - id: engineering.code.language_implement
    description: |
      Implementacao por especialista da linguagem, com teste que falha primeiro,
      gate deterministico da stack e suite inteira como guarda de regressao.
    domains: [software_engineering]
    invoke:
      type: workflow
      ref: workflows/language-implement.yaml
    examples:
      - "Implementa o endpoint de autenticacao em FastAPI"
      - "Corrige o bug de concorrencia no servico Go"
      - "Escreve a migration com indice concorrente"
    not_for:
      - "Deploy da mudanca (use o squad devops)"
    outputs:
      - name: change_report
        type: markdown
        description: Diff, saida do gate e confirmacao da suite
    score_boost: 1.2
    model_hint: sonnet
```

- [ ] **Step 2: Substituir o bloco `components` inteiro**

```yaml
components:
  agents:
    - agents/ts-node-backend-engineer.md
    - agents/ts-react-frontend-engineer.md
    - agents/python-fastapi-engineer.md
    - agents/python-ai-engineer.md
    - agents/php-laravel-engineer.md
    - agents/go-services-engineer.md
    - agents/rust-systems-engineer.md
    - agents/ruby-rails-chatwoot-engineer.md
    - agents/sql-postgres-engineer.md
    - agents/bash-infra-engineer.md
  tasks:
    - tasks/review-code.md
    - tasks/impact-analysis.md
    - tasks/implement-change.md
  workflows:
    - workflows/language-review.yaml
    - workflows/language-implement.yaml
```

- [ ] **Step 3: Adicionar o mapa de roteamento por extensão ao final do arquivo**

```yaml
language_routing:
  description: Extensao dominante do diff seleciona o agente e o language server
  map:
    ".ts": { agent: ts-node-backend-engineer, lsp: typescript }
    ".tsx": { agent: ts-react-frontend-engineer, lsp: typescript }
    ".jsx": { agent: ts-react-frontend-engineer, lsp: typescript }
    ".py": { agent: python-fastapi-engineer, lsp: python }
    ".php": { agent: php-laravel-engineer, lsp: php }
    ".go": { agent: go-services-engineer, lsp: go }
    ".rs": { agent: rust-systems-engineer, lsp: rust }
    ".rb": { agent: ruby-rails-chatwoot-engineer, lsp: ruby }
    ".sql": { agent: sql-postgres-engineer, lsp: null }
    ".sh": { agent: bash-infra-engineer, lsp: bash }
  ambiguous:
    note: |
      Arquivo .py com langchain, crewai ou SDK de LLM no import roteia para
      python-ai-engineer em vez de python-fastapi-engineer.
```

- [ ] **Step 4: Validar**

```bash
cd ~/squads/omniforge-polyglot-forge && nrv fix-squad . 2>&1 | tail -25
```

Esperado: 0 erros. Se aparecer erro de referência a componente inexistente, algum caminho em `components` não bate com o arquivo real: compare com `ls agents tasks workflows`.

- [ ] **Step 5: Commit**

```bash
cp -r ~/squads/omniforge-polyglot-forge/. packs/omniforge-polyglot-forge/
git add packs/omniforge-polyglot-forge
git commit -m "feat(squad): complete manifest with routing map and implement capability"
```

---

### Task 7: Indexar e provar que roteia

Aqui o squad deixa de ser arquivo e passa a ser alcançável pelo motor.

- [ ] **Step 1: Reindexar as bibliotecas**

```bash
nrv index 2>&1 | tail -5
```

- [ ] **Step 2: Confirmar que aparece na biblioteca**

```bash
nrv list-squads 2>&1 | grep -i polyglot
```

Esperado: uma linha com `omniforge-polyglot-forge`. Se não aparecer, o `nrv index` não enxergou `~/squads`; confira se o diretório está no caminho que o `nrv doctor` reporta.

- [ ] **Step 3: Provar o roteamento por descoberta**

```bash
nrv find "revisar codigo Go de concorrencia" 2>&1 | head -10
nrv find "migration Postgres com indice" 2>&1 | head -10
```

Esperado: as duas consultas trazem `omniforge-polyglot-forge` entre os candidatos. Se não trouxerem, os `examples` das capabilities estão pobres demais; enriqueça com vocabulário mais próximo do que você digita no dia a dia e repita o `nrv index`.

- [ ] **Step 4: Commit**

Nada muda no disco neste passo além do índice, que é gerado. Sem commit.

---

### Task 8: Prova de fogo em repositório real

O squad só está pronto quando produz achado verdadeiro num código que existe.

- [ ] **Step 1: Escolher um alvo com LSP já em cache**

Use um projeto TypeScript ou Python, porque os language servers desses já estão baixados. Exemplo de alvo Python:

```bash
ls ~/OmniDrive/Projetos/memory_claude_codex/*.py 2>/dev/null | head -3
```

- [ ] **Step 2: Ativar o projeto no Serena e pedir diagnóstico**

No Claude Code, com o MCP do Serena carregado, ative o projeto e rode `get_diagnostics_for_file` num arquivo do alvo. Registre a saída.

- [ ] **Step 3: Rodar o review completo pelo squad**

```bash
nrv route "revisar este arquivo Python quanto a bloqueio de loop e vazamento de sessao" 2>&1 | head -15
```

Esperado: roteamento para `omniforge-polyglot-forge`, capability `engineering.code.language_review`.

- [ ] **Step 4: Verificar o critério de sucesso**

O relatório de review deve conter duas listas separadas, e a lista de confirmados deve citar o comando que confirmou cada item. Se o relatório misturar confirmado com hipótese, a rubrica do agente não está sendo obedecida: reforce a seção de Output daquele agente.

- [ ] **Step 5: Registrar o resultado no README do squad**

Escreva no `README.md` do squad uma seção "Primeira prova" contendo o alvo, o arquivo, os achados confirmados e as hipóteses da execução da Task 8. Use a saída real; texto genérico derrota o propósito do registro.

- [ ] **Step 6: Commit final**

```bash
cp -r ~/squads/omniforge-polyglot-forge/. packs/omniforge-polyglot-forge/
git add packs/omniforge-polyglot-forge
git commit -m "feat(squad): record first real review run"
```

---

## Fora do escopo desta fase

Adicionar `cursor-agent` a `VALID_RUNTIMES`, escrever o adapter do Cursor, expor Groq e `dsh-agent` no `ollama-forge`, aprofundar os agentes rasos do `devops-forge` e a camada de Terraform. Tudo isso está nas Fases 1 a 3 da spec.
