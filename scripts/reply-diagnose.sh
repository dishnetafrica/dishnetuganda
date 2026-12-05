#!/usr/bin/env bash
#
# reply-diagnose.sh — READ ONLY. Why the assistant is not replying to customers (5.18.107). Run as root on the host:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/reply-diagnose.sh
#
# It runs scripts/reply-diagnose.php inside the plugin's container as the user that owns the book (never as root): the
# settings, the lines, messages in and replies out per hour, the reply queue, new chats, hand-overs, the worker's log
# and lock, WhatsApp (Evolution) itself through two GET requests per line, and the webhook guard's log (wa_guard.log).
# Then, on the host, it counts lines in the uCRM container's own log (the webhook's outcomes per line and event, fatal
# errors, the AI provider's HTTP errors); reads Evolution's own database in read-only sessions (how late Evolution stored
# each line's messages, from the time inside each row's id); and reads Evolution's container: its version, start time,
# load, a short list of non-secret settings, and its log as counts per class. A line's Evolution instance appears only as
# a 4-character tag, salted afresh for each run (the salt is never printed). It changes nothing anywhere and sends nothing.
# One caveat, from SQLite itself: reading the book can create its two working files, plugin.sqlite3-wal (empty) and
# plugin.sqlite3-shm, owned like the book; the plugin removes them at its next clean close. Nothing in the book changes.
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

# The salt for the instance tags: shared by every part of this run, so the tags agree; never printed or kept.
SALT="$(od -An -N16 -tx1 /dev/urandom 2>/dev/null | tr -cd '0-9a-f')"
[ "${#SALT}" -eq 32 ] || refuse "no random salt could be drawn for the instance tags"
mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/reply-diagnose-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"

