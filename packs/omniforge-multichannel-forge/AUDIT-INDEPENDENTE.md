# Auditoria adversarial independente

Escopo lido integralmente: `squad.yaml`, 10 arquivos em `agents/*.md`, 5 em
`tasks/*.md` e 4 em `workflows/*.md`. A comparação incluiu os manifestos,
agentes, tasks e workflows dos squads `omniforge-ollama-forge` e
`omniforge-senior-devops-forge`, além dos aliases atuais em
`/home/skycracker/.config/claude-ollama/models.env` e do contrato de execução
do Squad Protocol v6.

## CONFIRMADO POR LEITURA

### 1. CRÍTICO — a decisão dinâmica de canal não controla o executor da implementação

A capability promete escolher o canal mais adequado por dificuldade e quota
(`squad.yaml:15-19`), e a task exige mapear a faixa para um agente da squad
(`tasks/select-channel.md:13-18`). Porém o workflow não referencia o canal
escolhido ao montar a etapa seguinte: ele fixa `cursor-first-hand` como agente
de implementação (`workflows/multichannel-implement.md:15-19`). O texto ainda
afirma que a mudança será aplicada "pelo canal decidido"
(`workflows/multichannel-implement.md:45-49`), sem qualquer campo condicional
que realize esse vínculo.

Cenário concreto: `channel-maestro` escolhe `codex-sol-architect`; o grafo
continua nomeando `cursor-first-hand`. Não existe executor oculto que corrija
isso: o protocolo vigente declara que a tabela do workflow é apenas instrução
para um agente, sem executor tipado nem estado por passo
(`/home/skycracker/.codex/skills/squads/SQUAD_PROTOCOL_V6.md:330-338`).

### 2. CRÍTICO — o failover viola a própria regra de troca de provedor e aciona a reserva sem condição de falha

A task determina que modelo aposentado ou provedor indisponível deve trocar de
provedor (`tasks/failover-cascade.md:12-17`). Mesmo assim, o workflow fixa a
primeira repetição em `codex-sol-architect`
(`workflows/channel-failover.md:10-15`). Se o canal que falhou já era Codex,
essa etapa permanece no mesmo provedor e pode encerrar com sucesso, contrariando
a regra.

Além disso, a reserva `agy-claude-reserve` exige falha registrada nos canais
anteriores (`agents/agy-claude-reserve.md:33-43`), mas o passo `reserve` depende
somente da conclusão de `retry`, não da falha dele
(`workflows/channel-failover.md:10-21`). Portanto um `retry` bem-sucedido ainda
deixa a reserva como próximo passo declarado. O próprio corpo promete que ela é
"só com falha" (`workflows/channel-failover.md:39-43`), promessa que o grafo não
expressa. O protocolo confirma que `requires`/`on_failure` não são executados
por uma máquina de estados (`/home/skycracker/.codex/skills/squads/SQUAD_PROTOCOL_V6.md:330-338`).

### 3. CRÍTICO — o teto de três tentativas é prosa, não enforcement

O limite aparece como promessa da capability (`squad.yaml:81-85`), critério
bloqueante (`squad.yaml:124-133`) e instrução da task
(`tasks/failover-cascade.md:11-18`). Contudo o workflow não possui contador,
estado de tentativa, política de retry ou condição baseada no número já gasto;
ele contém apenas os passos `classify`, `retry` e `reserve`
(`workflows/channel-failover.md:5-21`). O engine atual não executa o grafo, não
guarda estado por passo e não repete automaticamente passos falhos
(`/home/skycracker/.codex/skills/squads/SQUAD_PROTOCOL_V6.md:330-338`).

Há o mesmo defeito local no agente Terra: ele promete parar após duas falhas
(`agents/codex-terra-builder.md:24-35`) e repete a promessa como boundary
(`agents/codex-terra-builder.md:41-43`), mas seu único comando invoca uma só
layer e nenhum contador persistente (`agents/codex-terra-builder.md:30-35`).

Na comparação, o irmão senior-devops ao menos declara `max_retries` e
`on_failure: retry` de forma estruturada
(`/home/skycracker/squads/omniforge-senior-devops-forge/workflows/full-delivery.yaml:12-15` e
`/home/skycracker/squads/omniforge-senior-devops-forge/workflows/full-delivery.yaml:31-40`);
o alvo nem sequer possui essa representação declarativa. Isso não transforma o
irmão em prova de enforcement do engine, mas evidencia a regressão contratual do
alvo.

### 4. ALTO — agentes recebem tasks incompatíveis com sua função e seu artefato declarado

Quatro colisões são reproduzíveis por leitura:

