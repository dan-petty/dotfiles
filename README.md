# dotfiles

These are my shell, Git, prompt and tmux settings. One script sets them up on macOS, Linux, dev containers and GitHub Codespaces. They're set up for how I work, but feel free to borrow anything that's useful.

## Requirements

`install.sh` links the settings into your home directory. If a file is already there, the script keeps it as `<name>.backup`. It doesn't install any programs, so install these first:

- `zsh`, set as your login shell, for example with `chsh -s "$(command -v zsh)"`. It reads `~/.zshrc`.
- `git`: clones this repository and reads `~/.config/git/config`.
- [`starship`](https://starship.rs): draws the prompt. Without it, `.zshrc` leaves the default prompt and prints no message.
- [`tmux`](https://github.com/tmux/tmux/wiki): reads `~/.tmux.conf`.

A dev container or a codespace needs these programs too.

## Install

```bash
git clone https://github.com/dan-petty/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

## Dev containers and GitHub Codespaces

VS Code and GitHub Codespaces can apply these dotfiles in every new container.

### VS Code

Add this to your `settings.json`:

```json
{
  "dotfiles.repository": "dan-petty/dotfiles",
  "dotfiles.targetPath": "~/.dotfiles",
  "dotfiles.installCommand": "install.sh"
}
```

### GitHub Codespaces

Codespaces reads the repository from your GitHub account settings:

1. Open the [Codespaces settings](https://github.com/settings/codespaces).
2. Under **Dotfiles**, select **Automatically install dotfiles** and choose this repository. The setting only takes a repository that you own, so fork this one first.

Each new codespace then clones the repository and runs `install.sh`. Codespaces that you already have stay as they are. See [Personalizing GitHub Codespaces for your account](https://docs.github.com/en/codespaces/setting-your-user-preferences/personalizing-github-codespaces-for-your-account).

## What's in the repository

- `install.sh`: links the settings into your home directory. You can run it again at any time.
- `zsh/`: the Zsh settings (`.zshrc`) and aliases (`aliases.zsh`).
- `git/`: the global Git settings (`.gitconfig`) and ignore list (`.gitignore_global`).
- `starship/`: the prompt (`starship.toml`).
- `tmux/`: the tmux settings (`.tmux.conf`).
- `.devcontainer/`: the dev container of this repository. It has `zsh`, `starship` and `tmux`, so you can try a change of the settings and run the checks in `tests/` there. It does not run `install.sh`.
- `tests/`: shell checks of these files, for example `test_tmux_conf.sh` for `tmux/.tmux.conf`.
- `.github/workflows/lint.yml`: The check `Workflows / Lint`. It runs actionlint, shellcheck (on `install.sh` and each other `*.sh` file) and zizmor on each pull request and on each push to `main`, through the reusable workflow `lint.yml` of [dan-petty/github-workflows](https://github.com/dan-petty/github-workflows).

## License

MIT. See [LICENSE](LICENSE).
