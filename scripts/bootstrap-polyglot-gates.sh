#!/usr/bin/env bash
# bootstrap-polyglot-gates.sh
#
# Idempotent installer for the deterministic gate tools used by the ten
# per-language agents of the omniforge-polyglot-forge squad
# (~/squads/omniforge-polyglot-forge/agents/*.md). Each agent runs a real
# linter/compiler/type-checker before any model opinion; a gate whose binary
# is missing turns the agent into an unverified persona, which defeats the
# squad's purpose. This script gets a fresh machine from zero to "gates
# present" without requiring the caller to know the details.
#
# Usage:
#   scripts/bootstrap-polyglot-gates.sh            # check, then install what needs no sudo
#   scripts/bootstrap-polyglot-gates.sh --check     # report only, never install or write anything
#
# Exit code:
#   0   every gate tool for the ten agents is present after the run
#   1   at least one required tool is still missing (commonly: needs sudo,
#       and this script never runs sudo commands on its own -- it only
#       prints them for a human to run)
#
# Never touches: ~/squads/, packs/, docs/. Never installs rubocop, phpstan,
# or pint globally -- those are project-scoped (Gemfile / composer vendor/).

set -euo pipefail

CHECK_ONLY=0
if [[ "${1:-}" == "--check" ]]; then
  CHECK_ONLY=1
elif [[ -n "${1:-}" ]]; then
  echo "Unknown argument: ${1}" >&2
  echo "Usage: $0 [--check]" >&2
  exit 2
fi

LOCAL_BIN="${HOME}/.local/bin"
GO_ROOT="${HOME}/.local/go"
GEM_STABLE_HOME="${HOME}/.local/share/gem-stable"
UV_STABLE_TOOLS="${HOME}/.local/share/uv/tools"

mkdir -p "$LOCAL_BIN"

SUDO_COMMANDS=()
MISSING_ESSENTIAL=()
declare -A TOOL_STATUS_MSG=()

note() { printf '  -> %s\n' "$*"; }
warn() { printf '  !! %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }

# ---------------------------------------------------------------------------
# go-services-engineer: go, gofmt
# Installed from the official tarball under ~/.local/go, symlinked into
# ~/.local/bin. No sudo, no shell-rc mutation.
# ---------------------------------------------------------------------------
install_go() {
  if have go && have gofmt; then
    TOOL_STATUS_MSG[go]="present ($(command -v go))"
    TOOL_STATUS_MSG[gofmt]="present ($(command -v gofmt))"
    return 0
  fi

  if [[ "$CHECK_ONLY" -eq 1 ]]; then
    TOOL_STATUS_MSG[go]="MISSING (--check: not installing)"
    TOOL_STATUS_MSG[gofmt]="MISSING (--check: not installing)"
    return 1
  fi

  local arch
  case "$(uname -m)" in
    x86_64) arch="amd64" ;;
    aarch64 | arm64) arch="arm64" ;;
    *)
      warn "unsupported architecture $(uname -m) for automated Go install"
      TOOL_STATUS_MSG[go]="MISSING (unsupported arch, install manually)"
      TOOL_STATUS_MSG[gofmt]="MISSING (unsupported arch, install manually)"
      return 1
      ;;
  esac

  local version filename url tmpdir
  version="$(curl -fsSL --max-time 10 'https://go.dev/VERSION?m=text' 2>/dev/null | head -1 || true)"
  if [[ -z "$version" ]]; then
    version="go1.27.0"
    warn "could not discover the latest Go version online, falling back to ${version}"
  fi

  filename="${version}.linux-${arch}.tar.gz"
  url="https://go.dev/dl/${filename}"
  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' RETURN

  note "downloading ${filename}"
  if ! curl -fsSL --max-time 180 -o "${tmpdir}/go.tar.gz" "$url"; then
    warn "failed to download ${url}"
    TOOL_STATUS_MSG[go]="MISSING (download failed)"
    TOOL_STATUS_MSG[gofmt]="MISSING (download failed)"
    return 1
  fi

  local sha256_expected sha256_actual
  # Prefer python3 for robust JSON parsing; fallback to grep/sed if unavailable.
  # NOTE: the manifest is a list of releases, each with a nested "files" list --
  # the target filename lives one level down, not on the release object itself.
  if command -v python3 >/dev/null 2>&1; then
    sha256_expected="$(curl -fsSL --max-time 20 'https://go.dev/dl/?mode=json&include=all' 2>/dev/null \
      | python3 -c "
