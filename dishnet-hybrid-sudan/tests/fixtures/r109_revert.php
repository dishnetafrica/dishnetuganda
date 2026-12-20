<?php
declare(strict_types=1);
/**
 * TEST ONLY — 5.18.109 (root docs/81 §R): the 5.18.109 layer, tests/fixtures/r108_revert.php's mechanism one release on.
 *
 * Every older boundary judges the tree against an older commit; to them a 5.18.109 hunk is an unmarked change and a
 * 5.18.109 file is undeclared. So 5.18.109 is taken out first, against 3767406 (5.18.108's release commit, from this
 * checkout's Git, never from a working tree), and the 5.18.108 layer then takes 5.18.108 out of what is left:
 * r108_less_build() reads r109_less() of the judged root (tests/fixtures/r108_revert.php), so every older boundary meets
 * 3767406's tree exactly as it did. 5.18.109's own hunks are judged once, by its own boundary (section ZB).
 *
 * 5.18.109 carries several parts, each designed in its own root document: Part XT (root docs/78), Part FW (root docs/80)
 * and Parts H, S, N, L, E, V and U (root docs/81); and, since its re-cut (the owner's AC-O15, 28 Dec), F-AC1's fix, the
 * balance read the right way round (root docs/82 §AC.16). The marker names any of the four.
 *
 *   R109_DECLARED        every file 5.18.109 changes or adds, each with its kind and its reason. R109_HELD: what 5.18.109
 *                        leaves byte for byte.
 *   R109_MARK            the marker, "5.18.109 … root docs/78 §", "… root docs/80 §", "… root docs/81 §" or "… root docs/82 §"
 *                        within one line.
 *   r109_hunks()         a hunk is 5.18.109's when the marker stands in its own added lines or in the 30 lines above it,
 *                        or when it only closes a block. r109_revert_file(): the same way. A hunk that rewrites a line
 *                        carrying 5.18.108's marker drops or rewords that marker (section ZB refuses R108_MARK in added
 *                        lines), and a hunk that only deletes lines carries a 5.18.109 marker comment where they were.
 *   r109_revert_tree()   the judged tree with 5.18.109's new files removed, its marked hunks put back to 3767406's lines and
 *                        manifest.json's version put back from 5.18.109 to 5.18.108 (only where that line occurs exactly
 *                        once); the count of unmarked hunks it left.
 *   r109_less()          that tree for a judged root, cached per process by the sha256 of every R109_DECLARED file in it
 *                        (and of the older layers' declared files), re-checked at every call. A checkout whose Git cannot
 *                        supply 3767406 (at 5.18.108) is a failure of the test that asks — r109_less() throws — never a skip.
 *
 * Every person, number and message in these tests is fictitious.
 */

const R109_BASE      = '3767406';
const R109_BASE_FULL = '37674067984649cbadd906f8f27d03886e3ce207';
/** The marker, as a pattern over one line. */
const R109_MARK = '#5\.18\.109[^\n]{0,40}root docs/(?:78|80|81|82) §#u';
/** What a release does not ship and a weakened copy does not carry (QF_N_SKIP, tests/quote_followup/declared.php). */
const R109_SKIP = ['docs', 'prototype', 'dishnet-mikrotik-control-plane', 'data', '.git', 'scripts'];

