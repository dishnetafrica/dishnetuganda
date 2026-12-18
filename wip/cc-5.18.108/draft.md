## 11–18 Dec — 5.18.108: on Uganda, the assistant's quotation carries every field of the staff order summary (Part QF): both fees, One-time, First month and the monthly amount after it, Total, the payment lines and "Reply YES"; a YES or a payment claim hands the chat to a salesperson; the staff summary's monthly fee leaves One-time; an archived plan leaves the assistant's list and the price feed (live at the copy, no switch). Every new switch is off, there is no migration, and South Sudan is unchanged. `release/5.18.108` = `3767406`, one commit on 5.18.107 (`771a3c1`), re-cut twice for test fixes only: cut 1 `ba8f787` (11 Dec), cut 2 `f8881d4` (13 Dec), cut 3 `3767406` (14 Dec). Pushed 18 Dec on the owner's word, and deployed the same evening (copy 19:33:49 UTC): PASSED, 239 ok, 0 failed. `scripts/deploy-5.18.108.sh` (`309111b`) is pinned to it. None of the release suite's failures is a runtime defect: pass E3 on cut 1 is classified, and passes E5 and E6 on cut 3 each failed only the known 13, line for line the same. The rehearsal's record is in two parts (amendment R2: a run from scratch cannot finish in this container): chain2, 5.18.107's whole chain from scratch, then 5.18.108's sections from its end state on 18 Dec — 4,073 passed, 3 failed, the chain's three known ones; 5.18.108's own 522 passed, 0 failed. The `--after-only` (19:54 UTC) failed one check, QC-ON3, on uCRM data that predates the release (two standard quotations unusable since products 6 and 7 were repriced apart from their plans); the release is proven not to be its cause. The owner then decided: quote the plans as uCRM bills them (329,000 / 249,000), no Support Charges, and new tax wording, which supersede QF-O13, QF-O14 and QF-O15 and suspend the switch-on (§QF.16) for a redesign in 5.18.109. The owner then set products 6 and 7 to the plans' prices, and the second `--after-only` (20:18 UTC) PASSED, 158 ok, 0 failed, and the quarantine's `--check` (20:23 UTC) PASSED, 9 ok, 0 failed. 5.18.108 is deployed and checked; its switch-on is suspended for 5.18.109.

**Request.** The owner's request of 10 Dec, paraphrased with no customer data (root `docs/77` §QF, *Asked for*): the
assistant's WhatsApp quotation must carry every field of the staff order summary that uCRM's `quote.add` sends:

- the package lines: kit, plan, installation, the one-time fee, the mount and the monthly fee;
- One-time, First month, the monthly amount after it, and Total;
- the tax sentence, the payment lines and "Reply YES";

for both kits, each with its plan. The design found pre-existing defects (§QF.1, §QF.10.4):

- the live 5.18.107 block's totals leave out the one-time fee;
- its default tax line puts the regulator's fee inside the kit price, which is false since QF-O1;
- the assistant lists both fee products under HARDWARE as one-time (measured live on 11 Dec, N-QF1);
- the staff summary counts the monthly fee in One-time (D2).

The design is root `docs/77` (Part QF): doc 78 of the drafts at revision 4, reviewed four times (§QF.R). The owner's
decisions:

- **10 Dec:** D1–D4 and QF-O1–QF-O3 and QF-O9. QF-O4–QF-O8 and QF-O10 keep their defaults.
- **11 Dec**, after the readings: QF-O12–QF-O16 (§QF.11).
- **11 Dec:** *"QF alone first"*. 5.18.108 is Part QF only; Parts H, S, N, L, E and V/U move to 5.18.109 (§QF.12).

The build record is §QF.13. The release is §QF.14, the deploy script §QF.15, and the owner's steps §QF.16.

### Release notes (Uganda only; root `docs/77` §QF.1, §QF.12, §QF.13, the release's `SAFETY.md`)

Every runtime change sits behind Uganda's tenant test or a switch that only Uganda's tools set, so South Sudan runs
exactly as before (§QF.13.1).

- **The fee products** (`quote_fees_enabled`, off).
  - The catalogue names the two fee products on both kits, one one-time and one monthly (`assets/shop/catalogue.json`).
  - `lib/FeeProducts.php` splits the uCRM rows named like them out of hardware. Each gets a status: ok, missing,
    duplicate, unpriced or unfit. Unfit means taxable, a tax id, or an invoice label unlike the name.
  - The prompt lists them under FEES, never under HARDWARE as one-time (`lib/DishNetAiBrain.php`,
    `lib/BrainContext.php`).
  - The same switch gates:
    - the guard's new sums;
    - the staff summary's split;
    - the feed's inactive-plan skip;
    - `KitTaxNote::FEE_NOTE`, used when `ai_fact_kit_taxes` is unset.