import sys, json
data = json.load(sys.stdin)
target = '${filename}'
for release in data:
    for f in release.get('files', []):
        if f.get('filename') == target:
            print(f.get('sha256', ''))
            sys.exit(0)
" 2>/dev/null || true)"
  else
    sha256_expected="$(curl -fsSL --max-time 20 'https://go.dev/dl/?mode=json&include=all' 2>/dev/null \
      | grep -A4 "\"filename\": \"${filename}\"" | grep '"sha256"' | head -1 \
      | sed -E 's/.*"sha256": "([0-9a-f]+)".*/\1/' || true)"
  fi

  if [[ -n "$sha256_expected" ]]; then
    sha256_actual="$(sha256sum "${tmpdir}/go.tar.gz" | awk '{print $1}')"
    if [[ "$sha256_actual" != "$sha256_expected" ]]; then
      warn "checksum mismatch for ${filename}, aborting install"
      TOOL_STATUS_MSG[go]="MISSING (checksum mismatch)"
      TOOL_STATUS_MSG[gofmt]="MISSING (checksum mismatch)"
      return 1
    fi
  else
    warn "could not fetch the official checksum, proceeding without verification"
  fi

  rm -rf "$GO_ROOT"
  mkdir -p "$(dirname "$GO_ROOT")"
  tar -C "$(dirname "$GO_ROOT")" -xzf "${tmpdir}/go.tar.gz"
  ln -sf "${GO_ROOT}/bin/go" "${LOCAL_BIN}/go"
  ln -sf "${GO_ROOT}/bin/gofmt" "${LOCAL_BIN}/gofmt"
  hash -r
  note "installed ${version} to ${GO_ROOT}"
  TOOL_STATUS_MSG[go]="installed ($(command -v go))"
  TOOL_STATUS_MSG[gofmt]="installed ($(command -v gofmt))"
}

# ---------------------------------------------------------------------------
# ruby-rails-chatwoot-engineer: ruby, gem, bundle
# ruby/gem need apt (sudo) -- printed, never executed. bundler, once ruby is
# present, is installed into a stable gem dir (never the ambient
# XDG_DATA_HOME, which on this class of machine can be a VS Code snap path
# that disappears on snap refresh/cleanup).
# ---------------------------------------------------------------------------
install_bundler_stable() {
  mkdir -p "${GEM_STABLE_HOME}/stubs"
  note "installing bundler into a stable path (${GEM_STABLE_HOME}), independent of XDG_DATA_HOME"
  if ! gem install bundler --install-dir "$GEM_STABLE_HOME" --bindir "${GEM_STABLE_HOME}/stubs" --no-document >/dev/null 2>&1; then
    warn "gem install bundler failed"
    return 1
  fi

  cat >"${LOCAL_BIN}/bundle" <<WRAP
#!/usr/bin/env bash
export GEM_HOME="${GEM_STABLE_HOME}"
export GEM_PATH="\$GEM_HOME"
exec "\$GEM_HOME/stubs/bundle" "\$@"
WRAP
  cat >"${LOCAL_BIN}/bundler" <<WRAP
#!/usr/bin/env bash
export GEM_HOME="${GEM_STABLE_HOME}"
export GEM_PATH="\$GEM_HOME"
exec "\$GEM_HOME/stubs/bundler" "\$@"
WRAP
  chmod +x "${LOCAL_BIN}/bundle" "${LOCAL_BIN}/bundler"
  hash -r
}

