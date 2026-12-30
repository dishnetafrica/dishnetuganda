# Part SA — stage A's readings and the archived plans, for 5.18.109 (root docs/81 §R.6.3 RD11; §R.6.5 RD28, RVS-15).
# Carried from wip/derive-5.18.108/partSA.py, whose edits are spent: they turned 5.18.107's SA into 5.18.108's (the
# archived plans, SA-G1 as a refusal, SA-CA1, QF-N5's control). What is reused is its Git assertions, re-pointed, and the
# texts it wrote, rewritten where 5.18.109 makes them false (wip/derive-5.18.109/MAP.md, partSA; CRITIC.md C4–C9). Every
# anchor is 5.18.108's own text as committed in 309111b (S108), each counted there before use:
#   RD11 the readings stay readings. The settings text against v10 (SA_TXT_V10, read off the source and asserted equal to
#        scripts/assistant-text-v10.sh's V10 and to RD11's prefix) stays a plain note, unchanged. StaffJobsGate on Uganda:
#        its two notes name what it gates in 5.18.109 — Parts E and U, Part V's win-back (through NotifyGate's reminders,
#        which ask StaffJobsGate: the map's "not StaffJobsGate" is corrected here from Git), FW's withhold and its
#        follow-up strip, O15's list, the archived plans' skip and Part QF's two switches — each read off Git at the pin.
#        The plan rows QL-G1's raw read already fetches stay kept in the run's folder, no request added; QO_ROWS's and
#        qo_run's comments name their readers: SA, SA-CA1, FW-CA1 and O15-CA1.
#   RD11 SA-G1's refusal becomes a capitals note. Both stops (the kits' control not holding — NOT ESTABLISHED — and an
#        archived plan a kit names) become notes in capitals, by id, never the name, saying that Part Q already refuses
#        that kit under the live release and that the copy changes nothing there; the two ok lines lose "after the copy".
#        Its ground is read off Git, never stated: the archived skips in FeeProducts::split and PublicPriceFeed::build once
#        each at 3767406 and at the pin; split's on Uganda with no switch (its uganda return first, the skip before the
#        quote_fees_enabled return, O15's excludePlans between them at the pin); the worker's split call at both; prices.php
#        and shop.php the same files at both, each building the feed with the data folder.
#   RD11 the archived plans' notes say the plans read archived exactly true are already out of the assistant's plan list
#        and the public feed under the live release, and that 5.18.109 keeps that skip. listed= is re-labelled: getProducts'
#        own isActive rule, which no longer decides alone. The feed's and the catalogue's cache timings leave SA's texts:
#        there is no change at the copy to time (FW-CA1 names the feed's cache, RD15).
#   RVS-15, RD22 no §QF.16 in SA's printed lines: three printed "root docs/77 §QF.16, before the deploy, step 1"; they
#        now name N-QF13 alone.
#   SA-CA1 stays, a regression check on the two readers 5.18.109 changes (the cut map's after_copy_keep[2]). The sx mode
#        sets ai_plan_exclude_ids aside in memory beside Part QF's two switches: the copies carry it as live (RD10), and at
#        the pin split and build drop its ids (O15), so after the owner's O15 step a --redeploy would otherwise read a
#        failure. Its texts lose the change at the copy.
#   QD15's ground carried: lib/BurstMerge.php the same file at 3767406 and the pin, and no +/- line of the delta outside
#        tests/ names burst, so the rollback to 3767406 needs no drain (RD21, "as rb108").
#   QF-N5: the n5 mode and its note as 5.18.108 left them, asserted (cron/master.php the same file at both).
#   CRITIC C4: the vault list (S108:6404) is asserted with 'sa' and 'sx', never written — partFW is its one writer.
#   C5: the sx mode is edited in place, never by a block up to `case 'rbn':`, which stays for partEVU's and partFW's modes.
#   C6: the QO lines are partSA's. The /tmp list, the QO_ROWS block's code and qo_run's sarows= argument stay byte for byte,
#        clean anchors for partFW's product rows (RD28, fwrows); only their comments change.
#   C7: the sa_stage call line keeps its prefix `  sa_stage "$sub"   # SA, SA-G1 — 5.18.108 (root docs/77 §QF.15.3 QD17,
#        QD18)`; partEVU inserts after the line, partFW after partEVU's.
#   C8: stage R's SA-CA1 comment and heading are rewritten; `sa_after "${ICODE_R:-}"` stays for partEVU and partFW.
#   C9: qf_stage's comment (its first three lines; partT keeps "# Sets QF_G1 …", S108:8578) and stage A's comment and
#        heading name every check 5.18.109 runs in qf_stage: MG-G1 for 093, EVU-G1 and EVU-N1, SA-G1 a note, WB-N1,
#        FW-G1 (a)–(d) and FW-N1. Parts that run later write most of them: the codes this part names ahead of them are
#        handed on in ctx["named_ahead"], for partZ to assert each printed by the whole script.
#   partFW's functions go after sa_arch's `}` and before `# sa_after INST_ROOT …`: that line stays byte for byte.
#   CRIT-2 (the review of cut 2): the older WhatsApp auto-reply's three switches, shopbot_ai_url and ai_tools_token,
#        read at stage A right after ECO Bank's switch as cfg_switch reads every switch, a class and never a value —
#        a note, AR_SAY, which partH's summary prints beside F-AC1; the gates its comment states read off Git at the
#        pin first (AR_FACTS).
import re, json, subprocess
from d109lib import git

KIT_OPTIONS = ["standard", "mini"]   # ConnectionQuote::OPTIONS at the pin (asserted)
ROWS_F = "$CIH_BASE/sa-plans.json"   # the plan rows' file in the run's folder (container /tmp), written by QO_PHP remote at stage A
V10_SCRIPT = "scripts/assistant-text-v10.sh"
DESIGN = "docs/81-uganda-price-hi-same-day-leads-5-18-109-design.md"
# the codes this part's texts name before the part that writes them has run (CRITIC C9), with that part
NAMED_AHEAD = (("EVU-G1", "partEVU"), ("EVU-N1", "partEVU"), ("WB-N1", "partEVU"), ("FW-G1", "partFW"), ("FW-N1", "partFW"),
               ("FW-CA1", "partFW"), ("O15-CA1", "partFW"))
ME_HEAD = "# ── 5.18.108: master's own record after the copy"   # the next block's head (partME's): the SA block's end
# CRIT-2 (the review of cut 2): the older WhatsApp auto-reply. The lines at the pin its comment rests on (file, line,
# each once), the ECO Bank line it follows at stage A, and the block itself
AR_FACTS = (("lib/WaMessageProcessor.php",
             "        if (empty($this->config['wa_bot_enabled']) && empty($this->config['wa_auto_reply_enabled'])) {"),
            ("lib/WaMessageProcessor.php",
             "        if ($channel === 'accounts' && empty($this->config['wa_accounts_autoreply_enabled'])) {"),
            ("lib/WaAutoReplyService.php",
             "        if ($channel === 'accounts' && empty($this->config['wa_accounts_autoreply_enabled'])) {"),
            ("wa_webhook.php", "$config = $store->load('kyc_config.json') ?? [];"),
            ("cron_wa_sync.php", "$config  = $store->load('kyc_config.json') ?? [];"),
            ("workers/AiReplyWorker.php", "        if (trim((string)($this->config['shopbot_ai_url'] ?? '')) !== '') {\n"
                                         "            $external = $this->askShopBot($context);"),
            ("ai_tools.php", "$expected = trim((string)($config['ai_tools_token'] ?? ''));\nif ($expected === '') {\n"
                             "    toolsRespond(503, ['ok' => false, 'error' => 'Tool API is not configured']);"))
