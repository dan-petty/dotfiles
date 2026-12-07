# Design

## Context

`zsh/.zshrc` holds four blocks after the history and navigation options: the completion system, the starship prompt, the alias file, and `PATH` additions. The starship block tests `command -v starship`, and the `PATH` block is last, so the test reads the `PATH` the shell inherited. zsh reads `~/.zprofile` only for a login shell, and the shells this file serves are interactive shells that need no login. See `proposal.md` for the reproduction and the version of each command.

The repository has no test runner: it holds no `Makefile`, no `pyproject.toml` and no `tests` directory. Its only automatic check of a shell file is shellcheck, in the check `Workflows / Lint`, and that check reads each tracked `*.sh` file.

## Goals / Non-Goals

**Goals:**

- The starship test sees the three directories, whatever `PATH` the shell inherited.
- An interactive zsh, and a zsh started from it, holds one copy of each `PATH` directory.
- One command proves both goals by running the real zsh on the real startup file.

**Non-Goals:**

- Rewriting the `PATH` beyond keeping the first copy of each entry: no reordering of the entries that the shell inherited, and no removal of a directory the user put there.
- Changing `install.sh`, `starship/starship.toml` or the alias file.
- Adding a CI job that runs the check: the issue asks for the startup file, and the repository has no job that runs a shell script.

## Decisions

- Move the whole `# PATH additions` block, its comment line and its one `export` line, above the `# Prompt (Starship)` block, and leave every other block where it is. The moved block sits between the completion block and the prompt block, which is the smallest edit that puts the three directories in `PATH` before the test. The candidate file with this edit printed `1` for the first criterion and no line for the second.
- Add `typeset -U PATH path` on the line before the `export`, inside the moved block, so the flag is set before the assignment that needs it and no other line changes. The block becomes three lines: the comment, the `typeset` and the `export`.
- Keep the three directories and their order in the assignment: `${HOME}/.local/bin`, `${HOME}/bin` and `/usr/local/bin`, in front of the inherited `PATH`. The issue names that list, and `/usr/local/bin` already appears in it.
- Prove the change with `tests/test_zshrc.sh`, a bash script that copies `zsh/.zshrc` into a temporary `HOME` that holds an executable stub `starship` only in `$HOME/.local/bin`, starts `env -i HOME=<temporary home> PATH=/usr/bin:/bin zsh -o no_global_rcs -i -c ...` twice, and exits 1 with a `FAIL:` line on the first criterion that fails. It fails on the base file, which printed `no`, and passes with the planned file. The script copies the startup file instead of running `install.sh`, so it writes nothing outside the temporary directory and needs no git configuration.
- Let the check assert only what a shell prints: the `STARSHIP_RAN` value and the output of `print -l $path | sort | uniq -d`. It reads no value out of `zsh/.zshrc`, so a later edit that keeps the behavior keeps the check green.
- Keep `README.md` unchanged. It names `zsh/` as the zsh configuration and names no test directory (`openspec/changes/4-replace-the-xterm-256color-default-terminal/` on `main` already plans adding the `tests/` entry for #4), so leaving `README.md` unchanged avoids a conflict and makes no sentence of it false.

## Rejected alternatives

- Keep the block order and test for `~/.local/bin/starship` by its full path: it finds starship in one directory only, and the issue rejects it for that reason.
- `typeset -U path` only: `zsh -f -c 'typeset -U path; export PATH="/a:/b:/a:$PATH"; print -l $path | sort | uniq -d'` printed `/a`, so the scalar assignment keeps both copies. `typeset -U PATH path` printed nothing in the same command.
- `typeset -U PATH` only: it deduplicates the scalar assignment of this one line with zsh 5.9.2, but an assignment through the array keeps both copies: `zsh -f -c 'typeset -U PATH; path=(/a /b /a); print -l -- $path'` printed `/a`, `/b` and `/a`, while `typeset -U PATH path` printed `/a` and `/b`. The manual recommends the flag on both interfaces: "for variables with shared values it is therefore recommended to set the flag for all interfaces, e.g. typeset -U PATH path." The second name costs nothing.
- A manual dedupe loop that rewrites `PATH` from `${(u)path}` and exports it again: it adds two lines to keep, and `${(u)path}` keeps the same first copies, so it buys nothing that the builtin attribute does not do at every assignment.
- Move the block to `~/.zprofile` or `~/.zshenv`: `zsh -i` reads no `.zprofile`. With `$HOME/.zprofile` holding `echo ZPROFILE_RAN`, `env -i HOME=<temporary home> PATH=/usr/bin:/bin zsh -o no_global_rcs -i -c 'echo done'` printed `done`, and the same command with `-l` printed `ZPROFILE_RAN`. A new file would also need a link in `install.sh`.
- Add a grep of `zsh/.zshrc` to the check for the line order and the `typeset` line: it reads the file rather than running it, and the two live commands already fail on the base and pass on the fix, each on its own criterion.

## Risks / Trade-offs

- The flag also applies to every later assignment to `PATH` in that shell, including one a user types at the prompt, so a directory that a user prepends twice keeps one copy. That is the behavior the issue asks for, and it is named in the proposal's Impact.
- The check needs zsh on the machine that runs it; it was run with zsh 5.9.2. The lint check runs only shellcheck, which reads the script's syntax: `shellcheck tests/test_zshrc.sh` exits 0 with shellcheck 0.11.0, and it must keep exiting 0 because the lint check reads every tracked `*.sh` file.
- The check places its stub only in `$HOME/.local/bin`, so it proves the first directory of the assignment and not `/usr/local/bin`. The criteria of the issue name that one directory, and a stub in a system directory would write outside the temporary `HOME`.
