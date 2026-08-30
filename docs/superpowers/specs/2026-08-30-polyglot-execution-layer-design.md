# Camada poliglota de execução: squad de linguagens, Serena e cascata dupla

**Data:** 2026-08-30
**Estado:** aprovado, aguardando plano de implementação
**Autor:** sessão Claude Code + Jessé

## Problema

Os dois squads instalados em `~/squads` não cobrem o trabalho de código como ele
realmente acontece nos projetos OmniForge.

O `omniforge-senior-devops-forge` tem 10 agentes que somam 400 linhas no total,
média de 40 linhas cada. O `fullstack-senior-dev.md` tem 41 linhas e nelas declara
cobrir Laravel, NestJS, FastAPI, React, Bun, Postgres, Redis e Sidekiq. Isso não é
um especialista, é um índice. Faltam capabilities inteiras: IaC/Terraform (há 18
arquivos `.tf` nos projetos), CI/Forgejo, e camada de banco (5.7k arquivos `.sql`,
pgvector em produção). O diretório `packs/omniforge-senior-devops-forge/adapters/`
está vazio.

O `omniforge-ollama-forge` está organizado pelo eixo errado. Seus 6 agentes são
`coder`, `agent`, `scribe`, `reasoner`, `vision` e `maestro`: isso é tipo de
transporte, não especialidade. Um `ollama-coder` que gera Rust e Laravel com o
mesmo prompt não é especialista de nada. E deixa arsenal na mesa: `_call_groq`
existe no `multi_agent_dispatch.py` (17 referências, `GROQ_API_KEY`) sem nenhuma
capability o expondo, e `--type dsh-agent` (agente com ferramentas, verifica por
execução real) também não é exposto por squad nenhum.

## Levantamento da stack real

Varredura de `~/OmniDrive/Projetos` (268 diretórios, muitos são worktrees de
feature do mesmo repo, então o peso foi medido por manifesto e por arquivo, não
por pasta).

Manifestos, 1.620 no total: `docker-compose*.yml` 509, `package.json` 403,
`Dockerfile` 309, `requirements.txt` + `pyproject.toml` 338, `*.tf` 18,
`Cargo.toml` 17, `composer.json` 9, `go.mod` 8, `bun.lockb` 5.

Peso por arquivo de código: `.ts` 66.7k, `.js` 34k, `.py` 30k, `.tsx` 22k,
`.sql` 5.7k, `.php` 4k, `.sh` 3.8k, `.go` 3.4k, `.rb` 789, `.rs` 573,
`.svelte` 557. Mais 458 workflows n8n em JSON.

Frameworks confirmados por dependência declarada:

| Stack | Evidência |
|---|---|
| TS/Node | vitest 275, typescript 275, vite 206, react 175, tailwind 115, express 53, next 45, nestjs 32, fastify 31, drizzle 15, hono 14, angular 12, prisma 11 |
| Python | httpx 171, pydantic 144, uvicorn 119, fastapi 112, psycopg2 61, openai 31, sqlalchemy 19, langchain 16, anthropic 15, celery 10, crewai 7 |
| PHP | Laravel 9 + Inertia 6 (`omniacademy`, `OmniForge_Plataforma`, `RDC_Empresarios`, `gerenciador_leads`) |
| Go | `omnisecurity` (maior), `gerenciador_leads`, `omnicall-ai`, `wacalls`, `omnigit`, cliente Vault |
| Rust | `skills_agents`, `OpenJarvis`, `cibertron_vscode`, `OmniCompress` (workspace, 6 crates) |
| Ruby/Rails | `omnichat` (fork Chatwoot): runtime-patches, specs RSpec, scripts |
| SQL/Postgres | `portainer_if_portainers`, `omnirouter`, `memory_claude_codex` (pgvector) |
| Bash | `omnigit` 271 arquivos, `memory_claude_codex` 218 |

## Decisão de fundo: o que torna review assertivo

A premissa inicial de que "modelo menor e especialista deixa o review mais
assertivo" não se sustenta como está formulada, e vale registrar porque decide a
arquitetura.

Não existe modelo especialista por linguagem no arsenal atual. As cascatas são
`kimi-k2.7-code`, `glm-5.3`, `minimax-m3`, `deepseek-v4-pro` e `qwen3.5:397b`,
todos generalistas. Não há modelo de Go nem de Rust. A especialização possível
hoje é do agente (persona, rubrica, ferramenta), não do modelo.

Pior: modelo menor tende a piorar a assertividade. Assertividade é precisão, ou
seja, quantos apontamentos são defeitos reais. Modelo pequeno aumenta recall e
derruba precisão. Um review com 40% de falso positivo é pior que review nenhum,
porque em duas semanas ninguém lê o output.

Ordem real de impacto na assertividade:

1. Ferramenta determinística antes do LLM. Compilador e language server não
   alucinam. Elimina a classe de erro que o LLM mais erra.
2. Contexto estreito. Modelo menor com o diff e a convenção da linguagem bate
   modelo grande afogado no repositório inteiro. O foco vem do contexto, não do
   tamanho do modelo.
