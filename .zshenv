# Include standalone tools even in non-login shells and Zsh scripts.
if [[ -d "$HOME/.local/bin" ]]; then
  typeset -gU path
  path=("$HOME/.local/bin" $path)
fi
