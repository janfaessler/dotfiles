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

# --- Keyboard shortcuts ---
# Menu shortcuts (all apps): @ = Cmd, ~ = Option, ^ = Ctrl, $ = Shift
defaults write NSGlobalDomain NSUserKeyEquivalents -dict-add "Move to LG HDR 4K" '@~^$/'   # ⌃⌥⇧⌘/

# System shortcuts (System Settings → Keyboard → Keyboard Shortcuts).
# hotkey <id> <char> <keycode> <modifiers>  — values read from com.apple.symbolichotkeys.
# Modifier bits: ⇧ 131072, ⌃ 262144, ⌥ 524288, ⌘ 1048576, numpad 2097152, fn/arrows 8388608.
hotkey() {
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$1" \
    "<dict><key>enabled</key><true/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>$2</integer><integer>$3</integer><integer>$4</integer></array></dict></dict>"
}
hotkey 27  65535 48  524288    # ⌥Tab       next window of the same app
hotkey 64  65535 49  1048576   # ⌘Space     Spotlight
hotkey 79  65535 123 8650752   # ⌃←         move left a space
hotkey 81  65535 124 8650752   # ⌃→         move right a space
hotkey 237 102   3   1048576   # ⌘F         window: fill
hotkey 240 52    86  4063232   # ⌃⌥⇧⌘num4   window: tile left
hotkey 241 54    88  4063232   # ⌃⌥⇧⌘num6   window: tile right
hotkey 242 56    91  4063232   # ⌃⌥⇧⌘num8   window: tile top
hotkey 243 50    84  4063232   # ⌃⌥⇧⌘num2   window: tile bottom
hotkey 244 55    89  4063232   # ⌃⌥⇧⌘num7   window: tile top-left
hotkey 245 57    92  4063232   # ⌃⌥⇧⌘num9   window: tile top-right
hotkey 246 49    83  4063232   # ⌃⌥⇧⌘num1   window: tile bottom-left
hotkey 247 51    85  4063232   # ⌃⌥⇧⌘num3   window: tile bottom-right
# apply the system shortcuts without logging out
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true

killall Finder Dock SystemUIServer 2>/dev/null || true
echo "macOS settings applied. Log out and back in for the keyboard settings."
