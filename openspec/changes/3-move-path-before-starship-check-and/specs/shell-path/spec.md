# shell-path Specification

## Purpose

An interactive zsh that reads the startup file of these dotfiles finds a starship installed in the home bin directories, also when the shell inherits a `PATH` without them, and keeps one copy of each `PATH` directory in a shell started from another.

## ADDED Requirements

### Requirement: The startup file sets PATH before it looks for starship

The zsh startup file SHALL add `${HOME}/.local/bin`, `${HOME}/bin` and `/usr/local/bin` to `PATH` before it tests for the `starship` command.

#### Scenario: A starship that only the home local bin holds

- **WHEN** `HOME` is a temporary directory that holds a copy of `zsh/.zshrc` as `.zshrc` and an executable stub `starship` only in `$HOME/.local/bin`, whose `init` output is `STARSHIP_RAN=1`
- **THEN** `env -i HOME=<temporary home> PATH=/usr/bin:/bin zsh -o no_global_rcs -i -c 'print -r -- ${STARSHIP_RAN:-no}'` prints `1`, and `bash tests/test_zshrc.sh` exits 0

### Requirement: An interactive zsh keeps one copy of each PATH directory

An interactive zsh that reads the startup file SHALL hold one copy of each `PATH` directory, also in a shell started from another interactive zsh.

#### Scenario: A zsh started from another zsh

- **WHEN** a first interactive zsh reads a copy of `zsh/.zshrc` in a temporary `HOME` and starts a second interactive zsh
- **THEN** `print -l $path | sort | uniq -d` in the second shell prints no line, and `bash tests/test_zshrc.sh` exits 0
