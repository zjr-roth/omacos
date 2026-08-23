#!/usr/bin/env bash
# Ask for the one macOS permission theme switching wants, once, up front.
#
# Most of what `omacos theme set` does needs no permission at all: wallpapers
# and the retinted Finder folder icons go through NSWorkspace, and the accent
# and highlight colours are plain `defaults write`.
#
# Flipping light/dark *immediately* is the exception. The preference write
# always lands, but running apps only notice when System Events posts the
# change, and talking to System Events is gated behind Automation. Triggering
# that prompt here means theme switching is silent from then on, instead of
# raising a dialog the first time someone runs `omacos theme next`.
#
# Not fatal either way — without the grant the appearance simply waits for the
# next login, which the theme command says out loud when it happens.

if [[ "${SKIP_DEFAULTS:-false}" == "true" ]]; then
  info "Skipping appearance permission (--skip-defaults)"
  return 0
fi

info "macOS may now ask to control System Events — that is this step."

if osascript -e 'tell application "System Events" to tell appearance preferences to get dark mode' >/dev/null 2>&1; then
  ok "Appearance control granted — themes switch light/dark immediately"
else
  warn "No Automation permission for System Events"
  info "Themes still apply in full; light/dark waits for your next login."
  info "To grant it later: System Settings > Privacy & Security > Automation"
  info "  then enable System Events under your terminal."
fi

# Wallpaper and folder icons use a different API with no such gate. Check it
# here so a broken JXA runtime shows up at install time, not mid-theme-switch.
if [[ -f "$OMACOS_ROOT/libexec/omacos-wallpaper.js" ]]; then
  if osascript -l JavaScript "$OMACOS_ROOT/libexec/omacos-wallpaper.js" --current >/dev/null 2>&1; then
    ok "Wallpaper control available"
  else
    warn "Could not query the desktop picture — themes will skip the wallpaper"
  fi
fi
