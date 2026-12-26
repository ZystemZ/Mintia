#!/usr/bin/env bash
set -Eeuo pipefail

AGENT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$AGENT_DIR/../common.sh"

AGENTS_ROOT="${MINTIA_AGENTS_ROOT:-$DATA_ROOT/agents}"
BUNDLED_AGENTS_ROOT="$MINTIA_ROOT"
if [[ "${MINTIA_PERSISTENT_AGENTS:-}" == 1 || -f "$AGENTS_ROOT/.python313-ready" ]]; then
  if [[ -d "$AGENTS_ROOT/src" && -n "$(find "$AGENTS_ROOT/src" -mindepth 1 -maxdepth 1 -type d -print -quit 2>/dev/null)" ]]; then
    AGENTS_SRC="$AGENTS_ROOT/src"
  else
    AGENTS_SRC="$BUNDLED_AGENTS_ROOT/agents-src"
  fi
  AGENTS_VENV="$AGENTS_ROOT/venvs"
elif [[ -d "$BUNDLED_AGENTS_ROOT/agents-src" ]]; then
  AGENTS_SRC="$BUNDLED_AGENTS_ROOT/agents-src"
  AGENTS_VENV="$BUNDLED_AGENTS_ROOT/agents-venv"
  # A ISO antiga pode conter venvs criados pelo python3 padrão (por exemplo,
  # 3.14). Nunca execute esse runtime: force a instalação persistente 3.13.
  bundled_python="$AGENTS_VENV/openmanus/bin/python"
  if [[ -x "$bundled_python" && "$("$bundled_python" -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")' 2>/dev/null || true)" != 3.13 ]]; then
    AGENTS_VENV="$AGENTS_ROOT/venvs"
  fi
else
  AGENTS_SRC="$AGENTS_ROOT/src"
  AGENTS_VENV="$AGENTS_ROOT/venvs"
fi
AGENTS_CONFIG="$AGENTS_ROOT/config"
export LOCAL_LLM_BASE_URL="${MINTIA_LLM_BASE_URL:-http://127.0.0.1:8080/v1}"
export LOCAL_LLM_MODEL="${MINTIA_LLM_MODEL:-qwen2.5-coder}"
export OPENMANUS_URL="${MINTIA_OPENMANUS_URL:-http://127.0.0.1:8081}"
export HERMES_URL="${MINTIA_HERMES_URL:-http://127.0.0.1:8082}"
export DEERFLOW_URL="${MINTIA_DEERFLOW_URL:-http://127.0.0.1:2026}"

mkdir -p "$AGENTS_SRC" "$AGENTS_VENV" "$AGENTS_CONFIG"
if [[ -f "$AGENTS_CONFIG/mintia.env" ]]; then
  # shellcheck disable=SC1090
  source "$AGENTS_CONFIG/mintia.env"
fi

agent_log() { printf '[Mintia Agents] %s\n' "$*"; }
agent_warn() { printf '[Mintia Agents][aviso] %s\n' "$*" >&2; }
agent_die() { printf '[Mintia Agents][erro] %s\n' "$*" >&2; exit 1; }

agent_python() {
  local name="$1"; shift
  local python="$AGENTS_VENV/$name/bin/python"
  [[ -x "$python" ]] || agent_die "Ambiente do agente '$name' não instalado. Use 'Instalar/atualizar agentes'."
  "$python" "$@"
}

agent_repo() {
  local name="$1"
  printf '%s/%s\n' "$AGENTS_SRC" "$name"
}

agent_status() {
  local name="$1" repo
  repo="$(agent_repo "$name")"
  if [[ -d "$repo" ]]; then
    printf 'instalado em %s' "$repo"
  else
    printf 'não instalado'
  fi
}

ensure_config_dir() { mkdir -p "$AGENTS_CONFIG"; }