3. Rubrica concreta por linguagem. "Revise bem" vira ruído; "toda goroutine tem
   cancelamento por context?" vira achado verificável.
4. Tamanho do modelo. Quarto lugar.

Daí o padrão adotado: recall barato, confirmação determinística, precisão cara.
Modelo rápido varre, o language server confirma o confirmável, o modelo forte
julga só o que sobrou.

## Arquitetura em quatro camadas

### Camada 1: conhecimento (squad novo `omniforge-polyglot-forge`)

Um agente por stack real, não por linguagem abstrata. Cada agente carrega
rubrica concreta, o language server da sua linguagem e a rota de modelo.

| Agente | Cobertura |
|---|---|
| `ts-node-backend-engineer` | NestJS, Fastify, Express, drizzle/prisma, vitest |
| `ts-react-frontend-engineer` | React, Vite, Next, Tailwind, Playwright |
| `python-fastapi-engineer` | FastAPI, pydantic, uvicorn, httpx, Celery, psycopg2 |
| `python-ai-engineer` | langchain, crewai, openai/anthropic SDK, pgvector |
| `php-laravel-engineer` | Laravel 11, Inertia |
| `go-services-engineer` | omnisecurity, wacalls, omnigit, cliente Vault |
| `rust-systems-engineer` | OmniCompress, OpenJarvis, skills_agents |
| `ruby-rails-chatwoot-engineer` | fork omnichat, runtime-patches, RSpec |
| `sql-postgres-engineer` | migrations, índices, query plan, pgvector |
| `bash-infra-engineer` | omnigit, memory_claude_codex |

Os dois squads existentes não são tocados nesta camada. Eles passam a compor:
o `devops-forge` chama o especialista da linguagem certa, o `ollama-forge`
assume o papel de transporte que já exerce de fato.

### Camada 2: verdade (Serena MCP)

Serena está instalado e funcional (v1.7.1.dev0 via `uvx`, 31 MB de cache), mas
configurado em um único projeto, `/home/skycracker/Projetos/code-review`, caminho
que nem é onde vivem os 268 repositórios. Na prática está desligado do trabalho.

Ele suporta 73 language servers, cobrindo todas as linguagens da stack mais
`terraform`, `ansible`, `yaml`, `json` e `toml`. Três estão em cache
(Pyright, RustAnalyzer, TypeScriptLanguageServer); os demais baixam sob demanda
no primeiro uso.

Ferramentas que sustentam a camada:

- `get_diagnostics_for_file`: o language server falando, não o modelo chutando.
  É o fator 1 da lista acima, entregue de graça para 73 linguagens.
- `find_referencing_symbols`: responde "quem quebra se eu mudar isto". É a
  pergunta que review por diff não responde, porque o diff não mostra os
  chamadores. É onde review de LLM mais erra: aprova mudança de assinatura sem
  enxergar os doze lugares que chamam a função.
- `find_symbol` e `get_symbols_overview`: contexto estreito e correto, sem
  despejar arquivo inteiro no prompt (fator 2).
- `replace_symbol_body`, `rename_symbol`, `safe_delete_symbol`: edição por
  símbolo em vez de patch por linha.
- `write_memory` e `read_memory`: o agente de linguagem acumula a convenção do
  repositório entre sessões.

Duas mudanças de configuração necessárias: apontar para `~/OmniDrive/Projetos` e
trocar o `--project` fixo nos args por uso da ferramenta `activate_project`, já
que config manual por projeto não escala para 268 repositórios.

### Camada 3: execução (cascata dupla)

Cursor e Codex estão autenticados e rodam headless: `cursor-agent` logado como
`jesse.vieira.freitas@gmail.com`, `codex` logado via ChatGPT. Servem para sessão
desassistida, e rodam em subscription flat, com custo marginal zero e sem gastar
quota Anthropic.

Uma cascata linear única não funciona, porque as ferramentas não são
substituíveis entre si. Cursor e Codex abrem sessão, exploram o repositório e
iteram, o que custa minutos. O dispatch Ollama devolve texto em segundos. Se toda
tarefa entrar por Cursor, gerar uma função de 20 linhas custa o mesmo que
refatorar um módulo. Além disso Ollama paraleliza cinco workers sem drama,
enquanto dois agentes com ferramentas editando o mesmo repositório colidem.

Por isso são duas cascatas, escolhidas por uma pergunta só: a tarefa precisa de
ferramentas, filesystem e iteração?

**Cascata agentic** (precisa de ferramentas, mexe no repo, itera até verde):

`cursor-agent` → `codex exec` → `dsh-agent` (Ollama com ferramentas) → `claude-code`

Cursor vai na frente por ter `--mode plan` read-only para análise sem risco e
`--output-format json|stream-json` parseável. Codex vem em seguida e tem uma
vantagem específica: o subcomando `review` é nativo e não interativo, o que o
torna o candidato natural para code review.

**Cascata one-shot** (só gera texto ou código, não toca em nada):

`glm-5.3` → `kimi-k2.7-code` → `minimax-m3` → `deepseek-v4-pro` → Groq

Sem passar por Cursor, para não pagar latência de agente numa tarefa que não
precisa de agente.

