#!/usr/bin/env bash
#
# fee-amount-now.sh — the Regulatory Fee's amount in the three tax sentences the assistant repeats (owner, 19 Dec 2026:
# "Yes, add the amount now"; O-9 in root wip/build-5.18.109/owner-decisions.md). Run as root on the host, on its own:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/fee-amount-now.sh
#
# Why: the assistant's quotations name the one-time Regulatory Fee with no amount ("Every kit also carries the one-time
# Regulatory Fee, … charged on top of the kit price."), and their totals leave it out. Part FW (root docs/80, the next
# release) puts the fee on its own priced line inside the totals. Until then this puts the amount into the sentence:
#
#   Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee of UGX <amount>, the kit's
#   registration fee, charged on top of the kit price.
#
# <amount> is read from uCRM when it runs — the price of the one product named exactly "Regulatory Fee" — never typed.
# If that price changes in uCRM, run this again: it updates the sentence. The same sentence goes into all three settings
# (ai_fact_kit_taxes, ai_fact_prices, connection_quote_tax_line), as on 11 Dec, so the kit note is never printed twice.
# No release; the plugin is not touched. The totals still leave the fee out until Part FW.
#
# What it does, in order, and it stops at the first problem with nothing changed:
#   1. checks the installed plugin is 5.18.108 (3767406) and that no deploy is running;
#   2. shows the three settings: each must be the interim sentence of 11 Dec, or an earlier run's amount sentence;
#   3. reads the Regulatory Fee's price from uCRM (GET only): exactly one product of that name, a whole amount above 0;
#   4. shows the sentence and asks you to type YES: anything else stops it with nothing changed;
#   5. saves it into the three settings and reads each back, from the file the assistant reads and from the store row
#      the settings screens show.
# Only scripts/fee-amount-restore.sh puts the interim sentence back: its own command, never run with this one.
# Before any rollback of 5.18.108, run that restore first: the rollback expects the interim sentence.
#
# The log: /root/dnb-sales/fee-amount-now-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# Exit: 0 saved (or already saved); 1 refused or failed (it says whether anything changed).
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
WANT_COMMIT="3767406"

refuse() { printf 'fee-amount-now: REFUSED — %s. Nothing was changed.\n' "$*" | tee -a "${LOG:-/dev/null}" >&2; exit 1; }
[ "$#" -eq 0 ] || refuse "it takes no arguments"
[ -f "$PHPF" ] || refuse "scripts/fee-amount.php is missing beside this script"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/PluginConfig.php" </dev/null 2>/dev/null || refuse "no installed plugin at $IN_CONTAINER in the '$CONTAINER' container"
# 5.18.109 (root docs/80 §FW.3.2, FW-20): on 5.18.109 or later the three settings are fw-wording.sh's — this script would
# put the URA wording back without Part FW's sentence. It keeps working on 5.18.108 (3767406), where it was designed.
FAV="$(docker exec "$CONTAINER" php -r '$m=@json_decode((string)@file_get_contents($argv[1]),true); echo (string)($m["information"]["version"]??"");' "$IN_CONTAINER/manifest.json" 2>/dev/null </dev/null || true)"
if [ -n "$FAV" ] && [ "$(printf '%s\n%s\n' 5.18.109 "$FAV" | sort -V | head -n1)" = "5.18.109" ]; then
  printf 'fee-amount-now: RETIRED on 5.18.109 (root docs/80 §FW.3.2): the wording is scripts/fw-wording.sh (--status, --restore). Nothing was changed.\n' >&2
  exit 1
