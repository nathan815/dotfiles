typeset -gU fpath
if [[ -n "$HOMEBREW_PREFIX" ]]; then
  fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
fi
# Prefer current Git completions over the bundled fallback.
fpath+=("$HOME/.zsh")
if [[ -d "$HOME/.docker/completions" ]]; then
  fpath+=("$HOME/.docker/completions")
fi
autoload -Uz compinit
compinit
load_config "$HOME/Library/Caches/heroku/autocomplete/bash_setup"
load_config "$HOME/.bun/_bun"
