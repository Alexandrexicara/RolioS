#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="motorola-hawaiip"
TEMPLATE="$ROOT_DIR/rootfs/$PROFILE"
OUT_DIR="${1:-$ROOT_DIR/build/$PROFILE/rootfs}"
BUSYBOX="${BUSYBOX:-}"

usage() {
  echo "Uso: BUSYBOX=/caminho/busybox-estatico-arm64 $0 [diretorio-de-saida]" >&2
}

if [[ -z "$BUSYBOX" || ! -f "$BUSYBOX" || ! -x "$BUSYBOX" ]]; then
  echo "ERRO: forneça BUSYBOX apontando para um BusyBox estático executável." >&2
  usage
  exit 2
fi

for command in cpio gzip; do
  command -v "$command" >/dev/null || {
    echo "ERRO: dependência ausente: $command" >&2
    exit 3
  }
done

if command -v file >/dev/null; then
  description="$(file -b "$BUSYBOX")"
  if [[ "$description" != *"aarch64"* && "$description" != *"ARM aarch64"* ]]; then
    echo "ERRO: BUSYBOX não parece ser um binário ARM64/aarch64: $description" >&2
    exit 4
  fi
  if [[ "$description" != *"statically linked"* ]]; then
    echo "ERRO: BUSYBOX precisa ser estaticamente ligado: $description" >&2
    exit 5
  fi
fi

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR/tree"/{bin,sbin,usr/bin,usr/sbin,dev,proc,sys,etc}
cp -a "$TEMPLATE/init" "$OUT_DIR/tree/init"
cp -a "$TEMPLATE/etc/motd" "$OUT_DIR/tree/etc/motd"
cp -a "$BUSYBOX" "$OUT_DIR/tree/bin/busybox"
chmod 0755 "$OUT_DIR/tree/init" "$OUT_DIR/tree/bin/busybox"

(
  cd "$OUT_DIR/tree"
  find . -print0 | sort -z | cpio --null -o -H newc 2>/dev/null | gzip -9 > "$OUT_DIR/initramfs.cpio.gz"
)

printf 'Initramfs experimental criado em: %s\n' "$OUT_DIR/initramfs.cpio.gz"
printf 'Este artefato não é um boot.img nem uma imagem instalável.\n'
