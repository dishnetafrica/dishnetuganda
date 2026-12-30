#!/usr/bin/env bash
#
# run.sh — the harness for scripts/fw-wording.sh and scripts/fw-wording.php (Part FW's sentence with the Regulatory Fee's
# amount in the three tax settings; root docs/80 §FW.3.2, O-10), as root, from any folder. It leaves nothing behind. Run it
# ALONE: never beside a release suite pass or a rehearsal (known limit 6).
#
# A sandbox install: the INSTALLED plugin tree — 5.18.109 (git archive $FW_COMMIT) or, for S7, 5.18.108 (3767406) — its
# ucrm.json, a data folder and a WAL-mode book from ../fee-wording-readings/build.php, the fake uCRM of ../fee-amount/
# (ucrm.php under php -S, its price state rf-price2: UGX 450,000), and a fake `docker` that runs `exec -u UID:GID -e K=V`
# through setpriv as uid 1000. Typed answers come from a file (DNB_TTY_IN). Every amount here is fictitious (CC-18).
#   S1  O-9's state (UGX 123,456 in all three) → YES: Part FW's sentence with UGX 450,000 in all three, file and store row;
#       the kept copy holds the O-9 values, mode 600; GET products only; the plugin tree unchanged; nothing planted printed
#   S2  the interim state → YES          S3  run again: nothing to do, no question
#   S4  any answer but YES: unchanged, nothing kept
#   S5  the texts mixed, or another text: refused, unchanged, never printed
#   S6  a kept copy from an earlier run that differs: refused, unchanged
#   S7  5.18.108 installed: the write refused; --status still reads
#   S8  --restore puts back O-9's sentence with its amount exactly, and an absent key cleared; the kept copy renamed
#   S9  the switches on or off gate neither the write nor --restore
#   S10 no terminal, a root-owned book: refused        S11 uCRM's price changed: refreshed, the first kept copy stays
#   S12 fw-wording.php's O-9 pattern is fee-amount.php's FA_RE, and the amount reading is fee-amount.php's own
#   S13 the readers' own copies of the two patterns (ai_check.php, part-e-readings.php, fee-wording-readings.php; they run
#       from standard input in the container, where these two files cannot be included) are FA_RE and FW_RE exactly
# then weakened copies — each must be caught, and each run must reach its own last line.
#
# Every block declares how many assertions it makes, and a block that makes another number FAILS.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRCREPO="$(cd "$HERE/../../.." && pwd)"
FW_COMMIT="${FW_COMMIT:-3dceff8}"   # release/5.18.109, pushed 30 Dec; was 259b24b, a work commit only local refs reach
OLD_COMMIT=3767406
PLUGIN=dishnet-hybrid-sudan
FWSH="$SRCREPO/scripts/fw-wording.sh"; FWPHP="$SRCREPO/scripts/fw-wording.php"; FAPHP="$SRCREPO/scripts/fee-amount.php"
BUILD="$SRCREPO/scripts/harness/fee-wording-readings/build.php"; UCRM="$SRCREPO/scripts/harness/fee-amount/ucrm.php"
[ "$(id -u)" = 0 ] || { echo "run as root (it drops to uid 1000 for the container's user)"; exit 2; }
command -v setpriv >/dev/null || { echo "setpriv is needed"; exit 2; }
for c in "$FW_COMMIT" "$OLD_COMMIT"; do git -C "$SRCREPO" cat-file -e "$c^{commit}" 2>/dev/null || { echo "this checkout lacks $c"; exit 2; }; done

