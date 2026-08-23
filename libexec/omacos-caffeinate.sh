#!/usr/bin/env bash
#
# omacos-caffeinate — toggle "keep this machine awake" (Omarchy's Super+Ctrl+I,
# toggle locking on idle).
#
# caffeinate holds an assertion for as long as it runs, so the toggle is really
# "is our caffeinate still alive?". The pid goes in the state directory rather
# than being looked up with pgrep, so that a caffeinate the user started by
# hand for something else is not killed by pressing this.
#
set -euo pipefail

state_dir="$HOME/.local/state/omacos"
pidfile="$state_dir/caffeinate.pid"
mkdir -p "$state_dir"

notify() {
  osascript -e "display notification \"$1\" with title \"omacos\"" >/dev/null 2>&1 || true
}

if [[ -f "$pidfile" ]]; then
  pid="$(cat "$pidfile")"
  # kill -0 tests whether the process exists without sending a real signal.
  if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
    kill "$pid" 2>/dev/null || true
    rm -f "$pidfile"
    notify "Idle sleep re-enabled"
    exit 0
  fi
  # Stale pidfile — the process died or the machine rebooted. Fall through and
  # start a fresh one so the toggle never gets stuck in the "on" position.
  rm -f "$pidfile"
fi

# -d display, -i idle, -m disk, -s system: block every flavour of sleep.
caffeinate -dimsu &
echo $! > "$pidfile"
notify "Staying awake — idle sleep disabled"
