# OmniForge packs

Squads e skills versionados para instalação via `nrv install`.

## Instalar squads globais

```bash
nrv install ./packs/omniforge-senior-devops-forge --type=squad --scope=global
nrv install ./packs/omniforge-ollama-forge --type=squad --scope=global
nrv index
```

## Instalar skills Cursor (cópia manual)

```bash
ln -sfn "$(pwd)/packs/cursor-skills/nirvana-squads-install" ~/.cursor/skills/
ln -sfn "$(pwd)/packs/cursor-skills/nirvana-ollama-routing" ~/.cursor/skills/
bash ~/.cursor/skills/nirvana-squads-install/scripts/link-runtimes.sh
```

## Distribuição para devs

Os packs canônicos para onboarding estão em `skills_transformers/plugins/nirvana-core/packs/`.
Sincronize alterações com `rsync` antes de publicar release do marketplace.
