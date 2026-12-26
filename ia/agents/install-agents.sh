#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

PYTHON_REQUEST="${MINTIA_BOOTSTRAP_PYTHON:-}"
ASSUME_YES=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --python) PYTHON_REQUEST="$2"; shift 2 ;;
    --yes) ASSUME_YES=1; shift ;;
    *) agent_die "Opção desconhecida: $1" ;;
  esac
done

clone_or_update() {
  local name="$1" url="$2" dir
  dir="$(agent_repo "$name")"
  if [[ -d "$dir" && ( -f "$dir/main.py" || -f "$dir/pyproject.toml" || -f "$dir/package.json" ) ]]; then
    agent_log "$name já está disponível localmente em $dir"
  elif [[ -d "$dir/.git" ]]; then
    agent_log "Atualizando $name"
    git -C "$dir" pull --ff-only || agent_warn "Não foi possível atualizar $name; mantendo a versão local."
  else
    mkdir -p "$(dirname "$dir")"
    agent_log "Baixando $name em $dir"
    git clone --depth 1 "$url" "$dir"
  fi
}

python_version() {
  "$1" -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")' 2>/dev/null || true
}

resolve_python313() {
  local candidate="$PYTHON_REQUEST" version uv
  if [[ -n "$candidate" && -x "$candidate" && "$candidate" != */uv ]]; then
    version="$(python_version "$candidate")"
    [[ "$version" == 3.13 ]] && { printf '%s\n' "$candidate"; return 0; }
  fi
  for candidate in /opt/ia/python/bin/python3.13 /usr/bin/python3.13 /usr/local/bin/python3.13; do
    if [[ -x "$candidate" && "$(python_version "$candidate")" == 3.13 ]]; then
      printf '%s\n' "$candidate"; return 0
    fi
  done
  if [[ "$PYTHON_REQUEST" == */uv && -x "$PYTHON_REQUEST" ]]; then
    printf '%s\n' "$PYTHON_REQUEST"; return 0
  fi
  command -v uv >/dev/null 2>&1 && { command -v uv; return 0; }
  agent_die 'Python 3.13 não encontrado. Execute o ícone Instalar/Atualizar para instalar as dependências do sistema.'
}

make_venv() {
  local name="$1" dir="$2" resolver="$3" venv="$AGENTS_VENV/$name" python
  python="$(resolve_python313)"
  if [[ -x "$venv/bin/python" && "$(python_version "$venv/bin/python")" != 3.13 ]]; then
    agent_log "Recriando $name: a versão existente não é Python 3.13"
    rm -rf "$venv"
  fi
  if [[ ! -x "$venv/bin/python" ]]; then
    mkdir -p "$AGENTS_VENV"
    if [[ "$python" == */uv || "$(basename "$python")" == uv ]]; then
      "$python" venv --python 3.13 "$venv"
    else
      "$python" -m venv "$venv"
    fi
  fi
  python="$venv/bin/python"
  [[ "$(python_version "$python")" == 3.13 ]] || agent_die "$name não conseguiu criar um ambiente Python 3.13."
  "$python" -m pip install --upgrade pip wheel setuptools
  case "$resolver" in
    requirements)
      if [[ -f "$dir/requirements.txt" ]]; then
        "$python" -m pip install --prefer-binary -r "$dir/requirements.txt"
      fi
      ;;
    editable)
      [[ -f "$dir/pyproject.toml" ]] && "$python" -m pip install --prefer-binary -e "$dir"
      ;;
  esac
}

write_openmanus_config() {
  local dir; dir="$(agent_repo openmanus)"
  mkdir -p "$dir/config"
  cat > "$dir/config/config.toml" <<EOF
[llm]
model = "$LOCAL_LLM_MODEL"
base_url = "$LOCAL_LLM_BASE_URL"
api_key = "mintia-local"
max_tokens = 4096
temperature = 0.0
EOF
}

write_hermes_config() {
  cat > "$AGENTS_CONFIG/hermes.env" <<EOF
export HERMES_PROVIDER="openai"
export OPENAI_API_BASE="$LOCAL_LLM_BASE_URL"
export OPENAI_BASE_URL="$LOCAL_LLM_BASE_URL"
export OPENAI_API_KEY="mintia-local"
export HERMES_MODEL="$LOCAL_LLM_MODEL"
EOF
}

write_deerflow_config() {
  local dir; dir="$(agent_repo deerflow)"
  [[ -f "$dir/.env.example" && ! -f "$dir/.env" ]] && cp "$dir/.env.example" "$dir/.env"
  cat > "$AGENTS_CONFIG/deerflow.env" <<EOF
export MINTIA_LLM_BASE_URL="$LOCAL_LLM_BASE_URL"
export MINTIA_LLM_MODEL="$LOCAL_LLM_MODEL"
export OPENAI_API_BASE="$LOCAL_LLM_BASE_URL"
export OPENAI_BASE_URL="$LOCAL_LLM_BASE_URL"
export OPENAI_API_KEY="mintia-local"
EOF
}

prepare_deerflow_runtime() {
  local dir python site
  dir="$(agent_repo deerflow)"
  python="$AGENTS_VENV/deerflow/bin/python"
  [[ -x "$python" ]] || return 0
  "$python" -m pip install --prefer-binary \
    fastapi httpx 'websockets>=16,<17' python-multipart 'sse-starlette>=2.1' uvicorn
  if [[ -f "$dir/backend/packages/extension-api/pyproject.toml" ]]; then
    "$python" -m pip install --prefer-binary -e "$dir/backend/packages/extension-api" || agent_warn 'extension-api do DeerFlow não foi instalado.'
  fi
  if [[ -f "$dir/backend/packages/harness/pyproject.toml" ]]; then
    "$python" -m pip install --prefer-binary -e "$dir/backend/packages/harness" || agent_warn 'harness do DeerFlow não foi instalado.'
  fi
  site="$($python -c 'import site; print(site.getsitepackages()[0])')"
  printf '%s\n' "$dir/backend" > "$site/mintia_deerflow_backend.pth"
}

PYTHON313="$(resolve_python313)"
clone_or_update openmanus https://github.com/FoundationAgents/OpenManus.git
make_venv openmanus "$(agent_repo openmanus)" requirements
write_openmanus_config

clone_or_update hermes https://github.com/NousResearch/hermes-agent.git
make_venv hermes "$(agent_repo hermes)" editable
write_hermes_config

clone_or_update deerflow https://github.com/bytedance/deer-flow.git
# O frontend Node e o backend podem já estar embutidos; a dependência crítica é
# garantir que qualquer backend Python persistente use 3.13.
if [[ -f "$(agent_repo deerflow)/backend/pyproject.toml" ]]; then
  make_venv deerflow "$(agent_repo deerflow)/backend" editable || agent_warn 'Backend DeerFlow não foi empacotado pelo upstream; mantendo o runtime local embutido.'
  prepare_deerflow_runtime
fi
write_deerflow_config

mkdir -p "$AGENTS_ROOT"
printf 'Python 3.13\n' > "$AGENTS_ROOT/.python313-ready"
agent_log 'Agentes preparados com validação Python 3.13 e dependências compatíveis.'
agent_log "Arquivos persistentes: $AGENTS_ROOT"
