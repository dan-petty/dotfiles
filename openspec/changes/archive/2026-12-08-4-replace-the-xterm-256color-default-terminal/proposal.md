# Proposal

## Why

`tmux/.tmux.conf:6` sets `set -g default-terminal "xterm-256color"`, and the tmux manual requires `screen`, `tmux` or a derivative of them: with an xterm name, a program in a pane assumes that it talks to xterm directly and can send sequences that tmux handles differently (#4). The file did not change since it was added in 998fd7b, so every install of these dotfiles has given every pane the wrong terminal description.

## What Changes

- `tmux/.tmux.conf:6` becomes one `if-shell` line: it sets `default-terminal` to `tmux-256color` when `infocmp tmux-256color` succeeds on the host, and to `screen-256color` otherwise. The test runs with `/bin/sh`, as the tmux manual describes for `if-shell`, and it has no `-b`, so the configuration waits for the result.
- The comment at `tmux/.tmux.conf:5` becomes two lines that name the manual rule and the two values, so the reason of the test stays with it.
- `set -ga terminal-overrides ",*256col*:Tc"` at `tmux/.tmux.conf:7` stays: it sets 24-bit colour for the outer terminal and does not depend on `default-terminal`.
- New `tests/test_tmux_conf.sh` fails when the configuration holds an xterm value, a `default-terminal` line other than the planned one, a fallback that the host cannot reach, a name whose terminfo reports fewer than 256 colours, or a lost `Tc` override. Where the host holds `tmux`, it also runs the live check of the issue for both branches: `tmux -L <socket> -f tmux/.tmux.conf new-session -d` and `tmux -L <socket> show-options -gv default-terminal`.
- `README.md` gains one line in its list of repository folders, for the new `tests/` folder, so the list stays complete.
- The change alters what a tmux user observes: the `TERM` of every new pane and the capabilities that its terminfo entry reports. So it carries the spec delta of the new capability `tmux-terminal`.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `tmux-terminal`: the tmux configuration sets a terminal description that the tmux manual allows, chosen from the terminfo of the host, with 256 colours in each name and the 24-bit colour override kept.

### Modified Capabilities

None.

## Impact

- Code: `tmux/.tmux.conf` (lines 5 to 7), `tests/test_tmux_conf.sh` (new).
- Specs: the new capability `tmux-terminal`.
- Documents: `README.md` (the list of folders under "Repository Structure" gets a `tests/` line after line 39). `README.md:39` names `tmux/.tmux.conf` and stays right, and `install.sh:47` keeps linking it to `~/.tmux.conf`.
- Users: a machine whose terminfo holds `tmux-256color` gets that name instead of `xterm-256color`; a machine without the entry gets `screen-256color`, which has 256 colours where `screen` has 8.

## Feasibility

- The premise holds at the base commit: `grep -n 'default-terminal' tmux/.tmux.conf` prints `6:set -g default-terminal "xterm-256color"`, and `git log --follow -- tmux/.tmux.conf` lists one commit, 998fd7b.
- `install.sh:47` reads `link_file "${DOTFILES_DIR}/tmux/.tmux.conf" "${HOME}/.tmux.conf"`, so a hand edit of `~/.tmux.conf` changes the checkout and a note for old tmux in a comment does not help.
- Upstream, fetched on 2026-12-07. The tmux manual (https://man.openbsd.org/tmux.1) says of `default-terminal`: "For tmux to work correctly, this must be set to 'screen', 'tmux' or a derivative of them." Of `if-shell` it says: "Execute the first command if shell-command (run with /bin/sh) returns success or the second command otherwise", and "With -b, shell-command is run in the background."
- The tmux CHANGES file (https://github.com/tmux/tmux/blob/master/CHANGES), "CHANGES FROM 3.2a TO 3.3", says: "When building, pick default-terminal from the first of tmux-256color, tmux, screen-256color, screen that is available on the build system (--with-TERM can override)." The pick happens on the build system, so a distribution binary can name `tmux-256color` on a host whose terminfo lacks that entry.
- The tmux FAQ (https://github.com/tmux/tmux/wiki/FAQ) gives both `set -g default-terminal "screen-256color"` and `set -g default-terminal "tmux-256color"` for 256 colours, says "The tmux and tmux-256color descriptions do have such capabilities" of modified keys, and says "As of tmux 2.1, if default-terminal is set to screen or matches screen-*, tmux will behave like screen and italics will be disabled."
- Command output on the host of the plan, with ncurses 6.6.20260608: `infocmp tmux-256color` exits 0, `tput -T tmux-256color colors` prints 256, `tput -T screen-256color colors` prints 256, and `tput -T screen colors` prints 8, so deleting the line costs 256 colours on tmux older than 3.3.
- The planned line and `tests/test_tmux_conf.sh` were run in a scratch copy of the checkout before this plan. With the line in place the script printed `PASS: default-terminal is tmux-256color on this host, screen-256color is the fallback, and the Tc override stays (no tmux on this host)` and exited 0; with an `infocmp` on `PATH` that exits 1 it printed `PASS: default-terminal is screen-256color on this host, ...`; on the base file it printed `FAIL: the config holds an xterm value` and exited 1; `shellcheck tests/test_tmux_conf.sh` exits 0.
- `env PATH=/nonexistent /bin/sh -c 'infocmp tmux-256color >/dev/null 2>&1'` exits 127, so the second branch of the planned line runs where `infocmp` is missing.
- The runner image of the pipeline holds no `tmux`: `command -v tmux` prints nothing, `apt-cache policy tmux` reports no candidate, and the root filesystem is read-only, so no job of the pipeline can start a tmux server. `tests/test_tmux_conf.sh` therefore runs the live check only where the host holds `tmux`, and the plan proves the selection with `/bin/sh`, the program that the manual names for the `if-shell` test, plus the exact planned line.
- The checkout holds no `tests` directory, no `pyproject.toml` and no `Makefile`, so no test runner exists. `tests/test_tmux_conf.sh` is a bash script, and the check `Workflows / Lint` shellchecks `install.sh` and each other `*.sh` file (`README.md:40`).
- The issue builds as written: the remedy is one line and its comment, `tests/test_tmux_conf.sh` proves them, and the plan adds no compensating code and no compatibility path.

## Existing Tool Considered

The alternatives check of 2026-11-13 in #4 records the verdict `none` with `Tool: none found`, and its list of what the search lacked says: "The pre-3.3 screen-256color fallback still has to be documented by hand" — the `if-shell` test removes that manual step, because the server picks the value from the terminfo of the host at each start.

tmux itself (ISC, maintained) does the work of the fix: the configuration only asks it for the value, so the one-line fix builds no code. The change does build one check, `tests/test_tmux_conf.sh`, because the issue gives acceptance criteria that name a tmux server and the pipeline has no `tmux`. A test framework such as bats-core (MIT, maintained) would add a runner and an install step to a checkout that has neither, and no job would run it; a plain bash script that the existing `Workflows / Lint` job already shellchecks adds no dependency. Estimated cost of the script: one agent session of about 30 000 tokens and 15 minutes to write and run; to keep it, one edit when the planned line changes, because it reads only the planned line, its two comments and the `terminal-overrides` line; to fix it, one edit of the same size. A dotfile manager such as chezmoi, GNU Stow or dotbot would replace `install.sh` and still would not decide the value. The change deletes the `set -g default-terminal "xterm-256color"` line of `tmux/.tmux.conf` and the comment above it.

## Dependencies

None.
