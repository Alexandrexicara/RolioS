#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${1:-$ROOT_DIR/.cache/kernel-mtk-hawaiip}"
OUT="${2:-$ROOT_DIR/.cache/kernel-out-hawaiip}"
TOOLCHAIN_ROOT="${TOOLCHAIN_ROOT:-$ROOT_DIR/.cache/toolchains}"

if [[ ! -f "$SRC/arch/arm64/configs/p410ae_defconfig" ]]; then
  echo "ERRO: fonte do kernel não encontrada em $SRC" >&2
  echo "Execute scripts/fetch-moto-g22-kernel.sh primeiro." >&2
  exit 2
fi

GCC_DIR="$TOOLCHAIN_ROOT/aarch64-linux-android-4.9/bin"
CLANG_DIR="$TOOLCHAIN_ROOT/clang-r383902/bin"
CROSS_COMPILE="${CROSS_COMPILE:-$GCC_DIR/aarch64-linux-android-}"
CC="${CC:-$CLANG_DIR/clang}"
LD="${LD:-$CLANG_DIR/ld.lld}"

for required in "$CC" "$LD" "${CROSS_COMPILE}gcc"; do
  if [[ ! -x "$required" ]]; then
    echo "ERRO: ferramenta ausente ou não executável: $required" >&2
    echo "A fonte Motorola espera GCC AArch64 4.9 e Clang clang-r383902 em um host Linux x86." >&2
    exit 3
  fi
done

export JOURNEY_BUILD_SCRIPT=yes
export ARCH=arm64
export SUBARCH=arm64
export HEADER_ARCH=arm64
export CLANG_TRIPLE=aarch64-linux-gnu-

mkdir -p "$OUT"
make -C "$SRC" O="$OUT" ARCH=arm64 CC="$CC" LD="$LD" \
  CROSS_COMPILE="$CROSS_COMPILE" p410ae_defconfig
yes '' | make -C "$SRC" O="$OUT" ARCH=arm64 CC="$CC" LD="$LD" \
  CROSS_COMPILE="$CROSS_COMPILE" olddefconfig
make -C "$SRC" O="$OUT" ARCH=arm64 CC="$CC" LD="$LD" \
  CROSS_COMPILE="$CROSS_COMPILE" Image.gz dtbs -j"${JOBS:-$(nproc)}"

echo "Kernel compilado em $OUT"