/** Every file 5.18.109 changes or adds: path => [kind, reason]. Filled as the build proceeds (root docs/81 §R). */
const R109_DECLARED = [
    // ── M0: the layer (no runtime change) ─────────────────────────────────────────────────────────────────────────────
    'tests/fixtures/r109_revert.php'        => ['new', '§R this layer'],
    'tests/fixtures/r108_revert.php'        => ['changed', '§R r108_less_build() reads r109_less() first'],
    'tests/quote_followup/YB_boundary.php'  => ['changed', '§R section YB judges r109_less() of the root against 771a3c1'],
    'tests/quote_followup/ZB_boundary.php'  => ['new', '§R section ZB, 5.18.109\'s own boundary against 3767406'],
    'tests/quote_followup/mutants_ZB.php'   => ['new', '§R the weakened copies of the layer, each caught by section ZB'],
    'tests/quote_followup/_lib.php'         => ['changed', '§R a copy planted for the 5.18.109 layer is asserted outside its markers\' windows (r109_outside)'],
    'tests/log_mask/_lib.php'               => ['changed', '§R a copy\'s unmarked file is asserted outside the 5.18.109 markers\' windows too'],
    'tests/test_quote_from_ucrm.php'        => ['changed', '§R r109_outside, as quote_followup reads it'],
    'tests/test_catalogue_direct.php'       => ['changed', '§R r109_outside, as quote_followup reads it'],
    // ── M1: migration 093 (Part H's record, Part N's mark) ──────────────────────────────────────────────────────────────
    'migrations/093_price_hi_lead_ask.sql'  => ['new', '§C.2, §G wa_price_hi and wa_conversations.lead_ask_at'],
    'tests/quote_followup/PH_price_hi.php'  => ['new', '§C section PH, Part H: the record (PH01–PH03)'],
    'tests/quote_followup/mutants_PH.php'   => ['new', '§C the weakened copies of Part H (MPH1–MPH7), each caught by section PH'],
    'tests/test_bank_store.php'             => ['changed', '§R.4 R1-8 every migration applied, 093 the last'],
    // ── M2: Part E, an existing customer gets one fixed reply, then staff (§Y) ───────────────────────────────────────────
    'lib/ExistingCustomer.php'              => ['new', '§Y.3, §Y.5, §Y.6 who counts, the settings, the claim and its arming forms, the mark'],
    'lib/DishNetTools.php'                  => ['changed', '§Y.3 C5 liveServices() and strictServiceRows(); root docs/82 §AC.16 F-AC1 getAccount\'s owes and in_credit by BalanceSign, balance_state'],
    'lib/AlertService.php'                  => ['changed', '§Y.7 existingCustomer(): Part E\'s alert, routed as handover()\'s keyed branch'],
    'workers/AiReplyWorker.php'             => ['changed', '§Y.3 the own-claim look-up, the typing guard, the kept services list, the check before Part QF\'s YES check, A5; §Z.2.2 Part U\'s strict read, standing, kept input and recompute; §FW.3.2 the full-block flag, §FW.3.3 the YES alert\'s fee words'],
    'tools/set_config.php'                  => ['changed', '§Y.6 the five keys and their refusals; §Z.1.2, §Z.2.2 Parts V\'s and U\'s switches; §FW.3.2 the helps and the tax line\'s figure warning, §FW.3.3 quote_fees_enabled\'s help; §R.2 ai_plan_exclude_ids and its refusal'],
    'tools/sales_followup.php'              => ['changed', '§Y.6 show reports Part E\'s switch and scope, and (§Z.1.2, §Z.2.2) Parts V\'s and U\'s switches'],
    'tests/quote_followup/EX_existing.php'  => ['new', '§Y.12 section EX, Part E'],
    'tests/quote_followup/mutants_EX.php'   => ['new', '§Y.12 the weakened copies of Part E, each caught by section EX'],
    'tests/test_bot_stays_awake.php'        => ['changed', '§Y.3 A3 Part E\'s fixed reply is a fifth send that claims its echo the same way'],
    'tests/test_wa_send_budget.php'         => ['changed', '§Y.3 A2 HK07 classes Part E\'s send site, existingCustomerTurn, as a reply'],
    'tests/test_pilot_safety.php'           => ['changed', '§Y.3 A4 a weakened copy\'s anchor takes one more line of handle(), since Part E reads policyRefused too'],
    'tests/test_master_104.php'             => ['changed', '§Y.12 D03 masks each row\'s "last run" column as well as the header\'s: both are the clock'],
    // ── M3: Part V, win-back finds ended services (§Z.1) ─────────────────────────────────────────────────────────────────
    'lib/WinBack.php'                       => ['changed', '§Z.1.2 the switch, status 2 checked on each row, paging, the strict read, archived, one message per client'],
    'tests/fixtures/notify_reminders_side.php' => ['changed', '§Z.1.4 WinBack is given the configuration and the data folder, so the switch is read'],
    'tests/test_reminders_one_path.php'     => ['changed', '§Z.1.4 the harness switches Part V on; its ended services move from status 3 to 2'],
    'tests/quote_followup/X_noai.php'       => ['changed', '§Z.1.4 NA17: the switch on, status 2 rows; its third run (no configuration) re-pointed: win-back is off'],
    'tests/quote_followup/VB_winback.php'   => ['new', '§Z.1.4 section VB, Part V'],
    'tests/quote_followup/mutants_VB.php'   => ['new', '§Z.1.4 the weakened copies of Part V, each caught by section VB'],
    // ── M3: Part U, a customer's standing in the prompt (§Z.2) ──────────────────────────────────────────────────────────
    'lib/CustomerStanding.php'              => ['new', '§Z.2.2 the six standings, the switch, uCRM\'s own lead flag'],
    'lib/BrainContext.php'                  => ['changed', '§Z.2.2 customer.standing, one of STANDINGS, in the contract'],
    'lib/DishNetAiBrain.php'                => ['changed', '§Z.2.2 the posture (former, U1), the one CUSTOMER line, the support number\'s status words; §FW.3.3 the QUOTATION wordings without Support Charges; §FW.3.6 the prompt line and the TAX rule on Uganda; root docs/82 §AC.16 F-AC1 the ACCOUNT block by BalanceSign, its unread line'],
    'tests/quote_followup/US_standing.php'  => ['new', '§Z.2.3 section US, Part U'],
    'tests/quote_followup/mutants_US.php'   => ['new', '§Z.2.3 the weakened copies of Part U, each caught by section US'],
    // ── M5: Part FW, the fee wording (root docs/80 §FW.3), and O15 (§R.2) ─────────────────────────────────────────────
    'assets/shop/catalogue.json'            => ['changed', '§FW.3.3 Support Charges withheld; both kits carry the Regulatory Fee alone'],
    'lib/ShopCatalogue.php'                 => ['changed', '§FW.3.3 kind withheld, withheldNameKeys(), resolve() skips it'],
    'lib/FeeProducts.php'                   => ['changed', '§FW.3.3 withhold() first in split(); §R.2 excludePlans() and planExcludeIds()'],
    'lib/PublicPriceFeed.php'               => ['changed', '§FW.3.3 the feed leaves withheld products out; §R.2 and excluded plans'],
    'ai_tools.php'                          => ['changed', '§FW.3.3, §R.2 the tools API\'s products: the withhold and the plan exclusion'],
    'tools/import-from-ucrm.php'            => ['changed', '§FW.3.3 the import skips a withheld product on Uganda'],
    'tools/price_check.php'                 => ['changed', '§FW.3.3 a withheld product is labelled'],
    'production-preflight.php'              => ['changed', '§FW.3.3 a withheld product is labelled'],
    'tools/hardware_diff.php'               => ['changed', '§FW.3.3 a withheld product is labelled and not counted'],
    'tabs/help/training.php'                => ['changed', '§FW.3.3 the Uganda training card: the Regulatory Fee, never Support Charges'],
    'lib/QuoteTaxLine.php'                  => ['changed', '§FW.3.1 TEXT, the approved sentence; LEGACY'],
    'lib/KitTaxNote.php'                    => ['changed', '§FW.3.2 DEFAULT_NOTE, FW\'s sentence (FEE_NOTE retired), LEGACY, the duplicate guard'],
    'lib/ConnectionQuote.php'               => ['changed', '§FW.3.2 DEFAULT_TAX_LINE, LEGACY_TAX_LINE and taxLine()'],
    'ucrm_pdf_templates/quotation_uganda/template.html.twig' => ['changed', '§FW.3.1 clause 2 and the header name no tax office'],
    'tools/pdf_template_doctor.php'         => ['changed', '§FW.3.1 clause 2 read on a decoded quote PDF'],
    'lib/FollowUpPolicy.php'                => ['changed', '§FW.3.5 threadText()\'s Uganda strip of the plugin\'s fixed sentences, both modes'],
    'cron/followup_run.php'                 => ['changed', '§FW.3.5 the run passes its Uganda test'],
    'tools/followup_doctor.php'             => ['changed', '§FW.3.5 the doctor passes the run\'s Uganda test'],
    'tools/knowledge_seed.json'             => ['changed', '§FW.3.6 TBC_REGULATORY\'s title, TOTAL_TO_GET_CONNECTED, RULE_NEVER_CALCULATE_TAX, FEE_REGULATORY'],
    'tests/quote_followup/Q_connection.php' => ['changed', '§FW.3.3 one fee and one withheld item; §FW.3.2 FW\'s tax line and the guard'],
    'tests/quote_followup/QB_build.php'     => ['changed', '§FW.3.3 the withhold through split, one fee, the test-only monthly fee; §FW.3.1 the tax line'],
    'tests/quote_followup/QG_prompt.php'    => ['changed', '§FW.3.3 a test-only monthly fee name, five items; §FW.3.2 QF30b re-made'],
    'tests/quote_followup/QV_web.php'       => ['changed', '§FW.3.3 QF62 on the Regulatory Fee\'s row'],
    'tests/quote_followup/QY_yes.php'       => ['changed', '§FW.3.3 the YES alert\'s fee words; QF73 on the Regulatory Fee\'s row'],
    'tests/quote_followup/QT_followup.php'  => ['changed', '§FW.3.5 QF59 re-pointed, QF59u the Uganda strip; FW\'s texts scan clean'],
    'tests/quote_followup/mutants_QF.php'   => ['changed', '§FW.3.3 MQF1, MQF3, MQF46 re-pointed; §FW.3.2 MQF49 retired, MQF49b; §FW.3.5 MFW35a–g'],
    'tests/test_quote_tax_line.php'         => ['changed', '§FW.3.1 the approved sentence, LEGACY, clause 2, the help'],
    'tests/test_kit_tax_note.php'           => ['changed', '§FW.3.2 FW\'s sentence, the duplicate guard and its copies'],
    'tests/test_quote_company.php'          => ['changed', '§FW.3.1 an earlier run\'s tax line mapped to the approved sentence; §R.5 I5\'s version pin, 5.18.108 → 5.18.109'],
    'tests/catalogue_direct/E_send_quote.php' => ['changed', '§FW.3.1 an earlier run\'s tax line mapped to the approved sentence'],
    'tests/quote_from_ucrm/F_send_quote.php' => ['changed', '§FW.3.1 an earlier run\'s tax line mapped to the approved sentence'],
    'tests/quote_followup/FW_withhold.php'  => ['new', '§FW.3.8 section FW: the withhold, O15, the guard, the alert words, the settings, the doctor'],
    'tests/quote_followup/mutants_FW.php'   => ['new', '§FW.3.8 the weakened copies of Part FW and O15, each caught by section FW'],
    'tests/fixtures/fw_prompt.php'          => ['new', '§FW.3.6 the prompt\'s two declared replacements, for QP04, QF31b and test_sales_numbers G'],
    'tests/quote_followup/QP_prompt.php'    => ['changed', '§FW.3.6 QP04 applies the declared replacements to Uganda\'s sales-channel prompts'],
    'tests/test_sales_numbers.php'          => ['changed', '§FW.3.6 G puts the declared replacements into the base brain'],
    'tests/test_total_to_get_connected.php' => ['changed', '§FW.3.6 Uganda\'s prompt and the four seed rows'],
    'tests/test_knowledge_seed.php'         => ['changed', '§FW.3.6 FEE_REGULATORY, no tbc title says regulatory, the refresh'],
    'tests/test_quote_summary.php'          => ['changed', '§FW.3.3 the monthly-fee cases on a test-only catalogue, QF29 on this tree; §FW.3.1 the tax line'],
    'tests/test_airtel_money.php'           => ['changed', '§FW.3.1 the tax line'],
    'tests/test_shop_part1.php'             => ['changed', '§FW.3.3 a withheld item has no photo either'],
    'tests/quote_followup/mutants_FX.php'   => ['changed', '§R A-20 XBM1, XBM4 and XBM6 asserted outside the 5.18.109 markers\' windows'],
    'tests/quote_followup/mutants_U.php'    => ['changed', '§FW.3.5 UB1 asserted outside the 5.18.109 markers\' windows'],
    'tests/quote_followup/mutants_N.php'    => ['changed', '§R A-20 QN8 and QN9 asserted outside the 5.18.109 markers\' windows'],
    // ── The release (§R.5): the version and its pins ─────────────────────────────────────────────────────────────
    'manifest.json'                         => ['changed', '§R.5 the version line, 5.18.108 → 5.18.109'],
    'SAFETY.md'                             => ['changed', '§R.5 the 5.18.109 section of the VERSION LOG'],
    'tests/test_distributor_apply.php'      => ['changed', '§R.5 the version pin, 5.18.108 → 5.18.109'],
    'tests/test_distributor_link_ucrm.php'  => ['changed', '§R.5 the version pin, 5.18.108 → 5.18.109'],
    'tests/test_distributor_notify.php'     => ['changed', '§R.5 the version pin, 5.18.108 → 5.18.109'],
    'tests/test_distributor_registry.php'   => ['changed', '§R.5 the version pin, 5.18.108 → 5.18.109'],
    'tests/test_distributor_territory.php'  => ['changed', '§R.5 the version pin, 5.18.108 → 5.18.109'],
    'tests/test_bank_boundaries.php'        => ['changed', '§R.5 the version pin and its weakened copy, 5.18.108 → 5.18.109'],
    'tests/test_cashbook_physical_list.php' => ['changed', '§R.5 the version pin, 5.18.108 → 5.18.109'],
    // ── M6: F-AC1, the balance read the right way round, and F-AC11, an unread balance never "clear" (root docs/82 §AC.16; the
    //    re-cut, AC-O15) ─────────────────────────────────────────────────────────────────────────────────────────────────
    'lib/BalanceSign.php'                   => ['new', 'root docs/82 §AC.16 F-AC1 the one rule: negative owes, positive is credit, a cent either way clear; UNKNOWN for an unread balance (F-AC11)'],
    'tests/test_balance_sign.php'           => ['new', 'root docs/82 §AC.16 F-AC1 every reader each way round, with its weakened copies'],
    'lib/CustomerDataTools.php'             => ['changed', 'root docs/82 §AC.16 F-AC1 get_my_balance by BalanceSign; a missing balance unknown'],
    'lib/UcrmCustomerDataGateway.php'       => ['changed', 'root docs/82 §AC.16 F-AC11 a missing balance carried as null, never 0'],
    'lib/WaAutoReplyService.php'            => ['changed', 'root docs/82 §AC.16 F-AC1 the fixed balance answer by BalanceSign; an unread balance handed to the accounts team (handToAccounts)'],
    'includes/api/api_whatsapp.php'         => ['changed', 'root docs/82 §AC.16 F-AC1 wa_crm_client_info and wa_customer_360 carry a server-computed state; an unread balance unknown'],
    'tabs/engage/wa_inbox.php'              => ['changed', 'root docs/82 §AC.16 F-AC1 the Inbox header draws the server\'s state; "balance not available"'],
    'pwa/support.html'                      => ['changed', 'root docs/82 §AC.16 F-AC1 the support app\'s CRM bar and 360 sheet draw the server\'s state'],
    'tabs/sales/collect_payment.php'        => ['changed', 'root docs/82 §AC.16 F-AC1 the collect-payment rows, search, card and credit-note search by the row\'s state'],
    'includes/api/api_crm_sync.php'         => ['changed', 'root docs/82 §AC.16 F-AC1 client_search_index carries the balance\'s state'],
    'lib/ShadowCompare.php'                 => ['changed', 'root docs/82 §AC.16 F-AC1 the balance verdict by BalanceSign\'s thresholds, its verdicts unchanged'],
    'tests/test_ai_brain.php'               => ['changed', 'root docs/82 §AC.16 F-AC1 the ACCOUNT block\'s direction, amended deliberately'],
    'tests/test_brain_customer_tools.php'   => ['changed', 'root docs/82 §AC.16 F-AC1 getAccount\'s owes and in_credit, amended deliberately'],
    'tests/test_customer_data_tools.php'    => ['changed', 'root docs/82 §AC.16 F-AC1 get_my_balance\'s direction, amended deliberately'],
    'tests/wa_offers/J_south_sudan.php'     => ['changed', 'root docs/82 §AC.16 F-AC1 J06 declares the Inbox header\'s change on both tenants'],
    'tests/test_staff_jobs_south_sudan.php' => ['changed', 'root docs/82 §AC.16 F-AC1 the byte-identity declares the Inbox header\'s change on both tenants'],
];

