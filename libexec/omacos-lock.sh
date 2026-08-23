#!/usr/bin/env bash
#
# omacos-lock — lock the screen (Omarchy's Super + Ctrl + L).
#
# macOS used to expose a real lock via CGSession -suspend. That binary is gone
# as of macOS 26, and the replacement (ctrl-cmd-q) is a keyboard shortcut with
# no scriptable equivalent that does not require Accessibility. Sleeping the
# display is the remaining supported route: it locks if, and only if, the
# screen saver is set to ask for a password.
#
set -euo pipefail

notify() {
  osascript -e "display notification \"$1\" with title \"omacos\"" >/dev/null 2>&1 || true
}

# Read the setting rather than assuming it. Unset means "system default", which
# is to require the password — only an explicit 0 means the screen will not
# actually lock, and that is worth saying out loud rather than silently
# leaving the machine open.
ask="$(defaults read com.apple.screensaver askForPassword 2>/dev/null || echo "unset")"
if [[ "$ask" == "0" ]]; then
  notify "Display slept, but the screen will NOT lock — turn on Lock Screen > Require password."
fi

exec pmset displaysleepnow
