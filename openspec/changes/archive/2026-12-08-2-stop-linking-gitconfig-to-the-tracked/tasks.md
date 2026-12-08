# Tasks

## 1. Move the tracked git settings to the XDG paths

Kind: behavior. Reads: `install.sh`, `git/.gitconfig`, `git/.gitignore_global`. Changes: `install.sh`.

- [x] 1.1 Run the failing check on `main` and record its output in the pull request: a scratch clone of the checkout, `install.sh` copied over the clone's copy, `HOME` set to a new empty directory, `XDG_CONFIG_HOME` and `GIT_CONFIG_GLOBAL` unset. The install dirties the tracked file through the link of `install.sh:39` and exits 1 when asserting a clean `git/` directory. The same check exits 0 and prints nothing once this change is in.
  - Verification: `$ bash -c 'unset XDG_CONFIG_HOME GIT_CONFIG_GLOBAL; T=$(mktemp -d); R=$(mktemp -d); C="$R/c"; git clone -q . "$C"; cp install.sh "$C/install.sh"; HOME="$T" "$C/install.sh" >/dev/null; S=$(git -C "$C" status --porcelain -- git/); printf "%s\n" "$S"; rc=0; test -z "$S" || rc=1; rm -rf "$T" "$R"; exit "$rc"'` exits 1 on `main` and prints ` M git/.gitconfig`
- [x] 1.2 Replace `mkdir -p "${CONFIG_DIR}/starship"` at `install.sh:17` with `mkdir -p "${CONFIG_DIR}/git"`, and change nothing else of the two `mkdir` lines. `install.sh:44` links `starship.toml` into `${CONFIG_DIR}` directly, so no file uses the `starship` folder.
  - Verification: `$ bash -c 'unset XDG_CONFIG_HOME GIT_CONFIG_GLOBAL; T=$(mktemp -d); R=$(mktemp -d); C="$R/c"; git clone -q . "$C"; cp install.sh "$C/install.sh"; HOME="$T" "$C/install.sh" >/dev/null; rc=0; { test -d "$T/.config/git" && test ! -d "$T/.config/starship" && echo dirs-ok; } || rc=1; rm -rf "$T" "$R"; exit "$rc"'` exits 0 and prints `dirs-ok`
- [x] 1.3 In the git section, call `link_file` with `${DOTFILES_DIR}/git/.gitconfig` and `${CONFIG_DIR}/git/config`, and with `${DOTFILES_DIR}/git/.gitignore_global` and `${CONFIG_DIR}/git/ignore`. Delete the two home links at `install.sh:39-40` and the `git config --global core.excludesfile` line at `install.sh:41`. The file then holds no `git config` command, and git reads the tracked settings from `$XDG_CONFIG_HOME/git/config` and the global ignores from `$XDG_CONFIG_HOME/git/ignore`, which are its defaults.
  - Verification: `$ bash -c '! grep -n "git config" install.sh'` exits 0 and prints nothing
  - Verification: `$ bash -c 'unset XDG_CONFIG_HOME GIT_CONFIG_GLOBAL; T=$(mktemp -d); R=$(mktemp -d); C="$R/c"; git clone -q . "$C"; cp install.sh "$C/install.sh"; HOME="$T" "$C/install.sh" >/dev/null; out=$(HOME="$T" git -C "$C" config --show-origin --get pull.rebase || true); printf "%s\n" "$out"; rc=0; case "$out" in "file:$T/.config/git/config"*"true") ;; *) rc=1 ;; esac; rm -rf "$T" "$R"; exit "$rc"'` exits 0 and prints `file:<home>/.config/git/config` and `true`
