#!/usr/bin/env bash
set -Eeuo pipefail

log() { printf '[Mintia GPU] %s\n' "$*"; }
warn() { printf '[Mintia GPU][aviso] %s\n' "$*" >&2; }
die() { printf '[Mintia GPU][erro] %s\n' "$*" >&2; exit 1; }

if [[ $EUID -ne 0 ]]; then
  command -v sudo >/dev/null 2>&1 || die 'sudo não está disponível.'
  exec sudo -E bash "$0" "$@"
fi

command -v apt-get >/dev/null 2>&1 || die 'apt-get não encontrado.'
export DEBIAN_FRONTEND=noninteractive
apt-get update

install_if_available() {
  local package
  for package in "$@"; do
    if apt-cache show "$package" >/dev/null 2>&1; then
      apt-get install -y "$package"
    else
      warn "Pacote não disponível nesta versão: $package"
    fi
  done
}

# Mesa é o driver nativo do Radeon integrado do Ryzen 5 5600GT e continua instalado
# como salvaguarda para boot sem a NVIDIA ou quando a RTX não estiver presente.
log 'Instalando suporte AMD/Mesa e Vulkan para o vídeo integrado...'
install_if_available mesa-vulkan-drivers mesa-utils vulkan-tools linux-firmware
install_if_available firmware-amd-graphics || true

if command -v lspci >/dev/null 2>&1 && lspci -nn | grep -Eiq 'NVIDIA|GeForce|RTX 3060'; then
  log 'RTX/NVIDIA detectada: instalando o driver proprietário recomendado...'
  install_if_available ubuntu-drivers
  if command -v ubuntu-drivers >/dev/null 2>&1; then
    ubuntu-drivers install
  else
    install_if_available nvidia-driver
  fi
  install_if_available nvidia-utils

  if command -v nvidia-smi >/dev/null 2>&1; then
    modprobe nvidia 2>/dev/null || true
    if nvidia-smi >/dev/null 2>&1; then
      nvidia-smi -pm 1 >/dev/null 2>&1 || true
      log 'RTX 3060 disponível; modo persistente da GPU solicitado.'
      nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader || true
    else
      warn 'O driver foi instalado, mas a GPU ainda não está carregada. Reinicie o Mintia para ativá-la.'
    fi
  fi
else
  warn 'NVIDIA não detectada. O suporte Mesa/AMD foi mantido para o Ryzen 5 5600GT.'
fi

log 'Suporte gráfico concluído. Pode ser necessário reiniciar para carregar o módulo NVIDIA.'
