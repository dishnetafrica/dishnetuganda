#!/usr/bin/env bash
#
# run.sh — the harness for scripts/repair-093.sh and scripts/repair-093.php (migration 093 put whole again after a 5.18.109
# copy read it NOT WHOLE; root docs/81 §R.6.5 RD35), as root, from any folder. It leaves nothing behind. Run it ALONE: never
# beside a release suite pass or a rehearsal (known limit 6).
#
# A sandbox install: the INSTALLED plugin tree — 5.18.109 (git archive $R093_COMMIT) or, for S8 and S10, 5.18.108 (3767406) — its
# ucrm.json, a data folder whose book is made by the tree's OWN MigrationRunner over every migration (001 … 093), then
# planted into a state; and a fake `docker` that runs `exec -u UID:GID -e K=V` through setpriv as uid 1000. Typed answers
# come from a file (DNB_TTY_IN).
#   S1  whole: --status and the repair say WHOLE, nothing to do, the book unchanged
#   S2  an index, the trigger and the self-check row missing (the table kept) → REPAIR: WHOLE, 093's objects exactly the
#       installed 093's, the backup beside the book and readable, the ledger row untouched; the book's three PHP runs
#       (status, backup, repair) as uid 1000, none as root — root's PHP only reads ucrm.json and manifest.json, which
#       open no book (RD35: "093's own statements again as the book's owner")
#   S3  the column missing as well → REPAIR: WHOLE (the column added, nothing else touched)
#   S4  only an index missing, the self-check row still there → REPAIR: WHOLE, the row kept, not written twice
#   S5  wa_price_hi in another shape → UNREPAIRABLE: refused with "Do not roll back", the book unchanged
#   S6  093 not in the ledger → NOT_RUN: nothing done, the runner named
#   S7  any answer but REPAIR → nothing changed, no backup
#   S8  a third version installed; 5.18.108 with no 093 file; 093's file not the release's; a root-owned book; no
#       terminal; a deploy running → each refused, each book unchanged against its own reading (a rebuild re-stamps
#       the ledger, so one reading across rebuilds would compare the second each was built in)
#   S9  --status never writes, even on REPAIRABLE; the log is mode 600 and names no phone
#   S10 5.18.108 installed after a rollback that left 093's file on disk, 093 partial → REPAIR: WHOLE (the gate MG-G1's
#       refusal on a redeploy rests on)
# then weakened copies — each must be caught, and each run must reach its own last line. Another shape is refused twice,
# by the wrapper after its status and by the PHP's own gate (with the read-back behind it): W1 removes both, and its two
# controls show each layer holds alone.
#
# Every block declares how many assertions it makes, and a block that makes another number FAILS.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRCREPO="$(cd "$HERE/../../.." && pwd)"
R093_COMMIT="${R093_COMMIT:-d8aa5ce}"
OLD_COMMIT=3767406
PLUGIN=dishnet-hybrid-sudan
RSH="$SRCREPO/scripts/repair-093.sh"; RPHP="$SRCREPO/scripts/repair-093.php"
[ "$(id -u)" = 0 ] || { echo "run as root (it drops to uid 1000 for the container's user)"; exit 2; }
command -v setpriv >/dev/null || { echo "setpriv is needed"; exit 2; }
for c in "$R093_COMMIT" "$OLD_COMMIT"; do git -C "$SRCREPO" cat-file -e "$c^{commit}" 2>/dev/null || { echo "this checkout lacks $c"; exit 2; }; done

SB="$(mktemp -d /tmp/r093-XXXXXX)"; chmod 755 "$SB"
DPID=""
cleanup() { [ -n "$DPID" ] && kill "$DPID" 2>/dev/null; wait 2>/dev/null; rm -rf "${SB:?}"; }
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

