#!/usr/bin/env bash
#
# run.sh — the harness for scripts/price-check-readings.{sh,php} (F-109-P1's count, root docs/07, the 5.18.109 entry,
# known limit 4), as root, from any folder. It leaves nothing behind. Run it ALONE: never beside a release suite pass
# or a rehearsal.
#
# A sandbox install: the INSTALLED plugin tree (5.18.109, git archive 3dceff8), its ucrm.json (its URL a listener that
# must never be asked), a data folder with kyc_config.json and a WAL-mode book built by build.php with the plugin's own
# migrations (fictitious records; planted PLANT_* strings, 07000003xx numbers and the fee's amount, which must never be
# printed), and a fake `docker` that runs `exec -u UID:GID -e K=V` through setpriv as uid 1000 and logs its arguments.
# Every expected line below was counted by hand from build.php's comments, never copied from the reader's output.
# Scenarios:
#   S1  the default run (--since 2026-12-05): every reading's lines — the period's first second at Kampala midnight,
#       both edges of both windows to the second, a failed send with no hand-over, a refusal with no conversation, the
#       older auto-reply apart, the assistant's rows by kind (only the main path's in the rate; a quotation block alone
#       apart), the holding reply exact, the rate as a range, the fee in the model's own words apart from a fee sentence
#       (not attributable) and from what code added after the model's recorded length, the fee never inside a bigger
#       number and counted once a reply; privacy; read-only (the plugin's files, the book's bytes and its rows unchanged, no -wal left with data,
#       uCRM never asked); no copy left; the log mode 600 = the terminal
#   S2  --since 2026-12-20          S3 wrong arguments           S4 a root-owned book
#   S5  no ai_security_events table          S6 an empty one           S7 no row of the assistant
#   S8  no reply the guard judged in window C: no rate there      S9 no amount, two amounts
#   S10 rows that do not decode or date, a list-shaped row       S11 a refusal without its hand-over: DIFFER
#   S12 no events table             S13 no hand-over of any reason          S14 30 days' hand-overs only (the prune)
#   S15 wa_messages without its metadata column                  S16 the installed holding reply changed
#   S17 a PHP warning: counted, never its text                   S18 the data directory: <plugin>/data refused,
#       ucrm.json's pluginDataDir used, none found refused       S19 a copy left by an interrupted run
#   S20 the mask (9 and 10 digits) and stderr                    S21 Ctrl-C while a copy exists
#   S22 the container cannot be asked                            S23 a copy folder the owner cannot remove
#   S24 a settings file the book's owner cannot read             S25 the reader's own constants altered
#   S26 a temporary folder too small for a copy (a 1 MB tmpfs)   S27 more hand-overs than verdicts: DIFFER
#   S28 the copy's folder 700 and the copy 600 (a probe copy of the reader that prints them)
#   S29 a verdict in one window whose hand-over is written in the next: no inverted range
# then weakened copies — each must be caught, and each run must reach the reader's last line (a crashed copy proves
# nothing): of the reader (R1–R35) and of the wrapper (X1–X12). The fake docker sets umask 022, as a container's own
# umask is: docker exec does not carry the wrapper's 077 into it, so R35 shows the copy's modes never rest on it.
#
# Every block declares how many assertions it makes, and a block that makes another number FAILS. A command the harness
# cannot find is recorded and FAILS at the end, and every helper must be defined before the first scenario.
#
# Date-bound by design: the reader's windows have fixed bounds (19 Dec and 30 Dec 2026), it reads hand-overs from 30
# days back and at most 90 days in all, so this harness runs only from 2026-12-30 17:16 UTC (after its last planted row)
# to 2027-01-03 20:00 UTC, while S1's period still lies inside the 30 days. It refuses outside them; after that its
# fixture's dates must be moved.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRCREPO="$(cd "$HERE/../../.." && pwd)"
COMMIT=3dceff8
PLUGIN=dishnet-hybrid-sudan
WRAP="$SRCREPO/scripts/price-check-readings.sh"; READ="$SRCREPO/scripts/price-check-readings.php"
[ "$(id -u)" = 0 ] || { echo "run as root (it drops to uid 1000 for the container's user)"; exit 2; }
command -v setpriv >/dev/null || { echo "setpriv is needed"; exit 2; }
git -C "$SRCREPO" cat-file -e "$COMMIT^{commit}" 2>/dev/null || { echo "this checkout lacks $COMMIT"; exit 2; }
NOW="$(date -u +%s)"
[ "$NOW" -ge "$(date -u -d '2026-12-30 17:16:00' +%s)" ] && [ "$NOW" -le "$(date -u -d '2027-01-03 20:00:00' +%s)" ] \
  || { echo "date-bound: this harness runs from 2026-12-30 17:16 UTC to 2027-01-03 20:00 UTC (the windows' fixed dates, the 30-day hand-overs)"; exit 2; }

