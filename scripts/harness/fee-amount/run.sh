#!/usr/bin/env bash
#
# run.sh — the harness for scripts/fee-amount-now.sh, scripts/fee-amount-restore.sh and scripts/fee-amount.php (the
# Regulatory Fee's amount in the three tax sentences; owner, 19 Dec, O-9), as root, from any folder. It leaves nothing
# behind. Run it ALONE: never beside a release suite pass or a rehearsal (known limit 6).
#
# A sandbox install: the INSTALLED plugin tree (5.18.108, git archive 3767406), with its ucrm.json, a data folder and a
# WAL-mode book from ../fee-wording-readings/build.php (the three texts hold the interim sentence of 11 Dec; the store
# row's connection_quote_tax_line differs, as the screens and the files can), a fake uCRM (ucrm.php under php -S) that
# logs every request, and a fake `docker` that runs `exec -u UID:GID -e K=V` through setpriv as uid 1000. The answer the
# scripts read from the terminal comes from a file (DNB_TTY_IN). Scenarios:
#   S1  interim → YES: the three texts carry the amount sentence (file and store row), read back; the log is mode 600;
#       uCRM asked GET products only, with the plugin's key; the plugin tree unchanged; nothing planted printed
#   S2  run again: nothing to do         S3  uCRM's price changed: the sentence follows it
#   S4  any answer but YES: nothing changed
#   S5  uCRM refuses (500), no "Regulatory Fee", two of them, a price not whole, zero, a string: each refused, unchanged
#   S6  two pages of products: the fee on the second is found; a page repeated: refused at the second request
#   S7  the texts mixed, or one another text: refused, unchanged
#   S8  another installed commit; a root-owned book; no terminal: refused
#   S9  restore: amount → RESTORE → interim; interim → nothing to restore; another answer: unchanged; another text: refused
# then weakened copies — each must be caught, and each run must reach its own last line.
#
# Every block declares how many assertions it makes, and a block that makes another number FAILS.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRCREPO="$(cd "$HERE/../../.." && pwd)"
COMMIT=3767406
PLUGIN=dishnet-hybrid-sudan
NOW="$SRCREPO/scripts/fee-amount-now.sh"; RES="$SRCREPO/scripts/fee-amount-restore.sh"; PHPF="$SRCREPO/scripts/fee-amount.php"
BUILD="$SRCREPO/scripts/harness/fee-wording-readings/build.php"
[ "$(id -u)" = 0 ] || { echo "run as root (it drops to uid 1000 for the container's user)"; exit 2; }
command -v setpriv >/dev/null || { echo "setpriv is needed"; exit 2; }
git -C "$SRCREPO" cat-file -e "$COMMIT^{commit}" 2>/dev/null || { echo "this checkout lacks $COMMIT"; exit 2; }

