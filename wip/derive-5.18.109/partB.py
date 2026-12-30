# Part B — the carried checks re-asserted from Git (root docs/81 §R.6.1): assertions first, few edits, each saying why.
# Carried from wip/derive-5.18.108/partB.py, whose edits are spent (they turned 5.18.107's words into 5.18.108's); what is
# reused is its Git assertions, re-pointed (wip/derive-5.18.109/MAP.md, partB; CRITIC.md). Runs after partA (it reads
# ctx's delta, kept list and the source's baseline, "base_src" = 771a3c1):
#   B1 the carried migrations: 089–091 (MIG104_SUMS) and 092 (MIG107_SUMS) the same files at 3767406 and at the pin, by
#      sha256 and md5, each kept by sha256; 088 and 087 the reviewed ones in both commits. 5.18.109 adds exactly one
#      migration, 093 (RD5) — partMG's, as 092 was 5.18.107's: here only the migrations/ delta is asserted to be that one
#      A line and no M. Edits: A0's comment on the pinned lists carries 5.18.109's counts; A0's ok line names the one added
#      migration (${MIG109_LAST}, partMG defines it — partZ asserts the variable is defined) and what 5.18.109 keeps and
#      what it changes.
#   B2 cron/master.php: one file at 771a3c1, 3767406 and the pin; the lock test, main.php and the auto-pull test the
#      pinned ones in both commits. Edits: the comments that said 5.18.105–5.18.108 keep master add 5.18.109.
#   B3 the event processor: cron/event_processor.php and lib/NotificationService.php are kept (5.18.109 changes neither;
#      5.18.107's, which 5.18.108 kept), and the live code, the pin and the rollback carry one line. But the files the
#      processor loads include lib/AlertService.php and lib/FollowUpPolicy.php, which 5.18.109 changes again (its require
#      closure, computed here from Git at both commits; at the pin it also reaches lib/QuoteInPlay.php, kept), so its
#      signatures and the assistant-off probe's values are MEASURED on the release commit
#      (wip/derive-5.18.109/measure109.sh, 3767406 its control). FollowUpPolicy also loads four changed files by name in a
#      loop the closure reader cannot see (the verdict, "measure", does not change). The B2 and P90 probes' closures touch
#      no file of the delta at either commit: their values carry by identity.
#   B4 QF-G3's hooks: QF_HOOKS re-read at the pin; unchanged (lib/AlertService.php, a hook file, changes; Part E's
#      existingCustomer() sends through notify/notifyTo → sendTo, so the existing hook records it).
#   B5 the text pins in files 5.18.109 changes or keeps: the bank menu block, OF_NAV_SHA, R6's N_IR, N_SW and N_PR, the TN
#      lines; R6's two hand-over lines asserted as text at both commits (lib/Handover.php is no longer in the delta, so
#      the sweep no longer reaches it); RB's AlertService::handover grep re-pointed to 3767406's keyed signature (as
#      written it read 771a3c1's, and every 5.18.109 rollback would have recorded batch2:handover — a difference from
#      RD21's "carried", flagged in MAP partB); and the sweep of every literal grep of "$DEST/<file>" on a file of the
#      delta, read at the commit it judges. R6's three needles that Part E's code now repeats (AiReplyWorker's lineOwner
#      and policyRefused lines, AlertService's $raw line) keep their presence form: R1 and Q-CA1 hold every installed
#      file by its sha256, so a lost 5.18.89 line cannot pass behind its copy; the sweep reports them moved (1 → 2).
#   B6 T1 and T4: their tests and every file T1 reads unchanged and outside the delta; their counts MEASURED on the
#      release commit (measure109.sh). 5.18.109 changes three tab pages and adds three lib classes (cut 2), which T4 scans; 093 applies
#      on T1's books. Edits: comments.
#   B7 Q-G1 and Q-CA1: their texts name what 5.18.109 keeps; Q-CA1 reads the installed catalogue's item, fee, withheld and
#      kit counts — the pin's, from Git — so that the kit's one-time fee shows as its one fee item and the support product
#      Part FW withholds as its one withheld item (docs/80 §FW.3.3), not only that the file decodes. No catalogue name is
#      written in (5.18.108's Z23).
import re, hashlib, subprocess, json, os.path
from d109lib import git, sha_at, md5_at

MIGS = ["migrations/089_quote_followups.sql", "migrations/090_wa_voice.sql", "migrations/091_wa_offers.sql"]
MIG107 = "migrations/092_wa_no_ai.sql"
MIG109 = "migrations/093_price_hi_lead_ask.sql"
EP_FILES = ["cron/event_processor.php", "lib/NotificationService.php"]
T1_READS_KEPT = ["lib/CashbookService.php", "lib/ConfigVault.php", "lib/TenantProfile.php", "lib/SqliteStore.php"]
T1_READS_OUT = ["lib/StoreInterface.php"]
KEPT_NAMED = ["lib/QuoteOrganization.php", "lib/TenantProfile.php", "lib/QuoteInPlay.php", "cron/master.php",
              "lib/SalesFollowupChecks.php", "lib/MigrationRunner.php", "cron/event_processor.php",
              "lib/NotificationService.php", "lib/SalesFollowupLadder.php", "evo_webhook.php", "cron/wa_watchdog.php",
              "webhook.php", "cron_quote_wa.php", "includes/post/post_cashbook.php", "lib/PluginLog.php",
              "tools/sales_followup_report.php", MIG107]
