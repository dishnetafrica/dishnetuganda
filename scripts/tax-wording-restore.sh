#!/usr/bin/env bash
#
# tax-wording-restore.sh — puts back the three tax sentences that scripts/tax-wording-now.sh replaced, from the copy it
# kept in /root/dnb-sales/tax-wording-kept.json. Its own command: never run it together with tax-wording-now.sh.
#
#   cd /opt/dishnet && bash scripts/tax-wording-restore.sh
#
# It shows the three settings now and what the copy holds (length and sha256 only), then asks you to type RESTORE:
# anything else stops it with nothing changed. A setting that was absent before is cleared again. Each is read back.
# Restoring brings the word "UCC" back, and with it the follow-ups the scan closes.
# After a restore the copy is renamed tax-wording-kept-restored-<UTC>.json, so a later run of tax-wording-now.sh keeps
# a fresh one.
#
# The log: /root/dnb-sales/tax-wording-restore-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# Exit: 0 restored; 1 refused or failed (it says whether anything changed).
# 5.18.109 (root docs/80 §FW.3.2, FW-19): RETIRED — kept as the record above; it refuses first, writes no log, reads nothing.
printf 'RETIRED in 5.18.109 (root docs/80 §FW.3.2) — it would put the UCC texts of before 11 Dec back into the three settings; use scripts/fw-wording.sh --status. Nothing was changed.\n' >&2; exit 1
set -uo pipefail
umask 077

PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PHPF="$HERE/tax-wording.php"
KEPT="$LOG_DIR/tax-wording-kept.json"
TTY_IN="${DNB_TTY_IN:-/dev/tty}"
TTY_OUT="${DNB_TTY_OUT:-/dev/tty}"

refuse() { printf 'tax-wording-restore: REFUSED — %s. Nothing was changed.\n' "$*" | tee -a "${LOG:-/dev/null}" >&2; exit 1; }
[ "$#" -eq 0 ] || refuse "it takes no arguments"
[ -f "$PHPF" ] || refuse "scripts/tax-wording.php is missing beside this script"
[ -f "$KEPT" ] || refuse "there is no kept copy at $KEPT (tax-wording-now.sh has not saved anything, or it was restored already)"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/PluginConfig.php" </dev/null 2>/dev/null || refuse "no installed plugin at $IN_CONTAINER in the '$CONTAINER' container"
PDD="$(docker exec "$CONTAINER" php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" 2>/dev/null </dev/null || true)"
if [ -z "$PDD" ] && docker exec "$CONTAINER" test -f "$PLUGINS_IN/.$PLUGIN-data/plugin.sqlite3" </dev/null 2>/dev/null; then PDD="$PLUGINS_IN/.$PLUGIN-data"; fi
[ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse "the plugin's data directory could not be found beside the plugin"
OWNER="$(docker exec "$CONTAINER" stat -c '%u:%g' "$PDD/plugin.sqlite3" 2>/dev/null </dev/null || true)"
case "$OWNER" in ''|*[!0-9:]*) refuse "the book's owner could not be read" ;; 0:*) refuse "the book is root's — this script never writes as root" ;; esac
[ -r "$TTY_IN" ] && { : < "$TTY_IN" && : >> "$TTY_OUT"; } 2>/dev/null || refuse "it asks you to type RESTORE: run it in a terminal"

mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/tax-wording-restore-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"
say() { printf '%s\n' "$*" | tee -a "$LOG"; }
B64="$(base64 -w0 < "$KEPT")"
run() { docker exec -i -u "$OWNER" -e "DN_TW_MODE=$1" -e "DN_TW_KEPT=$B64" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$PHPF" 2>&1; }

say "== tax-wording-restore — $(date -u +%Y-%m-%dT%H:%M:%SZ) =="
say ""
say "1. The three settings now:"
ST="$(run status)" || refuse "the settings could not be read"
printf '%s\n' "$ST" | grep -v '^STATE ' | tee -a "$LOG"
say ""
say "2. What the kept copy puts back:"
D="$(run describe)"; DRC=$?
printf '%s\n' "$D" | tee -a "$LOG"
[ "$DRC" -eq 0 ] || refuse "the kept copy could not be read"
printf '\n  Type RESTORE to put these back (anything else stops, with nothing changed): ' > "$TTY_OUT"
ANS=""; IFS= read -r ANS < "$TTY_IN" || ANS=""
if [ "$ANS" != "RESTORE" ]; then say "  answered something other than RESTORE: nothing was changed"; say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit 1; fi
say "  answered RESTORE"
say ""
say "3. Restoring, then reading back:"
OUT="$(run restore)"; RRC=$?
printf '%s\n' "$OUT" | tee -a "$LOG"
if [ "$RRC" -eq 0 ]; then
  DONE="$LOG_DIR/tax-wording-kept-restored-$(date -u +%Y%m%dT%H%M%SZ).json"
  mv "$KEPT" "$DONE" && say "" && say "== restored. The copy is now $DONE =="
  RC=0
else
  say ""; say "== NOT restored as intended: send the log. The copy stays at $KEPT =="
  RC=1
fi
say ""
say "The log: $LOG — send it back with:  cat $LOG"
exit "$RC"
