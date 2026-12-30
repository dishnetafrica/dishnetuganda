#!/usr/bin/env bash
#
# price-check-readings.sh — READ ONLY. How often the assistant's price check has refused a reply, from the plugin's own
# records (F-109-P1: root docs/07, the 5.18.109 entry, known limit 4): readings N-PC1 … N-PC6, in three windows —
# before O-9 (19 Dec), from O-9 to 5.18.109's copy (30 Dec 14:56:13 UTC), and since. Run as root on the host, on its
# own:
#
#   cd /opt/dishnet && bash scripts/price-check-readings.sh
#
# One option, once:
#   --since YYYY-MM-DD   the period from that day (00:00 Kampala); at most 90 days ago, not in the future. Without it:
#                        the last 30 days.
#
# It runs scripts/price-check-readings.php inside the plugin's container as the user that owns the book (never as
# root), with the INSTALLED plugin's own settings reader. It asks uCRM nothing, sends nothing and writes nothing to the
# settings or the book: the book (the plugin's database) is copied with SQLite's VACUUM INTO on a read-only connection
# into a folder of mode 700 in the container's /tmp, read there, and removed. Like any reader of a WAL book, that
# read-only connection may leave plugin.sqlite3-wal and -shm beside the book, owned by the book's owner, which the
# plugin then uses as its own.
#
# What it prints: counts, Kampala days, the guard's own category names, channel ids and sha256 prefixes. Never a
# message, an amount, a phone number, a name, or a conversation's or a customer's id. As a backstop any run of 9 or more
# digits is masked before it reaches the terminal or the log. A reading that read nothing is INCONCLUSIVE or NOT READ,
# never 0.
#
# The log: /root/dnb-sales/price-check-readings-<UTC>.log, mode 600 in a folder of mode 700 (DNB_SALES_LOG_DIR moves
# it, for a rehearsal). Send back the LOG FILE (cat it), never a copy of the terminal.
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
CTMP="${DNB_PC_TMP:-/tmp}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
READER="$HERE/price-check-readings.php"
refuse() { printf 'price-check-readings: REFUSED — %s. Nothing was changed.\n' "$*" >&2; exit 1; }
mask() { sed -u -E 's/[0-9]{9,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{9,}/<digits>/g'; }

# ── the argument: --since, once ──
SINCE=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --since) [ -z "$SINCE" ] && [ "$#" -ge 2 ] || refuse "--since takes one date, once"; SINCE="$2"; shift 2 ;;
    *) refuse "unknown argument (only --since YYYY-MM-DD is taken)" ;;
  esac
done
NOWS="$(date -u +%s)"
if [ -z "$SINCE" ]; then SINCE="$(TZ=Africa/Kampala date -d "@$((NOWS - 30 * 86400))" +%F)"; fi
[[ "$SINCE" =~ ^20[0-9]{2}-[0-9]{2}-[0-9]{2}$ ]] || refuse "--since takes a date as YYYY-MM-DD"
ST="$(TZ=Africa/Kampala date -d "$SINCE 00:00" +%s 2>/dev/null)" && [ "$(TZ=Africa/Kampala date -d "@$ST" +%F)" = "$SINCE" ] \
  || refuse "--since $SINCE is not a date"
[ "$ST" -le "$NOWS" ] && [ "$ST" -ge $((NOWS - 90 * 86400)) ] || refuse "--since must be a day of the last 90, not in the future"
case "$CTMP" in /*) ;; *) refuse "DNB_PC_TMP must be an absolute path" ;; esac

[ -f "$READER" ] || refuse "scripts/price-check-readings.php is missing beside this script"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/ReplyPrivacyGuard.php" </dev/null 2>/dev/null \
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
LOG="$LOG_DIR/price-check-readings-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"

# A copy of the book left in the container's /tmp — by a reader killed by a signal, or an interrupted earlier run — is
# removed as the book's owner, before the reader, after it, and as this script ends however it ends. sweep prints
# "<removed> <still there>", or "?" when the container could not be asked: neither is ever taken for "nothing left".
sweep() {
  local r
  r="$(docker exec -u "$OWNER" "$CONTAINER" sh -c 'n=0; k=0; for d in "${1:?}"/pc-readings-*; do [ -d "$d" ] || continue; rm -rf -- "$d" 2>/dev/null && n=$((n+1)); [ -e "$d" ] && k=$((k+1)); done; echo "$n $k"' _ "$CTMP" 2>/dev/null </dev/null)" || r=""
  case "$r" in *[!0-9\ ]*|'') echo '?' ;; *) echo "$r" ;; esac
}
trap 'sweep >/dev/null 2>&1 || true' EXIT

{
  printf '== price-check-readings — %s — read only ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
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
    "$IN_CONTAINER" "$PDD" "$SINCE" < "$READER" 2>&1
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
