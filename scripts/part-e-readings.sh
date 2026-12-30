#!/usr/bin/env bash
#
# part-e-readings.sh — READ ONLY. The production values 5.18.108's Part E needs before it is built (root
# wip/design-5.18.107/77-…-5-18-108-draft.md §Y.9, N-E1 to N-E4). Run as root on the host, on its own:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/part-e-readings.sh
#
# It also covers Parts H, S, N and L (§N), and Part QF (root wip/design-5.18.107/78-…-5-18-108-draft.md §QF.10.3, N-QF1
# to N-QF13: the fee products, every Residential plan, the kits' and mounts' prices, the uCRM catalogue's records,
# quotations and invoices as counts per amount, the replies after a placed quotation as counts, and every plan's
# isActive/archived/organizationId flags; its surcharge readings are retired by 5.18.109, root docs/80 §FW.3.7, and N-FW1 in
# scripts/fee-wording-readings.sh reads them). After the reader it looks on the host, and inside the container, for cron lines
# that run master or the old cron_wa_bot.php, printing only how many there are and their schedule fields (a crontab line
# can carry a token, so no line is ever printed).
#
# It runs scripts/part-e-readings.php inside the plugin's container as the user that owns the book (never as root), with
# the INSTALLED plugin's own uCRM client and settings. It changes nothing anywhere: uCRM is only read (GET), the book is
# opened read-only (and PRAGMA query_only), the settings are read with PluginConfig::read, which writes nothing.
#
# What it prints: counts, uCRM status codes, setting values, dates, and per status code ONE example client id, service
# id and service-plan name — so that the owner can open /crm/client/<client id> in uCRM and read the word shown beside
# that service. Never a name, a phone number, an e-mail, an address or a key. As a backstop any run of 9 or more digits
# is masked before it reaches the terminal or the log.
#
# The log: /root/dnb-sales/part-e-readings-<UTC>.log, mode 600 in a folder of mode 700 (DNB_SALES_LOG_DIR moves it, for
# a rehearsal). Send back the LOG FILE (cat it), never a copy of the terminal.
#
# Exit: 0 every section read; 3 uCRM could not be read, or only in part (the local sections are still printed); 1 this wrapper refused
# (no container, no installed plugin, a root-owned book), having changed nothing.
set -uo pipefail
umask 077

PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
READER="$HERE/part-e-readings.php"

refuse() { printf 'part-e-readings: REFUSED — %s. Nothing was changed.\n' "$*" >&2; exit 1; }
mask() { sed -u -E 's/[0-9]{9,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{9,}/<digits>/g'; }

[ "$#" -eq 0 ] || refuse "it takes no arguments"
[ -f "$READER" ] || refuse "scripts/part-e-readings.php is missing beside this script"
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
LOG="$LOG_DIR/part-e-readings-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"

