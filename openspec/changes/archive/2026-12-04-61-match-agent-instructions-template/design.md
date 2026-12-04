# Design

## Decisions

- Copy the template text without rewording. Copier then finds the same text on the next update.
- Keep the placeholder line `Product: <one line: ...>` of `openspec/config.yaml`. The file is template-owned.

## Rejected alternatives

- Push the fix to the branch of #54: the pull request is closed, and the branch holds an older copy of #59 and an old workflow pin.
- Edit the archived change of #57: it records the decision of that day, and it says "at most 1 retry", which is the correct value.
