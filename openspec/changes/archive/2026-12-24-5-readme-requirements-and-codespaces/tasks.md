# Tasks

## 1. Correct the README

Kind: documents.

- [x] 1.1 Add the section "Requirements"
  - Verification: `$ rg -n -A 12 '^## Requirements' README.md` prints zsh, git, starship and tmux, and says that `install.sh` links files, moves a replaced file to `<name>.backup` and installs no packages
- [x] 1.2 Add the GitHub Codespaces step and the link to its documentation
  - Verification: `$ rg -n 'Automatically install dotfiles|docs.github.com/en/codespaces' README.md` prints the step and the link
- [x] 1.3 Use `~/.dotfiles` in both setup examples
  - Verification: `$ rg -n 'git clone|dotfiles.targetPath' README.md` prints two lines that name `~/.dotfiles`, and no line that names `~/dotfiles`
