# Part MG — 5.18.108 (root docs/77 §QF.15.3 QD3–QD7, QD9; wip/derive-5.18.108/MAP.md, "partMG"): migration 092,
# 5.18.107's one migration, becomes a CARRIED file. 5.18.107's partMG added it (root docs/76 §T.3 items 1–9); its edits
# are spent — they turned 5.18.106's text into 5.18.107's — and what is reused is its Git assertions, re-pointed to
# 771a3c1 → the pin, and its structure. 092 has been in the live ledger since 5.18.107's first boot (30 Nov 13:44:13 UTC,
# root docs/07) and 5.18.108 adds no migration, so every path that existed for 092's first apply retires (QD5), and what
# stays reads 092 as 089–091 are read. The edits, in the order they run (top of the script to the bottom):
#   1  the constants (QD3, QD9): MIG107_* keep their names and describe what the live book must carry, as MIG104_* do.
#      MIG107_STMTS retires (only QF-G2's first-apply pair read it); MIG107_N stays (A0's one loop counts 089–092 with
#      it); MIG107_LAST_PATH and MIG107_SHA stay for QD6's note; NA-G1's and NA-CA1's sentinels stay
#   2  QF_PHP (QD5): the modes mgledger and neg092 retire, with their names in QF_PHP's header and putenv lines; mg, na
#      and the trial's EXTRA carry byte for byte (K6's modes running a MigrationRunner become neg and trial)
#   3  LK-CA2's and LK-RB1's _schema_checks rows (QD5): exact equality only; lk_mg_g1 retires (keepcheck's K4b follows)
#   4  mg_after (QD5–QD7): MG-CA1 one fresh-copy 'mg' reading, no wait; NA-CA1 byte for byte; QD6's one note on a
#      checksum WARNING for 092; MG_SAY only for NA-CA1's probe-1 throw (the FAILED lead's words are partH's); MG-CA2
#      retires whole, its state-file record with it
#   5  MG-G1 (QD4): only 092 present and whole; absent — the clean form, none of its objects — is NO-GO "open the plugin
#      once, then run this again" (QF-G1's 088 refusal, the precedent); any other reading the not-whole NO-GO, as before
#   6  QF-G2 (QD5): its 092 verdict the present pair alone; neg092's run and its pairing rule retire; its stop and ok
#      lines follow
#   7  the migration wordings of this family, taken here from partT as one (MAP partMG; critic:contradictions): QF-CA1's
#      FAIL, VN-M1's and OF-M1's "so no boot applies ...", OF-M2's "holds none line" (the 30 Nov record's defect) and
#      the 5.18.98 R7 history comment beside bk2_judge
#   8  R7 and RB (QD5): db_judge back to 5.18.106's five arguments and "same" in every mode; db_mig107 retires; the
#      database header's migration clause (its rollback clause stays partR's) and the R7 comment follow
#   9  A0 (QD3): the pin adds no migration — [ "$N_MIG" = "0" ] || stop — and 089–092 are the reviewed files at the
#      pin by sha256 and md5, one loop over MIG104_SUMS and MIG107_SUMS; the migrations line says none added; 5.18.107's
#      added-migration machinery retires (A0's ok line is partB's, already re-pointed)
#  10  the DEPLOY step's state lines (QD5, QD8): MG_G1 no longer written, QF_COPY_UNIX kept; mg_after's call-site
#      comment (the call line itself byte for byte: partZ's Z13 reads it)
# Read off Git before any edit, never typed: no migrations/ path in 771a3c1 → the pin; 092 the same file at both by
# sha256 and md5 (eb90f11e…, c51beb50…), and the source's constants as Git has them; 092's 7 statements ending in its
# one self-check over the five objects the 'mg' mode names; MigrationRunner the same at both and holding what the
# carried modes and QD6's note read; the files the 'na' mode loads outside the delta, and the pin's worker still reading
# the list through NoAiList::listedId; 092 held by its sha256 in PREV_KEPT alone (partA); 092's apply time as root
# docs/07 and root docs/77 §QF.15.2 record it. Sets ctx["mg108"] for partZ and keepcheck108 (the retired names).
import re
from d108lib import git, sha_at, md5_at

MIG = "migrations/092_wa_no_ai.sql"
SUM092 = ("eb90f11e1160ca7d", "c51beb50b567131e")   # root docs/76 §T.3's prefixes; the whole values are read off Git
OBJECTS = ["wa_no_ai", "idx_wna_active", "wna_never_deleted", "wna_identity_fixed", "wna_lift_once"]
VERSIONS = ("5.18.107", "5.18.108")                 # 092's release (live, the rollback target) and the pin's (partA)
BASE7 = "771a3c1"
APPLIED = "30 Nov 13:44:13 UTC"                     # 092's first apply on the live install, as the two documents say
RECORD = ("docs/07-change-control.md", "## 30 Nov — 5.18.107 DEPLOYED (copy 13:44:12 UTC)",
          "**092 applied at the first boot after the copy** (13:44:13 UTC)")
DESIGN = ("docs/77-uganda-quotation-fields-5-18-108-design.md",
          "No migration (092, 5.18.107's, is in the live ledger since 30 Nov 13:44:13 UTC)")
NA_LIBS = ["bootstrap_data", "timezone", "UtcClock", "PluginConfig", "TenantProfile", "StaffJobsGate", "NoAiList"]
RUNNER = "lib/MigrationRunner.php"
# what the carried modes parse (the trial's EXTRA: the OK and PARTIAL lines; mg: the ledger the runner writes and its
# splitStatements), what QD6's note greps (the WARNING line), the glob every run reads, and the pass over an applied
# file — no result and no line — that QF-G2's one accepted pair "present|092:none:none:-" rests on. The trim marker
# retires with MG-CA2.
RUNNER_NEEDLES = (
    "'INSERT OR IGNORE INTO _migrations (filename, checksum, duration_ms) VALUES (?, ?, ?)'",
    '$this->log("OK: {$filename} ({$stmtOk} stmts, {$durationMs}ms)");',
    '$this->log("PARTIAL: {$filename} — {$stmtOk} ok, " . count($stmtErrors) . " skipped: {$summary}");',
    '$this->log("WARNING: {$filename} has been modified after being applied (checksum mismatch). Skipping.");',
    "$files = glob($this->migrationsDir . '/*.sql');",
    "public static function splitStatements(string $sql): array",
    "if (isset($applied[$filename])) {",
    "continue; // Skip already-applied migrations",
)
WARN = "WARNING: 092_wa_no_ai.sql has been modified after being applied (checksum mismatch)"


def split_statements(sql):
    """lib/MigrationRunner.php's splitStatements, ported (stripComments first): the statements as the runner runs them.
    Carried from 5.18.107's partMG unchanged."""
    out, n, i, ins = [], len(sql), 0, False
    s = []
    while i < n:                               # stripComments
        c = sql[i]
        if ins:
            s.append(c)
            if c == "'":
                if i + 1 < n and sql[i + 1] == "'":
                    s.append(sql[i + 1]); i += 2; continue
                ins = False
            i += 1; continue
        if c == "'":
            ins = True; s.append(c); i += 1; continue
        if c == "-" and i + 1 < n and sql[i + 1] == "-":
            while i < n and sql[i] != "\n":
                i += 1
            s.append("\n"); i += 1; continue
        s.append(c); i += 1
    sql = "".join(s)
    n, buf, ins, depth, i = len(sql), "", False, 0, 0
    while i < n:
        c = sql[i]
        if ins:
            buf += c
            if c == "'":
                if i + 1 < n and sql[i + 1] == "'":
                    buf += sql[i + 1]; i += 2; continue
                ins = False
            i += 1; continue
        if c == "'":
            ins = True; buf += c; i += 1; continue
        if c in "bB" and re.match(r"(?i)^begin\b", sql[i:i + 6]) and re.search(r"(?i)\bcreate\s+trigger\b", buf):
            depth += 1
        elif c in "eE" and depth > 0 and re.match(r"(?i)^end\b", sql[i:i + 4]):
            depth -= 1
        if c == ";" and depth == 0:
            t = buf.strip()
            if t:
                out.append(t)
            buf = ""; i += 1; continue
        buf += c; i += 1
    t = buf.strip()
    if t:
        out.append(t)
    return out


