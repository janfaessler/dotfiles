# ====================== Oh My Zsh ======================
export ZSH="$HOME/.oh-my-zsh"
export ZSH_COMPDUMP="$HOME/.cache/zsh/.zcompdump-${HOST}-${ZSH_VERSION}"
export HISTFILE="$HOME/.local/state/zsh/history"
export SHELL_SESSION_DIR="$HOME/.local/state/zsh/sessions"
export SHELL_SESSION_FILE="$SHELL_SESSION_DIR/$TERM_SESSION_ID"

ZSH_THEME="apple"

BREW_PREFIX="${HOMEBREW_PREFIX:-/opt/homebrew}"

# zsh-autocomplete must load before Oh My Zsh runs compinit
source "$BREW_PREFIX/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh"

plugins=(
	git
	macos
	sublime
	brew
)

source $ZSH/oh-my-zsh.sh


#============ Editors ===========
export EDITOR='subl -w'

#============  opencode ===========
export PATH="$HOME/.opencode/bin:$PATH"

# ================= ALIAS ===================
alias ls="eza --long --color=always --icons=always" 

# ====================== FZF conf ======================
# Set up FZF key bindings and fuzzy completion
# Keymaps for this is available at https://github.com/junegunn/fzf-git.sh
export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git "
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"

export FZF_DEFAULT_OPTS="--height 50% --layout=default --border --color=hl:#2dd4bf"

# Setup fzf previews
export FZF_CTRL_T_OPTS="--preview 'bat --color=always -n --line-range :500 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --icons=always --tree --color=always {} | head -200'"

# fzf preview for tmux
export FZF_TMUX_OPTS=" -p90%,70% "  

# ================ Initializers and Sources ==============
source <(fzf --zsh) # fzf key bindings: Ctrl-T, Alt-C, Ctrl-R
source ~/.scripts/fzf-git.sh # fzf git

eval "$(zoxide init zsh)" # zoxide

# ============ Machine-specific settings (not in git) ============
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# brew installations
source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

test -e "$HOME/.iterm2_shell_integration.zsh" && source "$HOME/.iterm2_shell_integration.zsh" || true

# must stay the last line: zsh-syntax-highlighting wraps everything loaded before it
source "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
