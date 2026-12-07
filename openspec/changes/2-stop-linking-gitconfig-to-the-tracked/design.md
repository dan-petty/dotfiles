# Design

## Decisions

- **Link the tracked git settings to `${CONFIG_DIR}/git/config` and `${CONFIG_DIR}/git/ignore`.** Git reads `$XDG_CONFIG_HOME/git/config` before `~/.gitconfig`, and the default of `core.excludesFile` is `$XDG_CONFIG_HOME/git/ignore`, so both tracked files still apply and no `core.excludesfile` line is needed. Evidence: with the edited installer and an empty `HOME`, `git config --show-origin --get pull.rebase` printed `file:<home>/.config/git/config` and `git check-ignore -v .DS_Store` printed `<home>/.config/git/ignore:2:.DS_Store`.
- **Create `~/.gitconfig` as an empty regular file when no file of that name exists.** Git writes a `--global` value to `$XDG_CONFIG_HOME/git/config` when that file exists and `~/.gitconfig` does not, so an install without the empty file sends the write back into the tracked file. Evidence: with the edited installer, `rm ~/.gitconfig` and `git config --global test.key 2`, the checkout printed ` M git/.gitconfig`.
- **Remove any `~/.gitconfig` symlink, then create the empty file.** The link of an earlier install points at the tracked file, and writing the empty file through it would truncate the tracked file. Evidence: the symlink case of the proposal, where `test -f && ! test -L && ! test -s` passed on `~/.gitconfig` and the checkout stayed clean.
- **Leave an existing regular `~/.gitconfig` unchanged.** Git reads it last, so its values override the tracked ones, and a user's name and email stay. `install.sh:25-27` would move the file to `~/.gitconfig.backup` if the script passed it to `link_file`. Evidence: the sha256 of a `~/.gitconfig` that holds `[user] name = Example` stayed the same, and no `~/.gitconfig.backup` appeared.
- **Use the existing `link_file` helper for the two new destinations.** `install.sh:19:link_file() {` is the one helper that links every dotfile, it replaces an old link with `ln -sfn` at `install.sh:31`, and it needs no path resolution.
- **Delete `install.sh:41` and do not repoint it.** The default of `core.excludesFile` already names `${CONFIG_DIR}/git/ignore`, so the line adds no behavior, and each run of it writes the machine config.
- **Replace `mkdir -p "${CONFIG_DIR}/starship"` with `mkdir -p "${CONFIG_DIR}/git"`.** `install.sh:44` links `starship.toml` into `${CONFIG_DIR}` directly, so no file uses the `starship` folder, and the two new links need the `git` folder.
- **Write the spec delta of the new capability `git-config`.** The installer changes what a user of it observes: where a global git write lands, where git reads the tracked settings, and where the global ignores live. `git ls-files` lists no `tests` directory and no `pyproject.toml`, so each scenario names a shell command that runs offline in a temporary home directory.

## Rejected alternatives

- **Delete `install.sh:41` and keep the `~/.gitconfig` link.** `gh auth setup-git` and the git of a VS Code Dev Container write `credential.helper` through `git config --global`, so they still edit the tracked file.
- **Keep the link and write an `[include] path` line into a machine `~/.gitconfig`.** The installer must then edit the machine file, and the position of the include line decides which value wins.
- **Let git create `~/.gitconfig` on the first write.** An old symlink survives, and without the empty file the write goes into `$XDG_CONFIG_HOME/git/config`, which is the tracked file.
- **Remove only the symlink that resolves to `git/.gitconfig`.** The check needs a resolved path, and the `readlink` of macOS has no `-f`; the `-L` test of `install.sh:23` is the rule the script already uses.
- **Copy the two tracked files into the home directory instead of linking them.** The copies drift from the checkout and need their own update step.
- **Delete a stale `~/.gitignore_global` link of an earlier install.** #2 asks only for the removal of the link call. The stale link points at the tracked file, no install step writes through it, and the new ignore path is the one git reads.
- **Clean a checkout that the old installer already dirtied.** The uncommitted `excludesfile` line of `git/.gitconfig` is a local modification of the user's clone; the installer edits no tracked file, and `git checkout -- git/.gitconfig` removes the line.

## Risks / Trade-offs

- An existing regular `${CONFIG_DIR}/git/config` moves to `${CONFIG_DIR}/git/config.backup` on the first install, because `install.sh:25-27` treats it like every other dotfile destination. Its content stays under the backup name, and git then reads the tracked settings. A person who wants both keeps `[include] path = ~/.config/git/config.backup` in the machine `~/.gitconfig`, which git reads last.
- A user who set `core.excludesFile` in `~/.gitconfig` keeps that value, because git reads `~/.gitconfig` last. The installer does not remove it.

## Unchanged references

- `git/.gitconfig`, `git/.gitignore_global`: the tracked content stays as it is; only the paths that link to it change.
- `README.md`: the structure entry at `README.md:37` names `git/.gitconfig` and `git/.gitignore_global` of the checkout, and both files stay where the entry says.
