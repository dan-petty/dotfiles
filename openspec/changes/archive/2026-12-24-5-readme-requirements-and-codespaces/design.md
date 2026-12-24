# Design

## Decisions

- Both examples use `~/.dotfiles`. The clone example already names it, and a hidden folder keeps the home folder tidy.
- The Codespaces step links the page of GitHub. GitHub owns the setting and keeps that page current.
- The section "Requirements" stands before the first command, because a reader needs the programs first.

## Rejected alternatives

- The path `~/dotfiles`, the default of `dotfiles.targetPath`: it works too, but it adds a visible folder to the home folder.
- A check in `install.sh` that warns about a missing program: #5 asks only for an accurate README, and a devcontainer can add a program after the dotfiles ran.
- The Codespaces step with no link: it goes stale when GitHub moves the setting, and the reader has no page to confirm it.
