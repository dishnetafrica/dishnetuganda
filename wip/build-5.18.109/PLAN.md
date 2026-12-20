# 5.18.109 build plan: Parts H, S, N, L, E, V/U, FW and XT on 5.18.108 (`3767406`)

**Who this is for.** The engineer who builds 5.18.109.

**Where to build.** Cut a new branch, `release/5.18.109`, from `release/5.18.108` (`3767406`). Read code only from that commit, with `git show 3767406:dishnet-hybrid-sudan/<path>`. The working tree's `dishnet-hybrid-sudan/` is stale.

**Conventions.**
- Paths are relative to `dishnet-hybrid-sudan/` unless they start with `docs/`, `scripts/` or `wip/`. Those three are relative to the repository root.
- `W:` means `workers/AiReplyWorker.php` at `3767406`.
- "The draft" is `wip/design-5.18.107/77-uganda-price-hi-same-day-leads-5-18-108-draft.md`.
- FW is root `docs/80`, XT is root `docs/78`, QF is root `docs/77`.
- Item ids come from the six re-maps (H109-…, S-…, N-…, L109-…, E-…, VU-…). **BP-1 to BP-10** are new findings of this plan. Each was checked against `3767406`.

**Checked at `3767406` while writing this plan:**
- None of the eight parts is built. There is no `price_hi*`, `lead_ask*` writer, `existing_customer_*`, `followup_same_day_*`, `lead_contact_enabled`, `customer_standing_enabled`, `winback_ended_enabled`, `no_ai_tag_*`, `liveServices`, `strictServiceRows` or `tests/fixtures/r109_revert.php`.
- `migrations/092_wa_no_ai.sql` is still the last migration.
- Code line numbers:
  - QF's YES check is at W:331-335.
  - guardReply's final return is at W:1054.
  - `permittedAmounts()` is at W:1185. Its hardware-to-plan lines are W:1197-1269, and QF's fee-sum block is W:1270-1299.
  - The post-send `try` runs W:391-509, with `storeMessage` at :404, the flyer at :432 and the lead block at :434.
  - `replyMeta` is at W:2815.
  - `set_config`'s QF checks are at :572-601, with `$warn = []` at :603.
  - `FollowUpPolicy::threadText` is at :45-77, and `SCHEDULE` at :101.
- Part X's alert sites are at W:247 and :1751.
- The ruling R1 checks are `OfferSwitch::masterCheck`, `tests/wa_offers/I_job.php` I03 and `tests/test_cron_keepalive_order.php`.
- The release-layer files are `tests/fixtures/r108_revert.php` (R108_MARK, R108_DECLARED, R108_HELD, R108_SETTINGS) and `tests/quote_followup/YB_boundary.php`.

---

## 0. Read first: amendments after the critique (19 Dec)

The plan below is the workflow's text as it came back. A completeness critic then raised 16 findings,
`critique.json` RV-1 to RV-16. Each was checked against `3767406` or the documents it cites, and each one is
accepted. **Where this list and the text below disagree, this list wins.** Inline tags "(A-n)" mark the places it
changes.

**Checked by hand while folding the critique in:**
- BP-1 holds. `OfferSwitch::masterCheck` requires ruling R1's four lines to be the last four jobs.
  `tests/test_cron_keepalive_order.php`:96-100 also requires them straight after `notify_retry`.
  So the only place for a new job that changes neither check is before `notify_retry`.
- RV-2 holds. `BrainContext::build` writes `'name' => self::str($in['customer']['name'] ?? '')` (:173), and the
  CUSTOMER block prints `$cust['name'] ?? 'unknown'` (`DishNetAiBrain.php`:1676). An omitted name therefore prints a
  blank "Name: ".
- RV-3 holds. Draft §O, after the table: on 26 Nov the owner chose to hide the two plans that are not internet
  plans. docs/76:2149 deferred this to the next release, and no part of this plan carries it.
- **§3.4 is corrected.** The 5 Dec reading recorded N-E1 to N-E4, N-V1 to N-V3 and N-U1 (draft :1471-1486). **N-HL1
  to N-HL13's values are recorded nowhere in the repository.** None of them blocks M0 to M6:
  - `identity_enabled` decides NL-Z4 (M7);
  - `ai_crm_lead_sync` and its history decide BP-4, which stage A reads anyway;
  - the caps are set at the switch-on, not in the build;
  - the settings text's sha256 matters only when v11 runs.

  The owner re-runs `scripts/part-e-readings.sh` on `3767406` before M7, one command at a time with XT's steps.
- **BP-3 does not exist** (RV-16). The plan's findings are BP-1, BP-2 and BP-4 to BP-10. Nothing was recovered,
  because the plan's own text never cites a BP-3.

**The amendments:**

- **A-1 (RV-1): N and L are one milestone, M7.** The plan's M8 is merged into it.
  - Inside M7, L's `captureContact()`, its provenance (`crm_created_by_plugin`) and the closed-lead rule are built
    first, then N's predicates.
  - N-3, N-4, QF71 and MQF27 run in M7.
  - M7 waits on O-2, O-3 and O-7 together.
- **A-2 (RV-2): D-9 is replaced.**
  - The worker still drops an empty or phone-equal name before `BrainContext::build`, so `build()` stays shared and
    unchanged.
  - The CUSTOMER block prints "unknown" for an empty name too, on Uganda only, so South Sudan stays byte for byte.
  - Pinned by the sales line's "Name: unknown" case, and by the e-mail drafter's empty-name case on both tenants.
  - Recorded in docs/81 and put through B-2's review. The alternative is a flag from the worker that makes `build()`
    omit an empty name.
- **A-3 (RV-3): O15 is in scope.** The owner decided it on 26 Nov, so it is not asked again. It is designed in docs/81
  as its own item, and built in M5 beside FW's withhold, because both act on `FeeProducts::split` and `getProducts`.
  docs/81 settles:
  - the one plan list that the assistant, the website chat, the quotation builder and the public feed share, on
    Uganda only;
  - in force from the copy, like FW's withhold (recommended), or behind a switch;
  - its order relative to FW's withhold;
  - its tests, and a line in the after-copy checks.
