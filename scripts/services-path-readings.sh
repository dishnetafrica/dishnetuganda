#!/usr/bin/env bash
#
# services-path-readings.sh — READ ONLY. F-109-S1's readings N-SP1 … N-SP7 (root docs/83 §7.1): how the plugin reads a
# client's services from uCRM, and what the fix's one path answers, before the fix is deployed and again after it
# (§7.2). Run as root on the host, on its own:
#
#   cd /opt/dishnet && bash scripts/services-path-readings.sh            (before deployment)
#   cd /opt/dishnet && bash scripts/services-path-readings.sh --after    (after it: the installed rule beside this copy)
#
# Two options, each at most once:
#   --days N   the sample's numbers: those that wrote in during the last N days (1-30; default 14), the 100 most recent
#   --after    the installed lib/UcrmClientServices.php also reads every sampled client, and is compared with this
#              script's own copy of the rule on ok(), why() and (when both read) rows(); N-SP4 (a) is judged on the
#              installed read; N-SP6 is not run (its question is answered before)
#
# A run takes a few minutes. It stops starting new work after 20 minutes, after 3000 uCRM requests, or after 3 requests
# in a row that found no connection (each may wait 30 s), names what it did not read, and reports PARTIAL.
#
# It runs scripts/services-path-readings.php inside the plugin's container as the user that owns the book (never as
# root), with the INSTALLED plugin's own code: its settings reader, its uCRM client, its number look-up, its switches.
# It asks uCRM by GET only (at most 3000 in a run), sends nothing and writes nothing to the settings, the book or uCRM:
# the book is copied with SQLite's VACUUM INTO on a read-only connection into a folder of mode 700 in the container's
# /tmp, read there, and removed. Like any reader of a WAL book, that read-only connection may leave plugin.sqlite3-wal
# and -shm beside the book, owned by the book's owner, which the plugin then uses as its own.
#
# What it prints: counts, codes, months and fixed words. Never a name, a phone number, an API key, a client's, a
# service's or an application's id, or a service's name. As a backstop any run of 9 or more digits is masked before it
# reaches the terminal or the log. A reading that read nothing is NOT READ or INDETERMINATE, never 0.
#
# N-SP6's ids (the past KYC cancellations: application and uCRM client ids, for the owner to check by hand in uCRM,
# §7.4) go to a PRIVATE FILE and nowhere else: the reader writes it in a mode-700 folder of this run in the container's
# /tmp; this script copies it beside the log as services-path-readings-<UTC>-ids.txt, mode 600, never through the
# terminal, names it in the log (below the reader's '== done: … ==' line) with its line count, and removes the
# container's folder. Open it alone; never paste it or send it. The N-SP6 line under '== for the owner ==' decides
# which of its lines are opened: only those that begin with a word that line asks to check ("none live" needs nothing
# unless it is one of them: when N-SP4 did not read CLEAN); if it asks for none, the file is simply deleted; if the log
# holds no N-SP6 line there at all (the reader did not finish), nothing is opened and the file is kept until you are
# told, the log sent. Open each such line's client by the number after the word client (never the application's):
# uCRM's address kept to https://, the server's name and any port, then /crm/client/<that number>, that number checked
# in the address before anything is changed; never by searching for the number; count one whose page shows no client.
# Change its services only as §7.4 step 2 says: what the cancel asked (End service: end each Active or Suspended
# service; Suspend only: suspend each Active one), or left, nothing else; a service whose status word is none of
# Active, Suspended and Ended, a later sign-up, and one you cannot tell (of several, one started in the line's month,
# or any on a "cancelled no date" line) are left alone. A service already Ended needs nothing, and on a Suspend only
# line neither does one that is not Active: neither is counted. Seven counts are kept as you go and reported back
# alone, never an id, a name or a phone number: clients looked at; services ended; services suspended; services chosen
# to be left; services left as later sign-ups; services left as ones you could not tell (on an End service line, one
# whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then the
# file is deleted.
# Before deployment, when a file may have been written there and none was kept here, that is said once more before
# '== exit N ==': if N-SP6's line says to check clients "from the private file", there is none to open, and the
# readings are run again, without --after, for the ids; if it asks for no check, the ids are not needed.
#
# The log: /root/dnb-sales/services-path-readings-<UTC>.log, mode 600 in a folder of mode 700 (DNB_SALES_LOG_DIR moves
# it and the lock; DNB_SP_TMP, UCRM_CONTAINER and IN_CONTAINER move the container's folder, the container and the
# plugin: all for a rehearsal). Send back the LOG FILE (cat it), never a copy of the terminal, and never the private
# file.
#
# Exit: 0 every reading made (a reading that is not CLEAN is still made); 3 a reading NOT READ, PARTIAL or
# INDETERMINATE, a request the reader refused or a PHP notice, or the reader stopped (it says why) or did not finish
# (docker exec itself ending with any other code: the container, its shell or a signal), or the run was interrupted
# (Ctrl-C, a dropped SSH session, a TERM: never 129, 130, 141 or 143), or the log's writing ended with an error (mask
# or tee ending with a code other than 0), or NOT CLEAN (after exit 2 or 255 it keeps that exit): the private file
# could not be copied out, was not a regular file of the owner's of at most 1 MiB in a folder of mode 700, or could not
# be checked for, or this run's folders could not be shown removed from the container's /tmp, or that /tmp held
# another run's folders, or a private folder of ids whose file was not kept here (removed, unseen); 1 this wrapper
# refused, printing one REFUSED line and making no log (a wrong argument; docker, timeout or
# flock missing; DNB_SP_TMP not an absolute path; the reader not beside this script; no installed plugin; --after with
# no installed lib/UcrmClientServices.php; no data directory, no book, or its owner unreadable or root; the
# container's own tools not answering as they should; another run of this script under way here; a reader of another
# run still running in the container, or that check not made; the token, the log folder, the lock file or the log file
# not made), having changed nothing (its own log folder and the empty lock file in it aside); 2 the reader refused its
# arguments (they are checked here first, so it should not happen); 255 PHP itself stopped on a fatal error. With
# --after, a run ending with any exit but 0 says 'NOT held' once more (Part U, this script's part, root docs/83 §7.3:
# Part U stays off) just before '== exit N ==', after every NOT CLEAN — or, when the log may be incomplete (a signal
# interrupted the readings, or the log's writing ended with an error), after the line that says so, unless the log
# already holds that 'NOT held': a 'held' in the owner's block above it then does not stand.
#
# Ctrl-C, or a dropped SSH session: docker exec without a terminal does not pass the signal into the container, so the
# reader there would go on. A signal to this script is taken when the readings' pipeline has ended (a signal to it
# alone lets the readings finish; one to the terminal's whole group ends them first), so nothing below runs beside
# them. As this script ends however it ends, it first stops this run's reader in the container (every process there
# whose arguments hold this run's token), then removes this run's folders, and then removes the private file here
# unless the log names it; that cleaning ignores a second Ctrl-C or a hang-up, and each container call in it gives up
# after 20 s. After a signal it appends to the log a line saying the readings were interrupted (or, when the signal was
# taken once they had ended, a NOTE that the log is whole and its '== exit N ==' stands), then one saying whether this
# run's reader in the container was still running ('not running (it had ended, or had not started)', or 'stopped now')
# and what was left in the container's /tmp. A run whose log's writing ended with an error (mask or tee ended with a
# code other than 0) says so in the same way, the log above then perhaps incomplete; with no signal taken, its last
# line begins '== after the log's writing ended with an error:'.
set -uo pipefail
umask 077
PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
CTMP="${DNB_SP_TMP:-/tmp}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
READER="$HERE/services-path-readings.php"
refuse() { printf 'services-path-readings: REFUSED — %s. Nothing was changed.\n' "$*" >&2; exit 1; }
mask() { sed -u -E 's/[0-9]{9,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{9,}/<digits>/g'; }

