# Part MG — migration 093 (root docs/81 §R.6.3 RD5, RD6; §R.6.5 RD27, RD35): 5.18.107's first-apply machinery, retired by
# 5.18.108 (root docs/77 §QF.15.3 QD5), revived for 093 from scripts/deploy-5.18.107.sh's text and re-pointed; 092 stays a
# carried file, as 5.18.108 left it (MG-G1's 092 half, NA-G1, NA-CA1, QD6's 092 note — byte for byte where only names
# would change). Its anchors are 5.18.108's own text (§R.6.1: 5.18.108's edits are not re-run). Map:
# wip/derive-5.18.109/MAP.md (partMG and the RD5 revival map) and CRITIC.md (RD27, RD35; C10, C12).
#   1 the constants: 092's comment re-pointed; MIG109_* inserted after NA-G1's sentinels (sums, count, last, md5,
#     statements, self-check, objects, column, the installed path and sha256 — R1 reads 093, which is in the delta)
#   2 QF_PHP: three modes, mgledger (MG-CA1's wait on the live ledger), mg093 (093 on a copy against a :memory: build of
#     017 then 093 through the root's own runner, its column by pragma_table_info without cid, the ledger's last row and
#     any row after 093) and neg093 (093's negative control: a wa_price_hi of another shape, its indexes' CREATE swallowed
#     as "no such column", the count short, the CHECK unswallowed); the header and the vault lines name them
#   3 MG-G1: its 092 half kept (092 whole or NO-GO), and 093's: absent — the clean reading, 092 the ledger's last row, no
#     column, no object — a first deploy; present whole — a redeploy; anything else (a partial 093, a stray column, a row
#     after 093) NO-GO, nothing changed, naming the engineer's repair (RD35). MG_G1 is 093's verdict
#   4 QF-G2: the trial's EXTRA is 093 (absent → ok, OK with its statements; present → none); 092 must not be applied by
#     the trial and still reads whole; 093 read whole on the trial copy; neg093 on a fourth copy with S107's pairing rule
#   5 lk_mg_g1 (the deploy's MG_G1, the state file's in --after-only, the rollback's stage-A ledger in --rollback) and
#     lk_rows_judge's one-row acceptance (+093:6/6 where 093 read absent) — RD27
#   6 mg_after: MG-CA1's 60-s wait on the live ledger for 093; then one fresh copy read whatever the wait read (092 whole,
#     093 whole where the wait saw it, NA-CA1 byte for byte — a difference from a verbatim revival, MAP's flag: nothing
#     reads 093, RD6); QD6's 092 note; MG-CA2 for 093 (MG_CA2_SEEN in the deploy run, the trim-marker rule). RD35: every
#     093 failure goes through bad093 — MG093_FAIL, counted apart from FAIL — so that 093's checks failing alone give
#     "PASSED — 093 NOT WHOLE" (partH words it), never a rollback; no 093 text says "no AI reply" (RD6, RD35). MG_SAY=na
#     stays NA-CA1's probe 1 alone; MG093_SAY names 093's first failure for partH's lead
#   7 A0: 5.18.107's added-migration block, re-pointed to MIG109 (added, never modified, sha256, md5, the count, nothing
#     else under migrations/, its _schema_checks CREATE 089's byte for byte, its INSERT next); the carried loop over
#     MIG104_SUMS and MIG107_SUMS kept
#   8 db_mig109 and db_judge's sixth word; R7 strict same|applied by MG_G1 in the deploy run, either elsewhere, and loose
#     either against the deploy's record; RB either only where the rollback's stage-A ledger read 092 last (3767406's own
#     runner applies the 093 a rollback leaves on disk, RD27); R7's "applied" read as "same" — 093 not yet applied — is
#     bad093 (RD35), every other ledger change bad
#   9 the state file regains MG_G1; the call-site comment; the migration wordings ("adds only 093")
# Review 1 (21 Dec): scripts/repair-093.sh (2a59ae0) runs under 5.18.109 or 5.18.108 and repairs one shape alone, so
# MG-G1's and MG-CA1's refusals, and MG-CA2's PARTIAL FAIL, name it for that shape only (mg093_fix) and otherwise say
# that no tool of this release repairs the book (R1, S7); MG-CA2's PARTIAL line is judged only where MG-CA1 did not read
# 093 whole in the same run (S1, R2); MG093_BROKEN, set where a recorded 093 not whole is established, keys partH's
# closing line (C1, R7); the wait names its own ending, wait or unread (X2).
# Review 1's fix check (27 Dec; N2–N4, N6): MG-CA2's PARTIAL line, where MG-CA1 did not read 093 whole, is a FAIL that
# establishes a recorded 093 not whole (MG093_BROKEN) only where MG-CA1 read 093 not whole or the line can only be
# this run's boot's (a first deploy's own run: the repair refuses while a deploy runs); where MG-G1 read 093 whole at
# stage A it is history; in --after-only otherwise, MG-CA1 not having read 093, whether it is still not whole is NOT
# ESTABLISHED (a repair may have run since: MG093_SAY unread, no MG093_BROKEN). The deploy run records a PARTIAL line
# read instead of an OK line (MG_CA2_SEEN=partial), which --after-only names; the redeploy's "no OK line" note is keyed
# on the PARTIAL line as the deploy's is. The history note names another boot that ran 093 whole at the same time
# where an OK line stands beside it, a repair by hand only where none does, and never a repair in a first deploy's own
# run. MG-G1's 093 reading that did not answer is a NO-GO of its own, NOT ESTABLISHED.
import re, subprocess, textwrap
from d109lib import git, sha_at, md5_at

MIG = "migrations/093_price_hi_lead_ask.sql"
MIG092 = "migrations/092_wa_no_ai.sql"
MIG017 = "migrations/017_wa_conversation_store.sql"
SUM093 = ("0f5f6675a481bd81", "10e44115ee40fc28")   # §R.5's prefixes; the whole values are read off Git
OBJECTS = ["wa_price_hi", "idx_wph_anchor", "idx_wph_due", "idx_wph_conv", "wph_phone_erase_only"]
COLUMN = ("wa_conversations", "lead_ask_at")
VERSIONS = ("5.18.108", "5.18.109")                 # the live release (the rollback target) and the pin's (partA)
BASE7 = "3767406"
RUNNER = "lib/MigrationRunner.php"
RUNNER_NEEDLES = (
    "'INSERT OR IGNORE INTO _migrations (filename, checksum, duration_ms) VALUES (?, ?, ?)'",
    '$this->log("OK: {$filename} ({$stmtOk} stmts, {$durationMs}ms)");',
    '$this->log("PARTIAL: {$filename} — {$stmtOk} ok, " . count($stmtErrors) . " skipped: {$summary}");',
    '$this->log("WARNING: {$filename} has been modified after being applied (checksum mismatch). Skipping.");',
    "$files = glob($this->migrationsDir . '/*.sql');",
    "public static function splitStatements(string $sql): array",
    "if (isset($applied[$filename])) {",
    "continue; // Skip already-applied migrations",
    '"] --- earlier entries trimmed ---\\n" . $keep,',
)
NA_LIBS = ["bootstrap_data", "timezone", "UtcClock", "PluginConfig", "TenantProfile", "StaffJobsGate", "NoAiList"]
# the runtime files that may name 093's objects (RD6's premise: nothing a 5.18.109 runtime file runs reads them)
RD6_WORDS = ("wa_price_hi", "lead_ask_at")


def split_statements(sql):
    """lib/MigrationRunner.php's splitStatements, ported (stripComments first): the statements as the runner runs them.
    Carried from 5.18.107's and 5.18.108's partMG unchanged."""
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
    """One comment paragraph, rewrapped to lines of at most 120 characters with its own lead (the first line's "# ", "  # "
    or "# ── ", whose continuation lead is "#    "), no word broken; a trailing newline is kept. Asserted after."""
    end = "\n" if text.endswith("\n") else ""
    lines = text.rstrip("\n").split("\n")
    m = re.match(r"^(\s*# (?:── )?)", lines[0])
    if not m or any(not re.match(r"^\s*#", l) for l in lines):
        raise SystemExit(f"PART MG: {why}: not one comment paragraph")
    lead = m.group(1)
    sub = lead.replace("── ", "   ") if "── " in lead else lead
    words = " ".join(re.sub(r"^\s*#\s?(?:── )?\s*", "", l, count=1) if i == 0 else re.sub(r"^\s*#\s*", "", l, count=1)
                     for i, l in enumerate(lines)).split()
    out = textwrap.wrap(" ".join(words), width=120, initial_indent=lead, subsequent_indent=sub, break_long_words=False,
                        break_on_hyphens=False)
    for ln in out:
        if len(ln) > 120:
            raise SystemExit(f"PART MG: a comment line is longer than 120 characters ({why}): {ln[:80]!r}")
    return "\n".join(out) + end


def _sums(doc, name):
    head = name + "=\"$(cat <<'SUMS'\n"
    if doc.t.count(head) != 1:
        raise SystemExit(f"PART MG: {name} is not found once")
    return doc.t[doc.t.index(head) + len(head):].split("\nSUMS\n", 1)[0].split("\n")


def sc_create(text):
    """The _schema_checks CREATE as A0's awk reads it: from its first line to the first line ending ');'."""
    out, on = [], False
    for ln in text.split("\n"):
        if not on and ln.startswith("CREATE TABLE IF NOT EXISTS _schema_checks ("):
            on = True
        if on:
            out.append(ln)
            if ln.endswith(");"):
                break
    return "\n".join(out)


def sc_next(text):
    """The first non-empty line after that CREATE, as A0's awk reads it."""
    lines, on, done = text.split("\n"), False, False
    for ln in lines:
        if done and ln.strip():
            return ln
        if not on and ln.startswith("CREATE TABLE IF NOT EXISTS _schema_checks ("):
            on = True
        if on and not done and ln.endswith(");"):
            done = True
    return ""


