# Tasks

## 1. Add the dev container

Kind: configuration. Changes: `.devcontainer/Dockerfile`, `.devcontainer/devcontainer.json`, `README.md`.

- [x] 1.1 Write the two files of the dev container.
  - Verification: `$ devcontainer read-configuration --workspace-folder .`
  - Verification: `$ hadolint --ignore DL3008 .devcontainer/Dockerfile`
- [x] 1.2 List the folder in `README.md`.
  - Verification: `$ grep -q '.devcontainer/' README.md`
