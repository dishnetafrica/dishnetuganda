#!/usr/bin/env bash
#
# run.sh — the harness for scripts/no-ai-tag-readings.{sh,php} (Part XT's read-only readings, root docs/78 §XT.6.1,
# §XT.6.3), as root, from any folder. It leaves nothing behind. Run it ALONE: never beside a release suite pass or a
# rehearsal (known limit 6).
#
# A sandbox install: the INSTALLED plugin tree (release/5.18.107, git archive 771a3c1), its ucrm.json, a data folder
# with kyc_config.json, a WAL-mode book (closed: no -wal or -shm beside it) and a webhook log built by build.php
# (fictitious records; planted PLANT_* strings and fictitious numbers that must never be printed), a fake uCRM
# (ucrm.php under php -S) that logs every request, and a fake `docker` that runs `exec -u UID:GID -e K=V` through
# setpriv as uid 1000. Scenarios:
#   S1  the run with every option: each reading's expected lines; privacy (no PLANT_* string, no phone digits, no key,
#       no address); read-only (every file of the plugin and its data folder unchanged, none added — the book read
#       immutable makes no -wal or -shm; uCRM asked GET only, on four paths, with the plugin's key); the log is mode 600
#       and holds what the terminal showed
#   S2  client-tags answers 404: INCONCLUSIVE, the body never printed     S3  uCRM down: NOT READ, the rest still read
#   S4  wrong arguments: refused before anything is read, no log           S5  a root-owned book: refused
#   S6  a client without the tag: ABSENT, exit 3                            S7  an empty cache and no webhook log
#   S8  clients/<id> answers 200 with no body                               S9  a window the log does not cover
#   S10 the wrapper's mask, through a stand-in reader                       S11 the plugin keeps the book open: NOT READ
#   S11b the plugin closes it during the wait: read after waiting           S12 tag 19 carries another name: withheld
#   S13 an unknown client: 404, the body never printed                      S14 null fields: UNKNOWN, null isLead a lead
#   S15 the settings' zone differs from the webhook's: the log read in the webhook's
#   S16 ucrm.json names the data folder (the sandbox otherwise has no pluginDataDir, as the server)
#   S17 a book whose applications cannot be read: N-XT4 and N-XT5b NOT READ, no verdict invented
#   S18 the book changes between the two readings (a copy paused there, the change made once it says it is paused):
#       (a) the plugin opens it, (b) the file is touched, (c) its rows change while the file's id is not compared —
#       each NOT READ, nothing derived from it. These are R14–R16's positive controls.
#   S19 a PHP warning (a tag whose name is a list): counted and placed, never its text; exit 3
#   S20 the reader stops on an uncaught error (a copy that throws): placed, never its text; exit 3
#   S21 the reader's stderr: through the mask, and into the log
#   S22 the install's country cannot be read: the converter NOT READ, counted once, no verdict and no 0 invented
#   S23 --since, and none of a client's notices in the window: its window count, INCONCLUSIVE
#   S24 a cache refresh that failed, and a saved cache whose customer index failed: both labelled
# then weakened copies — each must be caught, and each run must reach the reader's last line (a crashed copy proves
# nothing): of the reader (R1–R22) and of the wrapper (X1–X6).
#
# Every block declares how many assertions it makes, and a block that makes another number FAILS: review 3 found that
# S18 had called mkcopy before its definition, so all twelve of its checks were skipped in silence and the run still
# read "ALL PASSED". A command the harness cannot find is recorded and FAILS at the end, and every helper must be
# defined before the first scenario.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRCREPO="$(cd "$HERE/../../.." && pwd)"
COMMIT=771a3c1
PLUGIN=dishnet-hybrid-sudan
WRAP="$SRCREPO/scripts/no-ai-tag-readings.sh"; READ="$SRCREPO/scripts/no-ai-tag-readings.php"
[ "$(id -u)" = 0 ] || { echo "run as root (it drops to uid 1000 for the container's user)"; exit 2; }
command -v setpriv >/dev/null || { echo "setpriv is needed"; exit 2; }
git -C "$SRCREPO" cat-file -e "$COMMIT^{commit}" 2>/dev/null || { echo "this checkout lacks $COMMIT"; exit 2; }

SB="$(mktemp -d /tmp/naxt-XXXXXX)"; chmod 755 "$SB"
UPID=""; HPID=""
cleanup() { [ -n "$HPID" ] && touch "$SB/release" 2>/dev/null; [ -n "$UPID" ] && kill "$UPID" 2>/dev/null; wait 2>/dev/null; rm -rf "${SB:?}"; }
trap cleanup EXIT
: > "$SB/cnf"
# bash calls this for a command it cannot find, in a separate environment: so it writes to a file, read at the end
command_not_found_handle() { printf '%s\n' "$1" >> "$SB/cnf"; printf 'harness: command not found: %s\n' "$1" >&2; return 127; }
PASS=0; FAIL=0
ok()    { PASS=$((PASS + 1)); echo "  ok   $1"; }
bad()   { FAIL=$((FAIL + 1)); echo "  FAIL $1"; [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/       /' | head -30; return 0; }
check() { if [ "$1" = "$2" ]; then ok "$3"; else bad "$3" "got [$1], wanted [$2]"; fi; }
has()   { if grep -qF -- "$2" <<< "$1"; then ok "$3"; else bad "$3" "not found: $2"; fi; }
hasnt() { if grep -qF -- "$2" <<< "$1"; then bad "$3" "found: $2"; else ok "$3"; fi; }
hasre() { if grep -qE -- "$2" <<< "$1"; then ok "$3"; else bad "$3" "no match: $2"; fi; }
# a block: its id, what it shows, and how many assertions it makes. The previous block is closed first.
SCEN=""; SCEN_WANT=0; SCEN_AT=0
scen() { scen_close; SCEN="$1"; SCEN_WANT="$3"; SCEN_AT=$((PASS + FAIL)); echo "-- $1 $2"; }
scen_close() {
  [ -n "$SCEN" ] || return 0
  local id="$SCEN" n=$((PASS + FAIL - SCEN_AT)); SCEN=""
  if [ "$n" = "$SCEN_WANT" ]; then ok "$id: all $n of its assertions made"
  else bad "$id: $n assertion(s) made, $SCEN_WANT declared — part of the block was skipped, or it changed without its count"; fi
}

# ── the sandbox ──────────────────────────────────────────────────────────────────────────────────────────────────────
mkdir -p "$SB/plugins" "$SB/bin" "$SB/logs" "$SB/ucrm-state"
git -C "$SRCREPO" archive "$COMMIT" "$PLUGIN" | tar -x -C "$SB/plugins" || { echo "archive failed"; exit 2; }
P="$SB/plugins/$PLUGIN"; D="$SB/plugins/.$PLUGIN-data"
PROFILE="$P/profiles/uganda.json"; PMODE="$(stat -c %a "$PROFILE")" || { echo "no profiles/uganda.json in the archive"; exit 2; }
PORT=$(( 20000 + RANDOM % 20000 ))
: > "$SB/ucrm.log"; chmod 666 "$SB/ucrm.log"
start_ucrm() { UCRM_LOG="$SB/ucrm.log" UCRM_STATE="$SB/ucrm-state" php -S "127.0.0.1:$PORT" "$HERE/ucrm.php" >/dev/null 2>&1 & UPID=$!
               for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/api/v2.1/client-tags" && break; sleep 0.1; done; : > "$SB/ucrm.log"; }
stop_ucrm() { [ -n "$UPID" ] && { kill "$UPID" 2>/dev/null; wait "$UPID" 2>/dev/null; }; UPID=""; }
build() { php -d log_errors=0 "$HERE/build.php" "$P" "$D" "http://127.0.0.1:$PORT" "${1:-}" >/dev/null || { echo "build.php failed"; exit 2; }
          chown -R 1000:1000 "$D"; chmod 755 "$SB/plugins"; }
# a plugin process of uid 1000 holding the book open (its -wal and -shm then exist), until told to let go
hold() { rm -f "$SB/release"; setpriv --reuid=1000 --regid=1000 --clear-groups php -r '$p = new PDO("sqlite:" . $argv[1]); $p->query("SELECT COUNT(*) FROM kyc_applications")->fetchColumn(); $n = 0; while (!is_file($argv[2]) && $n++ < 3000) usleep(100000); $p = null;' "$D/plugin.sqlite3" "$SB/release" & HPID=$!
         for _ in $(seq 50); do [ -f "$D/plugin.sqlite3-shm" ] && break; sleep 0.1; done; }
unhold() { [ -n "$HPID" ] && { touch "$SB/release"; wait "$HPID" 2>/dev/null; }; HPID=""; rm -f "$SB/release"; }

cat > "$SB/bin/docker" <<SH
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$SB/docker.log"
[ "\$1" = exec ] || { echo "fake docker: only exec" >&2; exit 1; }; shift
user=""; envs=(); while :; do case "\$1" in -u) user="\$2"; shift 2 ;; -e) envs+=("\$2"); shift 2 ;; -i) shift ;; *) break ;; esac; done
[ "\$1" = ucrm ] || { echo "Error: No such container: \$1" >&2; exit 1; }; shift
E=(env -i PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin HOME=/tmp "\${envs[@]}")
if [ -n "\$user" ]; then exec setpriv --reuid="\${user%%:*}" --regid="\${user##*:}" --clear-groups "\${E[@]}" "\$@"; else exec "\${E[@]}" "\$@"; fi
SH
chmod 755 "$SB/bin/docker"

