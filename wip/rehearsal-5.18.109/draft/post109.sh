#!/usr/bin/env bash
# post109.sh — the RESULT of 5.18.109's rehearsal, written from the step records alone, never from memory
# (wip/derive-5.18.109/rehearsal/MAP-rehearse.md §7.4), and — after the last step only — the record's files copied into the
# worktree for the engineer to commit (decided, round 2: nothing is written into the worktree while the sequence runs):
#   RH109_HOME=<rh109 folder> SNAP2=<snap2> WT=<the worktree> bash post109.sh dev|record
# RH109_HOME defaults to the scratchpad's rh109 folder, as seq109.sh's. Part 1 is snap2's own counts (chain.counts: chain2,
# 13–14 Dec); parts 2 and 3 are the step records ($RH109_HOME/<mode>/rec/step-<id>.done) in §7.2's order. It sums part 1's
# counts and each step's own (STEP_PASSED, STEP_FAILED), and checks that sum against the cumulative counts the last record
# holds (PASS, FAILN: each step's shell carries its predecessor's counters) — two readings of one total, which must agree;
# "of them N before 5.18.109's own sections" is FAIL_PRE109 as 109.0's record holds it. A missing record is said: the
# RESULT is then PARTIAL and names the first step without one, and nothing is copied into the worktree.
# The record's own checks (round 1 finding 12) — refused in record mode, said in development:
#   - every record's HARNESS_SHA256 and SCRIPT_SHA256 equal declared.txt's (a record never changes what it rehearses);
#   - every record's MODE is the folder's, and in a record every SCRIPT_SOURCE is committed (no SCRIPT_CHANGED line);
#   - the records chain: P2.1 started from snap2, every later step from the step before it (STARTED_FROM_STEP);
#   - every record carries LOG_SHA256_FINAL and it matches the step's log on disk.
# Writes $RH109_HOME/<mode>/rec/RESULT.txt; then, only when every step has its record (and, in a record, every check
# holds), copies the records, their log tails, declared.txt (a record) and RESULT.txt into
# $WT/wip/rehearsal-5.18.109/record/<mode>/ — refusing to write into a folder that already holds files.
set -u
MODE="${1:-}"; case "$MODE" in dev|record) ;; *) echo "post109: dev or record"; exit 64 ;; esac
RH109_HOME="${RH109_HOME:-/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/rh109}"
SNAP2="${SNAP2:?snap2}"; WT="${WT:?the worktree the record files are copied into}"
BASE="$RH109_HOME/$MODE"; REC="$BASE/rec"; LOGS="$BASE/logs"; OUTD="$BASE/out"
[ -d "$REC" ] || { echo "post109: no records folder ($REC)"; exit 2; }
STEPS="P2.1 P2.2 P2.3 P2.4 P2.5 P2.6 109.0 A1 A2 A3 B1 B2 B3 B4 C D E F G H1 H2 I Z"
kv() { sed -n "s/^$2=//p" "$1" 2>/dev/null | tail -n1; }
num() { case "${1:-}" in ''|*[!0-9]*) echo x ;; *) echo "$1" ;; esac; }
C="$(cat "$SNAP2/chain.counts" 2>/dev/null)"   # devsnap108's: PASS=… FAILN=… FAIL_PRE107=…
P1="$(num "$(sed -nE 's/^PASS=([0-9]+) .*/\1/p' <<<"$C")")"; F1="$(num "$(sed -nE 's/.* FAILN=([0-9]+) .*/\1/p' <<<"$C")")"
[ "$P1" != x ] && [ "$F1" != x ] || { echo "post109: snap2's counts could not be read ($C)"; exit 2; }
DH=""; DS=""
if [ "$MODE" = record ]; then
  [ -s "$REC/declared.txt" ] || { echo "post109: the record has no declaration ($REC/declared.txt)"; exit 2; }
  DH="$(kv "$REC/declared.txt" HARNESS_SHA256)"; DS="$(kv "$REC/declared.txt" SCRIPT_SHA256)"
  [ "$(kv "$REC/declared.txt" SNAP2)" = "$SNAP2" ] || { echo "post109: the record was declared on snap2 $(kv "$REC/declared.txt" SNAP2), not $SNAP2"; exit 2; }
