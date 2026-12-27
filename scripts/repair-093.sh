#!/usr/bin/env bash
#
# repair-093.sh — migration 093 put whole again, when a 5.18.109 deploy reads it NOT WHOLE after the copy (root
# docs/81 §R.6.5 RD35). Nothing in 5.18.109 reads 093's table or column (Parts H and N, which will, ship later), so a
# 093 that is not whole stops no reply — but the plugin's runner never runs a recorded file again, and every later
# deploy refuses a 093 that is not whole. This puts it right without a rollback (a rollback cannot repair it). Run as
# root on the host, on its own, only when the deploy's summary or its --after-only names this script:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/repair-093.sh --status
#
# Two ways to run it, each its own command:
#   bash scripts/repair-093.sh --status    read only: where 093 stands (WHOLE, NOT_RUN, REPAIRABLE or UNREPAIRABLE)
#   bash scripts/repair-093.sh             the repair (asks you to type REPAIR)
#
# WHOLE is the deploy's own whole (its mg093 reading; review R1, 20 Dec): 093 in the runner's ledger once, with the
# installed file's md5, as the ledger's last row and with no row after it; its five objects and its column (type,
# flags, default) exactly as the installed 017 and 093 make them on an empty database; its self-check row 6 of 6.
#
# The repair, in order; it stops at the first problem and says what it changed (normally nothing):
#   1. checks that 5.18.109 is installed — or 5.18.108, where a rollback left 093's file on disk (a later redeploy's
#      MG-G1 refuses a 093 that is not whole and names this script) — with 093 exactly as the release carries it,
#      that no deploy is running, and that no other repair-093 is (a lock on repair-093.lock in the log folder, held
#      until this run ends, however it ends; --status reads only and takes none; review 2, N2);
#   2. reads where 093 stands. It repairs only REPAIRABLE: the ledger as above, every object of 093 that exists
#      exactly as 093 makes it, and some missing. A ledger that records 093 otherwise (other bytes, twice, not last,
#      or a row after it) is UNREPAIRABLE, because this script never changes the ledger; so is anything of 093 in
#      another shape, recorded or not. NOT_RUN is a ledger without 093 and nothing of it in another shape, which the
#      runner completes at its next boot (review 2, N1);
#   3. asks you to type REPAIR, checks again that no deploy is running, then makes a backup of the book beside it in
#      the plugin's data folder (VACUUM INTO, checked), only where that folder has twice the book's size plus 64 MiB
#      free;
#   4. checks again that no deploy is running, then runs 093's own statements again in one transaction, as the book's
#      owner (never as root): what exists is left as it is, what is missing is made, and 093's self-check row is
#      written unless it is there — read under the write lock, so a repair another session committed while this one
#      waited is seen (review 2, N2). It reads back inside the transaction and rolls everything back unless 093 is
#      whole; then it reads back again.
# It never changes the runner's ledger (_migrations), never alters an object that exists, and refuses one that exists
# in another shape (UNREPAIRABLE: send the log). It prints words and counts only — no phone, no name, no amount.
# Where 093 reads WHOLE, or has not run yet, it names the next step by the installed version (review R3, S3): under
# 5.18.109 the deploy's --after-only; under 5.18.108 the 5.18.109 deploy again, its --check first, each its own command.
#
# The log: /root/dnb-5.18.109/repair-093-<mode>-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# Beside it, repair-093.lock (empty, mode 600) is the repair's lock: a lock is held only while a repair runs.
# Exit: 0 done, or nothing to do; 1 refused or failed (it says whether anything changed); 2 a wrong argument.
set -uo pipefail
umask 077

PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_REPAIR_LOG_DIR:-/root/dnb-5.18.109}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$HERE/.." && pwd)"
PHPF="$HERE/repair-093.php"
TTY_IN="${DNB_TTY_IN:-/dev/tty}"
TTY_OUT="${DNB_TTY_OUT:-/dev/tty}"
MIG093_SHA256="0f5f6675a481bd81fe791d8043b3cb3fe2d278a97d86bf2a9aefe38bfcd21d77"   # 093 as 5.18.109 carries it
LOG=""                           # set once the log file exists; from then on every refusal names it (review R5)
CHANGED="Nothing was changed."   # what a refusal says was changed; said again once the backup exists

MODE="repair"
case "${1:-}" in
  "") ;;
  --status) MODE="status" ;;
  *) printf 'repair-093: unknown argument "%s" — none or --status\n' "$1" >&2; exit 2 ;;
esac
[ "$#" -le 1 ] || { printf 'repair-093: one argument at most\n' >&2; exit 2; }

