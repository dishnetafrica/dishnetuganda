#!/usr/bin/env bash
#
# run.sh — the harness for scripts/standing-readings.{sh,php} (Part U's read-only check, AC-O2 (a), 31 Dec), as root,
# from any folder. It leaves nothing behind. Run it ALONE: never beside a release suite pass or a rehearsal.
#
# A sandbox install: the INSTALLED plugin tree (5.18.109, git archive 3dceff8), its ucrm.json (its URL the fake uCRM,
# fake-ucrm.php under `php -S`, which logs every request and answers only a GET), a data folder with kyc_config.json and
# a WAL-mode book built by build.php with the plugin's own migrations (fictitious records; planted PLANT_* strings and
# 07000004xx / 2567000004xx numbers, which must never be printed), and a fake `docker` that runs `exec -u UID:GID -e K=V`
# through setpriv as uid 1000 and logs its arguments. Every count below was first worked out by hand from build.php's
# comments; the wording of review round 3's lines and S69–S72 was then checked against the reader's output, line by line,
# each count in it against the fixture.
# Scenarios:
#   S1  the default run: every reading's lines — the chats in the period (a message before it, a chat with only messages
#       OUT, the website chat, a paused line and a line with the assistant off left out), who each number is (the index,
#       uCRM when the index has no match, several clients, none), each standing (a lead from the index's own flag when
#       the full record fails; a services read that fails and one that is malformed: unknown), the posture, Status and
#       Service lines without Part U and with it, support's service lines, the requests counted (each path asked once),
#       privacy, read-only (the plugin's files and the book's rows unchanged, uCRM asked by GET only, as uid 1000),
#       no copy left, the log mode 600 = the terminal
#   S2  --days 1                    S3 --numbers 3               S4 wrong arguments            S5 a root-owned book
#   S6  Part U on                   S7 Part E on                 S8 override with custom text  S9 an outside assistant
#   S10 the registry off            S11 no client index          S12 the registry on, no wa_channels
#   S13 a number too short to look up                            S14 no message from a customer in the period
#   S15 the South Sudan profile     S16 uCRM answers 500         S17 the data directory        S18 a copy left behind
#   S19 the mask and stderr         S20 Ctrl-C while a copy exists                             S21 the container not asked
#   S22 a copy folder the owner cannot remove                    S23 a settings file the owner cannot read
#   S24 a temporary folder too small for a copy (a 1 MB tmpfs)
#   S25 uCRM fails the number search, one record and one services read: each its own kind, never "no client"
#   S26 uCRM unreachable: the breaker      S27 a slow uCRM: the time limit (a probe copy)      S28 the request limit
#   S29 an index id too long for the allowed paths: refused     S30 the assistant off (ai_enabled)
#   S31 every services answer malformed    S32 no service line on any support chat    S33 a PHP warning
#   S34 the copy's folder 700 and the copy 600 under the container's umask 022 (the fake docker sets it, as docker does)
#   S35 uCRM fails only the phone filter, and its search finds the client: still a failed look-up
#   S36 a record answered 200 with an HTML page: not judged          S37 a client uCRM no longer has (404): judged
#   S38 every support client's services answer malformed: N-SU5 with Part U INCONCLUSIVE
#   S39 a record answered with a JSON object that has no id: not judged, PARTIAL
#   S40 an index client whose number shares its last nine digits with a number whose search failed: still judged
#   S41 an error in the look-up loop (a probe copy): N-SU2's summary kept, the rest named, N-SU3 to N-SU5 marked
#   S42 an error judging one chat (a probe copy): that chat counted, the run goes on
#   S43 the backstop (a probe copy with the other PARTIALs taken out)    S44 support: read with no service, and one unknown
#   S45 every clients/{id}/services GET answered 405 (as a POST-only route would): said plainly; N-SU6 still reads
#   S46 the services list ignoring clientId: N-SU6 INCONCLUSIVE, no standing shown   S47 the services list failing
#   S48–S51 the "every services read" line: one client answering, two kinds, not 4xx, too few reads — none says it
#   S52 the services list empty for every client (no control)   S53 an object, no clientId, clientId a string, and an
#       object of well-formed rows keyed by id   S54 one row left out   S55 a full page   S56 one client's list fails
#   S57 no sales chat read   S58 every strict read refused   S59 every support answer refused
#   S60 the request limit inside N-SU6   S61 an error inside N-SU6   S62 the controls
#   S63 every services read failing 500: not one 4xx code, never "every"   S64 four reads and five: the "every" floor
#   S65 Part U on, every services read 405: today's column is Part U's own (unknown: service mode for every sales chat)
#   S66 Part E on with failures: both marks on both owner lines
#   S67 every sales client's answer refused by the strict read: the welcome-back count not counted, never 0
#   S68 an error building one sales chat's prompt (probe copies): that chat in no count, in N-SU3 and in N-SU6
#   S69 the two reads naming the same service with another code   S70 no support chat read (every support line paused)
#   S71 every sales client's installed read failing 500: no sales chat's "today" known, the sales counts not counted
#   S72 the same but one whose answer the strict read refuses: the welcome-back count not counted, never 0
#   S1 runs on a book with frames in its -wal, as a live book has, and proves neither the -wal nor the book changes
# then weakened copies — each must be caught, and each run must reach the reader's last line (a crashed copy proves
# nothing, and so does one whose reading stopped on an error it was not meant to raise): of the reader (R1–R136) and of
# the wrapper (X1–X9).
#
# Every block declares how many assertions it makes, and a block that makes another number FAILS. A command the harness
# cannot find is recorded and FAILS at the end, and every helper must be defined before the first scenario. Not
# date-bound: build.php dates every message from the moment it runs.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRCREPO="$(cd "$HERE/../../.." && pwd)"
COMMIT=3dceff8
PLUGIN=dishnet-hybrid-sudan
WRAP="$SRCREPO/scripts/standing-readings.sh"; READ="$SRCREPO/scripts/standing-readings.php"
[ "$(id -u)" = 0 ] || { echo "run as root (it drops to uid 1000 for the container's user)"; exit 2; }
command -v setpriv >/dev/null || { echo "setpriv is needed"; exit 2; }
git -C "$SRCREPO" cat-file -e "$COMMIT^{commit}" 2>/dev/null || { echo "this checkout lacks $COMMIT"; exit 2; }

SB="$(mktemp -d /tmp/surd-XXXXXX)"; chmod 755 "$SB"
LPID=""
cleanup() { [ -n "$LPID" ] && kill "$LPID" 2>/dev/null; wait 2>/dev/null; mountpoint -q "$SB/tinytmp" 2>/dev/null && umount "$SB/tinytmp"; rm -rf "${SB:?}"; }
trap cleanup EXIT
: > "$SB/cnf"
command_not_found_handle() { printf '%s\n' "$1" >> "$SB/cnf"; printf 'harness: command not found: %s\n' "$1" >&2; return 127; }
PASS=0; FAIL=0
ok()    { PASS=$((PASS + 1)); echo "  ok   $1"; }
bad()   { FAIL=$((FAIL + 1)); echo "  FAIL $1"; [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/       /' | head -30; return 0; }
check() { if [ "$1" = "$2" ]; then ok "$3"; else bad "$3" "got [$1], wanted [$2]"; fi; }
has()   { if grep -qF -- "$2" <<< "$1"; then ok "$3"; else bad "$3" "not found: $2"; fi; }
hasnt() { if grep -qF -- "$2" <<< "$1"; then bad "$3" "found: $2"; else ok "$3"; fi; }
SCEN=""; SCEN_WANT=0; SCEN_AT=0
scen() { scen_close; SCEN="$1"; SCEN_WANT="$3"; SCEN_AT=$((PASS + FAIL)); echo "-- $1 $2"; }
scen_close() {
  [ -n "$SCEN" ] || return 0
  local id="$SCEN" n=$((PASS + FAIL - SCEN_AT)); SCEN=""
  if [ "$n" = "$SCEN_WANT" ]; then ok "$id: all $n of its assertions made"
  else bad "$id: $n assertion(s) made, $SCEN_WANT declared — part of the block was skipped, or it changed without its count"; fi
}

# ── the sandbox ──────────────────────────────────────────────────────────────────────────────────────────────────────
mkdir -p "$SB/plugins" "$SB/bin" "$SB/logs" "$SB/ctmp" "$SB/tinytmp"
chmod 1777 "$SB/ctmp"
git -C "$SRCREPO" archive "$COMMIT" "$PLUGIN" | tar -x -C "$SB/plugins" || { echo "archive failed"; exit 2; }
chown -R 1000:1000 "$SB/plugins"   # as on a server where the plugin's user owns the tree: the reader could write there
P="$SB/plugins/$PLUGIN"; D="$SB/plugins/.$PLUGIN-data"
PORT=$(( 20000 + RANDOM % 20000 ))
: > "$SB/fake.log"; chmod 666 "$SB/fake.log"
build() { php -d log_errors=0 "$HERE/build.php" "$P" "$D" "http://127.0.0.1:$PORT" "$SB/fx.json" "$@" >/dev/null || { echo "build.php failed"; exit 2; }
          chown -R 1000:1000 "$D" "$P/ucrm.json" "$P/.deployed-commit"; chmod 755 "$SB/plugins"; chmod 644 "$SB/fx.json"; }
build
FAKE_FX="$SB/fx.json" FAKE_LOG="$SB/fake.log" php -S "127.0.0.1:$PORT" "$HERE/fake-ucrm.php" >/dev/null 2>&1 & LPID=$!
for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/probe" && break; sleep 0.1; done; : > "$SB/fake.log"

cat > "$SB/bin/docker" <<SH
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$SB/docker.log"
[ "\$1" = exec ] || { echo "fake docker: only exec" >&2; exit 1; }; shift
user=""; envs=(); while :; do case "\$1" in -u) user="\$2"; shift 2 ;; -e) envs+=("\$2"); shift 2 ;; -i) shift ;; *) break ;; esac; done
[ "\$1" = ucrm ] || { echo "Error: No such container: \$1" >&2; exit 1; }; shift
[ -f "$SB/dockerfail-sh" ] && [ "\$1" = sh ] && { echo "Error: container is restarting" >&2; exit 1; }
umask 022   # a container's own umask: docker exec does not carry the wrapper's 077 into it
E=(env -i PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin HOME=/tmp "\${envs[@]}")
if [ -n "\$user" ]; then exec setpriv --reuid="\${user%%:*}" --regid="\${user##*:}" --clear-groups "\${E[@]}" "\$@"; else exec "\${E[@]}" "\$@"; fi
SH
chmod 755 "$SB/bin/docker"

# ── the helpers: every one defined here, before the first scenario ──────────────────────────────────────────────────
snap() { (cd "$SB/plugins" && find . -type f ! -name 'plugin.sqlite3-wal' ! -name 'plugin.sqlite3-shm' -print0 | sort -z | xargs -0 sha256sum); }
rowsdump() {  # every table's rows, in order, hashed: a write the -wal would hide shows here
  php -r '$p = new PDO("sqlite:file:" . $argv[1] . "?mode=ro", null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]); $o = "";
    foreach ($p->query("SELECT name FROM sqlite_master WHERE type = \"table\" ORDER BY name")->fetchAll(PDO::FETCH_COLUMN) as $t) {
      $o .= $t . ":" . hash("sha256", json_encode($p->query("SELECT * FROM [" . $t . "] ORDER BY rowid")->fetchAll(PDO::FETCH_NUM))) . "\n"; }
    echo hash("sha256", $o);' "$D/plugin.sqlite3"
}
run_wrap() {  # $1 = the wrapper (it reads the reader beside it); the rest = its arguments; TMPD overrides the temporary folder
  local w="$1"; shift; rm -f "$SB/logs/"standing-readings-*.log; : > "$SB/docker.log"; : > "$SB/fake.log"
  OUT="$(PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_SU_TMP="${TMPD:-$SB/ctmp}" bash "$w" "$@" 2>&1 </dev/null)"; RC=$?
  LOGF="$(ls "$SB/logs/"standing-readings-*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
}
leaks() {  # $1 = text: every planted string, fictitious number or id it holds (the cat line excluded)
  local t; t="$(grep -v -e '^The log: ' -e '^  installed commit [0-9a-f]\{7\} · the reader [0-9a-f ]*$' <<< "$1")"; local leaked=""   # hex fingerprints, not ids
  for s in $(grep -ohE 'PLANT_[A-Za-z0-9_]+' "$HERE/build.php" "$HERE/run.sh" | grep -v '^PLANT_STDOUT$' | sort -u); do grep -qF "$s" <<< "$t" && leaked="$leaked $s"; done
  for s in 0700000 '700000' '070012' '<digits>' 127.0.0.1 "$PORT" 'example.invalid' 'Control'; do grep -qF -- "$s" <<< "$t" && leaked="$leaked $s"; done
  # the clients' ids (6001-6015, 6099), their services' (60010-60151) and the conversations' (201-231)
  grep -qE '(^|[^0-9.])(60(0[1-9]|1[0-5]|99)|60[01][0-9]{2}|2(0[1-9]|[12][0-9]|3[01]))([^0-9]|$)' <<< "$t" && leaked="$leaked an-id"
  printf '%s' "${leaked:- none}"
}
privacy() { check "$(leaks "$1")" " none" "$2: nothing planted, no number, no id, no name"; }
ended() { grep -qE '^== done: ' <<< "$OUT"; }
leftover() { find "$SB/ctmp" -mindepth 1 -maxdepth 1 -name 'su-readings-*' | wc -l | tr -cd '0-9'; }
gets() { grep -c '^GET ' "$SB/fake.log" | tr -cd '0-9'; }
notget() { grep -vc '^GET ' "$SB/fake.log" | tr -cd '0-9'; }
setmeta() {  # $1 = PHP statements on $u (ucrm.json, decoded): rewrites the sandbox's ucrm.json in place (its owner kept)
  php -r '$f = $argv[1]; $u = json_decode(file_get_contents($f), true); eval($argv[2]); file_put_contents($f, json_encode($u, JSON_UNESCAPED_SLASHES));' "$P/ucrm.json" "$1" \
    || { echo "setmeta failed"; exit 2; }
}
mkcopy() {  # $1 = id, $2 = which file (php|sh), then anchor/replacement pairs, each anchor exactly once; sets W
  local d="$SB/w-$1"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$READ" "$d/"; local f="$d/standing-readings.$2" id="$1"; shift 2
  python3 -I -c 'import sys
s = open(sys.argv[1]).read(); p = sys.argv[2:]
assert p and len(p) % 2 == 0, "pairs"
for a, b in zip(p[0::2], p[1::2]):
    assert s.count(a) == 1, ("anchor", a[:60], s.count(a))
    s = s.replace(a, b)
open(sys.argv[1], "w").write(s)' "$f" "$@" || { bad "$id: the copy could not be made"; return 1; }
  W="$d/standing-readings.sh"
}
# every form in which the reader reports an error it absorbed: a section stopped, a chat or a loop it stopped on
CRASHRE=': STOPPED \(|NOT READ — [A-Za-z\\]+ at line|stopped on them \(|stopped on an error in the code \(|code stopped on \('
caught() {  # $1 id, $2 yes|no, $3 what, $4 crash-ok when the copy is meant to stop a reading on an error; a copy that did
  # not reach its last line proves nothing, and nor does one whose reading stopped on an error it was not meant to raise
  if ! ended; then bad "$1 not staged (the copy did not reach its last line)"
  elif [ "${4:-}" != crash-ok ] && grep -qE "$CRASHRE" <<< "$OUT"; then bad "$1 not staged (a reading stopped on an error)"
  elif [ "$2" = yes ]; then ok "$1 caught ($3)"; else bad "$1 NOT caught ($3)"; fi
}
yn() { if grep -qF -- "$1" <<< "$OUT"; then echo yes; else echo no; fi; }   # the copy's output holds this line
ny() { if grep -qF -- "$1" <<< "$OUT"; then echo no; else echo yes; fi; }   # the copy's output lacks this line
standin() {  # a stand-in reader beside a copy of the wrapper: 10- and 9-digit runs on stdout and on stderr; sets W
  local d="$SB/w-standin"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$d/"
  printf '%s\n' '<?php' 'echo "out 0700000499 PLANT_STDOUT\nout9 700000491\n"; fwrite(STDERR, "err 0700000498\nerr9 700000492\n"); echo "== done: stand-in ==\n"; exit(0);' > "$d/standing-readings.php"
  W="$d/standing-readings.sh"
}
# S20 and X8: a stand-in reader beside a wrapper that makes a copy folder, says so, and sleeps; the wrapper is started in a
# session of its own and the whole session gets SIGINT (a Ctrl-C) once the log shows the copy exists. The launcher
# restores SIGINT's default before it execs the wrapper, as the owner's terminal would have it.
trapin() {  # $1 = the wrapper to copy; sets W
  local d="$SB/w-trap"; rm -rf "$d"; mkdir -p "$d"; cp "$1" "$d/standing-readings.sh"
  printf '%s\n' '<?php' '$d = getenv("TMPDIR") . "/su-readings-trap00000001"; @mkdir($d, 0700); touch($d . "/book.sqlite3"); echo "TRAPMARK\n"; sleep(30); echo "== done: stand-in ==\n";' > "$d/standing-readings.php"
  W="$d/standing-readings.sh"
}
trap_run() {  # runs $W, signals it, waits; sets TRAPLOG
  rm -f "$SB/logs/"standing-readings-*.log
  PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_SU_TMP="$SB/ctmp" \
    python3 -I -c 'import os, signal, sys; signal.signal(signal.SIGINT, signal.SIG_DFL); os.setsid(); os.execvp(sys.argv[1], sys.argv[1:])' bash "$W" > "$SB/trap.out" 2>&1 < /dev/null & local sp=$!
  local n=0; until grep -qs TRAPMARK "$SB/logs/"standing-readings-*.log || [ "$n" -ge 150 ]; do sleep 0.1; n=$((n + 1)); done
  kill -INT -- "-$sp" 2>/dev/null; wait "$sp" 2>/dev/null
  TRAPLOG="$(cat "$SB/logs/"standing-readings-*.log 2>/dev/null)"
}
walplant() {  # frames left in the book's -wal, as a live plugin leaves them: a writer that never checkpoints, killed
  setpriv --reuid=1000 --regid=1000 --clear-groups php -r '$p = new PDO("sqlite:" . $argv[1]); $p->exec("PRAGMA wal_autocheckpoint = 0");
    $p->prepare("INSERT INTO wa_reply_templates (name, match_pattern, response_body) VALUES (?, ?, ?)")->execute(["PLANT_WALROW", "x", "y"]);
    posix_kill(getmypid(), 9);' "$D/plugin.sqlite3" >/dev/null 2>&1; return 0
}
walsum() { sha256sum "$D/plugin.sqlite3-wal" 2>/dev/null | cut -c1-16; }
mainsum() { sha256sum "$D/plugin.sqlite3" | cut -c1-16; }
for f in ok bad check has hasnt scen scen_close build snap rowsdump run_wrap leaks privacy ended leftover gets notget setmeta walplant walsum mainsum \
         mkcopy caught yn ny standin trapin trap_run; do
  declare -F "$f" >/dev/null || { echo "harness: $f is not defined before the first scenario"; exit 2; }