check_ruby_stack() {
  if ! have ruby || ! have gem; then
    TOOL_STATUS_MSG[ruby]="MISSING"
    TOOL_STATUS_MSG[gem]="MISSING"
    TOOL_STATUS_MSG[bundle]="MISSING (blocked on ruby)"
    warn "ruby/gem missing, this needs sudo -- not running it automatically"
    SUDO_COMMANDS+=("sudo apt-get install -y ruby-full")
    return 1
  fi

  TOOL_STATUS_MSG[ruby]="present ($(ruby --version | awk '{print $1, $2}'))"
  TOOL_STATUS_MSG[gem]="present ($(gem --version))"

  if have bundle; then
    TOOL_STATUS_MSG[bundle]="present ($(command -v bundle))"
    return 0
  fi

  if [[ "$CHECK_ONLY" -eq 1 ]]; then
    TOOL_STATUS_MSG[bundle]="MISSING (--check: not installing)"
    return 1
  fi

  if install_bundler_stable; then
    TOOL_STATUS_MSG[bundle]="installed ($(command -v bundle))"
    return 0
  fi
  TOOL_STATUS_MSG[bundle]="MISSING (install failed)"
  return 1
}

# ---------------------------------------------------------------------------
# sql-postgres-engineer: sqlfluff, squawk
# Reinstalled (or repaired if already present under a snap path) into a
# stable UV_TOOL_DIR, with a plain symlink in ~/.local/bin pointing straight
# at the venv binary -- no dependency on ambient XDG_DATA_HOME.
# ---------------------------------------------------------------------------
install_sql_tool() {
  local tool="$1" package="$2"
  local target="${LOCAL_BIN}/${tool}"

  if have "$tool"; then
    local resolved
    resolved="$(readlink -f "$(command -v "$tool")" 2>/dev/null || command -v "$tool")"
    if [[ "$resolved" != *"/snap/"* ]]; then
      TOOL_STATUS_MSG[$tool]="present, stable (${resolved})"
      return 0
    fi
    warn "${tool} resolves under a snap path (${resolved}), repairing"
  fi

  if [[ "$CHECK_ONLY" -eq 1 ]]; then
    TOOL_STATUS_MSG[$tool]="MISSING or unstable (--check: not installing)"
    return 1
  fi

  if ! have uv; then
    warn "uv not found, cannot install ${package} into a stable path"
    TOOL_STATUS_MSG[$tool]="MISSING (uv not available)"
    return 1
  fi

  mkdir -p "$UV_STABLE_TOOLS"
  UV_TOOL_DIR="$UV_STABLE_TOOLS" uv tool uninstall "$package" >/dev/null 2>&1 || true
  if ! UV_TOOL_DIR="$UV_STABLE_TOOLS" uv tool install "$package" >/dev/null 2>&1; then
    warn "uv tool install ${package} failed"
    TOOL_STATUS_MSG[$tool]="MISSING (uv tool install failed)"
    return 1
  fi

  local realbin
  realbin="$(find "${UV_STABLE_TOOLS}/${package}/bin" -maxdepth 1 -name "$tool" -type f 2>/dev/null | head -1)"
  if [[ -z "$realbin" ]]; then
    warn "could not locate ${tool} inside ${UV_STABLE_TOOLS}/${package}"
    TOOL_STATUS_MSG[$tool]="MISSING (binary not found after install)"
    return 1
  fi
  ln -sf "$realbin" "$target"
  hash -r

  # uv also drops a launcher in its default (ambient XDG-derived) bin dir;
  # clean it up if it landed under a snap path so nothing shadows the stable one.
  local default_bin
  default_bin="$(uv tool dir --bin 2>/dev/null || true)"
  if [[ -n "$default_bin" && "$default_bin" == *"/snap/"* && -e "${default_bin}/${tool}" ]]; then
    rm -f "${default_bin}/${tool}"
    note "removed stray ${tool} shim from ${default_bin}"
  fi

  TOOL_STATUS_MSG[$tool]="installed, stable ($(readlink -f "$target"))"
}

