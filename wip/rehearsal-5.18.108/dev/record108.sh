#!/usr/bin/env bash
# record108.sh — the record run of 5.18.108's rehearsal: the whole chain from scratch, ALONE (design §D.5; known limit 6).
# Not a development runner: no snapshot, no devres108, no REHEARSE_MEASURE108 — scripts/harness/deploy-5.18.108/rehearse.sh
# run as 5.18.107's record was (`bash …/rehearse.sh` in a clean checkout at a pushed commit; 5.18.107's build notes, run 3).
#  1. wait for a sequencer's last line "seq108 done" (anchored: a timestamp and exactly that) and then for quiet (no rehearsal, suite or
#     php test running), so nothing runs beside the record;
#  2. the record's commit is the development branch's tip at that moment, and is refused unless its harness and deploy
#     script are byte for byte those of HARNESS_COMMIT (the commit whose harness trial 3 ran clean): a later commit may
#     change records, never what is rehearsed;
#  3. /home/user/t108 on wt-rh108, clean, its HEAD a LOCAL TRIAL commit whose parent the tip contains (reset to the
#     tip) or a commit the tip contains (fast-forwarded) — no local commit on it: the record runs a pushed commit — then
#     asserted clean and at the tip;
#  4. the run, its exit status and its RESULT line to the status file.
# Writes only under the scratchpad and to the local branch wt-rh108. Patterns cannot match a watcher (devsna[p]108 form).
set -u
SP=/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad
ST=$SP/b108rh/seq108.status
WT=/home/user/t108
DEV=/home/user/dishnetuganda
DEVBRANCH=claude/study-this-jhe2eg
HARNESS_COMMIT="${HARNESS_COMMIT:?the commit whose harness trial 3 ran}"
LOG=$SP/b108rh/record.log
say() { printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" >> "$ST"; }
trap 'say "record108: SIGTERM received and ignored (a recycled pid?)"' TERM
busy() { pgrep -f 'scripts/harness/[^ ]+/rehearse[.]sh|tests/run[.]sh|php test_[a-z0-9_]+[.]php|devsna[p]108|devre[s]108|suite_pas[s][.]sh' >/dev/null; }
quiet_wait() { local n=0; while :; do if busy; then n=0; else n=$((n + 1)); [ "$n" -ge 2 ] && break; fi; sleep 60; done; say "record108: $1 quiet"; }
say "record108 start (pid $$), harness of ${HARNESS_COMMIT:0:7}; waiting for the sequencer's last line"
# anchored: a timestamp, then exactly that, and nothing else — v2's ' seq108 done$' matched its own start line (14 Dec)
until grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z seq108 done$' "$ST"; do sleep 300; done
quiet_wait "after the suite passes"
TIP="$(git -C "$DEV" rev-parse "$DEVBRANCH")"
if ! git -C "$DEV" diff --quiet "$HARNESS_COMMIT" "$TIP" -- scripts/harness/deploy-5.18.108 scripts/deploy-5.18.108.sh; then
  say "record108 REFUSED: the tip ${TIP:0:7} changes the harness or the deploy script since ${HARNESS_COMMIT:0:7} — a new trial first"; exit 2
fi
if [ "$(git -C "$WT" symbolic-ref --short HEAD 2>/dev/null)" = wt-rh108 ] && [ -z "$(git -C "$WT" status --porcelain)" ] \
   && { { git -C "$WT" log -1 --format=%s HEAD | grep -q '^LOCAL TRIAL ONLY (never pushed)' \
          && git -C "$WT" merge-base --is-ancestor HEAD^ "$TIP" && git -C "$WT" reset -q --hard "$TIP"; } \
        || { git -C "$WT" merge-base --is-ancestor HEAD "$TIP" && git -C "$WT" merge -q --ff-only "$TIP"; }; } \
   && [ -z "$(git -C "$WT" status --porcelain)" ] && [ "$(git -C "$WT" rev-parse HEAD)" = "$TIP" ] \
   && [ -z "$(git -C "$WT" ls-files --others --exclude-standard)" ]; then
  say "record108: $WT on wt-rh108 at ${TIP:0:7} (pushed; the harness and script of ${HARNESS_COMMIT:0:7}), clean"
else
  say "record108 REFUSED: $WT not prepared ($(git -C "$WT" symbolic-ref --short HEAD 2>&1), $(git -C "$WT" status --porcelain | wc -l) dirty)"; exit 2
fi
say "record run start on ${TIP:0:7}"
( cd "$WT" && bash "$WT/scripts/harness/deploy-5.18.108/rehearse.sh" ) > "$LOG" 2>&1 < /dev/null
RC=$?
say "record run end rc=$RC ok=$(grep -c '^  ok ' "$LOG") FAIL=$(grep -c '^  FAIL' "$LOG") last: $(tail -n1 "$LOG" | cut -c1-140)"