/** Every setting an added 5.18.109 line reads that 3767406 never read (judged by section ZB). Filled as the build proceeds. */
const R109_SETTINGS = [
    // M2, Part E (§Y.6)
    'existing_customer_enabled', 'existing_customer_scope', 'existing_customer_reply_text', 'existing_customer_reply_hours',
    'existing_customer_alert_cooldown_hours',
    // M3, Parts V and U (§Z.1.2, §Z.2.2)
    'winback_ended_enabled', 'customer_standing_enabled',
    // M5, O15 (§R.2)
    'ai_plan_exclude_ids',
];

/** What 5.18.109 leaves byte for byte (root docs/81 §R). */
const R109_HELD = [
    'lib/WaSendBudget.php', 'lib/StaffJobsGate.php', 'lib/TenantProfile.php', 'lib/PaymentOptions.php', 'lib/QuoteYes.php',
    'lib/PaymentClaim.php', 'lib/HumanTakeover.php', 'lib/EvoWebhookGuard.php', 'lib/EmailReplyPolicy.php',
    'lib/ConversationService.php', 'migrations/',
];

/** Is $rel declared — by its own entry, or under a declared new directory? The entry's path, or null. */
function r109_declared_entry(string $rel): ?string
{
    if (isset(R109_DECLARED[$rel])) return $rel;
    foreach (R109_DECLARED as $path => $row) {
        if (substr($path, -1) === '/' && strpos($rel, $path) === 0) return $path;
    }
    return null;
}

