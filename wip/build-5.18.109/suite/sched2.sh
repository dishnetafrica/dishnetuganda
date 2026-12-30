#!/usr/bin/env bash
# sched2.sh — E1 then E2, each through suite_resume.sh, from Sun 27 Dec 21:00 UTC (Kampala Monday 00:00: outside the
# Kampala Sunday, root docs/81 §R.5); started again after any restart, it sleeps to that time if it has not come, then
# resumes E1, then E2. Each pass is alone: suite_resume.sh refuses beside another run.
OUT=/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/cut109
T=$(date -u -d '2026-12-27 21:00:00' +%s); N=$(date -u +%s)
echo "sched2 pid $$ started $(date -u +%FT%TZ), sleeping $(( T > N ? T - N : 0 )) s to 2026-12-27T21:00:00Z" >> "$OUT/sched2.out"
[ "$T" -gt "$N" ] && sleep $((T - N))
for p in E1 E2; do
  [ -s "$OUT/release_$p.done.complete" ] && continue
  echo "$p running $(date -u +%FT%TZ)" >> "$OUT/sched2.out"
  bash "$OUT/suite_resume.sh" "$p"; echo "$p exit $? $(date -u +%FT%TZ)" >> "$OUT/sched2.out"
  [ -s "$OUT/release_$p.done.complete" ] || { echo "$p not complete; stopping" >> "$OUT/sched2.out"; exit 1; }
done
