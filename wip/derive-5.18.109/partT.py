# Part T — the carried texts, for 5.18.109 (root docs/81 §R.6.3 RD16, RD17, RD18; §R.6.5; wip/derive-5.18.109/MAP.md,
# partT; CRITIC.md §2 C9, C17, §4 item 7, §5). Carried from wip/derive-5.18.108/partT.py, whose edits are spent: they
# turned 5.18.107's words into 5.18.108's. Its method stays — every fact a new text states is read off Git first,
# then asserted (old, new, 1) substitutions and lines_between, then the result checked: the old wordings gone from
# their places, the new present — and its Git assertions are reused, re-pointed: 3767406 (5.18.108) is live and the
# rollback target, the pin (5.18.109) the release. Every anchor is 5.18.108's own text or text an earlier part wrote
# (partR's MODE_NOTE); none is a 5.18.107 string. The BODY only: between "set -uo pipefail" and "# Every command
# printed here stands alone on its line" — the header and the summary are partH's (so the summary's D9 note,
# 5.18.108's partT E#51, is handed to partH, see ctx).
#   T1 the carried texts, each stepped one release: 088's, BA1's and the ECO surface's migrations (093 added: no bank
#      table), BK3's links, A24, the cash probes and readings, QC-RB2 and V1's reading of it, QC-G1, QF-G1's one form
#      (E#26 — C9: partSA leaves it to this part), 090's line in vn_stage (not qf_stage: CRITIC §4 item 7), the RB notes
#      of the voice notes (said apart from 5.18.109's win-back), the offers and P7, P7's baseline, TN, A22 and R23,
#      the put-back's sentence and PUTBACK_HAZARD's first half (C17: 5.18.108's line split kept; partR owns the rest),
#      BASE_DIFFERS, BR1, Q-G1, LM's call site (RD18), V6, Q-CA5, RB's quoting code and its records, four comments
#      naming 5.18.107 as live; MODE_NOTE's web-direct sentence (partR's text), re-verified from Git against the delta;
#      the Inbox note (stale since 5.18.106) and the import tool's line range, read off the pin.
#   T2 the files 5.18.109 changes: PERSONA (RD16) — Part FW's two declared replacements (tests/fixtures/fw_prompt.php
#      at the pin, staged with the pin's code, loaded only at its pinned sha256) put into the baseline's prompts for A10
#      and R16, each required exactly once in the two sales conversations and nowhere else, else ?repl:<case>:<n>; RB
#      puts none in; the signatures MEASURED by the rehearsal (QD23's rule), so this part starts INTERIM (both fields
#      empty, RD16's expected value standing in) and persona109.py records the measurement. QS (webhook.php is the same
#      file in both releases; its summary's tax line takes new words from lib/QuoteTaxLine.php). AC_L1_SUMS re-derived
#      from the pin and AC-CA2's reason (RD17): the QD22 text goes, and the derivation proves from Git that the drive's
#      cases 5 and 6 print no tax line.
#   T3 carried and asserted, not re-edited: VN-CA4's --after-only branch and QF_COPY_UNIX in the state file.
# Comments and printed words, but RD16's PERSONA_PHP, persona_state, the pin's staged fixture and the three call sites.
# No product's, plan's or person's name, no price and no amount is written: the fixture's wordings are read at run
# time from the file, never typed into the script, and the result is checked to name no catalogue item more often
# than before.
import re, subprocess, textwrap, json, os.path
from d109lib import git, sha_at, delta

V108, V109 = "5.18.108", "5.18.109"
# cut 2's figures (root docs/81 §R.5, §R.6.6; the rule, §R.6.1): expectations, asserted equal to Git's at the pin,
# never written from them
N_ADDED, N_CHANGED, N_KEPT, N_TESTS = 19, 86, 483, 15   # cut 2 (28 Dec): cut 1's 17, 72, 487 and 14, with F-AC1's 2 added (BalanceSign, test_balance_sign), 14 changed and 4 leaving the kept list
LIB_ADDED = ["lib/BalanceSign.php", "lib/CustomerStanding.php", "lib/ExistingCustomer.php"]   # cut 2: F-AC1's BalanceSign
NEW_CLASSES = ["ExistingCustomer", "CustomerStanding", "BalanceSign"]
MIG = "migrations/093_price_hi_lead_ask.sql"
FW_PROMPT = "tests/fixtures/fw_prompt.php"          # RD16: Part FW's two declared replacements, the pin's own file
# cut 2 (the review of cut 2): the Inbox's files F-AC1 changes, found by what they do — the Inbox API, which answers the
# two lookups wa_crm_client_info and wa_customer_360, and the two pages that call them (asserted from Git below)
IB_API = "includes/api/api_whatsapp.php"
IB_FILES = [IB_API, "pwa/support.html", "tabs/engage/wa_inbox.php"]
# files the new texts call kept by 5.18.109: each in the kept list, outside the delta, the same at 3767406 and the pin
KEPT_NAMED = ["lib/KycService.php", "lib/UcrmQuoteLines.php", "lib/KycCrmSync.php", "lib/QuotationService.php",
              "cron_quote_wa.php", "lib/SalesNumbersAdmin.php", "tabs/engage/wa_ai_setup.php", "lib/CashbookService.php",
              "tools/cash_in_hand.php", "lib/UcrmCatalogue.php", "tabs/sales/ucrm_catalogue.php", "lib/QuoteAgentCopy.php",
              "includes/api/api_cron_debug.php", "includes/api/api_products_admin.php", "tabs/sales/applications.php",
              "tabs/sales/send_quote.php", "tabs/sales/kyc_form.php", "lib/QuoteOrganization.php", "lib/UcrmClientTarget.php",
              "lib/UcrmLeadSync.php", "lib/PluginQuotePdf.php", "profiles/uganda.json", "lib/TenantProfile.php",
              "lib/QuotePdfSource.php", "lib/UcrmQuoteLinks.php", "lib/StaffJobsGate.php", "lib/MigrationRunner.php",
              "lib/SalesFollowupChecks.php", "lib/SalesFollowupLadder.php", "public.php", "includes/navigation.php",
              "includes/post/post_kyc.php", "migrations/089_quote_followups.sql", "migrations/090_wa_voice.sql",
              "migrations/091_wa_offers.sql", "migrations/092_wa_no_ai.sql", "webhook.php", "prices.php", "shop.php",
              "lib/Handover.php", "lib/CustomerEmailDispatcher.php", "lib/DeliveryPdfService.php", "lib/InboxReplyRoute.php",
              "tests/test_quote_followup.php"]
# files the new texts rest on that need not be in the kept list: outside the delta, the same at 3767406 and the pin
SAME_NAMED = ["tests/quote_agent_copy/drive.php", "tests/fixtures/fake_smtp_server.php", "tabs/admin/ceo_dashboard.php",
              "tabs/sales/more_menu.php", "lib/CustomerEmails.php", "lib/MailService.php", "lib/EmailRecipients.php"]
# files the new texts call changed by 5.18.109
CHANGED_NAMED = ["lib/QuoteTaxLine.php", "tools/sales_followup.php", "lib/PublicPriceFeed.php", "tools/set_config.php",
                 "lib/DishNetAiBrain.php", "lib/BrainContext.php", "workers/AiReplyWorker.php", "cron/followup_run.php",
                 "lib/AlertService.php", "lib/FollowUpPolicy.php", "lib/ShopCatalogue.php", "assets/shop/catalogue.json",
                 "tools/import-from-ucrm.php", "lib/KitTaxNote.php", "lib/ConnectionQuote.php", "lib/FeeProducts.php"]
# RD8: the eight FLAGS keys 5.18.109 adds — Parts E, V and U's switches, Part E's four settings and O15's ids
NEW_KEYS = ["ai_plan_exclude_ids", "customer_standing_enabled", "existing_customer_alert_cooldown_hours",
            "existing_customer_enabled", "existing_customer_reply_hours", "existing_customer_reply_text",
            "existing_customer_scope", "winback_ended_enabled"]
QF_KEYS = ["quote_fees_enabled", "connection_quote_full_enabled", "connection_quote_yes_hours", "connection_quote_yes_reply",
           "connection_quote_yes_reply_unsure"]   # Part QF's five (5.18.108): AC-CA2's harness configuration names none
# the web-direct quoting files (QC-RB2, MODE_NOTE) and the only calls they make into a class 5.18.109 changes
WEB_DIRECT = ["lib/KycService.php", "lib/UcrmQuoteLines.php", "lib/KycCrmSync.php"]
WEB_DIRECT_CALLS = {("PublicPriceFeed", "planKey"), ("PublicPriceFeed", "planPrice"), ("ShopCatalogue", "nameKey"),
                    ("ShopCatalogue", "accessoryNameKeys")}
# what the cash readings, the uCRM catalogue's note, TN and P7 read through: no file they reach is in the delta
REACH_NONE = {"cash": ["lib/CashbookService.php", "lib/CashbookNonCashView.php", "tools/cash_in_hand.php",
                       "lib/PluginConfig.php", "lib/currency.php"],
              "catalogue": ["lib/UcrmCatalogue.php", "tabs/sales/ucrm_catalogue.php"],
              "owner rule": ["lib/SalesNumbersAdmin.php"], "P7": ["lib/QuoteAgentCopy.php"]}
P7_COMMIT = "994d660"    # 5.18.104's release commit (LM's control): P7's delta is its own over its parent, 5.18.103
V107_COMMIT = "771a3c1"  # 5.18.107's release commit: its own Inbox change (the Inbox note)
# AC-CA2's drive: the seven library files it requires, and its fake uCRM's answer for a quotation's PDF (RD17)
DRIVE_LIBS = ["StoreInterface", "SqliteStore", "CrmApiClient", "MailService", "EmailRecipients", "CustomerEmailDispatcher",
              "QuotationService"]
DRIVE_PDF = "public function getRawContent(string $path): ?string { $this->log[] = ['RAW', $path, null]; return $this->spec['pdf'] ?? '%PDF-1.4 qac-test-bytes'; }"
SPEC_KEYS = ["root", "data", "config", "crm", "mailer", "steps", "out", "error_log"]
STRIP_FUNCS = {"threadText", "ownRows", "ugandaText"}   # FollowUpPolicy's strip lists: they read QuoteTaxLine::TEXT
UG_SET = "$ugFw = TenantProfile::resolveId((array)$this->config) === 'uganda';"   # Part FW's gate (RD16)
# RD16 (QD23's rule): PERSONA's two signatures, MEASURED on the release commit by the rehearsal (RD25). Until it has
# measured them, RD16's expected value stands in and reads "expected", and the driver writes no committed script.
# persona109.py records a measurement — the value, PERSONA_MEASURED_ON (the commit, in full) and PERSONA_MEASURED_PHP
# (8.1.x, or 8.3.x with the reason the rehearsal could not run 8.1) — and refuses any value but RD16's. It stands for
# the pin only while that commit's tree outside tests/, tests/fixtures/fw_prompt.php counted in, is the pin's.
PERSONA = {"PERSONA_SIGNATURE": "cases=12 same=12 differs=- control=same base-ignores=no",
           "PERSONA_RB_SIGNATURE": "cases=12 same=12 differs=- control=same base-ignores=no"}
# cut 2 (d351a5b, 28 Dec): cut 1's measurement (d8aa5ce, 8.3.6, RD16's value) no longer stands for the pin — F-AC1 changes
# lib/DishNetAiBrain.php — so both are interim again until the measuring run on cut 2 (root docs/81 §R.6.6)
# cut 3 (3dceff8, 28 Dec 22:29 UTC): measured by the rehearsal's measuring run from P2.6 (RD16's value, 4,137 passed,
# 3 failed — the chain's 3, none since), recorded by persona109.py
PERSONA_MEASURED_ON = "3dceff8434995ee2d423ca6ac031d4074ee25e49"
PERSONA_MEASURED_PHP = "8.3.6 — no PHP 8.1 in the rehearsal's container (/usr/bin/php8.3 only; the stand-in docker runs the host's php); production runs 8.1.34"
PERSONA_PROV = ("root docs/81 §R.6 RD16, RD25 (QD23's rule): A10's, R16's and RB's comparison (PERSONA_PHP) of 3767406's "
                "prompts — Part FW's two declared replacements (tests/fixtures/fw_prompt.php at the pin) put in for A10 and "
                "R16, none for RB — with the pin's, in the rehearsal on the release commit from 5.18.108 live as it is (QF "
                "off, K, Q and W.1 on, O-9's sentence at a fictitious amount, no E, V, U or O15 key), on PHP 8.1 where the "
                "rehearsal can run it, else 8.3 with the reason recorded; production runs PHP 8.1.34")
