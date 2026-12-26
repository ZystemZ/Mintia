#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

MARKER="$DATA_ROOT/.mintia-installed"
[[ -f "$MARKER" ]] || die 'A workstation ainda não foi instalada. Use o ícone Mintia — Instalar/Atualizar primeiro.'

log 'Iniciando os workspaces locais...'
mkdir -p "$OUTPUT_ROOT/logs"
if [[ -x "$SCRIPT_DIR/agents/deerflow.sh" ]]; then
  if pgrep -f '[a]gents/deerflow.sh --local' >/dev/null 2>&1; then
    log 'DeerFlow já está em execução.'
  else
    nohup bash "$SCRIPT_DIR/agents/deerflow.sh" --local >"$OUTPUT_ROOT/logs/deerflow-start.log" 2>&1 &
    log 'DeerFlow iniciado em http://127.0.0.1:3000.'
  fi
fi
if command -v xdg-open >/dev/null 2>&1; then
  sleep 2
  xdg-open http://127.0.0.1:3000 >/dev/null 2>&1 || true
fi
log 'OpenManus e Hermes ficam disponíveis no menu Mintia Agents para execução sob demanda.'
