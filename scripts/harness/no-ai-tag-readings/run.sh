#!/usr/bin/env bash
#
# run.sh — the harness for scripts/no-ai-tag-readings.{sh,php} (Part XT's read-only readings, root docs/78 §XT.6.1),
# as root, from any folder. It leaves nothing behind. Run it ALONE: never beside a release suite pass or a rehearsal.
#
# A sandbox install: the INSTALLED plugin tree (release/5.18.107, git archive 771a3c1), its ucrm.json, a data folder
# with a settings file, a book and a webhook log built by build.php (fictitious records; planted PLANT_* strings and
# fictitious numbers that must never be printed), a fake uCRM (ucrm.php under php -S) that logs every request, and a
# fake `docker` that runs `exec -u UID:GID -e K=V` through setpriv as uid 1000. Scenarios:
#   S1  the run with every option: each reading's expected lines; privacy (no PLANT_* string, no phone digits, no key);
#       read-only (every file of the plugin and its data folder unchanged, none added; uCRM asked GET only, on four
#       paths, with the plugin's key); the log is mode 600 and holds what the terminal showed
#   S2  client-tags answers 404: INCONCLUSIVE, the body never printed     S3  uCRM down: NOT READ, the rest still read
#   S4  wrong arguments: refused before anything is read, no log           S5  a root-owned book: refused
#   S6  a client without the tag: ABSENT, exit 3                            S7  an empty cache and no webhook log
#   S8  clients/<id> answers 200 with no body                               S9  a window the log does not cover
#   S10 the wrapper's mask, through a stand-in reader
# then weakened copies — each must be caught: of the reader (R1–R7) and of the wrapper (X1–X4).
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
UPID=""
cleanup() { [ -n "$UPID" ] && kill "$UPID" 2>/dev/null; wait 2>/dev/null; rm -rf "${SB:?}"; }
trap cleanup EXIT
PASS=0; FAIL=0
ok()    { PASS=$((PASS + 1)); echo "  ok   $1"; }
bad()   { FAIL=$((FAIL + 1)); echo "  FAIL $1"; [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/       /' | head -30; return 0; }
check() { if [ "$1" = "$2" ]; then ok "$3"; else bad "$3" "got [$1], wanted [$2]"; fi; }
has()   { if grep -qF -- "$2" <<< "$1"; then ok "$3"; else bad "$3" "not found: $2"; fi; }
hasnt() { if grep -qF -- "$2" <<< "$1"; then bad "$3" "found: $2"; else ok "$3"; fi; }
hasre() { if grep -qE -- "$2" <<< "$1"; then ok "$3"; else bad "$3" "no match: $2"; fi; }

# ── the sandbox ──────────────────────────────────────────────────────────────────────────────────────────────────────
mkdir -p "$SB/plugins" "$SB/bin" "$SB/logs" "$SB/ucrm-state"
git -C "$SRCREPO" archive "$COMMIT" "$PLUGIN" | tar -x -C "$SB/plugins" || { echo "archive failed"; exit 2; }
P="$SB/plugins/$PLUGIN"; D="$SB/plugins/.$PLUGIN-data"
PORT=$(( 20000 + RANDOM % 20000 ))
: > "$SB/ucrm.log"; chmod 666 "$SB/ucrm.log"
start_ucrm() { UCRM_LOG="$SB/ucrm.log" UCRM_STATE="$SB/ucrm-state" php -S "127.0.0.1:$PORT" "$HERE/ucrm.php" >/dev/null 2>&1 & UPID=$!
               for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/api/v2.1/client-tags" && break; sleep 0.1; done; : > "$SB/ucrm.log"; }
stop_ucrm() { [ -n "$UPID" ] && { kill "$UPID" 2>/dev/null; wait "$UPID" 2>/dev/null; }; UPID=""; }
build() { php -d log_errors=0 "$HERE/build.php" "$P" "$D" "http://127.0.0.1:$PORT" "${1:-}" >/dev/null || { echo "build.php failed"; exit 2; }
          chown -R 1000:1000 "$D"; chmod 755 "$SB/plugins"; }
start_ucrm
build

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

snap() { (cd "$SB/plugins" && find . -type f -print0 | sort -z | xargs -0 sha256sum); }
run_wrap() {  # $1 = the wrapper (it reads the reader beside it); the rest = its arguments
  local w="$1"; shift; rm -f "$SB/logs/"*
  OUT="$(PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" bash "$w" "$@" 2>&1 </dev/null)"; RC=$?
  LOGF="$(ls "$SB/logs/"no-ai-tag-readings-*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
}
leaks() {  # $1 = text: every planted string, fictitious phone digits or key it holds
  local t="$1" leaked=""
  for s in $(grep -ohE 'PLANT_[A-Za-z0-9_]+' "$HERE/build.php" "$HERE/ucrm.php" | sort -u); do grep -qF "$s" <<< "$t" && leaked="$leaked $s"; done
  for s in 70000020 '700 000 2' 0700 'PLANT@' 12345 2540700 '0.0.0.9'; do grep -qF -- "$s" <<< "$t" && leaked="$leaked $s"; done
  printf '%s' "${leaked:- none}"
}
privacy() { check "$(leaks "$1")" " none" "$2: nothing planted, no phone digits, no key, no address"; }

# ── S1 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────
echo "-- S1 the run, every option"
B="$(snap)"; : > "$SB/ucrm.log"
run_wrap "$WRAP" 101 --untagged-client 102 --test-client 103 --since 30
[ -n "${NAXT_KEEP:-}" ] && printf '%s\n' "$OUT" > "$NAXT_KEEP"
check "$RC" 0 "exit 0"
check "$(stat -c %a "$LOGF" 2>/dev/null)" 600 "the log is mode 600"
check "$LOGT" "$(printf '%s\n' "$OUT" | sed '$d' | sed '$d')" "the log holds exactly what the terminal showed before the cat line"
has "$OUT" "The log: $LOGF — send it back with:  cat $LOGF" "it ends with the cat line naming its log"
has "$OUT" "  installed commit 771a3c1 · the reader $(sha256sum "$READ" | cut -c1-12)" "the installed commit and the reader's sum"
has "$OUT" "  the tagged client 101 · untagged client 102 · test client 103 · window 30 minutes" "the run's arguments"
has "$OUT" '  the tag looked for: id 19, named "No Auto Reply" · uCRM configured (source: auto) · the install'"'"'s zone Africa/Kampala' "the tag, uCRM's source, the zone"
# N-XT1
hasre "$OUT" '^  4 tags, in [0-9]+\.[0-9]{2} s · element keys: colorBackground, colorText, id, name$' "N-XT1: the tags counted, timed, their keys"
has "$OUT" "  ids: 5, 19, 20, 84" "N-XT1: every id"
has "$OUT" '  id 19: named "No Auto Reply" — exactly as expected' "N-XT1: id 19's name"
has "$OUT" "  other tags with that name (any case): 20" "N-XT1: another tag with the name"
has "$OUT" "  (the other tags' names are not printed)" "N-XT1: no other name"
# N-XT2
hasre "$OUT" '^  read in [0-9]+\.[0-9]{2} s$' "N-XT2: the GET timed"
has "$OUT" "  top-level keys (14): attributes, clientType, contacts, email, firstName, id, isLead, lastName, phone, registrationDate, street1, tags, telephone, username" "N-XT2: the key names"
has "$OUT" "  tags       list(1)" "N-XT2: tags a list"
has "$OUT" "             element keys: colorBackground, colorText, id, name" "N-XT2: a tag's keys"
has "$OUT" "  clientTags absent" "N-XT2: clientTags absent"
has "$OUT" "  attributes list(1)" "N-XT2: attributes a list"
has "$OUT" "             element keys: customAttributeId, id, key, name, value" "N-XT2: an attribute's keys"
has "$OUT" "  tag element forms: object, integer id 1" "N-XT2: the tag's form"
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
has "$OUT" "  the converter: profile uganda, dial code 256 (the profile), 9 digits after it" "N-XT4: the converter's country"
has "$OUT" "  the last delta sync (client_delta_sync_meta): 2.0 hours ago" "N-XT4: the cache's age"
has "$OUT" "  -- all records: 6 (and 1 elements that are not records)" "N-XT4: records counted, the stray element apart"
has "$OUT" '  the tag field "tags": absent 1 · empty 2 · filled 3 · not a list 0 | records with "clientTags" 0 · with "attributes" 0' "N-XT4: the tag field"
has "$OUT" "  tag elements: object, integer id 3; text (the old cache form) 1" "N-XT4: tag element forms, the old text form counted"
has "$OUT" "  contacts: records without the key 1 · with it empty or not a list 1 · contacts 6 · contacts without a phone 2 · contacts with a phones[] list 1" "N-XT4: contacts"
has "$OUT" "  values filled, per key: contact mobile 1 · contact phone 4 · top-level mobile 1 · top-level phone 2" "N-XT4: per key"
has "$OUT" "    + or 00, this install's code | accepted 3" "N-XT4: own code, accepted"
has "$OUT" "    national | accepted 1 · refused 1" "N-XT4: national"
has "$OUT" "    + or 00, another code | accepted 1" "N-XT4: another code"
has "$OUT" "    11 or more digits, no + or 00 | accepted 1 · refused 1" "N-XT4: 11 or more digits"
has "$OUT" "    a 0 early, + or 00, another code: 254, then 0 as digit 4: 1" "N-XT4: another code's early 0, by its prefix"
has "$OUT" "    a 0 early, 11 or more digits, no + or 00: 254, then 0 as digit 4: 1" "N-XT4: 11 digits' early 0"
has "$OUT" "  phones[] numbers the five keys do not hold: + or 00, this install's code · accepted 1" "N-XT4: phones[] the keys miss"
has "$OUT" "  converted numbers held by two or more records: 1 (records involved 2)" "N-XT4: a shared number"
has "$OUT" "  client ids whose cached record holds tag id 19 (the cache is partial): 101, 104" "N-XT4: the tagged ids"
has "$OUT" '  -- records whose "tags" hold id 19: 2' "N-XT4: the tagged group"
has "$OUT" '  the tag field "tags": absent 0 · empty 0 · filled 2 · not a list 0 | records with "clientTags" 0 · with "attributes" 0' "N-XT4: the tagged group's tag field"
has "$OUT" "  values filled, per key: contact mobile 1 · contact phone 2 · top-level phone 1" "N-XT4: the tagged group's keys"
has "$OUT" "    + or 00, this install's code | accepted 2" "N-XT4: the tagged group's own-code numbers"
has "$OUT" "  converted numbers held by two or more records: 0 (records involved 0)" "N-XT4: no shared number inside the tagged group"
# N-XT5
hasre "$OUT" "^  16 entries \(the log keeps the newest 300, about three a webhook\), from [0-9-]{10} [0-9:]{8} to [0-9-]{10} [0-9:]{8}, the install's time \(Africa/Kampala\); now " "N-XT5: the log's span"
hasre "$OUT" '^  the window: since [0-9-]{10} [0-9:]{8}$' "N-XT5: the window, covered"
has "$OUT" "  client.edit notices in the log, any client: 3 (in the window 2)" "N-XT5: every client.edit, and the window's"
has "$OUT" "  the tagged client (101): 2 client.edit notice(s)" "N-XT5: the tagged client's two"
hasre "$OUT" '^    [0-9-]{10} [0-9:]{8} · sent as "edit" on entity "client" · the cache was refreshed; no KYC application$' "N-XT5: the older one, normalized, its outcome"
hasre "$OUT" '^    [0-9-]{10} [0-9:]{8} \(in the window\) · sent as "edit" on entity "client" · uCRM could not be re-read: skipped$' "N-XT5: the newer one, unverified"
has "$OUT" "  the test client (103): 1 client.edit notice(s)" "N-XT5: the test client's one"
hasre "$OUT" '^    [0-9-]{10} [0-9:]{8} \(in the window\) · sent as "client.edit" · the cache was refreshed; a KYC APPLICATION WAS REWRITTEN$' "N-XT5: the passthrough form, the rewrite"
# N-XT5b
has "$OUT" "  applications read: 3" "N-XT5b: read in id order up to the match"
has "$OUT" "  a KYC application for client 103: YES, application 7 · crm_client_id stored as number · is_lead yes" "N-XT5b: matched as text, the number form named"
has "$OUT" "  a client.edit on this client REWRITES the application (and appends to its history): not a test client" "N-XT5b: not a test client"
has "$OUT" "  uCRM: isLead bool = false · clientType 1" "N-XT5b: uCRM's flags"
has "$OUT" "  the application's is_lead and uCRM's isLead DISAGREE" "N-XT5b: the disagreement"
has "$OUT" '  WARNING: a client.edit now would send "Lead Converted!" to the agent and "Welcome to DishNet!" to the customer' "N-XT5b: the warning"
has "$OUT" "  contacts 1 · phone forms: national · accepted 1" "N-XT5b: the test client's phones as forms"
has "$OUT" "  uCRM requests this run: 4 GET, 0 refused (refused must be 0)" "four GETs, none refused"
has "$OUT" "== done: every reading made ==" "every reading made"
has "$OUT" "== exit 0 ==" "the wrapper's exit line"
privacy "$OUT" "S1"
check "$(snap)" "$B" "S1: every file of the plugin and its data folder unchanged, none added"
check "$(grep -cv '^GET /api/v2.1/\(client-tags\|clients/10[123]\) key=PLANT_APPKEY_x9$' "$SB/ucrm.log")" 0 "S1: uCRM asked GET only, on client-tags and clients/101–103, with the plugin's key"
check "$(grep -c . "$SB/ucrm.log")" 4 "S1: four requests"

# ── S2–S9 ────────────────────────────────────────────────────────────────────────────────────────────────────────────
echo "-- S2 client-tags answers 404"
touch "$SB/ucrm-state/tags404"; run_wrap "$WRAP" 101; rm -f "$SB/ucrm-state/tags404"
check "$RC" 3 "S2: exit 3"
has "$OUT" "  INCONCLUSIVE — uCRM answered 404: this path does not list tags here. Read the tag's name on its uCRM page (…/crm/system/other/client-tags/19)" "S2: the 404 said, the page named"
has "$OUT" "== done: 1 answer(s) INCONCLUSIVE — send the log anyway ==" "S2: one INCONCLUSIVE"
has "$OUT" '  tag id 19: PRESENT, named "No Auto Reply"' "S2: the other readings still made"
privacy "$OUT" "S2"
echo "-- S3 uCRM does not answer"
stop_ucrm; B="$(snap)"; run_wrap "$WRAP" 101 --test-client 103
check "$RC" 3 "S3: exit 3"
check "$(grep -c '  NOT READ — uCRM: no connection' <<< "$OUT")" 3 "S3: N-XT1, N-XT2 and N-XT5b's uCRM half NOT READ, as no connection"
has "$OUT" "  -- all records: 6 (and 1 elements that are not records)" "S3: the cache still read"
has "$OUT" "  a KYC application for client 103: YES, application 7" "S3: the book still read"
has "$OUT" "  the tagged client (101): 2 client.edit notice(s)" "S3: the webhook log still read"
has "$OUT" "== done: 3 reading(s) NOT READ — send the log anyway ==" "S3: three NOT READ"
check "$(snap)" "$B" "S3: nothing changed"
privacy "$OUT" "S3"
start_ucrm
echo "-- S4 wrong arguments"
for a in "" "0" "abc" "012" "123456789" "101 --since 2000" "101 --since 0" "101 --foo" "101 --untagged-client 101" "101 --test-client" "101 --test-client 5 --test-client 6" "101 102"; do
  # shellcheck disable=SC2086
  run_wrap "$WRAP" $a
  check "$RC:$(grep -c 'REFUSED' <<< "$OUT"):$(ls "$SB/logs" | wc -l)" "1:1:0" "S4 [$a]: refused (exit 1), no log made"
done
has "$OUT" "Nothing was changed." "S4: says nothing was changed"
echo "-- S5 a root-owned book"
chown 0:0 "$D/plugin.sqlite3"; run_wrap "$WRAP" 101; chown 1000:1000 "$D/plugin.sqlite3"
check "$RC" 1 "S5: exit 1"; has "$OUT" "the book is root's — this script never runs the reader as root" "S5: says why"
echo "-- S6 a client without the tag"
run_wrap "$WRAP" 104
check "$RC" 3 "S6: exit 3"
has "$OUT" '  tag id 19: ABSENT from "tags" — is this the tagged client?' "S6: ABSENT said"
has "$OUT" "  INCONCLUSIVE — none for the tagged client. If the tag was added before " "S6: no notice for 104: INCONCLUSIVE with the log's reach"
has "$OUT" "== done: 2 answer(s) INCONCLUSIVE — send the log anyway ==" "S6: two INCONCLUSIVE"
echo "-- S7 an empty cache and no webhook log"
build empty-cache; rm -f "$D/webhook_log.json"; run_wrap "$WRAP" 101; build
check "$RC" 3 "S7: exit 3"
has "$OUT" "  INCONCLUSIVE — the cache is an empty list" "S7: the empty cache INCONCLUSIVE, never 0"
has "$OUT" "  INCONCLUSIVE — no webhook log file" "S7: no log INCONCLUSIVE"
hasnt "$OUT" "-- all records: 0" "S7: never a count of 0"
echo "-- S8 clients/<id> answers 200 with no body"
touch "$SB/ucrm-state/empty101"; run_wrap "$WRAP" 101; rm -f "$SB/ucrm-state/empty101"
check "$RC" 3 "S8: exit 3"; has "$OUT" "  NOT READ — uCRM: an empty body" "S8: an empty body said"
echo "-- S9 a window the log does not cover"
run_wrap "$WRAP" 101 --since 1440
hasre "$OUT" '^  the window: since [0-9-]{10} [0-9:]{8} — the log does not reach back that far: the window is PARTIAL$' "S9: the window PARTIAL"
echo "-- S10 the wrapper's mask, through a stand-in reader"
mkdir -p "$SB/s10"; cp "$WRAP" "$SB/s10/"; printf '<?php echo "a run 1234567890 and 98765432 and +256 700 000 201\\n";\n' > "$SB/s10/no-ai-tag-readings.php"
run_wrap "$SB/s10/no-ai-tag-readings.sh" 101
has "$OUT" "a run <digits> and 98765432 and +256 700 000 201" "S10: a run of 9 or more digits masked, 8 kept, a spaced number passes (the reader must never print one)"
hasnt "$LOGT" "1234567890" "S10: the log masked too"

# ── weakened copies ──────────────────────────────────────────────────────────────────────────────────────────────────
echo "-- weakened copies of the reader, each must be caught"
mkcopy() {  # $1 = id, $2 = which file (php|sh), $3 = anchor, $4 = replacement
  local d="$SB/w-$1"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$READ" "$d/"
  local f="$d/no-ai-tag-readings.$2"
  python3 -I -c 'import sys
s = open(sys.argv[1]).read(); a, b = sys.argv[2], sys.argv[3]
assert s.count(a) == 1, ("anchor", a[:60], s.count(a))
open(sys.argv[1], "w").write(s.replace(a, b))' "$f" "$3" "$4" || { bad "$1: the copy could not be made"; return 1; }
  W="$d/no-ai-tag-readings.sh"
}
caught() { if [ "$2" = yes ]; then ok "$1 caught ($3)"; else bad "$1 NOT caught ($3)"; fi; }
if mkcopy R1 php "return trim(\$v) === '' ? 'string (empty)' : 'string';" "return 'string ' . \$v;"; then
  run_wrap "$W" 101 --test-client 103; [ "$(leaks "$OUT")" != " none" ] && c=yes || c=no; caught R1 "$c" "a type that prints the value leaks"
fi
if mkcopy R2 php "line('  (the other tags\\' names are not printed)');" "foreach (\$tags as \$t) line('  ' . (\$t['name'] ?? ''));"; then
  run_wrap "$W" 101; [ "$(leaks "$OUT")" != " none" ] && c=yes || c=no; caught R2 "$c" "every tag's name printed leaks"
fi
if mkcopy R3 php "    \$pdo = new PDO('sqlite:' . \$book, null, null, \$opts);" "    require_once \$root . '/lib/SqliteStore.php'; \$pdo = SqliteStore::create(\$data)->getPdo();"; then
  B="$(snap)"; run_wrap "$W" 101; [ "$(snap)" != "$B" ] && c=yes || c=no; caught R3 "$c" "the book opened by SqliteStore changes the data folder"; build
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
echo "-- weakened copies of the wrapper, each must be caught"
if mkcopy X1 sh '( umask 077; : > "$LOG" ) && chmod 600 "$LOG"' ': > "$LOG" && chmod 644 "$LOG"'; then
  run_wrap "$W" 101; [ "$(stat -c %a "$LOGF" 2>/dev/null)" = 600 ] && c=no || c=yes; caught X1 "$c" "the log not mode 600"
fi
if mkcopy X2 sh "0:*) refuse \"the book is root's — this script never runs the reader as root\" ;;" "0:*) : ;;"; then
  chown 0:0 "$D/plugin.sqlite3"; run_wrap "$W" 101; chown 1000:1000 "$D/plugin.sqlite3"; [ "$RC" = 1 ] && c=no || c=yes; caught X2 "$c" "a root-owned book read"
fi
if mkcopy X3 sh ' && [ "$2" -le 1440 ]' ''; then
  run_wrap "$W" 101 --since 2000; [ "$RC" = 1 ] && grep -qF REFUSED <<< "$OUT" && c=no || c=yes; caught X3 "$c" "an out-of-range window passed on"
fi
if mkcopy X4 sh '} | mask | tee -a "$LOG"' '} | tee -a "$LOG"'; then
  printf '<?php echo "a run 1234567890\\n";\n' > "$SB/w-X4/no-ai-tag-readings.php"
  run_wrap "$W" 101; grep -qF 1234567890 <<< "$OUT" && c=yes || c=no; caught X4 "$c" "the mask removed"
fi

echo; echo "passed $PASS, failed $FAIL"
[ "$FAIL" = 0 ] && echo "ALL PASSED" || echo "FAILURES — see above"
[ "$FAIL" = 0 ]