# the 5.18.108-only wordings this part replaces, each its own anchor's text: none may be left in the body. 5.18.108's
# generic bans ("read by nothing" and its kin) are dropped — partA's and partMG's 093 texts use them rightly — and the
# stale names in STALE are refused only in the lines this part writes, its own places.
STALE = ("771a3c1", "5.18.107 here", "live 5.18.107")
GONE = ("$EXPECTED_VERSION changes one Inbox file", "$EXPECTED_VERSION changes no Inbox file", "5.18.98 through 5.18.108 leave them", "the control. 5.18.107's code", "5.18.107's\n# code and 5.18.108's from Git",
        "5.18.107's and 5.18.108's code from Git", "project: 5.18.108 does not change cash in hand", "# 5.18.107 classes (G3)",
        "5.18.108 changes none of the files they are read through", "carried: 5.18.107's code and 5.18.108's, both from Git",
        "5.18.108 changes no file of the Cashbook's", "# code (5.18.107's, from Git)", "— 5.18.108 changes no figure",
        "C1–C5 again, 5.18.107's code from Git", "5.18.97 through 5.18.108 do not change it", "a record: 5.18.107, the\n#",
        "5.18.107, the rollback target, retries", "5.18.107 handles each exactly as 5.18.108", "5.18.107 handles each as\n",
        "5.18.107 retries and quotes each exactly as 5.18.108", "— 5.18.108 changes nothing of how a web-direct application",
        "read by 5.18.107 again after a 5.18.108", "5.18.107 keeps each on the direct rules",
        "which 5.18.103's through 5.18.108's code write too", "5.18.108 changes nothing of the uCRM catalogue",
        "the one form 5.18.105 through 5.18.108 accept", "5.18.105 through 5.18.108: 090", "under 771a3c1 as Part V's",
        "# 771a3c1 as Part O's", "continue under 771a3c1 as its", "5.18.107 since 5.18.108",
        "(5.18.107, which this rollback puts back", "(5.18.100 through 5.18.108)", "carried by 5.18.102 through 5.18.108 ─",
        "and 5.18.108 only in whQuoteFees and the summary's\n# monthly",
        "and 5.18.108 only in whQuoteFees and the summary's monthly figures behind quote_fees_enabled, never these lines",
        "changes $QS_FILE only in whQuoteFees", "which 5.18.108 keeps byte for byte; each must",
        "and 5.18.107 handles a web-direct application as 5.18.108", "PUTBACK_HAZARD=\"The put-back below copies 5.18.107's",
        "5.18.107 quotes each itself", "baseline's (5.18.107 here)", "baseline (5.18.107 here)", "is live (5.18.107 here)",
        "release\n# (5.18.107 here)", "rollback target (5.18.107 here)", "no 5.18.107 file names any", "5.18.108's 11 —",
        "the installed plugin is live 5.18.107", "the live plugin is 5.18.107", "every file 771a3c1 tracks",
        "5.18.108 brings no migration of its own", "QD21): the masked lines in the pin,\n  # in 771a3c1",
        "(and so does the rollback target, 5.18.107)", "two-prices hint, which 5.18.108 keeps byte for byte)",
        "writes none of them, and 5.18.108 adds none.", "and 5.18.108 adds none: applied before this run",
        "unchanged by 5.18.108 (Q-G1, Q-CA1)", "5.18.108 changes one of its files, not where it",
        "5.18.107's here; lib/DishNetAiBrain.php", "for the first time since 5.18.104 the two webhook.php files differ",
        "5.18.96 does not change the brain", "The assistant's prompt is 5.18.90's", "import-from-ucrm.php:131-165",
        "$BASELINE_VERSION's one Inbox change", "root docs/77 §QF.15.3 QD23).", "5.18.108 changes both again, but nothing",
        "is not a bank table either, and 5.18.108 adds none:",
        "A web-direct application is handled by $BASELINE_VERSION exactly as $EXPECTED_VERSION handles it, so")
WORDS = {2: "two", 3: "three", 4: "four", 5: "five", 12: "twelve"}
NUM = re.compile(r"(?<![0-9A-Za-z_])\d{1,3}(?:,\d{3})+(?![0-9])|(?<![0-9A-Za-z_.])\d{4,}(?![0-9A-Za-z_])")   # Z23's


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
    out = textwrap.wrap(" ".join(text.split()), width=120, initial_indent=lead, subsequent_indent=lead,
                        break_long_words=False, break_on_hyphens=False)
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


def _methods(src):
    """A class's methods (four-space indent), each its body as text, keyed by name."""
    out, cur = {}, None
    for l in src.split("\n"):
        m = re.match(r"^    (?:(?:public|private|protected|static|final)\s+)*function\s+(\w+)\s*\(", l)
        if m:
            cur = m.group(1)
            if cur in out:
                raise SystemExit(f"PART T: method {cur} is declared twice")
            out[cur] = []
            continue
        if cur:
            out[cur].append(l)
    return {k: "\n".join(v) for k, v in out.items()}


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


def _accessory_keys(catalogue, withheld_rule):
    """ShopCatalogue::accessoryNameKeys over a catalogue.json, by load()'s rule: at 3767406 a fee keeps its own kind (one
    with another period is dropped); at the pin (withheld_rule) a withheld product keeps its own kind too."""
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
        if it.get("kind") == "fee":
            if str(it.get("period", "")).strip() not in ("once", "month"):
                continue
            kind = "fee"
        if withheld_rule and it.get("kind") == "withheld":
            kind = "withheld"
        if kind != "accessory":
            continue
        m = it.get("match", [name])
        match = [str(x).strip() for x in (m if isinstance(m, list) else [m]) if str(x).strip() != ""] or [name]
        out |= {key(x) for x in match}
    return out


def _php_lits(src):
    """The PHP string literals of SRC in order, unescaped, as (start, end, value): comments outside strings skipped."""
    out, i, n = [], 0, len(src)
    while i < n:
        ch = src[i]
        if src.startswith("//", i) or ch == "#":
            j = src.find("\n", i)
            i = n if j < 0 else j
            continue
        if src.startswith("/*", i):
            j = src.find("*/", i + 2)
            i = n if j < 0 else j + 2
            continue
        if ch in "'\"":
            j, buf = i + 1, []
            while j < n and src[j] != ch:
                if src[j] == "\\" and j + 1 < n:
                    nx = src[j + 1]
                    if ch == "'":
                        buf.append(nx if nx in "'\\" else "\\" + nx)
                    else:
                        buf.append({"n": "\n", "t": "\t", '"': '"', "\\": "\\", "$": "$"}.get(nx, "\\" + nx))
                    j += 2
                    continue
                buf.append(src[j])
                j += 1
            out.append((i, j + 1, "".join(buf)))
            i = j + 1
            continue
        i += 1
    return out


def _joined(src):
    return "".join(v for _, _, v in _php_lits(src))


def _fixture_pairs(src):
    """FW_PROMPT_REPLACEMENTS as the fixture declares it, read from its tokens: [[old, new], ...] (concatenations joined)."""
    head = "const FW_PROMPT_REPLACEMENTS = ["
    if src.count(head) != 1:
        raise SystemExit("PART T: the fixture does not declare FW_PROMPT_REPLACEMENTS once")
    body = src[src.index(head) + len(head) - 1:]
    lits = {a: (b, v) for a, b, v in _php_lits(body)}
    pairs, cur, val, depth, pos = [], [], None, 0, 0
    while pos < len(body):
        if pos in lits:
            b, v = lits[pos]
            val = (val or "") + v
            pos = b
            continue
        ch = body[pos]
        if body.startswith("//", pos):
            pos = body.find("\n", pos)
            continue
        if ch == "[":
            depth += 1
        elif ch in ",]":
            if val is not None:
                cur.append(val)
                val = None
            if ch == "]":
                depth -= 1
                if depth == 1:
                    pairs.append(cur)
                    cur = []
                if depth == 0:
                    break
        elif ch not in " \n\t.":
            raise SystemExit(f"PART T: the fixture's FW_PROMPT_REPLACEMENTS holds more than strings: {ch!r}")
        pos += 1
    return pairs


def _cases(brain):
    """channelRules' switch, case by case (its source text), and the whole function's text."""
    fl = _func(brain, "channelRules", "    }")
    starts = [i for i, l in enumerate(fl) if re.match(r"^            case '[a-z_]+':", l)]
    out = {}
    for a, b in zip(starts, starts[1:] + [len(fl)]):
        out[re.match(r"^            case '([a-z_]+)':", fl[a]).group(1)] = "\n".join(fl[a:b])
    return out, "\n".join(fl)


def _ternaries(src, var):
    """Every ($var ? A : B) in SRC: [A's literals joined, B's literals joined]."""
    lits = {a: (b, v) for a, b, v in _php_lits(src)}
    out = []
    for m in re.finditer(re.escape("(" + var), src):
        pos, depth, arms, cur, seen_q = m.end(), 1, [], [], False
        while pos < len(src):
            if pos in lits:
                b, v = lits[pos]
                cur.append(v)
                pos = b
                continue
            if src.startswith("//", pos):
                pos = src.find("\n", pos)
                continue
            ch = src[pos]
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth == 0:
                    arms.append("".join(cur))
                    break
            elif depth == 1 and ch == "?" and not seen_q:
                seen_q, cur = True, []
            elif depth == 1 and ch == ":" and seen_q:
                arms.append("".join(cur))
                cur = []
            pos += 1
        out.append(arms)
    return out


