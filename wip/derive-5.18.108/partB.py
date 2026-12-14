# Part B — the carried checks re-asserted from Git (root docs/77 §QF.15.1): assertions first, few edits, each saying why.
# Carried from wip/derive-5.18.107/partB.py, whose edits are spent (they turned 5.18.106's words into 5.18.107's); what is
# reused is its Git assertions, re-pointed (wip/derive-5.18.108/MAP.md, partB). Runs after partA (it reads ctx's delta and
# kept list):
#   B1 the carried migrations: 089–091 (MIG104_SUMS) and, since 5.18.107, 092 (MIG107_SUMS; QD3, QD9 — the names stay) the
#      same files at 771a3c1 and at the pin, by sha256 and md5, each kept by sha256; 088 and 087 the reviewed ones in both
#      commits. 5.18.108 adds and changes no migration. Edits: A0's comment on the pinned lists carries 5.18.108's counts;
#      A0's ok line says no migration and names what 5.18.108 keeps and what it changes.
#   B2 cron/master.php: one file at bf29cbd, 771a3c1 and the pin; the lock test, main.php and the auto-pull test the pinned
#      ones in both commits. Edits: the comments that said 5.18.105–5.18.107 keep master add 5.18.108.
#   B3 the event processor: cron/event_processor.php and lib/NotificationService.php are kept (5.18.108 changes neither),
#      and the live code, the pin and the rollback carry one line, 771a3c1's (wa.no_ai_alert among Uganda's): EP_BASE_LIST
#      retires and RB greps EP_PIN_LIST, as before 5.18.107. But the files the processor loads include lib/AlertService.php
#      and lib/FollowUpPolicy.php, which 5.18.108 changes (its require closure, computed here from Git), so its signatures
#      and the assistant-off probe's values are MEASURED on the release commit (wip/derive-5.18.108/measure108.sh, with
#      771a3c1 as its control) — the same values, which A6, R13 and RB now expect of the live code, the pin and the rollback
#      alike: Uganda leaves the alert for its worker (EP_NOAI_PIN_UG), South Sudan settles it done as unknown
#      (EP_NOAI_DONE). The B2 and P90 probes' require closures touch no file of the delta: their values carry by identity.
#   B4 QF-G3's hooks: QF_HOOKS re-read at the pin, as QF-G3's own reader counts them; unchanged (lib/AlertService.php, a
#      hook file, changes: recordAlert still 1, and 1 in sendTo).
#   B5 the text pins in files 5.18.108 changes: the bank menu block, OF_NAV_SHA, R6's N_IR, N_SW and N_PR, the TN lines —
#      each computed by the script's own reader, re-implemented here; and the sweep (MAP partB "Added"): every literal
#      grep of "$DEST/<file>" on a file of the delta is read at the commit it judges — the pin after the copy, 771a3c1
#      for the live code and after a rollback — and must hold there. Found by it, re-pointed: R6's two 5.18.89 hand-over
#      lines (lib/Handover.php's call now passes the hand-over's key, lib/AlertService.php's handover() takes it).
#   B6 T1 and T4: their tests and every file T1 reads unchanged and outside the delta; their counts MEASURED on the release
#      commit (measure108.sh, as above). Edits: comments.
#   B7 Q-G1 and Q-CA1: their texts name what 5.18.108 keeps; Q-CA1 reads the installed catalogue's item, fee and kit
#      counts — the pin's, from Git — so that 5.18.108's two fee items are shown installed, not only that the file decodes.
import re, hashlib, subprocess, json, os.path
from d108lib import git, sha_at, md5_at

MIGS = ["migrations/089_quote_followups.sql", "migrations/090_wa_voice.sql", "migrations/091_wa_offers.sql"]
MIG107 = "migrations/092_wa_no_ai.sql"
EP_FILES = ["cron/event_processor.php", "lib/NotificationService.php"]
T1_READS_KEPT = ["lib/CashbookService.php", "lib/ConfigVault.php", "lib/TenantProfile.php", "lib/SqliteStore.php"]
T1_READS_OUT = ["lib/StoreInterface.php"]
KEPT_NAMED = ["lib/QuoteOrganization.php", "lib/TenantProfile.php", "lib/QuoteTaxLine.php", "cron/master.php",
              "lib/SalesFollowupChecks.php", "lib/MigrationRunner.php", "cron/event_processor.php",
              "lib/NotificationService.php", "tools/sales_followup.php", "lib/SalesFollowupLadder.php", "evo_webhook.php",
              "cron/wa_watchdog.php", "cron_quote_wa.php", "includes/post/post_cashbook.php", "lib/PluginLog.php",
              "tools/sales_followup_report.php", MIG107]
CHANGED_NAMED = ["webhook.php", "lib/PublicPriceFeed.php", "lib/AlertService.php", "lib/Handover.php",
                 "cron/followup_run.php", "lib/FollowUpPolicy.php"]
EP_LINE = "$_epWorkerOwned = $_epUg ? ['ai.reply', 'ai.media', 'ai.voice_ack', 'crm.lead.sync', 'wa.no_ai_alert'] : ['ai.reply'];"
UG = "crm.lead.sync=pending/0 ai.reply=pending/0 ai.media=pending/0 wa.escalation=done/0 install.ready=done/0+unknown"
SS = "crm.lead.sync=done/0+unknown ai.reply=pending/0 ai.media=done/0+unknown wa.escalation=done/0+unknown install.ready=done/0+unknown"
EP_DEFAULT = '[["crm.lead.sync", 5], ["ai.reply", 3], ["ai.media", 3], ["wa.escalation", 2], ["install.ready", 5]]'
# the probes' own lib lists, as the source's EP_PHP, B2_PHP and P90_PHP require them (asserted on the source's text)
EP_LIBS = ["bootstrap_data", "StoreInterface", "JsonStore", "SqliteStore", "EventBus"]
B2_LIBS = ["bootstrap_data", "StoreInterface", "JsonStore", "SqliteStore", "StaffJobsGate", "ChannelRegistry",
           "LeadVisibility", "OwnedNumberHold", "SalesNumbersAdmin"]
P90_LIBS = ["bootstrap_data", "StoreInterface", "JsonStore", "SqliteStore", "StaffJobsGate", "ChannelRegistry",
            "EvolutionApiService", "AutomationPolicy"]
# the nine ep_run calls without a third argument, on their five lines, byte for byte (the probes' calls are apart)
EP_CALL_LINES = [
    ('    SS_LIVE="$(ep_run "$IN_CONTAINER" south-sudan)"; SS_PIN="$(ep_run "$PIN_ROOT" south-sudan)"', 2),
    ('    UG_LIVE="$(ep_run "$IN_CONTAINER" uganda)"; UG_PIN="$(ep_run "$PIN_ROOT" uganda)"; B2_PIN="$(b2_run "$PIN_ROOT")"; P90_PIN="$(p90_run "$PIN_ROOT")"', 2),
    ('UG_NOW="$(ep_run "$IN_CONTAINER" uganda)"; SS_NOW="$(ep_run "$IN_CONTAINER" south-sudan)"', 2),
    ('if [ -n "$CHK_OK" ]; then SS_BASE="$(ep_run "$BASE_ROOT" south-sudan)"; else SS_BASE="?nocode"; fi', 1),
    ('EP_RB_UG="$(ep_run "$IN_CONTAINER" uganda)"; EP_RB_SS="$(ep_run "$IN_CONTAINER" south-sudan)"', 2),
]
# Values measured on the release commit, never read off Git (QD23; 5.18.107's §T.15 M0): each with its source. They
# stand for the pin only while MEASURED_ON's tree, outside tests/ (T1's and T4's own files and the fixtures counted in),
# is the pin's; otherwise each reads "expected" and the driver refuses to write the committed script.
MEASURED_ON = "37674067984649cbadd906f8f27d03886e3ce207"   # release/5.18.108's cut 3 (the same values as on cut 1, ba8f787)
_PROV = ("wip/derive-5.18.108/measure108.sh on 3767406 (cut 3; its one fixture change put the runtime tree off cut 1's), "
         "PHP 8.3.6 CLI, 14 Dec, the same values as on ba8f787 (cut 1, 11 Dec) — the deploy script's own "
         "EP_PHP, t1_run's and t4_run's commands; its control, 771a3c1, gave the values 5.18.107 measured on it on 27 Nov")