# ── the sandbox ─────────────────────────────────────────────────────
mkdir -p "$SB/plugins" "$SB/bin" "$SB/logs" "$SB/trees"
for c in "$R093_COMMIT" "$OLD_COMMIT"; do mkdir -p "$SB/trees/$c"; git -C "$SRCREPO" archive "$c" "$PLUGIN" | tar -x -C "$SB/trees/$c" || { echo "archive failed"; exit 2; }; done
P="$SB/plugins/$PLUGIN"; D="$SB/plugins/.$PLUGIN-data"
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

# ── the helpers: every one defined here, before the first scenario ────────────────────────────────────
build() {  # $1 = which tree (default 5.18.109's): the book made by the tree's own runner over every migration
  rm -rf "$P" "$D"; cp -a "$SB/trees/${1:-$R093_COMMIT}/$PLUGIN" "$P"; mkdir -p "$D"
  printf '{"pluginDataDir":"%s"}\n' "$D" > "$P/ucrm.json"
  php -r 'require $argv[1] . "/lib/MigrationRunner.php";
    $p = new PDO("sqlite:" . $argv[2] . "/plugin.sqlite3"); $p->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $p->exec("PRAGMA journal_mode = WAL");
    $r = (new MigrationRunner($p, $argv[1] . "/migrations", $argv[2] . "/migration.log"))->run();
    foreach ($r as $x) if (($x["status"] ?? "") !== "ok") { fwrite(STDERR, "migration " . $x["file"] . " " . $x["status"] . "\n"); exit(1); }' \
    "$P" "$D" || { echo "the book could not be built"; exit 2; }
  chown -R 1000:1000 "$SB/plugins"; chmod 755 "$SB/plugins"; }
