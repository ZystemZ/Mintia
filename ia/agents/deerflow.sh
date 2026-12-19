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
  exec make dev "$@"
fi
if command -v docker >/dev/null 2>&1; then
  agent_log 'Iniciando DeerFlow via Docker; a interface ficará em http://localhost:2026.'
  exec make docker-start "$@"
fi
agent_die 'DeerFlow recomenda Docker para o modo completo. Instale Docker ou execute este launcher com --local.'
