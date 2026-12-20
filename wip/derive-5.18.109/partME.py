# Part ME — after the copy, and --after-only (root docs/81 §R.6.3 RD18; §R.6.5 RVC-11). Carried from
# wip/derive-5.18.108/partME.py, whose edits are spent (they turned 5.18.107's text into 5.18.108's); its Git assertions
# are reused, re-pointed (wip/derive-5.18.109/MAP.md, partME; CRITIC.md RVC-11):
#   ME-CA1 is carried as it is — MS_PHP, me_sched, me_judge, me_after_poll, me_say, me_entry, me_entries, me_num, the poll
#   and its bound, ME_JOBS, the NOT YET state. cron/master.php is the same file at 3767406 and at the pin, and its strings,
#   order and intervals are re-asserted there; the four follow-up scripts each load lib/FollowUpPolicy.php, which 5.18.109
#   changes with cron/followup_run.php (asserted), so ME-CA1 judges code this release changes (RD18).
#   ME-CA2 — 5.18.108's two (ai_reply and inbound_mail, each reaching lib/DishNetAiBrain.php, changed again), carried
#   (RD18), and customer_reminders (RVC-11): cron/customer_reminders.php loads and runs lib/WinBack.php, which 5.18.109
#   changes — off, its win-back returns before any uCRM request. FAIL-only like the two; master runs it once a day at its
#   first cycle between run_hour 9 and run_until 17 (local), so until then its "not started since the copy" is a note
#   that names that window. Each asserted from Git with its entry in master's table.
#   5.18.108's ME2_107 retirement assertion goes: nothing retires now (two of 5.18.107's seven files are in 5.18.109's delta).
# Edits: the block's head line, the ME-CA1 and ME-CA2 paragraphs, ME2_JOBS, me_ca2's reasons and its customer_reminders
# note, stage R's heading. Anchors are 5.18.108's own text (§R.6.1).
import re, textwrap
from d109lib import git, sha_at

ME_HEAD_108 = "# ── 5.18.108: master's own record after the copy (ME-CA1 carried; ME-CA2's two, root docs/77 §QF.15.3 QD20) ────────────"
ME_HEAD_PREFIX = "# ── 5.18.109: master's own record after the copy (ME-CA1 carried; ME-CA2's three, root docs/81 RD18, RVC-11) "
ME_JOBS = ["followup_close", "followup_scan", "followup_run", "followup_send"]
ME_INTERVALS = {"followup_close": 600, "followup_scan": 600, "followup_run": 600, "followup_send": 300}
FOLLOWUP_POLICY = "lib/FollowUpPolicy.php"
# ME-CA2's three — the entry, its script as master's table names it (a regex), the script's path, the require chain to
# the changed file (each link one line of the file named, asserted at the pin), and the files 5.18.109 changes
ME2 = [("ai_reply", r"dirname\(__DIR__\) \. '/run_worker\.php'", "run_worker.php",
        [("run_worker.php", "require_once __DIR__ . '/workers/AiReplyWorker.php';"),
         ("workers/AiReplyWorker.php", "        require_once $root . '/lib/DishNetAiBrain.php';")],
        ["workers/AiReplyWorker.php", "lib/DishNetAiBrain.php"]),
       ("inbound_mail", r"__DIR__ \. '/inbound_mail\.php'", "cron/inbound_mail.php",
        [("cron/inbound_mail.php", "require_once $pluginRoot . '/lib/DishNetAiBrain.php';")],
        ["lib/DishNetAiBrain.php"]),
       ("customer_reminders", r"__DIR__ \. '/customer_reminders\.php'", "cron/customer_reminders.php",
        [("cron/customer_reminders.php", "require_once dirname(__DIR__) . '/lib/WinBack.php';"),
         ("cron/customer_reminders.php", "    $w = (new WinBack($crm, $notify, $store, 'log_msg_customer_reminders', $config, $dataDir))->run($today);")],
        ["lib/WinBack.php"])]
CR_ENTRY = "    'customer_reminders' => ['interval' => 86400, 'run_hour' => 9, 'run_until' => 17, 'gate' => 'reminders', 'script' => __DIR__ . '/customer_reminders.php'],"
MASTER_LOG = "function master_log(string $msg): void\n{\n    echo '[' . date('Y-m-d H:i:s') . '] [master] ' . $msg . \"\\n\";\n}\n"

ME_CA1_108 = ("#   ME-CA1, the four follow-up jobs (followup_close, followup_scan, followup_run, followup_send) — each loads\n"
              "#   lib/FollowUpPolicy.php, which 5.18.108 changes, as it changes cron/followup_run.php; cron/master.php is the same file\n"
              "#   at 771a3c1 and at the pin. Master dispatches all four whether or not followup_enabled is on — they return early\n"
              "#   inside — so PASS does not depend on that setting:\n")
