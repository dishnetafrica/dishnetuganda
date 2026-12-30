#!/usr/bin/env bash
#
# fw-wording.sh — Part FW's sentence, with the Regulatory Fee's amount, in the three tax settings the assistant repeats
# (root docs/80 §FW.3.2; the owner, 19 Dec 2026, O-10: "FW words with the amount"). Run as root on the host, on its own,
# right after 5.18.109 is deployed, whatever the two switches read:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/fw-wording.sh
#
# The sentence, for all three settings (ai_fact_kit_taxes, ai_fact_prices, connection_quote_tax_line):
#
#   Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee of UGX <amount>, paid on top of the
#   kit price.
#
# <amount> is read from uCRM when it runs — the price of the one product named exactly "Regulatory Fee", by
# scripts/fee-amount.php's own price reading — never typed. If that price changes in uCRM, run this again.
#
# Three ways to run it, each its own command:
#   bash scripts/fw-wording.sh             write the sentence (asks you to type YES)
#   bash scripts/fw-wording.sh --status    read only: what the three settings hold now
#   bash scripts/fw-wording.sh --restore   put back what the first write kept (asks you to type RESTORE)
#
# The write, in order; it stops at the first problem with nothing changed:
#   1. checks the installed plugin carries Part FW's sentence as its built-in kit note and quotation tax line (5.18.109),
#      and that no deploy is running;
#   2. shows the three settings: all three must hold one known text — the interim sentence of 11 Dec, the sentence of
#      19 Dec with an amount, an earlier wording that names UCC, Part FW's sentence (with or without an amount) — or all
#      three be absent; anything else stops it;
#   3. reads the Regulatory Fee's price from uCRM (GET only);
#   4. keeps what the three hold now in /root/dnb-sales/fw-wording-kept.json (mode 600, never overwritten), shows the
#      sentence and asks you to type YES;
#   5. saves it into the three settings in one write and reads each back, from the file the assistant reads and from the
#      store row the settings screens show.
#
# The log: /root/dnb-sales/fw-wording-<mode>-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# Exit: 0 done (or nothing to do); 1 refused or failed (it says whether anything changed); 2 a wrong argument.
set -uo pipefail
umask 077

PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PHPF="$HERE/fw-wording.php"
FAPHP="$HERE/fee-amount.php"
TTY_IN="${DNB_TTY_IN:-/dev/tty}"
TTY_OUT="${DNB_TTY_OUT:-/dev/tty}"
KEPT="$LOG_DIR/fw-wording-kept.json"

MODE="write"
case "${1:-}" in
  "") ;;
  --status) MODE="status" ;;
  --restore) MODE="restore" ;;
  *) printf 'fw-wording: unknown argument "%s" — none, --status or --restore\n' "$1" >&2; exit 2 ;;
esac
[ "$#" -le 1 ] || { printf 'fw-wording: one argument at most\n' >&2; exit 2; }

refuse() { printf 'fw-wording: REFUSED — %s. Nothing was changed.\n' "$*" | tee -a "${LOG:-/dev/null}" >&2; exit 1; }
[ -f "$PHPF" ] || refuse "scripts/fw-wording.php is missing beside this script"
[ -f "$FAPHP" ] || refuse "scripts/fee-amount.php is missing beside this script (it reads the price)"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/PluginConfig.php" </dev/null 2>/dev/null || refuse "no installed plugin at $IN_CONTAINER in the '$CONTAINER' container"
PDD="$(docker exec "$CONTAINER" php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" 2>/dev/null </dev/null || true)"
if [ -z "$PDD" ] && docker exec "$CONTAINER" test -f "$PLUGINS_IN/.$PLUGIN-data/plugin.sqlite3" </dev/null 2>/dev/null; then PDD="$PLUGINS_IN/.$PLUGIN-data"; fi
[ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse "the plugin's data directory could not be found beside the plugin"
docker exec "$CONTAINER" test -f "$PDD/plugin.sqlite3" </dev/null 2>/dev/null || refuse "no book at the data directory"
OWNER="$(docker exec "$CONTAINER" stat -c '%u:%g' "$PDD/plugin.sqlite3" 2>/dev/null </dev/null || true)"
case "$OWNER" in ''|*[!0-9:]*) refuse "the book's owner could not be read" ;; 0:*) refuse "the book is root's — this script never writes as root" ;; esac
COMMIT="$(docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit" 2>/dev/null </dev/null | tail -n1 | tr -cd '0-9a-f')"
if [ "$MODE" != "status" ]; then
  if pgrep -f 'deploy-5\.18\.[0-9]+\.sh' >/dev/null 2>&1; then refuse "a deploy script is running"; fi
  [ -r "$TTY_IN" ] && { : < "$TTY_IN" && : >> "$TTY_OUT"; } 2>/dev/null || refuse "it asks you to type a word: run it in a terminal"
fi

mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/fw-wording-$MODE-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"
say() { printf '%s\n' "$*" | tee -a "$LOG"; }
run() {   # the in-container part, as the book's owner; never as root
  docker exec -i -u "$OWNER" -e "DN_FW_MODE=$1" -e "DN_FW_PRICE=${2:-}" -e "DN_FW_KEPT=${3:-}" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$PHPF" 2>&1
}
price() { docker exec -i -u "$OWNER" -e "DN_FA_MODE=price" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$FAPHP" 2>&1; }
finish() { say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit "$1"; }

say "== fw-wording $MODE — $(date -u +%Y-%m-%dT%H:%M:%SZ) — installed ${COMMIT:-unknown} =="
say ""
say "1. The installed plugin:"
DO="$(run defaults)"
printf '%s\n' "$DO" | grep -v '^DEFAULTS ' | tee -a "$LOG"
DEFAULTS="$(printf '%s\n' "$DO" | sed -n 's/^DEFAULTS //p')"
say ""
say "2. The three settings now:"
ST="$(run status)"; RC=$?
printf '%s\n' "$ST" | grep -v '^STATE ' | tee -a "$LOG"
[ "$RC" -eq 0 ] || refuse "the settings could not be read"
STATE="$(printf '%s\n' "$ST" | sed -n 's/^STATE //p')"
if [ -f "$KEPT" ]; then say "  a kept copy exists: $KEPT"; else say "  no kept copy"; fi

if [ "$MODE" = "status" ]; then
  say ""; say "== read only: nothing was changed (state: $STATE) =="; finish 0
fi

if [ "$MODE" = "restore" ]; then
  [ -f "$KEPT" ] || refuse "there is no kept copy to put back ($KEPT)"
  KB="$(base64 -w0 < "$KEPT")"
  say ""
  say "3. What the kept copy holds:"
  DK="$(run describe "" "$KB")"; DRC=$?
  printf '%s\n' "$DK" | grep -v '^KEPT ' | tee -a "$LOG"
  [ "$DRC" -eq 0 ] || refuse "the kept copy could not be read"
  printf '\n  Type RESTORE to put these back into the three settings (anything else stops, with nothing changed): ' > "$TTY_OUT"
  ANS=""; IFS= read -r ANS < "$TTY_IN" || ANS=""
  if [ "$ANS" != "RESTORE" ]; then say "  answered something other than RESTORE: nothing was changed"; finish 1; fi
  say "  answered RESTORE"
  say ""
  say "4. Putting them back, then reading back:"
  OUT="$(run restore "" "$KB")"; ARC=$?
  printf '%s\n' "$OUT" | tee -a "$LOG"
  [ "$ARC" -eq 0 ] || { say ""; say "== NOT restored as intended: send the log before anything else =="; finish 1; }
  DONE="$LOG_DIR/fw-wording-kept-restored-$(date -u +%Y%m%dT%H%M%SZ).json"
  mv -n "$KEPT" "$DONE" && say "  the kept copy is now $DONE"
  say ""; say "== restored =="; finish 0
fi

# the write
[ "$DEFAULTS" = "fw" ] || refuse "the installed plugin does not carry Part FW's sentence: run this after 5.18.109 is deployed"
case "$STATE" in
  fw|fw:[1-9]*|amount:[1-9]*|interim|legacy|absent) ;;
  mixed) refuse "the three settings do not hold one text — send the log before anything else" ;;
  *)     refuse "a setting holds a text this script does not know — send the log before anything else" ;;
esac
say ""
say "3. The Regulatory Fee's price in uCRM (read only):"
PO="$(price)"; PRC=$?
printf '%s\n' "$PO" | grep -v '^PRICE ' | tee -a "$LOG"
PRICE="$(printf '%s\n' "$PO" | sed -n 's/^PRICE //p')"
[ "$PRC" -eq 0 ] && printf '%s' "$PRICE" | grep -Eq '^[1-9][0-9]{0,7}$' || refuse "the price could not be read from uCRM"
if [ "$STATE" = "fw:$PRICE" ]; then say ""; say "All three already carry Part FW's sentence with this amount: nothing to do."; finish 0; fi

AMT="$(printf '%s' "$PRICE" | sed ':a;s/\B[0-9]\{3\}\>/,&/;ta')"
say ""
say "4. The sentence, for all three:"
say "  Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee of UGX $AMT, paid on top of the kit price."
printf '\n  Type YES to save it into the three settings (anything else stops, with nothing changed): ' > "$TTY_OUT"
ANS=""; IFS= read -r ANS < "$TTY_IN" || ANS=""
if [ "$ANS" != "YES" ]; then say "  answered something other than YES: nothing was changed, nothing kept"; finish 1; fi
say "  answered YES"

say ""
say "5. Keeping what the three hold now:"
KO="$(run keep)"
KJ="$(printf '%s\n' "$KO" | sed -n 's/^KEEP //p' | base64 -d 2>/dev/null)"
[ -n "$KJ" ] || refuse "the current values could not be kept"
if [ -f "$KEPT" ]; then
  case "$STATE" in
    fw:[1-9]*) say "  the kept copy from the first write stays as it is: it holds what was there before Part FW's sentence" ;;
    *) if [ "$(cat "$KEPT")" = "$KJ" ]; then say "  the kept copy already holds exactly these: kept as it is"
       else refuse "a kept copy from an earlier run holds other values ($KEPT): run --restore first, or send the log"; fi ;;
  esac
else
  ( set -o noclobber; umask 077; printf '%s' "$KJ" > "$KEPT" ) 2>/dev/null || refuse "the kept copy could not be written"
  chmod 600 "$KEPT"; say "  kept in $KEPT (mode 600)"
fi
say ""
say "6. Saving, then reading back:"
OUT="$(run apply "$PRICE")"; ARC=$?
printf '%s\n' "$OUT" | tee -a "$LOG"
say ""
say "7. The three settings after (a fresh read):"
ST2="$(run status)"
printf '%s\n' "$ST2" | grep -v '^STATE ' | tee -a "$LOG"
if [ "$ARC" -eq 0 ] && printf '%s\n' "$ST2" | grep -qx "STATE fw:$PRICE"; then
  say ""; say "== saved: the assistant uses Part FW's sentence with the amount from its next reply =="
  say "Only 'bash scripts/fw-wording.sh --restore' puts the kept values back (its own command; it asks you to type RESTORE)."
  finish 0
fi
say ""; say "== NOT saved as intended: send the log before anything else =="
finish 1
