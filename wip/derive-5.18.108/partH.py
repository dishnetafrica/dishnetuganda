# Part H — what the operator reads (root docs/77 §QF.15, §QF.16). The header: the title and 5.18.108's paragraph (H1);
# the cash sheet's QC-RB2, the log's uCRM ids and uCRM's GETs (H2); 5.18.108'S OWN CHECKS, with 5.18.107's carried and
# re-pointed or retired, and 5.18.105's carried (H3); QC-RB1 and QC-RB2 after a rollback (H4); the carried paragraphs'
# live release and counts (H5); the switches paragraph, the commit and the live release (H6); the operator's rules —
# before the deploy, the deploy, --after-only, the owner's switch-on session, the rollback (H7); the options (H8); what it
# never does and what it writes (H9); the stages (H10). The summary (H11): the names, what changed and what did not, the
# migrations, the cash sheet's rollback line, "check it", the screens, your steps, a step behaves, deploy again, NOT YET,
# and the owner's steps of root docs/77 §QF.16 keyed on LK-AO's reading of Part QF's two switches (QD24). The FAILED
# summary's lead: NA-CA1's probe-1 throw alone (H12, QD7). Carried from wip/derive-5.18.107/partH.py, whose edits are
# spent (they turned 5.18.106's words into 5.18.107's); its structure and Git assertions are reused, re-pointed
# (wip/derive-5.18.108/MAP.md, partH; root docs/77 §QF.15.3 decides where the map asks).
# The operator's rules it writes (§QF.15.3, §QF.15.4, §QF.16): 5.18.107 live, its --after-only PASSED and the quarantine's
# --check begun after 5.18.107's copy PASSED; N-QF13 (scripts/part-e-readings.sh, read-only) first; Part QF's two switches
# off (NS-G1 and NS-B1 refuse otherwise; no 5.18.107 tool writes them, QD11); K, Q and W.1 on, kept as found, never
# judged (QD10); not between 14:55 and 15:10 UTC, not while the morning list is sent (05:00–08:00 UTC, Monday to
# Saturday); no scripts/sales-followup.sh and no set_config while the deploy, its --after-only or its rollback runs;
# before the rollback, connection_quote_full_enabled 0, then quote_fees_enabled 0, then QD25's wording restore, each
# alone (QD14), no drain (QD15); a rollback further back is that release's own script, unnamed (QD27); the deploy and
# its rollback never in one copyable block; every printed later command alone on its line with its own log. The deploy
# writes no setting and adds no migration, and 5.18.108's new log lines carry no phone number, price or amount (QD21).
# After a PASSED --after-only alone, §QF.16's steps, by step number, with no product name, plan name or amount (the
# header's log rule; QD24): the uCRM acts as text, the read-only readings named in plain text, and step 5's two set_config
# commands as partDV's display variables (QF_FEES_ON_CMD, then QF_FULL_ON_CMD), printed and never run. Nothing here is a
# check but the owner block's guards; every fact a new text states is read off Git first, at 771a3c1, the pin or (for the
# root scripts the steps name) the development checkout's HEAD.
import re, textwrap
from d108lib import git, sha_at, delta

V107, V108 = "5.18.107", "5.18.108"
CONT = "#            "
N_TESTS, N_LIBS = 8, 3
LIB_ADDED = ["lib/FeeProducts.php", "lib/PaymentClaim.php", "lib/QuoteYes.php"]
DV_FEES_ON, DV_FULL_ON = "QF_FEES_ON_CMD", "QF_FULL_ON_CMD"   # partDV's names for §QF.16 step 5's two commands
# what this part's new texts may never carry (the header's log rule; QD24): §QF.16's product and plan names, its amounts
NAMES = ("Support Charges", "Regulatory Fee", "Residential", "Lite (", "Starlink", "285,185", "203,704", "50,000", "UGX",
         "– existing customers", "withdrawn")
# files the new texts call kept by 5.18.108 (each in partA's kept list, the same at 771a3c1 and the pin)
KEPT_NAMED = ["lib/QuoteOrganization.php", "lib/TenantProfile.php", "lib/UcrmQuoteLinks.php", "lib/UcrmQuoteLines.php",
              "lib/UcrmCatalogue.php", "lib/QuoteTaxLine.php", "cron_quote_wa.php", "includes/post/post_kyc.php",
              "lib/SalesFollowupChecks.php", "tabs/sales/ucrm_catalogue.php", "lib/SalesFollowupLadder.php",
              "tools/sales_followup.php", "lib/QuotePdfSource.php", "lib/UcrmLeadSync.php", "profiles/uganda.json",
              "lib/SalesNumbersAdmin.php", "tabs/engage/wa_ai_setup.php", "lib/KycService.php", "includes/api/api_retailer.php",
              "retailer/index.html", "lib/PluginConfig.php", "lib/ConfigVault.php", "lib/FollowUpService.php",
              "lib/NoAiList.php", "lib/BurstMerge.php", "migrations/092_wa_no_ai.sql", "evo_webhook.php",
              "cron/wa_watchdog.php", "lib/CashbookService.php", "public.php"]
# files the new texts call changed by 5.18.108
CHANGED_NAMED = ["webhook.php", "lib/PublicPriceFeed.php", "prices.php", "shop.php", "tools/set_config.php",
                 "lib/DishNetAiBrain.php", "lib/BrainContext.php", "workers/AiReplyWorker.php", "web_chat.php",
                 "lib/ConnectionQuote.php", "tests/test_quote_summary.php"]


def para(text, first="#   ", cont=CONT, width=120):
    """A header paragraph, wrapped to 120 characters, no word broken."""
    out = textwrap.wrap(text, width=width, initial_indent=first, subsequent_indent=cont, break_long_words=False,
                        break_on_hyphens=False)
    long = [l for l in out if len(l) > width]
    if long:
        raise SystemExit(f"PART H: a header line is longer than {width} characters: {long[0][:80]!r}")
    return "\n".join(out)


def opt(name, text):
    return para(text, first=f"#   {name:<21}", cont="#                        ")


def clean(s, why):
    """A new text of this part: no product name, plan name or amount of §QF.16's (QD24)."""
    for w in NAMES:
        if w in s:
            raise SystemExit(f"PART H: {why} would print {w!r} — no product name, plan name or amount (root docs/77 §QF.15.3 QD24)")
    return s


