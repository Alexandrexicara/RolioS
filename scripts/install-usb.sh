#!/usr/bin/env bash
set -euo pipefail

IMAGE=""
PROFILE=""
CONFIRM=0

usage() {
  cat <<'EOF'
Uso:
  ./scripts/install-usb.sh --profile <id> --image <arquivo.img> [--confirm-wipe]

Sem --confirm-wipe o script apenas diagnostica o aparelho e mostra o que seria necessário.
A imagem precisa ser específica para o perfil; imagens universais não são aceitas.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile) PROFILE="${2:-}"; shift 2 ;;
    --image) IMAGE="${2:-}"; shift 2 ;;
    --confirm-wipe) CONFIRM=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Argumento desconhecido: $1" >&2; usage; exit 2 ;;
  esac
done

command -v fastboot >/dev/null 2>&1 || { echo "ERRO: fastboot não encontrado. Instale Android Platform Tools." >&2; exit 3; }
if ! fastboot --version >/dev/null 2>&1; then
  echo "ERRO: fastboot existe, mas não pode ser executado nesta arquitetura do computador." >&2
  echo "Instale uma versão compatível do Android Platform Tools antes de continuar." >&2
  exit 3
fi
fastboot devices

if [[ -z "$PROFILE" || -z "$IMAGE" ]]; then
  echo "Modo diagnóstico: informe --profile e --image somente depois de validar kernel, drivers, partições e recuperação." >&2
  exit 4
fi

if [[ ! -f "$IMAGE" ]]; then
  echo "ERRO: imagem não encontrada: $IMAGE" >&2
  exit 5
fi

if [[ "$IMAGE" == *.universal.img || "$PROFILE" == "universal" ]]; then
  echo "ERRO: imagens universais não são aceitas; o hardware precisa de um perfil específico." >&2
  exit 6
fi

if [[ "$CONFIRM" -ne 1 ]]; then
  echo "Diagnóstico concluído. Nenhuma partição foi alterada." >&2
  echo "Para uma instalação real, ainda falta validar a imagem e executar manualmente com --confirm-wipe." >&2
  exit 7
fi

echo "BLOQUEADO: o pipeline de instalação ainda não possui mapeamento de partições aprovado para '$PROFILE'." >&2
echo "Nenhuma partição foi gravada. Adicione o mapeamento revisado e um procedimento de recuperação antes de liberar esta etapa." >&2
exit 10