# ── the arguments: --days N and --after, each once ──
DAYS=""; AFTER=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --days)  [ -z "$DAYS" ] && [ "$#" -ge 2 ] || refuse "--days takes one number, once"; DAYS="$2"; shift 2 ;;
    --after) [ -z "$AFTER" ] || refuse "--after is taken once"; AFTER=1; shift ;;
    *) refuse "unknown argument (only --days N and --after are taken)" ;;
  esac
done
DAYS="${DAYS:-14}"; AFTER="${AFTER:-0}"
[[ "$DAYS" =~ ^([1-9]|[12][0-9]|30)$ ]] || refuse "--days takes a whole number from 1 to 30"
case "$CTMP" in /*) ;; *) refuse "DNB_SP_TMP must be an absolute path" ;; esac

[ -f "$READER" ] || refuse "scripts/services-path-readings.php is missing beside this script"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
command -v timeout >/dev/null 2>&1 || refuse "timeout is not available here (every call that cleans up is bounded by it)"
command -v flock >/dev/null 2>&1 || refuse "flock is not available here (it keeps a second run from starting beside this one)"
for f in lib/CrmApiClient.php lib/WaAutoReplyService.php lib/PluginConfig.php; do
  docker exec "$CONTAINER" test -f "$IN_CONTAINER/$f" </dev/null 2>/dev/null \
    || refuse "no installed plugin with $f at $IN_CONTAINER in the '$CONTAINER' container"
done
if [ "$AFTER" = 1 ]; then
  docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/UcrmClientServices.php" </dev/null 2>/dev/null \
    || refuse "--after: the installed plugin has no lib/UcrmClientServices.php (the fix is not deployed)"
fi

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
# The container's own tools that the checks below rely on, asked once as the book's owner before anything is made (no
# earlier script ran them in this container): tr turning NULs into lines, head -c, wc, stat -c "%u %a" (the owner's uid
# and a mode), sed on /proc/N/stat, and kill -0. A tool missing, or answering otherwise, is a refusal here, never a
# check that later counts nothing and reads as "none" (the scans of /proc), nor a private file never copied out.
TOOLS="$(timeout -k 5 20 docker exec -u "$OWNER" "$CONTAINER" sh -c 'f="/proc/$$/cmdline"
  [ "$(( $(printf "a\000b\000" | tr "\000" "\n" | wc -l) ))" -eq 2 ] && [ "$(( $(head -c 2 "$f" | wc -c) ))" -eq 2 ] \
    && case "$(stat -c "%u %a" "/proc/$$")" in "$1 "[0-7][0-7][0-7]) true ;; *) false ;; esac \
    && case "$(sed -n "s/.*) \(.\).*/\1/p" "/proc/$$/stat")" in [A-Za-z]) true ;; *) false ;; esac \
    && kill -0 "$$" && echo "tools ok"' _ "${OWNER%%:*}" </dev/null 2>/dev/null)" || TOOLS=""
