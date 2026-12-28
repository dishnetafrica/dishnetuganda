# Part H — what the operator reads, for 5.18.109 (root docs/81 §R.6.3 RD22, RD23; §R.6.5 RD27, RD32, RD33, RD35, RD37,
# RD38, RD39, RVC-14, RVC-16, RVS-11–RVS-13, RVS-15): the header, the options, the summary and the owner's steps.
# Re-pointed from wip/derive-5.18.108/partH.py, whose edits are spent (they turned 5.18.107's words into 5.18.108's);
# its structure and its Git assertions are reused, re-pointed (wip/derive-5.18.109/MAP.md's partH section, as CRITIC.md
# §1, §2 C14–C16, §3 and §4 item 8 correct it; HANDOFF.md "For partH"). Every anchor is the text of
# scripts/deploy-5.18.108.sh as committed (309111b, "S108") or an earlier part's; partT, drafted beside this part, edits
# the body only, and no anchor here is one of its lines.
#   H1  the title and 5.18.109's paragraph (RD23): Part FW and O15 from the copy, Parts E, V and U built and off, Part
#       QF's pair off, one migration (093); no H, S, N, L or XT text, no plan operation, no wording restore
#   H2  the cash sheet's QC-RB2; the ids the log carries (SA-G1's, O15's); uCRM read with GETs only
#   H3  5.18.109'S OWN CHECKS — 093's first apply revived (RD5, RD27, RD35), NS, EVU, FW-G1, WB-N1, FW-N1, SA, after the
#       copy, the rollback (RB109) — and 5.18.105's paragraph, carried: S108:179 (the lk key file) is partA's and is not
#       touched (C14), so the paragraph is rewritten on either side of it
#   H4  QC-RB1 over the files 5.18.109 adds, with RVC-14's sentence: 093 reached by 3767406's runner glob, "and applied
#       by it if absent at a rollback"; QC-RB2
#   H5  the carried paragraphs' live release, base and counts (QL, the catalogue's rollback, QS, TN, Q, 5.18.98, ECO
#       Bank, the tests, P0)
#   H6  the switches paragraph, the commit, the live release
#   H7  the operator's rules — before the deploy, the deploy, --after-only, the owner's steps (O-4) and the rollback —
#       with the two folder literals partA left for this part (ctx parth_folder_lines, S108:574 and :592; C15)
#   H8  the options; H9 what it never does and what it writes; H10 the stages
#   H11 the summary: the names, what changed, what did not, the migrations, the cash sheet, check it, the screens, your
#       steps, a step behaves, deploy again — F-AC1 named in what changed, what did not and the screens, as in the
#       header (FAC1_*, each claim read off Git first; the review of cut 2)
#   H12 the verdicts (RD35): the checks line counts MG093_FAIL; two leads, NA-CA1's probe-1 throw (QD7, carried) and
#       093's (RD6), which never says the assistant stops; PASSED, PASSED — 093 NOT WHOLE (closing in RD35's words, the
#       owner's steps printed), NOT YET and FAILED, whose 093 case has a branch of its own, never the last one
#   H13 the owner's steps (RD22, O-4), replacing S108's §QF.16 block whole and ending before S108:16385, which stays
#       byte for byte (C16): the same day Part FW's wording keyed by class through partR's rb_qw (RD32), the Knowledge
#       Base's first part (RD37), O15's ids (RD38) and the checks; next H0 and H0b (RVS-13); then Part QF's switch-on,
#       only where FW-G1 (b)–(d) read the withheld product kept off the forms (RVS-12), with the Knowledge Base's second
#       part; last H0c (RD33) — first where WB-N1 read win-back sending, and then also in the deploy run's own summary
#       right after a PASSED deploy (RVC-16). Each display variable partDV left for this part is printed once, alone,
#       inside echo's double quotes, with text after it, and each but FW_WORDING_CMD after `if owner_cmds; then`.
# Every fact a new text states is read off Git first — at 3767406, at the pin, or (the root scripts and the design the
# steps name) at the development checkout's HEAD. No text here names a product or a plan, or carries an amount (the
# header's log rule; Z23): the fee is "the kit's one-time fee", the withheld product "the support product Part FW
# withholds". _check holds the result checks, so that weakened copies of this part's texts can be put to it (LAST keeps
# the text before this part, this part's own words and the catalogue's names for that).
import json, re, textwrap
from d109lib import git, sha_at, delta

CONT = "#            "
DESIGN = "docs/81-uganda-price-hi-same-day-leads-5-18-109-design.md"
FWDOC = "docs/80-uganda-fee-wording-5-18-109-design.md"
LIB_ADDED = ["lib/BalanceSign.php", "lib/CustomerStanding.php", "lib/ExistingCustomer.php"]   # cut 2: F-AC1's BalanceSign
MIG_ADDED = ["migrations/093_price_hi_lead_ask.sql"]
SECTIONS = ["EX_existing", "FW_withhold", "PH_price_hi", "US_standing", "VB_winback", "ZB_boundary"]
SECTIONS_108 = ["QB_build", "QG_prompt", "QT_followup", "QV_web", "QY_yes", "YB_boundary"]
QF = ["connection_quote_full_enabled", "quote_fees_enabled"]
EVU = ["existing_customer_enabled", "winback_ended_enabled", "customer_standing_enabled"]
SW8 = QF + ["quoted_no_prices_enabled", "connection_quote_enabled", "ai_burst_merge_enabled"] + EVU   # K1's switches
O15_KEY = "ai_plan_exclude_ids"
ACT = [re.compile(r"\b(?:set|on|off|skip|erase)\s+[\"']?(" + "|".join(SW8 + [O15_KEY]) + r")\b"),
       re.compile(r"--key(?:\s+|=)[\"']?(" + "|".join(SW8 + [O15_KEY]) + r")\b")]
WORD = re.compile(r"(?<![A-Za-z0-9_])[A-Z][a-z]{2,}(?![A-Za-z0-9_])")       # partZ's Z23 capitalised word
NUM = re.compile(r"(?<![0-9A-Za-z_])\d{1,3}(?:,\d{3})+(?![0-9])|(?<![0-9A-Za-z_.])\d{4,}(?![0-9A-Za-z_])")
# the display variables this part prints, in the order their lines stand in the owner's steps (HANDOFF's table;
# ctx["dv109"]["printed_by"]); each but FW_WORDING_CMD needs owner_cmds
PRINTED = ["FW_WORDING_CMD", "KB1_DRY_CMD", "KB1_CMD", "O15_SET_CMD", "EC_ON_CMD", "CS_ON_CMD", "QF_FEES_ON_CMD",
           "QF_FULL_ON_CMD", "KB2_DRY_CMD", "KB2_CMD", "WB_ON_CMD"]
DRY = ["KB1_DRY_CMD", "KB2_DRY_CMD"]
ARMS = ["fw", "kb", "o15", "ck", "h0", "qf", "h0c"]          # the owner's steps' case arms, in their source order
RD35_V = "PASSED — 093 NOT WHOLE"
RD35_HEAD = "DO NOT ROLL BACK FOR THIS — nothing reads 093"
RD35_CLOSE = RD35_HEAD + "; $MG093_WHY; send the log"   # its reason keyed once, before the verdicts (WHY93)
# RD35's four reasons, each verbatim in root docs/81 §R.6.6, which amends RD35 (the derivation's review 1: C1, R7; its
# fix check: N1): a recorded 093 not whole established by this run (MG093_BROKEN, partMG's); MG-CA1's wait ended on a
# ledger that did not answer (MG_WAIT unread: 093 not yet applied, or applied and not read); 093 not read (MG093_SAY
# unread); 093 only not yet applied (MG-CA1's wait, or R7's case alone)
RD35_WHY = ("a rollback cannot repair it and would block every redeploy until its repair",
            "whether a boot has applied 093 is not established — not yet applied, the runner applies it at the next "
            "boot under either release; applied and not whole, a rollback cannot repair it and every redeploy refuses "
            "until its repair; --after-only reads it again",
            "whether it is whole is not established — if it is not, a rollback cannot repair it and every redeploy "
            "refuses until its repair; --after-only reads it again",
            "the runner applies it at the next boot under either release; --after-only reads it again")
WHY93 = ("# 5.18.109 (root docs/81 §R.6.5 RD35, keyed by the derivation's review 1, C1 and R7, and its fix check, N1, N2):\n"
         "# the closing line's reason — a recorded 093 not whole established in this run (MG093_BROKEN, partMG's), MG-CA1's\n"
         "# wait ended on a ledger that did not answer (MG_WAIT unread: 093 not yet applied, or applied and not read), 093\n"
         "# not read (MG093_SAY unread), or 093 only not yet applied (MG-CA1's wait, or R7's case alone), which the runner\n"
         "# applies at the next boot; and the lead's case (MG093_LEAD): MG093_SAY, the first failure, but partial where\n"
         "# MG093_BROKEN stands without MG-CA1's not-whole reading, MG-CA2 having judged its PARTIAL line\n"
         'if [ "${MG093_BROKEN:-}" = "1" ]; then MG093_WHY="' + RD35_WHY[0] + '"\n'
         'elif [ "${MG_WAIT:-}" = "unread" ]; then MG093_WHY="' + RD35_WHY[1] + '"\n'
         'elif [ "${MG093_SAY:-}" = "unread" ]; then MG093_WHY="' + RD35_WHY[2] + '"\n'
         'else MG093_WHY="' + RD35_WHY[3] + '"; fi\n'
         'MG093_LEAD="${MG093_SAY:-}"; [ "${MG093_BROKEN:-}" != "1" ] || [ "$MG093_LEAD" = "whole" ] || MG093_LEAD=partial\n')
RVS11_DOC = "the AI check's log holds every plan and product the assistant sees"   # RVS-11, narrowed by the review (S2)
RVC14 = "applied by it if absent at a rollback"
RD37 = "the dry run opens the live store"
TITLE = "# deploy-5.18.109.sh — "
OWN_HEAD = "5.18.109'S OWN CHECKS (root docs/81 §R.6)."
OWNER_HEAD = "  echo \"  the owner's steps root docs/81 §R.6 RD22 — "
NAMES_LINE = ('echo "  names             EVU-G1, EVU-B1, EVU-N1, WB-N1, EVU-CA1, EVU-ON, SC-CA1, FW-G1, FW-N1, FW-CA1 and '
              'O15-CA1 are $EXPECTED_VERSION\'s own"')
NOCMD1 = ('  echo "                    NO COMMAND CAN BE PRINTED: THE OWNER OF plugin.sqlite3 (DB_OWNER) OR THE DATA FOLDER '
          'IS NOT KNOWN"')
NOCMD = (NOCMD1 + "\n"
         '  echo "                    — A SETTINGS OR KNOWLEDGE BASE WRITE RUNS AS THAT USER, NEVER AS ROOT; SEND THE LOG FILE."\n')
CHECKS_OLD = 'echo "  checks            $PASS ok, $FAIL failed, $NOTE notes$( [ "$NOT_YET" = "0" ] || echo ", $NOT_YET not yet")"\n'
CHECKS_NEW = ('echo "  checks            $PASS ok, $FAIL failed$( [ "${MG093_FAIL:-0}" = "0" ] || echo " and $MG093_FAIL of '
              'migration 093\'s, counted apart (never a reason to roll back)"), $NOTE notes$( [ "$NOT_YET" = "0" ] || echo '
              '", $NOT_YET not yet")"\n')
END_16385 = "# 5.18.98 — after a PASSED deploy or --after-only whose G3"
# files the new texts call kept by 5.18.109: each in partA's kept list, the same at 3767406 and the pin
KEPT_NAMED = ["lib/QuoteOrganization.php", "lib/TenantProfile.php", "lib/UcrmQuoteLinks.php", "lib/UcrmQuoteLines.php",
              "lib/UcrmCatalogue.php", "cron_quote_wa.php", "includes/post/post_kyc.php", "lib/SalesFollowupChecks.php",
              "tabs/sales/ucrm_catalogue.php", "lib/SalesFollowupLadder.php", "lib/QuotePdfSource.php",
              "lib/UcrmLeadSync.php", "profiles/uganda.json", "lib/SalesNumbersAdmin.php", "tabs/engage/wa_ai_setup.php",
              "lib/KycService.php", "includes/api/api_retailer.php", "retailer/index.html", "lib/PluginConfig.php",
              "lib/ConfigVault.php", "lib/FollowUpService.php", "lib/NoAiList.php", "lib/BurstMerge.php",
              "migrations/092_wa_no_ai.sql", "evo_webhook.php", "lib/CashbookService.php", "public.php", "webhook.php",
              "prices.php", "shop.php", "tools/sales_followup_report.php", "lib/QuoteSendEvidence.php"]
# files the new texts call changed by 5.18.109
CHANGED_NAMED = ["lib/QuoteTaxLine.php", "tools/sales_followup.php", "lib/PublicPriceFeed.php", "tools/set_config.php",
                 "lib/KitTaxNote.php", "lib/FollowUpPolicy.php", "lib/WinBack.php", "workers/AiReplyWorker.php",
                 "tools/knowledge_seed.json", "lib/DishNetAiBrain.php", "lib/ShopCatalogue.php", "ai_tools.php",
                 "tools/import-from-ucrm.php", "lib/DishNetTools.php"]
# the 5.18.108-only wordings and RD23's texts, refused in this part's places: the header, and the summary from its names
STALE_HEAD = ("771a3c1", "rb_pre108", "RB108", "NO MIGRATION", "QD18", "QD22", "QD25", "§QF.16", "QD30", "surcharge",
              "plan operation", "qf-wording", "tax-wording-restore", "(41)", "(492)", "(its 52", "price_hi_enabled",
              "lead_ask_enabled", "lead_contact_enabled", "followup_same_day_enabled", "Part XT", "§XT.4.14",
              "N-QF13 FIRST", "INTERIM SENTENCE AFTER THE ROLLBACK", "5.18.108'S OWN CHECKS", "deploy-5.18.108.sh —",
              "switch-on session")
STALE_SUMM = ("§QF.16", "QD25", "qf-wording", "tax-wording-restore", "QD30", "N-QF13 FIRST", "surcharge", "RB108",
              "rb_pre108", "771a3c1", "INTERIM SENTENCE AFTER THE ROLLBACK", "Part XT", "the ladder and its tool are",
              "no migration added", "QD24", "QD33", "QF_AO_", "switch-on session", "SA-G1 and SA-CA1 are $EXPECTED_VERSION")
LAST = {}
NEW_WORDS = {"Last", "Next"}   # the capitalised words this part adds, each read here (none a product, plan or person)

# ── H11: the summary's lines (bash, display text) ──
NAMES = (NAMES_LINE + "\n"
'echo "                    (root docs/81 §R.6): Parts E, V and U\'s switches before and after the copy, today\'s win-back, set_config\'s"\n'
'echo "                    refusals, Part FW\'s and O15\'s checks; MG-G1, MG-CA1, MG-CA2, NA-G1, NA-CA1, NS-G1, NS-B1, SA, ME-CA1,"\n'
'echo "                    ME-CA2 and RB109 are 5.18.107\'s own (root docs/76 §T.3–§T.7), carried and re-pointed as"\n'
'echo "                    $EXPECTED_VERSION\'s: MG-G1 on 093\'s two states, MG-CA1\'s wait and MG-CA2 revived for 093, a failure"\n'
'echo "                    of 093\'s counted apart (root docs/81 §R.6 RD5; §R.6.5 RD27, RD35); NS-G1 and NS-B1 on Part QF\'s two"\n'
'echo "                    switches; ME-CA2 on ai_reply, inbound_mail and customer_reminders; RB107 as RB109, with the five"\n'
'echo "                    switches and the tax texts by class; SA-G1 and SA-CA1 are 5.18.108\'s (root docs/77 §QF.15), carried —"\n'
'echo "                    SA-G1 a note since $EXPECTED_VERSION (root docs/81 §R.6 RD11); LK-G1, LK-B1, LK-CA1, LK-CA2, LK-ON,"')
# F-AC1 (root docs/82 §AC.16), on both tenants with no switch (the review of cut 2: RUNTIME-B-1, TEXT-TRUTH-01, -02,
# -04, -09, DERIVATION-9; CRIT-5: each line fixed once). Every claim the summary and the header make of it is read off
# Git in apply() before any text is written: FAC1_READERS, the eight places that read a uCRM client's balance — the
# pin's lines that decide each by BalanceSign and, where the balance can go unread, the null they pass then (F-AC11);
# FAC1_SCREENS, the three pages drawing that state, never the figure, and saying not available; FAC1_BASE, 3767406's
# readers, a positive balance owed and a negative one credit or clear — the other way round, and what a page open
# since before the copy still runs; FAC1_RAW, the signed figure the pin's answers still carry beside the state;
# FAC1_HAND and FAC1_MENU4, the older auto-reply's hand-over of an unread balance, as 4 on its menu did, but with the
# accounts alert only — no field-engineer job, which 4 keeps (M7, the owner's answer of 28 Dec); FAC1_ACCT,
# the one place the prompt's account block is built (A10 and R16's conversations carry no account)
CUT1 = "d8aa5ce9e64b6d1de3d2ee340587b5efd8b61c38"   # release/5.18.109's cut 1 (refs/keep/5.18.109-cut1): the pin less F-AC1
# the eight are root docs/82 §AC.16's, named by its sentence FAC1_EIGHT (read at HEAD): each place, the pin's lines that
# decide it by BalanceSign (on the server: the screens draw the state) and, where its balance can go unread, the null
# passed then; the Inbox header and the support app's CRM bar share the server's one decision (wa_crm_client_info)
FAC1_EIGHT = ("in eight places: `getAccount`, the ACCOUNT block, `get_my_balance`, `accountsBalance`, the Inbox header, "
              "the collect-payment screen and the support app's two panels.")
FAC1_WA_NULL = (("includes/api/api_whatsapp.php", "$_balLive = null;", 2),
                ("includes/api/api_whatsapp.php",
                 "if (is_numeric($cl['accountBalance'] ?? null)) $_balLive = (float)$cl['accountBalance'];", 2))
FAC1_READERS = (
    ("getAccount, the tools API's account", (
        ("lib/DishNetTools.php", "$state   = BalanceSign::stateOf($live);", 1),
        ("lib/DishNetTools.php", "$live    = is_numeric($raw) ? (float)$raw : null;", 1))),
    ("the prompt's ACCOUNT block", (
        ("lib/DishNetAiBrain.php", "if (($acct['balance_state'] ?? '') === BalanceSign::UNKNOWN) {", 1),
        ("lib/DishNetAiBrain.php", "$d .= \"- Balance: not available — it could not be read, so state no balance\\n\";", 1))),
    ("the assistant's get_my_balance", (
        ("lib/CustomerDataTools.php", "'state'    => $words[BalanceSign::stateOf($amount)]];", 1),
        ("lib/CustomerDataTools.php", "$amount = is_numeric($raw) ? (float)$raw : null;", 1))),
    ("accountsBalance, the older auto-reply's balance answer", (
        ("lib/WaAutoReplyService.php", "$state   = \\BalanceSign::stateOf($balance);", 1),
        ("lib/WaAutoReplyService.php", "$balance = is_numeric($raw) ? (float)$raw : null;", 1),
        ("lib/WaAutoReplyService.php", "    private function accountsBalance(array $conv, string $phone, ?string $displayName): array", 1))),
    ("the Inbox chat header", (
        ("includes/api/api_whatsapp.php", "$info['balance_state'] = BalanceSign::stateOf($_balLive);", 1),
        ("tabs/engage/wa_inbox.php", "var st=String(info.balance_state||'unknown');", 1)) + FAC1_WA_NULL),
    ("the collect-payment screen", (
        ("tabs/sales/collect_payment.php",
         ": BalanceSign::stateOf(is_numeric($_r['bal'] ?? null) ? (float)$_r['bal'] : null);", 1),
        ("includes/api/api_crm_sync.php",
         "$idx[$_k]['bal_state'] = BalanceSign::stateOf(is_numeric($_r['bal'] ?? null) ? (float)$_r['bal'] : null);", 1))),
    ("the support app's CRM bar", (
        ("includes/api/api_whatsapp.php", "$info['balance_state'] = BalanceSign::stateOf($_balLive);", 1),
        ("pwa/support.html", "let balChip = '<span class=\"crm-chip grey\">Balance not available</span>';", 1)) + FAC1_WA_NULL),
    ("the support app's customer-360 sheet", (
        ("includes/api/api_whatsapp.php", "$result['balance_state'] = BalanceSign::stateOf($_balLive);", 1),
        ("pwa/support.html", "let txt = 'Balance not available', cls = 'grey';", 1)) + FAC1_WA_NULL),
)
# asks BalanceSign too and is none of the eight: the shadow comparison only compares its buckets with one another and
# logs, so its verdicts are unchanged (root docs/82 §AC.16)
FAC1_ALSO = (("lib/ShadowCompare.php", "return \\BalanceSign::state($a);", 1),)
FAC1_FILES = sorted({f for _, rows in FAC1_READERS for f, s, _ in rows if "BalanceSign" in s}
                    | {f for f, _, _ in FAC1_ALSO})