/** A plugin tree's files, rel => absolute, the skipped top-level directories left out. */
function r109_walk(string $tree): array
{
    $out = [];
    if (!is_dir($tree)) return $out;
    $it = new \RecursiveIteratorIterator(new \RecursiveCallbackFilterIterator(
        new \RecursiveDirectoryIterator($tree, \FilesystemIterator::SKIP_DOTS),
        function ($f) use ($tree) { return !in_array(explode('/', substr($f->getPathname(), strlen($tree) + 1))[0], R109_SKIP, true); }));
    foreach ($it as $f) if ($f->isFile()) $out[substr($f->getPathname(), strlen($tree) + 1)] = $f->getPathname();
    ksort($out);
    return $out;
}

/**
 * 3767406's plugin tree, from this checkout's Git, into $dir (made once per process; '' picks a folder under the
 * process's temporary folder): [dir|null, reason]. Its manifest must read 5.18.108. Never from a working tree. A checkout
 * that cannot supply it is a failure of the test that asks, never a skip.
 */
function r109_base(string $dir = ''): array
{
    static $got = null;
    if ($got !== null && is_dir((string)$got[0])) return $got;
    if ($dir === '') {   // a folder of its own, removed when the process ends (a caller's folder is the caller's to remove)
        $dir = rtrim(sys_get_temp_dir(), '/') . '/r109-base-' . getmypid() . '-' . bin2hex(random_bytes(3));
        register_shutdown_function(function () use ($dir) { exec('rm -rf ' . escapeshellarg($dir) . ' ' . escapeshellarg($dir . '.tar')); });
    }
    @mkdir($dir, 0700, true);
    $checkout = dirname(__DIR__, 2);
    $top = trim((string)shell_exec('git -C ' . escapeshellarg($checkout) . ' rev-parse --show-toplevel 2>/dev/null'));
    $o = [];
    exec('git -C ' . escapeshellarg($top !== '' ? $top : $checkout) . ' archive -o ' . escapeshellarg($dir . '.tar') . ' '
        . escapeshellarg(R109_BASE_FULL . ':dishnet-hybrid-sudan') . ' 2>&1 && tar -xf ' . escapeshellarg($dir . '.tar') . ' -C ' . escapeshellarg($dir) . ' 2>&1', $o, $rc);
    @unlink($dir . '.tar');
    $ver = (string)(json_decode((string)@file_get_contents($dir . '/manifest.json'), true)['information']['version'] ?? '');
    $got = ($rc === 0 && $ver === '5.18.108') ? [$dir, ''] : [null, 'git could not supply ' . R109_BASE . ' (5.18.108): rc ' . $rc . ' ' . trim(implode(' ', $o)) . ' version ' . $ver];
    return $got;
}