SB="$(mktemp -d /tmp/feeamt-XXXXXX)"; chmod 755 "$SB"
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
mkdir -p "$SB/plugins" "$SB/bin" "$SB/logs" "$SB/ucrm-state"
git -C "$SRCREPO" archive "$COMMIT" "$PLUGIN" | tar -x -C "$SB/plugins" || { echo "archive failed"; exit 2; }
P="$SB/plugins/$PLUGIN"; D="$SB/plugins/.$PLUGIN-data"
PORT=$(( 20000 + RANDOM % 20000 ))
: > "$SB/ucrm.log"; chmod 666 "$SB/ucrm.log"
INTERIM="Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price."
sentence() { printf "Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee of UGX %s, the kit's registration fee, charged on top of the kit price." "$1"; }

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
start_ucrm() { UCRM_LOG="$SB/ucrm.log" UCRM_STATE="$SB/ucrm-state" php -S "127.0.0.1:$PORT" "$HERE/ucrm.php" >/dev/null 2>&1 & UPID=$!
               for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/api/v2.1/products" && break; sleep 0.1; done; : > "$SB/ucrm.log"; }
build() { php -d log_errors=0 "$BUILD" "$P" "$D" "http://127.0.0.1:$PORT" >/dev/null || { echo "build.php failed"; exit 2; }
          chown -R 1000:1000 "$SB/plugins"; chmod 755 "$SB/plugins"; }
state() { rm -f "$SB/ucrm-state/"*; local f; for f in "$@"; do : > "$SB/ucrm-state/$f"; done; }
# the three texts as the assistant reads them (the file) and as the screens do (the store row): one line each, k=v
texts() { php -r '
  $f = json_decode((string)file_get_contents($argv[1] . "/kyc_config.json"), true);
  $p = new PDO("sqlite:" . $argv[1] . "/plugin.sqlite3"); $s = json_decode((string)$p->query("SELECT data FROM kyc_config WHERE id = 0")->fetchColumn(), true);
  foreach (["ai_fact_kit_taxes", "ai_fact_prices", "connection_quote_tax_line"] as $k) echo $k, " file=", $f[$k] ?? "-", " | store=", $s[$k] ?? "-", "\n";' "$D"; }
allthree() {  # $1 = text: 0 when all three keys hold it in the file and the store row
  local t; t="$(texts)"; [ "$(grep -cF -- "file=$1 | store=$1" <<< "$t")" = 3 ]; }
setkey() { php -r '$f=$argv[1]."/kyc_config.json"; $c=json_decode(file_get_contents($f),true); $c[$argv[2]]=$argv[3]; file_put_contents($f,json_encode($c,JSON_UNESCAPED_UNICODE|JSON_UNESCAPED_SLASHES));' "$D" "$1" "$2"; }
snap() { (cd "$P" && find . -type f -print0 | sort -z | xargs -0 sha256sum); }
fresh() { build; state "$@"; }
run_one() {  # $1 = the wrapper, $2 = the answer typed (or - for no terminal); sets OUT, RC, LOGF, LOGT
  local w="$1" a="$2"; rm -f "$SB/logs/"fee-amount-*.log; : > "$SB/docker.log"; : > "$SB/ucrm.log"
  if [ "$a" = - ]; then TIN=/nonexistent/tty; else printf '%s\n' "$a" > "$SB/answer"; TIN="$SB/answer"; fi
  : > "$SB/ttyout"
  OUT="$(PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_TTY_IN="$TIN" DNB_TTY_OUT="$SB/ttyout" bash "$w" 2>&1 </dev/null)"; RC=$?
  LOGF="$(ls "$SB/logs/"fee-amount-*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
}
leaks() { local t="$1" l=""
  for s in PLANT_APPKEY_x9 PLANT_NOTE1 PLANT_NOTE2 PLANT_ERRBODY PLANT_ITEM PLANT_ALERT PLANT_STOREALERT 127.0.0.1 "$PORT" 0700000301; do grep -qF -- "$s" <<< "$t" && l="$l $s"; done
  printf '%s' "${l:- none}"; }
mkcopy() {  # $1 = id, $2 = which file (now|res|php), then anchor/replacement pairs, each anchor exactly once; sets WN, WR
  local d="$SB/w-$1"; rm -rf "$d"; mkdir -p "$d"; cp "$NOW" "$RES" "$PHPF" "$d/"; local id="$1" f
  case "$2" in now) f="$d/fee-amount-now.sh" ;; res) f="$d/fee-amount-restore.sh" ;; php) f="$d/fee-amount.php" ;; esac; shift 2
  python3 -I -c 'import sys
s = open(sys.argv[1]).read(); p = sys.argv[2:]
assert p and len(p) % 2 == 0, "pairs"
for a, b in zip(p[0::2], p[1::2]):
    assert s.count(a) == 1, ("anchor", a[:60], s.count(a))
    s = s.replace(a, b)
open(sys.argv[1], "w").write(s)' "$f" "$@" || { bad "$id: the copy could not be made"; return 1; }
  WN="$d/fee-amount-now.sh"; WR="$d/fee-amount-restore.sh"
}
ended() { grep -qE '^The log: |REFUSED' <<< "$OUT"; }
for f in ok bad check has hasnt scen scen_close start_ucrm build state texts allthree setkey snap fresh run_one leaks mkcopy ended; do
  declare -F "$f" >/dev/null || { echo "harness: $f is not defined before the first scenario"; exit 2; }
done

start_ucrm
S437="$(sentence 437,036)"; S450="$(sentence 450,000)"

scen S1 "interim → YES: the amount sentence everywhere, read back" 14
fresh
B="$(snap)"
run_one "$NOW" YES
check "$RC" 0 "S1 exit 0"
has "$OUT" "the Regulatory Fee: product id 42, UGX 437,036" "S1 the price read from uCRM, by product id"
has "$OUT" "  $S437" "S1 the sentence shown before the question"
has "$(cat "$SB/ttyout")" "Type YES to save it" "S1 the question goes to the terminal"
if allthree "$S437"; then ok "S1 all three texts hold the amount sentence, in the file and in the store row"; else bad "S1 all three texts" "$(texts)"; fi
has "$OUT" "== saved: the assistant names the fee with its amount from its next reply ==" "S1 it says saved"
check "$(stat -c %a "$LOGF")" 600 "S1 the log is mode 600"
check "$LOGT" "$(grep -v '^fee-amount-now: REFUSED' <<< "$OUT")" "S1 the log holds what the terminal showed"
check "$(grep -cv '^GET /api/v2.1/products?limit=200&offset=0 key=PLANT_APPKEY_x9$' "$SB/ucrm.log")" 0 "S1 uCRM asked GET products only, with the plugin's key"
check "$(grep -c '' "$SB/ucrm.log")" 1 "S1 one request"
check "$(snap)" "$B" "S1 the plugin tree is unchanged (the settings live in the data folder)"
check "$(leaks "$OUT$LOGT")" " none" "S1 nothing planted, no key, no address"
hasnt "$(cat "$SB/docker.log")" "-u 0:" "S1 never as root in the container"
has "$OUT" "connection_quote_tax_line  the interim sentence of 11 Dec (no amount) · store row: DIFFERENT" "S1 before: the store row's differing text is reported"