refuse() {
  printf 'repair-093: REFUSED — %s. %s\n' "$*" "$CHANGED" | tee -a "${LOG:-/dev/null}" >&2
  [ -z "$LOG" ] || printf '\nThe log: %s — send it back with:  cat %s\n' "$LOG" "$LOG" | tee -a "$LOG" >&2
  exit 1
}
deploying() { pgrep -f 'deploy-5\.18\.[0-9]+\.sh' >/dev/null 2>&1; }   # a deploy script running, by its command line
[ -f "$PHPF" ] || refuse "scripts/repair-093.php is missing beside this script"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/MigrationRunner.php" </dev/null 2>/dev/null || refuse "no installed plugin at $IN_CONTAINER in the '$CONTAINER' container"
PDD="$(docker exec "$CONTAINER" php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" 2>/dev/null </dev/null || true)"
if [ -z "$PDD" ] && docker exec "$CONTAINER" test -f "$PLUGINS_IN/.$PLUGIN-data/plugin.sqlite3" </dev/null 2>/dev/null; then PDD="$PLUGINS_IN/.$PLUGIN-data"; fi
[ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse "the plugin's data directory could not be found beside the plugin"
docker exec "$CONTAINER" test -f "$PDD/plugin.sqlite3" </dev/null 2>/dev/null || refuse "no book at the data directory"
OWNER="$(docker exec "$CONTAINER" stat -c '%u:%g' "$PDD/plugin.sqlite3" 2>/dev/null </dev/null || true)"
case "$OWNER" in ''|*[!0-9:]*) refuse "the book's owner could not be read" ;; 0:*) refuse "the book is root's — this script never writes as root" ;; esac
VER="$(docker exec "$CONTAINER" php -r '$m=@json_decode((string)@file_get_contents($argv[1]),true); echo (string)($m["information"]["version"]??"");' "$IN_CONTAINER/manifest.json" 2>/dev/null </dev/null || true)"
case "$VER" in 5.18.109|5.18.108) ;; *) refuse "the installed plugin is neither 5.18.109 nor 5.18.108 (it reads '${VER:-unreadable}'): this repairs 5.18.109's migration 093 only — under 5.18.109, or under 5.18.108 where a rollback left 093's file on disk" ;; esac
SUM="$(docker exec "$CONTAINER" sha256sum "$IN_CONTAINER/migrations/093_price_hi_lead_ask.sql" 2>/dev/null </dev/null | cut -c1-64 || true)"
[ "$SUM" = "$MIG093_SHA256" ] || refuse "the installed migrations/093_price_hi_lead_ask.sql is not the one 5.18.109 carries"
if [ "$MODE" = "repair" ]; then
  if deploying; then refuse "a deploy script is running"; fi
  [ -r "$TTY_IN" ] && { : < "$TTY_IN" && : >> "$TTY_OUT"; } 2>/dev/null || refuse "it asks you to type a word: run it in a terminal"
fi

mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
if [ "$MODE" = "repair" ]; then
  # One repair at a time (review 2, N2): an exclusive lock on a file in the log folder, taken before this run's log is
  # made (a second run in the same second would reuse that log's name) and held on descriptor 9 until this script
  # ends; what it starts inherits it, and its end, however it ends, releases it. The file stays, empty.
  command -v flock >/dev/null 2>&1 || refuse "flock is not available here"
  exec 9>>"$LOG_DIR/repair-093.lock" || refuse "the lock file $LOG_DIR/repair-093.lock could not be opened"
  flock -n 9 || refuse "another repair-093 is running (it holds $LOG_DIR/repair-093.lock): let it end — it says what it changed — then run this again"
fi
LOGF="$LOG_DIR/repair-093-$MODE-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOGF" ) && chmod 600 "$LOGF" || refuse "the log file $LOGF could not be made"
LOG="$LOGF"
say() { printf '%s\n' "$*" | tee -a "$LOG"; }
run() {   # the in-container half, as the book's owner; never as root
  docker exec -i -u "$OWNER" -e "DN_R093_MODE=$1" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$PHPF" 2>&1
}
finish() { say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit "$1"; }
# The next step, keyed on the installed version (review R3, S3): each command alone on its own line, with its own log,
# and never a rollback beside it.
AFTER_CMD="cd $REPO && bash scripts/deploy-5.18.109.sh --after-only 2>&1 | ( umask 077; exec tee $LOG_DIR/after-\$(date -u +%Y%m%dT%H%M%SZ).log )"
CHECK_CMD="cd $REPO && bash scripts/deploy-5.18.109.sh --check --redeploy 2>&1 | ( umask 077; exec tee $LOG_DIR/check-\$(date -u +%Y%m%dT%H%M%SZ).log )"
REDEPLOY_CMD="cd $REPO && bash scripts/deploy-5.18.109.sh --redeploy 2>&1 | ( umask 077; exec tee $LOG_DIR/redeploy-\$(date -u +%Y%m%dT%H%M%SZ).log )"
next_step() {
  say ""
  if [ "$VER" = "5.18.109" ]; then
    say "Next, its own command: the 5.18.109 deploy's --after-only again; it judges 093 itself:"
    say "    $AFTER_CMD"
  else
    say "5.18.108 is installed: a rollback left 093's file on disk, and the 5.18.109 deploy's --after-only refuses while"
    say "5.18.108 is live. Next, the 5.18.109 deploy again; its MG-G1 reads 093 itself. Two commands, one at a time:"
    say "  first its --check with --redeploy, which stops before the backup and changes nothing:"
    say "    $CHECK_CMD"
    say "  then, only once that --check reads GO, the deploy itself (with any flag that --check names):"
    say "    $REDEPLOY_CMD"
  fi
}

