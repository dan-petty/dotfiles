#!/usr/bin/env bash
# Live check of the zsh startup file. It copies zsh/.zshrc into a temporary HOME, puts an
# executable stub starship only in that home's .local/bin, and starts interactive zsh shells
# with a PATH that does not hold the home bin directories.
#
# It asserts two criteria of #3:
# 1. the first shell runs the stub starship, so the startup file sets PATH before the test;
# 2. a zsh started from that shell prints no repeated PATH entry.
#
# It needs zsh and prints one FAIL: line on the first criterion that fails.
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
startup_file="${repo_root}/zsh/.zshrc"

home="$(mktemp -d)"
trap 'rm -rf -- "${home}"' EXIT

cp -- "${startup_file}" "${home}/.zshrc"
mkdir -p -- "${home}/.local/bin"
cat > "${home}/.local/bin/starship" <<'STUB'
#!/bin/sh
if [ "${1:-}" = init ]; then
    echo 'STARSHIP_RAN=1'
fi
STUB
chmod +x -- "${home}/.local/bin/starship"

# Criterion 1: the starship test of the startup file finds the stub in ~/.local/bin.
printed="$(env -i HOME="${home}" PATH=/usr/bin:/bin zsh -o no_global_rcs -i -c "print -r -- \${STARSHIP_RAN:-no}")"
if [ "${printed}" != "1" ]; then
    echo "FAIL: the shell printed '${printed}' and not '1', so it did not run the starship in ~/.local/bin"
    exit 1
fi

# Criterion 2: the second interactive zsh keeps one copy of each PATH directory.
repeated="$(env -i HOME="${home}" PATH=/usr/bin:/bin zsh -o no_global_rcs -i -c "zsh -o no_global_rcs -i -c 'print -l \$path | sort | uniq -d'")"
if [ -n "${repeated}" ]; then
    echo "FAIL: the nested shell repeated these PATH entries:"
    printf '%s\n' "${repeated}"
    exit 1
fi

echo "PASS: starship ran from ~/.local/bin and the nested shell repeated no PATH entry"
