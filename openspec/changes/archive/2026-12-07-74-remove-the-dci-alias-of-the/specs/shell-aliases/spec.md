## ADDED Requirements

### Requirement: The alias file is valid zsh syntax
The alias file `zsh/aliases.zsh` SHALL stay valid zsh syntax, so that an interactive zsh can source it.

#### Scenario: Syntax check of the alias file
- **WHEN** a test runs `zsh -n zsh/aliases.zsh`.
- **THEN** the command exits 0 and prints nothing.

### Requirement: The alias file defines no alias for a removed devops command
The alias file `zsh/aliases.zsh` SHALL define no alias for a command that the `devops` CLI no longer provides. It SHALL NOT contain the text `devops ci` and SHALL NOT define the alias `dci`.

#### Scenario: Search the zsh directory for the removed command
- **WHEN** a test runs `grep -rn 'devops ci' zsh/`.
- **THEN** the command prints no line and exits 1.

#### Scenario: Look up the dci alias in a shell
- **WHEN** a test runs `zsh -c 'source zsh/aliases.zsh; alias dci'`.
- **THEN** the command exits 1 and prints no alias definition.

### Requirement: The DevOps CLI aliases name the commands of the CLI
The alias file SHALL define the aliases `d`, `drev` and `dk8s` with the values `devops`, `devops ai review` and `devops k8s`.

#### Scenario: Look up the DevOps CLI aliases
- **WHEN** a test runs `zsh -c 'source zsh/aliases.zsh; alias d drev dk8s'`.
- **THEN** the command exits 0 and prints `d=devops`, `drev='devops ai review'` and `dk8s='devops k8s'`.
