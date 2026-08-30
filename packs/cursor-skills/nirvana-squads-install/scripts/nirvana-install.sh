#!/usr/bin/env bash
# Atalho mínimo — delega para nrv nativo
set -euo pipefail
export PATH="$HOME/.local/bin:$HOME/.bun/bin:$PATH"
case "${1:-full}" in
  engine) npx --yes @nirvana-os/cli ;;
  squad) nrv install "${2:?path}" --type=squad --scope=global ;;
  project) nrv init "${2:?dir}" ;;
  check) nrv install --check && nrv index && nrv list-squads ;;
  full)
    npx --yes @nirvana-os/cli
    [[ -d "$HOME/squads/omniforge-senior-devops-forge" ]] && \
      nrv install "$HOME/squads/omniforge-senior-devops-forge" --type=squad --scope=global || true
    nrv install --check && nrv index && nrv list-squads
    ;;
  *) echo "Uso: $0 {full|engine|squad <path>|project <dir>|check}"; exit 1 ;;
esac
