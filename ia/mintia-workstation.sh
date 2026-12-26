#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

clear
printf '\n=== Mintia Workstation ===\n\n'
show_hardware
printf '\n'
while true; do
  printf '1) Instalar/atualizar workstation e dependências\n2) Executar workspaces de IA\n3) Baixar/atualizar modelos\n4) Texto e programação\n5) Gerar imagem\n6) Gerar vídeo experimental\n7) Abrir pasta de saídas\n8) Abrir Mintia Agents\n0) Sair\n\nEscolha: '
  read -r choice
  case "$choice" in
    1) bash "$SCRIPT_DIR/install-workstation.sh" ;;
    2) bash "$SCRIPT_DIR/start-workspaces.sh" ;;
    3) bash "$SCRIPT_DIR/baixar_modelos.sh" ;;
    4) bash "$SCRIPT_DIR/codigo.sh" ;;
    5) read -r -p 'Prompt da imagem: ' prompt; bash "$SCRIPT_DIR/imagem.sh" "$prompt" ;;
    6) read -r -p 'Prompt do vídeo: ' prompt; bash "$SCRIPT_DIR/video.sh" "$prompt" ;;
    7) xdg-open "$OUTPUT_ROOT" >/dev/null 2>&1 || printf 'Saídas: %s\n' "$OUTPUT_ROOT" ;;
    8) bash "$SCRIPT_DIR/agents/manager.sh" ;;
    0) exit 0 ;;
    *) warn "Opção inválida." ;;
  esac
  printf '\nPressione Enter para continuar... '; read -r _
  clear
 done
