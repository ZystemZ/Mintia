#!/usr/bin/env bash
set -Eeuo pipefail

install -d -m 0755 /opt/ia /opt/ia/bin /usr/local/share/applications
cp -a /tmp/mintia/ia/. /opt/ia/
chmod 0755 /opt/ia/*.sh
chmod 0755 /opt/ia/bin/* 2>/dev/null || true

cat > /usr/local/share/applications/mintia-workstation.desktop <<'DESKTOP'
[Desktop Entry]
Name=Mintia Workstation
Comment=IA local para texto, programação, imagem e vídeo
Exec=x-terminal-emulator -e /opt/ia/mintia-workstation.sh
Icon=computer
Terminal=false
Type=Application
Categories=Development;Graphics;AudioVideo;
DESKTOP
chmod 0644 /usr/local/share/applications/mintia-workstation.desktop
