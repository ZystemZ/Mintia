#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REAL_USER="${SUDO_USER:-${USER:-ubuntu}}"
REAL_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6 2>/dev/null || printf '/home/%s' "$REAL_USER")"
DATA_ROOT="${MINTIA_DATA_ROOT:-}"
if [[ -z "$DATA_ROOT" ]]; then
  for candidate in "/media/$REAL_USER/IA_DATA" "/mnt/IA_DATA" "$REAL_HOME/Mintia"; do
    if [[ -d "$candidate" && -w "$candidate" ]]; then DATA_ROOT="$candidate"; break; fi
  done
fi
DATA_ROOT="${DATA_ROOT:-$REAL_HOME/Mintia}"
RUNTIME_ROOT="$DATA_ROOT/.mintia-runtime"
MARKER="$DATA_ROOT/.mintia-installed"

log() { printf '[Mintia Installer] %s\n' "$*"; }
warn() { printf '[Mintia Installer][aviso] %s\n' "$*" >&2; }
die() { printf '[Mintia Installer][erro] %s\n' "$*" >&2; exit 1; }

if [[ $EUID -ne 0 ]]; then
  command -v sudo >/dev/null 2>&1 || die 'sudo não está disponível.'
  exec sudo -E MINTIA_DATA_ROOT="$DATA_ROOT" REAL_USER="$REAL_USER" bash "$0" "$@"
fi

install_system_packages() {
  command -v apt-get >/dev/null 2>&1 || { warn 'apt-get não encontrado; preservando o runtime já embutido.'; return 0; }
  export DEBIAN_FRONTEND=noninteractive
  log 'Atualizando índice de pacotes do sistema...'
  apt-get update
  local packages=(ca-certificates curl git rsync build-essential pkg-config ffmpeg libgl1 libglib2.0-0 libsm6 libxext6 libxrender1 libgomp1 libstdc++6 python3-venv python3-pip exfatprogs gdisk)
  if apt-cache show python3.13 >/dev/null 2>&1 && apt-cache show python3.13-venv >/dev/null 2>&1; then
    packages+=(python3.13 python3.13-venv python3.13-dev)
  fi
  log "Instalando dependências do sistema: ${packages[*]}"
  apt-get install -y "${packages[@]}"
}

ensure_uv() {
  local uv="$RUNTIME_ROOT/bin/uv"
  if [[ -x "$uv" ]]; then printf '%s\n' "$uv"; return 0; fi
  install -d -m 0755 "$RUNTIME_ROOT/bin"
  local arch url tmp
  case "$(uname -m)" in
    x86_64|amd64) arch='x86_64-unknown-linux-gnu' ;;
    aarch64|arm64) arch='aarch64-unknown-linux-gnu' ;;
    *) die "Arquitetura não suportada para uv: $(uname -m)" ;;
  esac
  url="https://github.com/astral-sh/uv/releases/latest/download/uv-${arch}.tar.gz"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' RETURN
  log "Baixando uv para instalar Python 3.13: $url" >&2
  curl --fail --location --retry 5 --retry-delay 3 -o "$tmp/uv.tar.gz" "$url"
  tar -xzf "$tmp/uv.tar.gz" -C "$tmp"
  install -m 0755 "$(find "$tmp" -type f -name uv -print -quit)" "$uv"
  printf '%s\n' "$uv"
}

resolve_python313() {
  local candidate version uv
  for candidate in /opt/ia/python/bin/python3.13 /usr/bin/python3.13 /usr/local/bin/python3.13; do
    if [[ -x "$candidate" ]]; then
      version="$($candidate -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')"
      [[ "$version" == '3.13' ]] && { printf '%s\n' "$candidate"; return 0; }
    fi
  done
  uv="$(ensure_uv)"
  printf '%s\n' "$uv"
}

run_as_user() {
  local command="$1"
  install -d -o "$REAL_USER" -g "$(id -gn "$REAL_USER")" "$DATA_ROOT"
  sudo -u "$REAL_USER" -H env HOME="$REAL_HOME" MINTIA_DATA_ROOT="$DATA_ROOT" MINTIA_PERSISTENT_AGENTS=1 MINTIA_BOOTSTRAP_PYTHON="$PYTHON313" bash -lc "$command"
}

install_agents() {
  [[ -x /opt/ia/agents/install-agents.sh ]] || die 'Instalador de agentes não encontrado na ISO.'
  log 'Preparando OpenManus, Hermes Agent e DeerFlow com Python compatível...'
  run_as_user 'bash /opt/ia/agents/install-agents.sh --python "$MINTIA_BOOTSTRAP_PYTHON" --yes'
}

install_graphics() {
  [[ -x /opt/ia/install-gpu-drivers.sh ]] || { warn 'Instalador gráfico não encontrado; mantendo os drivers da ISO.'; return 0; }
  log 'Verificando RTX 3060/NVIDIA e suporte AMD/Mesa do Ryzen...'
  /opt/ia/install-gpu-drivers.sh || warn 'A instalação gráfica não concluiu; o fallback Mesa continua disponível.'
}

configure_autostart_default() {
  local config="$DATA_ROOT/config"
  install -d -o "$REAL_USER" -g "$(id -gn "$REAL_USER")" "$config"
  if [[ ! -f "$config/autostart.conf" ]]; then
    printf 'disabled\n' > "$config/autostart.conf"
    chown "$REAL_USER:$(id -gn "$REAL_USER")" "$config/autostart.conf"
  fi
}

install_system_packages
PYTHON313="$(resolve_python313)"
if [[ "$PYTHON313" == */uv ]]; then
  log 'Python 3.13 não está no sistema; o uv será usado para baixar e manter uma versão compatível.'
else
  log "Python 3.13 encontrado em $PYTHON313"
fi
install_graphics
install_agents
configure_autostart_default
install -d -o "$REAL_USER" -g "$(id -gn "$REAL_USER")" "$DATA_ROOT"
printf 'Mintia workstation instalada em %s\nPython usado: %s\n' "$DATA_ROOT" "$PYTHON313" > "$MARKER"
chown "$REAL_USER:$(id -gn "$REAL_USER")" "$MARKER"
log 'Instalação concluída. Use o ícone Mintia Workstation para executar.'