- **The full layout** (`connection_quote_full_enabled`, off). It needs Q and `quote_fees_enabled` on, and
  `set_config` refuses the other order (§QF.8.1).
  - `lib/ConnectionQuote.php` writes six lines per option, in the staff summary's order. The plan line and the
    monthly fee's line say "per month".
  - Then come:
    - One-time, "First month: … (then … per month)" and Total;
    - the tax line `QuoteTaxLine::TEXT`;
    - the payment lines, after a fixed lead-in;
    - "Reply YES 1 / YES 2".

    The website chat has its own closing.
  - One-time now includes the one-time fee. The monthly amount includes the monthly fee, on both kits.
  - Any fee in doubt is a fee refusal: the colleague line, a hand-over and one daily staff alert. It never falls back
    to the model's own price list (§QF.3.6, R5).
- **YES and payment.** These need both switches on, and work on WhatsApp only. The settings are
  `connection_quote_yes_hours` (72), `connection_quote_yes_reply` and `connection_quote_yes_reply_unsure`.
  - The placed quotation is recorded in the reply's metadata (`cq`).
  - Within the window, the message is read before the model is asked. A YES is read by `lib/QuoteYes.php`; a plain
    statement that the customer has paid, by `lib/PaymentClaim.php`.
  - Either gets a fixed reply and a hand-over on its own key (`escalate:conv:<id>:yes|paid:<row>`). The alert names
    the option and both fees, and the chat shows "Needs Reply".
  - A question about paying is never taken as a claim. No code records or matches a payment.
  - On any doubt or read error, the model answers, with one log line.
- **The staff summary** (`webhook.php`, under `quote_fees_enabled`).
  - The monthly fee leaves One-time and joins "then … per month".
  - When any part is unknown, no "then" is printed (R4).
  - Where an inactive plan shares a name with an active one, "then" reads the active one (§QF.5).
- **The follow-up scan** (under `connection_quote_full_enabled`) reads only the model's own words, with the operator
  texts stripped (`lib/FollowUpPolicy.php`).
  - The word "UCC" in our own tax line no longer closes a follow-up as "escalated" (§QF.7.3).
  - The cost was measured on 11 Dec: 314 of 321 escalated closes in 30 days were for that word (N-QF11).
  - A paraphrase in the model's own words still closes one (§QF.10.4).
- **Archived plans, live at the copy, with no switch.** On Uganda, a uCRM service plan marked `archived` exactly
  `true` leaves the assistant's plan list and the public price feed. The staff forms already leave it out (§QF.12).
  - Only plans already archived today are affected at the deploy. N-QF13 reads them before the deploy.
  - The deploy stops if an archived plan is one that Part Q's catalogue names (QD18).
- **No migration**, and no setting is written by the release. Both switches read off when absent. With both off,
  5.18.108 behaves exactly as 5.18.107, except the archived-plan skip (`SAFETY.md`, rule 4).
- **Not in this release:**
  - Parts H, S, N, L, E and V/U (5.18.109).
  - The plan operation and the monthly surcharge in uCRM. These are the owner's own acts, in the switch-on session
    (QF-O15, QF-O16, §QF.16). No script in this repository writes uCRM.
  - The switch-on wording. It is two scripts of their own, `scripts/qf-wording-switch-on.sh` and
    `scripts/qf-wording-restore.sh` (QD25, `3302c88`). Rehearsed on the first cut: 34 passed, 0 failed, and 15
    weakened copies each caught.
  - N-QF13 in `scripts/part-e-readings.php`, and QF-CK1–QF-CK3 in `scripts/lib/ai_check.php`. Both run from the
    development branch (§QF.13.1, §QF.13.6).
  - The website chat has no YES check, and the external brain gets no FEES list (`SAFETY.md`, *Known limits*).
- **Files:** 52 differ from `771a3c1`: 41 changed and 11 added; 3,671 lines added and 67 removed
  (`git diff --name-status` and `--stat 771a3c1 3767406`).
  - Runtime: 20 changed and 3 added (`lib/FeeProducts.php`, `lib/QuoteYes.php`, `lib/PaymentClaim.php`). Plus
    `SAFETY.md` and `manifest.json`, whose version line goes 5.18.107 → 5.18.108.
  - Tests: 19 changed and 8 added. They include the 5.18.108 boundary, `tests/fixtures/r108_revert.php`, judged by
    section YB.
  - The deploy script checks the 492 files of 5.18.107 that the release must not touch (`PREV_KEPT_N=492`). The figure
    was 495 at the first cut (§QF.14).
  - The work record `wip/release-5.18.108.patch` is `git diff 771a3c1 3767406`, byte for byte (sha256
    `5617cec7a8fe3d02…`).