- `codex-luna-scout` promete apenas localizar o alvo e produzir
  `scout-report.md` (`agents/codex-luna-scout.md:13-15` e
  `agents/codex-luna-scout.md:30-38`), mas recebe `select-channel`, que exige
  escolher canal/fallback e produzir `channel-decision.md`
  (`workflows/multichannel-implement.md:10-14` e
  `tasks/select-channel.md:12-22`).
- `gemini-pro-analyst` promete análise sem aplicar mudança e saída
  `analysis.md` (`agents/gemini-pro-analyst.md:25-37`), mas recebe
  `verify-channel-output`, cuja saída obrigatória é `verify-receipt.md`
  (`workflows/multichannel-implement.md:21-25` e
  `tasks/verify-channel-output.md:11-19`).
- `channel-maestro` declara que não implementa, escolhe quem executa e produz
  `channel-decision.md` (`agents/channel-maestro.md:12-15` e
  `agents/channel-maestro.md:37-52`), mas é usado para executar
  `verify-channel-output` e criar recibos tanto na arbitragem
  (`workflows/adversarial-review.md:10-15`) quanto no lote
  (`workflows/zero-anthropic-delivery.md:22-27`).
- `cursor-first-hand` declara `cursor-implement.md`
  (`agents/cursor-first-hand.md:32-41`), a task declara
  `implement-report.md` (`tasks/implement-via-channel.md:19-21`) e o workflow
  declara o artefato lógico `implement-report`
  (`workflows/multichannel-implement.md:15-19`). Não há regra de precedência
  entre os três nomes.

Cenário concreto: um agente segue sua persona e grava o arquivo que ela manda;
o passo seguinte procura o nome da task/workflow e não encontra o handoff
esperado.

### 5. ALTO — a independência do review adversarial falha quando o autor já foi Grok

A capability exige revisor de provedor diferente do autor como critério
bloqueante (`squad.yaml:141-145` e `squad.yaml:182-190`), e a task recebe o canal
do autor como input (`tasks/adversarial-review.md:8-9`). Apesar disso, o workflow
fixa `grok-adversary` sem branch por provedor de origem
(`workflows/adversarial-review.md:5-9`). Para revisão agentic, esse agente fixa o
comando `grokrun` (`agents/grok-adversary.md:35-39`).

Cenário concreto: um artefato originalmente produzido via Grok entra na
capability; a revisão que lê repo volta ao Grok. O input contém informação
suficiente para rejeitar essa rota, mas nenhum gate ou seleção a usa.

### 6. ALTO — “zero Anthropic” e paralelismo do lote não têm prova nem mecanismo correspondente

A capability promete que nenhuma etapa consumirá Anthropic ou Ollama e que as
tarefas independentes serão paralelas (`squad.yaml:199-203`,
`squad.yaml:224-229` e `squad.yaml:240-248`). Entretanto:

- o runtime mínimo é `claude-code` (`squad.yaml:281-288`) e os agentes usados no
  fluxo declaram `model: inherit`, inclusive o maestro
  (`agents/channel-maestro.md:1-9`) e o enxame
  (`agents/gemini-flash-swarm.md:1-9`); logo a própria execução da persona pode
  consumir Anthropic quando o runtime herdado for Claude;
- o workflow encadeia `split -> swarm -> patch -> receipt` por `requires`, sem
  `parallel_safe` nem dispatcher paralelo
  (`workflows/zero-anthropic-delivery.md:5-27`);
- o agente Flash manda processar uma tarefa por invocação e apenas diz "para
  cada uma", sem comando de fan-out ou coleta concorrente
  (`agents/gemini-flash-swarm.md:17-25` e
  `agents/gemini-flash-swarm.md:35-40`);
- o output contratado é uma tabela declaratória, não um recibo autenticado de
  consumo por runtime (`squad.yaml:235-249`). Assim, o critério
  `no_anthropic_quota` é binário na redação, mas não verificável pelos artefatos
  exigidos.

O contraste com o irmão Ollama é objetivo: ele nomeia o dispatcher
`multi_agent_dispatch.py` no manifesto
(`/home/skycracker/squads/omniforge-ollama-forge/squad.yaml:71-79` e
`/home/skycracker/squads/omniforge-ollama-forge/squad.yaml:107-115`), declara o
workflow como `parallel`
(`/home/skycracker/squads/omniforge-ollama-forge/workflows/batch-dispatch.yaml:1-6`)
e especifica JSON stdin com N tarefas
(`/home/skycracker/squads/omniforge-ollama-forge/tasks/batch-dispatch.md:1-8`). O
alvo possui apenas intenção em prosa.

## REFUTADO COM EVIDÊNCIA

### 1. Não há, no estado atual, comando de layer inexistente entre os agentes examinados

