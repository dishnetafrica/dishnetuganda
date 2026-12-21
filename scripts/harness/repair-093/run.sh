#!/usr/bin/env bash
#
# run.sh — the harness for scripts/repair-093.sh and scripts/repair-093.php (migration 093 put whole again after a
# 5.18.109 copy read it NOT WHOLE; root docs/81 §R.6.5 RD35), as root, from any folder. It leaves nothing behind. Run
# it ALONE: never beside a release suite pass or a rehearsal (known limit 6).
#
# A sandbox install: the INSTALLED plugin tree — 5.18.109 (git archive $R093_COMMIT) or, for S8, S10 and S14, 5.18.108
# (3767406) — its ucrm.json, a data folder whose book is made by the tree's OWN MigrationRunner over every migration
# (001 … 093), then planted into a state; and a fake `docker` that runs `exec -u UID:GID -e K=V` through setpriv as
# uid 1000. Typed answers come from a file (DNB_TTY_IN).
#   S1  whole: --status and the repair say WHOLE, nothing to do, the book unchanged
#   S2  an index, the trigger and the self-check row missing (the table kept) → REPAIR: WHOLE, 093's objects exactly
#       the installed 093's, the backup beside the book and readable, the ledger row untouched; the book's three PHP
#       runs (status, backup, repair) as uid 1000, none as root — root's PHP only reads ucrm.json and manifest.json,
#       which open no book (RD35: "093's own statements again as the book's owner"); the next step under 5.18.109 is
#       the deploy's --after-only, never --redeploy (review R3)
#   S3  the column missing as well → REPAIR: WHOLE (the column added, nothing else touched)
#   S4  only an index missing, the self-check row still there → REPAIR: WHOLE, the row kept, not written twice
#   S5  wa_price_hi in another shape → UNREPAIRABLE: refused with "Do not roll back", the book unchanged
#   S6  093 not in the ledger → NOT_RUN: nothing done, the runner named, the next step the deploy's --after-only
#   S7  any answer but REPAIR → nothing changed, no backup
#   S8  a third version installed; 5.18.108 with no 093 file; 093's file not the release's; a root-owned book; no
#       terminal; a deploy running → each refused, each book unchanged against its own reading (a rebuild re-stamps
#       the ledger, so one reading across rebuilds would compare the second each was built in)
#   S9  --status never writes, even on REPAIRABLE; the log is mode 600 and names no phone
#   S10 5.18.108 installed after a rollback that left 093's file on disk, 093 partial → REPAIR: WHOLE (the gate
#       MG-G1's refusal on a redeploy rests on); the next step is the 5.18.109 deploy's --check with --redeploy, then
#       --redeploy, never --after-only (review R3, S3)
#   S11 a statement fails INSIDE the transaction: the self-check INSERT, into a _schema_checks remade with a NOT NULL
#       column of no default (standing() does not judge that table's shape) → everything rolled back, the book equal
#       to its dump, the ledger untouched, one backup, "NOT repaired … Do not roll back for this" (review R4)
#   S12 the ledger records 093 otherwise — a checksum other than the file's (a read during the copy), a row after 093,
#       093 twice, a last row other than 093 — or the column is of another type → each UNREPAIRABLE, the book
#       unchanged (review R1: WHOLE is the deploy's mg093 whole)
#   S13 an index, or the trigger, in another shape (the self-check row missing) → UNREPAIRABLE, the book unchanged
#   S14 5.18.108 installed after a rollback, 093 not in the ledger → NOT_RUN; the next step the 5.18.109 deploy again
#   S15 the data folder: no pluginDataDir in ucrm.json → the .<plugin>-data folder beside the plugin is read;
#       pluginDataDir = <plugin>/data → refused; a data folder with no book → refused
#   S16 a wrong argument → exit 2, before anything is read and before any log
#   S17 the data folder's free space below twice the book's size plus 64 MiB → the backup refused, nothing changed.
#       The book's file is made longer than the free space by a sparse extension: no block is written, and SQLite
#       reads only the pages its header counts (review R6)
#   S18 a deploy started while the question waits → refused right before the backup (nothing changed) and right
#       before the repair (the backup kept, the book unchanged). A stub pgrep answers "running" from a given check on
#       and counts the checks; its control counts three in a whole repair (review R6)
# then weakened copies — each must be caught, and each run must reach its own last line. Another shape is refused
# twice, by the wrapper after its status and by the PHP's own gate (with the read-back behind it): W1 removes both,
# and its two controls show each layer holds alone. The copies are W1–W6, W8 and W9; no W7 was ever written (the
# record's "7 of 7" counted W1–W6 and W8).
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
REAL_PGREP="$(command -v pgrep)" || { echo "pgrep is needed"; exit 2; }
for c in "$R093_COMMIT" "$OLD_COMMIT"; do git -C "$SRCREPO" cat-file -e "$c^{commit}" 2>/dev/null || { echo "this checkout lacks $c"; exit 2; }; done

