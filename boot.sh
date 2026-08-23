#!/usr/bin/env bash
#
# One-line bootstrap, for people who don't want to tap first:
#
#   curl -fsSL https://raw.githubusercontent.com/zjr-roth/omacos/main/boot.sh | bash
#
set -euo pipefail

REPO="${OMACOS_REPO:-https://github.com/zjr-roth/omacos.git}"
DEST="${OMACOS_ROOT:-$HOME/.local/share/omacos}"

echo "==> Bootstrapping omacos into $DEST"

if ! xcode-select -p >/dev/null 2>&1; then
  echo "==> Installing Xcode Command Line Tools first..."
  xcode-select --install || true
  echo "Re-run this script once the Command Line Tools finish installing."
  exit 1
fi

if [[ -d "$DEST/.git" ]]; then
  echo "==> Existing install found — updating"
  git -C "$DEST" pull --ff-only
else
  mkdir -p "$(dirname "$DEST")"
  git clone --depth 1 "$REPO" "$DEST"
fi

exec "$DEST/install.sh" "$@"