- **Every new switch is off.** The owner's steps are §QF.16.
  - **Before the deploy:** N-QF13.
  - **After a PASSED `--after-only`, in one session** (numbered as §QF.16 numbers them, and as the deploy prints them):
    0. N-QF13 again.
    1. The monthly surcharge in uCRM.
    2. The plans: the old ones renamed, the new ones created at once under the exact names, and only then the old ones
       archived (a, b and c, kept to minutes).
    3. The billing check, on a test client holding only staff contacts. Its service is ended and deleted before
       uCRM's next invoicing run.
    4. The standard quotation records checked for both fees.
    5. `quote_fees_enabled`, then `connection_quote_full_enabled`.
    6. The wording.
    7. The checks.
  - **A Part QF fault after the switch-on** is remedied by switching off `connection_quote_full_enabled` alone (QD32).

### Tests, the script, the rehearsal

- **The release's sections.**
  - The new sections of `tests/test_quote_followup.php` are QB, QG, QY, QV, QT and YB. There is also section QF of
    `tests/test_quote_summary.php` (§QF.13.2).
  - 73 weakened copies, each caught: QB 14, QG 8, QY 39, QV 1, QT 2, and the summary's 9 (§QF.13.3).
  - The older boundaries are re-pointed on purpose, never weakened. One older test, M02, is re-dated for the
    calendar, not for this release.
- **Two build reviews (11 Dec)**, each finding sent to a verifier that tried to refute it.
  - **The first:** R-1 and R-2 confirmed and fixed, and one finding refuted (§QF.13.4).
  - **The second:** 23 findings, 21 confirmed and 2 refuted. Every confirmed one is taken (§QF.13.6).
- **The three cuts** (§QF.14).
  - **Cut 1:** `ba8f787`, 11 Dec.
  - **Cut 2:** `f8881d4`, 13 Dec. It is cut 1 with three test files corrected and nothing else, still one commit on
    `771a3c1` with its message unchanged.
  - Suite pass E3 found the three. Each was a test that 5.18.108's own change left stale, never a runtime defect:
    - `tests/test_quote_tax_line.php` required `set_config`'s help for `ai_fact_prices` to recommend the quotations'
      sentence. That help was reworded on purpose (M-QF4): the old one named "UCC", an escalation word. The test now
      requires the switch-on sentence, and the UCC wording gone.
    - `tests/voice_media/mutants_K.php` (V34a, V34b) anchored on a line that no longer exists: it was found 0 times,
      because `Handover::escalate` now passes the turn's key. Re-pointed; what each copy weakens is unchanged.
    - `tests/voice_ack/mutants_F.php` (V34w-b) anchored on a line found twice, because `escalateYes()` calls
      `Handover::escalate` with the same arguments. The anchor now runs to `escalate()`'s own last line.
  - The delta went from 49 files (38 changed, 11 added; 495 kept) to 52 (41 changed, 11 added; 492 kept). The runtime
    files are unchanged.
  - **Cut 3:** `3767406`, 14 Dec. It is cut 2 with three entries added to `tests/fixtures/r108_revert.php`, and nothing
    else.
    - Cut 2 had changed the three test files without declaring them in its own boundary's list, `R108_DECLARED`.
    - Pass E4 on cut 2 found it: `test_log_mask` D1 walked 91 files where it should walk 89, and D4 failed with it.
    - The delta's counts are unchanged, and the tree outside `tests/` is cut 2's byte for byte.
    - Cut 3's own check ran every runner that reads a revert layer (eleven), and the three files, each alone: 7,433
      passed and 6 failed, the six date-aged lines only. D1 reads 89 files again, and section YB exactly 52 declared
      entries (§QF.14, §QF.14.1).
