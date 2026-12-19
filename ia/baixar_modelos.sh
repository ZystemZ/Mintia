#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

command -v curl >/dev/null 2>&1 || die "curl é necessário."
mkdir -p "$MODEL_ROOT/code" "$MODEL_ROOT/image" "$MODEL_ROOT/video/diffusion_models" "$MODEL_ROOT/video/vae" "$MODEL_ROOT/video/text_encoders"

need_space_gib=18
free_gib=$(df -Pk "$MODEL_ROOT" | awk 'NR==2 {printf "%d", $4/1024/1024}')
(( free_gib >= need_space_gib )) || die "Espaço insuficiente. Necessário pelo menos ${need_space_gib} GiB livres; disponível: ${free_gib} GiB."

fetch() {
  local url="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  log "Baixando $(basename "$dest")"
  curl --fail --location --continue-at - --retry 5 --retry-delay 3 --output "$dest" "$url"
}

# O repositório oficial pode publicar arquivos GGUF divididos. Defina QWEN_URL
# para um espelho/arquivo único compatível se a versão escolhida for particionada.
qwen_url="${QWEN_URL:-https://huggingface.co/Qwen/Qwen2.5-Coder-7B-Instruct-GGUF/resolve/main/qwen2.5-coder-7b-instruct-q4_k_m.gguf?download=true}"
fetch "$qwen_url" "$MODEL_ROOT/code/qwen2.5-coder-7b-instruct-q4_k_m.gguf"
fetch "${SD_TURBO_URL:-https://huggingface.co/stabilityai/sd-turbo/resolve/main/sd_turbo.safetensors?download=true}" "$MODEL_ROOT/image/sd_turbo.safetensors"
fetch "${WAN_DIFFUSION_URL:-https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/diffusion_models/wan2.1_t2v_1.3B_fp16.safetensors?download=true}" "$MODEL_ROOT/video/diffusion_models/wan2.1_t2v_1.3B_fp16.safetensors"
fetch "${WAN_VAE_URL:-https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors?download=true}" "$MODEL_ROOT/video/vae/wan_2.1_vae.safetensors"
fetch "${WAN_T5_URL:-https://huggingface.co/city96/umt5-xxl-encoder-gguf/resolve/main/umt5-xxl-encoder-Q8_0.gguf?download=true}" "$MODEL_ROOT/video/text_encoders/umt5-xxl-encoder-Q8_0.gguf"

log "Modelos baixados em: $MODEL_ROOT"