say "== repair-093 $MODE — $(date -u +%Y-%m-%dT%H:%M:%SZ) — installed $VER, 093 as the release carries it =="
say ""
say "1. Where 093 stands in the book:"
ST="$(run status)"; RC=$?
printf '%s\n' "$ST" | grep -v '^VERDICT ' | tee -a "$LOG"
V="$(printf '%s\n' "$ST" | sed -n 's/^VERDICT //p')"
[ "$RC" -eq 0 ] && [ -n "$V" ] || refuse "where 093 stands could not be read — send the log"
say ""
case "$V" in
  WHOLE)   say "093 is WHOLE: nothing to repair."; next_step; finish 0 ;;
  NOT_RUN) say "093 has NOT RUN in this book yet: the plugin's own runner applies it the next time the plugin starts"
           say "(open any plugin page in uCRM). Nothing to repair here. Once a plugin page has opened, run --status here"
           say "again: it should then read WHOLE."; next_step; finish 0 ;;
  UNREPAIRABLE) say "093 is UNREPAIRABLE by this script: something of it exists in another shape, or the runner's ledger"
           say "records it otherwise than the installed file (the lines above say which). This script never changes the"
           say "ledger and never alters what exists. Nothing was changed."
           say "Do not roll back for this. Send the log."; finish 1 ;;
  REPAIRABLE) say "093 is REPAIRABLE: recorded by the runner from the installed file, part of it missing, nothing of it"
           say "in another shape." ;;
  *)       refuse "an unknown verdict — send the log" ;;
esac
if [ "$MODE" = "status" ]; then say ""; say "== read only: nothing was changed =="; finish 0; fi

printf '\n  Type REPAIR to back up the book and put 093 whole (anything else stops, with nothing changed): ' > "$TTY_OUT"
ANS=""; IFS= read -r ANS < "$TTY_IN" || ANS=""
if [ "$ANS" != "REPAIR" ]; then say "  answered something other than REPAIR: nothing was changed"; finish 1; fi
say "  answered REPAIR"
say ""
say "2. The backup:"
# a deploy started while the question waited is refused here, before anything is written (review R6)
if deploying; then refuse "a deploy script is running: it started after this script's first check"; fi
BO="$(run backup)"; BRC=$?
printf '%s\n' "$BO" | grep -vE '^(BACKUP|LEFT) ' | tee -a "$LOG"
BNAME="$(printf '%s\n' "$BO" | sed -n 's/^BACKUP //p')"
if [ "$BRC" -ne 0 ] || [ -z "$BNAME" ]; then
  LEFT="$(printf '%s\n' "$BO" | sed -n 's/^LEFT //p')"
  [ -z "$LEFT" ] || CHANGED="The book was not changed, but what the failed copy left could not be removed from the data folder: $LEFT."
  refuse "the backup could not be made"
fi
CHANGED="The book was not changed; the backup made in step 2, $BNAME, stays in the data folder."
say ""
say "3. The repair, in one transaction, then read back:"
if deploying; then refuse "a deploy script is running: it started after this script's checks, while the backup was made"; fi
RO="$(run repair)"; RRC=$?
printf '%s\n' "$RO" | grep -vE '^(VERDICT |COMMITTED$)' | tee -a "$LOG"
V2="$(printf '%s\n' "$RO" | sed -n 's/^VERDICT //p')"
say ""
if [ "$RRC" -eq 0 ] && [ "$V2" = "WHOLE" ]; then
  say "== 093 is WHOLE. The backup from step 2, $BNAME, stays in the data folder. =="; next_step; finish 0
fi
# what step 3 changed: the PHP prints COMMITTED the moment its COMMIT returns, and nothing else commits (review R5)
if printf '%s\n' "$RO" | grep -qx 'COMMITTED'; then
  say "== NOT repaired as far as this script can tell: the repair was committed, but the read-back after it does not"
  say "read WHOLE (${V2:-it stopped before its verdict}). The backup from step 2, $BNAME, stays in the data folder. Send"
  say "the log before anything else. Do not roll back for this. =="
else
  say "== NOT repaired: nothing was committed, so the book is as it was before this step. The backup from step 2,"
  say "$BNAME, stays in the data folder. Send the log before anything else. Do not roll back for this. =="
fi
finish 1
