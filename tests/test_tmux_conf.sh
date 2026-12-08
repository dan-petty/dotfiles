#!/usr/bin/env bash
# Check tmux/.tmux.conf: default-terminal names a value that the tmux manual
# allows, the terminfo of the host selects it, and the Tc override stays.
#
# The runner image holds no tmux, so the live server check of #4 runs only on a
# host that holds one, and the PASS line names which checks ran.
set -euo pipefail

readonly PLANNED_LINE="if-shell 'infocmp tmux-256color >/dev/null 2>&1' 'set -g default-terminal \"tmux-256color\"' 'set -g default-terminal \"screen-256color\"'"
readonly SHELL_TEST='infocmp tmux-256color >/dev/null 2>&1'
readonly OVERRIDE_LINE='set -ga terminal-overrides ",*256col*:Tc"'
readonly SOCKET_PRIMARY='devops-check'
readonly SOCKET_FALLBACK='devops-check2'

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
readonly ROOT
readonly CONFIG="${ROOT}/tmux/.tmux.conf"

fail() {
  printf 'FAIL: %s\n' "$1"
  exit 1
}

# Kill the servers of this script, so a failed check leaves no server behind.
cleanup() {
  local socket
  command -v tmux >/dev/null 2>&1 || return 0
  for socket in "$SOCKET_PRIMARY" "$SOCKET_FALLBACK"; do
    tmux -L "$socket" kill-server >/dev/null 2>&1 || true
  done
}
trap cleanup EXIT

if [[ ! -f "$CONFIG" ]]; then
  fail "the config ${CONFIG} is missing"
fi

# (a) One default-terminal line, and no xterm value.
if grep -q 'xterm' "$CONFIG"; then
  fail "the config holds an xterm value"
fi
lines="$(grep -c 'default-terminal' "$CONFIG" || true)"
if [[ "$lines" != 1 ]]; then
  fail "the config holds ${lines} default-terminal lines, and the plan holds 1"
fi

# (b) The exact planned if-shell line.
if ! grep -qxF "$PLANNED_LINE" "$CONFIG"; then
  fail "the config holds no planned if-shell line for default-terminal"
fi

# (c) The shell command of that line follows infocmp of the host.
if infocmp tmux-256color >/dev/null 2>&1; then
  name='tmux-256color'
  if ! sh -c "$SHELL_TEST"; then
    fail "the if-shell test fails although infocmp tmux-256color succeeds"
  fi
else
  name='screen-256color'
  if sh -c "$SHELL_TEST"; then
    fail "the if-shell test succeeds although infocmp tmux-256color fails"
  fi
fi
if env PATH=/nonexistent /bin/sh -c "$SHELL_TEST"; then
  fail "the if-shell test succeeds with no PATH, so the screen-256color branch cannot run"
fi

# (d) Each name that the host terminfo holds reports 256 colours.
for candidate in 'screen-256color' 'tmux-256color'; do
  if ! infocmp "$candidate" >/dev/null 2>&1; then
    continue
  fi
  colors="$(tput -T "$candidate" colors 2>/dev/null || true)"
  if [[ "$colors" != 256 ]]; then
    fail "tput -T ${candidate} colors prints ${colors:-nothing}, and the plan holds 256"
  fi
done

# (e) The Tc override for 24-bit colour.
if ! grep -qxF "$OVERRIDE_LINE" "$CONFIG"; then
  fail "the config holds no Tc terminal override"
fi

# (f) The live server check, where the host holds tmux.
state='no tmux on this host'
if command -v tmux >/dev/null 2>&1; then
  tmux_bin="$(command -v tmux)"
  # A server that runs on a socket of this script reads no -f config, so stop it first.
  cleanup
  if ! tmux -L "$SOCKET_PRIMARY" -f "$CONFIG" new-session -d; then
    fail "tmux -L ${SOCKET_PRIMARY} starts no session with the config"
  fi
  reported="$(tmux -L "$SOCKET_PRIMARY" show-options -gv default-terminal || true)"
  if [[ "$reported" != "$name" ]]; then
    fail "the server reports default-terminal ${reported:-nothing}, and the terminfo of the host selects ${name}"
  fi
  if ! env PATH=/nonexistent "$tmux_bin" -L "$SOCKET_FALLBACK" -f "$CONFIG" new-session -d; then
    fail "tmux -L ${SOCKET_FALLBACK} starts no session with no PATH"
  fi
  reported="$(tmux -L "$SOCKET_FALLBACK" show-options -gv default-terminal || true)"
  if [[ "$reported" != 'screen-256color' ]]; then
    fail "the server with no PATH reports default-terminal ${reported:-nothing}, and the plan holds screen-256color"
  fi
  state='live tmux check ran'
fi

printf 'PASS: default-terminal is %s on this host, screen-256color is the fallback, and the Tc override stays (%s)\n' "$name" "$state"