SB="$(mktemp -d /tmp/r093-XXXXXX)"; chmod 755 "$SB"
DPID=""; XBIN=""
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
mkdir -p "$SB/plugins" "$SB/bin" "$SB/logs" "$SB/trees" "$SB/stub"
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
# S18's pgrep, first on PATH for its runs only: it counts the wrapper's deploy checks, and from the check numbered in
# at on it answers as if a deploy script were running (it starts no process); before that it is the real pgrep
cat > "$SB/stub/pgrep" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$SB/stub/calls") + 1 )); printf '%s\n' "\$n" > "$SB/stub/calls"
if [ "\$n" -ge "\$(cat "$SB/stub/at")" ]; then echo 4242; exit 0; fi
exec "$REAL_PGREP" "\$@"
STUB
chmod 755 "$SB/stub/pgrep"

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
  OUT="$(PATH="${XBIN:+$XBIN:}$SB/bin:$PATH" IN_CONTAINER="$P" DNB_REPAIR_LOG_DIR="$SB/logs" DNB_TTY_IN="$TIN" DNB_TTY_OUT="$SB/ttyout" bash "$w" ${3:+"$3"} 2>&1 </dev/null)"; RC=$?
  LOGF="$(ls "$SB/logs/"repair-093-*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
}
rwrap() {  # the wrapper with the arguments given, no terminal; sets OUT and RC (S16)
  rm -f "$SB/logs/"repair-093-*.log; : > "$SB/docker.log"
  OUT="$(PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_REPAIR_LOG_DIR="$SB/logs" DNB_TTY_IN=/nonexistent/tty bash "$RSH" "$@" 2>&1 </dev/null)"; RC=$?
}
stubrun() {  # $1 = the check from which the stub pgrep answers "running"; REPAIR typed; sets STUBN, the checks made
  printf '0\n' > "$SB/stub/calls"; printf '%s\n' "$1" > "$SB/stub/at"
  XBIN="$SB/stub"; run_one "$RSH" REPAIR; XBIN=""; STUBN="$(cat "$SB/stub/calls")"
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
NOTRUN="DELETE FROM _migrations WHERE filename = '093_price_hi_lead_ask.sql'|DROP TABLE wa_price_hi|DELETE FROM _schema_checks WHERE migration = '093_price_hi_lead_ask.sql'"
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
swap108() {  # the installed tree made 5.18.108's, with 5.18.109's 093 file left on disk beside it; the book kept
  rm -rf "$P"; cp -a "$SB/trees/$OLD_COMMIT/$PLUGIN" "$P"; cp "$SB/trees/$R093_COMMIT/$PLUGIN/migrations/093_price_hi_lead_ask.sql" "$P/migrations/"
  printf '{"pluginDataDir":"%s"}\n' "$D" > "$P/ucrm.json"; chown -R 1000:1000 "$SB/plugins"; chmod 755 "$SB/plugins"; }
# S11: _schema_checks made again with one more column, NOT NULL and with no default, its other rows copied in; 093's
# INSERT then fails inside the repair's transaction, after the index the same plant took out has been made again
SC_REMAKE="CREATE TEMP TABLE sc_keep AS SELECT migration, expected, found, checked_at FROM _schema_checks|DROP TABLE _schema_checks|CREATE TABLE _schema_checks (migration TEXT PRIMARY KEY, expected INTEGER NOT NULL, found INTEGER NOT NULL, checked_at TEXT NOT NULL DEFAULT (datetime('now')), planted TEXT NOT NULL, CHECK (found = expected))|INSERT INTO _schema_checks (migration, expected, found, checked_at, planted) SELECT migration, expected, found, checked_at, 'kept' FROM sc_keep"
S11_PLANT="DROP INDEX idx_wph_conv|DELETE FROM _schema_checks WHERE migration = '093_price_hi_lead_ask.sql'|$SC_REMAKE"
# S12: the ledger made again without its UNIQUE on filename, every row copied, then 093's row once more (a later id)
X32="'0123456789abcdef0123456789abcdef'"
TWICE="CREATE TEMP TABLE mk AS SELECT id, filename, checksum, applied_at, duration_ms FROM _migrations|DROP TABLE _migrations|CREATE TABLE _migrations (id INTEGER PRIMARY KEY AUTOINCREMENT, filename TEXT NOT NULL, checksum TEXT NOT NULL, applied_at TEXT NOT NULL DEFAULT (datetime('now')), duration_ms INTEGER DEFAULT 0)|INSERT INTO _migrations (id, filename, checksum, applied_at, duration_ms) SELECT id, filename, checksum, applied_at, duration_ms FROM mk|INSERT INTO _migrations (filename, checksum, applied_at, duration_ms) SELECT filename, checksum, applied_at, duration_ms FROM mk WHERE filename = '093_price_hi_lead_ask.sql'"
p_cks()   { plant "$PARTIAL|UPDATE _migrations SET checksum = $X32 WHERE filename = '093_price_hi_lead_ask.sql'"; }
p_after() { plant "$PARTIAL|INSERT INTO _migrations (filename, checksum) VALUES ('094_a_later_file.sql', $X32)"; }
p_twice() { plant "$PARTIAL|$TWICE"; }
p_last()  { plant "$PARTIAL|INSERT INTO _migrations (filename, checksum) VALUES ('000_recorded_late.sql', $X32)"; }
p_type()  { dropcol; sq "ALTER TABLE wa_conversations ADD COLUMN lead_ask_at INTEGER"; }
p_idx()   { plant "DELETE FROM _schema_checks WHERE migration = '093_price_hi_lead_ask.sql'|DROP INDEX idx_wph_due|CREATE INDEX idx_wph_due ON wa_price_hi(due_at)"; }
p_trg()   { plant "DELETE FROM _schema_checks WHERE migration = '093_price_hi_lead_ask.sql'|DROP TRIGGER wph_phone_erase_only|CREATE TRIGGER wph_phone_erase_only BEFORE UPDATE OF phone ON wa_price_hi BEGIN SELECT RAISE(ABORT, 'another shape'); END"; }
unrep() {  # $1 = the scenario, $2 = what, $3 = its plant (a function), $4 = the line the status prints for it
  build; "$3"; local B; B="$(dump)"; run_one "$RSH" REPAIR
  check "$RC" 1 "$1 $2: refused"; has "$OUT" "093 is UNREPAIRABLE by this script" "$1 $2: read UNREPAIRABLE"
  has "$OUT" "$4" "$1 $2: named on its own line"; check "$(dump)|$(backups)" "$B|0" "$1 $2: the book unchanged, no backup made"
}
for f in ok bad check has hasnt scen scen_close build sq dump ref objs backups run_one rwrap stubrun bookown bookroot rootphp medit mkcopy s8b s8u ended plant dropcol swap108 p_cks p_after p_twice p_last p_type p_idx p_trg unrep; do
  declare -F "$f" >/dev/null || { echo "harness: $f is not defined before the first scenario"; exit 2; }
done

scen S1 "whole: nothing to do, the book unchanged" 6
build; B="$(dump)"
run_one "$RSH" - --status; check "$RC" 0 "S1 --status exits 0"; has "$OUT" "093 is WHOLE: nothing to repair." "S1 --status reads WHOLE"
run_one "$RSH" REPAIR; check "$RC" 0 "S1 the repair exits 0"; has "$OUT" "093 is WHOLE: nothing to repair." "S1 the repair asks nothing on WHOLE"
check "$(dump)" "$B" "S1 the book unchanged"; check "$(backups)" 0 "S1 no backup made"

scen S2 "an index, the trigger and the self-check row missing → REPAIR: whole" 13
build; plant "$PARTIAL"; MIG0="$(dump | grep '^mig ')"
run_one "$RSH" REPAIR
check "$RC" 0 "S2 exits 0"; has "$OUT" "093 is REPAIRABLE" "S2 read REPAIRABLE first"; has "$OUT" "answered REPAIR" "S2 the answer logged"
has "$OUT" "== 093 is WHOLE." "S2 says WHOLE"; check "$(objs)" "$(ref)" "S2 093's five objects exactly as the installed 093 makes them"
has "$(dump)" "sc 093_price_hi_lead_ask.sql 6 6" "S2 the self-check row written, 6 of 6"; has "$(dump)" "col 1" "S2 the column there"
check "$(dump | grep '^mig ')" "$MIG0" "S2 the runner's ledger untouched"; check "$(backups)" 1 "S2 one backup beside the book"
check "$(php -r '$b = glob($argv[1] . "/repair-093-before-*.sqlite3")[0]; echo (new PDO("sqlite:" . $b))->query("PRAGMA integrity_check")->fetchColumn();' "$D")" ok "S2 the backup reads ok"
check "$(bookown)/$(bookroot)/$(rootphp)" "3/0/0" "S2 the book's three PHP runs (status, backup, repair) as uid 1000, none as root; root's PHP reads only ucrm.json and manifest.json"
has "$OUT" "deploy-5.18.109.sh --after-only" "S2 the next step under 5.18.109: the deploy's --after-only"
hasnt "$OUT" "--redeploy" "S2 … never --redeploy under 5.18.109"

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

scen S6 "093 not in the ledger → NOT_RUN, nothing done" 6
build; plant "$NOTRUN"; B="$(dump)"
run_one "$RSH" REPAIR
check "$RC" 0 "S6 exits 0"; has "$OUT" "093 has NOT RUN in this book yet" "S6 reads NOT_RUN"; has "$OUT" "the plugin's own runner applies it" "S6 names the runner"
check "$(dump)" "$B" "S6 the book unchanged"
has "$OUT" "deploy-5.18.109.sh --after-only" "S6 the next step under 5.18.109: the deploy's --after-only"
hasnt "$OUT" "--redeploy" "S6 … never --redeploy under 5.18.109"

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

scen S10 "5.18.108 installed after a rollback, 093's file left on disk, 093 partial → REPAIR: whole" 8
build; plant "$PARTIAL"; swap108
run_one "$RSH" REPAIR
check "$RC" 0 "S10 exits 0"; check "$(objs)" "$(ref)" "S10 093's objects exact"; has "$OUT" "installed 5.18.108, 093 as the release carries it" "S10 names 5.18.108"
has "$(dump)" "sc 093_price_hi_lead_ask.sql 6 6" "S10 the self-check row 6 of 6"; check "$(backups)" 1 "S10 the backup made"
has "$OUT" "deploy-5.18.109.sh --check --redeploy" "S10 the next step: the 5.18.109 deploy's --check with --redeploy"
has "$OUT" "deploy-5.18.109.sh --redeploy" "S10 … then --redeploy, its own command"
hasnt "$OUT" "deploy-5.18.109.sh --after-only" "S10 … never --after-only, which refuses under 5.18.108"

scen S11 "a statement fails INSIDE the transaction → everything rolled back, the book as it was" 10
build; plant "$S11_PLANT"; B="$(dump)"; MIG0="$(dump | grep '^mig ')"
run_one "$RSH" REPAIR
check "$RC" 1 "S11 exits 1"; has "$OUT" "093 is REPAIRABLE" "S11 read REPAIRABLE first (the remade table's shape is not judged)"
has "$OUT" "everything was rolled back" "S11 the PHP rolled everything back"; has "$OUT" "NOT repaired" "S11 the wrapper says NOT repaired"
has "$OUT" "nothing was committed" "S11 … and that nothing was committed"; has "$OUT" "Do not roll back for this" "S11 … and not to roll back"
check "$(dump)" "$B" "S11 the book equal to its dump (the index made inside the transaction is gone)"
check "$(dump | grep '^mig ')" "$MIG0" "S11 the runner's ledger untouched"; check "$(backups)" 1 "S11 exactly one backup"
has "$OUT" "stays in the data folder" "S11 the backup named as kept"

scen S12 "the ledger records 093 otherwise, or the column is of another type → UNREPAIRABLE, the book unchanged" 21
unrep S12 "a ledger checksum other than the file's (a read during the copy), part of 093 missing" p_cks "the runner recorded 093 from other bytes"
has "$OUT" "this script never changes the ledger" "S12 … says this script never changes the ledger"
unrep S12 "a ledger row after 093" p_after "a later migration exists"
unrep S12 "093 recorded twice" p_twice "recorded 2 times"
unrep S12 "a ledger whose last row is not 093" p_last "the ledger's last row: NOT 093"
unrep S12 "lead_ask_at of another type (INTEGER)" p_type "wa_conversations.lead_ask_at: present IN ANOTHER SHAPE"

scen S13 "an index, or the trigger, in another shape → UNREPAIRABLE, the book unchanged" 8
unrep S13 "an index of another shape" p_idx "idx_wph_due: present IN ANOTHER SHAPE"
unrep S13 "the trigger of another shape" p_trg "wph_phone_erase_only: present IN ANOTHER SHAPE"

scen S14 "5.18.108 installed after a rollback, 093 not in the ledger → NOT_RUN; the next step the 5.18.109 deploy again" 6
build; plant "$NOTRUN"; B="$(dump)"; swap108
run_one "$RSH" REPAIR
check "$RC" 0 "S14 exits 0"; has "$OUT" "093 has NOT RUN in this book yet" "S14 reads NOT_RUN"
has "$OUT" "deploy-5.18.109.sh --check --redeploy" "S14 the next step: the 5.18.109 deploy's --check with --redeploy"
has "$OUT" "deploy-5.18.109.sh --redeploy" "S14 … then --redeploy, its own command"
hasnt "$OUT" "deploy-5.18.109.sh --after-only" "S14 … never --after-only, which refuses under 5.18.108"
check "$(dump)" "$B" "S14 the book unchanged"

scen S15 "the data folder: the .<plugin>-data fallback read; <plugin>/data refused; no book refused" 7
build; plant "$PARTIAL"; B="$(dump)"
printf '{}\n' > "$P/ucrm.json"
run_one "$RSH" - --status; check "$RC" 0 "S15 no pluginDataDir in ucrm.json: the .$PLUGIN-data folder beside the plugin is read"
has "$OUT" "093 is REPAIRABLE" "S15 … and its book judged"
printf '{"pluginDataDir":"%s/data"}\n' "$P" > "$P/ucrm.json"; mkdir -p "$P/data"
run_one "$RSH" - --status; check "$RC" 1 "S15 pluginDataDir = <plugin>/data: refused"; has "$OUT" "could not be found beside the plugin" "S15 … said"
mkdir -p "$SB/plugins/nobook"; printf '{"pluginDataDir":"%s"}\n' "$SB/plugins/nobook" > "$P/ucrm.json"
run_one "$RSH" - --status; check "$RC" 1 "S15 a data folder with no book: refused"; has "$OUT" "no book at the data directory" "S15 … said"
check "$(dump)" "$B" "S15 the book unchanged through all three"

scen S16 "a wrong argument → exit 2, before anything is read, no log" 6
rwrap --repair; check "$RC" 2 "S16 an unknown argument exits 2"; has "$OUT" 'unknown argument "--repair"' "S16 … and is named"
rwrap --status --status; check "$RC" 2 "S16 two arguments exit 2"; has "$OUT" "one argument at most" "S16 … and say so"
check "$(ls "$SB/logs/"repair-093-*.log 2>/dev/null | wc -l | tr -d ' ')" 0 "S16 no log made"
check "$(wc -l < "$SB/docker.log" | tr -d ' ')" 0 "S16 nothing read from the container"

scen S17 "the data folder's free space below twice the book's size plus 64 MiB → the backup refused" 6
build; plant "$PARTIAL"; B="$(dump)"
AV="$(df -B1 --output=avail "$D" | tail -1 | tr -d ' ')"
truncate -s "$(( ${AV:-0} + 1073741824 ))" "$D/plugin.sqlite3"; check "$?" 0 "S17 the book's file made longer than the free space (sparse: no block written)"
run_one "$RSH" REPAIR
check "$RC" 1 "S17 refused"; has "$OUT" "twice the book's size" "S17 … names the rule"; has "$OUT" "the backup could not be made" "S17 … at the backup"
check "$(dump)" "$B" "S17 the book unchanged (SQLite reads only the pages its header counts)"; check "$(backups)" 0 "S17 no backup made"

scen S18 "a deploy started while the question waits → refused right before the backup, and right before the repair" 15
build; plant "$PARTIAL"; B="$(dump)"; stubrun 2
check "$RC" 1 "S18 a deploy seen at the second check: refused"; check "$STUBN" 2 "S18 … at the check right before the backup"
has "$OUT" "a deploy script is running" "S18 … said"; has "$OUT" "Nothing was changed." "S18 … nothing changed, said"
check "$(dump)" "$B" "S18 … the book unchanged"; check "$(backups)" 0 "S18 … no backup made"
has "$OUT" "The log: $SB/logs/repair-093-repair-" "S18 … the refusal names the log, which exists by then (review R5)"
build; plant "$PARTIAL"; B="$(dump)"; stubrun 3
check "$RC" 1 "S18 a deploy seen at the third check: refused"; check "$STUBN" 3 "S18 … at the check right before the repair"
has "$OUT" "the backup made in step 2" "S18 … the backup named as kept"; check "$(dump)" "$B" "S18 … the book unchanged"
check "$(backups)" 1 "S18 … its one backup"
build; plant "$PARTIAL"; stubrun 4
check "$RC" 0 "S18 control: no deploy seen, the repair runs"; check "$STUBN" 3 "S18 control: three checks in a whole repair"
has "$OUT" "== 093 is WHOLE." "S18 control: WHOLE"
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
# W8 takes out the deploy check itself, so all three of its calls (before the status, the backup and the repair) go
w8() { mkcopy W8 sh 'deploying() { pgrep -f '"'"'deploy-5\.18\.[0-9]+\.sh'"'"' >/dev/null 2>&1; }' 'deploying() { false; }' || return 0
       build; plant "$PARTIAL"; bash -c 'exec -a deploy-5.18.109.sh sleep 60' & DPID=$!; sleep 0.3
       run_one "$WS" REPAIR; kill "$DPID" 2>/dev/null; wait "$DPID" 2>/dev/null; DPID=""; ended || return 1; ! grep -q "a deploy script is running" <<< "$OUT"; }
# W9 (review R4) takes out the transaction: no BEGIN IMMEDIATE, COMMIT or ROLLBACK. On S11's book the statements then
# run in autocommit, the index stays made when the INSERT fails, and the book is changed. (W7 was never written.)
w9() { mkcopy W9 php "\$p->exec('BEGIN IMMEDIATE');" "" "\$p->exec('COMMIT');" "" "\$p->exec('ROLLBACK');" "" || return 0
       build; plant "$S11_PLANT"; local B; B="$(dump)"; run_one "$WS" REPAIR; ended || return 1; [ "$(dump)" != "$B" ]; }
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
wc_case W9 "the repair run without its transaction" w9

echo
echo "$PASS passed, $FAIL failed; weakened copies caught $caught of $total"
[ "$FAIL" = 0 ] && [ "$caught" = "$total" ]
