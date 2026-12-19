#!/usr/bin/env bash
#
# fee-wording-readings.sh — READ ONLY. The production facts Part FW (5.18.109: the fee wording) needs before it is
# built: root docs/80-uganda-fee-wording-5-18-109-design.md §FW.5, readings N-FW1 … N-FW7. Run as root on the host,
# on its own:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/fee-wording-readings.sh
#
# One option, once:
#   --since YYYY-MM-DD   N-FW6 counts the uCRM quotations from that day (00:00 Kampala); at most 90 days ago, not in the
#                        future. Without it: the last 30 days. §FW.3.10 runs it again with --since at step 2 and at the
#                        switch-on.
#
# It runs scripts/fee-wording-readings.php inside the plugin's container as the user that owns the book (never as
# root), with the INSTALLED plugin's own uCRM client and settings. It writes nothing to uCRM, the settings or the book:
# uCRM is only read, by GET; the settings are read with PluginConfig::read, which writes nothing; the book (the plugin's
# database) is copied with SQLite's VACUUM INTO on a read-only connection into a folder of mode 700 in the container's
# /tmp, read there, and removed (the deploy and the sales report copy on a read-write connection, which checkpoints the
# book as it closes). Like any reader of a WAL book, that read-only connection may leave plugin.sqlite3-wal and -shm
# beside the book, owned by the book's owner, which the plugin then uses as its own. It sends no message.
#
# The kept pre-11 Dec settings (/root/dnb-sales/tax-wording-kept.json) are on this host, where the reader cannot open
# them: this script reads the file and hands the reader only each value's length and sha256 (worked out by the
# container's PHP from the file on its standard input) — never a text, never on a command line.
#
# What it prints: counts, product and surcharge ids, status codes, dates, byte lengths and sha256 prefixes. Never a
# name, a phone number, a typed label, a message, an amount or a client's id. As a backstop any run of 9 or more digits
# is masked before it reaches the terminal or the log. A reading that read nothing is INCONCLUSIVE, never 0.
#
# The log: /root/dnb-sales/fee-wording-readings-<UTC>.log, mode 600 in a folder of mode 700 (DNB_SALES_LOG_DIR moves it,
# and the kept file with it, for a rehearsal). Send back the LOG FILE (cat it), never a copy of the terminal.
#
# Exit: 0 every reading made (the results for the owner are at its end); 3 a reading could not be made, only in part,
# or INCONCLUSIVE, or the reader stopped (the others are still printed), or the copy of the book could not be shown
# removed from the container's /tmp (NOT CLEAN, printed after the reader's own last line, which may say every reading
# made); 1 this wrapper refused (a wrong argument, no
# container, no installed plugin, a root-owned book), having changed nothing; 2 the reader refused its arguments (they
# are checked here first, so it should not happen); 255 PHP itself stopped on a fatal error.
set -uo pipefail
umask 077

PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
CTMP="${DNB_FW_TMP:-/tmp}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
READER="$HERE/fee-wording-readings.php"

refuse() { printf 'fee-wording-readings: REFUSED — %s. Nothing was changed.\n' "$*" >&2; exit 1; }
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
case "$CTMP" in /*) ;; *) refuse "DNB_FW_TMP must be an absolute path" ;; esac

[ -f "$READER" ] || refuse "scripts/fee-wording-readings.php is missing beside this script"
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
LOG="$LOG_DIR/fee-wording-readings-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"

# ── the kept file: each value's length and sha256, never its text (the reader compares them with the legacy list) ──
KEPT="$LOG_DIR/tax-wording-kept.json"
KEPT_PHP='$j = json_decode((string)stream_get_contents(STDIN), true); $o = "bad";
if (is_array($j) && is_array($j["values"] ?? null)) {
  $p = [];
  foreach (["ai_fact_kit_taxes", "ai_fact_prices", "connection_quote_tax_line"] as $k) {
    if (!array_key_exists($k, $j["values"])) { $p = null; break; }   /* tax-wording.php keep writes all three, always */
    $v = $j["values"][$k];
    $p[] = $v === null ? "null" : (is_string($v) ? strlen($v) . ":" . hash("sha256", $v) : "bad");
  }
  $t = (string)($j["kept_at"] ?? "");
  if ($p !== null) $o = "ok " . (preg_match("/^[0-9T:+-]{10,30}$/", $t) ? $t : "unknown") . " " . implode(" ", $p);
}
echo $o;'
KEPT_RE='^(ok (unknown|[0-9T:+-]{10,30})( (null|bad|[0-9]{1,6}:[0-9a-f]{64})){3}|bad)$'
if [ -f "$KEPT" ]; then
  if [ -r "$KEPT" ]; then
    KS="$(docker exec -i -u "$OWNER" "$CONTAINER" php -d display_errors=0 -d log_errors=0 -d error_log= -d opcache.enable_cli=0 -r "$KEPT_PHP" < "$KEPT" 2>/dev/null)" || KS="unreadable"
    [[ "$KS" =~ $KEPT_RE ]] || KS="unreadable"
  else KS="unreadable"; fi
else
  KS="nofile:$(find "$LOG_DIR" -maxdepth 1 -name 'tax-wording-kept-restored-*.json' 2>/dev/null | wc -l | tr -cd '0-9')"
fi

# A copy of the book left in the container's /tmp — by a reader killed by a signal, or an interrupted earlier run — is
# removed as the book's owner, before the reader, after it, and as this script ends however it ends. sweep prints
# "<removed> <still there>", or "?" when the container could not be asked: neither is ever taken for "nothing left".
sweep() {
  local r
  r="$(docker exec -u "$OWNER" "$CONTAINER" sh -c 'n=0; k=0; for d in "${1:?}"/fw-readings-*; do [ -d "$d" ] || continue; rm -rf -- "$d" 2>/dev/null && n=$((n+1)); [ -e "$d" ] && k=$((k+1)); done; echo "$n $k"' _ "$CTMP" 2>/dev/null </dev/null)" || r=""
  case "$r" in *[!0-9\ ]*|'') echo '?' ;; *) echo "$r" ;; esac
}
trap 'sweep >/dev/null 2>&1 || true' EXIT

{
  printf '== fee-wording-readings — %s — read only ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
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
    "$IN_CONTAINER" "$PDD" "$SINCE" "$KS" < "$READER" 2>&1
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
