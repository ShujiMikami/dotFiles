#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

BUILD_TYPE="${1:-Debug}"
FLASH_HOST="${STM32_FLASH_HOST:-}"

"$SCRIPT_DIR/build.sh" "$BUILD_TYPE"

# Find ELF file
shopt -s nullglab
ELF_FILES=("$PROJECT_ROOT/build/$BUILD_TYPE/"*.elf)

if [[ ${#ELF_FILE[@]} -ne 1 ]]; then
  echo "Error: Expected exactly one ELF file." >&2
  exit 1
fi

ELF_FILE="${ELF_FILES[0]}"

echo "Firmware: $ELF_FILE"

# Dispatch
case "$FLASH_HOST" in
  "")
    "$SCRIPT_DIR/flash/flash_local.sh" "$ELF_FILE"
    ;;
  *)
    "$SCRIPT_DIR/flash/flash_remote.sh" "$ELF_FILE" "$FLASH_HOST"
    ;;
esac

cd "$PROJECT_ROOT"

echo "Flash complete."

