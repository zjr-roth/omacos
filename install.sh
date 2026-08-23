#!/usr/bin/env bash
#
# omacos installer — idempotent bootstrap for a keyboard-driven macOS setup.
#
#   ./install.sh                  full install
#   ./install.sh --force-configs  overwrite ~/.config files with omacos defaults
#   ./install.sh --skip-defaults  don't touch macOS system preferences
#   ./install.sh --only packages  run a single step
#
set -euo pipefail

OMACOS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export OMACOS_ROOT

FORCE_CONFIGS=false
SKIP_DEFAULTS=false
ONLY_STEP=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --force-configs) FORCE_CONFIGS=true; shift ;;
    --skip-defaults) SKIP_DEFAULTS=true; shift ;;
    --only)          ONLY_STEP="${2:-}"; shift 2 ;;
    -h|--help)       sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

export FORCE_CONFIGS SKIP_DEFAULTS

# shellcheck source=install/lib.sh
source "$OMACOS_ROOT/install/lib.sh"

STEPS=(preflight homebrew packages configs macos-defaults appearance ai finalize)

banner() {
  cat <<'ART'
   ___  _ __ ___   __ _  ___ ___  ___
  / _ \| '_ ` _ \ / _` |/ __/ _ \/ __|
 | (_) | | | | | | (_| | (_| (_) \__ \
  \___/|_| |_| |_|\__,_|\___\___/|___/

 A keyboard-driven macOS environment
ART
}

main() {
  banner

  if [[ -n "$ONLY_STEP" ]]; then
    run_step "$ONLY_STEP"
  else
    for step in "${STEPS[@]}"; do
      run_step "$step"
    done
  fi

  echo
  ok "omacos is installed."
  echo
  echo "  Next steps:"
  echo "    1. Open AeroSpace from Applications and grant Accessibility permission"
  echo "       (System Settings > Privacy & Security > Accessibility)"
  echo "       Nothing tiles and no keybinding fires until this is granted."
  echo "    2. Restart your shell:  exec zsh"
  echo "    3. Try it:              alt+enter for a terminal, alt+1/2/3 to switch"
  echo "    4. Set Raycast's hotkey to Option+Space in Raycast Settings."
  echo "       omacos leaves alt+space unbound on purpose so Raycast can have it."
  echo "    5. Authenticate agents: run 'claude' and log in"
  echo
  echo "  Some bindings ask for a permission the first time you press them:"
  echo "    alt+esc  restart/shut down  -> Automation > System Events"
  echo "    alt+shift+l  copy URL       -> Automation > your browser"
  echo "    alt+ctrl+l   lock screen    -> needs Lock Screen > Require password"
  echo "  Each raises a macOS dialog once. Denying one makes that binding silent,"
  echo "  not broken; re-enable it under Privacy & Security."
  echo
  echo "  A few macOS defaults (key repeat, Dock, Finder) only fully apply after"
  echo "  you log out and back in."
  echo
  echo "  Keybindings:  omacos keys   (or press alt+k)"
  echo "  Change theme: omacos theme list"
  echo
}

run_step() {
  local step="$1"
  local script="$OMACOS_ROOT/install/${step}.sh"
  [[ -f "$script" ]] || die "No such step: $step"
  echo
  heading "==> ${step}"
  # shellcheck disable=SC1090
  source "$script"
}

main "$@"
