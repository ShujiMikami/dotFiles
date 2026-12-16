# Neovim environment
export NEOVIM_HOME="$HOME/tools/neovim"

typeset -U path

if [[ -d "$NEOVIM_HOME" ]]; then
  path=(
    $NEOVIM_HOME/bin
    $path
  )
fi