def apply(doc, ctx):
    repo, plugin, base, pin = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"]
    show = lambda c, p: git(repo, "show", f"{c}:{plugin}/{p}").decode()
    b7 = base[:7]
    if len(b7) != 7 or _const(doc, "BASELINE_COMMIT") != b7:
        raise SystemExit("PART T: BASELINE_COMMIT is not 3767406's short form as partA wrote it")
    t0 = doc.t
    i0 = t0.index("\nset -uo pipefail\n")
    j0 = t0.index("# Every command printed here stands alone on its line")
    head0, tail0 = t0[:i0], t0[j0:]

    # ── T4: every fact a new text states, read off Git first ──
    for c, v in ((base, V108), (pin, V109), (P7_COMMIT, "5.18.104"), (V107_COMMIT, "5.18.107")):
        m = re.search(r'^    "version": "([0-9.]+)",$', show(c, "manifest.json"), re.M)
        if not m or m.group(1) != v:
            raise SystemExit(f"PART T: manifest.json at {c[:7]} says {m.group(1) if m else '?'}, expected {v}")
    added, changed = delta(repo, base, pin, plugin)
    d109 = set(added) | set(changed)
    if (sorted(added), sorted(changed)) != (sorted(ctx["added"]), sorted(ctx["changed"])):
        raise SystemExit("PART T: Git's 3767406 → pin delta is not partA's")
    kept = _kept(doc)
    if kept != set(ctx["kept"]):
        raise SystemExit("PART T: PREV_KEPT_SHA256S is not partA's kept list")
    n_a, n_c, n_k = len(added), len(changed), len(kept)
    if (n_a, n_c, n_k) != (N_ADDED, N_CHANGED, N_KEPT) or (n_a, n_c, n_k) != (ctx["n_added"], ctx["n_changed"], ctx["n_kept"]):
        raise SystemExit(f"PART T: added {n_a}, changed {n_c}, kept {n_k} — not §R.6.1's {N_ADDED}, {N_CHANGED} and {N_KEPT}")
    tests = sorted(f for f in added if f.startswith("tests/"))
    libs = sorted(f for f in added if f.startswith("lib/"))
    if len(tests) != N_TESTS or libs != sorted(LIB_ADDED) or sorted(tests + libs + [MIG]) != sorted(added):
        raise SystemExit(f"PART T: the added files are {len(tests)} tests, {libs} and the rest — not {N_TESTS} tests, the "
                         "three classes and 093")
    if [f for f in sorted(d109) if f.startswith("migrations/")] != [MIG] or MIG not in added:
        raise SystemExit("PART T: the delta's one migration is not 093, added (RD5) — the texts below say so")
    mig_num, mig_label = re.fullmatch(r"migrations/(\d{3})_([a-z0-9_]+)\.sql", MIG).groups()
    if re.search(r"bank|cb_", show(pin, MIG), re.I):
        raise SystemExit("PART T: 093 names a bank table — 088's, BA1's and the ECO texts say it writes none")
    t_qf = [f for f in tests if re.fullmatch(r"tests/quote_followup/[A-Za-z_]+\.php", f)]
    t_fx = [f for f in tests if f.startswith("tests/fixtures/")]
    t_top = [f for f in tests if re.fullmatch(r"tests/test_[a-z0-9_]+\.php", f)]   # cut 2: F-AC1's tests/test_balance_sign.php
    if sorted(t_qf + t_fx + t_top) != tests or FW_PROMPT not in t_fx or t_top != ["tests/test_balance_sign.php"]:
        raise SystemExit("PART T: the added tests are not those under tests/quote_followup/, the fixtures and F-AC1's one")
    runner0 = show(base, "tests/test_quote_followup.php")
    if "foreach (glob(__DIR__ . '/quote_followup/*.php') ?: [] as $f) {" not in runner0 or \
            "foreach (glob(__DIR__ . '/quote_followup/mutants_*.php') ?: [] as $f) {" not in runner0:
        raise SystemExit("PART T: 3767406's tests/test_quote_followup.php does not glob tests/quote_followup/")
    for f in KEPT_NAMED:
        if f not in kept or f in d109 or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART T: {f} is not a kept file, the same at {b7} and the pin")
    for f in SAME_NAMED:
        if f in d109 or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART T: {f} is not the same at {b7} and the pin")
    if _const(doc, "BK_MORE") != "tabs/sales/more_menu.php" or _const(doc, "BK_CEO") != "tabs/admin/ceo_dashboard.php":
        raise SystemExit("PART T: BK_MORE or BK_CEO is not the file SAME_NAMED holds")
    for f in CHANGED_NAMED:
        if f not in changed:
            raise SystemExit(f"PART T: {f} is not among the files 5.18.109 changes")
    import partA
    if not {"lib/SalesFollowupChecks.php", "lib/SalesFollowupLadder.php"} <= set(partA.HELD) or \
            "tools/sales_followup.php" in partA.HELD:
        raise SystemExit("PART T: HELD does not hold the ladder trio's two files without its tool, as Q-G1 says")
    if any(re.search(r"ashbook|cash|[Bb]ank", f) for f in d109 if not f.startswith("tests/")):
        raise SystemExit("PART T: 5.18.109 changes a Cashbook, cash or bank file — the texts below say it changes none")
    if any(re.search(r"login|portal", f) for f in d109):
        raise SystemExit("PART T: 5.18.109 changes a sign-in or portal file — V6's note says the rollback target's page is the same")
    # F-AC1 (root docs/82 §AC.16) changes three Inbox files, and in each only the balance (the review of cut 2: "inbox"
    # in the path found one). The Inbox's files are those, tests aside, that answer or call the Inbox API's two lookups,
    # wa_crm_client_info and wa_customer_360: the same three at 3767406 and the pin, each changed, every delta path with
    # "inbox" in it among them, and the API and the support app headed as the Inbox's own
    ib_rx = re.compile(r"(\$act === |\bap\(|\bapi\()'(wa_crm_client_info|wa_customer_360)'")

    def ib_at(c):
        out = git(repo, "grep", "-l", "-F", "-e", "wa_crm_client_info", "-e", "wa_customer_360", c, "--", plugin).decode()
        fs = [h.split(":", 1)[1][len(plugin) + 1:] for h in out.split("\n") if h]
        return sorted(f for f in fs if not f.startswith("tests/") and ib_rx.search(show(c, f)))
    if ib_at(base) != IB_FILES or ib_at(pin) != IB_FILES or not set(IB_FILES) <= set(changed) or \
            not {f for f in d109 if re.search(r"inbox", f, re.I)} <= set(IB_FILES) or \
            show(pin, IB_API).count("// WHATSAPP UNIFIED INBOX") != 1 or \
            show(pin, "pwa/support.html").count("<p>Staff WhatsApp Inbox</p>") != 1:
        raise SystemExit("PART T: 5.18.109's Inbox files are not the Inbox API, the Inbox tab and the staff support app — "
                         "the Inbox note says so")
    ib_d = [l for l in git(repo, "diff", "-U0", base, pin, "--", f"{plugin}/tabs/engage/wa_inbox.php").decode().split("\n")
            if l[:1] in ("+", "-") and not l.startswith(("+++", "---"))]
    ib_old = sorted(l[1:].strip()[:24] for l in ib_d if l[0] == "-")
    ib_new = [l[1:].strip() for l in ib_d if l[0] == "+"]
    if ib_old != ["else if(bal<-0.01) parts", "else parts.push('<span s", "if(bal>0.01) parts.push(",
                  "var bal=parseFloat(info."] or len(ib_new) != 9 or \
            not all(l.startswith("//") or "st===" in l or l.startswith(("var st=", "var amt=", "else parts.push('<span style=\"color:#94a3b8;\">balance not available"))
                    for l in ib_new) or sum(bool(re.search(r"F-AC1(?!\d)", l)) for l in ib_new) != 1:
        raise SystemExit("PART T: tabs/engage/wa_inbox.php's change is not F-AC1's balance header alone — the Inbox note would be wrong")
    # the Inbox API (DERIVATION-1: what HELD guaranteed before cut 2): F-AC1 removes no line of it and adds only the
    # BalanceSign require, the two lookups' $_balLive and balance_state lines, and their comments; its sends and their
    # refusals are as many at 3767406 as at the pin — so the note's sentence on routing and refusal holds of this file too
    aw_d = [l for l in git(repo, "diff", "-U0", base, pin, "--", f"{plugin}/{IB_API}").decode().split("\n")
            if l[:1] in ("+", "-") and not l.startswith(("+++", "---"))]
    aw_new = [l[1:].strip() for l in aw_d if l[0] == "+"]
    aw_code = sorted(c for c in (l.split("//", 1)[0].rstrip() for l in aw_new) if c)
    bal_live = "if (is_numeric($cl['accountBalance'] ?? null)) $_balLive = (float)$cl['accountBalance'];"
    if any(l[0] == "-" for l in aw_d) or len(aw_new) != 18 or aw_code != sorted(
            ["require_once dirname(__DIR__, 2) . '/lib/BalanceSign.php';", "$_balLive = null;", "$_balLive = null;", bal_live,
             bal_live, "$info['balance_state'] = BalanceSign::stateOf($_balLive);",
             "$result['balance_state'] = BalanceSign::stateOf($_balLive);"]) or \
            sum(bool(re.search(r"F-AC1(?!\d)", l)) for l in aw_new) != 7:
        raise SystemExit(f"PART T: {IB_API}'s change is not F-AC1's balance_state alone — the Inbox note would be wrong")
    # the note's "the Inbox API that feeds both (…: wa_crm_client_info and wa_customer_360)": each lookup's $_balLive and
    # balance_state lines stand inside its own handler at the pin, and the Inbox tab and the support app call the two
    aw_src = show(pin, IB_API)
    for act, var in (("wa_crm_client_info", "info"), ("wa_customer_360", "result")):
        a = aw_src.find(f"\n    if ($act === '{act}') {{\n") if aw_src.count(f"\n    if ($act === '{act}') {{\n") == 1 else -1
        e = aw_src.find("\n    if ($act === ", a + 1) if a >= 0 else -1
        blk = aw_src[a:e] if 0 <= a < e else ""
        if [blk.count(s) for s in ("$_balLive = null;", bal_live, f"${var}['balance_state'] = BalanceSign::stateOf($_balLive);")] \
                != [1, 1, 1]:
            raise SystemExit(f"PART T: {IB_API}'s balance_state lines are not each inside {act}'s own handler — the Inbox note")
    if show(pin, "tabs/engage/wa_inbox.php").count("ap('wa_crm_client_info'") != 1 or \
            [show(pin, "pwa/support.html").count(f"api('{x}'") for x in ("wa_crm_client_info", "wa_customer_360")] != [1, 1]:
        raise SystemExit("PART T: the Inbox tab and the support app do not call the Inbox API's lookups as the Inbox note says")
    refuse = "if ($_route['mode'] === 'refused') $er2($_route['reason'], 409);"
    n_sr = {show(c, IB_API).count(s) for c in (base, pin) for s in (refuse, "InboxReplyRoute::decide(")}
    if len(n_sr) != 1 or min(n_sr) not in WORDS:
        raise SystemExit(f"PART T: the Inbox API's sends and refusals do not stand alike at {b7} and the pin: {sorted(n_sr)}")
    sends_w = WORDS[min(n_sr)]
    # the staff support app: F-AC1 changes its CRM bar's balance chip and its customer-360 sheet, nothing else of it
    su_d = [l for l in git(repo, "diff", "-U0", base, pin, "--", f"{plugin}/pwa/support.html").decode().split("\n")
            if l[:1] in ("+", "-") and not l.startswith(("+++", "---"))]
    su_new = [l[1:].strip() for l in su_d if l[0] == "+"]
    su_ok = ("//", ".crm-chip.grey{", ".c360-bal.grey{", "const bst = String(d.balance_state||'unknown');",
             "const amt = Math.abs(parseFloat(d.balance||0)).toFixed(2);", "chips.push(balChip);", "if (balEl) {",
             "let balChip = '<span class=\"crm-chip grey\">Balance not available</span>';",
             "let txt = 'Balance not available', cls = 'grey';", "balEl.textContent = txt; balEl.className = 'c360-bal '+cls;")
    if sorted(l[1:].strip()[:24] for l in su_d if l[0] == "-") != ["chips.push(`<span class=", "const bal = parseFloat(d",
                                                                    "const bal = parseFloat(d", "if (balEl) { balEl.textC"] \
            or len(su_new) != 24 or not all(l == "}" or "bst===" in l or l.startswith(su_ok) for l in su_new) \
            or sum(bool(re.search(r"F-AC1(?!\d)", l)) for l in su_new) != 5:
        raise SystemExit("PART T: pwa/support.html's change is not F-AC1's CRM bar chip and customer-360 sheet alone — the Inbox "
                         "note would be wrong")
    for what, start in REACH_NONE.items():
        hit = sorted(_closure(show, pin, start) & d109)
        if hit:
            raise SystemExit(f"PART T: the {what} files reach {hit}, which 5.18.109 changes — the texts below say otherwise")
    for f in ("migrations/089_quote_followups.sql", "migrations/090_wa_voice.sql", "migrations/091_wa_offers.sql",
              "migrations/092_wa_no_ai.sql", "lib/MigrationRunner.php"):
        if sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART T: {f} differs between {b7} and the pin")
    # the Inbox note: 5.18.104's change (a voice note's transcript), 5.18.107's (the assistant-off button), none since
    inbox = "tabs/engage/wa_inbox.php"
    for c, want in ((P7_COMMIT, True), ("7835906", False), ("bf29cbd", False), (V107_COMMIT, True), (base, False)):
        if (f"{plugin}/{inbox}" in git(repo, "diff", "--name-only", c + "^", c).decode().split("\n")) != want:
            raise SystemExit(f"PART T: {inbox} is {'not ' if want else ''}in {c[:7]}'s delta — the Inbox note would be wrong")
    if "transcript" not in git(repo, "diff", P7_COMMIT + "^", P7_COMMIT, "--", f"{plugin}/{inbox}").decode().lower() or \
            "Assistant off for this number" not in git(repo, "diff", V107_COMMIT + "^", V107_COMMIT, "--", f"{plugin}/{inbox}").decode() \
            or "Assistant off for this number" not in show(pin, inbox):
        raise SystemExit("PART T: 5.18.104's and 5.18.107's Inbox changes are not the transcript and the assistant-off button")
    if "its one Inbox change, on Uganda only, shows staff a voice note's machine transcript" not in \
            git(ctx["dev"], "show", "HEAD:scripts/deploy-5.18.104.sh").decode():
        raise SystemExit("PART T: 5.18.104's own script does not call the transcript its one Inbox change")
    # set_config.php: no bank line; nothing where it reaches uCRM; its FLAGS gain exactly RD8's eight keys, lose none
    scd = git(repo, "diff", base, pin, "--", f"{plugin}/tools/set_config.php").decode().split("\n")
    sc = [l for l in scd if l[:1] in ("+", "-") and not l.startswith(("+++", "---"))]
    if any(re.search(r"bank|ucrm_quote_organization_id|QuoteOrganization|CrmApiClient|\$crm\b", l, re.I) for l in sc):
        raise SystemExit("PART T: set_config.php's change touches a bank line or the way it reaches uCRM")

    def flags(c):
        ls = show(c, "tools/set_config.php").split("\n")
        a = ls.index("$FLAGS = [")
        b = next(i for i in range(a, len(ls)) if ls[i] == "];")
        out, cur = {}, None
        for l in ls[a + 1:b]:
            m = re.match(r"^    '([a-z0-9_]+)' => \['", l)
            if m:
                cur = m.group(1)
                if cur in out:
                    raise SystemExit(f"PART T: set_config.php's FLAGS hold {cur} twice")
                out[cur] = []
            if l.strip() == "" or l.lstrip().startswith("//"):
                continue
            if cur:
                out[cur].append(l)
        return {k: "\n".join(v) for k, v in out.items()}
    f0, f1 = flags(base), flags(pin)
    if sorted(set(f1) - set(f0)) != sorted(NEW_KEYS) or set(f0) - set(f1):
        raise SystemExit(f"PART T: set_config.php's FLAGS change by {sorted(set(f1) ^ set(f0))}, not RD8's eight keys")
    helped = sorted(k for k in f0 if f0[k] != f1[k])
    warns = sum(1 for l in sc if l.startswith("+") and "$warn[] = " in l) - sum(1 for l in sc if l.startswith("-") and "$warn[]" in l)
    e_settings = [k for k in NEW_KEYS if k.startswith("existing_customer_") and k != "existing_customer_enabled"]
    if len(helped) not in WORDS or warns != 1 or len(e_settings) not in WORDS or "ucrm_quote_organization_id" not in f1:
        raise SystemExit(f"PART T: set_config.php's change is not help texts of a few keys ({helped}), one warning ({warns}) "
                         "and Part E's settings, with ucrm_quote_organization_id still listed")
    # the web-direct quoting (QC-RB2, MODE_NOTE): the three files name no class 5.18.109 adds, Parts E and U reach
    # none of them, and they reach the changed classes only through four functions byte for byte the same, which
    # answer alike
    lib_classes = {re.sub(r"\.php$", "", f.split("/")[-1]) for f in d109 if f.startswith("lib/") and f.endswith(".php")}
    for f in WEB_DIRECT:
        t = show(pin, f)
        if any(c in t for c in NEW_CLASSES):
            raise SystemExit(f"PART T: {f} names a class 5.18.109 adds — the web-direct quoting would not be handled alike")
        calls = {(c, m) for c, m in re.findall(r"\b([A-Z][A-Za-z]+)::([a-zA-Z_]+)\s*\(", t) if c in lib_classes} | \
                {(c, m) for c, m in re.findall(r"\b([A-Z][A-Za-z]+)::([a-zA-Z_]+)\b", t) if c in lib_classes and m[0].islower()}
        if not calls <= WEB_DIRECT_CALLS or re.search(r"\bnew\s+(" + "|".join(sorted(lib_classes)) + r")\b", t):
            raise SystemExit(f"PART T: {f} reaches {sorted(calls - WEB_DIRECT_CALLS)} or constructs a changed class")
        if set(LIB_ADDED) & _closure(show, pin, [f]):
            raise SystemExit(f"PART T: {f} reaches Part E's or Part U's class")
    for cls, meth in sorted(WEB_DIRECT_CALLS):
        fn = _func(show(pin, f"lib/{cls}.php"), meth, "    }")
        if _func(show(base, f"lib/{cls}.php"), meth, "    }") != fn:
            raise SystemExit(f"PART T: {cls}::{meth} differs between {b7} and the pin")
        inner = set(re.findall(r"(?:self|static|[A-Z]\w+)::(\w+)\s*\(", "\n".join(fn[1:])))
        if not inner <= {"load", "nameKey"} or ("load" in inner and meth != "accessoryNameKeys"):
            raise SystemExit(f"PART T: {cls}::{meth} calls {sorted(inner)} — the web-direct claim reads only load() through it")
    if _accessory_keys(show(base, "assets/shop/catalogue.json"), False) != \
            _accessory_keys(show(pin, "assets/shop/catalogue.json"), True):
        raise SystemExit("PART T: accessoryNameKeys answers differently over the two releases' catalogues")
    sc_pin, sc_base = show(pin, "lib/ShopCatalogue.php"), show(base, "lib/ShopCatalogue.php")
    if "if ((string)($it['kind'] ?? '') === 'fee') {" not in sc_pin or "if ((string)($it['kind'] ?? '') === 'fee') {" not in sc_base \
            or "if ((string)($it['kind'] ?? '') === 'withheld') $item['kind'] = 'withheld';" not in sc_pin or "'withheld'" in sc_base:
        raise SystemExit("PART T: ShopCatalogue::load()'s fee and withheld rules are not as _accessory_keys reads them")
    # what BR1, BASE_DIFFERS and QC-RB1 say: no 3767406 file names a file or a class 5.18.109 adds
    args = ["git", "-C", repo, "grep", "-l", "-F"]
    for w in NEW_CLASSES + [os.path.basename(f) for f in added]:
        args += ["-e", w]
    r = subprocess.run(args + [base, "--", plugin], capture_output=True)
    if r.returncode != 1 or r.stdout.strip():
        raise SystemExit(f"PART T: a 3767406 file names a file or class 5.18.109 adds: {r.stdout.decode()[:200]}")
    # TN: the owner rule is still owners(); RB's quoting records: 5.18.109 adds no line naming a kind of them
    if "function owners(" not in show(pin, "lib/SalesNumbersAdmin.php"):
        raise SystemExit("PART T: the pin's SalesNumbersAdmin has no owners() — TN's comment would be wrong")
    adds = [l for f in d109 if not f.startswith("tests/")
            for l in git(repo, "diff", base, pin, "--", f"{plugin}/{f}").decode().split("\n") if l.startswith("+")]
    if any(re.search(r"quote_refused|quote_org_missing|quote_lines_source", l) for l in adds):
        raise SystemExit("PART T: 5.18.109 adds a line naming a quoting record kind — RB's records note would be wrong")
    # the import tool's hardware range, read off both commits: from its "── Hardware ──" line to the insert's "    ]);"
    def hw_range(c):
        ls = show(c, "tools/import-from-ucrm.php").split("\n")
        h = [i for i, l in enumerate(ls) if l.startswith("// ── Hardware ──")]
        if len(h) != 1:
            raise SystemExit(f"PART T: tools/import-from-ucrm.php at {c[:7]} has {len(h)} Hardware lines")
        e = next((i for i in range(h[0], len(ls)) if ls[i] == "    ]);"), None)
        if e is None:
            raise SystemExit(f"PART T: tools/import-from-ucrm.php at {c[:7]} has no insert after its Hardware line")
        return f"{h[0] + 1}-{e + 1}"
    hw0, hw1 = hw_range(base), hw_range(pin)
    if hw0 != "131-165" or hw1 == hw0:
        raise SystemExit(f"PART T: the import tool's hardware lines are {hw0} at {b7} (the carried text's) and {hw1} at the pin")
    # D9 (the summary's note, partH's now): neither of its files is in the delta
    if {"includes/post/post_kyc.php", "webhook.php", "lib/DeliveryPdfService.php"} & d109:
        raise SystemExit("PART T: 5.18.109 changes post_kyc.php, webhook.php or DeliveryPdfService.php — D9's note")

    # ── T2, RD16: PERSONA_PHP builds no fees, no quotation offer, no turn, no standing and no rule 8, so the brain's
    #    5.18.109 changes reach its prompts only through Part FW's two declared Uganda wordings in the sales channel ──
    body = _heredoc(doc, "PERSONA_PHP", "PHP")
    if "promptPreview" not in body or any(s in body for s in ("setTopicRule", "'quotation'", "\"quotation\"", "'turn'", "\"turn\"",
                                                             "'fees'", "\"fees\"", "standing")):
        raise SystemExit("PART T: PERSONA_PHP sets a quotation, a turn, fees, a standing or rule 8 — DF-1's wording would be false")
    if body.count('"products" => []') != 2 or body.count('"products"') != 2:
        raise SystemExit("PART T: PERSONA_PHP's two base contexts do not both carry \"products\" => [], and only that")
    for k in ('"sales" => $sales, "sales_identified" =>', '"support" => $support, "account" => ["channel" => "account"]'):
        if body.count(k) != 1:
            raise SystemExit("PART T: PERSONA_PHP's cases are not the two sales conversations and the support ones")
    brain, brain0 = show(pin, "lib/DishNetAiBrain.php"), show(base, "lib/DishNetAiBrain.php")
    for s in ("private static function feesIn(array $ctx): bool", "private function fullLayout(): bool",
              "public function promptPreview(array $context)", "public function setTopicRule(bool $on)",
              "private static function standingOf(array $cust): string", "public const STANDING_LINES = [",
              "public const STATUS_WORDS = [1 => 'active', 2 => 'ended', 3 => 'suspended'];"):
        if brain.count(s) != 1:
            raise SystemExit(f"PART T: the pin's brain does not declare {s!r} once")
    if "standingOf" in brain0 or "STANDING_LINES" in brain0 or "$ugFw" in brain0:
        raise SystemExit("PART T: 3767406's brain already has a standing or Part FW's gate — they would not be 5.18.109's")
    if "\n".join(_func(brain, "standingOf", "    }")).count("$cust['standing'] ?? null") != 1:
        raise SystemExit("PART T: standingOf() reads something other than customer.standing")
    if brain.count("self::feesIn($ctx)") != 2 or brain.count("self::FEES_MONEY_RULE") != 2:
        raise SystemExit("PART T: the fees reach the prompt other than through feesIn()")
    bl = brain.split("\n")
    calls = [i for i, l in enumerate(bl) if "$this->fullLayout()" in l]
    if len(calls) != 2 or any(not any("if (self::quotationOffer($ctx)) {" in bl[k] or ". ($quotationOffer" in bl[k]
                                      for k in range(max(0, i - 8), i + 1)) for i in calls):
        raise SystemExit("PART T: fullLayout() is read outside the quotation offer's two places")
    qo_src = "\n".join(_func(brain, "quotationOffer", "    }"))
    if "return self::quotation($ctx) === null;" not in qo_src or "($ctx['turn']['quotation_offer'] ?? null) !== true" not in qo_src:
        raise SystemExit("PART T: quotationOffer() does not need turn.quotation_offer as DF-1 says")
    bc = show(pin, "lib/BrainContext.php")
    if bc.count("if (is_string($standing) && in_array($standing, self::STANDINGS, true)) $out['customer']['standing'] = $standing;") != 1 \
            or bc.count("$standing = $in['customer']['standing'] ?? null;") != 1:
        raise SystemExit("PART T: the pin's BrainContext carries a standing other than from the caller's customer.standing")
    # F-AC1 (root docs/82 §AC.16) in the brain: only inside the ACCOUNT block, built only from a non-empty account entry
    # of the context, which the brain never fills itself. PERSONA_PHP sets none — the word stands twice, its account
    # conversation's name and that conversation's channel — so A10 and R16 do not check F-AC1 (PERSONA's and R16's comments)
    ac_head = "        $acct = $ctx['account'] ?? null;\n        if (is_array($acct) && $acct) {\n            $d .= \"\\nACCOUNT:\\n\";\n"
    ac_rx = r"BalanceSign|F-AC1(?!\d)|Balance: not available"
    if brain.count(ac_head) != 1 or brain0.count(ac_head) != 1 or "['account'] =" in brain or re.search(ac_rx, brain0):
        raise SystemExit("PART T: the ACCOUNT block is not read from the context's account entry alone at both commits, or "
                         "3767406's brain already has F-AC1")
    ac_a = brain.index(ac_head)
    ac_b = brain.index("\n        }\n", ac_a)
    ac_m = [m.start() for m in re.finditer(ac_rx, brain)]
    if not ac_m or any(not ac_a < i < ac_b for i in ac_m) or \
            not all(s in brain[ac_a:ac_b] for s in ("BalanceSign::owes($bal)", "BalanceSign::inCredit($bal)",
                                                    "- Balance: not available — it could not be read, so state no balance")):
        raise SystemExit("PART T: F-AC1's change to the brain is not the ACCOUNT block's alone — PERSONA's and R16's comments say so")
    if body.count('"account"') != 2 or "'account'" in body or body.count('"account" => ["channel" => "account"] + $support') != 1:
        raise SystemExit("PART T: PERSONA_PHP carries an account entry — F-AC1's ACCOUNT block would reach its prompts")
    # the gate of Part FW's wordings: set only from the configuration's profile (false on any doubt), read only in sales
    cases1, fn1 = _cases(brain)
    cases0, fn0 = _cases(brain0)
    ug = [l.strip() for l in bl if "$ugFw" in l]
    fl1 = [l.strip() for l in fn1.split("\n")]
    if len(ug) != 4 or ug[:2] != [UG_SET, "$ugFw = false;"] or not all(l.startswith(". ($ugFw") for l in ug[2:]) or \
            fl1[fl1.index(UG_SET) + 1:fl1.index(UG_SET) + 3] != ["} catch (\\Throwable $e) {", "$ugFw = false;"] or \
            fl1.index(UG_SET) > fl1.index("switch ($channel) {"):
        raise SystemExit(f"PART T: Part FW's gate is set or read other than as RD16's comment says: {ug[:2]}")
    if sorted(cases1) != sorted(cases0) or "sales" not in cases1 or fn1.count("$ugFw") != 4 or cases1["sales"].count("$ugFw") != 2:
        raise SystemExit("PART T: Part FW's gate is read outside channelRules' sales case")
    fx_src = show(pin, FW_PROMPT)
    pairs = _fixture_pairs(fx_src)
    if len(pairs) != 2 or any(len(p) != 2 or not p[0] or not p[1] or p[0] == p[1] for p in pairs) or \
            "function fw_prompt_apply(string $p, ?array &$counts = null): string" not in fx_src:
        raise SystemExit("PART T: the fixture does not declare two replacements of a non-empty text by another")
    for k, (old, new) in enumerate(pairs, 1):
        per = {c: _joined(s).count(old) for c, s in cases0.items()}
        if per.get("sales") != 1 or any(v for c, v in per.items() if c != "sales") or _joined(brain0).count(old) != 1:
            raise SystemExit(f"PART T: replacement {k}'s old text is not once in 3767406's sales rules and nowhere else: {per}")
    terns = _ternaries(cases1["sales"], "$ugFw")
    if len(terns) != 2 or any(len(t) != 2 for t in terns):
        raise SystemExit("PART T: the pin's sales rules do not hold two ($ugFw ? … : …) choices")
    for k, ((old, new), (ug_arm, other)) in enumerate(zip(pairs, terns), 1):
        if new.count(ug_arm) != 1 or old.count(other) != 1 or new.replace(ug_arm, other) != old:
            raise SystemExit(f"PART T: the pin's Uganda arm {k} is not the fixture's replacement {k}")
    fw_sha = sha_at(repo, pin, f"{plugin}/{FW_PROMPT}")
    # the measured-tree rule: outside tests/, the fixture counted in
    tree = lambda c: [r.split("\t", 1) for r in git(repo, "ls-tree", "-r", c, "--", plugin).decode().split("\n")
                      if r and (not r.split("\t", 1)[1].startswith(f"{plugin}/tests/") or r.split("\t", 1)[1] == f"{plugin}/{FW_PROMPT}")]
    st, why = "expected", PERSONA_PROV + " — not yet measured: RD16's expected value, 5.18.108's measured one (root docs/77 §QF.15.8), stands in"
    if PERSONA_MEASURED_ON:
        if not re.fullmatch(r"[0-9a-f]{40}", PERSONA_MEASURED_ON) or not PERSONA_MEASURED_PHP:
            raise SystemExit("PART T: a PERSONA measurement needs its commit in full and the PHP it ran on (RD16)")
        if subprocess.run(["git", "-C", repo, "cat-file", "-e", PERSONA_MEASURED_ON + "^{commit}"], capture_output=True).returncode == 0 \
                and tree(PERSONA_MEASURED_ON) == tree(pin):
            st, why = "measured", PERSONA_PROV + f" — measured on {PERSONA_MEASURED_ON[:7]}, PHP {PERSONA_MEASURED_PHP}"
        else:
            why = PERSONA_PROV + f" — measured on {PERSONA_MEASURED_ON[:7]}, whose tree outside tests/ (the fixture counted in) is not the pin's: measure again"
    meas = ctx.setdefault("measured", {})
    for k, v in PERSONA.items():
        if k in meas:
            raise SystemExit(f"PART T: {k} is in MEASURED already — partT owns it (RD16)")
        got = re.findall(rf'(?m)^{k}="([^"]*)"$', doc.t)
        if len(got) != 1:
            raise SystemExit(f"PART T: {k} is assigned {len(got)} times")
        if got[0] != v:
            doc.sub(f'{k}="{got[0]}"\n', f'{k}="{v}"\n', why=f"{k}: the value measured on the release commit (RD16)")
        meas[k] = (v, st, why)

    # ── T2, QS: webhook.php is the same file in both releases; its summary's tax line reads QuoteTaxLine::TEXT ──
    wh, wh0 = show(pin, "webhook.php"), show(base, "webhook.php")
    qn, qo, qg = _heredoc(doc, "QS_NEW_LINE", "LINE"), _heredoc(doc, "QS_OLD_LINE", "LINE"), _heredoc(doc, "QS_GATE_LINE", "LINE")
    qp = _const(doc, "QS_PHRASE")
    qs = lambda w: (f"new={sum(1 for l in w.split(chr(10)) if l == qn)} old={sum(1 for l in w.split(chr(10)) if l == qo)} "
                    f"phrase={sum(1 for l in w.split(chr(10)) if qp in l)} gate={sum(1 for l in w.split(chr(10)) if l == qg)}")
    if wh != wh0 or qs(wh) != _const(doc, "QS_TEXT_PIN") or qs(wh0) != _const(doc, "QS_TEXT_BASE"):
        raise SystemExit("PART T: webhook.php differs between the commits, or its sign-off counts are not QS_TEXT_PIN's")
    qtl0, qtl1 = show(base, "lib/QuoteTaxLine.php"), show(pin, "lib/QuoteTaxLine.php")
    text_of = lambda s: re.findall(r"(?m)^    public const TEXT = '([^']*)';$", s)
    if wh.count("QuoteTaxLine::TEXT") != 1 or len(text_of(qtl0)) != 1 or len(text_of(qtl1)) != 1 or text_of(qtl0) == text_of(qtl1):
        raise SystemExit("PART T: webhook.php does not print QuoteTaxLine::TEXT once, or 5.18.109 does not change TEXT")

    # ── T2, RD17: AC-CA2 compares two identical webhook.php files again; its cases 5 and 6 print no tax line ──
    for fn in ("whLog", "whQuotationEmail"):
        src_fn = "\n".join(_func(wh, fn, "}"))
        if re.search(r"QuoteTaxLine|PluginQuotePdf|buildProformaMessage", src_fn):
            raise SystemExit(f"PART T: webhook.php's {fn}() reaches a tax line")
    drv = show(pin, "tests/quote_agent_copy/drive.php")
    if re.findall(r"qac_function_source\(\$src, '([A-Za-z_]+)'\)", drv) != ["whLog", "whQuotationEmail"] or \
            "$config = (array)($spec['config'] ?? []);" not in drv or drv.count(DRIVE_PDF) != 1 or \
            "foreach (['" + "', '".join(DRIVE_LIBS) + "'] as $l) {" not in drv:
        raise SystemExit("PART T: AC-CA2's drive loads more than whLog and whQuotationEmail and its seven libraries, or its "
                         "fake uCRM's PDF is not '%PDF…' unless the spec sets one")
    ci = doc.t.index("    case 'ca2':      // ca2 CODE BASE DIR DRIVE")
    ca2 = doc.t[ci:doc.t.index("    case 'rb2':      // rb2 DB — AC-RB2", ci)]
    if "$cfgOf = function (string $country, bool $p7) use ($KEYS): array {" not in ca2:
        raise SystemExit("PART T: AC-CA2's mode does not build the harness's own configuration as read")
    for f, rx in (("tests/quote_agent_copy/drive.php", r"hash_file\('sha256', \$drive\) !== '([0-9a-f]{64})'"),
                  ("tests/fixtures/fake_smtp_server.php", r"hash_file\('sha256', \$relay\) !== '([0-9a-f]{64})'")):
        if re.findall(rx, ca2) != [sha_at(repo, pin, f"{plugin}/{f}")]:
            raise SystemExit(f"PART T: AC-CA2's pinned sha256 of {f} is not the pin's")
    if any(k in ca2 for k in QF_KEYS + NEW_KEYS):
        raise SystemExit("PART T: AC-CA2's harness configuration names a Part QF key or one of 5.18.109's")
    spec = re.findall(r"\$spec = \[(.*?)\];", ca2, re.S)
    if len(spec) != 1 or re.findall(r"'([a-z_]+)' =>", re.sub(r"\[[^\[\]]*\]", "[]", spec[0])) != SPEC_KEYS:
        raise SystemExit("PART T: AC-CA2's drive spec is not the eight keys, with no pdf")
    if ca2.count("$cfgOf('south-sudan', true)); }") != 1 or ca2.count("$cfgOf('uganda', false)); }") != 1:
        raise SystemExit("PART T: AC-CA2's cases 6 and 5 are not South Sudan's and Uganda's with P7 off")
    for c in (base, pin):
        qsv = _methods(show(c, "lib/QuotationService.php"))
        users = sorted(f for f, b in qsv.items() if "QuoteTaxLine::TEXT" in b)
        reach, todo = set(), ["createCrmQuote"]
        while todo:
            f = todo.pop()
            if f in reach or f not in qsv:
                continue
            reach.add(f)
            todo += re.findall(r"(?:\$this->|self::|static::)(\w+)\s*\(", qsv[f])
        if users != ["buildProformaMessage"] or "buildProformaMessage" in reach or "emailQuotePdf" not in reach or \
                "QuotePdfSource::fetch(" not in qsv["emailQuotePdf"]:
            raise SystemExit(f"PART T: at {c[:7]} QuotationService prints the tax line where createCrmQuote reaches it")
        ps = show(c, "lib/QuotePdfSource.php")
        if "if (strncmp($value, '%PDF', 4) === 0) return $value;" not in ps or \
                not 0 < ps.find("if ($bytes !== '') return [$bytes, 'ucrm'];") < ps.find("new PluginQuotePdf("):
            raise SystemExit(f"PART T: at {c[:7]} QuotePdfSource renders its own PDF before it takes uCRM's")
        cl = _closure(show, c, [f"lib/{l}.php" for l in DRIVE_LIBS])
        txt = {f: show(c, f) for f in sorted(cl)}
        named = sorted(f for f, t in txt.items() if "QuoteTaxLine::TEXT" in "\n".join(
            l for l in t.split("\n") if not l.lstrip().startswith(("*", "//", "/*"))))
        if not set(named) <= {"lib/QuotationService.php", "lib/PluginQuotePdf.php", "lib/FollowUpPolicy.php"} or \
                any("new PluginQuotePdf(" in t for f, t in txt.items() if f != "lib/QuotePdfSource.php"):
            raise SystemExit(f"PART T: at {c[:7]} the drive's code prints QuoteTaxLine::TEXT elsewhere: {named}")
        if "lib/FollowUpPolicy.php" in named:
            fup = _methods(txt["lib/FollowUpPolicy.php"])
            for f, b in fup.items():
                for l in b.split("\n"):
                    if "QuoteTaxLine::TEXT" in l and not l.lstrip().startswith(("*", "//")) and \
                            (f not in STRIP_FUNCS or "array_merge(" not in l):
                        raise SystemExit(f"PART T: at {c[:7]} FollowUpPolicy::{f} uses QuoteTaxLine::TEXT other than in a strip list")
    # AC_L1_SUMS: the four files' sha256 at 3767406, the same at the pin — 5.18.109 changes none of them
    files = _line_of(doc, 'AC_L1_FILES="').split('"')[1].split()
    p7a, p7c = delta(repo, P7_COMMIT + "^", P7_COMMIT, plugin)
    if files != ["lib/QuoteAgentCopy.php", "lib/QuotationService.php", "webhook.php", "lib/CustomerEmailDispatcher.php"] or \
            files[0] not in p7a or any(f not in p7c for f in files[1:]):
        raise SystemExit("PART T: AC_L1_FILES is not P7's added class and its three changed files (5.18.104 over 5.18.103)")
    sums_line = _line_of(doc, 'AC_L1_SUMS="')
    sums = " ".join(f"{f}:{sha_at(repo, base, plugin + '/' + f)}" for f in files)
    if sums_line.split('"')[1] != sums or sums != " ".join(f"{f}:{sha_at(repo, pin, plugin + '/' + f)}" for f in files) \
            or set(files) & d109:
        raise SystemExit("PART T: AC_L1_SUMS is not the four files' sha256 at 3767406 and the pin, or 5.18.109 changes one")
    # ── T3, carried: the DEPLOY step keeps the copy's start; VN-CA4's --after-only branch reads it ──
    doc.must("QF_COPY_UNIX=%s", 1, why="QD8: QF_COPY_UNIX stays in the state file (partMG's DEPLOY line)")
    doc.must("VN-CA4 judges what the deploy wrote in the deploy run", 1, why="T3, carried")

    # ── T1, the carried texts, each stepped one release (5.18.108 live, 5.18.109 the release) ──
    E = [
        # 088 and the bank links (A0, BR2, BA1, RB, CB; BK3)
        ("# file, and 5.18.105 and 5.18.106 add none, 5.18.107's one, 092 (wa_no_ai), is not a bank table either, and 5.18.108 adds none: 088 must be applied",
         f"# file, and 5.18.105 and 5.18.106 add none, 5.18.107's one, 092 (wa_no_ai), is not a bank table either, 5.18.108 adds none, and 5.18.109's one, {mig_num} ({mig_label}), is not a bank table either: 088 must be applied"),
        ("as 5.18.97 reviewed them and 5.18.98 through 5.18.108 leave them, byte for byte (Q-G1, Q-CA1)",
         "as 5.18.97 reviewed them and 5.18.98 through 5.18.109 leave them, byte for byte (Q-G1, Q-CA1)"),
        # A24/R26
        ("the control. 5.18.107's code\n# and the pin's carry the same gate", "the control. 5.18.108's code\n# and the pin's carry the same gate"),
        # the cash readings: the old code (the baseline's, from Git) and the new (the pin's)
        ("the copy checks C1–C5, 5.18.107's\n# code and 5.18.108's from Git; and the notes N1–N4. r23: 5.18.107's code from Git (TODAY) and the installed (D2), P0, the\n"
         "# installed tool; ECO Bank through the installed code (BA2: BK2 and G3 again); the copy checks with 5.18.107's code from\n",
         "the copy checks C1–C5, 5.18.108's\n# code and 5.18.109's from Git; and the notes N1–N4. r23: 5.18.108's code from Git (TODAY) and the installed (D2), P0, the\n"
         "# installed tool; ECO Bank through the installed code (BA2: BK2 and G3 again); the copy checks with 5.18.108's code from\n"),
        ("  # 5.18.107's and 5.18.108's code from Git, in R23 5.18.107's from Git and the installed.",
         "  # 5.18.108's and 5.18.109's code from Git, in R23 5.18.108's from Git and the installed."),
        ("project: 5.18.108 does not change cash in hand;", "project: 5.18.109 does not change cash in hand;"),
        ("# 5.18.107 classes (G3), the offered accounts (BN5) and the gate per switch state through the pin's (BK2); the copy checks\n"
         "# C1–C5, 5.18.107's code and 5.18.108's from Git on ONE copy of the master;",
         "# 5.18.108 classes (G3), the offered accounts (BN5) and the gate per switch state through the pin's (BK2); the copy checks\n"
         "# C1–C5, 5.18.108's code and 5.18.109's from Git on ONE copy of the master;"),
        ("  # The pin's code reads the cards as the live classes do — 5.18.108 changes none of the files they are read through (A0, Q-G1).",
         "  # The pin's code reads the cards as the live classes do — 5.18.109 changes none of the files they are read through (A0, Q-G1)."),
        ("carried: 5.18.107's code and 5.18.108's, both from Git, on ONE copy of the",
         "carried: 5.18.108's code and 5.18.109's, both from Git, on ONE copy of the"),
        ("  # both codes against each other: 5.18.108 changes no file of the Cashbook's, so they must be the same.",
         "  # both codes against each other: 5.18.109 changes no file of the Cashbook's, so they must be the same."),
        ("# code (5.18.107's, from Git) on the same copy equals D2 = A's SQL too,", "# code (5.18.108's, from Git) on the same copy equals D2 = A's SQL too,"),
        ("# BA2) — 5.18.108 changes no figure;", "# BA2) — 5.18.109 changes no figure;"),
        ("# C1–C5 again, 5.18.107's code from Git and the installed (CA2);", "# C1–C5 again, 5.18.108's code from Git and the installed (CA2);"),
        ("(its banner 5.18.96's: 5.18.97 through 5.18.108 do not change it)", "(its banner 5.18.96's: 5.18.97 through 5.18.109 do not change it)"),
        # QC-RB2 — the rollback target handles the web-direct applications as the release does (asserted above)
        ("a record: 5.18.107, the\n# rollback target, handles them exactly as 5.18.108 does", "a record: 5.18.108, the\n# rollback target, handles them exactly as 5.18.109 does"),
        ("    // counted for the record: 5.18.107, the rollback target, retries and quotes each exactly as 5.18.108 does (the same",
         "    // counted for the record: 5.18.108, the rollback target, retries and quotes each exactly as 5.18.109 does (the same"),
        ("# made, counted for the record — the rollback changes none of them: 5.18.107 handles each exactly as 5.18.108 does —",
         "# made, counted for the record — the rollback changes none of them: 5.18.108 handles each exactly as 5.18.109 does —"),
        ("a record: 5.18.107 handles each as\n  # 5.18.108 does, so the rollback leaves none to quote by hand;",
         "a record: 5.18.108 handles each as\n  # 5.18.109 does, so the rollback leaves none to quote by hand;"),
        ("the rollback changes nothing for them: 5.18.107 retries and quotes each exactly as 5.18.108 does (the same KycService and UcrmQuoteLines)",
         "the rollback changes nothing for them: 5.18.108 retries and quotes each exactly as 5.18.109 does (the same KycService and UcrmQuoteLines)"),
        ("— 5.18.108 changes nothing of how a web-direct application is quoted, so whichever release now serves",
         "— 5.18.109 changes nothing of how a web-direct application is quoted, so whichever release now serves"),
        ("read by 5.18.107 again after a 5.18.108\n# rollback,", "read by 5.18.108 again after a 5.18.109\n# rollback,"),
        ("the rollback rewrites no application, and 5.18.107 keeps each on the direct rules\n# exactly as 5.18.108 did",
         "the rollback rewrites no application, and 5.18.108 keeps each on the direct rules\n# exactly as 5.18.109 did"),
        ("— 5.18.107 keeps each on the direct rules exactly as 5.18.108 did (retried by its uCRM ids;",
         "— 5.18.108 keeps each on the direct rules exactly as 5.18.109 did (retried by its uCRM ids;"),
        ("which 5.18.103's through 5.18.108's code write too; none of 5.18.104 through 5.18.108 adds any of these kinds)",
         "which 5.18.103's through 5.18.109's code write too; none of 5.18.104 through 5.18.109 adds any of these kinds)"),
        # the uCRM catalogue (QC-G1)
        ("# of what is offered is a note: 5.18.108 changes nothing of the uCRM catalogue (lib/UcrmCatalogue.php and its screen\n"
         "# are 771a3c1's byte for byte, and neither reaches a file 5.18.108 changes), and QC-CA1 compares it after the copy.\n",
         "# of what is offered is a note: 5.18.109 changes nothing of the uCRM catalogue (lib/UcrmCatalogue.php and its screen\n"
         f"# are {b7}'s byte for byte, and neither reaches a file 5.18.109 changes), and QC-CA1 compares it after the copy.\n"),
        # QF-G1's one form (E#26 — C9: partSA leaves it here) and 090's line in vn_stage (089–092 carried)
        ("the one form 5.18.105 through 5.18.108 accept, root docs/74 §H.4.4)", "the one form 5.18.105 through 5.18.109 accept, root docs/74 §H.4.4)"),
        ("  # 5.18.105 through 5.18.108: 090 is 5.18.104's, in the live book's ledger", "  # 5.18.105 through 5.18.109: 090 is 5.18.104's, in the live book's ledger"),
        # the RB notes of the offers and P7: they continue under 3767406
        ("# 771a3c1 as Part O's switches say — an offer running goes on,", f"# {b7} as Part O's switches say — an offer running goes on,"),
        ("continue under 771a3c1 as its\n# switch (agent-cc) says.", f"continue under {b7} as its\n# switch (agent-cc) says."),
        ("carried: the baseline — 5.18.107 since 5.18.108 — carries P7 as the pin does: both trees must hold it",
         "carried: the baseline — 5.18.108 since 5.18.109 — carries P7 as the pin does: both trees must hold it"),
        ("(5.18.107, which this rollback puts back, reads both collections as its switch says)",
         "(5.18.108, which this rollback puts back, reads both collections as its switch says)"),
        # TN
        ("owners() where the code has it (5.18.100 through 5.18.108)", "owners() where the code has it (5.18.100 through 5.18.109)"),
        # QS: webhook.php is the same file in both releases (asserted above)
        ("never run), carried by 5.18.102 through 5.18.108 ─", "never run), carried by 5.18.102 through 5.18.109 ─"),
        ("# only in its log lines (LM), 5.18.106 and 5.18.107 not at all, and 5.18.108 only in whQuoteFees and the summary's\n"
         "# monthly figures behind quote_fees_enabled (root docs/77 §QF.5; asserted from Git) — never these lines: the pin's,\n"
         "# the installed one before the copy, after it and after a rollback all read 5.18.101's line.",
         _wrap("only in its log lines (LM), 5.18.106 and 5.18.107 not at all, 5.18.108 only in whQuoteFees and the summary's "
               "monthly figures behind quote_fees_enabled (root docs/77 §QF.5), and 5.18.109 not at all (asserted from Git; "
               "the summary's tax line, which webhook.php prints from QuoteTaxLine::TEXT, takes new words from "
               "lib/QuoteTaxLine.php, root docs/81 §R.6 RD17) — never these lines: the pin's, the installed one before the "
               "copy, after it and after a rollback all read 5.18.101's line.")),
        ("5.18.105 only in its log lines, 5.18.106 and 5.18.107 not at all, and 5.18.108 only in whQuoteFees and the summary's monthly figures behind quote_fees_enabled, never these lines",
         "5.18.105 only in its log lines, 5.18.106 and 5.18.107 not at all, 5.18.108 only in whQuoteFees and the summary's monthly figures behind quote_fees_enabled, and 5.18.109 not at all, never these lines"),
        ("— $EXPECTED_VERSION changes $QS_FILE only in whQuoteFees and the summary's monthly figures behind quote_fees_enabled (root docs/77 §QF.5), never the sign-off line or the gate line;",
         "— $EXPECTED_VERSION does not change $QS_FILE, and 5.18.108 changed it only in whQuoteFees and the summary's monthly figures behind quote_fees_enabled (root docs/77 §QF.5), never the sign-off line or the gate line; the summary's tax line takes its new words from lib/QuoteTaxLine.php (root docs/81 §R.6 RD17);"),
        # A22 and R23: public.php, changed by 5.18.107, kept by 5.18.108 and 5.18.109
        ("# not the repair page), and 5.18.107 changed it again (its tab tables — the AI Knowledge Base screen's own key — not\n"
         "# the repair page), which 5.18.108 keeps byte for byte; each must keep every\n",
         "# not the repair page), and 5.18.107 changed it again (its tab tables — the AI Knowledge Base screen's own key — not\n"
         "# the repair page), which 5.18.108 and 5.18.109 keep byte for byte; each must keep every\n"),
        ("(its tab tables — My quotes, the offers screen — not the repair page), and 5.18.107 changed it again (its tab tables — the AI Knowledge Base screen's own key — not the repair page), which 5.18.108 keeps byte for byte; each must leave all seven in place.",
         "(its tab tables — My quotes, the offers screen — not the repair page), and 5.18.107 changed it again (its tab tables — the AI Knowledge Base screen's own key — not the repair page), which 5.18.108 and 5.18.109 keep byte for byte; each must leave all seven in place."),
        # the put-back's sentence, PUTBACK_HAZARD's first half: 5.18.108's line split kept (C17); partR owns the rest
        ("# what that leaves, first — nothing to quote by hand: the uCRM catalogue's files are byte for byte the same in both\n"
         "# releases (lib/UcrmCatalogue.php and its screen), and 5.18.107 handles a web-direct application as 5.18.108\n# does.",
         "# what that leaves, first — nothing to quote by hand: the uCRM catalogue's files are byte for byte the same in both\n"
         "# releases (lib/UcrmCatalogue.php and its screen), and 5.18.108 handles a web-direct application as 5.18.109\n# does."),
        ("PUTBACK_HAZARD=\"The put-back below copies 5.18.107's files and counts nothing. It changes nothing of the uCRM catalogue "
         "(its files are the same in both releases; its settings and its switch stay as an admin left them) and nothing of the "
         "web-direct applications: 5.18.107 quotes each itself,",
         "PUTBACK_HAZARD=\"The put-back below copies 5.18.108's files and counts nothing. It changes nothing of the uCRM catalogue "
         "(its files are the same in both releases; its settings and its switch stay as an admin left them) and nothing of the "
         "web-direct applications: 5.18.108 quotes each itself,"),
        # LM's call site at stage A (RD18: 5.18.109 changes none of LM's files; LM-G1 reads $BASELINE_COMMIT's)
        ("  # LM-G1, LM-G2 — 5.18.105 (root docs/74 §H.4.5), carried (root docs/77 §QF.15.3 QD21): the masked lines in the pin,\n"
         "  # in 771a3c1 and as installed, the control on 994d660, from Git, counted as blocks; the on-chase precondition's two\n"
         "  # strings in the pin's evo_webhook.php. Refusals; --check runs them too.\n",
         "  # LM-G1, LM-G2 — 5.18.105 (root docs/74 §H.4.5), carried (root docs/81 §R.6 RD18): the masked lines in the pin,\n"
         f"  # in {b7} and as installed, the control on 994d660, from Git, counted as blocks; the on-chase precondition's two\n"
         "  # strings in the pin's evo_webhook.php. Refusals; --check runs them too.\n"),
        # V6, Q-CA5
        ("(and so does the rollback target, 5.18.107).", "(and so does the rollback target, 5.18.108)."),
        ("kept byte for byte by 5.18.104 through 5.18.106; 5.18.107 adds the KYC form's two-prices hint, which 5.18.108 keeps byte for byte)",
         "kept byte for byte by 5.18.104 through 5.18.106; 5.18.107 adds the KYC form's two-prices hint, which 5.18.108 and 5.18.109 keep byte for byte)"),
        # BA1 (twice) and ECO Bank's surface — 5.18.109 adds 093, which writes no bank table
        ("and 5.18.104's three (089–091) write none of its tables; 5.18.105 and 5.18.106 add none, 5.18.107's one, 092 (wa_no_ai), writes none of them, and 5.18.108 adds none.",
         f"and 5.18.104's three (089–091) write none of its tables; 5.18.105 and 5.18.106 add none, 5.18.107's one, 092 (wa_no_ai), writes none of them, 5.18.108 adds none, and 5.18.109's one, {mig_num} ({mig_label}), writes none of them."),
        ("# tables, 5.18.105 and 5.18.106 add none, 5.18.107's 092 writes none of them, and 5.18.108 adds none: applied before this run (BR2),",
         f"# tables, 5.18.105 and 5.18.106 add none, 5.18.107's 092 writes none of them, 5.18.108 adds none, and 5.18.109's {mig_num} writes none of them: applied before this run (BR2),"),
        ("# (check_088). Then ECO Bank's surface, as installed — unchanged by 5.18.108 (Q-G1, Q-CA1), which changes\n",
         "# (check_088). Then ECO Bank's surface, as installed — unchanged by 5.18.109 (Q-G1, Q-CA1), which changes\n"),
        # RB: the quoting code in place — 5.18.109 changes tools/set_config.php, not where it reaches uCRM
        ("# 5.18.99's quoting code is in place: the rollback target has it. 5.18.108 changes one of its files, not where it\n"
         "# reaches uCRM — tools/set_config.php (Part QF's two switches, three settings and their refusals, and two settings'\n"
         "# help texts), among the 41 it changes and 5.18.107's again by Q-G1's set (above) — and none of the rest:\n",
         _wrap("5.18.99's quoting code is in place: the rollback target has it. 5.18.109 changes one of its files, not where it "
               "reaches uCRM — tools/set_config.php (Parts E, V and U's switches, Part E's "
               f"{WORDS[len(e_settings)]} settings, O15's ai_plan_exclude_ids and their refusals, and the help texts of "
               f"{WORDS[len(helped)]} existing keys with a warning on one of them), among the {n_c} it changes and 5.18.108's "
               "again by Q-G1's set (above) — and none of the rest:") + "\n"),
        # four comments that named 5.18.107 as live
        ("  # the installed baseline's (5.18.107 here), the found state (G3: CIH_KF_I)", "  # the installed baseline's (5.18.108 here), the found state (G3: CIH_KF_I)"),
        ("    # a file of the baseline (5.18.107 here), as text, from Git", "    # a file of the baseline (5.18.108 here), as text, from Git"),
        ("before the deploy, while the release before this one is live (5.18.107 here) — Q-G1",
         "before the deploy, while the release before this one is live (5.18.108 here) — Q-G1"),
        ("read as A22 read the pin's (refusal): the live release\n# (5.18.107 here) carries them,",
         "read as A22 read the pin's (refusal): the live release\n# (5.18.108 here) carries them,"),
    ]
    for old, new in E:
        lo = max(len(l) for l in old.split("\n"))
        if lo <= 120 and any(len(l) > 120 for l in new.split("\n")):
            raise SystemExit(f"PART T: an edit makes a line longer than 120 characters: {new[:60]!r}")
        doc.sub(old, new, 1, why="carried text: " + old.strip()[:50])

    # ── the voice notes' RB note: the voice notes' switches (5.18.104's Part V), never 5.18.109's win-back ──
    doc.sub("# vn_rb_after — VN-RB5 (a note), after the put-back (RB): 090's three tables and its _schema_checks row stay, and continue\n"
            "# under 771a3c1 as Part V's switches say. Read on a copy. 5.18.105 retired VN-RB1–VN-RB4 (they read 5.18.104's off-all,\n"
            "# which no longer runs) and VN-RB6's instruction to rotate the OpenAI key: the voice steps keep running (root docs/74\n"
            "# §H.5.2).\n",
            _wrap(f"vn_rb_after — VN-RB5 (a note), after the put-back (RB): 090's three tables and its _schema_checks row stay, and "
                  f"continue under {b7} as the voice notes' switches (5.18.104's Part V, not 5.18.109's win-back) say. Read on a "
                  "copy. 5.18.105 retired VN-RB1–VN-RB4 (they read 5.18.104's off-all, which no longer runs) and VN-RB6's "
                  "instruction to rotate the OpenAI key: the voice steps keep running (root docs/74 §H.5.2).") + "\n",
            why="VN-RB5's comment: 3767406, and which Part V")

    # ── PERSONA (RD16): its comment, FW_PROMPT and its sha256, PERSONA_PHP, persona_state, CHK's archive, the calls ──
    persona_c = _wrap(
        "The assistant's prompt, built by two releases' brains on this server's own configuration and compared (A10, R16, "
        "RB): twelve conversations with no salesperson's number — the three numbers, a known and an unknown customer, the "
        "website chat, e-mail, and every kind of owner that is not one — and the control, an owner named on WhatsApp. The "
        "pin's prompts (A10) and the installed ones (R16) must equal the baseline's on all twelve AND on the control once "
        "Part FW's two declared Uganda wordings (FW_PROMPT, below) are put into the baseline's: each must occur exactly once "
        "in the two sales conversations (sales, sales_identified) and nowhere else — no other case, not the control — before "
        "it is put in, else ?repl:<case>:<n> and NO-GO, a zero count included (root docs/81 §R.6 RD16: how PHP 8.1 reads "
        "the gate that selects them is unverified); after a rollback (RB) both roots are 5.18.108's and nothing is put in. "
        "The baseline's own control must differ from its support conversation (base-ignores=no) — which shows the "
        "comparison sees a one-field difference. Both signatures are MEASURED on the release commit by the rehearsal, from "
        "5.18.108 live as it is (root docs/81 §R.6 RD16, RD25; QD23's rule, carried: on PHP 8.1 where it can run, else 8.3 "
        "with the reason recorded; production runs 8.1.34): the derivation writes no committed script until both are. "
        "5.18.109 changes lib/DishNetAiBrain.php and lib/BrainContext.php again, but nothing else these prompts build: a "
        "customer's standing (Part U) only when the context carries customer.standing, the full layout's figure lists "
        "only under fullLayout, read only where turn.quotation_offer is set, F-AC1's ACCOUNT block (a balance's sign "
        "read through BalanceSign, and a balance not read said to be not available) only when the context carries an "
        "account entry, and the two wordings only in channelRules('sales'), where the configuration selects Uganda — "
        "PERSONA_PHP passes \"products\" => [] and sets no turn, no quotation, no account entry (its account "
        "conversation sets the channel alone) and no rule 8, and its customers carry no standing; so A10 and R16 do not "
        "check F-AC1's change (root docs/76 §T.14, DF-1; root docs/80 §FW.3.6; root docs/82 §AC.16).")
    doc.lines_between("# The assistant's prompt, built by two releases' brains on this server's own configuration and compared",
                      "# §T.14, DF-1; root docs/77 §QF.15.3 QD23).", persona_c, why="PERSONA's comment (RD16)")
    rb_sig = f'PERSONA_RB_SIGNATURE="{PERSONA["PERSONA_RB_SIGNATURE"]}"\n'
    fw_lines = (_wrap("Part FW's two declared prompt wordings (root docs/81 §R.6 RD16): the pin's own file, staged with the pin's "
                      "code below (CHK); A10 and R16 put them into the baseline's prompts, and PERSONA_PHP loads the file only "
                      "at this sha256, read off Git by the derivation.") + "\n"
                + f'FW_PROMPT="{FW_PROMPT}"; FW_PROMPT_SHA="{fw_sha}"\n')
    doc.insert_after(rb_sig, fw_lines, 1, why="FW_PROMPT and its sha256 (RD16)")
    doc.sub('[$code, $inst, $pdd, $salt, $other] = array_slice($argv, 1, 5);\n',
            '[$code, $inst, $pdd, $salt, $other, $fix, $fixSha] = array_pad(array_slice($argv, 1, 7), 7, "");\n',
            why="PERSONA_PHP's arguments: the fixture and its sha256 (RD16)")
    doc.sub('    $h = [];\n    foreach ($cases as $k => $x) $h[$k] = substr(hash_hmac("sha256", $brain->promptPreview($x), $salt), 0, 32);\n',
            PP_HASH_NEW, why="PERSONA_PHP: the two replacements, counted, then put in (RD16)")
    doc.sub(PS_OLD, PS_NEW, why="persona_state: the fixture to the baseline's run; ?repl said as it is (RD16)")
    doc.sub('&& git -C "$REPO" archive "$EXPECTED_PLUGIN_COMMIT" "${CHK_PARTS_A[@]}" "$PLUGIN/$AP_TEST" "$PLUGIN/$LEGAL_TEST" | tar',
            '&& git -C "$REPO" archive "$EXPECTED_PLUGIN_COMMIT" "${CHK_PARTS_A[@]}" "$PLUGIN/$AP_TEST" "$PLUGIN/$LEGAL_TEST" "$PLUGIN/$FW_PROMPT" | tar',
            why="the pin's code staged with FW_PROMPT (RD16)")
    doc.insert_after("# cron_*.php inside each commit — never the shell against this checkout's working tree, whose files may differ.\n",
                     _wrap("5.18.109 (root docs/81 §R.6 RD16): and — the pin's alone — FW_PROMPT, Part FW's two declared "
                           "prompt wordings, which A10 and R16 put into the baseline's prompts before they compare them "
                           "(persona_state).") + "\n", 1, why="CHK's comment: FW_PROMPT")
    doc.sub("# A10 — D3, the assistant's prompt (refusal 10). 5.18.96 does not change the brain: on this server's own configuration the\n"
            "# pin's must build exactly the prompt the live release's builds for every conversation — the twelve of PERSONA_SIGNATURE\n"
            "# and the control, an owner named — while the live one's control differs from its support conversation: that shows the\n"
            "# comparison sees a one-field difference. Hashes under this run's key, compared, never printed; nothing is sent to a model.\n",
            _wrap("A10 — D3, the assistant's prompt (refusal 10): on this server's own configuration the pin's brain must build "
                  "exactly the prompt the live release's builds with Part FW's two declared Uganda wordings put in (FW_PROMPT, "
                  "the pin's own file; each found exactly once in each of the two sales conversations and nowhere else, else "
                  "?repl:<case>:<n> and NO-GO, a zero count included — root docs/81 §R.6 RD16) for every conversation — the "
                  "twelve of PERSONA_SIGNATURE and the control, an owner named — while the live one's control differs from its "
                  "support conversation: that shows the comparison sees a one-field difference. Hashes under this run's key, "
                  "compared, never printed; nothing is sent to a model.") + "\n", why="A10's comment (RD16)")
    doc.sub('  PS_A="$(persona_state "$BASE_ROOT" "$PIN_ROOT")"\n', '  PS_A="$(persona_state "$BASE_ROOT" "$PIN_ROOT" "$PIN_ROOT/$FW_PROMPT")"\n',
            why="A10: the baseline's prompts with FW's two wordings (RD16)")
    doc.sub("the pin's assistant prompt is not $BASELINE_VERSION's, or the comparison could not be made ($PS_A;",
            "the pin's assistant prompt is not $BASELINE_VERSION's with Part FW's two declared Uganda wordings put in, or the comparison could not be made ($PS_A;",
            why="A10's refusal (RD16)")
    doc.sub("ok \"A10 D3 the pin's assistant builds exactly $BASELINE_VERSION's prompt on this server's own configuration for all twelve conversations",
            "ok \"A10 D3 the pin's assistant builds exactly $BASELINE_VERSION's prompt with Part FW's two declared Uganda wordings put in — each found once in each of the two sales conversations and nowhere else (root docs/81 §R.6 RD16) — on this server's own configuration for all twelve conversations",
            why="A10's ok line (RD16)")
    doc.sub("# R16 — D3, the assistant's prompt as installed: on this server's own configuration the installed brain builds exactly\n"
            "# the baseline's prompt ($BASE_ROOT's, run beside it — 5.18.107's here; lib/DishNetAiBrain.php and lib/BrainContext.php\n"
            "# change in 5.18.104 only for a voice-note turn, in 5.18.107 only for rule 8 and a quotation's turn, and in 5.18.108\n"
            "# only for the fees in a turn's data and the full layout's quotation sentence — none of which the twelve carry: DF-1,\n"
            "# above) for all twelve conversations and for the control, an owner named, which differs from a department's.\n",
            _wrap("R16 — D3, the assistant's prompt as installed: on this server's own configuration the installed brain builds "
                  "exactly the baseline's prompt ($BASE_ROOT's, run beside it — 5.18.108's here — with Part FW's two declared "
                  "Uganda wordings put in first, each found exactly once in each of the two sales conversations and nowhere "
                  "else: root docs/81 §R.6 RD16) for all twelve conversations and for the control, an owner named, which "
                  "differs from a department's. lib/DishNetAiBrain.php and lib/BrainContext.php change in 5.18.104 only for a "
                  "voice-note turn, in 5.18.107 only for rule 8 and a quotation's turn, in 5.18.108 only for the fees in a "
                  "turn's data and the full layout's quotation sentence, and in 5.18.109 only for Part U's standing (none of "
                  "the twelve carries one), the full layout's figure lists, F-AC1's ACCOUNT block (a balance's sign "
                  "read through BalanceSign, and a balance not read said to be not available; none of the twelve carries "
                  "an account entry, so A10 and R16 do not check it) and those two wordings (DF-1, above).") + "\n",
            why="R16's comment (RD16)")
    doc.sub('then PS_R="$(persona_state "$BASE_ROOT" "$IN_CONTAINER")"; else PS_R="?nocode"; fi',
            'then PS_R="$(persona_state "$BASE_ROOT" "$IN_CONTAINER" "$PIN_ROOT/$FW_PROMPT")"; else PS_R="?nocode"; fi',
            why="R16: the baseline's prompts with FW's two wordings (RD16)")
    doc.sub("ok \"R16 D3 the installed assistant builds exactly $BASELINE_VERSION's prompt on this server's own configuration",
            "ok \"R16 D3 the installed assistant builds exactly $BASELINE_VERSION's prompt with Part FW's two declared Uganda wordings put in — each found once in each of the two sales conversations and nowhere else (root docs/81 §R.6 RD16) — on this server's own configuration",
            why="R16's ok line (RD16)")
    doc.sub("bad \"R16 the installed assistant's prompt is not $BASELINE_VERSION's, or the comparison could not be made: $PS_R",
            "bad \"R16 the installed assistant's prompt is not $BASELINE_VERSION's with Part FW's two declared Uganda wordings put in, or the comparison could not be made: $PS_R",
            why="R16's failure line (RD16)")
    doc.sub("# The assistant's prompt is 5.18.90's, as it was: 5.18.91 never changed the brain.\n",
            _wrap("The assistant's prompt is $BASELINE_VERSION's again (root docs/81 §R.6 RD16): RB puts no wording in — after "
                  "the put-back both roots are 5.18.108's, $BASE_ROOT from Git and the installed plugin.") + "\n",
            why="RB's comment (RD16)")

    # ── T2, RD17: AC_L1_SUMS (3767406's, the pin's too) and AC-CA2's reason — QD22's text goes ──
    doc.sub(sums_line + "\n",
            sums_line.replace("root docs/77 §QF.15.3 QD22)", "root docs/77 §QF.15.3 QD22; 5.18.109 changes none of the four, root docs/81 §R.6 RD17)", 1) + "\n",
            why="AC_L1_SUMS: 5.18.109 changes none of the four (RD17)")
    doc.sub("  # 5.18.108 (root docs/77 §QF.15.3 QD22): for the first time since 5.18.104 the two webhook.php files differ, and\n"
            "  # cases 5 and 6 must still read same: the drive loads only whLog and whQuotationEmail, byte for byte in both, under\n"
            "  # the harness's own configuration (no Part QF switch); every 5.18.108 hunk is whQuoteFees' definition or behind\n"
            "  # FeeProducts::on. The derivation asserts both from Git.\n",
            _wrap("5.18.109 (root docs/81 §R.6 RD17): webhook.php is the same file in both releases again, so cases 5 and 6 "
                  "compare the same whLog and whQuotationEmail under the harness's own configuration (no Part QF switch, none "
                  "of 5.18.109's keys). QuoteTaxLine::TEXT changes, and neither case prints it: those two functions name no tax "
                  "line and the drive loads nothing else of webhook.php; QuotationService prints it only in "
                  "buildProformaMessage, which createCrmQuote never reaches; PluginQuotePdf only where uCRM serves no PDF, and "
                  "the drive's fake uCRM always serves one, AC-CA2's spec setting none; FollowUpPolicy only reads it, to "
                  "strip. The derivation asserts each from Git at both commits; the rehearsal's reading of same is the "
                  "execution proof.", "  # ") + "\n",
            why="AC-CA2's reason (RD17)")

    # ── BASE_DIFFERS, BR1 and Q-G1: 5.18.108 (3767406) is live; the files 5.18.109 adds (N_ADDED), 093 among them ──
    two, nt_w = WORDS[len(libs)], len(tests)
    # "alone" below, for the added top-level tests: partA's glob_reach found tests/run.sh's glob and no other wildcard
    if ctx.get("top_test_reach") != {f: [partA.RUN_SH_GLOB[0]] for f in t_top} or partA.RUN_SH_GLOB[0] != "tests/run.sh":
        raise SystemExit(f"PART T: partA does not hand over tests/run.sh's glob as the one wildcard reaching "
                         f"{', '.join(t_top)} — BASE_DIFFERS' comment says it alone does")
    doc.lines_between(
        "# Since 5.18.91: with the container's record on the rollback target (5.18.107 here), every file this release changes",
        "# an earlier rollback left.",
        _wrap("Since 5.18.91: with the container's record on the rollback target (5.18.108 here), every file this release "
              "changes that the target has must be the target's byte for byte. A copy that stopped part-way may have replaced "
              "some of them, manifest.json or not; the deploy and the rollback each refuse then, and print the put-back (the "
              "tenth and eleventh reviews). Files the release adds are not asked about: a rollback leaves them on disk, and no "
              f"5.18.108 file names any of them (EXPECTED_ADDED: 5.18.109's {n_a} — {nt_w} test files, the {len(t_qf)} under "
              f"tests/quote_followup/ reached by {b7}'s test runner's globs alone, its {WORDS[len(t_fx)]} fixtures by no "
              f"file and {', '.join(t_top)} by {b7}'s tests/run.sh glob (test_*.php) alone; {two} lib classes nothing in {b7} "
              f"requires; and {mig_num}, which {b7}'s runner reaches by its glob "
              "alone; QC-RB1 shows it after a rollback) — and BR1 counts the ones an earlier rollback left."),
        why="BASE_DIFFERS' comment")
    doc.lines_between(
        "# BR1 — since 5.18.97 (SPEC §2.10b R1): the installed plugin is live 5.18.107 — every file 771a3c1 tracks under the",
        "# 5.18.107's first boots, are in the ledger and are not run again.",
        _wrap(f"BR1 — since 5.18.97 (SPEC §2.10b R1): the installed plugin is live 5.18.108 — every file {b7} tracks under the "
              "plugin, data/ aside, byte for byte (sha256 on the host, from git archive into this run's folder, removed at "
              "once), not only the files this release changes (the record and the manifest say 5.18.108 above; BASE_DIFFERS "
              "read this release's own). Files on disk beyond them are not asked about: deploy-hybrid.sh never deletes, so an "
              f"earlier 5.18.109 and its rollback leave the {n_a} files it adds behind — {nt_w} test files, {two} lib classes "
              f"and {mig_num} — counted and said (BR1_LEFT, over EXPECTED_ADDED); no 5.18.108 file names them (QC-RB1), "
              f"nothing in {b7} requires the {two} classes, and the copy replaces them. 5.18.109 adds one migration, "
              f"{mig_num}: after an earlier 5.18.109 and its rollback it is in the ledger already — applied at that "
              f"release's first boot, or by {b7}'s own runner at its next boot, which reads migrations/ by its glob — and "
              "MG-G1 reads it whole: a redeploy after a rollback (root docs/81 §R.6 RD5, RD27). 089–092, applied at "
              "5.18.104's and 5.18.107's first boots, are in the ledger and are not run again."),
        why="BR1's comment")
    doc.lines_between(
        "# Q-G1 — 5.18.99 (SPEC-quote-company §6; 5.18.98's G1, carried): the live plugin is 5.18.107 — the container's record",
        "# left. Run before a deploy and before the move-list.",
        _wrap("Q-G1 — 5.18.99 (SPEC-quote-company §6; 5.18.98's G1, carried): the live plugin is 5.18.108 — the container's "
              f"record and the manifest say so above, and (a deploy) BR1 has read every file {b7} tracks — and, by the sha256 "
              f"THIS SCRIPT pins for each (not only Git's), every file 5.18.109 changes ({n_c}: lib/DishNetAiBrain.php, "
              "lib/QuoteTaxLine.php, lib/PublicPriceFeed.php, tools/set_config.php and workers/AiReplyWorker.php among them) "
              "is 5.18.108's as installed (PREV_CHANGED_SHA256S), and every file 5.18.108 has that 5.18.109 must not touch "
              f"({n_k}, PREV_KEPT_SHA256S): ECO Bank's module, its link on the CEO page (BK3 reads the one in navigation.php, "
              "which 5.18.109 leaves byte for byte), the More menu, the styles, the Cashbook's list split, the cash-in-hand "
              "tool, the files the quoting code reads and 5.18.99's quoting files that 5.18.109 keeps (TenantProfile; "
              "QuoteOrganization, QuotePdfSource and UcrmLeadSync — lib/QuoteTaxLine.php is among the changed), 5.18.100's "
              "owner rule and the three files it reads, 5.18.102's own (lib/UcrmQuoteLinks.php among them — "
              "lib/PublicPriceFeed.php is among the changed), 5.18.103's own (lib/UcrmCatalogue.php and its screen, "
              "prices.php and shop.php among them) and the files the follow-up's code reads (lib/StaffJobsGate.php and "
              "lib/MigrationRunner.php among them; of 5.18.104's ladder trio, lib/SalesFollowupChecks.php and the ladder are "
              "held by sha256 and its tool, tools/sales_followup.php, is among the changed), unchanged. The "
              f"{n_a} files 5.18.109 adds ({nt_w} test files, {two} lib classes and {mig_num}) are not asked about here: "
              "BR1 counts any an earlier rollback left. Run before a deploy and before the move-list."),
        why="Q-G1's comment")

    # ── MODE_NOTE's web-direct sentence (partR's text), re-verified from Git above; the Inbox note; the import range ──
    doc.sub("A web-direct application is handled by $BASELINE_VERSION exactly as $EXPECTED_VERSION handles it, so the rollback adds none",
            "A web-direct application is handled by $BASELINE_VERSION exactly as $EXPECTED_VERSION handles it — retried and "
            f"quoted by the same KycService, KycCrmSync and UcrmQuoteLines, whose {WORDS[len(WEB_DIRECT_CALLS)]} calls into a "
            "class $EXPECTED_VERSION changes answer alike — so the rollback adds none",
            why="MODE_NOTE's web-direct sentence, re-verified (partR's open question)")
    doc.sub("$EXPECTED_VERSION changes no Inbox file, nor how the Inbox routes or refuses a reply (lib/InboxReplyRoute.php is kept byte for byte)",
            f"$EXPECTED_VERSION changes {WORDS[len(IB_FILES)]} Inbox files, and in them only the balance, which now says "
            "which way round uCRM holds it (F-AC1, root docs/82 §AC.16): the Inbox tab's chat header (tabs/engage/wa_inbox.php), "
            "the staff support app's CRM bar and customer-360 sheet (pwa/support.html), and the Inbox API that feeds both "
            "(includes/api/api_whatsapp.php: wa_crm_client_info and wa_customer_360). It changes neither how the Inbox routes "
            "a reply nor how it refuses one: lib/InboxReplyRoute.php is kept byte for byte, and the Inbox API's "
            f"{sends_w} sends and their refusals stay as they were",
            why="the Inbox note: F-AC1's balance in the Inbox's three files, and nothing of how it routes or refuses")
    doc.sub("$BASELINE_VERSION's one Inbox change, on Uganda only — a voice note's machine transcript shown to staff once voice notes are switched on — stays as its switch says",
            "5.18.104's Inbox change, on Uganda only — a voice note's machine transcript shown to staff once voice notes are switched on — stays as its switch says, and 5.18.107's, the Inbox button that turns the assistant off for one number, stays as it is",
            why="the Inbox note: 5.18.104's and 5.18.107's changes, named")
    doc.sub(f"tools/import-from-ucrm.php:{hw0}", f"tools/import-from-ucrm.php:{hw1}", why="the import tool's hardware lines, read off the pin")

    # ── the result: no carried text in the body still names the old releases where the new ones are meant ──
    t = doc.t
    i1 = t.index("\nset -uo pipefail\n")
    j1 = t.index("# Every command printed here stands alone on its line")
    if t[:i1] != head0 or t[j1:] != tail0:
        raise SystemExit("PART T: an edit reached the header or the summary — they are partH's")
    body = t[i1:j1]
    for s in GONE:
        if s in body:
            raise SystemExit(f"PART T: the body still says {s!r}")
    old_lines = set(t0.split("\n"))
    wrote = [l for l in body.split("\n") if l not in old_lines]
    for s in STALE:
        hit = [l for l in wrote if s in l]
        if hit:
            raise SystemExit(f"PART T: a line this part wrote still names {s!r}: {hit[0].strip()[:80]!r}")
    for s in (f"5.18.109's one, {mig_num} ({mig_label}), is not a bank table either", "root docs/81 §R.6 RD16",
              "which 5.18.108 and 5.18.109 keep byte for byte; each must keep every",
              f"# BR1 — since 5.18.97 (SPEC §2.10b R1): the installed plugin is live 5.18.108 — every file {b7} tracks under the",
              "# Q-G1 — 5.18.99 (SPEC-quote-company §6; 5.18.98's G1, carried): the live plugin is 5.18.108 — the container's",
              "comes back on only by yours (root docs/77 §QF.15.3 QD14)", "5.18.106's claim-switch refusals retired (root docs/76 §T.4, TD1)",
              "$EXPECTED_VERSION does not change $QS_FILE, and 5.18.108 changed it only in whQuoteFees",
              "VN-CA4 judges what the deploy wrote in the deploy run", "MG-G1 reads it whole: a redeploy after a rollback",
              "webhook.php:" + sha_at(repo, pin, f"{plugin}/webhook.php"), "5.18.109 changes none of the four, root docs/81 §R.6 RD17",
              "\"$PIN_ROOT/$FW_PROMPT\")\"", f'FW_PROMPT_SHA="{fw_sha}"', '"?repl:"*) printf', "echo \"?repl:\", $k, \":\", $n; exit;",
              "but master has not completed a run of the retry job in a cycle begun two minutes or more after the copy",
              "retried and quoted by the same KycService, KycCrmSync and UcrmQuoteLines", f"tools/import-from-ucrm.php:{hw1}"):
        doc.must(s, why="partT's result")
    for s in ('persona_state "$BASE_ROOT" "$IN_CONTAINER")"', 'persona_state "$BASE_ROOT" "$PIN_ROOT" "$PIN_ROOT/$FW_PROMPT")"',
              'persona_state "$BASE_ROOT" "$IN_CONTAINER" "$PIN_ROOT/$FW_PROMPT")"', '"$MAP_SALT" "" "${3:-}" "$FW_PROMPT_SHA"',
              '"$PLUGIN/$LEGAL_TEST" "$PLUGIN/$FW_PROMPT" | tar'):
        doc.must(s, 1, why="RD16: RB alone puts no wording in; A10 and R16 pass the staged fixture to the baseline's run")
    pp = _heredoc(doc, "PERSONA_PHP", "PHP")
    if pp.count('in_array($k, ["sales", "sales_identified"], true) ? 1 : 0') != 1 or "standing" in pp or \
            pp.count('"products" => []') != 2 or any(s in pp for s in ("setTopicRule", "'quotation'", "'turn'", "'fees'")):
        raise SystemExit("PART T: PERSONA_PHP's replacement does not count the two sales conversations as RD16 says")
    if pp.count('"account"') != 2 or "'account'" in pp or pp.count('"account" => ["channel" => "account"] + $support') != 1:
        raise SystemExit("PART T: the script's PERSONA_PHP carries an account entry — PERSONA's and R16's comments say it sets none")
    # nothing of the catalogue named, and no new number of four or more digits (Z23), in what this part wrote
    cat = json.loads(show(pin, "assets/shop/catalogue.json")).get("items", [])
    names = {str(s).strip() for it in cat if isinstance(it, dict) for s in [it.get("name", "")] + list(it.get("match") or [])}
    for s in sorted(n for n in names if n):
        if t.count(s) > t0.count(s):
            raise SystemExit(f"PART T: this part wrote a catalogue name into the script ({len(s)} characters)")
    if sorted(set(NUM.findall(t)) - set(NUM.findall(t0))):
        raise SystemExit("PART T: this part wrote a new number of four or more digits")
    ctx["t109"] = {
        "fw_prompt": FW_PROMPT, "fw_prompt_sha": fw_sha, "persona_state": st, "persona": dict(PERSONA),
        "d9": "5.18.109 changes neither includes/post/post_kyc.php nor webhook.php nor lib/DeliveryPdfService.php (Git, partT)",
        "z17": [f"# BR1 — since 5.18.97 (SPEC §2.10b R1): the installed plugin is live 5.18.108 — every file {b7} tracks",
                "# Q-G1 — 5.18.99 (SPEC-quote-company §6; 5.18.98's G1, carried): the live plugin is 5.18.108 —"],
        "helped": helped, "hw_range": hw1, "web_direct_calls": sorted(WEB_DIRECT_CALLS),
    }