scen S2 "run again: nothing to do" 3
run_one "$NOW" YES
check "$RC" 0 "S2 exit 0"
has "$OUT" "All three already carry the sentence with this amount: nothing to do." "S2 nothing to do"
hasnt "$(cat "$SB/ttyout")" "Type YES" "S2 no question asked"

scen S3 "the price changed in uCRM: the sentence follows it" 3
state rf-price2
run_one "$NOW" YES
check "$RC" 0 "S3 exit 0"
has "$OUT" "UGX 450,000" "S3 the new price"
if allthree "$S450"; then ok "S3 all three updated"; else bad "S3 all three updated" "$(texts)"; fi

scen S4 "an answer other than YES: nothing changed" 3
fresh
run_one "$NOW" yes
check "$RC" 1 "S4 exit 1"
has "$OUT" "answered something other than YES: nothing was changed" "S4 it says so"
if allthree "$INTERIM" || [ "$(texts | grep -c "file=$INTERIM")" = 3 ]; then ok "S4 the files still hold the interim sentence"; else bad "S4 unchanged" "$(texts)"; fi

scen S5 "uCRM's price unusable: refused, unchanged" 12
for v in prod500 rf-none rf-two rf-frac rf-zero rf-string; do
  fresh "$v"
  run_one "$NOW" YES
  check "$RC" 1 "S5 $v: exit 1"
  if [ "$(texts | grep -c "file=$INTERIM")" = 3 ] && grep -q "REFUSED — the price could not be read from uCRM. Nothing was changed." <<< "$OUT"; then ok "S5 $v: refused, nothing changed"
  else bad "S5 $v: refused, nothing changed" "$OUT"; fi
done

scen S6 "two pages: found on the second; a repeated page: refused at once" 5
fresh many
run_one "$NOW" YES
check "$RC" 0 "S6 two pages: exit 0"
check "$(grep -c 'offset=200' "$SB/ucrm.log")" 1 "S6 the second page asked"
fresh many repeat
run_one "$NOW" YES
check "$RC" 1 "S6 a repeated page: exit 1"
has "$OUT" "uCRM repeated a page of products" "S6 it says why"
check "$(grep -c '' "$SB/ucrm.log")" 2 "S6 a repeated page: it stops at the second request (never the 20-page cap)"

scen S7 "the texts mixed, or another text: refused, unchanged" 4
fresh; setkey ai_fact_prices "$S437"
run_one "$NOW" YES
check "$RC" 1 "S7 mixed: exit 1"
has "$OUT" "REFUSED — the three settings do not hold one sentence" "S7 mixed: refused"
fresh; setkey ai_fact_kit_taxes "PLANT_OWNTEXT Kit prices are fine."
run_one "$NOW" YES
has "$OUT" "REFUSED — a setting holds a text this script did not write" "S7 another text: refused"
hasnt "$OUT$LOGT" "PLANT_OWNTEXT" "S7 another text is never printed"

scen S8 "another commit, a root-owned book, no terminal, 5.18.109 installed: refused" 5
fresh; printf '771a3c1\n' > "$P/.deployed-commit"
run_one "$NOW" YES
has "$OUT" "REFUSED — the installed plugin is not 5.18.108" "S8 another commit: refused"
fresh; chown 0:0 "$D/plugin.sqlite3"
run_one "$NOW" YES
has "$OUT" "REFUSED — the book is root's" "S8 a root-owned book: refused"
fresh
run_one "$NOW" -
has "$OUT" "REFUSED — it asks you to type YES: run it in a terminal" "S8 no terminal: refused"
fresh; cp -p "$P/manifest.json" "$SB/manifest.keep"
php -r '$f=$argv[1]."/manifest.json"; $m=json_decode(file_get_contents($f),true); $m["information"]["version"]="5.18.109"; file_put_contents($f,json_encode($m));' "$P"
run_one "$NOW" YES
if [ "$RC" = 1 ] && grep -qF "fee-amount-now: RETIRED on 5.18.109 (root docs/80 §FW.3.2): the wording is scripts/fw-wording.sh" <<< "$OUT" && [ "$(texts | grep -c "file=$INTERIM")" = 3 ]; then ok "S8 5.18.109 installed: fee-amount-now refuses first, with the pointer, nothing changed"; else bad "S8 5.18.109: fee-amount-now" "$OUT"; fi
run_one "$RES" RESTORE
if [ "$RC" = 1 ] && grep -qF "fee-amount-restore: RETIRED on 5.18.109" <<< "$OUT" && [ -z "$LOGF" ]; then ok "S8 5.18.109 installed: fee-amount-restore refuses first, writes no log"; else bad "S8 5.18.109: fee-amount-restore" "$OUT"; fi
cp -p "$SB/manifest.keep" "$P/manifest.json"

