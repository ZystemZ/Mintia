#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"
REPO="$(agent_repo hermes)"
HERMES="$AGENTS_VENV/hermes/bin/hermes"
if [[ ! -x "$HERMES" ]]; then
  HERMES="$REPO/.venv/bin/hermes"
fi
[[ -x "$HERMES" ]] || agent_die "Hermes Agent não instalado. Abra o menu de agentes e escolha Instalar/atualizar."

export OPENAI_API_BASE="$LOCAL_LLM_BASE_URL"
export OPENAI_BASE_URL="$LOCAL_LLM_BASE_URL"
export OPENAI_API_KEY="${OPENAI_API_KEY:-mintia-local}"
export HERMES_MODEL="$LOCAL_LLM_MODEL"
export HERMES_HOME="$AGENTS_ROOT/hermes-home"
mkdir -p "$HERMES_HOME"
cd "$DATA_ROOT"
exec "$HERMES" "$@"