PP_HASH_NEW = r'''    // 5.18.109 (root docs/81 §R.6 RD16): FIX given, in the baseline's run only (A10, R16) — Part FW's two declared
    // replacements, the pin's file, loaded only at its pinned sha256; each must occur exactly once in the two sales
    // conversations and nowhere else before it is put in, else ?repl:<case>:<n>, a zero count included
    $fw = null;
    if ($other === "" && $fix !== "") {
        if (!is_file($fix) || hash_file("sha256", $fix) !== $fixSha) { echo "?repl:fixture"; exit; }
        require_once $fix;
        $fw = defined("FW_PROMPT_REPLACEMENTS") ? FW_PROMPT_REPLACEMENTS : null;
        if (!is_array($fw) || count($fw) !== 2) { echo "?repl:fixture"; exit; }
    }
    $h = [];
    foreach ($cases as $k => $x) {
        $p = $brain->promptPreview($x);
        foreach ($fw ?? [] as [$was, $now]) {
            $n = substr_count($p, (string)$was);
            if ($n !== (in_array($k, ["sales", "sales_identified"], true) ? 1 : 0)) { echo "?repl:", $k, ":", $n; exit; }
            $p = str_replace((string)$was, (string)$now, $p);
        }
        $h[$k] = substr(hash_hmac("sha256", $p, $salt), 0, 32);
    }
'''
PS_OLD = r'''persona_state() {   # persona_state BASE_ROOT OTHER_ROOT — the comparison (PERSONA_SIGNATURE's form)
  [ -n "$DB_OWNER" ] || { echo "?noowner"; return; }
  local a
  a="$(docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$1" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "" 2>/dev/null </dev/null)"
  case "$a" in "{"*) ;; *) printf '?base:%s' "$(printf '%s' "$a" | head -c 60)"; return ;; esac
  docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$2" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "$a" 2>/dev/null </dev/null || echo "?"
}
'''
PS_NEW = r'''# 5.18.109 (root docs/81 §R.6 RD16): with FIXTURE (A10, R16), the baseline's run puts Part FW's two declared
# replacements into its prompts first, and an answer of RD16's form, ?repl:<case>:<n> (or ?repl:fixture: the file
# absent, or not at FW_PROMPT_SHA), is said as it is; without it (RB) nothing is put in.
persona_state() {   # persona_state BASE_ROOT OTHER_ROOT [FIXTURE] — the comparison (PERSONA_SIGNATURE's form)
  [ -n "$DB_OWNER" ] || { echo "?noowner"; return; }
  local a
  a="$(docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$1" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "" "${3:-}" "$FW_PROMPT_SHA" 2>/dev/null </dev/null)"
  case "$a" in "{"*) ;; "?repl:"*) printf '%s' "$a" | head -c 60; return ;; *) printf '?base:%s' "$(printf '%s' "$a" | head -c 60)"; return ;; esac
  docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$2" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "$a" "" "" 2>/dev/null </dev/null || echo "?"
}
'''
