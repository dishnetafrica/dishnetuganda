#!/usr/bin/env bash
# seq108.sh (v5) — DEVELOPMENT ONLY. One after another, each ALONE (known limit 6):
#  1. the snapshot (snap2, chain2 of 13–14 Dec: 3,551 ok, 3 FAIL, the three of known limit 10) must be whole;
#  2. prepare the trial in the checkout the snapshot names — /home/user/t108 on its local branch wt-rh108 (devres108
#     refuses another worktree, a detached head or an untracked harness): a LOCAL TRIAL commit whose parent the tip
#     contains is reset to the development branch's tip, a HEAD the tip contains is fast-forwarded to it; then the harness
#     is assembled from the tip's parts and, only if that changes the checkout, committed there (LOCAL, never pushed);
#     clean and on its branch;
#  3. TRIAL $TRIAL of the whole harness from the snapshot (devres108 of that commit, 108-0 to 108-10; never a record),
#     on the committed scripts/deploy-5.18.108.sh — v3 measured PERSONA (measure2.log: 52 ok, 0 FAIL) before it was
#     derived;
#  4. the release suite's passes, named by PASSES (default E4 E5; PASSES= runs none), on the suite worktree's commit.
# v2 waited 30 minutes for nothing: its `pgrep -f devsnap108` matched a watcher whose grep filter held that word. Every
# pattern here is written so it cannot match its own text ([x] classes), and watchers must not name these programs.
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
busy() { pgrep -f 'scripts/harness/[^ ]+/rehearse[.]sh|tests/run[.]sh|php test_[a-z0-9_]+[.]php|devsna[p]108|devre[s]108' >/dev/null; }
quiet_wait() { local n=0; while :; do if busy; then n=0; else n=$((n + 1)); [ "$n" -ge 2 ] && break; fi; sleep 60; done; say "$1 quiet"; }
TRIAL="${TRIAL:-1}"
say "seq108 v5 start (pid $$), trial $TRIAL, passes [${PASSES-E4 E5}]"
# 1 — the snapshot
SNAPOK=no; [ -s "$SNAP/files.tar" ] && [ -s "$SNAP/vars.sh" ] && SNAPOK=yes; say "snap2 whole: $SNAPOK ($(du -sh "$SNAP" 2>/dev/null | cut -f1))"
quiet_wait "before the trial checkout"
# 2 — the trial checkout
PREP=no
if [ "$SNAPOK" = yes ]; then
  TIP="$(git -C "$DEV" rev-parse "$DEVBRANCH")"
  # HEAD is either a LOCAL TRIAL commit on an ancestor of the tip (reset to the tip) or itself an ancestor of the tip
  # (fast-forward). Since 2ac121d the harness is committed in the branch, so the assembly usually changes nothing and no
  # local commit is made (v7 failed there: "nothing to commit" read as not prepared — 14 Dec 20:10).
  if [ "$(git -C "$WT" symbolic-ref --short HEAD 2>/dev/null)" = wt-rh108 ] && [ -z "$(git -C "$WT" status --porcelain)" ] \
     && { { git -C "$WT" log -1 --format=%s HEAD | grep -q '^LOCAL TRIAL ONLY (never pushed)' \
            && git -C "$WT" merge-base --is-ancestor HEAD^ "$TIP" \
            && say "trial checkout: wt-rh108 $(git -C "$WT" rev-parse --short HEAD) (a LOCAL TRIAL commit on $(git -C "$WT" rev-parse --short HEAD^)) reset to ${TIP:0:7}" \
            && git -C "$WT" reset -q --hard "$TIP"; } \
          || { git -C "$WT" merge-base --is-ancestor HEAD "$TIP" \
            && say "trial checkout: wt-rh108 $(git -C "$WT" rev-parse --short HEAD) fast-forwarded to ${TIP:0:7}" \
            && git -C "$WT" merge -q --ff-only "$TIP"; }; } \
     && ( cd "$WT" && DNB_DEV_DST="$WT" python3 -I wip/rehearsal-5.18.108/assemble108.py rehearse.part8.sh >> "$ST" 2>&1 ) \
     && { [ -z "$(git -C "$WT" status --porcelain)" ] \
          || { git -C "$WT" add scripts/harness/deploy-5.18.108 \
               && git -C "$WT" commit -q -m "LOCAL TRIAL ONLY (never pushed): 5.18.108's rehearsal assembled from the parts of ${TIP:0:7}, for a devres108 trial"; }; } \
     && [ -z "$(git -C "$WT" status --porcelain)" ] && [ "$(git -C "$WT" symbolic-ref --short HEAD)" = wt-rh108 ]; then
    PREP=yes; say "trial checkout: $WT on wt-rh108 at $(git -C "$WT" rev-parse --short HEAD) (parts of ${TIP:0:7}), clean"
  else
    say "trial checkout NOT PREPARED: $(git -C "$WT" symbolic-ref --short HEAD 2>&1) $(git -C "$WT" status --porcelain | wc -l) dirty"
  fi
fi
# 3 — the trial (never a record)
if [ "$PREP" = yes ] && [ -s "$WT/scripts/deploy-5.18.108.sh" ]; then
  K=$SP/b108rh/trial$TRIAL.keep; rm -rf "${K:?}"; mkdir -p "$K"
  say "trial $TRIAL start"
  ( cd "$WT" && SNAP108="$SNAP" DR108_KEEP="$K" \
      bash -c ". $WT/wip/rehearsal-5.18.108/dev/devres108.sh" "$WT/scripts/harness/deploy-5.18.108/rehearse.sh" ) \
      > $SP/b108rh/trial$TRIAL.log 2>&1 < /dev/null
  RC=$?
  say "trial $TRIAL end rc=$RC ok=$(grep -c '^  ok ' $SP/b108rh/trial$TRIAL.log) FAIL=$(grep -c '^  FAIL' $SP/b108rh/trial$TRIAL.log) last: $(tail -n1 $SP/b108rh/trial$TRIAL.log | cut -c1-100)"
else
  say "trial $TRIAL skipped (snapshot $SNAPOK, checkout $PREP)"
fi
quiet_wait "after trial $TRIAL"
# 4 — the release suite on cut 2, each pass alone
for P in ${PASSES-E4 E5}; do   # PASSES names the suite passes (E5 E6 on cut 3: E4 is cut 2's, kept); PASSES= runs none
  quiet_wait "before $P"
  say "$P start on $(git -C /home/user/r108-suite rev-parse --short=7 HEAD)"
  bash $SP/qfb/suite_pass.sh "$P"
  say "$P end: $(tail -n1 $SP/qfb/release_$P.log | cut -c1-120); FAIL lines $(grep -c '^  FAIL' $SP/qfb/release_$P.log)"
done
say "seq108 done"
