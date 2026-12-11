# deploy-5.18.108.sh — the map of the 5.18.107 derivation against 5.18.108 (11 Dec 2026)

Written by six read-only readers (root docs/77 §QF.15.1); the derivation's work list. Root docs/77 §QF.15.3's decisions answer
the open questions below and win where they differ. Line numbers are those of scripts/deploy-5.18.107.sh (S107) and of the
wip/derive-5.18.107/ parts, as read on 11 Dec.

## partA — identity: the pin, the baseline, the PREV chain, the three sha256 lists and their counts, OUT, COPY_MARK, QC-RB1, the constants' release-naming comments

**What it did for 5.18.107.** It refused any source that was not 5.18.106's script pinned to bf29cbd: VERSIONS 105/106/107, BASELINE_COMMIT_FULL = bf29cbd's parent, RELEASE_BRANCH release/5.18.106. It asserted 5.18.106's own lists (455 kept, 23 pinned, 20 changed, 3 added) at the sha256 Git gives each, and checked EXPECTED_ADDED/EXPECTED_CHANGED against Git's 7835906→bf29cbd delta. It read 5.18.107's delta from Git: 40 added (nine lib classes, migrations/092, 30 tests) and 75 changed, of which 36 changed and 10 added are runtime. It asserted that HELD, HELD_ELSEWHERE and NOT_IN_DELTA lie outside the delta and that LEAVES (QuoteTaxLine, the event processor, NotificationService, the ladder, the switch tool, evo_webhook.php, the watchdog) lie inside it. It split the 75 changed files into 46 from 5.18.106's kept list, 16 from its delta and 13 in neither. It built the kept list (455−46)+(23−16)=416 and asserted every kept file identical at bf29cbd and the pin, every changed file different, and every added file absent at bf29cbd. It rewrote PREV_KEPT/PREV_CHANGED/PIN_SHA256S, their _N counts, EXPECTED_ADDED/EXPECTED_CHANGED, the pin and baseline constants with their comments, RELEASE_BRANCH, OUT, and every /root/dnb-5.18.106 literal. It shifted the PREV chain and added PREV10=5.18.97, updating A14's loop, its three messages, its ok line (which now names the whole chain) and its comments. It kept COPY_MARK on cron/followup_send.php. It rewrote QC-RB1: 40 words, mutants_K and mutants_W qualified (DF-3), the control r107_revert.php at 50 lines, and the glob/reach notes. It also updated the comments that name a release: the CIH tool, MOVELIST, the repair key, V4, and A22's public.php note (DF-2).

**Carried unchanged.**
- The mechanism: block(), replace_block(), sums(), wrap(), flat() and enum(). Every edit asserts its anchor, count and result.
- The kept-list rule: (previous kept ∪ previous pinned) − delta. Each kept file is identical at base and pin, each changed file differs, each added file is absent at base, and no path holds a space or glob character.
- RELEASE_A_BASE (e076632) and BRANCH are carried.
- PREV_STATE is $BASELINE_VERSION's by itself (deploy-5.18.107.sh:1678), so it follows to 5.18.107's state file with no edit.
- QC-RB1's shell machinery stays: qc_rb1_n, the sweep of every file $BASELINE_COMMIT tracks (data/ aside), a missing file counting as a failure, and the control-count case (deploy-5.18.107.sh:15669-15720). Only its words, control, counts and prose change.
- NOT_IN_DELTA's five (tabs/admin/ceo_dashboard.php, tabs/sales/more_menu.php, tools/cash_in_hand.php, lib/CashbookService.php, cron/master.php): none is in 5.18.108's delta (delta108.txt).
- HELD_ELSEWHERE (main.php, tests/test_cash_in_hand_p3b.php): unchanged at 771a3c1 and at the build's HEAD d21925f.
- The QC-RB1 test-glob assertion for tests/test_quote_followup.php still holds. The file is unchanged at d21925f, and every 5.18.108 test file under tests/quote_followup/ matches its two globs (^[A-Z]{1,2}_…\.php: QB_build, QG_prompt, QT_followup, QV_web, QY_yes, YB_boundary; ^mutants_[A-Z]{1,2}\.php: mutants_QF).
- The assertion that no runtime file of the baseline names a test section folder: `git grep -E 'quote_followup/|catalogue_direct/'` over 771a3c1's non-test PHP returns nothing (rc=1).
- The pin-name rules: the short form is 7 characters, each short hash names one commit, and nothing is touched outside dishnet-hybrid-sudan/. The release branch's diff 771a3c1..d21925f holds no root file.

**Must change.**
- VERSIONS and the source-identity asserts: VERSIONS = ("5.18.106","5.18.107","5.18.108"). The source's EXPECTED_PLUGIN_COMMIT_FULL must be 771a3c12fd92cf195ed51b480becd8e21b9939ed and its BASELINE_COMMIT_FULL bf29cbd7171639f93e674ab174a6d09948b68932 (771a3c1's parent). The source's RELEASE_BRANCH is release/5.18.107, rewritten to release/5.18.108.
  - Why: The source is now 5.18.107's script, pinned to 771a3c1. Every identity assert names the previous triple.
  - Evidence: wip/derive-5.18.107/partA.py:28, :172-188, :286; scripts/deploy-5.18.107.sh:772-779
- The source's own list counts: N_KEPT_106/N_PIN_106/N_CHANGED_106 = 455/23/20 and N_ADDED_106_SRC = 3 become 416/115/75 and 40. Re-point the sha checks: the source's PREV_KEPT and PREV_CHANGED at bf29cbd's sha256 (previously 7835906's), its PIN_SHA256S at 771a3c1's. EXPECTED_ADDED/EXPECTED_CHANGED must equal Git's bf29cbd→771a3c1 delta.
  - Why: partA first proves the source is the script it expects, by its own lists. 5.18.107's lists are 416/115/75 (+40 added).
  - Evidence: partA.py:23-24, :190-213 (the base105 sha loops); deploy-5.18.107.sh:1309 PREV_KEPT_N=416, :1393 PREV_CHANGED_N=75, :1515 PIN_SHA_N=115, :1574-1575
- 5.18.108's delta constants, measured on d21925f and to be re-read at the cut: 11 added and 35 changed (46 pinned). The 35 changed are 8 from 5.18.107's kept list (cron/followup_run.php, lib/AlertService.php, lib/FollowUpPolicy.php, lib/Handover.php, lib/PublicPriceFeed.php, prices.php, shop.php, webhook.php), 25 from its pinned list, and 2 in neither (tests/test_shop_part1.php, tools/followup_doctor.php). The new kept list is (416−8)+(115−25) = 498. Runtime files: 20 changed, 3 added.
  - **Amended 11 Dec (release suite, pass 1):** three more test files carried the 5.18.107 version pin and now carry 5.18.108's: `tests/test_bank_boundaries.php`, `tests/test_cashbook_physical_list.php`, `tests/test_quote_company.php`, each in 5.18.107's pinned list. The figures become 11 added and 38 changed (49 pinned): 8 from the kept list, 28 from the pinned list, 2 in neither; the new kept list is (416−8)+(115−28) = 495. Runtime unchanged (20 + 3). Still re-read at the cut, never typed.
  - Why: These replace N_FROM_KEPT/N_FROM_PIN/N_NEITHER/N_KEPT_107 = 46/16/13/416, N_ADDED_107/N_CHANGED_107 = 40/75 and N_RT = 36/10. With the old values every count assert would refuse.
  - Evidence: partA.py:25-27; computed from deploy-5.18.107.sh's PREV_KEPT_SHA256S/PIN_SHA256S against the delta list (= git diff --name-status 771a3c1 d21925f)
- LIB_ADDED becomes [lib/FeeProducts.php, lib/PaymentClaim.php, lib/QuoteYes.php] and MIG_ADDED goes. The check at :202 must read 'the non-test added files are exactly the three lib classes', plus 'no added or changed file under migrations/'.
  - Why: 5.18.108 adds no migration, so sorted(LIB_ADDED + [MIG_ADDED]) can never match.
  - Evidence: partA.py:30-32, :202-206; delta108.txt: A lib/FeeProducts.php, lib/PaymentClaim.php, lib/QuoteYes.php, the rest tests/
- HELD must drop webhook.php, cron/followup_run.php and lib/FollowUpPolicy.php.
  - Why: All three are in 5.18.108's delta, so the loop at :211 raises 'PART A: 5.18.107 changes …' and the derivation stops.
  - Evidence: partA.py:55-61, :211-213; delta108.txt lines 'M webhook.php', 'M cron/followup_run.php', 'M lib/FollowUpPolicy.php'
- LEAVES is re-pointed to the eight files 5.18.108 takes out of the kept list: webhook.php, cron/followup_run.php, lib/FollowUpPolicy.php, lib/PublicPriceFeed.php, lib/AlertService.php, lib/Handover.php, prices.php, shop.php.
  - Why: 5.18.107's seven LEAVES are unchanged by 5.18.108 and rejoin the kept list, so the loop at :214 would refuse each.
  - Evidence: partA.py:65-67, :214-216; byte comparison 771a3c1 vs d21925f: cron/event_processor.php, lib/NotificationService.php, lib/SalesFollowupLadder.php, tools/sales_followup.php, evo_webhook.php, cron/wa_watchdog.php and lib/QuoteTaxLine.php are all the same
- COPY_MARK must move off cron/followup_send.php, to a runtime file 5.18.108 changes that exists at 771a3c1. COPY_MARK_107's assert ('in changed') and the comments move with it: deploy-5.18.107.sh:1737-1739, the history at :13848-13849 (add 'COPY_MARK since 5.18.108; 5.18.107 and 5.18.106 off cron/followup_send.php') and :13892.
  - Why: stamp_copy touches only $CHANGED, which is Git's 771a3c1→pin delta. cron/followup_send.php is not in it, so COPY_AT, RB_COPY_AT, R19 and A14 would read 5.18.107's stamp, not this copy's.
  - Evidence: deploy-5.18.107.sh:1740 COPY_MARK="cron/followup_send.php", :13838 stamp_copy loops over $CHANGED, :12140 CHANGED from git diff $BASELINE_COMMIT $EXPECTED_PLUGIN_COMMIT; partA.py:33, :441-452 ('if COPY_MARK_107 not in changed: raise'); cron/followup_send.php is identical at 771a3c1 and d21925f
- Wording defect from the 30 Nov record, in the copy-mark region: the copy line and its comments say V4 judges from the copy. V4 reads from the deploy's start (DEPLOY_STARTED). Fix the echo '— R19 and V4 judge from it', the comment 'R19 and V4 judge from it', COPY_MARK's comment '— COPY_AT, R19, V4 and A14 read the right moment', and the rollback comment 'never COPY_AT, which R19 and V4 read'.
  - Why: The deploy record lists this as a defect for the next release's script. partA rewrites these COPY_MARK comments anyway.
  - Evidence: docs/07-change-control.md:17321; deploy-5.18.107.sh:13897, :13893, :1738, :13850-13851; V4_SINCE="$(iso_time "$DEPLOY_STARTED")" at :14252
- The PREV chain is shifted again: PREV2 = 5.18.106 … PREV10 = 5.18.98, and PREV11 = 5.18.97 is added with DNB_PREV11_OUT, if the rule is kept. In partA: the source assert at :346 becomes range(2, 11), old[0] = 5.18.105, old[-1] = 5.18.97. NUM gains 11: 'eleven'. range(2, 11) becomes range(2, 12) at :374, :379 and :386. A14's loop gains "$PREV11_STATE" "$PREV11_STATE".prev-*, its three messages read '… of $PREV10_VERSION's or of $PREV11_VERSION's', and its ok line names PREV11. The chain comment becomes 'PREV11 keeps 5.18.97's STRAY_Q_FAILED record in reach, as PREV10 did in 5.18.107', and the PREV_STATE comment becomes '5.18.107's (production's COPY_AT of 30 Nov 13:44:12 UTC among its lines)'. The header paragraph and A14's file-list comment re-anchor on 5.18.107's text, and the A14 ok-line edit is re-anchored on the PREV10 form.
  - Why: The source already holds PREV2…PREV10, so the :346 assert refuses it. NUM[len(chain)+1] = NUM[11] raises KeyError at :361. The ok-line anchor at :373 (the PREV5 form) no longer exists.
  - Evidence: partA.py:71, :345-347, :361, :364, :373-375, :379, :386; deploy-5.18.107.sh:1678-1701, :13192, :13232-13233, :13241-13242, :13182-13189, :469; docs/07-change-control.md:17293 (copy 13:44:12 UTC)
- A14's copy comments, re-dated: 'rule 3 … 5.18.106's deploy is one' becomes 5.18.107's. 'a deploy of 5.18.107 / a rolled-back 5.18.107' becomes 5.18.108. '5.18.106's own copy (22 Nov 05:48:21 UTC) is followed by the --check begun on 23 Nov at 06:46:27 UTC' becomes '5.18.107's own copy (30 Nov 13:44:12 UTC) is followed by the quarantine's --check begun 30 Nov 19:17:06 UTC, which PASSED (root docs/07, 30 Nov)'.
  - Why: These comments describe what the PREV_COPY read means for the live release, which is now 5.18.107.
  - Evidence: deploy-5.18.107.sh:13200-13202, :13211-13217; partA.py:405-418; docs/07-change-control.md:17345 ('The quarantine's --check, 19:17:06 UTC: PASSED, 9 ok')
- The pin and baseline comments. EXPECTED_PLUGIN_COMMIT's comment for 5.18.108: Part QF on Uganda, 20 runtime files changed and 3 added (three lib classes), no migration. Two new switches, off at the deploy and absent live: quote_fees_enabled, then connection_quote_full_enabled (set_config refuses the other order). Three new settings. One behaviour live from the copy with no switch: on Uganda an archived uCRM service plan leaves the plan list and the price feed. The deploy and its rollback write no setting. BASELINE_COMMIT's comment: 5.18.107, live since 30 Nov 13:44:12 UTC; its --after-only PASSED on 30 Nov at 19:11:46 and 23:22:20 UTC, on 1 Dec at 05:15:32 and on 2 Dec at 06:20:28; K, Q and W.1 on; G3/V3j 'as 5.18.107's did'. R5 reads 'through 5.18.107'.
  - Why: The current text describes 5.18.107 as the release and 5.18.106 (22 Nov) as live.
  - Evidence: deploy-5.18.107.sh:772, :775, :778; partA.py:272-285; docs/07-change-control.md:17331, :17354, :17378, :17401
- OUT and every literal path move from /root/dnb-5.18.107 to /root/dnb-5.18.108: the cash sheet, the lk-key, the runbook and --after-only command lines, the backup, and the run's cash-sheet comment. The guard that leaves only the old state-file literal must allow just /root/dnb-5.18.107/state-5.18.107.env, the file A14 reads.
  - Why: This is the run's folder; partA's guard at :430-434 names 5.18.106.
  - Evidence: deploy-5.18.107.sh:29, :163, :526, :536, :670, :784, :3319; partA.py:288-300, :430-435
- The three lists' prose and counts, re-worded. Kept: 408 of 5.18.107's kept list, then 90 of its pinned files. Name among them: the event processor, NotificationService, the ladder, the switch tool, evo_webhook.php, the watchdog, QuoteTaxLine, migrations/092 and the nine lib classes. Drop 'cron/followup_run.php' and 'webhook.php' from the named held files. Changed: 8 of the kept list, 25 of the delta, 2 in neither. Pin: 46 files, the 11 added being three lib classes and 8 tests. Delta: '11 added, 35 changed — 46'. The test-count formula n_a − len(LIB_ADDED) − 1 must become n_a − len(LIB_ADDED).
  - Why: The formula subtracts 1 for 092, which 5.18.108 does not add: it would print 7 tests instead of 8. The prose names files 5.18.108 changes as kept.
  - Evidence: partA.py:302-327 (the '- 1' at :311 and :317); deploy-5.18.107.sh:875-889, :1310-1314, :1394-1396, :1571-1573
- QC-RB1, re-pointed to 5.18.108. The words are the 11 added basenames: FeeProducts, PaymentClaim, QuoteYes, QB_build, QG_prompt, QT_followup, QV_web, QY_yes, YB_boundary, mutants_QF, r108_revert. Each is named by no 771a3c1 file (git grep -F: 0 hits each) and none is part of another, so none needs qualifying. The control is tests/fixtures/r108_revert.php; at d21925f it holds 17 lines naming a word, to be re-read at the pin. The T1/T4 check looks for r108_revert. The ok text says 'its three lib classes and its tests', drops the MigrationRunner/092 note and names 771a3c1. The mustnot guards move to 5.18.107's words block and 'r107_revert.php, which names them'.
  - Why: The words, control, counts and prose are all 5.18.107's (40 words, r107_revert at 50). 5.18.108 also changes tests/fixtures/r107_revert.php itself, which is in its delta.
  - Evidence: partA.py:37-50, :455-543 (:497 'r107_revert' in t1); deploy-5.18.107.sh:15656-15668, :15669-15712; d21925f:tests/fixtures/r108_revert.php header (R108_BASE 771a3c1)
- The constants' release-naming comments. CIH_TOOL_VERSION: '5.18.97 through 5.18.108'. MOVELIST: 'kept by 5.18.100 through 5.18.108'. The repair key: '5.18.108 changes nothing of it' (its diff never names emergency_repair_key). V4: 'none is known in 5.18.98 through 5.18.107' (5.18.107's V4 found none, 30 Nov). A22: '5.18.108 changes none of their files; public.php is 5.18.107's (its tab and permission maps), kept by its sha256'.
  - Why: DF-2's sentence says 5.18.107 changes public.php. 5.18.108 changes none of A22's files: public.php, includes/routes.php, tabs/admin/efris.php, tabs/admin/starlink_suspensions.php, tabs/help/runbook.php.
  - Evidence: deploy-5.18.107.sh:792, :1719, :1722-1724, :1734, :1736; partA.py:546-562; docs/07-change-control.md:17303 (V4 ok)
- 'after a rollback the 40 that 5.18.107 adds are left on disk' becomes 11, for 5.18.108.
  - Why: This is the count of the release's added files.
  - Evidence: deploy-5.18.107.sh:13836; partA.py:450

**Retires.**
- QC_QUALIFY {mutants_K, mutants_W}, and the assert that each qualified word needs its qualifying
  - Why: None of 5.18.108's 11 words names a 771a3c1 file or is part of another word. DF-3's reason was 5.18.107's.
  - Evidence: partA.py:37, :459-472; git grep at 771a3c1: 0 hits for each of the 11 words
- QC_MIG_GLOB and the ok text's '092 is reached by the MigrationRunner glob and passed over once applied'
  - Why: 5.18.108 adds no migration.
  - Evidence: partA.py:50, :486-488; delta108.txt holds no migrations/ path
- QC_TEST_GLOBS' tests/test_catalogue_direct.php entry
  - Why: 5.18.108 adds nothing under tests/catalogue_direct/. Keeping it is harmless but says nothing.
  - Evidence: partA.py:46-49; delta108.txt
- MIG_ADDED and the nine-class LIB_ADDED; LEAVES' 5.18.107 list; N_ADDED_106_SRC and the 455/23/20 asserts
  - Why: These are 5.18.107's (or 5.18.106's) facts. 5.18.108's are three lib classes, no migration, and eight leaving files.
  - Evidence: partA.py:23-33, :65-67
- DF-2's public.php sentence ('5.18.107 changes public.php only in its tab and permission maps…')
  - Why: public.php is not in 5.18.108's delta. It is identical at 771a3c1 and d21925f.
  - Evidence: partA.py:556-562; deploy-5.18.107.sh:1722-1724

**Added.**
- An assert that no file under migrations/ is added or changed. 092 (and 089–091) joins the kept list, identical by sha256 at 771a3c1 and the pin.
  - Why: This is the first release since 5.18.104 with no migration in the delta, and partA's only migration assert presumes one.
- HELD additions, each verified to be in the new 498: cron/event_processor.php, lib/NotificationService.php (EP), evo_webhook.php and cron/wa_watchdog.php (LM), lib/SalesFollowupLadder.php, tools/sales_followup.php, lib/QuoteTaxLine.php, migrations/092_wa_no_ai.sql, public.php (A22), tabs/engage/wa_ai_setup.php (SNA_PAGE), includes/navigation.php (BK/OF), includes/api/api_whatsapp.php (N_IR), lib/EvolutionApiService.php (N_PR), AC-L1's other three (lib/QuoteAgentCopy.php, lib/QuotationService.php, lib/CustomerEmailDispatcher.php), and cron/followup_send.php once COPY_MARK leaves it.
  - Why: These are the files whose carried checks partB and others re-assert as 'unchanged by 5.18.108'. Holding them by sha256 makes that true by construction.
- NOT_IN_DELTA additions: public.php, includes/routes.php, tabs/admin/efris.php, tabs/admin/starlink_suspensions.php, tabs/help/runbook.php.
  - Why: The rewritten A22 comment claims 5.18.108 changes none of A22's files, so the claim must be asserted.
- NUM[11] = 'eleven'.
  - Why: The chain text prints 'two to eleven releases back'.
- Asserts that r108_revert.php names each of the 11 words on at least 11 lines, and that the three lib classes are required by no 771a3c1 file (the same git grep).
  - Why: These are the same proofs 5.18.107 gave for r107_revert and its nine classes.

**Open (answered by §QF.15.3).**
- COPY_MARK's new file: any runtime file in 5.18.108's changed list that exists at 771a3c1 qualifies. Candidates: webhook.php (5.18.101's mark), workers/AiReplyWorker.php, lib/ConnectionQuote.php. The design must name one, and the derivation must assert it is in the delta and not added.
- PREV11: keep growing the chain so that 5.18.97's STRAY_Q_FAILED stays in reach (the rule 5.18.106 and 5.18.107 followed), or decide the 30 Nov quarantine --check PASS lets it drop? Without a decision the derivation must add PREV11.
- The counts (35/11/46; 8/25/2; 498; 20+3) and the r108_revert control count (17) were read on d21925f, a branch of 11 wip commits. The cut squashes them into one commit on 771a3c1. The driver must re-read them there; a difference is refused, never adjusted.
- What should EXPECTED_PLUGIN_COMMIT's comment name as the switch checks for quote_fees_enabled and connection_quote_full_enabled (partNS's names), and does it name the archived-plan behaviour as the one change live from the copy?
- Does BASELINE_COMMIT's comment ('the rollback; every switch kept; writes nothing') need to say what a rollback to 771a3c1 means once the owner's uCRM plan operation has archived the old plans? 5.18.107 does not skip archived plans, so they would return to the assistant's list. Or is this partR/partH's alone?

## partB — the carried checks re-asserted from Git: migrations, master, the event processor's lists and signatures, the wa.no_ai_alert probe, QF_HOOKS, the text pins in changed files, T1/T4, Q-G1/Q-CA1

**What it did for 5.18.107.** B1: asserted MIG104_SUMS (089–091) by sha256 and md5 at bf29cbd and the pin, and in the kept list; MIG88/MIG87 in both commits. It rewrote A0's lists comment with 5.18.107's counts, and A0's ok line to say 'one migration added, 092' and to name what 5.18.107 keeps and changes. B2: asserted cron/master.php identical at 7835906, bf29cbd and the pin (b59e7ce5…), plus the lock, main and auto-pull tests, and added 5.18.107 to master's comments. B3: asserted both event-processor files are in the delta, the base line is bf29cbd's and the pin's line is that line plus wa.no_ai_alert. It split EP_PIN_LIST from a new EP_BASE_LIST and added EP_NOAI_PIN_UG/EP_NOAI_DONE. It gave EP_PHP an optional fourth argument and ep_run a third parameter, kept the nine existing calls byte for byte, added the no-AI probe to A6, R13 and RB, and fixed DF-4 (R6) and DF-5 (VN-CA3). B4: re-read QF_HOOKS at the pin. B5: the bank block, OF_NAV_SHA, R6's N_IR/N_SW/N_PR and the TN text at both commits. B6: T1/T4 files outside the delta; the MEASURED values (UG_PIN_SIGNATURE, EP_NOAI_*, T1 548, T4 20); the comments. B7: the stale Q-G1/Q-CA1 clause corrected, and Q-CA1 decoding assets/shop/catalogue.json.

**Carried unchanged.**
- MIG104_SUMS (089–091), MIG88 and MIG87, each the reviewed file in both commits (sha256 and md5). 5.18.108 changes no migration.
- B2: cron/master.php is b59e7ce5… at bf29cbd, 771a3c1 and d21925f. The lock test, main.php (7be2a3ad…) and the auto-pull test are unchanged at d21925f.
- UG_SIGNATURE, SS_SIGNATURE and UG_PIN_SIGNATURE keep their values. cron/event_processor.php and lib/NotificationService.php are identical at 771a3c1 and d21925f, and so is every file they require (EventBus, the Splynx services, StaffJobsGate, ContactOptOut, CustomerContact, currency, QuoteOrganization, LifecycleService, NotifyGate, PluginLog, WaSendBudget), none of which is in the delta.
- EP_PIN_LIST's value (the pin's line, wa.no_ai_alert on Uganda's side), R6's grep of it (DF-4) and VN_EP_LINE (DF-5): unchanged at d21925f.
- The EP_PHP fourth argument, ep_run's third parameter, the nine existing ep_run calls and the probe lines are already in the source. Assert them as text (EP_DEFAULT once, nine calls on five lines, A6/R13/RB probe lines); do not re-edit.
- B2_SIGNATURE and P90_SIGNATURE: their probes load ChannelRegistry, EvolutionApiService, AutomationPolicy, LeadVisibility, OwnedNumberHold and SalesNumbersAdmin, none of which is in 5.18.108's delta.
- QF_HOOKS' value: all ten entries read the same at 771a3c1 and d21925f (NotificationService recordNotify 3/1/1/1, AlertService recordAlert 1 and 1 in sendTo, StarlinkMailWorker 1/1, evo_webhook 2/1). B4's re-read at the pin is carried.
- B5: the bank menu block, OF_NAV_SHA, N_IR, N_PR and the TN text. Their files (includes/navigation.php, includes/api/api_whatsapp.php, lib/EvolutionApiService.php, lib/SalesNumbersAdmin.php, tabs/engage/wa_ai_setup.php) are unchanged. N_SW = 3 at d21925f although tools/set_config.php changes (it adds the two QF switches and three settings, not the three counted).
- B6: T1's test and every file T1 reads (CashbookService, ConfigVault, TenantProfile, SqliteStore) are unchanged, and StoreInterface is outside the kept list. T1 read 548 on the 5.18.108 build (a release-suite log), still to be measured on the release commit.
- B7: Q-CA1's decode of assets/shop/catalogue.json. It matters more now, because 5.18.108 changes the catalogue.

**Must change.**
- A6's live no-AI expectation, `[ "$NA_LIVE_UG|$NA_LIVE_SS" = "$EP_NOAI_DONE|$EP_NOAI_DONE" ]`, must become `$EP_NOAI_PIN_UG|$EP_NOAI_DONE`. The ok line's '(the live code acks it as unknown)' changes with it.
  - Why: The live code is now 771a3c1, whose processor leaves wa.no_ai_alert pending on Uganda (EP_NOAI_PIN_UG, measured on 771a3c1 on 27 Nov). As written, A6 stops every 5.18.108 deploy with 'live-no-ai-alert-not-measured'.
  - Evidence: deploy-5.18.107.sh:13150, :13155; partB.py:321, :326-328; partB.py:57-58 (EP_NOAI_PIN_UG measured on 771a3c1 as Uganda)
- RB's event-processor list. `grep -qxF -- "$EP_BASE_LIST"` reads bf29cbd's line, without wa.no_ai_alert. It must read 771a3c1's line, which is EP_PIN_LIST's value.
  - Why: After a rollback to 771a3c1 the installed line carries wa.no_ai_alert, so as written every 5.18.108 rollback records RB_REF 'batch1:event-processor'.
  - Evidence: deploy-5.18.107.sh:1534, :15457; partB.py:243, :340, :357
- RB's no-AI probe, `[ "$NA_RB_UG|$NA_RB_SS" = "$EP_NOAI_DONE|$EP_NOAI_DONE" ]`, together with its ok and bad texts and the comment 'settles a queued wa.no_ai_alert done as unknown on both profiles … what a rollback does to one that was waiting'.
  - Why: After a rollback to 771a3c1, Uganda leaves the alert pending (EP_NOAI_PIN_UG), so RB would fail. The comment describes a rollback to bf29cbd.
  - Evidence: deploy-5.18.107.sh:15535-15541; partB.py:330-337, :346
- B3's asserts. EP_FILES must be outside the delta and in the kept list (it was 'in changed'). EP_LINE_BASE becomes 771a3c1's line, with wa.no_ai_alert. The pin's line must equal the base's line (no longer 'base + wa.no_ai_alert').
  - Why: 5.18.108 does not change cron/event_processor.php or lib/NotificationService.php, so :215-217 and :224 would raise.
  - Evidence: partB.py:30, :38, :215-224; cron/event_processor.php and lib/NotificationService.php identical at 771a3c1 and d21925f
- The event-processor comment block, which says 5.18.107 changes both files and that the live code and the rollback are bf29cbd's processor. Rewrite it: 5.18.108 keeps both byte for byte, and the live code, the pin and the rollback are all 771a3c1's processor and read the same five-event signatures and the same no-AI probe values.
  - Why: The block states 5.18.107's facts as current.
  - Evidence: deploy-5.18.107.sh:1521-1526, :1535-1537; partB.py:251-257