done
TMPD=""

# The expected lines, counted by hand from build.php's comments.
CHATS="  25 chat(s) with a message from the customer; 15 number(s) on the three roles' lines; on other lines, not a WhatsApp role and not read (other: 1 · web: 1)"
APART="  set apart, as the worker never answers them: a staff member's number: 1 · line sales-009 (paused): 1 · line support-002 (the assistant is off there): 1 · on the assistant-off list: 1 · only photos, videos, stickers, documents or voice notes not answered: 2"
WHO="  who each number is (DishNetTools::identifyCustomerByPhone): one client: 12 · several clients: 1 · no client: 2"
WHOS="    sales:   one client: 9 · several clients: 1 · no client: 2"
STS="  sales:   existing: 4 · former: 1 · lead: 2 · registered: 1 · unknown: 1"
STU="  support: existing: 2 · other: 1 · unknown: 1"
STA="  account: unknown: 1"
P1="    service mode → service mode: 5"; P2="    sign-up in progress → sign-up in progress: 3"
P3="    sign-up in progress → welcome back (former customer): 1"
L1='    "Existing customer" → "Existing customer — has a live service with us": 3'
L2='    "Existing customer" → "In our billing system": 1'
L3='    "Prospect, not yet a customer" → "Existing customer — has a live service with us": 1'
L4='    "Existing customer" → "Former customer — their service has ended": 1'
L5='    "Prospect, not yet a customer" → "Prospect in our billing system — no service yet": 2'
L6='    "Existing customer" → "In our billing system — no service yet": 1'
V1='    "none active yet — sign-up in progress" → "(no Service line)": 4'
V2='    "has a live service with us" → "(no Service line)": 5'
U1='    "Existing customer" → "In our billing system": 2'
U2='    "Existing customer" → "Existing customer — has a live service with us": 1'
U3='    "Prospect, not yet a customer" → "Existing customer — has a live service with us": 1'
FD='  of them: 2 paying client(s) (a live service) no longer called "Prospect, not yet a customer" on sales or support (F-D) (not among them: 2 chat(s) whose services answer the strict read refused, "unknown" with Part U); 1 former customer(s) on sales told to welcome them back instead of "a sign-up in progress"'
W5='  without Part U: 0 as words, 4 as "status N", 0 another way · with it: 2 as words, 1 as "status N", 0 another way (4 support chat(s)) (1 support chat(s) whose services answer the strict read refused: unknown)'
REQ='  uCRM: 39 GET, 63 answered from memory, 0 failed (no connection, an error other than 404, or a 2xx that is not JSON), 0 not found (404), 0 refused (refused must be 0) · the store: 0 refused (must be 0)'
CTRL="  the controls (a made-up customer, every standing on sales and accounts, both legacy forms, support's service lines, an unknown line): all hold"
blk() { awk -v h="  $1 (" 'index($0, h) == 1 { f = 1 } f && /^$/ { exit } f' <<< "$OUT"; }   # one role's block of N-SU4
sumof() { awk -v h="$1" 'index($0, h) == 1 { print; exit }' <<< "$OUT" | grep -oE '[a-z]+: [0-9]+' | awk -F': ' '{ s += $2 } END { print s + 0 }'; }   # the total of the first line starting with $1

# ── S1 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S1 "the default run" 74
walplant; WAL0="$(walsum)"; MAIN0="$(mainsum)"
check "$([ -s "$D/plugin.sqlite3-wal" ] && echo frames || echo empty)" frames "S1: the book has frames in its -wal, as a live book does"
BEFORE="$(snap)"; ROWS0="$(rowsdump)"
run_wrap "$WRAP"
check "$RC" 0 "S1: exit 0"
has "$OUT" "  installed commit 3dceff8 · the reader " "S1: the header"
has "$OUT" "  the reader's three posture lines and four legacy lines match their recorded lengths and sha256 prefixes" "S1: its constants checked"
has "$OUT" "  Part U in the installed code: present — CustomerStanding::VALUES, BrainContext::STANDINGS and DishNetAiBrain::STANDING_LINES name the six standings" "S1: Part U's code found"
has "$OUT" "  the tenant profile: uganda" "S1: the tenant"
has "$OUT" "(14 days), the most recent 200 numbers" "S1: the period and the cap, by default"
has "$OUT" "  uCRM: configured — asked by GET only, on the four paths the worker's reads use" "S1: uCRM"
has "$OUT" "  the book's copy: made and read, integrity ok" "S1: the copy"
has "$OUT" "  the assistant (ai_enabled): on" "S1: the assistant on"
has "$OUT" "  Part U (customer_standing_enabled): off — its controls: an in-memory \"1\" reads on, \"0\" reads off" "S1: Part U off, its controls"
has "$OUT" "  Part E (existing_customer_enabled): off, as AC-O2 (a) keeps it — its control: an in-memory \"1\" reads on" "S1: Part E off"
has "$OUT" "  the prompt's mode: append, custom text not set" "S1: the prompt's mode"
has "$OUT" "  an outside assistant (shopbot_ai_url): not set" "S1: no outside assistant"
has "$OUT" "  the channel registry (multi_number_channels_enabled): on — a line's role is its wa_channels row" "S1: the registry"
has "$OUT" "$CTRL" "S1: the controls hold"
has "$OUT" "$CHATS" "S1: the chats (before the period, OUT only, the website, a paused line, the assistant off, a line out of shape: out)"
has "$OUT" "$APART" "S1: set apart (a staff number, the assistant-off list, a photo only, a voice note never answered; one answered kept)"
has "$OUT" "  NOT set apart (not read here): one of DishNet's own numbers writing to another line, and salesperson lines refused while the department numbers are not all verified" "S1: the limit said in the log"
has "$OUT" "  the client index: 13 row(s)" "S1: the index"
has "$OUT" "  numbers read: 15 of 15 (the most recent first)" "S1: every number read"
has "$OUT" "$WHO" "S1: who each number is"
has "$OUT" "$WHOS" "S1: on sales"
has "$OUT" "    support: one client: 4" "S1: on support"
has "$OUT" "    account: one client: 1" "S1: on accounts"
check "$(grep -m1 '^  sales:   ' <<< "$OUT")" "$STS" "S1: the standings on sales (a malformed read unknown), the whole line"
has "$OUT" "$STU" "S1: on support (code 6 other, a malformed read unknown)"
has "$OUT" "$STA" "S1: on accounts, unknown"
has "$OUT" '  services answers uCRM gave in a form the strict read refuses, or "not found": 2 — "unknown", as the worker would make them' "S1: the malformed answers"
has "$OUT" '  "with Part U" is what the assistant is told once Part U is switched on; "without", what it is told now' "S1: which column is now"
SB1="$(blk sales)"; SU1="$(blk support)"; SA1="$(blk account)"
has "$SB1" "  sales (9 chat(s) with one identified client):" "S1: the sales block"
for l in "$P1" "$P2" "$P3"; do has "$SB1" "$l" "S1: sales, a posture: ${l#    }"; done
for l in "$L1" "$L2" "$L3" "$L4" "$L5" "$L6"; do has "$SB1" "$l" "S1: sales, a Status line: ${l#    }"; done
has "$SB1" "$V1" "S1: sales, the Service line gone (sign-up)"; has "$SB1" "$V2" "S1: sales, the Service line gone (live)"
has "$SU1" "  support (4 chat(s) with one identified client):" "S1: the support block"
for l in "$U1" "$U2" "$U3"; do has "$SU1" "$l" "S1: support, a Status line: ${l#    }"; done
has "$SA1" "  account (1 chat(s) with one identified client):" "S1: the account block"
has "$SA1" '    "Existing customer" → "In our billing system": 1' "S1: account, its Status line"
has "$OUT" "$FD" "S1: F-D on sales and on support, and the welcome back, by client"
has "$OUT" "$W5" "S1: support's service lines (a malformed answer gives none with Part U)"
has "$OUT" "$REQ" "S1: the requests (each path once)"
has "$OUT" "  N-SU4: 14 chat(s) judged; 2 paying client(s) no longer called a prospect (not among them: 2 chat(s) the strict read refused); 1 former customer(s) welcomed back instead of a sign-up in progress" "S1: for the owner"
has "$OUT" '  N-SU5: support'"'"'s service lines with Part U: 2 as words, 1 as "status N" (4 chat(s)) (1 support chat(s) whose services answer the strict read refused: unknown)' "S1: N-SU5 for the owner"
has "$OUT" "== done: every reading made — send the log ==" "S1: every reading made"
check "$(gets)|$(notget)" "39|0" "S1: uCRM asked 39 GETs and nothing else"
has "$OUT" "  by this path, sales:   existing: 4 · former: 1 · lead: 2 · registered: 1 · unknown: 1" "S1: N-SU6's standings, by the services list"
has "$OUT" "  where the installed path answered too, the services named and their codes: the same for 7 client(s), different for 0" "S1: N-SU6: the two paths agree (a non-empty set only)"
has "$OUT" "  clients asked: 11 — no usable answer: 0 (of them: not a list 0 · a row with no integer clientId 0 · a row naming another client 0) · held a service for the client asked: 8 · a full page of 100 rows (perhaps cut): 0" "S1: N-SU6's answers, by kind, and its control"
check "$(grep -cE "^  uCRM's answers took [0-9]+ min [0-9]{2} s in all; the slowest, [0-9]+\.[0-9] s \(a request is given up after 30 s\)$" <<< "$OUT")" 1 "S1: the time uCRM's answers took"
has "$OUT" '  N-SU6: and were Part U on, reading that way: by chat existing: 6 · former: 1 · lead: 2 · registered: 1 · other: 1 · unknown: 2; 2 paying client(s) (a live service, by the strict read) no longer called a prospect (not among them: 2 chat(s) the strict read refused); 1 former customer(s) welcomed back' "S1: N-SU6 for the owner, the refused answers named"
check "$(grep -cxF -- '  N-SU6: 0 paying client(s) on sales told today they are a sign-up in progress' <<< "$OUT")" 1 "S1: N-SU6: no payer told a sign-up while the installed read works (and nothing said of 0)"
has "$OUT" "  by this path, support: existing: 2 · other: 1 · unknown: 1" "S1: N-SU6's standings on support"
has "$OUT" '  and: 2 paying client(s) (a live service, by the strict read) called "Prospect, not yet a customer" today, no longer with the read fixed and Part U on (F-D) (not among them: 2 chat(s) whose answer the strict read refused, "unknown" with Part U); 1 former customer(s) on sales welcomed back instead of what they are told today' "S1: N-SU6's F-D and welcome-back counts, in full"
has "$OUT" "  sales, were Part U switched on with the read as it is: 0 sales chat(s) told they are an existing customer though by the services list they hold no live service" "S1: N-SU6: Part U with the read as it is misleads nobody while every read answers"
has "$OUT" "  N-SU6: were Part U switched on with the read as it is, 0 sales chat(s) told they are an existing customer though by the services list they hold no live service" "S1: N-SU6: the same, for the owner"
hasnt "$OUT" "  failed, " "S1: no failure kind printed"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")|$(grep -E ' php .*-- ' "$SB/docker.log" | grep -c -- '-u 1000:1000')" "1|1" "S1: the reader run once, as the book's owner"
privacy "$OUT" "S1"
check "$(snap)" "$BEFORE" "S1: the plugin's files and the book unchanged"
check "$(rowsdump)" "$ROWS0" "S1: the book's rows unchanged"
check "$(walsum)|$(mainsum)" "$WAL0|$MAIN0" "S1: the -wal and the book byte for byte, its frames never checkpointed"
check "$(leftover)" 0 "S1: no copy left"
check "$(stat -c %a "$LOGF")|$(stat -c %a "$SB/logs")" "600|700" "S1: the log 600 in a folder of 700"
check "$(sed '/^The log: /d' <<< "$OUT")" "$LOGT" "S1: the log is the terminal"

# ── S2, S3: the options ──────────────────────────────────────────────────────────────────────────────────────────────
scen S2 "--days 1" 4
run_wrap "$WRAP" --days 1
check "$RC" 0 "S2: exit 0"
has "$OUT" "  24 chat(s) with a message from the customer; 15 number(s)" "S2: n401's support chat (50 h ago) out"
has "$(blk support)" "  support (3 chat(s) with one identified client):" "S2: support's three chats"
has "$OUT" '  without Part U: 0 as words, 3 as "status N", 0 another way · with it: 1 as words, 1 as "status N", 0 another way (3 support chat(s)) (1 support chat(s) whose services answer the strict read refused: unknown)' "S2: support's service lines"

scen S3 "--numbers 3" 4
run_wrap "$WRAP" --numbers 3
check "$RC" 0 "S3: exit 0 (a stated sample)"
has "$OUT" "  numbers read: 3 of 15 (the most recent first) — left out, as --numbers asks: 12 number(s), 13 chat(s)" "S3: the rest named, as asked"
has "$OUT" "  sales:   existing: 2 · former: 1" "S3: the three most recent"
has "$OUT" "the most recent 3 numbers" "S3: the cap stated"

# ── S4, S5: refusals ─────────────────────────────────────────────────────────────────────────────────────────────────
scen S4 "wrong arguments" 16
for a in "--days 0" "--days 31" "--days x" "--numbers 0" "--numbers 1001" "--numbers x" "--since 2026-12-01" "--days 3 --days 3"; do
  # shellcheck disable=SC2086
  run_wrap "$WRAP" $a
  check "$RC" 1 "S4: refused: $a"
  check "$(ls "$SB/logs/"standing-readings-*.log 2>/dev/null | wc -l)" 0 "S4: no log made: $a"
done

scen S5 "a root-owned book" 3
chown 0:0 "$D/plugin.sqlite3"; run_wrap "$WRAP"; chown 1000:1000 "$D/plugin.sqlite3"
check "$RC" 1 "S5: refused"
has "$OUT" "the book is root's — this script never runs the reader as root" "S5: the reason"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S5: the reader never run"

# ── S6–S9, S30: the switches, the prompt's mode, the assistant off ─────────────────────────────────────────────────
scen S6 "Part U on" 8
build u-on; run_wrap "$WRAP"
check "$RC" 0 "S6: exit 0"
has "$OUT" "  Part U (customer_standing_enabled): ON — its controls: an in-memory \"1\" reads on, \"0\" reads off" "S6: Part U ON"
has "$OUT" '  "with Part U" is what the assistant is told now (Part U reads ON); "without", what it was told before' "S6: the column that is now"
has "$OUT" "$P3" "S6: the same transitions"
has "$OUT" "  N-SU1: Part U reads ON; Part E reads off" "S6: for the owner"
has "$OUT" "  sales, what the assistant is told: today (Part U reads ON) → the read fixed, were Part U off → the read fixed, Part U on" "S6: N-SU6's columns named for Part U on"
has "$OUT" "  N-SU6: 0 paying client(s) on sales told today (Part U reads ON) they are a sign-up in progress" "S6: N-SU6's first owner line, today being Part U's"
has "$OUT" "  N-SU6: and with Part U on, as it reads now, reading that way: by chat existing: 6 · former: 1 · lead: 2 · registered: 1 · other: 1 · unknown: 2; 0 paying client(s) (a live service, by the strict read) no longer called a prospect (not among them: 2 chat(s) the strict read refused); 0 former customer(s) welcomed back" "S6: nothing left to change: Part U already says it"

scen S7 "Part E on" 10
build e-on; run_wrap "$WRAP"
has "$OUT" "  Part E (existing_customer_enabled): ON — AC-O2 (a), 31 Dec, keeps it OFF: send the log before anything else" "S7: Part E ON, in words"
has "$OUT" "  N-SU1: Part U reads off; Part E reads ON (AC-O2 (a) keeps it off)" "S7: for the owner"
has "$OUT" "  INCONCLUSIVE — Part E reads ON: it answers existing customers itself with its fixed reply, and recomputes the accounts standing, so the prompts above are not what they are sent" "S7: N-SU4 INCONCLUSIVE"
has "$OUT" "unless Part E's own read recomputes it — Part E reads ON)" "S7: the accounts note follows Part E"
has "$OUT" "  INCONCLUSIVE — Part E reads ON: it answers existing customers itself, so the prompts above are not what is sent" "S7: N-SU6 INCONCLUSIVE"
has "$OUT" "  N-SU6: 0 paying client(s) on sales told today they are a sign-up in progress — INCONCLUSIVE: Part E reads ON: it answers existing customers itself" "S7: N-SU6's first owner line marked"
has "$OUT" "1 former customer(s) welcomed back instead of what they are told today — INCONCLUSIVE: Part E reads ON: it answers existing customers itself" "S7: N-SU6's third owner line marked"
has "$OUT" "(1 support chat(s) whose services answer the strict read refused: unknown) — INCONCLUSIVE: Part E reads ON" "S7: N-SU5 marked"
check "$RC" 3 "S7: exit 3"
privacy "$OUT" "S7"