FAC1_FRONT = ["pwa/support.html", "tabs/engage/wa_inbox.php"]   # draw the state the API decided, ask no BalanceSign::
FAC1_SCREENS = (
    ("tabs/engage/wa_inbox.php", "ap('wa_crm_client_info','&client_id='+conv.crm_client_id).then(function(d){", 1),
    ("tabs/engage/wa_inbox.php", "var st=String(info.balance_state||'unknown');", 1),
    ("tabs/engage/wa_inbox.php", "else parts.push('<span style=\"color:#94a3b8;\">balance not available</span>');", 1),
    ("pwa/support.html", "const res = await api('wa_crm_client_info', { params:{ client_id:cid } });", 1),
    ("pwa/support.html", "const res = await api('wa_customer_360', { params:{ client_id:cid } });", 1),
    ("pwa/support.html", "const bst = String(d.balance_state||'unknown');", 2),
    ("pwa/support.html", "let balChip = '<span class=\"crm-chip grey\">Balance not available</span>';", 1),
    ("pwa/support.html", "let txt = 'Balance not available', cls = 'grey';", 1),
    ("tabs/sales/collect_payment.php", "var cnSt = String(c.bal_state||'unknown');", 1),
    ("tabs/sales/collect_payment.php", "var balSt = String(c.bal_state||'unknown');", 1),
    ("tabs/sales/collect_payment.php", "var balSt = String(bst||'unknown');", 1),
    ("tabs/sales/collect_payment.php", "var cnBal = ' · balance not available';", 1),
    ("tabs/sales/collect_payment.php", "var balColor = '#94A3B8', balLabel = 'balance not available';", 1),
    ("tabs/sales/collect_payment.php",
     "var balHtml = '<span style=\"color:#6c757d;font-weight:800;\">balance not available</span>';", 1),
    ("tabs/sales/collect_payment.php",
     "$_compactIdx[$_k]['bal_state'] = ($_r['_src'] ?? '') === 'lte' ? BalanceSign::UNKNOWN", 1),
)
FAC1_BASE = (
    ("lib/DishNetTools.php", "'owes'         => $balance > 0.01,", 1),
    ("lib/DishNetAiBrain.php", ". ($bal > 0.01 ? ' OWED by the customer' : ($bal < -0.01 ? ' in CREDIT' : ' — nothing owed'))", 1),
    ("lib/CustomerDataTools.php", "'state'    => $amount > 0.01 ? 'owed' : ($amount < -0.01 ? 'credit' : 'clear')];", 1),
    ("lib/WaAutoReplyService.php", "if ($balance > 0.01) {\n            $reply = \"Hi {$name}, your current balance is {$balStr}.", 1),
    ("tabs/engage/wa_inbox.php", "if(bal>0.01) parts.push('<span style=\"color:#dc2626;font-weight:700;\">Owes '", 1),
    ("pwa/support.html", "${bal>0?'red':'green'}", 1),
    ("pwa/support.html", "' owing':'✅ Clear'}", 1),                                   # a negative balance: clear
    ("pwa/support.html", "bal>0?'-'+CUR+Math.abs(bal).toFixed(2):CUR+'0.00'", 1),    # and 0.00, in green
    ("pwa/support.html", "balEl.className='c360-bal '+(bal>0?'red':'green');", 1),
    ("tabs/sales/collect_payment.php", "var balColor = c.bal > 0 ? '#DC2626' : '#16A34A';", 1),
    ("tabs/sales/collect_payment.php", "const balColor = balance > 0 ? '#dc3545' : '#28a745';", 1),
)
FAC1_RAW = (
    ("includes/api/api_whatsapp.php", "$info['balance'] = (float)($cl['accountBalance'] ?? 0);", 1),
    ("includes/api/api_whatsapp.php", "$result['balance'] = (float)($cl['accountBalance'] ?? 0);", 1),
)
FAC1_HAND = (
    ("lib/WaAutoReplyService.php", "if ($answer['action'] === 'balance_unavailable') {", 1),
    ("lib/WaAutoReplyService.php", "$this->handToAccounts($conv, $phone, $displayName, $reply,", 2),
    ("lib/WaAutoReplyService.php", "$this->alertStaff('accounts', $phone, $displayName ?? 'Customer', $alert, $fieldJob);", 1),
    ("lib/WaAutoReplyService.php", "'Asked for their balance, but uCRM could not be read, so no balance was given. Please check it and reply.', false);", 1),
    ("lib/WaAutoReplyService.php", "$this->handToAccounts($conv, $phone, $displayName, $reply, $text);", 1),
    ("lib/WaAutoReplyService.php", "        if (!$fieldJob) return;", 1),
    ("lib/WaAutoReplyService.php", "$crm->post('scheduling/jobs', $jobPayload);", 1),
)
FAC1_MENU4 = ("$reply  = \"Sure, let me connect you with our accounts team. {$escMsg}\";\n"
              "                $this->sendReply($phone, $reply, 'accounts', $conv['id']);\n"
              "                $this->alertStaff('accounts', $phone, $displayName ?? 'Customer', $text);")
FAC1_ACCT = "$acct = $ctx['account'] ?? null;\n        if (is_array($acct) && $acct) {\n            $d .= \"\\nACCOUNT:\\n\";"
FAC1_WHAT = ("F-AC1 too, on both tenants, from the copy, with no switch (root docs/82 §AC.16): the eight places that read a "
             "uCRM client's balance read it the right way round — on this uCRM a negative balance is owed — so the Inbox "
             "chat header, the support app's CRM bar and customer-360 sheet, the collect-payment screen, the assistant's "
             "account answers (where shopbot_ai_url is unset) and the older WhatsApp auto-reply's balance answer show "
             "owed where $BASELINE_VERSION showed credit or clear, and credit where it showed owed; a balance uCRM could "
             "not give shows as not available, never as clear (F-AC11), and the older auto-reply then hands the chat to "
             "the accounts team with that team's alert only, no field-engineer job.")
FAC1_SS = ("South Sudan (A6, A13, A17, A24, R13, R15, R17, R18, R22, R26, Q-CA2) but for F-AC1's balance readers, which "
           "are not tenant-gated: South Sudan takes $EXPECTED_VERSION only after N-AC18 has read its sign on that server "
           "(root docs/82 §AC.16);")
WHAT_CHANGED = (
    '  echo "  what changed      on this Uganda server, in force from the copy: Part FW — the quotation\'s tax line '
    '(QuoteTaxLine::TEXT) and the code defaults say all prices are inclusive of all taxes and name no tax office; the support '
    'product Part FW withholds leaves the assistant\'s lists, the public price feed (up to 10 minutes later: its cache, '
    'public_prices_cache.json), the shop, the tools API and the hardware import; the follow-up scan strips the plugin\'s own '
    'earlier tax sentences, so the enquiry follow-ups the old wording closed become due again; the prompt\'s two Uganda edits '
    '— and O15, which leaves nothing out until ai_plan_exclude_ids is set; migration 093, read by nothing; win-back makes no '
    'uCRM request until winback_ended_enabled is on (root docs/81 §R.6.2). ' + FAC1_WHAT + ' Built and OFF, each its own '
    'switch until your own '
    'step (root docs/81 §R.6 RD22): existing_customer_enabled (Part E), customer_standing_enabled (Part U) and '
    'winback_ended_enabled (Part V). Part QF\'s two switches as found, its switch-on suspended (root docs/77 §QF.15.9). K, Q '
    'and W.1 stay as found, $BASELINE_VERSION\'s own. The sales follow-up\'s ladder is $BASELINE_VERSION\'s$( if [ "$MODE" = '
    '"after" ]; then echo "; its keys as LK-AO above reads them against the deploy\'s: the steps on now ($( [ -n "$LK_AO_ON" ] '
    '&& printf \'%s\' "$LK_AO_ON" | tr \',\' \' \' || printf \'not read — LK-AO above\')); the five switches as LK-AO reads '
    'them: quote_fees_enabled $(rb_kq "${LK_AO_LINE:-}" quote_fees_enabled), connection_quote_full_enabled $(rb_kq '
    '"${LK_AO_LINE:-}" connection_quote_full_enabled), existing_customer_enabled $(rb_kq "${LK_AO_LINE:-}" '
    'existing_customer_enabled), customer_standing_enabled $(rb_kq "${LK_AO_LINE:-}" customer_standing_enabled), '
    'winback_ended_enabled $(rb_kq "${LK_AO_LINE:-}" winback_ended_enabled)"; else echo ", and every key of it is as this run '
    'found it (LK-CA1), the five switches off (NS-B1, EVU-B1): the steps that are on keep running ($(qf_kv '
    '"${LK_B1:-$LK_G1}" on | tr \',\' \' \'))"; fi)"')
MIGRATIONS = (
    '  echo "  migrations        093 added — its __NOBJ__ objects and a column, read by nothing in this release — by the '
    'plugin\'s own runner at its first boot after a first deploy, or by an earlier deploy (MG-G1, MG-CA1, MG-CA2, R7)$( [ '
    '"${MG093_FAIL:-0}" = "0" ] || echo ": NOT WHOLE — the lead below"); 089, 090 and 091 as 5.18.104 left them and 092 as '
    '5.18.107\'s first boot applied it (30 Nov), each at the pin by sha256 and md5 (A0, QF-G1, QF-CA1, MG-G1, MG-CA1); the '
    'ledger the same before and after but for 093 (R7)"')
SCREENS_AFTER = """  echo "  the screens       as the steps now on make them — My quotations once list is on, WhatsApp offers once"
  echo "                    offers-test, the Inbox's voice transcript once voice-staff, the quotation chases once chase;"
  echo "                    and on Uganda, whatever the steps: the tax line of the WhatsApp staff summary and of the app's"
  echo "                    quotations says all prices are inclusive of all taxes, and the support product Part FW withholds"
  echo "                    is in none of the assistant's lists, the public price pages (the feed up to 10 minutes after a"
  echo "                    change: its cache), the shop or the tools API; once existing_customer_enabled is on, one fixed"
  echo "                    reply to an existing customer, then staff; once customer_standing_enabled is on, a former customer"
  echo "                    welcomed back on the sales lines; once winback_ended_enabled is on, win-back to services ended"
  echo "                    7–10 days earlier; once quote_fees_enabled and connection_quote_full_enabled are on, the WhatsApp"
  echo "                    quotation's full layout with the kit's one-time fee and its YES and payment turns; the WhatsApp"
  echo "                    AI screen's OpenAI key field says set or not set and never shows the key (VN-K2); and on both"
  echo "                    tenants, whatever the steps, F-AC1 (root docs/82 §AC.16): the Inbox chat header, the support"
  echo "                    app's CRM bar and customer-360 sheet and the collect-payment screen say owes and credit by"
  echo "                    uCRM's sign — a negative balance is owed, the other way round from $BASELINE_VERSION — and"
  echo "                    show a balance not read, and an LTE row's on the collect-payment screen, as not available,"
  echo "                    never as clear; a page open since before the copy keeps the old reading until it is reloaded;"
  echo "                    every other screen as under $BASELINE_VERSION: the assistant-off list, the Salesperson numbers"
  echo "                    card, the Cashbook and ECO Bank as before. No screen of uCRM's changes. Do NOT make a test"
  echo "                    quote for a real customer:\""""
SCREENS_DEPLOY = """  echo "  the screens       every switch of the sales follow-up is as this run found it (LK-CA1, QF-CA5), K, Q and W.1"
  echo "                    among them, and the five switches off (NS-B1, EVU-B1), so every screen is as under"
  echo "                    $BASELINE_VERSION with the steps that are on — but, on Uganda, the tax line of the WhatsApp staff"
  echo "                    summary and of the app's quotations says all prices are inclusive of all taxes, and the support"
  echo "                    product Part FW withholds is in none of the assistant's lists, the public price pages (the feed"
  echo "                    up to 10 minutes after the copy: its cache), the shop or the tools API; and, on both tenants,"
  echo "                    F-AC1 (root docs/82 §AC.16): the Inbox chat header, the support app's CRM bar and customer-360"
  echo "                    sheet and the collect-payment screen say owes and credit by uCRM's sign — a negative balance"
  echo "                    is owed, the other way round from $BASELINE_VERSION — and show a balance not read, and an LTE"
  echo "                    row's on the collect-payment screen, as not available, never as clear; a page open since"
  echo "                    before the copy keeps the old reading until it is reloaded. No screen of uCRM's changes. Do"
  echo "                    NOT make a test quote for a real customer:\""""
YOUR_STEPS = """  echo "  your steps        yours alone, one at a time and only in the ladder's order (root docs/73 §H.2.3, C6) — this"
  echo "                    script does none of them, and kept every one as it found it. Each ladder step: on, then its"
  echo "                    check, each its own command, alone, through the switch tool's wrapper, its log in"
  echo "                    /root/dnb-sales; never while this script, its --after-only or its rollback runs. The owner's steps"
  echo "                    of $EXPECTED_VERSION — the wording, the Knowledge Base, O15's plan ids, Parts E, U and V and Part"
  echo "                    QF's switch-on — only once $EXPECTED_VERSION serves and its --after-only (above) has PASSED: that"
  echo "                    run prints them in the owner's order (root docs/81 §R.6 RD22), and the deploy run's own summary"
  echo "                    prints Part V's right after a PASSED deploy where WB-N1 read win-back sending (RVC-16). Their"
  echo "                    set_config and Knowledge Base commands log in $OUT; scripts/fw-wording.sh, N-V1–N-V3"
  echo "                    (scripts/part-e-readings.sh) and N-FW3 (scripts/fee-wording-readings.sh) in /root/dnb-sales;"
  echo "                    scripts/dnb-ai-check.sh in /root/dnb-ai."
  echo "                    Where the ladder stands, read-only:\""""
STEP_BEHAVES = (
    '  echo "                    A step behaves under $EXPECTED_VERSION as under $BASELINE_VERSION — the ladder is '
    '$BASELINE_VERSION\'s byte for byte, the assistant-off list and K as before, and the switch tool\'s show reads Parts E, V '
    'and U too — but on Uganda the enquiry follow-up\'s escalation scan first strips the plugin\'s own earlier tax sentences, '
    'so the follow-ups the old wording closed become due again, and win-back makes no uCRM request while '
    'winback_ended_enabled is off; once connection_quote_full_enabled is on the scan reads only the model\'s own words (root '
    'docs/77 §QF.7.3; root docs/80 §FW.3.5)."')
DEPLOY_AGAIN = """  echo "  deploy again      only once the cause of the rollback is understood, with the five switches off — Part QF's two"
  echo "                    (NS-G1 refuses otherwise), turned off before the rollback with either release's set_config, and"
  echo "                    Parts E, V and U's three (EVU-G1 refuses otherwise), turned off before the rollback with"
  echo "                    $EXPECTED_VERSION's own set_config — $BASELINE_VERSION's refuses their keys — or after it with the"
  echo "                    repair from the pin's git archive (where one was left on through it, RB109 above prints it); this"
  echo "                    rollback wrote nothing, so a switch you turned off before it stays off until you turn it on. K, Q"
  echo "                    and W.1 stay as they are; ai_plan_exclude_ids and Part E's four settings stay, and none of them"
  echo "                    blocks a redeploy. The deploy asks the \\"No Auto Reply\\" question again (FW-G1 e). Then"
  echo "                    --redeploy, its own command, alone:\""""

# ── H12: the verdicts (bash) ──
VERDICT = r"""# 5.18.106 (root docs/75 §L.5, DL3), carried, with 5.18.109's fourth verdict (root docs/81 §R.6.5 RD35); FAIL first:
# FAILED; NOT YET (ME-CA1's since 5.18.107, root docs/76 §T.6; --after-only only: PASSED and the owner's steps wait for
# a later --after-only, its command alone on its line with its log; exit status 3); PASSED — 093 NOT WHOLE (FAIL and
# NOT YET none, and migration 093's checks alone failed: MG093_FAIL, counted apart by bad093 — never a rollback, the
# owner's steps printed, exit status 0 as PASSED); PASSED. A failure of 093's never takes the FAILED line's last
# branch: it has one of its own. Two leads come first, facts only, nothing run: NA-CA1's first probe, the worker's own
# read of the assistant-off list (5.18.107's 092), throwing — MG_SAY=na, set by mg_after alone (QD7, carried), in
# capitals; and migration 093's (root docs/81 §R.6 RD6), by MG093_LEAD — MG093_SAY, the first failure (wait, unread,
# whole or partial, empty for R7's alone), but partial where a recorded 093 not whole stands without MG-CA1's
# not-whole reading (review N2) — naming the ledger fact: no shipped code reads 093, so no reply is affected; the
# runner never re-runs a recorded file, and every redeploy is refused until it is whole — partMG's FAIL lines name the
# engineer's repair (scripts/repair-093.sh: named there, never printed here as a command) for the one shape it
# repairs; where MG-CA1's wait ended on a ledger that did not answer (MG_WAIT unread), 093 may only be not yet
# applied, and the unread lead says so (review N1). The closing line's reason and the lead's case are keyed once,
# before the leads (WHY93; review C1, R7, N1, N2): a rollback would block every redeploy where partMG established a
# recorded 093 not whole (MG093_BROKEN); whether a boot applied 093 is not established where the wait ended unread,
# whether it is whole where 093 could not be read; the runner applies it at the next boot where it was only not yet
# applied (a wait, R7's case). The checks line counts 093's apart.
if [ "$FAIL" != "0" ] && [ "${MG_SAY:-}" = "na" ]; then
  echo
  echo "  NO UGANDA CUSTOMER GETS AN AI REPLY: THE ASSISTANT-OFF LIST (wa_no_ai, 5.18.107'S MIGRATION 092) CANNOT BE READ THE"
  echo "  WAY THE WORKER READS IT (NA-CA1 ABOVE, ITS FIRST PROBE) — EACH ai.reply DIES AFTER ABOUT 36 MINUTES OF BACKOFF, WITH"
  echo "  A STAFF ALERT AND NO HAND-OVER."
fi
__WHY93__
if [ "${MG093_FAIL:-0}" != "0" ]; then
  echo
  case "$MG093_LEAD" in
    wait)
  echo "  MIGRATION 093 WAS NOT IN THE LIVE LEDGER WHEN MG-CA1 READ IT, AFTER ITS WAIT (ABOVE): NO BOOT HAD APPLIED IT YET. THE"
  echo "  RUNNER APPLIES IT AT THE NEXT BOOT, AND --after-only READS IT AGAIN." ;;
    unread)
  if [ "${MG_WAIT:-}" = "unread" ]; then
  echo "  MIGRATION 093 COULD NOT BE SEEN IN THE LIVE LEDGER AT THE END OF MG-CA1'S WAIT (ABOVE): WHETHER A BOOT HAS APPLIED"
  echo "  IT IS NOT ESTABLISHED — NOT YET APPLIED, THE RUNNER APPLIES IT AT THE NEXT BOOT; APPLIED AND NOT WHOLE, EVERY LATER"
  echo "  DEPLOY IS REFUSED UNTIL ITS REPAIR. --after-only READS IT AGAIN."
  else
  echo "  MIGRATION 093 COULD NOT BE READ AFTER THE COPY (MG-CA1 ABOVE): WHETHER IT IS WHOLE IS NOT ESTABLISHED — --after-only"
  echo "  READS IT AGAIN."
  fi ;;
    whole|partial)
  echo "  MIGRATION 093 IS NOT WHOLE ($( [ "$MG093_LEAD" = "partial" ] && echo "migration.log HOLDS A PARTIAL LINE FOR IT — MG-CA2" || echo "ITS LEDGER ROW, CHECKSUM, _schema_checks ROW, OBJECTS OR COLUMN — MG-CA1") ABOVE): THE RUNNER"
  echo "  NEVER RE-RUNS A FILE IT HAS RECORDED, AND EVERY LATER DEPLOY IS REFUSED UNTIL 093 IS WHOLE — THAT FAIL LINE NAMES"
  echo "  THE ENGINEER'S REPAIR WHERE ONE OF THIS RELEASE CAN MAKE IT SO; SEND THE LOG FILE FIRST." ;;
    *)
  echo "  MIGRATION 093'S CHECKS FAILED ABOVE (R7: THE LEDGER DID NOT MOVE AS A FIRST DEPLOY MOVES IT): THE RUNNER APPLIES 093 AT"
  echo "  THE NEXT BOOT, AND --after-only READS IT AGAIN." ;;
  esac
  echo "  NOTHING $EXPECTED_VERSION SHIPS READS 093 — ITS TABLE OR ITS COLUMN — SO NO REPLY IS AFFECTED BY IT."
fi
if [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ] && [ "${MG093_FAIL:-0}" = "0" ]; then echo; echo "  $EXPECTED_VERSION ($MODE): PASSED. Send this LOG FILE back (not a copy of the terminal, and never the cash sheet)."
elif [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ]; then
  echo; echo "  $EXPECTED_VERSION ($MODE): PASSED — 093 NOT WHOLE: every other check passed, and $MG093_FAIL of migration 093's failed (the lead above)."
  echo "  DO NOT ROLL BACK FOR THIS — nothing reads 093; $MG093_WHY; send the log file (not a copy of the terminal, and never the cash sheet)."
elif [ "$FAIL" = "0" ]; then
  echo; echo "  $EXPECTED_VERSION (after-only): NOT YET — ${ME_NY_SAY:-ME-CA1 above}; run it again after ${ME_NY_AT:-the next master cycle}"
  [ "${MG093_FAIL:-0}" = "0" ] || echo "  093: $MG093_FAIL of its checks failed (the lead above). DO NOT ROLL BACK FOR THIS — nothing reads 093; $MG093_WHY; send the log file."
  echo "  Send this LOG FILE back (not a copy of the terminal, and never the cash sheet). The owner's steps (root docs/81 §R.6 RD22) wait for a PASSED --after-only. Then --after-only again, its own command, alone, with its own log:"
  echo "      $AFTER_CMD"
else echo; echo "  $EXPECTED_VERSION ($MODE): $FAIL FAILED$( if [ "${MG_SAY:-}" = "na" ]; then echo " — a failure after the copy means the rollback (root docs/76 §M, carried; root docs/77 §QF.15.3 QD7), never an automatic one: the five switches off first where one reads on (root docs/81 §R.6 RD19), then the rollback command, each alone, at the end of this summary$( [ "${MG093_FAIL:-0}" = "0" ] || echo "; migration 093's failures are not its reason (the lead above)"). Send this LOG FILE back (never the cash sheet)."; elif [ "${MG093_FAIL:-0}" != "0" ]; then echo ", and $MG093_FAIL of migration 093's besides — send the log file (never the cash sheet); do not roll back on your own unless staff or customers are affected by the others, and never for 093's: DO NOT ROLL BACK FOR THIS — nothing reads 093; $MG093_WHY; send the log."; else echo " — send the log file (never the cash sheet); do not roll back on your own unless staff or customers are affected."; fi)"; fi
"""

