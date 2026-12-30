# Part T — the carried texts (root docs/77 §QF.15): what 5.18.107's script said of the release it deploys or rolls back,
# re-pointed now that 771a3c1 (5.18.107) is live and the rollback target and the pin (5.18.108, Part QF) the release.
# Carried from wip/derive-5.18.107/partT.py, whose edits are spent (they turned 5.18.106's words into 5.18.107's): its
# method — every fact a new text states read off Git first, then asserted (old, new, 1) substitutions, then the body
# checked for the old wordings and the new — and its Git assertions are reused, re-pointed (wip/derive-5.18.108/MAP.md,
# partT; root docs/77 §QF.15.3 decides where the map and the design differ). Runs after partA … partDV, before partH.
#   T1 the carried texts: 088's and BA1's migrations, BK3's links, the cash probes' and readings' old code and new, A24,
#      QC-RB2 before and after and in V1, the uCRM catalogue's note (QC-G1), QF-G1's one form and 090's line, Part V's,
#      Part O's and Part P's RB notes, P7's baseline, TN, the put-back's sentence and PUTBACK_HAZARD's first half,
#      BASE_DIFFERS, BR1 and its after-a-rollback note, Q-G1, A22 and R23 (public.php, which 5.18.108 keeps), LM's call
#      site, V6, Q-CA5, R7's comment and 5.18.98's R7 history, RB's quoting code and its quoting records, the summary's
#      D9 note, R16's comment and four comments that still named 5.18.103 as live (MAP critic:identity-sweep); R19's
#      note names its rule (the 30 Nov record: a run in a cycle begun two minutes or more after the copy).
#   T2 the files 5.18.108 changes: PERSONA's DF-1 comment (lib/BrainContext.php, lib/DishNetAiBrain.php) and its two
#      signatures put in MEASURED as expected (root docs/77 §QF.15.3 QD23: the driver writes no committed script until the
#      rehearsal has measured them on the release commit); the QS comments, QS_TEXT_PIN's comment and QS-G1's ok line
#      (webhook.php: whQuoteFees and the staff summary's monthly figures, never the sign-off lines); AC_L1_SUMS re-derived
#      from the pin and AC-CA2's reason (QD22: every webhook.php hunk is whQuoteFees' definition or behind
#      FeeProducts::on, and the drive loads only whLog and whQuotationEmail, byte for byte in both — asserted from Git).
#   T3 VN-CA4 in --after-only takes OF-CA3's form (QD8): one note that the deploy run judged it, no baseline read; the
#      copy's start, from the deploy's state file (QF_COPY_UNIX), splits the late counts alone.
# Comments and printed words only, but T3's branch and AC_L1_SUMS' value. No product's, plan's or person's name, no price
# and no amount is written: the Part QF switches and functions are named, nothing they price. Left to partMG (QD3, QD5):
# VN-M1's, OF-M1's, OF-M2's and QF-CA1's "adds only 092" texts, db_judge and the DEPLOY step's state line (QD8 needs its
# QF_COPY_UNIX kept, asserted below); to partA: V4's comment and the copy line; to partH: the header's QS and Q-G1 lines.
import re, subprocess, textwrap, json, os.path
from d108lib import git, sha_at, delta

V107, V108 = "5.18.107", "5.18.108"
# the work branch's figures (root docs/77 §QF.15.1), asserted equal to Git's at the pin, never written from them
N_ADDED, N_CHANGED, N_KEPT, N_TESTS = 11, 41, 492, 8   # cut 2 (13 Dec): three test files more changed
LIB_ADDED = ["lib/FeeProducts.php", "lib/PaymentClaim.php", "lib/QuoteYes.php"]
NEW_CLASSES = ["FeeProducts", "QuoteYes", "PaymentClaim"]
# files the new texts call kept by 5.18.108: each in PREV_KEPT_SHA256S, outside the delta, the same at 771a3c1 and the pin
KEPT_NAMED = ["lib/KycService.php", "lib/UcrmQuoteLines.php", "lib/KycCrmSync.php", "lib/QuotationService.php",
              "cron_quote_wa.php", "lib/SalesNumbersAdmin.php", "tabs/engage/wa_ai_setup.php", "lib/CashbookService.php",
              "tools/cash_in_hand.php", "lib/UcrmCatalogue.php", "tabs/sales/ucrm_catalogue.php", "lib/QuoteAgentCopy.php",
              "includes/api/api_cron_debug.php", "includes/api/api_products_admin.php", "tabs/sales/applications.php",
              "tabs/sales/send_quote.php", "tabs/sales/kyc_form.php", "lib/QuoteOrganization.php", "lib/UcrmClientTarget.php",
              "lib/UcrmLeadSync.php", "lib/PluginQuotePdf.php", "profiles/uganda.json", "lib/TenantProfile.php",
              "lib/QuotePdfSource.php", "lib/UcrmQuoteLinks.php", "lib/StaffJobsGate.php", "lib/MigrationRunner.php",
              "lib/SalesFollowupChecks.php", "lib/SalesFollowupLadder.php", "tools/sales_followup.php", "lib/QuoteTaxLine.php",
              "public.php", "includes/navigation.php", "includes/post/post_kyc.php", "migrations/089_quote_followups.sql",
              "migrations/090_wa_voice.sql", "migrations/091_wa_offers.sql", "migrations/092_wa_no_ai.sql"]
# files the new texts rest on that need not be in the kept list: outside the delta, the same at 771a3c1 and the pin
SAME_NAMED = ["tests/quote_agent_copy/drive.php", "tests/fixtures/fake_smtp_server.php", "tabs/admin/ceo_dashboard.php",
              "tabs/sales/more_menu.php"]
# files the new texts call changed by 5.18.108
CHANGED_NAMED = ["webhook.php", "lib/PublicPriceFeed.php", "prices.php", "shop.php", "tools/set_config.php",
                 "lib/DishNetAiBrain.php", "lib/BrainContext.php", "workers/AiReplyWorker.php", "cron/followup_run.php",
                 "lib/AlertService.php", "lib/Handover.php", "lib/FollowUpPolicy.php", "lib/ShopCatalogue.php",
                 "assets/shop/catalogue.json"]
# set_config's five Part QF keys (root docs/77 §QF.8.1): the only FLAGS keys the pin adds
QF_KEYS = ["quote_fees_enabled", "connection_quote_full_enabled", "connection_quote_yes_hours", "connection_quote_yes_reply",
           "connection_quote_yes_reply_unsure"]
# the web-direct quoting files (QC-RB2) and the only calls they make into a class 5.18.108 changes
WEB_DIRECT = ["lib/KycService.php", "lib/UcrmQuoteLines.php", "lib/KycCrmSync.php"]
WEB_DIRECT_CALLS = {("PublicPriceFeed", "planKey"), ("PublicPriceFeed", "planPrice"), ("ShopCatalogue", "nameKey"),
                    ("ShopCatalogue", "accessoryNameKeys")}
# what the cash readings, the uCRM catalogue's note, TN and P7 read through: no file they reach is in the delta
REACH_NONE = {"cash": ["lib/CashbookService.php", "lib/CashbookNonCashView.php", "tools/cash_in_hand.php",
                       "lib/PluginConfig.php", "lib/currency.php"],
              "catalogue": ["lib/UcrmCatalogue.php", "tabs/sales/ucrm_catalogue.php"],
              "owner rule": ["lib/SalesNumbersAdmin.php"], "P7": ["lib/QuoteAgentCopy.php"]}
P7_COMMIT = "994d660"   # 5.18.104's release commit (LM's control): P7's delta is its own over its parent, 5.18.103
# QD23: PERSONA's two signatures, MEASURED on the release commit by the rehearsal with K and Q on. Until the rehearsal has
# measured them, 5.18.105's value stands in and reads "expected", and the driver writes no committed script. Recording a
# measurement: the value it gave, PERSONA_MEASURED_ON (the commit, in full) and PERSONA_MEASURED_PHP (8.1.x, or 8.3.x with
# the reason the rehearsal could not run 8.1); it stands for the pin only while that commit's tree outside tests/ is the
# pin's.
PERSONA = {"PERSONA_SIGNATURE": "cases=12 same=12 differs=- control=same base-ignores=no",
           "PERSONA_RB_SIGNATURE": "cases=12 same=12 differs=- control=same base-ignores=no"}
PERSONA_MEASURED_ON = "f8881d4560327891419e345b480bd15cc57b7210"
PERSONA_MEASURED_PHP = "8.3.6 — no PHP 8.1 in the rehearsal's container (/usr/bin/php8.3 only; the stand-in docker runs the host's php); production runs 8.1.34"
PERSONA_PROV = ("root docs/77 §QF.15.3 QD23: A10's, R16's and RB's comparison (PERSONA_PHP) of 771a3c1's prompts with the "
                "pin's, in the rehearsal on the release commit with K and Q on in the files and the store row (QD31), on PHP "
                "8.1 where the rehearsal can run it, else 8.3 with the reason recorded; production runs PHP 8.1.34")
