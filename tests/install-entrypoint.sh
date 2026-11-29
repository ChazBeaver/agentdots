#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'
# ./install.sh against a fixture copy with stubbed sync and doctor: the shared
# words and options, the single "full" profile, and failure propagation.
# Nothing is installed and HOME is untouched.
repo="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
fixture="$(mktemp -d)"
trap 'rm -rf -- "$fixture"' EXIT
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
mkdir -p "$fixture/repo/scripts" "$fixture/repo/lib"
cp "$repo/install.sh" "$fixture/repo/"
cp "$repo/scripts/install-stage.sh" "$repo/scripts/unattended-install.py" "$repo/scripts/install-name" "$fixture/repo/scripts/"
cp "$repo/lib/log.sh" "$fixture/repo/lib/"
export ENTRY_TRACE="$fixture/trace" XDG_STATE_HOME="$fixture/state"
printf '%s\n' '#!/usr/bin/env bash' 'printf "sync\n" >> "$ENTRY_TRACE"' 'exit "${SYNC_EXIT:-0}"' > "$fixture/repo/sync.sh"
printf '%s\n' '#!/usr/bin/env bash' 'printf "doctor\n" >> "$ENTRY_TRACE"' 'exit "${DOCTOR_EXIT:-0}"' > "$fixture/repo/doctor.sh"
chmod +x "$fixture/repo/"*.sh
expect() {
  local expected="$1" status=0; shift
  : > "$ENTRY_TRACE"
  "$fixture/repo/install.sh" "$@" > "$fixture/output" 2>&1 || status=$?
  [[ "$status" == "$expected" ]] || { cat "$fixture/output" >&2; fail "exit $status, expected $expected: $*"; }
}
trace() { tr '\n' ' ' < "$ENTRY_TRACE"; }

expect 0
grep -q 'install.sh full' "$fixture/output" && [[ ! -s "$ENTRY_TRACE" ]] || fail 'no arguments must print help only'
expect 0 list
[[ "$(cat "$fixture/output")" == $'default\tfull\nprofile\tfull\t' && ! -s "$ENTRY_TRACE" ]] || fail 'unexpected list output'
expect 0 --list
expect 0 check
[[ ! -s "$ENTRY_TRACE" ]] || fail 'check ran sync or doctor'
# By hand and unattended run the same two steps.
expect 0 full
[[ "$(trace)" == 'sync doctor ' ]] || fail "manual install ran: $(trace)"
expect 0 reinstall
[[ "$(trace)" == 'sync doctor ' ]] || fail "reinstall ran: $(trace)"
expect 0 full --non-interactive
[[ "$(trace)" == 'sync doctor ' ]] || fail "unattended install ran: $(trace)"
expect 0 --non-interactive --profile full --log-dir "$fixture/logs"
[[ -n "$(find "$fixture/logs" -name result.json)" ]] || fail 'unattended run wrote no result'
# Anything but the single profile is rejected before sync runs.
for request in 'lite' '--non-interactive --profile lite' '--non-interactive --with devops' '--check --without x' '--bogus'; do
  IFS=' ' read -r -a words <<< "$request"
  expect 2 "${words[@]}"
  [[ ! -s "$ENTRY_TRACE" ]] || fail "rejected request still ran a step: $request"
done
# Failures propagate, and a failed sync skips doctor.
SYNC_EXIT=42 expect 42 full
[[ "$(trace)" == 'sync ' ]] || fail 'doctor ran after a failed manual sync'
SYNC_EXIT=42 expect 42 --non-interactive
[[ "$(trace)" == 'sync ' ]] || fail 'doctor ran after a failed unattended sync'
DOCTOR_EXIT=43 expect 43 --non-interactive
printf '%s\n' 'PASS: install entry point words and options, single full profile, rejected requests, and failures'
