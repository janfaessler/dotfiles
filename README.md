# dotfiles

zsh (Oh My Zsh), tmux (TPM, Catppuccin), Neovim (kickstart), iTerm2. Linked with GNU Stow.

## New Mac

```sh
git clone git@github.com:janfaessler/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

The script is safe to run again. It installs Homebrew and the `Brewfile`, Oh My Zsh and TPM,
links everything with `stow .`, points iTerm2 at `iterm2/`, copies iTerm2's shell integration
and utilities from the app, turns on the secret scan and applies the macOS settings in `macos.sh`.
Restart iTerm2 afterwards.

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
