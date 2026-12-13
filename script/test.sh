#!/usr/bin/env bash
# Exercise the linker and startup files without installing software.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home with spaces"
mkdir "$HOME"
cd "$tmp"
unset ZDOTDIR BASH_ENV GIT_CONFIG_GLOBAL
for file in "$root"/script/*.sh "$root"/script/bootstrap/*.sh "$root"/.shell_config/*.sh "$root"/.bash{rc,_profile}; do
  bash -n "$file"
done
for file in "$root"/.zshrc "$root"/.zsh/*.zsh "$root"/.shell_config/*.sh; do
  zsh -n "$file"
done
"$root/script/link.sh" > plan
[[ ! -e "$HOME/.zshrc" ]]
grep -q 'Would link .*\.zshrc' plan
if "$root/script/link.sh" --override 2>/dev/null; then exit 1; fi
printf 'keep me' > "$HOME/.vimrc"
ln -s missing "$HOME/.nvmrc"
mkdir "$HOME/powershell"
"$root/script/link.sh" --apply > first
"$root/script/link.sh" --apply > second
if grep -q '^Linked' second; then exit 1; fi
[[ "$(cat "$HOME/.vimrc")" == 'keep me' ]]
[[ "$(readlink "$HOME/.nvmrc")" == missing ]]
[[ ! -L "$HOME/powershell" && -d "$HOME/powershell" ]]
[[ "$(readlink "$HOME/.zshrc")" == "$root/.zshrc" ]]
[[ ! -e "$HOME/script" && ! -e "$HOME/README.md" ]]
git config --file "$HOME/.gitconfig_local" user.name 'Test User'
[[ "$(git config --global --includes user.name)" == 'Test User' ]]
[[ "$(git config --global init.defaultBranch)" == main ]]
export TERM_PROGRAM=ghostty
bash --noprofile --norc -c 'source "$HOME/.bash_profile"; type reload; type load_config' > bash.out
zsh -fic 'source "$HOME/.zshrc" || exit 1; [[ -n "$PROMPT" ]] && (( $+functions[reload] )) && (( $+functions[compdef] ))' </dev/null 2> zsh.err || { cat zsh.err; exit 1; }
if [[ -s zsh.err ]]; then cat zsh.err; exit 1; fi
echo 'Passed syntax, preview, safe linking, repeat runs, Git identity, Bash and Zsh.'
# Probe command resolution without executing Node or npm.
export NVM_DIR="$HOME/.nvm"
mkdir -p "$NVM_DIR" "$HOME/.local/bin"
printf '%s\n' 'NVM_READY=yes' > "$NVM_DIR/nvm.sh"
for name in node npm npx; do
  ln -s /usr/bin/false "$HOME/.local/bin/$name"
done
for shell in bash zsh; do
  env -u NVM_READY PATH=/usr/bin:/bin "$shell" -c '
    . "$HOME/.shell_config/base.sh"
    [ "$NVM_READY" = yes ] || exit 1
    for name in node npm npx; do
      [ "$(command -v "$name")" = "$HOME/.local/bin/$name" ] || exit 1
    done'
done
env PATH=/usr/bin:/bin zsh -c '[[ "$(command -v npm)" == "$HOME/.local/bin/npm" ]]'
unset NVM_DIR
echo 'Passed immediate Node, npm, npx and nvm startup checks.'

if [[ "$OSTYPE" == darwin* ]]; then
  export HOME="$tmp/clean" BREW_TEST_LOG="$tmp/actions"
  mkdir -p "$HOME/.local/bin"
  export PATH="$HOME/.local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
  cat > "$HOME/.local/bin/brew" <<'STUB'
#!/bin/bash
case "$1" in
  list) exit 0 ;;
  install) echo "$*" >> "$BREW_TEST_LOG" ;;
  *) exit 1 ;;
esac
STUB
  chmod +x "$HOME/.local/bin/brew"
  "$root/script/bootstrap.sh" > preview
  [[ ! -e "$BREW_TEST_LOG" && ! -e "$HOME/.gitconfig" ]]
  grep -q 'brew install --formula git wget jq ripgrep fzf tree pure gh uv node@26' preview
  "$root/script/bootstrap.sh" --apply > applied
  grep -q '^install --formula git wget jq ripgrep fzf tree pure gh uv node@26' "$BREW_TEST_LOG"
  mkdir -p "$HOME/.local/share/pure"
  touch "$HOME/.local/share/pure/"{prompt_pure_setup,async}
  "$root/script/bootstrap.sh" > local-pure
  grep -q '^brew install --formula git wget jq ripgrep fzf tree gh uv node@26' local-pure
  zsh -fc 'source "$HOME/.zsh/prompt.zsh"; [[ "$fpath[1]" == "$HOME/.local/share/pure" ]]'
  [[ -L "$HOME/.gitconfig" ]]
  if grep -Eq 'docker|openjdk|ruby@' "$BREW_TEST_LOG"; then exit 1; fi
  echo 'Passed macOS bootstrap preview and simulated package installation.'
fi
