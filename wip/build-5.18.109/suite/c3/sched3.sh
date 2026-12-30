#!/usr/bin/env bash
# sched3.sh — the 5.18.109 release suite on cut 3 (3dceff8): E3 then E4, each through this folder's suite_resume.sh
# (the cut-1 runner of E1/E2, pinned to cut 3 in /home/user/r109c3-suite). Root docs/81 §R.5: each pass alone and outside
# the Kampala Sunday. Started again after any restart, it skips a pass already complete and resumes the other.
# - Outside the Kampala Sunday: if Kampala's day is Sunday when it starts (or between the passes), it sleeps to Kampala
#   Monday 00:00 (21:00 UTC) first.
# - Alone: it refuses while the rehearsal's sequence or any of its steps runs; suite_resume.sh refuses beside another
#   suite or test file.
set -u
OUT=/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/cut109c3
say() { echo "$* $(date -u +%FT%TZ)" >> "$OUT/sched3.out"; }
not_sunday() {
  if [ "$(TZ=Africa/Kampala date +%u)" = 7 ]; then
    local T; T=$(TZ=Africa/Kampala date -d 'tomorrow 00:00' +%s)
    say "Kampala Sunday: sleeping $(( T - $(date -u +%s) )) s to Kampala Monday 00:00"; sleep $(( T - $(date -u +%s) ))
  fi
}
say "sched3 pid $$ started"
if pgrep -f 'seq10[9][.]sh|devres10[9][.]sh|scripts/harness/[^ ]+/rehears[e][.]sh' >/dev/null; then say "REFUSED: the rehearsal is running"; exit 3; fi
for p in E3 E4; do
  [ -s "$OUT/release_$p.done.complete" ] && continue
  not_sunday
  say "$p running"
  bash "$OUT/suite_resume.sh" "$p"; say "$p exit $?"
  [ -s "$OUT/release_$p.done.complete" ] || { say "$p not complete; stopping"; exit 1; }
done
say "sched3 done"