# ── the texts this part writes ──
T_MIG107 = """# 5.18.107's one migration (root docs/76 §T.3), 092 — the assistant-off list, wa_no_ai — verifying itself (MIG107_SC,
# its key and expected count; MIG107_OBJECTS, the five names its INSERT counts). Since 5.18.108 (root docs/77 §QF.15.3
# QD3, QD9) a carried file, as MIG104_* are, under the same names — applied at 5.18.107's first boot (30 Nov 13:44:13 UTC,
# root docs/07), it is what the live book must already carry. The reviewed file byte for byte (sha256) and its checksum
# as the runner records it in _migrations (md5), from Git, the same at 3767406 and the pin: A0 reads it at the pin;
# MG-G1 refuses a book that does not hold it whole (QD4); QF-G2's trial passes over it; MG-CA1 and NA-CA1 read it after
# the copy (QD6). 5.18.109 adds 093 beside it (MIG109_*, below). A rollback leaves its table, rows and file as they are."""
T_MIG109 = """# 5.18.109 (root docs/81 §R.6.3 RD5): its one migration, 093 — Part H's record of a priced turn (wa_price_hi) and Part
# N's mark on a conversation (wa_conversations.lead_ask_at) — additive, read by nothing this release ships (RD6), added
# and never modified, and verifying itself: its _schema_checks statement is 089's byte for byte and its INSERT follows it
# (MIG109_SC, its key and expected count: the five objects MIG109_OBJECTS names and the column MIG109_COLUMN). The
# reviewed file byte for byte (sha256) and its checksum as the runner records it in _migrations (md5), from Git; its
# statements as the runner splits them (MIG109_STMTS). It applies at the first boot after the copy: MG-G1 reads it before
# anything changes, QF-G2 tries it on a copy with its negative control, MG-CA1 and MG-CA2 read it after, R7 and LK-CA2
# accept exactly its one row; a failure of these alone is "093 NOT WHOLE" (RD35: never a rollback — nothing reads it). A
# rollback leaves its table, column, row and file; 3767406's own runner applies it where it was absent (RD27)."""
MG_HEAD = """# ── 5.18.109 (root docs/81 §R.6.3 RD5, RD6; §R.6.5 RD27, RD35): migrations 092 and 093 after the copy — MG-CA1,
#    MG-CA2 and NA-CA1, stage R (the deploy run and --after-only), before R7. MG-G1's verdict is 093's: this run's stage A
#    in the deploy run; in --after-only the state file's MG_G1 line, written at the DEPLOY step — never --after-only's own
#    stage A, which sees 093 present after any deploy. A missing record never falls back to the redeploy readings: each
#    reading keyed on it is then NOT ESTABLISHED. MG-CA1 waits up to 60 s on the live ledger, read-only, for 093's row;
#    then reads one fresh copy through the installed code whatever the wait read: 092 whole (5.18.108's reading — the
#    worker reads 092), 093 whole where the wait saw it, NA-CA1 as in 5.18.107. 093's applied_at is dated against the
#    copy's start in a note, never judged. MG-CA2 judges 093's OK line in migration.log, and its PARTIAL line where MG-CA1 did not read 093 whole in this run: a FAIL where MG-CA1 read 093 not whole or the line can only be this run's boot's, history where MG-G1 read 093 whole at stage A, NOT ESTABLISHED in --after-only otherwise. Every 093 failure is
#    bad093's (MG093_FAIL, apart from FAIL): nothing this release ships reads 093, so none stops a reply, and none may send
#    the owner to a rollback — a failure of 093's checks alone is "PASSED — 093 NOT WHOLE" (partH). ──"""
MG_FN = r'''mg_after() {
  local inst="$1" mg o sub v at au="" cu seen="" wk="" ok1="" ok2="" ok3="" rp="" r1 r9 log l1 mk mkt okl pl wl w9 i
  # MG093_BROKEN: 1 where this run establishes a recorded 093 that is not whole — MG-CA1's not-whole reading or
  # MG-CA2's judged PARTIAL line — for the summary's closing line (partH; review C1, R7). rp: MG-CA1's reading has
  # the one shape scripts/repair-093.sh repairs (fix), another (other), or was not taken (empty) (review R1, S7)
  NA_P1=""; MG093_SAY=""; MG093_BROKEN=""   # set only by this run's NA-CA1 probe; 093's first failure, for the summary's lead (partH)
  cih_main || true   # the run's folder, made in this shell before the readings on copies below, which run in $( … ) (DS3-fix1)
  if [ "$MODE" = "after" ]; then mg="$(sed -n 's/^MG_G1=//p' "$STATE" 2>/dev/null | tail -n1)"; cu="$(sed -n 's/^QF_COPY_UNIX=//p' "$STATE" 2>/dev/null | tail -n1)"
  else mg="${MG_G1:-}"; cu="${QF_COPY_UNIX:-}"; fi
  case "$mg" in absent|present) ;; *) mg="" ;; esac
  # MG-CA1 (093) — a bounded wait (60 s) on the LIVE ledger, read-only, for 093's row
  for i in 1 2 3 4 5 6 7 8 9 10 11 12 13; do
    o="$(qf_php mgledger "$PDD_IN/plugin.sqlite3")"
    case "$o" in "mig093=1") seen=1; break ;; "mig093=0") wk="$i" ;; esac   # wk: the last reading at which the ledger answered without 093
    [ "$i" = "13" ] || sleep 5
  done
  r1="$( [ "$(sha256sum "$DEST/$MIG107_LAST_PATH" 2>/dev/null | cut -c1-64)" = "$MIG107_SHA" ] && echo ok || echo bad )"   # the installed 092 at the pin's sha256 — QD6's note's own reading, not R1's
  r9="$( [ "$(sha256sum "$DEST/$MIG109_LAST_PATH" 2>/dev/null | cut -c1-64)" = "$MIG109_SHA" ] && echo ok || echo bad )"   # the installed 093 at the pin's sha256 — R1's reading, read again for MG-CA2's note
  # the wait ends unseen either on the ledger read without 093 (absent) or on a ledger that did not read (unread) — only
  # the first says no boot has applied 093; the last reading decides, an earlier answer is said, never judged
  MG_WAIT=""; [ -n "$seen" ] || { [ "$o" = "mig093=0" ] && MG_WAIT=absent || MG_WAIT=unread; }
  MG_CA1_R=ok
  if [ -z "$seen" ]; then
    MG_CA1_R=bad   # MG093_SAY by the wait's own ending (review X2): absent says wait, a ledger that did not answer unread
    if [ "$MG_WAIT" = "absent" ]; then MG093_SAY="${MG093_SAY:-wait}"; bad093 "MG-CA1 093 is not in the live migration ledger after a wait of 60 s (its last reading: mig093=0): no boot has applied it since the copy. Nothing 5.18.109 ships reads 093, so no reply waits on it; the runner applies it at the next boot — --after-only reads it again"
    else MG093_SAY="${MG093_SAY:-unread}"; bad093 "MG-CA1 $( [ -n "$wk" ] && echo "the live migration ledger answered mig093=0 at reading $wk of 13 and did not answer after it" || echo "the live migration ledger could not be read in a wait of 60 s") (its last reading: ${o:-no answer}): whether a boot has applied 093 since the copy is NOT ESTABLISHED (nothing 5.18.109 ships reads 093)"; fi
  fi
  if [ -z "$inst" ] || ! sub="$(qf_copy mg "$inst")"; then
    MG_CA1_R=bad; bad "MG-CA1 a fresh copy to read 092 and 093 on could not be made — ${sub:-no installed code to read with}; MG-CA1 and NA-CA1 are not judged"
  else
    # MG-CA1 (092) — 092 on the fresh copy, through the installed code, read once: in the ledger with its checksum, its
    # _schema_checks row at its count, its five objects as the pin's 092 makes them on :memory: (as MG-G1 reads it)
    o="$(qf_php mg "$sub/code" "$sub/plugin.sqlite3")"
    case "$o" in
      "mig092=1 cks=${MIG107_LAST_MD5:0:16} sc=${MIG107_SC##*:}/${MIG107_SC##*:} objects=5/5 objsql=same table=1 at="*) ok1=1
        ok "MG-CA1 092 on a fresh copy after the copy, still whole: in the migration ledger with its checksum ${MIG107_LAST_MD5:0:16}…, its _schema_checks row ${MIG107_SC##*:} of ${MIG107_SC##*:}, its five objects as the pin's 092 makes them ($o)" ;;
      ""|"?"*) MG_CA1_R=bad; bad "MG-CA1 092 could not be read on a fresh copy after the copy (${o:-no answer}): whether its ledger row, checksum, _schema_checks row and objects are whole is NOT ESTABLISHED" ;;
      *) MG_CA1_R=bad; bad "MG-CA1 092 on a fresh copy after the copy is not whole ($o; the reviewed checksum ${MIG107_LAST_MD5:0:16}…, ${MIG107_SC##*:} of ${MIG107_SC##*:}, its five objects) — the deploy's stage A read it whole (MG-G1), and $EXPECTED_VERSION adds only 093, so no boot applies 092 and waiting changes nothing: the book's 092 changed since then, or this reading failed. Send the log file" ;;
    esac
    # MG-CA1 (093) — where the wait saw it: in the ledger with its checksum, its _schema_checks row 6 of 6, its five
    # objects and its column as the pin's 093 makes them on :memory: after 017, no row after it
    if [ -n "$seen" ]; then
      o="$(qf_php mg093 "$sub/code" "$sub/plugin.sqlite3")"
      case "$o" in
        "mig093=1 cks=${MIG109_LAST_MD5:0:16} sc=${MIG109_SC##*:}/${MIG109_SC##*:} objects=5/5 objsql=same col=1 colsql=same table=1 last=$MIG109_LAST after=0 at="*) ok3=1
          ok "MG-CA1 093 on a fresh copy after the copy: in the migration ledger with its checksum ${MIG109_LAST_MD5:0:16}…, its _schema_checks row ${MIG109_SC##*:} of ${MIG109_SC##*:}, its five objects and its column ${MIG109_COLUMN} as the pin's 093 makes them, no row after it ($o)" ;;
        ""|"?"*) MG_CA1_R=bad; MG093_SAY="${MG093_SAY:-unread}"; bad093 "MG-CA1 093 could not be read on a fresh copy after the copy (${o:-no answer}): whether its ledger row, checksum, _schema_checks row, objects and column are whole is NOT ESTABLISHED (nothing 5.18.109 ships reads 093)" ;;
        *) MG_CA1_R=bad; MG093_SAY="${MG093_SAY:-whole}"; MG093_BROKEN=1; mg093_fix "$o" && rp=fix || rp=other; bad093 "MG-CA1 093 on a fresh copy after the copy is not whole ($o; the reviewed checksum ${MIG109_LAST_MD5:0:16}…, ${MIG109_SC##*:} of ${MIG109_SC##*:}, its five objects and its column): the runner never re-runs a file it has recorded, and every later deploy refuses until it is whole — $( [ "$rp" = "fix" ] && echo "its repair is scripts/repair-093.sh (an engineer's step: send the log file first)" || echo "no tool of this release repairs this book: its ledger records 093 otherwise than the reviewed file, or a migration after it, or something of 093 stands in another shape — send the log file" ). Nothing 5.18.109 ships reads 093, so no reply is affected" ;;
      esac
      at="$(qf_kv "$o" at)"; au=""; case "$at" in [0-9][0-9][0-9][0-9]-*) au="$(date -u -d "${at/T/ }" +%s 2>/dev/null)" ;; esac
      case "$mg|$au|$cu" in
        absent\|[0-9]*\|[0-9]*) [ "$au" -lt "$cu" ] && note "MG-CA1 093 was applied before this copy began (${at} UTC, the copy's start $(utc_of "$cu")): a process ran the runner after stage A — A0 makes such a 093 harmless, and MG-G1 (absent at stage A) and R7 (applied) show it is this release's" ;;
        present\|*) note "MG-CA1 093 was applied by an earlier deploy, before this copy (${at:-?} UTC)" ;;
      esac
    fi
    # NA-CA1 — the same probes as NA-G1, through the installed NoAiList, on this copy
    v="$(qf_php na "$sub/code" "$sub" "$NA_SENTINEL_1" "$NA_SENTINEL_2")"; NA_P1="$(qf_kv "$v" p1)"   # probe 1, the worker's own read: none or listed is an answer, ?<class> a list that does not read
    case "$v" in
      "p1=none any="[01]" active="[0-9]*" scan=1 p2=listed,none p3=PDOException gate="*) NA_CA1_R=ok; ok2=1
        ok "NA-CA1 wa_no_ai reads the way the worker reads it, through the installed NoAiList on a fresh copy: a number nobody holds is not listed and nothing throws; the positive control lists a sentinel row on a throwaway copy, the second sentinel not; with the table renamed the read throws ($v)" ;;
      *) NA_CA1_R=bad   # review 3: the verdict says what probe 1, the worker's own read, answered
         case "$NA_P1" in
           none) bad "NA-CA1 wa_no_ai reads the way the worker reads it (probe 1: a number nobody holds is not listed), but the rest of NA-CA1 did not hold ($v): probe 1 alone does not pass it" ;;
           listed) bad "NA-CA1 wa_no_ai lists a number nobody can hold (probe 1, the worker's own read, returned a row for NA-CA1's first sentinel; $v): the list reads, but its rows are not what 092 and staff left" ;;
           "?"*) bad "NA-CA1 wa_no_ai does not read the way the worker reads it, through the installed NoAiList ($v): probe 1 threw" ;;
           *) bad "NA-CA1 the probes did not answer ($v): whether wa_no_ai reads the way the worker reads it is NOT ESTABLISHED" ;;
         esac ;;
    esac
    cih_drop "$sub"
  fi
  # 5.18.108 (root docs/77 §QF.15.3 QD6), carried: every copy rewrites the applied 092 with the same bytes, and a boot
  # reading it mid-write logs a checksum WARNING for it once and passes over it (root docs/76 §T.6, TD12). Named in one
  # note, and only where MG-CA1's 092 reading and NA-CA1 hold and the installed 092 reads the pin's sha256; not judged
  if [ -n "$ok1" ] && [ -n "$ok2" ] && [ "$r1" = "ok" ]; then
    wl="$(docker exec "$CONTAINER" sh -c 'grep -cF "WARNING: 092_wa_no_ai.sql has been modified after being applied (checksum mismatch)" "$1/migration.log" 2>/dev/null' _ "$PDD_IN" 2>/dev/null </dev/null)"
    case "$wl" in ''|0|*[!0-9]*) ;; *) note "MG-CA1 migration.log holds $wl checksum WARNING line(s) for 092 — the copy's own rewrite of the same bytes, which a boot read mid-write and passed over (root docs/76 §T.6, TD12; root docs/77 §QF.15.3 QD6): MG-CA1 (its checksum, ${MIG107_SC##*:} of ${MIG107_SC##*:}, its five objects) and NA-CA1 hold, and the installed $MIG107_LAST_PATH reads the pin's sha256 (read for this note: R1 judges only the files $EXPECTED_VERSION changes), so the WARNING was transient" ;; esac
  fi
  # MG-CA2 — migration.log: its OK line for 093 is judged, and its PARTIAL line where MG-CA1 did not read 093 whole in
  # this run (review S1, R2); its checksum WARNING never is a FAIL of MG-CA2's
  log="$(docker exec "$CONTAINER" sh -c 'grep -F "093_price_hi_lead_ask.sql" "$1/migration.log" 2>/dev/null; printf "\n--line1--\n"; head -n1 "$1/migration.log" 2>/dev/null' _ "$PDD_IN" 2>/dev/null </dev/null)"
  okl="$(sed -n '/--line1--/q;p' <<<"$log" | grep -c 'OK: 093_price_hi_lead_ask\.sql (')"; pl="$(sed -n '/--line1--/q;p' <<<"$log" | grep -c 'PARTIAL: 093_price_hi_lead_ask\.sql')"
  w9="$(sed -n '/--line1--/q;p' <<<"$log" | grep -c 'WARNING: 093_price_hi_lead_ask\.sql has been modified after being applied (checksum mismatch)')"
  l1="$(sed -n '/--line1--/{n;p;q}' <<<"$log")"; mk=""; mkt=""
  case "$l1" in "["*"] --- earlier entries trimmed ---") mk=1; mkt="$(date -u -d "$(sed -E 's/^\[([^]]*)\].*/\1/' <<<"$l1")" +%s 2>/dev/null)" ;; esac
  # the deploy run's reading, for --after-only: the OK line (1), a PARTIAL line instead (partial; review N3),
  # neither (0), or a wait that did not see 093 (nowait)
  if [ "$MODE" = "deploy" ]; then
    if [ -z "$seen" ]; then printf 'MG_CA2_SEEN=nowait\n' >> "$STATE"; elif [ "$okl" -gt 0 ]; then printf 'MG_CA2_SEEN=1\n' >> "$STATE"; elif [ "$pl" != "0" ]; then printf 'MG_CA2_SEEN=partial\n' >> "$STATE"; else printf 'MG_CA2_SEEN=0\n' >> "$STATE"; fi
  fi
  MG_CA2_R=ok
  # a PARTIAL line is judged — a FAIL, MG093_BROKEN — where MG-CA1 read 093 not whole in this run (rp), or where the
  # line can only be this run's boot's: a first deploy's own run (MG-G1 read 093 absent at stage A, and the repair
  # refuses while a deploy runs). Under MG-CA1's whole reading, or MG-G1's at stage A, it is history: the runner never
  # rewrites it and the engineer's repair writes no log, so it stays until halving drops it — RD35: a PARTIAL 093, its
  # repair, then --after-only PASSED (review S1, R2). In --after-only otherwise, MG-CA1 not having read 093, whether it
  # is still not whole is NOT ESTABLISHED: a repair may have run since (review N2). The history note names a repair by
  # hand only where no OK line stands beside the PARTIAL one, and never in a first deploy's own run (review N4)
  if [ "$pl" != "0" ] && [ -z "$ok3" ] && { [ -n "$rp" ] || [ "$MODE|$mg" = "deploy|absent" ]; }; then MG_CA2_R=bad; MG093_SAY="${MG093_SAY:-partial}"; MG093_BROKEN=1; bad093 "MG-CA2 migration.log holds a PARTIAL line for 093 ($pl): a statement of 093 was refused when a boot ran it — the runner never runs it again, and every later deploy refuses until it is whole; $( case "$rp" in fix) echo "its repair is scripts/repair-093.sh (an engineer's step: send the log file first)" ;; other) echo "no tool of this release repairs this book (MG-CA1 above) — send the log file" ;; *) echo "whether scripts/repair-093.sh repairs it is not established, MG-CA1 not having read 093 on a copy (above) — send the log file first" ;; esac ). Nothing 5.18.109 ships reads 093, so no reply is affected"
  elif [ "$pl" != "0" ] && [ -z "$ok3" ] && [ "$mg" != "present" ]; then MG_CA2_R=bad; MG093_SAY="${MG093_SAY:-unread}"; bad093 "MG-CA2 migration.log holds a PARTIAL line for 093 ($pl) from a boot that ran it in part, and MG-CA1 did not read 093 on a copy in this run (above): whether 093 is still not whole is NOT ESTABLISHED — a repair (scripts/repair-093.sh) may have run since the deploy. Nothing 5.18.109 ships reads 093, so no reply is affected — --after-only reads it again"
  elif [ "$pl" != "0" ]; then note "MG-CA2 migration.log holds a PARTIAL line for 093 ($pl) from a boot that ran it in part: the runner never rewrites the line, $( if [ -n "$ok3" ]; then echo "and MG-CA1 reads 093 whole now (its checksum ${MIG109_LAST_MD5:0:16}…, its _schema_checks row ${MIG109_SC##*:} of ${MIG109_SC##*:}, its five objects and its column, no row after it), so $( if [ "$okl" -gt 0 ]; then echo "another boot ran it whole at the same time (its OK line)"; elif [ "$MODE|$mg" = "deploy|absent" ]; then echo "how it was put whole is not established: no repair runs while a deploy runs, and no OK line stands beside it"; else echo "it was put whole since, by hand (scripts/repair-093.sh)"; fi)"; else echo "and MG-G1 read 093 whole at $( [ "$MODE" = "after" ] && echo "the deploy's" || echo "this run's") stage A — the runner never runs a recorded file again, so the line was written before then (MG-CA1 did not read 093 on a copy in this run, above)"; fi) — history, not judged"; fi
  if [ "$w9" != "0" ]; then
    if [ -n "$seen" ] && [ -n "$ok3" ] && [ "$r9" = "ok" ]; then
      note "MG-CA2 migration.log holds 093's checksum WARNING ($w9): a read met bytes other than those recorded — the tar straddle (root docs/76 §T.6, TD12): tar rewrites a 093 already recorded whole, and a boot read it meanwhile. MG-CA1 (checksum, ${MIG109_SC##*:} of ${MIG109_SC##*:}, objects, column) and R1 (the installed file at the pin's sha256) hold, so the WARNING was transient"
    else note "MG-CA2 migration.log holds 093's checksum WARNING ($w9) — not judged here: $( [ "$r9" = "ok" ] || echo "the installed migrations/$MIG109_LAST reads other than the pin's sha256; ")$( [ -n "$ok3" ] || echo "MG-CA1's 093 reading failed or was not taken; ")the FAIL is that reading's"; fi
  fi
  if [ "$okl" -gt 0 ]; then ok "MG-CA2 migration.log holds 093's OK line ($okl)$( [ "$pl" = "0" ] && echo " and no PARTIAL line for it")"
  elif [ -z "$mg" ]; then note "MG-CA2 NOT ESTABLISHED — THE STATE FILE HOLDS NO MG_G1 RECORD (an older state file): whether 093 was this deploy's to apply cannot be told, so its missing OK line is not judged"
  elif [ "$mg" = "present" ]; then note "MG-CA2 no OK line for 093 in migration.log — a redeploy: 093 was applied by an earlier deploy, the runner writes nothing for an applied file, and $( [ "$pl" != "0" ] && echo "the boot that ran it logged a PARTIAL line for it instead ($pl, above)" || echo "halving may have dropped the line since")"
  elif [ "$MODE" = "deploy" ]; then
    if [ -z "$seen" ]; then note "MG-CA2 NOT ESTABLISHED — $( [ "$MG_WAIT" = "absent" ] && echo "NO BOOT HAD APPLIED 093 WHEN THE LOG WAS READ" || echo "093 COULD NOT BE SEEN IN THE LEDGER WHEN THE LOG WAS READ: THE LEDGER DID NOT ANSWER AT THE END OF THE WAIT") (MG-CA1's wait; its FAIL stands)"
    elif [ "$pl" != "0" ]; then note "MG-CA2 no OK line for 093 in migration.log: the boot that ran it logged a PARTIAL line for it instead ($pl, above) — the runner writes one or the other for a file"
    else note "MG-CA2 NOT ESTABLISHED — NO OK LINE FOR 093 IN migration.log, THOUGH THE LEDGER HOLDS IT: minutes after the first boot, halving would need about 128 KiB logged after 093's line, so the cause is a log write that failed silently (@file_put_contents)"; fi
  else
    v="$(sed -n 's/^MG_CA2_SEEN=//p' "$STATE" 2>/dev/null | tail -n1)"
    case "$v" in
      0) if [ "$pl" != "0" ]; then note "MG-CA2 no OK line for 093, and stage R of the deploy read none either (MG_CA2_SEEN=0): the boot that ran it logged a PARTIAL line for it instead ($pl, above) — the runner writes one or the other for a file"
         else note "MG-CA2 NOT ESTABLISHED — NO OK LINE FOR 093, AND STAGE R OF THE DEPLOY READ NONE EITHER (MG_CA2_SEEN=0), AFTER ITS WAIT SAW 093 IN THE LEDGER: the runner writes the ledger row and the OK line microseconds apart, so neither halving nor a later trim explains it"; fi ;;
      1) note "MG-CA2 no OK line for 093 now — stage R of the deploy read it after the first boot (MG_CA2_SEEN=1), and it is gone since: $( [ -n "$mk" ] && echo "the log's first line is the runner's trim marker — 071_dpo_payments.sql's checksum WARNING is logged on every boot, so the runner halves the log within hours" || echo "the log's first line is no trim marker, so halving is not the cause: the log was rewritten or replaced some other way")" ;;
      partial) note "MG-CA2 no OK line for 093 — stage R of the deploy read a PARTIAL line for it instead (MG_CA2_SEEN=partial; the runner writes one or the other for a file)$( if [ "$pl" != "0" ]; then echo ", and migration.log still holds it ($pl, above)"; elif [ -n "$mk" ]; then echo ", and halving has dropped it since: the log's first line is the runner's trim marker — 071_dpo_payments.sql's checksum WARNING is logged on every boot, so the runner halves the log within hours"; else echo ", and it is gone since: the log's first line is no trim marker, so halving is not the cause — the log was rewritten or replaced some other way"; fi)" ;;
      nowait|"")
        if [ -n "$mk" ] && [ -n "$mkt" ] && [ -n "$au" ] && [ "$mkt" -ge "$au" ]; then
          note "MG-CA2 no OK line for 093 now — $( [ "$v" = "nowait" ] && echo "stage R's wait timed out (MG_CA2_SEEN=nowait), so its reading says nothing about the line;" || echo "the state file holds no MG_CA2_SEEN record;") the log's first line is a trim marker stamped (read as UTC) at or after 093's applied_at: 071_dpo_payments.sql's checksum WARNING is logged on every boot, and the runner halves the log within hours"
        else note "MG-CA2 NOT ESTABLISHED — NO OK LINE FOR 093, AND $( [ "$v" = "nowait" ] && echo "STAGE R'S WAIT TIMED OUT (MG_CA2_SEEN=nowait), SO ITS READING SAYS NOTHING ABOUT THE LINE" || echo "THE STATE FILE HOLDS NO MG_CA2_SEEN RECORD"); $( if [ -z "$seen" ]; then [ "$MG_WAIT" = "absent" ] && echo "093 IS STILL NOT IN THE LIVE LEDGER: THIS RUN'S WAIT TIMED OUT TOO (MG-CA1 ABOVE)" || echo "THE LIVE LEDGER DID NOT ANSWER AT THE END OF THIS RUN'S WAIT (MG-CA1 ABOVE)"; elif [ -z "$au" ]; then echo "093's applied_at could not be read, so no trim marker is weighed against it"; elif [ -n "$mk" ] && [ -z "$mkt" ]; then echo "the log's trim marker carries a stamp that could not be read"; elif [ -n "$mk" ]; then echo "the log's trim marker is stamped before 093's applied_at"; else echo "the log's first line is no trim marker"; fi)"; fi ;;
      *) note "MG-CA2 NOT ESTABLISHED — THE STATE FILE'S MG_CA2_SEEN RECORD CANNOT BE READ (${v})" ;;
    esac
  fi
  # the FAILED summary's lead (root docs/77 §QF.15.3 QD7, carried): one case alone — NA-CA1's probe 1, the worker's own
  # read of 092's list, threw: the list does not read, so no Uganda customer gets an AI reply. 093's failures never set
  # it (RD6, RD35): they are MG093_FAIL's; MG093_SAY names the first (wait, unread, whole, partial) and MG093_BROKEN
  # a recorded 093 not whole (review C1, R7), for partH
  MG_SAY=""
  case "$NA_CA1_R|$NA_P1" in "bad|?"*) MG_SAY=na ;; esac
}'''
MG093_FIX = r"""# mg093_fix READING — 5.18.109 (root docs/81 §R.6.5 RD35; review R1, S7): true where an mg093 reading has the one
# shape scripts/repair-093.sh repairs, its REPAIRABLE — 093 recorded once with the reviewed checksum as the ledger's
# last row, no row after it, nothing of it in another shape (objects none, part or same; its column none or same; its
# _schema_checks row missing or 6 of 6), and not whole. That script never changes the ledger and never alters what
# exists, so no tool of this release repairs another shape: MG-G1's and MG-CA1's refusals name it for this one alone.
mg093_fix() {
  case "$1" in "mig093=1 cks=${MIG109_LAST_MD5:0:16} sc="*" last=$MIG109_LAST after=0 at="*) ;; *) return 1 ;; esac
  case "$1" in *" objsql=differs "*|*" colsql=differs "*) return 1 ;; esac
  case "$1" in *" sc=${MIG109_SC##*:}/${MIG109_SC##*:} objects=5/5 objsql=same col=1 colsql=same "*) return 1 ;; esac
  case "$1" in *" sc=missing "*|*" sc=${MIG109_SC##*:}/${MIG109_SC##*:} "*) return 0 ;; esac
  return 1
}
"""
MG093_MODES = r"""    case 'mgledger': // mgledger DB — 5.18.109 (root docs/81 §R.6.3 RD5): MG-CA1's bounded wait — 093's row in the LIVE book's
                     // migration ledger, read-only, the ledger only (as OF-M1's 'ledger' reads 091's); 1 or 0
        $p = $ro($a[0]);
        echo 'mig093=', (int)$one($p, "SELECT COUNT(*) FROM _migrations WHERE filename = '093_price_hi_lead_ask.sql'");
        break;

    case 'mg093':  // mg093 ROOT DB — 5.18.109 (root docs/81 §R.6.3 RD5): migration 093 on DB, a copy, read-only (MG-G1 on QF-G1's
                   // copy, QF-G2's trial copy after its trial, MG-CA1's fresh copy after the copy): its ledger rows and
                   // checksum, its applied_at (UTC, as SQLite's datetime('now') wrote it), its _schema_checks row, its five
                   // objects against what ROOT's own 017 and 093 make through ROOT's MigrationRunner::splitStatements on an
                   // empty database in memory (017 first: 093's ALTER needs wa_conversations), by type, name, table and SQL
                   // text, and its column by PRAGMA table_info's name, type, notnull, default and pk (never cid: 018, 046
                   // and 049 add columns too); the ledger's last row and the rows after 093. Counts and codes only.
        [$root, $db] = [(string)($a[0] ?? ''), (string)($a[1] ?? '')];
        $p = $ro($db);
        $f = '093_price_hi_lead_ask.sql';
        $names = ['wa_price_hi', 'idx_wph_anchor', 'idx_wph_due', 'idx_wph_conv', 'wph_phone_erase_only'];
        $n = (int)$one($p, 'SELECT COUNT(*) FROM _migrations WHERE filename = ?', [$f]);
        $ck = $n > 0 ? substr((string)$one($p, 'SELECT checksum FROM _migrations WHERE filename = ? ORDER BY id DESC LIMIT 1', [$f]), 0, 16) : '-';
        $at = $n > 0 ? (string)$one($p, 'SELECT applied_at FROM _migrations WHERE filename = ? ORDER BY id DESC LIMIT 1', [$f]) : '';
        $last = (string)$one($p, 'SELECT filename FROM _migrations ORDER BY id DESC LIMIT 1');
        $after = (int)$one($p, 'SELECT COUNT(*) FROM _migrations WHERE filename > ?', [$f]);
        $r = $has($p, '_schema_checks') ? $p->query('SELECT expected, found FROM _schema_checks WHERE migration = ' . $p->quote($f))->fetch(PDO::FETCH_NUM) : false;
        $in = "('" . implode("','", $names) . "')";
        $got = [];
        foreach ($p->query('SELECT type, name, tbl_name, sql FROM sqlite_master WHERE name IN ' . $in)->fetchAll(PDO::FETCH_ASSOC) as $o) $got[(string)$o['type'] . ':' . (string)$o['name']] = $o;
        $col = function (PDO $q) { foreach ($q->query("SELECT name, type, \"notnull\", dflt_value, pk FROM pragma_table_info('wa_conversations') WHERE name = 'lead_ask_at'")->fetchAll(PDO::FETCH_ASSOC) as $c) return $c; return null; };
        $gc = $col($p);
        foreach (['StoreInterface', 'MigrationRunner'] as $l) require_once $root . '/lib/' . $l . '.php';
        $s17 = @file_get_contents(rtrim($root, '/') . '/migrations/017_wa_conversation_store.sql');
        $sql = @file_get_contents(rtrim($root, '/') . '/migrations/' . $f);
        if (!is_string($sql) || $sql === '' || !is_string($s17) || $s17 === '') { echo '?nofile'; exit(3); }
        $m = new PDO('sqlite::memory:', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
        foreach (MigrationRunner::splitStatements($s17) as $st) $m->exec($st);
        foreach (MigrationRunner::splitStatements($sql) as $st) $m->exec($st);
        $want = [];
        foreach ($m->query('SELECT type, name, tbl_name, sql FROM sqlite_master WHERE name IN ' . $in)->fetchAll(PDO::FETCH_ASSOC) as $o) $want[(string)$o['type'] . ':' . (string)$o['name']] = $o;
        $wc = $col($m);
        // objsql: none; same; part — every object present as 093 makes it, some absent (scripts/repair-093.sh's
        // REPAIRABLE: review R1, S7); differs — one present in another shape, or the reference not built whole
        $objs = $got === [] ? 'none' : (count($want) !== 5 ? 'differs' : ($got == $want ? 'same'
            : (array_intersect_key($want, $got) == $got ? 'part' : 'differs')));
        $cols = $gc === null ? 'none' : (($wc !== null && $gc == $wc) ? 'same' : 'differs');
        echo 'mig093=', $n, ' cks=', $ck, ' sc=', $r ? (int)$r[1] . '/' . (int)$r[0] : 'missing', ' objects=', count($got), '/5',
             ' objsql=', $objs, ' col=', $gc === null ? 0 : 1, ' colsql=', $cols, ' table=', $has($p, 'wa_price_hi') ? 1 : 0,
             ' last=', $last === '' ? '-' : $last, ' after=', $after, ' at=', $at === '' ? '-' : str_replace(' ', 'T', $at);
        break;

    case 'neg093': // neg093 ROOT DIR — 5.18.109 (root docs/81 §R.6.3 RD5): 093's negative control on a copy of its own (never
                   // Part V's g2n): the pin's files below 093 run into it (on a live 092 book, nothing); a redeploy's 093 taken
                   // off this throwaway copy first (DROP TABLE wa_price_hi, which removes its indexes and trigger, and 093's
                   // _schema_checks and _migrations rows: reset=1; the column stays, and its ALTER is swallowed as "duplicate
                   // column"); a wa_price_hi of another shape planted (none of the columns its indexes name, so their CREATE
                   // is swallowed as "no such column" and the count falls short); then 093 alone through the pin's runner — it
                   // must read partial, a PARTIAL line for 093 itself naming CHECK constraint failed (the match tied to 093's
                   // own entry), and no 093 row
        [$root, $dir] = $a;
        foreach (['StoreInterface', 'MigrationRunner'] as $l) require_once $root . '/lib/' . $l . '.php';
        $p = $rw($dir . '/plugin.sqlite3');
        @mkdir($dir . '/n1', 0700); @mkdir($dir . '/n2', 0700);
        foreach (glob($root . '/migrations/*.sql') ?: [] as $f) if (strcmp(basename($f), '093') < 0) copy($f, $dir . '/n1/' . basename($f));
        copy($root . '/migrations/093_price_hi_lead_ask.sql', $dir . '/n2/093_price_hi_lead_ask.sql');
        (new MigrationRunner($p, $dir . '/n1', $dir . '/n1.log'))->run();
        $reset = 0;
        if ($has($p, 'wa_price_hi')) {
            $p->exec('DROP TABLE wa_price_hi');
            if ($has($p, '_schema_checks')) $p->exec("DELETE FROM _schema_checks WHERE migration = '093_price_hi_lead_ask.sql'");
            $p->exec("DELETE FROM _migrations WHERE filename = '093_price_hi_lead_ask.sql'");
            $reset = 1;
        }
        $p->exec('CREATE TABLE wa_price_hi (id INTEGER PRIMARY KEY AUTOINCREMENT, phone TEXT)');
        $res = (new MigrationRunner($p, $dir . '/n2', $dir . '/n2.log'))->run();
        $log = (string)@file_get_contents($dir . '/n2.log');
        $pl = 0; $pc = 0;
        // per ENTRY, not per line (5.18.107's §T.16 S-2): the runner's PARTIAL entry quotes the failed statement, and 093's
        // self-check INSERT spans lines, so its error lands after the line naming 093; an entry runs from its stamp to the
        // next line that opens with one, and the match stays tied to 093's own entry
        foreach (preg_split('/\n(?=\[[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}\] )/', $log) ?: [] as $entry) {
            if (strpos($entry, 'PARTIAL: 093_price_hi_lead_ask.sql') === false) continue;
            $pl = 1; if (stripos($entry, 'CHECK constraint failed') !== false) $pc = 1;
        }
        $row = $has($p, '_schema_checks') ? (int)$one($p, "SELECT COUNT(*) FROM _schema_checks WHERE migration = '093_price_hi_lead_ask.sql'") : 0;
        echo 'reset=', $reset, ' status=', (string)($res[0]['status'] ?? '-'), ' partial=', $pl, ' check=', $pc, ' row=', $row;
        break;

"""


