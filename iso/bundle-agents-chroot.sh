#!/usr/bin/env bash
set -Eeuo pipefail
export HOME=/root
ROOT=/opt/ia
SRC="$ROOT/agents-src"
VENV="$ROOT/agents-venv"
CACHE=/tmp/mintia-agent-cache
mkdir -p "$SRC" "$VENV" "$CACHE"

PYTHON313="${MINTIA_BUNDLE_PYTHON:-}"
if [[ -z "$PYTHON313" ]]; then
  for candidate in /opt/ia/python/bin/python3.13 /usr/bin/python3.13 /usr/local/bin/python3.13; do
    if [[ -x "$candidate" ]] && [[ "$("$candidate" -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")' 2>/dev/null || true)" == 3.13 ]]; then
      PYTHON313="$candidate"
      break
    fi
  done
fi
[[ -n "$PYTHON313" ]] || { echo 'ERRO: o bundle offline exige Python 3.13; python3 padrão não será usado.' >&2; exit 1; }

fetch_tarball() {
  local name="$1" url="$2" target="$3"
  local archive="$CACHE/$name.tar.gz"
  curl --fail --location --retry 5 --retry-delay 3 --output "$archive" "$url"
  rm -rf "$target" "$CACHE/extract-$name"
  mkdir -p "$CACHE/extract-$name"
  tar -xzf "$archive" -C "$CACHE/extract-$name"
  local top
  top="$(find "$CACHE/extract-$name" -mindepth 1 -maxdepth 1 -type d -print -quit)"
  [[ -n "$top" ]] || { echo "tarball sem diretório: $name" >&2; exit 1; }
  mv "$top" "$target"
}

# Node.js oficial x86_64, sem apt/npm do sistema.
NODE_VERSION="22.14.0"
if [[ ! -x "$ROOT/node/bin/node" ]]; then
  fetch_tarball node "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.gz" "$ROOT/node"
fi
ln -sf "$ROOT/node/bin/node" /usr/local/bin/node
export PATH="$ROOT/node/bin:$PATH"

# Fontes oficiais sem depender de git no rootfs.
fetch_tarball openmanus https://codeload.github.com/FoundationAgents/OpenManus/tar.gz/refs/heads/main "$SRC/openmanus"
fetch_tarball hermes https://codeload.github.com/NousResearch/hermes-agent/tar.gz/refs/heads/main "$SRC/hermes"
fetch_tarball deerflow https://codeload.github.com/bytedance/deer-flow/tar.gz/refs/heads/main "$SRC/deerflow"

install_python_env() {
  local name="$1" dir="$2"
  local env="$VENV/$name"
  rm -rf "$env"
  "$PYTHON313" -m venv --copies --without-pip "$env"
  curl --fail --location --retry 5 --output "$CACHE/get-pip.py" https://bootstrap.pypa.io/get-pip.py
  "$env/bin/python" "$CACHE/get-pip.py" --no-cache-dir
  "$env/bin/python" -m pip install --no-cache-dir --upgrade wheel setuptools
  if [[ "$name" == openmanus && -f "$dir/requirements.txt" ]]; then
    "$env/bin/python" -m pip install --no-cache-dir --only-binary=:all: 'pydantic>=2.10.6,<3' 'pydantic_core>=2.27.2' 'tiktoken>=0.12.0' 'html2text>=2025.4.15' 'pillow>=11.3.0'
    grep -Ev '^(pydantic|pydantic_core|tiktoken|html2text|pillow|browsergym|gymnasium|playwright)([<=>~!]|$)' "$dir/requirements.txt" \
      | sed -E 's/[<=>~!].*$//; s/;.*$//' \
      > "$CACHE/openmanus-requirements.txt"
    "$env/bin/python" -m pip install --no-cache-dir --only-binary=:all: -r "$CACHE/openmanus-requirements.txt"
    "$env/bin/python" -m pip install --no-cache-dir --only-binary=:all: greenlet playwright
  elif [[ "$name" == hermes && -f "$dir/pyproject.toml" ]]; then
    "$env/bin/python" -m pip install --no-cache-dir -e "$dir"
  fi
}

install_python_env openmanus "$SRC/openmanus"
install_python_env hermes "$SRC/hermes"

# DeerFlow upstream usa um workspace flat-layout que não pode ser instalado
# como pacote raiz pelo setuptools. Instale os pacotes workspace e exponha o
# backend como código local via .pth; assim o runtime não precisa de uv/git.
if [[ -f "$SRC/deerflow/backend/pyproject.toml" ]]; then
  env="$VENV/deerflow"
  rm -rf "$env"
  "$PYTHON313" -m venv --copies --without-pip "$env"
  "$env/bin/python" "$CACHE/get-pip.py" --no-cache-dir
  "$env/bin/python" -m pip install --no-cache-dir --upgrade wheel setuptools
  "$env/bin/python" -m pip install --no-cache-dir --only-binary=:all: \
    -e "$SRC/deerflow/backend/packages/extension-api" \
    -e "$SRC/deerflow/backend/packages/harness"
  "$env/bin/python" -m pip install --no-cache-dir --only-binary=:all: \
    fastapi httpx 'websockets>=16,<17' python-multipart 'sse-starlette>=2.1' \
    uvicorn lark-oapi slack-sdk python-telegram-bot markdown-to-mrkdwn \
    wecom-aibot-python-sdk dingtalk-stream bcrypt pyjwt email-validator \
    e2b-code-interpreter
  site="$($env/bin/python -c 'import site; print(site.getsitepackages()[0])')"
  printf '%s\n' "$SRC/deerflow/backend" > "$site/mintia_deerflow_backend.pth"
fi

rm -rf "$CACHE"
cat > "$ROOT/AGENTS_OFFLINE_STATUS.txt" <<STATUS
Mintia offline agents bundle

OpenManus source: $SRC/openmanus
OpenManus Python: $VENV/openmanus
Hermes source: $SRC/hermes
Hermes Python: $VENV/hermes
DeerFlow source: $SRC/deerflow
DeerFlow Python: $VENV/deerflow
Node.js: $ROOT/node

All bundled agent runtimes are local. Model weights are expected in IA_DATA/MODELS_OFFLINE.
Default local LLM endpoint: http://127.0.0.1:8080/v1
STATUS