MEASURED = {
    "UG_PIN_SIGNATURE": (UG, "measured", "A6's EP_PHP as Uganda (five events): " + _PROV),
    "EP_NOAI_PIN_UG": ("wa.no_ai_alert=pending/0", "measured", "EP_PHP as Uganda with wa.no_ai_alert:3: " + _PROV),
    "EP_NOAI_DONE": ("wa.no_ai_alert=done/0+unknown", "measured", "EP_PHP as South Sudan with wa.no_ai_alert:3: " + _PROV),
    "T1_SIGNATURE": ("548 passed, 0 failed rc=0", "measured", "T1: " + _PROV),
    "T4_SIGNATURE": ("20 passed, 0 failed, 0 skipped rc=0", "measured", "T4 with --no-mutants against f4b4c96 (5.18.94): "
                     + _PROV),
}


def const(doc, name):
    got = re.findall(rf'(?m)^{name}="([^"]*)"', doc.t)
    if len(got) != 1:
        raise SystemExit(f"PART B: {name} is assigned {len(got)} times")
    return got[0]


def one(repo, plugin, commits, f):
    """The one sha256 a file has in every commit named — or a refusal."""
    s = {sha_at(repo, c, f"{plugin}/{f}") for c in commits}
    if len(s) != 1:
        raise SystemExit(f"PART B: {f} differs between {', '.join(c[:7] for c in commits)}")
    return s.pop()


def lines_of(text):
    ls = text.split("\n")
    return ls[:-1] if text.endswith("\n") else ls


def hooks_count(text, needle, method):
    """QF-G3's reader: a line naming a function opens that method; lines holding the needle are counted in it ('-': all)."""
    if method == "-":
        return sum(1 for l in lines_of(text) if needle in l)
    rx = re.compile(r"^\s*((public|private|protected|static|final|abstract)\s+)*function\s+[A-Za-z_][A-Za-z0-9_]*\s*\(")
    cur, n = None, 0
    for l in lines_of(text):
        if rx.match(l):
            cur = re.sub(r"\s*\(.*", "", re.sub(r"^.*function\s+", "", l))
        if needle in l and cur == method:
            n += 1
    return n


def bk_block(text):
    """bk3_check's block: from the line starting '<?php // 5.18.97 ' to the first '<?php endif; ?>' (both kept)."""
    out, on = [], False
    for l in lines_of(text):
        if not on and re.match(r"^<\?php // 5\.18\.97 ", l):
            on = True
        if on:
            out.append(l)
            if l == "<?php endif; ?>":
                break
    return out


def of_block(text):
    """of_nav_block: from '<?php /* 5.18.104 (root docs/73 …): WhatsApp offers, Uganda only' to its '<?php endif; ?>'."""
    out, on = [], False
    for l in lines_of(text):
        if not on and l.startswith("<?php /* 5.18.104 (root docs/73 ") and "): WhatsApp offers, Uganda only" in l:
            on = True
        if on:
            out.append(l)
            if l == "<?php endif; ?>":
                break
    return out


def require_closure(show, commit, start):
    """The files a set of PHP files reaches through require/include __DIR__ . '…', transitively, at one commit."""
    rx = re.compile(r"""(?:require|include)(?:_once)?\s*\(?\s*(__DIR__|dirname\(__DIR__\)|\$pluginDir|\$root)\s*\.\s*['"]([^'"]+)['"]""")
    seen, readable, todo = set(), set(), list(start)
    while todo:
        f = todo.pop()
        if f in seen:
            continue
        try:
            t = show(commit, f)
        except subprocess.CalledProcessError:
            seen.add(f)             # a path only a fallback names (lib/lib/bootstrap_data.php): nothing to read
            continue
        seen.add(f)
        readable.add(f)
        for m in rx.finditer(t):     # __DIR__: the file's folder; dirname(__DIR__): its parent; $pluginDir, $root: the plugin's
            d = {"__DIR__": os.path.dirname(f), "dirname(__DIR__)": os.path.dirname(os.path.dirname(f))}.get(m.group(1), "")
            todo.append(os.path.normpath(os.path.join(d, m.group(2).lstrip("/"))))
    return readable


def bash_literal(lit):
    """A bash word in single or double quotes, as the shell hands it to grep (no variable may be left in it)."""
    if lit[0] == "'":
        return lit[1:-1]
    body = lit[1:-1]
    if re.search(r'(?<!\\)\$', body) or "`" in body:
        return None
    return re.sub(r"\\([$\"\\`])", r"\1", body)


GREP_RX = re.compile(r"""grep -(q?x?c?)F (?:-- )?('[^']*'|"(?:[^"\\]|\\.)*") "\$DEST/([A-Za-z0-9_./-]+)"( 2>/dev/null)?""")


def grep_sweep(doc, show, base, pin, delta):
    """Every literal grep of an installed file of the delta: (line number, file, judged at, polarity or count, needle,
    count at base, count at pin, holds)."""
    out = []
    for no, line in enumerate(doc.t.split("\n"), 1):
        for m in GREP_RX.finditer(line):
            flags, lit, f, _ = m.groups()
            if f not in delta:
                continue
            needle = bash_literal(lit)
            if needle is None:
                continue            # a variable in the needle: read by its own check, not this sweep
            rest = line[m.end():]
            if "RB_" in line or re.search(r"\bRB[A-Z]*=", line) or "RB_KEEP" in line:
                at = "base"         # after a rollback: 771a3c1's text
            elif re.search(r"\b(R[0-9]+[a-z]?|CA[0-9]?|VN|LM|Q|OF|BK)_BAD\b", line):
                at = "pin"          # after the copy
            elif re.search(r"\bA[0-9]+[a-z]?_BAD\b", line):
                at = "base"         # stage A: the live code
            else:
                at = "either"
            if "c" in flags:
                cm = re.search(r'\)" = "([0-9]+)" \]', rest)
                if not cm:
                    raise SystemExit(f"PART B: a counting grep at line {no} has no count to compare: {line[:100]!r}")
                want = ("count", int(cm.group(1)))
            elif re.match(r"\s*&&\s+[A-Z][A-Z0-9_]*=", rest):
                want = ("absent", 0)
            else:
                want = ("present", 1)
            cnt = {}
            for c in (base, pin):
                ls = show(c, f).split("\n")
                cnt[c] = sum(1 for l in ls if (l == needle if "x" in flags else needle in l))
            ok = lambda n: (n == want[1]) if want[0] in ("count", "absent") else (n >= 1)
            holds = ok(cnt[base]) if at == "base" else ok(cnt[pin]) if at == "pin" else (ok(cnt[base]) and ok(cnt[pin]))
            out.append((no, f, at, want, needle, cnt[base], cnt[pin], holds))
    return out