- **Suite pass E3 on cut 1** (13 Dec 06:41:53 – 12:04:44 UTC, a Sunday): 317 files, 24,240 passed, 30 failed
  (§QF.14.1).
  - The pass ran beside the rehearsal's chain1. That breaks the rule that a suite pass runs alone (known limit 6).
  - Each of the 30 is classified. The uncertain ones were re-run alone on cut 1 and on `771a3c1` in the same hour
    (12:05–12:40 UTC). Two read-only readers checked each, the second set to refute the first, and every verdict was
    upheld:
    - **7, the container-only checks:** `test_install_authorisation` ×2, `test_mail_quote`,
      `test_migration_integrity` and `test_secure_file` ×3.
    - **4, 5.18.108's stale tests:** the three files above, corrected in cut 2. Afterwards `test_quote_tax_line` and
      `test_voice_media` each pass alone (29/0, 255/0). In `test_voice_ack`, V34w-b passes; its only failures are the
      six date-aged lines below (336 ok, 6 failed).
    - **12, the clock:**
      - `test_pilot_safety` ×8 (*"NOT RUN: it is Sunday between 07:00 and 19:00 UTC"*);
      - `test_sales_followup_tool` CK12 and `test_wa_send_budget` HK11 ×3. The send window is shut all of Kampala's
        Sunday.

      Each fails the same way on `771a3c1`.
    - **6, date-aged:** `test_voice_ack` L05, O05 and P04. Their fixed fixture dates fall foul of a prune that runs on
      the real clock. `771a3c1` fails exactly these six in the same hour (336 ok, 6 failed). They are 5.18.107's
      tests: named here, not fixed in this release.
    - **1, load:** `test_pdf_link_token`. It passes alone (73/0).
  - **None is a runtime defect of 5.18.108.** The records are `wip/suite-5.18.108/E3-rerun7-summary.txt` and
    `E3-classification.json`.
- **Pass E4 on cut 2** (14 Dec 14:51 UTC, alone). It was stopped at 16:14 UTC at file 166 of 317, with 10,982 ok and 4
  FAIL.
  - Two FAILs are `test_install_authorisation`'s, container-only.
  - The other two are `test_log_mask` D1 and D4: cut 2's undeclared tests, fixed by cut 3.
  - It was stopped rather than run on, because every later boundary that walks `tests/` would have failed for the same
    cause.
- **Pass E5 on cut 3** ran 14 Dec 20:12 to 15 Dec 02:09 UTC, alone, on a weekday: 317 files, 24,282 passed and 13
  failed (§QF.14.1).
  - **The 13, all known:**
    - the seven container-only checks, exactly as E3 had them;
    - the six date-aged `test_voice_ack` lines.
  - **Nothing else:** no clock-dependent failure and no load failure. D1 reads 89 files, and section YB exactly the 52
    declared entries.
  - `test_customer_pwa` again left its `php -S` server running, a test leak; it was stopped by its pid.
- **Pass E6 on cut 3** ran 15 Dec 02:10 to 08:28 UTC, alone: 317 files, 24,282 passed and 13 failed. These are
  **E5's 13, line for line**. With E5, this makes the two clean passes on cut 3.
- **`scripts/deploy-5.18.108.sh`** (`309111b`).
  - It is derived by 349 asserted edits on 5.18.107's script (`abf0a25`, 16,306 lines). It has 16,463 lines, sha256
    `e0851a10aeb3714d…`, and was derived twice on cut 3, byte for byte the same (§QF.15.1, §QF.15.7).
  - It differs from cut 2's script (`4a95858`, `3aeea3a7…`) in 4 lines only:
    - the pin, and its full form;
    - the comment naming the pin;
    - `r108_revert.php`'s sha256.
  - Two things in the derivation changed for cut 3, each recorded:
    - Z23 no longer reads the pin's all-digit short id as a new number.
    - partB's measured values were re-measured on cut 3, and came out identical to cut 1's.
  - **Its design** is §QF.15, decisions QD1–QD31. The design review of 11 Dec had two lenses, each finding sent to a
    refuter: 22 findings, 13 confirmed, 9 partly confirmed, none refuted. All were taken, adding QD32–QD34
    (§QF.15.6).
  - **The work list** was a map made by six read-only readers: 14 parts and a completeness critic, about 170 changes
    and 75 questions.
  - **The derivation review** had two lenses, each finding sent to a refuter: 9 findings, none refuted, 4 confirmed and
    5 partly.
    - A fix check then found 8 small new defects.
    - Two more came from the rehearsal's design: QF-N5 counts only master's own lines (QD19), and QD6's note names its
      own reading.
    - Every finding was fixed in the derivation's parts, never in the script.
  - **On cut 2,** the driver refused first, as it must: *"Git reports 11 added and 41 changed, not 11 and 38"*. Three
    parts' expectations then moved, each asserted.
  - Every derivation, cut 3's two included, passed partZ's Z1–Z24, which run inside it with their weakened copies (56,
    counted on cut 1) and stop it on any failure; and keepcheck108's K1–K7 with their 135 weakened copies and 19 pass
    controls. The folder check with its three weakened copies, and `bash -n`, hold too.
  - **PERSONA measured (QD23, 14 Dec).**
    - It was measured by the rehearsal's measuring mode, `REHEARSE_MEASURE108`. That mode is never a record. It started
      from a development snapshot of 5.18.107's chain, run alone.
    - The run built production's state on cut 2, with K, Q and W.1 on in the files and the store row: 52 ok, 0 FAIL.
    - Both signatures read `cases=12 same=12 differs=- control=same base-ignores=no`. That is 5.18.105's carried
      value.
    - It was measured on `f8881d4` on PHP 8.3.6, because the rehearsal's container has no PHP 8.1: the stand-in
      docker runs the host's php. Production runs 8.1.34.
    - `persona108.py` wrote the values into partT by asserted edits, after a dry run.
  - **On cut 2 (`4a95858`), derived twice without `DERIVE_ALLOW_EXPECTED`, byte for byte the same (sha256
    `3aeea3a7…`).** Those are the bytes of cut 2's interim build (also derived twice), because the measured value equals the carried one and the script's comment
    already called it measured; only the driver's status moved from expected to measured.
  - **What it never does** (§QF.15.4): it writes no setting, runs no switch and changes nothing in uCRM, and its
    rollback writes nothing. The rollback goes to `771a3c1` with no drain (QD15).
