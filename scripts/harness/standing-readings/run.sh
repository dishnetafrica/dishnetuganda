#!/usr/bin/env bash
#
# run.sh — the harness for scripts/standing-readings.{sh,php} (Part U's read-only check, AC-O2 (a), 31 Dec), as root,
# from any folder. It leaves nothing behind. Run it ALONE: never beside a release suite pass or a rehearsal.
#
# A sandbox install: the INSTALLED plugin tree (5.18.109, git archive 3dceff8), its ucrm.json (its URL the fake uCRM,
# fake-ucrm.php under `php -S`, which logs every request and answers only a GET), a data folder with kyc_config.json and
# a WAL-mode book built by build.php with the plugin's own migrations (fictitious records; planted PLANT_* strings and
# 07000004xx / 2567000004xx numbers, which must never be printed), and a fake `docker` that runs `exec -u UID:GID -e K=V`
# through setpriv as uid 1000 and logs its arguments. Every expected line below was counted by hand from build.php's
# comments before the reader first ran on it, never copied from the reader's output.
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
# then weakened copies — each must be caught, and each run must reach the reader's last line (a crashed copy proves
# nothing): of the reader (R1–R21) and of the wrapper (X1–X9).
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
  local t; t="$(grep -v '^The log: ' <<< "$1")"; local leaked=""
  for s in $(grep -ohE 'PLANT_[A-Za-z0-9_]+' "$HERE/build.php" | sort -u); do grep -qF "$s" <<< "$t" && leaked="$leaked $s"; done
  for s in 0700000 '700000' '<digits>' 127.0.0.1 "$PORT" 'example.invalid' 'Control'; do grep -qF -- "$s" <<< "$t" && leaked="$leaked $s"; done
  # the clients' ids (6001-6013), their services' (60010-60131) and the conversations' (201-220)
  grep -qE '(^|[^0-9.])(60(0[1-9]|1[0-3])|60[01][0-9]{2}|2(0[1-9]|1[0-9]|20))([^0-9]|$)' <<< "$t" && leaked="$leaked an-id"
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
caught() {  # $1 id, $2 yes|no, $3 what; a copy that did not reach its last line proves nothing
  if ! ended; then bad "$1 not staged (the copy did not reach its last line)"; elif [ "$2" = yes ]; then ok "$1 caught ($3)"; else bad "$1 NOT caught ($3)"; fi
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
for f in ok bad check has hasnt scen scen_close build snap rowsdump run_wrap leaks privacy ended leftover gets notget setmeta \
         mkcopy caught yn ny standin trapin trap_run; do
  declare -F "$f" >/dev/null || { echo "harness: $f is not defined before the first scenario"; exit 2; }
done
TMPD=""

# The expected lines, counted by hand from build.php's comments.
CHATS="  17 chat(s) with a message from the customer; 13 number(s) on the three roles' lines; on other lines, not a WhatsApp role and not read (sales-009 (the assistant is off there): 1 · support-002 (the assistant is off there): 1 · web: 1)"
WHO="  who each number is (DishNetTools::identifyCustomerByPhone): one client: 11 · several clients: 1 · no client: 1"
WHOS="    sales:   one client: 9 · several clients: 1 · no client: 1"
STS="  sales:   existing: 3 · former: 1 · lead: 2 · registered: 1 · unknown: 2"
STU="  support: existing: 1 · other: 1"
STA="  account: unknown: 1"
P1="    service mode → service mode: 4"; P2="    sign-up in progress → sign-up in progress: 3"
P3="    sign-up in progress → welcome back (former customer): 1"; P4="    sign-up in progress → service mode: 1"
L1='    "Existing customer" → "Existing customer — has a live service with us": 2'
L2='    "Existing customer" → "In our billing system": 2'
L3='    "Prospect, not yet a customer" → "Existing customer — has a live service with us": 1'
L4='    "Existing customer" → "Former customer — their service has ended": 1'
L5='    "Prospect, not yet a customer" → "Prospect in our billing system — no service yet": 1'
L6='    "Existing customer" → "In our billing system — no service yet": 1'
L7='    "Existing customer" → "Prospect in our billing system — no service yet": 1'
V1='    "none active yet — sign-up in progress" → "(no Service line)": 5'
V2='    "has a live service with us" → "(no Service line)": 4'
FD='  of them: 1 paying client(s) (a live service) no longer called "Prospect, not yet a customer" on sales or support (F-D); 1 former customer(s) on sales told to welcome them back instead of "a sign-up in progress"'
W5='  without Part U: 0 as words, 2 as "status N", 0 another way · with it: 1 as words, 1 as "status N", 0 another way'
REQ='  uCRM: 24 GET, 12 answered from memory, 2 with no answer, 0 refused (refused must be 0) · the store: 0 refused (must be 0)'

# ── S1 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S1 "the default run" 53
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
has "$OUT" "  Part U (customer_standing_enabled): off — its controls: an in-memory \"1\" reads on, \"0\" reads off" "S1: Part U off, its controls"
has "$OUT" "  Part E (existing_customer_enabled): off, as AC-O2 (a) keeps it — its control: an in-memory \"1\" reads on" "S1: Part E off"
has "$OUT" "  the prompt's mode: append, custom text not set" "S1: the prompt's mode"
has "$OUT" "  an outside assistant (shopbot_ai_url): not set" "S1: no outside assistant"
has "$OUT" "  the channel registry (multi_number_channels_enabled): on — a line's role is its wa_channels row" "S1: the registry"
has "$OUT" "  the controls (a made-up customer, every standing on sales and accounts, both legacy forms, support's service lines): all hold" "S1: the controls hold"
has "$OUT" "$CHATS" "S1: the chats (before the period, OUT only, the website, a paused line, the assistant off: out)"
has "$OUT" "  the client index: 12 row(s)" "S1: the index"
has "$OUT" "  numbers read: 13 of 13 (the most recent first)" "S1: every number read"
has "$OUT" "$WHO" "S1: who each number is"
has "$OUT" "$WHOS" "S1: on sales"
has "$OUT" "    support: one client: 2" "S1: on support"
has "$OUT" "    account: one client: 1" "S1: on accounts"
has "$OUT" "$STS" "S1: the standings on sales (the index's lead flag; a failed and a malformed read unknown)"
has "$OUT" "$STU" "S1: on support (code 6 other)"
has "$OUT" "$STA" "S1: on accounts, unknown"
has "$OUT" '  services reads that gave no well-formed answer: 2 — "unknown", as the worker would make them' "S1: the failed reads"
has "$OUT" '  "with Part U" is what the assistant is told once Part U is switched on; "without", what it is told now' "S1: which column is now"
has "$OUT" "  sales (9 chat(s) with one identified client):" "S1: sales judged"
for l in "$P1" "$P2" "$P3" "$P4"; do has "$OUT" "$l" "S1: a posture: ${l#    }"; done
for l in "$L1" "$L2" "$L3" "$L4" "$L5" "$L6" "$L7"; do has "$OUT" "$l" "S1: a Status line: ${l#    }"; done
has "$OUT" "$V1" "S1: the Service line gone (sign-up)"; has "$OUT" "$V2" "S1: the Service line gone (live)"
has "$OUT" "$FD" "S1: F-D and the welcome back counted"
has "$OUT" "$W5" "S1: support's service lines"
has "$OUT" "$REQ" "S1: the requests (each path once)"
has "$OUT" "  N-SU4: 12 chat(s) judged; 1 paying client(s) no longer called a prospect; 1 former customer(s) welcomed back instead of a sign-up in progress" "S1: for the owner"
has "$OUT" "== done: every reading made — send the log ==" "S1: every reading made"
check "$(gets)|$(notget)" "24|0" "S1: uCRM asked 24 GETs and nothing else"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")|$(grep -E ' php .*-- ' "$SB/docker.log" | grep -c -- '-u 1000:1000')" "1|1" "S1: the reader run once, as the book's owner"
privacy "$OUT" "S1"
check "$(snap)" "$BEFORE" "S1: the plugin's files and the book unchanged"
check "$(rowsdump)" "$ROWS0" "S1: the book's rows unchanged"
check "$(leftover)" 0 "S1: no copy left"
check "$(stat -c %a "$LOGF")|$(stat -c %a "$SB/logs")" "600|700" "S1: the log 600 in a folder of 700"
check "$(sed '/^The log: /d' <<< "$OUT")" "$LOGT" "S1: the log is the terminal"

# ── S2, S3: the options ──────────────────────────────────────────────────────────────────────────────────────────────
scen S2 "--days 1" 4
run_wrap "$WRAP" --days 1
check "$RC" 0 "S2: exit 0"
has "$OUT" "  16 chat(s) with a message from the customer; 13 number(s)" "S2: n401's support chat (50 h ago) out"
has "$OUT" '    "Existing customer" → "In our billing system": 1' "S2: support's one chat"
has "$OUT" '  without Part U: 0 as words, 1 as "status N", 0 another way · with it: 0 as words, 1 as "status N", 0 another way' "S2: support's service lines"

scen S3 "--numbers 3" 4
run_wrap "$WRAP" --numbers 3
check "$RC" 0 "S3: exit 0 (a stated sample)"
has "$OUT" "  numbers read: 3 of 13 (the most recent first) — the rest not read: 10 number(s), 10 chat(s)" "S3: the rest named"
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

# ── S6–S9: the switches and the prompt's mode ───────────────────────────────────────────────────────────────────────
scen S6 "Part U on" 5
build u-on; run_wrap "$WRAP"
check "$RC" 0 "S6: exit 0"
has "$OUT" "  Part U (customer_standing_enabled): ON — its controls: an in-memory \"1\" reads on, \"0\" reads off" "S6: Part U ON"
has "$OUT" '  "with Part U" is what the assistant is told now (Part U reads ON); "without", what it was told before' "S6: the column that is now"
has "$OUT" "$P3" "S6: the same transitions"
has "$OUT" "  N-SU1: Part U reads ON; Part E reads off" "S6: for the owner"

scen S7 "Part E on" 3
build e-on; run_wrap "$WRAP"
has "$OUT" "  Part E (existing_customer_enabled): ON — AC-O2 (a), 31 Dec, keeps it OFF: send the log before anything else" "S7: Part E ON, in words"
has "$OUT" "  N-SU1: Part U reads off; Part E reads ON (AC-O2 (a) keeps it off)" "S7: for the owner"
privacy "$OUT" "S7"

scen S8 "override mode with custom text" 6
build override; run_wrap "$WRAP"
check "$RC" 0 "S8: exit 0"
has "$OUT" "  the prompt's mode: override, custom text set (not printed) — OVERRIDE WITH CUSTOM TEXT: no posture is sent on sales, so only the Status line changes (N-SU4 shows it)" "S8: named"
has "$OUT" "all hold (no posture is expected: override mode)" "S8: the controls expect no posture"
has "$OUT" "    no posture → no posture: 9" "S8: no posture either way"
has "$OUT" "$L4" "S8: the Status line still changes"
privacy "$OUT" "S8"

scen S9 "an outside assistant" 2
build shopbot; run_wrap "$WRAP"
has "$OUT" "  an outside assistant (shopbot_ai_url): SET — replies come from it, and it is sent no standing (lib/ShopBotPayload.php)" "S9: named"
privacy "$OUT" "S9"

# ── S10–S16: the data ────────────────────────────────────────────────────────────────────────────────────────────────
scen S10 "the registry off" 3
build registry-off; run_wrap "$WRAP"
has "$OUT" "  the channel registry (multi_number_channels_enabled): off — a line's id is its role" "S10: named"
has "$OUT" "  17 chat(s) with a message from the customer; 11 number(s) on the three roles' lines; on other lines, not a WhatsApp role and not read (sales-001: 1 · sales-003: 1 · sales-009: 1 · support-002: 1 · web: 1)" "S10: only the three ids are roles"
check "$RC" 0 "S10: exit 0"

scen S11 "no client index" 5
build no-index; run_wrap "$WRAP"
has "$OUT" "  the client index: EMPTY OR ABSENT in the copy — every number was looked up in uCRM" "S11: named"
has "$OUT" "$WHO" "S11: the same people, through uCRM"
has "$OUT" "  sales:   existing: 3 · former: 1 · lead: 1 · registered: 2 · unknown: 2" "S11: n419 registered (no index flag)"
check "$(gets)|$(notget)" "35|0" "S11: 35 GETs"
check "$RC" 0 "S11: exit 0"

scen S12 "the registry on, no wa_channels" 3
build no-channels; run_wrap "$WRAP"
has "$OUT" "  NOT READ — the channel registry is on and the book has no wa_channels table: no line's role can be read" "S12: NOT READ"
has "$OUT" "  INCONCLUSIVE — no chat with one identified client was read: no standing can be shown" "S12: nothing judged"
check "$RC" 3 "S12: exit 3"

scen S13 "a number too short to look up" 4
build short; run_wrap "$WRAP"
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client: 11 · several clients: 1 · no client: 1 · look-up failed: 1" "S13: counted"
has "$OUT" "  PARTIAL — 1 look-up(s) failed (uCRM not answering, or a number too short): those chats are not judged" "S13: PARTIAL"
has "$OUT" "$STS" "S13: the rest judged"
check "$RC" 3 "S13: exit 3"

scen S14 "no message from a customer in the period" 4
build quiet; run_wrap "$WRAP"
has "$OUT" "  0 chat(s) with a message from the customer; 0 number(s) on the three roles' lines" "S14: none"
has "$OUT" "  INCONCLUSIVE — no number on the three roles' lines wrote in during the period: nothing below can be judged" "S14: never 0"
has "$OUT" "  N-SU4: INCONCLUSIVE (no identified client)" "S14: N-SU4 too"
check "$RC" 3 "S14: exit 3"

scen S15 "the South Sudan profile" 4
build south; run_wrap "$WRAP"
has "$OUT" "  the tenant profile: south-sudan — NOTE: Part U acts on Uganda only" "S15: named"
has "$OUT" "  Part U (customer_standing_enabled): off — its controls: an in-memory \"1\" reads OFF, \"0\" reads off" "S15: the control"
has "$OUT" "  INCONCLUSIVE — Part U's controls do not hold: switched on, it would not act on this install (the tenant gate), so a reading of off or on proves nothing" "S15: INCONCLUSIVE"
check "$RC" 3 "S15: exit 3"

scen S16 "uCRM answers 500" 5
build down; run_wrap "$WRAP"
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client: 10 · several clients: 1 · no client: 2" "S16: the index still names them"
has "$OUT" "  sales:   unknown: 8" "S16: every standing unknown"
has "$OUT" '  INCONCLUSIVE — no client'"'"'s services could be read on sales or support: every standing there is "unknown", which says nothing about Part U' "S16: INCONCLUSIVE"
check "$RC" 3 "S16: exit 3"
privacy "$OUT" "S16"
build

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
check "$RC" 3 "S23: exit 3 (without the profile, Part U's controls do not hold)"
privacy "$OUT" "S23"

scen S24 "a temporary folder too small for a copy" 4
mount -t tmpfs -o size=1m tmpfs "$SB/tinytmp" && chmod 1777 "$SB/tinytmp"
TMPD="$SB/tinytmp"; run_wrap "$WRAP"; TMPD=""
umount "$SB/tinytmp"
has "$OUT" "  the book's copy: NOT MADE — the container's temporary folder has too little space for a copy of the book" "S24: refused, room checked first"
has "$OUT" "  NOT READ — the book was not read" "S24: N-SU2 NOT READ"
check "$RC" 3 "S24: exit 3"
check "$(gets)" 0 "S24: uCRM never asked"
scen_close

# ── weakened copies of the reader ────────────────────────────────────────────────────────────────────────────────────
scen R "weakened copies of the reader" 21
mkcopy R1 php "    public function post(string \$path, array \$p = []): ?array { \$this->no(); return null; }" "" && run_wrap "$W"
caught R1 "$(yn 'does not hold to GET: post')" "the POST refusal dropped"
mkcopy R2 php '$strict = $tools->liveServices($cid, false);' '$strict = $tools->getCustomerServices($cid);' && run_wrap "$W"
caught R2 "$(ny "$STS")" "the lenient read for the standing"
mkcopy R3 php "if (\$role === 'account') { \$strict = null; \$legacy = null; \$standing = 'unknown'; }" "if (false) { }" && run_wrap "$W"
caught R3 "$(ny "$STA")" "accounts given a services read"
mkcopy R4 php "    if (\$withU) \$customer['standing'] = \$standing;" "    if (false) \$customer['standing'] = \$standing;" && run_wrap "$W"
caught R4 "$(ny "$P3")" "the standing never given to the prompt"
mkcopy R5 php "\$standing === 'existing' && \$b['status'] === LEGACY_STATUS[0]) bump(\$trans['all']" "\$standing === 'existing') bump(\$trans['all']" && run_wrap "$W"
caught R5 "$(ny "$FD")" "F-D counting every existing client"
mkcopy R6 php 'if ($i >= $cap ||' 'if ($i > $cap ||' && run_wrap "$W" --numbers 3
caught R6 "$(ny '  numbers read: 3 of 13')" "the cap off by one"
mkcopy R7 php "        if (isset(\$quiet[(string)\$c['channel']])) { bump(\$unmapped, safeChannel(\$c['channel']) . ' (the assistant is off there)'); continue; }" "" && run_wrap "$W"
caught R7 "$(ny "$CHATS")" "lines the assistant does not answer counted"
mkcopy R8 php "WHERE m.direction = 'in' AND m.sent_at >= ?" "WHERE m.direction = 'in' AND (m.sent_at >= ? OR 1)" && run_wrap "$W"
caught R8 "$(ny "$CHATS")" "the period ignored"
mkcopy R9 php "WHERE m.direction = 'in' AND m.sent_at >= ?" "WHERE (m.direction = 'in' OR 1) AND m.sent_at >= ?" && run_wrap "$W"
caught R9 "$(ny "$CHATS")" "messages OUT counted"
mkcopy R10 php 'if (array_key_exists($path, $this->cache)) { $this->memo++; return $this->cache[$path]; }' '' && run_wrap "$W"
caught R10 "$(ny "$REQ")" "each path asked again"
mkcopy R11 php "foreach (glob(\$copyDir . '/*') ?: [] as \$f) @unlink(\$f); @rmdir(\$copyDir);" '' && run_wrap "$W"
caught R11 "$(yn 'the reader left 1 copy folder(s)')" "the copy not removed by the reader"
mkcopy R12 php '$eOn = ExistingCustomer::on($config, $data);' '$eOn = !ExistingCustomer::on($config, $data);' && run_wrap "$W"
caught R12 "$(yn 'Part E (existing_customer_enabled): ON')" "Part E read wrongly"
build down; mkcopy R13 php 'if ($readable > 0 && $svcFail === $readable)' 'if (false)' && run_wrap "$W"; build
caught R13 "$([ "$RC" = 0 ] && echo yes || echo no)" "unknown everywhere taken for a reading"
build short; mkcopy R14 php "if ((\$kinds['look-up failed'] ?? 0) > 0) partly(" "if (false) partly(" && run_wrap "$W"; build
caught R14 "$([ "$RC" = 0 ] && echo yes || echo no)" "a failed look-up not PARTIAL"
mkcopy R15 php "'service mode'                   => 'THIS IS AN EXISTING DISHNET CUSTOMER (matched in our billing system).'," "'service mode'                   => 'THIS IS AN EXISTING DISHNET CUSTOMER (matched in our Billing system).'," && run_wrap "$W"
caught R15 "$(yn 'does not match its recorded sha256')" "a posture line altered"
mkcopy R16 php "    if (\$role === 'support' && \$svc !== null && !empty(\$svc['ok'])) \$ctx['services'] = \$svc['data'];" "" && run_wrap "$W"
caught R16 "$(yn 'support with Part U: the service lines')" "support given no services"
mkcopy R17 php "elseif (preg_match('/ — status -?[0-9]+(, active until [0-9-]{10})?\$/', \$l)) \$codes++;" "elseif (preg_match('/ — status -?[0-9]+\$/', \$l)) \$codes++;" && run_wrap "$W"
caught R17 "$(ny "$W5")" "a service line with an end date not read"
build south; mkcopy R18 php 'if (!$c1 || $c0) {' 'if (false) {' && run_wrap "$W"; build
caught R18 "$(ny "INCONCLUSIVE — Part U's controls do not hold")" "Part U's controls ignored"
build override; mkcopy R19 php "if (\$r['posture'] !== (\$override ? 'no posture' : \$expectPosture[\$s]))" "if (\$r['posture'] !== \$expectPosture[\$s])" && run_wrap "$W"; build
caught R19 "$(yn 'the controls (a made-up customer, every standing on sales and accounts, both legacy forms, support'"'"'s service lines): FAIL')" "the controls blind to override mode"
mkcopy R20 php "\$brainCfg['claude_api_key'] = '';" "" && run_wrap "$W"
caught R20 "$(yn 'the brain still reads a provider key')" "the provider key left in"
mkcopy R21 php "elseif ((\$id['data']['reason'] ?? '') === 'ambiguous') \$k = 'several clients';" "" && run_wrap "$W"
caught R21 "$(ny "$WHO")" "several clients taken for none"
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
if [ "$RC" != 1 ]; then ok "X5 caught (a root-owned book read, exit $RC)"; else bad "X5 NOT caught"; fi
mkcopy X6 sh '[[ "$DAYS" =~ ^([1-9]|[12][0-9]|30)$ ]] || refuse "--days takes a whole number from 1 to 30"' '' && run_wrap "$W" --days 31
if [ "$RC" != 1 ]; then ok "X6 caught (--days 31 passed on, exit $RC)"; else bad "X6 NOT caught"; fi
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
if [ "$RC" = 0 ]; then ok "X9 caught (NOT CLEAN with exit 0)"; else bad "X9 NOT caught (exit $RC)"; fi
scen_close

# ── the end ──────────────────────────────────────────────────────────────────────────────────────────────────────────
if [ -s "$SB/cnf" ]; then bad "commands the harness could not find: $(sort -u "$SB/cnf" | tr '\n' ' ')"; else ok "every command the harness ran was found"; fi
check "$(leftover)" 0 "no copy of the book left anywhere"
echo
echo "== harness: $PASS ok, $FAIL failed =="
[ "$FAIL" = 0 ] && echo "== ALL PASSED ==" || echo "== FAILURES =="
[ "$FAIL" = 0 ]
