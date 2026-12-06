#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="${1:-}"

if [[ -z "$PROFILE" ]]; then
  echo "Uso: $0 <perfil-de-hardware>" >&2
  echo "Nenhum perfil foi fornecido; não existe imagem universal segura." >&2
  exit 2
fi

PROFILE_FILE="$ROOT_DIR/configs/device-profiles.json"
if [[ ! -f "$PROFILE_FILE" ]]; then
  echo "ERRO: $PROFILE_FILE não existe." >&2
  echo "Copie configs/device-profiles.example.json, preencha um aparelho real e só depois adicione kernel, device tree, firmware permitido e rootfs testados." >&2
  exit 3
fi

if [[ ! -d "$ROOT_DIR/kernel/$PROFILE" || ! -d "$ROOT_DIR/device/$PROFILE" || ! -d "$ROOT_DIR/system/$PROFILE" ]]; then
  echo "ERRO: o perfil '$PROFILE' ainda não tem kernel/, device/ e system/ completos." >&2
  echo "Nenhuma imagem foi gerada; não é seguro fabricar um firmware genérico." >&2
  exit 4
fi

echo "Perfil encontrado, mas a geração final depende do pipeline do kernel e do formato de imagem definido para este aparelho."
echo "Build real ainda não implementado para '$PROFILE'."
exit 10