/**
 * The hunks of $new against $old (diff -U0), each [oldStart, oldLen, newStart, newLen, added lines, removed lines,
 * marked]. marked: R109_MARK in its own added lines, in the 30 lines above it, or a hunk that only closes a block —
 * qf_n_hunks' rule (tests/quote_followup/declared.php), with 5.18.109's marker.
 */
function r109_hunks(string $oldFile, string $newFile): array
{
    $nl = explode("\n", (string)@file_get_contents($newFile));
    $d = [];
    exec('diff -U0 ' . escapeshellarg(is_file($oldFile) ? $oldFile : '/dev/null') . ' ' . escapeshellarg($newFile), $d);
    $out = []; $i = -1;
    foreach ($d as $l) {
        if (preg_match('/^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@/', $l, $h)) {
            $out[++$i] = [(int)$h[1], ($h[2] ?? '') === '' ? 1 : (int)$h[2], (int)$h[3], ($h[4] ?? '') === '' ? 1 : (int)$h[4], [], [], false];
            continue;
        }
        if ($i < 0 || strpos($l, '+++ ') === 0 || strpos($l, '--- ') === 0) continue;
        if ($l !== '' && $l[0] === '+') $out[$i][4][] = substr($l, 1);
        if ($l !== '' && $l[0] === '-') $out[$i][5][] = substr($l, 1);
    }
    foreach ($out as $k => [$os, $ol, $ns, $len, $plus]) {
        $at = $len === 0 ? $ns : $ns - 1;
        $span = implode("\n", array_slice($nl, max(0, $at - 30), $at - max(0, $at - 30)));
        $closer = $plus !== [] && array_filter($plus, function ($x) { return !preg_match('/^\s*(?:<\?php\s+(?:endif|else|endforeach);\s*\?>|[})\];,]+)\s*$/', $x); }) === [];
        $out[$k][6] = preg_match(R109_MARK, implode("\n", $plus)) === 1 || preg_match(R109_MARK, $span) === 1 || $closer;
    }
    return $out;
}