def _w(text, why):
    """Every comment line of a text this part writes is at most 120 characters (as partA's wrap() keeps them)."""
    for ln in text.split("\n"):
        if ln.lstrip().startswith("#") and len(ln) > 120:
            raise SystemExit(f"PART MG: a comment line is longer than 120 characters ({why}): {ln[:80]!r}")
    return text


def _block(doc, first, last, n, needles, why):
    """The whole lines from the one starting with FIRST (exactly one) to the next one starting with LAST: exactly N of
    them, each needle among them — asserted before lines_between replaces them. Returns them, joined."""
    ls = doc.t.split("\n")
    a = [i for i, l in enumerate(ls) if l.startswith(first)]
    if len(a) != 1:
        raise SystemExit(f"PART MG: {why}: its first line found {len(a)} times")
    b = next((i for i in range(a[0], len(ls)) if ls[i].startswith(last)), None)
    if b is None or b - a[0] + 1 != n:
        raise SystemExit(f"PART MG: {why}: the block is {None if b is None else b - a[0] + 1} lines, not {n}")
    blk = "\n".join(ls[a[0]:b + 1])
    for s in needles:
        if s not in blk:
            raise SystemExit(f"PART MG: {why}: the block does not hold {s[:80]!r}")
    return blk


def _sums(doc, name):
    head = name + "=\"$(cat <<'SUMS'\n"
    if doc.t.count(head) != 1:
        raise SystemExit(f"PART MG: {name} is not found once")
    return doc.t[doc.t.index(head) + len(head):].split("\nSUMS\n", 1)[0].split("\n")


# ── 1 — the constants' comment (QD3, QD9) ──
MIG107_FIRST = ("# 5.18.107 (root docs/76 §T.3): its one migration, 092 — the assistant-off list, wa_no_ai — added, never "
                "modified, and")
MIG107_LAST = "# rollback leaves its table, rows and file, and bf29cbd names none of them."
T_MIG107 = "\n".join([
    "# 5.18.107's one migration (root docs/76 §T.3), 092 — the assistant-off list, wa_no_ai — verifying itself (MIG107_SC,",
    "# its key and expected count; MIG107_OBJECTS, the five names its INSERT counts). 5.18.108 (root docs/77 §QF.15.3 QD3,",
    "# QD9): a carried file, as MIG104_* are, under the same names — applied at 5.18.107's first boot (30 Nov 13:44:13 UTC,",
    "# root docs/07), it is what the live book must already carry. The reviewed file byte for byte (sha256) and its checksum",
    "# as the runner records it in _migrations (md5), from Git, the same at 771a3c1 and the pin: A0 reads it at the pin;",
    "# MG-G1 refuses a book that does not hold it whole (QD4); QF-G2's trial passes over it; MG-CA1 and NA-CA1 read it after",
    "# the copy (QD6); R7 and RB read the ledger the same (QD5). A rollback leaves its table, rows and file as they are."])

# ── 2 — QF_PHP (QD5) ──
PHP_HEAD_OLD = r'''// container. Every mode but "lk", "base", "rbn", "mgledger" and (at the baseline) "lkrows" reads only a COPY in a folder
// of this run's; those open the live book with SQLITE_OPEN_READONLY and read its files as text — counts, key names and keyed
'''
PHP_HEAD_NEW = r'''// container. Every mode but "lk", "base", "rbn" and (at the baseline) "lkrows" reads only a COPY in a folder of this
// run's; those open the live book with SQLITE_OPEN_READONLY and read its files as text — counts, key names and keyed
'''
PUTENV_MG_OLD = r'''if (in_array($mode, ['mg', 'mgledger'], true)) putenv('DN_VAULT_FILE=' . dirname((string)($a[$mode === 'mg' ? 1 : 0] ?? '')) . '/qf-' . $mode . '-vault-none.json');
'''
PUTENV_MG_NEW = r'''if ($mode === 'mg') putenv('DN_VAULT_FILE=' . dirname((string)($a[1] ?? '')) . '/qf-mg-vault-none.json');
'''
MGLEDGER_OLD = r'''    case 'mgledger': // mgledger DB — 5.18.107 (root docs/76 §T.3 item 6): MG-CA1's bounded wait — 092's row in the LIVE book's
                     // migration ledger, read-only, the ledger only (as OF-M1's 'ledger' reads 091's); 1 or 0
        $p = $ro($a[0]);
        echo 'mig092=', (int)$one($p, "SELECT COUNT(*) FROM _migrations WHERE filename = '092_wa_no_ai.sql'");
        break;

'''
NEG_MODE = "    case 'neg092': // neg092 ROOT DIR"
NOTES_MODE = "    case 'notes':  // notes ROOT DIR"
VARS_OLD = 'MG_G1=""; MG_G1_LINE=""; QF_G2_MG=""; QF_G2_NEG092=""'
VARS_NEW = ('MG_G1=""; MG_G1_LINE=""; QF_G2_MG=""; NA_G1=""; MG_SAY=""; NA_P1=""; NA_CA1_R=""   # 5.18.107 (root docs/76 §T.3); '
            "5.18.108 (root docs/77 §QF.15.3 QD5–QD7): its first-apply variables retired")

# ── 3 — LK-CA2's and LK-RB1's _schema_checks rows (QD5) ──
LKG1_FIRST = "# lk_mg_g1 — MG-G1's verdict as lk_rows_judge reads it"
LKG1_LAST = "lk_mg_g1() { "
LK_FIRST = ("  # 5.18.107 (root docs/76 §T.3 item 9): exact, or after = before plus exactly 092_wa_no_ai.sql:5/5 where MG-G1 "
            "read 092")
LK_LAST = '  else bad "$c a _schema_checks row changed $w ('
LK_IF = '  if [ "$sca" = "$scb" ]; then ok "$c every _schema_checks row unchanged $w'
T_LK_HEAD = "\n".join([
    "  # 5.18.108 (root docs/77 §QF.15.3 QD5): exact equality is the only acceptance, as before 5.18.107 — 5.18.108's first",
    "  # boot applies no migration and a rollback to 5.18.107 applies none, so no self-check adds a row (5.18.107's one-row",
    "  # acceptance for 092's first apply retired)",
    "  local scb sca",
    '  scb="$(qf_kv "$b0" sc)"; sca="$(qf_kv "$a0" sc)"'])
T_LK_ELSE = r'''  else bad "$c a _schema_checks row changed $w ($(printf '%s' "$scb" | tr ',' ' ') → $(printf '%s' "$sca" | tr ',' ' ')) — none may be added or changed: neither $EXPECTED_VERSION's first boot nor a rollback to $BASELINE_VERSION applies a migration"; fi'''

