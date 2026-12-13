#!/usr/bin/env bash
# seq108.sh — DEVELOPMENT ONLY. Runs, one after another and each ALONE (known limit 6): wait for chain2 (devsnap108) to end
# and its snapshot to be whole; the PERSONA measuring run from that snapshot (devres108, REHEARSE_MEASURE108 = the cut-2
# interim build); then the release suite's passes E4 and E5 on cut 2 (suite_pass.sh). Writes only under the scratchpad.
# Every step's start, end and verdict go to $ST, one line each.
set -u
SP=/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad
ST=$SP/b108rh/seq108.status
SNAP=$SP/b108rh/snap2
TRIAL=/home/user/t108m/scripts/harness/deploy-5.18.108/rehearse.sh
INTERIM=$SP/qfb/review108/deploy-5.18.108.interim5-cut2.sh
DEVRES=/home/user/dishnetuganda/wip/rehearsal-5.18.108/dev/devres108.sh
say() { printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" >> "$ST"; }
busy() { pgrep -f 'scripts/harness/[^ ]+/rehearse\.sh|tests/run\.sh|php test_[a-z0-9_]+\.php|devsnap108|devres108' >/dev/null; }
quiet_wait() {   # quiet_wait LABEL — until nothing heavy runs, checked twice 60 s apart
  local n=0; while :; do if busy; then n=0; else n=$((n + 1)); [ "$n" -ge 2 ] && break; fi; sleep 60; done; say "$1 quiet"
}
say "seq108 start (pid $$)"
# 1 — chain2 ends; its snapshot whole
while pgrep -f 'devsnap108' >/dev/null || pgrep -f 'deploy-5.18.107/rehearse.sh' >/dev/null; do sleep 120; done
say "chain2 ended: $(grep -c '^  ok ' $SP/b108rh/chain2.log) ok, $(grep -c '^  FAIL' $SP/b108rh/chain2.log) FAIL; last: $(tail -n1 $SP/b108rh/chain2.log | cut -c1-100)"
if [ -s "$SNAP/files.tar" ] && [ -s "$SNAP/vars.sh" ]; then say "snap2 whole: $(du -sh "$SNAP" | cut -f1)"; else say "snap2 NOT WHOLE — the measuring run is skipped"; fi
quiet_wait "after chain2"
# 2 — the measuring run (never a record)
if [ -s "$SNAP/files.tar" ] && [ -s "$SNAP/vars.sh" ] && [ -x "$TRIAL" ] && [ -s "$INTERIM" ]; then
  K=$SP/b108rh/measure1.keep; rm -rf "${K:?}"; mkdir -p "$K"
  say "measuring run start"
  ( cd /home/user/t108m && SNAP108="$SNAP" DR108_KEEP="$K" REHEARSE_MEASURE108="$INTERIM" bash -c ". $DEVRES" "$TRIAL" ) > $SP/b108rh/measure1.log 2>&1 < /dev/null
  say "measuring run end rc=$? ok=$(grep -c '^  ok ' $SP/b108rh/measure1.log) FAIL=$(grep -c '^  FAIL' $SP/b108rh/measure1.log) persona-note=$(grep -c 'RH-NOTE PERSONA' $SP/b108rh/measure1.log) measure-only=$(grep -c '^MEASURE ONLY' $SP/b108rh/measure1.log)"
else
  say "measuring run skipped: snapshot, trial harness or interim build missing"
fi
quiet_wait "after the measuring run"
# 3, 4 — the release suite on cut 2, each pass alone
for P in E4 E5; do
  quiet_wait "before $P"
  say "$P start on $(git -C /home/user/r108-suite rev-parse --short=7 HEAD)"
  bash $SP/qfb/suite_pass.sh "$P"
  say "$P end: $(tail -n1 $SP/qfb/release_$P.log | cut -c1-120); FAIL lines $(grep -c '^  FAIL' $SP/qfb/release_$P.log)"
done
say "seq108 done"
