# Proposal: #3

## Why

`zsh/.zshrc:30` tests for the `starship` command before `zsh/.zshrc:40` adds `${HOME}/.local/bin`, `${HOME}/bin` and `/usr/local/bin` to `PATH`, and zsh reads no `~/.profile`: it reads `.zshenv`, `.zprofile`, `.zshrc` and `.zlogin`. A shell that inherits a `PATH` without those directories therefore finds no starship installed in `~/.local/bin`, and the prompt stays plain. The same block also prepends the three directories in every nested shell, so each level adds another copy. Issue #3.

## What Changes

- `zsh/.zshrc` moves its `# PATH additions` block, the comment and the one `export` line, above the `# Prompt (Starship)` block, so the three directories are in `PATH` when the starship test runs. The other blocks keep their order.
- That block gains one line, `typeset -U PATH path`, before the `export`, so zsh keeps only the first copy of each `PATH` entry and a nested shell repeats none of the three directories.
- `tests/test_zshrc.sh` is a new live check: it copies `zsh/.zshrc` into a temporary `HOME` that holds a stub `starship` only in `~/.local/bin`, starts an interactive zsh with `PATH=/usr/bin:/bin`, and asserts that the stub ran and that a nested interactive zsh prints no repeated `PATH` entry. It fails on the current file and passes after the two edits above.
- The change alters what a shell user observes: a shell with an inherited `PATH` runs starship, and `PATH` holds each directory once. So it carries the spec delta of the new capability `shell-path`; it does not set `skip_specs`.
- No document changes. `README.md` names `zsh/` as the zsh configuration and names no test directory today (`openspec/changes/4-replace-the-xterm-256color-default-terminal/` on `main` already plans adding the `tests/` line for #4), so leaving `README.md` unchanged avoids a conflict and makes no sentence of it false.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `shell-path`: the zsh startup file sets `PATH` before it looks for starship, and an interactive zsh keeps one copy of each `PATH` directory, also in a shell started from another.

### Modified Capabilities

None.

## Impact

- Code: `zsh/.zshrc`, and the new `tests/test_zshrc.sh`
- Specs: the new capability `shell-path`
- `typeset -U PATH path` also applies to every later assignment to `PATH` in that shell, including one a user types at the prompt: a repeated directory is dropped from then on.
- The check `Workflows / Lint` runs shellcheck on each tracked `*.sh` file, so it reads the new script; no workflow runs the script itself.
- Dependencies: none.

## Feasibility

Checked on 2026-12-08 against `main` (298997f), with zsh 5.9.2, bash 5.3.15 and shellcheck 0.11.0.

- `grep -n 'starship\|PATH' zsh/.zshrc` prints `30:if command -v starship &>/dev/null; then`, `31: eval "$(starship init zsh)"`, `39:# PATH additions` and `40:export PATH="${HOME}/.local/bin:${HOME}/bin:/usr/local/bin:${PATH}"`. The line numbers of the issue hold, and `git log --oneline -2 -- zsh/.zshrc` ends at `0f3163a fix(security): Source aliases only from the home directory (#21)`, the commit that removed the two lines the issue accounts for.
- The base file fails both acceptance criteria. With a temporary `HOME` that holds a copy of `zsh/.zshrc` and an executable stub `starship` in `$HOME/.local/bin` that prints `STARSHIP_RAN=1` for `init zsh`, `env -i HOME=<temporary home> PATH=/usr/bin:/bin zsh -o no_global_rcs -i -c 'print -r -- ${STARSHIP_RAN:-no}'` printed `no`. From that shell, `zsh -o no_global_rcs -i -c 'print -l $path | sort | uniq -d'` printed `$HOME/.local/bin`, `$HOME/bin` and `/usr/local/bin`.
- With the planned file, the two commands printed `1` and nothing. The candidate file was the base file with the block moved and the one line added, so the edit builds as written.
- `typeset -U path` alone does not dedupe a scalar assignment: `zsh -f -c 'typeset -U path; export PATH="/a:/b:/a:$PATH"; print -l $path | sort | uniq -d'` printed `/a`. With `typeset -U PATH path` in the same command it printed nothing. `typeset -U PATH` alone dedupes that scalar assignment but not an assignment through the array: `zsh -f -c 'typeset -U PATH; path=(/a /b /a); print -l -- $path'` printed `/a`, `/b` and `/a`, and `typeset -U PATH path` printed `/a` and `/b`. The zsh manual (`typeset`, `-U`) recommends the flag on both interfaces: "for variables with shared values it is therefore recommended to set the flag for all interfaces, e.g. typeset -U PATH path."
- `zsh -n zsh/.zshrc` exits 0 on the base and on the candidate file, and `shellcheck tests/test_zshrc.sh` exits 0 on the planned script, which matters because the check `Workflows / Lint` runs shellcheck on each tracked `*.sh` file.
- The repository holds no `Makefile`, no `pyproject.toml` and no `tests` directory, so no test runner and no `make` target exists to run a check. A bash script that starts the real zsh is the only check that proves these two criteria, and each of its steps is a command with a fixed result.
- A shell started with `zsh -i` reads no `.zprofile`: with `$HOME/.zprofile` holding `echo ZPROFILE_RAN`, `env -i HOME=<temporary home> PATH=/usr/bin:/bin zsh -o no_global_rcs -i -c 'echo done'` printed `done`, and the same command with `-l` instead of `-i` printed `ZPROFILE_RAN` first. So the PATH block cannot move to a profile file.
- The issue builds as written: the two cited lines exist, the remedy is one moved block and one added line, and the plan adds no compatibility path.

## Existing Tool Considered

No open tool covers this need. The alternatives check of 2026-12-07 in #3 records verdict `none`, and its searches returned no tool that rewrites this repository's startup file or that prepends a directory to `PATH` once. zsh's own builtin `typeset -U` (zsh 5.9.2, in the manual) does the deduplication, so the configuration fix builds no code: it moves one existing block and adds one line. The change does build one check, `tests/test_zshrc.sh`, because the repository has no test runner and `bats-core` (MIT, maintained) would add a runner and install step that no CI job runs; a plain bash script that `Workflows / Lint` already shellchecks adds no dependency. Estimated cost of `tests/test_zshrc.sh`: one agent session of about 30 000 tokens and 15 minutes to build, and a small edit of the same order to keep or fix if the test setup changes. The change deletes no internal code.
