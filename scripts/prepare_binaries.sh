#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/work/sources"
OUT="$ROOT/ia/bin"
JOBS="${MINTIA_BUILD_JOBS:-1}"
mkdir -p "$SRC" "$OUT"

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