# ── 4 — mg_after (QD5–QD7): its old head and end; the NA-CA1 block between them is carried byte for byte ──
MG_OLD_HEAD = ("# ── 5.18.107 (root docs/76 §T.3 items 6 and 7): migration 092 after the copy — MG-CA1, MG-CA2 and NA-CA1, "
               "stage R\n")
MG_END = "\n}\n# qf_stage — "
NA0 = "    # NA-CA1 — the same probes as NA-G1, through the installed NoAiList, on this copy\n"
NA1 = '    cih_drop "$sub"\n'
MG_HEAD = r'''# ── 5.18.108 (root docs/77 §QF.15.3 QD5–QD7): migration 092 after the copy — MG-CA1 and NA-CA1, stage R (the deploy
#    run and --after-only), before R7. 092 has been in the live ledger since 5.18.107's first boot (30 Nov 13:44:13 UTC,
#    root docs/07) and 5.18.108 applies no migration, so nothing is waited for: MG-CA1 reads 092 once, on a fresh copy
#    through the installed code, as QF-CA1 reads 089–091; NA-CA1 reads the list the way the worker reads it, as in
#    5.18.107. One note names a checksum WARNING for 092 in migration.log as the copy's own rewrite of the same bytes
#    (root docs/76 §T.6, TD12), only where MG-CA1 and NA-CA1 hold and the installed 092 reads the pin's sha256 — the
#    note's own reading: 092 is not in 5.18.108's delta, so R1 does not read it (QD6). 5.18.107's 60-s wait on the
#    live ledger, its dated applied_at note and MG-CA2 retired (QD5). ──
mg_after() {
  local inst="$1" o sub v r1 wl ok1="" ok2=""
  NA_P1=""   # set only by this run's NA-CA1 probe
  cih_main || true   # the run's folder, made in this shell before the readings on copies below, which run in $( … ) (DS3-fix1)
  r1="$( [ "$(sha256sum "$DEST/$MIG107_LAST_PATH" 2>/dev/null | cut -c1-64)" = "$MIG107_SHA" ] && echo ok || echo bad )"   # the installed 092 at the pin's sha256 — the note's own reading, not R1's (QD6)
  if [ -z "$inst" ] || ! sub="$(qf_copy mg "$inst")"; then
    bad "MG-CA1 a fresh copy to read 092 on could not be made — ${sub:-no installed code to read with}; MG-CA1 and NA-CA1 are not judged"
  else
    # MG-CA1 — 092 on the fresh copy, through the installed code, read once: in the ledger with its checksum, its
    # _schema_checks row at its count, its five objects as the pin's 092 makes them on :memory: (as MG-G1 reads it)
    o="$(qf_php mg "$sub/code" "$sub/plugin.sqlite3")"
    case "$o" in
      "mig092=1 cks=${MIG107_LAST_MD5:0:16} sc=${MIG107_SC##*:}/${MIG107_SC##*:} objects=5/5 objsql=same table=1 at="*) ok1=1
        ok "MG-CA1 092 on a fresh copy after the copy, still whole: in the migration ledger with its checksum ${MIG107_LAST_MD5:0:16}…, its _schema_checks row ${MIG107_SC##*:} of ${MIG107_SC##*:}, its five objects as the pin's 092 makes them ($o)" ;;
      ""|"?"*) bad "MG-CA1 092 could not be read on a fresh copy after the copy (${o:-no answer}): whether its ledger row, checksum, _schema_checks row and objects are whole is NOT ESTABLISHED" ;;
      *) bad "MG-CA1 092 on a fresh copy after the copy is not whole ($o; the reviewed checksum ${MIG107_LAST_MD5:0:16}…, ${MIG107_SC##*:} of ${MIG107_SC##*:}, its five objects) — the deploy's stage A read it whole (MG-G1), and $EXPECTED_VERSION adds no migration, so no boot applies it and waiting changes nothing: the book's 092 changed since then, or this reading failed. Send the log file" ;;
    esac
'''
MG_TAIL = r'''  fi
  # 5.18.108 (root docs/77 §QF.15.3 QD6): every copy rewrites the applied 092 with the same bytes, and a boot reading it
  # mid-write logs a checksum WARNING for it once and passes over it (root docs/76 §T.6, TD12). Named in one note, and
  # only where MG-CA1 and NA-CA1 hold and the installed 092 reads the pin's sha256 (the note's own reading); not judged
  if [ -n "$ok1" ] && [ -n "$ok2" ] && [ "$r1" = "ok" ]; then
    wl="$(docker exec "$CONTAINER" sh -c 'grep -cF "WARNING: 092_wa_no_ai.sql has been modified after being applied (checksum mismatch)" "$1/migration.log" 2>/dev/null' _ "$PDD_IN" 2>/dev/null </dev/null)"
    case "$wl" in ''|0|*[!0-9]*) ;; *) note "MG-CA1 migration.log holds $wl checksum WARNING line(s) for 092 — the copy's own rewrite of the same bytes, which a boot read mid-write and passed over (root docs/76 §T.6, TD12; root docs/77 §QF.15.3 QD6): MG-CA1 (its checksum, ${MIG107_SC##*:} of ${MIG107_SC##*:}, its five objects) and NA-CA1 hold, and the installed $MIG107_LAST_PATH reads the pin's sha256 (read for this note: R1 judges only the files $EXPECTED_VERSION changes), so the WARNING was transient" ;; esac
  fi
  # the FAILED summary's lead (root docs/77 §QF.15.3 QD7): one case alone — NA-CA1's probe 1, the worker's own read,
  # threw: the list does not read, so no Uganda customer gets an AI reply. Every other failure here is said by its own
  # line above (5.18.107's other leads, for 092's first apply, retired)
  MG_SAY=""
  case "$NA_CA1_R|$NA_P1" in "bad|?"*) MG_SAY=na ;; esac
}
'''

# ── 5 — MG-G1 (QD4) ──
MGG1_FIRST = ("  # MG-G1 — 5.18.107 (root docs/76 §T.3 item 2): 092 on this copy, through the pin's code: absent from the ledger "
              "(a first")
NOTWHOLE = '    *) cih_drop "$sub"; stop "NO-GO (MG-G1): the book holds a 092 that is not whole ($o)'
T_MGG1 = r'''  # MG-G1 — 5.18.107 (root docs/76 §T.3 item 2); 5.18.108 (root docs/77 §QF.15.3 QD4): 092 on this copy, through the
  # pin's code, present whole — its checksum, its _schema_checks row 5 of 5, its five objects as the pin's 092 makes
  # them — as 5.18.107's first boot applied it. Nothing else is accepted, and a refusal changes nothing. Absent from the
  # ledger with none of its objects, under a live 5.18.107, is a fault and never a first deploy: 5.18.107's runner
  # applies 092 the first time its code opens this book, so the plugin is opened once and this run again (QF-G1's 088
  # refusal is the precedent). Any other reading is a 092 the runner recorded partial, or with other bytes, which it
  # never re-runs — where its table was not made the list stays unreadable and no Uganda customer gets an AI reply
  # (§X.5); where it was, what it skipped is missing for good — and a deploy over it repairs neither. Its repair is not
  # this script's (root docs/76 §T.10, known limits). MG_G1 holds present, for QF-G2 alone.
  o="$(qf_php mg "$sub/code" "$sub/plugin.sqlite3")"; MG_G1_LINE="$o"
  case "$o" in
    "mig092=1 cks=${MIG107_LAST_MD5:0:16} sc=5/5 objects=5/5 objsql=same table=1 at="*) MG_G1=present
      ok "MG-G1 the copy's migration ledger holds 092 whole — its checksum ${MIG107_LAST_MD5:0:16}…, its _schema_checks row 5 of 5, its five objects as the pin's 092 makes them — applied at $(qf_kv "$o" at) UTC by the ledger's own record: $EXPECTED_VERSION adds no migration, and no boot applies 092 again" ;;
    "mig092=0 cks=- sc=missing objects=0/5 objsql=none table=0 at=-")
      cih_drop "$sub"; stop "NO-GO (MG-G1): the book's migration ledger has no 092 and the book none of its objects ($o), although $BASELINE_VERSION is live by its record, its manifest and its files (BR1): its code has not opened this book yet, and its runner applies 092 the first time it does. Open the plugin in uCRM once, then run this again. Nothing was changed. Send the log file" ;;'''