# ── H13: the owner's steps (bash) ──
OWNER = r"""# 5.18.109 (root docs/81 §R.6 RD22; §R.6.5 RD32, RD33, RD35, RD37, RD38, RVC-16, RVS-11–RVS-13; root docs/80
# §FW.3.10; the owner's O-4, O-5, O-KB1, O-IDS and O-PAUSE of 20 Dec): the owner's steps, each under its part's name, in
# the owner's order — the same day Part FW's wording (§FW.3.10 step 4, keyed on the three tax texts' class through
# partR's rb_qw, no amount passed: RD32), the Knowledge Base's first part (step 5, its dry run first), O15's two
# confirmed plan ids and the checks (step 6); next Parts E and U together (H0, H0b); then Part QF's switch-on with the
# Knowledge Base's second part and its checks (steps 7–9), the switch commands only where FW-G1 (b)–(d) read the
# support product Part FW withholds kept off the forms (RVS-12); last Part V (H0c) — first where WB-N1 read win-back
# sending at stage A, and then also in the deploy run's own summary, right after a PASSED deploy (RVC-16). Printed
# after PASSED or PASSED — 093 NOT WHOLE alone (FAIL and NOT YET none; RD35): a NOT YET or a FAILED run prints none of
# it. Each step is keyed on LK-AO's reading — rb_kq on LK_AO_LINE (on, off or unread) and its exn= (how many plan ids
# O15 reads, a count) — so that a step read done says so and prints no command, and one not read says NOT ESTABLISHED
# and prints none. Every write command is a named display variable (partDV), printed alone with text after it, after
# `if owner_cmds; then`, whose 1 says in capitals that no command can be printed, and why — but scripts/fw-wording.sh
# (FW_WORDING_CMD, its own header's form, no LOGW: its own log; RVS-11). No product name, plan name, price or amount
# is printed (the header's log rule): the fee is "the kit's one-time fee", the withheld product "the support product
# Part FW withholds". OW_STEPS holds the order; the arms below stand in one fixed order.
OW_STEPS=""
if [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ]; then
  case "$MODE" in
    after) case "${WB_A:-}" in sending) OW_STEPS="h0c fw kb o15 ck h0 qf" ;; *) OW_STEPS="fw kb o15 ck h0 qf h0c" ;; esac ;;
    deploy)
      case "${WB_A:-}" in
        sending) OW_STEPS="h0c" ;;
        none) ;;
        *)
  echo
  echo "  win-back today    NOT ESTABLISHED (WB-N1 above): stage A could not read whether $BASELINE_VERSION's win-back was"
  echo "                    sending — N-V3 (scripts/part-e-readings.sh, read-only, its own command, its log in /root/dnb-sales)"
  echo "                    reads it. Where it shows win-back sent before the copy, Part V's step (H0c) is due now, before the"
  echo "                    others (root docs/81 §R.6.5 RD33): the --after-only (check it, above) prints it, with its place." ;;
      esac ;;
  esac
fi
if [ -n "$OW_STEPS" ]; then
  OW_L="${LK_AO_LINE:-}"; OW_WB="off"   # the deploy run: EVU-B1 and EVU-CA1 read it off, or this run would not have PASSED
  if [ "$MODE" = "after" ]; then
    OW_FEES="$(rb_kq "$OW_L" quote_fees_enabled)"; OW_FULL="$(rb_kq "$OW_L" connection_quote_full_enabled)"
    OW_EC="$(rb_kq "$OW_L" existing_customer_enabled)"; OW_CS="$(rb_kq "$OW_L" customer_standing_enabled)"
    OW_WB="$(rb_kq "$OW_L" winback_ended_enabled)"
    case ",$(kv "$OW_L" nsread)," in *,cq:1,*) OW_Q="on" ;; *,cq:0,*) OW_Q="off" ;; *) OW_Q="not read" ;; esac
    OW_EXN="$(lk_ok "$OW_L" && kv "$OW_L" exn)"
    OW_QW="$(rb_qw)"
  fi
  echo
  if [ "$MODE" = "after" ]; then
  echo "  the owner's steps root docs/81 §R.6 RD22 — $EXPECTED_VERSION serves and this --after-only PASSED$( [ "${MG093_FAIL:-0}" = "0" ] || echo " (093 NOT WHOLE above: none of these steps waits on 093, and nothing reads it)"):"
  echo "                    yours alone, in the owner's order of 20 Dec (O-4), one step at a time — each act in uCRM yours on"
  echo "                    its own screen, each command alone, with its own log; this script runs none of them, and none while"
  echo "                    it runs. A step this run reads done says so and prints no command; one it could not read says NOT"
  echo "                    ESTABLISHED and prints none. No name, price or amount is printed here. After each part,"
  echo "                    --after-only again (check it, above)."
  else
  echo "  the owner's steps root docs/81 §R.6 RD22 — one now, in this deploy's own summary (root docs/81 §R.6.5 RD33,"
  echo "                    RVC-16); the others wait for a PASSED --after-only (check it, above), which prints them in the"
  echo "                    owner's order of 20 Dec (O-4)."
  fi
  for OW_S in $OW_STEPS; do
    case "$OW_S" in
      fw)
  echo
  echo "  the same day      Part FW (root docs/80 §FW.3.10 steps 4–6) and O15."
  echo "                    4. The wording. The three tax texts, as the workers read them now: $( case "$OW_QW" in "qw=read "*) rb_qw_say "$OW_QW"; [ "$(kv "$OW_QW" amt)" != "differ" ] || printf ', their amounts different' ;; *) printf 'not read (%s)' "${OW_QW#qw=}" ;; esac)."
  case "$OW_QW" in "qw=read "*) OW_C="$(kv "$OW_QW" st):$(kv "$OW_QW" amt)" ;; *) OW_C="unread:-" ;; esac
  case "$OW_C" in
    fwamt:same)
  echo "                    Done: one text, Part FW's sentence with an amount. The price was not compared: no reading of this"
  echo "                    run keeps one (root docs/81 §R.6.5 RD28, RD32). scripts/fw-wording.sh reads the fee's price from"
  echo "                    uCRM each time it runs and says there is nothing to do while the three carry it: run it again if"
  echo "                    the fee's price changes in uCRM." ;;
    interim:*|o9:same|absent:*|fw:*|legacy:*)
  echo "                    Part FW's sentence with the fee's amount, read from uCRM when it runs, never typed (O-10): its own"
  echo "                    command, alone, as its own header gives it, run once this script has ended — it refuses while any"
  echo "                    deploy-5.18.N.sh runs. It asks you to type YES. Its log, in /root/dnb-sales — not the AI check's"
  echo "                    (step 6) — carries the fee's amount, a price from uCRM, never a name or a number:"
  echo "      $FW_WORDING_CMD"
  echo "                    It reads each of the three back, from the file the assistant reads and from the store row; send"
  echo "                    its log file (cat it), not the terminal." ;;
    unread:*)
  echo "                    NOT ESTABLISHED — THE THREE TAX TEXTS COULD NOT BE READ, SO NO WORDING COMMAND IS PRINTED:"
  echo "                    scripts/fw-wording.sh --status (read only) shows them; send the log file." ;;
    *)
  echo "                    THE THREE TAX TEXTS ARE NOT ONE TEXT THIS STEP KNOWS (ABOVE) — NO COMMAND IS PRINTED, AND"
  echo "                    scripts/fw-wording.sh REFUSES SUCH A SET TOO: SEND THE LOG FILE FIRST (root docs/81 §R.6.5 RD32)." ;;
  esac ;;
      kb)
  echo "                    5. The Knowledge Base's first part — its fee and tax notes, the rows __KB1_ROWS__ —"
  echo "                    its dry run first, each its own command, alone, as the book's owner, each logging itself in $OUT."
  if owner_cmds; then
  echo "                    The dry run opens the live store — it applies any pending migration, then rolls its own reading"
  echo "                    back — and writes no row: it says how many rows would be added and which would be corrected; where"
  echo "                    __KB1_NEW__ is absent it reports it as 1 to be added:"
  echo "      $KB1_DRY_CMD"
  echo "                    Then the write, only where the dry run reports a row to add or to correct (where it reports none,"
  echo "                    this step is done); a row edited by hand is reported and left alone — N-FW3 (step 6) names it, and"
  echo "                    it is corrected on the AI Knowledge Base screen:"
  echo "      $KB1_CMD"
  echo "                    It prints one line with its counts: what it added and what it corrected."
  else
__NOCMD__  fi ;;
      o15)
  echo "                    O15. The two plans that are not internet plans, out of the assistant's prices: ai_plan_exclude_ids"
  echo "                    with the two uCRM plan ids you confirmed on 20 Dec (root docs/81 §R.6.5 RD38) — never a kit's plan."
  case "$OW_EXN" in
    2)
  echo "                    Done: LK-AO reads two plan ids set (a count, never an id). O15-CA1 above names each against the two"
  echo "                    you confirmed; where it says one is NOT, send the log file before anything else." ;;
    0|[1-9]*)
  [ "$OW_EXN" = "0" ] || echo "                    LK-AO READS $OW_EXN PLAN ID(S) SET, NOT TWO (O15-CA1 ABOVE NAMES EACH): THE COMMAND BELOW SETS THE TWO YOU CONFIRMED."
  if owner_cmds; then
  echo "                    Its own command, alone, as the book's owner, logging itself in $OUT:"
  echo "      $O15_SET_CMD"
  echo "                    It prints the line \"  ai_plan_exclude_ids = $FW_O15_IDS\" once it has saved; without that line take"
  echo "                    nothing as saved. The assistant leaves those plans out from its next reply, the public price feed"
  echo "                    up to 10 minutes later (its cache); the AI check (step 6) lists the plans the assistant offers."
  else
__NOCMD__  fi ;;
    *)
  echo "                    NOT ESTABLISHED — LK-AO COULD NOT READ HOW MANY PLAN IDS O15 READS (${OW_EXN:-no whole reading}): NO"
  echo "                    COMMAND IS PRINTED; run --after-only again and send the log file." ;;
  esac ;;
      ck)
  echo "                    6. The checks, once 4, 5 and O15 are done: --after-only again (check it, above); the AI check,"
  echo "                    scripts/dnb-ai-check.sh (read-only, its own command, its log in /root/dnb-ai) — Part FW's sentence,"
  echo "                    no withheld product in any list the assistant reads, QF-CK3 clean where your uCRM step 2 is done,"
  echo "                    the plans the assistant offers — its log holds every plan and product the assistant sees, by name"
  echo "                    with its price, and recent customer messages with their replies (phone numbers, e-mails and kit"
  echo "                    numbers masked): read it on the server, and send it only as its own header says; and N-FW3"
  echo "                    (scripts/fee-wording-readings.sh, read-only, its own command, its log in /root/dnb-sales) — no"
  echo "                    UCC, URA or withheld product in the Knowledge Base rows." ;;
      h0)
  echo
  echo "  next              Parts E and U, together (root docs/81 §K H0, H0b), each tested from a staff member's own phone —"
  echo "                    not one of the numbers on the staff list or the assistant-off list — that uCRM holds only for a"
  echo "                    staff-only test client, never a customer's number (root docs/81 §R.6.5 RVS-13); that client's test"
  echo "                    service is ended, then deleted before uCRM's next recurring-invoice run. Each switch only by its"
  echo "                    command below, as the book's owner, logging itself in $OUT."
  case "$OW_EC" in
    on)
  echo "                    H0. Part E: done — LK-AO reads existing_customer_enabled on (EVU-ON above judged it)." ;;
    off)
  echo "                    H0. Part E: existing_customer_enabled 1 — nothing else is set: its four settings stay as they read"
  echo "                    (EVU-N1; root docs/81 §K H0). Its own command, alone:"
  if owner_cmds; then
  echo "      $EC_ON_CMD"
  echo "                    It prints the line \"  existing_customer_enabled = 1\" once it has saved; without that line take"
  echo "                    nothing as saved. The check, with the test client's test service active: from that phone, write to"
  echo "                    a sales line or the support number in a chat no colleague has answered — one fixed reply, the chat"
  echo "                    marked as needing a reply in the Inbox, and the alert; a second message gets no reply (root docs/81"
  echo "                    §K H0)."
  else
__NOCMD__  fi ;;
    *)
  echo "                    H0. Part E: NOT ESTABLISHED — LK-AO COULD NOT READ existing_customer_enabled: NO COMMAND IS"
  echo "                    PRINTED; run --after-only again and send the log file." ;;
  esac
  case "$OW_CS" in
    on)
  echo "                    H0b. Part U: done — LK-AO reads customer_standing_enabled on (EVU-ON above judged it)." ;;
    off)
  echo "                    H0b. Part U, right after H0: customer_standing_enabled 1. Its own command, alone:"
  if owner_cmds; then
  echo "      $CS_ON_CMD"
  echo "                    It prints the line \"  customer_standing_enabled = 1\" once it has saved; without that line take"
  echo "                    nothing as saved. The check: end the test client's test service in uCRM, so that it holds only an"
  echo "                    ended service, then from that phone write to the sales number or a salesperson's line — never"
  echo "                    support or accounts, where the check passes whatever Part U does: the assistant's reply welcomes"
  echo "                    them back and speaks of no quotation already sent (root docs/81 §K H0b). Then delete that test"
  echo "                    service before uCRM's next recurring-invoice run."
  else
__NOCMD__  fi ;;
    *)
  echo "                    H0b. Part U: NOT ESTABLISHED — LK-AO COULD NOT READ customer_standing_enabled: NO COMMAND IS"
  echo "                    PRINTED; run --after-only again and send the log file." ;;
  esac ;;
      qf)
  echo
  echo "  then              Part QF's switch-on (root docs/80 §FW.3.10 steps 7–9), when you choose, in one session — once"
  echo "                    your uCRM steps 1–3 of root docs/80 §FW.3.10 are done: the support product Part FW withholds kept"
  echo "                    off the forms (1), the kit's one-time fee on the standard quotation records where it is charged"
  echo "                    (2), the template's clause 2 (3). FW-G1 (b)–(d), read again above on a fresh copy through the"
  echo "                    installed code by the ids stage A recorded (its present and archived counts are stage A's, from"
  echo "                    the deploy's state file: no uCRM request is added): ${FW_BCD_SAY:-not read} — kept off the forms: ${FW_OFFFORMS:-unread}."
  case "$OW_FEES/$OW_FULL" in
    off/off)
      case "${FW_OFFFORMS:-unread}" in
        yes)
  echo "                    Before step 7, the AI check (scripts/dnb-ai-check.sh, read-only, its log in /root/dnb-ai): its"
  echo "                    QF-CK3 must read clean — the gate for the standard records (root docs/81 §R.6.5 RVS-12)."
  echo "                    7. Switch on: quote_fees_enabled, then connection_quote_full_enabled — each its own command, alone,"
  echo "                    as the book's owner on the live data folder, each logging itself in $OUT; set_config refuses the"
  echo "                    other order, and then saves nothing."
  if owner_cmds; then
    if [ "$OW_Q" != "on" ]; then
  echo "                    PART Q'S SWITCH, connection_quote_enabled, DOES NOT READ ON (LK-AO: $OW_Q), AND Q MUST BE ON"
  echo "                    FIRST: turn it on before this step, then run --after-only again (check it, above) — it prints"
  echo "                    both commands while both of Part QF's switches read off. DO NOT RUN THE LINE BELOW FROM THIS LOG:"
  echo "                    run it from that --after-only's own steps, together with the second. For reference only:"
    fi
  echo "      $QF_FEES_ON_CMD"
  echo "                    It prints the line \"  quote_fees_enabled = 1\" once it has saved; without that line take"
  echo "                    nothing as saved, and go no further."
    if [ "$OW_Q" = "on" ]; then
  echo "                    Then, only once that line has printed, the second — Part Q's switch, connection_quote_enabled,"
  echo "                    reads on (LK-AO), as the full layout needs:"
  echo "      $QF_FULL_ON_CMD"
  echo "                    It prints the line \"  connection_quote_full_enabled = 1\" once it has saved."
    else
  echo "                    The second, connection_quote_full_enabled, is not printed: Part Q's switch does not read on."
    fi
  else
__NOCMD__  fi
  echo "                    8. The Knowledge Base's second part (the total) waits for both lines: the --after-only of step 9"
  echo "                    prints it once LK-AO reads both switches on."
  echo "                    9. The checks: --after-only again (check it, above) — LK-AO then names the switch-on as a change"
  echo "                    since the deploy, and step 8 is printed; the AI check — the fees list holds the kit's one-time fee"
  echo "                    and nothing else, and the full layout builds (QF-CK1); the first test chats from a staff member's"
  echo "                    own phone only; a test uCRM quotation only for the staff-only test client; N-FW6"
  echo "                    (scripts/fee-wording-readings.sh, read-only) with its --since at the switch-on, a week later." ;;
        no)
  echo "                    NOT YET: FW-G1 (b)–(d) READS THE SUPPORT PRODUCT PART FW WITHHOLDS NOT KEPT OFF THE FORMS (ABOVE),"
  echo "                    AND PART QF'S SWITCH-ON WAITS FOR IT (root docs/81 §R.6.5 RVS-12): your uCRM step 1 first — on the"
  echo "                    plugin's uCRM catalogue screen keep it off the forms, and set inactive any hardware row named like"
  echo "                    it — then --after-only again. No command is printed." ;;
        *)
  echo "                    NOT ESTABLISHED — FW-G1 (b)–(d) COULD NOT BE READ AGAIN (ABOVE): NO SWITCH COMMAND IS PRINTED."
  echo "                    N-FW7 (scripts/fee-wording-readings.sh, read-only) reads them; send the log file." ;;
      esac ;;
    on/on)
  echo "                    7. Done: LK-AO reads quote_fees_enabled and connection_quote_full_enabled both on; no switch"
  echo "                    command is printed again."
  echo "                    8. The Knowledge Base's second part — the total, the row __KB2_ROWS__ — its dry run first,"
  echo "                    each its own command, alone, as the book's owner, each logging itself in $OUT."
  if owner_cmds; then
  echo "                    The dry run opens the live store — it applies any pending migration, then rolls its own reading"
  echo "                    back — and writes no row; where it reports none to add or to correct, this step is done:"
  echo "      $KB2_DRY_CMD"
  echo "                    Then the write, only where the dry run reports one (a row edited by hand is reported and left"
  echo "                    alone: it is corrected on the AI Knowledge Base screen):"
  echo "      $KB2_CMD"
  echo "                    It prints one line with its counts. The row keeps its text through a later pause of the switches."
  else
__NOCMD__  fi
  echo "                    9. The checks: --after-only again; the AI check — the fees list holds the kit's one-time fee and"
  echo "                    nothing else, and the full layout builds (QF-CK1); test chats from a staff member's own phone"
  echo "                    only; a test uCRM quotation only for the staff-only test client; N-FW6 with its --since at the"
  echo "                    switch-on, a week later."
  echo "                    A fault after the switch-on (the block, the fees or the YES check): connection_quote_full_enabled"
  echo "                    0 alone, for a short fault — every connection quotation then goes to a colleague, and the daily"
  echo "                    fee-refusal alert blames the fee products, the wrong reason for a switch-off by hand; both 0,"
  echo "                    connection_quote_full_enabled first, for a longer pause — the live block returns under Part FW's"
  echo "                    sentence. Neither needs the wording put back, and nothing is run for a pause (root docs/80"
  echo "                    §FW.3.10). The off commands are printed with the rollback, below." ;;
    unread/*|*/unread)
  echo "                    NOT ESTABLISHED (LK-AO's reading: unread=$(kv "$OW_L" unread) nsctl=$(kv "$OW_L" nsctl)): no"
  echo "                    command is printed; run --after-only again (check it, above), and send the log file." ;;
    on/off)
  echo "                    The switch-on is half done (step 7), or a fault was remedied by connection_quote_full_enabled 0"
  echo "                    alone: no command is printed here. Finish or undo it only as root docs/80 §FW.3.10 gives it." ;;
    *)
  echo "                    connection_quote_full_enabled on with quote_fees_enabled off is not a state set_config makes (it"
  echo "                    refuses that order): no command is printed; send the log file." ;;
  esac ;;
      h0c)
  echo
  case "${WB_A:-}" in
    sending)
  echo "  first             Part V (root docs/81 §K H0c; the owner's O-5) — WB-N1 READ $BASELINE_VERSION'S WIN-BACK SENDING"
  echo "                    AT STAGE A, AND IT STOPPED FOR GOOD AT THE COPY, SO THIS STEP COMES FIRST, NOT LAST (root docs/81"
  echo "                    §R.6.5 RD33, RVC-16)." ;;
    none)
  echo "  last              Part V (root docs/81 §K H0c; the owner's O-5) — WB-N1 read no win-back sent at stage A, so"
  echo "                    nothing stopped at the copy, and this step comes last (root docs/81 §R.6.5 RD33)." ;;
    *)
  echo "  last              Part V (root docs/81 §K H0c; the owner's O-5) — ITS PLACE IS NOT ESTABLISHED: WB-N1 COULD NOT"
  echo "                    READ WIN-BACK AT STAGE A, AND N-V3 READS IT. Where N-V3 shows win-back sent before the copy,"
  echo "                    this step comes now, before the others (root docs/81 §R.6.5 RD33)." ;;
  esac
  echo "                    winback_ended_enabled 1: win-back then writes to customers whose service uCRM ended 7–10 days"
  echo "                    earlier, where $BASELINE_VERSION's asked uCRM each day for status 3, else 5."
  case "$OW_WB" in
    on)
  echo "                    Done: LK-AO reads winback_ended_enabled on (EVU-ON above judged it)." ;;
    off)
  echo "                    Before it, two things, each yours: Part X's list (\"Numbers the assistant never answers\") is the"
  echo "                    only hold for a former customer who carries the \"No Auto Reply\" tag — check in uCRM that no"
  echo "                    client carries it, or put every tagged client's WhatsApp numbers on that list; and run the"
  echo "                    readings N-V1–N-V3 again (scripts/part-e-readings.sh, read-only, its own command, its log in"
  echo "                    /root/dnb-sales). Then its own command, alone, as the book's owner, logging itself in $OUT — and"
  echo "                    set it no other way: set_config writes the KYC file and the store row together, while a switch"
  echo "                    set in the store row alone reads on to the worker and off in the tool's show, and --after-only"
  echo "                    then fails EVU-CA1 for it, deliberately:"
  if owner_cmds; then
  echo "      $WB_ON_CMD"
  echo "                    It prints the line \"  winback_ended_enabled = 1\" once it has saved; without that line take"
  echo "                    nothing as saved. The check: the next day's win-back log line — its counts show services read,"
  echo "                    kept at status 2, in the window, and sent (root docs/81 §K H0c)."
  else
__NOCMD__  fi ;;
    *)
  echo "                    NOT ESTABLISHED — LK-AO COULD NOT READ winback_ended_enabled: NO COMMAND IS PRINTED; run"
  echo "                    --after-only again and send the log file." ;;
  esac ;;
    esac
  done
fi
"""

def para(text, first="#   ", cont=CONT, width=120):
    """A header paragraph, wrapped to 120 characters, no word broken."""
    out = textwrap.wrap(" ".join(text.split()), width=width, initial_indent=first, subsequent_indent=cont,
                        break_long_words=False, break_on_hyphens=False)
    if any(len(l) > width for l in out):
        raise SystemExit(f"PART H: a header line is longer than {width} characters: {out[0][:80]!r}")
    return "\n".join(out)


def opt(name, text):
    return para(text, first=f"#   {name:<21}", cont="#                        ")


def _block(t, start, end):
    """The text from START (once) to the first END after it, both included."""
    if t.count(start) != 1:
        raise SystemExit(f"PART H: {start[:70]!r} occurs {t.count(start)} times, not once")
    i = t.index(start)
    j = t.find(end, i)
    if j < 0:
        raise SystemExit(f"PART H: no {end[:60]!r} after {start[:60]!r}")
    return t[i:j + len(end)]


