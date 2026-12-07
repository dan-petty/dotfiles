# Design

## Decisions

- **Delete the `dci` alias line and keep the other DevOps CLI aliases.** `devops --version` prints `devops-cli 0.305.3` and `devops ci --help` prints `Error: No such command 'ci'.`, so the alias names a command that no longer exists, while `devops ai review --help` and `devops k8s --help` print their usage, so `drev` and `dk8s` still work. `zsh/aliases.zsh:41-45` holds the whole group: `d` at line 42, `dci` at line 43, `drev` at line 44 and `dk8s` at line 45.
- **Edit `zsh/aliases.zsh` and no other file.** `grep -rn 'dci' --exclude-dir=.git .` on the base tree finds only `zsh/aliases.zsh:43`, so no document, workflow, test or installer line names the alias. `install.sh:36:link_file "${DOTFILES_DIR}/zsh/aliases.zsh" "${HOME}/.aliases.zsh"` and `zsh/.zshrc:35-36` name the alias file, not an alias, so they stay as they are.
- **Carry the spec delta of `shell-aliases` instead of `skip_specs: true`.** The rule of `openspec/config.yaml` keeps `skip_specs` for tests, CI workflows, documents and refactors that keep behavior; here a shell that sources the file defines one alias fewer, which a shell user observes.
- **Prove each criterion with a shell command and add no test file.** `list_files` of the root lists no `tests` directory, no `pyproject.toml` and no `Makefile`, so the repository has no test runner to hold a case, and `pre-commit` runs `check-yaml`, `end-of-file-fixer` and the other hooks of `.pre-commit-config.yaml`, no zsh check. The proofs are `grep -rn 'devops ci' zsh/`, `zsh -n zsh/aliases.zsh`, `zsh -c 'source zsh/aliases.zsh; alias dci'` and `zsh -c 'source zsh/aliases.zsh; alias d drev dk8s'`, each offline.
- **Keep the empty-free group heading and the line order of the file.** The remaining `# DevOps CLI` group holds three aliases under its comment at `zsh/aliases.zsh:41`, so the file keeps its sections and its 44 lines.

## Rejected alternatives

- **Point `dci` at `pre-commit run --all-files`.** The name `dci` would not agree with the command, and pre-commit runs from any checkout of this repository, so a user types `pre-commit run --all-files` directly; `.pre-commit-config.yaml` names the hooks and needs no alias. The issue records the same rejection.
- **Keep `dci` and make it print a deprecation notice.** A shell that sources the file would print a warning on every lookup, and the alias still names a command that devops-cli removed; the issue asks for the deletion.
- **Add a check that fails when an alias names a removed devops command.** The alternatives check of 2026-12-07 in the issue body records `none`, and such a check needs a list of the current commands of devops-cli, which a release changes; it would cost more to keep than the line it guards. `pre-commit` runs git hooks, not shell aliases.
- **Rewrite the alias group for the `devops` subcommands that remain.** `devops ai review --help` and `devops k8s --help` show that `drev` and `dk8s` work, and the issue keeps them as they are; a wider alias set is another item.
- **Set `skip_specs` for the change.** The change alters an alias that a consumer observes, so the exception of `openspec/config.yaml` does not apply.

## Unchanged references

- `install.sh:36` and `zsh/.zshrc:35-36` (link and source of the alias file): they name the file and no alias, so they keep working.
- `README.md:36` (structure entry for `zsh/`): it names `.zshrc` and `aliases.zsh` and lists no alias, so it stays true.
- `openspec/specs/shell-aliases/spec.md` requirements about the installer link and the source path: neither mentions an alias of the `devops` CLI, so the delta only adds requirements.
