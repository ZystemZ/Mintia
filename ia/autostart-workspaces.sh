#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"
AUTOSTART_DIR="$HOME/.config/autostart"
AUTOSTART_FILE="$AUTOSTART_DIR/mintia-workspaces.desktop"

case "${1:-status}" in
  enable)
    mkdir -p "$AUTOSTART_DIR"
    cat > "$AUTOSTART_FILE" <<EOF
[Desktop Entry]
Type=Application
Name=Mintia Workspaces
Comment=Iniciar os workspaces locais da IA Mintia
Exec=$SCRIPT_DIR/start-workspaces.sh
Terminal=false
X-GNOME-Autostart-enabled=true
EOF
    mkdir -p "$DATA_ROOT/config"
    printf 'enabled\n' > "$DATA_ROOT/config/autostart.conf"
    log 'Autostart ativado. Os workspaces abrirão no próximo login.'
    ;;
  disable)
    rm -f "$AUTOSTART_FILE"
    mkdir -p "$DATA_ROOT/config"
    printf 'disabled\n' > "$DATA_ROOT/config/autostart.conf"
    log 'Autostart desativado.'
    ;;
  status)
    if [[ -f "$AUTOSTART_FILE" ]]; then printf 'enabled\n'; else printf 'disabled\n'; fi
    ;;
  *) die "Uso: $0 {enable|disable|status}" ;;
esac