S8N4='  of them: 2 paying client(s) (a live service) no longer called "Prospect, not yet a customer" on sales or support (F-D) (not among them: 2 chat(s) whose services answer the strict read refused, "unknown" with Part U); former customers on sales welcomed back: not counted (no posture is sent: override mode)'
S8N6='  and: 2 paying client(s) (a live service, by the strict read) called "Prospect, not yet a customer" today, no longer with the read fixed and Part U on (F-D) (not among them: 2 chat(s) whose answer the strict read refused, "unknown" with Part U); former customers on sales welcomed back: not counted (no posture is sent: override mode)'
scen S8 "override mode with custom text" 15
build override; run_wrap "$WRAP"
check "$RC" 0 "S8: exit 0"
has "$OUT" "  the prompt's mode: override, custom text set (not printed) — OVERRIDE WITH CUSTOM TEXT: no posture is sent on sales, so Part U changes the Status line, removes the sales Service line and gives support status words (N-SU4, N-SU5 show them)" "S8: named"
has "$OUT" "all hold (no posture is expected: override mode)" "S8: the controls expect no posture"
has "$(blk sales)" "    no posture → no posture: 9" "S8: no posture either way"
has "$(blk sales)" "$L4" "S8: the Status line still changes"
has "$OUT" '  of them: paying clients on sales told "a sign-up in progress": not counted (no posture is sent: override mode)' "S8: N-SU6 counts no posture"
has "$OUT" "  N-SU6: paying clients on sales not counted (override mode: no posture is sent)" "S8: N-SU6 for the owner"
has "$OUT" "  N-SU4: 14 chat(s) judged; 2 paying client(s) no longer called a prospect (not among them: 2 chat(s) the strict read refused); former customers welcomed back not counted (override mode)" "S8: N-SU4 counts no welcome back"
has "$OUT" "$S8N4" "S8: N-SU4's welcome back not counted, the reason named"
has "$OUT" "$S8N6" "S8: N-SU6's welcome back not counted, the reason named"
has "$OUT" "  sales, were Part U switched on with the read as it is: not counted (no posture is sent: override mode)" "S8: N-SU6: no existing-customer count without a posture"
has "$OUT" "  N-SU6: were Part U switched on with the read as it is, clients told they are an existing customer not counted (override mode)" "S8: N-SU6's second owner line"
has "$OUT" "the strict read refused); former customers not counted (override mode)" "S8: N-SU6's third owner line"
hasnt "$OUT" "0 former customer(s)" "S8: no welcome-back 0 printed over no posture"
privacy "$OUT" "S8"

scen S9 "an outside assistant" 8
build shopbot; run_wrap "$WRAP"
has "$OUT" "  an outside assistant (shopbot_ai_url): SET — replies come from it, and it is sent no standing (lib/ShopBotPayload.php)" "S9: named"
has "$OUT" "  INCONCLUSIVE — an outside assistant answers (shopbot_ai_url): it is sent no standing, no Status line and no posture, so the prompts above are not what it is sent" "S9: N-SU4 INCONCLUSIVE"
has "$OUT" "  INCONCLUSIVE — an outside assistant answers (shopbot_ai_url): it is sent no standing and no posture, so the prompts above are not what is sent" "S9: N-SU6 INCONCLUSIVE"
has "$OUT" "  N-SU6: 0 paying client(s) on sales told today they are a sign-up in progress — INCONCLUSIVE: an outside assistant answers (shopbot_ai_url): it is sent no standing and no posture" "S9: N-SU6's first owner line marked"
has "$OUT" "(1 support chat(s) whose services answer the strict read refused: unknown) — INCONCLUSIVE: an outside assistant answers" "S9: N-SU5 marked"
has "$OUT" "1 former customer(s) welcomed back instead of what they are told today — INCONCLUSIVE: an outside assistant answers (shopbot_ai_url): it is sent no standing and no posture" "S9: N-SU6's second owner line marked"
check "$RC" 3 "S9: exit 3"
privacy "$OUT" "S9"

scen S30 "the assistant off (ai_enabled)" 7
build ai-off; run_wrap "$WRAP"
has "$OUT" "  the assistant (ai_enabled): OFF — the reply worker answers no chat (run_worker.php), so nothing below is sent to anyone" "S30: named"
has "$OUT" "  INCONCLUSIVE — the assistant is off on this install: no prompt shown below is sent" "S30: INCONCLUSIVE"
has "$OUT" "  N-SU4: 14 chat(s) judged; 2 paying client(s) no longer called a prospect (not among them: 2 chat(s) the strict read refused); 1 former customer(s) welcomed back instead of a sign-up in progress — INCONCLUSIVE: the assistant is off" "S30: N-SU4 marked"
has "$OUT" "(1 support chat(s) whose services answer the strict read refused: unknown) — INCONCLUSIVE: the assistant is off" "S30: N-SU5 marked"
has "$OUT" "1 former customer(s) welcomed back instead of what they are told today — INCONCLUSIVE: the assistant is off (ai_enabled): nothing is sent" "S30: N-SU6 marked"
has "$OUT" "== done: 4 reading(s) NOT READ, PARTIAL or INCONCLUSIVE (N-SU1, N-SU4, N-SU5, N-SU6) — send the log ==" "S30: every reading it touches named"
check "$RC" 3 "S30: exit 3"

# ── S10–S16, S25, S29, S31, S32: the data and uCRM ───────────────────────────────────────────────────────────────────
scen S10 "the registry off" 3
build registry-off; run_wrap "$WRAP"
has "$OUT" "  the channel registry (multi_number_channels_enabled): off — a line's id is its role" "S10: named"
has "$OUT" "  25 chat(s) with a message from the customer; 13 number(s) on the three roles' lines; on other lines, not a WhatsApp role and not read (other: 1 · sales-001: 1 · sales-003: 1 · sales-009: 1 · support-002: 1 · web: 1)" "S10: only the three ids are roles"
check "$RC" 0 "S10: exit 0"

scen S11 "no client index" 5
build no-index; run_wrap "$WRAP"
has "$OUT" "  the client index: EMPTY OR ABSENT in the copy — every number was looked up in uCRM" "S11: named"
has "$OUT" "$WHO" "S11: the same people, through uCRM"
check "$(grep -m1 '^  sales:   ' <<< "$OUT")" "$STS" "S11: the same standings, the whole line"
check "$(gets)|$(notget)" "51|0" "S11: 51 GETs"
check "$RC" 0 "S11: exit 0"

scen S12 "the registry on, no wa_channels" 3
build no-channels; run_wrap "$WRAP"
has "$OUT" "  NOT READ — the channel registry is on and the book has no wa_channels table: no line's role can be read" "S12: NOT READ"
has "$OUT" "  INCONCLUSIVE — no chat with one identified client was read: no standing can be shown" "S12: nothing judged"
check "$RC" 3 "S12: exit 3"

scen S13 "a number too short to look up" 5
build short; run_wrap "$WRAP"
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client: 12 · several clients: 1 · no client: 2 · look-up failed: 1" "S13: counted"
has "$OUT" "  PARTIAL — 1 look-up(s) failed (uCRM gave no answer to the number search, or the number is too short to look up): those chats are not judged" "S13: PARTIAL"
check "$(grep -m1 '^  sales:   ' <<< "$OUT")" "$STS" "S13: the rest judged, the whole line"
check "$RC" 3 "S13: exit 3"
privacy "$OUT" "S13"

scen S14 "no message from a customer in the period" 4
build quiet; run_wrap "$WRAP"
has "$OUT" "  0 chat(s) with a message from the customer; 0 number(s) on the three roles' lines" "S14: none"
has "$OUT" "  INCONCLUSIVE — no number on the three roles' lines wrote in during the period: nothing below can be judged" "S14: never 0"
has "$OUT" "  N-SU4: INCONCLUSIVE (no chat judged)" "S14: N-SU4 too"
check "$RC" 3 "S14: exit 3"

scen S15 "the South Sudan profile" 4
build south; run_wrap "$WRAP"
has "$OUT" "  the tenant profile: south-sudan — NOTE: Part U acts on Uganda only" "S15: named"
has "$OUT" "  Part U (customer_standing_enabled): off — its controls: an in-memory \"1\" reads OFF, \"0\" reads off" "S15: the control"
has "$OUT" "  INCONCLUSIVE — Part U's controls do not hold: switched on, it would not act on this install (the tenant gate), so a reading of off or on proves nothing" "S15: INCONCLUSIVE"
check "$RC" 3 "S15: exit 3"

scen S16 "uCRM answers 500 to everything" 6
build down; run_wrap "$WRAP"
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client, its record not read: 11 · several clients: 1 · look-up failed: 3" "S16: never 'no client' when uCRM failed"
has "$OUT" "  PARTIAL — 11 client(s) whose uCRM record could not be read: those chats are not judged" "S16: the records PARTIAL"
has "$OUT" "  PARTIAL — 3 look-up(s) failed (uCRM gave no answer to the number search, or the number is too short to look up): those chats are not judged" "S16: the look-ups PARTIAL"
has "$OUT" "  INCONCLUSIVE — no chat with one identified client was read: no standing can be shown" "S16: nothing judged"
check "$RC" 3 "S16: exit 3"
privacy "$OUT" "S16"

FAILWHO="  who each number is (DishNetTools::identifyCustomerByPhone): one client: 10 · one client, its record not read: 1 · several clients: 1 · look-up failed: 3"
FAILSVC="  PARTIAL — 1 chat(s) whose services uCRM did not give (no connection, an error, or this run's limits): not judged"
S25ORDER="  failed, number searches|  failed, client records|  failed, services by clients/{id}/services|  failed, services by clients/services?clientId=|"
scen S25 "uCRM fails the number search, one record and one services read" 15
build fails; run_wrap "$WRAP"
has "$OUT" "$FAILWHO" "S25: each failure its own kind, never 'no client'"
has "$OUT" "  PARTIAL — 1 client(s) whose uCRM record could not be read: those chats are not judged" "S25: the record"
has "$OUT" "$FAILSVC" "S25: the services"
has "$OUT" "  sales:   existing: 3 · former: 1 · registered: 1 · unknown: 1" "S25: the rest judged"
has "$OUT" ", 9 failed (no connection, an error other than 404, or a 2xx that is not JSON)" "S25: the failures counted (6 searches, 1 record, 1 services read, 1 services list)"
has "$OUT" "former customer(s) on sales told to welcome them back instead of \"a sign-up in progress\" — PARTIAL: 5 chat(s) not judged (N-SU2, N-SU3), so these are the least it can be" "S25: N-SU4's counts marked"
has "$OUT" "== done: 4 reading(s) NOT READ, PARTIAL or INCONCLUSIVE (N-SU2, N-SU3, N-SU4, N-SU6) — send the log ==" "S25: the readings affected, named"
has "$OUT" "  N-SU3: by chat, on sales and support existing: 5 · former: 1 · registered: 1 · other: 1 · unknown: 2; accounts 1 (unknown, always) — PARTIAL (5 chat(s) not judged)" "S25: N-SU3's owner line marked, every chat not judged counted"
has "$OUT" "  PARTIAL — 4 chat(s) N-SU2 did not reach (a look-up that failed, a record not read, or this run's limits): not judged" "S25: N-SU3 names the chats N-SU2 lost"
has "$OUT" "(4 support chat(s); 1 of them whose answer the strict read refused: unknown) — PARTIAL: 4 chat(s) not reached (N-SU2); 1 chat(s) whose services list uCRM did not give, so these are the least it can be" "S25: N-SU6's support line marked"
hasnt "$OUT" "EVERY services read" "S25: one services read failing is not every read"
has "$OUT" "  N-SU6: 0 paying client(s) on sales told today they are a sign-up in progress — PARTIAL: 4 chat(s) not reached (N-SU2); 1 chat(s) whose services list uCRM did not give, so these are the least it can be" "S25: N-SU6's owner line marked by name"
check "$(grep '^  failed, ' <<< "$OUT" | cut -d: -f1 | tr '\n' '|')" "$S25ORDER" "S25: the failures by kind of path, in their order"
has "$OUT" "  uCRM failures: number searches — HTTP 500: 6; client records — HTTP 500: 1; services by clients/{id}/services — HTTP 500: 1; services by clients/services?clientId= — HTTP 500: 1" "S25: for the owner"
check "$RC" 3 "S25: exit 3"

scen S26 "uCRM unreachable: the breaker" 5
build closed; run_wrap "$WRAP"
has "$OUT" "  numbers read: 3 of 15 (the most recent first) — not read: 12 number(s), 13 chat(s)" "S26: stopped after three"
has "$OUT" "  PARTIAL — stopped before every number was read: uCRM stopped answering (3 requests in a row found no connection)" "S26: the reason"
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client, its record not read: 3" "S26: the three not judged"
has "$OUT" "  failed, client records: no connection (could not connect): 3" "S26: the kind, from the client's own error"
check "$RC" 3 "S26: exit 3"

scen S27 "a slow uCRM: the time limit (a probe copy, 2 seconds)" 5
build slow; mkcopy S27 php 'const MAX_SECONDS = 1200;' 'const MAX_SECONDS = 2;' && run_wrap "$W"; build
has "$OUT" "  PARTIAL — stopped before every number was read: this run's time limit of 2 seconds was reached" "S27: the reason"
hasnt "$OUT" "  numbers read: 15 of 15" "S27: not every number read"
check "$(grep -cE "^  uCRM's answers took [0-9]+ min [0-9]{2} s in all; the slowest, [1-9][0-9]*\.[0-9] s " <<< "$OUT")" 1 "S27: the slowest answer took a second or more (the fake waits a second)"
hasnt "$OUT" "  uCRM's answers took 0 min 00 s in all" "S27: the time in all counted"
check "$RC" 3 "S27: exit 3"

scen S28 "the request limit (a probe copy, 10 requests): every number reached is judged" 13
mkcopy S28 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 10;' && run_wrap "$W"
has "$OUT" "  numbers read: 5 of 15 (the most recent first) — not read: 10 number(s), 11 chat(s)" "S28: stopped at the limit"
has "$OUT" "  PARTIAL — stopped before every number was read: this run's limit of 10 uCRM requests was reached" "S28: the reason"
has "$OUT" "  PARTIAL — 1 chat(s) whose services uCRM did not give (no connection, an error, or this run's limits): not judged" "S28: the chat the limit cut, never judged"
has "$OUT" "  PARTIAL — 1 request(s) not made: this run's limit of 10 uCRM requests was reached" "S28: the request not made, counted once however often asked"
has "$OUT" "  PARTIAL — N-SU6 covers the chats read only: 10 chat(s) not reached (N-SU2); 6 chat(s) not read: this run's limit of 10 uCRM requests was reached" "S28: N-SU6's chats not read, named"
has "$OUT" "  INCONCLUSIVE — no chat was judged by this path: nothing to show (not 0)" "S28: N-SU6 judged nothing"
has "$OUT" "  N-SU6: INCONCLUSIVE (nothing judged by this path) — PARTIAL: 10 chat(s) not reached (N-SU2); 6 chat(s) not read: this run's limit of 10 uCRM requests was reached" "S28: N-SU6's owner line marked"
check "$(grep -m1 '^  sales:   ' <<< "$OUT")" "  sales:   existing: 2 · former: 1 · lead: 1" "S28: the four sales chats reached, judged (the whole line)"
has "$OUT" "  PARTIAL — 11 chat(s) N-SU2 did not reach (a look-up that failed, a record not read, or this run's limits): not judged" "S28: N-SU3 names the chats N-SU2 did not reach"
has "$OUT" "  N-SU3: by chat, on sales and support existing: 3 · former: 1 · lead: 1 — PARTIAL (12 chat(s) not judged)" "S28: N-SU3's owner line marked"
has "$OUT" "  PARTIAL — the counts above cover the chats judged only: 12 chat(s) were not judged (N-SU2, N-SU3)" "S28: N-SU4 marked"
has "$OUT" "  PARTIAL — support's service lines cover the chats judged only: 3 support chat(s) were not judged (N-SU2, N-SU3)" "S28: N-SU5 marked"
check "$RC" 3 "S28: exit 3"

scen S29 "an index id too long for the allowed paths" 4
build bigid; run_wrap "$WRAP"; build
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client: 12 · one client, its record not read: 1 · several clients: 1 · no client: 2" "S29: not judged"
has "$OUT" ", 1 refused (refused must be 0)" "S29: the request refused"
has "$OUT" "  PARTIAL — a request was refused by this reader: the plugin asked for something this reader does not allow" "S29: PARTIAL"
check "$RC" 3 "S29: exit 3"

scen S31 "every services answer malformed" 4
build svc-bad; run_wrap "$WRAP"; build
has "$OUT" "  sales:   unknown: 9" "S31: every standing unknown"
has "$OUT" '  INCONCLUSIVE — no client'"'"'s services could be read on sales or support: every standing there is "unknown", which says nothing about Part U' "S31: INCONCLUSIVE"
hasnt "$OUT" "  of them: 0 paying client(s) (a live service) no longer called" "S31: N-SU4 prints no 0 over standings that are all unknown"
check "$RC" 3 "S31: exit 3"

scen S32 "support's clients read, holding no service: an answer, not a gap" 2
build support-empty; run_wrap "$WRAP"; build
has "$OUT" "  no service line either way: the 2 support chat(s) whose services were read hold no service in uCRM (2 support chat(s) judged)" "S32: said so"
check "$RC" 0 "S32: exit 0"

scen S33 "a PHP warning: counted, never its text" 4
mkcopy S33 php "head('N-SU1 — the switches, as the installed code reads them');" "head('N-SU1 — the switches, as the installed code reads them'); trigger_error('PLANT_WARNTEXT', E_USER_WARNING);" && run_wrap "$W"
has "$OUT" "  (a PHP notice or warning at line " "S33: counted"
has "$OUT" ", 1 PHP notice(s) — send the log ==" "S33: in the last line"
check "$RC" 3 "S33: exit 3"
privacy "$OUT" "S33"

scen S34 "the copy's folder 700 and the copy 600 under the container's umask 022" 1
mkcopy S34 php "                @chmod(\$copy, 0600);" "                @chmod(\$copy, 0600); line('  PROBE ' . decoct(fileperms(\$copyDir) & 0777) . ' ' . decoct(fileperms(\$copy) & 0777));" && run_wrap "$W"
has "$OUT" "  PROBE 700 600" "S34: the modes"

