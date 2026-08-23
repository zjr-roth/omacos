#!/usr/bin/env bash
# Start services and leave the machine in a usable state.

# Put the omacos CLI on PATH via a symlink in Homebrew's bin.
if [[ -w "$(brew --prefix)/bin" ]]; then
  ln -sf "$OMACOS_ROOT/bin/omacos" "$(brew --prefix)/bin/omacos"
  ok "omacos command available on PATH"
fi

# Start borders as a background service.
if have borders; then
  brew services restart borders >/dev/null 2>&1 || \
    warn "Could not start borders service — run 'brew services start borders'"
  ok "Window borders running"
fi

# AeroSpace needs Accessibility permission, which can't be granted from a script.
if [[ -d "/Applications/AeroSpace.app" ]]; then
  if ! pgrep -x AeroSpace >/dev/null 2>&1; then
    warn "AeroSpace is installed but not running."
    warn "Open it from Applications and grant Accessibility permission."
    open -a AeroSpace 2>/dev/null || true
  else
    aerospace reload-config 2>/dev/null && ok "AeroSpace config reloaded"
  fi
fi

# Record what we installed, for 'omacos doctor'.
mkdir -p "$HOME/.config/omacos"
date +%Y-%m-%dT%H:%M:%S > "$HOME/.config/omacos/last-install"
