#!/usr/bin/env bash
# =============================================================================
# Dotfiles Installation & Symlink Bootstrapper
# Compatible with macOS, Linux, Devcontainers, and GitHub Codespaces
# =============================================================================

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"

echo "======================================================"
echo " Installing dotfiles from: ${DOTFILES_DIR}"
echo "======================================================"

mkdir -p "${CONFIG_DIR}"
mkdir -p "${CONFIG_DIR}/git"

link_file() {
    local src="$1"
    local dest="$2"

    if [ -L "${dest}" ]; then
        rm -f "${dest}"
    elif [ -f "${dest}" ] || [ -d "${dest}" ]; then
        echo "Backing up existing ${dest} to ${dest}.backup"
        mv "${dest}" "${dest}.backup"
    fi

    echo "Linking ${src} -> ${dest}"
    ln -sfn "${src}" "${dest}"
}

# 1. Shell (Zsh)
link_file "${DOTFILES_DIR}/zsh/.zshrc" "${HOME}/.zshrc"
link_file "${DOTFILES_DIR}/zsh/aliases.zsh" "${HOME}/.aliases.zsh"

# 2. Git
# Git reads these two files by default, so the installer needs no global write.
link_file "${DOTFILES_DIR}/git/.gitconfig" "${CONFIG_DIR}/git/config"
link_file "${DOTFILES_DIR}/git/.gitignore_global" "${CONFIG_DIR}/git/ignore"

# Git writes a `--global` value to the XDG config when ~/.gitconfig is missing, which is the tracked
# file. So ~/.gitconfig stays a machine file: drop the link of an earlier install, keep a regular
# file as it is, and seed an empty one when none exists.
if [ -L "${HOME}/.gitconfig" ]; then
    rm -f "${HOME}/.gitconfig"
fi
if [ ! -e "${HOME}/.gitconfig" ]; then
    touch "${HOME}/.gitconfig"
fi

# 3. Starship Prompt
link_file "${DOTFILES_DIR}/starship/starship.toml" "${CONFIG_DIR}/starship.toml"

# 4. Tmux
link_file "${DOTFILES_DIR}/tmux/.tmux.conf" "${HOME}/.tmux.conf"

echo "======================================================"
echo " ✓ Dotfiles installation complete!"
echo "======================================================"