SB="$(mktemp -d /tmp/pcrd-XXXXXX)"; chmod 755 "$SB"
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
hasre() { if grep -qE -- "$2" <<< "$1"; then ok "$3"; else bad "$3" "no match: $2"; fi; }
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
# the listener ucrm.json names: every request it is sent is logged, and none may come
PORT=$(( 20000 + RANDOM % 20000 ))
printf '%s\n' '<?php' 'file_put_contents(getenv("LISTEN_LOG"), ($_SERVER["REQUEST_METHOD"] ?? "?") . " " . ($_SERVER["REQUEST_URI"] ?? "?") . "\n", FILE_APPEND); http_response_code(500); echo "{}";' > "$SB/listener.php"
: > "$SB/listen.log"; chmod 666 "$SB/listen.log"
LISTEN_LOG="$SB/listen.log" php -S "127.0.0.1:$PORT" "$SB/listener.php" >/dev/null 2>&1 & LPID=$!
for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/probe" && break; sleep 0.1; done; : > "$SB/listen.log"
build() { php -d log_errors=0 "$HERE/build.php" "$P" "$D" "http://127.0.0.1:$PORT" "$@" >/dev/null || { echo "build.php failed"; exit 2; }
          chown -R 1000:1000 "$D" "$P/ucrm.json" "$P/.deployed-commit"; chmod 755 "$SB/plugins"; }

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
  local w="$1"; shift; rm -f "$SB/logs/"price-check-readings-*.log; : > "$SB/docker.log"
  OUT="$(PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_PC_TMP="${TMPD:-$SB/ctmp}" bash "$w" "$@" 2>&1 </dev/null)"; RC=$?
  LOGF="$(ls "$SB/logs/"price-check-readings-*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
}
leaks() {  # $1 = text: every planted string, fictitious number or amount it holds (the cat line excluded)
  local t; t="$(grep -v '^The log: ' <<< "$1")"; local leaked=""
  for s in $(grep -ohE 'PLANT_[A-Za-z0-9_]+' "$HERE/build.php" "$HERE/run.sh" | sort -u); do grep -qF "$s" <<< "$t" && leaked="$leaked $s"; done
  for s in 07000003 '222,333' 222333 '333,444' 333444 '<digits>' 127.0.0.1 "$PORT" 'passed it to our team' 'Kit prices' 'Regulatory Fee of'; do grep -qF -- "$s" <<< "$t" && leaked="$leaked $s"; done
  # the conversations' ids (101-111) and the customers' (4900-5011)
  grep -qE '(^|[^0-9.])(10[1-9]|11[01]|49[0-9]{2}|50(0[0-9]|1[01]))([^0-9]|$)' <<< "$t" && leaked="$leaked an-id"
  printf '%s' "${leaked:- none}"
}
privacy() { check "$(leaks "$1")" " none" "$2: nothing planted, no number, no amount, no message, no id"; }
ended() { grep -qE '^== done: ' <<< "$OUT"; }
leftover() { find "$SB/ctmp" -mindepth 1 -maxdepth 1 -name 'pc-readings-*' | wc -l | tr -cd '0-9'; }
dayline() { printf '  %s  %5s  %4s  %4s  %4s  %4s  %4s  %4s' "$@"; }
setmeta() {  # $1 = PHP statements on $u (ucrm.json, decoded): rewrites the sandbox's ucrm.json in place (its owner kept)
  php -r '$f = $argv[1]; $u = json_decode(file_get_contents($f), true); eval($argv[2]); file_put_contents($f, json_encode($u, JSON_UNESCAPED_SLASHES));' "$P/ucrm.json" "$1" \
    || { echo "setmeta failed"; exit 2; }
}
mkcopy() {  # $1 = id, $2 = which file (php|sh), then anchor/replacement pairs, each anchor exactly once; sets W
  local d="$SB/w-$1"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$READ" "$d/"; local f="$d/price-check-readings.$2" id="$1"; shift 2
  python3 -I -c 'import sys
s = open(sys.argv[1]).read(); p = sys.argv[2:]
assert p and len(p) % 2 == 0, "pairs"
for a, b in zip(p[0::2], p[1::2]):
    assert s.count(a) == 1, ("anchor", a[:60], s.count(a))
    s = s.replace(a, b)
open(sys.argv[1], "w").write(s)' "$f" "$@" || { bad "$id: the copy could not be made"; return 1; }
  W="$d/price-check-readings.sh"
}
caught() {  # $1 id, $2 yes|no, $3 what; a copy that did not reach its last line proves nothing
  if ! ended; then bad "$1 not staged (the copy did not reach its last line)"; elif [ "$2" = yes ]; then ok "$1 caught ($3)"; else bad "$1 NOT caught ($3)"; fi
}
yn() { if grep -qF -- "$1" <<< "$OUT"; then echo yes; else echo no; fi; }   # the copy's output holds this line
ny() { if grep -qF -- "$1" <<< "$OUT"; then echo no; else echo yes; fi; }   # the copy's output lacks this line
standin() {  # a stand-in reader beside a copy of the wrapper: 10- and 9-digit runs on stdout and on stderr; sets W
  local d="$SB/w-standin"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$d/"
  printf '%s\n' '<?php' 'echo "out 0700000399 PLANT_STDOUT\nout9 700000391\n"; fwrite(STDERR, "err 0700000398\nerr9 700000392\n"); echo "== done: stand-in ==\n"; exit(0);' > "$d/price-check-readings.php"
  W="$d/price-check-readings.sh"
}
# S21 and X7: a stand-in reader beside a wrapper that makes a copy folder, says so, and sleeps; the wrapper is started in a
# session of its own and the whole session gets SIGINT (a Ctrl-C) once the log shows the copy exists. A background job of
# this (non-interactive) shell starts with SIGINT ignored, and bash cannot undo that: the launcher restores its default
# before it execs the wrapper, as the owner's terminal would have it.
trapin() {  # $1 = the wrapper to copy; sets W
  local d="$SB/w-trap"; rm -rf "$d"; mkdir -p "$d"; cp "$1" "$d/price-check-readings.sh"
  printf '%s\n' '<?php' '$d = getenv("TMPDIR") . "/pc-readings-trap00000001"; @mkdir($d, 0700); touch($d . "/book.sqlite3"); echo "TRAPMARK\n"; sleep(30); echo "== done: stand-in ==\n";' > "$d/price-check-readings.php"
  W="$d/price-check-readings.sh"
}
trap_run() {  # runs $W, signals it, waits; sets TRAPLOG
  rm -f "$SB/logs/"price-check-readings-*.log
  PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_PC_TMP="$SB/ctmp" \
    python3 -I -c 'import os, signal, sys; signal.signal(signal.SIGINT, signal.SIG_DFL); os.setsid(); os.execvp(sys.argv[1], sys.argv[1:])' bash "$W" > "$SB/trap.out" 2>&1 < /dev/null & local sp=$!
  local n=0; until grep -qs TRAPMARK "$SB/logs/"price-check-readings-*.log || [ "$n" -ge 150 ]; do sleep 0.1; n=$((n + 1)); done
  kill -INT -- "-$sp" 2>/dev/null; wait "$sp" 2>/dev/null
  TRAPLOG="$(cat "$SB/logs/"price-check-readings-*.log 2>/dev/null)"
}
for f in ok bad check has hasnt hasre scen scen_close build snap rowsdump run_wrap leaks privacy ended leftover dayline setmeta \
         mkcopy caught yn ny standin trapin trap_run; do
  declare -F "$f" >/dev/null || { echo "harness: $f is not defined before the first scenario"; exit 2; }
done

build
SINCE=2026-12-05
TMPD=""
PCLINE="  the price check's verdicts (foreign:amount, total:mismatch, total:missing or placeholder) by the AI worker — each try it judged, a send that failed judged again: 10 · by window: A: 4 · B: 4 · C: 2 · in 6 conversation(s)"
HOLDLINE="  the holding reply, every cause: 13 · by window: A: 4 · B: 4 · C: 5 · by kind: reply: 12 · website chat: 1 · by channel: sales: 3 · sales-001: 2 · sales-003: 5 · support: 2 · web: 1"
OWNLINE="    in the model's own words (outside every fee sentence, or inside its recorded length; the price check saw these and let them through): 6 · by window: A: 1 · B: 1 · C: 4 · by channel: sales: 2 · sales-003: 4"
NOHAND="a send that failed and was judged again, one that failed every try, may not have gone through, was refused by the sending policy or met an opt-out (those hand over under their own reason, counted above), or a hand-over not stored"
CMPLINE="  against N-PC1 over the same span (the AI worker's price-check verdicts: 10): 9 hand-over(s) — 1 verdict(s) with no price-check hand-over: $NOHAND"
REPLINE="  of them replies the guard judged (the positive control, and the rate's denominator): 29 · by window: A: 6 · B: 10 · C: 13"