SB="$(mktemp -d /tmp/fwword-XXXXXX)"; chmod 755 "$SB"
UPID=""
cleanup() { [ -n "$UPID" ] && kill "$UPID" 2>/dev/null; wait 2>/dev/null; rm -rf "${SB:?}"; }
trap cleanup EXIT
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
mkdir -p "$SB/plugins" "$SB/bin" "$SB/logs" "$SB/ucrm-state" "$SB/trees"
for c in "$FW_COMMIT" "$OLD_COMMIT"; do mkdir -p "$SB/trees/$c"; git -C "$SRCREPO" archive "$c" "$PLUGIN" | tar -x -C "$SB/trees/$c" || { echo "archive failed"; exit 2; }; done
P="$SB/plugins/$PLUGIN"; D="$SB/plugins/.$PLUGIN-data"
PORT=$(( 20000 + RANDOM % 20000 ))
: > "$SB/ucrm.log"; chmod 666 "$SB/ucrm.log"
INTERIM="Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price."
o9() { printf "Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee of UGX %s, the kit's registration fee, charged on top of the kit price." "$1"; }
fw() { printf "Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee of UGX %s, paid on top of the kit price." "$1"; }

cat > "$SB/bin/docker" <<DOCK
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$SB/docker.log"
[ "\$1" = exec ] || { echo "fake docker: only exec" >&2; exit 1; }; shift
user=""; envs=(); while :; do case "\$1" in -u) user="\$2"; shift 2 ;; -e) envs+=("\$2"); shift 2 ;; -i) shift ;; *) break ;; esac; done
[ "\$1" = ucrm ] || { echo "Error: No such container: \$1" >&2; exit 1; }; shift
E=(env -i PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin HOME=/tmp "\${envs[@]}")
if [ -n "\$user" ]; then exec setpriv --reuid="\${user%%:*}" --regid="\${user##*:}" --clear-groups "\${E[@]}" "\$@"; else exec "\${E[@]}" "\$@"; fi
DOCK
chmod 755 "$SB/bin/docker"