# §QF.16's product names are written nowhere, not even here: apply() reads them from the pin's catalogue (its fees) and
# asserts the script names none of them, in either case
# the 5.18.107-only wordings this part replaces: none may be left in the body (each specific to an anchor of this part)
GONE = ("5.18.106's code and 5.18.107's", "5.18.106 classes (G3)", "rollback target, handles them exactly as 5.18.107",
        "5.18.106 handles each", "5.18.106 retries and quotes each", "5.18.106 keeps each on the direct rules",
        "rollback target (5.18.106 here)", "the installed plugin is live 5.18.106", "the live plugin is 5.18.106",
        "every file bf29cbd tracks", "# under bf29cbd as Part V's", "# bf29cbd as Part O's",
        "continue under bf29cbd as its\n# switch (agent-cc)", "carried (root docs/76 §T.2): the masked lines in the pin, in bf29cbd",
        "5.18.107 changes nothing of how", "5.18.107 does not change cash in hand", "5.18.107 changes no figure",
        "5.18.107 changes no file of the Cashbook's", "5.18.107 changes none of the files they are read through",
        "rollback target, 5.18.106)", "5.18.107 changes it again", "copies 5.18.106's files", "5.18.106 quotes each itself",
        "its screen loses only", "its screen gains only", "adds only the screen's two-prices warning", "5.18.106 since 5.18.107",
        "(5.18.100 through 5.18.107)", "5.18.102 through 5.18.107 ─", "5.18.106 and 5.18.107 not at all —",
        "and 5.18.106 and 5.18.107 not at all, never", "only in the log lines it masks and their loader",
        "the one form 5.18.105 through 5.18.107 accept", "5.18.105 through 5.18.107: 090", "5.18.98 through 5.18.107 leave them",
        "5.18.97 through 5.18.107 do not change it", "unchanged by 5.18.107 (Q-G1", "5.18.107 changes lib/BrainContext.php",
        "5.18.107 changes two of its files", "5.18.107 adds one migration", "(on a first deploy, 092's row added", "db_mig107.)",
        "5.18.107's 40 —", "bf29cbd's runner", "(5.18.106, which this rollback puts back", "root docs/76 §T.7) — --redeploy",
        "webhook.php:2202391d", "has not completed a run of the retry job since the copy", "(5.18.103 here)", "a file of 5.18.103",
        "5.18.103 is live and", "lib/DishNetAiBrain.php is 5.18.90's through 5.18.103",
        "re-measured on the release commit by the rehearsal before pinning\n# (root docs/75 §L.10). 5.18.107",
        "the three files P7 changes (the delta 5.18.103 → the pin", "reached by nothing", "read by nothing", "writes nothing to the book")


def _kept(doc):
    head = 'PREV_KEPT_SHA256S="$(cat <<\'SUMS\'\n'
    if doc.t.count(head) != 1:
        raise SystemExit("PART T: PREV_KEPT_SHA256S's heredoc not found once")
    i = doc.t.index(head) + len(head)
    j = doc.t.index("\nSUMS\n)\"", i)
    out = set()
    for ln in doc.t[i:j].split("\n"):
        m = re.fullmatch(r"[0-9a-f]{64}  (\S+)", ln)
        if not m:
            raise SystemExit(f"PART T: a PREV_KEPT_SHA256S line is not '<sha256>  <file>': {ln[:80]!r}")
        out.add(m.group(1))
    return out


def _const(doc, name):
    got = re.findall(rf'(?m)(?:^|; ){name}="([^"]*)"', doc.t)
    if len(got) != 1:
        raise SystemExit(f"PART T: {name} is assigned {len(got)} times")
    return got[0]


def _heredoc(doc, name, word):
    head = f"{name}=\"$(cat <<'{word}'\n"
    if doc.t.count(head) != 1:
        raise SystemExit(f"PART T: {name}'s heredoc not found once")
    i = doc.t.index(head) + len(head)
    return doc.t[i:doc.t.index(f"\n{word}\n)\"", i)]


def _line_of(doc, prefix):
    hits = [l for l in doc.t.split("\n") if l.startswith(prefix)]
    if len(hits) != 1:
        raise SystemExit(f"PART T: {len(hits)} lines start with {prefix[:80]!r}, not 1")
    return hits[0]


def _wrap(text, lead="# "):
    out = textwrap.wrap(text, width=120, initial_indent=lead, subsequent_indent=lead, break_long_words=False,
                        break_on_hyphens=False)
    if any(len(l) > 120 for l in out):
        raise SystemExit(f"PART T: a comment line is longer than 120 characters: {[l for l in out if len(l) > 120][0]!r}")
    return "\n".join(out)


def _func(src, name, close):
    """A PHP function's lines, from the one declaring it to the first line after it equal to close (its brace)."""
    ls = src.split("\n")
    hits = [i for i, l in enumerate(ls)
            if re.match(r"^\s*((public|private|protected|static|final)\s+)*function\s+" + name + r"\s*\(", l)]
    if len(hits) != 1:
        raise SystemExit(f"PART T: function {name} is declared {len(hits)} times")
    j = hits[0]
    while j < len(ls) and ls[j] != close:
        j += 1
    if j == len(ls):
        raise SystemExit(f"PART T: function {name} has no closing {close!r}")
    return ls[hits[0]:j + 1]


def _closure(show, commit, start):
    """partB's reader: the files a set of PHP files reaches through require/include, transitively, at one commit."""
    rx = re.compile(r"""(?:require|include)(?:_once)?\s*\(?\s*(__DIR__|dirname\(__DIR__\)|\$pluginDir|\$root)\s*\.\s*['"]([^'"]+)['"]""")
    seen, readable, todo = set(), set(), list(start)
    while todo:
        f = todo.pop()
        if f in seen:
            continue
        seen.add(f)
        try:
            t = show(commit, f)
        except subprocess.CalledProcessError:
            continue
        readable.add(f)
        for m in rx.finditer(t):
            d = {"__DIR__": os.path.dirname(f), "dirname(__DIR__)": os.path.dirname(os.path.dirname(f))}.get(m.group(1), "")
            todo.append(os.path.normpath(os.path.join(d, m.group(2).lstrip("/"))))
    return readable


def _accessory_keys(catalogue, fee_aware):
    """ShopCatalogue::accessoryNameKeys over a catalogue.json, by load()'s rule at 771a3c1 (fee_aware False: every item not
    a kit is an accessory) or at the pin (a fee keeps its own kind; one with another period is dropped)."""
    d = json.loads(catalogue)
    key = lambda s: re.sub(r"\s+", " ", s).strip().lower()
    out = set()
    for it in d.get("items", []):
        if not isinstance(it, dict):
            continue
        name, slug = str(it.get("name", "")).strip(), str(it.get("slug", "")).strip()
        if name == "" or not re.fullmatch(r"[a-z0-9][a-z0-9-]{0,80}", slug):
            continue
        kind = "kit" if it.get("kind") == "kit" else "accessory"
        if fee_aware and it.get("kind") == "fee":
            if str(it.get("period", "")).strip() not in ("once", "month"):
                continue
            kind = "fee"
        if kind != "accessory":
            continue
        m = it.get("match", [name])
        match = [str(x).strip() for x in (m if isinstance(m, list) else [m]) if str(x).strip() != ""] or [name]
        out |= {key(x) for x in match}
    return out


def _wh_hunks(repo, plugin, base, pin):
    """webhook.php's hunks 771a3c1 → the pin (git diff -U0): each its header, its removed and its added lines."""
    hunks, cur = [], None
    for l in git(repo, "diff", "-U0", base, pin, "--", f"{plugin}/webhook.php").decode().split("\n"):
        if l.startswith("@@"):
            cur = {"head": l, "minus": [], "plus": []}
            hunks.append(cur)
        elif cur is not None and l[:1] == "-":
            cur["minus"].append(l[1:])
        elif cur is not None and l[:1] == "+":
            cur["plus"].append(l[1:])
    return hunks


GATES = ("if (FeeProducts::on(", "if ($qfFees !== null")


