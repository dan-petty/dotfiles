# tmux-terminal Specification

## Purpose

A tmux server that reads this configuration gives every new pane a terminal description that the tmux manual allows, chosen from the terminfo of the host, with 256 colours and 24-bit colour for the outer terminal.

## Requirements

### Requirement: The default terminal is a screen or tmux name

`tmux/.tmux.conf` SHALL set `default-terminal` to a value that starts with `screen` or `tmux`, and it SHALL hold exactly one `default-terminal` line. It SHALL NOT hold an `xterm` value.

#### Scenario: The configuration names no xterm value

- **WHEN** `bash tests/test_tmux_conf.sh` runs in the checkout.
- **THEN** it exits 0 and prints a line that starts `PASS: default-terminal is `, and it prints no line that starts `FAIL: the config holds an xterm value`.

### Requirement: The value follows the terminfo of the host

The configuration SHALL set `default-terminal` to `tmux-256color` when `infocmp tmux-256color` exits 0 on the host, and to `screen-256color` otherwise. The test of the configuration SHALL run with `/bin/sh`, as the tmux manual describes for `if-shell`.

#### Scenario: A host that holds tmux-256color

- **WHEN** `infocmp tmux-256color` exits 0 on the host, and `bash tests/test_tmux_conf.sh` runs in the checkout.
- **THEN** it exits 0 and prints `PASS: default-terminal is tmux-256color on this host, screen-256color is the fallback, and the Tc override stays`.

#### Scenario: A host without tmux-256color

- **WHEN** `infocmp tmux-256color` exits nonzero on the host, and `bash tests/test_tmux_conf.sh` runs in the checkout.
- **THEN** it exits 0 and prints `PASS: default-terminal is screen-256color on this host, screen-256color is the fallback, and the Tc override stays`.

#### Scenario: No infocmp on the PATH of the server

- **WHEN** `env PATH=/nonexistent /bin/sh -c 'infocmp tmux-256color >/dev/null 2>&1'` runs.
- **THEN** it exits 127, so the configuration runs its `screen-256color` command.

#### Scenario: The server reports the value where the host holds tmux

- **WHEN** the host holds `tmux`, and `bash tests/test_tmux_conf.sh` runs in the checkout.
- **THEN** it exits 0, prints a `PASS:` line that ends `(live tmux check ran)`, and the server reports the same `default-terminal` value that the terminfo of the host selects, also when the server starts with `PATH=/nonexistent`.

### Requirement: Each selectable name gives 256 colours

Each terminal name that the configuration can select MUST report 256 colours in the terminfo of the host.

#### Scenario: Colour count of each name that the host holds

- **WHEN** `infocmp screen-256color` exits 0 and `tput -T screen-256color colors` runs, and likewise for `tmux-256color` where `infocmp tmux-256color` exits 0.
- **THEN** each command prints `256`.

### Requirement: The 24-bit colour override stays

The configuration MUST keep `set -ga terminal-overrides ",*256col*:Tc"`, which sets 24-bit colour for the outer terminal.

#### Scenario: The override line stays

- **WHEN** `bash tests/test_tmux_conf.sh` runs in the checkout.
- **THEN** it exits 0 and prints no line that starts `FAIL: the config holds no Tc terminal override`.