# ── S1 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S1 "the default run" 75
BEFORE="$(snap)"; BOOK0="$(sha256sum "$D/plugin.sqlite3" | cut -d' ' -f1)"; ROWS0="$(rowsdump)"; : > "$SB/listen.log"
run_wrap "$WRAP" --since "$SINCE"
check "$RC" 0 "S1: exit 0"
has "$OUT" "  installed commit 3dceff8 · the reader " "S1: the header"
has "$OUT" "  the reader's holding reply, colleague line and two fee sentences match their recorded lengths and sha256 prefixes, the sentences' patterns take their amounts, and its window bounds read" "S1: its constants checked"
has "$OUT" "  the tenant profile: uganda" "S1: the tenant"
has "$OUT" "  the installed holding reply is the reader's copy" "S1: the installed holding reply compared"
has "$OUT" "  the fee's amount: one amount, read from the three tax texts (never printed) — 3 of them one of the plugin's two fee sentences" "S1: the amount found, not printed"
has "$OUT" "  the book's copy: made and read, integrity ok" "S1: the copy"
has "$OUT" "  the table: 19 row(s), 19 record(s) · by event: other: 1 · quoted_floor: 2 · reply_blocked: 16" "S1: the guard's table, an unknown event as other"
has "$OUT" "  refusals in the period: 14 · by window: A: 5 · B: 5 · C: 4" "S1: refusals by window (the period's first second in, the second before it out; the windows' edges)"
has "$OUT" "    by category (a refusal may carry several): empty: 1 · foreign:amount: 7 · foreign:phone: 2 · other: 1 · placeholder: 1 · secret:api_key: 1 · total:mismatch: 2 · total:missing: 1" "S1: categories, one outside the shape as other"
has "$OUT" "    by kind: another only: 3 · the price check and another: 1 · the price check only: 10" "S1: by kind"
has "$OUT" "    by provider: ai_reply_worker: 11 · openai: 2 · other: 1 · by modality: other: 1 · text: 12 · voice: 1" "S1: provider and modality, outside their lists as other"
has "$OUT" "    by channel: (none): 1 · other: 1 · sales: 4 · sales-001: 1 · sales-003: 5 · support: 2" "S1: channels, a number as other"
has "$OUT" "$PCLINE" "S1: the AI worker's price-check verdicts (a refusal with no conversation in none)"
has "$OUT" "    by channel: sales: 3 · sales-001: 1 · sales-003: 5 · support: 1" "S1: the price check's by channel"
has "$OUT" "  the price check's refusals by the older auto-reply (provider openai or claude, never in the rate): 1 · by window: B: 1" "S1: the older auto-reply apart"
has "$OUT" "  Part K's floor in the period (N-PC6, below): 2" "S1: Part K's floor"
has "$OUT" "  read from 2026-12-05 00:00 Kampala" "S1: N-PC2 from the period's start"
hasnt "$OUT" "is read only from" "S1: no window cut (the period is inside the 30 days)"
has "$OUT" "  hand-overs, every reason: 16" "S1: hand-overs, every reason (one before the period, one not a hand-over, left out)"
has "$OUT" "  hand-overs for a send that failed every try, may not have gone through, was refused by the sending policy or met an opt-out (each under its own reason, never naming a category — a verdict may sit behind each): 3 · by window: B: 1 · C: 2" "S1: the hand-overs a verdict may sit behind"
has "$OUT" "  of them \"reply blocked by guard\": 11 · by window: A: 4 · B: 4 · C: 3 · by who queued it: ai_reply_worker: 9 · media_worker: 1 · other: 1" "S1: the guard's hand-overs (the prefix mid-string not one)"
has "$OUT" "    by category named in the reason: foreign:amount: 5 · foreign:phone: 2 · other: 1 · placeholder: 1 · secret:api_key: 1 · total:mismatch: 2 · total:missing: 1" "S1: the reasons' categories"
has "$OUT" "  of them naming one of the price check's categories: 9 · by window: A: 3 · B: 4 · C: 2" "S1: the price check's hand-overs"
has "$OUT" "$CMPLINE" "S1: the cross-check: the failed send's verdict has no hand-over"
has "$OUT" "  the assistant's rows in the period: 40 · by kind: YES reply: 1 · caption: 1 · fixed reply: 1 · hand-over line: 1 · quotation block: 3 · reply: 29 · unclassified: 1 · voice-note acknowledgement: 1 · website chat: 2" "S1: the assistant's rows by kind (a colleague's and inbound rows not among them; the block alone apart)"
has "$OUT" "$REPLINE" "S1: the replies the guard judged"
has "$OUT" "$HOLDLINE" "S1: the holding reply exact (a newline kept, an extra sentence not), the website chat's apart"
has "$OUT" "== N-PC4 — the rate over the replies the guard judged, by window, from 2026-12-05 00:00 Kampala: between the refused replies sent (hand-overs) and every verdict ==" "S1: N-PC4's span"
has "$OUT" "  A before O-9 (19 Dec 15:39 UTC): between 50.0 % (3 refused repl(ies) sent: the hand-overs) and 66.7 % (4 verdict(s), retries included) of 6 replies judged" "S1: rate A, a range"
has "$OUT" "  B O-9 to 5.18.109's copy (30 Dec 14:56:13 UTC): between 40.0 % (4 refused repl(ies) sent: the hand-overs) and 40.0 % (4 verdict(s), retries included) of 10 replies judged" "S1: rate B"
has "$OUT" "  C since 5.18.109's copy: between 15.4 % (2 refused repl(ies) sent: the hand-overs) and 15.4 % (2 verdict(s), retries included) of 13 replies judged" "S1: rate C (the blocks alone not in it; a model reply beginning with the colleague line in it)"
has "$OUT" "  replies naming the fee's amount: 10 · by window: A: 1 · B: 2 · C: 7" "S1: every reply naming the amount"
has "$OUT" "$OWNLINE" "S1: the model's own words (no comma counted; a bigger number either side not; once a reply; inside its recorded length)"
has "$OUT" "    only inside a fee sentence — the plugin's (the kit note or the quotation's tax line, added after the guard) or the model repeating its PRICES fact, which cannot be told apart: 3 · by window: B: 1 · C: 2" "S1: the fee sentence, not attributable (O-9's, Part FW's, the model's repetition)"
has "$OUT" "    only in what code added after the model's recorded length: 1 · by window: C: 1" "S1: code's part under the full layout"
has "$OUT" "  in the period: 2 · by window: B: 1 · C: 1" "S1: N-PC6"
has "$OUT" "$(dayline 2026-12-05 1 1 1 1 1 0 0)" "S1: 5 Dec Kampala (21:00 UTC on the 4th)"
has "$OUT" "$(dayline 2026-12-10 2 2 3 3 2 0 0)" "S1: 10 Dec (a refusal whose send failed has no hand-over)"
has "$OUT" "$(dayline 2026-12-11 1 0 0 0 0 1 0)" "S1: 11 Dec"
has "$OUT" "$(dayline 2026-12-19 2 2 2 1 1 0 0)" "S1: 19 Dec"
has "$OUT" "$(dayline 2026-12-24 1 0 0 0 0 0 0)" "S1: 24 Dec (an extra sentence is no holding reply)"
has "$OUT" "$(dayline 2026-12-25 1 1 1 1 1 0 0)" "S1: 25 Dec (22:30 UTC on the 24th)"
has "$OUT" "$(dayline 2026-12-26 0 0 0 0 0 0 1)" "S1: 26 Dec (Part K)"
has "$OUT" "$(dayline 2026-12-28 1 0 1 0 0 0 0)" "S1: 28 Dec (the older auto-reply outside the AI worker's column)"
has "$OUT" "$(dayline 2026-12-30 14 6 5 3 3 4 1)" "S1: 30 Dec"
hasnt "$OUT" "  2026-12-04 " "S1: no day before the period"
has "$OUT" "  N-PC1: the price check judged 10 of the AI worker's tries a refusal in the period (A: 4 · B: 4 · C: 2), in 6 conversation(s); every refusal of the guard: 14" "S1: for the owner, N-PC1"
has "$OUT" "  N-PC2: 9 refused replies sent, each handed over, since 2026-12-05 00:00 Kampala (A: 3 · B: 4 · C: 2); N-PC1's verdicts over the same span: 10" "S1: for the owner, N-PC2"
has "$OUT" "  N-PC3: the holding reply was sent 13 time(s) in the period (A: 4 · B: 4 · C: 5), every cause; replies the guard judged: 29" "S1: for the owner, N-PC3"
has "$OUT" "  N-PC4: A 50.0–66.7 % of 6 · B 40.0–40.0 % of 10 · C 15.4–15.4 % of 13" "S1: for the owner, N-PC4"
has "$OUT" "  N-PC5: the fee's amount in the model's own words of 6 sent replies (A: 1 · B: 1 · C: 4); only inside a fee sentence (not attributable): 3; only in what code added: 1" "S1: for the owner, N-PC5"
has "$OUT" "  N-PC6: Part K replaced a figure 2 time(s) (B: 1 · C: 1)" "S1: for the owner, N-PC6"
has "$OUT" "== done: every reading made — send the log ==" "S1: every reading made"
has "$OUT" "== exit 0 ==" "S1: the exit in the log"
hasnt "$OUT" "PARTIAL" "S1: nothing partial"
privacy "$OUT" "S1"
privacy "$LOGT" "S1 (the log)"
check "$(snap)" "$BEFORE" "S1: the plugin's files unchanged (its tree, the settings, ucrm.json)"
check "$(sha256sum "$D/plugin.sqlite3" | cut -d' ' -f1)" "$BOOK0" "S1: the book's bytes unchanged"
check "$(rowsdump)" "$ROWS0" "S1: the book's rows unchanged (read through any -wal)"
check "$( [ ! -s "$D/plugin.sqlite3-wal" ] && echo empty || echo has-data)" empty "S1: no -wal with data beside the book"
check "$(wc -l < "$SB/listen.log" | tr -cd '0-9')" 0 "S1: uCRM never asked (its listener logged nothing)"
check "$(leftover)" 0 "S1: no copy left"
check "$(stat -c %a "$LOGF")" 600 "S1: the log mode 600"
check "$(stat -c %a "$SB/logs")" 700 "S1: its folder mode 700"
check "$(grep -v '^The log: ' <<< "$OUT" | sed '/^$/d')" "$(sed '/^$/d' <<< "$LOGT")" "S1: the log is the terminal"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 1 "S1: the reader run once"
check "$(grep -E ' php .*-- ' "$SB/docker.log" | grep -c -- '-u 1000:1000')" 1 "S1: as the book's owner"
has "$(cat "$SB/docker.log")" "DN_DATA_DIR=$D " "S1: the data directory found beside the plugin"
hasnt "$(cat "$SB/docker.log")" "222,333" "S1: no amount on a command line"
check "$(grep -cE '^  2026-12-(0[5-9]|[12][0-9]|30) ' <<< "$OUT")" 26 "S1: one line a day, 5 Dec to 30 Dec"
has "$OUT" "$(dayline 2026-12-27 1 1 1 1 1 0 0)" "S1: 27 Dec (a holding reply with no refusal, and one refusal with no conversation)"
has "$OUT" "$(dayline 2026-12-21 1 0 0 0 0 1 0)" "S1: 21 Dec (the fee without its comma)"
has "$OUT" "$(dayline 2026-12-29 1 0 0 0 0 0 0)" "S1: 29 Dec (a bigger number on the right, and one with a digit after)"

