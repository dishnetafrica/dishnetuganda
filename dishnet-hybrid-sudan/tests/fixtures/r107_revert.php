<?php
declare(strict_types=1);
// 5.18.108 (root docs/77 §QF.12): the 5.18.108 layer, which r107_less_build() applies first
require_once __DIR__ . '/r108_revert.php';
/**
 * TEST ONLY — 5.18.107 (root docs/76 §I rule 6): the 5.18.107 layer, tests/fixtures/r106_revert.php's mechanism one release on.
 *
 * Every older boundary judges the tree against an older commit; to them a 5.18.107 hunk is an unmarked change and a
 * 5.18.107 file is undeclared. So 5.18.107 is taken out first, against bf29cbd (5.18.106's release commit, from this
 * checkout's Git, never from a working tree), and the 5.18.106 layer then takes 5.18.106 out of what is left:
 * r106_less_build() reads r107_less() of the judged root (tests/fixtures/r106_revert.php), so tests/log_mask D and
 * tests/quote_followup N, which judge r106_less() of the root, and every layer below, meet bf29cbd's tree exactly as they
 * do today; tests/quote_followup/U_unjam.php U20–U24 (5.18.106's own boundary) judge r107_less() of the root against
 * 7835906. 5.18.107's own hunks are judged once, by its own boundary.
 *
 *   R107_DECLARED        every file 5.18.107 changes or adds, each with its kind and its reason. R107_HELD: what 5.18.107
 *                        leaves byte for byte.
 *   R107_MARK            the marker, "5.18.107 … root docs/76 §" within one line.
 *   r107_hunks()         a hunk is 5.18.107's when the marker stands in its own added lines or in the 30 lines above it,
 *                        or when it only closes a block. r107_revert_file(): the same way.
 *   r107_revert_tree()   the judged tree with 5.18.107's new files removed, its marked hunks put back to bf29cbd's lines and
 *                        manifest.json's version put back from 5.18.107 to 5.18.106 (only where that line occurs exactly
 *                        once); the count of unmarked hunks it left.
 *   r107_less()          that tree for a judged root, cached per process by the sha256 of every R107_DECLARED file in it
 *                        (and of the older layers' declared files), re-checked at every call. A checkout whose Git cannot
 *                        supply bf29cbd (at 5.18.106) is a failure of the test that asks — r107_less() throws — never a skip.
 *
 * Every person, number and message in these tests is fictitious.
 */

const R107_BASE      = 'bf29cbd';
const R107_BASE_FULL = 'bf29cbd7171639f93e674ab174a6d09948b68932';
/** The marker, as a pattern over one line. */
const R107_MARK = '#5\.18\.107[^\n]{0,40}root docs/76 §#u';
/** What a release does not ship and a weakened copy does not carry (QF_N_SKIP, tests/quote_followup/declared.php). */
const R107_SKIP = ['docs', 'prototype', 'dishnet-mikrotik-control-plane', 'data', '.git', 'scripts'];

