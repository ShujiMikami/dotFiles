#!/usr/bin/env bash

set -euo pipefail

ELF_FILE="${1:?ELF file is required}"

echo "Flash target: local"

STM32_Programmer_CLI --connect port=SWD --download "$ELF_FILE" --verify --start