AR_ANCHOR = ('echo "  ECO Bank switch ${BK_BEFORE}   ($BK_KEY in the configuration files / the store row — BankGate reads the '
             'files; this run never changes it)"\n')
AR_BLOCK = r'''# 5.18.109 (root docs/82 §AC.16; the review of cut 2): the older WhatsApp auto-reply, whose balance answer F-AC1
# changes. It answers only with wa_bot_enabled or wa_auto_reply_enabled on, and on the accounts line only with
# wa_accounts_autoreply_enabled on too (lib/WaMessageProcessor.php, lib/WaAutoReplyService.php), and its callers read
# the store row (wa_webhook.php, cron_wa_sync.php); shopbot_ai_url set sends the assistant to the external brain
# (workers/AiReplyWorker.php), and the tools API answers only where ai_tools_token is set (ai_tools.php). Each is read
# here as every switch is (cfg_switch: the files, then the store row), said as a class and never as a value — the two
# settings as set or unset. A note, never a refusal; the summary prints it beside F-AC1 (AR_SAY).
ar_set() { case "$1" in on|off) printf set ;; absent) printf unset ;; *) printf '%s' "$1" ;; esac; }
AR_SAY=""
for ar_k in wa_bot_enabled wa_auto_reply_enabled wa_accounts_autoreply_enabled ai_tools_token shopbot_ai_url; do
  ar_v="$(cfg_switch "$ar_k" ar)"; ar_v="${ar_v#ar=}"
  case "$ar_k" in ai_tools_token|shopbot_ai_url) ar_v="$(ar_set "${ar_v%%/*}")/$(ar_set "${ar_v#*/}")" ;; esac
  AR_SAY="$AR_SAY${AR_SAY:+, }$ar_k $ar_v"
done
note "the older WhatsApp auto-reply, whose balance answer F-AC1 changes (root docs/82 §AC.16), as stage A reads its switches (files/store, never a value): $AR_SAY — it answers only with wa_bot_enabled or wa_auto_reply_enabled on, and on the accounts line only with wa_accounts_autoreply_enabled on too, by the store row"
'''

# ── the texts; each old one is asserted once in S108 by the edit that replaces it ──
QO_OLD = ("                                // these very rows, no request of their own (QL-G1's and Q-CA3's counts unchanged): each row's id, name\n"
          "                                // and archived and isActive flags as uCRM returned them, nothing else, in a 0600 file in the run's\n"
          "                                // folder (sarows=, stage A only), never printed\n")
QO_NEW = ("                                // and since 5.18.109 for FW-CA1 and O15-CA1 too (root docs/81 §R.6 RD11) — these very rows, no request\n"
          "                                // of their own (QL-G1's and Q-CA3's counts unchanged): each row's id, name and archived and isActive\n"
          "                                // flags as uCRM returned them, nothing else, in a 0600 file in the run's folder (sarows=, stage A\n"
          "                                // only), never printed\n")
QR_OLD = "  # run's folder (sarows=), for SA and SA-CA1\n"
QR_NEW = "  # run's folder (sarows=), for SA and SA-CA1, and since 5.18.109 for FW-CA1 and O15-CA1 too (root docs/81 §R.6 RD11)\n"

SX_OLD = ("                   // (PluginConfig::read) with quote_fees_enabled and connection_quote_full_enabled set aside in memory: the\n"
          "                   // rule with no switch, alone. Prints sx=read ug= rows= split= feed= — the ids each left out, sorted,\n")
SX_NEW = ("                   // (PluginConfig::read) with quote_fees_enabled and connection_quote_full_enabled set aside in memory, and\n"
          "                   // since 5.18.109 ai_plan_exclude_ids too (root docs/81 §R.6 RD10, RD11: the copies carry it as live, and\n"
          "                   // the pin's split and build drop its ids — O15, judged apart): the rule with no switch and no list,\n"
          "                   // alone. Prints sx=read ug= rows= split= feed= — the ids each left out, sorted,\n")
UNSET_OLD = "        unset($c['quote_fees_enabled'], $c['connection_quote_full_enabled']);\n"
UNSET_NEW = "        unset($c['quote_fees_enabled'], $c['connection_quote_full_enabled'], $c['ai_plan_exclude_ids']);\n"

SA_HEAD_OLD = "# ── 5.18.108: stage A's notes and the archived plans (SA, SA-G1; root docs/77 §QF.15.3 QD15, QD17, QD18, QD34) ──"
SA_HEAD_NEW = "# ── 5.18.108, carried by 5.18.109: stage A's notes and the archived plans (SA, SA-G1; root docs/81 §R.6 RD11) "
SA_HEAD_LAST = "# run's folder (cih_done, and the trap)."
SA_COMMENT = r'''# Read-only, at stage A (a deploy and --check), on QF-G1's copy through the PIN's code (P3B_PIN); notes — counts, ids and
# fixed words, never a name, a price or a text — and, since 5.18.109, no refusal: SA-G1, 5.18.108's one refusal here
# (root docs/77 §QF.15.3 QD18), is a note in capitals, because the archived plans' skip it guarded is live under 3767406
# and a 5.18.109 copy changes nothing there (RD11). 5.18.107's notes on wa_no_ai, the burst marks still waiting (no drain
# before a rollback, QD15 — 3767406 runs the same burst code as the pin) and OFFICE_LOCATION retired at 5.18.108: 092
# and W.3 are live since 30 Nov. What SA notes:
#   - the settings text: bot_custom_instructions, trimmed, its sha256 prefix against v10's recorded one (SA_TXT_V10,
#     QD17; RD11) — v10 or not v10, in the workers' view and the store row, never the text and never a hash; a plain note;
#   - StaffJobsGate::applies as the workers read it (PluginConfig::read): the gate of Parts E and U, of Part V's win-back
#     (through NotifyGate's reminders, which ask it), of FW's withhold and its follow-up strip, of O15's list, of the
#     archived plans' skip and of Part QF's two switches — false is a note in capitals;
#   - the uCRM service plans read archived (QD18), from QL-G1's own raw read of service-plans?limit=500 through the
#     plugin's own client — qo_run a keeps those rows (id, name and the two flags) in the run's folder, with no request
#     of their own, for SA-CA1, FW-CA1 and O15-CA1 too (RD11): how many read archived exactly true, their ids and how
#     many of them getProducts' own rule (isActive not false) would keep. On Uganda, with no switch, the live 3767406
#     already leaves them out of the assistant's plan list and of the public price feed, and 5.18.109 keeps that skip:
#     the copy changes nothing for them. Any other form of the flag (present, neither true nor false) is a note in
#     capitals: only true counts, as in the staff forms;
#   - SA-G1: a plan read archived exactly true whose name is one Part Q's catalogue gives a kit is a note in capitals,
#     by id, never by name — Part Q's quotation already refuses that kit under the live 3767406, and the owner decides
#     in uCRM. The catalogue is the pin's assets/shop/catalogue.json, from Git (P3B_PIN carries no assets/), its kits
#     with an option, their plans matched by ShopCatalogue::nameKey as ConnectionQuote matches them; its control, the
#     kits' plans read (SA_KITS, from Git). Where the control does not hold while a plan reads archived true, a note in
#     capitals too (NOT ESTABLISHED). Where the rows were not read at all, a note in capitals: N-QF13
#     (scripts/part-e-readings.sh, read-only) reads them.
# After the copy SA-CA1 (sa_after, stage R) reads the same rows through the INSTALLED code, a regression check since
# 5.18.109. The rows' file goes with the run's folder (cih_done, and the trap).'''

