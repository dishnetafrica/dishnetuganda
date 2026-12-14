#!/usr/bin/env bash
# after108.sh — DEVELOPMENT ONLY. Runs scripts/harness/no-ai-tag-readings/run.sh (Part XT's readings rehearsal) once
# 5.18.108's queue is over, and ALONE (known limit 6): it waits for post108's last line (its "post108 done" or either
# refusal), then for quiet (no rehearsal, suite or php test running, two minutes in a row), then runs the harness from
# a clean checkout of the branch's tip at that moment. The result goes to the 5.18.108 status file and to
# $SP/naxt/run1.log. Patterns here cannot match a watcher ([x] classes), and it writes only under the scratchpad.
set -u
SP=/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad
ST=$SP/b108rh/seq108.status
DEV=/home/user/dishnetuganda
say() { printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" >> "$ST"; }
trap 'say "after108: SIGTERM received and ignored (a recycled pid?)"' TERM
busy() { pgrep -f 'scripts/harness/[^ ]+/rehearse[.]sh|tests/run[.]sh|php test_[a-z0-9_]+[.]php|devsna[p]108|devre[s]108|suite_pas[s][.]sh|seq108v[0-9]+[.]sh|record108v[0-9]+[.]sh' >/dev/null; }
quiet_wait() { local n=0; while :; do if busy; then n=0; else n=$((n + 1)); [ "$n" -ge 2 ] && break; fi; sleep 60; done; say "after108: $1 quiet"; }
say "after108 start (pid $$): waiting for post108's last line, then quiet, then the Part XT readings rehearsal"
until grep -qE '^[0-9TZ:-]+ (post108 done|post108: the record run REFUSED|post108 REFUSED)' "$ST"; do sleep 300; done
quiet_wait "after post108"
mkdir -p "$SP/naxt"; W="$SP/naxt/wt"
TIP="$(git -C "$DEV" rev-parse claude/study-this-jhe2eg)"
rm -rf "${W:?}"; git -C "$DEV" worktree prune; git -C "$DEV" worktree add -q --detach "$W" "$TIP" \
  || { say "after108 REFUSED: the worktree at ${TIP:0:7} could not be made"; exit 2; }
say "after108: the Part XT readings rehearsal starts on ${TIP:0:7}"
bash "$W/scripts/harness/no-ai-tag-readings/run.sh" > "$SP/naxt/run1.log" 2>&1 < /dev/null; RC=$?
say "after108: the Part XT readings rehearsal ended rc=$RC ok=$(grep -c '^  ok ' "$SP/naxt/run1.log") FAIL=$(grep -c '^  FAIL' "$SP/naxt/run1.log") last: $(tail -n1 "$SP/naxt/run1.log" | cut -c1-80)"
git -C "$DEV" worktree remove --force "$W" && say "after108 done"
