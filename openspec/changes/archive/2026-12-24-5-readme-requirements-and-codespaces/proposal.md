# Proposal: #5

## Why

The README names no program that a reader must install before `install.sh` (#5). The script only links files, so a shell without starship shows the default prompt with no message. The section on GitHub Codespaces shows only the VS Code settings, but Codespaces takes its dotfiles repository from the settings of the GitHub account. The two setup examples name different clone paths.

## What Changes

- Add the section "Requirements" to the README. It names zsh (set as the login shell), git, starship and tmux, and says that `install.sh` links files, moves a regular file that it replaces to `<name>.backup` and installs no packages.
- Add the GitHub Codespaces step: select "Automatically install dotfiles" and choose this repository. The step links the page of GitHub that owns the setting.
- Set `dotfiles.targetPath` to `~/.dotfiles`, the path of the clone example.
- The change edits one document and alters no behavior that a consumer observes. It sets `skip_specs: true`.
- The change fits one pull request.

## Capabilities

None. The change has no spec delta.

## Impact

- A person who copies the new VS Code settings gets the clone in `~/.dotfiles` in each new container. `install.sh` resolves its own folder, so a clone in `~/dotfiles` continues to work.

## Feasibility

Checked at `main` (f0c0a4c) on 2026-12-24:

- `install.sh` ran in an empty home folder, with a `PATH` that held only `bash`, `dirname`, `ln`, `mkdir`, `mv`, `rm` and `touch`. It exited 0, linked each file, moved an existing `.zshrc` to `.zshrc.backup` and gave no message about zsh, git, starship or tmux.
- An interactive zsh with `zsh/.zshrc` and no starship on `PATH` printed no message and kept the default prompt `%m%# `.
- `git grep -nE 'chsh|apt|brew|dnf' -- install.sh zsh tmux starship` prints nothing: no file installs a package or changes the login shell.
- The page "Personalizing GitHub Codespaces for your account" of docs.github.com gives the step: in the Codespaces settings, under "Dotfiles", select "Automatically install dotfiles" and choose the repository from the list. The page says that the repository is one that you own, that GitHub clones it and looks for `install.sh` first, and that only a new codespace gets a change.
- `src/spec-common/dotfiles.ts` of devcontainers/cli gives the target path to `git clone` and `cd` with no quotes, so the shell expands `~/.dotfiles`.

## Existing Tool Considered

The Codespaces setting of GitHub and the `dotfiles.*` settings of the VS Code Dev Containers extension clone the repository and run `install.sh`. The change documents them. It builds no code and deletes no internal code.