/** Every file 5.18.107 changes or adds: path => [kind, reason]. */
const R107_DECLARED = [
    // ── step 1: the pre-existing defects (§J) ────────────────────────────────────────────────────────────────────────
    'cron/followup_send.php'                => ['changed', '§J F-1 an enquiry follow-up stored as \'DishNet Plugin\' on Uganda; §X.3 a listed number\'s draft closed; 5.18.107 (root docs/76 §E.3) an enquiry draft to a quoted phone closed superseded'],
    'workers/AiReplyWorker.php'             => ['changed', '§J F-7 a reply an opt-out suppressed is final; F-8 the photo and flyer as CLASS_REPLY; §X the list check, the alert, onDead; 5.18.107 (root docs/76 §E) Part K: the lookup, the step, the floor, the alert; §D Part Q: the kept rows, the offer flag, the block placed, the guard\'s figures; 5.18.107 (root docs/76 §W.1) the burst: step 1 the re-read, step 2 stepping aside, step 3 the claim and the collection; 5.18.107 (root docs/76 §W.2) the topic rule set at construction; §W.3 the office line after the check; §D.4 step 2 a marker-only refusal is an alert reason of its own (review R2)'],
    'lib/EvolutionApiService.php'           => ['changed', '§J F-8 sendImage() takes a class, CLASS_PROACTIVE by default'],
    'lib/NotificationService.php'           => ['changed', '§J F-8 an Inbox image passes the transactional opt-out check, then goes as CLASS_STAFF'],
    'lib/DishNetTools.php'                  => ['changed', '§J F-11 normaliseInvoice() reads `number` when `invoiceNumber` is absent'],
    // ── step 1a: Part X, the numbers the assistant never answers (§X) ─────────────────────────────────────────────────
    'migrations/092_wa_no_ai.sql'           => ['new', '§X.1 the list: wa_no_ai, lifted never deleted, its self-check'],
    'lib/NoAiList.php'                      => ['new', '§X.1 the list\'s converter (the trunk 0 dropped), lookup, add and lift'],
    'lib/NoAiAlert.php'                     => ['new', '§X.4, §X.5 the alert: who is told, the key no_ai:<row id>, the cooldown, the unreadable-list alert'],
    'lib/NoAiGuard.php'                     => ['new', '§X.2 the session-bound token, the JSON check, the evidence rule'],
    'cron/followup_scan.php'                => ['changed', '§X.3 the scan\'s SQL leaves a listed number out; 5.18.107 (root docs/76 §E.3) and a phone with a live quotation (the SQL, and the 48-hour lag in PHP)'],
    'lib/QuoteChase.php'                    => ['changed', '§X.3 open() and preSendCheck() hold a listed number'],
    'lib/OfferAudience.php'                 => ['changed', '§X.3, O13 the list as an offer exclusion'],
    'lib/WinBack.php'                       => ['changed', '§X.3, O13 the tenant passed in; a listed number gets no win-back'],
    'cron/customer_reminders.php'           => ['changed', '§X.3, O13 the tenant passed to WinBack'],
    'cron/wa_watchdog.php'                  => ['changed', '§X.4 a listed number is not paged about'],
    'cron/event_processor.php'              => ['changed', '§X.4 wa.no_ai_alert is the reply worker\'s on Uganda'],
    'workers/MediaWorker.php'               => ['changed', '§X.3, §X.5 handover(), the one funnel, holds a listed number'],
    'evo_webhook.php'                       => ['changed', '§X.4 the alert raised; the worker spawn counts it'],
    'includes/api/api_whatsapp.php'         => ['changed', '§X.2 the Inbox toggle and its status'],
    'tabs/engage/wa_inbox.php'              => ['changed', '§X.2 the Inbox toggle'],
    'tabs/engage/wa_ai_setup.php'           => ['changed', '§X.2 the list on the AI setup screen'],
    // ── step 2: 5.18.107 (root docs/76 §E) Part K, a customer who already holds a live quotation ─────────────────────
    'lib/QuoteInPlay.php'                   => ['new', '§E.1 the live quotation; §E.2.5, §E.4 the one resolver and quoted_reply_text; §E.3 the scan\'s clause'],
    'lib/QuotedFloor.php'                   => ['new', '§E.2.3 the floor: what it catches and what it excuses'],
    'lib/QuotedAlert.php'                   => ['new', '§E.2.5 the alert: its triggers, the hand-over routing it is judged against, its text and its send'],
    'lib/QuoteTracker.php'                  => ['changed', '§E.1 item 2 lagFacts(): the lag judged with what derive() reads'],
    'lib/DishNetAiBrain.php'                => ['changed', '§E.2.1 quotedRules() in the append and override prompts; actionMarkers() reads the context; §E.2.4 the three marker flags of parseMarkers(); §D.4-§D.5 Part Q: the <<QUOTATION>> offer, the replaced sentences, the marker parsed; §W.1 asksForHuman() public, its body unchanged; §W.2 rule 8 (TOPIC_RULE), its setter, rule 7\'s blank line moved below it; §W.3 human_ask on the short-circuit'],
    'lib/BrainContext.php'                  => ['changed', '§E.2.1 the sixteenth contract key, quotation, and quotationOf(), the one check; §D.4 the seventeenth, turn'],
    'lib/ReplyPrivacyGuard.php'             => ['changed', '§E.2.3 phoneSpans(), one added method; check() unchanged'],
    'lib/ReplyTotals.php'                   => ['changed', '§E.2.3 labelSpans(), one added method; findings() unchanged'],
    'tools/sales_followup.php'              => ['changed', '§E.4 show reports quoted_no_prices_enabled and the step it needs, tracking; §W.1 --check burst-drain, a named read-only mode before the step lookup'],
    'tools/set_config.php'                  => ['changed', '§E.4 the three settings are set with this tool; §D.7 Part Q\'s four; §O O7 the price fact\'s description'],
    // ── step 3: 5.18.107 (root docs/76 §D) Part Q, the connection quotation built in code; O7 ────────────────────────
    'lib/ConnectionQuote.php'               => ['new', '§D.2, §D.3 the builder: raw rows, the installation by id (O16), exactly one row, the block and its figures; §D.4 the switch and the selling predicate'],
    'lib/ShopCatalogue.php'                 => ['changed', '§D.2 load() keeps a kit\'s option, mount and plan'],
    'assets/shop/catalogue.json'            => ['changed', '§D.2 the two kits paired with their mount and plan'],
    'web_chat.php'                          => ['changed', '§D.4 the offer flag and the block on the website chat; §W.2 the topic rule set as the worker sets it'],
    'lib/QuoteTaxLine.php'                  => ['changed', '§O O7 the quotation tax line without "Nothing is added on top."'],
    'lib/KitTaxNote.php'                    => ['changed', '§O O7 the default kit note without "Nothing is added on top."'],
    // ── step 4: 5.18.107 (root docs/76 §W.1) one reply to a burst of typed messages ──────────────────────────────────────
    'lib/BurstMerge.php'                    => ['new', '§W.1 the mark, the switch and window, the queries (each through run())'],
    // ── step 5: 5.18.107 (root docs/76 §W.2–§W.6) the week's items ─────────────────────────────────────────────────
    'lib/TopicRule.php'                     => ['new', '§W.2 the one decider of rule 8: Uganda (StaffJobsGate), false on any doubt'],
    'tools/ai_eval.php'                     => ['changed', '§W.2 the topic rule set as the live worker sets it'],
    'public.php'                            => ['changed', '§W.5 the screen\'s key ai_knowledge, on Uganda only, and its *admin entry'],
    'tabs/admin/knowledge_base.php'         => ['changed', '§W.5 its own links; a redirect and the page\'s flash after a save or a toggle; the toggle key checked'],
    'includes/navigation.php'               => ['changed', '§W.5 the AI Knowledge Base menu link, admins on Uganda only'],
    'tabs/sales/ucrm_catalogue.php'         => ['changed', '§W.6 the two-prices warning box above the switch, from the screen\'s own read'],
    'tabs/sales/kyc_form.php'               => ['changed', '§W.6 the admin hint\'s line when a plan has two prices in uCRM'],
    'lib/SalesFollowupLadder.php'           => ['changed', '§W.1 ai_burst_merge_enabled and ai_burst_merge_window_minutes in the set list'],
    // ── 5.18.107's own tests and this layer ──────────────────────────────────────────────────────────────────────────
    'tests/quote_followup/FX_defects.php'   => ['new', '§L F-1, F-7, F-8, F-11'],
    'tests/quote_followup/mutants_FX.php'   => ['new', '§L the weakened copies of F-1, F-7, F-8, F-11'],
    'tests/fixtures/r107_revert.php'        => ['new', '§I rule 6 the layer'],
    'tests/quote_followup/X_noai.php'       => ['new', '§L X the list, the worker, the media worker, the senders, the watchdog, the event loop'],
    'tests/quote_followup/XW_noai_web.php'  => ['new', '§L X the webhook\'s alert, the Inbox toggle and the AI setup screen, through the plugin'],
    'tests/quote_followup/mutants_X.php'    => ['new', '§L X the weakened copies'],
    // 5.18.107 (root docs/76 §L K): Part K's tests, three sections of tests/test_quote_followup.php
    'tests/quote_followup/K_quoted.php'     => ['new', '§L K the lookup, the resolver, quoted_reply_text, the scan\'s exclusion, the sender\'s close, the tools'],
    'tests/quote_followup/KP_prompt.php'    => ['new', '§L K the prompt in three modes, the contract, the marker flags, the floor'],
    'tests/quote_followup/KR_reply.php'     => ['new', '§L K the worker: markers, hand-overs, the floor, {salesperson}, the alert and its routing'],
    'tests/quote_followup/mutants_K.php'    => ['new', '§L K the weakened copies of the lookup and the follow-ups'],
    'tests/quote_followup/mutants_KP.php'   => ['new', '§L K the weakened copies of the prompt, the flags and the floor'],
    'tests/quote_followup/mutants_KR.php'   => ['new', '§L K the weakened copies of the worker step and the alert'],
    // 5.18.107 (root docs/76 §L Q): Part Q's tests, four sections of tests/test_quote_followup.php
    'tests/quote_followup/Q_connection.php' => ['new', '§L Q the builder, the installation by id, the refusals, the block, the settings, catalogue.json'],
    'tests/quote_followup/QP_prompt.php'    => ['new', '§L Q the prompt: the offer, its precedence, the replaced sentences, byte for byte when unset'],
    'tests/quote_followup/QR_reply.php'     => ['new', '§L Q the worker: the flag, the placement, the refusal, Part K beside it, the guard\'s figures'],
    'tests/quote_followup/QW_web.php'       => ['new', '§L Q the website chat: the flag, the block, the refusal, today\'s path when unset'],
    'tests/quote_followup/mutants_Q.php'    => ['new', '§L Q the weakened copies'],
    // 5.18.107 (root docs/76 §L W.1): W.1's tests, two sections of tests/test_quote_followup.php (W1 build notes 11, 15)
    'tests/quote_followup/WB_burst.php'     => ['new', '§L W.1 the three steps, through the real webhook and the real worker'],
    'tests/quote_followup/WD_drain.php'     => ['new', '§L W.1 the drain check, through tools/sales_followup.php --check burst-drain'],
    'tests/quote_followup/wb_worker.php'    => ['new', '§L W.1 the two named test subclasses (run() recording, one query made to fail)'],
    'tests/quote_followup/wb_drive.php'     => ['new', '§L W.1 the worker in a PHP process of its own, loaded as run_worker.php loads it (WB29)'],
    'tests/quote_followup/mutants_WB.php'   => ['new', '§L W.1 the weakened copies'],
    // 5.18.107 (root docs/76 §L W.2): the topic rule's tests, a section of tests/test_quote_followup.php
    'tests/quote_followup/TR_topic.php'     => ['new', '§L W.2 the brain, the four callers on Uganda only, the email drafts never, the text'],
    'tests/quote_followup/mutants_TR.php'   => ['new', '§L W.2 the weakened copies'],
    // 5.18.107 (root docs/76 §L W.3): the office line's tests
    'tests/quote_followup/HA_office.php'    => ['new', '§L W.3 the office line through the real worker; Part K beside it; the website and email unchanged'],
    'tests/quote_followup/mutants_HA.php'   => ['new', '§L W.3 the weakened copies'],
    // 5.18.107 (root docs/76 §L W.5): the AI Knowledge Base screen's tests
    'tests/quote_followup/AK_knowledge.php' => ['new', '§L W.5 the screen through the plugin: the key, the permission, the links, the redirect, the menu link'],
    'tests/quote_followup/mutants_AK.php'   => ['new', '§L W.5 the weakened copies'],
    'tests/test_cash_in_hand_p3b_south_sudan.php' => ['changed', '§L W.5 re-pointed: the AI Knowledge Base menu link taken out of the UP pages and counted, with two copies'],
    'tests/test_bank_boundaries.php'        => ['changed', '§I rule 6 §W.5 A reads each file with 5.18.107 taken out first (r107_file), then the older layers; §M the version pin, 5.18.106 → 5.18.107'],
    'tests/test_cashbook_physical_list.php' => ['changed', '§I rule 6 §W.5 pages without the AI Knowledge Base link (pl_r107); files and the p3b test read through r107_file; §X.1 the kept test_bank_store.php read through r107_file before r104_revert (review R6); §M the version pin, 5.18.106 → 5.18.107'],
    // 5.18.107 (root docs/76 §L W.6): the two-prices warning's tests, a section of tests/test_catalogue_direct.php
    'tests/catalogue_direct/W_two_prices.php' => ['new', '§L W.6 the box, no extra read, its age, the gate, the KYC hint'],
    'tests/catalogue_direct/mutants_W.php'  => ['new', '§L W.6 the weakened copies'],
    // ── the older tests, re-pointed through the layer, never weakened ────────────────────────────────────────────────
    'tests/catalogue_direct/E_send_quote.php' => ['changed', '§O O7 E10 compares this tree with 1a0ea5f\'s run with O7 applied on Uganda (none on South Sudan), with a control'],
    'tests/quote_from_ucrm/F_send_quote.php' => ['changed', '§O O7 F6 compares this tree with f2055baf\'s run with O7 applied on Uganda (none on South Sudan), with a control'],
    'tests/wa_offers/J_south_sudan.php'     => ['changed', '§I rule 6 J06 renders the judged tree with 5.18.107 taken out (r107_less)'],
    'tests/wa_offers/M_boundary.php'        => ['changed', '§I rule 6 M03-M05 read the judged tree with 5.18.107 taken out (r107_less); M01 unchanged'],
    'tests/quote_followup/_lib.php'         => ['changed', '§I rule 6 a copy planted for the 5.18.107 layer is asserted outside its markers\' windows (r107_outside)'],
    'tests/quote_followup/mutants_N.php'    => ['changed', '§I rule 6 QN8 moved out of the I3 re-point\'s window, with r107_outside (review, 26 Nov)'],
    'tests/quote_followup/mutants_U.php'    => ['changed', '§I rule 6 UB6, judged by U24 through r107_less, asserted outside 5.18.107\'s windows (r107_outside; review recheck)'],
    'tests/fixtures/r106_revert.php'        => ['changed', '§I rule 6 r106_less_build() reads r107_less() of the judged root'],
    'tests/quote_followup/U_unjam.php'      => ['changed', '§I rule 6 U20–U24 judge r107_less() of the root against 7835906'],
    // 5.18.107 (root docs/76 §T.15): the release suite's findings, re-pointed on purpose, never weakened
    'tests/voice_switches/VK_tool.php'      => ['changed', '§T.15 VK1 reads the judged tree with 5.18.105 onward taken out (r105_less), as TL14 does'],
    'tests/quote_followup/F_stops.php'      => ['changed', '§T.15 F19\'s two quotations valid 30 days past the run (the real clock)'],
    'tests/quote_followup/M_logging.php'    => ['changed', '§T.15 M02\'s quotation valid 30 days past the run (quote_chase tracks it at the real clock)'],
    'tests/sales_followup_tool/_lib.php'    => ['changed', '§T.15 sft_chase() takes valid_until (20 Nov 2026 by default)'],
    'tests/sales_followup_tool/CK_checks.php' => ['changed', '§T.15 CK12\'s quotation valid 30 days past the run (the real day)'],
    'tests/test_sales_pilot.php'            => ['changed', '§J F-8 the photo copy\'s anchor: the send names its class'],
    'tests/quote_followup/G_sender.php'     => ['changed', '§J F-1 G15: on Uganda the enquiry is stored as \'DishNet Plugin\' with every switch off too'],
    'tests/quote_followup/mutants_G.php'    => ['changed', '§J F-1 QM38c: the copy puts the old label back on Uganda'],
    'tests/test_event_processor_protected.php' => ['changed', '§X.4 the copies\' anchors: Uganda\'s list carries wa.no_ai_alert'],
    'tests/voice_ack/A_gates.php'           => ['changed', '§X.4 A01: on Uganda the reply worker takes wa.no_ai_alert too'],
    'tests/voice_ack/mutants_A.php'         => ['changed', '§X.4 A1b\'s anchor: the event list as 5.18.107 writes it'],
    'tests/test_bank_store.php'             => ['changed', '§X.1 092 is the last migration'],
    'tests/test_quote_company.php'          => ['changed', '§I rule 6 I5 judges the migrations with 5.18.107 taken out (r107_less); 5.18.107 (root docs/76 §E.4) I3 judges tools/set_config.php so too; §O O7 E and S compare with ce7ac388\'s text and journey with O7 applied; §W.5 S takes the AI Knowledge Base menu entry out of this tree\'s pages on Uganda, once per page, and counts it (none on South Sudan); §M the version pin, 5.18.106 → 5.18.107'],
    'tests/test_sales_numbers.php'          => ['changed', '5.18.107 (root docs/76 §I rule 6, §X.2) R holds wa_ai_setup.php with 5.18.107 taken out (r107_file)'],
    'tests/voice_ack/H_static.php'          => ['changed', '5.18.107 (root docs/76 §I rule 6) H06 judges the five files with 5.18.107 taken out (r107_less)'],
    'tests/test_brain_context.php'          => ['changed', '5.18.107 (root docs/76 §E.2.1, §D.4) re-pointed on purpose: seventeen contract keys'],
    // 5.18.107 (root docs/76 §O, O7): the tests that pin "Nothing is added on top.", re-pointed on purpose
    'tests/test_quote_tax_line.php'         => ['changed', '§O O7 APPROVED without the phrase; the tie to the template\'s clause 2 cut on purpose (the owner edits it in uCRM)'],
    'tests/test_kit_tax_note.php'           => ['changed', '§O O7 APPROVED without the phrase'],
    'tests/test_quote_summary.php'          => ['changed', '§O O7 the tax line without the phrase'],
    'tests/test_airtel_money.php'           => ['changed', '§O O7 the tax line without the phrase'],
    // ── the release cut (§M): the version, 5.18.106 → 5.18.107 ─────────────────────────────────────────────
    'manifest.json'                         => ['changed', '§M the version line, 5.18.106 → 5.18.107'],
    'SAFETY.md'                             => ['changed', '§M the 5.18.107 section of the VERSION LOG'],
    'tests/test_distributor_apply.php'      => ['changed', '§M the version pin, 5.18.106 → 5.18.107'],
    'tests/test_distributor_link_ucrm.php'  => ['changed', '§M the version pin, 5.18.106 → 5.18.107'],
    'tests/test_distributor_notify.php'     => ['changed', '§M the version pin, 5.18.106 → 5.18.107'],
    'tests/test_distributor_registry.php'   => ['changed', '§M the version pin, 5.18.106 → 5.18.107'],
    'tests/test_distributor_territory.php'  => ['changed', '§M the version pin, 5.18.106 → 5.18.107'],
];