fi
SP=$P1; SF=$F1; MISSING=""; LAST=""; HS=""; SS=""; PRE=""; BAD=""; PREVS=snap2
TABLE="$(printf '%-6s %8s %8s %8s %8s  %s\n' step passed failed PASS FAILN started-from)"
TABLE="$TABLE"$'\n'"$(printf '%-6s %8s %8s %8s %8s  %s' 'part 1' "$P1" "$F1" "$P1" "$F1" 'chain2 (snap2)')"
bad() { BAD="${BAD:+$BAD; }$1"; }
for S in $STEPS; do
  R="$REC/step-$S.done"
  if [ ! -e "$R" ]; then [ -n "$MISSING" ] || MISSING="$S"; continue; fi
  [ -z "$MISSING" ] || { echo "post109: step $S has a record but $MISSING before it has none — the records are not a sequence"; exit 2; }
  a="$(num "$(kv "$R" STEP_PASSED)")"; b="$(num "$(kv "$R" STEP_FAILED)")"
  [ "$a" != x ] && [ "$b" != x ] || { echo "post109: step $S's record holds no counts"; exit 2; }
  SP=$((SP + a)); SF=$((SF + b)); LAST="$R"
  [ "$S" != 109.0 ] || PRE="$(kv "$R" FAIL_PRE109)"
  h="$(kv "$R" HARNESS_SHA256)"; s="$(kv "$R" SCRIPT_SHA256)"
  [ -z "$HS" ] && HS="$h"; [ -z "$SS" ] && SS="$s"
  [ "$h" = "$HS" ] && [ "$s" = "$SS" ] || bad "$S: harness or script differs from $( [ "$MODE" = record ] && echo "the first record's" || echo "P2.1's")"
  [ "$MODE" != record ] || { [ "$h" = "$DH" ] && [ "$s" = "$DS" ]; } || bad "$S: harness or script not the declared ones"
  [ "$(kv "$R" MODE)" = "$MODE" ] || bad "$S: MODE $(kv "$R" MODE)"
  [ "$MODE" != record ] || [ "$(kv "$R" SCRIPT_SOURCE)" = committed ] || bad "$S: SCRIPT_SOURCE $(kv "$R" SCRIPT_SOURCE)"
  [ -z "$(kv "$R" SCRIPT_CHANGED_SINCE_109_0A)" ] || bad "$S: the script changed while the step ran"
  [ "$(kv "$R" STARTED_FROM_STEP)" = "$PREVS" ] || bad "$S: started from $(kv "$R" STARTED_FROM_STEP), not $PREVS"
  lf="$(kv "$R" LOG_SHA256_FINAL)"
  if [ -z "$lf" ]; then bad "$S: no LOG_SHA256_FINAL"
  elif [ "$(sha256sum < "$LOGS/step-$S.log" 2>/dev/null | cut -c1-64)" != "$lf" ]; then bad "$S: its log is not the one its record names"; fi
  PREVS="$S"
  TABLE="$TABLE"$'\n'"$(printf '%-6s %8s %8s %8s %8s  %s' "$S" "$a" "$b" "$(kv "$R" PASS)" "$(kv "$R" FAILN)" "$(kv "$R" STARTED_FROM_STEP)")"
done
[ -n "$LAST" ] || { echo "post109: no step has a record yet"; exit 3; }
CP_="$(kv "$LAST" PASS)"; CF_="$(kv "$LAST" FAILN)"
AGREE="$( [ "$CP_" = "$SP" ] && [ "$CF_" = "$SF" ] && echo agree || echo "DISAGREE (the last record's cumulative PASS=$CP_ FAILN=$CF_)")"
if [ "$MODE" = record ] && [ -n "$BAD" ]; then echo "post109: not a record — $BAD"; exit 2; fi
{
  echo "5.18.109's rehearsal ($MODE), from its records — $(date -u +%FT%TZ)"
  printf '%s\n' "$TABLE"
  echo "the two readings of the total: $AGREE"
  [ -z "$BAD" ] || echo "development only — the record's checks would refuse: $BAD"
  if [ -n "$MISSING" ]; then
    echo "RESULT (PARTIAL — no record from step $MISSING on): $SP passed, $SF failed — of them ${PRE:-?} before 5.18.109's own sections$( [ -n "$PRE" ] && echo ", $((SF - PRE)) since")"
  else
    echo "RESULT: $SP passed, $SF failed — of them ${PRE:-?} before 5.18.109's own sections (the chain's and 5.18.108's own), $( [ -n "$PRE" ] && echo "$((SF - PRE))" || echo "?") since"
  fi
} > "$REC/RESULT.txt.tmp" && mv -f "$REC/RESULT.txt.tmp" "$REC/RESULT.txt"
cat "$REC/RESULT.txt"
[ "$AGREE" = agree ] || exit 1
[ -z "$MISSING" ] || { echo "post109: nothing copied into the worktree — the sequence is not finished (step $MISSING has no record)"; exit 3; }
# the last step is recorded: the record's files into the worktree, for the engineer to commit (this script commits nothing)
DEST="$WT/wip/rehearsal-5.18.109/record/$MODE"
[ ! -e "$DEST" ] || [ -z "$(ls -A "$DEST" 2>/dev/null)" ] || { echo "post109: $DEST already holds files — move them aside first; a record's files are never overwritten"; exit 2; }
mkdir -p "$DEST" || { echo "post109: $DEST could not be made"; exit 2; }
for S in $STEPS; do
  cp "$REC/step-$S.done" "$DEST/" || { echo "post109: step-$S.done could not be copied"; exit 2; }
  if [ -s "$OUTD/step-$S.log-tail.txt" ]; then cp "$OUTD/step-$S.log-tail.txt" "$DEST/"; else tail -n 40 "$LOGS/step-$S.log" > "$DEST/step-$S.log-tail.txt"; fi
done
[ "$MODE" != record ] || cp "$REC/declared.txt" "$DEST/"
cp "$REC/RESULT.txt" "$DEST/"
echo "post109: the record's files are in $DEST ($(ls -1 "$DEST" | grep -c .) files) — for the engineer to read and commit"
exit 0