- **A-4 (RV-4): stage A's migration rule** replaces "092 is the last migration applied".
  - Stage A accepts three states, and everything else is NO-GO with nothing changed:
    - 092 last, with 093 and 094 absent (a first deploy);
    - 093 and 094 both present and whole (a redeploy after a rollback);
    - 093 present and whole without 094, only if XT does not ship.
  - Before the copy, a trial through the pin's `MigrationRunner` on a copy of the book, with one negative control per
    migration (`neg092`'s pattern).
  - After the copy, MG-CA1/MG-CA2-style checks of the self-rows and the `migration.log` lines, and the ledger.
  - The rehearsal includes rollback → redeploy.
- **A-5 (RV-5): the `r109_outside` list is measured, not taken from M0's list.**
  - It covers every weakened copy whose section judges through the r109 → r108 → r107 → r105 chain and that plants in
    an `R109_DECLARED` file. The sections are XB, U, N, log_mask D/E, catalogue_direct I, quote_from_ucrm I and
    voice_ack H06.
  - It starts with XBM1, XBM4 and XBM6 (`lib/DishNetTools.php`, which Part E changes) and D4-w1 and E-w2
    (`cron_lead_alerts.php`:38, which Part L changes).
  - M0 adds r109 support to log_mask's `'unmarked'` check and to the quote_from_ucrm and catalogue_direct runners.
  - L's `cron_lead_alerts.php` hunks carry no 5.18.109 marker in lines 8-37.
  - Copies whose file no part changes are not given `r109_outside` (MI5 and MI7 today).
  - Each milestone re-measures, because `R109_DECLARED` grows.
- **A-6 (RV-6): U's recompute is extended in M7.** It also re-decides N's exit (b) and items 1–7b from the kept input,
  and merges the `turn` leaves.
  - The order, with O-3 answered "yes": Part E's check → U's recompute → `captureContact()` and its emit →
    `quotationYesTurn()` → when that returns null, N's strict item 3 → `askBrain`. NL-R8 belongs to the recompute.
  - With O-3 answered "no", `captureContact()` moves after a null `quotationYesTurn()`, and QF71/MQF27 flip.
  - The N-3 (ii), (ii′) and NL-R8 cases are in M7, not M3.
- **A-7 (RV-7): D-11 stands, because it is the only place R1's checks allow, and its cost is stated.**
  - A run of `no_ai_tag_retry` that uses up the cycle's budget makes master break at `$_m_deadline` and defer
    `notify_retry` and R1's four. Master's comment at :304 says the 5.18.104 block is last so that this never
    happens.
  - Mitigation: the job's `JobBudget` is capped well below `master_budget_seconds`. A case pins that a slow run still
    lets `notify_retry` start.
  - The same cost and the same case apply to H's `price_hi` job, which also sits before `notify_retry`.
  - docs/78 §XT.4.4, §XT.4.12 (its "before `offers_send`" case and copy) and review finding 10 are amended through
    B-2's review, not by an engineer decision.
- **A-8 (RV-8): V1's branch is kept.**
  - Win-back stays off at the deploy only if the re-read of N-V3 shows no sends. On 5 Dec it showed none.
  - If the re-read shows sends, V1 says to turn it on at the deploy. That conflicts with O-5 (after XT) and is then
    put to the owner.
  - If XT does not ship, O-5 means that H0c follows H0b, with Part X's list as win-back's only hold.
- **A-9 (RV-9): FW-G1's tag check follows docs/80's own words**: the deploy stops "until their numbers are on Part X's
  list".
  - Stage A reads the tagged clients with a full paged GET of uCRM clients, never the plugin's partial cache.
  - Positive control: the read sees clients, and finds the tag by its id or name. Otherwise it is INDETERMINATE,
    which stops the deploy.
  - It stops only for a tagged client with a number missing from Part X's list.
  - It prints counts only, never a number.
  - So both of O-11's remedies clear it.
- **A-10 (RV-10): XT's twelve open defaults go to the owner with XT-O3.** They are XT-O1, O5, O6, O7, O8, O10, O12,
  O13, O14, O16, O17 and O18 (docs/78 §XT.5).
  - They are asked in one question, when XT's readings come back and before M10.
  - Then docs/78's header and §XT.5 heading are made to agree.
- **A-11 (RV-11): two marker rules for every part.**
  - A 5.18.109 hunk that rewrites a line marked "5.18.108 … root docs/77 §" drops or rewords that marker.
  - A pure-deletion hunk gets a 5.18.109 marker comment at the deletion point.
  - ZB gains a weakened copy with a pure deletion and no marker.
  - The §2.1 `set_config` row is corrected: FW's digit-warning extension rewrites QF's :603-609, and `KitTaxNote`
    :33-49 is a deletion. MQF55 and MQF72's anchors at :577 and :594 are re-checked as unique after FW.
- **A-12 (RV-12): D-3 supersedes docs/77 §QF.7.1's "so do the bare fee prices".** The reasons are FW §FW.3.4 and H's
  "allowlist unchanged". QF34 is rewritten to assert `feePrices()`. The decision is recorded in docs/81 and put through
  B-2's review.
- **A-13 (RV-13): the hand-over rule from CLAUDE.md "Always".**
  - The rollback is its own command, printed alone, with its own log and its typed ROLLBACK question.
  - Each pre-rollback switch-off is its own command.
  - The rehearsal checks that the printed output never puts a deploy command and a rollback command in one block.
- **A-14 (RV-14): three steps move to the milestone that has their code.**
  - E's run of XT's suites moves to M10.
  - M6 builds H's write without O-7's clause, and M7 adds the clause, with its case and weakened copy.
  - U's N-3 cases move to M7.
- **A-15 (RV-15): L's switch-free behaviour is listed in full**, in §1's "from the copy" list and in §7.
  - On Uganda, a lead name equal to the phone counts as empty in `merge()` (item 2), plus item 12's name rules for the
    prompt, the follow-up and the quotation.
  - An after-copy check of the merge rule on a planted lead.
  - log_mask G18, G19 and E2 are among L's suites.
- **A-16 (RV-16):** see "BP-3 does not exist" above.
- **A-17: docs/81's first review (19 Dec, §R.4 R1-1 to R1-16) applies to this plan as well, and wins over it.** In
  particular:
  - item 7c is decided with items 1–7b, also in U's recompute, and gates only the question, never `captureContact()`
    (R1-1);
  - one YES-window resolver, `FeeProducts::yesWindowHours()`, serves QF, Part S and item 7c (R1-2);
  - O-1 is a **deferral** with `FollowUpService::defer`, never a skip (R1-3), and S-05's case is two cases (R1-4);
  - QF66b stays on planted rows, and the real-path case becomes a 7c case (R1-5);
  - the H2 and H3 test numbers carry no `cq_yes` and no live `cq` (R1-6);
  - `price_hi` and `no_ai_tag_retry` both go immediately before `notify_retry`, in that order, each on a budget of
    `$_m_deadline` minus a reserve for `notify_retry` (R1-7). §2.1's master row and M6's "next to `ai_reply`" are
    superseded;
  - D-18: the pins are re-pointed at each milestone that changes them, M1, M6 and M10 (R1-8);
  - O15 reaches the tools API too (R1-9), logs no count (R1-10), and joins §4.2, the owner's steps, the after-copy
    checks and the rollback list (R1-11);
  - D-9 takes the flag alternative, so the brain and the e-mail drafter are unchanged (R1-12);
  - stage A's BP-4 rule stops, with one remedy: the sync off before the deploy and on after it (R1-13);
  - `cron/master.php` is declared, never held (R1-14);
  - ZBM4 moves out of `lib/KitTaxNote.php` (R1-15);
  - FW-G1's tag check depends on XT's readings N-XT1, N-XT2/2b and N-XT4 whether or not XT ships, and is otherwise an
    owner attestation (R1-16). This replaces A-9's last bullet and the "if XT slips" clause for FW-G1.
- **A-18 (19 Dec): what each milestone runs.**
  - Each milestone runs every section of each runner it touches, without the weakened copies.
  - It runs, with their weakened copies, its own sections and the boundary sections that judge the tree through the
    chain of layers: quote_followup XB, U, N, YB and ZB; quote_from_ucrm I; catalogue_direct I; log_mask D and E;
    voice_ack H.
  - **Every runner's full weakened-copy run is the release suite's, at the cut**, as 5.18.108's was.
  - The reason is measured: one background job may run at most two hours, and M0's first full run of
    `test_quote_from_ucrm.php` alone did not finish in 7,000 s. It had 1,701 checks ok and 0 failed, and 340 of its
    368 copies caught, all of them, when it was stopped.

**Owner questions now:** O-1, O-2, O-3 and O-7 change code in M7 and M9, so they are asked first. **Answered 19 Dec** (`owner-decisions.md`): O-3 "Yes, save the lead" (QF's order, A-6's first order); O-2 "No, in both cases" (item 7c); O-1 "Wait for the 72 hours"; O-7 "No Hi on that reply". Each answer is the recommended one. O-4, O-5, O-6 and
O-9 are about the order of the steps after the deploy, and are asked with the deploy script. O-8 and O-11 have a
recommended "no change" or an owner action. O-10 and A-10 go with XT's readings.

**What can start now:** M0 (the layer, with docs/81's number fixed as 81) and M1 (093). B-2 publishes docs/81 before
M2.

---
- **A-19 (owner, 19 Dec, O-8): Part FW ships first.** After M3, the next milestone is FW (§FW of root `docs/80`, with
  O15 beside its withhold, A-3 and docs/81 §R.2), then the release of what is built: Parts E, V and U (switches off) and FW. Parts H, S, N, L and
  XT, and M4/M6/M7/M8/M10, move to the next release, whose number is assigned when it is cut. The release layer
  (`r109_revert.php`) keeps its base 3767406; what the moved parts declare is removed from it before the cut, never left
  declared and absent. The interim of O-9 (`scripts/fee-amount-now.sh`) leaves the three tax texts holding a sentence with
  the fee's amount: FW's wording step and the release's checks must accept that state as well as QF-O12's interim.
  Migration 093 (M1) stays in the release, its table and column unused until Parts H and N ship: removing a built,
  checked migration is riskier than an empty table.
  Two consequences in root docs/80: §FW.3.4 places FW's guard change after Part H's `permittedPrices()`; with H moved
  out, FW edits the guard as 5.18.108 has it, and H later moves FW's sums with its own. §FW.3.2's wording step wrote a
  sentence with no amount, which would undo O-9's interim. **Superseded by O-10 (owner, 19 Dec):** the wording step stays
  right after the deploy (FW-O3), and writes the FW sentence WITH the amount read from uCRM (`fw-wording.sh` reads it as
  `fee-amount.php` does); the code defaults keep the FW sentence without an amount.
- **A-20 (19 Dec): Part FW and O15's engineering choices**, from the map and its critique (`map-FW.json`: five maps, 204
  items; critics CC-01…CC-22, CS-1…CS-11). Where they and docs/80 or docs/81 §R.2 differ, these win:
  - **Wording (O-10):** `fw-wording.sh` writes *"Kit prices are inclusive of all taxes. Each kit also has a one-time
    Regulatory Fee of UGX <amount>, paid on top of the kit price."* into the three keys in one `saveOverrides` call, the
    amount read from uCRM as `fee-amount.php` reads it (its functions reused, never copied). apply is gated on content
    (the installed `DEFAULT_NOTE` and `DEFAULT_TAX_LINE` equal the FW sentence without an amount), never on a version
    string; it accepts all three keys holding one known text (the interim, O-9 at any amount, a recorded legacy UCC form,
    the FW sentence at any amount — a re-run refreshes the amount) or all absent; it refuses a mixed set or any other
    text, printing kinds only; its kept copy and `--restore` follow the 11 Dec pattern. `--status` and `--restore` also
    run on 3767406 (CC-07). `fee-amount-now.sh` and `-restore.sh` refuse on 5.18.109 or later with a pointer to
    `fw-wording.sh`, and keep working on 3767406 (CC-06). Every reader recognises O-9 and the FW-amount sentence by
    pattern plus round trip, never by a fixed sha256 prefix (CC-05); tests use fictitious amounts (CC-18).
  - **Gates:** the prompt's two FW edits are gated on `TenantProfile::resolveId($this->config) === 'uganda'`, called,
    never a literal key read (CC-02, CC-09); `FollowUpPolicy::threadText` gains `bool $uganda = false`, passed by
    `cron/followup_run.php` and `tools/followup_doctor.php` (CC-03). `R109_SETTINGS` gains only `ai_plan_exclude_ids`.
  - **The kit note's order:** empty, module, omit, no kits, no kit price, the note present (byte for byte), the
    effective tail text, the full-block flag, the UCC rule (byte for byte); each new reason a `$keep('…')` literal (CC-04).
  - **No guard code change:** the withhold takes Support Charges out of the data, so the monthly sums reduce to the plan's
    by themselves; `AiReplyWorker`'s guard stays byte for byte (map C-1/C02). Fault cases on the Support Charges row move
    to the Regulatory Fee row; a monthly-fee fixture keeps the month code covered (C04/C05).
  - **R1-10 refined (CC-08):** with ids that match no plan the context is equal; with a matching id only that row and
    `count` change.
  - **Missed sites taken:** `tools/hardware_diff.php` labels withheld rows and does not count them (CS-1); O15 in the two
    unsplit staff reports is a recorded known limit (CS-2); stale comments fixed as text (CS-8); the template's marker
    goes in a Twig comment, never an HTML one (CC-15).
  - **Pins that move, each re-pointed on purpose:** QP04, QF31b and `test_sales_numbers` G by declared replacements over
    the span the build rewrites (CC-12, CC-19); MQF46 re-anchored, MQF49 retired with its reason, MQF2/53/71 left with
    their cases re-pointed; `r109_outside` added for QN8, QN9, UB1 and XBM1/4/6 (the last three an M2 omission, CC-11).
  - **Harness chain:** the retired wording scripts are taken from their record commits by `git show`, never HEAD (CC-13).
  - **Rollback statement** (printed alone) covers the owner's acts in uCRM and the settings that stay (CC-17).
  - The owner questions the maps raised (the post-deploy order O-4, KB part 1's session, O15's two plan ids, the stage-A
    "No Auto Reply" attestation, the pause and rollback wording) are asked together with the deploy script (CC-22).
- **A-21 (20 Dec): the cut, and where this plan stops being the record.** Cut 1 is `d8aa5ce` (root docs/81 §R.5). The
  owner answered the cut's questions on 20 Dec (`owner-decisions.md`): O-4 "Fees first, then rest", O-5 "Start after a
  check", O-TAG "None, I confirm", O-IDS "From the readings log"; O-KB1, O-PAUSE and O-8E at their defaults. **For this
  release, §6.3 (the deploy script and its rehearsal) and §6.4 (the suite and the cut) are superseded by root docs/81
  §R.5 and §R.6**, which carry A-19's cut: no H, S, N, L or XT check, step, setting or migration 094, the E, V and U
  switches NO-GO at stage A and switched off before a rollback (measured: 5.18.108's `set_config` refuses the eight new
  keys), the tag line a typed attestation, and the owner's order of steps as answered. The title of this plan and §1–§5
  describe the eight-part build as planned; they are left as the record.

## 1. Scope

All eight parts are Uganda only and leave South Sudan byte for byte. Each part has its own switch, off at the deploy. The exceptions are stated below.

**Part H — one "Hi" after a reply that gave prices** (draft §C). Switch: `price_hi_enabled`, off. `set_config` refuses it unless `wa_send_ledger` is `on`.

**How a reply counts as priced:**
- `guardReply`'s final return (W:1054) becomes three lines: `$ai = $this->quotedTurn(…)`, then the `priced` flag, then `return $ai`.
- A reply counts as priced when it states an amount that is in one of these:
  - `permittedPrices()`. This is moved, word for word, out of `permittedAmounts()`: W:1197-1269 together with QF's fee block, W:1270-1299.
  - `feePrices()`. This is read only by the priced test; the guard never reads it (QF34).
- A placed Part Q block, in either layout and never `COLLEAGUE_LINE`, also counts as priced. So does a stored flyer row.

**What happens on a priced turn:**
- `handle()` writes one `wa_price_hi` row (migration 093). It does this in its own `try`, between W:433 and W:434.
- Every later AI reply settles a row that is still pending.
- `run_worker.php` starts one `cron/price_hi.php --wake` sleeper for each 15-second bucket.
- Master's `price_hi` job (interval 60, Uganda, with a flag) is the safety net.
- The pass runs gates 1–15, then sends `price_hi_text` (default "Hi") as a proactive message.
- It stores that message as assistant / "DishNet AI" with the metadata `{channel, source: price_hi, price_hi_id}`, and never with own_len, cq or cq_yes.
- It records the send in the ledger as `other`.

On South Sudan, no statement touches `wa_price_hi` at all.

**Part S — a same-day reminder** (draft §F). Settings: the switch `followup_same_day_enabled`, off, and `followup_first_hours`, 1–12, default 3.
- `FollowUpPolicy::schedule($config, $dataDir)` returns `[1 => N, 2 => 72]` on Uganda while the switch is on (O3: the reminder replaces the 24-hour one). Otherwise it returns `SCHEDULE`, which stays at :101.
- `dueAt`, `nextDueAfterSend`, `isFollowable`, `FollowUpService::open()` and `recordSend()` each gain an optional last parameter, the schedule.
- The schedule is read by the scan, by the run's WAIT cap, by `tools/followup_doctor.php` and by the training page.
- A phone gets at most one enquiry send per Kampala day.
- The evaluator's prompt gains a same-day line.
- There is no new sender, and no migration.

**Part N — name and email after N messages** (draft §G). Settings:
- the switch `lead_ask_enabled`, off;
- `lead_ask_after`, default 4;
- `lead_ask_text`;
- `bot_custom_instructions_web`, which is written only by a script.

How it works:
- At the count, items 1–7b, decided in `buildContext`, put `turn.lead_ask` beside `quotation_offer` (W:732). `BrainContext::CONTRACT['turn']` (:106) gains the leaf.
- The prompt tells the model not to ask its own question.
- After the guard, items 8–10 decide whether code appends `lead_ask_text`.
- `wa_conversations.lead_ask_at` (093) marks the phone as asked.
- The reply row's metadata carries `lead_ask: true`, which QF's condition 7 already reads (W:2728).

Owner step: `scripts/assistant-text-v11.sh` (v10 → v11) moves the NAME AND EMAIL paragraph into a website-only addition (O16 b). `scripts/assistant-text-v10-restore.sh` reverses it.

**Part L — leads and uCRM** (draft §H). Not one switch:
- **Behind `lead_contact_enabled`, off:**
  - number-only leads (`AiLeadService::captureContact()`);
  - the sync's items 3, 3b and 5–8: provenance, Lead source, a late name, a late email, the existing-client guard, and the check of an explicit organization.
- **Behind the existing `ai_crm_lead_sync`, whatever `lead_contact_enabled` says:**
  - the cutoff: only leads created after the switch-on are synced. `ai_crm_lead_sync_since` is written by `set_config`;
  - no `client.add` welcome and no mailbox for the plugin's own lead clients.
- **From the copy on Uganda, with no switch:**
  - "Customer" as the name of a lead whose name is its phone (item 12);
  - the O4 skip, keyed on the stored `number_only` flag;
  - the read-only sync flag on the lead card;
  - the two lead crons' writes and the Leads page's rota moved into `withLock` (L-3).
- **The closed-lead rule:** `lead_ask_enabled` or `lead_contact_enabled`.

**Part E — an existing customer writes** (draft §Y). Switch: `existing_customer_enabled`, off. Settings: scope, text, and two hour limits.
- Who counts: a turn identified as exactly one uCRM client with a service in `ExistingCustomer::LIVE_STATUSES` = [1, 3].
- That turn gets one fixed reply and a staff alert (`AlertService::existingCustomer`). Inside `existing_customer_reply_hours`, nothing automatic follows.
- The check runs before QF's YES check (QF58) and returns after its own send.

**Part V — win-back** (draft §Z.1). Switch: `winback_ended_enabled`, off, unless the re-read of N-V3 shows sends (A-8).
- On: it reads uCRM status 2 (ended) in pages, checks the client's other services strictly, skips archived clients, and takes one claim per client.
- Off: `WinBack::run` makes no request and sends nothing. **That differs from 5.18.108**, which reads statuses 3 and 5 unconditionally. N-V3 measured no sends on 5 Dec; it is re-read before the deploy.

**Part U — a customer's standing in the prompt** (draft §Z.2). Switch: `customer_standing_enabled`, off.
- A strict service read gives `customer.standing`: one of six values, added to `BrainContext::CONTRACT['customer']` (:65).
- The standing drives the posture, the DATA line and the support number's status words.
- Off, the prompt is 5.18.108's byte for byte.

**Part FW — fee wording** (root `docs/80`). Decided; readings done 19 Dec; FW-R1 and FW-R2 leave the design standing. **No new switch: in force from the copy on Uganda (FW-O1).**
- **The quotation line:** `QuoteTaxLine::TEXT` gets the new sentence, and `LEGACY` keeps the old ones.
- **Defaults:** new `DEFAULT_NOTE` and `DEFAULT_TAX_LINE`; `FEE_NOTE` is retired.
- **The duplicate guard:** its word-free rules, with a "full block appended" flag passed into `KitTaxNote::apply` (W:1029-1033).
- **Support Charges withheld:**
  - a `withheld` kind in `ShopCatalogue`;
  - `FeeProducts::withhold()` as the first step of `split()`;
  - `PublicPriceFeed`, `ai_tools.php` and `tools/import-from-ucrm.php` withhold it too.
- **The follow-up scan:** a second strip in `threadText` that runs in both modes.
- **The prompt:** its line at :1100 and its TAX rule.
- **Help, seed and tools:** `set_config`'s help, `tools/knowledge_seed.json`, the training card and `scripts/lib/ai_check.php`.
- **Scripts:** `scripts/fw-wording.sh` is new; the old wording scripts are retired.
- QF's two switches keep their names, their order and their off state.

**Part XT — the "No Auto Reply" tag** (root `docs/78`, draft 6). XT-D1 to XT-D4 are decided. XT-O3 is open, and **§XT.6's readings are pending**.
- **Behind `no_ai_tag_enabled`, off:** every reader of uCRM for the tag — the webhook's `noteRead`/`onWebhook`, the job `no_ai_tag_retry`, Check, and win-back's read of the record.
- **Not behind it:** the local readers `NoAiList::held()`, `heldClient()` and `heldPhones()`. They change nothing while the tables are empty.
- Migration 094 adds four tables.
- Every place that reads Part X's list reads both lists (XT-D4).

---

## 2. Cross-part conflicts and shared edit sites

### 2.1 Files two or more parts change

| File (at `3767406`) | Parts, and what each does there | Resolution |
|---|---|---|
| `workers/AiReplyWorker.php` | **E:** the own-claim look-up before :266, the typing guard before :313, the check after :330, and branch A5 in `onDead` after :1751.<br>**U:** the strict read in the sales and support branches (:607-627), the kept input array, and the recompute.<br>**L:** captureContact and its emit; the "Customer" name at :551; the `ai_identified_lead` link at :569-575.<br>**N:** the leaf at :732; the strict item-3 re-check; items 8–10 and the append before `sendText` (:350); `quotation_placed` at :1010-1012; `lead_ask_at` writes; `lead_ask` in `replyMeta` (:2815); a fallback in `yesModelAsked` (:2716).<br>**H:** the final return (:1054); the `permittedPrices`/`feePrices` split (:1185-1299); the write and settle between :433 and :434; `maybeSend*` returning the stored row (:1408, :1463, :1534); a factory seam like `burst()` (:1876).<br>**FW:** the block flag into `KitTaxNote::apply` (:1029-1033); `yesReason`'s text (:2763-2783).<br>**XT:** `held()` at :247/`noAiHolds` (:2060), `handleNoAiAlert` (:2075), `noAiDead` (:2092) and the voice acknowledgement (:2112). | One ordering in `handle()` (§2.2). Each hunk carries its own part's 5.18.109 marker in its added lines.<br>QF's lines that copies anchor on stay byte for byte: :334 (MQF15), :2728 (MQF42), and the fee-block code lines (MQF17 at `mutants_QF.php`:52, MQF71 at :199).<br>Compute the placed-block predicate once (BP-7). |
| `lib/DishNetAiBrain.php` | **N:** the item-1 predicate beside :463, :1225 and :1370; the "end without a question" helper on both paths (:262, :785); the exclusion in the QUOTATION trigger clause (:654-655); the website addition (:267-279).<br>**U:** the posture (:216-249), the DATA lines (:1673-1685) and the support words (:1894-1903).<br>**FW:** :1100; the TAX rule (:1105-1115); the full layout's QUOTATION sentences and `channelRules` (:1080). | N's exclusion goes outside `$qfSentence` (:650-653), so neither the CQM9/CQM10 lines nor QP_PREC are touched (N-15).<br>FW edits `QF_QUOTATION_WA`/`_WEB`; N edits the trigger clause. Build FW first (M5), then N (M7), and re-run QF31/QF31b after each.<br>U's sites do not overlap FW's (VU-43). |
| `lib/BrainContext.php` | **N:** `CONTRACT['turn']` (:106) and `build()`'s leaf (:283-285).<br>**U:** `CONTRACT['customer']` (:65) and the customer block (:170-183). | L's empty-name drop goes in the worker, not in `build()` (L109-S1), so the customer block is U's alone. |
| `tools/set_config.php` | Every part: `$FLAGS` entries and refusals. **FW:** help texts at :187-207 and the digit warning.<br>**L:** the hook for `ai_crm_lead_sync_since`, beside InstallAuth (:700-728), in the `saveOverrides` at :731. | Each part gets its own marked `$FLAGS` block and its own refusal block after :601 and before `$warn = [];` (:603). Each reads through `PluginConfig::read`. QF's :572-611 stays untouched (MQF55/72 anchor at :577 and :594). |
| `lib/FollowUpPolicy.php` | **S:** `schedule()`, the optional parameters (:275, :302-321, :436-452).<br>**FW:** the both-modes strip inside `threadText` (:45-77). | S never touches `threadText` or gate 6 (:376-385). FW goes first (M5). |
| `cron/followup_run.php`, `tools/followup_doctor.php` | **S:** the flag before :179; the WAIT cap at :193-196; the doctor at :91/:110-111/:116.<br>**L:** the account name at :174.<br>**FW:** may change the `threadText` call if the strip needs the tenant. | QF59 requires exactly one `$qfOwnOnly = …` line and one `threadText(…)` line in each file. FW re-makes QF59 (§FW.3.8). S and L must not copy either line (BP-9). |
| `cron/followup_send.php` | **S:** the one-a-day deferral, placed between the window check (:227-228) and :382, plus the schedule passed to `recordSend` at :419-421.<br>**XT:** `held()` replaces `listedId()` at :180-193. | **BP-2:** XT's hunk is 25 lines above UB6's plant (:208), and the code it changes cannot move, so **UB6 must be re-anchored** (§3.2 D-14).<br>S stays out of :383-412, the window above XBM5's plant at :413. |
| `cron/followup_scan.php` | **S:** :119, :149 and :195.<br>**XT:** a second `NOT EXISTS` at :85. | Separate lines. Re-anchor `tests/test_staff_whatsapp.php`:231 on the new :149 call (S). |
| `lib/FollowUpService.php` | **S** only: `open()` (:95-131), `recordSend()` (:752-793), and the per-phone daily count. | No 5.18.109 marker in :170-199 (UB7 plants at :200). |
| `cron/master.php` | **H:** `price_hi`, before `notify_retry`, next to `ai_reply` (:194).<br>**XT:** `no_ai_tag_retry`. | **BP-1:** XT's design puts its job "immediately before `offers_send`". That breaks ruling R1: `OfferSwitch::masterCheck` (P-O1-6, the offers switch's own precondition), I03 and `test_cron_keepalive_order.php` all require the last four jobs, right after `notify_retry`, to be exactly `quote_chase`, `quote_daily_list`, `ai_media`, `offers_send`. **Put `no_ai_tag_retry` immediately before `notify_retry`**, keeping its own `JobBudget` deferral, and amend §XT.4.4. Both jobs carry a `flag`, so `test_master_104` B04 holds. D01 needs one re-point (BP-6). |
| `webhook.php` | **L:** the welcome and mailbox skip in `client.add` (:972-1040), near the 5.18.105 marker at :1010. Optionally, NL-Z4's reservation in `client.edit` before :2491.<br>**XT:** a wrapper around the read at :925, `onWebhook` after :928-929, and `client.edit` :2466 plus `onWebhook` after :2489. | L's reservation, if built, goes after XT's `onWebhook` and before :2491 (L109-I2).<br>Run L's `client.add` cases with XT's switch off and on.<br>The M control in `test_quote_summary.php` reads through the r109 layer first (L109-C3). |
| `lib/WinBack.php` | **V:** `run()` (:34-83) rewritten.<br>**XT:** `noAiHold($phone, $clientId, $client)` (:68, :103-114). | The order is fixed in §2.4 (VU-11). V keeps `if ($noAi !== '') {` (:69, NM27) word for word. XT re-anchors NM28 (:107). |
| `lib/NoAiList.php` | **XT:** `held()`, `heldClient()`, `heldPhones()`.<br>**H:** reads it at gate 9. | H's gate 9 goes through one private method, re-pointed by XT (§2.4). |
| `tools/sales_followup.php` | **H:** `sf_erase` (:770-826) blanks `wa_price_hi.phone` and settles rows `skipped: erased`.<br>**L:** `sf_erase` deletes the LEADSYNC mark.<br>**E, V, U:** `sf_show` (:830-866) reports the switches. | Each part adds its own lines. `sf_erase` prints one count line per table and no number. |
| `tabs/engage/wa_ai_setup.php` | **H:** the Hi settings.<br>**N:** `lead_ask_enabled` and its three prerequisites.<br>**XT:** the tag screen, the Release/Check/Stop controls, and the message at :334 through `held()`. | Separate blocks. |
| `tabs/help/training.php` | **S:** :340.<br>**FW:** one line on the quotation card. | Separate lines. |
| `lib/QuotationService.php` | **L:** "Valued Customer" at :157-158.<br>**FW:** changes the constant this file prints at :543. | L's cases assert only the `To:` line (L109-I5). |
| `migrations/` | **H and N:** 093.<br>**XT:** 094. | §4.1. |
| `scripts/deploy-5.18.109.sh`, `scripts/harness/deploy-5.18.109/` | All parts. | §6.3–§6.4. |
| `scripts/part-e-readings.php` (root, main branch) | **FW:** labels.<br>**H, S, N, L, V, U:** readings to re-run. | Not in the release tree. |
| **Tests:** `tests/fixtures/r109_revert.php` (new), `r108_revert.php`, `quote_followup/YB_boundary.php`, `_lib.php` | Every part. | M0 builds the layer; each milestone adds its own `R109_DECLARED` and `R109_SETTINGS` entries (§6.1). |
| `tests/test_master_104.php` D01 | **H** and **XT** (two new flagged jobs). | One re-point: "the four" becomes six (five if XT does not ship), with `OFF (switch): N job(s)` updated to match (BP-6). |
| `tests/test_bank_store.php`:288-290 | 093 (H/N), 094 (XT). | Re-point once, at the release cut, to the last migration that ships. |
| `tests/test_brain_context.php` | **N:** :92 and :94.<br>**U:** a new assertion on `CONTRACT['customer']`; :139 unchanged. | |
| `tests/quote_followup/QY_yes.php` | **H:** QF57; QF64/QF64b on a real Hi row.<br>**N:** QF66b through the real path; QF71 (with L).<br>**E:** QF58. | |
| `tests/quote_followup/mutants_QF.php` | **H:** moves the fee block. MQF17 and MQF71 anchors stay unique.<br>**N/L:** MQF27, MQF50.<br>**FW:** re-anchors MQF2/46/53/71 and retires MQF49. | Build order H (M4), FW (M5), N/L (M7–M8). Each milestone re-runs every MQF copy. |
| `tests/quote_followup/mutants_U.php` | **S** and **XT:** UB6 and UB7 gain `r109_outside`; UB6 moves (BP-2). | |
| `tests/quote_followup/mutants_X.php`, `X_noai.php` | **V:** NA17, keeps NM27.<br>**XT:** re-anchors NM28 and others. | |
| `tests/test_quote_summary.php`, `tests/test_quote_company.php`, `tests/fixtures/quote_company_journey.php` | **L:** the M control, the §D Uganda stamps (:1229+, :1239), J8 (:598).<br>**FW:** the quotation-line re-points.<br>**Release:** I5 (:2012-2013). | QN8 plants at `test_quote_company.php`:1781. Every 5.18.109 hunk there stays more than 30 lines away from it; assert with `r109_outside`. |
| `tests/test_wa_send_budget.php` HK07 (:824-851) | **H:** `cron/price_hi.php` (variable `$evo`).<br>**E:** only if its send leaves `handle()`. | Keep E's send inside `handle()`, which is already classed as "a reply". Otherwise add an HK07 entry, and an entry in `test_plan_fence`'s ledger for any new `lib/` file that calls `sendText`. |
| `manifest.json`, `SAFETY.md`, the version pins | Release. The pins are `test_distributor_{apply,link_ucrm,notify,registry,territory}`, `test_bank_boundaries`, `test_cashbook_physical_list` and `test_quote_company` I5. | M11. |

