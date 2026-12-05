#!/usr/bin/env bash
#
# reply-diagnose.sh — READ ONLY. Why the assistant is not replying to customers (5.18.107). Run as root on the host:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/reply-diagnose.sh
#
# It runs scripts/reply-diagnose.php inside the plugin's container as the user that owns the book (never as root): the
# settings, the lines, messages in and replies out per hour, the reply queue, new chats, hand-overs, the worker's log
# and lock, WhatsApp (Evolution) itself through two GET requests per line, and the webhook guard's log (wa_guard.log).
# Then, on the host, it counts lines in the uCRM container's own log (the webhook's outcomes per line, fatal errors, the
# AI provider's HTTP errors) and prints only counts. A line's Evolution instance appears only as a 4-character tag.
# It changes nothing anywhere and sends nothing. If messages are waiting it watches the queue for one minute.
#
# What it prints: counts, codes, ages, hours and yes/no; of DishNet's own lines the last three digits only. Never a
# customer's number, name or message, a key, a token or a URL. Any run of 9 or more digits is masked as a backstop.
#
# The log: /root/dnb-sales/reply-diagnose-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# Exit: 0 every part read; 3 something could not be read; 1 refused (no container, no plugin, a root-owned book).
set -uo pipefail
umask 077

PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
READER="$HERE/reply-diagnose.php"

refuse() { printf 'reply-diagnose: REFUSED — %s. Nothing was changed.\n' "$*" >&2; exit 1; }
mask() { sed -u -E 's/[0-9]{9,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{9,}/<digits>/g'; }

[ "$#" -eq 0 ] || refuse "it takes no arguments"
[ -f "$READER" ] || refuse "scripts/reply-diagnose.php is missing beside this script"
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
LOG="$LOG_DIR/reply-diagnose-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"

{
  printf '== reply-diagnose — %s — read only ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '  installed commit %s · the reader %s\n' \
    "$(docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit" 2>/dev/null </dev/null | tail -n1 | tr -cd '0-9a-f')" \
    "$(sha256sum "$READER" | cut -c1-12)"
  docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$READER" 2>&1
  rc=$?

  printf '\n== 12 — the uCRM container'"'"'s own log, last 24 h (counts only) ==\n'
  if ! docker logs "$CONTAINER" --since 1m >/dev/null 2>&1 </dev/null; then
    printf '  the container log could not be read: NOT READ\n'; [ "$rc" -eq 0 ] && rc=3
  else
    dl="$(docker logs "$CONTAINER" --since 24h --timestamps 2>&1 </dev/null | grep -F -e '[evo_webhook]' -e '[DishNet FATAL]' -e '[DishNetAiBrain]' || true)"
    wl="$(printf '%s\n' "$dl" | grep -F '[evo_webhook]' || true)"
    # Each instance name becomes the 4-character tag part 2 and part 10 print (sha256 of the lower-cased name); the name is never printed.
    tags=""
    for i in $(printf '%s\n' "$wl" | sed -nE 's/.* instance=([^ ]+) .*/\1/p' | sort -u); do
      tags="$tags$i $(printf '%s' "$i" | tr '[:upper:]' '[:lower:]' | sha256sum | cut -c1-4)"$'\n'
    done
    printf '  the webhook (evo_webhook) per hour UTC: hour | instance tag | outcome | requests\n'
    printf '%s\n' "$wl" | LC_ALL=C awk -v tags="$tags" '
      BEGIN { n = split(tags, L, "\n"); for (j = 1; j <= n; j++) if (split(L[j], p, " ") == 2) t[p[1]] = p[2] }
      /\[evo_webhook\]/ {
        h = substr($1, 1, 13); i = "-"
        if (match($0, / instance=[^ ]+ /)) { nm = substr($0, RSTART + 10, RLENGTH - 11); i = (nm in t) ? t[nm] : (nm == "-" ? "-" : "?") }
        k = "other (no outcome)"
        if (match($0, /outcome=queued=[0-9]+/)) { k = (substr($0, RSTART + 15, RLENGTH - 15) + 0 > 0) ? "accepted, a reply queued" : "accepted, nothing queued" }
        else if (match($0, /outcome=[a-z_]+/)) k = substr($0, RSTART + 8, RLENGTH - 8)
        c[h " | " i " | " k]++
      }
      END { for (x in c) print "    " x " | " c[x] }' | sort
    printf '  webhook lines in 24 h: %d (0 = this log does not hold them, and then this part says nothing)\n' "$(printf '%s\n' "$wl" | grep -c . || true)"
    printf '  fatal PHP errors (DishNet FATAL): %d\n' "$(printf '%s\n' "$dl" | grep -cF '[DishNet FATAL]' || true)"
    printf '  the AI provider (DishNetAiBrain) lines, by class (a spawned worker'"'"'s are discarded, so none here proves nothing):\n'
    printf '%s\n' "$dl" | grep -F '[DishNetAiBrain]' | LC_ALL=C awk '{ k = "other"; if (match($0, /provider HTTP [0-9][0-9][0-9]/)) k = substr($0, RSTART, RLENGTH); else if ($0 ~ /transport error/) k = "transport error"; else if ($0 ~ /provider call failed/) k = "provider call failed"; else if ($0 ~ /handover:/) k = "handover"; c[k]++ } END { n = 0; for (x in c) { print "    " x " | " c[x]; n++ } if (n == 0) print "    none" }' | sort
  fi
  printf '\n== exit %d ==\n' "$rc"
  exit "$rc"
} | mask | tee -a "$LOG"
rc="${PIPESTATUS[0]}"
printf '\nThe log: %s — send it back with:  cat %s\n' "$LOG" "$LOG"
exit "$rc"
