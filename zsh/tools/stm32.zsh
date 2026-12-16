# STM32 development environment
export STM32_CUBEMX_HOME="$HOME/tools/stm32/cubemx"
export STM32_CUBECLT_HOME="$HOME/tools/stm32/cubeclt"

typeset -U path

# STM32CubeMX
if [[ -d "$STM32_CUBEMX_HOME" ]]; then
  function STM32CubeMX() {
    (
      cd "$STM32_CUBEMX_HOME" || exit 1
      ./STM32CubeMX "$@"
    )
  }
fi

# STM32CubeCLT
if [[ -d "$STM32_CUBECLT_HOME" ]]; then
  path=(
    $STM32_CUBECLT_HOME/GNU-tools-for-STM32/bin
    $STM32_CUBECLT_HOME/STM32CubeProgrammer/bin
    $STM32_CUBECLT_HOME/CMake/bin
    $path
  )
fi
