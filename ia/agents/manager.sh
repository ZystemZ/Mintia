#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

run_agent() {
  local name="$1"; shift || true
  case "$name" in
    openmanus) exec bash "$SCRIPT_DIR/openmanus.sh" "$@" ;;
    hermes) exec bash "$SCRIPT_DIR/hermes.sh" "$@" ;;
    deerflow) exec bash "$SCRIPT_DIR/deerflow.sh" "$@" ;;
    *) agent_die "Agente desconhecido: $name" ;;
  esac
}

if [[ "${1:-}" =~ ^(openmanus|hermes|deerflow)$ ]]; then
  run_agent "$@"
fi

while true; do
  clear
  printf '\n=== Mintia Agents — agentes locais ===\n\n'
  printf 'Dados e projetos: %s\n' "$DATA_ROOT"
  printf 'Servidor LLM local: %s\n' "$LOCAL_LLM_BASE_URL"
  printf 'Endereços dos agentes: OpenManus=%s | Hermes=%s | DeerFlow=%s\n\n' "$OPENMANUS_URL" "$HERMES_URL" "$DEERFLOW_URL"
  printf '1) OpenManus       [%s] (%s)\n' "$OPENMANUS_URL" "$(agent_status openmanus)"
  printf '2) Hermes Agent    [%s] (%s)\n' "$HERMES_URL" "$(agent_status hermes)"
  printf '3) DeerFlow       [%s] (%s)\n' "$DEERFLOW_URL" "$(agent_status deerflow)"
  printf '4) Instalar/atualizar workstation e dependências\n'
  printf '5) Executar workspaces de IA\n'
  printf '6) Alternar início automático dos workspaces [%s]\n' "$(bash "$SCRIPT_DIR/../autostart-workspaces.sh" status)"
  printf '7) Configurar endpoint/modelo local\n'
  printf '8) Abrir diretório IA_DATA\n'
  printf '0) Voltar\n\nEscolha: '
  read -r choice
  case "$choice" in
    1) run_agent openmanus ;;
    2) run_agent hermes ;;
    3) run_agent deerflow ;;
    4) bash "$SCRIPT_DIR/../install-workstation.sh"; read -r -p 'Enter para continuar... ' _ ;;
    5) bash "$SCRIPT_DIR/../start-workspaces.sh"; read -r -p 'Enter para continuar... ' _ ;;
    6) if [[ "$(bash "$SCRIPT_DIR/../autostart-workspaces.sh" status)" == enabled ]]; then bash "$SCRIPT_DIR/../autostart-workspaces.sh" disable; else bash "$SCRIPT_DIR/../autostart-workspaces.sh" enable; fi; read -r -p 'Enter para continuar... ' _ ;;
    7) printf '\nUse MINTIA_LLM_BASE_URL [%s]: ' "$LOCAL_LLM_BASE_URL"; read -r url
       printf 'Use MINTIA_LLM_MODEL [%s]: ' "$LOCAL_LLM_MODEL"; read -r model
       mkdir -p "$AGENTS_CONFIG"
       cat > "$AGENTS_CONFIG/mintia.env" <<EOF
export MINTIA_LLM_BASE_URL="${url:-$LOCAL_LLM_BASE_URL}"
export MINTIA_LLM_MODEL="${model:-$LOCAL_LLM_MODEL}"
EOF
       agent_log "Configuração salva em $AGENTS_CONFIG/mintia.env"; read -r -p 'Enter para continuar... ' _ ;;
    8) xdg-open "$DATA_ROOT" >/dev/null 2>&1 || printf 'Diretório: %s\n' "$DATA_ROOT"; read -r -p 'Enter para continuar... ' _ ;;
    0) exit 0 ;;
    *) agent_warn 'Opção inválida.'; sleep 1 ;;
  esac
done
