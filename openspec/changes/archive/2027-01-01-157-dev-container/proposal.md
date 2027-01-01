# Proposal: #157

## Why

The repository has no dev container. Its settings need `zsh`, `git`, `starship` and `tmux`. The image of the CI jobs has no
tmux, so no check starts a tmux server with the settings (#157).

## What Changes

- `.devcontainer/Dockerfile` starts from `ghcr.io/dan-petty/devtools/base` at a tag and its digest, which Renovate
  updates, and installs `starship` and `tmux` from Debian.
- `.devcontainer/devcontainer.json` builds this file. It names no Feature, so it needs no lock file. The image names the
  user `vscode`.
- `README.md` lists the folder.
- The dev container does not run `install.sh`. A person who tries a change runs it there.
- No spec delta: the settings and `install.sh` do not change.
- Fits in one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- `.devcontainer/` and `README.md`.

## Feasibility

Tested on 2027-01-01 on linux/amd64, in the dev container, with starship 1.28.1 and tmux 3.8a. The two tests pass, and
`tests/test_tmux_conf.sh` reports `live tmux check ran`. `install.sh` ends with exit 0, and an interactive zsh starts
with the settings.

## Existing Tool Considered

Debian has the two packages. The change builds no tool and deletes no internal code.
