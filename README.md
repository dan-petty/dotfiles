# Dotfiles (`dan-petty/dotfiles`)

Personal development configurations, shell customizations, and automated bootstrapping for macOS, Linux, Devcontainers, and GitHub Codespaces.

---

## Requirements

`install.sh` links the configuration files into your home directory and moves a regular file that it replaces to `<name>.backup`. It installs no packages, so it installs none of these programs. Install them first:

- `zsh`, set as your login shell, for example with `chsh -s "$(command -v zsh)"`. It reads `~/.zshrc`.
- `git`: clones this repository and reads `~/.config/git/config`.
- [`starship`](https://starship.rs): draws the prompt. Without it, `.zshrc` leaves the default prompt and prints no message.
- [`tmux`](https://github.com/tmux/tmux/wiki): reads `~/.tmux.conf`.

A devcontainer or a codespace must provide these programs too.

---

## 🚀 Quickstart

### Automated Installation (Standalone)
```bash
git clone https://github.com/dan-petty/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

---

## 🐳 Devcontainers & GitHub Codespaces Integration

You can configure VS Code and GitHub Codespaces to automatically clone and apply these dotfiles in every devcontainer environment.

### VS Code Settings (`settings.json`)
```json
{
  "dotfiles.repository": "dan-petty/dotfiles",
  "dotfiles.targetPath": "~/.dotfiles",
  "dotfiles.installCommand": "install.sh"
}
```

### GitHub Codespaces Settings
GitHub Codespaces takes the repository from the settings of your GitHub account:

1. Open the [Codespaces settings](https://github.com/settings/codespaces).
2. Under **Dotfiles**, select **Automatically install dotfiles** and choose this repository. The setting takes a repository that you own, so fork this one first if it is not yours.

Each new codespace then clones the repository and runs `install.sh`. A codespace that already exists does not change. See [Personalizing GitHub Codespaces for your account](https://docs.github.com/en/codespaces/setting-your-user-preferences/personalizing-github-codespaces-for-your-account).

---

## 📁 Repository Structure

- `install.sh`: Idempotent installation & symlinking script.
- `zsh/`: Zsh shell configuration (`.zshrc`) and productivity aliases (`aliases.zsh`).
- `git/`: Global Git configuration (`.gitconfig`) and global ignores (`.gitignore_global`).
- `starship/`: Minimalist, high-visibility prompt configuration (`starship.toml`).
- `tmux/`: Terminal multiplexer configuration (`.tmux.conf`).
- `tests/`: Shell checks of the tracked files, for example `test_tmux_conf.sh` for `tmux/.tmux.conf`.
- `.github/workflows/lint.yml`: The check `Workflows / Lint`. It runs actionlint, shellcheck (on `install.sh` and each other `*.sh` file) and zizmor on each pull request and on each push to `main`, through the reusable workflow `lint.yml` of [dan-petty/github-workflows](https://github.com/dan-petty/github-workflows).

---

## 📄 License
MIT License. See [LICENSE](LICENSE) for details.