scen S35 "uCRM fails only the phone filter; its search finds the client" 3
build phone-fail; run_wrap "$WRAP"
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client: 11 · several clients: 1 · look-up failed: 3" "S35: a failed filter is a failed look-up, whatever the search found"
has "$OUT" "  PARTIAL — 3 look-up(s) failed (uCRM gave no answer to the number search, or the number is too short to look up): those chats are not judged" "S35: PARTIAL"
check "$RC" 3 "S35: exit 3"

scen S36 "a record answered 200 with an HTML page" 5
build html; run_wrap "$WRAP"
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client: 11 · one client, its record not read: 1 · several clients: 1 · no client: 2" "S36: not judged"
has "$OUT" "  PARTIAL — 1 client(s) whose uCRM record could not be read: those chats are not judged" "S36: PARTIAL"
has "$OUT" ", 1 failed (no connection, an error other than 404, or a 2xx that is not JSON)" "S36: counted as a failure"
has "$OUT" "  failed, client records: a 2xx that is not JSON: 1" "S36: its kind"
check "$RC" 3 "S36: exit 3"

scen S37 "a client uCRM no longer has (404): judged, as the worker does" 5
build gone; run_wrap "$WRAP"
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client: 13 · several clients: 1 · no client: 2" "S37: judged"
has "$OUT" "  of the clients: 1 that uCRM no longer has (404): judged from the client index row, as the worker does" "S37: named"
has "$OUT" "  sales:   existing: 4 · former: 1 · lead: 2 · registered: 1 · unknown: 2" "S37: unknown, its services 404"
has "$OUT" ", 2 not found (404)" "S37: the record and the services, each 404"
check "$RC" 0 "S37: exit 0 (an answer, not a failure)"

scen S38 "every support client's services answer malformed" 3
build support-bad; run_wrap "$WRAP"; build
has "$OUT" "  support: unknown: 3" "S38: every support standing unknown"
has "$OUT" "  INCONCLUSIVE — 3 support chat(s) judged, and with Part U not one service line was read: nothing to show for it (not 0)" "S38: never 0 for the column read from nothing"
check "$RC" 3 "S38: exit 3"

scen S39 "a record answered with a JSON object that has no id" 5
build noid; run_wrap "$WRAP"; build
has "$OUT" "  PARTIAL — 1 chat(s) whose client carried no id: not judged" "S39: never dropped silently"
has "$OUT" "$WHO" "S39: found, as the plugin finds it"
has "$OUT" "  PARTIAL — N-SU6 covers the chats read only: 1 chat(s) not reached (N-SU2)" "S39: N-SU6 marked too"
has "$OUT" "== done: 3 reading(s) NOT READ, PARTIAL or INCONCLUSIVE (N-SU3, N-SU4, N-SU6) — send the log ==" "S39: the readings affected, named"
check "$RC" 3 "S39: exit 3"

TWINWHO="  who each number is (DishNetTools::identifyCustomerByPhone): one client: 11 · one client, its record not read: 1 · several clients: 1 · look-up failed: 3"
scen S40 "an index client sharing its last nine digits with a number whose search failed" 2
build fails twin; run_wrap "$WRAP"; build
has "$OUT" "$TWINWHO" "S40: the twin judged from the index, the failure counted once"
check "$RC" 3 "S40: exit 3"

scen S41 "an error in the look-up loop (a probe copy)" 8
mkcopy S41 php '        $numbersRead++;' "        \$numbersRead++; if (\$numbersRead === 3) throw new RuntimeException('PLANT_LOOPTHROW');" && run_wrap "$W"
has "$OUT" "  numbers read: 2 of 15 (the most recent first) — not read: 13 number(s), 14 chat(s)" "S41: N-SU2's summary kept, the rest named"
has "$OUT" "  PARTIAL — the look-ups stopped on an error in the code (RuntimeException at line " "S41: said, its text not printed"
has "$OUT" "  PARTIAL — the reading above stopped part-way: only the chats judged before it stopped are counted" "S41: N-SU3 marked"
has "$OUT" "— PARTIAL: the reading stopped part-way, so these are the least it can be" "S41: N-SU4's counts marked"
has "$OUT" "(N-SU2, N-SU3, N-SU4, N-SU5, N-SU6)" "S41: every reading it touched named"
has "$OUT" "  PARTIAL — N-SU6 covers the chats read only: the reading stopped part-way; 13 chat(s) not reached (N-SU2)" "S41: N-SU6's count of the chats lost"
check "$RC" 3 "S41: exit 3"
privacy "$OUT" "S41"

scen S42 "an error judging one chat (a probe copy)" 5
mkcopy S42 php "    \$cid = (int)(\$cust['id'] ?? 0);" "    \$cid = (int)(\$cust['id'] ?? 0); static \$nj = 0; if (++\$nj === 6) throw new RuntimeException('PLANT_JUDGETHROW');" && run_wrap "$W"
has "$OUT" "  PARTIAL — 1 chat(s) could not be judged: the plugin's code stopped on them (RuntimeException at line " "S42: counted, its text not printed"
has "$OUT" "$WHO" "S42: the run went on: every number looked up"
has "$OUT" "  numbers read: 15 of 15 (the most recent first)" "S42: and read"
check "$RC" 3 "S42: exit 3"
privacy "$OUT" "S42"

BACKSTOP=("    if ((\$kinds['look-up failed'] ?? 0) > 0) partly(" "    if (false) partly(" "    if ((\$kinds['one client, its record not read'] ?? 0) > 0) partly(" "    if (false) partly(" "    if (\$svcNotRead > 0) { \$n3State = 'partial'; partly(" "    if (false) { \$n3State = 'partial'; partly(" "    if (\$n2lost > 0) { \$n3State = 'partial'; partly(" "    if (false) { \$n3State = 'partial'; partly(" "    if (\$mark !== '') partly('the counts above cover the chats judged only'" "    if (false) partly('the counts above cover the chats judged only'" "    if (\$parts !== []) partly('N-SU6 covers the chats read only: '" "    if (false) partly('N-SU6 covers the chats read only: '")
scen S43 "the backstop: a failed request no reading accounts for (a probe copy)" 2
build fails; mkcopy S43 php "${BACKSTOP[@]}" && run_wrap "$W"; build
has "$OUT" "  PARTIAL — 9 uCRM request(s) failed that no reading above accounts for" "S43: the backstop speaks"
check "$RC" 3 "S43: exit 3"

SMIX='  without Part U: 0 as words, 1 as "status N", 0 another way · with it: 0 as words, 0 as "status N", 0 another way (3 support chat(s)) (1 support chat(s) whose services answer the strict read refused: unknown)'
scen S44 "support: two clients read with no service, one unknown" 2
build support-mixed; run_wrap "$WRAP"; build
has "$OUT" "$SMIX" "S44: the without → with difference shown, the unknown named"
check "$RC" 0 "S44: exit 0"

S45SAYS='  EVERY services read the installed code made (11, each a different client) was answered the same way, HTTP 405, and none answered: it reads no client'"'"'s services on this uCRM.'
S45TODAY='  support'"'"'s service lines: today 0 as words, 0 as "status N", 0 another way · the read fixed, Part U off: 0, 4, 0 · with Part U 2 as words, 1 as "status N", 0 another way (4 support chat(s); 1 of them whose answer the strict read refused: unknown)'
S45PAY='  of them: 5 paying client(s) (a service at code 1 or 3, as the worker decides it) on sales told today they are "a sign-up in progress"; with the read fixed, all 5 given service mode instead, with Part U off and on alike'
S45EX='  sales, were Part U switched on with the read as it is: 4 sales chat(s) told they are an existing customer though by the services list they hold no live service (former: 1 · lead: 2 · registered: 1)'
S45MOVE='      sign-up in progress → service mode → service mode: 5'
ASKED11='  clients asked: 11 — no usable answer: 0 (of them: not a list 0 · a row with no integer clientId 0 · a row naming another client 0) · held a service for the client asked: 8 · a full page of 100 rows (perhaps cut): 0'
scen S45 "every clients/{id}/services GET answered 405, as a POST-only route would" 18
build svc405; run_wrap "$WRAP"; build
has "$OUT" "$S45SAYS" "S45: said plainly"
has "$OUT" "  failed, services by clients/{id}/services: HTTP 405: 11" "S45: each failure's kind, never its text"
has "$OUT" '  uCRM failures: services by clients/{id}/services — HTTP 405: 11' "S45: for the owner"
has "$OUT" "$ASKED11" "S45: the services list, its answers and its control"
has "$OUT" "  by this path, sales:   existing: 4 · former: 1 · lead: 2 · registered: 1 · unknown: 1" "S45: N-SU6 still reads, by the services list"
has "$OUT" "$S45TODAY" "S45: today the assistant gets no service line; with the list, it would"
has "$OUT" "$S45PAY" "S45: paying clients told today they are a sign-up in progress, and what the fix alone changes"
has "$OUT" "$S45MOVE" "S45: the posture, today → the read fixed → with Part U"
has "$OUT" '  N-SU6: 5 paying client(s) on sales told today they are a sign-up in progress; with the services read as the rest of the plugin reads them, all 5 given service mode instead, with Part U off and on alike' "S45: for the owner"
has "$OUT" '  N-SU3: every services read made (11) answered HTTP 405: the installed code reads no client'"'"'s services here; today every identified client on sales is told their service is a sign-up in progress, paying or not; with Part U on, every client on sales and support would be "unknown" — service mode, leads and former customers included' "S45: the every line, for the owner"
has "$OUT" 'which the plugin answers in service mode: leads, registered clients and former customers told they are existing customers. Today, every identified client on sales is told their service is "none active yet — sign-up in progress", paying or not (getCustomerServices turns a failure into an empty list)' "S45: the every line: what Part U on would do, and what is told today"
has "$OUT" "$S45EX" "S45: the sales chats Part U on would tell they are existing customers, by standing"
has "$OUT" "  N-SU6: were Part U switched on with the read as it is, 4 sales chat(s) told they are an existing customer though by the services list they hold no live service (former: 1 · lead: 2 · registered: 1)" "S45: the same, for the owner"
has "$OUT" "  N-SU3: by chat, on sales and support none; accounts 1 (unknown, always) — INCONCLUSIVE (no chat on sales or support judged) — PARTIAL (13 chat(s) not judged)" "S45: N-SU3 INCONCLUSIVE when no chat on sales or support is judged, never a bare count"
has "$OUT" "  N-SU5: no support chat judged — not counted (not 0) — INCONCLUSIVE — PARTIAL: 4 support chat(s) not judged" "S45: N-SU5 for the owner, never silent"
hasnt "$OUT" "  where the installed path answered too" "S45: nothing compared where the installed path never answered"
check "$RC" 3 "S45: exit 3"
privacy "$OUT" "S45"

scen S46 "the services list ignoring clientId" 6
build unfiltered; run_wrap "$WRAP"; build
has "$OUT" "  INCONCLUSIVE — 11 answer(s) held a row naming another client: uCRM is taken not to filter by client here, and no standing is shown" "S46: never another client's services"
has "$OUT" "  clients asked: 11 — no usable answer: 11 (of them: not a list 0 · a row with no integer clientId 0 · a row naming another client 11) · held a service for the client asked: 0" "S46: counted by kind"
hasnt "$OUT" "  by this path, " "S46: no standing shown"
has "$OUT" "  N-SU6: INCONCLUSIVE (uCRM did not filter the services list by client)" "S46: for the owner"
hasnt "$OUT" "whose services list uCRM did not give" "S46: a refused answer is not a failed one"
check "$RC" 3 "S46: exit 3"

scen S47 "the services list failing" 7
build coll-fail; run_wrap "$WRAP"; build
has "$OUT" "  INCONCLUSIVE — no chat was judged by this path: nothing to show (not 0)" "S47: never 0 over nothing read"
has "$OUT" "  PARTIAL — N-SU6 covers the chats read only: 13 chat(s) whose services list uCRM did not give" "S47: the failures accounted for"
has "$OUT" "  N-SU6: INCONCLUSIVE (nothing judged by this path) — PARTIAL: 13 chat(s) whose services list uCRM did not give" "S47: for the owner, with what was not read"
has "$OUT" "  clients asked: 11 — no usable answer: 11 (of them: not a list 0 · a row with no integer clientId 0 · a row naming another client 0) · held a service for the client asked: 0" "S47: counted"
has "$OUT" "  failed, services by clients/services?clientId=: HTTP 500: 11" "S47: the failures, by kind"
hasnt "$OUT" "that no reading above accounts for" "S47: no failure left unaccounted"
check "$RC" 3 "S47: exit 3"

scen S48 "every services read fails 405 but one client's answers" 4
build svc405some; run_wrap "$WRAP"; build
hasnt "$OUT" "EVERY services read" "S48: one client answering: not every read"
hasnt "$OUT" "N-SU3: every services read" "S48: nor for the owner"
has "$OUT" "  failed, services by clients/{id}/services: HTTP 405: 10" "S48: the failures counted"
check "$RC" 3 "S48: exit 3"

scen S49 "services reads failing two ways" 3
build svc405mix; run_wrap "$WRAP"; build
hasnt "$OUT" "EVERY services read" "S49: two kinds: not one answer"
hasnt "$OUT" "N-SU3: every services read" "S49: nor for the owner"
has "$OUT" "  failed, services by clients/{id}/services: HTTP 405: 10 · HTTP 500: 1" "S49: both kinds counted"

S50TODAY='  support'"'"'s service lines: today 0 as words, 0 as "status N", 4 another way · the read fixed, Part U off: 0, 4, 0'
scen S50 "every services read answered 200 with an HTML page" 5
build svc-html; run_wrap "$WRAP"; build
has "$OUT" "  failed, services by clients/{id}/services: a 2xx that is not JSON: 11" "S50: its kind"
hasnt "$OUT" "EVERY services read" "S50: said only of one 4xx code"
hasnt "$OUT" "N-SU3: every services read" "S50: nor for the owner"
hasnt "$OUT" "$S50TODAY" "S50: a 2xx that is not JSON may be this run's own: never read as today's answer"
has "$OUT" "  INCONCLUSIVE — what the assistant is told today is not known for any chat read: each installed read failed in this run, and N-SU3 did not find every such read failing alike (one 4xx code, 5 reads or more), so the counts that rest on it are not counted (not 0)" "S50: today not known: not counted, never 0"

scen S51 "too few services reads to say every one fails" 3
build svc405; run_wrap "$WRAP" --numbers 3; build
hasnt "$OUT" "EVERY services read" "S51: fewer than five reads"
hasnt "$OUT" "N-SU3: every services read" "S51: nor for the owner"
has "$OUT" "  failed, services by clients/{id}/services: HTTP 405: 3" "S51: the reads made"

scen S52 "the services list empty for every client: no control" 3
build coll-empty; run_wrap "$WRAP"; build
has "$OUT" "  INCONCLUSIVE — no answer by this path held a service for the client asked: that the list is filtered by client is unproven, and nothing is shown (not 0)" "S52: never 0 paying clients over a list that names none"
has "$OUT" "  N-SU6: INCONCLUSIVE (the services list gave no client a service: unproven)" "S52: for the owner"
hasnt "$OUT" "  by this path, " "S52: no standing shown"

COLLSHAPE="  N-SU6: INCONCLUSIVE (the services list answered in a shape this reader cannot check)"
scen S53 "the services list answering an object, rows without clientId, clientId as a string, rows keyed by id" 16
build coll-obj; run_wrap "$WRAP"; build
has "$OUT" "  INCONCLUSIVE — 11 answer(s) were not a list of rows each carrying an integer clientId: whether uCRM filters by client cannot be checked, and no standing is shown" "S53: an object"
has "$OUT" "$COLLSHAPE" "S53: an object, for the owner: never 'did not filter'"
hasnt "$OUT" "did not filter" "S53: an object: no claim about the filter"
has "$OUT" "(of them: not a list 11 · a row with no integer clientId 0 · a row naming another client 0)" "S53: an object, counted as not a list"
hasnt "$OUT" "whose services list uCRM did not give" "S53: an object: not a failed answer"
build coll-noclient; run_wrap "$WRAP"; build
has "$OUT" "  INCONCLUSIVE — 8 answer(s) were not a list of rows each carrying an integer clientId" "S53: no clientId"
has "$OUT" "$COLLSHAPE" "S53: no clientId, for the owner"
has "$OUT" "(of them: not a list 0 · a row with no integer clientId 8 · a row naming another client 0)" "S53: no clientId, counted by kind"
hasnt "$OUT" "whose services list uCRM did not give" "S53: no clientId: not a failed answer"
build coll-strid; run_wrap "$WRAP"; build
has "$OUT" "  INCONCLUSIVE — 8 answer(s) were not a list of rows each carrying an integer clientId" "S53: clientId a string"
has "$OUT" "$COLLSHAPE" "S53: clientId a string, for the owner"
has "$OUT" "(of them: not a list 0 · a row with no integer clientId 8 · a row naming another client 0)" "S53: clientId a string, counted by kind"
hasnt "$OUT" "whose services list uCRM did not give" "S53: clientId a string: not a failed answer"
build coll-keyed; run_wrap "$WRAP"; build
has "$OUT" "  clients asked: 11 — no usable answer: 8 (of them: not a list 8 · a row with no integer clientId 0 · a row naming another client 0) · held a service for the client asked: 0" "S53: rows keyed by id: not a list, though each row is well formed"
has "$OUT" "$COLLSHAPE" "S53: rows keyed by id, for the owner"
hasnt "$OUT" "whose services list uCRM did not give" "S53: rows keyed by id: not a failed answer"

scen S54 "the services list leaving out one row" 4
build coll-differ; run_wrap "$WRAP"; build
has "$OUT" "  where the installed path answered too, the services named and their codes: the same for 6 client(s), different for 1" "S54: the two paths compared, a difference found"
has "$OUT" "  PARTIAL — N-SU6 covers the chats read only: 1 client(s) whose two reads named different services or codes" "S54: marked"
has "$OUT" "  N-SU6: 0 paying client(s) on sales told today they are a sign-up in progress — PARTIAL: 1 client(s) whose two reads named different services or codes, so these may be off either way" "S54: the counts may be off either way"
check "$RC" 3 "S54: exit 3"

