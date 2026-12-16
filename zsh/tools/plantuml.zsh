export PLANTUML_HOME="$HOME/tools/plantuml"

typeset -U path

if [[ -d "$PLANTUML_HOME" ]]; then
  path=(
    $PLANTUML_HOME
    $path
  )
fi