{
  printf '== reply-diagnose — %s — read only ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '  installed commit %s · the reader %s\n' \
    "$(docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit" 2>/dev/null </dev/null | tail -n1 | tr -cd '0-9a-f')" \
    "$(sha256sum "$READER" | cut -c1-12)"
  docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD" -e "DN_TAG_SALT=$SALT" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$READER" 2>&1
  rc=$?

  printf '\n== 12 — the uCRM container'"'"'s own log, last 24 h (counts only) ==\n'
  tags=""
  if ! docker logs "$CONTAINER" --since 1m >/dev/null 2>&1 </dev/null; then
    printf '  the container log could not be read: NOT READ\n'; [ "$rc" -eq 0 ] && rc=3
  else
    dl="$(docker logs "$CONTAINER" --since 24h --timestamps 2>&1 </dev/null | grep -F -e '[evo_webhook]' -e '[DishNet FATAL]' -e '[DishNet UNCAUGHT]' -e '[DishNetAiBrain]' || true)"
    wl="$(printf '%s\n' "$dl" | grep -F '[evo_webhook]' || true)"
    # Each instance name becomes the 4-character tag parts 2, 3b, 10, 13 and 14 print (sha256 of the lower-cased name); the name is never printed.
    for i in $(printf '%s\n' "$wl" | sed -nE 's/.* instance=([^ ]+) .*/\1/p' | sort -u); do
      tags="$tags$i $( { printf '%s' "$SALT"; printf '%s' "$i" | tr '[:upper:]' '[:lower:]'; } | sha256sum | cut -c1-4)"$'\n'
    done
    # One parser for both tables: hour, instance tag, event, outcome of each webhook line.
    wparse='BEGIN { n = split(tags, L, "\n"); for (j = 1; j <= n; j++) if (split(L[j], p, " ") == 2) t[p[1]] = p[2] }
      /\[evo_webhook\]/ {
        h = substr($1, 1, 13); i = "-"; ev = "-"
        if (match($0, / instance=[^ ]+ /)) { nm = substr($0, RSTART + 10, RLENGTH - 11); i = (nm in t) ? t[nm] : (nm == "-" ? "-" : "?") }
        if (match($0, / event=[a-z._]+ /)) ev = substr($0, RSTART + 7, RLENGTH - 8)
        k = "other (no outcome)"
        if (match($0, /outcome=queued=[0-9]+/)) { k = (substr($0, RSTART + 15, RLENGTH - 15) + 0 > 0) ? "accepted, a reply queued" : "accepted, nothing queued" }
        else if (match($0, /outcome=[a-z_]+/)) k = substr($0, RSTART + 8, RLENGTH - 8)
        row()
      }'
    printf '  12a — per instance tag, 24 h: instance tag | event | outcome | lines\n'
    printf '%s\n' "$wl" | LC_ALL=C awk -v tags="$tags" 'function row() { c[i " | " ev " | " k]++ } '"$wparse"'
      END { for (x in c) print "    " x " | " c[x] }' | sort
    printf '  12b — new messages (messages.upsert) per hour UTC: hour | instance tag | requests | a reply queued | messages too late (older than 15 min on arrival, dropped)\n'
    printf '%s\n' "$wl" | LC_ALL=C awk -v tags="$tags" 'function row() { if (ev != "messages.upsert") return; x = h " | " i; s[x] = 1
        if (k == "stale_message") late[x]++; else if (k ~ /^accepted/) { req[x]++; if (k == "accepted, a reply queued") q[x]++ } } '"$wparse"'
      END { for (x in s) print "    " x " | " req[x] + 0 " | " q[x] + 0 " | " late[x] + 0 }' | sort
    printf '  webhook lines in 24 h: %d (0 = this log does not hold them, and then this part says nothing)\n' "$(printf '%s\n' "$wl" | grep -c . || true)"
    printf '  fatal PHP errors (DishNet FATAL): %d\n' "$(printf '%s\n' "$dl" | grep -cF '[DishNet FATAL]' || true)"
    printf '  uncaught exceptions (DishNet UNCAUGHT), per hour UTC and file:line (never the message): hour | where | times\n'
    printf '%s\n' "$dl" | grep -F '[DishNet UNCAUGHT]' | LC_ALL=C awk '{ w = "?"; if (match($0, / in [^ ]*\/[A-Za-z0-9_.-]+\.php:[0-9]+/)) { w = substr($0, RSTART, RLENGTH); sub(/.*\//, "", w) } c[substr($1, 1, 13) " | " w]++ }
      END { n = 0; for (x in c) { print "    " x " | " c[x]; n++ } if (n == 0) print "    none" }' | sort
    printf '  the AI provider (DishNetAiBrain) lines, by class (a spawned worker'"'"'s are discarded, so none here proves nothing):\n'
    printf '%s\n' "$dl" | grep -F '[DishNetAiBrain]' | LC_ALL=C awk '{ k = "other"; if (match($0, /provider HTTP [0-9][0-9][0-9]/)) k = substr($0, RSTART, RLENGTH); else if ($0 ~ /transport error/) k = "transport error"; else if ($0 ~ /provider call failed/) k = "provider call failed"; else if ($0 ~ /handover:/) k = "handover"; c[k]++ } END { n = 0; for (x in c) { print "    " x " | " c[x]; n++ } if (n == 0) print "    none" }' | sort
  fi

  # ── 13. Evolution's own database: read-only sessions, catalog first, then one query; tags only, never a name, number or text.
  printf '\n== 13 — Evolution'"'"'s own database (read only), last 36 h: when each line'"'"'s messages were sent and how late Evolution stored them ==\n'
  RO="-c default_transaction_read_only=on -c statement_timeout=120000 -c lock_timeout=3000"
  EVC=""; EVU=""; EVD=""; EVS=""
  pgs="$(docker ps --format '{{.Names}} {{.Image}}' </dev/null 2>/dev/null | LC_ALL=C awk 'tolower($2) ~ /postgres/ { print (tolower($1) ~ /evolution/ ? 0 : 1), $1 }' | sort | cut -d' ' -f2)"
  for c in $pgs; do
    u="$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$c" 2>/dev/null </dev/null | sed -n 's/^POSTGRES_USER=//p' | head -1)"; u="${u:-postgres}"
    for d in $(docker exec -e PGOPTIONS="$RO" "$c" psql -X -A -t -w -U "$u" -d postgres -c "SELECT datname FROM pg_database WHERE NOT datistemplate AND datallowconn ORDER BY 1" 2>/dev/null </dev/null); do
      case "$d" in *[!A-Za-z0-9_-]*) continue ;; esac
      s="$(docker exec -e PGOPTIONS="$RO" "$c" psql -X -A -t -w -U "$u" -d "$d" -c "SELECT n.nspname FROM pg_class m JOIN pg_namespace n ON n.oid = m.relnamespace WHERE m.relname = 'Message' AND m.relkind IN ('r','p') AND EXISTS (SELECT 1 FROM pg_class i WHERE i.relname = 'Instance' AND i.relnamespace = m.relnamespace) ORDER BY 1 LIMIT 1" 2>/dev/null </dev/null)"
      case "$s" in ''|*[!A-Za-z0-9_]*) continue ;; esac
      EVC="$c"; EVU="$u"; EVD="$d"; EVS="$s"; break 2
    done
  done
  if [ -z "$EVC" ]; then
    printf '  no PostgreSQL container here holds Evolution'"'"'s tables (Message and Instance), or none could be opened: NOT READ\n'; [ "$rc" -eq 0 ] && rc=3
  else
    evq() { docker exec -i -e PGOPTIONS="$RO -c search_path=$EVS" "$EVC" psql -X -A -t -q -w -v ON_ERROR_STOP=1 -v "salt=$SALT" -F '|' -U "$EVU" -d "$EVD" 2>&1; }
    printf '  found in container %s, database %s, schema %s\n' "$EVC" "$EVD" "$EVS"
    cols="$(printf '%s\n' "SELECT count(*) FROM information_schema.columns WHERE table_schema = '$EVS' AND ((table_name = 'Message' AND column_name IN ('id','key','messageTimestamp','instanceId','messageType')) OR (table_name = 'Instance' AND column_name IN ('id','name')));" | evq)"
    if [ "$cols" != 7 ]; then
      printf '  Evolution'"'"'s tables do not have the columns this part reads (%s of 7 found): NOT READ\n' "$(printf '%s' "$cols" | tr -cd '0-9' | cut -c1-3)"; [ "$rc" -eq 0 ] && rc=3
    else
      printf '  the message table: %s\n' "$(printf '%s\n' "SELECT pg_size_pretty(pg_total_relation_size('\"Message\"')) || ', about ' || greatest(reltuples, 0)::bigint || ' rows' FROM pg_class WHERE oid = '\"Message\"'::regclass;" | evq | tr -cd 'A-Za-z0-9 ,.' | cut -c1-60)"
      out="$(evq <<'SQL'
