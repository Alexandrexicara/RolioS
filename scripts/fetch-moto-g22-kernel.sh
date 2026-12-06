#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="${1:-$ROOT_DIR/.cache/kernel-mtk-hawaiip}"
REPO="https://github.com/MotorolaMobilityLLC/kernel-mtk.git"
BRANCH="android-12-release-STAS32.79-77-28-63-9"
EXPECTED_COMMIT="df4186e7473503bd2a96ad59ad612d928d0dfa85"

command -v git >/dev/null 2>&1 || { echo "ERRO: git não encontrado." >&2; exit 2; }
mkdir -p "$(dirname "$DEST")"

if [[ -d "$DEST/.git" ]]; then
  git -C "$DEST" fetch --depth=1 origin "$BRANCH"
  git -C "$DEST" checkout --detach FETCH_HEAD
else
  git clone --depth=1 --branch "$BRANCH" "$REPO" "$DEST"
fi

actual="$(git -C "$DEST" rev-parse HEAD)"
if [[ "$actual" != "$EXPECTED_COMMIT" ]]; then
  echo "ERRO: commit inesperado: $actual" >&2
  echo "Esperado: $EXPECTED_COMMIT" >&2
  exit 3
fi

test -f "$DEST/arch/arm64/configs/p410ae_defconfig" || {
  echo "ERRO: p410ae_defconfig não encontrado na fonte do kernel." >&2
  exit 4
}

echo "Fonte verificada: $DEST"
echo "Commit: $actual"
echo "Defconfig: $DEST/arch/arm64/configs/p410ae_defconfig"
