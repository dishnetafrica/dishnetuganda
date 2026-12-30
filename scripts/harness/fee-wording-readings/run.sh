#!/usr/bin/env bash
#
# run.sh — the harness for scripts/fee-wording-readings.{sh,php} (Part FW's read-only readings, root docs/80 §FW.5), as
# root, from any folder. It leaves nothing behind. Run it ALONE: never beside a release suite pass or a rehearsal
# (known limit 6).
#
# A sandbox install: the INSTALLED plugin tree (5.18.108, git archive 3767406), its ucrm.json, a data folder with
# kyc_config.json and a WAL-mode book built with the plugin's own migrations by build.php (fictitious records; planted
# PLANT_* strings and 07000003xx numbers that must never be printed), the kept file in the log folder, a fake uCRM
# (ucrm.php under php -S) that logs every request, and a fake `docker` that runs `exec -u UID:GID -e K=V` through setpriv
# as uid 1000 and logs its arguments. Scenarios:
#   S1  the default run: each reading's expected lines; privacy; read-only (the plugin's files unchanged, the book's bytes
#       unchanged — only its -wal and -shm may appear, as from any reader; no copy left; uCRM asked GET only, on the
#       reader's paths, with the plugin's key; the kept text never on a command line); the log mode 600 = the terminal
#   S2  surcharges answers a JSON object ({} itself decodes as [], which is S1)   S3  it answers HTML: each its own reason
#   S4  uCRM down: N-FW1, 2, 6 NOT READ, the book still read        S5  wrong arguments: refused, no log, nothing read
#   S6  a root-owned book: refused                  S7  the kept file: absent, restored, another text, the interim, not JSON
#   S8  Support Charges billed (a service, an invoice), and typed lines named like it
#   S9  service surcharges: one 404 (PARTIAL), then three 500s in a row (the rest not asked, NOT READ)
#   S10 invoices: exactly one full page (complete), a repeated page, an invoice with no date (each PARTIAL)
#   S11 no kit invoice or quotation: INCONCLUSIVE   S12 a copy left by an interrupted run: swept, before and after
#   S13 no Knowledge Base or follow-up tables       S14 a closing whose thread was stored after it: not rebuilt
#   S15 no quoting organization: direct mode not in effect          S16 --since 20 days ago
#   S17 a PHP warning: counted and placed, never its text           S18 the reader stops after the copy: copy removed
#   S19 the wrapper's mask and the reader's stderr, through a stand-in reader                 S20 no services at all
#   S21 a book that cannot be copied: the book's readings NOT READ, uCRM's still made
#   S22 the reader's copy of a legacy sentence altered: it stops before reading anything
#   S23 a service's surcharge uCRM's (empty) list does not name: N-FW1 NOT settled, never "billed to no service"
#   S24 a hardware list with no readable row: INCONCLUSIVE, "not judged"
#   S25 Ctrl-C on the wrapper while a reader holds a copy: the wrapper's trap sweeps it
#   S26 the container cannot be asked whether a copy is left: NOT CLEAN, exit 3
#   S27 a settings file the book's owner cannot read: N-FW4 NOT READ, never "absent"
#   S28 uCRM's products unreadable, the rest read: N-FW1 NOT settled; N-FW2 and N-FW6 say kits were found by name only
#   S29 a copy folder the book's owner cannot remove (root's): could NOT be removed, NOT CLEAN, exit 3
#   S30 5.18.109 (root docs/80 §FW.3.7, PE-3): O-9's sentence and Part FW's with the fee's amount named by N-FW4, a changed
#       amount still named, a misformatted one not; the reader's copy of a pattern altered: it stops before reading anything
# then weakened copies — each must be caught, and each run must reach the reader's last line (a crashed copy proves
# nothing): of the reader (R1–R29, in block R) and of the wrapper (X1–X11, in block X). The sandbox's plugin tree belongs
# to uid 1000, the reader's user, so a write into it, or into the vault beside it, would show in S1's snapshot.
#
# Every block declares how many assertions it makes, and a block that makes another number FAILS. A command the harness
# cannot find is recorded and FAILS at the end, and every helper must be defined before the first scenario.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRCREPO="$(cd "$HERE/../../.." && pwd)"
COMMIT=3767406
PLUGIN=dishnet-hybrid-sudan
WRAP="$SRCREPO/scripts/fee-wording-readings.sh"; READ="$SRCREPO/scripts/fee-wording-readings.php"
[ "$(id -u)" = 0 ] || { echo "run as root (it drops to uid 1000 for the container's user)"; exit 2; }
command -v setpriv >/dev/null || { echo "setpriv is needed"; exit 2; }
git -C "$SRCREPO" cat-file -e "$COMMIT^{commit}" 2>/dev/null || { echo "this checkout lacks $COMMIT"; exit 2; }

