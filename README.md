# Dotfiles (`dan-petty/dotfiles`)

Personal development configurations, shell customizations, and automated bootstrapping for macOS, Linux, Devcontainers, and GitHub Codespaces.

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
  "dotfiles.targetPath": "~/dotfiles",
  "dotfiles.installCommand": "install.sh"
}
```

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
