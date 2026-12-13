# Part ME — after the copy, and --after-only (root docs/77 §QF.15.3 QD19, QD20). Carried from
# wip/derive-5.18.107/partME.py, whose edits are spent (they turned 5.18.106's text into 5.18.107's); its Git assertions are
# reused, re-pointed (wip/derive-5.18.108/MAP.md, partME):
#   ME-CA1 is carried as it is — MS_PHP, me_sched, me_judge, me_after_poll, me_say, me_entry, me_entries, me_num, the poll
#   and its bound, ME_JOBS, the NOT YET state (notyet, ME_NY_SAY, ME_NY_AT, exit status 3). cron/master.php is the same
#   file at 771a3c1 and at the pin, and its strings, order and intervals are re-asserted there; the four follow-up scripts
#   each load lib/FollowUpPolicy.php, which 5.18.108 changes with cron/followup_run.php (asserted), so ME-CA1 judges code
#   this release changes. The straddle note's generic words stand.
#   QD20 — ME-CA2 watches ai_reply and inbound_mail, each on a line of its own: each loads lib/DishNetAiBrain.php, which
#   5.18.108 changes (run_worker.php → workers/AiReplyWorker.php → the brain; cron/inbound_mail.php → the brain), each
#   asserted from Git with its entry in master's table. 5.18.107's seven retire with their OfferSender/OfferAudience reason
#   (of their files only workers/AiReplyWorker.php is in 5.18.108's delta — asserted).
#   QD20 — the ME_PHP plugin.log half retires: ME_PHP, me_php, me_log and ME_LOG, ME_LOG_ERR, ME_LOG_WHY, and the
#   comment that put master's lines in plugin.log. master_log() only echoes (asserted at the pin). me_clause stays, one
#   fixed clause — errors master caught are not judged — so every ME-CA1 verdict line still says so, and partZ's
#   NOTYET_CALL (which carries "$c") is unchanged.
#   QD19 — QF-N5 is partSA's (MAP.md files it under partSA: a stage-A reading in qf_stage); partME does not touch it.
# Edits: the block's head line and its ME-CA1 / caught-error / ME-CA2 paragraphs, ME2_JOBS and its comments, me_log and
# me_clause, me_ca2, me_ca1's three plugin.log lines, stage R's heading. mustnot() closes over
# the ME region and stage R's heading (the header's own-checks paragraph, which still names 5.18.107's seven, is
# partH's and runs later).
import re
from d108lib import git, sha_at

ME_HEAD_107 = "# ── 5.18.107: master's own record after the copy (ME-CA1, ME-CA2; root docs/76 §T.6, §W.7) ─────────────────────────────"
ME_HEAD_PREFIX = "# ── 5.18.108: master's own record after the copy (ME-CA1 carried; ME-CA2's two, root docs/77 §QF.15.3 QD20) "
ME_JOBS = ["followup_close", "followup_scan", "followup_run", "followup_send"]
ME_INTERVALS = {"followup_close": 600, "followup_scan": 600, "followup_run": 600, "followup_send": 300}
FOLLOWUP_POLICY = "lib/FollowUpPolicy.php"
# QD20: ME-CA2's two entries — the entry, its script as master's table names it (a regex), the script's path, the require
# chain to the changed brain (each link one line of the file named, asserted at the pin), and the files 5.18.108 changes
ME2 = [("ai_reply", r"dirname\(__DIR__\) \. '/run_worker\.php'", "run_worker.php",
        [("run_worker.php", "require_once __DIR__ . '/workers/AiReplyWorker.php';"),
         ("workers/AiReplyWorker.php", "        require_once $root . '/lib/DishNetAiBrain.php';")],
        ["workers/AiReplyWorker.php", "lib/DishNetAiBrain.php"]),
       ("inbound_mail", r"__DIR__ \. '/inbound_mail\.php'", "cron/inbound_mail.php",
        [("cron/inbound_mail.php", "require_once $pluginRoot . '/lib/DishNetAiBrain.php';")],
        ["lib/DishNetAiBrain.php"])]