{
  printf '== part-e-readings — %s — read only ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '  installed commit %s · the reader %s\n' \
    "$(docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit" 2>/dev/null </dev/null | tail -n1 | tr -cd '0-9a-f')" \
    "$(sha256sum "$READER" | cut -c1-12)"
  docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD" "$CONTAINER" php -d display_errors=stderr -- "$IN_CONTAINER" "$PDD" < "$READER" 2>&1
  rc=$?

  # ── Parts H, S, N and L: cron lines that run master or cron_wa_bot.php (counts and schedule fields only) ──
  cron_scan() {  # $1 a label; crontab text on stdin
    LC_ALL=C awk -v L="$1" '
      # A field is printed only when it is a schedule token; any other line is counted and never shown, since a line that
      # is not a cron entry could carry a command, a URL or a token in its first five fields.
      function ok(x,   n) { n = "(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec|sun|mon|tue|wed|thu|fri|sat)"
        return (tolower(x) ~ ("^(\\*|[0-9]+|" n ")([-/,](\\*|[0-9]+|" n "))*$")) }
      function sched() {
        if ($1 ~ /^@(reboot|yearly|annually|monthly|weekly|daily|midnight|hourly)$/) return $1
        if (ok($1) && ok($2) && ok($3) && ok($4) && ok($5)) return $1 " " $2 " " $3 " " $4 " " $5
        bad++; return "(not a schedule: the line is not shown)"
      }
      /^[[:space:]]*$/ { next }
      /^[[:space:]]*#/ { if (/master\.php/) cm++; if (/cron_wa_bot\.php/) cw++; if (/cron_trigger/) ct++; if (/dishnet[^ ]*\/main\.php/) cn++; next }
      /^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=/ { next }
      /master\.php/             { m++; print "    " L " — master.php at: " sched() }
      /dishnet[^ ]*\/main\.php/ { n++; print "    " L " — the plugin main.php at: " sched() }
      /cron_wa_bot\.php/        { w++; print "    " L " — cron_wa_bot.php at: " sched() }
      /cron_trigger/            { t++; print "    " L " — web cron_trigger at: " sched() }
      END { printf "  %-34s master.php %d (+%d commented) · main.php %d (+%d) · cron_wa_bot.php %d (+%d) · cron_trigger %d (+%d) · not a schedule %d\n", L, m, cm, n, cn, w, cw, t, ct, bad }'
  }
  printf '\n== N-HL13 — the server: cron lines that run master or cron_wa_bot.php (counts and schedule fields only) ==\n'
  if command -v crontab >/dev/null 2>&1; then
    if out="$(crontab -l -u root 2>/dev/null)"; then printf '%s\n' "$out" | cron_scan 'host: root crontab'
    else printf '  %-34s none\n' 'host: root crontab'; fi
  else printf '  %-34s no crontab command\n' 'host:'; fi
  n=0; for f in /var/spool/cron/crontabs/* /var/spool/cron/*; do [ -f "$f" ] || continue; [ "$(basename "$f")" = root ] && continue; n=$((n+1)); cron_scan "host: user crontab #$n" < "$f"; done
  [ "$n" -gt 0 ] || printf '  %-34s none\n' 'host: other users'"'"' crontabs'
  if [ -f /etc/crontab ]; then cron_scan 'host: /etc/crontab' < /etc/crontab; else printf '  %-34s no file\n' 'host: /etc/crontab'; fi
  n=0; for f in /etc/cron.d/*; do [ -f "$f" ] || continue; n=$((n+1)); cron_scan "host: /etc/cron.d file #$n" < "$f"; done
  [ "$n" -gt 0 ] || printf '  %-34s none\n' 'host: /etc/cron.d'
  printf '  %-34s %d\n' 'host: systemd units naming them' "$(grep -lsE 'master\.php|cron_wa_bot\.php' /etc/systemd/system/*.service /etc/systemd/system/*/*.service /lib/systemd/system/*.service /usr/lib/systemd/system/*.service 2>/dev/null | sort -u | wc -l)"
  printf '  %-34s %d\n' 'host: cron daemons running' "$(ps -eo comm= 2>/dev/null | grep -cxE 'cron|crond')"
  out="$(docker exec "$CONTAINER" crontab -l 2>/dev/null </dev/null)"
  if [ -n "$out" ]; then printf '%s\n' "$out" | cron_scan 'container: crontab -l'; else printf '  %-34s none or not readable\n' 'container: crontab -l'; fi
  out="$(docker exec "$CONTAINER" sh -c 'cat /etc/crontabs/* /etc/crontab /etc/cron.d/* /var/spool/cron/crontabs/* 2>/dev/null; true' </dev/null)"
  if [ -n "$out" ]; then printf '%s\n' "$out" | cron_scan 'container: cron files'; else printf '  %-34s none or not readable\n' 'container: cron files'; fi
  printf '  %-34s %d\n' 'container: cron daemons running' "$(docker exec "$CONTAINER" sh -c 'cat /proc/[0-9]*/comm 2>/dev/null; true' </dev/null | grep -cxE 'cron|crond')"
  printf '  (a busybox container reads the same file through crontab -l and /etc/crontabs, so a line can show twice there)\n'
  printf '\n== exit %d ==\n' "$rc"
  exit "$rc"
} | mask | tee -a "$LOG"
rc="${PIPESTATUS[0]}"
printf '\nThe log: %s — send it back with:  cat %s\n' "$LOG" "$LOG"
exit "$rc"
