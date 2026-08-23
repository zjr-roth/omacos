#!/usr/bin/env bash
# Install everything in the Brewfile, plus the user's personal additions.

info "Updating Homebrew..."
brew update --quiet || warn "brew update failed — continuing with cached formulae"

info "Installing packages from Brewfile (this takes a while on first run)..."
brew bundle --file="$OMACOS_ROOT/Brewfile" || \
  warn "Some packages failed. Run 'brew bundle check --file=$OMACOS_ROOT/Brewfile' to see which."

local_brewfile="$HOME/.config/omacos/Brewfile.local"
if [[ -f "$local_brewfile" ]]; then
  info "Installing your personal packages from Brewfile.local..."
  brew bundle --file="$local_brewfile" || warn "Brewfile.local had failures"
else
  mkdir -p "$(dirname "$local_brewfile")"
  cat > "$local_brewfile" <<'LOCAL'
# Personal additions. omacos never overwrites this file.
# Example:
#   cask "spotify"
#   brew "postgresql@16"
LOCAL
  ok "Created $local_brewfile for your own packages"
fi

# fzf key bindings and completion
if [[ -x "$(brew --prefix)/opt/fzf/install" ]]; then
  "$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc --no-bash --no-fish >/dev/null
  ok "fzf shell integration"
fi