# ── S2 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S2 "--since 2026-12-20" 6
run_wrap "$WRAP" --since 2026-12-20
check "$RC" 0 "S2: exit 0"
has "$OUT" "  window(s) outside the period: A — not read, and never counted as 0" "S2: A outside, said"
has "$OUT" "  A before O-9 (19 Dec 15:39 UTC): outside the period" "S2: no rate for A"
has "$OUT" "  the price check's verdicts (foreign:amount, total:mismatch, total:missing or placeholder) by the AI worker — each try it judged, a send that failed judged again: 5 · by window: B: 3 · C: 2 · in 4 conversation(s)" "S2: only the period's (O-9 itself before 20 Dec Kampala)"
hasnt "$OUT" "  2026-12-19 " "S2: the days from the 20th"
privacy "$OUT" "S2"

# ── S3: wrong arguments ──────────────────────────────────────────────────────────────────────────────────────────────
scen S3 "wrong arguments" 12
for a in "--since 2020-01-01" "--since $(date -u -d '+3 days' +%F)" "--since 2026-02-30" "--since x" "--until 2026-12-01" "--since $SINCE --since $SINCE"; do
  # shellcheck disable=SC2086
  run_wrap "$WRAP" $a
  check "$RC" 1 "S3: refused: $a"
  check "$(ls "$SB/logs/"price-check-readings-*.log 2>/dev/null | wc -l)" 0 "S3: no log made: $a"
done

# ── S4: a root-owned book ────────────────────────────────────────────────────────────────────────────────────────────
scen S4 "a root-owned book" 3
chown 0:0 "$D/plugin.sqlite3"; run_wrap "$WRAP" --since "$SINCE"; chown 1000:1000 "$D/plugin.sqlite3"
check "$RC" 1 "S4: refused"
has "$OUT" "the book is root's — this script never runs the reader as root" "S4: the reason"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S4: the reader never run"

# ── S5: no ai_security_events table ──────────────────────────────────────────────────────────────────────────────────
scen S5 "no ai_security_events table" 8
build no-guard; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  INCONCLUSIVE — the book has no ai_security_events table: no guard event was ever stored there, or they are stored elsewhere — never read as none" "S5: INCONCLUSIVE"
has "$OUT" "  N-PC4: NOT READ (above)" "S5: no rate"
has "$OUT" "  N-PC6: NOT READ (above)" "S5: no floor count"
has "$OUT" "  N-PC2: 9 refused replies sent, each handed over, since 2026-12-05 00:00 Kampala (A: 3 · B: 4 · C: 2)" "S5: the hand-overs still read"
hasnt "$OUT" "N-PC1's verdicts over the same span" "S5: no comparison with a reading not made"
has "$OUT" "$(dayline 2026-12-30 14 6 - - 3 4 -)" "S5: the columns not read show -, never 0"
check "$RC" 3 "S5: exit 3"
privacy "$OUT" "S5"

# ── S6: an empty ai_security_events table ────────────────────────────────────────────────────────────────────────────
scen S6 "an empty ai_security_events table" 5
build empty-guard; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  INCONCLUSIVE — the table holds no row at all: nothing says the guard ever stored a refusal here" "S6: INCONCLUSIVE, never none"
has "$OUT" "  N-PC6: NOT READ (above)" "S6: no floor count of 0"
has "$OUT" "  N-PC4: NOT READ (above)" "S6: no rate"
check "$RC" 3 "S6: exit 3"
privacy "$OUT" "S6"

# ── S7: no row of the assistant ──────────────────────────────────────────────────────────────────────────────────────
scen S7 "no row of the assistant" 5
build no-replies; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  INCONCLUSIVE — no reply the guard judged in the period: nothing shows this is where the assistant's replies are stored" "S7: INCONCLUSIVE"
has "$OUT" "  N-PC4: NOT READ (above)" "S7: no rate"
has "$OUT" "  N-PC5: NOT READ (above)" "S7: no fee count"
check "$RC" 3 "S7: exit 3"
privacy "$OUT" "S7"

# ── S8: no reply the guard judged in window C ────────────────────────────────────────────────────────────────────────
scen S8 "no reply the guard judged in window C" 4
build no-c-replies; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  C since 5.18.109's copy: no reply the guard judged in it — no rate (2 refused repl(ies) sent, 2 verdict(s))" "S8: no rate for C, never 0 %"
has "$OUT" "  N-PC4: A 50.0–66.7 % of 6 · B 40.0–40.0 % of 10 · C no replies" "S8: for the owner"
check "$RC" 0 "S8: exit 0 (a window with no reply is a finding)"
privacy "$OUT" "S8"

# ── S9: no amount, two amounts ───────────────────────────────────────────────────────────────────────────────────────
scen S9 "no amount, two amounts" 8
build no-amount; run_wrap "$WRAP" --since "$SINCE"
has "$OUT" "  the fee's amount: no amount in the three tax texts" "S9: none found"
has "$OUT" "$(dayline 2026-12-30 14 6 5 3 3 - 1)" "S9: the fee's column -, the others read"
has "$OUT" "  NOT READ — the fee's amount could not be read from the three tax texts (no amount in the three tax texts)" "S9: N-PC5 NOT READ, never 0"
check "$RC" 3 "S9: exit 3"
build two-amounts; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  the fee's amount: 2 different amounts in the three tax texts" "S9: two found"
has "$OUT" "  N-PC5: NOT READ (the fee's amount)" "S9: N-PC5 NOT READ"
check "$RC" 3 "S9: exit 3"
privacy "$OUT" "S9"

# ── S10: rows that do not decode or date ─────────────────────────────────────────────────────────────────────────────
scen S10 "rows that do not decode or date, a list-shaped row" 10
build odd; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  the table: 24 row(s), 22 record(s), 3 that do not decode · by event: other: 1 · quoted_floor: 2 · reply_blocked: 19" "S10: a list row expanded, three that do not decode"
has "$OUT" "  the price check's verdicts (foreign:amount, total:mismatch, total:missing or placeholder) by the AI worker — each try it judged, a send that failed judged again: 12 · by window: A: 5 · B: 4 · C: 3 · in 7 conversation(s)" "S10: the list row's two events counted"
has "$OUT" "  records with no readable time (not counted below): 1" "S10: the undated one said"
has "$OUT" "  PARTIAL — 4 record(s) could not be dated or decoded" "S10: N-PC1 PARTIAL"
has "$OUT" "  hand-overs, every reason: 17 (and 1 with no readable time, not counted) · 1 whose payload does not decode" "S10: N-PC2's undated and undecodable"
has "$OUT" "  PARTIAL — 2 hand-over(s) could not be dated or decoded" "S10: N-PC2 PARTIAL"
has "$OUT" "the assistant's rows in the period: 40 (and 1 with no readable time, not counted)" "S10: N-PC3's undated"
has "$OUT" "  PARTIAL — 1 row(s) could not be dated" "S10: N-PC3 PARTIAL"
check "$RC" 3 "S10: exit 3"
privacy "$OUT" "S10"