ME_CA1_109 = ("#   ME-CA1, the four follow-up jobs (followup_close, followup_scan, followup_run, followup_send) — each loads\n"
              "#   lib/FollowUpPolicy.php, which 5.18.109 changes, as it changes cron/followup_run.php; cron/master.php is the same file\n"
              "#   at 3767406 and at the pin (root docs/81 §R.6.3 RD18). Master dispatches all four whether or not followup_enabled is\n"
              "#   on — they return early inside — so PASS does not depend on that setting:\n")
PARAS_FIRST = "#   Errors master caught are not judged: master's try/catch records duration_ms 0 or more for a job that threw, so a\n"
PARAS_LAST = "#   correct deploy. 5.18.107's seven went with their list: of their files, 5.18.108 changes only the worker's.\n"
PARAS_109 = r"""#   Errors master caught are not judged: master's try/catch records duration_ms 0 or more for a job that threw, so a
#   caught throw reads PASS, and every ME-CA1 verdict line ends by saying so (me_clause). 5.18.106's plugin.log count,
#   which 5.18.107 carried to judge them, is retired (root docs/77 §QF.15.3 QD20): master writes no line there —
#   cron/master.php's master_log() only echoes (derive109.py asserts it at the pin) — and its positive control held on
#   none of this host's runs (NOT ESTABLISHED on 22 and 23 Nov, 0 [master] lines on 30 Nov).
""" + "\n".join(textwrap.wrap(
    "ME-CA2, in the same read and in both modes, FAIL-only, each entry on a line of its own: 5.18.108's two (root "
    "docs/77 §QF.15.3 QD20; carried by root docs/81 §R.6.3 RD18), the entries that load lib/DishNetAiBrain.php, which "
    "5.18.109 changes — ai_reply (run_worker.php, which loads workers/AiReplyWorker.php, changed too, and the brain "
    "through it) and inbound_mail (cron/inbound_mail.php) — and, since 5.18.109 (root docs/81 §R.6.5 RVC-11), "
    "customer_reminders (cron/customer_reminders.php, which loads and runs lib/WinBack.php, changed: off, its win-back "
    "makes no uCRM request). Master runs customer_reminders once a day, at its first cycle between run_hour 9 and "
    "run_until 17 (local time), so until that run comes its \"not started since the copy\" is a note that says so. FAIL "
    "when one is exactly (L, -1), L later than COPY_AT, and an entry is later than L; every other reading is a note — no "
    "poll and no NOT YET. Every other entry that may load a file 5.18.109 changes is left out (known limits; no count is "
    "claimed, since a static reading of the requires over-counts): a death 5.18.109 did not cause would roll back a "
    "correct deploy.", width=120, initial_indent="#   ", subsequent_indent="#   ", break_long_words=False,
    break_on_hyphens=False)) + "\n"
ME2_JOBS_108 = 'ME2_JOBS="ai_reply inbound_mail"   # ME-CA2\'s two (root docs/77 §QF.15.3 QD20), each on a line of its own\n'
ME2_JOBS_109 = ('ME2_JOBS="ai_reply inbound_mail customer_reminders"   # ME-CA2\'s three — 5.18.108\'s two (QD20, carried by root '
                'docs/81 §R.6.3 RD18) and customer_reminders (§R.6.5 RVC-11) — each on a line of its own\n')
WHY_108 = ('      inbound_mail) why="cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by $EXPECTED_VERSION" ;;\n')
WHY_109 = ('      inbound_mail) why="cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by $EXPECTED_VERSION" ;;\n'
           '      customer_reminders) why="cron/customer_reminders.php, which loads and runs lib/WinBack.php, changed by $EXPECTED_VERSION" ;;\n')
NOTSTARTED_108 = '    elif [ "$l" -le "$cu" ]; then note "ME-CA2 $j ($why): not started since the copy — $(me_entry "$s" "$j"); FAIL-only, a note"\n'
NOTSTARTED_109 = ('    elif [ "$l" -le "$cu" ]; then note "ME-CA2 $j ($why): not started since the copy — $(me_entry "$s" "$j")$( [ "$j" = "customer_reminders" ] && echo "; master runs it once a day, at its first cycle between 09:00 and 17:00 local time (run_hour and run_until; reminder_hour and reminder_until_hour override them), so its run after the copy may not have come yet"); FAIL-only, a note"\n')
STAGE_R_108 = ("# ME-CA1 — 5.18.107 (root docs/76 §T.6, §W.7), carried — and ME-CA2 — its two since 5.18.108 (root docs/77 §QF.15.3\n"
               "# QD20) — after the copy: master's own record (master_schedule, read-only, in the live store) — the four follow-up jobs\n"
               "# PASS, FAIL or NOT YET (in --after-only, a poll for master's next cycle); ai_reply and inbound_mail FAIL-only, each on a\n"
               "# line of its own. Errors master caught are not judged: 5.18.106's plugin.log count is retired (QD20). Reports; never\n"
               "# stops.\n"
               "hdr \"R. Master's own record after the copy (ME-CA1, 5.18.107's, carried; ME-CA2 on ai_reply and inbound_mail, $EXPECTED_VERSION's; read-only — master_schedule read, never a line)\"\n")
