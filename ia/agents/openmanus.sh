#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"
REPO="$(agent_repo openmanus)"
PYTHON="$AGENTS_VENV/openmanus/bin/python"
[[ -x "$PYTHON" && -f "$REPO/main.py" ]] || agent_die "OpenManus não instalado. Abra o menu de agentes e escolha Instalar/atualizar."

export OPENAI_API_BASE="$LOCAL_LLM_BASE_URL"
export OPENAI_BASE_URL="$LOCAL_LLM_BASE_URL"
export OPENAI_API_KEY="${OPENAI_API_KEY:-mintia-local}"
export MINTIA_PROJECT_ROOT="$DATA_ROOT"
cd "$REPO"
exec "$PYTHON" main.py "$@"
