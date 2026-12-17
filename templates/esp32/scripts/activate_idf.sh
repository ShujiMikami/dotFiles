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

# Get version
IDF_VER="$(tr -d '[:space:]' < "$PROJECT_ROOT/idf_version.txt")"
EIM_TOOLS_DIR="${IDF_EIM_TOOLS_DIR:-$HOME/tools/esp32/esp_idf/tools}"
ACTIVATE_SCRIPT="$EIM_TOOLS_DIR/activate_idf_${IDF_VER}.sh"

if [ ! -f "$ACTIVATE_SCRIPT" ]; then
  echo "Error: ESP-IDF ${IDF_VER} not found: $ACTIVATE_SCRIPT" >&2
  return 1 2>/dev/null || exit 1
fi

# direnv 評価時は出力抑制, 手動実行時はメッセージを出す
if [ -n "$DIRENV_IN_ENVRC" ]; then
  source "$ACTIVATE_SCRIPT" > /dev/null 2>&1
else
  source "$ACTIVATE_SCRIPT"
fi
