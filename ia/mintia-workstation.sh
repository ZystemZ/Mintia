#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

clear
printf '\n=== Mintia Workstation ===\n\n'
show_hardware
printf '\n'
while true; do
  printf '1) Baixar/atualizar modelos\n2) Texto e programação\n3) Gerar imagem\n4) Gerar vídeo experimental\n5) Abrir pasta de saídas\n6) Abrir Mintia Agents\n0) Sair\n\nEscolha: '
  read -r choice
  case "$choice" in
    1) bash "$SCRIPT_DIR/baixar_modelos.sh" ;;
    2) bash "$SCRIPT_DIR/codigo.sh" ;;
    3) read -r -p 'Prompt da imagem: ' prompt; bash "$SCRIPT_DIR/imagem.sh" "$prompt" ;;
    4) read -r -p 'Prompt do vídeo: ' prompt; bash "$SCRIPT_DIR/video.sh" "$prompt" ;;
    5) xdg-open "$OUTPUT_ROOT" >/dev/null 2>&1 || printf 'Saídas: %s\n' "$OUTPUT_ROOT" ;;
    6) bash "$SCRIPT_DIR/agents/manager.sh" ;;
    0) exit 0 ;;
    *) warn "Opção inválida." ;;
  esac
  printf '\nPressione Enter para continuar... '; read -r _
  clear
 done
