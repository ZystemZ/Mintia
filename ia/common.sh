#!/usr/bin/env bash
set -Eeuo pipefail

MINTIA_ROOT="${MINTIA_ROOT:-/opt/ia}"
DATA_ROOT="${MINTIA_DATA_ROOT:-}"

if [[ -z "$DATA_ROOT" ]]; then
  for candidate in "$HOME/Mintia" "/media/$USER/Mintia" "/mnt/Mintia" "/run/mintia"; do
    if [[ -d "$candidate" ]]; then DATA_ROOT="$candidate"; break; fi
  done
fi
DATA_ROOT="${DATA_ROOT:-$HOME/Mintia}"
MODEL_ROOT="${MINTIA_MODEL_ROOT:-$DATA_ROOT/models}"
OUTPUT_ROOT="${MINTIA_OUTPUT_ROOT:-$DATA_ROOT/outputs}"
BIN_ROOT="${MINTIA_BIN_ROOT:-$HOME/bin}"

mkdir -p "$MODEL_ROOT" "$OUTPUT_ROOT" "$BIN_ROOT"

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

require_model() {
  local path="$1"
  [[ -f "$path" ]] || die "Modelo ausente: $path. Execute baixar_modelos.sh ou ajuste MINTIA_MODEL_ROOT."
}

show_hardware() {
  log "CPU: $(nproc) threads"
  log "RAM: $(awk '/MemTotal/ {printf "%.1f GiB", $2/1024/1024}' /proc/meminfo)"
  if command -v nvidia-smi >/dev/null 2>&1; then nvidia-smi --query-gpu=name,memory.total --format=csv,noheader || true; else warn "GPU NVIDIA não detectada; as ferramentas usarão CPU ou backend disponível."; fi
}