As layers Codex citadas são `codex-luna-low`
(`agents/codex-luna-scout.md:30-33`), `codex-sol-high/medium`
(`agents/codex-sol-architect.md:33-39`), `codex-spark-low`
(`agents/codex-spark-fixer.md:29-32`) e `codex-terra-medium`
(`agents/codex-terra-builder.md:30-35`). Os aliases-base existem em
`/home/skycracker/.config/claude-ollama/models.env:272-279`, e o harness gera
automaticamente os esforços `low`, `medium` e `high` para cada alias
(`/home/skycracker/.claude/hooks/code_harness.py:48-66` e
`/home/skycracker/.claude/hooks/code_harness.py:99-114`).

As layers Antigravity citadas são `agy-flash37_high`
(`agents/gemini-flash-swarm.md:35-39`), `agy-pro31_high`
(`agents/gemini-pro-analyst.md:30-33`) e `agy-opus46/sonnet46`
(`agents/agy-claude-reserve.md:33-37`). Todas têm alias atual em
`/home/skycracker/.config/claude-ollama/models.env:297-307`, e o harness as
materializa diretamente (`/home/skycracker/.claude/hooks/code_harness.py:117-160`).
`cursor-auto` também é layer nativa
(`/home/skycracker/.claude/hooks/code_harness.py:164-174`) e o comando Grok usa
a interface `--cwd` citada pelo agente (`agents/grok-adversary.md:35-39`).

### 2. Nenhum step referencia agent ou task ausente

Todos os pares resolvem para arquivos existentes: `adversarial-review` usa os
pares nas linhas `workflows/adversarial-review.md:5-15`;
`channel-failover`, em `workflows/channel-failover.md:5-21`;
`multichannel-implement`, em `workflows/multichannel-implement.md:5-26`; e
`zero-anthropic-delivery`, em `workflows/zero-anthropic-delivery.md:5-27`.
Os nomes correspondentes estão declarados no inventário do manifesto
(`squad.yaml:257-279`) e no frontmatter de cada arquivo, por exemplo
`agents/channel-maestro.md:1-4`, `agents/grok-adversary.md:1-4`,
`tasks/select-channel.md:1-4` e `tasks/verify-channel-output.md:1-4`.

### 3. Nenhum `invoke.ref` aponta para workflow ausente

As quatro refs estão em `squad.yaml:21-23`, `squad.yaml:87-89`,
`squad.yaml:147-149` e `squad.yaml:205-207`. Elas resolvem respectivamente para
`workflows/multichannel-implement.md:1-5`,
`workflows/channel-failover.md:1-5`, `workflows/adversarial-review.md:1-5` e
`workflows/zero-anthropic-delivery.md:1-5`.

### 4. A maioria dos critérios é binária; o defeito não é vagueza generalizada

Há critérios diretamente testáveis, como presença da saída literal
(`squad.yaml:64-67`), veredito fechado
(`tasks/verify-channel-output.md:21-24`), teto numérico
(`tasks/failover-cascade.md:24-27`) e existência de arquivos alterados
(`tasks/implement-via-channel.md:23-26`). O problema confirmado é mais estreito:
o teto não é enforçado e a ausência de consumo de quota não tem recibo capaz de
prová-la, conforme os achados 3 e 6.

## NAO CONSEGUI VERIFICAR

1. **Disponibilidade viva e quota dos provedores.** A resolução local das
   layers e a construção dos comandos foram verificadas, mas nenhuma chamada
   paga foi executada. Os registros `VALIDATED_*` são datados de 2026-08-31 e
   2026-09-01 (`/home/skycracker/.config/claude-ollama/models.env:280-287` e
   `/home/skycracker/.config/claude-ollama/models.env:308-309`); eles não provam
   disponibilidade ou quota no instante desta auditoria.
2. **Comportamento de uma execução destrutiva real.** Não rodei capabilities de
   implementação/failover contra um repositório de produção. O protocolo afirma
   que o workflow é prompt, não executor
   (`/home/skycracker/.codex/skills/squads/SQUAD_PROTOCOL_V6.md:330-338`), mas não
   é possível medir quantas instruções um modelo obedeceria em uma rodada
   específica sem executar a rodada.
3. **Estado de produção dos squads irmãos.** Eles foram usados como referência
   documental pelos caminhos fornecidos. Seus manifestos declaram as superfícies
   comparadas (`/home/skycracker/squads/omniforge-ollama-forge/squad.yaml:1-7` e
   `/home/skycracker/squads/omniforge-senior-devops-forge/squad.yaml:1-8`), mas
   esta auditoria não recebeu nem consultou recibo de deploy/runtime deles.

**VEREDITO: DERRUBA**