# ── the helpers: every one defined here, before the first scenario ──────────────────────────────────────────────────
start_ucrm() { UCRM_LOG="$SB/ucrm.log" UCRM_STATE="$SB/ucrm-state" php -S "127.0.0.1:$PORT" "$UCRM" >/dev/null 2>&1 & UPID=$!
               for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/api/v2.1/products" && break; sleep 0.1; done; : > "$SB/ucrm.log"; }
build() {  # $1 = which tree (default 5.18.109's)
  rm -rf "$P" "$D"; cp -a "$SB/trees/${1:-$FW_COMMIT}/$PLUGIN" "$P"; printf '%s\n' "${1:-$FW_COMMIT}" > "$P/.deployed-commit"
  php -d log_errors=0 "$BUILD" "$P" "$D" "http://127.0.0.1:$PORT" >/dev/null || { echo "build.php failed"; exit 2; }
  chown -R 1000:1000 "$SB/plugins"; chmod 755 "$SB/plugins"; rm -f "$SB/logs/fw-wording-kept"*.json; }
state() { rm -f "$SB/ucrm-state/"*; local f; for f in "$@"; do : > "$SB/ucrm-state/$f"; done; }
texts() { php -r '
  $f = json_decode((string)file_get_contents($argv[1] . "/kyc_config.json"), true);
  $p = new PDO("sqlite:" . $argv[1] . "/plugin.sqlite3"); $s = json_decode((string)$p->query("SELECT data FROM kyc_config WHERE id = 0")->fetchColumn(), true);
  foreach (["ai_fact_kit_taxes", "ai_fact_prices", "connection_quote_tax_line"] as $k) echo $k, " file=", ($f[$k] ?? "") === "" ? "-" : $f[$k], " | store=", ($s[$k] ?? "") === "" ? "-" : $s[$k], "\n";' "$D"; }
allthree() { local t; t="$(texts)"; [ "$(grep -cF -- "file=$1 | store=$1" <<< "$t")" = 3 ]; }
filethree() { local t; t="$(texts)"; [ "$(grep -cF -- "file=$1 |" <<< "$t")" = 3 ]; }
setkey() { php -r '$f=$argv[1]."/kyc_config.json"; $c=json_decode(file_get_contents($f),true); $c[$argv[2]]=$argv[3]; file_put_contents($f,json_encode($c,JSON_UNESCAPED_UNICODE|JSON_UNESCAPED_SLASHES));' "$D" "$1" "$2"; }
setall() { setkey ai_fact_kit_taxes "$1"; setkey ai_fact_prices "$1"; setkey connection_quote_tax_line "$1"; }
snap() { (cd "$P" && find . -type f ! -name .deployed-commit -print0 | sort -z | xargs -0 sha256sum); }
run_one() {  # $1 = the wrapper, $2 = the answer typed (or - for no terminal), $3 = its argument; sets OUT, RC, LOGF, LOGT
  local w="$1" a="$2"; rm -f "$SB/logs/"fw-wording-[a-z]*-2*.log; : > "$SB/docker.log"; : > "$SB/ucrm.log"
  if [ "$a" = - ]; then TIN=/nonexistent/tty; else printf '%s\n' "$a" > "$SB/answer"; TIN="$SB/answer"; fi
  : > "$SB/ttyout"
  OUT="$(PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_TTY_IN="$TIN" DNB_TTY_OUT="$SB/ttyout" bash "$w" ${3:+"$3"} 2>&1 </dev/null)"; RC=$?
  LOGF="$(ls "$SB/logs/"fw-wording-[a-z]*-2*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
}
KEPT() { printf '%s' "$SB/logs/fw-wording-kept.json"; }
leaks() { local t="$1" l=""
  for s in PLANT_APPKEY_x9 PLANT_NOTE1 PLANT_NOTE2 PLANT_ERRBODY PLANT_ITEM PLANT_OWNTEXT 127.0.0.1 "$PORT"; do grep -qF -- "$s" <<< "$t" && l="$l $s"; done
  printf '%s' "${l:- none}"; }
mkcopy() {  # $1 = id, $2 = which file (sh|php), then anchor/replacement pairs, each anchor exactly once; sets WS
  local d="$SB/w-$1"; rm -rf "$d"; mkdir -p "$d"; cp "$FWSH" "$FWPHP" "$FAPHP" "$d/"; local id="$1" f
  case "$2" in sh) f="$d/fw-wording.sh" ;; php) f="$d/fw-wording.php" ;; esac; shift 2
  python3 -I -c 'import sys
s = open(sys.argv[1]).read(); p = sys.argv[2:]
assert p and len(p) % 2 == 0, "pairs"
for a, b in zip(p[0::2], p[1::2]):
    assert s.count(a) == 1, ("anchor", a[:60], s.count(a))
    s = s.replace(a, b)
open(sys.argv[1], "w").write(s)' "$f" "$@" || { bad "$id: the copy could not be made"; return 1; }
  WS="$d/fw-wording.sh"
}
ended() { grep -qE '^The log: |REFUSED' <<< "$OUT"; }
for f in ok bad check has hasnt scen scen_close start_ucrm build state texts allthree filethree setkey setall snap run_one KEPT leaks mkcopy ended; do
  declare -F "$f" >/dev/null || { echo "harness: $f is not defined before the first scenario"; exit 2; }
done

start_ucrm
O9="$(o9 123,456)"; F450="$(fw 450,000)"; F460="$(fw 460,000)"

