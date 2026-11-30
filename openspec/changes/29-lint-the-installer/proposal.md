# Proposal: #29

## Why

No workflow of this repository runs actionlint, shellcheck or zizmor (#29). Thus no automatic check reads `install.sh` with shellcheck, and the installer moves and links files in the home directory. The reusable workflow `lint.yml` of dan-petty/github-workflows runs the three linters at pinned versions.

## What Changes

- Add the caller `.github/workflows/lint.yml`, which this repository owns. It runs on each pull request and on each push to `main`, with no path filter and with no branch filter on pull requests. Its job `workflows` (name `Workflows`) grants `contents: read` and calls `lint.yml` at the commit `deb3f0d3f375d2d2f3654581007c41771f06fbfd` of the tag v0.3.0.
- The check `Workflows / Lint` is new.
- Run `copier update --vcs-ref=:current: --data required_checks='Workflows / Lint' --skip-answered --defaults`. `.copier-answers.yml` holds the answer, and `github/repository.yaml` declares the check as required. The template stays at v0.2.0.
- The README names the check.
- The change writes no repository setting. A person applies the declared check to the live ruleset.
- The change alters no behavior that a consumer observes: it adds a CI workflow caller, changes a settings file and changes a document. It sets `skip_specs: true`.
- The change fits one pull request.

## Capabilities

None. The change has no spec delta.

## Impact

- Each tracked `*.sh` file must pass shellcheck, the workflows must pass actionlint, and the files of `.github/` must pass zizmor.
- shellcheck does not read the zsh files `zsh/.zshrc` and `zsh/aliases.zsh`: their names do not end in `.sh`.
- The live ruleset `main` requires the new check only after a person applies the declared file. A pull request that is open at the merge of this change reports the check only after a new head or a reopen.

## Feasibility

Command output at `main` (7901ab4) on 2026-11-30:

- `git ls-files .github/workflows` prints only `.github/workflows/pr-title.yml`. `.pre-commit-config.yaml` has no hook for the three linters. `git ls-files '*.sh'` prints `install.sh`.
- The releases API of dan-petty/github-workflows lists v0.3.0 as the newest release. Its tag is the commit `deb3f0d3f375d2d2f3654581007c41771f06fbfd`. That commit holds `.github/workflows/lint.yml`, and the tags v0.1.0 and v0.2.0 do not.
- actionlint 1.7.12, shellcheck 0.11.0 and zizmor 1.33.1, installed from the `mise.toml` and `mise.lock` of that commit, ran the three commands of the called workflow on this tree. Each command exits 0.
- The repository is public, and its title check runs on the GitHub-hosted runner `ubuntu-26.04`, the default of the input `runs-on`.
- The template of dan-petty/github-workflows at v0.3.0 renders no `lint.yml`. The shared Renovate preset turns off the pins of dan-petty/github-workflows only in `pr-title.yml` and `release.yml`, so Renovate updates the new pin.

## Existing Tool Considered

The reusable workflow `lint.yml` of dan-petty/github-workflows (maintained) covers the need: it runs actionlint (MIT), shellcheck (GPL-3.0) and zizmor (MIT). Copier (MIT) renders the declaration, and Renovate (AGPL-3.0) updates the pin. The change builds no code and deletes no internal code.
