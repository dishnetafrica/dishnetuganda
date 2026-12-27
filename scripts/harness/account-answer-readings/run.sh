#!/usr/bin/env bash
#
# run.sh — the harness for scripts/account-answer-readings.{sh,php} (Part AC's blocking readings, root docs/82 §AC.14),
# as root, from any folder. It leaves nothing behind. Run it ALONE: never beside a release suite pass or a rehearsal.
#
# A sandbox install: the INSTALLED plugin tree (git archive 3767406), its ucrm.json, a data folder with kyc_config.json,
# webhook_log.json and a WAL-mode book built with the plugin's own migrations by build.php (fictitious records; planted
# PLANT_* strings and 700 000 3xx numbers that must never be printed), a fake uCRM (ucrm.php under php -S) that logs
# every request, and a fake `docker` that runs `exec -u UID:GID -e K=V` through setpriv as uid 1000 and logs its
# arguments. Scenarios:
#   S1  --owes 48901 --credit 48902: each reading's expected lines; privacy; read-only (the plugin tree and the book
#       unchanged, -wal and -shm aside); uCRM asked GET only, on the reader's paths, with the plugin's key, as often as
#       the reader says; the reader run as uid 1000; the log mode 600 in a folder of 700, and the same as the terminal
#   S2  --owes 48904 alone   S3 signpos   S4 map16   S5 newestfirst   S6 susp3   S7 nofilter   S8 owesnone (exit 3)
#   S9  settings + feeline   S10 clients500   S11 uCRM down   S12 a book with none of the tables
#   S13 wrong arguments: refused, no log, docker never asked   S14 a root-owned book: refused   S15 the mask and stderr
# then weakened copies, each of which must reach its last line and be caught: of the reader (R1–R11) and of the
# wrapper (X1–X6). The sandbox's plugin tree belongs to uid 1000, the reader's user, so a write would show in S1.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRCREPO="$(cd "$HERE/../../.." && pwd)"
COMMIT=3767406
PLUGIN=dishnet-hybrid-sudan
WRAP="$SRCREPO/scripts/account-answer-readings.sh"; READ="$SRCREPO/scripts/account-answer-readings.php"
[ "$(id -u)" = 0 ] || { echo "run as root (it drops to uid 1000 for the container's user)"; exit 2; }
for c in setpriv curl php python3 git; do command -v "$c" >/dev/null || { echo "$c is needed"; exit 2; }; done
git -C "$SRCREPO" cat-file -e "$COMMIT^{commit}" 2>/dev/null || { echo "this checkout lacks $COMMIT"; exit 2; }

