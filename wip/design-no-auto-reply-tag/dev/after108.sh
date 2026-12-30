#!/usr/bin/env bash
# after108.sh — DEVELOPMENT ONLY. Runs scripts/harness/no-ai-tag-readings/run.sh (Part XT's readings rehearsal) once
# 5.18.108's record run is over, and ALONE (known limit 6): it waits for a NEW "record run end" line in the status file
# (counted at its start, so an old one never passes it), then for quiet (no rehearsal, suite or php test running, two
# minutes in a row), then runs the harness from a clean checkout of the branch's tip at that moment. The result goes to
# the 5.18.108 status file and to $SP/naxt/run2.log, with the count of "command not found" lines (review 3: the first
# run printed two and read ALL PASSED). v1 waited for post108's last line and ran run1.log on 15 Dec. Patterns here
# cannot match a watcher ([x] classes), and it writes only under the scratchpad.
set -u
SP=/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad
ST=$SP/b108rh/seq108.status
DEV=/home/user/dishnetuganda
say() { printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" >> "$ST"; }
trap 'say "after108: SIGTERM received and ignored (a recycled pid?)"' TERM
busy() { pgrep -f 'scripts/harness/[^ ]+/rehearse[.]sh|tests/run[.]sh|php test_[a-z0-9_]+[.]php|devsna[p]108|devre[s]108|suite_pas[s][.]sh|seq108v[0-9]+[.]sh|record108v[0-9]+[.]sh' >/dev/null; }
quiet_wait() { local n=0; while :; do if busy; then n=0; else n=$((n + 1)); [ "$n" -ge 2 ] && break; fi; sleep 60; done; say "after108: $1 quiet"; }
END='^[0-9TZ:-]+ record run end '
N0="$(grep -cE "$END" "$ST")"
say "after108 v2 start (pid $$): ${N0} record-run end line(s) held; waiting for one more, then quiet, then the Part XT readings rehearsal"
until [ "$(grep -cE "$END" "$ST")" -gt "$N0" ]; do sleep 300; done
quiet_wait "after the record run"
mkdir -p "$SP/naxt"; W="$SP/naxt/wt"
TIP="$(git -C "$DEV" rev-parse claude/study-this-jhe2eg)"
rm -rf "${W:?}"; git -C "$DEV" worktree prune; git -C "$DEV" worktree add -q --detach "$W" "$TIP" \
  || { say "after108 REFUSED: the worktree at ${TIP:0:7} could not be made"; exit 2; }
say "after108: the Part XT readings rehearsal starts on ${TIP:0:7}"
R="$SP/naxt/run2.log"
bash "$W/scripts/harness/no-ai-tag-readings/run.sh" > "$R" 2>&1 < /dev/null; RC=$?
say "after108: the Part XT readings rehearsal ended rc=$RC ok=$(grep -c '^  ok ' "$R") FAIL=$(grep -c '^  FAIL' "$R") not-found=$(grep -c 'command not found' "$R") last: $(tail -n1 "$R" | cut -c1-80)"
git -C "$DEV" worktree remove --force "$W" && say "after108 done"