def _wh_judge(hunk, base_text):
    """QD22: a webhook.php hunk is whQuoteFees' definition, or every line it adds is a comment, a new variable set to an
    empty value, FeeProducts' require_once, a gate (FeeProducts::on or $qfFees !== null, and the whole block it opens), a
    wrapper holding only these, or the one "} elseif (…) {" that carries the condition its hunk removes, byte for byte.
    Returns (kind, problems)."""
    plus = list(hunk["plus"])
    while plus and plus[-1].strip() == "":
        plus.pop()
    if any(re.match(r"^function whQuoteFees\(", l) for l in plus):
        bad = []
        if hunk["minus"]:
            bad.append("the definition's hunk removes a line")
        if not plus or plus[0].strip() != "/**" or plus[-1] != "}":
            bad.append("the definition's hunk is not a docblock and one function, to its closing brace")
        if [l for l in plus if re.match(r"^function ", l)] != ["function whQuoteFees($crm, string $event): ?array"]:
            bad.append("the definition's hunk declares another function")
        if sum(l.count("{") for l in plus) != sum(l.count("}") for l in plus):
            bad.append("the definition's braces do not balance")
        return "definition", bad
    bad, depth, gate, wrap, elseifs = [], 0, None, [], []
    for l in plus:
        s, o, c = l.strip(), l.count("{"), l.count("}")
        if gate is not None:
            if s.startswith("} elseif (") and s.endswith(") {") and depth == gate + 1:
                elseifs.append(l)
                gate = None
            elif depth + o - c <= gate:
                gate = None
        elif s == "" or s.startswith("//"):
            pass
        elif re.fullmatch(r"(\$[A-Za-z_]\w*\s*=\s*(null|0\.0|\[\])\s*;\s*)+", s):
            old = [v for v in re.findall(r"\$([A-Za-z_]\w*)\s*=", s) if re.search(r"\$" + v + r"\b", base_text)]
            if old:
                bad.append(f"sets a variable 771a3c1 already has: {old}")
        elif s == "require_once __DIR__ . '/lib/FeeProducts.php';":
            pass
        elif s.startswith(GATES):
            if s.endswith("{"):
                gate = depth
        elif s == "if (is_array($ugPlans)) {":
            wrap.append(depth)
        elif s == "}" and wrap and depth - 1 == wrap[-1]:
            wrap.pop()
        else:
            bad.append(f"an added line outside every gate: {s[:80]!r}")
        depth += o - c
    if wrap:
        bad.append("a wrapper is not closed in its hunk")
    if gate is not None:
        bad.append("a gate is not closed in its hunk")
    for l in elseifs:
        if hunk["minus"] != [l.replace("} elseif (", "if (", 1)]:
            bad.append(f"the elseif does not carry the condition its hunk removes: {l.strip()[:80]!r}")
    if not elseifs and hunk["minus"]:
        bad.append("a removed line no elseif carries")
    return "gated", bad


