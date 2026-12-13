load_config() {
  if [ -r "$1" ]; then . "$1"; fi
}
load_config "$HOME/.shell_config/path.sh"
load_config "$HOME/.shell_config/aliases.sh"
load_config "$HOME/.shell_config/functions.sh"

# Use standalone Node immediately. Load nvm on demand for older projects.
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [ -s "$NVM_DIR/nvm.sh" ]; then
  nvm() {
    unset -f nvm
    . "$NVM_DIR/nvm.sh"
    nvm "$@"
  }
fi
