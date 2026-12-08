# Tasks

## 1. Add the live check and move the PATH block

Kind: behavior. Reads: `zsh/.zshrc`. Changes: `tests/test_zshrc.sh`, `zsh/.zshrc`.

- [x] 1.1 Write `tests/test_zshrc.sh`: a bash script with `set -euo pipefail` that resolves the repository root from `BASH_SOURCE`, copies `zsh/.zshrc` into a `mktemp -d` home as `.zshrc`, and writes an executable stub `starship` in that home's `.local/bin` that prints `STARSHIP_RAN=1` for `init`. It then asserts that `env -i HOME=<temporary home> PATH=/usr/bin:/bin zsh -o no_global_rcs -i -c "print -r -- \${STARSHIP_RAN:-no}"` prints `1`, and that `env -i HOME=<temporary home> PATH=/usr/bin:/bin zsh -o no_global_rcs -i -c "zsh -o no_global_rcs -i -c 'print -l \$path | sort | uniq -d'"` prints nothing. It removes the temporary home on exit, and on the first criterion that fails it prints one line starting `FAIL:` and exits 1.
  - Verification: `$ bash tests/test_zshrc.sh` exits 1 before the edit of 1.2 and prints `FAIL: the shell printed 'no' and not '1', so it did not run the starship in ~/.local/bin`
  - Verification: `$ shellcheck tests/test_zshrc.sh` exits 0
- [x] 1.2 Edit `zsh/.zshrc`: delete the `# PATH additions` comment line and the `export PATH="${HOME}/.local/bin:${HOME}/bin:/usr/local/bin:${PATH}"` line from the end of the file, and put both back above the `# Prompt (Starship)` comment, with `typeset -U PATH path` between the comment and the `export`. Keep one blank line between the `export` and the `# Prompt (Starship)` comment, and leave every other line where it is, so the file reads: the completion block, `# PATH additions`, `typeset -U PATH path`, the `export`, a blank line, the `# Prompt (Starship)` block, a blank line, the `# Load Aliases` block.
  - Verification: `$ bash tests/test_zshrc.sh` exits 0 and prints `PASS: starship ran from ~/.local/bin and the nested shell repeated no PATH entry`
  - Verification: `$ zsh -n zsh/.zshrc` exits 0
  - Verification: `$ pre-commit run --files zsh/.zshrc tests/test_zshrc.sh` exits 0

## Workflow follow-up

- Archive the change in the last commit of the pull request with `devops openspec archive 3-move-path-before-starship-check-and`, as `AGENTS.md` asks.
- Pending a person: merge the pull request of this change; a pull request of this repository merges only by a person.
- Pending an agent: after the merge, run `bash tests/test_zshrc.sh` at the merge commit of `main` and post its `PASS: starship ran from ~/.local/bin and the nested shell repeated no PATH entry` line in one comment on #3.