/** $newFile's text with its marked hunks put back to $oldFile's lines; [text, unmarked hunk count]. */
function r109_revert_file(string $oldFile, string $newFile): array
{
    $old = explode("\n", (string)@file_get_contents($oldFile));
    $new = explode("\n", (string)@file_get_contents($newFile));
    $unmarked = 0;
    foreach (array_reverse(r109_hunks($oldFile, $newFile)) as [$os, $ol, $ns, $nl, , , $marked]) {
        if (!$marked) { $unmarked++; continue; }
        array_splice($new, $nl === 0 ? $ns : $ns - 1, $nl, array_slice($old, $ol === 0 ? $os : $os - 1, $ol));
    }
    return [implode("\n", $new), $unmarked];
}

/**
 * The judged tree with exactly 5.18.109's declared files and hunks taken out, built in $dest (the skipped directories left
 * out): every declared new file removed; every declared changed file's marked hunks put back to $base's lines (an unmarked
 * hunk stays, so the tree then differs from 3767406 there); manifest.json's version line put back. For the real tree the
 * result is 3767406's, file for file. Returns the count of unmarked hunks left in declared files.
 */
function r109_revert_tree(string $tree, string $base, string $dest): int
{
    @mkdir($dest, 0700, true);
    foreach (scandir($tree) ?: [] as $e) {
        if ($e === '.' || $e === '..' || in_array($e, R109_SKIP, true)) continue;
        exec('cp -R ' . escapeshellarg($tree . '/' . $e) . ' ' . escapeshellarg($dest . '/') . ' 2>/dev/null');
    }
    foreach (R109_DECLARED as $path => [$kind]) {
        if ($kind === 'new' && substr($path, -1) === '/' && !is_dir($base . '/' . $path)) exec('rm -rf ' . escapeshellarg($dest . '/' . rtrim($path, '/')));
    }
    $left = 0;
    foreach (r109_walk($dest) as $rel => $abs) {
        $entry = r109_declared_entry($rel);
        if ($entry === null) continue;
        if (R109_DECLARED[$entry][0] === 'new') { if (!is_file($base . '/' . $rel)) @unlink($abs); continue; }
        if (!is_file($base . '/' . $rel)) continue;
        if ($rel === 'manifest.json') {
            $s = (string)file_get_contents($abs);
            if (substr_count($s, '    "version": "5.18.109",') === 1) file_put_contents($abs, str_replace('    "version": "5.18.109",', '    "version": "5.18.108",', $s));
            continue;
        }
        [$text, $n] = r109_revert_file($base . '/' . $rel, $abs);
        $left += $n;
        file_put_contents($abs, $text);
    }
    return $left;
}