scen S1 "O-9's state → YES: Part FW's sentence with uCRM's amount everywhere; the O-9 values kept" 16
build; state rf-price2; setall "$O9"
B="$(snap)"
run_one "$FWSH" YES
check "$RC" 0 "S1 exit 0"
has "$OUT" "the Regulatory Fee: product id 42, UGX 450,000" "S1 the price read from uCRM by fee-amount.php's reading"
has "$OUT" "  $F450" "S1 the sentence shown before the question"
has "$(cat "$SB/ttyout")" "Type YES to save it" "S1 the question goes to the terminal"
if allthree "$F450"; then ok "S1 all three hold the sentence, in the file and in the store row"; else bad "S1 all three" "$(texts)"; fi
has "$OUT" "== saved: the assistant uses Part FW's sentence with the amount from its next reply ==" "S1 it says saved"
check "$(stat -c %a "$LOGF")" 600 "S1 the log is mode 600"
check "$(stat -c %a "$(KEPT)" 2>/dev/null)" 600 "S1 the kept copy is mode 600"
check "$(php -r '$k=json_decode(file_get_contents($argv[1]),true); echo count(array_filter($k, fn($v) => $v === $argv[2]));' "$(KEPT)" "$O9")" 3 "S1 the kept copy holds the three O-9 values"
check "$(grep -cv '^GET /api/v2.1/products?limit=200&offset=0 key=PLANT_APPKEY_x9$' "$SB/ucrm.log")" 0 "S1 uCRM asked GET products only, with the plugin's key"
check "$(snap)" "$B" "S1 the plugin tree is unchanged (the settings live in the data folder)"
check "$(leaks "$OUT$LOGT")" " none" "S1 nothing planted, no key, no address"
hasnt "$(cat "$SB/docker.log")" "-u 0:" "S1 never as root in the container"
has "$OUT" "the sentence of 19 Dec with the amount UGX 123,456" "S1 before: the O-9 state recognised, by pattern and round trip"
has "$OUT" "the installed plugin's built-in kit note and quotation tax line are Part FW's sentence" "S1 the content gate read and said"
check "$(grep -c '^DEFAULTS ' <<< "$OUT")" 0 "S1 …in words: its machine line is never printed"

scen S2 "the interim state → YES" 2
build; state rf-price2
run_one "$FWSH" YES
check "$RC" 0 "S2 exit 0"
if allthree "$F450"; then ok "S2 all three hold the sentence"; else bad "S2 all three" "$(texts)"; fi

scen S3 "run again: nothing to do" 3
run_one "$FWSH" YES
check "$RC" 0 "S3 exit 0"
has "$OUT" "All three already carry Part FW's sentence with this amount: nothing to do." "S3 nothing to do"
hasnt "$(cat "$SB/ttyout")" "Type YES" "S3 no question asked"

scen S4 "an answer other than YES: unchanged, nothing kept" 3
build; state rf-price2; setall "$O9"
run_one "$FWSH" yes
check "$RC" 1 "S4 exit 1"
if filethree "$O9"; then ok "S4 the three still hold O-9's sentence"; else bad "S4 unchanged" "$(texts)"; fi
check "$(ls "$(KEPT)" 2>/dev/null | wc -l)" 0 "S4 nothing kept"

scen S5 "mixed, or another text: refused, unchanged, never printed" 5
build; state rf-price2; setall "$O9"; setkey ai_fact_prices "$INTERIM"
run_one "$FWSH" YES
check "$RC" 1 "S5 mixed: exit 1"
has "$OUT" "REFUSED — the three settings do not hold one text" "S5 mixed: refused"
build; state rf-price2; setkey ai_fact_kit_taxes "PLANT_OWNTEXT Kit prices are fine."
run_one "$FWSH" YES
has "$OUT" "REFUSED — a setting holds a text this script does not know" "S5 another text: refused"
hasnt "$OUT$LOGT" "PLANT_OWNTEXT" "S5 another text is never printed"
check "$(texts | grep -c "file=$INTERIM |")" 2 "S5 the other two unchanged"

scen S6 "a differing kept copy: refused, unchanged" 2
build; state rf-price2; setall "$O9"
printf '%s' '{"ai_fact_kit_taxes":null,"ai_fact_prices":null,"connection_quote_tax_line":null}' > "$(KEPT)"; chmod 600 "$(KEPT)"
run_one "$FWSH" YES
has "$OUT" "REFUSED — a kept copy from an earlier run holds other values" "S6 refused"
if filethree "$O9"; then ok "S6 unchanged"; else bad "S6 unchanged" "$(texts)"; fi

