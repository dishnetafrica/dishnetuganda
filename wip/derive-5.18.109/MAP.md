# deploy-5.18.109.sh — the map of the 5.18.108 derivation against 5.18.109's cut 1 (20 Dec 2026)

Written by nine read-only readers (root docs/81 §R.6.1), one per part of wip/derive-5.18.108/ and one for the new checks,
against cut 1 (`d8aa5ce`) on base `3767406`. Root docs/81 §R.6's decisions answer the open questions and win where they
differ. Line numbers are those of scripts/deploy-5.18.108.sh (as committed in 309111b) and of wip/derive-5.18.108/, as read on
20 Dec. The completeness critic was stopped by a usage limit and is run again over this file.


## partA — identity: the pin, the baseline, the PREV chain, the three sha256 lists and their counts, OUT, COPY_MARK, QC-RB1, the constants' release-naming comments

**What it did for 5.18.108.** Abbreviations: S108:n = scripts/deploy-5.18.108.sh as committed in 309111b (sha256 e0851a10aeb3714d…, 16,463 lines, identical to the working tree); pA:n = wip/derive-5.18.108/partA.py; D81:n = docs/81-uganda-price-hi-same-day-leads-5-18-109-design.md; D07:n = docs/07-change-control.md; B = 3767406; C1 = d8aa5ce (cut 1).

partA refused any source that was not 5.18.107's script pinned to 771a3c1 (VERSIONS 106/107/108, pA:29, :160-179). It asserted 5.18.107's own lists at the sha Git gives each file: 416 kept, 115 pinned, 75 changed and 40 added, with its nine lib classes (pA:181-208). It read 5.18.108's delta from Git: 11 added (three lib classes and 8 tests), 41 changed, runtime 20 changed and 3 added, and no migrations/ path (pA:210-224). It asserted that HELD (40), HELD_ELSEWHERE (2) and NOT_IN_DELTA (10) lie outside the delta and that LEAVES (10) lie inside it (pA:225-235). It split the changed files 10 / 29 / 2 and built the kept list (416−10)+(115−29) = 492 (pA:231-251). It checked A0's rule (pA:252-268) and that ConnectionQuote and QuoteInPlay are the only two of 5.18.107's nine lib classes it changes (pA:274-278). It moved COPY_MARK to workers/AiReplyWorker.php (QD1, pA:269-273, :480-506).

It rewrote:
- the three SUMS blocks, their _N counts, and EXPECTED_ADDED/EXPECTED_CHANGED (pA:285-293);
- the pin and baseline constants, their comments, and RELEASE_BRANCH (pA:295-310);
- OUT and the folder literals (pA:312-326), then guarded that only the state-file literal of the old folder remains (pA:474-478);
- the four prose blocks of the lists (pA:328-379);
- the PREV chain, adding PREV11 = 5.18.97 (QD2), with A14's loop, its three messages, its ok line, its comments and the header's paragraph (pA:381-473);
- QC-RB1: 11 words, control r108_revert.php at 17 lines (pA:508-591);
- the constants' release comments: CIH, MOVELIST, the repair key, and A22's DF-2 sentence. V4's comment was asserted unchanged (pA:593-610).

**Carried unchanged.**
- The mechanism: const, count_const, block, replace_block, sums, wrap, flat, enum and is_runtime (pA:85-153). Every edit asserts its anchor, its count and its result.
- The kept-list rule and A0's checks (pA:242-268), measured on C1:
  - all 487 new kept files are identical at B and C1;
  - the 473 of them from 5.18.108's kept list are also identical at 771a3c1 and B;
  - all 72 changed files differ;
  - all 17 added files are absent at B;
  - no path holds a space or a glob character.
- RELEASE_A_BASE (e076632) and BRANCH (S108:839, :841). Only RELEASE_A_BASE's comment changes (below).
- What follows by itself:
  - PREV_STATE comes from $BASELINE_VERSION (S108:1732), so it becomes 5.18.108's state file.
  - STATE comes from $EXPECTED_VERSION (S108:846), and so does the lk key file (S108:7576).
  - RD1's state-5.18.109.env and lk-key-5.18.109 therefore need no edit beyond the header literal at S108:179.
- QC-RB1's shell machinery (S108:15789-15808): qc_rb1_n, the sweep of every file $BASELINE_COMMIT tracks (data/ aside), a missing file counting as a failure, and the control-count case. Only the words, counts, control path and prose change.
- NOT_IN_DELTA's ten (pA:79-81) and HELD_ELSEWHERE's two (pA:70): none is in Git's B→C1 delta (measured).
- The quote_followup loader glob (QC_TEST_GLOBS' surviving entry, pA:43-49):
  - tests/test_quote_followup.php is outside the delta and in the new kept list;
  - each of its four glob lines occurs once at B (B:dishnet-hybrid-sudan/tests/test_quote_followup.php:35-36, :44-45);
  - all 12 tests/quote_followup files C1 adds match its two globs: EX_existing, FW_withhold, PH_price_hi, US_standing, VB_winback, ZB_boundary, and mutants_EX, _FW, _PH, _US, _VB, _ZB.
- No runtime file of B names a test section folder: `git grep -E 'quote_followup/|catalogue_direct/'` over B's non-test *.php gives rc=1 (pA:539-542).
- T1_TEST and T4_TEST (S108:1646-1647) are unchanged by C1, and at B neither names quote_followup, catalogue_direct or r109_revert (0 hits each).
- The pin-name rules (pA:174-177):
  - `git log -1 --format=%h d8aa5ce -- dishnet-hybrid-sudan` gives d8aa5ce, 7 characters;
  - d8aa5ce and 3767406 each name one commit (`rev-parse --verify`);
  - `git diff --name-only 3767406 d8aa5ce` holds no path outside dishnet-hybrid-sudan/.
- The COPY_MARK history comment at S108:13943-13946 ("COPY_MARK since 5.18.108; 5.18.107 and 5.18.106 off cron/followup_send.php…") and the echo "— R19 judges from it" (S108:13993) stay true. The mustnots at pA:505-506 stay as guards.
- A14's PREV_COPY loop and its note (S108:13300-13307, :13334) follow $PREV_STATE by themselves (pA:428-429).

**Must change.**
- **Re-anchor on 5.18.108's own text.** 5.18.108's edits are not re-run, and these anchors exist only as 5.18.108's partA wrote them:
  - the constants at S108:833-840 and :845;
  - the folder literals at S108:31, :179, :554 (twice), :564, :729 and :3377;
  - the kept prose at S108:935-955, the changed prose at :1452-1455, the pin prose at :1501-1503 and the delta prose at :1622-1624;
  - the _N lines at S108:1451, :1500 and :1559;
  - the chain at S108:1733-1758;
  - the header paragraph at S108:490-503;
  - A14 at S108:13278-13284, :13289, :13297-13298, :13308, :13312-13314, :13329-13330, :13338 and :13339;
  - the constants' comments at S108:853, :1776, :1779-1780, :1791 and :1793;
  - the COPY_MARK comment and line at S108:1794-1798, and S108:13931 and :13988;
  - QC-RB1 at S108:15763-15810.

  Three of 5.18.108's end prefixes no longer begin a line, because the wrap moved them:
  - '# after a rollback.' (pA:355): the kept prose now ends at S108:955 '# changes; Q-CA1 installed after the copy; RB after a rollback.';
  - '# one listed here).' (pA:360): the changed prose now ends at S108:1455 '# 11 files 5.18.108 adds (8 tests and three lib classes) have no 5.18.107 form (A0 refuses one listed here).';
  - '# /root/dnb-5.18.97/state-5.18.97.env and the ones kept beside each) — is not' (pA:433): now split over S108:13283-13284, so the end prefix is '# ones kept beside each) — is not'.
  - Why: lines_between and sub assert their anchors. Every 5.18.108 anchor names 5.18.107's or 5.18.106's text, which is gone.
  - Evidence: pA:296-310, :313-326, :354-378, :395-396, :405-413, :432-433, :442-455, :458-459, :483-501, :585, :594-604; the S108 lines listed.
- **Identity (RD1):**
  - VERSIONS becomes ("5.18.107", "5.18.108", "5.18.109").
  - The source must carry EXPECTED_PLUGIN_COMMIT_FULL 37674067984649cbadd906f8f27d03886e3ce207 and BASELINE_COMMIT_FULL 771a3c12fd92cf195ed51b480becd8e21b9939ed. Git gives 3767406^ = 771a3c1.
  - The source's RELEASE_BRANCH release/5.18.108 is rewritten to release/5.18.109.
  - EXPECTED_VERSION becomes 5.18.109 and BASELINE_VERSION 5.18.108.
  - Why: every identity assert names the previous triple.
  - Evidence: pA:29, :165-179, :302, :306-307, :310; S108:833-840; C1:dishnet-hybrid-sudan/manifest.json:8 `"version": "5.18.109"`; B manifest.json:8 `"version": "5.18.108"`; D81:451.
- **The source's own lists:**
  - N_KEPT/N_PIN/N_CHANGED = 416/115/75 become 492/52/41, and N_ADDED_107_SRC = 40 becomes 11.
  - PREV_KEPT and PREV_CHANGED are checked at 771a3c1's sha; PIN_SHA256S at B's.
  - EXPECTED_ADDED and EXPECTED_CHANGED must equal Git's 771a3c1→B delta (11 added, 41 changed).
  - The lib check (pA:207) becomes 5.18.108's three: FeeProducts, PaymentClaim and QuoteYes.
  - All of this was measured to hold on S108.
  - Why: partA first proves that the source is the script it expects, by its own lists.
  - Evidence: pA:24-25, :181-208; S108:1451 PREV_KEPT_N=492, :1500 PREV_CHANGED_N=41, :1559 PIN_SHA_N=52, :1625-1626.
- **5.18.109's delta constants.** Read on C1. RD26 and §R.6.1 say they are re-read at the pin and a difference is refused, never adjusted.
  - 17 added and 72 changed: 89 files.
  - Runtime files: 27 changed and 3 added.
  - The changed files split as 19 from 5.18.108's kept list, 38 from its pinned list and 15 in neither.
  - The new kept list is (492−19)+(52−38) = 473+14 = 487.
  - The 15 in neither are: ai_tools.php, production-preflight.php, tabs/help/training.php, tests/fixtures/notify_reminders_side.php, tests/test_bot_stays_awake.php, tests/test_knowledge_seed.php, tests/test_pilot_safety.php, tests/test_reminders_one_path.php, tests/test_total_to_get_connected.php, tools/hardware_diff.php, tools/import-from-ucrm.php, tools/knowledge_seed.json, tools/pdf_template_doctor.php, tools/price_check.php and ucrm_pdf_templates/quotation_uganda/template.html.twig.
  - Why: these replace 10/29/2/492, 11/41 and 20/3. With the old values every count assert refuses.
  - Evidence: pA:26-28, :213-248; `git diff --name-status --no-renames 3767406 d8aa5ce` (17 A, 72 M), computed against S108's PREV_KEPT_SHA256S and PIN_SHA256S; D81:389-392 (cut 1: 89, 72 + 17, runtime 27 + 3).
- **The added non-test files (RD5).** LIB_ADDED becomes [lib/CustomerStanding.php, lib/ExistingCustomer.php], and 5.18.107's MIG_ADDED is revived as migrations/093_price_hi_lead_ask.sql.
  - pA:215 must read `sorted(LIB_ADDED + [MIG_ADDED])`, the 5.18.107 form.
  - pA:218-220 ("nothing under migrations/ added or changed") becomes "exactly 093 added under migrations/, nothing there changed".
  - Why: as written, pA:215 refuses (093 is a non-test added file) and pA:218 refuses (093 is a migrations/ path).
  - Evidence: pA:30-32, :215-220; wip/derive-5.18.107/partA.py:30-32, :202; C1's only migrations/ path is `A migrations/093_price_hi_lead_ask.sql`; D81:455.
- **HELD drops exactly the four files RD4 names:** lib/QuoteTaxLine.php, tools/sales_followup.php, tests/test_catalogue_direct.php and tests/test_wa_send_budget.php.
  - Why: all four are in C1's delta, so the loop at pA:225-227 raises "PART A: 5.18.109 changes …". The other 36 are measured in the new 487.
  - Evidence: pA:57-68, :225-227, :249-251; D81:454.
  - Consequences for other parts: QuoteTaxLine::TEXT changes (RD17). tools/sales_followup.php's burst-drain lines and N_SW are partSA's and partB's to re-read. QF-G3's send-site table (tests/test_wa_send_budget.php) is no longer held.
- **LEAVES becomes the 19 files of 5.18.108's kept list in C1's delta:** tests/test_master_104.php, tests/test_wa_send_budget.php, tests/test_catalogue_direct.php, tests/test_quote_from_ucrm.php, tests/log_mask/_lib.php, lib/DishNetTools.php, lib/QuoteTaxLine.php, lib/WinBack.php, tests/catalogue_direct/E_send_quote.php, tests/quote_followup/mutants_N.php, tests/quote_followup/mutants_U.php, tests/quote_from_ucrm/F_send_quote.php, tests/test_airtel_money.php, tests/test_bank_store.php, tests/test_kit_tax_note.php, tests/test_sales_numbers.php, tools/sales_followup.php, tests/quote_followup/QP_prompt.php and tests/quote_followup/X_noai.php.
  - Why: 4 of 5.18.108's ten LEAVES are in C1's delta again: cron/followup_run.php, lib/AlertService.php, lib/FollowUpPolicy.php and lib/PublicPriceFeed.php. They now come from the pinned list, so `sorted(from_kept) != sorted(LEAVES)` at pA:234 refuses.
  - Evidence: pA:72-75, :228-235.
- **The lib-class check (pA:274-278).** It becomes: of 5.18.108's three lib classes, 5.18.109 changes exactly lib/FeeProducts.php (PaymentClaim and QuoteYes are kept); of 5.18.107's nine, exactly lib/ConnectionQuote.php.
  - Why: as written it expects ConnectionQuote and QuoteInPlay. QuoteInPlay is now kept.
  - Evidence: pA:274-278; C1's from_pin list holds lib/FeeProducts.php and lib/ConnectionQuote.php.
- **COPY_MARK stays on workers/AiReplyWorker.php (RD2).** pA:270-273 becomes three asserts: the file is in changed, not added, and exists at B (all measured).
  - The move edit (pA:486-501) is replaced by a re-dating. S108:1794-1797 says "since 5.18.108, changed by 5.18.109 too (root docs/81 §R.6 RD2; stamp_copy stamps only the delta)"; S108:13988 changes "a file 5.18.108 changes" to "a file 5.18.109 changes".
  - pA:504 still asserts `COPY_MARK="workers/AiReplyWorker.php"` once (S108:1798).
  - Why: the old texts that the subs anchor on are gone. An old==new sub of the COPY_MARK line would fail the REPLACEMENT COUNT check, or else change nothing.
  - Evidence: pA:36-37, :269-273, :480-506; S108:1794-1798, :13988; `git cat-file -e 3767406:…/workers/AiReplyWorker.php` succeeds; D81:452.
- **The PREV chain grows to PREV12 = 5.18.97 (RD3).**
  - pA:384: range(2, 12), old[0] = 5.18.106, old[-1] = 5.18.97.
  - pA:390: the new chain has 11 entries (5.18.107…5.18.97).
  - NUM gains 12: "twelve", for "two to twelve releases back" (NUM[len(chain)+1]). "eleven" serves the "eleven before" of the A14 comment.
  - The loops at pA:410-413, :417-418 and :424-426 become range(2, 13).
  - A14's loop anchor becomes `"$PREV10_STATE" "$PREV10_STATE".prev-* "$PREV11_STATE" "$PREV11_STATE".prev-*; do` (S108:13289, count 1). The messages anchor becomes "of $PREV9_VERSION's, of $PREV10_VERSION's or of $PREV11_VERSION's" (count 3: S108:13329, :13330, :13339). The ok line's enum covers range(2, 12) (S108:13338).
  - The chain comment reads "since 5.18.109 … PREV12 keeps 5.18.97's STRAY_Q_FAILED record in reach, as PREV11 did in 5.18.108 — root docs/81 §R.6 RD3 … PREV_STATE, above, is 5.18.108's (production's COPY_AT of 18 Dec 19:33:49 UTC among its lines)".
  - Why: the source already holds PREV2…PREV11, so pA:384 refuses it and NUM[12] raises KeyError.
  - Evidence: pA:82, :383-426; S108:1733-1758; D07:17857 (copy 19:33:49 UTC); D81:453.
- **A14's comments and the header's paragraph.**
  - The chain comment (S108:13278-13284) gets 12 paths, starting /root/dnb-5.18.108/state-5.18.108.env, and "5.18.108's, and the eleven before".
  - S108:13297-13298: "5.18.107's deploy is one … after 5.18.107's latest copy" becomes 5.18.108's.
  - S108:13308 and :13312: "a deploy of 5.18.108" and "a rolled-back 5.18.108" become 5.18.109.
  - S108:13313-13314 becomes "5.18.108's own copy (18 Dec 19:33:49 UTC) is followed by the quarantine's --check begun 18 Dec 20:23:35 UTC, which PASSED (PREV_COPY, above; root docs/07, 18 Dec)".
  - The header paragraph (S108:490-503) gains 5.18.108's state file and reads "after 5.18.108's own copy" and "a deploy of 5.18.109". The literals sit at pA:463-464.
  - The state-file musts (pA:471-473) run over [5.18.108] + chain.
  - Why: they describe the live release and the --check that cleared it, which are now 5.18.108's.
  - Evidence: pA:431-473; S108:490-503, :13278-13314; D07:17857, :17913 (20:23:35 UTC PASSED, 9 ok); D81:451.
- **The pin and baseline comments (RD1).**
  - EXPECTED_PLUGIN_COMMIT's comment names:
    - Part FW and O15 in force from the copy, with no switch; O15 does nothing while ai_plan_exclude_ids is absent;
    - Parts E, V and U built and off (existing_customer_enabled, winback_ended_enabled, customer_standing_enabled), absent live, and any one on is NO-GO (RD8);
    - the runtime counts from len(rt_c) and len(rt_a): 27 changed and 3 added (two lib classes and migration 093, applied at the copy's first boot and read by nothing);
    - Part QF's two switches staying off;
    - that neither the deploy nor its rollback writes a setting.
  - BASELINE_COMMIT's comment: 5.18.108, Part QF; live since the copy of 18 Dec 19:33:49 UTC; its second --after-only PASSED at 20:18:45 UTC; the quarantine's --check PASSED at 20:23:35 UTC; Part QF's switch-on suspended (root docs/77 §QF.15.9); "as 5.18.108's did".
  - RELEASE_A_BASE's comment: "through 5.18.108".
  - Why: the current texts describe 5.18.108 as the release and 5.18.107 as live.
  - Evidence: pA:296-309; S108:833, :836, :839; D07:17521, :17857, :17907, :17913; D81:436-445, :451.
- **OUT and the folder literals become /root/dnb-5.18.109.** They are S108:31, :179 (the lk key, lk-key-5.18.109), :554 (twice), :564, :729, :845 and :3377. The folder guard (pA:474-478) then runs on /root/dnb-5.18.108 and allows only /root/dnb-5.18.108/state-5.18.108.env, and the mustnot becomes "dnb-5.18.108/lk-key".
  - Why: this is the run's folder (RD1).
  - Evidence: pA:313-326, :474-478; S108 lines as listed. The guard collides with partH's text: see Questions.
- **The prose of the lists:**
  - Kept: the 473 of 5.18.108's own kept list that 5.18.109 does not change ("all but the 19 it does"), then the 14 of its own release files that 5.18.109 does not change ("all but the 38 it does").
  - Changed: 19 from the kept list, 38 from the delta, 15 in neither.
  - Pin: 17 added = two lib classes, migration 093 and 14 tests.
  - Delta: "17 added, 72 changed — 89".
  - The test count must use 5.18.107's formula, n_a − len(LIB_ADDED) − 1. pA:365 and :371 use n_a − len(LIB_ADDED), which would print 15 tests, not 14.
  - Literal "three lib classes" phrases become "two lib classes and migration 093".
  - Why: the 5.18.108 prose states 5.18.108's counts.
  - Evidence: pA:341-379; wip/derive-5.18.107/partA.py:326, :333; S108:935-955, :1452-1455, :1501-1503, :1622-1624.
- **The named files of the kept prose, regrouped.**
  - The named_b files (pA:332-334) are now in 5.18.108's kept list (kept_a): migrations 089–092, the event processor, NotificationService, the ladder, evo_webhook.php, the watchdog, cron/followup_send.php, the report's seven inputs, and seven of 5.18.107's nine lib classes (BurstMerge, NoAiAlert, NoAiGuard, NoAiList, QuotedAlert, QuotedFloor, TopicRule).
  - lib/QuoteTaxLine.php and tools/sales_followup.php leave the names.
  - kept_b's 14 to name: webhook.php, lib/Handover.php, prices.php, shop.php, web_chat.php, tools/ai_eval.php, lib/QuoteInPlay.php, and two of 5.18.108's three lib classes (lib/PaymentClaim.php, lib/QuoteYes.php).
  - Why: pA:338-340 would refuse, because named_b ⊄ kept_b.
  - Evidence: pA:329-340; measured: QuoteTaxLine and tools/sales_followup.php in C1's delta; the rest in 5.18.108's PREV_KEPT, or in its PIN as listed.
- **QC-RB1 (RD4).**
  - The words are the 17 added basenames: 093_price_hi_lead_ask, CustomerStanding, EX_existing, ExistingCustomer, FW_withhold, PH_price_hi, US_standing, VB_winback, ZB_boundary, fw_prompt, mutants_EX, mutants_FW, mutants_PH, mutants_US, mutants_VB, mutants_ZB, r109_revert.
  - Each is named by no B file (git grep -F per word, and all together: rc=1). None is part of another and all are distinct, so none is qualified.
  - The control is tests/fixtures/r109_revert.php. At C1 it holds 23 lines that name a word, every word among them; re-read at the pin. Its sha256 at C1 is 8500fa9af31ec7c3…, pinned through PIN_SHA256S as r108_revert.php's was (S108:1549).
  - `[ "${#QC_RB1_E[@]}" = "34" ]`, and the case arm and the bad text read 23.
  - pA:545 checks r109_revert.
  - The comment and ok line say "two lib classes, migration 093 and its tests" and "names a 5.18.109 test file". S108:15809 carries a literal "5.18.108 test file" and "three lib classes".
  - The start anchor becomes S108:15763 '# QC-RB1 — carried from 5.18.103, re-pointed to 5.18.108 (root docs/77 §QF.15.1): no file 771a3c1 tracks names what\n'. The end anchor, S108:15811, is carried.
  - The mustnots become 'tests/fixtures/r108_revert.php from Git, which names them' and 'r108_revert\nWORDS'.
  - Why: words, control, counts and prose are 5.18.108's (S108:15763-15810). 5.18.109 also changes tests/fixtures/r108_revert.php itself (it is in C1's from_pin list).
  - Evidence: pA:40, :508-591; S108:15763-15810; C1:dishnet-hybrid-sudan/tests/fixtures/r109_revert.php.
- **MigrationRunner's glob returns to QC-RB1's reach note (RD4).**
  - Revive 5.18.107's assert: B:lib/MigrationRunner.php holds `        $files = glob($this->migrationsDir . '/*.sql');` once (B line 180), and MigrationRunner is in the new kept list (measured).
  - Revive its prose, "093 is reached by 3767406's MigrationRunner glob".
  - RD4 says "QC_TEST_GLOBS regains"; 5.18.107 held it as a separate tuple, QC_MIG_GLOB. Either form asserts the same thing.
  - Why: 093 is an added file that the baseline reaches by glob, not by name.
  - Evidence: wip/derive-5.18.107/partA.py:50, :487-489, :510-511; B:dishnet-hybrid-sudan/lib/MigrationRunner.php:180; D81:454.
- **The constants' comments:**
  - CIH (S108:853): "5.18.97 through 5.18.109". tools/cash_in_hand.php is not in the delta.
  - MOVELIST (S108:1776): "kept by 5.18.100 through 5.18.109".
  - A22 (S108:1779-1780): "5.18.109 changes none of their files (public.php is 5.18.107's …)". None of A22's five files is in the delta.
  - The repair key (S108:1791): "5.18.109 changes nothing of it". `git diff 3767406 d8aa5ce | grep -c emergency_repair_key` gives 0.
  - V4 (S108:1793): "none is known in 5.18.98 through 5.18.108", because 5.18.108's V4 found no fatal (D07:17863). pA:607's must becomes a sub.
  - Why: each names the release.
  - Evidence: pA:594-610.
- **'after a rollback the 11 that 5.18.108 adds' (S108:13931)** becomes 17, for 5.18.109.
  - Evidence: pA:502.
- **The ctx keys partA hands on** ("base106" = the source's baseline, "n107" = the source's list sizes) now mean 771a3c1 and 5.18.108's lists.
  - Evidence: pA:280-283; partB.py:216, :271; partR.py:500-501; partH.py:95-96, :318 (qc_rb1_control asserted == r108_revert).

**Retires.**
- The "no migrations/ path" assert, and "5.18.108 adds no migration" in QC-RB1's comment and ok line.
  - Why: 093 is added (RD5).
  - Evidence: pA:218-220, :559, :583; S108:15772-15773, :15809.
- 5.18.108's LIB_ADDED (three classes), LEAVES (ten), N_*_107, N_ADDED_107_SRC, and LIB_107's "ConnectionQuote and QuoteInPlay" check.
  - Why: these are 5.18.108's facts.
  - Evidence: pA:24-37, :72-75, :274-278.
- The COPY_MARK move subs off cron/followup_send.php, and DF-2's A22 sub.
  - Why: their anchors are gone. The mustnots at pA:505-506 and :610 may stay as guards.
  - Evidence: pA:483-501, :601-604.

**Added for 5.18.109.**
- MIG_ADDED, with the one-migration assert (RD5). 093 at C1 has sha256 0f5f6675a481bd81… and md5 10e44115ee40fc28…. These are partMG's MIG109_* constants; partA asserts only that 093 is the one migrations/ path.
  - Why: A0 needs exactly one added migration (D81:455).
- NUM[12] = "twelve", and NUM[2] = "two" if the kept prose says "two of the three lib classes 5.18.108 added".
  - Why: NUM holds 6–11 only (pA:82). NUM[len(lib_kept)] = NUM[2] raises KeyError.
- RD2's assert: COPY_MARK is in the delta, changed and not added, and exists at B.
  - Why: RD2, D81:452.
- An assert that, of 5.18.108's three lib classes, exactly FeeProducts moves.
  - Why: the kept prose names PaymentClaim and QuoteYes as kept.
- HELD += webhook.php (in the new kept list, measured). Optionally also lib/QuoteInPlay.php, lib/PaymentClaim.php and lib/QuoteYes.php.
  - Why: RD17 (AC-CA2 compares identical files again) and RD18 (webhook.php rejoins the kept list) rely on webhook.php being unchanged. Holding it makes that true by construction (D81:467-468).

**Questions.**
- **The folder guard against partH's text.** S108:574 and :592 carry "/root/dnb-5.18.108". 5.18.108's partH wrote them (partH.py:479, :493), and no partA sub reaches them. So pA:475-477's guard, re-pointed and run inside partA, refuses before partH runs.
  - Options: move the guard to partZ's Z14, which already sweeps every /root/dnb-5.18.N literal over the result (partZ.py:368-370); exempt those two lines by exact text; or have partA re-point them, after which partH must anchor on the new text.
  - §R.6 does not say which.
- **The ctx key names.** Rename "base106"/"n107" in step with partB and partR, or keep the names with their new meaning?
- **HELD additions beyond RD4's removals**, such as webhook.php: RD4 names only the four files that leave HELD.
- **QC-RB1's 093 reach note.** B's MigrationRunner applies any migration file on disk that is not in its ledger (B:lib/MigrationRunner.php:180-203). 5.18.107's wording, "passed over once applied", is complete only where 093 was applied before the rollback. If a rollback (V1's automatic one included) comes before the copy's first boot, 3767406 applies 093 at its own first boot. Which wording does §R.6 want? It ties to partMG's R7/RB states.
- **"Its control … (sha256 pinned)" (RD4).** Is PIN_SHA256S's line enough, as for r108_revert.php (S108:1549), or does RD4 mean a separate sha check in QC-RB1?
- **BASELINE_COMMIT's comment, "every switch kept".** After a rollback, E, V and U's switches (owner-switched off first, RD19) and ai_plan_exclude_ids stay, unread by 5.18.108 (RD20). How should the comment say this?
- **EXPECTED_PLUGIN_COMMIT's comment and win-back.** Should it name the one behaviour that changes from the copy with no switch? With Part V off, today's win-back makes no uCRM request (D81:440-443, RD13).
- **Z23's short-id exception (partZ's).** It was made for 3767406 being all digits (partZ.py:53, :485; D77:2383). 3767406 is now carried by the source, and d8aa5ce has letters.

## derive108.py — the driver's identity sections (pin refusals, source identity), the report wrapper and the MEASURED gate

**What it did for 5.18.108.** It refused any pin that was not:
- a full 40-hex hash naming itself in RELEASE_REPO;
- one commit on 771a3c1 and not a merge;
- carrying manifest 5.18.108 over a 5.18.107 parent;
- 7 characters in A0's short form;
- free of any path outside the plugin.

These refusals are at derive108.py:66-89. It took the source as scripts/deploy-5.18.107.sh exactly as committed in abf0a25 (sha256 prefix 8b67f9030f679b06, :91-97) and ran the twelve parts (:102-107), then keepcheck108 (:134-135). It asserted:
- that scripts/sales-followup-report.sh is the committed one, pinned to 7835906, with its seven inputs identical at the pin and at 7835906;
- that none of the report's ten inputs is in the 771a3c1→pin delta, with the two changed follow-up files as the control (:137-164);
- that scripts/sales-followup.sh is the committed one (:167-169).

It ran bash -n on all three (:110-118, :165-170). It wrote the script only when every MEASURED value read "measured" (:172-182). DERIVE_PARTS was its development mode (:57-64, :128-132).

**Carried unchanged.**
- REPORT_PIN 7835906a0e4af49557f7c0eb994cb9129637ca00 (derive108.py:47; scripts/sales-followup-report.sh:40).
- The seven inputs are identical at 7835906 and C1. sha256 prefixes:
  - tools/sales_followup_report.php 691ef613ba20
  - lib/QuoteSendEvidence.php 852a12ceb55a
  - lib/PhoneNumber.php ee36e20115ae
  - lib/TenantProfile.php 6e37597c1e62
  - lib/PluginConfig.php 500d5643bec2
  - lib/ConfigVault.php bf7e1b1f1f5e
  - lib/ContactOptOut.php 77b9981d8eef
- All ten inputs exist at B and none is in C1's delta. This includes UtcClock, HumanTakeover and WaSendBudget; only tests/test_wa_send_budget.php changes.
- The report's own requires are the same at 7835906, B and C1 (tools/sales_followup_report.php:38-44, :824).
- The control holds: cron/followup_run.php and lib/FollowUpPolicy.php are both in C1's delta.
- Both wrappers are as committed: scripts/sales-followup-report.sh last changed in 2a41c9d, scripts/sales-followup.sh in befe95b. The comment "scripts/sales-followup.sh is 5.18.104's" stays true.
- The pin-refusal shape. Measured on C1:
  - d8aa5ce^ = 3767406, and the commit has one parent;
  - C1's manifest.json:8 says 5.18.109 and B's says 5.18.108;
  - the short form is d8aa5ce;
  - no root path.
- DERIVE_PARTS, bash -n, write_out, the MEASURED gate (RD16 keeps QD23's rule) and the twelve PARTS names. §R.6.1 says the driver and parts are "carried and re-pointed" (D81:419-420).

**Must change.**
- **The identity constants:**
  - BASE_FULL becomes 37674067984649cbadd906f8f27d03886e3ce207.
  - SRC_COMMIT becomes 309111b and SRC_SHA256 e0851a10aeb3714d.
  - The source is scripts/deploy-5.18.108.sh, and committed_out is scripts/deploy-5.18.109.sh.
  - The usage line names derive109.py.
  - The manifest strings become '"version": "5.18.109"' for the pin and '"version": "5.18.108"' for 3767406.
  - Every refusal text names 3767406, 5.18.108 and docs/81 §R.6.1, not 771a3c1, 5.18.107 and §QF.15.1. That includes the "QF-CK1..3 and N-QF13" root-file note at :88-89.
  - The imports become d109lib and keepcheck109.
  - Why: every identity constant names the previous release (D81:418-424).
  - Evidence: derive108.py:5-7, :42, :44-46, :55, :71-81, :86-97, :134; `git show 309111b:scripts/deploy-5.18.108.sh | sha256sum` = e0851a10aeb3714d332f39ecf548f37b7bd1b3c9ba5d1b06cf57de98f0704da2, 16,463 lines, the same as the working tree.
- **The header comment** (derive108.py:1-37). Each part's line names QD numbers and 5.18.108's facts: "kept 492", "10 from the kept list, 29 from the pinned", "no migration (092 carried)", "partMG 092 carried". It must name RD1–RD26 and 5.18.109's facts: kept 487; 19/38/15; migration 093's first apply revived in partMG (RD5); and "5.18.108's edits are not re-run".
  - Why: the header is the work list's summary.
  - Evidence: derive108.py:1-37.
- **The report wrapper block's comment and messages** (derive108.py:148-164).
  - "5.18.108 is the first release since 5.18.106 to change follow-up code" becomes "5.18.109 changes cron/followup_run.php and lib/FollowUpPolicy.php again". Both are in C1's delta, from 5.18.108's pinned list.
  - "does not exist at 771a3c1" becomes 3767406, and "5.18.108's delta" becomes 5.18.109's.
  - The control set can stay as it is: it holds on C1.
  - Why: the texts name 5.18.108's delta.
  - Evidence: derive108.py:148-164.

**Retires.**
- abf0a25 / 8b67f9030f679b06, the base 771a3c1, and the source path scripts/deploy-5.18.107.sh.
  - Why: they identify 5.18.107's script and 5.18.108's base.
  - Evidence: derive108.py:44-46, :91-97.

**Added for 5.18.109.**
- Nothing is required. The pin is already a parameter (derive108.py:8), so a re-cut re-runs the derivation as RD26 and §R.5 say. A different cut is refused by partA's count asserts, as 5.18.108's cut 2 was (D77:2366).

**Questions.**
- **Should the wrapper check reach one level further?** The report's inputs require these files at C1: includes' api_crm_misc.php and api_whatsapp.php, JsonStore, SqliteStore, StoreInterface, SecureFile, EvolutionApiService, PluginLog, QuoteDailyList, ReminderDay, StaffJobsGate, VoiceAckLimits and timezone.php. None is in C1's delta (measured). 5.18.108 checked only the direct ten.
- **§R.6.1's "derived twice, byte for byte".** It stays a manual comparison of the printed result sha256 (derive108.py:183-184), as for 5.18.108.

## d108lib.py — the asserted-edit helpers (as d109lib.py)

**What it did for 5.18.108.** It provides Doc and its asserted edits (sub, subs, between, line, lines_between, insert_after, insert_before, must, mustnot), the slots (fill, close), the Git readers (git, sha_at, md5_at, delta) and folder_check (DS3-fix1). It is a copy of d107lib with only the header changed (`diff d107lib.py d108lib.py`: lines 1-3 only).

**Carried unchanged.**
- Every function, byte for byte (d108lib.py:8-569).
- delta() refuses any status but A or M (d108lib.py:165-174). Git's `diff --name-status --no-renames 3767406 d8aa5ce -- dishnet-hybrid-sudan` gives 17 A and 72 M, nothing else.

**Must change.**
- **The header becomes d109lib's:** "5.18.109's deploy script, derived from 5.18.108's; root docs/81 §R.6.1. A copy of wip/derive-5.18.108/d108lib.py, itself a copy of d107lib, d106lib, d105lib and d104lib, unchanged but for this header."
  - Why: §R.6.1 names it d109lib.py.
  - Evidence: d108lib.py:1-5; D81:419-420.

**Retires.** Nothing.

**Added for 5.18.109.** Nothing.

**Questions.** None.

## partB — the carried checks re-asserted from Git: migrations (089–092 carried, 093 added), master, the event processor's line and its probes, QF_HOOKS, the text pins in files 5.18.109 changes and the grep sweep, T1/T4 and MEASURED, Q-G1/Q-CA1

**What it did for 5.18.108.** It read MEASURED (UG_PIN_SIGNATURE, EP_NOAI_PIN_UG, EP_NOAI_DONE, T1 548, T4 20) as measured on MEASURED_ON = 3767406. Those values stood only while 3767406's runtime tree (tests/ aside, T1, T4 and tests/fixtures/ counted in) equalled the pin's (partB.py:63-77, :221-239).

- **B1.** It asserted MIG104_SUMS (089–091) and MIG107_SUMS (092) by sha256 and md5 at 771a3c1 and at the pin, each in the kept list, plus MIG107_N/LAST/LAST_PATH/SHA, MIG88 and MIG87 (:241-270). It rewrote A0's lists comment with 5.18.108's counts (:272-282). It checked KEPT_NAMED and CHANGED_NAMED (:283-288), then rewrote A0's ok line to say "no migration" and to name what 5.18.108 keeps and changes (:289-294).
- **B2.** It asserted that master is one file at bf29cbd, 771a3c1 and the pin (b59e7ce5…), and that the lock test, main.php and the auto-pull test are each one file in both commits. It added 5.18.108 to master's three comments (:296-322).
- **B3.** It asserted that both event-processor files are kept and that 771a3c1 and the pin carry one `$_epWorkerOwned` line. It checked A6's text counts and the probes' lib lists. The processor's static require closure met the delta in exactly AlertService and FollowUpPolicy; B2's and P90's closures met none of it.
  - It retired EP_BASE_LIST (RB greps EP_PIN_LIST) and rewrote the EP, no-AI and RB comments.
  - A6's live no-AI expectation became `$EP_NOAI_PIN_UG|$EP_NOAI_DONE`, and so did RB's probe line.
  - It asserted the nine ep_run calls, EP_DEFAULT, the eight `wa.no_ai_alert:3)"` and VN_EP_LINE as text (:324-428).
- **B4.** It re-read QF_HOOKS at the pin (:430-438).
- **B5.** It checked the bank block, OF_NAV_SHA, N_IR/N_SW/N_PR = 4/3/2 and the TN text at both commits.
  - It re-pointed R6's two 5.18.89 hand-over greps to the pin's keyed lines, and kept RB on 771a3c1's AlertService signature.
  - The grep sweep: ≥40 literal greps on delta files, and the moved set exactly AlertService ×2 + Handover (:440-512).
- **B6.** T1, T4 and T1's reads are outside the delta; the delta has 0 tabs and 3 added libs. It rewrote the T1/T4 signatures, if moved, and their comments, and the tests-not-run comment (:514-563).
- **B7.** It checked the files named kept; Q-G1's ok line; the Q-CA1 comment; CA1_CAT_PIN with the counting PHP; the Q-CA1 ok line (:565-607).
- **Then** a mustnot list of 5.18.107 wordings (:608-613).

**Carried unchanged.**
- **The mechanism and the readers.** const(), one(), lines_of(), hooks_count(), bk_block(), of_block(), require_closure(), bash_literal(), GREP_RX and grep_sweep() (partB.py:80-211). Also the MEASURED "same runtime tree" rule (:221-239) and the driver's refusal to write the committed script while any value reads "expected" (derive108.py:150-160).
- **B1, the carried migrations.**
  - 089–092, 088 and 087 are the same files at 771a3c1, 3767406 and d8aa5ce by sha256 and md5, as read off Git: 089 fff353b4…/2f3719d1…, 090 79cda027…/52438c2e…, 091 5b7ab145…/9cb3b538…, 092 eb90f11e…/c51beb50…, 088 a72fd46e…/42036d6d…, 087 3feda1b4….
  - 089–092 and 088 are in 5.18.109's kept list (computed: (492 ∪ 52) − delta).
  - MIG104_SUMS, MIG104_N=3, MIG104_LAST, MIG107_SUMS, MIG107_N=1, MIG107_LAST and the MIG107_LAST_PATH/MIG107_SHA line (deploy-5.18.108.sh:895-917) hold as Git has them. The loop at partB.py:247-263 carries.
- **B2.** cron/master.php is b59e7ce5… at 771a3c1, 3767406 and d8aa5ce, and kept. tests/test_master_lock_release.php (6fe15211…), main.php (7be2a3ad…) and tests/test_main_auto_pull_retired.php (281cbfc5…) are each one file at all three commits. The cut map agrees: "Unchanged in 5.18.109: MASTER_PIN/BASE_SHA256…" (wip/build-5.18.109/cut-map-deploy.json pins[7]). Note that tests/test_master_104.php does change (it was in 5.18.108's kept list), but it is not LOCK_TEST.
- **B3.**
  - cron/event_processor.php (2fa27199…) and lib/NotificationService.php (812e4278…) are identical at 771a3c1, 3767406 and d8aa5ce and kept. EP_LINE is line 64 at both commits.
  - A6's text counts carry because the processor is unchanged. The three lib-list literals occur once each (deploy-5.18.108.sh:2173, :2207, :2242).
  - EP closure ∩ 109-delta = [lib/AlertService.php, lib/FollowUpPolicy.php] at 3767406, as partB.py:347 requires.
  - B2's closure (21 files) and P90's (18) meet nothing of 5.18.109's delta at 3767406 or d8aa5ce, and hold no by-name require at either. B2_SIGNATURE and P90_SIGNATURE carry by identity.
  - The source already satisfies, as text: EP_DEFAULT ×1, the nine ep_run calls on five lines (each line ×1), `wa.no_ai_alert:3)"` ×8, EP_PIN_LIST ×7, `"$EP_BASE_LIST"` ×0, no `EP_BASE_LIST=`, VN_EP_LINE ×1 (:9686).
- **B4.** All ten QF_HOOKS entries read the same at d8aa5ce as at 3767406 (deploy-5.18.108.sh:7493): recordNotify 3/1/1/1, recordAlert 1 and 1 in sendTo, recordDirect 1/1, WaSeenMarks 2/1. lib/AlertService.php is still in the delta, so partB.py:437-438 holds. Part E's new existingCustomer() sends through notify/notifyTo → sendTo (d8aa5ce lib/AlertService.php:69, :83, :192, :214), so it is recorded by the existing hook.
- **B5.**
  - includes/navigation.php, includes/api/api_whatsapp.php, lib/EvolutionApiService.php, lib/SalesNumbersAdmin.php and tabs/engage/wa_ai_setup.php are outside the delta. The bank block (9 lines, BK_NAV_BLOCK_SHA256), OF_NAV_SHA and N_IR/N_SW/N_PR = 4/3/2 read so at both commits.
  - N_SW stays 3 although tools/set_config.php changes (the three bool switches are untouched), so RB's N_SW (deploy-5.18.108.sh:15559) holds too.
  - The TN text is `tech=1 decl=1 sales=1 kind=1 role=1 page=1 old=0` at both. OL/HC/FH_KEY carry.
- **R6's two re-pointed hand-over greps** (deploy-5.18.108.sh:14903, :14904) hold at 3767406 and at d8aa5ce: lib/Handover.php:47 and lib/AlertService.php:96 are the same at both, and Handover.php is the same blob 0f3d195b… at both.
- **B6.**
  - T1 (tests/test_cash_in_hand_p3b.php), T4 (tests/test_d1_bank_balance_readers.php), CashbookService, ConfigVault, TenantProfile, SqliteStore and StoreInterface are outside the delta and one file at both commits. The four read files are kept; StoreInterface is not.
  - The signature-form checks (:525-531) and the conditional signature rewrites (:532-535) carry.
- **B7.**
  - includes/post/post_cashbook.php, cron_quote_wa.php, lib/UcrmQuoteLinks.php, lib/UcrmQuoteLines.php, lib/UcrmCatalogue.php, SNA_LIB and SNA_PAGE are kept.
  - assets/shop/catalogue.json and lib/PublicPriceFeed.php are both changed by 5.18.109, so :570 holds.
  - CA1_CAT's counting PHP (deploy-5.18.108.sh:14556) carries as is.

**Must change.**
- **Every edit anchor in partB is 5.18.107's text and is gone.** Re-anchor each on the 5.18.108 text that 5.18.108's own partB created (its edits are not re-run). The anchors and where they sit in deploy-5.18.108.sh:
  - A0's lists comment, :12318-12323 ("52 files … 11 … 492 files of 5.18.107 … (41) … 5.18.107's release commit (771a3c1)").
  - A0's ok line, both clauses, :12372 ("— and no migration: 5.18.107's ${MIG107_LAST} …"; "the quoting files $EXPECTED_VERSION keeps — QuoteOrganization, TenantProfile and QuoteTaxLine among them — … webhook.php, PublicPriceFeed, AlertService, Handover, the follow-up run and its policy, which $EXPECTED_VERSION changes, are not among them (root docs/77 §QF.15) …").
  - Master's three comments, :1695, :13385-13386, :15525-15526 ("5.18.105, 5.18.106, 5.18.107 and 5.18.108").
  - The event-processor comment, :1565-1572 (start "# 5.18.105 and 5.18.106 kept cron/event_processor.php … 5.18.107 changed", end "# rollback.").
  - :1575 ("kept by 5.18.105 through 5.18.108: on Uganda").
  - EP_PIN_LIST's line, :1579 ("# the line 771a3c1 and the pin both carry (from Git): …").
  - The no-AI probe comment, :1580-1583 (start "# 5.18.107 (root docs/76 §T.2), kept by 5.18.108: one probe run…", end "# R13 and RB.").
  - A6's comment, :13226-13227 ("kept by 5.18.108 … the live code (771a3c1)").
  - RB's EP grep comment, :15562 ("# 5.18.108 (root docs/77 §QF.15): the rollback leaves 771a3c1's list, which the pin carries too").
  - RB's comment, :15641-15645 ("lib/NotificationService.php, 771a3c1's — the pin's, which 5.18.108 keeps — …").
  - The tests-not-run comment, :1627 and :1643-1645 ("kept by 5.18.97 through 5.18.108"; "… and 5.18.108's (tests/quote_followup/QB_build.php … r108_revert.php) too — they build … own.").
  - The T1 comment, :1649-1654 (start "# Until it is pinned here … 5.18.108 changes neither T1 nor", end "# a fact of Git — and A22-T1 refuses, before anything changes, wherever this server's run does not.").
  - The T4 comment, :1657-1659 ("5.18.108 changes no tab page and adds 3 lib\n# classes, which T4 scans: … (root docs/77 §QF.15.3 QD23;\n# wip/derive-5.18.108/measure108.sh).").
  - Q-G1's ok line, :12591 ("QuoteOrganization, TenantProfile and QuoteTaxLine among them").
  - The Q-CA1 comment, :14524-14535 (start "# Q-CA1 — 5.18.99 (SPEC-quote-company §6), carried: …", end "# 5.18.108's two fees are shown installed. 5.18.98's CA1 is this check, carried."; no line starts "# carried.", so 5.18.108's end prefix would raise BLOCK END).
  - CA1_CAT_PIN's line, :14555.
  - The Q-CA1 ok line, :14559 ("(QuoteOrganization, TenantProfile, QuoteTaxLine)"; "($CA1_CAT: its fee items installed)").
  - Why: each doc.sub, subs or lines_between in partB.py:272-282, :289-294, :310-321, :368-398, :408-424, :493-498, :536-562, :572-607 anchors on deploy-5.18.107.sh text. d108lib's Doc raises on a missing anchor (d108lib.py:64-76).
  - Evidence: the line numbers above, read in deploy-5.18.108.sh (309111b, sha256 e0851a10aeb3714d…, 16,463 lines); docs/81 §R.6.1 (docs/81…:427 "5.18.108's edits are not re-run").
- **Identity re-points.**
  - B2's `one(…, (base106, base, pin), master)` becomes (771a3c1, 3767406, pin): ctx must supply 5.18.107's commit where 5.18.108's partA supplied base106.
  - The A0 lists comment's source counts become ctx's 5.18.108 counts (492 kept, 52 pinned, 41 changed, 11 added — deploy-5.18.108.sh:1451, :1500, :1559, :1625), replacing ctx["n107"].
  - The new counts are 5.18.109's, read off Git at the pin by partA. Cut 1's expectations are 89 pinned, 17 added, 72 changed. Kept is 487, computed by this reader as (492−19)+(52−38): 19 of the 72 changed come from 5.18.108's kept list, 38 from its pinned list, 15 from neither.
  - The A0 comment names "5.18.108's release commit (3767406)".
  - Why: RD1 makes 3767406 the baseline, and RD4 says the lists are read off Git.
  - Evidence: partB.py:216, :271-282, :298; deploy-5.18.108.sh:12318-12323; docs/81…:389-391 (cut 1: 89 files, 72 changed, 17 added), :451 (RD1), :454 (RD4); git diff --name-status 3767406 d8aa5ce.
- **KEPT_NAMED and CHANGED_NAMED, and A0's ok line built on them.**
  - KEPT_NAMED drops lib/QuoteTaxLine.php and tools/sales_followup.php, both M in 3767406→d8aa5ce.
  - CHANGED_NAMED drops webhook.php and lib/Handover.php, both unchanged: webhook.php blob 7af07030… and Handover.php 0f3d195b… at both commits.
  - With 5.18.108's lists the loops raise at partB.py:284-288.
  - The A0 ok line (:12372) then reads: "QuoteOrganization, TenantProfile and QuoteInPlay among them" (QuoteTaxLine is changed; QuoteInPlay is kept); "… evo_webhook.php and the watchdog, the ladder" (the switch tool, tools/sales_followup.php, changes); webhook.php named again among 5.18.105's masked log lines that are kept; "QuoteTaxLine, the switch tool, PublicPriceFeed, AlertService, the follow-up run and its policy, which $EXPECTED_VERSION changes, are not among them (root docs/81 §R.6)".
  - "webhook.php's sign-off line still 5.18.101's (the QS checks…)" now rests on a kept sha256 again.
  - Why: RD4 says HELD loses QuoteTaxLine and tools/sales_followup.php. RD18 says webhook.php rejoins the kept list.
  - Evidence: partB.py:38-44, :283-294; deploy-5.18.108.sh:12372; docs/81…:454 (RD4), :468 (RD18).
- **A0's migration clause.** "— and no migration: 5.18.107's ${MIG107_LAST} and 5.18.104's $MIG104_N, 089–091, … (sha256 and md5, MIG107_SUMS and MIG104_SUMS);" becomes "one migration added, ${MIG109_LAST} (MIG109_SUMS: its sha256 and md5, added and never modified, its _schema_checks statement 089's byte for byte), with 5.18.107's ${MIG107_LAST} and 5.18.104's $MIG104_N, 089–091, the reviewed files at the pin as at $BASELINE_COMMIT (sha256 and md5, MIG107_SUMS and MIG104_SUMS);". That is 5.18.107's wording (wip/derive-5.18.107/partB.py:180) revived, with MIG109 named as partMG names it.
  - Before writing it, partB asserts that the migrations/ delta is exactly one A line, 093_price_hi_lead_ask.sql, and no M line. Measured: migrations/ at d8aa5ce ends at 093, and the 3767406→d8aa5ce delta under migrations/ is that one A.
  - Why: RD5 requires A0 to accept exactly one added migration; "no migration" would be false.
  - Evidence: partB.py:289-291; deploy-5.18.108.sh:12290-12312 (partMG's N_MIG block, which refuses any migration), :12372; docs/81…:455 (RD5).
- **R6/RB's AlertService signature: RB must read 3767406's line.** RB's `grep -qF 'public function handover(… ?LineOwner $owner = null): array' "$DEST/lib/AlertService.php" … || RB_REF="$RB_REF batch2:handover"` reads 771a3c1's signature. After a rollback to 3767406 the signature carries `, string $key = ''` (3767406 lib/AlertService.php:96), so as written every 5.18.109 rollback records RB_REF batch2:handover.
  - It becomes R6's double-quoted form of the keyed signature (deploy-5.18.108.sh:14904's needle). Its `doc.must(sig_old … RB_REF=, 1)` (partB.py:499) becomes a must on sig_new with RB_REF.
  - The 5.18.108 assertion block (partB.py:488-492: Handover in changed; old line 1 at base, 0 at pin) raises on 5.18.109. Lib/Handover.php is not changed, and the old signature reads 0 at 3767406. Replace it with: both keyed lines read 1 at 3767406 and at the pin, and the old forms 0 at both.
  - Why: §R.6 RD21 says RB is "carried", but this one RB line cannot carry. That is a difference from RD21's wording, flagged.
  - Evidence: deploy-5.18.108.sh:15554; partB.py:484-499; 3767406 and d8aa5ce lib/AlertService.php:96 (identical line), lib/Handover.php:47; the grep sweep run by this reader with 5.18.109's delta reports line 15554, AlertService, judged at base, 0 at 3767406 and 0 at d8aa5ce, not holding.
- **The grep sweep's expectations.**
  - With 5.18.109's delta the sweep reads 39 literal greps, not ≥ 40: AiReplyWorker 17, set_config 11, DishNetAiBrain 4, AlertService 3, BrainContext 2, followup_run 2. They split into 28 judged at the pin, 10 at the base and 1 at either. So partB.py:509's floor raises.
  - After the RB re-point, the moved set is three greps, each "present", base 1 → pin 2, judged at the pin:
    - :14901 (AiReplyWorker lineOwner);
    - :14905 (AlertService `$raw  = $this->config['wa_handover_copy_central'] ?? null;`);
    - :14935 (AiReplyWorker `policyRefused($send)`).

    It is no longer AlertService ×2 + Handover.
  - The floor and the moved-set assert must be re-based on what the derivation reads off its own run on the pin (39 and these three, measured here on 309111b's text with cut 1's delta), never typed from this map.
  - Why: lib/Handover.php leaves the delta, and Part E duplicates three R6 needles.
  - Evidence: partB.py:500-512; deploy-5.18.108.sh:14901, :14905, :14935, :15554; d8aa5ce lib/AlertService.php:129, :176; workers/AiReplyWorker.php:286, :2912, :376, :3010.
- **B6's tab and lib counts.** `len(tabs) != 0 or len(libs_added) != 3` becomes 1 and 2. 5.18.109 changes tabs/help/training.php and adds lib/ExistingCustomer.php and lib/CustomerStanding.php, as read off Git by the derivation.
  - The T4 comment becomes "5.18.109 changes one tab page and adds 2 lib classes, which T4 scans: … measured on the release commit (root docs/81 §R.6; wip/derive-5.18.109/measure109.sh)".
  - Why: as written, :523 raises.
  - Evidence: partB.py:521-524, :545-549; deploy-5.18.108.sh:1656-1659; git diff --name-status 3767406 d8aa5ce (M tabs/help/training.php; A lib/CustomerStanding.php, A lib/ExistingCustomer.php).
- **The T1 comment.** "5.18.108 changes neither T1 nor … so 089–092 apply on them, as since 5.18.107. The count (548) is measured … (root docs/77 §QF.15.3 QD23; wip/derive-5.18.108/measure108.sh, 771a3c1 its control) and by 5.18.108's two release-suite runs" becomes 5.18.109's:
  - "5.18.109 changes neither T1 nor any file T1 reads";
  - "T1's books are made by SqliteStore::create, so 089–093 apply on them, 093 since 5.18.109";
  - "the count measured on the release commit (measure109.sh, 3767406 its control) and by 5.18.109's two release-suite runs (§R.5)".
  - Why: 093 is added and applies through SqliteStore on T1's books, so the count is no longer the same release's fact.
  - Evidence: partB.py:554-563; deploy-5.18.108.sh:1648-1655; docs/81…:361-392 (§R.5's two suite passes).
- **The tests-not-run comment** gains 5.18.109's 14 added tests: tests/quote_followup/EX_existing.php, FW_withhold.php, PH_price_hi.php, US_standing.php, VB_winback.php and ZB_boundary.php; mutants_EX, mutants_FW, mutants_PH, mutants_US, mutants_VB and mutants_ZB; tests/fixtures/fw_prompt.php and r109_revert.php. It also reads "kept by 5.18.97 through 5.18.109".
  - Why: partB.py:551-553 refuses an added test basename that is not in the text. It is a weak check, because a basename such as r109_revert.php will also appear in QC-RB1's text (partA's), so it can pass on another part's mention.
  - Evidence: deploy-5.18.108.sh:1627, :1643-1645; git diff --name-status 3767406 d8aa5ce (14 A under tests/).
- **MEASURED and its provenance.**
  - MEASURED_ON becomes the 5.18.109 release commit. On cut 1 that is d8aa5ce9e64b6d1de3d2ee340587b5efd8b61c38; on any re-cut, the new pin (RD26).
  - _PROV names measure109.sh on that commit, the PHP version it prints, the date, and "its control, 3767406, gave the values 5.18.108 measured on it on 14 Dec".
  - The five values are re-measured, not carried by identity. The processor's closure meets 5.18.109's delta (AlertService, FollowUpPolicy), and at the pin it reaches lib/QuoteInPlay.php statically (d8aa5ce lib/AlertService.php:181). FollowUpPolicy also loads DishNetAiBrain, QuoteTaxLine, KitTaxNote and ConnectionQuote by name (d8aa5ce lib/FollowUpPolicy.php:63-64, :105-106), all four changed. 093 now applies on every throwaway store the probe and T1 make.
  - partB.py:363-366's "a change needs its own design note" refusal carries.
  - Why: the derivation writes the committed script only when every value reads "measured" on the release commit.
  - Evidence: partB.py:63-77, :221-239; derive108.py:150-160; docs/77…:2386-2389 (3767406's values re-measured, 14 Dec); wip/build-5.18.109/cut-map-deploy.json:72 (pins[7]: "Re-measured on the cut by measure109.sh: T1_SIGNATURE …, T4, UG_PIN_SIGNATURE, EP_NOAI_PIN_UG and EP_NOAI_DONE").
- **The event-processor comments and A6/RB's words.** These are the ones created at :1565-1572, :1575, :1579, :1580-1583, :13226-13227, :15562 and :15641-15645.
  - Live is now 3767406, running 5.18.107's processor (unchanged by 5.18.108 and 5.18.109). The pin and the rollback (3767406) carry the same line.
  - The files the processor loads include AlertService and FollowUpPolicy, which 5.18.109 changes again, so the values are measured (measure109.sh, 3767406 its control).
  - A6's and RB's tests themselves (:13246, :15647: `$EP_NOAI_PIN_UG|$EP_NOAI_DONE`) stay as text, provided measure109 reads the same values.
  - Why: "771a3c1" in each is now a release behind. RD1 sets the baseline at 3767406.
  - Evidence: deploy-5.18.108.sh lines as listed; partB.py:368-424; docs/81…:451 (RD1), :445 ("The rollback goes to 3767406").
- **B7 (Q-G1/Q-CA1).**
  - The kept-file loop at partB.py:566-569 drops lib/QuoteTaxLine.php (changed). It may name QuoteInPlay, QuoteYes or PaymentClaim, all kept in 5.18.109.
  - Q-G1's ok line (:12591) and Q-CA1's ok line (:14559) lose QuoteTaxLine.
  - The Q-CA1 comment reads "for each of its 89 …, the 17 it adds among them (two lib classes, migration 093 and its tests) and the 72 it changes; the 487 5.18.108 files …". All four counts are read off Git by the derivation.
  - The quoting files 5.18.109 keeps exclude QuoteTaxLine, and "are still 5.18.108's by theirs".
  - The catalogue sentence says Support Charges is withheld (docs/80 §FW.3.3), not "5.18.108's two fees".
  - CA1_CAT_PIN becomes the pin's counts read off Git: `array:3 items:24 fees:1 kits-with-fees:2` at d8aa5ce, against 3767406's `array:3 items:24 fees:2 kits-with-fees:2`. That is 3767406's value in the comment, citing docs/80 §FW.3.3.
  - The assert at :582 (`endswith(" fees:2 kits-with-fees:2")`) becomes `want_cat != base_cat` with the pin's fee count 1. The Q-CA1 ok line's "(… its fee items installed)" becomes "(…: the Regulatory Fee its one fee item, Support Charges withheld)".
  - Why: d8aa5ce assets/shop/catalogue.json:305 gives support-charges `"kind": "withheld"`, and both kits carry only regulatory-fee. As written, :582 raises.
  - Evidence: partB.py:565-607; deploy-5.18.108.sh:12591, :14524-14535, :14555-14559; d8aa5ce assets/shop/catalogue.json:294-305 vs 3767406:296-307; docs/80…:191 (§FW.3.3).
- **The master comments** add 5.18.109 at :1695, :13385, :15526, and `doc.must(MASTER_PIN_SHA256=… 5.18.108 and 5.18.109 keep byte for byte:, 1)` follows.
  - Why: the chain moves one release on.
  - Evidence: partB.py:310-322; deploy-5.18.108.sh:1695, :13385-13386, :15525-15526.
- **partB's header (:1-29) and the mustnot list (:608-613)** are re-pointed to 5.18.108-only wordings in partB's places:
  - "which 5.18.105, 5.18.106, 5.18.107 and 5.18.108 keep byte for byte:";
  - "kept by 5.18.97 through 5.18.108";
  - "kept by 5.18.105 through 5.18.108: on Uganda";
  - "5.18.108 changes no tab page";
  - "5.18.108 changes neither T1";
  - "QuoteOrganization, TenantProfile and QuoteTaxLine";
  - "QuoteOrganization, TenantProfile, QuoteTaxLine";
  - "— and no migration: 5.18.107's";
  - "the live code (771a3c1)";
  - "the line 771a3c1 and the pin both carry";
  - "the rollback leaves 771a3c1's list";
  - "5.18.108's two fees are shown installed";
  - "(three lib classes and its tests)";
  - "measure108.sh, 771a3c1 its control".

  Keep each phrase precise: "kept by 5.18.108" alone also occurs in partR's text (deploy-5.18.108.sh:9194). The 5.18.107-phrase guards still pass and may stay.
  - Why: no 5.18.108-only wording may survive where partB writes.
  - Evidence: partB.py:608-613; deploy-5.18.108.sh lines above.

**Retires.**
- **The 5.18.108 hand-over move as an assertion.** "lib/Handover.php is changed; its old call at the base, its keyed call at the pin" (partB.py:488-492) and RB reading 771a3c1's signature (:499) both go.
  - Why: Handover is unchanged by 5.18.109, and 3767406 already carries both keyed lines.
  - Evidence: Handover.php blob 0f3d195b… at 3767406 and d8aa5ce; AlertService.php:96 identical.
- **The sweep's expected moved set** (AlertService ×2 + Handover) and its floor of 40 (partB.py:509).
  - Why: 5.18.109's delta gives 39 greps, and a different moved set of three.
- **MEASURED_ON = 3767406 and its _PROV** (partB.py:66-69), and the catalogue's "fees:2" expectation (:582).
  - Why: 5.18.108's facts.
- **5.18.108's spent edits.** EP_BASE_LIST's retirement, A6/RB's switch to `$EP_NOAI_PIN_UG`, R6's re-pointed greps, CA1_CAT's counting PHP and the Q-CA1 decode are in the source now. Assert them as text (EP_PIN_LIST ×7, no `EP_BASE_LIST=`, deploy-5.18.108.sh:13246, :14903-14904, :15647, :14556-14557); do not re-edit them.
  - Why: their anchors are 5.18.107's text.
- **B6's "0 tabs and 3 added libs".**
  - Why: 5.18.109's are 1 and 2.

**Added for 5.18.109.**
- **B1: 093 is partMG's, as 092 was in 5.18.107** (wip/derive-5.18.107/partB.py:6). partB asserts only that the migrations/ delta is exactly A 093 and no M, and writes A0's revived clause.
  - Read off Git at d8aa5ce: 093's sha256 is 0f5f6675a481bd81…, its md5 10e44115ee40fc28…. These are the derivation's to read; MIG109_SUMS is partMG's (RD5).
- **B3: the require closure is read at both commits, not only the base.**
  - At d8aa5ce it is 60 files against 59, the pin adding lib/QuoteInPlay.php through AlertService.php:181.
  - Record that closure ∩ delta = {AlertService, FollowUpPolicy} at both, and that every extra file at the pin is kept.
  - Record also the by-name loop the reader cannot see: FollowUpPolicy.php:50-51 at 3767406, :63-64 and :105-106 at d8aa5ce.
- **B5: R6's Handover and AlertService lines asserted as text** at 3767406 and the pin (1 and 1), since Handover is no longer swept. Also RB's re-pointed signature line, with a sweep row that now holds at the base.
- **B5: a report of the three doubled R6 needles.** The `$raw` line ×2 in AlertService, lineOwner ×2 and policyRefused ×2 in AiReplyWorker. In each case Part E's copy satisfies R6's `grep -q` even without 5.18.89's own line.
- **B7, optional:** CA1_CAT also counts `kind === "withheld"` (0 at 3767406, 1 at d8aa5ce), so Support Charges is shown withheld rather than inferred from fees 2→1. kits-with-fees reads 2 in both.

**Questions.**
- **R6's doubled needles** (d8aa5ce AlertService.php:129/:176; AiReplyWorker.php:286/:2912 and :376/:3010). Should R6 pin the count (`grep -c` = 2 at the pin, 1 after a rollback), or scope each needle to its method as QF-G3's reader does? §R.6 does not say. 5.18.108's MAP left the `$raw` variant open too.
- **A sweep over the finished script.** partB sweeps only the text as it stands when partB runs. partMG's revived 093 machinery, FW-CA1, O15-CA1 and the E/V/U checks (RD5, RD15) are added later, by other parts, and any literal `grep … "$DEST/<delta file>"` they write is never swept. Should partZ re-run partB's grep_sweep over the result?
- **MEASURED's rule.** §R.6 names a measured rule only for PERSONA (RD16). Does QD23's rule carry silently to T1, T4, UG_PIN_SIGNATURE and EP_NOAI_*, as the cut map says (cut-map-deploy.json pins[7])? The values are measured on the sandbox's PHP 8.3 CLI while production runs 8.1.34 (docs/07-change-control.md:2033); that question is carried from 5.18.108.
- **The closure reader's blind spot.** Should require_closure learn FollowUpPolicy's literal-list loop? The verdict ("measure") does not change; it would only make the "files it loads" comment complete.
- **The A0 ok line's choice of names.** Which changed files to name (QuoteTaxLine, the switch tool, PublicPriceFeed, AlertService, FollowUpPolicy, the follow-up run; possibly WinBack and set_config), and which kept quoting class replaces QuoteTaxLine among the named? Every name must be asserted against the lists.
- **Ordering with partMG.** partB writes `${MIG109_LAST}` into A0's ok line before partMG defines MIG109_* (partB runs first). That is acceptable as text, as in 5.18.107, but partZ or keepcheck should assert that the variable is defined in the result.

## measure108.sh — the measured values (T1, T4, UG_PIN_SIGNATURE, EP_NOAI_PIN_UG, EP_NOAI_DONE) on the release commit, with a positive control

**What it did for 5.18.108.** It exported 771a3c1, the pin and f4b4c96 with `git archive` into a 0700 folder of its own (measure108.sh:13-17). It took EP_PHP from scripts/deploy-5.18.107.sh (:12, :18-20), and ran, with the machine's PHP CLI:
- the probe as Uganda and as South Sudan, and again with `wa.no_ai_alert:3`;
- T1 as t1_run runs it;
- T4 `--no-mutants` against f4b4c96.

Every data folder, vault and TMPDIR was a throwaway (:21-23). It required 771a3c1 to give the values measured on it on 27 Nov, or it reported nothing for the pin (:24-31), and printed the pin's values and the PHP version (:29, :32). It was re-run on 3767406 on 14 Dec and gave the same values (docs/77…:2386-2389).

**Carried unchanged.**
- The shape: refuse an existing OUT, mkdir 0700, `git archive` of three commits, the awk extraction of EP_PHP with its ">20 lines" refusal, the ep/t1/t4 functions byte for byte, read_all's six readings, rm -rf at the end (:13-33).
  - The functions match deploy-5.18.108.sh's ep_run (:2191-2198), t1_run (:12000-12006) and t4_run (:12017-12023): the same environment variables and the same result greps.
- T94=f4b4c96, T4's 5.18.94 baseline tree (:11; deploy-5.18.108.sh:1647, :1660).
- The control string's values (:24-26). 3767406 measured exactly 771a3c1's values (docs/77…:2387-2389; partB.py:70-77), so `want_ctl` is byte for byte the same for the 5.18.109 control.

**Must change.**
- **BASE, and the control's words.** BASE becomes 37674067984649cbadd906f8f27d03886e3ce207. The messages become "CONTROL FAILED on 3767406" and "control 3767406: as measured on 14 Dec" (:30-31). The header comment becomes "3767406 (5.18.108) is the positive control: … the values measured on it on 14 Dec (and on cut 1 ba8f787, 11 Dec)" (:6-7).
  - Why: the live release and the rollback are 3767406 (RD1), and its values are the reference.
  - Evidence: measure108.sh:6-7, :11, :26-31; docs/77…:2386-2389; docs/81…:451.
- **SRC becomes scripts/deploy-5.18.108.sh**, preferably read from Git at 309111b, or with its sha256 e0851a10aeb3714d… asserted, rather than from the working tree. Its EP_PHP (:2157, 31 lines, sha256 95719585a9f16517…) is byte for byte deploy-5.18.107.sh's (:2099), so the extraction and the >20-line refusal carry.
  - Why: the measured probe must be the source script's own (§R.6.1: derived from 309111b exactly as committed).
  - Evidence: measure108.sh:12, :18-19; docs/81…:416-420.
- **Name, usage and header.** measure109.sh in wip/derive-5.18.109/, "partB's MEASURED values for scripts/deploy-5.18.109.sh … (root docs/81 §R.6; QD23's rule as in 5.18.108)" (:2-8).
  - Why: one name per release.
  - Evidence: measure108.sh:1-8.

**Retires.**
- 771a3c1 as control and its 27 Nov provenance (:6-7, :11, :30-31).
  - Why: a release behind.

**Added for 5.18.109.**
- **It runs on cut 1 (d8aa5ce) and again on any re-cut** (RD26; the pin is a parameter). A re-cut that changes tests/fixtures/ alone already invalidates MEASURED, as 5.18.108's cut 3 did (docs/77…:2385-2389; partB.py:231). 5.18.109's cut changes four fixtures: fw_prompt.php, r109_revert.php, notify_reminders_side.php and r108_revert.php.
- **Optional:** assert that 093 is the last migration in the pin's archive before T1 runs, so that a T1 count read on a tree without 093 cannot stand for the pin.

**Questions.**
- **More values?** Should measure109 also measure anything partB carries by identity? B2_SIGNATURE and P90_SIGNATURE need nothing: their closures meet no file of 5.18.109's delta and hold no by-name require at either commit, measured by this reader. PERSONA is the rehearsal's (RD16).
- **PHP version.** Should the PHP version be recorded beside each value? It is printed (:29), but partB's _PROV types it by hand.

Abbreviations used below: S108 = scripts/deploy-5.18.108.sh at 309111b (16,463 lines; sha256 e0851a10…, the same as the working copy); S107 = scripts/deploy-5.18.107.sh; P8MG/P8NS = wip/derive-5.18.108/partMG.py/partNS.py; P7MG = wip/derive-5.18.107/partMG.py; cut = d8aa5ce (release/5.18.109, cut 1; read in the b109 worktree); base = 3767406. 5.18.108's edits are not re-run: every anchor listed as "5.18.108-created" exists only in S108's text, and the 5.18.109 part must re-anchor on it.

## partMG — migration 093 (RD5, RD6) beside the carried 092; the derivation's migration asserts

**What it did for 5.18.108.** It applied root docs/77 §QF.15.3 QD3–QD7 and QD9 (P8MG:1-35), making 092 a carried file.
- **The constants and QF_PHP.** The MIG107_* names were kept (S108:903-918) and MIG107_STMTS retired. QF_PHP lost mgledger and neg092. It kept mg, na and the trial's EXTRA byte for byte (S108:6392, :6413-6414, :6706-6746, :6775-6844).
- **lk_rows_judge.** It went back to exact equality, and lk_mg_g1 retired (S108:7789-7795).
- **mg_after.** It shrank to one fresh-copy MG-CA1 for 092, NA-CA1, QD6's WARNING note and MG_SAY=na alone (S108:8521-8573).
- **MG-G1.** It accepts 092 present and whole alone. Absent is NO-GO: "open the plugin once" (S108:8594-8609).
- **QF-G2.** Its 092 verdict is the present pair alone, and neg092's run retired (S108:8670-8679, :8701-8704).
- **Migration wordings.** QF-CA1, VN-M1, OF-M1 and OF-M2 and the 5.18.98 R7 history comment say "adds no migration" (S108:8765, :9911, :10626, :10633, :11938-11939).
- **R7 and RB.** They judge "same" in every mode, and db_mig107 retired (S108:12161, :12175-12189, :14965-14968, :14981, :14984, :15850).
- **A0.** "The pin adds none", with one loop over MIG104_SUMS and MIG107_SUMS (S108:12293-12310).
- **The state file.** It keeps QF_COPY_UNIX only (S108:13970-13973). The call-site comment is at S108:14562.
- **Its Git asserts** (P8MG:370-435):
  - no migrations/ path from 771a3c1 to the pin;
  - 092 the same file at both;
  - 092 is 7 statements with five objects;
  - MigrationRunner the same at both;
  - NA_LIBS outside the delta;
  - the worker reads NoAiList::listedId.

Recorded on 18 Dec: `--check` read MG-G1 092 whole. The deploy and the `--after-only` read R7 "no migration", the last row 092 (docs/07-change-control.md:17851, :17862, :17871).

**Carried unchanged.**
- **092's constants**, values and names: MIG104_* (S108:895-902), MIG107_SUMS/_N/_LAST/_LAST_MD5/_SC/_OBJECTS (S108:910-918) and NA_SENTINEL_1/_2 (S108:921).
  - 092 is the same blob at base and pin (the cut's migrations diff names only 093).
  - partA keeps 092 in PREV_KEPT. P8MG:384-387's check that it is held there alone carries.
- **The 'mg' mode** (S108:6775-6801) and the 'na' mode (S108:6803-6844), byte for byte. P8MG:397-405 and :416-426 carry with the base re-pointed.
  - Re-measured: MigrationRunner, SqliteStore, StoreInterface, NoAiList, StaffJobsGate, PluginConfig, TenantProfile, bootstrap_data, timezone and UtcClock are each the same blob at 3767406 and d8aa5ce.
  - The cut's worker still reads through NoAiList: d8aa5ce workers/AiReplyWorker.php has `$this->noAiList()->listedId(` 3 times and `return new \NoAiList($this->pdo, (array)$this->config,` once.
- **MG-G1's 092 half:** present whole, else NO-GO; "mig092=0 …" NO-GO "open the plugin once" (S108:8603-8609). This is 5.18.108's QD4 rule for 092, part of the before-state (cut-map-deploy.json stage_a_drop[0]). partZ's Z21 MG_ABSENT rule keeps holding for it (wip/derive-5.18.108/partZ.py:132-133, :449-455).
- **NA-G1 on the trial copy** (S108:8682-8688), QF_G2_MG's 092 reading on the trial copy (S108:8680-8681), and NA-CA1 after the copy (S108:8546-8559), byte for byte.
- **QD6's 092 WARNING note** (S108:8561-8567), with MIG107_LAST_PATH/MIG107_SHA. Also MG_SAY=na on NA-CA1's probe-1 throw (S108:8572). RD6 says "NA-CA1's 092 lead (QD7) stays" (docs/81-uganda-price-hi-same-day-leads-5-18-109-design.md:465).
- **The trial mode's body**, its EXTRA logic included (S108:6731-6745). QF_SC_EXPECT and the PHP $SC stay at 089–091 (S108:7482, :6486), as 5.18.107 kept them (P7MG:7-9).
- **A0's MIG_BAD loop** over MIG104_SUMS and MIG107_SUMS, by sha256 and md5 at the pin (S108:12301-12308). 092 is still a carried file.
- **QF_COPY_UNIX in the state file** (S108:13973). wa_no_ai stays among lkrows' never-fall tables (S108:7311-7313).
- **The derivation helpers**: split_statements, _w, _block, _sums (P8MG:68-147).

**Must change.**
- **Versions and base.** VERSIONS becomes ("5.18.108","5.18.109") and BASE7 becomes "3767406". The DESIGN needle becomes docs/81's RD5 row; the RECORD needle (docs/07, 30 Nov) still holds for 092's apply time.
  - Why: P8MG raises on any other triple. The needle `No migration (092, 5.18.107's, …)` is 5.18.108's design.
  - Evidence: P8MG:42-48, :366-368, :428-435; docs/81:464 (RD5); docs/07-change-control.md has the 30 Nov heading P8MG:45 reads.
- **The delta assert inverts.** P8MG raises when the delta holds any migrations/ path. 5.18.109's must require migs == ["migrations/093_price_hi_lead_ask.sql"], added, as P7MG:217-219 did for 092.
  - Why: the cut adds 093 alone. Carried, the derivation refuses every 5.18.109 pin.
  - Evidence: P8MG:371-374; cut `git diff --name-status 3767406 d8aa5ce -- dishnet-hybrid-sudan/migrations` reads `A …/093_price_hi_lead_ask.sql` only.
- **093's facts from Git, never typed** (RD5; the revival map below has them piece by piece).
  - The sha256 and md5 at the pin. Read from the file at d8aa5ce: 0f5f6675a481bd81…, 10e44115ee40fc28…; the derivation reads them off Git.
  - The statement count through the ported splitter. Measured with P8MG's split_statements over the cut's text: 8. The order is CREATE TABLE wa_price_hi, three indexes, the trigger, the ALTER, the _schema_checks CREATE, the INSERT, and the INSERT is last.
  - Its _schema_checks CREATE equals 089's by P7MG's sc_block, and the INSERT follows it. Measured: True.
  - A new INSERT regex. P7MG:233-237's regex (`SELECT '092…', N, count(*) FROM sqlite_master WHERE name IN (…)`) cannot match 093's form: `SELECT '093_price_hi_lead_ask.sql', 6, (SELECT count(*) FROM sqlite_master WHERE name IN (…)) + (SELECT count(*) FROM pragma_table_info('wa_conversations') WHERE name = 'lead_ask_at')`.
  - From it: expected 6, objects [wa_price_hi, idx_wph_anchor, idx_wph_due, idx_wph_conv, wph_phone_erase_only], and the column wa_conversations.lead_ask_at.
  - Why: RD5 requires A0, MG-G1 and the trial to use 093's numbers ("8 statements, 6/6"). §R.6.1 says every count is read off Git.
  - Evidence: cut migrations/093_price_hi_lead_ask.sql:14-60 (ALTER at :45, INSERT at :56-60); P7MG:81-91, :220-249; docs/81:464.
- **The runner needles regain the trim marker** for MG-CA2: `"] --- earlier entries trimmed ---\n" . $keep,`. MigrationRunner is asserted the same at 3767406 and the pin.
  - Why: RD5 revives MG-CA2, whose --after-only notes read the trim marker. P8MG dropped that needle.
  - Evidence: P8MG:51-64; P7MG:247; cut lib/MigrationRunner.php:314 (the marker), :194 (the WARNING), :252/:254 (OK/PARTIAL); same blob at both commits (measured).
- **MG-G1 keeps its 092 half and gains 093's.**
  - In 5.18.108, 092's ok line sets MG_G1=present (S108:8605). MG_G1 must now mean 093's state, absent or present, because QF-G2's pair, neg093's pairing, R7, lk_mg_g1, the state file and MG-CA1/MG-CA2 key on it.
  - 092's ok text "$EXPECTED_VERSION adds no migration, and no boot applies 092 again" becomes "adds 093 alone".
  - The 5.18.108-created comment (S108:8594-8602, "MG_G1 holds present, for QF-G2 alone") is rewritten.
  - Why: RD5's two states are 093's. If 092's line kept setting MG_G1, a first deploy would read "present".
  - Evidence: S108:8594-8609 (5.18.108-created, T_MGG1 at P8MG:254-268); docs/81:464.
- **The migration wordings say "adds only 093".**
  - QF-CA1's FAIL "adds no migration and removes none" (S108:8765).
  - VN-M1's and OF-M1's "adds no migration, so no boot applies it and waiting changes nothing" (S108:9911, :10626).
  - MG-CA1's 092 FAIL, same words (S108:8544).
  - OF-M2's "…and $EXPECTED_VERSION adds no migration" (S108:10633).
  - The 5.18.98 R7 history comment (S108:11938-11939) gains "5.18.109 adds 093 alone (db_mig109)".
  - Each is 5.18.108-created (P8MG:291-296, :512-520, :568), and P8MG asserted the phrase three times.
  - Why: each is false for 5.18.109. VN-M1/OF-M1/MG-CA1 return to 5.18.107's form ("adds only 092, so no boot applies 090/091") with 093.
  - Evidence: S108 lines cited; S107's forms were replaced by P8MG:513-518.
- **The result asserts and mustnots** (P8MG:556-591) are rebuilt.
  - Every revived name leaves the mustnot list and becomes a must with its count: mgledger, MG_WAIT, MG_CA1_R, MG_CA2, lk_mg_g1, `loose either`, `want="${6:-same}"`, `[same|applied|either]`, `for i in 1 2 3 4 5 6 7 8 9 10 11 12 13; do`, `MG_G1=%s`, `sed -n 's/^MG_G1=//p'`.
  - Re-counted: `new MigrationRunner(` becomes 5, as S107 counts it (trial 1, neg 2, neg093 2); S108 counts 3. `qf_php mg "$sub/code" "$sub/plugin.sqlite3"` stays 3.
  - Kept as mustnots, for 092's own first apply: neg092, QF_G2_NEG092, db_mig107, MIG107_STMTS/_BAD/_SEEN/_SCB/_SC2/_NX, `"mig092=0 "*)`, `absent|$MIG107_LAST:ok:OK:`, `MG_G1=absent` on a 092 line.
  - Evidence: P8MG:556-591; `grep -c "new MigrationRunner("` reads 5 in S107 and 3 in S108.
- **ctx["mg108"] becomes ctx["mg109"].** Its retired list keeps only 092's first-apply names. The names RD5 revives come off it.
  - partZ's CODE_RETIRED (MG_WAIT, MG_CA1_R, MG_CA2_R, lk_mg_g1, MIG107_* stay banned), Z21_GONE (mgledger, MG_CA2_SEEN), Z21's "no applied rule / no one-row acceptance" (partZ.py:456-465), RETIRED_CODES ("MG-CA2") and T8_GONE ("adds exactly one migration", partZ.py:122-127) must be re-pointed. NEW_CODES gains MG-CA2.
  - keepcheck's K4b returns to the one-row branch (keepcheck107.py:753-793, weakened copies :1116-1127). K6's MigrationRunner modes become trial, neg and neg093 (keepcheck107.py:931; keepcheck108.py:986-1018), with a rule that neg093 writes wa_price_hi only on DIR's copy.
  - Why: carried, partZ's Z5/Z7/Z18/Z21 and keepcheck's K4b/K6 refuse exactly what RD5 requires.
  - Evidence: P8MG:357-360, :592-593; wip/derive-5.18.108/partZ.py:103-136, :196, :449-465, :595-601; keepcheck108.py:773-830, :1262-1286.
- **A0's ok line is partB's anchor.** "and no migration: 5.18.107's ${MIG107_LAST} and 5.18.104's …" (S108:12372) must say one migration added, ${MIG109_LAST}. Raise it with partB.
  - Why: false for 5.18.109.
  - Evidence: S108:12372; P8MG:27 ("A0's ok line is partB's").
- **The FAILED summary lead is partH's anchor.** S108:16246-16260 reads `MG_SAY = na` alone, and must word RD6's 093 lead.
  - Why: RD6.
  - Evidence: S108:16246-16260; docs/81:465; S107:16157-16190 (5.18.107's per-value leads).
- **The header and option prose are partH's anchors.** They describe 092 as the carried migration and say MG-CA1 has no wait, MG-CA2 and the one-row acceptance retired (S108:118-122, :162, :625, :649, :752, :774).
  - Why: RD23 (header describes 093).
  - Evidence: S108 lines cited.

**Retires.**
- **5.18.108's A0 "the pin adds none"**: its QD3 comment and `[ "$N_MIG" = "0" ] || stop …` (S108:12294-12300, 5.18.108-created).
  - Why: RD5 requires exactly one added migration.
  - Evidence: P8MG:323-332, :536-537.
- **5.18.108's exact-equality-only texts.**
  - The lk_rows_judge head and FAIL "none may be added…: neither $EXPECTED_VERSION's first boot nor a rollback … applies a migration" (S108:7789-7795).
  - db_judge's "same in every mode" head, verdict and ok text (S108:12175, :12184-12186).
  - R7's comment (S108:14965-14968) and "the ledger must be the same" (S108:14976).
  - The R7/RB call comments (S108:14981, :15850).
  - All are 5.18.108-created.
  - Why: RD5: R7 'applied' on a first deploy, LK-CA2 +093:6/6.
  - Evidence: P8MG:194-200, :299-320, :522-554.
- **mg_after's "nothing is waited for" head** (S108:8521-8528) and its single-reading body.
  - Why: RD5: MG-CA1 waits up to 60 s for 093.
  - Evidence: P8MG:208-215.
- **QF-G2's comment "(092's own negative control on a fourth copy, 5.18.107's, retired …)"** (S108:8701-8702).
  - Why: neg093 takes its place.
  - Evidence: P8MG:283-285.
- **The state-file comment "MG-G1's verdict is no longer written (QD5)"** (S108:13970-13972).
  - Why: RD5: "MG_G1 is recorded in the state file for --after-only".
  - Evidence: P8MG:349-353; docs/81:464.

**Added for 5.18.109.**
- The derivation asserts 017 at the pin.
  - 017_wa_conversation_store.sql is the same blob at 3767406 and d8aa5ce (f3173b00…, measured) and is in PREV_KEPT.
  - It creates wa_conversations (cut :20).
  - Its statements are CREATEs plus one INSERT into its own wa_reply_templates (cut :20-120), so it builds on an empty :memory: database.
  - Why: RD5's reference build applies 017 before 093's ALTER (cut migrations/093:45).
- RD6's premise is asserted from Git: no runtime file of the pin names wa_price_hi or lead_ask_at outside migrations/, tests/ and SAFETY.md.
  - Measured on d8aa5ce: none. The one near-match is message metadata `lead_ask` (workers/AiReplyWorker.php:2768) and a comment (lib/BrainContext.php:109), neither the column.
  - Why: RD6's lead says "stops no reply". A pin that reads the objects would make it false.
- 093 is held by its sha256 in PIN_SHA256S, as an added file, and in neither PREV_KEPT nor PREV_CHANGED. This is the mirror of P8MG:384-387.
  - Why: A0 and R1 read it with the delta.
- The revived first-apply machinery itself: see the next section.

**Questions.**
- **The 093 reading mode.**
  - Option: a new QF_PHP mode, e.g. 'mg093', leaving 'mg' (092) byte for byte. It would print mig093= cks= sc= objects=n/5 objsql= col= colsql= table= last= after= at=.
  - Option: parametrise 'mg'. P8MG:397-405 asserts mg's text, so a new mode is the smaller change.
  - The column cannot be compared by sqlite_master SQL: 018, 046 and 049 ALTER wa_conversations too (cut migrations/018:3, 046:14-18, 049:15-16). Proposed: pragma_table_info's name, type, notnull, dflt_value and pk, without cid.
- **"092 last" and "094".** Is "092 last" the ledger's last row by id, as DBS_PHP reads it (S108:12170), and "094" any ledger row whose filename sorts after 093's? §R.6 does not say.
- **How QF-G2 judges 092's pass-over once the trial's EXTRA names 093.**
  - The trial prints one extra= (S108:6744).
  - Proposed: EXTRA = $MIG109_LAST, and 092 judged as absent from the trial's applied= list plus QF_G2_MG whole (S108:8680-8681).
  - The alternative is an EXTRA list, which changes the carried mode.

## partNS — the switches before the copy: Part QF's two (RD7), Parts E, V and U (RD8, RD9), the lk and copy keep lists (RD10)

**What it did for 5.18.108.** It applied root docs/77 §QF.15.3 QD10–QD13 and TD8 (P8NS:1-38; docs/77-uganda-quotation-fields-5-18-108-design.md:2256-2259).
- **NS-G1 and NS-B1** judge quote_fees_enabled and connection_quote_full_enabled alone, in p, d, k and s, against the off values. They carry nsctl positive and negative controls, and K, Q and W.1 are reported as found (nsf=). The nsread notes are FeeProducts::on/fullOn, feesrow, qip, cq and bm, plus nstexts for the three YES settings (S108:6548-6595, echo :6596-6604).
- **The reader inventory** was asserted from the pin: 12 files and the entry configs (P8NS:51-71, :223-233).
- **QD11** asserted that no 771a3c1 file names either key (P8NS:235-250).
- **QD12:** $X grew to 15 keys (S108:6523-6527). **QD13:** the copies' keep list $n1 gained the QF two plus K and Q (S108:6616-6621).
- **TD8:** lk_read reads through the pin alone, because of FeeProducts (S108:7598-7607). The one-tree rule was re-pointed to 771a3c1 (S108:6538-6541; P8NS:359-374).
- **The NS block** (S108:7669-7706) and its two calls (S108:8612, :7737).

Recorded on 18 Dec: `--check` NS-G1 and the deploy's NS-B1 read Part QF's two switches off in all four places, with K, Q and W.1 on and reported (docs/07-change-control.md:17851-17852, :17862).

**Carried unchanged.**
- **$NS, the four places and the off rule.** $NS = the two QF switches, $NSP = p, d, k, s, the $nsOff rule, $nsOn, nsctl with its positive and negative controls, nsf for K, Q and W.1, nstexts, ns_say, and NS-G1's and NS-B1's positions (S108:6562-6594, :7686, :8612, :7737).
  - RD7 keeps them: "NS-G1 and NS-B1 stay on Part QF's two switches, in four places with their positive controls" (docs/81:466).
- **The nsread readers' signatures, re-measured on d8aa5ce:**
  - FeeProducts::on and ::fullOn (lib/FeeProducts.php:41-55), and its truthy as FILTER_VALIDATE_BOOLEAN (:224-226), each once.
  - `if (!self::truthy($config['quote_fees_enabled'] ?? null)) return false;` once. :87's line ends `return $data;`.
  - ConnectionQuote::on (lib/ConnectionQuote.php:71); QuoteInPlay and BurstMerge are unchanged blobs.
  - FeeProducts requires exactly StaffJobsGate and ShopCatalogue (:4-5).
  - Hence P8NS:200-211 and :369-370 hold.
- **The pin's set_config** manages both QF switches as bool, once each, and each YES and fact key once. It writes through `PluginConfig::saveOverrides($dataDir, [$key => $new])` once (measured on d8aa5ce). Hence P8NS:191-199 holds.
- **The one-tree rule.** PluginConfig, ConfigVault, SecureFile, StoreInterface, JsonStore, SqliteStore, StaffJobsGate and TenantProfile are the same blobs at 3767406 and d8aa5ce (measured). PluginConfig still reads p, d, k in order. VAULT_KEYS names none of the QF keys or the eight new keys (count 0).
  - Hence P8NS:212-222 and :359-368 hold, with the base re-pointed.
- **ENTRY_CONFIG's needles hold at the pin.**
  - cron/followup_run.php, tools/followup_doctor.php and workers/AiReplyWorker.php change, and each still holds its needle once (measured).
  - tools/ai_eval.php, prices.php, shop.php, run_worker.php, webhook.php and web_chat.php are unchanged blobs.
  - Evidence: P8NS:58-71, :229-233.
- **The generic writers at 3767406**, unchanged:
  - tools/set_email_brand.php `$changes[trim($k)] = trim($v);` and `PluginConfig::saveOverrides($dataDir, $changes);`, once each;
  - PluginConfig `self::mirrorToStore($dataDir, $existing, $cleared);`;
  - the switch tool's undeclared refusal in SalesFollowupLadder.
  - Each was measured once at 3767406. Hence P8NS:243-250 holds as the RD9 premise.
- **The ladder.** SalesFollowupLadder and BurstMerge are the same at base and pin (measured), so P8NS:253-261 holds.
- **TD8:** lk_read reads through P3B_PIN alone, lk=nopin without it (S108:7607).

**Must change.**
- **The reader inventory loses lib/KitTaxNote.php.** P8NS's READERS lists 12 files. The pin has 11:
  - cron/followup_run.php, lib/ConnectionQuote.php, lib/DishNetAiBrain.php, lib/FeeProducts.php, lib/PublicPriceFeed.php;
  - tools/ai_eval.php, tools/followup_doctor.php, tools/set_config.php;
  - web_chat.php, webhook.php, workers/AiReplyWorker.php.
  - Read with P8NS's own READ_RX on d8aa5ce; it must be re-read at the pin, never typed.
  - Why: 5.18.109 retires FEE_NOTE. KitTaxNote no longer reads quote_fees_enabled, which only its comment names. Carried, P8NS:226-228 raises.
  - Evidence: P8NS:51-55, :224-228; `git diff 3767406 d8aa5ce -- lib/KitTaxNote.php` removes `filter_var(… $config['quote_fees_enabled'] …)`; the same grep at 3767406 lists 12.
- **QD11 inverts for the QF keys (RD7).**
  - P8NS:236-238 raises unless no base file names either key. 3767406 names both: tools/set_config.php:161 and :164 manage them as bool, :577-582 refuse quote_fees_enabled off while connection_quote_full_enabled is on, and :731 writes through saveOverrides.
  - The assert becomes "3767406's set_config manages both, in that order".
  - Why: the base is now 5.18.108. RD7: "5.18.108's set_config manages both".
  - Evidence: P8NS:21-24, :235-238; 3767406 tools/set_config.php lines cited; docs/81:466.
- **NS-G1's QF remedy text (RD7).** Three texts move:
  - The claim "No $BASELINE_VERSION file names either key: its set_config refuses both as unmanaged and the switch tool's set as undeclared; only a generic writer can carry one." (S108:7697).
  - "The repair is $EXPECTED_VERSION's own set_config, run from the release checkout … (QD14)" (S108:7697).
  - The block comment saying the same (S108:7682-7685).
  - They become: the installed (3767406's) set_config manages both; its off pair, connection_quote_full_enabled first (S108:8996-8997, QF_FULL_OFF_CMD/QF_FEES_OFF_CMD), is the remedy. The p/d clause stays: set_config writes k and s only.
  - Why: RD7, and "the git-archive repair for them goes" (QF_FULL_REPAIR_CMD/QF_FEES_REPAIR_CMD, S108:8998-8999, are partDV's/partR's, as are partZ's REPAIR_SET, Z2 and Z22 at partZ.py:99-102).
  - Evidence: S108:7669-7706 (5.18.108-created); docs/81:466.
- **The switch-on order in NS's printed text.**
  - "quote_fees_enabled, then connection_quote_full_enabled, after the uCRM surcharge and plans and a PASSED --after-only (root docs/77 §QF.16)" is printed in the NO-GO (S108:7697) and stated in the comment (S108:7670-7671).
  - It becomes RD22's order: after the owner's uCRM steps 1–3, docs/80 §FW.3.10, which replaces §QF.16.
  - Why: the surcharge and plan operation was superseded on 18 Dec ("no new plans"; §QF.16's switch-on suspended). RD22/RD23: §QF.16 is never printed.
  - Evidence: docs/07-change-control.md:17889-17905; docs/80-uganda-fee-wording-5-18-109-design.md:469; docs/81:481-482.
- **The lk mode gains Parts E, V and U (RD8).**
  - A judged set $NSE = existing_customer_enabled, winback_ended_enabled, customer_standing_enabled, in the same four places, against the same off rule.
  - Its controls: an in-memory '1' for each key in each place reads on there, and off values read off for all three in every place. Index nothing past the list's end, the 5.18.107 $NS[2] lesson in MAP partNS.
  - Its own output keys, with ns_check refusing on its controls (NOT ESTABLISHED) and NO-GO on any place on, naming key and place, never a value.
  - Why: measured at 3767406, no file names any of the eight new keys (`git grep` rc=1) and its set_config refuses unmanaged keys (3767406 tools/set_config.php:409-410). Only a generic writer can set one, and one on at the copy puts its part in force.
  - Why the store row s is a real place: WinBack is constructed only by cron/customer_reminders.php, whose config is the store row first (`$config = (array)($store->load('kyc_config.json') ?? []) + PluginConfig::load(…)`, cut :31, unchanged blob, :64). tools/sales_followup.php's show reads V and U through PluginConfig::read alone (cut :86, :868-870), so it can say off while s is on.
  - Evidence: S108:6548-6604 (5.18.108-created); docs/81:467; cut lib/ExistingCustomer.php:57-59, :302-305; lib/CustomerStanding.php:29-31; lib/WinBack.php:46-49, :169-172 (all FILTER_VALIDATE_BOOLEAN).
- **The other five new keys are reported, never judged (RD8):** existing_customer_scope, existing_customer_reply_text, existing_customer_reply_hours, existing_customer_alert_cooldown_hours, ai_plan_exclude_ids. They are reported by key name and place, as nstexts does, never a value.
  - Why: RD8.
  - Evidence: cut tools/set_config.php adds the eight keys (`git diff 3767406 d8aa5ce`: :178, :181, :184, :187, :189, :192, :195, :199); docs/81:467.
- **The E, V and U remedy (RD8)** is 5.18.109's own set_config from the pin's git archive, the shape of S108:8998-8999 re-pointed per key. The commands are partDV's/partR's display variables; ns_check names or prints them.
  - The pin's set_config needs only lib/, profiles/ and tools/: its requires are all `$root . '/lib/…'` (cut tools/set_config.php:25-26, :44, :474, :510, :537-538, :557, :622, :649, :660, :742-747, :773-781).
  - Why: the installed 3767406 tool cannot clear them (RD8's measurement).
  - Evidence: docs/81:467; S108:8983-9000.
- **ns_check's texts:**
  - the ok line names E, V and U;
  - the controls' NOT ESTABLISHED names all five judged keys;
  - K, Q and W.1's note is carried;
  - the NS-G1 and NS-B1 call-line comments (S108:8612, :7737) and the LK-G1 and LK-B1 comments (S108:7652-7655, :7726-7728) name the E, V and U switches beside QF's two (each 5.18.108-created).
  - Why: they name QF's two alone.
  - Evidence: P8NS:327-357.
- **$X gains the eight keys (RD10), 15 → 23, counted by the derivation.** The 5.18.108-created comment and line are S108:6523-6527 (P8NS:268-276). The lk header (S108:6496-6499) names them. P8NS:259-265's asserts extend to them: none is a ladder key, and each is named by a runtime file of the pin.
  - Measured: lib/ExistingCustomer.php :59, :70, :90, :107, :113; lib/WinBack.php:48; lib/CustomerStanding.php:31; lib/FeeProducts.php:165.
  - Why: RD10: LK-B1, LK-CA1, LK-AO, LK-RB0 and LK-RB1 compare them.
  - Evidence: docs/81:469.
- **$n1 gains existing_customer_enabled, winback_ended_enabled, customer_standing_enabled and ai_plan_exclude_ids (RD10).** The 5.18.108-created tail is S108:6616-6621.
  - Why: "the copies read the three switches and ai_plan_exclude_ids as the live install does".
  - Evidence: docs/81:469; P8NS:163-174.
- **TD8's reason and the one-tree comment are re-pointed.**
  - The lk mode loads the pin's ExistingCustomer and CustomerStanding (added in 5.18.109, absent from the installed 3767406 tree) and FeeProducts and ShopCatalogue (changed).
  - Texts: S108:7566-7568, :7598-7600, :7607; the one-tree comment "771a3c1's byte for byte" at S108:6538-6541. All are 5.18.108-created.
  - Why: the base is 3767406.
  - Evidence: cut lib/ExistingCustomer.php:17-18, lib/CustomerStanding.php:18-19 (requires: UtcClock, StaffJobsGate and ExistingCustomer, each same or the pin's).
- **The NS block's anchors are 5.18.108's.**
  - From `# ── 5.18.108: Part QF's two switches must be off at the deploy (NS-G1, NS-B1; root docs/77 §QF.15.3 QD10, QD11) ──` (S108:7669) to `# lk_stage_a SUB` (S108:7707).
  - The lk block from `        // 5.18.108 (root docs/77 §QF.15.3 QD10): NS-G1 and NS-B1` (S108:6548) to the echo (S108:6596).
  - The echo's ns/nsf line (S108:6602).
  - P8NS:293-304 and :343-349 anchor on 5.18.107's text, which S108 no longer holds.
  - Evidence: P8NS:293-300, :343-348.
- **The mustnots gain 5.18.108's retired wordings:** "No $BASELINE_VERSION file names either key", "its set_config refuses both as unmanaged", "run from the release checkout", and "after the uCRM surcharge and plans".
  - Evidence: P8NS:382-391.

**Retires.**
- **QD11's "no base file names either QF key"** (P8NS:235-238) and its claim in the printed NO-GO and the comment.
  - Why: false at 3767406.
  - Evidence: 3767406 tools/set_config.php:161, :164.
- **"The repair is QD14's … from the release checkout"** for the QF keys.
  - Why: RD7.
  - Evidence: S108:7684-7685, :7697.
- **lib/KitTaxNote.php from READERS.**
  - Why: it no longer reads the switch.
  - Evidence: P8NS:53-55.

**Added for 5.18.109.**
- **RD9's assert** (QD11's pattern), from Git at 3767406:
  - no file names any of the eight new keys (rc=1, measured);
  - its set_config refuses unmanaged keys (:409-410);
  - the generic writers are as listed under Carried.
  - Why: so that RD8's "no 5.18.108 tool sets it" holds (docs/81:468).
- **The E, V and U reader inventory**, re-measured on every pin. On d8aa5ce: cron/customer_reminders.php, lib/CustomerStanding.php, lib/ExistingCustomer.php, lib/WinBack.php, tools/sales_followup.php, tools/set_config.php and workers/AiReplyWorker.php (7).
  - ENTRY_CONFIG gains cron/customer_reminders.php's store-first needle (cut :31, once) and run_worker.php's PluginConfig::load (once).
  - AiReplyWorker is constructed only by run_worker.php (cut :43). ExistingCustomer::on and CustomerStanding::on are reached at AiReplyWorker:2888 and :3182, and tools/sales_followup.php:866.
  - Why: the four judged places must cover every reader.
- **Asserts that each new reader reads on only for FILTER_VALIDATE_BOOLEAN:** ExistingCustomer.php:302-305, CustomerStanding.php:31, WinBack.php:169-172.
  - Why: so that every value NS reads off, every reader reads off.
- **Optional nsread notes:** ExistingCustomer::on($cfg, $pdd) and CustomerStanding::on($cfg, $pdd) through the pin, and V over the store row first as customer_reminders builds it.

**Questions.**
- **RD8's "run in the run's /tmp"** versus the shape 5.18.108 used: `mktemp -d` in the container's /tmp, removed by the command itself (S108:8998-8999). The run's own folder is dropped by the run (cih_drop) before the owner can run a printed command. Is the remedy 5.18.108's mktemp shape?
- **NS-B1 for E, V and U.** RD8 says "at stage A … on --redeploy". Does NS-B1 (after DEPLOY, before the copy) judge the three too, so that a switch turned on during the run is not copied, as it does for QF's two?
- **Does the QF NO-GO print the installed off pair** (QF_FULL_OFF_CMD, QF_FEES_OFF_CMD, each alone with text between, at stage A where owner_cmds can assign them), or name it in words? 5.18.108 printed no command (S108:7681). RD8 says the E, V and U remedy is printed.
- **A conflict between RD15 and RD8.** RD15 says "the eight new keys absent" after the copy (docs/81:474), while RD8 says five of them are only reported at stage A. A setting found present at NS-G1 (for example existing_customer_scope) would then FAIL after the copy. Which wins?
- **A difference from the cut map, flagged.** cut-map-deploy.json stage_a_add[4] proposes NO-GO for ai_plan_exclude_ids set. RD8 reports it, never judges it. RD8 wins.

## RD5 revival map — 5.18.107's first-apply machinery for 092, and where it lands on deploy-5.18.108.sh's text for 093

**What it did for 5.18.107.** Every piece was made by wip/derive-5.18.107/partMG.py (root docs/76 §T.3 items 1–9), with keepcheck107's K4b and K6 and partH's lead words. On 30 Nov: MG-G1 read 092 absent; QF-G2 applied it on a copy with 7 statements and its negative control; 092 applied at the first boot; MG-CA1, R7, LK-CA2, MG-CA2 and NA-CA1 held (docs/07-change-control.md:17276-17277, :17294-17299). 5.18.108 retired each piece (QD5, docs/77:2251), so none is in S108. Each must be re-inserted from S107's text, re-pointed (§R.6.1, docs/81:430-440 region; RD5 docs/81:464).

**Carried unchanged.**
- The logic of each piece, byte for byte where only names change.
- MigrationRunner is the same at 3767406 and d8aa5ce, so the OK/PARTIAL/WARNING/trim formats S107 parses are unchanged (cut lib/MigrationRunner.php:194, :252, :254, :314). Its swallow list is unchanged (:226-233): "no such column" on a CREATE, and "duplicate column".

**Must change.**
- **MIG109 constants**, inserted after NA_SENTINEL (S108:921): MIG109_SUMS, _N=1, _LAST="093_price_hi_lead_ask.sql", _LAST_MD5, _STMTS, _SC="093_price_hi_lead_ask.sql:6", _OBJECTS (five names) plus the column wa_conversations.lead_ask_at, _LAST_PATH and _SHA ("R1's reading of the installed file, for MG-CA2's note": 093 is in the delta, so R1 reads it).
  - Also re-point: S108's MIG107 comment (S108:903-909, 5.18.108-created) still says "R7 and RB read the ledger the same (QD5)"; MIG107_LAST_PATH's comment says "092 is not in 5.18.108's delta" (S108:917).
  - Why: RD5 (MIG109_*).
  - Evidence: S107:842-861, made by P7MG:250-273; cut 093 as measured above.
- **A0.** The 5.18.108-created `[ "$N_MIG" = "0" ] || stop` and its comment (S108:12294-12300) become S107's MIG107 block, re-pointed to MIG109: not-added, sha256, md5, count, the-pin-carries-N, not-093, SCB/SC2/NX against 089.
  - Keep the MIG104_SUMS + MIG107_SUMS loop (S108:12301-12308).
  - The echo (S108:12309) becomes "$MIG109_LAST added (…, applied at the first boot), its self-check 089's statement; 5.18.104's own and 5.18.107's 092, which the live book carries". The stop (S108:12310) is kept.
  - Why: RD5: "A0 requires exactly one added migration … its _schema_checks CREATE equal to 089's".
  - Evidence: S107:12182-12203 (P7MG:275-305).
- **QF_PHP's header** (S108:6392, 5.18.108-created) names mgledger again among the live readers.
  - The putenv lines (S108:6413-6414, 5.18.108-created) become S107:6337-6338's form, with neg093, mg093 and mgledger.
  - Evidence: P7MG:311-322; S107:6316, :6337-6338.
- **mgledger**, inserted before 'mg' or 'notes' (S108:6775/6846), counts filename = '093_price_hi_lead_ask.sql' and prints mig093=.
  - Evidence: S107:6678-6683 (P7MG:95-99).
- **mg093**: S107's mg (:6684-6711) re-pointed.
  - The :memory: build runs 017 through MigrationRunner::splitStatements, then 093.
  - The objects are compared by type, name, tbl_name and SQL. The column is compared by pragma_table_info without cid.
  - It also prints last= and after= for MG-G1.
  - Why: RD5's "applies 017 … before 093's ALTER". Under ERRMODE_EXCEPTION the ALTER throws without it (cut-map-deploy.json stage_a_add[0]).
  - Evidence: cut migrations/093:45; 017:20.
- **neg093**: S107's neg092 (:6755-6790, P7MG:172-208) re-pointed.
  - It copies files below 093 into n1 and 093 alone into n2.
  - Reset where wa_price_hi exists: DROP TABLE wa_price_hi (its three indexes and trigger go with it), then DELETE 093's _schema_checks and _migrations rows, then reset=1. lead_ask_at stays, and its ALTER is swallowed as "duplicate column" (cut :229).
  - It plants a wa_price_hi lacking columns the indexes name, so their CREATE INDEX is swallowed as "no such column" (cut :232). The count falls short, and the CHECK (found = expected) fails, unswallowed.
  - It keeps the per-entry PARTIAL match (S107:6779-6786; the §T.16 S-2 fix).
  - Expect status=partial partial=1 check=1 row=0.
  - Evidence: cut-map-deploy.json stage_a_add[1]; cut migrations/093:47-60.
- **The VARS line** (S108:7497, 5.18.108-created) regains QF_G2_NEG093, MG_WAIT, MG_CA1_R and MG_CA2_R, plus any 093 reading variables.
  - Evidence: S107:7350.
- **MG-G1's 093 reading**, after the 092 half (S108:8594-8609), before LK-G1 (S108:8611).
  - "092 last, 093 absent" gives MG_G1=absent and "a first deploy".
  - "093 present whole (cks 10e44115ee40fc28, sc=6/6, objects=5/5, objsql=same, col and colsql same, table=1)" gives MG_G1=present and "a redeploy after a rollback".
  - A 094 row, a partial 093 or anything else is NO-GO, nothing changed.
  - Evidence: S107:8529-8542 (P7MG:346-363); docs/81:464.
- **QF-G2.**
  - The trial call (S108:8641, 5.18.108-created) takes "$MIG109_LAST".
  - The 5.18.108-created 092 pair (S108:8670-8679) becomes S107:8601-8610's two pairs for 093: `"absent|$MIG109_LAST:ok:OK:$MIG109_STMTS"|"present|$MIG109_LAST:none:none:-"`.
  - 093 is read on the trial copy (sc 6/6) beside QF_G2_MG.
  - neg093 runs on a fourth copy, qf_copy g2x, with S107:8627-8637's pairing rule. It replaces the 5.18.108-created comment at S108:8701-8702.
  - The stop (S108:8703) becomes "089 → … → 093 …, its list readings or its negative controls". The ok (S108:8704) becomes S107:8646's conditional form with 093 and the neg093 pairing.
  - Evidence: P7MG:369-414.
- **The state lines.** The 5.18.108-created `printf 'QF_COPY_UNIX=%s\n'` and its comment (S108:13970-13973) become S107:13875-13877: `printf 'MG_G1=%s\nQF_COPY_UNIX=%s\n'`.
  - Evidence: P7MG:416-422; docs/81:464 ("MG_G1 is recorded in the state file").
- **mg_after**, the 5.18.108-created S108:8521-8573. Rebuilt in four parts:
  - MG-CA1's 60-s mgledger wait for 093: 13 readings 5 s apart, MG_WAIT absent or unread (S107:8418-8428).
  - Then one fresh copy reading 092 (S108's form), 093 (S107:8436-8442's form, re-pointed) with the applied_at note dated against QF_COPY_UNIX (from the state file in --after-only, S107:8413-8416, :8444-8448), and NA-CA1 byte for byte.
  - Then QD6's 092 note. Then MG-CA2 for 093: S107:8464-8498, with MG_CA2_SEEN written in the deploy run and the trim-marker rule.
  - Then MG_SAY.
  - **A difference from a verbatim revival, flagged.** S107 reads no fresh copy, and sets MG_SAY=na ("no Uganda customer gets an AI reply") when the wait ends unseen (S107:8429-8435, :8503). That was right for 092, whose table the worker reads. For 093, RD6 says nothing reads it.
    - So the fresh copy (092 and NA-CA1) is read whatever 093's wait read.
    - MG_SAY=na stays tied to NA-CA1's probe 1 alone (S108:8572).
    - 093's failures get their own value, worded by partH per RD6.
  - Evidence: S107:8405-8509 (P7MG:424-538); docs/81:465.
- **The call-site comment.** The 5.18.108-created comment (S108:14562) becomes "MG-CA1, MG-CA2 and NA-CA1 — … before R7, which reads the ledger after their wait". The call line (S108:14563) is carried for Z13.
  - Evidence: S107:14466 (P7MG:530-535).
- **db_mig109 and db_judge.**
  - db_mig109 is inserted before db_judge (S108:12175): S107:12052-12061 re-pointed. BEFORE's last row is MIG107_LAST at ${MIG107_LAST_MD5:0:16}, NOW's is MIG109_LAST at ${MIG109_LAST_MD5:0:16}, and the rows grow by MIG109_N.
  - db_judge's 5.18.108-created head and verdict (S108:12175, :12178, :12184-12186) become S107:12062-12079's sixth-word form ("093 … applied at the first boot").
  - R7 at S108:14981 becomes `strict "$( [ "$MODE" = "deploy" ] && { [ "${MG_G1:-}" = "present" ] && echo same || echo applied; } || echo either )"`.
  - R7 at S108:14984 becomes `loose either`.
  - RB at S108:15850 becomes `strict "$(case "${DBS_A:-}" in *" ledger="*":$MIG107_LAST:"*) echo either ;; *) echo same ;; esac)"`. 3767406's runner (the same MigrationRunner, glob at cut :180) applies the 093 a rollback leaves on disk where it was absent at the rollback's stage A (RD20: "093's … file stay[s]").
  - The section header (S108:12161) and R7's comment (S108:14965-14968, :14976) follow.
  - Evidence: S107:12052-12079, :14868-14888, :15773 (P7MG:541-578).
- **lk_mg_g1** is re-inserted before `# lk_rows_judge CODE BEFORE AFTER WHEN` (S108:7775). In rollback mode it reads DBS_A: absent where the last row is $MIG107_LAST, present where it is $MIG109_LAST.
  - lk_rows_judge's 5.18.108-created block (S108:7789-7795) becomes S107:7633-7640's form, with scx built from MIG109_SC.
  - Evidence: S107:7614-7618, :7633-7640 (P7MG:580-605).

**Retires.**
- Nothing of 5.18.108's 092 forms beyond those listed under partMG's Retires. neg092, QF_G2_NEG092, db_mig107 and 092's absent pair stay retired. 092's first apply is history (docs/07-change-control.md:17294).

**Added for 5.18.109.**
- The 093 column (lead_ask_at) as a reading in mg093.
- The "last=" and "after=" readings for "092 last" and the 094 refusal.
  - Why: 092 had no column and no successor rule. RD5 names both.

**Questions.**
- **MG-G1's absent form.** The clean reading (mig093=0, sc=missing, objects=0/5, col=0, table=0, last=092), or S107's prefix `"mig093=0 "*` with neg093's pairing catching a stray wa_price_hi (S107:8632-8634's own comment)?
  - A stray lead_ask_at with no wa_price_hi would slip past the pairing: reset=0.
  - It is caught only because QF-G2's trial then logs OK with 7 statements, not 8. The ALTER fails and is swallowed, and stmtOk counts only successes (cut lib/MigrationRunner.php:220-231, :252).
- **MG-CA1's codes.** One code for 092's and 093's readings, or a code each? Which of them does MG_CA1_R track?
- **RD6 words the PARTIAL and ledger-fact lead only.**
  - 093 is unseen after 60 s: the next boot applies it, and no reply is affected.
  - The live ledger is unreadable: unknown.
  - Each needs a lead or none (S107:8503-8507 had unk, mg, ctl, dat and log).
- **MG-CA2's trim note** asserts "071_dpo_payments.sql's checksum WARNING is logged on every boot" (S107:8490, :8493). That is a 30 Nov production fact. QF-G2's 071 note still says so (S108:8645-8650). Is it carried as is?
- **wa_price_hi in lkrows' never-fall tables** (S108:7311-7313)? The cut map adds it with "holds 0 rows" (cut-map-deploy.json after_copy_add[0]). RD5 is silent. Is a check that 093 stays unused (wa_price_hi 0 rows, lead_ask_at all NULL) after the copy wanted?
- **neg093's planted shape.** Which columns to leave out? Should the reset try ALTER TABLE … DROP COLUMN lead_ask_at, or leave it, as the cut map proposes, measured on the container's SQLite in the rehearsal (cut-map-deploy.json stage_a_add[1])?

## partSA — stage A's readings: v10, StaffJobsGate, the archived plans and the rows kept for later checks; SA-G1 becomes a capitals note (RD11); SA-CA1; QF-N5

Abbreviations: S108 is scripts/deploy-5.18.108.sh as committed in 309111b (sha256 e0851a10…, 16,463 lines, identical to the working tree). "d8aa5ce <path>" is the cut's plugin tree and "3767406 <path>" is the base's.

**What it did for 5.18.108.**
- **Where it came from.** It carried 5.18.107's SA, whose edits were spent, and re-pointed it by root docs/77 §QF.15.3 QD15, QD17, QD18, QD19 and QD34 (partSA.py:1-32).
- **QD17, the settings text.** It read v10's prefix from scripts/assistant-text-v10.sh, checked it against the source's SA_TXT_V9 and against QD17's sentence in docs/77 (partSA.py:321-332).
- **QD15, the burst code.** It asserted lib/BurstMerge.php and tools/sales_followup.php identical at 771a3c1 and the pin, and that the worker's diff names no burst line (partSA.py:335-341).
- **QD18, what the readings load.** It asserted, at the pin, everything the sa and sx modes load (partSA.py:344-388):
  - PluginConfig::read;
  - FeeProducts::split and ::uganda, with the archived skip before the quote_fees_enabled return;
  - PublicPriceFeed::build;
  - DishNetTools, "not in the delta";
  - the 10-minute cache and max-age=300 in prices.php and shop.php;
  - ShopCatalogue;
  - ConnectionQuote's kit plans.
- **QD18, the kits.** It read SA_KITS from the pin's catalogue and required it equal at 771a3c1 (partSA.py:391-398).
- **QD18, the anchors.** It asserted QL-G1's raw-read anchors (partSA.py:401-407).
- **Its edits:**
  - QO_PHP keeps the plugin's own client's service-plan rows, at stage A only, in "$CIH_BASE/sa-plans.json" (partSA.py:414-424).
  - The sa mode was rewritten (txt, txtrow, ug, arch, rows, true, trueids, listed, other, otherids, noflag, kitn, kit), and the sx mode was added (partSA.py:426-435, :39-142).
  - QF-N5 counts only with its [master] control (partSA.py:437-440).
  - The SA block: sa_stage; sa_arch with SA-G1's two stops; and sa_after, which is SA-CA1 (partSA.py:442-449, :146-238).
  - qf_stage's comment and call, and stage A's comment and heading (partSA.py:451-470).
  - BD_A left the state file (partSA.py:472-476).
  - SA-CA1 was added in stage R (partSA.py:478-484).
  - partR's two readers were moved to SA_TXT_V10 (partSA.py:486-489).
- **On 18 Dec.** The --check read "SA-G1 no plan archived exactly true", and the deploy read "SA-CA1 no plan archived exactly true" (docs/07-change-control.md:17852, :17863).

**Carried unchanged.**
- **The settings-text and gate readings.** txt= and txtrow= are read against SA_TXT_V10, and ug= over PluginConfig::read (S108:7370, :7372). The v10 note stays a plain note (S108:8261), as RD11 says (docs/81:470).
  - SA_TXT_V10="fb5bf654fb7f" (S108:8248) is the prefix of V10 in scripts/assistant-text-v10.sh:42. The derivation reads it from there and does not type it.
  - partR's two readers keep the name: S108:9035 (a three-argument call, which answers arch=notasked) and S108:9079.
- **The rows' mechanism** (RD11: "no request added", docs/81:470):
  - sarows is in QO_PHP's list of /tmp paths (S108:4014);
  - QO_ROWS keeps the plugin's own client's raw service-plans rows: id, name, archived, isActive, mode 0600 (S108:4792-4806);
  - qo_run passes sarows= only for kind a (S108:5448-5451);
  - the rows' file goes with the run's folder (S108:8246-8247).
- **The kit-plan machinery.**
  - The pin's catalogue is copied to $1/sacat from Git (S108:8255-8256).
  - kitn= and kit= come from the sa mode (S108:7382-7400).
  - SA_KITS: the kit plans are the same set at 3767406 and d8aa5ce, 2 at each, measured with partSA.py:391-397's rule. The derivation re-reads them at the pin.
- **QF-N5, as 5.18.108 left it.** The n5 mode with its master_lines= control (S108:6958-6981) and its note (S108:8632) stay.
  - cron/master.php is not in the 89-file delta and has the same blob at 3767406 and d8aa5ce.
  - master_log() only echoes (d8aa5ce cron/master.php:440-443), so partSA.py:410 still holds.
  - partME.py:238 asserts its slow_jobs line once (S108: 1).
- **Git assertions that hold at d8aa5ce as written** (each measured once):
  - PluginConfig::read's signature;
  - FeeProducts::split's and ::uganda's signatures;
  - the archived line (d8aa5ce lib/FeeProducts.php:75) before the quote_fees_enabled return (:87);
  - PublicPriceFeed::build's five lines, the archived skip among them (d8aa5ce lib/PublicPriceFeed.php:47);
  - DishNetTools' four lines (mapServicePlan :374, the isActive rule :449, '_raw', the 60-second ttl);
  - the cache lines and max-age=300 in prices.php and shop.php, neither of which is in the delta;
  - ShopCatalogue's four lines and ConnectionQuote's three.
- **The vault putenv list** with 'sa' and 'sx' (S108:6404).
- **The keep list's SA lines.** 'bot_custom_instructions' and its comment are at S108:6616-6618. They are partNS's to edit for RD10's eight keys; partSA asserts them after partNS runs (derive108.py:49 order).

**Must change.**
- **Source identity.** The SA_TXT_V9 regex and the docs/77 QD17 count must become:
  - the source's line `SA_TXT_V10="fb5bf654fb7f"; SA_KITS=2; SA_ROWS_F=""; SA_ARCH=""; SA_ARCH_N=""`, once;
  - its prefix equal to V10[:12] in scripts/assistant-text-v10.sh;
  - docs/81's RD11 naming `fb5bf654fb7f`.
  - Why: the source is S108, which holds no SA_TXT_V9 (grep: 0), so partSA.py:321-323 refuses.
  - Evidence: partSA.py:321-332; S108:8248; scripts/assistant-text-v10.sh:41-42; docs/81:470.
- **QD15's burst assertion.** Keep "lib/BurstMerge.php the same blob" and the worker check. Replace `same("tools/sales_followup.php")` with "no +/- line of its 3767406→pin diff names burst".
  - Why: tools/sales_followup.php differs at the cut, so partSA.py:336-337 raises. The difference is only 8 added sf_show lines (Parts E, V and U shown off), and none names burst.
  - The no-drain rollback is still true for 5.18.109 (RD21, "as rb108"):
    - BurstMerge.php has the same blob at 3767406 and d8aa5ce;
    - BurstMerge:: appears 12 times in workers/AiReplyWorker.php at both;
    - no +/- line of the worker's diff names burst.
  - Evidence: partSA.py:335-341; the numstat for tools/sales_followup.php is 8/0; d8aa5ce tools/sales_followup.php:863-870; docs/81:480.
- **FeeProducts' once-check.** `        if (!self::uganda($config, $dataDir)) return $data;` now reads 2. It must be asserted inside split()'s body (between `public static function split(` and `public static function withhold(`), or counted at 2.
  - Why: 5.18.109's withhold() repeats the line, so partSA.py:352 raises.
  - Evidence: d8aa5ce lib/FeeProducts.php:65 and :117; partSA.py:350-355.
- **DishNetTools' "not in the delta" assertion goes.** Assert instead that its four lines are once at both 3767406 and the pin, and that its diff removes no line.
  - Why: lib/DishNetTools.php is M in 5.18.109 (numstat 47/0: the new liveServices and strictServiceRows for Parts E and V), so partSA.py:365-366 raises. mapServicePlan and getProducts are untouched.
  - Evidence: partSA.py:365-371; d8aa5ce lib/DishNetTools.php:188 (liveServices), :374, :449; git diff --numstat 3767406 d8aa5ce.
- **SA-G1's refusal becomes a capitals note (RD11).** Both stops become `note` in capitals, by id and never by name:
  - the "NOT ESTABLISHED" case, where the kits' control does not hold;
  - the case of an archived plan a kit names.
  - The note says that Part Q already refuses that kit's quotation under the live 3767406 and that the copy changes nothing there. The two ok lines lose "stay in the assistant's list after the copy" and "keeps its plans after the copy".
  - The derivation asserts `NO-GO (SA-G1)` is gone.
  - Why: "the archived-plan skip is live under 3767406, so a 5.18.109 copy changes nothing there" (docs/81:470). The two skip lines are identical at 3767406 and d8aa5ce (lib/FeeProducts.php:75; lib/PublicPriceFeed.php:47, each once at both).
  - Evidence: S108:8286-8289; partSA.py:208-211, :498; wip/build-5.18.109/cut-map-deploy.json stage_a_drop[2].
- **The archived-plan notes are false for 5.18.109.** The notes say "$EXPECTED_VERSION's skip … from the copy" and "$EXPECTED_VERSION leaves every one out … which the website reads up to 10 minutes later". The live baseline already does both, so they must say the plans are already out under $BASELINE_VERSION and 5.18.109 keeps that.
  - Also: "$li of them in the assistant's plan list today ($BASELINE_VERSION leaves out only isActive false)" is false when BASELINE_VERSION is 5.18.108. Retire listed= or re-label it as 5.18.107's rule.
  - Why: 3767406 already leaves out archived-true plans on Uganda (3767406 lib/FeeProducts.php and lib/PublicPriceFeed.php, the same lines).
  - Evidence: S108:8283-8284, :7351, :7393, :7399; partSA.py:88, :94, :205-206.
- **Citations of §QF.16 in SA's printed lines.** Three lines print "root docs/77 §QF.16, before the deploy, step 1" and "THE OWNER DECIDES BEFORE THE SWITCH-ON'S PLAN STEP". They must cite 5.18.109's steps (RD22) or N-QF13 alone.
  - Why: RD22 says "§QF.16 is never printed" (docs/81:481), and docs/80:448-449 says "It never prints docs/77 §QF.16". partZ or keepcheck for 5.18.109 may refuse the text.
  - Evidence: S108:8277, :8285, :8288.
- **The StaffJobsGate note's wording.** "the gate every $EXPECTED_VERSION part needs, the archived plans' skip among them" and "EVERY $EXPECTED_VERSION PART IS GATED ON IT" must name the parts gated on it: E, U, FW's withhold and strip, and O15.
  - Why: Part V is gated by NotifyGate::REMINDERS, not StaffJobsGate. E and U use StaffJobsGate. FW and O15 use it through FeeProducts::uganda, and the strip through cron/followup_run.php's $ugRun.
  - Evidence: S108:8263-8264; d8aa5ce cron/customer_reminders.php:33; lib/WinBack.php (no StaffJobsGate); lib/ExistingCustomer.php:56-61; lib/CustomerStanding.php:28-35; lib/FeeProducts.php:215-218; cron/followup_run.php:92.
- **SA-CA1's sx mode, if SA-CA1 stays.** Add 'ai_plan_exclude_ids' to the in-memory unset beside Part QF's two switches, and to the mode's comment ("the rule with no switch, alone"). The derivation asserts that the pin's split() and build() read it there.
  - Why: under RD10 the copies carry ai_plan_exclude_ids as live (docs/81:469). 5.18.109's split() and build() drop its ids (d8aa5ce lib/FeeProducts.php:85; lib/PublicPriceFeed.php:42, :48). After the owner's O15 step (RD22: `set_config ai_plan_exclude_ids 10,12`, docs/81:481), a --redeploy would read "does not leave out exactly the plans stage A read archived" (S108:8314).
  - Evidence: S108:7423, :7407-7411; partSA.py:118.
- **SA-CA1's texts.** These lines name a change at 5.18.109's copy that does not happen for archived plans: the --after-only note's "The website reads the change up to 10 minutes after the copy", and the ok line's "the website up to 10 minutes after the copy". SA-CA1 is now a regression check on code 5.18.109 changes. Recount partSA.py:499's ("public_prices_cache.json; browsers max-age=300", 4) after the rewording; S108 holds 4 now.
  - Evidence: S108:8300, :8313, :8238, :8284; cut-map-deploy.json after_copy_keep[2].
- **Re-anchor on 5.18.108's own text.** 5.18.108's edits are not re-run, so every SA anchor below exists in S108 as the text its edits wrote:
  - "sarows" in the /tmp list (S108:4014);
  - QO_ROWS, "kept for SA and SA-CA1" (S108:4792-4806);
  - qo_run's comment and its sarows= argument (S108:5448-5451);
  - the putenv list (S108:6404);
  - the n5 mode (S108:6958-6981), asserted and not edited;
  - the sa mode, "sa ROOT DIR V10 [ROWS CATROOT] — 5.18.107 …; 5.18.108 …" (S108:7344), bounded by `case 'sx':` (S108:7407);
  - the sx mode, bounded by `case 'rbn':` (S108:7449);
  - the SA block: head S108:8224, body through sa_after's end, bounded by the ME head at S108:8317;
  - qf_stage's comment, "SA and SA-G1 … SA-G1 since 5.18.108" (S108:8574-8576);
  - QF-N5's note (S108:8632);
  - the sa_stage call, "SA-G1 refuses where one is a kit's plan" (S108:8634);
  - stage A's comment, "SA-G1 refuses where one of them is a kit's plan" (S108:13762-13768), and its heading "5.18.108's NS-G1 and SA-G1" (S108:13770);
  - stage R's SA-CA1 comment, heading and call (S108:15483-15488).
  - The SA block's own lines also name 5.18.108's facts and must be rewritten:
    - "one refusal, SA-G1" (S108:8226);
    - "QD15 — 771a3c1 runs the same burst code" (S108:8227);
    - "the gate every 5.18.108 part needs" (S108:8231);
    - "5.18.108 leaves them out" (S108:8235-8236);
    - "SA-G1 … is NO-GO" (S108:8240-8244);
    - "SA-G1 (a refusal: nothing changed)" (S108:8249-8250);
    - sa_arch's comment (S108:8272).
  - The stage-A comment and heading are shared with partMG (093's two MG-G1 states, RD5), partNS (RD7, RD8) and the new FW and EVU parts.
- **The results block.** Its counts become 5.18.109's, re-measured after the edits:
  - SA_TXT_V10 is 5 in S108;
  - QO, ROWS and sx are each 1.
  - The mustnot list gains 5.18.108's phrases: "NO-GO (SA-G1)", "one refusal, SA-G1", "771a3c1", "the gate every 5.18.108 part needs", "($BASELINE_VERSION leaves out only isActive false)", "root docs/77 §QF.16, before the deploy".
  - Evidence: partSA.py:492-509.

**Retires.**
- **5.18.108's edits themselves**, all spent: the QO edits, the sa-mode replacement, N5_OLD → N5_NEW, the SA block replacement, the qf_stage and stage-A edits, the BD_A state-file removal, the stage-R insert, and the partR reader re-points.
  - Why: their anchors (5.18.107's text) are not in S108. For example, `case 'sa':     // sa ROOT DIR V9` and SA_HEAD_107 are absent.
  - Evidence: partSA.py:414-489; S108:7344, :8224.
- **The BD_A and sa_bd location assertions.**
  - Why: S108 holds neither (grep: 0 and 0), because partR and partH retired them in 5.18.108, so partSA.py:513-519 would refuse. A plain mustnot over the whole text replaces them.
  - Evidence: partSA.py:510-519.
- **SA-G1 as a refusal**, together with its harness pins.
  - Why: RD11 (docs/81:470).
  - Evidence: S108:8287-8288; scripts/harness/deploy-5.18.108/rehearse.sh:409-410 pin both NO-GO texts.
- **listed=**, if not re-labelled.
  - Why: it measures 5.18.107's isActive rule, which the live baseline no longer applies alone.
  - Evidence: S108:7393, :7399.

**Added for 5.18.109.**
- **The ground of RD11, asserted from Git.** Each archived-skip line must appear once at 3767406 and once at the pin: lib/FeeProducts.php:75 and lib/PublicPriceFeed.php:47. excludePlans comes after the archived rule and before QF's return (d8aa5ce lib/FeeProducts.php:75 < :85 < :87).
  - Why: "a 5.18.109 copy changes nothing there" must be proved, not stated.
- **The rows' new consumers, named in the QO_ROWS and qo_run comments**: SA, SA-CA1, FW-CA1 and O15-CA1 (RD11).
  - Why: SA_ROWS_F is set only once the archived counts parse (S108:8281-8282). The other parts must treat an empty SA_ROWS_F as "not read".

**Questions.**
- **Does SA-CA1 stay?** The cut map keeps it as a regression check (cut-map-deploy.json after_copy_keep[2]). RD11 and RD15 do not mention it (docs/81:470, :474). If it stays, the sx change above is required.
- **SA-G1's name as a note.** Keep "SA-G1", or rename it to a note label? partZ's NAMES_LINE and NEW_CODES list it (partZ.py:94, :120). The summary prints "SA-G1 and SA-CA1 are $EXPECTED_VERSION's own" (S108:16006), which is false under 5.18.109. The header calls it "a NO-GO until the owner decides" (S108:137-141), which is partH's under RD23.
- **FW-CA1's product rows.**
  - FW-CA1 runs "on stage A's own product rows, with no uCRM request" (docs/80:432-436), but QO_ROWS keeps only `$ok2 === "s"` (service-plan) rows (S108:4796).
  - Which part extends QO_ROWS to the `"p"` rows, and with which fields? A product price is an amount, and RD24 says never to print or pin one (docs/81:483).
  - A further trap: through ICODE_R, FW-CA1 would find no catalogue. icode_build copies no assets/ (S108:12040-12043), and ShopCatalogue::load treats a missing file as no items (d8aa5ce lib/ShopCatalogue.php:28), so withheldNameKeys() is empty. SA solves the same problem by copying the pin's catalogue into $1/sacat (S108:8255-8256).
- **RD13 and RD14: SA or a new part?**
  - RD13 counts win-back claims and win-back rows in wa_auto_sends on QF-G1's copy (docs/81:472).
  - RD14 notes followup_auto_send (docs/81:473), which is already in the copies' $n1 (S108:6612).
  - Both are stage-A readings on QF-G1's copy, the sa mode's shape. The cut map names a new EVU part, and §R.6 does not assign them.
- **O15's ids at stage A.** Should SA note, from the same rows and with no request, that ids 10 and 12 (owner-decisions.md:62-66) are present and not archived before RD22 prints `set_config ai_plan_exclude_ids 10,12`?
- **The rehearsal's SA pins.** scripts/harness/deploy-5.18.108/rehearse.sh:287-289, :343-350, :408-415 pin SA's 5.18.108 texts. The 5.18.109 rehearsal (RD25, docs/81:484) lists no SA scenario.

## partME — after the copy: ME-CA1 (four follow-up jobs) and ME-CA2 (ai_reply, inbound_mail), RD18

**What it did for 5.18.108.**
- **What was carried.** It carried ME-CA1 as it was: MS_PHP, the poll and its bound, ME_JOBS, and the NOT YET state.
- **Master and the four jobs.** It asserted:
  - cron/master.php the same file at 771a3c1 and the pin;
  - its six strings, the -1 entry, last_run twice, their order, and the intervals 600/600/600/300;
  - master_log() only echoes and master names no plugin.log;
  - lib/FollowUpPolicy.php and cron/followup_run.php are in the delta, and each of the four follow-up scripts loads FollowUpPolicy once.
  - Evidence: partME.py:131-159.
- **QD20, ME-CA2.** It set ME-CA2 to ai_reply and inbound_mail, each with its script in master's table and its require chain to the changed brain. It retired 5.18.107's seven, asserting that of their files 5.18.108 changed only the worker's (partME.py:162-176).
- **QD20, the plugin.log half.** It retired ME_PHP, me_php, me_log and ME_LOG*, and made me_clause a fixed clause.
- **Its edits** (partME.py:179-221): the block's head, the ME-CA1 paragraph, the caught-error and ME-CA2 paragraphs, ME2_JOBS, me_ca2 with each entry on its own line, three lines of me_ca1, and stage R's heading.
- **On 18 Dec.** In the deploy, ME-CA2's two returned (68 ms and 213 ms). In --after-only, ME-CA1 read PASS (docs/07-change-control.md:17866-17872).

**Carried unchanged.**
- **The bash, all of it:**
  - MS_PHP (S108:8360-8389), me_sched, me_entry, me_entries, me_judge, me_after_poll, me_clause (S108:8446), me_say, me_ca2 (S108:8474-8492) and me_ca1 (S108:8496-8519);
  - ME_JOBS (S108:8390);
  - ME2_JOBS="ai_reply inbound_mail" (S108:8391), which is RD18's list (docs/81:477);
  - the NOT YET state.
  - me_ca2's reasons use $EXPECTED_VERSION, and they hold for 5.18.109: workers/AiReplyWorker.php (402/6) and lib/DishNetAiBrain.php (69/11) are both M in the delta.
- **Master's assertions hold at d8aa5ce as written** (measured):
  - the same blob at 3767406 and d8aa5ce;
  - the six strings once each, -1 once, last_run twice;
  - the intervals (d8aa5ce cron/master.php:238-241);
  - MASTER_LOG once (:440-443), with no plugin.log and no PluginLog.
- **ME-CA1's ground** (RD18: "followup_run.php changes"). lib/FollowUpPolicy.php (50/1) and cron/followup_run.php (2/1) are M. Each of the four scripts loads FollowUpPolicy once (measured 1, 1, 1, 1; d8aa5ce cron/followup_run.php:32).
- **ME-CA2's chains, at the pin:**
  - master's table: inbound_mail at d8aa5ce cron/master.php:165, ai_reply at :194;
  - run_worker.php:27 requires the worker;
  - workers/AiReplyWorker.php:57 requires the brain;
  - cron/inbound_mail.php:27 requires the brain.
- **COPY_AT.** It is read from COPY_MARK, which RD2 keeps as workers/AiReplyWorker.php: in the delta and present at 3767406 (docs/81:461).
- **The generic straddle note** (S108, in me_say).

**Must change.**
- **The version guard.** ("5.18.107","5.18.108") and base "771a3c1" become ("5.18.108","5.18.109") and "3767406".
  - Evidence: partME.py:126-127.
- **The retirement assertion `moved == ["workers/AiReplyWorker.php"]` goes.**
  - Why: two of 5.18.107's ME-CA2 files are in 5.18.109's delta, lib/WinBack.php and workers/AiReplyWorker.php, so partME.py:174-176 raises. The assertion was 5.18.108's reason for retiring the seven; nothing retires now.
  - Evidence: partME.py:40-43, :173-176; git diff --name-status 3767406 d8aa5ce.
- **Re-anchor on 5.18.108's own text.** Its edits are not re-run, so each anchor exists in S108 as 5.18.108 wrote it:
  - **The head line** (S108:8317, 121 characters): "# ── 5.18.108: master's own record after the copy (ME-CA1 carried; ME-CA2's two, root docs/77 §QF.15.3 QD20) ──…". Rebuild it to the same length with a 5.18.109 prefix citing docs/81 §R.6.3 RD18, under partME.py:179-181's rule.
  - **The ME-CA1 paragraph** (S108:8324-8327): "lib/FollowUpPolicy.php, which 5.18.108 changes, as it changes cron/followup_run.php; cron/master.php is the same file at 771a3c1 and at the pin" becomes 5.18.109 and 3767406.
  - **The caught-error and ME-CA2 paragraphs** (S108:8343-8354):
    - "derive108.py asserts it at the pin" becomes derive109.py;
    - "which 5.18.108 changes" becomes 5.18.109;
    - "Every other entry that may load a file 5.18.108 changes" becomes 5.18.109;
    - "a death 5.18.108 did not cause" becomes 5.18.109;
    - "5.18.107's seven went with their list: of their files, 5.18.108 changes only the worker's" is replaced by "5.18.108's two, carried (RD18)".
  - **ME2_JOBS' comment** (S108:8391): add RD18 beside QD20.
  - **Stage R's heading** (S108:15498-15503): "its two since 5.18.108 (…QD20)" gains RD18. The heading's "ME-CA2 on ai_reply and inbound_mail, $EXPECTED_VERSION's" would print "5.18.109's" for a list carried from 5.18.108.
  - Evidence: partME.py:25-26, :48-51, :54-66, :99-108, :193.
- **The mustnot list** gains 5.18.108's phrases: "which 5.18.108 changes", "at 771a3c1 and at the pin", "derive108.py asserts it", "a death 5.18.108 did not cause", "5.18.107's seven went with their list", "its two since 5.18.108".
  - Evidence: partME.py:241-249.

**Retires.**
- **5.18.108's edits, all spent:**
  - the ME_HEAD_107 substitution, ME_CA1_107, the CAUGHT_107 to MS_COMMENT slice;
  - the ME2_JOBS seven-to-two substitution;
  - ME_LOG*, the me_sched comment, me_log → me_clause, me_ca2 between, me_ca1's three lines;
  - STAGE_R_107.
  - Why: none of their anchors is in S108 (ME_PHP, me_log and ME_LOG each grep 0).
  - Evidence: partME.py:182-221.
- **ME2_107 and its assertion**, for the reason above.
  - Evidence: partME.py:39-43, :173-176.

**Added for 5.18.109.**
- **customer_reminders among the known limits**, named with its reason, if RD18 stands.
  - cron/customer_reminders.php requires lib/WinBack.php (d8aa5ce :24) and runs it (:64).
  - WinBack is M (88/13), and its off path changes from the copy: it returns before any uCRM request when winback_ended_enabled is off (d8aa5ce lib/WinBack.php:45-50, :49), where 5.18.108 read statuses 3 and 5 every day (docs/81:450).
  - Why: the paragraph claims no count of known limits (S108:8352-8353). The one entry whose class it runs changes is the entry a reader would expect to see named.
- **The 5.18.109 straddle example, for the design record.**
  - The worker lazily requires the added lib/ExistingCustomer.php before Part E's switch is known: ecOn() at d8aa5ce workers/AiReplyWorker.php:2885-2888, called at :2952 and :2899. It requires lib/CustomerStanding.php the same way: usOn() at :3181, called at :625.
  - A straddling ai_reply that loaded the new worker before those classes were extracted would fatal whatever the switch.
  - me_say's straddle note covers only ME_JOBS. ai_reply is ME-CA2's, which only fails.

**Questions.**
- **RD18 against 5.18.107's criterion.**
  - 5.18.107 put customer_reminders in ME-CA2 because lib/WinBack.php changed (partME.py:41).
  - 5.18.109 changes WinBack's off path for every run (above), and master runs customer_reminders daily (d8aa5ce cron/master.php:295).
  - RD18 names only ai_reply and inbound_mail (docs/81:477). The design wins. Flagged: add customer_reminders as a third FAIL-only line, or name it as a known limit?
- **Stage R's heading.** Print "$EXPECTED_VERSION's" for a carried list, or "5.18.108's, carried"?

## partL — 5.18.105's masking carried (LM), LM's same-file rule re-pointed (RD18), LM-CA2's reader as 5.18.108 left it

**What it did for 5.18.108.**
- **LM_HUNKS.** It kept LM_HUNKS byte for byte: 39 entries over 21 files, LM_LN_N=35, control 994d660. It recomputed the list from Git (994d660 → 7835906) and asserted it equal (partL.py:328-342).
- **QD21's same-file rule:**
  - webhook.php was the one LM file in the delta: its loader and LN-16 to LN-23, 9 entries, masked at both commits, with no masked line removed (partL.py:344-361);
  - evo_webhook.php and cron/wa_watchdog.php went back to the kept list;
  - the other 20 and lib/SalesFollowupChecks.php are kept by sha256;
  - no runtime file of the delta holds an old block, and none a masked one outside its own file;
  - delta tests hold blocks as at the base (partL.py:362-386).
- **New log lines.** It read the files that add a log call, webhook.php and the worker. It read webhook.php's 4 whLog() arguments as $event, $changeType and $k (partL.py:388-404).
- **The zone and sink ground.** It asserted the ground for zones and sinks, and that none of those files was in the delta (partL.py:406-426).
- **W2.** It re-read the W2 strings at both commits (partL.py:428-453).
- **Its edits.** It rewrote the header, LM_LN_N's comment, the W2 comment, the baseline-neutral lm_count and lm_expect comments, and LM-RB1's comment (partL.py:455-468). LM-CA2's sinks reader gained received_at, the plugin's zone through dn_tz(), and a positive control (partL.py:470-489).
- **On 18 Dec.** LM-G1 and LM-G2 held, and LM-CA2 could not read the PHP log (docs/07-change-control.md:17852, :17869).

**Carried unchanged.**
- **LM_HUNKS, as code and as list.** LM_N, LM_LN_N and LM_CONTROL_COMMIT are kept (S108:7874-7918). The entries_105 recomputation gives S108's list exactly: measured equal, 39 entries, 21 files.
- **The lm_* functions as code** (S108:8098-8222). lm_count's and lm_expect's comments were made baseline-neutral by 5.18.108 ("$BASELINE_COMMIT's", "at the baseline", S108:8100, :8119), so they need no edit.
- **The W2 reading and its assertion.**
  - Neither evo_webhook.php nor lib/SalesFollowupChecks.php is in the 89-file delta.
  - The precondition line is found once in case 'chase'.
  - Each string is on exactly one line of evo_webhook.php at 3767406 and at d8aa5ce (measured).
- **LM-CA2's sinks reader**, QD21's (S108:7962 onward), and lm_after's note (S108:8181-8211). Its ground holds at d8aa5ce:
  - the zone line comes before webhook.php's require in public.php, and before the include in cron/master.php;
  - the received_at stamp (d8aa5ce webhook.php:155) and quote_wa_log's time stamp are each once at both commits;
  - master runs quote_wa;
  - dn_tz() and PluginLog's " UTC" line are each once;
  - none of lib/timezone.php, cron_quote_wa.php, public.php, cron/master.php or lib/PluginLog.php is in the delta.
- **The delta-wide rules, measured on the 89 files.** No runtime file holds an old or a masked block. No delta test holds any block, tests/log_mask/_lib.php included, though it is M.
- **The result assertions, as text.** These are S108's counts:
  - "$(lm_expect pin)" 5;
  - the received_at keys line 1;
  - "$recs(" 3 and "$lines(" 3;
  - the tz/control echo 1;
  - the "control held" line 1;
  - "lm_after   # LM-CA1" 1.

**Must change.**
- **The version guard.** ("5.18.107","5.18.108") becomes ("5.18.108","5.18.109").
  - Evidence: partL.py:321-322.
- **LM_CHANGED becomes {} and KEPT_BACK becomes ["webhook.php"]** (RD18: "5.18.109 changes none of LM's files, so webhook.php rejoins the kept list", docs/81:477).
  - The header code must handle a zero set:
    - `wf = sorted(LM_CHANGED)[0]` raises IndexError on {};
    - NUM has no 0;
    - the "one run of LNs" check and `ne`/`labels` presume a file.
  - Why: the 21 files ∩ 5.18.109's delta = ∅ (measured), so partL.py:346 passes, but :456-463 fails.
  - webhook.php is in 5.18.108's pinned list at f2b6bd2b… (S108:1544), so it joins the kept list through partA.
  - Evidence: partL.py:39-40, :50, :344-364, :456-463.
- **The header, re-anchored on 5.18.108's text** (S108:7859-7873, partL.py:180-194 as formatted). It currently reads "derive108.py asserts it equal … One of its 21 files is in 5.18.108's delta — webhook.php, its loader and LN-16–LN-23 … at the pin as at 771a3c1 … 5.18.108 adds log lines … webhook.php's four new whLog() lines". It becomes:
  - none of its 21 files is in 5.18.109's delta;
  - all 21, and lib/SalesFollowupChecks.php, are the same at 3767406 and the pin, webhook.php (changed by 5.18.108) among them;
  - no runtime file of the delta holds an old or a masked block;
  - derive109.py asserts it;
  - the log-line sentence below.
  - Evidence: S108:7860-7868.
- **The log-line rule.**
  - LOG_FILES ["webhook.php", "workers/AiReplyWorker.php"] no longer matches: `adds["webhook.php"]` raises KeyError (partL.py:398). N_WHLOG, WHLOG_VARS and calls(…, "whLog") have nothing to read.
  - LOG_ADD (`log\(|error_log|PluginLog`) misses lib/WinBack.php's six added `($this->log)(` lines (d8aa5ce lib/WinBack.php:49, :103 among them).
  - Measured on d8aa5ce:
    - as written, LOG_ADD gives {workers/AiReplyWorker.php: 21};
    - widened to `log\)?\(`, it gives {lib/WinBack.php: 6, workers/AiReplyWorker.php: 21}.
  - The header must not say "no number". WinBack's new skip line names `client #{$clientId}`, as its existing held and sent lines already did (3767406 lib/WinBack.php:71, :78). The design says no phone, no name and no client id for Part E's lines, and no phone and no name for Part V's count line.
  - Evidence: partL.py:46-49, :388-404; docs/81:3401-3402, :3788-3789, :4191.
- **LM_LN_N's comment** (S108:7917, 5.18.108's LNN_108): "kept so by 5.18.106, 5.18.107 and 5.18.108" gains 5.18.109.
  - Evidence: partL.py:196, :464.
- **The W2 comment** (S108:7924-7925, 5.18.108's W2_108): "derive107.py, derive108.py — at 771a3c1 and the pin; 5.18.108 changes neither…" gains derive109.py, 3767406 and "5.18.109 changes neither".
  - Evidence: partL.py:199-201, :465.
- **LM-RB1's comment** (S108:8213-8216, 5.18.108's RB1_108): "as in 5.18.106 and 5.18.107 (…; root docs/77 §QF.15.3 QD21)" gains 5.18.108 and RD18. "(RB108)" is partR's to rename.
  - Evidence: partL.py:206-214, :468.
- **The region's mustnot list** becomes 5.18.108's phrases: "derive108.py asserts it equal", "5.18.108's delta", "One of its 21 files", "771a3c1", "whLog()", "kept so by 5.18.106, 5.18.107 and 5.18.108\n", "5.18.108 changes neither", "5.18.108 adds log lines".
  - Evidence: partL.py:502-508.
- **Cross-part literals outside the LM region.** These are not partL's, but they name 771a3c1 under a 3767406 baseline:
  - lm_rb1's call comment "under 771a3c1" (S108:9186, partR's);
  - lm_stage's call-site comment "in 771a3c1 and as installed" (S108:13772-13773, partT's, per partL.py:31-32).

**Retires.**
- **5.18.108's edits, all spent:** HEAD_107, LNN_107, W2_107, LMC_107, LME_107, RB1_107, and the sinks-mode substitutions (WHEN_107, KEYS_107, the two loops, OUT_107, ECHO_107, LOCAL_107, NOTE_107).
  - Why: their anchors are 5.18.107's text and are absent from S108. For example, "strtotime(" in the LM region and the 5.18.107 header are gone.
  - Evidence: partL.py:170-313, :461-489.
- **webhook.php's same-file checks**: masked at both commits, no masked line removed.
  - Why: webhook.php is not in 5.18.109's delta.
  - Evidence: partL.py:348-361.
- **The whLog() argument reading.**
  - Why: as above.
  - Evidence: partL.py:48-49, :398-404.

**Added for 5.18.109.**
- **The header's "None of its 21 files" form**, with every count read off Git: 21 files, 39 entries, and the log files and their call counts.
- **The interpolations of the added log calls, read off Git** as 5.18.108 read whLog()'s. On d8aa5ce:
  - the worker's 21 name "{$convId}" (20 times) and "$convId" (once), "{$odd}", "$live" and "{$why}", plus "$e" only through get_class() and "$refused" only as a condition;
  - WinBack's 6 name self::MAX_PAGES, "{$clientId}" and $c[…] counts.
  - An unexpected variable refuses.
  - Why: the same proof 5.18.108 gave for its new lines, extended to the lines its regex missed.

**Questions.**
- **Widen LOG_ADD,** or keep it and say in the header that WinBack's closure-called lines go unseen? They echo to stdout: d8aa5ce cron/customer_reminders.php:71-74 prints "[customer_reminders]" lines, which master's output carries, not a sink LM-CA2 reads.
- **Whether a uCRM client id in WinBack's new skip line meets the header's claim.** It follows the existing held and sent lines (3767406 lib/WinBack.php:71, :78), and docs/81:4191 speaks only of the count line.
- **RB1's history wording** ("as in 5.18.106, 5.18.107 and 5.18.108"): add it, or leave 5.18.108's sentence as it stands?

## partR — the rollback: rb_pre108 → rb_pre109 (RD19), the tax-text classes (RD19, RD24), the rollback statement (RD20), rb108 → rb109 (RD21), pb_tool/pb_para, V1, RB_NOTHING, the RB section's comments

Abbreviations used below:
- S108 = scripts/deploy-5.18.108.sh as committed in 309111b. It has 16,463 lines and sha256 e0851a10aeb3714d…; both were measured.
- S107 = scripts/deploy-5.18.107.sh.
- pin = d8aa5ce (cut 1). base = 3767406.
- Every path below is under dishnet-hybrid-sudan/ unless it says otherwise.

**What it did for 5.18.108.**

It replaced 5.18.107's RB block whole, for a rollback to 771a3c1. The block runs from `# ── 5.18.107: the rollback writes nothing; §K's drain before it` to Part V's header (partR.py:34-35, :577-661).

Retired:
- the §K drain (RBSW_PHP, rb_switch, rb_drain, rb_bd_*, pb_ready, RB_DRAIN, BD_A);
- RB-X;
- K's and Q's off commands.

These rest on Git assertions that the burst code is 771a3c1's byte for byte at the pin (partR.py:508-519).

Added:
- RBQW_PHP, rb_qw, rb_qw_say and rb_qw_interim (:76-120): the three tax texts, one word per key, against QF-O12's interim sha prefix bd5a8cbf75be, plus the YES hours.
- rb_kq's F3 verdict (:598-608): a place not read is never "off".
- rb_qf_at and rb_qf_caps.
- rb_pre108 (:141-216), in this order:
  1. LK-RB0, byte for byte.
  2. QF's off pair in capitals.
  3. The tax texts, with QD25's restore (QF_RESTORE_CMD).
  4. The v10 note.
  5. The open YES windows (the rbn mode, repurposed).
  6. The plans after §QF.16 step 2 (QD30).
- rb108 (:218-277, :626-650): rb107 without RB-X and the drain. It reads the QF switches again with the git-archive repair, and the tax texts again with the restore.
- pb_tool narrowed to tools/set_config.php, and pb_para (:279-333).
- The rbn mode (:335-367, :664).

It rewrote:
- the four "what stays / what comes back" texts: MODE_NOTE :370-393, RB_LAST :394-406, MEANS_NEW :407-416, and SUM_NEW :425-476 (QD32, QD27, QD30);
- V1 (:724-747);
- the typed rollback (:711-722);
- R7's references (:682-689);
- the RB-section comments with Git counts (:753-787);
- the small re-points (:666-709).

The Git assertions it made:
- **QD14** (:521-535): set_config is in the delta, and 771a3c1's set_config names neither QF key.
- **"What comes back"** (:537-550): the off branch of threadText, isActive only at the base, and the pin's archived skip.
- **QD29** (:552-558).
- **QD17 and QD25** (:560-575).

The result checks are at :811-856.

**Carried unchanged.**
- **Nothing written, nothing refused.** The rollback writes nothing and nothing refuses it: no switch tool, no set_config, no off-hook and no key, in --rollback and in V1.
  - Evidence: S108:8896-8911, :14009-14010; docs/81 §R.6.4 (:487-492).
- **do_rollback, PUTBACK_CMD and the put-back sites.** At every site the paragraph comes first, then PUTBACK_CMD alone. Counted in S108: `$(pb_para pre)` ×4; deploy, rb, v1 and sum ×1 each.
- **LK-RB0 byte for byte**, S108:9021-9037. It runs from `  cih_main || note "LK-RB0 the run's folder` (keepcheck's RB0 anchor, keepcheck108.py:1198-1200) up to `  # 1 — Part QF's two switches` (S108:9038).
  - Only `(RB108 judges \"never fell\" against them)` (S108:9031) changes, to RB109.
  - SA_TXT_V10 is already in it (S108:9035), so partR.py:617-621's v9→v10 replacement must assert the (0, 1) case and not edit.
- **rb_kq as 5.18.108 left it** (S108:8957-8964), F3 line included. That line was created by 5.18.108's edit. Carry it as text; partR.py:600-608's `_kq_old` anchor no longer exists.
- **rb_qf_at** (S108:8965-8967). It reads any key's places from ns=.
- **RB_NOTHING and rb108's other readings**, re-pointed to 3767406 (RD21):
  - RB_NOTHING (S108:9104-9111, :14012);
  - the master check, LK-RB1 (keys, show through P3B_BASE, rows through lk_rows_judge), lm_rb1, vn_rb_after, of_rb_after and ac_rb_after (S108:9112-9143, :9186-9189).
- **LK-RB1's show comparison still holds.** tools/sales_followup.php changes in a single hunk, three `  5.18.109 E/V/U …` lines in sf_show (`git diff 3767406 d8aa5ce`, @@ -860,6 +860,14). lk_show_lines' filter `^  (1b agent-cc|[0-9]+ [a-z-]+)…` (S108:7641) cannot match a line starting `5.18.109` (the regex needs a space after the digits).
- **The rbn mode** (S108:7449ff., 5.18.108's own text) is kept for RD20's QD29 count.
  - Measured: the YES facts hold once each in the pin's workers/AiReplyWorker.php and in the base's.
  - lib/VoiceAck.php, lib/UtcClock.php, lib/QuoteYes.php and lib/PaymentClaim.php are identical at 3767406 and d8aa5ce.
- **RBQW_PHP's reading shape** is kept: the pin's PluginConfig::read over the LIVE root and data, one word per key and never a value, and yh/yhs. lib/PluginConfig.php is identical at both commits. Only the classes change (Must change).
- **pb_tool on tools/set_config.php alone** (S108:9196-9204), and pb_word (S108:9205). tools/set_config.php is in 5.18.109's delta (M), so both PIN_SHA256S and PREV_CHANGED_SHA256S hold it.
- **The capitals-then-commands form** (S108:9046-9060), with "It prints the line "  KEY = 0"…". Both trees print that line: 3767406 tools/set_config.php:749, d8aa5ce :820.
- **The "commands write k and s only" note** for a switch on in p or d (S108:9047, :9150).
- **QD15, no drain.**
  - lib/BurstMerge.php, lib/SalesFollowupLadder.php and lib/PluginConfig.php are identical at 3767406 and d8aa5ce.
  - The worker's W.1 region is identical: BURST_HEAD once at each, 141 lines. So are its 40 lines naming "burst" (measured).
- **Item 3, the settings text** (S108:9077-9081). `$BASELINE_VERSION's own` now reads "5.18.108's own", which is exactly RD20 ("v10 is 5.18.108's own"); RD11 keeps it a reading.
- **The ROLLBACK prompt line** (S108:14004), do_rollback's stops (S108:14011), and QD27's sentence (S108:16450).
- **prices.php** is identical at both commits, and the cache strings partR.py:547-550 asserts hold at both (measured 1/1). RD20 needs it for "the feed within its 10-minute cache".

**Must change.**
- **Re-anchor on S108; 5.18.108's edits are not re-run.**
  - Anchors that 5.18.108's own edits created, now text in S108:
    - OLD_HEAD, the 5.18.108 header (S108:8896);
    - the twelve functions RB_FUNCS_108 = {rb_qw, rb_qw_say, rb_qw_interim, rb_kq, rb_qf_at, rb_qf_caps, owner_cmds, rb_pre108, rb108, pb_tool, pb_word, pb_para}, measured as the functions defined between S108:8896 and :9246;
    - RBQW_PHP (S108:8920, once), QF_INTERIM_SHA (S108:8913) and RB_PRE_SAY/RB_PRE_QW (S108:8912);
    - owner_cmds, 5.18.108's form (S108:8983-9003), carried byte for byte for partDV;
    - rb_pre108's items 1–5 (S108:9038, :9063, :9077, :9082, :9092);
    - rb108's QF and tax blocks (S108:9144-9185);
    - the `under 771a3c1` comments (S108:9186-9189);
    - the rbn mode (S108:7449);
    - MODE_NOTE (S108:12993), RB_LAST (S108:15957), the MEANS segment of S108:16077, the summary comment (S108:16385-16400) and SUM_NEW (S108:16406-16458);
    - V1: the comment (S108:14033-14043), the headline (S108:14044), the rb108 call (S108:14048) and the stop (S108:14049);
    - S108:14003, the prompt default `${RB_PRE_SAY:-the Part QF switches not read}` (S108:14004), S108:14009-14010 and :14012;
    - the RB comments carrying 5.18.108's literal counts 41/492/11/8 (S108:15514-15517, :15699-15703);
    - the RB files line `— three classes nothing in $BASELINE_COMMIT requires (FeeProducts, PaymentClaim, QuoteYes) and the release's tests —` (S108:15719);
    - RB108's call comment (S108:15952-15956);
    - cih_main's comment (S108:3251), lk_rows_judge's (S108:7778), LK_AO_LINE's (S108:7839) and lm_rb1's (S108:8213);
    - --clear-switches (S108:1868-1869) and QF's comment (S108:6385);
    - R7's header (S108:12161) and db_judge's RB clause `(root docs/77 §QF.15.3 QD5, QD14)` (S108:12186);
    - PUTBACK_HAZARD's comment (S108:12431-12435) and P3B_PIN's comment (S108:12468).
  - The old counts 41/492/11/8 must be taken from partA's read of the source's own lists (PREV_CHANGED_N=41 S108:1500, PREV_KEPT_N=492 :1451, PIN_SHA_N=52 :1559), never typed.
  - Why: partR.py:34, :36-37 and :578-589 look for 5.18.107's header and fifteen functions, which S108 no longer holds (docs/81 §R.6.1 :425-441).
  - Evidence: partR.py:34-39, :578-661; S108 lines above.
- **Versions and identities.**
  - partR.py:503-504 becomes (5.18.108, 5.18.109).
  - b7 → 3767406. o7 → 771a3c1, the source's BASELINE_COMMIT (S108:836), taken from ctx and never typed.
  - RB108/rb_pre108/rb108 → RB109/rb_pre109/rb109, and "root docs/77 §QF.15.3 QDn" → "root docs/81 §R.6 RDn" where the 5.18.109 decision governs.
  - Why: every string names the 5.18.108 rollback.
  - Evidence: partR.py:503-504, :627-647; docs/81 :478-480.
- **QD15's Git assertion.** partR.py:509-511 raises at 5.18.109, because tools/sales_followup.php is in the delta. Keep BurstMerge, SalesFollowupLadder and PluginConfig byte-identical. For tools/sales_followup.php, assert instead:
  - its diff has no line naming "burst" (measured 0);
  - its only hunk adds sf_show lines that start `  5.18.109 `, which lk_show_lines excludes.
  - Why: the no-drain claim and LK-RB1's show equality rest on these.
  - Evidence: partR.py:43, :509-511; `git diff 3767406 d8aa5ce -- tools/sales_followup.php`; S108:7641.
- **QD14's set_config assertions become RD19's.**
  - partR.py:526-530 raises: 3767406's set_config manages both QF keys (:161, :164) and holds the off-order refusal (:582).
  - New assertions:
    - **Base:**
      - QF keys `['bool',` once each, the order refusals (:578, :582), the unmanaged refusal (:410) before --clear (:418), the AI SETTINGS heading (:310) and the saved line (:749);
      - the E, V and U keys and ai_plan_exclude_ids absent (0 occurrences each, measured).
    - **Pin:** the five switch keys once each (:163, :166, :178, :192, :195), ai_plan_exclude_ids (:199), the QF order refusals (:606, :610), and no order rule among E, V and U (only :600-612 holds one).
  - Why: pb_para must word QF commands "runs" on either tree, and the E, V and U commands "is refused (unmanaged)" on the base. docs/81 RD8 measured exactly that refusal.
  - Evidence: partR.py:521-535; the two set_config files at base and pin; docs/81 :467, :478.
- **rb_pre109 item 1 (RD19): five switches, not two.**
  - Read rb_kq on LK-RB0 for connection_quote_full_enabled, then quote_fees_enabled, then existing_customer_enabled, winback_ended_enabled and customer_standing_enabled.
  - Print each off command only where that key reads on or unread. Each command alone, with a line of text between, through the installed (5.18.109) set_config, logging in $OUT = /root/dnb-5.18.109.
  - Word the capitals by group:
    - **QF:** 5.18.108 reads both keys and its own set_config can clear them afterwards. They go off before the rollback because 5.18.108's catalogue would quote Support Charges monthly with QF on (docs/80 :449), and a redeploy refuses while one reads on (NS-G1, RD7). The 5.18.108 sentence "ONCE $BASELINE_VERSION'S TOOLS ARE INSTALLED NONE CAN TURN IT OFF" becomes false for QF.
    - **E, V and U:** after the rollback no installed tool can turn them off, and a redeploy refuses while one reads on (RD8).
  - rb_qf_caps (S108:8968-8982) generalises to five keys.
  - RB_PRE_SAY (S108:9041) names the five readings and "K, Q and W.1 kept as they are".
  - The prompt default (S108:14004) becomes e.g. `${RB_PRE_SAY:-the switches not read}`, with no apostrophe (Z19).
  - Why: RD19. 5.18.108's set_config refuses all eight new keys (measured: 0 occurrences at 3767406).
  - Evidence: docs/81 :478, :467; S108:9038-9061, :8968-8982, :14004; base tools/set_config.php:410.
- **rb_pre109 item 2: the tax texts as classes, never a restore** (RD19, RD24; CC-05).
  - Replace RBQW_PHP's sha-prefix word (S108:8920-8941, `'interim' : 'other'`) and rb_qw_interim (S108:8956) with fw-wording.php's kinds, read off Git at dev HEAD and never typed:
    - fw (FW_PLAIN);
    - fw:<n> (FW_RE plus the fw_sentence round trip);
    - amount:<n> (FW_O9_RE = fee-amount.php's FA_RE, plus the fa_sentence round trip);
    - interim (FW_INTERIM, bd5a8cbf75be);
    - legacy (FW_LEGACY_SHA, five forms, none carrying an amount);
    - absent and other;
    - a mixed set named.
  - **One text of interim, amount or fw-with-amount** reads "true under 5.18.108's live block: nothing to restore" (O-PAUSE).
  - **Absent** must not read so. Under 5.18.108 an absent key falls to the base's DEFAULT_NOTE, or FEE_NOTE under quote_fees_enabled, and to DEFAULT_TAX_LINE, which name UCC and put the fee in the kit price. It is a named note.
  - Print no amount; class words only.
  - Drop QF_RESTORE_CMD and its sentences (S108:9063-9076).
  - Assert:
    - FA_RE and FW_RE byte-equal to scripts/fee-amount.php:38 and scripts/fw-wording.php:45-47 at dev HEAD;
    - FW_INTERIM_SHA = 'bd5a8cbf75be' (fw-wording.php:50);
    - no 12-hex prefix of an amount-bearing sentence anywhere in the script.
  - Why: RD24 (no sha prefix of a sentence carrying an amount) and RD19 ("no wording restore is printed"). scripts/qf-wording-restore.sh is retired at HEAD (:27-28, refuses first).
  - Evidence: S108:8913-8956, :9063-9076; scripts/fw-wording.php:43-77; base lib/KitTaxNote.php:30-31, :38-48; base lib/ConnectionQuote.php:44; docs/80 :149-152, :451; owner-decisions.md (O-PAUSE); PLAN.md :216 (CC-05).
- **rb_pre109 item 4, the YES windows note** (S108:9088). "under $BASELINE_VERSION, as under $EXPECTED_VERSION with connection_quote_full_enabled off, a YES … is handed to no one" carried 5.18.107's meaning: 5.18.107 had no YES check.
  - Under 5.18.108 the YES check is the same code: QuoteYes.php and PaymentClaim.php are identical, and the YES facts hold at both commits.
  - Reword: under either release a YES to these is handed over only while connection_quote_full_enabled reads on, and is answered by the model once it is off, as RD19 asks before the rollback.
  - Why: the sentence describes the wrong rollback target.
  - Evidence: S108:9088; the measured equality above; docs/81 :479 (QD29's count kept).
- **rb109's Part QF block after the put-back** (S108:9144-9169). The installed set_config is now 5.18.108's, which manages both QF keys. Where one reads on, print the installed off pair (QF_FULL_OFF_CMD, then QF_FEES_OFF_CMD) and drop QF_*_REPAIR_CMD and its capitals ("CANNOT TURN IT OFF").
  - Why: RD7 ("the git-archive repair for them goes"); cut map rollback item 5.
  - Evidence: docs/81 :466, :480; cut-map-deploy.json "rollback" item 5; base tools/set_config.php:161-164.
- **rb109's tax-text block after the put-back** (S108:9170-9185) prints QF_RESTORE_CMD, which RD19 forbids.
  - Drop the restore.
  - At most, keep a plain note of the class (see Questions).
  - Evidence: docs/81 :478, :480; S108:9182.
- **pb_para (S108:9214-9244).**
  - The key loop (S108:9216-9232, KEY_LOOP) becomes the five keys in RD19's order.
  - QF commands are worded "runs" on a pin or base reading, and "may be refused" on neither.
  - E, V and U are worded as 5.18.108's QF keys were: on a base reading, "is refused (unmanaged)" with the E, V and U repair beside each.
  - The QD25 restore clause (S108:9233-9234) goes, replaced by the class line from RB_PRE_QW.
  - pre: "all five switches' lines print".
  - deploy/v1: QF's two and E, V and U's three read off from stage A to the copy (NS-G1, NS-B1 and RD8's gate).
  - rb: names rb_pre109, and the repair is for E, V and U only.
  - Why: RD19, RD7, RD8.
  - Evidence: S108:9206-9244; partR.py:279-333.
- **pb_tool's comment** (S108:9191-9195): "5.18.107's other three tools files are kept by 5.18.108 and in neither list". At 5.18.109, tools/sales_followup.php is in both lists but decides no printed command.
  - Evidence: the 5.18.109 delta (M tools/sales_followup.php).
- **The "what comes back" Git assertions**, partR.py:537-546, fail at 5.18.109:
  - 3767406's cron/followup_run.php has no `implode(…$thread))` (measured 0);
  - 3767406's PublicPriceFeed holds the archived skip (:39), as does FeeProducts.php:67.

  Replace them with assertions for each RD20 claim:
  - QuoteTaxLine::TEXT differs (base :27 names URA and UCC; pin :34);
  - the pin's FollowUpPolicy::threadText takes $uganda (:46-48), passed by the pin's followup_run.php:132, while the base's (:45, :131) does not;
  - the pin's FeeProducts::withhold (:68, :115) does not exist at the base;
  - planExcludeIds/ai_plan_exclude_ids: 0 non-test occurrences at the base;
  - base WinBack.php:39-40 reads statuses 3 then 5, while the pin's is gated on winback_ended_enabled (:48) and reads status 2 (:62);
  - ExistingCustomer and CustomerStanding are named by no base file, and existing_customer_locks.json is ExistingCustomer::LOCK_FILE (pin :29);
  - no runtime file of either commit reads wa_price_hi or lead_ask_at (pin: SAFETY.md only);
  - the base's MigrationRunner globs `migrations/*.sql` and skips applied files (:180, :202).
  - Why: each claim the statement prints must rest on Git, as partR.py:537-550 did.
- **The four "what stays / what comes back" texts become RD20's statement**, printed alone. They are MODE_NOTE (S108:12993), RB_LAST (S108:15957), the MEANS segment (S108:16077) and the summary paragraph.
  - **What comes back** (FW's list, docs/80 :453):
    - the URA/UCC quotation line on every quotation, the WhatsApp staff summary's line included (CC-17);
    - Support Charges as a one-time HARDWARE item in the assistant, the feed's JSON (within its 10-minute cache), the tools API and the import, unless the product is deleted;
    - the prompt's TAX rule;
    - the "ucc" closings;
    - O15's plans back in the list, the tools API and the feed, with the key kept and unread;
    - Parts E and U ignored (their keys, the lock file and the two classes stay);
    - win-back reading uCRM statuses 3, else 5, daily, whatever winback_ended_enabled says.
  - **What stays:**
    - 093's table, column, ledger row and file;
    - the Knowledge Base rows as refreshed;
    - the owner's acts in uCRM (template clause 2, the standard records, Support Charges kept off), true under 5.18.108;
    - the three tax texts as found, with no restore (O-PAUSE);
    - the fw-wording kept copy (CC-17);
    - v10, 5.18.108's own;
    - K, Q and W.1 as found;
    - QD29's open YES windows count;
    - the QF switches, 5.18.108's own and managed by its set_config;
    - E, V and U's three switches, Part E's four settings and ai_plan_exclude_ids, unread by 5.18.108 and unwritable by its set_config, which block a redeploy (RD8) until the repair.

  Drop from all four texts:
  - "Part QF's two switches and its three settings — inert under …, whose set_config manages none of them";
  - "the three classes";
  - "its quotation without the fee lines or Reply YES … the staff summary counting the monthly fee as one-time … no YES or payment hand-over … the follow-up scan reading whole replies";
  - the archived-plan clauses;
  - QD30;
  - "the three tax texts as they read (QD25's restore puts the kept ones back)";
  - "the uCRM surcharge, plans and archives".
  - Why: those are a rollback to 5.18.107. 5.18.108 has the fee lines, YES and the archived skip of its own.
  - Evidence: partR.py:370-416; docs/81 :479; PLAN.md :234 (CC-17); map-FW.json CC-17; the measurements above.
- **RB_LAST's migration clause** (S108:15957), "applied and removed no migration — $EXPECTED_VERSION adds none —", becomes false.
  - Revive S107:15880's 092 clause for 093: removed no migration; where 093 was absent at this rollback's stage A, the first boot after the put-back applies it, because $BASELINE_COMMIT's runner reads migrations/ by its glob, and RB's database line judges exactly that.
  - It must match partMG's RB db_judge, revived from S107:15773 ("either" where absent at stage A, else "same").
  - db_judge's RB clause (S108:12186) and R7's header (S108:12161) move with it.
  - Why: RD5 and RD20; 5.18.109 adds 093.
  - Evidence: S108:12161, :12186, :15957; S107:15773, :15880; base lib/MigrationRunner.php:180, :202.
- **The RB section's comments and files line** (S108:15514-15517, :15699-15703, :15719) become: 5.18.109's changed N, the kept N, and the 17 added left on disk — two classes nothing in 3767406 requires (ExistingCustomer, CustomerStanding), 093 and 14 tests.
  - The files line uses partMG's MIG109_LAST, in the form S107 used.
  - n_t = n_a − len(LIB_ADDED) − 1.
  - Measured at d8aa5ce, to be re-read off Git by the derivation: 72 changed, 17 added (2 lib, 1 migration, 14 tests). The kept count is partA's.
  - Why: partR.py:754-778's formula has no migration term, and its libs108 text names FeeProducts, PaymentClaim and QuoteYes.
  - Evidence: partR.py:754-778; `git diff --name-status 3767406 d8aa5ce`.
- **The summary's rollback paragraph** (S108:16406-16458) changes in five places:
  - **(a) the fault sentence** (S108:16408-16412). "Switching quote_fees_enabled off too brings back the defect this release ends; both switches go off only before a rollback" is false for 5.18.109: both off is a legitimate longer pause, the live block under FW's sentence. Reword from docs/80 :527-538.
  - **(b) the off commands:** the five, in RD19's order, keyed on LK-AO (S108:16414-16429).
  - **(c)** drop the QD25 restore lines (S108:16430-16431) and the QD30 plans lines (S108:16432-16437).
  - **(d)** "(rb_pre108)/(RB108 …, the three tax texts again, in capitals, with QD25's restore …)" (S108:16438-16449) is reworded for rb_pre109/rb109.
  - **(e)** "K, Q and W.1 … whose burst code is $EXPECTED_VERSION's" claims only the W.1 code. lib/ConnectionQuote.php, Q's reader, is in the delta, so never claim Q's code is the same.
  - Why: RD19, RD20, RD11.
  - Evidence: S108:16408-16458; docs/80 :534-538; delta (M lib/ConnectionQuote.php).
- **V1.**
  - The comment (S108:14033-14043) and the headline (S108:14044) add that E, V and U read off from stage A to the copy (RD8's gate).
  - The comment adds that 093, applied at the copy's first boot, stays, passed over by 5.18.108's runner.
  - rb108 → rb109 (S108:14048) and RB108 → RB109 in the stop (S108:14049).
  - Why: RD8, RD20, RD25 ("V1's automatic rollback with 093 applied").
  - Evidence: S108:14033-14049; docs/81 :467, :484.
- **The product-name guard and partR's other result checks.**
  - partR.py:855-856 refuses "Support Charges" in partR's texts, but RD20 requires it. Lift it for the statement; keep "no amount, no phone number, no person's name" (docs/81 §R.6.4).
  - Re-base the result checks (partR.py:811-856):
    - RB_FUNCS_109 defined once each, and RB_FUNCS_108 − RB_FUNCS_109 gone below the header;
    - rb_pre108, rb108 and RB108 only in partH's names line ("RB108 as RB109");
    - `$(pb_para …)` 4/1/1/1/1;
    - "    rb_pre109   #" ×1, "\nrb109\n" ×1, "then rb109   #" ×1;
    - the five off commands in RD19's order at each site with text between, and the three repairs in E, V, U order;
    - mustnot: QF_RESTORE_CMD, qf-wording-restore, QD25, "un-archive", "§QF.16 step 2", and the QF "CANNOT TURN IT OFF" capitals.
  - `doc.must("rename the old ones back and un-archive them", 2)` (partR.py:826) now becomes 0.
  - Evidence: partR.py:811-856; docs/81 :479, :482 (RD23: no QD30 undo).
- **Comments re-pointed:**
  - cih_main (S108:3251), lk_rows_judge (S108:7778) and lm_rb1 (S108:8213) to RB109;
  - LK_AO_LINE (S108:7839) to "the five switches (RD19)";
  - PUTBACK_HAZARD's comment (S108:12431-12435): five switches, QF worded from either tree, the E, V and U repair, no QD25 restore;
  - P3B_PIN (S108:12468): rb_qw still needs the pin;
  - --clear-switches (S108:1868-1869) and QF's comment (S108:6385), optionally to docs/81 §R.6.4.
  - Evidence: partR.py:666-709.

**Retires.**
- **QF_RESTORE_CMD's uses** at rb_pre108 (S108:9073), rb108 (S108:9182) and pb_para (S108:9234), with QD25's capitals and the "two Knowledge Base rows back" sentences.
  - Why: RD19 (no wording restore), and scripts/qf-wording-restore.sh refuses first at HEAD (:27-28).
  - Evidence: docs/81 :478; docs/80 :152, :451, :536.
- **QF_FULL_REPAIR_CMD/QF_FEES_REPAIR_CMD at rb109 and pb_para** (S108:9156, :9163, :9232).
  - Why: RD7. 5.18.108's set_config manages both keys.
  - Evidence: base tools/set_config.php:161, :164.
- **rb_pre108 item 5 and every QD30 text:** the plans after §QF.16 step 2 and its undo (S108:9092-9093, :16432-16437, and in MODE_NOTE, RB_LAST and MEANS).
  - Why: the archived skip is live under 3767406 (RD11), §QF.16 is never printed and has no QD30 undo (RD22, RD23), and docs/80 :540-541 says the new plans and their undo are gone.
  - Evidence: base lib/FeeProducts.php:67, lib/PublicPriceFeed.php:39.
- **rb_qw_interim and the sha-prefix classification**, and partR.py:561-566's QW_INTERIM-only Git assertion as the classifier's basis. The prefix may stay only as the interim class's value.
- **The Git assertions** partR.py:526-530 (base names neither QF key), :539-541 (threadText implode) and :542-546 (isActive only).
- **"Both switches go off only before a rollback / the defect this release ends"** (S108:16411-16412).

**Added for 5.18.109.**
- **E, V and U in rb_pre109, rb109 and pb_para**, with RD8's repair after the put-back: 5.18.109's set_config from the pin's git archive, through partDV's three repair variables, each alone, E then V then U.
  - The capitals say a redeploy refuses while one reads on, and that the repair writes k and s only.
- **The class reader** shared with FW-G1 (RD12): one PHP constant, fw-wording.php's kinds, FA_RE and FW_RE copied from Git and asserted equal, and the state "one text | mixed | other".
- **Git assertions for each RD20 claim** (listed under Must change).
- **The base's set_config refusing the eight keys** (RD8, RD9), asserted from Git.
- **093's rollback clause**, revived from S107:15880.

**Questions.**
- **RD21 lists only the QF switches after the put-back.** Should rb109 also read E, V and U and print the repair? RD8's reason applies there, and this map recommends yes.
- **ns= must carry the E, V and U keys** with their positive control for rb_kq to read them. S108:6560 holds `$NS` as the two QF keys only. Does partNS-109 extend `$NS`, or add a separate field that rb_kq must take as a parameter?
- **FW's plain sentence held as a value**, not as the default, is true under 5.18.108's live block (docs/80 :149-152). RD19 does not name it, while the cut map's "fw in any form" does. Is it "nothing to restore"?
- **For the absent class** (a 5.18.108 default naming UCC), should rb_pre109 print fw-wording.sh while 5.18.109 serves? RD19 prints no wording command. fw-wording.sh apply accepts all-absent, and is content-gated on 5.18.109's defaults (PLAN.md :208-214).
- **Should rb109 re-read the tax class after the put-back** as a plain note, or drop the reading? RD21 is silent.
- **Which part owns the shared classifier** (FW-G1's stage A or partR)? And is a copied FA_RE/FW_RE acceptable here (CC-05: "reuse … never copy"; the fw-wording harness S13 tolerates asserted copies)?
- **Do faults in Parts E, V and U** get their own remedy sentence in the summary (that part's switch off alone) beside QF's? §R.6 does not say.
- **Differences from the cut map, where RD19 wins and these are flagged:**
  - cut-map-deploy.json rollback item 2 says "nothing else is switched off; E, V and U are inert". RD19 switches them off.
  - Item 3 says "fw-wording.sh --restore runs before the rollback (OQ-3)". RD19 and O-PAUSE print no restore.
- **Cross-part items that must move in the same change:**
  - partZ.py:289-305 (Z3 on rb_pre108/rb108), :465-472 (Z22: the off pair ×3, the repair pair ×2, KEY_LOOP) and :285-287 (Z2: 7 set_config runs);
  - keepcheck108.py:1198-1200 (RB0 in rb_pre108);
  - partT's QCV1_SAY literal "5.18.108 changes nothing of how a web-direct application is quoted" (partT.py:553-554);
  - partMG's RB db_judge rule for 093.

## partDV — the named display variables: the QF off/on pairs carried; QF_RESTORE_CMD and the QF repairs retired; the E/V/U off, repair and on commands; RD22's owner-step commands

**What it did for 5.18.108.** It applied §T.8's rule: one variable per new printed command, each assigned once and expanded only in display text. Its DISPLAY_VARS is the list keepcheck reads.
- It replaced the top-level TOP_107 (the drain's three wrapper commands) with QF_RESTORE_CMD (partDV.py:59-74, :155).
- It rewrote owner_cmds (partDV.py:76-106, :157) to assign six variables:
  - QF_FULL_OFF_CMD and QF_FEES_OFF_CMD (DV_OWNER form, setoff-);
  - QF_FEES_ON_CMD and QF_FULL_ON_CMD (seton-);
  - QF_FULL_REPAIR_CMD and QF_FEES_REPAIR_CMD (REPAIR_RHS: git archive of the pin's lib/, profiles/ and tools/ into the owner's mktemp folder, DN_DATA_DIR and DN_VAULT_FILE, :50-57).
- It asserted from Git (:113-152):
  - set_config's forms, the cut, the saved line and the order refusals;
  - cliDataDir, DN_VAULT_FILE, and saveOverrides writing the KYC file and the store row;
  - the trees;
  - qf-wording-restore.sh's properties.
- Result counts (:160-197): each assigned once; BEFORE_PARTH (RESTORE 3, OFF 3/3, REPAIR 2/2); 6 owner_cmds sites; the off pair full-then-fees at three sites.

**Carried unchanged.**
- **The mechanism and owner_cmds' guard and form:** `[ -n "${DB_OWNER:-}" ] && [ -n "${PDD_IN:-}" ] || return 1`, the DV_OWNER form, the `  AI SETTINGS` cut and `$(LOGW …)`.
  - Evidence: S108:8995-8997; partDV.py:41-47.
- **QF_FULL_OFF_CMD, QF_FEES_OFF_CMD, QF_FEES_ON_CMD and QF_FULL_ON_CMD**, byte for byte (S108:8997-9000). RD19 needs the off pair, and RD22's switch-on needs the on pair. Both trees hold the heading, the saved line and the order refusals (base :310, :749, :578, :582; pin :338, :820, :606, :610).
- **REPAIR_RHS's shape**, re-keyed to E, V and U (RD8: "the shape 5.18.108's script used for QF's keys under 5.18.107"). Its prerequisites still hold at the pin:
  - tools/set_config.php :24 `$root = dirname(__DIR__);` and :34 `$dataDir = cliDataDir($root);`;
  - lib/bootstrap_data.php :138-139;
  - lib/ConfigVault.php :140-141;
  - lib/PluginConfig.php :327, :349;
  - lib, profiles and tools are trees at d8aa5ce;
  - every require in the pin's set_config is under lib/ (:25-26, :44, :474, :510, :537-538, :557, :622, :649, :660, :742-747, :773-781).
- **The rule that a line of text stands between any two printed commands**, and the guard that no command names tax-wording-restore (partDV.py:151-152).

**Must change.**
- **Re-anchor on S108.** TOP_107 and OWNER_CMDS_107 are gone. The anchors are 5.18.108's own text:
  - TOP_108 (S108:7484-7490, QF_RESTORE_CMD at :7490);
  - OWNER_CMDS_108 (S108:8983-9003).
  - Why: 5.18.108's edits are not re-run.
  - Evidence: partDV.py:59-106, :155-157; S108 lines above.
- **The Git assertion at partDV.py:115-117** (`… or k in sb`) raises: the base's set_config manages both QF keys (:161, :164).
  - Assert instead:
    - QF keys once each at both commits;
    - E, V and U once each at the pin (:178, :192, :195) and 0 at the base (measured);
    - ai_plan_exclude_ids at the pin (:199, validated :659-667) and 0 at the base.
  - Evidence: the two set_config files.
- **DISPLAY_VARS, RETIRED_VARS, BEFORE_PARTH, OWNER_CMDS_SITES and the result checks** are re-based on the new sites:
  - QF off pair: rb_pre109, pb_para, the summary and rb109;
  - E, V and U off: rb_pre109, pb_para and the summary;
  - E, V and U repairs: rb109, pb_para and partNS's stage-A RD8 refusal;
  - partH's on commands.
  - The exact counts are read off the result after partNS and partR.
  - keepcheck108.py:40-41 (DISPLAY_VARS), :850-863 (DV_RHS, DV_OWNER and the one-form rule), :869 and :1332-1383 (QF_RESTORE_CMD's weakened copies), and partZ.py:97-102 (DISPLAY_VARS, TOP_DV, REPAIR_SET), :285-287 and :465-472 move in the same change.
  - Evidence: partDV.py:24-38, :160-197.
- **The off-pair site checks** (partDV.py:186-191) become "the five in RD19's order at each site". `"/root/dnb-sales/"` must still not appear in any command (partDV.py:195-197). Each sentence beside a command names $OUT.

**Retires.**
- **QF_RESTORE_CMD** and its top-level assignment (S108:7490), with the assertions on qf-wording-restore.sh (partDV.py:139-149).
  - Why: RD19 prints no restore, and the script is retired at HEAD (scripts/qf-wording-restore.sh:27-28).
- **QF_FULL_REPAIR_CMD and QF_FEES_REPAIR_CMD** (S108:9001-9002).
  - Why: RD7. Base set_config manages both keys.
- **LEFT_FOR_PARTH** (partDV.py:27): 5.18.107's names are already absent from S108. Assert them absent.

**Added for 5.18.109.**
- **E, V and U off**, DV_OWNER form with setoff-<key>: existing_customer_enabled, winback_ended_enabled and customer_standing_enabled at 0 (RD19).
- **E, V and U repairs**, REPAIR_RHS with the key and repair-<key>. Printed at stage A (RD8), by rb109 and by pb_para when set_config reads base.
- **RD22's owner-step commands**, each alone:
  - E on (H0), U on (H0b) and V on (H0c), in seton- form;
  - O15: `--key ai_plan_exclude_ids --value 10,12`;
  - the top-level FW wording command `cd $REPO && bash scripts/fw-wording.sh $(LOGW fw-wording)`.

  fw-wording.sh at HEAD:
  - refuses while `deploy-5\.18\.[0-9]+\.sh` runs (:76-77);
  - takes one argument at most (:62);
  - logs in /root/dnb-sales (:48).

  Assert that LOGW's $OUT/fw-wording-<UTC>.log cannot match that pattern, as partDV.py:148-149 did.
- **Knowledge Base parts 1 and 2**: pin tools/seed_knowledge.php `--refresh-seeded --only=…`, `--dry-run` first (:13-24). It reads getDataDir($root) (:41-48) and is not in the delta.

**Questions.**
- **Names** for the eleven new variables, and the KB part 1/part 2 pair.
- **Is a `--dry-run` a display variable** (§T.8's "every new printed command") or plain text (QD24's "read-only tools named")?
- **RD22's literal "10,12" versus the cut map's "the script prints none"** (cut-map-deploy.json after_only_steps item 3). RD22 wins. Where does the derivation read the two ids from: owner-decisions.md or docs/81 :481? It should assert that the two agree.
- **The FW wording command:** fw-wording.sh's header form carries `git pull origin …` (scripts/fw-wording.sh:7). Confirm that the printed form drops the pull.
- **seed_knowledge.php's user and data-folder form:** the book's owner, with DN_DATA_DIR or getDataDir? It runs migrations on open (:48).
- **RD8 says "run in the run's /tmp".** 5.18.108's repair makes its own mktemp folder in the container's /tmp, because the run's folder is gone by the time the owner runs it. Does RD8 mean that same shape?

## partT (wip/derive-5.18.108/partT.py) — the carried texts, the texts stale at 5.18.108, the files 5.18.109 changes, PERSONA (RD16), AC-L1/AC-CA2 (RD17)

**What it did for 5.18.108.** Abbreviations: S108:n = scripts/deploy-5.18.108.sh as committed in 309111b (it equals HEAD's copy, 16,463 lines, sha256 e0851a10aeb3714d…); pT:n = wip/derive-5.18.108/partT.py; P109 = cut 1 d8aa5ce; B108 = 3767406; D81:n, D77:n, D80:n and D07:n = docs/81, docs/77, docs/80 and docs/07.

partT read every fact a new text states off Git first (pT:287-372). Those facts are: the manifests; the delta 771a3c1→pin, with 11 added (8 tests and 3 lib classes), 41 changed and 492 kept; KEPT_NAMED, SAME_NAMED and CHANGED_NAMED; no cash, bank, login or portal file; the four REACH_NONE closures; 089–092 and the runner; set_config's five QF keys; the web-direct calls; and no 771a3c1 file naming FeeProducts, QuoteYes or PaymentClaim.

T2 (pT:374-493):
- checked PERSONA_PHP's body and the brain's feesIn and fullLayout gates, and wrote the PERSONA status as measured or expected (QD23);
- judged every webhook.php hunk as whQuoteFees' definition or behind FeeProducts::on (QD22);
- re-derived AC_L1_SUMS.

The E list then made 59 asserted (old, new, 1) substitutions (pT:498-683). It also:
- re-wrote the AC_L1_FILES and AC_L1_SUMS lines and inserted AC-CA2's QD22 comment (pT:686-699);
- gave VN-CA4 its --after-only branch (T3, QD8, pT:701-737);
- re-wrote the BR1 and Q-G1 blocks with lines_between (pT:739-772);
- checked the body against the GONE list and the required phrases, and banned the catalogue's fee names from the script (pT:774-795).

**Anchors 5.18.108's partT created. They exist in S108 as its result text; the 5.18.109 part re-anchors on these, never on pT's "old" strings.** The E entries, by index of pT:498-681 and S108 line:
- #0 :879 (088 header); #1 :923 (BK3)
- #2 :1597-1605 (PERSONA comment); #3 :1662 (A24/R26)
- #4–#14, the cash readings: :3268, :3357, :13511, :13522, :13657, :13675, :13678, :15286, :15287, :15288, :15291
- #15–#23, QC-RB2: :5203, :5225, :5259, :12989, :12991, :14045, :15824, :15827, :15837
- #24 :15820 (RB records); #25 :6116 (QC-G1); #26 :8578 (QF-G1's one form); #27 :9872 (090's line)
- #28–#30, the RB notes: :10012, :10710, :11491
- #31 :10989 (P7 baseline); #32 :11305; #33 :11505 (TN)
- #34–#37, QS: :11826, :11834, :11853, :11874
- #38 :12375 (A22); #39 :15272 (R23)
- #40 :12428 (the put-back sentence); #41 :12436 (PUTBACK_HAZARD)
- #42–#43, BASE_DIFFERS: :12499, :12502-12504
- #44 :12560 (BR1 note); #45 :13772 (LM call site); #46 :14057 (V6); #47 :14148 (Q-CA5)
- #48–#50, BA1: :14462, :14685, :14686-14688
- #51 :16124 (D9); #52 :15722-15730 (RB quoting code); #53 :15227 (R19); #54 :15175-15179 (R16)
- #55–#58, "(5.18.107 here)": :3338, :9694, :12494, :12534-12536

The other edits' results:
- AC_L1_FILES at S108:11322 and AC_L1_SUMS at S108:11323
- AC-CA2's QD22 comment, S108:11412-11415
- vn_after's locals, S108:9901
- the VN-CA4 branch, S108:9914-9921; its comment, S108:9962-9964; its note, S108:9968-9969
- BR1, S108:12545-12552
- Q-G1, S108:12562-12575
- PERSONA_SIGNATURE and PERSONA_RB_SIGNATURE, S108:1606-1607

Each was located by a script, once each in S108.

**Carried unchanged.**
- **The method.** Every fact a new text states is read off Git first, then asserted (old, new, 1) substitutions and lines_between, then the body is checked between `\nset -uo pipefail\n` (S108:815) and "# Every command printed here stands alone on its line" (S108:16072). The helpers _kept, _const, _heredoc, _line_of, _wrap, _func and _closure stay (pT:102-179). It is the §T.1 rule (D81:436): 5.18.108's edits are not re-run.
- **SAME_NAMED** (pT:46-47) and the BK_MORE/BK_CEO check (pT:314-315). None of the four files is in P109's delta.
- **The filename rules.** No non-test file in the delta matches ashbook|cash|[Bb]ank (pT:319-320); only tests/test_bank_*.php and tests/test_cashbook_physical_list.php match, and they are tests. No file matches login|portal (pT:321-322).
- **REACH_NONE** (pT:61-64, 323-326). Measured at P109, the closures hold 17 (cash), 10 (catalogue), 14 (owner rule) and 24 (P7) files, and none is in the delta.
- **089–092 and lib/MigrationRunner.php** are byte for byte at B108 and P109 (pT:327-331). MigrationRunner globs migrations/*.sql (B108 lib/MigrationRunner.php:180, :271).
- **set_config carries no bank or uCRM-reaching line** (pT:333-336). Its 3767406..d8aa5ce changed lines match none of bank|ucrm_quote_organization_id|QuoteOrganization|CrmApiClient|$crm (grep rc=1).
- **WEB_DIRECT and WEB_DIRECT_CALLS** (pT:57-59, 343-353):
  - At P109, KycService and KycCrmSync call no changed class, and UcrmQuoteLines calls exactly PublicPriceFeed::planKey/planPrice and ShopCatalogue::nameKey/accessoryNameKeys.
  - All four functions are byte for byte at B108 and P109 (6, 11, 4 and 9 lines).
  - No web-direct file's closure reaches lib/QuoteTaxLine.php.
- **TN** (pT:367-368): SalesNumbersAdmin is kept.
- **The record kinds** (pT:369-372): 0 added runtime lines name quote_refused, quote_org_missing or quote_lines_source.
- **PERSONA_PHP's body checks** (pT:376-381): promptPreview; no setTopicRule, quotation, turn or fees; `"products" => []` twice (S108:2370-2373).
- **The pin-side brain asserts.** These hold at P109, measured: feesIn, fullLayout, promptPreview and setTopicRule ×1 each; `self::feesIn($ctx)` ×2; FEES_MONEY_RULE ×2; fullLayout() ×2; the channelRules and qualification lines; quotationOffer; and BrainContext's two fee lines (pT:383-386, 389-408).
- **QS's counts** at both commits (pT:433-438): webhook.php is byte for byte.
- **AC-CA2's mode** (pT:468-479): the drive and relay sha256 pinned in its PHP mode equal the pin's, since tests/quote_agent_copy/drive.php and tests/fixtures/fake_smtp_server.php are outside the delta; `$cfgOf` is present.
- **AC_L1_FILES' P7 rule** against 994d660 (pT:483-487).
- **T3 (VN-CA4 by mode) and QF_COPY_UNIX** (S108:13973, one occurrence), asserted with must(), not re-edited.
- **The bans** on "reached by nothing", "read by nothing" and "writes nothing to the book" (pT:99), and mustnot("and 5.18.106 and 5.18.107 change neither") (pT:780).
- **Texts true as they stand:**
  - #44 BR1's after-a-rollback note, S108:12560. A 5.18.109 rollback writes no setting (D81:478, :487-492). Citing RD19 beside QD14 is optional.
  - #53 R19's rule, S108:15227.
  - "5.18.106's claim-switch refusals retired (root docs/76 §T.4, TD1)", once in S108.
  - The VN-CA4 note, S108:9968-9969.

**Must change.**
- **Identity, figures and the added-file shape** (pT:1-31, 299-307). Set V108, V109 = "5.18.108", "5.18.109". The figures are N_ADDED 17, N_CHANGED 72, N_KEPT 487 and N_TESTS 14 (two of them fixtures), with LIB_ADDED = [lib/CustomerStanding.php, lib/ExistingCustomer.php] and MIG = migrations/093_price_hi_lead_ask.sql.
  - The shape check becomes tests + libs + [MIG] == added.
  - The refusal at pT:306-307 becomes: the only migration in the delta is 093, added (status A), and no migration is changed.
  - Why: Carried as they are, the asserts at pT:300 and :304 refuse P109, and pT:306 raises on 093.
  - Evidence:
    - `git diff --name-status 3767406 d8aa5ce` gives 17 A and 72 M. That agrees with D81:389-392.
    - Classified against S108's lists (PREV_KEPT S108:956-1451, 492; PIN S108:1504-1559, 52), the 72 changed files are 19 from kept, 38 from pinned and 15 in neither. Kept = 473 + 14 = 487. Runtime: 27 changed, 3 added.
    - Every one of these figures must be re-read off Git at the pin by the derivation, and a difference refused (D81:432-434).
- **KEPT_NAMED** (pT:35-44): drop tools/sales_followup.php and lib/QuoteTaxLine.php. Add the files the new texts call kept: webhook.php, prices.php, shop.php, lib/Handover.php (from 5.18.108's pinned list), lib/CustomerEmailDispatcher.php (AC-L1) and lib/DeliveryPdfService.php (D9).
  - Why: pT:308-310 raises on the first two, which P109 changes. The new texts state the others are kept.
  - Evidence:
    - The P109 delta has M lib/QuoteTaxLine.php and M tools/sales_followup.php. RD4 drops both from HELD (D81:463).
    - The four kept files are in S108's PIN_SHA256S (S108:1513, :1519, :1520, :1544) and outside the delta.
- **CHANGED_NAMED** (pT:49-52): remove webhook.php, prices.php, shop.php and lib/Handover.php. Add lib/QuoteTaxLine.php and tools/sales_followup.php. lib/PublicPriceFeed.php, tools/set_config.php, lib/DishNetAiBrain.php, lib/BrainContext.php, workers/AiReplyWorker.php, cron/followup_run.php, lib/AlertService.php, lib/FollowUpPolicy.php, lib/ShopCatalogue.php and assets/shop/catalogue.json stay.
  - Why: pT:316-318 raises on webhook.php.
  - Evidence: the P109 name-status list.
- **QF_KEYS** (pT:54-55, 337-339) becomes the eight 5.18.109 keys:
  - ai_plan_exclude_ids
  - customer_standing_enabled
  - existing_customer_alert_cooldown_hours
  - existing_customer_enabled
  - existing_customer_reply_hours
  - existing_customer_reply_text
  - existing_customer_scope
  - winback_ended_enabled

  The derivation reads them off the pin's FLAGS and asserts that none is removed. AC-CA2's guard (pT:480-481) must refuse any of Part QF's five keys or these eight.
  - Why: flags(pin) − flags(base) is now these eight, so the QF five refuse.
  - Evidence: FLAGS hold 68 entries at B108 and 76 at P109, by pT:337's regex. P109's FLAGS lines are 'existing_customer_enabled' => ['bool', … 'ai_plan_exclude_ids' => ['text' (set_config.php hunk @@-173,0 +176,27). RD8 is at D81:467.
- **NEW_CLASSES** (pT:33, 345, 361-365) become ExistingCustomer and CustomerStanding.
  - Why: The BR1, BASE_DIFFERS and QC-RB1 texts rest on "nothing in 3767406 names or requires them".
  - Evidence: `git grep -F -e ExistingCustomer -e CustomerStanding 3767406` returns rc=1. fw_prompt, r109_revert and 093_price_hi_lead_ask also return rc=1.
- **_accessory_keys' two modes** (pT:182-204, 354-358). The base mode is 3767406's fee-aware rule, not "every non-kit is an accessory". The pin mode adds the withheld rule. The assert gains P109 ShopCatalogue.php:61, `if ((string)($it['kind'] ?? '') === 'withheld') $item['kind'] = 'withheld';`.
  - Why: Carried, `_accessory_keys(base, False)` counts 3767406's two fees as accessories and refuses. Support Charges moves from fee to withheld (P109 catalogue.json), so it is an accessory in neither release.
  - Evidence:
    - B108's catalogue has [regulatory-fee: fee, support-charges: fee]; P109's has [regulatory-fee: fee, support-charges: withheld].
    - P109 ShopCatalogue.php:53 is the fee rule and :61 the withheld rule.
- **The base-brain refusal** (pT:387-388, "771a3c1's brain already has feesIn or fullLayout") goes. In its place, assert the 5.18.109 changes:
  - `private static function standingOf(array $cust): string` is declared once at P109 (:2280) and absent at B108;
  - STANDING_LINES (:49) and STATUS_WORDS (:58);
  - $ugFw is set only from `TenantProfile::resolveId((array)$this->config) === 'uganda'` (:1090, false in its catch at :1092) and read only at :1137 and :1145, both in channelRules' case 'sales' (:1095);
  - PERSONA_PHP's body carries no "standing".
  - Why: 3767406 has both feesIn and fullLayout, so the carried line raises. DF-1's new wording rests on these facts.
  - Evidence: counts measured at B108/P109: feesIn 1/1, fullLayout() calls 2/2, standingOf 0/1, $ugFw 0/4. P109 BrainContext.php:57 and :188-189 (standing only from STANDINGS). D81:475 (RD16).
- **The PERSONA comment** (S108:1592-1605) is rewritten whole with lines_between, from "# The assistant's prompt, built by two releases' brains…" to "# §T.14, DF-1; root docs/77 §QF.15.3 QD23).". The new text says:
  - the signatures are measured on each release commit by the rehearsal (QD23's rule, RD16);
  - 5.18.109 changes lib/DishNetAiBrain.php and lib/BrainContext.php again: Part U's standing only when customer.standing is set, which no PERSONA case carries; the full layout's figure lists only under fullLayout; and FW's two Uganda wordings in channelRules('sales'), in force from the copy;
  - A10 and R16 apply FW_PROMPT_REPLACEMENTS (tests/fixtures/fw_prompt.php at the pin) to the baseline's prompts first. Each must occur exactly once in sales and sales_identified and nowhere else, else ?repl:<case>:<n>. RB applies none.
  - Why: The block's head is stale. "5.18.96 does not change the brain: its prompts must equal 5.18.95's" (S108:1594-1595) was false at 5.18.108 already. Its tail describes 5.18.108's changes.
  - Evidence: D81:475; P109 tests/fixtures/fw_prompt.php:11-29; P109 brain :1095-1150; D80:290 (§FW.3.6).
- **The A10, R16 and RB comments and printed texts.**
  - A10: the comment S108:13079-13082 says "5.18.96 does not change the brain", stale. The ok and stop texts are S108:13085-13086.
  - R16: the comment is E#54, S108:15175-15179 ("5.18.107's here; … in 5.18.108 only for the fees …"). The ok and bad texts are S108:15181-15182.
  - RB: the comment S108:15648, "The assistant's prompt is 5.18.90's, as it was: 5.18.91 never changed the brain.", is stale. It becomes "$BASELINE_VERSION's again; RB applies no replacement: both roots are 5.18.108's".
  - A10's and R16's ok lines must say the baseline's prompt with FW's two declared Uganda wordings in place, found once in each sales conversation.
  - Why: With RD16 the claim "builds exactly $BASELINE_VERSION's prompt" is no longer literally true.
  - Evidence: S108:13084-13086, :15180-15182, :15649-15650; D81:475.
- **PERSONA's interim state** (pT:71-77, 411):
  - The PERSONA dict keeps its exact shape, holding 5.18.108's measured value as the stand-in: S108:1606-1607, "cases=12 same=12 differs=- control=same base-ignores=no".
  - PERSONA_MEASURED_ON and PERSONA_MEASURED_PHP are reset to "".
  - PERSONA_PROV names 3767406's prompts with FW's two replacements, and the rehearsal's state by RD25: QF off, K, Q and W.1 on, O-9's sentence at a fictitious amount, no E, V, U or O15 key.
  - The "not yet measured" text names 5.18.108's measured value instead of "5.18.105's value".
  - Why: pT:73-74 hold 5.18.108's measurement (f8881d4…, "8.3.6 — …"). persona109 refuses unless both are empty (persona108.py:43-46). The driver must not mark 5.18.108's measurement as 5.18.109's.
  - Evidence: pT:73-77, :409-418; D77:2371-2381 (measured on f8881d4, PHP 8.3.6); D81:475, :484.
- **PERSONA's measured-tree rule** (pT:409-418): the plugin tree outside tests/ PLUS tests/fixtures/fw_prompt.php, or that fixture's sha256 pinned and asserted.
  - Why: RD16's comparison reads the fixture. A re-cut that changed only fw_prompt.php would otherwise keep a stale measurement valid. The rehearsal's guard mirrors the rule and must move with it (scripts/harness/deploy-5.18.108/rehearse.sh:115-171, tree108e at :157).
  - Evidence: D81:475; D81:410-415 (re-cut: derive again).
- **QS, E#34–#37** (S108:11826, :11834, :11853, :11874).
  - "carried by 5.18.102 through 5.18.108" becomes "through 5.18.109".
  - The comment and QS_TEXT_PIN's comment gain ", and 5.18.109 not at all".
  - QS-G1's ok line ("$EXPECTED_VERSION changes $QS_FILE only in whQuoteFees …") becomes "$EXPECTED_VERSION does not change $QS_FILE (5.18.108 changed it only in whQuoteFees …)".
  - Recommended clause: the summary's tax line changes its words through lib/QuoteTaxLine.php (webhook.php:3173 prints QuoteTaxLine::TEXT), never the sign-off or gate lines.
  - Why: webhook.php is byte for byte at B108 and P109, but its output's tax line changes.
  - Evidence:
    - The P109 delta has no webhook.php.
    - The P109 QuoteTaxLine.php hunk @@-23 changes TEXT.
    - webhook.php:3173 at both commits; RD17, D81:476.
- **AC_L1_SUMS and AC-CA2 (RD17).**
  - Change pT:489 to "equals the four files' sha256 at 3767406" and pT:491 to "none of the four is in the delta".
  - The value at S108:11323 is unchanged: these are 3767406's sums, equal at P109. Only its comment gains "5.18.109 changes none of the four (root docs/81 §R.6 RD17)".
  - Replace the inserted QD22 comment (S108:11412-11415, "for the first time since 5.18.104 the two webhook.php files differ") with RD17's reason: the two webhook.php files are the same again; QuoteTaxLine::TEXT changes; cases 5 and 6 print no tax line.
  - Why: pT:491 raises (webhook.php is not in the delta), and the QD22 text is false (D81:476).
  - Evidence: S108:11322-11323, :11410-11415; D81:476.
- **The texts that step one release** (5.18.107→5.18.108, 5.18.108→5.18.109, 771a3c1→3767406 through b7). Each is asserted, from facts already read:
  - the cash group #4–#14;
  - QC-RB2 #15–#24;
  - #1 (BK3: 5.18.98 through 5.18.109); #3 (A24/R26: 5.18.108's code);
  - #26/#27 (QF-G1's one form; 090 is 5.18.104's) and #28–#30 (the RB notes under 3767406);
  - #31 (5.18.108 since 5.18.109); #32 (5.18.108, which this rollback puts back); #33 (TN through 5.18.109);
  - #38/#39 and #47 ("which 5.18.108 and 5.18.109 keep byte for byte");
  - #40/#41 (the put-back: 5.18.108's files, 5.18.108 quotes each); #42 (5.18.108 here); #46 (V6);
  - #55–#58 ("(5.18.108 here)").
  - Why: 3767406 is live and the rollback target; 5.18.109 is the release.
  - Evidence: S108 lines as listed above; D81:460 (RD1).
- **The migration texts: 088, BA1 and the ECO surface** (#0 S108:879, #48 :14462, #49 :14685, #50 :14686-14688). Each gains "5.18.108 adds none, and 5.18.109's one, 093 (price_hi_lead_ask), is not a bank table either / writes none of them". #50 becomes "unchanged by 5.18.109, which changes tools/set_config.php outside ECO Bank's lines and neither public.php nor includes/navigation.php".
  - Why: 5.18.109 adds 093.
  - Evidence: P109 093 creates wa_price_hi plus three indexes and a trigger, ALTERs wa_conversations and writes _schema_checks (093_price_hi_lead_ask.sql:14-56). It names no bank|cb_ table. D81:464 (RD5).
- **BASE_DIFFERS #43** (S108:12502-12504) becomes: "and no 5.18.108 file names any of them (EXPECTED_ADDED: 5.18.109's 17 — 14 test files, reached by 3767406's test runner's globs alone or by no file, two lib classes nothing in 3767406 requires, and 093, which 3767406's runner reaches by its glob alone; QC-RB1 shows it after a rollback)". This is partT107's own wording for 092, revived.
  - Evidence:
    - wip/derive-5.18.107/partT.py:227-229.
    - B108 tests/test_quote_followup.php:35 and :44 (globs).
    - B108 MigrationRunner.php:180.
    - fw_prompt and r109_revert are named by no 3767406 file (git grep rc=1).
- **BR1** (lines_between from S108:12545 "# BR1 — since 5.18.97 … live 5.18.107 — every file 771a3c1 tracks under the" to S108:12552 "# 5.18.107's first boots, are in the ledger and are not run again.") is re-written as:
  - live 5.18.108, every file 3767406 tracks;
  - an earlier 5.18.109 and its rollback leave the 17 files (14 test files, two lib classes and 093), counted by BR1_LEFT;
  - no 5.18.108 file names them, and nothing in 3767406 requires the two classes;
  - "5.18.109 adds one migration, 093: after an earlier 5.18.109 and its rollback it is in the ledger already (3767406's runner globs it and passes over it once applied), and MG-G1 reads it present and whole — a redeploy (root docs/81 §R.6 RD5)";
  - 089–092 are not run again.
  - The "5.18.108 brings no migration of its own (… QD3)" clause goes.
  - Evidence: S108:12545-12552; wip/derive-5.18.107/partT.py:296-309; D81:464.
- **Q-G1** (lines_between from S108:12562 to S108:12575 "# left. Run before a deploy and before the move-list.") is re-written as:
  - live 5.18.108;
  - every file 5.18.109 changes (72: lib/DishNetAiBrain.php, lib/QuoteTaxLine.php, lib/PublicPriceFeed.php, tools/set_config.php and workers/AiReplyWorker.php among them);
  - every file it must not touch (487);
  - 5.18.99's kept quoting files are TenantProfile, QuoteOrganization, QuotePdfSource and UcrmLeadSync, with QuoteTaxLine now among the changed;
  - 5.18.103's own: lib/UcrmCatalogue.php, its screen, prices.php and shop.php;
  - of the ladder trio, lib/SalesFollowupChecks.php and the ladder are held, and its tool is among the changed;
  - 5.18.109 adds 17 (14 test files, two lib classes and 093).
  - Why: The block names 5.18.108's counts, says QuoteTaxLine is kept and the ladder tool held, and names prices.php and shop.php as changed.
  - Evidence: S108:12562-12575; the P109 delta; D81:463 (RD4).
- **#45, LM's call site** (S108:13772-13774): "carried (root docs/77 §QF.15.3 QD21) … in 771a3c1" becomes "carried (root docs/81 §R.6 RD18) … in 3767406".
  - Evidence: D81:477.
- **#51, D9** (S108:16124): "5.18.103 through 5.18.109 … 5.18.108 changes webhook.php only in …, never a Delivery or PDF line, and 5.18.109 changes neither post_kyc.php nor webhook.php". Assert that both are outside the delta. D9's code is in includes/post/post_kyc.php:41-50 and lib/DeliveryPdfService.php, both kept.
  - Evidence: the P109 delta's only "deliver" line is the prompt's "a delivery fee" (brain :1137-1138).
- **#52, the RB quoting code** (S108:15722-15730) becomes: "5.18.109 changes one of its files, not where it reaches uCRM — tools/set_config.php (Part E's switch and four settings, Part V's and Part U's switches, O15's ai_plan_exclude_ids, their refusals, and help texts of existing keys), among the 72 it changes and 5.18.108's again by Q-G1's set". The derivation reads the 72 off Git.
  - Evidence: P109 set_config hunks (@@-153 … @@-658); RD15 is D81:474.
- **E#25, QC-G1** (S108:6116-6117): "5.18.109 changes nothing of the uCRM catalogue (… are 3767406's byte for byte, and neither reaches a file 5.18.109 changes)". The catalogue closure, 10 files, holds no delta file.
- **The R16 comment, E#54** (S108:15175-15179): "5.18.108's here; … 5.18.108 only for the fees … and in 5.18.109 for Part U's standing (none of the twelve carries one), the full layout's figure lists, and FW's two Uganda wordings in the sales channel, which the comparison applies to the baseline's prompts first (RD16)".
- **The import tool's line range** (S108:4773), "tools/import-from-ucrm.php:131-165", is stale at 5.18.109. The derivation reads it off the pin: the "── Hardware ──" line to the insert's closing `]);`, which is 131-174 at P109, not typed.
  - Why: 5.18.109 inserts 9 lines in that range (import-from-ucrm.php hunks @@-136,0 +137,4 and @@-139,0 +144,5).
  - Evidence: B108 :131 and :165; P109 :131 and :174.
- **The Inbox note** (S108:12927, printed), a text stale at 5.18.108: "$BASELINE_VERSION's one Inbox change, on Uganda only — a voice note's machine transcript…" prints "5.18.107's one Inbox change", and would print 5.18.108's. Make it the literal "5.18.104's".
  - Why: 5.18.104's script says "its one Inbox change" (deploy-5.18.104.sh:11134). 5.18.105's correctly made it $BASELINE_VERSION's; it has been false since 5.18.106. No part moved it.
  - Evidence: S108:12927; scripts/deploy-5.18.105.sh and deploy-5.18.106.sh, the same text. There is no Inbox file in the P109 delta.
- **The product-name ban** (pT:78-79, 789-795) cannot be carried. It reads only kind 'fee' items, which at P109 cover the Regulatory Fee alone, so it no longer sees Support Charges.
  - **Flagged difference with §R.6:** RD12(b) names "the Support Charges product", RD15 plants "Support Charges" as a control and names the Regulatory Fee, and RD20 prints "Support Charges as a one-time HARDWARE item". The ban would refuse those texts, and any embedding of FW_PROMPT_REPLACEMENTS, which contains "the Regulatory Fee".
  - Evidence: S108 holds 0 occurrences of either name today. D81:471, :474, :479; P109 tests/fixtures/fw_prompt.php:12.
- **GONE and the required list** (pT:81-99, 777-788) are re-built from 5.18.108's forms. GONE, for example: "5.18.107's code and 5.18.108's", "rollback target (5.18.107 here)", "the installed plugin is live 5.18.107", "every file 771a3c1 tracks", "5.18.108 brings no migration of its own", "5.18.108's 11 —", "changes $QS_FILE only in whQuoteFees", "for the first time since 5.18.104 the two webhook.php files differ", "5.18.103 through 5.18.108: D9", "5.18.96 does not change the brain", "The assistant's prompt is 5.18.90's", "import-from-ucrm.php:131-165". Required: the new BR1, Q-G1, QS, D9, PERSONA, AC-CA2 and RB phrases, and "webhook.php:" + its 3767406 sha256.
  - Why: This is the check that an anchor moved.
  - Evidence: pT:777-788.

**Retires.**
- **The webhook.php hunk judge:** _wh_hunks, GATES, _wh_judge, the FeeProducts::on block asserts, the whQuoteFees and $qfFees counts, and FeeProducts::on's off check (pT:207-279, 439-467).
  - Why: webhook.php is not in P109's delta, and `if not hunks` (pT:452) raises.
  - Evidence: the P109 delta; D81:476.
- **The QD22 AC-CA2 comment insertion and its anchor** (pT:692-699; S108:11412-11415).
  - Why: RD17 says QD22's text goes (D81:476).
- **The 771a3c1 mode of _accessory_keys** (`fee_aware=False`, pT:182-199).
  - Why: Both releases are fee-aware.
- **5.18.108's figures and classes:** N 11/41/492/8, the three LIB_ADDED/NEW_CLASSES, and QF_KEYS as "the only FLAGS keys the pin adds" (pT:31-33, 54-55).
- **5.18.108's E list as edits** (pT:498-681). Only its "new" strings survive, as anchors (D81:436).
- **pT:306-307's "adds or changes a migration" refusal**, replaced by the 093-only rule.

**Added for 5.18.109.**
- **093 names no bank table.** Revive partT107's check (wip/derive-5.18.107/partT.py:106-107): `re.search(r"bank|cb_", show(pin, MIG))` must not match.
- **RD17's static proof** that AC-CA2's cases 5 and 6 print no tax line, asserted from Git at P109:
  - whLog and whQuotationEmail name no QuoteTaxLine;
  - QuotationService prints TEXT only in buildProformaMessage (:474, :543), whose callers (:112, :225, :305, :430) are all before createCrmQuote (:736);
  - PluginQuotePdf prints it (:494) only when QuotePdfSource::fetch falls back (:106-107), and the drive's fake answers '%PDF-1.4 qac-test-bytes' unless the spec sets 'pdf' (tests/quote_agent_copy/drive.php:85). AC-CA2's spec sets none (S108 ca2 mode, `$spec = ['root', 'data', 'config', 'crm', 'mailer', 'steps', 'out', 'error_log']`), and toPdfBytes passes "%PDF…" (QuotePdfSource.php:43-46).
  - The rehearsal's AC-CA2 "same" is the execution proof.
- **A Git assertion that PERSONA's two replaced texts live only in case 'sales'** (P109 brain :1095, :1137, :1145; B108 :1061, :1100, :1107; 'account' and 'support' are at B108 :1145 and :1157). RD16's "exactly once in sales and sales_identified, zero elsewhere" can then hold by construction. The runtime count stays the guard: the gate is unverified on 8.1 (D81:475).
- **A sweep of S108's `$EXPECTED_VERSION (changes|keeps|adds|does not|never|leaves|brings)` claims** (44 sites) and of "5.18.10[0-8] here", "live 5.18.107" and "771a3c1" literals, after all parts have run, as 5.18.108's critic:identity-sweep asked (wip/derive-5.18.108/MAP.md:1263-1281). Each site is either moved by a named anchor or listed as history.

**Questions.**
- **Who owns RD16's logic** — PERSONA_PHP's replacement flag and occurrence counts, persona_state's base call, and A10's and R16's call sites? RD16 names no part.
  - partT's rule was "comments and printed words only" except T3 (pT:22-25). The cut map gives partT "carried texts and PERSONA", but its new parts are FW and EVU only (wip/build-5.18.109/cut-map-deploy.json structure/1, structure/4).
- **How does the script obtain FW_PROMPT_REPLACEMENTS?**
  - PIN_ROOT and BASE_ROOT stage lib/, cron/, migrations/, profiles/, main.php, the root jobs, tools/starlink_hardware.json and a few tests, but not tests/fixtures/ (S108:12594-12601).
  - The options: embed the two pairs and assert them equal to the pin's fixture; stage the fixture into CHK; or pass it from `git show`.
  - Also, persona_state wraps any non-JSON base answer as "?base:…" (S108:2401), not RD16's "?repl:<case>:<n>".
- **The product-name ban versus RD12, RD15 and RD20** (see Must change): retire it, or narrow it to a list of permitted sites? §R.6 does not say.
- **"Part V" now means two things.** S108 uses "Part V" on 54 lines for 5.18.104's voice notes (e.g. E#28 S108:10012, the VN-CA4 note S108:9968, VN-G1 S108:9819-9823). 5.18.109's Part V is win-back (winback_ended_enabled, D81:467). Should partT's re-worded RB note and the new EVU texts disambiguate? §R.6 is silent.
- **Part order.**
  - partMG's 093 revival (RD5) rewrites qf_stage's header and QF-G2's verdict lines; partT's anchors E#26 (S108:8578) and E#27 (S108:9872) sit inside them.
  - partR's rb109 and the rollback statement (RD19, RD20) touch PUTBACK_HAZARD, whose first half is E#41 (S108:12436).
  - Where do the new FW and EVU parts run relative to partT? 5.18.108 runs partT after partR and partDV (wip/derive-5.18.108/derive108.py:49).
- **Cross-part texts false at 5.18.109 that partT does not own:**
  - S108:14528 (Q-CA1's comment, written by wip/derive-5.18.108/partB.py:591): "the quoting files 5.18.108 keeps (… QuoteTaxLine …)".
  - S108:16227 (the summary, written by partH.py:755): "the ladder and its tool are $BASELINE_VERSION's byte for byte".
  - Both become false (QuoteTaxLine and tools/sales_followup.php change). partB and partH, or partT?
- **Should QS's texts name that the staff summary's tax line changes** through QuoteTaxLine::TEXT (webhook.php:3173) although webhook.php is byte for byte? RD17 mentions the tax line only for AC-CA2.

## persona108.py — recording the rehearsal's PERSONA measurement in partT (becomes wip/derive-5.18.109/persona109.py)

**What it did for 5.18.108.** It read a measuring run's log and required exactly one "RH-NOTE PERSONA (for the derivation's record): …" line and one line beginning "MEASURE ONLY" (persona108.py:15, :26-28). It took PERSONA_SIGNATURE, PERSONA_RB_SIGNATURE, PERSONA_MEASURED_ON and PERSONA_MEASURED_PHP once each (:29-33), checked their forms and that the commit is the one given in full (:34-36), and required partT's two fields empty (:43-44). It wrote the four by asserted edits, or printed only under --dry-run (:37-55). It wrote f8881d4 / PHP 8.3.6 on 14 Dec (D77:2371-2377).

**Carried unchanged.**
- The mechanism: NOTE (:15), SIG (:16), PHP (:17), the 40-hex commit (:24), each value exactly once, the anchor count 1 for every edit, and nothing written on any refusal (:45-48, :59-64).
- The rehearsal's note and the MEASURE ONLY line in the same form. The 5.18.108 harness prints them at scripts/harness/deploy-5.18.108/rehearse.sh:2225 and :2229, and rehearse109 must keep both.

**Must change.**
- **Name, folder and references.** PART must be wip/derive-5.18.109/partT.py (:14); fix the usage line (:9), the refusal prefix "persona108:" (:63), and the header's citations (:2, "root docs/77 §QF.15.3 QD23; design §B.1, §D.2") to RD16 and RD25 (D81:475, :484).
  - Why: Identity. As carried, it edits the 5.18.108 part.
  - Evidence: persona108.py:2, :9, :14, :63.
- **partT109 must start interim.** Its fields must read PERSONA_MEASURED_ON = "" and PERSONA_MEASURED_PHP = "" in the dict shape the regex reads (:38-39).
  - Why: The anchors `'PERSONA_MEASURED_ON = ""\n'` and `'PERSONA_MEASURED_PHP = ""\n'` (:43-44) are absent while partT holds 5.18.108's values (pT:73-74), so the tool refuses.
  - Evidence: pT:71-74; persona108.py:43-46; rehearse.sh:163-165 (the measuring run refuses unless both are empty).

**Retires.**
- Nothing of the mechanism. 5.18.108's provenance (f8881d4, the 14 Dec run) stays in D77:2371-2381 only.

**Added for 5.18.109.**
- Nothing is required by §R.6. Optionally, refuse a signature other than RD16's expected value; see Questions.

**Questions.**
- **Should persona109 refuse any value but RD16's expected one** (cases=12 same=12 differs=- control=same base-ignores=no)? SIG (:16) accepts any counts and any differs list, so a run where a case differs could be recorded as "measured", and A10 would then pass that prompt. RD16 states the expected value (D81:475), and a "?repl:…" result already fails SIG.
- **The measured-tree rule.** If partT109's rule counts tests/fixtures/fw_prompt.php in (see partT), the rehearsal's tree guard (rehearse.sh:157-171) must count it in too. Its tree108e copies partT's "outside tests/" rule verbatim.

## measure108.sh — partB's MEASURED values on the release commit (becomes wip/derive-5.18.109/measure109.sh)

**What it did for 5.18.108.** It exported 771a3c1, the pin and f4b4c96 with `git archive` into a 0700 folder of its own (measure108.sh:13-17), and took EP_PHP from the source script, deploy-5.18.107.sh (:12, :18-20). It ran:
- the event-processor probe as Uganda and as South Sudan, with and without wa.no_ai_alert:3;
- T1 (tests/test_cash_in_hand_p3b.php) and T4 (tests/test_d1_bank_balance_readers.php --no-mutants against f4b4c96), each with a throwaway TMPDIR, vault and data folder (:21-23, :27).

771a3c1 was the positive control; it had to equal want_ctl (:24-26, :30). It then printed the pin's values (:32). On 3767406, 14 Dec, it gave the values partB recorded (wip/derive-5.18.108/partB.py:66-76; D77:2385-2388).

**Carried unchanged.**
- The mechanism: the refusal when OUT exists (:13), the 0700 folders, the mktemp throwaways, ep/t1/t4 exactly as t1_run and t4_run, T94=f4b4c96, P, and the `php -r` invocation.
- want_ctl's string. 3767406's recorded values are identical to 771a3c1's:
  - UG_PIN/UG_SIGNATURE and SS_SIGNATURE, S108:1573-1578;
  - EP_NOAI_PIN_UG and EP_NOAI_DONE, S108:1584-1585;
  - T1, "548 passed, 0 failed rc=0", S108:1655;
  - T4, "20 passed, 0 failed, 0 skipped rc=0", S108:1660;
  - partB.py:71-76.
- The awk extraction. S108 holds `EP_PHP="$(cat <<'PHP'` once, at S108:2157.

**Must change.**
- **BASE and SRC.** BASE=37674067984649cbadd906f8f27d03886e3ce207 (:11) and SRC="$REPO/scripts/deploy-5.18.108.sh" (:12).
  - Why: The live release and the source script are now 5.18.108's. Carried, the control runs on 771a3c1 and the probe comes from 5.18.107's script.
  - Evidence: D81:427-431 (the source is 309111b); partB.py:66 (MEASURED_ON 3767406).
- **Texts.** "CONTROL FAILED on 3767406" (:30); "control 3767406: as measured on 14 Dec (cut 3)" (:31). The header (:2-7) names deploy-5.18.109.sh, QD23's rule as carried by D81:425-441, and 3767406 (5.18.108) as the control. The usage line moves to wip/derive-5.18.109/measure109.sh (:8).
  - Evidence: measure108.sh:2-8, :30-31; partB.py:67-69.
- **State that the pin's values must be measured, never assumed carried.**
  - At P109 the require-closure of cron/event_processor.php and lib/NotificationService.php is 60 files. It includes lib/AlertService.php (through Handover.php:43 and NoAiAlert.php:51, :68) and lib/FollowUpPolicy.php (through FollowUpService.php:4 and FollowUpEvaluator.php:4), both changed by 5.18.109.
  - T1's closure (16 files) and T4's (3 files) hold no changed file.
  - Why: partB's MEASURED_ON rule stands only for a measured tree (partB.py:62-65).
  - Evidence: the closures were computed with pT's _closure regex over `git show d8aa5ce:…`.

**Retires.**
- The 771a3c1 control and its "27 Nov" provenance (:6, :11, :30-31).

**Added for 5.18.109.**
- **An identity check on BASE.** Assert that its manifest reads "5.18.108", or that BASE is exactly 3767406's full hash, before the control runs.
  - Why: want_ctl is byte-identical for 771a3c1 and 3767406, so a BASE left at 771a3c1 would still pass the control. The control proves the instrument, not which commit it ran on.
  - Evidence: :26 against S108:1573-1585, :1655, :1660; B108 manifest.json "version": "5.18.108".
- **Optionally, the driver's pin refusals** (40-hex, one commit on 3767406, manifest 5.18.109), so a mistyped PIN is refused rather than measured. D81:430-432 lists them for the driver.

**Questions.**
- **Re-measure on a re-cut.** partB's MEASURED_ON counts tests/fixtures/ in (partB.py:62-65), and 5.18.108's cut 3 had to be re-measured for one fixture (D77:2385-2389). 5.18.109 adds two fixtures (fw_prompt.php, r109_revert.php). Should measure109 also be re-run whenever a re-cut touches tests/fixtures/ (D81:410-415)?


## partH — the header, the options, the summary and the owner's steps (RD22, RD23: §QF.16 never printed)

**What it did for 5.18.108.** S108 below means scripts/deploy-5.18.108.sh as committed in 309111b: 16,463 lines, sha256 e0851a10…, the same as the working copy. Paths written `d8aa5ce:` and `3767406:` are under dishnet-hybrid-sudan/ at that commit.

partH wrote what the operator reads. Before any edit, it read off Git every fact its new texts state (partH.py:84-188):
- the counts 11 added / 41 changed / 492 kept / 52 pinned, equal to partA's (:86-87);
- 8 tests, three lib classes and no migration (:88-91);
- the six QB…YB sections, mutants_QF.php and r108_revert.php (:92-97);
- section QF of test_quote_summary.php (:98-99);
- 30 KEPT_NAMED and 11 CHANGED_NAMED files (:37-48, :101-106);
- at the pin, set_config's five QF keys, its two order refusals, the `  key = value` echo and AI SETTINGS; at 771a3c1, none of those keys (:107-120);
- SAFETY.md's "Both switches off is 5.18.107" (:121-122);
- the archived skip, FeeProducts::fullOn and ConnectionQuote::on (:123-127);
- the feed's 10-minute cache (:128-132);
- the brain's gates and PERSONA_PHP's two empty products (:133-136);
- webhook.php's QS lines at both commits, and its one removed line plus whQuoteFees (:137-149);
- the worker's no-AI reads unchanged (:150-153);
- LM's 21 files, of which webhook.php is the one changed (:154-158);
- the root scripts the steps name: part-e-readings N-QF13, dnb-ai-check/ai_check QF-CK1–3, and qf-wording-switch-on/restore (:159-175);
- what the earlier parts left for it: rb_kq, owner_cmds, lk_ao, kv, rb_pre108, rb108, LK_AO_LINE, nsread's cq, QF_FEES_ON_CMD and QF_FULL_ON_CMD unprinted, and MG_SAY=na alone (:177-188).

It then made these edits:
- H1: the title and the release paragraph (:189-217).
- H2: the cash sheet's QC-RB2, the archived plans' ids in the log, and "no plan, no surcharge" (:219-235).
- H3: 5.18.108'S OWN CHECKS and the carried 5.18.105 paragraph (:237-310).
- H4: QC-RB1 and QC-RB2 (:312-324).
- H5: QL, the catalogue's rollback, QS with Q-CA1's and Q-G1's counts, TN, Q, 5.18.98, ECO Bank, the tests sentence and P0 (:326-401).
- H6: the switches paragraph, the commit and the live line (:403-434).
- H7: before the deploy, the deploy, --after-only, the switch-on session and the rollback (:436-526).
- H8: the options (:528-593).
- H9: never, and writes (:595-604).
- H10: the stages (:606-665).
- H11: the summary — names, what changed, what did not, migrations, check it, both screens texts, your steps, a step behaves, deploy again, NOT YET, and the §QF.16 owner block keyed on LK-AO's two QF switches (:667-898).
- H12: the FAILED lead on MG_SAY=na alone (:900-918).

Finally it ran the result checks: the owner block's two commands once each, in order, under one owner_cmds; the QD24 three states; required and forbidden strings; and the header-width rule (:920-979). It handed partZ and keepcheck its title, steps, own-checks heading and owner heading (:980-982).

**Carried unchanged.**
- **para() and opt() and the header width.** para() and opt() wrap at 120 characters and break no word (partH.py:51-60). The header may not hold more lines over 120 characters than the source does (partH.py:973-979). The source is now S108, whose header (before `set -uo pipefail`, S108:815) holds 138 such lines, counted here; S107 held 149.
- **The paragraphs partH never edits, which hold for 5.18.109 as written:**
  - ON COPIES (S108:61-95);
  - UCRM IS READ WITH GETS ONLY, apart from H2's two subs (S108:97-115);
  - 5.18.104's four OWN CHECKS paragraphs (S108:200-289);
  - 5.18.103's QC paragraph up to QC-RB1 (S108:290-324);
  - the carried part of NONE OF THE SANDBOX TESTS (S108:458-466);
  - P0 (S108:480-485, apart from H5's sub at :485);
  - "What it keeps from 5.18.102" (S108:725-731).
  
  AFTER THE QUARANTINE (S108:487-503) and the runbook and --after-only command lines (S108:554, :564) are partA's.
- **The operator's carried rules**, with only the version names moved:
  - not between 14:55 and 15:10 UTC, and not 05:00–08:00 UTC Monday to Saturday (S108:550-552);
  - no scripts/sales-followup.sh and no set_config while the deploy, its --after-only or its rollback runs (S108:543-546);
  - the deploy and its rollback never in one copyable block, and every printed later command alone on its own line with its own log (S108:547-548, :590-591; CLAUDE.md "Always").
- **The no-write and run rules.** "THIS SCRIPT WRITES NOTHING, AND NEITHER DOES ITS ROLLBACK" (S108:22-23) and the switches paragraph's "This script sets nothing" (S108:508) stay; docs/81:487-492 (§R.6.4) is unchanged on this. Also carried: --after-only at least 20 minutes after the copy; ME-CA1's NOT YET (exit status 3, which withholds PASSED and the owner's steps); and the three states, FAILED first (S108:16242-16260).
- **The report wrapper's literal pin 7835906** (S108:16214-16216). Its seven inputs are tools/sales_followup_report.php, lib/QuoteSendEvidence.php and the five INSTALLED_SUMS files (scripts/sales-followup-report.sh:41-51). None is in `git diff --name-only 3767406 d8aa5ce`.
- **The enquiry report sentence** (S108:16219-16223). lib/FollowUpService.php, lib/PluginConfig.php and lib/ConfigVault.php are not in 5.18.109's delta.
- **The options carried as written:**
  - --clear-switches is refused (exit 64; the parse message at S108:1868-1869 is partR's, not partH's);
  - --check-bank, --without-bank-balance, --quote-create-unproven, --lead-org-differs, --accept-unpriced and --plugin-base are unchanged (S108:661-703).
- **The OWNER block's frame and wording rules:**
  - it prints only after `[ "$MODE" = "after" ] && [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ]` (S108:16272);
  - every write command is a named display variable, guarded by `if owner_cmds; then`, with its "No command is printed: the owner of plugin.sqlite3 (DB_OWNER) … is not known" text (S108:16319-16340);
  - QF_AO_FEES, QF_AO_FULL and QF_AO_Q are read by rb_kq and `kv … nsread` cq (S108:16273-16274);
  - the "It prints the line \"  quote_fees_enabled = 1\" once it has saved" wording sits inside a sentence, never as a line of its own (S108:16329-16335);
  - a NOT YET or FAILED run prints none of the block.
- **The carried QS, TN, Q and ECO Bank paragraphs**, with names and counts re-pointed (H5). Q-CA1 and Q-G1 take their counts from Git through `delta()` (partH.py:79-82).
- **R19's corrected wording**: "conclusively once master's record shows the retry job run more than two minutes after the copy" (S108:16173, :644-645). "your steps" also keeps its sentence saying which log folder each command logs in (S108:16203-16210).
- **QD27, QD29, QD32 and QD34, carried:**
  - QD27: a rollback further back is that release's own script, unnamed (S108:620-621);
  - QD29: the open YES windows are counted (RD20 keeps them, docs/81:479);
  - QD32: full layout off alone for a fault. docs/80:521-529 keeps this and adds a both-off pause; see Must change;
  - QD34: the feed's 10-minute cache is named wherever the feed is checked (RD15, RD20, docs/81:474, :479).
- **K, Q and W.1 on, kept as found, never judged** (S108:19-21, :543-544). RD25 confirms they are on live (docs/81:484).
- **NA-CA1's 092 lead** (QD7; S108:16245-16254) stays, as RD6 says (docs/81:465).

**Must change.**
- **The count guard (partH.py:86-87).** (11, 41, 492, 52) becomes (17, 72, 487, 89). The message names docs/81 §R.5 cut 1, not "§QF.15.1 cut 2".
  - Why: As carried, it raises on the first 5.18.109 pin.
  - Evidence:
    - `git diff --name-status 3767406 d8aa5ce` gives 72 M and 17 A (docs/81:395-398).
    - Kept 487 was computed here from S108's own lists (PREV_KEPT_SHA256S S108:956, N=492 :1451; PIN_SHA256S :1504, N=52 :1559). Of the 72 changed files, 19 come from the kept list, 38 from the pinned and 15 from neither, so (492−19)+(52−38) = 487.
    - partA reads all of this off Git at the pin; partH only compares it with ctx (RD4, docs/81:463).
- **The added files' composition (partH.py:28-30, :88-91).**
  - N_TESTS, N_LIBS = 8, 3 becomes 14 tests, 2 lib classes and 1 migration.
  - LIB_ADDED becomes ["lib/CustomerStanding.php", "lib/ExistingCustomer.php"].
  - The rule "no migrations/ path in added+changed" becomes "added migrations/ exactly [migrations/093_price_hi_lead_ask.sql], changed none".
  - `len(t_added) + N_LIBS != n_a` becomes 14 + 2 + 1 = 17.
  - Why: 5.18.109 adds one migration (RD5). The carried guard raises "a migration is in the delta".
  - Evidence: d8aa5ce's 17 A — lib/CustomerStanding.php, lib/ExistingCustomer.php, migrations/093_price_hi_lead_ask.sql, tests/fixtures/{fw_prompt,r109_revert}.php and twelve tests/quote_followup files; docs/81:398-399, :464.
- **The sections, mutants and control (partH.py:92-97).**
  - The sections become ["EX_existing", "FW_withhold", "PH_price_hi", "US_standing", "VB_winback", "ZB_boundary"].
  - There are six mutants files (mutants_EX, _FW, _PH, _US, _VB, _ZB), where 5.18.108 had mutants_QF.php alone.
  - ctx["qc_rb1_control"] == "tests/fixtures/r109_revert.php".
  - Add: tests/fixtures/fw_prompt.php in added (RD16's fixture).
  - Why: These are 5.18.109's own tests, which the tests sentence (H5) and QC-RB1 (H4) name.
  - Evidence: d8aa5ce tests/quote_followup/*_*.php headers (PH_price_hi.php:4-5 "5.18.109's Part H … M1 holds the record, migration 093"); docs/81:463 (RD4), :475 (RD16).
- **KEPT_NAMED and CHANGED_NAMED (partH.py:37-48, :101-106).**
  - lib/QuoteTaxLine.php and tools/sales_followup.php leave KEPT_NAMED: both are in 5.18.109's delta.
  - webhook.php, prices.php, shop.php and web_chat.php leave CHANGED_NAMED: none is in 5.18.109's delta. Any the texts call kept join KEPT_NAMED.
  - CHANGED_NAMED becomes the 5.18.109 files the new texts name as changed, each asserted in `changed`: lib/QuoteTaxLine.php, tools/sales_followup.php, lib/PublicPriceFeed.php, tools/set_config.php, lib/FeeProducts.php, lib/DishNetTools.php, lib/KitTaxNote.php, lib/FollowUpPolicy.php, cron/followup_run.php, lib/WinBack.php, lib/DishNetAiBrain.php, lib/BrainContext.php, workers/AiReplyWorker.php, tools/knowledge_seed.json and tests/test_quote_summary.php.
  - Why: The carried loop at :101-103 raises on QuoteTaxLine and sales_followup, and the one at :104-106 raises on webhook, prices, shop and web_chat.
  - Evidence: Read here: the KEPT_NAMED entries in the 109 delta are exactly [lib/QuoteTaxLine.php, tools/sales_followup.php], and the CHANGED_NAMED entries not in it are [webhook.php, prices.php, shop.php, web_chat.php]. `git diff --quiet 3767406 d8aa5ce -- …/webhook.php` holds.
- **set_config's facts (partH.py:107-120).**
  - At the pin, assert the eight new $FLAGS keys once each: existing_customer_enabled, _scope, _reply_text, _reply_hours, _alert_cooldown_hours, winback_ended_enabled, customer_standing_enabled and ai_plan_exclude_ids (d8aa5ce tools/set_config.php:178-199).
  - The QF order refusals, the echo and AI SETTINGS stay once each at the pin (:606, :610, :338).
  - The base check at :116-118 ("771a3c1's set_config already names …" → raise) is inverted. At 3767406 the two QF keys ARE present (3767406 set_config.php:161, :164) — RD7's "5.18.108's set_config manages both" — and none of the eight new keys is (0 each, measured). The refusal "is not one of the settings this tool manages" stays once (3767406:410).
  - Why: RD7 and RD8 rest on exactly these facts: the installed tool clears QF's pair after a rollback, but cannot clear E, V or U.
  - Evidence: docs/81:466-468; the task's measurement; 3767406 vs d8aa5ce counts read here (QF keys 1/1 at both; the eight 0 at base).
- **SAFETY.md (partH.py:121-122).** The 5.18.107 sentence's check goes. **Do not replace it** with d8aa5ce:SAFETY.md:597 ("E, V and U off is 5.18.108, byte for byte, except Part FW and an O15 id once set") or :579 ("Off: 5.18.108's statuses 3 and 5"). See Questions.
  - Why: Both lines contradict the pin's code. With Part V off, win-back makes no uCRM request. 5.18.108's version asks uCRM for status 3, then 5.
  - Evidence: d8aa5ce lib/WinBack.php:14, :46-51; 3767406 lib/WinBack.php:39-40; docs/81:449-452 (§R.6.2).
- **The archived skip, fullOn and ConnectionQuote::on (partH.py:123-127).** Carried and re-read at the pin. The archived skip moves from "what changed" to "as under $BASELINE_VERSION" in the texts. fullOn and ConnectionQuote::on still back QF's switch-on step and its Q gate.
  - Why: RD11: the skip is live under 3767406. RD22 keeps Part QF's switch-on in the steps.
  - Evidence: d8aa5ce lib/FeeProducts.php:75, :52; lib/PublicPriceFeed.php:47; lib/ConnectionQuote.php:73 (each the same at 3767406, read here); docs/81:470, :481.
- **The feed cache (partH.py:128-132).** Carried, now asserted at both commits, since prices.php and shop.php are kept files. Read here: the same strings at 3767406 and d8aa5ce.
  - Why: RD15, RD20 and O15's check name the 10-minute cache.
  - Evidence: docs/81:474, :479; d8aa5ce prices.php, shop.php.
- **The brain and PERSONA (partH.py:133-136).**
  - Carried: fullLayout and feesIn at the pin (d8aa5ce lib/DishNetAiBrain.php:709), and `"products" => [], ` twice (S108:2372).
  - Add: tests/fixtures/fw_prompt.php present at the pin. The "what did not" sentence now says that A10 and R16 apply FW's two declared replacements to the base's prompt.
  - Why: RD16 changes what A10 and R16 compare.
  - Evidence: docs/81:475; d8aa5ce tests/fixtures/fw_prompt.php:3-6.
- **webhook.php (partH.py:137-149).** Keep the QS counts (1, 0, 1, 1) at both commits. Replace the diff check (one removed line plus whQuoteFees) with "webhook.php identical at 3767406 and the pin".
  - Why: webhook.php is not in 5.18.109's delta, so `rm != [...]` raises. RD17: "QD22's text goes".
  - Evidence: QS counts read here, 1/0/1/1 at both commits; docs/81:476.
- **The worker's no-AI reads (partH.py:150-153).** Re-run on 3767406..d8aa5ce: 0 NoAi or noAiList lines (read here). Add a guard for H7's "no drain" sentence: no `burst` line in the worker's diff (0, read here) and lib/BurstMerge.php identical.
  - Why: The FAILED lead's 092 sentence and the rollback's "no drain" both rest on these facts.
  - Evidence: `git diff -U0 3767406 d8aa5ce -- workers/AiReplyWorker.php` (+402/−6); `git diff --quiet` on lib/BurstMerge.php.
- **LM's same-file rule (partH.py:154-158).** `sorted(lmf & d108) != ["webhook.php"]` becomes `lmf & d109 == []`, with 21 files still. The p105 text loses "webhook.php the one file of its 21 that 5.18.108 changes".
  - Why: RD18.
  - Evidence: LM_HUNKS block (S108, one occurrence): 21 files, intersection with the 109 delta [] (read here); docs/81:477; S108:183-184.
- **The root scripts the steps name (partH.py:159-175).** Read at the development checkout's HEAD, as partH108 did (partH.py:76).
  - Drop qf-wording-switch-on.sh and qf-wording-restore.sh (QD25). Drop N-QF13's archived lines, unless N-QF13 is still named.
  - Assert scripts/fw-wording.sh: it asks for a typed YES, its LOG_DIR is /root/dnb-sales, it refuses while a deploy script runs, and it has --restore (fw-wording.sh:17-20, :24, :45, :73, :128).
  - Assert scripts/fee-wording-readings.sh: N-FW3 and LOG_DIR (fee-wording-readings.sh:46; .php:537-538).
  - Assert scripts/part-e-readings.php: N-V1–N-V3 (:184-222).
  - Assert scripts/lib/ai_check.php: the withheld-record flag (:374-377) and QF-CK1 and QF-CK3.
  - Assert at the pin: tools/seed_knowledge.php has --refresh-seeded, --only and --dry-run (d8aa5ce tools/seed_knowledge.php:13-24), and tools/knowledge_seed.json holds TBC_REGULATORY, RULE_NEVER_CALCULATE_TAX, FEE_REGULATORY and TOTAL_TO_GET_CONNECTED. FEE_REGULATORY is new at the pin: 0 at 3767406, 1 at d8aa5ce.
  - Why: RD22's steps name these tools and their logs. RD23 forbids qf-wording-switch-on.sh.
  - Evidence: docs/81:481-482; docs/80:497-510; owner-decisions.md:47.
- **What the earlier parts leave for partH (partH.py:177-188).**
  - rb_pre108 and rb108 become partR's rb_pre109 and rb109 (RD19, RD21).
  - rb_kq must also answer for existing_customer_enabled, winback_ended_enabled and customer_standing_enabled. It reads the `ns=` places of an LK reading (S108:8960-8964), so partNS must put E, V and U there (RD8, RD10).
  - The DV check `doc.t.count("$" + v) != 0` must expect 1 for QF_FEES_ON_CMD and QF_FULL_ON_CMD before the owner block is replaced (S108:16328, :16334 print each once), or run after it.
  - It must also cover partDV's new display variables for RD22's commands.
  - `mg != ["na"]` becomes partMG's 5.18.109 set, na plus the 093 case(s) of RD6.
  - Why: The source now holds 5.18.108's owner block, and RD5 and RD6 revive the 093 cases.
  - Evidence: S108:8995-9003 (owner_cmds and the QF DVs), :9018, :9112; S108:8571-8572 (MG_SAY=na alone); docs/81:464-465, :478, :480-481.
- **Every partH anchor must be re-anchored on S108's text: 5.18.108's partH wrote each of these, and its edits are not re-run.**
  Each anchor was found once in S108, measured here:
  - H1: S108:3-28, from "# deploy-5.18.108.sh — on Uganda, the AI quotation carries the staff summary's fields" to "#            classes).".
  - H2:
    - S108:44-45 "…5.18.107, put back, handles each exactly as 5.18.108\n#            does,";
    - S108:50-51 "…and, since\n#            5.18.108, the ids of the uCRM service plans marked archived (root docs/77 §QF.15.3 QD18); the one kind\n";
    - S108:110-111 "…no plan, no surcharge, no attribute. No key is ever set by these\n#            checks —\n";
    - S108:113-115 "…rollback (root docs/77 §QF.15.4). The archived plans (SA-G1, SA-CA1; QD18) …\n#            GETs return:\n#            no request is added for them.\n".
  - H3:
    - S108:117-188, from "#   5.18.108'S OWN CHECKS (root docs/77 §QF.15)." to "#            --after-only; LM-RB1 after a rollback to 771a3c1: the masked form still there.";
    - S108:197-198 "(\"they continue under 771a3c1\n#            as their switches say\").".
  - H4: S108:325-334, from "#            id 0 in the cart. After a rollback: QC-RB1, re-pointed to 5.18.108 (root docs/77 §QF.15.1): no file 771a3c1" to "#            own card says so).".
  - H5:
    - QL S108:336-337;
    - the catalogue's rollback S108:348-359 (end "#            put-back, which counts nothing, runs no switch tool and writes no setting.");
    - QS S108:361-383 (end "#            771a3c1 tracks names them.");
    - TN S108:385, :387, :401-402;
    - Q S108:404-407, :419-420;
    - 5.18.98 S108:432-433;
    - BR1 S108:447; BK1 S108:449-450;
    - A24 S108:463; the tests sentence S108:467-473; P0 S108:485.
  - H6:
    - the switches paragraph S108:505-522 (end "…plugin WhatsApps every new quote to its customer.");
    - the commit S108:524-529 (end "…folder outside data/. Its master.php and main.php are checked byte for byte (A0).");
    - the live line S108:531.
  - H7:
    - S108:533-548 (from "# Before the deploy (root docs/77 §QF.15, §QF.16): 5.18.107 is live" to "…(root docs/44 §16.9).");
    - S108:551 "# quarantine's --check has PASSED after 5.18.107's deploy;";
    - S108:556-562 (end "# --check, its own command (the summary prints it):");
    - S108:566-581 (end "# its own command, its log in /root/dnb-report:");
    - S108:590-622 (end "# hand (PUTBACK_CMD) also writes no setting; every message that prints it prints the put-back paragraph first.").
  - H8:
    - --after-only S108:625-644 (end "#                        (its step 7)");
    - --move-list-only S108:645;
    - --redeploy S108:648-654 (end "…are reported as found. Without it the deploy is the same — BR1 notes the files");
    - --check S108:655-659;
    - --quote-company-off S108:664;
    - --clear-switches S108:680-682;
    - --rollback S108:687-701 (end "…the by-hand put-back of 5.18.107's code, which writes no setting").
  - H9: S108:713-715, :720, :731.
  - H10:
    - S108:733-734 (start "# Stages:  A before-evidence: the release delta by its pinned sha256, no migration added, and 089–092 at the pin by");
    - S108:736-737; S108:752-755; S108:759-762; S108:763-764; S108:774-775; S108:777-781; S108:789-792; S108:800-802; S108:807-814.
  - H11:
    - names S108:16006-16014;
    - what changed S108:16140;
    - the what-did-not subs and the migrations line, all inside S108:16144-16145;
    - the cash-sheet line S108:16162;
    - check it S108:16172-16175;
    - the screens S108:16182-16191 and :16194-16199;
    - your steps S108:16203-16211;
    - a step behaves S108:16227;
    - deploy again S108:16233-16238;
    - NOT YET S108:16258;
    - the owner block S108:16261-16384. This is a `between` whose end anchor, "# 5.18.98 — after a PASSED deploy or --after-only whose G3" (S108:16385), is carried text.
  - H12:
    - the lead S108:16245-16254. This is a `between` whose end anchor is the PASSED line at S108:16255, carried text;
    - the FAILED line's `$( if [ "${MG_SAY:-}" = "na" ]; then …` at S108:16260.
  - Why: Every anchor in partH.py names 5.18.107's or 5.18.106's text ("# deploy-5.18.107.sh — on Uganda, the quotation built in code,", partH.py:216; "rb_pre107", :577; "root docs/76 §K", :896; …). None of it is in S108.
  - Evidence: partH.py:216, :220-235, :307-313, :327-401, :404-432, :437-488, :529-577, :596-655, :668-916; S108 lines as listed.
- **H1, the title and the release paragraph (S108:3-28).**
  - The title: "# deploy-5.18.109.sh — " (ctx h_title) over 5.18.108 (live), nothing written; or roll it back to 5.18.108, nothing written, after Part QF's two switches and E, V and U's are off.
  - The paragraph:
    - Part FW and O15 are in force from the copy: the quotation line and the code defaults, the withheld product on Uganda, the follow-up scan's strip, and the prompt's two Uganda edits. O15 does nothing until ai_plan_exclude_ids is set.
    - Parts E, V and U are built and OFF (existing_customer_enabled, winback_ended_enabled, customer_standing_enabled). V off makes no uCRM request at all.
    - Part QF's two switches stay off: the switch-on is suspended (docs/77 §QF.15.9).
    - K, Q and W.1 are kept as found.
    - One migration, 093: additive, applied at the first boot, read by nothing.
    - The live tax texts hold O-9's sentence; the owner's scripts/fw-wording.sh writes FW's after the deploy (O-10).
    - The script refuses while either QF switch or any of E, V and U reads on.
    - "Files, against 3767406: 72 changed, 17 added — 89 (the added ones 14 tests, two lib classes and migration 093)", read off Git.
  - Why: RD23. Every clause of S108's paragraph is 5.18.108's: the archived skip as the change from the copy, QD18's refusal, "NO MIGRATION", 41/11/52.
  - Evidence: S108:3-28; docs/81:443-455 (§R.6.2), :482; d8aa5ce:SAFETY.md:545-584; owner-decisions.md:38.
- **H2.**
  - QC-RB2's put-back line reads "5.18.108, put back, handles each exactly as 5.18.109".
  - The archived-plan ids sentence (S108:50-51) is re-pointed to what partSA109 still prints by id. Add O15's two uCRM plan ids, which the owner block prints in its set_config step (RD22).
  - "(root docs/77 §QF.15.4)" becomes "(root docs/81 §R.6.4)". The archived-rows sentence becomes FW-CA1's and O15-CA1's readings on the same rows, with no request added.
  - Why: The log rule lists every id the log carries, and RD22 prints plan ids 10 and 12.
  - Evidence: S108:44-56, :107-115; docs/81:470, :474, :481, :487-492; owner-decisions.md:62-65.
- **H3, 5.18.109'S OWN CHECKS (root docs/81 §R.6).** The paragraph replaces S108:117-162 and names:
  - **093's first apply** (RD5), revived from S107:111-121: MG-G1's two states, QF-G2's trial, neg093, MG-CA1's wait, MG-CA2 (a PARTIAL line is a FAIL), R7/db_mig109 and LK-CA2 +093. The statement count and the _schema_checks count are taken from partMG's reading of the pin's 093, never typed; S107's "7 statements" and "5 of 5" were typed in wip/derive-5.18.107/partH.py:123-124.
  - **NS-G1 and NS-B1** on QF's pair (RD7). The remedy is the installed off pair; the git-archive repair goes.
  - **E, V and U at stage A** (RD8): NO-GO, with the remedy from the pin's git archive in /tmp.
  - **RD9**.
  - **FW-G1 a–e** with the NOTAGGED attestation (RD12).
  - **The win-back note** (RD13) and **the revived follow-ups note** (RD14).
  - **SA's readings** (RD11; SA-G1 a capitals note).
  - **After the copy**: RD15's checks, RD16's PERSONA, AC_L1 (RD17), LM and ME (RD18).
  - **The rollback**: rb_pre109 and RB109 (RD19–RD21).
  - **Then 5.18.108's own checks and 5.18.107's**, carried, re-pointed or retired.
  
  The 5.18.105 paragraph (S108:164-188) changes in five places:
  - "since 5.18.109 the eight new keys" (RD10);
  - the LK key file becomes /root/dnb-5.18.109/lk-key-5.18.109 (RD1; written by partH108 at S108:179);
  - LK-CA2 accepts +093 where MG-G1 read it absent;
  - LM-G1 reads "in 3767406's", and none of its 21 files is changed;
  - LM-RB1 reads "after a rollback to 3767406".
  - Why: S108's text names NO MIGRATION, QD18, QD22 and QD25, the git-archive repair, "no 5.18.107 tool sets either new key", 771a3c1, and webhook.php changed. All of it is false for 5.18.109.
  - Evidence: S108:117-188 (QD18 :139-142, QD22 :148-149, QD25 :153-160, repair :157-158, "no 5.18.107 tool" :132-133); docs/81:460-480.
- **H4, QC-RB1 and QC-RB2 (S108:325-334).** Re-pointed to 5.18.109 (root docs/81 §R.6 RD4):
  - no file 3767406 tracks names one of the 17 files 5.18.109 adds — their basenames, read off Git, none qualified;
  - the control is the pin's tests/fixtures/r109_revert.php;
  - what reaches them: the new test sections by 3767406's test glob, tests only; the two lib classes required by nothing in 3767406; 093 reached by 3767406's MigrationRunner glob and passed over once applied (S107:313's wording, revived);
  - "5.18.108, put back, handles each exactly as 5.18.109 does".
  - Why: RD4 restores QC_TEST_GLOBS' migrations glob.
  - Evidence: git grep at 3767406 gives 0 files for each of the 17 basenames (read here; partA re-reads them). KycService and UcrmQuoteLines are not in the 109 delta. S107:308-319; docs/81:463.
- **H5, the carried paragraphs.**
  - Every "5.18.107's code", "5.18.107 installs" or "live plugin is 5.18.107" becomes 5.18.108; every 771a3c1 becomes 3767406.
  - The catalogue's rollback paragraph reads "A ROLLBACK TO 5.18.108 … 5.18.109 keeps the catalogue's code and its screen byte for byte". lib/UcrmCatalogue.php, lib/UcrmQuoteLines.php, lib/QuoteOrganization.php, lib/KycService.php and tabs/sales/ucrm_catalogue.php are not in the 109 delta.
  - QS reads "… 5.18.108 changes it elsewhere (whQuoteFees …) and 5.18.109 does not change it".
  - Q-CA1 covers its 89; Q-G1 and RB cover 72; all three read the 487.
  - The named kept list drops lib/QuoteTaxLine.php, and "the ladder and its tool among them" becomes "the ladder among them". The parenthesis becomes "(lib/QuoteTaxLine.php, tools/sales_followup.php, lib/PublicPriceFeed.php and tools/set_config.php are among the 72 it changes)".
  - "The 17 files it adds (14 tests, two lib classes and migration 093) have no 5.18.108 form".
  - The tests sentence names 5.18.109's own tests (the six sections with their mutants_ files, r109_revert.php and fw_prompt.php), then 5.18.108's (QB_build…YB_boundary, mutants_QF.php, r108_revert.php, section QF of test_quote_summary.php), then 5.18.107's.
  - "5.18.101 through 5.18.109 do not change" TN's rule: lib/SalesNumbersAdmin.php and tabs/engage/wa_ai_setup.php are not in the delta.
  - Why: Names, counts and the base have moved. As carried, the text would call QuoteTaxLine and the tool kept, and webhook.php changed.
  - Evidence: S108:336-485; d8aa5ce:tests/test_quote_summary.php still holds "// ── QF. 5.18.108 (root docs/77 §QF.5)" once (read here).
- **H6.**
  - The switches paragraph (S108:505-522) cites (root docs/81 §R.6.4). It drops "the plan operation and the surcharge of root docs/77 §QF.16 come only in the switch-on session … (QF-O16)" (S108:514-516). Its "The uCRM catalogue needs no step: 5.18.109 changes nothing of how it is read" is still true: the catalogue code is not in the delta.
  - The commit paragraph: "on release/5.18.109, is cut on 3767406 (5.18.108, live): 89 files — 72 changed, 17 added (14 tests, two lib classes and migration 093)". Stage A refuses any migration but 093, which must be exactly one, added and never modified, at its sha256 and md5, with 089–092 held. This is S107:500-506's form, re-pointed.
  - The live line: "5.18.108 must be the live plugin … deploy 5.18.108 first".
  - Why: RD23 forbids plan-operation and surcharge text. RD5 changes A0's rule.
  - Evidence: S108:505-531; docs/81:464, :482.
- **H7, before the deploy (S108:533-548).** The paragraph states:
  - 5.18.108 is live: copy 18 Dec 19:33:49 UTC; second --after-only PASSED 20:18:45 UTC; the quarantine's --check begun after that copy PASSED 20:23:35 UTC (A14). The first --after-only (19:54) failed QC-ON3 on pre-release uCRM data.
  - Part QF's two switches are off (NS-G1, NS-B1). 5.18.108's own set_config manages both, so the remedy is its off pair, connection_quote_full_enabled first (RD7).
  - existing_customer_enabled, winback_ended_enabled and customer_standing_enabled are absent; any on is NO-GO, naming the places. 5.18.108's set_config refuses all eight new keys, so only a generic writer can have set one. The remedy is 5.18.109's own set_config from the pin's git archive, in the run's /tmp (RD8, RD9).
  - After GO and before DEPLOY is typed, the owner types NOTAGGED (RD12e); --check says it will be asked.
  - K, Q and W.1 are kept as found.
  - "A --check first is wise": MG-G1 (093 absent, or present and whole), NS-G1, E/V/U, FW-G1, the win-back note, the revived follow-ups note, LK-G1, LM-G1 and LM-G2.
  - "before the rollback command, Part QF's two switches and E, V and U's off, each alone" (RD19).
  
  The deploy line (S108:551) reads "after 5.18.108's deploy". N-QF13's "archived exactly true" sentence and QD18's refusal go (S108:536-539).
  - Why: RD11 makes SA-G1 a note. RD7 and RD8 change who can clear which switch. As carried, the text says "no 5.18.107 tool sets either (its set_config refuses both keys; QD11)" (S108:542).
  - Evidence: docs/07-change-control.md:17521, :17857, :17907, :17913; docs/81:460, :466-468, :471; owner-decisions.md:49.
- **H7, --after-only and the owner paragraph (S108:556-562, :566-581).**
  - --after-only lists MG-CA1, MG-CA2 (093), NA-CA1, ME-CA1, ME-CA2, LK-AO (the eight keys), FW-CA1, O15-CA1 and RD15's other readings. It runs "again after each of the owner's steps (root docs/81 §R.6 RD22)", where S108 said "…§QF.16 (its step 7)".
  - The owner paragraph is rewritten from RD22, by part and by docs step number:
    - same day: fw-wording.sh, Knowledge Base part 1 with --dry-run first, O15's set_config ai_plan_exclude_ids 10,12, and the checks;
    - next: H0 and H0b;
    - then, once docs/80 §FW.3.10 steps 1–3 are done: Part QF's switch-on in its order, with Knowledge Base part 2 and its checks;
    - last: H0c, or first where RD13 read win-back sending.
  - It drops the surcharge, the plan operation, the billing check (QD33) and QD25. "both off only before a rollback (QD14)" (S108:579) becomes docs/80's two choices: full layout off alone for a short fault, or both off, connection_quote_full_enabled first, for a longer pause.
  - Why: RD22 and RD23. docs/80:521-529 replaces docs/77's remedy.
  - Evidence: S108:556-581; docs/81:481-482; docs/80:497-533; owner-decisions.md:47-56.
- **H7, the rollback paragraph (S108:590-622).**
  - Before it, each alone, through 5.18.109's set_config, logging in /root/dnb-5.18.109 and printed only where LK-RB0 reads on or unread: connection_quote_full_enabled 0, then quote_fees_enabled 0, then existing_customer_enabled, winback_ended_enabled and customer_standing_enabled 0. ai_plan_exclude_ids stays.
  - The tax texts are read one class per key. FW's sentence with an amount, O-9's, or the interim, as one text, is "true under 5.18.108's live block: nothing to restore" (O-PAUSE). A mixed set is named. No wording restore is printed.
  - No drain: 3767406 runs the same burst code (asserted, above). Once ROLLBACK is typed, 3767406 is put back and nothing is written.
  - What comes back (RD20):
    - FW's list: the URA/UCC quotation line, the withheld product as a one-time hardware item in the assistant, the feed, the tools API and the import unless deleted, the prompt's TAX rule, and the "ucc" closings;
    - O15's plans in the list;
    - E and U ignored;
    - win-back on status 3, else 5.
  - What stays (RD20):
    - 093's table, column, row and file;
    - the Knowledge Base rows as refreshed;
    - the owner's acts in uCRM;
    - "v10 is 5.18.108's own";
    - the open YES windows, counted.
  - A QF switch left on is cleared with the installed off pair (RD7). E, V or U left on is inert under 5.18.108, but before any --redeploy it needs 5.18.109's set_config from the pin's git archive (RD8).
  - "A later deploy of 5.18.109 goes with --redeploy, only with Part QF's two switches and E, V and U off".
  - Drop QD30's undo, QD25, the git-archive repair for QF, "5.18.108 is 5.18.107 but for the archived-plan skip", and "the switch-off itself leaves the fees under HARDWARE …".
  - Why: RD19–RD21 and RD23 ("no QD30 undo").
  - Evidence: S108:590-622 (QD30 :605-609, QD25 :595-596, :615-617, repair :613-615); docs/81:478-480, :482; docs/80:442-449.
- **H8, the options.**
  - --after-only (S108:625-644): MG-CA1 and MG-CA2 (093, with its wait) and NA-CA1 (092's reader); RD15's checks and LK-AO's note on the eight keys; "After a PASSED run its summary prints the owner's steps in O-4's order (root docs/81 §R.6 RD22)"; "again after each step".
  - --move-list-only (S108:645): "while 5.18.108 is live".
  - --redeploy (S108:648-654): MG-G1 reads 093 present and whole, since a rollback leaves it. NS-G1 refuses on QF's pair and RD8 on E, V and U. The attestation is asked again. QF's pair goes off with either release's set_config; E, V and U with 5.18.109's, before the rollback, or from the pin's archive after it.
  - --check (S108:655-659): MG-G1, NS-G1, E/V/U, FW-G1 (the attestation announced), RD13, RD14 and SA. SA-G1 is a note.
  - --quote-company-off (S108:664): "5.18.109 … as 5.18.108".
  - --clear-switches (S108:680-682): "(root docs/81 §R.6.4) … 5.18.109 never clears".
  - --rollback (S108:687-701): rb_pre109 as above, then "5.18.108 (3767406) put back", RB109 (RD21), QC-RB1 over the 17 files, and "the ledger the same, 093 stays".
  - Why: Each option names 5.18.108's machinery or omits 093, E, V and U.
  - Evidence: S108:625-701; docs/81:464, :467, :471, :478-480.
- **H9 (S108:713-715, :720, :731).**
  - The keys it never switches or sets gain the eight new keys, the three tax texts (ai_fact_kit_taxes, ai_fact_prices, connection_quote_tax_line) and the Knowledge Base rows.
  - "it runs no wording script" is added.
  - "(root docs/77 §QF.15.4)" becomes "(root docs/81 §R.6.4)" in both places.
  - "apply or undo a migration" stays: 093 is applied by the plugin's own runner, not by this script.
  - Why: R.6.4: "every switch, the wording, the Knowledge Base and O15's ids are the owner's own commands".
  - Evidence: docs/81:487-492; S108:713-731.
- **H10, the stages.**
  - A (S108:733-734): "one migration added (093, by its sha256 and md5, never modified), and 089–092 at the pin by sha256 and md5 (A0)", in S107:674-675's form.
  - A's 5.18.108 readings (S108:752-755): MG-G1 (093 absent or whole), QF-G2's 093, neg093 and NA-G1 (refusals); NS-G1 and E/V/U (refusals); FW-G1, RD13, RD14 and SA (notes; SA-G1 a capitals note).
  - B (S108:759-762): the NOTAGGED attestation before DEPLOY (or wherever partSA places it); rb_pre109.
  - V (S108:763-764): "as 5.18.108 … RB109 once verified; Part QF's two switches and E, V and U read off since stage A". 093 stays applied after V1 (RD25).
  - R (S108:774-775): MG-CA1, MG-CA2, NA-CA1, ME-CA1, ME-CA2 and RD15's checks.
  - R7 (S108:777-781): "R7 the ledger with 093 added (a first deploy, db_mig109) or the same (a redeploy)", in S107:716-719's form.
  - RB (S108:789-792): "5.18.108's files by sha256 where 5.18.109 changed them (Q-G1's set of 72), … the 17 files 5.18.109 adds on disk, named by nothing 3767406 tracks".
  - F's names (S108:800-802) and F's summary (S108:807-814): 5.18.109's own codes first; the FAILED lead "NA-CA1's probe-1 throw (QD7) or 093's ledger fact (RD6)"; the owner's steps in O-4's order; the rollback with QF's pair, then E, V and U off.
  - Why: Every stage line names "no migration added", QD18 or rb_pre108.
  - Evidence: S108:733-814; S107:674-675, :716-719; docs/81:464-465.
- **H11, the summary lines.**
  - **names** (S108:16006-16014): 5.18.109's own codes first, then 5.18.108's. SA-G1 and SA-CA1 are re-pointed or retired by partSA, and RB108 becomes RB109. The new first line must be handed to partZ, whose NAMES_LINE mirrors S108:16006 (partZ.py:93-94).
  - **what changed** (S108:16140):
    - from the copy, Part FW (the quotation line, the withheld product, the strip, the prompt's two edits) and O15 (inert until set);
    - 093, unused;
    - win-back makes no uCRM request until winback_ended_enabled;
    - built and OFF, E, V and U;
    - QF's pair as found.
    
    In --after-only, add rb_kq of E, V and U on LK_AO_LINE beside QF's. The archived skip moves to "as under $BASELINE_VERSION".
  - **what did not** (S108:16144):
    - "webhook.php $BASELINE_VERSION's byte for byte" returns;
    - "no migration added" becomes "093 added by the plugin's own runner the only change of its ledger (R7, MG-CA1)";
    - "(Part QF's two switches and its texts …; root docs/77 §QF.16)" becomes the eight keys and the tax texts (RD22);
    - "Part QF's two switches off (NS-G1, NS-B1)" gains E, V and U;
    - "5.18.104 through 5.18.109";
    - A10/R16's prompt sentence gains FW's two declared replacements (RD16).
  - **migrations** (S108:16145): "093 (two objects, read by nothing in this release), applied by the plugin's own runner at its first boot after a first deploy, or by an earlier deploy (MG-G1, MG-CA1, MG-CA2, R7); 089–092 as before", in S107:16064's form.
  - **cash sheet** (S108:16162): "5.18.108, put back".
  - **check it** (S108:16175): "again after each of the owner's steps (root docs/81 §R.6 RD22)".
  - **the screens** (S108:16182-16191, :16194-16199), on Uganda from the copy:
    - the quotation line is QuoteTaxLine::TEXT. It is "All prices are inclusive of all taxes." at d8aa5ce lib/QuoteTaxLine.php:34, against 3767406:27;
    - the withheld product leaves the assistant, the website chat, the feed after its cache, the shop and the tools API;
    - once each E, V or U switch is on, its behaviour;
    - QF's switch-on as before.
  - **your steps** (S108:16203-16211): the logs — set_config commands in $OUT, fw-wording.sh and fee-wording-readings.sh in /root/dnb-sales, part-e-readings.sh in /root/dnb-sales, dnb-ai-check.sh in /root/dnb-ai — and the order of RD22.
  - **a step behaves** (S108:16227): "the ladder and its tool are $BASELINE_VERSION's byte for byte" is false: tools/sales_followup.php changes (+8: its show prints E, V and U). Say the ladder is unchanged, the tool's show gains E, V and U, the strip reopens follow-ups the old wording closed, and V off makes no request. QF's §QF.7.3 clause stays.
  - **deploy again** (S108:16233-16238): adds E, V and U and RD8's remedy.
  - **NOT YET** (S108:16258): "(root docs/81 §R.6 RD22)".
  - Why: Each states 5.18.108's facts as 5.18.109's.
  - Evidence: S108:16006-16258; d8aa5ce:tools/sales_followup.php (diff +8); docs/81:443-455, :474-475, :481.
- **H11, the owner block (S108:16261-16384) is replaced whole by RD22.** Each step is under its part's name, by docs step number, and keyed:
  - **fw-wording.sh** prints while the texts read O-9's or the interim sentence, and "done" once they read FW's with an amount.
  - **Knowledge Base part 1**: the dry run, then the write.
  - **O15**: ai_plan_exclude_ids with "10,12". These are owner-supplied ids, not Git: the derivation takes them from docs/81:481, asserted at the development HEAD, and from owner-decisions.md:62-65.
  - **The checks**: $AFTER_CMD, then dnb-ai-check.sh and fee-wording-readings.sh (N-FW3) named in plain text.
  - **H0 and H0b**: printed while their switches read off, "done" while on, nothing when unread.
  - **Part QF's switch-on**: QF_FEES_ON_CMD, then QF_FULL_ON_CMD only where QF_AO_Q reads on, as S108:16319-16339 does. Then Knowledge Base part 2 and its checks. Its off/off, on/on and unread states are kept for QF's pair.
  - **H0c**: last, after N-V1–N-V3 are re-read, or first where RD13's state-file reading says win-back was sending.
  - Every write command is a partDV display variable, alone, with text between, under owner_cmds. fw-wording.sh needs no DB_OWNER (fw-wording.sh:7).
  - No product name, plan name, amount or UGX is printed: Z23 refuses UGX in the owner's steps (partZ.py:498).
  - The REDEPLOY note (S108:16284-16287) goes or is reworded for 5.18.109's keyed steps.
  - Why: RD22 ("§QF.16 is never printed") and RD23.
  - Evidence: S108:16261-16384; docs/81:481-482; docs/80:497-533; docs/81:4548-4573 (§K H0–H0c); owner-decisions.md:47-56.
- **H12, the FAILED lead and line (S108:16245-16254, :16260).**
  - Keep NA-CA1's 092 case (MG_SAY=na).
  - Add RD6's 093 case(s), set by partMG and revived from S107:16172-16185 (mg, log). Each names the ledger fact; says nothing in this release reads 093, so no reply stops; and says the runner never re-runs 093 and every redeploy is refused until it is repaired by hand.
  - On the FAILED line, the na branch's "Part QF's two switches off first" gains E, V and U (RD19). The 093 cases take the else branch ("do not roll back on your own unless staff or customers are affected").
  - The result check `t.count('[ "${MG_SAY:-}" = "na" ]') != 2 … t.count("    na) echo") != 0` (partH.py:934-935) is re-derived from partMG's set.
  - Why: A lead that says "no reply" for 093 would be false (RD6).
  - Evidence: docs/81:465; S107:16156-16190; S108:16245-16260.
- **The result checks and ctx (partH.py:920-982).**
  - Required strings: 5.18.109's title, "5.18.109'S OWN CHECKS (root docs/81 §R.6).", the new owner heading, each RD22 display-variable echo in order, and "5.18.108 must be the live plugin:".
  - Forbidden in the header and summary:
    - RD23's texts: §QF.16 anywhere in the summary; "qf-wording"; "QD30"; "surcharge"; "plan operation";
    - Parts H, S, N, L and XT's switches and steps: price_hi_enabled, lead_ask_enabled, lead_contact_enabled, followup_same_day_enabled, H1–H3 and docs/78 §XT.4.14 (docs/81:4575-4600);
    - 5.18.108-only wordings: "NO MIGRATION", "QD18", "QD22", "QD25", "771a3c1", "rb_pre108", "RB108", "(41)", "(492)", "(its 52".
  - Removed from partH108's forbidden lists, because 5.18.109 needs them back: "one migration added", "MG-CA2 and NA-CA1" (partH.py:946), "    mg) echo", "    log) echo" and "webhook.php $BASELINE_VERSION's byte for byte" (:955).
  - ctx: h_title, h_steps (the list of RD22's DV echo lines), h_own and h_owner_head become 5.18.109's. partZ.py:84-94 and keepcheck108.py:1313 compare these.
  - Why: RD23 says keepcheck and partZ refuse those texts. partH's own checks must not refuse 093's revival.
  - Evidence: partH.py:920-982; partZ.py:84-94, :675-677; keepcheck108.py:1313; docs/81:482.
- **clean() and NAMES (partH.py:31-32, :66-71).** NAMES becomes 5.18.109's private words:
  - O15's two plan names (owner-decisions.md:62-63);
  - "UGX", and any digits run the source lacks;
  - the product names, per Questions.
  
  §QF.16's plan names and amounts may stay as harmless guards.
  - Why: The header's log rule (S108:46-49), and Z23's count of the pin's catalogue names. The pin's one catalogue fee is "Regulatory Fee", and S108 holds 0 of it.
  - Evidence: partZ.py:477-498, :619-654; d8aa5ce:assets/shop/catalogue.json (kind fee: one name); counts read here in S108: "Regulatory Fee" 0, "Support Charges" 0.

**Retires.**
- **The §QF.16 owner block** (S108:16261-16384). This covers:
  - steps 0–7;
  - the surcharge (:16289-16295);
  - the plan operation and QD30's undo (:16296-16305);
  - the billing check (QD33);
  - the standard records;
  - QD25's scripts (:16342-16348);
  - the REDEPLOY note (:16284-16287);
  - QF_AO_* as the block's only key.
  - Why: RD22 and RD23.
  - Evidence: docs/81:481-482; docs/80:531-533 ("Gone from docs/77's switch-on …").
- **partH108's guards on qf-wording-switch-on.sh and qf-wording-restore.sh** (partH.py:167-175), on SAFETY.md's 5.18.107 sentence (:121-122), and on webhook.php's whQuoteFees hunk (:144-149).
  - Why: These are QD25's tools, 5.18.108's SAFETY claim, and 5.18.108's webhook delta.
  - Evidence: docs/81:482 (no qf-wording-switch-on.sh); webhook.php identical at 3767406 and d8aa5ce.
- **The 5.18.108-only texts:**
  - NO MIGRATION (S108:117-125);
  - QD18's refusal (S108:11-13, :139-142, :536-539, :657-659, :754-755);
  - QD22's AC-CA2 comparison (S108:148-149);
  - QD25's restore (S108:153-160, :595-596, :615-617);
  - the git-archive repair for QF's pair (S108:157-158, :613-615, :694-695);
  - "both off only before a rollback" (S108:579);
  - QF-O16's plan and surcharge sentence (S108:514-516);
  - "5.18.108 is 5.18.107 but for the archived-plan skip" (S108:604-611);
  - "webhook.php's other changes act only under quote_fees_enabled" and "no migration added" (S108:16144-16145).
  - Why: RD7, RD11, RD17, RD19 and RD23; docs/80 §FW.3.10's fault choices.
  - Evidence: docs/81:466, :470, :476, :478, :482; docs/80:521-529.

**Added for 5.18.109.**
- **Texts for Parts E, V and U** (built, OFF): the NO-GO at stage A with RD8's remedy; their switch-off before a rollback; the H0, H0b and H0c steps; and win-back's "off means no request".
  - Why: RD8, RD19, RD22 and RD23. See H1, H3, H7, H8, H10 and H11 above.
- **Texts for FW and O15**, from the copy: FW-G1 a–e with the typed NOTAGGED attestation; FW-CA1; O15-CA1; the set_config refusals on a copy; and RD13's and RD14's notes.
  - Why: RD12–RD15.
- **093's first-apply texts**, revived from S107:111-121, :674-675, :716-719 and :16064, re-pointed. Their counts come from partMG's reading of the pin's 093.
  - Why: RD5. wip/derive-5.18.107/partH.py:123-124 typed "5 of 5" and "7 statements"; 5.18.109 may not type them.
- **New Git guards:**
  - the eight set_config keys at the pin, none at 3767406, and the QF pair at both;
  - win-back's off branch at the pin and statuses 3 and 5 at 3767406;
  - ExistingCustomer::LIVE_STATUSES = [1, 3] (d8aa5ce lib/ExistingCustomer.php:26);
  - tools/sales_followup.php's three show lines for E, V and U;
  - the root scripts (fw-wording, fee-wording-readings, part-e-readings N-V, ai_check), seed_knowledge.php's options and the four knowledge keys;
  - webhook.php and BurstMerge identical;
  - the report wrapper's seven inputs outside the delta;
  - LM ∩ delta = [].

**Questions.**
- **Test numbers for H0 and H0b.**
  - docs/81 §K H0 says to check from a number uCRM holds for exactly one client with an active service, "not on the staff list" (docs/81:4552-4558). The cut map (cut-map-questions.json "Test numbers…") agrees.
  - S108's printed rule is "Every test chat comes from a staff number only" (S108:16283, QD33). docs/80:509 keeps staff-only for QF's chats.
  - RD22 does not say how the H0 and H0b checks are worded.
- **Product names in partH's texts.**
  - The header's log rule forbids a product's name in the log (S108:46-49). Z23 counts the pin's catalogue names, and "Regulatory Fee" is that name; S108 holds 0.
  - Does partH describe FW as "the kit's one-time fee" and "the withheld product (docs/80 §FW.3.3)", or does Z23 gain an allowance?
  - The same question covers FW-G1's own output (RD12b).
- **What --after-only reads to key fw-wording.sh** ("while the texts read O-9's or the interim sentence").
  - LK-AO holds 16-hex HMACs (S108:177-180), which cannot be classed by pattern.
  - rb_qw classifies, but by a sha prefix and the pin's code (S108:8918-8956), which RD24 retires for amounts.
  - §R.6 names no after-mode class reading.
- **O15's "done"**: does LK-AO compare ai_plan_exclude_ids with HMAC("10,12"), or only report "set since the deploy"?
- **Where RD13's win-back reading lives for --after-only** (which state-file key), so that H0c can be printed first.
- **The Knowledge Base dry run**: a display variable or plain text? It writes nothing, but it needs DB_OWNER and docker exec. QD24 named read-only commands in plain text.
- **RD12e and RD23 against the text RD5 and RD6 require.** RD12e requires the "No Auto Reply" attestation, and RD5 and RD6 name 093 (`093_price_hi_lead_ask.sql`, `wa_price_hi`, `lead_ask_at`) and section PH. All of these contain XT or H words. partZ's and keepcheck's refusals must allow them. Should the printed 093 lead name the objects, or only "093 and its table and column"?
- **"no plan, no surcharge"** (S108:110, :720) and "surcharges" (S108:513) are negations, not steps. Do they count as RD23's "surcharge" text?
- **The new owner-steps heading** and the h_steps list (partZ OWNER_HEAD and STEPS, keepcheck K5): which strings?
- **partMG's MG_SAY set for 093** (absent after the wait, not whole, a PARTIAL line). Does any of them change the FAILED line's rollback advice?
- **SAFETY.md's two lines contradict the pin's code.** d8aa5ce:SAFETY.md:579 ("Off: 5.18.108's statuses 3 and 5") and :597 ("E, V and U off is 5.18.108, byte for byte") contradict lib/WinBack.php:46-51. partH must not assert either. Fixing the release file is a re-cut question (docs/81:416-421).
- **"about 300 follow-ups a month"** is a design figure (docs/81:449-451, :473; docs/80 §FW.5.2), not a count this run measures. Should the summary quote RD14's stage-A note instead of a typed figure?
- **SA-CA1's fate**, which RD11 leaves unsaid, decides the names line and H10 R.


## partZ (wip/derive-5.18.108/partZ.py) — the rules asserted over the whole result, Z1–Z24 and their 56 weakened copies

**What it did for 5.18.108.** Evidence: pZ:n = wip/derive-5.18.108/partZ.py line n; S108:n = scripts/deploy-5.18.108.sh as committed in 309111b (16,463 lines, sha256 e0851a10aeb3714d…, the same as the working file); S107:n = scripts/deploy-5.18.107.sh; D81:n = docs/81-uganda-price-hi-same-day-leads-5-18-109-design.md; D77:n = docs/77-uganda-quotation-fields-5-18-108-design.md; D80:n = docs/80-uganda-fee-wording-5-18-109-design.md; OD:n = wip/build-5.18.109/owner-decisions.md; "the pin" = d8aa5ce, paths under dishnet-hybrid-sudan/.

partZ ran last, as a check only, and made no edits. It ran Z1–Z24 over the result and reported every failure together (pZ:250-521). It then ran 52 CONTROLS (pZ:545-616) and 4 private Z23 controls built from Git (pZ:660-668), 56 in all. Each control had to be refused by its own rule alone, for its own reason (pZ:690-694), and every rule had to have at least one control (pZ:695-696).

The rules:
- Z1: the switch tool only through qf_tool's show, --check or doctor; the wrapper only in printed text.
- Z2: exactly 7 set_config --key runs in code — Q-CA6's, owner_cmds' 4 on/off assignments and its 2 QF repairs.
- Z3: the rb_pre108/rb108 rollback shape.
- Z4: no writer except SLR_PHP's one ->save(.
- Z5: 85 retired names (CODE_RETIRED).
- Z6: --clear-switches is refused with exit 64.
- Z7: codes — 26 NEW_CODES printed, 14 RETIRED_CODES not printed, RB107 named only as "RB107 as RB108".
- Z8: no "numbers again".
- Z9: no quiet grep from a pipe, and at least 28 here-strings.
- Z10: no slot left.
- Z11: NOT YET belongs to ME-CA1 alone, with exit status 3.
- Z12: ME-CA1's NOT ESTABLISHED is a note.
- Z13: stage R's five calls, in order.
- Z14: identity, including the measured history count HIST = 254 (pZ:131).
- Z15: no two printed commands are adjacent.
- Z16: §QF.16 step 5's on pair is printed after a PASSED --after-only.
- Z17: the re-pointed texts are present.
- Z18: 28 gone wordings (T8_GONE), checked with echo continuations joined.
- Z19: apostrophes inside ${…:-…}.
- Z20: the 7 display variables.
- Z21: 092's first-apply paths are gone (QD5).
- Z22: the QF off pair and the repair pair print full first.
- Z23: nothing private — amounts from D77 §QF.16 and names from the pin's catalogue, both read from Git.
- Z24: uCRM is reached only through DnbGetOnly.

apply() first checked what earlier parts handed over (pZ:671-684): partDV's DISPLAY_VARS, partH's h_title/h_steps/h_own/h_owner_head, partMG's mg108 (retired_code, gone_text) and partR's 12-hex qf_interim_sha.

**Carried unchanged.**
- **The mechanism.** These carry as written: `_code`, `_body`, `_ordered`, `_joined`, `_defaults`, `_rep` and `_at`; the CONTROLS loop; the "every rule has a control" assert (pZ:202-247, :524-535, :689-697); and SAYS, SAID, TRAIL, CMD, TXT, HCMD and QUIET (pZ:62-69).
- **Rules carried byte for byte, with their controls:**
  - Z4 (pZ:306-311). Its anchor `$s = SqliteStore::create($__live); $s->save("kyc_config.json"` is SLR_PHP's (S108:2488 region) and exists in both S107 and S108.
  - Z6 (pZ:320-324; S108:1868-1869).
  - Z8 (pZ:338-341).
  - Z10 (pZ:176-178).
  - Z12 (pZ:356-361). COUNTS needs `ME-CA1 NOT ESTABLISHED — ` twice (S108:8457, :8499).
  - Z19 (pZ:429-436).
- **Z11's ONCE anchors (pZ:158-163).** All ten are in both S107 and S108, so they are carried (S108:1882, :1886, :16241, :16255, :16257, :16259, :16459-16460). NOTYET_CALL (pZ:90; S108:8467) is carried: RD5's MG-CA1 wait is not a NOT YET, as at 5.18.107. The only Z11 change is in "Must change" (its command regex).
- **Z14's two commit rules (pZ:378-384):**
  - 994d660 appears in code only as LM_CONTROL_COMMIT (S108:7918). RD18 changes none of LM's files (D81:477).
  - 7835906 appears only as "its wrapper pinned to 7835906" (S108:16214). derive108.py:47 pins the report wrapper there, and Git shows none of the ten report inputs (derive108.py:143-145, :151-153) changes between 3767406 and d8aa5ce (an empty `git diff --name-only` over the ten).
- **Z15's mechanism (pZ:391-408).** Its anchors are carried: `# Every command printed here stands alone on its line` (S108:16072), ROLLBACK (S108:16452) and ROLLBACK_CMD (S108:1764), all in both S107 and S108.
- **Z16's verdict order.** FAILED, OWN_IF, ECO_IF, ROLLBACK, PUTBACK, main (pZ:415-416). OWN_IF, ECO_IF and PUTBACK are in both S107 and S108 (S108:16272, :16400, :16456). The "check it prints --after-only twice before the --check" rule (pZ:417-419; S108:16172-16179) also carries.
- **Z13's STAGE_R (pZ:82-83).** All five anchors are in both S107 and S108 (S108:14562, :15494, :15496, :15503, :15506). This holds while partMG keeps `mg_after "$(icode_build icode-mg …)"   #` and only rewrites the comment above it (S108:14561, "no wait (QD6)", which RD5 makes false).
- **Z24 whole (pZ:149-153, :499-520).** GETONLY, GET_POST, GET_NO, GET_TOK and RAW are in both S107 and S108 (S108:4025-4033, :4465, :4479). RD12(b)(c)'s new uCRM GETs (Support Charges product, standard records) are refused structurally unless they go through DnbGetOnly. R.6.4 says "GETs only, counted" (D81:489).
- **Z9's HERE/PIPE anchors (pZ:70-71; S108:8626).** Carried, in both S107 and S108.
- **Z23's mechanism and Z22's set_config-order premise:**
  - _base still reads every catalogue item's name and match at the pin (pZ:625-637). At d8aa5ce that is 34 names, and the withheld item is included because _base reads all kinds.
  - The pin's catalogue still has one `fee` (regulatory-fee, d8aa5ce:assets/shop/catalogue.json:294-295) and 2 kits with plans. So the `fees`/`plans` precondition (pZ:638-640) holds.
  - S108 names neither the fee nor either kit plan (lower-case count 0 each).
  - Still carried: CRED, MAIL, MERCHANT_KEY, NUM, WORD and the `gitids` exception (pZ:142-148, :485-492). The pin's short id d8aa5ce has no run of four digits, but a re-cut could (D81:415-419).
  - QF's order refusal still holds at the pin (d8aa5ce:tools/set_config.php:159-161), so Z22's "connection_quote_full_enabled first" premise carries.

**Must change.**
- **The part's identity and its handovers.** The docstring (pZ:1-58) cites root docs/77 §QF.15 and QD numbers; it must cite root docs/81 §R.6 and RD1–RD26. `from d108lib import git` (pZ:60) becomes d109lib. apply() (pZ:671-697) takes partMG's handover as `mg109`, not `mg108`. Its meaning inverts: partMG now revives names rather than retiring them, so the "retired_code and gone_text must be non-empty" test (pZ:680) refuses a correct 5.18.109 partMG.
  - Why: R.6.1 re-points d108lib as d109lib (D81:429) and revives 5.18.107's first-apply machinery (D81:436-437, RD5 D81:464). partMG 5.18.108 handed over RETIRED_CODE/GONE_TEXT (wip/derive-5.18.108/partMG.py:358-360, :592). At 5.18.109 most of those names come back.
  - Evidence: pZ:1-6, :60, :678-681; partMG.py:358-360; D81:429, :436-437, :464.
- **Z3: the rollback names, one release on (RD19, RD21; QD16's rule).**
  - ONCE becomes `BASELINE_COMMIT="3767406"`, `rb_pre109() {`, `rb109() {`. `RB_NOTHING=""` stays (it is in both S107 and S108).
  - V1_RB becomes `then rb109   # RB109`, and the rbm mark becomes `    rb_pre109   #`.
  - The names check (pZ:304-305) becomes: rb_pre108 and rb108 nowhere; RB108 exactly once, as "RB108 as RB109"; RB107 nowhere. S108 holds rb_pre108 on 17 lines, rb108 on 10 and RB108 on 59. RB107 appears once, only in the names line's "RB107 as RB108", which partH rewrites.
  - PROMPT_SAYS[1] (pZ:92) is re-read from partR's new RB_PRE_SAY default. Today's text, `"${RB_PRE_SAY:-the Part QF switches not read}"` (S108:14004), names Part QF alone, but rb_pre109 reads QF's pair and E, V and U (RD19).
  - The four Z3 controls (pZ:550-553) are re-anchored: "rb_pre109 not called", "called twice", "rb109 a third time", and "5.18.108's rb_pre108 named again".
  - Why: Carried as is, Z3 refuses every 5.18.109 result at its first ONCE item.
  - Evidence: pZ:91-92, :155, :289-305, :550-553. These anchors were created by 5.18.108's edits (absent from S107, once in S108): S108:836, :9018, :9112, :14003, :14004, :14048. D81:460 (RD1), :478 (RD19), :480 (RD21); D77:2262 (QD16).
- **Z14: identity, one release on (RD1).**
  - TITLE (pZ:85) becomes `# deploy-5.18.109.sh — `.
  - ONCE (pZ:164-167) becomes `RELEASE_BRANCH="release/5.18.109"`, `OUT="${DNB_OUT:-/root/dnb-5.18.109}"`, `BASELINE_VERSION="5.18.108"` and the two header tee lines for deploy-5.18.109.sh. The 7835906 line is carried.
  - The three regex loops (pZ:368-377) accept 109's own folder, branch and script. The only previous branch they allow is `release/5.18.108 (3767406)`; S108 carries `release/5.18.107 (771a3c1)` at :936 and :1452, which partA must re-point.
  - NONE (pZ:179-183) keeps its 5.18.106 and 5.18.107 forms and gains the 5.18.108 forms, each present once in S108:
    - `deploy-5.18.108.sh` (S108:3, :554, :564);
    - `/root/dnb-5.18.108/lk-key` (:179);
    - `release/5.18.108, is cut` (:524);
    - `5.18.107 must be the live plugin` (:531);
    - `deploy 5.18.108 again` (:648);
    - `while 5.18.107 is live` (:645);
    - `/root/dnb-5.18.108/deploy-` (:554);
    - `/root/dnb-5.18.108/after-` (:564).
  - _hist (pZ:226-247) counts every `5.18.108` by kind. Its V form becomes `l == 'BASELINE_VERSION="5.18.108"'`, and the PUTBACK_HAZARD special case stays. HIST (pZ:131) is measured on the 5.18.109 result by the derivation's measuring run, never typed.
    - For scale only: S108 itself holds 5.18.108 as H61, C164, T26 and P10, plus 3 code lines (S108:835, :840, :845) that become 5.18.109's.
  - The controls (pZ:572-576) are re-pointed: OUT becomes 5.18.108's folder, and `BASELINE_X="5.18.108"` is the not-history copy.
  - Why: Every identity moves on by one. As carried, ONCE fails on five strings and HIST on every kind.
  - Evidence: pZ:85, :131, :164-167, :179-183, :226-247, :368-389, :572-576. 5.18.108's edits created S108:3, :554, :564, :838, :840, :845 (absent from S107). D81:460.
- **Z17: the re-pointed texts (partT's and partH's), one release on.**
  - ONCE (pZ:170-173) becomes 5.18.109's forms:
    - the BR1 comment head (`… the installed plugin is live 5.18.108 — every file 3767406 tracks`);
    - the Q-G1 head (`… the live plugin is 5.18.108 —`);
    - `#   ` + partH's OWN_CHECKS (proposed `5.18.109'S OWN CHECKS (root docs/81 §R.6).`);
    - partH's title phrase;
    - the PERSONA_PHP sentence, only if partT keeps it under RD16 (it was created by 5.18.108, S108:1604).
  - NONE (pZ:185-195) gains the 5.18.108-era strings. Each count below is measured in S108; each is a 5.18.108 edit that the 5.18.109 parts must re-anchor on:
    - `the installed plugin is live 5.18.107` (1, :12545);
    - `the live plugin is 5.18.107` (1, :12562; plus :404-405, split across two lines, which NONE cannot see);
    - `every file 771a3c1 tracks` (4: :327, :12545, :12563, :15768);
    - `continue under 771a3c1` (5: :197, :9187-9189, :11491);
    - `rollback target (5.18.107 here)` (1) and `(5.18.107 here)` (5: :12494, :12499, …);
    - `rollback target, 5.18.107` (1, :14057);
    - `5.18.108'S OWN CHECKS (root docs/77` (1, :117);
    - `AGAINST 5.18.107'S CODE` (3: :385, :404, :432);
    - `the documented deploy of 5.18.107` (2: :602, :761);
    - `5.18.108's own first` (1, :800);
    - `copies 5.18.107's files` (1, :12436);
    - `5.18.108 changes nothing of` (4: :519, :1791, :6116, …).
  - The control (pZ:583) becomes `# the live plugin is 5.18.107` before rb_pre109.
  - COUNTS' OWNER_HEAD item (pZ:198) goes with Z16's heading (below).
  - Why: Carried, Z17 requires 5.18.108's own texts once each, which is the opposite of what the derivation is for.
  - Evidence: pZ:170-173, :185-198, :583. Created by 5.18.108 (absent from S107): S108:3, :117, :1604, :12545, :12562.
- **Z21, inverted per RD5: 093's first apply is required, not refused.** The rule becomes 5.18.107's acceptance, re-pointed to 093:
  - **MG-G1.** MG-G1's mg reading has exactly two acceptances, each setting MG_G1: `absent` (092 last and whole, 093 absent — a first deploy) and `present` (093 whole — a redeploy). The set of MG_G1 values is therefore {"", absent, present}, not {"", present} (pZ:451-453). An absent 092 (`mig092=0 …`, today's MG_ABSENT at S108:8607, created by 5.18.108) still stops with NO-GO, if partMG keeps 092's reading. A partial 093 and any 094 stop, nothing changed.
  - **db_judge.** It must hold the "applied" rule again: `want="${6:-same}"` and `mg="$(db_mig109 "$bl" "$nl")"`, as at S107:12062-12070. Each of its three calls carries a sixth word:
    - R7 strict: `same` if MG_G1 is present, else `applied` (deploy); otherwise `either`;
    - R7 loose: `either`;
    - RB: `either` where DBS_A's last row is 092, else `same` (S107:14885, :14888, :15773).
    DJ_CALL (pZ:135), which allows exactly five words, is replaced.
  - **lk_rows_judge.** It must hold exactly one one-row acceptance, `+093_price_hi_lead_ask.sql:6/6`, conditioned on `[ "$(lk_mg_g1)" = "absent" ]` (the S107:7637-7640 shape). The `elif`/`MIG107_SC` refusal (pZ:462-464) inverts.
  - **Lifted bans.** Z21_GONE (pZ:136) and the NONE entry `MG_G1=absent` (pZ:196) are lifted wherever partMG revives `mgledger` and `MG_CA2_SEEN` under those names. `absent|092` stays banned.
  - **The five controls (pZ:595-602) are inverted:**
    - the absent branch removed (a first deploy refused);
    - the applied rule removed from db_judge;
    - R7's sixth word dropped;
    - the one-row acceptance removed, or made unconditional;
    - an absent 092 accepted (kept, re-anchored on partMG's 5.18.109 case label).
  - Why: RD5: MG-G1 accepts two states; R7 (db_mig109) needs `applied` on a first deploy and `same` on a redeploy; LK-CA2 accepts exactly +093:6/6 where MG-G1 read absent. 093's self-check expects 6 (d8aa5ce:migrations/093_price_hi_lead_ask.sql:56-60). As carried, Z21 refuses the revived machinery.
  - Evidence: pZ:44-46, :132-136, :196, :449-464, :595-602. 5.18.108 created S108:8605-8608 (MG-G1), :12175/:12184 (db_judge comment and DJ_MG), :14981, :14984 and :15850 (the five-word calls). S107:7618-7640, :12056-12070, :14885, :14888, :15773. D81:464 (RD5); D77:2251 (QD5).
- **Z5's CODE_RETIRED (pZ:103-116).**
  - Drop the version-neutral names RD5 revives, wherever partMG keeps them: `MG_WAIT`, `MG_CA1_R`, `MG_CA2_R`, `lk_mg_g1` (and Z21_GONE's `mgledger` and `MG_CA2_SEEN`).
  - Keep 5.18.107's versioned names banned: `neg092`, `QF_G2_NEG092`, `db_mig107` and `MIG107_STMTS`…`MIG107_NX`. The revived machinery is `MIG109_*`, `db_mig109` and `neg093`, which match none of them (Z5_RX is word-bounded, pZ:116). S108 still defines MIG107_LAST, MIG107_SC and MIG107_SHA for 092 (S108:910-918), and they stay legal.
  - Add 5.18.108's own retirements: `QF_RESTORE_CMD` (RD19 prints no wording restore), and `QF_FULL_REPAIR_CMD` and `QF_FEES_REPAIR_CMD` (RD7: "the git-archive repair for them goes"). Add `QF_INTERIM_SHA` and `rb_qw_interim` only if partR retires the interim class (see Questions).
  - The control "K_OFF_CMD back" (pZ:557) carries. Add one for a retired 5.18.108 name, e.g. `QF_RESTORE_CMD=""`.
  - Why: The revived names would refuse the correct result; the 5.18.108 names that retire would survive unseen.
  - Evidence: pZ:103-116, :136, :557; partMG.py:358-359; S107:7350, :7618, :8421-8474; S108:7490, :9001-9002; D81:464, :466, :478.
- **Z7: the codes (pZ:117-121, :325-337).**
  - RETIRED_CODES drops MG-CA2 (RD5 revives it) and gains RB108. RENAMED becomes {"RB108": "RB109"}.
  - NEW_CODES drops RB108 and adds RB109, MG-CA2, FW-G1 (RD12), FW-CA1 and O15-CA1 (RD15), plus whatever codes partNS and partSA give RD8's E/V/U stage-A refusal, RD13's win-back note, RD14's note and RD15's after-copy checks. Those names are not in §R.6 (see Questions). SA, SA-G1 and SA-CA1 stay: RD11 keeps SA's readings and makes SA-G1 a capitals note.
  - NAMES_LINE (pZ:94-95; S108:16006, created by 5.18.108) is partH's new names line: 5.18.109's own codes, and "RB108 as RB109".
  - The control "MG-CA2 printed again" (pZ:561) becomes a retired-code control, e.g. "RB108 printed again". The control "NS-B1 printed by nothing" (pZ:560) carries, since RD7 keeps NS-G1 and NS-B1.
  - Why: Carried, Z7 refuses the revived MG-CA2 and never sees 5.18.109's own codes.
  - Evidence: pZ:94-95, :117-121, :560-561; S108:16006; D81:464, :466, :470-474.
- **Z9's floor (pZ:21-22, :72, :343-346).** HS_MIN = 28 is S108's own count of judged here-strings (measured: 28). It must be re-measured on the 5.18.109 result and recorded, never typed. RD5 revives A0's two MIG107-era here-strings as MIG109's. Those are the two 5.18.108 lost (pZ:21-22; MAP critic:partZ "Z9", which cites S107:12191 and :12197).
  - Why: The floor is a measurement of one text, not a rule.
  - Evidence: pZ:72; S108 measured 28; D81:464.
- **Z11's command regex (pZ:353-355).** `QF_WRAPPER|set_config|ROLLBACK_CMD|PUTBACK_CMD|_ON_CMD|_OFF_CMD|_REPAIR_CMD|QF_RESTORE_CMD` only catches names with those suffixes. RD22's new display variables (fw-wording.sh, the Knowledge Base commands, O15's ids) may be named otherwise. Build it from DISPLAY_VARS instead.
  - The NOT YET line at S108:16258 says "The owner's steps (root docs/77 §QF.16) wait for a PASSED --after-only". It must be reworded (RD22, RD23), and it must not appear in any Z11 ONCE item.
  - Why: A RD22 command printed in the NOT YET branch would otherwise pass Z11.
  - Evidence: pZ:353-355; S108:16258; D81:481-482.
- **Z16: the owner's steps are RD22's, not §QF.16's.**
  - STEPS (pZ:86) becomes partH's ordered list of RD22's printed display variables:
    1. the same day: fw-wording.sh (typed YES), Knowledge Base part 1 with `--dry-run` first, and O15's `set_config ai_plan_exclude_ids 10,12`;
    2. the checks;
    3. next: H0 (existing_customer_enabled) and H0b (customer_standing_enabled);
    4. then: QF's on pair (quote_fees_enabled, then connection_quote_full_enabled) with Knowledge Base part 2;
    5. last: H0c (winback_ended_enabled) — first instead where RD13 read win-back sending.
  - OWNER_HEAD (pZ:88; S108:16278, :16361, :16368, created by 5.18.108) and its COUNTS (pZ:198) become partH's new heading. No §QF.16 appears.
  - COUNTS `[ "$NOT_YET" = "0" ]` ×5 and AFTER ×3 (pZ:198; S108:16174, :16176, :16259) are re-measured. RD22 prints "--after-only again" among the checks.
  - OWN_SCRIPTS (pZ:89, :420-423) loses `qf-wording-switch-on.sh` (moved to Z18, below) and gains `fee-wording-readings.sh` (N-FW3). The cut map says read-only tools are "named in plain text (QD24)" (wip/build-5.18.109/cut-map-deploy.json, after_only_steps "When they print").
  - The Z23 owner-steps rule "no run of four digits, no UGX" (pZ:497-498) carries. The fw-wording sentence (D80:… ; cut map step 1) must be described without "UGX".
  - The three Z16 controls (pZ:578-582) are re-anchored on the new STEPS.
  - Why: RD22 replaces §QF.16 step 5, and RD23 forbids its texts. As carried, the two STEPS anchors (S108:16328, :16334, created by 5.18.108) and OWNER_HEAD may vanish once partH rewrites the block.
  - Evidence: pZ:86-89, :198, :409-423, :578-582; S108:16261-16390; D81:481-482; OD:47-50, :62-68.
- **Z18's T8_GONE (pZ:122-130).**
  - **Lift** `adds exactly one migration` (pZ:125). It came from partMG's GONE_TEXT (partMG.py:360), and it is true again: RD5's A0 "requires exactly one added migration, 093". S107 carried the phrase twice.
  - **Keep** `adds only 092`, `adds one migration, 092` and `092 added once on a first deploy` (all still false for 093).
  - **Add** `$EXPECTED_VERSION adds no migration`. It is printed on 9 lines of S108 (:8544, :8606, :8765, :9911, :10626, :10633, :12185, :12186, :15809; absent from S107, so created by 5.18.108). Under 5.18.109 each is false. "5.18.108 adds no migration" stays sayable as history.
  - **Add** rb_pre108, rb108 and the RD23 texts (Added, below).
  - partMG's gone_text handover, inverted: only names still gone are handed over.
  - Why: Carried, Z18 refuses RD5's correct A0 text and lets 9 false sentences survive.
  - Evidence: pZ:122-130; S107 (`adds exactly one migration` ×2); S108 lines above; D81:464.
- **Z1, Z2 and Z20: the display variables (partDV 5.18.109).**
  - DISPLAY_VARS (pZ:97-98) equals partDV's new list. It drops QF_RESTORE_CMD (RD19), QF_FULL_REPAIR_CMD and QF_FEES_REPAIR_CMD (RD7). It gains:
    - E, V and U off, in the owner form through 5.18.109's installed set_config (RD19);
    - E, V and U repair, in the git-archive form (RD8: "the shape 5.18.108's script used for QF's keys under 5.18.107");
    - E, V and U on (H0, H0b, H0c), O15's ids, fw-wording.sh and the Knowledge Base commands (RD22).
  - TOP_DV (pZ:99; S108:7490, created by 5.18.108) holds whatever top-level assignment survives, possibly none. Z20's two controls anchored on TOP_DV[0] (pZ:591-592) move to a surviving assignment.
  - Z2 (pZ:100-102, :280-287): `runs != 7`, `dv != 4`, `rp != 2` become counts derived from partDV's lists, never typed. OWNER_SET's and REPAIR_SET's alternations follow the new names.
  - RD15's set_config refusal probes, if they are shell `set_config.php --key` runs on a copy, are a third class Z2 must admit by shape, as Q-CA6's is (S108:5710-5713). See Questions.
  - Why: As carried, Z2 counts the wrong variables and Z20 finds QF_RESTORE_CMD assigned 0 times.
  - Evidence: pZ:97-102, :280-287, :437-448, :591-594; S108:7490, :8995-9002; D81:466, :467, :474, :478, :481.
- **Z22: the off pair, the repair and the key loops (pZ:137-140, :465-476).**
  - `seq == [FULL, FEES] * 3` assumes three sites: rb_pre108 (S108:9050, :9057), pb_para (:9226) and the summary (:16423, :16425). For 5.18.109, read the sites from the result:
    - RD7 adds NS-G1/NS-B1's stage-A remedy, "the installed tool's off pair", if partNS prints the variables;
    - RD19 puts E, V and U off after the QF pair at each rollback site.
  - The rule becomes "at every site the QF pair is full, then fees, and nothing of E, V or U before it".
  - The repair rule (`rep == [FULL_REPAIR, FEES_REPAIR] * 2`, S108:9156, :9163, :9232) moves to the E, V and U repair variables. Their order is not load-bearing: the pin's set_config has no cross-key refusal among the three keys (d8aa5ce:tools/set_config.php:178-197, :632-661).
  - KEY_LOOP (pZ:139; S108:8972 and :9220, both created by 5.18.108) and PB_LOOP (pZ:543) follow partR's 5.18.109 loop text, which may hold five keys. The `for k in quote_fees_enabled\b` ban carries.
  - SUM_FULL, SUM_FEES and SUM_TXT (pZ:140, :542; S108:16422-16424, created by 5.18.108) carry only if partH keeps the summary's off-pair lines byte for byte.
  - Why: The site count, the repair variables and the loop text all change. Carried, Z22 refuses the correct result.
  - Evidence: pZ:137-140, :465-476, :542-543, :603-606; S108 lines above; D81:466-467, :478.
- **Z23's base (pZ:619-657) and its words.**
  - `src_text` becomes 5.18.108's script, so every "5.18.107's" in messages (pZ:481-496, :639-640, :665) becomes "5.18.108's".
  - The amounts must also cover the live tax texts' amount (O-9's, OD:27-29) and docs/80's, read at the development HEAD as §QF.16's are (pZ:641-651), never typed. RD24 says no real amount is ever printed or pinned.
  - NEW_WORDS (pZ:147) is re-measured against 5.18.109's result. Each new capitalised word is reviewed as ordinary, never a name.
  - The names now include the pin's withheld item: d8aa5ce:assets/shop/catalogue.json:304-305 has `support-charges` with kind `withheld`, and S108 names it 0 times. So Z23 refuses any "Support Charges" in the text. See Questions: RD12, RD15 and RD20 describe texts that would name it.
  - Why: Without O-9's amount, a printed amount would pass Z23. The amount follows uCRM's price (RD24).
  - Evidence: pZ:619-668; OD:27-29; D80 (6 distinct comma-amounts, counted, not shown); D81:483 (RD24); d8aa5ce:assets/shop/catalogue.json:294-307.
- **Z15's control (pZ:577).** It is anchored on SUM_TXT (S108:16424, created by 5.18.108). It is re-anchored wherever partH changes that line, keeping one control on the full-then-fees pair.
  - Why: Every rule keeps a control (pZ:695-696).
  - Evidence: pZ:542, :577.

**Retires.**
- **TOP_DV's QF_RESTORE_CMD, the Z1 exemption for it (pZ:276), and REPAIR_SET's QF alternation (pZ:102).**
  - Why: RD19 prints no wording restore, and RD7 removes QF's git-archive repair.
  - Evidence: pZ:99, :102, :276; S108:7490, :9001-9002; D81:466, :478.
- **STEPS as §QF.16 step 5's pair alone, OWNER_HEAD, and OWN_SCRIPTS' qf-wording-switch-on.sh entry.**
  - Why: RD22 never prints §QF.16, and RD23 refuses qf-wording-switch-on.sh outright.
  - Evidence: pZ:86-89; D81:481-482.
- **NAMES_LINE's "SA-G1 and SA-CA1 are $EXPECTED_VERSION's own".**
  - Why: They are 5.18.108's. 5.18.109's own codes are FW's, O15's, E/V/U's and 093's.
  - Evidence: pZ:94-95; S108:16006.
- **RENAMED {"RB107": "RB108"}, and MG-CA2 in RETIRED_CODES.**
  - Why: One rename per release (QD16), and RD5 revives MG-CA2.
  - Evidence: pZ:118-119; D77:2262; D81:464.
- **Z21's "092's first-apply paths gone" sense, Z21_GONE, and T8_GONE's `adds exactly one migration`.**
  - Why: RD5 revives the machinery for 093.
  - Evidence: pZ:44-46, :125, :136; D81:464.

**Added for 5.18.109.**
- **Z18 (whole text, echo continuations joined): the texts RD23 requires refused.** Each was measured in S108 and is absent at the pin unless noted.
  - **"surcharge", case-insensitive.** S108 holds it 16 times: header 6, comments 1, printed 9 (:11, :110, :513, :515, :569, :607, :611, :720, :7671, :7697, :9013, :16289-16313, :16391).
  - **`qf-wording-switch-on.sh`** (S108:16342).
  - **`QD30`.** On S108 lines :607, :9013, :9092, :9093, :12993, :15957, :16077, :16292, :16302, :16391, :16437.
  - **The plan-operation phrases:** `QF-O15` (:11, :16296), `plan operation` (:514, :569), `the two new plans` (:16289), `archive the two renamed` (:16297).
  - **`qf-wording-restore.sh` as a printed command** (:595, :7490, :9075, :16347). RD19: no wording restore is printed.
  - **The H, S, N, L and XT keys:** `price_hi_enabled`, `lead_ask_enabled`, `lead_contact_enabled`, `followup_same_day_enabled`, `no_ai_tag_enabled`, `wa_no_ai_tag`.
    - Git grep finds none at d8aa5ce, and S108 holds none.
    - They name docs/81 §K's H1–H3 (D81:4540+) and docs/78's keys.
    - Never ban the substrings `price_hi` or `lead_ask`: they name migration 093, its table and column, and the added tests `PH_price_hi.php` and `mutants_PH.php`, which RD5 and RD20 must print.
  - **`Part XT` and `§XT.`.** Not `No Auto Reply`: RD12(e)'s typed attestation must print it (D81:471).
  - **"§QF.16", at least in the header and printed text.** S108 holds it 51 times: header 14, comments 8, printed 28, trailing comments 1. Whether comments may keep it as history is a Question.
  - Each needs one control (a planted printed line).
  - Why: RD23: "the header … carries no H, S, N, L or XT text, no surcharge or plan operation, no qf-wording-switch-on.sh, no QD30 undo; keepcheck and partZ refuse those texts". RD22: "§QF.16 is never printed". The cut map lists the same risk (cut-map-deploy.json, risks "Stale texts carried from 5.18.108").
  - Evidence: D81:481-482; D80:447.
- **The RD12(e) attestation, as a rule with controls (a new Z25, or under Z3's prompt checks).**
  - In deploy and --redeploy only, one typed `NOTAGGED` read is placed after GO and before the DEPLOY prompt.
  - Any other answer is NO-GO with nothing changed.
  - --check says it will be asked.
  - Controls: the comparison loosened, the read moved after DEPLOY, and the read in a --check run.
  - Why: The owner's attestation replaces a computed count (O-TAG; D80:425-429). Nothing else asserts where it sits or that it fails closed.
  - Evidence: D81:471; OD:49.
- **Z15 extended to rb_pre109, pb_para and the stage-A remedies (RD7, RD8).**
  - Why: RD19 requires "each its own command with text between". Z15 today reads only the summary (from S108:16072) and the header (pZ:398-401). rb_pre108's printed commands (S108:9050, :9057, :9073) lie outside both ranges.
  - Evidence: pZ:398-408; S108:9040-9075; D81:478.
- **Z14: 771a3c1 nowhere, if the precedent is followed (see Questions).** The control is `# 771a3c1, as before` before rb_pre109.
  - Why: At 5.18.109, 771a3c1 holds the place bf29cbd held at 5.18.108, two releases back with no role. S108 holds it on 77 lines: 67 comment lines and 10 code lines, of which only :836-837 are partA's identity.
  - Evidence: pZ:183, :575; S108 (e.g. :1579, :6540, :9186-9189, :14555, :15562).

**Questions.**
- Are 771a3c1 (77 S108 lines) and the full 771a3c12fd92… (S108:837) banned from the whole text, as bf29cbd was (pZ:183)? Or are history comments allowed? §R.6 does not say. The precedent requires partA, partB, partL, partR and partT to re-point every line.
- "§QF.16" and QD25/QD33/QD34: banned from the whole text, or only from the header and printed text? QD34 also covers the feed's 10-minute cache, which RD15 names (D81:474).
- Names against RD12, RD15 and RD20. FW-CA1 plants "a row named exactly 'Support Charges'" (D80:436). RD20's rollback statement prints "Support Charges as a one-time HARDWARE item" (D81:479). RD15 checks "the Regulatory Fee in hardware … in FEES" (D81:474). RD24's FW_RE contains the fee's product name and "UGX" (scripts/fw-wording.php:45).
  - Z23 refuses every catalogue name beyond S108's count (0), and K5b refuses them too.
  - One option keeps QD24: read the names at run time from the pin's catalogue (fee and withheld items) and from lib/KitTaxNote.php, which carries FW's sentence at d8aa5ce, so no name is written in. The other is to allow the names in printed text. §R.6 does not decide.
  - The repository reading (D80:434, "Real names stay in memory and are never printed") favours the first.
- RD15's refusal probes (D81:474). Are they shell runs, shaped like Q-CA6, or PHP on a copy? The control "QF's order refusal still holds" runs `--key quote_fees_enabled` in code, on a copy. That breaks Z2's count, and keepcheck's K1 act clause and K5's writer rule, unless a "throwaway set_config" class is defined with the same proofs as Q-CA6 (folder under `/tmp/dnb-$EXPECTED_VERSION-…`, `DN_VAULT_FILE` of its own, saves nothing).
- RD22's H0c sits last, or first where RD13 read win-back sending. Z16's "each once, in order" works only if the command is printed once, at a position chosen by a variable. Printed in two branches, it counts twice.
  - The owner's readings show 0 win-back claims ever (OD:66-68), so the main branch applies.
  - The cut map's step 7 still calls O-5 open; OD:48 answers it ("Start after a check"). RD13 and RD22 win.
- Are the read-only checks of RD22 (the AI check, N-FW3, the N-V readings before H0c) printed as commands or named in text? QD24 and the cut map say named in plain text. RD22 says only "each write command a display variable alone".
- The code names of RD8's stage-A E/V/U refusal, RD13's and RD14's notes and RD15's after-copy checks. NEW_CODES needs them from partNS and partSA. Note also: "Part V" already names 5.18.104's voice notes 59 times in S108. Z7 and Z18 cannot ban it, and printed text must say win-back plainly to avoid confusion.
- Does partR keep QF_INTERIM_SHA (S108:8913)? RD24 forbids a sha prefix of a sentence carrying an amount, and the interim sentence carries none. If kept, apply()'s qf_interim_sha check (pZ:682-684) carries. Its comment's "root docs/77 §QF.16 step 6" must go either way.
- Should Z13's STAGE_R gain the new after-copy calls (FW-CA1, O15-CA1, the E/V/U readings), and in what order relative to sa_after (S108:15488)?
- Should tax-wording-restore.sh still be named at all ("never to run", pZ:421)? RD19 prints no restore, and the 11 Dec texts are two states back.

## keepcheck108.py (wip/derive-5.18.108/keepcheck108.py) — K1–K7 with K4b and K5b, their 135 weakened copies, 19 pass controls and the folder check

**What it did for 5.18.108.** Evidence: kc:n = wip/derive-5.18.108/keepcheck108.py line n; other abbreviations as for partZ.

It defines display text once, with the shell tokenizer (Tok and View, kc:57-626). Over it, it runs:
- **K1** (kc:654-727): no clear; the switch tool only shown or checked. The act clause covers five switches (kc:663-668; QD28): Part QF's two, plus K's, Q's and W.1's. burst-drain is in no code.
- **K2** (kc:730-740): LK-CA1.
- **K3** (kc:743-758): V1 runs no QF-RB1 and no switch-tool verb before do_rollback.
- **K4** (kc:761-770): quote_followup_state's rows NOT LIKE 'list_last:%'.
- **K4b** (kc:773-829): exact equality of the _schema_checks rows only, db_judge with five words, and the calls R7 strict, R7 loose and RB strict (QD5).
- **K5** (kc:832-964): no writer except SLR_PHP's save and Q-CA6's run. 7 display variables, each in one of two forms: a literal (QF_RESTORE_CMD and two `_repair()` commands) or the set_config owner form. 5.18.107's 7 retired.
- **K5b** (kc:967-983): QF16_NAMES (typed product names and amounts) and the pin's fee names read from Git (kc:1139-1148), nowhere in the text.
- **K6** (kc:986-1072): MigrationRunner only in modes `trial` and `neg`; wa_no_ai written only in mode `na`.
- **K7** (kc:1075-1128): no construct that can hide a run.

run() (kc:1155-1575) then:
- checks that the act clauses meet only display text, and NS-G1's words once (kc:1186-1197);
- anchors RB0 in rb_pre108 and checks it is 5.18.107's byte for byte (kc:1198-1201);
- runs 135 weakened copies, each refused by exactly the rules named for it (kc:1164-1177), with "every rule proved" (kc:1522-1526);
- runs 19 pass controls (kc:1530-1553);
- runs folder_check and its 3 weakened copies (kc:1555-1575).

**Carried unchanged.**
- **The tokenizer, the views and the helpers.** Tok, _Word, View, ParseError, PREFIX_WORDS, SHELLS, REDIR_TOK and DOCKER_ARG_OPTS (kc:42-626), and `_func`, `_qf_php`, `_modes`, `_php_code`, `_func_lines` and `_reader` (kc:628-694).
- **K2, with its control.** The `  lk_ca1` call line is in both S107 and S108 (S108:8827).
- **K4, with its control.** Its anchor is in both S107 and S108 (S108:7317).
- **K7 whole.** HIDERS, DOT, RUN_OK and SHC_IN (kc:1080-1103), and its kweaks, all inserted after RB0 (kc:1422-1521, :1452-1521).
- **K1's tool clauses and drain clauses.** $QF_TOOL only in qf_tool; the tool named only in readers (QF_DEF at S108:7483, in both S107 and S108; SHA_LINE; EXPECTED_LINE); verbs only show, --check and doctor; burst-drain in no code. Also their controls (kc:1210-1217, :1242-1247). tools/sales_followup.php changes at 5.18.109 (RD4), so its sha256 lines move to the pin's list; SHA_LINE matches either list (kc:680).
- **K5's writer detector (kc:834-836), its SLR_PHP and Q-CA6 exceptions, and their proofs.** Q-CA6's line is in both S107 and S108 (S108:5713), and so is the `$__live` folder (kc:875-890). Also K5's set_config reader rule (kc:894-908) and the tokenizer controls (kc:1288-1312, :1337-1358, :1452-1521).
- **K6's `na` rules and controls.** NA_G1's call (S108:8686), NA_REFUSAL (S108:6810) and the `g2` copy line (S108:8639) are all in both S107 and S108. RD5 keeps 092's note and NA-CA1 (D81:464).
- **K3's V1_TEXT (kc:48; S108:14044).** Carried.
- **folder_check's two non-RB0 controls.** The vn_book_copy line (S108:9699) and qf_after's cih_main (S108:8532, :8755) are in both S107 and S108 (kc:1570-1574).
- **The pass controls' shapes (kc:1531-1548)**, except the two named under Must change.

**Must change.**
- **The module's identity.** The header (kc:1-30) cites the 5.18.108 derivation, root docs/77 §QF.15.3 and QD5/QD14/QD15/QD24/QD25/QD28; it moves to root docs/81 §R.6 and RD1–RD26.
  - `from d108lib import folder_check, git` (kc:37) becomes d109lib.
  - K5's message "5.18.108 writes no key (root docs/77 §QF.15.4)" (kc:892) becomes 5.18.109 (D81:489, R.6.4).
  - The RB0 check (kc:1198-1201) becomes "rb_pre109's cih_main line is not 5.18.108's byte for byte, or not in rb_pre109's body", with `_func_lines(v0, "rb_pre109")`. RB0 itself is in both S107 and S108 (S108:9021), and S108 is the new `src_text`.
  - `fweak(RB0, "", "(B)", "rb_pre108")` (kc:1569) becomes rb_pre109. The closing counts (kc:1524-1526) follow.
  - Why: Identity (D81:429). The renamed rollback functions follow RD19 and RD21.
  - Evidence: kc:1-30, :37, :892, :1198-1201, :1524-1526, :1569; S108:9018, :9021; D81:478, :480.
- **K4b, inverted per RD5: the one-row branch is required again.** It becomes keepcheck107's K4b (wip/derive-5.18.107/keepcheck107.py:753-793), re-pointed to 093:
  - **lk_rows_judge.** lk_rows_judge holds K4B_EQ, then exactly one one-row acceptance of `${MIG109_SC%%:*}:…` (`093_price_hi_lead_ask.sql:6`, read off Git at the pin), conditioned on `[ "$(lk_mg_g1)" = "absent" ]`, then the FAIL. MIG109_SC is defined once.
  - **lk_mg_g1.** It reads MG-G1's verdict three ways: this run's; the state file's MG_G1 line in --after-only (RD5: "MG_G1 is recorded in the state file"); and in --rollback, DBS_A, where a last row of 092 (MIG107_LAST, S108:915) reads absent and 093 present.
  - **The ledger rules.** RB's rule reads DBS_A the same way: `either` where the last row is 092. DBJ_CALLS and "no sixth word" (kc:782-783, :810-828) invert to 5.18.107's three six-word calls (S107:14885, :14888, :15773). DBJ_SAME (kc:781; S108:12184, created by 5.18.108) becomes the `db_mig109` form.
  - **The 5.18.108 controls (kc:1262-1286) cannot run.** They read 5.18.107's `scx=`, `elif [ "$(lk_mg_g1)" = "absent" ] && ` and `lk_mg_g1() {` from `ctx["src_text"]`. With src_text = S108, which holds none of the three (measured 0, 0, 0), kc:1268-1270 raises "5.18.107's one-row branch is not found once in its own text".
  - **Replacement controls**, as keepcheck107.py:1116-1127 had them: any extra row accepted; the exact equality restored alone; the one row accepted whatever MG-G1 read; lk_mg_g1 in --rollback reading MG_G1; RB's sixth word dropped; db_mig109 removed from db_judge.
  - The anchors K4B_READ, K4B_EQ and K4B_ELSE are in both S107 and S108 (S108:7793-7795), so they carry. RB7 (S108:15850) is in both, and gains its sixth word.
  - Why: RD5 says "keepcheck's K4b requires the one-row branch again". The cut map says "Invert keepcheck K4b". As carried, K4b refuses the revived lk_rows_judge and its control set raises before any rule runs.
  - Evidence: kc:773-829, :1262-1286; keepcheck107.py:753-793, :1116-1127; S107:7618-7641, :12062-12070; S108:7787-7795, :12175-12184; D81:464.
- **K5: the display variables (partDV 5.18.109).**
  - DISPLAY_VARS (kc:40-41) and RETIRED_DV (kc:862) must equal partDV's lists (kc:869-870). RETIRED_DV gains QF_RESTORE_CMD, QF_FULL_REPAIR_CMD and QF_FEES_REPAIR_CMD beside 5.18.107's seven.
  - DV_RHS (kc:850-854) drops QF_RESTORE_CMD and the QF `_repair()` pair, and gains `_repair()` (kc:841-846), carried re-keyed, for existing_customer_enabled, winback_ended_enabled and customer_standing_enabled. RD8's remedy is "5.18.109's own set_config from the pin's git archive … the shape 5.18.108's script used for QF's keys". It also gains the literal right-hand sides of fw-wording.sh and the Knowledge Base commands (RD22; D80:484-493).
  - DV_OWNER (kc:857-860) keeps QF's four, and gains E/V/U off (`--value 0`, setoff; RD19), E/V/U on (`--value 1`, seton; H0/H0b/H0c, D81:4540+) and O15's `--key ai_plan_exclude_ids --value 10,12` (RD22). The ids should be read from OD:62-65 or D81:481, not typed a second time.
  - The import-time assert (kc:863-864) carries.
  - Why: As carried, K5 fails on the list comparison, and on every variable that has no known form.
  - Evidence: kc:40-41, :841-864, :869-870; S108:7490, :8997-9002; d8aa5ce:tools/set_config.php:178-199; 3767406:tools/set_config.php:410 ("not one of the settings this tool manages"); D81:466-467, :478, :481.
- **K5's weakened-copy anchors created by 5.18.108's edits** (each absent from S107, once in S108):
  - `kq` (kc:1319-1320; S108:9226): pb_para's case. It follows partR's 5.18.109 case, which may hold five keys.
  - `kr` (kc:1325; S108:9232): retires with the QF repair. Its two controls (kc:1326-1329) move to the E/V/U repair case.
  - `RS0` (kc:1332; S108:9073) and `RS` (kc:1360; S108:7490), with the `+=` and tax-wording controls (kc:1366-1367, :1382-1383): retire.
  - `FRP` and `ERP` (kc:1364-1365; S108:9001-9002) and their controls (kc:1376-1381): retire. The control "repair from 771a3c1's tree" becomes "an E/V/U repair from $BASELINE_COMMIT's tree, whose set_config does not manage the key" (3767406:tools/set_config.php:410).
  - `FON`, `EON` and `FOF` (kc:1361-1363; S108:9000, :8999, :8997): carried if partDV keeps the assignment lines.
  - FEES_ON and FULL_ON come from `ctx["h_steps"][0]` and `[1]` (kc:1313). Positional indexing breaks once RD22's step list grows; select them by variable name.
  - The pass control `printf '\n      %s' "$QF_FEES_REPAIR_CMD"` (kc:1548) moves to a surviving repair variable. `note "RB108 …"` (kc:1545) becomes RB109.
  - Why: kweak raises when its anchor is not found once (kc:1167-1168).
  - Evidence: as listed.
- **K1's switch list and its words.**
  - SWITCHES (kc:663-664) gains existing_customer_enabled, winback_ended_enabled and customer_standing_enabled. RD8: a switch on at the copy "would put its part in force without the owner's step". R.6.4: the script writes no setting, in the deploy or in its rollback.
  - The per-switch kweak loop (kc:1221-1226) covers all eight.
  - K1's messages cite RD8 and R.6.4 instead of QD28.
  - NSG1_WORDS (kc:1151; S108:7697, created by 5.18.108) is re-derived from partNS's new stop. RD7 makes the remedy "the installed tool's off pair", and the stop's "after the uCRM surcharge and plans … (root docs/77 §QF.16)" must go (RD23).
  - The REMEDY anchor (kc:1239; S108:16409, created by 5.18.108) follows partH if it rewords QD32's remedy as docs/80's (D80:512-529).
  - Why: As carried, a write of an E, V or U switch in code passes K1, and two anchors may not exist.
  - Evidence: kc:663-668, :1151, :1186-1197, :1218-1241; S108:7697, :16409; D81:466-467, :489.
- **K3's V1E (kc:1254; S108:14044, created by 5.18.108).** It follows partR's 5.18.109 V1 line. That line today says "Every switch kept — K, Q and W.1 … quote_fees_enabled and connection_quote_full_enabled read off …" and must also cover E, V and U. RD25 rehearses V1 with 093 applied.
  - Why: kweak raises on a missing anchor.
  - Evidence: kc:1253-1258; S108:14044; D81:484.
- **K5b.**
  - **_catalogue_names (kc:1139-1148) raises at the pin.** It reads only `kind == "fee"`. At d8aa5ce that is the Regulatory Fee alone: support-charges became kind `withheld` (d8aa5ce:assets/shop/catalogue.json:304-305; at 3767406 it was kind `fee`, :306-307). The required overlap with QF16_NAMES is therefore empty, and kc:1145-1147 raises "the pin's catalogue names no fee product root docs/77 §QF.16 names too". The fix is to read the withheld item too, or to change the overlap control.
  - **`existing customers` in QF16_NAMES (kc:972).** It is a fragment of a §QF.16 plan name (D77:2456-2562), and it is matched case-insensitively. It collides with Part E's own vocabulary: D81:1's title says "existing customers". Narrow it to the full plan names.
  - **The S1 control (kc:1391-1393; S108:16295, created by 5.18.108)** is anchored on "1. The surcharge: …", which retires (RD22, RD23). It moves to a 5.18.109 owner-step line.
  - **O-9's amount (OD:27-29)** joins K5b's amounts, read from Git as partZ's _base reads §QF.16's, never typed. RD24 forbids pinning it.
  - Why: As carried, K5b raises before any rule runs, and would refuse Part E's description.
  - Evidence: kc:967-983, :1139-1148, :1390-1398; D81:1, :482-483.
- **K6's MigrationRunner modes.**
  - `mr_modes != ["neg", "trial"]` (kc:1016-1018) becomes ["neg", "neg093", "trial"]. RD5: "neg093 on a copy of its own". It is shaped as 5.18.107's neg092 was (kc:1414-1419 text), so `[$root, $dir] = $a;` and `$p = $rw(...)` carry.
  - The NEG092 control (kc:1413-1421) inverts: neg093 removed is refused. Keep "neg092 back" refused too.
  - The trial anchor `  o="$(qf_php trial "$sub/code" "$sub" "$MIG107_LAST")"` (kc:1406; S108:8641) follows partMG's 093 call.
  - Why: As carried, K6 refuses the revived neg093.
  - Evidence: kc:1004-1072, :1406-1421; S107:6755; D81:464.

**Retires.**
- **K4b's "exact equality only" form, and the src_text-based controls (kc:1262-1286).**
  - Why: RD5 inverts them, and S108 holds no one-row branch to read.
  - Evidence: kc:777-829; D81:464.
- **DV_RHS's QF_RESTORE_CMD, the QF `_repair()` pair, and the controls anchored on RS0, RS, kr, FRP, ERP and S1.**
  - Why: RD19 prints no restore, RD7 removes QF's repair, and RD22/RD23 remove §QF.16's steps.
  - Evidence: kc:850-854, :1325-1336, :1360-1383, :1391-1393.

**Added for 5.18.109.**
- **K1 weakened copies for the three new switches.** Each one is given to set_config's `--key` and set by a tool's verb outside display text, as kc:1221-1238 does for the five.
  - Why: The per-switch guarantee is per key (QD28's pattern, extended by RD8).
- **K4b's controls, as keepcheck107.py:1116-1127 had them, plus three for the ledger.** RB's sixth word dropped, R7's `applied` removed, and lk_mg_g1's state-file branch removed.
  - Why: RD5.
- **K5 controls for every new display variable**, one per detector form, as kc:1314-1355 does: as a command word, in eval, in `sh -c`/`bash -c`, echoed into sh, written to a file, through tee, assigned twice or with `+=`.
- **K5 controls for the two new literal forms:**
  - the wording variable holding `fw-wording.sh --restore` (RD19: no wording restore is printed);
  - an E/V/U repair archived from `$BASELINE_COMMIT` (RD8, measured refusal at 3767406:tools/set_config.php:410).
- **K5's set_config probe class (RD15), if the probes are shell runs.** Each probe is proved, like Q-CA6, to run in its own `/tmp/dnb-$EXPECTED_VERSION-…` folder with a vault of its own, and to save nothing. A control points one at `$PDD_IN`.
- **RD23's texts refused in keepcheck as well as partZ, as a K5b extension or a K5c.** The list is the same as partZ's Z18 addition: surcharge, qf-wording-switch-on.sh, QD30, the plan-operation phrases, the H/S/N/L/XT keys, §QF.16 in printed text and the header. Each has one control.
  - Why: RD23 says "keepcheck and partZ refuse those texts" (D81:482).

**Questions.**
- Does K1's act clause also cover the five non-switch keys (Part E's four settings and ai_plan_exclude_ids)? R.6.4 says the script "writes no setting". But RD15 runs set_config probes on those keys on a copy, and its control "QF's order refusal still holds" writes `--key quote_fees_enabled` in code. As written, K1 refuses that in any form. §R.6 does not say how the probes avoid K1, Z2 and K5; a copy exemption needs a definition.
- K5b and the names. RD12(b)(c), RD15 and RD20 describe printed checks and statements that name the withheld product and the fee product. RD24's FW_RE contains the fee's name (scripts/fw-wording.php:45). K5b (and Z23) refuse those names anywhere, by QD24's rule. Should the names be read at run time from the pin's catalogue and lib/KitTaxNote.php (d8aa5ce), or should the rules allow them in printed text? The same question is raised under partZ.
- QF16_NAMES (kc:971-972) types three §QF.16 amounts into the derivation. Should 5.18.109 read all amounts from Git (D77 §QF.16, OD:27-29, D80) as partZ's _base does, so that nothing real is typed (RD24)?
- O15's ids `10,12`. Are they read by K5 from OD:62-65 or D81:481, or typed in DV_OWNER? The cut map's "the script prints none" (cut-map-deploy.json, after_only_steps 3) is superseded by RD22 (D81:481; commit 5fdc14f).
- The Knowledge Base commands. Is each a display variable, `--dry-run` and the real run separately? What literal right-hand side does K5 hold for each?

## partEVU — new: Parts E, V and U before and after the copy. EVU-G1 and EVU-B1 (RD8), the writers re-measured (RD9), win-back today (RD13), EVU-CA1 and SC-CA1 (RD15)

**What it did for 5.18.108.** Nothing: this part is new.

Proposed placement: a new module `wip/derive-5.18.109/partEVU.py`, run right after partNS. It edits the lk mode, and partNS (RD7, RD10) re-points that mode first.

Proposed driver order (replacing `PARTS` at wip/derive-5.18.108/derive108.py:49):

`partA, partB, partMG, partNS, partEVU, partSA, partME, partL, partR, partFW, partDV, partT, partH, partZ`

- partFW comes after partR, so that it reads the one tax-text classifier that partR writes for RD19.
- partDV comes after both new parts, so that it assigns the display variables they print.

None of the 5.18.108 parts carries these checks. They should not be folded into partNS, because NS's text is RD7's alone, and two parts let partZ and keepcheck weaken each check on its own.

**Carried unchanged.** Machinery reused, not re-edited:
- The lk mode's four-place reading:
  - `$doc` for k, s, p and d; `$NSP = ['p', 'd', 'k', 's']`; and the off-value rule `$nsOff` / `$nsOn` (null, '', '0', 0, false, 'false', 'off', 'no'). Evidence: deploy-5.18.108.sh:6511-6528, :6565-6572.
  - `lk_read` reads through the pin alone (TD8, :7603-7613). `lk_ok` (:7614) accepts a line that has extra tokens before ` map=`.
- `ns_say` (:7686), which names key and place letters and never a value. EVU-G1 names its places with it.
- `qf_copy`, `qf_php` and `kv` (:7549, :7499, :3232). The deploy's "on a copy" form is QF-G1's copy at stage A (:8584) and fresh copies after the copy, through ICODE_R (:15296).
- Q-CA6's throwaway-folder form for running the installed set_config. Evidence: :5698-5718, with the folder `/tmp/dnb-$EXPECTED_VERSION-qca6-$TS-$$-$RANDOM`, exit 1, the message, and the folder empty afterwards.
- QF-CA5's forced-tenant sub-copy (`$sub/ss`, :8810-8812) and VN-CA1's in-memory control form (:9496-9520, :9924-9940).
- 3767406 still names none of the eight keys. Measured: `git grep -l -E '<the eight>' 3767406 -- dishnet-hybrid-sudan` gives rc=1. Its set_config still refuses an unmanaged key at 3767406:dishnet-hybrid-sudan/tools/set_config.php:410. So the QD11 claim (partNS.py:235-251) holds for the eight keys, re-measured.

**Must change.** These are edits to 5.18.108's own text. Every anchor in this list was created by 5.18.108's edits: it exists in deploy-5.18.108.sh and not in deploy-5.18.107.sh (grep -cF: 107:0, 108:1).

- **The lk mode gains Parts E, V and U as a judged group of their own.**
  - After `$ns = $nsOn($NS, $doc, $NSP); $nsf = $nsOn($NSF, $doc, $NSP);` (:6573) add:
    - `$EVU = ['existing_customer_enabled', 'winback_ended_enabled', 'customer_standing_enabled']`;
    - `$evu = $nsOn($EVU, $doc, $NSP)`;
    - `evuctl`, in nsctl's exact form: an in-memory '1' for each key in each place reads on there, and the off values in every place read off;
    - `evuread=`, a note through the pin's own readers over `PluginConfig::read`: ExistingCustomer::on, CustomerStanding::on, and V by FILTER_VALIDATE_BOOLEAN over `(array)$doc['s'] + $cfg` (cron/customer_reminders.php's store-first composition, with read() in place of load(), which writes the vault);
    - `evux=`: the five reported keys, set per place, by name only, plus `exn=`, the count of ids `FeeProducts::planExcludeIds` reads.
  - The echo line at :6603 gains ` evu= … evuctl= … evuread= … evux= … exn=` before ` map=`.
  - Why:
    - RD8 asks for "the same four places with positive controls".
    - The readers between them read every place: E and U through run_worker.php's PluginConfig::load (p, d, k), and V through cron/customer_reminders.php's store row first (s).
    - The vault is no fifth place.
  - Evidence:
    - The reused rule and echo: deploy-5.18.108.sh:6548-6606, partNS.py:73 (LK_PHP_NS).
    - The readers at the cut: d8aa5ce:lib/ExistingCustomer.php:57-65 and :302-305; d8aa5ce:lib/CustomerStanding.php:29-39; d8aa5ce:lib/WinBack.php:46-50 and :169-172. All three read with FILTER_VALIDATE_BOOLEAN, so every off value reads off.
    - The entry configurations: d8aa5ce:run_worker.php:31; d8aa5ce:cron/customer_reminders.php:31 and :64.
    - d8aa5ce:lib/ConfigVault.php:36: VAULT_KEYS names none of the eight (grep: 0).
    - docs/81:467 (RD8).
- **A new `evu_check CODE READING`, placed right after `ns_check() { … }`.** It goes before `# lk_stage_a SUB — …` (:7707, an old anchor). Its call lines go after the two NS call lines, which 5.18.108 created:
  - `evu_check EVU-G1 "$LK_G1"` after :8612 (`ns_check NS-G1 "$LK_G1"   # NS-G1 — quote_fees_enabled …`);
  - `evu_check EVU-B1 "$o"` after :7737 (`ns_check NS-B1 "$o"   # NS-B1 — … (root docs/77 §QF.15.3 QD10) …`), before LK-B1's equality test.
  - Why: RD8 gives NO-GO, naming the places, with its own remedy. RD7 keeps NS's text on QF alone, with the installed tool's off pair. So the remedies differ, and one function cannot say both.
  - Evidence: ns_check (deploy-5.18.108.sh:7690-7705), which prints no command; RD7 (docs/81:466); RD8 (docs/81:467).
- **QF_PHP's vault list gains the new probe modes on a copy.** The modes are `ex` (EVU-CA1) and `wb` (WB-N1). The list is `['notes', 'ca4', 'ca6', 'ca8', 'on3', 'lon', 'cfgkey', 'sa', 'sx', 'na']`. The new modes go in before `case 'rbn':    // rbn PDD HOURS — 5.18.108 …` (:7449).
  - Why: a copy read without its own vault reads as South Sudan, and then E and U read off because of the gate, not the key.
  - Evidence: deploy-5.18.108.sh:6400-6404; the list's own comment.
- **The deploy's state file gains `WB_A=sending|none|unread`.** It is written beside `QF_COPY_UNIX` (:13973, a QD8 line that 5.18.108 created).
  - Why: RD22 prints H0c first only if RD13 read win-back sending. `--after-only` knows that only from the deploy's state file, as it knows MG_G1 (RD5).
  - Evidence: docs/81:472 (RD13), :481 (RD22), :464 (RD5).

**Retires.** Nothing of its own.
- RD7 retires the QF repair pair QF_FULL_REPAIR_CMD and QF_FEES_REPAIR_CMD (deploy-5.18.108.sh:9001-9002). That is partR's and partDV's work.
- Its git-archive shape is reused here for E, V and U (below). keepcheck's `_repair()` (keepcheck108.py:841-847) therefore survives under new keys.

**Added for 5.18.109.**

- **EVU-G1 (stage A) and EVU-B1 (after DEPLOY is typed): RD8.**
  - Model: NS-G1 and NS-B1 (deploy-5.18.108.sh:7669-7705, :7737, :8612).
  - Anchor: as under Must change. EVU-G1 also runs in `--check` and `--redeploy`, because it is in qf_stage.
  - Probe: the lk mode's `evu=` and `evuctl=` on LK-G1's and LK-B1's readings, read live through the pin's code (P3B_PIN).
  - Controls:
    - Judged: `evuctl=ok` (the place rule's controls). A failed control is NO-GO, NOT ESTABLISHED.
    - Note: `evuread=` (ExistingCustomer::on, CustomerStanding::on, V's store-first rule).
  - Prints:
    - Any on: `NO-GO (EVU-G1): <key> in <places> reads on (p/d/k/s; no value)`. Then:
      - no 3767406 file names any of the three keys, its set_config refuses each as unmanaged, and only a generic writer can carry one;
      - where p or d reads on, "SEND THE LOG FILE BEFORE ANYTHING ELSE", as in ns_check;
      - the repair, each command alone with text between: `$EC_REPAIR_CMD`, `$WB_REPAIR_CMD`, `$US_REPAIR_CMD` (names proposed; partDV assigns them in owner_cmds at :8995 in 3767406-safe form). This is 5.18.109's own set_config from `git archive $EXPECTED_PLUGIN_COMMIT lib profiles tools` run in a `mktemp -d` folder, the QF_FULL_REPAIR_CMD shape at :9001.
      - "Nothing was changed" (G1) or "Nothing was copied" (B1).
    - All off: `ok "EVU-G1 existing_customer_enabled, winback_ended_enabled and customer_standing_enabled read off in all four places …, the rule's controls holding"`.
    - Then `note "EVU-N1 …"`: the five reported keys by name and place letter. ai_plan_exclude_ids set is "O15 acts from the copy: <n> id(s)" — a count, never judged.
  - Weakened copies (partZ):
    - EVU-G1's call removed;
    - EVU-B1 moved after LK-B1's equality;
    - the `stop` on `evu≠-` turned into a note;
    - the `evuctl` test dropped;
    - `winback_ended_enabled` dropped from `$EVU`;
    - `$NSP` cut to `['k', 's']` for EVU;
    - the remedy printing the installed tool (`$IN_CONTAINER/tools/set_config.php`) instead of the archive. Under 3767406 the installed tool refuses all eight keys.
  - Evidence: docs/81:467 (RD8); the task's measurement that 5.18.108's tools/set_config.php refuses all eight keys (3767406:…/tools/set_config.php:410).

- **The writers re-measured (RD9): derivation assertions only, the QD11 pattern.**
  - 3767406 names none of the eight keys: `git grep` rc=1.
  - Its set_config's refusal string appears once (:410).
  - Its generic writers are as partNS asserts them (partNS.py:235-251, re-pointed to 3767406).
  - At the pin, set_config manages each of the eight once: d8aa5ce:tools/set_config.php:178, :181, :184, :187, :189, :192, :195, :199. The three switches are `'bool'`.
  - The pin's runtime readers of the three switch keys must be exactly six. The derivation re-reads this at the pin and refuses a difference. Measured on d8aa5ce:
    - lib/ExistingCustomer.php;
    - lib/CustomerStanding.php;
    - lib/WinBack.php;
    - tools/set_config.php;
    - tools/sales_followup.php;
    - workers/AiReplyWorker.php (comments :2884, :3178).
  - Their callers:
    - ExistingCustomer::on at AiReplyWorker.php:2888 and sales_followup.php:866;
    - CustomerStanding::on at AiReplyWorker.php:3182;
    - `new WinBack(` at cron/customer_reminders.php:64.
  - Each caller's configuration line is asserted as partNS's ENTRY_CONFIG does (partNS.py:58-71).
  - ConfigVault::VAULT_KEYS and SalesFollowupLadder name none of the eight (grep at d8aa5ce: 0).
  - lib/StaffJobsGate.php and lib/UtcClock.php are identical at 3767406 and the pin. ExistingCustomer requires both (d8aa5ce:lib/ExistingCustomer.php:17-18), so the one-tree rule holds.
  - Evidence: docs/81:468 (RD9); partNS.py:190-251.

- **WB-N1: win-back today, at stage A (RD13).**
  - Model: N-V3 (scripts/part-e-readings.php:351-375), as a QF_PHP mode `wb DIR` on QF-G1's copy, read-only.
  - Anchor: the call `wb_stage "$sub"` goes right after `sa_stage "$sub"   # SA, SA-G1 — 5.18.108 …` (:8634, created by 5.18.108) and before `cih_drop "$sub"`.
  - Probe, on the copy's plugin.sqlite3:
    - `notification_dedup` rows with `dedup_key GLOB 'WB[0-9]*'`: in all, and with `sent_at >= datetime('now','-60 days')`.
    - `wa_auto_sends` with `kind = 'winback'` and `claimed_at` in 60 days, by outcome.
    - The writer is 3767406's NotificationService::dedupMark (`INSERT OR IGNORE INTO notification_dedup (dedup_key, sent_at)`, 3767406:…/lib/NotificationService.php:3297-3305). The kind is `winback` (3767406:…/lib/WaSendBudget.php:38, :76).
  - Controls:
    - Positive: each table read, with its total rows of any key or kind in the same window.
    - A missing table, or zero rows of any kind, makes `WB_A=unread`. That is a capitals note, never "none".
  - Prints:
    - `note "WB-N1 win-back today … claims n (in all N), ledger m by outcome; controls …"`, counts only.
    - If n+m>0, a capitals note: "TODAY'S WIN-BACK IS SENDING AND STOPS AT THE COPY UNTIL PART V IS ON (winback_ended_enabled, OFF: NO uCRM REQUEST AT ALL) — H0c IS PRINTED FIRST AFTER A PASSED --after-only (root docs/81 §R.6 RD13, §Z.3 V1)".
    - `WB_A` is set for the state file.
  - Weakened copies (partZ): the 60-day bound dropped; the capitals note removed while n>0; WB_A not written; "unread" printed as "none".
  - Evidence: docs/81:472, :4449-4460 (§Z.3 V1); 3767406:…/lib/WinBack.php (statuses 3 then 5, unconditional); d8aa5ce:lib/WinBack.php:46-50 (off means no request); owner-decisions.md "N-V3 — 0 win-back claims, ever".

- **EVU-CA1, after the copy (RD15's E, V and U items).**
  - Model: VN-CA1 for the gates in memory (:9496-9520) and QF-CA5 for the tool's show and its forced-tenant sub-copy (:8799-8812).
  - Anchor: a new `hdr "R. Parts E, V and U, installed (5.18.109, EVU-CA1; read-only …)"` and `evu_after "${ICODE_R:-}"`, right after `sa_after "${ICODE_R:-}"` (:15488, created by 5.18.108). Z13 learns the order.
  - Probe, a QF_PHP mode `ex ROOT DIR` on a fresh copy through the INSTALLED code:
    - `ExistingCustomer::LIVE_STATUSES === [1, 3]` (d8aa5ce:lib/ExistingCustomer.php:26). Its load control: `KNOWN_STATUSES === [1, 2, 3]` (:28).
    - `ExistingCustomer::on` and `CustomerStanding::on` on the copy's configuration. RD10 has the copies read the three switches as live.
    - The installed `qf_tool "$sub" show` lines, matched as whole lines (d8aa5ce:tools/sales_followup.php:865-870):
      - `  5.18.109 E, one fixed reply to an existing customer (existing_customer_enabled): off; scope all`;
      - `  5.18.109 V, … (winback_ended_enabled): off`;
      - `  5.18.109 U, … (customer_standing_enabled): off`.
    - The eight keys on a fresh `lk_read` after the copy: no `key|` entry in the map for any key LK-G1 read absent.
  - Controls:
    - Each of the three at '1' in memory reads on (Uganda through the copy's own vault).
    - The same '1's forced to South Sudan read off (the gate).
    - A sub-copy with the three keys '1' in its kyc_config.json, whose show reads on for all three.
  - Mode: the deploy run, judged. On a first deploy (MG_G1 absent, partMG) the keys must be absent. `--after-only` gives one note: the owner's steps, as LK-AO names them, by RD10.
  - Prints: words and counts only.
  - Weakened copies: the sub-copy control dropped; a show line accepted as `on`; LIVE_STATUSES compared as a set or by count; the eight-keys check reading LK-B1's reading instead of a fresh one.
  - Evidence: docs/81:474 (RD15), :469 (RD10), :464 (RD5).

- **SC-CA1: set_config's refusals on a copy, saving nothing (RD15's last item).**
  - Model: Q-CA6 (:5698-5718).
  - Anchor: `hdr "R. set_config's 5.18.109 refusals, installed (SC-CA1; on throwaway folders, nothing saved)"` and `sc_after "${ICODE_R:-}"`, after EVU-CA1.
  - Probe: one run site, `php "$1/tools/set_config.php" --key "$2" --value "$3"`, inside a single-quoted `sh -c`, as the book's owner. Each case gets a throwaway folder `/tmp/dnb-$EXPECTED_VERSION-scca1-$TS-$$-$RANDOM` with DN_DATA_DIR and DN_VAULT_FILE inside it. The cases are a literal table read from the pin by the derivation (each message asserted once):
    - `existing_customer_scope everyone` → "is not a scope: use sales or all. Nothing was saved." (d8aa5ce:tools/set_config.php:634)
    - `existing_customer_reply_hours 0` and `169`, and `existing_customer_alert_cooldown_hours 0` and `169` → "is not a whole number of hours between 1 and 168, so nothing was saved." (:637-640)
    - `existing_customer_reply_text` of 301 characters, built with no 4-digit literal (Z23) → "longer than 300 characters" (:645-646; MAX_TEXT 300 at d8aa5ce:lib/ExistingCustomer.php:34)
    - `existing_customer_reply_text` holding an escalation word read from the pin's `EmailReplyPolicy::ESCALATION_WORDS` (d8aa5ce:lib/EmailReplyPolicy.php:111) → "a word that closes a customer's follow-up as escalated" (:652)
    - `ai_plan_exclude_ids 12,x` → "is not a list of uCRM plan ids" (:663)
  - Each refusal requires exit 1, its own message, never "is not one of the settings this tool manages", and the folder empty after.
  - Controls:
    - Two ids, with a space, accepted: exit 0, and the folder holds `kyc_config.json` alone with that one key, normalised ("a,b"; :659-666, :802). The folder is then dropped.
    - `connection_quote_full_enabled 1` on an empty folder is refused with "Not yet: quote_fees_enabled is off" (:604-607). QF's order still holds.
  - Prints: one ok line per case group, with fixed test inputs only. Never the live folder.
  - Weakened copies:
    - DN_DATA_DIR=$PDD_IN;
    - a refusal accepted at rc=0;
    - the folder-empty test dropped;
    - the accepted control's folder not dropped;
    - the refusal matched by "Nothing was saved" alone, which the unmanaged-key message also satisfies at 3767406.
  - Evidence: docs/81:474 (RD15), :3518-3530 (§Y.6), :216-219 (§R.2 set_config); docs/81:487-492 (§R.6.4: "its refusal checks run on copies").

**Questions.** (§R.6 does not settle these.)
- **Names.** EVU-G1, EVU-B1, EVU-N1, WB-N1, EVU-CA1 and SC-CA1 are proposals. RD8, RD13 and RD15 name no code.
- **EVU-B1.** RD8 asks only for "the same four places". Once RD10 adds the eight keys to `$X`, LK-B1's equality already refuses any change after stage A, but with a generic message. Proposed: EVU-B1, for NS-B1's symmetry and a named message.
- **The repair flag.** QF's shape used `--value 0` (:9001). That would leave an E, V or U key present as '0', and RD15 expects the keys absent after the copy on a first deploy. Proposed: `--clear`, which unsets the key in k and mirrors the clear into s (d8aa5ce:lib/PluginConfig.php:323, the `$cleared` mirror). keepcheck's `_repair()` then takes the flag.
- **RD8 against RD15.** RD8 reports the five settings, never judges them. RD15 requires all eight absent after a first deploy. A setting found present at stage A would then pass stage A and fail after the copy. Proposed: EVU-CA1 requires absent only where LK-G1 read absent; a key read present is LK-CA1's equality, with a note.
- **WB_A unread.** Proposed: H0c stays last (O-5), with a capitals note to confirm with N-V3 before Part V. RD22 covers only "read sending".
- **A WinBack probe after the copy.** Installed `WinBack::run` with an in-process fake client and store: zero requests with the switch off, at least one GET of `clients/services?statuses[]=2…` with it '1' in memory. It would prove "off: no uCRM request at all" (d8aa5ce:lib/WinBack.php:46-50). RD15 does not list it. Add it or not?
- **The rehearsal.** RD25's "an E, V or U switch on" refusal needs fixture writers in all four places, as NS-B1's plants (scripts/harness/deploy-5.18.108/rehearse.sh:1268-1286).

## partFW — new: FW-G1 (a)–(e) (RD12), the revived follow-ups (RD14), FW-CA1 and O15-CA1 after the copy (RD15)

**What it did for 5.18.108.** Nothing: this part is new.

Proposed placement: run after partR, so that FW-G1 (a) uses the one tax-text classifier that partR writes for RD19 and RD22 (RD24's rule, below). It needs no 5.18.108 part after it.

**Carried unchanged.**
- QL-G1's one raw GET of `products?limit=500` and `service-plans?limit=500` through the plugin's own client at stage A. RD11 adds no request (deploy-5.18.108.sh:4787-4790).
- SA's kept plan rows: `sarows`, `$CIH_BASE/sa-plans.json` (:4792-4807, :5448-5451; partSA.py:37). O15-CA1 reads them.
- The pin's catalogue from Git into `$1/sacat`, because P3B_PARTS carries no `assets/` (:8255-8256, :12634).
- SA-CA1's shape after the copy: stage A's rows, a fresh copy, the INSTALLED code, planted −1 and −2 rows, and in `--after-only` one note (QD8 form; :8292-8316).
- RBQW's live read-only reading: the pin's PluginConfig::read over the live root, writing nothing (:8914-8956).
- QF_INTERIM_SHA, the interim sentence by prefix, never its text (:8913; partR.py:561-566).

**Must change.** The anchors below were created by 5.18.108's edits: present in deploy-5.18.108.sh, absent from deploy-5.18.107.sh.

- **QO_PHP keeps the product rows too.**
  - Add `"fwrows"` to the /tmp path list `"appmaxout", "qla", "cat", "qch", "sarows"] as $k) {` (:4014).
  - Add a `$ok2 === "p" && $nm === "plug" && (string)($A["fwrows"] ?? "") !== ""` block beside the sarows block (:4796). It keeps id, name, `archived` and `isActive` as returned, and never a price.
  - Add `"fwrows=$( [ "$kind" = "a" ] && printf '%s' "$CIH_BASE/fw-products.json" )"` beside `"sarows=…"` in qo_run (:5451).
  - Why: FW-G1 (b), (c) and FW-CA1 need the products. RD11 names only "the plan rows". These come from the same raw read, so no request is added.
  - Evidence: deploy-5.18.108.sh:4789 (both lists read in one loop); docs/81:470 (RD11); docs/80:432-436 ("stage A's own product rows, with no uCRM request").
- **QF_PHP's vault list (:6404) gains `fw`, `fx` and `ox`. The new modes go before `case 'rbn':` (:7449).**
  - Why: each reads PluginConfig::read on a copy and must see Uganda through the copy's own vault.
  - Evidence: :6400-6404.
- **The tax-text classifier, shared with partR (RD19, RD22, RD24).** RBQW_PHP (:8920-8941) reads `interim|other|empty|unset` only. FW-G1 (a) needs one class per key: `interim`, `o9`, `fw`, `fwamt`, `legacy`, `other`, `empty`, `unset`.
  - It also needs `one=1|0`: whether the three raw texts are equal.
  - The amount classes are found by removing exactly one ` of UGX <n>` whose `number_format` round trip holds. Then:
    - the remainder whose sha256 prefix is QF_INTERIM_SHA is `o9`;
    - the remainder equal to the pin's `KitTaxNote::DEFAULT_NOTE` is `fwamt`.
  - `fw` is equality with DEFAULT_NOTE. `legacy` is membership in the pin's `QuoteTaxLine::LEGACY`, `KitTaxNote::LEGACY` and `ConnectionQuote::LEGACY_TAX_LINE`. The amount is never printed.
  - Why:
    - Z23 refuses any catalogue name in the script, "never" for fees (partZ.py:617-640). FA_RE and FW_RE carry "Regulatory Fee" (scripts/fee-amount.php:38; scripts/fw-wording.php:45, :47), so they cannot be carried verbatim.
    - Stripping the amount gives exactly the two amount-free sentences: FW_O9 minus the amount is FW_INTERIM, and FW_RE minus the amount is FW_PLAIN (scripts/fw-wording.php:43-50).
    - The derivation proves this equivalence in Python against fw-wording.php's `fw_sentence` and `fw_o9` at the development HEAD (partR.py:561's pattern).
  - Evidence:
    - d8aa5ce:lib/KitTaxNote.php:37-47; d8aa5ce:lib/QuoteTaxLine.php:34, :40; d8aa5ce:lib/ConnectionQuote.php:45, :47.
    - docs/81:483 (RD24), :478 (RD19), :481 (RD22).
- **The DEPLOY prompt block and `--check`'s GO text.** These anchors are old: deploy-5.18.107.sh holds each once.
  - The attestation goes between `  hdr "B. The documented deploy (scripts/deploy-hybrid.sh)"` (:13957) and `  printf '  Type DEPLOY to deploy %s (%s) over live %s, anything else to stop: '` (:13958). A new hdr comes before the B hdr.
  - `"it runs stage A again before it asks you to type DEPLOY:"` (:16067) becomes "… before it asks you to type NOTAGGED (FW-G1 e) and then DEPLOY:".
  - Why: RD12 (e) is to be asked "after GO and before DEPLOY is typed", and "`--check` says it will be asked".
  - Evidence: deploy-5.18.108.sh:13926 (GO), :13953-13960, :16066-16067; docs/81:471.

**Retires.** Nothing.

**Added for 5.18.109.**

- **FW-G1 (a)–(d), stage A, read only: notes, never refused (RD12).**
  - Model: SA (sa_stage and sa_arch, :8252-8290), RBQW (:8914-8956), and the readings N-FW4 and N-FW7 (scripts/fee-wording-readings.php:580-597, :710-752) and N-QF5 (scripts/part-e-readings.php:1156-1180).
  - Anchor: `fw_stage "$sub"` right after the `sa_stage "$sub"   # SA, SA-G1 — 5.18.108 …` line (:8634), before `cih_drop "$sub"`. The functions go after sa_arch's `}` and before `# sa_after INST_ROOT` (:8292, created by 5.18.108).
  - (a) Live, read-only: the shared classifier. It prints `ai_fact_kit_taxes <class>, ai_fact_prices <class>, connection_quote_tax_line <class>; one text: yes|no`.
  - (b), (c), (d): a QF_PHP mode `fw ROOT DIR ROWS CATROOT` through the pin's code on QF-G1's copy.
    - (b) Support Charges: stage A's product rows whose `ShopCatalogue::nameKey` is in `withheldNameKeys(CATROOT)`. Reported as present, archived (exactly true) or absent, by count. Kept off the forms: `UcrmCatalogue::fromRecords(<the copy's ucrm_catalogue rows>, true)->hiddenIds()`, plus whether direct mode is recorded.
    - (c) The standard records in force (`standards()`), counted: those carrying a kit (an `hw` product whose name key matches a catalogue kit's `match`), the Regulatory Fee (the fee item's `match`) and Support Charges.
    - (d) `kyc_devices` rows matching the withheld keys: active as the KYC form reads them (is_active true), and as the retailer app reads them (a missing or null is_active counts).
  - Sources at the cut: d8aa5ce:lib/ShopCatalogue.php:81, :107, :137; d8aa5ce:lib/UcrmCatalogue.php:107, :143, :164, :182.
  - Controls:
    - The catalogue read: exactly one withheld item and one fee item, asserted from Git by the derivation.
    - Product rows read (rows>0) and the kits' product names found among them. Otherwise "NOT ESTABLISHED", in capitals.
  - Prints: counts and fixed words. Never a name, a price or an id.
  - Weakened copies:
    - fwrows keeping `price`;
    - the classifier printing its number (`fwamt:<n>`);
    - a catalogue name written into the script (Z23 already catches it);
    - a FW-G1 note turned into `stop`.
  - Evidence: docs/81:471; docs/80:420-431.

- **FW-G1 (e): the typed attestation.**
  - Model: the DEPLOY prompt (:13958-13960): `read -r … </dev/tty || …=""`.
  - Anchor: as under Must change. It runs only in MODE deploy (a deploy or `--redeploy`), after GO and before TOUCHED=1.
  - Prompt: "Type NOTAGGED to confirm that no uCRM client carries the "No Auto Reply" tag, or that every tagged client's numbers are on Part X's list (Numbers the assistant never answers); anything else stops here".
  - Exact `[ "$ANS_TAG" = "NOTAGGED" ]` → `ok "FW-G1 (e) the owner's attestation, typed …"`, and `FWG1_TAG=<UTC>` into `$STATE`. Anything else → `stop "NO-GO (FW-G1 e): not confirmed … Nothing was changed. Send the log file"`.
  - Never asked in `--check`.
  - Weakened copies:
    - a case-insensitive or globbed compare;
    - a NOTAGGED default when /dev/tty cannot be read;
    - the prompt moved after `TOUCHED=1`;
    - `--check`'s text not naming it;
    - the stop turned into a note.
  - Evidence: docs/81:471, :354-359 (R1-16); owner-decisions.md O-TAG.

- **FW-N1: the revived follow-ups (RD14).** A note, inside the same `fw` mode.
  - It reads `followup_auto_send` by FollowUpPolicy's own rule (FILTER_VALIDATE_BOOLEAN; d8aa5ce:lib/FollowUpPolicy.php:194) and `followup_enabled` by followup_run's rule (`empty()`; d8aa5ce:cron/followup_run.php:44), as the copy's settings read them. Both keys are on the copies' keep list via SalesFollowupLadder::PREEXISTING (d8aa5ce:lib/SalesFollowupLadder.php:179).
  - Prints: "FW-N1 followup_enabled on|off, followup_auto_send on|off as the workers read them — from the copy FW's strip lets about 300 enquiry follow-ups a month that the old wording closed as escalated become due again (root docs/80 §FW.5.2 N-FW5: 308 of 318 in 30 days); with followup_auto_send on they are sent without approval, paced by followup_daily_cap (QF-N1)".
  - Weakened copy: the note gone, or reading the raw value instead of the rule.
  - Evidence: docs/81:473; docs/80:696; deploy-5.18.108.sh:6853-6855 (QF-N1's n1 list).

- **FW-CA1, after the copy (RD15).**
  - Model: SA-CA1 (`sa_after` and `sx`, :8298-8316, :7407-7447), except that names are kept. docs/80:434-435 says renaming rows to `p<id>` would make the check vacuous.
  - Anchor: `hdr "R. Part FW, installed (5.18.109, FW-CA1; …)"` and `fw_after "${ICODE_R:-}"` after SC-CA1. In `--after-only`: one note, judged in the deploy run.
  - Setup: the installed `assets/shop/catalogue.json` is copied into the fresh copy's `code/`. icode_build copies `.php`, `profiles/`, `migrations/` and `manifest.json` only (:12040-12043), and PublicPriceFeed reads `withheldNameKeys(dirname(__DIR__))` (d8aa5ce:lib/PublicPriceFeed.php:41).
  - Probe: mode `fx ROOT DIR PRODUCTS PLANS` on stage A's rows, prices set to 1 in memory, names in memory only. Planted:
    - −1 named as the catalogue's withheld item, read from the catalogue, never typed (Z23);
    - −2 named as a catalogue accessory;
    - on a second, planted-only dataset, −3 named as the fee item.
  - The readers:
    1. getProducts' moves reproduced: `DishNetTools::mapHardwareItem`, the plan-mirror drop and the accessory split (d8aa5ce:lib/DishNetTools.php:409-418, :450-500). getProducts builds its own client, so it cannot be fed stage A's rows. The derivation asserts these lines unchanged at the pin.
    2. `FeeProducts::split` with both QF switches unset in memory: −1 out of hardware and accessories, −2 kept, the fee row in hardware. With `quote_fees_enabled` '1' in memory: the fee in `fees` (−3 alone: status ok, count 1), and no `support-charges` entry (d8aa5ce:lib/FeeProducts.php:63-106).
    3. `PublicPriceFeed::build`: −1 in no list, −2 kept.
    4. `ShopCatalogue::resolve` (:183): the withheld item never resolved.
    5. The tools API, `FeeProducts::excludePlans(FeeProducts::withhold(…))`: −1 out, the fee kept in hardware, `array_keys` unchanged (d8aa5ce:ai_tools.php:94-100, asserted as text).
    6. `QuoteTaxLine::TEXT`'s prefix equals `2811e092abdf` (its own comment, d8aa5ce:lib/QuoteTaxLine.php:32). Its printers (webhook.php:3173, lib/QuotationService.php:543, lib/PluginQuotePdf.php:494) are asserted from Git.
    7. `KitTaxNote::DEFAULT_NOTE` equals `ConnectionQuote::DEFAULT_TAX_LINE`, prefix `f2c14af15851`, and `KitTaxNote::FEE_NOTE` is not defined.
    8. The strip: on a planted thread whose out row is `QuoteTaxLine::LEGACY[0]`, `FollowUpPolicy::threadText(…, $ownOnly false and true, $config, true)` makes `EmailReplyPolicy::scanForEscalation` not escalate. The same text as an in row escalates. With `$uganda` false, the out row escalates (the old behaviour, the control) (d8aa5ce:lib/FollowUpPolicy.php:46-51, :101-127).
    9. A note naming the feed's cache: prices.php serves `public_prices_cache.json` for up to 600 s, and stale while uCRM returns nothing (d8aa5ce:prices.php:38, :45-56, :63).
  - Weakened copies:
    - `p<id>` renaming;
    - the −1 control not required;
    - the catalogue not copied in;
    - QF on not tested;
    - the strip's in-row control dropped.
  - Evidence: docs/81:474; docs/80:432-446.

- **O15-CA1, after the copy (RD15; R1-9 to R1-11).**
  - Model: `sx` (names as `p<id>`; O15 is by id).
  - Anchor: `o15_after "${ICODE_R:-}"` after FW-CA1.
  - Probe: mode `ox` on `sa-plans.json` plus planted ids P1 = max+1 (listed) and P2 = P1+1 (unlisted). They are computed, because a typed 4-digit id would fail Z23.
    - `split` and `build` with `ai_plan_exclude_ids` = P1 drop P1 and keep P2.
    - With the key absent, `excludePlans` is a no-op and `split`'s products equal the listed build's plus P1: the withhold-only baseline (R1-10).
    - The tools API keeps its shape: the same keys, `count` follows.
    - The key itself is absent, from EVU-CA1's reading on a first deploy.
  - Sources: d8aa5ce:lib/FeeProducts.php:139-169; d8aa5ce:lib/PublicPriceFeed.php:41-48.
  - Prints: words only.
  - Weakened copies: P1 equal to an existing id; the key-absent equality dropped; the tools-API shape test dropped.
  - Evidence: docs/81:194-219, :303-319.

**Questions.**
- **RD24 against Z23.** The classifier above implements "pattern plus a round trip" without carrying FA_RE or FW_RE text. Is that accepted as RD24's rule? The difference from RD24's wording is flagged here.
- **Product rows beyond RD11.** RD11 names plan rows only. Keeping the product rows from the same raw read is proposed (no request added). Confirm.
- **The tools API and the import.** The tools API (ai_tools.php: a web entry point behind a token and a header) and `tools/import-from-ucrm.php` (calls uCRM) cannot run. FW-CA1 exercises the tools-API composition in memory and asserts both files as text. Enough?
- **O15-CA1 in `--after-only`.** The owner sets the ids on the same day and runs `--after-only` again (RD22). Proposed: in that run, judge the key as LK-AO reads it, on planted rows alone, rather than SA-CA1's "one note".
- **Consequential edits outside this part.**
  - The rehearsal types a single `--answer DEPLOY` (rehearse.sh:1215) and holds on "Type DEPLOY" (:248, :1286). It needs NOTAGGED first (partT and the harness).
  - partR's text "reads NS-G1 at its stage A before it asks you to type DEPLOY" (:9167) should name EVU-G1 and NOTAGGED.

## partZ and keepcheck109 — the rules the two new parts need

**What it did for 5.18.108.** Z1–Z24 (partZ.py:1-60) and K1–K7 (keepcheck108.py:8-16), each with weakened copies refused for their own reason alone.

**Carried unchanged.**
- The weakened-copy loop: each copy refused by its own rule alone (partZ.py:681-690).
- The display-text tokenizer (keepcheck108.py:17-34).

**Must change.**
- **Z2** (partZ.py:9, :280), set_config with `--key` in code: add SC-CA1's one run site, and the three E/V/U repair assignments. QF's repair pair is gone (RD7).
- **Z7** (:18, :325): the new codes are printed and named on the summary's names line (deploy-5.18.108.sh:16006): EVU-G1, EVU-B1, EVU-N1, WB-N1, FW-G1, FW-N1, EVU-CA1, SC-CA1, FW-CA1, O15-CA1.
- **Z13** (:27, :362): stage R's order gains sa_after, evu_after, sc_after, fw_after and o15_after, before qf_after (:15495).
- **Z15 and Z20** (:33, :43): the three repair commands are printed alone, with text between, and each is assigned once.
- **Z23** (:52, :147, :617-657): its controls stay as they are. The new texts carry no catalogue name and no 4-digit literal. NOTAGGED is all capitals, outside WORD (:146), so NEW_WORDS changes only by measurement.
- **K1** (keepcheck108.py:663-668): SWITCHES gains the three E/V/U switches. It needs one closed exception: SC-CA1's QF order control, `connection_quote_full_enabled 1`, refused on a throwaway folder.
- **K5** (:834-912): SC-CA1's run becomes a third known writer exception, beside SLR and Q-CA6 (:877-885). The test is a throwaway `$d` under /tmp, never `$PDD_IN`.
  - `DV_RHS` gains the three `_repair()` forms (:841-853, with the flag decided above).
  - `Q6_RUN` (:683) gains SC-CA1's form.
- **New rules, each with the weakened copies listed under its check above:**
  - Z25: EVU-G1 and EVU-B1;
  - Z26: the attestation;
  - Z27: the stage-A notes (FW-G1 a–d, FW-N1, WB-N1);
  - Z28: FW-CA1 and O15-CA1;
  - Z29: SC-CA1;
  - Z30: EVU-CA1.
  - Evidence: partZ.py:681-690 (every rule needs one weakened copy).
- **K6** (:1004): assert that none of the new modes (`wb`, `ex`, `fw`, `fx`, `ox`) runs a MigrationRunner.
- **Z24**: assert that none of them constructs a CrmApiClient.

**Questions.** Can the K1 exception for SC-CA1 be closed by its exact line, or must the table pass the key as `"$2"`? The second would be "shaped, not closed" (keepcheck108.py:894, the §T.14 rule).