# ── 6 — QF-G2 (QD5) ──
G2_FIRST = "  # 5.18.107 (root docs/76 §T.3 item 3): 092 on the same trial."
T_G2 = r'''  # 5.18.107 (root docs/76 §T.3 item 3); 5.18.108 (root docs/77 §QF.15.3 QD5): 092 on the same trial. MG-G1 read it
  # present whole (it refuses every other reading), so the trial passes over it — none applied, no line logged, its one
  # accepted reading — and the copy's 092 still reads whole after it: its checksum, its row 5 of 5, its five objects as
  # the pin's 092 makes them on :memory:. 5.18.107's other pair, 092 applied by the trial where MG-G1 read it absent,
  # retired with that reading (QD4).
  v="$(qf_kv "$o" extra)"
  case "${MG_G1:-}|$v" in
    "present|$MIG107_LAST:none:none:-") ;;
    *) bad="$bad 092:${v:-unread}(MG-G1:${MG_G1:-not-read})" ;;
  esac'''
NEG_FIRST = "  # neg092 — 5.18.107 (root docs/76 §T.3 item 4): 092's negative control on a fourth copy"
T_NEG = "\n".join([
    "  # (092's own negative control on a fourth copy, 5.18.107's, retired: root docs/77 §QF.15.3 QD5. It proved that QF-G2",
    "  # would see a partial first apply of 092; under a live 5.18.107 MG-G1 accepts 092 whole alone, so none can follow.)"])
G2_OK_OLD = r'''092 $( [ "${MG_G1:-}" = "present" ] && echo "already in the copy's ledger, applied by an earlier deploy (MG-G1), no line logged" || echo "applied, ok, its own migration.log OK with its $MIG107_STMTS statements") and whole on the copy ($QF_G2_MG);'''
G2_OK_NEW = ("092 already in the copy's ledger since $BASELINE_VERSION's first boot (MG-G1), passed over, no line logged, and "
             "whole on the copy ($QF_G2_MG);")
G2_OK_NEG = " 092's negative control on a fourth copy ($QF_G2_NEG092) paired with MG-G1's $MG_G1;"

# ── 7 — the migration wordings of this family ──
OFM2_OLD = r'''*) note "OF-M2 migration.log holds ${v:-no readable} line for 091 (none: trimmed since 5.18.104's first boot applied 091 — the runner halves the log past 256 KiB and logs nothing for a migration already in its ledger; $EXPECTED_VERSION adds none) — OF-M1's _schema_checks row is the verdict" ;;'''
OFM2_NEW = r'''*) note "OF-M2 migration.log $( case "$v" in none) echo "holds no line for 091: trimmed since 5.18.104's first boot applied it — the runner halves the log past 256 KiB and logs nothing for a migration already in its ledger" ;; other) echo "holds a last line for 091 that reads neither OK: nor PARTIAL:" ;; *) echo "could not be read for its line for 091" ;; esac ); 091 is 5.18.104's, and $EXPECTED_VERSION adds no migration — OF-M1's _schema_checks row is the verdict" ;;'''
H98_OLD = "# ledger was not to move at all — db_judge; 5.18.107 allows exactly 092's row where MG-G1 read it absent, db_mig107.)\n"
H98_NEW = ("# ledger was not to move at all — db_judge; 5.18.107 allowed exactly 092's row where MG-G1 read it absent; 5.18.108\n"
           "# adds none, so the ledger must not move at all again — db_judge, root docs/77 §QF.15.3 QD5.)\n")

# ── 8 — R7 and RB (QD5) ──
DBM_FIRST = "# db_mig107 BEFORE-LEDGER NOW-LEDGER"
DBJ_HEAD_OLD = "db_judge() {   # db_judge ID BEFORE NOW WHEN strict|loose [same|applied|either]"
DBJ_HEAD_NEW = ('db_judge() {   # db_judge ID BEFORE NOW WHEN strict|loose — the ledger\'s last row the same (5.18.108 adds no '
                'migration: 092 last before and after, root docs/77 §QF.15.3 QD5; 5.18.107\'s sixth word and its "applied" '
                'rule retired); the')
DBJ_MG_FIRST = '  local mg="same"; [ "$bl" = "$nl" ] || mg="$(db_mig107 "$bl" "$nl")"'
DBJ_FAIL_FIRST = '  if [ "$mg" = "other" ]; then bad "$1 the migration ledger $('
DBJ_NEW = ('  local mg="same"; [ "$bl" = "$nl" ] || mg="other"\n' + r'''  if [ "$mg" = "other" ]; then bad "$1 the migration ledger CHANGED $4 ($bl → $nl; rows:last migration:checksum) — $( [ "$1" = "R7" ] && echo "$EXPECTED_VERSION adds no migration, and this run applies none" || echo "a rollback applies no migration and removes none ($BASELINE_VERSION's 089–092 stay, as they are)"). Send the log file"''')
DBJ_OK_OLD = r'''the migration ledger $( [ "$mg" = "applied" ] && echo "moved by exactly 092, applied at a boot ($bl → $nl; rows:last migration:checksum — MG-CA1 judges it by its _schema_checks row)" || echo "its last row the same ($nl; rows:last migration:checksum)"),'''
DBJ_OK_NEW = "the migration ledger its last row the same ($nl; rows:last migration:checksum),"
R7_FIRST = "# R7 — the database (5.18.95 to 5.18.107): 5.18.107 adds one migration, 092"
R7_LAST = "# rollback writes nothing, root docs/76 §T.7); 5.18.104 added 089–091, and its Cashbook reads write nothing to"
T_R7 = "\n".join([
    "# R7 — the database (5.18.95 to 5.18.108): 5.18.108 adds no migration — the ledger reads 092 last before and after, as",
    "# 5.18.107's first boot left it (30 Nov 13:44:13 UTC, root docs/07), in every mode (root docs/77 §QF.15.3 QD5; a",
    "# rollback writes nothing, root docs/77 §QF.15.4); 5.18.104 added 089–091, and its Cashbook reads write nothing to"])
R7_CALL_OLD = 'db_judge R7 "${DBS_A:-}" "$DBS_R" "since this run\'s stage A" strict "$('
R7_CALL_NEW = ('db_judge R7 "${DBS_A:-}" "$DBS_R" "since this run\'s stage A" strict   # 5.18.108 (root docs/77 §QF.15.3 QD5): '
               'the ledger the same, in every mode')
RB_OLD = 'DBS_RB="$(db_state)"; db_judge RB "${DBS_A:-}" "$DBS_RB" "across the rollback" strict "$(case'
RB_NEW = ('DBS_RB="$(db_state)"; db_judge RB "${DBS_A:-}" "$DBS_RB" "across the rollback" strict   # 5.18.108 (root docs/77 '
          '§QF.15.3 QD5): the same — a rollback to 5.18.107 applies no migration')