SB="$(mktemp -d /tmp/aard-XXXXXX)"; chmod 755 "$SB"
UPID=""
cleanup() { [ -n "$UPID" ] && kill "$UPID" 2>/dev/null; wait 2>/dev/null; rm -rf "${SB:?}"; }
trap cleanup EXIT
PASS=0; FAIL=0
ok()    { PASS=$((PASS + 1)); echo "  ok   $1"; }
bad()   { FAIL=$((FAIL + 1)); echo "  FAIL $1"; [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/       /' | head -30; return 0; }
check() { if [ "$1" = "$2" ]; then ok "$3"; else bad "$3" "got [$1], wanted [$2]"; fi; }
has()   { if grep -qF -- "$2" <<< "$OUT"; then ok "$1: $2"; else bad "$1: $2" "not found"; fi; }

# ── the sandbox ──
mkdir -p "$SB/plugins" "$SB/bin" "$SB/logs" "$SB/ucrm-state"
git -C "$SRCREPO" archive "$COMMIT" "$PLUGIN" | tar -x -C "$SB/plugins" || { echo "archive failed"; exit 2; }
chown -R 1000:1000 "$SB/plugins"
P="$SB/plugins/$PLUGIN"; D="$SB/plugins/.$PLUGIN-data"
PORT=$(( 20000 + RANDOM % 20000 ))
: > "$SB/ucrm.log"; chmod 666 "$SB/ucrm.log"
start_ucrm() { UCRM_LOG="$SB/ucrm.log" UCRM_STATE="$SB/ucrm-state" php -S "127.0.0.1:$PORT" "$HERE/ucrm.php" >/dev/null 2>&1 & UPID=$!
               for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/api/v2.1/products" && break; sleep 0.1; done; : > "$SB/ucrm.log"; }
stop_ucrm() { [ -n "$UPID" ] && { kill "$UPID" 2>/dev/null; wait "$UPID" 2>/dev/null; }; UPID=""; }
build() { php -d log_errors=0 "$HERE/build.php" "$P" "$D" "http://127.0.0.1:$PORT" "$@" >/dev/null || { echo "build.php failed"; exit 2; }
          chown -R 1000:1000 "$D"; }
state() { rm -f "$SB/ucrm-state/"*; local f; for f in "$@"; do : > "$SB/ucrm-state/$f"; done; }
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

# ── the helpers ──
snap() { (cd "$SB/plugins" && find . -type f ! -name 'plugin.sqlite3-wal' ! -name 'plugin.sqlite3-shm' -print0 | sort -z | xargs -0 sha256sum); }
run_wrap() {  # $1 = the wrapper (it reads the reader beside it); the rest = its arguments
  local w="$1"; shift; rm -f "$SB/logs/"account-answer-readings-*.log; : > "$SB/docker.log"; : > "$SB/ucrm.log"
  OUT="$(PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" bash "$w" "$@" 2>&1 </dev/null)"; RC=$?
  LOGF="$(ls "$SB/logs/"account-answer-readings-*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
}
ended() { grep -qF '== done' <<< "$OUT" && grep -qF '== exit ' <<< "$OUT"; }
leaks() {  # $1 = text: every planted string, fictitious number, amount, id or address it holds (the cat line excluded)
  local t; t="$(grep -v '^The log: ' <<< "$1")"; local leaked="" s
  for s in $(grep -ohE 'PLANT_[A-Za-z0-9_]+' "$HERE/build.php" "$HERE/ucrm.php" | sort -u); do grep -qF "$s" <<< "$t" && leaked="$leaked $s"; done
  for s in '700 000 3' 0700000 127.0.0.1 "$PORT" 2235542 5017771 3117771 1117771 2117771 4117771 3291177 2549117 4370361 '<digits>'; do
    grep -qF -- "$s" <<< "$t" && leaked="$leaked $s"; done
  grep -qE '(^|[^0-9])(489|482|610|630|700|799)[0-9]{2}([^0-9]|$)' <<< "$t" && leaked="$leaked an-id"
  printf '%s' "${leaked:- none}"
}
privacy() { check "$(leaks "$OUT")" " none" "$1: nothing planted, no number, no amount, no id, no address"; }
ALLOWED='^GET /api/v2\.1/(clients|clients/[0-9]+|clients/services|invoices|payments|products|billing|suspend|options)(\?[^ ]*)? key=PLANT_APPKEY_x9$'
COPIES="$(cat <<'PY'
import sys
C = {
 'R1': ('php', [("$neg = ($a1[MINUS] ?? 0) + ($a2['+'] ?? 0); $pos = ($a1['+'] ?? 0) + ($a2[MINUS] ?? 0);",
                 "$pos = ($a1[MINUS] ?? 0) + ($a2['+'] ?? 0); $neg = ($a1['+'] ?? 0) + ($a2[MINUS] ?? 0);")]),
 'R2': ('php', [("if (!preg_match(self::PATHS, $path)) {", "if (!preg_match('#.#', $path)) {"),
                ("    [$prods, $note, $p] = pages($crm, 'products', 200, 50);", "    $crm->get('clients/48901/notes'); [$prods, $note, $p] = pages($crm, 'products', 200, 50);")]),
 'R3': ('php', [("return !empty($ct['phone']) ? (string)$ct['phone'] : (string)$ct['phones'][0]['number'];", "return (string)($ct['phone'] ?? '');")]),
 'R4': ('php', [("if (CustomerIdentity::same($raw, $phone)) $out[$cid][$where] = true;", "$out[$cid][$where] = true;")]),
 'R5': ('php', [("if ($statuses !== null && ($st === null || !in_array($st, $statuses, true))) continue;", "")]),
 'R6': ('php', [("($x === max($t) ? 'newest' : ($x === min($t) ? 'oldest' : 'neither'))", "($x === min($t) ? 'newest' : ($x === max($t) ? 'oldest' : 'neither'))")]),
 'R7': ('php', [("            if (isset($seen[$k])) continue;\n", "            continue;\n")]),
 'R8': ('php', [(" AND m.created_at >= datetime('now', '-90 days')", "")]),
 'R9': ('php', [("'SELECT client_id, state FROM sl_suspension_state'", "'SELECT client_id, original_pass_24 AS state FROM sl_suspension_state'")]),
 'R10': ('php', [("$types[] = $k . ' ' . typeOf($v);", "$types[] = $k . ' ' . json_encode($v);")]),
 'R11': ('php', [("exit($missed > 0 || $partial > 0 || $inconclusive > 0 ||", "exit($missed > 0 || $partial > 0 ||")]),
 'X1': ('sh', [('( umask 077; : > "$LOG" ) && chmod 600 "$LOG"', '( umask 022; : > "$LOG" ) && chmod 644 "$LOG"')]),
 'X2': ('sh', [('} | mask | tee -a "$LOG"', '} | tee -a "$LOG"')]),
 'X3': ('sh', [(" 0:*) refuse \"the book is root's — this script never runs the reader as root\" ;;", "")]),
 'X4': ('sh', [('docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD"', 'docker exec -i -e "DN_DATA_DIR=$PDD"')]),
 'X5': ('sh', [('< "$READER" 2>&1', '< "$READER"')]),
 'X6': ('sh', [('[[ "$2" =~ ^[1-9][0-9]{0,8}$ ]]', '[[ "$2" =~ ^.+$ ]]')]),
}
# -- apply
d, cid = sys.argv[1], sys.argv[2]
ext, pairs = C[cid]
f = d + '/account-answer-readings.' + ext
s = open(f).read()
for a, b in pairs:
    assert s.count(a) == 1, (cid, a[:60], s.count(a))
    s = s.replace(a, b)
open(f, 'w').write(s)
PY
)"
mkcopy() {  # $1 = id (its anchor/replacement pairs are in COPIES; each anchor must occur exactly once); sets W
  local d="$SB/w-$1"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$READ" "$d/"
  python3 -I -c "$COPIES" "$d" "$1" || { bad "$1: the copy could not be made"; return 1; }
  W="$d/account-answer-readings.sh"
}
caught() {  # $1 id, $2 yes|no, $3 what; a copy that did not reach its last line proves nothing
  if ! ended; then bad "$1 not staged (the copy did not reach its last line)"; elif [ "$2" = yes ]; then ok "$1 caught ($3)"; else bad "$1 NOT caught ($3)"; fi
}
yn() { if grep -qF -- "$1" <<< "$OUT"; then echo yes; else echo no; fi; }
ny() { if grep -qF -- "$1" <<< "$OUT"; then echo no; else echo yes; fi; }
standin() {  # $1 = a wrapper: a copy of it beside a stand-in reader that prints digits on stdout and on stderr; sets W
  local d="$SB/w-standin"; rm -rf "$d"; mkdir -p "$d"; cp "$1" "$d/account-answer-readings.sh"
  printf '%s\n' '<?php' 'echo "out 0700000399 PLANT_STDOUT\n"; fwrite(STDERR, "err 0700000398\n"); echo "== done: stand-in ==\n"; exit(0);' > "$d/account-answer-readings.php"
  W="$d/account-answer-readings.sh"
}
sc() {  # $1 id, $2 uCRM states (a comma list), $3 the exit wanted, then the wrapper's arguments
  local id="$1" st="$2" want="$3"; shift 3; echo "-- $id"; state $(tr ',' ' ' <<< "$st"); run_wrap "$WRAP" "$@"
  check "$RC" "$want" "$id: exit $want"; if ended; then ok "$id: reached its last line"; else bad "$id: did not reach its last line"; fi; privacy "$id"
}

start_ucrm; build
# ── S1 ──
echo "-- S1 the default run"; state; BEFORE="$(snap)"
run_wrap "$WRAP" --owes 48901 --credit 48902
check "$RC" 0 "S1: exit 0"
for l in 'RESULT: a NEGATIVE accountBalance means the client owes' 'RESULT: the 0-4 numbering holds' 'invoices — with no order the OLDEST first' \
         'payments — with no order the OLDEST first' 'code 3 ABSENT' 'does NOT filter on the number (7 of 9 rows do not hold it)' \
         "clients?search= filters on the number" 'in the last 90 days (the book): 6' 'index rows: 6 · is_archived: archived: 1 · not archived: 5' \
         'billing_model: prepaid · as the plugin reads it (OverdueDunningHelpers): prepaid' 'uCRM options: no such reading (HTTP 404)' \
         'lines named like a fee: none' 'kit-block rows: 2 row(s) (error_manual_required: 1 · suspended: 1)' '== done: every reading made'; do has S1 "$l"; done
privacy S1
check "$(snap)" "$BEFORE" "S1: the plugin tree and the book unchanged (-wal and -shm aside)"
check "$(grep -cvE "$ALLOWED" "$SB/ucrm.log")" 0 "S1: uCRM asked GET only, on the reader's paths, with the plugin's key"
check "$(grep -c . "$SB/ucrm.log")" "$(grep -oE 'uCRM requests this run: [0-9]+' <<< "$OUT" | grep -oE '[0-9]+$')" "S1: as many requests as the reader counts"
check "$(grep -E ' php -d display_errors=stderr' "$SB/docker.log" | grep -c -- '-u 1000:1000')" 1 "S1: the reader run once, as uid 1000"
check "$(stat -c %a "$LOGF")/$(stat -c %a "$SB/logs")" "600/700" "S1: the log 600, in a folder of 700"
check "$(grep -v '^The log: ' <<< "$OUT" | sed '/^$/d')" "$(sed '/^$/d' <<< "$LOGT")" "S1: the log is the terminal"
# ── S2–S12 ──
sc S2 '' 0 --owes 48904;  has S2 'at statuses 1-2 yes, at 2/3/6 no'; has S2 'the --credit client: not given'
sc S3 signpos 0 --owes 48901 --credit 48902; has S3 'RESULT: a POSITIVE accountBalance'; has S3 'balance = outstanding − credit: 3'
sc S4 map16 0 --owes 48901 --credit 48902; has S4 'RESULT: the 1-6 numbering holds'
sc S5 newestfirst 0 --owes 48901 --credit 48902; has S5 'with no order the NEWEST first'
sc S6 susp3 0 --owes 48901 --credit 48902; has S6 'NOTE: the full list left out code 3 (1)'; has S6 'code 3 PRESENT (1)'; has S6 'services at code 3 now: 1'
sc S7 nofilter 0 --owes 48901 --credit 48902; has S7 'NOT honoured: other statuses came back'
sc S8 owesnone 3 --owes 48901 --credit 48902; has S8 'INCONCLUSIVE — the --owes client shows nothing owed'
sc S9 settings,feeline 0 --owes 48901 --credit 48902; has S9 'SUSPEND_ENABLED true · SUSPENSION_DELAY_DAYS 7 · LATE_FEE_ACTIVE false · LATE_FEE_PRICE string'
has S9 'named like a fee: late: 1'; has S9 'lines named like a fee: reconnect: 1'
sc S10 clients500 3 --owes 48901 --credit 48902; has S10 'NOT READ — uCRM clients: uCRM gave no usable answer on page 1 (HTTP 500)'
stop_ucrm
sc S11 '' 3 --owes 48901 --credit 48902; has S11 '(no connection)'; has S11 "NOT READ — uCRM invoices: no client's list could be read"; has S11 'index rows: 6'
start_ucrm; build no-tables
sc S12 '' 3 --owes 48901 --credit 48902; has S12 'NOT READ — the book has no client_search_index table'; has S12 'no sl_suspension_state table'
build
# ── S13–S15 ──
echo "-- S13 wrong arguments"
for a in "--owes" "--owes 0" "--owes 0700000399" "--owes 5 --owes 6" "--owes 5 --credit 5" "--since 2026-12-01"; do
  run_wrap "$WRAP" $a
  check "$RC|$(ls "$SB/logs" | grep -c readings)|$(grep -c . "$SB/docker.log")" "1|0|0" "S13 [$a]: refused, no log, docker never asked"
done
echo "-- S14 a root-owned book"
chown 0:0 "$D/plugin.sqlite3"; run_wrap "$WRAP" --owes 48901; chown 1000:1000 "$D/plugin.sqlite3"
check "$RC|$(grep -c ' php -d display_errors' "$SB/docker.log")" "1|0" "S14: refused, the reader never run"
echo "-- S15 the mask and stderr"
standin "$WRAP"; run_wrap "$W" --owes 48901
has S15 'out <digits> PLANT_STDOUT'; has S15 'err <digits>'
check "$(grep -c '07000003' <<< "$OUT$LOGT")" 0 "S15: no 9-digit run in the terminal or the log"
check "$(grep -c 'err <digits>' <<< "$LOGT")" 1 "S15: the reader's stderr is in the log"
# ── the weakened copies of the reader ──
echo "-- R1–R11"
mkcopy R1 && run_wrap "$W" --owes 48901 --credit 48902; caught R1 "$(ny 'RESULT: a NEGATIVE accountBalance')" "the anchors reversed"
mkcopy R2 && run_wrap "$W" --owes 48901 --credit 48902; caught R2 "$([ "$(grep -cvE "$ALLOWED" "$SB/ucrm.log")" != 0 ] && echo yes || echo no)" "the allow-list off and a path off it"
mkcopy R3 && run_wrap "$W" --owes 48901 --credit 48902; caught R3 "$(ny 'with no billing number (no contact with a phone): 0')" "a billing number without phones[]"
mkcopy R4 && run_wrap "$W" --owes 48901 --credit 48902; caught R4 "$(ny 'another client also holds: 2 (')" "nine digits taken for the same number"
mkcopy R5 && run_wrap "$W" --owes 48904; caught R5 "$(ny 'at statuses 1-2 yes, at 2/3/6 no')" "unpaid counted at any status"
mkcopy R6 && run_wrap "$W" --owes 48901 --credit 48902; caught R6 "$(ny 'with no order the OLDEST first')" "newest and oldest swapped"
state susp3; mkcopy R7 && run_wrap "$W" --owes 48901 --credit 48902; caught R7 "$(ny 'NOTE: the full list left out code 3 (1)')" "no probe for a code the list leaves out"
state; mkcopy R8 && run_wrap "$W" --owes 48901 --credit 48902; caught R8 "$(ny 'in the last 90 days (the book): 6')" "the 90-day window gone"
mkcopy R9 && run_wrap "$W" --owes 48901 --credit 48902; caught R9 "$(ny '(error_manual_required: 1 · suspended: 1)')" "a Wi-Fi password read as the state"
mkcopy R10 && run_wrap "$W" --owes 48901 --credit 48902; caught R10 "$([ "$(leaks "$OUT")" != " none" ] && echo yes || echo no)" "values printed"
state owesnone; mkcopy R11 && run_wrap "$W" --owes 48901 --credit 48902; caught R11 "$([ "$RC" != 3 ] && echo yes || echo no)" "INCONCLUSIVE left out of the exit"
state
# ── the weakened copies of the wrapper ──
echo "-- X1–X6"
mkcopy X1 && run_wrap "$W" --owes 48901; caught X1 "$([ "$(stat -c %a "$LOGF")" != 600 ] && echo yes || echo no)" "the log readable by others"
mkcopy X2 && standin "$W" && run_wrap "$W" --owes 48901; caught X2 "$(yn '0700000399')" "no mask"
chown 0:0 "$D/plugin.sqlite3"; mkcopy X3 && run_wrap "$W" --owes 48901; chown 1000:1000 "$D/plugin.sqlite3"
caught X3 "$([ "$RC" != 1 ] && echo yes || echo no)" "a root-owned book read as root"
mkcopy X4 && run_wrap "$W" --owes 48901; caught X4 "$([ "$(grep -E ' php -d display_errors' "$SB/docker.log" | grep -c -- '-u 1000:1000')" = 0 ] && echo yes || echo no)" "the reader run as root"
mkcopy X5 && standin "$W" && run_wrap "$W" --owes 48901; caught X5 "$([ "$(grep -c 'err <digits>' <<< "$LOGT")" = 0 ] && echo yes || echo no)" "the reader's stderr not in the log"
mkcopy X6 && run_wrap "$W" --owes 0700000399
if [ "$RC" != 1 ]; then ok "X6 caught (an id with a leading 0 passed to the reader: exit $RC)"; else bad "X6 NOT caught (an id with a leading 0 still refused)"; fi

echo
echo "== harness: $PASS ok, $FAIL failed =="
[ "$FAIL" = 0 ] && echo "== ALL PASSED ==" || echo "== FAILURES =="
[ "$FAIL" = 0 ]
