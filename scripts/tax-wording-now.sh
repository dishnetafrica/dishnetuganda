#!/usr/bin/env bash
#
# tax-wording-now.sh — the three tax sentences the assistant repeats, without the word "UCC" (owner, 11 Dec 2026).
# Run as root on the host, on its own:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/tax-wording-now.sh
#
# Why: the enquiry follow-up scan closes a chat when it contains "UCC" (a complaint word: "I will take this to the UCC"),
# and the assistant's own tax sentence says "UCC". The readings of 11 Dec counted 314 of 321 "escalated" closings in 30
# days for "ucc". The sentence is also no longer true: the Regulatory Fee is the UCC registration fee and is charged on
# top of the kit price (owner, 10 Dec). The new sentence, for all three settings (the same text, so the kit note is never
# printed twice under a quotation):
#
#   Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee,
#   charged on top of the kit price.
#
# The three settings: ai_fact_kit_taxes (the note under a kit price), ai_fact_prices (the price fact the assistant may
# repeat) and connection_quote_tax_line (the line under the code-built quotation). No release; the plugin is not touched.
#
# What it does, in order, and it stops at the first problem with nothing changed:
#   1. checks the installed plugin is 5.18.107 (771a3c1) and that no deploy is running;
#   2. shows the three settings as length and sha256 only, and counts "UCC" in the assistant's settings text and the
#      Knowledge Base (it changes neither);
#   3. keeps the current three values in /root/dnb-sales/tax-wording-kept.json (mode 600), never overwriting an
#      earlier copy, so the original wording is always the one kept;
#   4. asks you to type YES: anything else stops it with nothing changed;
#   5. saves the sentence into the three settings and reads each back, from the file the assistant reads and from the
#      store row the settings screens show.
# Only scripts/tax-wording-restore.sh puts the old wording back: its own command, never run with this one.
#
# Follow-ups the scan has already closed stay closed; a chat whose earlier replies say "UCC" can still be closed by the
# scan. New chats are not. The release (5.18.108, Part QF) makes the scan ignore the assistant's own sentences.
#
# The log: /root/dnb-sales/tax-wording-now-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# Exit: 0 saved (or already saved); 1 refused or failed (it says whether anything changed).
# 5.18.109 (root docs/80 §FW.3.2, FW-19): RETIRED — kept as the record above; it refuses first, writes no log, reads nothing.
printf 'RETIRED in 5.18.109 (root docs/80 §FW.3.2) — Part FW writes its own sentence into the three settings; use scripts/fw-wording.sh --status. Nothing was changed.\n' >&2; exit 1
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
WANT_COMMIT="771a3c1"

refuse() { printf 'tax-wording-now: REFUSED — %s. Nothing was changed.\n' "$*" | tee -a "${LOG:-/dev/null}" >&2; exit 1; }
[ "$#" -eq 0 ] || refuse "it takes no arguments"
[ -f "$PHPF" ] || refuse "scripts/tax-wording.php is missing beside this script"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/PluginConfig.php" </dev/null 2>/dev/null || refuse "no installed plugin at $IN_CONTAINER in the '$CONTAINER' container"
PDD="$(docker exec "$CONTAINER" php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" 2>/dev/null </dev/null || true)"
if [ -z "$PDD" ] && docker exec "$CONTAINER" test -f "$PLUGINS_IN/.$PLUGIN-data/plugin.sqlite3" </dev/null 2>/dev/null; then PDD="$PLUGINS_IN/.$PLUGIN-data"; fi
[ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse "the plugin's data directory could not be found beside the plugin"
docker exec "$CONTAINER" test -f "$PDD/plugin.sqlite3" </dev/null 2>/dev/null || refuse "no book at the data directory"
OWNER="$(docker exec "$CONTAINER" stat -c '%u:%g' "$PDD/plugin.sqlite3" 2>/dev/null </dev/null || true)"
case "$OWNER" in ''|*[!0-9:]*) refuse "the book's owner could not be read" ;; 0:*) refuse "the book is root's — this script never writes as root" ;; esac
COMMIT="$(docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit" 2>/dev/null </dev/null | tail -n1 | tr -cd '0-9a-f')"
[ "${COMMIT:0:7}" = "$WANT_COMMIT" ] || refuse "the installed plugin is not 5.18.107 ($WANT_COMMIT); it reads '${COMMIT:-nothing}'"
if pgrep -f 'deploy-5\.18\.[0-9]+\.sh' >/dev/null 2>&1; then refuse "a deploy script is running"; fi
[ -r "$TTY_IN" ] && { : < "$TTY_IN" && : >> "$TTY_OUT"; } 2>/dev/null || refuse "it asks you to type YES: run it in a terminal"

mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/tax-wording-now-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"
say() { printf '%s\n' "$*" | tee -a "$LOG"; }
run() {   # the in-container part, as the book's owner; never as root
  docker exec -i -u "$OWNER" -e "DN_TW_MODE=$1" -e "DN_TW_KEPT=${2:-}" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$PHPF" 2>&1
}

say "== tax-wording-now — $(date -u +%Y-%m-%dT%H:%M:%SZ) — installed $COMMIT =="
say ""
say "1. The three settings now (length and sha256 only):"
ST="$(run status)"; RC=$?
printf '%s\n' "$ST" | grep -v '^STATE ' | tee -a "$LOG"
[ "$RC" -eq 0 ] || refuse "the settings could not be read"
STATE="$(printf '%s\n' "$ST" | sed -n 's/^STATE //p')"
case "$STATE" in
  done)  say ""; say "All three already carry the new sentence: nothing to do."; say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit 0 ;;
  mixed) refuse "only some of the three carry the new sentence — send the log before anything else" ;;
  old)   ;;
  *)     refuse "the state could not be read" ;;
esac

say ""
say "2. The copy of the current wording:"
NOWJ="$(run keep)" || refuse "the current values could not be read for the copy"
printf '%s\n' "$NOWJ" | head -1 | grep -q '"values":{' || refuse "the current values could not be read for the copy"
if [ -e "$KEPT" ]; then
  # An earlier run kept the original. Saving is safe only if nothing changed since: the same three values.
  OLDV="$(sed -n 's/.*"values":\({.*}\)}$/\1/p' "$KEPT")"; NOWV="$(printf '%s\n' "$NOWJ" | head -1 | sed -n 's/.*"values":\({.*}\)}$/\1/p')"
  [ -n "$OLDV" ] && [ "$OLDV" = "$NOWV" ] || refuse "$KEPT holds an earlier copy that differs from the settings now — send the log"
  say "  an earlier copy is kept at $KEPT, and it is the same wording as now: it is kept as it is"
else
  ( umask 077; printf '%s\n' "$NOWJ" | head -1 > "$KEPT" ) && chmod 600 "$KEPT" || refuse "the copy could not be written to $KEPT"
  say "  kept at $KEPT (mode $(stat -c %a "$KEPT")); its text is not shown here"
fi

say ""
say "3. The new sentence, for all three:"
say "  Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price."
printf '\n  Type YES to save it into the three settings (anything else stops, with nothing changed): ' > "$TTY_OUT"
ANS=""; IFS= read -r ANS < "$TTY_IN" || ANS=""
if [ "$ANS" != "YES" ]; then say "  answered something other than YES: nothing was changed (the copy stays kept)"; say ""; say "The log: $LOG — send it back with:  cat $LOG"; exit 1; fi
say "  answered YES"

say ""
say "4. Saving, then reading back:"
OUT="$(run apply)"; ARC=$?
printf '%s\n' "$OUT" | tee -a "$LOG"
say ""
say "5. The three settings after (a fresh read):"
ST2="$(run status)"
printf '%s\n' "$ST2" | grep -v '^STATE ' | tee -a "$LOG"
if [ "$ARC" -eq 0 ] && printf '%s\n' "$ST2" | grep -q '^STATE done$'; then
  say ""
  say "== saved: the assistant uses the new sentence from its next reply =="
  say "The old wording is kept at $KEPT. Only scripts/tax-wording-restore.sh puts it back (its own command; it asks you to type RESTORE)."
  RC=0
else
  say ""
  say "== NOT saved as intended: send the log before anything else. The old wording is kept at $KEPT =="
  RC=1
fi
say ""
say "The log: $LOG — send it back with:  cat $LOG"
exit "$RC"
