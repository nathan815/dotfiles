#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd -P)
apply=false
case "${1:---dry-run}" in
  --dry-run|--dryrun|-d) ;;
  --apply) apply=true ;;
  *) echo "Usage: $0 [--dry-run | --apply]" >&2; exit 2 ;;
esac
[[ $# -le 1 && -n "$HOME" && "$HOME" != / ]] || exit 2

# Only link reviewed paths. Never replace a file, directory or dangling link.
for item in .bash .bash_profile .bashrc .gitconfig .gitignore_global \
  .iterm2_shell_integration.bash .iterm2_shell_integration.zsh .nvmrc \
  .shell_config .vimrc .zsh .zshenv .zshrc oh-my-posh powershell; do
  src="$root/$item"
  dst="$HOME/$item"
  [[ -e "$src" ]] || { echo "Missing $src" >&2; exit 1; }
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    continue
  elif [[ -e "$dst" || -L "$dst" ]]; then
    echo "Keep existing $dst"
  elif "$apply"; then
    ln -s "$src" "$dst"
    echo "Linked $dst"
  else
    echo "Would link $dst -> $src"
  fi
done
