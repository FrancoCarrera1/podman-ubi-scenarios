#!/bin/bash
# End-to-end test of one scenario, the same way Killercoda runs it:
#   reset -> setup.sh -> for each step: verify (expect FAIL) -> solution -> verify (must PASS) -> reset
# Usage: sudo tests/run.sh 05            (or the full dir name)
#        sudo KEEP=1 tests/run.sh 05     (leave the lab in place afterwards)
set -uo pipefail
# A root shell must not carry a desktop/CI user's session env (it leaks into student's podman/systemd).
unset XDG_RUNTIME_DIR XDG_CONFIG_HOME XDG_DATA_HOME XDG_CACHE_HOME XDG_STATE_HOME DBUS_SESSION_BUS_ADDRESS
ROOT=$(cd "$(dirname "$0")/.." && pwd)
[ "$(id -u)" = 0 ] || { echo "run as root (sudo)"; exit 2; }
dir=$(cd "$ROOT" && ls -d "${1:?scenario number}"*/ 2>/dev/null | head -1); dir=${dir%/}
[ -n "$dir" ] || { echo "no scenario matching $1"; exit 2; }
S="$ROOT/$dir"; SOL="$ROOT/tests/solutions/$dir"
steps=$(jq '.details.steps | length' "$S/index.json")
c_ok=$'\e[32m'; c_bad=$'\e[31m'; c_dim=$'\e[2m'; c_off=$'\e[0m'
fail=0
log() { echo "${c_dim}[$dir]${c_off} $*"; }

[ -f "$S/reset.sh" ] && bash "$S/reset.sh" >/dev/null 2>&1
log "setup.sh"
if ! bash "$S/setup.sh" > /tmp/lab-setup.log 2>&1; then
  log "${c_bad}setup.sh failed${c_off}"; tail -30 /tmp/lab-setup.log; exit 1
fi
[ -f /tmp/.lab-ready ] || { log "${c_bad}setup.sh did not call lab_ready${c_off}"; exit 1; }

for n in $(seq 1 "$steps"); do
  if (cd /root && bash "$S/step$n-verify.sh") >/dev/null 2>&1; then
    log "${c_bad}WARN step $n verify passed BEFORE the solution ran${c_off}"
  fi
  log "step $n: solution"
  if ! (cd /root && bash "$SOL/step$n.sh") > /tmp/lab-sol.log 2>&1; then
    log "${c_bad}step $n solution FAILED${c_off}"; tail -30 /tmp/lab-sol.log; fail=1; break
  fi
  if out=$(cd /root && bash "$S/step$n-verify.sh" 2>&1); then
    log "${c_ok}step $n verify PASS${c_off}"
  else
    log "${c_bad}step $n verify FAIL${c_off}"; echo "$out" | tail -20; fail=1; break
  fi
done

[ "${KEEP:-0}" = 1 ] || { [ -f "$S/reset.sh" ] && bash "$S/reset.sh" >/dev/null 2>&1; }
[ $fail = 0 ] && log "${c_ok}ALL STEPS PASS${c_off}" || log "${c_bad}FAILED${c_off}"
exit $fail