- R6's two 5.18.89 hand-over greps fail at the pin and must read the pin's lines from Git. The 771a3c1 lines stay for RB at :15449, as EP_PIN_LIST and EP_BASE_LIST were split. First, lib/Handover.php: the pin's call adds $alertKey, so `            $sent = $alerts->handover($convId, $phone, $channel, $reason, $owner);` counts 1 at 771a3c1 and 0 at d21925f. Second, lib/AlertService.php: the signature adds `string $key = ''`, so `public function handover(int $convId, string $phone, string $channel, string $reason, ?LineOwner $owner = null): array` also counts 1 then 0.
  - Why: As written, R6 fails after every 5.18.108 deploy and --after-only ('ai-worker:no-owner-handover', 'alerts:no-handover'). This is the same class as DF-4, a text pin in a file the release changes.
  - Evidence: deploy-5.18.107.sh:14806-14807 (R6), :15449 (RB, 771a3c1's line, still right); git diff 771a3c1 d21925f -- lib/Handover.php (line 47) and lib/AlertService.php (line 96)
- AC_L1_SUMS' webhook.php entry must be the pin's sha256, read from Git: f2b6bd2bc728… at d21925f, against the pinned 2202391d061e…, which is 771a3c1's. All four AC_L1 files must be asserted from Git, and the comment '(the delta 5.18.103 → the pin)' re-worded.
  - Why: AC-L1 compares the pin's files from Git with these sums before the copy. As written it stops every 5.18.108 deploy with 'NO-GO (AC-L1) … Git does not hold it as reviewed'. 5.18.107's derivation never asserted AC_L1_SUMS (no match anywhere in wip/derive-5.18.107/); it held only because webhook.php was kept.
  - Evidence: deploy-5.18.107.sh:11206-11207, :11228-11241; sha256 of webhook.php: bf29cbd and 771a3c1 2202391d061e…, d21925f f2b6bd2bc728…; the other three (QuoteAgentCopy, QuotationService, CustomerEmailDispatcher) equal at all three
- KEPT_NAMED and CHANGED_NAMED, and A0's ok line built on them. KEPT_NAMED drops lib/PublicPriceFeed.php and webhook.php, both changed by 5.18.108. CHANGED_NAMED becomes 5.18.108's (e.g. webhook.php, lib/PublicPriceFeed.php, lib/AlertService.php, lib/Handover.php, cron/followup_run.php, lib/FollowUpPolicy.php, lib/ConnectionQuote.php, lib/QuoteInPlay.php, lib/BrainContext.php, lib/DishNetAiBrain.php, workers/AiReplyWorker.php, tools/set_config.php, assets/shop/catalogue.json). In A0's ok line, 'QuoteOrganization, TenantProfile and PublicPriceFeed among them', 'masked log lines that $EXPECTED_VERSION keeps (webhook.php, …)' and 'the event processor, NotificationService, the switch tool and its ladder, evo_webhook.php, the watchdog and QuoteTaxLine, which $EXPECTED_VERSION changes' are all false for 5.18.108.
  - Why: The loops at :173-178 would raise, and the ok line would mis-state what is kept.
  - Evidence: partB.py:33-37, :173-178, :182-184; deploy-5.18.107.sh:12275; delta108.txt
- A0's migration clause. 'one migration added, ${MIG107_LAST} (… added and never modified …)' becomes 'no migration: 5.18.107's 092 and 5.18.104's 089–091 the reviewed files at the pin as at $BASELINE_COMMIT (MIG107_SUMS, MIG104_SUMS)'. A0's 092 block must be rewritten to match: `[ "$N_MIG" = "$MIG107_N" ]` and the '(not-added)' check stop A0 when the delta holds no migration, and the 'migrations' echo says '092 added'. That block is partMG's in 107, so coordinate.
  - Why: With N_MIG = 0 and MIG107_N = 1, A0 stops every 5.18.108 deploy.
  - Evidence: deploy-5.18.107.sh:12181-12201, :12212, :12275; partB.py:179-181; partMG.py:2, :262-290
- A0's lists comment: its 46 files, the 11 it adds, the 498 files of 5.18.107, the 35 it changes, and '5.18.107's release commit (771a3c1)'.
  - Why: The counts and the named release are 5.18.107's.
  - Evidence: deploy-5.18.107.sh:12221-12226; partB.py:164-172
- B2: `one(base105, base, pin)` becomes (bf29cbd, 771a3c1, pin), and master's three comments add 5.18.108 ('5.18.105, 5.18.106, 5.18.107 and 5.18.108 keep 5.18.104's byte for byte').
  - Why: The release chain moves on one.
  - Evidence: partB.py:188-212; deploy-5.18.107.sh:1641, :13288-13289
- B7's SNA_PAGE assert, 'sna[1] not in changed → raise', must become 'SNA_PAGE is kept'. Re-word the Q-G1 and Q-CA1 texts: drop PublicPriceFeed from 'the quoting files $EXPECTED_VERSION keeps'; 'nine lib classes, migrations/092 and its tests' becomes 'three lib classes and its tests'; 'the quoting files 5.18.107 keeps' becomes 5.18.108's; and SNA's page may be named again among the kept.
  - Why: tabs/engage/wa_ai_setup.php is unchanged by 5.18.108 and lib/PublicPriceFeed.php is changed, so :468 raises and both ok lines would be false.
  - Evidence: partB.py:464-472, :478-493; deploy-5.18.107.sh:12495, :14430-14440, :14463
- B6: `len(tabs) != 5 or len(libs_added) != 9` becomes 0 and 3. T4's comment ('5.18.107 changes 5 tab pages and adds 9 lib classes') becomes 'no tab page, three lib classes'. T1's comment ('5.18.107 changes neither … so 092 now applies on them too') becomes 5.18.108's ('092 applies on them as since 5.18.107'). The tests-not-run-on-the-server comment becomes 'kept by 5.18.97 through 5.18.108' and gains 5.18.108's tests (tests/quote_followup/QB_build, QG_prompt, QT_followup, QV_web, QY_yes, YB_boundary, mutants_QF.php, tests/fixtures/r108_revert.php).
  - Why: These are 5.18.107's facts and would raise or mis-state.
  - Evidence: partB.py:418-423, :438-458; deploy-5.18.107.sh:1576-1606
- MEASURED's values and provenance must be 5.18.108's. UG_PIN_SIGNATURE, EP_NOAI_PIN_UG, EP_NOAI_DONE, T1_SIGNATURE and T4_SIGNATURE are each measured on the 5.18.108 release commit (or the design states an identity rule). The 107 strings say 'run on 771a3c1, 27 Nov'.
  - Why: The driver writes the committed script only when every value reads 'measured' on the release commit.
  - Evidence: partB.py:53-64; derive107.py:156-160
- partB's final mustnot list and its must counts (EP_PIN_LIST ×6, "$EP_BASE_LIST" ×1) are re-pointed to 5.18.107-only wordings and to the EP_BASE_LIST decision.
  - Why: The guards name 5.18.106 phrases already gone. The counts change if RB reads EP_PIN_LIST.
  - Evidence: partB.py:356-357, :495-498

**Retires.**
- The bf29cbd-vs-pin split of the event-processor list as two different values (EP_BASE_LIST without wa.no_ai_alert)
  - Why: 771a3c1 and the 5.18.108 pin carry the same line. Either retire EP_BASE_LIST, so RB greps EP_PIN_LIST as in 5.18.106, or keep it equal to EP_PIN_LIST.
  - Evidence: deploy-5.18.107.sh:1533-1534; identical cron/event_processor.php at 771a3c1 and d21925f
- The 'live acks the alert as unknown / a rollback settles a waiting alert done as unknown' semantics in A6's and RB's texts
  - Why: They were true only of bf29cbd as live and as rollback target.
  - Evidence: deploy-5.18.107.sh:13131-13132, :13155, :15535-15541
- 5.18.107's spent edits: EP_PHP's fourth argument, ep_run's third parameter, the A6/R13/RB probe insertions, DF-4, DF-5, the Q-G1 stale-clause fix and the Q-CA1 catalogue-decode insertion
  - Why: They are in the source now. Their anchors are 5.18.106's text and would not match. Assert them as text only.
  - Evidence: partB.py:272-353, :472-493; deploy-5.18.107.sh:2099-2143, :14789, :14460-14461
- The assert 'B3: EP_FILES are files 5.18.107 changes' and the pin-line equals 'base + wa.no_ai_alert'
  - Why: These were 5.18.107's change and do not hold for 5.18.108.
  - Evidence: partB.py:215-224

**Added.**
- B1: 092 joins the carried migrations. Assert MIG107_SUMS (sha256 eb90f11e…, md5 c51beb50…) identical at 771a3c1 and the pin and in the kept list, with MIG107_N/MIG107_LAST as Git gives them.
  - Why: 092 is applied live (30 Nov, ledger 88 rows) and must be the reviewed file at the pin, as 089–091 are.
- B5, a sweep: every `grep -F/-xF/-cF … "$DEST/<f>"` whose <f> is in 5.18.108's delta, asserted at its commit — after-copy checks (R6 and the rest) at the pin, RB at 771a3c1. Measured on d21925f: of 46 such greps on 5.18.108's files, 44 read the same at 771a3c1 and d21925f, and 2 (R6 :14806 and :14807) fail.
  - Why: 5.18.107's B5 listed named pins. 5.18.108 changes webhook.php, AiReplyWorker, BrainContext, DishNetAiBrain, set_config, followup_run, AlertService and Handover, which R6 reads as text.
- B5: QS's sign-off counts, read at the pin. webhook.php is now in the delta. Measured new=1 old=0 phrase=1 gate=1 at 771a3c1 and d21925f, so QS_TEXT_PIN holds. The QS comments ('5.18.106 and 5.18.107 not at all') need a 5.18.108 clause (whQuoteFees and the YES/payment hand-overs, never these lines); that wording was partT's in 107.
  - Why: The A0 ok line still says 'webhook.php's sign-off line still 5.18.101's (the QS checks)', which now rests on QS alone, not on a kept sha256.
- B4: QF_HOOKS' rationale. lib/AlertService.php, in 5.18.108's delta for the keyed hand-over, is the hook file that changes. recordAlert is read as 1, and 1 in sendTo, at the pin.
  - Why: In 5.18.107 the changing hook file was NotificationService.
- B7, optional: Q-CA1's catalogue check compares items, fee items and kits-with-fees with the pin's values read off Git by the derivation. At d21925f these are 24, 2 and 2, against 22, 0 and 0 at 771a3c1.
  - Why: The current check prints 'array:3' for both trees: it shows the file decodes, not that 5.18.108's two fee items are installed.

**Open (answered by §QF.15.3).**
- EP_BASE_LIST: retire it (RB greps EP_PIN_LIST, as in 5.18.106) or keep it with EP_PIN_LIST's value?
- Keep the wa.no_ai_alert probe in A6, R13 and RB as a regression check (live = pin = rollback: Uganda pending/0, South Sudan done/0+unknown), or retire it now that the processor is unchanged?
- Must UG_PIN_SIGNATURE and EP_NOAI_* be re-measured on the 5.18.108 release commit, or may the derivation assert them by identity (the processor, NotificationService and every file they require byte for byte at 771a3c1)? The 107 provenance also says PHP 8.3 CLI, while production runs 8.1.34 (docs/07-change-control.md:17299).
- Ownership: A0's 092 block (partMG's in 107), AC_L1_SUMS (asserted by no part in 107), QS's comments (partT), the LM same-file rule now that webhook.php (one of LM_HUNKS' 21 files) is in the delta while evo_webhook.php and cron/wa_watchdog.php rejoin the kept list (partL), and PERSONA's DF-1 facts (partT). 5.18.108 changes lib/BrainContext.php and lib/DishNetAiBrain.php again. Which part re-asserts each?
- Should R6's re-pointed hand-over checks also pin that 5.18.89's routing is intact in the pin's AlertService no-key path? The `$raw  = $this->config['wa_handover_copy_central'] ?? null;` line counts 1 at both commits, and the keyed branch repeats the routing with its own copy (`$rawK`).

## derive107.py — the driver's identity sections (pin refusals, source identity) and the report wrapper

**What it did for 5.18.107.** It refused any pin that was not a full 40-hex hash, one non-merge commit on bf29cbd, with manifest 5.18.107 over a 5.18.106 parent, a 7-character short form, and no path outside the plugin. It took the source as deploy-5.18.106.sh exactly as committed in 745e668 (sha256 3189cee2…). It asserted that scripts/sales-followup-report.sh is the committed one, pinned to 7835906, with its seven inputs identical at the pin and at 7835906, and that scripts/sales-followup.sh is the committed one. It ran bash -n on all three. It wrote the script only when every MEASURED value read 'measured'.

**Carried unchanged.**
- REPORT_PIN 7835906a0e4af49557f7c0eb994cb9129637ca00 and the seven inputs (tools/sales_followup_report.php, lib/QuoteSendEvidence.php, lib/PhoneNumber.php, lib/TenantProfile.php, lib/PluginConfig.php, lib/ConfigVault.php, lib/ContactOptOut.php): all identical at 771a3c1 and d21925f. The report's other requires (UtcClock, HumanTakeover, WaSendBudget) are not in 5.18.108's delta either.
- scripts/sales-followup-report.sh and scripts/sales-followup.sh are unchanged since abf0a25 (git log abf0a25..HEAD on both: empty). Both stay as committed.
- The enquiry report's two pinned files (lib/PluginConfig.php, lib/ConfigVault.php) are outside 5.18.108's delta. lib/FollowUpService.php is unchanged, so the summary's 'unchanged by $EXPECTED_VERSION' stays true.
- The pin-refusal shape (full hash, one non-merge commit, manifest versions, the 7-character short form, plugin-only paths), the DERIVE_PARTS development mode, bash -n, and the MEASURED gate.

**Must change.**
- BASE_FULL becomes 771a3c12fd92cf195ed51b480becd8e21b9939ed. SRC_COMMIT becomes abf0a25 and SRC_SHA256 8b67f9030f679b06 (scripts/deploy-5.18.107.sh as committed, 16,306 lines). The source path is scripts/deploy-5.18.107.sh and the committed output scripts/deploy-5.18.108.sh. The pin's manifest must say 5.18.108 and its parent's 5.18.107. The refusal texts name 771a3c1. keepcheck108 and d108lib are imported.
  - Why: Every identity constant names the previous release.
  - Evidence: derive107.py:41-44, :65-82, :86-96, :128; git show abf0a25:scripts/deploy-5.18.107.sh | sha256sum = 8b67f9030f679b0649e1c382c589a392b403ebde1c6172866d8721c3c75eb3b3

**Retires.**
- 745e668 / 3189cee22818fb3a and the 'one commit on bf29cbd' refusal
  - Why: These identify 5.18.106's script and 5.18.107's base.
  - Evidence: derive107.py:41-43, :72

**Added.**
- In the report-wrapper block, an assert that 5.18.108's changed follow-up files (cron/followup_run.php, lib/FollowUpPolicy.php) and its other changed runtime files are not among the report's seven inputs or its requires (UtcClock, HumanTakeover, WaSendBudget). Also assert that the five files the wrapper compares installed (PhoneNumber, TenantProfile, PluginConfig, ConfigVault, ContactOptOut) are outside the delta.
  - Why: 5.18.108 is the first release since 5.18.106 to change follow-up code (FollowUpPolicy's threadText scan). The pinned wrapper stays valid only while none of its inputs moves.

**Open (answered by §QF.15.3).**
- The release branch still holds 11 wip commits on 771a3c1; §QF.14 squashes them into one at the cut. The driver's one-commit refusal will hold only on the squashed commit, and its 7-character short form (A0's rule) is known only then.
- QF-CK1..3 (scripts/lib/ai_check.php) and N-QF13 (scripts/part-e-readings.sh) are root files on the development branch. Should the 5.18.108 driver state as A7 does (verified: no root file in 771a3c1..d21925f) that the release commit carries none?

## partMG

