# Tasks

## 1. Add the check and replace the default-terminal value

Kind: behavior. Reads: `tmux/.tmux.conf`. Changes: `tests/test_tmux_conf.sh`, `tmux/.tmux.conf`.

- [x] 1.1 Write `tests/test_tmux_conf.sh`: a bash script with `set -euo pipefail` that resolves the repository root from `BASH_SOURCE`, reads `tmux/.tmux.conf`, prints one line starting `FAIL: <reason>` and exits 1 at the first assertion that fails, and prints one line starting `PASS: default-terminal is <name> on this host, screen-256color is the fallback, and the Tc override stays (<state>)` and exits 0 when all pass; two of its reasons are `the config holds an xterm value` and `the config holds no Tc terminal override`. Its assertions: (a) `grep -c 'default-terminal'` finds exactly 1 line and the file holds no `xterm`; (b) the file holds the exact line `if-shell 'infocmp tmux-256color >/dev/null 2>&1' 'set -g default-terminal "tmux-256color"' 'set -g default-terminal "screen-256color"'`; (c) the shell command of that line exits 0 where `infocmp tmux-256color` exits 0, exits nonzero where it does not, and exits nonzero under `env PATH=/nonexistent /bin/sh -c`; (d) each of `screen-256color` and `tmux-256color` that `infocmp` resolves reports `256` from `tput -T <name> colors`; (e) the file holds `set -ga terminal-overrides ",*256col*:Tc"`; (f) where `command -v tmux` succeeds, it starts `tmux -L devops-check -f <config> new-session -d`, requires `tmux -L devops-check show-options -gv default-terminal` to print the name that the host terminfo selects, repeats with `env PATH=/nonexistent <tmux> -L devops-check2 -f <config> new-session -d` and requires `screen-256color`, kills both servers, and ends its `PASS:` line with `(live tmux check ran)`; where it does not, the line ends with `(no tmux on this host)`. The runner image holds no `tmux`, so the live check of (f) runs on a host that holds one.
  - Verification: `$ bash tests/test_tmux_conf.sh` exits 1 before the edit of 1.2 and prints `FAIL: the config holds an xterm value`
  - Verification: `$ shellcheck tests/test_tmux_conf.sh` exits 0
- [x] 1.2 In `tmux/.tmux.conf`, replace lines 5 and 6, the comment `# Enable 256 colors & true color` and `set -g default-terminal "xterm-256color"`, with three lines: the comment `# 256 colours: the tmux manual requires screen, tmux or a derivative of them, so use the`, the comment `# tmux-256color entry of the host terminfo, and screen-256color where the host lacks it`, and the line `if-shell 'infocmp tmux-256color >/dev/null 2>&1' 'set -g default-terminal "tmux-256color"' 'set -g default-terminal "screen-256color"'`. Change no other line: `set -ga terminal-overrides ",*256col*:Tc"` moves from line 7 to line 8 and stays as it is.
  - Verification: `$ bash tests/test_tmux_conf.sh` exits 0 and prints `PASS: default-terminal is tmux-256color on this host, screen-256color is the fallback, and the Tc override stays`, and the line ends `(no tmux on this host)` where the host holds no `tmux`
- [x] 1.3 Run the acceptance checks of #4 that the runner image can run, and paste their output in the pull request. Criteria 2 and 3 of #4 name a tmux server, which the runner image cannot start, so `tests/test_tmux_conf.sh` runs that server check wherever the host holds `tmux` and this task proves the same selection with `/bin/sh`, the program that the tmux manual names for the `if-shell` test.
  - Verification: `$ grep -n 'default-terminal' tmux/.tmux.conf` prints `7:if-shell 'infocmp tmux-256color >/dev/null 2>&1' 'set -g default-terminal "tmux-256color"' 'set -g default-terminal "screen-256color"'` and prints no value that starts with `xterm`
  - Verification: `$ bash -c 'printf "%s %s\n" "$(tput -T tmux-256color colors)" "$(tput -T screen-256color colors)"'` prints `256 256`
  - Verification: `$ bash -c 'env PATH=/nonexistent /bin/sh -c "infocmp tmux-256color >/dev/null 2>&1"; echo rc=$?'` prints `rc=127`
  - Verification: `$ grep -n 'terminal-overrides' tmux/.tmux.conf` prints `8:set -ga terminal-overrides ",*256col*:Tc"`

## 2. Document the folder and run the checks

Kind: documents. Reads: `README.md`, `.pre-commit-config.yaml`. Changes: `README.md`.

- [x] 2.1 In `README.md`, add one line after line 39, the `tmux/` line of the list under "Repository Structure": ``- `tests/`: Shell checks of the tracked files, for example `test_tmux_conf.sh` for `tmux/.tmux.conf`.`` Change no other line.
  - Verification: `$ sed -n 40p README.md | grep -q -F 'tests/'` exits 0 and prints nothing
- [x] 2.2 Run the checks of the repository on the changed files.
  - Verification: `$ pre-commit run --files tmux/.tmux.conf tests/test_tmux_conf.sh README.md` exits 0

## Workflow follow-up

- Archive the change in the last commit of the pull request with `devops openspec archive 4-replace-the-xterm-256color-default-terminal`, as `AGENTS.md` asks.
- Pending a person: merge the pull request of this change; a pull request of this repository merges only by a person.
- Pending an agent: after the merge, run `bash tests/test_tmux_conf.sh` at the merge commit of `main` and post its `PASS:` line in one comment on #4; on the runner image that line reads `PASS: default-terminal is tmux-256color on this host, screen-256color is the fallback, and the Tc override stays (no tmux on this host)`, and on a host that holds `tmux` it ends `(live tmux check ran)`.
