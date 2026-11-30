# Tasks

## 1. Run the shared workflow lint

Kind: other.

- [x] 1.1 Add the caller `.github/workflows/lint.yml` of the reusable workflow `lint.yml` at v0.3.0
  - Verification: `$ actionlint` and `$ zizmor --offline .github/` exit 0
  - Verification: `$ git ls-files -z '*.sh' | xargs -0 -r shellcheck` exits 0

## 2. Declare the check

Kind: other.

- [x] 2.1 Run `copier update --vcs-ref=:current: --data required_checks='Workflows / Lint' --skip-answered --defaults`
  - Verification: `$ uvx copier@9.19.1 update --vcs-ref=:current: --skip-answered --defaults` changes no file (`git status --short --untracked-files=no` prints nothing)

## 3. Document the check

Kind: other.

- [x] 3.1 Name the check in the README
  - Verification: `$ pre-commit run --from-ref origin/main --to-ref HEAD` exits 0

## Workflow follow-up

- Pending a person: apply `github/repository.yaml` to the live ruleset after `Workflows / Lint` passed on `main` and each open pull request reports it.