/** The cache key of r109_less(): the root's real path plus the sha256 of every R109_DECLARED file in it. */
function r109_less_key(string $real): string
{
    $h = hash_init('sha256');
    hash_update($h, $real . "\0");
    // also every file the older layers read after this one (R108_DECLARED to R105_DECLARED, when loaded), so a change to one
    // of them rebuilds this copy and, through its new folder, every older tree built from it — r106_less_key()'s rule
    $lists = R109_DECLARED + (defined('R108_DECLARED') ? constant('R108_DECLARED') : []) + (defined('R107_DECLARED') ? constant('R107_DECLARED') : [])
        + (defined('R106_DECLARED') ? constant('R106_DECLARED') : []) + (defined('R105_DECLARED') ? constant('R105_DECLARED') : []);
    foreach ($lists as $path => $row) {
        $files = [];
        if (substr($path, -1) === '/') {
            $dir = $real . '/' . rtrim($path, '/');
            if (is_dir($dir)) {
                foreach (new \RecursiveIteratorIterator(new \RecursiveDirectoryIterator($dir, \FilesystemIterator::SKIP_DOTS)) as $f) {
                    if ($f->isFile()) $files[substr($f->getPathname(), strlen($real) + 1)] = $f->getPathname();
                }
                ksort($files);
            }
        } elseif (is_file($real . '/' . $path)) {
            $files[$path] = $real . '/' . $path;
        }
        foreach ($files as $rel => $abs) hash_update($h, $rel . "\0" . hash_file('sha256', $abs) . "\0");
    }
    return hash_final($h);
}