scen S7 "5.18.108 installed: the write refused; --status still reads" 4
build "$OLD_COMMIT"; state rf-price2; setall "$O9"
run_one "$FWSH" YES
has "$OUT" "REFUSED — the installed plugin does not carry Part FW's sentence" "S7 the write refused"
if filethree "$O9"; then ok "S7 unchanged"; else bad "S7 unchanged" "$(texts)"; fi
run_one "$FWSH" - --status
check "$RC" 0 "S7 --status: exit 0 (no terminal needed)"
has "$OUT" "== read only: nothing was changed (state: amount:123456) ==" "S7 --status reads the O-9 state"

scen S8 "--restore: O-9's sentence back exactly, an absent key cleared" 5
build; state rf-price2; setall "$O9"; setkey connection_quote_tax_line ""
run_one "$FWSH" YES
has "$OUT" "REFUSED — the three settings do not hold one text" "S8 control: O-9 in two, absent in one is mixed"
build; state rf-price2; setall "$O9"
run_one "$FWSH" YES
run_one "$FWSH" RESTORE --restore
check "$RC" 0 "S8 restore: exit 0"
if filethree "$O9"; then ok "S8 the O-9 sentence with its amount, exactly, in all three files"; else bad "S8 restored" "$(texts)"; fi
check "$(ls "$SB/logs/"fw-wording-kept-restored-*.json 2>/dev/null | wc -l)" 1 "S8 the kept copy renamed"
build; state rf-price2
php -r '$f=$argv[1]."/kyc_config.json"; $c=json_decode(file_get_contents($f),true); foreach (["ai_fact_kit_taxes","ai_fact_prices","connection_quote_tax_line"] as $k) unset($c[$k]); file_put_contents($f,json_encode($c));' "$D"
run_one "$FWSH" YES; run_one "$FWSH" RESTORE --restore
check "$(texts | grep -c 'file=- |')" 3 "S8 absent before: absent again after --restore"

scen S9 "the switches gate neither mode" 2
build; state rf-price2; setall "$O9"; setkey quote_fees_enabled 1; setkey connection_quote_full_enabled 1
run_one "$FWSH" YES
check "$RC" 0 "S9 switches on: the write runs"
run_one "$FWSH" RESTORE --restore
check "$RC" 0 "S9 switches on: --restore runs"

scen S10 "no terminal, a root-owned book: refused" 2
build; state rf-price2; setall "$O9"
run_one "$FWSH" -
has "$OUT" "REFUSED — it asks you to type a word: run it in a terminal" "S10 no terminal: refused"
chown 0:0 "$D/plugin.sqlite3"
run_one "$FWSH" YES
has "$OUT" "REFUSED — the book is root's" "S10 a root-owned book: refused"

scen S11 "uCRM's price changed: refreshed; the first kept copy stays" 3
build; state rf-price2; setall "$O9"
run_one "$FWSH" YES
state rf-price3
run_one "$FWSH" YES
check "$RC" 0 "S11 exit 0"
if allthree "$F460"; then ok "S11 the sentence follows uCRM's price"; else bad "S11 refreshed" "$(texts)"; fi
check "$(php -r '$k=json_decode(file_get_contents($argv[1]),true); echo count(array_filter($k, fn($v) => $v === $argv[2]));' "$(KEPT)" "$O9")" 3 "S11 the kept copy still holds the O-9 values"

scen S12 "the O-9 pattern and the price reading are fee-amount.php's" 2
A="$(php -r 'preg_match("/^const FA_RE = (.*);\$/m", file_get_contents($argv[1]), $m); echo eval("return " . $m[1] . ";");' "$FAPHP")"
B2="$(php -r 'preg_match("/^const FW_O9_RE = (.*);\$/m", file_get_contents($argv[1]), $m); echo eval("return " . $m[1] . ";");' "$FWPHP")"
check "$B2" "$A" "S12 FW_O9_RE equals FA_RE"
check "$(grep -c 'DN_FA_MODE=price' "$FWSH")" 1 "S12 the wrapper reads the price through fee-amount.php"

