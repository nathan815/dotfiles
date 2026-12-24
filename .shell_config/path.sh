# Shared by Bash, Zsh and bootstrap. Keep repeated sourcing idempotent.
dotfiles_prepend_path() {
  [ -d "$1" ] || return 0
  case ":${PATH-}:" in
    *:"$1":*) ;;
    *) PATH="$1${PATH:+:$PATH}" ;;
  esac
}
for prefix in /opt/homebrew /usr/local; do
  if [ -x "$prefix/bin/brew" ]; then
    export HOMEBREW_PREFIX="$prefix"
    dotfiles_prepend_path "$prefix/sbin"
    dotfiles_prepend_path "$prefix/bin"
    dotfiles_prepend_path "$prefix/opt/node@26/bin"
    break
  fi
done
unset prefix
for dir in "$HOME/go/bin" "$HOME/.rvm/bin" "$HOME/.composer/vendor/bin" \
  "$HOME/Library/Android/sdk/platform-tools" "$HOME/.pyenv/bin" \
  "$HOME/.cargo/bin" "$HOME/.fly/bin" "$HOME/.bun/bin" "$HOME/.local/bin"; do
  dotfiles_prepend_path "$dir"
done
unset dir
export PATH
unset -f dotfiles_prepend_path