- [x] 1.4 After the two links, remove a `~/.gitconfig` symlink with `rm -f`, so the link of an earlier install goes away without touching the tracked file it points at. Then create `~/.gitconfig` as an empty regular file when no file of that name exists, so a `git config --global` write stays on the machine. Leave an existing regular `~/.gitconfig` unchanged: git reads it last, so its values override the tracked ones.
  - Verification: `$ bash -c 'unset XDG_CONFIG_HOME GIT_CONFIG_GLOBAL; T=$(mktemp -d); R=$(mktemp -d); C="$R/c"; git clone -q . "$C"; cp install.sh "$C/install.sh"; ln -s "$C/git/.gitconfig" "$T/.gitconfig"; HOME="$T" "$C/install.sh" >/dev/null; rc=0; { test -f "$T/.gitconfig" && ! test -L "$T/.gitconfig" && ! test -s "$T/.gitconfig" && test -z "$(git -C "$C" status --porcelain -- git/)" && echo empty-regular; } || rc=1; rm -rf "$T" "$R"; exit "$rc"'` exits 0 and prints `empty-regular`
  - Verification: `$ bash -c 'unset XDG_CONFIG_HOME GIT_CONFIG_GLOBAL; T=$(mktemp -d); R=$(mktemp -d); C="$R/c"; git clone -q . "$C"; cp install.sh "$C/install.sh"; printf "[user]\n    name = Example\n" > "$T/.gitconfig"; B=$(sha256sum < "$T/.gitconfig"); HOME="$T" "$C/install.sh" >/dev/null; rc=0; { [ "$B" = "$(sha256sum < "$T/.gitconfig")" ] && test ! -e "$T/.gitconfig.backup" && echo unchanged; } || rc=1; rm -rf "$T" "$R"; exit "$rc"'` exits 0 and prints `unchanged`
- [x] 1.5 Run the acceptance checks of #2 and paste their output in the pull request: the global write, the ignore rule, the absent `~/.gitignore_global`, and shellcheck.
  - Verification: `$ shellcheck install.sh` exits 0
  - Verification: `$ bash -c 'unset XDG_CONFIG_HOME GIT_CONFIG_GLOBAL; T=$(mktemp -d); R=$(mktemp -d); C="$R/c"; git clone -q . "$C"; cp install.sh "$C/install.sh"; HOME="$T" "$C/install.sh" >/dev/null; HOME="$T" git -C "$C" config --global test.key 1; cat "$T/.gitconfig"; S=$(git -C "$C" status --porcelain -- git/); printf "%s" "$S"; rc=0; { grep -q "key = 1" "$T/.gitconfig" && test -z "$S"; } || rc=1; rm -rf "$T" "$R"; exit "$rc"'` exits 0, prints `[test]` and `key = 1`, and prints no status line
  - Verification: `$ bash -c 'unset XDG_CONFIG_HOME GIT_CONFIG_GLOBAL; T=$(mktemp -d); R=$(mktemp -d); C="$R/c"; git clone -q . "$C"; cp install.sh "$C/install.sh"; HOME="$T" "$C/install.sh" >/dev/null; S=$(mktemp -d); git -C "$S" init -q; : > "$S/.DS_Store"; out=$(HOME="$T" git -C "$S" check-ignore -v .DS_Store || true); printf "%s\n" "$out"; rc=0; { case "$out" in "$T/.config/git/ignore:"*".DS_Store"*) ;; *) rc=1 ;; esac && test ! -e "$T/.gitignore_global" && test ! -L "$T/.gitignore_global" && echo no-home-ignore; } || rc=1; rm -rf "$T" "$R" "$S"; exit "$rc"'` exits 0 and prints `<home>/.config/git/ignore:2:.DS_Store` and `no-home-ignore`

## 2. Run the commit hooks on the changed file

Kind: other. Reads: `.pre-commit-config.yaml`. Changes: none.

- [x] 2.1 Run the hooks of `.pre-commit-config.yaml` on `install.sh` and fix what they report.
  - Verification: `$ pre-commit run --files install.sh` exits 0

## Workflow follow-up

- Archive the change in the last commit of the pull request with `devops openspec archive 2-stop-linking-gitconfig-to-the-tracked`, as `AGENTS.md` asks.
- Pending a person: merge the pull request into `main` when `Workflows / Lint` passes and no agent work remains.
- Pending an agent: after the merge, run `bash -c 'unset XDG_CONFIG_HOME GIT_CONFIG_GLOBAL; T=$(mktemp -d); HOME="$T" ./install.sh >/dev/null; HOME="$T" git config --global test.key 1; git status --porcelain -- git/; HOME="$T" git config --show-origin --get pull.rebase; rm -rf "$T"'` in a clone of `main`, and post one comment with its output: no status line, and `file:<home>/.config/git/config` with `true`.
