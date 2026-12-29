# dotfiles

Personal dotfiles, developer tools, system packages, and macOS preferences managed with [mise](https://mise.jdx.dev).

## Requirements

`git` and `curl` are required to bootstrap (pre-installed on macOS via Command Line Tools). On Linux, also install build tools for native extensions:

```bash
sudo apt install git curl procps build-essential
```

## Installation

Install `mise` and adopt this repository as your global `~/.config/mise` configuration:

```bash
curl https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"
mise bootstrap --adopt https://github.com/aemr3/dotfiles.git
```

This will:
1. Install Homebrew formulae, casks, fonts, and Mac App Store apps (`conf.d/packages.toml`).
2. Configure Touch ID for `sudo` and macOS Dock/Finder/Trackpad/Keyboard preferences (`conf.d/macos.toml`).
3. Clone Oh My Zsh, Powerlevel10k, zsh plugins, and tmux `tpm` (`conf.d/repos.toml`).
4. Symlink dotfiles into `$HOME` (`conf.d/dotfiles.toml`), including a `.bashrc` fallback that activates `mise` and hands off interactive login shells to `zsh`.
5. Install all language runtimes and CLI tools (`config.toml`).
6. Run post-bootstrap tasks for Dock apps, keyboard backlight dim timer, and coding agents (`tasks/`).

Restart your terminal after bootstrap completes.

## Day-to-day commands

```bash
# Preview changes without modifying the machine
mise bootstrap --dry-run

# Pull latest changes and re-apply bootstrap
mise bootstrap --update

# Check or apply only dotfiles symlinks
mise dot status
mise dot apply

# Re-run individual bootstrap tasks
mise run macos-post
mise run agents
```

## Layout

- `config.toml` — global settings, `[tools]`, and `[tasks.bootstrap]`
- `conf.d/dotfiles.toml` — `[dotfile_groups.home]` symlink mapping
- `conf.d/packages.toml` — Homebrew formulae, casks, fonts, and Mac App Store apps
- `conf.d/repos.toml` — Oh My Zsh, theme/plugins, and `tpm` repositories
- `conf.d/macos.toml` — `/etc/pam.d/sudo_local` and macOS preferences
- `tasks/` — executable global file tasks (`macos-post`, `agents`)
- `home/` — dotfiles tree mirrored into `~` (`.zshrc`, `.gitconfig`, `.vimrc`, `.p10k.zsh`, `.config/*`, `.local/bin/*`)