scen S55 "a full page of 100 rows" 6
build bigpage; run_wrap "$WRAP"; build
has "$OUT" "· a full page of 100 rows (perhaps cut): 1" "S55: counted"
has "$OUT" "  PARTIAL — N-SU6 covers the chats read only: 1 client(s) whose page of 100 rows may be cut" "S55: marked"
has "$OUT" '  of them: 0 paying client(s) (a service at code 1 or 3, as the worker decides it) on sales told today they are "a sign-up in progress" — PARTIAL: 1 client(s) whose page of 100 rows may be cut, so these may be off either way' "S55: the count marked"
has "$OUT" "  N-SU6: 0 paying client(s) on sales told today they are a sign-up in progress — PARTIAL: 1 client(s) whose page of 100 rows may be cut, so these may be off either way" "S55: for the owner, marked"
has "$OUT" "the services named and their codes: the same for 7 client(s), different for 0" "S55: both reads carry the page: only the page is in question"
check "$RC" 3 "S55: exit 3"

scen S56 "one client's services list failing" 5
build coll-one500; run_wrap "$WRAP"; build
has "$OUT" "  PARTIAL — N-SU6 covers the chats read only: 2 chat(s) whose services list uCRM did not give" "S56: marked by name (6001's sales and support chats)"
has "$OUT" '  of them: 0 paying client(s) (a service at code 1 or 3, as the worker decides it) on sales told today they are "a sign-up in progress" — PARTIAL: 2 chat(s) whose services list uCRM did not give, so these are the least it can be' "S56: the count marked"
has "$OUT" "1 former customer(s) welcomed back instead of what they are told today — PARTIAL: 2 chat(s) whose services list uCRM did not give, so these are the least it can be" "S56: the second owner line marked"
has "$OUT" "  failed, services by clients/services?clientId=: HTTP 500: 1" "S56: its kind"
check "$RC" 3 "S56: exit 3"

scen S57 "no sales chat read (every sales line paused)" 7
build sales-paused; run_wrap "$WRAP"; build
has "$OUT" "  of them: no sales chat was read by this path: not counted (not 0)" "S57: never 0 over no sales chat"
has "$OUT" "  N-SU6: no sales chat read by this path (not counted)" "S57: for the owner"
has "$OUT" "former customers on sales welcomed back: not counted (not 0)" "S57: the sales count of the second line too"
has "$OUT" "  N-SU6: and were Part U on, reading that way: by chat existing: 2 · other: 1 · unknown: 1; 1 paying client(s) (a live service, by the strict read) no longer called a prospect (not among them: 1 chat(s) the strict read refused); former customers on sales not counted — INCONCLUSIVE (no sales chat read by this path)" "S57: N-SU6's second owner line"
has "$OUT" "  N-SU4: 5 chat(s) judged; 1 paying client(s) no longer called a prospect (not among them: 1 chat(s) the strict read refused); former customers welcomed back not counted — INCONCLUSIVE: no sales chat was judged" "S57: N-SU4 counts no welcome back over no sales chat"
has "$OUT" "  N-SU6: were Part U switched on with the read as it is, no sales chat read by this path (not counted) — INCONCLUSIVE" "S57: N-SU6's second owner line: not counted"
check "$RC" 3 "S57: exit 3"

scen S58 "every answer by the services list refused by the strict read" 4
build svc405 svc-bad; run_wrap "$WRAP"; build
has "$OUT" "  INCONCLUSIVE — every answer by this path was refused by the strict read: every standing is unknown, so the F-D and welcome-back counts are not counted (not 0)" "S58: said"
has "$OUT" "  and: paying clients called \"Prospect, not yet a customer\": not counted (not 0); former customers on sales welcomed back: not counted (not 0)" "S58: never 0"
has "$OUT" "the counts not counted — INCONCLUSIVE (every standing unknown)" "S58: for the owner"
has "$OUT" "  of them: 9 paying client(s) (a service at code 1 or 3, as the worker decides it)" "S58: the payers, as the worker decides it, still counted"

scen S59 "every support answer by the services list refused by the strict read" 2
build svc405 support-bad; run_wrap "$WRAP"; build
has "$OUT" "with Part U: not counted (not 0), not one support answer was read by the strict read (3 support chat(s))" "S59: never 0 for the column read from nothing"
has "$OUT" "  INCONCLUSIVE — support's service lines with Part U: not one support chat's answer was read by the strict read: nothing to show for it (not 0)" "S59: marked"

scen S60 "the request limit reached inside N-SU6 (a probe copy, 30 requests)" 4
mkcopy S60 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 30;' && run_wrap "$W"
has "$OUT" "chat(s) not read: this run's limit of 30 uCRM requests was reached" "S60: the chats N-SU6 did not reach, named"
has "$OUT" '  of them: 0 paying client(s) (a service at code 1 or 3, as the worker decides it) on sales told today they are "a sign-up in progress" — PARTIAL: 10 chat(s) not read: this run'"'"'s limit of 30 uCRM requests was reached, so these are the least it can be' "S60: the count marked"
has "$OUT" "  N-SU6: 0 paying client(s) on sales told today they are a sign-up in progress — PARTIAL: 10 chat(s) not read: this run's limit of 30 uCRM requests was reached, so these are the least it can be" "S60: for the owner, marked"
check "$RC" 3 "S60: exit 3"
S60COPY=(php 'const MAX_GETS = 3000;' 'const MAX_GETS = 30;')

scen S61 "an error inside N-SU6 (a probe copy)" 3
N6THROW=("            \$s6 = \$t6->liveServices(\$cid, false);" "            static \$n6 = 0; if (++\$n6 === 2) throw new RuntimeException('PLANT_N6THROW'); \$s6 = \$t6->liveServices(\$cid, false);")
mkcopy S61 php "${N6THROW[@]}" && run_wrap "$W"
has "$OUT" "1 chat(s) the plugin's code stopped on (RuntimeException at line " "S61: counted, its text not printed"
check "$RC" 3 "S61: exit 3"
privacy "$OUT" "S61"

scen S62 "the controls failing (a probe copy)" 6
NOCTRL=('    $controlsOk = $bad === [];' '    $controlsOk = false;')
mkcopy S62 php "${NOCTRL[@]}" && run_wrap "$W"
has "$OUT" "  N-SU6: INCONCLUSIVE (the controls)" "S62: N-SU6 shows nothing"
has "$OUT" "  N-SU4: INCONCLUSIVE (the controls)" "S62: N-SU4 shows nothing"
has "$OUT" "  N-SU5: INCONCLUSIVE (the controls)" "S62: N-SU5 shows nothing"
has "$OUT" "== done: 3 reading(s) NOT READ, PARTIAL or INCONCLUSIVE (N-SU4, N-SU5, N-SU6) — send the log ==" "S62: the readings named"
check "$RC" 3 "S62: exit 3"
privacy "$OUT" "S62"

scen S63 "every services read answered 500" 7
build svc500; run_wrap "$WRAP"; build
hasnt "$OUT" "EVERY services read" "S63: a 500 is not one 4xx code: never 'every'"
hasnt "$OUT" "N-SU3: every services read" "S63: nor for the owner"
has "$OUT" "  failed, services by clients/{id}/services: HTTP 500: 11" "S63: counted by kind"
has "$OUT" "  INCONCLUSIVE — what the assistant is told today is not known for any chat read" "S63: a 500 may be this run's own: today not known"
has "$OUT" "  N-SU6: were Part U switched on with the read as it is, sales chats told they are an existing customer not counted — INCONCLUSIVE (what they are told today is not known) — PARTIAL: 13 chat(s) whose installed read failed in this run, not every such read alike (N-SU3): left out of what they are told today" "S63: for the owner, never 0"
hasnt "$OUT" "least it can be" "S63: nothing counted, so no count is a least"
hasnt "$OUT" "(not among them" "S63: nothing counted, so nothing is left out of a count"

scen S64 "four services reads and five: the every line's floor (EVERY_MIN)" 2
build svc405
run_wrap "$WRAP" --numbers 4; hasnt "$OUT" "EVERY services read" "S64: four reads: not said"
run_wrap "$WRAP" --numbers 5; has "$OUT" "  EVERY services read the installed code made (5, each a different client)" "S64: five reads: said"
build

scen S65 "Part U on, every clients/{id}/services GET answered 405" 7
build u-on svc405; run_wrap "$WRAP"; build
has "$OUT" 'none answered: it reads no client'"'"'s services on this uCRM. Part U reads ON: every identified client on sales and support is "unknown" today, which the plugin answers in service mode: leads, registered clients and former customers told they are existing customers' "S65: said as it is now"
has "$OUT" '  N-SU3: every services read made (11) answered HTTP 405: the installed code reads no client'"'"'s services here; Part U reads ON: every client on sales and support is "unknown" today — service mode, leads and former customers included' "S65: for the owner"
has "$OUT" "  N-SU6: today (Part U reads ON), 4 sales chat(s) told they are an existing customer though by the services list they hold no live service (former: 1 · lead: 2 · registered: 1)" "S65: the leads and the former customer told today they are existing customers, counted"
has "$OUT" "1 former customer(s) welcomed back instead of what they are told today (Part U reads ON)" "S65: the former customer welcomed back with the read fixed"
has "$OUT" "      service mode → sign-up in progress → sign-up in progress: 3" "S65: today, unknown is service mode (BrainContext): the leads and the registered told they are customers"
has "$OUT" "  N-SU6: 0 paying client(s) on sales told today (Part U reads ON) they are a sign-up in progress" "S65: no payer told a sign-up today"
check "$RC" 3 "S65: exit 3"

scen S66 "Part E on, with failures: both marks" 3
build fails e-on; run_wrap "$WRAP"; build
has "$OUT" "  N-SU4: 11 chat(s) judged; 2 paying client(s) no longer called a prospect (not among them: 2 chat(s) the strict read refused); 1 former customer(s) welcomed back instead of a sign-up in progress — INCONCLUSIVE: Part E reads ON — PARTIAL: 5 chat(s) not judged (N-SU2, N-SU3), so these are the least it can be" "S66: N-SU4 carries both"
has "$OUT" "  N-SU6: 0 paying client(s) on sales told today they are a sign-up in progress — PARTIAL: 4 chat(s) not reached (N-SU2); 1 chat(s) whose services list uCRM did not give, so these are the least it can be — INCONCLUSIVE: Part E reads ON: it answers existing customers itself" "S66: N-SU6 carries both"
check "$RC" 3 "S66: exit 3"

scen S67 "every sales client's answer refused by the strict read" 7
build sales-bad; run_wrap "$WRAP"; build
has "$OUT" '  of them: 1 paying client(s) (a live service) no longer called "Prospect, not yet a customer" on sales or support (F-D) (not among them: 11 chat(s) whose services answer the strict read refused, "unknown" with Part U); former customers on sales welcomed back: not counted (not 0), no sales chat'"'"'s services answer was taken by the strict read' "S67: N-SU4: F-D on support counted, the welcome back not"
has "$OUT" "  N-SU4: 14 chat(s) judged; 1 paying client(s) no longer called a prospect (not among them: 11 chat(s) the strict read refused); former customers welcomed back not counted — INCONCLUSIVE: no sales chat's services answer was taken by the strict read" "S67: N-SU4 for the owner"
has "$OUT" "  INCONCLUSIVE — no sales chat's answer by this path was read by the strict read: the welcome-back count is not counted (not 0)" "S67: N-SU6 says so"
has "$OUT" "former customers on sales not counted — INCONCLUSIVE (no sales answer read by the strict read)" "S67: N-SU6 for the owner"
hasnt "$OUT" "former customer(s) on sales" "S67: no welcome-back count printed, 0 or other"
has "$OUT" "  sales:   unknown: 9" "S67: every sales standing unknown"
check "$RC" 3 "S67: exit 3"

scen S68 "an error building one sales chat's prompt (probe copies)" 4
P1THROW=('    $a = readPrompt($brain->promptPreview(contextFor($role, $cid, $cust, $strict, true, $standing)), $statusTexts);' "    static \$na = 0; if (\$role === 'sales' && ++\$na === 2) throw new RuntimeException('PLANT_PROMPTTHROW'); \$a = readPrompt(\$brain->promptPreview(contextFor(\$role, \$cid, \$cust, \$strict, true, \$standing)), \$statusTexts);")
mkcopy S68a php "${P1THROW[@]}" && run_wrap "$W"
has "$OUT" "  PARTIAL — 1 chat(s) could not be judged: the plugin's code stopped on them (RuntimeException at line " "S68: N-SU3: counted, its text not printed"
check "$(sumof '  sales:   ')" 8 "S68: N-SU3: the chat it stopped on in no standing (8 of 9 sales chats)"
P2THROW=('            $a = readPrompt($brain->promptPreview(contextFor($role, $cid, $cust, $s6, true, $standing)), $statusTexts);' "            static \$n6a = 0; if (\$role === 'sales' && ++\$n6a === 2) throw new RuntimeException('PLANT_N6PROMPT'); \$a = readPrompt(\$brain->promptPreview(contextFor(\$role, \$cid, \$cust, \$s6, true, \$standing)), \$statusTexts);")
mkcopy S68b php "${P2THROW[@]}" && run_wrap "$W"
has "$OUT" "  PARTIAL — N-SU6 covers the chats read only: 1 chat(s) the plugin's code stopped on (RuntimeException at line " "S68: N-SU6: counted, its text not printed"
check "$(sumof '  by this path, sales:')" 8 "S68: N-SU6: the chat it stopped on in no standing (8 of 9 sales chats)"

scen S69 "the two reads naming the same service with another code" 4
build coll-status; run_wrap "$WRAP"; build
has "$OUT" "  where the installed path answered too, the services named and their codes: the same for 6 client(s), different for 1" "S69: a code that differs is a difference"
has "$OUT" "  PARTIAL — N-SU6 covers the chats read only: 1 client(s) whose two reads named different services or codes" "S69: marked"
has "$OUT" "  N-SU6: 0 paying client(s) on sales told today they are a sign-up in progress — PARTIAL: 1 client(s) whose two reads named different services or codes, so these may be off either way" "S69: for the owner, either way"
check "$RC" 3 "S69: exit 3"

scen S70 "no support chat read (every support line paused)" 4
build support-paused; run_wrap "$WRAP"; build
has "$OUT" "  INCONCLUSIVE — no support chat with one identified client was judged: nothing to show (not 0)" "S70: N-SU5 says so"
has "$OUT" "  N-SU5: no support chat judged — not counted (not 0) — INCONCLUSIVE" "S70: for the owner"
has "$OUT" "== done: 1 reading(s) NOT READ, PARTIAL or INCONCLUSIVE (N-SU5) — send the log ==" "S70: named"
check "$RC" 3 "S70: exit 3"

S71NOTSALES='  INCONCLUSIVE — what a sales chat is told today is not known for any of them (each installed read failed in this run, and N-SU3 did not find every such read failing alike): the sales counts are not counted (not 0)'
scen S71 "every sales client's installed read failing 500" 5
build sales500; run_wrap "$WRAP"; build
has "$OUT" "$S71NOTSALES" "S71: said"
check "$(grep -m1 '^  of them: paying clients on sales' <<< "$OUT")" '  of them: paying clients on sales told "a sign-up in progress" today: not counted (not 0), what they are told today is not known — PARTIAL: 11 chat(s) whose installed read failed in this run, not every such read alike (N-SU3): left out of what they are told today' "S71: the payers not counted, and no least (the whole line)"
check "$(grep -m1 '^  N-SU6: were Part U' <<< "$OUT")" '  N-SU6: were Part U switched on with the read as it is, sales chats told they are an existing customer not counted — INCONCLUSIVE (what they are told today is not known) — PARTIAL: 11 chat(s) whose installed read failed in this run, not every such read alike (N-SU3): left out of what they are told today' "S71: for the owner (the whole line)"
hasnt "$OUT" "  of them: 0 paying client(s) (a service at code 1 or 3" "S71: never 0"
check "$RC" 3 "S71: exit 3"

S72NOBACK='  INCONCLUSIVE — no sales chat whose answer the strict read took has a known "today": the welcome-back count is not counted (not 0)'
scen S72 "every sales client's installed read failing 500 but one whose answer the strict read refuses" 4
build sales500but8; run_wrap "$WRAP"; build
has "$OUT" "$S72NOBACK" "S72: said"
has "$OUT" "former customers on sales not counted — INCONCLUSIVE (what they are told today is not known)" "S72: for the owner"
hasnt "$OUT" "0 former customer(s) on sales welcomed back" "S72: never 0"
check "$RC" 3 "S72: exit 3"

# ── S17–S24: the wrapper ────────────────────────────────────────────────────────────────────────────────────────────
scen S17 "the data directory: <plugin>/data refused, pluginDataDir used, none found refused" 8
mkdir -p "$P/data"; cp "$D/plugin.sqlite3" "$P/data/plugin.sqlite3"; chown -R 1000:1000 "$P/data"
setmeta "\$u['pluginDataDir'] = '$P/data';"; run_wrap "$WRAP"
check "$RC" 1 "S17: <plugin>/data refused"
has "$OUT" "the plugin's data directory could not be found beside the plugin" "S17: its reason"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S17: the reader never run on the stray store"
mv "$D" "$SB/pdd"; setmeta "\$u['pluginDataDir'] = '$SB/pdd';"; run_wrap "$WRAP"; mv "$SB/pdd" "$D"
check "$RC" 0 "S17: ucrm.json's pluginDataDir used (the folder beside the plugin absent)"
has "$(cat "$SB/docker.log")" "DN_DATA_DIR=$SB/pdd " "S17: the reader given it"
rm -rf "${P:?}/data"; build; mv "$D" "$SB/dmoved"; run_wrap "$WRAP"; mv "$SB/dmoved" "$D"
check "$RC" 1 "S17: no data directory found: refused"
has "$OUT" "the plugin's data directory could not be found beside the plugin" "S17: its reason"
check "$(ls "$SB/logs/"standing-readings-*.log 2>/dev/null | wc -l)" 0 "S17: no log made"

