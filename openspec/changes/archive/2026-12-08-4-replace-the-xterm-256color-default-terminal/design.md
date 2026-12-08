# Design

## Context

See `proposal.md` — Why. The configuration is one tracked file, `tmux/.tmux.conf`, that `install.sh:47` links to `~/.tmux.conf`, so the value it sets reaches every machine that runs the installer. tmux reads the file when a server starts, and `if-shell` blocks the command queue until its shell command finishes (tmux manual, "COMMAND QUEUE"). The value of `default-terminal` is the `TERM` of each new pane, so it decides which terminfo entry the programs in a pane read.

The pipeline's runner image holds no `tmux` (`command -v tmux` prints nothing, `apt-cache policy tmux` reports no candidate, the root filesystem is read-only), so no job can start a tmux server. It does hold `infocmp` and `tput` from `ncurses-bin`, which Debian marks `Essential: yes`.

## Goals / Non-Goals

**Goals:**

- One line that names a terminal description the manual allows, on every host, without a hand edit of `~/.tmux.conf`.
- 256 colours on a host whose tmux is older than 3.3, where the built-in default is `screen` and 8 colours.
- A check that fails when an xterm value or a lost `Tc` override returns.

**Non-Goals:**

- The `TERM` of the outer terminal, which the user sets before tmux starts; the FAQ notes that `TERM` outside tmux must also show 256 colours.
- The other options of `tmux/.tmux.conf`, and the installer's link, which stay as they are.
- An install of `tmux` in the pipeline, which the read-only root filesystem of the pod forbids.

## Decisions

- **One `if-shell` line that tests the host terminfo.** The line is `if-shell 'infocmp tmux-256color >/dev/null 2>&1' 'set -g default-terminal "tmux-256color"' 'set -g default-terminal "screen-256color"'`. The manual says `if-shell` runs its shell command with `/bin/sh` and executes the first command on success and the second otherwise, so the line needs no tmux version test and no terminfo path. Evidence: `infocmp tmux-256color` exits 0 on this host and 127 through `env PATH=/nonexistent /bin/sh -c '...'`.
- **No `-b` on the `if-shell`.** The manual says "With -b, shell-command is run in the background", and a background test could set the option after the server created the first pane. The cost is one `infocmp` process at each server start, a few milliseconds.
- **Test `infocmp`, not a terminfo file path.** The database path varies by system (`/usr/share/terminfo`, `/lib/terminfo`, `$TERMINFO`, `$TERMINFO_DIRS`), and `infocmp` is the ncurses query that resolves all of them. `ncurses-bin` is `Essential: yes` in Debian, and macOS ships `infocmp` in `/usr/bin`.
- **Two comment lines above the test.** `tmux/.tmux.conf:5` says "Enable 256 colors & true color" today, which names no rule; the new lines name the manual requirement and the two values, so the reason for the test stays with it.
- **Keep `set -ga terminal-overrides ",*256col*:Tc"`.** The override adds the `Tc` capability to the terminfo of the outer terminal, which gives 24-bit colour whatever `default-terminal` is. The tmux FAQ's RGB section says "tmux must be told that the terminal outside supports RGB colour" and gives the flag on `terminal-overrides` for every tmux version.
- **Add `tests/test_tmux_conf.sh` and run the live check where the host holds tmux.** The checkout has no test runner, so the script is the check the `Workflows / Lint` job shellchecks (`README.md:40`) and the check the post-merge agent runs. It proves the offline parts with `/bin/sh`, `infocmp` and `tput`, and where `command -v tmux` succeeds it starts two servers (`-L devops-check` and, with `PATH=/nonexistent`, `-L devops-check2`), reads `show-options -gv default-terminal` from each, and kills them; where it does not, it prints `(no tmux on this host)`, so the reader sees which checks ran.
- **Assert the whole planned line, not only the absence of `xterm`.** A check for `xterm` alone passes for a deleted line, which the manual allows but which costs 256 colours on tmux older than 3.3; the script therefore also requires the exact `if-shell` line and both of its commands.

## Rejected alternatives

- **Delete the `default-terminal` line.** tmux older than 3.3 then uses its built-in default `screen`, and `tput -T screen colors` prints 8 on this host. Ubuntu 22.04 ships tmux 3.2a and Ubuntu 20.04 ships tmux 3.0a (Launchpad), and `README.md:3` names devcontainers as a target.
- **Always `screen-256color`.** It ignores the `tmux-256color` entry of a host that holds it; the tmux FAQ names that entry for modified keys, and it says that with `screen` or `screen-*` tmux behaves like screen and italics are disabled.
- **Always `tmux-256color`.** A host whose terminfo lacks the entry gets a `TERM` that no terminfo describes, so programs fall back to defaults and lose colour; `infocmp tmux-256color` fails there, which is the case the issue names.
- **Keep `xterm-256color`.** The manual says `default-terminal` "must be set to 'screen', 'tmux' or a derivative of them", so the current value is the defect.
- **`set -g default-terminal "tmux"`.** The `tmux` entry is not a 256-colour entry; the FAQ gives `screen-256color` and `tmux-256color` for 256 colours.
- **A comment for old tmux instead of a test.** `install.sh:47` links the tracked file, so a hand edit of `~/.tmux.conf` on an old host changes the checkout and the next install overwrites it.
- **Pick the value with `tmux -V` in the shell test.** A version test names a build, while the entry a host holds is what the `TERM` needs; a distribution binary of tmux 3.3 or later can name `tmux-256color` although its build system held the entry and the host does not (CHANGES, "CHANGES FROM 3.2a TO 3.3").
- **Rely on the tmux 3.3 default and set nothing.** The default is chosen on the build system, not on the host, and it is no default at all before 3.3.

## Risks / Trade-offs

- A host without `infocmp` gets `screen-256color`: 256 colours, and no italics, because tmux treats `screen-*` like screen (FAQ). Mitigation: the test reports which name the host selects, so the loss is visible.
- A pane of a session that was created before the configuration changed keeps its old `TERM`, because `default-terminal` is a session option (CHANGES). Mitigation: the next server start, which is the common case after an install, applies the new value.
- The live check of the issue cannot run in the pipeline, because the runner image holds no `tmux`. Mitigation: `tests/test_tmux_conf.sh` runs it wherever `tmux` exists and prints `(live tmux check ran)`, and it proves the selection with `/bin/sh` — the program that the manual names for the `if-shell` test — plus the exact planned line, in every job.
- The script reads the configuration file. Mitigation: it asserts behavior where it can (`sh -c` of the test the file holds, `tput` of each name, the tmux server where the host holds one) and keeps its file assertions to the planned line, its two comments and the `terminal-overrides` line.

## Migration Plan

No migration: the next server start reads the new line, and `install.sh` re-links the tracked file, so a machine that already ran the installer picks the change up at its next install. Rollback is a revert of the change.

## Unchanged references

- `install.sh:47`: keeps linking `tmux/.tmux.conf` to `~/.tmux.conf`.
- `README.md:39`: keeps naming `tmux/.tmux.conf`; the new `tests/` line follows it.
- The options of `tmux/.tmux.conf` from line 8 on: unchanged.

## Open Questions

- Should a later change run the live tmux check in the pipeline, on an image that holds `tmux`? The runner image holds none today, so `tests/test_tmux_conf.sh` skips that check there and the reader sees `(no tmux on this host)`; an image with `tmux` would let the check gate each pull request. This changes no part of this plan.
