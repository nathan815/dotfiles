#!/usr/bin/env bash
set -euo pipefail
[[ "$OSTYPE" == darwin* ]] || exit 1
apply=false
case "${1:---dry-run}" in
  --apply) apply=true ;;
  --dry-run) ;;
  *) exit 2 ;;
esac
[[ $# -le 1 ]] || exit 2
if ! xcode-select -p >/dev/null 2>&1; then
  echo 'Install Apple developer tools with xcode-select --install first.'
  if "$apply"; then exit 1; fi
fi
root=$(cd "$(dirname "$0")/../.." && pwd -P)
if ! command -v brew >/dev/null; then source "$root/.shell_config/path.sh"; fi
export PATH="$HOME/.local/bin:$PATH"
if ! command -v brew >/dev/null; then
  echo 'Install Homebrew from https://brew.sh first.'
  if "$apply"; then exit 1; fi
fi

# Keep existing standalone tools, including Apple silicon release archives.
formulae=(git wget jq ripgrep fzf tree)
if [[ ! -r "$HOME/.local/share/pure/prompt_pure_setup" || ! -r "$HOME/.local/share/pure/async" ]]; then
  formulae+=(pure)
fi
for tool in gh uv; do
  if ! command -v "$tool" >/dev/null; then formulae+=("$tool"); fi
done
if ! command -v node >/dev/null || ! node -p 'process.release.lts || ""' 2>/dev/null | grep -q .; then
  formulae+=(node@26)
fi

casks=()
add_app() {
  if [[ ! -d "/Applications/$1.app" && ! -d "$HOME/Applications/$1.app" ]]; then
    casks+=("$2")
  fi
}
add_app 'Visual Studio Code' visual-studio-code
add_app Ghostty ghostty
add_app OrbStack orbstack
add_app Rectangle rectangle
add_app Tailscale tailscale-app
add_app NordVPN nordvpn

ensure_packages() {
  kind=$1
  shift
  local missing=() pkg installed=''
  if command -v brew >/dev/null; then
    installed=$(brew list --"$kind" -1)
  fi
  for pkg in "$@"; do
    if ! grep -Fxq "$pkg" <<< "$installed"; then missing+=("$pkg"); fi
  done
  if (( ${#missing[@]} )); then
    echo "brew install --$kind ${missing[*]}"
    if "$apply"; then brew install --"$kind" "${missing[@]}"; fi
  fi
}
ensure_packages formula "${formulae[@]}"
if (( ${#casks[@]} )); then ensure_packages cask "${casks[@]}"; fi