[ "$TOOLS" = "tools ok" ] || refuse "the tools this script needs in the '$CONTAINER' container (tr, head -c, wc, stat -c, sed, kill) could not be run there, or did not answer as expected"

TOKEN="$(od -An -N6 -tx1 /dev/urandom 2>/dev/null | tr -cd '0-9a-f')"
[[ "$TOKEN" =~ ^[0-9a-f]{12}$ ]] || refuse "no token could be made for this run"
mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
# One run at a time: a second run would sweep this one's folders in the container and share its log. The lock is held
# by this script and every process it starts, until the last of them ends.
exec 9>>"$LOG_DIR/.services-path-readings.lock" || refuse "the lock file in $LOG_DIR could not be opened"
flock -n 9 || refuse "another run of this script is under way here (it holds $LOG_DIR/.services-path-readings.lock): run it once, on its own"
# Nor beside a reader of another run still running in the container (one an interrupted run could not stop): its
# folders would be swept from under it. A reader's arguments are "-- <plugin> <data dir> <days> <0|1> <12 hex>".
# The control first: this shell's own arguments, read the way every other process's are, must show the plugin's path
# among them. If they do not (/proc not readable, or a tr that does not turn NULs into lines), the scan could only
# count 0: it is not made, "readers ?", a refusal.
RD="$(timeout -k 5 20 docker exec -u "$OWNER" "$CONTAINER" sh -c 'me=$$; n=0
  tr "\000" "\n" < "/proc/$me/cmdline" 2>/dev/null | { while IFS= read -r l; do [ "$l" = "$1" ] && exit 0; done; exit 1; } || { echo "readers ?"; exit 0; }
  for p in /proc/[0-9]*; do [ "${p#/proc/}" = "$me" ] && continue
    if tr "\000" "\n" < "$p/cmdline" 2>/dev/null | { a=1; b=1; c=1; x=1; while IFS= read -r l; do
         [ "$l" = "$1" ] && a=0; [ "$l" = "$2" ] && b=0; [ "$l" = "--" ] && c=0
         case "$l" in [0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]) x=0 ;; esac
       done; [ "$a$b$c$x" = 0000 ]; }; then n=$((n+1)); fi
  done; echo "readers $n"' _ "$IN_CONTAINER" "$PDD" </dev/null 2>/dev/null)" || RD=""
