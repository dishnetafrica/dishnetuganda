#!/usr/bin/env bash
#
# standing-readings.sh — READ ONLY. Part U (customer_standing_enabled, root docs/81 §Z.2): what the assistant is told
# about each identified client, without Part U and with it, for the numbers that wrote in lately — readings N-SU1 …
# N-SU6. The owner chose Part U alone (AC-O2 (a), 31 Dec) and this check in place of a live test client. Run as root on
# the host, on its own, before Part U is switched on and again after:
#
#   cd /opt/dishnet && bash scripts/standing-readings.sh
#
# Two options, each at most once:
#   --days N      the chats with a message from the customer in the last N days (1-30; default 14)
#   --numbers N   at most the N most recent numbers (1-1000; default 200): each costs up to five uCRM GETs
#
# A run takes a few minutes. It stops starting new numbers after 20 minutes, after 3000 uCRM requests, or after 3
# requests in a row that found no connection (each may wait 30 s), names what it did not read, and reports PARTIAL.
#
# It runs scripts/standing-readings.php inside the plugin's container as the user that owns the book (never as root),
# with the INSTALLED plugin's own code: its settings reader, its number look-up and services reads, its standing rule
# and the assistant's own prompt builder (no provider call). N-SU6 also reads each client's services through the services
# list (clients/services?clientId=), which the rest of the plugin reads and the installed services reads do not. It asks uCRM by GET only (at most 3000 in a run), sends
# nothing and writes nothing to the settings, the book or uCRM: the book is copied with SQLite's VACUUM INTO on a
# read-only connection into a folder of mode 700 in the container's /tmp, read there, and removed. Like any reader of a
# WAL book, that read-only connection may leave plugin.sqlite3-wal and -shm beside the book, owned by the book's owner,
# which the plugin then uses as its own.
#
# What it prints: counts, line roles, the standings' names and the installed code's fixed texts (the postures' first
# lines, the Status and Service lines). Never a name, a phone number, an id, a service's name or a message. As a
# backstop any run of 9 or more digits is masked before it reaches the terminal or the log. A reading that read nothing
# is NOT READ or INCONCLUSIVE, never 0.
#
# The log: /root/dnb-sales/standing-readings-<UTC>.log, mode 600 in a folder of mode 700 (DNB_SALES_LOG_DIR moves it,
# for a rehearsal). Send back the LOG FILE (cat it), never a copy of the terminal.
#
# Exit: 0 every reading made; 3 a reading could not be made, only in part, or INCONCLUSIVE, or the reader stopped, or
# the copy of the book could not be shown removed from the container's /tmp (NOT CLEAN); 1 this wrapper refused (a
# wrong argument, no container, no installed plugin, a root-owned book), having changed nothing; 2 the reader refused
# its arguments (they are checked here first, so it should not happen); 255 PHP itself stopped on a fatal error.
set -uo pipefail
umask 077
PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
CTMP="${DNB_SU_TMP:-/tmp}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
READER="$HERE/standing-readings.php"
refuse() { printf 'standing-readings: REFUSED — %s. Nothing was changed.\n' "$*" >&2; exit 1; }
mask() { sed -u -E 's/[0-9]{9,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{9,}/<digits>/g'; }

# ── the arguments: --days and --numbers, each once ──
DAYS=""; NUMS=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --days)    [ -z "$DAYS" ] && [ "$#" -ge 2 ] || refuse "--days takes one number, once"; DAYS="$2"; shift 2 ;;
    --numbers) [ -z "$NUMS" ] && [ "$#" -ge 2 ] || refuse "--numbers takes one number, once"; NUMS="$2"; shift 2 ;;
    *) refuse "unknown argument (only --days N and --numbers N are taken)" ;;
  esac
done
DAYS="${DAYS:-14}"; NUMS="${NUMS:-200}"
[[ "$DAYS" =~ ^([1-9]|[12][0-9]|30)$ ]] || refuse "--days takes a whole number from 1 to 30"
[[ "$NUMS" =~ ^[1-9][0-9]{0,3}$ ]] && [ "$NUMS" -le 1000 ] || refuse "--numbers takes a whole number from 1 to 1000"
case "$CTMP" in /*) ;; *) refuse "DNB_SU_TMP must be an absolute path" ;; esac

[ -f "$READER" ] || refuse "scripts/standing-readings.php is missing beside this script"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/CustomerStanding.php" </dev/null 2>/dev/null \
  || refuse "no installed plugin with Part U (lib/CustomerStanding.php) at $IN_CONTAINER in the '$CONTAINER' container"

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
LOG="$LOG_DIR/standing-readings-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"

# A copy of the book left in the container's /tmp — by a reader killed by a signal, or an interrupted earlier run — is
# removed as the book's owner, before the reader, after it, and as this script ends however it ends. sweep prints
# "<removed> <still there>", or "?" when the container could not be asked: neither is ever taken for "nothing left".
sweep() {
  local r
  r="$(docker exec -u "$OWNER" "$CONTAINER" sh -c 'n=0; k=0; for d in "${1:?}"/su-readings-*; do [ -d "$d" ] || continue; rm -rf -- "$d" 2>/dev/null && n=$((n+1)); [ -e "$d" ] && k=$((k+1)); done; echo "$n $k"' _ "$CTMP" 2>/dev/null </dev/null)" || r=""
  case "$r" in *[!0-9\ ]*|'') echo '?' ;; *) echo "$r" ;; esac
}
trap 'sweep >/dev/null 2>&1 || true' EXIT

{
  printf '== standing-readings — %s — read only ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '  installed commit %s · the reader %s\n' \
    "$(docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit" 2>/dev/null </dev/null | tail -n1 | tr -cd '0-9a-f')" \
    "$(sha256sum "$READER" | cut -c1-12 | sed 's/..../& /g; s/ $//')"   # in fours, so the mask can never hide it
  LEFT="$(sweep)"
  case "$LEFT" in
    "0 0") ;;
    '?') printf '  NOTE: the container\x27s /tmp could not be checked for a copy left by an earlier run\n' ;;
    *" 0") printf '  NOTE: %s copy folder(s) left by an interrupted earlier run were removed\n' "${LEFT%% *}" ;;
    *) printf '  NOTE: %s copy folder(s) left by an earlier run could NOT be removed\n' "${LEFT##* }" ;;
  esac
  # log_errors=0 and an empty error_log: nothing is appended to a php.ini error log; opcache off: no cache file is written
  docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD" -e "TMPDIR=$CTMP" "$CONTAINER" \
    php -d display_errors=stderr -d log_errors=0 -d error_log= -d opcache.enable_cli=0 -- \
    "$IN_CONTAINER" "$PDD" "$DAYS" "$NUMS" < "$READER" 2>&1
  rc=$?
  LEFT="$(sweep)"
  case "$LEFT" in
    "0 0") ;;
    *" 0") printf '  NOTE: the reader left %s copy folder(s): removed now\n' "${LEFT%% *}" ;;
    *) printf '== NOT CLEAN: a copy of the book may remain in the container\x27s %s (%s) — send the log ==\n' "$CTMP" "$([ "$LEFT" = '?' ] && echo 'it could not be checked' || echo "${LEFT##* } folder(s) could not be removed")"
       [ "$rc" = 0 ] && rc=3 ;;
  esac
  printf '\n== exit %d ==\n' "$rc"
  exit "$rc"
} | mask | tee -a "$LOG"
rc="${PIPESTATUS[0]}"
printf '\nThe log: %s — send it back with:  cat %s\n' "$LOG" "$LOG"
exit "$rc"
