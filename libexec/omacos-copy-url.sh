#!/usr/bin/env bash
#
# omacos-copy-url — copy the frontmost browser's URL (Omarchy's Alt+Shift+L).
#
# Every browser exposes its address through a different AppleScript noun, so
# there is no generic way to ask: Chromium-family browsers have "active tab of
# front window", Safari has "front document". Hence the case below.
#
# The first run against any given browser raises a macOS Automation prompt.
# Until it is allowed, osascript fails and we say so rather than silently
# copying nothing.
#
set -euo pipefail

notify() {
  osascript -e "display notification \"$1\" with title \"omacos\"" >/dev/null 2>&1 || true
}

front="$(osascript -e 'tell application "System Events" to get name of first application process whose frontmost is true' 2>/dev/null || true)"

if [[ -z "$front" ]]; then
  notify "Could not read the frontmost app — grant Automation for System Events"
  exit 0
fi

case "$front" in
  Safari|"Safari Technology Preview")
    url="$(osascript -e "tell application \"$front\" to get URL of front document" 2>/dev/null || true)"
    ;;
  "Google Chrome"|"Google Chrome Canary"|Chromium|Brave*|"Microsoft Edge"*|Arc|Vivaldi|Opera)
    url="$(osascript -e "tell application \"$front\" to get URL of active tab of front window" 2>/dev/null || true)"
    ;;
  *)
    notify "$front is not a browser omacos knows how to read"
    exit 0
    ;;
esac

if [[ -z "$url" ]]; then
  notify "No URL from $front — check Privacy & Security > Automation"
  exit 0
fi

printf '%s' "$url" | pbcopy
notify "Copied: $url"