case "$RD" in
  "readers 0") ;;
  "readers "[1-9]*) refuse "a reader of another run of this script is still running in the '$CONTAINER' container (an interrupted run could not stop it): wait for it to end (at most 20 minutes), then run this again" ;;
  *) refuse "whether a reader of another run is still running in the '$CONTAINER' container could not be checked" ;;
esac
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
LOG="$LOG_DIR/services-path-readings-$STAMP.log"
PRIV="$LOG_DIR/services-path-readings-$STAMP-ids.txt"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"

# This run's folders in the container's /tmp — the reader's copy of the book (sp-book-*) and the private folder of ids
# (sp-private-*) — and any left by a reader killed by a signal or an interrupted earlier run, are removed as the book's
# owner, before the reader, after it, and as this script ends however it ends. sweep prints "<removed> <still there>",
# or "?" when the container could not be asked: neither is ever taken for "nothing left".
sweep() {
  local r
  r="$(timeout -k 5 20 docker exec -u "$OWNER" "$CONTAINER" sh -c 'n=0; k=0; for d in "${1:?}"/"${2:?}"*; do [ -d "$d" ] || continue; rm -rf -- "$d" 2>/dev/null && n=$((n+1)); [ -e "$d" ] && k=$((k+1)); done; echo "$n $k"' _ "$CTMP" "$1" 2>/dev/null </dev/null)" || r=""
  case "$r" in *[!0-9\ ]*|'') echo '?' ;; *) echo "$r" ;; esac
}
# This run's reader in the container, stopped: every process there (but this shell) with this run's token as one of
# its arguments, as the book's owner; TERM, up to 5 s (a zombie counts as gone), then KILL; then the processes holding
# the token are counted again. It prints "<signalled> <still running>", or "?" when the container could not be asked.
# The token reaches the container's shell in its environment, never among its own arguments, so that only the reader
# (and docker exec's own client, outside the container) holds it there. The control first: the shell's own arguments,
# read by the same holds(), must show its marker argument; if they do not, no process could be seen holding anything,
# and it prints "nocheck" ("!"): never "0 0", which would say the reader was not running.
stop_reader() {
  local r
  r="$(timeout -k 5 20 docker exec -u "$OWNER" -e "SPR_TOKEN=$TOKEN" "$CONTAINER" sh -c 't="$SPR_TOKEN"; me=$$; hit=""; s=0
    holds() { tr "\000" "\n" < "$1/cmdline" 2>/dev/null | { while IFS= read -r l; do [ "$l" = "$2" ] && exit 0; done; exit 1; }; }
    [ -n "$t" ] || exit 1
    holds "/proc/$me" "$1" || { echo nocheck; exit 0; }
    for p in /proc/[0-9]*; do n="${p#/proc/}"; [ "$n" = "$me" ] && continue
      if holds "$p" "$t"; then kill -TERM "$n" 2>/dev/null && { hit="$hit $n"; s=$((s+1)); }; fi; done
    i=0; while [ -n "$hit" ] && [ "$i" -lt 5 ]; do left=""; for n in $hit; do st="$(sed -n "s/.*) \(.\).*/\1/p" "/proc/$n/stat" 2>/dev/null)"; [ -n "$st" ] && [ "$st" != Z ] && left="$left $n"; done; hit="$left"; [ -n "$hit" ] && sleep 1; i=$((i+1)); done
    for n in $hit; do kill -KILL "$n" 2>/dev/null; done; [ -n "$hit" ] && sleep 1
    a=0; for p in /proc/[0-9]*; do n="${p#/proc/}"; [ "$n" = "$me" ] && continue
      st="$(sed -n "s/.*) \(.\).*/\1/p" "$p/stat" 2>/dev/null)"; { [ -n "$st" ] && [ "$st" != Z ]; } || continue
      if holds "$p" "$t"; then a=$((a+1)); fi; done
    echo "$s $a"' _ spr-stop-self </dev/null 2>/dev/null)" || r=""
  case "$r" in nocheck) echo '!' ;; ''|*[!0-9\ ]*) echo '?' ;; *) echo "$r" ;; esac
}
stopword() { case "$1" in '?'|'') echo 'NOT KNOWN (the container could not be asked)' ;; '!') echo 'NOT KNOWN (the container could not read its own processes: none was checked)' ;; "0 0") echo 'not running (it had ended, or had not started)' ;; *" 0") echo 'stopped now' ;; *) echo "NO (${1##* } process(es) of this run still running)" ;; esac; }
leftword() { case "$1" in '?'|'') echo 'NOT KNOWN (the container could not be asked)' ;; "0 0") echo 'none there' ;; *" 0") echo "${1%% *} removed" ;; *) echo "${1%% *} removed, ${1##* } could NOT be removed" ;; esac; }
ABNORMAL=""; WRITER=""   # WRITER: the exit of mask or tee when the log's writing ended with an error (below)
finish() {
  trap '' INT QUIT HUP TERM   # a second Ctrl-C, or the hang-up of a dropped session, must not cut the cleaning short
  local st bk pv
  st="$(stop_reader)"
  bk="$(sweep sp-book-)"; pv="$(sweep sp-private-)"
  rm -f -- "$PRIV.part" 2>/dev/null
  if [ -e "$PRIV" ] && ! grep -qF -- "N-SP6's private file (the application and uCRM client ids" "$LOG" 2>/dev/null; then rm -f -- "$PRIV" 2>/dev/null; fi
  if [ -n "$ABNORMAL" ]; then
    # 'after a signal' whenever one was taken; 'after the log's writing ended with an error' when that alone made the
    # run abnormal. Each folder is the container's, in its /tmp: never the private file beside the log
    printf '== after %s: this run\x27s reader in the container: %s · copy of the book in its /tmp: %s · private folder of ids in its /tmp: %s ==\n' \
      "$([ -n "$WRITER" ] && [ -z "$GOT" ] && echo "the log's writing ended with an error" || echo 'a signal')" \
      "$(stopword "$st")" "$(leftword "$bk")" "$(leftword "$pv")" | mask >> "$LOG" 2>/dev/null
  fi
}
# A signal is taken when the pipeline below has ended, never during it: finish never runs beside the readings.
GOT=""
trap 'GOT="${GOT:-INT}"' INT; trap 'GOT="${GOT:-HUP}"' HUP; trap 'GOT="${GOT:-TERM}"' TERM; trap 'GOT="${GOT:-QUIT}"' QUIT
trap finish EXIT

