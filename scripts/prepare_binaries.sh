#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/work/sources"
OUT="$ROOT/ia/bin"
JOBS="${MINTIA_BUILD_JOBS:-1}"
mkdir -p "$SRC" "$OUT"

prepare_prebuilt() {
  local sd_url="${MINTIA_SD_BINARY_URL:-https://github.com/leejet/stable-diffusion.cpp/releases/download/master-1265-7138cbe/sd-master-7138cbe-bin-Linux-Ubuntu-24.04-x86_64.zip}"
  local llama_url="${MINTIA_LLAMAFILE_URL:-https://github.com/mozilla-ai/llamafile/releases/download/0.10.7/llamafile-0.10.7}"
  local archive="$SRC/stable-diffusion-linux-x86_64.zip"
  local extract="$SRC/stable-diffusion-prebuilt"
  mkdir -p "$extract"
  curl --fail --location --retry 5 --output "$archive" "$sd_url"
  unzip -oq "$archive" -d "$extract"
  local sd_cli
  sd_cli="$(find "$extract" -type f -name sd-cli -print -quit)"
  [[ -n "$sd_cli" ]] || { echo "sd-cli não encontrado no pacote pré-compilado" >&2; return 1; }
  cp -f "$sd_cli" "$OUT/sd-cli"
  curl --fail --location --retry 5 --output "$OUT/llamafile" "$llama_url"
  chmod 0755 "$OUT/sd-cli" "$OUT/llamafile"
}

if [[ "${MINTIA_PREBUILT:-1}" == "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl é necessário" >&2; exit 1; }
  command -v unzip >/dev/null 2>&1 || { echo "unzip é necessário" >&2; exit 1; }
  prepare_prebuilt
  printf 'Binários pré-compilados preparados em %s\n' "$OUT"
  exit 0
fi

cmake_build() {
  local repo="$1" target="$2" output="$3"
  local name
  name="$(basename "$repo" .git)"
  if [[ ! -d "$SRC/$name" ]]; then git clone --depth 1 "$repo" "$SRC/$name"; fi
  if [[ -f "$SRC/$name/.gitmodules" ]]; then
    git -C "$SRC/$name" submodule update --init --depth 1
  fi
  cmake -S "$SRC/$name" -B "$SRC/$name/build" -DCMAKE_BUILD_TYPE=Release -DGGML_NATIVE=OFF
  cmake --build "$SRC/$name/build" --config Release -j"$JOBS" --target "$target"
  cp -f "$SRC/$name/build/bin/$output" "$OUT/$output"
  chmod 0755 "$OUT/$output"
}

cmake_build "https://github.com/ggml-org/llama.cpp.git" llama-server llama-server
cmake_build "https://github.com/leejet/stable-diffusion.cpp.git" sd-cli sd-cli
printf 'Binários preparados em %s\n' "$OUT"
