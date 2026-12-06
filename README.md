# dotfiles

zsh (Oh My Zsh), tmux (TPM, Catppuccin), Neovim (kickstart), iTerm2. Linked with GNU Stow.

## New Mac

```sh
git clone git@github.com:janfaessler/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

The script shows a menu of parts (all selected); type numbers to switch parts off, Enter to install.
Without the menu: `install.sh zsh tmux` (only these), `install.sh --all`, `install.sh --list`.

| Part | What it does |
|---|---|
| `brew` | Homebrew and the `Brewfile` (also brings stow, tmux, Neovim, iTerm2) |
| `zsh` | Oh My Zsh; links `.zshrc`, `.zprofile`, `.scripts` |
| `tmux` | links `.tmux.conf`, installs TPM and its plugins |
| `nvim` · `git` · `tools` | link `.config/nvim` · `.config/git` · `.config/btop` + `.config/htop` |
| `iterm2` | points iTerm2 at `iterm2/`, copies its shell integration and utilities from the app |
| `macos` | macOS settings and keyboard shortcuts in `macos.sh` |

The secret scan is always turned on. The script is safe to run again. Restart iTerm2 afterwards.

## Day to day

- **New config file:** put it in the repo at the same path as in `~`, then `cd ~/dotfiles && stow .`
- **Machine-specific settings** (PATHs, local tools): `~/.zshrc.local` — loaded by `.zshrc`, not in git.
- **iTerm2 settings** save themselves to `iterm2/`; commit them when you changed something you want to keep.
- **Secret scan:** every commit is checked by gitleaks (`.githooks/pre-commit`). For a false alarm: `git commit --no-verify`.

## Layout

| Path | What |
|---|---|
| `.zshrc`, `.zprofile` | shell |
| `.tmux.conf` | tmux; plugins in `~/.tmux/plugins` (not in git) |
| `.config/nvim`, `.config/git`, `.config/btop`, `.config/htop` | linked per app into `~/.config` |
| `iterm2/` | iTerm2 settings (not linked; iTerm2 reads the folder) |
| `Brewfile`, `install.sh`, `macos.sh`, `.githooks/` | setup only (not linked, see `.stow-local-ignore`) |
