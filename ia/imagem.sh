#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"
PROMPT="${1:-a cinematic futuristic laboratory, detailed, high quality}"
MODEL="$MODEL_ROOT/image/sd_turbo.safetensors"
require_model "$MODEL"
sd_cli="$(find_executable sd-cli || true)"
[[ -n "$sd_cli" ]] || die "sd-cli não encontrado. Coloque o binário em /opt/ia/bin."
out="$OUTPUT_ROOT/image-$(date +%Y%m%d-%H%M%S).png"
show_hardware
run_from_noexec "$sd_cli" -m "$MODEL" -p "$PROMPT" -W 512 -H 512 -s 4 --cfg-scale 1.0 -o "$out"
log "Imagem criada: $out"