# ── S11: a refusal without its hand-over ─────────────────────────────────────────────────────────────────────────────
scen S11 "a refusal without its hand-over" 5
build esc-gap; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  against N-PC1 over the same span (the AI worker's price-check verdicts: 10): 8 hand-over(s) — 2 verdict(s) with no price-check hand-over: $NOHAND" "S11: the difference said"
has "$OUT" "  N-PC2: 8 refused replies sent, each handed over, since 2026-12-05 00:00 Kampala (A: 3 · B: 4 · C: 1); N-PC1's verdicts over the same span: 10" "S11: for the owner"
has "$OUT" "$(dayline 2026-12-30 14 6 5 3 2 4 1)" "S11: the day's hand-over column apart from the verdicts'"
check "$RC" 0 "S11: fewer hand-overs is a finding, not a failure to read"
privacy "$OUT" "S11"

# ── S12: no events table ─────────────────────────────────────────────────────────────────────────────────────────────
scen S12 "no events table" 7
build no-events; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  NOT READ — the book has no events table" "S12: NOT READ"
has "$OUT" "  N-PC1: the price check judged 10 of the AI worker's tries a refusal" "S12: the guard's table still read"
has "$OUT" "$(dayline 2026-12-30 14 6 5 3 - 4 1)" "S12: the hand-over column -"
has "$OUT" "  the hand-overs were not read (N-PC2): only the upper bound, every verdict, is given" "S12: the rate's lower bound not claimed"
has "$OUT" "  A before O-9 (19 Dec 15:39 UTC): at most 66.7 % (4 verdict(s), retries included) of 6 replies judged" "S12: the upper bound alone"
check "$RC" 3 "S12: exit 3"
privacy "$OUT" "S12"

# ── S13: no hand-over of any reason ──────────────────────────────────────────────────────────────────────────────────
scen S13 "an events table with no hand-over of any reason" 5
build no-handovers; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  N-PC4: A at most 66.7 % of 6 · B at most 40.0 % of 10 · C at most 15.4 % of 13" "S13: the upper bound alone"
has "$OUT" "  INCONCLUSIVE — no hand-over of any reason in what was read: nothing shows this table is the one the hand-overs are written to" "S13: INCONCLUSIVE, never 0"
has "$OUT" "  N-PC2: INCONCLUSIVE (no hand-over of any reason)" "S13: for the owner"
check "$RC" 3 "S13: exit 3"
privacy "$OUT" "S13"

# ── S14: the 30 days the plugin keeps hand-overs ─────────────────────────────────────────────────────────────────────
scen S14 "hand-overs read from 30 days back only" 8
S40="$(TZ=Africa/Kampala date -d "@$(( NOW - 40 * 86400 ))" +%F)"; OLDDAY="$(TZ=Africa/Kampala date -d "@$(( NOW - 35 * 86400 ))" +%F)"
build "old=$OLDDAY"; run_wrap "$WRAP" --since "$S40"; build
hasre "$OUT" "^  read from 20[0-9-]{8} [0-9]{2}:[0-9]{2} Kampala — the plugin deletes a done event 30 days after it was processed, so the hand-overs before then are NOT READ, never 0\$" "S14: the horizon said"
hasre "$OUT" "^  window A is read only from 20[0-9-]{8} [0-9]{2}:[0-9]{2} Kampala\$" "S14: window A cut, said"
hasre "$OUT" "^  against N-PC1 over the same span \\(the AI worker's price-check verdicts: [0-9]+\\): [0-9]+ hand-over\\(s\\) — 1 verdict\\(s\\) with no price-check hand-over: a send that failed and was judged again, " "S14: compared over the same span (the old verdict outside it; its counts move with the 30 days)"
hasre "$OUT" "^  $OLDDAY +[0-9]+ +[0-9]+ +1 +1 +- +[0-9]+ +[0-9]+\$" "S14: the old day's hand-over column -, its refusal counted"
has "$OUT" "  the price check's verdicts (foreign:amount, total:mismatch, total:missing or placeholder) by the AI worker — each try it judged, a send that failed judged again: 13 ·" "S14: N-PC1 keeps the old verdict (never pruned)"
hasre "$OUT" "^  A before O-9 \\(19 Dec 15:39 UTC\\) \\(from 20[0-9-]{8} [0-9:]{5} Kampala\\): between " "S14: window A's rate from the horizon only"
check "$RC" 0 "S14: exit 0"
privacy "$OUT" "S14"

# ── S15: wa_messages without its metadata column ─────────────────────────────────────────────────────────────────────
scen S15 "wa_messages without its metadata column" 5
build bad-columns; run_wrap "$WRAP" --since "$SINCE"; build
hasre "$OUT" "^  NOT READ — PDOException at line [0-9]+ \(its text is not printed\)\$" "S15: N-PC3 NOT READ, the error's text not printed"
has "$OUT" "  N-PC3: STOPPED (PDOException, above)" "S15: for the owner"
has "$OUT" "$(dayline 2026-12-30 - - 5 3 3 - 1)" "S15: the replies' columns -, the guard's read"
check "$RC" 3 "S15: exit 3"
privacy "$OUT" "S15"

# ── S16: the installed holding reply changed ─────────────────────────────────────────────────────────────────────────
scen S16 "the installed holding reply changed" 3
cp "$P/lib/ReplyPrivacyGuard.php" "$SB/rpg.keep"; sed -i 's/someone will get back to you shortly\./someone will get back to you soon./' "$P/lib/ReplyPrivacyGuard.php"
run_wrap "$WRAP" --since "$SINCE"; cp "$SB/rpg.keep" "$P/lib/ReplyPrivacyGuard.php"; chown 1000:1000 "$P/lib/ReplyPrivacyGuard.php"
hasre "$OUT" "^  NOTE: the installed holding reply differs from the reader's copy \(installed 114 bytes, sha256 [0-9a-f]{4} [0-9a-f]{4} [0-9a-f]{4}\): N-PC3 counts the installed text\$" "S16: the difference said"
has "$OUT" "  the holding reply, every cause: 0 ·" "S16: counted by the installed text"
privacy "$OUT" "S16"

# ── S17: a PHP warning ───────────────────────────────────────────────────────────────────────────────────────────────
scen S17 "a PHP warning: counted, never its text" 4
mkcopy S17 php "line('  the book\\'s copy: ' ." "trigger_error('PLANT_WARNTEXT', E_USER_WARNING); line('  the book\\'s copy: ' ." && run_wrap "$W" --since "$SINCE"
hasre "$OUT" "^  \(a PHP notice or warning at line [0-9]+ of Standard input code — its text is not printed\)\$" "S17: counted and placed"
has "$OUT" "1 PHP notice(s) — send the log ==" "S17: in the last line"
check "$RC" 3 "S17: exit 3"
privacy "$OUT" "S17"

# ── S18: the data directory ──────────────────────────────────────────────────────────────────────────────────────────
scen S18 "the data directory: <plugin>/data refused, pluginDataDir used, none found refused" 8
mkdir -p "$P/data"; cp "$D/plugin.sqlite3" "$P/data/plugin.sqlite3"; chown -R 1000:1000 "$P/data"
setmeta "\$u['pluginDataDir'] = '$P/data';"; run_wrap "$WRAP" --since "$SINCE"
check "$RC" 1 "S18: <plugin>/data refused"
has "$OUT" "the plugin's data directory could not be found beside the plugin" "S18: its reason"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S18: the reader never run on the stray store"
mv "$D" "$SB/pdd"; setmeta "\$u['pluginDataDir'] = '$SB/pdd';"; run_wrap "$WRAP" --since "$SINCE"; mv "$SB/pdd" "$D"
check "$RC" 0 "S18: ucrm.json's pluginDataDir used (the folder beside the plugin absent)"
has "$(cat "$SB/docker.log")" "DN_DATA_DIR=$SB/pdd " "S18: the reader given it"
rm -rf "${P:?}/data"; build; mv "$D" "$SB/dmoved"; run_wrap "$WRAP" --since "$SINCE"; mv "$SB/dmoved" "$D"
check "$RC" 1 "S18: no data directory found: refused"
has "$OUT" "the plugin's data directory could not be found beside the plugin" "S18: its reason"
check "$(ls "$SB/logs/"price-check-readings-*.log 2>/dev/null | wc -l)" 0 "S18: no log made"

# ── S19: a copy left by an interrupted run ───────────────────────────────────────────────────────────────────────────
scen S19 "a copy left by an interrupted run" 4
mkdir -p "$SB/ctmp/pc-readings-0123456789ab"; : > "$SB/ctmp/pc-readings-0123456789ab/book.sqlite3"; chown -R 1000:1000 "$SB/ctmp/pc-readings-0123456789ab"
run_wrap "$WRAP" --since "$SINCE"
has "$OUT" "  NOTE: 1 copy folder(s) left by an interrupted earlier run were removed" "S19: swept before"
has "$LOGT" "  NOTE: 1 copy folder(s) left by an interrupted earlier run were removed" "S19: in the log too"
check "$(leftover)" 0 "S19: none left"
check "$RC" 0 "S19: exit 0"

# ── S20: the mask and stderr ─────────────────────────────────────────────────────────────────────────────────────────
scen S20 "the mask (9 and 10 digits) and the reader's stderr" 6
standin; run_wrap "$W"
has "$OUT" "out <digits> PLANT_STDOUT" "S20: stdout masked"
has "$OUT" "out9 <digits>" "S20: 9 digits masked"
has "$OUT" "err <digits>" "S20: stderr masked"
has "$OUT" "err9 <digits>" "S20: 9 digits on stderr masked"
has "$LOGT" "err9 <digits>" "S20: stderr in the log"
hasnt "$OUT$LOGT" "70000039" "S20: no digits anywhere"

# ── S21: Ctrl-C on the wrapper while a reader holds a copy ───────────────────────────────────────────────────────────
scen S21 "Ctrl-C while a copy exists" 3
trapin "$WRAP"; trap_run
check "$(leftover)" 0 "S21: the trap swept the copy"
hasnt "$TRAPLOG" "== done: stand-in" "S21: the reader was stopped before its end"
has "$TRAPLOG" "TRAPMARK" "S21: the copy existed when the signal came"

# ── S22: the container cannot be asked ──────────────────────────────────────────────────────────────────────────────
scen S22 "the container cannot be asked whether a copy is left" 4
: > "$SB/dockerfail-sh"; run_wrap "$WRAP" --since "$SINCE"; rm -f "$SB/dockerfail-sh"
has "$OUT" "  NOTE: the container's /tmp could not be checked for a copy left by an earlier run" "S22: before"
has "$OUT" "== NOT CLEAN: a copy of the book may remain in the container's $SB/ctmp (it could not be checked) — send the log ==" "S22: after, never taken for nothing left"
has "$LOGT" "== NOT CLEAN: a copy of the book may remain in the container's $SB/ctmp (it could not be checked) — send the log ==" "S22: in the log too"
check "$RC" 3 "S22: exit 3"

# ── S23: a copy folder the owner cannot remove ──────────────────────────────────────────────────────────────────────
scen S23 "a copy folder the book's owner cannot remove" 3
mkdir -m 755 "$SB/ctmp/pc-readings-root00000001"; : > "$SB/ctmp/pc-readings-root00000001/book.sqlite3"
run_wrap "$WRAP" --since "$SINCE"; rm -rf "${SB:?}/ctmp/pc-readings-root00000001"
has "$OUT" "  NOTE: 1 copy folder(s) left by an earlier run could NOT be removed" "S23: before"
has "$OUT" "== NOT CLEAN: a copy of the book may remain in the container's $SB/ctmp (1 folder(s) could not be removed) — send the log ==" "S23: after"
check "$RC" 3 "S23: exit 3"

# ── S24: a settings file the book's owner cannot read ────────────────────────────────────────────────────────────────
scen S24 "a settings file the book's owner cannot read" 4
chown 0:0 "$D/kyc_config.json"; chmod 600 "$D/kyc_config.json"; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  NOTE: settings file(s) the book's owner cannot read: .dishnet-hybrid-sudan-data/kyc_config.json — the fee's amount below is read without them" "S24: named"
has "$OUT" "  N-PC5: NOT READ (the fee's amount)" "S24: the amount NOT READ, never none"
check "$RC" 3 "S24: exit 3"
privacy "$OUT" "S24"

# ── S25: the reader's own constants altered ──────────────────────────────────────────────────────────────────────────
scen S25 "the reader's own constants altered" 6
mkcopy S25a php "team and someone will get back to you shortly.\";" "team and someone will get back to you soon.\";" && run_wrap "$W" --since "$SINCE"
has "$OUT" "the reader's copy of the holding reply does not match its recorded sha256: the reader stops, nothing was read" "S25: the holding reply altered: it stops"
hasnt "$OUT" "the book's copy: made" "S25: nothing read"
check "$RC" 3 "S25: exit 3"
mkcopy S25b php "Each kit also has a one-time Regulatory Fee, paid on top of the kit price.'," "Each kit also has a one-time Regulatory Fee, paid on top.'," && run_wrap "$W" --since "$SINCE"
has "$OUT" "does not match its recorded sha256: the reader stops, nothing was read" "S25: a fee sentence altered: it stops"
hasnt "$OUT" "the book's copy: made" "S25: nothing read"
check "$RC" 3 "S25: exit 3"

# ── S26: a temporary folder too small ────────────────────────────────────────────────────────────────────────────────
scen S26 "a temporary folder too small for a copy (a 1 MB tmpfs)" 4
if mount -t tmpfs -o size=1m,mode=1777 tmpfs "$SB/tinytmp"; then
  TMPD="$SB/tinytmp"; run_wrap "$WRAP" --since "$SINCE"; TMPD=""
  has "$OUT" "  the book's copy: NOT MADE — the container's temporary folder has too little space for a copy of the book" "S26: refused before any copy"
  check "$(find "$SB/tinytmp" -mindepth 1 | wc -l)" 0 "S26: nothing written there"
  has "$OUT" "  N-PC1: NOT READ (the book)" "S26: the readings NOT READ"
  check "$RC" 3 "S26: exit 3"
else bad "S26: a 1 MB tmpfs could not be mounted — the free-space guard is not tested"; bad "S26 (2)"; bad "S26 (3)"; bad "S26 (4)"; fi

# ── S27: more hand-overs than verdicts ───────────────────────────────────────────────────────────────────────────────
scen S27 "more hand-overs than verdicts" 4
build esc-extra; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  against N-PC1 over the same span (the AI worker's price-check verdicts: 10): 11 hand-over(s) — they DIFFER: 1 hand-over(s) more than verdicts — a verdict not stored, a hand-over another path wrote, or a verdict and its hand-over either side of the span's start" "S27: DIFFER"
has "$OUT" "  N-PC2: 11 refused replies sent, each handed over, since 2026-12-05 00:00 Kampala (A: 3 · B: 4 · C: 4); N-PC1's verdicts over the same span: 10 — they DIFFER" "S27: for the owner"
check "$RC" 0 "S27: a finding, not a failure to read"
privacy "$OUT" "S27"

# ── S28: the copy's modes ────────────────────────────────────────────────────────────────────────────────────────────
scen S28 "the copy's folder 700 and the copy 600" 2
PROBE="if (\$bk !== null) line('  PERMS ' . decoct(fileperms(\$copyDir) & 0777) . ' ' . decoct(fileperms(\$copyDir . '/book.sqlite3') & 0777)); line('  the book\\'s copy: ' ."
mkcopy S28 php "line('  the book\\'s copy: ' ." "$PROBE" && run_wrap "$W" --since "$SINCE"
has "$OUT" "  PERMS 700 600" "S28: the folder 700, the copy 600, while it is read"
check "$(leftover)" 0 "S28: and removed"

# ── S29: a verdict and its hand-over either side of a window's edge ─────────────────────────────────────────────────
scen S29 "a verdict in B whose hand-over is written in C" 6
build edge; run_wrap "$WRAP" --since "$SINCE"; build
has "$OUT" "  B O-9 to 5.18.109's copy (30 Dec 14:56:13 UTC): between 40.0 % (4 refused repl(ies) sent: the hand-overs) and 50.0 % (5 verdict(s), retries included) of 10 replies judged" "S29: B's range"
has "$OUT" "  C since 5.18.109's copy: 3 refused repl(ies) sent (the hand-overs) and 2 verdict(s) of 13 replies judged — more hand-overs than verdicts here: a verdict and its hand-over fall either side of the window's edge, so no range is given" "S29: C, no inverted range"
has "$OUT" "  N-PC4: A 50.0–66.7 % of 6 · B 40.0–50.0 % of 10 · C no range (an edge)" "S29: for the owner"
has "$OUT" "  against N-PC1 over the same span (the AI worker's price-check verdicts: 11): 10 hand-over(s) — 1 verdict(s) with no price-check hand-over: $NOHAND" "S29: over the span they agree but for the failed send"
check "$RC" 0 "S29: exit 0"
privacy "$OUT" "S29"

# ── weakened copies of the reader ────────────────────────────────────────────────────────────────────────────────────
scen R "weakened copies of the reader: each must be caught" 35
mkcopy R1 php "const PRICE_CATS = ['foreign:amount', 'total:mismatch', 'total:missing', 'placeholder'];" "const PRICE_CATS = ['foreign:amount', 'total:mismatch', 'total:missing', 'placeholder', 'foreign:phone'];" && run_wrap "$W" --since "$SINCE"
caught R1 "$(ny "$PCLINE")" "another category taken for the price check's"
mkcopy R2 php '$win = fn(int $ts): string => $ts < $o9 ?' '$win = fn(int $ts): string => $ts <= $o9 ?' && run_wrap "$W" --since "$SINCE"
caught R2 "$(ny "$PCLINE")" "O-9 itself counted before it"
mkcopy R3 php "        if (trim(\$body) === \$holding) {" "        if (strpos(\$body, \$holding) !== false) {" && run_wrap "$W" --since "$SINCE"
caught R3 "$(ny "$HOLDLINE")" "the holding reply by substring"
mkcopy R4 php " WHERE m.direction = 'out' AND m.agent_name = ? AND m.sent_at >= ? ORDER BY m.id\";" " WHERE m.direction = 'out' AND m.agent_name IS NOT ? AND m.sent_at >= ? ORDER BY m.id\";" && run_wrap "$W" --since "$SINCE"
caught R4 "$(ny "$HOLDLINE")" "a colleague's messages counted as the assistant's"
mkcopy R5 php "preg_match('/(?<![0-9,])' . preg_quote(\$f, '/') . '(?![0-9]|,[0-9])/', \$text)" "strpos(\$text, \$f) !== false" && run_wrap "$W" --since "$SINCE"
caught R5 "$(ny "$OWNLINE")" "the fee found inside a bigger number"
mkcopy R6 php "\$amountNote = 'one amount, read from the three tax texts (never printed)'" "\$amountNote = 'one amount, ' . number_format(\$amount) . ', read from the three tax texts'" && run_wrap "$W" --since "$SINCE"
caught R6 "$([ "$(leaks "$OUT")" != " none" ] && echo yes || echo no)" "the amount printed"
mkcopy R7 php "function safeChannel(\$c): string { return is_string(\$c) && strlen(\$c) <= 20 && preg_match('/^[a-z]+(-[0-9]{1,4})?\$/', \$c) ? \$c :" "function safeChannel(\$c): string { return is_string(\$c) ? \$c :" && run_wrap "$W" --since "$SINCE"
caught R7 "$([ "$(leaks "$OUT")" != " none" ] && echo yes || echo no)" "a channel printed outside its shape"
build no-guard
mkcopy R8 php "    if (!\$hasTable('ai_security_events')) { inconclusive(" "    if (!\$hasTable('ai_security_events')) { \$read['floor'] = true; \$read['blocked'] = true; \$pc = ['win' => [], 'span' => []]; return; inconclusive(" && run_wrap "$W" --since "$SINCE"
build
caught R8 "$(ny 'INCONCLUSIVE — the book has no ai_security_events table')" "a missing table read as none"
mkcopy R9 php "    if (\$copyDir !== null && is_dir(\$copyDir)) { foreach (glob(\$copyDir . '/*') ?: [] as \$f) @unlink(\$f); @rmdir(\$copyDir); }" "" && run_wrap "$W" --since "$SINCE"
caught R9 "$(yn 'the reader left 1 copy folder(s): removed now')" "the copy not removed by the reader"
mkcopy R10 php "            if (\$ts < \$sinceTs) continue;
            \$w = \$win(\$ts); \$dd = \$day(\$ts);" "            \$w = \$win(\$ts); \$dd = \$day(\$ts);" && run_wrap "$W" --since "$SINCE"
caught R10 "$(ny 'refusals in the period: 14 ·')" "the guard's events before the period counted"
mkcopy R11 php "\$day = fn(int \$ts): string => (new DateTime('@' . \$ts))->setTimezone(\$tz)->format('Y-m-d');" "\$day = fn(int \$ts): string => gmdate('Y-m-d', \$ts);" && run_wrap "$W" --since "$SINCE"
caught R11 "$(ny "$(dayline 2026-12-25 1 1 1 1 1 0 0)")" "UTC days, not Kampala's"
mkcopy R12 php "        if (array_intersect(\$cats, PRICE_CATS) !== []) { \$pcN++;" "        if (true) { \$pcN++;" && run_wrap "$W" --since "$SINCE"
caught R12 "$(ny "$CMPLINE")" "every guard hand-over taken for the price check's"
mkcopy R13 php "    if (\$all === 0) { inconclusive(" "    if (false) { inconclusive(" && build no-handovers && run_wrap "$W" --since "$SINCE"
build
caught R13 "$(ny 'INCONCLUSIVE — no hand-over of any reason in what was read')" "no hand-over of any reason read as none"
mkcopy R14 php "    if (\$rows === 0) { inconclusive(" "    if (false) { inconclusive(" && build empty-guard && run_wrap "$W" --since "$SINCE"
build
caught R14 "$(ny 'INCONCLUSIVE — the table holds no row at all')" "an empty table read as none"
mkcopy R15 php "    if (\$noTime > 0 || \$bad > 0) partly((\$noTime + \$bad) . ' record(s) could not be dated or decoded');" "    if (\$noTime > 0) partly(\$noTime . ' record(s) could not be dated or decoded');" && build odd && run_wrap "$W" --since "$SINCE"
build
caught R15 "$(ny 'PARTIAL — 4 record(s) could not be dated or decoded')" "rows that do not decode dropped silently"
mkcopy R16 php "        if (\$r === 0) { line(" "        if (false) { line(" && build no-c-replies && run_wrap "$W" --since "$SINCE"
build
caught R16 "$(ny "  C since 5.18.109's copy: no reply the guard judged in it — no rate (2 refused repl(ies) sent, 2 verdict(s))")" "a rate for a window with no reply"
mkcopy R17 php " WHERE m.direction = 'out' AND" " WHERE 1 = 1 AND" && run_wrap "$W" --since "$SINCE"
caught R17 "$(ny "$HOLDLINE")" "inbound rows with the agent's name counted"
mkcopy R18 php "'(?![0-9]|,[0-9])/'" "'/'" && run_wrap "$W" --since "$SINCE"
caught R18 "$(ny "$OWNLINE")" "the fee found before a bigger number's tail"
mkcopy R19 php "            \$class = names(\$stripped, \$forms) ? 'own' : 'sentence';" "            \$class = 'sentence';" && run_wrap "$W" --since "$SINCE"
caught R19 "$(ny "$OWNLINE")" "the amount outside every fee sentence filed as not attributable"
mkcopy R20 php "\$escFrom = max(\$sinceTs, \$now - KEEP_DAYS * 86400);" "\$escFrom = \$sinceTs;" && build "old=$OLDDAY" && run_wrap "$W" --since "$S40"
build
caught R20 "$(ny 'the plugin deletes a done event 30 days after it was processed')" "hand-overs read past the 30 days"
mkcopy R21 php "    if (\$ch === 'web') return 'website chat';" "    return 'reply';" && run_wrap "$W" --since "$SINCE"
caught R21 "$(ny "$REPLINE")" "every row of the assistant in the rate's denominator"
mkcopy R22 php "            foreach (\$appended as \$s) \$stripped = str_replace(\$s, '', \$stripped);" "" && run_wrap "$W" --since "$SINCE"
caught R22 "$(ny "$OWNLINE")" "a fee sentence counted as the model's own words"
mkcopy R23 php "            if (\$prov !== AI_WORKER) { bump(\$pcOther, \$w); continue; }" "" && run_wrap "$W" --since "$SINCE"
caught R23 "$(ny "$PCLINE")" "the older auto-reply in the AI worker's count"
mkcopy R24 php "        if (is_array(\$m) && is_int(\$m['own_len'] ?? null) && \$m['own_len'] >= 0) {" "        if (false) {" && run_wrap "$W" --since "$SINCE"
caught R24 "$(ny "$OWNLINE")" "the model's recorded length ignored: code's fee line taken for the model's"
mkcopy R25 php "    if (\$rows === 0) { inconclusive(" "    \$read['floor'] = true; if (\$rows === 0) { inconclusive(" && build empty-guard && run_wrap "$W" --since "$SINCE"
build
caught R25 "$(ny '  N-PC6: NOT READ (above)')" "Part K's 0 with nothing behind it"
if mountpoint -q "$SB/tinytmp"; then
  mkcopy R26 php "        if (\$free < \$size * 3 + 67108864) \$bookNote" "        if (false) \$bookNote" && TMPD="$SB/tinytmp" && run_wrap "$W" --since "$SINCE"; TMPD=""
  caught R26 "$(ny 'has too little space for a copy of the book')" "the free-space check removed"
  rm -rf "${SB:?}/tinytmp/"pc-readings-* 2>/dev/null
else bad "R26 not staged (no 1 MB tmpfs)"; fi
mkcopy R27 php "    if (strpos(\$b, BLOCK_HEAD) === 0 || \$b === COLLEAGUE || strpos(\$b, COLLEAGUE . \"\\n\\n\") === 0) return 'quotation block';" "" && run_wrap "$W" --since "$SINCE"
caught R27 "$(ny "$REPLINE")" "a quotation block alone counted as a reply the guard judged"
mkcopy R28 php "line('  the book\\'s copy: ' ." "$PROBE" "if (!@mkdir(\$copyDir, 0700))" "if (!(@mkdir(\$copyDir, 0755) && @chmod(\$copyDir, 0755)))" "@chmod(\$copy, 0600);" "@chmod(\$copy, 0644);" && run_wrap "$W" --since "$SINCE"
caught R28 "$(ny '  PERMS 700 600')" "the copy readable by others"
mkcopy R29 php "\$cell(\$d, 'own', \$read['fee'])" "\$cell(\$d, 'own', true)" && build no-amount && run_wrap "$W" --since "$SINCE"
build
caught R29 "$(ny "$(dayline 2026-12-30 14 6 5 3 3 - 1)")" "a column not read shown as 0"
mkcopy R30 php "\$cell(\$d, 'replies', \$read['replies'])" "\$cell(\$d, 'replies', true)" && build bad-columns && run_wrap "$W" --since "$SINCE"
build
caught R30 "$(ny "$(dayline 2026-12-30 - - 5 3 3 - 1)")" "the replies' column not read shown as 0"
mkcopy R31 php "(\$diff === 0 ? 'one for each verdict'" "(\$diff <= 0 ? 'one for each verdict'" && build esc-extra && run_wrap "$W" --since "$SINCE"
build
caught R31 "$(ny 'they DIFFER: 1 hand-over(s) more than verdicts')" "more hand-overs than verdicts read as agreeing"
mkcopy R32 php "    if (is_int(\$m['own_len'] ?? null)) return \$m['own_len'] === 0 ? 'quotation block' : 'reply';
    \$b = (string)(\$r['body'] ?? '');
    if (strpos(\$b, BLOCK_HEAD) === 0 || \$b === COLLEAGUE || strpos(\$b, COLLEAGUE . \"\\n\\n\") === 0) return 'quotation block';" "    \$b = (string)(\$r['body'] ?? '');
    if (strpos(\$b, BLOCK_HEAD) === 0 || strpos(\$b, COLLEAGUE) === 0 || (array_key_exists('own_len', \$m) && \$m['own_len'] === 0)) return 'quotation block';" && run_wrap "$W" --since "$SINCE"
caught R32 "$(ny "$REPLINE")" "a model reply beginning with the colleague line taken for the block (its own length ignored)"
mkcopy R33 php "        if (\$h > \$v) {" "        if (false) {" && build edge && run_wrap "$W" --since "$SINCE"
build
caught R33 "$(ny 'more hand-overs than verdicts here')" "an inverted range printed"
mkcopy R34 php "{ bump(\$other, \$win(\$ts)); continue; }" "{ }" && run_wrap "$W" --since "$SINCE"
caught R34 "$(ny 'a verdict may sit behind each): 3 ·')" "the sends a verdict may sit behind not counted"
mkcopy R35 php "line('  the book\\'s copy: ' ." "$PROBE" "if (!@mkdir(\$copyDir, 0700))" "if (!@mkdir(\$copyDir, 0755))" "                @chmod(\$copy, 0600);" "" && run_wrap "$W" --since "$SINCE"
caught R35 "$(ny '  PERMS 700 600')" "the copy's modes left to the container's umask"
scen_close

# ── weakened copies of the wrapper ───────────────────────────────────────────────────────────────────────────────────
scen X "weakened copies of the wrapper: each must be caught" 12
mkcopy X1 sh '( umask 077; : > "$LOG" ) && chmod 600 "$LOG"' '( umask 022; : > "$LOG" ) && chmod 644 "$LOG"' && run_wrap "$W" --since "$SINCE"
caught X1 "$([ "$(stat -c %a "$LOGF")" != 600 ] && echo yes || echo no)" "the log readable by others"
standin; mkcopy X2 sh '} | mask | tee -a "$LOG"' '} | tee -a "$LOG"' && cp "$SB/w-standin/price-check-readings.php" "$SB/w-X2/" && run_wrap "$W"
caught X2 "$(yn '0700000399')" "the mask removed"
chown 0:0 "$D/plugin.sqlite3"
mkcopy X3 sh "0:*) refuse \"the book is root's — this script never runs the reader as root\" ;; " "" && run_wrap "$W" --since "$SINCE"
chown 1000:1000 "$D/plugin.sqlite3"
caught X3 "$([ "$RC" != 1 ] && echo yes || echo no)" "a root-owned book read"
mkcopy X4 sh '[ "$ST" -le "$NOWS" ] && [ "$ST" -ge $((NOWS - 90 * 86400)) ] || refuse' 'true || refuse' && run_wrap "$W" --since "$(TZ=Africa/Kampala date -d "@$(( $(date +%s) - 120 * 86400 ))" +%F)"
if [ "$RC" = 2 ] && [ -n "$LOGF" ]; then ok "X4 caught (the range left to the reader: a log made, exit 2)"; else bad "X4 NOT caught (exit $RC)"; fi
standin; mkcopy X5 sh '"$IN_CONTAINER" "$PDD" "$SINCE" < "$READER" 2>&1' '"$IN_CONTAINER" "$PDD" "$SINCE" < "$READER"' && cp "$SB/w-standin/price-check-readings.php" "$SB/w-X5/" && run_wrap "$W"
caught X5 "$(yn '0700000398')" "stderr outside the mask"
mkdir -p "$SB/ctmp/pc-readings-0123456789ab"; chown -R 1000:1000 "$SB/ctmp/pc-readings-0123456789ab"
mkcopy X6 sh '  LEFT="$(sweep)"
  case "$LEFT" in
    "0 0") ;;
    '"'"'?'"'"')' '  LEFT="0 0"
  case "$LEFT" in
    "0 0") ;;
    '"'"'?'"'"')' && run_wrap "$W" --since "$SINCE"
