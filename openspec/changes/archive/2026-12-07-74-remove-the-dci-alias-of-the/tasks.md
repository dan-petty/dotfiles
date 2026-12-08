# Tasks

## 1. Delete the dci alias

Kind: other (a deletion). Reads: `zsh/aliases.zsh`. Changes: `zsh/aliases.zsh`.

- [x] 1.1 Delete the line `alias dci="devops ci"` at `zsh/aliases.zsh:43` and keep the `# DevOps CLI` comment and the aliases `d` at line 42, `drev` at line 43 and `dk8s` at line 44, so the group holds three aliases and the file holds 44 lines.
  - Verification: `$ ! grep -rn 'devops ci' zsh/` exits 0 and prints nothing; on the base tree it prints `zsh/aliases.zsh:43:alias dci="devops ci"` and exits 1
  - Verification: `$ ! git grep -n -w dci -- . ':!openspec'` exits 0 and prints nothing; the pathspec leaves out the plans and the spec, which name the alias
  - Verification: `$ zsh -n zsh/aliases.zsh` exits 0 and prints nothing
  - Verification: `$ ! zsh -c 'source zsh/aliases.zsh; alias dci'` exits 0 and prints nothing; on the base tree it prints `dci='devops ci'` and exits 1
  - Verification: `$ zsh -c 'source zsh/aliases.zsh; alias d drev dk8s'` exits 0 and prints `d=devops`, `drev='devops ai review'` and `dk8s='devops k8s'`
  - Verification: `$ git grep -n -F 'aliases.zsh' install.sh zsh/.zshrc` prints `install.sh:36`, `zsh/.zshrc:35` and `zsh/.zshrc:36`, so the installer link and the source line stay

## 2. Run the commit hooks on the changed file

Kind: other. Reads: `.pre-commit-config.yaml`. Changes: none.

- [x] 2.1 Run the hooks of `.pre-commit-config.yaml` on `zsh/aliases.zsh` and fix what they report.
  - Verification: `$ pre-commit run --files zsh/aliases.zsh` exits 0
  - Verification: `$ git status --short --untracked-files=no` lists only the files of this change, `openspec/changes/archive/2026-12-07-74-remove-the-dci-alias-of-the/`, `openspec/specs/shell-aliases/spec.md` and `zsh/aliases.zsh`

## Workflow follow-up

- Pending a person: merge the pull request into `main`, because a person merges a pull request outside homelab.
- Pending an agent: after the merge, run `zsh -c 'source zsh/aliases.zsh; alias dci'` in a checkout of `main` and post one comment that states it exits 1 with no output, that `zsh -c 'source zsh/aliases.zsh; alias d drev dk8s'` prints `d=devops`, `drev='devops ai review'` and `dk8s='devops k8s'`, and that `grep -rn 'devops ci' zsh/` prints nothing and exits 1.