# 5.18.107's seven and their files (wip/derive-5.18.107/partME.py), for the retirement's reason
ME2_107 = [("event_processor", ["cron/event_processor.php"]), ("ai_reply", ["workers/AiReplyWorker.php"]),
           ("wa_watchdog", ["cron/wa_watchdog.php"]), ("customer_reminders", ["cron/customer_reminders.php", "lib/WinBack.php"]),
           ("quote_chase", ["lib/QuoteChase.php"]), ("ai_media", ["workers/MediaWorker.php"]),
           ("offers_send", ["lib/OfferAudience.php"])]
MASTER_LOG = "function master_log(string $msg): void\n{\n    echo '[' . date('Y-m-d H:i:s') . '] [master] ' . $msg . \"\\n\";\n}\n"

ME_CA1_107 = ("#   ME-CA1, the four follow-up jobs (followup_close, followup_scan, followup_run, followup_send). Master dispatches all\n"
              "#   four whether or not followup_enabled is on — they return early inside — so PASS does not depend on that setting:\n")
ME_CA1_108 = ("#   ME-CA1, the four follow-up jobs (followup_close, followup_scan, followup_run, followup_send) — each loads\n"
              "#   lib/FollowUpPolicy.php, which 5.18.108 changes, as it changes cron/followup_run.php; cron/master.php is the same file\n"
              "#   at 771a3c1 and at the pin. Master dispatches all four whether or not followup_enabled is on — they return early\n"
              "#   inside — so PASS does not depend on that setting:\n")
