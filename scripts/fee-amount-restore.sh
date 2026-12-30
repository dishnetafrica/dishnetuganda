#!/usr/bin/env bash
#
# fee-amount-restore.sh — puts the interim sentence of 11 Dec back into the three tax settings that
# scripts/fee-amount-now.sh gave the Regulatory Fee's amount. Its own command: never run it together with fee-amount-now.sh.
#
#   cd /opt/dishnet && bash scripts/fee-amount-restore.sh
#
# The sentence it puts back (no amount):
#
#   Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee,
#   charged on top of the kit price.
#
# It shows the three settings now; each must hold fee-amount-now.sh's sentence. Then it asks you to type RESTORE:
# anything else stops it with nothing changed. Each setting is read back. Run it before any rollback of 5.18.108, which
# expects the interim sentence. (scripts/tax-wording-restore.sh, which goes back to the wording before 11 Dec, needs the
# interim sentence in place first.)
#
# The log: /root/dnb-sales/fee-amount-restore-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# Exit: 0 restored (or nothing to restore); 1 refused or failed (it says whether anything changed).
set -uo pipefail
umask 077

PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PHPF="$HERE/fee-amount.php"
TTY_IN="${DNB_TTY_IN:-/dev/tty}"
TTY_OUT="${DNB_TTY_OUT:-/dev/tty}"

refuse() { printf 'fee-amount-restore: REFUSED — %s. Nothing was changed.\n' "$*" | tee -a "${LOG:-/dev/null}" >&2; exit 1; }
[ "$#" -eq 0 ] || refuse "it takes no arguments"
[ -f "$PHPF" ] || refuse "scripts/fee-amount.php is missing beside this script"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/PluginConfig.php" </dev/null 2>/dev/null || refuse "no installed plugin at $IN_CONTAINER in the '$CONTAINER' container"
# 5.18.109 (root docs/80 §FW.3.2, FW-20): on 5.18.109 or later the three settings are fw-wording.sh's — this script would
# put the URA wording back without Part FW's sentence. It keeps working on 5.18.108 (3767406), where it was designed.
FAV="$(docker exec "$CONTAINER" php -r '$m=@json_decode((string)@file_get_contents($argv[1]),true); echo (string)($m["information"]["version"]??"");' "$IN_CONTAINER/manifest.json" 2>/dev/null </dev/null || true)"
if [ -n "$FAV" ] && [ "$(printf '%s\n%s\n' 5.18.109 "$FAV" | sort -V | head -n1)" = "5.18.109" ]; then
  printf 'fee-amount-restore: RETIRED on 5.18.109 (root docs/80 §FW.3.2): the wording is scripts/fw-wording.sh (--status, --restore). Nothing was changed.\n' >&2
  exit 1
fi
PDD="$(docker exec "$CONTAINER" php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" 2>/dev/null </dev/null || true)"
if [ -z "$PDD" ] && docker exec "$CONTAINER" test -f "$PLUGINS_IN/.$PLUGIN-data/plugin.sqlite3" </dev/null 2>/dev/null; then PDD="$PLUGINS_IN/.$PLUGIN-data"; fi
[ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse "the plugin's data directory could not be found beside the plugin"
docker exec "$CONTAINER" test -f "$PDD/plugin.sqlite3" </dev/null 2>/dev/null || refuse "no book at the data directory"
OWNER="$(docker exec "$CONTAINER" stat -c '%u:%g' "$PDD/plugin.sqlite3" 2>/dev/null </dev/null || true)"
case "$OWNER" in ''|*[!0-9:]*) refuse "the book's owner could not be read" ;; 0:*) refuse "the book is root's — this script never writes as root" ;; esac
if pgrep -f 'deploy-5\.18\.[0-9]+\.sh' >/dev/null 2>&1; then refuse "a deploy script is running"; fi
[ -r "$TTY_IN" ] && { : < "$TTY_IN" && : >> "$TTY_OUT"; } 2>/dev/null || refuse "it asks you to type RESTORE: run it in a terminal"

mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/fee-amount-restore-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"
say() { printf '%s\n' "$*" | tee -a "$LOG"; }
run() {   # the in-container part, as the book's owner; never as root
  docker exec -i -u "$OWNER" -e "DN_FA_MODE=$1" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$PHPF" 2>&1
}

say "== fee-amount-restore — $(date -u +%Y-%m-%dT%H:%M:%SZ) =="
say ""
say "1. The three settings now:"
ST="$(run status)"; RC=$?
printf '%s\n' "$ST" | grep -v '^STATE ' | tee -a "$LOG"
[ "$RC" -eq 0 ] || refuse "the settings could not be read"
STATE="$(printf '%s\n' "$ST" | sed -n 's/^STATE //p')"
case "$STATE" in
  interim) say ""; say "All three already hold the interim sentence: nothing to restore."; say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit 0 ;;
  amount:[1-9]*) ;;
  mixed) refuse "the three settings do not hold one sentence — send the log before anything else" ;;
  other) refuse "a setting holds a text fee-amount-now.sh did not write — send the log before anything else" ;;
  *)     refuse "the state could not be read" ;;
esac

say ""
say "2. The sentence put back, for all three:"
say "  Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price."
printf '\n  Type RESTORE to put it back into the three settings (anything else stops, with nothing changed): ' > "$TTY_OUT"
ANS=""; IFS= read -r ANS < "$TTY_IN" || ANS=""
if [ "$ANS" != "RESTORE" ]; then say "  answered something other than RESTORE: nothing was changed"; say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit 1; fi
say "  answered RESTORE"

say ""
say "3. Saving, then reading back:"
OUT="$(run restore)"; ARC=$?
printf '%s\n' "$OUT" | tee -a "$LOG"
say ""
say "4. The three settings after (a fresh read):"
ST2="$(run status)"
printf '%s\n' "$ST2" | grep -v '^STATE ' | tee -a "$LOG"
if [ "$ARC" -eq 0 ] && printf '%s\n' "$ST2" | grep -qx 'STATE interim'; then
  say ""; say "== restored: the assistant names the fee without its amount from its next reply =="; RC=0
else
  say ""; say "== NOT restored as intended: send the log before anything else =="; RC=1
fi
say ""
say "The log: $LOG — send it back with:  cat $LOG"
exit "$RC"
