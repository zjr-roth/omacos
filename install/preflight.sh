#!/usr/bin/env bash
# Verify we can actually run here before changing anything.

[[ "$(uname -s)" == "Darwin" ]] || die "omacos is macOS only. You're on $(uname -s)."

macos_major="$(sw_vers -productVersion | cut -d. -f1)"
if (( macos_major < 13 )); then
  die "macOS 13 (Ventura) or later required. Found $(sw_vers -productVersion)."
fi
ok "macOS $(sw_vers -productVersion) on $(uname -m)"

if ! xcode-select -p >/dev/null 2>&1; then
  warn "Xcode Command Line Tools missing — launching the installer."
  xcode-select --install || true
  die "Re-run ./install.sh once the Command Line Tools finish installing."
fi
ok "Xcode Command Line Tools present"

if [[ "$(id -u)" -eq 0 ]]; then
  die "Do not run this as root. Homebrew refuses to cooperate and so do I."
fi
ok "Running as $(whoami)"