### 2.2 One order in `handle()`

This follows QF's design (root `docs/77` §QF.6.2, its review finding M18, QF58, QF71, MQF27), adjusted only where a part needs it:

```
W:247   Part X hold → XT: held()                    (a held number reaches nothing below)
        [E] own-claim look-up (before :266)
W:266   reply route, policy
        [E] typing guard (before :313)
W:313   typing
W:321   buildContext: [U] strict read, input kept; [E/U] raw services kept;
        [N] turn.lead_ask merged at :732; [L] "Customer" name at :551
W:326-330 voice re-check
        [E] Part E's check (C1–C5, A1–A4): sends, stores, returns   ← own 5.18.109 marker,
                                                                       directly above QF's 5.18.108 comment
        [U] the recompute: no request; rebuilt from the kept input (VU-30)
        [L] captureContact() + crm.lead.sync emit (count, items 1, 2, 7b)   ← owner question O-3
W:331-334 QF's comment + $ai = $this->quotationYesTurn(…);   (byte for byte, MQF15)
        [N] if ($ai === null): strict item 3 — unset turn.lead_ask in place, never a 2nd buildContext (N-24)
W:335   if ($ai === null) $ai = $this->askBrain($context);
        guardReply safe path: QF own_text/cq (:998-1007, untouched) → [N/FW/H] one $placed computed
        once (BP-7) → block → fence → kit note (FW flag) → office line → [H] $ai = quotedTurn(); priced; return
        [N] items 8–10, item 9 excluding cq_yes (N-11) → append lead_ask_text
W:350   sendText … may-have-been-sent: [N] lead_ask_at after QF's cq_yes branch (:376-381), before :382
W:404   storeMessage (keep its id; replyMeta + [N] lead_ask) → photo/doc/flyer (return rows)
        [H] write/settle in its own try between :433 and :434 (never on cq_yes; its catch protects the
        lead block, the Part K alert and QF's escalateYes, H109-08)
W:434   lead block → :487 Part K alert → :489-496 escalateYes → :498 escalate
```