sq() { php -r '$p = new PDO("sqlite:" . $argv[1] . "/plugin.sqlite3"); $p->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
  foreach (array_slice($argv, 2) as $s) $p->exec($s);' "$D" "$@" || { echo "a plant failed"; exit 2; }; chown -R 1000:1000 "$D"; }
dump() {  # 093's objects and rows, and the ledger: what a refusal must leave as it was
  php -r '$p = new PDO("sqlite:" . $argv[1] . "/plugin.sqlite3");
    foreach ($p->query("SELECT type, name, sql FROM sqlite_master WHERE name IN (\"wa_price_hi\",\"idx_wph_anchor\",\"idx_wph_due\",\"idx_wph_conv\",\"wph_phone_erase_only\") ORDER BY name") as $r) echo $r["type"], " ", $r["name"], " ", md5((string)$r["sql"]), "\n";
    echo "col ", (int)$p->query("SELECT count(*) FROM pragma_table_info(\"wa_conversations\") WHERE name = \"lead_ask_at\"")->fetchColumn(), "\n";
    foreach ($p->query("SELECT migration, expected, found FROM _schema_checks WHERE migration LIKE \"093%\"") as $r) echo "sc ", implode(" ", [$r[0], $r[1], $r[2]]), "\n";
    foreach ($p->query("SELECT filename, checksum, applied_at FROM _migrations WHERE filename LIKE \"09%\" ORDER BY id") as $r) echo "mig ", implode(" ", [$r[0], $r[1], $r[2]]), "\n";' "$D"; }
ref() {  # the installed 093 on an empty database, the same dump form
  php -r 'require $argv[1] . "/lib/MigrationRunner.php"; $p = new PDO("sqlite::memory:"); $p->exec("CREATE TABLE wa_conversations (id INTEGER PRIMARY KEY)");
    foreach (MigrationRunner::splitStatements(file_get_contents($argv[1] . "/migrations/093_price_hi_lead_ask.sql")) as $s) $p->exec($s);
    foreach ($p->query("SELECT type, name, sql FROM sqlite_master WHERE name IN (\"wa_price_hi\",\"idx_wph_anchor\",\"idx_wph_due\",\"idx_wph_conv\",\"wph_phone_erase_only\") ORDER BY name") as $r) echo $r["type"], " ", $r["name"], " ", md5((string)$r["sql"]), "\n";' "$P"; }
objs() { dump | grep -E '^(table|index|trigger) '; }
backups() { ls "$D"/repair-093-before-*.sqlite3 2>/dev/null | wc -l | tr -d ' '; }
run_one() {  # $1 = the wrapper, $2 = the answer typed (or - for no terminal), $3 = its argument; sets OUT, RC, LOGF, LOGT
  local w="$1" a="$2"; rm -f "$SB/logs/"repair-093-*.log; : > "$SB/docker.log"
  if [ "$a" = - ]; then TIN=/nonexistent/tty; else printf '%s\n' "$a" > "$SB/answer"; TIN="$SB/answer"; fi
  : > "$SB/ttyout"
  OUT="$(PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_REPAIR_LOG_DIR="$SB/logs" DNB_TTY_IN="$TIN" DNB_TTY_OUT="$SB/ttyout" bash "$w" ${3:+"$3"} 2>&1 </dev/null)"; RC=$?
  LOGF="$(ls "$SB/logs/"repair-093-*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
}
bookown()  { grep -E '^exec ' "$SB/docker.log" | grep -- 'DN_R093_MODE=' | grep -c -- '-u 1000:1000' | tr -d ' '; }   # the book's runs as its owner
bookroot() { grep -E '^exec ' "$SB/docker.log" | grep -- 'DN_R093_MODE=' | grep -vc -- '-u ' | tr -d ' '; }         # the book's runs as root
rootphp()  { grep -E '^exec ' "$SB/docker.log" | grep -- ' php ' | grep -v -- '-u ' | grep -vcE '/(ucrm|manifest)\.json$' | tr -d ' '; }   # root's PHP beyond the two JSON reads
medit() {  # $1 = a file, then anchor/replacement pairs, each anchor exactly once
  local f="$1"; shift
  python3 -I -c 'import sys
s = open(sys.argv[1]).read(); p = sys.argv[2:]
assert p and len(p) % 2 == 0, "pairs"
for a, b in zip(p[0::2], p[1::2]):
    assert s.count(a) == 1, ("anchor", a[:60], s.count(a))
    s = s.replace(a, b)
open(sys.argv[1], "w").write(s)' "$f" "$@"; }
mkcopy() {  # $1 = id, $2 = which file (sh|php), then anchor/replacement pairs, each anchor exactly once; sets WS
  local d="$SB/w-$1"; rm -rf "$d"; mkdir -p "$d"; cp "$RSH" "$RPHP" "$d/"; local id="$1" f
  case "$2" in sh) f="$d/repair-093.sh" ;; php) f="$d/repair-093.php" ;; esac; shift 2
  medit "$f" "$@" || { bad "$id: the copy could not be made"; return 1; }
  WS="$d/repair-093.sh"
}
s8b() { B8="$(dump)"; }   # S8: each refusal's book read right after it is made, before the run
s8u() { [ "$(dump)" = "$B8" ] || S8U="$S8U $1"; [ "$(backups)" = 0 ] || S8K="$S8K $1"; }
ended() { grep -qE '^The log: |REFUSED' <<< "$OUT"; }
PARTIAL="DROP INDEX idx_wph_due|DROP TRIGGER wph_phone_erase_only|DELETE FROM _schema_checks WHERE migration = '093_price_hi_lead_ask.sql'"
plant() { local IFS='|'; sq $1; }
dropcol() {  # 093's column taken out again. SQLite re-checks every view on DROP COLUMN, and the runner's book carries
  # migration 027's v_lte_pending_jobs, which names a column job_queue never had (j.run_after) — so the views are saved,
  # dropped, the column dropped, and each view made again from its own saved text, in one transaction, then read back
  # byte for byte (a plant only: 093's own ADD COLUMN passes beside that view, as S1's WHOLE shows)
  php -r '$p = new PDO("sqlite:" . $argv[1] . "/plugin.sqlite3"); $p->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $q = "SELECT name, sql FROM sqlite_master WHERE type = \"view\" ORDER BY name";
    $v = $p->query($q)->fetchAll(PDO::FETCH_KEY_PAIR); $p->exec("BEGIN");
    foreach ($v as $n => $s) $p->exec("DROP VIEW \"" . $n . "\"");
    $p->exec("ALTER TABLE wa_conversations DROP COLUMN lead_ask_at");
    foreach ($v as $s) $p->exec($s);
    $p->exec("COMMIT"); if ($p->query($q)->fetchAll(PDO::FETCH_KEY_PAIR) !== $v) exit(1);' "$D" \
    || { echo "a plant failed (the column could not be dropped with the views kept)"; exit 2; }; chown -R 1000:1000 "$D"; }
for f in ok bad check has hasnt scen scen_close build sq dump ref objs backups run_one bookown bookroot rootphp medit mkcopy s8b s8u ended plant dropcol; do
  declare -F "$f" >/dev/null || { echo "harness: $f is not defined before the first scenario"; exit 2; }
done

scen S1 "whole: nothing to do, the book unchanged" 6
build; B="$(dump)"
run_one "$RSH" - --status; check "$RC" 0 "S1 --status exits 0"; has "$OUT" "093 is WHOLE: nothing to repair." "S1 --status reads WHOLE"
run_one "$RSH" REPAIR; check "$RC" 0 "S1 the repair exits 0"; has "$OUT" "093 is WHOLE: nothing to repair." "S1 the repair asks nothing on WHOLE"
check "$(dump)" "$B" "S1 the book unchanged"; check "$(backups)" 0 "S1 no backup made"

scen S2 "an index, the trigger and the self-check row missing → REPAIR: whole" 11
build; plant "$PARTIAL"; MIG0="$(dump | grep '^mig ')"
run_one "$RSH" REPAIR
check "$RC" 0 "S2 exits 0"; has "$OUT" "093 is REPAIRABLE" "S2 read REPAIRABLE first"; has "$OUT" "answered REPAIR" "S2 the answer logged"
has "$OUT" "== 093 is WHOLE." "S2 says WHOLE"; check "$(objs)" "$(ref)" "S2 093's five objects exactly as the installed 093 makes them"
has "$(dump)" "sc 093_price_hi_lead_ask.sql 6 6" "S2 the self-check row written, 6 of 6"; has "$(dump)" "col 1" "S2 the column there"
check "$(dump | grep '^mig ')" "$MIG0" "S2 the runner's ledger untouched"; check "$(backups)" 1 "S2 one backup beside the book"
check "$(php -r '$b = glob($argv[1] . "/repair-093-before-*.sqlite3")[0]; echo (new PDO("sqlite:" . $b))->query("PRAGMA integrity_check")->fetchColumn();' "$D")" ok "S2 the backup reads ok"
check "$(bookown)/$(bookroot)/$(rootphp)" "3/0/0" "S2 the book's three PHP runs (status, backup, repair) as uid 1000, none as root; root's PHP reads only ucrm.json and manifest.json"

scen S3 "the column missing as well → REPAIR: whole" 4
build; plant "$PARTIAL"; dropcol
run_one "$RSH" REPAIR
check "$RC" 0 "S3 exits 0"; check "$(objs)" "$(ref)" "S3 093's objects exact"; has "$(dump)" "col 1" "S3 the column added"
has "$(dump)" "sc 093_price_hi_lead_ask.sql 6 6" "S3 the self-check row 6 of 6"

scen S4 "only an index missing, the self-check row still there → REPAIR: whole, the row kept" 4
build; SC0="$(dump | grep '^sc ')"; plant "DROP INDEX idx_wph_conv"
run_one "$RSH" REPAIR
check "$RC" 0 "S4 exits 0"; check "$(objs)" "$(ref)" "S4 093's objects exact"; check "$(dump | grep '^sc ')" "$SC0" "S4 the self-check row the same, once"
has "$OUT" "refused or skipped as already in place" "S4 the kept row named as skipped"

scen S5 "wa_price_hi in another shape → UNREPAIRABLE, refused, unchanged" 5
build; plant "DROP TABLE wa_price_hi|CREATE TABLE wa_price_hi (id INTEGER PRIMARY KEY, x TEXT)"; B="$(dump)"
run_one "$RSH" REPAIR
check "$RC" 1 "S5 exits 1"; has "$OUT" "093 is UNREPAIRABLE" "S5 reads UNREPAIRABLE"; has "$OUT" "Do not roll back for this." "S5 says do not roll back"
check "$(dump)" "$B" "S5 the book unchanged"; check "$(backups)" 0 "S5 no backup made"

scen S6 "093 not in the ledger → NOT_RUN, nothing done" 4
build; plant "DELETE FROM _migrations WHERE filename = '093_price_hi_lead_ask.sql'|DROP TABLE wa_price_hi|DELETE FROM _schema_checks WHERE migration = '093_price_hi_lead_ask.sql'"; B="$(dump)"
run_one "$RSH" REPAIR
check "$RC" 0 "S6 exits 0"; has "$OUT" "093 has NOT RUN in this book yet" "S6 reads NOT_RUN"; has "$OUT" "the plugin's own runner applies it" "S6 names the runner"
check "$(dump)" "$B" "S6 the book unchanged"

scen S7 "any answer but REPAIR → nothing changed, no backup" 4
build; plant "$PARTIAL"; B="$(dump)"
run_one "$RSH" repair
check "$RC" 1 "S7 exits 1"; has "$OUT" "answered something other than REPAIR: nothing was changed" "S7 says nothing changed"
check "$(dump)" "$B" "S7 the book unchanged"; check "$(backups)" 0 "S7 no backup made"

scen S8 "refusals: a third version, 5.18.108 with no 093 file, another 093, a root-owned book, no terminal, a deploy running — the book unchanged" 12
S8U=""; S8K=""
build; plant "$PARTIAL"; sed -i 's/"version": *"5\.18\.109"/"version": "5.18.107"/' "$P/manifest.json"; s8b
run_one "$RSH" REPAIR; check "$RC" 1 "S8 a third version installed: refused"; has "$OUT" "is neither 5.18.109 nor 5.18.108" "S8 … names the versions"; s8u version
build "$OLD_COMMIT"; s8b
run_one "$RSH" REPAIR; check "$RC" 1 "S8 5.18.108 with no 093 file: refused"; has "$OUT" "is not the one 5.18.109 carries" "S8 … names the file"; s8u no-093-file
build; plant "$PARTIAL"; printf -- '-- edited\n' >> "$P/migrations/093_price_hi_lead_ask.sql"; s8b
run_one "$RSH" REPAIR; check "$RC" 1 "S8 093's file not the release's: refused"; has "$OUT" "is not the one 5.18.109 carries" "S8 … names the file"; s8u another-093
build; plant "$PARTIAL"; chown 0:0 "$D/plugin.sqlite3"; s8b
run_one "$RSH" REPAIR; has "$OUT" "the book is root's" "S8 a root-owned book: refused"; chown 1000:1000 "$D/plugin.sqlite3"; s8u root-owned
run_one "$RSH" -; has "$OUT" "run it in a terminal" "S8 no terminal: refused"; s8u no-terminal
bash -c 'exec -a deploy-5.18.109.sh sleep 60' & DPID=$!; sleep 0.3
run_one "$RSH" REPAIR; has "$OUT" "a deploy script is running" "S8 a deploy running: refused"; kill "$DPID" 2>/dev/null; wait "$DPID" 2>/dev/null; DPID=""; s8u deploy-running
check "$S8U" "" "S8 each book unchanged through its refusal"; check "$S8K" "" "S8 no refusal made a backup"
run_one "$RSH" - --status; check "$RC" 0 "S8 --status still reads with no terminal"

scen S9 "--status never writes; the log" 5
build; plant "$PARTIAL"; B="$(dump)"
run_one "$RSH" - --status
check "$RC" 0 "S9 exits 0"; has "$OUT" "== read only: nothing was changed ==" "S9 says read only"; check "$(dump)" "$B" "S9 the book unchanged"
check "$(stat -c %a "$LOGF")" 600 "S9 the log is mode 600"; hasnt "$LOGT" "256700" "S9 the log names no phone"

scen S10 "5.18.108 installed after a rollback, 093's file left on disk, 093 partial → REPAIR: whole" 5
build; plant "$PARTIAL"
rm -rf "$P"; cp -a "$SB/trees/$OLD_COMMIT/$PLUGIN" "$P"; cp "$SB/trees/$R093_COMMIT/$PLUGIN/migrations/093_price_hi_lead_ask.sql" "$P/migrations/"
printf '{"pluginDataDir":"%s"}\n' "$D" > "$P/ucrm.json"; chown -R 1000:1000 "$SB/plugins"; chmod 755 "$SB/plugins"
run_one "$RSH" REPAIR
check "$RC" 0 "S10 exits 0"; check "$(objs)" "$(ref)" "S10 093's objects exact"; has "$OUT" "installed 5.18.108, 093 as the release carries it" "S10 names 5.18.108"
has "$(dump)" "sc 093_price_hi_lead_ask.sql 6 6" "S10 the self-check row 6 of 6"; check "$(backups)" 1 "S10 the backup made"
scen_close

echo "-- weakened copies (each must be caught)"
caught=0; total=0
wc_case() {  # $1 id, $2 what, then the run: a function that returns 0 when the copy is caught
  total=$((total + 1)); if "$3"; then caught=$((caught + 1)); ok "$1 $2 is caught"; else bad "$1 $2 was NOT caught"; fi; }
OTHER_COMPAT="DROP TABLE wa_price_hi|CREATE TABLE wa_price_hi (id INTEGER PRIMARY KEY AUTOINCREMENT, conversation_id INTEGER NOT NULL, channel TEXT NOT NULL, phone TEXT, inbound_message_id INTEGER NOT NULL, anchor_message_id INTEGER NOT NULL, anchor_at TEXT NOT NULL, due_at TEXT NOT NULL, claim_token TEXT, claimed_at TEXT, send_started_at TEXT, outcome TEXT, reason TEXT, wa_message_id TEXT, created_at TEXT NOT NULL DEFAULT (datetime('now')), settled_at TEXT)"
PHP_GATE="if (\$v !== 'REPAIRABLE') { out('VERDICT ' . \$v); fail('nothing was changed: the repair runs only on REPAIRABLE'); }"
PHP_RB="    if (\$v2 !== 'WHOLE') throw new RuntimeException('read back inside the transaction: ' . \$v2);"
SH_GATE='say "Do not roll back for this. Send the log."; finish 1 ;;'
SH_OPEN='say "Do not roll back for this. Send the log." ;;'
w1() { mkcopy W1 php "$PHP_GATE" "" "$PHP_RB" "" || return 0
       medit "$SB/w-W1/repair-093.sh" "$SH_GATE" "$SH_OPEN" || { bad "W1: the copy could not be made"; return 0; }
       build; plant "$PARTIAL|$OTHER_COMPAT"; local B; B="$(dump)"; run_one "$WS" REPAIR; ended || return 1; [ "$(dump)" != "$B" ]; }
w1c() {  # W1's controls: $1 = the one layer removed (sh: the wrapper's gate; php: the PHP's gate and read-back) — the book unchanged
  if [ "$1" = sh ]; then mkcopy W1c sh "$SH_GATE" "$SH_OPEN" || return 1; else mkcopy W1c php "$PHP_GATE" "" "$PHP_RB" "" || return 1; fi
  build; plant "$PARTIAL|$OTHER_COMPAT"; local B; B="$(dump)"; run_one "$WS" REPAIR; ended || return 1; [ "$(dump)" = "$B" ] || return 1
  if [ "$1" = sh ]; then grep -q "the repair runs only on REPAIRABLE" <<< "$OUT"; else grep -q "093 is UNREPAIRABLE by this script" <<< "$OUT"; fi; }
w2() { mkcopy W2 sh 'docker exec -i -u "$OWNER" -e "DN_R093_MODE=$1"' 'docker exec -i -e "DN_R093_MODE=$1"' || return 0
       build; plant "$PARTIAL"; run_one "$WS" REPAIR; ended || return 1; [ "$(bookroot)" != 0 ] && [ "$(rootphp)" != 0 ]; }
w3() { mkcopy W3 sh 'case "$VER" in 5.18.109|5.18.108) ;; *) refuse' 'case "$VER" in ?*) ;; *) refuse' || return 0
       build; plant "$PARTIAL"; sed -i 's/"version": *"5\.18\.109"/"version": "5.18.107"/' "$P/manifest.json"
       run_one "$WS" REPAIR; ended || return 1; ! grep -q "is neither 5.18.109 nor 5.18.108" <<< "$OUT"; }
w4() { mkcopy W4 sh 'if [ "$ANS" != "REPAIR" ]; then' 'if false; then' || return 0
       build; plant "$PARTIAL"; local B; B="$(dump)"; run_one "$WS" no; ended || return 1; [ "$(dump)" != "$B" ]; }
w5() { mkcopy W5 sh 'BO="$(run backup)"; BRC=$?' 'BO="BACKUP skipped"; BRC=0' || return 0
       build; plant "$PARTIAL"; run_one "$WS" REPAIR; ended || return 1; [ "$(backups)" = 0 ]; }
w6() { mkcopy W6 php "        if (\$isInsert && \$hasSc) { \$kept++; continue; }" "" || return 0
       build; plant "DROP INDEX idx_wph_conv"; local before; before="$(objs)"; run_one "$WS" REPAIR; ended || return 1; [ "$RC" != 0 ] || [ "$(objs)" != "$(ref)" ]; }
w8() { mkcopy W8 sh 'if pgrep -f '"'"'deploy-5\.18\.[0-9]+\.sh'"'"' >/dev/null 2>&1; then refuse "a deploy script is running"; fi' '' || return 0
       build; plant "$PARTIAL"; bash -c 'exec -a deploy-5.18.109.sh sleep 60' & DPID=$!; sleep 0.3
       run_one "$WS" REPAIR; kill "$DPID" 2>/dev/null; wait "$DPID" 2>/dev/null; DPID=""; ended || return 1; ! grep -q "a deploy script is running" <<< "$OUT"; }
wc_case W1 "the wrapper's gate, the PHP's gate and its read-back all gone: a table of another shape repaired around" w1
if w1c sh; then ok "W1 control: the wrapper's gate gone, the PHP's own gate refuses another shape — the book unchanged"
else bad "W1 control: the wrapper's gate gone, the PHP's own gate did not hold"; fi
if w1c php; then ok "W1 control: the PHP's gate and read-back gone, the wrapper's gate refuses another shape — the book unchanged"
else bad "W1 control: the PHP's gate and read-back gone, the wrapper's gate did not hold"; fi
wc_case W2 "the in-container half run as root" w2
wc_case W3 "any installed version accepted" w3
wc_case W4 "the typed answer ignored" w4
wc_case W5 "the repair made with no backup" w5
wc_case W6 "the self-check row written twice when it exists" w6
wc_case W8 "a running deploy not refused" w8

echo
echo "$PASS passed, $FAIL failed; weakened copies caught $caught of $total"
[ "$FAIL" = 0 ] && [ "$caught" = "$total" ]
