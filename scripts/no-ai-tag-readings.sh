#!/usr/bin/env bash
#
# no-ai-tag-readings.sh — READ ONLY. The production facts Part XT (5.18.109: the uCRM client tag "No Auto Reply" stops
# the assistant) needs before it is built: root docs/78-uganda-no-auto-reply-tag-5-18-109-design.md §XT.6.1, readings
# N-XT1, N-XT2, N-XT2b, N-XT4, N-XT5 and N-XT5b. Run as root on the host, on its own:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/no-ai-tag-readings.sh <client id>
#
# <client id> is the number at the end of the tagged client's uCRM page address (…/crm/client/<client id>).
# Three options, each once: the first two name a client, the third a window:
#   --untagged-client <id>  N-XT2b: a client that carries no tag and no contact (or, failing one, no tag);
#   --test-client <id>      N-XT5b: the test client of §XT.6.2 — and N-XT5 then also counts its client.edit entries;
#   --since <minutes>       N-XT5: also count the entries of the last <minutes> minutes (1 to 1440).
# The book (the plugin's database) is read only while the plugin has it closed, waiting up to DNB_XT_WAIT seconds
# (default 120; a rehearsal sets it lower), immutable and read-only: no lock taken and no file made beside it.
#
# It runs scripts/no-ai-tag-readings.php inside the plugin's container as the user that owns the book (never as root),
# with the INSTALLED plugin's own uCRM client and settings. It changes nothing anywhere: uCRM is only read, by GET on
# client-tags and clients/<id> alone; the plugin's JSON files are only read; the settings are read with
# PluginConfig::read, which writes nothing. It sends no message and touches no tag.
#
# What it prints: counts, ids, key names, value TYPES (never a value), forms of phone numbers (never a number), times
# and uCRM status codes. Never a name, a phone number, an e-mail address or a message text. As a backstop any run of 9
# or more digits is masked before it reaches the terminal or the log. An empty answer is printed INCONCLUSIVE, never 0.
#
# The log: /root/dnb-sales/no-ai-tag-readings-<UTC>.log, mode 600 in a folder of mode 700 (DNB_SALES_LOG_DIR moves it,
# for a rehearsal). Send back the LOG FILE (cat it), never a copy of the terminal.
#
# Exit: 0 every reading made; 3 a reading could not be made, only in part or INCONCLUSIVE, or the reader stopped (the
# others are still printed); 1 this wrapper refused (a wrong argument, no container, no installed plugin, a root-owned
# book), having changed nothing; 2 the reader refused its arguments (they are checked here first, so it should not
# happen); 255 PHP itself stopped on a fatal error (its place, and PHP's line, are in the log).
set -uo pipefail
umask 077

PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
READER="$HERE/no-ai-tag-readings.php"

refuse() { printf 'no-ai-tag-readings: REFUSED — %s. Nothing was changed.\n' "$*" >&2; exit 1; }
mask() { sed -u -E 's/[0-9]{9,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{9,}/<digits>/g'; }
isid() { case "$1" in ''|0*|*[!0-9]*) return 1 ;; esac; [ "${#1}" -le 8 ]; }

# ── the arguments: one client id, then the options, each once ──
CLIENT=""; UNTAGGED=""; TEST=""; SINCE=""
[ "$#" -ge 1 ] || refuse "give the tagged client's id: bash scripts/no-ai-tag-readings.sh <client id>"
CLIENT="$1"; shift
isid "$CLIENT" || refuse "the client id must be the number from the client's uCRM page address (1 to 8 digits)"
while [ "$#" -gt 0 ]; do
  case "$1" in
    --untagged-client) [ -z "$UNTAGGED" ] && [ "$#" -ge 2 ] && isid "$2" || refuse "--untagged-client takes one client id, once"; UNTAGGED="$2"; shift 2 ;;
    --test-client)     [ -z "$TEST" ] && [ "$#" -ge 2 ] && isid "$2" || refuse "--test-client takes one client id, once"; TEST="$2"; shift 2 ;;
    --since)           [ -z "$SINCE" ] && [ "$#" -ge 2 ] && isid "$2" && [ "$2" -le 1440 ] || refuse "--since takes minutes, 1 to 1440, once"; SINCE="$2"; shift 2 ;;
    *) refuse "unknown argument (only --untagged-client, --test-client and --since are taken)" ;;
  esac
done
[ -z "$UNTAGGED" ] || [ "$UNTAGGED" != "$CLIENT" ] || refuse "--untagged-client must name a client other than the tagged one"
WAIT="${DNB_XT_WAIT:-120}"; case "$WAIT" in ''|*[!0-9]*) refuse "DNB_XT_WAIT must be a number of seconds" ;; esac
[ "${#WAIT}" -le 3 ] && [ "$WAIT" -le 600 ] || refuse "DNB_XT_WAIT must be 600 seconds or fewer"
WAIT=$((10#$WAIT))

[ -f "$READER" ] || refuse "scripts/no-ai-tag-readings.php is missing beside this script"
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
LOG="$LOG_DIR/no-ai-tag-readings-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"

{
  printf '== no-ai-tag-readings — %s — read only ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '  installed commit %s · the reader %s\n' \
    "$(docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit" 2>/dev/null </dev/null | tail -n1 | tr -cd '0-9a-f')" \
    "$(sha256sum "$READER" | cut -c1-12 | sed 's/..../& /g; s/ $//')"   # in fours, so the mask can never hide it
  # log_errors=0 and an empty error_log: nothing is appended to a php.ini error log (the libraries' own error_log()
  # lines come to stderr, through the mask into this log); opcache off: no cache file is written (scripts/bank-recon-p0.sh).
  docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD" "$CONTAINER" \
    php -d display_errors=stderr -d log_errors=0 -d error_log= -d opcache.enable_cli=0 -- \
    "$IN_CONTAINER" "$PDD" "$CLIENT" "${UNTAGGED:-0}" "${TEST:-0}" "${SINCE:-0}" "$WAIT" < "$READER" 2>&1
  rc=$?
  printf '\n== exit %d ==\n' "$rc"
  exit "$rc"
} | mask | tee -a "$LOG"
rc="${PIPESTATUS[0]}"
printf '\nThe log: %s — send it back with:  cat %s\n' "$LOG" "$LOG"
exit "$rc"