# ---------------------------------------------------------------------------
# Tools that already work on this machine and are out of scope to reinstall
# or mutate: report status; if missing, print guidance instead of acting.
# ---------------------------------------------------------------------------
check_only_tool() {
  local tool="$1" hint="$2"
  if have "$tool"; then
    TOOL_STATUS_MSG[$tool]="present ($(command -v "$tool"))"
    return 0
  fi
  TOOL_STATUS_MSG[$tool]="MISSING (${hint})"
  return 1
}

# ---------------------------------------------------------------------------
# Run all checks / installs
# ---------------------------------------------------------------------------
echo "== omniforge-polyglot-forge :: gate tool bootstrap =="
if [[ "$CHECK_ONLY" -eq 1 ]]; then
  echo "(--check mode: report only, nothing will be installed)"
fi
echo

install_go || true
check_ruby_stack || true
install_sql_tool sqlfluff sqlfluff || true
install_sql_tool squawk squawk-cli || true

check_only_tool node "install via nvm: https://github.com/nvm-sh/nvm" || true
check_only_tool npx "ships with node" || true
check_only_tool bun "no-sudo installer: curl -fsSL https://bun.sh/install | bash" || true
check_only_tool ruff "pip install --user ruff" || true
check_only_tool mypy "pip install --user mypy" || true
check_only_tool pytest "pip install --user pytest" || true
check_only_tool cargo "no-sudo installer: https://sh.rustup.rs" || true
check_only_tool rustc "ships with cargo via rustup" || true
check_only_tool php "sudo apt-get install -y php-cli" || true
check_only_tool shellcheck "sudo apt-get install -y shellcheck" || true

# php and shellcheck need sudo if missing -- queue the command instead of running it
if ! have php; then
  SUDO_COMMANDS+=("sudo apt-get install -y php-cli")
fi
if ! have shellcheck; then
  SUDO_COMMANDS+=("sudo apt-get install -y shellcheck")
fi

# ---------------------------------------------------------------------------
# Report table
# ---------------------------------------------------------------------------
echo
printf '%-10s | %-8s | %-45s | %s\n' "TOOL" "AGENT(S)" "STATUS" ""
printf '%s\n' "-----------+----------+-----------------------------------------------+---"

report_row() {
  local tool="$1" agents="$2"
  local msg="${TOOL_STATUS_MSG[$tool]:-not checked}"
  printf '%-10s | %-8s | %s\n' "$tool" "$agents" "$msg"
  if have "$tool"; then
    return 0
  fi
  MISSING_ESSENTIAL+=("$tool")
  return 1
}

report_row node "ts-node,ts-react" || true
report_row npx "ts-node,ts-react" || true
report_row bun "ts-node,ts-react" || true
report_row ruff "py-fastapi,py-ai" || true
report_row mypy "py-fastapi,py-ai" || true
report_row pytest "py-fastapi,py-ai" || true
report_row cargo "rust-systems" || true
report_row rustc "rust-systems" || true
report_row php "php-laravel" || true
report_row shellcheck "bash-infra" || true
report_row go "go-services" || true
report_row gofmt "go-services" || true
report_row ruby "ruby-rails" || true
report_row gem "ruby-rails" || true
report_row bundle "ruby-rails" || true
report_row sqlfluff "sql-postgres" || true
report_row squawk "sql-postgres" || true

echo

if [[ ${#SUDO_COMMANDS[@]} -gt 0 ]]; then
  echo "The following commands need sudo and were NOT run automatically:"
  declare -A seen_cmds=()
  for cmd in "${SUDO_COMMANDS[@]}"; do
    if [[ -z "${seen_cmds[$cmd]:-}" ]]; then
      echo "  ${cmd}"
      seen_cmds[$cmd]=1
    fi
  done
  echo
fi

if [[ ${#MISSING_ESSENTIAL[@]} -gt 0 ]]; then
  echo "Missing gate tools: ${MISSING_ESSENTIAL[*]}"
  echo "Estado: pendencias — instale as ferramentas acima (via sudo, quando indicado) e rode este script de novo."
  exit 1
fi

echo "Estado: todos os gates dos dez agentes estao presentes."
exit 0