# ── the helpers: every one defined here, before the first scenario ──────────────────────────────────────────────────
snap() { (cd "$SB/plugins" && find . -type f -print0 | sort -z | xargs -0 sha256sum); }
run_wrap() {  # $1 = the wrapper (it reads the reader beside it); the rest = its arguments
  local w="$1"; shift; rm -f "$SB/logs/"*
  OUT="$(PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_XT_WAIT="${XT_WAIT:-3}" bash "$w" "$@" 2>&1 </dev/null)"; RC=$?
  LOGF="$(ls "$SB/logs/"no-ai-tag-readings-*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
}
leaks() {  # $1 = text: every planted string, fictitious phone digits, key or address it holds (the cat line excluded)
  local t; t="$(grep -v '^The log: ' <<< "$1")"; local leaked=""
  for s in $(grep -ohE 'PLANT_[A-Za-z0-9_]+' "$HERE/build.php" "$HERE/ucrm.php" "$HERE/run.sh" | sort -u); do grep -qF "$s" <<< "$t" && leaked="$leaked $s"; done
  for s in 70000020 70000021 '700 000 2' 98761 'PLANT@' 2540700 '0.0.0.9' 127.0.0.1 "port $PORT" "$PORT"; do grep -qF -- "$s" <<< "$t" && leaked="$leaked $s"; done
  printf '%s' "${leaked:- none}"
}
privacy() { check "$(leaks "$1")" " none" "$2: nothing planted, no phone digits, no key, no address"; }
ended() { grep -qE '^== done: ' <<< "$OUT"; }   # the reader reached its last line
mkcopy() {  # $1 = id, $2 = which file (php|sh), then anchor/replacement pairs, each anchor exactly once; sets W
  local d="$SB/w-$1"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$READ" "$d/"; local f="$d/no-ai-tag-readings.$2" id="$1"; shift 2
  python3 -I -c 'import sys
s = open(sys.argv[1]).read(); p = sys.argv[2:]
assert p and len(p) % 2 == 0, "pairs"
for a, b in zip(p[0::2], p[1::2]):
    assert s.count(a) == 1, ("anchor", a[:60], s.count(a))
    s = s.replace(a, b)
open(sys.argv[1], "w").write(s)' "$f" "$@" || { bad "$id: the copy could not be made"; return 1; }
  W="$d/no-ai-tag-readings.sh"
}
caught() {  # $1 id, $2 yes|no, $3 what; a copy that did not reach its last line proves nothing
  if ! ended; then bad "$1 not staged (the copy did not reach its last line)"; elif [ "$2" = yes ]; then ok "$1 caught ($3)"; else bad "$1 NOT caught ($3)"; fi
}
leaked() { [ "$(leaks "$OUT")" != " none" ] && echo yes || echo no; }
# S18 and R14–R16: a copy that says it is paused between its two readings (on stderr, so the log shows it at once),
# then sleeps; the change is made only once the log shows the pause, so it falls between the two readings
PAUSE_A="\$r2 = readBookOnce(\$book, \$ids['test'] > 0);"
PAUSE_B="fwrite(STDERR, \"S18-PAUSE\\n\"); usleep(6000000); \$r2 = readBookOnce(\$book, \$ids['test'] > 0);"
NOID_A="(fileId(\$book) !== \$before ?"; NOID_B="(false ?"
MOVED_A="\$moved = sides(\$book) ? 'a -wal or -shm appeared' : (fileId(\$book) !== \$before ? 'the file moved' : (\$r1['digest'] !== \$r2['digest'] ? 'the two readings differ' : ''));"
pause_run() {  # $1 = hold | touch | write, made while the copy in $W pauses; sets OUT and RC; the book rebuilt after
  rm -f "$SB/logs/"*
  ( run_wrap "$W" 101 --test-client 103; printf '%s' "$OUT" > "$SB/s18.out"; echo "$RC" > "$SB/s18.rc" ) & local bg=$!
  local n=0; until grep -qs 'S18-PAUSE' "$SB/logs/"no-ai-tag-readings-*.log || [ "$n" -ge 200 ]; do sleep 0.1; n=$((n + 1)); done
  case "$1" in
    hold)  hold ;;
    touch) touch -d '+5 seconds' "$D/plugin.sqlite3" ;;
    write) local m; m="$(stat -c %y "$D/plugin.sqlite3")"
           setpriv --reuid=1000 --regid=1000 --clear-groups php -r '$p = new PDO("sqlite:" . $argv[1]); $p->prepare("UPDATE kyc_applications SET data = ? WHERE id = 7")->execute([json_encode(["crm_client_id" => 103, "is_lead" => false])]); $p = null;' "$D/plugin.sqlite3"
           touch -d "$m" "$D/plugin.sqlite3" ;;
  esac
  wait "$bg"; [ "$1" = hold ] && unhold; OUT="$(cat "$SB/s18.out")"; RC="$(cat "$SB/s18.rc")"; build
}
moved() {  # $1 = label, $2 = the reason expected: 4 assertions
  check "$RC" 3 "$1: exit 3"
  check "$(grep -c "  NOT READ — the plugin opened or rewrote the book during the reading ($2); run again in a few minutes. This reader made no file" <<< "$OUT")" 2 "$1: N-XT4 and N-XT5b NOT READ ($2)"
  hasnt "$OUT" "YES, application" "$1: no application verdict from a moved book"; hasnt "$OUT" "-- all records:" "$1: no count from a moved book"
}
THROW_A="/** The tag's name, only when it is the one looked for"
THROW_B="throw new RuntimeException('PLANT_THROW 0700000299');
/** The tag's name, only when it is the one looked for"
for f in ok bad check has hasnt hasre scen scen_close start_ucrm stop_ucrm build hold unhold snap run_wrap leaks privacy ended \
         mkcopy caught leaked pause_run moved; do
  declare -F "$f" >/dev/null || { echo "harness: $f is not defined before the first scenario"; exit 2; }
done

start_ucrm
build

# ── S1 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S1 "the run, every option" 87
check "$(ls "$D" | grep -c 'plugin.sqlite3-')" 0 "the book is closed before the run: no -wal or -shm"
B="$(snap)"; : > "$SB/ucrm.log"
run_wrap "$WRAP" 101 --untagged-client 102 --test-client 103 --since 30
[ -n "${NAXT_KEEP:-}" ] && printf '%s\n' "$OUT" > "$NAXT_KEEP"
check "$RC" 0 "exit 0"
check "$(stat -c %a "$LOGF" 2>/dev/null)" 600 "the log is mode 600"
check "$LOGT" "$(printf '%s\n' "$OUT" | sed '$d' | sed '$d')" "the log holds exactly what the terminal showed before the cat line"
has "$OUT" "The log: $LOGF — send it back with:  cat $LOGF" "it ends with the cat line naming its log"
has "$OUT" "  installed commit 771a3c1 · the reader $(sha256sum "$READ" | cut -c1-12 | sed 's/..../& /g; s/ $//')" "the installed commit and the reader's sum, grouped so the mask never hides it"
has "$OUT" "  the tagged client 101 · untagged client 102 · test client 103 · window 30 minutes" "the run's arguments"
has "$OUT" '  the tag looked for: id 19, named "No Auto Reply" · uCRM configured (source: auto)' "the tag and uCRM's source, never its address"
has "$OUT" "  the webhook log's zone: Africa/Kampala" "the webhook's zone"
hasnt "$OUT" "NOTE: the settings read here say" "the two zones agree here"
# N-XT1
hasre "$OUT" '^  4 tags, in [0-9]+\.[0-9]{2} s · element keys: colorBackground, colorText, id, name$' "N-XT1: the tags counted, timed, their keys"
has "$OUT" "  ids: 5, 19, 20, 84" "N-XT1: every id"
has "$OUT" '  id 19: named "No Auto Reply"' "N-XT1: id 19's name"
has "$OUT" "  other tags with that name (any case): 20" "N-XT1: another tag with the name"
has "$OUT" "  (the other tags' names are not printed)" "N-XT1: no other name"
# N-XT2
hasre "$OUT" '^  read in [0-9]+\.[0-9]{2} s$' "N-XT2: the GET timed"
has "$OUT" "  top-level keys (14): attributes, clientType, contacts, email, firstName, id, isLead, lastName, phone, registrationDate, street1, tags, telephone, username" "N-XT2: the key names"
has "$OUT" "  tags       list(2)" "N-XT2: tags a list"
has "$OUT" "             element keys: colorBackground, colorText, id, name" "N-XT2: a tag's keys"
has "$OUT" "  clientTags absent" "N-XT2: clientTags absent"
has "$OUT" "  attributes list(1)" "N-XT2: attributes a list"
has "$OUT" "             element keys: customAttributeId, id, key, name, value" "N-XT2: an attribute's keys"
has "$OUT" "  tag element forms: object, integer id 2" "N-XT2: the tags' form"
has "$OUT" '  tag id 19: PRESENT, named "No Auto Reply"' "N-XT2: tag 19 present"
has "$OUT" '  an "attributes" element whose id is 19: no' "N-XT2: no attribute carries the tag's id"
has "$OUT" "  phone      null" "N-XT2: phone null"; has "$OUT" "  mobile     absent" "N-XT2: mobile absent"; has "$OUT" "  telephone  string (empty)" "N-XT2: telephone empty"
has "$OUT" "  contacts   list(2)" "N-XT2: two contacts"
has "$OUT" "             element keys: email, id, isBilling, mobile, name, phone, phones" "N-XT2: the contacts' keys"
has "$OUT" "    contact 1: phone string · mobile absent · phones absent" "N-XT2: contact 1's types"
has "$OUT" "    contact 2: phone null · mobile string · phones list(1) · phones[] keys: number, type" "N-XT2: contact 2's types and phones[]"
has "$OUT" "  isLead bool · clientType number" "N-XT2: isLead and clientType types"
# N-XT2b
has "$OUT" "  tags       empty ([] or {} — the two decode alike)" "N-XT2b: tags empty"
has "$OUT" "  the tag field: SENT, empty" "N-XT2b: the empty tag field is sent"
has "$OUT" "  contacts   absent" "N-XT2b: contacts absent"
has "$OUT" "  contacts: LEFT OUT when empty" "N-XT2b: the empty contacts list is left out"
# N-XT4
has "$OUT" "  the book: read twice, immutable and read-only, while the plugin had it closed; the two readings agree" "N-XT4: the book read twice, immutable, the readings agreeing"
hasnt "$OUT" "after waiting" "N-XT4: no wait, the book being closed"
has "$OUT" "  the converter: profile uganda, dial code 256 (the profile), 9 digits after it" "N-XT4: the converter's country"
has "$OUT" "  the last delta sync (client_delta_sync_meta): 2.0 hours ago" "N-XT4: the cache's age"
has "$OUT" "  -- all records: 7 (and 1 elements that are not records)" "N-XT4: records counted, the stray element apart"
has "$OUT" '  the tag field "tags": absent 1 · empty 3 · filled 3 · not a list 0 | records with "clientTags" 0 · with "attributes" 0' "N-XT4: the tag field"
has "$OUT" "  tag elements: object, integer id 3; text (the old cache form) 1" "N-XT4: tag element forms, the old text form counted"
has "$OUT" "  contacts: records without the key 1 · with it empty or not a list 1 · contacts 8 · contacts without a phone 2 · contacts with a phones[] list 1" "N-XT4: contacts"
has "$OUT" "  values filled, per key: contact mobile 1 · contact phone 6 · top-level mobile 1 · top-level phone 2" "N-XT4: per key"
has "$OUT" "    + or 00, this install's code | accepted 3" "N-XT4: own code, accepted"
has "$OUT" "    national | accepted 1 · refused 1" "N-XT4: national"
has "$OUT" "    + or 00, another code | accepted 3" "N-XT4: another code"
has "$OUT" "    11 or more digits, no + or 00 | accepted 1 · refused 1" "N-XT4: 11 or more digits"
has "$OUT" "    early zeros, + or 00, another code: 25, then 0 as digit 3: 2 · 250, then 0 as digit 4: 1 · 254, then 0 as digit 4: 1" "N-XT4: every early 0 of another code, by its prefix (250's own 0 and its trunk 0 apart)"
has "$OUT" "    early zeros, 11 or more digits, no + or 00: 254, then 0 as digit 4: 1" "N-XT4: 11 digits' early 0"
has "$OUT" "    (one number can count on more than one early-zero line)" "N-XT4: the double count said"
has "$OUT" "  phones[] numbers the five keys do not hold: + or 00, this install's code · accepted 1" "N-XT4: phones[] the keys miss"
has "$OUT" "  converted numbers held by two or more records: 1 (records involved 2)" "N-XT4: a shared number"
has "$OUT" "  client ids whose cached record holds tag id 19 (the cache is partial): 101, 104" "N-XT4: the tagged ids"
has "$OUT" '  -- records whose "tags" hold id 19: 2' "N-XT4: the tagged group"
has "$OUT" '  the tag field "tags": absent 0 · empty 0 · filled 2 · not a list 0 | records with "clientTags" 0 · with "attributes" 0' "N-XT4: the tagged group's tag field"
has "$OUT" "  values filled, per key: contact mobile 1 · contact phone 2 · top-level phone 1" "N-XT4: the tagged group's keys"
has "$OUT" "    + or 00, this install's code | accepted 2" "N-XT4: the tagged group's own-code numbers"
has "$OUT" "  converted numbers held by two or more records: 0 (records involved 0)" "N-XT4: no shared number inside the tagged group"
hasnt "$OUT" "the plugin opened or rewrote the book during the reading" "N-XT4: the book did not move between the readings"
# N-XT5
hasre "$OUT" '^  33 entries \(the log keeps the newest 300, about three a webhook\), from [0-9-]{10} [0-9:]{8} to [0-9-]{10} [0-9:]{8}, in Africa/Kampala; now ' "N-XT5: the log's span, in the webhook's zone"
hasre "$OUT" '^  the window: since [0-9-]{10} [0-9:]{8}$' "N-XT5: the window, covered"
has "$OUT" "  client.edit notices in the log, any client: 6 (in the window 2)" "N-XT5: every client.edit, and the window's"
has "$OUT" "  the tagged client (101): 3 client.edit notice(s) (in the window 1)" "N-XT5: the tagged client's three, one in the window"
hasre "$OUT" '^    [0-9-]{10} [0-9:]{8} · sent as "edit" on entity "client" · the cache was refreshed; no KYC application$' "N-XT5: the oldest, normalized, no application"
hasre "$OUT" '^    [0-9-]{10} [0-9:]{8} · sent as "edit" on entity "client" · the cache was refreshed; LEAD CONVERTED; the agent was messaged; the customer was messaged; a KYC APPLICATION WAS REWRITTEN$' "N-XT5: a conversion: both messages and the rewrite, five lines on"
hasre "$OUT" '^    [0-9-]{10} [0-9:]{8} \(in the window\) · sent as "edit" on entity "client" · uCRM could not be re-read: skipped$' "N-XT5: the newest, unverified"
has "$OUT" "  the test client (103): 1 client.edit notice(s) (in the window 1)" "N-XT5: the test client's one, in the window"
hasre "$OUT" '^    [0-9-]{10} [0-9:]{8} \(in the window\) · sent as "client.edit" · the cache was refreshed; a KYC APPLICATION WAS REWRITTEN$' "N-XT5: the passthrough form, the rewrite"
# N-XT5b
has "$OUT" "  applications read: 3 (in id order, up to the first for this client)" "N-XT5b: read in id order up to the match"
has "$OUT" "  a KYC application for client 103: YES, application 7 · crm_client_id stored as number · is_lead yes" "N-XT5b: matched as text, the number form named"
has "$OUT" "  a client.edit on this client REWRITES the application (and appends to its history): not a test client" "N-XT5b: not a test client"
has "$OUT" "  uCRM: isLead bool = false · clientType 1" "N-XT5b: uCRM's flags"
has "$OUT" "  the application's is_lead and uCRM's isLead DISAGREE" "N-XT5b: the disagreement"
has "$OUT" '  WARNING: a client.edit now would send "Lead Converted!" to the agent and "Welcome to DishNet!" to the customer' "N-XT5b: the warning"
has "$OUT" "  contacts 1 · phone forms: national · accepted 1" "N-XT5b: the test client's phones as forms"
has "$OUT" "  uCRM requests this run: 4 GET, 0 refused (refused must be 0)" "four GETs, none refused"
has "$OUT" "== done: every reading made ==" "every reading made"
hasnt "$OUT" "PHP notice or warning" "no PHP notice"
has "$OUT" "== exit 0 ==" "the wrapper's exit line"
privacy "$OUT" "S1"
check "$(snap)" "$B" "S1: every file of the plugin and its data folder unchanged, none added"
check "$(grep -cv '^GET /api/v2.1/\(client-tags\|clients/10[123]\) key=PLANT_APPKEY_x9$' "$SB/ucrm.log")" 0 "S1: uCRM asked GET only, on client-tags and clients/101–103, with the plugin's key"
check "$(grep -c . "$SB/ucrm.log")" 4 "S1: four requests"
has "$(cat "$SB/docker.log")" "php -d display_errors=stderr -d log_errors=0 -d error_log= -d opcache.enable_cli=0 --" "S1: PHP runs with no error log file and no opcache"

# ── S2–S17 ───────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S2 "client-tags answers 404" 5
touch "$SB/ucrm-state/tags404"; run_wrap "$WRAP" 101; rm -f "$SB/ucrm-state/tags404"
check "$RC" 3 "S2: exit 3"
has "$OUT" "  INCONCLUSIVE — uCRM answered 404: this path does not list tags here. Read the tag's name on its uCRM page (…/crm/system/other/client-tags/19)" "S2: the 404 said, the page named"
has "$OUT" "== done: 1 answer(s) INCONCLUSIVE — send the log anyway ==" "S2: one INCONCLUSIVE"
has "$OUT" '  tag id 19: PRESENT, named "No Auto Reply"' "S2: the other readings still made"
privacy "$OUT" "S2"
scen S3 "uCRM does not answer" 8
stop_ucrm; B="$(snap)"; run_wrap "$WRAP" 101 --test-client 103
check "$RC" 3 "S3: exit 3"
check "$(grep -cx '  NOT READ — uCRM: no connection' <<< "$OUT")" 3 "S3: N-XT1, N-XT2 and N-XT5b's uCRM half NOT READ, as no connection, and nothing more"
has "$OUT" "  -- all records: 7 (and 1 elements that are not records)" "S3: the cache still read"
has "$OUT" "  a KYC application for client 103: YES, application 7" "S3: the book still read"
has "$OUT" "  the tagged client (101): 3 client.edit notice(s)" "S3: the webhook log still read"
has "$OUT" "== done: 3 reading(s) NOT READ — send the log anyway ==" "S3: three NOT READ"
check "$(snap)" "$B" "S3: nothing changed"
privacy "$OUT" "S3"
start_ucrm
scen S4 "wrong arguments" 15
for a in "" "0" "abc" "012" "123456789" "101 --since 2000" "101 --since 0" "101 --foo" "101 --untagged-client 101" "101 --test-client" "101 --test-client 5 --test-client 6" "101 102"; do
  # shellcheck disable=SC2086
  run_wrap "$WRAP" $a
  check "$RC:$(grep -c 'REFUSED' <<< "$OUT"):$(ls "$SB/logs" | wc -l)" "1:1:0" "S4 [$a]: refused (exit 1), no log made"
done
has "$OUT" "Nothing was changed." "S4: says nothing was changed"
XT_WAIT=abc run_wrap "$WRAP" 101; check "$RC:$(grep -c 'DNB_XT_WAIT must be a number' <<< "$OUT")" "1:1" "S4: a wait that is not a number refused"
XT_WAIT=601 run_wrap "$WRAP" 101; check "$RC:$(grep -c 'DNB_XT_WAIT must be 600 seconds or fewer' <<< "$OUT")" "1:1" "S4: a wait over 600 s refused"
scen S5 "a root-owned book" 2
chown 0:0 "$D/plugin.sqlite3"; run_wrap "$WRAP" 101; chown 1000:1000 "$D/plugin.sqlite3"
check "$RC" 1 "S5: exit 1"; has "$OUT" "the book is root's — this script never runs the reader as root" "S5: says why"
scen S6 "a client without the tag" 5
run_wrap "$WRAP" 104
check "$RC" 3 "S6: exit 3"
has "$OUT" '  tag id 19: ABSENT from "tags" — is this the tagged client?' "S6: ABSENT said"
has "$OUT" "  INCONCLUSIVE — none for the tagged client. If the tag was added before " "S6: no notice for 104: INCONCLUSIVE with the log's reach"
has "$OUT" "== done: 2 answer(s) INCONCLUSIVE — send the log anyway ==" "S6: two INCONCLUSIVE"
privacy "$OUT" "S6"
scen S7 "an empty cache and no webhook log" 5
build empty-cache; rm -f "$D/webhook_log.json"; run_wrap "$WRAP" 101; build
check "$RC" 3 "S7: exit 3"
has "$OUT" "  INCONCLUSIVE — the cache is an empty list" "S7: the empty cache INCONCLUSIVE, never 0"
has "$OUT" "  INCONCLUSIVE — no webhook log file" "S7: no log INCONCLUSIVE"
hasnt "$OUT" "-- all records: 0" "S7: never a count of 0"
privacy "$OUT" "S7"
scen S8 "clients/<id> answers 200 with no body" 3
touch "$SB/ucrm-state/empty101"; run_wrap "$WRAP" 101; rm -f "$SB/ucrm-state/empty101"
check "$RC" 3 "S8: exit 3"; has "$OUT" "  NOT READ — uCRM: an empty body" "S8: an empty body said"
privacy "$OUT" "S8"
scen S9 "a window the log does not cover" 2
run_wrap "$WRAP" 101 --since 1440
hasre "$OUT" '^  the window: since [0-9-]{10} [0-9:]{8} — the log does not reach back that far: the window is PARTIAL$' "S9: the window PARTIAL"
privacy "$OUT" "S9"
scen S10 "the wrapper's mask, through a stand-in reader" 2
mkdir -p "$SB/s10"; cp "$WRAP" "$SB/s10/"; printf '<?php echo "a run 1234567890 and 98765432 and +256 700 000 201\\n";\n' > "$SB/s10/no-ai-tag-readings.php"
run_wrap "$SB/s10/no-ai-tag-readings.sh" 101
has "$OUT" "a run <digits> and 98765432 and +256 700 000 201" "S10: a run of 9 or more digits masked, 8 kept, a spaced number passes (the reader must never print one)"
hasnt "$LOGT" "1234567890" "S10: the log masked too"
scen S11 "the plugin keeps the book open for the whole wait" 6
hold; B="$(snap)"; XT_WAIT=2 run_wrap "$WRAP" 101 --test-client 103; unhold
check "$RC" 3 "S11: exit 3"
check "$(grep -c "  NOT READ — the plugin kept the book open for 2 s (its -wal or -shm stayed beside it); run again in a few minutes" <<< "$OUT")" 2 "S11: N-XT4 and N-XT5b's application NOT READ, the reason given"
has "$OUT" "  the tagged client (101): 3 client.edit notice(s)" "S11: the webhook log still read"
has "$OUT" '  tag id 19: PRESENT, named "No Auto Reply"' "S11: uCRM still read"
check "$(ls "$D" | grep -c 'plugin.sqlite3-')" 0 "S11: the plugin's own -wal/-shm gone with it; the reader made none"
privacy "$OUT" "S11"
scen S11b "the plugin closes the book during the wait" 4
hold; ( XT_WAIT=20 run_wrap "$WRAP" 101; printf '%s' "$OUT" > "$SB/s11b.out"; echo "$RC" > "$SB/s11b.rc" ) & BG=$!
sleep 2; unhold; wait "$BG"; OUT="$(cat "$SB/s11b.out")"; RC="$(cat "$SB/s11b.rc")"
check "$RC" 0 "S11b: exit 0"
hasre "$OUT" '^  the book: read twice, immutable and read-only, while the plugin had it closed; the two readings agree \(after waiting [0-9]+ s\)$' "S11b: read after waiting, said so"
has "$OUT" "  -- all records: 7 (and 1 elements that are not records)" "S11b: the cache read"
check "$(ls "$D" | grep -c 'plugin.sqlite3-')" 0 "S11b: no side file left"
scen S12 "tag 19 carries another name" 3
touch "$SB/ucrm-state/rename19"; run_wrap "$WRAP" 101; rm -f "$SB/ucrm-state/rename19"
has "$OUT" "  id 19: named ANOTHER NAME (not printed, 15 characters)" "S12: N-XT1 withholds another name"
has "$OUT" "  tag id 19: PRESENT, named ANOTHER NAME (not printed, 15 characters)" "S12: N-XT2 withholds it too"
privacy "$OUT" "S12"
scen S13 "an unknown client" 3
run_wrap "$WRAP" 101 --untagged-client 105
check "$RC" 3 "S13: exit 3"
has "$OUT" "  NOT READ — uCRM answered 404: no client 105 — check the number in the client's page address" "S13: the 404 said"
privacy "$OUT" "S13"
scen S14 "null fields" 7
touch "$SB/ucrm-state/nulls"; run_wrap "$WRAP" 101 --untagged-client 102 --test-client 103; rm -f "$SB/ucrm-state/nulls"
check "$RC" 3 "S14: exit 3"
has "$OUT" "  INCONCLUSIVE — the tag field SENT as null — §XT.4.2 step 2 would read such a client as UNKNOWN" "S14: a null tag field is not 'sent, empty'"
has "$OUT" "  INCONCLUSIVE — contacts SENT as null — §XT.4.2 step 2 would read such a client as UNKNOWN" "S14: null contacts likewise"
has "$OUT" "  uCRM: isLead null (null or absent: counts as a lead) · clientType 1" "S14: a null isLead counts as a lead, as the webhook reads it"
has "$OUT" "  the application's is_lead and uCRM's isLead agree" "S14: they agree"
hasnt "$OUT" "WARNING: a client.edit now would send" "S14: no warning"
privacy "$OUT" "S14"
scen S15 "the settings' zone differs from the webhook's" 2
cp "$D/kyc_config.json" "$SB/kyc.keep"
php -r '$f=$argv[1]; $j=json_decode(file_get_contents($f),true); unset($j["timezone"]); file_put_contents($f, json_encode($j));' "$D/kyc_config.json"
printf '{"timezone":"Africa/Juba"}' > "$D/config.json"; chown 1000:1000 "$D/config.json" "$D/kyc_config.json"
run_wrap "$WRAP" 101; cp "$SB/kyc.keep" "$D/kyc_config.json"; rm -f "$D/config.json"; chown 1000:1000 "$D/kyc_config.json"
has "$OUT" "  the webhook log's zone: Africa/Kampala — NOTE: the settings read here say Africa/Juba; the log is read in the webhook's own zone" "S15: both zones, the log read in the webhook's"
hasre "$OUT" ", in Africa/Kampala; now " "S15: N-XT5 in the webhook's zone"
scen S16 "ucrm.json names the data folder" 2
build datadir-key; run_wrap "$WRAP" 101 --test-client 103; build
check "$RC" 0 "S16: exit 0 through the first branch too"
has "$OUT" "  a KYC application for client 103: YES, application 7" "S16: the book read"
scen S17 "a book whose applications cannot be read" 6
build kyc-no-data; run_wrap "$WRAP" 101 --test-client 103; build
check "$RC" 3 "S17: exit 3"
hasre "$OUT" '^  NOT READ — the book could not be read \(PDOException at line [0-9]+, its text not printed\); run again in a few minutes$' "S17: the book NOT READ, its error placed, never its text"
check "$(grep -c '  NOT READ — the book could not be read' <<< "$OUT")" 2 "S17: N-XT4 and N-XT5b both NOT READ"
hasnt "$OUT" "YES, application" "S17: no application invented"
hasnt "$OUT" "agree" "S17: no agreement line from a reading not made"
privacy "$OUT" "S17"

# ── S18–S24 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S18 "the book changes between the two readings" 12
if mkcopy S18p php "$PAUSE_A" "$PAUSE_B"; then
  pause_run hold;  moved "S18a" "a -wal or -shm appeared"
  pause_run touch; moved "S18b" "the file moved"
fi
if mkcopy S18q php "$PAUSE_A" "$PAUSE_B" "$NOID_A" "$NOID_B"; then
  pause_run write; moved "S18c" "the two readings differ"
fi
scen S19 "a PHP warning: a tag whose name is a list" 7
touch "$SB/ucrm-state/listname"; run_wrap "$WRAP" 101; rm -f "$SB/ucrm-state/listname"
check "$RC" 3 "S19: exit 3"
hasre "$OUT" '^  \(a PHP notice or warning at line [0-9]+ of .+ — its text is not printed\)$' "S19: the warning placed, its text not printed"
has "$OUT" "== done: 1 PHP notice(s) or warning(s), placed above — send the log anyway ==" "S19: counted once, and the run says so"
hasnt "$OUT" "Array to string" "S19: PHP's own text never printed"
hasnt "$OUT" "Warning:" "S19: no PHP warning line"
has "$OUT" "  ids: 5, 19, 20, 84" "S19: the other readings still made"
privacy "$OUT" "S19"
scen S20 "the reader stops on an uncaught error" 4
if mkcopy S20t php "$THROW_A" "$THROW_B"; then
  run_wrap "$W" 101
  check "$RC" 3 "S20: exit 3"
  hasre "$OUT" '^== the reader STOPPED: RuntimeException at line [0-9]+ of .+ \(its text is not printed\); nothing was changed — send the log ==$' "S20: stopped, placed, its text not printed"
  has "$OUT" "== exit 3 ==" "S20: the wrapper's exit line"
  privacy "$OUT" "S20"
fi
scen S21 "the reader's stderr, through a stand-in reader" 3
mkdir -p "$SB/s21"; cp "$WRAP" "$SB/s21/"; printf '<?php fwrite(STDERR, "err 1234567890\\n"); echo "out\\n";\n' > "$SB/s21/no-ai-tag-readings.php"
run_wrap "$SB/s21/no-ai-tag-readings.sh" 101
has "$OUT" "err <digits>" "S21: the reader's stderr reaches the terminal masked"
hasnt "$OUT" "1234567890" "S21: never unmasked"
has "$LOGT" "err <digits>" "S21: and reaches the log, masked"
scen S22 "the install's country cannot be read" 8
chmod 000 "$PROFILE"; run_wrap "$WRAP" 101 --test-client 103; chmod "$PMODE" "$PROFILE"
check "$RC" 3 "S22: exit 3"
has "$OUT" "  the converter: NOT READ — the install's country could not be read (RuntimeException), so the converter cannot run: no verdict and no shared number below" "S22: the converter NOT READ, the reason placed"
check "$(grep -c '  converted numbers held by two or more records: NOT READ (the converter could not run)' <<< "$OUT")" 2 "S22: no shared-number count, in either group"
hasnt "$OUT" "converted numbers held by two or more records: 0" "S22: never 0"
has "$OUT" " | the converter (NoAiList::convert) — NOT READ, shown as -:" "S22: the forms' verdicts marked NOT READ"
has "$OUT" "(the converter could not run: shown as -)" "S22: N-XT5b's forms likewise"
has "$OUT" "== done: 1 reading(s) NOT READ — send the log anyway ==" "S22: counted once"
privacy "$OUT" "S22"
scen S23 "--since, and none of a client's notices in the window" 6
run_wrap "$WRAP" 101 --test-client 103 --since 1
check "$RC" 3 "S23: exit 3"
has "$OUT" "  the tagged client (101): 3 client.edit notice(s) (in the window 0)" "S23: the tagged client's count in the window"
has "$OUT" "  INCONCLUSIVE — none for the tagged client in the window (3 older)." "S23: none in the window: INCONCLUSIVE, never a notice"
has "$OUT" "  the test client (103): 1 client.edit notice(s) (in the window 0)" "S23: the test client's likewise"
has "$OUT" "== done: 2 answer(s) INCONCLUSIVE — send the log anyway ==" "S23: both counted"
hasnt "$OUT" "(in the window) ·" "S23: no entry marked in the window"
scen S24 "a cache refresh that failed, and a saved cache whose customer index failed" 4
run_wrap "$WRAP" 108
has "$OUT" "  the tagged client (108): 2 client.edit notice(s)" "S24: the two notices"
hasre "$OUT" '^    [0-9-]{10} [0-9:]{8} · sent as "edit" on entity "client" · the cache refresh FAILED$' "S24: a refresh that failed"
hasre "$OUT" '^    [0-9-]{10} [0-9:]{8} · sent as "edit" on entity "client" · the cache was refreshed; the customer index refresh FAILED \(the cache was saved\)$' "S24: the cache saved, the index failed"
privacy "$OUT" "S24"

# ── weakened copies ──────────────────────────────────────────────────────────────────────────────────────────────────
scen R "weakened copies of the reader, each must be caught" 23
if mkcopy R1 php "return trim(\$v) === '' ? 'string (empty)' : 'string';" "return 'string ' . \$v;"; then
  run_wrap "$W" 101 --test-client 103; caught R1 "$(leaked)" "a type that prints the value leaks"
fi
if mkcopy R2 php "line('  (the other tags\\' names are not printed)');" "foreach (\$tags as \$t) line('  ' . (\$t['name'] ?? ''));"; then
  run_wrap "$W" 101; caught R2 "$(leaked)" "every tag's name printed leaks"
fi
if mkcopy R3 php "'sqlite:file:' . \$book . '?immutable=1'" "'sqlite:' . \$book"; then
  B="$(snap)"; run_wrap "$W" 101; [ "$(snap)" != "$B" ] && c=yes || c=no; caught R3 "$c" "a read-only but not immutable open adds -wal/-shm beside the WAL book"
  rm -f "$D/plugin.sqlite3-wal" "$D/plugin.sqlite3-shm"; build
fi
if mkcopy R4 php "if (\$recs === []) { inconclusive('the cache is an empty list'); return; }" "if (\$recs === []) { line('  -- all records: 0'); return; }"; then
  build empty-cache; run_wrap "$W" 101; build; grep -qF "INCONCLUSIVE — the cache is an empty list" <<< "$OUT" && c=no || c=yes; caught R4 "$c" "an empty cache read as 0"
fi
if mkcopy R5 php "if ((string)\$a['crm_client_id'] === (string)\$tc)" "if (\$a['crm_client_id'] === (string)\$tc)"; then
  run_wrap "$W" 101 --test-client 103; grep -qF "YES, application 7" <<< "$OUT" && c=no || c=yes; caught R5 "$c" "a type-strict match misses the application stored as a number"
fi
if mkcopy R6 php "ABSENT from \"tags\" — is this the tagged client?');
        \$inconclusive++;" "ABSENT from \"tags\" — is this the tagged client?');"; then
  run_wrap "$W" 104; grep -qF "== done: 2 answer(s) INCONCLUSIVE" <<< "$OUT" && c=no || c=yes; caught R6 "$c" "a missing tag not counted"
fi
if mkcopy R7 php "' — the log does not reach back that far: the window is PARTIAL' : ''" "'' : ''"; then
  run_wrap "$W" 101 --since 1440; grep -qF "the window is PARTIAL" <<< "$OUT" && c=no || c=yes; caught R7 "$c" "an uncovered window not said"
fi
if mkcopy R8 php "    line('  tag element forms: ' ." "    foreach (\$cl['tags'] ?? [] as \$t) if (is_array(\$t)) line('  ' . (\$t['name'] ?? ''));
    line('  tag element forms: ' ."; then
  run_wrap "$W" 101; caught R8 "$(leaked)" "the client's tag names printed"
fi
if mkcopy R9 php "(isset(\$e['curl_error']) ? 'no connection' : 'no answer');" "(isset(\$e['curl_error']) ? 'no connection' : 'no answer'); \$this->why .= ' ' . json_encode(\$e);"; then
  run_wrap "$W" 101 --untagged-client 105; caught R9a "$(leaked)" "uCRM's error body printed"
  stop_ucrm; run_wrap "$W" 101; start_ucrm; caught R9b "$(leaked)" "the connection error's address printed"
fi
if mkcopy R10 php ": 'ANOTHER NAME (not printed, ' . mb_strlen(\$s) . ' characters)';" ": 'ANOTHER NAME ' . \$s;"; then
  touch "$SB/ucrm-state/rename19"; run_wrap "$W" 101; rm -f "$SB/ucrm-state/rename19"; caught R10 "$(leaked)" "another name for tag 19 printed"
fi
if mkcopy R11 php "\$isLead = (bool)(\$t['isLead'] ?? true);" "\$isLead = array_key_exists('isLead', \$t) ? (bool)\$t['isLead'] : true;"; then
  touch "$SB/ucrm-state/nulls"; run_wrap "$W" 101 --test-client 103; rm -f "$SB/ucrm-state/nulls"
  grep -qF "WARNING: a client.edit now would send" <<< "$OUT" && c=yes || c=no; caught R11 "$c" "a null isLead read as not a lead"
fi
if mkcopy R12 php "\$zeros[] = substr(\$intl, 0, \$p) . ', then 0 as digit ' . (\$p + 1);" "{ \$zeros[] = substr(\$intl, 0, \$p) . ', then 0 as digit ' . (\$p + 1); break; }"; then
  run_wrap "$W" 101; grep -qF "250, then 0 as digit 4: 1" <<< "$OUT" && c=no || c=yes; caught R12 "$c" "a trunk 0 after 250's own 0 lost"
fi
if mkcopy R13 php "\$k <= \$id + 10 && isset(\$byId[\$k])" "\$k <= \$id + 4 && isset(\$byId[\$k])"; then
  run_wrap "$W" 101; grep -qF "the customer was messaged; a KYC APPLICATION WAS REWRITTEN" <<< "$OUT" && c=no || c=yes; caught R13 "$c" "a conversion's rewrite five lines on missed"
fi
# R14–R16 are judged by the harm, under S18's own changes: a count made from a book that moved (review 3, XT3-2: a
# check for the very text the copy deletes could not fail)
if mkcopy R14 php "$PAUSE_A" "$PAUSE_B" "$MOVED_A" "\$moved = '';"; then
  pause_run hold; grep -qF -- "-- all records:" <<< "$OUT" && c=yes || c=no; caught R14 "$c" "the check after the readings removed: counts from a book the plugin opened"
fi
if mkcopy R15 php "$PAUSE_A" "$PAUSE_B" "$NOID_A" "$NOID_B"; then
  pause_run touch; grep -qF -- "-- all records:" <<< "$OUT" && c=yes || c=no; caught R15 "$c" "the file's id not compared: counts from a touched book"
fi
if mkcopy R16 php "$PAUSE_A" "$PAUSE_B" "$NOID_A" "$NOID_B" "(\$r1['digest'] !== \$r2['digest'] ?" "(false ?"; then
  pause_run write; grep -qF -- "-- all records:" <<< "$OUT" && c=yes || c=no; caught R16 "$c" "the two readings not compared: counts from a book whose rows changed"
fi
if mkcopy R17 php "    return true;
});
set_exception_handler(" "    return false;
});
set_exception_handler("; then
  touch "$SB/ucrm-state/listname"; run_wrap "$W" 101; rm -f "$SB/ucrm-state/listname"
  grep -qF "Array to string conversion" <<< "$OUT" && c=yes || c=no; caught R17 "$c" "the warning handed back to PHP, which prints its text"
fi
if mkcopy R18 php "' — its text is not printed)');" "' — ' . \$s . ')');"; then
  touch "$SB/ucrm-state/listname"; run_wrap "$W" 101; rm -f "$SB/ucrm-state/listname"
  grep -qF "Array to string conversion" <<< "$OUT" && c=yes || c=no; caught R18 "$c" "the warning's text printed"
fi
if mkcopy R19 php "$THROW_A" "$THROW_B" "' (its text is not printed); nothing was changed — send the log =='" "' ' . \$e->getMessage() . '; nothing was changed — send the log =='"; then
  run_wrap "$W" 101   # a stopped reader never reaches "== done:", so this one is judged on its STOPPED line
  if grep -qF "== the reader STOPPED" <<< "$OUT" && [ "$(leaked)" = yes ]; then ok "R19 caught (the error's text printed when the reader stops)"
  else bad "R19 NOT caught, or not staged (the error's text printed when the reader stops)"; fi
fi
if mkcopy R20 php "} elseif (\$win === 0) {" "} elseif (false) {"; then
  run_wrap "$W" 101 --test-client 103 --since 1; grep -qF "none for the tagged client in the window" <<< "$OUT" && c=no || c=yes; caught R20 "$c" "a window holding none of the client's notices not said"
fi
if mkcopy R21 php "\$tenant = null; \$missed++;" "\$tenant = null;"; then
  chmod 000 "$PROFILE"; run_wrap "$W" 101 --test-client 103; chmod "$PMODE" "$PROFILE"
  grep -qF "== done: every reading made ==" <<< "$OUT" && c=yes || c=no; caught R21 "$c" "the converter's failure not counted"
fi
if mkcopy R22 php "(\$tenant === null ? 'NOT READ (the converter could not run)' : \$shared" "(false ? '' : \$shared"; then
  chmod 000 "$PROFILE"; run_wrap "$W" 101 --test-client 103; chmod "$PMODE" "$PROFILE"
  grep -qF "converted numbers held by two or more records: 0" <<< "$OUT" && c=yes || c=no; caught R22 "$c" "a shared-number count of 0 printed with no converter"
fi
scen X "weakened copies of the wrapper, each must be caught" 6
if mkcopy X1 sh '( umask 077; : > "$LOG" ) && chmod 600 "$LOG"' ': > "$LOG" && chmod 644 "$LOG"'; then
  run_wrap "$W" 101; [ "$(stat -c %a "$LOGF" 2>/dev/null)" = 600 ] && c=no || c=yes; caught X1 "$c" "the log not mode 600"
fi
if mkcopy X2 sh "0:*) refuse \"the book is root's — this script never runs the reader as root\" ;;" "0:*) : ;;"; then
  chown 0:0 "$D/plugin.sqlite3"; run_wrap "$W" 101; chown 1000:1000 "$D/plugin.sqlite3"
  [ "$RC" != 1 ] && c=yes || c=no; if [ "$c" = yes ]; then ok "X2 caught (a root-owned book read)"; else bad "X2 NOT caught (a root-owned book read)"; fi
fi
if mkcopy X3 sh ' && [ "$2" -le 1440 ]' ''; then
  run_wrap "$W" 101 --since 2000; [ "$RC" = 1 ] && grep -qF REFUSED <<< "$OUT" && c=no || c=yes
  if [ "$c" = yes ]; then ok "X3 caught (an out-of-range window passed on)"; else bad "X3 NOT caught (an out-of-range window passed on)"; fi
fi
if mkcopy X4 sh '} | mask | tee -a "$LOG"' '} | tee -a "$LOG"'; then
  printf '<?php echo "a run 1234567890\\n";\n' > "$SB/w-X4/no-ai-tag-readings.php"
  run_wrap "$W" 101; grep -qF 1234567890 <<< "$OUT" && c=yes || c=no
  if [ "$c" = yes ]; then ok "X4 caught (the mask removed)"; else bad "X4 NOT caught (the mask removed)"; fi
fi
if mkcopy X5 sh 'PDD="$PLUGINS_IN/.$PLUGIN-data"' 'PDD="$IN_CONTAINER/data"'; then
  run_wrap "$W" 101; [ "$RC" = 0 ] && c=no || c=yes
  if [ "$c" = yes ]; then ok "X5 caught (the data folder looked for in the wrong place)"; else bad "X5 NOT caught (the data folder looked for in the wrong place)"; fi
fi
if mkcopy X6 sh '"${SINCE:-0}" "$WAIT" < "$READER" 2>&1' '"${SINCE:-0}" "$WAIT" < "$READER"'; then
  cp "$SB/s21/no-ai-tag-readings.php" "$SB/w-X6/no-ai-tag-readings.php"
  run_wrap "$W" 101; { grep -qF 1234567890 <<< "$OUT" || ! grep -qF "err <digits>" <<< "$LOGT"; } && c=yes || c=no
  if [ "$c" = yes ]; then ok "X6 caught (the reader's stderr kept out of the mask and the log)"; else bad "X6 NOT caught (the reader's stderr kept out of the mask and the log)"; fi
fi
scen_close

echo "-- the harness itself"
check "$(sort -u "$SB/cnf" | tr '\n' ' ')" "" "no command the harness called was missing"
echo; echo "passed $PASS, failed $FAIL"
[ "$FAIL" = 0 ] && echo "ALL PASSED" || echo "FAILURES — see above"
[ "$FAIL" = 0 ]
