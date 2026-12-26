#!/usr/bin/env bash
set -Eeuo pipefail

log() { printf '[Mintia USB] %s\n' "$*"; }
die() { printf '[Mintia USB][erro] %s\n' "$*" >&2; exit 1; }

if [[ $EUID -ne 0 ]]; then
  command -v sudo >/dev/null 2>&1 || die 'sudo não está disponível.'
  exec sudo -E bash "$0" "$@"
fi

for tool in lsblk sgdisk blkid; do command -v "$tool" >/dev/null 2>&1 || die "Ferramenta ausente: $tool"; done
MKFS_EXFAT="$(command -v mkfs.exfat || command -v mkexfatfs || true)"
[[ -n "$MKFS_EXFAT" ]] || die 'Instale exfatprogs para criar partições acessíveis pelo Windows.'

printf '\nDiscos removíveis detectados:\n'
lsblk -dpno NAME,SIZE,MODEL,TRAN,TYPE | awk '$5 == "disk" {print}'
printf '\nATENÇÃO: este procedimento cria uma nova tabela/partições no disco escolhido.\n'
read -r -p 'Informe o dispositivo inteiro, por exemplo /dev/sdb: ' DEVICE
[[ "$DEVICE" =~ ^/dev/[a-zA-Z0-9]+$ ]] || die 'Dispositivo inválido.'
[[ -b "$DEVICE" ]] || die "Dispositivo não encontrado: $DEVICE"
[[ "$(lsblk -dnro TYPE "$DEVICE")" == disk ]] || die 'Escolha o disco inteiro, não uma partição.'

ROOT_SOURCE="$(findmnt -n -o SOURCE / || true)"
ROOT_DISK="$(lsblk -no PKNAME "$ROOT_SOURCE" 2>/dev/null || true)"
[[ "/dev/$ROOT_DISK" != "$DEVICE" ]] || die 'Recusei o disco do sistema para evitar apagar o computador.'

lsblk "$DEVICE"
read -r -p "Digite APAGAR para formatar $DEVICE: " CONFIRM
[[ "$CONFIRM" == APAGAR ]] || die 'Operação cancelada.'

for part in $(lsblk -lnpo NAME "$DEVICE" | tail -n +2); do
  umount "$part" 2>/dev/null || true
done

# A ISO/Ventoy já deve estar gravada no pendrive. Preserve a tabela e a partição
# de boot existentes; o espaço livre após elas recebe as três áreas Mintia.
sgdisk -e "$DEVICE"
sgdisk -n 2:0:+8G -t 2:0700 -c 2:IA_DATA "$DEVICE"
sgdisk -n 3:0:+8G -t 3:0700 -c 3:MODELS_OFFLINE "$DEVICE"
sgdisk -n 4:0:0 -t 4:0700 -c 4:MINTIA_OUTPUTS "$DEVICE"
partprobe "$DEVICE" 2>/dev/null || true
sleep 2

PART_SUFFIX=''
[[ "$DEVICE" =~ [0-9]$ ]] && PART_SUFFIX='p'
DATA_PART="${DEVICE}${PART_SUFFIX}2"; MODELS_PART="${DEVICE}${PART_SUFFIX}3"; OUTPUT_PART="${DEVICE}${PART_SUFFIX}4"
[[ -b "$DATA_PART" && -b "$MODELS_PART" && -b "$OUTPUT_PART" ]] || die 'As partições não apareceram; desconecte e reconecte o pendrive.'
"$MKFS_EXFAT" -n IA_DATA "$DATA_PART"
"$MKFS_EXFAT" -n MODELS_OFFLINE "$MODELS_PART"
"$MKFS_EXFAT" -n MINTIA_OUTPUTS "$OUTPUT_PART"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/data" "$TMP/models" "$TMP/outputs"
mount "$DATA_PART" "$TMP/data"
mount "$MODELS_PART" "$TMP/models"
mount "$OUTPUT_PART" "$TMP/outputs"
mkdir -p "$TMP/data/models" "$TMP/data/config" "$TMP/outputs/images" "$TMP/outputs/videos" "$TMP/outputs/projects"
printf 'Mintia: copie modelos GGUF/safetensors nesta pasta pelo Windows.\n' > "$TMP/models/LEIA-ME.txt"
printf 'Mintia: saídas de imagem, vídeo e projetos ficam nesta partição.\n' > "$TMP/outputs/LEIA-ME.txt"
umount "$TMP/data" "$TMP/models" "$TMP/outputs"

log "Concluído: $DEVICE agora tem IA_DATA (8 GiB), MODELS_OFFLINE (8 GiB) e MINTIA_OUTPUTS com o espaço restante."
log 'A ISO deve estar gravada no pendrive antes de executar este preparador.'
