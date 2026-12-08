# Proposal: #2

## Why

`install.sh:39` links `~/.gitconfig` to the tracked `git/.gitconfig`, so each `git config --global` write edits a file of the checkout. `install.sh:41` is the first such write, and `gh auth setup-git` and a VS Code Dev Container write there too. At `main` (298997f) with git 2.55.0, `./install.sh` in a temporary `HOME` left ` M git/.gitconfig` in the checkout, which stops the next `git pull` at `pull.rebase = true` of `git/.gitconfig:8-9` (#2).

## What Changes

- `install.sh:17`: `mkdir -p "${CONFIG_DIR}/git"` replaces `mkdir -p "${CONFIG_DIR}/starship"`, a directory that no file uses, because `install.sh:44` links `starship.toml` into `${CONFIG_DIR}` directly.
- `install.sh:39` and `install.sh:40` link `git/.gitconfig` to `${CONFIG_DIR}/git/config` and `git/.gitignore_global` to `${CONFIG_DIR}/git/ignore`. Git reads `$XDG_CONFIG_HOME/git/config` before `~/.gitconfig`, and the default of `core.excludesFile` is `$XDG_CONFIG_HOME/git/ignore`, so both tracked files still apply.
- After those links, the git section removes a `~/.gitconfig` symlink, so the link of an earlier install goes away, and it creates `~/.gitconfig` as an empty regular file when no file of that name exists. A `git config --global` write then stays on the machine. An existing regular `~/.gitconfig` stays as it is, and git reads it last, so its values override the tracked ones.
- **BREAKING** for a fresh install: the installer no longer creates `~/.gitignore_global` (an earlier link at that path stays untouched on an already installed machine). `install.sh:41` (`git config --global core.excludesfile`) is deleted, so the installer runs no `git config` command.
- `git/.gitconfig` and `git/.gitignore_global` keep their content, and `README.md` keeps its structure entry, which names those two files of the checkout.
- The change alters behavior that a user of the installer observes: where `git config --global` writes, where git reads the tracked settings, and which file holds the global ignores. So it carries the spec delta of the new capability `git-config` and sets no `skip_specs`.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `git-config`: the installer places the tracked git settings and global ignores on the paths git reads by default, and it leaves `~/.gitconfig` to the machine, so a global git write never edits the checkout.

### Modified Capabilities

None.

## Impact

- Code: `install.sh`
- Specs: the new capability `git-config`
- Files of an installed home directory: new links `${CONFIG_DIR}/git/config` and `${CONFIG_DIR}/git/ignore`, a regular `~/.gitconfig`, no new `~/.gitignore_global`, no `${CONFIG_DIR}/starship` directory
- The change deletes two lines of `install.sh`: the `mkdir` of `${CONFIG_DIR}/starship` and the `git config --global` write. It adds no file.

## Feasibility

Confirmed against the real system at `main` (298997f) on 2026-12-08, with git 2.55.0, bash 5.3.15 and shellcheck 0.11.0.

- A clone of the checkout in a scratch directory, `HOME` set to a new empty directory and `XDG_CONFIG_HOME` unset: `./install.sh` exited 0, and `git status --porcelain` in the clone printed ` M git/.gitconfig`. `git diff -- git/.gitconfig` shows the added line `excludesfile = <temporary home>/.gitignore_global` under `[core]`, which is the write of `install.sh:41` through the link of `install.sh:39`.
- The same clone with the four edits of this change and the same empty `HOME`: `git status --porcelain` printed nothing, `git config --global test.key 1` wrote `[test] key = 1` into `~/.gitconfig`, `git config --show-origin --get pull.rebase` printed `file:<home>/.config/git/config` and `true`, and `git check-ignore -v .DS_Store` in a scratch repository printed `<home>/.config/git/ignore:2:.DS_Store`.
- With the same edited clone and `~/.gitconfig` deleted, `git config --global test.key 2` wrote into the tracked `git/.gitconfig` and left ` M git/.gitconfig`, because `$XDG_CONFIG_HOME/git/config` exists as a link. So the empty `~/.gitconfig` is necessary.
- With the same edited clone and a `~/.gitconfig` that holds `[user] name = Example`, the install exited 0, the sha256 of the file stayed the same, and no `~/.gitconfig.backup` appeared.
- With the same edited clone and a `~/.gitconfig` that is a symlink to `git/.gitconfig`, the install exited 0 and `test -f && ! test -L && ! test -s` passed on `~/.gitconfig`.
- `shellcheck install.sh` exits 0 on the edited file, and a second `./install.sh` in the same home directory exits 0 and changes no link.
- Upstream: the section FILES of git-config (https://git-scm.com/docs/git-config) reads `$XDG_CONFIG_HOME/git/config` and then `~/.gitconfig`, "with last value found taking precedence over values read earlier", and the option `--global` writes to `~/.gitconfig` "rather than the repository `.git/config`", and to `$XDG_CONFIG_HOME/git/config` only when that file exists and `~/.gitconfig` does not. The section DESCRIPTION of gitignore (https://git-scm.com/docs/gitignore) gives the default of `core.excludesFile` as `$XDG_CONFIG_HOME/git/ignore`, or `$HOME/.config/git/ignore` when that variable is unset or empty.
- The issue builds as written: the four edits are the remedy of #2, and the plan adds no compensating code and no compatibility path.

## Existing Tool Considered

The alternatives check of 2026-11-13 in #2 has verdict `none`. chezmoi (MIT, https://github.com/twpayne/chezmoi) deploys dotfiles but does not change where `git config --global` writes, and GNU Stow and dotbot manage their own link sets and would replace this installer. The change edits `install.sh` only: 3 lines change, 1 line is deleted and 6 lines are added. Written cost to build it: about 3,000 tokens and 20 minutes to write and verify, and no ongoing keep cost, because git reads the two default paths itself. It deletes the `mkdir -p "${CONFIG_DIR}/starship"` line and the `git config --global core.excludesfile` line of `install.sh`.

## Dependencies

None.