/** Every setting an added 5.18.107 line reads that bf29cbd never read (judged by FX's XB05). Part X adds one. */
const R107_SETTINGS = [
    'no_ai_alert_cooldown_hours',    // §X.6, read by lib/NoAiAlert.php (default 3)
    // 5.18.107 (root docs/76 §E.4): Part K's switch, its reply text and its alert cooldown (lib/QuoteInPlay.php)
    'quoted_no_prices_enabled', 'quoted_reply_text', 'quoted_alert_cooldown_hours',
    // 5.18.107 (root docs/76 §E.2.3): an existing setting, read now by Part K's floor as a known number
    'quote_company_phone',
    // 5.18.107 (root docs/76 §D.7): Part Q's switch and its three texts (lib/ConnectionQuote.php)
    'connection_quote_enabled', 'connection_quote_transport', 'connection_quote_tax_line', 'connection_quote_closing',
    // 5.18.107 (root docs/76 §W.1): the burst's switch and window (lib/BurstMerge.php)
    'ai_burst_merge_enabled', 'ai_burst_merge_window_minutes',
];

/** What 5.18.107 leaves byte for byte. */
const R107_HELD = [
    'lib/WaSendBudget.php', 'lib/StaffJobsGate.php', 'lib/FollowUpPolicy.php', 'lib/FollowUpService.php',
    'lib/ConversationService.php', 'lib/PluginLog.php', 'lib/AutomationPolicy.php', 'lib/ContactOptOut.php', 'lib/Handover.php',
    'lib/AlertService.php', 'lib/TenantProfile.php', 'lib/NotifyGate.php', 'lib/InboxReplyRoute.php',
    'cron/master.php', 'cron/quote_chase.php', 'cron/offers_send.php', 'cron/followup_run.php', 'cron/followup_close.php',
    'migrations/',
];

