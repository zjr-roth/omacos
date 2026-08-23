#!/usr/bin/env bash
# Install Homebrew if absent and make sure it's on PATH for this session.

if ! have brew; then
  info "Installing Homebrew (this will ask for your password)..."
  NONINTERACTIVE=1 /bin/bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

prefix="$(brew_prefix)"
[[ -n "$prefix" ]] || die "Homebrew installed but not found at a known prefix."
eval "$("$prefix/bin/brew" shellenv)"
ok "Homebrew $(brew --version | head -1 | awk '{print $2}') at $prefix"

# Ensure future shells find brew too (Apple Silicon needs this; Intel usually doesn't).
zprofile="$HOME/.zprofile"
shellenv_line="eval \"\$($prefix/bin/brew shellenv)\""
if ! grep -qF "$shellenv_line" "$zprofile" 2>/dev/null; then
  printf '\n# Homebrew (added by omacos)\n%s\n' "$shellenv_line" >> "$zprofile"
  ok "Added brew shellenv to ~/.zprofile"
fi