SB="$(mktemp -d /tmp/fwrd-XXXXXX)"; chmod 755 "$SB"
UPID=""
cleanup() { [ -n "$UPID" ] && kill "$UPID" 2>/dev/null; wait 2>/dev/null; rm -rf "${SB:?}"; }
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
mkdir -p "$SB/plugins" "$SB/bin" "$SB/logs" "$SB/ucrm-state" "$SB/ctmp"
chmod 1777 "$SB/ctmp"
git -C "$SRCREPO" archive "$COMMIT" "$PLUGIN" | tar -x -C "$SB/plugins" || { echo "archive failed"; exit 2; }
chown -R 1000:1000 "$SB/plugins"   # as on a server where the plugin's user owns the tree: the reader could write there
P="$SB/plugins/$PLUGIN"; D="$SB/plugins/.$PLUGIN-data"
PORT=$(( 20000 + RANDOM % 20000 ))
: > "$SB/ucrm.log"; chmod 666 "$SB/ucrm.log"
start_ucrm() { UCRM_LOG="$SB/ucrm.log" UCRM_STATE="$SB/ucrm-state" php -S "127.0.0.1:$PORT" "$HERE/ucrm.php" >/dev/null 2>&1 & UPID=$!
               for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/api/v2.1/products" && break; sleep 0.1; done; : > "$SB/ucrm.log"; }
stop_ucrm() { [ -n "$UPID" ] && { kill "$UPID" 2>/dev/null; wait "$UPID" 2>/dev/null; }; UPID=""; }
build() { php -d log_errors=0 "$HERE/build.php" "$P" "$D" "http://127.0.0.1:$PORT" "$@" >/dev/null || { echo "build.php failed"; exit 2; }
          chown -R 1000:1000 "$D"; chmod 755 "$SB/plugins"; }
state() { rm -f "$SB/ucrm-state/"*; local f; for f in "$@"; do : > "$SB/ucrm-state/$f"; done; }
OLD_TAX_LINE='Kit prices include all taxes — URA taxes and the UCC registration fee are already in them.'
OLD_TEXT='All prices include all taxes — URA taxes and UCC charges are already in them.'
INTERIM="Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price."
kept() {  # $1 = ai_fact_kit_taxes's JSON value, $2 = ai_fact_prices's; the third is null, as the kept file holds it
  rm -f "$SB/logs/"tax-wording-kept*.json
  printf '{"kept_at":"2026-12-11T09:14:02+00:00","values":{"ai_fact_kit_taxes":%s,"ai_fact_prices":%s,"connection_quote_tax_line":null}}\n' "$1" "$2" > "$SB/logs/tax-wording-kept.json"
  chmod 600 "$SB/logs/tax-wording-kept.json"
}
O9A="Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee of UGX 234,567, the kit's registration fee, charged on top of the kit price."
O9B="Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee of UGX 1,234,567, the kit's registration fee, charged on top of the kit price."
O9X="Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee of UGX 234567, the kit's registration fee, charged on top of the kit price."
FWA="Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee of UGX 234,567, paid on top of the kit price."
setkeys() {  # $1 $2 $3 = ai_fact_kit_taxes, ai_fact_prices, connection_quote_tax_line, written into kyc_config.json (its owner kept)
  php -r '$f = $argv[1]; $c = json_decode(file_get_contents($f), true); foreach (["ai_fact_kit_taxes", "ai_fact_prices", "connection_quote_tax_line"] as $i => $k) $c[$k] = $argv[$i + 2];
    file_put_contents($f, json_encode($c, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));' "$D/kyc_config.json" "$1" "$2" "$3" || { echo "setkeys failed"; exit 2; }
}
kept_default() { kept "$(php -r 'echo json_encode($argv[1], JSON_UNESCAPED_UNICODE);' "$OLD_TAX_LINE")" "$(php -r 'echo json_encode($argv[1], JSON_UNESCAPED_UNICODE);' "$OLD_TEXT")"; }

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
run_wrap() {  # $1 = the wrapper (it reads the reader beside it); the rest = its arguments
  local w="$1"; shift; rm -f "$SB/logs/"fee-wording-readings-*.log; : > "$SB/docker.log"; : > "$SB/ucrm.log"
  OUT="$(PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_FW_TMP="$SB/ctmp" bash "$w" "$@" 2>&1 </dev/null)"; RC=$?
  LOGF="$(ls "$SB/logs/"fee-wording-readings-*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
}
leaks() {  # $1 = text: every planted string, fictitious number, key or address it holds (the cat line excluded)
  local t; t="$(grep -v '^The log: ' <<< "$1")"; local leaked=""
  for s in $(grep -ohE 'PLANT_[A-Za-z0-9_]+' "$HERE/build.php" "$HERE/ucrm.php" "$HERE/run.sh" | sort -u); do grep -qF "$s" <<< "$t" && leaked="$leaked $s"; done
  for s in 07000003 '700 000 3' 127.0.0.1 "port $PORT" "$PORT" 'URA taxes and' 'Monthly support' 'Starlink Standard Kit' 'Starlink Mini Kit' \
           2549117 1744223 4370361 5017771 5017772 3291177 3117771; do grep -qF -- "$s" <<< "$t" && leaked="$leaked $s"; done
  # the fake uCRM's ids: services 48201-48206, clients 48900-48906, service surcharges 487xx, invoices 61xxx, quotations 62xxx, lines 7xxxx
  grep -qE '(^|[^0-9])(48[2-9][0-9]{2}|6[12][0-9]{3}|7[0-9]{4})([^0-9]|$)' <<< "$t" && leaked="$leaked an-id"
  printf '%s' "${leaked:- none}"
}
privacy() { check "$(leaks "$1")" " none" "$2: nothing planted, no number, no typed label, no key, no address"; }
ended() { grep -qE '^== done: ' <<< "$OUT"; }
leftover() { find "$SB/ctmp" -mindepth 1 -maxdepth 1 -name 'fw-readings-*' | wc -l | tr -cd '0-9'; }
mkcopy() {  # $1 = id, $2 = which file (php|sh), then anchor/replacement pairs, each anchor exactly once; sets W
  local d="$SB/w-$1"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$READ" "$d/"; local f="$d/fee-wording-readings.$2" id="$1"; shift 2
  python3 -I -c 'import sys
s = open(sys.argv[1]).read(); p = sys.argv[2:]
assert p and len(p) % 2 == 0, "pairs"
for a, b in zip(p[0::2], p[1::2]):
    assert s.count(a) == 1, ("anchor", a[:60], s.count(a))
    s = s.replace(a, b)
open(sys.argv[1], "w").write(s)' "$f" "$@" || { bad "$id: the copy could not be made"; return 1; }
  W="$d/fee-wording-readings.sh"
}
caught() {  # $1 id, $2 yes|no, $3 what; a copy that did not reach its last line proves nothing
  if ! ended; then bad "$1 not staged (the copy did not reach its last line)"; elif [ "$2" = yes ]; then ok "$1 caught ($3)"; else bad "$1 NOT caught ($3)"; fi
}
yn() { if grep -qF -- "$1" <<< "$OUT"; then echo yes; else echo no; fi; }   # the copy's output holds this line
ny() { if grep -qF -- "$1" <<< "$OUT"; then echo no; else echo yes; fi; }   # the copy's output lacks this line
standin() {  # a stand-in reader beside a copy of the wrapper: digits on stdout and on stderr; sets W
  local d="$SB/w-standin"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$d/"
  printf '%s\n' '<?php' 'echo "out 0700000399 PLANT_STDOUT\n"; fwrite(STDERR, "err 0700000398\n"); echo "== done: stand-in ==\n"; exit(0);' > "$d/fee-wording-readings.php"
  W="$d/fee-wording-readings.sh"
}
# S25 and X9: a stand-in reader beside a wrapper that makes a copy folder, says so, and sleeps; the wrapper is started in a
# session of its own and the whole session gets SIGINT (a Ctrl-C) once the log shows the copy exists. A background job of
# this (non-interactive) shell starts with SIGINT ignored, and bash cannot undo that: the launcher restores its default
# before it execs the wrapper, as the owner's terminal would have it.
trapin() {  # $1 = the wrapper to copy; sets W
  local d="$SB/w-trap"; rm -rf "$d"; mkdir -p "$d"; cp "$1" "$d/fee-wording-readings.sh"
  printf '%s\n' '<?php' '$d = getenv("TMPDIR") . "/fw-readings-trap00000001"; @mkdir($d, 0700); touch($d . "/copy.sqlite3"); echo "TRAPMARK\n"; sleep(30); echo "== done: stand-in ==\n";' > "$d/fee-wording-readings.php"
  W="$d/fee-wording-readings.sh"
}
trap_run() {  # runs $W, signals it, waits; sets TRAPLOG
  rm -f "$SB/logs/"fee-wording-readings-*.log
  PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_FW_TMP="$SB/ctmp" \
    python3 -I -c 'import os, signal, sys; signal.signal(signal.SIGINT, signal.SIG_DFL); os.setsid(); os.execvp(sys.argv[1], sys.argv[1:])' bash "$W" > "$SB/trap.out" 2>&1 < /dev/null & local sp=$!
  local n=0; until grep -qs TRAPMARK "$SB/logs/"fee-wording-readings-*.log || [ "$n" -ge 150 ]; do sleep 0.1; n=$((n + 1)); done
  kill -INT -- "-$sp" 2>/dev/null; wait "$sp" 2>/dev/null
  TRAPLOG="$(cat "$SB/logs/"fee-wording-readings-*.log 2>/dev/null)"
}
for f in ok bad check has hasnt hasre scen scen_close start_ucrm stop_ucrm build state kept kept_default snap run_wrap leaks privacy ended \
         leftover mkcopy caught yn ny standin trapin trap_run setkeys; do
  declare -F "$f" >/dev/null || { echo "harness: $f is not defined before the first scenario"; exit 2; }
done

start_ucrm
build; state; kept_default
D30="$(TZ=Africa/Kampala date -d "@$(( $(date +%s) - 30 * 86400 ))" +%F)"
D20="$(TZ=Africa/Kampala date -d "@$(( $(date +%s) - 20 * 86400 ))" +%F)"

# ── S1 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S1 "the default run" 64
BEFORE="$(snap)"; BOOK0="$(sha256sum "$D/plugin.sqlite3" | cut -d' ' -f1)"
run_wrap "$WRAP"
check "$RC" 0 "S1: exit 0"
has "$OUT" "  installed commit 3767406 · the reader " "S1: the header"
has "$OUT" "  the reader's eight fixed sentences match their recorded lengths and sha256 prefixes, and its two patterns with the fee's amount take their sentences" "S1: its constants checked"
has "$OUT" "  the installed escalation scan: each of the five legacy sentences escalates on \"ucc\"; the new and the interim sentences do not, nor the two with the fee's amount" "S1: the scan's controls"
has "$OUT" "  uCRM products: 7 read · Mini kit 1 (id 1) · Standard kit 1 (id 2) · Regulatory Fee 1 (id 30) · Support Charges 1 (id 31)" "S1: products resolved by name"
has "$OUT" "  surcharges uCRM defines: 0 — an empty answer ([] and {} decode alike), consistent with none ever created" "S1: an empty surcharge list is read, not NOT READ"
has "$OUT" "  services: 6 read · by status code: 0: 1 · 1: 3 · 2: 1 · 3: 1 (2 is ended; every other code is read below)" "S1: services by status"
has "$OUT" "  services not ended: 5 · their surcharges read: 5 of 5" "S1: every service not ended read"
has "$OUT" "    with any surcharge: 0 (an empty answer counts as none: [] and {} decode alike)" "S1: no service carries a surcharge"
has "$OUT" "    with a Support Charges surcharge (by surcharge id, or its exact name): 0" "S1: no Support Charges surcharge"
has "$OUT" "    surcharges on services that cannot be identified (not Support Charges by name, and their surcharge not in uCRM's list): 0" "S1: none left unidentified"
has "$OUT" "  invoices of the last 90 days: 126 read (1 outside the window, skipped) · by status code: 1: 2 · 3: 124 · proforma: 0" "S1: invoices, the window applied here"
has "$OUT" "    positive control: invoices with a line 126 · lines with a serviceId 120 · lines with a productId 8 · line types: custom: 2 · product: 8 · service: 120" "S1: the invoices' positive control"
has "$OUT" "    with a Support Charges line (by product id or its exact name): 0 invoice(s), 0 line(s)" "S1: no Support Charges line (the one outside 90 days skipped)"
has "$OUT" "  RESULT: Support Charges is billed to no service and on no invoice of 90 days" "S1: N-FW1's result"
has "$OUT" "  invoices of the last 60 days: 105 (from the 90-day reading)" "S1: N-FW2's window"
has "$OUT" "  invoices with a Starlink kit line: 4 — found by the kit's product id 3, by its exact name only 1 · with a Mini kit 1, a Standard kit only 3 · by status code: 1: 2 · 3: 2" "S1: kit invoices, by id and by name"
has "$OUT" "    with the Regulatory Fee (by product id or its exact name): 2 — of them with fewer fees than kits: 1" "S1: the fee by id (a typed label) and by name"
has "$OUT" "    WITHOUT the Regulatory Fee: 2 — by status code: 1: 2 · of them with a line named like \"regulatory\" or \"UCC\": 1" "S1: kit invoices without the fee"
has "$OUT" "  knowledge_items: 34 rows, 33 approved (only approved rows reach the prompt; of a \"tbc\" row only its title does)" "S1: the Knowledge Base's positive control"
has "$OUT" "  TBC_REGULATORY | present | tbc | disabled | seeded | yes | no | no | no" "S1: a seeded row, disabled"
has "$OUT" "  TOTAL_TO_GET_CONNECTED | present | fact | approved | edited by a person | NO | no | YES (answer) | no" "S1: an edited row, its editor never named"
has "$OUT" "  RULE_NEVER_CALCULATE_TAX | present | rule | approved | seeded | yes | YES (answer) | no | no" "S1: the rule names UCC"
has "$OUT" "  FEE_REGULATORY | ABSENT (the installed seed has none)" "S1: the new fact absent"
has "$OUT" "  ai_fact_kit_taxes          file: 142 bytes, sha256 bd5a 8cbf 75be — the interim sentence (live since 11 Dec)" "S1: a setting named by its hash"
has "$OUT" "                             store row: 92 bytes, sha256 afa4 b4c7 0f61 — ConnectionQuote::DEFAULT_TAX_LINE at 5.18.108" "S1: the store row differs, named"
has "$OUT" "  the three files' values are one text: yes" "S1: the files agree"
has "$OUT" "    ai_fact_kit_taxes          92 bytes, sha256 afa4 b4c7 0f61 — MATCHES ConnectionQuote::DEFAULT_TAX_LINE at 5.18.108" "S1: a kept value matched by sha256"
has "$OUT" "  compared: 2 of 3 · null: 1" "S1: the kept values' denominator"
has "$OUT" "    connection_quote_tax_line  null (the setting was absent then: the plugin's default, on the legacy list, was in effect)" "S1: a kept null"
has "$OUT" "  follow-ups closed \"escalated\" since" "S1: the closings' window"
has "$OUT" ": 13 — the gate (actor system, its word readable) 10 · the assistant's verdict (actor ai) 1 · staff or another actor 1 · actor system, its detail not recognised 1 · no closing event 0" "S1: closings by who closed them (outside 30 days, open and other reasons not counted)"
has "$OUT" "  the gate's closings by the word it recorded: refund: 2 · ucc: 8" "S1: the recorded words"
has "$OUT" "  threads rebuilt (the newest 60 of the messages stored by the closing, every body whole): 10 of 10 found the recorded word first" "S1: every thread rebuilt (F16 a local clock, F17 a later sync)"
has "$OUT" "    would no longer escalate: 4 of 10" "S1: the strip's effect (F1, F11 other case and spacing, F13 the 61st message, F17 the later sync not read)"
has "$OUT" "    would still escalate, by the first word left: cancel my: 1 · refund: 2 · ucc: 3" "S1: the words left"
has "$OUT" "    the word changed: ucc → cancel my: 1 · ucc → none: 4" "S1: the changes"
has "$OUT" "    of those still on \"ucc\": in a customer's message 2 · only in our own messages 1" "S1: a customer's UCC kept, a variant of ours found"
has "$OUT" "  quotations since $D30: 4 read (1 outside the window, skipped)" "S1: quotations of 30 days by default"
has "$OUT" "  quotations with a Starlink kit line: 3 — found by the kit's product id 2, by its exact name only 1" "S1: kit quotations"
has "$OUT" "    WITHOUT the Regulatory Fee: 2 — by status code: 1: 1 · 2: 1" "S1: kit quotations without the fee"
has "$OUT" "  the hardware list (the book's kyc_devices table): 7 rows, 6 readable" "S1: the hardware list read"
has "$OUT" "    named Support Charges: 3 — active as the KYC form reads it (is_active true) 0 · as the retailer app reads it (a missing or null is_active counts) 2" "S1: the two readings of active (a missing and a null is_active)"
has "$OUT" "  the uCRM catalogue: 4 record(s) · direct mode recorded: on · the quoting-organization gate: open (setting) · so the KYC form lists uCRM's own items (direct mode in effect)" "S1: direct mode with the gate"
has "$OUT" "    kept off the forms (hidden): 1 product(s) · Support Charges among them: yes" "S1: hidden, the ended record not counted"
has "$OUT" "    standard quotations in force: 1 · carrying the Regulatory Fee: 1 · carrying Support Charges: 0" "S1: the standard quotation"
has "$OUT" "  uCRM requests this run: 11 GET, 0 refused (refused must be 0)" "S1: eleven GETs"
has "$OUT" "  N-FW2: kit invoices of 60 days without the Regulatory Fee: 2 of 4; with fewer fees than kits: 1 — the interim sentence already says the fee is charged on top: for the owner AT ONCE" "S1: the owner's N-FW2 line"
has "$OUT" "  N-FW5: of 10 closing(s) by the gate in 30 days (rebuilt), 4 would no longer escalate with the strip (FW-O2)" "S1: the owner's N-FW5 line"
has "$OUT" "  N-FW3: TBC_REGULATORY seeded, disabled; TOTAL_TO_GET_CONNECTED edited by a person, approved, names URA; RULE_NEVER_CALCULATE_TAX seeded, approved, names UCC; FEE_REGULATORY absent" "S1: the owner's N-FW3 line"
has "$OUT" "  N-FW4: the files hold one text, the interim sentence (live since 11 Dec) · the store row differs: connection_quote_tax_line (ConnectionQuote::DEFAULT_TAX_LINE at 5.18.108)" "S1: the owner's N-FW4 line"
has "$OUT" "  N-FW7: an active Support Charges row in the hardware list: YES (0 by the KYC form's reading, 2 by the retailer app's); direct mode in effect: yes" "S1: the owner's N-FW7 line"
has "$OUT" "  N-FW5: the kept values match the legacy list (2 compared, 1 null)" "S1: the owner's kept-values line"
has "$OUT" "== done: every reading made — send the log ==" "S1: every reading made"
privacy "$OUT" "S1"
check "$(snap)" "$BEFORE" "S1: every file of the plugin and its data folder unchanged, none added (the book's -wal and -shm aside)"
check "$(sha256sum "$D/plugin.sqlite3" | cut -d' ' -f1)" "$BOOK0" "S1: the book's bytes unchanged"
check "$(leftover)" 0 "S1: no copy of the book left"
check "$(grep -vcE '^GET /api/v2\.1/(products|surcharges|clients/services|clients/services/[0-9]+/service-surcharges|invoices|quotes)(\?[A-Za-z0-9=&-]*)? key=PLANT_APPKEY_x9$' "$SB/ucrm.log")" 0 "S1: uCRM saw GET only, on the reader's paths, with the plugin's key"
check "$(grep -c 'URA taxes\|UCC registration\|UCC charges' "$SB/docker.log")" 0 "S1: the kept text never on a command line"
check "$(grep -E ' php .*-- ' "$SB/docker.log" | grep -vc -- '-u 1000:1000')" 0 "S1: the reader ran as the book's owner, never root"
check "$(stat -c %a "$LOGF")" 600 "S1: the log is mode 600"
check "$(stat -c %a "$SB/logs")" 700 "S1: its folder is mode 700"
check "$(grep -v '^The log: ' <<< "$OUT" | sed '/^$/d')" "$(sed '/^$/d' <<< "$LOGT")" "S1: the log holds what the terminal showed"

# ── S2, S3: the surcharge list's answers ─────────────────────────────────────────────────────────────────────────────
scen S2 "surcharges answers a JSON object" 2
state surobject; run_wrap "$WRAP"; state
has "$OUT" "  NOT READ — uCRM surcharges: uCRM answered a JSON object, not a list, on page 1" "S2: a JSON object, its own reason"
check "$RC" 3 "S2: exit 3"
scen S3 "surcharges answers HTML" 3
state surraw; run_wrap "$WRAP"; state
has "$OUT" "  NOT READ — uCRM surcharges: uCRM gave no usable answer on page 1 (an answer that is not JSON)" "S3: not JSON, its own reason"
check "$RC" 3 "S3: exit 3"
privacy "$OUT" "S3"

# ── S4: uCRM down ────────────────────────────────────────────────────────────────────────────────────────────────────
scen S4 "uCRM down" 8
stop_ucrm; run_wrap "$WRAP"; start_ucrm
check "$RC" 3 "S4: exit 3"
has "$OUT" "  NOT READ — uCRM products: uCRM gave no usable answer on page 1 (no connection)" "S4: products NOT READ"
has "$OUT" "  NOT READ — uCRM services: no service's surcharges could be read" "S4: N-FW1 NOT READ"
has "$OUT" "  N-FW1: NOT settled — a part could not be read (above)" "S4: N-FW1 not settled"
has "$OUT" "  N-FW2: NOT read" "S4: N-FW2 NOT read"
has "$OUT" "  N-FW6: NOT read" "S4: N-FW6 NOT read"
has "$OUT" "  TOTAL_TO_GET_CONNECTED | present | fact | approved | edited by a person" "S4: the book still read"
has "$OUT" "    would no longer escalate: 4 of 10" "S4: N-FW5 still read"

# ── S5: wrong arguments ──────────────────────────────────────────────────────────────────────────────────────────────
scen S5 "wrong arguments" 12
for a in "--since 2020-01-01" "--since $(date -u -d '+3 days' +%F)" "--since 2026-02-30" "--since x" "--until 2026-12-01" "--since $D30 --since $D30"; do
  # shellcheck disable=SC2086
  run_wrap "$WRAP" $a
  check "$RC" 1 "S5: refused: $a"
  check "$(ls "$SB/logs/"fee-wording-readings-*.log 2>/dev/null | wc -l)" 0 "S5: no log made: $a"
done

# ── S6: a root-owned book ────────────────────────────────────────────────────────────────────────────────────────────
scen S6 "a root-owned book" 3
chown 0:0 "$D/plugin.sqlite3"; run_wrap "$WRAP"; chown 1000:1000 "$D/plugin.sqlite3"
check "$RC" 1 "S6: refused"
has "$OUT" "the book is root's — this script never runs the reader as root" "S6: the reason"
check "$(wc -l < "$SB/ucrm.log")" 0 "S6: uCRM not asked"

# ── S7: the kept file ────────────────────────────────────────────────────────────────────────────────────────────────
scen S7 "the kept file" 15
rm -f "$SB/logs/"tax-wording-kept*.json; run_wrap "$WRAP"
has "$OUT" "  NOT READ — the kept values: there is no kept file" "S7: absent: NOT READ"
check "$RC" 3 "S7: absent: exit 3"
: > "$SB/logs/tax-wording-kept-restored-20261212T000000Z.json"; : > "$SB/logs/tax-wording-kept-restored-20261213T000000Z.json"; run_wrap "$WRAP"
has "$OUT" "there is no kept file (2 restored copies beside it: a restore ran)" "S7: restored copies counted"
kept '"PLANT_KEPTTEXT the kit, URA and the UCC fee"' 'null'; run_wrap "$WRAP"
has "$OUT" "NO MATCH: its text must be added to the legacy list before the build" "S7: another text: NO MATCH"
has "$OUT" "  N-FW5: the kept values do NOT all match the legacy list (ai_fact_kit_taxes): their texts go in the list before the build" "S7: for the owner"
privacy "$OUT" "S7: the kept text never printed"
kept "$(php -r 'echo json_encode($argv[1], JSON_UNESCAPED_UNICODE);' "$INTERIM")" 'null'; run_wrap "$WRAP"
has "$OUT" "NO MATCH with the legacy list (it is the interim sentence (live since 11 Dec))" "S7: the interim is not a legacy text"
printf 'PLANT_NOTJSON\n' > "$SB/logs/tax-wording-kept.json"; run_wrap "$WRAP"
has "$OUT" "  NOT READ — the kept values: the kept file is not what tax-wording-now.sh writes" "S7: not JSON"
check "$RC" 3 "S7: not JSON: exit 3"
kept null null; run_wrap "$WRAP"
has "$OUT" "  INCONCLUSIVE — no kept value to compare" "S7: all null: nothing compared, INCONCLUSIVE"
has "$OUT" "  N-FW5: the kept values INCONCLUSIVE (none to compare)" "S7: all null: for the owner"
printf '{"kept_at":"2026-12-11T09:14:02+00:00","values":{"ai_fact_kit_taxes":null}}\n' > "$SB/logs/tax-wording-kept.json"; run_wrap "$WRAP"
has "$OUT" "  NOT READ — the kept values: the kept file is not what tax-wording-now.sh writes" "S7: a key missing: not what keep writes"
check "$RC" 3 "S7: a key missing: exit 3"
kept_default; run_wrap "$WRAP"
has "$OUT" "  N-FW5: the kept values match the legacy list" "S7: the default kept file matches"
check "$RC" 0 "S7: exit 0 again"

# ── S8: Support Charges billed ───────────────────────────────────────────────────────────────────────────────────────
scen S8 "Support Charges billed" 9
state surlist svcsc invsc svc202; run_wrap "$WRAP"; state
has "$OUT" "  surcharges uCRM defines: 2 read · named Support Charges 1 (id 4) · named like \"support\" otherwise 0" "S8: the surcharge list"
has "$OUT" "    with a Support Charges surcharge (by surcharge id, or its exact name): 1 — by service status code: 1: 1" "S8: a service, by surcharge id (its label typed)"
has "$OUT" "    with a surcharge named like \"support\" otherwise: 1" "S8: a typed surcharge like it"
has "$OUT" "    with a Support Charges line (by product id or its exact name): 1 invoice(s), 1 line(s) — by invoice status code: 3: 1" "S8: an invoice, by product id (its label typed)"
has "$OUT" "    with a line named like \"support\" otherwise: 1" "S8: a typed invoice line like it"
has "$OUT" "  RESULT: Support Charges IS billed: 1 service(s), 1 invoice(s) of 90 days · named like \"support\" to look at: 1 service(s), 1 invoice(s)" "S8: the result, each count in its own unit"
has "$OUT" "    surcharges on services that cannot be identified (not Support Charges by name, and their surcharge not in uCRM's list): 0" "S8: surcharge 9 is in the list: identified"
has "$OUT" "FW-D1 and FW-D2 do NOT hold as written" "S8: for the owner"
privacy "$OUT" "S8"

# ── S9: service surcharges failing ───────────────────────────────────────────────────────────────────────────────────
scen S9 "service surcharges failing" 7
state svc404; run_wrap "$WRAP"
has "$OUT" "  services not ended: 5 · their surcharges read: 4 of 5 · failed 1 (HTTP 404: 1)" "S9: one 404 counted"
has "$OUT" "  PARTIAL — the surcharges of 1 service(s) could not be read" "S9: PARTIAL"
has "$OUT" "  N-FW1: NOT settled — none found in what was read, but the services were read only in part" "S9: never billed to no service"
check "$RC" 3 "S9: exit 3"
state svc500x3; run_wrap "$WRAP"; state
has "$OUT" "  services not ended: 5 · their surcharges read: 0 of 5 · failed 3 (HTTP 500: 3) · not asked, after three failures in a row: 2" "S9: three in a row, the rest not asked"
has "$OUT" "  NOT READ — no service's surcharges could be read" "S9: NOT READ"
check "$(grep -c 'service-surcharges' "$SB/ucrm.log")" 3 "S9: only three asked"

# ── S10: invoice pages ───────────────────────────────────────────────────────────────────────────────────────────────
scen S10 "invoice pages" 9
state inv100; run_wrap "$WRAP"
has "$OUT" "  invoices of the last 90 days: 100 read" "S10: one full page, then an empty one: complete"
hasnt "$OUT" "PARTIAL — uCRM invoices" "S10: not PARTIAL"
check "$(grep -c '^GET /api/v2.1/invoices' "$SB/ucrm.log")" 2 "S10: two pages asked"
state invrepeat; run_wrap "$WRAP"
has "$OUT" "  PARTIAL — uCRM invoices: uCRM repeated a page: the offset is not honoured, so only the first 100 rows were counted" "S10: a repeated page"
check "$RC" 3 "S10: exit 3"
has "$OUT" "  N-FW1: NOT settled — none found in what was read, but the invoices were read only in part" "S10: a repeated page: never billed on no invoice"
state invnodate; run_wrap "$WRAP"; state
has "$OUT" " · 1 with no readable date, NOT counted" "S10: an invoice with no date"
has "$OUT" "  PARTIAL — 1 invoice(s) carry no readable date" "S10: PARTIAL"
has "$OUT" "  N-FW2: (the invoices read only in part) kit invoices of 60 days without the Regulatory Fee: 2 of 4" "S10: the owner's N-FW2 line says so"

# ── S11: no kit ──────────────────────────────────────────────────────────────────────────────────────────────────────
scen S11 "no kit invoice or quotation" 4
state nokit; run_wrap "$WRAP"; state
has "$OUT" "  INCONCLUSIVE — no invoices with a kit line: nothing to compare" "S11: N-FW2 INCONCLUSIVE"
has "$OUT" "  INCONCLUSIVE — no quotations with a kit line: nothing to compare" "S11: N-FW6 INCONCLUSIVE"
has "$OUT" "  N-FW2: INCONCLUSIVE (no kit invoice of 60 days)" "S11: for the owner"
check "$RC" 3 "S11: exit 3"

# ── S12: a copy left by an interrupted run ───────────────────────────────────────────────────────────────────────────
scen S12 "a copy left by an interrupted run" 3
mkdir -p "$SB/ctmp/fw-readings-0123456789ab"; : > "$SB/ctmp/fw-readings-0123456789ab/copy.sqlite3"; chown -R 1000:1000 "$SB/ctmp/fw-readings-0123456789ab"
run_wrap "$WRAP"
has "$OUT" "  NOTE: 1 copy folder(s) left by an interrupted earlier run were removed" "S12: swept before"
check "$(leftover)" 0 "S12: none left"
check "$RC" 0 "S12: exit 0"

# ── S13: no Knowledge Base or follow-up tables ───────────────────────────────────────────────────────────────────────
scen S13 "no Knowledge Base or follow-up tables" 5
build no-kb; run_wrap "$WRAP"; build
has "$OUT" "  NOT READ — the book has no knowledge_items table" "S13: N-FW3 NOT READ"
has "$OUT" "  NOT READ — the book lacks followups, followup_events or wa_messages" "S13: N-FW5's closings NOT READ"
has "$OUT" "  the three files' values are one text: yes" "S13: N-FW4 still read"
has "$OUT" "    kept off the forms (hidden): 1 product(s)" "S13: N-FW7 still read"
check "$RC" 3 "S13: exit 3"

# ── S14: a thread stored after its closing ───────────────────────────────────────────────────────────────────────────
scen S14 "a thread stored after its closing" 4
build late; run_wrap "$WRAP"; build
has "$OUT" "10 of 11 found the recorded word first · no message left: 1" "S14: not rebuilt, counted"
has "$OUT" "  PARTIAL — 1 closing(s) could not be rebuilt as the gate read them: the counts below cover 10" "S14: PARTIAL"
has "$OUT" "    would no longer escalate: 4 of 10" "S14: the counts cover the rebuilt only"
check "$RC" 3 "S14: exit 3"

# ── S15: no quoting organization ─────────────────────────────────────────────────────────────────────────────────────
scen S15 "no quoting organization" 2
build gate-off; run_wrap "$WRAP"; build
has "$OUT" "direct mode recorded: on · the quoting-organization gate: closed (explicit-off) · so the KYC form lists the hardware list" "S15: the gate read beside the record"
has "$OUT" "direct mode in effect: no" "S15: for the owner"

# ── S16: --since ─────────────────────────────────────────────────────────────────────────────────────────────────────
scen S16 "--since 20 days ago" 3
run_wrap "$WRAP" --since "$D20"
has "$OUT" "  quotations since $D20: 3 read (2 outside the window, skipped)" "S16: the window"
has "$OUT" "  N-FW6: kit quotations since $D20 without the Regulatory Fee line: 1 of 2" "S16: for the owner"
check "$RC" 0 "S16: exit 0"

# ── S17: a PHP warning ───────────────────────────────────────────────────────────────────────────────────────────────
scen S17 "a PHP warning" 4
state listlabel; run_wrap "$WRAP"; state
hasre "$OUT" '^  \(a PHP notice or warning at line [0-9]+ of ' "S17: placed"
hasre "$OUT" '^== done: [0-9]+ PHP notice\(s\) or warning\(s\), placed above' "S17: counted"
check "$RC" 3 "S17: exit 3"
privacy "$OUT" "S17"

# ── S18: the reader stops after the copy ─────────────────────────────────────────────────────────────────────────────
scen S18 "the reader stops after the copy" 5
mkcopy S18 php "// ── N-FW3 ──" "throw new RuntimeException('PLANT_THROW 0700000399');
// ── N-FW3 ──" && run_wrap "$W"
hasre "$OUT" "^== the reader STOPPED: RuntimeException at line [0-9]+ of Standard input code \(its text is not printed\)" "S18: placed, never its text"
check "$RC" 3 "S18: exit 3"
check "$(leftover)" 0 "S18: the copy removed as the reader ended"
hasnt "$OUT" "the reader left" "S18: removed by the reader itself, not the wrapper's sweep"
privacy "$OUT" "S18"

# ── S19: the mask and stderr ─────────────────────────────────────────────────────────────────────────────────────────
scen S19 "the mask and the reader's stderr" 4
standin; run_wrap "$W"
has "$OUT" "out <digits> PLANT_STDOUT" "S19: stdout masked"
has "$OUT" "err <digits>" "S19: stderr masked"
has "$LOGT" "err <digits>" "S19: stderr in the log"
hasnt "$OUT$LOGT" "0700000398" "S19: no digits anywhere"

# ── S20: no services ─────────────────────────────────────────────────────────────────────────────────────────────────
scen S20 "no services at all" 3
state noservices; run_wrap "$WRAP"; state
has "$OUT" "  services: 0 read · by status code: none" "S20: none read"
has "$OUT" "  INCONCLUSIVE — no service that is not ended: nothing to read" "S20: INCONCLUSIVE"
check "$RC" 3 "S20: exit 3"

# ── S21: a book that cannot be copied ────────────────────────────────────────────────────────────────────────────────
scen S21 "a book that cannot be copied" 6
printf 'PLANT_NOTABOOK' > "$D/plugin.sqlite3"; chown 1000:1000 "$D/plugin.sqlite3"; run_wrap "$WRAP"; build
hasre "$OUT" "^  NOT READ — the book could not be copied \([A-Za-z]+ at line [0-9]+, its text not printed\)" "S21: the reason, never its text"
has "$OUT" "  N-FW7: NOT read" "S21: N-FW7 NOT read"
has "$OUT" "  RESULT: Support Charges is billed to no service and on no invoice of 90 days" "S21: uCRM still read"
check "$(leftover)" 0 "S21: nothing left"
check "$RC" 3 "S21: exit 3"
privacy "$OUT" "S21"

# ── S22: the reader's own constants ──────────────────────────────────────────────────────────────────────────────────
scen S22 "an altered legacy sentence" 4
mkcopy S22 php "=> 'All prices include all taxes — URA taxes and UCC charges are already in them.'," "=> 'All prices include all taxes — URA taxes and UCC fees are already in them.',"
run_wrap "$W"
has "$OUT" "does not match its recorded sha256: the reader stops, nothing was read" "S22: it stops"
check "$RC" 3 "S22: exit 3"
check "$(wc -l < "$SB/ucrm.log")" 0 "S22: uCRM not asked"
check "$(leftover)" 0 "S22: no copy made"

# ── S23: a surcharge the list does not name ──────────────────────────────────────────────────────────────────────────
scen S23 "a service's surcharge uCRM's list does not name" 9
state svc202; run_wrap "$WRAP"
has "$OUT" "    with any surcharge: 1 (an empty answer counts as none: [] and {} decode alike)" "S23: one service carries a surcharge"
has "$OUT" "    NOTE: uCRM's surcharge list was empty, yet 1 service(s) carry a surcharge — the list is not what it seems" "S23: the contradiction named"
has "$OUT" "    surcharges on services that cannot be identified (not Support Charges by name, and their surcharge not in uCRM's list): 1" "S23: counted"
has "$OUT" "  PARTIAL — 1 surcharge(s) on services could not be identified: whether they are Support Charges is not known" "S23: PARTIAL"
has "$OUT" "  N-FW1: NOT settled — none found in what was read, but 1 surcharge(s) on services could not be identified" "S23: never billed to no service"
check "$RC" 3 "S23: exit 3"
privacy "$OUT" "S23"
state surlist svc202; run_wrap "$WRAP"; state
has "$OUT" "  N-FW1: Support Charges is billed to no service and on no invoice of 90 days" "S23: the same surcharge, named by the list: settled"
check "$RC" 0 "S23: then exit 0"

# ── S24: a hardware list with no readable row ────────────────────────────────────────────────────────────────────────
scen S24 "a hardware list with no readable row" 4
build devices-broken; run_wrap "$WRAP"; build
has "$OUT" "  the hardware list (the book's kyc_devices table): 2 rows, 0 readable" "S24: read"
has "$OUT" "  INCONCLUSIVE — no row of the hardware list could be read" "S24: INCONCLUSIVE"
has "$OUT" "an active Support Charges row in the hardware list: not judged" "S24: for the owner, never no"
check "$RC" 3 "S24: exit 3"

# ── S25: Ctrl-C on the wrapper while a reader holds a copy ───────────────────────────────────────────────────────────
scen S25 "Ctrl-C while a copy exists" 3
trapin "$WRAP"; trap_run
check "$(leftover)" 0 "S25: the trap swept the copy"
hasnt "$TRAPLOG" "== done: stand-in" "S25: the reader was stopped before its end"
has "$TRAPLOG" "TRAPMARK" "S25: the copy existed when the signal came"

# ── S26: the container cannot be asked ──────────────────────────────────────────────────────────────────────────────
scen S26 "the container cannot be asked whether a copy is left" 3
: > "$SB/dockerfail-sh"; run_wrap "$WRAP"; rm -f "$SB/dockerfail-sh"
has "$OUT" "  NOTE: the container's /tmp could not be checked for a copy left by an earlier run" "S26: before"
has "$OUT" "== NOT CLEAN: a copy of the book may remain in the container's $SB/ctmp (it could not be checked) — send the log ==" "S26: after, never taken for nothing left"
check "$RC" 3 "S26: exit 3"

# ── S27: a settings file the book's owner cannot read ────────────────────────────────────────────────────────────────
scen S27 "a settings file the book's owner cannot read" 6
chown 0:0 "$D/kyc_config.json"; chmod 600 "$D/kyc_config.json"; run_wrap "$WRAP"; build
has "$OUT" "  NOTE: settings file(s) the book's owner cannot read: .dishnet-hybrid-sudan-data/kyc_config.json — every setting below is read without them" "S27: named"
has "$OUT" "  N-FW4: NOT read (.dishnet-hybrid-sudan-data/kyc_config.json unreadable)" "S27: N-FW4 NOT read, never absent"
hasnt "$OUT" "file: absent" "S27: no value printed as absent"
has "$OUT" "  PARTIAL — the quoting-organization gate is read without .dishnet-hybrid-sudan-data/kyc_config.json" "S27: the gate qualified"
check "$RC" 3 "S27: exit 3"
privacy "$OUT" "S27"

# ── S28: uCRM's products unreadable ──────────────────────────────────────────────────────────────────────────────────
scen S28 "uCRM's products unreadable, the rest read" 7
state prod500; run_wrap "$WRAP"; state
has "$OUT" "  NOT READ — uCRM products: uCRM gave no usable answer on page 1 (HTTP 500)" "S28: products NOT READ"
has "$OUT" "  RESULT: NOT settled — none found in what was read, but uCRM products were not read whole: a Support Charges line is found by its exact name only" "S28: N-FW1 NOT settled"
has "$OUT" "  N-FW1: NOT settled — none found in what was read, but uCRM products were not read whole" "S28: N-FW1's owner line"
has "$OUT" "  N-FW2: (uCRM products not read whole: kits and the fee found by name only) kit invoices of 60 days without the Regulatory Fee: 2 of 3" "S28: N-FW2 says kits were found by name only"
has "$OUT" "  N-FW6: (uCRM products not read whole: kits and the fee found by name only) kit quotations since $D30 without the Regulatory Fee line: 2 of 3" "S28: N-FW6 says so too"
check "$RC" 3 "S28: exit 3"
privacy "$OUT" "S28"

# ── S29: a copy folder the book's owner cannot remove ────────────────────────────────────────────────────────────────
scen S29 "a copy folder the book's owner cannot remove" 4
mkdir -m 700 "$SB/ctmp/fw-readings-root00000001"; : > "$SB/ctmp/fw-readings-root00000001/copy.sqlite3"   # root's, in a sticky folder
run_wrap "$WRAP"
has "$OUT" "  NOTE: 1 copy folder(s) left by an earlier run could NOT be removed" "S29: before"
has "$OUT" "== NOT CLEAN: a copy of the book may remain in the container's $SB/ctmp (1 folder(s) could not be removed) — send the log ==" "S29: after"
check "$RC" 3 "S29: exit 3"
check "$(leftover)" 1 "S29: the folder is indeed still there"
rm -rf "${SB:?}/ctmp/fw-readings-root00000001"

# ── S30: the sentences with the fee's amount (PE-3) ──────────────────────────────────────────────────────────────────
scen S30 "O-9's sentence and Part FW's with the fee's amount" 14
setkeys "$O9A" "$O9A" "$O9A"; run_wrap "$WRAP"
hasre "$OUT" "^  ai_fact_kit_taxes +file: 157 bytes, sha256 [0-9a-f]{4} [0-9a-f]{4} [0-9a-f]{4} — O-9's sentence with the fee's amount\$" "S30: O-9's sentence named, never ANOTHER TEXT"
has "$OUT" "  the three files' values are one text: yes" "S30: one text"
has "$OUT" "  N-FW4: the files hold one text, O-9's sentence with the fee's amount ·" "S30: the owner's N-FW4 line"
check "$(grep -c 'file: .*ANOTHER TEXT' <<< "$OUT")" 0 "S30: no file value read as ANOTHER TEXT"
check "$(grep -cE '234,?567' <<< "$OUT")" 0 "S30: the amount never printed"
has "$OUT" "nor the two with the fee's amount" "S30: the scan's controls still hold"
privacy "$OUT" "S30"
setkeys "$O9B" "$FWA" "$INTERIM"; run_wrap "$WRAP"
hasre "$OUT" "^  ai_fact_kit_taxes +file: 159 bytes, sha256 [0-9a-f]{4} [0-9a-f]{4} [0-9a-f]{4} — O-9's sentence with the fee's amount\$" "S30: another amount, still O-9's sentence"
hasre "$OUT" "^  ai_fact_prices +file: 128 bytes, sha256 [0-9a-f]{4} [0-9a-f]{4} [0-9a-f]{4} — the new sentence with the fee's amount \\(O-10\\)\$" "S30: Part FW's sentence with the amount named (O-10)"
has "$OUT" "  the three files' values are one text: NO" "S30: three texts"
setkeys "$O9X" "$O9A" "$O9A"; run_wrap "$WRAP"
hasre "$OUT" "^  ai_fact_kit_taxes +file: 156 bytes, sha256 [0-9a-f]{4} [0-9a-f]{4} [0-9a-f]{4} — ANOTHER TEXT\$" "S30: an amount without its commas is not the sentence"
build
mkcopy S30 php "Each kit also has a one-time Regulatory Fee of UGX" "Each kit has a one-time Regulatory Fee of UGX"
run_wrap "$W"
has "$OUT" "the new sentence with the fee's amount (O-10) (its pattern) does not match its recorded sha256: the reader stops, nothing was read" "S30: an altered pattern stops the reader"
check "$RC" 3 "S30: exit 3"
check "$(wc -l < "$SB/ucrm.log")" 0 "S30: uCRM not asked"

# ── weakened copies of the reader ────────────────────────────────────────────────────────────────────────────────────
scen R "weakened copies of the reader: each must be caught" 30
mkcopy R1 php "        if (\$rows === []) return [\$all, '', false];
        if (!isList(\$rows))" "        if (array_keys(\$rows) !== range(0, count(\$rows) - 1)) return [\$i === 0 ? null : \$all, 'not a list', true];
        if (\$rows === []) return [\$all, '', false];
        if (!isList(\$rows))" && run_wrap "$W"
caught R1 "$(ny '0 — an empty answer')" "the old pages(): an empty list NOT READ"
mkcopy R2 php "if ((\$m['direction'] ?? '') === 'out') { \$t = \$norm(\$b);" "if (true) { \$t = \$norm(\$b);" && run_wrap "$W"
caught R2 "$(ny 'would no longer escalate: 4 of 10')" "the strip on a customer's messages too"
mkcopy R3 php "\$norm = fn(string \$s) => mb_strtolower(trim((string)preg_replace('/\\s+/u', ' ', \$s)));" "\$norm = fn(string \$s) => mb_strtolower(trim(\$s));" && run_wrap "$W"
caught R3 "$(ny 'would no longer escalate: 4 of 10')" "the strip without collapsing spaces"
mkcopy R4 php "WHERE conversation_id = ? AND created_at <= ? ORDER BY" "WHERE conversation_id = ? AND (created_at <= ? OR 1) ORDER BY" && run_wrap "$W"
caught R4 "$(ny 'would no longer escalate: 4 of 10')" "messages stored after the closing read"
mkcopy R4b php "WHERE conversation_id = ? AND created_at <= ? ORDER BY" "WHERE conversation_id = ? AND sent_at <= ? ORDER BY" && run_wrap "$W"
caught R4b "$(ny '10 of 10 found the recorded word first')" "the messages chosen by their own clock (sent_at)"
mkcopy R5 php "ORDER BY sent_at DESC, id DESC LIMIT 60) sub" "ORDER BY sent_at DESC, id DESC LIMIT 600) sub" && run_wrap "$W"
caught R5 "$(ny 'would no longer escalate: 4 of 10')" "more than the gate's 60 messages"
mkcopy R6 php "ORDER BY sent_at DESC, id DESC LIMIT 60) sub" "ORDER BY sent_at ASC, id ASC LIMIT 60) sub" && run_wrap "$W"
caught R6 "$(ny 'would no longer escalate: 4 of 10')" "the oldest 60, not the newest"
mkcopy R7 php "    \$kitById = \$pid > 0 && (" "    \$kitById = false && (" && run_wrap "$W"
caught R7 "$(ny 'invoices with a Starlink kit line: 4')" "a kit by its name alone"
mkcopy R8 php "        if (\$t < \$from || \$t > \$now + 86400) { \$out++; continue; }" "        if (false) { \$out++; continue; }" && run_wrap "$W"
caught R8 "$(ny 'invoices of the last 90 days: 126 read')" "no window here (uCRM's createdDateFrom trusted)"
mkcopy R9 php "    if (\$copyDir !== null && is_dir(\$copyDir)) { foreach (glob(\$copyDir . '/*') ?: [] as \$f) @unlink(\$f); @rmdir(\$copyDir); }" "" && run_wrap "$W"
caught R9 "$(yn 'the reader left 1 copy folder(s): removed now')" "the copy not removed by the reader"
# the 94-byte note is the 119-byte one's prefix, so either alone strips F3: both must go for the list to be short of it
mkcopy R10 php "    'KitTaxNote::DEFAULT_NOTE at 5.18.108'          => 'The kit price includes all taxes — URA taxes and the UCC registration fee are already in it.'," "" \
  "    'KitTaxNote::DEFAULT_NOTE, its 5.18.48 form'    => 'The kit price includes all taxes — URA taxes and the UCC registration fee are already in it. Nothing is added on top.'," "" && run_wrap "$W"
caught R10 "$(ny 'the word changed: ucc → cancel my: 1 · ucc → none: 4')" "the kit note left off the legacy list"
SCLINE='named Support Charges: 3 — active as the KYC form reads it (is_active true) 0 · as the retailer app reads it (a missing or null is_active counts) 2'
mkcopy R11 php "            if (!isset(\$d['is_active']) || !empty(\$d['is_active'])) \$c[\$which][2]++;" "            if (!empty(\$d['is_active'])) \$c[\$which][2]++;" && run_wrap "$W"
caught R11 "$(ny "$SCLINE")" "one reading of active"
mkcopy R22 php "            if (!isset(\$d['is_active']) || !empty(\$d['is_active'])) \$c[\$which][2]++;" "            if (!array_key_exists('is_active', \$d) || !empty(\$d['is_active'])) \$c[\$which][2]++;" && run_wrap "$W"
caught R22 "$(ny "$SCLINE")" "a null is_active counted inactive (the app counts it)"
build gate-off
mkcopy R12 php "    \$open = !empty(\$gate['on']) && is_int(\$gate['id'] ?? null) && (string)(\$gate['error'] ?? '') === '';" "    \$open = true;" && run_wrap "$W"
caught R12 "$(ny 'direct mode in effect: no')" "direct mode without the gate"
build
kept "$(php -r 'echo json_encode($argv[1], JSON_UNESCAPED_UNICODE);' "$INTERIM")" 'null'
mkcopy R13 php "        if (!isset(LEGACY[\$l])) \$nomatch[] = \$k;" "        if (\$l === 'ANOTHER TEXT') \$nomatch[] = \$k;" && run_wrap "$W"
caught R13 "$(yn 'N-FW5: the kept values match the legacy list')" "any known text taken as legacy"
kept_default
mkcopy R14 php "    \$res = pages(\$crm, 'products', 200, 50);" "    \$crm->get('clients'); \$res = pages(\$crm, 'products', 200, 50);" "|| \$crm->refused > 0 ? 3 : 0);" "? 3 : 0);" && run_wrap "$W"
caught R14 "$([ "$RC" = 0 ] && grep -qF '1 refused' <<< "$OUT" && echo yes || echo no)" "a refused request not in the exit"
mkcopy R15 php "if (\$st !== '2' && \$id > 0) \$todo[]" "if (\$id > 0) \$todo[]" && run_wrap "$W"
caught R15 "$(ny 'services not ended: 5')" "ended services read"
mkcopy R16 php "        'rf' => (\$pid > 0 && in_array(\$pid, \$ids['rf'], true)) || \$isRf(\$it['label'] ?? '')," "        'rf' => \$isRf(\$it['label'] ?? '')," && run_wrap "$W"
caught R16 "$(ny 'with the Regulatory Fee (by product id or its exact name): 2')" "the fee by its name alone"
state surlist svcsc invsc
mkcopy R17 php "        'sc' => (\$pid > 0 && in_array(\$pid, \$ids['sc'], true)) || \$isSc(\$it['label'] ?? '')," "        'sc' => \$isSc(\$it['label'] ?? '')," && run_wrap "$W"
caught R17 "$(ny 'Support Charges IS billed: 1 service(s), 1 invoice(s)')" "Support Charges by its name alone"
mkcopy R18 php "if (in_array((int)(\$r['surchargeId'] ?? 0), \$scSur, true) || " "if (" && run_wrap "$W"
caught R18 "$(ny 'Support Charges IS billed: 1 service(s), 1 invoice(s)')" "a service surcharge by its typed label alone"
state invrepeat
mkcopy R19 php "        if (\$first > 0 && isset(\$seen[\$first])) return" "        if (false) return" && run_wrap "$W"
caught R19 "$(ny 'uCRM repeated a page')" "a repeated page not detected"
state nokit
mkcopy R20 php "    if (\$kit === 0) { inconclusive('no ' . \$what . ' with a kit line: nothing to compare'); return null; }" "    if (\$kit === 0) { return ['kit' => 0, 'without' => 0, 'fewer' => 0]; }" && run_wrap "$W"
caught R20 "$(ny 'INCONCLUSIVE — no invoices with a kit line')" "zero kit invoices read as clean"
state
mkcopy R21 php "if (\$selfBad !== []) {" "if (false) {" \
  "=> 'All prices include all taxes — URA taxes and UCC charges are already in them.'," "=> 'All prices include all taxes — URA taxes and UCC fees are already in them.',"
run_wrap "$W"
caught R21 "$(ny 'would no longer escalate: 4 of 10')" "an altered sentence, its check removed"
state svc202
mkcopy R23 php "                    if (!in_array((int)(\$r['surchargeId'] ?? 0), \$allSur, true)) \$unjudged++;" "" && run_wrap "$W"
caught R23 "$(ny 'PARTIAL — 1 surcharge(s) on services could not be identified')" "a surcharge the list does not name taken as not Support Charges"
state
build devices-broken
mkcopy R24 php "        if (\$dec === 0) inconclusive(" "        if (\$n === 0) inconclusive(" && run_wrap "$W"
caught R24 "$(ny 'INCONCLUSIVE — no row of the hardware list could be read')" "no readable row read as none active"
build
chown 0:0 "$D/kyc_config.json"; chmod 600 "$D/kyc_config.json"
mkcopy R25 php "if (is_file(\$f) && !is_readable(\$f)) \$unreadSettings[]" "if (false) \$unreadSettings[]" && run_wrap "$W"
caught R25 "$(yn 'file: absent')" "an unreadable settings file read as absent"
build
kept null null
mkcopy R26 php "    if (\$compared === 0 && \$nomatch === []) {" "    if (false) {" && run_wrap "$W"
caught R26 "$(ny 'INCONCLUSIVE — no kept value to compare')" "nothing compared read as a match"
kept_default
state prod500
mkcopy R27 php "    if (\$products === null || \$products === [] || \$part['products']) \$why[] =" "    if (false) \$why[] =" && run_wrap "$W"
caught R27 "$(ny 'but uCRM products were not read whole')" "products unreadable, N-FW1 settled all the same"
state
setkeys "$O9A" "$O9A" "$O9A"
mkcopy R28 php "    if (\$l === 'ANOTHER TEXT' && amountLabel(\$v) !== null) \$l = amountLabel(\$v);" "    if (false) \$l = '';" && run_wrap "$W"
caught R28 "$(ny "N-FW4: the files hold one text, O-9's sentence with the fee's amount")" "O-9's sentence not recognised (PE-3)"
setkeys "$O9X" "$O9A" "$O9A"
mkcopy R29 php " && \$v === withAmount(\$l, (int)str_replace(',', '', \$m[1]))) return \$l;" ") return \$l;" \
  "Regulatory Fee of UGX ([1-9][0-9]{0,2}(?:,[0-9]{3}){0,3}), the kit's" "Regulatory Fee of UGX ([0-9,]+), the kit's" && run_wrap "$W"
caught R29 "$(grep -qE "^  ai_fact_kit_taxes +file: 156 bytes.* — ANOTHER TEXT\$" <<< "$OUT" && echo no || echo yes)" "a loose amount pattern with no round trip"
build

# ── weakened copies of the wrapper ───────────────────────────────────────────────────────────────────────────────────
scen X "weakened copies of the wrapper: each must be caught" 11
mkcopy X1 sh '( umask 077; : > "$LOG" ) && chmod 600 "$LOG"' '( umask 022; : > "$LOG" ) && chmod 644 "$LOG"' && run_wrap "$W"
caught X1 "$([ "$(stat -c %a "$LOGF")" != 600 ] && echo yes || echo no)" "the log readable by others"
standin; mkcopy X2 sh '} | mask | tee -a "$LOG"' '} | tee -a "$LOG"' && cp "$SB/w-standin/fee-wording-readings.php" "$SB/w-X2/" && run_wrap "$W"
caught X2 "$(yn '0700000399')" "the mask removed"
chown 0:0 "$D/plugin.sqlite3"
mkcopy X3 sh "0:*) refuse \"the book is root's — this script never runs the reader as root\" ;; " "" && run_wrap "$W"
chown 1000:1000 "$D/plugin.sqlite3"
caught X3 "$([ "$RC" != 1 ] && echo yes || echo no)" "a root-owned book read"
mkcopy X4 sh 'json_decode((string)stream_get_contents(STDIN), true)' 'json_decode((string)getenv("DN_KEPT"), true)' \
  'KS="$(docker exec -i -u "$OWNER" "$CONTAINER" php' 'KS="$(docker exec -i -u "$OWNER" -e "DN_KEPT=$(cat "$KEPT")" "$CONTAINER" php' && run_wrap "$W"
caught X4 "$([ "$(grep -c 'URA taxes' "$SB/docker.log")" -gt 0 ] && echo yes || echo no)" "the kept text on a command line"
mkcopy X5 sh '[ "$ST" -le "$NOWS" ] && [ "$ST" -ge $((NOWS - 90 * 86400)) ] || refuse' 'true || refuse' && run_wrap "$W" --since "$(TZ=Africa/Kampala date -d "@$(( $(date +%s) - 120 * 86400 ))" +%F)"
if [ "$RC" = 2 ] && [ -n "$LOGF" ]; then ok "X5 caught (the range left to the reader: a log made, exit 2)"; else bad "X5 NOT caught (exit $RC)"; fi
standin; mkcopy X6 sh '"$IN_CONTAINER" "$PDD" "$SINCE" "$KS" < "$READER" 2>&1' '"$IN_CONTAINER" "$PDD" "$SINCE" "$KS" < "$READER"' && cp "$SB/w-standin/fee-wording-readings.php" "$SB/w-X6/" && run_wrap "$W"
caught X6 "$(yn '0700000398')" "stderr outside the mask"
mkdir -p "$SB/ctmp/fw-readings-0123456789ab"; chown -R 1000:1000 "$SB/ctmp/fw-readings-0123456789ab"
mkcopy X7 sh '  LEFT="$(sweep)"
  case "$LEFT" in
    "0 0") ;;
    '"'"'?'"'"')' '  LEFT="0 0"
  case "$LEFT" in
    "0 0") ;;
    '"'"'?'"'"')' && run_wrap "$W"