Two rules:
- Nothing new may spell `if (!empty($ai['escalate']))` before W:498. `test_handover_message.php`:134-141 binds to the first occurrence (N-23).
- The `lead_ask_at` write goes right after `storeMessage`. It must never go inside W:498-505.

### 2.3 Build-order constraints

- **The layer before any hunk.** Every 5.18.109 hunk needs `r109_revert.php`. Without it, YB, XB, U24, I3, I5 and the M control read 5.18.109's changes as undeclared (H109-16/17, S-01, N-27, L109-C2, E-07, VU-12/20). This is M0.
- **093 before H and N; 094 after 093.** XT takes 094 only if 093 exists (§XT.4.1). Keep `lead_ask_at` in 093 even if H drops out (N-29).
- **E before U, V, N and L.**
  - U and V need `ExistingCustomer::LIVE_STATUSES` and `DishNetTools::liveServices`/`strictServiceRows`.
  - N's exit (b) reads U's standing (draft §M M-1).
  - L's item 3b needs `strictServiceRows` (L109-G7).
  - E must come first in `handle()` (QF58).
- **H's guard split before FW.** FW §FW.7 step 3: "built … after Part H's guard change". FW's fee-sum work lives in `permittedPrices()`.
- **FW before H's runtime, N and S.**
  - H's priced cases must run with FW's withhold in place (H109-04/15/29).
  - N's QUOTATION exclusion sits next to FW's QUOTATION edits.
  - S's reach rests on FW's strip (S-03).
