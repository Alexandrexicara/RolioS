#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${1:-$ROOT_DIR/build/motorola-hawaiip/device-report.txt}"
mkdir -p "$(dirname "$OUT")"
: > "$OUT"

log() { printf '%s\n' "$*" | tee -a "$OUT"; }
run_capture() {
  local label="$1"; shift
  log "## $label"
  if "$@" >>"$OUT" 2>&1; then
    log "status=ok"
  else
    log "status=unavailable-or-error:$?"
  fi
  log ""
}

log "RollOS USB device inspection"
log "timestamp=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
log "mode=read-only; no reboot, unlock, erase or flash is performed"
log ""

have_tool=0
if command -v adb >/dev/null 2>&1; then
  have_tool=1
  run_capture "adb version" adb version
  run_capture "adb devices" adb devices -l
  if adb get-state >/dev/null 2>&1; then
    log "## adb properties"
    for property in ro.product.manufacturer ro.product.model ro.product.device ro.product.name ro.boot.hardware ro.bootloader ro.build.version.release ro.boot.slot_suffix; do
      value="$(adb shell getprop "$property" 2>/dev/null | tr -d '\r' || true)"
      printf '%s=%s\n' "$property" "$value" | tee -a "$OUT"
    done
    log ""
  fi
else
  log "adb=not-installed"
fi

if command -v fastboot >/dev/null 2>&1; then
  have_tool=1
  run_capture "fastboot version" fastboot --version
  run_capture "fastboot devices" fastboot devices
  if fastboot devices 2>/dev/null | grep -q '[^[:space:]]'; then
    log "## fastboot variables (read-only query)"
    # getvar writes most output to stderr; capture it without invoking any write command.
    fastboot getvar product >>"$OUT" 2>&1 || true
    fastboot getvar current-slot >>"$OUT" 2>&1 || true
    fastboot getvar slot-count >>"$OUT" 2>&1 || true
    fastboot getvar unlocked >>"$OUT" 2>&1 || true
    fastboot getvar secure >>"$OUT" 2>&1 || true
    log ""
  fi
else
  log "fastboot=not-installed"
fi

if [[ "$have_tool" -eq 0 ]]; then
  log "ERRO: instale Android Platform Tools (adb e/ou fastboot) para executar a inspeção."
  exit 2
fi

log "## interpretação"
log "Compare ro.product.device/product com hawaiip e confirme a variante XT2231 no próprio aparelho."
log "A presença de um dispositivo não confirma compatibilidade nem autorização para desbloquear o bootloader."
log "Relatório salvo em: $OUT"
