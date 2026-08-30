---
name: nirvana-squads-install
description: >-
  Instala, atualiza e verifica Nirvana-OS engine e squads no ambiente local.
  Funciona em Cursor, Claude Code e Codex. Bootstrap de projetos com nrv init.
  Use quando o usuário pedir instalar Nirvana, Nirvana-OS, squads, configurar
  harness, nrv init, ou preparar projeto para "use o Nirvana-OS". Triggers:
  "instala nirvana", "instalar squads", "setup nirvana", "nrv init",
  "configurar nirvana no projeto", "nirvana no claude", "nirvana no codex".
---

# Nirvana Squads Install

Skill para instalar o **engine** Nirvana-OS e **squads** no ambiente local, e fazer bootstrap de qualquer projeto. Funciona em **Cursor**, **Claude Code** e **Codex**. Idempotente — pode rodar de novo sem quebrar.

## Runtimes suportados

| Runtime | Onde a skill fica | Como invocar |
|---------|-------------------|--------------|
| **Cursor** | `~/.cursor/skills/nirvana-squads-install/` | "instala nirvana" ou skill por nome |
| **Claude Code** | `~/.claude/skills/nirvana-squads-install/` | `/nirvana-squads-install` ou "instala nirvana" |
| **Codex** | `~/.codex/skills/nirvana-squads-install/` | `$nirvana-squads-install` ou mencionar no prompt |

Registrar skill nos 3 runtimes (uma vez por máquina):

```bash
bash ~/.cursor/skills/nirvana-squads-install/scripts/link-runtimes.sh
```

## Pré-requisitos

- Bun ≥ 1.0 (`curl -fsSL https://bun.sh/install | bash`)
- Node ≥ 18 (para `npx`)
- `~/.local/bin` no PATH

## Fluxo rápido (executar na ordem)

```bash
export PATH="$HOME/.local/bin:$HOME/.bun/bin:$PATH"

# 1. Engine (produção)
npx --yes @nirvana-os/cli

# OU engine do repo local (dev)
cd /home/skycracker/OmniDrive/Projetos/NirvanaOS_Squads && bun install && bun scripts/install.ts

# 2. Verificar
nrv install --check
nrv index
nrv validate

# 3. Instalar squad (global → ~/squads/)
nrv install ~/squads/omniforge-senior-devops-forge --type=squad --scope=global

# 4. Bootstrap do projeto atual (opcional)
nrv init "$(pwd)"
```

## Modos de instalação

| Pedido do usuário | Ação |
|-------------------|------|
| "Instala o Nirvana" | `npx @nirvana-os/cli` + verify |
| "Atualiza o Nirvana" | Re-rodar `npx @nirvana-os/cli` (idempotente) |
| "Instala squad X" | `nrv install <path-ou-git-url> --type=squad` |
| "Nirvana neste projeto" | `nrv init <dir-do-projeto>` |
| "Só verificar" | `nrv install --check && nrv list-squads` |

## Instalar squad de fontes

```bash
# Diretório local
nrv install ~/squads/meu-squad --type=squad --scope=global

# Git
nrv install git+https://github.com/user/meu-squad --type=squad

# Tarball
nrv install ./pack.tar.gz --type=squad

# Substituir versão existente
nrv install ~/squads/meu-squad --force
```

## Criar squad novo (scaffold v5)

```bash
bun ~/.nirvana/skills/squads/scripts/init-squad.ts ~/squads/nome-do-squad \
  --name nome-do-squad \
  --description "Descrição ≥20 chars" \
  --capability-id engineering.feature.build \
  --capability-domains "software_engineering,devops" \
  --workflow-ref main-pipeline

bun ~/.nirvana/skills/squads/scripts/validate-squad.ts nome-do-squad
nrv index
```

## Verificação obrigatória (recibo)

Após instalar, reportar ao usuário:

```bash
nrv install --check
nrv list-squads
nrv find "deploy portainer"   # teste de discovery
```

Saída esperada: engine OK, squads listados, `nrv find` com signal HIGH.

## Onde fica cada coisa

| Item | Path |
|------|------|
| Engine (skills) | `~/.nirvana/skills/` |
| CLI | `~/.local/bin/nrv` |
| Squads globais | `~/squads/` |
| Businesses | `~/businesses/` |
| Audit logs | `~/.harness-logs/` |
| Projeto bootstrap | `<proj>/.nirvana/`, `AGENTS.md`, `briefs/` |

## Usar depois de instalar

Em **qualquer projeto** (Cursor, Claude Code ou Codex — não precisa estar no repo do engine):

**Cursor / Claude Code:**
```text
Use o Nirvana-OS: despache omniforge-senior-devops-forge para [brief]
```

**Codex CLI:**
```bash
codex "Use o Nirvana-OS: despache omniforge-senior-devops-forge para auditar produção"
```

**Claude Code CLI:**
```bash
claude "Instala e verifica o Nirvana-OS com a skill nirvana-squads-install"
```

## Troubleshooting

| Problema | Fix |
|----------|-----|
| `nrv: command not found` | `export PATH="$HOME/.local/bin:$PATH"` no `~/.bashrc` |
| `bun: not found` | `curl -fsSL https://bun.sh/install \| bash` |
| Hooks não disparam | Reiniciar Cursor/Claude |
| Squad invisível | `nrv index` + `validate-squad.ts` |
| Registry vazio | Normal até instalar primeiro squad |

## Variáveis úteis

```bash
export NIRVANA_ENGINE_REPO=/home/skycracker/OmniDrive/Projetos/NirvanaOS_Squads
export NIRVANA_SQUAD_SOURCE=~/squads/omniforge-senior-devops-forge
export NIRVANA_SCOPE=global   # ou project | merge no .env do projeto
```

## Regras do agente

1. **Executar** os comandos — não só listar.
2. Instalação é **idempotente** — re-rodar é seguro.
3. Não commitar credenciais; squads vão em `~/squads/`, não no repo do engine.
4. Após `nrv init`, informar que o usuário pode pedir "Use o Nirvana-OS" em qualquer brief.
5. Emitir recibo: engine check, squads listados, discovery test.

Detalhes: [references/commands.md](references/commands.md)
