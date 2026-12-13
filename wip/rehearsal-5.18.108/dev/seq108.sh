#!/usr/bin/env bash
# seq108.sh (v2) — DEVELOPMENT ONLY. One after another, each ALONE (known limit 6):
#  1. wait for chain2 (devsnap108) to end and its snapshot to be whole;
#  2. prepare the trial in the checkout the snapshot names — /home/user/t108 on its local branch wt-rh108 (review 2,
#     M1-01–M1-03: devres108 refuses another worktree, a detached head or an untracked harness): fast-forward wt-rh108 to
#     the development branch's tip, assemble the harness from that commit's parts, commit it there (a LOCAL trial commit,
#     never pushed), and assert the checkout clean and on its branch;
#  3. the PERSONA measuring run from the snapshot (devres108 of that commit; REHEARSE_MEASURE108 = the cut-2 interim build;
#     never a record);
#  4. the release suite's passes E4 and E5 on cut 2 (suite_pass.sh).
# Writes only under the scratchpad and to wt-rh108's local trial commit. Every step's start, end and verdict go to $ST.
# A SIGTERM (a chain's cleanup killing a recycled pid) is logged and ignored by this shell, never inherited by its children.
set -u
SP=/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad
ST=$SP/b108rh/seq108.status
SNAP=$SP/b108rh/snap2
WT=/home/user/t108
DEV=/home/user/dishnetuganda
DEVBRANCH=claude/study-this-jhe2eg
INTERIM=$SP/qfb/review108/deploy-5.18.108.interim5-cut2.sh
say() { printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" >> "$ST"; }
trap 'say "SIGTERM received and ignored (a recycled pid?)"' TERM
busy() { pgrep -f 'scripts/harness/[^ ]+/rehearse\.sh|tests/run\.sh|php test_[a-z0-9_]+\.php|devsnap108|devres108' >/dev/null; }
quiet_wait() { local n=0; while :; do if busy; then n=0; else n=$((n + 1)); [ "$n" -ge 2 ] && break; fi; sleep 60; done; say "$1 quiet"; }
say "seq108 v2 start (pid $$)"
# 1 — chain2 ends; its snapshot whole
while pgrep -f 'devsnap108' >/dev/null; do sleep 120; done
say "chain2 ended: $(grep -c '^  ok ' $SP/b108rh/chain2.log) ok, $(grep -c '^  FAIL' $SP/b108rh/chain2.log) FAIL; last: $(tail -n1 $SP/b108rh/chain2.log | cut -c1-100)"
SNAPOK=no; [ -s "$SNAP/files.tar" ] && [ -s "$SNAP/vars.sh" ] && SNAPOK=yes; say "snap2 whole: $SNAPOK ($(du -sh "$SNAP" 2>/dev/null | cut -f1))"
quiet_wait "after chain2"
# 2 — the trial checkout
PREP=no
if [ "$SNAPOK" = yes ]; then
  TIP="$(git -C "$DEV" rev-parse "$DEVBRANCH")"
  if [ "$(git -C "$WT" symbolic-ref --short HEAD 2>/dev/null)" = wt-rh108 ] && [ -z "$(git -C "$WT" status --porcelain)" ] \
     && git -C "$WT" merge -q --ff-only "$TIP" \
     && ( cd "$WT" && DNB_DEV_DST="$WT" python3 -I wip/rehearsal-5.18.108/assemble108.py rehearse.part8.sh >> "$ST" 2>&1 ) \
     && git -C "$WT" add scripts/harness/deploy-5.18.108 \
     && git -C "$WT" commit -q -m "LOCAL TRIAL ONLY (never pushed): 5.18.108's rehearsal assembled from the parts of ${TIP:0:7}, for a devres108 trial" \
     && [ -z "$(git -C "$WT" status --porcelain)" ] && [ "$(git -C "$WT" symbolic-ref --short HEAD)" = wt-rh108 ]; then
    PREP=yes; say "trial checkout: $WT on wt-rh108 at $(git -C "$WT" rev-parse --short HEAD) (parts of ${TIP:0:7}), clean"
  else
    say "trial checkout NOT PREPARED: $(git -C "$WT" symbolic-ref --short HEAD 2>&1) $(git -C "$WT" status --porcelain | wc -l) dirty"
  fi
fi
# 3 — the measuring run (never a record)
if [ "$PREP" = yes ] && [ -s "$INTERIM" ]; then
  K=$SP/b108rh/measure1.keep; rm -rf "${K:?}"; mkdir -p "$K"
  say "measuring run start"
  ( cd "$WT" && SNAP108="$SNAP" DR108_KEEP="$K" REHEARSE_MEASURE108="$INTERIM" \
      bash -c ". $WT/wip/rehearsal-5.18.108/dev/devres108.sh" "$WT/scripts/harness/deploy-5.18.108/rehearse.sh" ) \
      > $SP/b108rh/measure1.log 2>&1 < /dev/null
  say "measuring run end rc=$? ok=$(grep -c '^  ok ' $SP/b108rh/measure1.log) FAIL=$(grep -c '^  FAIL' $SP/b108rh/measure1.log) persona-note=$(grep -c 'RH-NOTE PERSONA' $SP/b108rh/measure1.log) measure-only=$(grep -c '^MEASURE ONLY' $SP/b108rh/measure1.log)"
else
  say "measuring run skipped (snapshot $SNAPOK, checkout $PREP)"
fi
quiet_wait "after the measuring run"
# 4 — the release suite on cut 2, each pass alone
for P in E4 E5; do
  quiet_wait "before $P"
  say "$P start on $(git -C /home/user/r108-suite rev-parse --short=7 HEAD)"
  bash $SP/qfb/suite_pass.sh "$P"
  say "$P end: $(tail -n1 $SP/qfb/release_$P.log | cut -c1-120); FAIL lines $(grep -c '^  FAIL' $SP/qfb/release_$P.log)"
done
say "seq108 done"
