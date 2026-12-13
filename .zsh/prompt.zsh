# Pure Prompt
# https://github.com/sindresorhus/pure

if [[ -r "$HOME/.local/share/pure/prompt_pure_setup" && -r "$HOME/.local/share/pure/async" ]]; then
  fpath=("$HOME/.local/share/pure" $fpath)
fi
autoload -U promptinit; promptinit
if (( $+functions[prompt_pure_setup] )); then
  prompt pure
else
  PROMPT='%F{cyan}%~%f %# '
fi

# Styles
zstyle :prompt:pure:path color "#4DB3F6"
zstyle :prompt:pure:prompt:success color "#1FC129"