CAUGHT_107 = "#   The caught-error half, 5.18.106's plugin.log count carried unchanged (ME_PHP, below): master's try/catch records\n"
MS_COMMENT = "# MS_PHP — ME-CA1's and ME-CA2's read of master's own record:"
NEW_PARAS = r"""#   Errors master caught are not judged: master's try/catch records duration_ms 0 or more for a job that threw, so a
#   caught throw reads PASS, and every ME-CA1 verdict line ends by saying so (me_clause). 5.18.106's plugin.log count,
#   which 5.18.107 carried to judge them, is retired (root docs/77 §QF.15.3 QD20): master writes no line there —
#   cron/master.php's master_log() only echoes (derive108.py asserts it at the pin) — and its positive control held on
#   none of this host's runs (NOT ESTABLISHED on 22 and 23 Nov, 0 [master] lines on 30 Nov).
#   ME-CA2 (root docs/77 §QF.15.3 QD20), in the same read and in both modes, FAIL-only, each entry on a line of its own:
#   the two entries that load lib/DishNetAiBrain.php, which 5.18.108 changes — ai_reply (run_worker.php, which loads
#   workers/AiReplyWorker.php, changed too, and the brain through it) and inbound_mail (cron/inbound_mail.php). FAIL
#   when one is exactly (L, -1), L later than COPY_AT, and an entry is later than L; every other reading is a note — no
#   poll and no NOT YET. Every other entry that may load a file 5.18.108 changes is left out (known limits; no count is
#   claimed, since a static reading of the requires over-counts): a death 5.18.108 did not cause would roll back a
#   correct deploy. 5.18.107's seven went with their list: of their files, 5.18.108 changes only the worker's.
"""
ME_LOG_HEAD = "# me_log LOG COPYUNIX — the caught-error half: 5.18.106's plugin.log reading (ME_PHP), carried. ME_LOG \"held\" (its control\n"
ME_SAY_HEAD = "# me_say VERDICT LINE COPYUNIX POLLED — ME-CA1's line from its verdict on LINE; POLLED non-empty after a poll\n"
ME_CLAUSE = r"""# me_clause — the clause every ME-CA1 verdict line ends with (root docs/77 §QF.15.3 QD20): errors master caught are not
# judged — 5.18.106's plugin.log reading, which judged them only where its control held, is retired; it held on no run here
me_clause() { printf '%s' "errors master caught are not judged — master records duration_ms 0 or more for a job that threw, so a caught throw reads PASS here; no log of master's is read (root docs/77 §QF.15.3 QD20)"; }
"""
ME_CA2_HEAD = "# me_ca2 LINE COPYUNIX — ME-CA2 on ME-CA1's read: FAIL-only, every other reading a note\n"
ME_CA1_HEAD = "# me_ca1 — ME-CA1 and ME-CA2, after the copy (stage R: the deploy run and --after-only), as described above. Reports;\n"
ME_CA2 = r"""# me_ca2 LINE COPYUNIX — ME-CA2 on ME-CA1's read (root docs/77 §QF.15.3 QD20): each of ME2_JOBS on a line of its own,
# FAIL-only — a FAIL when it is exactly (L, -1), L later than the copy, and an entry is later than L; every other
# reading a note of its own
me_ca2() {
  local s="$1" cu="$2" n j e l d why
  n="$(kv "$s" newest)"; me_num "$n" || n=0
  for j in $ME2_JOBS; do
    case "$j" in
      ai_reply) why="run_worker.php, which loads workers/AiReplyWorker.php and through it lib/DishNetAiBrain.php, both changed by $EXPECTED_VERSION" ;;
      inbound_mail) why="cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by $EXPECTED_VERSION" ;;
      *) why="code $EXPECTED_VERSION changes" ;;
    esac
    case "$s" in "ms=read "*) ;; *) note "ME-CA2 $j NOT ESTABLISHED — master's own record could not be read (ME-CA1's read: ${s:-no answer}); $j ($why) is not judged; a note"; continue ;; esac
    e="$(kv "$s" "$j")"; l="${e%%:*}"; d="${e#*:}"
    if [ "$e" = "-" ] || [ -z "$e" ]; then note "ME-CA2 $j ($why): no entry in master's own record — not judged; a note"
    elif ! me_num "$l" || { [ "$d" != "-1" ] && ! me_num "$d"; }; then note "ME-CA2 $j ($why): its entry is unreadable — not judged; a note"
    elif [ "$l" -le "$cu" ]; then note "ME-CA2 $j ($why): not started since the copy — $(me_entry "$s" "$j"); FAIL-only, a note"
    elif [ "$d" != "-1" ]; then note "ME-CA2 $j ($why): started after the copy and returned to master — $(me_entry "$s" "$j"); FAIL-only, a note"
    elif [ "$n" -gt "$l" ]; then bad "ME-CA2 FAIL — $j ($why) started after the copy and never returned to master (duration_ms -1), and a later cycle has begun (an entry at $(utc_of "$n")): $(me_entry "$s" "$j")"
    else note "ME-CA2 $j ($why): running since $(utc_of "$l"), no later cycle yet — FAIL-only, a note"; fi
  done
  return 0
}
"""
STAGE_R_107 = ("# ME-CA1 and ME-CA2 — 5.18.107 (root docs/76 §T.6, §W.7), after the copy: master's own record (master_schedule, read-only,\n"
               "# in the live store) — the four follow-up jobs PASS, FAIL or NOT YET (in --after-only, a poll for master's next cycle),\n"
               "# seven other jobs FAIL-only; 5.18.106's plugin.log count carried as the caught-error half. Reports; never stops.\n"
               "hdr \"R. Master's own record after the copy (5.18.107, ME-CA1 and ME-CA2; read-only — master_schedule read, plugin.log counted, never a line)\"\n")
STAGE_R_108 = ("# ME-CA1 — 5.18.107 (root docs/76 §T.6, §W.7), carried — and ME-CA2 — its two since 5.18.108 (root docs/77 §QF.15.3\n"
               "# QD20) — after the copy: master's own record (master_schedule, read-only, in the live store) — the four follow-up jobs\n"
               "# PASS, FAIL or NOT YET (in --after-only, a poll for master's next cycle); ai_reply and inbound_mail FAIL-only, each on a\n"
               "# line of its own. Errors master caught are not judged: 5.18.106's plugin.log count is retired (QD20). Reports; never\n"
               "# stops.\n"
               "hdr \"R. Master's own record after the copy (ME-CA1, 5.18.107's, carried; ME-CA2 on ai_reply and inbound_mail, $EXPECTED_VERSION's; read-only — master_schedule read, never a line)\"\n")