/** Is $rel declared — by its own entry, or under a declared new directory? The entry's path, or null. */
function r107_declared_entry(string $rel): ?string
{
    if (isset(R107_DECLARED[$rel])) return $rel;
    foreach (R107_DECLARED as $path => $row) {
        if (substr($path, -1) === '/' && strpos($rel, $path) === 0) return $path;
    }
    return null;
}

/** A plugin tree's files, rel => absolute, the skipped top-level directories left out. */
function r107_walk(string $tree): array
{
    $out = [];
    if (!is_dir($tree)) return $out;
    $it = new \RecursiveIteratorIterator(new \RecursiveCallbackFilterIterator(
        new \RecursiveDirectoryIterator($tree, \FilesystemIterator::SKIP_DOTS),
        function ($f) use ($tree) { return !in_array(explode('/', substr($f->getPathname(), strlen($tree) + 1))[0], R107_SKIP, true); }));
    foreach ($it as $f) if ($f->isFile()) $out[substr($f->getPathname(), strlen($tree) + 1)] = $f->getPathname();
    ksort($out);
    return $out;
}

/**
 * bf29cbd's plugin tree, from this checkout's Git, into $dir (made once per process; '' picks a folder under the
 * process's temporary folder): [dir|null, reason]. Its manifest must read 5.18.106. Never from a working tree. A checkout
 * that cannot supply it is a failure of the test that asks, never a skip.
 */
