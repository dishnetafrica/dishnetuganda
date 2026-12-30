#!/usr/bin/env bash
# suite_resume.sh NAME — the 5.18.109 release suite (root docs/81 §R.5) made to survive the machine's restarts, which
# came every five hours on 20–21 Dec (09:01, 14:01, 19:01, 00:01 UTC) while one pass takes about six: E1 was cut at
# 01:14 UTC on 21 Dec. It is tests/run.sh's own loop — every test_*.php in its glob order, each with a ConfigVault of
# its own, run from tests/ — with each finished file recorded with its exit code in release_NAME.done. Run again after
# a restart, it skips the files done and runs the rest; the file a restart cut short runs again from its start, and the
# log marks where the pass resumed. In the frozen world-readable worktree /home/user/r109c3-suite (cut 3, 3dceff8: this
# copy, for E3 and E4, 30 Dec; E1 and E2 ran the cut-1 copy in cut109/ with its two amendments below, unchanged here);
# refuses beside another run, on a dirty tree or on another commit; no ulimit -v (node must start for Playwright).
# Amended 27 Dec 21:10 UTC: the stop at a tracked task's time limit sends TERM to the whole group; the old trap removed
# the vaults and let the loop go on, so the file it cut was recorded done with rc 143 (test_bank_screen.php, E1). Now a
# TERM, INT or HUP exits before anything is recorded, and a file whose last record is 129, 130 or 143 (cut by a stop)
# runs again on the next resume. 137 stays a result: SIGKILL alone may be the kernel's, and that is a finding.
# Amended 23:08 UTC: a record 'rerun', written by hand with a line in the log saying why, also runs again (the old
# runner, stopped at 23:05:41, ran test_quote_pdf_token.php after its trap had removed the vault folder).
set -u
NAME="$1"; WT=/home/user/r109c3-suite; OUT=/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/cut109c3
PIN=3dceff8434995ee2d423ca6ac031d4074ee25e49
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
[ "$C" = "$PIN" ] || { echo "REFUSED: the worktree is not cut 3 ($PIN)" >> "$LOG"; exit 3; }
touch "$DONE"; echo "$$ $(date -u +%FT%TZ)" > "$LOCK"
ls /tmp > "$OUT/tmp.before-$NAME.$(date -u +%H%M%S)"
VAULTS="$(mktemp -d -t dn-test-vaults.XXXXXX)"; trap 'rm -rf "$VAULTS"; rm -f "$LOCK"' EXIT; trap 'echo "=== stopped by a signal $(date -u +%FT%TZ); the file running is not recorded ===" >> "$LOG"; exit 143' INT TERM HUP
cd "$WT/dishnet-hybrid-sudan/tests" || exit 3
fail=0
for t in test_*.php; do
  last="$(grep "^$t " "$DONE" | tail -1 | cut -d' ' -f2)"
  case "$last" in '') ;; 129|130|143|rerun) echo "=== $t: its last record is rc $last, cut by a stop; it runs again ===" >> "$LOG" ;;
    *) [ "$last" = "0" ] || fail=1; continue ;; esac
  printf '\n=== %s ===\n' "$t" >> "$LOG"
  export DN_VAULT_FILE="$VAULTS/${t%.php}.json"
  php "$t" >> "$LOG" 2>&1; rc=$?
  [ "$rc" = "0" ] || fail=1
  echo "$t $rc" >> "$DONE"
done
ls /tmp > "$OUT/tmp.after-$NAME"
echo "rc=$fail end $(date -u +%FT%TZ) files $(wc -l < "$DONE") commit-after $(git -C "$WT" rev-parse HEAD) dirty-after $(git -C "$WT" status --porcelain | wc -l)" >> "$LOG"
echo "COMPLETE" >> "$DONE.complete"
