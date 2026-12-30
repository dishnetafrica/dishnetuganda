#!/usr/bin/env bash
#
# account-answer-readings.sh — READ ONLY. The production facts Part AC (the account answer) needs before it is built:
# root docs/82-uganda-account-answer-design.md §AC.14, the blocking readings N-AC18 (F-AC1's check, first), N-AC1 …
# N-AC8 and N-AC15. Run as root on the host, on its own:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/account-answer-readings.sh --owes <id> --credit <id>
#
#   --owes <id>     a uCRM client the owner knows has an unpaid invoice (N-AC1 confirms the owing case; it reads the
#                   credit case)
#   --credit <id>   a uCRM client the owner knows is in credit
# Each once, both optional, never the same client. The ids are never printed.
#
# F-AC1's check alone (N-AC18, §AC.14 and §AC.16), on either server — South Sudan's runs only this:
#
#   bash scripts/account-answer-readings.sh --f-ac1
#
#   --f-ac1         N-AC18 alone: the channel registry, the accounts line's messages since 5 Dec, the older path's and
#                   the assistant's switches, and the sign of accountBalance over every owing client, by counts. It
#                   takes no client: given with --owes or --credit it is refused. Its log is named
#                   account-answer-readings-f-ac1-<UTC>.log.
#
# It runs scripts/account-answer-readings.php inside the plugin's container as the user that owns the book (never as
# root), with the INSTALLED plugin's own uCRM client and settings. uCRM is only read, by GET on the paths the reader
# names; the settings with PluginConfig::read, which writes nothing; the book is opened read-only in place (like any
# reader of a WAL book, it may leave plugin.sqlite3-wal and -shm beside it, owned by the book's owner, which the plugin
# uses as its own). It makes no copy, sends no message and writes nothing else.
#
# What it prints: counts, signs, status codes, uCRM key names, set or not set, and the plugin's own line ids (sales,
# support, account, sales-NNN; any other line id is printed "other"). Never a name, a phone number, an e-mail, an
# amount, a message, a uCRM id, an instance name, a token or a key's value. As a backstop any run of 9 or more digits is
# masked before it reaches the terminal or the log.
#
# The log: /root/dnb-sales/account-answer-readings-<UTC>.log (…-f-ac1-<UTC>.log with --f-ac1), mode 600 in a folder of
# mode 700 (DNB_SALES_LOG_DIR moves it for a rehearsal). Send back the LOG FILE (cat it), never a copy of the terminal.
#
# Exit: 0 every reading made (the results for the owner are at its end); 3 a reading NOT READ, PARTIAL or INCONCLUSIVE,
# a PHP notice, a refused request, or the reader stopped; 1 this wrapper refused (a wrong argument, no container, no
# installed plugin, a root-owned book), having changed nothing; 2 the reader refused its arguments (they are checked
# here first, so it should not happen); 255 PHP itself stopped on a fatal error.
set -uo pipefail
umask 077

PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
READER="$HERE/account-answer-readings.php"

refuse() { printf 'account-answer-readings: REFUSED — %s. Nothing was changed.\n' "$*" >&2; exit 1; }
mask() { sed -u -E 's/[0-9]{9,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{9,}/<digits>/g'; }

# ── the arguments: --owes and --credit, each once; or --f-ac1 alone ──
OWES=0; CREDIT=0; MODE=all; SEEN=" "
while [ "$#" -gt 0 ]; do
  case "$1" in
    --owes|--credit)
      case "$SEEN" in *" $1 "*) refuse "$1 is taken once" ;; esac
      [ "$#" -ge 2 ] && [[ "$2" =~ ^[1-9][0-9]{0,8}$ ]] || refuse "$1 takes one uCRM client id (digits, no leading 0)"
      SEEN="$SEEN$1 "
      if [ "$1" = --owes ]; then OWES="$2"; else CREDIT="$2"; fi
      shift 2 ;;
    --f-ac1)
      case "$SEEN" in *" $1 "*) refuse "$1 is taken once" ;; esac
      SEEN="$SEEN$1 "; MODE=f-ac1
      shift ;;
    *) refuse "unknown argument (only --owes <id>, --credit <id> and --f-ac1 are taken)" ;;
  esac
done
[ "$OWES" = 0 ] || [ "$OWES" != "$CREDIT" ] || refuse "--owes and --credit must name two different clients"
[ "$MODE" = all ] || { [ "$OWES" = 0 ] && [ "$CREDIT" = 0 ]; } || refuse "--f-ac1 runs N-AC18 alone and takes no client: leave out --owes and --credit"

[ -f "$READER" ] || refuse "scripts/account-answer-readings.php is missing beside this script"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/CrmApiClient.php" </dev/null 2>/dev/null \
  || refuse "no installed plugin at $IN_CONTAINER in the '$CONTAINER' container"

# The plugin's persistent data directory, as the deploy scripts find it: what uCRM told the plugin (ucrm.json), else
# the folder beside the plugin. Never <plugin>/data — the stray store's old place.
PDD="$(docker exec "$CONTAINER" php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" 2>/dev/null </dev/null || true)"
if [ -z "$PDD" ]; then
  if docker exec "$CONTAINER" test -f "$PLUGINS_IN/.$PLUGIN-data/plugin.sqlite3" </dev/null 2>/dev/null; then PDD="$PLUGINS_IN/.$PLUGIN-data"; else PDD=""; fi
fi
[ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse "the plugin's data directory could not be found beside the plugin"
docker exec "$CONTAINER" test -f "$PDD/plugin.sqlite3" </dev/null 2>/dev/null || refuse "no book at the data directory"
OWNER="$(docker exec "$CONTAINER" stat -c '%u:%g' "$PDD/plugin.sqlite3" 2>/dev/null </dev/null || true)"
case "$OWNER" in ''|*[!0-9:]*) refuse "the book's owner could not be read" ;; 0:*) refuse "the book is root's — this script never runs the reader as root" ;; esac

mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
TAG=""; [ "$MODE" = all ] || TAG="-$MODE"
LOG="$LOG_DIR/account-answer-readings$TAG-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"

{
  printf '== account-answer-readings%s — %s — read only ==\n' "$([ "$MODE" = all ] || printf ' --%s (N-AC18 alone)' "$MODE")" "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '  installed commit %s · the reader %s\n' \
    "$(docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit" 2>/dev/null </dev/null | tail -n1 | tr -cd '0-9a-f')" \
    "$(sha256sum "$READER" | cut -c1-12 | sed 's/..../& /g; s/ $//')"   # in fours, so the mask can never hide it
  # log_errors=0 and an empty error_log: nothing is appended to a php.ini error log; opcache off: no cache file is written
  docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD" "$CONTAINER" \
    php -d display_errors=stderr -d log_errors=0 -d error_log= -d opcache.enable_cli=0 -- \
    "$IN_CONTAINER" "$PDD" "$OWES" "$CREDIT" "$MODE" < "$READER" 2>&1
  rc=$?
  printf '\n== exit %d ==\n' "$rc"
  exit "$rc"
} | mask | tee -a "$LOG"
rc="${PIPESTATUS[0]}"
printf '\nThe log: %s — send it back with:  cat %s\n' "$LOG" "$LOG"
exit "$rc"
