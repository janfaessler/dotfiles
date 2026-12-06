#!/usr/bin/env bash
# macOS settings. Safe to run again. Keyboard settings take effect after logging out.
set -euo pipefail

# --- Keyboard ---
defaults write NSGlobalDomain KeyRepeat -int 2                 # very fast repeat
defaults write NSGlobalDomain InitialKeyRepeat -int 15         # short delay before repeat
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false  # holding a key repeats it (hjkl in Neovim)
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

# --- Appearance ---
defaults write NSGlobalDomain AppleInterfaceStyle -string Dark

# --- Finder ---
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true   # hidden files
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXPreferredViewStyle -string clmv  # column view
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder FXDefaultSearchScope -string SCcf  # search the current folder
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true  # no .DS_Store on network drives
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true      # … and on USB drives

# --- Dock ---
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock tilesize -int 43
defaults write com.apple.dock show-recents -bool false

# --- Screenshots ---
mkdir -p "$HOME/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Screenshots"

killall Finder Dock SystemUIServer 2>/dev/null || true
echo "macOS settings applied. Log out and back in for the keyboard settings."
