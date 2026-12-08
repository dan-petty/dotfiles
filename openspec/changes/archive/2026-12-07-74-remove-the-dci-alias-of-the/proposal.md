# Proposal

## Why

`zsh/aliases.zsh:43` defines `alias dci="devops ci"`, and devops-cli removed the `devops ci` command in dan-petty/devops-cli#8578, first released in v0.291.0, so `dci` now fails. `install.sh:36` links that alias file to `~/.aliases.zsh`, and `zsh/.zshrc:35-36` sources it, so every interactive shell that these dotfiles install gets the broken alias. Issue #74.

## What Changes

- Delete the line `alias dci="devops ci"` of `zsh/aliases.zsh`. The `# DevOps CLI` group keeps `d`, `drev` and `dk8s` with their current values.
- Change no other file: `install.sh:36` and `zsh/.zshrc:35-36` name the alias file and no alias, and no other file of the checkout names `dci` or `devops ci`.
- Carry a spec delta of the existing capability `shell-aliases` rather than `skip_specs: true`, because the change alters what a shell user observes: a shell that sources the file defines one alias fewer. The delta adds the requirements that the file stays valid zsh syntax, defines no alias for a command that devops-cli removed, and keeps the three remaining DevOps CLI aliases.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `shell-aliases`: adds three requirements. The alias file stays valid zsh syntax; it defines no alias for a command that the `devops` CLI no longer provides, so it holds no `dci` alias and no `devops ci` text; and it keeps `d`, `drev` and `dk8s` with the values `devops`, `devops ai review` and `devops k8s`.

## Impact

- Code: `zsh/aliases.zsh`
- Specs: `shell-aliases`
- Deleted code: the one alias line `zsh/aliases.zsh:43:alias dci="devops ci"`. No test, workflow, document or installer line goes with it.
- No dependency, no command and no configuration of the installer changes.

## Feasibility

- `grep -rnI 'devops ci' --exclude-dir=.git .` on the base tree prints only `./zsh/aliases.zsh:43:alias dci="devops ci"`, so the issue's statement that only this line names the command holds.
- `grep -rn 'dci' --exclude-dir=.git .` on the base tree also prints only `./zsh/aliases.zsh:43:alias dci="devops ci"`, so no document, workflow or test names the alias.
- `install.sh:36:link_file "${DOTFILES_DIR}/zsh/aliases.zsh" "${HOME}/.aliases.zsh"` and `zsh/.zshrc:35:if [ -f "${HOME}/.aliases.zsh" ]; then` with its source line at `zsh/.zshrc:36:    source "${HOME}/.aliases.zsh"` confirm that each interactive shell reads the alias file, as the issue says.
- The upstream premise holds in this runner: `devops --version` prints `devops-cli 0.305.3`, and `devops ci --help` prints `Error: No such command 'ci'.`, while `devops ai review --help` and `devops k8s --help` print their usage. So the `devops ci` command is gone and the commands of `d`, `drev` and `dk8s` remain.
- zsh 5.9.2 on the base tree: `zsh -n zsh/aliases.zsh` exits 0; `zsh -c 'source zsh/aliases.zsh; alias dci'` prints `dci='devops ci'` and exits 0, which is the check that must fail after the change; `zsh -c 'source zsh/aliases.zsh; alias d drev dk8s'` exits 0 and prints `d=devops`, `drev='devops ai review'` and `dk8s='devops k8s'`.
- The repository holds no test suite and no `Makefile`: `list_files` of the root lists no `tests` directory, no `pyproject.toml` and no `Makefile`, so each proof is a shell command that runs offline, and the commit hooks of `.pre-commit-config.yaml` run through `pre-commit`.
- The premise builds as written: the defect is one alias line whose command is gone, the remedy is its deletion, and the plan adds no compensating alias and no compatibility path.

## Existing Tool Considered

The alternatives check of 2026-12-07 in the issue body records the verdict `none`: no open tool detects a stale zsh alias or deletes one, and pre-commit (https://pre-commit.com) runs the git hooks of `.pre-commit-config.yaml` but manages no shell alias. The change builds nothing, because a check that tracks the commands of devops-cli costs more to keep than the one line it deletes. It deletes `zsh/aliases.zsh:43:alias dci="devops ci"` and keeps the other 44 lines of the file.

## Dependencies

None.
