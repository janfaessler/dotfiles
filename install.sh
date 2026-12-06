#!/usr/bin/env bash
# Set up a Mac from this repo. Safe to run again: every step skips what is already there.
#   git clone git@github.com:janfaessler/dotfiles.git ~/dotfiles && ~/dotfiles/install.sh
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
step() { printf '\n==> %s\n' "$1"; }

step "Homebrew"
if ! command -v brew >/dev/null 2>&1 && [ ! -x /opt/homebrew/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

step "Packages from Brewfile"
# Failures here (e.g. one package) do not stop the script.
brew bundle --file="$DOTFILES/Brewfile" || echo "!! brew bundle reported problems (see above), continuing"

step "Oh My Zsh"
[ -d "$HOME/.oh-my-zsh" ] || git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"

step "Folders the configs expect"
# ~/.config must exist as a real folder before stow, so stow links per app instead of the whole folder.
mkdir -p "$HOME/.config" "$HOME/.cache/zsh" "$HOME/.local/state/zsh/sessions"

step "Links (stow)"
cd "$DOTFILES" && stow --verbose=1 .

step "tmux plugins (TPM)"
[ -d "$HOME/.tmux/plugins/tpm" ] || git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
"$HOME/.tmux/plugins/tpm/bin/install_plugins"

step "iTerm2 settings from $DOTFILES/iterm2"
# Takes effect the next time iTerm2 starts; changes are saved back to the folder automatically.
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$DOTFILES/iterm2"
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
defaults write com.googlecode.iterm2 NoSyncNeverRemindPrefsChangesLostForFile -bool true
defaults write com.googlecode.iterm2 NoSyncNeverRemindPrefsChangesLostForFile_selection -int 2

step "iTerm2 shell integration and utilities (imgcat, it2copy, …)"
# Copied from the installed app (the download on iterm2.com is older); iTerm2 keeps them updated itself.
# The shell integration also creates ~/.iterm2/bin on first start.
ITERM_RES=/Applications/iTerm.app/Contents/Resources
if [ -f "$ITERM_RES/iterm2_shell_integration.zsh" ]; then
  [ -f "$HOME/.iterm2_shell_integration.zsh" ] || cp "$ITERM_RES/iterm2_shell_integration.zsh" "$HOME/.iterm2_shell_integration.zsh"
  mkdir -p "$HOME/.iterm2" && cp -Rn "$ITERM_RES/utilities/." "$HOME/.iterm2/"
else
  echo "!! iTerm2 not found, skipping shell integration"
fi

step "Secret scan before every commit (gitleaks)"
git -C "$DOTFILES" config core.hooksPath .githooks

step "macOS settings"
"$DOTFILES/macos.sh"

step "Done"
echo "Machine-specific settings go in ~/.zshrc.local (not in git). Open a new terminal."