SS_OLD = ("# sa_stage SUB — stage A (a deploy and --check), on QF-G1's copy (SUB) through the pin's code: SA's notes, and SA-G1 (a\n"
          "# refusal: nothing changed). Sets SA_ROWS_F (the rows' file, for SA-CA1), SA_ARCH (the ids read archived exactly true,\n"
          "# \"-\" for none) and SA_ARCH_N, or leaves them empty where the rows were not read.\n")
SS_NEW = ("# sa_stage SUB — stage A (a deploy and --check), on QF-G1's copy (SUB) through the pin's code: SA's notes and SA-G1's (a\n"
          "# note, never a refusal, since 5.18.109). Sets SA_ROWS_F (the plan rows' file, for SA-CA1, FW-CA1 and O15-CA1), SA_ARCH\n"
          "# (the ids read archived exactly true, \"-\" for none) and SA_ARCH_N, or leaves them empty where the rows were not read\n"
          "# or their counts could not be read: a later check reads an empty SA_ROWS_F as \"not read\".\n")

UG1_OLD = r'''        1) note "SA StaffJobsGate::applies reads Uganda as the workers read it (PluginConfig::read) — the gate every $EXPECTED_VERSION part needs, the archived plans' skip among them" ;;''' + "\n"
UG1_NEW = r'''        1) note "SA StaffJobsGate::applies reads Uganda as the workers read it (PluginConfig::read) — the gate of Parts E and U, of Part V's win-back (through NotifyGate's reminders, which ask it), of FW's withhold and its follow-up strip, of O15's list, of the archived plans' skip and of Part QF's two switches" ;;''' + "\n"
UG0_OLD = r'''        0) note "SA STAFFJOBSGATE::APPLIES IS FALSE ON THIS BOOK'S SETTINGS, AS THE WORKERS READ THEM — EVERY $EXPECTED_VERSION PART IS GATED ON IT, THE ARCHIVED PLANS' SKIP AMONG THEM: NONE OF THEM ACTS ON THIS SERVER WHILE IT READS FALSE" ;;''' + "\n"
UG0_NEW = r'''        0) note "SA STAFFJOBSGATE::APPLIES IS FALSE ON THIS BOOK'S SETTINGS, AS THE WORKERS READ THEM — PARTS E AND U, PART V'S WIN-BACK (THROUGH NOTIFYGATE'S REMINDERS, WHICH ASK IT), FW'S WITHHOLD AND ITS FOLLOW-UP STRIP, O15'S LIST, THE ARCHIVED PLANS' SKIP AND PART QF'S TWO SWITCHES ARE GATED ON IT: NONE OF THEM ACTS ON THIS SERVER WHILE IT READS FALSE" ;;''' + "\n"

SAC_OLD = "# sa_arch LINE — the archived plans' notes and SA-G1, on the sa mode's line (root docs/77 §QF.15.3 QD18, QD34)\n"
SAC_NEW = ("# sa_arch LINE — the archived plans' notes and SA-G1's, on the sa mode's line (root docs/77 §QF.15.3 QD18; root docs/81\n"
           "# §R.6 RD11: SA-G1 a note in capitals since 5.18.109, never a refusal)\n")

NR_OLD = r''' — NOT ESTABLISHED, SA-G1 TOO: N-QF13 (scripts/part-e-readings.sh, read-only) SAYS WHICH PLANS READ archived EXACTLY true, BEFORE THE DEPLOY (root docs/77 §QF.16, before the deploy, step 1); SA-CA1 judges nothing after the copy"''' + "\n"
NR_NEW = r''' — NOT ESTABLISHED, SA-G1 TOO: N-QF13 (scripts/part-e-readings.sh, read-only) SAYS WHICH PLANS READ archived EXACTLY true; SA-CA1 judges nothing after the copy"''' + "\n"
N0_OLD = r'''— $EXPECTED_VERSION's skip of archived plans (on Uganda, from the copy, with no switch) leaves none out (root docs/77 §QF.15.3 QD18)"''' + "\n"
N0_NEW = r'''— the archived plans' skip, on Uganda with no switch, live under $BASELINE_VERSION and kept by $EXPECTED_VERSION, leaves none out (root docs/77 §QF.15.3 QD18; root docs/81 §R.6 RD11)"''' + "\n"
N1A_OLD = "$li of them in the assistant's plan list today ($BASELINE_VERSION leaves out only isActive false)"
N1A_NEW = "$li of them not isActive false (getProducts' own rule would keep those; the archived plans' skip leaves them out)"
N1B_OLD = r''' — from the copy, on Uganda, with no switch, $EXPECTED_VERSION leaves every one out of the assistant's plan list (after its 60-second catalogue cache) and of the public price feed, which the website reads up to 10 minutes later (public_prices_cache.json; browsers max-age=300) (root docs/77 §QF.12, §QF.15.3 QD18, QD34); SA-CA1 reads the installed code on these rows after the copy"; fi''' + "\n"
N1B_NEW = r''' — on Uganda, with no switch, the live $BASELINE_VERSION already leaves every one out of the assistant's plan list and of the public price feed, and $EXPECTED_VERSION keeps that skip: the copy changes nothing for them (root docs/77 §QF.12, §QF.15.3 QD18; root docs/81 §R.6 RD11); SA-CA1 reads the installed code on these rows after the copy"; fi''' + "\n"
OT_OLD = r'''$EXPECTED_VERSION LEAVES OUT ONLY archived EXACTLY true, AS THE STAFF FORMS DO, SO THESE STAY IN THE ASSISTANT'S PLAN LIST AND THE PUBLIC FEED — THE OWNER DECIDES BEFORE THE SWITCH-ON'S PLAN STEP (root docs/77 §QF.16, before the deploy, step 1)"''' + "\n"
OT_NEW = r'''$BASELINE_VERSION AND $EXPECTED_VERSION LEAVE OUT ONLY archived EXACTLY true, AS THE STAFF FORMS DO, SO THESE STAY IN THE ASSISTANT'S PLAN LIST AND THE PUBLIC FEED — THE OWNER DECIDES IN uCRM WHETHER EACH IS MEANT TO BE ARCHIVED; N-QF13 (scripts/part-e-readings.sh, read-only) READS THEM BY ID (root docs/77 §QF.15.3 QD18; root docs/81 §R.6 RD11)"''' + "\n"

