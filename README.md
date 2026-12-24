# Nathan’s dotfiles

Bash, Zsh, Git and PowerShell settings with a macOS setup script. Keep the checkout in a permanent location because the links point into it.

## Set up a Mac

Install Apple’s Command Line Tools with `xcode-select --install` and [Homebrew](https://brew.sh/). From the checkout, preview the package and link plan.

```sh
./script/bootstrap.sh
```

Review lines starting with `Keep existing`. The linker skips existing files, directories and broken links. If you already have a shell configuration, merge it first or keep a backup outside the checkout. In particular, keep the shared shell directory and the startup files together.

```sh
./script/bootstrap.sh --apply
```

Open a fresh Terminal window. Run the preview again to check for remaining conflicts. To manage links alone, use `./script/link.sh` and then `./script/link.sh --apply`. Both scripts work from any directory. There is no overwrite flag.

## What gets installed

- Homebrew Git, wget, jq, ripgrep, fzf and tree. Zsh uses Pure from `~/.local/share/pure` when present. Otherwise the bootstrap installs Pure through Homebrew.
- GitHub CLI and uv when absent. An existing LTS Node installation is reused. A fresh setup requests Homebrew’s Node 26 line. The home-level `.nvmrc` follows LTS for optional nvm users. Project versions take precedence when running `nvm use` in a project.
- VS Code, Ghostty, OrbStack, Rectangle, Tailscale and NordVPN when absent from the system and user Applications folders.

The script leaves existing applications in place and skips a blanket Homebrew upgrade. It does not sign in to services, change macOS preferences, or install Docker Desktop or language-specific SDKs. Bash and Zsh pick up Homebrew on Apple silicon and Intel Macs. Zsh uses a simple prompt if Pure is unavailable. Bash and Zsh initialize nvm at startup if it is installed. Node, npm and npx resolve directly to executables from the first command. Optional pyenv, Docker completions and iTerm2 integrations load only when available.

## Personal settings

The shared Git config includes `~/.gitconfig_local`. On a fresh setup, set identity outside the checkout.

```sh
git config --file ~/.gitconfig_local user.name "Your Name"
git config --file ~/.gitconfig_local user.email "Your Git email"
git config --get user.email
```

If the linker kept an existing `~/.gitconfig`, that file remains active. To use the shared config, first preserve the existing file, move your personal settings into `~/.gitconfig_local`, and run the linker again. Check the effective values with `git config --show-origin --get user.name` and `git config --show-origin --get user.email`.

Keep local Zsh overrides in `~/.zshrc.local`. The legacy ignored `~/.zsh/secrets.zsh` is still supported. Store credentials in a password manager. Keep SSH agent configuration in `~/.ssh/config`.

## Tests and other platforms

Run `./script/test.sh` to check syntax, startup, Git identity, link conflicts and repeat runs in a temporary home. On macOS the test substitutes a fake Homebrew for the installation step.

On Linux the bootstrap only links files. See [PowerShell setup](powershell/README.md) for Windows.
