#!/usr/bin/env bash
# Shared helpers. Sourced by install.sh and every step.

if [[ -t 1 ]]; then
  BOLD=$'\033[1m'; DIM=$'\033[2m'; RED=$'\033[31m'
  GREEN=$'\033[32m'; YELLOW=$'\033[33m'; BLUE=$'\033[34m'; RESET=$'\033[0m'
else
  BOLD=""; DIM=""; RED=""; GREEN=""; YELLOW=""; BLUE=""; RESET=""
fi

heading() { echo "${BOLD}${BLUE}$*${RESET}"; }
ok()      { echo "${GREEN}✓${RESET} $*"; }
warn()    { echo "${YELLOW}!${RESET} $*" >&2; }
info()    { echo "${DIM}  $*${RESET}"; }
die()     { echo "${RED}✗${RESET} $*" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

# Copy a default config into place without ever destroying user work.
# install_config <source-relative-to-repo> <destination>
install_config() {
  local src="$OMACOS_ROOT/$1"
  local dest="$2"
  local destdir
  destdir="$(dirname "$dest")"

  [[ -f "$src" ]] || die "Missing source config: $src"
  mkdir -p "$destdir"

  if [[ -e "$dest" ]]; then
    if cmp -s "$src" "$dest"; then
      info "$dest already current"
      return 0
    fi
    if [[ "${FORCE_CONFIGS:-false}" == "true" ]]; then
      local backup
      backup="${dest}.omacos-backup-$(date +%Y%m%d%H%M%S)"
      cp "$dest" "$backup"
      warn "Backed up existing $dest -> $backup"
    else
      info "$dest exists — leaving it alone (use --force-configs to replace)"
      return 0
    fi
  fi

  cp "$src" "$dest"
  ok "Installed $dest"
}

# Symlink a directory or file, backing up whatever was there.
link_path() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ -L "$dest" ]]; then
    [[ "$(readlink "$dest")" == "$src" ]] && { info "$dest already linked"; return 0; }
    rm "$dest"
  elif [[ -e "$dest" ]]; then
    local backup
    backup="${dest}.omacos-backup-$(date +%Y%m%d%H%M%S)"
    mv "$dest" "$backup"
    warn "Backed up $dest -> $backup"
  fi
  ln -s "$src" "$dest"
  ok "Linked $dest"
}

brew_prefix() {
  if [[ -x /opt/homebrew/bin/brew ]]; then echo /opt/homebrew
  elif [[ -x /usr/local/bin/brew ]]; then echo /usr/local
  else echo ""
  fi
}