G1_FIRST = '  if [ "$t" = "0" ]; then ok "SA-G1 no uCRM service plan reads archived exactly true'
G1_LAST = '  ok "SA-G1 none of the $t plan(s) read archived exactly true is a plan'
G1_NEW = r'''  if [ "$t" = "0" ]; then ok "SA-G1 no uCRM service plan reads archived exactly true — none of Part Q's kit plans is out of the assistant's list for being archived (root docs/81 §R.6 RD11)"; return 0; fi
  [ "$kn" = "$SA_KITS" ] || { note "SA-G1 NOT ESTABLISHED — $t uCRM SERVICE PLAN(S) READ archived EXACTLY true (IDS $ids), AND PART Q'S CATALOGUE COULD NOT BE READ TO SAY WHETHER ONE OF THEM IS A KIT'S PLAN (its kits' plans read: ${kn:-none}, $SA_KITS expected — the pin's assets/shop/catalogue.json, from Git). AN ARCHIVED KIT PLAN IS ALREADY OUT OF THE ASSISTANT'S PLAN LIST ON UGANDA UNDER THE LIVE $BASELINE_VERSION, SO PART Q ALREADY REFUSES ITS KIT ON EVERY TURN, AND THE COPY CHANGES NOTHING THERE: N-QF13 (scripts/part-e-readings.sh, read-only) READS THE PLANS BY ID — A NOTE, NEVER A REFUSAL (root docs/81 §R.6 RD11)"; return 0; }
  [ "$k" = "-" ] || { note "SA-G1 THE uCRM SERVICE PLAN(S) #$(printf '%s' "$k" | sed 's/,/, #/g') READ archived EXACTLY true AND CARRY THE NAME OF A PLAN PART Q'S CATALOGUE GIVES A KIT — ON UGANDA THE LIVE $BASELINE_VERSION ALREADY LEAVES THEM OUT OF THE ASSISTANT'S PLAN LIST, SO PART Q'S QUOTATION ALREADY REFUSES THAT KIT ON EVERY TURN; $EXPECTED_VERSION KEEPS THAT SKIP, AND THE COPY CHANGES NOTHING THERE. THE OWNER DECIDES IN uCRM WHETHER THE PLAN IS MEANT TO BE ARCHIVED. By id, never the name — a note, never a refusal (root docs/81 §R.6 RD11)"; return 0; }
  ok "SA-G1 none of the $t plan(s) read archived exactly true is a plan Part Q's catalogue gives a kit (its $SA_KITS kits' plans, from the pin's catalogue, matched as ConnectionQuote matches them) — none of Part Q's kit plans is out of the assistant's list for being archived"'''

SAF_FIRST = "# sa_after INST_ROOT — SA-CA1, after the copy (stage R; root docs/77 §QF.15.3 QD18, QD34): on a fresh copy, through the\n"
SAF_OLD = "# reads none (VN-CA4's and OF-CA3's form, root docs/77 §QF.15.3 QD8). Reports; never stops.\n"
SAF_NEW = ("# reads none (VN-CA4's and OF-CA3's form, root docs/77 §QF.15.3 QD8). Since 5.18.109 (root docs/81 §R.6 RD11) a\n"
           "# regression check: the skip is live under 3767406, so the copy changes nothing there, but 5.18.109 changes both\n"
           "# readers — FW's withhold runs first and O15's list after the skip, both on Uganda — and the copies carry\n"
           "# ai_plan_exclude_ids as live (RD10), so the sx mode sets it aside in memory beside Part QF's two switches: the\n"
           "# archived flag alone decides. Reports; never stops.\n")
AO_OLD = r''' The website reads the change up to 10 minutes after the copy (public_prices_cache.json; browsers max-age=300; root docs/77 §QF.15.3 QD34)"; return 0; fi''' + "\n"
AO_NEW = r''' The skip is live under $BASELINE_VERSION and $EXPECTED_VERSION keeps it: a regression check (root docs/81 §R.6 RD11)"; return 0; fi''' + "\n"
OK_OLD = r''' The assistant's list follows after its 60-second catalogue cache; the website up to 10 minutes after the copy (public_prices_cache.json; browsers max-age=300; root docs/77 §QF.15.3 QD18, QD34)"''' + "\n"
OK_NEW = r''' Part QF's two switches and ai_plan_exclude_ids were set aside in memory; the skip is live under $BASELINE_VERSION and kept by $EXPECTED_VERSION — a regression check (root docs/77 §QF.15.3 QD18; root docs/81 §R.6 RD11)"''' + "\n"

QS_OLD = ("# qf_stage — QF-G1–QF-G3, MG-G1, LK-G1, NS-G1, QF-N1–QF-N7, SA and SA-G1 (MG-G1, NS-G1 and SA since 5.18.107, root\n"
          "# docs/76 §T.3–§T.5; NS-G1's two switches, SA's v10 and SA-G1 since 5.18.108, root docs/77 §QF.15.3 QD10, QD17, QD18),\n"
          "# stage A, before anything changes (a deploy and --check): on copies,\n")
QS_NEW = ("# qf_stage — QF-G1–QF-G3, MG-G1, LK-G1, NS-G1, EVU-G1, QF-N1–QF-N7, SA and SA-G1, WB-N1, FW-G1 (a)–(d) and FW-N1 (MG-G1,\n"
          "# NS-G1 and SA since 5.18.107, root docs/76 §T.3–§T.5; NS-G1's two switches, SA's v10 and SA-G1 since 5.18.108, root\n"
          "# docs/77 §QF.15.3 QD10, QD17, QD18; since 5.18.109, root docs/81 §R.6: MG-G1's two states for 093, RD5 and RD27; EVU-G1\n"
          "# and EVU-N1 on Parts E, V and U's switches and the other five new keys, RD8; SA-G1 a note in capitals, never a\n"
          "# refusal, RD11; WB-N1, RD13 and RD33; FW-G1 (a)–(d), RD12; FW-N1, RD14), stage A, before anything changes (a deploy\n"
          "# and --check): on copies,\n")
CALL_KEEP = '  sa_stage "$sub"   # SA, SA-G1 — 5.18.108 (root docs/77 §QF.15.3 QD17, QD18)'   # partEVU's and partFW's anchor (C7)
CALL_OLD = CALL_KEEP + ": stage A's notes on this copy, through the pin's code, and the archived plans; SA-G1 refuses where one is a kit's plan (nothing changed)\n"
CALL_NEW = CALL_KEEP + "; 5.18.109 (root docs/81 §R.6 RD11): stage A's notes on this copy, through the pin's code, and the archived plans; SA-G1 a note in capitals where one is a kit's plan, never a refusal; the plan rows kept for SA-CA1, FW-CA1 and O15-CA1\n"

SC_OLD = ("  # NS-G1 judges Part QF's two switches; SA notes the settings text against v10, StaffJobsGate and the uCRM plans read\n"
          "  # archived, and SA-G1 refuses where one of them is a kit's plan in Part Q's catalogue (5.18.107's notes on wa_no_ai,\n"
          "  # the burst marks and OFFICE_LOCATION retired). On copies,\n")
SC_NEW = ("  # NS-G1 judges Part QF's two switches; SA notes the settings text against v10, StaffJobsGate and the uCRM plans read\n"
          "  # archived, and SA-G1 refused where one of them was a kit's plan in Part Q's catalogue (5.18.107's notes on wa_no_ai,\n"
          "  # the burst marks and OFFICE_LOCATION retired). 5.18.109 (root docs/81 §R.6): MG-G1 accepts 093 absent (a first\n"
          "  # deploy) or whole (RD5, RD27); EVU-G1 refuses where a switch of Parts E, V or U reads on, and EVU-N1 reports the\n"
          "  # other five new keys (RD8); SA-G1 is a note in capitals, never a refusal: the archived plans' skip is live under\n"
          "  # 3767406 (RD11); WB-N1 counts today's win-back (RD13, RD33); FW-G1 (a)–(d) reads the tax texts (live, read-only),\n"
          "  # the withheld product, the standard records and the KYC devices, and FW-N1 the follow-ups FW's strip revives (RD12,\n"
          "  # RD14): notes. On copies,\n")
