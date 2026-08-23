#!/usr/bin/env bash
#
# omacos-webapp — open a service as a native app if one is installed, and as a
# chromeless browser window otherwise.
#
# Omarchy's Super+Shift launchers open web apps in dedicated Hyprland windows.
# The macOS equivalent is Chrome's --app mode, which drops the tab strip and
# omnibox so the result behaves like an application rather than a tab. But
# several of these services (ChatGPT, WhatsApp) also ship a real Mac app, and
# when one is present it is the better target — so prefer it.
#
#   omacos-webapp.sh <url> [native-app-name]
#
set -euo pipefail

url="${1:?usage: omacos-webapp.sh <url> [native-app-name]}"
native="${2:-}"

# `id of app` is the only reliable presence check: it consults Launch Services,
# so it finds the app wherever it was installed, not just in /Applications.
app_installed() {
  osascript -e "id of app \"$1\"" >/dev/null 2>&1
}

if [[ -n "$native" ]] && app_installed "$native"; then
  # -a, not -na: these are single-instance apps and a second copy either fails
  # or splits your session across two windows.
  exec open -a "$native"
fi

if app_installed "Google Chrome"; then
  # -na so each press gets its own app window instead of raising the last one.
  exec open -na "Google Chrome" --args --app="$url"
fi

# No Chrome and no native app — hand it to whatever the default browser is.
# This loses the chromeless window, but opening the thing beats doing nothing.
exec open "$url"