STAGE_R_109 = ("# ME-CA1 — 5.18.107 (root docs/76 §T.6, §W.7), carried — and ME-CA2 — its two since 5.18.108 (root docs/77 §QF.15.3\n"
               "# QD20; carried by root docs/81 §R.6.3 RD18) and customer_reminders since 5.18.109 (§R.6.5 RVC-11) — after the copy:\n"
               "# master's own record (master_schedule, read-only, in the live store) — the four follow-up jobs PASS, FAIL or NOT YET\n"
               "# (in --after-only, a poll for master's next cycle); ai_reply, inbound_mail and customer_reminders FAIL-only, each on a\n"
               "# line of its own. Errors master caught are not judged: 5.18.106's plugin.log count is retired (QD20). Reports; never\n"
               "# stops.\n"
               "hdr \"R. Master's own record after the copy (ME-CA1, 5.18.107's, carried; ME-CA2 on ai_reply, inbound_mail and customer_reminders; read-only — master_schedule read, never a line)\"\n")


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
    d109 = set(changed) | set(added)
    if (ctx["v_old"], ctx["v_new"]) != ("5.18.108", "5.18.109") or base[:7] != "3767406":
        raise SystemExit("PART ME: the releases are not 5.18.108 → 5.18.109 on 3767406 — the texts below name them")
    show = lambda c, p: git(repo, "show", f"{c}:{plugin}/{p}").decode()

    # ── master: the same file at 3767406 and the pin; its record as ME-CA1 reads it (carried assertions, re-pointed) ──
    if "cron/master.php" in d109 or sha_at(repo, base, f"{plugin}/cron/master.php") != sha_at(repo, pin, f"{plugin}/cron/master.php"):
        raise SystemExit("PART ME: cron/master.php differs between 3767406 and the pin")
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
    if m.count(MASTER_LOG) != 1 or m.count("function master_log(") != 1 or "plugin.log" in m or "PluginLog" in m:
        raise SystemExit("PART ME: cron/master.php's master_log() is not the echo alone, or master names plugin.log")
    if FOLLOWUP_POLICY not in changed or "cron/followup_run.php" not in changed:
        raise SystemExit("PART ME: lib/FollowUpPolicy.php or cron/followup_run.php is not a file 5.18.109 changes")
    for job in ME_JOBS:
        if show(pin, f"cron/{job}.php").count("require_once $pluginRoot . '/lib/FollowUpPolicy.php';") != 1:
            raise SystemExit(f"PART ME: cron/{job}.php does not load lib/FollowUpPolicy.php once at the pin")

    # ── ME-CA2's three, each in master's table with its script, each reaching a changed file ──
    for job, script_rx, script, chain, chg in ME2:
        if not re.search(r"^    '" + job + r"' *=> \['interval' => \d+,.*'script' => " + script_rx + r"\],$", m, re.M):
            raise SystemExit(f"PART ME: ME-CA2's {job} is not in master's table at the pin with the script {script}")
        if chain[0][0] != script:
            raise SystemExit(f"PART ME: ME-CA2's {job}: the chain does not start at its script")
        for f, line in chain:
            if show(pin, f).split("\n").count(line) != 1:
                raise SystemExit(f"PART ME: ME-CA2's {job}: {f} does not hold, once, the line {line.strip()!r}")
        for f in chg:
            if f not in changed:
                raise SystemExit(f"PART ME: ME-CA2's {job}: {f} is not a file 5.18.109 changes")
    # customer_reminders: daily, its first cycle between 09:00 and 17:00 (the note's words), in master and in its script
    if m.split("\n").count(CR_ENTRY) != 1 or "cron/customer_reminders.php" in d109:
        raise SystemExit("PART ME: master's customer_reminders entry is not daily, run_hour 9, run_until 17, once — or its script changes")

    # ── the block: the head line, ME-CA1's paragraph, the caught-error and ME-CA2 paragraphs ──
    if len(ME_HEAD_108) - len(ME_HEAD_PREFIX) < 3:
        raise SystemExit("PART ME: the new head line is longer than the old one")
    head = ME_HEAD_PREFIX + "─" * (len(ME_HEAD_108) - len(ME_HEAD_PREFIX))
    doc.sub(ME_HEAD_108 + "\n", head + "\n", why="ME block's head")
    doc.sub(ME_CA1_108, ME_CA1_109, why="ME-CA1's paragraph: 5.18.109 and 3767406")
    sl = region(doc, PARAS_FIRST, PARAS_LAST)
    if sl.count("\n") != 12 or re.search(r"^[a-z_0-9]+\(\) \{", sl, re.M):
        raise SystemExit("PART ME: the caught-error and ME-CA2 paragraphs are not 5.18.108's twelve comment lines")
    doc.between(PARAS_FIRST, PARAS_LAST, PARAS_109, keep_ends=False, why="the caught-error and ME-CA2 paragraphs")
    for ln in PARAS_109.rstrip("\n").split("\n"):
        if len(ln) > 120:
            raise SystemExit(f"PART ME: a paragraph line is longer than 120 characters: {ln[:60]!r}")
    doc.must(PARAS_109 + "# MS_PHP — ME-CA1's and ME-CA2's read of master's own record:", 1, why="the paragraphs end on MS_PHP's comment")

    # ── ME2_JOBS; me_ca2's reasons and customer_reminders' note ──
    doc.sub(ME2_JOBS_108, ME2_JOBS_109, why="ME2_JOBS: customer_reminders (RVC-11)")
    doc.sub("# me_sched — MS_PHP's line for ME-CA1's four and ME-CA2's two (the job lists are plain words, split on purpose)\n",
            "# me_sched — MS_PHP's line for ME-CA1's four and ME-CA2's three (the job lists are plain words, split on purpose)\n",
            why="me_sched's comment")
    sl = region(doc, "# me_ca2 LINE COPYUNIX — ME-CA2 on ME-CA1's read (root docs/77 §QF.15.3 QD20): each of ME2_JOBS on a line of its own,\n",
                "  return 0\n}\n")
    if set(re.findall(r"^([a-z_0-9]+)\(\) \{", sl, re.M)) != {"me_ca2"}:
        raise SystemExit("PART ME: me_ca2's region is not me_ca2 alone")
    doc.sub("# me_ca2 LINE COPYUNIX — ME-CA2 on ME-CA1's read (root docs/77 §QF.15.3 QD20): each of ME2_JOBS on a line of its own,\n",
            "# me_ca2 LINE COPYUNIX — ME-CA2 on ME-CA1's read (root docs/77 §QF.15.3 QD20; root docs/81 RD18, RVC-11): each of\n"
            "# ME2_JOBS on a line of its own,\n", why="me_ca2's comment")
    doc.sub(WHY_108, WHY_109, why="me_ca2: customer_reminders' reason")
    doc.sub(NOTSTARTED_108, NOTSTARTED_109, why="me_ca2: customer_reminders' daily window, in its note")

    # ── stage R's heading ──
    doc.sub(STAGE_R_108, STAGE_R_109, why="stage R's ME heading")

    # ── results ──
    for f in ["me_ca1", "me_ca2", "me_sched", "me_judge", "me_after_poll", "me_clause", "me_say", "me_entry", "me_entries",
              "me_num"]:
        doc.must(f + "() {", 1, why=f"{f} defined once")
    doc.must('MS_PHP="$(cat <<\'PHP\'', 1)
    doc.must("me_ca1\n", 1, why="stage R calls me_ca1 once")
    doc.must('  me_ca2 "$s" "$cu"\n', 1)
    doc.must("notyet ", 1, why="notyet called once, by ME-CA1")
    doc.must('notyet "ME-CA1 NOT YET — $why$w; $c; run it again after $ME_NY_AT"', 1, why="partZ's NOTYET_CALL, unchanged")
    doc.must("ME-CA1 NOT ESTABLISHED — ", 2, why="partZ's Z12 count: me_say's and me_ca1's, no more")
    doc.must('ME_JOBS="' + " ".join(ME_JOBS) + '"', 1)
    doc.must('ME2_JOBS="ai_reply inbound_mail customer_reminders"', 1)
    doc.must("$ME_JOBS $ME2_JOBS", 1, why="me_sched reads both lists in the one read")
    for s in ("which 5.18.108 changes, as it changes", "at 771a3c1 and at the pin. Master dispatches", "derive108.py asserts it at the pin", "a death 5.18.108 did not cause",
              "5.18.107's seven went with their list", "ME-CA2's two (", "ME-CA2 on ai_reply and inbound_mail, $EXPECTED_VERSION's",
              "ai_reply and inbound_mail FAIL-only", "ME_PHP", "me_php", "me_log", "ME_LOG"):
        doc.mustnot(s, why="5.18.108's ME wording, or the retired plugin.log half")
