#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'
# One entry point for installing this repository, by hand or from Setupdots.
#
#   ./install.sh full                 install the skills and global instructions
#   ./install.sh reinstall            the same again
#   ./install.sh list                 show the single profile
#   ./install.sh check                prerequisite check only; changes nothing
#
# Day to day there are two more commands:
#   ./sync.sh                         re-link after a git pull or an edit
#   ./doctor.sh                       read-only health check
#
# Agentdots has one profile, "full", and no optional groups. Add
# --non-interactive for the unattended run that Setupdots uses: never a prompt,
# and a private log. Installing is ./sync.sh followed by ./doctor.sh.
REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
source "$REPO_DIR/lib/log.sh"

usage() { sed -n '4,17p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

runner=()
unattended=false check=false list=false install=false
(($#)) || { usage; exit 0; }
while (($#)); do
  case "$1" in
    help|-h|--help) usage; exit 0 ;;
    list|--list) list=true; runner+=(--list) ;;
    check|--check) check=true; runner+=(--check) ;;
    full|reinstall) install=true ;;
    --non-interactive) unattended=true; runner+=(--non-interactive) ;;
    --profile|--with|--without|--packages|--log-dir)
      [[ $# -ge 2 ]] || { log_err "Missing value for $1"; exit 2; }
      runner+=("$1" "$2"); shift ;;
    -*) log_err "Unknown option: $1"; usage >&2; exit 2 ;;
    *) log_err "Unknown profile: $1 (Agentdots has only: full)"; exit 2 ;;
  esac
  shift
done

if [[ "$list" == true || "$check" == true || "$unattended" == true ]]; then
  command -v python3 >/dev/null || { log_err 'Install Python 3 before using list, check, or the unattended installer.'; exit 4; }
  exec python3 -B "$REPO_DIR/scripts/unattended-install.py" "${runner[@]}"
fi
[[ "$install" == true && ${#runner[@]} -eq 0 ]] || { log_err 'Options apply only with --non-interactive, check, or list.'; exit 2; }
"$REPO_DIR/sync.sh"
"$REPO_DIR/doctor.sh"