def apply(doc, ctx):
    repo, plugin, base, pin = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"]
    show = lambda c, p: git(repo, "show", f"{c}:{plugin}/{p}").decode()
    b7 = base[:7]

    # ── T4: every fact a new text states, read off Git first ──
    for c, v in ((base, V107), (pin, V108)):
        m = re.search(r'^    "version": "([0-9.]+)",$', show(c, "manifest.json"), re.M)
        if not m or m.group(1) != v:
            raise SystemExit(f"PART T: manifest.json at {c[:7]} says {m.group(1) if m else '?'}, expected {v}")
    added, changed = delta(repo, base, pin, plugin)
    d108 = set(added) | set(changed)
    if (sorted(added), sorted(changed)) != (sorted(ctx["added"]), sorted(ctx["changed"])):
        raise SystemExit("PART T: Git's 771a3c1 → pin delta is not partA's")
    kept = _kept(doc)
    if kept != set(ctx["kept"]):
        raise SystemExit("PART T: PREV_KEPT_SHA256S is not partA's kept list")
    n_a, n_c, n_k = len(added), len(changed), len(kept)
    if (n_a, n_c, n_k) != (N_ADDED, N_CHANGED, N_KEPT):
        raise SystemExit(f"PART T: added {n_a}, changed {n_c}, kept {n_k} — not §QF.15.1's {N_ADDED}, {N_CHANGED} and {N_KEPT}")
    tests = [f for f in added if f.startswith("tests/")]
    libs = sorted(f for f in added if f.startswith("lib/"))
    if len(tests) != N_TESTS or libs != sorted(LIB_ADDED) or len(tests) + len(libs) != n_a:
        raise SystemExit(f"PART T: the added files are {len(tests)} tests and {libs} — not {N_TESTS} tests and the three classes")
    if any(f.startswith("migrations/") for f in d108):
        raise SystemExit("PART T: 5.18.108 adds or changes a migration — the texts below say it brings none (QD3)")
    for f in KEPT_NAMED:
        if f not in kept or f in d108 or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART T: {f} is not a kept file, the same at {b7} and the pin")
    for f in SAME_NAMED:
        if f in d108 or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART T: {f} is not the same at {b7} and the pin")
    if _const(doc, "BK_MORE") != "tabs/sales/more_menu.php" or _const(doc, "BK_CEO") != "tabs/admin/ceo_dashboard.php":
        raise SystemExit("PART T: BK_MORE or BK_CEO is not the file SAME_NAMED holds")
    for f in CHANGED_NAMED:
        if f not in changed:
            raise SystemExit(f"PART T: {f} is not among the files 5.18.108 changes")
    if any(re.search(r"ashbook|cash|[Bb]ank", f) for f in d108 if not f.startswith("tests/")):
        raise SystemExit("PART T: 5.18.108 changes a Cashbook, cash or bank file — the texts below say it changes none")
    if any(re.search(r"login|portal", f) for f in d108):
        raise SystemExit("PART T: 5.18.108 changes a sign-in or portal file — V6's note says the rollback target's page is the same")
    for what, start in REACH_NONE.items():
        hit = sorted(_closure(show, pin, start) & d108)
        if hit:
            raise SystemExit(f"PART T: the {what} files reach {hit}, which 5.18.108 changes — the texts below say otherwise")
    # 089–092 and the runner: QF-G1's one form, 090's line, R7, BA1 and BR1 rest on them (QD3)
    for f in ("migrations/089_quote_followups.sql", "migrations/090_wa_voice.sql", "migrations/091_wa_offers.sql",
              "migrations/092_wa_no_ai.sql", "lib/MigrationRunner.php"):
        if sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART T: {f} differs between {b7} and the pin")
    # set_config.php: no bank line; nothing where it reaches uCRM; its FLAGS gain exactly Part QF's five keys
    sc = [l for l in git(repo, "diff", base, pin, "--", f"{plugin}/tools/set_config.php").decode().split("\n")
          if l[:1] in "+-" and not l.startswith(("+++", "---"))]
    if any(re.search(r"bank|ucrm_quote_organization_id|QuoteOrganization|CrmApiClient|\$crm\b", l, re.I) for l in sc):
        raise SystemExit("PART T: set_config.php's change touches a bank line or the way it reaches uCRM")
    flags = lambda c: set(re.findall(r"(?m)^    '([a-z0-9_]+)' => \['", show(c, "tools/set_config.php")))
    if sorted(flags(pin) - flags(base)) != sorted(QF_KEYS) or flags(base) - flags(pin):
        raise SystemExit(f"PART T: set_config.php's FLAGS change by {sorted(flags(pin) ^ flags(base))}, not Part QF's five keys")
    # the web-direct quoting (QC-RB2): the three files name none of the new classes, and reach the changed classes only
    # through four functions byte for byte the same, one of them answering the same over both catalogues
    lib_classes = {re.sub(r"\.php$", "", f.split("/")[-1]) for f in d108 if f.startswith("lib/") and f.endswith(".php")}
    for f in WEB_DIRECT:
        t = show(pin, f)
        if any(c in t for c in NEW_CLASSES):
            raise SystemExit(f"PART T: {f} names a class 5.18.108 adds — the web-direct quoting would not be handled alike")
        calls = {(c, m) for c, m in re.findall(r"\b([A-Z][A-Za-z]+)::([a-zA-Z_]+)\s*\(", t) if c in lib_classes} | \
                {(c, m) for c, m in re.findall(r"\b([A-Z][A-Za-z]+)::([a-zA-Z_]+)\b", t) if c in lib_classes and m[0].islower()}
        if not calls <= WEB_DIRECT_CALLS or re.search(r"\bnew\s+(" + "|".join(sorted(lib_classes)) + r")\b", t):
            raise SystemExit(f"PART T: {f} reaches {sorted(calls - WEB_DIRECT_CALLS)} or constructs a changed class")
    for cls, meth in sorted(WEB_DIRECT_CALLS):
        if _func(show(base, f"lib/{cls}.php"), meth, "    }") != _func(show(pin, f"lib/{cls}.php"), meth, "    }"):
            raise SystemExit(f"PART T: {cls}::{meth} differs between {b7} and the pin")
    if _accessory_keys(show(base, "assets/shop/catalogue.json"), False) != \
            _accessory_keys(show(pin, "assets/shop/catalogue.json"), True):
        raise SystemExit("PART T: accessoryNameKeys answers differently over the two catalogues")
    if "if ((string)($it['kind'] ?? '') === 'fee') {" not in show(pin, "lib/ShopCatalogue.php"):
        raise SystemExit("PART T: the pin's ShopCatalogue::load() has no fee rule as _accessory_keys reads it")
    # what BR1, BASE_DIFFERS and QC-RB1 say: no 771a3c1 file names a class 5.18.108 adds
    args = ["git", "-C", repo, "grep", "-l", "-F"]
    for w in NEW_CLASSES:
        args += ["-e", w]
    r = subprocess.run(args + [base, "--", plugin], capture_output=True)
    if r.returncode != 1 or r.stdout.strip():
        raise SystemExit(f"PART T: a 771a3c1 file names a class 5.18.108 adds: {r.stdout.decode()[:200]}")
    # TN: the owner rule is still owners(); RB's quoting records: 5.18.108 adds no line naming a kind of them
    if "function owners(" not in show(pin, "lib/SalesNumbersAdmin.php"):
        raise SystemExit("PART T: the pin's SalesNumbersAdmin has no owners() — TN's comment would be wrong")
    adds = [l for f in d108 if not f.startswith("tests/")
            for l in git(repo, "diff", base, pin, "--", f"{plugin}/{f}").decode().split("\n") if l.startswith("+")]
    if any(re.search(r"quote_refused|quote_org_missing|quote_lines_source", l) for l in adds):
        raise SystemExit("PART T: 5.18.108 adds a line naming a quoting record kind — RB's records note would be wrong")

    # ── T2, DF-1 and QD23: PERSONA_PHP builds no fees, no quotation offer, no turn and no rule 8, so the brain's 5.18.108
    #    changes are not in its prompts; its two signatures are MEASURED on the release commit ──
    body = _heredoc(doc, "PERSONA_PHP", "PHP")
    if "promptPreview" not in body or any(s in body for s in ("setTopicRule", "'quotation'", "\"quotation\"", "'turn'", "\"turn\"",
                                                             "'fees'", "\"fees\"")):
        raise SystemExit("PART T: PERSONA_PHP sets a quotation, a turn, fees or rule 8 — DF-1's wording would be false")
    if body.count('"products" => []') != 2 or body.count('"products"') != 2:
        raise SystemExit("PART T: PERSONA_PHP's two base contexts do not both carry \"products\" => [], and only that")
    brain, brain0 = show(pin, "lib/DishNetAiBrain.php"), show(base, "lib/DishNetAiBrain.php")
    for s in ("private static function feesIn(array $ctx): bool", "private function fullLayout(): bool",
              "public function promptPreview(array $context)", "public function setTopicRule(bool $on)"):
        if brain.count(s) != 1:
            raise SystemExit(f"PART T: the pin's brain does not declare {s!r} once")
    if "feesIn" in brain0 or "fullLayout" in brain0:
        raise SystemExit("PART T: 771a3c1's brain already has feesIn or fullLayout — they would not be 5.18.108's")
    if "is_array($ctx['products']['fees'] ?? null) && $ctx['products']['fees'] !== []" not in "\n".join(_func(brain, "feesIn", "    }")):
        raise SystemExit("PART T: feesIn() does not read the turn's products.fees as DF-1 says")
    if brain.count("self::feesIn($ctx)") != 2 or brain.count("self::FEES_MONEY_RULE") != 2 or \
            brain.count("($this->feesInData ? ' ' . self::FEES_MONEY_RULE : '')") != 2:
        raise SystemExit("PART T: the fees reach the prompt other than through feesIn()")
    bl = brain.split("\n")
    calls = [i for i, l in enumerate(bl) if "$this->fullLayout()" in l]
    if len(calls) != 2 or any(not any("if (self::quotationOffer($ctx)) {" in bl[k] or ". ($quotationOffer" in bl[k]
                                      for k in range(max(0, i - 8), i + 1)) for i in calls):
        raise SystemExit("PART T: fullLayout() is read outside the quotation offer's two places")
    if [l.strip() for l in bl if re.search(r"\$this->(channelRules|qualification)\(", l)] != [
            "$p .= $this->channelRules($channel, self::quotationOffer($ctx));",
            "$p .= $this->qualification($channel, self::quotationOffer($ctx));   // 5.18.107 (root docs/76 §D.5)"]:
        raise SystemExit("PART T: channelRules() or qualification() is given something other than quotationOffer($ctx)")
    qo_src = "\n".join(_func(brain, "quotationOffer", "    }"))
    if "return self::quotation($ctx) === null;" not in qo_src or "($ctx['turn']['quotation_offer'] ?? null) !== true" not in qo_src:
        raise SystemExit("PART T: quotationOffer() does not need turn.quotation_offer as DF-1 says")
    bc = show(pin, "lib/BrainContext.php")
    if "foreach (self::rows($p['fees'] ?? null) as $row) {" not in bc or "if ($fees) $out['products']['fees'] = $fees;" not in bc:
        raise SystemExit("PART T: the pin's BrainContext carries fees other than from the caller's products.fees")
    tree = lambda c: [r.split("\t", 1) for r in git(repo, "ls-tree", "-r", c, "--", plugin).decode().split("\n")
                      if r and not r.split("\t", 1)[1].startswith(f"{plugin}/tests/")]
    st, why = "expected", PERSONA_PROV + " — not yet measured: 5.18.105's value, carried, stands in"
    if PERSONA_MEASURED_ON:
        if not re.fullmatch(r"[0-9a-f]{40}", PERSONA_MEASURED_ON) or not PERSONA_MEASURED_PHP:
            raise SystemExit("PART T: a PERSONA measurement needs its commit in full and the PHP it ran on (QD23)")
        if tree(PERSONA_MEASURED_ON) == tree(pin):
            st, why = "measured", PERSONA_PROV + f" — measured on {PERSONA_MEASURED_ON[:7]}, PHP {PERSONA_MEASURED_PHP}"
        else:
            why = PERSONA_PROV + f" — measured on {PERSONA_MEASURED_ON[:7]}, whose tree outside tests/ is not the pin's: measure again"
    meas = ctx.setdefault("measured", {})
    for k, v in PERSONA.items():
        if k in meas:
            raise SystemExit(f"PART T: {k} is in MEASURED already — partT owns it (QD23)")
        got = re.findall(rf'(?m)^{k}="([^"]*)"$', doc.t)
        if len(got) != 1:
            raise SystemExit(f"PART T: {k} is assigned {len(got)} times")
        if got[0] != v:
            doc.sub(f'{k}="{got[0]}"\n', f'{k}="{v}"\n', why=f"{k}: the value measured on the release commit (QD23)")
        meas[k] = (v, st, why)

    # ── T2, QS and D9: webhook.php's 5.18.108 hunks touch none of the sign-off's lines, its gate, nor a Delivery or PDF
    #    line, and reach neither the YES nor the payment check ──
    wh, wh0 = show(pin, "webhook.php"), show(base, "webhook.php")
    qn, qo, qg = _heredoc(doc, "QS_NEW_LINE", "LINE"), _heredoc(doc, "QS_OLD_LINE", "LINE"), _heredoc(doc, "QS_GATE_LINE", "LINE")
    qp = _const(doc, "QS_PHRASE")
    qs = lambda w: (f"new={sum(1 for l in w.split(chr(10)) if l == qn)} old={sum(1 for l in w.split(chr(10)) if l == qo)} "
                    f"phrase={sum(1 for l in w.split(chr(10)) if qp in l)} gate={sum(1 for l in w.split(chr(10)) if l == qg)}")
    if qs(wh) != _const(doc, "QS_TEXT_PIN") or qs(wh0) != _const(doc, "QS_TEXT_BASE"):
        raise SystemExit(f"PART T: webhook.php's sign-off counts are {qs(wh)} at the pin and {qs(wh0)} at {b7}, not QS_TEXT_PIN and QS_TEXT_BASE")
    hunks = _wh_hunks(repo, plugin, base, pin)
    moved = [l for h in hunks for l in h["minus"] + h["plus"]]
    if any(l in (qn, qo, qg) or qp in l for l in moved) or any(re.search(r"deliver|pdf", l, re.I) for l in moved):
        raise SystemExit("PART T: webhook.php's 5.18.108 hunks touch a sign-off line, its gate, or a Delivery or PDF line")
    if any(re.search(r"QuoteYes|PaymentClaim", l) for l in moved):
        raise SystemExit("PART T: webhook.php's hunks reach the YES or payment checks — the QS texts below name none")
    # ── T2, QD22: AC-CA2 compares 5.18.108's webhook.php with 771a3c1's, switches off ──
    kinds = []
    for h in hunks:
        kind, bad = _wh_judge(h, wh0)
        if bad:
            raise SystemExit(f"PART T: webhook.php's hunk {h['head'][:40]!r} is neither whQuoteFees' definition nor behind FeeProducts::on: {bad}")
        kinds.append(kind)
    if not hunks or kinds.count("definition") != 1 or sum(len(h["minus"]) for h in hunks) != 1:
        raise SystemExit(f"PART T: webhook.php's hunks are {kinds} removing {sum(len(h['minus']) for h in hunks)} line(s) — not "
                         "one definition and the gated rest, one line carried into an elseif")
    wl = wh.split("\n")
    code = [l for l in wl if not l.strip().startswith(("//", "*", "/*"))]
    fo = [i for i, l in enumerate(wl) if l.strip().startswith("if (FeeProducts::on(")]
    if len(fo) != 1 or [l.strip() for l in wl[fo[0] + 1:fo[0] + 4]] != [
            "$qfFees = ShopCatalogue::feeNameKeys(__DIR__);", "$qfThen = whQuoteFees($crm, $changeType);", "}"]:
        raise SystemExit("PART T: whQuoteFees() and $qfFees are not set inside the one FeeProducts::on block")
    if sum("whQuoteFees(" in l for l in code) != 2 or sum(bool(re.search(r"\$qfFees\s*=(?!=)", l)) for l in code) != 2:
        raise SystemExit("PART T: whQuoteFees() is called, or $qfFees set, outside the FeeProducts::on block")
    if "if (!self::truthy($config['quote_fees_enabled'] ?? null)) return false;" not in "\n".join(_func(show(pin, "lib/FeeProducts.php"), "on", "    }")):
        raise SystemExit("PART T: FeeProducts::on() is not off while quote_fees_enabled is")
    for fn in ("whLog", "whQuotationEmail"):
        if _func(wh0, fn, "}") != _func(wh, fn, "}"):
            raise SystemExit(f"PART T: {fn}() differs between {b7} and the pin — AC-CA2's drive loads it")
    drv = show(pin, "tests/quote_agent_copy/drive.php")
    if re.findall(r"qac_function_source\(\$src, '([A-Za-z_]+)'\)", drv) != ["whLog", "whQuotationEmail"] or \
            "$config = (array)($spec['config'] ?? []);" not in drv:
        raise SystemExit("PART T: AC-CA2's drive loads more of webhook.php than whLog and whQuotationEmail, or not the spec's configuration")
    ci = doc.t.index("    case 'ca2':      // ca2 CODE BASE DIR DRIVE")
    ca2 = doc.t[ci:doc.t.index("    case 'rb2':      // rb2 DB — AC-RB2", ci)]
    if "$cfgOf = function (string $country, bool $p7) use ($KEYS): array {" not in ca2:
        raise SystemExit("PART T: AC-CA2's mode does not build the harness's own configuration as read")
    for f, rx in (("tests/quote_agent_copy/drive.php", r"hash_file\('sha256', \$drive\) !== '([0-9a-f]{64})'"),
                  ("tests/fixtures/fake_smtp_server.php", r"hash_file\('sha256', \$relay\) !== '([0-9a-f]{64})'")):
        if re.findall(rx, ca2) != [sha_at(repo, pin, f"{plugin}/{f}")]:
            raise SystemExit(f"PART T: AC-CA2's pinned sha256 of {f} is not the pin's")
    if any(k in ca2 for k in QF_KEYS):
        raise SystemExit("PART T: AC-CA2's harness configuration names a Part QF key")
    # AC_L1_SUMS: the four files' sha256 at the pin (webhook.php the one 5.18.108 changes); the files are P7's
    files = _line_of(doc, 'AC_L1_FILES="').split('"')[1].split()
    p7a, p7c = delta(repo, P7_COMMIT + "^", P7_COMMIT, plugin)
    if files != ["lib/QuoteAgentCopy.php", "lib/QuotationService.php", "webhook.php", "lib/CustomerEmailDispatcher.php"] or \
            files[0] not in p7a or any(f not in p7c for f in files[1:]):
        raise SystemExit("PART T: AC_L1_FILES is not P7's added class and its three changed files (5.18.104 over 5.18.103)")
    sums_line = _line_of(doc, 'AC_L1_SUMS="')
    if sums_line.split('"')[1] != " ".join(f"{f}:{sha_at(repo, base, plugin + '/' + f)}" for f in files):
        raise SystemExit("PART T: AC_L1_SUMS is not the four files' sha256 at 771a3c1 (the source's pin)")
    if [f for f in files if f in d108] != ["webhook.php"]:
        raise SystemExit("PART T: of AC-L1's files 5.18.108 changes other than webhook.php alone")
    new_sums = " ".join(f"{f}:{sha_at(repo, pin, plugin + '/' + f)}" for f in files)
    # ── T3, QD8: the DEPLOY step keeps the copy's start in the state file, which VN-CA4's --after-only note reads ──
    doc.must("QF_COPY_UNIX=%s", 1, why="QD8: QF_COPY_UNIX stays in the state file (partMG's DEPLOY line)")

    n_t = len(tests)
    E = [
        # 088 and the bank links (A0, BR2, BA1, RB, CB; BK3)
        ("# file, and 5.18.105 and 5.18.106 add none, and 5.18.107's one, 092 (wa_no_ai), is not a bank table either: 088 must be applied",
         "# file, and 5.18.105 and 5.18.106 add none, 5.18.107's one, 092 (wa_no_ai), is not a bank table either, and 5.18.108 adds none: 088 must be applied"),
        ("as 5.18.97 reviewed them and 5.18.98 through 5.18.107 leave them, byte for byte (Q-G1, Q-CA1)",
         "as 5.18.97 reviewed them and 5.18.98 through 5.18.108 leave them, byte for byte (Q-G1, Q-CA1)"),
        # PERSONA (DF-1; QD23)
        ("# the same. Both are 5.18.105's values, carried — re-measured on the release commit by the rehearsal before pinning\n"
         "# (root docs/75 §L.10). 5.18.107 changes lib/BrainContext.php and lib/DishNetAiBrain.php, but nothing these prompts\n"
         "# build: rule 8 prints only after setTopicRule(true), and the quotation and the turn travel only when a caller sets\n"
         "# them — PERSONA_PHP does neither (root docs/76 §T.14, DF-1).\n",
         "# the same. Both are 5.18.105's values, carried, and for 5.18.108 MEASURED on the release commit by the rehearsal, with\n"
         "# K and Q on (root docs/77 §QF.15.3 QD23: on PHP 8.1 where it can run, else 8.3 with the reason recorded; production\n"
         "# runs 8.1.34): the derivation writes no committed script until both are. 5.18.107 changed lib/BrainContext.php and\n"
         "# lib/DishNetAiBrain.php (rule 8 only after setTopicRule(true), the quotation and the turn only when a caller sets\n"
         "# them), and 5.18.108 changes both again, but nothing these prompts build: the FEES list and the money rule's added\n"
         "# sentence print only when the turn's data carries products.fees (feesIn), and the QUOTATION sentence and the full\n"
         "# layout's lines change only under connection_quote_full_enabled, read only where turn.quotation_offer is set\n"
         "# (fullLayout) — PERSONA_PHP passes \"products\" => [] and sets no turn, no quotation and no rule 8 (root docs/76\n"
         "# §T.14, DF-1; root docs/77 §QF.15.3 QD23).\n"),
        # A24/R26
        ("the control. 5.18.106's code\n# and the pin's carry the same gate", "the control. 5.18.107's code\n# and the pin's carry the same gate"),
        # the cash readings: the old code (the baseline's, from Git) and the new (the pin's)
        ("the copy checks C1–C5, 5.18.106's\n# code and 5.18.107's from Git; and the notes N1–N4. r23: 5.18.106's code from Git (TODAY) and the installed (D2), P0, the\n"
         "# installed tool; ECO Bank through the installed code (BA2: BK2 and G3 again); the copy checks with 5.18.106's code from\n",
         "the copy checks C1–C5, 5.18.107's\n# code and 5.18.108's from Git; and the notes N1–N4. r23: 5.18.107's code from Git (TODAY) and the installed (D2), P0, the\n"
         "# installed tool; ECO Bank through the installed code (BA2: BK2 and G3 again); the copy checks with 5.18.107's code from\n"),
        ("  # 5.18.106's and 5.18.107's code from Git, in R23 5.18.106's from Git and the installed.",
         "  # 5.18.107's and 5.18.108's code from Git, in R23 5.18.107's from Git and the installed."),
        ("project: 5.18.107 does not change cash in hand;", "project: 5.18.108 does not change cash in hand;"),
        ("# 5.18.106 classes (G3), the offered accounts (BN5) and the gate per switch state through the pin's (BK2); the copy checks\n"
         "# C1–C5, 5.18.106's code and 5.18.107's from Git on ONE copy of the master;",
         "# 5.18.107 classes (G3), the offered accounts (BN5) and the gate per switch state through the pin's (BK2); the copy checks\n"
         "# C1–C5, 5.18.107's code and 5.18.108's from Git on ONE copy of the master;"),
        ("  # The pin's code reads the cards as the live classes do — 5.18.107 changes none of the files they are read through (A0, Q-G1).",
         "  # The pin's code reads the cards as the live classes do — 5.18.108 changes none of the files they are read through (A0, Q-G1)."),
        ("carried: 5.18.106's code and 5.18.107's, both from Git, on ONE copy of the",
         "carried: 5.18.107's code and 5.18.108's, both from Git, on ONE copy of the"),
        ("  # both codes against each other: 5.18.107 changes no file of the Cashbook's, so they must be the same.",
         "  # both codes against each other: 5.18.108 changes no file of the Cashbook's, so they must be the same."),
        ("# code (5.18.106's, from Git) on the same copy equals D2 = A's SQL too,", "# code (5.18.107's, from Git) on the same copy equals D2 = A's SQL too,"),
        ("# BA2) — 5.18.107 changes no figure;", "# BA2) — 5.18.108 changes no figure;"),
        ("# C1–C5 again, 5.18.106's code from Git and the installed (CA2);", "# C1–C5 again, 5.18.107's code from Git and the installed (CA2);"),
        ("(its banner 5.18.96's: 5.18.97 through 5.18.107 do not change it)", "(its banner 5.18.96's: 5.18.97 through 5.18.108 do not change it)"),
        # QC-RB2 — the rollback target handles the web-direct applications as the release does (asserted above)
        ("a record: 5.18.106, the\n# rollback target, handles them exactly as 5.18.107 does",
         "a record: 5.18.107, the\n# rollback target, handles them exactly as 5.18.108 does"),
        ("    // counted for the record: 5.18.106, the rollback target, retries and quotes each exactly as 5.18.107 does (the same",
         "    // counted for the record: 5.18.107, the rollback target, retries and quotes each exactly as 5.18.108 does (the same"),
        ("# made, counted for the record — the rollback changes none of them: 5.18.106 handles each exactly as 5.18.107 does —",
         "# made, counted for the record — the rollback changes none of them: 5.18.107 handles each exactly as 5.18.108 does —"),
        ("a record: 5.18.106 handles each as\n  # 5.18.107 does, so the rollback leaves none to quote by hand;",
         "a record: 5.18.107 handles each as\n  # 5.18.108 does, so the rollback leaves none to quote by hand;"),
        ("the rollback changes nothing for them: 5.18.106 retries and quotes each exactly as 5.18.107 does (the same KycService and UcrmQuoteLines)",
         "the rollback changes nothing for them: 5.18.107 retries and quotes each exactly as 5.18.108 does (the same KycService and UcrmQuoteLines)"),
        ("— 5.18.107 changes nothing of how a web-direct application is quoted, so whichever release now serves",
         "— 5.18.108 changes nothing of how a web-direct application is quoted, so whichever release now serves"),
        ("read by 5.18.106 again after a 5.18.107\n# rollback,", "read by 5.18.107 again after a 5.18.108\n# rollback,"),
        ("the rollback rewrites no application, and 5.18.106 keeps each on the direct rules\n# exactly as 5.18.107 did",
         "the rollback rewrites no application, and 5.18.107 keeps each on the direct rules\n# exactly as 5.18.108 did"),
        ("— 5.18.106 keeps each on the direct rules exactly as 5.18.107 did (retried by its uCRM ids;",
         "— 5.18.107 keeps each on the direct rules exactly as 5.18.108 did (retried by its uCRM ids;"),
        ("which 5.18.103's through 5.18.107's code write too; none of 5.18.104 through 5.18.107 adds any of these kinds)",
         "which 5.18.103's through 5.18.108's code write too; none of 5.18.104 through 5.18.108 adds any of these kinds)"),
        # the uCRM catalogue (QC-G1)
        ("# of what is offered is a note: 5.18.107 changes nothing of how the catalogue is read (lib/UcrmCatalogue.php is\n"
         "# bf29cbd's; its screen gains only the two-prices warning), and QC-CA1 compares it after the copy.\n",
         "# of what is offered is a note: 5.18.108 changes nothing of the uCRM catalogue (lib/UcrmCatalogue.php and its screen\n"
         f"# are {b7}'s byte for byte, and neither reaches a file 5.18.108 changes), and QC-CA1 compares it after the copy.\n"),
        # QF-G1's one form, 090's line (QD3: 089–092 carried)
        ("the one form 5.18.105 through 5.18.107 accept, root docs/74 §H.4.4)", "the one form 5.18.105 through 5.18.108 accept, root docs/74 §H.4.4)"),
        ("  # 5.18.105 through 5.18.107: 090 is 5.18.104's, in the live book's ledger", "  # 5.18.105 through 5.18.108: 090 is 5.18.104's, in the live book's ledger"),
        # the RB notes of Part V, Part O and Part P: they continue under 771a3c1
        ("# under bf29cbd as Part V's switches say. Read on a copy.", f"# under {b7} as Part V's switches say. Read on a copy."),
        ("# bf29cbd as Part O's switches say — an offer running goes on,", f"# {b7} as Part O's switches say — an offer running goes on,"),
        ("continue under bf29cbd as its\n# switch (agent-cc) says.", f"continue under {b7} as its\n# switch (agent-cc) says."),
        ("carried: the baseline — 5.18.106 since 5.18.107 — carries P7 as the pin does: both trees must hold it",
         "carried: the baseline — 5.18.107 since 5.18.108 — carries P7 as the pin does: both trees must hold it"),
        ("(5.18.106, which this rollback puts back, reads both collections as its switch says)",
         "(5.18.107, which this rollback puts back, reads both collections as its switch says)"),
        # TN
        ("owners() where the code has it (5.18.100 through 5.18.107)", "owners() where the code has it (5.18.100 through 5.18.108)"),
        # QS: 5.18.108 changes webhook.php, never the sign-off's lines (asserted above)
        ("never run), carried by 5.18.102 through 5.18.107 ─", "never run), carried by 5.18.102 through 5.18.108 ─"),
        ("# only in its log lines (LM), and 5.18.106 and 5.18.107 not at all — never these lines: the pin's, the installed one before the copy, after it and after a rollback all read 5.18.101's line.",
         "# only in its log lines (LM), 5.18.106 and 5.18.107 not at all, and 5.18.108 only in whQuoteFees and the summary's\n"
         "# monthly figures behind quote_fees_enabled (root docs/77 §QF.5; asserted from Git) — never these lines: the pin's,\n"
         "# the installed one before the copy, after it and after a rollback all read 5.18.101's line."),
        ("5.18.105 only in its log lines, and 5.18.106 and 5.18.107 not at all, never these lines",
         "5.18.105 only in its log lines, 5.18.106 and 5.18.107 not at all, and 5.18.108 only in whQuoteFees and the summary's monthly figures behind quote_fees_enabled, never these lines"),
        ("— $EXPECTED_VERSION changes $QS_FILE only in the log lines it masks and their loader (LM; root docs/74 §H.1.11), never the sign-off line or the gate line;",
         "— $EXPECTED_VERSION changes $QS_FILE only in whQuoteFees and the summary's monthly figures behind quote_fees_enabled (root docs/77 §QF.5), never the sign-off line or the gate line;"),
        # A22 and R23: public.php, changed by 5.18.107 and kept by 5.18.108
        ("# not the repair page), and 5.18.107 changes it again (its tab tables — the AI Knowledge Base screen's own key — not\n"
         "# the repair page); each must keep every\n",
         "# not the repair page), and 5.18.107 changed it again (its tab tables — the AI Knowledge Base screen's own key — not\n"
         "# the repair page), which 5.18.108 keeps byte for byte; each must keep every\n"),
        ("(its tab tables — My quotes, the offers screen — not the repair page), and 5.18.107 changes it again (its tab tables — the AI Knowledge Base screen's own key — not the repair page); each must leave all seven in place.",
         "(its tab tables — My quotes, the offers screen — not the repair page), and 5.18.107 changed it again (its tab tables — the AI Knowledge Base screen's own key — not the repair page), which 5.18.108 keeps byte for byte; each must leave all seven in place."),
        # the put-back's sentence and PUTBACK_HAZARD's first half (partR owns the rest of both)
        ("# what that leaves, first — nothing to quote by hand: the catalogue is read the same way in both releases\n"
         "# (lib/UcrmCatalogue.php byte for byte; 5.18.107 adds only the screen's two-prices warning), and 5.18.106 handles a\n"
         "# web-direct application as 5.18.107 does.",
         "# what that leaves, first — nothing to quote by hand: the uCRM catalogue's files are byte for byte the same in both\n"
         "# releases (lib/UcrmCatalogue.php and its screen), and 5.18.107 handles a web-direct application as 5.18.108\n# does."),
        ("PUTBACK_HAZARD=\"The put-back below copies 5.18.106's files and counts nothing. It changes nothing of the uCRM catalogue's "
         "settings or switch (they stay as an admin left them; its screen loses only 5.18.107's two-prices warning) and nothing of "
         "the web-direct applications: 5.18.106 quotes each itself,",
         "PUTBACK_HAZARD=\"The put-back below copies 5.18.107's files and counts nothing. It changes nothing of the uCRM catalogue "
         "(its files are the same in both releases; its settings and its switch stay as an admin left them) and nothing of the "
         "web-direct applications: 5.18.107 quotes each itself,"),
        # BASE_DIFFERS
        ("# Since 5.18.91: with the container's record on the rollback target (5.18.106 here), every file this release changes\n",
         "# Since 5.18.91: with the container's record on the rollback target (5.18.107 here), every file this release changes\n"),
        ("and no 5.18.106 file names any\n# of them (EXPECTED_ADDED: 5.18.107's 40 — 30 tests, nine lib classes and 092, which bf29cbd's runner\n"
         "# reaches by its glob alone; QC-RB1 shows it after a rollback)",
         f"and no 5.18.107 file names any\n# of them (EXPECTED_ADDED: 5.18.108's {n_a} — {n_t} tests, its new test sections reached by {b7}'s test runner's\n"
         "# glob alone, and three lib classes nothing requires; QC-RB1 shows it after a rollback)"),
        # BR1's after-a-rollback note: that rollback wrote no setting (QD14)
        ("that rollback wrote no setting, and a switch turned off before it by your own command comes back on only by yours (root docs/76 §T.7) — --redeploy changes only",
         "that rollback wrote no setting, and a switch turned off before it by your own command comes back on only by yours (root docs/77 §QF.15.3 QD14) — --redeploy changes only"),
        # LM's call site at stage A (QD21)
        ("  # LM-G1, LM-G2 — 5.18.105 (root docs/74 §H.4.5), carried (root docs/76 §T.2): the masked lines in the pin, in bf29cbd\n"
         "  # and as installed, the control on 994d660, from Git, counted as blocks; the on-chase precondition's two strings in the\n"
         "  # pin's evo_webhook.php. Refusals; --check runs them too.\n",
         "  # LM-G1, LM-G2 — 5.18.105 (root docs/74 §H.4.5), carried (root docs/77 §QF.15.3 QD21): the masked lines in the pin,\n"
         f"  # in {b7} and as installed, the control on 994d660, from Git, counted as blocks; the on-chase precondition's two\n"
         "  # strings in the pin's evo_webhook.php. Refusals; --check runs them too.\n"),
        # V6, Q-CA5
        ("(and so does the rollback target, 5.18.106).", "(and so does the rollback target, 5.18.107)."),
        ("kept byte for byte by 5.18.104 through 5.18.106; 5.18.107 adds the KYC form's two-prices hint)",
         "kept byte for byte by 5.18.104 through 5.18.106; 5.18.107 adds the KYC form's two-prices hint, which 5.18.108 keeps byte for byte)"),
        # BA1 (twice) — 5.18.108 brings no migration; ECO Bank's surface
        ("and 5.18.104's three (089–091) write none of its tables; 5.18.105 and 5.18.106 add none, and 5.18.107's one, 092 (wa_no_ai), writes none of them.",
         "and 5.18.104's three (089–091) write none of its tables; 5.18.105 and 5.18.106 add none, 5.18.107's one, 092 (wa_no_ai), writes none of them, and 5.18.108 adds none."),
        ("# tables, 5.18.105 and 5.18.106 add none, and 5.18.107's 092 writes none of them: applied before this run (BR2),",
         "# tables, 5.18.105 and 5.18.106 add none, 5.18.107's 092 writes none of them, and 5.18.108 adds none: applied before this run (BR2),"),
        ("# (check_088). Then ECO Bank's surface, as installed — unchanged by 5.18.107 (Q-G1, Q-CA1), which changes public.php,\n"
         "# includes/navigation.php and tools/set_config.php outside ECO Bank's lines; 5.18.104 changed public.php,\n",
         "# (check_088). Then ECO Bank's surface, as installed — unchanged by 5.18.108 (Q-G1, Q-CA1), which changes\n"
         "# tools/set_config.php outside ECO Bank's lines and neither public.php nor includes/navigation.php; 5.18.104\n"
         "# changed public.php,\n"),
        # R7's comment, its 'the same' clause and 5.18.98's R7 history are partMG's (QD3, QD5), which runs first
        # the summary's D9 note: 5.18.108 changes webhook.php, never a Delivery or PDF line (asserted above)
        ("# 5.18.103 through 5.18.107: D9 (no Delivery PDF on Uganda) was 5.18.102's change; none changes it — 5.18.105's post_kyc.php and webhook.php hunks were LM's masked log lines only, and 5.18.106 and 5.18.107 change neither",
         "# 5.18.103 through 5.18.108: D9 (no Delivery PDF on Uganda) was 5.18.102's change; none changes it — 5.18.105's post_kyc.php and webhook.php hunks were LM's masked log lines only, 5.18.106 and 5.18.107 change neither, and 5.18.108 changes webhook.php only in whQuoteFees and the summary's monthly figures, never a Delivery or PDF line"),
        # RB: the quoting code in place — 5.18.108 changes one of its files, tools/set_config.php, not where it reaches uCRM
        ("# 5.18.99's quoting code is in place: the rollback target has it. 5.18.107 changes two of its files, neither where it\n"
         "# reaches uCRM — tabs/sales/kyc_form.php (the two-prices hint) and tools/set_config.php (Part K's and Part Q's keys),\n"
         "# each among the 75 it changes and 5.18.106's again by Q-G1's set (above) — and none of the rest:\n"
         "# lib/QuotationService.php (5.18.105's, its log lines masked), lib/KycService.php, lib/KycCrmSync.php,\n"
         "# includes/api/api_cron_debug.php, includes/api/api_products_admin.php, tabs/sales/applications.php,\n"
         "# lib/QuoteOrganization.php, lib/UcrmClientTarget.php, lib/UcrmLeadSync.php, lib/PluginQuotePdf.php and the Uganda\n"
         "# profile — each kept by its own sha256 (PREV_KEPT_SHA256S, below).",
         "# 5.18.99's quoting code is in place: the rollback target has it. 5.18.108 changes one of its files, not where it\n"
         "# reaches uCRM — tools/set_config.php (Part QF's two switches, three settings and their refusals, and two settings'\n"
         f"# help texts), among the {n_c} it changes and 5.18.107's again by Q-G1's set (above) — and none of the rest:\n"
         "# lib/QuotationService.php (5.18.105's, its log lines masked), lib/KycService.php, lib/KycCrmSync.php,\n"
         "# includes/api/api_cron_debug.php, includes/api/api_products_admin.php, tabs/sales/kyc_form.php (5.18.107's\n"
         "# two-prices hint), tabs/sales/applications.php, lib/QuoteOrganization.php, lib/UcrmClientTarget.php,\n"
         "# lib/UcrmLeadSync.php, lib/PluginQuotePdf.php and the Uganda profile — each kept by its own sha256\n"
         "# (PREV_KEPT_SHA256S, below)."),
        # R19's note names its rule (the 30 Nov record)
        ("but master has not completed a run of the retry job since the copy (its last: $(run_text \"$SLR_RUN_RAW\")): not yet conclusive.",
         "but master has not completed a run of the retry job in a cycle begun two minutes or more after the copy (its last: $(run_text \"$SLR_RUN_RAW\")): not yet conclusive."),
        # R16's comment: what the brain changes since 5.18.104 (DF-1)
        ("# R16 — D3, the assistant's prompt as installed: on this server's own configuration the installed brain builds exactly\n"
         "# 5.18.103's prompt ($BASE_ROOT's, run beside it; lib/DishNetAiBrain.php is 5.18.90's through 5.18.103 — 5.18.104\n"
         "# changes it and lib/BrainContext.php only for a voice-note turn, which none of the twelve is) for all twelve\n"
         "# conversations and for the control, an owner named, which differs from a department's.\n",
         "# R16 — D3, the assistant's prompt as installed: on this server's own configuration the installed brain builds exactly\n"
         "# the baseline's prompt ($BASE_ROOT's, run beside it — 5.18.107's here; lib/DishNetAiBrain.php and lib/BrainContext.php\n"
         "# change in 5.18.104 only for a voice-note turn, in 5.18.107 only for rule 8 and a quotation's turn, and in 5.18.108\n"
         "# only for the fees in a turn's data and the full layout's quotation sentence — none of which the twelve carry: DF-1,\n"
         "# above) for all twelve conversations and for the control, an owner named, which differs from a department's.\n"),
        # four comments that named 5.18.103 as live (MAP critic:identity-sweep)
        ("  # the installed baseline's (5.18.103 here), the found state (G3: CIH_KF_I)", "  # the installed baseline's (5.18.107 here), the found state (G3: CIH_KF_I)"),
        ("    # a file of 5.18.103, as text, from Git", "    # a file of the baseline (5.18.107 here), as text, from Git"),
        ("before the deploy, while the release before this one is live (5.18.103 here) — Q-G1",
         "before the deploy, while the release before this one is live (5.18.107 here) — Q-G1"),
        ("read as A22 read the pin's (refusal): 5.18.103 is live and\n# carries them, so all seven checks must read it fixed — a live 5.18.103 without them is not the release this script was built against.",
         "read as A22 read the pin's (refusal): the live release\n# (5.18.107 here) carries them, so all seven checks must read it fixed — a live one without them is not the release\n"
         "# this script was built against."),
    ]
    for old, new in E:
        doc.sub(old, new, 1, why="carried text: " + old.strip()[:50])

    # ── T2, QD22: AC_L1_SUMS from the pin, and why AC-CA2 still reads "same" ──
    doc.sub("AC_L1_FILES=\"lib/QuoteAgentCopy.php lib/QuotationService.php webhook.php lib/CustomerEmailDispatcher.php\"   # AC-L1: the pin's lib/QuoteAgentCopy.php and the three files P7 changes (the delta 5.18.103 → the pin, from Git)",
            "AC_L1_FILES=\"lib/QuoteAgentCopy.php lib/QuotationService.php webhook.php lib/CustomerEmailDispatcher.php\"   # AC-L1: the pin's lib/QuoteAgentCopy.php and the three files P7 changed (5.18.104's delta over 5.18.103, from Git)",
            why="AC_L1_FILES' comment: P7's own delta")
    doc.sub(sums_line + "\n",
            f'AC_L1_SUMS="{new_sums}"   # AC-L1: each as file:sha256 at the pin, from Git (5.18.105: lib/QuotationService.php and webhook.php carry its masked log lines; 5.18.108: webhook.php carries whQuoteFees and the summary\'s monthly figures, root docs/77 §QF.15.3 QD22)\n',
            why="AC_L1_SUMS re-derived from the pin (QD22)")
    doc.insert_after(
        "  # AC-CA2 — the positive and negative controls on a copy (P7S-02), through the installed code and $BASELINE_VERSION's from\n"
        "  # Git (the tree the deploy keeps for its rollback: P3B_BASE, with its webhook.php), with the pin's drive.php from Git\n",
        "  # 5.18.108 (root docs/77 §QF.15.3 QD22): for the first time since 5.18.104 the two webhook.php files differ, and\n"
        "  # cases 5 and 6 must still read same: the drive loads only whLog and whQuotationEmail, byte for byte in both, under\n"
        "  # the harness's own configuration (no Part QF switch); every 5.18.108 hunk is whQuoteFees' definition or behind\n"
        "  # FeeProducts::on. The derivation asserts both from Git.\n",
        why="AC-CA2's reason (QD22)")

    # ── T3, QD8: VN-CA4 in --after-only takes OF-CA3's form ──
    doc.sub('  local inst="$1" sub o o4 v n i k st u1 u0 u0k s1 s0\n', '  local inst="$1" sub o o4 v n i k st u1 u0 u0k s1 s0 cu4\n',
            why="vn_after's locals: cu4 (QD8)")
    call = ('    o4="$(vn_php ca4 "$sub/plugin.sqlite3" "$(qf_kv "${QF_BASE:-}" max)" "$(qf_kv "${VN_BASE:-}" max)" '
            '"$(qf_kv "${VN_BASE:-}" evmax)" "${QF_COPY_UNIX:-0}")"\n')
    doc.sub(call,
            "    # VN-CA4's reading (root docs/77 §QF.15.3 QD8): the deploy run against VN-G6's baseline and the copy's start; an\n"
            "    # --after-only run with no baseline (it belongs to the deploy run) and the copy's start from the deploy's state\n"
            "    # file (QF_COPY_UNIX), which splits the late counts alone\n"
            '    if [ "$MODE" = "deploy" ]; then\n'
            "  " + call +
            "    else\n"
            "      cu4=\"$(sed -n 's/^QF_COPY_UNIX=//p' \"$STATE\" 2>/dev/null | tail -n1)\"; case \"$cu4\" in ''|*[!0-9]*|0) cu4=\"\" ;; esac\n"
            '      o4="$(vn_php ca4 "$sub/plugin.sqlite3" "" "" "" "${cu4:-0}")"\n'
            "    fi\n",
            why="VN-CA4's inputs by mode (QD8)")
    doc.insert_after(
        "  # VN-CA4 — 5.18.105 (root docs/74 §H.4.4): its keys half is LK-CA1's (the ladder's keys after the copy as LK-B1 read\n"
        "  # them); Part V's rows and its late counts against VN-G6's baseline are a note — the voice steps that are on write\n",
        "  # 5.18.108 (root docs/77 §QF.15.3 QD8; the 30 Nov record): in --after-only, OF-CA3's form — one note that the deploy\n"
        "  # run judged it, the rows and events as they are now, no baseline read; the late counts only where the deploy's state\n"
        "  # file gives the copy's start\n",
        why="VN-CA4's comment (QD8)")
    vn4 = _line_of(doc, '      "rows="*) note "VN-CA4 Part V after the copy, against VN-G6\'s baseline at the copy\'s start (${QF_COPY_AT:-not taken} UTC)')
    if not vn4.endswith('calls_late)" ;;'):
        raise SystemExit("PART T: VN-CA4's note does not end as read")
    deploy_note = vn4[len('      "rows="*) '):-len(" ;;")]
    doc.sub(vn4 + "\n",
            '      "rows="*)\n'
            '        if [ "$MODE" = "deploy" ]; then ' + deploy_note + "\n"
            '        else note "VN-CA4 judges what the deploy wrote in the deploy run, against VN-G6\'s baseline at the copy\'s start, which only '
            "that run reads (root docs/77 §QF.15.3 QD8); here, now — a note, the steps that are on write: rows $(qf_kv \"$o4\" rows) "
            "(wa_media, wa_voice_calls, wa_voice_acks), events $(qf_kv \"$o4\" events) (ai.media, ai.voice_ack)$( [ -n \"$cu4\" ] && "
            "echo \"; in a later second than the copy's start ($(utc_of \"$cu4\"), from $STATE): voice_ack claims $(qf_kv \"$o4\" "
            "ack_claims_late), sent or uncertain decisions $(qf_kv \"$o4\" acks_late), OpenAI calls $(qf_kv \"$o4\" calls_late)\" || "
            "echo \"; the copy's start is not in $STATE, so no count is split by it\")\"; fi ;;\n",
            why="VN-CA4's note by mode (QD8)")

    # ── BR1's comment: the live release is 5.18.107 (771a3c1); an earlier 5.18.108 and its rollback leave its added files ──
    doc.lines_between(
        "# BR1 — since 5.18.97 (SPEC §2.10b R1): the installed plugin is live 5.18.106 — every file bf29cbd tracks under the plugin,",
        "# redeploy. 089–091, applied at 5.18.104's first boot, are in the ledger and are not run again.",
        _wrap(f"BR1 — since 5.18.97 (SPEC §2.10b R1): the installed plugin is live 5.18.107 — every file {b7} tracks under the "
              "plugin, data/ aside, byte for byte (sha256 on the host, from git archive into this run's folder, removed at once), "
              "not only the files this release changes (the record and the manifest say 5.18.107 above; BASE_DIFFERS read this "
              "release's own). Files on disk beyond them are not asked about: deploy-hybrid.sh never deletes, so an earlier "
              f"5.18.108 and its rollback leave the {n_a} files it adds behind — {n_t} tests and three lib classes — counted and "
              f"said (BR1_LEFT, over EXPECTED_ADDED); no 5.18.107 file names them (QC-RB1), nothing in {b7} requires the three "
              "classes, and the copy replaces them. 5.18.108 brings no migration of its own (root docs/77 §QF.15.3 QD3): "
              "089–092, applied at 5.18.104's and 5.18.107's first boots, are in the ledger and are not run again."),
        why="BR1's comment")

    # ── Q-G1's comment: the live release is 5.18.107; what of the named files 5.18.108 changes and keeps ──
    doc.lines_between(
        "# Q-G1 — 5.18.99 (SPEC-quote-company §6; 5.18.98's G1, carried): the live plugin is 5.18.106 — the container's record and",
        "# and before the move-list.",
        _wrap("Q-G1 — 5.18.99 (SPEC-quote-company §6; 5.18.98's G1, carried): the live plugin is 5.18.107 — the container's "
              f"record and the manifest say so above, and (a deploy) BR1 has read every file {b7} tracks — and, by the sha256 "
              f"THIS SCRIPT pins for each (not only Git's), every file 5.18.108 changes ({n_c}: lib/DishNetAiBrain.php, "
              "webhook.php, lib/PublicPriceFeed.php and tools/set_config.php among them) is 5.18.107's as installed "
              f"(PREV_CHANGED_SHA256S), and every file 5.18.107 has that 5.18.108 must not touch ({n_k}, PREV_KEPT_SHA256S): "
              "ECO Bank's module, its link on the CEO page (BK3 reads the one in navigation.php, which 5.18.108 leaves byte for "
              "byte), the More menu, the styles, the Cashbook's list split, the cash-in-hand tool, the files the quoting code "
              "reads and 5.18.99's quoting files that 5.18.108 keeps (TenantProfile; QuoteOrganization, QuotePdfSource, "
              "UcrmLeadSync and QuoteTaxLine), 5.18.100's owner rule and the three files it reads, 5.18.102's own "
              "(lib/UcrmQuoteLinks.php among them — lib/PublicPriceFeed.php is among the changed), 5.18.103's own "
              "(lib/UcrmCatalogue.php and its screen among them — prices.php and shop.php are among the changed) and the files "
              "the follow-up's code reads (lib/StaffJobsGate.php and lib/MigrationRunner.php among them; 5.18.104's ladder trio "
              "— lib/SalesFollowupChecks.php, the ladder and its tool — held by sha256), unchanged. The "
              f"{n_a} files 5.18.108 adds ({n_t} tests and three lib classes) are not asked about here: BR1 counts any an "
              "earlier rollback left. Run before a deploy and before the move-list."),
        why="Q-G1's comment")

    # ── the result: no carried text in the body still names the old releases where the new ones are meant ──
    t = doc.t
    body = t[t.index("\nset -uo pipefail\n"):t.index("# Every command printed here stands alone on its line")]
    for s in GONE:
        if s in body:
            raise SystemExit(f"PART T: the body still says {s!r}")
    doc.mustnot("and 5.18.106 and 5.18.107 change neither", why="the summary's D9 note moved on")
    for s in ("5.18.107's one, 092 (wa_no_ai), is not a bank table either, and 5.18.108 adds none",
              "root docs/77 §QF.15.3 QD23).", "which 5.18.108 keeps byte for byte; each must keep every",
              "the installed plugin is live 5.18.107", "the live plugin is 5.18.107",
              "comes back on only by yours (root docs/77 §QF.15.3 QD14)", "5.18.106's claim-switch refusals retired (root docs/76 §T.4, TD1)",
              "and 5.18.108 only in whQuoteFees and the summary's", "changes $QS_FILE only in whQuoteFees",
              "VN-CA4 judges what the deploy wrote in the deploy run", "5.18.108 brings no migration of its own",
              "webhook.php:" + sha_at(repo, pin, f"{plugin}/webhook.php"), "never a Delivery or PDF line"):
        doc.must(s, why="partT's result")
    fees = [it for it in json.loads(show(pin, "assets/shop/catalogue.json")).get("items", [])
            if isinstance(it, dict) and it.get("kind") == "fee"]
    names = {str(s).strip() for it in fees for s in [it.get("name", "")] + list(it.get("match") or []) if str(s).strip()}
    if len(fees) < 1 or not names:
        raise SystemExit("PART T: the pin's catalogue holds no fee — no product name to keep out of the script")
    for s in sorted(names | {s.lower() for s in names}):
        doc.mustnot(s, why="no product name in the script (root docs/77 §QF.16)")
