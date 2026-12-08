# git-config Specification

## Purpose

An installed machine reads the tracked git settings and global ignore rules from the paths git uses by default, and a `git config --global` write stays in the machine's own `~/.gitconfig`, so no global git write edits the checkout.

## Requirements

### Requirement: The installer links the tracked git settings to the XDG paths

The installer SHALL link the tracked `git/.gitconfig` to `${CONFIG_DIR}/git/config` and the tracked `git/.gitignore_global` to `${CONFIG_DIR}/git/ignore`, where `${CONFIG_DIR}` is `$XDG_CONFIG_HOME` when that variable is set and `$HOME/.config` otherwise.

#### Scenario: The tracked settings are read from the XDG config

- **WHEN** `HOME` is a new empty directory, `XDG_CONFIG_HOME` is unset, `./install.sh` runs from the checkout, and `git config --show-origin --get pull.rebase` runs with that `HOME`.
- **THEN** the output names `<home>/.config/git/config` as the origin and prints `true`.

#### Scenario: The global ignore rules are read from the XDG ignore file

- **WHEN** `HOME` is a new empty directory, `./install.sh` runs from the checkout, a scratch repository holds a `.DS_Store` file, and `git check-ignore -v .DS_Store` runs in that repository with that `HOME`.
- **THEN** the output names `<home>/.config/git/ignore` and the `.DS_Store` rule.

### Requirement: A global git write stays outside the checkout

After the installer runs, a `git config --global` write SHALL land in a regular `~/.gitconfig`, and the checkout SHALL stay clean.

#### Scenario: A global write after an install leaves the checkout clean

- **WHEN** `HOME` is a new empty directory, `./install.sh` runs from the checkout, `git config --global test.key 1` runs with that `HOME`, and `git status --porcelain` runs in the checkout.
- **THEN** `git status --porcelain` prints no line and `<home>/.gitconfig` holds `test.key = 1`.

### Requirement: The installer keeps the machine gitconfig

The installer SHALL remove a `~/.gitconfig` symlink and SHALL create `~/.gitconfig` as an empty regular file when no file of that name exists. It SHALL leave an existing regular `~/.gitconfig` unchanged, and it SHALL create no `~/.gitconfig.backup`.

#### Scenario: A symlink of an earlier install becomes an empty regular file

- **WHEN** `~/.gitconfig` is a symlink to `git/.gitconfig` of the checkout, `HOME` is that directory, and `./install.sh` runs from the checkout.
- **THEN** `test -f ~/.gitconfig && ! test -L ~/.gitconfig && ! test -s ~/.gitconfig` exits 0 and `git status --porcelain` in the checkout prints no line.

#### Scenario: A regular machine config stays as it is

- **WHEN** `~/.gitconfig` is a regular file that holds `[user] name = Example`, its sha256 is recorded, and `./install.sh` runs with that `HOME`.
- **THEN** the sha256 of `~/.gitconfig` is unchanged and `~/.gitconfig.backup` does not exist.

### Requirement: The installer writes no global git configuration

The installer SHALL run no `git config` command, and it SHALL NOT create `~/.gitignore_global`.

#### Scenario: The installer holds no global git write

- **WHEN** `grep -n 'git config' install.sh` runs in the checkout.
- **THEN** it prints no line and exits 1.

#### Scenario: A fresh install has no legacy global ignore link

- **WHEN** `HOME` is a new empty directory and `./install.sh` runs from the checkout.
- **THEN** `test ! -e ~/.gitignore_global && test ! -L ~/.gitignore_global` exits 0.

### Requirement: The config directory holds the git folder

The installer SHALL create `${CONFIG_DIR}/git`, and it SHALL NOT create `${CONFIG_DIR}/starship`.

#### Scenario: The config directory holds the git folder and no starship folder

- **WHEN** `HOME` is a new empty directory, `XDG_CONFIG_HOME` is unset, and `./install.sh` runs from the checkout.
- **THEN** `test -d ~/.config/git && test ! -d ~/.config/starship` exits 0.
