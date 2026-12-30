#!/usr/bin/env bash
#
# qf-wording-switch-on.sh — 5.18.108's switch-on wording (root docs/77 §QF.16 step 6, §QF.8.2, §QF.15.3 QD25). Run as
# root on the host, in a terminal, on its own, only at §QF.16 step 6 — after both Part QF switches are on:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/qf-wording-switch-on.sh
#
# It saves §QF.8.2's two texts the assistant repeats — ai_fact_kit_taxes (the note under a kit price) and ai_fact_prices
# (the price fact) — so that they name the monthly Support Charges and say the Regulatory Fee comes on top of the kit
# price, as the full layout does. connection_quote_tax_line is not changed: the full layout does not read it.
#
# What it does, in order, and it stops at the first problem with nothing changed:
#   1. checks the installed plugin is 5.18.108 (its manifest, and its KitTaxNote::FEE_NOTE is this script's text) and
#      that no run of a deploy script is going;
#   2. shows the three tax settings, the two switches and the two Knowledge Base rows as lengths and sha256 only;
#   3. refuses unless both switches — quote_fees_enabled and connection_quote_full_enabled — read on, in the file the
#      assistant reads and in the store row the settings screens show (saving these texts under 5.18.107's layout is
#      the state root docs/77 §QF.8.2 forbids);
#   4. refuses if a kept copy already exists at /root/dnb-sales/qf-wording-kept.json (the restore renames it when it
#      runs);
#   5. asks you to type YES: anything else stops it with nothing changed and nothing kept;
#   6. keeps there, immediately before saving, the three texts in force and the two Knowledge Base rows (mode 600,
#      never overwritten, never shown), then saves the two texts and reads each back from the file and the store row.
# Then reword the two Knowledge Base rows on the AI Knowledge Base screen, as root docs/77 §QF.8.2 gives them:
# TBC_REGULATORY and TOTAL_TO_GET_CONNECTED. Their current texts are in the kept copy, for the restore.
# Only scripts/qf-wording-restore.sh puts the kept texts back: its own command, never run with this one.
# (scripts/tax-wording-restore.sh is NOT that restore: it brings back the texts of before 11 Dec, which say "UCC".)
#
# The log: /root/dnb-sales/qf-wording-switch-on-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# DNB_TTY_IN / DNB_TTY_OUT / DNB_SALES_LOG_DIR exist for the rehearsal only; never set them on the server.
# Exit: 0 saved (or already saved); 1 refused or failed (it says whether anything changed); 2 not confirmed.
# 5.18.109 (root docs/80 §FW.3.2, FW-19): RETIRED — kept as the record above; it refuses first, writes no log, reads nothing.
printf 'RETIRED in 5.18.109 (root docs/80 §FW.3.2) — the switch-on wording of 5.18.108 (FEE_NOTE) is retired, and Part FW writes its own sentence; use scripts/fw-wording.sh --status. Nothing was changed.\n' >&2; exit 1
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
WANT_VERSION="5.18.108"

refuse() { printf 'qf-wording-switch-on: REFUSED — %s. Nothing was changed.\n' "$*" | tee -a "${LOG:-/dev/null}" >&2; exit 1; }
[ "$#" -eq 0 ] || refuse "it takes no arguments"
[ -f "$PHPF" ] || refuse "scripts/qf-wording.php is missing beside this script"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
command -v pgrep >/dev/null 2>&1 || refuse "pgrep is not available here (it tells whether a deploy run is going)"
if pgrep -f 'deploy-5\.18\.[0-9]+\.sh' >/dev/null 2>&1; then refuse "a process naming a deploy script is running — wait for it to end"; fi
docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/PluginConfig.php" </dev/null 2>/dev/null || refuse "no installed plugin at $IN_CONTAINER in the '$CONTAINER' container"
VER="$(docker exec "$CONTAINER" php -r '$m=@json_decode((string)@file_get_contents($argv[1]),true); echo (string)($m["information"]["version"]??"");' "$IN_CONTAINER/manifest.json" 2>/dev/null </dev/null || true)"
[ "$VER" = "$WANT_VERSION" ] || refuse "the installed plugin is not $WANT_VERSION (its manifest reads '${VER:-nothing}') — the switch-on wording is for 5.18.108's full layout"
PDD="$(docker exec "$CONTAINER" php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" 2>/dev/null </dev/null || true)"
if [ -z "$PDD" ] && docker exec "$CONTAINER" test -f "$PLUGINS_IN/.$PLUGIN-data/plugin.sqlite3" </dev/null 2>/dev/null; then PDD="$PLUGINS_IN/.$PLUGIN-data"; fi
[ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse "the plugin's data directory could not be found beside the plugin"
docker exec "$CONTAINER" test -f "$PDD/plugin.sqlite3" </dev/null 2>/dev/null || refuse "no book at the data directory"
OWNER="$(docker exec "$CONTAINER" stat -c '%u:%g' "$PDD/plugin.sqlite3" 2>/dev/null </dev/null || true)"
case "$OWNER" in ''|*[!0-9:]*) refuse "the book's owner could not be read" ;; 0:*) refuse "the book is root's — this script never writes as root" ;; esac
[ -r "$TTY_IN" ] && { : < "$TTY_IN" && : >> "$TTY_OUT"; } 2>/dev/null || refuse "it asks you to type YES: run it in a terminal"

mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/qf-wording-switch-on-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"
say() { printf '%s\n' "$*" | tee -a "$LOG"; }
run() {   # the in-container part, as the book's owner; never as root
  docker exec -i -u "$OWNER" -e "DN_QW_MODE=$1" -e "DN_QW_KEPT=${2:-}" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$PHPF" 2>&1
}

say "== qf-wording-switch-on (root docs/77 §QF.16 step 6) — $(date -u +%Y-%m-%dT%H:%M:%SZ) — installed $VER =="
say ""
say "1. The settings now (lengths and sha256 only):"
ST="$(run status)"; RC=$?
printf '%s\n' "$ST" | grep -v '^STATE \|^SWITCHES \|^FEE_NOTE ' | tee -a "$LOG"
[ "$RC" -eq 0 ] || refuse "the settings could not be read"
STATE="$(printf '%s\n' "$ST" | sed -n 's/^STATE //p')"
SW="$(printf '%s\n' "$ST" | sed -n 's/^SWITCHES //p')"
FEE="$(printf '%s\n' "$ST" | sed -n 's/^FEE_NOTE //p')"
[ "$FEE" = "same" ] || refuse "the installed release's KitTaxNote::FEE_NOTE is not this script's ai_fact_kit_taxes text (it reads '${FEE:-nothing}') — this script is not for the release installed"
case "$SW" in
  on) say "  both switches read on, in the file and the store row" ;;
  *)  refuse "the two switches do not both read on in the file and the store row (they read '${SW:-nothing}'): root docs/77 §QF.16 step 5 comes first" ;;
esac
case "$STATE" in
  saved) say ""; say "The two texts already are the switch-on texts: nothing to do."; say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit 0 ;;
  mixed) refuse "only one of the two texts is the switch-on text — send the log before anything else" ;;
  interim|other) ;;
  *) refuse "the state could not be read" ;;
esac

[ -e "$KEPT" ] && refuse "a kept copy already exists at $KEPT — this script never overwrites one. If the texts were restored, the restore renamed it; send the log before anything else"

say ""
say "2. The two texts to save:"
say "  ai_fact_kit_taxes: The kit price includes URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price; its amount is in our price list."
say "  ai_fact_prices:    All our prices include all taxes. Every kit we sell carries a one-time Regulatory Fee, the kit's registration fee, and its plan carries monthly Support Charges; their amounts are in the price list."
say "  connection_quote_tax_line stays as it is."
printf '\n  Type YES to save them (anything else stops, with nothing changed): ' > "$TTY_OUT"
ANS=""; IFS= read -r ANS < "$TTY_IN" || ANS=""
if [ "$ANS" != "YES" ]; then say "  answered something other than YES: nothing was changed, and nothing was kept"; say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit 2; fi
say "  answered YES"

say ""
say "3. The copy of what is in force, immediately before saving:"
[ -e "$KEPT" ] && refuse "a kept copy appeared at $KEPT while it waited — send the log before anything else"
NOWJ="$(run keep)" || refuse "the current values could not be read for the copy"
printf '%s\n' "$NOWJ" | head -1 | grep -q '"values":{' || refuse "the current values could not be read for the copy"
( umask 077; set -o noclobber; printf '%s\n' "$NOWJ" | head -1 > "$KEPT" ) && chmod 600 "$KEPT" || refuse "the copy could not be written to $KEPT"
say "  kept at $KEPT (mode $(stat -c %a "$KEPT")): the three texts and the two Knowledge Base rows; their text is not shown here"
say "  what the copy holds:"
DESC="$(run describe "$(base64 -w0 < "$KEPT")")" || { rm -f "$KEPT"; refuse "the copy just written could not be read back (it was removed again)"; }
printf '%s\n' "$DESC" | tee -a "$LOG"

say ""
say "4. Saving, then reading back:"
OUT="$(run apply)"; ARC=$?
printf '%s\n' "$OUT" | tee -a "$LOG"
say ""
say "5. The settings after (a fresh read):"
ST2="$(run status)"
printf '%s\n' "$ST2" | grep -v '^STATE \|^SWITCHES \|^FEE_NOTE ' | tee -a "$LOG"
if [ "$ARC" -eq 0 ] && printf '%s\n' "$ST2" | grep -q '^STATE saved$'; then
  say ""
  say "== saved: the assistant uses the two texts from its next reply =="
  say "Now reword the two Knowledge Base rows on the AI Knowledge Base screen, as root docs/77 §QF.8.2 gives them:"
  say "  TBC_REGULATORY and TOTAL_TO_GET_CONNECTED."
  say "The texts in force before are kept at $KEPT. Only scripts/qf-wording-restore.sh puts them back (its own command;"
  say "it asks you to type RESTORE). Before a rollback, root docs/77 §QF.15.3 QD14's order: the full switch off, the fees"
  say "switch off, then that restore."
  RC=0
else
  say ""
  say "== NOT saved as intended: send the log before anything else. What was in force is kept at $KEPT =="
  RC=1
fi
say ""
say "The log: $LOG — send it back with:  cat $LOG"
exit "$RC"
