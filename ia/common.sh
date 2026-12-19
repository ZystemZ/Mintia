#!/usr/bin/env bash
set -Eeuo pipefail

MINTIA_ROOT="${MINTIA_ROOT:-/opt/ia}"
DATA_ROOT="${MINTIA_DATA_ROOT:-}"

if [[ -z "$DATA_ROOT" ]]; then
  for candidate in "$HOME/Mintia" "/media/$USER/IA_DATA" "/media/$USER/Mintia" "/mnt/IA_DATA" "/mnt/Mintia" "/run/mintia"; do
    if [[ -d "$candidate" && -w "$candidate" ]]; then DATA_ROOT="$candidate"; break; fi
  done
fi
DATA_ROOT="${DATA_ROOT:-$HOME/Mintia}"
MODEL_ROOT="${MINTIA_MODEL_ROOT:-$DATA_ROOT/models}"
OUTPUT_ROOT="${MINTIA_OUTPUT_ROOT:-$DATA_ROOT/outputs}"
OFFLINE_MODEL_ROOT="${MINTIA_OFFLINE_MODEL_ROOT:-$DATA_ROOT/MODELS_OFFLINE}"
BIN_ROOT="${MINTIA_BIN_ROOT:-$HOME/bin}"

mkdir -p "$MODEL_ROOT" "$OUTPUT_ROOT" "$OFFLINE_MODEL_ROOT" "$BIN_ROOT"

if [[ ! -f "$OFFLINE_MODEL_ROOT/LEIA-ME.txt" ]]; then
  cat > "$OFFLINE_MODEL_ROOT/LEIA-ME.txt" <<'EOF'
MODELS_OFFLINE — Mintia

Copie arquivos de modelo GGUF, safetensors ou outros pesos para esta pasta usando
Windows ou Linux. Ao iniciar o Mintia, os arquivos serão copiados para a área
principal de modelos, mantendo a mesma estrutura de subpastas.

Exemplos:
  MODELS_OFFLINE/code/modelo.gguf          -> models/code/modelo.gguf
  MODELS_OFFLINE/image/imagem.safetensors  -> models/image/imagem.safetensors
  MODELS_OFFLINE/video/arquivo.gguf        -> models/video/arquivo.gguf

A cópia é incremental e não substitui modelos já ativos.
EOF
fi

log() { printf '[Mintia] %s\n' "$*"; }
warn() { printf '[Mintia][aviso] %s\n' "$*" >&2; }
die() { printf '[Mintia][erro] %s\n' "$*" >&2; exit 1; }

find_executable() {
  local name="$1"
  if command -v "$name" >/dev/null 2>&1; then command -v "$name"; return 0; fi
  if [[ -x "$MINTIA_ROOT/bin/$name" ]]; then printf '%s\n' "$MINTIA_ROOT/bin/$name"; return 0; fi
  if [[ -x "$MINTIA_ROOT/$name" ]]; then printf '%s\n' "$MINTIA_ROOT/$name"; return 0; fi
  return 1
}

run_from_noexec() {
  local source="$1"; shift
  if [[ -x "$source" ]]; then "$source" "$@"; return; fi
  local target
  target="$BIN_ROOT/$(basename "$source")"
  if [[ ! -x "$target" || "$source" -nt "$target" ]]; then cp -f "$source" "$target"; chmod 700 "$target"; fi
  "$target" "$@"
}

sync_offline_models() {
  local source="$OFFLINE_MODEL_ROOT" target="$MODEL_ROOT"
  [[ -d "$source" ]] || return 0
  if command -v rsync >/dev/null 2>&1; then
    rsync -a --ignore-existing --exclude='LEIA-ME.txt' "$source/" "$target/"
  else
    while IFS= read -r -d '' file; do
      local relative destination
      relative="${file#"$source"/}"
      destination="$target/$relative"
      if [[ ! -e "$destination" ]]; then
        mkdir -p "$(dirname "$destination")"
        cp -f "$file" "$destination"
      fi
    done < <(find "$source" -type f ! -name 'LEIA-ME.txt' -print0)
  fi
}

require_model() {
  local path="$1"
  [[ -f "$path" ]] || die "Modelo ausente: $path. Copie-o para $OFFLINE_MODEL_ROOT ou execute baixar_modelos.sh."
}

show_hardware() {
  log "CPU: $(nproc) threads"
  log "RAM: $(awk '/MemTotal/ {printf "%.1f GiB", $2/1024/1024}' /proc/meminfo)"
  if command -v nvidia-smi >/dev/null 2>&1; then nvidia-smi --query-gpu=name,memory.total --format=csv,noheader || true; else warn "GPU NVIDIA não detectada; as ferramentas usarão CPU ou backend disponível."; fi
  log "Modelos offline: $OFFLINE_MODEL_ROOT"
}

sync_offline_models