HD_OLD = "  hdr \"A. The sales follow-up (5.18.104, Part F's QF, kept live by 5.18.105's LK; 5.18.107's MG-G1, NS-G1 and SA; 5.18.108's NS-G1 and SA-G1; read-only, on copies through the pin's code)\"\n"
HD_NEW = "  hdr \"A. The sales follow-up (5.18.104, Part F's QF, kept live by 5.18.105's LK; 5.18.107's MG-G1, NS-G1 and SA; 5.18.108's NS-G1 and SA-G1; 5.18.109's MG-G1 for 093, EVU-G1, WB-N1, FW-G1 and FW-N1, and SA-G1 a note; read-only, on copies through the pin's code)\"\n"

R_CALL = 'sa_after "${ICODE_R:-}"\n'   # partEVU's and partFW's anchor in stage R (C8), kept
R_OLD = ("# archived 1 kept; in --after-only one note, the deploy run judging it. Reports; never stops.\n"
         "hdr \"R. The archived uCRM plans, installed (5.18.108, SA-CA1; read-only — stage A's rows through the installed code on a fresh copy, no uCRM request)\"\n"
         + R_CALL)
R_NEW = ("# archived 1 kept; in --after-only one note, the deploy run judging it. Since 5.18.109 (root docs/81 §R.6 RD11) a\n"
         "# regression check: the skip is live under 3767406 and the copy changes nothing there, while 5.18.109 changes both\n"
         "# readers (FW's withhold, O15's list; ai_plan_exclude_ids set aside in memory). Reports; never stops.\n"
         "hdr \"R. The archived uCRM plans, installed (5.18.108's SA-CA1, kept by 5.18.109 as a regression check; read-only — stage A's rows through the installed code on a fresh copy, no uCRM request)\"\n"
         + R_CALL)


def _namekey(s):
    return re.sub(r"\s+", " ", s).strip().lower()   # ShopCatalogue::nameKey (asserted below), for the catalogue's ASCII names


def _code_count(t, s):
    # occurrences in the shell's and the PHP's code lines, comments set aside
    return sum(l.count(s) for l in t.split("\n") if not l.lstrip().startswith(("#", "//")))