WITH m AS MATERIALIZED (
  SELECT substr(encode(sha256(convert_to(:'salt' || lower(i.name), 'UTF8')), 'hex'), 1, 4) AS tag,
         m."messageTimestamp"::bigint AS ts,
         COALESCE(m.key->>'fromMe', '') = 'true' AS mine,
         CASE WHEN COALESCE(m.key->>'remoteJid', '') LIKE '%@g.us' THEN 'group'
              WHEN COALESCE(m.key->>'remoteJid', '') LIKE '%broadcast%' OR COALESCE(m.key->>'remoteJid', '') LIKE '%@newsletter' THEN 'status'
              ELSE 'chat' END AS kind,
         CASE WHEN m."messageType" ~ '^[A-Za-z]{1,40}$' THEN m."messageType" ELSE 'other' END AS typ,
         -- Evolution's ids are cuids: 'c' and 8 base-36 characters of the time (ms) Evolution created the row.
         CASE WHEN m.id ~ '^c[0-9a-z]{24}$' THEN
           (SELECT sum((strpos('0123456789abcdefghijklmnopqrstuvwxyz', substr(m.id, 1 + k, 1)) - 1)::numeric * power(36::numeric, 8 - k))
              FROM generate_series(1, 8) k) / 1000 - m."messageTimestamp" END AS late
    FROM "Message" m JOIN "Instance" i ON i.id = m."instanceId"
   WHERE m."messageTimestamp" >= extract(epoch FROM now() - interval '36 hours')
), c AS (SELECT * FROM m WHERE kind = 'chat' AND NOT mine)
SELECT 'H', tag, to_char(to_timestamp(ts) AT TIME ZONE 'UTC' + interval '3 hours', 'MM-DD HH24'),
       (count(*) FILTER (WHERE kind = 'chat' AND NOT mine))::text, (count(*) FILTER (WHERE kind = 'chat' AND NOT mine AND late > 900))::text,
       COALESCE(round(percentile_cont(0.5) WITHIN GROUP (ORDER BY late) FILTER (WHERE kind = 'chat' AND NOT mine))::text, '-'),
       COALESCE(round(max(late) FILTER (WHERE kind = 'chat' AND NOT mine))::text, '-'),
       (count(*) FILTER (WHERE kind = 'chat' AND mine))::text, (count(*) FILTER (WHERE kind = 'group'))::text, (count(*) FILTER (WHERE kind = 'status'))::text
  FROM m GROUP BY 2, 3