scen S18 "a copy left by an interrupted run" 4
mkdir -p "$SB/ctmp/su-readings-0123456789ab"; : > "$SB/ctmp/su-readings-0123456789ab/book.sqlite3"; chown -R 1000:1000 "$SB/ctmp/su-readings-0123456789ab"
run_wrap "$WRAP"
has "$OUT" "  NOTE: 1 copy folder(s) left by an interrupted earlier run were removed" "S18: swept before"
has "$LOGT" "  NOTE: 1 copy folder(s) left by an interrupted earlier run were removed" "S18: in the log too"
check "$(leftover)" 0 "S18: none left"
check "$RC" 0 "S18: exit 0"

scen S19 "the mask (9 and 10 digits) and the reader's stderr" 6
standin; run_wrap "$W"
has "$OUT" "out <digits> PLANT_STDOUT" "S19: stdout masked"
has "$OUT" "out9 <digits>" "S19: 9 digits masked"
has "$OUT" "err <digits>" "S19: stderr masked"
has "$OUT" "err9 <digits>" "S19: 9 digits on stderr masked"
has "$LOGT" "err9 <digits>" "S19: stderr in the log"
hasnt "$OUT$LOGT" "70000049" "S19: no digits anywhere"

scen S20 "Ctrl-C while a copy exists" 3
trapin "$WRAP"; trap_run
check "$(leftover)" 0 "S20: the trap swept the copy"
hasnt "$TRAPLOG" "== done: stand-in" "S20: the reader was stopped before its end"
has "$TRAPLOG" "TRAPMARK" "S20: the copy existed when the signal came"

scen S21 "the container cannot be asked whether a copy is left" 3
: > "$SB/dockerfail-sh"; run_wrap "$WRAP"; rm -f "$SB/dockerfail-sh"
has "$OUT" "  NOTE: the container's /tmp could not be checked for a copy left by an earlier run" "S21: before"
has "$OUT" "== NOT CLEAN: a copy of the book may remain in the container's $SB/ctmp (it could not be checked) — send the log ==" "S21: after, never taken for nothing left"
check "$RC" 3 "S21: exit 3"

scen S22 "a copy folder the book's owner cannot remove" 3
mkdir -m 755 "$SB/ctmp/su-readings-root00000001"; : > "$SB/ctmp/su-readings-root00000001/book.sqlite3"
run_wrap "$WRAP"; rm -rf "${SB:?}/ctmp/su-readings-root00000001"
has "$OUT" "  NOTE: 1 copy folder(s) left by an earlier run could NOT be removed" "S22: before"
has "$OUT" "== NOT CLEAN: a copy of the book may remain in the container's $SB/ctmp (1 folder(s) could not be removed) — send the log ==" "S22: after"
check "$RC" 3 "S22: exit 3"

scen S23 "a settings file the book's owner cannot read" 3
chown 0:0 "$D/kyc_config.json"; chmod 600 "$D/kyc_config.json"; run_wrap "$WRAP"; build
has "$OUT" "  NOTE: settings file(s) the book's owner cannot read: .dishnet-hybrid-sudan-data/kyc_config.json — every setting below is read without them" "S23: named"
check "$RC" 3 "S23: exit 3 (without the settings, the assistant reads off and Part U's controls do not hold)"
privacy "$OUT" "S23"

scen S24 "a temporary folder too small for a copy" 6
mount -t tmpfs -o size=1m tmpfs "$SB/tinytmp" && chmod 1777 "$SB/tinytmp"
TMPD="$SB/tinytmp"; run_wrap "$WRAP"; TMPD=""
umount "$SB/tinytmp"
has "$OUT" "  the book's copy: NOT MADE — the container's temporary folder has too little space for a copy of the book" "S24: refused, room checked first"
has "$OUT" "  NOT READ — the book was not read" "S24: N-SU2 NOT READ"
check "$RC" 3 "S24: exit 3"
check "$(gets)" 0 "S24: uCRM never asked"
has "$OUT" "  uCRM was not asked" "S24: said, never a time over nothing"
hasnt "$OUT" "answers took" "S24: no time printed"
scen_close

# ── weakened copies of the reader ────────────────────────────────────────────────────────────────────────────────────
scen R "weakened copies of the reader" 136
mkcopy R1 php "    public function post(string \$path, array \$p = []): ?array { \$this->no(); return null; }" "" && run_wrap "$W"
caught R1 "$(yn 'does not hold to GET: ReadOnlyCrm::post')" "the POST refusal dropped"
mkcopy R2 php '$strict = $tools->liveServices($cid, false);' '$strict = $tools->getCustomerServices($cid);' && run_wrap "$W"
caught R2 "$(ny "$STS")" "the lenient read for the standing"
mkcopy R3 php "if (\$role === 'account') { \$strict = null; \$legacy = null; \$standing = 'unknown'; }" "if (false) { }" && run_wrap "$W"
caught R3 "$(ny "$STA")" "accounts given a services read"
mkcopy R4 php "    if (\$withU) \$customer['standing'] = \$standing;" "    if (false) \$customer['standing'] = \$standing;" && run_wrap "$W"
caught R4 "$(ny "$P3")" "the standing never given to the prompt"
mkcopy R5 php "\$standing === 'existing' && \$b['status'] === LEGACY_STATUS[0]) \$fd[\$cid] = true;" "\$standing === 'existing') \$fd[\$cid] = true;" && run_wrap "$W"
caught R5 "$(ny "$FD")" "F-D counting every existing client"
mkcopy R6 php 'if ($i >= $cap) {' 'if ($i > $cap) {' && run_wrap "$W" --numbers 3
caught R6 "$(ny '  numbers read: 3 of 15')" "the cap off by one"
mkcopy R7 php "        if (isset(\$quiet[(string)\$c['channel']])) { bump(\$apart, 'line ' . safeChannel(\$c['channel']) . ' (' . \$quiet[(string)\$c['channel']] . ')'); continue; }" "" && run_wrap "$W"
caught R7 "$(ny "$CHATS")" "lines the assistant does not answer counted"
mkcopy R8 php "WHERE m.direction = 'in' AND m.sent_at >= ?" "WHERE m.direction = 'in' AND (m.sent_at >= ? OR 1)" && run_wrap "$W"
caught R8 "$(ny "$CHATS")" "the period ignored"
mkcopy R9 php "WHERE m.direction = 'in' AND m.sent_at >= ?" "WHERE (m.direction = 'in' OR 1) AND m.sent_at >= ?" && run_wrap "$W"
caught R9 "$(ny "$CHATS")" "messages OUT counted"
mkcopy R10 php 'if (array_key_exists($path, $this->cache)) { $this->memo++; if (isset($this->bad[$path])) $this->touched[$path] = true; return $this->cache[$path]; }' '' && run_wrap "$W"
caught R10 "$(ny "$REQ")" "each path asked again"
mkcopy R11 php "foreach (glob(\$copyDir . '/*') ?: [] as \$f) @unlink(\$f); @rmdir(\$copyDir);" '' && run_wrap "$W"
caught R11 "$(yn 'the reader left 1 copy folder(s)')" "the copy not removed by the reader"
mkcopy R12 php '$eOn = ExistingCustomer::on($config, $data);' '$eOn = !ExistingCustomer::on($config, $data);' && run_wrap "$W"
caught R12 "$(yn 'Part E (existing_customer_enabled): ON')" "Part E read wrongly"
build svc-bad; mkcopy R13 php 'if ($readable > 0 && $svcOdd === $readable)' 'if (false)' && run_wrap "$W"; build
caught R13 "$(ny "INCONCLUSIVE — no client's services could be read on sales or support")" "unknown everywhere taken for a reading"
build short; mkcopy R14 php "if ((\$kinds['look-up failed'] ?? 0) > 0) partly(" "if (false) partly(" && run_wrap "$W"; build
caught R14 "$(ny "PARTIAL — 1 look-up(s) failed")" "a failed look-up not PARTIAL"
mkcopy R15 php "'service mode'                   => 'THIS IS AN EXISTING DISHNET CUSTOMER (matched in our billing system).'," "'service mode'                   => 'THIS IS AN EXISTING DISHNET CUSTOMER (matched in our Billing system).'," && run_wrap "$W"
caught R15 "$(yn 'does not match its recorded sha256')" "a posture line altered"
mkcopy R16 php "    if (\$role === 'support' && \$svc !== null && !empty(\$svc['ok'])) \$ctx['services'] = \$svc['data'];" "" && run_wrap "$W"
caught R16 "$(yn 'support with Part U: the service lines')" "support given no services"
mkcopy R17 php "elseif (preg_match('/ — status -?[0-9]+(, active until [0-9-]{10})?\$/', \$l)) \$codes++;" "elseif (preg_match('/ — status -?[0-9]+\$/', \$l)) \$codes++;" && run_wrap "$W"
caught R17 "$(ny "$W5")" "a service line with an end date not read"
build south; mkcopy R18 php 'if (!$c1 || $c0) {' 'if (false) {' && run_wrap "$W"; build
caught R18 "$(ny "INCONCLUSIVE — Part U's controls do not hold")" "Part U's controls ignored"
build override; mkcopy R19 php "if (\$r['posture'] !== (\$override ? 'no posture' : \$expectPosture[\$s]))" "if (\$r['posture'] !== \$expectPosture[\$s])" && run_wrap "$W"; build
caught R19 "$(yn "support's service lines, an unknown line): FAIL")" "the controls blind to override mode"
mkcopy R20 php "\$brainCfg['claude_api_key'] = '';" "" && run_wrap "$W"
caught R20 "$(yn 'the brain still reads a provider key')" "the provider key left in"
mkcopy R21 php "        elseif ((\$id['data']['reason'] ?? '') === 'ambiguous') \$k = 'several clients';" "" && run_wrap "$W"
caught R21 "$(ny "$WHO")" "several clients taken for none"
build fails; mkcopy R22 php "        elseif (isset(\$crm->touched['clients?phone=' . \$needle . '&limit=10']) || isset(\$crm->touched['clients?search=' . \$needle . '&limit=10'])) \$k = 'look-up failed';" "" && run_wrap "$W"
caught R22 "$(ny "$FAILWHO")" "a failed number search taken for 'no client'"
mkcopy R23 php "\$k = isset(\$crm->touched['clients/' . \$cid]) ? 'one client, its record not read' : 'one client';" "\$k = 'one client';" && run_wrap "$W"
caught R23 "$(ny "$FAILWHO")" "a client judged from a record uCRM did not give"
mkcopy R24 php "        if (\$crm->bad('clients/' . \$cid . '/services')) { \$svcNotRead++; bump(\$lost, \$role); return; }   // never taken for an answer" "" && run_wrap "$W"; build
caught R24 "$(ny "$FAILSVC")" "a services read that failed taken for an answer"
build closed; mkcopy R25 php "if (isset(\$e['curl_error'])) { if (++\$this->streak >= BREAKER) \$this->tripped = true; } else \$this->streak = 0;" "\$this->streak = 0;" && run_wrap "$W"; build
caught R25 "$(ny '  numbers read: 3 of 15')" "the breaker dropped"
build slow; mkcopy R26 php 'const MAX_SECONDS = 1200;' 'const MAX_SECONDS = 2;' "    if (time() - \$t0 >= MAX_SECONDS) return 'this run\\'s time limit of ' . \$limitSays . ' was reached';" '' && run_wrap "$W"; build
caught R26 "$(ny "time limit of 2 seconds was reached")" "the time limit dropped"
mkcopy R27 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 10;' '        if ($this->gets >= MAX_GETS) { if (!isset($this->cut[$path])) $this->limited++; $this->bad[$path] = true; $this->cut[$path] = true; $this->touched[$path] = true; return null; }' '        if ($this->gets >= MAX_GETS) { $this->limited++; return null; }' && run_wrap "$W"
caught R27 "$(ny "1 chat(s) whose services uCRM did not give")" "a read the limit stopped taken for an answer"
mkcopy R28 php "        if (\$noAi !== null && \$noAi->listedId(\$ph) !== null) { bump(\$apart, 'on the assistant-off list'); continue; }" "" && run_wrap "$W"
caught R28 "$(ny "$APART")" "the assistant-off list not set apart"
mkcopy R29 php "        if (\$ug && StaffDirectory::activeStaffByPhone(\$staffRows, \$ph, \$tenant) !== null) { bump(\$apart, 'a staff member\\'s number'); continue; }" "" && run_wrap "$W"
caught R29 "$(ny "$APART")" "a staff number not set apart"
mkcopy R30 php "        if ((int)\$c['with_text'] === 0) { bump(\$apart, 'only photos, videos, stickers, documents or voice notes not answered'); continue; }" "" && run_wrap "$W"
caught R30 "$(ny "$APART")" "a photo-only chat not set apart"
build shopbot; mkcopy R31 php "    if (\$shop) inconclusive('an outside assistant answers (shopbot_ai_url): it is sent no standing, no Status line" "    if (false) inconclusive('an outside assistant answers (shopbot_ai_url): it is sent no standing, no Status line" && run_wrap "$W"; build
caught R31 "$(ny "it is sent no standing, no Status line and no posture")" "an outside assistant taken for the prompt"
build support-empty; mkcopy R32 php "        if (\$supportRead === 0) {" "        if (true) {" && run_wrap "$W"; build
caught R32 "$([ "$RC" != 0 ] && echo yes || echo no)" "clients read with no service taken for a gap"
mkcopy R33 php "function safeChannel(\$c): string { return is_string(\$c) && strlen(\$c) <= 20 && preg_match('/^[a-z]+(-[0-9]{1,4})?\$/', \$c) ? \$c : ((\$c === '' || \$c === null) ? '(none)' : 'other'); }" "function safeChannel(\$c): string { return (string)\$c; }" && run_wrap "$W"
caught R33 "$([ "$(leaks "$OUT")" != " none" ] && echo yes || echo no)" "a line id printed raw"
build bigid; mkcopy R34 php "        if (!preg_match(CRM_PATHS, \$path)) { \$this->refused++; \$this->bad[\$path] = true; \$this->touched[\$path] = true; return null; }" "" && run_wrap "$W"
caught R34 "$(grep -q 'clients/12345678901' "$SB/fake.log" && echo yes || echo no)" "the allowed paths dropped"
mkcopy R35 php 'if ($crm->refused > 0 || $store->refused > 0) partly(' 'if (false) partly(' && run_wrap "$W"; build
caught R35 "$(ny 'PARTIAL — a request was refused by this reader')" "a refused request not PARTIAL"
mkcopy R36 php "\$status = in_array(\$v, \$statusTexts, true) ? \$v : 'another line (not printed)';" "\$status = \$v;" && run_wrap "$W"
caught R36 "$(yn 'an unknown CUSTOMER line')" "an unknown Status line printed"
mkcopy R37 php "head('N-SU1 — the switches, as the installed code reads them');" "head('N-SU1 — the switches, as the installed code reads them'); trigger_error('PLANT_WARNTEXT', E_USER_WARNING);" \
  "    line('  (a PHP notice or warning at line ' . \$l . ' of ' . basename(\$f) . ' — its text is not printed)');" "    line('  (a PHP notice or warning: ' . \$s . ')');" && run_wrap "$W"