CHANGED_NAMED = ["lib/QuoteTaxLine.php", "tools/sales_followup.php", "lib/PublicPriceFeed.php", "lib/AlertService.php",
                 "lib/WinBack.php", "cron/followup_run.php", "lib/FollowUpPolicy.php"]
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
# R6's three needles Part E's code repeats (MAP partB "Added"): (file, needle) — each 1 at 3767406 and 2 at the pin
DOUBLED = [
    ("workers/AiReplyWorker.php", "            $this->lineOwner = \\LineOwner::of($this->evo->channelContext($channel), $this->store, $this->config,"),
    ("lib/AlertService.php", "        $raw  = $this->config['wa_handover_copy_central'] ?? null;"),
    ("workers/AiReplyWorker.php", "        if (\\EvolutionApiService::policyRefused($send)) {"),
]
# Values measured on the release commit, never read off Git (QD23's rule, carried by §R.6.1): each with its source. They
# stand for the pin only while MEASURED_ON's tree, outside tests/ (T1's and T4's own files and the fixtures counted in),
# is the pin's; otherwise each reads "expected" and the driver refuses to write the committed script. Measured on cut 1
# on 20 Dec, and again on cut 3 on 28 Dec (M6 and M7 changed the runtime tree): each time the pin gave the same five
# values as its control, 3767406.
# the sweep's reading: the literal greps of "$DEST/<file>" on 5.18.109's delta, file by file, as partB reads them off
# its own run (cut 2, d351a5b: cut 1's 39, and R6's three of includes/api/api_whatsapp.php, a file of the delta since
# F-AC1 — the Inbox route counted after the copy and after a rollback, and 5.18.85's sender line absent, which partA's
# HELD move rests on). Asserted file by file (review DERIVATION-3), so that a grep lost in one file cannot pass behind
# one gained in another; the floor is their sum, and Z33 reads the whole result against it
SWEEP_FILES = {"workers/AiReplyWorker.php": 17, "tools/set_config.php": 11, "lib/DishNetAiBrain.php": 4,
               "lib/AlertService.php": 3, "includes/api/api_whatsapp.php": 3, "lib/BrainContext.php": 2,
               "cron/followup_run.php": 2}
SWEEP_WA = [("base", ("count", 4)), ("pin", ("absent", 0)), ("pin", ("count", 4))]   # R6's three, sorted
SWEEP_FLOOR = sum(SWEEP_FILES.values())
MEASURED_ON = "3dceff8434995ee2d423ca6ac031d4074ee25e49"   # release/5.18.109's cut 3
MEASURED_STATE = "measured"                                # measure109.sh ran on MEASURED_ON, 28 Dec 22:14 UTC
_PROV = ("wip/derive-5.18.109/measure109.sh on 3dceff8 (cut 3), PHP 8.3.6 CLI, 28 Dec — the deploy script's own EP_PHP, "
         "t1_run's and t4_run's commands; its control, 3767406, gave the values 5.18.108 measured on it on 14 Dec, and "
         "the pin the same five")
