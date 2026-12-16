#!/usr/bin/env bash

set -euo pipefail

REMOTE_HOST="${1:?Remote host is required}"
TARGET_CFG="${2:?Target config is required}"
LOCAL_PORT="${3:-3333}"
REMOTE_PORT=3333

# Validate arguments
[[ "$REMOTE_HOST" =~ ^[a-zA-Z0-9][a-zA-Z0-9._-]*$ ]]
[[ "$TARGET_CFG" =~ ^[a-zA-Z0-9._-]+\.cfg$ ]]
[[ "$LOCAL_PORT" =~ ^[0-9]{1,5}$ ]]
(( 10#$LOCAL_PORT >= 1 && 10#LOCAL_PORT <= 65535 ))

# Runtime files
STATE_DIR="$HOME/.cache/stm32-debug/$REMOTE_HOST-$LOCAL_PORT"
CONTROL_SOCKET="$STATE_DIR/ssh.sock"
LOG_FILE="$STATE_DIR/openocd.log"

mkdir -p "$HOME/.cache/stm32-debug"

if ! mkdir -m 700 "$STATE_DIR"; then
  echo "Error: Debug session already exists." >&2
  echo "Run debug_remote_stop.sh first." >&2
  exit 1
fi

# Cleanup on startup files
cleanup(){
  ssh -S "$CONTROL_SOCKET" -O exit "$REMOTE_HOST" > /dev/null 2>&1 || true

  rm -f "$CONTROL_SOCKET"
}

trap cleanup EXIT

echo "Remote host : $REMOTE_HOST"
echo "Target      : $TARGET_CFG"
echo "GDB Port    : $LOCAL_PORT"

# Start SSH tunnel and remote OpenOCD
ssh -M \
  -S "$CONTROL_SOCKET" \
  -o ControlPersist=no \
  -o ExitOnForwardFailure=yes \
  -o ServerAliveInterval=10 \
  -o ServerAliveCountMax=3 \
  -f -tt \
  -L "127.0.0.1:$LOCAL_PORT:127.0.0.1:$REMOTE_PORT" \
  "$REMOTE_HOST" \
  "exec openocd \
    -f interface/stlink.cfg \
    -f target/$TARGET_CFG \
    -c 'bindto 127.0.0.1 \
    -c 'gdb_port $REMOTE_PORT' \
    -c 'tcl_port disabled' \
    -c 'telnet_port disabled'" \
  >"$LOG_FILE" 2>&1

# Wait for OpenOCD
for ((i=0; i<100; i++)); do
  if ! ssh -S "$CONTROL_SOCKET" - O check "REMOTE_HOST" > /dev/null 2>&1; then
    echo "Error: SSH session terminated." >&2
    cat "$LOG_FILE" >&2
    exit 1
  fi

  if grep -q "Listening on port $REMOTE_PORT for gdb connections" "$LOG_FILE"; then
    trap - EXIT

    echo "OpenOCD ready."
    echo "GDB target: 127.0.0.1:$LOCAL_PORT"

    exit 0
  fi

  sleep 0.2

done

echo "Error: OpenOCD startup timeout." >&2
cat "$LOG_FILE" >&2

exit 1