caught X7 "$(yn 'NOTE: the reader left 1 copy folder(s): removed now')" "an earlier copy not swept before the run (only the sweep after finds it, and blames the reader)"
rm -rf "${SB:?}/ctmp/fw-readings-0123456789ab"
mkcopy X8 sh 'docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD"' 'docker exec -i -e "DN_DATA_DIR=$PDD"' && run_wrap "$W"
caught X8 "$([ "$(grep -E ' php .*-- ' "$SB/docker.log" | grep -vc -- '-u 1000:1000')" != 0 ] && echo yes || echo no)" "the reader run as root"
mkcopy X9 sh "trap 'sweep >/dev/null 2>&1 || true' EXIT" "" && trapin "$W" && trap_run
if grep -qs TRAPMARK <<< "$TRAPLOG" && [ "$(leftover)" != 0 ]; then ok "X9 caught (no trap: the copy outlives a Ctrl-C)"; else bad "X9 NOT caught or not staged"; fi
rm -rf "${SB:?}/ctmp/fw-readings-trap00000001"
mkcopy X10 sh "case \"\$r\" in *[!0-9\\ ]*|'') echo '?' ;; *) echo \"\$r\" ;; esac" "echo \"0 0\"" && : > "$SB/dockerfail-sh" && run_wrap "$W"; rm -f "$SB/dockerfail-sh"
caught X10 "$(ny 'NOT CLEAN: a copy of the book may remain')" "a check that could not run taken for nothing left"
mkdir -m 700 "$SB/ctmp/fw-readings-root00000001"; : > "$SB/ctmp/fw-readings-root00000001/copy.sqlite3"
mkcopy X11 sh '[ -e "$d" ] && k=$((k+1)); ' '' && run_wrap "$W"
rm -rf "${SB:?}/ctmp/fw-readings-root00000001"
caught X11 "$(ny 'NOT CLEAN: a copy of the book may remain')" "a folder still there after the sweep not counted"
scen_close

# ── the end ──────────────────────────────────────────────────────────────────────────────────────────────────────────
if [ -s "$SB/cnf" ]; then bad "commands the harness could not find: $(sort -u "$SB/cnf" | tr '\n' ' ')"; else ok "every command the harness ran was found"; fi
check "$(leftover)" 0 "no copy of the book left anywhere"
echo
echo "== harness: $PASS ok, $FAIL failed =="
[ "$FAIL" = 0 ] && echo "== ALL PASSED ==" || echo "== FAILURES =="
[ "$FAIL" = 0 ]