**What it did for 5.18.107.** Migration 092 (wa_no_ai), 5.18.107's one migration, per docs/76 §T.3 items 1–9. It did nine things. (1) A0 accepted exactly 092 added: sha256 eb90f11e…, md5 c51beb50…, 7 statements as the runner splits it, its self-check over five objects, and its _schema_checks CREATE identical to 089's with its INSERT next. It defined MIG107_SUMS/_N/_LAST/_LAST_MD5/_STMTS/_SC/_OBJECTS/_LAST_PATH/_SHA and NA_SENTINEL_1/_2 (deploy-5.18.107.sh:842-861, 12182-12203, 12212). (2) It added four QF_PHP modes: mgledger, mg, na and neg092. (3) MG-G1 ran on QF-G1's copy (8530-8542): absent meant a first deploy; present whole meant a redeploy; anything else was NO-GO. (4) QF-G2's trial was extended to 092: applied ok with 7 statements where absent, none where present, and 092 whole afterwards. NA-G1 ran on the trial copy (8601-8619). (5) neg092 ran on a fourth copy with the reset=0/1 pairing rule (8627-8637). (6) mg_after ran after the copy (8412-8508): MG-CA1 waited up to 60 s on the live ledger, then read a fresh copy, with an applied_at note dated against QF_COPY_UNIX. NA-CA1 read the list through the installed code. MG-CA2 read migration.log (OK, PARTIAL, the checksum WARNING, the trim marker, MG_CA2_SEEN). MG_SAY set the FAILED summary's lead. (7) It wrote the state lines MG_G1 and QF_COPY_UNIX at DEPLOY (13875-13877). (8) R7 and RB used db_mig107, with applied, same or either (12052-12079, 14885, 14888, 15773). (9) LK-CA2 and LK-RB1 accepted the _schema_checks rows exactly, or before plus 092's 5/5 row where MG-G1 (or the rollback's stage-A ledger) read 092 absent, through lk_mg_g1 (7614-7640). wa_no_ai joined the tables whose rows never fall (7248-7250). The 30 Nov record: MG-G1 read absent; QF-G2 applied 092 on a copy with 7 statements and its negative control (docs/07:17276-17277). 092 applied at the first boot, 13:44:13 UTC; the ledger went from 87 to 88 rows; MG-CA1, R7, LK-CA2, MG-CA2 and NA-CA1 held (docs/07:17294-17299). The later --after-only found 092's OK line halved away, a note (docs/07:17339-17340).

**Carried unchanged.**
- MIG107_SUMS, MIG107_LAST, MIG107_LAST_MD5, MIG107_SC and MIG107_OBJECTS (deploy-5.18.107.sh:849-858) carry unchanged, names included. They now describe what the live book must already carry, as MIG104_* kept their names through 5.18.105–5.18.107 (:829-841).
- NA_SENTINEL_1 and NA_SENTINEL_2 (:861), for NA-G1 and NA-CA1.
- QF_PHP mode 'mg' (:6684-6711), byte for byte: the ledger row, the checksum, the _schema_checks row, and the five objects compared with what the pin's 092 makes on :memory:. lib/MigrationRunner.php and migrations/ are unchanged in delta108.txt.
- QF_PHP mode 'na' (:6712-6754), byte for byte. That includes its /tmp path refusal (keepcheck107.py NA_REFUSAL) and the §T.16 S-1 fix, PRAGMA legacy_alter_table (:6744). lib/NoAiList.php and lib/StaffJobsGate.php are not in the 5.18.108 delta, and the 5.18.108 worker still reads the list through NoAiList::listedId (b108 workers/AiReplyWorker.php:2041-2118).
- QF_PHP mode 'neg092' (:6755-6790) with its per-entry PARTIAL match (§T.16 S-2, :6784), if neg092 is carried (open question). The precedent: Part V's 'neg' control was carried through the no-migration releases 5.18.105–5.18.107 (:8621-8626).
- The trial mode's EXTRA argument and its extra= field (:6609, :6634-6646), and its call: qf_php trial "$sub/code" "$sub" "$MIG107_LAST" (:8573).
- QF-G2's '092 whole on the trial copy' reading QF_G2_MG and its pattern (:8611-8612).
- NA-G1 on QF-G2's trial copy through the pin's NoAiList, with its pattern (:8613-8619). It proves the list reads the way the 5.18.108 worker reads it, with a positive and a negative control.
- NA-CA1 after the copy through the installed code, and its FAIL texts by probe 1's answer (:8449-8462), on the copy made by icode_build icode-mg (:14467).
- wa_no_ai stays among the lkrows tables that never fall (:7248-7250). Its trigger refuses a DELETE, and the live list may now hold staff rows.
- The derivation-time Python carries: the split_statements port, 7 statements, the self-check INSERT over the five objects, and the PHP modes naming them (partMG.py:216-235). The check that MigrationRunner is the same at base and pin stays, with the base re-pointed to 771a3c1.
- K6's copy-only rules (keepcheck107.py:931, 960-966, 1199-1206) carry unchanged while na and neg092 are carried.

**Must change.**
- A0's migration rule goes back to 'the pin adds none': [ "$N_MIG" = "0" ] || stop. 092 becomes a carried file, checked like MIG104_SUMS: sha256 and md5 at the pin, read by the same loop or a twin of it. Drop the (not-added) rule, the count:1 rule and the-pin-carries-N rule.
  - Why: 5.18.108 has no migration: delta108.txt has no migrations/ path. Carried as it is, A0 would stop every 5.18.108 deploy with '092(not-added) … the-pin-carries-0-migration-files'. The derivation itself would refuse to run (partMG.py raises unless migs == [092] and 092 is added).
  - Evidence: deploy-5.18.107.sh:12187-12203; partMG.py:213-215. The precedent form is 5.18.106's anchor at partMG.py:276-279 and root docs/74 §H.4.6: 'A0: the pin adds none … MIG104_* remain, describing what the live book must already carry'. The no-migration and 092 facts are in the task's delta108 notes.
- Reword A0's migrations line and A0's ok line. Today they read '$MIG107_LAST added (… applied at the first boot)' and 'and one migration added, ${MIG107_LAST} (… added and never modified …)'. They should read: none added since $BASELINE_VERSION; 089–091 (5.18.104's) and 092 (5.18.107's), which the live book carries, are the reviewed files at the pin as at $BASELINE_COMMIT (MIG104_SUMS, MIG107_SUMS).
  - Why: Both lines are false for 5.18.108.
  - Evidence: deploy-5.18.107.sh:12212 (partMG.py:298-300) and :12275 (partB.py:180).
- Reword the MIG107 constants' comment. Today it reads 'added, never modified … It must apply at the first boot after the copy … MG-G1 reads it before anything changes, QF-G2 tries it on a copy, MG-CA1, MG-CA2 and NA-CA1 read it after'. It should say that 092 has been applied since 30 Nov 13:44:13 UTC and is what the live book must carry, and name the readings that stay.
  - Why: The first-apply narrative no longer holds.
  - Evidence: deploy-5.18.107.sh:842-848; docs/07-change-control.md:17294-17297.
- MG-G1 accepts only 'present whole' (mig092=1, cks c51beb50…, sc=5/5, objects=5/5, objsql=same, table=1). 'mig092=0' becomes NO-GO with nothing changed. The present-branch ok text 'a redeploy after a rollback' becomes 'applied by 5.18.107's deploy (30 Nov)'.
  - Why: 5.18.107 is live, and its runner applied 092 at its first boot. Its SqliteStore::create applies an unrecorded 092 on any later boot, so a ledger without 092 under a live 5.18.107 is not a state a 5.18.108 deploy should accept as 'a first deploy'. The precedent: when 5.18.105 dropped the first-deploy path, QF-G1 accepted only 089–091 applied, and partZ banned the old path. QF-G1 also refuses an 088-last book with 'open the plugin once, then run this again'.
  - Evidence: deploy-5.18.107.sh:8536-8541 (absent accepted as 'a first deploy: 092 applies at the first boot after the copy'); :8525-8526 (QF-G1's 088 refusal); root docs/74 §H.4.6; partZ.py:60-70 ('QF_G1" = "first"' class of bans); docs/07-change-control.md:17294-17297.
- QF-G2's 092 verdict collapses to one accepted pair: "present|$MIG107_LAST:none:none:-". The trial must apply no 092 and log none. Reword QF-G2's ok and stop lines, removing the MG_G1 conditional and saying '092 already in the ledger since 5.18.107's deploy'.
  - Why: The absent branch ('absent|092:ok:OK:7') can never be right under 5.18.108.
  - Evidence: deploy-5.18.107.sh:8601-8610, 8638, 8646.
- neg092's pairing collapses to 'present|reset=1 status=partial partial=1 check=1 row=0', if neg092 is carried.
  - Why: On a live 5.18.107 book 092 is always present, so reset=0 can only be a fault.
  - Evidence: deploy-5.18.107.sh:8627-8637.
- mg_after shrinks. MG-CA1 becomes one fresh-copy 'mg' reading through the installed code, with the same accepted pattern. Gone: the 60-s mgledger wait, MG_WAIT, the applied_at note dated against QF_COPY_UNIX, and every 'no boot has applied it since the copy' text. NA-CA1 stays as it is. The function and its call before R7 can stay.
  - Why: Under 5.18.108 no boot applies 092. The wait's FAIL texts and the dated note describe a first apply that cannot happen. The precedent: QF-CA1 reads 089–091 'still applied' on a fresh copy with no wait.
  - Evidence: deploy-5.18.107.sh:8412-8448 (the wait loop at :8420-8424, the dated note at :8444-8448); :8700-8707 (QF-CA1); :14466-14467.
- R7 and RB go back to 'same' in every mode, as in 5.18.106's db_judge. Remove db_mig107, the sixth argument and the applied/either wiring. The FAIL text becomes '$EXPECTED_VERSION adds no migration, and this run applies none'. The rollback text becomes 'a rollback applies no migration and removes none ($BASELINE_VERSION's 089–092 stay, as they are)'. The ok text becomes 'adds no migration'.
  - Why: 5.18.108 adds no migration. Its rollback goes to 771a3c1, whose runner passes over the applied 092. db_mig107's 'applied' needs a ledger ending at 091 before, which can no longer be right, so keeping it would only widen what R7 and RB accept.
  - Evidence: deploy-5.18.107.sh:12052-12079, 14885, 14888, 15773. The 5.18.106 form is at scripts/deploy-5.18.106.sh:12065-12079, 14849-14852 and 15694. TD9 is in docs/76:3349.
- LK-CA2 and LK-RB1 go back to exact equality of the _schema_checks rows (5.18.106's form; 092's 5/5 row is in both readings). Remove lk_mg_g1. In keepcheck, replace K4b with a check that exact equality is the only acceptance, plus a weakened copy that re-adds a one-row branch and must be refused.
  - Why: Neither path writes a new self-check row: 5.18.108's first boot runs no migration, and a rollback to 5.18.107 runs none either. The one-row acceptance and lk_mg_g1's DBS_A rule exist only for 092's first apply.
  - Evidence: deploy-5.18.107.sh:7614-7640; keepcheck107.py:753-793 and 1118-1127 (K4b and its weakened copies). The lkrows mode reads every _schema_checks row (:7255-7260).
- Re-point the derivation's Python asserts. Today partMG.py raises unless the delta's migrations are exactly [092] and 092 is added. For 5.18.108 it should assert: no migrations/ path in the delta; 092's sha256 and md5 the same at 771a3c1 and the pin (eb90f11e…, c51beb50…); MigrationRunner the same at 771a3c1 and the pin. The runner needles shrink to what the carried modes parse: the OK and PARTIAL line formats, INSERT OR IGNORE, the glob and splitStatements. The WARNING and trim-marker needles go with MG-CA2.
  - Why: The current asserts cannot pass on a 5.18.108 pin.
  - Evidence: partMG.py:211-247.
- OF-M2's wording, from the 30 Nov record's defects for the next script. 'migration.log holds ${v:-no readable} line for 091' prints 'holds none line' when the log has no line. Reword it, for example 'holds no line for 091'. Its '$EXPECTED_VERSION adds none' is true again for 5.18.108, so keep it, but the migration-wording sweep now owns it.
  - Why: The record lists 'OF-M2 reads "holds none line" and "5.18.107 adds none"' as missed in §T.3 item 8's rewording, which is partMG's job.
  - Evidence: docs/07-change-control.md:17322; deploy-5.18.107.sh:10517.
- Revert the 'adds only 092' texts to 'adds no migration' in the same §T.3-item-8 family: VN-M1 ('so no boot applies 090'), OF-M1 ('so no boot applies 091') and QF-CA1's FAIL ('adds only 092 and removes none').
  - Why: Each would be false under 5.18.108. They are partT's anchors, but they are this part's rewording.
  - Evidence: deploy-5.18.107.sh:9807, 10510, 8707; partT.py:269-272.
- Re-point partZ's lists. 'adds no migration' must leave T8_GONE, because R7's text needs it again. Ban instead: db_mig107, lk_mg_g1, mgledger, MG_CA2_SEEN, MG_WAIT, 'adds only 092' and 'adds exactly one migration'. MG-CA2 moves from NEW_CODES to the retired codes.
  - Why: Carried as they are, partZ would refuse the correct 5.18.108 R7 text and would demand MG-CA2 be printed.
  - Evidence: partZ.py:60-70.

**Retires.**
- MIG107_N, MIG107_STMTS, MIG107_LAST_PATH and MIG107_SHA, and A0's added-migration machinery: MIG107_BAD, MIG107_SEEN, the (not-added) and count rules, and MIG107_SCB/_SC2/_NX, which check that 092's _schema_checks statement equals 089's and that its INSERT follows.
  - Why: They prove properties that matter only to a first apply. 092 is now pinned by sha256 and md5 and recorded whole, 5/5. The 089-statement property was reviewed against these same bytes. MIG107_STMTS is read only by QF-G2's absent branch, and MIG107_SHA only by MG-CA2's note.
  - Evidence: deploy-5.18.107.sh:853, 855, 857, 12187-12202, 8608, 8646, 8425; docs/76 §T.3 item 1 (docs/76:2730-2734).
- MG-G1's 'absent' branch, and MG_G1 as a two-valued verdict. QF-G2's absent pair. neg092's reset=0 pair.
  - Why: Under a live 5.18.107 these first-deploy paths can only describe a fault.
  - Evidence: deploy-5.18.107.sh:8536-8538, 8608, 8635.
- QF_PHP mode 'mgledger' and MG-CA1's 13-reading bounded wait. Also drop mgledger from QF_PHP's header list of live readers and from the vault putenv line.
  - Why: The wait exists only for 092's first boot (§T.3 item 6).
  - Evidence: deploy-5.18.107.sh:6678-6683, 8420-8424, 6316, 6338.
- MG-CA2 entirely: the migration.log OK/PARTIAL judgement, the checksum-WARNING straddle note, the trim-marker stamp rule, MG_CA2_SEEN in the state file, and its --after-only branches.
  - Why: No 5.18.108 boot writes an OK or PARTIAL line for 092, because the runner logs nothing for a recorded file. 092's OK line has been halved away since 30 Nov. TD11's whole rationale is a first deploy.
  - Evidence: deploy-5.18.107.sh:8464-8498 (MG_CA2_SEEN written at :8471); docs/07-change-control.md:17339-17340; docs/76 §T.10 TD11 (docs/76:3351).
- The DEPLOY step's state lines printf 'MG_G1=%s\nQF_COPY_UNIX=%s\n'.
  - Why: After this release, --after-only keys nothing on MG-G1: MG-CA2 and lk_mg_g1 retire. QF_COPY_UNIX in the state file served only MG-CA1's dated note. See the open question on VN-CA4.
  - Evidence: deploy-5.18.107.sh:13875-13877, 8416-8417.
- Most of MG_SAY's ranking (unk, mg, dat, ctl, log) and the 092-specific FAILED-summary lead. MG_WAIT, MG_CA2_R and probably MG_CA1_R go from the variable line.
  - Why: The lead is built around 092's first apply: the wait ending unseen, ledger facts, a PARTIAL log line. Only NA-CA1's 'the list does not read' consequence can still arise. See the open question.
  - Evidence: deploy-5.18.107.sh:8499-8508, 7350, 16157-16190 (partH words it: partH.py:675, 687).
- db_mig107, db_judge's sixth argument, R7's applied/either selection and RB's DBS_A-keyed either. lk_mg_g1, lk_rows_judge's one-row acceptance, and keepcheck K4b.
  - Why: 5.18.107 only (TD9, §T.3 items 8 and 9).
  - Evidence: deploy-5.18.107.sh:12052-12079, 14885, 14888, 15773, 7614-7640; keepcheck107.py:753-793, 1118-1127.

**Added.**
- MG-G1's NO-GO for 'mig092=0', modelled on QF-G1's 088 refusal. It says: 092 is not in the ledger although $BASELINE_VERSION is live by its record, manifest and files (BR1); its runner applies 092 the first time its code opens the book; open the plugin once, then run this again. Nothing was changed. Send the log file.
  - Why: It replaces the retired first-deploy acceptance. One path, as docs/74 §H.4.6 did for 089–091.
- In A0, a carried-file check for 092, as MIG104_SUMS is checked: its sha256 and md5 at the pin equal MIG107_SUMS, and it is unchanged since $BASELINE_COMMIT. partA must put 092 in PREV_KEPT (it leaves PIN_SHA).
  - Why: The file a 5.18.108 copy rewrites must be the bytes the ledger recorded, or every boot logs a checksum WARNING and skips it.
- Whole-text checks (partZ or keepcheck), each with a weakened copy refused for its own reason: no 'mig092=0' accepted, no 'applied' rule in db_judge, no one-row _schema_checks acceptance, no mgledger, no MG_CA2_SEEN.
  - Why: The derivation must prove the first-apply paths are gone, not just edited.
- Optional and informational, after the copy: a note naming a 092 checksum WARNING in migration.log as the tar straddle (TD12). Name it only when the reduced MG-CA1 and NA-CA1 hold and R1 reads 092 at the pin's sha256.
  - Why: deploy-hybrid.sh rewrites every file, so every 5.18.108 copy rewrites the applied 092 with the same bytes. A boot reading it mid-write logs a transient WARNING, the redeploy case of §T.3 item 6.

**Open (answered by §QF.15.3).**
- MG-G1 reading 092 absent under a live 5.18.107: NO-GO ('open the plugin once, then run this again'), as recommended? Or keep 5.18.107's first-deploy path, so that a 5.18.108 deploy may apply 092? The second keeps db_mig107, the one-row LK rule and MG-CA2 alive.
- neg092: carry it with the present pairing only, following Part V's 'neg' control carried through 5.18.105–5.18.107? Or retire it as a first-apply control? Retiring it changes K6's 'modes running a MigrationRunner' list (keepcheck107.py:931).
- MG-CA1 after the copy: one fresh-copy reading with no wait (recommended; QF-CA1's precedent)? Or keep the wait byte for byte, as VN-M1 kept its 090 wait in the no-migration releases (deploy-5.18.107.sh:9801-9802)?
- MG-CA2: retire it entirely, or keep a VN-M2/OF-M2-style informational note on 092's last migration.log line, plus the straddle note?
- The FAILED summary: keep a lead only for NA-CA1's probe-1 throw ('NO UGANDA CUSTOMER GETS AN AI REPLY'), since that consequence can still occur after a 5.18.108 copy? Or drop MG_SAY entirely?
- QF_COPY_UNIX in the state file: retire it with MG-CA1's dated note? Or keep it for the 30 Nov wording defect 'VN-CA4 prints its baseline as "not taken" in --after-only' (docs/07-change-control.md:17341-17343)? VN-CA4 passes ${QF_COPY_UNIX:-0} (deploy-5.18.107.sh:9811) and could read the copy's start from the state file.
- Keep the names MIG107_* for the carried constants (recommended; MIG104_* precedent)? Or rename them?

## partNS

**What it did for 5.18.107.** partNS covers docs/76 §T.4. It did six things. (1) It retired CS-G1, CS-B1 and FE-G1 (TD1). (2) It added NS-G1, at stage A and so in --check, right after LK-G1 on LK-G1's reading (deploy-5.18.107.sh:8544). It added NS-B1 after DEPLOY, on LK-B1's reading, before LK-B1 is compared with LK-G1 (:7576). Both required K (quoted_no_prices_enabled), Q (connection_quote_enabled) and W.1 (ai_burst_merge_enabled) to read off in p, d and k. The rule is each place's raw value against the off list (absent, null, '', '0', 0, false, 'false', 'off', 'no'), not presence (TD2/DL1). The store row s was reported and never judged. (3) The lk mode gained this PHP (:6468-6503): ns= and nss=; nsctl, a positive control and a negative one; nsread, notes from QuoteInPlay::on, ConnectionQuote::on and BurstMerge::on; and nstexts. (4) The lk list gained K's and Q's keys and texts, eight in all (:6448), so LK-B1, LK-CA1, LK-AO, LK-RB0 and LK-RB1 compare them. (5) lk_read reads through the pin only and prints lk=nopin without it (TD8, :7453-7460). (6) The lk mode reads the pin's PluginConfig, one tree (§T.14 R1, :6459-6463). ns_check and ns_say are at :7518-7546. On 30 Nov, NS-G1 and NS-B1 read K, Q and W.1 off (docs/07:17278, 17291). After the owner switched K, Q and W.1 on (docs/07:17348, 17374, 17396), LK-AO named exactly those changes (docs/07:17401-17402).

**Carried unchanged.**
- The off-values rule $nsOff (deploy-5.18.107.sh:6475). It stays safe for the new switches. FeeProducts::truthy is FILTER_VALIDATE_BOOLEAN over the value as a string (b108 lib/FeeProducts.php:155-158), on only for 1/true/on/yes. set_config's $qfOn and KitTaxNote use the same rule (b108 tools/set_config.php:576; lib/KitTaxNote.php:47). So every value NS reads off, every reader reads off.
- Judging per place, printing key names and place letters and never a value; ns_say (:7529).
- lk_read through the pin only, with lk=nopin (:7453-7460), now with a stronger reason. The lk mode will require the pin's lib/FeeProducts.php, added in 5.18.108 and absent from the installed 5.18.107 tree before the copy and after a rollback. A require_once of a missing file is uncatchable, and the whole reading would print nothing.
- The one-tree PluginConfig in the lk mode (:6459-6463). PluginConfig, ConfigVault, SecureFile, StoreInterface, JsonStore and SqliteStore are not in delta108.txt. FeeProducts reaches TenantProfile through StaffJobsGate's class_exists guard (b108 lib/StaffJobsGate.php:21). The path ran in production with K and Q on: the --after-only runs of 30 Nov–2 Dec read LK-AO (docs/07:17360-17402).
- K's and Q's keys and texts in $X (:6448). K and Q are now the owner's live state, and LK-B1, LK-CA1, LK-AO, LK-RB0 and LK-RB1 keep comparing them as found. W.1's switch and window stay ladder settings: lib/SalesFollowupLadder.php is unchanged (:162-163).
- NS-G1's position, after LK-G1 in qf_stage (:8544), and NS-B1's, before the LK-B1 comparison (:7576), with their 'Nothing was changed' and 'Nothing was copied' endings.
- The nsread notes for QuoteInPlay::on, ConnectionQuote::on and BurstMerge::on (:6489-6495). Their signatures and bodies are unchanged at 5.18.108 (on() bodies diffed, the same); they now read 1, 1, 1 as notes.
- The qf_copy settings keep list in the conf mode (:6512-6525) stays without these switches. Per §T.4 ('Not on a qf_copy', docs/76:2939), NS reads only the live places.

**Must change.**
- $NS becomes ['quote_fees_enabled', 'connection_quote_full_enabled']. NS-G1 and NS-B1 no longer judge K, Q or W.1.
  - Why: K, Q and W.1 have been ON live since 30 Nov–1 Dec, and 5.18.108 reads them as 5.18.107 does. Carried, NS-G1 would refuse every 5.18.108 deploy, as CS-G1 would have refused every 5.18.107 deploy (TD1). The two new switches must read off before the copy. With Q live, either one on alone makes 5.18.108's connection quotation refuse ('fees on, full off' / 'full on, fees off'), and both on switch the live block to the new layout.
  - Evidence: deploy-5.18.107.sh:6474, 7535-7541; docs/07-change-control.md:17348, 17374, 17396, 17401; b108 lib/ConnectionQuote.php:140-155; docs/76 §T.10 TD1 (docs/76:3344).
- Judge the store row s for both new switches: $ns = $nsOn($doc, ['p','d','k','s']), with the control covering s too. nss= goes, or becomes a report of K, Q and W.1. The ok text and the NO-GO text name four places, not three.
  - Why: §T.4's premise, 'the store row is reported and never judged: no reader reads it', is false for the new keys. webhook.php builds $config from the store row first, and `+` lets that row win. The staff summary reads FeeProducts::on((array)$config, …) from it. public.php loads the store row before including webhook.php. web_chat.php fills gaps from the store row and reads FeeProducts::on/fullOn and ConnectionQuote::build, which reads both. The same gap-fill means 5.18.107's web chat already read Q from the store row, a latent gap in 5.18.107's NS-G1 that is moot now Q is on.
  - Evidence: b108 webhook.php:97-98, 120, 3033; b108 public.php:512, 837; b108 web_chat.php:76-87, 402; b108 lib/ConnectionQuote.php:152-153; 771a3c1 web_chat.php:76-87 and 385 (ConnectionQuote::offerable → on); deploy-5.18.107.sh:7542 ('no reader reads the store row for these keys'); docs/76:2926-2929.
- Rewrite nsctl for two keys: an in-memory '1' reads on in each judged place, s included, and off values ('0', false, 'off', …) read off for both.
  - Why: The negative-control line indexes $NS[2]. With two switches that is an undefined key: PHP emits a warning into the line the script parses, and the control tests nothing for a third switch.
  - Evidence: deploy-5.18.107.sh:6486-6487.
- Add nsread notes for FeeProducts::on($cfg, $pdd) and FeeProducts::fullOn($cfg, $pdd). The derivation's signature asserts gain FeeProducts::on and ::fullOn: public static function on/fullOn(array $config, ?string $dataDir): bool.
  - Why: These are the pin's own readers of the new switches. The notes stand beside the verdict, as qip, cq and bm do for K, Q and W.1.
  - Evidence: b108 lib/FeeProducts.php:36-50; partNS.py:174-179; deploy-5.18.107.sh:6489-6495.
- nstexts and its note. The texts listed become connection_quote_yes_hours, connection_quote_yes_reply and connection_quote_yes_reply_unsure; none acts while connection_quote_full_enabled is off. Drop 'none acts while its switch is off … no_ai_alert_cooldown_hours … 092 creates the list empty' for K's and Q's texts and W.1's window.
  - Why: K, Q and W.1 are on, so their texts and window are live and the old claim is false. 092 is no longer new.
  - Evidence: deploy-5.18.107.sh:6497-6502, 7544; b108 workers/AiReplyWorker.php:2602-2651, 2746.
- LK_EXTRA / $X gains five keys: quote_fees_enabled, connection_quote_full_enabled, connection_quote_yes_hours, connection_quote_yes_reply and connection_quote_yes_reply_unsure.
  - Why: LK-B1, LK-CA1, LK-AO, LK-RB0 and LK-RB1 then compare them with no new reader, and LK-AO names the owner's switch-on (qf16.md step 6), as it named K, Q and W.1. None of them is a ladder key: SalesFollowupLadder.php is unchanged and names none (grep count 0), so partNS's 'already a ladder key' assert still holds.
  - Evidence: deploy-5.18.107.sh:6448; partNS.py:20-22, 171-173; b108 tools/set_config.php:161-173.
- ns_check's texts. The NO-GO names the two keys and four places. The order clause 'K, then Q with v10, then W.1 (root docs/76 §K)' becomes 'quote_fees_enabled, then connection_quote_full_enabled, after the uCRM surcharge and plans, each after a PASSED --after-only (root docs/77 §QF.16)'. The control's stop names the two keys, and the ok line names the two keys and four places. '$BASELINE_VERSION's tools cannot change this key: set_config refuses it as unmanaged' stays, and is verified for 5.18.107.
  - Why: Every clause names the retired triple or the wrong document.
  - Evidence: deploy-5.18.107.sh:7518-7546; 771a3c1 tools/set_config.php:386-392 refuses a key outside $FLAGS, and neither new key is in $FLAGS (grep count 0); qf16.md steps 2-6.
- Replace the derivation assert that ai_burst_merge_enabled and _window_minutes are ladder settings of the pin's alone with an assert that SalesFollowupLadder.php is the same at 771a3c1 and the pin. Re-point the one-tree file-identity assert to the base 771a3c1; it holds.
  - Why: 771a3c1's ladder already has both keys, so partNS.py raises on any 5.18.108 pin.
  - Evidence: partNS.py:166-170, 199-208; b108 lib/SalesFollowupLadder.php:162-163; delta108.txt lists neither file.
- Reword TD8's stated reason in the comments. '5.18.107 changes lib/SalesFollowupLadder.php (two W settings)' and "5.18.107's ladder differs from bf29cbd's" are false for 5.18.108. The reason is now that the lk mode loads the pin's own readers, FeeProducts among them, which the installed 5.18.107 tree lacks.
  - Why: The comment's reason is false for 5.18.108.
  - Evidence: deploy-5.18.107.sh:7419-7420, 7449-7451, 7457.
- Every text that consumes NS's premise, 'K, Q and W.1 read off before the copy', is re-pointed. Most are partH's and partR's anchors: LK-G1's and LK-B1's comments; the header at lines 24, 122, 156, 514-518, 571, 598, 694, 699, 740 and 772; RB at 9138 ('read all three switches off') and 12897; the summary at 16059, 16063 and 16148. V1's automatic-rollback headline at 13950 says 'ai_burst_merge_enabled read off since stage A (NS-G1, LK-B1): this run wrote no mark'. That is false under 5.18.108 with W.1 on. Per the task's facts, 771a3c1's W.1 code is identical, so the marks are gathered after the put-back and need no drain.
  - Why: Carried, these lines would print false statements in every 5.18.108 run.
  - Evidence: deploy-5.18.107.sh:7502-7503, 7566-7567, 9138, 12897, 13938-13950, 16059, 16063, 16148.
- Re-point the consumers of the ns= key set in partR. rb_kq and the pre-rollback loop over quoted_no_prices_enabled and connection_quote_enabled must become connection_quote_full_enabled, then quote_fees_enabled, in that order, with 5.18.108's own off commands. 5.18.108's set_config refuses quote_fees_enabled off while connection_quote_full_enabled is on. After a rollback, 5.18.107's set_config refuses both as unmanaged.
  - Why: Once K and Q leave $NS, rb_kq would answer 'off' for them silently, a negative with no control, and the two keys that do block a redeploy would go unnamed.
  - Evidence: deploy-5.18.107.sh:8909-8913, 8994-9004; b108 tools/set_config.php:574-584; docs/76 §T.10 TD7 (docs/76:3349).

**Retires.**
- K, Q and W.1 as NS-judged keys: $NS's three names, and the ok, stop and control texts naming them.
  - Why: They are live and supported by 5.18.108, and by 5.18.107 after a rollback. Refusing on them would block every deploy (TD1's logic).
  - Evidence: deploy-5.18.107.sh:6474, 7535-7541; docs/07-change-control.md:17401-17402.
- The store-row 'reported, never judged' note for the judged set.
  - Why: For the new keys the store row is read by webhook.php, where it wins, and by web_chat.php, which fills gaps from it. See must_change.
  - Evidence: deploy-5.18.107.sh:7542.
- The NS-G1 texts note's claims 'none acts while its switch is off' for K's and Q's texts and W.1's window, and '092 creates the list empty'.
  - Why: Those switches are on, and the list may now hold staff rows.
  - Evidence: deploy-5.18.107.sh:7544.
- The derivation's check that the W settings are the pin's alone.
  - Why: It was true only against bf29cbd.
  - Evidence: partNS.py:166-170.
- The CS-G1, CS-B1 and FE-G1 retirement edits. Nothing is re-run: their anchors are gone from 5.18.107's script, and partZ already bans cs_* (partZ.py:60-64).
  - Why: The retirement was done once, in 5.18.107's derivation.
  - Evidence: partNS.py:122-163.

**Added.**
- s as a judged place for quote_fees_enabled and connection_quote_full_enabled, with its own positive control: an in-memory '1' in s must read on.
  - Why: Two of the new switches' readers read the store row (webhook.php, web_chat.php).
- An NS-G1 note, never a verdict, reporting K, Q and W.1 as found: the places where each reads on, by letter, beside nsread's qip, cq and bm. For example: the owner's switches since 30 Nov–1 Dec, kept as found (LK-B1, LK-CA1).
  - Why: So the log shows the live state that 5.18.108 carries.
- A derivation-time check that every runtime reader of the two new keys gets its config through PluginConfig::load or ::read (p, d, k), through webhook.php's store-first $config, or through web_chat.php's gap-fill, and through nothing else. The judged place set must cover every reader, re-measured from the pin and not assumed.
  - Why: This is the error §T.4's 'no reader reads the store row' made.
- Optional: an nsread note for the staff summary's own view of quote_fees_enabled, FeeProducts::on(store row + files, $pdd).
  - Why: It is the one reader where the store row wins.

**Open (answered by §QF.15.3).**
- Should NS-G1 assert anything about K, Q and W.1 (for example that Q is on, which connection_quote_full_enabled later needs: b108 workers/AiReplyWorker.php:2649)? Or only report them as found (recommended: the owner may turn them off, and that is legitimate)?
- Can any 5.18.107 writer other than set_config put either new key into the store row or a file? webhook.php's comment says fifteen admin screens and APIs write the store copy directly (b108 webhook.php:106-107). The NO-GO's claim that no 5.18.107 tool can change the key must be re-measured on 771a3c1 for these two key names, as §T.4 measured it for 5.18.106.
- Should the lk list also gain ai_fact_kit_taxes and ai_fact_prices? LK-AO would then name qf16.md step 7's rewording (and QF-O12's interim text, set 11 Dec) as changes since the deploy.
- Should the qf_copy keep list (conf mode, :6512-6525) gain quote_fees_enabled, connection_quote_full_enabled, quoted_no_prices_enabled and connection_quote_enabled? With K and Q live, every copy reading through the pin's prompt builder or ConnectionQuote now reads them off where the live install reads them on. NS itself does not need this.
- Should the rollback paragraph and rb_pre108 (partR) print the two off commands in the required order, connection_quote_full_enabled 0 then quote_fees_enabled 0, as two separate commands each with its own log? Should their log folder be /root/dnb-5.18.108, which also settles the 30 Nov 'Your steps' log-folder wording defect for these commands?

## partSA

**What it did for 5.18.107.** Retired 5.18.106's UJ machinery as one block (fourteen uj_* functions, U1–U4 and FE-G1 at stage A, UJ-CA and UJ-ON in stage R, the uj PHP mode and its DN_DATA_DIR putenv, UJ_A in the state file, and the three UJ keep-list keys). In its place it put SA, stage A's notes. They run read-only on QF-G1's copy through the pin's code, are never a refusal (DL2), and are printed as counts and fixed words only. A new qf_php 'sa' mode returns: nai= (wa_no_ai rows); txt=/txtrow= (bot_custom_instructions trimmed, sha256 prefix vs v9 fca936af7760, workers' view and store row); ol=/olwa= (OFFICE_LOCATION as AiReplyWorker::officeLine() meets it); ug= (StaffJobsGate::applies via PluginConfig::read). sa_bd parses the pin's `--check burst-drain` (a / apart / b / control, plus ids only for partR). sa_stage prints the notes, sets BD_A and keys 'first deploy' off MG_G1=absent. BD_A goes into the state file. 'bot_custom_instructions' goes into the copies' keep list and 'sa' into the vault-mode list. Git assertions at the pin: the 6 burst-drain lines of tools/sales_followup.php; wa_human_cooldown_minutes in SalesFollowupLadder::PREEXISTING; officeLine()'s 4 strings; KnowledgeBase::load's SQL and signature; PluginConfig::read's signature; 7 lib files present. On 30 Nov the --check read SA as v9 in file and store row, with no burst mark waiting (docs/07-change-control.md:17278).

**Carried unchanged.**
- SA's rules: notes only, counts and fixed words, never a refusal (DL2). Read-only on QF-G1's copy through the pin's code (P3B_PIN), at stage A of a deploy and of --check. The call site stays in qf_stage after QF-N6 and before cih_drop (scripts/deploy-5.18.107.sh:8566).
- The StaffJobsGate reading (ug= over PluginConfig::read on the copy) and its three branches, including the capitals note when false. 5.18.108's every gate is still this one. FeeProducts::uganda() is StaffJobsGate::applies with the data directory (d21925f lib/FeeProducts.php:145-152), and it gates quote_fees_enabled, connection_quote_full_enabled and the switchless archived-plan skip (FeeProducts::split :57-62, PublicPriceFeed::build). None of PluginConfig, StaffJobsGate, TenantProfile, bootstrap_data, timezone or UtcClock is in 108's delta.
- partSA's Git assertions, measured on the 108 build tip d21925f, all still hold: the 6 BD_LINES once each in tools/sales_followup.php (unchanged in 108); wa_human_cooldown_minutes in PREEXISTING (SalesFollowupLadder unchanged); officeLine()'s 4 strings once each in the CHANGED workers/AiReplyWorker.php; KnowledgeBase::load; PluginConfig::read(string, string): array. Re-assert on the release commit whichever of them SA keeps.
- The conf mode's other keep-list keys ($book and $n1 apart from SA's own, script:6512-6524) and the vault putenv for copy-reading modes (script:6328). Remove 'sa' from that list only if the mode goes.

**Must change.**
- The settings-text reading. SA_TXT_V9="fca936af7760" and the note '§K step 2 saves v10 only after the deploy, and only over v9' must be re-pointed to v10 (`fb5bf654fb7f`, 5,945 bytes) or retired.
  - Why: v10 has been saved on the live install since 30 Nov. At 5.18.108's stage A the note would print 'NOT v9 as the workers read it' on every run, and its §K wording is 5.18.107's step. Part QF relies on v10's deferral to the code-built block ('no new settings text is needed'), so the natural replacement is a v10 / not-v10 note. If it is retired instead, partR's reader of the same mode goes too: RB_PRE_TXT and RB107 step 6, the v9-restore paragraph.
  - Evidence: scripts/deploy-5.18.107.sh:8039, 8077; partR's uses at :8965 and :9006-9009. docs/07-change-control.md:17371-17373 (v10 saved 30 Nov 23:38:42 UTC, `fb5bf654fb7f`). Draft docs/77 (the docs/77 draft:190 and :1136): 'v10 already defers to the block … no new settings text is needed'.
- The burst-mark note's first-deploy wording and the `first` flag, if any burst reading survives (see retire).
  - Why: These lines are false for 5.18.108: 'as a first deploy expects: only $EXPECTED_VERSION writes the mark', 'UNEXPECTED ON A FIRST DEPLOY (only $EXPECTED_VERSION writes the mark)' and 'what an earlier $EXPECTED_VERSION left'. The baseline 5.18.107 writes marks, and W.1 is ON. `first` is keyed on MG_G1=absent, which is 092's ledger state: 092 is applied, and MG-G1 has no 5.18.108 role (no migration). If partMG drops MG_G1, `first` is silently never set.
  - Evidence: scripts/deploy-5.18.107.sh:8066, 8096-8099. docs/07-change-control.md:17396 (W.1 on since 1 Dec 07:00:06 UTC) and :17294 (092 applied 30 Nov 13:44:13 UTC, 88 ledger rows).
- QF-N5 must not report slow_jobs=0 from a plugin.log that holds no master line. It needs a positive control (any '[master]' line read) and otherwise NOT-ESTABLISHED; or drop the log half and keep durations= from master_schedule, which is what showed splynx_sync at 69 s.
  - Why: This is the 30 Nov record's wording defect for the next script. master_log() only echoes, so neither 'SLOW JOB' nor 'Cycle complete' ever reaches plugin.log, and slow_jobs=0 there is vacuous. QF-N5 is a stage-A reading in qf_stage, the readings before the deploy, and no 5.18.107 part touched it.
  - Evidence: docs/07-change-control.md:17323. n5 mode at scripts/deploy-5.18.107.sh:6903-6918 (slow_jobs is printed whenever log=read); call site :8563-8564. cron/master.php:413, 437 and 440-443 (master_log echoes only). docs/07-change-control.md:17308-17309 (0 [master] lines on 30 Nov).
- The wa_no_ai branches of the note, if the note is kept: 'absent … a first deploy: 092 makes it, empty, at the first boot after the copy' and 'a redeploy carries an earlier $EXPECTED_VERSION's list'.
  - Why: 092 is applied on the live install. On 5.18.108 'absent' would be an anomaly, not a first deploy, and the rows are 5.18.107's list, not an earlier 5.18.108's.
  - Evidence: scripts/deploy-5.18.107.sh:8072-8073; docs/07-change-control.md:17294-17297.
- Comments that say V1 reads BD_A from the state file (SA block and the state-file block). Correct them, or delete them with BD_A.
  - Why: Nothing reads a 'BD_A=' line back. V1's headline uses the in-run shell variable ${BD_A}, and no `sed -n 's/^BD_A=//p'` exists anywhere in the script.
  - Evidence: scripts/deploy-5.18.107.sh:8030-8031 and 13798-13801 against :13950, the only reader, in the same run.
- Texts naming 5.18.107's stage-A set. qf_stage's comment ('MG-G1, NS-G1 and SA since 5.18.107'), stage A's heading ('5.18.107's MG-G1, NS-G1 and SA'), the call-site comment ('keeps the drain's counts (BD_A)') and the conf keep-list comment (SA's settings text; 'The drain's wa_human_cooldown_minutes (§T.7)') must name what 5.18.108 keeps. This is shared with partMG, partNS and partH (header :126-130).
  - Why: These name readings that retire or change for 5.18.108.
  - Evidence: scripts/deploy-5.18.107.sh:8510-8511, 13671, 8566, 6520-6524, 126-130.

**Retires.**
- sa_bd, BD_A (the state-file line and its comment), the burst-mark note and the BD_LINES Git assertion. This goes in step with partR's rb_drain and rb_pre107 drain readings, which call sa_bd.
  - Why: The drain existed for a rollback to a baseline whose W.1 code differed (§T.5 bullet 2, §T.7). 5.18.108 rolls back to 5.18.107, whose W.1 code is identical: lib/BurstMerge.php and tools/sales_followup.php are not in 108's delta, and AiReplyWorker's 108 diff touches no burst line (measured). With W.1 on, a stage-A count says nothing about 5.18.108.
  - Evidence: qfb/delta108.txt (no BurstMerge.php, no tools/sales_followup.php). `git diff 771a3c1 d21925f -- workers/AiReplyWorker.php`: no +/- line names burst. scripts/deploy-5.18.107.sh:8045-8061, 8094-8099, 13798-13801, 8883-8892.
- The wa_no_ai note (nai=).
  - Why: Its purpose was 092's first deploy versus a redeploy. 092 has been applied since 30 Nov; 5.18.108 adds no migration and changes neither NoAiList nor anything that writes wa_no_ai.
  - Evidence: docs/76 §T.5 bullet 1 (docs/76-…-design.md:2983); docs/07-change-control.md:17294-17297; delta108.txt (no migration, no NoAi* file).
- The OFFICE_LOCATION note (ol=, olwa=), its KnowledgeBase require in the sa mode, and the Git assertions on officeLine() and KnowledgeBase::load.
  - Why: W.3 has been live since 30 Nov. The note's 'W.3 appends it … from the first hand-over after the copy' is 5.18.107's event. 5.18.108 leaves officeLine() untouched (its four strings each once at d21925f).
  - Evidence: scripts/deploy-5.18.107.sh:8085-8091 and 7281-7315; docs/07-change-control.md:17311-17313; partSA.py:170-178.
- The v9 comparison as such: the V9 constant, 'v9 / not v9' and '§K step 2'.
  - Why: 5.18.107's §K step 2 is done: v10 was saved 30 Nov. It is replaced (by v10) or retired (see must_change 1).
  - Evidence: partSA.py:20; scripts/deploy-5.18.107.sh:8039, 8077; docs/07-change-control.md:17371-17373.
- The `first` flag keyed on MG_G1.
  - Why: 092 is no longer the first-deploy discriminator, and no SA note that survives needs one.
  - Evidence: scripts/deploy-5.18.107.sh:8066.

**Added.**
- An SA note on archived plans. Count the uCRM service plans with archived exactly true. Of those, count the ones the assistant lists today (5.18.107's DishNetTools drops only isActive false) and the ones the public feed publishes: these leave both at the copy, on Uganda. Count separately the rows whose archived is present but not boolean true (another form). Counts only; plan ids at most to the sheet. Read the field from the QL reader's existing raw GET of service-plans?limit=500, so the run adds no uCRM request and Q-G4, QL-G1 and Q-CA3's request accounting is unchanged.
  - Why: This is the one 5.18.108 behaviour live from the copy with no switch, so it is the reading 'before the deploy' that matters. QF.16 step 1 reads 'archived exactly true … N' first. A form other than true means the filter does nothing, and switch-on step 3c waits for a decision.
- If kept, a v10 settings-text note in place of v9: SA_TXT_V10=fb5bf654fb7f, 'v10 or not v10' in the workers' view and the store row, never the text or a hash. Keep 'bot_custom_instructions' in the conf keep list only then.
  - Why: Part QF's full layout relies on v10 deferring to the code-built QUOTATION block, and a v9-restore exists.
- Coordinate with partNS on the before-deploy readings of 5.18.108's new keys. Absent and off: quote_fees_enabled and connection_quote_full_enabled. Absent: connection_quote_yes_hours, connection_quote_yes_reply and connection_quote_yes_reply_unsure. Optionally, whether ai_fact_kit_taxes, ai_fact_prices and connection_quote_tax_line hold QF-O12's interim sentence (sha256 prefix bd5a8cbf75be), never the text. If any stage-A reading uses the pin's FeeProducts::on or fullOn on a copy, add the two switches to the conf keep list ($n1), or the copy reads them absent.
  - Why: All are absent on the live install and 5.18.107 reads none of them. Owner step 1 after the deploy keeps a copy of the three texts. NS-G1's nstexts already notes connection_quote_* texts by place.

**Open (answered by §QF.15.3).**
- Keep a settings-text reading, re-pointed to v10, or retire it with partR's v9-restore paragraph? If kept, is 'not v10' a plain note or a capitals note, given QF's full layout relies on v10's deferral?
- Is there any reason to keep a stage-A burst count with W.1 on? It would be a note only, since 5.18.108's rollback needs no drain. If kept, by what rule (not MG_G1) is 'first deploy' decided?
- The archived-plan note: from the QL raw GET's rows, or a GET of its own (which changes the request counts)? Is another form of `archived` a capitals note? Does an after-copy reading confirm the installed plan list and feed dropped them, and which part owns it?
- Who notes the two new switches and three new settings before the deploy: partNS (NS-G1, nstexts) or SA? And the interim tax sentences?
- QF-N5: fix the log half with a positive control, or drop it and keep only durations= from master_schedule? splynx_sync at 69 s every 300 s (30 Nov, pre-existing) is that half's only finding.

## partME

**What it did for 5.18.107.** Replaced 5.18.106's plugin.log-only ME-CA1 verdict with master's own record. MS_PHP reads master_schedule (and master_budget_seconds from kyc_config) from the live store, read-only, as DB_OWNER. me_judge gives PASS when each of followup_close, followup_scan, followup_run and followup_send has last_run after COPY_AT and duration ≥ 0; FAIL at (L, -1) once a later entry exists; wait; or NOT YET. In --after-only it polls every 5 s, bounded by budget + 300 + 60 s (me_after_poll). me_say gives the verdict line; in --after-only NOT YET has exit 3 and 'run again after' the later of COPY_AT + 1,200 s and newest + 900 s. 5.18.106's ME_PHP plugin.log count is kept as the caught-error clause (me_log, me_clause). ME-CA2 was added: seven entries whose code 5.18.107 changed, FAIL-only. notyet and ME_NY_* were re-pointed from UJ-ON. It asserted master.php's strings, its order (-1, then include, then duration) and the four intervals at the pin, each ME2 entry in master's table, each ME2 file in 5.18.107's delta, and OfferSender unchanged but requiring OfferAudience. On 30 Nov the deploy run read NOT YET as a note (followup_send last ran before the copy; plugin.log control not held; ME-CA2 none at -1). The --after-only runs read PASS, and on 2 Dec ME-CA2 had all seven returned (docs/07-change-control.md:17306-17309, 17333-17334, 17417-17418).

**Carried unchanged.**
- MS_PHP, me_sched, me_judge, me_after_poll, me_say, me_entry, me_entries, me_num, me_ca1's poll and bound, ME_JOBS (the four), and the NOT YET summary state (notyet(), ME_NY_SAY, ME_NY_AT, exit 3, the summary line). cron/master.php is not in 108's delta: its sha256 at d21925f is b59e7ce5… = MASTER_PIN_SHA256 (scripts/deploy-5.18.107.sh:1641). Every partME master assertion holds at d21925f, measured: the six strings once each; -1 once; last_run twice; intervals 600/600/600/300.
- ME-CA1 itself, which matters more in 5.18.108. 108 changes cron/followup_run.php, and lib/FollowUpPolicy.php (+45 lines), which all four follow-up scripts require; followup_scan and followup_send also load the changed lib/QuoteInPlay.php. PASS still does not depend on followup_enabled, since master is unchanged.
- The straddle note's generic text ('a straddling master may have included a new file before its class was extracted', script:8340). It covers 5.18.108's case: d21925f cron/followup_run.php:41 requires the new lib/FeeProducts.php BEFORE followup_enabled's early return at :44, so a straddling include before FeeProducts.php is extracted fatals whatever the setting.
- ME-CA2's mechanism: me_ca2, FAIL-only, same read, both modes, no poll, no NOT YET. Also its reasoning that wide-reaching entries are left out (a death 5.18.108 did not cause must not roll back a correct deploy), and the indirect coverage of ai_reply, which master dispatches before the four (master.php:194 vs 238-241).

**Must change.**
- ME-CA2's list and partME's assertion that each ME2 file is in the delta. ME2_JOBS becomes 5.18.108's set; the OfferSender/OfferAudience assertion goes.
  - Why: Of 5.18.107's seven, only ai_reply's file (workers/AiReplyWorker.php, +361/-4) is in 108's delta. partME's loop would refuse on the other six as written. By §T.6's criterion (an entry whose own script, or the class it exists to run, changes), 5.18.108's set is ai_reply alone; followup_run is already ME-CA1's.
  - Evidence: wip/derive-5.18.107/partME.py:20-23, 272-283. Against delta108.txt (measured): cron/event_processor.php, cron/wa_watchdog.php, cron/customer_reminders.php, lib/WinBack.php, lib/QuoteChase.php, workers/MediaWorker.php and lib/OfferAudience.php are all absent; workers/AiReplyWorker.php is present. scripts/deploy-5.18.107.sh:8254.
- The texts that hard-code 5.18.107's seven. In the block head: 'seven other entries whose code 5.18.107 changes', the list with the OfferSender reason, 'The 29 more entries that load a changed file…' and 'a death 5.18.107 did not cause'. In the comments, 'ME-CA2's seven' twice. In the notes, 'the seven other jobs are not judged' and 'the seven other jobs whose code $EXPECTED_VERSION changes'.
  - Why: They would misstate the list for 5.18.108. The count in the notes should be derived from ME2_JOBS, and the '29 more' figure was measured on 5.18.107's delta: re-measure it on 108's or drop the number.
  - Evidence: scripts/deploy-5.18.107.sh:8129-8136, 8254, 8257, 8361, 8373.
- Correct the ME_PHP comment that calls <plugin>/data/plugin.log 'where the master cron's own lines go (lib/PluginLog.php), and where QF-N5 reads them'.
  - Why: Master writes no line there. master_log() only echoes, as the same block's own head says. The comment contradicts it and is the root of the QF-N5 defect the 30 Nov record lists.
  - Evidence: scripts/deploy-5.18.107.sh:8138-8140 against :8103-8104; d21925f cron/master.php:440-443; docs/07-change-control.md:17308-17309, 17323.
- The stage-R heading and the block head's citation, '(5.18.107, ME-CA1 and ME-CA2 …)' and 'root docs/76 §T.6, §W.7'. Keep ME-CA1's provenance and cite 5.18.108's design (root docs/77 §QF.15) for ME-CA2's new list.
  - Why: ME-CA2's membership is now per release.
  - Evidence: scripts/deploy-5.18.107.sh:8102, 15398.
- Cross-part (partA): COPY_AT, which ME-CA1 and ME-CA2 judge against, is the mtime of COPY_MARK=cron/followup_send.php, and that file is not in 108's delta.
  - Why: §T.2 kept COPY_MARK because it was in 5.18.107's delta and existed at the baseline, so a deploy and a rollback each stamp it. In 108 its mtime may not move at the copy, and ME-CA1 would judge 'after the copy' against the wrong time. A 108-changed file that exists at 771a3c1 (for example cron/followup_run.php) is needed.
  - Evidence: scripts/deploy-5.18.107.sh:1740, 13892-13895; docs/76-…-design.md T.2 ('COPY_MARK stays cron/followup_send.php: it is in 5.18.107's delta'); delta108.txt (only cron/followup_run.php among the follow-up crons).

**Retires.**
- ME-CA2's six 5.18.107 entries (event_processor, wa_watchdog, customer_reminders, quote_chase, ai_media, offers_send), the OfferSender-requires-OfferAudience reason, and its assertion.
  - Why: None of their files changes in 5.18.108.
  - Evidence: partME.py:20-23 and 280-283; delta108.txt.
- The design's 5.18.107 straddle example, 'the new followup_send before NoAiList.php was extracted'.
  - Why: 5.18.108's case is followup_run.php:41 requiring the new lib/FeeProducts.php before the followup_enabled return.
  - Evidence: docs/76-…-design.md:3034-3035; d21925f cron/followup_run.php:41-44.

**Added.**
- Record ME-CA2's 5.18.108 membership with its evidence. ai_reply (run_worker.php → workers/AiReplyWorker.php) is in. Entries that load a changed class directly are left out under known limits, each with its reason: inbound_mail requires lib/DishNetAiBrain.php (+71/-?) and reaches mail; starlink_mail, wa_watchdog, wa_webhook_guard and quote_daily_list require lib/AlertService.php, whose change is an additive keyed branch (existing calls take the old lines byte for byte).
  - Why: The derivation asserts a list it does not compute, so the design must state each inclusion and exclusion.

**Open (answered by §QF.15.3).**
- ME-CA2 for 5.18.108: ai_reply alone, or also inbound_mail (its own script runs the changed DishNetAiBrain, but it reaches mail)? With one entry, does ME-CA2 keep its own name and verdict line?
- Keep or retire the ME_PHP plugin.log caught-error half? Its control has never held on this host: none of 5.18.106's runs, nor 5.18.107's of 30 Nov (0 [master] lines), and master_log() only echoes. me_clause prints 'errors master caught are not judged' every run.
- The 'N more entries that load a changed file' figure for 108's known limits: re-measure it with a real require graph, or drop the number? A quick static heuristic over-approximated, so no figure is offered here.
- Which 108 file becomes COPY_MARK (partA)? ME-CA1's COPY_AT depends on it.

## partL

**What it did for 5.18.107.** Kept LM_HUNKS byte for byte: 39 entries over 21 files, LM_N=39, LM_LN_N=35, LM_CONTROL_COMMIT 994d660. It recomputed the list from Git (994d660 → 7835906, diff -U0, entries_105) and asserted it equal. It asserted that exactly evo_webhook.php (LN-01) and cron/wa_watchdog.php (LN-08) were the LM files 5.18.107 changes, each with its masked block once and its old block nowhere at bf29cbd and at 771a3c1. The other 19, and lib/SalesFollowupChecks.php, were kept by sha256. No runtime file of the delta held an old block or another file's masked block, and delta tests held blocks exactly as at the base. It re-read the W2 (on-chase) strings at bf29cbd and the pin, because evo_webhook.php changed. It reworded the LM header, LM_LN_N's comment, the W2 comment, lm_count's and lm_expect's baseline, and LM-RB1's comment, and asserted the old phrases gone from the LM region.

**Carried unchanged.**
- LM_HUNKS byte for byte, with LM_N=39, LM_LN_N=35 and LM_CONTROL_COMMIT=994d660. The entries_105 recomputation (994d660 → 7835906) and its equality assertion.
- lm_w2_strings and the W2 assertion at base and pin. Neither evo_webhook.php nor lib/SalesFollowupChecks.php is in 108's delta, so it reads the same at 771a3c1 and the pin.
- lm_count, lm_expect, lm_diff, lm_w2, lm_stage (LM-G1, LM-G2), lm_after (LM-CA1, LM-ON) and lm_rb1 as code. $BASELINE_COMMIT=771a3c1 holds the masked form in all 21 files, so LM-G1's base reading and LM-RB1 after a rollback hold.
- The delta-wide rules, re-run on 108's 46 files and holding (measured at d21925f): no runtime file holds an old block; no file but webhook.php holds a masked block (the three added libs included); no changed or added test holds any LM block.

**Must change.**
- LM_CHANGED becomes {"webhook.php": ["loader", "LN-16", …, "LN-23"]}, nine of the 39 entries. evo_webhook.php and cron/wa_watchdog.php rejoin the kept list.
  - Why: webhook.php is the only LM file in 5.18.108's delta. 5.18.107's two are not in it, so partL.py:125's check would refuse.
  - Evidence: delta108.txt ('M webhook.php'; no evo_webhook.php, no cron/wa_watchdog.php). Measured at 771a3c1 and d21925f: each of LN-16…LN-23 reads old 0 / new 1, and the loader (an insert) reads -1/1. wip/derive-5.18.107/partL.py:22, 125-140.
- The LM header paragraph. 'Two of its 21 files are in 5.18.107's delta — evo_webhook.php (LN-01) and cron/wa_watchdog.php (LN-08) … at the pin as at bf29cbd; the other 19' becomes: one file, webhook.php (its loader and LN-16–LN-23), at the pin as at 771a3c1; the other 20.
  - Why: 5.18.108's delta.
  - Evidence: scripts/deploy-5.18.107.sh:7704-7713.
- LM_LN_N's comment ('kept so by 5.18.106 and 5.18.107', add 5.18.108). The W2 comment ('derive107.py — at bf29cbd and the pin: 5.18.107 changes evo_webhook.php', add derive108.py and state that 5.18.108 changes neither file). partL.py's docstring rationale.
  - Why: These are 5.18.107's reasons.
  - Evidence: scripts/deploy-5.18.107.sh:7757, 7763-7764; partL.py:11.
- lm_count's '(bf29cbd)', lm_expect's 'in bf29cbd and installed' and lm_rb1's 'since bf29cbd carries the masked lines' become 771a3c1, or $BASELINE_COMMIT so later releases need no edit. lm_rb1's '(RB107)' is partR's rename. Extend partL's final must-be-gone list with 5.18.107's phrases ('5.18.107's delta', 'evo_webhook.php (LN-01)', 'bf29cbd').
  - Why: The baseline is now 771a3c1.
  - Evidence: scripts/deploy-5.18.107.sh:7905, 7923, 8012-8015; partL.py's closing loop (the 'for s in (…)' over the LM region).
- LM-CA2's sinks reader (the 30 Nov record's defect for the next script), two fixes. (1) $stampOf must also read 'received_at'. It is the only stamp webhook_log.json carries, so that sink always reads undated today. (2) Zone-less local stamps must be read in the plugin's zone: dn_tz() of the installed lib/timezone.php, as ME_PHP already does. Otherwise report them undated. Today $when strtotime()s them in the reader process's own zone.
  - Why: The reader's own zone is not Kampala. Records stamped up to the zone offset before copy + 60 s are counted as after it (quote_wa_log.json:87 on 30 Nov, unverified), and webhook_log.json is never judged.
  - Evidence: docs/07-change-control.md:17324-17326. scripts/deploy-5.18.107.sh:7815-7823 ($when, $stampOf keys: time, timestamp, ts, created_at, at, date, logged_at, when). webhook.php:155 `'received_at'=> date('Y-m-d H:i:s')` (unchanged at d21925f). cron_quote_wa.php:929 `'time' => date('Y-m-d H:i:s')`. ME_PHP's zone rule at scripts/deploy-5.18.107.sh:8141-8143.

**Retires.**
- The 5.18.107 assertion that exactly evo_webhook.php/LN-01 and cron/wa_watchdog.php/LN-08 are the changed LM files, with their pin and base masked-form checks.
  - Why: Neither file is in 5.18.108's delta. They return to the kept-by-sha256 set.
  - Evidence: partL.py:22, 125-136; delta108.txt.
- The rationale 'evo_webhook.php changes in 5.18.107, so this matters now' for re-reading the W2 strings. The check stays; its reason goes.
  - Why: 5.18.108 changes neither evo_webhook.php nor lib/SalesFollowupChecks.php.
  - Evidence: partL.py:11; scripts/deploy-5.18.107.sh:7764; delta108.txt.

**Added.**
- The answer to which 5.18.108 delta files fall under LM's same-file rule or a text pin (measured at 771a3c1 vs d21925f). (a) LM same-file rule: webhook.php only. (b) Text pins that BREAK at the 108 pin: R6 at script:14806 reads lib/Handover.php for '            $sent = $alerts->handover($convId, $phone, $channel, $reason, $owner);', count 1 → 0 because 108 appends ', $alertKey'. R6 at script:14807 reads lib/AlertService.php for 'public function handover(int $convId, string $phone, string $channel, string $reason, ?LineOwner $owner = null): array', count 1 → 0 because 108 adds 'string $key = '''. Both make R6 'bad "R6 incomplete: ai-worker:no-owner-handover alerts:no-handover"' after every 5.18.108 copy (script:14866). AC_L1_SUMS (script:11207) pins webhook.php at sha256 2202391d… (771a3c1's); d21925f's is f2b6bd2b…, so AC-L1 stops NO-GO at stage A (script:11231-11239) unless re-pointed. RB's same AlertService needle (script:15449) holds after a rollback to 771a3c1. (c) Text pins on delta files that HOLD at the tip and must be re-asserted at the release commit: QS on webhook.php (new 1, old 0, phrase 1, gate 1), though its texts say 5.18.106 and 5.18.107 do not change webhook.php (script:345-351, 11731); R4 on webhook.php (maybeNotify ×2, no 'new EvolutionWhatsAppChannel'); the R6, R10 and RB fixed-string greps on workers/AiReplyWorker.php (the -B1 lineOwner check included), lib/BrainContext.php, lib/DishNetAiBrain.php (lineOwner ×2), lib/AlertService.php's central-copy line (14808), cron/followup_run.php (14823, 14845, 15436) and tools/set_config.php (N_SW=3, BK_KEY, MN_FLAG, webhook_secret, install_auth_enabled, customer_wa_install_scheduled, ucrm_quote_organization_id, InternalNumbers); Q-CA1's catalogue.json decode (14460); partSA's officeLine() strings; ME-CA2's ai_reply. QC-RB1's control file tests/fixtures/r107_revert.php is itself in 108's delta (M), with r108_revert.php added (partA). (d) Not in 108's delta: the event processor (EP lists), NotificationService (QF_HOOKS), navigation.php (BK, OF_NAV_SHA), api_whatsapp.php (N_IR), EvolutionApiService.php (N_PR), SalesNumbersAdmin.php and wa_ai_setup.php (TN), master.php, evo_webhook.php (W2, VN-G4; VN's 14 asker lines unchanged).
  - Why: The task asks for it. Two of these pins would turn a correct 5.18.108 deploy into FAILED, and one into a NO-GO before the copy. 5.18.107's partB B5 re-asserted only the pins it named (bank menu, OF_NAV_SHA, N_IR, N_SW, N_PR, TN), so the R6 Handover and AlertService needles were never derived.
- A derivation-time text-pin rule (owner partB B5, or here beside LM's same-file rule). For every fixed-string grep of "$DEST/<f>" whose <f> is in the delta: read it at the pin for the R checks after the copy, and at the base for RB after a rollback. Refuse a needle whose count changes, rather than listing pins by name.
  - Why: A named list missed R6's two needles. The rule is the text analogue of LM's same-file rule.

**Open (answered by §QF.15.3).**
- Which part owns re-pointing R6's lib/Handover.php and lib/AlertService.php needles, AC_L1_SUMS' webhook.php sha256 and QS's 'does not change webhook.php' wording (partB or partT)? Should the generalized text-pin rule be added to the derivation?
- LM-CA2's zone: read zone-less stamps in dn_tz() of the installed tree, as ME_PHP does, or count them as undated? Does cron_quote_wa.php run after dn_tz_apply? This is unverified, so the zone of its 'time' stamps is unestablished.
- Write $BASELINE_COMMIT in the LM comments instead of a literal hash, so 5.18.109 needs no edit there?
- 5.18.108 adds new log lines (for example whQuoteFees' whLog, 'Logs a key or a fee name, never a price'). LM's rule cannot see a new line, and LM-CA2 only counts long digits as a note. Is the build review's word enough, or should the deploy script say so?

## partR (the rollback: rb_pre107, rb107, V1, RB_NOTHING, the put-back's tools reading and commands, the burst drain before a rollback)

**What it did for 5.18.107.** It replaced 5.18.106's RB block (between RB_HEAD and VN_HEAD, partR.py:22-25, 286-353) for a rollback to bf29cbd (5.18.106).

Retired: AS-RB0/1/2, U5, the as_* family, OWNER_AUTOSEND_CMD, AS_SUMS/AS_MIGS/AS_PHP and the one write (followup_auto_send '0'). That retirement rested on Git assertions that the four run/approval files are bf29cbd's at the pin (partR.py:26, 263-265).

Added:
- RBSW_PHP, rb_switch, rb_drain, rb_bd_say, rb_bd_ids, rb_bd_zero, rb_bd_staff, rb_kq and rb_x_say (deploy-5.18.107.sh:8838-8932).
- rb_pre107 (8948-9015), in order: LK-RB0 carried; the switch read through the pin's BurstMerge::on; the pin's --check burst-drain on a copy, again after 125 s; capitals plus §K's switch-off and drain when the drain did not hold; K's and Q's off commands when LK-RB0 read either on or could not read it; the settings text against v9; RB-X counts of wa_no_ai and wa.no_ai_alert.
- rb107 (9030-9070): rb106 without AS-RB2, plus RB-X and the pin's drain once more for staff (RB_DRAIN).
- RB_NOTHING carried.
- pb_tool, pb_word, pb_ready and pb_para (9075-9141). pb_tool is a host sha256 reading of four tools files against PIN_SHA256S and PREV_CHANGED_SHA256S. pb_para words each command from that reading: §K's two commands, K's and Q's off commands, a dated switch and drain reading, and a per-site sentence. It prints at the four mixed-tree refusals (12384-12421), the deploy that did not verify (13901-13902), the rollback that did not verify (13916), V1's incomplete rollback (13956) and the summary (16271-16300).
- P3B_PIN and P3B_WHY declared before stage A's refusals (12371).
- The ROLLBACK prompt carries RB_PRE_SAY (13909).
- V1's headline: 'ai_burst_merge_enabled read off since stage A … this run wrote no mark', plus BD_A (13950). Its verified stop is worded from rb107's drain (13955).
- The rollback-mode note (12897), RB's last note (15880), the summary's 'what it means' (15996) and its rollback paragraph (§K's two commands first).
- The rbn mode repurposed to RB-X (7322-7327).
- LK_AO_LINE kept for pb_para.
- The R7, --clear-switches and cih_main texts reworded.

**Carried unchanged.**
- The principle that the rollback writes nothing, and nothing ever refuses it. This holds for --rollback and for V1's automatic rollback: no switch tool, no set_config, no off-hook, every switch kept. A reading is said, never a refusal (TD4/TD6/TD7 shape; deploy-5.18.107.sh:8838-8851, 13910-13917).
- do_rollback, PUTBACK_CMD and PUTBACK_HAZARD, and the order at every put-back site: the paragraph first, then PUTBACK_CMD alone on its own line. The six sites stay: the four mixed-tree refusals, the deploy that did not verify, the rollback that did not verify, V1's incomplete rollback and the summary. Reworded only.
- rb_pre's LK-RB0 block, carried verbatim (8951-8967): the keys under the kept key, the rows for 'never fell', and the tool's show on a copy. This includes the line `  cih_main || note "LK-RB0 the run's folder…`, which keepcheck107.py:1073-1077 uses as the anchor for every K1/K5 weakened copy.
- rb107's master check (9033-9036) and LK-RB1: keys, the show through P3B_BASE, and the rows through lk_rows_judge (9041-9061). Also RB_NOTHING's not-judged branch (9037-9040), lm_rb1 (9064), and vn_rb_after, of_rb_after and ac_rb_after (9067-9069), re-pointed to 771a3c1.
- rb_kq's rule (8911-8914): NS-G1's verdict on an LK reading, with nsctl=ok required, else 'unread'. 'unread' prints the command. Only its key list changes.
- The capitals-then-commands form: 'ANSWER ANYTHING BUT ROLLBACK BELOW — NOTHING HAS BEEN CHANGED — … THEN RUN THE ROLLBACK AGAIN'. Each command is printed alone on its own line, then 'It prints the line "  KEY = 0" once it has saved; without that line take nothing as saved' (8999-9003, 9126-9129).
- pb_para's per-command wording from a host sha256 of the installed file against PIN_SHA256S and PREV_CHANGED_SHA256S: 'runs', 'is refused (unmanaged)', 'may be refused'. The refusal sentence and §T.10's known-limit repair (the owner's authorised edit of kyc_config.json) appear only beside a command not worded as running (9111, 9126-9130).
- P3B_PIN=""; P3B_WHY before stage A's mode case (12371), which is harmless under set -u. Only its comment changes.
- lk_ao keeping LK_AO_LINE for the summary's paragraph; R7's RB ok line ('the rollback runs no switch tool, no set_config and no off-hook, writes no key, and removes no migration'); the --clear-switches text 'this script writes no setting, nor does its rollback' — re-pointed from root docs/76 §T.7 to root docs/77 §QF.15.

**Must change.**
- Re-anchor the whole part on 5.18.107's text. The block to replace runs from `# ── 5.18.107: the rollback writes nothing; §K's drain before it` (deploy-5.18.107.sh:8838) to Part V's header (9143). RB_FUNCS becomes the set 5.18.107 defines: rb_switch, rb_drain, rb_bd_say, rb_bd_ids, rb_bd_zero, rb_bd_staff, rb_kq, owner_cmds, rb_x_say, rb_pre107, rb107, pb_tool, pb_word, pb_ready, pb_para. Re-point every identity: bf29cbd, 5.18.106, RB107, rb_pre107, rb107 and root docs/76 §T.7 become 771a3c1, 5.18.107, RB108, rb_pre108, rb108 and root docs/77 §QF.15. That covers the block header, rbc, the V1 comment (13938-13949), R7's header (12038), cih_main's comment (3193), lkrows, lm_rb1, --clear-switches and PUTBACK_HAZARD's comment (12333-12338).
  - Why: As §T.1 did, 5.18.107's edits are not re-run. Their anchors (RB_HEAD, the fifteen 5.18.106 functions) no longer exist in the source. The new driver derives from deploy-5.18.107.sh as committed.
  - Evidence: partR.py:22-25 and 287-293 assert RB_HEAD and the fifteen 5.18.106 functions. deploy-5.18.107.sh:8838-9141 holds 5.18.107's block.
- Replace the UNCHANGED_RUN assertion (partR.py:26, 263-265). It raises when cron/followup_run.php or lib/FollowUpPolicy.php is in the delta, and 5.18.108 changes both. The header's claim that the release 'changes neither approval nor the run' (deploy-5.18.107.sh:8841-8843) must not be carried. Assert instead that the pin's change to the run is gated on the full switch. With $ownOnly false, FollowUpPolicy::threadText returns the old implode, and followup_run passes FeeProducts::fullOn.
  - Why: The assertion would make the driver exit non-zero. Its premise (AS-RB1's hazard) stays retired: the target 771a3c1 carries F5, and its four files are bf29cbd's, as asserted at 5.18.107.
  - Evidence: delta108.txt: 'M cron/followup_run.php' and 'M lib/FollowUpPolicy.php'. pin:dishnet-hybrid-sudan/lib/FollowUpPolicy.php:47 (the off branch is the old join). pin:dishnet-hybrid-sudan/cron/followup_run.php:42 and :131.
- Replace the Git assertions in partR.py:266-284. TOOLS4 in the delta, lib/BurstMerge.php added, the pin's tool requiring BurstMerge in burst-drain, bf29cbd's tool not knowing burst-drain, and bf29cbd's set_config not managing K are all false at 5.18.108. New assertions:
- tools/set_config.php is in the delta.
- 771a3c1's set_config has neither 'quote_fees_enabled' nor 'connection_quote_full_enabled', and refuses unknown keys, --clear included.
- The pin's set_config manages both keys.
- The pin's set_config refuses quote_fees_enabled off while connection_quote_full_enabled reads on.
  - Why: The wording 'is refused (unmanaged)' for the base, and the printed reverse order, must rest on Git, as 5.18.107's did.
  - Evidence: Only tools/set_config.php differs among the seven files compared (git rev-parse 771a3c1 vs pin). Byte-identical: lib/BurstMerge.php, lib/SalesFollowupLadder.php, tools/sales_followup.php, lib/PluginConfig.php, lib/FollowUpService.php, cron/followup_close.php. 771a3c1:dishnet-hybrid-sudan/tools/set_config.php:387-394 ('is not one of the settings this tool manages'). pin tools/set_config.php:161 and :164 ($FLAGS), :575-584 (the order refusals).
- Narrow pb_tool and pb_para's tools reading to tools/set_config.php alone. Drop lib/SalesFollowupLadder.php, tools/sales_followup.php and lib/BurstMerge.php, and drop the 'absent' branch.
  - Why: PIN_SHA256S is exactly the delta, and PREV_CHANGED_SHA256S lists only the files the release changes. The three files are not in 5.18.108's delta, so p and b are both empty and pb_tool would print 'neither (an edit by hand)' on a healthy tree. Only set_config decides the remaining commands; the pin's set_config requires no new lib for a switch.
  - Evidence: deploy-5.18.107.sh:1394-1397 (PIN_SHA256S is 'the delta, exactly'), :9081-9083 (the p/b lookup). pin tools/set_config.php requires (lines 25-671) include no FeeProducts.
- Change the key list of the off-command loops in rb_pre and pb_para. 5.18.107 loops over quoted_no_prices_enabled and connection_quote_enabled. 5.18.108 loops over connection_quote_full_enabled first, then quote_fees_enabled:
- Print each when the run's LK reading reads it on or cannot read it.
- Put a line of text between the two (never a two-line copy).
- Beside the second, say it is refused, with nothing saved, until the first has saved.
- Keep 'K' and 'Q' out of every rollback text.
  - Why: K and Q are on in production. They are 771a3c1's own switches, read by it exactly as the pin reads them, and the rollback keeps them. Carried as they are, the loop would tell the operator to turn K and Q off before every 5.18.108 rollback, and the summary's paragraph would print their off commands. The record shows the paragraph doing exactly that once they were on.
  - Evidence: deploy-5.18.107.sh:8995-9005 and 9121-9131. docs/07-change-control.md:17348 (K on), 17374 (Q on), 17401 (all on), 17358 and 17382 ('The rollback paragraph now carries K's and Q's switch-offs'). pin tools/set_config.php:580-583.
- rb_pre's item 6, the settings text: compare against v10 (sha256 prefix fb5bf654fb7f, the partSA constant), not v9. v10 reads 'v10 is 5.18.107's own — nothing to restore'. Any other text is a note. Never print a command that writes bot_custom_instructions.
  - Why: Since 30 Nov 23:38:42 UTC the live text is v10, which 5.18.107's K and Q rely on. Carried, item 6 would fire on every 5.18.108 rollback and advise the v9-restore. That removes the text 5.18.107's live Q needs.
  - Evidence: deploy-5.18.107.sh:9007-9009 ('if it is v10, run the v9-restore … before the rollback'). partR.py:174-178. docs/07-change-control.md:17369-17373 (v10 saved, fb5bf654fb7f). docs77-draft §QF.7.2 (line 1136): 'v10 already defers to the block … no new settings text is needed'.
- V1's headline, its verified stop and its comment.
- Headline: 'Every switch kept: K, Q and W.1 on, 5.18.107's own; quote_fees_enabled and connection_quote_full_enabled read off since stage A (NS-G1/NS-B1 as re-pointed): this run placed no Part QF quotation'.
- Drop BD_A from the headline.
- Drop $(rb_bd_staff "${RB_DRAIN…}") from the verified stop.
  - Why: 'ai_burst_merge_enabled read off since stage A … this run wrote no mark' is false for 5.18.108: W.1 is on in production and stays on through the deploy. The drain clause rests on '5.18.106 cannot drain'.
  - Evidence: deploy-5.18.107.sh:13938-13949 (comment), :13950 (headline and BD_A), :13955 (stop). docs/07-change-control.md:17396-17400 (W.1 on, 1 Dec 07:00:06 UTC).
- The ROLLBACK prompt's RB_PRE_SAY and its default. Today: 'ai_burst_merge_enabled not read; no drain reading'. New: the two new switches as LK-RB0 read them (on, off or not read), and 'K, Q and W.1 kept on'.
  - Why: With the drain gone, the prompt has to state the readings that still matter to this rollback.
  - Evidence: deploy-5.18.107.sh:13909, :8980.
- RB-X: rb_x_say and the rbn mode's nai= and nalert=.
  - Why: With $BASELINE_VERSION = 5.18.107, 'no 5.18.107 file reads the list' and '5.18.107's event processor acks a queued alert as unknown' are both false: 092 and the nine classes are 771a3c1's own. Retire RB-X, or repurpose rbn (see add).
  - Evidence: deploy-5.18.107.sh:8928-8932, 7322-7327, 9012-9013, 9062-9063.
- Rewrite the four 'what stays / what comes back' texts for 5.18.108: the rollback-mode note (12897), RB's last note (15880), the summary's 'what it means' (15996) and the summary's rollback paragraph (16269-16300). Drop from them:
- 092 'absent at this rollback's stage A … the first boot after the put-back applies it';
- 'the nine classes and $MIG107_LAST';
- 'no $BASELINE_VERSION file reads it (RB-X)';
- §K's two commands first;
- 'it reads ai_burst_merge_enabled and the drain again, K's and Q's switches'.
  - Why: 092 is applied in production, and 771a3c1 carries it; 5.18.108 adds no migration. The three added classes are FeeProducts, PaymentClaim and QuoteYes. The 5.18.107 lists would describe a rollback to 5.18.106.
  - Evidence: docs/07-change-control.md:17294-17297 (092 applied, ledger 88). delta108.txt: 11 A (3 lib + 8 tests), 35 M. deploy-5.18.107.sh:12897, 15880, 15996, 16269-16300.
- The RB section's counts and comments (partR.py:477-497) become '35 changed, N kept; the 11 added files left on disk: three classes nothing in 771a3c1 requires (FeeProducts, PaymentClaim, QuoteYes) and eight tests'. Compute them from partA's lists as before, with no migration named.
  - Why: The text carried is 5.18.107's: 'nine classes … 092 and its tests' and MIG107_LAST.
  - Evidence: partR.py:481-497. delta108.txt.
- R7's header (deploy-5.18.107.sh:12038) becomes '5.18.108 adds no migration; a rollback writes nothing'. This conflicts with partZ's ban on 'adds no migration' (root docs/76 §T.8) and with partR.py:656-657's guard. Lift both for 5.18.108, in the same change.
  - Why: For 5.18.108 the phrase is true again. 092 was 5.18.107's.
  - Evidence: deploy-5.18.107.sh:12038. docs/76 §T.8 partZ list. partR.py:656-657.
- pb_para's opening and its per-site sentences.
- Drop 'root docs/76 §K's two commands … each logging itself in /root/dnb-sales'.
- deploy and v1: 'NS-G1 and NS-B1 read all three switches off before the copy' becomes 'read quote_fees_enabled and connection_quote_full_enabled off before the copy; K, Q and W.1 are on and kept'.
- rb names rb_pre108.
  - Why: K, Q and W are on in production. The drain commands are gone.
  - Evidence: deploy-5.18.107.sh:9112, 9136-9140.
- Wording defect from the 30 Nov record: every sentence printed beside a set_config command names the folder LOGW writes, $OUT = /root/dnb-5.18.108, never /root/dnb-sales. In partR's text that covers the new off commands in rb_pre108 and pb_para, and the sentence replacing 8992's 'each command logs itself in /root/dnb-sales'.
  - Why: The record lists it for the next release's script: '"Your steps" says each step logs in /root/dnb-sales; K's and Q's commands log in /root/dnb-5.18.107'. /root/dnb-sales is the wrapper's folder only.
  - Evidence: docs/07-change-control.md:17327. deploy-5.18.107.sh:784 (OUT), 1705 (LOGW writes $OUT), 8992, 9112. scripts/sales-followup.sh:44 (LOG_DIR /root/dnb-sales).
- Re-base partR's result checks (partR.py:628-663) for 5.18.108:
- rb_pre108 and rb108 each defined and called once.
- None left of RBSW_PHP, rb_switch, rb_drain, rb_bd_*, RB_DRAIN, pb_ready or rb_x_say.
- Neither 'burst-drain' nor 'ai_burst_merge_enabled' in a rollback text.
- No quoted_no_prices_enabled or connection_quote_enabled off command anywhere.
- The full-then-fees off pair exactly at its sites, in that order.
- RB107, rb_pre107 and rb107 only in a history line.
  - Why: The 5.18.107 checks name retired things: pb_ready called four times, b1/b2 = rb_drain ids, the followup_auto_send history line, and the AS-RB/RB106 strays.
  - Evidence: partR.py:640-662.

**Retires.**
- §K's drain before a rollback, entirely:
- RBSW_PHP, rb_switch, rb_drain, rb_bd_say, rb_bd_ids, rb_bd_zero and rb_bd_staff;
- rb_pre107's items 1-4: the switch reading, the drain on a copy, the 125-s wait, the capitals with BD_OFF_CMD and BD_DRAIN_CMD, §K's rule and way out, and '5.18.106'S TOOLS CANNOT TURN ai_burst_merge_enabled OFF'.
  - Why: The premise ended: 5.18.106's tool could not drain and its worker could not gather the marks. The rollback target 771a3c1 runs identical W.1 code, so marks written under 5.18.108 are gathered by 5.18.107's worker, and W.1 stays on through the rollback.
  - Evidence: deploy-5.18.107.sh:8857-8908, 8968-8993. Byte-identical at 771a3c1 and the pin: lib/BurstMerge.php, lib/SalesFollowupLadder.php, tools/sales_followup.php, lib/PluginConfig.php. workers/AiReplyWorker.php: the BurstMerge region is 771a3c1:1784-1920, and the pin's hunks (@@ -1713, -1723, -2416…) miss it. docs/07:17396 (W.1 on).
- rb107's drain: RB_DRAIN="$(rb_drain ids)" and the note 'RB107 $(rb_bd_staff …)'. Also V1's BD_A clause and the rb_bd_staff in its stop, and the summary's 'what it means' drain clause.
  - Why: Nothing is left for staff that 5.18.107 cannot drain.
  - Evidence: deploy-5.18.107.sh:9065-9066, 13950, 13955, 15996.
- pb_ready, its four calls, and PB_SW/PB_BD/PB_AT. From pb_para: the switch-off and drain lines, §K's rule and way out, 'Read at …: switch …; the drain …. One reading, not a drain.', and the pin-not-staged reading.
  - Why: pb_ready existed only to take the drain's copy in the main shell. pb_para's remaining readings (sha256 on the host, the LK variables) need no main-shell reading. It also removes one 64M qf_copy of the book per summary.
  - Evidence: deploy-5.18.107.sh:9090-9096, 9113-9119, 9132-9135, 13901, 13916, 13956, 16271.
- K's and Q's off commands at the rollback: rb_pre item 5 and pb_para for quoted_no_prices_enabled and connection_quote_enabled.
  - Why: These are 771a3c1's own switches, on in production and kept by the rollback. 771a3c1's set_config manages both, so nothing is left unwritable.
  - Evidence: deploy-5.18.107.sh:8995-9005, 9121-9131. 771a3c1:tools/set_config.php manages both (partR.py:282-284 asserted it for the pin that is now the base).
- RB-X: rb_x_say, and the rbn mode's wa_no_ai/wa.no_ai_alert counts with 'what 5.18.106 does'.
  - Why: 771a3c1 reads the list and processes the alert.
  - Evidence: deploy-5.18.107.sh:8928-8932, 7322-7327.
- 5.18.107's 'what comes back' list: AI replies to listed numbers; "Nothing is added on top."; rule 8; no office line; the KB menu link; no two-prices warning; F-1/F-7/F-8/F-11's defects. Also the 092 first-boot clause.
  - Why: All of these are 5.18.107's changes, and they stay under a rollback to 5.18.107.
  - Evidence: deploy-5.18.107.sh:12897, 15880.
- The Git assertions partR.py:263-284 (UNCHANGED_RUN, TOOLS4, BurstMerge added, the pin's tool requiring BurstMerge, bf29cbd's tool, bf29cbd's ladder and set_config, bf29cbd managing K).
  - Why: They describe 5.18.106 → 5.18.107. Their replacements are in must_change and add.
  - Evidence: partR.py:263-284. delta108.txt.

**Added.**
- DECISION — before a rollback (typed --rollback, or a put-back by hand), the owner switches Part QF's two switches off, and only those. The order is connection_quote_full_enabled 0, then quote_fees_enabled 0, using 5.18.108's own set_config while 5.18.108 serves. Each command alone, with a line of text between them, each with its own log in /root/dnb-5.18.108.
- rb_pre108 prints them in capitals when LK-RB0 reads either switch on, or cannot read it. pb_para does the same on the run's latest LK reading, worded from the tools reading.
- The script never runs them and never refuses the rollback (TD6/TD7 carried).
- K, Q and W.1 are not switched off: they are 5.18.107's own and stay on.
- No §K drain.
- V1 needs none of this: the two switches read off from stage A to the copy.
  - Why: 1. After the rollback no installed tool can turn either key off. 771a3c1's set_config refuses any key outside its list, --clear included. The only repair is the owner's hand edit of <data>/kyc_config.json, §T.10's known limit.
2. Left on, a later --redeploy of 5.18.108 has two outcomes. If NS-G1 judges the new switches, it refuses until that repair. If it does not, the full layout and the YES hand-overs go live at the copy, before --after-only has PASSED and outside §QF.16's session, whose uCRM steps 3–5 may have been undone meanwhile.
3. It costs nothing. With both switches off, the code is 5.18.107 byte for byte except the archived-plan skip, so the rollback changes only that skip. For a Part QF fault, the switch-off alone is the remedy.
4. Reverse order is forced: the pin's set_config refuses quote_fees_enabled off while connection_quote_full_enabled reads on.
5. The three new settings (connection_quote_yes_hours, _reply, _reply_unsure) need no step. They are read only under the full switch, and are inert under 771a3c1 and under the pin with the switch off. They are said as 'stays, not writable by 5.18.107's set_config'.
- Git assertions that the retirement of the drain rests on:
- lib/BurstMerge.php, lib/SalesFollowupLadder.php, tools/sales_followup.php and lib/PluginConfig.php are byte-identical at 771a3c1 and the pin.
- workers/AiReplyWorker.php's lines naming BurstMerge are identical in both.
- The pin's FollowUpPolicy::threadText off branch is the old implode.
  - Why: Each claim the design relies on ('W.1 code identical, no drain needed'; 'both off is 5.18.107 byte for byte') should be asserted from Git, never typed.
- A note in rb_pre108 and rb108 (rbn repurposed, read-only on the live book, ids only): the open YES windows.
- What it counts: assistant messages whose metadata holds `cq`, created within connection_quote_yes_hours (72 by default).
- What it lists: their conversation ids, for staff.
- Wording: 'under 5.18.107 a YES to these is answered by the model and handed to no one'. A control of 0 is said, never 'nothing waits'.
  - Why: This is the analogue of the marks nobody gathers. The YES check (QuoteYes/PaymentClaim) exists only at the pin. Switching off before the rollback does not close these windows either. Evidence: pin AiReplyWorker.php:2815-2833 (replyMeta stores cq); SAFETY.md 5.18.108 'YES and payment (both switches on …)'.
- A note on Part QF's texts in rb_pre108, read through the pin's PluginConfig::read, one word per key, never a value (RBSW_PHP's pattern, reused):
- whether ai_fact_kit_taxes and ai_fact_prices still read as QF-O12's interim sentence (sha256 prefix bd5a8cbf75be);
- if they hold §QF.8.2's switch-on texts, or the two Knowledge Base rows were edited, put §QF.16 step 1's copy back.
Recommended before the rollback, possible after it: 771a3c1's set_config manages both keys, and 5.18.107 has the KB screen (W.5). The script prints no command that writes them.
  - Why: Under 5.18.107, the switch-on texts name a Regulatory Fee and monthly Support Charges that the 5.18.107 block's totals leave out, and its HARDWARE list shows Support Charges as one-time. These are §QF.8.2's own 'Why not now (R6)' reasons. Evidence: docs77-draft.md §QF.8.2 (lines ~1217-1262); docs/07-change-control.md:17423-17428 (interim sentence bd5a8cbf75be); qf16.md 'Switching off … then the three texts and the two Knowledge Base rows from step 1's copy'.
- New 'what comes back' items, in the rollback-mode note, RB's last note and the summary:
- Archived plans return to the assistant's plan list and the website feed. After §QF.16 step 3c, that is the two '– existing customers' plans at their old prices, if uCRM returns them.
- The follow-up scan reads whole threads again. A thread holding a full-layout block (QuoteTaxLine::TEXT names 'UCC'; 'ucc' is an escalation word) closes its enquiry follow-up as 'escalated', and closes are permanent; switching off does not prevent it.
- Both fee products under HARDWARE as one-time.
- The staff summary counting Support Charges in One-time (D2).
- The 5.18.107 Part Q layout, with no fee line or Reply YES.
- No YES or payment hand-over.
- The feed's inactive-plan skip is gone.
What stays:
- the two switches and three settings (inert, not writable by 771a3c1);
- FeeProducts, PaymentClaim and QuoteYes on disk;
- cq/own_len metadata;
- hand-overs already sent;
- the uCRM surcharge, plans and archives as the owner left them (no script writes uCRM);
- K, Q, W.1, the list, 092 and v10, all 5.18.107's own.
  - Why: Evidence: pin PublicPriceFeed.php:39; pin FeeProducts.php:67; qf16.md step 3c; QuoteTaxLine.php:27; 771a3c1 EmailReplyPolicy.php:113; pin FollowUpPolicy.php:47; SAFETY.md 5.18.108 (D2 and the HARDWARE defect end only under quote_fees_enabled); docs77-draft line 253 ('the follow-up's scan must not read this block').
- rb108 after the put-back: read the two new switches through LK-RB1 with rb_kq. If either reads on, say in capitals that 771a3c1's set_config cannot turn it off ('is not one of the settings this tool manages'), and name the known-limit repair. Never a FAIL of its own.
  - Why: It records the TD7 case when the owner typed ROLLBACK past rb_pre108's capitals.
- The summary's rollback paragraph, from 5.18.107's last PASSED --after-only:
- Say first that a fault in Part QF (quotation, fees, YES) is remedied by the switch-off alone, in reverse order. Both off is 5.18.107 except the archived skip.
- Then, where LK-AO reads either switch on or cannot read it, print the off pair, each alone with text between.
- Then the rollback command.
- Then pb_para and PUTBACK_CMD.
  - Why: SAFETY.md rule 4 makes the switch-off nearly equivalent to the rollback. Offering it first avoids an unneeded code rollback. The deploy and the rollback are never in one block (CLAUDE.md 'Always'; root docs/44 §16.9).

**Open (answered by §QF.15.3).**
- Does 5.18.108's NS-G1 (partNS), at stage A and on --redeploy, refuse while quote_fees_enabled or connection_quote_full_enabled reads on? Are K, Q and W.1 taken out of the ns= set, or kept as 'expected on'? Two things depend on the answer: the capitals sentence ('a redeploy refuses while it reads on' vs 'a redeploy would put it in force at the copy'), and whether rb_kq/nsctl cover the new keys.
- Which command restores §QF.16 step 1's copy of ai_fact_kit_taxes, ai_fact_prices and the two KB rows? None exists. scripts/tax-wording-restore.sh restores the pre-11 Dec values that carry 'UCC' (its header, lines 3-10), which is the wrong target for a rollback or a switch-off.
- Should rb_pre108 read uCRM for plans marked archived (a GET; only in --rollback, never in V1) and list their ids? N-QF13 has not yet established whether uCRM returns an `archived` flag at all, or in what form.
- Is the open-YES-window count wanted? Should it use connection_quote_yes_hours as set, or a fixed 72 h? Should the same count also be printed beside the switch-off in the owner's steps (partH)?
- Should the rollback paragraph say that rolling back further to 5.18.106 is deploy-5.18.107.sh --rollback, with its own §K: W.1 off, the drain, and K and Q off (docs/07:17399-17400)?
- After V1's automatic rollback, the archived-plan skip ends, and any plan already archived when the deploy ran returns to the list. Is a note enough?
- rb_pre item 6 needs partSA's v10 constant (fb5bf654fb7f) and an 'sa' reader keyed on it. Which part owns the constant?

## partDV (the named display variables: BD_OFF_CMD, BD_DRAIN_CMD, W1_ON_CMD, K_/Q_ ON/OFF_CMD)

**What it did for 5.18.107.** It introduced §T.8's named display variables. DISPLAY_VARS is the same list keepcheck107 reads for K1 and K5.
- BD_OFF_CMD, BD_DRAIN_CMD and W1_ON_CMD are assigned once at the top level, after QF_WRAPPER (deploy-5.18.107.sh:7336-7343).
- owner_cmds replaced partR's printf helper owner_set_cmd. It assigns K_OFF_CMD, Q_OFF_CMD, K_ON_CMD and Q_ON_CMD (set_config as the book's owner on the live data folder, output cut at '  AI SETTINGS', its own LOGW log). It assigns them only when DB_OWNER and PDD_IN are known (8915-8926), and returns 1 otherwise.
- The variables are wired into rb_pre107 (8988-9001) and pb_para (9113-9127): switch-off and drain with a line of text between, and the K/Q case. The summary's rollback paragraph prints them too (16277-16279).
- 'if owner_cmds; then' is the condition at both sites, and the no-command text names the data folder.
- Asserted: each variable assigned once; BD_OFF 3, BD_DRAIN 3, K_OFF 2 and Q_OFF 2 expansions before partH; exactly two owner_cmds conditions (partDV.py:92-108).

**Carried unchanged.**
- The mechanism: one variable per new printed command, assigned exactly once, expanded only as echo/printf arguments. Never a command word, never in eval, sh -c or bash -c. One shared list, and keepcheck's K1/K5 read the same list (keepcheck107.py:26, 812-813).
- owner_cmds' guard and form: `[ -n "${DB_OWNER:-}" ] && [ -n "${PDD_IN:-}" ] || return 1`, then `docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key K --value V 2>&1 | sed '/^  AI SETTINGS\$/,\$d' $(LOGW setoff|seton-K)`. The pin's set_config still prints the '  AI SETTINGS' heading (pin tools/set_config.php:310) and the '  key = value' saved line (:749), so the cut and the 'It prints the line' sentence hold.
- The no-command text when owner_cmds returns 1: 'the owner of plugin.sqlite3 or the data folder is not known'.
- The rule that a line of text stands between any two commands printed together, so two pasted lines are never one copy (docs/76 §T.14 'Switch-off, then drain').

**Must change.**
- DISPLAY_VARS and owner_cmds' assignments. Replace K_OFF_CMD, Q_OFF_CMD, K_ON_CMD and Q_ON_CMD with four new set_config variables for the two switches (names to decide):
- e.g. QF_FULL_OFF_CMD (connection_quote_full_enabled --value 0);
- QF_FEES_OFF_CMD (quote_fees_enabled --value 0);
- QF_FEES_ON_CMD and QF_FULL_ON_CMD (--value 1).
Log labels: setoff-/seton-<key>.
In the same change, re-point keepcheck107's own copies, or k5 refuses: DISPLAY_VARS, DV_RHS, DV_OWNER, the K5 weakened copies built on K_OFF_CMD and BD_OFF_CMD, and K1's act clauses for ai_burst_merge_enabled, which become act clauses for the two new keys.
  - Why: K and Q are on in production and are kept through a 5.18.108 rollback, and their switch-on is done. The commands 5.18.108 prints are the two new switches' off pair (the rollback) and on pair (§QF.16 step 6).
  - Evidence: partDV.py:9, 22-35. keepcheck107.py:26, 641-644, 801-807, 812-813, 1155-1306. docs/07-change-control.md:17348, 17374. qf16.md step 6. pin tools/set_config.php:161, 164.
- Order and separation of the new commands:
- the off pair always printed full then fees, the on pair fees then full;
- never adjacent without a line of text between them;
- the second of each pair said to be refused, with nothing saved, until the first has saved.
  - Why: The pin's set_config enforces that order. Pasted together, the second line would run whether the first saved or not.
  - Evidence: pin tools/set_config.php:575-584 ('Not yet: quote_fees_enabled is off…', 'Not yet: connection_quote_full_enabled is on. Switch it off first'). CLAUDE.md 'Always'.
- Every comment and printed sentence beside an owner_cmds variable names the folder LOGW writes, $OUT (/root/dnb-5.18.108), never /root/dnb-sales. This applies to owner_cmds' comment, rb_pre108, pb_para, the summary and partH's owner steps.
  - Why: This is the 30 Nov record's wording defect for the next release's script. The set_config commands log through LOGW into $OUT; only the wrapper logs in /root/dnb-sales.
  - Evidence: docs/07-change-control.md:17327. deploy-5.18.107.sh:784, 1705. scripts/sales-followup.sh:44.
- Re-base the result assertions (partDV.py:92-108):
- each new variable assigned once;
- the off pair expanded exactly at rb_pre108, at pb_para, and in the summary's rollback paragraph if it prints them directly;
- the on pair only at partH's step;
- 'if owner_cmds; then' counted at the new sites;
- none of BD_OFF_CMD, BD_DRAIN_CMD, W1_ON_CMD, K_* or Q_* remains assigned or expanded.
  - Why: The 5.18.107 counts (BD_OFF 3, BD_DRAIN 3, K_OFF 2, Q_OFF 2) and the owner_set_cmd-gone checks describe the 5.18.106 → 5.18.107 transformation.
  - Evidence: partDV.py:92-108.
- partDV's anchors. OLD_OSC_HEAD and OLD_OSC_FN (owner_set_cmd), the literal 'cd $REPO && bash $QF_WRAPPER set ai_burst_merge_enabled 0' lines and the 'if [ -n "$DB_OWNER" ]' condition are no longer in the source. The new driver anchors on 5.18.107's TOP block (7336-7343) and owner_cmds (8915-8926).
  - Why: The derivation starts from deploy-5.18.107.sh as committed.
  - Evidence: partDV.py:37-41, 46-90. deploy-5.18.107.sh:7336-7343, 8915-8926.

**Retires.**
- BD_OFF_CMD and BD_DRAIN_CMD, with their three print sites each: rb_pre107, pb_para and the summary.
  - Why: No §K drain is needed before a rollback to 771a3c1, whose W.1 code is identical, and W.1 stays on.
  - Evidence: deploy-5.18.107.sh:7341-7342, 8988-8990, 9113-9114, 16277-16279. lib/BurstMerge.php, lib/SalesFollowupLadder.php and tools/sales_followup.php are byte-identical at 771a3c1 and the pin.
- W1_ON_CMD (§T.9's owner step 3).
  - Why: W.1 has been on in production since 1 Dec 07:00:06 UTC. Nothing in 5.18.108 asks for it again.
  - Evidence: deploy-5.18.107.sh:7343, 16246. docs/07-change-control.md:17396-17405.
- K_OFF_CMD, Q_OFF_CMD, K_ON_CMD and Q_ON_CMD.
  - Why: K and Q are on and kept through a 5.18.108 rollback, so the off commands would tell the operator to undo 5.18.107's own state. The on commands were 5.18.107's owner steps 1 and 2, which are done.
  - Evidence: deploy-5.18.107.sh:8922-8925, 9001, 9127, 16223, 16237. docs/07-change-control.md:17348, 17374, 17401.
- The TOP block of top-level wrapper display variables, including its comment.
  - Why: 5.18.108 prints no new wrapper command. Its owner steps and its rollback commands are all set_config commands, which owner_cmds assigns.
  - Evidence: deploy-5.18.107.sh:7336-7343. qf16.md steps 6 and 'Switching off'.

**Added.**
- The four new display variables, each assigned once in owner_cmds:
- the off pair: connection_quote_full_enabled 0, then quote_fees_enabled 0. Printed by rb_pre108, pb_para and the summary's rollback paragraph when the LK reading reads either switch on or cannot read it.
- the on pair: quote_fees_enabled 1, then connection_quote_full_enabled 1. Printed by partH after a PASSED --after-only, as §QF.16 step 6.
  - Why: §T.8's rule: one named display variable per new printed command, judged by K1 and K5.
- K1's act clause, re-aimed: outside display text there is no `--key quote_fees_enabled` or `--key connection_quote_full_enabled` to set_config.php, and neither key is in a saveOverrides or writeKycFile argument. Add weakened copies for each.
  - Why: These are now the switches the script asks the owner to write. K5's generic writer detector already catches any set_config run, but the 5.18.107 act clause guards only ai_burst_merge_enabled (keepcheck107.py:641-643).

**Open (answered by §QF.15.3).**
- The new variable names (QF_FULL_OFF_CMD and the rest, or another scheme).
- Should partH print the on pair at all after a PASSED --after-only? §QF.16 steps 1–5 (keep a copy, the surcharge, the plan operation, the billing check, QF-CK3) are uCRM acts the script cannot judge. If it does print them, gated on what: LK-AO reading both off; full printed only after fees reads on?
- Should the three new settings get display variables? The design says no: they are optional, inert while the full switch is off, and their defaults are used.
- Should the texts of §QF.16 step 7, and their restore from step 1's copy, be printed commands (display variables)? Or should they stay outside the script, as the v10 save and the v9-restore did?

## partT (wip/derive-5.18.107/partT.py) — the carried texts and stale-text fixes

**What it did for 5.18.107.** Abbreviations used below: S107:n = scripts/deploy-5.18.107.sh line n; pT:n = partT.py line n; B108 = the worktree the build worktree at d21925f (46 files against 771a3c1, the same 46 as delta108.txt); D07:n = docs/07-change-control.md line n. For 5.18.107, partT moved every carried comment and printed text that named 5.18.105, 5.18.106 or 7835906 as the live release, the release being deployed or the rollback target on to 5.18.106, 5.18.107 and bf29cbd. It made about 50 asserted (old, new, count 1) substitutions (the E list, pT:123-294) and rewrote two comment blocks with lines_between: BR1's and Q-G1's (pT:296-336). Before any edit it read every fact a new text states off Git (pT:63-121): the manifest versions; 40 added (30 tests, 9 lib classes and 092), 75 changed and 416 kept; KEPT_NAMED kept and the same at bf29cbd and the pin; CHANGED_NAMED in the delta; no Cashbook, cash or bank file; public.php's hunks only in $_tabFiles/$_tabPerms; navigation.php's bank block byte for byte; no bank line in the changes to public.php, navigation.php or set_config.php; 092 names no bank table; KycService, UcrmQuoteLines and KycCrmSync never reach QuoteTaxLine; PERSONA_PHP builds no rule 8, quotation or turn. Afterwards it asserted that the body (from `set -uo pipefail` to the summary marker) holds none of about 45 old phrases and each of 7 new ones (pT:338-357). Its rule: comments and printed words only, never a check, a variable or logic.

**Carried unchanged.**
- The method: an E list of asserted (old, new, 1) substitutions plus lines_between for the BR1 and Q-G1 blocks. Every fact a new text states is read off Git first, and the body is then checked for the forbidden and required phrases between the header's end and the summary marker (pT:123-357). The anchors become 5.18.107's committed texts; partT's 5.18.107 edits are not re-run (the §T.1 rule).
- The manifest version check (pT:65-68), with the pair re-pointed to (771a3c1 → 5.18.107, pin → 5.18.108).
- The rule that no Cashbook, cash or bank file changes (pT:86-87). It still holds: no non-test file in B108's delta matches ashbook|cash|[Bb]ank.
- navigation.php's bank block byte for byte (pT:99-100), and no bank line in set_config.php's change (pT:101-105). navigation.php is not in delta108, and B108's set_config hunks hold 0 bank lines.
- PERSONA_PHP calls no setTopicRule and sets no 'quotation' or 'turn' (pT:113-121). This still holds at 5.18.108.
- History clauses that stay true word for word: '5.18.103, 5.18.104 and 5.18.107 change navigation.php outside its block' (BK3); '5.18.106's claim-switch refusal retired (root docs/76 §T.4, TD1)' at QF-G1 and at LK-B1; the 5.18.98 R7 history sentence.
- KEPT_NAMED members still kept at 5.18.108: KycService, UcrmQuoteLines, KycCrmSync, QuotationService, cron_quote_wa.php, SalesNumbersAdmin, CashbookService, tools/cash_in_hand.php, UcrmCatalogue, QuoteAgentCopy, api_cron_debug, api_products_admin, applications.php, send_quote.php, QuoteOrganization, UcrmClientTarget, UcrmLeadSync, PluginQuotePdf, profiles/uganda.json, TenantProfile, QuotePdfSource, UcrmQuoteLinks, StaffJobsGate, MigrationRunner and SalesFollowupChecks. None is in delta108.
- The ban on 'reached by nothing', 'read by nothing' and 'writes nothing to the book' in the body (pT:352).

**Must change.**
- The counts and the shape of the added files (pT:34-35, 75-81): (40, 75, 416), N_TESTS 30, N_LIBS 9 and MIG = migrations/092_wa_no_ai.sql become 11 added (8 tests, 3 lib classes — lib/FeeProducts.php, lib/QuoteYes.php, lib/PaymentClaim.php — and NO migration: assert migs == []), 35 changed, and kept = (5.18.107's 416 kept ∪ its 115 pinned) − the 35 changed = 408 + 90 = 498.
  - Why: Carried as they are, the counts refuse every 5.18.108 pin. 5.18.108 adds no migration.
  - Evidence: delta108.txt: 35 M + 11 A. Classified here against S107's own PREV_KEPT_SHA256S, PIN_SHA256S and PREV_CHANGED_SHA256S: 8 of the 35 are in the 416 (cron/followup_run.php, lib/AlertService.php, lib/FollowUpPolicy.php, lib/Handover.php, lib/PublicPriceFeed.php, prices.php, shop.php, webhook.php); 25 are in the 115; 2 are in neither (tests/test_shop_part1.php, tools/followup_doctor.php). 498 is measured on B108 HEAD d21925f, not on the release commit: re-read it there and refuse a difference.
- KEPT_NAMED and CHANGED_NAMED (pT:22-33). webhook.php, lib/PublicPriceFeed.php, prices.php and shop.php move from kept to changed. public.php, includes/navigation.php, tabs/sales/kyc_form.php, tabs/sales/ucrm_catalogue.php, lib/QuoteTaxLine.php, lib/SalesFollowupLadder.php and tools/sales_followup.php move from changed to kept. tools/set_config.php, lib/DishNetAiBrain.php and lib/BrainContext.php stay among the changed.
  - Why: Each list is asserted against the delta. Carried, both raise on the first file.
  - Evidence: delta108.txt (M webhook.php, lib/PublicPriceFeed.php, prices.php, shop.php; none of public.php, navigation.php, kyc_form.php, ucrm_catalogue.php, QuoteTaxLine.php, the ladder or its tool).
- public.php's rule that every hunk is in $_tabFiles/$_tabPerms (pT:94-98) becomes: public.php is byte for byte the same at 771a3c1 and the pin.
  - Why: `if not hunks or …` raises when public.php does not change, which is the 5.18.108 case.
  - Evidence: pT:97; delta108.txt has no public.php.
- The QuoteTaxLine reach check (pT:108-110) becomes: KycService.php, UcrmQuoteLines.php and KycCrmSync.php name none of FeeProducts, QuoteYes or PaymentClaim. QC-RB2's texts rest on this.
  - Why: The web-direct path is handled alike only if those three files reach none of 5.18.108's new classes.
  - Evidence: Measured at B108 HEAD: 0 matches in each of the three files.
- PERSONA's DF-1 comment (pT:131-136, the text above S107's PERSONA_PHP) re-worded for 5.18.108: 5.18.108 changes lib/BrainContext.php and lib/DishNetAiBrain.php again, but nothing these prompts build. The FEES list and FEES_MONEY_RULE print only when the turn's data carries products.fees (feesIn). The QUOTATION sentence changes only under connection_quote_full_enabled (fullLayout). PERSONA_PHP passes "products" => [], and NS-G1 holds the switch off. Add Git assertions: the pin's brain holds `private static function feesIn(array $ctx)` and `private function fullLayout()`, and PERSONA_PHP's two base contexts carry "products" => [].
  - Why: The 5.18.107 wording ('rule 8 … setTopicRule') would no longer explain why A10/R16's prompt comparison may still read 'same' for every case.
  - Evidence: git diff 771a3c1..B108 -- lib/DishNetAiBrain.php: FEES list gated by `if (self::feesIn($ctx))`, the money sentence by `$this->feesInData`, the QUOTATION sentence by `!$this->fullLayout()`. S107 PERSONA_PHP: `"products" => []`.
- Move the version pairs on by one in every E-list text: the cash readings ("5.18.106's code and 5.18.107's", r23's "5.18.106's code from Git (TODAY)", "5.18.106 classes (G3)", "5.18.107 does not change cash in hand", "5.18.107 changes no figure", "5.18.107 changes no file of the Cashbook's", "5.18.107 changes none of the files they are read through", "(its banner …5.18.97 through 5.18.107…)"); V4 "none is known in 5.18.98 through 5.18.107"; A24/R26 "5.18.106's code and the pin's carry the same gate"; QC-RB2's six texts ("5.18.106, the rollback target, handles them exactly as 5.18.107 does" and the rest); TN "(5.18.100 through 5.18.107)"; QS "carried by 5.18.102 through 5.18.107"; QF "the one form 5.18.105 through 5.18.107 accept" and "5.18.105 through 5.18.107: 090 is 5.18.104's"; BASE_DIFFERS "rollback target (5.18.106 here)"; V6 "(and so does the rollback target, 5.18.106)"; RB's quoting records "none of 5.18.104 through 5.18.107 adds any of these kinds" (S107:15743). Each becomes 5.18.107/5.18.108.
  - Why: 5.18.107 (771a3c1) is now live and the rollback target; 5.18.108 is the release.
  - Evidence: pT:139-205. S107:8513, 9769, 15743. Task facts: 5.18.107 live since 30 Nov (D07:17281).
- The RB notes of Part V, Part O and Part P, and LM's call site: "under bf29cbd as Part V's switches say", "bf29cbd as Part O's switches say", "continue under bf29cbd as its switch (agent-cc) says", "the baseline — 5.18.106 since 5.18.107 — carries P7" (S107:10873), "(5.18.106, which this rollback puts back, …)", and "LM-G1, LM-G2 … carried (root docs/76 §T.2): the masked lines in the pin, in bf29cbd". Each becomes 771a3c1, 5.18.107 and root docs/77 §QF.15.
  - Why: bf29cbd is no longer the base or the rollback target.
  - Evidence: pT:191-198, 235-237.
- Texts saying 5.18.107 changes files that 5.18.108 keeps byte for byte. A22/R23's public.php clause becomes "5.18.107 changed it again (its tab tables …), and 5.18.108 keeps it byte for byte". QC-G1's catalogue note becomes "5.18.108 changes nothing of the catalogue: lib/UcrmCatalogue.php and its screen are 771a3c1's byte for byte". The put-back's sentence and PUTBACK_HAZARD drop "its screen loses only 5.18.107's two-prices warning" (the screen is the same in both releases). BA1's ECO Bank surface "which changes public.php, includes/navigation.php and tools/set_config.php outside ECO Bank's lines" becomes "which changes tools/set_config.php outside ECO Bank's lines, and neither public.php nor navigation.php". Q-CA5 "5.18.107 adds the KYC form's two-prices hint" gains ", which 5.18.108 keeps byte for byte". RB's quoting code: "5.18.107 changes two of its files … kyc_form.php … set_config.php" becomes "5.18.108 changes one, tools/set_config.php (Part QF's five keys and their order refusals), not where it reaches uCRM; tabs/sales/kyc_form.php is 5.18.107's byte for byte".
  - Why: Every one of these would state a 5.18.107 change as 5.18.108's.
  - Evidence: pT:181-184, 206-223, 244-257, 279-294. delta108.txt. B108 set_config diff: 0 changed lines name ucrm_quote_organization_id or $crm->.
- Texts naming 092 as this release's migration (pT:249-272), now false. BA1's two 088 clauses gain "…, 5.18.107's 092 writes none of them, and 5.18.108 adds none". R7's comment becomes "5.18.108 adds no migration — the ledger reads 092 last before and after (092 applied at 5.18.107's first boot, 30 Nov 13:44:13 UTC); a rollback writes nothing", and its "(on a first deploy, 092's row added and nothing else)" goes. VN-M1 and OF-M1 (S107:9808, 10510) read "$EXPECTED_VERSION adds no migration, so no boot applies 090/091". QF-CA1 (S107:8707) reads "adds no migration and removes none". The 5.18.98 R7 history gains "5.18.108 allows none".
  - Why: 5.18.108 has no migration. Each of these texts says it adds only 092.
  - Evidence: delta108.txt (no migrations/). D07:17291-17293 (092 applied at 13:44:13 UTC, ledger 88, last 092). This needs partZ's ban on 'adds no migration' lifted (see partZ).
- Stale webhook.php texts that 5.18.107's partT missed, which are now false. (a) QS-G1's ok line (S107:11752): "$EXPECTED_VERSION changes $QS_FILE only in the log lines it masks and their loader (LM; root docs/74 §H.1.11)" — stale since 5.18.106, which did not change webhook.php at all. (b) The QS comments: S107:11706 "carried by 5.18.102 through 5.18.107", S107:11712-11714 "…and 5.18.106 and 5.18.107 not at all — never these lines", and the QS_TEXT_PIN comment at S107:11731. (c) The summary's D9 comment, "…and 5.18.106 and 5.18.107 change neither" (pT:276-277). Each must say that 5.18.108 changes webhook.php — whQuotePlans/whQuoteFees and the staff summary's monthly figures, under quote_fees_enabled — and never the sign-off line, its gate line or D9's lines. Assert at the pin: QS counts new=1 old=0 phrase=1 gate=1, and no Delivery or PDF line in webhook.php's hunks.
  - Why: A text that names the wrong reason, or says 'not at all', misstates what a reviewer must check in the one file 5.18.108 changes on the quotation path.
  - Evidence: B108 webhook.php hunks @@380 (+56), @@3027 (+11), @@3050 (+9), @@3126 (+34); one line removed (the `$hwTotal > 0 && $monthlyTotal > 0 && $ugPlans !== false` condition). Measured: the gate line once, the phrase once, the new line once, and 0 changed lines matching delivery or pdf.
- RECORD DEFECT (D07:17319-17320): R19's note (S107:15130) says "master has not completed a run of the retry job since the copy (its last: …)" while it prints a run after the copy. Re-word it to name the rule: a run whose cycle began two minutes or more after the copy (the code's SLR_RUN_T > R19_COPY_T + 120, S107:15129, already explained at S107:15108-15110).
  - Why: It is listed for 'the next release's script', and it is a carried printed text.
  - Evidence: D07:17319-17320. S107:15129-15130.
- RECORD DEFECT (D07:17321): the copy line, `echo "  copy … — R19 and V4 judge from it"` (S107:13897), and its comments (S107:13893-13894, S107:1738-1739 "COPY_AT, R19, V4 and A14"). V4 reads from the deploy's start, V4_SINCE=$(iso_time "$DEPLOY_STARTED") (S107:14251), so the line must say: R19 judges from the copy, V4 from the deploy's start, the wider window.
  - Why: It is listed for the next release's script, and it is printed text and comment only.
  - Evidence: D07:17321. S107:13893-13897, 14246-14252, 1736-1739.
- RECORD DEFECT (D07:17322): OF-M2's note (S107:10517) reads "holds ${v:-no readable} line", which prints "holds none line" when v=none. Say "holds no line" there. Its "$EXPECTED_VERSION adds none" is true again at 5.18.108, but name the fact: "091 is 5.18.104's; 5.18.108 adds no migration".
  - Why: It is listed for the next release's script. partT 107's re-wording of the migration texts missed it.
  - Evidence: D07:17322. S107:10513-10517 (v is OK, PARTIAL, none or other).
- RECORD DEFECT (D07:17340-17342): VN-CA4 in --after-only prints its baseline as "not taken" and its "added since the baseline" as the whole counts, because the baseline belongs to the deploy run.
  - Why: It is listed as a wording defect for the next script. Fixing it needs a MODE branch, which is logic, not words only. Either widen partT's 'comments and printed words only' rule for this one, or give it to the part that owns Part V's checks.
  - Evidence: D07:17340-17342. S107:9473 (mode ca4), S107:9795 ("only the deploy run judges them; --after-only prints them").
- The two lines_between blocks (pT:296-336) rewritten. BR1: "live 5.18.107 — every file 771a3c1 tracks …; an earlier 5.18.108 and its rollback leave the 11 files it adds (8 tests and three lib classes) behind, counted (BR1_LEFT); no 5.18.107 file names them (QC-RB1); nothing in 771a3c1 requires the three classes; 5.18.108 adds no migration; 089–092, applied at 5.18.104's and 5.18.107's first boots, are in the ledger and are not run again". Q-G1: "the live plugin is 5.18.107 … every file 5.18.108 changes (35: lib/DishNetAiBrain.php, webhook.php, lib/PublicPriceFeed.php and tools/set_config.php among them) … every file 5.18.107 has that 5.18.108 must not touch (498) …", with QuoteTaxLine, the uCRM catalogue screen, the ladder and its tool now among the kept, and prices.php and shop.php among the changed.
  - Why: Both blocks are counts, names and the base commit. Each fact is to be read off Git.
  - Evidence: pT:296-336. delta108.txt.
- The body's forbidden and required phrase lists (pT:338-357), moved on by one. Forbidden: "the installed plugin is live 5.18.106", "the live plugin is 5.18.106", "every file bf29cbd tracks", "continue under bf29cbd", "rollback target (5.18.106 here)", "rollback target, 5.18.106", "5.18.107 changes nothing of how", "5.18.107 does not change cash in hand", "5.18.107 changes no figure", "adds only 092", "5.18.107 adds one migration", "in the pin, in bf29cbd", "5.18.106 and 5.18.107 not at all", "5.18.106 and 5.18.107 change neither", "only in the log lines it masks and their loader", "its screen loses only". Required: the new DF-1, BR1, Q-G1, R7 and QS phrases.
  - Why: This is the check that catches an anchor that did not move.
  - Evidence: pT:338-357.
- The module's docstring and the source references (pT:1-21, V106/V107 constants): §T.2 becomes root docs/77 §QF.15, and the versions become V107/V108.
  - Why: Identity.
  - Evidence: pT:1-21, 36.

**Retires.**
- The 092 bank-table check, `re.search(r"bank|cb_", show(pin, MIG))` (pT:106-107), and MIG itself.
  - Why: 5.18.108 adds no migration.
  - Evidence: pT:35, 106-107. delta108.txt.
- The public.php tab-tables hunk rule (pT:94-98). It is replaced by a byte-for-byte equality.
  - Why: public.php is not changed by 5.18.108.
  - Evidence: delta108.txt.
- Every 5.18.107 E-list pair anchored on 5.18.106's text (pT:123-294) as edits. Only their 'new' strings survive, as the anchors of 5.18.108's pairs.
  - Why: The §T.1 rule: the previous derivation's edits are not re-run, because their anchors are gone.
  - Evidence: docs/76 §T.1 (line 2580-2582).
- The QuoteTaxLine reach check (pT:108-110), which the FeeProducts/QuoteYes/PaymentClaim check replaces.
  - Why: QuoteTaxLine is kept by 5.18.108.
  - Evidence: delta108.txt.

**Added.**
- A Git assertion that webhook.php's 5.18.108 hunks leave QS_NEW_LINE, QS_GATE_LINE and QS_PHRASE's counts, D9's lines and P7's 18 lines in whQuotationEmail untouched. Several carried texts now rest on it: QS, D9, and P7's "both trees must hold it" (S107:10873).
  - Why: webhook.php moves from kept to changed. Each such text is a claim about a changed file.
- Git assertions for BR1 and QC-RB1's texts: no 771a3c1 file names FeeProducts, QuoteYes, PaymentClaim, QB_build, QG_prompt, QY_yes, QV_web, QT_followup, YB_boundary, mutants_QF or r108_revert; nothing in 771a3c1 requires the three classes; 092 and 089–091 are byte for byte at 771a3c1 and the pin.
  - Why: These are the facts the re-worded BR1, BASE_DIFFERS and QC-RB1 texts state.
- A sweep for $EXPECTED_VERSION-phrased claims about what the release changes or keeps. Run it over S107 as committed, not only over the E list's anchors.
  - Why: partT 107 missed S107:11752 (QS-G1), and the record found three more texts it missed (R19, the copy line, OF-M2). A grep for "\$EXPECTED_VERSION (changes|keeps|adds|does not|never)" lists 47 sites. At least S107:8707, 9808, 10510, 10517, 11752, 12073-12074, 12275, 12495 and 14463 are false or stale at 5.18.108; some belong to partB or partMG (see the open questions).

**Open (answered by §QF.15.3).**
- S107:12275, 12495 and 14463 (A0, Q-G1 and Q-CA1's ok lines: "the quoting files $EXPECTED_VERSION keeps — QuoteOrganization, TenantProfile and PublicPriceFeed among them … webhook.php … unchanged") are partB's texts (partB.py:182-183, 470-471, 492-493), not partT's. They are false at 5.18.108 because PublicPriceFeed and webhook.php change. Who re-points them, partB or partT?
- S107:12073-12074 (db_judge's "$EXPECTED_VERSION adds exactly one migration, 092 …") sits in partMG's db_mig107/db_judge. Re-pointing it to "adds none" must follow partMG's decision on R7's 'same' rule.
- AC_L1_SUMS pins webhook.php's 5.18.104 sha256, 2202391d… (S107:11207). 5.18.108 changes webhook.php, so AC-L1 fails unless partB re-derives it. partT's P7 sentence (S107:10873) stays true only if P7's 18 lines are asserted at the pin.
- QF-N5's `slow_jobs=0` (D07:17323; S107:6917, PHP logic in mode n5) and LM-CA2's reader (D07:17324-17326; partL) are record defects for the next script, but they are logic, outside partT's rule. Which part owns them?
- 498 is measured on B108 HEAD d21925f, not on the release commit, which does not exist yet. The derivation must read it off the pin.

## partH (wip/derive-5.18.107/partH.py) — the header, options, summary and owner steps

**What it did for 5.18.107.** partH wrote what the operator reads. Header: the title and 5.18.107's paragraph (H1); the cash sheet's QC-RB2 and 'uCRM GETs, no key written' (H2); 5.18.107'S OWN CHECKS, with 5.18.106's own retired and 5.18.105's carried (H3); QC-RB1 and QC-RB2 after a rollback (H4); the carried paragraphs' live release and counts — QL, the catalogue's rollback, QS, Q-G1/Q-CA1 (75/416/40/115), TN, 5.18.99, 5.18.98, and the tests (H5); the switches paragraph, the commit paragraph and the live-release line (H6); the operator's rules of §T.9 — before the deploy, the deploy, --after-only, the owner's steps (K, then Q with v10, then W.1) and the rollback with §K's switch-off and drain (H7); the options (H8); what it never does and what it writes (H9); the stages (H10). Summary (H11): names, what changed, what did not, migrations, check it, the screens (deploy and --after-only), your steps, the report wrapper's literal 7835906, the enquiry report, a step behaves, deploy again, the NOT YET doc reference, and the OWNER block (0 X and O7; 1 K with a tracking case on LK_AO_ON; 2 Q with v10; 3 W.1; 4 W.2–W.6), each command a display variable printed under owner_cmds. H12: the FAILED summary's lead on MG_SAY (na, unk, ctl, dat, mg, log). Guards: Git assertions on counts, the kept and changed files, the set_config keys at the pin and the base, and the ladder (partH.py:42-79); a result check of forbidden and required strings, owner_cmds sites = 4, and header lines over 120 characters not above the source's (partH.py:692-711).

**Carried unchanged.**
- para() and opt() wrapping at 120, and the rule that the header's lines over 120 characters may not outnumber the source's (partH.py:21-35, 706-711).
- THE FIGURES GO TO A CASH SHEET and ON COPIES (S107:28-49 onwards), with only the version names moved on, including the log rule at S107:44-46: never a figure, a price, or a product's, person's or customer's name.
- The quarantine paragraph's mechanism (A14; S107:466-482), with the PREV chain moved on by one (partA's work).
- The operator's carried rules: not between 14:55 and 15:10 UTC; not while the morning list is sent (05:00–08:00 UTC, Monday to Saturday); no scripts/sales-followup.sh and no set_config while the deploy, its --after-only or its rollback runs; the deploy and its rollback never in one copyable block; every printed later command alone on its own line with its own log (S107:516-524, 555).
- THIS SCRIPT WRITES NOTHING, AND NEITHER DOES ITS ROLLBACK, and the switches paragraph's 'This script sets nothing' (S107:21-22, 486).
- --after-only at least 20 minutes after the copy. ME-CA1's NOT YET (exit status 3, which withholds PASSED and the owner's steps), and the summary's three states, FAILED first (S107:16186-16190).
- The report wrapper's literal pin, 7835906 (S107:16128-16130). Its seven inputs are unchanged at 5.18.108: none is in delta108.
- The enquiry report sentence (S107:16133-16137). lib/FollowUpService.php and the report's two pinned files, lib/PluginConfig.php and lib/ConfigVault.php, are unchanged by 5.18.108.
- --clear-switches refused (exit 64), the ECO Bank block, --check-bank, --without-bank-balance, --quote-create-unproven, --lead-org-differs, --accept-unpriced and --plugin-base, with only version names moved on.
- The OWNER block's frame: printed only after a PASSED --after-only (`[ "$MODE" = "after" ] && [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ]`), every command a named display variable, owner_cmds as the guard with its 'No command is printed: the owner of plugin.sqlite3 … is not known' text, and a NOT YET or FAILED run printing none of them.

**Must change.**
- THE TITLE (S107:3-6): "deploy-5.18.108.sh — on Uganda, the AI quotation carries the staff summary's fields (fees, monthly support, payment, Reply YES) — plugin 5.18.108, Uganda; root docs/77, 10–12 Dec — over 5.18.107 (live), every switch of the sales follow-up kept exactly as found and nothing written; or roll it back to 5.18.107, nothing written, after the two QF switches are off". There is no §K drain.
  - Why: 5.18.107 is live. The rollback goes to 771a3c1, whose W.1 code is identical, so no drain is needed.
  - Evidence: S107:3-6. partH.py:82-88. Task facts. docs/77 draft line 1.
- THE RELEASE PARAGRAPH (S107:8-26, partH.py:89-108), to say for 5.18.108: "5.18.108 Part QF (Uganda; root docs/77 §QF.1–§QF.16). In force from the copy, with no switch: on Uganda a uCRM service plan whose archived flag is exactly true leaves the assistant's plan list and the public price feed (QF-O15, §QF.12; N-QF13, read before the deploy, says how many). Built and OFF, each its own switch, until the owner's switch-on session after a PASSED --after-only (root docs/77 §QF.16): quote_fees_enabled (the FEES list, the guard's sums, the staff summary's monthly fees and active-plan rule, the feed's inactive-plan skip, KitTaxNote::FEE_NOTE), then connection_quote_full_enabled (the full layout, the website variant, the YES and payment turns and their hand-overs, the prompt's wording, the follow-up scan of the model's own words); set_config refuses the other order. Three settings read at their defaults: connection_quote_yes_hours (72), connection_quote_yes_reply and connection_quote_yes_reply_unsure. No migration. K, Q and W.1, on since 30 Nov–1 Dec, are kept as found. South Sudan unchanged. THIS SCRIPT WRITES NOTHING … refuses (NS-G1) while quote_fees_enabled or connection_quote_full_enabled reads on. Files, against 771a3c1: 35 changed, 11 added — 46 (the added ones 8 tests and three lib classes)." The counts come from Git.
  - Why: Every clause of the 5.18.107 paragraph (Part X, F-1…F-11, W.2–W.6, O7, K/Q/W.1 built and off, 75/40/115) is 5.18.107's.
  - Evidence: S107:8-26. B108 SAFETY.md:545-583 ('Both switches off is 5.18.107, byte for byte, except the archived-plan skip'). B108 tools/set_config.php:161-174, 577-583. D07:17345-17406 (K, Q and W.1 switched on).
- partH's Git guards (partH.py:47-79). (40, 75, 416, 115) becomes (11, 35, 498, 46), with 8 tests, 3 lib classes and no migration. The kept-files list (partH.py:53-58) drops lib/PublicPriceFeed.php and webhook.php, which 5.18.108 changes. The changed-files list (partH.py:60-65) keeps only tools/set_config.php and lib/DishNetAiBrain.php and adds webhook.php, lib/PublicPriceFeed.php, prices.php and shop.php. The base check `"quoted_no_prices_enabled" in show(base, "tools/set_config.php")` → raise (partH.py:75-76) would raise on 771a3c1, which manages K: re-point it to quote_fees_enabled and connection_quote_full_enabled, absent at 771a3c1 and present at the pin, with the order refusals (B108 set_config.php:577-583), the '  key = value' echo (:749) and AI SETTINGS (:310). The ladder check for tracking and ai_burst_merge_enabled (partH.py:73-74) and the K/Q/W1 display-variable check (partH.py:77-79) are re-pointed or retired.
  - Why: Carried, every guard raises on the first 5.18.108 pin.
  - Evidence: partH.py:47-79. git show 771a3c1:…/tools/set_config.php has 0 'quote_fees_enabled' and refuses an unknown key (:387-394).
- H3, OWN CHECKS (S107:111-147, partH.py:119-180): "5.18.108'S OWN CHECKS (root docs/77 §QF.15)". Name only what partNS, partMG, partSA, partME and partR keep or add for 5.18.108: NS-G1 and NS-B1 on the two QF switches; whatever of MG-G1, MG-CA1, MG-CA2, NA-G1 and NA-CA1 survives with 092 already live; ME-CA1 carried; ME-CA2 on the jobs whose code 5.18.108 changes; the rollback's readings. Then a sentence on 5.18.107's own checks, carried or retired. The LK paragraph (S107:149-163) "since 5.18.107 K's and Q's keys and texts … NS-G1 judges K's, Q's and W.1's switches on it" becomes: K, Q and W.1 are kept as found in LK's map and never judged on or off; NS-G1 judges the two QF switches (and the three new settings, if partNS adds them to the map).
  - Why: The paragraph names 5.18.107's codes, 092's first boot, the burst drain, v9/v10 and RB-X ("no 5.18.106 file reads the list"), none of which is 5.18.108's.
  - Evidence: S107:111-147, 149-163. D07:17401-17406 (K, Q and W.1 on, kept by LK-AO).
- H4, QC-RB1 and QC-RB2 (S107:308-319, partH.py:184-197): re-pointed to 5.18.108 — the 11 files, their basenames read off Git, the control tests/fixtures/r108_revert.php, "the three lib classes required by nothing in 771a3c1", and the new test sections reached by 771a3c1's test globs, tests only. The clause "092 by bf29cbd's MigrationRunner glob" goes. QC-RB2: "5.18.107, put back, handles each exactly as 5.18.108 does". Likewise the cash-sheet line (S107:42) and the summary's cash-sheet line (S107:16076).
  - Why: There is no migration to name, and the counts and base have moved.
  - Evidence: S107:42, 308-319, 16076. delta108.txt.
- H5, the carried paragraphs (S107:320-465, partH.py:199-262). QS (S107:345-351) gains "and 5.18.108 changes it outside them (whQuotePlans/whQuoteFees and the staff summary's monthly figures, under quote_fees_enabled)". Q-CA1/Q-G1 (S107:357-365): "every file 5.18.108 changes or adds (its 46) … every file it changes (35), as 5.18.107 has them; … the 498 files of 5.18.107 it must not touch — lib/QuoteOrganization.php, lib/TenantProfile.php, lib/UcrmQuoteLinks.php, lib/UcrmQuoteLines.php, lib/UcrmCatalogue.php, lib/QuoteTaxLine.php, cron_quote_wa.php, post_kyc.php, lib/SalesFollowupChecks.php, the uCRM catalogue screen, the ladder and its tool among them (webhook.php, lib/PublicPriceFeed.php, prices.php and shop.php are among the 35 it changes); the 11 files it adds (8 tests and three lib classes) …". The catalogue's rollback paragraph (S107:332-343) "A ROLLBACK TO 5.18.107 …; 5.18.108 keeps the catalogue's code and its screen byte for byte". Every "AGAINST 5.18.106'S CODE" becomes 5.18.107's. The 5.18.99 paragraph (S107:386-402) "live plugin is 5.18.107 … (35) by 771a3c1's sha256 … (498)". The tests sentence (S107:449-452) names 5.18.108's own tests: sections QB, QG, QY, QV, QT and YB, mutants_QF.php, tests/fixtures/r108_revert.php, and test_quote_summary.php's section QF.
  - Why: Names, counts and the base commit are wrong for 5.18.108, and the QS paragraph would say webhook.php is unchanged.
  - Evidence: S107:332-365, 386-402, 449-452. B108 SAFETY.md 'Tests'. delta108.txt.
- H6. The commit paragraph (S107:500-506): "The pin below, on release/5.18.108, is cut on 771a3c1 (5.18.107, live): 46 files — 35 changed, 11 added (8 tests and three lib classes) … refuses … any migration (089–092 held at the pin by their sha256 and md5) …". The live line (S107:508): "5.18.107 must be the live plugin … deploy 5.18.107 first". The catalogue step (S107:495): "5.18.108 changes nothing of the catalogue". Beside "Do not change uCRM's Products, Service Plans …" (S107:490-492) add: the plan operation and the Support Charges surcharge come only in the switch-on session after a PASSED --after-only (QF-O16).
  - Why: Identity and counts. QF-O16 places the plan operation after the deploy.
  - Evidence: S107:486-508. QF16 'After the deploy'. docs/77 draft §QF.11 (QF-O16).
- H7, BEFORE THE DEPLOY (S107:510-520): "5.18.107 is live (copy 30 Nov 13:44:12 UTC) and its --after-only has PASSED (30 Nov 19:11:46 UTC, and again with K, Q and W.1 on, 2 Dec 06:20:28 UTC; root docs/07), and the quarantine's --check begun after 5.18.107's copy has PASSED (30 Nov 19:17:06 UTC) — A14 … quote_fees_enabled and connection_quote_full_enabled are off (absent) wherever their readers read them: NS-G1 refuses otherwise, and NS-B1 again after DEPLOY is typed; nothing in 5.18.107 writes them (its set_config refuses both keys). K, Q and W.1 are on and stay as found. N-QF13 (scripts/part-e-readings.sh, read-only) first: its 'archived exactly true' count says which plans leave the assistant's list at the copy (only true counts; any other form is reported, root docs/77 §QF.16 step 1)." Then "the two QF switches off come before the rollback command, each alone" in place of "root docs/76 §K's switch-off and drain". The --check sentence names 5.18.108's refusals. The deploy line (S107:523) reads "after 5.18.107's deploy".
  - Why: The 5.18.107 rule ("K's, Q's and W.1's switches are off … NS-G1 refuses otherwise") would refuse every 5.18.108 deploy, because all three are on live.
  - Evidence: S107:510-524. D07:17281, 17331, 17345, 17396-17406. 771a3c1 set_config.php:387-394. QF16 'Before the deploy' 1-2.
- H7: the --after-only paragraph (S107:528-534) names 5.18.108's checks and "again after each switch of root docs/77 §QF.16". The owner's-steps paragraph (S107:538-545) is rewritten from qf16 (below). The rollback paragraph (S107:554-571): no switch-off-and-drain of W.1 (its code is identical at 771a3c1). First, where either reads on, connection_quote_full_enabled off, then quote_fees_enabled off — each alone, while 5.18.108's set_config is installed, because 5.18.107's refuses both keys and a redeploy's NS-G1 refuses while one reads on — and the texts and Knowledge Base rows put back from §QF.16 step 1's copy. Then ROLLBACK: 771a3c1 back, nothing written. WHAT COMES BACK: on Uganda, archived plans in the assistant's plan list and the feed — after §QF.16 step 3, the renamed old plans beside the new ones; the staff summary counting Support Charges in One-time; both fees under HARDWARE as one-time. WHAT STAYS: the uCRM plans and surcharge, the five new keys (inert under 5.18.107), the 11 files on disk named by nothing 771a3c1 tracks, and K, Q, W.1 and the assistant-off list, which 5.18.107 itself reads. "A later deploy of 5.18.108 goes with --redeploy, only with the two QF switches off."
  - Why: The rollback target and its consequences changed. The record's switch-off order is set_config's own rule.
  - Evidence: S107:528-571. B108 set_config.php:574-583. docs/77 draft §QF.11 QF-O15 (5.18.107's DishNetTools reads only isActive). QF16 'Switching off'.
- H8, THE OPTIONS (S107:574-643, partH.py:345-397). --after-only: 5.18.108's check list; "R19 conclusive once master has run the retry job in a cycle begun two minutes or more after the copy" (RECORD DEFECT D07:17319-17320, S107:589); "After a PASSED run its summary prints the owner's steps (root docs/77 §QF.16)". --move-list-only: "while 5.18.107 is live". --redeploy: "deploy 5.18.108 again after its own rollback: the 11 files … BR1 counts them …; NS-G1 refuses while quote_fees_enabled or connection_quote_full_enabled reads on" — not K, Q or W.1. --check: 5.18.108's own readings. --quote-company-off: "5.18.108 then quotes as 5.18.107 does with it off". --clear-switches: "5.18.108 never clears a ladder key …". --rollback: 5.18.108's readings before ROLLBACK (the two QF switches and their off commands; no drain), then 5.18.107 (771a3c1) put back and RB checks, "the ledger the same" (no 092 clause).
  - Why: Each option names 5.18.107's machinery, and --after-only carries the R19 wording defect.
  - Evidence: S107:574-643. D07:17319-17320.
- H9, WHAT IT NEVER DOES (S107:645-672): add quote_fees_enabled and connection_quote_full_enabled to the keys it never switches or sets (S107:655-656), and "no plan, no surcharge" to "create, change or delete anything in uCRM" (S107:660-661). The 'list or lift one on the assistant-off list' clause stays only if NA-G1 and NA-CA1 survive.
  - Why: The new switches, and the uCRM objects the owner's steps name, must be covered by 'never'.
  - Evidence: S107:645-672. QF16 steps 2-3.
- H10, THE STAGES (S107:674-753). A: "no migration; 089–092 at the pin by sha256 and md5" in place of "one migration added (092 …)". A's refusals: 5.18.108's. B: NS-B1 on the QF switches; with --rollback, 5.18.108's readings, then the documented deploy of 5.18.107. V: "as 5.18.107" (V1's automatic rollback writes nothing). R: "5.18.108 installed: …"; "R7 the ledger the same (092 last)" in place of "092 added once on a first deploy (db_mig107)" (S107:716-719). RB: "5.18.107's files by sha256 where 5.18.108 changed them (Q-G1's set of 35) … the 11 files 5.18.108 adds on disk, named by nothing 771a3c1 tracks" (S107:728-731). F: 5.18.108's own codes first; the owner's steps of root docs/77 §QF.16 (S107:739-753).
  - Why: Every stage line names 092's first boot, the drain or K/Q/W.1 owner steps.
  - Evidence: S107:674-753. partH.py:416-480.
- H11, SUMMARY: names (S107:15929-15934) list 5.18.108's own codes (root docs/77 §QF.15), and 5.18.107's carried or retired. 'What changed' (S107:16059): "on this Uganda server, in force from the copy: a uCRM service plan archived exactly true leaves the assistant's plan list and the public price feed (root docs/77 §QF.12); built and OFF, each its own switch until you turn it on (root docs/77 §QF.16): quote_fees_enabled, then connection_quote_full_enabled; the three YES settings at their defaults. The sales follow-up's ladder is $BASELINE_VERSION's byte for byte …". The clause "but for W.1's two settings" is false now. 'What did not' (S107:16063): drop "webhook.php $BASELINE_VERSION's byte for byte" and PublicPriceFeed.php from the byte-for-byte list, and keep "the sign-off line as text (QS-G1, QS-CA1)". Migrations (S107:16064): "none added: 092 as 5.18.107's first boot applied it (30 Nov), 089–091 as 5.18.104 left them; the ledger the same before and after (R7)". "The database — nothing written by this run, 092 added by the plugin's own runner …" becomes "no migration added (R7)". The rollback cash-sheet line (S107:16076) reads "5.18.107, put back".
  - Why: 5.18.107's facts, printed as 5.18.108's.
  - Evidence: S107:15929-15934, 16059, 16063-16064, 16076. delta108.txt. D07:17291-17293.
- H11, CHECK IT (S107:16091-16095): "R19 whether the quarantine still holds, conclusively once master has run the retry job in a cycle begun two minutes or more after the copy", in place of "…once master has run the retry job after the copy" (RECORD DEFECT D07:17319-17320); and "again after each switch of root docs/77 §QF.16".
  - Why: It is a listed wording defect for the next release's script, and the summary's check-it is partH's.
  - Evidence: D07:17319-17320. S107:16092, 15129 (the 120-s margin).
- H11, YOUR STEPS (S107:16120-16126): "Each step: on, then its check, each its own command, alone, its log in /root/dnb-sales" is true only of the ladder's steps through scripts/sales-followup.sh. The set_config commands log through LOGW in $OUT (/root/dnb-5.18.108), N-QF13 in /root/dnb-sales, and scripts/dnb-ai-check.sh in /root/dnb-ai. Say which logs where. The sentence "K, Q and W.1 only once …" becomes "quote_fees_enabled, then connection_quote_full_enabled, only once $EXPECTED_VERSION serves and its --after-only has PASSED — that run prints the owner's steps of root docs/77 §QF.16, in their order".
  - Why: RECORD DEFECT (D07:17327): "'Your steps' says each step logs in /root/dnb-sales; K's and Q's commands log in /root/dnb-5.18.107."
  - Evidence: D07:17327. S107:16124. S107:1705 (LOGW writes to $OUT). S107:8924-8925 (K_ON_CMD and Q_ON_CMD use $(LOGW seton-…)). scripts/part-e-readings.sh:24 (log /root/dnb-sales). scripts/dnb-ai-check.sh:9-10 (log /root/dnb-ai).
- H11. The screens (S107:16101-16118, deploy and --after-only): every screen as under 5.18.107, except that on Uganda the public price pages (prices.php, shop.php) list no archived plan. After the owner's steps: the staff summary's monthly figures once quote_fees_enabled is on, and the WhatsApp quotation's full layout, YES and payment turns once connection_quote_full_enabled is on. 'A step behaves' (S107:16141): "… as under $BASELINE_VERSION (the ladder and its tool are 5.18.107's byte for byte), but once connection_quote_full_enabled is on the enquiry follow-up's escalation scan reads only the model's own words (root docs/77 §QF.7.3)". 'Deploy again' (S107:16147-16149): "with quote_fees_enabled and connection_quote_full_enabled off (NS-G1 refuses otherwise) — turned off before the rollback by 5.18.108's own set_config, since 5.18.107's refuses both keys", not "K's, Q's and W.1's switches off". NOT YET (S107:16188): "(root docs/77 §QF.16)". The FAILED line (S107:16190): no "root docs/76 §K's two commands first".
  - Why: Each states 5.18.107's screens or rules. 'Deploy again' would tell the owner to turn K, Q and W.1 off.
  - Evidence: S107:16101-16149, 16186-16190. 771a3c1 set_config.php:387-394.
- H11, THE OWNER BLOCK (S107:16191-16249, partH.py:580-644) replaced by root docs/77 §QF.16 (QF16), printed after a PASSED --after-only only, in this order. 1 Keep a copy of ai_fact_kit_taxes, ai_fact_prices, connection_quote_tax_line and the two Knowledge Base rows on the server — its own command, not in this script (see the open questions). 2 The Support Charges surcharge in uCRM's screen. 3 The plans in uCRM: a rename, b create, c archive. Keep a, b and c to minutes. If uCRM refuses to archive a plan in use, stop and undo. Then the check: N-QF13 again, and scripts/dnb-ai-check.sh (PLANS shows only the two new plans). 4 The monthly billing check on one test client's new service; from then on staff add the surcharge to every new Residential and Lite service. 5 QF-CK3 clean (the standard quotation records name both fee products). 6 Switch on: the quote_fees_enabled command (a display variable, the set_config form of K_ON_CMD), then --after-only, then the connection_quote_full_enabled command, then --after-only. Each prints '  <key> = 1' once saved, and 'Not yet: … Nothing was saved.' in the wrong order. Before full: Q (connection_quote_enabled) must read on. 7 The wording: §QF.8.2's texts and the two Knowledge Base rows, on the AI Knowledge Base screen. 8 §QF.9's switch-on checks. Switching off: in reverse.
  - Why: The 5.18.107 steps K, Q, W.1, X/O7 and W.2–W.6 are done (K 30 Nov, v10 30 Nov 23:38:42 UTC, Q by 1 Dec 05:15 UTC, W.1 1 Dec 07:00:06 UTC). The owner's steps are now qf16's.
  - Evidence: S107:16191-16249. D07:17349-17351, 17371-17406. QF16 (all of 'After the deploy').
- H12, THE FAILED LEAD (S107:16153-16185, partH.py:646-690) and the MG_SAY count assertion (1+9+4, partH.py:685-689) follow partMG's 5.18.108 decision. The cases mg and log (092 recorded partial or not whole after its first boot) are 5.18.107's alone. na and unk (the list cannot be read, so no AI reply) remain meaningful only if NA-CA1 survives (5.18.108 changes workers/AiReplyWorker.php). The comment "5.18.107 (root docs/76 §T.3 item 7)" and the FAILED line's "root docs/76 §K's two commands first" go.
  - Why: There is no first-boot migration in 5.18.108, and no §K drain before its rollback.
  - Evidence: S107:16153-16190. delta108.txt (no migration; M workers/AiReplyWorker.php).
- partH's result check (partH.py:692-705). Forbidden: K_ON_CMD, Q_ON_CMD and W1_ON_CMD printing; "root docs/76 §K" in printed owner steps; "K's, Q's and W.1's switches off"; "§K's switch-off and drain"; "the settings text v10". Required: "deploy-5.18.108.sh — on Uganda, the AI quotation carries", "5.18.108'S OWN CHECKS (root docs/77 §QF.15)", "the owner's steps root docs/77 §QF.16", and the echo of each new display variable. The owner_cmds-site count of 4 is re-derived (rollback sites plus owner-step sites).
  - Why: This is the check that catches an anchor that did not move.
  - Evidence: partH.py:692-705.

**Retires.**
- The K, Q and W.1 owner steps: the tracking case on LK_AO_ON, `echo "      $K_ON_CMD"`, `$Q_ON_CMD` and `$W1_ON_CMD`, the v10/v9-restore text, the X/O7 and W.2–W.6 test lines, and partH's assertion that the pin's ladder holds tracking and ai_burst_merge_enabled.
  - Why: The three switches are on, and their steps are done.
  - Evidence: S107:16191-16249. partH.py:73-79. D07:17349-17406 ('5.18.107 is fully switched on').
- The rule that K's, Q's and W.1's switches must be off. It appears at S107:21-25, 512-514, 598 (--redeploy), 570-571 and 16147-16149.
  - Why: All three are on live. 5.18.108 keeps them as found and must never refuse over them.
  - Evidence: D07:17401-17406.
- §K's switch-off and drain before the rollback (S107:517-518, 555-559; the stage-B text S107:699-701; --rollback's 'ai_burst_merge_enabled and the drain', S107:631-636). Also partH's mention of BD_A and 'the pin's drain once more'.
  - Why: The rollback target 771a3c1's W.1 code is identical (task fact), so no burst drain is needed.
  - Evidence: Task facts. S107:555-559.
- The paragraphs "5.18.107'S OWN CHECKS (root docs/76 §T.3–§T.7)" and "5.18.106'S OWN CHECKS, RETIRED" as the release's own. At most a one-line carried or retired sentence stays.
  - Why: They are 5.18.107's.
  - Evidence: S107:111-147.
- Mentions of "the settings text v9 or not", OFFICE_LOCATION, wa_no_ai's rows and the burst marks in SA and rb_pre107's descriptions, unless partSA and partR keep them.
  - Why: 5.18.107's readings before its deploy.
  - Evidence: S107:127-131, 139-144.

**Added.**
- In the owner steps and the header: no price, amount, plan name or customer data printed. The steps say "the surcharge and the two new plans as root docs/77 §QF.16 steps 2–3 give them (the amounts are there, not here)".
  - Why: The header's log rule: never a figure, a price, a product's, a person's or a customer's name (S107:44-46, 657-658). qf16 steps 2-3 carry UGX 50,000, 285,185, 203,704 and the exact plan names.
- Word "It prints the line \"  quote_fees_enabled = 1\" once it has saved" so that it cannot be pasted as a command: in a sentence, never on its own indented line, and never next to a printed command.
  - Why: On 30 Nov the expected-output line for K was pasted into the shell as a command (D07:17349-17351).
- In the summary and the rollback paragraph: a rollback after §QF.16 step 3 lists the renamed, archived old plans again, beside the new ones, in the assistant's list and the feed, because 5.18.107 reads isActive only. The plan operation's undo is its own step (QF16 step 3's undo).
  - Why: This consequence of the rollback is new with 5.18.108, and the owner must know it before typing ROLLBACK.
- In 'Before the deploy' and the owner steps: the archived skip reads only archived === true. A uCRM that answers 1 keeps the plan in the list, and N-QF13 reports the form.
  - Why: QF16 step 1 second bullet; docs/77 draft §QF.13.5 (known limit).
- In the owner steps: a test uCRM quotation (QF16 step 8) is sent only to a test client holding a staff number, because the plugin WhatsApps every new quote to its customer.
  - Why: The summary's carried warning: "Do NOT make a test quote for a real customer: the plugin WhatsApps every new quote" (S107:16108-16109, 16117-16118).

**Open (answered by §QF.15.3).**
- Steps 1 and 7 (keep a copy; the §QF.8.2 switch-on wording and its restore): are they separate handed-over scripts, as v10 and the v9-restore were (D07:17359-17370) and as tax-wording-now.sh and tax-wording-restore.sh are? Neither exists yet. Does the switch-on wait on them, as Q waited on v10?
- Does the OWNER block print the read-only commands for N-QF13 (scripts/part-e-readings.sh) and scripts/dnb-ai-check.sh? §T.8's 'one named display variable per new printed command' would put them in DISPLAY_VARS. Or does it only name them?
- Does naming the fee products ('Support Charges', 'Regulatory Fee') in printed owner steps breach the header's 'never … a product's … name' (S107:44-46, 657)? If so, the steps refer to them by §QF.16's step numbers only.
- How does the full-switch step learn whether connection_quote_enabled reads on? The analog of K's LK_AO_ON tracking case: from NS-G1/NS-B1's reading, or LK-AO's map, which holds K's and Q's keys since 5.18.107.
- The live tests of K, Q and W.1 are still unreported (D07:17405-17406). Should the QF switch-on require Q's §K tests first?
- Do the 11 Dec interim tax-wording values (QF-O12, D07:17421-17426) get a line in 'what did not' or in the owner steps (step 1 keeps them; step 7 replaces them)?
- Should the script itself read uCRM's plans (GET-only) and note how many are archived === true, so that 'what changed' can say how many plans left the list at the copy (a partSA or partB reading)?
- H3, H10, H12 and the names line depend on other parts' decisions: the fates of MG-*, NA-*, ME-CA2's job set, RB-X and SA, and the rollback function names (rb_pre107/rb107 renamed or kept).

## partZ (wip/derive-5.18.107/partZ.py) — the rules asserted over the whole result

**What it did for 5.18.107.** Evidence: pZ:n = partZ.py line n. Rules Z1–Z20 are run over the whole result with every failure reported together, then 31 weakened copies (CONTROLS, pZ:319-354). Each copy must be refused by its own rule alone, and every rule has at least one copy. The rules: Z1 the switch tool only through qf_tool (show, --check, doctor), and $QF_WRAPPER only on echo lines and the three top-level display variables; Z2 set_config --key in code only in Q-CA6's run and owner_cmds' four assignments; Z3 the rollback — rb_pre107 called once just before ROLLBACK, the prompt saying nothing is written, rb107 from V1 and RB alone, RB_NOTHING set once, --rollback's order; Z4 no writer; Z5 retired code names; Z6 --clear-switches refused, exit 64; Z7 new codes printed, retired codes not; Z8 no 'numbers again'; Z9 no judged grep from a pipe, at least 31 here-strings; Z10 no slot; Z11 NOT YET is ME-CA1's alone, exit 3; Z12 ME-CA1's NOT ESTABLISHED a note; Z13 stage R's order; Z14 identity (title, branch, folder; 994d660 only as LM_CONTROL_COMMIT; 7835906 only as the report's pin; 5.18.106 identities only as its state file and 'release/5.18.106 (bf29cbd)'); Z15 printed commands never adjacent, the rollback's after the verdict; Z16 the owner's steps K, Q, W.1 once each in order after a PASSED --after-only, then ECO Bank, the rollback and the put-back, and check-it printing --after-only twice; Z17 the re-pointed texts present and the old ones absent; Z18 §T.8's retired names, with echo continuations joined; Z19 apostrophes in ${…:-word}; Z20 display variables assigned once and expanded only where printed.

**Carried unchanged.**
- Z4 (no saveOverrides or writeKycFile; one ->save(, SLR_PHP's), Z6 (--clear-switches, exit 64), Z8, Z9 (no quiet grep from a pipe; here-strings ≥ 31, the `| drained grep -q` form), Z10, Z12 (ME-CA1's NOT ESTABLISHED a note, twice; a FAIL exists) and Z19. Each carried with its weakened copy.
- Z11 whole: NOTYET_CALL (pZ:54), the notyet definition, `return 3`, PASSED/NOT YET/FAILED in order, the NOT YET branch printing --after-only alone, and its three copies. ME-CA1 stays the one NOT YET.
- Z15's mechanism (no two printed commands without text between them, in the header and the summary; the rollback after the verdict; at least 10 summary commands and 2 header commands) and Z16's verdict-order assertion (FAILED, OWN_IF, ECO_IF, ROLLBACK, PUTBACK, main).
- Z14's two rules: 994d660 only as LM_CONTROL_COMMIT, and 7835906 nowhere in code and printed only as "its wrapper pinned to 7835906". The report wrapper is still pinned to 7835906, and its seven inputs are not in delta108.
- The helpers (_code, _body, _ordered, _joined, _defaults, _rep, _at) and the meta-rule that every rule has a weakened copy refused by it alone (pZ:356-368).
- Z18's bans on CS-G1, CS-B1, FE-G1, UJ-, AS-RB, OWNER_AUTOSEND_CMD, rb_pre106, rb106, RB106, '(the event processor, NotificationService', 'reached by nothing' and 'read by nothing'.

**Must change.**
- Z18's T8_GONE (pZ:69-71): lift the bans on "adds no migration" and "applies or removes no migration". Add 5.18.107-only phrases: "adds only 092", "adds one migration, 092", "adds exactly one migration", "092 added once on a first deploy", "K's, Q's and W.1's switches off", "K's, Q's or W.1's switch reads on", "§K's switch-off and drain", "the owner's steps root docs/76 §K", "after each of root docs/76 §K's steps". If partR renames them, add rb_pre107, rb107 and RB107. If retired, add BD_OFF_CMD, BD_DRAIN_CMD, W1_ON_CMD, K_ON_CMD, Q_ON_CMD, K_OFF_CMD and Q_OFF_CMD.
  - Why: 5.18.108 adds no migration, and its VN-M1, OF-M1, QF-CA1, R7 and summary texts must be able to say so. Carried, Z18 refuses the correct 5.18.108 texts and lets 5.18.107's survive.
  - Evidence: pZ:69-71. S107:8707, 9808, 10510. delta108.txt.
- Z3's identities and anchors: 'BASELINE_COMMIT="bf29cbd"' becomes "771a3c1" (pZ:73); "rb_pre107() {", "rb107() {", V1_RB (pZ:55) and the rbm ordering marks (`    rb_pre107   #`, pZ:177-180) follow partR's names; the prompt-text check ("nothing written, every switch of the sales follow-up kept as it is") follows partR's wording. The control 'rb_pre107 not called' (pZ:324) and 'rb107 a third time' are re-pointed.
  - Why: Carried, Z3 fails on the first identity.
  - Evidence: pZ:55, 73, 169-184, 324-325.
- Z14 (pZ:81-84, 95-96, 237-247): the title on line 3 is '# deploy-5.18.108.sh — '. ONCE: RELEASE_BRANCH="release/5.18.108", OUT /root/dnb-5.18.108, and the two header commands for deploy-5.18.108.sh. NONE: deploy-5.18.107.sh, /root/dnb-5.18.107/lk-key, "release/5.18.107, is cut", "5.18.106 must be the live plugin", "deploy 5.18.107 again", "while 5.18.106 is live", /root/dnb-5.18.107/deploy- and after-. The identity regex checks 5.18.107's identities, allowing only "/root/dnb-5.18.107/state-5.18.107.env" (PREV_STATE) and "release/5.18.107 (771a3c1)". Its weakened copy (OUT=/root/dnb-5.18.107) is re-pointed.
  - Why: Every identity moves on by one.
  - Evidence: pZ:81-84, 95-96, 237-247, 337-338. S107:471, 876, 1310 (where the 5.18.106 identities sit).
- Z16 (pZ:53, 267-277): STEPS = (K_ON_CMD, Q_ON_CMD, W1_ON_CMD) becomes the two QF switch-on variables in §QF.16's order, quote_fees_enabled first, then connection_quote_full_enabled. Its message 'the §K steps' and its control 'the §K steps out of order' (pZ:346) follow. If the OWN_IF/ECO_IF/PASSED structure changes, the count `[ "$NOT_YET" = "0" ]` == 5 (pZ:105) is re-derived.
  - Why: The owner's steps are now §QF.16's, and set_config refuses the other order.
  - Evidence: pZ:53, 105, 267-277, 346. QF16 step 6. B108 set_config.php:577-583.
- Z15's weakened copy (pZ:343-344) is anchored on `  echo "  then the drain reading, its own command, alone:"`, which goes with the drain. Re-anchor it on another adjacent pair, for example the rollback block's two QF switch-offs, connection_quote_full_enabled then quote_fees_enabled, with their text line between.
  - Why: The anchor will not exist, and every rule must keep a copy (pZ:366-367).
  - Evidence: pZ:343-344. S107:16278-16280.
- Z20 and Z1 (pZ:56-59, 144-153, 289-305). DISPLAY_VARS becomes partDV's 5.18.108 list: the QF on and off variables, plus any read-only owner-step commands. TOP_DV, Z1's exemption list for top-level wrapper assignments, is emptied, or holds whatever wrapper commands survive. Z20's control 'a display variable run as a command' (pZ:352, anchored on TOP_DV[2], W1_ON_CMD's line) is re-anchored on a surviving assignment.
  - Why: BD_OFF_CMD, BD_DRAIN_CMD and W1_ON_CMD (the drain and W.1's switch-on) and K_ON/Q_ON/K_OFF/Q_OFF have no 5.18.108 role.
  - Evidence: pZ:56-59, 352-353. S107:7341-7343, 8920-8926.
- Z2 (pZ:162-168): the regex `(K_OFF_CMD|Q_OFF_CMD|K_ON_CMD|Q_ON_CMD)` and the count, five runs = Q-CA6's plus owner_cmds' four, follow partDV's set_config variables. With the QF on and off pairs that is again four assignments.
  - Why: The names change.
  - Evidence: pZ:162-168.
- Z7 (pZ:66-68): NEW_CODES becomes 5.18.108's own codes (from partNS, partMG and partR) plus 5.18.105's carried. RETIRED_CODES gains 5.18.107's retired codes (for example RB-X and RB107 if renamed, and MG-CA2 if retired). Its control (NS-B1 renamed to NS-BX) is re-pointed if NS-B1 is renamed.
  - Why: Z7 asserts that every code of this release's own is printed by some check.
  - Evidence: pZ:66-68, 333.
- Z13's STAGE_R (pZ:51-52) holds `mg_after "$(icode_build icode-mg …)"`. It follows partMG: if MG-CA1 and MG-CA2 retire, stage R's order is re-derived and its control (ME-CA1 after the steps) re-anchored.
  - Why: 092's after-the-copy checks are 5.18.107's.
  - Evidence: pZ:51-52, 227-235, 336.
- Z17 (pZ:87-91, 98-103, 347): ONCE becomes 5.18.108's re-pointed strings — "the installed plugin is live 5.18.107 — every file 771a3c1 tracks", "the live plugin is 5.18.107 —", "#   5.18.108'S OWN CHECKS (root docs/77 §QF.15).", the new title, the new DF-1 phrase, and "the owner's steps root docs/77 §QF.16 — ". NONE becomes 5.18.107-era strings ("the installed plugin is live 5.18.106", "every file bf29cbd tracks", "continue under bf29cbd", "rollback target (5.18.106 here)", "AGAINST 5.18.106'S CODE", "the documented deploy of 5.18.106", "5.18.107's own first", "copies 5.18.106's files", "5.18.107 changes lib/BrainContext.php and lib/DishNetAiBrain.php, but nothing these prompts", "only in the log lines it masks and their loader"). The control's anchor ("\nrb_pre107() {\n") follows partR's name.
  - Why: Z17 pins partT's and partH's re-pointing.
  - Evidence: pZ:87-91, 98-103, 347.
- Z5's CODE_RETIRED (pZ:60-65) gains the 5.18.107 machinery that retires: the drain helpers, BD_A's reader, and db_mig107 if partMG retires it.
  - Why: Z5 guards against retired names coming back in code.
  - Evidence: pZ:60-65.
- The docstring (pZ:1-26): §T.8 becomes root docs/77 §QF.15, and the counts ("31 at 5.18.107") are re-measured.
  - Why: Identity.
  - Evidence: pZ:1-26.

**Retires.**
- The §K order K, Q, W.1 in Z16, and the requirement that W1_ON_CMD, K_ON_CMD and Q_ON_CMD are printed once each.
  - Why: Those switches are on; their steps are done.
  - Evidence: D07:17396-17406. pZ:53.
- The drain-based Z15 copy and the TOP_DV entries for BD_OFF_CMD, BD_DRAIN_CMD and W1_ON_CMD.
  - Why: No drain before 5.18.108's rollback (task fact), and W.1 is on.
  - Evidence: pZ:57-59, 343-344.
- The ban on "adds no migration" and "applies or removes no migration".
  - Why: It is true of 5.18.108 and must be sayable.
  - Evidence: pZ:69-70. delta108.txt.

**Added.**
- A rule, with a weakened copy, that the rollback block and the put-back paragraph print the two QF switch-offs in set_config's order: connection_quote_full_enabled first, then quote_fees_enabled, each alone, before the rollback command. Swapping them is the copy.
  - Why: 5.18.108's set_config refuses quote_fees_enabled off while full is on, and 5.18.107's refuses both keys, so the order and the place (before the rollback) are load-bearing (B108 set_config.php:581-583; 771a3c1 set_config.php:387-394).
- A rule that the OWN_IF block's echo lines carry no run of four or more digits and no 'UGX'. Weakened copy: a planted price line.
  - Why: The header's log rule (S107:44-46, 657-658), against qf16's amounts being copied into the printed steps.
- Z14: bf29cbd nowhere in code (and printed only where partT and partA keep it as history), with a weakened copy.
  - Why: bf29cbd now has the place 7835906 had at 5.18.107: two releases back, with no role in code. S107 names bf29cbd 74 times (EP_BASE_LIST, LM, RB, the rollback comments), and each must be re-pointed to 771a3c1 by partA, partB, partL or partR. A ban catches one that was missed.

**Open (answered by §QF.15.3).**
- Are rb_pre107, rb107 and the code RB107 renamed to rb_pre108, rb108 and RB108 by partR? Z3, Z5, Z13, Z17 and the folder check's names depend on it.
- Which of MG-G1, MG-CA1, MG-CA2, NA-G1, NA-CA1, ME-CA2, RB-X and SA survive in 5.18.108 (partMG, partSA, partME, partR)? This decides NEW_CODES, RETIRED_CODES, STAGE_R and H12's MG_SAY.
- If partDV prints the read-only owner-step commands (N-QF13, dnb-ai-check) as display variables, Z20's list grows and Z1 or Z2 need no change. If they are literal echo lines, Z15 must still find text between them.

## keepcheck107.py (wip/derive-5.18.107/keepcheck107.py) — the whole-text rules K1–K7 with K4b, and the folder check

**What it did for 5.18.107.** Evidence: kc:n = keepcheck107.py line n. It defined display text once, with a shell tokenizer (Tok and View, kc:62-611), and from it ran: K1, no clear or by-hand put-back, the switch tool only through qf_tool (show, --check, doctor) on copies, $QF_WRAPPER only in display text, ai_burst_merge_enabled never written, burst-drain only as qf_tool "$X" --check burst-drain (kc:641-708); K2, lk_ca1 defined with both verdicts and called once from qf_after; K3, V1 runs no QF-RB1 or switch-tool verb before do_rollback; K4, quote_followup_state's never-fell count over its rows NOT LIKE 'list_last:%'; K4b, lk_rows_judge accepting exactly one extra _schema_checks row, 092_wa_no_ai.sql:5/5, and only where MG-G1 read 092 absent, with R7's rollback rule reading DBS_A the same way (kc:755-797); K5, no writer in code but SLR_PHP's throwaway save and Q-CA6's run, set_config named only in its readers, and the seven named display variables each assigned once as the whole command, their right-hand side display text, never expanded as a command word, in eval or in sh -c (kc:798-900); K6, MigrationRunner only in QF_PHP's modes trial, neg and neg092 on a copy, and wa_no_ai's INSERT and ALTER only in mode na behind its /tmp path refusal (kc:918-991); K7, no construct that can hide a run (kc:994-1042). Then 108 weakened copies, each refused by exactly the rules named for it and by its own rule's message (kc:1053-1309); 16 pass controls (kc:1312-1331); and folder_check (DS3-fix1) with three weakened copies (kc:1333-1353). The task text says 'K1–K6' (docs/76 §T.1). K7 was added by review 2 (§T.14).

**Carried unchanged.**
- The tokenizer and display-text definition (Tok, _Word, View, ParseError, PREFIX_WORDS, SHELLS, REDIR_TOK, DOCKER_ARG_OPTS, the PHP-comment line skipping), with all review 3–5 behaviour.
- K2 (lk_ca1), K3 (V1E = 'esac )"; if do_rollback; then QCV1_RB=ok', V1's 'ROLLING BACK' line) and K4 (quote_followup_state's rows NOT LIKE 'list_last:%'), each with its weakened copies.
- K7 in full (HIDERS, DOT, RUN_OK = bash "$REPO/scripts/deploy-hybrid.sh", SHC_IN, the command-word checks) and its weakened copies.
- K1's clauses: $QF_TOOL only inside qf_tool; the tool's names in code only in the sha256 lists, EXPECTED_CHANGED, QF_DEF and pb_tool; qf_tool verbs only show, --check and doctor; $QF_WRAPPER only in display text; ai_burst_merge_enabled never set, given to set_config or saved; burst-drain only as qf_tool "$X" --check burst-drain. They still hold as bans: W.1 is on live and the script must never write it, even with no drain reading left.
- K5's WRITER detector and its two named exceptions (SLR_PHP's throwaway ->save; Q-CA6's set_config under /tmp/dnb-$EXPECTED_VERSION-qca6-…), the per-occurrence readers of set_config.php, and the display-variable form rules (assigned exactly once, every assignment form counted, the whole command, a display-text right-hand side, never a command word, eval, sh -c, bash -c, a pipe, a file or tee).
- K6's na-mode rules (the first statement refuses a path outside the run's /tmp, a throwaway na-throwaway.sqlite3 removed again, qf_php na given "$sub/code" "$sub" from qf_copy), if NA-G1 and NA-CA1 are carried.
- The 16 pass controls' shapes, with variable names re-pointed (kc:1312-1331).
- folder_check (d107lib.folder_check, generic DS3-fix1) and its three weakened copies' kinds: cih_main removed from the rollback's pre-reading, cih_init in vn_book_copy, and qf_after's cih_main removed.

**Must change.**
- DISPLAY_VARS (kc:26) must equal partDV's 5.18.108 list (K5 asserts it, kc:812-813). DV_RHS (kc:801-805), the wrapper commands for the burst switch's off, drain and on, empties or holds only surviving wrapper commands. DV_OWNER (kc:806-808) is re-keyed to the QF switches: quote_fees_enabled 1/0 and connection_quote_full_enabled 1/0, labels seton and setoff, with the carried command form `docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key <k> --value <v> 2>&1 | sed '/^  AI SETTINGS\$/,\$d' $(LOGW <lab>-<k>)`.
  - Why: K5 fails if the list differs from partDV's, or if a variable does not hold its exact command.
  - Evidence: kc:26, 801-808, 812-813. B108 set_config.php:310 (AI SETTINGS) and :749 (the '  key = value' echo), both unchanged in form.
- K4b (kc:755-797) and its weakened copies (kc:1116-1127) follow partMG. For 5.18.108 the one-extra-row acceptance (K4B_ONE, K4B_X, MIG107_SC, lk_mg_g1) and R7's rollback 'either' rule exist only for 092's first deploy. Either flip K4b to 'lk_rows_judge accepts exact equality of _schema_checks only, and R7 across a rollback is same', or retire it with that machinery.
  - Why: No migration in 5.18.108, and 092 is already in the live ledger (88 rows, last 092). Every 5.18.108 deploy is 092-present, so the one-row branch is dead code that must not stay as an acceptance.
  - Evidence: kc:755-797, 1116-1127. D07:17291-17293. delta108.txt.
- K6's `mr_modes != ["neg", "neg092", "trial"]` (kc:931) is re-derived from partMG's QF_PHP modes for 5.18.108. neg092 retires if QF-G2's 092 control does. The trial and qf_copy rules stay.
  - Why: neg092 was the control for 5.18.107's new migration.
  - Evidence: kc:929-946.
- K5's weakened-copy anchors that name 5.18.107's variables or lines: the kq case (kc:1159-1161, rb_pre107's `case "$k" in quoted_no_prices_enabled) echo "      $K_OFF_CMD" …`) becomes the QF switches' case in the rollback's pre-reading; `echo "      $K_ON_CMD"` and `$W1_ON_CMD` (kc:1154, 1162-1163); `$BD_DRAIN_CMD` (kc:1164-1166); the bdd and bdo lines (kc:1187-1191); k_on (kc:1192-1195); and the K_OFF_CMD, Q_OFF_CMD, K_ON_CMD, Q_ON_CMD, W1_ON_CMD and BD_OFF_CMD copies after RB0 (kc:1156-1186, 1258-1269). Each is re-pointed to a 5.18.108 display variable, keeping one copy per detector form.
  - Why: kweak raises when its anchor is not found once (kc:1062-1063). Carried, the derivation stops.
  - Evidence: kc:1062-1063, 1154-1195, 1258-1269.
- RB0, the anchor line `  cih_main || note "LK-RB0 the run's folder` in rb_pre107 (kc:1074-1077), and fweak(RB0, "", "(B)", "rb_pre107") (kc:1347) follow partR's function name and its first line.
  - Why: About 60 weakened copies are inserted after RB0, and the folder check's message names the function.
  - Evidence: kc:1074-1081, 1347.
- The module header (kc:1-17), §T.8 and docs/75 §L.1 references become root docs/77 §QF.15; the file is renamed keepcheck108.py (derive107.py's import); and the closing message 'K1–K7 (7 named display variables)' (kc:1308) is re-counted.
  - Why: Identity.
  - Evidence: kc:1-17, 1308. derive107.py:131-132.

**Retires.**
- DV_RHS's three wrapper commands and the BD_OFF_CMD/BD_DRAIN_CMD/W1_ON_CMD weakened copies, if partDV drops those variables.
  - Why: No burst drain before 5.18.108's rollback, and W.1 is on (task fact; D07:17396-17406).
  - Evidence: kc:801-805, 1163-1166, 1187-1191.
- DV_OWNER's K_OFF, Q_OFF, K_ON and Q_ON entries, and the kq K/Q case.
  - Why: 5.18.107's own set_config manages K and Q, so a rollback to it needs no K/Q switch-off. K and Q are on and their switch-on steps are done.
  - Evidence: kc:806-808, 1159-1161. 771a3c1 set_config.php (K and Q keys present).
- K4b's one-row acceptance and its R7 'either' rule, per partMG.
  - Why: The 092 first-deploy case does not occur.
  - Evidence: kc:755-797.

**Added.**
- K1's act clauses (ACT_SET, ACT_KEY, ACT_SAVE, kc:641-643) extended from ai_burst_merge_enabled to every switch the release must never write: quoted_no_prices_enabled, connection_quote_enabled and ai_burst_merge_enabled (on live), and quote_fees_enabled and connection_quote_full_enabled (off by NS-G1). Weakened copies: `--key quote_fees_enabled` to set_config outside display text, and a saveOverrides naming connection_quote_full_enabled.
  - Why: §T.8 guards the act, not the word, for W.1 alone. At 5.18.108 five live switches matter, and K5's set_config rule does not name a key.
- For each new display variable, the K5 weakened copies 5.18.107 had per variable: as a command word, in eval, in sh -c or bash -c, echoed into sh, written to a file, piped through tee, and assigned twice or with +=.
  - Why: §T.8's guarantee, that each printed command is never run, is per variable.

**Open (answered by §QF.15.3).**
- Is K1's switch-name list generalized (above) or kept to the burst switch? This is the design's call; 5.18.107 decided it for W.1 only (§T.8).
- K4b and K6 wait on partMG's 5.18.108 decision about MG-G1, QF-G2's 092 and neg092 now that 092 is in the live ledger.
- If partDV makes the read-only owner-step commands (scripts/part-e-readings.sh, scripts/dnb-ai-check.sh) display variables, K5 needs their exact right-hand sides in a third map, since they are neither set_config nor wrapper forms.
- The task text names K1–K6. keepcheck107.py also carries K7 and K4b (§T.14). The 5.18.108 design should list K1–K7 and say what becomes of K4b.

## critic:partZ — the whole-text rules Z1–Z20 and their 29 weakened copies. No reader mapped this part; partMG and partR only touch T8_GONE.

**What it did for 5.18.107.** partZ ran last, with no edits. It checked Z1–Z20 over the whole result: the switch tool, set_config runs, the rollback's order, writers, retired names and codes, here-strings, NOT YET, stage R's order, identity, printed commands, the summary's obligations, re-pointed texts, §T.8's gone names, apostrophes in defaults, and the display variables. It then refused 29 weakened copies, each for its own rule alone, and asserted that every rule has a control (partZ.py:1-368).

**Carried unchanged.**
- The mechanism: rules(t), _code, _body, _ordered, _joined, _defaults, the CONTROLS loop, and the assert that every rule has a weakened copy (partZ.py:107-368).
- These rules carry as they are: Z4 (no writer; SLR_PHP's one ->save), Z6 (the --clear-switches refusal, exit 64), Z8, Z10, Z11 (NOT YET is ME-CA1's alone, exit 3), Z12 and Z19.
- Z14's 7835906 rule: 7835906 nowhere in code, and in printed text only as the report wrapper's pin. The wrapper stays pinned to 7835906 (derive107.py REPORT_PIN).
- Z14's 994d660 rule: in code only as LM_CONTROL_COMMIT (partL carries LM_HUNKS byte for byte).

**Must change.**
- Z3. 'BASELINE_COMMIT="bf29cbd"', 'rb_pre107() {', 'rb107() {', V1_RB '…then rb107   # RB107', the rbm order marker '    rb_pre107   #', and the control 'rb_pre107 not called' become 771a3c1, rb_pre108 and rb108. Re-measure the ROLLBACK prompt text 'nothing written, every switch of the sales follow-up kept as it is' against partR's new RB_PRE_SAY wording.
  - Why: As carried, Z3 refuses every 5.18.108 result, and its control's anchor is gone.
  - Evidence: partZ.py:55, :73, :170-184, :324; deploy-5.18.107.sh:13909
- Z2 and Z20. The regex '(K_OFF_CMD|Q_OFF_CMD|K_ON_CMD|Q_ON_CMD)="docker exec -u $DB_OWNER' and DISPLAY_VARS become partDV's new four variables (the off pair and the on pair of quote_fees_enabled and connection_quote_full_enabled). If partDV retires the TOP block, TOP_DV and Z1's exemption for it go. Z20's three controls, anchored on TOP_DV[1], TOP_DV[2] and 'eval "$K_ON_CMD"', need new anchors.
  - Why: Z2 counts runs == 5 and dv == 4. With the old names dv is 0, and Z20 finds BD_OFF_CMD assigned 0 times.
  - Evidence: partZ.py:56-59, :160-168, :285-295, :365-367; partDV must_change (retire BD_*, W1_ON_CMD, K_*, Q_*)
- Z16. STEPS = ($K_ON_CMD, $Q_ON_CMD, $W1_ON_CMD) becomes the §QF.16 step-6 on pair, in order: quote_fees_enabled 1, then connection_quote_full_enabled 1. Or, if partH and partDV decide not to print the on pair, Z16's 'owner's steps printed once each' clause is rewritten to what is printed. Re-measure COUNTS ('[ "$NOT_YET" = "0" ]' ×5, AFTER ×3). Re-anchor the control '§K's steps out of order'.
  - Why: K, Q and W.1 have been on since 30 Nov–1 Dec. Their on commands are 5.18.107's spent owner steps.
  - Evidence: partZ.py:53, :105, :256-266, :349; docs/07-change-control.md:17348, :17374, :17396; partDV open question 2
- Z7. NEW_CODES drops RB107 (becomes RB108) and drops RB-X and MG-CA2 (retired by partR and partMG). It adds any 5.18.108 code (for example partSA's archived-plan note, if it gets one). RETIRED_CODES gains MG-CA2, RB-X and RB107, so none is printed again. The control 'NS-B1 printed by nothing' stays valid only if partNS keeps the name NS-B1.
  - Why: Z7 fails when a NEW_CODES member is printed by no check. A retired code still printed is not caught unless it is listed.
  - Evidence: partZ.py:66-68, :200-206, :336
- Z9. The here-string floor 'hs < 31' must be re-measured on the 5.18.108 result. Three of the 31 go with planned retirements: sa_bd's `grep -q '^burst-drain: INDETERMINATE…' <<<"$o"` (S107:8049, partSA) and A0's two MIG107 here-strings (S107:12191, :12197, partMG). At most 28 would remain, so Z9 would refuse a correct result.
  - Why: The 31 was measured on 5.18.107's text, not set as a rule.
  - Evidence: partZ.py:212-216; `grep -cE 'grep\s+-[A-Za-z]*q[^|]*<<<' scripts/deploy-5.18.107.sh` = 31, at lines 2707 … 14531, including 8049, 12191 and 12197
- Z14. Change the identity strings to 5.18.108: the title, RELEASE_BRANCH, OUT and the two runbook tee paths. The allowed previous-release literals become '/root/dnb-5.18.107/state-5.18.107.env' and 'release/5.18.107 (771a3c1)'. NONE gains 'deploy-5.18.107.sh' only if partR's open proposal to name 'deploy-5.18.107.sh --rollback' (a further rollback to 5.18.106) is rejected. See critic:contradictions.
  - Why: Every Z14 string names 5.18.107 or 5.18.106.
  - Evidence: partZ.py:81-85, :95-96, :237-246
- Z13. If partMG changes mg_after's call (`mg_after "$(icode_build icode-mg …)"   #`), re-anchor STAGE_R[0].
  - Why: Z13 requires each of the five stage-R calls exactly once, in order.
  - Evidence: partZ.py:51-52, :228-233; partMG must_change (mg_after shrinks; 'the function and its call before R7 can stay')
- Z17's ONCE and NONE texts must be re-pointed to 5.18.108's: the BR1 and Q-G1 comment heads, '5.18.108'S OWN CHECKS (root docs/77 §QF.15)', the title, the DF-1 sentence, and the owner's-steps heading. NONE gains 5.18.107's stale phrases ('the live plugin is 5.18.106', 'every file bf29cbd tracks', 'adds only 092', '5.18.107 changes nothing of', 'root docs/76 §K', and so on), as partT's own forbidden list proposes.
  - Why: Carried, Z17 requires 5.18.107's texts once each, which is the exact opposite of the derivation's purpose.
  - Evidence: partZ.py:87-91, :98-103; partT must_change (the forbidden and required phrase lists)
- Z18 T8_GONE. Lift 'adds no migration', which is true again (partMG, partR). Add 5.18.107's retired names: rb_pre107, rb107, RB107, RB-X, burst-drain, BD_A, MG_CA2_SEEN, lk_mg_g1, db_mig107, 'adds only 092', and 'root docs/76 §K'.
  - Why: Carried, Z18 refuses R7's correct 5.18.108 text and lets 5.18.107's machinery survive unseen.
  - Evidence: partZ.py:69-71, :268-272
- Z5 CODE_RETIRED gains 5.18.107's retirements: rb_switch, rb_drain, rb_bd_say, rb_bd_ids, rb_bd_zero, rb_bd_staff, pb_ready, sa_bd, RBSW_PHP, rb_x_say, db_mig107, lk_mg_g1, mgledger, BD_OFF_CMD, BD_DRAIN_CMD, W1_ON_CMD, K_OFF_CMD, Q_OFF_CMD, K_ON_CMD, Q_ON_CMD, rb_pre107 and rb107. The control 'owner_set_cmd back' stays.
  - Why: Nothing else proves that the retired code is gone, not just renamed or left beside the new code.
  - Evidence: partZ.py:60-65, :188-192
- Z15's control 'the switch-off and the drain reading with no text between' is anchored on '  echo "  then the drain reading, its own command, alone:"', which leaves with the drain. Replace it with the same weakening on the full-then-fees off pair.
  - Why: PART Z CONTROL raises 'its anchor is found 0 times', and Z15 then has no control on the commands it most needs to keep apart.
  - Evidence: partZ.py:343-344; partR retire (the drain, BD_DRAIN_CMD)

**Retires.**
- STEPS for K, Q and W.1, TOP_DV, DISPLAY_VARS' 5.18.107 names, NEW_CODES' MG-CA2, RB-X and RB107, and the drain-line control
  - Why: Their subjects are retired by partR, partDV, partMG and partSA.
  - Evidence: partZ.py:53-59, :67-68, :344

**Added.**
- A Z14 rule for the previous baseline: bf29cbd nowhere in code, and in printed text only where a history line names 5.18.106. This is the analogue of the 7835906 rule that 5.18.107 applied to its own previous baseline.
  - Why: deploy-5.18.107.sh holds bf29cbd 74 times. No part proposes a whole-text guard, so an anchor that was never moved would survive silently. See critic:identity-sweep.
- Weakened copies for each new rule clause: the off pair printed fees-then-full, an on-pair command run in code, rb_pre108 called twice, and a K_OFF_CMD reintroduced.
  - Why: partZ's own invariant is that every rule has a control (partZ.py:364-366).

**Open (answered by §QF.15.3).**
- Which part writes partZ for 5.18.108? partMG and partR each propose one T8_GONE edit. Nobody owns the rest of the file.

## critic:keepcheck — keepcheck107.py's K1–K7, run()'s weakened copies and folder_check, beyond the K4b, K5 and K6 points partMG and partDV raise

**What it did for 5.18.107.** keepcheck ran K1–K7 over the result after partZ. K1: the switch tool only shown or checked; the wrapper only in display text; the burst switch never written; the drain only on a copy. K2: LK-CA1. K3: V1 runs no QF-RB1 or switch tool. K4 and K4b: _schema_checks. K5: no writer, and the display variables. K6: MigrationRunner and wa_no_ai writes only on copies. K7: no construct that can hide a run. Its weakened copies are anchored on rb_pre107's cih_main line (RB0), and folder_check has three weakened copies of its own (keepcheck107.py:1066-1353).

**Carried unchanged.**
- The tokenizer (Tok, View), K2, K3, K4, K7 and folder_check with its three controls. Their subjects (lk_ca1, V1's do_rollback line, quote_followup_state's count, HIDERS, the run folder) are unchanged by 5.18.108's plan.
- _reader's exemptions. tools/sales_followup.php's sha256 line moves from the delta lists to PREV_KEPT_SHA256S and still matches SHA_LINE. pb_tool narrowed to set_config still matches 'pb_tool tools/' (keepcheck107.py:655-668).

**Must change.**
- run()'s RB0 anchor and its message: "KEEP CHECK CONTROL: rb_pre107's cih_main line found … times". Every K1 and K5 kweak inserts after this line. It must name rb_pre108, and partR must keep the line `  cih_main || note "LK-RB0 the run's folder…` byte for byte. partR says it does.
  - Why: About twenty weakened copies depend on that one anchor.
  - Evidence: keepcheck107.py:1073-1080; partR carry_unchanged (LK-RB0 block verbatim)
- K1's drain clauses (DRAIN_OK, 'the drain reading run other than through qf_tool on a copy', 'burst-drain in code other than qf_tool's check') and their two controls (a live `sales-followup.sh --check burst-drain`, and `qf_php rbx … burst-drain`). Decide whether they stay as pure negative guards once partSA and partR leave no burst-drain in code. Either way, say so in K1's header, which reads 'the drain only on a copy'.
  - Why: With no drain left in code, K1 passes vacuously on the positive side. The controls still prove the detector. That is acceptable, but it has to be stated rather than carried silently.
  - Evidence: keepcheck107.py:637-707, :1098-1101; partSA retire (sa_bd), partR retire (rb_drain)
- The module's identity: `from d107lib import folder_check` and `import partDV` (with K5's assert that DISPLAY_VARS == partDV.DISPLAY_VARS), the header 'the 5.18.107 derivation', and K5's message '5.18.107 writes no key'.
  - Why: The driver imports keepcheck108, and d108lib must be a byte copy with only its header changed, as d107lib was.
  - Evidence: keepcheck107.py:1-23, :810-836; d107lib.py:1-4
- K4b's controls raise before any rule runs: 'KEEP CHECK CONTROL (K4b): the one-row acceptance found 0 times'. Replace K4b and its four kweaks in the same change as partMG's lk_rows_judge rewrite.
  - Why: An ordering hazard between two parts: K4B_ONE is looked up in run() before the kweak loop.
  - Evidence: keepcheck107.py:1112-1127; partMG must_change (LK-CA2 and LK-RB1 back to exact equality)

**Retires.**

**Added.**

**Open (answered by §QF.15.3).**
- Should K1's act clauses cover the two new keys (partDV's proposal) and also keep ai_burst_merge_enabled? W.1 is on and must never be written by the deploy or its rollback either.

## critic:identity-sweep — previous-release literals that no part's anchor list reaches, and the missing whole-text guard

**What it did for 5.18.107.** 5.18.107's partZ Z14 banned 7835906 (the previous baseline) from code, and Z17 and partT banned listed 5.18.105 phrases. Every other literal was moved by a named anchor in some part.

**Carried unchanged.**
- The 7835906 and 994d660 rules (partZ).

**Must change.**
- Comments still name older live releases, and no part moves them. Line 3280: 'the installed baseline's (5.18.103 here)'. Line 4202: 'the live 5.18.103 root holds its own'. Line 9591: vn_base_text 'a file of 5.18.103'. Line 12397: movelist 'while the release before this one is live (5.18.103 here)'. Lines 12437-12438: A22L '5.18.103 is live and carries them … a live 5.18.103'.
  - Why: These are comments only, but they mislead a reviewer of the live mode branches (--move-list-only and A22L). They show that per-anchor moving misses text without a whole-text sweep.
  - Evidence: deploy-5.18.107.sh:3280, :4202, :9591, :12397, :12437-12438

**Retires.**

**Added.**
- A whole-text sweep in the derivation. After the parts, list every remaining 'bf29cbd', 'release/5.18.106', '5.18.106 here', '(5.18.106' and '5.18.10[0-6] is live' occurrence. Each must be inside an allowed set: history lines, the PREV chain, MOVELIST/CIH/COPY_MARK history comments, and state-file names. Anything else refuses.
  - Why: There are 74 bf29cbd occurrences in the source, spread over partA, partB, partL, partR, partT and partH anchors. One missed anchor leaves a false statement about the live release or the rollback target, and nothing catches it.

**Open (answered by §QF.15.3).**

## critic:QF-G3 HK7 — the pin's send-site inventory, a stage-A NO-GO over files 5.18.108 changes

**What it did for 5.18.107.** QF-G3's HK7 archives the pin's PHP tree, runs the pin's own wsb_send_sites() (from tests/test_wa_send_budget.php) over it in the container, and requires 'unclassified=0 handle=1 sites>=15'. Otherwise it is NO-GO (QF-G3) before anything is copied. Its class table names workers/AiReplyWorker.php, lib/AlertService.php and lib/Handover.php methods (deploy-5.18.107.sh:7198-7225, :8664-8680).

**Carried unchanged.**
- HK7's code and QF_HK7_MIN=15. The class table comes from tests/test_wa_send_budget.php, which partA HOLDS and which 5.18.108 does not change.

**Must change.**

**Retires.**

**Added.**
- A Git assertion in the derivation (partB B4, beside QF_HOOKS): no added or removed line in 771a3c1..pin matches '\$(this->)?evo[A-Za-z_]*->send(Text|Image|Document|Media)\(', and no added file holds one. Otherwise re-derive the class table and refuse.
  - Why: 5.18.108 changes three of the files HK7 classifies (AiReplyWorker for the YES and payment hand-overs, AlertService for the keyed hand-over, and Handover). A send site in a new method would stop every 5.18.108 deploy at stage A. No part re-asserts HK7, and partB's B4 names only QF_HOOKS. Measured here, read only: the 771a3c1..4aeac26 diff has no such line, and the per-file send-site counts are identical (23 at each).

**Open (answered by §QF.15.3).**

## critic:behaviour checks that now run code 5.18.108 changes — QF-CA4 and AC-CA2

**What it did for 5.18.107.** QF-CA4 runs the installed cron/followup_run.php on a copy and requires exit 0 (deploy-5.18.107.sh:8731-8738). AC-CA2 drives the installed tree and 5.18.106's (P3B_BASE plus webhook.php from Git at $BASELINE_COMMIT) with the pin's drive.php, and requires 'c6a=same c6b=same … c5a=same c5b=same' (S107:11296-11310). Under 5.18.107 neither file changed: followup_run was 5.18.105's, and webhook.php was kept.

**Carried unchanged.**
- Both checks' code and verdicts.

**Must change.**

**Retires.**

**Added.**
- QF-CA4. 5.18.108's cron/followup_run.php requires lib/FeeProducts.php, and through it StaffJobsGate and ShopCatalogue, at line 41, before followup_enabled's early return at :44. It then calls FeeProducts::fullOn. Have the derivation assert the require line and that both libs are in ICODE_R's tree (icode_build copies every tracked file). The rehearsal must run QF-CA4 against the 5.18.108 tree.
  - Why: QF-CA4 is the only check that executes the changed follow-up runner, and no part names it. partME covers only the master straddle.
- AC-CA2. For the first time since 5.18.104, AC-CA2 compares two different webhook.php files: 5.18.108's and 771a3c1's. Its 'same' verdicts hold only if every 5.18.108 hunk sits behind FeeProducts::on, or is the whQuoteFees definition. The one removed line (`if ($hwTotal > 0 && $monthlyTotal > 0 && $ugPlans !== false)`) becomes an `elseif` of the same condition. Assert this from Git, next to partT's P7 18-lines assertion, and have the rehearsal run AC-CA2.
  - Why: Otherwise a correct deploy's AC-CA2 rests on an unchecked claim, and a wrong one is caught only on the server.

**Open (answered by §QF.15.3).**

## critic:public pages and the archived-plan skip — what is live from the copy, with no switch

**What it did for 5.18.107.** Stage V probes only public.php, webhook.php and evo_webhook.php over HTTP (http() at S107:1842). No check reads prices.php, shop.php or web_chat.php. 5.18.107 changed none of them.

**Carried unchanged.**
- V1–V13 as they are.

**Must change.**

**Retires.**

**Added.**
- Decide on an after-copy reading for the one change in force at the copy: on Uganda, a plan with archived === true leaves the assistant's plan list (FeeProducts::split in AiReplyWorker, web_chat.php and ai_eval) and the public feed (PublicPriceFeed::build via prices.php and shop.php). Candidates: a fresh-copy reading through the installed FeeProducts::split over a synthetic plan list, with a positive control (one archived:true row dropped) and a South Sudan control (FeeProducts::uganda false leaves the data unchanged). Optionally, an anonymous GET of prices.php expecting 200 JSON and no fatal.
  - Why: partSA reads the count before the deploy and asks who owns an after-copy reading; nobody answers. prices.php, shop.php and web_chat.php are changed public endpoints, and A2 and Q-CA1 lint only their syntax. A runtime fatal there reaches every website visitor, and V4 sees it only if a visitor happens to load the page during the run.
- Say in the texts that the feed is behind a 10-minute file cache, <data>/public_prices_cache.json, which is served stale when uCRM is unreachable. The archived skip reaches the website up to 10 minutes after the copy. After a rollback, 5.18.107 serves the feed 5.18.108 built, without archived plans, for up to 10 minutes (longer if uCRM is unreachable).
  - Why: partR's 'what comes back' and partH's 'what changed' state the feed's behaviour as immediate.

**Open (answered by §QF.15.3).**
- Is a GET of prices.php acceptable to Q-CA3's request accounting? It makes the plugin GET service-plans and products from uCRM outside the script's probe. The website does the same thing anyway.

## critic:P3B_PIN lacks assets/ — a trap for any new reading through the pin's code copy

**What it did for 5.18.107.** P3B_PARTS (S107:12538) stages main.php, manifest.json, lib, profiles, tabs, cron, tools, migrations and tests/fixtures of the pin and the base for stage-A readings and qf_copy. It does not stage assets/.

**Carried unchanged.**
- P3B_PARTS, unless a new reading needs the catalogue.

**Must change.**

**Retires.**

**Added.**
- A rule for every 5.18.108 reading added through P3B_PIN or P3B_BASE (partNS's nsread, partSA's notes, partR's rb_pre108 notes). It must not call FeeProducts::split, ShopCatalogue::feeItems, ShopCatalogue::load or ConnectionQuote::build. If it does, assets/shop/catalogue.json joins P3B_PARTS, with a positive control that feeItems() returns 2.
  - Why: ShopCatalogue reads $root/assets/shop/catalogue.json (b108 lib/ShopCatalogue.php:21; FeeProducts::split → feeItems($root), lib/FeeProducts.php:76). On P3B_PIN that file is absent, so the fee split would read 'no fees' silently: a negative with no control. FeeProducts::on and fullOn, which partNS proposes, do not touch the catalogue and are safe.

**Open (answered by §QF.15.3).**

## critic:rehearsal and MEASURED values — production's state has moved, and the 5.18.107 rehearsal modelled the old one

**What it did for 5.18.107.** The rehearsal (wip/rehearsal-5.18.107: rh107-seed.php, rh107q.py, design-v3) installed P106 (bf29cbd) as live. It seeded K, Q and W.1 off (map-seed-facts.md:4-5) and measured MEASURED values on 771a3c1 with PHP 8.3. PERSONA_SIGNATURE and PERSONA_RB_SIGNATURE were carried as '5.18.105's value, re-measured on the release commit by the rehearsal' and were not in partB's MEASURED gate (partB.py:53-64; S107:1546-1556).

**Carried unchanged.**
- The MEASURED gate in derive107.py (:152-160).

**Must change.**
- The 5.18.108 rehearsal's seed must model production as it is now. Live is 771a3c1 with 092 applied (88 ledger rows). K, Q and W.1 are on in the files and the store row. The settings text is v10 (fb5bf654fb7f). The interim tax sentence (bd5a8cbf75be) is in ai_fact_kit_taxes, ai_fact_prices and connection_quote_tax_line. wa_no_ai may hold rows. 5.18.107's state file has COPY_AT 30 Nov 13:44:12. The quarantine --check PASSED at 19:17:06. The two new switches and three settings are absent.
  - Why: Every 5.18.108 deploy check that reads the live configuration runs, for the first time, with K, Q and W.1 on. That includes A10/R16/RB's prompt comparison, which builds both brains from PluginConfig::read of the live files (S107:2306-2311). A rehearsal seeded as 5.18.107's was proves the old condition.
  - Evidence: docs/07-change-control.md:17294-17297, :17348, :17371-17374, :17396-17406, and the 11 Dec entry (tax sentences); wip/rehearsal-5.18.107/map-seed-facts.md:4-5
- PERSONA_SIGNATURE and PERSONA_RB_SIGNATURE enter MEASURED for 5.18.108, measured with K and Q on. Alternatively, the derivation asserts their basis from Git: every 5.18.108 brain change sits behind quotationOffer($ctx) (fullLayout at DishNetAiBrain.php:650 and :1080) or feesIn($ctx) with products => []. PERSONA_PHP sets neither.
  - Why: 5.18.108 changes lib/DishNetAiBrain.php and lib/BrainContext.php. A10 is a NO-GO and R16 a FAIL on any 'differs'. partT rewords only DF-1's comment.
  - Evidence: S107:1546-1556, :2306-2335; b108 lib/DishNetAiBrain.php:645-660, :1077-1082

**Retires.**

**Added.**
- Record in MEASURED's provenance that production runs PHP 8.1.34, and have the rehearsal measure there, or state why 8.3 stands in for it.
  - Why: partB raises this as an open question. The 5.18.108 files declare PHP 7.4 compatibility, and A2 lints them in the container.

**Open (answered by §QF.15.3).**

## critic:contradictions — two or more parts editing the same anchor, or deciding the same thing differently

**What it did for 5.18.107.** In 5.18.107 each anchor belonged to one part. A second edit of a moved anchor raises 'anchor found 0 times' (d107lib Doc.sub).

**Carried unchanged.**

**Must change.**
- The copy line and its comments (S107:13893-13897, :1738-1739; V4 judges from DEPLOY_STARTED) are claimed by both partA and partT (record defect D07:17321). The V4 constant comment 'none is known in 5.18.98 through 5.18.107' (S107:1734) is also claimed by both. Give each to one part.
  - Why: Two edits of one anchor: whichever runs second stops the derivation.
  - Evidence: partA must_change 7 and 12; partT must_change (RECORD DEFECT D07:17321, and V4 in its E list)
- These migration texts are claimed by both partMG and partT: OF-M2's 'holds none line' (S107:10517), VN-M1 and OF-M1's 'adds only 092' (S107:9808, :10510), and QF-CA1's FAIL text (S107:8707). R7's texts are claimed by four parts: partMG (db_judge FAIL and ok, S107:12052-12079), partR (R7 header, S107:12038), partT (R7 comment, '(on a first deploy, 092's row added…)') and partH (stage R's line, S107:716-719). partZ's T8_GONE must be lifted in the same change.
  - Why: These are overlapping rewrites of the same lines.
  - Evidence: partMG must_change ('Revert the adds only 092 texts', R7), partT must_change (texts naming 092), partR must_change (R7 header), partH H10
- These are claimed by more than one part. '/root/dnb-sales' beside set_config commands (S107:8992, :9112, :16124): partR, partDV and partH. QS's comments and QS-G1's ok line (S107:11706-11752): partB, partT and partL. A0's ok line (S107:12275): partB (KEPT_NAMED and CHANGED_NAMED) and partMG (the migration clause). Q-G1's and Q-CA1's ok lines (S107:12495, :14463): partB, with partT asking. R6's two needles and AC_L1_SUMS: partB, with partL asking.
  - Why: Each needs one owner, or the texts will be edited twice or by nobody.
  - Evidence: partR must_change (/root/dnb-sales); partDV must_change 3; partH (Your steps); partB add (QS); partT must_change (QS-G1); partL open questions
- partMG retires the QF_COPY_UNIX state line (S107:13875-13877). partT wants the VN-CA4 --after-only defect (D07:17340-17342) fixed, and partMG's open question would keep QF_COPY_UNIX for it. Resolve by OF-CA3's existing form: in --after-only it prints one note saying the deploy run judges, and reads no baseline (S107:10549-10557). VN-CA4 gets that MODE branch and needs no state line.
  - Why: Without this, one part removes the input the other part's fix assumes.
  - Evidence: S107:9811 (VN-CA4 passes ${QF_COPY_UNIX:-0}), :9853 ('${QF_COPY_AT:-not taken}'), :10546-10557 (OF-CA3's after branch)
- partSA may retire the settings-text reading (SA_TXT_V9, the 'sa' mode). partR's rb_pre108 item 6 needs a v10 reading through that mode and partSA's constant. They must decide together: keep 'sa' with SA_TXT_V10 = fb5bf654fb7f, or retire both.
  - Why: Otherwise either a reader with no constant is left, or a constant with no reader.
  - Evidence: partSA must_change 1 and open question 1; partR must_change (rb_pre item 6) and open question 7
- partR's open proposal to say 'rolling back further to 5.18.106 is deploy-5.18.107.sh --rollback' conflicts with partZ's Z14 NONE rule carried one release on, which would ban 'deploy-5.18.107.sh'. partR's capitals sentence ('a redeploy refuses while it reads on' or 'would put it in force') is settled by partNS: NS-G1 judges the two new switches and refuses.
  - Why: Both must be settled before partZ is written.
  - Evidence: partZ.py:95; partR open questions 1 and 5; partNS must_change 1
- partDV asks whether partH prints the §QF.16 on pair at all. partZ's Z16 requires the owner's steps printed once each, in order, after a PASSED --after-only. One decision must drive partDV, partH and partZ together.
  - Why: Otherwise Z16 refuses whichever choice partH makes.
  - Evidence: partDV open question 2; partZ.py:256-266

**Retires.**

**Added.**

**Open (answered by §QF.15.3).**

## critic:design, base and process — what the derivation is built against

**What it did for 5.18.107.** derive107 derived from a written design, root docs/76 §T.1–§T.16, against a pin that was one commit on bf29cbd.

**Carried unchanged.**

**Must change.**
- The design the derivation cites does not exist yet. Root docs/77 is not in the repository (docs/ holds 76 as its last design). The draft (the docs/77 draft:12) has only a pointer: '§QF.15 is the deploy script'. Every part cites 'root docs/77 §QF.15', and partH's OWN CHECKS, partZ's Z17 texts and the TD decisions (drain retired, NS-G1's keys, MG-G1's absent branch, ME-CA2's membership, COPY_MARK, PREV11) all wait on it.
  - Why: 5.18.107's parts were edits of a design with its TDs decided first. Here the open questions in every part are §QF.15's undecided points.
  - Evidence: ls docs | grep '^7[6-9]' → 76 only; qfb/docs77-draft.md:12
- The build worktree b108 now stands at 4aeac26, 12 wip commits on 771a3c1, not d21925f and 11. 4aeac26 changes tests/fixtures/r108_revert.php by one line ('MQF1–MQF73') and SAFETY.md. The delta's 46 paths are unchanged, and the r108_revert control count is still 17 (measured at both commits). Every count the parts quote 'at d21925f' must still be re-read on the squashed release commit, as partA says.
  - Why: The map's figures come from an older tip than the current one.
  - Evidence: git -C b108 log --oneline 771a3c1..HEAD | wc -l = 12; git diff --stat d21925f 4aeac26 (SAFETY.md, r108_revert.php)

**Retires.**

**Added.**
- In the derivation (partH), assert that the root scripts the owner's steps print exist on BRANCH with the readings they name: scripts/part-e-readings.sh with N-QF13, and scripts/dnb-ai-check.sh with scripts/lib/ai_check.php's QF-CK1–QF-CK3. Both are present now (ai_check.php names QF-CK 6 times). For §QF.16 step 1 ('keep a copy' of the three texts and the two KB rows), step 7 (the switch-on wording) and the switch-off restore, say in the summary that no command exists. Never print scripts/tax-wording-restore.sh for them: it restores the pre-11 Dec 'UCC' values.
  - Why: A printed command that does not exist, or restores the wrong values, is worse than none. Neither file is in the release commit (wip/release-5.18.108.patch holds 46 plugin paths, no root file).

**Open (answered by §QF.15.3).**