scen S13 "the readers' copies of the two patterns are FA_RE and FW_RE" 5
PAT() { php "$HERE/patterns.php" "$FAPHP" "$FWPHP" "$@"; }
check "$(PAT "$FAPHP" "$FWPHP")" "fee-amount.php: fa=1 fw=0 other=0
fw-wording.php: fa=1 fw=1 other=0" "S13 the comparison finds the constants themselves (its positive control)"
for f in lib/ai_check.php part-e-readings.php fee-wording-readings.php; do
  check "$(PAT "$SRCREPO/scripts/$f")" "$(basename "$f"): fa=1 fw=1 other=0" "S13 $f holds FA_RE and FW_RE exactly, and no other"
done
mkdir -p "$SB/pat"; sed 's/Each kit also has a one-time Regulatory Fee of UGX/Each kit has a one-time Regulatory Fee of UGX/' "$SRCREPO/scripts/part-e-readings.php" > "$SB/pat/part-e-readings.php"
check "$(PAT "$SB/pat/part-e-readings.php")" "part-e-readings.php: fa=1 fw=0 other=1" "S13 an altered copy is found (the control on the control)"
scen_close

# ── weakened copies: each must be caught ────────────────────────────────────────────────────────────────────────────
echo "-- X weakened copies"
mkcopy X1 php "    \$want = array_fill_keys(FW_KEYS, \$text);" "    \$want = ['connection_quote_tax_line' => \$text];"
build; state rf-price2; setall "$O9"; run_one "$WS" YES
if ended && ! allthree "$F450"; then ok "X1 caught (one key written: the kit note would print twice)"; else bad "X1 NOT caught" "$(texts)"; fi
mkcopy X2 sh '    *) if [ "$(cat "$KEPT")" = "$KJ" ]; then say "  the kept copy already holds exactly these: kept as it is"' '    *) if true; then printf "%s" "$KJ" > "$KEPT"'
build; state rf-price2; setall "$O9"; printf '%s' '{"ai_fact_kit_taxes":null,"ai_fact_prices":null,"connection_quote_tax_line":null}' > "$(KEPT)"; run_one "$WS" YES
if ended && [ "$RC" = 0 ]; then ok "X2 caught (a differing kept copy overwritten)"; else bad "X2 NOT caught" "$OUT"; fi
mkcopy X3 php "    if (preg_match(FW_O9_RE, \$v, \$m)) {" "    if (false) {"
build; state rf-price2; setall "$O9"; run_one "$WS" YES
if ended && [ "$RC" = 1 ]; then ok "X3 caught (O-9's sentence classed as other: refused)"; else bad "X3 NOT caught" "$OUT"; fi
mkcopy X4 sh '[ "$DEFAULTS" = "fw" ] || refuse' 'true || refuse'
build "$OLD_COMMIT"; state rf-price2; setall "$O9"; run_one "$WS" YES
if ended && [ "$RC" = 0 ]; then ok "X4 caught (written on 5.18.108)"; else bad "X4 NOT caught" "$OUT"; fi
mkcopy X5 sh 'if [ "$ANS" != "YES" ]; then' 'if false; then'
build; state rf-price2; setall "$O9"; run_one "$WS" no
if ended && allthree "$F450"; then ok "X5 caught (saved without YES)"; else bad "X5 NOT caught" "$OUT"; fi
mkcopy X6 sh 'if [ "$ANS" != "RESTORE" ]; then' 'if false; then'
build; state rf-price2; setall "$O9"; run_one "$FWSH" YES; run_one "$WS" no --restore
if ended && filethree "$O9"; then ok "X6 caught (restored without RESTORE)"; else bad "X6 NOT caught" "$OUT"; fi

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