- **N before L**, for the count and the predicates. **N and L after U.**
- **XT last.** Its readings and XT-O3 are pending. It re-points H's gate 9, V's `noAiHold`, the scan and the send, so the other parts are written against Part X's readers through seams that XT re-points (§2.4).

### 2.4 Where the parts' behaviour meets

1. **S's same-day reminders and FW's strip (S-03).**
   - Gate 6 (`FollowUpPolicy.php`:376-385) closes a thread as escalated on "ucc" from the plugin's own tax sentences. N-FW5 counted 318 such closings by the gate in 30 days. With FW's strip, 308 of them no longer escalate.
   - So S's reach and S's model calls depend on FW. `followup_run_limit` of 2 per 600 s allows 288 evaluations a day.
   - Resolution:
     - build and test S on top of FW;
     - §L S gains three cases: the old tax sentence on an outbound row leads to a same-day evaluation; a customer's own "refund" is still closed; `connection_quote_full_enabled` on leaves the flag and the WAIT cap unchanged;
     - `followup_daily_cap` (O3) is set from N-HL8/N-HL9 plus N-FW5's 308 per 30 days.
2. **H's guard change, and FW's prompt and sentence.**
   - H's split must keep `permittedAmounts()`'s output byte-identical. QF34's extras (each confirmed fee price, Mf × 1–12) go into `feePrices()`, which only the priced test reads (H109-03). FW §FW.3.4 also keeps the guard's sums as they are.
   - FW's withhold changes what `permittedPrices()` reads: no Support Charges, non-archived plans only.
   - The FW sentence and FEE_REGULATORY carry no digit, so they never make a turn priced.
   - H, N and FW declare no A10/R16 replacements except FW's two.
   - The QF block's comment moves with the code and must lose its `5.18.108 … root docs/77 §` form (BP-8, §3.2 D-4).
3. **N's `turn.lead_ask` and Part Q/QF's turn leaf.**
   - `$ctx['turn']` (W:732) is Part Q's `quotation_offer`. Since 5.18.108 it also stays set on a fee refusal (W:2502-2513), and it selects QF's QUOTATION wording.
   - N merges `lead_ask` into the same array; each leaf travels only when it is true.
   - The strict re-check unsets `lead_ask` only (and drops `turn` if it is left empty).
   - Item 8 (`quotation_placed`, set in both layouts) keeps the question off a reply that already ends "Reply YES".
   - Item 9 excludes a YES or payment turn (`is_array($ai['cq_yes'] ?? null)`), which never passes the guard (N-11).
   - `web_chat.php`:420 never sets `lead_ask` (NL-X8).
4. **E and U both read the customer's standing.**
   - One per-turn property holds the raw services list kept from W:609 and W:625. It is reset in W:212-218, next to `$this->qfOpts = null;`.
   - E's C5 reuses a well-formed list. A strict list (U on) decides even when empty. Otherwise E reads once, with short timeouts.
   - U recomputes from E's rows when its own read was `unknown`.
   - Both use `ExistingCustomer::LIVE_STATUSES` and `DishNetTools::strictServiceRows()`.
   - `liveServices` returns `getCustomerServices`' normalised rows, with `_raw` kept (VU-41).
5. **XT's holding sites, and every new sender.**
   - **H's Hi:** it is sent from `cron/price_hi.php`, outside `handle()`, so it needs its own gate 9. In M6 it calls one private method that reads `NoAiList::listedId()`. In M10, XT re-points that method to `held() !== null` → `no_ai`. A throw from either table releases the claim (H-07).
   - **S:** no new sender. XT covers it at the scan (:85) and the send (:180-193).
   - **N:** the appended question is part of an AI reply, which is held at W:247.
   - **L:** no customer send. The sync's `client.add` runs XT's `onWebhook`. If N-XT2b shows that uCRM omits empty fields, every lead client the plugin creates joins XT's retry list (L109-I3).
   - **E:** its reply comes after W:247, so held numbers never reach it (E-09).
   - **V:** the order is: a status-2 row in the window → a strict read of the client's services → the archived check → `noAiHold($phone, $clientId, $client)` → the claims → the send. XT's win-back cases set `winback_ended_enabled` on, with status-2 rows (VU-11).
6. **QF's YES or payment turn meets H, N, L, E, S and U.**
   - **H:** no row is written on a YES turn (QF57). A pending row is settled `superseded`. The inner `try` protects `escalateYes`.
   - **N:** no question on a YES turn. Owner question O-2 covers later turns.
   - **L:** owner question O-3.
   - **E:** E's check comes first (QF58). Form 3 also counts `cq_yes` rows (E-02).
   - **S:** a YES hand-over leads to a draft that needs approval (S-05). Owner question O-1 covers a live YES window.
   - **U:** the posture never applies on a fixed-reply turn (VU-31).
7. **The shape of the Hi row** (H109-10): `{channel, source: price_hi, price_hi_id}`, never own_len, cq or cq_yes.
   - QF's condition 7 and `threadText` rely on this.
   - FW's strip does not touch `price_hi_text`, so H-08's refusal of escalation words still stands (H109-12).
8. **Shared capacity.** O1c(a) counts the Hi toward `wa_send_daily_cap`. S's revived and same-day follow-ups count toward `followup_daily_cap`, and toward the ledger in claim mode. Raise the caps from the readings before H1 and H3.
9. **The FW-G1 stop and XT's readings (BP-5).**
   - The 5.18.109 deploy stops when any client carries the "No Auto Reply" tag.
   - XT's readings, step 2, have the owner tag a test client.
   - Before the deploy, either remove that tag or put the client's staff-held number on Part X's list.
10. **L's sync cutoff at the deploy (BP-4).** On Uganda, with `ai_crm_lead_sync` on and no stamp, `syncLead` skips every lead ("sync start time not recorded"). If the sync is already on in production, the copy silently stops all lead syncs. Stage A must read it (§6.3).
11. **H after N's question** (BP-10). By the rules as written, a priced reply that also carries N's question still schedules a Hi 4 minutes later. Owner question O-7.

---

## 3. Blockers and decisions still needed before code

### 3.1 Blockers