def _arms(ob):
    """The owner's steps' case arms, each its text from its head line to the next arm's head (ARMS' order)."""
    heads = [f"      {a})\n" for a in ARMS] + ["    esac\n  done\nfi\n"]
    out, at = {}, 0
    for a, h, nxt in zip(ARMS, heads, heads[1:]):
        if ob.count(h) != 1:
            raise SystemExit(f"PART H: the owner's steps hold the arm {a!r} {ob.count(h)} times, not once")
        i = ob.index(h)
        if i < at:
            raise SystemExit(f"PART H: the owner's steps' arm {a!r} is out of its order")
        out[a] = ob[i:ob.index(nxt, i + len(h))]
        at = i
    return out


def apply(doc, ctx):
    repo, plugin, base, pin, dev = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"], ctx["dev"]
    show = lambda c, p: git(repo, "show", f"{c}:{plugin}/{p}").decode()
    exists = lambda c, p: git(repo, "ls-tree", "--name-only", c, "--", f"{plugin}/{p}").decode().strip() != ""
    root = lambda p: git(dev, "show", f"HEAD:{p}").decode()
    pre = doc.t
    added, changed = delta(repo, base, pin, plugin)
    n_a, n_mod = len(added), len(changed)
    n_pin = n_a + n_mod
    kb_ = doc.t[doc.t.index('PREV_KEPT_SHA256S="$(cat <<\'SUMS\'\n'):]
    kept = set(re.findall(r"(?m)^[0-9a-f]{64}  (\S+)$", kb_[:kb_.index("\nSUMS\n)\"")]))
    n_k = len(kept)

    # ── what every new text states, read off Git first ──
    if (n_a, n_mod, n_k) != (ctx["n_added"], ctx["n_changed"], ctx["n_kept"]) or n_pin != ctx["n_pin"]:
        raise SystemExit(f"PART H: {n_a} added, {n_mod} changed, {n_k} kept — not partA's (root docs/81 §R.5, cut 1)")
    t_added = sorted(f for f in added if f.startswith("tests/"))
    n_t = len(t_added)
    if sorted(f for f in added if f.startswith("lib/")) != LIB_ADDED \
            or sorted(f for f in added if f.startswith("migrations/")) != MIG_ADDED \
            or [f for f in changed if f.startswith("migrations/")] or n_t + len(LIB_ADDED) + len(MIG_ADDED) != n_a:
        raise SystemExit("PART H: the added files are not tests, the three lib classes and migration 093 alone, or a "
                         "migration is changed (root docs/81 §R.6 RD5)")
    sections = sorted(re.sub(r"\.php$", "", f.split("/")[-1]) for f in t_added
                      if re.fullmatch(r"tests/quote_followup/[A-Z]{1,2}_[a-z0-9_]+\.php", f))
    mutants = sorted(f.split("/")[-1] for f in t_added if re.fullmatch(r"tests/quote_followup/mutants_[A-Z]{2}\.php", f))
    if sections != SECTIONS or mutants != sorted(f"mutants_{s[:2]}.php" for s in SECTIONS) \
            or ctx["qc_rb1_control"] != "tests/fixtures/r109_revert.php" or ctx["qc_rb1_control"] not in added \
            or "tests/fixtures/fw_prompt.php" not in added:
        raise SystemExit(f"PART H: 5.18.109's own tests are not the six sections, their mutants_ files, r109_revert.php "
                         f"and fw_prompt.php: {sections}, {mutants}")
    for s in SECTIONS_108:
        if not exists(pin, f"tests/quote_followup/{s}.php"):
            raise SystemExit(f"PART H: 5.18.108's section {s} is not at the pin")
    if not exists(pin, "tests/quote_followup/mutants_QF.php") or not exists(pin, "tests/fixtures/r108_revert.php") \
            or "// ── QF. 5.18.108 (root docs/77 §QF.5)" not in show(pin, "tests/test_quote_summary.php"):
        raise SystemExit("PART H: 5.18.108's mutants_QF.php, r108_revert.php or section QF is not at the pin")
    d109 = set(added) | set(changed)
    for f in KEPT_NAMED:
        if f not in kept or f in d109 or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART H: {f} is not a kept file, the same at 3767406 and the pin")
    for f in CHANGED_NAMED:
        if f not in changed:
            raise SystemExit(f"PART H: {f} is not among the files 5.18.109 changes")
    # set_config: the eight new keys at the pin, none at 3767406, Part QF's pair at both (RD7, RD8); the lines the steps
    # quote ("<key> = <value>") and the order refusal
    sc_pin, sc_base = show(pin, "tools/set_config.php"), show(base, "tools/set_config.php")
    eight = EVU + ["existing_customer_scope", "existing_customer_reply_text", "existing_customer_reply_hours",
                   "existing_customer_alert_cooldown_hours", O15_KEY]
    for k in eight:
        if len(re.findall(rf"(?m)^\s*'{k}'\s*=>\s*\[", sc_pin)) != 1 or k in sc_base:
            raise SystemExit(f"PART H: {k} is not once in the pin's set_config, or is named by 3767406's")
    for k in QF:
        for c, s in ((pin, sc_pin), (base, sc_base)):
            if len(re.findall(rf"(?m)^\s*'{k}'\s*=>\s*\['bool',", s)) != 1:
                raise SystemExit(f"PART H: {k} is not managed once by set_config at {c[:7]} (RD7)")
    for s in ('else                 echo "\\n  " . $key . " = " . $new . "\\n";', '    echo "\\n  AI SETTINGS\\n\\n";',
              "Not yet: quote_fees_enabled is off. Switch quote_fees_enabled on first, then this. Nothing was saved."):
        if sc_pin.count(s) != 1:
            raise SystemExit(f"PART H: the pin's set_config does not hold {s[:60]!r} once")
    if sc_base.count("is not one of the settings this tool manages") != 1:
        raise SystemExit("PART H: 3767406's set_config does not refuse a key it does not manage (RD8)")
    # win-back: 3767406 asks uCRM for status 3, else 5; the pin's makes no request while its switch is off
    wb_b, wb_p = show(base, "lib/WinBack.php"), show(pin, "lib/WinBack.php")
    if "statuses[]=3&limit=500" not in wb_b or "statuses[]=5&limit=500" not in wb_b \
            or wb_b.index("statuses[]=3") > wb_b.index("statuses[]=5"):
        raise SystemExit("PART H: 3767406's win-back does not ask for status 3, then 5")
    off_at = wb_p.find("if (!self::truthy($this->config['winback_ended_enabled'] ?? null)) {")
    if off_at < 0 or "$this->crm->" in wb_p[wb_p.index("public function run("):off_at] \
            or "->modify('-10 days')" not in wb_p or "->modify('-7 days')" not in wb_p:
        raise SystemExit("PART H: the pin's win-back does not return before any uCRM request while its switch is off, "
                         "or its window is not 7–10 days")
    if not re.search(r"const LIVE_STATUSES\s*=\s*\[1, 3\];", show(pin, "lib/ExistingCustomer.php")):
        raise SystemExit("PART H: the pin's ExistingCustomer::LIVE_STATUSES is not [1, 3]")
    qtl = re.search(r"public const TEXT = '([^']*)';", show(pin, "lib/QuoteTaxLine.php"))
    if not qtl or "inclusive of all taxes" not in qtl.group(1) or "URA" in qtl.group(1) or "UCC" in qtl.group(1):
        raise SystemExit("PART H: the pin's QuoteTaxLine::TEXT does not say all prices are inclusive of all taxes, "
                         "naming no tax office")
    sfd = git(repo, "diff", "-U0", base, pin, "--", f"{plugin}/tools/sales_followup.php").decode()
    sf_add = [l for l in sfd.split("\n") if l.startswith("+") and not l.startswith("+++")]
    if sfd.count("\n@@ ") != 1 or [l for l in sfd.split("\n") if l.startswith("-") and not l.startswith("---")] \
            or sum(1 for k in EVU if any(f"({k})" in l for l in sf_add)) != 3:
        raise SystemExit("PART H: the switch tool's change is not one added hunk whose show reads Parts E, V and U")
    # the no-drain sentence and the FAILED lead's: the worker reads the assistant-off list as 3767406's does, and its
    # burst lines are the same
    wk = git(repo, "diff", "-U0", base, pin, "--", f"{plugin}/workers/AiReplyWorker.php").decode().split("\n")
    if any(("NoAi" in l or "noAiList" in l or "urst" in l) for l in wk if l[:1] in ("+", "-") and l[:3] not in ("+++", "---")):
        raise SystemExit("PART H: 5.18.109 changes how the worker reads the assistant-off list, or its burst lines")
    # LM's same-file rule (RD18): none of LM_HUNKS' files is in 5.18.109's delta but partL's LM_IN_DELTA (cut 2: F-AC1
    # changes lib/WaAutoReplyService.php outside its masked block, which partL asserts at 3767406 and the pin)
    import partL
    lmb = doc.t[doc.t.index('LM_HUNKS="$(cat <<\'HUNKS\'\n'):].split("\nHUNKS\n", 1)[0]
    lmf = {l.split("|")[0] for l in lmb.split("\n")[1:] if "|" in l}
    if not lmf or sorted(lmf & d109) != sorted(partL.LM_IN_DELTA) or partL.LM_IN_DELTA != ["lib/WaAutoReplyService.php"]:
        raise SystemExit(f"PART H: LM's {len(lmf)} files and 5.18.109's delta meet: {sorted(lmf & d109)}")
    n_lm = len(lmf)
    for f in ("prices.php", "shop.php"):
        p = show(pin, f)
        if "$cacheFile = $dataDir . '/public_prices_cache.json';" not in p or "< 600) {" not in p:
            raise SystemExit(f"PART H: the pin's {f} does not serve the feed from a 10-minute cache")
    # the root scripts and the design the steps name, as the development checkout holds them
    fws, fwp = root("scripts/fw-wording.sh"), root("scripts/fw-wording.php")
    for s in ("asks you to type YES", 'LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"', "--status", "--restore",
              "pgrep -f 'deploy-5\\.18\\.[0-9]+\\.sh'", "fw|fw:[1-9]*|amount:[1-9]*|interim|legacy|absent) ;;",
              "mixed) refuse", "#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/fw-wording.sh",
              'if [ "$STATE" = "fw:$PRICE" ]; then'):
        if s not in fws:
            raise SystemExit(f"PART H: scripts/fw-wording.sh does not hold {s!r}")
    if "in_array($k, ['fw', 'interim', 'legacy', 'absent'], true) || preg_match('/^(fw|amount):[1-9][0-9]*$/', $k)" \
            not in fwp:
        raise SystemExit("PART H: scripts/fw-wording.php does not accept exactly the kinds the wording step prints it for")
    fr, frp = root("scripts/fee-wording-readings.sh"), root("scripts/fee-wording-readings.php")
    pe, pep = root("scripts/part-e-readings.sh"), root("scripts/part-e-readings.php")
    aic, aip = root("scripts/dnb-ai-check.sh"), root("scripts/lib/ai_check.php")
    lg = 'LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"'
    if fr.count(lg) != 1 or pe.count(lg) != 1 or "head('N-FW3 " not in frp or "N-FW6" not in frp \
            or "N-FW7" not in frp or any(f"head('{c} " not in pep for c in ("N-V1", "N-V2", "N-V3")) \
            or "/root/dnb-ai/check-" not in aic or any(c not in aip for c in ("QF-CK1", "QF-CK3", "withheld")):
        raise SystemExit("PART H: the readings and the AI check are not as the steps name them (logs, N-FW3, N-FW6, "
                         "N-FW7, N-V1–N-V3, QF-CK1, QF-CK3)")
    if "set -uo pipefail" not in root("scripts/repair-093.sh"):
        raise SystemExit("PART H: scripts/repair-093.sh, the engineer's repair the FAIL lines name, is not at HEAD")
    sk = show(pin, "tools/seed_knowledge.php")
    for s in ("--refresh-seeded", "'--dry-run'", "--only=", "would be added", "if ($dry) $pdo->rollBack();",
              "SqliteStore::create(getDataDir($root));   // runs migrations", "the correction is reported"):
        if s not in sk:
            raise SystemExit(f"PART H: the pin's seed_knowledge.php does not hold {s!r} (RD37)")
    d81, d80, od = root(DESIGN), root(FWDOC), root("wip/build-5.18.109/owner-decisions.md")
    for s in RD35_WHY + (RD35_HEAD, RVS11_DOC, RVC14, "a staff member's own phone, held only by a staff-only test client",
                         "7–10 days earlier",
              "18 Dec 19:33:49 UTC", "20:18:45 UTC", "20:23:35 UTC", "- **H0 — E (Part E, §Y).**", "- **H0c — V (§Z.1, V1",
              "- **H0b — U (§Z.2), together with Part E", "one fixed reply, \"Needs Reply\" in the Inbox"):
        if s not in d81:
            raise SystemExit(f"PART H: root docs/81 does not hold {s[:60]!r}")
    if "**\"Fees first, then rest (Recommended)\".**" not in od or "O-PAUSE" not in od:
        raise SystemExit("PART H: the owner's decisions of 20 Dec (O-4, O-PAUSE) are not as this part follows them")
    for s in ("4. **The wording:**", "5. **The Knowledge Base, first part:**", "6. **Checks:**",
              "7. `quote_fees_enabled` 1, then `connection_quote_full_enabled` 1", "8. **The Knowledge Base, second part:**",
              "9. Checks:", " off the forms**", "3. **uCRM's quotation template, clause 2.**"):
        if s not in d80:
            raise SystemExit(f"PART H: root docs/80 §FW.3.10 does not hold {s[:60]!r}")
    # root docs/81 §R.6 gives no fault remedy for Parts E, V or U — its one use of "fault" is the repair's rehearsal
    # record — so none is written here (HANDOFF "From partR"); the summary's remedy stays Part QF's (root docs/80)
    r6 = d81[d81.index("### R.6 "):d81.index("### R.3 ")]
    if any(re.search(r"\bfault", l, re.I) and any(k in l for k in EVU + ["Part E", "Part V", "Part U", "Parts E"])
           for l in r6.split("\n")):
        raise SystemExit("PART H: root docs/81 §R.6 now names a fault remedy: read it before wording one")
    # what the earlier parts left (HANDOFF "For partH")
    for s in ("rb_kq() {\n", "owner_cmds() {\n", "rb_qw() {\n", "rb_qw_say() {", "\nkv() { ", "lk_ok() {", "wb_rec() {\n",
              "fw_again() {\n", 'bad093() { MG093_FAIL=$((MG093_FAIL+1));', "PASS=0; FAIL=0; NOTE=0; NOT_YET=0; MG093_FAIL=0\n",
              'WB_A=""', 'FW_OFFFORMS=""', 'LK_AO_ON=""; LK_AO_LINE=""', ctx["fw"]["o15_ids_line"] + "   #"):
        doc.must(s, 1, why=f"partH reads {s.strip()[:40]} (an earlier part's)")
    if ctx["fw"]["o15_ids_line"] != 'FW_O15_IDS="' + ",".join(str(i) for i in ctx["o15_ids"]) + '"':
        raise SystemExit("PART H: FW_O15_IDS is not the derivation's O15 ids")
    if sorted(set(re.findall(r'MG093_SAY="\$\{MG093_SAY:-([a-z]+)\}"', doc.t))) != ["partial", "unread", "wait", "whole"]:
        raise SystemExit("PART H: partMG's MG093_SAY is not wait, unread, whole and partial")
    if sorted(set(re.findall(r"\bMG_SAY=([a-z]+)", doc.t))) != ["na"]:
        raise SystemExit("PART H: MG_SAY is not set to 'na' alone (QD7; partMG)")
    if sorted(ctx["fw"]["for_parth"]) != ["FW_BCD_SAY", "FW_OFFFORMS", "FW_TAG"] \
            or ctx["evu"]["state_keys"][0] != "WB_A":
        raise SystemExit("PART H: partFW's or partEVU's names for this part are not FW_OFFFORMS, FW_BCD_SAY and WB_A")
    mine_vars = sorted(v for v, by in ctx["dv109"]["printed_by"].items() if by.startswith("partH"))
    if mine_vars != sorted(PRINTED):
        raise SystemExit(f"PART H: partDV leaves {mine_vars} for this part, not {sorted(PRINTED)}")
    for v in PRINTED:
        if len(re.findall(rf"(?m)^\s*{v}=\"", doc.t)) != 1 \
                or doc.t.count("$" + v) != (1 if v in ("QF_FEES_ON_CMD", "QF_FULL_ON_CMD") else 0):
            raise SystemExit(f"PART H: {v} is not assigned once, or is printed elsewhere already (partDV)")
    for f in ctx["parth_folder_lines"]:
        doc.must(f + "\n", 1, why="C15: the folder literal partA left for this part")
    sc93 = re.search(r'MIG109_SC="093_price_hi_lead_ask\.sql:(\d+)"', doc.t)
    if not sc93 or ctx["mig109"]["stmts"] < 1 or not ctx["mig109"]["objects"]:
        raise SystemExit("PART H: 093's _schema_checks count, statements or objects are not partMG's")
    sc, stmts, n_obj = sc93.group(1), ctx["mig109"]["stmts"], len(ctx["mig109"]["objects"])
    kb1, kb2 = ctx["dv109"]["kb_only"]
    kb1_rows = ", ".join(kb1[:-1]) + " and " + kb1[-1]
    kb2_rows = ", ".join(kb2[:-1]) + (" and " if len(kb2) > 1 else "") + kb2[-1]
    kb_new = " and ".join(ctx["dv109"]["kb_new_rows"])
    words = {2: "two", 3: "three"}
    if len(LIB_ADDED) not in words:
        raise SystemExit("PART H: the lib classes' count has no word here")
    added_say = f"{n_t} tests, {words[len(LIB_ADDED)]} lib classes and migration 093"
    secs = ", ".join(SECTIONS[:-1]) + " and " + SECTIONS[-1]
    L179 = [l for l in doc.t.split("\n") if l.startswith("#            /root/dnb-5.18.109/lk-key-5.18.109 (mode 0600)")]
    if len(L179) != 1:
        raise SystemExit("PART H: partA's lk key line (S108:179) is not there once (C14)")
    # F-AC1 (root docs/82 §AC.16): every claim the texts below make of it, read off Git (FAC1_*; the review of cut 2,
    # DERIVATION-9): root docs/82's eight places, each deciding by BalanceSign and passing null for a balance not read;
    # no other file but the shadow comparison's (none of the eight) asks BalanceSign, and 3767406 names it nowhere; a
    # negative balance owed and an unread one unknown; the three pages
    # drawing that state and saying not available, an LTE row unknown; 3767406's readers the other way round; the pin's
    # answers keep the signed figure, so a page open since before the copy reads as before, and a reload fetches the
    # support app afresh (its service worker's network first, the same at both); the older auto-reply's hand-over, as 4
    # on its menu, its job call skipped for an unread balance alone (M7), the job 4 keeps — for the field engineer, and
    # the engineer's WhatsApp; the external brain sent the figure, no state (ShopBotPayload the same at both); the tools
    # API's balance_state, its flags read from it and 3767406's without it, and its 0 beside unknown; F-AC1 alone
    # between cut 1 and the pin,
    # no line of it naming a tenant;
    # the account block built from a conversation's account alone, which no PERSONA conversation carries
    import partR

    def fac1_at(c, rows, what):
        for f, s, k in rows:
            if show(c, f).count(s) != k:
                raise SystemExit(f"PART H: {c[:7]}'s {f} does not hold {s[:60]!r} {k} time(s) — {what} would be false")
    if len(FAC1_READERS) != 8 or root("docs/82-uganda-account-answer-design.md").count(FAC1_EIGHT) != 1:
        raise SystemExit("PART H: F-AC1's readers are not root docs/82 §AC.16's eight places — the header and the "
                         "summary say eight")
    for what, rows in FAC1_READERS:
        fac1_at(pin, rows, f"F-AC1's reader ({what})")
    fac1_at(pin, FAC1_ALSO, "the shadow comparison's one sign rule (none of the eight)")
    # none of their files, nor the two pages', compares a balance with zero itself at the pin; 3767406's do (the
    # control: the reading finds something where it must)
    cmp0 = re.compile(r"(?:bal|balance|Balance)[A-Za-z_]*\)? *(?:>|<|>=|<=) *-?0(?:\.0?1)?\b")
    if any(cmp0.search(show(pin, f)) for f in FAC1_FILES + FAC1_FRONT) \
            or not all(cmp0.search(show(base, f)) for f in FAC1_FRONT + ["lib/DishNetTools.php", "tabs/sales/collect_payment.php"]):
        raise SystemExit("PART H: a reader or screen at the pin still compares a balance with zero itself, or the reading "
                         "finds no such comparison at 3767406 — 'read it the right way round' rests on BalanceSign alone")
    if sorted(set(partR._grep_l(repo, pin, plugin, r"BalanceSign::")) - {"lib/BalanceSign.php"}) != FAC1_FILES \
            or partR._grep_l(repo, base, plugin, r"BalanceSign"):
        raise SystemExit("PART H: the pin's files that ask BalanceSign are not FAC1_READERS' (a reader more or gone), or "
                         "3767406 names BalanceSign")
    bsg = show(pin, "lib/BalanceSign.php")
    if bsg.count("return $accountBalance < -self::EPSILON;") != 1 \
            or bsg.count("return $accountBalance === null ? self::UNKNOWN : self::state($accountBalance);") != 1:
        raise SystemExit("PART H: the pin's BalanceSign does not read a negative balance as owed and an unread one as unknown")
    aw = show(pin, "includes/api/api_whatsapp.php")
    hi = [aw.find(s) for s in ("    if ($act === 'wa_crm_client_info') {", "$info['balance_state'] = BalanceSign::stateOf(",
                               "    if ($act === 'wa_customer_360') {", "$result['balance_state'] = BalanceSign::stateOf(")]
    if aw.count("    if ($act === 'wa_crm_client_info') {") != 1 or aw.count("    if ($act === 'wa_customer_360') {") != 1 \
            or min(hi) < 0 or hi != sorted(hi):
        raise SystemExit("PART H: the Inbox API's two states are not wa_crm_client_info's and wa_customer_360's")
    fac1_at(pin, FAC1_SCREENS, "the screens' F-AC1 text")
    fac1_at(base, FAC1_BASE, "'the other way round from 5.18.108'")
    fac1_at(pin, FAC1_RAW, "'a page open since before the copy keeps the old reading'")
    csd = git(repo, "diff", "-U0", base, pin, "--", f"{plugin}/includes/api/api_crm_sync.php").decode().split("\n")
    if [l for l in csd if l.startswith("-") and not l.startswith("---")] \
            or not any("bal_state" in l for l in csd if l.startswith("+")):
        raise SystemExit("PART H: the pin's client index changes a line of 3767406's — its rows' signed bal may be gone")
    swp = show(pin, "pwa/sw.js")
    if sha_at(repo, base, f"{plugin}/pwa/sw.js") != sha_at(repo, pin, f"{plugin}/pwa/sw.js") \
            or swp.count("if (url.searchParams.get('page') === 'pwa' && e.request.method === 'GET') {\n    e.respondWith(\n"
                         "      fetch(e.request).then(res => {") != 1 \
            or swp.count("}).catch(() => caches.match(e.request))") != 1 \
            or "Cache-Control" in _block(show(pin, "includes/routes.php"), "if ($page === 'pwa') {", "exit;"):
        raise SystemExit("PART H: a reload does not fetch the support app afresh (its service worker's network first, no "
                         "cache header on its page) — 'until it is reloaded' would be false")
    fac1_at(pin, FAC1_HAND, "the older auto-reply's hand-over (F-AC11)")
    wap = show(pin, "lib/WaAutoReplyService.php")
    hta = _block(wap, "    private function handToAccounts(array $conv, string $phone, ?string $displayName, string $reply, "
                      "string $alert, bool $fieldJob = true): void", "\n    }\n")
    als = _block(wap, "    private function alertStaff(string $channel, string $phone, string $name, string $context, "
                      "bool $fieldJob = true): void", "\n    }\n")
    jc = [m.start() for m in re.finditer(r"\$this->createCrmJobFor\w+\(\$phone, \$name, \$context, \$channel\);", als)]
    if hta.count("$this->") != 3 or not 0 <= hta.find("'needs_human'") < hta.find("$this->sendReply(") \
            < hta.find("$this->alertStaff('accounts', $phone, $displayName ?? 'Customer', $alert, $fieldJob);") \
            or len(jc) != 1 or als.count("if (") != 1 \
            or not 0 <= als.find("$this->notify->sendAdmin(") < als.find("        if (!$fieldJob) return;") < jc[0] \
            or wap.count("$this->handToAccounts(") != 2 or wap.count("$this->alertStaff(") != 8 \
            or len(re.findall(r"\$this->alertStaff\([^;]*, false\);", wap)) != 0 \
            or show(base, "lib/WaAutoReplyService.php").count(FAC1_MENU4) != 1:
        raise SystemExit("PART H: the older auto-reply's hand-over is not needs_human, the reply and one accounts alert "
                         "that skips the uCRM job only for an unread balance (4 keeps it), as 3767406's menu 4 alerted")
    # the job alertStaff tries (its function is named for the engineer, whose name is written nowhere here): one
    # function, its docblock naming the field engineer and a WhatsApp; it posts the job with an assignee, then sends
    # the engineer a WhatsApp
    jh = re.findall(r"\n    private function (createCrmJobFor\w+)\(\n", wap)
    jb = _block(wap, f"    private function {jh[0]}(\n", "\n    }\n") if len(jh) == 1 else ""
    jd = re.findall(r"     \* Create a UCRM scheduling job and assign to \w+ \(field engineer\)\.\n"
                    r"     \* Also notifies \w+ on WhatsApp\.\n(?:     \*[^\n]*\n)*     \*/\n    private function "
                    r"createCrmJobFor\w+\(\n", wap)
    jw = [m.start() for m in re.finditer(r"\$this->notify->sendVia\('support', \$\w+Phone, \$msg, "
                                         r"'wa_job_assigned_\w+', \[\]\);", jb)]
    if len(jd) != 1 or jb.count("'assignedUserId' => $") != 1 \
            or jb.count("$newJob = $crm->post('scheduling/jobs', $jobPayload);") != 1 or len(jw) != 1 \
            or jb.index("$newJob = $crm->post('scheduling/jobs', $jobPayload);") > jw[0]:
        raise SystemExit("PART H: the job 4's alert tries is not one for the field engineer, posted "
                         "with an assignee and then sent to the engineer on WhatsApp — the header would be false")
    sbp = show(pin, "lib/ShopBotPayload.php")
    awp = show(pin, "workers/AiReplyWorker.php")
    if sha_at(repo, base, f"{plugin}/lib/ShopBotPayload.php") != sha_at(repo, pin, f"{plugin}/lib/ShopBotPayload.php") \
            or "balance_state" in sbp or sbp.count("        'account'            => ['balance', ") != 1 \
            or sbp.count("if (isset($acct['balance'])) $a['balance'] = self::num($acct['balance']);") != 1 \
            or awp.count("        if (trim((string)($this->config['shopbot_ai_url'] ?? '')) !== '') {") != 1 \
            or awp.count("ShopBotPayload::project($context)") < 1:
        raise SystemExit("PART H: the external brain is not sent the balance figure alone, by the same ShopBotPayload at "
                         "both commits, behind shopbot_ai_url — 'where shopbot_ai_url is unset' would be false")
    dtp = show(pin, "lib/DishNetTools.php")
    if [dtp.count(s) for s in ("'owes'         => $state === BalanceSign::OWES,",
                               "'in_credit'    => $state === BalanceSign::IN_CREDIT,", "'balance_state' => $state,")] \
            != [1, 1, 1] or "balance_state" in show(base, "lib/DishNetTools.php"):
        raise SystemExit("PART H: the tools API's account does not gain balance_state with its owes and in_credit flags "
                         "read from it — the header would be false")
    if dtp.count("$balance = $live ?? 0.0;") != 1 or dtp.count("'balance'      => $balance,") != 1 \
            or show(pin, "SAFETY.md").count("- **`getAccount` keeps `'balance' => 0.0` beside `balance_state` unknown") != 1:
        raise SystemExit("PART H: the tools API's account does not keep a balance of 0 beside an unknown state, or "
                         "SAFETY.md's known limits do not say so")
    if git(repo, "rev-parse", CUT1 + "^").decode().strip() != base:
        raise SystemExit("PART H: CUT1 is not one commit on 3767406 — it is not cut 1")
    c1 = ["--", plugin, f":!{plugin}/tests", f":!{plugin}/SAFETY.md"]
    c1n = sorted(p[len(plugin) + 1:] for p in git(repo, "diff", "--name-only", CUT1, pin, *c1).decode().split())
    c1d = [l for l in git(repo, "diff", "-U0", CUT1, pin, *c1).decode().split("\n")
           if l[:1] in ("+", "-") and not l.startswith(("+++", "---"))]
    if c1n != sorted(set(FAC1_FILES) | set(FAC1_FRONT) | {"lib/BalanceSign.php", "lib/UcrmCustomerDataGateway.php"}) \
            or any(re.search(r"tenant|uganda|staffjobsgate|south", l, re.I) for l in c1d) \
            or show(pin, "SAFETY.md").count("South Sudan runs exactly as before but for F-AC1's eight balance readers") != 1 \
            or show(pin, "SAFETY.md").count("F-AC1 is not tenant-gated, so South Sudan takes this release only\n  after "
                                            "N-AC18 has read its sign on that server") != 1:
        raise SystemExit("PART H: cut 1 to the pin is not F-AC1's files alone, a line of F-AC1 names a tenant, or "
                         "SAFETY.md does not say South Sudan changes only by it and takes it only after N-AC18 — 'not "
                         "tenant-gated' would be false")
    pba = _block(doc.t, "PERSONA_PHP=\"$(cat <<'PHP'\n", "\nPHP\n")
    brp = show(pin, "lib/DishNetAiBrain.php")
    if pba.count('"account"') != 2 or pba.count('"account" => ["channel" => "account"] + $support,') != 1 \
            or "'account'" in pba or brp.count(FAC1_ACCT) != 1 or brp.count("ACCOUNT:") != 1:
        raise SystemExit("PART H: a PERSONA conversation carries an account, or the pin's prompt builds its account block "
                         "otherwise — 'none builds the account block' would be false")
    mine = []   # every text this part writes, for the rules over its own words

    def w(s):
        mine.append(s)
        return s
    # ── H1: the title and 5.18.109's paragraph (root docs/81 §R.6.2; RD23) ──
    title = para(w(
        "deploy-5.18.109.sh — on Uganda, Part FW's quotation tax line and the support product it withholds, and "
        "F-AC1's balance sign, from the copy; O15's plan list once the owner sets it; Parts E, V and U built and off; "
        "migration 093 — plugin 5.18.109, Uganda; root docs/80 and root docs/81, 19–20 Dec, and root docs/82 §AC.16, "
        "28 Dec — over 5.18.108 (live), every switch of the sales follow-up "
        "kept exactly as found and nothing written; or roll it back to 5.18.108, nothing written, after Part QF's two "
        "switches and Parts E, V and U's three are off where they read on (root docs/81 §R.6 RD19)."), first="# ", cont="# ")
    release = para(w(
        "5.18.109 (root docs/80; root docs/81 §R.6.2): in force from the copy, with no switch, on Uganda — Part FW: the "
        "quotation's tax line (QuoteTaxLine::TEXT) and the code defaults say all prices are inclusive of all taxes and "
        "name no tax office; the support product Part FW withholds leaves the assistant's lists, the public price feed "
        "(up to 10 minutes later: its cache, public_prices_cache.json), the shop, the tools API and the hardware import; "
        "the follow-up scan strips the plugin's own earlier tax sentences before it looks for an escalation word, so the "
        "enquiry follow-ups the old wording closed (about 300 a month, root docs/80 §FW.5.2) become due again; and the "
        "prompt's two Uganda edits; and, from the copy too, with no switch and on both tenants, F-AC1 (root docs/82 §AC.16): the "
        "eight places that read a uCRM client's balance read it the right way round — on this uCRM a negative balance is "
        "owed — and a balance uCRM could not give is shown as not available, never as clear (F-AC11): on the older "
        "WhatsApp auto-reply the chat is handed to the accounts team (needs_human and one staff alert to that team "
        "only: unlike 4 chosen from its menu, which also tries to open a uCRM job for the field engineer and to send "
        "the engineer a WhatsApp, it opens no job — the owner's answer of 28 Dec), and the tools API's account answer "
        "gains balance_state, its owes and in_credit flags now read from it, but still carries a balance of 0 beside "
        "balance_state unknown (SAFETY.md, known limits); the external brain, where shopbot_ai_url is set, is sent "
        "the balance figure as before and no balance_state. O15 leaves "
        "the uCRM plans "
        "ai_plan_exclude_ids lists out of the assistant's prices, "
        "and does nothing while that key is absent. Built and OFF, each its own switch until the owner's own step after a "
        "PASSED --after-only (root docs/81 §R.6 RD22): existing_customer_enabled (Part E: one fixed reply to an existing "
        "customer, then staff), customer_standing_enabled (Part U: a customer's standing in the assistant's prompt, a "
        "former customer welcomed back on the sales lines) and winback_ended_enabled (Part V: win-back to services uCRM "
        "ended 7–10 days earlier) — while it is off, win-back makes no uCRM request at all, where 5.18.108's asks uCRM "
        "each day for status 3, else 5. Part QF's two switches, quote_fees_enabled and connection_quote_full_enabled, "
        "stay off — its switch-on is suspended (root docs/77 §QF.15.9) — and are 5.18.109's too. K, Q and W.1 "
        "(quoted_no_prices_enabled, connection_quote_enabled, ai_burst_merge_enabled), on since 30 Nov–1 Dec, are "
        "5.18.109's too, unchanged, kept as found and never judged. South Sudan's code changes only by F-AC1, which is not "
        "tenant-gated: South Sudan takes 5.18.109 only after N-AC18 has read its sign on that server (root docs/82 "
        "§AC.16). ONE MIGRATION, 093: additive, "
        "read by nothing in this release, applied by the plugin's own runner at the copy's first boot (MG-G1, MG-CA1, "
        "MG-CA2, R7). The live tax texts hold O-9's sentence with the fee's amount; the owner's scripts/fw-wording.sh "
        "writes Part FW's, the amount read from uCRM, after the deploy (O-10). The new log lines carry no phone number, "
        "name, price or amount (root docs/81 §R.6.4). THIS SCRIPT WRITES NOTHING, AND NEITHER DOES ITS ROLLBACK: it "
        "writes no setting, keeps every key of the sales follow-up's ladder as found, runs neither the switch tool's on, "
        "off, skip, set or erase nor scripts/sales-followup.sh, runs no wording script, changes nothing in uCRM, and "
        "refuses (NS-G1 and EVU-G1, and NS-B1 and EVU-B1 after DEPLOY is typed) while one of the five switches — "
        "quote_fees_enabled, connection_quote_full_enabled, existing_customer_enabled, winback_ended_enabled, "
        "customer_standing_enabled — reads on in any of the four places their readers read, and (FW-G1 e) unless the "
        "owner types NOTAGGED or LISTED. Files, against 3767406: "
        f"{n_mod} changed, {n_a} added — {n_pin} (the added ones {added_say})."))
    doc.lines_between("# deploy-5.18.108.sh — on Uganda, the AI quotation carries the staff summary's fields", "#            classes).",
                      title + "\n#\n" + release, why="H1: the title and 5.18.109's paragraph")

    # ── H2: the cash sheet's QC-RB2; the ids the log carries; uCRM read with GETs only (root docs/81 §R.6.4) ──
    doc.sub("only, nothing for the rollback to quote by hand — 5.18.107, put back, handles each exactly as 5.18.108\n#            does,",
            "only, nothing for the rollback to quote by hand — 5.18.108, put back, handles each exactly as 5.18.109\n#            does,",
            why="H2: the cash sheet's QC-RB2")
    doc.sub("#            chart of accounts), uCRM's organization ids, the id of one uCRM client attribute (QL-N1) and, since\n"
            "#            5.18.108, the ids of the uCRM service plans marked archived (root docs/77 §QF.15.3 QD18); the one kind\n",
            w("#            chart of accounts), uCRM's organization ids, the id of one uCRM client attribute (QL-N1), since\n"
              "#            5.18.108 the ids of the uCRM service plans read archived (SA-G1's notes) and, since 5.18.109, the\n"
              "#            uCRM plan ids ai_plan_exclude_ids lists (O15-CA1, and the owner's step that sets them; root docs/81\n"
              "#            §R.6.5 RD38); the one kind\n"), why="H2: the uCRM ids in the log: the archived plans and O15's")
    doc.sub("#            uCRM — no quote, no client, no product, no plan, no surcharge, no attribute. No key is ever set by these\n"
            "#            checks —\n",
            w("#            uCRM — no quote, no client, no product, no plan, no attribute. No key is ever set by these checks —\n"),
            why="H2: nothing created in uCRM (RD23: no surcharge text)")
    doc.sub("#            ucrm_quote_organization_id and wa_inbox_roles included — and this script writes no key, nor does its\n"
            "#            rollback (root docs/77 §QF.15.4). The archived plans (SA-G1, SA-CA1; QD18) are read from the rows those\n"
            "#            GETs return:\n#            no request is added for them.\n",
            w("#            ucrm_quote_organization_id and wa_inbox_roles included — and this script writes no key, nor does its\n"
              "#            rollback (root docs/81 §R.6.4). The archived plans (SA-G1, SA-CA1), the product rows (FW-G1, FW-CA1)\n"
              "#            and the plan rows (O15-CA1) are read from the rows those GETs return: no request is added for them\n"
              "#            (root docs/81 §R.6 RD11; §R.6.5 RD28).\n"), why="H2: no key written; the rows the new checks read")

    # ── H3: 5.18.109'S OWN CHECKS, and 5.18.105's paragraph around partA's lk key line (C14) ──
    own = para(w(
        f"{OWN_HEAD} MIGRATION 093 (A0, MG; RD5, RD27, RD35), 5.18.107's first-apply checks revived: A0 requires exactly "
        "one added migration, 093, never modified, at its sha256 and md5, and 089–092 held at the pin. MG-G1, stage A "
        "(and so --check and --redeploy), on QF-G1's copy, accepts two states only — 092 last and 093 absent (a first "
        f"deploy), or 093 present and whole: its checksum, its _schema_checks row at {sc} of {sc}, its {n_obj} objects "
        "and its column as the pin's 093 makes them on :memory: after 017 (a redeploy, which a rollback leaves) — and "
        "refuses 094, a partial 093 or anything else, nothing changed — naming the engineer's repair "
        "(scripts/repair-093.sh) for the one shape it repairs, and otherwise that no tool of this release repairs the "
        "book; a reading that did not answer is refused as NOT ESTABLISHED. QF-G2's one trial through the pin's "
        "runner reads 093 applied, "
        f"{stmts} statements and {sc} of {sc} (a first deploy), or none pending (a redeploy), with neg093, on a copy of "
        "its own, its negative control; NA-G1 on QF-G2's trial copy through the pin's code. After the copy MG-CA1 waits "
        "up to 60 s, read-only, for 093 in the live ledger, then reads one fresh copy through the installed code (092 "
        "whole, 093 whole where the wait saw it), and NA-CA1 reads the assistant-off list (092) as the worker does, with "
        "its controls on a throwaway copy; MG-CA2 judges 093's OK line in migration.log, and its PARTIAL line where MG-CA1 "
        "did not read 093 whole in the same run — a FAIL where MG-CA1 read it not whole or the line can only be this "
        "run's boot's, history where MG-G1 read 093 whole at stage A, NOT ESTABLISHED in --after-only otherwise; "
        "R7 (db_mig109) "
        "reads 093 added to the ledger on a first deploy and the ledger the same on a redeploy, loose either in "
        "--after-only; LK-CA2 accepts exactly 093's row added where MG-G1 read it absent. A failure of 093's checks is "
        "counted apart (MG093_FAIL): nothing 5.18.109 ships reads 093, so none stops a reply, and a failure of 093's "
        f"checks alone is the verdict {RD35_V}, never a rollback (RD35). THE SWITCHES (NS, EVU; RD7, RD8, RD9): "
        "NS-G1, stage A (and so --check and --redeploy), on LK-G1's reading, and NS-B1 after DEPLOY is typed, on LK-B1's "
        "— quote_fees_enabled and connection_quote_full_enabled, in the four places their readers read "
        "(<plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and its store row), each against the "
        "off values, with its positive control in the same reading: NO-GO while either reads on, naming the places; the "
        "refusal describes the remedy, 5.18.108's own off pair, connection_quote_full_enabled first (its set_config "
        "manages both), and prints no command. "
        "EVU-G1 and EVU-B1 the same for existing_customer_enabled, winback_ended_enabled and customer_standing_enabled: "
        "5.18.108's set_config refuses all eight new keys, so on a first deploy only a generic writer can have set one, "
        "and the remedy printed is 5.18.109's own set_config from the pin's git archive, value 0, run as the book's "
        "owner in a folder of its own in the container's /tmp, removed after (RVC-4) — a switch on in "
        "<plugin>/data/config.json or <data>/config.json is not cleared by set_config: send the log file first. EVU-N1 "
        "reports the other five new keys (Part E's four settings and ai_plan_exclude_ids), never judged. K's, Q's and "
        "W.1's switches are reported as found, never judged. LK's map gains the eight new keys (RD10). FW-G1 (RD12, "
        "RD28, RD40), stage A, read-only, notes in counts and fixed words: (a) the three tax texts by class, never the "
        "amount; (b) the support product Part FW withholds — present, archived or absent, kept off the forms or not; "
        "(c) the standard quotation records carrying a kit, the kit's one-time fee and that product; (d) an active "
        "hardware row named like it, on a copy; and (e), after GO and before DEPLOY is typed, the \"No Auto Reply\" "
        "question: the owner types NOTAGGED where no uCRM client carries the tag, or LISTED once every tagged client's "
        "WhatsApp numbers are on \"Numbers the assistant never answers\" — anything else is NO-GO, nothing changed; "
        "--check says it will be asked. WB-N1 (RD13, RD33): today's win-back on QF-G1's copy — its claims in the last "
        "45 days and the ledger's winback rows in the last 60, counts, a table absent or a ledger off said in words, "
        "with a planted control — in capitals where it reads sending: 5.18.108's win-back stops for good at the copy, "
        "so Part V's switch-on (H0c) is printed right after a PASSED deploy; the counts go to the state file. FW-N1 "
        "(RD14): followup_auto_send as the workers read it, beside the enquiry follow-ups Part FW's strip makes due "
        "again. SA (RD11): the settings text v10 or not, a plain note; StaffJobsGate; the archived plans, SA-G1 a note "
        "in capitals where one carries a name Part Q's catalogue gives a kit — never a refusal, since the archived-plan "
        "skip is live under 3767406; QF-N5's slow_jobs as 5.18.108 left it. AFTER THE COPY (RD15, RD16, RD18, RD30, "
        "RD34): SA-CA1 on the same rows; EVU-CA1 — the three switches off (absent or 0) in the four places, through "
        "the installed code and in the installed tool's show, Part E's line as stage A's, "
        "ExistingCustomer::LIVE_STATUSES [1, 3] — and, in --after-only, each switch's three readers agreeing, EVU-ON "
        "where one reads on; SC-CA1, set_config's refusals on throwaway data folders, saving nothing; FW-CA1, the "
        "withhold through every reader on stage A's rows and planted controls, the fee as its own line, the new tax "
        "line in each printer, the code defaults and the strip both ways; O15-CA1, planted plan ids dropped and kept, "
        "and where ai_plan_exclude_ids is set, each id named against the two the owner confirmed and matched against "
        "Part Q's kit plans (a match is a FAIL, with its clearing command); ME-CA1, master's own record (PASS, FAIL or "
        "NOT YET — in --after-only exit status 3, which withholds PASSED and the owner's steps); ME-CA2 on ai_reply, "
        "inbound_mail and customer_reminders, FAIL-only; LM-CA2 as 5.18.108 left it; AC-CA2 comparing identical "
        "webhook.php files (RD17); A10 and R16 apply Part FW's two declared prompt replacements to the base's prompts "
        "first (RD16). THE ROLLBACK (RB109; RD19–RD21, RD31, RD39): before ROLLBACK is typed, rb_pre109 — LK-RB0; the "
        "five switches, and in capitals, where one reads on or cannot be read, its off command, "
        "connection_quote_full_enabled first, each your own command, alone, never run by it; the three tax texts by "
        "class, never a value — Part FW's sentence (with the amount or without), O-9's or the interim one, as one text, "
        "is true under 5.18.108's live block, nothing to restore (O-PAUSE); the settings text; the open YES windows, a "
        "count; and, printed alone, what a rollback changes (RD20). No drain: 3767406 runs the same burst code. The "
        "rollback writes nothing. After the put-back, RB109 — master, LK-RB1, LM-RB1, the five switches again (a QF "
        "switch left on with 5.18.108's own off pair; one of Parts E, V and U with the repair from the pin's git "
        "archive), the tax texts again by class, no wording restore. What 5.18.108 added (root docs/77 §QF.15) is "
        "carried and re-pointed — NS-G1 and NS-B1 on Part QF's pair, SA-G1 (a note now) and SA-CA1, ME-CA2's reading, "
        "LM-CA2's, AC-CA2's comparison; its wording restore, the git-archive repair for Part QF's pair and SA-G1's "
        "refusal are retired (RD7, RD11, RD39)."))
    doc.lines_between("#   5.18.108'S OWN CHECKS (root docs/77 §QF.15).",
                      "#            MG-CA1's wait, MG-CA2, the one-row _schema_checks acceptance — and the drain are retired (QD5, QD15).",
                      own, why="H3: 5.18.109's own checks")
    p105a = para(w(
        "5.18.105'S CHECKS, CARRIED (root docs/74 §H.4, §H.5; root docs/75 §L.3, §L.6; root docs/76 §T.2, §T.4; root "
        "docs/77 §QF.15.3 QD12, QD21; root docs/81 §R.6 RD10): THE LADDER KEPT AS FOUND (LK). LK-G1, stage A: the "
        "ladder's keys — SalesFollowupLadder::allKeys() and settingKeys(), since 5.18.107 K's and Q's keys and texts, "
        "since 5.18.108 Part QF's two switches, its three settings, ai_fact_kit_taxes and ai_fact_prices, and since "
        "5.18.109 the eight keys it adds (Parts E, V and U's switches, Part E's four settings and ai_plan_exclude_ids) "
        "— read read-only in four places (<data>/kyc_config.json, its store row, <plugin>/data/config.json, "
        "<data>/config.json): NO-GO only where a place cannot be read, or an allKeys() key is held by a config.json (the "
        "tool's off would read back FAIL key_outside_overrides); never for a key that is on — a note gives the steps on "
        "and skipped, the ledger, the counts per place, every key where file and store disagree; NS-G1 judges Part QF's "
        "two switches on it, and EVU-G1 Parts E, V and U's three. LK-B1, after DEPLOY and before the copy: the same "
        "reading, equal key by key and place by place, or NO-GO and nothing is copied (\"the switch tool was run "
        "meanwhile\"). LK-CA1 after the copy: equal to LK-B1's (FAIL otherwise); LK-CA2: no table's rows fell "
        "(quote_followup_state over its rows not list_last:%, wa_no_ai's among them), _schema_checks exactly as before "
        "— or with exactly 093's row added where MG-G1 read 093 absent — the four jobs' schedule entries kept; LK-ON: "
        "each step on, the installed tool's --check against the pin's at stage A (PASS then FAIL now is a FAIL); LK-AO "
        "in --after-only, against the deploy's map, a note — the owner's settings since the deploy named as changes. "
        "Each key's value is a 16-hex HMAC under a key kept in"))
    if not p105a.endswith(" a key kept in"):
        raise SystemExit("PART H: 5.18.105's paragraph does not end its first half where partA's line 179 goes on")
    doc.lines_between("#   5.18.105'S CHECKS, CARRIED (root docs/74 §H.4, §H.5;",
                      "#            named as changes since the deploy. Each key's value is a 16-hex HMAC under a key kept in",
                      p105a, why="H3: 5.18.105's paragraph, its first half (before partA's S108:179)")
    p105b = para(w(
        "in the log. THE MASKED LINES (LM), 5.18.105's, still holding: LM-G1, stage A: in the pin's files from Git, in "
        "3767406's and as installed, each of 5.18.105's blocks (one per hunk, from Git, markers aside; counted as blocks "
        "of lines by sha256 — this script carries no source text) once and its old block nowhere, the control fixed on "
        f"994d660 (5.18.104's release commit, before the lines were masked) — of its {n_lm} files 5.18.109 changes "
        "only lib/WaAutoReplyService.php, for F-AC1, outside its masked block, which reads the same at 3767406 and the "
        "pin (root docs/81 §R.6 RD18); LM-G2: the on-chase precondition's two strings once each in the pin's "
        "evo_webhook.php; LM-CA1 the same on the installed files; LM-CA2 the PHP log's old-form opt-out lines 60 s or "
        "more after the copy (0, else FAIL) and the sinks' records with a run of 9 or more digits since then (a note), "
        "received_at read and zone-less stamps read in the plugin's zone, with a positive control; LM-ON in "
        "--after-only; LM-RB1 after a rollback to 3767406: the masked form still there."), first=CONT)
    doc.lines_between("#            in the log. THE MASKED LINES (LM), 5.18.105's, still holding:",
                      "#            --after-only; LM-RB1 after a rollback to 771a3c1: the masked form still there.",
                      p105b, why="H3: 5.18.105's paragraph, its second half (after partA's S108:179)")
    doc.must(p105a + "\n" + L179[0] + "\n" + p105b + "\n", 1, why="C14: partA's line 179 untouched, between the halves")
    doc.sub("(\"they continue under 771a3c1\n#            as their switches say\").",
            "(\"they continue under 3767406\n#            as their switches say\").", why="H3: 5.18.104's carried: RB notes")

    # ── H4: QC-RB1 and QC-RB2 after a rollback (RD4; RVC-14) ──
    doc.lines_between("#            id 0 in the cart. After a rollback: QC-RB1, re-pointed to 5.18.108 (root docs/77 §QF.15.1): no file 771a3c1",
                      "#            own card says so).",
        para(w("id 0 in the cart. After a rollback: QC-RB1, re-pointed to 5.18.109 (root docs/81 §R.6 RD4): no file "
             f"3767406 tracks names one of the {n_a} files 5.18.109 adds — their basenames, read off Git, none part of "
             "another and none naming a 3767406 file, so none qualified — every file 3767406 tracks swept, data/ aside, "
             f"beside its control on the pin ({ctx['qc_rb1_control']}); and what reaches them is said: the new test "
             "sections by 3767406's test glob and tests/test_balance_sign.php by its tests/run.sh glob, tests only; the "
             "three lib classes required by nothing in 3767406; 093 "
             f"reached by 3767406's runner glob (MigrationRunner's migrations/ glob), and {RVC14} (root docs/81 §R.6.5 "
             "RVC-14); and the table ucrm_catalogue counted, 5.18.103's own; QC-RB2 the web-direct applications with no "
             "quotation, counted, their ids on the sheet (a note: the rollback changes none of them — 5.18.108, put "
             "back, handles each exactly as 5.18.109 does, with the same KycService and UcrmQuoteLines: retried by its "
             "uCRM ids, Make the quotation where its Orders card offers it; an admin quotes one in uCRM by hand only "
             "where its own card says so)."), first=CONT), why="H4: QC-RB1 and QC-RB2 (RVC-14)")

    # ── H5: QL, the catalogue's rollback, QS, TN, Q, 5.18.98, ECO Bank, the tests, P0 ──
    doc.sub("against 5.18.107's code (its UcrmQuoteLines and UcrmQuoteLinks\n#            5.18.103's byte for byte): with the switch off 5.18.107 quotes,",
            "against 5.18.108's code (its UcrmQuoteLines and UcrmQuoteLinks\n#            5.18.103's byte for byte): with the switch off 5.18.108 quotes,",
            why="H5: QL")
    doc.lines_between("#   A ROLLBACK TO 5.18.107 LEAVES THE uCRM CATALOGUE AS IT IS;",
                      "#            put-back, which counts nothing, runs no switch tool and writes no setting.",
        para(w("A ROLLBACK TO 5.18.108 LEAVES THE uCRM CATALOGUE AS IT IS; IT COUNTS THE WEB-DIRECT APPLICATIONS FOR THE "
             "RECORD (docs/72 §G.8, G-10). 5.18.109 keeps the catalogue's code and its screen byte for byte — "
             "lib/UcrmCatalogue.php, UcrmQuoteLines, QuoteOrganization, KycService and the uCRM catalogue screen — so "
             "the put-back copies the same code; its settings and its switch stay in the store as an admin left them, "
             "read by 5.18.108 as before. A web-direct application is handled by 5.18.108's own rules — KycService "
             "retries it by its uCRM ids, its Orders card offers Make the quotation where that applies — exactly as by "
             "5.18.109's, so the rollback leaves none to quote in uCRM by hand. --rollback counts those with no "
             "quotation in stage A and again after the rollback, on a copy of the book, read-only (QC-RB2: counts in the "
             "log, their ids on the sheet) — a note, never a refusal; so does the deploy's own automatic rollback (V1), "
             "after it. When V1's rollback does not verify, its stop says the rollback did not complete — 5.18.109 may "
             "still serve, or some installed files may already be 5.18.108's — and prints the put-back paragraph and "
             "5.18.108's by-hand put-back, which counts nothing, runs no switch tool and writes no setting.")),
        why="H5: the catalogue's rollback")
    doc.lines_between("#   5.18.101'S CHECKS, CARRIED (QS, \"quotation sign-off\"),", "#            771a3c1 tracks names them.",
        para(w("5.18.101'S CHECKS, CARRIED (QS, \"quotation sign-off\"), each reading webhook.php as TEXT, counting "
             "whole lines: the new line (the owner's wording for Uganda, the old line otherwise, behind $ugPlans !== "
             "false), the old line on its own, the old phrase anywhere, and the line that sets the gate ($ugPlans from "
             "whQuoteIsUganda()). 5.18.102 and 5.18.103 keep webhook.php byte for byte (docs/71 §L.4, docs/72 §G.12), "
             "5.18.104 adds only P7's 18 lines in whQuotationEmail (root docs/73 §H.5.8.2), 5.18.105 changes only its "
             "log lines (LM), 5.18.106 and 5.18.107 do not change it, 5.18.108 changes it elsewhere — whQuoteFees, which "
             "it adds, and the staff summary's monthly figures, under quote_fees_enabled (root docs/77 §QF.5) — and "
             "5.18.109 does not change it: none of them the sign-off line, its old phrase or its gate, so every reading "
             "is 5.18.101's line. Refusal before the copy: QS-G1 the pin's webhook.php from Git and the installed one "
             "each hold the new line once, the old line nowhere on its own, the old phrase only inside the new line, and "
             "the gate once. After the copy: QS-CA1 the installed webhook.php reads the same. After a rollback (RB): the "
             "same, unchanged. Each reading has its negative control: 5.18.100's webhook.php (8ff469f), which must read "
             "the old line once and the new line nowhere — a reader that could not tell the two apart would pass "
             "anything. Whether this server sees the new line is Q-G2's question — the tenant is Uganda through the "
             "installed code on a copy — the gate's own rule (TenantProfile::current()->id()). By the sha256 pinned "
             f"here, Q-CA1 reads every file 5.18.109 changes or adds (its {n_pin}, as the pin has them); Q-G1 before the "
             f"copy, and RB after a rollback, read every file it changes ({n_mod}), as 5.18.108 has them; all three read "
             f"the {n_k} files of 5.18.108 it must not touch — lib/QuoteOrganization.php, lib/TenantProfile.php, "
             "lib/UcrmQuoteLinks.php, lib/UcrmQuoteLines.php, lib/UcrmCatalogue.php, cron_quote_wa.php, post_kyc.php, "
             "lib/SalesFollowupChecks.php, the uCRM catalogue screen, webhook.php and the ladder among them "
             "(lib/QuoteTaxLine.php, tools/sales_followup.php, lib/PublicPriceFeed.php and tools/set_config.php are among "
             f"the {n_mod} it changes). The {n_a} files it adds ({added_say}) have no 5.18.108 form: BR1 counts any left "
             "on disk, and QC-RB1 shows that no file 3767406 tracks names them.")), why="H5: QS, with Q-CA1's and Q-G1's counts")
    doc.subs([
        ("#   5.18.100'S CHECKS, CARRIED, AGAINST 5.18.107'S CODE (TN, \"technician number\").",
         "#   5.18.100'S CHECKS, CARRIED, AGAINST 5.18.108'S CODE (TN, \"technician number\")."),
        ("5.18.100's rule, which 5.18.101 through 5.18.108 do not change:", "5.18.100's rule, which 5.18.101 through 5.18.109 do not change:"),
        ("the owner rule 5.18.100's, as 5.18.107 installs it, as text and on a copy, and the\n"
         "#            numbers a technician owns counted — they keep their owner and work under 5.18.107 as before.",
         "the owner rule 5.18.100's, as 5.18.108 installs it, as text and on a copy, and the\n"
         "#            numbers a technician owns counted — they keep their owner and work under 5.18.108 as before."),
        ("#   5.18.99'S CHECKS, CARRIED, AGAINST 5.18.107'S CODE.", "#   5.18.99'S CHECKS, CARRIED, AGAINST 5.18.108'S CODE."),
        ("live plugin is 5.18.107 — the version, every file 5.18.108 changes (41) by 771a3c1's sha256 (pinned here),\n"
         "#            and the 5.18.107 files 5.18.108 must not touch (492) by theirs,",
         f"live plugin is 5.18.108 — the version, every file 5.18.109 changes ({n_mod}) by 3767406's sha256 (pinned here),\n"
         f"#            and the 5.18.108 files 5.18.109 must not touch ({n_k}) by theirs,"),
        ("Q-CA1 the installed files are release/5.18.108's by the sha256\n#            pinned here, the 5.18.107 files it must not touch 5.18.107's,",
         "Q-CA1 the installed files are release/5.18.109's by the sha256\n#            pinned here, the 5.18.108 files it must not touch 5.18.108's,"),
        ("#   5.18.98'S CHECKS, CARRIED, AGAINST 5.18.107'S CODE. Its copy checks C1–C5, on ONE VACUUM INTO copy, 5.18.107's code and\n"
         "#            5.18.108's from Git (A23), then 5.18.107's from Git and the installed (CA2):",
         "#   5.18.98'S CHECKS, CARRIED, AGAINST 5.18.108'S CODE. Its copy checks C1–C5, on ONE VACUUM INTO copy, 5.18.108's code and\n"
         "#            5.18.109's from Git (A23), then 5.18.108's from Git and the installed (CA2):"),
        ("5.18.107 (771a3c1), every file it tracks byte for byte;", "5.18.108 (3767406), every file it tracks byte for byte;"),
        ("BK1 cash in hand under the installed 5.18.107\n#            and under the pin,", "BK1 cash in hand under the installed 5.18.108\n#            and under the pin,"),
        ("books (A24, R26), 5.18.107's code against 5.18.108's, both with the gate;", "books (A24, R26), 5.18.108's code against 5.18.109's, both with the gate;"),
        ("own configuration, as 5.18.107's code and 5.18.108's both read it,", "own configuration, as 5.18.108's code and 5.18.109's both read it,"),
    ], why="H5: the carried paragraphs' live release and counts")
    tests_new = para(w(
        f"R23a–R23g; after a rollback, RB). 5.18.109's own tests (its sections under tests/quote_followup/ — {secs} — "
        f"each with its mutants_ file, {ctx['qc_rb1_control']} and tests/fixtures/fw_prompt.php), 5.18.108's (its "
        f"sections under tests/quote_followup/ — {', '.join(SECTIONS_108[:-1])} and {SECTIONS_108[-1]} — with "
        "mutants_QF.php, tests/fixtures/r108_revert.php and section QF of tests/test_quote_summary.php), 5.18.107's (its "
        "sections under tests/quote_followup/ and tests/catalogue_direct/, their weakened copies and drivers, and "
        "tests/fixtures/r107_revert.php), 5.18.106's"), first=CONT)
    doc.lines_between("#            R23a–R23g; after a rollback, RB). 5.18.108's own tests", "#            tests/fixtures/r107_revert.php), 5.18.106's",
                      tests_new, why="H5: the tests sentence")
    # ── H6: the switches paragraph, the commit, the live release (root docs/81 §R.6.4; RD5, RD23) ──
    if git(repo, "rev-parse", pin + "^").decode().strip() != base:
        raise SystemExit("PART H: the pin's parent is not 3767406 (the commit paragraph says it is)")
    doc.lines_between("#   THE SALESPERSON PILOT, THE SWITCHES AND 5.18.94'S DOCUMENTS STAY EXACTLY AS THEY ARE",
                      "#            plugin WhatsApps every new quote to its customer.",
        para(w("THE SALESPERSON PILOT, THE SWITCHES AND 5.18.94'S DOCUMENTS STAY EXACTLY AS THEY ARE — read as found, "
             "required unchanged by the run, never set (A5, A5b, A8–A11, A17, A18, A21, V3–V3j, R2–R22, RB), as in "
             "5.18.102; bank_screen_enabled among them (V3j), which must also read ON; the channel registry's rows among "
             "them (R11). This script sets nothing, and neither does its rollback (root docs/81 §R.6.4). No switch tool "
             "runs, so V3g fails on any change of an ai_, evo_, openai_ or claude_ key, and the sales follow-up's keys are "
             "LK's — kept as found (LK-B1, LK-CA1, LK-RB1). Do not use the Salesperson numbers card, ECO Bank (keep no "
             "statement), Send Quotation, the KYC form, tools/set_config.php, scripts/fw-wording.sh or Settings while this "
             "script runs, nor during its --after-only or its rollback: a change made then fails the checks that compare "
             "before and after. Do not change uCRM's Products, Service Plans or its client attributes while the deploy "
             "runs: what the forms offer after the copy must equal what they offered before it (QC-CA1); your uCRM steps "
             "1–3 of root docs/80 §FW.3.10 are made before the deploy or after it, never while it, its --after-only or its "
             "rollback runs. From the moment the deploy starts until it prints its last line, no admin touches the uCRM "
             "catalogue screen (the switch, the installation product, a product kept off, a standard quotation), makes, "
             "changes or removes a uCRM link, or saves a plan or a kit (the run's opening line says so). The uCRM "
             "catalogue needs no step: 5.18.109 changes nothing of how it is read, and its switch stays as an admin left "
             "it — under 5.18.103 its --after-only read QC-ON1–QC-ON3 once the switch was turned on (root docs/07); "
             "QC-N1, QC-CA1 and QC-ON1–QC-ON4 are carried. Make no KYC registration and no quote to try the release: the "
             "plugin WhatsApps every new quote to its customer.")), why="H6: the switches paragraph (no plan or surcharge step)")
    doc.lines_between("#   THE COMMIT IT INSTALLS IS A RELEASE COMMIT, NOT THE BRANCH TIP.",
                      "#            folder outside data/. Its master.php and main.php are checked byte for byte (A0).",
        para(w(f"THE COMMIT IT INSTALLS IS A RELEASE COMMIT, NOT THE BRANCH TIP. The pin below, on release/5.18.109, is "
               f"cut on 3767406 (5.18.108, live): {n_pin} files — {n_mod} changed, {n_a} added ({added_say}) — each file's "
               "sha256 pinned here. Stage A refuses a pin whose parent is not 5.18.108, whose short hash names another "
               "commit, whose delta is not exactly these files by these hashes, which carries any migration but 093 — "
               "exactly one added, never modified, at its sha256 and md5, with 089–092 held at the pin by theirs — and a "
               "checkout holding a file git does not track under the plugin folder outside data/. Its master.php and "
               "main.php are checked byte for byte (A0).")), why="H6: the commit (RD5)")
    doc.sub("# 5.18.107 must be the live plugin: this script refuses any other live commit or version — deploy 5.18.107 first.\n",
            "# 5.18.108 must be the live plugin: this script refuses any other live commit or version — deploy 5.18.108 first.\n",
            why="H6: the live release")

    # ── H7: the operator's rules (root docs/81 §R.6 RD7–RD9, RD12, RD19–RD22; O-4; C15) ──
    doc.lines_between("# Before the deploy (root docs/77 §QF.15, §QF.16): 5.18.107 is live",
                      "# line with its own log, and the deploy and its rollback are never in one copyable block (root docs/44 §16.9).",
        para(w("Before the deploy (root docs/81 §R.6): 5.18.108 is live (copy 18 Dec 19:33:49 UTC) and its --after-only has "
             "PASSED (18 Dec 20:18:45 UTC), and the quarantine's --check begun after 5.18.108's copy has PASSED (18 Dec "
             "20:23:35 UTC) — A14 reads that record, and needs the quarantine's --check after any later copy or rollback. "
             "Part QF's two switches are off — quote_fees_enabled and connection_quote_full_enabled, wherever their readers "
             "read them: NS-G1 refuses otherwise, and NS-B1 again after DEPLOY is typed; the refusal describes the remedy, "
             "5.18.108's own off pair, connection_quote_full_enabled first (its set_config manages both), and prints no "
             "command. existing_customer_enabled, "
             "winback_ended_enabled and customer_standing_enabled are absent on the live install: EVU-G1 refuses while one "
             "reads on, naming the places, and EVU-B1 again after DEPLOY is typed; 5.18.108's set_config refuses all eight "
             "new keys, so only a generic writer can have set one, and the remedy printed is 5.18.109's own set_config "
             "from the pin's git archive, in a folder of its own in the container's /tmp. After GO and before DEPLOY is "
             "typed the run asks the \"No Auto Reply\" question (FW-G1 e): type NOTAGGED where no uCRM client carries the "
             "tag, or LISTED once every tagged client's WhatsApp numbers are on \"Numbers the assistant never answers\"; "
             "anything else is NO-GO, nothing changed. K, Q and W.1 are on and stay as found, never judged, and the ladder "
             "is otherwise kept exactly as found: the steps that are on keep running. Do not run scripts/sales-followup.sh, "
             "tools/set_config.php or scripts/fw-wording.sh while the deploy, its --after-only or its rollback runs — "
             "NS-B1, EVU-B1, LK-B1 and LK-CA1 would read the change; before the rollback command, Part QF's two switches "
             "and Parts E, V and U's three off, each alone (root docs/81 §R.6 RD19). A --check first is wise: MG-G1 (093 "
             "absent, or present and whole), NS-G1, EVU-G1, LK-G1, LM-G1 and LM-G2 refuse or pass, FW-G1 (a)–(d), WB-N1, "
             "FW-N1, EVU-N1, QF-N1–QF-N7 and SA note, nothing changed, and it says the question will be asked. Every "
             "command this script prints for later stands alone on its own line with its own log, and the deploy and its "
             "rollback are never in one copyable block (root docs/44 §16.9)."), first="# ", cont="# "),
        why="H7: before the deploy")
    doc.sub("# quarantine's --check has PASSED after 5.18.107's deploy;", "# quarantine's --check has PASSED after 5.18.108's deploy;",
            why="H7: the deploy")
    doc.lines_between("# Then --after-only, read-only, nothing deployed — MG-CA1, NA-CA1, ME-CA1 and ME-CA2;",
                      "# --check, its own command (the summary prints it):",
        para(w("Then --after-only, read-only, nothing deployed — MG-CA1 and MG-CA2 (093, after MG-CA1's wait), NA-CA1, "
             "ME-CA1 and ME-CA2; LM-ON, LK-AO (the eight new keys among the ladder's); EVU-CA1, EVU-ON, SC-CA1, O15-CA1, FW-CA1 "
             "(a note: the deploy run judged it) and FW-G1 (b)–(d) again; QF-CA1–QF-CA8, VN-M1–VN-K2, OF-M1–OF-CA5, AC-CA1, AC-CA2; QF-ON0–QF-ON5, VA-ON1, VN-ON1–VN-ON4, "
             "OF-ON1, OF-ON2 and AC-ON1 for each step that is on — each run its own command, alone, with its own log: at "
             "least 20 minutes after the copy (the summary prints the time; the 600-s jobs start within about 900 s of it, "
             "and until master's record shows each of the four follow-up jobs started and returned after the copy ME-CA1 "
             "reads NOT YET, exit status 3, and the summary says when to run it again), and again after each of the "
             "owner's steps (root docs/81 §R.6 RD22). Then the quarantine's own --check, its own command (the summary "
             "prints it):"), first="# ", cont="# "), why="H7: --after-only")
    doc.lines_between("# Then, after a PASSED --after-only and only then, the owner's switch-on session",
                      "# its own command, its log in /root/dnb-report:",
        para(w("Then, after a PASSED --after-only and only then, the owner's steps (root docs/81 §R.6 RD22), in the "
             "owner's order of 20 Dec (O-4) — that --after-only's summary prints them, each under its part's name and keyed "
             "on LK-AO's reading, with no product name, plan name, price or amount; a step it reads done is not done "
             "again, and one it could not read prints no command. The same day, Part FW and O15 (root docs/80 §FW.3.10 "
             "steps 4–6): the wording, scripts/fw-wording.sh, its own command, alone, as its own header gives it — it reads "
             "the fee's price from uCRM, asks you to type YES and logs in /root/dnb-sales; the Knowledge Base's first "
             "part, its dry run first, then the write; O15's two plan ids, through set_config; then the checks — "
             "--after-only again, the AI check (scripts/dnb-ai-check.sh) and N-FW3 (scripts/fee-wording-readings.sh), the "
             "readings named, never printed as commands. Next, Parts E and U together (H0, H0b), each tested from a staff "
             "member's own phone held only by a staff-only test client. Then, once your uCRM steps 1–3 of root docs/80 "
             "§FW.3.10 are done, Part QF's switch-on, printed only where FW-G1 (b)–(d) read the support product Part FW "
             "withholds kept off the forms: quote_fees_enabled, then connection_quote_full_enabled, the second printed only "
             "where LK-AO reads Part Q's switch, connection_quote_enabled, on; then the Knowledge Base's second part and "
             "the checks. Last, Part V (H0c) — first instead where WB-N1 read win-back sending at stage A, and then the "
             "deploy's own summary prints it right after a PASSED deploy. Every set_config and Knowledge Base command logs "
             "itself in /root/dnb-5.18.109, each its own command, alone, with text between. A NOT YET or a FAILED "
             "--after-only prints none of them. A fault after Part QF's switch-on: connection_quote_full_enabled 0 alone "
             "for a short fault, or both 0, connection_quote_full_enabled first, for a longer pause (root docs/80 "
             "§FW.3.10) — neither needs the wording put back. Every step of the ladder stays yours alone, one at a time "
             "and only in the ladder's order — this script turns none on or off. The report, read-only on a copy of the "
             "book (P1), its own command, its log in /root/dnb-report:"), first="# ", cont="# "), why="H7: the owner's steps (O-4)")
    doc.lines_between("# The rollback is a separate command, printed at the end of the deploy's log, after the verdict.",
                      "# hand (PUTBACK_CMD) also writes no setting; every message that prints it prints the put-back paragraph first.",
        para(w("The rollback is a separate command, printed at the end of the deploy's log, after the verdict. It is never "
             "pasted together with the ones above: pasted together, the shell runs both (root docs/44 §16.9). Before it, "
             "in this order, each its own command, alone, with text between, through 5.18.109's installed set_config, each "
             "logging itself in /root/dnb-5.18.109 and printed only where LK-RB0 reads that switch on or cannot read it "
             "(root docs/81 §R.6 RD19): connection_quote_full_enabled 0, then quote_fees_enabled 0, then "
             "existing_customer_enabled, winback_ended_enabled and customer_standing_enabled 0 — 5.18.108's set_config "
             "refuses the last three keys, and a later --redeploy refuses while any of the five reads on. "
             "ai_plan_exclude_ids stays: 5.18.108 does not read it. No wording restore: the three tax texts are read one "
             "class per key, and Part FW's sentence (with the amount or without), O-9's or the interim one, as one text, is "
             "true under 5.18.108's live block — nothing to restore (O-PAUSE); a mixed set is named. No drain: 3767406 "
             "runs the same burst code. Before ROLLBACK is typed it reads the ladder (LK-RB0), the five switches, the tax "
             "texts by class, the settings text (v10, 5.18.108's own — nothing to restore) and the open YES windows, a "
             "count (rb_pre109), says in capitals what to run first where a switch reads on or cannot be read, with your "
             "own commands, each alone, never run by it — answer anything but ROLLBACK, run them, then the rollback again; "
             "it is never refused for it — and prints, alone, what a rollback changes: what comes back and what stays "
             "(root docs/81 §R.6 RD20). Once ROLLBACK is typed it puts 3767406 back — the documented deploy of 5.18.108 "
             "— and writes nothing: no switch tool, no off-hook, no key; every switch is kept, K's, Q's and W.1's among "
             "them, and every step that is on keeps running; every close made since stays (nothing reopens one); 089–093 "
             f"and the assistant-off list stay, and the {n_a} files 5.18.109 adds stay on disk, named by nothing 3767406 "
             "tracks (QC-RB1). If a switch is left on through a rollback, RB109 says in capitals which places read on, "
             "with its repair: one of Part QF's two with 5.18.108's own off pair; one of Parts E, V and U, inert under "
             "5.18.108 but needed off before any --redeploy, with 5.18.109's set_config from the pin's git archive — "
             "never a hand edit of one file. Then RB109 reads the three tax texts again by class, and the put-back: master "
             "with the four jobs last, every ladder key and the tool's show as before (LK-RB1), no table's rows fell, "
             "5.18.105's masked lines still in place (LM-RB1). ECO Bank, every statement kept, its switch, the quoting "
             "organization, the uCRM catalogue's settings, the channel registry and every number's owner stay exactly as "
             "they are. A rollback further back is that release's own script and its own steps. A later deploy of 5.18.109 "
             "goes with --redeploy, only with Part QF's two switches and Parts E, V and U's three off (NS-G1, EVU-G1). "
             "The put-back by hand (PUTBACK_CMD) also writes no setting; every message that prints it prints the put-back "
             "paragraph first."), first="# ", cont="# "), why="H7: the rollback")
    for f in ctx["parth_folder_lines"]:
        doc.mustnot(f, why="C15: the folder literal is rewritten with its paragraph")

    # ── H8: the options ──
    doc.lines_between("#   --after-only         the deploy already happened: run the checks again — MG-CA1 and NA-CA1 (092 and the list's",
                      "#                        (its step 7)",
        opt("--after-only", w(
            "the deploy already happened: run the checks again — MG-CA1 and MG-CA2 (093, with MG-CA1's wait) and NA-CA1 "
            "(092 and the list's reader, on a fresh copy), ME-CA1 (master's own record: PASS, FAIL or NOT YET; NOT YET "
            "withholds PASSED and the owner's steps, exit status 3) and ME-CA2 (ai_reply, inbound_mail and "
            "customer_reminders, each its own line), LM-ON and LK-AO (the ladder's keys against the deploy's, Part QF's "
            "switches, Parts E, V and U's, Part E's settings, ai_plan_exclude_ids and the tax texts among them, a note), "
            "EVU-CA1 and EVU-ON (each switch's readers agreeing; a switch on judged), SC-CA1, FW-CA1 (a note: the deploy run judged it), O15-CA1 and FW-G1 "
            "(b)–(d) again by the ids stage A recorded, QF-CA1–QF-CA8, VN-M1, VN-M2, VN-CA1–VN-CA4 (VN-CA4 a note: the "
            "deploy run judged it), VN-K1, VN-K2, OF-M1, OF-M2, OF-CA1–OF-CA5, AC-CA1, AC-CA2, and QF-ON0–QF-ON5, VA-ON1, "
            "VN-ON1–VN-ON4, OF-ON1, OF-ON2 and AC-ON1 (each step that is on, through the installed tool's --check on a "
            "copy; a step that is off is not judged), R23, C1–C5 (CA2), BK1, BK2 and G3 on a new copy, the drift against "
            "the deploy's own reading (CA3), Q-CA2, Q-CA3 and Q-CA6 against stage A's readings recorded in the state "
            "file, TN-CA1–TN-CA3, QS-CA1, QL-CA2, QL-CA3 (the Plans and Hardware screens and the Orders card without a "
            "session; post_sync.php's link and quotation actions as text), QC-CA1 (what the forms offer, its "
            "item-by-item comparison with stage A's a note naming its direction), QC-CA2, QC-CA3 and QC-ON1–QC-ON4 (the "
            "switch as found: on, QC-ON1 ok and the installation product set and passing and every standard quotation "
            "usable judged; off, one note; G-7 over the web-direct records either way); 088 applied and complete, its "
            "rows none fewer than the deploy's; R19 conclusive once master's record shows the retry job run more than "
            "two minutes after the copy; its own cash sheet. After a PASSED run its summary prints the owner's steps in "
            "the owner's order (root docs/81 §R.6 RD22), keyed on LK-AO's reading. Run it at least 20 minutes after the "
            "copy, and again after each of the owner's steps")), why="H8: --after-only")
    doc.sub("#   --move-list-only     read-only, before the deploy, while 5.18.107 is live:",
            "#   --move-list-only     read-only, before the deploy, while 5.18.108 is live:", why="H8: --move-list-only")
    doc.lines_between("#   --redeploy           deploy 5.18.108 again after its own rollback:",
                      "#                        are reported as found. Without it the deploy is the same — BR1 notes the files",
        opt("--redeploy", w(
            "deploy 5.18.109 again after its own rollback: the files it adds, which the rollback leaves on disk, are "
            "expected there (BR1 counts them, and the copy replaces them); MG-G1 reads 093 present and whole (a rollback "
            "leaves it), QF-G1 reads 5.18.104's tables as it left them, the ladder rule holds as on the first deploy "
            "(LK), NS-G1 refuses while quote_fees_enabled or connection_quote_full_enabled reads on in any of the four "
            "places, and EVU-G1 while existing_customer_enabled, winback_ended_enabled or customer_standing_enabled does "
            "— turn Part QF's two off with either release's set_config, and Parts E, V and U's three with 5.18.109's "
            "before the rollback or, after it, with the repair from the pin's git archive (RB109 prints it); the \"No "
            "Auto Reply\" question is asked again (FW-G1 e); K's, Q's and W.1's switches are reported as found. Without "
            "it the deploy is the same — BR1 notes the files")), why="H8: --redeploy")
    doc.lines_between("#   --check              stage A alone", "#                        command it prints only where its check needed it)",
        opt("--check", w(
            "stage A alone — every refusal and note of the deploy, its cash, bank, copy, quoting, catalogue, owner and "
            "sign-off readings, MG-G1, NS-G1, EVU-G1, FW-G1 (a)–(d), WB-N1, FW-N1, EVU-N1 and SA's notes (SA-G1 a note, "
            "root docs/81 §R.6 RD11) — and stop before the backup: nothing is backed up, copied or deployed; it says the "
            "\"No Auto Reply\" question will be asked (FW-G1 e). With --redeploy and the flags below, as the deploy would "
            "run with them (each kept in the deploy command it prints only where its check needed it)")), why="H8: --check")
    doc.sub("operator's explicit choice (Q-G3) — 5.18.108 then quotes as 5.18.107 does with it off",
            "operator's explicit choice (Q-G3) — 5.18.109 then quotes as 5.18.108 does with it off", why="H8: --quote-company-off")
    doc.lines_between("#   --clear-switches     REFUSED (root docs/77 §QF.15.4; refused since 5.18.105): 5.18.108 never clears a ladder key and",
                      "#                        off <step>, its own command",
        opt("--clear-switches", w(
            "REFUSED (root docs/81 §R.6.4; refused since 5.18.105): 5.18.109 never clears a ladder key and writes no "
            "key, nor does its rollback; turn a step off yourself with scripts/sales-followup.sh off <step>, its own "
            "command")), why="H8: --clear-switches")
    doc.lines_between("#   --rollback           typed ROLLBACK, after rb_pre108",
                      "#                        the by-hand put-back of 5.18.107's code, which writes no setting",
        opt("--rollback", w(
            "typed ROLLBACK, after rb_pre109 (root docs/81 §R.6 RD19, RD20) — LK-RB0, the five switches and their off "
            "commands where one reads on or cannot be read, the three tax texts by class (never a value), the settings "
            "text (v10, nothing to restore), the open YES windows (a count) and, printed alone, what a rollback changes — "
            "each said, never a refusal, and no drain: then 5.18.108 (3767406) put back by the documented deploy, nothing "
            "written, every switch kept — no switch tool, no off-hook, no wording restore, no by-hand put-back of rows "
            "or keys — then checked: RB109 (root docs/81 §R.6 RD21: master, LK-RB1, the rows, the open quote follow-ups "
            "and running offers counted, LM-RB1: 5.18.105's masked lines still in place, the five switches read again — "
            "in capitals where one is left on, with its repair — and the tax texts again by class), 5.18.108's files by "
            f"sha256, its sign-off line, owner rule and quoting code in place, the {n_a} files 5.18.109 adds left on "
            "disk and named by nothing 3767406 tracks (QC-RB1), the Cashbook's list and ECO Bank exactly as they were, D2 "
            "= A on a copy of the book (its own cash sheet), 5.18.95's security fixes, the documents, the database (the "
            "ledger the same, 093 staying), and the numbers a technician owns counted; its record goes to a file of its "
            "own. It refuses a copy that stopped part-way, and prints the put-back paragraph and the by-hand put-back of "
            "5.18.108's code, which writes no setting")), why="H8: --rollback")

    # ── H9: what it never does, and what it writes (root docs/81 §R.6.4) ──
    for k in ("connection_quote_tax_line", "ai_fact_kit_taxes", "ai_fact_prices"):
        doc.must(k, why="H9 names the three tax texts by their keys")
    doc.sub("# clear or verify anything (root docs/77 §QF.15.4) — bank_screen_enabled, ucrm_quote_organization_id, wa_inbox_roles,\n"
            "# quote_fees_enabled, connection_quote_full_enabled, their three settings and Part QF's texts, K's, Q's and W.1's\n"
            "# switches and every key of the sales follow-up's ladder included: it never runs the\n",
            w(para("clear or verify anything (root docs/81 §R.6.4) — bank_screen_enabled, ucrm_quote_organization_id, "
                   "wa_inbox_roles, Part QF's two switches and three settings, Parts E, V and U's switches, Part E's four "
                   "settings, ai_plan_exclude_ids, the three tax texts (ai_fact_kit_taxes, ai_fact_prices, "
                   "connection_quote_tax_line), the Knowledge Base's rows, K's, Q's and W.1's switches and every key of the "
                   "sales follow-up's ladder included: it runs no wording script and no Knowledge Base seed, and it never "
                   "runs the", first="# ", cont="# ") + "\n"), why="H9: never switched or set")
    doc.sub("# no quote, no client, no product, no plan, no surcharge, no attribute; send\n",
            "# no quote, no client, no product, no plan, no attribute; send\n", why="H9: nothing created in uCRM")
    doc.sub("changes or adds — never a key, in any mode (root docs/77 §QF.15.4).",
            "changes or adds — never a key, in any mode (root docs/81 §R.6.4).", why="H9: what it writes")
    # the header's list of what the script writes (the review of round 5, G): cw_place's placement, and the QL key file
    HDR_WRITES_OLD = ("# so; it is not a run on a copy. The writes are the documented deploy (or rollback), a backup under /root/dnb-5.18.109/,\n"
                      "# the state file, the LK key file (mode 0600), the cash sheets and the run's copies in the container's /tmp (removed),\n"
                      "# and the time of the copy on the files this release changes or adds — never a key, in any mode (root docs/81 §R.6.4).\n")
    HDR_WRITES_NEW = ("# so; it is not a run on a copy. The writes are the documented deploy (or rollback), with the lib classes this release\n"
                      "# adds placed alone just before it (cw_place: the pin's bytes, the destination's owner; after a cw_place stop they\n"
                      "# stay), a backup under /root/dnb-5.18.109/, the state file, the LK and QL key files (mode 0600), the cash sheets\n"
                      "# and the run's copies in the container's /tmp (removed), and the time of the copy on the files this release changes\n"
                      "# or adds — never a key, in any mode (root docs/81 §R.6.4).\n")
    if any(len(l) > 120 for l in HDR_WRITES_NEW.split("\n")):
        raise SystemExit("PART H: the header's list of writes is wider than 120")
    doc.sub(HDR_WRITES_OLD, HDR_WRITES_NEW, why="the header's writes: cw_place's placement and the QL key file")

    # ── H10: the stages ──
    doc.sub("# Stages:  A before-evidence: the release delta by its pinned sha256, no migration added, and 089–092 at the pin by\n"
            "#            sha256 and md5 (A0);",
            w("# Stages:  A before-evidence: the release delta by its pinned sha256, one migration added (093, by its sha256\n"
              "#            and md5, never modified), and 089–092 at the pin by sha256 and md5 (A0);"), why="H10: A0 (RD5)")
    doc.sub("every file 5.18.108 changes and the 5.18.107 files it keeps by\n#            their pinned",
            "every file 5.18.109 changes and the 5.18.108 files it keeps by\n#            their pinned", why="H10: Q-G1")
    doc.lines_between("#            and AC-N2; 5.18.105's LM-G1 and LM-G2; 5.18.107's MG-G1 (092 present and whole alone, QD4), 092 none",
                      "#            name Part Q's catalogue gives a kit) and SA (notes); the backup,",
        para(w("and AC-N2; 5.18.105's LM-G1 and LM-G2; MG-G1 (093 absent, or present and whole), 093 applied or none "
               "pending in QF-G2's trial with neg093, and NA-G1 (refusals); NS-G1 (a refusal: quote_fees_enabled or "
               "connection_quote_full_enabled reading on) and EVU-G1 (a refusal: existing_customer_enabled, "
               "winback_ended_enabled or customer_standing_enabled reading on); FW-G1 (a)–(d), WB-N1, FW-N1, EVU-N1 and SA "
               "(notes; SA-G1 in capitals where an archived plan carries a name Part Q's catalogue gives a kit); the "
               "backup,"), first=CONT), why="H10: stage A's own readings")
    doc.lines_between("#          B NS-B1, LK-B1 and the baselines, then the documented deploy (or, with --rollback, rb_pre108 — LK-RB0,",
                      "#            time on each file",
        para(w("B after GO, the \"No Auto Reply\" question (FW-G1 e: NOTAGGED or LISTED typed, anything else NO-GO, "
               "nothing changed); after DEPLOY is typed NS-B1, EVU-B1, LK-B1 and the baselines, then the lib classes "
               "5.18.109 adds, placed alone and each read by its pinned sha256 (cw_place: the copy window, closed), then "
               "the documented deploy "
               "(or, with --rollback, rb_pre109 — LK-RB0, the five switches, the tax texts by class, the settings text, "
               "the open YES windows and what a rollback changes — and, once ROLLBACK is typed, the documented deploy of "
               "5.18.108 — nothing written, no switch tool and no drain); the copy's time on each file"),
             first="#          ", cont=CONT), why="H10: B")
    doc.sub("#          V as 5.18.107 (V1's automatic rollback writes nothing, runs no switch tool, and RB108 once verified; Part\n"
            "#            QF's two switches read off since stage A, every switch kept): the public pages and the\n",
            w("#          V as 5.18.108 (V1's automatic rollback writes nothing, runs no switch tool, and RB109 once verified;\n"
              "#            093 stays applied; the five switches read off since stage A, every switch kept): the public pages and the\n"),
            why="H10: V")
    doc.sub("#          R 5.18.108 installed: MG-CA1, NA-CA1, ME-CA1 and ME-CA2; the archived plans through the installed code\n"
            "#            (QD18); LK-CA1, LK-CA2, LK-ON and LM-CA1, LM-CA2\n",
            w("#          R 5.18.109 installed: MG-CA1, MG-CA2, NA-CA1, ME-CA1 and ME-CA2; SA-CA1, EVU-CA1, SC-CA1, FW-CA1 and\n"
              "#            O15-CA1; LK-CA1, LK-CA2, LK-ON and LM-CA1, LM-CA2\n"), why="H10: R")
    doc.sub("#            pinned sha256, 5.18.107's kept files by theirs,", "#            pinned sha256, 5.18.108's kept files by theirs,",
            why="H10: Q-CA1")
    doc.lines_between("#            php -l on every PHP file it changes or adds; R7 the ledger the same (092 last); R2–R22 as 5.18.103 but",
                      "#            signature, ai.media among its workers' events, and the queued no-AI alert left for the worker;",
        para(w("php -l on every PHP file it changes or adds; R7 the ledger with 093 added (a first deploy, db_mig109) or "
               "the same (a redeploy); R2–R22 as 5.18.103 but R7 and R13 (R3 with 088 beside 086 and 087: BA1, every row "
               "unchanged; R7 the database's ledger as stage A read it, with 093 added or the same, and its size; R13 the "
               "event processor at its Uganda signature, ai.media among its workers' events, and the queued no-AI alert "
               "left for the worker;"), first=CONT), why="H10: R7")
    doc.lines_between("#          RB after a rollback (rb_pre108 before it; RB108 after it",
                      "#            tracks (QC-RB1, re-pointed), the uCRM catalogue's table counted, 5.18.103's own screen's and read by 5.18.107",
        para(w("RB after a rollback (rb_pre109 before it; RB109 after it — master, LK-RB1, the rows, LM-RB1, the five "
               f"switches and the tax texts read again): 5.18.108's files by sha256 where 5.18.109 changed them (Q-G1's set "
               f"of {n_mod}), every ladder key as before, the {n_a} files 5.18.109 adds on disk, named by nothing 3767406 "
               "tracks (QC-RB1, re-pointed), the uCRM catalogue's table counted, 5.18.103's own screen's and read by "
               "5.18.108"), first="#          ", cont=CONT), why="H10: RB")
    doc.lines_between("#          F summary: which of the checks each name is (5.18.108's own first", "#            5.18.103's, carried,",
        para(w("F summary: which of the checks each name is (5.18.109's own first — EVU-G1, EVU-B1, EVU-N1, WB-N1, EVU-CA1, "
               "EVU-ON, SC-CA1, FW-G1, FW-N1, FW-CA1, O15-CA1; then 5.18.107's own, re-pointed — MG-G1, MG-CA1, MG-CA2, "
               "NA-G1, NA-CA1, NS-G1, NS-B1, SA, ME-CA1, ME-CA2, RB109; 5.18.108's, carried — SA-G1, SA-CA1; then "
               "5.18.105's, carried — LK-G1, LK-B1, LK-CA1, LK-CA2, LK-ON, LK-AO, LK-RB0, LK-RB1, LM-G1, LM-G2, LM-CA1, "
               "LM-CA2, LM-ON, LM-RB1; then 5.18.104's, QF-G1–QF-G3, QF-N1–QF-N7, QF-CA1–QF-CA8, QF-ON0–QF-ON5; VN and VA, "
               "Part V's; OF, Part O's; AC, Part P's — then 5.18.103's, carried,"), first="#          ", cont=CONT),
        why="H10: F's names")
    doc.lines_between("#            sheet's path; three states, FAIL first", "#            Part QF's two switches off first, each alone — and the put-back by hand, after the put-back paragraph",
        para(w(f"sheet's path; four states, FAIL first — PASSED, {RD35_V} (migration 093's checks alone failed: never a "
               "rollback, exit status 0; root docs/81 §R.6.5 RD35), NOT YET (ME-CA1's, --after-only only, exit status 3) "
               "and FAILED, its leads NA-CA1's probe-1 throw (QD7) and 093's ledger fact (root docs/81 §R.6 RD6); "
               "--after-only (20 minutes after the copy, and again after each of the owner's steps) and the quarantine's "
               "--check, each its own command with its own log; the screens (on Uganda, the quotation's new tax line and "
               "the support product Part FW withholds left out; on both tenants, F-AC1's balances on the Inbox chat header, "
               "the support app and the collect-payment screen; every switch kept by the deploy) and the operator's steps "
               "— where the ladder stands; after a PASSED --after-only alone, the owner's steps in the owner's order (root "
               "docs/81 §R.6 RD22), keyed on LK-AO's reading, each write command its own; right after a PASSED deploy where "
               "WB-N1 read win-back sending, Part V's step (H0c); the rollback last, after the verdict, its own block — Part "
               "QF's two switches and Parts E, V and U's three off first, each alone — and the put-back by hand, after the "
               "put-back paragraph"), first=CONT), why="H10: F's summary")

    # ── H11: the summary ──
    doc.lines_between('echo "  names             SA-G1 and SA-CA1 are $EXPECTED_VERSION',
                      'echo "                    retired (QD4–QD6, QD15, QD16, QD20); LK-G1, LK-B1, LK-CA1, LK-CA2, LK-ON,"',
                      w(NAMES), why="H11: the names")
    doc.line('  echo "  what changed      on this Uganda server, in force from the copy: a uCRM service plan marked archived',
             w(WHAT_CHANGED), why="H11: what changed")
    # the review of cut 2 (CRIT-2): beside F-AC1's what changed, the older WhatsApp auto-reply's switches as stage A
    # read them (partSA's AR_SAY; the gates this line states are read off Git there) — a reading, never a verdict
    ar_line = ('  echo "  the auto-reply    ${AR_SAY:-not read at stage A} (files/store, as stage A read them, never a value) — '
               'the older WhatsApp auto-reply answers only with wa_bot_enabled or wa_auto_reply_enabled on, and on the '
               'accounts line, where F-AC1 changes its balance answer, only with wa_accounts_autoreply_enabled on too, by '
               'the store row; shopbot_ai_url set sends the assistant to the external brain, which is sent the balance figure '
               'but no balance_state (0 for one not read), and the tools API answers only '
               'where ai_tools_token is set (root docs/82 §AC.16)"')
    pilot_if = ('  if [ "$MN_BEFORE|$OL_BEFORE|$FH_BEFORE|$HC_BEFORE" = "${MN_AFTER:-}|${OL_AFTER:-}|${FH_AFTER:-}|'
                '${HC_AFTER:-}" ]; then F_PILOT=')
    doc.must('AR_SAY=""\n', 1, why="CRIT-2: partSA's stage-A reading of the older auto-reply (AR_SAY)")
    doc.sub(pilot_if, w(ar_line) + "\n" + pilot_if, why="H11: the older auto-reply beside F-AC1 (CRIT-2)")
    doc.must(ar_line + "\n" + pilot_if, 1, why="H11: the older auto-reply's line, once")
    doc.line('  echo "  migrations        none added: 089, 090 and 091', w(MIGRATIONS.replace("__NOBJ__", str(n_obj))),
             why="H11: the migrations (RD5)")
    doc.subs([
        ("the quotation summary's sign-off, $BASELINE_VERSION's line as text (QS-G1, QS-CA1; webhook.php's other changes act "
         "only under quote_fees_enabled);",
         w("the quotation summary's sign-off, $BASELINE_VERSION's line as text (QS-G1, QS-CA1; webhook.php "
           "$BASELINE_VERSION's byte for byte);")),
        ("written by this run and no migration added (R7, BA1);",
         w("written by this run, 093 added by the plugin's own runner the only change of its ledger (R7, MG-CA1, BA1);")),
        ("(Part QF's two switches and its texts among them once you turn them on; root docs/77 §QF.16)",
         w("(the five switches, Part E's settings, ai_plan_exclude_ids and the tax texts among them once you set them; "
           "root docs/81 §R.6 RD22)")),
        ("as this run found it (LK-B1, LK-CA1), Part QF's two switches off (NS-G1, NS-B1)",
         w("as this run found it (LK-B1, LK-CA1), Part QF's two switches and Parts E, V and U's three off (NS-G1, NS-B1, "
           "EVU-G1, EVU-B1, EVU-CA1)")),
        ("which 5.18.104 through 5.18.108 carry unchanged", "which 5.18.104 through 5.18.109 carry unchanged"),
        ("rule 8 and K's and Q's per-turn facts left out, and Part QF's fees and full layout with them (root docs/76 §T.14, "
         "DF-1; root docs/77 §QF.15.3 QD23);",
         w("rule 8 and K's and Q's per-turn facts left out, and Part QF's fees and full layout with them (root docs/76 "
           "§T.14, DF-1; root docs/77 §QF.15.3 QD23), Part FW's two declared replacements applied to the base's prompts "
           "first (root docs/81 §R.6 RD16) — no conversation of theirs carries an account, so none builds the prompt's "
           "account block, which F-AC1 changes;")),
        ("a record only: 5.18.107, put back,", "a record only: 5.18.108, put back,"),
        ("South Sudan (A6, A13, A17, A24, R13, R15, R17, R18, R22, R26, Q-CA2);", w(FAC1_SS)),
        ("and again after the switch-on session of root docs/77 §QF.16 (its step 7; the owner's steps, printed after a "
         "PASSED run)",
         w("and again after each of the owner's steps (root docs/81 §R.6 RD22; printed after a PASSED run, below)")),
    ], why="H11: what did not, the cash sheet, check it")
    # D9's comment (S108:16124, 5.18.108's partT E#51): the summary is this part's, so partT109 hands D9's Git fact over in
    # ctx["t109"]["d9"] instead of editing it; the release range and 5.18.109's clause rest on that fact, asserted here
    d9 = ctx.get("t109", {}).get("d9", "")
    if "5.18.109 changes neither includes/post/post_kyc.php nor webhook.php nor lib/DeliveryPdfService.php" not in d9:
        raise SystemExit("PART H: partT's D9 fact (ctx['t109']['d9']) does not say 5.18.109 changes none of D9's three files")
    doc.sub('F_QD9="" ;;   # 5.18.103 through 5.18.108: D9 (no Delivery PDF on Uganda)',
            'F_QD9="" ;;   # 5.18.103 through 5.18.109: D9 (no Delivery PDF on Uganda)', why="H11: D9's comment, the range")
    doc.sub("5.18.108 changes webhook.php only in whQuoteFees and the summary's monthly figures, never a Delivery or PDF line",
            "5.18.108 changes webhook.php only in whQuoteFees and the summary's monthly figures, never a Delivery or PDF line, "
            "and 5.18.109 changes none of post_kyc.php, webhook.php and lib/DeliveryPdfService.php", why="H11: D9's comment, 5.18.109")
    doc.lines_between('  echo "  the screens       as the steps now on make them',
                      '  echo "                    screen of uCRM\'s changes. Do NOT make a test quote for a real customer:"',
                      w(SCREENS_AFTER), why="H11: the screens, --after-only")
    doc.lines_between('  echo "  the screens       every switch of the sales follow-up is as this run found it',
                      '  echo "                    test quote for a real customer:"', w(SCREENS_DEPLOY), why="H11: the screens, the deploy")
    doc.lines_between('  echo "  your steps        yours alone, one at a time', '  echo "                    Where the ladder stands, read-only:"',
                      w(YOUR_STEPS), why="H11: your steps")
    doc.line('  echo "                    A step behaves under $EXPECTED_VERSION as under $BASELINE_VERSION', w(STEP_BEHAVES),
             why="H11: a step behaves (the tool's show changes)")
    doc.lines_between('  echo "  deploy again      only once the cause', '  echo "                    as they are. Then --redeploy, its own command, alone:"',
                      w(DEPLOY_AGAIN), why="H11: deploy again")

    # ── H12, H13: the verdicts (RD35) and the owner's steps (RD22), replacing S108's whole, up to S108:16385 (C16) ──
    if OWNER.count("__NOCMD__") != OWNER.count("\n  if owner_cmds; then\n") or OWNER.count("__NOCMD__") != 7:
        raise SystemExit("PART H: the owner's steps' owner_cmds guards and their no-command texts do not pair")
    owner = (OWNER.replace("__KB1_ROWS__", kb1_rows).replace("__KB1_NEW__", kb_new).replace("__KB2_ROWS__", kb2_rows)
             .replace("__NOCMD__", NOCMD))
    if re.search(r"__[A-Z0-9_]+__", owner):
        raise SystemExit("PART H: a placeholder is left in the owner's steps")
    _arms(owner)
    doc.must(END_16385, 1, why="C16: S108:16385 stays byte for byte")
    if VERDICT.count("__WHY93__\n") != 1:
        raise SystemExit("PART H: the verdicts hold no one place for RD35's keyed reason (WHY93)")
    doc.between(CHECKS_OLD, END_16385, w(CHECKS_NEW) + w(VERDICT.replace("__WHY93__\n", WHY93)) + w(owner) + END_16385,
                keep_ends=False,
                why="H12, H13: the checks line, the verdicts and the owner's steps")

    cat = sorted({x.lower() for it in json.loads(show(pin, "assets/shop/catalogue.json"))["items"]
                  for x in (it.get("name"), it.get("plan")) if isinstance(x, str) and len(x) >= 4})
    _check(doc.t, ctx, pre, mine, cat)
    LAST.update(pre=pre, mine=list(mine), cat=cat)
    # for partZ and keepcheck109: the strings this part printed
    ctx.update(h_title=TITLE, h_steps=tuple(f'  echo "      ${v}"' for v in PRINTED), h_own=OWN_HEAD,
               h_owner_head=OWNER_HEAD, h_names=NAMES_LINE, h_verdict=(RD35_V, RD35_CLOSE, WHY93), h_checks=CHECKS_NEW,
               h_owner_cmds=owner.count("\n  if owner_cmds; then\n"))


