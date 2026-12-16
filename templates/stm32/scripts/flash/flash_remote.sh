#!/usr/bin/env bash

set -euo pipefail

ELF_FILE="${1:?ELF file is required}"
FLASH_HOST="${2:?Remote host is required}"

echo "Flash target: $FLASH_HOST"

# Cleate temporary directory
REMOTE_DIR=$(ssh "$FLASH_HOST" 'mktemp -d /tmp/stm32-flash.XXXXXXXX')

# Cleanup
cleanup(){
  ssh "$FLASH_HOST" "rm -rf -- '$REMOTE_DIR'" || true
}

trap cleanup EXIT

# Transfer firmware
scp "$ELF_FILE" "$FLASH_HOST:$REMOTE_DIR/firmware.elf"

# Flash
ssh "$FLASH_HOST" "~/tools/stm32/cubeclt/STM32CubeProgrammer/bin/STM32_Programmer_CLI --connect port=SWD --download '$REMOTE_DIR/firmware.elf' --verify --start"

echo "Flash complete"