scen S9 "restore" 8
fresh
run_one "$NOW" YES
run_one "$RES" RESTORE
check "$RC" 0 "S9 restore: exit 0"
if allthree "$INTERIM"; then ok "S9 all three hold the interim sentence again, file and store row"; else bad "S9 restored" "$(texts)"; fi
run_one "$RES" RESTORE
has "$OUT" "All three already hold the interim sentence: nothing to restore." "S9 again: nothing to restore"
run_one "$NOW" YES
run_one "$RES" restore
check "$RC" 1 "S9 another answer: exit 1"
if allthree "$S437"; then ok "S9 another answer: unchanged"; else bad "S9 another answer: unchanged" "$(texts)"; fi
setkey connection_quote_tax_line "PLANT_OWNTEXT2"
run_one "$RES" RESTORE
has "$OUT" "REFUSED — a setting holds a text fee-amount-now.sh did not write" "S9 another text: refused"
hasnt "$OUT$LOGT" "PLANT_OWNTEXT2" "S9 another text is never printed"
has "$(cat "$SB/docker.log")" "DN_FA_MODE=status" "S9 the restore reads before it writes"
scen_close

# ── weakened copies: each must be caught ────────────────────────────────────────────────────────────────────────────
echo "-- X weakened copies"
mkcopy X1 php "    if (count(\$rf) !== 1) {" "    if (count(\$rf) < 1) {"
fresh rf-two; run_one "$WN" YES
if ended && [ "$RC" = 0 ]; then ok "X1 caught (two fee products no longer refused)"; else bad "X1 NOT caught" "$OUT"; fi
mkcopy X2 php "abs(\$p - round(\$p)) > 0.0001" "false"
fresh rf-frac; run_one "$WN" YES
if ended && [ "$RC" = 0 ]; then ok "X2 caught (a price that is not whole no longer refused)"; else bad "X2 NOT caught" "$OUT"; fi
mkcopy X3 now 'if [ "$ANS" != "YES" ]; then' 'if false; then'
fresh; run_one "$WN" no
if ended && allthree "$S437"; then ok "X3 caught (saved without YES)"; else bad "X3 NOT caught" "$OUT"; fi
mkcopy X4 now '  interim|amount:[1-9]*) ;;' '  interim|amount:[1-9]*|other) ;;'
fresh; setkey ai_fact_kit_taxes "PLANT_OWNTEXT3"; run_one "$WN" YES
if ended && [ "$RC" = 0 ]; then ok "X4 caught (another text overwritten)"; else bad "X4 NOT caught" "$OUT"; fi
mkcopy X5 php "    \$want = array_fill_keys(FA_KEYS, \$text);" "    \$want = ['connection_quote_tax_line' => \$text];"
fresh; run_one "$WN" YES
if ended && ! allthree "$S437"; then ok "X5 caught (only one text changed: the kit note would print twice)"; else bad "X5 NOT caught" "$(texts)"; fi
mkcopy X6 now 'PRICE="$(printf '"'"'%s\n'"'"' "$PO" | sed -n '"'"'s/^PRICE //p'"'"')"' 'PRICE=437036'
fresh rf-price2; run_one "$WN" YES
if ended && allthree "$S437"; then ok "X6 caught (a fixed amount, not uCRM's)"; else bad "X6 NOT caught" "$OUT"; fi
mkcopy X7 res 'if [ "$ANS" != "RESTORE" ]; then' 'if false; then'
fresh; run_one "$NOW" YES; run_one "$WR" no
if ended && allthree "$INTERIM"; then ok "X7 caught (restored without RESTORE)"; else bad "X7 NOT caught" "$OUT"; fi
mkcopy X8 php "        if (\$first > 0 && isset(\$seen[\$first])) {" "        if (false) {"
fresh many repeat; run_one "$WN" YES
if ended && [ "$(grep -c '' "$SB/ucrm.log")" != 2 ]; then ok "X8 caught (a repeated page read as more products: $(grep -c '' "$SB/ucrm.log") requests)"; else bad "X8 NOT caught" "$OUT"; fi

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
