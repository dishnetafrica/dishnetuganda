#!/usr/bin/env bash
# suite_resume.sh NAME — the 5.18.109 release suite (root docs/81 §R.5) made to survive the machine's restarts, which
# came every five hours on 20–21 Dec (09:01, 14:01, 19:01, 00:01 UTC) while one pass takes about six: E1 was cut at
# 01:14 UTC on 21 Dec. It is tests/run.sh's own loop — every test_*.php in its glob order, each with a ConfigVault of
# its own, run from tests/ — with each finished file recorded with its exit code in release_NAME.done. Run again after
# a restart, it skips the files done and runs the rest; the file a restart cut short runs again from its start, and the
# log marks where the pass resumed. In the frozen world-readable worktree /home/user/r109-suite (cut 1, d8aa5ce);
# refuses beside another run, on a dirty tree or on another commit; no ulimit -v (node must start for Playwright).
set -u
NAME="$1"; WT=/home/user/r109-suite; OUT=/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/cut109
PIN=d8aa5ce9e64b6d1de3d2ee340587b5efd8b61c38
LOG="$OUT/release_$NAME.log"; DONE="$OUT/release_$NAME.done"; LOCK="$OUT/release_$NAME.running"
if pgrep -f "tests/run[.]sh" >/dev/null || pgrep -f "php tes[t]_" >/dev/null || pgrep -f "cut109/layer[.]sh" >/dev/null \
   || pgrep -f "suite_resum[e].sh" | grep -vx "$$" >/dev/null; then
  echo "REFUSED: another suite or test is running ($(date -u +%FT%TZ))" >> "$OUT/release_$NAME.refused"; exit 3; fi
C="$(git -C "$WT" rev-parse HEAD)"; D="$(git -C "$WT" status --porcelain | wc -l)"
first=""; [ -s "$DONE" ] || [ -s "$LOG" ] || first=1
if [ -n "$first" ]; then echo "pass $NAME (resumable) commit $C dirty=$D start $(date -u +%FT%TZ) kampala $(TZ=Africa/Kampala date '+%a %H:%M')" > "$LOG"
else echo "
=== RESUMED $(date -u +%FT%TZ) kampala $(TZ=Africa/Kampala date '+%a %H:%M') commit $C dirty=$D — done before: $(wc -l < "$DONE" 2>/dev/null || echo 0) file(s); a file cut short runs again from its start ===" >> "$LOG"; fi
[ "$D" = "0" ] || { echo "REFUSED: the worktree is not clean" >> "$LOG"; exit 3; }
[ "$C" = "$PIN" ] || { echo "REFUSED: the worktree is not cut 1 ($PIN)" >> "$LOG"; exit 3; }
touch "$DONE"; echo "$$ $(date -u +%FT%TZ)" > "$LOCK"
ls /tmp > "$OUT/tmp.before-$NAME.$(date -u +%H%M%S)"
VAULTS="$(mktemp -d -t dn-test-vaults.XXXXXX)"; trap 'rm -rf "$VAULTS"; rm -f "$LOCK"' EXIT INT TERM
cd "$WT/dishnet-hybrid-sudan/tests" || exit 3
fail=0
for t in test_*.php; do
  if grep -q "^$t " "$DONE"; then grep -q "^$t 0$" "$DONE" || fail=1; continue; fi
  printf '\n=== %s ===\n' "$t" >> "$LOG"
  export DN_VAULT_FILE="$VAULTS/${t%.php}.json"
  php "$t" >> "$LOG" 2>&1; rc=$?
  [ "$rc" = "0" ] || fail=1
  echo "$t $rc" >> "$DONE"
done
ls /tmp > "$OUT/tmp.after-$NAME"
echo "rc=$fail end $(date -u +%FT%TZ) files $(wc -l < "$DONE") commit-after $(git -C "$WT" rev-parse HEAD) dirty-after $(git -C "$WT" status --porcelain | wc -l)" >> "$LOG"
echo "COMPLETE" >> "$DONE.complete"