def apply(doc, ctx):
    repo, plugin, base, pin = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"]
    show = lambda c, f: git(repo, "show", f"{c}:{plugin}/{f}").decode()
    if (ctx["v_old"], ctx["v_new"]) != VERSIONS or base[:7] != BASE7:
        raise SystemExit(f"PART MG: the versions or the base are {ctx['v_old']}/{ctx['v_new']}/{base[:7]}, not "
                         f"{'/'.join(VERSIONS)}/{BASE7}")

    # ── the facts, from Git, before any edit ──
    d109 = set(ctx["added"]) | set(ctx["changed"])
    migs = sorted(f for f in d109 if f.startswith("migrations/"))
    if migs != [MIG] or MIG not in ctx["added"]:
        raise SystemExit(f"PART MG: 3767406 → the pin's migrations are {migs}, not exactly 093 added (RD5)")
    s9, m9 = sha_at(repo, pin, f"{plugin}/{MIG}"), md5_at(repo, pin, f"{plugin}/{MIG}")
    if not s9.startswith(SUM093[0]) or not m9.startswith(SUM093[1]):
        raise SystemExit(f"PART MG: 093 at the pin is not §R.5's ({s9[:16]}…, {m9[:16]}…)")
    if _sums(doc, "PIN_SHA256S").count(f"{s9}  {MIG}") != 1 \
            or any(l.endswith("  " + MIG) for l in _sums(doc, "PREV_KEPT_SHA256S") + _sums(doc, "PREV_CHANGED_SHA256S")):
        raise SystemExit("PART MG: 093 is not held by its sha256 in PIN_SHA256S alone (partA: an added file)")
    # 092: the same carried file at 3767406 and the pin, in PREV_KEPT alone, its constants as Git has them
    s2, m2 = sha_at(repo, pin, f"{plugin}/{MIG092}"), md5_at(repo, pin, f"{plugin}/{MIG092}")
    if (sha_at(repo, base, f"{plugin}/{MIG092}"), md5_at(repo, base, f"{plugin}/{MIG092}")) != (s2, m2):
        raise SystemExit("PART MG: 092 is not the same file at 3767406 and the pin")
    for s in (f"{s2} {m2}  {MIG092}\nSUMS\n", f'MIG107_LAST="092_wa_no_ai.sql"; MIG107_LAST_MD5="{m2}"\n',
              f'MIG107_LAST_PATH="{MIG092}"; MIG107_SHA="{s2}"   #', "MIG107_N=1\n", 'MIG107_SC="092_wa_no_ai.sql:5"\n',
              'NA_SENTINEL_1="256000000001"; NA_SENTINEL_2="256000000002"\n'):
        if doc.t.count(s) != 1:
            raise SystemExit(f"PART MG: the source's 092 constant is not as Git has it: {s[:90]!r}")
    if _sums(doc, "PREV_KEPT_SHA256S").count(f"{s2}  {MIG092}") != 1:
        raise SystemExit("PART MG: 092 is not held by its sha256 in PREV_KEPT (a carried file)")
    # 093 as the runner splits it: its statements, the INSERT last, its _schema_checks CREATE 089's byte for byte with the
    # INSERT right after it, and the INSERT's own expected count, five objects and one column
    t9 = show(pin, MIG)
    stmts = split_statements(t9)
    ins = [s for s in stmts if s.startswith("INSERT INTO _schema_checks")]
    mins = re.search(r"SELECT '093_price_hi_lead_ask\.sql', ([0-9]+),\s+\(SELECT count\(\*\) FROM sqlite_master\s+WHERE name IN "
                     r"\(([^)]*)\)\)\s+\+ \(SELECT count\(\*\) FROM pragma_table_info\('([a-z_]+)'\) WHERE name = '([a-z_]+)'\)$",
                     ins[0]) if len(ins) == 1 else None
    objects = re.findall(r"'([a-z_]+)'", mins.group(2)) if mins else []
    if len(ins) != 1 or stmts[-1] != ins[0] or not mins or int(mins.group(1)) != len(OBJECTS) + 1 or objects != OBJECTS \
            or (mins.group(3), mins.group(4)) != COLUMN:
        raise SystemExit(f"PART MG: 093 is not its one self-check last, {len(OBJECTS) + 1} over the five objects and the column: "
                         f"{objects}, {mins.groups()[2:] if mins else None}")
    n_stmts = len(stmts)
    alters = [s for s in stmts if s.upper().startswith("ALTER TABLE")]
    if n_stmts != 8 or alters != [f"ALTER TABLE {COLUMN[0]} ADD COLUMN {COLUMN[1]} TEXT"]:
        raise SystemExit(f"PART MG: 093 is {n_stmts} statements (cut 1: 8) or its one ALTER is not the column's: {alters}")
    sc89 = sc_create(show(pin, "migrations/089_quote_followups.sql"))
    if not sc89 or sc_create(t9) != sc89 or not sc_next(t9).startswith("INSERT INTO _schema_checks (migration, expected, found)"):
        raise SystemExit("PART MG: 093's _schema_checks statement is not 089's byte for byte, or its INSERT does not follow it")
    # 017 makes wa_conversations: the same file at 3767406 and the pin, outside the delta, CREATEs and its own INSERT only, so
    # it builds on an empty :memory: database before 093's ALTER
    if sha_at(repo, base, f"{plugin}/{MIG017}") != sha_at(repo, pin, f"{plugin}/{MIG017}") or MIG017 in d109:
        raise SystemExit("PART MG: 017 is not the same file at 3767406 and the pin, outside the delta")
    s17 = split_statements(show(pin, MIG017))
    if not any(re.match(r"CREATE TABLE IF NOT EXISTS wa_conversations\b", s) for s in s17) \
            or [s for s in s17 if not re.match(r"(CREATE (TABLE|UNIQUE INDEX|INDEX|TRIGGER) |INSERT (OR IGNORE )?INTO wa_reply_templates)", s)]:
        raise SystemExit("PART MG: 017 is not CREATEs and its own INSERT into wa_reply_templates, wa_conversations among them")
    # RD6's premise: no runtime file of the pin names 093's objects (migrations/, tests/ and SAFETY.md aside)
    for w in RD6_WORDS:
        r = subprocess.run(["git", "-C", repo, "grep", "-l", "-w", "-F", w, pin, "--", plugin,
                            f":(exclude){plugin}/migrations", f":(exclude){plugin}/tests", f":(exclude){plugin}/SAFETY.md"],
                           capture_output=True)
        if r.returncode != 1:
            raise SystemExit(f"PART MG: a runtime file of the pin names {w} (RD6 says nothing reads 093): {r.stdout.decode()[:200]}")
    # the engineer's repair, scripts/repair-093.sh at the development HEAD (review R1, S7): its WHOLE is the deploy's
    # mg093 whole, and it repairs one shape alone — 093 recorded once from the installed file as the ledger's last row,
    # nothing after it, nothing of it in another shape, something missing — so mg093_fix names it for that shape alone
    rpp = git(ctx["dev"], "show", "HEAD:scripts/repair-093.php").decode()
    rps = git(ctx["dev"], "show", "HEAD:scripts/repair-093.sh").decode()
    for s in ("if ($rows < 2)", "if ($ck === $ref['md5'])", "if ($last === MIG)", "if ($after === 0)", "if ($ledger > 0) {",
              "if ($rows === 0) return ['NOT_RUN', $lines];", "if ($other > 0) return ['UNREPAIRABLE', $lines];",
              "return [$missing === 0 ? 'WHOLE' : 'REPAIRABLE', $lines];", "if ($r === $ref['objs'][$n])",
              "elseif ($c === $ref['col'])", "elseif ((int)$sc[0] === 6 && (int)$sc[1] === 6)"):
        if rpp.count(s) != 1:
            raise SystemExit(f"PART MG: scripts/repair-093.php at HEAD does not hold, once, what mg093_fix mirrors: {s!r}")
    for s in ('case "$VER" in 5.18.109|5.18.108) ;;', "bash scripts/deploy-5.18.109.sh --check --redeploy",
              "It never changes the runner's ledger (_migrations)"):
        if s not in rps:
            raise SystemExit(f"PART MG: scripts/repair-093.sh at HEAD does not hold {s!r} (review R1, R3, S7)")
    # the runner: the same at 3767406 and the pin, holding what the modes and the notes read
    mr = show(pin, RUNNER)
    if show(base, RUNNER) != mr or RUNNER not in ctx["kept"]:
        raise SystemExit("PART MG: lib/MigrationRunner.php differs between 3767406 and the pin, or is not kept")
    for needle in RUNNER_NEEDLES:
        if mr.count(needle) != 1:
            raise SystemExit(f"PART MG: the runner does not hold, once, what the readings read: {needle[:80]}")
    # NA-G1 and NA-CA1 read 092's list through these, as the pin's worker does
    na_req = "        foreach (['" + "', '".join(NA_LIBS) + "'] as $l) require_once $root . '/lib/' . $l . '.php';"
    if doc.t.count(na_req) != 1:
        raise SystemExit("PART MG: QF_PHP's mode na does not load NA_LIBS, once")
    for l in NA_LIBS + ["StoreInterface", "SqliteStore"]:
        f = f"lib/{l}.php"
        if f in d109 or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART MG: {f} changes in 5.18.109 — NA-G1's and NA-CA1's reading of the list would be another")
    wk = show(pin, "workers/AiReplyWorker.php")
    if wk.count("$this->noAiList()->listedId(") < 1 or "return new \\NoAiList($this->pdo, (array)$this->config," not in wk:
        raise SystemExit("PART MG: the pin's worker no longer reads the assistant-off list through NoAiList::listedId")
    ctx["mig109"] = {"sha": s9, "md5": m9, "stmts": n_stmts, "objects": OBJECTS, "column": ".".join(COLUMN)}

    # ── 1 — the constants ──
    doc.lines_between("# 5.18.107's one migration (root docs/76 §T.3), 092 — the assistant-off list, wa_no_ai — verifying itself (MIG107_SC,",
                      "# the copy (QD6); R7 and RB read the ledger the same (QD5). A rollback leaves its table, rows and file as they are.",
                      _w(T_MIG107, "the MIG107 comment"), why="the MIG107 constants' comment")
    doc.sub("# the installed file's reading for MG-CA1's note on a checksum WARNING for 092 — not R1's: 092 is not in 5.18.108's delta (root docs/77 §QF.15.3 QD6)",
            "# the installed file's reading for MG-CA1's note on a checksum WARNING for 092 — not R1's: 092 is not in 5.18.109's delta either (root docs/81 §R.6.3 RD5)",
            why="MIG107_LAST_PATH's comment")
    mig109 = (_w(T_MIG109, "the MIG109 comment") + "\n"
              "MIG109_SUMS=\"$(cat <<'SUMS'\n" f"{s9} {m9}  {MIG}\n" "SUMS\n)\"\n"
              "MIG109_N=1\n"
              f'MIG109_LAST="093_price_hi_lead_ask.sql"; MIG109_LAST_MD5="{m9}"\n'
              f"MIG109_STMTS={n_stmts}\n"
              f'MIG109_SC="093_price_hi_lead_ask.sql:{len(OBJECTS) + 1}"\n'
              f'MIG109_LAST_PATH="{MIG}"; MIG109_SHA="{s9}"   # R1\'s reading of the installed file (093 is in the delta), read again for MG-CA2\'s note\n'
              f'MIG109_OBJECTS="{" ".join(OBJECTS)}"\n'
              f'MIG109_COLUMN="{".".join(COLUMN)}"\n')
    doc.insert_after('NA_SENTINEL_1="256000000001"; NA_SENTINEL_2="256000000002"\n', mig109, why="the MIG109 constants")

    # ── 2 — QF_PHP: the header, the vault lines, three modes ──
    doc.sub("// container. Every mode but \"lk\", \"base\", \"rbn\" and (at the baseline) \"lkrows\" reads only a COPY in a folder of this\n"
            "// run's;",
            "// container. Every mode but \"lk\", \"base\", \"rbn\", \"mgledger\" and (at the baseline) \"lkrows\" reads only a COPY in a\n"
            "// folder of this run's;", why="QF_PHP's header names mgledger")
    doc.subs([
        ("if (in_array($mode, ['trial', 'neg'], true)) putenv('DN_VAULT_FILE=' . rtrim((string)($a[1] ?? ''), '/') . '/qf-' . $mode . '-vault-none.json');\n",
         "if (in_array($mode, ['trial', 'neg', 'neg093'], true)) putenv('DN_VAULT_FILE=' . rtrim((string)($a[1] ?? ''), '/') . '/qf-' . $mode . '-vault-none.json');\n"),
        ("if ($mode === 'mg') putenv('DN_VAULT_FILE=' . dirname((string)($a[1] ?? '')) . '/qf-mg-vault-none.json');\n",
         "if (in_array($mode, ['mg', 'mg093', 'mgledger'], true)) putenv('DN_VAULT_FILE=' . dirname((string)($a[$mode === 'mgledger' ? 0 : 1] ?? '')) . '/qf-' . $mode . '-vault-none.json');\n"),
    ], why="QF_PHP's vault lines")
    h_mg, h_na, h_notes = "    case 'mg':     // mg ROOT DB", "    case 'na':     // na ROOT DIR S1 S2", "    case 'notes':  // notes ROOT DIR"
    for h in (h_mg, h_na, h_notes):
        if doc.t.count(h) != 1:
            raise SystemExit(f"PART MG: QF_PHP's mode {h.strip()[:20]} is not found once")
    if not doc.t.index(h_mg) < doc.t.index(h_na) < doc.t.index(h_notes):
        raise SystemExit("PART MG: QF_PHP's modes mg, na and notes are not in that order")
    doc.insert_before(h_notes, MG093_MODES, why="QF_PHP: mgledger, mg093 and neg093")
    for m in ("mgledger", "mg093", "neg093"):
        if len(re.findall(rf"(?m)^    case '{m}':", doc.t)) != 1:
            raise SystemExit(f"PART MG: QF_PHP's mode {m} is not written once")

    # ── 3 — the variables reset at each stage ──
    doc.sub('MG_G1=""; MG_G1_LINE=""; QF_G2_MG=""; NA_G1=""; MG_SAY=""; NA_P1=""; NA_CA1_R=""   # 5.18.107 (root docs/76 §T.3); 5.18.108 (root docs/77 §QF.15.3 QD5–QD7): its first-apply variables retired',
            'MG_G1=""; MG_G1_LINE=""; MG_G1_092=""; QF_G2_MG=""; QF_G2_MG93=""; QF_G2_NEG093=""; NA_G1=""; MG_SAY=""; MG093_SAY=""; MG093_BROKEN=""; MG_WAIT=""; NA_P1=""; MG_CA1_R=""; NA_CA1_R=""; MG_CA2_R=""   # 5.18.107 (root docs/76 §T.3); 5.18.109 (root docs/81 §R.6.3 RD5): 093\'s first-apply variables, revived',
            why="the stage variables")

    # ── 4 — RD35: 093's own failure counter, beside FAIL ──
    doc.sub("PASS=0; FAIL=0; NOTE=0; NOT_YET=0\n",
            "PASS=0; FAIL=0; NOTE=0; NOT_YET=0; MG093_FAIL=0\n", why="MG093_FAIL")
    doc.insert_after("bad()  { FAIL=$((FAIL+1)); printf '  FAIL  %s\\n' \"$*\"; }\n",
                     "bad093() { MG093_FAIL=$((MG093_FAIL+1)); printf '  FAIL  %s\\n' \"$*\"; }   # 5.18.109 (root docs/81 §R.6.5 RD35): a failure of 093's checks — counted apart from FAIL, so that 093's alone give \"PASSED — 093 NOT WHOLE\", never a rollback: nothing 5.18.109 ships reads 093\n",
                     why="bad093")
    b93 = [l for l in doc.t.split("\n") if l.startswith("bad093() { MG093_FAIL=")]
    if len(b93) != 1:
        raise SystemExit("PART MG: bad093 is not defined once")
    doc.insert_after(b93[0] + "\n", MG093_FIX, why="mg093_fix: the one shape scripts/repair-093.sh repairs (review R1, S7)")

    # ── 5 — lk_mg_g1 and lk_rows_judge's one-row acceptance (RD27) ──
    doc.insert_before("# lk_rows_judge CODE BEFORE AFTER WHEN — two lkrows readings: no table's rows fell (quote_followup_state over its rows NOT\n",
        _w("# lk_mg_g1 — MG-G1's verdict on 093 as lk_rows_judge reads it: this run's (the deploy run), the state file's MG_G1 line\n"
           "# in --after-only, or in --rollback, which runs no MG-G1, its own stage-A ledger (DBS_A) as R7 reads it — absent where the\n"
           "# last row is 092 (MIG107_LAST), present where it is 093 (MIG109_LAST); empty when none is known (root docs/81 §R.6.5\n"
           "# RD27: LK-CA2, LK-RB1 and R7 accept 093 applied across the copy, or across a rollback, on the same condition)\n", "lk_mg_g1")
        + "lk_mg_g1() { case \"$MODE\" in after) sed -n 's/^MG_G1=//p' \"$STATE\" 2>/dev/null | tail -n1 ;; rollback) case \"${DBS_A:-}\" in *\" ledger=\"*\":$MIG107_LAST:\"*) printf absent ;; *\" ledger=\"*\":$MIG109_LAST:\"*) printf present ;; esac ;; *) printf '%s' \"${MG_G1:-}\" ;; esac; }\n",
        why="lk_mg_g1")
    doc.sub("# on run and claim). LK-CA2 across the copy; LK-RB1's rows across a rollback (RB108).\n",
            "# on run and claim). LK-CA2 across the copy; LK-RB1's rows across a rollback (RB109).\n", why="lk_rows_judge's comment")
    old_sc = ("  # 5.18.108 (root docs/77 §QF.15.3 QD5): exact equality is the only acceptance, as before 5.18.107 — 5.18.108's first\n"
              "  # boot applies no migration and a rollback to 5.18.107 applies none, so no self-check adds a row (5.18.107's one-row\n"
              "  # acceptance for 092's first apply retired)\n"
              "  local scb sca\n"
              "  scb=\"$(qf_kv \"$b0\" sc)\"; sca=\"$(qf_kv \"$a0\" sc)\"\n"
              "  if [ \"$sca\" = \"$scb\" ]; then ok \"$c every _schema_checks row unchanged $w ($(printf '%s' \"$sca\" | tr ',' '\\n' | grep -c .) rows)\"\n"
              "  else bad \"$c a _schema_checks row changed $w ($(printf '%s' \"$scb\" | tr ',' ' ') → $(printf '%s' \"$sca\" | tr ',' ' ')) — none may be added or changed: neither $EXPECTED_VERSION's first boot nor a rollback to $BASELINE_VERSION applies a migration\"; fi\n")
    new_sc = ("  # 5.18.109 (root docs/81 §R.6.3 RD5, §R.6.5 RD27): exact, or after = before plus exactly 093_price_hi_lead_ask.sql:6/6\n"
              "  # where MG-G1 (or the rollback's stage-A ledger) read 093 absent — 093's self-check adds its row at the first boot after\n"
              "  # the copy, or at 3767406's next boot after a rollback that left its file on disk, after the baseline is taken\n"
              "  local scb sca scx\n"
              "  scb=\"$(qf_kv \"$b0\" sc)\"; sca=\"$(qf_kv \"$a0\" sc)\"\n"
              "  scx=\"$(printf '%s\\n' \"$scb\" \"${MIG109_SC%%:*}:${MIG109_SC##*:}/${MIG109_SC##*:}\" | tr ',' '\\n' | grep -v '^-*$' | sort | paste -sd, -)\"\n"
              "  if [ \"$sca\" = \"$scb\" ]; then ok \"$c every _schema_checks row unchanged $w ($(printf '%s' \"$sca\" | tr ',' '\\n' | grep -c .) rows)\"\n"
              "  elif [ \"$(lk_mg_g1)\" = \"absent\" ] && [ \"$(printf '%s' \"$sca\" | tr ',' '\\n' | sort | paste -sd, -)\" = \"$scx\" ]; then ok \"$c every _schema_checks row unchanged $w but one added, exactly ${MIG109_SC%%:*}:${MIG109_SC##*:}/${MIG109_SC##*:} — 093's self-check at the first boot ($( [ \"$MODE\" = \"rollback\" ] && echo \"this rollback's stage-A ledger\" || echo \"MG-G1\") read 093 absent)\"\n"
              "  else bad \"$c a _schema_checks row changed $w ($(printf '%s' \"$scb\" | tr ',' ' ') → $(printf '%s' \"$sca\" | tr ',' ' '))$( [ \"$(lk_mg_g1)\" = \"absent\" ] && echo \" — only ${MIG109_SC%%:*}:${MIG109_SC##*:}/${MIG109_SC##*:} may be added, 093's self-check at the first boot\" || echo \" — none may be added or changed: 093 was already in the ledger\")\"; fi\n")
    doc.sub(old_sc, new_sc, why="lk_rows_judge: 093's one row")

    # ── 6 — mg_after (RD5, RD6, RD35) ──
    doc.lines_between("# ── 5.18.108 (root docs/77 §QF.15.3 QD5–QD7): migration 092 after the copy — MG-CA1 and NA-CA1, stage R (the deploy",
                      "#    live ledger, its dated applied_at note and MG-CA2 retired (QD5). ──", _w(MG_HEAD, "mg_after's head"),
                      why="mg_after's head")
    i = doc.t.index("mg_after() {\n")
    j = doc.t.index("\n}\n", i) + 3   # just after its closing "}\n"
    body = doc.t[i:j]
    for s in ('  case "$NA_CA1_R|$NA_P1" in "bad|?"*) MG_SAY=na ;; esac\n', "MG-CA1 a fresh copy to read 092 on could not be made",
              "$EXPECTED_VERSION adds no migration, so no boot applies it and waiting changes nothing: the book's 092 changed"):
        if body.count(s) != 1:
            raise SystemExit(f"PART MG: mg_after is not 5.18.108's one function: {s[:60]!r}")
    doc.t = doc.t[:i] + MG_FN + "\n" + doc.t[j:]
    doc.log.append(("mg_after rebuilt", 1))
    doc.must(MG_FN + "\n# qf_stage — ", 1, why="mg_after is followed by qf_stage's comment")
    doc.sub("# MG-CA1 and NA-CA1 — 5.18.107 (root docs/76 §T.3 item 6), read once, no wait (root docs/77 §QF.15.3 QD6): before R7\n",
            "# MG-CA1, MG-CA2 and NA-CA1 — 5.18.107 (root docs/76 §T.3 items 6 and 7), revived for 093 (root docs/81 §R.6.3 RD5): before\n"
            "# R7, which reads the ledger after their wait\n", why="the call-site comment")
    doc.must('mg_after "$(icode_build icode-mg "$EXPECTED_PLUGIN_COMMIT" 2>/dev/null || true)"', 1, why="the call line, carried for Z13")

    # ── 7 — MG-G1: its 092 half kept, 093's added ──
    doc.lines_between("  # MG-G1 — 5.18.107 (root docs/76 §T.3 item 2); 5.18.108 (root docs/77 §QF.15.3 QD4): 092 on this copy, through the",
                      "  # this script's (root docs/76 §T.10, known limits). MG_G1 holds present, for QF-G2 alone.",
        _w("  # MG-G1 — 5.18.107 (root docs/76 §T.3 item 2); 5.18.108 (root docs/77 §QF.15.3 QD4): 092 on this copy, through the\n"
           "  # pin's code, present whole — its checksum, its _schema_checks row 5 of 5, its five objects as the pin's 092 makes\n"
           "  # them — as 5.18.107's first boot applied it. Nothing else is accepted, and a refusal changes nothing. Absent from the\n"
           "  # ledger with none of its objects, under a live 5.18.108, is a fault and never a first deploy: the live runner\n"
           "  # applies 092 the first time its code opens this book, so the plugin is opened once and this run again (QF-G1's 088\n"
           "  # refusal is the precedent). Any other reading is a 092 the runner recorded partial, or with other bytes, which it\n"
           "  # never re-runs — where its table was not made the list stays unreadable and no Uganda customer gets an AI reply\n"
           "  # (§X.5); where it was, what it skipped is missing for good — and a deploy over it repairs neither. Its repair is not\n"
           "  # this script's (root docs/76 §T.10, known limits). MG_G1 is 093's verdict, below.", "MG-G1's 092 comment"),
        why="MG-G1's 092 comment")
    doc.sub('  o="$(qf_php mg "$sub/code" "$sub/plugin.sqlite3")"; MG_G1_LINE="$o"\n',
            '  o="$(qf_php mg "$sub/code" "$sub/plugin.sqlite3")"; MG_G1_092="$o"\n', why="MG-G1's 092 reading keeps its own line")
    doc.sub('    "mig092=1 cks=${MIG107_LAST_MD5:0:16} sc=5/5 objects=5/5 objsql=same table=1 at="*) MG_G1=present\n'
            '      ok "MG-G1 the copy\'s migration ledger holds 092 whole — its checksum ${MIG107_LAST_MD5:0:16}…, its _schema_checks row 5 of 5, its five objects as the pin\'s 092 makes them — applied at $(qf_kv "$o" at) UTC by the ledger\'s own record: $EXPECTED_VERSION adds no migration, and no boot applies 092 again" ;;\n',
            '    "mig092=1 cks=${MIG107_LAST_MD5:0:16} sc=5/5 objects=5/5 objsql=same table=1 at="*)\n'
            '      ok "MG-G1 the copy\'s migration ledger holds 092 whole — its checksum ${MIG107_LAST_MD5:0:16}…, its _schema_checks row 5 of 5, its five objects as the pin\'s 092 makes them — applied at $(qf_kv "$o" at) UTC by the ledger\'s own record: $EXPECTED_VERSION adds only 093, and no boot applies 092 again" ;;\n',
            why="MG-G1's 092 ok line")
    mg_g1_093 = _w(
        "  # MG-G1 (093) — 5.18.109 (root docs/81 §R.6.3 RD5; §R.6.5 RD35): 093 on this copy, through the pin's code: absent —\n"
        "  # the clean reading, no ledger row, no _schema_checks row, none of its objects, no column, 092 the ledger's last row\n"
        "  # (a first deploy) — or present whole: its checksum, its row 6 of 6, its five objects and its column as the pin's 093\n"
        "  # makes them on :memory: after 017, 093 the last row (a redeploy after a rollback). Anything else is NO-GO and nothing\n"
        "  # is changed: a 093 the runner recorded partial, or with other bytes, is never re-run, and a stray column or object\n"
        "  # without its row, or a row after 093 (094 or later), is no book this release was built for; a reading that did not answer is NO-GO too, NOT ESTABLISHED (review N6). Nothing 5.18.109 ships\n"
        "  # reads 093; its repair, for the one shape scripts/repair-093.sh repairs (mg093_fix), is an engineer's step, never this script's. The deploy run keeps the\n"
        "  # verdict (MG_G1, written to the state file at the DEPLOY step).\n", "MG-G1's 093 comment") + \
        '  o="$(qf_php mg093 "$sub/code" "$sub/plugin.sqlite3")"; MG_G1_LINE="$o"\n' \
        '  case "$o" in\n' \
        '    "mig093=0 cks=- sc=missing objects=0/5 objsql=none col=0 colsql=none table=0 last=$MIG107_LAST after=0 at=-") MG_G1=absent\n' \
        '      ok "MG-G1 the copy\'s migration ledger has no 093, and the book none of its objects and no column ($o) — a first deploy: 093 applies at the first boot after the copy (QF-G2 tries it on a copy first, with its negative control)" ;;\n' \
        '    "mig093=1 cks=${MIG109_LAST_MD5:0:16} sc=${MIG109_SC##*:}/${MIG109_SC##*:} objects=5/5 objsql=same col=1 colsql=same table=1 last=$MIG109_LAST after=0 at="*) MG_G1=present\n' \
        '      ok "MG-G1 the copy\'s migration ledger holds 093 whole — its checksum ${MIG109_LAST_MD5:0:16}…, its _schema_checks row ${MIG109_SC##*:} of ${MIG109_SC##*:}, its five objects and its column as the pin\'s 093 makes them, no row after it — a redeploy after a rollback: no boot applies it again" ;;\n' \
        '    ""|"?"*) cih_drop "$sub"; stop "NO-GO (MG-G1): 093 could not be read on the copy (${o:-no answer}) — whether the book holds it whole is NOT ESTABLISHED. Nothing was changed. Send the log file" ;;\n' \
        '    *) cih_drop "$sub"; stop "NO-GO (MG-G1): the book holds a 093 that is not whole, or a book this release was not built for ($o) — a 093 present with other bytes, or without its _schema_checks row ${MIG109_SC##*:} of ${MIG109_SC##*:}, or with objects or a column other than the pin\'s 093 makes; or its column or an object without its ledger row; or a migration after 093. The runner never re-runs a file it has recorded, so a deploy over it repairs nothing. Nothing 5.18.109 ships reads 093, so no reply is affected; $( mg093_fix "$o" && echo "its repair is an engineer\'s step (scripts/repair-093.sh, root docs/81 §R.6.5 RD35) — send the log file first" || echo "no tool of this release repairs this book: its ledger records 093 otherwise than the reviewed file, or a migration after it, or something of 093 stands in another shape or without its ledger row — send the log file" ). Nothing was changed" ;;\n' \
        '  esac\n'
    doc.insert_before("  lk_g1                # LK-G1 — the ladder's keys as found (root docs/74 §H.4.3): a refusal stops here, nothing changed\n",
                      mg_g1_093, why="MG-G1's 093 half")

    # ── 8 — QF-G2: the trial's EXTRA is 093; 092 passed over and whole; 093 read on the trial copy; neg093 ──
    doc.sub('  o="$(qf_php trial "$sub/code" "$sub" "$MIG107_LAST")"\n', '  o="$(qf_php trial "$sub/code" "$sub" "$MIG109_LAST")"\n',
            why="the trial's EXTRA is 093")
    doc.lines_between("  # 5.18.107 (root docs/76 §T.3 item 3); 5.18.108 (root docs/77 §QF.15.3 QD5): 092 on the same trial. MG-G1 read it",
                      "  case \"$QF_G2_MG\" in \"mig092=1 cks=${MIG107_LAST_MD5:0:16} sc=${MIG107_SC##*:}/${MIG107_SC##*:} objects=5/5 objsql=same table=1 at=\"*) ;; *) bad=\"$bad 092-on-the-trial-copy(${QF_G2_MG:-unread})\" ;; esac",
        _w("  # 5.18.107 (root docs/76 §T.3 item 3), revived for 093 (root docs/81 §R.6.3 RD5): 093 on the same trial. Where MG-G1\n"
           "  # read it absent (a first deploy) the trial applies it, ok, and its own migration.log holds OK with its MIG109_STMTS\n"
           "  # statements, never PARTIAL; where MG-G1 read it present (a redeploy) the trial applies none and logs none, and\n"
           "  # MG-G1's reading is the verdict. Either way the copy's 093 then reads whole: its checksum, its row 6 of 6, its five\n"
           "  # objects and its column as the pin's 093 makes them on :memory: after 017. 092 (5.18.108's QD5) is in the copy's\n"
           "  # ledger already: the trial applies none of it — it is not in the applied list — and it still reads whole after.\n", "QF-G2's 093 comment")
        + '  v="$(qf_kv "$o" extra)"\n'
        '  case "${MG_G1:-}|$v" in\n'
        '    "absent|$MIG109_LAST:ok:OK:$MIG109_STMTS"|"present|$MIG109_LAST:none:none:-") ;;\n'
        '    *) bad="$bad 093:${v:-unread}(MG-G1:${MG_G1:-not-read})" ;;\n'
        '  esac\n'
        '  case ",$(qf_kv "$o" applied)," in *",$MIG107_LAST:"*) bad="$bad 092-applied-by-the-trial($(qf_kv "$o" applied))" ;; esac\n'
        '  QF_G2_MG="$(qf_php mg "$sub/code" "$sub/plugin.sqlite3")"\n'
        '  case "$QF_G2_MG" in "mig092=1 cks=${MIG107_LAST_MD5:0:16} sc=${MIG107_SC##*:}/${MIG107_SC##*:} objects=5/5 objsql=same table=1 at="*) ;; *) bad="$bad 092-on-the-trial-copy(${QF_G2_MG:-unread})" ;; esac\n'
        '  QF_G2_MG93="$(qf_php mg093 "$sub/code" "$sub/plugin.sqlite3")"\n'
        '  case "$QF_G2_MG93" in "mig093=1 cks=${MIG109_LAST_MD5:0:16} sc=${MIG109_SC##*:}/${MIG109_SC##*:} objects=5/5 objsql=same col=1 colsql=same table=1 last=$MIG109_LAST after=0 at="*) ;; *) bad="$bad 093-on-the-trial-copy(${QF_G2_MG93:-unread})" ;; esac',
        why="QF-G2: 093's pairs, 092 passed over, 093 whole on the trial copy")
    doc.lines_between("  # (092's own negative control on a fourth copy, 5.18.107's, retired: root docs/77 §QF.15.3 QD5. It proved that QF-G2",
                      "  [ -z \"$bad\" ] || stop \"NO-GO (QF-G2): the one migration trial (089 → 090 → 091 → 092 through the pin's runner, on a copy), its list readings or Part V's negative control",
        _w("  # neg093 — 5.18.107's neg092 (root docs/76 §T.3 item 4), revived for 093 (root docs/81 §R.6.3 RD5): 093's negative\n"
           "  # control on a fourth copy of its own (never Part V's: its own PARTIAL line for 090 would satisfy an untied match),\n"
           "  # dropped after. reset=0 is accepted only where MG-G1 read 093 absent, reset=1 only where it read it present: any\n"
           "  # other pairing is NO-GO, nothing changed (a wa_price_hi with no ledger row of 093, for one, reads otherwise at MG-G1).\n", "neg093's comment")
        + '  sub="$(qf_copy g2x "$P3B_PIN")" || stop "NO-GO (QF-G2): a fourth copy of the book (093\'s negative control) could not be made — ${sub:-?}. Nothing was changed. Send the log file"\n'
        '  o="$(qf_php neg093 "$sub/code" "$sub")"; cih_drop "$sub"\n'
        '  QF_G2_NEG093="$o"\n'
        '  echo "  negative control (093) $o"\n'
        '  case "${MG_G1:-}|$o" in\n'
        '    "absent|reset=0 status=partial partial=1 check=1 row=0"|"present|reset=1 status=partial partial=1 check=1 row=0") ;;\n'
        '    *"|reset="?" status=partial partial=1 check=1 row=0") bad="$bad 093-negative-control-pairing(MG-G1:${MG_G1:-not-read};${o%% status=*})" ;;\n'
        '    *) bad="$bad 093-negative-control(${o:-unread})" ;;\n'
        '  esac\n'
        '  [ -z "$bad" ] || stop "NO-GO (QF-G2): the one migration trial (089 → 090 → 091 → 092 → 093 through the pin\'s runner, on a copy), its list readings or its negative controls did not read as reviewed:$bad. Nothing was changed. Send the log file"',
        why="QF-G2: neg093 and the stop")
    doc.sub("  ok \"QF-G2 on a copy, 089 → 090 → 091 → 092 through the pin's MigrationRunner: 092 already in the copy's ledger since $BASELINE_VERSION's first boot (MG-G1), passed over, no line logged, and whole on the copy ($QF_G2_MG);",
            "  ok \"QF-G2 on a copy, 089 → 090 → 091 → 092 → 093 through the pin's MigrationRunner: 093 $( [ \"${MG_G1:-}\" = \"present\" ] && echo \"already in the copy's ledger, applied by an earlier deploy (MG-G1), no line logged\" || echo \"applied, ok, its own migration.log OK with its $MIG109_STMTS statements\") and whole on the copy ($QF_G2_MG93); 093's negative control on a fourth copy partial as it must be ($QF_G2_NEG093); 092 already in the copy's ledger since 5.18.107's first boot (MG-G1), passed over, no line logged, and whole on the copy ($QF_G2_MG);",
            why="QF-G2's ok line")

    # ── 9 — the migration wordings ──
    doc.subs([
        ("— $EXPECTED_VERSION adds no migration and removes none\"; fi", "— $EXPECTED_VERSION adds only 093 and removes none\"; fi"),
        ("(QF-G1, VN-G2); $EXPECTED_VERSION adds no migration, so no boot applies it and waiting changes nothing: the book's 090 changed",
         "(QF-G1, VN-G2); $EXPECTED_VERSION adds only 093, so no boot applies 090 and waiting changes nothing: the book's 090 changed"),
        ("(QF-G1, OF-G2); $EXPECTED_VERSION adds no migration, so no boot applies it and waiting changes nothing: the book's 091 changed",
         "(QF-G1, OF-G2); $EXPECTED_VERSION adds only 093, so no boot applies 091 and waiting changes nothing: the book's 091 changed"),
        ("091 is 5.18.104's, and $EXPECTED_VERSION adds no migration — OF-M1's _schema_checks row is the verdict",
         "091 is 5.18.104's, and $EXPECTED_VERSION adds only 093 — OF-M1's _schema_checks row is the verdict"),
        ("# (5.18.97's R7 allowed the migration ledger exactly 088's row, which its runner added; 5.18.98 added none, so the\n"
         "# ledger was not to move at all — db_judge; 5.18.107 allowed exactly 092's row where MG-G1 read it absent; 5.18.108\n"
         "# adds none, so the ledger must not move at all again — db_judge, root docs/77 §QF.15.3 QD5.)\n",
         "# (5.18.97's R7 allowed the migration ledger exactly 088's row, which its runner added; 5.18.98 added none, so the\n"
         "# ledger was not to move at all — db_judge; 5.18.107 allowed exactly 092's row where MG-G1 read it absent; 5.18.108\n"
         "# added none, so the ledger was not to move at all again; 5.18.109 adds 093 alone — exactly its row where MG-G1 read\n"
         "# it absent (db_mig109, root docs/81 §R.6.3 RD5).)\n"),
    ], why="the migration wordings")

    # ── 10 — A0: 5.18.107's added-migration block, re-pointed to MIG109 ──
    doc.lines_between("# 5.18.108 (root docs/77 §QF.15.3 QD3): the pin adds no migration and changes none, as 5.18.105 and 5.18.106 (root",
                      "[ \"$N_MIG\" = \"0\" ] || stop \"the pin carries $N_MIG migration(s)",
        _w("# 5.18.109 (root docs/81 §R.6.3 RD5): the migrations among the delta are exactly MIG109_SUMS' — 093, added and never\n"
           "# modified, at its sha256 and the md5 the runner records — and 093's _schema_checks statement is 089's byte for byte at\n"
           "# the pin, its INSERT right after it: what lets 093 verify itself even where 089's statement failed (5.18.107's rule for\n"
           "# 092, revived). 5.18.104's three, 089–091, and 5.18.107's 092 are what the live book must already carry (QF-G1 reads\n"
           "# 089–091 applied, MG-G1 092 whole); each is still the reviewed file at the pin, by its sha256 and the md5 the runner\n"
           "# records (MIG104_SUMS and MIG107_SUMS, read by the one loop below) — PREV_KEPT holds them by sha256 too.\n", "A0's comment")
        + 'MIG109_BAD=""; MIG109_SEEN=0\n'
        'while read -r mg_sha mg_md5 mg_rel; do\n'
        '  [ -n "$mg_rel" ] || continue\n'
        '  MIG109_SEEN=$((MIG109_SEEN + 1))\n'
        '  grep -qxF -- "$PLUGIN/$mg_rel" <<<"$ADDED" || MIG109_BAD="$MIG109_BAD ${mg_rel#migrations/}(not-added)"\n'
        '  [ "$(git -C "$REPO" show "$EXPECTED_PLUGIN_COMMIT:$PLUGIN/$mg_rel" 2>/dev/null | sha256sum | cut -c1-64)" = "$mg_sha" ] || MIG109_BAD="$MIG109_BAD ${mg_rel#migrations/}(sha256)"\n'
        '  [ "$(git -C "$REPO" show "$EXPECTED_PLUGIN_COMMIT:$PLUGIN/$mg_rel" 2>/dev/null | md5sum | cut -c1-32)" = "$mg_md5" ] || MIG109_BAD="$MIG109_BAD ${mg_rel#migrations/}(md5)"\n'
        'done <<< "$MIG109_SUMS"\n'
        '[ "$MIG109_SEEN" = "$MIG109_N" ] || MIG109_BAD="$MIG109_BAD count:$MIG109_SEEN-read/$MIG109_N-expected"\n'
        '[ "$N_MIG" = "$MIG109_N" ] || MIG109_BAD="$MIG109_BAD the-pin-carries-$N_MIG-migration-files"\n'
        'for mg_rel in $(printf \'%s\\n\' "$CHANGED" | sed -n "s#^$PLUGIN/##p" | grep \'^migrations/\'); do grep -qF -- "  $mg_rel" <<<"$MIG109_SUMS" || MIG109_BAD="$MIG109_BAD ${mg_rel#migrations/}(not-093)"; done\n'
        'MIG109_SCB="$(git -C "$REPO" show "$EXPECTED_PLUGIN_COMMIT:$PLUGIN/migrations/089_quote_followups.sql" 2>/dev/null | awk \'/^CREATE TABLE IF NOT EXISTS _schema_checks \\(/ { p = 1 } p { print } p && /\\);$/ { exit }\')"\n'
        'MIG109_SC2="$(git -C "$REPO" show "$EXPECTED_PLUGIN_COMMIT:$PLUGIN/migrations/$MIG109_LAST" 2>/dev/null | awk \'/^CREATE TABLE IF NOT EXISTS _schema_checks \\(/ { p = 1 } p { print } p && /\\);$/ { exit }\')"\n'
        'MIG109_NX="$(git -C "$REPO" show "$EXPECTED_PLUGIN_COMMIT:$PLUGIN/migrations/$MIG109_LAST" 2>/dev/null | awk \'d && NF { print; exit } /^CREATE TABLE IF NOT EXISTS _schema_checks \\(/ { p = 1 } p && /\\);$/ { d = 1 }\')"\n'
        '{ [ -n "$MIG109_SCB" ] && [ "$MIG109_SCB" = "$MIG109_SC2" ]; } || MIG109_BAD="$MIG109_BAD 093:its-_schema_checks-statement-not-089\'s"\n'
        'case "$MIG109_NX" in "INSERT INTO _schema_checks (migration, expected, found)"*) ;; *) MIG109_BAD="$MIG109_BAD 093:its-INSERT-does-not-follow" ;; esac\n'
        '[ -z "$MIG109_BAD" ] || stop "the pin\'s migrations are not $EXPECTED_VERSION\'s one, 093, as reviewed ($MIG109_BAD) — root docs/81 §R.6.3 RD5: this script is for another build. Nothing was changed"',
        why="A0: 093 added, never modified, its self-check 089's")
    doc.sub('done <<< "$(printf \'%s\\n\' "$MIG104_SUMS" "$MIG107_SUMS")"   # 5.18.108 (root docs/77 §QF.15.3 QD3): 089–091 and 092, one loop\n',
            'done <<< "$(printf \'%s\\n\' "$MIG104_SUMS" "$MIG107_SUMS")"   # 5.18.108 (root docs/77 §QF.15.3 QD3), carried: 089–091 and 092, one loop\n',
            why="A0's carried loop")
    doc.sub('echo "  migrations      none added since $BASELINE_VERSION; 5.18.104\'s own and 5.18.107\'s 092, which the live book carries:',
            'echo "  migrations      $MIG109_LAST added (sha256 ${MIG109_SUMS:0:16}…, md5 ${MIG109_LAST_MD5:0:16}…; applied at the first boot), its self-check 089\'s statement; 5.18.104\'s own and 5.18.107\'s 092, which the live book carries:',
            why="A0's echo")

    # ── 11 — db_mig109, db_judge's sixth word; R7 and RB (RD5, RD27, RD35) ──
    doc.sub("# ── 5.18.95: the database, before and after (R7, RB) — 5.18.108 adds no migration; a rollback writes nothing (root docs/77 §QF.15.3 QD14) ─",
            "# ── 5.18.95: the database, before and after (R7, RB) — 5.18.109 adds 093 alone; a rollback writes nothing (root docs/81 §R.6.3 RD5, RD27) ─",
            why="the database section's header")
    old_judge_head = "db_judge() {   # db_judge ID BEFORE NOW WHEN strict|loose — the ledger's last row the same (5.18.108 adds no migration: 092 last before and after, root docs/77 §QF.15.3 QD5; 5.18.107's sixth word and its \"applied\" rule retired); the\n"
    doc.sub(old_judge_head,
            _w("# db_mig109 BEFORE-LEDGER NOW-LEDGER — 5.18.104's \"applied\" rule, revived from 5.18.107's db_mig107 for 5.18.109's one\n"
               "# migration (root docs/81 §R.6.3 RD5): \"applied\" when NOW is BEFORE with exactly 093 added at a boot — BEFORE's last\n"
               "# row 092 (MIG107_LAST, its checksum), NOW's MIG109_LAST with its reviewed checksum, one row more; \"other\" otherwise.\n"
               "# The forms are DBS_PHP's: \"<rows>:<last migration>:<first 16 hex of its checksum>\".\n", "db_mig109")
            + "db_mig109() {\n"
            "  local br bf bc nr nf nc\n"
            "  IFS=: read -r br bf bc <<<\"$1\"; IFS=: read -r nr nf nc <<<\"$2\"\n"
            "  case \"$br$nr\" in ''|*[!0-9]*) echo other; return ;; esac\n"
            "  if [ \"$bf|$bc\" = \"$MIG107_LAST|${MIG107_LAST_MD5:0:16}\" ] && [ \"$nf|$nc\" = \"$MIG109_LAST|${MIG109_LAST_MD5:0:16}\" ] && [ \"$nr\" = \"$((br + MIG109_N))\" ]; then echo applied; else echo other; fi\n"
            "}\n"
            "db_judge() {   # db_judge ID BEFORE NOW WHEN strict|loose [same|applied|either] — the ledger's last row the same, or BEFORE with exactly 093 added (db_mig109) where the sixth word allows it (root docs/81 §R.6.3 RD5); the\n",
            why="db_mig109 and db_judge's head")
    doc.sub('  local b="$2" n="$3" bs ns bl nl\n  case "$b" in "size="*" ledger="*) ;; *) bad "$1 the database could not be read $4',
            '  local b="$2" n="$3" bs ns bl nl want="${6:-same}"\n  case "$b" in "size="*" ledger="*) ;; *) bad "$1 the database could not be read $4',
            why="db_judge's sixth word")
    old_v = ('  local mg="same"; [ "$bl" = "$nl" ] || mg="other"\n'
             '  if [ "$mg" = "other" ]; then bad "$1 the migration ledger CHANGED $4 ($bl → $nl; rows:last migration:checksum) — $( [ "$1" = "R7" ] && echo "$EXPECTED_VERSION adds no migration, and this run applies none" || echo "a rollback applies no migration and removes none ($BASELINE_VERSION\'s 089–092 stay, as they are)"). Send the log file"\n')
    new_v = ('  local mg="same"; [ "$bl" = "$nl" ] || mg="$(db_mig109 "$bl" "$nl")"\n'
             '  case "$want|$mg" in same\\|same|applied\\|applied|either\\|same|either\\|applied) ;; *) mg="other" ;; esac\n'
             '  # 5.18.109 (root docs/81 §R.6.5 RD35): R7 wanting 093 applied and reading the ledger not moved — 093 not yet applied —\n'
             '  # is 093\'s failure alone (bad093): nothing 5.18.109 ships reads it; every other ledger change is bad\n'
             '  if [ "$mg" = "other" ] && [ "$1|$want" = "R7|applied" ] && [ "$bl" = "$nl" ]; then bad093 "$1 the migration ledger DID NOT MOVE $4 ($bl → $nl; rows:last migration:checksum) — on a first deploy $EXPECTED_VERSION\'s one migration, 093, is applied at the first boot after the copy, and it is not yet (MG-CA1 above). Nothing 5.18.109 ships reads 093, so no reply waits on it; the next boot applies it — --after-only reads it again"\n'
             '  elif [ "$mg" = "other" ]; then bad "$1 the migration ledger $( [ "$bl" = "$nl" ] && echo "DID NOT MOVE" || echo "CHANGED") $4 ($bl → $nl; rows:last migration:checksum) — $( case "$1|$want" in R7\\|applied) echo "on a first deploy $EXPECTED_VERSION\'s one migration, 093, is applied at the first boot, and the ledger must read exactly its one row more" ;; R7\\|*) echo "the ledger must read the same$( [ "$want" = "either" ] && echo ", or exactly 093 added at a boot")" ;; *) echo "a rollback applies no migration and removes none$( [ "$want" = "either" ] && echo "; $BASELINE_VERSION\'s own runner applies the 093 the rollback leaves on disk, and nothing else")" ;; esac ). Send the log file"\n')
    doc.sub(old_v, new_v, why="db_judge's verdict")
    doc.sub('  elif [ "$ns" -ge "$bs" ]; then ok "$1 the database $4: the migration ledger its last row the same ($nl; rows:last migration:checksum), the file',
            '  elif [ "$ns" -ge "$bs" ]; then ok "$1 the database $4: the migration ledger $( [ "$mg" = "applied" ] && echo "moved by exactly 093, applied at a boot ($bl → $nl; rows:last migration:checksum — MG-CA1 judges it by its _schema_checks row)" || echo "its last row the same ($nl; rows:last migration:checksum)"), the file',
            why="db_judge's ok line")
    jl = [l for l in doc.t.split("\n") if l.startswith('  elif [ "$ns" -ge "$bs" ]; then ok "$1 the database $4: the migration ledger $( [ "$mg" = "applied" ]')]
    if len(jl) != 1 or "— $EXPECTED_VERSION adds no migration;" not in jl[0]:
        raise SystemExit("PART MG: db_judge's ok line does not carry its 'adds no migration' clause once")
    doc.sub(jl[0], jl[0].replace("— $EXPECTED_VERSION adds no migration;", "— $EXPECTED_VERSION adds 093 alone;"), why="db_judge's ok clause")
    doc.lines_between("# R7 — the database (5.18.95 to 5.18.108): 5.18.108 adds no migration — the ledger reads 092 last before and after, as",
                      "# rollback writes nothing, root docs/77 §QF.15.4); 5.18.104 added 089–091, and its Cashbook reads write nothing to",
        _w("# R7 — the database (5.18.95 to 5.18.109): 5.18.109 adds 093 alone — on a first deploy the ledger reads exactly its one\n"
           "# row more after the first boot, 092 last before it; on a redeploy (MG-G1 read 093 present) it reads the same; in\n"
           "# --after-only either, against the deploy's record too (root docs/81 §R.6.3 RD5; a rollback writes nothing, §R.6.4);\n"
           "# R7's \"applied\" read as not moved is 093's failure alone (RD35, bad093); 5.18.104 added 089–091, and its Cashbook\n"
           "# reads write nothing to", "R7's comment"),
        why="R7's comment")
    doc.sub("# plugin.sqlite3's size, read as stage A read them: the ledger must be the same, the file the same size or larger — a live\n",
            "# plugin.sqlite3's size, read as stage A read them: the ledger the same or 093 added, the file the same size or larger — a live\n",
            why="R7's comment: the ledger")
    doc.sub('db_judge R7 "${DBS_A:-}" "$DBS_R" "since this run\'s stage A" strict   # 5.18.108 (root docs/77 §QF.15.3 QD5): the ledger the same, in every mode\n',
            'db_judge R7 "${DBS_A:-}" "$DBS_R" "since this run\'s stage A" strict "$( [ "$MODE" = "deploy" ] && { [ "${MG_G1:-}" = "present" ] && echo same || echo applied; } || echo either )"   # 5.18.109 (root docs/81 §R.6.3 RD5): 093 applied on a first deploy, the same on a redeploy, either in --after-only\n',
            why="R7's call")
    doc.sub('  if [ -n "$DB_REC" ]; then db_judge R7 "$DB_REC" "$DBS_R" "since the deploy\'s stage A (its state file)" loose\n',
            '  if [ -n "$DB_REC" ]; then db_judge R7 "$DB_REC" "$DBS_R" "since the deploy\'s stage A (its state file)" loose either\n',
            why="R7 against the deploy's record: loose either")
    doc.sub('DBS_RB="$(db_state)"; db_judge RB "${DBS_A:-}" "$DBS_RB" "across the rollback" strict   # 5.18.108 (root docs/77 §QF.15.3 QD5): the same — a rollback to 5.18.107 applies no migration\n',
            'DBS_RB="$(db_state)"; db_judge RB "${DBS_A:-}" "$DBS_RB" "across the rollback" strict "$(case "${DBS_A:-}" in *" ledger="*":$MIG107_LAST:"*) echo either ;; *) echo same ;; esac)"   # 5.18.109 (root docs/81 §R.6.5 RD27): the same, or 093 added where the rollback\'s stage A read 092 last — 3767406\'s own runner applies the 093 a rollback leaves on disk\n',
            why="RB's call")

    # ── 12 — the state file regains MG_G1 ──
    doc.sub("  # 5.18.108 (root docs/77 §QF.15.3 QD8): the copy's start, kept in the state file for the late/same/before split only.\n"
            "  # MG-G1's verdict is no longer written (QD5): nothing after the copy keys on it — 5.18.107's MG-CA2 and one-row\n"
            "  # acceptance retired.\n"
            "  printf 'QF_COPY_UNIX=%s\\n' \"${QF_COPY_UNIX:-}\" >> \"$STATE\"\n",
            "  # 5.18.108 (root docs/77 §QF.15.3 QD8): the copy's start, for the late/same/before split; 5.18.109 (root docs/81\n"
            "  # §R.6.3 RD5): and MG-G1's verdict on 093, for --after-only's MG-CA1, MG-CA2, R7 and LK-CA2 (lk_mg_g1)\n"
            "  printf 'MG_G1=%s\\nQF_COPY_UNIX=%s\\n' \"${MG_G1:-}\" \"${QF_COPY_UNIX:-}\" >> \"$STATE\"\n",
            why="the state file's MG_G1")

    # ── the result ──
    for s, n in (("mgledger", None), ("lk_mg_g1", None), ("MG_WAIT", None), ("MG_CA1_R", None), ("MG_CA2_R", None),
                 ("MG_CA2_SEEN", None), ('want="${6:-same}"', 1), ("[same|applied|either]", 1), ("loose either", 1),
                 ("for i in 1 2 3 4 5 6 7 8 9 10 11 12 13; do", None), ("MG_G1=%s", 1), ("sed -n 's/^MG_G1=//p'", 2),
                 ("new MigrationRunner(", 5), ("qf_php mg093 ", 3), ("qf_php neg093 ", 1), ("qf_php mgledger ", 1),
                 ("bad093 ", None), ("db_mig109() {", 1), ('$(db_mig109 "', 1), ("$MIG109_LAST:ok:OK:$MIG109_STMTS", 1),
                 ("mg093_fix() {", 1), ('mg093_fix "$o"', 2), ("MG093_BROKEN=1", 2),
                 ('      partial) note "MG-CA2 no OK line for 093', 1), ("then printf 'MG_CA2_SEEN=partial", 1),
                 ('  elif [ "$pl" != "0" ] && [ -z "$ok3" ] && [ "$mg" != "present" ]; then MG_CA2_R=bad;', 1),
                 ("another boot ran it whole at the same time (its OK line)", 1),
                 ('    ""|"?"*) cih_drop "$sub"; stop "NO-GO (MG-G1): 093 could not be read on the copy', 1),
                 ('  if [ "$pl" != "0" ] && [ -z "$ok3" ] && { [ -n "$rp" ] || [ "$MODE|$mg" = "deploy|absent" ]; }; then MG_CA2_R=bad;', 1)):
        c = doc.t.count(s)
        if (n is None and c < 1) or (n is not None and c != n):
            raise SystemExit(f"PART MG: the result holds {s!r} {c} times, not {n if n is not None else '≥1'}")
    for s in ("qf_php neg092", "case 'neg092'", "QF_G2_NEG092", "db_mig107()", "$(db_mig107", "MIG107_STMTS", "MIG107_BAD", "MIG107_SEEN", "MIG107_SCB", "MIG107_SC2",
              "MIG107_NX", '"mig092=0 "*)', "absent|$MIG107_LAST:ok:OK:", "adds no migration", "5.18.108 adds no migration",
              "the pin adds no migration", "MG_G1 holds present, for QF-G2 alone", "MG-G1's verdict is no longer written",
              "no AI reply\"; }"):
        doc.mustnot(s, why="092's first apply stays retired; no 5.18.108 'no migration' wording left in partMG's places")
    if re.search(r"bad093 \"[^\"]*AI REPLY", doc.t, re.I) or re.search(r"bad093 \"[^\"]*no Uganda customer", doc.t):
        raise SystemExit("PART MG: a 093 failure says the AI reply stops (RD6, RD35 forbid it)")
    ctx["mg109"] = dict(ctx["mig109"], retired=("neg092", "QF_G2_NEG092", "db_mig107", "MIG107_STMTS", "MIG107_BAD",
                                                "MIG107_SEEN", "MIG107_SCB", "MIG107_SC2", "MIG107_NX"),
                        revived=("mgledger", "MG_WAIT", "MG_CA1_R", "MG_CA2_R", "MG_CA2_SEEN", "lk_mg_g1", "loose either",
                                 "MG-CA2"), new=("mg093", "neg093", "QF_G2_NEG093", "QF_G2_MG93", "bad093", "MG093_FAIL",
                                                 "MG093_SAY", "MG093_BROKEN", "mg093_fix", "db_mig109", "MIG109_"),
                        fix=MG093_FIX)