/**
 * The judged tree with 5.18.109 taken out, and the count of unmarked 5.18.109 hunks left: [dir, left]. Built under $tmp,
 * only from $root, and cached per process by r109_less_key() — re-checked at every call, rebuilt on any difference.
 * Throws when 3767406 cannot be had from Git, or when $root holds no plugin: a failure, never a skip.
 */
function r109_less_build(string $root, string $tmp): array
{
    static $cache = [];
    $real = realpath($root);
    if ($real === false || !is_file($real . '/manifest.json')) throw new \RuntimeException('r109_less: ' . $root . ' holds no plugin');
    $key = r109_less_key($real);
    if (isset($cache[$key]) && is_dir($cache[$key][0])) return $cache[$key];
    [$base, $why] = r109_base(rtrim($tmp, '/') . '/r109-base');
    if ($base === null) throw new \RuntimeException('r109_less: ' . $why);
    $dest = rtrim($tmp, '/') . '/r109-less-' . substr($key, 0, 12) . '-' . bin2hex(random_bytes(3));
    $left = r109_revert_tree($real, $base, $dest);
    if (r109_less_key($real) !== $key) throw new \RuntimeException('r109_less: ' . $root . ' changed while 5.18.109 was taken out of it');
    $cache[$key] = [$dest, $left];
    return $cache[$key];
}

/** The judged tree $root with 5.18.109 taken out against 3767406: its folder (root docs/81 §R; root docs/76 §I rule 6). */
function r109_less(string $root, string $tmp): string
{
    return r109_less_build($root, $tmp)[0];
}

/** The count of unmarked 5.18.109 hunks r109_less() left in $root's declared files (0 for the real tree). */
function r109_less_left(string $root, string $tmp): int
{
    return r109_less_build($root, $tmp)[1];
}

/**
 * A weakened copy's own check, r108_planted_outside()'s rule one release on (root docs/81 §R; root docs/76 §I rule 6): the edit it plants stands in a hunk
 * the 5.18.109 layer leaves in place — unmarked, and at least $min lines below every 5.18.109 marker above it (the layer's
 * own rule: a marker in the hunk's added lines or in the 30 lines above it; one below cannot mark it). '' when it does,
 * else why not. r108_planted_outside() keeps the reason QN8 needed it.
 */
function r109_planted_outside(string $tree, string $rel, int $min = 31): string
{
    [$base, $why] = r109_base();
    if ($base === null) return $why;
    $new = $tree . '/' . $rel;
    $old = $base . '/' . $rel;
    if (!is_file($new) || !is_file($old)) return $rel . ' is not in both the copy and ' . R109_BASE;
    $marks = [];
    foreach (explode("\n", (string)file_get_contents($new)) as $i => $l) if (preg_match(R109_MARK, $l) === 1) $marks[] = $i + 1;
    $unmarked = [];
    foreach (r109_hunks($old, $new) as [$os, $ol, $ns, $nl, , , $marked]) {
        if (!$marked) $unmarked[] = [$ns, $nl === 0 ? $ns : $ns + $nl - 1];
    }
    if ($unmarked === []) return 'no unmarked hunk in ' . $rel . ': the 5.18.109 layer would put the planted edit back without a word';
    foreach ($unmarked as [$a, $b]) foreach ($marks as $m) {
        if ($m > $b) continue;
        $d = $m < $a ? $a - $m : 0;
        if ($d < $min) return $rel . ' +' . $a . '…' . $b . ' stands ' . $d . ' line(s) below the 5.18.109 marker at line ' . $m . ' (at least ' . $min . ' asked)';
    }
    return '';
}

/** $rel in r109_less()'s tree for $root: its path, or null where 5.18.109 taken out leaves no such file. */
function r109_file(string $root, string $tmp, string $rel): ?string
{
    $p = r109_less($root, $tmp) . '/' . $rel;
    return is_file($p) ? $p : null;
}
