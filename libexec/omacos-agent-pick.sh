#!/usr/bin/env bash
#
# omacos-agent-pick — Omarchy's Super + Shift + Ctrl + A, pick an AI agent.
#
# Only offers agents that are actually on PATH, so the menu never lists a
# command that would fail the moment it opened a terminal. If exactly one is
# installed there is nothing to pick, so it just launches.
#
set -euo pipefail

CANDIDATES=(claude codex gemini copilot)

available=()
for agent in "${CANDIDATES[@]}"; do
  command -v "$agent" >/dev/null 2>&1 && available+=("$agent")
done

notify() {
  osascript -e "display notification \"$1\" with title \"omacos\"" >/dev/null 2>&1 || true
}

launch() {
  exec open -na Ghostty --args -e "$1"
}

case "${#available[@]}" in
  0)
    notify "No agent CLIs found — run 'omacos doctor'"
    exit 0
    ;;
  1)
    launch "${available[0]}"
    ;;
esac

# Build the AppleScript list literal. Quoting each item matters: without it an
# agent name would be read as an identifier and the script would fail to
# compile.
list=""
for agent in "${available[@]}"; do
  [[ -n "$list" ]] && list+=", "
  list+="\"$agent\""
done

choice="$(osascript <<APPLESCRIPT 2>/dev/null || true
set picked to choose from list {$list} with title "omacos" with prompt "Agent" without multiple selections allowed
if picked is false then
  return ""
else
  return item 1 of picked
end if
APPLESCRIPT
)"

[[ -n "$choice" ]] || exit 0
launch "$choice"