- **The rehearsal** (QD31; `wip/rehearsal-5.18.108/design.md`), at `scripts/harness/deploy-5.18.108/` (committed since `2ac121d`).
  - **Chained on 5.18.107's.** It cuts 5.18.107's `rehearse.sh` at its 107-10 heading and sources that part. A record
    run therefore replays the whole chain, from the quarantine through 5.18.93 … 5.18.107, then 108-pre to 108-10.
  - **It models production as it is now:**
    - `771a3c1` live, with 092 applied (88 ledger rows);
    - K, Q and W.1 on;
    - the settings text v10;
    - the interim tax sentences;
    - archived plans in the fake uCRM, flagged both `true` and `1`.
  - **Built in parts** from two maps, of the mechanics and of the cases.
    - Read-only agents drafted part 1, `rh108q.py`, `rh108-seed.php` and parts 2–8.
    - Each part's questions were settled in the build notes before it was integrated.
    - `callcheck108.py` checks that every harness call is defined and every quoted text is registered.
  - **Reviewed five times, each finding sent to a refuter** (reviews 4 and 5 below, under the trials).
    - **Review 1** (before any trial, 13 Dec): 20 findings, 18 confirmed (2 blockers, 3 majors, 13 minors), 1 partly
      and 1 refuted.
      - They were fixed by 59 anchored edits, applied all or nothing, and three follow-ups.
      - After the fixes: callcheck108 found 0; the harness is 4,785 lines; its 450 registered texts were counted
        against the cut-2 build.
    - **Review 2** (the measuring path): 9 findings, 5 confirmed and 4 partly. They covered the measuring path's
      checkout, head and untracked harness, devres108's PID remap, and seq108 v2.
    - **Review 3** (the fix edits): 5 findings, 3 confirmed and 2 partly. `wleft108` now spares `.qpin.sh`, and
      `KITA108` controls itself.
  - **Development runs, not a record.**
    - **chain1** was started on 13 Dec beside suite pass E3. A container restart ended it at about 16:30 UTC, with 19
      FAIL lines. Three are known limit 10's (98-0, 99-0, 100-0); every other one is known limit 6. No snapshot was
      taken.
    - **chain2** ran alone, from 13 Dec 16:33 to 14 Dec 05:03 UTC, into snap2: **3,551 ok, 3 FAIL**.
      - The three FAILs are known limit 10's: 98-0, 99-0 and 100-0, all before 5.18.107's sections.
      - Every chain1 failure from the overlap with the suite passed.
  - **Two fixes on 14 Dec, from the development runs** (`f156e4d`):
    - **seq108 v2 waited 30 minutes for nothing** after the chain ended. Its `pgrep -f devsnap108` matched a watcher
      whose filter held that word.
      - v3 writes every pattern so that it cannot match its own text (`devsna[p]108`).
      - A watcher must not name the programs the sequencer waits on.
    - **devres108 refused snap2 at once** (rc 2, nothing changed).
      - The snapshot held the container's own log, `environment-manager-<n>.diag.log`, which was still being
        written. Unpacking would have overwritten the live file.
      - devres108 now skips that log in its check and excludes it when unpacking. Shown on snap2: 53,265 members
        became 53,264; the control without the pattern lists the log.
      - devsnap108 leaves such files out of a new snapshot.
  - **Development trials** of the harness, from snap2:
    - Each ran alone, by devres108, from snap2 (5.18.107's chain run alone). The measuring run took cut 2's interim
      build (sha256 `3aeea3a7…`, the bytes later committed as `4a95858`); trials 1–3 ran the committed script
      `4a95858`; trial 4 ran the cut-3 script `309111b`. Each RESULT counts the snapshot's 3 FAILs (known limit 10) beside 5.18.108's own sections.
    - **The PERSONA measuring run** (05:38–05:41 UTC; MEASURE ONLY, never a record): 52 ok, 0 FAIL.
    - **Trial 1** (06:04–09:00 UTC, the harness before review 4): 4,072 passed, 3 failed; **5.18.108's own sections 521
      passed, 0 failed.** Its own runs settled review 4's one watch item: 7c, 7d and 7e2–7e5 read PASSED, exit 0.
    - **Trial 2** (09:01–11:57 UTC, review 4's fixes): 4,073 passed, 3 failed; **own 522 passed, 0 failed** (108-pre11f,
      A14's copy time, the one new check).
    - **Trial 3** (11:58–14:49 UTC, review 5's fixes too): 4,073 passed, 3 failed; **own 522 passed, 0 failed.** The
      harness committed for the record run as first planned (`2ac121d`: 4,845 lines, sha256 `c472af91…`, 456 registered
      texts) is byte for byte trial 3's. Trial 4, the three attempts from scratch and trial r2 ran it; the record's
      part 2 ran `eeefafa`'s (4,853 lines, `35a5b59f…`).
    - **Trial 4** (15 Dec 08:30–11:55 UTC, after E6, on the cut-3 script `309111b`; the harness byte for byte `2ac121d`'s):
      4,072 passed, 4 failed; **own 521 passed, 1 failed: 108-0a**, an artifact of a development trial. The trial's
      clone is snap2's, which predates cut 3, so the pin's short id did not resolve to its full form before 108-infra
      fetched the release branch. A record run clones the checkout at the chain's start, every branch included, so its
      clone holds cut 3 from the beginning. Every other check of trial 3's passed again. `post108` refused the record
      run on the FAIL line, as designed, and the record run was started by hand.
  - **The design review of the built harness:**
    - **Review 4** (the built harness, during trial 1; two lenses, coverage and soundness, each sent to a refuter): 9
      minor findings, 6 confirmed and 3 partly. Checks that could not fail (absences of count-0 texts with no positive
      control; leftover counts blind to older copies; a hook never armed at its moment) and readings the design names but
      the harness did not take (A14's copy time, QD34's cache clause, three `--after-only` verdicts, unread places in a
      digest). Fixed by 70 anchored edits from two read-only agents on disjoint findings, each checked adversarially (68
      ok, 2 corrected), applied all or nothing (`1e0d15d`).
    - **Review 5** (those 70 edits): 7 minor findings, 1 confirmed, 5 partly and 1 refuted; 14 anchored edits
      (`cca3deb`). Trial 3 exercised every reading reviews 4 and 5 added.
  - **The record, in two parts** (amendment R2, `wip/rehearsal-5.18.108/design.md` §E, `c1e16ea`):
    - **Three attempts from scratch did not finish.**
      - Attempt 1 (15 Dec 12:00 UTC, `e07e26b`) was killed by a container reboot at 12:38, in 97-pre (513 ok, 0 FAIL).
      - Attempt 2 (18 Dec 01:46, `3553c49`) was stopped by hand at 02:23. Its 97-3 failed on attempt 1's leftover
        control folder in `/tmp`, which my clean-up after the reboot had missed.
      - Attempt 3 (02:28, `af6118f`) was killed by a container reboot at 03:37:45, in 99-1 (1,231 ok; only 98-0 and
        99-0 failed, as known).
    - **Why two parts.** 5.18.107's record took 14 h 28 min, and 5.18.108's sections add about 3½ hours. This container
      ends a session at a hard 12.5 hours, and it was rebooted at other times; each reboot killed the run in progress.
    - **Part 1 is chain2:** 5.18.107's whole chain, from scratch and alone, on `6cbd536` (13 Dec 16:33 – 14 Dec 05:03
      UTC): 3,551 ok and 3 FAIL, known limit 10's. No file the chain reads has changed since: not one older harness,
      not one older deploy script, not the plugin tree.
    - **Part 2, attempt 1** (trial r2, 18 Dec 04:13–06:28 UTC, on `c1e16ea`): 4,067 passed, 9 failed. Three are the
      chain's; six are 108-8's, all from one harness race. 108-8o's quarantine `--check` began in the same clock second
      as its rollback's copy (18:00:11 on the rehearsal's clock, 2 Feb 2027), so A14 refused the `--redeploy` after it — rightly, since their order cannot
      be told — and five more checks followed from that refusal. Every case after step 8 passed. The harness now
      waits one real second before every `--check` from 5.18.108's sections on (`eeefafa`).
    - **Part 2, attempt 2: the record** (trial r3, 18 Dec 06:30:44–08:48:00 UTC, on `a5913ab`; the harness 4,853
      lines, sha256 `35a5b59f…`; the script `309111b`'s, sha256 `e0851a10…`). It was declared as the record's second
      part before it started. **4,073 passed, 3 failed — the chain's three, all before 5.18.108's own sections;
      5.18.108's own 522 passed, 0 failed.** The end state: 5.18.108 serving, K, Q and W.1 on, Part QF off, the three
      tax texts interim. No line of its log reads "command not found", "unbound variable" or "syntax error".
- **Pushed:**
  - 18 Dec 10:37:49 UTC, on the owner's word (*"Push the release"*): `release/5.18.108` → GitHub, a new branch; the
    remote reads `37674067984649cbadd906f8f27d03886e3ce207`, cut 3.
- **`--check`:**
  - **N-QF13** (`scripts/part-e-readings.sh`, read only, 18 Dec 19:20 UTC, installed `771a3c1`): 8 service plans, each
    carrying `archived` as a boolean, every one `false`: **archived exactly true 0**, so the deploy has no archived plan to
    leave out and none of Part Q's. K, Q and W.1 on; the settings text v10; both fee products present and passing. One
    reading NOT READ: uCRM's surcharge list answered something that is not a list (exit 3). That list matters only for
    the switch-on's plan step (§QF.16 step 0), so it is looked into before then, not before the deploy.
  - **The `--check`** (18 Dec 19:23 UTC, the server's checkout at `3d13cf8`, installing `3767406`): **GO — 81 ok, 0 failed,
    68 notes**; uCRM asked 43 GETs and nothing else; nothing changed. Among them: A0 the delta exactly 5.18.108's 52
    files, each the reviewed one by sha256; BR1 and Q-G1 the installed plugin 5.18.107 byte for byte (1,846 files); A2
    PHP 8.1.34 accepts every changed file; A10 the pin builds 5.18.107's prompt for all twelve conversations; A14 the
    quarantine's `--check` of 30 Nov 19:17 PASSED, after 5.18.107's copy; MG-G1 092 whole; NS-G1 Part QF's two
    switches off in all four places (K, Q and W.1 on, reported); SA-G1 no plan archived exactly true; LM-G1/LM-G2,
    Z1/Z2 hold. The notes are the carried ones: Q-G5 and QL-N2/Q-N3 (no recent uCRM quote to read back), QF-G2's 071
    checksum history, QC-N5's stock titles. One note was not raised at the time: QC-N2 read the uCRM catalogue's two
    standard quotations **2 defined, 0 usable** (see the `--after-only`).
- **The deploy:**
  - 18 Dec, on the owner's word, one command (backup `backup-20261218T192824Z`): DEPLOY typed, the copy at **19:33:49
    UTC**, the container serves `3767406`. **PASSED — 239 ok, 0 failed, 94 notes**; uCRM asked 58 GETs and nothing
    else; nothing called or sent on Evolution, WhatsApp or Splynx. Among them: R1 the 52 files as `3767406` has them (11
    new) and the manifest 5.18.108; Q-CA1 the 492 kept files still 5.18.107's; R5 the 716 files of earlier releases in
    place; R14 Domain B's 363 files unchanged; R7 no migration (the ledger's last row 092, the file's size unchanged);
    NS-B1 Part QF's two switches off in all four places, LK-B1/LK-CA1 every ladder key as found (K, Q and W.1 on);
    SA-CA1 no plan archived exactly true, so none leaves the list; V1–V13 the public pages, V4 no fatal or parse error;
    R23, BA2 and CA2 cash in hand the same to the last digit in all 8 cells; R13 the event queue lost nothing (6,960, all
    done); Z1 the vault unchanged, Z2 no residue. The rollback was not run.
  - Not yet conclusive, by design: R19 (the quarantine holds, but master had not yet run the retry job two minutes after
    the copy) and ME-CA1 (not every follow-up job had started and returned since the copy); both are the
    `--after-only`'s, from 19:53:49 UTC. ME-CA2's two jobs that load changed code, ai_reply and inbound_mail, started
    after the copy and returned (68 ms, 213 ms). LM-CA2 could not read the PHP log, as at stage A.
- **The `--after-only`:**
  - 18 Dec 19:54:17 UTC: **1 FAILED — 157 ok, 27 notes**; uCRM asked 32 GETs and nothing else. R19 the quarantine holds
    (master ran the retry job at 19:45:06 UTC, after the copy); ME-CA1 PASS (the four follow-up jobs ran at 19:55:07 UTC);
    R1, Q-CA1, R5 and R14 the installed files as pinned; R7 no migration; the seven ladder steps that are on each PASS
    (QF-ON0–QF-ON4, VA-ON1, VN-ON1, VN-ON2); Part QF's two switches off; Z1/Z2 hold.
  - **The failure is QC-ON3** (5.18.103's check of the uCRM catalogue's standard quotations): 2 of 2 cannot be used now.
    **It is not 5.18.108's.** The code that decides it is byte-identical in `771a3c1` and `3767406` (UcrmQuoteLines,
    UcrmCatalogue, UcrmQuoteLinks, CrmApiClient, QuoteOrganization); the two changed files it reaches change nothing on
    its path (PublicPriceFeed: `build()` only; ShopCatalogue: the same 20 accessory keys, measured); the deploy scripts'
    probe is byte-identical. Both releases' code gave byte-identical results over generated catalogues (2,000 here; over
    7,000 more by two independent read-only reviewers), and deliberately broken copies do change the result. It was so
    before the deploy: the 19:26 `--check` read QC-N2 "2 defined, 0 usable".
  - **The cause is uCRM's data.** Products 6 and 7 (Residential, Residential Lite) were repriced to 285,185 and 203,704
    between 1 and 10 Dec while their service plans stayed at 329,000 and 249,000 (N-QF2, N-QF13). The staff forms then
    refuse both plans (`price_differs`) and both products as hardware spelled like a plan (`like_plan`): plans offered
    5 → 3, and both standard quotations, which name those plans, unusable. A replica reproduces every 18 Dec count from
    that one cause. Which plan each standard names is on the server's sheet only (inferred: Standard with Residential,
    Mini with Lite).
- **The owner's decisions (18 Dec, after the `--after-only`):**
  - New customers are quoted the plan price uCRM bills: Residential 329,000, Lite 249,000. **Supersedes QF-O13 and
    QF-O15:** no new plans. The owner sets products 6 and 7 to those prices in uCRM; then the `--after-only` again.
  - *"If we are doing billed charges no need to put support charges"*: Support Charges is not quoted. **Supersedes
    QF-O14.** Part QF's two switches therefore stay off: its full layout puts Support Charges on both kits
    (`assets/shop/catalogue.json`), and the assistant's product list does not skip an archived product, so archiving it in
    uCRM would not take it out of the replies.
  - Remove "URA taxes and UCC charges are already in them" and design better wording. That sentence is
    `QuoteTaxLine::TEXT` (5.18.49, the owner's 27 Sep wording), a constant printed under the Total of every uCRM quote's
    WhatsApp summary, the app and KYC quotes' summary and the plugin's quote PDF, so only a release changes it; the uCRM
    PDF template's clause 2 is the owner's to edit in uCRM. The assistant's three tax settings hold QF-O12's interim
    sentence ("Kit prices include URA taxes. …", read 18 Dec 19:21), which settings change without a release.
  - The Regulatory Fee stays a plain one-time line (*"Plain fee line"*, over folding it into the kit price). Proposed
    wording, short and naming no tax office: under every quotation's Total "All prices are inclusive of all taxes.";
    the assistant "Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee." Designed for
    5.18.109 (docs/77 §QF.15.9).
  - The switch-on of §QF.16 is suspended: as written it would create the new plans and quote Support Charges. Its
    redesign, with the new wording, is for 5.18.109.
- **The second `--after-only`:**
  - 18 Dec 20:18:45 UTC, after the owner set products 6 and 7 to 329,000 and 249,000 in uCRM: **PASSED — 158 ok,
    0 failed, 27 notes**; uCRM asked 32 GETs and nothing else. QC-ON3: both standard quotations usable; the forms offer
    5 plans again, as on 30 Nov (20 not offered: 17 bad, 3 no product spelled like the plan); R19 the quarantine holds
    (the retry job ran at 20:10:06 UTC); ME-CA1 PASS. The run printed §QF.16's steps, which are suspended and were
    not followed.
- **The quarantine's `--check`:**
  - 18 Dec 20:23:35 UTC, with 5.18.108 serving: **PASSED — 9 ok, 0 failed, 2 notes** (K2: the container serves
    `3767406`, as expected; K7: `config.json` rewritten in `<plugin>/data` by its own writers, names only). K13: the
    retry job ran at 20:10:06 UTC, after the move, and nothing made a new database there; the kept file is unchanged.
