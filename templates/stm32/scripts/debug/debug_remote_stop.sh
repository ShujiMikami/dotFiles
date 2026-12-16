#!/usr/bin/env bash

set -euo pipefail

REMOTE_HOST="${1:?Remote host is required}"
LOCAL_PORT="${2:-3333}"

[[ "REMOTE_HOST" =~ ^[a-zA-Z0-9][a-zA-Z0-9._-]*$ ]]
[[ "LOCAL_PORT" =~ ^[0-9]{1,5}$ ]]
(( 10#$LOCAL_PORT >= 1 && 10#$LOCAL_PORT <= 65535 ))

STATE_DIR="$HOME/.cache/stm32-debug/$REMOTE_HOST-$LOCAL_PORT"
CONTROL_SOCKET="$STATE_DIR/ssh.sock"
LOG_FILE="$STATE_DIR/openocd.log"

if [[ ! -d "$STATE_DIR" ]]; then
  echo "No debug session found."
  exit 0
fi

# Stop SSH session
if ssh -S "$CONTROL_SOCKET" -O check "$REMOTE_HOST" > /dev/null 2>&1; then
  ssh -S "$CONTROL_SOCKET" -O exit "$REMOTE_HOST"
else
  echo "SSH session is not running."
  echo "Check for residual OpenOCD on $REMOTE_HOST"
fi

# Cleanup runtime file
rm -f "$CONTROL_SOCKET" "$LOG_FILE"
rmdir "$STATE_DIR"

echo "Debug session stoped"