MEASURED = {
    "UG_PIN_SIGNATURE": (UG, MEASURED_STATE, "A6's EP_PHP as Uganda (five events): " + _PROV),
    "EP_NOAI_PIN_UG": ("wa.no_ai_alert=pending/0", MEASURED_STATE, "EP_PHP as Uganda with wa.no_ai_alert:3: " + _PROV),
    "EP_NOAI_DONE": ("wa.no_ai_alert=done/0+unknown", MEASURED_STATE, "EP_PHP as South Sudan with wa.no_ai_alert:3: " + _PROV),
    "T1_SIGNATURE": ("548 passed, 0 failed rc=0", MEASURED_STATE, "T1: " + _PROV),
    "T4_SIGNATURE": ("20 passed, 0 failed, 0 skipped rc=0", MEASURED_STATE, "T4 with --no-mutants against f4b4c96 (5.18.94): "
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
    lines = doc.t.split("\n")
    for no, line in enumerate(lines, 1):
        for m in GREP_RX.finditer(line):
            flags, lit, f, _ = m.groups()
            if f not in delta:
                continue
            needle = bash_literal(lit)
            if needle is None:
                continue            # a variable in the needle: read by its own check, not this sweep
            rest = line[m.end():]
            # cut 2 (R6's Inbox route, now a delta file): a count assigned, NAME="$(grep -cF … "$DEST/F" …)", and compared
            # on the next line, [ "$NAME" = "N" ]; that line is read with this one for where it is judged
            two = None
            am = re.search(r'\b([A-Z][A-Z0-9_]*)="\$\($', line[:m.start()])
            if "c" in flags and am and not re.search(r'\)" = "([0-9]+)" \]', rest) and no < len(lines):
                two = re.match(r'\s*\[ "\$' + am.group(1) + r'" = "([0-9]+)" \] \|\| ', lines[no])
            judged = line + ("\n" + lines[no] if two else "")
            if "RB_" in judged or re.search(r"\bRB[A-Z]*=", judged) or "RB_KEEP" in judged:
                at = "base"         # after a rollback: 3767406's text
            elif re.search(r"\b(R[0-9]+[a-z]?|CA[0-9]?|VN|LM|Q|OF|BK)_BAD\b", judged):
                at = "pin"          # after the copy
            elif re.search(r"\bA[0-9]+[a-z]?_BAD\b", judged):
                at = "base"         # stage A: the live code
            else:
                at = "either"
            if "c" in flags:
                cm = re.search(r'\)" = "([0-9]+)" \]', rest) or two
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
    added, changed, kept, base_src = ctx["added"], ctx["changed"], ctx["kept"], ctx["base_src"]
    d109 = set(added) | set(changed)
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
                "re-run measure109.sh on the pin") for k, (v, st, why) in MEASURED.items()}
    ctx.setdefault("measured", {}).update(meas)

    # ── B1 — the carried migrations: 089–092, 088 and 087 the reviewed files in both release commits; 093 the one added ──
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
            if f not in kept or f in d109:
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
    # RD5: the migrations/ delta is exactly one A line, 093, and no M line (093's sums are partMG's, MIG109_*)
    mig_rows = [r for r in git(repo, "diff", "--name-status", "--no-renames", base, pin, "--", f"{plugin}/migrations").decode().split("\n") if r]
    if mig_rows != [f"A\t{plugin}/{MIG109}"] or MIG109 not in added:
        raise SystemExit(f"PART B: the migrations/ delta is {mig_rows}, not exactly one A line, 093 (RD5)")
    k108, p108, c108, a108 = ctx["n_src"]
    doc.sub("# 5.18.98: every file of the delta by the sha256 pinned in this script (PIN_SHA256S) — the list is the delta exactly, its\n"
            f"# {p108} files and no other, the {a108} it adds among them — and the {k108} files of 5.18.107 this release must leave\n"
            "# as they are (PREV_KEPT_SHA256S) by theirs, in both release commits: what Q-G1 reads installed before anything changes,\n"
            f"# Q-CA1 after the copy and RB after a rollback. 5.18.99: and every file it changes ({c108}) by the sha256 5.18.107's\n"
            f"# release commit ({base_src[:7]}) gives it (PREV_CHANGED_SHA256S; an added file has no such form, and is refused there) —\n",
            "# 5.18.98: every file of the delta by the sha256 pinned in this script (PIN_SHA256S) — the list is the delta exactly, its\n"
            f"# {n_pin} files and no other, the {n_a} it adds among them — and the {n_k} files of 5.18.108 this release must leave\n"
            "# as they are (PREV_KEPT_SHA256S) by theirs, in both release commits: what Q-G1 reads installed before anything changes,\n"
            f"# Q-CA1 after the copy and RB after a rollback. 5.18.99: and every file it changes ({n_c}) by the sha256 5.18.108's\n"
            f"# release commit ({base[:7]}) gives it (PREV_CHANGED_SHA256S; an added file has no such form, and is refused there) —\n",
            why="A0 lists comment")
    for f in KEPT_NAMED:
        if f not in kept or f in d109:
            raise SystemExit(f"PART B: {f} is not kept by 5.18.109 — A0's ok line would be wrong")
    for f in CHANGED_NAMED:
        if f not in changed:
            raise SystemExit(f"PART B: {f} is not changed by 5.18.109 — A0's ok line would be wrong")
    doc.sub("— and no migration: 5.18.107's ${MIG107_LAST} and 5.18.104's $MIG104_N, 089–091, the reviewed files at the pin as at $BASELINE_COMMIT (sha256 and md5, MIG107_SUMS and MIG104_SUMS);",
            "— and one migration added, ${MIG109_LAST} (MIG109_SUMS: its sha256 and md5, added and never modified, its _schema_checks statement 089's byte for byte), with 5.18.107's ${MIG107_LAST} and 5.18.104's $MIG104_N, 089–091, the reviewed files at the pin as at $BASELINE_COMMIT (sha256 and md5, MIG107_SUMS and MIG104_SUMS);",
            why="A0 ok line: the migrations")
    doc.sub("the quoting files $EXPECTED_VERSION keeps — QuoteOrganization, TenantProfile and QuoteTaxLine among them — master, the switch checks (lib/SalesFollowupChecks.php), the migration runner, 089–092, $BASELINE_VERSION's event processor, NotificationService, the switch tool and its ladder, evo_webhook.php and the watchdog, and 5.18.105's masked log lines that $EXPECTED_VERSION keeps (evo_webhook.php, cron_quote_wa.php, the Cashbook's post handler and the others, PluginLog and the report) unchanged: the same pinned sha256 in both release commits; webhook.php, PublicPriceFeed, AlertService, Handover, the follow-up run and its policy, which $EXPECTED_VERSION changes, are not among them (root docs/77 §QF.15), each new form pinned with the delta, webhook.php's sign-off line still 5.18.101's (the QS checks, read at the pin);",
            "the quoting files $EXPECTED_VERSION keeps — QuoteOrganization, TenantProfile and QuoteInPlay among them — master, the switch checks (lib/SalesFollowupChecks.php), the migration runner, 089–092, 5.18.107's event processor and NotificationService, the switch tool's ladder, evo_webhook.php and the watchdog, and 5.18.105's masked log lines that $EXPECTED_VERSION keeps (webhook.php, evo_webhook.php, cron_quote_wa.php, the Cashbook's post handler and the others, PluginLog and the report) unchanged: the same pinned sha256 in both release commits, webhook.php's sign-off line still 5.18.101's (the QS checks); QuoteTaxLine, the switch tool, PublicPriceFeed, AlertService, WinBack, the follow-up run and its policy, which $EXPECTED_VERSION changes, are not among them (root docs/81 §R.6), each new form pinned with the delta;",
            why="A0 ok line: what is kept")
    ctx.setdefault("defined_by_later_parts", []).append(("MIG109_LAST", "partB's A0 ok line names ${MIG109_LAST}; partMG defines it"))

    # ── B2 — cron/master.php: 5.18.104's, which 5.18.105 through 5.18.109 keep ──
    master = const(doc, "MASTER")
    m = one(repo, plugin, (base_src, base, pin), master)
    if master in d109 or master not in kept:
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
        ("# 5.18.104's master.php, which 5.18.105, 5.18.106, 5.18.107 and 5.18.108 keep byte for byte:",
         "# 5.18.104's master.php, which 5.18.105 through 5.18.109 keep byte for byte:"),
        ("# cron/master.php — 5.18.105, 5.18.106, 5.18.107 and 5.18.108 keep 5.18.104's byte for byte: 5.18.92's lock, ruling\n"
         "# R1's four jobs last (A0) — so this is the regression: master's lock code and",
         "# cron/master.php — 5.18.105 through 5.18.109 keep 5.18.104's byte for byte: 5.18.92's lock, ruling\n"
         "# R1's four jobs last (A0) — so this is the regression: master's lock code and"),
        ("# its auto-pull retired; cron/master.php is 5.18.104's (5.18.92's lock, ruling R1's four jobs last — none of 5.18.105,\n"
         "# 5.18.106, 5.18.107 and 5.18.108 changed it),\n",
         "# its auto-pull retired; cron/master.php is 5.18.104's (5.18.92's lock, ruling R1's four jobs last — none of 5.18.105\n"
         "# through 5.18.109 changed it),\n"),
    ], why="master comments")
    doc.must(f'MASTER_PIN_SHA256="{m}"   # 5.18.104\'s master.php, which 5.18.105 through 5.18.109 keep byte for byte:', 1)

    # ── B3 — the event processor: one line in all three; the probes' closures at both commits; the measured values ──
    for f in EP_FILES:
        if f in d109 or f not in kept:
            raise SystemExit(f"PART B: {f} is changed by 5.18.109, or not kept — B3's reading would be wrong")
        one(repo, plugin, (base_src, base, pin), f)
    pin_ep, base_ep = show(pin, "cron/event_processor.php"), show(base, "cron/event_processor.php")
    pin_lines = [l for l in lines_of(pin_ep) if l.startswith("$_epWorkerOwned = ")]
    base_lines = [l for l in lines_of(base_ep) if l.startswith("$_epWorkerOwned = ")]
    if base_lines != [EP_LINE] or pin_lines != [EP_LINE]:
        raise SystemExit(f"PART B: the worker-owned lists are not 5.18.107's one line in both commits (base {base_lines}, pin {pin_lines})")
    for c, txt in ((base, base_ep), (pin, pin_ep)):          # A6's text needles, as A6 counts them on the pin's file
        if sum(1 for l in lines_of(txt) if "ai.media" in l) != 2:
            raise SystemExit(f"PART B: {c[:7]}'s event processor does not name ai.media on A6's 2 lines")
    if sum(1 for l in lines_of(pin_ep) if "    $events = $bus->consume(20);" in l) != 1 \
            or sum(1 for l in lines_of(pin_ep) if "    if (empty($events)) return; // nothing to process" in l) != 1 \
            or sum(1 for l in lines_of(pin_ep) if "    $_epUg = StaffJobsGate::applies(" in l) != 1:
        raise SystemExit("PART B: the pin's event processor is not as A6's early-return and country-gate counts read it")
    for v, libs in (("EP_PHP", EP_LIBS), ("B2_PHP", B2_LIBS), ("P90_PHP", P90_LIBS)):
        lit = "    foreach ([" + ", ".join(f'"{l}"' for l in libs) + '] as $l) require_once $root . "/lib/$l.php";\n'
        if doc.t.count(lit) != 1:
            raise SystemExit(f"PART B: {v}'s lib list is not the one partB reads")
    ep_start = [f"lib/{l}.php" for l in EP_LIBS] + ["cron/event_processor.php"]
    ep_close_b, ep_close_p = require_closure(show, base, ep_start), require_closure(show, pin, ep_start)
    for c, cl in ((base, ep_close_b), (pin, ep_close_p)):
        if sorted(cl & d109) != ["lib/AlertService.php", "lib/FollowUpPolicy.php"]:
            raise SystemExit(f"PART B: the event processor's require closure at {c[:7]} meets 5.18.109's delta in "
                             f"{sorted(cl & d109)}, not AlertService and FollowUpPolicy — the comment written below would be wrong")
    extra = sorted(ep_close_p - ep_close_b)
    if [f for f in extra if f not in kept] or [f for f in sorted(ep_close_b - ep_close_p) if f not in d109]:
        raise SystemExit(f"PART B: the processor's closure at the pin adds a file that is not kept ({extra}), or loses one "
                         "that 5.18.109 does not change")
    ctx.update(ep_closure=(len(ep_close_b), len(ep_close_p), extra))
    # A6's ok and NO-GO name what A6 reads (the review of cut 2: TEXT-TRUTH-08): F-AC1's files (root docs/82 §AC.16),
    # every runtime file naming BalanceSign at the pin, are in 5.18.109's delta and loaded by none of A6's probes
    fr_ = subprocess.run(["git", "-C", repo, "grep", "-l", "BalanceSign", pin, "--", plugin, f":!{plugin}/tests",
                          f":!{plugin}/SAFETY.md"], capture_output=True)
    fac1 = {l.split(":", 1)[1][len(plugin) + 1:] for l in fr_.stdout.decode().split("\n") if l}
    a6_load = ep_close_p.union(*(require_closure(show, pin, [f"lib/{l}.php" for l in libs]) for libs in (B2_LIBS, P90_LIBS)))
    if fr_.returncode != 0 or "lib/BalanceSign.php" not in fac1 or not fac1 <= d109 or fac1 & a6_load:
        raise SystemExit(f"PART B: F-AC1's files are not in 5.18.109's delta, or A6's probes load {sorted(fac1 & a6_load)} "
                         "— A6's narrowed text would be wrong")
    doc.sub('  [ -z "$A6_BAD" ] || stop "NO-GO (South Sudan): the pin does not keep South Sudan exactly as it is, or the check '
            'could not be made:$A6_BAD',
            '  [ -z "$A6_BAD" ] || stop "NO-GO (South Sudan): the pin does not keep South Sudan\'s event processor, Batch 2 '
            'rules or send policy exactly as they are, or the check could not be made:$A6_BAD', why="A6's NO-GO: what A6 reads")
    doc.sub('  ok "A6 South Sudan stays exactly as it is: the pin\'s event processor',
            '  ok "A6 South Sudan stays exactly as it is in its event processor, Batch 2 rules and send policy — F-AC1\'s '
            'balance readers are not A6\'s (root docs/82 §AC.16): the pin\'s event processor', why="A6's ok: what A6 reads")
    for name, libs in (("B2", B2_LIBS), ("P90", P90_LIBS)):
        for c in (base, pin):
            cl = require_closure(show, c, [f"lib/{l}.php" for l in libs])
            if cl & d109 or len(cl) < len(libs):
                raise SystemExit(f"PART B: the {name} probe's require closure at {c[:7]} meets 5.18.109's delta "
                                 f"({sorted(cl & d109)}) — its signature cannot carry by identity")
            for f in cl:
                one(repo, plugin, (base, pin), f)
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
    doc.sub('EP_PIN_LIST="' + esc(EP_LINE) + '"   # the line 771a3c1 and the pin both carry (from Git): A6 and R13, R6 and VN-CA3 after the copy, RB after a rollback\n',
            'EP_PIN_LIST="' + esc(EP_LINE) + '"   # the line 3767406 and the pin both carry (5.18.107\'s, from Git): A6 and R13, R6 and VN-CA3 after the copy, RB after a rollback\n',
            why="EP_PIN_LIST's comment")
    doc.lines_between("# 5.18.107 (root docs/76 §T.2), kept by 5.18.108: one probe run of its own for wa.no_ai_alert (EP_PHP's fourth",
                      "# R13 and RB.",
        "# 5.18.107 (root docs/76 §T.2), kept by 5.18.108 and 5.18.109: one probe run of its own for wa.no_ai_alert (EP_PHP's\n"
        "# fourth argument), in the signatures' own form — 5.18.107's processor, live (3767406), pinned and rolled back to\n"
        "# alike, leaves the alert for its worker on Uganda (EP_NOAI_PIN_UG) and settles it done as unknown on South Sudan\n"
        "# (EP_NOAI_DONE). Read by A6, R13 and RB.", why="the no-AI probe's comment")
    doc.lines_between("# 5.18.105 and 5.18.106 kept cron/event_processor.php and lib/NotificationService.php byte for byte; 5.18.107 changed",
                      "# rollback.",
        "# 5.18.105 and 5.18.106 kept cron/event_processor.php and lib/NotificationService.php byte for byte; 5.18.107 changed\n"
        "# both (root docs/76 §T.2: wa.no_ai_alert joined Uganda's worker-owned list; F-8), and 5.18.108 and 5.18.109 keep\n"
        "# 5.18.107's byte for byte. The live code (3767406), the pin and the rollback all run 5.18.107's processor — but the\n"
        "# files it loads include lib/AlertService.php and lib/FollowUpPolicy.php, which 5.18.109 changes again, so its\n"
        "# signatures are measured on the release commit (root docs/81 §R.6.1; wip/derive-5.18.109/measure109.sh, 3767406\n"
        "# its control): the same values — UG_SIGNATURE and UG_PIN_SIGNATURE, its Uganda run, and SS_SIGNATURE, its South\n"
        "# Sudan one. EP_PIN_LIST is the one line all three carry: A6 and R13 grep it, R6 and VN-CA3 after the copy, RB after a\n"
        "# rollback.", why="event processor comment")
    doc.subs([
        ("# 5.18.104 (root docs/73 §H.3.2), kept by 5.18.105 through 5.18.108: on Uganda the processor leaves ai.media (and\n",
         "# 5.18.104 (root docs/73 §H.3.2), kept by 5.18.105 through 5.18.109: on Uganda the processor leaves ai.media (and\n"),
        ("# lib/NotificationService.php, 771a3c1's — the pin's, which 5.18.108 keeps — and the files they load as a rollback puts\n",
         "# lib/NotificationService.php, 5.18.107's — the pin's too — and the files they load as a rollback puts\n"),
        ("  # 5.18.107 (root docs/76 §T.2), kept by 5.18.108: the assistant-off alert, a run of its own — the live code (771a3c1)\n",
         "  # 5.18.107 (root docs/76 §T.2), kept by 5.18.108 and 5.18.109: the assistant-off alert, a run of its own — the live\n"
         "  # code (3767406)\n"),
        ("# 5.18.108 (root docs/77 §QF.15): the rollback leaves 771a3c1's list, which the pin carries too",
         "# 5.18.109 (root docs/81 §R.6): the rollback leaves 3767406's list — 5.18.107's, which the pin carries too"),
    ], why="event processor comments")
    doc.must("  # code (3767406)\n  # and the pin each leave it for its worker on Uganda and settle it done as unknown on South Sudan\n", 1,
             why="A6's comment reads on")
    doc.must(EP_DEFAULT, 1, why="EP_PHP's default list is the five pairs, once")
    for l, k in EP_CALL_LINES:
        doc.must(l + "\n", 1, why="an existing ep_run line, byte for byte")
        if len(re.findall(r'ep_run "\$[A-Z_]+" (?:uganda|south-sudan)\)', l)) != k or l.count("ep_run ") != k:
            raise SystemExit(f"PART B: an existing ep_run line does not hold exactly {k} call(s) without a third argument: {l[:80]}")
    if sum(k for _, k in EP_CALL_LINES) != 9:
        raise SystemExit("PART B: the existing ep_run calls are not nine")
    doc.must('wa.no_ai_alert:3)"', 8, why="A6's four, R13's two and RB's two probe calls")
    # 5.18.108's spent edits, asserted as text (their anchors were 5.18.107's): A6 and RB on EP_NOAI_PIN_UG, one list
    doc.must('  [ "$NA_LIVE_UG|$NA_LIVE_SS" = "$EP_NOAI_PIN_UG|$EP_NOAI_DONE" ] || A6_BAD="$A6_BAD live-no-ai-alert-not-measured"\n', 1)
    doc.must('[ "$NA_RB_UG|$NA_RB_SS" = "$EP_NOAI_PIN_UG|$EP_NOAI_DONE" ]; } && ok "RB the event processor is $BASELINE_VERSION\'s', 1)
    doc.must('grep -qxF -- "$EP_PIN_LIST" "$DEST/cron/event_processor.php" 2>/dev/null || RB_REF="$RB_REF batch1:event-processor"', 1)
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
        raise SystemExit("PART B: QF_HOOKS no longer reads lib/AlertService.php, or 5.18.109 does not change it")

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
    # R6's two 5.18.89 hand-over lines: 3767406 already carries the keyed forms (5.18.108), the pin too; lib/Handover.php is
    # no longer in the delta, so the sweep does not reach it — asserted here as text. RB's grep is re-pointed to the keyed
    # signature, which 3767406 carries (as written it read 771a3c1's, and every rollback would record batch2:handover).
    ho_old = "            $sent = $alerts->handover($convId, $phone, $channel, $reason, $owner);"
    ho_new = "            $sent = $alerts->handover($convId, $phone, $channel, $reason, $owner, $alertKey);"
    sig_old = "public function handover(int $convId, string $phone, string $channel, string $reason, ?LineOwner $owner = null): array"
    sig_new = "public function handover(int $convId, string $phone, string $channel, string $reason, ?LineOwner $owner = null, string $key = ''): array"
    for f, old_l, new_l in (("lib/Handover.php", ho_old, ho_new), ("lib/AlertService.php", sig_old, sig_new)):
        for c in (base, pin):
            t = show(c, f)
            if sum(new_l in l for l in lines_of(t)) != 1 or sum(old_l in l for l in lines_of(t)) != 0:
                raise SystemExit(f"PART B: {f} at {c[:7]} does not carry the keyed hand-over line once and the old form never")
    if "lib/Handover.php" in d109 or "lib/Handover.php" not in kept:
        raise SystemExit("PART B: lib/Handover.php is in 5.18.109's delta, or not kept")
    doc.must("grep -qF '" + ho_new + "' \"$DEST/lib/Handover.php\" 2>/dev/null && grep -qF '            $this->handoverOwner($channel));' \"$DEST/workers/AiReplyWorker.php\" 2>/dev/null || R6_BAD=\"$R6_BAD ai-worker:no-owner-handover\"", 1,
             why="R6's hand-over call, 5.18.108's keyed form")
    sig_new_dq = sig_new.replace("$", "\\$")
    doc.must("grep -qF \"" + sig_new_dq + "\" \"$DEST/lib/AlertService.php\" 2>/dev/null || R6_BAD=\"$R6_BAD alerts:no-handover\"", 1,
             why="R6's signature, 5.18.108's keyed form")
    doc.sub("grep -qF '" + sig_old + "' \"$DEST/lib/AlertService.php\" 2>/dev/null || RB_REF=\"$RB_REF batch2:handover\"",
            "grep -qF \"" + sig_new_dq + "\" \"$DEST/lib/AlertService.php\" 2>/dev/null || RB_REF=\"$RB_REF batch2:handover\"   # 5.18.109 (root docs/81 §R.6 RD21): 3767406's signature, the hand-over's key added by 5.18.108",
            why="RB reads 3767406's AlertService::handover signature")
    doc.mustnot(sig_old, why="no reader of 771a3c1's signature is left")
    for f, nd in DOUBLED:
        for c, want in ((base, 1), (pin, 2)):
            got = sum(1 for l in lines_of(show(c, f)) if nd in l)
            if got != want:
                raise SystemExit(f"PART B: R6's needle in {f} reads {got} lines at {c[:7]}, not {want} (MAP partB, the doubled needles)")
    sw = grep_sweep(doc, show, base, pin, d109)
    bad = [r for r in sw if not r[7]]
    if bad:
        raise SystemExit("PART B: literal greps on 5.18.109's files do not hold where they judge: "
                         + "; ".join(f"line {r[0]} {r[1]} ({r[2]}, {r[3][0]}) base {r[5]} pin {r[6]}" for r in bad[:6]))
    moved = [r for r in sw if r[5] != r[6]]
    if any(r[2] == "either" for r in moved):
        raise SystemExit("PART B: a literal grep on a changed file reads differently at 3767406 and the pin, and the sweep "
                         "cannot tell which it judges: " + str([r[:4] for r in moved if r[2] == "either"]))
    got_moved = sorted((r[1], r[4]) for r in moved)
    if len(sw) < SWEEP_FLOOR or got_moved != sorted((f, nd) for f, nd in DOUBLED) \
            or any((r[2], r[3][0], r[5], r[6]) != ("pin", "present", 1, 2) for r in moved):
        raise SystemExit(f"PART B: the sweep read {len(sw)} greps (floor {SWEEP_FLOOR}), {len(moved)} of them different at "
                         f"3767406 and the pin — not R6's three needles Part E repeats, each present, 1 → 2, judged at the "
                         f"pin: {[(r[0], r[1], r[2], r[5], r[6]) for r in moved]}")
    per_file = {}
    for r in sw:
        per_file[r[1]] = per_file.get(r[1], 0) + 1
    if per_file != SWEEP_FILES or len(sw) != SWEEP_FLOOR:
        raise SystemExit(f"PART B: the sweep reads {dict(sorted(per_file.items()))} file by file, not SWEEP_FILES — a "
                         "grep lost in one file must not pass behind one gained in another")
    wa = sorted((r[2], r[3]) for r in sw if r[1] == "includes/api/api_whatsapp.php")
    if wa != SWEEP_WA or "includes/api/api_whatsapp.php" not in changed:
        raise SystemExit(f"PART B: the sweep's greps of includes/api/api_whatsapp.php are {wa}, not R6's three (the route "
                         "counted 4 after the copy and after a rollback, 5.18.85's sender line absent) — partA's HELD "
                         "move rests on them")
    ctx.update(grep_sweep=(len(sw), len(moved)))

    # ── B6 — T1 and T4: their files unchanged; their counts measured on the release commit ──
    for f in [t1, t4] + T1_READS_KEPT + T1_READS_OUT:
        if f in d109:
            raise SystemExit(f"PART B: 5.18.109 changes {f}, which T1 or T4 runs or reads")
        one(repo, plugin, (base, pin), f)
    if [f for f in T1_READS_KEPT if f not in kept] or [f for f in T1_READS_OUT if f in kept]:
        raise SystemExit("PART B: the files T1 reads are not kept as its comment says")
    tabs = sorted(f for f in d109 if f.startswith("tabs/"))
    libs_added = sorted(f for f in added if f.startswith("lib/"))
    # cut 2: F-AC1 changes two more tab pages (the Inbox header, the collect-payment screen) and adds lib/BalanceSign.php
    if tabs != ["tabs/engage/wa_inbox.php", "tabs/help/training.php", "tabs/sales/collect_payment.php"] or len(libs_added) != 3 \
            or [f for f in tabs if f in added]:
        raise SystemExit(f"PART B: 5.18.109 changes {tabs} and adds {len(libs_added)} lib classes, not cut 2's three tab pages "
                         "and three")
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
    tests_added = sorted(f for f in added if f.startswith("tests/"))
    qf_new = [f.split("/")[-1] for f in tests_added if f.startswith("tests/quote_followup/") and not f.split("/")[-1].startswith("mutants_")]
    qf_mut = [f.split("/")[-1] for f in tests_added if f.startswith("tests/quote_followup/mutants_")]
    fx_new = [f.split("/")[-1] for f in tests_added if f.startswith("tests/fixtures/")]
    top_new = [f for f in tests_added if re.fullmatch(r"tests/test_[a-z0-9_]+\.php", f)]   # cut 2: F-AC1's test_balance_sign
    if len(qf_new) + len(qf_mut) + len(fx_new) + len(top_new) != len(tests_added) or top_new != ["tests/test_balance_sign.php"]:
        raise SystemExit("PART B: an added test is outside tests/quote_followup/ and tests/fixtures/, or the top-level one is not "
                         "F-AC1's tests/test_balance_sign.php")
    from partA import wrap, enum
    notrun = wrap("tests/fixtures/r107_revert.php) and 5.18.108's (tests/quote_followup/QB_build.php, QG_prompt.php, "
                  "QT_followup.php, QV_web.php, QY_yes.php, YB_boundary.php and mutants_QF.php, and "
                  "tests/fixtures/r108_revert.php) and 5.18.109's (tests/quote_followup/" + enum(qf_new, "and")
                  + ", their weakened copies " + enum(qf_mut, "and") + ", tests/fixtures/" + enum(fx_new, "and")
                  + ", and " + enum(top_new, "and") + ") too — they build their books, serve the plugin or a fake service on HTTP servers of their own, or start "
                  "the relay on a port of their own.", "# ")
    doc.sub("# 5.18.96 — the two of its tests the server runs under its own PHP, kept by 5.18.97 through 5.18.108 (which change\n",
            "# 5.18.96 — the two of its tests the server runs under its own PHP, kept by 5.18.97 through 5.18.109 (which change\n",
            why="the tests-not-run comment")
    doc.lines_between("# tests/fixtures/r107_revert.php) and 5.18.108's (tests/quote_followup/QB_build.php, QG_prompt.php, QT_followup.php,",
                      "# own.", notrun, why="the tests-not-run comment names 5.18.109's tests")
    for f in tests_added:
        if notrun.count(f.split("/")[-1]) != 1:
            raise SystemExit(f"PART B: the tests-not-run comment does not name {f} once")
    doc.must(notrun + "\nT1_TEST=\"", 1, why="the tests-not-run comment ends on T1_TEST")
    doc.sub("# the tree judged (4), the allowed list against the SPEC (6). 5.18.108 changes no tab page and adds 3 lib\n"
            "# classes, which T4 scans: the count is measured on the release commit (root docs/77 §QF.15.3 QD23;\n"
            "# wip/derive-5.18.108/measure108.sh).\n",
            f"# the tree judged (4), the allowed list against the SPEC (6). 5.18.109 changes three tab pages and adds {len(libs_added)} lib\n"
            "# classes, which T4 scans: the count is measured on the release commit (root docs/81 §R.6.1;\n"
            "# wip/derive-5.18.109/measure109.sh).\n", why="T4 comment")
    t1n = t1v.split(" ")[0]
    doc.lines_between("# Until it is pinned here the script refuses to run (below) rather than accept any count. 5.18.108 changes neither T1 nor",
                      "# a fact of Git — and A22-T1 refuses, before anything changes, wherever this server's run does not.",
        "# Until it is pinned here the script refuses to run (below) rather than accept any count. 5.18.109 changes neither T1 nor\n"
        "# any file T1 reads (lib/CashbookService.php, ConfigVault, TenantProfile and SqliteStore, each kept by its sha256 above;\n"
        "# StoreInterface outside the release delta, A0); T1's books are made by SqliteStore::create, so 089–093 apply on them,\n"
        f"# 093 since 5.18.109. The count ({t1n}) is measured on the release commit (root docs/81 §R.6.1;\n"
        "# wip/derive-5.18.109/measure109.sh, 3767406 its control) and by 5.18.109's two release-suite runs (root docs/81\n"
        "# §R.5): a run count, not a fact of Git — and A22-T1 refuses, before anything changes, wherever this server's run does\n"
        "# not.", why="T1 count comment")
    doc.must("wherever this server's run does\n# not.\nT1_SIGNATURE=\"", 1, why="T1's comment ends on its signature")

    # ── B7 — Q-G1's and Q-CA1's texts; Q-CA1 reads the catalogue's counts, the pin's from Git ──
    for f in ("includes/post/post_cashbook.php", "cron_quote_wa.php", "lib/UcrmQuoteLinks.php", "lib/UcrmQuoteLines.php",
              "lib/UcrmCatalogue.php", "lib/QuoteInPlay.php", sna[0], sna[1]):
        if f not in kept or f in d109:
            raise SystemExit(f"PART B: {f} is not among the files 5.18.109 keeps — Q-G1's and Q-CA1's texts would be wrong")
    if "assets/shop/catalogue.json" not in changed or "lib/PublicPriceFeed.php" not in changed:
        raise SystemExit("PART B: assets/shop/catalogue.json or lib/PublicPriceFeed.php is not a file 5.18.109 changes")
    doc.sub("the quoting files $EXPECTED_VERSION keeps (QuoteOrganization, TenantProfile and QuoteTaxLine among them), the Cashbook's post handler",
            "the quoting files $EXPECTED_VERSION keeps (QuoteOrganization, TenantProfile and QuoteInPlay among them), the Cashbook's post handler",
            why="Q-G1's ok line")
    cat = lambda c: json.loads(show(c, "assets/shop/catalogue.json"))
    def cat_counts(d):
        items = d.get("items") if isinstance(d.get("items"), list) else []
        fees = sum(1 for i in items if isinstance(i, dict) and i.get("kind") == "fee")
        wh = sum(1 for i in items if isinstance(i, dict) and i.get("kind") == "withheld")
        kits = sum(1 for i in items if isinstance(i, dict) and i.get("kind") == "kit" and i.get("fees"))
        return f"array:{len(d)} items:{len(items)} fees:{fees} withheld:{wh} kits-with-fees:{kits}"
    want_cat, base_cat = cat_counts(cat(pin)), cat_counts(cat(base))
    if want_cat == base_cat or " fees:1 withheld:1 " not in want_cat or " fees:2 withheld:0 " not in base_cat:
        raise SystemExit(f"PART B: the pin's catalogue reads {want_cat} and 3767406's {base_cat} — Q-CA1's counts would not "
                         "show the Regulatory Fee as the one fee item and Support Charges withheld (docs/80 §FW.3.3)")
    ca1_prose = wrap(f"Q-CA1 — 5.18.99 (SPEC-quote-company §6), carried: the installed files are this release's by the sha256 THIS "
                     f"SCRIPT pins for each of its {n_pin} (R1 compared them with Git), the {n_a} it adds among them (three lib "
                     f"classes, migration 093 and its tests) and the {n_c} it changes; the {n_k} 5.18.108 files this release "
                     "must not touch — ECO Bank's module, its link on the CEO page, the Cashbook's service, its page, its tab, "
                     "its export, its routes and its post handler, api/index.php, cron_quote_wa.php, the quoting files 5.18.109 "
                     "keeps (QuoteOrganization, TenantProfile, QuoteInPlay, UcrmQuoteLinks, UcrmQuoteLines, UcrmCatalogue), "
                     "lib/SalesNumbersAdmin.php and its page, master, the switch checks, the migration runner and the rest — "
                     "are still 5.18.108's by theirs, and master.php and main.php are the reviewed ones byte for byte; php -l, "
                     "under the container's own PHP, passes on every changed or new PHP file as installed (the test files said "
                     "apart: copied, never run on the server); and the installed assets/shop/catalogue.json, which php -l does "
                     "not read and Part Q builds from, decodes to an array under the container's PHP with the pin's counts — "
                     "its items, its fee items, its withheld items and the kits that carry fees (CA1_CAT_PIN, read off Git by "
                     "the derivation; root docs/80 §FW.3.3), so 5.18.109's catalogue is shown installed: one fee item, the "
                     "kit's one-time fee, and one withheld item, the support product Part FW withholds. 5.18.98's CA1 is "
                     "this check, carried.", "# ")
    doc.lines_between("# Q-CA1 — 5.18.99 (SPEC-quote-company §6), carried: the installed files are this release's by the sha256 THIS SCRIPT pins",
                      "# 5.18.108's two fees are shown installed. 5.18.98's CA1 is this check, carried.", ca1_prose, why="Q-CA1's comment")
    doc.must(ca1_prose + "\nCA1_BAD=\"\"", 1, why="Q-CA1's comment ends on its first line of code")
    old_cat = re.findall(r'(?m)^CA1_CAT_PIN="([^"]+)"   # 5\.18\.108 \(root docs/77 §QF\.4\.1\): the pin\'s catalogue, from Git \(771a3c1\'s read [^)]+\)$', doc.t)
    if len(old_cat) != 1:
        raise SystemExit("PART B: CA1_CAT_PIN is not 5.18.108's one line")
    doc.line('CA1_CAT_PIN="',
             f'CA1_CAT_PIN="{want_cat}"   # 5.18.109 (root docs/80 §FW.3.3): the pin\'s catalogue, from Git (3767406\'s read {base_cat})',
             why="CA1_CAT_PIN")
    doc.sub('$fe = 0; $kf = 0; foreach ($it as $i) { if (!is_array($i)) continue; if (($i["kind"] ?? "") === "fee") $fe++; if (($i["kind"] ?? "") === "kit" && !empty($i["fees"])) $kf++; } echo "array:" . count($d) . " items:" . count($it) . " fees:" . $fe . " kits-with-fees:" . $kf;',
            '$fe = 0; $wh = 0; $kf = 0; foreach ($it as $i) { if (!is_array($i)) continue; if (($i["kind"] ?? "") === "fee") $fe++; if (($i["kind"] ?? "") === "withheld") $wh++; if (($i["kind"] ?? "") === "kit" && !empty($i["fees"])) $kf++; } echo "array:" . count($d) . " items:" . count($it) . " fees:" . $fe . " withheld:" . $wh . " kits-with-fees:" . $kf;',
            why="CA1_CAT counts the withheld items too")
    doc.must('[ "$CA1_CAT" = "$CA1_CAT_PIN" ] || CA1_BAD="$CA1_BAD assets/shop/catalogue.json:${CA1_CAT:-unread}"\n', 1)
    doc.sub("the quoting files $EXPECTED_VERSION keeps (QuoteOrganization, TenantProfile, QuoteTaxLine), $SNA_LIB, its page and its readers,",
            "the quoting files $EXPECTED_VERSION keeps (QuoteOrganization, TenantProfile, QuoteInPlay), $SNA_LIB, its page and its readers,",
            why="Q-CA1's ok line: the kept quoting files")
    doc.sub("assets/shop/catalogue.json decodes with the pin's counts ($CA1_CAT: its fee items installed)\"",
            "assets/shop/catalogue.json decodes with the pin's counts ($CA1_CAT: one fee item, the kit's one-time fee, and one withheld item, the support product Part FW withholds)\"",
            why="Q-CA1's ok line: the catalogue")
    for s in ("which 5.18.105, 5.18.106, 5.18.107 and 5.18.108 keep byte for byte:", "kept by 5.18.97 through 5.18.108",
              "kept by 5.18.105 through 5.18.108: on Uganda", "5.18.108 changes no tab page", "5.18.108 changes neither T1",
              "QuoteOrganization, TenantProfile and QuoteTaxLine among them", "QuoteOrganization, TenantProfile, QuoteTaxLine)",
              "— and no migration: 5.18.107's", "the live code (771a3c1)", "the line 771a3c1 and the pin both carry",
              "the rollback leaves 771a3c1's list", "5.18.108's two fees are shown installed", "(three lib classes and its tests)",
              "measure108.sh, 771a3c1 its control", "771a3c1's — the pin's, which 5.18.108 keeps",
              "which 5.18.105, 5.18.106 and 5.18.107 keep byte for byte:", "kept by 5.18.97 through 5.18.107",
              "QuoteOrganization, TenantProfile and PublicPriceFeed", "bf29cbd's list"):
        doc.mustnot(s, why="no 5.18.108-only (or 5.18.107-only) carried wording left in partB's places")
