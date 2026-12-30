#!/usr/bin/env bash
#
# qf-wording-restore.sh — ONLY IF NEEDED (before a rollback of 5.18.108, or by the owner's decision): puts back the
# three tax texts that scripts/qf-wording-switch-on.sh kept in /root/dnb-sales/qf-wording-kept.json — ai_fact_kit_taxes,
# ai_fact_prices and connection_quote_tax_line, as they were just before the switch-on wording was saved (QF-O12's
# interim sentence of 11 Dec, unless they were changed since). Root docs/77 §QF.15.3 QD14, QD25. Run as root on the
# host, in a terminal, on its own — never pasted with any other command:
#
#   cd /opt/dishnet && bash scripts/qf-wording-restore.sh
#
# Before a rollback, QD14's order: connection_quote_full_enabled 0, then quote_fees_enabled 0, then this. It runs on
# the 5.18.108 tree and on 5.18.107's (771a3c1) alike. It refuses while a run of a deploy script is going: if it is the
# rollback waiting at its ROLLBACK question, answer anything but ROLLBACK there — nothing has been changed by it — then
# run this, then the rollback again.
#
# It shows the three texts now and what the copy holds (lengths and sha256 only), then asks you to type RESTORE:
# anything else stops it with nothing changed. A text that was absent before is cleared again. Each is read back from
# the file the assistant reads and the store row the settings screens show. After a restore the copy is renamed
# qf-wording-kept-restored-<UTC>.json (mode 600), so a later switch-on keeps a fresh one. The two Knowledge Base rows
# (TBC_REGULATORY, TOTAL_TO_GET_CONNECTED) are the owner's to put back on the AI Knowledge Base screen: their earlier
# texts are in that renamed file, on this server only — never sent anywhere.
# (scripts/tax-wording-restore.sh is NOT this restore: it brings back the texts of before 11 Dec, which say "UCC".)
#
# The log: /root/dnb-sales/qf-wording-restore-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# DNB_TTY_IN / DNB_TTY_OUT / DNB_SALES_LOG_DIR exist for the rehearsal only; never set them on the server.
# Exit: 0 restored; 1 refused or failed (it says whether anything changed); 2 not confirmed (nothing changed).
# 5.18.109 (root docs/80 §FW.3.2, FW-19): RETIRED — kept as the record above; it refuses first, writes no log, reads nothing.
printf 'RETIRED in 5.18.109 (root docs/80 §FW.3.2) — it would put the switch-on texts of 5.18.108 back over the sentence of Part FW; use scripts/fw-wording.sh --status. Nothing was changed.\n' >&2; exit 1
set -uo pipefail
umask 077

PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PHPF="$HERE/qf-wording.php"
KEPT="$LOG_DIR/qf-wording-kept.json"
TTY_IN="${DNB_TTY_IN:-/dev/tty}"
TTY_OUT="${DNB_TTY_OUT:-/dev/tty}"

refuse() { printf 'qf-wording-restore: REFUSED — %s. Nothing was changed.\n' "$*" | tee -a "${LOG:-/dev/null}" >&2; exit 1; }
[ "$#" -eq 0 ] || refuse "it takes no arguments"
[ -f "$PHPF" ] || refuse "scripts/qf-wording.php is missing beside this script"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
command -v pgrep >/dev/null 2>&1 || refuse "pgrep is not available here (it tells whether a deploy run is going)"
if pgrep -f 'deploy-5\.18\.[0-9]+\.sh' >/dev/null 2>&1; then refuse "a process naming a deploy script is running (a run of it, or a program showing that file). If it is the rollback waiting at its ROLLBACK question, answer anything but ROLLBACK there — nothing has been changed by it — then run this, then the rollback again"; fi
[ -f "$KEPT" ] || refuse "there is no kept copy at $KEPT (qf-wording-switch-on.sh has not saved anything, or it was restored already)"
docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/PluginConfig.php" </dev/null 2>/dev/null || refuse "no installed plugin at $IN_CONTAINER in the '$CONTAINER' container"
VER="$(docker exec "$CONTAINER" php -r '$m=@json_decode((string)@file_get_contents($argv[1]),true); echo (string)($m["information"]["version"]??"");' "$IN_CONTAINER/manifest.json" 2>/dev/null </dev/null || true)"
case "$VER" in 5.18.108|5.18.107) ;; *) refuse "the installed plugin is neither 5.18.108 nor 5.18.107 (its manifest reads '${VER:-nothing}')" ;; esac
PDD="$(docker exec "$CONTAINER" php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" 2>/dev/null </dev/null || true)"
if [ -z "$PDD" ] && docker exec "$CONTAINER" test -f "$PLUGINS_IN/.$PLUGIN-data/plugin.sqlite3" </dev/null 2>/dev/null; then PDD="$PLUGINS_IN/.$PLUGIN-data"; fi
[ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse "the plugin's data directory could not be found beside the plugin"
docker exec "$CONTAINER" test -f "$PDD/plugin.sqlite3" </dev/null 2>/dev/null || refuse "no book at the data directory"
OWNER="$(docker exec "$CONTAINER" stat -c '%u:%g' "$PDD/plugin.sqlite3" 2>/dev/null </dev/null || true)"
case "$OWNER" in ''|*[!0-9:]*) refuse "the book's owner could not be read" ;; 0:*) refuse "the book is root's — this script never writes as root" ;; esac
[ -r "$TTY_IN" ] && { : < "$TTY_IN" && : >> "$TTY_OUT"; } 2>/dev/null || refuse "it asks you to type RESTORE: run it in a terminal"

mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/qf-wording-restore-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"
say() { printf '%s\n' "$*" | tee -a "$LOG"; }
run() {   # the in-container part, as the book's owner; never as root
  docker exec -i -u "$OWNER" -e "DN_QW_MODE=$1" -e "DN_QW_KEPT=${2:-}" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$PHPF" 2>&1
}
KB64="$(base64 -w0 < "$KEPT")" || refuse "the kept copy could not be read"

say "== qf-wording-restore (root docs/77 §QF.15.3 QD14, QD25) — $(date -u +%Y-%m-%dT%H:%M:%SZ) — installed $VER =="
say ""
say "1. The settings now (lengths and sha256 only):"
ST="$(run status)"; RC=$?
printf '%s\n' "$ST" | grep -v '^STATE \|^SWITCHES \|^FEE_NOTE ' | tee -a "$LOG"
[ "$RC" -eq 0 ] || refuse "the settings could not be read"
SW="$(printf '%s\n' "$ST" | sed -n 's/^SWITCHES //p')"
say ""
say "2. What the copy holds ($KEPT):"
DESC="$(run describe "$KB64")"; DRC=$?
printf '%s\n' "$DESC" | tee -a "$LOG"
[ "$DRC" -eq 0 ] || refuse "the kept copy could not be read as the switch-on kept it"
if [ "$VER" = "5.18.108" ] && [ "$SW" != "off" ]; then
  say ""
  say "  THE TWO PART QF SWITCHES DO NOT BOTH READ OFF ($SW). Before a rollback, QD14's order is: connection_quote_full_enabled 0,"
  say "  then quote_fees_enabled 0, then this restore. Outside a rollback this restore may run on its own; it is not refused for it."
fi

printf '\n  Type RESTORE to put the three kept texts back (anything else stops, with nothing changed): ' > "$TTY_OUT"
ANS=""; IFS= read -r ANS < "$TTY_IN" || ANS=""
if [ "$ANS" != "RESTORE" ]; then say "  answered something other than RESTORE: nothing was changed (the copy stays kept)"; say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit 2; fi
say "  answered RESTORE"

say ""
say "3. Restoring, then reading back:"
OUT="$(run restore "$KB64")"; ARC=$?
printf '%s\n' "$OUT" | tee -a "$LOG"
say ""
say "4. The settings after (a fresh read):"
run status | grep -v '^STATE \|^SWITCHES \|^FEE_NOTE ' | tee -a "$LOG"
if [ "$ARC" -eq 0 ]; then
  DONE="$LOG_DIR/qf-wording-kept-restored-$(date -u +%Y%m%dT%H%M%SZ).json"
  if mv -n "$KEPT" "$DONE" && [ ! -e "$KEPT" ] && [ -f "$DONE" ]; then chmod 600 "$DONE"; say ""; say "== restored. The copy is renamed $DONE (mode 600) =="
  else say ""; say "== restored, but the copy could not be renamed: a later switch-on will refuse until $KEPT is moved aside — send the log =="; fi
  say "Put the two Knowledge Base rows back on the AI Knowledge Base screen (TBC_REGULATORY, TOTAL_TO_GET_CONNECTED):"
  say "their earlier texts are in that file, on this server only."
  RC=0
else
  say ""
  say "== NOT restored as intended: send the log before anything else. The copy stays at $KEPT =="
  RC=1
fi
say ""
say "The log: $LOG — send it back with:  cat $LOG"
exit "$RC"