UNION ALL SELECT 'T', tag, typ, count(*)::text, '', '', '', '', '', '' FROM c GROUP BY 2, 3
UNION ALL (SELECT DISTINCT ON (tag) 'N', tag, ((extract(epoch FROM now())::bigint - ts) / 60)::text, COALESCE(round(late)::text, '-'), '', '', '', '', '', '' FROM c ORDER BY tag, ts DESC)
UNION ALL SELECT 'Z', '', count(*)::text, count(*) FILTER (WHERE late IS NULL OR late < -300 OR late > 30 * 86400)::text, '', '', '', '', '', '' FROM m
ORDER BY 1, 2, 3;
SQL
)"
      erc=$?
      # Only rows of the expected shape are printed: letters, digits, '|', '-', ' ' — a refusal's text never reaches the log.
      if [ "$erc" -ne 0 ] || ! printf '%s\n' "$out" | grep -q '^Z|'; then
        printf '  the query did not complete (%s): NOT READ\n' "$(printf '%s' "$out" | grep -oE 'statement timeout|permission denied|does not exist|read-only|ERROR' | head -1)"; [ "$rc" -eq 0 ] && rc=3
      else
        z="$(printf '%s\n' "$out" | grep -m1 '^Z|')"; zr="$(printf '%s' "$z" | cut -d'|' -f3 | tr -cd '0-9')"; zb="$(printf '%s' "$z" | cut -d'|' -f4 | tr -cd '0-9')"
        [ "${zr:-0}" -gt 0 ] && [ $(( ${zb:-0} * 10 )) -gt "$zr" ] && [ "$rc" -eq 0 ] && rc=3   # how late could not be measured
        printf '%s\n' "$out" | grep -E '^[HTNZ]\|[0-9a-f]{0,4}\|[A-Za-z0-9 -]*(\|[0-9-]*)*$' | LC_ALL=C awk -F'|' '
          $1 == "Z" { rows = $3 + 0; bad = $4 + 0; next } { r[NR] = $0 }
          END {
            ok = (rows > 0 && bad * 10 <= rows)
            printf "  messages stored in 36 h: %d; delay measurable on %d (the row ids carry the time Evolution stored each one)\n", rows, rows - bad
            if (rows > 0 && !ok) print "  the ids do not carry a time on this build: how late is NOT MEASURED (the counts stand)"
            print "  13a — per instance tag, per hour sent (Kampala): customers'"'"' messages | stored more than 15 min late | typical delay (s) | longest delay (s) | ours | group messages | status posts"
            for (j = 1; j <= NR; j++) if (j in r) { split(r[j], f, "|"); if (f[1] == "H") print "    " f[2] " | " f[3] " | " f[4] " | " (ok ? f[5] : "?") " | " (ok ? f[6] : "?") " | " (ok ? f[7] : "?") " | " f[8] " | " f[9] " | " f[10] }
            print "  13b — the newest customer message per instance tag: sent how long ago (min) | stored how late (s)"
            n = 0; for (j = 1; j <= NR; j++) if (j in r) { split(r[j], f, "|"); if (f[1] == "N") { print "    " f[2] " | " f[3] " | " (ok ? f[4] : "?"); n++ } }
            if (n == 0) print "    no customer message stored in 36 h"
            print "  13c — customers'"'"' message types per instance tag (36 h): instance tag | type | messages"
            for (j = 1; j <= NR; j++) if (j in r) { split(r[j], f, "|"); if (f[1] == "T") print "    " f[2] " | " f[3] " | " f[4] }
          }'
      fi
    fi
  fi

  # ── 14. Evolution's API container: version, start, load, a few non-secret settings, and its log as counts per class.
  printf '\n== 14 — Evolution itself: its container and its own log, last 24 h (counts only) ==\n'
  evs="$(docker ps --format '{{.Names}} {{.Image}}' </dev/null 2>/dev/null | LC_ALL=C awk 'tolower($2) ~ /evolution/ && tolower($2) !~ /postgres|redis/ && tolower($1) !~ /-db|redis|postgres/ { print $1 }')"
  if [ -z "$evs" ]; then
    printf '  no Evolution API container is running on this host: NOT READ\n'; [ "$rc" -eq 0 ] && rc=3
  fi
  for c in $evs; do
    info="$(docker inspect -f '{{.State.StartedAt}}|{{.RestartCount}}|{{.Config.Image}}' "$c" 2>/dev/null </dev/null)"
    st="${info%%|*}"; rest="${info#*|}"; rcnt="${rest%%|*}"; img="${rest#*|}"; img="${img%%@*}"; img="${img##*/}"
    sts="$(date -u -d "$st" +%s 2>/dev/null || echo '')"
    printf '  container %s: image %s; started %s; restarts %s\n' "$c" "$(printf '%s' "$img" | tr -cd 'A-Za-z0-9._:-' | cut -c1-60)" \
      "$([ -n "$sts" ] && echo "$(( ($(date -u +%s) - sts) / 60 )) min ago ($(date -u -d "@$sts" +%Y-%m-%dT%H:%MZ))" || echo '?')" "$(printf '%s' "$rcnt" | tr -cd '0-9')"
    printf '  load now: %s\n' "$(docker stats --no-stream --format '{{.CPUPerc}} CPU, {{.MemUsage}} memory ({{.MemPerc}})' "$c" 2>/dev/null </dev/null | tr -cd 'A-Za-z0-9.%/(), ' | cut -c1-80)"
    env="$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$c" 2>/dev/null </dev/null)"
    printf '  settings (only these, and only a plain value):'
    for k in CONFIG_SESSION_PHONE_VERSION DATABASE_SAVE_DATA_NEW_MESSAGE DATABASE_SAVE_DATA_HISTORIC WEBHOOK_GLOBAL_ENABLED WEBHOOK_REQUEST_TIMEOUT_MS \
             WEBHOOK_RETRY_MAX_ATTEMPTS LOG_LEVEL CACHE_REDIS_ENABLED RABBITMQ_ENABLED SQS_ENABLED NODE_OPTIONS; do
      v="$(printf '%s\n' "$env" | sed -n "s/^$k=//p" | head -1)"
      if [ -z "$v" ]; then v='unset'; elif ! printf '%s' "$v" | grep -qE '^[A-Za-z0-9_.,:= -]{1,60}$'; then v='set'; fi
      printf ' %s=%s;' "$k" "$v"
    done
    printf '\n'
    if ! docker logs "$c" --since 1m >/dev/null 2>&1 </dev/null; then
      printf '  its log could not be read: NOT READ\n'; [ "$rc" -eq 0 ] && rc=3; continue
    fi
    printf '  14a — its log per hour UTC: hour | lines | a webhook send failed | could not decrypt a message | database | memory | history sync | connection dropped | other errors\n'
    docker logs "$c" --since 24h --timestamps 2>&1 </dev/null | LC_ALL=C awk -v tags="$tags" '
      BEGIN { n = split(tags, L, "\n"); for (j = 1; j <= n; j++) if (split(L[j], p, " ") == 2) t[p[1]] = p[2] }
      {
        h = substr($1, 1, 13); if (h !~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}$/) next
        l = tolower($0); k = "other"
        if (l ~ /webhook/ && l ~ /error|fail|timeout|timed out|econn|refused|status code|socket hang up/) k = "webhook"
        else if (l ~ /bad mac|failed to decrypt|no session|no matching sessions|sessionerror|messagecountererror|invalid prekey|decrypt/) k = "decrypt"
        else if (l ~ /prisma|database/ && l ~ /error|fail/) k = "db"
        else if (l ~ /heap|out of memory|enomem|sigkill/) k = "mem"
        else if (l ~ /history/) k = "hist"
        else if (l ~ /stream errored|connection closed|connection failure|restart required|conflict|logged ?out|connection lost/) k = "drop"
        else if (l ~ /error/) k = "err"
        if (!(h in a)) na++; a[h]++; c[h, k]++
        # The instance a line names, by its longest name found in the line: counted under its tag, never printed.
        b = ""; for (nm in t) if (index($0, nm) && length(nm) > length(b)) b = nm
        if (b != "") { g[t[b]]++; gc[t[b], k]++ }
      }
      END {
        for (h in a) print "H    " h " | " a[h] " | " c[h, "webhook"] + 0 " | " c[h, "decrypt"] + 0 " | " c[h, "db"] + 0 " | " c[h, "mem"] + 0 " | " c[h, "hist"] + 0 " | " c[h, "drop"] + 0 " | " c[h, "err"] + 0
        for (x in g) print "T    " x " | " g[x] " | " gc[x, "webhook"] + 0 " | " gc[x, "decrypt"] + 0 " | " gc[x, "db"] + 0 " | " gc[x, "mem"] + 0 " | " gc[x, "hist"] + 0 " | " gc[x, "drop"] + 0 " | " gc[x, "err"] + 0
        if (na == 0) print "H    no lines in 24 h"
      }' | sort > "$LOG.evo"
    sed -n 's/^H//p' "$LOG.evo"
    printf '  14b — the same, per instance tag (lines that name the instance; the tags come from part 12): instance tag | lines | webhook | decrypt | database | memory | history | dropped | other errors\n'
    if grep -q '^T' "$LOG.evo"; then sed -n 's/^T//p' "$LOG.evo"; else printf '    no line names an instance part 12 saw\n'; fi
    rm -f "$LOG.evo"
  done

  printf '\n== exit %d ==\n' "$rc"
  exit "$rc"
} | mask | tee -a "$LOG"
rc="${PIPESTATUS[0]}"
printf '\nThe log: %s — send it back with:  cat %s\n' "$LOG" "$LOG"
exit "$rc"
