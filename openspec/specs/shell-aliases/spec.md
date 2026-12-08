# shell-aliases Specification

## Purpose

An interactive zsh that uses these dotfiles defines the aliases of the checkout. The shell sources aliases only from the file `~/.aliases.zsh` that the installer links, and never from the directory where the shell starts.

## Requirements

### Requirement: The installer links the alias file
The installer SHALL link the alias file `zsh/aliases.zsh` of the checkout to `~/.aliases.zsh`, so that an interactive zsh defines the aliases after an install.

#### Scenario: An empty home directory gets the aliases
- **WHEN** the installer runs with `HOME` set to an empty directory.
- **THEN** `~/.aliases.zsh` is a link to `zsh/aliases.zsh`, `git grep -n -F 'zsh/aliases.zsh' install.sh` finds the link call, and `zsh -i -c 'alias ll'` with that `HOME` prints `ll='ls -la --color=auto'`.

### Requirement: The startup file sources aliases only from the home directory
The startup file of zsh SHALL source aliases only from `~/.aliases.zsh`. It SHALL NOT build a source path from `$0` or from the working directory.

#### Scenario: A directory with an alias file runs no code
- **WHEN** an interactive zsh starts in a directory that holds an `aliases.zsh` that prints a marker, and the home directory holds no `~/.aliases.zsh`.
- **THEN** the shell does not print the marker, and `git grep -n -E '\$\{?(0|PWD)' zsh/.zshrc` finds no match.

### Requirement: The alias file is valid zsh syntax
The alias file `zsh/aliases.zsh` SHALL stay valid zsh syntax, so that an interactive zsh can source it.

#### Scenario: Syntax check of the alias file
- **WHEN** a test runs `zsh -n zsh/aliases.zsh`.
- **THEN** the command exits 0 and prints nothing.

### Requirement: The alias file defines no alias for a removed devops command
The alias file `zsh/aliases.zsh` SHALL define no alias for a command that the `devops` CLI no longer provides. It SHALL NOT contain the text `devops ci` and SHALL NOT define the alias `dci`.

#### Scenario: Search the zsh directory for the removed command
- **WHEN** a test runs `grep -rn 'devops ci' zsh/`.
- **THEN** the command prints no line and exits 1.

#### Scenario: Look up the dci alias in a shell
- **WHEN** a test runs `zsh -c 'source zsh/aliases.zsh; alias dci'`.
- **THEN** the command exits 1 and prints no alias definition.

### Requirement: The DevOps CLI aliases name the commands of the CLI
The alias file SHALL define the aliases `d`, `drev` and `dk8s` with the values `devops`, `devops ai review` and `devops k8s`.

#### Scenario: Look up the DevOps CLI aliases
- **WHEN** a test runs `zsh -c 'source zsh/aliases.zsh; alias d drev dk8s'`.
- **THEN** the command exits 0 and prints `d=devops`, `drev='devops ai review'` and `dk8s='devops k8s'`.
