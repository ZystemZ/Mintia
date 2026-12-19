#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"
REPO="$(agent_repo deerflow)"
[[ -d "$REPO" ]] || agent_die "DeerFlow não instalado. Abra o menu de agentes e escolha Instalar/atualizar."

export OPENAI_API_BASE="$LOCAL_LLM_BASE_URL"
export OPENAI_BASE_URL="$LOCAL_LLM_BASE_URL"
export OPENAI_API_KEY="${OPENAI_API_KEY:-mintia-local}"
export MINTIA_PROJECT_ROOT="$DATA_ROOT"
cd "$REPO"
if [[ "${1:-}" == '--local' ]]; then
  shift
  VENV="/opt/ia/agents-venv/deerflow"
  NODE="/opt/ia/node/bin/node"
  [[ -x "$VENV/bin/python" ]] || agent_die 'Runtime Python do DeerFlow não está embutido.'
  [[ -x "$NODE" ]] || agent_die 'Runtime Node.js do DeerFlow não está embutido.'
  mkdir -p "$REPO/backend/.deer-flow" "$REPO/logs"
  export PYTHONPATH="$REPO/backend${PYTHONPATH:+:$PYTHONPATH}"
  export DEER_FLOW_PROJECT_ROOT="${DEER_FLOW_PROJECT_ROOT:-$REPO}"
  export DEER_FLOW_HOME="${DEER_FLOW_HOME:-$REPO/backend/.deer-flow}"
  export OPENAI_API_BASE="$LOCAL_LLM_BASE_URL"
  export OPENAI_BASE_URL="$LOCAL_LLM_BASE_URL"
  "$VENV/bin/python" -m uvicorn app.gateway.app:app --host 127.0.0.1 --port 8001 \
    >"$REPO/logs/gateway.log" 2>&1 &
  gateway_pid=$!
  "$NODE" "$REPO/frontend/node_modules/next/dist/bin/next" dev \
    --hostname 127.0.0.1 --port 3000 >"$REPO/logs/frontend.log" 2>&1 &
  frontend_pid=$!
  trap 'kill "$gateway_pid" "$frontend_pid" 2>/dev/null || true' EXIT INT TERM
  agent_log 'DeerFlow local iniciado: frontend http://127.0.0.1:3000 e gateway http://127.0.0.1:8001.'
  wait "$gateway_pid" "$frontend_pid"
  exit $?
fi
if command -v docker >/dev/null 2>&1; then
  agent_log 'Iniciando DeerFlow via Docker; a interface ficará em http://localhost:2026.'
  exec make docker-start "$@"
fi
agent_die 'DeerFlow recomenda Docker para o modo completo. Instale Docker ou execute este launcher com --local.'
