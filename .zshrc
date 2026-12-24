source "$HOME/.shell_config/base.sh"

reload() { exec zsh -l; }

HISTFILE="$HOME/.zsh_history"
HISTSIZE=20000
SAVEHIST=10000
setopt histignorealldups appendhistory
autoload -U select-word-style
select-word-style bash

if command -v pyenv >/dev/null; then
  eval "$(pyenv init - zsh)"
fi
load_config "$HOME/.zsh/completion.zsh"
load_config "$HOME/.zsh/prompt.zsh"
if [[ "${TERM_PROGRAM:-}" == iTerm.app ]]; then
  load_config "$HOME/.iterm2_shell_integration.zsh"
fi
load_config "$HOME/.zsh/secrets.zsh"
load_config "$HOME/.zshrc.local"
