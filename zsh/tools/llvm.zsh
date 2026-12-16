# llvm
export LLVM_HOME="$HOME/tools/llvm"

if [[ -d "LLVM_HOME" ]]; then
  path=(
    $LLVM_HOME/bin
    $path
  )
fi
