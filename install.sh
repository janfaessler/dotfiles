#!/usr/bin/env bash
# Set up a Mac from this repo. Safe to run again: every step skips what is already there.
#   git clone git@github.com:janfaessler/dotfiles.git ~/dotfiles && ~/dotfiles/install.sh
#
#   install.sh              menu: choose the parts to install
#   install.sh zsh tmux     install only these parts
#   install.sh --all        install everything without asking
#   install.sh --list       show the parts
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
step() { printf '\n==> %s\n' "$1"; }
warn() { printf '!! %s\n' "$1"; }

# --- Parts (macOS ships bash 3.2: plain arrays, no associative ones) ---
PARTS=(brew zsh tmux nvim git tools iterm2 macos)
DESCS=(
  "Homebrew and the packages in Brewfile"
  "zsh: Oh My Zsh, .zshrc, .zprofile, .scripts"
  "tmux: .tmux.conf and plugins (TPM)"
  "Neovim config (.config/nvim)"
  "git config (.config/git)"
  "btop and htop configs"
  "iTerm2 settings, shell integration and utilities"
  "macOS settings and keyboard shortcuts (macos.sh)"
)
# Paths each part links into ~ with stow (empty = links nothing).
LINKS=(
  ""
  ".zshrc .zprofile .scripts"
  ".tmux.conf .tmux"
  ".config/nvim"
  ".config/git"
  ".config/btop .config/htop"
  ""
  ""
)
SELECTED=()   # 1/0 per part, same order as PARTS

list_parts() {
  local i
  for i in "${!PARTS[@]}"; do printf '  %-7s %s\n' "${PARTS[$i]}" "${DESCS[$i]}"; done
}
select_all() { local i; for i in "${!PARTS[@]}"; do SELECTED[$i]=$1; done; }
is_on() { local i; for i in "${!PARTS[@]}"; do [ "${PARTS[$i]}" = "$1" ] && [ "${SELECTED[$i]}" = 1 ] && return 0; done; return 1; }

menu() {
  local i choice n mark
  select_all 1
  while true; do
    printf '\nWhich parts should be installed?\n'
    for i in "${!PARTS[@]}"; do
      if [ "${SELECTED[$i]}" = 1 ]; then mark=x; else mark=' '; fi
      printf '  %d [%s] %-7s %s\n' "$((i + 1))" "$mark" "${PARTS[$i]}" "${DESCS[$i]}"
    done
    printf 'Numbers switch parts on/off (e.g. "3 7"), a = all, n = none, Enter = install, q = quit: '
    read -r choice || { printf '\nNothing installed.\n'; exit 0; }   # Ctrl-D
    case "$choice" in
      "") return ;;
      q|Q) echo "Nothing installed."; exit 0 ;;
      a|A) select_all 1 ;;
      n|N) select_all 0 ;;
      *) for n in $choice; do
           if [[ "$n" =~ ^[0-9]+$ ]] && [ "$n" -ge 1 ] && [ "$n" -le "${#PARTS[@]}" ]; then
             i=$((n - 1))
             if [ "${SELECTED[$i]}" = 1 ]; then SELECTED[$i]=0; else SELECTED[$i]=1; fi
           else
             warn "\"$n\" is not a number from the list"
           fi
         done ;;
    esac
  done
}

# --- Choose the parts ---
case "${1:-}" in
  -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; printf '\nParts:\n'; list_parts; exit 0 ;;
  --list) list_parts; exit 0 ;;
  --all) select_all 1 ;;
  "") if [ -t 0 ]; then menu; else select_all 1; fi ;;
  *) select_all 0
     for arg in "$@"; do
       found=0
       for i in "${!PARTS[@]}"; do
         if [ "${PARTS[$i]}" = "$arg" ]; then SELECTED[$i]=1; found=1; fi
       done
       if [ "$found" = 0 ]; then warn "unknown part \"$arg\". Parts:"; list_parts; exit 1; fi
     done ;;
esac

chosen=""
for i in "${!PARTS[@]}"; do
  if [ "${SELECTED[$i]}" = 1 ]; then chosen="$chosen ${PARTS[$i]}"; fi
done
if [ -z "$chosen" ]; then echo "No part chosen, nothing to do."; exit 0; fi
step "Installing:$chosen"

# Later parts need brew's tools on the PATH even when the brew part is not chosen.
if [ -x /opt/homebrew/bin/brew ]; then eval "$(/opt/homebrew/bin/brew shellenv)"; fi

# --- brew ---
if is_on brew; then
  step "Homebrew"
  if ! command -v brew >/dev/null 2>&1 && [ ! -x /opt/homebrew/bin/brew ]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  eval "$(/opt/homebrew/bin/brew shellenv)"

  step "Packages from Brewfile"
  # Failures here (e.g. one package) do not stop the script.
  brew bundle --file="$DOTFILES/Brewfile" || warn "brew bundle reported problems (see above), continuing"
fi

# --- zsh ---
if is_on zsh; then
  step "Oh My Zsh"
  [ -d "$HOME/.oh-my-zsh" ] || git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
  mkdir -p "$HOME/.cache/zsh" "$HOME/.local/state/zsh/sessions"
fi

# --- Links (stow) for the chosen parts: the others' paths are passed to stow as ignores ---
ignores=()
any_links=0
for i in "${!PARTS[@]}"; do
  for path in ${LINKS[$i]}; do
    if [ "${SELECTED[$i]}" = 1 ]; then
      any_links=1
    else
      ignores+=("--ignore=$(printf '%s' "$path" | sed 's/\./\\./g')")   # stow takes regexes
    fi
  done
done
if [ "$any_links" = 1 ]; then
  if ! command -v stow >/dev/null 2>&1; then
    warn "stow not found (it comes with the brew part), skipping the links"
  else
    step "Links (stow)"
    # ~/.config must exist as a real folder before stow, so stow links per app instead of the whole folder.
    mkdir -p "$HOME/.config"
    cd "$DOTFILES" && stow --verbose=1 ${ignores[@]+"${ignores[@]}"} .
  fi
fi

# --- tmux ---
if is_on tmux; then
  step "tmux plugins (TPM)"
  [ -d "$HOME/.tmux/plugins/tpm" ] || git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
  if command -v tmux >/dev/null 2>&1; then
    "$HOME/.tmux/plugins/tpm/bin/install_plugins"
  else
    warn "tmux not installed (it comes with the brew part), skipping the plugin install"
  fi
fi

# --- iterm2 ---
if is_on iterm2; then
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
    warn "iTerm2 not found, skipping shell integration"
  fi
fi

# --- Always: protects this repo, whatever was chosen ---
step "Secret scan before every commit (gitleaks)"
git -C "$DOTFILES" config core.hooksPath .githooks

# --- macos ---
if is_on macos; then
  step "macOS settings"
  "$DOTFILES/macos.sh"
fi

step "Done"
if is_on zsh; then echo "Machine-specific settings go in ~/.zshrc.local (not in git)."; fi
echo "Open a new terminal."
