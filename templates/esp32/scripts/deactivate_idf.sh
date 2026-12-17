#!/usr/bin/env bash

# 1. cd を使わずにスクリプト自身のパスを取得
if [ -n "$ZSH_VERSION" ]; then
  _SCRIPT_PATH="${(%):-%x}"
else
  _SCRIPT_PATH="${BASH_SOURCE[0]}"
fi

# 相対パスの場合は $PWD を補完（cd を一切使わない）
case "$_SCRIPT_PATH" in
  /*) ;;
  *)  _SCRIPT_PATH="$PWD/$_SCRIPT_PATH" ;;
esac

# 文字列操作だけで scripts/ の親（プロジェクトルート）を取り出す
SCRIPT_DIR="${_SCRIPT_PATH%/*}"
PROJECT_ROOT="${SCRIPT_DIR%/*}"
unset _SCRIPT_PATH

IDF_VER="$(tr -d '[:space:]' < "$PROJECT_ROOT/idf_version.txt")"
EIM_TOOLS_DIR="${IDF_EIM_TOOLS_DIR:-$HOME/tools/esp32/esp_idf/tools}"
DEACTIVATE_SCRIPT="$EIM_TOOLS_DIR/deactivate_idf_${IDF_VER}.sh"

if [ -f "$DEACTIVATE_SCRIPT" ]; then
  source "$DEACTIVATE_SCRIPT"
else
  echo "Error: Deactivate script not found: $DEACTIVATE_SCRIPT" >&2
  return 1 2>/dev/null || exit 1
fi