def apply(doc, ctx):
    repo, pin, base, plugin, dev, src = ctx["repo"], ctx["pin_full"], ctx["base_full"], ctx["plugin"], ctx["dev"], ctx["src_text"]

    def show(c, f):
        return git(repo, "show", f"{c}:{plugin}/{f}").decode()

    def same(f):
        return git(repo, "rev-parse", f"{base}:{plugin}/{f}") == git(repo, "rev-parse", f"{pin}:{plugin}/{f}")

    def once(text, s, what, n=1):
        if text.count(s) != n:
            raise SystemExit(f"PART SA: {what} is not as SA reads it ({text.count(s)} found, {n} expected): {s[:110]!r}")

    def method(text, sig, what):
        # a PHP method's text: from its signature, which must occur once, to the next method's doc comment or signature
        once(text, sig, what)
        i = text.index(sig)
        ends = [k for k in (text.find("\n    /**", i), text.find("\n    public static function ", i + len(sig)),
                            text.find("\n    private static function ", i + len(sig))) if k > 0]
        return text[i:min(ends) if ends else len(text)]

    # ══ Git assertions first ══
    # ── RD11's settings text: v10's prefix and the kits' count, read off the source, never typed ──
    m = re.findall(r'(?m)^SA_TXT_V10="([0-9a-f]{12})"; SA_KITS=([0-9]+); SA_ROWS_F=""; SA_ARCH=""; SA_ARCH_N=""$', doc.t)
    if len(m) != 1:
        raise SystemExit("PART SA: the source's SA_TXT_V10 line is not there once")
    v10, kits_src = m[0][0], int(m[0][1])
    full = re.findall(r'(?m)^V10="([0-9a-f]{64})"$', git(dev, "show", f"HEAD:{V10_SCRIPT}").decode())
    if len(full) != 1 or full[0][:12] != v10:
        raise SystemExit(f"PART SA: {V10_SCRIPT}'s V10 is not the source's SA_TXT_V10")
    rd = git(dev, "show", f"HEAD:{DESIGN}").decode()
    for s in ("the settings text v10 (`" + v10 + "`), a plain note", "**SA-G1's refusal becomes a capitals note:**",
              "the plan rows kept for FW-CA1 and O15-CA1 (no request added)"):
        once(rd, s, "root docs/81 §R.6.3 RD11")

    # ── the kits: the distinct plans the catalogue's kits name, the same at 3767406 (live at stage A) and the pin, and
    #    SA_KITS (the sa mode's positive control) their count ──
    def kit_plans(c):
        d = json.loads(show(c, "assets/shop/catalogue.json"))
        ps = [str(it["plan"]) for it in d.get("items", []) if isinstance(it, dict) and it.get("kind") == "kit"
              and str(it.get("option", "")).strip() in KIT_OPTIONS and str(it.get("plan", "")).strip()]
        if any(not p.isascii() for p in ps):
            raise SystemExit("PART SA: a kit's plan name is not ASCII — nameKey's mb_strtolower is not read here")
        return {_namekey(p) for p in ps}
    kp = kit_plans(pin)
    if not kp or kp != kit_plans(base) or len(kp) != kits_src:
        raise SystemExit("PART SA: the catalogue's kit plans are empty, differ between 3767406 and the pin, or are not SA_KITS")
    sc = show(pin, "lib/ShopCatalogue.php")
    for s in ("const FILE = 'assets/shop/catalogue.json';", "public static function load(string $pluginRoot): array",
              "        return mb_strtolower(trim((string)preg_replace('/\\s+/u', ' ', $name)));",
              "            if ($item['kind'] === 'kit' && in_array($opt, ['" + "', '".join(KIT_OPTIONS) + "'], true)) {"):
        once(sc, s, "ShopCatalogue (load, nameKey, a kit's plan)")
    cq = show(pin, "lib/ConnectionQuote.php")
    for s in ("    public const OPTIONS = ['" + "', '".join(KIT_OPTIONS) + "'];",
              "                $planName  = trim((string)($e['plan'] ?? ''));",
              "                $plan = self::exactlyOne(self::byKeys($plans, [ShopCatalogue::nameKey($planName) => true]), 'the plan ' . $planName);"):
        once(cq, s, "ConnectionQuote's kit plans")
    doc.must("in_array((string)($it['option'] ?? ''), ['" + "', '".join(KIT_OPTIONS) + "'], true)", 1,
             why="the sa mode's kit rule is ConnectionQuote's options")

    # ── QD15's ground, for the head comment's "3767406 runs the same burst code as the pin" (no drain, RD21) ──
    if not same("lib/BurstMerge.php"):
        raise SystemExit("PART SA: lib/BurstMerge.php differs between 3767406 and the pin — the rollback's no-drain would not hold")
    def _pm(l):   # a changed line of the diff: a tuple, since "" is in "+-" (review DERIVATION-5)
        return l[:1] in ("+", "-") and not l.startswith(("+++", "---"))
    if _pm("") or not (_pm("+a") and _pm("-a")) or _pm("+++ b") or _pm("--- b") or _pm(" a"):
        raise SystemExit("PART SA: QD15's line test is not what its control reads (an empty line is no line of the delta)")
    pm = [l for l in git(repo, "diff", "-U0", base, pin, "--", plugin, f":!{plugin}/tests").decode().split("\n")
          if _pm(l)]
    burst = [l for l in pm if re.search(r"burst", l, re.I)]
    if not pm or burst:
        raise SystemExit(f"PART SA: the delta outside tests/ reads no line, or names burst ({len(burst)} line(s)) — QD15's no-drain would not hold")
    w = "workers/AiReplyWorker.php"
    if show(base, w).count("BurstMerge::") != show(pin, w).count("BurstMerge::") or not show(pin, w).count("BurstMerge::"):
        raise SystemExit("PART SA: the worker's BurstMerge:: calls differ between 3767406 and the pin")

    # ── what the sa and sx modes load, at the pin (stage A reads through the pin's code; the installed code after the copy
    #    is the pin's) — the two require lists as the source writes them ──
    for mode, libs in (("sa", ["bootstrap_data", "timezone", "UtcClock", "PluginConfig", "TenantProfile", "StaffJobsGate", "ShopCatalogue"]),
                       ("sx", ["bootstrap_data", "timezone", "UtcClock", "PluginConfig", "TenantProfile", "StaffJobsGate", "FeeProducts",
                               "PublicPriceFeed", "DishNetTools"])):
        doc.must("foreach (['" + "', '".join(libs) + "'] as $l) require_once $root . '/lib/' . $l . '.php';", 1,
                 why=f"the {mode} mode's requires")
        for l in libs:
            git(repo, "cat-file", "-e", f"{pin}:{plugin}/lib/{l}.php")
    if not same("lib/PluginConfig.php"):
        raise SystemExit("PART SA: lib/PluginConfig.php differs between 3767406 and the pin")
    once(show(pin, "lib/PluginConfig.php"), "public static function read(string $pluginRoot, string $dataDir): array", "PluginConfig::read")

    # ── RD11's ground: the archived skip is live under 3767406, on Uganda with no switch, in the assistant's plan list and the
    #    public feed, and the pin keeps it — FeeProducts::split, its caller in the worker, PublicPriceFeed::build and its pages ──
    SPLIT = "public static function split(array $data, array $config, ?string $dataDir, string $pluginRoot = ''): array"
    UG_RET = "        if (!self::uganda($config, $dataDir)) return $data;"
    ARCH = "                    && $p['_raw']['archived'] === true) {"
    QF_RET = "        if (!self::truthy($config['quote_fees_enabled'] ?? null)) return $data;"
    EXCL = "        $data = self::excludePlans($data, $config, $dataDir);"
    for c in (base, pin):
        fp = show(c, "lib/FeeProducts.php")
        b = method(fp, SPLIT, f"FeeProducts::split at {c[:7]}")
        once(fp, ARCH, f"split's archived skip at {c[:7]} (in the file once: split's)")
        once(b, QF_RET, f"split's quote_fees_enabled return at {c[:7]}")
        if not b.startswith(SPLIT + "\n    {\n" + UG_RET + "\n") or not b.index(ARCH) < b.index(QF_RET):
            raise SystemExit(f"PART SA: at {c[:7]} split() does not return first off Uganda, or its archived skip is not before "
                             "its quote_fees_enabled return — not switchless")
        once(fp, "public static function uganda(array $config, ?string $dataDir): bool", f"FeeProducts::uganda at {c[:7]}")
        once(fp, "            return StaffJobsGate::applies($config, ($dataDir !== null && $dataDir !== '') ? $dataDir : null);",
             f"FeeProducts::uganda's gate at {c[:7]}")
        if c == base:
            once(fp, "ai_plan_exclude_ids", "3767406's FeeProducts reading no ai_plan_exclude_ids", n=0)
        else:
            once(b, EXCL, "split's excludePlans (O15)")
            if not b.index(ARCH) < b.index(EXCL) < b.index(QF_RET):
                raise SystemExit("PART SA: at the pin O15's excludePlans is not between split's archived skip and its quote_fees_enabled return")
            for s in ("        $ids = array_flip(self::planExcludeIds($config));",
                      "        $v = is_scalar($config['ai_plan_exclude_ids'] ?? null) ? trim((string)$config['ai_plan_exclude_ids']) : '';",
                      "public static function on(array $config, ?string $dataDir): bool",
                      "public static function fullOn(array $config, ?string $dataDir): bool"):
                once(fp, s, "FeeProducts at the pin (O15's list, Part QF's two switches)")
            once(fp, "        return self::uganda($config, $dataDir);", "on() and fullOn() on Uganda", n=2)
        once(show(c, w), "$products['data'] = \\FeeProducts::split((array)$products['data'], (array)($this->config ?? []),",
             f"the worker's split call at {c[:7]} (the assistant's plan list)")
    for c in (base, pin):
        pf = show(c, "lib/PublicPriceFeed.php")
        for s in ("public static function build(array $servicePlans, array $products, array $config, ?string $dataDir = null): array",
                  "            $ugFeed = FeeProducts::uganda($config, $dataDir);",
                  "            if ($ugFeed && is_array($p) && array_key_exists('archived', $p) && $p['archived'] === true) continue;",
                  "            if ($name === '' || $price === null || !$keep($name)) continue;"):
            once(pf, s, f"PublicPriceFeed::build at {c[:7]}")
        if c == pin:
            for s in ("            $exFeed = array_flip(FeeProducts::planExcludeIds($config));",
                      "            if ($exFeed !== [] && is_array($p) && isset($exFeed[(int)($p['id'] ?? 0)])) continue;"):
                once(pf, s, "PublicPriceFeed::build's O15 list at the pin")
    for f in ("prices.php", "shop.php"):
        if not same(f):
            raise SystemExit(f"PART SA: {f} differs between 3767406 and the pin")
        once(show(pin, f), "PublicPriceFeed::build($plans, $products, $config, $dataDir)", f"{f}'s feed, built with the data folder")
    # DishNetTools: mapServicePlan (sx) and getProducts' isActive rule (listed=), each once at both commits (cut 2
    # changes the file elsewhere; the two methods are compared whole below)
    for c in (base, pin):
        dt = show(c, "lib/DishNetTools.php")
        for s in ("public static function mapServicePlan(array $p): array", "            '_raw'           => $p,",
                  "                if (isset($p['isActive']) && !$p['isActive']) continue;"):
            once(dt, s, f"DishNetTools at {c[:7]} (mapServicePlan, getProducts' isActive rule)")
    # cut 2: F-AC1 rewrites lines of getAccount, so "adds and removes nothing" no longer holds for the file; what SA relies on
    # is narrower and is asserted directly — mapServicePlan and getProducts, each from its signature to the next method's,
    # byte for byte the same at 3767406 and the pin
    def _method(t, sig):
        i = t.find(sig)
        j = re.compile(r"\n    (?:public|private|protected)(?: static)? function ").search(t, i + len(sig)) if i >= 0 else None
        if i < 0 or t.count(sig) != 1 or not j:
            raise SystemExit(f"PART SA: DishNetTools' {sig.strip()[:60]!r} is not found once, or is the last method")
        return t[i:j.start()]
    dtb, dtp = show(base, "lib/DishNetTools.php"), show(pin, "lib/DishNetTools.php")
    for sig in ("    public static function mapServicePlan(array $p): array", "    public function getProducts(int $limit = 200): array"):
        if _method(dtb, sig) != _method(dtp, sig):
            raise SystemExit(f"PART SA: 5.18.109 changes DishNetTools' {sig.strip()[:50]!r} — mapServicePlan and getProducts are read as 3767406's")

    # ── what StaffJobsGate gates at the pin, as SA's two notes name it: Parts E and U directly, Part V's win-back through
    #    NotifyGate's reminders (which ask StaffJobsGate, and nothing else), FW's strip through followup_run's $ugRun ──
    for f, s in (("lib/ExistingCustomer.php", "            return \\StaffJobsGate::applies($config, ($dataDir !== null && $dataDir !== '') ? $dataDir : null);"),
                 ("lib/CustomerStanding.php", "            return \\StaffJobsGate::applies($config, ($dataDir !== null && $dataDir !== '') ? $dataDir : null);"),
                 ("cron/followup_run.php", "$ugRun = StaffJobsGate::applies($config, $dataDir);"),
                 ("cron/followup_run.php", "FollowUpPolicy::threadText($thread, $qfOwnOnly, $config, $ugRun);"),
                 ("cron/customer_reminders.php", "if (!NotifyGate::applies(NotifyGate::REMINDERS, $config, $dataDir)) {"),
                 ("cron/customer_reminders.php", "new WinBack("),
                 ("lib/NotifyGate.php", "public const EVERYWHERE = [];"),
                 ("lib/NotifyGate.php", "        if (in_array($fix, self::EVERYWHERE, true)) return true;\n        return self::uganda($config, $dataDir);"),
                 ("lib/NotifyGate.php", "            return StaffJobsGate::applies($config, $dataDir);")):
        once(show(pin, f), s, f"{f} at the pin (what StaffJobsGate gates)")
    r = subprocess.run(["git", "-C", repo, "grep", "-l", "-F", "new WinBack(", pin, "--", plugin, f":!{plugin}/tests"],
                       capture_output=True)
    wb = sorted(l.split(":", 1)[1] for l in r.stdout.decode().split("\n") if l)
    if wb != [f"{plugin}/cron/customer_reminders.php"]:
        raise SystemExit(f"PART SA: WinBack is constructed outside cron/customer_reminders.php at the pin: {wb}")

    # ── QF-N5: master_log() only echoes (the [master] form its control counts), the same file at both ──
    if not same("cron/master.php"):
        raise SystemExit("PART SA: cron/master.php differs between 3767406 and the pin")
    once(show(pin, "cron/master.php"), "    echo '[' . date('Y-m-d H:i:s') . '] [master] ' . $msg . \"\\n\";", "master_log()")

    # ── the source's own text SA keeps as it is: QL-G1's raw read, the rows' mechanism (C6), the vault list (C4), the modes
    #    (C5), QF-N5, partFW's and partEVU's anchors, and the copies' keep list's settings text (partNS's, which runs first) ──
    for s in ('a) what="orgs,token,clients,quotes,catalogue,attr,q314,qc"', 'm) what="orgs,clients"',
              '*) what="orgs,token,check,quotes,attr,qc"',
              'foreach (["plug" => $qlPlug, "tok" => $qlTok, "dbg" => $qlDbg] as $nm => $c) {',
              'if ($nm !== "dbg" && !empty($cat["ok"])) {',
              'foreach (["p" => "products?limit=500", "s" => "service-plans?limit=500"] as $ok2 => $path) {',
              'if (array_slice($GLOBALS["dnbP"], $n1) !== $want) $qlOrgBad[] = $nm;',
              '"appmaxout", "qla", "cat", "qch", "sarows"] as $k) {',
              '                                // 5.18.108 (root docs/77 §QF.15.3 QD18): the plugin\'s own client\'s service plans, kept for SA and SA-CA1 —\n',
              '                                if ($ok2 === "s" && $nm === "plug" && (string)($A["sarows"] ?? "") !== "") {\n',
              '$put((string)$A["sarows"], (string)json_encode($sr, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE));',
              '                                    $sr = [];\n                                }\n                                $nr = 0; $nw = 0; $nd = 0;\n',
              '"sarows=$( [ "$kind" = "a" ] && printf \'%s\' "' + ROWS_F + '" )"',
              "if (in_array($mode, ['notes', 'ca4', 'ca6', 'ca8', 'on3', 'lon', 'cfgkey', 'sa', 'sx', 'na'], true)) putenv('DN_VAULT_FILE=",
              "    case 'sa':     // sa ROOT DIR V10 [ROWS CATROOT] — 5.18.107 (root docs/76 §T.5); 5.18.108 (root docs/77 §QF.15.3 QD17, QD18):\n",
              "    case 'sx':     // sx ROOT DIR ROWS — 5.18.108 (root docs/77 §QF.15.3 QD18):",
              "        echo implode(' ', $o);\n        break;\n\n    case 'rbn':    // rbn PDD HOURS",
              "' master_lines=', ",
              "; slow_jobs and max_cycle_s only where a [master] line is read, their positive control, else NOT-ESTABLISHED (root docs/77 §QF.15.3 QD19)\"\n",
              "  return 0\n}\n" + SAF_FIRST,
              '  o="$(qf_php sa "$1/code" "$1" "$SA_TXT_V10" "' + ROWS_F + '" "$1/sacat")"\n',
              '  SA_ROWS_F="' + ROWS_F + '"; SA_ARCH="$ids"; SA_ARCH_N="$t"\n',
              '  o="$(qf_php sx "$sub/code" "$sub" "$SA_ROWS_F")"; cih_drop "$sub"\n',
              "               'bot_custom_instructions',\n",
              "# Sets QF_G1 (live: 5.18.104's tables as it left them"):
        doc.must(s, 1, why="SA's source text, kept")
    doc.must(ME_HEAD, 1, why="the SA block's end: partME's head")

    # ══ edits ══
    # C6: QO_ROWS and qo_run name the rows' four readers (their code untouched: partFW's anchors)
    doc.sub(QO_OLD, QO_NEW, why="RD11: QO_ROWS names SA, SA-CA1, FW-CA1 and O15-CA1")
    doc.sub(QR_OLD, QR_NEW, why="RD11: qo_run's comment names the four")
    # C5: the sx mode in place — ai_plan_exclude_ids set aside in memory (RD10, O15)
    doc.sub(SX_OLD, SX_NEW, why="the sx mode's comment: ai_plan_exclude_ids set aside")
    doc.sub(UNSET_OLD, UNSET_NEW, why="the sx mode: ai_plan_exclude_ids set aside in memory")
    # the SA block's head comment, its head line the old one's width
    w0 = len([l for l in doc.t.split("\n") if l.startswith(SA_HEAD_OLD)][0])
    head = SA_HEAD_NEW + "─" * (w0 - len(SA_HEAD_NEW))
    if len(head) != w0 or not head.endswith("──"):
        raise SystemExit("PART SA: the SA block's new head line is not the old one's width")
    doc.lines_between(SA_HEAD_OLD, SA_HEAD_LAST, head + "\n" + SA_COMMENT, why="RD11: the SA block's head comment")
    doc.sub(SS_OLD, SS_NEW, why="sa_stage's comment: SA-G1 a note; SA_ROWS_F's readers")
    doc.subs([(UG1_OLD, UG1_NEW), (UG0_OLD, UG0_NEW)], why="RD11: what StaffJobsGate gates in 5.18.109")
    doc.sub(SAC_OLD, SAC_NEW, why="sa_arch's comment")
    doc.sub(NR_OLD, NR_NEW, why="RVS-15: no §QF.16 in the rows-not-read note")
    doc.sub(N0_OLD, N0_NEW, why="RD11: no archived plan — the skip live, kept")
    doc.subs([(N1A_OLD, N1A_NEW), (N1B_OLD, N1B_NEW)], why="RD11: archived plans already out under the live release; listed= re-labelled")
    doc.sub(OT_OLD, OT_NEW, why="RD11, RVS-15: the flag's other forms, without §QF.16")
    # SA-G1: its two stops become capitals notes (RD11); the slice is 5.18.108's four lines, its two stops among them
    L = doc.t.split("\n")
    a = [i for i, l in enumerate(L) if l.startswith(G1_FIRST)]
    b = [i for i, l in enumerate(L) if l.startswith(G1_LAST)]
    if len(a) != 1 or len(b) != 1 or b[0] - a[0] != 3 \
            or not L[a[0] + 1].startswith('  [ "$kn" = "$SA_KITS" ] || stop "NO-GO (SA-G1): NOT ESTABLISHED — ') \
            or not L[a[0] + 2].startswith('  [ "$k" = "-" ] || stop "NO-GO (SA-G1): THE uCRM SERVICE PLAN(S) #'):
        raise SystemExit("PART SA: SA-G1's four lines are not 5.18.108's: its ok, its two stops, its ok")
    doc.lines_between(G1_FIRST, G1_LAST, G1_NEW, why="RD11: SA-G1's refusal becomes a capitals note")
    # SA-CA1 (sa_after): its comment's first line kept (partFW's anchor); its texts lose the change at the copy
    doc.sub(SAF_OLD, SAF_NEW, why="sa_after's comment: a regression check")
    doc.subs([(AO_OLD, AO_NEW), (OK_OLD, OK_NEW)], why="SA-CA1's texts: no change at the copy to time")
    # C9: qf_stage's comment (partT keeps its "# Sets QF_G1 …" line); C7: the sa_stage call, its prefix kept
    doc.sub(QS_OLD, QS_NEW, why="C9: qf_stage's comment names 5.18.109's checks")
    doc.sub(CALL_OLD, CALL_NEW, why="C7: the sa_stage call — SA-G1 a note")
    # C9: stage A's comment and heading
    doc.sub(SC_OLD, SC_NEW, why="C9: stage A's comment names 5.18.109's checks")
    doc.sub(HD_OLD, HD_NEW, why="C9: stage A's heading")
    # C8: stage R's SA-CA1 comment and heading; its call kept
    doc.sub(R_OLD, R_NEW, why="C8: stage R's SA-CA1, a regression check")
    # CRIT-2 (the review of cut 2): the older WhatsApp auto-reply's switches and the two settings, read at stage A as
    # every switch is (cfg_switch), a note (AR_SAY) that partH's summary prints beside F-AC1; each fact its comment
    # states is read off Git at the pin first
    for f, s in AR_FACTS:
        once(show(pin, f), s, f"the pin's {f}, the line AR's comment rests on")
    for f in ("wa_webhook.php", "cron_wa_sync.php"):
        once(show(pin, f), "new WaAutoReplyService(", f"{f}'s older auto-reply")
    if "lib/WaAutoReplyService.php" not in ctx["changed"] or "BalanceSign" not in show(pin, "lib/WaAutoReplyService.php"):
        raise SystemExit("PART SA: lib/WaAutoReplyService.php is not changed by 5.18.109 through BalanceSign — AR's comment "
                         "would be wrong")
    doc.must("cfg_switch() {  # cfg_switch KEY PREFIX", 1, why="CRIT-2: AR reads as every switch is read")
    doc.sub(AR_ANCHOR, AR_ANCHOR + AR_BLOCK, why="CRIT-2: the older auto-reply's switches at stage A, a note")
    doc.must(AR_ANCHOR + AR_BLOCK, 1, why="CRIT-2 as written")
    if doc.t.index("cfg_switch() {  # cfg_switch KEY PREFIX") > doc.t.index(AR_BLOCK):
        raise SystemExit("PART SA: AR reads cfg_switch before it is defined")

    # ── handed on: the codes named ahead of their parts (partZ asserts each printed by the whole script), and SA's values ──
    ctx.setdefault("named_ahead", []).extend(NAMED_AHEAD)
    ctx.update(sa_rows_f=ROWS_F, sa_v10=v10, sa_kits=len(kp))

    # ══ results ══
    for s, n in (("sa_stage() {", 1), ("sa_arch() {", 1), ("sa_after() {", 1), ('sa_arch "$o"', 1),
                 (CALL_NEW, 1), (CALL_KEEP, 1), (R_NEW, 1), (R_CALL, 1), (QS_NEW + "# through the PIN's code from Git (P3B_PIN:", 1),
                 (SC_NEW + "  # through the PIN's code from Git. A refusal stops here:\n", 1), (HD_NEW + "  qf_stage\n", 1),
                 ("  return 0\n}\n" + SAF_FIRST, 1), (UNSET_NEW, 1), ("$c['ai_plan_exclude_ids']", 1),
                 (f'SA_TXT_V10="{v10}"; SA_KITS={len(kp)}; SA_ROWS_F=""; SA_ARCH=""; SA_ARCH_N=""', 1),
                 ('ok "SA-G1 ', 2), ('note "SA-G1 NOT ESTABLISHED — ', 1), ('note "SA-G1 THE uCRM SERVICE PLAN(S) #', 1),
                 ("A NOTE, NEVER A REFUSAL (root docs/81 §R.6 RD11)", 1), ("a note, never a refusal (root docs/81 §R.6 RD11)", 1)):
        doc.must(s, n, why="partSA's result")
    # partR's two readers and SA-CA1 keep their constants (set -u): read in code as often as in the source
    for s in ("$SA_TXT_V10", "SA_ROWS_F", "SA_ARCH"):
        if _code_count(doc.t, s) != _code_count(src, s):
            raise SystemExit(f"PART SA: {s} is read {_code_count(doc.t, s)} times in code, not the source's {_code_count(src, s)}")
    # the SA block, its head to partME's: three functions, no stop, no §QF.16, no 771a3c1, no cache timing
    i, j = doc.t.index(head), doc.t.index(ME_HEAD)
    blk = doc.t[i:j]
    if not i < j or set(re.findall(r"(?m)^([a-z_0-9]+)\(\) \{", blk)) != {"sa_stage", "sa_arch", "sa_after"}:
        raise SystemExit("PART SA: the SA block does not hold exactly sa_stage, sa_arch and sa_after")
    for s in ('stop "', "§QF.16", "771a3c1", "max-age=300", "10 minutes", "60-second"):
        if s in blk:
            raise SystemExit(f"PART SA: the SA block still holds {s!r}")
    for s in ("NO-GO (SA-G1)", "one refusal, SA-G1", "SA-G1 refuses", "is NO-GO, by id", "the gate every 5.18.108 part needs",
              "the gate every $EXPECTED_VERSION part needs", "EVERY $EXPECTED_VERSION PART IS GATED ON IT",
              "($BASELINE_VERSION leaves out only isActive false)", "root docs/77 §QF.16, before the deploy",
              "THE SWITCH-ON'S PLAN STEP", "stay in the assistant's list after the copy", "keeps its plans after the copy",
              "QD15 — 771a3c1 runs the same burst code", "5.18.108 leaves them out of", "$EXPECTED_VERSION leaves every one out",
              "$EXPECTED_VERSION's skip of archived plans", "The website reads the change up to 10 minutes after the copy",
              "the website up to 10 minutes after the copy", "public_prices_cache.json; browsers max-age=300",
              "THE DEPLOY WAITS FOR THE OWNER'S DECISION", "FROM THE COPY AN ARCHIVED KIT PLAN WOULD MAKE PART Q REFUSE",
              "(nothing changed)\n  cih_drop", "SA_TXT_V9", "sa_bd", "BD_A"):
        doc.mustnot(s, why="5.18.108's SA wording, retired for 5.18.109")