def _fail(why):
    raise SystemExit("PART H RESULT: " + why)


def _enclosing_if(lines, i):
    """The whole-line `if` that holds line I: its text, its line, and whether I stands in its then-branch."""
    skip, then = 0, True
    for k in range(i - 1, -1, -1):
        s = lines[k].strip()
        if re.match(r"fi\b", s):
            skip += 1
        elif re.match(r"if .*; then$", s):
            if skip:
                skip -= 1
            else:
                return s, k, then
        elif skip == 0 and (s == "else" or re.match(r"elif .*; then$", s)):
            then = False
    return None, -1, False


def _owner_guard(lines, i):
    """Whether line I stands in the then-branch of an `if owner_cmds; then`, through the ifs nested in it."""
    while True:
        s, k, then = _enclosing_if(lines, i)
        if s is None:
            return False
        if s == "if owner_cmds; then":
            return then
        i = k


def _check(t, ctx, pre, mine, cat):
    """The result checks over this part's places (weakened copies of its texts are put to it)."""
    head = t[:t.index("\nset -uo pipefail\n")]
    for s, n in ((TITLE, 1), (OWN_HEAD, 1), ("# 5.18.108 must be the live plugin: ", 1), (RVC14, 1),
                 ("/root/dnb-5.18.108", 1)):
        if head.count(s) != n:
            _fail(f"the header holds {s[:50]!r} {head.count(s)} times, not {n}")
    for s in STALE_HEAD:
        if s in head:
            _fail(f"the header still holds {s!r} (5.18.108's, or RD23's)")
    for f in ctx["parth_folder_lines"]:
        if f in t:
            _fail("a folder literal partA left for this part is still there (C15)")
    src = ctx["src_text"]
    n_src = sum(1 for l in src[:src.index("\nset -uo pipefail\n")].split("\n") if len(l) > 120)
    if sum(1 for l in head.split("\n") if len(l) > 120) > n_src:
        _fail("the header holds more lines over 120 characters than the source's")
    for s in (NAMES_LINE, CHECKS_NEW, END_16385, 'OW_STEPS=""\n'):
        if t.count(s) != 1:
            _fail(f"{s[:50]!r} is not in the result once")
    i0, i1 = t.index(NAMES_LINE), t.index(END_16385)
    printed = "\n".join(l for l in t[i0:i1].split("\n") if not l.lstrip().startswith("#"))
    for s in STALE_SUMM:
        if s in printed:
            _fail(f"the summary still prints {s!r}")
    code = "\n".join(l for l in t.split("\n") if not l.lstrip().startswith("#"))
    for s in ("qf-wording-restore", "QF_RESTORE_CMD", "QD25"):
        if s in code:
            _fail(f"{s!r} is still in printed text (RD39)")
    # the verdicts (RD35)
    vo = t[t.index(CHECKS_NEW):i1]
    keys = ['[ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ] && [ "${MG093_FAIL:-0}" = "0" ]; then echo; echo "  '
            '$EXPECTED_VERSION ($MODE): PASSED. Send', f'"  $EXPECTED_VERSION ($MODE): {RD35_V}: every other check',
            '"  $EXPECTED_VERSION (after-only): NOT YET —', '"  $EXPECTED_VERSION ($MODE): $FAIL FAILED']
    pos = [vo.find(k) for k in keys]
    if any(p < 0 for p in pos) or pos != sorted(pos) or any(vo.count(k) != 1 for k in keys):
        _fail("the four verdicts are not PASSED, PASSED — 093 NOT WHOLE, NOT YET and FAILED, once each, in that order")
    if vo.count(RD35_CLOSE) != 3:
        _fail("RD35's closing is not in the 093 verdict, NOT YET's 093 line and FAILED's 093 branch")
    if vo.count(WHY93) != 1 or t.count("MG093_WHY=") != 4 or t.count("MG093_LEAD=") != 2 \
            or not 0 <= vo.find(WHY93) < vo.find('if [ "${MG093_FAIL:-0}" != "0" ]; then\n  echo\n'):
        _fail("RD35's closing reason and the lead's case are not keyed once, before 093's lead, on MG093_BROKEN, MG_WAIT "
              "and MG093_SAY (review C1, R7, N1, N2)")
    li = vo.find('if [ "${MG093_FAIL:-0}" != "0" ]; then\n  echo\n  case "$MG093_LEAD" in')
    if li < 0 or vo.find("\nfi\n", li) < 0:
        _fail("093's lead is not there (RD6)")
    lead = vo[li:vo.index("\nfi\n", li)]
    if re.search(r"AI REPL", lead, re.I) or any(lead.count(a) != 1 for a in ("    wait)", "    unread)", "    whole|partial)", "    *)")) \
            or lead.count('    unread)\n  if [ "${MG_WAIT:-}" = "unread" ]; then\n') != 1:
        _fail("093's lead says the assistant stops, or does not key on MG093_LEAD's four cases and, for unread, on "
              "MG_WAIT (review N1)")
    if vo.count('[ "${MG_SAY:-}" = "na" ]') != 2:
        _fail("NA-CA1's lead and the FAILED line's na branch are not both there (QD7)")
    fl = [l for l in vo.split("\n") if l.startswith('else echo; echo "  $EXPECTED_VERSION ($MODE): $FAIL FAILED')]
    if len(fl) != 1:
        _fail("the FAILED line is not there once")
    fp = [fl[0].find(s) for s in ('if [ "${MG_SAY:-}" = "na" ]', 'elif [ "${MG093_FAIL:-0}" != "0" ]; then echo ", and',
                                  'else echo " — send the log file')]
    if any(p < 0 for p in fp) or fp != sorted(fp) or "five switches off first" not in fl[0]:
        _fail("the FAILED line's 093 branch is not its own, before the last, or its rollback advice is not the five's")
    # the owner's steps (RD22, O-4)
    ob = vo[vo.index('OW_STEPS=""\n'):]
    arms = _arms(ob)
    L = ob.split("\n")
    at = -1
    for v in PRINTED:
        ln = f'  echo "      ${v}"'
        hit = [i for i, l in enumerate(L) if l == ln]
        if len(hit) != 1 or t.count("$" + v) != 1:
            _fail(f"{v} is not printed once, alone, in the owner's steps (and nowhere else)")
        i = hit[0]
        if i < at:
            _fail(f"{v} is out of the owner's order")
        at = i
        if v == "FW_WORDING_CMD":
            if _owner_guard(L, i):
                _fail("FW_WORDING_CMD is printed under owner_cmds (it needs no owner of the book)")
        elif not _owner_guard(L, i):
            _fail(f"{v} is not printed after `if owner_cmds; then`")
        if not L[i + 1].startswith('  echo "                    '):
            _fail(f"{v}'s line is not followed by text")
    n_oc = ob.count("\n  if owner_cmds; then\n")
    if n_oc != 7 or ob.count("  else\n" + NOCMD1 + "\n") != n_oc or NOCMD1.upper() != NOCMD1.replace("plugin.sqlite3", "PLUGIN.SQLITE3").upper():
        _fail("an owner_cmds guard's else does not say in capitals that no command can be printed")
    for s in ('OW_STEPS="h0c fw kb o15 ck h0 qf"', 'OW_STEPS="fw kb o15 ck h0 qf h0c"', 'sending) OW_STEPS="h0c" ;;',
              'OW_QW="$(rb_qw)"'):
        if ob.count(s) != 1:
            _fail(f"the owner's order {s!r} is not there once (O-4, RD33)")
    fw = arms["fw"]
    fa = [fw.find(s) for s in ("    fwamt:same)", "    interim:*|o9:same|absent:*|fw:*|legacy:*)", "    unread:*)", "    *)")]
    fwl = fw.find('  echo "      $FW_WORDING_CMD"')
    if any(p < 0 for p in fa) or fa != sorted(fa) or not fa[1] < fwl < fa[2] \
            or 'OW_C="$(kv "$OW_QW" st):$(kv "$OW_QW" amt)"' not in fw:
        _fail("the wording step is not keyed by class through rb_qw (RD32)")
    for s in ("/root/dnb-sales", "type YES", "refuses while any", "never a name or a number"):
        if s not in fw:
            _fail(f"the wording step does not say {s!r} (RVS-11)")
    for a, v in (("kb", "KB1_DRY_CMD"), ("qf", "KB2_DRY_CMD")):
        x = arms[a]
        if not 0 <= x.find(RD37[0].upper() + RD37[1:]) < x.find(f'  echo "      ${v}"'):
            _fail(f"{v} is not after \"{RD37}\" (RD37)")
    qf = arms["qf"]
    q = [qf.find(s) for s in ("    off/off)", "        yes)", '  echo "      $QF_FEES_ON_CMD"', '  echo "      $QF_FULL_ON_CMD"',
                              "        no)", "    on/on)", '  echo "      $KB2_DRY_CMD"')]
    if any(p < 0 for p in q) or q != sorted(q) or "${FW_BCD_SAY:-not read}" not in qf or "QF-CK3" not in qf:
        _fail("Part QF's switch-on is not printed only where FW_OFFFORMS reads yes, with FW_BCD_SAY and QF-CK3 (RVS-12)")
    if "a staff member's own phone" not in arms["h0"] or "staff-only test client" not in arms["h0"]:
        _fail("H0 and H0b's test number is not a staff member's own phone on a staff-only test client (RVS-13)")
    hc = arms["h0c"]
    if any(hc.count(s) != n for s, n in (("    sending)", 1), ("    none)", 1), ("  first             Part V", 1),
                                         ("  last              Part V", 2), ("Numbers the assistant never answers", 1),
                                         ("EVU-CA1 for it, deliberately", 1))):
        _fail("H0c's place or text is not RD33's and RVC-16's")
    # every display variable: printed only, inside echo's or printf's double quotes (partDV's rule)
    for v in ctx["dv109"]["vars"]:
        echo_rx = re.compile(r'\b(?:echo|printf)\b[^\n]*"[^"\n]*\$\{?' + v + r"\b")
        for l in t.split("\n"):
            if l.lstrip().startswith("#") or not re.search(r"\$\{?" + v + r"\b", l) or re.match(rf"\s*{v}=", l):
                continue
            if not echo_rx.search(l) or "$( $" + v in l or re.search(r"\beval\b", l) or f'sh -c "${v}' in l \
                    or re.search(r'[A-Za-z_][A-Za-z_0-9]*="[^"]*\$\{?' + v + r"\b", l):
                _fail(f"{v} is used other than printed: {l.strip()[:80]!r}")
    # this part's own words (the header's log rule; Z23)
    for s in mine:
        for l in s.split("\n"):
            if l.lstrip().startswith("#"):
                if len(l) > 120:
                    _fail(f"a comment line of this part is longer than 120 characters: {l[:60]!r}")
                if any(rx.search(l) for rx in ACT):
                    _fail(f"a comment of this part names a switch act: {l[:80]!r}")
        low = s.lower()
        for n in cat:
            if re.search(r"(?<![a-z0-9])" + re.escape(n) + r"(?![a-z0-9])", low):
                _fail(f"this part's text names a catalogue product or plan ({len(n)} characters)")
        if "UGX" in s:
            _fail("this part's text carries UGX")
    new_n = sorted({n for s in mine for n in NUM.findall(s)} - set(NUM.findall(pre)))
    if new_n:
        _fail(f"this part's text adds numbers of four or more digits: {new_n}")
    new_w = sorted({x for s in mine for x in WORD.findall(s)} - set(WORD.findall(pre)) - NEW_WORDS)
    if new_w:
        _fail(f"this part's text adds capitalised words not in its list: {new_w}")
