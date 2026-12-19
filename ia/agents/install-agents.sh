#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

command -v git >/dev/null 2>&1 || agent_die 'git não está instalado.'
command -v python3 >/dev/null 2>&1 || agent_die 'python3 não está instalado.'

clone_or_update() {
  local name="$1" url="$2" dir
  dir="$(agent_repo "$name")"
  if [[ -d "$dir/.git" ]]; then
    agent_log "Atualizando $name"
    git -C "$dir" pull --ff-only || agent_warn "Não foi possível atualizar $name; mantendo a versão local."
  else
    agent_log "Baixando $name em $dir"
    git clone --depth 1 "$url" "$dir"
  fi
}

make_venv() {
  local name="$1" dir="$2"
  local python="$AGENTS_VENV/$name/bin/python"
  if [[ ! -x "$python" ]]; then
    python3 -m venv "$AGENTS_VENV/$name"
  fi
  "$python" -m pip install --upgrade pip wheel
  case "$name" in
    openmanus)
      [[ -f "$dir/requirements.txt" ]] && "$python" -m pip install -r "$dir/requirements.txt"
      ;;
    hermes)
      [[ -f "$dir/pyproject.toml" ]] && "$python" -m pip install -e "$dir"
      ;;
    deerflow)
      agent_warn 'DeerFlow usa o bootstrap oficial make setup/Docker; o ambiente Python local não é instalado automaticamente.'
      ;;
  esac
}

write_openmanus_config() {
  local dir
  dir="$(agent_repo openmanus)"
  mkdir -p "$dir/config"
  cat > "$dir/config/config.toml" <<EOF
[llm]
model = "$LOCAL_LLM_MODEL"
base_url = "$LOCAL_LLM_BASE_URL"
api_key = "mintia-local"
max_tokens = 4096
temperature = 0.0
EOF
  cat > "$AGENTS_CONFIG/openmanus.env" <<EOF
# Configuração Mintia para OpenManus
export MINTIA_LLM_BASE_URL="$LOCAL_LLM_BASE_URL"
export MINTIA_LLM_MODEL="$LOCAL_LLM_MODEL"
export MINTIA_OPENMANUS_URL="$OPENMANUS_URL"
export MINTIA_HERMES_URL="$HERMES_URL"
export MINTIA_DEERFLOW_URL="$DEERFLOW_URL"
EOF
}

write_hermes_config() {
  cat > "$AGENTS_CONFIG/hermes.env" <<EOF
# Configuração Mintia para Hermes Agent
export HERMES_PROVIDER="openai"
export OPENAI_API_BASE="$LOCAL_LLM_BASE_URL"
export OPENAI_BASE_URL="$LOCAL_LLM_BASE_URL"
export OPENAI_API_KEY="mintia-local"
export HERMES_MODEL="$LOCAL_LLM_MODEL"
export MINTIA_HERMES_URL="$HERMES_URL"
EOF
}

write_deerflow_config() {
  local dir
  dir="$(agent_repo deerflow)"
  [[ -f "$dir/.env.example" && ! -f "$dir/.env" ]] && cp "$dir/.env.example" "$dir/.env"
  cat > "$AGENTS_CONFIG/deerflow.env" <<EOF
# Configuração Mintia para DeerFlow
export MINTIA_LLM_BASE_URL="$LOCAL_LLM_BASE_URL"
export MINTIA_LLM_MODEL="$LOCAL_LLM_MODEL"
export OPENAI_API_BASE="$LOCAL_LLM_BASE_URL"
export OPENAI_BASE_URL="$LOCAL_LLM_BASE_URL"
export OPENAI_API_KEY="mintia-local"
export MINTIA_DEERFLOW_URL="$DEERFLOW_URL"
EOF
}

clone_or_update openmanus https://github.com/FoundationAgents/OpenManus.git
make_venv openmanus "$(agent_repo openmanus)"
write_openmanus_config

clone_or_update hermes https://github.com/NousResearch/hermes-agent.git
make_venv hermes "$(agent_repo hermes)"
write_hermes_config

clone_or_update deerflow https://github.com/bytedance/deer-flow.git
write_deerflow_config

agent_log 'Agentes preparados. Alguns projetos ainda exigem suas dependências específicas ou chaves de provedor.'
agent_log "Arquivos persistentes: $AGENTS_ROOT"