function r107_base(string $dir = ''): array
{
    static $got = null;
    if ($got !== null && is_dir((string)$got[0])) return $got;
    if ($dir === '') {   // a folder of its own, removed when the process ends (a caller's folder is the caller's to remove)
        $dir = rtrim(sys_get_temp_dir(), '/') . '/r107-base-' . getmypid() . '-' . bin2hex(random_bytes(3));
        register_shutdown_function(function () use ($dir) { exec('rm -rf ' . escapeshellarg($dir) . ' ' . escapeshellarg($dir . '.tar')); });
    }
    @mkdir($dir, 0700, true);
    $checkout = dirname(__DIR__, 2);
    $top = trim((string)shell_exec('git -C ' . escapeshellarg($checkout) . ' rev-parse --show-toplevel 2>/dev/null'));
    $o = [];
    exec('git -C ' . escapeshellarg($top !== '' ? $top : $checkout) . ' archive -o ' . escapeshellarg($dir . '.tar') . ' '
        . escapeshellarg(R107_BASE_FULL . ':dishnet-hybrid-sudan') . ' 2>&1 && tar -xf ' . escapeshellarg($dir . '.tar') . ' -C ' . escapeshellarg($dir) . ' 2>&1', $o, $rc);
    @unlink($dir . '.tar');
    $ver = (string)(json_decode((string)@file_get_contents($dir . '/manifest.json'), true)['information']['version'] ?? '');
    $got = ($rc === 0 && $ver === '5.18.106') ? [$dir, ''] : [null, 'git could not supply ' . R107_BASE . ' (5.18.106): rc ' . $rc . ' ' . trim(implode(' ', $o)) . ' version ' . $ver];
    return $got;
}

