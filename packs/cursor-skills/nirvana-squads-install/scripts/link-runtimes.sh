#!/usr/bin/env bash
# Instala nirvana-squads-install em Cursor, Claude Code e Codex
set -euo pipefail

SRC="${NIRVANA_INSTALL_SKILL_SRC:-$HOME/.cursor/skills/nirvana-squads-install}"
[[ -f "$SRC/SKILL.md" ]] || { echo "ERRO: skill não encontrada em $SRC" >&2; exit 1; }

link_skill() {
  local dest="$1"
  mkdir -p "$(dirname "$dest")"
  ln -sfn "$SRC" "$dest"
  echo "✓ $dest -> $SRC"
}

link_skill "$HOME/.cursor/skills/nirvana-squads-install"
link_skill "$HOME/.claude/skills/nirvana-squads-install"
link_skill "$HOME/.codex/skills/nirvana-squads-install"

echo ""
echo "Skill disponível em:"
echo "  Cursor:      ~/.cursor/skills/nirvana-squads-install"
echo "  Claude Code: ~/.claude/skills/nirvana-squads-install"
echo "  Codex:       ~/.codex/skills/nirvana-squads-install"
