#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"
PROMPT="${1:-a cinematic sunrise over a quiet mountain lake}"
DIFFUSION="$MODEL_ROOT/video/diffusion_models/wan2.1_t2v_1.3B_fp16.safetensors"
VAE="$MODEL_ROOT/video/vae/wan_2.1_vae.safetensors"
T5="$MODEL_ROOT/video/text_encoders/umt5-xxl-encoder-Q8_0.gguf"
require_model "$DIFFUSION"; require_model "$VAE"; require_model "$T5"
sd_cli="$(find_executable sd-cli || true)"
[[ -n "$sd_cli" ]] || die "sd-cli não encontrado. Coloque o binário em /opt/ia/bin."
out="$OUTPUT_ROOT/video-$(date +%Y%m%d-%H%M%S).avi"
show_hardware
warn "Vídeo em CPU pode levar muito tempo. A GPU RTX 3060 12 GB é o perfil recomendado."
run_from_noexec "$sd_cli" -M vid_gen --diffusion-model "$DIFFUSION" --vae "$VAE" --t5xxl "$T5" -p "$PROMPT" --cfg-scale 6.0 --sampling-method euler --flow-shift 3.0 -W 832 -H 480 --video-frames 33 --offload-to-cpu -o "$out" -v
log "Vídeo criado: $out"
