# Design

## Decisions

- The caller is a file of this repository. The template renders no caller of `lint.yml`, so no Copier update changes the file.
- The workflow has no path filter, and `pull_request` has no branch filter. A required check that does not report blocks the merge.
- The caller sets no `runs-on` input, so the job runs on `ubuntu-26.04`.
- The caller grants `contents: read` to its job. The workflow has `permissions: {}`, and a called workflow cannot raise the permissions of its caller.
- The declaration uses `--vcs-ref=:current:`, so this change moves no template file to a new release. Renovate proposes the template update.

## Rejected alternatives

- The filter `branches: [main]` on `pull_request`: by default, GitHub starts a run only for the activity types `opened`, `synchronize` and `reopened` ("Events that trigger workflows"), and a change of the base branch is the type `edited` ("Webhook events and payloads"). A pull request that opens into another branch and then changes its base to `main` would not report the required check until a new head.
- The type `edited` on `pull_request`: each edit of a title or a body would then run the linters again.
- A local job that runs the three linters: it copies the steps of the shared workflow, and this repository must then keep its own tool versions and checksums.
- super-linter v9.0.0: it runs actionlint, shellcheck and zizmor, but its `action.yml` runs one container image, so the image sets the linter versions and not the `mise.lock` of the library.
- zizmorcore/zizmor-action: it runs only zizmor.
- A pre-commit hook: it runs only in a clone that installed the hooks, and no workflow of this repository runs pre-commit.
