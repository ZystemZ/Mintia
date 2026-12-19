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

for agent in openmanus hermes deerflow; do
  case "$agent" in
    openmanus) name='OpenManus'; comment='Agente local Mintia baseado no OpenManus' ;;
    hermes) name='Hermes Agent'; comment='Agente local Mintia baseado no Hermes Agent' ;;
    deerflow) name='DeerFlow'; comment='Super agente local Mintia baseado no DeerFlow' ;;
  esac
  cat > "/usr/local/share/applications/mintia-$agent.desktop" <<DESKTOP
[Desktop Entry]
Name=$name
Comment=$comment
Exec=x-terminal-emulator -e /opt/ia/agents/manager.sh $agent
Icon=applications-development
Terminal=false
Type=Application
Categories=Development;Utility;
DESKTOP
  chmod 0644 "/usr/local/share/applications/mintia-$agent.desktop"
done