- **B-1 — the release layer and the marker** (H109-16/17, S-01, N-27, L109-C2, E-07, VU-12/20).
  - The draft's "5.18.108 (root docs/77 §…)" marker matches QF's `R108_MARK`. Built as written, every hunk would be reverted as QF's.
  - Fix: build the 5.18.109 layer (§6.1) and publish the draft under its own root number. **Recommended: `docs/81-…-5-18-109-design.md`.** 77–80 are taken (79 is QP, 5.18.110).
  - Also update every "5.18.108"/"5.18.107" release reference in the draft (S-13, L109-S2, N-16, N-19, VU-21).
- **B-2 — publish and review the amended designs** before M2:
  - docs/81: the six re-maps applied, plus §3.2's decisions;
  - root `docs/78` amendments: BP-1 (the job's place), BP-2 (UB6), and the gate-9 seam;
  - one review pass with two independent lenses, as for 5.18.108.
- **B-3 — XT's readings** (§XT.6). N-XT5, whether adding a tag fires `client.edit`, can send XT back to the owner. N-XT2b, whether empty fields are omitted, can change §XT.4.2 step 2. **M10 waits on both, and on XT-O3.** Everything else can be built without them.
- **B-4 — owner answers O-1, O-2 and O-3** (§3.3). They change code in S, N and L, so M7–M9 wait on them. M0–M6 do not.

### 3.2 Decisions the engineer can settle from the code

Record each in docs/81.

| Id | Decision (recommended) | Source |
|---|---|---|
| D-1 | `R109_MARK` = `#5\.18\.109[^\n]{0,40}root docs/(78\|80\|81) §#u`. Every 5.18.109 hunk carries it in its own added lines. | B-1 |
| D-2 | The order of §2.2. Insert E's check after W:330. Keep :334 byte for byte. Put N's strict re-check between :334 and :335, under `$ai === null`. | E-01, N-10, VU-10, QF §QF.6.2 |
| D-3 | Keep `permittedAmounts()`'s output unchanged. `permittedPrices()` holds the moved lines; `feePrices()` is read by the priced test only. Add a control on QF32's fixture: the allowlist is equal before and after the split. | H109-02/03 |
| D-4 | Move W:1197-1299 word for word, at the same indentation. Re-word QF's comment (:1270-1274) under a 5.18.109 marker, with no "5.18.108" within 40 characters of "root docs/77 §" (BP-8). The MQF17/MQF71 anchors are code lines and stay unique. | H109-02 |
| D-5 | H's write excludes `cq_yes` turns. H's inner `try` sits between :433 and :434. A seam case: the settle throws on a YES turn, and `escalateYes` still runs. | H109-07/08 |
| D-6 | The predicate for "the Quotation clause" is `$quoteBlock !== null && $quoteBlock !== COLLEAGUE_LINE` (the same as :1004). Compute one `$placed` after :1007; H, N and FW all read it. FW's flag additionally requires the full layout's `qfOpts` (BP-7). | H109-06, N-07, FW §FW.3.2 |
| D-7 | The `lead_ask` record is written only under the full layout. With it off, keep 5.18.108's string metadata byte for byte. Widen `yesModelAsked`'s SELECT to rows whose body ends with `lead_ask_text` or an O12 default (QF §QF.12's fallback). Add a weakened copy of the fallback. | N-12, N-14 |
| D-8 | N's exclusion goes in the trigger clause (:654-655), gated on `lead_ask_enabled` and `transport !== 'web'`. Its precedence sentence differs from QP_PREC. | N-15 |
| D-9 | **Replaced by A-2.** L drops an empty name in the worker (:737, and in U's recompute), never in `BrainContext::build`, because the e-mail drafter shares `build()` on both tenants. | L109-S1 |
| D-10 | Gate 9 goes through one private method. In M6 it reads `listedId`; M10 re-points it to `held()`. | H109-14 |
| D-11 | `no_ai_tag_retry` goes immediately before `notify_retry`. Ruling R1's checks stay unchanged (BP-1). Its cost, and the same cost for `price_hi`, in A-7. | verified |
| D-12 | Re-anchor UB6 on a line that both `r107_outside` and `r109_outside` accept, measured on the built tree. Use another file U24 judges if `followup_send.php` has none. That is how 5.18.108 moved XBM7. | BP-2, S-02 |
| D-13 | S's hunk placement: followup_send's deferral in :228-382, not :383-412; no marker in FollowUpService :170-199. | S-02 |
| D-14 | set_config refuses rather than reports. It refuses `lead_ask_enabled` while `ai_lead_capture` or `ai_qualification` is off, and reports override mode. It refuses `lead_contact_enabled` while `ai_lead_capture` is off. It refuses E's and XT's hours outside 1–168. It refuses `price_hi_text` containing a digit, unlike QF's warning, because a stored digit could be read as a price and make a later reply priced. | N-22, E-06, H109-13 |
| D-15 | E's form 3 also counts assistant rows carrying `cq_yes`. Part E's row metadata is exactly `{channel, source}`. | E-02/03 |
| D-16 | U's support status words are gated on `standing` being present. U keeps the sales `BrainContext::build` input array. | VU-30/35 |
| D-17 | V reads `isArchived === true` exactly. Skips counted for archived clients and unreadable reads are added to `skipped` and logged with their own counts. `oldKeys` claims still count. | VU-33/34 |
| D-18 | One re-point each for D01 and `test_bank_store`, made at the cut. | BP-6 |
| D-19 | Rollback statements for every part (§6.3). | L109-G2, S-19 |

### 3.3 Only the owner can answer

| Id | Question | Recommended |
|---|---|---|
| O-1 (S-04) | A customer holds the assistant's own quotation ("Reply YES", valid `connection_quote_yes_hours`, 72 h). The follow-up scan does not see it as a quotation in play. Should the same-day reminder go about 3 hours later, or wait until the YES window has passed? | Wait. The skip goes in the run, keyed on the newest cq row (`VoiceAck::metaHas('metadata','"cq":')`), with its own weakened copy. |
| O-2 (N-25) | After a YES or payment hand-over, should Part N still ask for name and email on a later reply? And while the YES window is open? | No, in both cases: add item 7c, "no `cq_yes` row in this conversation", plus the open window. |
| O-3 (L109-C1 against QF M18) | Should a YES or payment turn from a number-only prospect file their lead, and, with the sync on, create the uCRM client "Customer" at that moment? QF's reviewed design (QF71, MQF27) says yes. The L re-map recommends no. | **Yes, keep QF's reviewed order.** Staff are told to find the client by phone before quoting (L109-G4). |
| O-4 | The order of the owner's steps after the deploy (§6.3). | As proposed in §6.3. |
| O-5 (VU-36) | Turn win-back on only after XT's switch-on? | Yes. |
| O-6 | `followup_daily_cap`'s new value (O3), and confirmation of `wa_send_daily_cap` (O1c), after the readings. | From N-HL8/9 plus N-FW5. |
| O-7 (BP-10) | Should a turn that appended Part N's question also schedule a Hi? | No: such a turn writes no Hi row. |
| O-8 (E map) | An existing customer's YES or payment gets Part E's alert, which has no quotation clause. Add one? | No change. |
| O-9 (H109-25) | Add the optional check from QF.16 to H1: the Hi after a quotation, then "YES 2" is handled. | Yes, after FW step 7. |
| O-10 | XT-O3, the alert recipient. | Line owner, else central (§XT.5). |
| O-11 (BP-5) | Before the deploy: remove the test client's tag, or list its number on Part X's list. | Remove the tag after XT's readings. |

### 3.4 Readings (read only, run by the owner; corrected in §0: none blocks M0 to M6)

- `scripts/part-e-readings.sh` on the installed `3767406`, sections:
  - N-HL1–N-HL13: the caps, crontab, closed-chat counts, `cron_wa_bot.php`, priced volume, lead settings, the leadSource id, whether `ai_crm_lead_sync` is or was ever on, phone-named clients, `client.add` and welcomes, and `identity_enabled`;
  - N-V1–N-V3;
  - N-U1.
- No result has been recorded since 5 Dec (H109-27, S-15, L109-G1, VU-22).
- `identity_enabled` decides whether NL-Z4 (a mailbox reserved on conversion) is designed and built in M8.
- `ai_crm_lead_sync` decides BP-4.
- XT: `scripts/no-ai-tag-readings.sh`, steps 1–3 (N-XT1, N-XT2, N-XT2b, N-XT4, N-XT5, N-XT5b). They are pending, with step 1 handed over.
- E's N-E1 is read, and `LIVE_STATUSES` [1, 3] stands (E-12).

---

## 4. Migrations, settings, switches and `set_config`

### 4.1 Migrations

**`093_<name>.sql` (H and N), additive and dark, following 089–092's rules:**
- the self-check INSERT avoids the runner's swallowed phrases, "already exists" and "duplicate column" (`lib/MigrationRunner.php`:228-229);
- every trigger body is a single `SELECT RAISE(ABORT, '…');`.

It contains:
- **`wa_price_hi`**:
  - `id`, `conversation_id`, `channel`, `phone`;
  - `inbound_message_id`;
  - `anchor_message_id` UNIQUE, `anchor_at`, `due_at`;
  - `claim_token`, `claimed_at`, `send_started_at`;
  - `outcome`, a CHECK over NULL, `claimed`, `sent`, `skipped`, `failed`, `uncertain`;
  - `reason`, `wa_message_id`, `created_at`, `settled_at`;
  - an index for the pass on (`outcome`, `due_at`);
  - an erase-only trigger on `phone`, modelled on `was_phone_erase_only` (089:115-116).
- **`ALTER TABLE wa_conversations ADD COLUMN lead_ask_at TEXT`** (UTC).
- **The `_schema_checks` self-row** counts the sqlite_master objects plus `pragma_table_info('wa_conversations')` for `lead_ask_at`, the pattern of 089:169.

**`094_…` (XT):** four tables, two indexes and five triggers, with a self-row expecting **11** (§XT.4.1).

Both migrations are declared `new` in `R109_DECLARED`. That keeps YB03 (`migrations/` held) and `test_quote_company` I5 green through the layer.

`test_bank_store.php`:290 is re-pointed once, to the last migration shipped.

A rollback to 5.18.108 leaves both migrations in place. The rehearsal proves that 5.18.108 ignores them.

### 4.2 New settings, all declared in `R109_SETTINGS`

| Key | Part | Default | `set_config` |
|---|---|---|---|
| `price_hi_enabled` | H | off | refused unless `wa_send_ledger` is `on` |
| `price_hi_text` | H | "Hi" | at most 160 characters; refused with a digit or an escalation word; a bad stored value falls back to "Hi" with a warning line (as W:2743-2755); recommended: a text that asks nothing (H109-11) |
| `price_hi_minutes` | H | 4 | whole number 2–30, refused outside, never clamped |
| `price_hi_max_late_minutes` | H | 10 | whole number 1–60 |
| `followup_same_day_enabled` | S | off | bool |
| `followup_first_hours` | S | 3 | whole number 1–12, refused outside (pattern :586-592) |
| `lead_ask_enabled` | N | off | D-14 |
| `lead_ask_after` | N | 4 | positive whole number |
| `lead_ask_text` | N | O12 (a) | refused for an escalation word; stored-value fallback |
| `bot_custom_instructions_web` | N | absent | written only by v11 and emptied by the restore; `--key` refuses it |
| `lead_contact_enabled` | L | off | refused while `ai_lead_capture` is off |
| `lead_source_value` | L | "WhatsApp (online)" | non-blank |
| `ai_crm_lead_sync_since` | L | absent | written by the hook when `ai_crm_lead_sync` goes off → on, decided from `PluginConfig::read`, in the `saveOverrides` at :731; `--key` refuses it |
| `existing_customer_enabled` | E | off | bool |
| `existing_customer_scope` | E | all | `sales` or `all` only |
| `existing_customer_reply_text` | E | built-in | at most 300 characters; no escalation word |
| `existing_customer_reply_hours` / `_alert_cooldown_hours` | E | 12 / 3 | whole numbers 1–168, refused outside (D-14) |
| `winback_ended_enabled` | V | off | bool |
| `customer_standing_enabled` | U | off | bool; state where it is read (VU-39) |
| `no_ai_tag_enabled`, `_id`, `_name`, `_read_fail_hours` | XT | off, none, none, 2 | the switch is refused without a positive id and a non-blank name (XT-O18); hours 1–168 |

**FW** adds no key. It changes the help for the three tax keys and extends the digit warning to `connection_quote_tax_line`. QF's order refusal (:574-585) is unchanged.

**Existing keys read by added lines** go into `R109_SETTINGS` only where the ZB05 check reports a key that 3767406's code never read on that path. Candidates: `wa_send_ledger`, `ai_enabled`, `wa_human_cooldown_minutes`, `wa_send_daily_cap`, `wa_send_gap_min_s` (H); `identity_enabled`, `ai_crm_lead_sync`, `lead_ask_enabled` (L). `wa_handover_copy_central` is already in `R108_SETTINGS`.

### 4.3 Placement in `set_config`

- Every part puts its `$FLAGS` entries in a 5.18.109-marked block:
  - H, N, E, V, U and XT next to QF's keys (:158-173);
  - L's after `ucrm_lead_organization_id` (:53-54), whose entry is I3's anchor. Its hunk must be marked;
  - S's next to `followup_*` (:123-137).
- Every refusal reads `PluginConfig::read` and goes after :601. Nothing is saved on a refusal.
- L's hook sits next to InstallAuth (:700-728).

---

## 5. Build order

Each milestone is one coherent commit with its own tests. Each adds its entries to `R109_DECLARED` and `R109_SETTINGS`, and passes the full `test_quote_followup` run, ZB, and the suites it touches.

- **M0 — the release layer (no runtime change).**
  - `tests/fixtures/r109_revert.php`:
    - `R109_BASE` 3767406 and its full hash;
    - D-1's mark;
    - `R109_DECLARED`, `R109_HELD`, `R109_SETTINGS`;
    - `r109_hunks`, `r109_revert_file`, `r109_less`, `r109_planted_outside`.
  - `r108_revert.php`: `r108_less_build` reads `r109_less(root)` first, and `r108_less_key` hashes `R109_DECLARED`.
  - `YB_boundary.php`: judges `r109_less($ctx->root)`.
  - `_lib.php`: `r109_outside`.
  - New section ZB, `tests/quote_followup/ZB_boundary.php`:
    - ZB00: a control that Git supplies 3767406;
    - ZB01: the declared set;
    - ZB02: every hunk 5.18.109-marked, none carrying `R108_MARK` or `R107_MARK` in its added lines;
    - ZB03: `R109_HELD`;
    - ZB04: the reduction to 3767406;
    - ZB05: PHP 7.4 (`QFU_I_RULES`) and the settings.
  - ZB's "hunks read" control scales with the declared files, so M0 passes with none.
  - Weakened copies: an unmarked hunk; a hunk carrying R108's marker; a copy planted inside a 5.18.109 window, refused by `r109_outside` (the control on the control).
  - Add `r109_outside` to XBM7, UB6, UB7, XBM5, QN8 and MI5/MI7. Also add it to the copies at `mutants_N`:66 and `catalogue_direct/mutants_I`:41.
- **M1 — migration 093.**
  - Its self-row.
  - `wa_price_hi`'s CHECKs and trigger, tested.
  - `test_bank_store` temporarily set to 093.
- **M2 — Part E.**
  - `lib/ExistingCustomer.php`, the send-failure class, `DishNetTools::liveServices()` and `strictServiceRows()`, `AlertService::existingCustomer()`.
  - The worker hooks (§2.2), `set_config`, `sf_show`.
  - Tests: `tests/quote_followup/EX_existing.php` and `mutants_EX.php`, plus QF58 and E-02/03/04/14.
- **M3 — Parts V and U.**
  - `WinBack` (V).
  - The strict read, the standing, `BrainContext` `customer.standing`, the posture, DATA and support words, and the recompute (U).
  - The re-points: `notify_reminders_side.php`:31, `test_reminders_one_path`, NA17, `fake_ucrm_notify`:89.
  - New sections VB/US and their mutants.
- **M4 — Part H's guard split.**
  - `permittedPrices()` and `feePrices()` (D-3, D-4).
  - The allowlist-equality control.
  - R4-H4's anchors still unique.
  - MQF17 and MQF71 still caught.
  - This is the prerequisite FW asks for.
- **M5 — Part FW** (§FW.3.1–§FW.3.8 and its tests, §FW.3.8). FW's AI-check and readings scripts in `scripts/` sit outside the release tree; commit them alongside.
- **M6 — Part H's runtime.**
  - The final return and the priced flag, with KRM6 re-anchored.
  - The record in `handle()` through the seam.
  - The `maybeSend*` returns.
  - `lib/PriceHi.php`, `cron/price_hi.php`, `run_worker.php`.
  - Master's job (before `notify_retry`), `set_config`, the AI setup screen, `sf_erase`, `cron_status`.
  - Tests: `tests/test_price_hi.php`; HK07; the `test_plan_fence` entry after :147-150; D01; QF57 and QF64 on the real row.
- **M7 — Parts N and L, one milestone (A-1, A-6, A-14).** The two bullets below are its two halves; L's `captureContact()`, provenance and closed-lead rule come first.
- **M7, first half — Part N.**
  - The leaf, the contract, the prompt helpers, the N-6 exclusion and the website addition.
  - Items 8–10, the append, `lead_ask_at`, the `replyMeta` record and the fallback.
  - `scripts/assistant-text-v11.sh` and `-v10-restore.sh`.
  - `tests/test_lead_contact.php` (N's part), `test_brain_context` :92/:94, QF66b through the real path.
  - Waits for O-2 and O-7.
- **M7, second half — Part L** (formerly M8).
  - `captureContact` and its emit (D-2 and O-3).
  - `UcrmLeadSync`, `AiLeadService`, the lead crons, Leads page and `post_leads` (O4, `withLock`).
  - `QuoteTracker::clientOf`, `sales_followup_report`, `followup_run`:174, `QuotationService`:157-158.
  - The welcome skip in `webhook.php`, the `set_config` hook, `sf_erase`'s mark, and NL-Z4 if `identity_enabled` is on.
  - Tests: QF71, MQF27, MQF50; the cutoff re-points (`test_quote_company` §D, J8, `test_multi_number_routing` check 20); the M control's r109 step before :678.
- **M9 — Part S** (§2.1 rows and D-13).
  - Tests: `tests/test_followup_same_day.php`, `test_staff_whatsapp`:231, plus S-03/04/05's cases.
  - Waits for O-1.
- **M10 — Part XT** (all of §XT.4, D-11, D-12). Gated by B-3.
  - The gate-9 seam re-pointed to `held()`.
  - `WinBack::noAiHold`'s joint order.
  - D01 and `test_bank_store` to their final counts.
  - Sections XT and `mutants_XT`; `mutants_X` re-anchored.
- **M11 — the release.**
  - `manifest.json` 5.18.109, the SAFETY.md section with each part's rollback statement, the eight version pins.
  - The deploy script and its rehearsal.
  - The review workflow, the release suite, the cut.

**Why this order.**
- The layer comes first, because every hunk needs it.
- The shared migration comes next.
- E, then V/U: they are the foundations that N and L read.
- H's split, then FW, then H's runtime: FW's own §FW.7 order requires the split first, and H's tests need FW's withhold.
- The parts with open owner questions (N, L, S) come late, so their answers can arrive meanwhile.
- XT comes last, because its readings may send it back to the owner, and it re-points seams the others leave ready.

If XT slips, 5.18.109 can be cut without it. `R109_MARK` may still name 78. D01 counts five jobs, and `test_bank_store` pins 093.

---

## 6. The release layer

### 6.1 Boundaries

**`R109_HELD`** (recommended):
- `lib/WaSendBudget.php`, `lib/StaffJobsGate.php`, `lib/TenantProfile.php`, `lib/PaymentOptions.php`;
- `lib/QuoteYes.php`, `lib/PaymentClaim.php`, `lib/HumanTakeover.php`;
- `lib/EvoWebhookGuard.php`, `lib/EmailReplyPolicy.php` ("ucc" stays a word);
- `lib/ConversationService.php`. L's `LINK_AI_LEAD` constant is not added; the string is passed instead.
- Existing migration files.

**Other boundary checks:**
- YB, XB, U24, I3, I5, QN10, H06 and the M control all judge 3767406's tree through `r109_less`.
- The chain is r109 → r108 → r107 → r105.
- `test_plan_fence`'s QN10 reasoning now names `r109_less` (H109-19).

### 6.2 Tests per part (the draft's §L, re-mapped)

- **H** (`tests/test_price_hi.php`): every §L "H" case, plus:
  - a full-layout quotation is priced, and a fee refusal writes no row;
  - QF57;
  - QF34 with the allowlist control;
  - escalateYes survives a settle that throws;
  - the real Hi row's shape;
  - gate 9 with an XT tag row and an unreadable tag table (M10);
  - H-02a on a plan that is not archived, plus an archived-plan control;
  - every case run with QF's two switches off and on, and with FW's withhold;
  - the South Sudan statement count through the seam.
- **S** (`tests/test_followup_same_day.php`): §L "S", plus S-03 (with FW's strip), S-04 (O-1) and S-05. The "add" shape is dropped (O3 is decided) or kept with its reason (S-14).
- **N and L** (`tests/test_lead_contact.php`): §L "N and L", plus:
  - the order of §2.2;
  - a YES turn gets no question and leaves `lead_ask_at` empty;
  - the `lead_ask` record in both layouts;
  - no second `buildContext`;
  - O-2's item 7c;
  - QF58, QF66b, QF71, MQF27, MQF50 (QY);
  - the prompt's bytes with `lead_ask_enabled` on and off, under both layouts, on WhatsApp and the website (N-16);
  - L109-C1/S1/I1/I4/G6.
- **E** (`EX_existing.php`): §Y.12, plus E-02/03/04/09/14 and QF58. Run X's suites with E off and on; XT's in M10 (A-14).
- **V and U:** §Z.1.4 and §Z.2.3, plus VU-10/30/31/33/35, the joint WinBack case with XT, and the `CONTRACT['customer']` assertion.
- **FW:** §FW.3.8 in full.
- **XT:** §XT.4.12 in full. Part X's suites and `test_event_processor_protected.php` run unchanged.

**Weakened copies.** Every copy listed in the draft's §L, §Y.12 and §Z, in FW §FW.3.8 and XT §XT.4.12, plus:
- H: no `cq_yes` exclusion; no inner `try` (caught by the YES-settle case); the guard widened with `feePrices`;
- N: no `cq_yes` in item 9; no `lead_ask` writer; no fallback; no transport gate on N-6; no item 7c;
- L: `captureContact` after the YES check (MQF27's mirror), or the reverse, depending on O-3; the name drop inside `build()`;
- E: the check after `quotationYesTurn`; no `cq_yes` arming;
- U: support words with no gate;
- S: O-1's skip removed;
- the layer copies of M0.

Each copy is run on its own and caught by a named case.

### 6.3 `scripts/deploy-5.18.109.sh` and its rehearsal

The pattern is `scripts/deploy-5.18.108.sh`, pinned to the cut's hash.

**Stage A (read only).** Refuse unless 3767406 is installed. The migration rule is A-4's; the tag check is A-9's; the hand-over rule is A-13's. Then:
- **FW-G1:**
  - the three settings' sha256 prefixes;
  - the state of the Support Charges product;
  - the standard quotation records' fee line;
  - an active Support Charges row in `kyc_devices.json`;
  - **the count of tagged clients: stop if above zero** (BP-5).
- **New:**
  - `ai_crm_lead_sync` and `ai_crm_lead_sync_since`. If the sync is on with no stamp, stop and print the owner's choice: switch it off, or re-toggle it after the deploy to stamp it (BP-4);
  - the settings text's sha256 (expected v10, `fb5bf654…`);
  - `wa_send_ledger` on.

**After the copy, on a copy of the data, through the installed code:**
- 093's self-row, and 094's (11), refusing if either is missing;
- every new key absent;
- `ExistingCustomer::LIVE_STATUSES === [1, 3]`;
- master and `tools/cron_status.php` list `price_hi` and `no_ai_tag_retry` as OFF (switch). `OfferSwitch::masterCheck` returns `''`;
- `set_config` refusals, on a copy:
  - `price_hi_enabled` with the ledger off;
  - `no_ai_tag_enabled` without an id;
  - `followup_first_hours` 0;
  - `lead_contact_enabled` with `ai_lead_capture` off;
- no `wa_price_hi` row and no sleeper while the switch is off;
- the v11 script refusing while `lead_ask_enabled` is off;
- FW-CA1 in full;
- A10/R16: 12 of 12 the same, with FW's two declared replacements in `sales` and `sales_identified` and none from any other part (H109-15, N-28, E-10, VU-35, L109-I5).

**`--after-only`**, once PASSED, prints the owner's steps in this order (O-4, proposed):
1. FW steps 4–6: `fw-wording.sh`, KB part 1, the checks.
2. XT steps 1–5.
3. H0: Part E.
4. H0b: Part U.
5. FW steps 7–9: QF's switch-on, `TOTAL_TO_GET_CONNECTED`, the checks.
6. H0c: Part V (after XT).
7. H1: Part H (with O-9's "YES 2" check).
8. H2: Parts N and L.
   - v11 in the same step.
   - The test number must:
     - not be tagged or on any list;
     - not be inside a YES window;
     - not be held by uCRM;
     - never have been asked.
   - Note both QF switches.
9. H3: Part S, after `followup_daily_cap` is raised.

H1–H3's own conditions gain an XT tag (H109-25, S-16, L109-G3, E-13). FW steps 1–3 need no release and can happen any time.

**The rollback to 5.18.108.** Switch these off first:
- QF's switches, `connection_quote_full_enabled` first;
- `price_hi_enabled`;
- `ai_crm_lead_sync` and `lead_contact_enabled`;
- `followup_same_day_enabled`.

Then:
- run `assistant-text-v10-restore.sh` if v11 is saved;
- check that no sleeper is still waiting. A pass after a switch-off ends at gate 1; allow at most 30 minutes plus 15 seconds;
- run the rollback.

It prints what comes back:
- **FW's list** (§FW.3.9);
- **XT:** tag-held numbers are answered again;
- **L:** the welcome returns, phone names return, there is no cutoff, number-only leads enter the drip, and `clientOf` refuses `ai_identified_lead`;
- **S:** rows opened on the same-day schedule are judged as due;
- **V:** win-back reads statuses 3 and 5 again;
- **E and U:** their keys are ignored;
- **093 and 094** stay.

**The rehearsal,** `scripts/harness/deploy-5.18.109/`:
- It starts from 5.18.108's live state: QF off, the interim sentence (`bd5a8cbf75be`), v10, 092 last.
- It runs, in order: the deploy, `--after-only`, each part's owner steps in the order above, a fault switch-off of the full layout alone, both QF switches off, `fw-wording.sh` and its restore, the v11 script and its restore, and then the rollback.
- Each run goes alone. Where a from-scratch run cannot finish in one session, keep the record in parts (5.18.108's R2).

### 6.4 The release suite and the cut

- Run every runner on its own on the cut.
- Expected: the 13 failures 5.18.108 already had (cut 3, passes E5 and E6), line for line, and no other. Classify any new failure before the cut.
- Run the review workflow (two independent lenses) on the release diff.
- Record the cut in `docs/07-change-control.md`.

### 6.5 What waits for XT's readings

- M10 and its tests, and migration 094.
- The final counts for `test_bank_store` and D01.
- XT's deploy checks: 094's self-row, and the rehearsal items of §XT.4.13.
- H's gate 9 moving to `held()`.
- The joint WinBack case.
- Moving UB6, which is needed only once XT's `followup_send.php` hunk exists.
- XT's owner steps and H0c's place in the order.
- XT-O3.

---

## 7. Risks

- **The layer.**
  - Any hunk without its marker, or any copy planted within 30 lines below a 5.18.109 marker, silently weakens an older boundary. ZB02 and `r109_outside` are the defences; keep the controls on their controls.
  - Moving QF's fee block without re-wording its comment would fail ZB02 as written (BP-8).
- **The order in `handle()`.**
  - Four parts insert between W:330 and W:335.
  - A misplaced E check lets the YES reply through (QF58).
  - A misplaced `captureContact` flips QF71.
  - A second `buildContext` repeats uCRM reads, the fee alert and `linkToCrm` (N-24).
- **Behaviour at the copy with every switch off.**
  - **FW:** the strip and the withhold apply from the copy.
  - **L:** the cutoff applies under an existing switch, and the lock moves apply with no switch.
  - **V:** with its switch off, win-back makes no request at all.
  - **XT:** its local readers throw if 094 is missing.

  Each is checked after the copy.
- **Load returning.** FW's strip lets about 308 enquiry follow-ups a month through gate 6 again. With S on, they come 3 hours after the customer's last message. Set the caps before H1 and H3.
- **Ruling R1.** Placing XT's job as designed would block the offers switch's own precondition (BP-1).
- **XT slipping.** If N-XT5 or N-XT2b sends XT back to the owner, the release ships without XT. Keep the seams, and decide at the cut.
- **Secrets and data.** Every new log line carries no phone number and no text. `sf_erase` covers `wa_price_hi` and the LEADSYNC mark.
- **uCRM side effects.** L's sync creates "Customer" clients, and each one fires `client.add`. A staff member may duplicate a lead client when quoting (L109-G4); the staff note covers it.
- **Readings are stale.** The 5 Dec values predate the 18 Dec deploy. Do not set a cap, or build NL-Z4, from them.