fi
PDD="$(docker exec "$CONTAINER" php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" 2>/dev/null </dev/null || true)"
if [ -z "$PDD" ] && docker exec "$CONTAINER" test -f "$PLUGINS_IN/.$PLUGIN-data/plugin.sqlite3" </dev/null 2>/dev/null; then PDD="$PLUGINS_IN/.$PLUGIN-data"; fi
[ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse "the plugin's data directory could not be found beside the plugin"
docker exec "$CONTAINER" test -f "$PDD/plugin.sqlite3" </dev/null 2>/dev/null || refuse "no book at the data directory"
OWNER="$(docker exec "$CONTAINER" stat -c '%u:%g' "$PDD/plugin.sqlite3" 2>/dev/null </dev/null || true)"
case "$OWNER" in ''|*[!0-9:]*) refuse "the book's owner could not be read" ;; 0:*) refuse "the book is root's — this script never writes as root" ;; esac
COMMIT="$(docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit" 2>/dev/null </dev/null | tail -n1 | tr -cd '0-9a-f')"
[ "${COMMIT:0:7}" = "$WANT_COMMIT" ] || refuse "the installed plugin is not 5.18.108 ($WANT_COMMIT); it reads '${COMMIT:-nothing}'"
if pgrep -f 'deploy-5\.18\.[0-9]+\.sh' >/dev/null 2>&1; then refuse "a deploy script is running"; fi
[ -r "$TTY_IN" ] && { : < "$TTY_IN" && : >> "$TTY_OUT"; } 2>/dev/null || refuse "it asks you to type YES: run it in a terminal"

mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/fee-amount-now-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"
say() { printf '%s\n' "$*" | tee -a "$LOG"; }
run() {   # the in-container part, as the book's owner; never as root
  docker exec -i -u "$OWNER" -e "DN_FA_MODE=$1" -e "DN_FA_PRICE=${2:-}" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$PHPF" 2>&1
}

say "== fee-amount-now — $(date -u +%Y-%m-%dT%H:%M:%SZ) — installed $COMMIT =="
say ""
say "1. The three settings now:"
ST="$(run status)"; RC=$?
printf '%s\n' "$ST" | grep -v '^STATE ' | tee -a "$LOG"
[ "$RC" -eq 0 ] || refuse "the settings could not be read"
STATE="$(printf '%s\n' "$ST" | sed -n 's/^STATE //p')"
case "$STATE" in
  interim|amount:[1-9]*) ;;
  mixed) refuse "the three settings do not hold one sentence — send the log before anything else" ;;
  other) refuse "a setting holds a text this script did not write — send the log before anything else" ;;
  *)     refuse "the state could not be read" ;;
esac

say ""
say "2. The Regulatory Fee's price in uCRM (read only):"
PO="$(run price)"; PRC=$?
printf '%s\n' "$PO" | grep -v '^PRICE ' | tee -a "$LOG"
PRICE="$(printf '%s\n' "$PO" | sed -n 's/^PRICE //p')"
[ "$PRC" -eq 0 ] && printf '%s' "$PRICE" | grep -Eq '^[1-9][0-9]{0,7}$' || refuse "the price could not be read from uCRM"
if [ "$STATE" = "amount:$PRICE" ]; then
  say ""; say "All three already carry the sentence with this amount: nothing to do."
  say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit 0
fi

AMT="$(printf '%s' "$PRICE" | sed ':a;s/\B[0-9]\{3\}\>/,&/;ta')"
say ""
say "3. The sentence, for all three:"
say "  Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee of UGX $AMT, the kit's registration fee, charged on top of the kit price."
printf '\n  Type YES to save it into the three settings (anything else stops, with nothing changed): ' > "$TTY_OUT"
ANS=""; IFS= read -r ANS < "$TTY_IN" || ANS=""
if [ "$ANS" != "YES" ]; then say "  answered something other than YES: nothing was changed"; say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit 1; fi
say "  answered YES"

say ""
say "4. Saving, then reading back:"
OUT="$(run apply "$PRICE")"; ARC=$?
printf '%s\n' "$OUT" | tee -a "$LOG"
say ""
say "5. The three settings after (a fresh read):"
ST2="$(run status)"
printf '%s\n' "$ST2" | grep -v '^STATE ' | tee -a "$LOG"
if [ "$ARC" -eq 0 ] && printf '%s\n' "$ST2" | grep -qx "STATE amount:$PRICE"; then
  say ""
  say "== saved: the assistant names the fee with its amount from its next reply =="
  say "Only scripts/fee-amount-restore.sh puts the interim sentence back (its own command; it asks you to type RESTORE)."
  RC=0
else
  say ""
  say "== NOT saved as intended: send the log before anything else =="
  RC=1
fi
say ""
say "The log: $LOG — send it back with:  cat $LOG"
exit "$RC"