{
  printf '== services-path-readings — %s — read only%s ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$([ "$AFTER" = 1 ] && echo ' — after deployment (--after)')"
  printf '  installed commit %s · the reader %s\n' \
    "$(docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit" 2>/dev/null </dev/null | tail -n1 | tr -cd '0-9a-f')" \
    "$(sha256sum "$READER" | cut -c1-12 | sed 's/..../& /g; s/ $//')"   # in fours, so the mask can never hide it
  for kind in sp-book- sp-private-; do
    LEFT="$(sweep "$kind")"
    case "$LEFT" in
      "0 0") ;;
      '?') printf '  NOTE: the container\x27s /tmp could not be checked for a folder left by an earlier run\n' ;;
      *" 0") printf '  NOTE: %s folder(s) left by an interrupted earlier run were removed\n' "${LEFT%% *}" ;;
      *) printf '  NOTE: %s folder(s) left by an earlier run could NOT be removed\n' "${LEFT##* }" ;;
    esac
  done
  # log_errors=0 and an empty error_log: nothing is appended to a php.ini error log; opcache off: no cache file is written
  docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD" -e "TMPDIR=$CTMP" "$CONTAINER" \
    php -d display_errors=stderr -d log_errors=0 -d error_log= -d opcache.enable_cli=0 -- \
    "$IN_CONTAINER" "$PDD" "$DAYS" "$AFTER" "$TOKEN" < "$READER" 2>&1
  rc=$?
  # The reader's own exits are 0, 2 (its arguments), 3 and 255 (PHP's fatal error). Any other is docker exec's own
  # (1 the container, 126/127 its php, 137 a kill, …): the reader did not finish, and its readings are not all made.
  case "$rc" in
    0|2|3|255) ;;
    *) printf '\n== the reader did not finish: docker exec ended with exit %d (the container, its php or a signal stopped it) — its readings are not all made ==\n' "$rc"; rc=3 ;;
  esac
  notclean() { case "$rc" in 2|255) ;; *) rc=3 ;; esac; }
  # N-SP6's ids: copied out of the container, never through the terminal or the log; only the file's name and its line
  # count are printed. Whether the reader wrote the file is asked, and an answer that is not yes or no is NOT CLEAN.
  # Copied only if it is a regular file (not a link, a FIFO or a device) of the book's owner, at most 1 MiB, in a folder
  # of the owner's of mode 700 (any process in the container could make the folder first: its name is in the reader's
  # arguments); the copy is bounded to 1 MiB and checked by its lines and its bytes.
  PF="$CTMP/sp-private-$TOKEN/ids.txt"; KEPT=0; NK=""
  PFS="$(timeout -k 5 20 docker exec -u "$OWNER" "$CONTAINER" sh -c 'f="$1"; d="${f%/*}"
    if [ ! -e "$f" ] && [ ! -L "$f" ]; then echo no
    elif [ -f "$f" ] && [ ! -L "$f" ] && [ -d "$d" ] && [ ! -L "$d" ] && [ "$(stat -c "%u %a" "$d")" = "$2 700" ] && [ "$(stat -c %u "$f")" = "$2" ] && [ "$(( $(wc -c < "$f") ))" -le 1048576 ]; then echo yes
    else echo odd; fi' _ "$PF" "${OWNER%%:*}" </dev/null 2>/dev/null)" || PFS=""
  case "$PFS" in
    odd)
      printf '\n== NOT CLEAN: N-SP6\x27s private file is not a regular file of the book\x27s owner of at most 1 MiB in a folder of the owner\x27s of mode 700 (something else made it, or it is too large): not copied, none was kept here — send the log ==\n'
      notclean ;;
    yes)
      if ( umask 077; timeout -k 5 60 docker exec -u "$OWNER" "$CONTAINER" head -c 1048576 "$PF" </dev/null > "$PRIV.part" 2>/dev/null ) && chmod 600 "$PRIV.part" \
         && NB="$(timeout -k 5 20 docker exec -u "$OWNER" "$CONTAINER" sh -c 'echo "$(( $(wc -l < "$1") )) $(( $(wc -c < "$1") ))"' _ "$PF" </dev/null 2>/dev/null)" \
         && [[ "$NB" =~ ^[0-9]+\ [0-9]+$ ]] && N="${NB%% *}" && [ "$NB" = "$(( $(wc -l < "$PRIV.part") )) $(( $(wc -c < "$PRIV.part") ))" ] && mv -f -- "$PRIV.part" "$PRIV"; then
        KEPT=1
        printf '\n  N-SP6\x27s private file (the application and uCRM client ids, %s line(s)): %s — mode 600. It is not the log: never send it or show it. Once the log is sent, open it on the server with:  less %s  (q closes it). Open only the lines that begin with a word the N-SP6 line under "== for the owner ==" asks to check ("none live" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under "== for the owner ==" at all (the reader did not finish), open nothing and keep the file until you are told: send the log. For each such line, open its client by the number after the word client (never the application\x27s): with uCRM open in the browser, keep only https://, the server\x27s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client\x27s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading "cancelled no date", as one you cannot tell; and leave any you cannot tell. A service already Ended needs nothing, and on a Suspend only line neither does one that is not Active: count neither. Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then delete the file with:  rm %s\n' "$N" "$PRIV" "$PRIV" "$PRIV"
      else
        rm -f -- "$PRIV.part" "$PRIV" 2>/dev/null
        printf '\n== NOT CLEAN: N-SP6\x27s private file could not be copied out of the container: none was kept here — send the log ==\n'
        notclean
      fi ;;
    no) ;;
    *) printf '\n== NOT CLEAN: whether N-SP6 wrote a private file could not be checked in the container: none was kept here — send the log ==\n'
       notclean ;;
  esac
  # NK: a private file may have been written, and none is kept here — the question answered odd, or yes with the copy
  # failing (when the private folder is gone by the after-sweep, this alone says so), or not answered; the after-sweep
  # below adds a private folder of ids it finds with no file kept (removed unseen, or one that may remain)
  case "$PFS" in no) ;; yes) [ "$KEPT" = 1 ] || NK=1 ;; *) NK=1 ;; esac
  for kind in sp-book- sp-private-; do
    LEFT="$(sweep "$kind")"
    what="$([ "$kind" = sp-book- ] && echo 'copy of the book' || echo 'private folder of ids')"
    # this run makes at most one folder of each kind: more than one is another run's, removed unseen
    case "$kind:$LEFT" in
      sp-book-:[2-9]" "*|sp-book-:[1-9][0-9]*" "*|sp-private-:[2-9]" "*|sp-private-:[1-9][0-9]*" "*)
        printf '== NOT CLEAN: the container\x27s %s held %s folder(s) of one kind (%s) after the reader, more than this run makes: another run\x27s were removed, unseen — send the log ==\n' "$CTMP" "${LEFT%% *}" "$what"
        notclean ;;
    esac
    case "$LEFT" in
      "0 0") ;;
      *" 0") if [ "$kind" = sp-book- ]; then
               # one: this run's own; two or more: the NOT CLEAN above already says they were removed
               [ "$LEFT" = "1 0" ] && printf '  NOTE: this run\x27s reader left its copy of the book in the container\x27s /tmp: removed now\n'
             elif [ "$KEPT" = 1 ]; then printf '  the container\x27s copy of the ids (its private folder): removed — the file named above is now the only copy\n'
             else
               # a private folder this run did not keep a file from: the ids in it were removed unseen
               NK=1
               printf '== NOT CLEAN: the container held %s private folder(s) of ids whose file was not kept here: removed, unseen — send the log ==\n' "${LEFT%% *}"
               notclean
             fi ;;
      *) [ "$kind" = sp-private- ] && [ "$KEPT" = 0 ] && NK=1   # a private folder of ids that may remain, no file kept
         printf '== NOT CLEAN: a %s may remain in the container\x27s %s (%s) — send the log ==\n' "$what" "$CTMP" "$([ "$LEFT" = '?' ] && echo 'it could not be checked' || echo "${LEFT##* } folder(s) could not be removed")"
         notclean ;;
    esac
  done
  # before deployment, N-SP6's ids not kept here where a private file may have been written (NK, above): the owner's
  # block may say to check the clients "from the private file", which is not here (root docs/83 §7.4 step 2); if it
  # asks for no check, the ids are not needed. Said once, whatever N-SP6 wrote; the NOT CLEAN line that says why makes
  # the exit 3
  if [ "$AFTER" != 1 ] && [ -n "$NK" ]; then
    printf '== N-SP6\x27s ids, if it wrote any, were not kept here. If the N-SP6 line under "== for the owner ==" says to check clients "from the private file", there is no file to open: send this log, then run the readings again, without --after, to get the ids (root docs/83 §7.4 step 2). If it asks for no check, the ids are not needed ==\n'
  fi
  # with --after, the owner's block above holds a 'held' only if the == exit N == line below reads == exit 0 == (root
  # docs/83 §7.3): a run that ends otherwise says so once more, here, after every NOT CLEAN (the sweeps' included)
  if [ "$AFTER" = 1 ] && [ "$rc" != 0 ]; then
    printf '== Part U, this script\x27s part: NOT held — this run ends with exit %d (the lines above say why), and root docs/83 §7.3 needs exit 0: Part U stays off, whatever the block above says — send the log, and run this with --after again only when told ==\n' "$rc"
  fi
  printf '\n== exit %d ==\n' "$rc"
  exit "$rc"
} | mask | tee -a "$LOG"
ps=("${PIPESTATUS[@]}"); rc="${ps[0]}"
# The log may be incomplete in two cases. The signal case: the pipeline ended by a signal (a Ctrl-C, a hang-up, a TERM, or
# a write to a terminal that is gone), its own end never reached. The writer case: the readings' part ended (rc below
# 128, or 255), but mask or tee ended with a code other than 0 (a signal to the whole group once the readings had
# ended, or a write that failed), so the log may lack its last lines; W, its code, is the first of the two not 0.
# Each is said in the log (written straight to it: tee may be gone) and on the terminal, with Part U's NOT held after
# it when --after was given, unless the log already holds a NOT held (the pipeline's own, printed before it ended:
# said once, not twice); exit 3. A signal taken in neither case, once the readings had ended, leaves the log whole.
if [ "$rc" -lt 128 ] || [ "$rc" = 255 ]; then
  if [ "${ps[1]:-0}" != 0 ]; then WRITER="${ps[1]}"; elif [ "${ps[2]:-0}" != 0 ]; then WRITER="${ps[2]}"; fi
fi
if [ -n "$WRITER" ] || { [ "$rc" -ge 128 ] && [ "$rc" != 255 ]; }; then
  if [ -n "$WRITER" ]; then
    ABNORMAL="the log's writing ended with an error (exit $WRITER${GOT:+, $GOT})"
    printf '\n== interrupted: the log\x27s writing ended with an error (exit %s%s) — the log above may be incomplete; the last line says what was cleaned up — send the log ==\n' "$WRITER" "${GOT:+, $GOT}" | mask >> "$LOG" 2>/dev/null
  else
    ABNORMAL="interrupted (exit $rc${GOT:+, $GOT})"
    printf '\n== interrupted: the readings were stopped by a signal (exit %s%s) — the log above is incomplete; the last line says what was cleaned up — send the log ==\n' "$rc" "${GOT:+, $GOT}" | mask >> "$LOG" 2>/dev/null
  fi
  PUI="== Part U, this script's part: NOT held — the log may be incomplete, and root docs/83 §7.3 needs exit 0: Part U stays off, whatever the block above says — send the log, and run this with --after again only when told =="
  PUW=""; [ "$AFTER" = 1 ] && ! grep -qF -- "== Part U, this script's part: NOT held" "$LOG" 2>/dev/null && PUW=1
  if [ -n "$PUW" ]; then printf '%s\n' "$PUI" | mask >> "$LOG" 2>/dev/null; fi
  if [ -n "$WRITER" ]; then printf '\n== interrupted: the log\x27s writing ended with an error — the log may be incomplete ==\n' 2>/dev/null
  else printf '\n== interrupted: the readings were stopped by a signal — the log is incomplete ==\n' 2>/dev/null; fi
  if [ -n "$PUW" ]; then printf '%s\n' "$PUI" 2>/dev/null; fi
  rc=3
elif [ -n "$GOT" ]; then
  ABNORMAL="a $GOT reached this script"
  printf '\n  NOTE: a signal (%s) reached this script while the readings ran: it was taken once they had ended, so the log above is whole and its == exit N == line stands\n' "$GOT" | mask >> "$LOG" 2>/dev/null
fi
printf '\nThe log: %s — send it back with:  cat %s\n' "$LOG" "$LOG"
exit "$rc"