caught X6 "$(yn 'NOTE: the reader left 1 copy folder(s): removed now')" "an earlier copy not swept before the run (only the sweep after finds it, and blames the reader)"
rm -rf "${SB:?}/ctmp/pc-readings-0123456789ab"
mkcopy X7 sh "trap 'sweep >/dev/null 2>&1 || true' EXIT" "" && trapin "$W" && trap_run
if grep -qs TRAPMARK <<< "$TRAPLOG" && [ "$(leftover)" != 0 ]; then ok "X7 caught (no trap: the copy outlives a Ctrl-C)"; else bad "X7 NOT caught or not staged"; fi
rm -rf "${SB:?}/ctmp/pc-readings-trap00000001"
mkcopy X8 sh 'docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD"' 'docker exec -i -e "DN_DATA_DIR=$PDD"' && run_wrap "$W" --since "$SINCE"
caught X8 "$([ "$(grep -E ' php .*-- ' "$SB/docker.log" | grep -vc -- '-u 1000:1000')" != 0 ] && echo yes || echo no)" "the reader run as root"
mkdir -p "$P/data"; cp "$D/plugin.sqlite3" "$P/data/plugin.sqlite3"; chown -R 1000:1000 "$P/data"; setmeta "\$u['pluginDataDir'] = '$P/data';"
mkcopy X9 sh '[ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse' '[ -n "$PDD" ] || refuse' && run_wrap "$W" --since "$SINCE"
rm -rf "${P:?}/data"; build
caught X9 "$([ "$RC" != 1 ] && echo yes || echo no)" "the stray store at <plugin>/data read"
standin; mkcopy X10 sh "mask() { sed -u -E 's/[0-9]{9,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{9,}/<digits>/g'; }" "mask() { sed -u -E 's/[0-9]{10,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{10,}/<digits>/g'; }" && cp "$SB/w-standin/price-check-readings.php" "$SB/w-X10/" && run_wrap "$W"
caught X10 "$(yn '700000391')" "9 digits left unmasked"
mkdir -m 755 "$SB/ctmp/pc-readings-root00000001"; : > "$SB/ctmp/pc-readings-root00000001/book.sqlite3"
mkcopy X11 sh '[ -e "$d" ] && k=$((k+1)); ' '' && run_wrap "$W" --since "$SINCE"
rm -rf "${SB:?}/ctmp/pc-readings-root00000001"
caught X11 "$(ny 'NOT CLEAN: a copy of the book may remain')" "a folder still there after the sweep not counted"
mv "$D" "$SB/pdd"; setmeta "\$u['pluginDataDir'] = '$SB/pdd';"
mkcopy X12 sh 'if [ -z "$PDD" ]; then' 'PDD=""; if [ -z "$PDD" ]; then' && run_wrap "$W" --since "$SINCE"
mv "$SB/pdd" "$D"; build
if [ "$RC" = 1 ] && grep -qF "could not be found beside the plugin" <<< "$OUT"; then ok "X12 caught (ucrm.json's pluginDataDir ignored: refused)"; else bad "X12 NOT caught (exit $RC)"; fi
scen_close

# ── the end ──────────────────────────────────────────────────────────────────────────────────────────────────────────
if [ -s "$SB/cnf" ]; then bad "commands the harness could not find: $(sort -u "$SB/cnf" | tr '\n' ' ')"; else ok "every command the harness ran was found"; fi
check "$(leftover)" 0 "no copy of the book left anywhere"
check "$(wc -l < "$SB/listen.log" | tr -cd '0-9')" 0 "uCRM's listener asked nothing, in any scenario"
echo
echo "== harness: $PASS ok, $FAIL failed =="
[ "$FAIL" = 0 ] && echo "== ALL PASSED ==" || echo "== FAILURES =="
[ "$FAIL" = 0 ]