def apply(doc, ctx):
    repo, plugin, base, pin = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"]
    added, changed, kept, base106 = ctx["added"], ctx["changed"], ctx["kept"], ctx["base106"]
    d108 = set(added) | set(changed)
    n_a, n_c, n_k, n_pin = ctx["n_added"], ctx["n_changed"], ctx["n_kept"], ctx["n_pin"]
    show = lambda c, f: git(repo, "show", f"{c}:{plugin}/{f}").decode()

    # ── MEASURED: they stand for the pin only while MEASURED_ON's tree outside tests/ is the pin's ──
    t1, t4 = const(doc, "T1_TEST"), const(doc, "T4_TEST")
    def runtime_tree(c):
        rows = git(repo, "ls-tree", "-r", c, "--", plugin).decode().split("\n")
        keep = []
        for r in rows:
            if not r:
                continue
            meta, path = r.split("\t", 1)
            rel = path[len(plugin) + 1:]
            if rel.startswith("tests/") and rel not in (t1, t4) and not rel.startswith("tests/fixtures/"):
                continue
            keep.append((rel, meta.split()[2]))
        return keep
    same = subprocess.run(["git", "-C", repo, "cat-file", "-e", MEASURED_ON + "^{commit}"], capture_output=True).returncode == 0 \
        and runtime_tree(MEASURED_ON) == runtime_tree(pin)
    meas = {k: (v, st if same else "expected", why if same else f"{why} — but the pin's runtime tree is not {MEASURED_ON[:7]}'s: "
                "re-run measure108.sh on the pin") for k, (v, st, why) in MEASURED.items()}
    ctx.setdefault("measured", {}).update(meas)

    # ── B1 — the carried migrations: 089–092, 088 and 087 the reviewed files in both release commits ──
    def sums_block(name):
        head = name + "=\"$(cat <<'SUMS'\n"
        if doc.t.count(head) != 1:
            raise SystemExit(f"PART B: {name} is not found once")
        return doc.t[doc.t.index(head) + len(head):].split("\nSUMS\n", 1)[0].split("\n")
    for name, files, nkey, lastkey in (("MIG104_SUMS", MIGS, "MIG104_N", "MIG104"), ("MIG107_SUMS", [MIG107], "MIG107_N", "MIG107")):
        seen = []
        for ln in sums_block(name):
            s, m5, f = ln.split()
            for c in (base, pin):
                if sha_at(repo, c, f"{plugin}/{f}") != s or md5_at(repo, c, f"{plugin}/{f}") != m5:
                    raise SystemExit(f"PART B: {f} at {c[:7]} is not {name}' file (sha256 and md5)")
            if f not in kept or f in d108:
                raise SystemExit(f"PART B: {f} is not in the kept list")
            seen.append((f, m5))
        last = re.findall(rf'(?m)^{lastkey}_LAST="([^"]+)"; {lastkey}_LAST_MD5="([0-9a-f]{{32}})"$', doc.t)
        if [f for f, _ in seen] != files or re.findall(rf"(?m)^{nkey}=([0-9]+)$", doc.t) != [str(len(seen))] \
                or last != [(seen[-1][0].split("/")[-1], seen[-1][1])]:
            raise SystemExit(f"PART B: {name}, {nkey} or {lastkey}_LAST is not as Git has them")
    lp = re.findall(r'(?m)^MIG107_LAST_PATH="([^"]+)"; MIG107_SHA="([0-9a-f]{64})"   #', doc.t)
    if lp != [(MIG107, sha_at(repo, pin, f"{plugin}/{MIG107}"))]:
        raise SystemExit("PART B: MIG107_LAST_PATH or MIG107_SHA is not 092 as Git has it at the pin")
    m88, m88s, m88m = const(doc, "MIG88"), const(doc, "MIG88_SHA256"), const(doc, "MIG88_MD5")
    m87, m87s = const(doc, "MIG87"), const(doc, "MIG87_SHA256")
    for c in (base, pin):
        if sha_at(repo, c, f"{plugin}/{m88}") != m88s or md5_at(repo, c, f"{plugin}/{m88}") != m88m:
            raise SystemExit(f"PART B: {m88} at {c[:7]} is not the reviewed one")
        if sha_at(repo, c, f"{plugin}/{m87}") != m87s:
            raise SystemExit(f"PART B: {m87} at {c[:7]} is not the reviewed one")
    k107, p107, c107, a107 = ctx["n107"]
    doc.sub("# 5.18.98: every file of the delta by the sha256 pinned in this script (PIN_SHA256S) — the list is the delta exactly, its\n"
            f"# {p107} files and no other, the {a107} it adds among them — and the {k107} files of 5.18.106 this release must leave\n"
            "# as they are (PREV_KEPT_SHA256S) by theirs, in both release commits: what Q-G1 reads installed before anything changes,\n"
            f"# Q-CA1 after the copy and RB after a rollback. 5.18.99: and every file it changes ({c107}) by the sha256 5.18.106's\n"
            f"# release commit ({base106[:7]}) gives it (PREV_CHANGED_SHA256S; an added file has no such form, and is refused there) —\n",
            "# 5.18.98: every file of the delta by the sha256 pinned in this script (PIN_SHA256S) — the list is the delta exactly, its\n"
            f"# {n_pin} files and no other, the {n_a} it adds among them — and the {n_k} files of 5.18.107 this release must leave\n"
            "# as they are (PREV_KEPT_SHA256S) by theirs, in both release commits: what Q-G1 reads installed before anything changes,\n"
            f"# Q-CA1 after the copy and RB after a rollback. 5.18.99: and every file it changes ({n_c}) by the sha256 5.18.107's\n"
            f"# release commit ({base[:7]}) gives it (PREV_CHANGED_SHA256S; an added file has no such form, and is refused there) —\n",
            why="A0 lists comment")
    for f in KEPT_NAMED:
        if f not in kept or f in d108:
            raise SystemExit(f"PART B: {f} is not kept by 5.18.108 — A0's ok line would be wrong")
    for f in CHANGED_NAMED:
        if f not in changed:
            raise SystemExit(f"PART B: {f} is not changed by 5.18.108 — A0's ok line would be wrong")
    doc.sub("— and one migration added, ${MIG107_LAST} (MIG107_SUMS: its sha256 and md5, added and never modified, its _schema_checks statement 089's byte for byte), with 5.18.104's $MIG104_N, 089–091, the reviewed files at the pin as at $BASELINE_COMMIT: sha256 and md5, MIG104_SUMS);",
            "— and no migration: 5.18.107's ${MIG107_LAST} and 5.18.104's $MIG104_N, 089–091, the reviewed files at the pin as at $BASELINE_COMMIT (sha256 and md5, MIG107_SUMS and MIG104_SUMS);",
            why="A0 ok line: the migrations")
    doc.sub("the quoting files $EXPECTED_VERSION keeps — QuoteOrganization, TenantProfile and PublicPriceFeed among them — master, the switch checks (lib/SalesFollowupChecks.php), the migration runner, 089–091, and 5.18.105's masked log lines that $EXPECTED_VERSION keeps (webhook.php, cron_quote_wa.php, the Cashbook's post handler and the others, PluginLog and the report) unchanged: the same pinned sha256 in both release commits, webhook.php's sign-off line still 5.18.101's (the QS checks); the event processor, NotificationService, the switch tool and its ladder, evo_webhook.php, the watchdog and QuoteTaxLine, which $EXPECTED_VERSION changes, are not among them (root docs/76 §T.2), each new form pinned with the delta;",
            "the quoting files $EXPECTED_VERSION keeps — QuoteOrganization, TenantProfile and QuoteTaxLine among them — master, the switch checks (lib/SalesFollowupChecks.php), the migration runner, 089–092, $BASELINE_VERSION's event processor, NotificationService, the switch tool and its ladder, evo_webhook.php and the watchdog, and 5.18.105's masked log lines that $EXPECTED_VERSION keeps (evo_webhook.php, cron_quote_wa.php, the Cashbook's post handler and the others, PluginLog and the report) unchanged: the same pinned sha256 in both release commits; webhook.php, PublicPriceFeed, AlertService, Handover, the follow-up run and its policy, which $EXPECTED_VERSION changes, are not among them (root docs/77 §QF.15), each new form pinned with the delta, webhook.php's sign-off line still 5.18.101's (the QS checks, read at the pin);",
            why="A0 ok line: what is kept")

    # ── B2 — cron/master.php: 5.18.104's, which 5.18.105 through 5.18.108 keep ──
    master = const(doc, "MASTER")
    m = one(repo, plugin, (base106, base, pin), master)
    if master in d108 or master not in kept:
        raise SystemExit("PART B: cron/master.php is in the delta, or not kept by sha256")
    if const(doc, "MASTER_PIN_SHA256") != m or const(doc, "MASTER_BASE_SHA256") != m or not m.startswith("b59e7ce5"):
        raise SystemExit("PART B: MASTER_PIN_SHA256 or MASTER_BASE_SHA256 is not the master.php Git gives both commits (b59e7ce5…)")
    if one(repo, plugin, (base, pin), const(doc, "LOCK_TEST")) != const(doc, "LOCK_TEST_SHA256"):
        raise SystemExit("PART B: the lock test is not LOCK_TEST_SHA256 in both commits")
    mn = one(repo, plugin, (base, pin), const(doc, "MAIN"))
    if mn != const(doc, "MAIN_PIN_SHA256") or mn != const(doc, "MAIN_BASE_SHA256"):
        raise SystemExit("PART B: main.php is not MAIN_PIN_SHA256 and MAIN_BASE_SHA256 in both commits")
    if one(repo, plugin, (base, pin), const(doc, "AP_TEST")) != const(doc, "AP_TEST_SHA256"):
        raise SystemExit("PART B: the auto-pull test is not AP_TEST_SHA256 in both commits")
    doc.subs([
        ("# 5.18.104's master.php, which 5.18.105, 5.18.106 and 5.18.107 keep byte for byte:",
         "# 5.18.104's master.php, which 5.18.105, 5.18.106, 5.18.107 and 5.18.108 keep byte for byte:"),
        ("# cron/master.php — 5.18.105, 5.18.106 and 5.18.107 keep 5.18.104's byte for byte: 5.18.92's lock, ruling R1's four\n"
         "# jobs last (A0) — so this is the regression: master's lock code and",
         "# cron/master.php — 5.18.105, 5.18.106, 5.18.107 and 5.18.108 keep 5.18.104's byte for byte: 5.18.92's lock, ruling\n"
         "# R1's four jobs last (A0) — so this is the regression: master's lock code and"),
        ("# its auto-pull retired; cron/master.php is 5.18.104's (5.18.92's lock, ruling R1's four jobs last — none of 5.18.105,\n"
         "# 5.18.106 and 5.18.107 changed it),\n",
         "# its auto-pull retired; cron/master.php is 5.18.104's (5.18.92's lock, ruling R1's four jobs last — none of 5.18.105,\n"
         "# 5.18.106, 5.18.107 and 5.18.108 changed it),\n"),
    ], why="master comments")
    doc.must(f'MASTER_PIN_SHA256="{m}"   # 5.18.104\'s master.php, which 5.18.105, 5.18.106, 5.18.107 and 5.18.108 keep byte for byte:', 1)

    # ── B3 — the event processor: one line in all three; the probes' closures; the measured values ──
    for f in EP_FILES:
        if f in d108 or f not in kept:
            raise SystemExit(f"PART B: {f} is changed by 5.18.108, or not kept — B3's reading would be wrong")
    pin_ep, base_ep = show(pin, "cron/event_processor.php"), show(base, "cron/event_processor.php")
    pin_lines = [l for l in lines_of(pin_ep) if l.startswith("$_epWorkerOwned = ")]
    base_lines = [l for l in lines_of(base_ep) if l.startswith("$_epWorkerOwned = ")]
    if base_lines != [EP_LINE] or pin_lines != [EP_LINE]:
        raise SystemExit(f"PART B: the worker-owned lists are not 771a3c1's one line in both commits (base {base_lines}, pin {pin_lines})")
    for c, txt in ((base, base_ep), (pin, pin_ep)):          # A6's text needles, as A6 counts them on the pin's file
        if sum(1 for l in lines_of(txt) if "ai.media" in l) != 2:
            raise SystemExit(f"PART B: {c[:7]}'s event processor does not name ai.media on A6's 2 lines")
    if sum(1 for l in lines_of(pin_ep) if "    $events = $bus->consume(20);" in l) != 1 \
            or sum(1 for l in lines_of(pin_ep) if "    if (empty($events)) return; // nothing to process" in l) != 1 \
            or sum(1 for l in lines_of(pin_ep) if "    $_epUg = StaffJobsGate::applies(" in l) != 1:
        raise SystemExit("PART B: the pin's event processor is not as A6's early-return and country-gate counts read it")
    # the probes' lib lists, as the source requires them; their require closures against the delta
    for v, libs in (("EP_PHP", EP_LIBS), ("B2_PHP", B2_LIBS), ("P90_PHP", P90_LIBS)):
        lit = "    foreach ([" + ", ".join(f'"{l}"' for l in libs) + '] as $l) require_once $root . "/lib/$l.php";\n'
        if doc.t.count(lit) != 1:
            raise SystemExit(f"PART B: {v}'s lib list is not the one partB reads")
    ep_close = require_closure(show, base, [f"lib/{l}.php" for l in EP_LIBS] + ["cron/event_processor.php"])
    ep_moved = sorted(ep_close & d108)
    if ep_moved != ["lib/AlertService.php", "lib/FollowUpPolicy.php"]:
        raise SystemExit(f"PART B: the event processor's require closure meets 5.18.108's delta in {ep_moved}, not AlertService "
                         "and FollowUpPolicy — the comment written below would be wrong")
    for name, libs in (("B2", B2_LIBS), ("P90", P90_LIBS)):
        cl = require_closure(show, base, [f"lib/{l}.php" for l in libs])
        if cl & d108 or len(cl) < len(libs):
            raise SystemExit(f"PART B: the {name} probe's require closure meets 5.18.108's delta ({sorted(cl & d108)}) — "
                             "its signature cannot carry by identity")
        for f in cl:
            if one(repo, plugin, (base, pin), f) is None:
                raise SystemExit(f"PART B: {f} is not one file in both commits")
    doc.must(f'SS_SIGNATURE="{SS}"\n', 1)
    doc.must(f'UG_SIGNATURE="{UG}"\n', 1)
    doc.must(f'UG_PIN_SIGNATURE="{UG}"\n', 1)
    doc.must('EP_NOAI_PIN_UG="wa.no_ai_alert=pending/0"\n', 1)
    doc.must('EP_NOAI_DONE="wa.no_ai_alert=done/0+unknown"\n', 1)
    if (MEASURED["UG_PIN_SIGNATURE"][0], MEASURED["EP_NOAI_PIN_UG"][0], MEASURED["EP_NOAI_DONE"][0]) != \
            (UG, "wa.no_ai_alert=pending/0", "wa.no_ai_alert=done/0+unknown"):
        raise SystemExit("PART B: a measured event-processor value is not the carried one — a change needs its own design "
                         "note before it is written")
    esc = lambda s: s.replace("$", "\\$")
    doc.sub('EP_PIN_LIST="' + esc(EP_LINE) + '"   # the pin\'s line (from Git): A6 and R13, and R6 and VN-CA3 after the copy\n'
            'EP_BASE_LIST="' + esc(EP_LINE.replace(", 'wa.no_ai_alert']", "]")) + '"   # bf29cbd\'s line (from Git): RB after a rollback\n',
            'EP_PIN_LIST="' + esc(EP_LINE) + '"   # the line 771a3c1 and the pin both carry (from Git): A6 and R13, R6 and VN-CA3 after the copy, RB after a rollback\n',
            why="EP_BASE_LIST retires: one line in all three")
    doc.lines_between("# 5.18.107 (root docs/76 §T.2): one probe run of its own for wa.no_ai_alert (EP_PHP's fourth argument), in the",
                      "# on South Sudan, settle it done as unknown (what a rollback does to a queued alert). Read by A6, R13 and RB.",
        "# 5.18.107 (root docs/76 §T.2), kept by 5.18.108: one probe run of its own for wa.no_ai_alert (EP_PHP's fourth\n"
        "# argument), in the signatures' own form — 771a3c1's processor, live, pinned and rolled back to alike, leaves the alert\n"
        "# for its worker on Uganda (EP_NOAI_PIN_UG) and settles it done as unknown on South Sudan (EP_NOAI_DONE). Read by A6,\n"
        "# R13 and RB.", why="the no-AI probe's comment")
    doc.lines_between("# 5.18.105 and 5.18.106 kept cron/event_processor.php and lib/NotificationService.php byte for byte; 5.18.107 changes",
                      "# EP_BASE_LIST bf29cbd's: R13 greps the first after the copy, RB the second after a rollback.",
        "# 5.18.105 and 5.18.106 kept cron/event_processor.php and lib/NotificationService.php byte for byte; 5.18.107 changed\n"
        "# both (root docs/76 §T.2: wa.no_ai_alert joined Uganda's worker-owned list; F-8), and 5.18.108 keeps 5.18.107's byte\n"
        "# for byte. The live code, the pin and the rollback all run 771a3c1's processor — but the files it loads include\n"
        "# lib/AlertService.php and lib/FollowUpPolicy.php, which 5.18.108 changes, so its signatures were measured on the\n"
        "# release commit (root docs/77 §QF.15.3 QD23; wip/derive-5.18.108/measure108.sh, 771a3c1 its control): the same\n"
        "# values — UG_SIGNATURE and UG_PIN_SIGNATURE, its Uganda run, and SS_SIGNATURE, its South Sudan one. EP_PIN_LIST is\n"
        "# the one line all three carry (EP_BASE_LIST retires): A6 and R13 grep it, R6 and VN-CA3 after the copy, RB after a\n"
        "# rollback.", why="event processor comment")
    doc.subs([
        ("# 5.18.104 (root docs/73 §H.3.2), kept by 5.18.105, 5.18.106 and 5.18.107: on Uganda the processor leaves ai.media (and\n",
         "# 5.18.104 (root docs/73 §H.3.2), kept by 5.18.105 through 5.18.108: on Uganda the processor leaves ai.media (and\n"),
        ("# lib/NotificationService.php, which a rollback puts back as bf29cbd has them, so after the rollback it reads 5.18.104's\n"
         "# signatures, as before the deploy: UG_SIGNATURE and SS_SIGNATURE — and settles a queued wa.no_ai_alert done as unknown\n"
         "# on both profiles (EP_NOAI_DONE; root docs/76 §T.2, §T.7).\n",
         "# lib/NotificationService.php, 771a3c1's — the pin's, which 5.18.108 keeps — and the files they load as a rollback puts\n"
         "# them back, so after the rollback it reads 5.18.104's signatures, as before the deploy: UG_SIGNATURE and SS_SIGNATURE —\n"
         "# and leaves a queued wa.no_ai_alert for its worker on Uganda (EP_NOAI_PIN_UG), settling it done as unknown on South\n"
         "# Sudan (EP_NOAI_DONE), as before the deploy.\n"),
    ], why="event processor comments")
    doc.must(EP_DEFAULT, 1, why="EP_PHP's default list is the five pairs, once")
    for l, k in EP_CALL_LINES:
        doc.must(l + "\n", 1, why="an existing ep_run line, byte for byte")
        if len(re.findall(r'ep_run "\$[A-Z_]+" (?:uganda|south-sudan)\)', l)) != k or l.count("ep_run ") != k:
            raise SystemExit(f"PART B: an existing ep_run line does not hold exactly {k} call(s) without a third argument: {l[:80]}")
    if sum(k for _, k in EP_CALL_LINES) != 9:
        raise SystemExit("PART B: the existing ep_run calls are not nine")
    doc.must('wa.no_ai_alert:3)"', 8, why="A6's four, R13's two and RB's two probe calls")
    # A6: the live code is 771a3c1's processor now — it leaves the alert for its worker on Uganda, as the pin does
    doc.subs([
        ("  # 5.18.107 (root docs/76 §T.2): the assistant-off alert, a run of its own — the live code settles it done as unknown on\n"
         "  # both profiles; the pin leaves it for its worker on Uganda and settles it so on South Sudan\n",
         "  # 5.18.107 (root docs/76 §T.2), kept by 5.18.108: the assistant-off alert, a run of its own — the live code (771a3c1)\n"
         "  # and the pin each leave it for its worker on Uganda and settle it done as unknown on South Sudan\n"),
        ('  [ "$NA_LIVE_UG|$NA_LIVE_SS" = "$EP_NOAI_DONE|$EP_NOAI_DONE" ] || A6_BAD="$A6_BAD live-no-ai-alert-not-measured"\n',
         '  [ "$NA_LIVE_UG|$NA_LIVE_SS" = "$EP_NOAI_PIN_UG|$EP_NOAI_DONE" ] || A6_BAD="$A6_BAD live-no-ai-alert-not-measured"\n'),
        ("and the assistant-off alert to its worker ($NA_PIN_UG; the live code acks it as unknown);",
         "and the assistant-off alert to its worker ($NA_PIN_UG), as the live code does;"),
    ], why="A6 expects 771a3c1's probe of the live code")
    # RB: 771a3c1's list (EP_PIN_LIST) and its probe of the alert
    doc.sub('grep -qxF -- "$EP_BASE_LIST" "$DEST/cron/event_processor.php" 2>/dev/null || RB_REF="$RB_REF batch1:event-processor"   # 5.18.107 (root docs/76 §T.2): the rollback puts back bf29cbd\'s list (EP_BASE_LIST), without wa.no_ai_alert',
            'grep -qxF -- "$EP_PIN_LIST" "$DEST/cron/event_processor.php" 2>/dev/null || RB_REF="$RB_REF batch1:event-processor"   # 5.18.108 (root docs/77 §QF.15): the rollback leaves 771a3c1\'s list, which the pin carries too',
            why="RB greps 771a3c1's list")
    doc.sub('{ [ "$EP_RB_UG" = "$UG_SIGNATURE" ] && [ "$EP_RB_SS" = "$SS_SIGNATURE" ] && [ "$NA_RB_UG|$NA_RB_SS" = "$EP_NOAI_DONE|$EP_NOAI_DONE" ]; } && ok "RB the event processor is $BASELINE_VERSION\'s: on Uganda it leaves the workers\' events to them ($EP_RB_UG), on South Sudan the loop as ever ($EP_RB_SS); a queued assistant-off alert is settled done as unknown on both ($NA_RB_UG) — what a rollback does to one that was waiting" || bad "RB the installed event processor is not $BASELINE_VERSION\'s: Uganda $EP_RB_UG; South Sudan $EP_RB_SS; the assistant-off alert $NA_RB_UG / $NA_RB_SS (expected $EP_NOAI_DONE on both)"',
            '{ [ "$EP_RB_UG" = "$UG_SIGNATURE" ] && [ "$EP_RB_SS" = "$SS_SIGNATURE" ] && [ "$NA_RB_UG|$NA_RB_SS" = "$EP_NOAI_PIN_UG|$EP_NOAI_DONE" ]; } && ok "RB the event processor is $BASELINE_VERSION\'s: on Uganda it leaves the workers\' events to them ($EP_RB_UG) and the assistant-off alert to its worker ($NA_RB_UG), on South Sudan the loop as ever ($EP_RB_SS) and the alert settled done as unknown ($NA_RB_SS) — as before the deploy" || bad "RB the installed event processor is not $BASELINE_VERSION\'s: Uganda $EP_RB_UG; South Sudan $EP_RB_SS; the assistant-off alert $NA_RB_UG / $NA_RB_SS (expected $EP_NOAI_PIN_UG on Uganda, $EP_NOAI_DONE on South Sudan)"',
            why="RB expects 771a3c1's probe")
    doc.must("EP_PIN_LIST", 7, why="the one list: its assignment, A6, R13, R6, RB and the two comments that name it")
    doc.mustnot("EP_BASE_LIST=")
    doc.must('"$EP_BASE_LIST"', 0, why="no reader of the retired list")
    doc.must('VN_EP_LINE="$(cat <<\'TXT\'\n' + EP_LINE + "\nTXT\n)\"", 1, why="VN-CA3's line is the pin's, unchanged")

    # ── B4 — QF-G3's hooks, re-read at the pin ──
    hv = const(doc, "QF_HOOKS")
    for e in hv.split():
        f, nd, want, meth = e.split("|")
        got = hooks_count(show(pin, f), nd, meth)
        if got != int(want):
            raise SystemExit(f"PART B: QF_HOOKS' {f}:{meth}:{nd} reads {got} at the pin, not {want}")
    if "lib/AlertService.php" not in [e.split("|")[0] for e in hv.split()] or "lib/AlertService.php" not in changed:
        raise SystemExit("PART B: QF_HOOKS no longer reads lib/AlertService.php, or 5.18.108 does not change it")

    # ── B5 — the text pins, computed by the script's own readers; then the sweep of every literal grep on the delta ──
    for c in (base, pin):
        nav = show(c, const(doc, "BK_NAV"))
        blk = bk_block(nav)
        if len(blk) != 9 or hashlib.sha256(("\n".join(blk) + "\n").encode()).hexdigest() != const(doc, "BK_NAV_BLOCK_SHA256"):
            raise SystemExit(f"PART B: {c[:7]}'s bank menu block in navigation.php is not BK_NAV_BLOCK_SHA256's 9 lines")
        href = 'href="?page=dashboard&tab=bank"'
        nl = lines_of(nav)
        hi = [i for i, l in enumerate(nl) if href in l]
        if len(hi) != 1 or sum(1 for l in nl if "BankGate::showLink(" in l) != 1 \
                or sum(1 for l in nl if re.match(r"^<\?php // 5\.18\.97 ", l)) != 1:
            raise SystemExit(f"PART B: {c[:7]}'s navigation.php does not hold the bank link, its gate and its block once each")
        ob = of_block(nav)
        if not ob or hashlib.sha256(("\n".join(ob) + "\n").encode()).hexdigest() != const(doc, "OF_NAV_SHA"):
            raise SystemExit(f"PART B: {c[:7]}'s offers block in navigation.php is not OF_NAV_SHA's")
        api = show(c, "includes/api/api_whatsapp.php")
        n_ir = sum(1 for l in lines_of(api) if "InboxReplyRoute::decide((string)($conv['channel'] ?? ''), (array)$config, $dataDir, $store->getPdo());" in l)
        sc = show(c, "tools/set_config.php")
        n_sw = sum(1 for l in lines_of(sc) if re.match(r"^    '(sales_own_leads_only|wa_handover_copy_central|wa_followups_on_owned_numbers)' => \['bool',$", l))
        ev = show(c, "lib/EvolutionApiService.php")
        n_pr = sum(1 for l in lines_of(ev) if "        $refusal = $this->policyRefusal($channel, $phone, $class);   // 5.18.90 (docs/65 §AD)" in l)
        if (n_ir, n_sw, n_pr) != (4, 3, 2):
            raise SystemExit(f"PART B: {c[:7]}'s R6 counts are N_IR {n_ir}, N_SW {n_sw}, N_PR {n_pr}, not 4, 3 and 2")
    for k in ("OL_KEY", "HC_KEY", "FH_KEY"):
        if const(doc, k) not in ("sales_own_leads_only", "wa_handover_copy_central", "wa_followups_on_owned_numbers"):
            raise SystemExit(f"PART B: {k} is not one of the three switches R6's N_SW counts")
    tn = {k: const(doc, k).replace("\\$", "$").replace("\\\\", "\\") for k in ("TN_TECH_LINE", "TN_SALES_LINE", "TN_KIND_LINE", "TN_ROLE_LINE")}
    tn_page = re.findall(r"(?m)^TN_PAGE_LINE='([^']*)'$", doc.t)
    if len(tn_page) != 1:
        raise SystemExit("PART B: TN_PAGE_LINE is not assigned once")
    sna = re.findall(r'(?m)^SNA_LIB="([^"]+)"; SNA_PAGE="([^"]+)"$', doc.t)
    if len(sna) != 1:
        raise SystemExit("PART B: SNA_LIB and SNA_PAGE are not assigned once, on their one line")
    sna = sna[0]
    for c in (base, pin):
        lib, page = show(c, sna[0]), show(c, sna[1])
        got = "tech=%d decl=%d sales=%d kind=%d role=%d page=%d old=%d" % (
            lines_of(lib).count(tn["TN_TECH_LINE"]), sum(1 for l in lines_of(lib) if "const TECHNICIAN_ROLES" in l),
            lines_of(lib).count(tn["TN_SALES_LINE"]), lines_of(lib).count(tn["TN_KIND_LINE"]),
            lines_of(lib).count(tn["TN_ROLE_LINE"]), lines_of(page).count(tn_page[0]),
            sum(1 for l in lines_of(lib) + lines_of(page) if "salespeople()" in l))
        if got != const(doc, "TN_TEXT_PIN") or got != const(doc, "TN_TEXT_BASE"):
            raise SystemExit(f"PART B: {c[:7]}'s TN text is {got}, not TN_TEXT_PIN / TN_TEXT_BASE")
    # R6's two 5.18.89 hand-over lines, in files 5.18.108 changes: the pin's lines (RB keeps reading 771a3c1's)
    ho_old = "            $sent = $alerts->handover($convId, $phone, $channel, $reason, $owner);"
    ho_new = "            $sent = $alerts->handover($convId, $phone, $channel, $reason, $owner, $alertKey);"
    sig_old = "public function handover(int $convId, string $phone, string $channel, string $reason, ?LineOwner $owner = null): array"
    sig_new = "public function handover(int $convId, string $phone, string $channel, string $reason, ?LineOwner $owner = null, string $key = ''): array"
    for f, old_l, new_l in (("lib/Handover.php", ho_old, ho_new), ("lib/AlertService.php", sig_old, sig_new)):
        bt, pt = show(base, f), show(pin, f)
        if f not in changed or sum(old_l in l for l in lines_of(bt)) != 1 or sum(old_l in l for l in lines_of(pt)) != 0 \
                or sum(new_l in l for l in lines_of(pt)) != 1 or sum(new_l in l for l in lines_of(bt)) != 0:
            raise SystemExit(f"PART B: {f}'s hand-over line is not 771a3c1's at the base and the keyed one at the pin")
    doc.sub("grep -qF '" + ho_old + "' \"$DEST/lib/Handover.php\" 2>/dev/null && grep -qF '            $this->handoverOwner($channel));' \"$DEST/workers/AiReplyWorker.php\" 2>/dev/null || R6_BAD=\"$R6_BAD ai-worker:no-owner-handover\"",
            "grep -qF '" + ho_new + "' \"$DEST/lib/Handover.php\" 2>/dev/null && grep -qF '            $this->handoverOwner($channel));' \"$DEST/workers/AiReplyWorker.php\" 2>/dev/null || R6_BAD=\"$R6_BAD ai-worker:no-owner-handover\"",
            why="R6: the pin's hand-over call (it passes the hand-over's key since 5.18.108)")
    doc.sub("grep -qF '" + sig_old + "' \"$DEST/lib/AlertService.php\" 2>/dev/null || R6_BAD=\"$R6_BAD alerts:no-handover\"",
            "grep -qF \"" + sig_new.replace("$", "\\$") + "\" \"$DEST/lib/AlertService.php\" 2>/dev/null || R6_BAD=\"$R6_BAD alerts:no-handover\"   # 5.18.108 (root docs/77 §QF.6.7): the pin's signature, the hand-over's key added",
            why="R6: the pin's AlertService::handover signature")
    doc.must("grep -qF '" + sig_old + "' \"$DEST/lib/AlertService.php\" 2>/dev/null || RB_REF=", 1, why="RB still reads 771a3c1's signature")
    sw = grep_sweep(doc, show, base, pin, d108)
    bad = [r for r in sw if not r[7]]
    if bad:
        raise SystemExit("PART B: literal greps on 5.18.108's files do not hold where they judge: "
                         + "; ".join(f"line {r[0]} {r[1]} ({r[2]}, {r[3][0]}) base {r[5]} pin {r[6]}" for r in bad[:6]))
    moved = [r for r in sw if r[5] != r[6]]
    if any(r[2] == "either" for r in moved):
        raise SystemExit("PART B: a literal grep on a changed file reads differently at 771a3c1 and the pin, and the sweep "
                         "cannot tell which it judges: " + str([r[:4] for r in moved if r[2] == "either"]))
    if len(sw) < 40 or sorted(r[1] for r in moved) != ["lib/AlertService.php", "lib/AlertService.php", "lib/Handover.php"]:
        raise SystemExit(f"PART B: the sweep read {len(sw)} greps, {len(moved)} of them different at 771a3c1 and the pin — "
                         "not R6's two re-pointed lines and RB's signature")
    ctx.update(grep_sweep=(len(sw), len(moved)))

    # ── B6 — T1 and T4: their files unchanged; their counts measured on the release commit ──
    for f in [t1, t4] + T1_READS_KEPT + T1_READS_OUT:
        if f in d108:
            raise SystemExit(f"PART B: 5.18.108 changes {f}, which T1 or T4 runs or reads")
        one(repo, plugin, (base, pin), f)
    if [f for f in T1_READS_KEPT if f not in kept] or [f for f in T1_READS_OUT if f in kept]:
        raise SystemExit("PART B: the files T1 reads are not kept as its comment says")
    tabs = sorted(f for f in d108 if f.startswith("tabs/"))
    libs_added = sorted(f for f in added if f.startswith("lib/"))
    if len(tabs) != 0 or len(libs_added) != 3:
        raise SystemExit(f"PART B: 5.18.108 changes {len(tabs)} tab pages and adds {len(libs_added)} lib classes, not 0 and 3")
    t1v, t4v = MEASURED["T1_SIGNATURE"][0], MEASURED["T4_SIGNATURE"][0]
    if not re.fullmatch(r"[0-9]+ passed, 0 failed rc=0", t1v) or not re.fullmatch(r"[0-9]+ passed, 0 failed, 0 skipped rc=0", t4v):
        raise SystemExit("PART B: a measured T1 or T4 value is not in its signature's form")
    t1_old = re.findall(r'(?m)^T1_SIGNATURE="([0-9]+ passed, 0 failed rc=0)"$', doc.t)
    t4_old = re.findall(r'(?m)^T4_SIGNATURE="([0-9]+ passed, 0 failed, 0 skipped rc=0)"$', doc.t)
    if len(t1_old) != 1 or len(t4_old) != 1:
        raise SystemExit("PART B: T1_SIGNATURE or T4_SIGNATURE is not the source's one form")
    if t1_old[0] != t1v:
        doc.sub(f'T1_SIGNATURE="{t1_old[0]}"\n', f'T1_SIGNATURE="{t1v}"\n', why="T1's measured count")
    if t4_old[0] != t4v:
        doc.sub(f'T4_SIGNATURE="{t4_old[0]}"\n', f'T4_SIGNATURE="{t4v}"\n', why="T4's measured count")
    doc.subs([
        ("# 5.18.96 — the two of its tests the server runs under its own PHP, kept by 5.18.97 through 5.18.107 (which change\n",
         "# 5.18.96 — the two of its tests the server runs under its own PHP, kept by 5.18.97 through 5.18.108 (which change\n"),
        ("# tests/fixtures/r107_revert.php) too — they build their books, serve the plugin or a fake service on HTTP servers of\n"
         "# their own, or start the relay on a port of their own.\n",
         "# tests/fixtures/r107_revert.php) and 5.18.108's (tests/quote_followup/QB_build.php, QG_prompt.php, QT_followup.php,\n"
         "# QV_web.php, QY_yes.php, YB_boundary.php and mutants_QF.php, and tests/fixtures/r108_revert.php) too — they build\n"
         "# their books, serve the plugin or a fake service on HTTP servers of their own, or start the relay on a port of their\n"
         "# own.\n"),
        ("# the tree judged (4), the allowed list against the SPEC (6). 5.18.107 changes 5 tab pages and adds 9 lib\n"
         "# classes, all of which T4 scans: the count is re-measured on the release commit (root docs/76 §T.2).\n",
         f"# the tree judged (4), the allowed list against the SPEC (6). 5.18.108 changes no tab page and adds {len(libs_added)} lib\n"
         "# classes, which T4 scans: the count is measured on the release commit (root docs/77 §QF.15.3 QD23;\n"
         "# wip/derive-5.18.108/measure108.sh).\n"),
    ], why="T1 and T4 comments")
    for f in [f for f in added if f.startswith("tests/")]:
        if f.split("/")[-1] not in doc.t:
            raise SystemExit(f"PART B: the tests-not-run comment does not name {f}")
    t1n = t1v.split(" ")[0]
    doc.lines_between("# Until it is pinned here the script refuses to run (below) rather than accept any count. 5.18.107 changes neither T1 nor",
                      "# refuses, before anything changes, wherever this server's run does not.",
        "# Until it is pinned here the script refuses to run (below) rather than accept any count. 5.18.108 changes neither T1 nor\n"
        "# any file T1 reads (lib/CashbookService.php, ConfigVault, TenantProfile and SqliteStore, each kept by its sha256 above;\n"
        "# StoreInterface outside the release delta, A0); T1's books are made by SqliteStore::create, so 089–092 apply on them,\n"
        f"# as since 5.18.107. The count ({t1n}) is measured on the release commit (root docs/77 §QF.15.3 QD23;\n"
        "# wip/derive-5.18.108/measure108.sh, 771a3c1 its control) and by 5.18.108's two release-suite runs: a run count, not\n"
        "# a fact of Git — and A22-T1 refuses, before anything changes, wherever this server's run does not.", why="T1 count comment")
    doc.must("wherever this server's run does not.\nT1_SIGNATURE=\"", 1, why="T1's comment ends on its signature")

    # ── B7 — Q-G1's and Q-CA1's texts; Q-CA1 reads the catalogue's counts, the pin's from Git ──
    for f in ("includes/post/post_cashbook.php", "cron_quote_wa.php", "lib/UcrmQuoteLinks.php", "lib/UcrmQuoteLines.php",
              "lib/UcrmCatalogue.php", "lib/QuoteTaxLine.php", sna[0], sna[1]):
        if f not in kept or f in d108:
            raise SystemExit(f"PART B: {f} is not among the files 5.18.108 keeps — Q-G1's and Q-CA1's texts would be wrong")
    if "assets/shop/catalogue.json" not in changed or "lib/PublicPriceFeed.php" not in changed:
        raise SystemExit("PART B: assets/shop/catalogue.json or lib/PublicPriceFeed.php is not a file 5.18.108 changes")
    doc.sub("the cash-in-hand tool, the quoting files $EXPECTED_VERSION keeps (QuoteOrganization, TenantProfile and PublicPriceFeed among them), the Cashbook's post handler and cron_quote_wa.php, master, the switch checks and the migration runner, 5.18.100's owner rule and the three files it reads — carry theirs\"",
            "the cash-in-hand tool, the quoting files $EXPECTED_VERSION keeps (QuoteOrganization, TenantProfile and QuoteTaxLine among them), the Cashbook's post handler and cron_quote_wa.php, master, the switch checks and the migration runner, $SNA_LIB and its page, 5.18.100's owner rule and the three files it reads — carry theirs\"",
            why="Q-G1's ok line")
    cat = lambda c: json.loads(show(c, "assets/shop/catalogue.json"))
    def cat_counts(d):
        items = d.get("items") if isinstance(d.get("items"), list) else []
        fees = sum(1 for i in items if isinstance(i, dict) and i.get("kind") == "fee")
        kits = sum(1 for i in items if isinstance(i, dict) and i.get("kind") == "kit" and i.get("fees"))
        return f"array:{len(d)} items:{len(items)} fees:{fees} kits-with-fees:{kits}"
    want_cat, base_cat = cat_counts(cat(pin)), cat_counts(cat(base))
    if want_cat == base_cat or not want_cat.endswith(" fees:2 kits-with-fees:2"):
        raise SystemExit(f"PART B: the pin's catalogue reads {want_cat} and 771a3c1's {base_cat} — Q-CA1's counts would not "
                         "tell 5.18.108's catalogue from 5.18.107's")
    doc.lines_between("# Q-CA1 — 5.18.99 (SPEC-quote-company §6), carried: the installed files are this release's by the sha256 THIS SCRIPT pins",
                      "# carried.",
        "# Q-CA1 — 5.18.99 (SPEC-quote-company §6), carried: the installed files are this release's by the sha256 THIS SCRIPT pins\n"
        f"# for each of its {n_pin} (R1 compared them with Git), the {n_a} it adds among them (three lib classes and its tests) and\n"
        f"# the {n_c} it changes; the {n_k} 5.18.107 files this release must not touch — ECO Bank's module, its link on the CEO\n"
        "# page, the Cashbook's service, its page, its tab, its export, its routes and its post handler, api/index.php,\n"
        "# cron_quote_wa.php, the quoting files 5.18.108 keeps (QuoteOrganization, TenantProfile, QuoteTaxLine,\n"
        "# UcrmQuoteLinks, UcrmQuoteLines, UcrmCatalogue), lib/SalesNumbersAdmin.php and its page, master, the switch checks,\n"
        "# the migration runner and the rest — are still 5.18.107's by theirs, and master.php and main.php are the reviewed ones\n"
        "# byte for byte; php -l, under the container's own PHP, passes on every changed or new PHP file as installed (the test\n"
        "# files said apart: copied, never run on the server); and the installed assets/shop/catalogue.json, which php -l does\n"
        "# not read and Part Q builds from, decodes to an array under the container's PHP with the pin's counts — its items,\n"
        "# its fee items and the kits that carry fees (CA1_CAT_PIN, read off Git by the derivation; root docs/77 §QF.4.1), so\n"
        "# 5.18.108's two fees are shown installed. 5.18.98's CA1 is this check, carried.", why="Q-CA1's comment")
    doc.sub("CA1_CAT=\"$(docker exec -i \"$CONTAINER\" php -r '$d = json_decode((string)stream_get_contents(STDIN), true); echo is_array($d) ? \"array:\" . count($d) : \"not-an-array\";' < \"$DEST/assets/shop/catalogue.json\" 2>/dev/null)\"\n"
            "case \"$CA1_CAT\" in array:[0-9]*) ;; *) CA1_BAD=\"$CA1_BAD assets/shop/catalogue.json:${CA1_CAT:-unread}\" ;; esac\n",
            f"CA1_CAT_PIN=\"{want_cat}\"   # 5.18.108 (root docs/77 §QF.4.1): the pin's catalogue, from Git (771a3c1's read {base_cat})\n"
            "CA1_CAT=\"$(docker exec -i \"$CONTAINER\" php -r '$d = json_decode((string)stream_get_contents(STDIN), true); if (!is_array($d)) { echo \"not-an-array\"; exit; } $it = is_array($d[\"items\"] ?? null) ? $d[\"items\"] : []; $fe = 0; $kf = 0; foreach ($it as $i) { if (!is_array($i)) continue; if (($i[\"kind\"] ?? \"\") === \"fee\") $fe++; if (($i[\"kind\"] ?? \"\") === \"kit\" && !empty($i[\"fees\"])) $kf++; } echo \"array:\" . count($d) . \" items:\" . count($it) . \" fees:\" . $fe . \" kits-with-fees:\" . $kf;' < \"$DEST/assets/shop/catalogue.json\" 2>/dev/null)\"\n"
            "[ \"$CA1_CAT\" = \"$CA1_CAT_PIN\" ] || CA1_BAD=\"$CA1_BAD assets/shop/catalogue.json:${CA1_CAT:-unread}\"\n",
            why="Q-CA1 reads the catalogue's counts")
    doc.sub("the quoting files $EXPECTED_VERSION keeps (QuoteOrganization, TenantProfile, PublicPriceFeed), $SNA_LIB and its readers, the Cashbook's post handler and cron_quote_wa.php, the switch checks, the migration runner and the rest — still $BASELINE_VERSION's by theirs; $MASTER and $MAIN the reviewed ones byte for byte; PHP $PHPV in the container accepts $CA1_L of its changed or new PHP files as installed; assets/shop/catalogue.json decodes ($CA1_CAT)\"",
            "the quoting files $EXPECTED_VERSION keeps (QuoteOrganization, TenantProfile, QuoteTaxLine), $SNA_LIB, its page and its readers, the Cashbook's post handler and cron_quote_wa.php, the switch checks, the migration runner and the rest — still $BASELINE_VERSION's by theirs; $MASTER and $MAIN the reviewed ones byte for byte; PHP $PHPV in the container accepts $CA1_L of its changed or new PHP files as installed; assets/shop/catalogue.json decodes with the pin's counts ($CA1_CAT: its fee items installed)\"",
            why="Q-CA1's ok line")
    for s in ("which 5.18.105, 5.18.106 and 5.18.107 keep byte for byte:", "kept by 5.18.97 through 5.18.107",
              "kept by 5.18.105, 5.18.106 and 5.18.107: on Uganda", "5.18.107 changes 5 tab pages", "5.18.107 changes neither T1",
              "QuoteOrganization, TenantProfile and PublicPriceFeed", "QuoteOrganization, TenantProfile, PublicPriceFeed",
              "and one migration added, ${MIG107_LAST}", "the live code acks it as unknown", "settled done as unknown on both",
              "bf29cbd's list", "(nine lib classes, migrations/092 and its"):
        doc.mustnot(s, why="no 5.18.107-only carried wording left in partB's places")
