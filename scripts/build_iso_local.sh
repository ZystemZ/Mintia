#!/usr/bin/env bash
set -Eeuo pipefail

: "${MINT_ISO_URL:?Defina MINT_ISO_URL com a URL direta da ISO oficial do Linux Mint}"
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$ROOT/work/iso-build"
DIST="$ROOT/dist"
ISO="$WORK/mint.iso"
ISO_CACHE="$ROOT/cache/$(basename "${MINT_ISO_URL%%\?*}")"
rm -rf "$WORK" "$DIST"
mkdir -p "$WORK/original" "$WORK/rootfs" "$DIST" "$(dirname "$ISO_CACHE")"
if command -v aria2c >/dev/null 2>&1; then
  aria2c --continue=true --max-connection-per-server=16 --split=16 --min-split-size=8M --file-allocation=none --max-tries=20 --retry-wait=5 --out="$(basename "$ISO_CACHE")" --dir="$(dirname "$ISO_CACHE")" "$MINT_ISO_URL"
else
  curl --fail --location --retry 10 --retry-all-errors --retry-delay 5 --continue-at - --output "$ISO_CACHE" "$MINT_ISO_URL"
fi
cp -f "$ISO_CACHE" "$ISO"
if [[ -n "${MINT_ISO_SHA256:-}" ]]; then echo "$MINT_ISO_SHA256  $ISO" | sha256sum -c -; fi

xorriso -osirrox on -indev "$ISO" -extract / "$WORK/original"
SQUASH="$(find "$WORK/original" -name filesystem.squashfs -print -quit)"
[[ -n "$SQUASH" ]] || { echo "filesystem.squashfs não encontrado" >&2; exit 1; }
unsquashfs -d "$WORK/rootfs" "$SQUASH"
mkdir -p "$WORK/rootfs/tmp/mintia"
cp -a "$ROOT/ia" "$WORK/rootfs/tmp/mintia/"
cp -a "$ROOT/iso/customize-chroot.sh" "$WORK/rootfs/tmp/"
chroot "$WORK/rootfs" /bin/bash /tmp/customize-chroot.sh
rm -rf "$WORK/rootfs/tmp/mintia" "$WORK/rootfs/tmp/customize-chroot.sh"
rm -f "$SQUASH"
mksquashfs "$WORK/rootfs" "$SQUASH" -comp xz -noappend -b 1M
xorriso -as mkisofs -r -V MINTIA -o "$DIST/Mintia.iso" \
  -isohybrid-mbr /usr/lib/ISOLINUX/isohdpfx.bin \
  -partition_cyl_align on -partition_offset 16 \
  -c isolinux/boot.cat -b isolinux/isolinux.bin -no-emul-boot \
  -boot-load-size 4 -boot-info-table \
  -eltorito-alt-boot -e boot/grub/efi.img -no-emul-boot \
  -boot-load-size 11328 -isohybrid-gpt-basdat -isohybrid-apm-hfsplus \
  "$WORK/original"
sha256sum "$DIST/Mintia.iso" > "$DIST/Mintia.iso.sha256"
echo "ISO criada em $DIST/Mintia.iso"