**Julgamento** fica separado das duas: `deepseek-v4-pro` primeiro, Claude só no
que sobrar, e o language server confirmando antes de qualquer modelo opinar.

Teto de uso: ChatGPT Plus limita mensagens do Codex e Cursor Pro limita requests
rápidos. A cascata precisa detectar esgotamento e cair para Ollama em vez de
travar.

### Camada 4: orquestração (squads existentes, recompostos)

O `devops-forge` ganha as capabilities faltantes (IaC, CI/Forgejo, banco) e passa
a delegar código ao especialista da linguagem. O `ollama-forge` expõe Groq e
`dsh-agent`, que hoje existem no dispatch mas nenhum squad alcança.

## Bloqueios identificados

**`cursor` não é runtime válido no motor.** Em `skills/harness/lib/cascade.ts:55`,
`VALID_RUNTIMES` lista `claude-code`, `codex`, `gemini-cli`, `antigravity-cli`,
`kimi-cli`, `grok-cli` e `ollama`. Cursor está ausente. Enquanto essa constante
não incluir o `cursor-agent`, qualquer `LLM_CASCADE` que o mencione é descartado
na validação. Não basta escrever o adapter em markdown: é preciso a constante
mais o executor correspondente.

**Falta o adapter `cursor-agent.md`.** Existem 8 adapters em
`skills/_shared/adapters/` servindo de molde, mais `_template-adapter.md` em
`skills/squads/adapters/`. Cursor é o único CLI instalado sem adapter.

**`_dispatch.sh` não existe nesta máquina.** O CLAUDE.md global o descreve, mas
só há `multi_agent_dispatch.py` em `~/.claude/hooks/`. Nada deve depender dele
sem antes localizá-lo ou aceitar que o nome mudou.

**Terraform, OpenTofu e Wrangler não estão instalados.** Nenhum dos três existe
no PATH. Isso é tratado em três camadas de custo crescente:

1. LSP `terraform` do Serena: diagnóstico semântico nos `.tf` sem binário, sem
   state e sem credencial. Pega sintaxe quebrada, atributo inválido e referência
   para recurso inexistente. Ganho imediato, risco zero.
2. OpenTofu ou Terraform local apenas para `fmt`, `validate` e
   `init -backend=false`. Nenhum toca state nem cofre. Dá evidência
   determinística para o gate fechar.
3. `plan` e `apply` permanecem no Semaphore, que pelo contrato do CLAUDE.md
   global roda os jobs Proxmox com `credential.cloudflare.r2.proxmox_tfstate.*` e
   bucket `omniforge-tfstate`. O agente escreve o `.tf` e abre PR; o Semaphore
   executa. Nenhuma credencial de infra desce para a máquina do agente, o que a
   política de imutabilidade de credenciais exige de qualquer forma.

Ressalva: foi confirmado que esse contrato está declarado, não que o Semaphore
esteja no ar. Verificar antes de a camada 3 virar dependência de gate.

## Fases de entrega

**Fase 0, usável hoje.** Serena religado no caminho certo e com `activate_project`.
Squad `omniforge-polyglot-forge` criado com os 10 agentes, rubricas e a
`squad.yaml` conforme Squad Protocol v5. Os agentes de TS, Python e Rust operam
com LSP em cache desde o primeiro minuto; os demais baixam o language server no
primeiro uso. Cascata one-shot já funciona, porque usa o `multi_agent_dispatch.py`
existente. Cursor e Codex entram nesta fase por invocação direta do agente,
não pela cascata do motor.

**Fase 1.** `cursor-agent` adicionado a `VALID_RUNTIMES` com o executor
correspondente, adapter `cursor-agent.md` escrito, cascata agentic ativa no motor.

**Fase 2.** Capabilities faltantes no `devops-forge` (IaC, CI/Forgejo, banco),
`ollama-forge` expondo Groq e `dsh-agent`, agentes rasos aprofundados.

**Fase 3.** Terraform nas três camadas, começando pelo LSP e pelo `validate`
local, com `plan` e `apply` delegados ao Semaphore após verificação.

## Critérios de sucesso

- Um brief de código roteia para o agente da linguagem certa, com evidência no
  `audit.jsonl` (`dispatch_squad` com o agente nomeado).
- Todo review apresenta diagnóstico de language server antes de qualquer
  apontamento de modelo, e apontamento sem confirmação é marcado como hipótese.
- Mudança de assinatura pública produz a lista de chamadores via
  `find_referencing_symbols` antes da aprovação.
- Cascata agentic degrada para Ollama quando Cursor ou Codex esgotam cota, sem
  travar a sessão.
- Nenhuma credencial de infra é escrita em arquivo do repositório ou passada como
  literal de comando.

## Fora de escopo

- Cloudflare Workers AI. Não há integração, credencial ou rota hoje: a única
  ocorrência da palavra no `multi_agent_dispatch.py` é um comentário sobre WAF
  bloqueando User-Agent. É construção do zero e merece spec própria.
- Migração dos 268 repositórios para qualquer padrão novo.
- Refatoração dos squads existentes além das capabilities listadas na Fase 2.