/**
 * The hunks of $new against $old (diff -U0), each [oldStart, oldLen, newStart, newLen, added lines, removed lines,
 * marked]. marked: R107_MARK in its own added lines, in the 30 lines above it, or a hunk that only closes a block —
 * qf_n_hunks' rule (tests/quote_followup/declared.php), with 5.18.107's marker.
 */
function r107_hunks(string $oldFile, string $newFile): array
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
        $out[$k][6] = preg_match(R107_MARK, implode("\n", $plus)) === 1 || preg_match(R107_MARK, $span) === 1 || $closer;
    }
    return $out;
}

/** $newFile's text with its marked hunks put back to $oldFile's lines; [text, unmarked hunk count]. */
function r107_revert_file(string $oldFile, string $newFile): array
{
    $old = explode("\n", (string)@file_get_contents($oldFile));
    $new = explode("\n", (string)@file_get_contents($newFile));
    $unmarked = 0;
    foreach (array_reverse(r107_hunks($oldFile, $newFile)) as [$os, $ol, $ns, $nl, , , $marked]) {
        if (!$marked) { $unmarked++; continue; }
        array_splice($new, $nl === 0 ? $ns : $ns - 1, $nl, array_slice($old, $ol === 0 ? $os : $os - 1, $ol));
    }
    return [implode("\n", $new), $unmarked];
}

