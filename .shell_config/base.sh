load_config() {
  if [ -r "$1" ]; then . "$1"; fi
}
load_config "$HOME/.shell_config/path.sh"
load_config "$HOME/.shell_config/aliases.sh"
load_config "$HOME/.shell_config/functions.sh"
load_config "$HOME/.shell_config/tools.sh"

# Initialize nvm at shell startup if installed. Never wrap Node executables.
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [ -s "$NVM_DIR/nvm.sh" ]; then
  . "$NVM_DIR/nvm.sh"
fi