caught R37 "$([ "$(leaks "$OUT")" != " none" ] && echo yes || echo no)" "a warning's text printed"
mkcopy R38 php 'if (!@mkdir($copyDir, 0700))' 'if (!@mkdir($copyDir, 0755))' "                @chmod(\$copy, 0600);" "                @chmod(\$copy, 0644); line('  PROBE ' . decoct(fileperms(\$copyDir) & 0777) . ' ' . decoct(fileperms(\$copy) & 0777));" && run_wrap "$W"
caught R38 "$(ny '  PROBE 700 600')" "the copy readable by others"
ROWS1="$(rowsdump)"
mkcopy R39 php "                \$src = null;" "                \$src = null; (new PDO('sqlite:' . \$book))->exec('CREATE TABLE IF NOT EXISTS su_probe (x)');" && run_wrap "$W"
caught R39 "$([ "$(rowsdump)" != "$ROWS1" ] && echo yes || echo no)" "the book written"; build
mkcopy R40 php "const MEDIA_ONLY = ['[IMAGE]', '[VIDEO]', '[STICKER]', '[DOCUMENT]', '[AUDIO]'];" "const MEDIA_ONLY = ['[IMAGE]', '[VIDEO]', '[STICKER]', '[DOCUMENT]'];" && run_wrap "$W"
caught R40 "$(ny "$APART")" "an unanswered voice note judged"
build phone-fail; mkcopy R41 php "        elseif (isset(\$crm->touched['clients?phone=' . \$needle . '&limit=10']) || isset(\$crm->touched['clients?search=' . \$needle . '&limit=10'])) \$k = 'look-up failed';" "" && run_wrap "$W"; build
caught R41 "$(ny "one client: 11 · several clients: 1 · look-up failed: 3")" "a failed filter taken for an answer when the search found"
build html; mkcopy R42 php "        if (is_array(\$r) && array_key_exists('raw', \$r) && count(\$r) === 1 && !is_array(\$r['raw'])) {   // a 2xx that is not JSON: no answer" "        if (false) {" && run_wrap "$W"; build
caught R42 "$(ny "one client: 11 · one client, its record not read: 1")" "an HTML page taken for a record"
build gone; mkcopy R43 php "            if ((int)(\$e['http_code'] ?? 0) === 404) {" "            if (false) {" && run_wrap "$W"; build
caught R43 "$([ "$RC" != 0 ] && echo yes || echo no)" "a 404 taken for a failure"
build support-bad; mkcopy R44 php "    if (array_sum(\$words['with']) === 0) {" "    if (false) {" && run_wrap "$W"; build
caught R44 "$(ny "N-SU5: INCONCLUSIVE (no service line read with Part U)")" "zeros printed for a column read from nothing"
build svc-bad; mkcopy R45 php "    if (\$n3State === 'inconclusive') {" "    if (false) {" && run_wrap "$W"; build
caught R45 "$(yn '  of them: 0 paying client(s) (a live service) no longer called')" "a 0 over a reading that read nothing"
walplant; M1="$(mainsum)"
mkcopy R46 php "\$src = new PDO('sqlite:' . \$book, null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::SQLITE_ATTR_OPEN_FLAGS => PDO::SQLITE_OPEN_READONLY, PDO::ATTR_TIMEOUT => 30]);" "\$src = new PDO('sqlite:' . \$book, null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_TIMEOUT => 30]);" && run_wrap "$W"
caught R46 "$([ "$(mainsum)" != "$M1" ] && echo yes || echo no)" "the book opened read-write: its frames checkpointed into it"; build
build noid; mkcopy R47 php "    if (\$skipped > 0) { \$n3State = 'partial'; partly(" "    if (false) { \$n3State = 'partial'; partly(" && run_wrap "$W"; build
caught R47 "$(ny "1 chat(s) whose client carried no id")" "a client with no id dropped silently"
build fails; mkcopy R48 php "    if (\$mark !== '') partly('the counts above cover the chats judged only'" "    if (false) partly('the counts above cover the chats judged only'" "    \$mark = (\$out > 0 || \$broken) ?" "    \$mark = false ?" && run_wrap "$W"
caught R48 "$(ny "— PARTIAL: 5 chat(s) not judged (N-SU2, N-SU3)")" "N-SU4's counts unmarked"
mkcopy R49 php "count(\$affected) . ' reading(s) NOT READ, PARTIAL or INCONCLUSIVE' . (\$affected !== [] ? ' (' . implode(', ', array_keys(\$affected)) . ')' : '')" "(\$missed + \$partial + \$inconclusive) . ' reading(s) NOT READ, PARTIAL or INCONCLUSIVE'" && run_wrap "$W"; build
caught R49 "$(ny "== done: 4 reading(s) NOT READ, PARTIAL or INCONCLUSIVE (N-SU2, N-SU3, N-SU4, N-SU6)")" "the readings affected not named"
mkcopy R50 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 10;' "    if (\$mark !== '') partly('support\\'s service lines cover the chats judged only'" "    if (false) partly('support\\'s service lines cover the chats judged only'" && run_wrap "$W"
caught R50 "$(ny "support's service lines cover the chats judged only")" "N-SU5 unmarked"
build fails twin; mkcopy R51 php "        elseif (isset(\$crm->touched['clients?phone=' . \$needle . '&limit=10']) || isset(\$crm->touched['clients?search=' . \$needle . '&limit=10'])) \$k = 'look-up failed';" "        elseif (\$crm->bad('clients?phone=' . \$needle . '&limit=10') || \$crm->bad('clients?search=' . \$needle . '&limit=10')) \$k = 'look-up failed';" && run_wrap "$W"; build
caught R51 "$(ny "$TWINWHO")" "a failure met by another number taken for this one's"
mkcopy R52 php "    \$cid = (int)(\$cust['id'] ?? 0);" "    \$cid = (int)(\$cust['id'] ?? 0); static \$nj = 0; if (++\$nj === 6) throw new RuntimeException('PLANT_JUDGETHROW');" "                try { \$judge(\$c['role'], (array)\$id['data']['customer']); }" "                \$judge(\$c['role'], (array)\$id['data']['customer']); if (false) { }" "                catch (Throwable \$e) { bump(\$codeErr," "                if (false) { bump(\$codeErr," && run_wrap "$W"
caught R52 "$(ny "1 chat(s) could not be judged")" "an error judging one chat stopping the run" crash-ok
mkcopy R53 php '        $numbersRead++;' "        \$numbersRead++; if (\$numbersRead === 3) throw new RuntimeException('PLANT_LOOPTHROW');" "    \$broken = true;   // until the loop ends: a Throwable inside it leaves this set, and N-SU3 to N-SU5 say so" "" && run_wrap "$W"
caught R53 "$(ny "the reading above stopped part-way")" "a broken loop not marked" crash-ok
build fails; mkcopy R54 php "(\$broken || \$lostN > 0 ? ' — PARTIAL (' . (\$broken ? 'the reading stopped part-way' : \$lostN . ' chat(s) not judged') . ')' : '')" "''" && run_wrap "$W"
caught R54 "$(ny "unknown: 2; accounts 1 (unknown, always) — PARTIAL (5 chat(s) not judged)")" "N-SU3's owner line unmarked"
mkcopy R55 php "${BACKSTOP[@]}" 'if ($crm->failed > 0 && $partial === 0) partly(' 'if (false) partly(' && run_wrap "$W"; build
caught R55 "$([ "$RC" = 0 ] && echo yes || echo no)" "the backstop taken out"
build support-mixed; mkcopy R56 php "        if (array_sum(\$words['without']) === 0) {" "        if (true) {" && run_wrap "$W"; build
caught R56 "$(ny "$SMIX")" "a column with lines called empty"
build unfiltered; mkcopy R57 php "            if (\$row['clientId'] !== \$id) {" "            if (false) {" && run_wrap "$W"; build
caught R57 "$(ny "uCRM is taken not to filter by client here")" "another client's services taken for this one's"
build svc405; mkcopy R58 php "                \$this->failedAs(\$path, self::kindOf(\$e));" "                \$this->failedAs(\$path, 'failed');" && run_wrap "$W"
caught R58 "$(ny "HTTP 405: 11")" "a failure's kind not read"
mkcopy R59 php "    if (\$salesSupport === 0 && count(\$svcWhy) === 1" "    if (false && count(\$svcWhy) === 1" && run_wrap "$W"
caught R59 "$(ny "$S45SAYS")" "every read failing alike, not said"
mkcopy R61 php "contextFor(\$role, \$cid, \$cust, \$tw->getCustomerServices(\$cid), false, null)" "contextFor(\$role, \$cid, \$cust, \$t6->getCustomerServices(\$cid), false, null)" && run_wrap "$W"; build
caught R61 "$(ny "$S45TODAY")" "today's prompt read through the other path"
build fails; mkcopy R60 php "            elseif (\$k === 'look-up failed' || \$k === 'one client, its record not read') { bump(\$lost, \$c['role']); if (\$c['role'] !== 'account') \$miss6++; }" "            elseif (\$k === 'look-up failed' || \$k === 'one client, its record not read') { bump(\$lost, \$c['role']); }" && run_wrap "$W"; build
caught R60 "$(ny "4 chat(s) not reached (N-SU2)")" "chats lost in N-SU2 not counted against N-SU6"
build svc405; mkcopy R62 php "            \$fixed = \$t6->getCustomerServices(\$cid);" "            \$fixed = \$tools->getCustomerServices(\$cid);" && run_wrap "$W"
caught R62 "$(ny "$S45PAY")" "the fix alone read through the installed path"
mkcopy R63 php "                if (!empty(\$fixed['ok']) && \$payFixed && \$b['posture'] === 'sign-up in progress') {" "                if (!empty(\$fixed['ok']) && \$payFixed && \$b['posture'] === 'service mode') {" && run_wrap "$W"; build
caught R63 "$(ny "$S45PAY")" "the payers told a sign-up in progress, not counted"
build svc405some; mkcopy R64 php "    if (\$salesSupport === 0 && count(\$svcWhy) === 1" "    if (count(\$svcWhy) === 1" && run_wrap "$W"
caught R64 "$(yn "EVERY services read")" "said though one client's services answered"
build svc405mix; mkcopy R65 php "count(\$svcWhy) === 1 && \$made >= EVERY_MIN" "\$made >= EVERY_MIN" && run_wrap "$W"
caught R65 "$(yn "EVERY services read")" "said though the reads failed two ways"
build svc-html; mkcopy R66 php " && preg_match('#^HTTP 4[0-9]{2}\$#', \$kind)" "" && run_wrap "$W"
caught R66 "$(yn "EVERY services read")" "said of a failure that is not one 4xx code"
mkcopy R67 php "            \$todayBad = \$crm->bad(\$p1) && !\$everyHeld;" "            \$todayBad = \$crm->bad(\$p1) && !\$everyHeld && !\$crm->wasRaw(\$p1);" && run_wrap "$W"
caught R67 "$(yn "$S50TODAY")" "a 2xx that is not JSON taken for today's answer"
build svc405; mkcopy R68 php "&& \$made >= EVERY_MIN" "" && run_wrap "$W" --numbers 3; build
caught R68 "$(yn "EVERY services read")" "said over three reads"
build coll-empty; mkcopy R69 php "    if (\$c6->held === []) {" "    if (false) {" && run_wrap "$W"
caught R69 "$(ny "that the list is filtered by client is unproven")" "the positive control taken out"
build coll-noclient; mkcopy R70 php "            if (!is_array(\$row) || !is_int(\$row['clientId'] ?? null)) {" "            if (!is_array(\$row)) {" "            if (\$row['clientId'] !== \$id) {" "            if ((\$row['clientId'] ?? \$id) !== \$id) {" && run_wrap "$W"
caught R70 "$(ny "were not a list of rows each carrying an integer clientId")" "a row with no clientId taken for this client's"
build coll-strid; mkcopy R71 php "            if (!is_array(\$row) || !is_int(\$row['clientId'] ?? null)) {" "            if (!is_array(\$row)) {" "            if (\$row['clientId'] !== \$id) {" "            if ((int)(\$row['clientId'] ?? \$id) !== \$id) {" && run_wrap "$W"
caught R71 "$(ny "were not a list of rows each carrying an integer clientId")" "the plugin's own lenient check (a string clientId taken)"
build coll-obj; mkcopy R72 php "{ \$this->notList[\$id] = true; \$this->notRead[\$id] = true; return null; }" "{ \$this->otherClient[\$id] = true; \$this->notRead[\$id] = true; return null; }" && run_wrap "$W"
caught R72 "$(yn 'did not filter')" "an object's shape called an unfiltered list"
build coll-differ; mkcopy R73 php "if (\$ids(\$s1) !== \$ids(\$s6)) \$differ[\$cid] = true; elseif" "if (false) \$differ[\$cid] = true; elseif" && run_wrap "$W"
caught R73 "$(ny "different for 1")" "the comparison always 'the same'"
build bigpage; mkcopy R74 php "        \$nFull > 0 ? \$nFull . ' client(s) whose page of ' . SVC_LIMIT . ' rows may be cut' : ''," "" && run_wrap "$W"
caught R74 "$(ny "whose page of 100 rows may be cut")" "a full page not marked"
build coll-one500; mkcopy R75 php "        \$failedN > 0 ? \$failedN . ' chat(s) whose services list uCRM did not give' : ''," "        \$failedN > 99 ? \$failedN . ' chat(s) whose services list uCRM did not give' : ''," && run_wrap "$W"
caught R75 "$(yn "failed that no reading above accounts for")" "a client the list did not answer, not marked: the backstop speaks"
build sales-paused; mkcopy R76 php "(\$salesRead === 0 ? 'no sales chat was read by this path: ' . \$ns" "(\$salesRead === -1 ? 'no sales chat was read by this path: ' . \$ns" && run_wrap "$W"
caught R76 "$(yn '  of them: 0 paying client(s) (a service')" "0 printed over no sales chat"
build svc405 svc-bad; mkcopy R77 php "    \$allOdd = \$odd === \$judged6;" "    \$allOdd = false;" && run_wrap "$W"
caught R77 "$(ny "every answer by this path was refused by the strict read")" "every standing unknown, counted as 0"
build svc405 support-bad; mkcopy R78 php "        \$withCol = \$supRead === 0 ?" "        \$withCol = false ?" "        if (\$supRead === 0) inconclusive(" "        if (false) inconclusive(" && run_wrap "$W"; build
caught R78 "$(ny "with Part U: not counted (not 0), not one support answer was read by the strict read")" "a support column read from nothing, printed as 0"
mkcopy R79 php "${S60COPY[@]:1}" "        \$out > 0 ? \$out . ' chat(s) not read: ' . \$stop6 : ''," "" && run_wrap "$W"
caught R79 "$(ny "chat(s) not read: this run's limit of 30 uCRM requests was reached")" "the limit inside N-SU6, not marked"
mkcopy R80 php "${N6THROW[@]}" "        array_sum(\$err) > 0 ? array_sum(\$err) . ' chat(s) the plugin\'s code stopped on (' . implode('; ', array_keys(\$err)) . ', its text is not printed)' : ''," "" && run_wrap "$W"
caught R80 "$(ny "chat(s) the plugin's code stopped on")" "an error inside N-SU6, not marked" crash-ok
mkcopy R81 php "${NOCTRL[@]}" "    if (!\$controlsOk) { inconclusive('the controls did not hold'); forOwner('N-SU6: INCONCLUSIVE (the controls)'); return; }" "    if (false) { inconclusive('the controls did not hold'); forOwner('N-SU6: INCONCLUSIVE (the controls)'); return; }" && run_wrap "$W"
caught R81 "$(yn '  by this path, sales:')" "N-SU6 shown over failed controls"
build noid; mkcopy R82 php "    if (\$cid <= 0) { \$skipped++; bump(\$lost, \$role); if (\$role !== 'account') \$miss6++; return; }" "    if (\$cid <= 0) { \$skipped++; bump(\$lost, \$role); return; }" && run_wrap "$W"; build
caught R82 "$(ny "N-SU6 covers the chats read only: 1 chat(s) not reached (N-SU2)")" "a chat with no id not counted against N-SU6"
build coll-keyed; mkcopy R83 php "if (!is_array(\$r) || (\$r !== [] && array_keys(\$r) !== range(0, count(\$r) - 1))) {" "if (!is_array(\$r)) {" && run_wrap "$W"; build
caught R83 "$(yn '  by this path, sales:')" "an object keyed by id taken for a list"
build svc500; mkcopy R84 php "preg_match('#^HTTP 4[0-9]{2}\$#', \$kind)" "preg_match('#^HTTP #', \$kind)" && run_wrap "$W"; build
caught R84 "$(yn "EVERY services read")" "said of a 500"
build e-on; mkcopy R85 php $': count($back6) . \' former customer(s) welcomed back instead of what they are told \' . $today)))))\n        . $mark . $inc);' $': count($back6) . \' former customer(s) welcomed back instead of what they are told \' . $today)))))\n        . $mark);' && run_wrap "$W"; build
caught R85 "$(ny "1 former customer(s) welcomed back instead of what they are told today — INCONCLUSIVE: Part E reads ON: it answers existing customers itself")" "N-SU6's third owner line unmarked"
build shopbot; mkcopy R86 php "        \$shop ? 'an outside assistant answers (shopbot_ai_url): it is sent no standing and no posture' : '']);" "        false ? 'an outside assistant answers (shopbot_ai_url): it is sent no standing and no posture' : '']);" && run_wrap "$W"; build
caught R86 "$(ny "  N-SU6: 0 paying client(s) on sales told today they are a sign-up in progress — INCONCLUSIVE: an outside assistant answers")" "N-SU6 blind to an outside assistant"
mkcopy R87 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 10;' "forOwner('N-SU6: INCONCLUSIVE (' . \$owner . ')' . \$markE . \$inc);" "forOwner('N-SU6: INCONCLUSIVE (' . \$owner . ')' . \$inc);" && run_wrap "$W"
caught R87 "$(ny "  N-SU6: INCONCLUSIVE (nothing judged by this path) — PARTIAL: 10 chat(s) not reached (N-SU2)")" "an early return's owner line without what was not read"
build slow; mkcopy R88 php 'const MAX_SECONDS = 1200;' 'const MAX_SECONDS = 2;' "\$this->secs += \$t; if (\$t > \$this->slowest) \$this->slowest = \$t;" "" && run_wrap "$W"; build
caught R88 "$(yn "the slowest, 0.0 s")" "uCRM's time not counted"
mkcopy R89 php $'final class WorkerShapeCrm extends CrmApiClient\n{\n    use OnlyReads;\n' $'final class WorkerShapeCrm extends CrmApiClient\n{\n' && run_wrap "$W"
caught R89 "$(yn 'WorkerShapeCrm::post')" "the worker-shape client not held to GET"
mkcopy R90 php $'final class CollectionPathCrm extends CrmApiClient\n{\n    use OnlyReads;\n' $'final class CollectionPathCrm extends CrmApiClient\n{\n' && run_wrap "$W"
caught R90 "$(yn 'CollectionPathCrm::post')" "the services-list client not held to GET"
build svc405; mkcopy R91 php "&& \$made >= EVERY_MIN" "&& \$made > EVERY_MIN" && run_wrap "$W" --numbers 5
caught R91 "$(ny "EVERY services read")" "five reads not enough"
mkcopy R92 php 'const EVERY_MIN = 5;' 'const EVERY_MIN = 4;' && run_wrap "$W" --numbers 4; build
caught R92 "$(yn "EVERY services read")" "four reads enough"
build u-on svc405; mkcopy R93 php "            if (\$uOn) {   // today, with Part U on" "            if (false) {   // today, with Part U on" && run_wrap "$W"
caught R93 "$(yn "      sign-up in progress → sign-up in progress → sign-up in progress: 3")" "today read as if Part U were off"
mkcopy R94 php "(\$uOn ? 'Part U reads ON: every identified client on sales and support is \"unknown\" today'" "(false ? 'Part U reads ON: every identified client on sales and support is \"unknown\" today'" && run_wrap "$W"; build
caught R94 "$(yn 'With Part U on, every identified client on sales and support would be "unknown"')" "the every line blind to Part U on"
build svc405; mkcopy R95 php "    if (\$judged > 0 && \$readable === 0) {" "    if (false) {" && run_wrap "$W"; build
caught R95 "$(yn '  of them: 0 paying client(s) (a live service) no longer called')" "no chat on sales or support judged, counted as 0"
mkcopy R96 php "${P1THROW[@]}" "    \$b = readPrompt(\$brain->promptPreview(contextFor(\$role, \$cid, \$cust, \$legacy, false, null)), \$statusTexts);" "    bump(\$standByRole[\$role], \$standing); \$b = readPrompt(\$brain->promptPreview(contextFor(\$role, \$cid, \$cust, \$legacy, false, null)), \$statusTexts);" $'    $judged++;\n    bump($standByRole[$role], $standing);\n' $'    $judged++;\n' && run_wrap "$W"
caught R96 "$([ "$(sumof '  sales:   ')" = 9 ] && echo yes || echo no)" "N-SU3 counting a chat the plugin's code stopped on" crash-ok
mkcopy R97 php "${P2THROW[@]}" "            \$standing = CustomerStanding::of(!empty(\$s6['ok']) && is_array(\$s6['data'] ?? null) ? \$s6['data'] : null, CustomerStanding::leadFlag(\$cust));" "            \$standing = CustomerStanding::of(!empty(\$s6['ok']) && is_array(\$s6['data'] ?? null) ? \$s6['data'] : null, CustomerStanding::leadFlag(\$cust)); bump(\$st[\$role], \$standing);" $'            if (!$strictOk) $odd++; elseif ($role === \'support\') $supRead++;\n            bump($st[$role], $standing);\n' $'            if (!$strictOk) $odd++; elseif ($role === \'support\') $supRead++;\n' && run_wrap "$W"
caught R97 "$([ "$(sumof '  by this path, sales:')" = 9 ] && echo yes || echo no)" "N-SU6 counting a chat the plugin's code stopped on" crash-ok
build sales-bad; mkcopy R98 php "    \$noSalesStrict = !\$allOdd && !\$override && \$salesRead > 0 && \$salesStrict === 0;" "    \$noSalesStrict = false;" && run_wrap "$W"
caught R98 "$(ny "  INCONCLUSIVE — no sales chat's answer by this path was read by the strict read: the welcome-back count is not counted (not 0)")" "N-SU6: no sales answer read by the strict read, not said"
mkcopy R99 php "    \$salesS = (int)(\$strictBy['sales'] ?? 0);" "    \$salesS = 1;" && run_wrap "$W"; build
caught R99 "$(yn "0 former customer(s) on sales told to welcome them back")" "N-SU4: 0 welcomed back over no sales answer read"
build ai-off; mkcopy R100 php "!\$aiOn ? 'the assistant is off (ai_enabled): nothing is sent' : ''," "false ? 'the assistant is off (ai_enabled): nothing is sent' : ''," && run_wrap "$W"
caught R100 "$(ny "1 former customer(s) welcomed back — INCONCLUSIVE: the assistant is off")" "N-SU6 blind to the assistant off"
mkcopy R101 php "\$why4 = array_filter([!\$aiOn ? 'the assistant is off' : ''," "\$why4 = array_filter([false ? 'the assistant is off' : ''," && run_wrap "$W"; build
caught R101 "$(ny "welcomed back instead of a sign-up in progress — INCONCLUSIVE: the assistant is off")" "N-SU4 blind to the assistant off"
build svc405; mkcopy R102 php " forOwner('N-SU5: no support chat judged — not counted (not 0) — INCONCLUSIVE' . \$mark); return; }" " return; }" && run_wrap "$W"; build
caught R102 "$([ "$(grep -c '^  N-SU5: ' <<< "$OUT")" = 0 ] && echo yes || echo no)" "N-SU5 silent for the owner when no support chat is judged"
mkcopy R103 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 10;' '{ if (!isset($this->cut[$path])) $this->limited++;' '{ $this->limited++;' && run_wrap "$W"
caught R103 "$(yn "2 request(s) not made")" "a request the limit stopped counted each time it is asked"
build fails e-on; mkcopy R104 php "        . (\$why4 !== [] ? ' — INCONCLUSIVE: ' . implode(', ', \$why4) : '') . \$mark);" "        . (\$why4 !== [] ? ' — INCONCLUSIVE: ' . implode(', ', \$why4) : \$mark));" && run_wrap "$W"; build
caught R104 "$(ny "— INCONCLUSIVE: Part E reads ON — PARTIAL: 5 chat(s) not judged (N-SU2, N-SU3)")" "N-SU4's PARTIAL dropped beside an INCONCLUSIVE"
build override; mkcopy R105 php "    \$pay = \$override ? 'paying clients on sales told" "    \$pay = false ? 'paying clients on sales told" && run_wrap "$W"; build
caught R105 "$(yn '  of them: 0 paying client(s) (a service at code 1 or 3')" "a posture count printed where no posture is sent"
build sales-paused; mkcopy R106 php "    if (!\$override && \$salesRead === 0) inconclusive(" "    if (false) inconclusive(" && run_wrap "$W"; build
caught R106 "$(yn "== done: 1 reading(s) NOT READ, PARTIAL or INCONCLUSIVE (N-SU4)")" "N-SU6 not marked over no sales chat"
# round 3: each guard added, taken out
build unfiltered; mkcopy R107 php "                if (!isset(\$c6->notList[\$cid]) && !isset(\$c6->noClient[\$cid]) && !isset(\$c6->otherClient[\$cid])) \$failedN++;" "                \$failedN++;" && run_wrap "$W"; build
caught R107 "$(yn "whose services list uCRM did not give")" "an answer refused for its shape counted as one uCRM did not give"
build svc405; mkcopy R108 php "        \$everyHeld = true;" "" && run_wrap "$W"
caught R108 "$(ny "4 sales chat(s) told they are an existing customer")" "every read failing alike not passed to N-SU6: today taken as unknown"
mkcopy R109 php "in_array(\$standing, ['former', 'lead', 'registered', 'other'], true)) bump(\$falseEx" "in_array(\$standing, ['former'], true)) bump(\$falseEx" && run_wrap "$W"
caught R109 "$(ny "4 sales chat(s) told they are an existing customer")" "the leads and the registered left out of the existing-customer count"
mkcopy R110 php "(\$uOn ? \$b : readPrompt(" "(true ? \$b : readPrompt(" && run_wrap "$W"; build
caught R110 "$(ny "4 sales chat(s) told they are an existing customer")" "Part U's own read replaced by what is told today"
build svc500; mkcopy R111 php "            \$todayBad = \$crm->bad(\$p1) && !\$everyHeld;" "            \$todayBad = false;" && run_wrap "$W"
caught R111 "$(ny "  INCONCLUSIVE — what the assistant is told today is not known for any chat read")" "a failed read taken for what the assistant is told today"
mkcopy R112 php "        \$todayLost > 0 ? \$todayLost . ' chat(s) whose installed read failed in this run" "        false ? \$todayLost . ' chat(s) whose installed read failed in this run" && run_wrap "$W"
caught R112 "$(ny "13 chat(s) whose installed read failed in this run")" "the chats left out of today, not named"
mkcopy R113 php "    if (\$noToday) \$mark = \$markE;" "" && run_wrap "$W"
caught R113 "$(yn "least it can be")" "a least claimed of counts not counted"
mkcopy R114 php "!\$allOdd && !\$noToday && \$odd > 0" "!\$allOdd && \$odd > 0" && run_wrap "$W"
caught R114 "$(yn "(not among them")" "a chat left out of a count that was not counted"
mkcopy R115 php "    \$noToday = \$todayN === 0;" "    \$noToday = false;" && run_wrap "$W"; build
caught R115 "$(ny "  INCONCLUSIVE — what the assistant is told today is not known for any chat read")" "today unknown for every chat, not said"
build sales500; mkcopy R116 php "    \$noSalesToday = !\$noToday && !\$override && \$salesRead > 0 && \$salesToday === 0;" "    \$noSalesToday = false;" && run_wrap "$W"; build
caught R116 "$(yn "  of them: 0 paying client(s) (a service at code 1 or 3")" "0 paying clients counted over no sales chat's today"
build sales500but8; mkcopy R117 php "    \$noBackToday = !\$noToday && !\$noSalesToday && !\$allOdd && !\$noSalesStrict && !\$override && \$salesTodayStrict === 0 && \$salesRead > 0;" "    \$noBackToday = false;" && run_wrap "$W"; build
caught R117 "$(yn "0 former customer(s) on sales welcomed back")" "0 welcomed back counted over no strict sales answer's today"
build u-on; mkcopy R118 php "if (\$role === 'sales' && \$b['posture'] !== 'welcome back (former customer)' && \$a['posture']" "if (\$role === 'sales' && \$a['posture']" && run_wrap "$W"; build
caught R118 "$(ny "0 former customer(s) welcomed back instead of what they are told today (Part U reads ON)")" "a former customer welcomed back today counted as a change"
build coll-differ; mkcopy R119 php "        \$differ !== [] ? count(\$differ) . ' client(s) whose two reads named different services or codes' : ''," "        ''," && run_wrap "$W"
caught R119 "$(ny "1 client(s) whose two reads named different services or codes")" "two reads that differ, not marked"
mkcopy R120 php "(\$nFull > 0 || \$differ !== [] ? ', so these may be off either way'" "(\$nFull > 0 ? ', so these may be off either way'" && run_wrap "$W"; build
caught R120 "$(ny "different services or codes, so these may be off either way")" "a difference called a least"
build coll-status; mkcopy R121 php "(int)\$r['id'] . ':' . (int)\$r['status']" "(int)\$r['id']" && run_wrap "$W"; build
caught R121 "$(ny "different for 1")" "the codes left out of the comparison"
build bigpage; mkcopy R122 php "(\$nFull > 0 || \$differ !== [] ? ', so these may be off either way'" "(\$differ !== [] ? ', so these may be off either way'" && run_wrap "$W"; build
caught R122 "$(ny "may be cut, so these may be off either way")" "a page that may be cut called a least"
build e-on; mkcopy R123 php "\$whyS = array_filter([!\$aiOn ? 'the assistant is off' : '', \$eOn ? 'Part E reads ON' : ''," "\$whyS = array_filter([!\$aiOn ? 'the assistant is off' : '', false ? 'Part E reads ON' : ''," && run_wrap "$W"; build
caught R123 "$(ny "(1 support chat(s) whose services answer the strict read refused: unknown) — INCONCLUSIVE: Part E reads ON")" "N-SU5 blind to Part E"
build shopbot; mkcopy R124 php "\$shop ? 'an outside assistant answers' : '']);" "false ? 'an outside assistant answers' : '']);" && run_wrap "$W"; build
caught R124 "$(ny "(1 support chat(s) whose services answer the strict read refused: unknown) — INCONCLUSIVE: an outside assistant answers")" "N-SU5 blind to an outside assistant"
build support-paused; mkcopy R125 php "inconclusive('no support chat with one identified client was judged: nothing to show (not 0)'); " "" && run_wrap "$W"; build
caught R125 "$([ "$RC" = 0 ] && echo yes || echo no)" "N-SU5 over no support chat, not marked"
mkcopy R126 php "(\$svcOdd > 0 ? ' (not among them: ' . \$svcOdd . ' chat(s) the strict read refused)' : '')" "''" && run_wrap "$W"
caught R126 "$(ny "  N-SU4: 14 chat(s) judged; 2 paying client(s) no longer called a prospect (not among them: 2 chat(s) the strict read refused)")" "N-SU4's owner line silent on the refused answers"
build fails; mkcopy R127 php "    if (\$n2lost > 0) { \$n3State = 'partial'; partly(" "    if (false) { \$n3State = 'partial'; partly(" && run_wrap "$W"
caught R127 "$(ny "  PARTIAL — 4 chat(s) N-SU2 did not reach")" "N-SU3 blind to the chats N-SU2 lost"
mkcopy R128 php "    \$lostN = array_sum(\$lost);" "    \$lostN = \$svcNotRead + \$skipped + \$errN;" && run_wrap "$W"
caught R128 "$(ny "— PARTIAL (5 chat(s) not judged)")" "N-SU3's owner line undercounting"
mkcopy R129 php "' of them whose answer the strict read refused: unknown' : '') . \$mark . \$inc);" "' of them whose answer the strict read refused: unknown' : '') . \$inc);" && run_wrap "$W"; build
caught R129 "$(ny "1 of them whose answer the strict read refused: unknown) — PARTIAL: 4 chat(s) not reached (N-SU2)")" "N-SU6's support line unmarked"
mkcopy R130 php "${NOCTRL[@]}" "forOwner('N-SU5: INCONCLUSIVE (the controls)'); " "" && run_wrap "$W"
caught R130 "$(ny "  N-SU5: INCONCLUSIVE (the controls)")" "N-SU5 silent for the owner when the controls fail"
build override; mkcopy R131 php $'    $backSays = $override ? \'former customers on sales welcomed back: not counted (no posture is sent: override mode)\'\n        : ($salesS === 0' $'    $backSays = false ? \'former customers on sales welcomed back: not counted (no posture is sent: override mode)\'\n        : ($salesS === 0' && run_wrap "$W"
caught R131 "$(ny "$S8N4")" "N-SU4: a welcome back counted where no posture is sent"
mkcopy R132 php $'    $backSays = $override ? \'former customers on sales welcomed back: not counted (no posture is sent: override mode)\'\n        : ($salesRead === 0' $'    $backSays = false ? \'former customers on sales welcomed back: not counted (no posture is sent: override mode)\'\n        : ($salesRead === 0' && run_wrap "$W"
caught R132 "$(ny "$S8N6")" "N-SU6: a welcome back counted where no posture is sent"
mkcopy R133 php "          . (\$override ? 'former customers not counted (override mode)'" "          . (false ? 'former customers not counted (override mode)'" && run_wrap "$W"
caught R133 "$(ny "former customers not counted (override mode)")" "N-SU6's third owner line: a welcome back counted where no posture is sent"
mkcopy R134 php "        . (\$override ? 'clients told they are an existing customer not counted (override mode)'" "        . (false ? 'clients told they are an existing customer not counted (override mode)'" && run_wrap "$W"
caught R134 "$(ny "clients told they are an existing customer not counted (override mode)")" "N-SU6's second owner line: existing customers counted where no posture is sent"
mkcopy R135 php "    \$exSays = \$override ? 'not counted (no posture is sent: override mode)'" "    \$exSays = false ? 'not counted (no posture is sent: override mode)'" && run_wrap "$W"; build
caught R135 "$(ny "  sales, were Part U switched on with the read as it is: not counted (no posture is sent: override mode)")" "N-SU6: existing customers counted where no posture is sent"
# the control on the guard: an error a copy was not meant to raise is seen, so caught() reports it as not staged
mkcopy R136 php "${N6THROW[@]}" && run_wrap "$W"
check "$(grep -qE "$CRASHRE" <<< "$OUT" && echo seen || echo unseen)" seen "R136: an error absorbed inside a chat's judging is seen by caught()'s guard"
scen_close

# ── weakened copies of the wrapper ───────────────────────────────────────────────────────────────────────────────────
scen X "weakened copies of the wrapper" 9
mkcopy X1 sh '( umask 077; : > "$LOG" ) && chmod 600 "$LOG"' '( umask 022; : > "$LOG" ) && chmod 644 "$LOG"' && run_wrap "$W"
caught X1 "$([ "$(stat -c %a "$LOGF")" != 600 ] && echo yes || echo no)" "the log readable by others"
mkcopy X2 sh 'docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD"' 'docker exec -i -e "DN_DATA_DIR=$PDD"' && run_wrap "$W"
caught X2 "$([ "$(grep -E ' php .*-- ' "$SB/docker.log" | grep -vc -- '-u 1000:1000')" != 0 ] && echo yes || echo no)" "the reader run as root"
standin; mkcopy X3 sh "mask() { sed -u -E 's/[0-9]{9,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{9,}/<digits>/g'; }" "mask() { sed -u -E 's/[0-9]{10,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{10,}/<digits>/g'; }" && cp "$SB/w-standin/standing-readings.php" "$SB/w-X3/" && run_wrap "$W"
caught X3 "$(yn '700000491')" "9 digits left unmasked"
mkdir -p "$SB/ctmp/su-readings-0123456789ab"; chown 1000:1000 "$SB/ctmp/su-readings-0123456789ab"
mkcopy X4 sh 'for d in "${1:?}"/su-readings-*; do' 'for d in "${1:?}"/pc-readings-*; do' && run_wrap "$W"
caught X4 "$([ "$(leftover)" != 0 ] && echo yes || echo no)" "the sweep looking for another name"; rm -rf "${SB:?}/ctmp/su-readings-0123456789ab"
chown 0:0 "$D/plugin.sqlite3"
mkcopy X5 sh "0:*) refuse \"the book is root's — this script never runs the reader as root\" ;;" "" && run_wrap "$W"
chown 1000:1000 "$D/plugin.sqlite3"
caught X5 "$(grep -E ' php .*-- ' "$SB/docker.log" | grep -q -- '-u 0:0' && echo yes || echo no)" "a root-owned book read, as root"
mkcopy X6 sh '[[ "$DAYS" =~ ^([1-9]|[12][0-9]|30)$ ]] || refuse "--days takes a whole number from 1 to 30"' '' && run_wrap "$W" --days 31
if [ "$RC" = 2 ] && grep -qF "standing-readings: give the plugin's root, its data directory, a number of days (1-30)" <<< "$OUT"; then ok "X6 caught (--days 31 passed on: the reader's own refusal, exit 2)"; else bad "X6 NOT caught (exit $RC)"; fi
mkdir -p "$P/data"; cp "$D/plugin.sqlite3" "$P/data/plugin.sqlite3"; chown -R 1000:1000 "$P/data"; setmeta "\$u['pluginDataDir'] = '$P/data';"
mkcopy X7 sh '[ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse' '[ -n "$PDD" ] || refuse' && run_wrap "$W"
rm -rf "${P:?}/data"; build
caught X7 "$([ "$RC" != 1 ] && echo yes || echo no)" "the stray store at <plugin>/data read"
mkcopy X8 sh "trap 'sweep >/dev/null 2>&1 || true' EXIT" "" && trapin "$W" && trap_run
if [ "$(leftover)" != 0 ]; then ok "X8 caught (Ctrl-C left the copy)"; else bad "X8 NOT caught"; fi
find "$SB/ctmp" -mindepth 1 -maxdepth 1 -name 'su-readings-*' -exec rm -rf {} +
mkdir -m 755 "$SB/ctmp/su-readings-root00000001"; : > "$SB/ctmp/su-readings-root00000001/book.sqlite3"
mkcopy X9 sh '[ "$rc" = 0 ] && rc=3 ;;' ': ;;' && run_wrap "$W"
rm -rf "${SB:?}/ctmp/su-readings-root00000001"
if [ "$RC" = 0 ] && ended; then ok "X9 caught (NOT CLEAN with exit 0)"; else bad "X9 NOT caught (exit $RC)"; fi
scen_close

# ── the end ──────────────────────────────────────────────────────────────────────────────────────────────────────────
if [ -s "$SB/cnf" ]; then bad "commands the harness could not find: $(sort -u "$SB/cnf" | tr '\n' ' ')"; else ok "every command the harness ran was found"; fi
check "$(leftover)" 0 "no copy of the book left anywhere"
echo
echo "== harness: $PASS ok, $FAIL failed =="
[ "$FAIL" = 0 ] && echo "== ALL PASSED ==" || echo "== FAILURES =="
[ "$FAIL" = 0 ]