def apply(doc, ctx):
    repo, plugin, base, pin, dev = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"], ctx["dev"]
    show = lambda c, p: git(repo, "show", f"{c}:{plugin}/{p}").decode()
    root = lambda p: git(dev, "show", f"HEAD:{p}").decode()
    added, changed = delta(repo, base, pin, plugin)
    n_a, n_mod = len(added), len(changed)
    n_pin = n_a + n_mod
    kept_block = doc.t[doc.t.index('PREV_KEPT_SHA256S="$(cat <<\'SUMS\'\n'):]
    kept = set(re.findall(r"(?m)^[0-9a-f]{64}  (\S+)$", kept_block[:kept_block.index("\nSUMS\n)\"")]))
    n_k = len(kept)

    # ── what every new text states, read off Git first ──
    if (n_a, n_mod, n_k, n_pin) != (11, 41, 492, 52) or (n_a, n_mod, n_k) != (ctx["n_added"], ctx["n_changed"], ctx["n_kept"]):
        raise SystemExit(f"PART H: {n_a} added, {n_mod} changed, {n_k} kept — not §QF.15.1's 11, 41, 492 (cut 2), or not partA's")
    t_added = sorted(f for f in added if f.startswith("tests/"))
    if (len(t_added), sorted(f for f in added if f.startswith("lib/")), [f for f in added + changed if f.startswith("migrations/")]) \
            != (N_TESTS, LIB_ADDED, []) or len(t_added) + N_LIBS != n_a:
        raise SystemExit("PART H: the added files are not 8 tests and the three lib classes, or a migration is in the delta (QD3)")
    sections = sorted(re.sub(r"\.php$", "", f.split("/")[-1]) for f in t_added
                      if re.fullmatch(r"tests/quote_followup/[A-Z]{1,2}_[a-z0-9_]+\.php", f))
    if sections != ["QB_build", "QG_prompt", "QT_followup", "QV_web", "QY_yes", "YB_boundary"] \
            or "tests/quote_followup/mutants_QF.php" not in added or ctx["qc_rb1_control"] not in added \
            or ctx["qc_rb1_control"] != "tests/fixtures/r108_revert.php":
        raise SystemExit(f"PART H: 5.18.108's own tests are not the six sections, mutants_QF.php and r108_revert.php: {sections}")
    if "// ── QF. 5.18.108 (root docs/77 §QF.5)" not in show(pin, "tests/test_quote_summary.php"):
        raise SystemExit("PART H: tests/test_quote_summary.php at the pin has no section QF")
    d108 = set(added) | set(changed)
    for f in KEPT_NAMED:
        if f not in kept or f in d108 or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART H: {f} is not a kept file, the same at 771a3c1 and the pin")
    for f in CHANGED_NAMED:
        if f not in changed:
            raise SystemExit(f"PART H: {f} is not among the files 5.18.108 changes")
    sc_pin, sc_base = show(pin, "tools/set_config.php"), show(base, "tools/set_config.php")
    for s in ("    'quote_fees_enabled' => ['bool',", "    'connection_quote_full_enabled' => ['bool',",
              "    'connection_quote_yes_hours' => ['number',", "    'connection_quote_yes_reply' => ['text',",
              "    'connection_quote_yes_reply_unsure' => ['text',",
              'echo "\\n  Not yet: quote_fees_enabled is off. Switch quote_fees_enabled on first, then this. Nothing was saved.\\n\\n";',
              'echo "\\n  Not yet: connection_quote_full_enabled is on. Switch it off first, then this. Nothing was saved.\\n\\n";',
              "else                 echo \"\\n  \" . $key . \" = \" . $new . \"\\n\";", "    echo \"\\n  AI SETTINGS\\n\\n\";"):
        if sc_pin.count(s) != 1:
            raise SystemExit(f"PART H: set_config at the pin does not hold {s[:70]!r} once")
    for k in ("quote_fees_enabled", "connection_quote_full_enabled", "connection_quote_yes_hours"):
        if k in sc_base:
            raise SystemExit(f"PART H: 771a3c1's set_config already names {k} — 'its set_config refuses both keys' would be false")
    if sc_base.count("is not one of the settings this tool manages") != 1:
        raise SystemExit("PART H: 771a3c1's set_config does not refuse a key it does not manage")
    if "4. **Both switches off is 5.18.107, byte for byte**, except the archived-plan skip." not in show(pin, "SAFETY.md"):
        raise SystemExit("PART H: the pin's SAFETY.md does not say both switches off is 5.18.107 but for the archived skip")
    ff, pf, cq = show(pin, "lib/FeeProducts.php"), show(pin, "lib/PublicPriceFeed.php"), show(pin, "lib/ConnectionQuote.php")
    if "&& $p['_raw']['archived'] === true) {" not in ff or "$p['archived'] === true) continue;" not in pf \
            or "public static function fullOn(array $config, ?string $dataDir): bool" not in ff \
            or "if (!self::truthy($config['connection_quote_enabled'] ?? null)) return false;" not in cq:
        raise SystemExit("PART H: the pin's archived skip (exactly true), FeeProducts::fullOn or ConnectionQuote::on is not as the texts say")
    for f in ("prices.php", "shop.php"):
        p = show(pin, f)
        if "$cacheFile = $dataDir . '/public_prices_cache.json';" not in p or "< 600) {" not in p \
                or "header('Cache-Control: public, max-age=300');" not in p:
            raise SystemExit(f"PART H: the pin's {f} does not serve the feed from a 10-minute cache with max-age=300 (QD34)")
    brain = show(pin, "lib/DishNetAiBrain.php")
    if "private function fullLayout(): bool" not in brain or "private static function feesIn(array $ctx): bool" not in brain \
            or doc.t.count('"products" => [], ') != 2:
        raise SystemExit("PART H: the pin's brain gates (fullLayout, feesIn) or PERSONA_PHP's empty products are not as 'what did not' says")
    # webhook.php: QS's lines as 5.18.101's, its one removed line the old split's condition, whQuoteFees added (QS's text)
    hd = lambda name: doc.t[doc.t.index(name + '="$(cat <<\'LINE\'\n') + len(name) + 17:].split("\nLINE\n", 1)[0]
    qs_new, qs_old, qs_gate = hd("QS_NEW_LINE"), hd("QS_OLD_LINE"), hd("QS_GATE_LINE")
    for c in (base, pin):
        w = show(c, "webhook.php").split("\n")
        if (w.count(qs_new), w.count(qs_old), sum("DishNet Internet Services" in l for l in w), w.count(qs_gate)) != (1, 0, 1, 1):
            raise SystemExit(f"PART H: webhook.php at {c[:7]} does not read new=1 old=0 phrase=1 gate=1")
    wd = git(repo, "diff", "-U0", base, pin, "--", f"{plugin}/webhook.php").decode().split("\n")
    rm = [l for l in wd if l.startswith("-") and not l.startswith("---")]
    ad = [l for l in wd if l.startswith("+") and not l.startswith("+++")]
    if rm != ["-            if ($hwTotal > 0 && $monthlyTotal > 0 && $ugPlans !== false) {"] \
            or sum("function whQuoteFees(" in l for l in ad) != 1 or any("DishNet Internet Services" in l for l in ad):
        raise SystemExit("PART H: webhook.php's 5.18.108 hunks are not whQuoteFees and the monthly figures alone")
    # the worker reads the assistant-off list as 5.18.107's does (the FAILED lead's sentence)
    wk = git(repo, "diff", "-U0", base, pin, "--", f"{plugin}/workers/AiReplyWorker.php").decode().split("\n")
    if any(("NoAi" in l or "noAiList" in l) for l in wk if l[:1] in "+-" and l[:3] not in ("+++", "---")):
        raise SystemExit("PART H: 5.18.108 changes how the worker reads the assistant-off list — the FAILED lead would be wrong")
    # LM: webhook.php the one file of LM_HUNKS' 21 that 5.18.108 changes
    lmb = doc.t[doc.t.index('LM_HUNKS="$(cat <<\'HUNKS\'\n'):].split("\nHUNKS\n", 1)[0]
    lmf = {l.split("|")[0] for l in lmb.split("\n")[1:] if "|" in l}
    if len(lmf) != 21 or sorted(lmf & d108) != ["webhook.php"]:
        raise SystemExit(f"PART H: LM's files are {len(lmf)}, of which 5.18.108 changes {sorted(lmf & d108)}, not 21 and webhook.php")
    # the root scripts the owner's steps name, as the development checkout holds them (MAP, critic: design)
    per, pep, aic, aip = (root("scripts/part-e-readings.sh"), root("scripts/part-e-readings.php"), root("scripts/dnb-ai-check.sh"),
                          root("scripts/lib/ai_check.php"))
    if 'LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"' not in per or "N-QF13" not in pep \
            or "archived exactly true" not in pep or "equal to the product" not in pep:
        raise SystemExit("PART H: scripts/part-e-readings.sh does not log in /root/dnb-sales, or its reader lacks N-QF13's lines")
    if "/root/dnb-ai/check-" not in aic or any(f"QF-CK{i}" not in aip for i in (1, 2, 3)):
        raise SystemExit("PART H: scripts/dnb-ai-check.sh does not log in /root/dnb-ai, or scripts/lib/ai_check.php lacks QF-CK1–QF-CK3")
    wso, wre = root("scripts/qf-wording-switch-on.sh"), root("scripts/qf-wording-restore.sh")
    for s in ("refuses unless both switches", "refuses if a kept copy already exists", "asks you to type YES",
              'LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"', "scripts/tax-wording-restore.sh is NOT that restore"):
        if s not in wso:
            raise SystemExit(f"PART H: scripts/qf-wording-switch-on.sh does not hold {s!r} (QD25)")
    for s in ("asks you to type RESTORE", "scripts/tax-wording-restore.sh is NOT this restore",
              "the 5.18.108 tree and on 5.18.107's (771a3c1) alike"):
        if s not in wre:
            raise SystemExit(f"PART H: scripts/qf-wording-restore.sh does not hold {s!r} (QD25)")
    # what the owner block reads and prints, as the earlier parts left them (partR, partDV, partNS, partMG)
    for s in ("rb_kq() {\n", "owner_cmds() {\n", "lk_ao() {\n", "\nkv() { ", "rb_pre108() {\n", "rb108() {\n"):
        doc.must(s, 1, why=f"partH reads or names {s.strip()} (partR, partDV, partNS)")
    doc.must('  LK_AO_LINE="$o"   #', 1, why="lk_ao keeps its reading for the owner block (QD24)")
    doc.must("' nsctl=', $nsctl, ' nsread=', implode(',', $nsr),", 1, why="the lk reading's nsread, where cq is Q (partNS)")
    doc.must("[['qip', 'QuoteInPlay', true], ['cq', 'ConnectionQuote', true],", 1, why="nsread's cq: ConnectionQuote::on (partNS)")
    for v in (DV_FEES_ON, DV_FULL_ON):
        if len(re.findall(rf"(?m)^\s*{v}=", doc.t)) != 1 or doc.t.count("$" + v) != 0:
            raise SystemExit(f"PART H: {v} is not assigned once, or already printed, before partH (partDV)")
    mg = sorted(set(re.findall(r"\bMG_SAY=([a-z]+)", doc.t)))
    if mg != ["na"]:
        raise SystemExit(f"PART H: mg_after sets MG_SAY to {mg}, not 'na' alone (root docs/77 §QF.15.3 QD7; partMG)")

    # ── H1: the title and 5.18.108's paragraph (root docs/77 §QF.15.2; QD21) ──
    title = para(clean(
        "deploy-5.18.108.sh — on Uganda, the AI quotation carries the staff summary's fields (fees, monthly support, "
        "payment, Reply YES) — plugin 5.18.108, Uganda; root docs/77, 10–12 Dec — over 5.18.107 (live), every switch of the "
        "sales follow-up kept exactly as found and nothing written; or roll it back to 5.18.107, nothing written, after Part "
        "QF's two switches are off (root docs/77 §QF.15.3 QD14).", "the title"), first="# ", cont="# ")
    release = para(clean(
        "5.18.108 Part QF: on Uganda, the AI quotation carries the staff summary's fields — the fees, the monthly support, "
        "the payment lines and Reply YES (root docs/77 §QF.1–§QF.16). In force from the copy, with no switch: on Uganda a "
        "uCRM service plan whose archived flag is exactly true leaves the assistant's plan list and, up to 10 minutes later "
        "(its cache, public_prices_cache.json), the public price feed (QF-O15, §QF.12); N-QF13, read before the deploy, "
        "says how many, and stage A refuses an archived plan whose name Part Q's catalogue gives a kit (QD18). Built and "
        "OFF, each its own switch, until the owner's switch-on session after a PASSED --after-only (root docs/77 §QF.16): "
        "quote_fees_enabled (the FEES list, the guard's sums, the staff summary's monthly fees and active-plan rule, the "
        "feed's inactive-plan skip, KitTaxNote::FEE_NOTE), then connection_quote_full_enabled (the full layout, the website "
        "variant, the YES and payment turns and their hand-overs, the prompt's wording, the follow-up scan of the model's own "
        "words); set_config refuses the other order. Three settings read at their defaults until set: "
        "connection_quote_yes_hours, connection_quote_yes_reply and connection_quote_yes_reply_unsure. K, Q and W.1 "
        "(quoted_no_prices_enabled, connection_quote_enabled, ai_burst_merge_enabled), on since 30 Nov–1 Dec, are 5.18.108's "
        "too, unchanged, kept as found and never judged. South Sudan unchanged. NO MIGRATION: 089–092 are carried, 092 in "
        "the live ledger since 30 Nov 13:44:13 UTC. The new log lines carry no phone number, price or amount (the build "
        "review; QD21). THIS SCRIPT WRITES NOTHING, AND NEITHER DOES ITS ROLLBACK: it writes no setting, keeps every key of "
        "the sales follow-up's ladder as found, runs neither the switch tool's on, off, skip, set or erase nor "
        "scripts/sales-followup.sh, changes nothing in uCRM, and refuses (NS-G1, and NS-B1 after DEPLOY is typed) while "
        "quote_fees_enabled or connection_quote_full_enabled reads on in any of the four places their readers read. Files, "
        f"against 771a3c1: {n_mod} changed, {n_a} added — {n_pin} (the added ones {N_TESTS} tests and three lib classes).",
        "the release paragraph"))
    doc.lines_between("# deploy-5.18.107.sh — on Uganda, the quotation built in code,", "#            30 tests, nine lib classes and 092).",
                      title + "\n#\n" + release, why="H1: the title and 5.18.108's paragraph")

    # ── H2: the cash sheet's QC-RB2; the log's uCRM ids; uCRM read with GETs: no key written (root docs/77 §QF.15.4) ──
    doc.sub("only, nothing for the rollback to quote by hand — 5.18.106, put back, handles each exactly as 5.18.107\n#            does,",
            "only, nothing for the rollback to quote by hand — 5.18.107, put back, handles each exactly as 5.18.108\n#            does,",
            why="H2: the cash sheet's QC-RB2")
    doc.sub("#            chart of accounts), uCRM's organization ids and the id of one uCRM client attribute (QL-N1); the one kind\n",
            "#            chart of accounts), uCRM's organization ids, the id of one uCRM client attribute (QL-N1) and, since\n"
            "#            5.18.108, the ids of the uCRM service plans marked archived (root docs/77 §QF.15.3 QD18); the one kind\n",
            why="H2: the archived plans' uCRM ids in the log (QD18: by id, never the name)")
    doc.sub("#            uCRM — no quote, no client, no product, no attribute. No key is ever set by these checks —\n",
            "#            uCRM — no quote, no client, no product, no plan, no surcharge, no attribute. No key is ever set by these\n"
            "#            checks —\n", why="H2: nothing created in uCRM — no plan, no surcharge (root docs/77 §QF.15.4)")
    doc.sub("#            ucrm_quote_organization_id and wa_inbox_roles included — and this script writes no key, nor does its\n"
            "#            rollback (root docs/76 §T.7).\n",
            "#            ucrm_quote_organization_id and wa_inbox_roles included — and this script writes no key, nor does its\n"
            "#            rollback (root docs/77 §QF.15.4). The archived plans (SA-G1, SA-CA1; QD18) are read from the rows those\n"
            "#            GETs return:\n"
            "#            no request is added for them.\n", why="H2: no key written; the archived plans read from the same rows")

    # ── H3: 5.18.108's own checks (5.18.107's carried, re-pointed or retired; QD3–QD22, QD29); 5.18.105's, carried ──
    own = para(clean(
        "5.18.108'S OWN CHECKS (root docs/77 §QF.15). NO MIGRATION (A0, MG; QD3–QD6): the pin adds none — 089–092 at the "
        "pin by sha256 and md5, unchanged since 771a3c1. MG-G1, stage A (and so --check), on QF-G1's copy, accepts only 092 "
        "present and whole — its checksum, its _schema_checks row at 5 of 5 and its five objects as the pin's 092 makes them "
        "on :memory:; absent is NO-GO (\"open the plugin once, then run this again\"), nothing changed. QF-G2's one trial "
        "reads 092 none pending; NA-G1 on QF-G2's trial copy through the pin's code. After the copy MG-CA1 reads 092 on one "
        "fresh copy through the installed code, with no wait, and NA-CA1 reads the assistant-off list through the installed "
        "code: read-only, then its positive and negative controls on a throwaway copy in the run's /tmp, with two sentinel "
        "numbers nobody can hold; where both hold and the installed 092 reads its sha256, one note names a 092 checksum WARNING in "
        "migration.log as the copy's own rewrite of the same bytes. R7 and RB judge the ledger the same. THE SWITCHES (NS; "
        "QD10, QD11): NS-G1, stage A (and so --check and --redeploy), on LK-G1's reading, and NS-B1 after DEPLOY is typed, "
        "on LK-B1's — quote_fees_enabled and connection_quote_full_enabled alone, in the four places their readers read "
        "(<plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and its store row), each against the off "
        "values, with its positive control in the same reading: NO-GO while either reads on, naming the places that read on; "
        "K's, Q's and W.1's switches (quoted_no_prices_enabled, connection_quote_enabled, ai_burst_merge_enabled) reported as "
        "found, never judged; no 5.18.107 tool sets either new key (its set_config refuses both). LK's map gains Part QF's "
        "two switches, its three settings, ai_fact_kit_taxes and ai_fact_prices (QD12), and the copies read "
        "quote_fees_enabled, connection_quote_full_enabled, quoted_no_prices_enabled and connection_quote_enabled as the live "
        "install does (QD13). THE READINGS BEFORE THE DEPLOY (SA; notes, counts and fixed words, never a phone, a name or a "
        "price): the settings text v10 or not, a plain note (QD17); StaffJobsGate as the workers read it; the archived "
        "plans (SA-G1), from the uCRM catalogue reading's own rows — how many plans read archived exactly true, their ids, any other "
        "form of the flag in capitals, and in capitals, by id and never the name, an archived plan whose name Part Q's "
        "catalogue gives a kit: a NO-GO until the owner decides (QD18); QF-N5's slow_jobs only beside a [master] line read, "
        "else NOT ESTABLISHED (QD19). AFTER THE COPY: the archived plans again (SA-CA1), on the same rows, through the installed "
        "FeeProducts::split and PublicPriceFeed::build with the data folder, each dropping exactly those ids, beside a planted "
        "archived row dropped and a planted 1 kept — the website reads the change up to 10 minutes later "
        "(public_prices_cache.json; max-age=300 in browsers; QD18, QD34); ME-CA1, master's own record, as 5.18.107 left it "
        "(PASS, FAIL or NOT YET — in --after-only exit status 3, which withholds PASSED and the owner's steps of root "
        "docs/77 §QF.16 and says when to run --after-only again); ME-CA2, ai_reply and inbound_mail, each its own line, "
        "FAIL-only, its plugin.log half retired (QD20); LM-CA2 reading received_at, and zone-less stamps in the plugin's "
        "zone, with a positive control (QD21); AC-CA2 comparing 5.18.108's webhook.php with 771a3c1's, switches off (QD22); "
        "VN-CA4 in --after-only one note that the deploy run judged it (QD8). THE ROLLBACK (RB108; QD14–QD17, QD29): before "
        "ROLLBACK is typed, rb_pre108 — LK-RB0; Part QF's two switches as LK-RB0 reads them, and in capitals, where either "
        "reads on or cannot be read, connection_quote_full_enabled 0 and then quote_fees_enabled 0, each your own command, "
        "alone, never run by it; Part QF's texts, one word per key, never a value, and where they are not QF-O12's interim "
        "sentence the wording restore of QD25 first; the settings text (\"v10 is 5.18.107's own — nothing to restore\"); "
        "the open YES windows, a count. No drain: 771a3c1 runs the same burst code. The rollback writes nothing: no switch "
        "tool, no off-hook, no key. After the put-back, RB108 — master, LK-RB1, LM-RB1, and, where a switch was left on "
        "through it, in capitals which places read on, with the repair: 5.18.108's own set_config run from the release "
        "checkout against the data folder, printed as its own command; then the three tax texts read again, and where they are "
        "not all QF-O12's interim sentence, in capitals, QD25's restore, printed as its own command, to run once the rollback "
        "has ended and before any --redeploy. 5.18.107's own checks (root docs/76 §T.3–§T.7) are "
        "these, carried and re-pointed; their first-apply paths — QF-G2's absent pair, neg092, MG-CA1's wait, MG-CA2, the "
        "one-row _schema_checks acceptance — and the drain are retired (QD5, QD15).", "5.18.108's own checks"))
    p105 = para(clean(
        "5.18.105'S CHECKS, CARRIED (root docs/74 §H.4, §H.5; root docs/75 §L.3, §L.6; root docs/76 §T.2, §T.4; root docs/77 "
        "§QF.15.3 QD12, QD21): THE LADDER KEPT AS FOUND (LK). LK-G1, stage A: the ladder's keys — "
        "SalesFollowupLadder::allKeys() and settingKeys(), since 5.18.107 K's and Q's keys and texts, and since 5.18.108 "
        "Part QF's two switches, its three settings, ai_fact_kit_taxes and ai_fact_prices — read read-only in four places "
        "(<data>/kyc_config.json, its store row, <plugin>/data/config.json, <data>/config.json): NO-GO only where a place "
        "cannot be read, or an allKeys() key is held by a config.json (the tool's off would read back FAIL "
        "key_outside_overrides); never for a key that is on — a note gives the steps on and skipped, the ledger, the counts "
        "per place, every key where file and store disagree; NS-G1 judges Part QF's two switches on it. LK-B1, after DEPLOY "
        "and before the copy: the same reading, equal key by key and place by place, or NO-GO and nothing is copied (\"the "
        "switch tool was run meanwhile\"). LK-CA1 after the copy: equal to LK-B1's (FAIL otherwise); LK-CA2: no table's rows "
        "fell (quote_followup_state over its rows not list_last:%, wa_no_ai's among them), _schema_checks exactly as before, "
        "the four jobs' schedule entries kept; LK-ON: each step on, the installed tool's --check against the pin's at stage A "
        "(PASS then FAIL now is a FAIL); LK-AO in --after-only, against the deploy's map, a note — Part QF's switch-on and its "
        "wording named as changes since the deploy. Each key's value is a 16-hex HMAC under a key kept in "
        "/root/dnb-5.18.108/lk-key-5.18.108 (mode 0600) — the map on the sheet and in the state file, never a value in the "
        "log. THE MASKED LINES (LM), 5.18.105's, still holding: LM-G1, stage A: in the pin's files from Git, in 771a3c1's and "
        "as installed, each of 5.18.105's blocks (one per hunk, from Git, markers aside; counted as blocks of lines by sha256 "
        "— this script carries no source text) once and its old block nowhere, the control fixed on 994d660 (5.18.104's "
        "release commit, before the lines were masked) — webhook.php the one file of its 21 that 5.18.108 changes; LM-G2: "
        "the on-chase precondition's two strings once each in the pin's evo_webhook.php; LM-CA1 the same on the installed "
        "files; LM-CA2 the PHP log's old-form opt-out lines 60 s or more after the copy (0, else FAIL) and the sinks' records "
        "with a run of 9 or more digits since then (a note), received_at read and zone-less stamps read in the plugin's zone, "
        "with a positive control; LM-ON in --after-only; LM-RB1 after a rollback to 771a3c1: the masked form still there.",
        "5.18.105's checks"))
    doc.lines_between("#   5.18.107'S OWN CHECKS (root docs/76 §T.3–§T.7).", "#            to bf29cbd: the masked form still there.",
                      own + "\n#\n" + p105, why="H3: 5.18.108's own checks and 5.18.105's carried")
    doc.sub("(\"they continue under bf29cbd\n#            as their switches say\").",
            "(\"they continue under 771a3c1\n#            as their switches say\").", why="H3: 5.18.104's carried: RB notes")

    # ── H4: QC-RB1 and QC-RB2 after a rollback ──
    doc.lines_between("#            id 0 in the cart. After a rollback: QC-RB1, re-pointed to 5.18.107 (root docs/76 §T.2): no file bf29cbd",
                      "#            says so).",
        para(clean("id 0 in the cart. After a rollback: QC-RB1, re-pointed to 5.18.108 (root docs/77 §QF.15.1): no file 771a3c1 "
             f"tracks names one of the {n_a} files 5.18.108 adds — their basenames, read off Git, none part of another and none "
             "naming a 771a3c1 file, so none qualified — every file 771a3c1 tracks swept, data/ aside, beside its control on "
             f"the pin ({ctx['qc_rb1_control']}); and what reaches them is said: the new test sections by 771a3c1's test glob, "
             "tests only; the three lib classes required by nothing in 771a3c1; 5.18.108 adds no migration; and the table "
             "ucrm_catalogue counted, 5.18.103's own; QC-RB2 the web-direct applications with no quotation, counted, their ids "
             "on the sheet (a note: the rollback changes none of them — 5.18.107, put back, handles each exactly as 5.18.108 "
             "does, with the same KycService and UcrmQuoteLines: retried by its uCRM ids, Make the quotation where its Orders "
             "card offers it; an admin quotes one in uCRM by hand only where its own card says so).", "QC-RB1"),
             first=CONT), why="H4: QC-RB1 and QC-RB2")

    # ── H5: QL, the catalogue's rollback, QS with Q-CA1's and Q-G1's counts, TN, Q, 5.18.98, ECO Bank, the tests, P0 ──
    doc.sub("against 5.18.106's code (its UcrmQuoteLines and UcrmQuoteLinks\n#            5.18.103's byte for byte): with the switch off 5.18.106 quotes,",
            "against 5.18.107's code (its UcrmQuoteLines and UcrmQuoteLinks\n#            5.18.103's byte for byte): with the switch off 5.18.107 quotes,",
            why="H5: QL")
    doc.lines_between("#   A ROLLBACK TO 5.18.106 LEAVES THE uCRM CATALOGUE AS IT IS;",
                      "#            put-back, which counts nothing, runs no switch tool and writes no setting.",
        para(clean("A ROLLBACK TO 5.18.107 LEAVES THE uCRM CATALOGUE AS IT IS; IT COUNTS THE WEB-DIRECT APPLICATIONS FOR THE "
             "RECORD (docs/72 §G.8, G-10). 5.18.108 keeps the catalogue's code and its screen byte for byte — "
             "lib/UcrmCatalogue.php, UcrmQuoteLines, QuoteOrganization, KycService and the uCRM catalogue screen — so the "
             "put-back copies the same code; its settings and its switch stay in the store as an admin left them, read by "
             "5.18.107 as before. A web-direct application is handled by 5.18.107's own rules — KycService retries it by its "
             "uCRM ids, its Orders card offers Make the quotation where that applies — exactly as by 5.18.108's, so the "
             "rollback leaves none to quote in uCRM by hand. --rollback counts those with no quotation in stage A and again "
             "after the rollback, on a copy of the book, read-only (QC-RB2: counts in the log, their ids on the sheet) — a "
             "note, never a refusal; so does the deploy's own automatic rollback (V1), after it. When V1's rollback does not "
             "verify, its stop says the rollback did not complete — 5.18.108 may still serve, or some installed files may "
             "already be 5.18.107's — and prints the put-back paragraph and 5.18.107's by-hand put-back, which counts "
             "nothing, runs no switch tool and writes no setting.", "the catalogue's rollback")), why="H5: the catalogue's rollback")
    doc.lines_between("#   5.18.101'S CHECKS, CARRIED (QS, \"quotation sign-off\"),",
                      "#            5.18.106 form: BR1 counts any left on disk, and QC-RB1 shows that no file bf29cbd tracks names them.",
        para(clean("5.18.101'S CHECKS, CARRIED (QS, \"quotation sign-off\"), each reading webhook.php as TEXT, counting whole "
             "lines: the new line (the owner's wording for Uganda, the old line otherwise, behind $ugPlans !== false), the "
             "old line on its own, the old phrase anywhere, and the line that sets the gate ($ugPlans from whQuoteIsUganda()). "
             "5.18.102 and 5.18.103 keep webhook.php byte for byte (docs/71 §L.4, docs/72 §G.12), 5.18.104 adds only P7's 18 "
             "lines in whQuotationEmail (root docs/73 §H.5.8.2), 5.18.105 changes only its log lines (LM), 5.18.106 and "
             "5.18.107 do not change it, and 5.18.108 changes it elsewhere — whQuoteFees, which it adds, and the staff "
             "summary's monthly figures, under quote_fees_enabled (root docs/77 §QF.5) — none of them the sign-off line, its "
             "old phrase or its gate, so every reading is 5.18.101's line. Refusal before the copy: QS-G1 the pin's "
             "webhook.php from Git and the installed one each hold the new line once, the old line nowhere on its own, the "
             "old phrase only inside the new line, and the gate once. After the copy: QS-CA1 the installed webhook.php reads "
             "the same. After a rollback (RB): the same, unchanged. Each reading has its negative control: 5.18.100's "
             "webhook.php (8ff469f), which must read the old line once and the new line nowhere — a reader that could not "
             "tell the two apart would pass anything. Whether this server sees the new line is Q-G2's question — the tenant "
             "is Uganda through the installed code on a copy — the gate's own rule (TenantProfile::current()->id()). By the "
             f"sha256 pinned here, Q-CA1 reads every file 5.18.108 changes or adds (its {n_pin}, as the pin has them); Q-G1 "
             f"before the copy, and RB after a rollback, read every file it changes ({n_mod}), as 5.18.107 has them; all "
             f"three read the {n_k} files of 5.18.107 it must not touch — lib/QuoteOrganization.php, lib/TenantProfile.php, "
             "lib/UcrmQuoteLinks.php, lib/UcrmQuoteLines.php, lib/UcrmCatalogue.php, lib/QuoteTaxLine.php, "
             "cron_quote_wa.php, post_kyc.php, lib/SalesFollowupChecks.php, the uCRM catalogue screen, the ladder and its "
             "tool among them (webhook.php, lib/PublicPriceFeed.php, prices.php, shop.php and tools/set_config.php are among "
             f"the {n_mod} it changes). The {n_a} files it adds ({N_TESTS} tests and three lib classes) have no 5.18.107 "
             "form: BR1 counts any left on disk, and QC-RB1 shows that no file 771a3c1 tracks names them.", "QS")),
        why="H5: QS, with Q-CA1's and Q-G1's counts")
    doc.subs([
        ("#   5.18.100'S CHECKS, CARRIED, AGAINST 5.18.106'S CODE (TN, \"technician number\").",
         "#   5.18.100'S CHECKS, CARRIED, AGAINST 5.18.107'S CODE (TN, \"technician number\")."),
        ("5.18.100's rule, which 5.18.101 through 5.18.107 do not change:", "5.18.100's rule, which 5.18.101 through 5.18.108 do not change:"),
        ("the owner rule 5.18.100's, as 5.18.106 installs it, as text and on a copy, and the\n"
         "#            numbers a technician owns counted — they keep their owner and work under 5.18.106 as before.",
         "the owner rule 5.18.100's, as 5.18.107 installs it, as text and on a copy, and the\n"
         "#            numbers a technician owns counted — they keep their owner and work under 5.18.107 as before."),
        ("#   5.18.99'S CHECKS, CARRIED, AGAINST 5.18.106'S CODE.", "#   5.18.99'S CHECKS, CARRIED, AGAINST 5.18.107'S CODE."),
        ("live plugin is 5.18.106 — the version, every file 5.18.107 changes (75) by bf29cbd's sha256 (pinned here),\n"
         "#            and the 5.18.106 files 5.18.107 must not touch (416) by theirs, the quoting files it keeps (QuoteOrganization,\n"
         "#            QuotePdfSource, UcrmLeadSync, the Uganda profile; tools/set_config.php is among the changed) and 5.18.100's owner\n",
         f"live plugin is 5.18.107 — the version, every file 5.18.108 changes ({n_mod}) by 771a3c1's sha256 (pinned here),\n"
         f"#            and the 5.18.107 files 5.18.108 must not touch ({n_k}) by theirs, the quoting files it keeps (QuoteOrganization,\n"
         "#            QuotePdfSource, UcrmLeadSync, the Uganda profile; tools/set_config.php is among the changed) and 5.18.100's owner\n"),
        ("Q-CA1 the installed files are release/5.18.107's by the sha256\n#            pinned here, the 5.18.106 files it must not touch 5.18.106's,",
         "Q-CA1 the installed files are release/5.18.108's by the sha256\n#            pinned here, the 5.18.107 files it must not touch 5.18.107's,"),
        ("#   5.18.98'S CHECKS, CARRIED, AGAINST 5.18.106'S CODE. Its copy checks C1–C5, on ONE VACUUM INTO copy, 5.18.106's code and\n"
         "#            5.18.107's from Git (A23), then 5.18.106's from Git and the installed (CA2):",
         "#   5.18.98'S CHECKS, CARRIED, AGAINST 5.18.107'S CODE. Its copy checks C1–C5, on ONE VACUUM INTO copy, 5.18.107's code and\n"
         "#            5.18.108's from Git (A23), then 5.18.107's from Git and the installed (CA2):"),
        ("#            5.18.106 (bf29cbd), every file it tracks byte for byte;", "#            5.18.107 (771a3c1), every file it tracks byte for byte;"),
        ("BK1 cash in hand under the installed 5.18.106\n#            and under the pin,", "BK1 cash in hand under the installed 5.18.107\n#            and under the pin,"),
        ("books (A24, R26), 5.18.106's code against 5.18.107's, both with the gate;", "books (A24, R26), 5.18.107's code against 5.18.108's, both with the gate;"),
        ("#            R23a–R23g; after a rollback, RB). 5.18.107's own tests (its sections under tests/quote_followup/ and\n"
         "#            tests/catalogue_direct/, their weakened copies and drivers, and tests/fixtures/r107_revert.php), 5.18.106's\n",
         "#            R23a–R23g; after a rollback, RB). 5.18.108's own tests (its sections under tests/quote_followup/ —\n"
         f"#            {', '.join(sections[:-1])} and {sections[-1]} — with mutants_QF.php,\n"
         "#            tests/fixtures/r108_revert.php and section QF of tests/test_quote_summary.php), 5.18.107's (its sections\n"
         "#            under tests/quote_followup/ and tests/catalogue_direct/, their weakened copies and drivers, and\n"
         "#            tests/fixtures/r107_revert.php), 5.18.106's\n"),
        ("own configuration, as 5.18.106's code and 5.18.107's both read it,", "own configuration, as 5.18.107's code and 5.18.108's both read it,"),
    ], why="H5: the carried paragraphs' live release and counts")

    # ── H6: the switches paragraph, the commit, the live release ──
    doc.lines_between("#   THE SALESPERSON PILOT, THE SWITCHES AND 5.18.94'S DOCUMENTS STAY EXACTLY AS THEY ARE",
                      "#            plugin WhatsApps every new quote to its customer.",
        para(clean("THE SALESPERSON PILOT, THE SWITCHES AND 5.18.94'S DOCUMENTS STAY EXACTLY AS THEY ARE — read as found, "
             "required unchanged by the run, never set (A5, A5b, A8–A11, A17, A18, A21, V3–V3j, R2–R22, RB), as in 5.18.102; "
             "bank_screen_enabled among them (V3j), which must also read ON; the channel registry's rows among them (R11). "
             "This script sets nothing, and neither does its rollback (root docs/77 §QF.15.4). No switch tool runs, so V3g "
             "fails on any change of an ai_, evo_, openai_ or claude_ key, and the sales follow-up's keys are LK's — kept as "
             "found (LK-B1, LK-CA1, LK-RB1). Do not use the Salesperson numbers card, ECO Bank (keep no statement), Send "
             "Quotation, the KYC form, tools/set_config.php or Settings while this script runs, nor during its --after-only "
             "or its rollback: a change made then fails the checks that compare before and after. Do not change uCRM's "
             "Products, Service Plans, surcharges or its client attributes while the deploy runs: what the forms offer after "
             "the copy must equal what they offered before it (QC-CA1); the plan operation and the surcharge of root docs/77 "
             "§QF.16 come only in the switch-on session, after a PASSED --after-only (QF-O16). From the moment the deploy "
             "starts until it prints its last line, no admin touches the uCRM catalogue screen (the switch, the installation "
             "product, a product kept off, a standard quotation), makes, changes or removes a uCRM link, or saves a plan or a "
             "kit (the run's opening line says so). The uCRM catalogue needs no step: 5.18.108 changes nothing of how it is "
             "read, and its switch stays as an admin left it — under 5.18.103 its --after-only read QC-ON1–QC-ON3 once the "
             "switch was turned on (root docs/07); QC-N1, QC-CA1 and QC-ON1–QC-ON4 are carried. Make no KYC registration and "
             "no quote to try the release: the plugin WhatsApps every new quote to its customer.", "the switches paragraph")),
        why="H6: the switches paragraph: nothing written; uCRM's plans and surcharge only in the switch-on session")
    doc.lines_between("#   THE COMMIT IT INSTALLS IS A RELEASE COMMIT, NOT THE BRANCH TIP.", "#            for byte (A0).",
        para(clean("THE COMMIT IT INSTALLS IS A RELEASE COMMIT, NOT THE BRANCH TIP. The pin below, on release/5.18.108, is cut "
             f"on 771a3c1 (5.18.107, live): {n_pin} files — {n_mod} changed, {n_a} added ({N_TESTS} tests and three lib "
             "classes) — each file's sha256 pinned here. Stage A refuses a pin whose parent is not 5.18.107, whose short hash "
             "names another commit, whose delta is not exactly these files by these hashes, which carries any migration "
             "(089–092 held at the pin by their sha256 and md5), and a checkout holding a file git does not track under the "
             "plugin folder outside data/. Its master.php and main.php are checked byte for byte (A0).", "the commit")),
        why="H6: the commit")
    doc.sub("# 5.18.106 must be the live plugin: this script refuses any other live commit or version — deploy 5.18.106 first.",
            "# 5.18.107 must be the live plugin: this script refuses any other live commit or version — deploy 5.18.107 first.",
            why="H6: the live release")

    # ── H7: the operator's rules (root docs/77 §QF.15, §QF.16) ──
    doc.lines_between("# Before the deploy (root docs/76 §T.9): 5.18.106 is live",
                      "# its own line with its own log, and the deploy and its rollback are never in one copyable block (root docs/44 §16.9).",
        para(clean("Before the deploy (root docs/77 §QF.15, §QF.16): 5.18.107 is live (copy 30 Nov 13:44:12 UTC) and its "
             "--after-only has PASSED (30 Nov 19:11:46 UTC, and again with K, Q and W.1 on, 2 Dec 06:20:28 UTC; root docs/07), "
             "and the quarantine's --check begun after 5.18.107's copy has PASSED (30 Nov 19:17:06 UTC) — A14 reads that "
             "record, and needs the quarantine's --check after any later copy or rollback. First N-QF13, read-only, its own "
             "command with its own log in /root/dnb-sales (scripts/part-e-readings.sh): its line \"archived exactly true\" "
             "says which plans leave the assistant's plan list and the public price feed at the copy, on Uganda; only true "
             "counts, any other form of the flag is reported, and if one of them is a plan Part Q's catalogue names, the "
             "deploy waits for the owner's decision — stage A refuses it too (root docs/77 §QF.16 step 1; QD18). Part QF's "
             "two switches are off — quote_fees_enabled and connection_quote_full_enabled, absent on the live install, "
             "wherever their readers read them: NS-G1 refuses otherwise, and NS-B1 again after DEPLOY is typed; no 5.18.107 "
             "tool sets either (its set_config refuses both keys; QD11). K, Q and W.1 are on and stay as found, never judged, "
             "and the ladder is otherwise kept exactly as found: the steps that are on keep running. Do not run "
             "scripts/sales-followup.sh or tools/set_config.php while the deploy, its --after-only or its rollback runs — "
             "NS-B1, LK-B1 and LK-CA1 would read the change; before the rollback command, Part QF's two switches off, each "
             "alone (QD14). A --check first is wise: MG-G1, NS-G1, the archived plans, LK-G1, LM-G1 and LM-G2 refuse or "
             "pass, QF-N1–QF-N7 and SA note, nothing changed. Every command this script prints for later stands alone on its "
             "own line with its own log, and the deploy and its rollback are never in one copyable block (root docs/44 "
             "§16.9).", "before the deploy"), first="# ", cont="# "), why="H7: before the deploy")
    doc.sub("# quarantine's --check has PASSED after 5.18.106's deploy;", "# quarantine's --check has PASSED after 5.18.107's deploy;",
            why="H7: the deploy")
    doc.lines_between("# Then --after-only, read-only, nothing deployed — MG-CA1, MG-CA2, NA-CA1, ME-CA1 and ME-CA2;", "# own (the summary prints it):",
        para(clean("Then --after-only, read-only, nothing deployed — MG-CA1, NA-CA1, ME-CA1 and ME-CA2; LM-ON, LK-AO; "
             "QF-CA1–QF-CA8, VN-M1–VN-K2, OF-M1–OF-CA5, AC-CA1, AC-CA2; QF-ON0–QF-ON5, VA-ON1, VN-ON1–VN-ON4, OF-ON1, OF-ON2 "
             "and AC-ON1 for each step that is on — each run its own command, alone, with its own log: at least 20 minutes "
             "after the copy (the summary prints the time; the 600-s jobs start within about 900 s of it, and until master's "
             "record shows each of the four follow-up jobs started and returned after the copy ME-CA1 reads NOT YET, exit "
             "status 3, and the summary says when to run it again), and again after the switch-on session of root docs/77 "
             "§QF.16 (its step 7). Then the quarantine's own --check, its own command (the summary prints it):", "--after-only"),
             first="# ", cont="# "), why="H7: --after-only")
    doc.lines_between("# Then, after a PASSED --after-only and only then, the owner's own steps (root docs/76 §K)",
                      "# a copy of the book (P1), its own command, its log in /root/dnb-report:",
        para(clean("Then, after a PASSED --after-only and only then, the owner's switch-on session (root docs/77 §QF.16), in "
             "one session, in its order — that --after-only's summary prints its steps by step number, from step 0 (N-QF13 first: "
             "a step it shows done is not done again), while both of Part "
             "QF's switches read off, with no product name, plan name or amount (each is §QF.16's): the uCRM acts, each the "
             "owner's own on uCRM's screen, as text only — the surcharge, the plan operation, the monthly billing check on "
             "one test client whose only contacts are a staff number and a staff e-mail, its test service ended and deleted "
             "before uCRM's next recurring-invoice run (QD33), and the standard quotation records; the read-only readings "
             "named, never printed as commands (scripts/part-e-readings.sh, scripts/dnb-ai-check.sh); then quote_fees_enabled, "
             "then connection_quote_full_enabled — two set_config commands, each alone, each logging itself in "
             "/root/dnb-5.18.108, the second printed only where LK-AO reads Part Q's switch, connection_quote_enabled, on; "
             "then the wording, with QD25's own scripts; then the checks, --after-only again among them, every test chat from "
             "a staff number only (QD33) — Part Q's own live tests are not a gate (QD26). Both switches on, it says the "
             "switch-on is done (LK-AO); one on, or not read, it names that state and prints no uCRM step and no command "
             "(QD24). A NOT YET or a FAILED --after-only prints none of them. A fault after the switch-on is remedied by "
             "switching connection_quote_full_enabled off alone (QD32); both off only before a rollback (QD14). Every step of "
             "the ladder stays yours alone, one at a time and only in the ladder's order — this script turns none on or off. "
             "The report, read-only on a copy of the book (P1), its own command, its log in /root/dnb-report:",
             "the owner's steps"), first="# ", cont="# "), why="H7: the owner's switch-on session (QD24)")
    doc.lines_between("# The rollback is a separate command, printed at the end of the deploy's log, after the verdict.",
                      "# message that prints it prints the put-back paragraph first.",
        para(clean("The rollback is a separate command, printed at the end of the deploy's log, after the verdict. It is never "
             "pasted together with the ones above: pasted together, the shell runs both (root docs/44 §16.9). Before it, in "
             "this order, each its own command, alone, with text between, each set_config command logging itself in "
             "/root/dnb-5.18.108 (root docs/77 §QF.15.3 QD14): connection_quote_full_enabled 0, then quote_fees_enabled 0, "
             "with 5.18.108's own set_config while 5.18.108 serves — 5.18.107's refuses both keys, and a later --redeploy "
             "refuses while either reads on — then, where its texts are not QF-O12's interim sentence, QD25's wording restore "
             "(scripts/qf-wording-restore.sh, after its typed RESTORE; never scripts/tax-wording-restore.sh, which brings "
             "back the texts of before 11 Dec), and the two Knowledge Base rows put back on their screen. No drain: 771a3c1 "
             "runs the same burst code (QD15). Before ROLLBACK is typed it reads the ladder (LK-RB0), Part QF's two switches, "
             "its texts one word per key, the settings text (v10, 5.18.107's own — nothing to restore) and the open YES "
             "windows, a count (rb_pre108; QD17, QD29), and says in capitals what to run first where a switch reads on or "
             "cannot be read, with your own commands, each alone, never run by it — answer anything but ROLLBACK, run them, "
             "then the rollback again; it is never refused for it. Once ROLLBACK is typed it puts 771a3c1 back — the "
             "documented deploy of 5.18.107 — and writes nothing: no switch tool, no off-hook, no key; every switch is kept, "
             "K's, Q's and W.1's among them, and every step that is on keeps running; every close made since stays (nothing "
             "reopens one); 089–092 and the assistant-off list stay, 5.18.107's own. With both switches off, 5.18.108 is "
             "5.18.107 but for the archived-plan skip, so what comes back is that alone: on Uganda, archived plans in the "
             "assistant's plan list and, after the feed's 10-minute cache, in the public price feed — after root docs/77 "
             "§QF.16 step 2, the renamed, archived old plans beside the new ones, since 5.18.107 reads isActive only (QD30): "
             "the remedy is step 2's own undo, which first takes the exact names off the new plans (deleted where no service "
             "uses them, otherwise renamed and archived) and only then renames the old ones back and un-archives them, never "
             "archiving alone. The switch-off "
             "itself leaves the fees under HARDWARE as one-time and the 5.18.107 block without them, the pre-existing defect "
             "(§QF.16). The uCRM plans and surcharge stay as the owner left them (no script writes uCRM), the two switches and "
             f"three settings stay, inert under 5.18.107, and the {n_a} files 5.18.108 adds stay on disk, named by nothing "
             "771a3c1 tracks (QC-RB1). If a switch is left on through a rollback, RB108 says in capitals which places read "
             "on, and the repair is 5.18.108's own set_config run from the release checkout against the data folder, printed "
             "as its own command — never a hand edit of one file (QD14). Then RB108 reads the three tax texts again, and where "
             "they are not all QF-O12's interim sentence prints, in capitals, QD25's restore, its own command, to run once the "
             "rollback has ended and before any --redeploy. Then RB108 reads the put-back: master with the four "
             "jobs last, every ladder key and the tool's show as before (LK-RB1), no table's rows fell, 5.18.105's masked "
             "lines still in place (LM-RB1). ECO Bank, every statement kept, its switch, the quoting organization, the uCRM "
             "catalogue's settings, the channel registry and every number's owner stay exactly as they are. A rollback further "
             "back is that release's own script and its own steps (QD27). A later deploy of 5.18.108 goes with --redeploy, "
             "only with Part QF's two switches off (NS-G1). The put-back by hand (PUTBACK_CMD) also writes no setting; every "
             "message that prints it prints the put-back paragraph first.", "the rollback"), first="# ", cont="# "),
        why="H7: the rollback (QD14, QD15, QD27, QD30)")

    # ── H8: the options ──
    doc.lines_between("#   --after-only         the deploy already happened: run the checks again — MG-CA1, MG-CA2 and NA-CA1 (092 and the",
                      "#                        minutes after the copy, and after each of those steps",
        opt("--after-only", clean(
            "the deploy already happened: run the checks again — MG-CA1 and NA-CA1 (092 and the list's reader, on a fresh "
            "copy), ME-CA1 (master's own record: PASS, FAIL or NOT YET; NOT YET withholds PASSED and the owner's steps, exit "
            "status 3) and ME-CA2 (ai_reply and inbound_mail, each its own line), LM-ON and LK-AO (the ladder's keys against "
            "the deploy's, Part QF's switches, settings and texts among them, a note), QF-CA1–QF-CA8, VN-M1, VN-M2, "
            "VN-CA1–VN-CA4 (VN-CA4 a note: the deploy run judged it), VN-K1, VN-K2, OF-M1, OF-M2, OF-CA1–OF-CA5, AC-CA1, "
            "AC-CA2, and QF-ON0–QF-ON5, VA-ON1, VN-ON1–VN-ON4, OF-ON1, OF-ON2 and AC-ON1 (each step that is on, through the "
            "installed tool's --check on a copy; a step that is off is not judged), R23, C1–C5 (CA2), BK1, BK2 and G3 on a "
            "new copy, the drift against the deploy's own reading (CA3), Q-CA2, Q-CA3 and Q-CA6 against stage A's readings "
            "recorded in the state file, TN-CA1–TN-CA3, QS-CA1, QL-CA2, QL-CA3 (the Plans and Hardware screens and the Orders "
            "card without a session; post_sync.php's link and quotation actions as text), QC-CA1 (what the forms offer, its "
            "item-by-item comparison with stage A's a note naming its direction), QC-CA2, QC-CA3 and QC-ON1–QC-ON4 (the switch "
            "as found: on, QC-ON1 ok and the installation product set and passing and every standard quotation usable judged; "
            "off, one note; G-7 over the web-direct records either way); 088 applied and complete, its rows none fewer than "
            "the deploy's; R19 conclusive once master's record shows the retry job run more than two minutes after the copy; "
            "its own cash sheet. After a PASSED run its summary prints the owner's steps of root docs/77 §QF.16, keyed on "
            "LK-AO's reading of Part QF's two switches (QD24). Run it at least 20 minutes after the copy, and again after the "
            "switch-on (its step 7)", "--after-only")), why="H8: --after-only")
    doc.sub("#   --move-list-only     read-only, before the deploy, while 5.18.106 is live:",
            "#   --move-list-only     read-only, before the deploy, while 5.18.107 is live:", why="H8: --move-list-only")
    doc.lines_between("#   --redeploy           deploy 5.18.107 again after its own rollback:",
                      "#                        Without it the deploy is the same — BR1 notes the files",
        opt("--redeploy", clean(
            "deploy 5.18.108 again after its own rollback: the files it adds, which the rollback leaves on disk, are "
            "expected there (BR1 counts them, and the copy replaces them); MG-G1 reads 092 present and whole, QF-G1 reads "
            "5.18.104's tables as it left them, the ladder rule holds as on the first deploy (LK), and NS-G1 refuses while "
            "quote_fees_enabled or connection_quote_full_enabled reads on in any of the four places (root docs/77 §QF.15.3 "
            "QD10) — turn them off before the rollback with 5.18.108's own set_config, since 5.18.107's refuses both keys; "
            "K's, Q's and W.1's switches are reported as found. Without it the deploy is the same — BR1 notes the files",
            "--redeploy")), why="H8: --redeploy")
    doc.lines_between("#   --check              stage A alone",
                      "#                        deploy command it prints only where its check needed it)",
        opt("--check", clean(
            "stage A alone — every refusal and note of the deploy, its cash, bank, copy, quoting, catalogue, owner and "
            "sign-off readings, MG-G1, NS-G1, the archived plans (root docs/77 §QF.15.3 QD18) and SA's notes — and stop before "
            "the backup: nothing is backed up, copied or deployed. With --redeploy and the flags below, as the deploy would "
            "run with them (each kept in the deploy command it prints only where its check needed it)", "--check")),
        why="H8: --check")
    doc.sub("5.18.107 then quotes as 5.18.106 does with it off", "5.18.108 then quotes as 5.18.107 does with it off",
            why="H8: --quote-company-off")
    doc.lines_between("#   --clear-switches     REFUSED (root docs/76 §T.7; refused since 5.18.105): 5.18.107 never clears a ladder key and",
                      "#                        off <step>, its own command",
        opt("--clear-switches",
            "REFUSED (root docs/77 §QF.15.4; refused since 5.18.105): 5.18.108 never clears a ladder key and writes no key, "
            "nor does its rollback; turn a step off yourself with scripts/sales-followup.sh off <step>, its own command"),
        why="H8: --clear-switches")
    doc.lines_between("#   --rollback           typed ROLLBACK, after rb_pre107",
                      "#                        paragraph and the by-hand put-back of 5.18.106's code, which writes no setting",
        opt("--rollback", clean(
            "typed ROLLBACK, after rb_pre108 (root docs/77 §QF.15.3 QD14–QD17, QD29) — LK-RB0, Part QF's two switches and "
            "their off commands where either reads on or cannot be read, its texts (one word per key), the settings text "
            "(v10, nothing to restore), the open YES windows (a count) — each said, never a refusal, and no drain (QD15): "
            "then 5.18.107 (771a3c1) put back by the documented deploy, nothing written, every switch kept — no switch tool, "
            "no off-hook, no by-hand put-back of rows or keys — then checked: RB108 (master, LK-RB1, the rows, the open quote "
            "follow-ups and running offers counted, LM-RB1: 5.18.105's masked lines still in place, Part QF's two switches "
            "read again — in capitals where one is left on, with its repair, 5.18.108's own set_config from the release "
            "checkout, printed as its own command), 5.18.107's files by sha256, its sign-off line, owner rule and quoting "
            "code in place, the files 5.18.108 adds left on disk and named by nothing 771a3c1 tracks (QC-RB1), the "
            "Cashbook's list and ECO Bank exactly as they were, D2 = A on a copy of the book (its own cash sheet), 5.18.95's "
            "security fixes, the documents, the database (the ledger the same), and the numbers a technician owns counted; "
            "its record goes to a file of its own. It refuses a copy that stopped part-way, and prints the put-back "
            "paragraph and the by-hand put-back of 5.18.107's code, which writes no setting", "--rollback")),
        why="H8: --rollback")

    # ── H9: what it never does, and what it writes (root docs/77 §QF.15.4) ──
    doc.subs([
        ("# clear or verify anything (root docs/76 §T.7) — bank_screen_enabled, ucrm_quote_organization_id, wa_inbox_roles,\n"
         "# K's, Q's and W.1's switches and every key of the sales follow-up's ladder included: it never runs the\n",
         "# clear or verify anything (root docs/77 §QF.15.4) — bank_screen_enabled, ucrm_quote_organization_id, wa_inbox_roles,\n"
         "# quote_fees_enabled, connection_quote_full_enabled, their three settings and Part QF's texts, K's, Q's and W.1's\n"
         "# switches and every key of the sales follow-up's ladder included: it never runs the\n"),
        ("# no quote, no client, no product, no attribute; send\n", "# no quote, no client, no product, no plan, no surcharge, no attribute; send\n"),
        ("never a key, in any mode (root docs/76 §T.7).", "never a key, in any mode (root docs/77 §QF.15.4)."),
    ], why="H9: never, and writes")

    # ── H10: the stages ──
    doc.subs([
        ("# Stages:  A before-evidence: the release delta by its pinned sha256, one migration added (092, by its sha256 and\n"
         "#            md5), and 089–091 at the pin by sha256 and md5 (A0);",
         "# Stages:  A before-evidence: the release delta by its pinned sha256, no migration added, and 089–092 at the pin by\n"
         "#            sha256 and md5 (A0);"),
        ("every file 5.18.107 changes and the 5.18.106 files it keeps by\n#            their pinned",
         "every file 5.18.108 changes and the 5.18.107 files it keeps by\n#            their pinned"),
    ], why="H10: stage A")
    doc.lines_between("#            and AC-N2; 5.18.105's LM-G1 and LM-G2; 5.18.107's MG-G1, 092 in QF-G2's trial, neg092 and NA-G1 (refusals),",
                      "#            in the state file, BD_A); the backup,",
        "#            and AC-N2; 5.18.105's LM-G1 and LM-G2; 5.18.107's MG-G1 (092 present and whole alone, QD4), 092 none\n"
        "#            pending in QF-G2's trial and NA-G1 (refusals); NS-G1 (a refusal: quote_fees_enabled or\n"
        "#            connection_quote_full_enabled reading on, QD10), the archived plans (QD18: a refusal where one carries a\n"
        "#            name Part Q's catalogue gives a kit) and SA (notes); the backup,", why="H10: stage A's 5.18.108 readings")
    doc.lines_between("#          B NS-B1, LK-B1 and the baselines, then the documented deploy (or, with --rollback, rb_pre107",
                      "#            typed, the documented deploy of 5.18.106 — nothing written, no switch tool); the copy's time on each file",
        "#          B NS-B1, LK-B1 and the baselines, then the documented deploy (or, with --rollback, rb_pre108 — LK-RB0,\n"
        "#            Part QF's two switches and texts, the settings text, the open YES windows — and, once ROLLBACK is typed,\n"
        "#            the documented deploy of 5.18.107 — nothing written, no switch tool and no drain); the copy's\n"
        "#            time on each file", why="H10: stage B (QD14, QD15)")
    doc.lines_between("#          V as 5.18.106 (V1's automatic rollback writes nothing",
                      "#            wrote no burst mark, ai_burst_merge_enabled read off since stage A): the public pages and the",
        "#          V as 5.18.107 (V1's automatic rollback writes nothing, runs no switch tool, and RB108 once verified; Part\n"
        "#            QF's two switches read off since stage A, every switch kept): the public pages and the", why="H10: stage V")
    doc.lines_between("#          R 5.18.107 installed: MG-CA1, MG-CA2, NA-CA1, ME-CA1 and ME-CA2;",
                      "#          R 5.18.107 installed: MG-CA1, MG-CA2, NA-CA1, ME-CA1 and ME-CA2;",
        "#          R 5.18.108 installed: MG-CA1, NA-CA1, ME-CA1 and ME-CA2; the archived plans through the installed code\n"
        "#            (QD18); LK-CA1, LK-CA2, LK-ON and LM-CA1, LM-CA2", why="H10: stage R's own (QD5, QD6, QD18, QD20)")
    doc.lines_between("#            pinned sha256, 5.18.106's kept files by theirs,",
                      "#            signature, ai.media among its workers' events, and the queued no-AI alert left for the worker;",
        "#            pinned sha256, 5.18.107's kept files by theirs,\n"
        "#            php -l on every PHP file it changes or adds; R7 the ledger the same (092 last); R2–R22 as 5.18.103 but\n"
        "#            R7 and R13 (R3 with 088 beside 086 and 087: BA1, every row unchanged; R7 the database's ledger exactly as\n"
        "#            stage A read it, 092 last — none added by 5.18.108 — and its size; R13 the event processor at its Uganda\n"
        "#            signature, ai.media among its workers' events, and the queued no-AI alert left for the worker;", why="H10: R7 (QD5)")
    doc.lines_between("#          RB after a rollback (rb_pre107 before it;",
                      "#            tracks (QC-RB1, re-pointed), the uCRM catalogue's table counted, 5.18.103's own screen's and read by 5.18.106",
        "#          RB after a rollback (rb_pre108 before it; RB108 after it — master, LK-RB1, the rows, LM-RB1, Part QF's two\n"
        f"#            switches read again): 5.18.107's files by sha256 where 5.18.108 changed them (Q-G1's set of {n_mod}), every\n"
        f"#            ladder key as before, the {n_a} files 5.18.108 adds on disk, named by nothing 771a3c1\n"
        "#            tracks (QC-RB1, re-pointed), the uCRM catalogue's table counted, 5.18.103's own screen's and read by 5.18.107",
        why="H10: RB (QD16)")
    doc.lines_between("#          F summary: which of the checks each name is (5.18.107's own first",
                      "#            LK-AO, LK-RB0, LK-RB1, LM-G1, LM-G2, LM-CA1, LM-CA2, LM-ON, LM-RB1; then 5.18.104's, QF-G1–QF-G3,",
        "#          F summary: which of the checks each name is (5.18.108's own first — SA-G1, SA-CA1; then 5.18.107's own,\n"
        "#            re-pointed — MG-G1, MG-CA1, NA-G1, NA-CA1, NS-G1, NS-B1, SA, ME-CA1, ME-CA2, RB108; then 5.18.105's,\n"
        "#            carried — LK-G1, LK-B1, LK-CA1, LK-CA2, LK-ON, LK-AO, LK-RB0, LK-RB1, LM-G1, LM-G2, LM-CA1, LM-CA2, LM-ON, LM-RB1; then 5.18.104's, QF-G1–QF-G3,",
        why="H10: F's names")
    doc.lines_between("#            sheet's path; three states, FAIL first — PASSED, NOT YET (ME-CA1's, --after-only only, exit status 3) and",
                      "#            the put-back paragraph",
        para(clean("sheet's path; three states, FAIL first — PASSED, NOT YET (ME-CA1's, --after-only only, exit status 3) and "
             "FAILED, its lead NA-CA1's probe-1 throw alone (QD7); --after-only (20 minutes after the copy, and again after the "
             "switch-on of root docs/77 §QF.16) and the quarantine's --check, each its own command with its own log; the "
             "screens (on Uganda, the assistant's plan list and the public price pages without an archived plan; every switch "
             "kept by the deploy) and the operator's steps — where the ladder stands; after a PASSED --after-only alone, the "
             "owner's steps of root docs/77 §QF.16, keyed on LK-AO's reading of Part QF's two switches, its two set_config "
             "commands each its own; the rollback last, after the verdict, its own block — Part QF's two switches off first, "
             "each alone — and the put-back by hand, after the put-back paragraph", "F"), first=CONT),
        why="H10: F's summary")

    # ── H11: the summary ──
    doc.lines_between('echo "  names             MG-G1, MG-CA1, MG-CA2, NA-G1, NA-CA1, NS-G1, NS-B1, SA, ME-CA1, ME-CA2, RB-X and RB107 are"',
                      'echo "                    docs/74 §H.4, §H.5), carried — LM-RB1 inverted, LK-G1\'s two notes gone (root docs/75 §L.3,"',
        'echo "  names             SA-G1 and SA-CA1 are $EXPECTED_VERSION\'s own, the archived plans at stage A and after the copy"\n'
        'echo "                    (root docs/77 §QF.15.3 QD18); MG-G1, MG-CA1, NA-G1, NA-CA1, NS-G1, NS-B1, SA, ME-CA1, ME-CA2 and"\n'
        'echo "                    RB108 are 5.18.107\'s own"\n'
        'echo "                    (root docs/76 §T.3–§T.7), carried and re-pointed as $EXPECTED_VERSION\'s (root docs/77 §QF.15.3):"\n'
        'echo "                    NS-G1 and NS-B1 on Part QF\'s two switches, MG-G1 on 092 present and whole, MG-CA1 one reading,"\n'
        'echo "                    ME-CA2 on ai_reply and inbound_mail, RB107 as RB108 — 092\'s first-apply checks and the drain"\n'
        'echo "                    retired (QD4–QD6, QD15, QD16, QD20); LK-G1, LK-B1, LK-CA1, LK-CA2, LK-ON,"\n'
        'echo "                    LK-AO, LK-RB0, LK-RB1, LM-G1, LM-G2, LM-CA1, LM-CA2, LM-ON and LM-RB1 are 5.18.105\'s (root"\n'
        'echo "                    docs/74 §H.4, §H.5), carried — LM-RB1 inverted, LK-G1\'s two notes gone (root docs/75 §L.3,"',
        why="H11: names")
    doc.line('  echo "  what changed      on this Uganda server, in force from the copy: Part X\'s assistant-off list',
        clean('  echo "  what changed      on this Uganda server, in force from the copy: a uCRM service plan marked archived exactly '
        'true leaves the assistant\'s plan list and, up to 10 minutes later (the feed\'s cache, public_prices_cache.json), the '
        'public price feed (root docs/77 §QF.12; read before the copy and after it, QD18); built and OFF, each its own switch '
        'until you turn it on in the switch-on session (root docs/77 §QF.16): quote_fees_enabled, then '
        'connection_quote_full_enabled, and their three settings, read at their defaults. K, Q and W.1 stay as found, '
        '$BASELINE_VERSION\'s own. The sales follow-up\'s ladder is $BASELINE_VERSION\'s$( if [ "$MODE" = "after" ]; then echo '
        '"; its keys as LK-AO above reads them against the deploy\'s: the steps on now ($( [ -n "$LK_AO_ON" ] && printf \'%s\' '
        '"$LK_AO_ON" | tr \',\' \' \' || printf \'not read — LK-AO above\')); Part QF\'s two switches as LK-AO reads them: '
        'quote_fees_enabled $(rb_kq "${LK_AO_LINE:-}" quote_fees_enabled), connection_quote_full_enabled $(rb_kq '
        '"${LK_AO_LINE:-}" connection_quote_full_enabled)"; else echo ", and every key of it is as this run found it (LK-CA1), '
        'Part QF\'s two switches off (NS-B1): the steps that are on keep running ($(qf_kv "${LK_B1:-$LK_G1}" on | tr \',\' \' '
        '\'))"; fi)"', "what changed"), why="H11: what changed")
    doc.subs([
        ("the quotation summary's sign-off, $BASELINE_VERSION's line as text (QS-G1, QS-CA1; webhook.php $BASELINE_VERSION's byte for byte);",
         "the quotation summary's sign-off, $BASELINE_VERSION's line as text (QS-G1, QS-CA1; webhook.php's other changes act only under quote_fees_enabled);"),
        ("QuoteOrganization.php, TenantProfile.php, PublicPriceFeed.php, includes/api/api_retailer.php,",
         "QuoteOrganization.php, TenantProfile.php, includes/api/api_retailer.php,"),
        ("the database — nothing written by this run (BA1), 092 added by the plugin's own runner the only change of its ledger (R7, MG-CA1);",
         "the database — nothing written by this run and no migration added (R7, BA1);"),
        ("(K, Q and W.1 among them once you turn them on; root docs/76 §K)",
         "(Part QF's two switches and its texts among them once you turn them on; root docs/77 §QF.16)"),
        ("as this run found it (LK-B1, LK-CA1), K's, Q's and W.1's switches off (NS-G1, NS-B1)",
         "as this run found it (LK-B1, LK-CA1), Part QF's two switches off (NS-G1, NS-B1)"),
        ("which 5.18.104 through 5.18.107 carry unchanged and add none to", "which 5.18.104 through 5.18.108 carry unchanged and add none to"),
        ("the assistant's prompt as A10 and R16 build it, rule 8 and K's and Q's per-turn facts left out (root docs/76 §T.14, DF-1);",
         "the assistant's prompt as A10 and R16 build it, rule 8 and K's and Q's per-turn facts left out, and Part QF's fees and full layout with them (root docs/76 §T.14, DF-1; root docs/77 §QF.15.3 QD23);"),
        ('echo "                    rollback, of the web-direct ones with no quotation yet — a record only: 5.18.106, put back,"',
         'echo "                    rollback, of the web-direct ones with no quotation yet — a record only: 5.18.107, put back,"'),
    ], why="H11: what did not, the cash sheet")
    doc.line('  echo "  migrations        092 (wa_no_ai, created empty),',
             '  echo "  migrations        none added: 089, 090 and 091 as 5.18.104 left them and 092 as 5.18.107\'s first boot applied it (30 Nov), each at the pin by sha256 and md5 (A0, QF-G1, QF-CA1, MG-G1, MG-CA1); the ledger the same before and after (R7)"',
             why="H11: migrations (QD3, QD5)")
    doc.lines_between('  echo "  check it          --after-only, each run its own command, alone, with its own log and its own cash sheet:"',
                      '  echo "                    and again after each of root docs/76 §K\'s steps',
        '  echo "  check it          --after-only, each run its own command, alone, with its own log and its own cash sheet:"\n'
        '  echo "                    at least 20 minutes after the copy ($( [ -n "${R19_COPY_T:-}" ] && utc_of $(( R19_COPY_T + 1200 )) || echo "the copy\'s time is not recorded")) — the 600-s jobs start within about 900 s of it: ME-CA1 then reads master\'s own record (NOT YET, exit status 3, until each of the four follow-up jobs has started and returned after the copy, and it says when to run it again), and R19 whether the quarantine still holds, conclusively once master\'s record shows the retry job run more than two minutes after the copy:"\n'
        '  echo "      $AFTER_CMD"\n'
        '  echo "                    and again after the switch-on session of root docs/77 §QF.16 (its step 7; the owner\'s steps, printed after a PASSED run)$( [ -n "$F_QORG" ] && echo " — the uCRM catalogue\'s switch is said as found (QC-ON1: ok while it is on, a note while it is off)"):"',
        why="H11: check it (R19's rule: the 30 Nov record's wording defect)")
    doc.lines_between('  echo "  the screens       as the steps now on make them — My quotations once list is on, WhatsApp offers once"',
                      '  echo "                    screen of uCRM\'s changes. Do NOT make a test quote for a real customer:"',
        clean('  echo "  the screens       as the steps now on make them — My quotations once list is on, WhatsApp offers once"\n'
        '  echo "                    offers-test, the Inbox\'s voice transcript once voice-staff, the quotation chases once chase;"\n'
        '  echo "                    and on Uganda, whatever the steps: the assistant\'s plan list and the public price pages without"\n'
        '  echo "                    a plan uCRM marks archived exactly true (the feed up to 10 minutes after a change: its cache);"\n'
        '  echo "                    once quote_fees_enabled is on, the staff summary\'s monthly figures with the monthly fee; once"\n'
        '  echo "                    connection_quote_full_enabled is on, the WhatsApp quotation\'s full layout and its YES and"\n'
        '  echo "                    payment turns (root docs/77 §QF.16); the WhatsApp AI screen\'s OpenAI key field says set or not"\n'
        '  echo "                    set and never shows the key (VN-K2); every other screen as under $BASELINE_VERSION: the"\n'
        '  echo "                    assistant-off list, the Salesperson numbers card, the Cashbook and ECO Bank as before. No"\n'
        '  echo "                    screen of uCRM\'s changes. Do NOT make a test quote for a real customer:"', "the screens (after)"),
        why="H11: the screens (after; QD34)")
    doc.lines_between('  echo "  the screens       every switch of the sales follow-up is as this run found it (LK-CA1, QF-CA5), K, Q and W.1"',
                      '  echo "                    a real customer:"',
        clean('  echo "  the screens       every switch of the sales follow-up is as this run found it (LK-CA1, QF-CA5), K, Q and W.1"\n'
        '  echo "                    among them, and Part QF\'s two switches off (NS-B1), so every screen is as under"\n'
        '  echo "                    $BASELINE_VERSION with the steps that are on — but, on Uganda, the assistant\'s plan list and the"\n'
        '  echo "                    public price pages leave out a plan uCRM marks archived exactly true (the feed up to 10 minutes"\n'
        '  echo "                    after the copy: its cache; root docs/77 §QF.12). No screen of uCRM\'s changes. Do NOT make a"\n'
        '  echo "                    test quote for a real customer:"', "the screens (deploy)"),
        why="H11: the screens (deploy; QD34)")
    doc.lines_between('  echo "  your steps        yours alone, one at a time and only in the ladder\'s order (root docs/73 §H.2.3, C6) — this"',
                      '  echo "                    runs. Where the ladder stands, read-only:"',
        '  echo "  your steps        yours alone, one at a time and only in the ladder\'s order (root docs/73 §H.2.3, C6) — this"\n'
        '  echo "                    script does none of them, and kept every one as it found it. Each ladder step: on, then its"\n'
        '  echo "                    check, each its own command, alone, through the switch tool\'s wrapper, its log in"\n'
        '  echo "                    /root/dnb-sales; never while this script, its --after-only or its rollback runs. Part QF\'s"\n'
        '  echo "                    switch-on — quote_fees_enabled, then connection_quote_full_enabled — only once $EXPECTED_VERSION"\n'
        '  echo "                    serves and its --after-only (above) has PASSED: that run prints the owner\'s steps of root"\n'
        '  echo "                    docs/77 §QF.16, in their order; their two set_config commands log in $OUT, N-QF13"\n'
        '  echo "                    (scripts/part-e-readings.sh) in /root/dnb-sales, scripts/dnb-ai-check.sh in /root/dnb-ai."\n'
        '  echo "                    Where the ladder stands, read-only:"',
        why="H11: your steps (each command's log folder: the 30 Nov record's defect)")
    doc.sub('  echo "                    A step behaves under $EXPECTED_VERSION as under $BASELINE_VERSION, but a number on the assistant-off list gets no follow-up, offer, chase or win-back, and once K is on a customer holding a live quotation gets no AI-written enquiry follow-up (root docs/76 §X, §E.3)."',
            '  echo "                    A step behaves under $EXPECTED_VERSION as under $BASELINE_VERSION — the ladder and its tool are $BASELINE_VERSION\'s byte for byte, the assistant-off list and K as before — but once connection_quote_full_enabled is on the enquiry follow-up\'s escalation scan reads only the model\'s own words (root docs/77 §QF.7.3)."',
            why="H11: a step behaves")
    doc.lines_between('  echo "  deploy again      only once the cause of the rollback is understood, with K\'s, Q\'s and W.1\'s switches off"',
                      '  echo "                    stays off until you turn it on). Then --redeploy, its own command, alone:"',
        '  echo "  deploy again      only once the cause of the rollback is understood, with Part QF\'s two switches off —"\n'
        '  echo "                    quote_fees_enabled and connection_quote_full_enabled (NS-G1 refuses otherwise), turned off"\n'
        '  echo "                    before the rollback with $EXPECTED_VERSION\'s own set_config, since $BASELINE_VERSION\'s refuses both"\n'
        '  echo "                    keys (where one was left on through it, RB108 above names its repair); this rollback wrote"\n'
        '  echo "                    nothing, so a switch you turned off before it stays off until you turn it on. K, Q and W.1 stay"\n'
        '  echo "                    as they are. Then --redeploy, its own command, alone:"',
        why="H11: deploy again (QD10, QD14)")
    doc.sub("The owner's steps (root docs/76 §K) wait for a PASSED --after-only.", "The owner's steps (root docs/77 §QF.16) wait for a PASSED --after-only.",
            why="H11: NOT YET")

    # ── H11: the owner's steps (root docs/77 §QF.15.3 QD24, QD26, QD32–QD34; §QF.16) ──
    OWNER = r"""# 5.18.108 (root docs/77 §QF.15.3 QD24, QD26, QD32–QD34; §QF.16): after a PASSED --after-only — no FAIL and no NOT
# YET — the owner's switch-on session, keyed on LK-AO's reading of Part QF's two switches (rb_kq on LK_AO_LINE: on, off
# or unread — NS-G1's rule, its positive control held): both off — §QF.16's steps after the deploy, in its order, by
# step number from step 0 (N-QF13 first), with no product name, plan name or amount (each step points to §QF.16), the uCRM acts as text only, the
# two read-only readings named in plain text (scripts/part-e-readings.sh, scripts/dnb-ai-check.sh), and step 5's two
# set_config commands, each a named display variable (partDV: QF_FEES_ON_CMD, then QF_FULL_ON_CMD), each alone with
# text between, the second only where LK-AO's reading reads Part Q on (connection_quote_enabled, the pin's
# ConnectionQuote::on: nsread's cq) — otherwise a note that Q must be on first; both on — the switch-on is done (LK-AO)
# and the switch-off reference alone (QD32, QD14); one on, or not read — that state named, no uCRM step and no command.
# A NOT YET or a FAILED run prints none of it (a NOT YET prints the one --after-only to run again). 5.18.107's §K steps
# (K, Q with v10, W.1, X and O7, W.2–W.6) are done (root docs/07, 30 Nov–2 Dec) and gone.
if [ "$MODE" = "after" ] && [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ]; then
  QF_AO_FEES="$(rb_kq "${LK_AO_LINE:-}" quote_fees_enabled)"; QF_AO_FULL="$(rb_kq "${LK_AO_LINE:-}" connection_quote_full_enabled)"
  case ",$(kv "${LK_AO_LINE:-}" nsread)," in *,cq:1,*) QF_AO_Q="on" ;; *,cq:0,*) QF_AO_Q="off" ;; *) QF_AO_Q="not read" ;; esac
  echo
  case "$QF_AO_FEES/$QF_AO_FULL" in
    off/off)
  echo "  the owner's steps root docs/77 §QF.16 — $EXPECTED_VERSION serves, this --after-only PASSED and LK-AO reads both of"
  echo "                    Part QF's switches off, so the switch-on session may follow: yours alone, in one session, in"
  echo "                    this order, one step at a time — each act in uCRM yours on its own screen, each command alone,"
  echo "                    with its own log; this script runs none of them, and none while it runs. No name, price or"
  echo "                    amount is printed here: each step's are root docs/77 §QF.16's, under the same number. A step"
  echo "                    N-QF13 already shows done is not done again. Every test chat comes from a staff number only."
  if [ "$(sed -n 's/^REDEPLOY=//p' "$STATE" 2>/dev/null | tail -n1)" = "1" ]; then
  echo "                    THIS INSTALL WAS ROLLED BACK AND REDEPLOYED: IF THE SWITCH-ON SESSION RAN BEFORE THE ROLLBACK,"
  echo "                    STEPS 1–4 MAY ALREADY BE DONE — READ N-QF13 FIRST (STEP 0)."
  fi
  echo "                    0. First N-QF13 (scripts/part-e-readings.sh, read-only, its own command, its log in"
  echo "                    /root/dnb-sales). Where it shows step 1's surcharge defined, or the two new plans under the"
  echo "                    exact names, that creation was done before — a rollback or a full switch-off keeps them"
  echo "                    (§QF.16) — and is never done again: a second plan under one exact name makes Part Q refuse on"
  echo "                    every turn and the staff summary print whichever uCRM lists last (QD30), and a second surcharge"
  echo "                    leaves the monthly billing ambiguous. Where it shows the two renamed plans not yet archived,"
  echo "                    step 2c is still to do. Go on from the first act it shows undone."
  echo "                    1. The surcharge: the one uCRM surcharge §QF.16 step 1 gives, created on uCRM's screen."
  echo "                    2. The plans (QF-O15): a. rename the two plans step 2a names; b. at once, create the two new"
  echo "                    plans with the exact names, prices and organization step 2b gives; c. archive the two renamed"
  echo "                    plans. Keep a, b and c to minutes. If uCRM refuses to archive a plan that services use, stop:"
  echo "                    undo, and send the log file — the switch-on waits for a decision. The undo, at any point before"
  echo "                    step 5: first take the exact names off the new plans (delete them where no service uses them,"
  echo "                    otherwise rename and archive them), and only then rename the old plans back and un-archive them;"
  echo "                    never undo by archiving alone (QD30). Then the checks, after the caches: N-QF13 again"
  echo "                    (scripts/part-e-readings.sh, read-only, its own command, its log in /root/dnb-sales); then"
  echo "                    scripts/dnb-ai-check.sh (read-only, its log in /root/dnb-ai), after the 60-second catalogue"
  echo "                    cache; then the public price feed, at least 10 minutes after step 2c — its cache,"
  echo "                    public_prices_cache.json, and max-age=300 in browsers (QD34) — each showing what step 2's"
  echo "                    check gives."
  echo "                    3. The monthly billing check (QF-O3): N-QF13 says the surcharge's price is \"equal to the"
  echo "                    product\"; then one test client whose only contacts are a staff number and a staff e-mail, a new"
  echo "                    service for it on the new plan step 3 names, with the surcharge, and its upcoming recurring"
  echo "                    invoice as step 3 gives it — if not, stop: the switch-on waits. Then end and delete that test"
  echo "                    service before uCRM's next recurring-invoice run, and read N-QF13 again: no test service is left"
  echo "                    on the new plans (QD33). From then on staff add the surcharge to every new service on the two"
  echo "                    new plans when it is activated."
  echo "                    4. The standard quotation records (QF-CK3): every one in force that carries a kit names both fee"
  echo "                    products, as step 4 gives; add a missing one on the uCRM catalogue screen, then run"
  echo "                    scripts/dnb-ai-check.sh again until QF-CK3 reads clean."
  echo "                    5. Switch on (root docs/77 §QF.8.1): quote_fees_enabled, then connection_quote_full_enabled —"
  echo "                    each its own command, alone, as the book's owner on the live data folder, each logging itself"
  echo "                    in $OUT; set_config refuses the other order, and then saves nothing."
  if owner_cmds; then
    if [ "$QF_AO_Q" != "on" ]; then
  echo "                    PART Q'S SWITCH, connection_quote_enabled, DOES NOT READ ON (LK-AO: $QF_AO_Q), AND Q MUST BE ON"
  echo "                    FIRST: turn it on before this step, then run --after-only again (check it, above) — it prints"
  echo "                    both commands while both of Part QF's switches read off. DO NOT RUN THE LINE BELOW FROM THIS LOG:"
  echo "                    run it from that --after-only's own steps, together with the second. For reference only:"
    fi
  echo "      $QF_FEES_ON_CMD"
  echo "                    It prints the line \"  quote_fees_enabled = 1\" once it has saved; without that line take"
  echo "                    nothing as saved, and go no further."
    if [ "$QF_AO_Q" = "on" ]; then
  echo "                    Then, only once that line has printed, the second — Part Q's switch, connection_quote_enabled,"
  echo "                    reads on (LK-AO), as the full layout needs:"
  echo "      $QF_FULL_ON_CMD"
  echo "                    It prints the line \"  connection_quote_full_enabled = 1\" once it has saved."
    else
  echo "                    The second, connection_quote_full_enabled, is not printed: Part Q's switch does not read on."
    fi
  else
  echo "                    No command is printed: the owner of plugin.sqlite3 (DB_OWNER) or the data folder is not known — a settings write runs as that user, never as root; send the log file."
  fi
  echo "                    6. The wording, once both switches read on: QD25's save, scripts/qf-wording-switch-on.sh, its own"
  echo "                    command as its own header gives it, its log in /root/dnb-sales — it refuses unless both switches"
  echo "                    read on and while a kept copy exists, asks you to type YES, and keeps a copy of"
  echo "                    ai_fact_kit_taxes, ai_fact_prices, connection_quote_tax_line and the two Knowledge Base rows just"
  echo "                    before it saves §QF.8.2's texts; then reword the two Knowledge Base rows on the AI Knowledge Base"
  echo "                    screen, as §QF.8.2 gives them. Its restore is scripts/qf-wording-restore.sh, after a typed"
  echo "                    RESTORE — never scripts/tax-wording-restore.sh, which brings back the texts of before 11 Dec."
  echo "                    7. The checks: --after-only again (check it, above) — LK-AO then names the switch-on and the"
  echo "                    wording as changes since the deploy; scripts/dnb-ai-check.sh — the fees in the FEES list and none"
  echo "                    under HARDWARE, the full layout builds (QF-CK1), QF-CK3 clean; the public price feed, at least"
  echo "                    10 minutes after step 2c, lists no inactive or archived plan (its cache; QD34); the first chat,"
  echo "                    and the optional second, third and fourth, from a staff number only (QD33). A test uCRM"
  echo "                    quotation only for step 3's test client, whose only contacts are staff's — the plugin WhatsApps"
  echo "                    every new quotation to its client — showing what step 7 gives. Part Q's own live tests are not"
  echo "                    a gate: this step exercises the same block in its full layout (QD26)."
  echo "                    A fault after the switch-on (the block, the fees or the YES check): switch"
  echo "                    connection_quote_full_enabled off alone (QD32) — quote_fees_enabled off too brings back the"
  echo "                    pre-existing defect. Both off only before a rollback, in its order (QD14; the rollback below)." ;;
    on/on)
  echo "  the owner's steps root docs/77 §QF.16 — the switch-on is done (LK-AO): quote_fees_enabled and"
  echo "                    connection_quote_full_enabled both read on; no step is printed again. A fault after the"
  echo "                    switch-on (the block, the fees or the YES check) is remedied by switching"
  echo "                    connection_quote_full_enabled off alone (root docs/77 §QF.15.3 QD32): the quotation then goes to"
  echo "                    a colleague with a hand-over, and the fees list and the staff summary's monthly split stay right."
  echo "                    Both off only before a rollback, in its order (QD14; the rollback below)." ;;
    *)
  echo "  the owner's steps root docs/77 §QF.16 — none printed: LK-AO reads quote_fees_enabled $QF_AO_FEES and"
  echo "                    connection_quote_full_enabled $QF_AO_FULL."
  case "$QF_AO_FEES/$QF_AO_FULL" in
    unread/*|*/unread)
  echo "                    Not read (LK-AO's reading: unread=$(kv "${LK_AO_LINE:-}" unread) nsctl=$(kv "${LK_AO_LINE:-}" nsctl)): no uCRM step and no"
  echo "                    command is printed. Run --after-only again"
  echo "                    (check it, above), its own command, alone, and send the log file." ;;
    on/off)
  echo "                    The switch-on is half done (root docs/77 §QF.16 step 5), or a fault was remedied by switching"
  echo "                    connection_quote_full_enabled off alone (QD32): no uCRM step and no command is printed here."
  echo "                    Finish or undo the switch-on only as root docs/77 §QF.16 gives it." ;;
    *)
  echo "                    connection_quote_full_enabled on with quote_fees_enabled off is not a state set_config makes (it"
  echo "                    refuses that order): no uCRM step and no command is printed; send the log file." ;;
  esac ;;
  esac
fi
"""
    clean(OWNER, "the owner's steps")
    doc.between("# 5.18.107 (root docs/76 §K, §T.9): after a PASSED --after-only — no FAIL and no NOT YET — the owner's own steps, each",
                "# 5.18.98 — after a PASSED deploy or --after-only whose G3",
                OWNER + "# 5.18.98 — after a PASSED deploy or --after-only whose G3", keep_ends=False, why="H11: the owner's steps (QD24)")

    # ── H12: the FAILED summary's lead — NA-CA1's probe-1 throw alone (root docs/77 §QF.15.3 QD7) ──
    LEAD = (
        "# 5.18.108 (root docs/77 §QF.15.3 QD7): one failure after the copy leads the FAILED summary — NA-CA1's first probe,\n"
        "# the worker's own read of the assistant-off list (5.18.107's 092), throwing (MG_SAY=na, set by mg_after alone): in\n"
        "# capitals, no AI reply. 5.18.107's other cases (MG-CA1's wait, 092 not whole, a PARTIAL line, a probe past the first)\n"
        "# went with 092's first apply (QD5, QD6); facts only, nothing run.\n"
        'if [ "$FAIL" != "0" ] && [ "${MG_SAY:-}" = "na" ]; then\n'
        '  echo\n'
        '  echo "  NO UGANDA CUSTOMER GETS AN AI REPLY: THE ASSISTANT-OFF LIST (wa_no_ai, 5.18.107\'S MIGRATION 092) CANNOT BE READ THE"\n'
        '  echo "  WAY THE WORKER READS IT (NA-CA1 ABOVE, ITS FIRST PROBE) — EACH ai.reply DIES AFTER ABOUT 36 MINUTES OF BACKOFF, WITH"\n'
        '  echo "  A STAFF ALERT AND NO HAND-OVER."\n'
        'fi\n')
    doc.between("# 5.18.107 (root docs/76 §T.3 item 7): a failure of 092's after the copy leads the FAILED summary — NA-CA1 first (in\n",
                'if [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ]; then echo; echo "  $EXPECTED_VERSION ($MODE): PASSED.',
                LEAD + 'if [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ]; then echo; echo "  $EXPECTED_VERSION ($MODE): PASSED.',
                keep_ends=False, why="H12: the FAILED summary's lead (QD7)")
    doc.sub('$( if [ -n "${MG_SAY:-}" ]; then echo " — a failure after the copy means the rollback (root docs/76 §M), never an automatic one: root docs/76 §K\'s two commands first, then the rollback command, each alone, at the end of this summary. Send this LOG FILE back (never the cash sheet)."; else',
            '$( if [ "${MG_SAY:-}" = "na" ]; then echo " — a failure after the copy means the rollback (root docs/76 §M, carried; root docs/77 §QF.15.3 QD7), never an automatic one: Part QF\'s two switches off first where either reads on (QD14), then the rollback command, each alone, at the end of this summary. Send this LOG FILE back (never the cash sheet)."; else',
            why="H12: the FAILED line (QD7, QD14)")

    # ── the result ──
    t = doc.t
    blk = t[t.index('if [ "$MODE" = "after" ] && [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ]; then\n'):]
    blk = blk[:blk.index("\nfi\n")]
    if (blk.count(f'  echo "      ${DV_FEES_ON}"\n'), blk.count(f'  echo "      ${DV_FULL_ON}"\n')) != (1, 1) \
            or blk.index(f'  echo "      ${DV_FEES_ON}"') > blk.index(f'  echo "      ${DV_FULL_ON}"') \
            or t.count("$" + DV_FEES_ON) != 1 or t.count("$" + DV_FULL_ON) != 1 \
            or len(re.findall(r"(?m)^\s*if owner_cmds; then$", blk)) != 1 \
            or any(("set_config.php" in l or "QF_WRAPPER" in l) and not l.lstrip().startswith('echo "') for l in blk.split("\n")):
        raise SystemExit("PART H: the owner's steps do not print step 5's two commands once each, in order, under one owner_cmds")
    for s in ('  echo "  the owner\'s steps root docs/77 §QF.16 — ', "    off/off)\n", "    on/on)\n", "unread/*|*/unread)",
              '$(rb_kq "${LK_AO_LINE:-}" quote_fees_enabled)'):
        if s not in blk:
            raise SystemExit(f"PART H: the owner's steps lack {s!r} (QD24's three states)")
    if t.count('[ "${MG_SAY:-}" = "na" ]') != 2 or "MG_SAY\" in" in t or t.count("    na) echo") != 0:
        raise SystemExit("PART H: the FAILED lead and line are not keyed on MG_SAY=na alone (QD7)")
    for s in ("deploy-5.18.108.sh — on Uganda, the AI quotation carries", "5.18.108'S OWN CHECKS (root docs/77 §QF.15).",
              "the owner's steps root docs/77 §QF.16", f'echo "      ${DV_FEES_ON}"', f'echo "      ${DV_FULL_ON}"',
              "#   --after-only         the deploy already happened: run the checks again — MG-CA1 and NA-CA1",
              "# 5.18.107 must be the live plugin:", "The owner's steps (root docs/77 §QF.16) wait for a PASSED --after-only."):
        doc.must(s, None, why="partH's result")
    head = t[:t.index("\nset -uo pipefail\n")]
    summ = t[t.index('hdr "F. Summary"'):t.index("# 5.18.98 — after a PASSED deploy or --after-only whose G3")]
    for s in ("deploy-5.18.107.sh — on Uganda", "5.18.107'S OWN CHECKS (root docs/76", "5.18.106'S OWN CHECKS, RETIRED", "root docs/76 §K",
              "K's, Q's and W.1's switches off", "K's, Q's or W.1's switch", "§K's switch-off and drain", "the settings text v10, then",
              "rb_pre107", "RB107 after it", "RB107 once", "RB-X", "BD_A", "burst-drain", "ai_burst_merge_enabled and the drain",
              "MG-CA2 and NA-CA1", "092 added once", "db_mig107", "neg092 and NA-G1", "one migration added", "bf29cbd",
              "5.18.106 is live", "5.18.106 must be", "while 5.18.106", "AGAINST 5.18.106'S CODE", "deploy 5.18.107 again",
              "release/5.18.107, is cut", "the 40 files", "(its 115", "(416)", "(75)", "nine lib classes",
              "K_ON_CMD", "Q_ON_CMD", "W1_ON_CMD", "(root docs/76 §T.7)", "(root docs/76 §T.9)"):
        if s in head:
            i = head.index(s); ln = head.count("\n", 0, i) + 1
            raise SystemExit(f"PART H: {s!r} is still in the header (line {ln}: {head[max(0, i - 100):i + 60]!r})")
    for s in ("root docs/76 §K", "K's, Q's and W.1's", "K, Q and W.1 only once", "092 added by the plugin's own runner",
              "092 (wa_no_ai, created empty)", "K_ON_CMD", "Q_ON_CMD", "W1_ON_CMD", "MG-CA1'S WAIT ABOVE", "    unk) echo",
              "    mg) echo", "    log) echo", "the settings text v10", "webhook.php $BASELINE_VERSION's byte for byte",
              "PublicPriceFeed.php, includes/api", "conclusively once master has run the retry job after the copy",
              "its log in /root/dnb-sales; never while", "once K is on a customer holding", "Part X's assistant-off list (migration 092"):
        if s in summ:
            i = summ.index(s)
            raise SystemExit(f"PART H: {s!r} is still in the summary: {summ[max(0, i - 100):i + 60]!r}")
    # the 5.18.107-only wordings this part replaced, gone from the whole script
    for s in ("deploy-5.18.107.sh — on Uganda, the quotation built in code", "#   5.18.107'S OWN CHECKS (root docs/76 §T.3–§T.7).",
              "5.18.106'S OWN CHECKS, RETIRED", "the owner's steps root docs/76 §K", 'echo "      $K_ON_CMD"', 'echo "      $Q_ON_CMD"',
              'echo "      $W1_ON_CMD"', "MG-CA1'S WAIT ABOVE: NO BOOT HAS APPLIED 092",
              "root docs/76 §K's two commands first, then the rollback command", "The owner's steps (root docs/76 §K) wait",
              "script does none of them, and kept every one as it found it. K, Q and W.1 only once",
              "#   --after-only         the deploy already happened: run the checks again — MG-CA1, MG-CA2",
              "conclusively once master has run the retry job after the copy:", "# Before the deploy (root docs/76 §T.9)",
              "with K's, Q's and W.1's switches off", "K's, Q's and W.1's switches off (NS-B1): the steps that are on keep running",
              "Part X's assistant-off list (migration 092, created empty", 'echo "  migrations        092 (wa_no_ai, created empty)',
              "Files, against bf29cbd:", "only with K, Q and W.1 off (NS-G1)", "#   --rollback           typed ROLLBACK, after rb_pre107"):
        doc.mustnot(s, why="partH: a 5.18.107-only wording it replaced")
    # the header's own width: partH's paragraphs are wrapped at 120 (para); the carried ones keep their lines, so the count
    # of longer lines may not grow beyond the source's
    src = ctx["src_text"]
    n_src = sum(1 for l in src[:src.index("\nset -uo pipefail\n")].split("\n") if len(l) > 120)
    n_now = sum(1 for l in head.split("\n") if len(l) > 120)
    if n_now > n_src:
        raise SystemExit(f"PART H: {n_now} header lines are longer than 120 characters, more than the source's {n_src}")
    # for partZ (Z14, Z16, Z17) and keepcheck108 (K5's weakened copies): the strings this part printed
    ctx.update(h_title="# deploy-5.18.108.sh — ", h_steps=(f'  echo "      ${DV_FEES_ON}"', f'  echo "      ${DV_FULL_ON}"'),
               h_own="5.18.108'S OWN CHECKS (root docs/77 §QF.15).", h_owner_head="  echo \"  the owner's steps root docs/77 §QF.16 — ")
