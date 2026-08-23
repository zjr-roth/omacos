#!/usr/bin/env bash
#
# omacos-system-menu — Omarchy's Super + Escape system menu.
#
# Omarchy pops a walker menu with suspend/restart/etc. There is no equivalent
# picker on macOS, but osascript's "choose from list" draws a native one with
# no dependency at all, which beats adding a launcher extension for five items.
#
# Restart, shut down and log out go through System Events, which means they
# respect open documents and will prompt to save rather than discarding work.
# That needs an Automation grant — install/appearance.sh already asks for it.
#
set -euo pipefail

choice="$(osascript <<'APPLESCRIPT' 2>/dev/null || true
set options to {"Lock Screen", "Sleep", "Restart", "Shut Down", "Log Out"}
set picked to choose from list options with title "omacos" with prompt "System" without multiple selections allowed
if picked is false then
  return ""
else
  return item 1 of picked
end if
APPLESCRIPT
)"

# Empty means the user hit Cancel, or osascript could not draw the dialog.
[[ -n "$choice" ]] || exit 0

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

case "$choice" in
  "Lock Screen") exec "$script_dir/omacos-lock.sh" ;;
  "Sleep")       exec pmset sleepnow ;;
  "Restart")     exec osascript -e 'tell application "System Events" to restart' ;;
  "Shut Down")   exec osascript -e 'tell application "System Events" to shut down' ;;
  "Log Out")     exec osascript -e 'tell application "System Events" to log out' ;;
  *)             exit 0 ;;
esac