def region(doc, a, b):
    """the text from a (found once) to the end of b's first occurrence after it"""
    if doc.t.count(a) != 1:
        raise SystemExit(f"PART ME: the region's start is not found once: {a[:80]!r}")
    i = doc.t.index(a)
    j = doc.t.find(b, i)
    if j < 0:
        raise SystemExit(f"PART ME: the region's end is not found after its start: {b[:80]!r}")
    return doc.t[i:j + len(b)]


def apply(doc, ctx):
    repo, pin, base, plugin = ctx["repo"], ctx["pin_full"], ctx["base_full"], ctx["plugin"]
    changed, added = ctx["changed"], ctx["added"]
    d108 = set(changed) | set(added)
    if (ctx["v_old"], ctx["v_new"]) != ("5.18.107", "5.18.108") or base[:7] != "771a3c1":
        raise SystemExit("PART ME: the releases are not 5.18.107 → 5.18.108 on 771a3c1 — the texts below name them")
    show = lambda c, p: git(repo, "show", f"{c}:{plugin}/{p}").decode()

    # ── master: the same file at 771a3c1 and the pin; its record as ME-CA1 reads it (5.18.107's assertions, re-pointed) ──
    if "cron/master.php" in d108 or sha_at(repo, base, f"{plugin}/cron/master.php") != sha_at(repo, pin, f"{plugin}/cron/master.php"):
        raise SystemExit("PART ME: cron/master.php differs between 771a3c1 and the pin")
    m = show(pin, "cron/master.php")
    for s in ["$_m_config  = $_m_store->load('kyc_config.json') ?? [];",
              "$_m_schedule = $_m_store->load('master_schedule.json') ?? [];",
              "$_m_now      = time();",
              "$_m_budget_sec = (int)($_m_config['master_budget_seconds'] ?? 300);",
              "if (!flock($_m_lockFp, LOCK_EX | LOCK_NB)) {",
              "master_log(\"ERROR {$_m_name}: \" . $e->getMessage());"]:
        if m.count(s) != 1:
            raise SystemExit(f"PART ME: the pin's cron/master.php does not carry, once: {s!r}")
    if m.count("'duration_ms' => -1,") != 1 or m.count("'last_run'    => $_m_now,") != 2:
        raise SystemExit("PART ME: master's entry is not written (last_run, -1) before the job and (last_run, ms) after it")
    i, j, k = m.index("'duration_ms' => -1,"), m.index("include $_m_scriptPath;"), m.index("'duration_ms' => $_m_elapsed_ms,")
    if not i < j < k:
        raise SystemExit("PART ME: master's -1 entry, the include and the duration entry are not in that order")
    for job, iv in ME_INTERVALS.items():
        if not re.search(r"^    '" + job + r"' *=> \['interval' => " + str(iv) + r",", m, re.M):
            raise SystemExit(f"PART ME: {job} is not in master's table at the pin with interval {iv}")
    # QD20's ground: master_log() echoes and writes nothing, and master names no plugin.log
    if m.count(MASTER_LOG) != 1 or m.count("function master_log(") != 1 or "plugin.log" in m or "PluginLog" in m:
        raise SystemExit("PART ME: cron/master.php's master_log() is not the echo alone, or master names plugin.log — QD20's "
                         "reason would not hold")
    # ME-CA1 judges code 5.18.108 changes: the four follow-up scripts each load lib/FollowUpPolicy.php
    if FOLLOWUP_POLICY not in changed or "cron/followup_run.php" not in changed:
        raise SystemExit("PART ME: lib/FollowUpPolicy.php or cron/followup_run.php is not a file 5.18.108 changes")
    for job in ME_JOBS:
        if show(pin, f"cron/{job}.php").count("require_once $pluginRoot . '/lib/FollowUpPolicy.php';") != 1:
            raise SystemExit(f"PART ME: cron/{job}.php does not load lib/FollowUpPolicy.php once at the pin")

    # ── QD20: ME-CA2's two, each in master's table with its script, each reaching the changed brain ──
    for job, script_rx, script, chain, chg in ME2:
        if not re.search(r"^    '" + job + r"' *=> \['interval' => \d+, *'script' => " + script_rx + r"\],$", m, re.M):
            raise SystemExit(f"PART ME: ME-CA2's {job} is not in master's table at the pin with the script {script}")
        if chain[0][0] != script:
            raise SystemExit(f"PART ME: ME-CA2's {job}: the chain does not start at its script")
        for f, line in chain:
            if show(pin, f).split("\n").count(line) != 1:
                raise SystemExit(f"PART ME: ME-CA2's {job}: {f} does not hold, once, the line {line.strip()!r}")
        for f in chg:
            if f not in changed:
                raise SystemExit(f"PART ME: ME-CA2's {job}: {f} is not a file 5.18.108 changes")
    moved = sorted({f for _, fs in ME2_107 for f in fs} & d108)
    if moved != ["workers/AiReplyWorker.php"]:
        raise SystemExit(f"PART ME: of 5.18.107's ME-CA2 files 5.18.108 changes {moved}, not the worker alone — the "
                         "retirement's reason would be wrong")

    # ── the block: the head line, ME-CA1's paragraph, the caught-error and ME-CA2 paragraphs (ME_PHP and me_php go) ──
    if len(ME_HEAD_107) - len(ME_HEAD_PREFIX) < 3:
        raise SystemExit("PART ME: the new head line is longer than the old one")
    head = ME_HEAD_PREFIX + "─" * (len(ME_HEAD_107) - len(ME_HEAD_PREFIX))
    doc.sub(ME_HEAD_107 + "\n", head + "\n", why="ME block's head (QD20)")
    doc.sub(ME_CA1_107, ME_CA1_108, why="ME-CA1's paragraph: the four jobs load a file 5.18.108 changes; master unchanged")
    sl = region(doc, CAUGHT_107, MS_COMMENT)
    if set(re.findall(r"^([a-z_0-9]+)\(\) \{", sl, re.M)) != {"me_php"} or sl.count("ME_PHP=\"$(cat <<'PHP'\n") != 1 \
            or sl.count("\nPHP\n)\"\n") != 1:
        raise SystemExit("PART ME: the slice from the caught-error paragraph to MS_PHP's comment is not ME_PHP and me_php alone")
    doc.between(CAUGHT_107, MS_COMMENT, NEW_PARAS + MS_COMMENT, keep_ends=False,
                why="QD20: the plugin.log half retired (ME_PHP, me_php); ME-CA2's two described")

    # ── ME2_JOBS and the variables ──
    doc.sub('ME2_JOBS="event_processor ai_reply wa_watchdog customer_reminders quote_chase ai_media offers_send"   # ME-CA2\'s seven\n',
            'ME2_JOBS="' + " ".join(j for j, *_ in ME2) + '"   # ME-CA2\'s two (root docs/77 §QF.15.3 QD20), each on a line of its own\n',
            why="ME2_JOBS: QD20")
    doc.sub('ME_LOG=""; ME_LOG_ERR=""; ME_LOG_WHY=""; ME_NY_AT=""; ME_NY_SAY=""\n', 'ME_NY_AT=""; ME_NY_SAY=""\n',
            why="ME_LOG* retire with the plugin.log half (QD20)")
    doc.sub("# me_sched — MS_PHP's line for ME-CA1's four and ME-CA2's seven (the job lists are plain words, split on purpose)\n",
            "# me_sched — MS_PHP's line for ME-CA1's four and ME-CA2's two (the job lists are plain words, split on purpose)\n",
            why="me_sched's comment")

    # ── me_log retires; me_clause becomes the fixed clause ──
    sl = region(doc, ME_LOG_HEAD, ME_SAY_HEAD)
    if set(re.findall(r"^([a-z_0-9]+)\(\) \{", sl, re.M)) != {"me_log", "me_clause"}:
        raise SystemExit("PART ME: the slice from me_log to me_say's comment is not me_log and me_clause alone")
    doc.between(ME_LOG_HEAD, ME_SAY_HEAD, ME_CLAUSE + ME_SAY_HEAD, keep_ends=False,
                why="QD20: me_log retired; me_clause the fixed clause")

    # ── me_ca2: each entry on its own line (QD20) ──
    sl = region(doc, ME_CA2_HEAD, ME_CA1_HEAD)
    if set(re.findall(r"^([a-z_0-9]+)\(\) \{", sl, re.M)) != {"me_ca2"}:
        raise SystemExit("PART ME: the slice from me_ca2's comment to me_ca1's is not me_ca2 alone")
    doc.between(ME_CA2_HEAD, ME_CA1_HEAD, ME_CA2 + ME_CA1_HEAD, keep_ends=False, why="me_ca2: each entry its own line (QD20)")

    # ── me_ca1: the plugin.log reading goes ──
    doc.sub('  local w cu s v l b bound t0 end first r n polled=""\n', '  local cu s v l b bound t0 end first r n polled=""\n',
            why="me_ca1: no log path (QD20)")
    doc.sub('  w="$IN_CONTAINER/data/plugin.log"\n', "", why="me_ca1: no log path (QD20)")
    doc.sub('  me_log "$w" "$cu"\n', "", why="me_ca1: no plugin.log reading (QD20)")

    # ── stage R's heading ──
    doc.sub(STAGE_R_107, STAGE_R_108, why="stage R's ME heading (QD20)")

    # ── results ──
    for f in ["me_ca1", "me_ca2", "me_sched", "me_judge", "me_after_poll", "me_clause", "me_say", "me_entry", "me_entries",
              "me_num"]:
        doc.must(f + "() {", 1, why=f"{f} defined once")
    doc.must('MS_PHP="$(cat <<\'PHP\'', 1)
    doc.must("me_ca1\n", 1, why="stage R calls me_ca1 once")
    doc.must('  me_ca2 "$s" "$cu"\n', 1)
    doc.must('notyet "ME-CA1 NOT YET', 1)
    doc.must("notyet ", 1, why="notyet called once, by ME-CA1 (its definition reads notyet())")
    doc.must('notyet "ME-CA1 NOT YET — $why$w; $c; run it again after $ME_NY_AT"', 1, why="partZ's NOTYET_CALL, unchanged")
    doc.must('  c="$(me_clause)"; n="$(kv "$s" newest)"\n', 1, why="me_say still ends each verdict line with the clause")
    doc.must("ME-CA1 NOT ESTABLISHED — ", 2, why="partZ's Z12 count: me_say's and me_ca1's, no more")
    doc.must('ME_JOBS="' + " ".join(ME_JOBS) + '"', 1)
    doc.must('ME2_JOBS="ai_reply inbound_mail"', 1)
    doc.must("$ME_JOBS $ME2_JOBS", 1, why="me_sched reads both lists in the one read")
    doc.must("' slow_jobs=', $est ? $slow : 'NOT-ESTABLISHED';", 1, why="QF-N5 gated by partSA (QD19), which runs first")
    if doc.t.count("${ME_NY_SAY:-ME-CA1 above}") != 1 or doc.t.count("ME_NY_AT=\"$(utc_of \"$at\")\"") != 1:
        raise SystemExit("PART ME: ME_NY_SAY / ME_NY_AT are not set once and read once")
    for s in ("ME_PHP", "me_php", "me_log", "ME_LOG", "29 more entries", "a death 5.18.107 did not cause", "ME-CA2's seven",
              "seven other entries", "plugin.log counted", "5.18.107, ME-CA1 and ME-CA2", "where QF-N5 reads them",
              "' slow_jobs=', $lr === 'read' ? $slow : 'NOT-ESTABLISHED'"):
        doc.mustnot(s, why="5.18.107's ME wording, or the retired plugin.log half")
    reg = region(doc, head, '  me_ca2 "$s" "$cu"\n}\n') + region(doc, STAGE_R_108, STAGE_R_108)
    for s in ("seven other", "caught-error", "OfferSender", "OfferAudience", "event_processor", "plugin.log count carried",
              "where the master cron's own lines go", "root docs/76 §T.6, §W.7) ─"):
        if s in reg:
            raise SystemExit(f"PART ME: {s!r} is left in the ME region")
