# Comandos nrv — referência rápida

## Skill nos runtimes

```bash
# Registrar em Cursor + Claude + Codex (uma vez)
bash ~/.cursor/skills/nirvana-squads-install/scripts/link-runtimes.sh
```

| Runtime | Path | Invocação |
|---------|------|-----------|
| Cursor | `~/.cursor/skills/nirvana-squads-install/` | "instala nirvana" |
| Claude Code | `~/.claude/skills/nirvana-squads-install/` | `/nirvana-squads-install` |
| Codex | `~/.codex/skills/nirvana-squads-install/` | `$nirvana-squads-install` no prompt |

## Engine

```bash
npx --yes @nirvana-os/cli          # install/update
nrv install --check                # health
nrv install --bootstrap --check      # hooks + toolchain
nrv validate                       # smoke test
nrv doctor                         # diagnóstico completo
nrv uninstall                      # remove hooks (preserva settings)
```

## Squads & conteúdo

```bash
nrv install <source>               # squad, business, pack, mind-clone
nrv list-squads
nrv list-businesses
nrv find "<brief>"                 # discovery BM25
nrv index                          # rebuild registries
nrv dispatch <squad> "<brief>"     # headless dispatch
```

## Projeto

```bash
nrv init <dir>                     # AGENTS.md + .nirvana/
nrv init <dir> --scope=project     # squads só no projeto
nrv glance                         # cockpit :5050
```

## Validar squad

```bash
bun ~/.nirvana/skills/squads/scripts/validate-squad.ts <slug>
bun ~/.nirvana/skills/squads/scripts/init-squad.ts ~/squads/<slug>
```

## Squads OmniForge já criados

| Squad | Path |
|-------|------|
| omniforge-senior-devops-forge | `~/squads/omniforge-senior-devops-forge` |

Instalar: `nrv install ~/squads/omniforge-senior-devops-forge --type=squad`
