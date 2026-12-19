#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"
MODEL="$MODEL_ROOT/code/qwen2.5-coder-7b-instruct-q4_k_m.gguf"
require_model "$MODEL"

llama_server="$(find_executable llama-server || find_executable llamafile || true)"
[[ -n "$llama_server" ]] || die "llama-server/llamafile não encontrado. Coloque o binário em /opt/ia/bin ou instale llama.cpp."
show_hardware
log "Servidor de programação em http://127.0.0.1:8080"
log "Use Ctrl+C para encerrar."
if [[ "$(basename "$llama_server")" == "llamafile" ]]; then
  run_from_noexec "$llama_server" --server -m "$MODEL" -c 8192 --host 127.0.0.1 --port 8080
else
  run_from_noexec "$llama_server" -m "$MODEL" -c 8192 --host 127.0.0.1 --port 8080 --jinja --cont-batching
fi
