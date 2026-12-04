# Proposal: #61

## Why

Merged pull request #59 copied the project steps of the template into two files, and the copy is not exact. The sentence about a person in `AGENTS.md` is shorter than the sentence of `AGENTS.md.j2` of dan-petty/devops-cli. `openspec/config.yaml` allows 2 retries and has no short list of person steps. A Copier update would conflict with both files.

## What Changes

- Replace the sentence "Only a person merges pull requests, sees a secret value or works on hardware ..." in `AGENTS.md` with the sentence of `src/devops_cli/templates/AGENTS.md.j2` of dan-petty/devops-cli. It names 7 person steps, a second agent in a separate session, 1 retry and a pointer to Agent Steps in SECURITY.md of dan-petty/devops-cli.
- Replace `openspec/config.yaml` with `templates/repository/openspec/config.yaml` of dan-petty/github-workflows (1 retry, 7 person steps).
- Keep `.copier-answers.yml` and the archived change of #57 as they are.
- The change alters two documents and no behavior. It sets `skip_specs: true`. It fits one pull request.
- Pull request #54 would have carried this fix. It is closed, and its branch holds an older copy of the text, so this change starts from `main`.

## Capabilities

None. The change has no spec delta.

## Impact

- A later Copier update finds the same text and no conflict.

## Feasibility

`git diff --no-index` of each file against its template shows the differences above and no other.

## Existing Tool Considered

Copier (MIT) renders the template files. The change builds no code and deletes no internal code.