# ── 9 — A0 (QD3) ──
A0_FIRST = "# 5.18.107 (root docs/76 §T.3 item 1): the migrations among the delta are exactly MIG107_SUMS'"
A0_LAST = '[ -z "$MIG107_BAD" ] || stop'
T_A0 = "\n".join([
    "# 5.18.108 (root docs/77 §QF.15.3 QD3): the pin adds no migration and changes none, as 5.18.105 and 5.18.106 (root",
    "# docs/74 §H.4.6, docs/75 §L.2). 5.18.104's three, 089–091, and 5.18.107's 092 are what the live book must already",
    "# carry (QF-G1 reads 089–091 applied, MG-G1 092 whole); each is still the reviewed file at the pin, by its sha256 and",
    "# the md5 the runner records (MIG104_SUMS and MIG107_SUMS, read by the one loop below) — PREV_KEPT holds them by sha256",
    "# too — and, no migrations/ path being in the delta, the file 771a3c1 has. 5.18.107's added-migration rules (092 added,",
    "# its _schema_checks statement 089's, its INSERT next) retired with 092's first apply (QD5).",
    r'''[ "$N_MIG" = "0" ] || stop "the pin carries $N_MIG migration(s) ($(printf '%s\n' "$CHANGED" | grep "^$PLUGIN/migrations/" | sed "s#^$PLUGIN/migrations/##" | tr '\n' ' ')) — $EXPECTED_VERSION adds none (root docs/77 §QF.15.3 QD3): this script is for another build. Nothing was changed"'''])
A0_LOOP_OLD = 'done <<< "$MIG104_SUMS"\n'
A0_LOOP_NEW = r'''done <<< "$(printf '%s\n' "$MIG104_SUMS" "$MIG107_SUMS")"   # 5.18.108 (root docs/77 §QF.15.3 QD3): 089–091 and 092, one loop''' + "\n"
A0_COUNT_OLD = '[ "$MIG_SEEN" = "$MIG104_N" ] || MIG_BAD="$MIG_BAD count:$MIG_SEEN-read/$MIG104_N-expected"\n'
A0_COUNT_NEW = ('[ "$MIG_SEEN" = "$((MIG104_N + MIG107_N))" ] || MIG_BAD="$MIG_BAD count:$MIG_SEEN-read/$((MIG104_N + MIG107_N))'
                '-expected"\n')
A0_ECHO_OLD = r'''echo "  migrations      $MIG107_LAST added (the assistant-off list, applied at the first boot), its self-check 089's statement; 5.18.104's own, which the live book carries: $(printf '%s\n' "$MIG104_SUMS" | awk '{ sub(/^migrations\//, "", $3); printf "%s%s", (n++ ? ", " : ""), $3 }'); 088 (5.18.97's) and 087 (5.18.88's) stay as they are"''' + "\n"
A0_ECHO_NEW = r'''echo "  migrations      none added since $BASELINE_VERSION; 5.18.104's own and 5.18.107's 092, which the live book carries: $(printf '%s\n' "$MIG104_SUMS" "$MIG107_SUMS" | awk '{ sub(/^migrations\//, "", $3); printf "%s%s", (n++ ? ", " : ""), $3 }'); 088 (5.18.97's) and 087 (5.18.88's) stay as they are"''' + "\n"
A0_STOP_OLD = ('[ -z "$MIG_BAD" ] || stop "the pin\'s copies of 5.18.104\'s three migrations are not the reviewed files ($MIG_BAD) — '
               'this script is for another build. Nothing was changed"\n')
A0_STOP_NEW = ('[ -z "$MIG_BAD" ] || stop "the pin\'s copies of 5.18.104\'s three migrations and 5.18.107\'s 092 are not the '
               'reviewed files ($MIG_BAD) — this script is for another build. Nothing was changed"\n')

# ── 10 — the DEPLOY step's state lines (QD5, QD8); mg_after's call-site comment ──
ST_FIRST = ("  # 5.18.107 (root docs/76 §T.3 item 6): MG-G1's verdict for --after-only, which never takes it from its own stage "
            "A (that")
ST_LAST = "  printf 'MG_G1=%s\\nQF_COPY_UNIX=%s\\n'"
T_STATE = "\n".join([
    "  # 5.18.108 (root docs/77 §QF.15.3 QD8): the copy's start, kept in the state file for the late/same/before split only.",
    "  # MG-G1's verdict is no longer written (QD5): nothing after the copy keys on it — 5.18.107's MG-CA2 and one-row",
    "  # acceptance retired.",
    r'''  printf 'QF_COPY_UNIX=%s\n' "${QF_COPY_UNIX:-}" >> "$STATE"'''])
CALL_OLD = "# MG-CA1, MG-CA2 and NA-CA1 — 5.18.107 (root docs/76 §T.3 item 6): before R7"
CALL_NEW = "# MG-CA1 and NA-CA1 — 5.18.107 (root docs/76 §T.3 item 6), read once, no wait (root docs/77 §QF.15.3 QD6): before R7"

# the retired names and wordings (for partZ's Z5/Z18 and keepcheck108; no text this part writes holds any of them)
RETIRED_CODE = ("mgledger", "neg092", "QF_G2_NEG092", "MG_WAIT", "MG_CA1_R", "MG_CA2_R", "MG_CA2_SEEN", "db_mig107",
                "lk_mg_g1", "MIG107_STMTS", "MIG107_BAD", "MIG107_SEEN", "MIG107_SCB", "MIG107_SC2", "MIG107_NX")
GONE_TEXT = ("adds only 092", "adds exactly one migration")


