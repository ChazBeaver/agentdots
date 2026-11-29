#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'
# Stages run by scripts/unattended-install.py for ./install.sh.
REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$REPO_DIR/lib/log.sh"

# Agentdots installs as a whole, so it has one profile ("full") and no
# optional groups. Accept the shared installer options so callers such as
# Setupdots can treat every repository alike; reject anything else with 2.
validate_request() {
  case "${DOTFILES_INSTALL_PROFILE:-}" in
    ''|full) ;;
    *) log_err "Unknown profile: $DOTFILES_INSTALL_PROFILE"; exit 2 ;;
  esac
  local group old_ifs="$IFS"
  IFS=' '
  for group in ${DOTFILES_INSTALL_WITH:-} ${DOTFILES_INSTALL_WITHOUT:-}; do
    IFS="$old_ifs"
    log_err "Unknown group: $group"; exit 2
  done
  IFS="$old_ifs"
  case "${DOTFILES_INSTALL_PACKAGES:-}" in
    ''|install|check) ;;
    *) log_err 'Package mode must be install or check.'; exit 2 ;;
  esac
}

case "${1:-}" in
  list) printf 'default\tfull\nprofile\tfull\t\n' ;;
  preflight)
    validate_request
    [[ "$(id -u)" != 0 ]] || { log_err 'Run as the target user, not root.'; exit 4; }
    [[ -w "$HOME" ]] || { log_err 'The user home directory is not writable.'; exit 4; }
    for command_name in git python3; do
      command -v "$command_name" >/dev/null || { log_err "Missing prerequisite: $command_name"; exit 4; }
    done
    log_ok 'Installation prerequisites are ready.'
    ;;
  install)
    validate_request
    exec "$REPO_DIR/sync.sh" ;;
  verify) exec "$REPO_DIR/doctor.sh" ;;
  *) log_err 'Expected list, preflight, install, or verify.'; exit 2 ;;
esac