/**
 * The judged tree with exactly 5.18.107's declared files and hunks taken out, built in $dest (the skipped directories left
 * out): every declared new file removed; every declared changed file's marked hunks put back to $base's lines (an unmarked
 * hunk stays, so the tree then differs from bf29cbd there); manifest.json's version line put back. For the real tree the
 * result is bf29cbd's, file for file. Returns the count of unmarked hunks left in declared files.
 */
function r107_revert_tree(string $tree, string $base, string $dest): int
{
    @mkdir($dest, 0700, true);
    foreach (scandir($tree) ?: [] as $e) {
        if ($e === '.' || $e === '..' || in_array($e, R107_SKIP, true)) continue;
        exec('cp -R ' . escapeshellarg($tree . '/' . $e) . ' ' . escapeshellarg($dest . '/') . ' 2>/dev/null');
    }
    foreach (R107_DECLARED as $path => [$kind]) {
        if ($kind === 'new' && substr($path, -1) === '/' && !is_dir($base . '/' . $path)) exec('rm -rf ' . escapeshellarg($dest . '/' . rtrim($path, '/')));
    }
    $left = 0;
    foreach (r107_walk($dest) as $rel => $abs) {
        $entry = r107_declared_entry($rel);
        if ($entry === null) continue;
        if (R107_DECLARED[$entry][0] === 'new') { if (!is_file($base . '/' . $rel)) @unlink($abs); continue; }
        if (!is_file($base . '/' . $rel)) continue;
        if ($rel === 'manifest.json') {
            $s = (string)file_get_contents($abs);
            if (substr_count($s, '    "version": "5.18.107",') === 1) file_put_contents($abs, str_replace('    "version": "5.18.107",', '    "version": "5.18.106",', $s));
            continue;
        }
        [$text, $n] = r107_revert_file($base . '/' . $rel, $abs);
        $left += $n;
        file_put_contents($abs, $text);
    }
    return $left;
}