def apply(doc, ctx):
    repo, plugin, base, pin, dev = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"], ctx["dev"]
    show = lambda c, f: git(repo, "show", f"{c}:{plugin}/{f}").decode()
    if (ctx["v_old"], ctx["v_new"]) != VERSIONS or base[:7] != BASE7:
        raise SystemExit(f"PART MG: the versions or the base are {ctx['v_old']}/{ctx['v_new']}/{base[:7]}, not "
                         f"{'/'.join(VERSIONS)}/{BASE7}")

    # ── the facts, from Git, before any edit ──
    d108 = set(ctx["added"]) | set(ctx["changed"])
    migs = sorted(f for f in d108 if f.startswith("migrations/"))
    if migs or git(repo, "diff", "--name-only", base, pin, "--", f"{plugin}/migrations").decode().strip():
        raise SystemExit(f"PART MG: 771a3c1 → the pin adds or changes a migration ({migs}): QD3 says 5.18.108 adds none")
    s_b, m_b = sha_at(repo, base, f"{plugin}/{MIG}"), md5_at(repo, base, f"{plugin}/{MIG}")
    s_p, m_p = sha_at(repo, pin, f"{plugin}/{MIG}"), md5_at(repo, pin, f"{plugin}/{MIG}")
    if (s_b, m_b) != (s_p, m_p) or not s_p.startswith(SUM092[0]) or not m_p.startswith(SUM092[1]):
        raise SystemExit("PART MG: 092 is not the same file at 771a3c1 and the pin, or not §T.3's (eb90f11e…, c51beb50…)")
    for s in (f"{s_p} {m_p}  {MIG}\nSUMS\n", f'MIG107_LAST="092_wa_no_ai.sql"; MIG107_LAST_MD5="{m_p}"\n',
              f'MIG107_LAST_PATH="{MIG}"; MIG107_SHA="{s_p}"   #', "MIG107_N=1\n", 'MIG107_SC="092_wa_no_ai.sql:5"\n',
              f'MIG107_OBJECTS="{" ".join(OBJECTS)}"\n', 'NA_SENTINEL_1="256000000001"; NA_SENTINEL_2="256000000002"\n'):
        if doc.t.count(s) != 1:
            raise SystemExit(f"PART MG: the source's 092 constant is not as Git has it: {s[:90]!r}")
    kept = _sums(doc, "PREV_KEPT_SHA256S")
    others = _sums(doc, "PIN_SHA256S") + _sums(doc, "PREV_CHANGED_SHA256S")
    if kept.count(f"{s_p}  {MIG}") != 1 or any(l.endswith("  " + MIG) for l in others):
        raise SystemExit("PART MG: 092 is not held by its sha256 in PREV_KEPT alone (partA; QD3: a carried file)")
    # 092's self-check, as the runner splits it: 7 statements, its one INSERT last, over the five objects the 'mg' mode,
    # MIG107_OBJECTS and MIG107_SC name
    stmts = split_statements(show(pin, MIG))
    ins = [s for s in stmts if s.startswith("INSERT INTO _schema_checks")]
    mins = re.search(r"SELECT '092_wa_no_ai\.sql', ([0-9]+), count\(\*\) FROM sqlite_master\s+WHERE name IN \(([^)]*)\)",
                     ins[0]) if len(ins) == 1 else None
    objects = re.findall(r"'([a-z_]+)'", mins.group(2)) if mins else []
    if len(stmts) != 7 or len(ins) != 1 or stmts[-1] != ins[0] or not mins or int(mins.group(1)) != 5 or objects != OBJECTS:
        raise SystemExit(f"PART MG: 092 is not 7 statements ending in its one self-check, 5 over the five objects: {objects}")
    h_mg, h_na = "    case 'mg':     // mg ROOT DB", "    case 'na':     // na ROOT DIR S1 S2"
    if doc.t.count(h_mg) != 1 or doc.t.count(h_na) != 1 or doc.t.index(h_mg) > doc.t.index(h_na):
        raise SystemExit("PART MG: QF_PHP's modes mg and na are not found once each, in order")
    mg_mode = doc.t[doc.t.index(h_mg):doc.t.index(h_na)]
    for s in ("$names = [" + ", ".join(f"'{o}'" for o in OBJECTS) + "];", "$f = '092_wa_no_ai.sql';",
              "foreach (MigrationRunner::splitStatements($sql) as $st) $m->exec($st);",
              "foreach (['StoreInterface', 'MigrationRunner'] as $l) require_once $root . '/lib/' . $l . '.php';"):
        if mg_mode.count(s) != 1:
            raise SystemExit(f"PART MG: QF_PHP's mode mg does not hold, once, {s[:80]!r}")
    # the runner: the same at 771a3c1 and the pin, and holding what the carried modes and QD6's note read
    mr = show(pin, RUNNER)
    if show(base, RUNNER) != mr:
        raise SystemExit("PART MG: lib/MigrationRunner.php differs between 771a3c1 and the pin")
    for needle in RUNNER_NEEDLES:
        if mr.count(needle) != 1:
            raise SystemExit(f"PART MG: the runner does not hold, once, what the carried readings read: {needle[:80]}")
    w = RUNNER_NEEDLES[3]
    if w[w.index('("') + 2:w.index(". Skipping.")].replace("{$filename}", "092_wa_no_ai.sql") != WARN:
        raise SystemExit("PART MG: QD6's note does not grep the runner's own WARNING line for 092")
    # NA-G1 and NA-CA1 read the list through these, as the pin's worker does
    na_req = "        foreach (['" + "', '".join(NA_LIBS) + "'] as $l) require_once $root . '/lib/' . $l . '.php';"
    if doc.t.count(na_req) != 1:
        raise SystemExit("PART MG: QF_PHP's mode na does not load NA_LIBS, once")
    for l in NA_LIBS + ["StoreInterface", "SqliteStore"]:
        f = f"lib/{l}.php"
        if f in d108 or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART MG: {f} changes in 5.18.108 — NA-G1's and NA-CA1's reading of the list would be another")
    wk = show(pin, "workers/AiReplyWorker.php")
    if wk.count("$this->noAiList()->listedId(") < 1 or "return new \\NoAiList($this->pdo, (array)$this->config," not in wk:
        raise SystemExit("PART MG: the pin's worker no longer reads the assistant-off list through NoAiList::listedId")
    # 092's apply time, as the record and the design have it (the comments below name it)
    for path, *needles in (RECORD, DESIGN):
        txt = git(dev, "show", f"HEAD:{path}").decode()
        for s in needles:
            if s not in txt:
                raise SystemExit(f"PART MG: root {path} does not say {s[:80]!r}")
    for t in (T_MIG107, MG_HEAD, T_R7):
        if APPLIED not in t:
            raise SystemExit("PART MG: a comment naming 092's apply time does not say the recorded one")

    # ── 1 — the constants (QD3, QD9) ──
    _block(doc, MIG107_FIRST, MIG107_LAST, 7, ("(MIG107_STMTS). It must apply at the first boot after the copy",
                                               "MG-G1 reads it before anything changes"), "the MIG107 constants' comment")
    doc.lines_between(MIG107_FIRST, MIG107_LAST, _w(T_MIG107, "the MIG107 comment"),
                      why="QD3, QD9: 092 a carried file, the MIG107_* names kept")
    doc.sub("MIG107_STMTS=7\n", "", why="QD5: MIG107_STMTS retires — only QF-G2's first-apply pair read it")
    doc.sub("   # R1's reading of the installed file, for MG-CA2's note\n",
            "   # the installed file's reading for MG-CA1's note on a checksum WARNING for 092 — not R1's: 092 is not in 5.18.108's delta (root docs/77 §QF.15.3 QD6)\n",
            why="QD6: MIG107_LAST_PATH and MIG107_SHA kept for the one note after the copy")

    # ── 2 — QF_PHP: mgledger and neg092 retire (QD5) ──
    doc.sub(PHP_HEAD_OLD, PHP_HEAD_NEW, why="QD5: QF_PHP's header no longer names mgledger among the live readers")
    doc.sub("['trial', 'neg', 'neg092'], true)) putenv(", "['trial', 'neg'], true)) putenv(",
            why="QD5: neg092 leaves the vault-none list")
    doc.sub(PUTENV_MG_OLD, PUTENV_MG_NEW, why="QD5: mgledger leaves the vault-none line; mg keeps its own name")
    doc.sub(MGLEDGER_OLD, "", why="QD5: QF_PHP mode mgledger (MG-CA1's 60-s wait on the live ledger) retires")
    ls = _block(doc, NEG_MODE, NOTES_MODE, 37, ("new MigrationRunner($p, $dir . '/n2', $dir . '/n2.log')",
                                                "$p->exec('DROP TABLE wa_no_ai');"), "QF_PHP mode neg092").split("\n")
    if ls[-2] != "" or ls[-3] != "        break;" or sum(l.startswith("    case '") for l in ls) != 2:
        raise SystemExit("PART MG: QF_PHP mode neg092 is not one mode ending in its break and a blank line before notes")
    doc.lines_between(NEG_MODE, NOTES_MODE, ls[-1], why="QD5: QF_PHP mode neg092 retires (K6's list follows)")
    doc.line(VARS_OLD, VARS_NEW, why="QD5–QD7: the first-apply variables retire (QF_G2_NEG092, the wait's, MG-CA1's and MG-CA2's)")

    # ── 3 — LK-CA2's and LK-RB1's _schema_checks rows: exact equality only (QD5) ──
    _block(doc, LKG1_FIRST, LKG1_LAST, 5, ("rollback) case",), "lk_mg_g1")
    doc.lines_between(LKG1_FIRST, LKG1_LAST, "", why="QD5: lk_mg_g1 retires")
    blk = _block(doc, LK_FIRST, LK_LAST, 8, ('elif [ "$(lk_mg_g1)" = "absent" ]', LK_IF), "lk_rows_judge's _schema_checks rows")
    if_line = [l for l in blk.split("\n") if l.startswith(LK_IF)]
    if len(if_line) != 1:
        raise SystemExit("PART MG: lk_rows_judge's exact-equality line is not found once")
    doc.lines_between(LK_FIRST, LK_LAST, _w(T_LK_HEAD, "lk_rows_judge") + "\n" + if_line[0] + "\n" + T_LK_ELSE,
                      why="QD5: lk_rows_judge accepts exact equality only (keepcheck's K4b follows)")

    # ── 4 — mg_after: MG-CA1 one reading, NA-CA1 carried, QD6's note, MG_SAY (QD5–QD7); MG-CA2 retires ──
    if doc.t.count(MG_OLD_HEAD) != 1 or doc.t.count(MG_END) != 1:
        raise SystemExit("PART MG: mg_after's head or its end (the line before qf_stage's comment) is not found once")
    i = doc.t.index(MG_OLD_HEAD)
    j = doc.t.index(MG_END) + len("\n}\n")
    if not i < j:
        raise SystemExit("PART MG: mg_after's end comes before its head")
    old = doc.t[i:j]
    if set(re.findall(r"^([a-z_0-9]+)\(\) \{", old, re.M)) != {"mg_after"}:
        raise SystemExit("PART MG: the slice holds a function other than mg_after")
    for s in ("qf_php mgledger", "MG_CA2_SEEN", "MG_SAY=log", "MG_WAIT="):
        if s not in old:
            raise SystemExit(f"PART MG: mg_after is not 5.18.107's: {s!r} not found in it")
    if old.count(NA0) != 1 or old.count(NA1) != 1:
        raise SystemExit("PART MG: mg_after's NA-CA1 block is not found once")
    k0, k1 = old.index(NA0), old.index(NA1) + len(NA1)
    na = old[k0:k1]
    if not k0 < k1 or not old[k1:].startswith("  fi\n") or na.count("NA_CA1_R=") != 2 or "ok2=1" not in na \
            or 'case "$NA_P1" in' not in na or 'v="$(qf_php na "$sub/code" "$sub" "$NA_SENTINEL_1" "$NA_SENTINEL_2")"' not in na:
        raise SystemExit("PART MG: mg_after's NA-CA1 block is not 5.18.107's")
    doc.sub(old, _w(MG_HEAD, "mg_after's head") + na + _w(MG_TAIL, "mg_after's tail"),
            why="QD5–QD7: MG-CA1 one fresh-copy reading, no wait; NA-CA1 carried; QD6's note; MG_SAY for probe 1's throw alone")

    # ── 5 — MG-G1: 092 present and whole alone (QD4) ──
    blk = _block(doc, MGG1_FIRST, "  esac", 14, ('    "mig092=0 "*) MG_G1=absent', "MG_G1=present", NOTWHOLE), "MG-G1")
    nw = [l for l in blk.split("\n") if l.startswith(NOTWHOLE)]
    if len(nw) != 1:
        raise SystemExit("PART MG: MG-G1's not-whole refusal is not found once")
    doc.lines_between(MGG1_FIRST, "  esac", _w(T_MGG1, "MG-G1") + "\n" + nw[0] + "\n  esac",
                      why="QD4: MG-G1 accepts 092 present and whole alone; absent is NO-GO, open the plugin once")

    # ── 6 — QF-G2: the present pair alone; neg092's run retires (QD5) ──
    _block(doc, G2_FIRST, "  esac", 9, ('"absent|$MIG107_LAST:ok:OK:$MIG107_STMTS"',), "QF-G2's 092 verdict")
    doc.lines_between(G2_FIRST, "  esac", _w(T_G2, "QF-G2's 092 verdict"), why="QD5: QF-G2's 092 verdict, the present pair alone")
    _block(doc, NEG_FIRST, "  esac", 13, ('sub="$(qf_copy g2x "$P3B_PIN")"', 'o="$(qf_php neg092 "$sub/code" "$sub")"'),
           "neg092's run")
    doc.lines_between(NEG_FIRST, "  esac", _w(T_NEG, "neg092 retired"), why="QD5: neg092's run and its pairing rule retire")
    doc.sub("its list readings or its negative controls did not read as reviewed",
            "its list readings or Part V's negative control did not read as reviewed", why="QD5: QF-G2's stop, one negative control")
    doc.sub(G2_OK_OLD, G2_OK_NEW, why="QD5: QF-G2's ok line, 092 passed over")
    doc.sub(G2_OK_NEG, "", why="QD5: QF-G2's ok line names no 092 negative control")

    # ── 7 — the migration wordings of this family (MAP partMG; taken from partT) ──
    doc.sub('— $EXPECTED_VERSION adds only 092 and removes none"; fi', '— $EXPECTED_VERSION adds no migration and removes none"; fi',
            why="QF-CA1's FAIL: 5.18.108 adds no migration")
    doc.sub("$EXPECTED_VERSION adds only 092, so no boot applies 090 and waiting changes nothing",
            "$EXPECTED_VERSION adds no migration, so no boot applies it and waiting changes nothing", why="VN-M1: no migration")
    doc.sub("$EXPECTED_VERSION adds only 092, so no boot applies 091 and waiting changes nothing",
            "$EXPECTED_VERSION adds no migration, so no boot applies it and waiting changes nothing", why="OF-M1: no migration")
    doc.sub(OFM2_OLD, OFM2_NEW, why="OF-M2: 'holds no line' (the 30 Nov record's 'holds none line'), no migration")
    doc.sub(H98_OLD, H98_NEW, why="the 5.18.98 R7 history comment: 5.18.108 adds none (QD5)")

    # ── 8 — R7 and RB: 'same' in every mode (QD5) ──
    doc.sub("(R7, RB) — 5.18.107 adds 092; a rollback writes nothing", "(R7, RB) — 5.18.108 adds no migration; a rollback writes nothing",
            why="QD5: the database header's migration clause (its rollback clause is partR's)")
    _block(doc, DBM_FIRST, "}", 10, ("db_mig107() {", "echo applied"), "db_mig107")
    doc.lines_between(DBM_FIRST, "}", "", why="QD5: db_mig107 retires")
    doc.line(DBJ_HEAD_OLD, DBJ_HEAD_NEW, why="QD5: db_judge's five arguments, 5.18.106's")
    doc.sub('  local b="$2" n="$3" bs ns bl nl want="${6:-same}"\n', '  local b="$2" n="$3" bs ns bl nl\n', why="QD5: no sixth word")
    _block(doc, DBJ_MG_FIRST, DBJ_FAIL_FIRST, 3, ('case "$want|$mg" in',), "db_judge's verdict")
    doc.lines_between(DBJ_MG_FIRST, DBJ_FAIL_FIRST, DBJ_NEW, why="QD5: db_judge judges 'same' alone, 5.18.106's texts with 089–092")
    doc.sub(DBJ_OK_OLD, DBJ_OK_NEW, why="QD5: db_judge's ok line, its last row the same")
    doc.sub("— $EXPECTED_VERSION adds exactly one migration, 092; what a live plugin writes",
            "— $EXPECTED_VERSION adds no migration; what a live plugin writes", why="QD5: db_judge's ok line, no migration")

    # ── 9 — A0: the pin adds no migration; 089–092 by sha256 and md5, one loop (QD3) ──
    _block(doc, A0_FIRST, A0_LAST, 22, ("MIG107_BAD", '[ "$N_MIG" = "$MIG107_N" ]', "MIG107_NX="), "A0's 5.18.107 migration block")
    doc.lines_between(A0_FIRST, A0_LAST, _w(T_A0, "A0"), why="QD3: A0, the pin adds no migration")
    doc.sub(A0_LOOP_OLD, A0_LOOP_NEW, why="QD3: 092 read by MIG104_SUMS' loop, at the pin by sha256 and md5")
    doc.sub(A0_COUNT_OLD, A0_COUNT_NEW, why="QD3: the loop counts the four carried files")
    doc.sub(A0_ECHO_OLD, A0_ECHO_NEW, why="QD3: A0's migrations line, none added")
    doc.sub(A0_STOP_OLD, A0_STOP_NEW, why="QD3: A0's refusal names 092")

    # ── 10 — the state lines (QD5, QD8); mg_after's call site; the R7 comment and calls (QD5) ──
    _block(doc, ST_FIRST, ST_LAST, 3, ("MG-CA1 dates 092's applied_at",), "the state lines MG_G1 and QF_COPY_UNIX")
    doc.lines_between(ST_FIRST, ST_LAST, _w(T_STATE, "the state lines"), why="QD5, QD8: MG_G1 no longer written, QF_COPY_UNIX kept")
    doc.line(CALL_OLD, CALL_NEW, why="QD6: mg_after's call-site comment (the call line itself is carried for Z13)")
    _block(doc, R7_FIRST, R7_LAST, 3, ("on a redeploy (MG-G1 read 092 present)",), "R7's comment")
    doc.lines_between(R7_FIRST, R7_LAST, _w(T_R7, "R7's comment"), why="QD5: R7's comment, no migration")
    doc.sub("the ledger must be the same (on a first deploy, 092's row added and\n# nothing else), the file the same size or larger — a live\n",
            "the ledger must be the same, the file the same size or larger — a live\n", why="QD5: R7's comment, the same")
    doc.line(R7_CALL_OLD, R7_CALL_NEW, why="QD5: R7 'same' in every mode")
    doc.sub('"since the deploy\'s stage A (its state file)" loose either\n', '"since the deploy\'s stage A (its state file)" loose\n',
            why="QD5: R7 against the state file, 'same'")
    doc.line(RB_OLD, RB_NEW, why="QD5: RB 'same' — a rollback to 5.18.107 applies no migration")

    # ── the result ──
    for s, n in (('[ "$N_MIG" = "0" ] || stop "the pin carries $N_MIG migration(s)', 1), (A0_LOOP_NEW, 1), (A0_ECHO_NEW, 1),
                 ("mg_after() {\n", 1), ('case "$NA_CA1_R|$NA_P1" in "bad|?"*) MG_SAY=na ;; esac', 1), ("MG_SAY=na", 1),
                 ('"present|$MIG107_LAST:none:none:-") ;;', 1), ("MG_G1=present", 1),
                 ('"mig092=0 cks=- sc=missing objects=0/5 objsql=none table=0 at=-")\n      cih_drop "$sub"; stop "NO-GO (MG-G1)', 1),
                 ("new MigrationRunner(", 3), ("printf 'QF_COPY_UNIX=%s\\n' \"${QF_COPY_UNIX:-}\" >> \"$STATE\"", 1),
                 ('\nmg_after "$(icode_build icode-mg "$EXPECTED_PLUGIN_COMMIT" 2>/dev/null || true)"   #', 1), (WARN, 1),
                 ('qf_php na "$sub/code" "$sub" "$NA_SENTINEL_1" "$NA_SENTINEL_2"', 2), ('qf_php mg "$sub/code" "$sub/plugin.sqlite3"', 3),
                 ('  o="$(qf_php trial "$sub/code" "$sub" "$MIG107_LAST")"', 1),
                 ("' extra=', $xf === '' ? '-' : $xf . ':' . $xs . ':' . $xw . ':' . $xn;", 1),
                 ('  local mg="same"; [ "$bl" = "$nl" ] || mg="other"\n', 1), (LK_IF, 1),
                 # VN-M1's and OF-M1's subs, and MG-CA1's own stop (written above)
                 ("$EXPECTED_VERSION adds no migration, so no boot applies it and waiting changes nothing", 3),
                 ("MIG107_N=1\n", 1), (APPLIED, 3)):
        doc.must(s, n, why="partMG's result")
    for s in ("DROP TABLE wa_no_ai", "CREATE TABLE wa_no_ai"):
        doc.mustnot(s, why="QD5: no mode re-shapes wa_no_ai any more (neg092 retired); 'na' alone writes it, on its throwaway copy")
    for s in ("mgledger", "MG_WAIT", "MG_CA2", "MG_CA1_R", "lk_mg_g1", "MIG107_STMTS", "MIG107_BAD", "MIG107_SEEN",
              "MIG107_SCB", "MIG107_SC2", "MIG107_NX", "QF_G2_NEG092", "case 'neg092'", "qf_php neg092", "'neg092'",
              "qf_copy g2x", "db_mig107() {", 'mg="$(db_mig107', "db_mig107.)", "sed -n 's/^MG_G1=//p'", "MG_G1=%s",
              "MG_G1=absent", "s/^QF_COPY_UNIX=//p", "adds only 092", "adds exactly one migration",
              "absent|$MIG107_LAST:ok:OK:", "either\\|applied", "loose either", 'want="${6:-same}"', "[same|applied|either]",
              "a first deploy: 092 applies at the first boot after the copy",
              "a redeploy after a rollback: no boot applies it again", "after a wait of 60 s", "for MG-CA2's note",
              "5.18.107 adds 092;", "(on a first deploy, 092's row added and",
              # R7's own (BR1's comment says the same of 5.18.107 and is partT's, which runs later)
              "(5.18.95 to 5.18.107): 5.18.107 adds one migration, 092",
              "holds ${v:-no readable} line for 091", "but one added, exactly ${MIG107_SC",
              "092's negative control on a fourth copy", "its list readings or its negative controls",
              "$MIG107_LAST added (the assistant-off list, applied at the first boot)",
              "the pin's migrations are not $EXPECTED_VERSION's one, 092", "5.18.107 allows exactly 092's row",
              "It must apply at the first boot after the copy", "applied only where 092 was absent at the rollback's stage A",
              "bf29cbd names none of them", "MG_SAY=unk", "MG_SAY=mg", "MG_SAY=dat", "MG_SAY=ctl", "MG_SAY=log",
              "NO BOOT HAD APPLIED 092", '"mig092=0 "*)', "for i in 1 2 3 4 5 6 7 8 9 10 11 12 13; do",
              "# ── 5.18.107 (root docs/76 §T.3 items 6 and 7): migration 092 after the copy"):
        doc.mustnot(s, why="a 5.18.107-only wording or first-apply path partMG replaced (QD3–QD7)")
    ctx["mg108"] = {"retired_code": RETIRED_CODE, "gone_text": GONE_TEXT, "mg_after_head": MG_HEAD.split("\n")[0],
                    "sha256_092": s_p, "md5_092": m_p}
