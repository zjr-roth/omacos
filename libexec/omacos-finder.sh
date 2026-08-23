#!/usr/bin/env bash
#
# omacos-finder — open a NEW Finder window (Omarchy's Super + Shift + F).
#
# Finder is single-instance, so `open -a Finder` only raises whatever window
# already exists and `open -na Finder` is refused outright. A new window has to
# be asked for through AppleScript. Passing a path opens the window there,
# which is what makes this reusable for "reveal this directory".
#
set -euo pipefail

target="${1:-$HOME}"

osascript \
  -e "tell application \"Finder\" to make new Finder window to (POSIX file \"$target\" as alias)" \
  -e 'tell application "Finder" to activate' \
  >/dev/null