/** The cache key of r107_less(): the root's real path plus the sha256 of every R107_DECLARED file in it. */
function r107_less_key(string $real): string
{
    $h = hash_init('sha256');
    hash_update($h, $real . "\0");
    // also every file the older layers read after this one (R106_DECLARED, R105_DECLARED, when loaded), so a change to one
    // of them rebuilds this copy and, through its new folder, every older tree built from it — r106_less_key()'s rule
    $lists = R107_DECLARED + (defined('R106_DECLARED') ? constant('R106_DECLARED') : []) + (defined('R105_DECLARED') ? constant('R105_DECLARED') : []);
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
 * The judged tree with 5.18.107 taken out, and the count of unmarked 5.18.107 hunks left: [dir, left]. Built under $tmp,
 * only from $root, and cached per process by r107_less_key() — re-checked at every call, rebuilt on any difference.
 * Throws when bf29cbd cannot be had from Git, or when $root holds no plugin: a failure, never a skip.
 */
function r107_less_build(string $root, string $tmp): array
{
    static $cache = [];
    // 5.18.108 (root docs/77 §QF.12): 5.18.108 taken out first, against 771a3c1, so this layer meets 5.18.107's tree exactly
    // as before (r108_less throws, as this does, when Git cannot supply its base or the root holds no plugin)
    $real = realpath(r108_less($root, $tmp));
    if ($real === false || !is_file($real . '/manifest.json')) throw new \RuntimeException('r107_less: ' . $root . ' holds no plugin');
    $key = r107_less_key($real);
    if (isset($cache[$key]) && is_dir($cache[$key][0])) return $cache[$key];
    [$base, $why] = r107_base(rtrim($tmp, '/') . '/r107-base');
    if ($base === null) throw new \RuntimeException('r107_less: ' . $why);
    $dest = rtrim($tmp, '/') . '/r107-less-' . substr($key, 0, 12) . '-' . bin2hex(random_bytes(3));
    $left = r107_revert_tree($real, $base, $dest);
    if (r107_less_key($real) !== $key) throw new \RuntimeException('r107_less: ' . $root . ' changed while 5.18.107 was taken out of it');
    $cache[$key] = [$dest, $left];
    return $cache[$key];
}

/** The judged tree $root with 5.18.107 taken out against bf29cbd: its folder (§I rule 6). */
function r107_less(string $root, string $tmp): string
{
    return r107_less_build($root, $tmp)[0];
}

/** The count of unmarked 5.18.107 hunks r107_less() left in $root's declared files (0 for the real tree). */
function r107_less_left(string $root, string $tmp): int
{
    return r107_less_build($root, $tmp)[1];
}

/**
 * A weakened copy's own check, r105_planted_outside()'s rule one release on (§I rule 6): the edit it plants stands in a hunk
 * the 5.18.107 layer leaves in place — unmarked, and at least $min lines below every 5.18.107 marker above it (the layer's
 * own rule: a marker in the hunk's added lines or in the 30 lines above it; one below cannot mark it). '' when it does,
 * else why not. QN8 needed it: step 2's I3 re-point put a marker 24 lines above its old anchor in
 * tests/test_quote_company.php, and the layer then put the planted edit back without a word (review, 26 Nov).
 */
function r107_planted_outside(string $tree, string $rel, int $min = 31): string
{
    [$base, $why] = r107_base();
    if ($base === null) return $why;
    $new = $tree . '/' . $rel;
    $old = $base . '/' . $rel;
    if (!is_file($new) || !is_file($old)) return $rel . ' is not in both the copy and ' . R107_BASE;
    $marks = [];
    foreach (explode("\n", (string)file_get_contents($new)) as $i => $l) if (preg_match(R107_MARK, $l) === 1) $marks[] = $i + 1;
    $unmarked = [];
    foreach (r107_hunks($old, $new) as [$os, $ol, $ns, $nl, , , $marked]) {
        if (!$marked) $unmarked[] = [$ns, $nl === 0 ? $ns : $ns + $nl - 1];
    }
    if ($unmarked === []) return 'no unmarked hunk in ' . $rel . ': the 5.18.107 layer would put the planted edit back without a word';
    foreach ($unmarked as [$a, $b]) foreach ($marks as $m) {
        if ($m > $b) continue;
        $d = $m < $a ? $a - $m : 0;
        if ($d < $min) return $rel . ' +' . $a . '…' . $b . ' stands ' . $d . ' line(s) below the 5.18.107 marker at line ' . $m . ' (at least ' . $min . ' asked)';
    }
    return '';
}

/** $rel in r107_less()'s tree for $root: its path, or null where 5.18.107 taken out leaves no such file. */
function r107_file(string $root, string $tmp, string $rel): ?string
{
    $p = r107_less($root, $tmp) . '/' . $rel;
    return is_file($p) ? $p : null;
}
