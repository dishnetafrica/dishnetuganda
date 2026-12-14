#!/usr/bin/env bash
# post108.sh — DEVELOPMENT ONLY. Runs after the sequencer that is running now (v7, 14 Dec 20:09: its trial 4 was
# skipped because its preparation failed, then suite passes E5 and E6 on cut 3). Each step runs ALONE (known limit 6):
#  1. wait until the status file holds one more anchored "seq108 done" line than at start (v7's last line), then quiet;
#  2. trial 4: a copy of the committed seq108.sh (v5) with TRIAL=4 and PASSES= (no suite pass). It runs the cut-3
#     script scripts/deploy-5.18.108.sh of 309111b and the harness of 2ac121d, from snap2;
#  3. the record run: a copy of the committed record108.sh with HARNESS_COMMIT. It starts only if trial 4's log
#     carries 5.18.108's own sections (a "== 108-0." line), no FAIL line, and a RESULT line whose failures all come
#     before 5.18.108's own sections (the snapshot's known limit 10). Otherwise it is refused, with the reason.
# The copies are taken at start: bash reads a script while it runs, and a later commit must not change what runs.
# Writes only under the scratchpad and, through the copies, to the local branch wt-rh108. No pattern here can match a
# watcher, and this file's name is none that the copies wait on.
set -u
SP=/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad
ST=$SP/b108rh/seq108.status
DEVDIR=/home/user/dishnetuganda/wip/rehearsal-5.18.108/dev
HARNESS_COMMIT="${HARNESS_COMMIT:?the commit whose harness and deploy script the record must run}"
SEQ=$SP/b108rh/seq108v8.sh
REC=$SP/b108rh/record108v3.sh
L=$SP/b108rh/trial4.log
say() { printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" >> "$ST"; }
trap 'say "post108: SIGTERM received and ignored (a recycled pid?)"' TERM
DONE='^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z seq108 done$'
cp "$DEVDIR/seq108.sh" "$SEQ" && cp "$DEVDIR/record108.sh" "$REC" \
  && bash -n "$SEQ" && bash -n "$REC" || { say "post108 REFUSED: the copies could not be made or do not parse"; exit 2; }
N0="$(grep -cE "$DONE" "$ST")"
say "post108 start (pid $$): ${N0} sequencer end line(s) held; waiting for one more; then trial 4 ($(sha256sum "$SEQ" | cut -c1-16)), then the record of ${HARNESS_COMMIT:0:7} ($(sha256sum "$REC" | cut -c1-16))"
until [ "$(grep -cE "$DONE" "$ST")" -gt "$N0" ]; do sleep 300; done
say "post108: the sequencer's last line read; trial 4 next"
TRIAL=4 PASSES='' bash "$SEQ" > "$SP/b108rh/seq108v8.out" 2>&1 < /dev/null
SEC="$(grep -c '^== 108-0[.]' "$L" 2>/dev/null)"; SEC="${SEC:-0}"
FL="$(grep -c '^  FAIL' "$L" 2>/dev/null)"; FL="${FL:-0}"
RES="$(grep -E '^RESULT: [0-9]+ passed, [0-9]+ failed' "$L" 2>/dev/null | tail -n 1)"
F="$(printf '%s' "$RES" | sed -nE 's/^RESULT: [0-9]+ passed, ([0-9]+) failed.*/\1/p')"
B="$(printf '%s' "$RES" | sed -nE "s/.* of them ([0-9]+) before 5[.]18[.]108's own sections.*/\1/p")"
if [ "$SEC" -ge 1 ] && [ "$FL" -eq 0 ] && [ -n "$F" ] && { [ "$F" -eq 0 ] || [ "${B:-x}" = "$F" ]; }; then
  say "post108: trial 4 clean (108-0 sections ${SEC}, FAIL lines 0, failed ${F}, all before 5.18.108's own: ${B:-0}); the record run next"
  HARNESS_COMMIT="$HARNESS_COMMIT" bash "$REC" > "$SP/b108rh/record108v3.out" 2>&1 < /dev/null
  say "post108 done (record108 exit $?)"
else
  say "post108: the record run REFUSED — trial 4 not clean (108-0 sections ${SEC}, FAIL lines ${FL}, failed '${F}', before '${B}')"
  exit 1
fi
