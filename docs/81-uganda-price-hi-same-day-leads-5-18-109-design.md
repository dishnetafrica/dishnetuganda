# 81 — Uganda: a "Hi" after a price reply, a same-day reminder, name and email, leads, existing customers, win-back and a customer's standing (5.18.109 design)

**Status, 28 Dec 2026 (evening):** cut 3 is `3dceff8` (§R.5): cut 2 with the owner's answer on the unread hand-over
(*"Fix it in 5.18.109"*, M7). Its cut check ran 18:07–21:53 UTC and holds (§R.5): 30 runners, 9,664 ok, 6 FAIL, `test_voice_ack`'s six date-aged lines,
which `3767406` fails the same way in the same hour. **The deploy script is derived on it with every value measured, and committed** (§R.6.6, the
end of *Round 5*): `measure109.sh` at 22:14 UTC, PERSONA at 22:29, twice byte for byte by 22:48 (`2f1c7e04…`, 18,535
lines). The copy window's rehearsal cases are written and reviewed; the rehearsal from 109.0 runs them next. Cut 2 (`d351a5b`, re-cut for F-AC1, the owner's
AC-O15) is superseded; its check was stopped at 17:08 UTC. **Earlier the same day:** the release suite's two passes had run on cut 1 (§R.5). E2 fails only 5.18.108's known 13;
E1 fails the same 13 and three lines of one time class in `test_cashbook_physical_list`, which `3767406` fails line for
line in the same window (22:02 UTC): named, not a stop. The deploy script derived on cut 1 (§R.6.6) is replaced by cut 3's.
**Status, 20 Dec 2026:** the release is CUT (§R.5): Parts E, V and U, built and off, with Part FW and O15 (root
docs/80) and migration 093 — cut 1 `d8aa5ce`, local, pushed only on the owner's word. Parts H, S, N, L and XT were never
built and move to a later release (owner, 19 Dec, A-19). The deploy script's design is §R.6.
**Status, 19 Dec 2026:** DESIGN, published for review before build milestones M2–M9.

**Where this comes from.** The body below §R is the draft `wip/design-5.18.107/77-uganda-price-hi-same-day-leads-5-18-108-draft.md`
as it stood on 11 Dec. It was written against 5.18.107 (`771a3c1`) for 5.18.108, and reviewed ten times (Parts H, S, N, L),
four times (Part E) and three times (Parts V and U). On 11 Dec the owner chose "QF alone first", so 5.18.108 shipped
Part QF alone (root `docs/77`, `3767406`, deployed 18 Dec), and these parts moved to **5.18.109, cut on `3767406`**,
together with Part FW (root `docs/80`) and Part XT (root `docs/78`).

**How to read it.**
1. **§R.0** says what changed since the draft: the release, the decisions the re-map and the build plan took, and the
   owner's answers. It wins over everything below it.
2. **§R.1** is the release layer, as built in M0.
3. **§R.2** designs O15, the owner's 26 Nov decision that no part carried.
4. **§R.3** is the re-map, item by item, of the body onto `3767406`. Each item's resolution wins over the body.
6. **§R.4** is the first review of this document (19 Dec). It wins over §R.0–§R.3 and the body where they differ.
5. **The body**, from the heading "77 —" on, is the draft unchanged, word for word. Only its title line is demoted to a
   sub-heading, so that this document has one title. Read it with three substitutions:
   - its line citations are `771a3c1`'s; §R.3 gives `3767406`'s;
   - its "5.18.108" means this release, 5.18.109, and its "5.18.107" means the release this one is cut on, 5.18.108;
   - its hunk marker "5.18.108 (root docs/77 §…)" is "5.18.109 (root docs/81 §…)" (§R.1).

   In its old header, the body's bare "§R" means docs/76's review record. Everywhere else in this document, §R is this
   front matter.

The build plan is `wip/build-5.18.109/PLAN.md` (§0 holds its amendments A-1 to A-16), and the six re-maps are
`wip/build-5.18.109/map-*.json`. Paths are relative to `dishnet-hybrid-sudan/` unless they start with `docs/`,
`scripts/` or `wip/`.

---

## R. 5.18.109: what changed, the release layer, O15 and the re-map

### R.0 What changed since the draft

**The release.**
- 5.18.109 is cut on `3767406` (5.18.108). It carries Parts H, S, N, L, E, V and U (this document), FW (root `docs/80`)
  and XT (root `docs/78`). Each part keeps its own switch, off at the deploy, except where a design says otherwise:
  FW is in force from the copy (FW-O1), and so is this document's O15 setting, inert until it is set (§R.2).
- Uganda only. South Sudan stays byte for byte.
- Migration **093** carries `wa_price_hi` (§C.2) and `wa_conversations.lead_ask_at` (§G). Part XT's tables are **094**.
  Both are declared `new` in the layer.

**What 5.18.108 changed under these parts.** Part QF (root `docs/77`) is built. It added:
- the full quotation layout behind `quote_fees_enabled` and `connection_quote_full_enabled`;
- the YES and payment turn, which hands the chat over on its own key (`escalateYes`);
- the `cq`, `cq_yes` and `own_len` records, and the follow-up scan's `threadText`;
- the guard's fee sums;
- the `turn` leaf `quotation_offer`, kept on a fee refusal;
- Uganda's archived-plan rule (`FeeProducts::split`, `PublicPriceFeed`).

Several QF items were written to be finished here: QF34, QF57, QF58, QF64/QF64b, QF66b, QF71, MQF27 and MQF50
(root `docs/77` §QF.15 table, :1909-1911). §R.3 places each one.

**Decisions taken from the code** (`PLAN.md` §3.2, with §0's amendments). Each is recorded here, and each goes through
this document's review:

| Id | Decision |
|---|---|
| D-1 | `R109_MARK` = `#5\.18\.109[^\n]{0,40}root docs/(?:78\|80\|81) §#u`. Every 5.18.109 hunk carries it in its own added lines (§R.1). |
| D-2 | One order in `handle()`. With O-3 answered "yes": Part X's hold → Part E's own-claim look-up → the reply route → Part E's typing guard → typing → `buildContext` (U's strict read, the kept input, N's leaf) → the voice re-check → **Part E's check** → **U's recompute** (it also re-decides N's exit (b) and items 1–7c, re-reading 7b and 7c from the database, and merges the `turn` leaves, A-6, R1-1) → **`captureContact()` and its emit** → QF's comment and `quotationYesTurn()` (W:331-334, byte for byte, MQF15) → when that returns null, **N's strict item 3** (it unsets `turn.lead_ask` in place; never a second `buildContext`) → `askBrain`. |
| D-3 | `permittedAmounts()`'s output stays byte for byte. `permittedPrices()` holds the lines moved out of it (W:1197-1299). A new `feePrices()` holds each confirmed fee price and Mf × 1–12, and only Part H's priced test reads it. **This supersedes root docs/77 §QF.7.1's "so do the bare fee prices and Mf × 1 to 12"**, for two reasons: FW §FW.3.4 keeps the guard's sums as they are, and Part H's allowlist stays unchanged. QF34 is rewritten to assert `feePrices()` (A-12). A control on QF32's fixture shows the allowlist equal before and after the split. |
| D-4 | W:1197-1299 move word for word, at the same indentation. QF's comment at :1270-1274 is reworded under a 5.18.109 marker, with no "5.18.108" within 40 characters of "root docs/77 §". The MQF17 and MQF71 anchors are code lines, and stay unique. |
| D-5 | Part H writes no row on a `cq_yes` turn. Its write sits in its own `try` between W:433 and W:434, so a throw cannot skip the lead block, Part K's alert or `escalateYes`. A seam case pins this. |
| D-6 | "A Part Q block was placed" is `$quoteBlock !== null && $quoteBlock !== COLLEAGUE_LINE` (as W:1004). It is computed once, after W:1007, and Parts H, N and FW all read it. FW's flag also requires the full layout's `qfOpts`. |
| D-7 | The `lead_ask` record is written only under the full layout. With it off, 5.18.108's string metadata stays byte for byte. `yesModelAsked`'s SELECT widens to rows whose body ends with `lead_ask_text` or an O12 default (QF §QF.12's fallback), with a weakened copy. |
| D-8 | N's exclusion goes in the QUOTATION trigger clause (`DishNetAiBrain.php`:654-655), gated on `lead_ask_enabled` and `transport !== 'web'`, outside `$qfSentence`. Its precedence sentence differs from QP_PREC. |
| D-9 (A-2, R1-12) | The worker drops an empty or phone-equal name, and passes a flag to `BrainContext::build`: an optional parameter whose default keeps every other caller byte for byte. With the flag, `build()` omits an empty name, so the CUSTOMER block's own `?? 'unknown'` (`DishNetAiBrain.php`:1676) prints "unknown"; `build()` otherwise writes `''` (`BrainContext.php`:173). The brain is not changed, so the e-mail drafter, which shares the block, is unchanged on both tenants. Pinned by the sales line's "Name: unknown" case and by the e-mail drafter's empty-name case on both tenants. |
| D-10 | Part H's gate 9 goes through one private method. In M6 it reads `NoAiList::listedId()`; Part XT re-points it to `held()`. |
| D-11 (A-7) | `no_ai_tag_retry` goes immediately before `notify_retry`, the only place ruling R1's checks allow: `OfferSwitch::masterCheck` requires R1's four lines to be the last four jobs, and `test_cron_keepalive_order.php`:96-100 requires them straight after `notify_retry`. **Cost:** a run that uses up the cycle's budget makes master break at `$_m_deadline`, and defer `notify_retry` and R1's four. **Mitigation (R1-7):** Part H's `price_hi` goes in the same place, so the order is `price_hi`, `no_ai_tag_retry`, `notify_retry`. Each job's budget is `$_m_deadline` minus a reserve that covers `notify_retry`, measured in the build. A case starts the job late in the cycle, with a send that overruns, and shows that `notify_retry` still starts. Root docs/78 §XT.4.4, §XT.4.12 and its review finding 10 are amended through this review. |
| D-12 | UB6 is re-anchored on a line that both `r107_outside` and `r109_outside` accept, measured on the built tree. If `followup_send.php` has none, it moves to another file U24 judges, as 5.18.108 moved XBM7. |
| D-13 | Part S's `followup_send.php` hunk goes in :228-382, not :383-412. No 5.18.109 marker goes in `FollowUpService.php`:170-199. |
| D-14 | `set_config` refuses rather than reports:<br>- `lead_ask_enabled` while `ai_lead_capture` or `ai_qualification` is off;<br>- `lead_contact_enabled` while `ai_lead_capture` is off;<br>- Part E's and Part XT's hours outside 1–168;<br>- `price_hi_text` containing a digit, because a stored digit could make a later reply priced.<br>Override mode is reported. |
| D-15 | Part E's form 3 also counts assistant rows carrying `cq_yes`. Part E's row metadata is exactly `{channel, source}`. |
| D-16 | U's support status words appear only when `standing` is present. U keeps the sales `BrainContext::build` input array. |
| D-17 | Part V reads `isArchived === true` exactly. Archived skips and unreadable reads are counted in `skipped` and logged with their own counts; `oldKeys` claims still count. |
| D-18 (R1-8) | `test_bank_store` and `test_master_104` D01 are re-pointed at each milestone that changes them, each as a marked 5.18.109 hunk: M1 (093), M6 (`price_hi`) and M10 (094 and `no_ai_tag_retry`). D01 is re-worded: R1's four are last and in order, and the other flagged jobs are OFF (switch) but not last. |
| D-19 | Every part has a rollback statement (`PLAN.md` §6.3; O15's in §R.4 R1-11). |

**Two marker rules for every part** (A-11):
- A 5.18.109 hunk that rewrites a line marked "5.18.108 … root docs/77 §" drops or rewords that marker. Section ZB
  refuses an older marker in added lines.
- A hunk that only deletes lines carries a 5.18.109 marker comment where they were.

**The owner's answers, 19 Dec** (asked in plain words; `wip/build-5.18.109/owner-decisions.md`), each the recommended
one:

| Id | Answer | Effect |
|---|---|---|
| O-3 | "Yes, save the lead" | QF's reviewed order stands (root docs/77 M18, QF71, MQF27): `captureContact()` and its emit come before `quotationYesTurn()`. |
| O-2 | "No, in both cases" | Part N gains **item 7c**: no `cq_yes` row in the conversation, and no `cq` row younger than the YES window (R1-2). Read with `VoiceAck::metaHas('metadata', …)`. 7c gates only the question, never `captureContact()` (R1-1). With cases and weakened copies. |
| O-1 | "Wait for the 72 hours" | Part S **defers** a follow-up whose phone holds a `cq` row younger than the YES window (R1-2) to that row's time plus the window, with `FollowUpService::defer`, never a skip (R1-3). It is in the run, before the model call, on Uganda only, with cases and weakened copies. |
| O-7 | "No Hi on that reply" | A turn that appended Part N's question writes no `wa_price_hi` row. Built in the N/L milestone, M7. |

**Still for the owner, asked when their step comes** (`PLAN.md` §3.3):
- O-4: the order of the steps after the deploy — **answered 20 Dec**, "Fees first, then rest" (§R.6 RD22);
- O-5: win-back after XT's switch-on, and what that means if XT does not ship (A-8) — **answered 20 Dec**, "Start after
  a check": Part V goes on last, Part X's list the only hold, unless the readings show win-back sending (RD13);
- O-6: the two caps, after the readings — moot for 5.18.109 (Parts S and H moved, A-19);
- O-9: the "YES 2" check in H1 — moot for 5.18.109 (Part H moved);
- O-10: XT-O3, together with XT's twelve open defaults (A-10) — with Part XT's release;
- O-8 and O-11: a "no change" and an owner action — O-8 kept as built (O-8E, 20 Dec); O-11 folded into O-TAG, a typed
  attestation (RD12). The 20 Dec answers are in `wip/build-5.18.109/owner-decisions.md`.

**Readings.** The 5 Dec reading recorded N-E1–N-E4, N-V1–N-V3 and N-U1 (body, §Y.9 and §Z). **N-HL1–N-HL13's values
are recorded nowhere.** None of them blocks M0–M6. The owner re-runs `scripts/part-e-readings.sh` on `3767406` before
M7. `identity_enabled` decides NL-Z4, and `ai_crm_lead_sync` and its history decide BP-4 (stage A reads them anyway).
The caps are set at the switch-on.

**What the critique changed** (`PLAN.md` §0):
- Parts N and L are one milestone (A-1).
- Part L's switch-free behaviour is listed in full (A-15): on Uganda, a lead name equal to the phone counts as empty in
  `merge()`, together with item 12's name rules for the prompt, the follow-up and the quotation. An after-copy check of
  the merge rule runs on a planted lead, and log_mask G18, G19 and E2 are among Part L's suites.
- Win-back's V1 branch is kept (A-8).
- FW-G1's tag check follows root docs/80's own words (A-9).
- The deploy's migration rule follows 5.18.107's (A-4), and the hand-over rule follows CLAUDE.md "Always" (A-13).

### R.1 The release layer (built as M0)

`tests/fixtures/r109_revert.php` is `tests/fixtures/r108_revert.php`'s mechanism one release on:
- `R109_BASE` is `3767406` (full id `37674067984649cbadd906f8f27d03886e3ce207`), read from this checkout's Git and never
  from a working tree. Its manifest must read 5.18.108.
- `R109_MARK` is D-1's. A hunk is 5.18.109's when the marker stands in its own added lines or in the 30 lines above
  it, or when it only closes a block.
- `R109_DECLARED` lists every file 5.18.109 changes or adds, with its kind and reason. Each milestone adds its own
  entries.
- `R109_SETTINGS` lists every setting an added line reads that `3767406` never read.
- `R109_HELD` lists what 5.18.109 leaves byte for byte: `lib/WaSendBudget.php`, `StaffJobsGate.php`, `TenantProfile.php`,
  `PaymentOptions.php`, `QuoteYes.php`, `PaymentClaim.php`, `HumanTakeover.php`, `EvoWebhookGuard.php`,
  `EmailReplyPolicy.php`, `ConversationService.php`, and every existing migration.
- `r109_less()` is the judged root with 5.18.109 taken out. `r108_less_build()` reads it first, so every older boundary
  (YB, XB, U24, N, log_mask D/E, catalogue_direct I, quote_from_ucrm I, I3, I5, QN10, H06 and the M control) meets
  `3767406`'s tree exactly as it did. The chain is r109 → r108 → r107 → r106 → r105.
- Section YB, 5.18.108's own boundary, judges `r109_less()` of the root.
- `r109_outside` names a weakened copy's file. The runner then asserts that the planted edit stands outside every
  5.18.109 marker's window. The quote_followup, quote_from_ucrm and catalogue_direct runners read it, and log_mask's
  `'unmarked'` files are checked against the 5.18.109 windows too.
- Which copies carry it is **measured at each milestone**, not listed in advance (A-5). The rule: every copy whose
  section judges through the chain and that plants in an `R109_DECLARED` file. The first candidates are XBM1, XBM4
  and XBM6 (`lib/DishNetTools.php`, Part E), D4-w1 and E-w2 (`cron_lead_alerts.php`:38, Part L), UB6 and UB7 (Parts S
  and XT), and MI5 and MI7 once Part L declares `lib/QuotationService.php`.

**Section ZB**, 5.18.109's own boundary against `3767406`:

| Check | What it asserts |
|---|---|
| ZB00 | Git supplies `3767406`, and both walks see the plugin. |
| ZB01 | Exactly the declared files change or are added, and none is removed. |
| ZB02 | Every hunk carries the 5.18.109 marker, and none carries 5.18.108's or 5.18.107's in its added lines. A pure deletion carries the marker where its lines were. A declared `manifest.json` changes only its version line. |
| ZB03 | The held files are `3767406`'s. |
| ZB04 | `r109_less()` of the root is `3767406`'s, file for file, with no unmarked hunk left. |
| ZB05 | `php -l`, the PHP 7.4 rules, and the settings. |
| ZB06 | `r109_planted_outside()` refuses a copy planted inside a marker's window, and accepts one 31 or more lines below it. |
| ZB07 | The chain is load-bearing: without 5.18.109 taken out first, the 5.18.108 layer does not reach `771a3c1`. |

Each control scales with what is declared, so the layer passes before any part is built.

- **The weakened copies, ZBM1–ZBM7:**
  - an unmarked hunk;
  - a 5.18.109 hunk carrying 5.18.108's marker;
  - an unmarked pure deletion;
  - an undeclared change;
  - a held file changed;
  - a new setting;
  - a PHP 8 function.

  Each is caught by its own named check.
- **What a copy cannot weaken:** a copy is judged by this checkout's runner, so it cannot weaken the layer's own code.
  ZB02's, ZB05's and ZB06's controls on the controls, and ZB07, show that code is load-bearing in-process instead.

### R.2 O15: plans that are not internet plans

**The decision** (owner, 26 Nov; docs/76 §O O15, and the body's §O):
- Two active uCRM service plans are not internet plans: "ICT Consultancy Services" and "Monthly AI ShopBot Hosting &
  API Usage Charges".
- The assistant must not offer them. They stay active in uCRM for billing.
- docs/76 deferred this to the next release, and no part carried it.

**Today** (`3767406`):
- `FeeProducts::split` takes Uganda's archived plans out of the plan list (§QF.12). Its four callers are the worker's
  `loadCatalogue()`, `web_chat.php`, `scripts/lib/ai_check.php` and `tools/ai_eval.php`.
- `PublicPriceFeed::build` leaves out archived plans, and any name in `config['public_price_exclude']`.
- A plan that is active and not archived reaches the assistant, the website chat, the quotation builder (which reads
  the same context) and the public feed.

**Proposed:**
- **One new setting, `ai_plan_exclude_ids`.** It holds uCRM service-plan ids, comma-separated, each a positive whole
  number.
  - It is Uganda only, and in force from the copy.
  - Absent or empty, nothing changes.
  - Ids, not names: a plan can be renamed in uCRM, and its id cannot. The owner finds the id in the plan's address in
    uCRM.
- **Where it is read:**
  - In `FeeProducts::split`, right after the archived-plan rule. A plan whose id is listed leaves the plan list, so all
    four callers, and the quotation builder that reads their context, lose it together.
  - In `PublicPriceFeed::build`, beside the archived rule, so the website's feed agrees with the assistant.
- **It acts on plans only.** FW's withhold (`FeeProducts::withhold()`, the first step of `split()`) acts on hardware
  rows. The two are independent. Neither logs a count (R1-10).
- **`set_config`:**
  - The key is declared in `$FLAGS` as text.
  - It refuses anything but a comma-separated list of positive whole numbers. Nothing is saved on a refusal.
  - The help names the two plans by what they are, never by a customer.
- **The deploy:**
  - After the copy, the key is absent.
  - On a copy of the data, `set_config` accepts two ids and refuses "12,x".
  - The owner's step after the deploy sets the two ids. The check: the assistant's plan list, read by `ai_check`, no
    longer holds them.
- **Tests:**
  - A listed plan leaves the plan list in all four callers, in the quotation builder's choice and in the feed.
  - An unlisted plan stays.
  - South Sudan is unchanged.
  - With the key absent, the output is the same build's with the key absent and FW's withhold in place (R1-10).
  - An archived plan is still left out.
  - **Weakened copies:** no Uganda gate; the feed not reading the setting; the list read by name instead of by id.
- **Where it is built:** M5, beside FW's withhold, which acts on the same functions.

This is a proposal for this document's review. The owner's decision, "hide them", is not asked again.

### R.4 Review 1 (19 Dec): two lenses, 22 findings, all taken

Two read-only reviewers, one on correctness against `3767406` and one on cross-part consistency, each checked by an
adversarial verifier. **None was refuted, and none is a question for the owner.** Seven were "partly": the finding
held, and the verifier narrowed it or corrected its correction. Each correction below is the narrowed one. The rows of
§R.0 that these findings change are already rewritten above; this list says what changed and why. **Where this list
and anything above it disagree, this list wins.**

**The owner's answers, made workable.**
- **R1-1 (RC-1, RX-02): where item 7c is decided.**
  - 7c is decided with items 1–7b, in `buildContext` and again in U's recompute.
  - The recompute re-reads 7c from `wa_messages`, as it re-reads 7b.
  - 7c gates only `turn.lead_ask` and the appended question. It never gates `captureContact()` or its emit, whose
    predicates stay the count and items 1, 2 and 7b. On a YES turn a `cq` row younger than the window always exists
    (W:2653-2654), so 7c is false there, and QF71 still holds (O-3).
  - QF71's fixture reads "items 1, 2 and 7b holding (7c false on a YES turn)".
  - New cases, each with U on: a `cq_yes` row, and a live `cq` row. In each, the recompute leaves `lead_ask` unset.
  - New weakened copies: the recompute without 7c, and 7c gating `captureContact()`.
- **R1-2 (RC-2): one YES window.** QF reads `connection_quote_yes_hours` fresh, accepts only 1–168, and otherwise uses
  `AiReplyWorker::QF_YES_HOURS` = 72 (W:2609, :2643, :2651-2652). The key is absent by default.
  - One resolver holds that rule, and QF, Part S's hold (O-1) and item 7c (O-2) all read it: a new static
    `FeeProducts::yesWindowHours(array $config): int`. FeeProducts already holds QF's switch readers, and
    `followup_run.php` already loads it.
  - W:2651-2652 is rewritten to call it, under a 5.18.109 marker (A-11); any MQF anchor there is re-checked.
  - Cases: for O-1 and for O-2, the key unset means the 72-hour window applies.
  - Weakened copy: a reader of the raw key.
- **R1-3 (RC-3, RX-03): "wait" is a deferral, never a skip.**
  - `followup_run.php` picks rows `ORDER BY due_at LIMIT followup_run_limit` (`FollowUpService.php`:185-188; `:84`).
    A `continue`-skip leaves `due_at` unchanged, so with production's 2 per 600 s, two quoted customers would take
    every place for up to 72 h. That is the 5.18.106 jam again.
  - O-1 is therefore `FollowUpService::defer($id, <the newest cq row's time> + the R1-2 window, …)`, the pattern at
    `followup_run.php`:117-121. It is counted as deferred and logged.
  - Case: `followup_run_limit` 2, two follow-ups holding a live `cq` and one without. The third is evaluated in the same
    run.
  - Weakened copies: "skip without defer" and "hold removed".
- **R1-4 (RX-04): S-05's case under O-1.** It is two cases:
  - a YES or a payment claim inside the window, then the same-day step: deferred to the window's end, with no draft and
    no model call;
  - after the window: a draft that needs approval, never sent by itself, counted against the run limit.
- **R1-5 (RX-01): QF66b and D-7 under O-2.**
  - With 7c, no real path leaves a `lead_ask` row where QF's condition 7 reads. So QF66b and MQF42 stay on planted rows.
  - The real-path case becomes a 7c case through the real worker:
    - a quotation;
    - a later model turn at N's count, with items 1–7b holding: no question appended, no `lead_ask` record, and
      `lead_ask_at` stays empty;
    - then "YES 1", handled on the `cq` row's key.
  - The weakened copy "no 7c" is caught by it.
  - D-7's widened `yesModelAsked` SELECT is kept as defence only. It is reached only when `connection_quote_yes_hours`
    is raised after an N turn made outside the old window. It is tested by that settings change in the real worker,
    and never described as unreachable.
- **R1-6 (RX-11): the owner's test numbers.**
  - H2 needs a conversation that has never carried `cq_yes`: a fresh number, or H1's number on a line it has never
    written to. It also needs no `cq` row younger than the window.
  - H3 needs no `cq` row younger than the window, or else it expects the step to be deferred to the window's end (S-16,
    with O-1 decided).

**Master's two new jobs.**
- **R1-7 (RC-6, RX-09):**
  - `JobBudget::seconds` is `max(0, min($own, $masterDeadline - $now))` (`lib/JobBudget.php`:15-16). So capping a job's
    own budget protects nothing near the deadline, and an alert or a send counts toward a budget rather than being cut
    off by it.
  - Next to `ai_reply` (`cron/master.php`:194), `price_hi` would stand ahead of about forty jobs, `gdrive_backup` and
    `customer_reminders` among them.
  - **Both jobs therefore go immediately before `notify_retry`, in this order: `price_hi`, `no_ai_tag_retry`,
    `notify_retry`.** That is the only place ruling R1's checks allow (D-11).
  - Each runs on a budget of `$_m_deadline` minus a reserve that covers `notify_retry`. The reserve is measured in
    the build, from the slowest `notify_retry` pass in the suite, with a margin.
  - `price_hi`'s budget is designed in M6 (body §C.3 gains it).
  - The pinning case starts the job late in the cycle, with a send that overruns its count, and shows that
    `notify_retry` still starts.
  - D-11 and body §C.3's "next to `ai_reply`" are superseded.
- **R1-8 (RX-12): D-18.**
  - The two pins are re-pointed at each milestone that changes them, each as a marked 5.18.109 hunk:
    - M1: `test_bank_store` to 093;
    - M6: D01 for `price_hi`;
    - M10: 094 and `no_ai_tag_retry`.
  - D01 is re-worded: R1's four are last and in order, and the other flagged jobs are OFF (switch) but not last.

**O15 (§R.2).**
- **R1-9 (RC-4, RX-08): the tools API.**
  - `ai_tools.php`'s `products` call (:93-95) is ShopBot's tool surface, and returns `getProducts()` unsplit. FW
    applies its withhold there (docs/80:198-200).
  - O15's exclusion is applied there too: plans only, with rows removed and the shape unchanged.
  - It has a test.
- **R1-10 (RC-7): O15's test baseline.**
  - FW's withhold is in force from the copy, so "an empty list leaves 5.18.108's output byte for byte" holds only on a
    fixture with no withheld row. The baseline is therefore the same build with the key absent and FW's withhold in
    place, on a fixture holding a withheld row, a listed plan and an archived plan.
  - `FeeProducts.php`:27 logs nothing, and a count scalar in the products data would join the guard's allowlist on the
    support and account numbers (W:762, :1187-1194). So **O15 logs no count**, and §R.2's "each is logged with its own
    count" is withdrawn.
  - A case asserts that `permittedAmounts()` on a support-number context is equal with the key absent and with it set.
- **R1-11 (RC-8, RX-07): O15 in the deploy.**
  - `ai_plan_exclude_ids` joins `PLAN.md` §4.2 and `R109_SETTINGS`.
  - The owner's step that sets the two ids stands in O-4's order, beside FW's steps 4–6, with its `ai_check` check.
  - The after-copy check runs the installed `split()` and `PublicPriceFeed::build` on planted plan rows:
    - a listed id is dropped;
    - an unlisted id is kept;
    - with the key absent, the output is the same build's with the key absent.
  - A feed check reads past the feed's 10-minute cache (`prices.php`:45-49).
  - The rollback prints: the two non-internet plans return to the assistant's plan list, the tools API and the public
    feed; the key is left set and unread.
  - D-19 points at §R.2 and `PLAN.md` §6.3.

**Part L.**
- **R1-12 (RC-9): D-9 takes its recorded alternative.**
  - The CUSTOMER block (`DishNetAiBrain::dataBlock`, :1676) is shared with the e-mail drafter. On Uganda the drafter
    can build an empty name (`InboundMailWorker.php`:268-272, :294-297), so printing "unknown" there would change
    Uganda's e-mail drafts with no switch.
  - So the brain is not changed. The worker passes a flag to `BrainContext::build`, an optional parameter whose default
    keeps every other caller byte for byte. With the flag, `build()` omits an empty name, and the block's own
    `?? 'unknown'` prints "unknown".
  - L109-S1's case stands as written: an e-mail draft with an empty name gives the same prompt as at `3767406`, on
    both tenants.
  - The sales line's "Name: unknown" case pins the flag.
- **R1-13 (RX-10): BP-4 at stage A.** If `ai_crm_lead_sync` is on with no stamp, stage A stops. The only remedy it
  prints is: switch the sync off before the deploy, and on again after it, which writes the stamp. Leads created while
  it is off are never synced, and stage A says so. The rollback and redeploy text say the same.

**The layer and the stop.**
- **R1-14 (RC-10): S-01's resolution is corrected.** `cron/master.php` is `R109_DECLARED` (changed, by Parts H and
  XT), never `R109_HELD`, as M0 built it. Part S's share is that it adds no master job.
- **R1-15 (RC-5, RX-06): ZBM4 moves.**
  - ZBM4, "an undeclared change to a runtime file", is planted in `lib/KitTaxNote.php`, which FW changes in M5.
    Once declared, ZBM4 would no longer be caught.
  - It moves to a runtime file that is neither declared nor held and that no part's design changes.
  - A new ZB control asserts that this file stays undeclared, so a milestone that declares it fails at the control,
    not at an unexplained surviving copy.
  - ZBM6 and ZBM7 stay. ZB05 reads declared files too. Their anchor at `KitTaxNote.php`:45, which FW keeps, is
    re-checked at M5, and their note is corrected then.
- **R1-16 (RX-05): FW-G1's tag check depends on XT's readings, whether or not XT ships.**
  - **The positive control** reads the tag list, or the tag id N-XT1 confirmed. It never requires a tagged client, so
    removing the tag clears the stop.
  - **The tag field and the phone keys** come from N-XT2/2b and N-XT4.
  - **Without those readings**, FW-G1's tag line is an owner attestation printed by stage A, not a computed PASS.
  - `PLAN.md` A-9 and "if XT slips" are amended to match.

### R.5 The release (20 Dec)

**What ships (A-19):** Part FW and O15, in force from the copy; Parts E, V and U, each built and off behind its own
switch; migration 093, its table and column unused until Parts H and N ship. Parts H, S, N, L and XT, and milestones
M4, M6, M7, M8 and M10, move to a later release. None of them was built, so the layer holds no declaration, setting or
held entry of theirs to remove; M1's migration 093, section PH and `test_bank_store`'s pin of 093 stay.

- **`release/5.18.109`** is one commit on `release/5.18.108` (`3767406`), built from the build branch
  `wip/5.18.109-next` squashed into one. It is pushed only on the owner's word, as every release since 5.18.88. The build
  branch keeps the history; `wip/release-5.18.109.patch` (`git diff 3767406 release/5.18.109`) and the series
  `wip/build-5.18.109/*.mbox` keep it in the development branch, so that it survives a lost container.
- **The release files** (as 5.18.108's §QF.14):
  - `manifest.json`: the version line, 5.18.108 → 5.18.109. Nothing else in it changes (ZB02 checks the hunk);
  - `SAFETY.md`: the 5.18.109 section of the VERSION LOG;
  - the eight version pins, 5.18.108 → 5.18.109: the five distributor tests
    (`tests/test_distributor_{apply,link_ucrm,notify,registry,territory}.php`), `tests/test_bank_boundaries.php` and its
    weakened copy, `tests/test_cashbook_physical_list.php` and `tests/test_quote_company.php` (I5). Each carries
    "5.18.109 (root docs/81 §R.5; was 5.18.108, …)".
  - `R109_DECLARED` declares all ten, as cut 3 of 5.18.108 had to (root docs/77 §QF.14): a file the cut changes and the
    layer does not declare fails every boundary that walks `tests/`.
- **The release suite** (`tests/run.sh`: every `test_*.php` with its weakened copies) runs twice on the release
  commit, each pass alone and outside the Kampala Sunday (Sat 21:00 – Sun 21:00 UTC), as §QF.14.1 found it must. A
  failure that also occurs on `3767406` in the same hour, or a check that needs the live container, is named with its
  reason; any other failure stops the release.
- **The deploy script** `scripts/deploy-5.18.109.sh` is derived from `scripts/deploy-5.18.108.sh` by asserted edits in
  `wip/derive-5.18.109/`, as 5.18.108's was (root docs/77 §QF.15.1), pinned to the release commit, and rehearsed in
  `scripts/harness/deploy-5.18.109/`. Its design is §R.6.

**Cut 1, `d8aa5ce`** (20 Dec 04:22:16 UTC): one commit on `3767406`, its tree byte for byte the build branch's at
`fa59fd5` (the cut edits on `f77eac4`, #39's last commit). 89 files against `3767406`: 72 changed, 17 added (the runtime
files, `SAFETY.md` and `manifest.json` aside, as §QF.14 counts them: 27 changed, 3 added — `lib/ExistingCustomer.php`,
`lib/CustomerStanding.php` and migration 093). Section ZB on
the cut edits: 22 passed, 0 failed — exactly the 89 declared entries, every hunk marked, `manifest.json` changing its
version line only. The seven quick pin runners on the same tree: 921 passed, 0 failed.

**The cut-1 check** (as 5.18.108's cut 3 was checked, root docs/77 §QF.14.1): the 16 runners that read a revert layer
or carry a version pin, each alone, whole, with its weakened copies, from 04:22:41 UTC (`cut109/layer.sh`). Its results,
and the classification of any failure against `3767406` in the same hour, are added here. It runs from the session's
scratchpad (mode 0700), so a runner that drops privileges would fail there; none of the 16 does. Run on a Kampala
Sunday, `test_sales_followup_tool` CK12 is expected to fail on the clock (§QF.14.1's time class).

**Found by it, not a defect of the cut:** `test_catalogue_direct` read 533 ok and 10 FAIL — seven weakened copies not
caught (ME19, MG8–MG14) and two G3 lines printed from inside MG14's own run. Its log says why: "Playwright is not
available here (node: /opt/node22/bin/node)". The check ran under `ulimit -v 6000000`, and under that limit node itself
cannot start (measured: `node -e "require('playwright')"` crashes with it and prints "playwright ok" without it), so
every browser-driven case was a stated limitation and the copies it catches went uncaught. 5.18.108's E5 and E6 set no
such limit. **Binding for this release: no run that drives a browser (`test_catalogue_direct`, `test_quote_from_ucrm`,
and so the release suite) sets `ulimit -v`;** the suite driver sets none. `test_catalogue_direct` is re-run alone
without it after the check, and both runners run whole without it in the suite passes.

**The cut-1 check, result (20 Dec, 04:22–11:59 UTC): the cut holds.** The 16 runs read **8,522 ok and 7 FAIL**, the
tree clean before and after:
- `cut109/layer.sh` ran from 04:22. Its first eight runs ended at 06:19, all 0 FAIL except the `test_catalogue_direct`
  run above. The ninth, `test_quote_from_ucrm`, was cut short by the machine's restart at 09:01.
- `cut109/layer2.sh` ran the rest from 09:02, without `ulimit -v`, and ran `test_catalogue_direct` again: 526 ok,
  0 FAIL, its browser cases run.

The seven FAILs are §QF.14.1's two known classes, and **`3767406` fails exactly the same seven lines** in the same
Kampala Sunday window (the two runners alone, 14:05–14:14 UTC; 394 ok / 1 FAIL and 336 ok / 6 FAIL, as on the cut):
- `test_sales_followup_tool` CK12 — the time class: the send window is shut all Kampala Sunday;
- `test_voice_ack` L05, O05 and P04, two lines each — fixed fixture dates against a prune on the real clock.

Nothing else failed.

**The release suite, passes E1 and E2 on cut 1 `d8aa5ce`** (27 Dec 21:00:01 – 28 Dec 07:12:18 UTC, a Kampala Monday,
alone, the tree clean before and after). The machine restarted every five hours on 20–21 Dec, and a pass takes about
six, so the suite was made resumable (`wip/build-5.18.109/suite/`, MILESTONES records how): each finished file is
recorded with its exit code, a cut file runs again whole, and each file is read by its **last** record. E1 was resumed
at 21:05, 23:06 and 01:06; E2 at 03:06 and 05:07, from then on detached. No test file, rehearsal or deploy script ran
beside either pass; read-only review agents and the F-AC1 drafts' own php checks (scratchpad only, no server or
database) did.
- **E2: 317 files, 24,778 passed, 13 failed — 5.18.108's known 13, line for line** (root docs/77 §QF.14.1, E5 and E6):
  the seven container-only checks (`test_install_authorisation` ×2, `test_mail_quote`, `test_migration_integrity`,
  `test_secure_file` ×3) and `test_voice_ack`'s six date-aged lines (L05, O05, P04, two each).
- **E1: 317 files, 24,732 passed, 16 failed** — the same 13, line for line, and **three lines of one cause**:
  `test_cashbook_physical_list`'s control *"both the maintenance and the daily-report reads hold cash and not-cash rows"*
  and the two lines of its mutants that first run it. The test plants its rows on Kampala dates but its reader takes
  today and yesterday under PHP's default zone, UTC, so from 21:00 to 24:00 UTC the daily report reads empty; E1 ran it
  at about 21:1x UTC, and E2, at about 01:50, passed both files (496/0 and 49/0). Every other file reads the same counts
  in both passes. Both commits were to run the two files, each alone, inside 21:00–24:00 UTC on 28 Dec
  (`cut109/cashbook_window.sh`): if `3767406` failed the same control there, a time class of the test; if it passed
  where `d8aa5ce` failed, the release would stop.
- **Named, 28 Dec 22:02–22:07 UTC** (Kampala Tuesday 01:02–01:07; moved from 21:05 to after the cut-3 check; nothing
  else running; both trees clean before and after): **`3767406` failed the same three lines as `d8aa5ce`**, each file
  alone — `test_cashbook_physical_list` 495 ok / 1 FAIL on both, the control above; its mutant runner 4 ok / 2 FAIL on
  both, *"The control failed: no weakened copy is judged against a harness that does not pass unchanged"* (so 4, not 49).
  **They are a time class of the test, shared with the live release, not the cut's.**
- **The cut reads as declared in both passes:** ZB01 exactly the 89 declared entries against `3767406`, ZB04's control
  (1,487 files kept), YB01 the 52 against `771a3c1`, `test_log_mask` D1 the 49 (89 files).
- **Leaks, as 5.18.108's passes had them:** `test_customer_pwa` left its `php -S` server once per pass; the three
  stand-in servers of a `test_quote_summary` run the first runner orphaned at 23:05 were left too. All five were stopped
  by pid after E2, and the cut runs' four `/tmp` folders removed by name.

**Cut 2, `d351a5ba59990f8631aeeb27d6b46d489b88558c` (28 Dec 13:26 UTC) — the re-cut for F-AC1.** The owner answered AC-O15
on 28 Dec: *"Inside 5.18.109"*. The balance-sign fix (root docs/82 §AC.16, F-AC1 and F-AC11) joins the release, and the
owner approved its three new texts as drafted. The fix is `wip/f-ac1/v4`: v3 with its markers re-pointed to 5.18.109's,
proved to differ from v3 in nothing else, plus one marker comment where the "4" branch's moved line was (section ZB's
rule). It went onto the build series as **M6** (`c4eafbd`, then `3811be0`). There `R109_MARK` admits root docs/82,
`R109_DECLARED` gains 16 entries (89 to 105) and extends the reasons of `lib/DishNetTools.php` and `lib/DishNetAiBrain.php`,
and SAFETY.md's 5.18.109 entry names F-AC1 on both tenants. Before the cut:
`test_balance_sign` 224/0, the three amended tests 153/0, 110/0 and 72/0, `test_staff_jobs_south_sudan` 52/0, and
sections ZB and YB with their copies 803/0. The first run read 798/5: one unmarked pure deletion, fixed by round 2.
Cut 2 is one commit on `3767406`, its tree `3811be0`'s, **105 files** (cut 1's 89 and 16 more), keeping cut 1's author
date. Its message is cut 1's with F-AC1's clause, since the scope changed. Cut 1 is kept as `refs/keep/5.18.109-cut1`.
`release/5.18.109` and `refs/keep/5.18.109-wip` moved, locally; `wip/release-5.18.109.patch` is the diff of 3767406 and
cut 2 (105 files). **F-AC1 is not tenant-gated:** South Sudan takes this release only after N-AC18 has read its sign
there. Everything that read cut 1 runs again on cut 2:
1. the cut check, every layer-reading and version-pinned runner plus F-AC1's own, each alone;
2. partB's measurements (`measure109.sh`);
3. the derivation on the new pin, PERSONA measured again;
4. the rehearsal from 109.0;
5. the suite's two passes.

The suite's E1 and E2 above stand as cut 1's record.

**Cut 3, `3dceff8434995ee2d423ca6ac031d4074ee25e49` (28 Dec 18:07 UTC) — the owner's answer on the unread hand-over.**
The review of cut 2 found that F-AC1's hand-over for a balance that could not be read went through the older path's
staff alert, which also files a uCRM job for the field engineer and WhatsApps him (FAC1-CODE-01). The owner chose
*"Fix it in 5.18.109"* (root docs/82, `ca22478`): an unread balance alerts the accounts team only; "4" from the
accounts menu still files its job. Built as **M7** on the build series (`03f20a1`, then `0fb0796` after its own review):
`alertStaff()` and `handToAccounts()` take `$fieldJob`, default true, and only the unread path passes false. Its test
runs the older path's turns against a fake uCRM on 127.0.0.1 and a fictitious engineer: an unread balance files no job
and sends him no WhatsApp, "4" files one and sends one. Checks before the cut: `test_balance_sign` **236/0** (was 224),
`test_quote_followup` ZB+YB **803/0**, and the five other tests that load the service with `test_log_mask`, all 0
failed. Cut 3 is one commit on `3767406` with `0fb0796`'s tree, **105 files** as cut 2 (four differ: SAFETY.md,
`lib/BalanceSign.php`, `lib/WaAutoReplyService.php`, `tests/test_balance_sign.php`), cut 1's author date, and cut 2's
message with M7's clause. Cut 2 is kept as `refs/keep/5.18.109-cut2`; `release/5.18.109` and `refs/keep/5.18.109-wip`
moved, locally; `wip/release-5.18.109.patch` is the diff of 3767406 and cut 3, and `wip/build-5.18.109/m6-m7-wip.mbox`
holds M6 and M7 (four commits on `fa59fd5`). The cut-3 check is cut 2's list and the five others (`cut3check.sh`).

**The cut-3 check, result (28 Dec, 18:07:56–21:53:45 UTC): the cut holds.** The 30 runners, each alone, read **9,664 ok
and 6 FAIL**, the tree clean before and after. Phase A ran under `ulimit -v 6000000`; the browser-driven three ran
without it (`test_catalogue_direct` 526/0, `test_quote_from_ucrm` 1,729/0, `test_quote_summary` 102/0).
`test_balance_sign` read 236/0. The cashbook runners ran 18:11–18:30 UTC, outside the time window: 496/0 and 49/0.
- The six FAILs are `test_voice_ack`'s known date-aged lines (L05, O05, P04, two each).
- **`3767406` fails exactly the same six** in the same hour: each alone, 21:55 and 21:57 UTC, 336 ok / 6 FAIL on both
  (`cut109/voiceack_pair.sh`).

Nothing else failed.

**Measured on cut 3** (partB's MEASURED): `measure109.sh` ran at 22:14 UTC, PHP 8.3.6. Its control, `3767406`, gave the
values measured on it on 14 Dec. Cut 3 gave the same five:
- the Uganda and South Sudan event signatures;
- `wa.no_ai_alert`, both ways;
- T1: 548 passed, 0 failed;
- T4: 20 passed, 0 failed, 0 skipped.

`MEASURED_ON` is now cut 3, so these five no longer need `DERIVE_ALLOW_EXPECTED`.

**The release suite on cut 3, passes E3 and E4** (from 30 Dec 02:41:51 UTC, a Kampala Wednesday, alone, the tree clean
before and after). `wip/build-5.18.109/suite/c3/` holds cut 1's resumable runner pinned to `3dceff8`, and `sched3.sh`,
which runs E3 then E4, refuses beside the rehearsal and waits out a Kampala Sunday. No test file, rehearsal, deploy
script, agent or workflow ran beside either pass: the read-only review of §R.6.7 ended at 02:41:44, seven seconds
before E3 started, and the next agent started after E4 ended. Beside E3 ran git and GitHub on the main checkout (this
branch's commits and pushes, a merge of `main`, a pull request) and edits to the docs/07 draft in the scratchpad.
Beside E4 ran the writing of E3's record (Python over the logs, asserted edits to these documents, read-only `git diff`
between commits), its commit and push, `b1fe1af`, and the session's own watchers, each replaced when its time limit or
the restart stopped it. At 09:36:22 UTC the session restarted: that stopped two watchers and not the runner.
`sched3.sh` kept its pid, and E4's log shows no resume.
- **E3 (02:41:51–06:56:00 UTC, never resumed): 318 files, 25,017 passed, 13 failed — the known 13, line for line as
  E1 and E2** (the seven container-only checks and `test_voice_ack`'s six date-aged lines). Against E2, three files read
  differently and nothing else: `test_balance_sign` is new, 236/0; `test_staff_jobs_south_sudan` 52/0 (was 51) and
  `test_wa_offers` 933/0 (was 931), each by F-AC1's declared lines for the WA Inbox's balance header. Those 239 checks
  are the whole difference. The cashbook runners ran between 02:56 and 03:30 UTC (the log's stamps on either side),
  outside the time window: 496/0 and 49/0. `wip/build-5.18.109/suite/c3/E3-summary.txt` holds both readings.
- **E4 (06:56:00–11:25:42 UTC, never resumed): 318 files, 25,017 passed, 13 failed — the known 13 again, and every
  file's record equal to E3's** (its exit code, passed count and FAIL lines, by `perfile.py`). Against E2 it reads E3's
  three differences and nothing else. The cashbook runners ran between 07:10 and 07:45 UTC: 496/0 and 49/0.
  `wip/build-5.18.109/suite/c3/E4-summary.txt` holds the readings.
- **What the counts count:** `classify.py`'s, as for E1 and E2 — each file by its last record, and the lines it prints
  `ok`. `test_whatsapp_admin_only` reports 104 passed but prints 63 `ok` lines, so a count that takes each file's own
  total where it prints one (24 files print none) reads 41 more, in every pass alike. No comparison changes.
- **The cut reads as declared, in both passes:** ZB01 exactly the 105 declared entries against `3767406`, ZB04's
  control (1,487 files kept), YB01 the 52 against `771a3c1`, `test_log_mask` D1 the 49 (89 files).
- **The leak, as before:** `test_customer_pwa` left its `php -S` server in each pass (started 03:30:13 and 07:45:42).
  Both were stopped by pid at 11:26 UTC, after E4, each command line read first; their folders were already gone, and
  no `php -S` is left. In `/tmp` each pass added only test folders and files and removed only fake-service state files
  the tests rewrite; at the restart the session also replaced its own diagnostic files (three added, one removed).
- **`test_voice_ack`'s six, measured against `3767406`:** E4's log bounds its run of that file only to 08:54–11:16
  UTC, so after E4 it was run alone on cut 3 and then on `3767406`, back to back (11:37:49–11:42:29 UTC,
  `c3/voiceack_pair_e4.sh`, the cut-3 check's script with its own output folder). Each read 336 ok and the same six
  FAIL lines as E3 and E4, the tree clean after (`c3/voiceack-pair-E4.txt`). The seven container-only checks need the
  live container (root docs/77 §QF.14.1).

**The release suite holds on cut 3.** Two passes, each alone, the tree clean before and after, each failing the same
13 lines and nothing else: six shared with `3767406`, measured, and seven that need the live container. By §R.5's rule
nothing stops the release.

**If a re-cut is needed** (5.18.108 needed two): the new cut is one commit on `3767406` again, keeping cut 1's author
date and message, as `f8881d4` and `3767406` kept `ba8f787`'s; `R109_DECLARED` gains every newly changed file (the cut-3
lesson); `refs/keep/5.18.109-wip`, `wip/release-5.18.109.patch` and the build series move with it; this section lists
the new hash and why; the deploy script is derived again on it (its pin is a parameter, §R.6 RD26); and the checks
that read a revert layer run again, not only the corrected files.

**After the suite, in order** (5.18.108's sequence, docs/07 :17838–17915): the docs/07 entry, written before the push;
the push of `release/5.18.109` on the owner's word, recorded with the remote's full hash read back
(`git ls-remote`); then the fw-wording harness's default commit moves to the pushed release (it names a work commit,
`259b24b`, which only local refs reach); then the owner's readings, `--check`, the deploy, `--after-only` and the
quarantine's `--check`, each recorded in docs/07 as it happens.

### R.6 `scripts/deploy-5.18.109.sh` — the design (20 Dec, before any derivation)

#### R.6.1 How it is made

- **Derived from `scripts/deploy-5.18.108.sh` exactly as committed** (`309111b`, 16,463 lines, sha256
  `e0851a10aeb3714d…`), by asserted edits in `wip/derive-5.18.109/`, the 5.18.108 driver and its parts carried and
  re-pointed (`d108lib.py` as `d109lib.py`), exactly as root docs/77 §QF.15.1 made 5.18.108's. Every edit asserts its
  anchor, its count, its replacements and its result; any failure exits non-zero and writes nothing. The driver takes the
  release commit as a parameter and refuses one that is not a full 40-hex hash, not one commit on
  `37674067984649cbadd906f8f27d03886e3ce207`, not saying 5.18.109 in its manifest, or touching a path outside
  `dishnet-hybrid-sudan/`. Derived twice, byte for byte the same; `bash -n` on the result.
- **Every count, list and sha256 is read off Git at the release commit, never typed.** Cut 1's figures (89 files: 72
  changed, 17 added; runtime 27 changed, 3 added) are expectations the driver re-reads; a difference is refused.
- **5.18.108's edits are not re-run;** its Git assertions are reused, re-pointed. **5.18.107's first-apply migration
  machinery** (retired by 5.18.108's QD5) is revived for 093 from `scripts/deploy-5.18.107.sh`'s text, re-pointed.
- **The map** is the cut map's deploy section (`cut109/map_deploy.json`, 20 Dec; one reader and a completeness critic)
  and, before the derivation, a part-by-part map of `wip/derive-5.18.108/` against cut 1 (`wip/derive-5.18.109/MAP.md`).
  Where the maps and this section differ, this section is right.
- **Reviewed before it is derived, and the derivation reviewed after,** as §QF.15.6 and §QF.15.7 were.

#### R.6.2 What 5.18.109 changes for the deploy, in one paragraph

One migration, 093, additive and read by nothing in this release, applied at the copy's first boot. Part FW and O15's
code are in force from the copy with no switch: the new quotation line and code defaults, Support Charges withheld on
Uganda, the follow-up scan's strip (about 300 enquiry follow-ups a month that the old wording closed become due again,
docs/80 §FW.5.2 N-FW5), the prompt's two Uganda edits; O15 does nothing until `ai_plan_exclude_ids` is set. Three new
switches, all off and absent on the live install: `existing_customer_enabled` (Part E), `winback_ended_enabled` (Part
V; **off means today's win-back makes no uCRM request at all**, where 5.18.108's reads uCRM every day) and
`customer_standing_enabled` (Part U). (5.18.108's win-back asks uCRM each day for status 3, and for 5 when 3 returns
nothing.) Part QF's two switches stay off (the switch-on is suspended, docs/77 §QF.15.9)
and are 5.18.109's too. The live tax texts hold O-9's sentence with the amount; the owner's `scripts/fw-wording.sh`
writes FW's sentence with the amount after the deploy (O-10). The rollback goes to `3767406`.

#### R.6.3 Decisions (RD1–RD26), each with its reason

**Amended by the design review (§R.6.5, RD27–RD40); where they differ, §R.6.5 is right.**

| | Decision | Reason |
|---|---|---|
| **RD1** | **Identity.** EXPECTED_VERSION 5.18.109, RELEASE_BRANCH `release/5.18.109`, OUT `/root/dnb-5.18.109`, STATE `state-5.18.109.env`, the lk key file `lk-key-5.18.109`; BASELINE `3767406` (5.18.108), its comment: live since the copy of 18 Dec 19:33:49 UTC, second `--after-only` PASSED 20:18:45 UTC, the quarantine's `--check` PASSED 20:23:35 UTC (A14), Part QF's switch-on suspended. | One name per release, as before. |
| **RD2** | **COPY_MARK stays `workers/AiReplyWorker.php`;** the derivation asserts it is in the delta, changed, and exists at `3767406`. | QD1's rule; the worker runs every `ai.reply`. |
| **RD3** | **The PREV chain grows by one** (PREV12 = 5.18.97). | QD2's rule; dropping it is its own decision. |
| **RD4** | **The lists, read off Git:** kept = 5.18.108's kept ∪ pinned − 5.18.109's delta, each identical at base and pin; HELD loses the four files 5.18.109 changes (`lib/QuoteTaxLine.php`, `tools/sales_followup.php`, `tests/test_catalogue_direct.php`, `tests/test_wa_send_budget.php`); QC-RB1's words are the 17 added basenames and its control `tests/fixtures/r109_revert.php` (sha256 pinned); QC_TEST_GLOBS regains MigrationRunner's migrations glob. | partA's mechanism; a hand count is never trusted. |
| **RD5** | **Migration 093: 5.18.107's first-apply machinery, revived and re-pointed** (`MIG109_*`): A0 requires exactly one added migration, `093_price_hi_lead_ask.sql`, never modified, at its sha256 and md5, its `_schema_checks` CREATE equal to 089's at the pin; **MG-G1 accepts two states** — 092 last and 093 absent (a first deploy), or 093 present and whole (checksum, `_schema_checks` 6/6, its five objects and `lead_ask_at` as the pin's 093 makes them: a redeploy) — and refuses 094, a partial 093, or anything else, nothing changed; the `:memory:` reference build applies 017 (`wa_conversations`) before 093's ALTER; QF-G2's trial through the pin's runner (first deploy: 093 ok, 8 statements, 6/6; redeploy: none pending) and **neg093** on a copy of its own; **MG-CA1** waits up to 60 s for 093 in the live ledger, read-only, then reads one fresh copy; **MG-CA2** reads 093's OK or PARTIAL lines (PARTIAL is a FAIL); **R7** (`db_mig109`) requires `applied` on a first deploy and `same` on a redeploy; **LK-CA2** accepts exactly +093:6/6 where MG-G1 read absent; keepcheck's K4b requires the one-row branch again. MG_G1 is recorded in the state file for `--after-only`. 092's note (QD6) and NA-CA1 stay. | 5.18.107 applied 092 the same way (root docs/76 §T.3); 5.18.108 retired it only because it added no migration. |
| **RD6** | **The FAILED summary's lead for 093:** no shipped code reads `wa_price_hi` or `lead_ask_at`, so a PARTIAL 093 stops no reply; the lead names the ledger fact and that the runner never re-runs 093 and every redeploy is refused until it is repaired by hand. NA-CA1's 092 lead (QD7) stays. | A lead that says "no reply" when none is affected would be false. |
| **RD7** | **NS-G1 and NS-B1 stay on Part QF's two switches,** in four places with their positive controls; their remedy is the installed tool's off pair (`connection_quote_full_enabled` first), since 5.18.108's `set_config` manages both. The git-archive repair for them goes. | QF's switch-on is suspended; a switch found on would put the full layout in force at the copy. |
| **RD8** | **Parts E, V and U at stage A:** `existing_customer_enabled`, `winback_ended_enabled` and `customer_standing_enabled`, read in the same four places with positive controls: **any on is NO-GO**, at the first deploy and on `--redeploy`, naming the places. The other five new keys (Part E's four settings, `ai_plan_exclude_ids`) are reported, never judged. The remedy printed for a switch found on is 5.18.109's own `set_config` from the pin's git archive, run in the run's `/tmp` (the shape 5.18.108's script used for QF's keys under 5.18.107). | Measured: 5.18.108's `set_config` refuses all eight keys ("not one of the settings this tool manages"), so on a first deploy only a generic writer can have set one, and after a rollback the installed tool cannot clear it. A switch on at the copy would put its part in force without the owner's step. |
| **RD9** | **The writers re-measured on `3767406`:** the derivation asserts that no 5.18.108 file writes any of the eight new keys except through the generic store and file writers. | So that RD8's "no 5.18.108 tool sets it" holds (QD11's pattern). |
| **RD10** | **LK's keep list gains the eight keys;** the copies read the three switches and `ai_plan_exclude_ids` as the live install does. LK-AO then names the owner's later settings as changes since the deploy. | QD12, QD13. |
| **RD11** | **SA's readings stay as readings:** the settings text v10 (`fb5bf654fb7f`), a plain note; StaffJobsGate on Uganda; the plan rows kept for FW-CA1 and O15-CA1 (no request added). **SA-G1's refusal becomes a capitals note:** the archived-plan skip is live under `3767406`, so a 5.18.109 copy changes nothing there. | QD18 refused because the skip came in force at 5.18.108's copy; it no longer does. |
| **RD12** | **FW-G1, stage A, read only, counts and words:** (a) the three tax texts as the workers read them, one class each — the interim sentence, O-9's sentence with an amount, FW's plain, FW's with an amount, a recorded UCC form, other, empty or unset — and whether all three are one text (reported, never refused, never the amount); (b) the Support Charges product: present, archived or absent, kept off the forms or not; (c) the standard records: those carrying a kit, the Regulatory Fee line and Support Charges; (d) an active row named like Support Charges in `kyc_devices.json`, on a copy; (e) **the "No Auto Reply" attestation, typed (owner, O-TAG):** in the deploy and `--redeploy` runs, after GO and before DEPLOY is typed, the owner types `NOTAGGED` to confirm that no uCRM client carries the tag or that every tagged client's numbers are on Part X's list; anything else is NO-GO, nothing changed. `--check` says it will be asked. | docs/80 §FW.3.9; R1-16 (XT's readings are not back, so the tag line is an attestation, never a computed PASS). FW's strip revives about 300 follow-ups a month, and Part X's list is the only hold on a tagged client. |
| **RD13** | **Win-back at stage A (O-5, §Z.3 V1):** on QF-G1's copy, read-only, the win-back claims (`WB%` in `notification_dedup`) and win-back rows in `wa_auto_sends` in the last 60 days, as counts. If any, a capitals note: today's win-back is sending and stops at the copy until Part V is on, so H0c is printed first after the deploy. | Part V off means no uCRM request at all; the owner chose "start after a check", and V1 keeps it from stopping silently. |
| **RD14** | **The revived follow-ups (a note):** stage A reads `followup_auto_send` as the workers read it and names it beside "about 300 follow-ups a month become due again from the copy (FW's strip)". | Whether they send unread is that setting's; the owner should see it before the copy. |
| **RD15** | **After the copy, through the installed code:** the eight new keys absent (a first deploy; in `--after-only`, LK-AO's note); `ExistingCustomer::LIVE_STATUSES === [1, 3]`; `tools/sales_followup.php show` reads E, V and U off; **FW-CA1** (the withhold through every reader on stage A's rows with planted controls −1 "Support Charges" dropped and −2 kept; the Regulatory Fee in hardware with QF off and in FEES with QF on, in memory; `QuoteTaxLine::TEXT`; the code defaults FW plain; the both-modes strip on a planted thread; the feed's 10-minute cache named); **O15-CA1** (key absent; planted ids dropped and kept; the key-absent build equals the withhold-only build; the tools API's shape kept); **the `set_config` refusals** on a copy, saving nothing: an `existing_customer_scope` other than `sales` or `all`, the two hour keys at 0 and 169, a reply text over 300 characters or holding an escalation word, `ai_plan_exclude_ids` "12,x"; controls: two ids accepted, QF's order refusal still holds. | docs/80 §FW.3.9; docs/81 §R.2, R1-9–R1-11, §Y.6. Nothing of H, S, N, L or XT is checked: they do not ship. |
| **RD16** | **A10, R16 and RB (PERSONA):** FW's two declared replacements (`tests/fixtures/fw_prompt.php` at the pin) are applied to the base root's prompts before the comparison; each must occur exactly once in `sales` and `sales_identified` and zero times in every other case and the control, else `?repl:<case>:<n>` and NO-GO; expected `cases=12 same=12`. RB applies none. The signatures are MEASURED by the rehearsal (QD23's rule). | E and U change the prompt only with a standing or a switch, which no PERSONA case has; a zero count must refuse, never pass (the FW gate's reading is unverified on 8.1). |
| **RD17** | **AC_L1_SUMS re-derived from the pin;** `webhook.php` is not in 5.18.109's delta, so AC-CA2 compares identical files again and QD22's text goes. The derivation verifies that the drive's cases 5 and 6 print no tax line under its configuration (`QuoteTaxLine::TEXT` changes). | |
| **RD18** | **LM's same-file rule re-pointed:** 5.18.109 changes none of LM's files, so `webhook.php` rejoins the kept list. ME-CA1 judges the four follow-up jobs (`followup_run.php` changes); ME-CA2 `ai_reply` and `inbound_mail`. | QD20, QD21, one release on. |
| **RD19** | **Before a rollback (rb_pre109),** each its own command with text between, logging in `/root/dnb-5.18.109`, printed only where LK-RB0 reads the switch on or unread: `connection_quote_full_enabled` 0, `quote_fees_enabled` 0, then `existing_customer_enabled`, `winback_ended_enabled` and `customer_standing_enabled` 0, through 5.18.109's installed `set_config`. `ai_plan_exclude_ids` stays: 5.18.108 does not read it. **The tax texts** are read as one class per key: FW's sentence with an amount (or O-9's, or the interim) as one text reads "true under 5.18.108's live block: nothing to restore" (O-PAUSE); a mixed set is named. No wording restore is printed. | 5.18.108's `set_config` cannot clear the E, V and U switches (RD8); the owner keeps the fee sentence through a rollback (O-PAUSE). |
| **RD20** | **The rollback statement, printed alone (CC-17),** says what comes back and what stays: FW's list (docs/80 §FW.3.9: the URA/UCC quotation line, Support Charges as a one-time HARDWARE item in the assistant, the feed, the tools API and the import unless the product is deleted, the prompt's TAX rule, the "ucc" closings); O15's plans back in the list (the key stays, unread); Parts E and U ignored; win-back on status 3, else 5, again; 093's table, column, row and file stay; the Knowledge Base rows as refreshed; the owner's acts in uCRM (template, standard records, Support Charges kept off); v10 is 5.18.108's own; QD29's open YES windows count. | The owner decides a rollback knowing what it changes. |
| **RD21** | **After the put-back (rb109),** as rb108: master is 5.18.108's, LK-RB1, LM-RB1, the QF switches read again, QC-RB1 over the 17 added files, QC-RB2, D2 = A, ECO Bank and the rest of RB. | Carried. |
| **RD22** | **The owner's steps (O-4), printed only after a PASSED `--after-only`,** each write command a display variable alone, keyed on LK-AO's readings: **the same day** — `scripts/fw-wording.sh` (typed YES) while the texts read O-9's or the interim sentence, "done" once they read FW's with an amount; Knowledge Base part 1, `--dry-run` first; O15's `set_config ai_plan_exclude_ids 10,12` (the two ids the readings of 20 Dec listed, confirmed by the owner); then the checks (`--after-only` again, the AI check, N-FW3); **next** — H0 (Part E) and H0b (Part U) together; **then**, once the owner's uCRM steps 1–3 are done, Part QF's switch-on in its order with Knowledge Base part 2 and its checks; **last** — H0c (Part V), unless RD13 read win-back sending, in which case H0c is printed first. §QF.16 is never printed. | The owner's answers of 20 Dec (O-4, O-5, O-KB1, O-IDS). |
| **RD23** | **The header** describes E, V and U (built, off), FW and O15 (from the copy) and 093, and carries no H, S, N, L or XT text, no surcharge or plan operation, no `qf-wording-switch-on.sh`, no QD30 undo; keepcheck and partZ refuse those texts. | 5.18.108's `--after-only` still prints §QF.16 "not to be followed"; 5.18.109's prints none of it. |
| **RD24** | **No real amount is ever printed or pinned:** the tax texts are classed by pattern plus a round trip (FA_RE, FW_RE), never by a sha prefix of a sentence carrying an amount. | CC-05, CC-18; the amount follows uCRM's price. |
| **RD25** | **The rehearsal** (`scripts/harness/deploy-5.18.109/`) starts from 5.18.108 live as it is: `3767406`, QF off in all four places, K, Q and W.1 on, v10, 092 last, O-9's sentence at a fictitious amount reached the way the owner reached it, no E, V, U or O15 key. It is chained on 5.18.108's rehearsal and recorded in parts if one session cannot hold it (§QF.15.8's R2). It runs: stage A's refusals (a QF switch on, NS-B1, an E, V or U switch on, 094, a partial 093, the attestation declined); V1's automatic rollback with 093 applied; the first deploy; `--after-only`; the same-day steps as printed (fw-wording.sh, KB part 1, O15's ids and a refused "12,x"); H0 and H0b; the switch-on; the full layout off alone; both off; `fw-wording.sh --restore` and apply again; declined rollbacks, then rollbacks from each text state and with an E switch left on; a `--redeploy` with 093 present and whole; the one-block rule over every output. Each run alone; fictitious numbers only. | §QF.15.8's pattern; docs/80 §FW.3.9's list as cut by A-19. |
| **RD26** | **Order:** this design and its review; the derivation map; the derivation, twice byte for byte, on the release commit; the derivation review and a fix check; the rehearsal; the hand-over. If the release suite forces a new cut, the derivation is re-run on it (its pin is a parameter). | §QF.15.5. |

#### R.6.4 What the script never does

It writes no setting, in the deploy or in its rollback: every switch, the wording, the Knowledge Base and O15's ids are
the owner's own commands, printed one at a time. It changes nothing in uCRM (GETs only, counted). It runs no wording
script and no `set_config` on the live install (its refusal checks run on copies). It never prints a phone number, a
name or an amount, and never shares a copyable block between a deploy command and a rollback command.

#### R.6.5 The design review (20 Dec): 31 findings, all taken

Two read-only lenses on RD1–RD26 (`wip/derive-5.18.109/review-design-correctness.json`, 16 findings, 30 claims confirmed;
`review-design-owner-path.json`, 15 findings, 11 confirmed). None was refuted by the other. Each is taken as below;
**where this table and RD1–RD26 differ, this table is right.**

| Finding | Decision |
|---|---|
| **RVC-1, RVS-14** (major): RD5 revived only the deploy half of 5.18.107's first-apply machinery | **RD27.** The rollback and `--after-only` halves come back too: `lk_mg_g1` with its rollback case (the stage-A ledger read 092 last → 093 absent), RB's ledger rule "either" only where 093 was absent at the rollback's stage A, R7's comparison with the deploy's record "loose either" in `--after-only`, and LK-RB1 through `lk_mg_g1`. Each is keyed on what MG-G1 (or the rollback's stage-A ledger) read, never on "first deploy" or "redeploy". K4b requires all of them. RD20 adds: if 093 was absent at the rollback, 5.18.108's own runner applies it at its next boot (the file stays on disk). RD25 rehearses V1 before and after 093's boot, and a rollback with 093 absent at its stage A. |
| **RVC-2** (major): FW's checks need product rows, not plan rows | **RD28.** `qo_run a` also keeps QL-G1's product rows (id, name, archived, isActive) from the `products?limit=500` answer it already reads — no request added; names stay in memory or in the run's folder, never printed. FW-G1 (b), (c) and FW-CA1 read them. FW-CA1's −1 and −2 controls are hardware rows, run through `DishNetTools`' mapping, `split`, the feed, the shop and the tools API. |
| **RVC-3** (major): keepcheck's coverage | **RD29.** K1's act clause covers the three new switches, Part E's four settings and `ai_plan_exclude_ids`, with a weakened copy each; K5's display variables gain every new printed write command (the E/V/U offs and their repairs, O15's set, `fw-wording.sh`, the Knowledge Base parts, H0, H0b, H0c), each in a known form; K6 gains neg093; keepcheck refuses an empty display variable. |
| **RVC-4** (minor): the remedy's shape | RD8's remedy is `owner_cmds`' shape: a display variable, never run by the script, extracting 5.18.109's `lib/`, `profiles/` and `tools/` from the pin into a `mktemp -d` folder inside the container when the owner runs it, removed after. NS-G1's caveat is carried: a switch on in `<plugin>/data/config.json` or `<data>/config.json` is not cleared by `set_config` — send the log first. |
| **RVC-5, RVS-2** (minor, major): after-copy checks that fail every later run | **RD30.** After the copy the three switches are judged **off** (absent or 0), never "absent", and the other five keys **as stage A read them** (LK-B1 to LK-CA1 equality). In `--after-only` all eight are judged against LK-AO; where a switch reads on, an **-ON check** runs through the installed code (E on: `LIVE_STATUSES` and `show` read on; U on: `show`; V on: `show`), and where `ai_plan_exclude_ids` is set, O15-CA1 checks its ids dropped and a planted id kept (its key-absent item runs only where the key is absent). RD25 adds an `--after-only` after the same-day steps, after H0/H0b and after the switch-on, each PASSED, and a `--redeploy` after RD19's switch-offs with O15's ids kept. |
| **RVC-6, RVS-7** (minor, major): switches left on through a rollback | **RD31.** rb109 reads, after the put-back, Part QF's switches and Parts E, V and U's. A QF switch left on gets 5.18.108's own off pair (its `set_config` manages both), `connection_quote_full_enabled` first, in true words — never "cannot turn it off". An E, V or U switch left on gets a capitals line and RD8's repair (5.18.109's `set_config` from the pin, value 0), each command alone. `pb_para`'s rule is per key: QF's keys run on either tree; E, V and U on the pin's tool, else the repair. RD25 adds a by-hand put-back with QF and E left on. |
| **RVC-7** (minor) | Taken already: RD22 names the owner's confirmation (O-IDS). |
| **RVC-8, RVS-10** (minor): keying the wording step | **RD32.** `--after-only` re-reads the three texts with FW-G1(a)'s class reader (LK-AO holds keyed hashes, not classes) and prints, per class: `fw-wording.sh` for the interim sentence, O-9's, absent, FW plain or a recorded UCC form; "done" for FW's sentence with an amount, where its round-tripped amount equals the Regulatory Fee product's price as read (compared, never printed), else "the price was not compared", with "run it again if the fee's price changes in uCRM"; for a mixed or other set, no command — capitals, send the log (`fw-wording.sh` refuses it). |
| **RVC-9** (minor): §K is stale | §K is amended: no switch may be on at stage A (RD8); the order is O-4's (RD22). |
| **RVC-10, RVS-8** (minor, major): win-back at stage A | **RD33.** RD13's claims half covers at most 45 days (`cron_maintenance` purges older rows); "table absent" and "ledger off" are their own words, never 0; a positive control plants a WB row and a winback row on a throwaway copy and counts each. The counts are written to the state file and re-read by `--after-only`. The note says what is true: 5.18.108's win-back (status 3, else 5) stops for good at the copy, and Part V sends to services ended 7–10 days earlier. Wherever H0c is printed, it states that Part X's list is the only hold for a tagged former customer, asks the owner to check in uCRM that no client carries the tag (or list their numbers) and to re-run the readings (N-V1–N-V3) first. The owner's readings of 20 Dec read 0 claims ever, so RD13's "sending" branch is not expected. |
| **RVC-11** (minor): ME-CA2 | ME-CA2 gains `customer_reminders` (it loads `lib/WinBack.php`), FAIL-only, a note while its daily 09:00–17:00 run has not come. |
| **RVC-12** (minor): O15 and the kit plans | **RD34.** Where `ai_plan_exclude_ids` reads set, `--after-only` matches its ids against the plans Part Q's catalogue gives a kit (SA's kit match, through the installed `split()`): a match is a FAIL naming the id, with the remedy (`set_config` clearing the key). |
| **RVC-13** (minor) | Taken in RD33 (H0c's printed conditions). |
| **RVC-14** (minor): RD4's wording | HELD is `wip/derive-5.18.108/partA.py`'s list; `QC_MIG_GLOB` is revived in 5.18.107's form; the carried statements that relied on a held file are re-pointed (LK-ON's and QF-CA5's "the tool is 994d660's bytes", now that `tools/sales_followup.php` changes — **corrected 20 Dec, measured from Git:** the claim was already stale at 5.18.107 and 5.18.108, whose blob of the tool is one (`79824ee…` at 771a3c1 and 3767406) and not 994d660's (`e4d0400…`); d8aa5ce changes it again (`f6ae158…`). The checks never compared those bytes — the words did — so no 5.18.108 verdict rested on them; the derivation's partNS rewords both comments); QC-RB1's note says 093 is reached by 3767406's runner glob, and applied by it if absent at a rollback. |
| **RVC-15** (minor): FW-CA1's tax line | FW-CA1 renders each printer through the installed code on a copy, in memory — `ConnectionQuote`'s tail, `QuotationService`, `webhook.php`'s summary, `PluginQuotePdf` — and requires the new sentence and neither "URA" nor "UCC" in each. |
| **RVC-16** (minor) | Where RD13 reads win-back sending, H0c is printed in the deploy run's summary right after a PASSED deploy, its own command, without waiting for `--after-only`. |
| **RVS-1** (major): a failed 093 must not send the owner to a rollback | **RD35.** No 093 case (absent after the wait, unreadable, not whole, PARTIAL, a WARNING) says "no AI reply": nothing reads 093. A failure of 093's checks alone gives the verdict **"PASSED — 093 NOT WHOLE"**, whose closing line says *DO NOT ROLL BACK FOR THIS — nothing reads 093; a rollback cannot repair it and would block every redeploy; send the log*. The owner's steps are printed. An engineer's repair (`scripts/repair-093.sh`: a backup, then 093's own statements again as the book's owner, read back whole) is designed, reviewed and rehearsed before the hand-over, and MG-G1's refusal names it. RD25 adds: a PARTIAL 093 after the copy → its summary → the repair → `--after-only` PASSED. |
| **RVS-3** (major): `set_config` prints every setting after a save | **RD36.** One helper, as `owner_cmds`, builds every printed `set_config`: `-u $DB_OWNER`, `DN_DATA_DIR`, the filter `sed '/^  AI SETTINGS$/,$d'`, then LOGW. A keepcheck rule refuses any display variable naming `tools/set_config.php` without the filter. RD15's accepted controls run on an empty throwaway data folder, judged by their `key = value` line, never printed. |
| **RVS-4** (major): the Knowledge Base commands | **RD37.** The dry run and the write are two display variables, each alone, built as `owner_cmds`: `docker exec -u $DB_OWNER … tools/seed_knowledge.php --refresh-seeded --only=… [--dry-run]` with LOGW, printed only where `DB_OWNER` is known, never in the tool's header form; the text says the dry run opens the live store. The derivation asserts the tool's `getDataDir` resolves to the plugin's data folder. TOTAL_TO_GET_CONNECTED uses the same form. |
| **RVS-5** (major): O15's ids | **RD38.** The two confirmed ids are a derivation parameter (`10,12`), refused unless two distinct positive integers that are neither 2 nor 3; the complete command is a display variable. `--after-only` names each excluded id and whether it is one of the two confirmed, and points to the AI check's plan list. No placeholder is ever printed. |
| **RVS-6** (major): a retired restore printed | **RD39.** rb109's after-put-back reading uses RD19's classes; `pb_para` and the summary's rollback block print no QD25 restore. keepcheck and partZ refuse `qf-wording-restore`, `QF_RESTORE_CMD`, "QD25" and "INTERIM SENTENCE AFTER THE ROLLBACK" in printed text; RD25's V1 case and every rollback assert that no restore line is printed. |
| **RVS-9** (minor): the attestation's wording | **RD40.** The question asks one fact: *Type NOTAGGED if no client in uCRM carries the "No Auto Reply" tag.* If some do, the owner types LISTED, and only after every such client's WhatsApp numbers are on "Numbers the assistant never answers". Anything else is NO-GO. Type-ahead is drained before the question; the answer is logged ("attested NOTAGGED at <UTC>" or "declined"); every `--check`, with or without `--redeploy`, only says the question will be asked. |
| **RVS-11** (minor): amounts in the tools' logs | `fw-wording.sh` is printed without LOGW, as its header gives it, alone. Beside it and the AI check the text says their logs carry the fee's amount (a price from uCRM, accepted at O-9 and O-10), never a name or a number. |
| **RVS-12** (minor): the switch-on's preconditions | `--after-only` re-reads FW-G1 (b)–(d) and prints their state beside the switch-on; the on pair is printed only where Support Charges reads kept off the forms, and the AI check's QF-CK3 is named as the gate for the standard records. |
| **RVS-13** (minor): H0 and H0b's test numbers | H0 and H0b's checks carry QD33's rule: a staff member's own phone, held only by a staff-only test client (its test service ended and deleted before uCRM's recurring-invoice run), never a customer's number. |
| **RVS-15** (minor): plain words and refused texts | RD20's win-back line reads: *after a rollback, the old win-back sends again to customers whose service uCRM shows suspended, whatever the switch says; Part X's list still holds.* keepcheck and partZ also refuse "§QF.16", "N-QF13 FIRST" and "surcharge and plans" in printed text. |

**What this adds to the work:** a repair script for 093 with its own review and rehearsal (RD35), and the rehearsal
cases named above.

**The repair's rehearsal, result (20 Dec): `scripts/harness/repair-093/run.sh`, run as root, alone.** S1–S10 run on
books made by the release tree's own runner, then planted, with weakened copies after them.

*The first run, 14:03 UTC, is not a result.* (The commit `8d49e80` says 14:07; the run began at 14:03.) It had two
causes, neither in the repair:
- S1 and S2's repairs refused "a deploy script is running". The repair's own guard, `pgrep -f
  'deploy-5\.18\.[0-9]+\.sh'`, matched the shells of the drafting agents running then, whose command lines name
  `deploy-5.18.108.sh`. The guard was right. The harness runs alone: no agent, no suite pass and no rehearsal beside it.
- S3's setup could not drop 093's column. SQLite re-checks every view on `DROP COLUMN`, and the book carries migration
  027's `v_lte_pending_jobs`, which orders by `j.run_after`, a column `job_queue` never had. 093's own `ADD COLUMN`
  passes beside that view: S1 reads WHOLE. The plant now saves the views, drops them, drops the column and makes each
  view again from its saved text, in one transaction, read back byte for byte (`8d49e80`).

*The second run, 15:20 UTC, alone, read 74 passed, 3 failed, 6 of 7 copies caught.* All three faults were in the
harness:
- **S2** expected four PHP runs, all as uid 1000. The repair makes three that open the book (status, backup and repair),
  all as the book's owner. It also makes two `php -r` reads of `ucrm.json` and `manifest.json` as root, which open no
  book. RD35 asks for 093's statements as the book's owner, and the three are. The assertion now reads `3/0/0`: the
  book's runs as its owner, none as root, and no root PHP but the two JSON reads. W2 (the book's runs as root) trips
  both of the last two.
- **S8** compared one reading of the book across five rebuilds. A rebuild re-stamps the runner's ledger, so S8 failed
  whenever two builds fell in different seconds. Each refusal is now judged against its own book, and the no-backup
  check with it.
- **W1** (the PHP's gate and its read-back removed) could not be caught. The wrapper refuses an UNREPAIRABLE book after
  its status, before the PHP's repair runs. W1 now removes both layers and is caught. Two new controls show that each
  layer holds alone.

*The third and fourth runs, alone, ending 15:24:05 and 15:24:45 UTC, read **79 passed, 0 failed, 7 of 7 copies
caught***, with nothing left in `/tmp`. The repair itself was not changed. Its review is still owed before the hand-over
(RD35).

#### R.6.6 The derivation review (20 Dec; its fixes 21 Dec): 19 findings, none refuted

Four read-only lenses ran on the interim build (`d0392d21…c267`, 18,329 lines) and on the repair tool, and every finding
went to a refuter (`wf_f52d0c97-9bb`; the record is `wip/derive-5.18.109/review-1.json`). The lenses were correctness
(C1–C2), safety along the owner's path (S1–S7), execution (X1–X3) and the repair tool for 093 (R1–R7), reviewed here for
the first time. Six findings are important — S1, S2, R1, R2, R3 and R4 — and thirteen minor. Where a refuter corrected
a fix, the corrected fix was taken. The repair tool was fixed in `2a59ae0`; the derivation by 63 asserted edits to
partMG, partH, partEVU, partR, partFW and partZ (keepcheck109 unchanged).

**Amendments to this design.** They win over the rows of §R.6.3 and §R.6.5 where they differ.

| Amends | Now reads |
|---|---|
| RD35's closing line (C1, R7; the fix check's N1, N2) | The head stays *DO NOT ROLL BACK FOR THIS — nothing reads 093* and the line still ends *send the log*, but its reason is keyed. Where the run established a recorded 093 that is not whole (MG-CA1 read it not whole, or MG-CA2 judged a PARTIAL line a FAIL): *a rollback cannot repair it and would block every redeploy until its repair*, and 093's lead is the not-whole one, whatever failed first. Where MG-CA1's wait ended on a ledger that did not answer, so that 093 may only be not yet applied: *whether a boot has applied 093 is not established — not yet applied, the runner applies it at the next boot under either release; applied and not whole, a rollback cannot repair it and every redeploy refuses until its repair; --after-only reads it again*, and the lead says the same. Where 093 is in the ledger but could not be read: *whether it is whole is not established — if it is not, a rollback cannot repair it and every redeploy refuses until its repair; --after-only reads it again*. Where 093 was only not yet applied (MG-CA1's wait ended with the ledger read and 093 absent, or R7's case alone): *the runner applies it at the next boot under either release; --after-only reads it again*. The same keyed line closes PASSED — 093 NOT WHOLE, NOT YET's 093 line and FAILED's 093 branch. |
| RD35, how the repair is named (R1, S7) | MG-G1's refusal, MG-CA1's not-whole FAIL and MG-CA2's PARTIAL FAIL name `scripts/repair-093.sh` only for the one shape it repairs: 093 recorded once with the reviewed checksum as the ledger's last row, no row after it, nothing of it in another shape, and something missing — the tool's REPAIRABLE, which the deploy reads as `mg093_fix` (mg093 now reads `objsql=part` where every present object is as 093 makes it and some are absent). In any other shape they say that no tool of this release repairs the book, and ask for the log file. Where MG-CA1 did not read 093 on a copy, MG-CA2's PARTIAL FAIL says it is not established whether the repair applies. MG-G1's 093 reading that did not answer is a NO-GO of its own — not established, nothing changed, send the log file — and asserts nothing about the ledger (the fix check's N6). |
| RD5 and RD25, the PARTIAL rule (S1, R2; the fix check's N2–N4) | MG-CA2 judges a PARTIAL line for 093 only where MG-CA1 did not read 093 whole in the same run, and then by what was read. It is a FAIL that establishes a recorded 093 not whole where MG-CA1 read 093 not whole, or where the line can only be this run's boot's — a first deploy's own run: MG-G1 read 093 absent at stage A, and the repair refuses while a deploy runs. Where MG-G1 read 093 whole at stage A (a redeploy, or its `--after-only`), the line was written before then and is history. In `--after-only` otherwise, MG-CA1 not having read 093, whether it is still not whole is not established — a repair may have run since — a failure of 093's that establishes nothing. Under MG-CA1's whole reading the line is history — the runner never rewrites it and the repair writes no log — so it is a note: it names another boot that ran 093 whole at the same time where an OK line stands beside the PARTIAL one (the runner takes no lock), a repair by hand only where none does, and never a repair in a first deploy's own run, where how 093 was put whole is not established. The deploy run records a PARTIAL line read instead of an OK line (`MG_CA2_SEEN=partial`), and the "no OK line" notes — the deploy's, the redeploy's and `--after-only`'s — say that a PARTIAL line explains the missing OK line. This keeps RD25's chain reachable: a PARTIAL 093 after the copy, its summary, the repair, then `--after-only` PASSED, before or after halving drops the line. |
| RVS-11 (S2) | The sentence about the fee's amount describes `fw-wording.sh`'s log alone. The AI check's log is described as it is: the AI check's log holds every plan and product the assistant sees, by name with its price, and recent customer messages with their replies (phone numbers, e-mails and kit numbers masked); the text says to read it on the server and send it only as its own header says. |
| RD19, the rollback's readings (S5, S6) | The read-only reading of NS-G1 and EVU-G1 after a rollback is the deploy's `--check` with `--redeploy`: it changes nothing, stops before the backup and asks nothing. Where none of the five switches reads on but one or more could not be read, the rollback says that the reading will not change on its own, that ROLLBACK is typed once each printed command has run and printed its line, and to send the log first where p or d could not be read — as none of the four places was where LK-RB0 is not whole or a switch rule's controls did not hold (the fix check's N5). |

**Corrected in the derivation, with no design change:** the header no longer says NS-G1's refusal prints the off pair;
it describes the pair and prints none, as partNS decided (S4). FW-CA1 stays a deploy-run check: the header marks it as a
note in `--after-only`, as VN-CA4 is marked, and the stage R heading follows the mode (C2). An unread live reading
never agrees in EVU-CA1's `--after-only` check (X1). The scope is no longer claimed from the copies, which never carry
it; LK-CA1 judges it (X3). MG093_SAY reads `unread`, not `wait`, where the ledger did not answer (X2).

**The fix check of review 1** (21 Dec) read the fixed derivation (`cf6d4e2`; parts A–H `e078fd2d…`) finding by
finding: twelve fixed, S1 and S6 partly — after halving, S1's "no OK line" note still had no PARTIAL line to name;
S6's sentence missed p and d where LK-RB0 read nothing — and six new minor findings, N1–N6, each with its scenario.
Their fixes amend the rows above: N1 and N2 RD35's closing line, N6 how the repair is named, N2–N4 the PARTIAL rule,
N5 RD19. They are edits to partMG, partH, partR and partZ; keepcheck109 is unchanged.

**The repair tool** (`2a59ae0`; R1 on its side, R3, S3, R4, R5, R6):
- Its WHOLE was not the deploy's. A 093 the runner recorded from other bytes during the copy (root docs/76 §T.6) read
  REPAIRABLE, had its missing row written and printed WHOLE, while MG-CA1 and MG-G1 still read it not whole and named
  the repair again. Now standing() reads 093 as mg093 does: 093 once in the ledger, its checksum the installed file's
  md5, the ledger's last row, no row after it, and lead_ask_at's full table_info entry against a reference built from
  the installed 017 and 093. Any other ledger is UNREPAIRABLE, because the tool never changes the ledger.
- Checked in memory on books made by the pin's own runner, against a copy of mg093's reader: the two agree in all 14
  planted states. The old tool read four ledger states REPAIRABLE and a column of another type WHOLE.
- The next step is named by the installed version: under 5.18.109 the deploy's `--after-only`; under 5.18.108 (a
  rollback left 093's file on disk) the 5.18.109 deploy's `--check` with `--redeploy`, then `--redeploy`, each its own
  command, since `--after-only` refuses while 5.18.108 is live.
- Every refusal made after the log exists names the log. A backup copy that fails its check, or one a failed VACUUM
  INTO left, is removed and the refusal says so. BEGIN IMMEDIATE sits inside the try, so a lock not taken changes
  nothing; a failed step 3 says nothing was committed and that the backup stays in the data folder.
- The running-deploy check runs again right before the backup and right before the repair, and the backup refuses
  unless the data folder has twice the book's size plus 64 MiB free.
- The harness gains S11 — a statement that fails inside the transaction, everything rolled back — and W9, the repair
  with its transaction removed, which S11 must catch; S12–S18 cover the ledger states, other shapes, NOT_RUN under
  5.18.108, the data-folder gates, the argument errors, the free-space refusal and a deploy started while the question
  waits. The copies are W1–W6, W8 and W9: no W7 was ever written. The second round below extends the harness; the
  first-round version was never run on its own.

**The repair tool, second round** (the fix check of `2a59ae0`, 27 Dec: R1, R3, S3, R5 and R6 fixed, R4 partly, two new
minor defects, N1 and N2):
- **N1: NOT_RUN was judged too early.** standing() answered NOT_RUN for any book whose ledger lacked 093, before it
  looked for another shape. So a book with 093 unrecorded and lead_ask_at as INTEGER, or idx_wph_due on (due_at), read
  NOT_RUN, exited 0, said "it should then read WHOLE" and printed a next step. But the runner records an unrecorded 093
  over such a shape at its next boot and never makes it whole. Now another shape is judged first, recorded or not:
  UNREPAIRABLE, exit 1, no next step. NOT_RUN is now only a ledger without 093 and nothing of 093 in another shape.
  Checked in memory on books made by the pin's runner: the runner's own next boot turns that book WHOLE, and leaves the
  INTEGER column's book UNREPAIRABLE. REPAIRABLE and WHOLE are unchanged, so the equality with the deploy's mg093_fix
  stands. NOT_RUN is still wider than MG-G1's `absent`, which needs nothing of 093 at all; the NOT_RUN text covers the
  gap by its order: open a plugin page, run --status until it reads WHOLE, then take the next step.
- **N2: two runs at once.** Whether 093's self-check row is there is now read inside the transaction, once BEGIN
  IMMEDIATE holds the write lock. If another run's PHP, left running by a dropped session, commits while this one waits,
  the row is seen and skipped, and the repair reads WHOLE. Before, the INSERT failed and the wrapper said "NOT repaired"
  over a book that was whole. A second repair is also refused while one runs. The wrapper takes an exclusive `flock` on
  `repair-093.lock` in the log folder before it makes its own log, and holds it until it ends; any ending releases it.
  The file stays, empty, mode 600. --status takes no lock. The lock cannot cover a PHP whose wrapper has died; the read
  under the write lock covers that case.
- **R4: the paths never exercised.** The harness gains S19–S28. Each path is reached through a real state where one
  exists:
  - a second connection to the book as its owner: it completes 093 and commits while the repair waits (S20), holds the
    write lock past 15 seconds (S25), or keeps the -wal and -shm while the data folder is read-only to its owner (S23);
  - a first wrapper waiting at its question (S21);
  - files named as the backup's copy of each second (S22), and the same names with -journal for the LEFT path (S23);
  - a row against its table's CHECK, whose copy then fails integrity_check (S24);
  - wa_conversations missing, and a self-check row of 5 of 5 (S26);
  - a log folder, a log file and a lock file that cannot be made (S27).
- **No test hook was added to the tool.** One path has no plant: "committed, but the read-back does not read WHOLE". The
  read-back reads what the transaction read WHOLE just before COMMIT. S28 reaches it with two copies of the PHP whose
  read-back after COMMIT reads REPAIRABLE or stops; the wrapper is HEAD's.
- **Not planted, and why.** "The copy could not be read back": no state makes a file VACUUM INTO has just written
  unreadable to the same process a moment later. A folder turning read-only between VACUUM INTO and the removal: S23
  plants the files to be removed instead. disk_free_space() failing on a folder that exists. flock missing on the host
  (util-linux, as setpriv is).
- **Weakened copies W10–W14**, each caught by the scenario built for it: the row read before the lock (S20), NOT_RUN
  judged before another shape (S19), a copy that reads not ok left in place (S24), the lock taken out (S21), the LEFT
  line dropped (S23).
- **Checked without writing:** php -l and bash -n of the three files and of every copy; every copy's anchor exactly
  once; partMG's mirrored strings once each; standing() and repair() on in-memory books made by the pin's runner (N1's
  states, N2 in sequence, a write lock held 15 s, S11, and S24's and S26's plants); each block's declared count against
  its assertions (28 blocks, 232 assertions).
- **Expected when the harness runs alone:** 275 passed, 0 failed, weakened copies caught 13 of 13 (was 174 and 8 of 8).
- **Run alone, 27 Dec, twice (15:04:49–15:06:00 and 15:06:04–15:07:17 UTC), at `5ef1c8e`: 275 passed, 0 failed,
  weakened copies caught 13 of 13**, nothing left in /tmp — the first run read exactly the expected totals.

**The derivation after the second round** (`5ef1c8e`): derived twice, **byte-identical** (14:40–14:57 UTC, 27 Dec):
18,404 lines, sha256 `ca28f68ff05b12a3f0e3d643701dd1be3bd466c3cab032cd58bc5c86a7e26221`, 362 edits; partZ's 34 rules
with 136 weakened copies and keepcheck109's 10 rules with 201 copies, each as designed. Still an interim build: PERSONA
awaits the rehearsal's measurement.

**PERSONA measured, and the script committed** (28 Dec). The rehearsal's development trial ran part 2 on the interim
build: six steps, **518 passed, 0 failed** of their own (4,069 and 3 with the chain's; the 3 are the chain's own, as in
5.18.108's record). The measuring run then started from P2.6's snapshot (MAP-rehearse §4, by hand, `RH109_MODE=dev`,
`REHEARSE_MEASURE109` the interim build). The first run, at 09:51 UTC, measured RD16's value, but four of the harness's
own checks failed (109-infra e, i and j, 109-pre1). Each failure was an expected value written wrong in the harness; none
was a fault of the script or the sandbox. The harness was fixed (round 6, `06c9eee`) and the run made again at 09:55 UTC:
**4,136 passed, 3 failed — all 3 before 5.18.109's own sections, 0 since — MEASURE ONLY.** `persona109.py` recorded its
line in partT (dry run first). Both signatures read `cases=12 same=12 differs=- control=same base-ignores=no`, measured on
`d8aa5ce9e64b6d1de3d2ee340587b5efd8b61c38` on PHP 8.3.6. The rehearsal's container has no PHP 8.1; production runs
8.1.34, and the record run compares the measurement with the committed script's. The script was then derived twice
**without `DERIVE_ALLOW_EXPECTED`** (09:57–10:14 UTC). The two runs are **byte-identical**, and their bytes are the interim
build's: sha256 `ca28f68ff05b12a3f0e3d643701dd1be3bd466c3cab032cd58bc5c86a7e26221`, 18,404 lines, 362 edits.
The interim build already carried RD16's expected value, and the measured value is that value. keepcheck109's 201 weakened
copies, its 32 pass controls and the folder check's 3 copies hold, and so does `bash -n`. It is committed as
`scripts/deploy-5.18.109.sh`.

**The rehearsal's first finding, a real defect, fixed in the derivation** (28 Dec, round 3). Step 109.0 on the
committed script (10:17–10:20 UTC) failed its first `--check` (109-pre11): it stopped with NO-GO at QF-G1, "a copy of
the book could not be made — the settings files could not be copied ()". The cause is measured. `qf_php` ran
`QF_PHP` as one command-line argument (`php -r "$QF_PHP"`). With 5.18.109's modes (partMG's, partEVU's and partFW's),
that program is **139,711 bytes**, while 5.18.108's was 88,589. The kernel refuses any single argument or environment
string of 131,072 bytes or more (its NUL counted; MAX_ARG_STRLEN). So `execve` failed with "Argument list too long",
and every reading of a copy produced no output. On the server, the deploy's stage A would have stopped the same way.
The script changed nothing; QF-G1 fails closed. Fixed by partFW's C19:
`qf_php` now feeds the program on standard input (`printf '<?php\n%s\n' "$QF_PHP" | docker exec -i … php … -- "$@"`),
which PHP runs with the same `$argv` as `-r` gives (measured: `["Standard input code", MODE, ARG…]`). The full program
runs that way. partZ's new **Z35** refuses any `NAME="$(cat <<'TAG'` program of that size expanded as an argument, and
any such assignment of a form its measure does not read. Its three weakened copies, each refused by Z35 alone, are
5.18.108's `qf_php` back, a second `php -r "$QF_PHP"` site, and `QO_PHP` grown past the limit. keepcheck109's K6 now
requires the standard-input form. `QO_PHP` is the largest program still passed as an argument: 119,368 bytes, 11,704
under the limit, and Z35 refuses it once it grows past. Derived twice, **byte-identical** (10:37–10:54 UTC): sha256
`464dad5d6f1bb590a6683b5a2ac3fdb1c80aaeefd27b41ee6225ab3bf1943930`, 18,407 lines, 363 edits. The diff from `ca28f68f…` is
that one line and its three-line comment. The measuring run's PERSONA is unchanged; it reads the script's own
`persona_state`, which this does not touch. The derivation's rules had no measure of argument size, so the earlier
derivation passed them; the rehearsal's first `--check` is what found the defect.

**The rehearsal's second finding, also real, fixed in the derivation** (28 Dec, round 4). With `QF_PHP` running, the same
`--check` stopped at QF-G3 with NO-GO: `hk7:1-unclassified(workers/AiReplyWorker.php:existingCustomerTurn)`. QF-G3's send-site
inventory classes every Evolution send site in the pin's tree by HK07's table. The script's comment says that table is "read
off Git by the derivation, byte for byte", but it still held 3767406's. The derivation's own map had recorded the
consequence ("QF-G3's send-site table … is no longer held", MAP.md partA), and no part re-read it. The pin's
`tests/test_wa_send_budget.php` adds Part E's fixed reply, `existingCustomerTurn => 'a reply'`. So on the server the deploy's
stage A would have stopped there too, having changed nothing. Fixed by partEVU's **C11**. HK07's scan, table and count
control are read off Git at the base and at the pin with 5.18.104's own regexes. The table's change is asserted to be
exactly Part E's one entry. The pin's table replaces 3767406's in `QF_PHP` byte for byte. `wsb_send_sites()`,
`QF_HK7_MIN` (15) and the handle control are asserted to be the pin's. The other values QF-G3 copies still hold at the pin:
`QF_HOOKS`'s ten needle counts, and NOTIFY_KINDS (`lib/WaSendBudget.php` is not in the delta).
A sweep of every hash the script carries (each 12 to 64 hex characters) against every delta file's sha256, md5 and blob
at both commits found every 3767406 hash in its baseline lists and every pin hash among 5.18.109's own. Of the carried
blocks the derivation copies off Git, only HK07's table was stale.

**One harness gap, not the script's** (round 7). The step's other `--check` then stopped at A14: the sandbox's last
quarantine `--check` (19:04:40Z on its clock) came before 5.18.108's last copy (19:10:42Z). Production holds the owner's
quarantine `--check` with 5.18.108 serving, after its deploy (root docs/07, `f28c1ce`: PASSED, 9 ok, 0 failed). So 109-pre0e
now runs that check (`08926a5`); the script's A14 is unchanged. The fixes were first tried by hand on a throwaway local
commit of the patched script, never pushed: **step 109.0, 83 passed, 0 failed** (4,152 and 3 with the chain's). The
derivation then reproduced that copy byte for byte: derived twice, **byte-identical** (11:16–11:33 UTC), sha256
`1dc0e4e66f395ef512100a56bd040fe48fff64ab36fc48c091c1031e36e0a7c6`, 18,409 lines, 364 edits, equal to the tried copy.

**The derivation on cut 2** (28 Dec, `d2468fe`). The parts were written for cut 1; on `d351a5b` they refused, one after
another, until each claim F-AC1 had made false that a part asserted was rewritten and asserted from Git again. The
summary's own lines (what changed, what did not, the screens) no part asserted, so they still described cut 1 until
the review of cut 2 found them (RUNTIME-B-1, TEXT-TRUTH-01, -02, -04); partH now names F-AC1 in them and reads each of
those claims off Git. The header's release paragraph names, read the same way, the older auto-reply's hand-over
(the accounts alert only, with no field-engineer job since M7, the owner's answer of 28 Dec) and the tools API's `balance_state` (TEXT-TRUTH-09, CRIT-3). What the
parts rewrote:
- **Counts and lists** (partA, partT, partH, partR, partB): 105 files, 19 added — three lib classes (`BalanceSign` the
  new one), migration 093 and 15 tests — 86 changed, 483 kept. `tests/test_balance_sign.php` is the one added test outside
  `tests/quote_followup/` and the fixtures; at 3767406 only `tests/run.sh`'s own glob (`test_*.php`) reaches it, and the
  reach notes say so. `includes/api/api_whatsapp.php` moved from the held files to the ones 5.18.109 changes; R6's greps
  of it read the same at both commits.
- **partB's grep sweep** reads the script's two-line counting form (a count on one line, its test on the next), and
  T4 names three tab pages (`wa_inbox`, `training`, `collect_payment`).
- **partSA** judged `lib/DishNetTools.php` by "removes nothing"; F-AC1 rewrites `getAccount`, so it now asserts that
  `mapServicePlan` and `getProducts` are the same, method body for method body, at both commits.
- **RD18 (partL, partH, partZ):** `lib/WaAutoReplyService.php` is one of LM's 21 files and is now in the delta. F-AC1
  changes its balance answer, outside its masked block: the block stands once at 3767406 and at the pin and its old
  block nowhere, asserted per entry. The other 20 are kept by sha256. Z34's claim about the masked lines judges this
  one file by that block check, not by the whole file.
- **The Inbox note (partT)** said "$EXPECTED_VERSION changes no Inbox file". F-AC1 changes one, `tabs/engage/wa_inbox.php`,
  and only the chat header's balance: its four old lines and nine new ones are asserted line by line. The note now says
  so, and that neither how the Inbox routes a reply nor how it refuses one changes (`lib/InboxReplyRoute.php` is kept).
  The old wording is on partT's gone list.
  **Corrected after the review of cut 2** (RUNTIME-A-2, TEXT-TRUTH-05, DERIVATION-1): "one Inbox file" was false.
  partT found the Inbox's files by "inbox" in the path, which missed two. F-AC1 changes three: the Inbox tab's header,
  the staff support app (`pwa/support.html`, headed "Staff WhatsApp Inbox": its CRM bar and customer-360 sheet) and the
  Inbox API that feeds both (`includes/api/api_whatsapp.php`: `wa_crm_client_info` and `wa_customer_360` now carry
  `balance_state`). Moving the API out of the held files had also dropped what HELD guaranteed for it. partT now finds
  the Inbox's files by what they do (tests aside, the ones that answer or call those two lookups), and finds the same
  three at 3767406 and at the pin. It asserts each one's change line by line. The API's diff removes no line and adds
  only the `BalanceSign` require, the `$_balLive` and `balance_state` lines (each lookup's inside its own handler) and
  their comments; its four sends and their refusals stand as at 3767406. The tab calls `wa_crm_client_info`, and the
  support app calls both. The support app's four old lines and 24 new ones are its balance alone. The note now names
  the three files, and "one Inbox file" is on the gone list too.
- **PERSONA's and R16's comments (partT)** listed the brain's 5.18.109 changes without F-AC1's ACCOUNT block (the
  review of cut 2: RUNTIME-A-1, TEXT-TRUTH-06). Both now name it and say that A10 and R16 do not check it. partT
  asserts why. At the pin, `BalanceSign` and F-AC1 appear in the brain only inside the ACCOUNT block, which is built
  only from a non-empty account entry of the context, and the brain never fills that entry itself. PERSONA_PHP, in
  5.18.108's script and in the result, sets no account entry: its account conversation sets the channel alone. The
  conclusion was true before; the comments now say it. They change no prompt, so PERSONA's signatures are as before;
  they are still to be measured on cut 2 (below).
- **The title and the release paragraph (partH)** name F-AC1. "South Sudan unchanged" was false: it now says South
  Sudan's code changes only by F-AC1, which is not tenant-gated, and that South Sudan takes 5.18.109 only after N-AC18 has
  read its sign there.
- **The rollback statement (partR, `RB_BACK`)** now says what a rollback brings back: F-AC1's eight readers backwards
  again, both ways round. A customer who owes is shown as in credit or clear, and a customer in credit as owing: on
  the staff screens (the collect-payment screen among them), in the assistant's account answers where
  `shopbot_ai_url` is unset, and in the tools API's `account` answer, whose `owes` and `in_credit` flags swap back and whose `balance_state` goes. Where the older
  WhatsApp auto-reply answers, a customer who owes is told they have a credit, and a customer in credit is asked to pay
  and to send 2 to confirm. A balance uCRM could not give is shown as clear, and the older auto-reply tells the
  customer so, with no hand-over to the accounts team.
  - **Asserted reader by reader, in code.** `FAC1` lists §AC.16's eight rows in order, and "eight" is its length.
    Each reader's backwards form stands once in 3767406's code and nowhere in the pin's file. What the pin reads
    instead stands once in the pin's code and nowhere in 3767406's: `BalanceSign::` in the PHP readers, and in the
    four screens `balance_state` or `bal_state`, decided on the server by `BalanceSign`. Per file, the pin's code
    names `BalanceSign::`, `balance_state` and `bal_state` an exact number of times. The tools API's `account` route
    reads `getAccount` at both commits. "Code" is the file with its comments taken out; the control is that each
    file's comments name `BalanceSign` too.
  - **And what the claims rest on.** The pin's `lib/BalanceSign.php` owes a negative balance, credits a positive one
    and leaves an unread one unknown, so the pin reads the right way round. 3767406's balance answer calls only the
    client lookup, the services read, the conversation link and the reply: none hands the chat to the accounts team.
  - **Why it changed** (review of cut 2: DERIVATION-2, TEXT-TRUTH-03, CRIT-3). The first form matched the word
    `BalanceSign` anywhere in a file, so it passed on comments alone: the Inbox header and the support app name it
    only in comments. And the statement named one direction only: it left out the customer in credit asked to pay,
    and the tools API's flags.
  - The rehearsal registers `RB_BACK`'s whole value (`rb9.rbback`, `scripts/harness/deploy-5.18.109/rehearse.sh`), so
    that registration changes with it.
- **Two slips caught by reading the result, not by a rule:** a reach note printed `{mig_num}` and `{b7}` as text (a
  missing f-prefix), and five texts still said "two classes". Both fixed; the result carries neither.

The interim result (`DERIVE_ALLOW_EXPECTED=1`): 18,448 lines, sha256 `0177b4fd1ea24ff580e6feee5c694012a951919836d19ab0a84fc96519373c94`.
That was cut 2's; round 4 below supersedes its figures.

**Round 4: the review of cut 2, on cut 3** (28 Dec, `05512f1`). A review workflow read cut 2 through six lenses (stage
A, the paths after the copy, the script's text, the derivation, F-AC1's code, the records), each finding checked by an
adversarial verifier, then a completeness critic. **No check of the deploy stops or misjudges on cut 2**: every list,
count, grep, masked block and probe was recomputed from the pin's bytes. What it confirmed was in the texts and one
real risk, all fixed in the derivation, drafted by a second workflow (six groups, each checked, one critic):
- **The summary still described cut 1** (RUNTIME-B-1, TEXT-TRUTH-01, -02, -04): no F-AC1, "every other screen as under
  5.18.108", South Sudan unchanged. It now names F-AC1, its screens, both tenants and N-AC18; partH reads each claim off
  Git.
- **The rollback statement named half of what comes back** (TEXT-TRUTH-03, CRIT-3); now both directions, and the tools
  API's flags.
- **The copy window, closed** (CRIT-1): see the paragraph below.
- **The external brain** (the critic): where `shopbot_ai_url` is set, the brain is sent the balance figure and no
  `balance_state` (`ShopBotPayload` is the same at both commits), so the texts say the assistant's account answers
  change where it is unset.
- **The older auto-reply's switches** are read at stage A, yes or no, beside F-AC1 in the summary (CRIT-2).
- Derivation hygiene (DERIVATION-1..9) and the A3 Inbox note (three Inbox files, the API's diff asserted line by line).

The interim result on cut 3 (`DERIVE_ALLOW_EXPECTED=1`): 18,533 lines, sha256
`c9aa563ee386ca25b103d501979fe53c7af2ad517579c154494f4fcaaf1235c2`. Still to do, in order: the cut-3 check; tonight's
cashbook check; `measure109.sh` on cut 3; PERSONA measured on it; the derivation twice without
`DERIVE_ALLOW_EXPECTED`; the rehearsal's registry re-measured (`rb9.rbback`, `rb9.b4rbid`: done in round 5, below);
the rehearsal from 109.0.

**The copy window, closed rather than accepted (a review of cut 2, 28 Dec: CRIT-1, TEXT-TRUTH-07).** An earlier version
of this paragraph called the window a known limit, and not new. Cut 2 made it new. The deploy copies the pin over the
live tree with a streaming `tar` (`scripts/deploy-hybrid.sh:120-121` at `3767406`), which is not atomic: it writes file
by file, in the order the server checkout's folders list them, and that order has never been measured.
- **Four files cut 2 changes load `lib/BalanceSign.php` unconditionally at their top:** `includes/api/api_whatsapp.php`,
  `lib/CustomerDataTools.php`, `lib/ShadowCompare.php` and `lib/WaAutoReplyService.php`.
- **The first is on the API router's path.** `includes/api_handlers.php` requires it after its sign-in guard. The
  staff Inbox polls its actions every 3 to 4 seconds (`tabs/engage/wa_inbox.php`, `wa_conversations` and
  `wa_thread_messages`).
- **Others reach it too.** `wa_webhook.php` loads `lib/WaAutoReplyService.php` at its top level, and
  `tabs/sales/collect_payment.php` loads `lib/BalanceSign.php` at its top level, behind `class_exists`.
- **So a request in the seconds between such a file and `lib/BalanceSign.php` being written would fail** with a
  fatal, and V4 (any fatal fails) would then fail a correct deploy, with no text naming the window.
- **Neither cut 1 nor 5.18.108 put a new class there.** Of cut 1's two classes, only `lib/ExistingCustomer.php` was
  loaded at the top of a file, and that file is the other class, `lib/CustomerStanding.php`. 5.18.108's
  `lib/FeeProducts.php` was loaded at the top of `cron/followup_run.php`, `tools/followup_doctor.php` and
  `lib/ConnectionQuote.php` only, and its other two classes only inside a method.

**What round 4 changes (partA, partZ, partH).** Right before `deploy-hybrid.sh`, after the pin's checkout, `cw_place`
puts the three lib classes 5.18.109 adds in place alone: `BalanceSign`, `CustomerStanding` and `ExistingCustomer`, the
`lib/*.php` of `EXPECTED_ADDED`. It uses the same `tar` as `deploy-hybrid.sh` and gives them the destination's owner, as
`deploy-hybrid.sh` does. It reads each by its pinned sha256 (`PIN_SHA256S`) in the checkout before the `tar` and as
installed after it. A mismatch, or a `tar` that does not complete, stops the deploy before `deploy-hybrid.sh` runs, with
the checkout put back, and says what stays on disk. partA reads `deploy-hybrid.sh`'s source, destination, owner, `tar`
and `chown` off Git at the pin, and asserts that the four files above are the only ones of the delta that load a new
class at their top.
- **It is safe.** No file `3767406` tracks names one of them (QC-RB1, BR1), and none reads `lib/` by a glob, so
  until the copy they change nothing that runs. RB already counts them as files left on disk, and the next
  deploy's copy replaces them.
- **V4 stays strict.** Every fatal is still a FAIL. Its comment now names the window, why it is closed, and what
  it does not cover.
- **partZ's new Z36 holds it,** with four weakened copies: the call dropped, the call after the copy, the installed
  read dropped, and V4 lenient for the window.
- **The header's stage B names it.** R1 still reads every pin file by sha256 once the copy has ended.
- **Still open, not measured:** a changed file that calls a new method of another changed file not yet copied
  could still fail in the window. Closing the window for new files does not close that one. Nor is it measured
  whether placing the three files makes uCRM restart its container before the copy, as the copy itself does.

**The older auto-reply's switches, read (the same review: CRIT-2).** Nothing in the deploy read whether the older
WhatsApp auto-reply answers on this server, the path whose balance answer F-AC1 changes. Stage A now reads, as every
switch is read (`cfg_switch`: the files, then the store row), `wa_bot_enabled`, `wa_auto_reply_enabled` and
`wa_accounts_autoreply_enabled` as on or off, and `ai_tools_token` and `shopbot_ai_url` as set or unset. It prints a
class, never a value, as a note, never a refusal (partSA). The summary prints the reading beside what changed (partH).
The gates the texts state are asserted at the pin: `lib/WaMessageProcessor.php` answers only with one of the first two
on, and on the accounts line only with the third on too; `wa_webhook.php` and `cron_wa_sync.php` read the store row;
`workers/AiReplyWorker.php` uses the external brain where `shopbot_ai_url` is set; `ai_tools.php` answers only where
`ai_tools_token` is set. Its reader judges a switch as `cfg_switch` does (1, true, on or yes), where the code reads
`empty()`: the two differ only for an unusual string such as "false". An admin's test action in the Inbox API
(`wa_test_webhook`) calls the auto-reply directly, past the first gate.

**Round 5: BR1's words, and the copy window rehearsed** (28 Dec). Writing the rehearsal's cases for `cw_place` found one
untrue text (CW-R1). A deploy that `cw_place` stops after placing the classes leaves them on disk (as installed: all
three; a `tar` that did not complete: some). Its NO-GO says the next run's BR1 counts them. BR1 did, but in 5.18.108's
words, which named one cause only: *"left by an earlier 5.18.109 and its rollback"*, and, without `--redeploy`, *"an
earlier 5.18.109 was deployed here and rolled back"*. After such a stop neither is true. partA now rewrites both lines
(`BR1_CW`): *"…or placed by a deploy of it that the copy window stopped (cw_place)"*, and *"…or a deploy of it was stopped
at the copy window (cw_place) after placing some or all of its lib classes"*. Its rollback sentence keeps what it said,
as *"a rollback writes no setting"*. Z34's inventory drops the claim it carried from 5.18.108, since partA writes that line
now. Nothing else in the script changed. The interim result on cut 3: 18,533 lines, sha256
`b29de0a1e6d5f2ab30ea45279a556208880ad51150cc44a29c4cf886e9b84c5b`, differing from round 4's in those two lines alone.

The rehearsal (`scripts/harness/deploy-5.18.109/rehearse.sh`, step B1):
- **Its registry was re-measured on that result.** `rb9.rbback` now holds round 4's rollback text, and `rb9.b4rbid`
  counts 1,066. Ten texts were added (`cw9.*`): `cw_place`'s ok line, its NO-GO in parts, the two lines its refusals
  weaken, and BR1's two new texts. That makes 747, every one counted right on the result. The two BR1 texts count
  0 on round 4's result, which is their control.
- **Three cases were added after N11h.** In each refusal case, a weakened copy reads `lib/BalanceSign.php` as not the
  pin's:
  - **N11p:** in the checkout, so nothing is placed.
  - **N11q:** as installed, so all three are placed and left.
  - **N11r:** the next deploy, by the script itself, over N11q's leftovers: BR1 in the new words, `cw_place`'s ok line
    before `deploy-hybrid.sh`'s first line, PASSED.
- **What each case asserts.** The two refusals assert:
  - the NO-GO line whole;
  - that `deploy-hybrid.sh` printed nothing after stage B's header;
  - the record untouched, and the checkout back and clean;
  - which of the files 5.18.109 adds are on disk: none in N11p, the three classes alone in N11q, by sha256 and owner.

  N11r asserts PASSED with 5.18.109 serving, BR1's new words, `cw_place`'s ok line before the copy's first line, and the
  three classes the pin's by sha256 and owner.
- **Proved before any trial:** the real `cw_place`, cut from the result, run plain and with each weakening as
  `weak109` applies it, prints exactly the lines the cases expect: the ok line with three placed, N11p's NO-GO with
  none, N11q's with three. Both weakened scripts pass `weak109`'s assertions and parse.
- **Not yet run in the rehearsal:** the trial from 109.0 runs them.

**The review of round 5** (28 Dec; two lenses, each with an adversarial verifier, read-only). It found one blocker of
mine, which the dry test could not see.
- **F1 and F2, blockers:** stage A prints `deploy-hybrid.sh --check`'s `repo` line in every run.
  - `cwdh109` counted that line too. All three cases would have failed on a correct script, and the order check pointed
    at it, so it could not catch the defect it was written for.
  - Both now count from stage B's header, registered as `cw9.hdrb` (748 texts). A control field counts every such line:
    1 in a refusal, 2 in a deploy.
  - On a real 5.18.108 deploy output from its rehearsal, they read 1 and 2 whole, and 0 and 1 cut at stage B. The order
    check reads "before" with an ok line placed before the copy, and fails with one placed after.
- **F4:** N11p0 compared counts twice; it now compares EXPECTED_ADDED and Git's list as sets.
- **F3, refuted but taken:** N11p and N11q also count every file 5.18.109 adds on disk (`left109`: 0 and 3).
- **Three texts of the script, corrected** (partA, partH, partR; interim build 4: 18,535 lines, sha256
  `2f1c7e04dd30d5eefc9d6d6b54ee094e61156f9d6abe2c757dd0d170726ad106`, differing from build 3 in these alone):
  - **RB's last note (B)** named the three classes and 093 as on disk whatever was there, even "0 of the 19". It now
    describes the 19 as a set.
  - **BR1's note (E)** said `--redeploy` changes "only" the run's name, its log's and a `--check`'s command. In fact it
    changes no check, but goes into every command a refusal prints, records itself in the state file, and leaves the
    note out. The note now says so.
  - **The header's list of writes (G)** left out `cw_place`'s placement and the QL key file.
- **Refuted, with reasons recorded in the review:** A, C, D, F and I.

**Derived on cut 3 with every value measured, and committed as `scripts/deploy-5.18.109.sh`** (28 Dec). In order:
- **The cut-3 check held** (§R.5).
- **`measure109.sh` on cut 3** (22:14 UTC) gave its control's values and partB's five on the pin (§R.5). `MEASURED_ON`
  is cut 3.
- **The PERSONA measuring run** (22:29 UTC), from P2.6 on interim build 5:
  - RD16's value for A10, R16 and RB alike, on PHP 8.3.6, with the reason recorded;
  - 4,137 passed and 3 failed: the chain's 3, all before 5.18.109's own sections, none since. That is one pass more
    than cut 1's run: the quarantine's own `--check`, added to the harness since;
  - `persona109.py` recorded it in partT.
- **The derivation, twice without `DERIVE_ALLOW_EXPECTED`** (22:31–22:48 UTC): byte for byte the same. 18,535 lines,
  sha256 `2f1c7e04dd30d5eefc9d6d6b54ee094e61156f9d6abe2c757dd0d170726ad106`, 377 asserted edits. These hold:
  - keepcheck109's 201 weakened copies and 32 pass controls;
  - the folder check's 3 copies;
  - `bash -n`;
  - the rehearsal's 748 registered texts.

The bytes equal interim build 4's, because every measured value equals the one it carried. It replaces cut 1's
`1dc0e4e6…` (`407cf26`). **Next:** the rehearsal from 109.0, which runs N11p–N11r; then the suite's two passes on cut 3.

#### R.6.7 The rehearsal of the committed script (28–30 Dec): 13 harness defects, one script behaviour for the owner, no script defect

**What ran.** `scripts/harness/deploy-5.18.109/rehearse.sh`, step by step by `wip/rehearsal-5.18.109/dev/seq109.sh`,
from snap2 (chain2's end state: the 93–107 chain, 13–14 Dec): part 2 (P2.1–P2.6, 5.18.108's own sections through the
cut) and part 3 (109.0, A1 … Z). Development first. Part 2's records are of 28 Dec 07:37–09:50 UTC, on the interim
build `ca28f68f…`, and were carried; the trials of part 3 ran on the committed script `2f1c7e04…` from 28 Dec 22:51
UTC (the earlier ones, on interim builds, are in §R.6.6), each edit committed before the next trial. Two development steps ran beside a process of this session, which
seq109 said and finalized all the same (P2.3; B3's first third-pass run, re-tried). Then the record, declared before it
started, on one commit, harness and machinery, all 28 steps on the committed script; none of its steps ran beside
anything.

**Development trials of part 3, 28 Dec 22:51 UTC – 29 Dec 17:41 UTC.** Every FAIL was read from its run's full output.
Thirteen harness defects were found and fixed, and one behaviour of the script (R7-13, below) is exempted for the
owner to accept; **the deploy script had no defect.**

| | Step | What the harness did wrong | Fix |
|---|---|---|---|
| R7-1 | A1 (8) | built pb_para's expected sentence from the script's raw source text (`'"'"'`), 4 characters off | renders as `printf` prints (pf109) |
| R7-2 | A1 (1) | counted `MG_CA2_SEEN=` writers by line; the script writes four on one line | counts matches |
| R7-3 | A1b, B1 | H8′'s blocker sat at `lib/BalanceSign.php`, which `cw_place` (round 4) places before the copy, so the copy completed; moved to `migrations/093…` (`015287e`), it was on disk there too, installed by N3a0 (second trial). The hook said "fired" either way | blocks the first file the release adds under `tests/` (`e4f2f9c`); "fired" only when it made the blocker |
| R7-4 | A3 | the seed's `ALTER TABLE … RENAME` refused by SQLite 3.45.1 over a broken view (F-109-V1 below) | under `PRAGMA legacy_alter_table`, the book kept first |
| R7-5 | B2–B4 | passed a deploy's whole output (~181 KB) as one argument, over Linux's 131,072-byte limit: every NOT WHOLE verdict read as none, every FAILED's 093 count as empty | standard input, in all five readers (`015287e`, `bc5a37c`) |
| R7-6 | B3 | wanted AFTER_CMD once in a NOT YET run; the script prints it three times, as 5.18.108's does | 3, with the lines cited |
| R7-7 | B4 | read a PARTIAL entry's first physical line; 093's entry continues on the next | the whole entry, to the next log head |
| R7-8 | B2 | compared 017's mode with S0's; `deploy-hybrid.sh` writes the checkout's mode | mode against the source checkout |
| R7-9 | F | the harness's own S1 put-back (`sfback109`) removed the plugin's `data` folder, which the quarantine names by device, inode and birth | emptied in place |
| R7-10 | F2 | the control's `find` counted its own folder | `-mindepth 1` |
| R7-11 | F2 | under `script(1)` the typed word's echo can come before the question, so the answer line follows the question on the same line | read alone or after the question, anchored |
| R7-12 | G | rendered PUTBACK_CMD and ROLLBACK_CMD through a reader whose "no `$` left" rule met LOGW's literal `$(date …)`; and cut the repair lines' key at the command's first `\|` | one-pass rendering (`9110d2f`; every placeholder substituted since `ea0e05e`); the key cut at the last `\|` |
| R7-13 | Z | *not a harness defect:* the privacy scan counted the fee product's name in git's own two lines from the printed put-back's checkouts | those two exact lines exempt, only in records holding the first (below) |
| R7-14 | H2b | read the printed put-back's own log as `putback-$DATE_TS98.log`, but DATE_TS98 is LOGW's literal `$(date …)` text, so the path named no file and the mode field read empty in every pass | the one log of the run folder read by pattern (`pblog109`), with its own control (109-N41c-l) |

**The third pass** (29 Dec 03:48–10:41 UTC, from 109.0; B2 and B3 re-tried after R7-8 and R7-5's second half):
5,349 passed, 11 failed by its step records (the shell's own RESULT line, printed before Z's two boundary checks, reads
5,347). The chain's 3, and 8 since: R7-9 (109-N28s1q), R7-10 (109-N29c0), R7-11 (109-N33a), R7-12 (109-N34-0c) and
three cascades of it through stale snapshot values (109-N41b, 109-N41c, 109-N46i), and R7-13 (109-N46c). R7-14 hid
inside 109-N41c, whose log-mode field that pass took for part of the cascade. 0 script defects.

**The review of R7-1–R7-13** (29 Dec; two read-only reviewers, each with an adversarial verifier). No check among
R7-1–R7-12 made vacuous. One finding refuted (R7-5's standard-input decoding: every byte-cut site prints only inside a
FAIL line). Six confirmed and fixed (`ea0e05e`), each new check run alone first, with its control:
- H8′'s refusal arm had no control: a new leg plants a plain file and must read notblocked 1, fired 0;
- N14b1's comment now cites the script's lines (:17976, :17978, :18133);
- the log reader's entry boundary has its own check, with a never-matching copy as the control on the control;
- R7-12's renderer refuses a placeholder it never substituted (the old one rendered it silently: its check fails);
- R7-13 reads in text mode, lists the exempt records, and has controls for both git lines and a NUL.

One more, R7-13-b, reclassified R7-13 (next paragraph).

**R7-13 is not a harness reading defect; it is the script's behaviour, for the owner to accept.** The printed put-back
runs two checkouts without `-q` (`git checkout 3767406`, then `git checkout -`; `deploy-5.18.109.sh:14087`), so git
prints 5.18.108's release subject, which is public and names the fee product, in two lines:
`HEAD is now at 3767406 <subject>` and `Previous HEAD position was 3767406 <subject>`. The harness exempts exactly
those two lines, and only in records that hold the first (FIXTURES F1 (a)). **Owner decision:** accept the exemption,
or make both checkouts `-q` in a later release. The script is final for 5.18.109; nothing in it changes for this.

**The closing pass** (29 Dec 11:28–17:41 UTC, from 109.0, on `ea0e05e`; part 2's records carried): 5,360 passed,
4 failed — the chain's 3, and 109-N41c's last field (R7-14). Every other check of the 22 steps passed: the seven other
checks the third pass had failed (109-N28s1q, -N29c0, -N33a, -N34-0c, -N41b, -N46c, -N46i), the three the review added
(109-N34-0c′ and the two new 109-infra h legs), and 109-N46c‴, which R7-13's fix added (`a4e2391`) and the review
extended. R7-14 was fixed in `7949c37`: `pblog109` reads the run folder's one put-back log by pattern, with its own
control, 109-N41c-l. It was tested on its own under P2.6's shell options and the harness's own `check`. On a copy of the
closing pass's put-back log (kept in `/home/user/rh109/dev/keep-H2b`, mode 600) the new reader reads 600 and the old one
nothing; each of four weakened copies (no count guard, no size guard, a wider pattern, a real clock in DATE_TS98) fails
109-N41c-l; and where its folder cannot be made, the harness refuses there and exits 2, writing nothing. Two read-only
reviewers (`wf_e8352747-83f`) found no other check that reads a path built from printed text; their three small points
are in the commit (that refusal, the folder in the step's work area, and the field that reads why the old reader
fails). H2b was not run again in development — its start snapshot had been pruned — so **the record is the fix's first
run inside a step.**

**The record** (29 Dec 18:01:40 – 30 Dec 02:28:44 UTC). Declared before it started, in `rec/declared.txt`: commit
`7949c37`, the harness `ccef4927…`, the script `2f1c7e04…`, the three machinery files and snap2. Part 1 is chain2's own
counts (snap2: 3,551 passed, 3 failed); then the 28 steps, P2.1–P2.6 and 109.0–Z, each run once from the step before
it, each ending rc=0 with **0 failed** — part 2 518 passed, part 3 1,293. **RESULT: 5,362 passed, 3 failed.** All 3
are the chain's, in part 1 (chain2, before even 5.18.107's own sections: `FAIL_PRE107=3`); 5.18.108's own sections
(part 2) failed 0, and 5.18.109's 0. `RESULT.txt` words it "3 before 5.18.109's own sections (the chain's and
5.18.108's own), 0 since". The two readings of the total agree, and every record check of `post109.sh` holds: each
step's hashes as declared, the chain of starts from snap2, each log as finalized extending its bytes at the boundary
unchanged, every exit 0, no pending record. Against the closing pass, two more pass and one fewer fails: 109-N41c's
last field now reads the put-back's log (mode 600), and 109-N41c-l is new — H2b, 43 passed, 0 failed. The record's 58
files — `RESULT.txt`, `declared.txt`, each step's record and the tail of its log — are in
`wip/rehearsal-5.18.109/record/record/` (`1db2f0c`).

**A product finding, not 5.18.109's (pre-existing): F-109-V1.** Migration 027 creates `v_lte_pending_jobs … ORDER BY
j.run_after`, and 002's `job_queue` has no `run_after` column. SQLite accepts the view and fails only on its use, and on
any modern `ALTER TABLE … RENAME` or `DROP COLUMN`, since every view is re-checked then. Nothing in 5.18.109 renames or
drops a column: the release diff `3767406..3dceff8` (105 files) holds one `ALTER`, 093's `ADD COLUMN`, and
`scripts/repair-093.sh`/`.php` (in the development branch, beside the deploy script, not in the release tree) re-run
093's own statements only; 093's `ADD COLUMN` applies on the same book in the rehearsal. A later migration that renames
a table or drops a column fails on every book unless it handles the view first. For a later release; the owner decides.

### R.3 The re-map, part by part

Each part was re-mapped from `771a3c1` to `3767406` by reading the code at both commits. Every item below names:
- its kind: *moved*, *conflict*, *gap*, *interaction*, *already-built* or *stale-claim*;
- its severity;
- the body's text it concerns;
- where the code now is;
- its resolution.

Conflicts, gaps, interactions and stale claims also give the finding. **The resolution wins over the body.** Where a
resolution offered a choice, §R.0 records the one taken. The full records, with the code at `771a3c1` too, are
`wip/build-5.18.109/map-*.json`.

**All six blockers are one finding:** the draft's "5.18.108 (root docs/77 §…)" marker is now Part QF's `R108_MARK`.
§R.1 resolves it.

#### R.3.H Part H (body §C)

**Summary of the re-map.**

I re-mapped Part H from 771a3c1 to 3767406 by reading the code at both commits (git show, git diff 771a3c1 3767406). I also read root docs/77 (Part QF), docs/80 (Part FW) and docs/78 (Part XT) where they mention this part.

**Unchanged citations.** Most of what Part H builds on sits in files 5.18.108 left byte for byte, so those citations hold as written:
- runtime: cron/master.php, run_worker.php, evo_webhook.php, WaSendBudget, HumanTakeover, ConversationService, OfferSender/OfferSwitch, followup_send/scan/close, api_whatsapp, sales_followup, NoAiList, migrations;
- tests: test_plan_fence, test_wa_send_budget HK07, test_master_104, mutants_KR, mutants_N.

**Changed and moved.** The changes sit in workers/AiReplyWorker.php:
- guardReply's final return W:1004 is now :1054;
- the post-send block W:371-478 is now :391-509;
- the moved price lines W:1147-1219 are now :1197-1269, followed by QF's fee-sum block at :1270-1299;
- line shifts elsewhere: FollowUpPolicy, DishNetAiBrain's FLYER rule, r107_revert.php.

**Conflicts with Part QF.**
1. The permittedPrices() split must now also move QF's fee-sum block. That block uses the hardware section's locals ($n, $hw, $accSums), carries a 5.18.108 marker, and is the anchor of two QF weakened copies (MQF at mutants_QF.php:52 and :199).
2. QF asks that permittedPrices() also hold the bare fee prices and Mf × 1–12 (QF34). permittedAmounts() calls the helper, so this would widen the guard's allowlist. That breaks Part H's own rule that the allowlist stays unchanged.
3. The post-send try now also holds QF's YES/payment hand-over (escalateYes, :489-496). The design's "its own try" paragraph and its tests do not list it.

**Gaps.**
- The YES/payment fixed reply never passes guardReply, so it is never priced. The design must say so, and the write must not rely on `escalate` alone: a YES turn hands over with `escalate` false. QF57 and QF34 moved here from 5.18.108.
- The "Hi" row must never carry own_len, cq or cq_yes. QF's condition 7 and threadText rely on that, and QF64/QF64b already test a planted row of that shape.
- Part XT turns gate 9 into NoAiList::held(), which also covers tag rows. XT's migration 094 follows Part H's 093.
- Part FW builds its guard change after Part H's split. FW's both-modes strip does not cover price_hi_text, so H-08's refusal of escalation words still stands.

**Release layer: stale, and a blocker as written.** tests/fixtures/r108_revert.php, R108_MARK (`5.18.108 … root docs/77 §`) and root docs/77 now belong to Part QF. Part H needs a 5.18.109 layer:
- r109_revert.php, with R109_DECLARED, R109_HELD and R109_SETTINGS;
- r108_less built on r109_less;
- section YB, which today judges the root directly, re-pointed to the r109-less tree;
- r109_outside;
- the version pins, manifest and SAFETY.md.

r107_less built on r108_less, r108_outside and the XB re-point already exist.

**Owner and design questions.** The open questions are:
- the root docs number and marker for these parts;
- whether the guard's allowlist may widen;
- what happens to QF's 5.18.108 comment when its block moves;
- the order of the owner steps after the deploy;
- whether the 5 Dec N-HL readings were ever recorded.

##### H109-01 · moved · minor

- **Body:** §C.1 'When it is computed' / 'Where it is written' (R3-H1); §L last paragraph
- **At 3767406:** workers/AiReplyWorker.php:967 guardReply; :1010-1012 Part Q block; :1021 fence; :1032 kit note; :1044-1050 office line; :1051 5.18.107 marker; :1054 the final return (unique, with '        }' at :1055)
- **Resolution:** Re-cite :1054, :1051, :1010-1012, :1021, :1032 and :1044-1050. Keep the R3-H1 rewrite: `$ai = $this->quotedTurn(…);`, then the flag, then `return $ai;`. Its marker must be 5.18.109's (see H109-18).

##### H109-02 · conflict · major

- **Body:** §C.1 'The test' and 'The move is verbatim' (R4-H4); 'What permittedPrices() holds'
- **At 3767406:** workers/AiReplyWorker.php:1185 permittedAmounts(); hardware through plan × 1-12 at :1197-1269; QF's fee-sum block at :1270-1299, marker '5.18.108 (root docs/77 §QF.7.1)' at :1270-1274; $said at :1301
- **Finding:** QF appended its F-sum and (plan + Mf) × m sums right after the lines Part H moves. Its loops read the hardware section's locals $n, $hw and $accSums (:1285-1289), so the block cannot stay in permittedAmounts() once those lines leave: it must move with them.

  The block carries a 5.18.108 marker comment. Moved verbatim, that comment lands in 5.18.109's added lines. A 5.18.109 boundary built like YB02 (YB_boundary.php:46-63) flags any hunk carrying an older release's marker.

  Two QF weakened copies anchor inside the block, on 20-space-indented lines: mutants_QF.php:52 (MQF on `if ($mask > 0) $values[] = self::money($sum + $qfF);`) and :199 (`foreach ($accSums as $extra) … + $qfF);`). Each must stay unique.

  R4-H4's own anchors still occur exactly once at 3767406 (measured): test_ai_indoor_routers.php:345-351 and test_ai_unlimited_and_network.php:533-538.
- **Resolution:** The moved span becomes :1197-1299. Move it verbatim, at the same indentation, so every anchor named above stays unique.

  Decide what happens to QF's 5.18.108 comment, and write the decision down:
  - either keep it and give the 5.18.109 boundary an explicit exemption for that one moved comment;
  - or reword it under a 5.18.109 marker, which no anchor depends on.

  Add a test that permittedAmounts() returns the same list before and after the split, with QG's QF32 fixture.

##### H109-03 · conflict · major

- **Body:** §C.1 'permittedPrices() … so the guard's allowlist is unchanged'; root docs/77 §QF.7.1 (docs/77:1089-1091) and QF34 (:1516), moved to 5.18.109 (:1909)
- **At 3767406:** workers/AiReplyWorker.php:1187-1195 (the walk over every scalar of $ctx['products'], fee prices included); :1270-1299 (F and plan + Mf sums)
- **Finding:** QF's design asks that permittedPrices() also hold every bare fee price and Mf × 1 to 12, so that a reply stating only a fee counts as priced (QF34). permittedAmounts() reuses the helper, so anything added there also reaches the guard:
  - the bare fee prices are already permitted, through the walk;
  - Mf × 2–12 are new to the guard, and so is Mf × 1 whenever there is more than one monthly fee.

  That breaks Part H's invariant that the guard's allowlist is unchanged, and FW §FW.3.4, which keeps the guard's sums as they are. Under FW no monthly fee exists in production, but the month code is kept and tested with a test-only monthly fee (docs/80 §FW.3.4).
- **Resolution:** Keep permittedAmounts() byte-identical in output. Put the fee-only values (each confirmed fee price, Mf × 1-12) in a list read by the priced test alone, for example a separate feePrices(), or a flag that permittedAmounts() never sets.

  Tests:
  - QF34: a reply stating only the Regulatory Fee, with quote_fees_enabled on, is priced;
  - the allowlist-equality control from H109-02.

  Otherwise, if the widening is accepted, say so explicitly and pin it in QG.

##### H109-04 · gap · minor

- **Body:** §C.1 'What permittedPrices() holds' (plan prices ×1–12; hardware and accessory sums)
- **At 3767406:** workers/AiReplyWorker.php:897-911 loadCatalogue() runs FeeProducts::split before $ctx['products'] is set; lib/FeeProducts.php:58-99 split(): Uganda's archived plans out (:62-76, from the copy, no switch), fees out of hardware into `fees` under quote_fees_enabled (:78-97)
- **Finding:** At 3767406 the catalogue that permittedPrices() would read is already split:
  - plan prices ×1–12 cover only plans uCRM has not archived (QF's archived-plan rule, QF-O15);
  - under quote_fees_enabled, the Regulatory Fee and Support Charges are no longer hardware rows, so they are in no hardware sum;
  - FW (5.18.109) adds FeeProducts::withhold() at the start of split(), removing Support Charges from hardware and accessories from the copy (docs/80 §FW.3.3).

  BrainContext's three new fee leaves (QF §QF.4.5) are never read by Part H: the guard reads the worker's raw $ctx.
- **Resolution:** Restate §C.1: permittedPrices() reads the split data, so it sees non-archived plans, fees outside hardware when quote_fees_enabled is on, and nothing withheld. The fee extras come from H109-03.

  Add a case: a reply naming only an archived plan's price is not priced, while the same plan non-archived is.

##### H109-05 · moved · minor

- **Body:** §C.1 H-02 / H-02a and 'A turn with a live quotation is never priced'
- **At 3767406:** workers/AiReplyWorker.php:635, :650; :2405; :2344-2353; :2289 quotedLive(); :2326 quotedTurn(). lib/DishNetTools.php:255-266 unchanged
- **Resolution:** Re-cite.

##### H109-06 · gap · minor

- **Body:** §C.1 'Quotation' clause (W:2463, :2473)
- **At 3767406:** workers/AiReplyWorker.php:2561 (ok branch; now also records qfOpts for the full layout, :2562-2568), :2578 (COLLEAGUE_LINE), connectionQuoteMarker :2539; connectionQuoteOffer :2490, fee refusal :2511-2516; QF's own predicate :1004; lib/ConnectionQuote.php:287-312 renderFull (payment lines, YES_CLOSING :57)
- **Finding:** QF changed what a placed block is:
  - under connection_quote_full_enabled it is renderFull(): every line, the payment lead-in and lines, and 'Reply YES';
  - figures() now depends on the layout (ConnectionQuote.php:264-280);
  - a FEE refusal keeps the offer flag at offer time (:2511-2516), then ends at reply time in COLLEAGUE_LINE, escalate and the daily alert.

  None of this contradicts §C.1, which counts only a placed block and never COLLEAGUE_LINE. But the design never names the full layout or the fee refusal. QF already judges a placed block with exactly this predicate at :1004.
- **Resolution:** Define the Quotation clause by the same predicate as :1004 (`$quoteBlock !== null && $quoteBlock !== \ConnectionQuote::COLLEAGUE_LINE`).

  Add tests for:
  - a full-layout quotation: priced, anchored on its text row, which carries cq;
  - a fee refusal: no row;
  - the H cases run with QF's two switches off (production since 18 Dec) and on (after FW's switch-on).

##### H109-07 · gap · major

- **Body:** §C.1 'Not priced' list; §C.2 'Any later reply settles a pending row'; root docs/77 §QF.12 table (:1912 'QF57 moves to 5.18.109'), :946-950
- **At 3767406:** workers/AiReplyWorker.php:335 quotationYesTurn() before askBrain; :2633-2678 quotationYesTurn ($base escalate false, own_len 0, :2660); :867/:873 the only guardReply callers; :489-496 escalateYes after the send; lib/PaymentClaim.php, lib/QuoteYes.php (new)
- **Finding:** 5.18.108 added a fixed reply to a YES or a payment claim after the assistant's quotation. It never passes guardReply, so `$ai['priced']` is never set, as QF intended (docs/77:950).

  The turn does hand over (escalateYes, which sets needs_human through Handover::escalate), but its `escalate` key is false. A write predicate that excluded escalated turns by `$ai['escalate']` alone would therefore not see it as a hand-over.

  The design's 'Not priced' list does not name it, and QF57 ('Part H's "Hi" is not scheduled after the YES reply') was deferred to this part.

  The YES reply row is still an AI reply. So Part H's settle must end a pending row on it as superseded, and gates 3, 4 and 6b end it too.
- **Resolution:** Add 'a YES or payment turn's fixed reply (QF §QF.6)' to the Not priced list. Make the write predicate exclude `is_array($ai['cq_yes'] ?? null)` explicitly.

  Tests:
  - QF57: no row after a YES or payment reply;
  - a YES turn with a pending row settles it `skipped: superseded`.

##### H109-08 · conflict · major

- **Body:** §C.2 'Its own try' (RV9-H1) and 'Where it is written'; §L 'The post-send block survives a failure here'
- **At 3767406:** workers/AiReplyWorker.php:391 try … :507 catch; Part K alert :487; QF's YES/payment hand-over :489-496 (escalateYes on key escalate:conv:<id>:yes|paid:<row>); hand-over :498-506
- **Finding:** 5.18.108 put a new step inside the same never-throw try, between Part K's alert and the hand-over: QF's YES/payment hand-over. A throw from Part H's write or settle with no inner try would now also skip escalateYes, so the customer who said YES would get the fixed 'a colleague will…' reply and nobody would be told.

  The design's list of what the inner try protects, and its RV9-H1 tests, name the lead capture, the crm.lead.sync emit, Part K's alert and the hand-over, but not this step.
- **Resolution:** Add QF's YES/payment hand-over to §C.2's list.

  Add a test through the seam: a YES turn with a pending row, the settle made to throw → escalateYes still runs on its own key.

  The weakened copy without the inner try must also be caught by this case.

##### H109-09 · moved · minor

- **Body:** §C.2 'Where it is written' (after W:411, before W:412), 'What it must have', W:343
- **At 3767406:** workers/AiReplyWorker.php:350 sendText; :404-415 text row storeMessage (metadata now $this->replyMeta(...), :2815-2833); :419-433 photo, document, flyer; :434 'The sales record' / :437 lead if; :437-482 lead capture and emit (:474 emit). New early returns before the block: YES opt-out :359-363, YES uncertain :378-381
- **Resolution:** Re-cite these lines.

  Capture `storeMessage`'s return at :404 without touching QF's metadata argument at :413-415. Place Part H's block (its own try) between :433 and :434.

##### H109-10 · interaction · minor

- **Body:** §C.5 'Then store it' (metadata {source: price_hi, price_hi_id}); root docs/77 §QF.6.3 condition 7 (:774-790), §QF.12 (:1912)
- **At 3767406:** workers/AiReplyWorker.php:2681-2709 yesNewestCq (metaHas '"cq":'), :2716-2738 yesModelAsked (a model reply = an assistant row with own_len); lib/FollowUpPolicy.php:45-77 threadText (own_len prefix only); tests/quote_followup/QY_yes.php:265-284 QF64/QF64b (planted row ['channel' => 'sales', 'source' => 'price_hi'], agent 'DishNet AI')
- **Finding:** QF already counts on the 'Hi' row's shape:
  - it must carry no own_len, or a 'Hi, any questions?' would close the YES window and threadText would read only a prefix of it;
  - it must carry no cq or cq_yes;
  - QF64/QF64b test a planted row that has `channel` and `source`, but no `price_hi_id`.

  The design's metadata has no `channel`, and it never says the row carries none of own_len, cq or cq_yes. HumanTakeover treats 'DishNet AI' as automation (lib/HumanTakeover.php:30), so a stored 'Hi' does not end the window through condition 5.
- **Resolution:** State the rule: the 'Hi' row carries `{channel, source: price_hi, price_hi_id}` and never own_len, cq or cq_yes. Pin it with a test on the real row written by cron/price_hi.php.

  Re-point QF64, or add a case to it, so that quotation → real 'Hi' row → 'YES 1' is handled on the cq row's key.

##### H109-11 · gap · minor

- **Body:** §P 'An uncertain "Hi"'; §C.6 price_hi_text
- **At 3767406:** workers/AiReplyWorker.php:2665 (QF condition 5, HumanTakeover::since since the cq row); root docs/77:790 (QF64b, R3)
- **Finding:** Two consequences of QF are not in §P or §C.6:
  - An uncertain 'Hi' that was delivered is stored by its echo as 'Team' (no message id, no ledger exclusion). Under QF that also counts as a person from our side, so a later YES goes to the model instead of the fixed hand-over.
  - A price_hi_text that asks a yes/no question ('Hi, any questions?') turns a customer's 'yes' into a YES to the quotation, option not stated, by QF's R3.
- **Resolution:** Add both to §P, and the second to §C.6's note on price_hi_text, recommending a text that asks nothing.

##### H109-12 · interaction · minor

- **Body:** §C.6 price_hi_text (H-08: 'the stored "Hi" is in the 60-message thread the follow-up gate scans')
- **At 3767406:** cron/followup_run.php:41-42, :130-131 (thread text through FollowUpPolicy::threadText); lib/FollowUpPolicy.php:45-77; tools/followup_doctor.php:34-35, :159-160
- **Finding:** H-08 is still true at 3767406. threadText keeps a row with no own_len whole (FollowUpPolicy.php:69), and the 'Hi' row has none.

  FW's both-modes strip (docs/80 §FW.3.5) removes only the three tax constants and their legacy forms from outbound rows, never price_hi_text. So the stored 'Hi' is still scanned, and the escalation-word refusal is still needed.
- **Resolution:** No code change. Cite threadText instead of the old implode(), and note FW's strip.

##### H109-13 · gap · minor

- **Body:** §C.6 'Where they are set … tools/set_config.php (declared in $FLAGS)'; the refusals of price_hi_enabled and price_hi_text
- **At 3767406:** tools/set_config.php:46-306 $FLAGS (QF's five keys at :158-173); :572-601 QF's checks (switch order on the read-only path PluginConfig::read :575; YES replies refused for an escalation word :593-600); :603-609 a digit in a YES reply only warned; workers/AiReplyWorker.php:2743-2755 yesReplyText (runtime fallback on a digit or escalation word)
- **Finding:** 5.18.108 added the pattern Part H needs, in two places:
  - set_config refuses a text with an escalation word on the read-only path, and checks one switch against another before saving;
  - the worker falls back to built-in text, with a warn line, on a stored digit or escalation word.

  QF only warns on a digit and saves the text. Part H refuses a digit outright. The two rules differ, and the design does not say whether on purpose.
- **Resolution:** Add Part H's $FLAGS entries next to QF's. Add its checks in the same block after :601, read through PluginConfig::read, with a 5.18.109 marker:
  - price_hi_enabled refused while wa_send_ledger is not on;
  - price_hi_text: at most 160 characters, no digit, no escalation word;
  - the two ranges.

  Keep the refusal of a digit and say why it differs from QF's warning. Mirror yesReplyText's fallback for the runtime 'Hi'.

##### H109-14 · gap · major

- **Body:** §C.4 gate 9 (NoAiList::listedId, H-07); §C.7 'Part X'; §L gate 9 cases
- **At 3767406:** lib/NoAiList.php listedId :89-98 (unchanged); docs/78 §XT.4.7 table, last row (docs/78:444): "Part H's 'Hi' gate 9 (5.18.109, if built) → held()"; docs/78:251 (migration 094 after Part H's 093)
- **Finding:** Part XT, also in 5.18.109, replaces listedId with NoAiList::held($phone). It reads both Part X's staff list and the new tag table wa_no_ai_tag, and throws when either cannot be read. XT names Part H's gate 9 as one of its holding sites.

  The design still names listedId, and its gate 9 tests cover the staff list only.
- **Resolution:** Gate 9 reads `NoAiList::held($phone) !== null`, giving `no_ai`. A throw from either table releases the claim, as H-07 rules. Whichever of H and XT is built second re-points the other.

  Add tests: a tag row gives `no_ai`, and an unreadable tag table releases the claim.

  §C.7 and §K H1: the number must be neither on Part X's list nor tagged 'No Auto Reply'.

##### H109-15 · interaction · minor

- **Body:** §M M1; §C.1 split; Part FW
- **At 3767406:** docs/80:241-243 (§FW.3.4: 'Part FW's change is made after Part H's, where the fee sums then live'), docs/80 §FW.7 step 3; docs/80 §FW.3.3 (FeeProducts::withhold inside split); docs/80 §FW.3.9 (A10/R16 by each part's declared prompt replacements)
- **Finding:** FW makes three assumptions about Part H:
  - its guard change is built on top of Part H's split;
  - its withhold changes what permittedPrices() reads (no Support Charges in hardware);
  - its A10/R16 prompt check needs every 5.18.109 part to declare its prompt sentence replacements.

  Part H changes no prompt text, but the design never says so.
- **Resolution:** §M M1: the split comes before FW's guard change.

  State in §L that Part H declares no prompt replacement, so A10/R16 needs nothing from it.

  Run §L's priced cases with FW's withhold in place.

##### H109-16 · stale-claim · blocker

- **Body:** §L 'the 5.18.108 release layer' (R4-HS1): 'tests/fixtures/r108_revert.php with R108_DECLARED, R108_HELD and R108_SETTINGS, and a 5.18.108 (root docs/77 §…) marker on every new hunk'; §L last paragraph ('Its own 5.18.108 marker'); §M 'Throughout'
- **At 3767406:** tests/fixtures/r108_revert.php (Part QF's layer): R108_MARK = '#5\.18\.108[^\n]{0,40}root docs/77 §#u' (:31), R108_DECLARED :34-96, R108_SETTINGS :99-105, R108_HELD :107-110; root docs/77 is docs/77-uganda-quotation-fields-5-18-108-design.md
- **Finding:** The file this item asks Part H to create already exists, as Part QF's layer. Its marker pattern matches exactly the marker the draft prescribes ('5.18.108 (root docs/77 §…)').

  Built as written, every Part H hunk would be taken for 5.18.108's: r108_less would revert it, and YB would judge it as QF's. Root docs/77 is also QF's design, so a 'root docs/77 §C' marker points at a document that has no §C.
- **Resolution:** Part H's hunks carry a 5.18.109 marker that names this design's own root doc. This needs a new tests/fixtures/r109_revert.php, with R109_BASE 3767406, R109_MARK matching every 5.18.109 doc (78, 80 and this part's), R109_DECLARED, R109_HELD and R109_SETTINGS.

  Replace every '5.18.108 release layer' and '5.18.108 marker' in §L and §M with 5.18.109's.

##### H109-17 · gap · major

- **Body:** §L release layer: 'FX XB01–XB05, and every other check that judges the root directly, re-pointed'; R108_HELD; 'r107_less() built on r108_less()'
- **At 3767406:** tests/quote_followup/YB_boundary.php:7-13 (YB judges $ctx->root directly against 771a3c1); tests/fixtures/r108_revert.php:107-110 R108_HELD ('cron/master.php', 'migrations/'); r108_less_build reads the root directly (r108_revert.php:~200-282); tests/fixtures/r107_revert.php:355-357 (r107_less_build reads r108_less — the model); tests/quote_followup/_lib.php:277-283 (r108_outside)
- **Finding:** 5.18.108's own boundary, section YB, compares the working tree with 771a3c1 and asserts R108_HELD byte for byte. Part H changes two files R108_HELD holds: cron/master.php (the price_hi job) and migrations/ (093). Part H also changes:
  - tools/set_config.php and workers/AiReplyWorker.php, both in R108_DECLARED, with hunks that YB02 would find unmarked;
  - the version pins QF moved to 5.18.108 (R108_DECLARED :74-83).
- **Resolution:** Build the 5.18.109 layer the way 5.18.108 built its own:
  - r108_less_build() reads r109_less() of the root first, as r107_less_build reads r108_less;
  - YB judges r109_less(root);
  - _lib.php gains r109_outside;
  - 5.18.109's own boundary section;
  - manifest 5.18.109, a SAFETY.md 5.18.109 section, and the eight version pins (test_distributor_apply/link_ucrm/notify/registry/territory, test_bank_boundaries, test_cashbook_physical_list, test_quote_company I5) moved to 5.18.109.

##### H109-18 · already-built · minor

- **Body:** §L release layer: 'r107_less() built on r108_less()'; 'an r108_outside check (R5-HS1)'; 'FX XB01–XB05 … re-pointed'
- **At 3767406:** tests/fixtures/r107_revert.php:3-4 (require r108_revert), :355-357 (r107_less_build reads r108_less); tests/quote_followup/_lib.php:277-283 + tests/fixtures/r108_revert.php:303-323 (r108_planted_outside); tests/quote_followup/FX_defects.php:419-421 (XB judges r108_less)
- **Finding:** These three items exist at 3767406, built by Part QF for 5.18.108.
- **Resolution:** Drop them from Part H's list. What 5.18.109 needs instead is in H109-16 and H109-17.

##### H109-19 · stale-claim · minor

- **Body:** §L test_plan_fence re-point (R6-1): 'QN10 … judged through r105_less, which sits on r107_less and so on r108_less … r108_less would put the deleted lines back'
- **At 3767406:** tests/test_plan_fence.php:116 $ledger = [ … :147 ]; :148-150 comment; :151 $found = []; (unchanged); tests/quote_followup/mutants_N.php:42-60 QN10 (unchanged)
- **Finding:** The placement is still right: `$ledger['price_hi.php'] = 'fixed';` goes after :147-150 and before :151. But the layer that would put the deleted lines back is now r109_less, under the chain r105_less → r107_less → r108_less → r109_less.
- **Resolution:** Change r108_less to r109_less in the reason, and keep the placement.

##### H109-20 · moved · minor

- **Body:** §L KRM6 re-point (R3-H1, R4-H3); §L last paragraph
- **At 3767406:** tests/quote_followup/mutants_KR.php:27-31 (unchanged); anchors at workers/AiReplyWorker.php:1021 and :1054-1055, each unique (measured)
- **Resolution:** Re-cite :1051 and :1054. The marker is 5.18.109's (H109-16).

##### H109-21 · gap · minor

- **Body:** §C.2 header 'migration 093'; §L 'tests/test_bank_store.php:289-290: 093 becomes the last migration'
- **At 3767406:** migrations/ ends at 092_wa_no_ai.sql (5.18.108 added none); tests/test_bank_store.php:288-290 still pins '092_wa_no_ai.sql' last; docs/78:251 (XT takes 094 if Part H takes 093)
- **Finding:** 093 is still free at 3767406. Part XT plans 094 in the same release, so whichever migration ships last must be the one the re-point names.
- **Resolution:** Make the re-point name the release's last migration (094 if XT ships, otherwise 093), and make it once for 5.18.109.

  093 holds wa_price_hi and Part N's wa_conversations.lead_ask_at.

##### H109-22 · moved · minor

- **Body:** §C.1 Flyer clause and anchor (H-01); §C.2 'One seam' (RV9-H2)
- **At 3767406:** lib/DishNetAiBrain.php:633-640; workers/AiReplyWorker.php:1408 / :1463 / :1534 (still `: void`; their rows stored at :1442, :1495, :1562 with no metadata); :1876-1882 burst() (memo :1873); lib/BurstMerge.php:178 and tests/quote_followup/wb_worker.php unchanged
- **Resolution:** Re-cite these lines. Change only the return statements and the capture of the stored row, leave the send lines verbatim, and add no metadata to these rows.

##### H109-23 · moved · minor

- **Body:** §C.4 gates 6b and 13
- **At 3767406:** lib/FollowUpPolicy.php:177-180, :226 (threadText was inserted at :35-77)
- **Resolution:** Re-cite.

##### H109-24 · moved · minor

- **Body:** §C.2–§C.5, §C.7 and §L citations into files 5.18.108 did not change
- **At 3767406:** same lines: every file listed is byte-identical between 771a3c1 and 3767406 (cmp/git diff empty); tests/fixtures/r107_revert.php moved: R107_HELD :186-193 → :189-195, r107_hunks :245-265 → :250-270; FX XB section :413-533 → :413-536
- **Resolution:** Keep these citations. Re-cite the r107_revert.php and FX_defects.php ranges.

##### H109-25 · gap · minor

- **Body:** §K H1 (K-1a)
- **At 3767406:** docs/80 §FW.3.10 (replaces root docs/77 §QF.16); root docs/77:1422 (QF.16's optional 'second chat: wait for Part H's "Hi" after the quotation, then reply "YES 2" → still handled'); docs/78 §XT.4.14
- **Finding:** Three things are missing from H1's check:
  - It does not exclude a number on Part X's list or one tagged 'No Auto Reply' (gate 9 under XT).
  - QF's switch-on check for the 'Hi' then a YES lived in §QF.16, which FW replaced without carrying it, so it has no home now.
  - Its place among the owner steps that the 5.18.109 deploy prints after a PASSED --after-only (docs/80 §FW.3.9) is not set relative to FW's switch-on and XT's steps.
- **Resolution:** Add the exclusions to H1.

  Add the optional 'Hi' → 'YES 2' check to H1, once FW's switch-on has run.

  Ask the owner for the order (open questions).

##### H109-26 · gap · minor

- **Body:** §M M1 (no deploy step); §L (no deploy-script items)
- **At 3767406:** scripts/deploy-5.18.108.sh (the pattern); docs/80 §FW.3.9 (the shared 5.18.109 deploy script and scripts/harness/deploy-5.18.109/ rehearsal)
- **Finding:** The draft does not say what Part H adds to the shared 5.18.109 deploy, after-check, rollback or rehearsal.
- **Resolution:** Add Part H's items to the shared 5.18.109 deploy:
  - after-check: 093's _schema_checks row; the price_hi job listed OFF (switch) by master and tools/cron_status.php; set_config refusing price_hi_enabled with the ledger off, on a copy;
  - rollback: price_hi_enabled off first; a sleeper alive across the rollback sends nothing because each pass re-reads the switch at gate 1; pending rows are harmless;
  - H1 printed among each part's owner steps.

##### H109-27 · gap · minor

- **Body:** §N (Part H's values); §C.6 O1c (a)
- **At 3767406:** scripts/part-e-readings.php:420 (N-HL1 does not read quote_fees_enabled or connection_quote_full_enabled), :684 (N-HL7); no N-HL result is recorded in the draft or in docs/07-change-control.md
- **Finding:** §N still says 'read again when 5.18.108 is designed'. Only the 3 Dec values are recorded (the ledger on, cooldown 5, gap absent). The 5 Dec run is said to have read 'every section', but none of Part H's N-HL values are written down. Values the build and H1 depend on are therefore unrecorded:
  - wa_send_daily_cap, the O1c limit;
  - wa_send_hourly_cap;
  - whether a per-minute crontab runs master;
  - the closed-chat counts;
  - whether cron_wa_bot.php is in the crontab;
  - the priced volume by line.

  The two QF switches (both off since 18 Dec) are not among the values listed.
- **Resolution:** Change §N's '5.18.108' to 5.18.109. Add quote_fees_enabled and connection_quote_full_enabled, and the plan for FW's switch-on.

  Record N-HL1–N-HL13 for Part H from the owner's log, or re-read them on 3767406 before the build.

##### H109-28 · gap · minor

- **Body:** §L release layer (R108_SETTINGS analogue)
- **At 3767406:** tests/fixtures/r108_revert.php:99-105 R108_SETTINGS (lists an existing setting read anew on an added line: wa_handover_copy_central); FX XB05 / YB05 rule 'every setting an added line reads, the base already reads or *_SETTINGS declares'
- **Finding:** Part H's added lines will name new settings: price_hi_enabled, price_hi_text, price_hi_minutes and price_hi_max_late_minutes. They will also likely name existing ones by name in new code: wa_send_ledger, ai_enabled, wa_human_cooldown_minutes, wa_send_daily_cap and wa_send_gap_min_s.
- **Resolution:** Declare each one in R109_SETTINGS. Include an existing setting only if an added line reads it where 3767406's code did not.

##### H109-29 · gap · minor

- **Body:** §L 'What counts as priced' (H-02, H-02a); §L 'Under production's settings' (HS-14)
- **At 3767406:** lib/FeeProducts.php:62-76 (archived plans out, from the copy)
- **Finding:** The H-02a case, a support reply quoting the customer's own service price, is vacuous if that service's plan is archived: the split already removed the plan from what permittedPrices() reads.

  The production-settings rule names burst merge and Part K, but not QF's two switches or FW's withhold.
- **Resolution:** Run H-02a on a non-archived plan, so that H-02's account and services exclusion is what is tested, plus a control.

  Run the H cases with QF's switches off and on, and with FW's withhold.

#### R.3.S Part S (body §F)

**Summary of the re-map.**

Part S (a same-day reminder; draft §F lines 346-430, and its entries in §K H3, §L "S", the §L re-points and release layer, §M M3, §N R6-4, §O O3/O14 and §P) is re-mapped from 771a3c1 to 3767406. All of Part S's runtime is still unbuilt at 3767406: no schedule(), and no followup_same_day_enabled or followup_first_hours anywhere.

What 5.18.108 changed for this part:
- Three of Part S's files were touched: lib/FollowUpPolicy.php (+44 lines for threadText at :35-77, +1 in gate 6), cron/followup_run.php (+3 at :40-42, and the thread line is now threadText at :129-131) and tools/followup_doctor.php (+3 at :33-35, and :159-160). So every cited line in them moved:
  - SCHEDULE :57→:101, dueAt :231→:275, nextDueAfterSend gap :264-265→:308-309, isFollowable's read :404→:449;
  - the run's evaluate :175→:179 and WAIT :189-192→:193-196;
  - the doctor :88/:108/:113→:91/:111/:116.
- Unchanged: followup_scan, followup_send, FollowUpService, FollowUpEvaluator, StaffJobsGate, the training page and every test anchor the part re-points. Their lines are the same.

The one blocker is the release layer. 5.18.108 already built tests/fixtures/r108_revert.php for Part QF, and its R108_MARK is '5.18.108 … root docs/77 §'. So the draft's prescribed marker "5.18.108 (root docs/77 §…)" would make Part S's hunks read as Part QF's. Part S must join the shared 5.18.109 layer (r109_revert.php, already named by Part FW):
- r108_less built on r109_less;
- YB re-pointed to r109_less(root);
- r109_outside on the weakened copies that plant in Part S's files;
- a root-doc number of its own, since 77 is QF's and 78, 79 and 80 are XT, QP and FW.

Major findings:
- **Part XT and UB6.** Part XT's held() change at followup_send.php:177-193 falls in the very window (:178-207) the draft forbids so that UB6 (:208) keeps being caught. XBM5 (:413) and UB7 (FollowUpService:200) also need placement rules.
- **Part S depends on Part FW.** Gate 6 closes most enquiry follow-ups on the plugin's own "UCC" sentences: N-FW5 counts 318 escalated closings by the gate in 30 days, 308 of which FW's strip would let through. So Part S's reach and capacity depend on Part FW's FW-O2 strip.
- **The AI quotation is not excluded.** Part QF's quotation (the cq row, with a 72-hour YES window) is not a QuoteInPlay quotation, so the same-day reminder reaches a customer holding a "Reply YES" quotation. This is an owner question. QF64 already keeps the YES working after a follow-up row.

Minor findings:
- A YES or payment hand-over (needs_human) gets an approval-only same-day draft, which the draft must state.
- set_config needs Part S's keys, following QF's validation pattern.
- O3's daily-limit readings N-HL8 and N-HL9 were never recorded.
- §K H3's conditions and order.
- Part XT's effect on who the reminder reaches.
- The rollback note.
- Stale wording: "5.18.107's" prompt, "nine calls" (there are seven), and "the shape the owner chooses" (O3 already chose replace).

Part S adds no migration.

##### S-01 · conflict · blocker

- **Body:** §L 'the 5.18.108 release layer' (R4-HS1, R5-HS1; lines 2710-2740), §M 'Throughout' (2746-2747), the header (11-16, 'root docs/77')
- **At 3767406:** tests/fixtures/r108_revert.php:30 (R108_MARK), :35-96, :99-110, :268, :303; r107_revert.php:352-357; FX_defects.php:419; _lib.php:277-283; YB_boundary.php:7-40
- **Finding:** The draft plans a new release layer and puts a '5.18.108 (root docs/77 §…)' marker on every hunk. The layer it plans is tests/fixtures/r108_revert.php with R108_DECLARED, R108_HELD and R108_SETTINGS, r107_less() built on r108_less(), FX XB re-pointed to the r108-less root, and an r108_outside check.

  At 3767406 all of this already exists for Part QF:
  - r108_revert.php: R108_MARK = '#5\.18\.108[^\n]{0,40}root docs/77 §#u' at :30, R108_DECLARED at :35-96, R108_SETTINGS at :99-104, R108_HELD at :107-110, r108_less_build at :268, r108_planted_outside at :303.
  - R108_DECLARED already names lib/FollowUpPolicy.php, cron/followup_run.php, tools/followup_doctor.php and tools/set_config.php.
  - r107_less_build reads r108_less (r107_revert.php:352-357).
  - XB judges r108_less (FX_defects.php:419).
  - r108_outside is at quote_followup/_lib.php:277-283.

  What breaks if built as written:
  - A Part S hunk with the draft's marker matches R108_MARK, so the 5.18.108 layer would revert it as Part QF's.
  - YB, 5.18.108's own boundary (YB_boundary.php:7-40), judges $ctx->root directly against 771a3c1. YB01 would read every Part S file it does not declare (followup_scan, followup_send, FollowUpService, FollowUpEvaluator, the training page, the new test) as undeclared.
  - Root docs/77 is now Part QF's design. 78, 79 and 80 are XT, QP and FW.
- **Resolution:** Part S joins the shared 5.18.109 layer that Part FW already names (docs/80 §FW.3.8, tests/fixtures/r109_revert.php):
  - R109_BASE is 3767406.
  - R109_MARK is '5.18.109 … root docs/NN §', accepting each 5.18.109 part's root doc: 78 (XT), 80 (FW) and this draft's own new number, never 77.
  - R109_DECLARED gets an entry for every Part S file in the file list.
  - R109_SETTINGS gets followup_same_day_enabled and followup_first_hours.
  - R109_HELD covers lib/StaffJobsGate.php, lib/WaSendBudget.php and cron/master.php, for Part S's share.
  - r108_less_build reads r109_less(root) first, and r108_less_key hashes R109_DECLARED, as r107 does at :352-357.
  - YB is re-pointed to r109_less(root).
  - A 5.18.109 boundary section and an r109_outside check sit beside _lib.php:277-283.
  - The release also carries manifest 5.18.108 → 5.18.109, SAFETY.md and the version pins (R108_DECLARED :74-83 lists them).

  Every Part S hunk carries '5.18.109 (root docs/NN §F…)'. Re-word §L R4-HS1/R5-HS1 and §M from 5.18.108 to 5.18.109.

##### S-02 · interaction · major

- **Body:** §L R5-HS1 (lines 2726-2733: UB6, 'a 5.18.108 marker anywhere in :178-207 …'; '§F.3's hunk … at or below the window check (:227)')
- **At 3767406:** unchanged: followup_send.php :177, :208, :227-228, :413, :419-421; FollowUpService.php:200
- **Finding:** UB6 (tests/quote_followup/mutants_U.php:381-386) plants at cron/followup_send.php:208. That is exactly 31 lines below 5.18.107's marker at :177. UB6 is judged by U24 through r107_less → r108_less, and in 5.18.109 through r109_less as well.

  The draft's placement rule is written for Part S alone. But Part XT, in the same release, replaces exactly :177-193 with held() (docs/78 §XT.4.7 table, 'Follow-up send | R/cron/followup_send.php:177-193'). A 5.18.109 marker there makes r109_less put UB6's planted line back, and U24 stops catching it.

  Two more copies judged through the layered boundaries plant in Part S's files, and neither carries a 5.18.109 outside check:
  - XBM5 (mutants_FX.php:85-87) at followup_send.php:413, judged by XB;
  - UB7 (mutants_U.php:387-391) at lib/FollowUpService.php:200, judged by U24.
- **Resolution:** Decide this once for the release.

  Where Part S's hunks go:
  - followup_send.php: §F.3's sender hunk goes between the window check (:227-228) and :382, at least 31 lines above XBM5's :413, for example beside the ledger-mode block at :281-300. The recordSend change at :419-421 carries its marker in its own added lines; being below :413, it cannot mark XBM5.
  - FollowUpService.php: no Part S marker in :170-199. open() (:95-131) and recordSend() (:752-793) are clear of that range.

  The copies:
  - UB6, UB7 and XBM5 each get 'r109_outside', as XBM7 got 'r108_outside' (mutants_FX.php:93-95).
  - Part XT's hunk sits at least 31 lines above UB6's plant, or UB6 is moved, as 5.18.108 moved XBM7.

##### S-03 · interaction · major

- **Body:** §F.2, §F.4, §N 'For O3's daily limit' (R6-4, 2784-2787), §M M3, §P
- **At 3767406:** FollowUpPolicy.php:45-77 (threadText), :376-385 (gate 6); followup_run.php:40-42, :129-131; QuoteTaxLine.php:27; KitTaxNote.php:30-31; ConnectionQuote.php:44; EmailReplyPolicy.php:113
- **Finding:** Gate 6 (FollowUpPolicy::gate :376-385) closes a follow-up as escalated when any escalation word appears in the last 60 rows. At 3767406 the plugin's own fixed sentences say 'UCC':
  - QuoteTaxLine::TEXT (:27);
  - KitTaxNote::DEFAULT_NOTE (:30-31);
  - ConnectionQuote::DEFAULT_TAX_LINE (:44).

  'ucc' is on the escalation list (EmailReplyPolicy.php:113).

  5.18.108's own_len strip (threadText :45-77, called at followup_run.php:131) runs only when $qfOwnOnly = FeeProducts::fullOn() (:42), that is under connection_quote_full_enabled. That switch is off until Part FW's owner step 7 (docs/80 §FW.3.10).

  N-FW5 (docs/80) measured: 318 of 319 escalated closings in 30 days were by the gate, 313 of them on 'ucc'. With Part FW's both-modes strip (§FW.3.5; FW-O2 decided 'Yes, from the copy'), 308 would no longer escalate. FW itself notes that same-day reminders 'come back too'.

  So Part S's reach and cost depend on Part FW:
  - Without the strip, most same-day steps on a priced thread close as escalated before the model is asked.
  - With it, about 10 a day more reach the model, at 3 hours instead of 24.

  §F.4's capacity figures and §N's O3 reading predate both facts.
- **Resolution:** §F.2, §F.4 and §P state the dependency and the revived volume. §M builds Part S on top of FW's threadText change, or says that Part S's cases run with it.

  §N: the owner sets followup_daily_cap from N-HL8/N-HL9 plus N-FW5's 308 per 30 days, and checks that followup_run_limit at 2 per 600 s (288 a day) still covers it.

  §L S gains cases:
  - a thread holding the plugin's old tax sentence → a same-day evaluation, not an escalated close;
  - a customer's own 'refund' → still closed;
  - connection_quote_full_enabled on → the run builds its text through threadText($thread, true, $config), and the flag and the WAIT cap are unchanged.

##### S-04 · gap · major

- **Body:** §F.2 'Who it reaches', §P, §O O3/O14
- **At 3767406:** QuoteInPlay.php:106-130 (sentAfter, docblock), :79, :395; AiReplyWorker.php:2609, :2681-2684; QY_yes.php:265-283
- **Finding:** Part QF's own quotation is not a 'live quotation' for the follow-up scan.
  - The QF quotation is the cq row. AiReplyWorker::yesNewestCq (:2681-2684) reads it, and a YES counts for connection_quote_yes_hours (QF_YES_HOURS = 72, :2609).
  - QuoteInPlay reads only quote_tracker rows and stored uCRM quotation evidence. Its docblock says so: 'The assistant's own quotation row carries no QuoteSendEvidence event and no number, so it is never read as one' (QuoteInPlay.php:106-111).
  - So the scan's exclusion (followup_scan.php:86-100) and its backstop (:185-193) never exclude a phone that holds only the AI quotation.

  Under Part S, a customer whose full-layout quotation ends 'Reply YES' is evaluated about 3 hours later, inside the 72-hour YES window. With followup_auto_send on and an enquiry-level link, the reminder can send itself. The evaluator reads the whole quotation in its transcript (FollowUpEvaluator::buildPrompt :166-206).

  The YES path after a reminder is already built: QF64 (QY_yes.php:265-283) pins that an enquiry follow-up row (source followup, 'DishNet Plugin') does not close the YES window.
- **Resolution:** State this in §F.2 and §P, and ask the owner (open question 2).
  - If such conversations are skipped: the rule goes in the run, before the model call, keyed on the metadata QF itself reads (VoiceAck::metaHas('metadata','"cq":'), newest cq row younger than connection_quote_yes_hours). It is Uganda only, with a §L case and a weakened copy.
  - If they are not skipped: a §L case pins a YES after the same-day reminder → the hand-over on the cq row's key, as QF64 does.

##### S-05 · gap · minor

- **Body:** §F.2 (the S-02 bullet), §L 'Part E (S-02)', §P (last bullet)
- **At 3767406:** Handover.php:30; AiReplyWorker.php:2785-2792; FollowUpPolicy.php:177-180; followup_scan.php:112
- **Finding:** 5.18.108's YES and payment turns hand the chat over through escalateYes → Handover::escalate, which sets state 'needs_human' (Handover.php:30). escalateYes is at AiReplyWorker.php:2785-2792 and is reached from four paths.

  The scan opens follow-ups on needs_human chats, since it excludes only human_active (followup_scan.php:112). mayAutoSend refuses needs_human (FollowUpPolicy.php:177-180).

  So under Part S, such a chat gets an approval-only draft about 3 hours after the YES, and it uses one of followup_run_limit's model calls. This is the same pattern as S-02 for Part E, which the draft states. This case is not stated.
- **Resolution:** Add it to §F.2 beside S-02 and to §P. Add a §L case: a YES (and a payment claim) on a cq quotation, then the same-day step → a draft that never sends itself, counted against the run limit.

##### S-06 · moved · minor

- **Body:** §F.1 table and text; §F.2 (:379-390); line 746 (:41, :146-160)
- **At 3767406:** lib/FollowUpPolicy.php:85, :101, :156-158, :177-180, :190-204, :226, :275-282, :302-321, :376-385, :424-435, :436-452
- **Resolution:** Re-cite these lines. schedule() and the optional last schedule parameter go beside the constant and the three functions. Part S touches neither threadText (:35-77, which Part FW also changes) nor gate 6.

##### S-07 · moved · minor

- **Body:** §F.1 run row (R3-S1, R4-S2, RS-2), §F.5 (:175, :189-192)
- **At 3767406:** cron/followup_run.php:40-42 (QF), :91-92, :129-131, :140, :174, :179, :193-196, :209-221
- **Resolution:** The same-day flag goes on a line before :179. The WAIT cap goes at :193-196, and the §F.3 deferral inside the loop. Do not copy or edit QF's :40-42 or :129-131.

##### S-08 · moved · minor

- **Body:** §F.1 'tools/followup_doctor.php:88, :108 and :113'; §L 'the doctor'
- **At 3767406:** tools/followup_doctor.php:33-35 (QF), :91, :110-111, :116, :159-160 (QF)
- **Resolution:** Re-cite. The schedule comes from $config and $dataDir (:30-32). QF's two lines stay single.

##### S-09 · gap · minor

- **Body:** §F.6 settings; §K H3
- **At 3767406:** tools/set_config.php:123-137, :158-173, :572-601
- **Finding:** §F.6 lists the two keys but says nothing of tools/set_config.php, which 5.18.108 changed:
  - QF's keys sit at :158-173;
  - its validation blocks sit at :572-601, among them connection_quote_yes_hours 1–168, refused and never clamped (:586-592);
  - weakened copies MQF55 and MQF72 anchor at :577 and :594;
  - I3 (test_quote_company.php:1811-1817) judges set_config through r107_file → r108_less, and through r109_less in 5.18.109.
- **Resolution:** Declare followup_same_day_enabled (bool) and followup_first_hours (number: whole hours 1 to 12, default 3) in $FLAGS beside the followup_* keys (:123-137). Add a refusal block for followup_first_hours shaped like :586-592. List both keys in R109_SETTINGS. Leave QF's lines untouched.

##### S-10 · already-built · minor

- **Body:** §L release layer (R4-HS1, R5-HS1): 'r107_less() built on r108_less()', 'FX XB01–XB05 … re-pointed to the r108-less root', 'an r108_outside check'; §L QF64-relevant case
- **At 3767406:** r107_revert.php:352-357; FX_defects.php:419; _lib.php:277-283; r108_revert.php:303; QY_yes.php:265-283
- **Finding:** 5.18.108 built these layer pieces for Part QF:
  - r107_less_build on r108_less (r107_revert.php:352-357);
  - XB judging r108_less (FX_defects.php:419);
  - r108_outside (_lib.php:277-283, r108_revert.php:303).

  It also built the YES-window rule the reminder needs: an enquiry follow-up row does not close a live quotation's YES window (QF64, QY_yes.php:265-283).
- **Resolution:** Drop these as tasks. Restate them as the 5.18.109 layer's equivalents (S-01). Cite QF64 in §F.2.

##### S-11 · moved · minor

- **Body:** §L release-layer citations
- **At 3767406:** r107_revert.php:189-195, :250-270; FX_defects.php:411-536
- **Resolution:** Re-cite.

##### S-12 · stale-claim · minor

- **Body:** §L re-points: 'test_followup_cadence.php: nextDueAfterSend with three, nine calls'; §F.1 'replaces the constant's readers'
- **At 3767406:** tests/test_followup_cadence.php:43-81, :59
- **Finding:** test_followup_cadence.php has 7 calls of nextDueAfterSend with three arguments (:43, :51, :53, :61, :65, :68, :72). The name occurs 9 times, but two of those (:80-81) are a strpos needle. This was already so at 771a3c1.

  The same file reads FollowUpPolicy::SCHEDULE[1] and [2] directly (:59). So the constant must stay; schedule() cannot replace it.
- **Resolution:** Say 'seven calls with three arguments'. State that SCHEDULE (:101) stays and is schedule()'s default (R4-S4).

##### S-13 · stale-claim · minor

- **Body:** §L S 'The same-day line in the evaluator's prompt': 'the prompt is 5.18.107's byte for byte'
- **At 3767406:** lib/FollowUpEvaluator.php:36-40, :166-206, :238-240
- **Finding:** 5.18.108 did not change lib/FollowUpEvaluator.php. Its constructor is still :36-40, the clamp :238-240 and buildPrompt :166-206. The baseline for 'byte for byte' is now 3767406, whose evaluator prompt is the same text.
- **Resolution:** Re-word the baseline as 3767406's. The same-day line goes in 'WHERE THIS STANDS' (:179-188). The run's call at :179 is unchanged.

##### S-14 · stale-claim · minor

- **Body:** §F.1 'in the shape the owner chooses (decision O3)'; §L S 'the "add" shape' cases
- **At 3767406:** lib/FollowUpService.php:125
- **Finding:** O3 was answered on 3 Dec: replace, after 3 hours (§O). §F.1 still reads as undecided. §L still carries four cases for the 'add' shape and its max_attempts note (FollowUpService.php:125, unchanged).
- **Resolution:** Say 'replace, [1 => N, 2 => 72]', and either drop the 'add' shape and its cases or state why it is built while unused.

##### S-15 · gap · minor

- **Body:** §N 'For O3's daily limit' (R6-4); §O O3; §K H3; §F.4
- **At 3767406:** scripts/part-e-readings.php:420, :723, :760 (main branch)
- **Finding:** N-HL8 and N-HL9 are the readings O3's daily limit is to be set from (scripts/part-e-readings.php:723 and :760, on main). They were added on 5 Dec at 08:21 UTC (e603c05), after the 5 Dec reading was recorded at 07:53 (6213e9b), and no result of them is recorded anywhere.

  followup_daily_cap's new value is therefore still empty. The 3-per-number figure ('recorded live') predates 5.18.108's deploy.
- **Resolution:** Run N-HL1, N-HL8 and N-HL9 on the 5.18.108 server before the switch-on. The owner sets the value with N-FW5 added (S-03).

##### S-16 · gap · minor

- **Body:** §K H3
- **At 3767406:** cron/followup_scan.php:85-112
- **Finding:** 'Check it under the same conditions as H1' names Part H's gates (6b, 6c, 8, 11, 13). Part S's check needs its own:
  - not human_active (followup_scan.php:112), status active (:111);
  - not a salesperson's line (OwnedNumberHold);
  - not on the staff, assistant-off or XT-tag lists;
  - no live tracked quotation (Part K);
  - no AI quotation in its YES window, if S-04 decides so;
  - quiet at least followup_first_hours inside 08:00–20:00;
  - no escalation word typed by the customer.

  H3's place among Part FW's owner steps 1–9 (docs/80 §FW.3.10, step 7 the QF switches) and Part XT's (docs/78 §XT.4.14) is also unstated.
- **Resolution:** Write Part S's own check conditions. Put H3 after FW's steps 1–6. State whether H3 comes before or after FW step 7 (the QF switches).

##### S-17 · interaction · minor

- **Body:** §F.2 'Who it reaches'; §P 'reaches only chats no colleague has ever answered'
- **At 3767406:** cron/followup_scan.php:85; cron/followup_send.php:177-193
- **Finding:** Part XT (docs/78 §XT.4.7) keeps follow-ups away from a client tagged 'No Auto Reply' in two places:
  - the scan, a second NOT EXISTS at followup_scan.php:85;
  - the sender, held() at followup_send.php:177-193.

  So the same-day reminder does not reach a tagged client either. Part FW's stage A tag count keeps revived follow-ups away from tagged clients before XT's owner steps.
- **Resolution:** Add Part XT's tag to §F.2 and §P beside the salesperson lines and Part X.

##### S-18 · interaction · minor

- **Body:** §L/§M (shared files); Part FW §FW.3.5, §FW.3.9
- **At 3767406:** lib/FollowUpPolicy.php:45-77; cron/followup_run.php:131; tools/followup_doctor.php:160
- **Finding:** Part FW changes threadText in lib/FollowUpPolicy.php (a both-modes strip on Uganda), and with it possibly the threadText call in followup_run.php:131 and followup_doctor.php:160, which QF59 pins. Part XT changes followup_scan.php:85 and followup_send.php:177-193. Part S changes other lines of the same five files. All three share one R109 layer.

  Part FW's A10/R16 prompt check compares promptPreview(), not the evaluator's prompt (FollowUpEvaluator::buildPrompt → getReply(…, 'override')). So Part S's same-day line needs no declared sentence replacement there.
- **Resolution:** Build the three parts' hunks in these files in one order, recorded in §M. Each hunk carries its own part's 5.18.109 marker.

##### S-19 · gap · minor

- **Body:** §F.1 (training page and owner's report); release rollback (docs/80 §FW.3.9)
- **At 3767406:** scripts/enquiry-followup-report.php:290 (main only)
- **Finding:** The owner's report, scripts/enquiry-followup-report.php, is in neither release tree (771a3c1, 3767406). It lives on main only, last changed by 8d4d52e on 15 Nov. Its '-24 hours' is at :290, inside the cited :290-325.

  The 5.18.109 rollback to 5.18.108 lists what comes back (docs/80 §FW.3.9) but says nothing of Part S. After a rollback, open rows with a same-day due_at stay open, and 5.18.108's run judges them as due.
- **Resolution:** State that the report is changed on main, not in the release. Add Part S to the rollback's list: nothing to undo; rows already opened under the same-day schedule are judged as due; followup_same_day_enabled is ignored by 5.18.108.

##### S-20 · moved · minor

- **Body:** §F.1, §F.2, §F.5, §L re-points (every other citation)
- **At 3767406:** —
- **Resolution:** Keep these citations.

#### R.3.N Part N (body §G)

**Summary of the re-map.**

I re-mapped Part N from 771a3c1 to 3767406 by reading both trees with git show and the QF diff. Most of what Part N builds on is unchanged and has only moved, because 5.18.108 left AiLeadService, LeadMatcher, DishNetTools, ClientSearchIndex, WaInbound, ShopBotPayload, HumanTakeover, ConversationService, evo_webhook, InboundMailWorker, EmailReplyPolicy and cron/inbound_mail untouched. Nothing of Part N is built at 3767406: there is no lead_ask leaf, no lead_ask_at column, no lead_ask_* setting, no quotation_placed field, no v11 script and no bot_custom_instructions_web. Migration 092 is still the last, so 093 is free.

Part QF did build the reading side of Part N's interface:
- condition 7 of the YES check already treats a reply row whose metadata carries `lead_ask: true` as asking a question (W:2728);
- QF66b tests that on a planted row, and the weakened copy MQF42 checks the test catches its removal.

Part N must now supply the writer that QF expects (QF §QF.6.1, §QF.12).

What 5.18.108 changes for Part N:
1. **Order of steps before the model.** QF's YES and payment check now sits between buildContext and askBrain (W:331-335). QF's design puts it after captureContact() and before Part N's strict item-3 re-check, so §G.2's "one order" must include it.
2. **A YES or payment turn's fixed reply** never passes the guard. Item 9 must exclude it, or the name-and-email question would be appended to "A colleague will prepare your quotation…".
3. **replyMeta** (W:2815-2832) is QF's function and must gain `lead_ask`. It returns the old string form while the full layout is off, and it returns early on a YES or payment turn's row.
4. **The body-suffix fallback** QF reserved for Part N cannot fire as the reader stands. The YES check's question test selects only rows carrying own_len.
5. **The QUOTATION paragraph** where N-6's email-quotation exclusion goes is now three sentence variants. Four test anchors bind it: CQM9, CQM10, QF31 and QP_PREC. Part FW also edits it.
6. **The follow-up scan** reads only own_len under the full layout, so §G.4's reason for refusing an escalation word in lead_ask_text holds only with the full layout off. The refusal stays.
7. **Stale release references:**
   - §G.3.2 and §G.4 still name 5.18.108 for the v11 script and the rollback;
   - the "5.18.108 (root docs/77 §…)" marker and `tests/fixtures/r108_revert.php` that §L prescribes now belong to Part QF. Part N needs a 5.18.109 layer, and the YB boundary must judge an r109-less root, because R108_HELD holds `migrations/` byte for byte.
8. **One owner question.** After a YES hand-over (and while a YES window is open), Part N's O12 (a) question can still be appended on a later model turn. That repeats what the salesperson is told to do.

Where Part N meets the other 5.18.109 parts:
- **Part FW:** the A10/R16 prompt check applies each part's declared sentence replacements; Part N declares none. FW also edits the same QUOTATION wording, and adds a second strip to threadText.
- **Part XT:** the tag is held before buildContext, so Part N never runs for a tagged number. XT's migration is 094 only if 093 carries `wa_price_hi` (and `lead_ask_at`).

##### N-01 · moved · minor

- **Body:** §G.1 Burst merge (W:315)
- **At 3767406:** workers/AiReplyWorker.php:318
- **Resolution:** Cite W:318. The count still reads inbound rows only; QF's YES check reads the same gathered message (QF §QF.6.9).

##### N-02 · moved · minor

- **Body:** §G.2 N-1 (W:701); §L 'the merge in the worker'
- **At 3767406:** workers/AiReplyWorker.php:732, :758
- **Resolution:** W:701 becomes W:732 (`$ctx['turn']['quotation_offer'] = true`); the sales pass-through is W:758. Re-point the weakened copy that 'keeps W:701's assignment' to W:732.

##### N-03 · moved · minor

- **Body:** §G.2 N-1 (lib/BrainContext.php:102, :268-271)
- **At 3767406:** lib/BrainContext.php:106, :283-285
- **Resolution:** CONTRACT['turn'] is at :106 and build()'s leaf at :283-285. The contract becomes ['quotation_offer','lead_ask'], each leaf carried on its own and only as a true boolean.

##### N-04 · stale-claim · minor

- **Body:** §G.2 N-1 (code comment the build replaces)
- **At 3767406:** lib/BrainContext.php:103-105
- **Finding:** The CONTRACT comment says "5.18.108's Part N adds lead_ask (docs/77 §G.2)". At 3767406 that is wrong twice: Part N ships in 5.18.109, and root docs/77 is now Part QF's design.
- **Resolution:** Reword it in the build to name 5.18.109 and this document's future root number.

##### N-05 · moved · minor

- **Body:** §G.2 item 2 (the contract path W:263, :570)
- **At 3767406:** workers/AiReplyWorker.php:266, :601
- **Resolution:** Cite W:266 and W:601. buildContext starts at W:519; identity is at W:542-553 and linkToCrm at W:571-577.

##### N-06 · moved · minor

- **Body:** §G.2 item 7 (W:2411); §G.3.5 N-6 (W:2402-2434)
- **At 3767406:** workers/AiReplyWorker.php:2490-2522, :2499, :2502-2513
- **Resolution:** Cite W:2499 for item 7 and W:2490-2522 for the offer flag (the marker's docblock is at W:2526-2537). State that a fee-refused offer turn is item 9's builder-refusal case. QF's own condition 3 reads the same field at W:2650.

##### N-07 · moved · minor

- **Body:** §G.2 item 8 (W:960-962, N-8)
- **At 3767406:** workers/AiReplyWorker.php:1002-1012
- **Resolution:** Set the new `$ai['quotation_placed'] = true` inside `if ($quoteBlock !== null)` at W:1010-1012, only when `$quoteBlock !== \ConnectionQuote::COLLEAGUE_LINE`, beside QF's cq lines and without touching them. Keep it as its own field.

##### N-08 · moved · minor

- **Body:** §G.2 item 10 and §G.3.5 (W:412-460)
- **At 3767406:** workers/AiReplyWorker.php:434-482
- **Resolution:** Cite W:434-482 (the emit is at W:474). The post-send hand-over is at W:498-505 and Part K's post-send alert at W:487.

##### N-09 · conflict · minor

- **Body:** §G.3.3 (F-7 W:350-354; the may-have-been-sent branch W:356-365)
- **At 3767406:** workers/AiReplyWorker.php:357-363, :364-370, :371-388
- **Finding:** QF inserted YES and payment branches into both send paths. On an opt-out, a cq_yes opt-out branch (W:357-363) now runs before F-7 (W:364-370). Inside `if (!$send['ok'])` (W:371-388), a cq_yes sub-branch (W:376-381) returns before the generic escalate (W:382-384). The `mayHaveBeenSent(...) && $this->noResendAfterDoubt()` line is anchored by the weakened copy at tests/test_notify_evo_retry.php:267.
- **Resolution:** Write lead_ask_at in its own try/catch, after QF's cq_yes sub-branch and before the generic escalate. The line at W:375 stays byte for byte. Neither opt-out branch writes it. A YES turn never carries the question (N-11), so QF's branches need no change.

##### N-10 · conflict · major

- **Body:** §G.2 'One order' (NL-R8) and N-3/N-4: Part E → Part U's recompute → captureContact() → strict item 3 → askBrain (W:328)
- **At 3767406:** workers/AiReplyWorker.php:321-335
- **Finding:** At 3767406, QF's payment and YES check runs between the voice re-check and the model: `$ai = $this->quotationYesTurn(...)` at W:334, then `if ($ai === null) $ai = $this->askBrain($context);` at W:335. QF §QF.6.2 and §QF.12 require it after captureContact() and before the strict item-3 re-check (QF58, QF71 and MQF27 were moved to 5.18.109). §G.2's order omits it, and the strict re-check must run only when the YES check answers null. That splits QF's two-line pair. MQF15 (mutants_QF.php:45-47) anchors the exact W:334 line.
- **Resolution:** Restate the order: Part E → Part U's recompute → captureContact() → QF's YES check (W:334, kept byte for byte) → only if it returns null: strict item 3 (drop lead_ask, rebuild) → askBrain. Carry QF58, QF71 and MQF27, and add a case where a YES turn skips the strict re-check.

##### N-11 · gap · major

- **Body:** §G.2 item 9 and §G.3.1 (the append after the guard)
- **At 3767406:** workers/AiReplyWorker.php:334, :2633-2678, :2819-2822
- **Finding:** turn.lead_ask is set in buildContext (items 1-7b), before QF's check. A YES or payment turn returns fixed text with `cq_yes`, `escalate` false and own_len 0, and never passes guardReply or quotedTurn. If the question is appended in handle() before sendText, item 9 as written lets it through. The customer would then get 'Thank you! A colleague will prepare your quotation… may I have your full name and email address?', lead_ask_at would be used up, and escalateYes would follow. replyMeta's cq_yes branch returns early (W:2819-2822), so no lead_ask would be recorded either.
- **Resolution:** Item 9 adds: the turn is not a QF YES or payment turn (`is_array($ai['cq_yes'] ?? null)`). Add a case where a YES turn at Part N's count with items 1-7b holding gets no question and leaves lead_ask_at empty, plus a weakened copy without the clause.

##### N-12 · gap · major

- **Body:** §G.3.1/§G.3.3 (what is recorded when the question is appended)
- **At 3767406:** workers/AiReplyWorker.php:403-416, :2815-2832
- **Finding:** QF §QF.6.1 says that on any reply row where Part N appends its question, the worker adds `"lead_ask": true` to the same metadata array; condition 7 reads it. The writer belongs in replyMeta (W:2815-2832), which is QF's function. replyMeta returns `json_encode(['channel'=>…])` (the 5.18.107 string) whenever qfFullOn() is false, and returns early for cq_yes. §G only writes the lead_ask_at column.
- **Resolution:** State both records: the lead_ask_at column (items 5 and 3) and `lead_ask: true` in the row's metadata. Add the field in replyMeta after the own_len and cq lines, only when the question was actually appended (pass e.g. `$ai['lead_ask_appended']`). Decide the form when the full layout is off: either record it only under the full layout, where condition 7 can apply, keeping 5.18.108's string form byte for byte; or switch that row to the array form (which changes 5.18.108's promise). The appended question stays outside own_len, which replyMeta keeps because `strpos($reply, $own) === 0` still holds.

##### N-13 · already-built · minor

- **Body:** §G.3.1 (Part N's question as seen by QF)
- **At 3767406:** workers/AiReplyWorker.php:2716-2731, :2728
- **Finding:** 5.18.108 built the reader: `yesModelAsked()` treats the newest model reply since the quotation as asking a question when its metadata has `lead_ask` (W:2728). QF66b (QY_yes.php:299-309) tests this on a planted row, and MQF42 (mutants_QF.php:111-113) checks the test catches its removal.
- **Resolution:** Reuse it unchanged. Extend QF66b through the real worker: a quotation, then a later model turn with Part N's question appended. 'Sure' goes to the model with no :yes: alert, and 'YES 1' is then handled. Keep MQF42's anchor line unique.

##### N-14 · gap · major

- **Body:** §G.3 with QF §QF.6.3 condition 7 and §QF.12 ('The body-suffix fallback for lead_ask_text waits for Part N')
- **At 3767406:** workers/AiReplyWorker.php:2716-2731
- **Finding:** QF designed a fallback: a row whose body ends with the configured lead_ask_text, or either O12 default, counts as asking. It is not built. yesModelAsked's SELECT keeps only rows whose metadata has `"own_len":` (W:2718-2719), and own_len is written only under the full layout. A row stored with the full layout off (string form, no own_len) is never read. That happens if the switch is turned off and on again inside the 72-hour window. So QF66b's planned third control ('a row in the old string form that ends with the configured lead_ask_text → Sure → the model', QF doc :1559) fails against today's reader.
- **Resolution:** Decide the fallback's reach. Either widen the SELECT to rows carrying own_len OR whose body ends with lead_ask_text or an O12 default, with that row then counting as asking; or limit the fallback to own_len rows that lack lead_ask, and redefine the control. Build the fallback in yesModelAsked without duplicating MQF42's anchored line. Add a weakened copy for the fallback.

##### N-15 · conflict · major

- **Body:** §G.3.5 N-6/NL-R3 (the QUOTATION line excludes 'a quotation to be sent to an email address', with its own precedence sentence, only while lead_ask_enabled is on and only on WhatsApp)
- **At 3767406:** lib/DishNetAiBrain.php:643-660, :650-653, :657-659
- **Finding:** 5.18.108 rebuilt the QUOTATION paragraph. `$qfSentence` (:650-653) picks 5.18.107's sentence, QF_QUOTATION_WA (with YES, payment and how-to-pay escalations) or QF_QUOTATION_WEB. These tests bind it:
  - CQM9 anchors :645-646;
  - CQM10 anchors :657-659;
  - QF31 requires '…the closing question. When the customer later' to be contiguous with the full layout off, and QP_PREC to occur exactly once;
  - QF31b pins the website prompt to 5.18.107's bytes with both switches off.
  Part FW (docs/80 §FW.3.3) also edits the full layout's QUOTATION wording and channelRules in 5.18.109.
- **Resolution:** Put the exclusion in the trigger clause (:654-655), outside `$qfSentence`, so one insertion covers the 5.18.107 sentence and QF_QUOTATION_WA. Gate it on lead_ask_enabled and `$transport !== 'web'` (an e-mail draft never gets the offer, :694-699). Keep its precedence sentence different from QP_PREC, and leave CQM9's and CQM10's lines untouched. Coordinate the order of edits with Part FW. Test both layouts.

##### N-16 · stale-claim · minor

- **Body:** §G.3.5 ('so 5.18.107's Part Q prompt is unchanged at the deploy'); §L N-6 case ('with lead_ask_enabled off → 5.18.107's Part Q prompt byte for byte')
- **At 3767406:** lib/DishNetAiBrain.php:650-653, :1072-1082
- **Finding:** The deployed prompt is 5.18.108's. With connection_quote_full_enabled on, its QUOTATION sentence differs (QF_QUOTATION_WA/WEB), it carries the FEES list and money-rule sentence when the data has fees, and the role line differs.
- **Resolution:** Say '5.18.108's prompt, byte for byte'. Pin it with lead_ask_enabled off and on, under connection_quote_full_enabled off and on, on WhatsApp and on the website (NL-X8 extended to QF_QUOTATION_WEB).

##### N-17 · moved · minor

- **Body:** §G.2 item 1 and §G.3.2 (DishNetAiBrain :272, :261-272, :645-646, :638-646, :500-506; the both-paths helper §E.2.1)
- **At 3767406:** lib/DishNetAiBrain.php:267-279, :510-513, :643-660, :1225-1234, :1370-1373
- **Resolution:** Re-cite:
  - the settings text comes last: :279;
  - the custom append and override: :267-279;
  - the precedence sentence: :657-659;
  - the QUOTATION line: :643-660;
  - the prospect rule that hands an emailed quotation to a person: :510-513;
  - the both-paths helper beside quotedRules: :262 and :785, with nonNegotiable at :776-786;
  - item 1's predicate mirrors prospectRules :463-469, qualification :1225-1234 and leadCapture :1370-1373.

##### N-18 · moved · minor

- **Body:** §G.3.2 NL-Y8/O16 and §G.3.5 NL-X8 (web_chat.php :76, :270, :405)
- **At 3767406:** web_chat.php:420
- **Resolution:** Cite web_chat.php:420 for the offer leaf. :76 and :270 hold.

##### N-19 · stale-claim · major

- **Body:** §G.3.2 (v11 'refuses unless the installed plugin is 5.18.108'); §G.4 ('The 5.18.108 rollback restores v10 first')
- **At 3767406:** —
- **Finding:** 5.18.108 is Part QF alone and is deployed; Part N ships in 5.18.109. A v11 script written as specified would refuse on 5.18.109, or run on a 5.18.108 install that has no Part N. Part QF also requires v11 to keep v10's QUOTATIONS deferral to the block (QF doc :1136). The deploy readings still show the saved text as v10 (fb5bf654…; docs/07 :17753, :17844).
- **Resolution:** Make v11 refuse unless the installed plugin is 5.18.109 and lead_ask_enabled is on. The 5.18.109 rollback (to 3767406) runs the v10-restore first. State that v11 removes only the NAME AND EMAIL paragraph, so the QUOTATIONS deferral stays. The 're-insert gives V10 byte for byte' check proves it. Re-read the sha256 before the build.

##### N-20 · stale-claim · minor

- **Body:** §G.4 lead_ask_text ('It is appended to a stored reply that the follow-up gate scans')
- **At 3767406:** lib/FollowUpPolicy.php:45-76; cron/followup_run.php:40-42, :131; tools/followup_doctor.php:160
- **Finding:** Since 5.18.108, cron/followup_run.php:131 and tools/followup_doctor.php:160 build the scan through FollowUpPolicy::threadText (:45-76). Under the full layout it reads only an assistant row's own_len prefix, so the appended question is not scanned. With the full layout off, or off Uganda, the whole body still is. Part FW adds a second, both-modes strip of the plugin's fixed sentences on outbound rows.
- **Resolution:** Keep the set_config refusal and the stored-value fallback, and give the reason as 'with the full layout off'. Part N need not join FW's strip list: a refused text cannot escalate, and the O12 defaults are pinned clean (NL-X7).

##### N-21 · already-built · minor

- **Body:** §G.4 ('refused by set_config when scanForEscalation matches … falls back to the built-in text, as H-08 does')
- **At 3767406:** workers/AiReplyWorker.php:2743-2754; tools/set_config.php:572-603
- **Finding:** Part H's H-08 is not built, but QF built the same pattern. yesReplyText (W:2743-2754) sends the built-in text, with one log line, when the setting holds a digit or an escalation word. set_config refuses a YES reply that scanForEscalation matches (:590-601).
- **Resolution:** Cite QF's two places as the precedent, or Part H's H-08 if it is built first in 5.18.109. Put lead_ask_text's refusal beside QF's block (:572-601), before `$warn = [];` (:603).

##### N-22 · gap · minor

- **Body:** §G.4 (lead_ask_enabled 'needs' three things; 'the settings tool … report all three'; lead_ask_after)
- **At 3767406:** tools/set_config.php:47-51, :158-174, :572-603
- **Finding:** set_config has the lead switches at :47-51 and QF's keys at :158-174. QF also introduced 'Not yet …' refusals for its switches' order (:574-585) and a whole-hours check for a 'number' key (:586-592). §G.4 says 'report', and gives no validation for lead_ask_after.
- **Resolution:** Add the three keys to $FLAGS. Validate lead_ask_after as a positive whole number, the way connection_quote_yes_hours is validated. Say whether a missing prerequisite (ai_lead_capture, ai_qualification, override mode with custom text) is reported or refused, and test it.

##### N-23 · gap · minor

- **Body:** §G.2 item 9 and §G.3.3 (where the post-guard check and the lead_ask_at write sit in handle())
- **At 3767406:** workers/AiReplyWorker.php:498-505
- **Finding:** tests/test_handover_message.php:134-141 binds to the first `if (!empty($ai['escalate']))` in AiReplyWorker, today only at W:498, and expects the escalate(…, true) within 600 characters. QF's carried MQF50 guards the same window.
- **Resolution:** Do not spell item 9's escalate test as `if (!empty($ai['escalate']))` anywhere before W:498; use another form or a helper. Place the lead_ask_at write, for example right after storeMessage (W:403-416), never between W:498 and its escalate call.

##### N-24 · gap · minor

- **Body:** §G.2 N-4 (strict item 3 fails → 'drops turn.lead_ask and builds the context again')
- **At 3767406:** workers/AiReplyWorker.php:519-760, :897-916, :2507-2513
- **Finding:** Since 5.18.108, buildContext also runs:
  - FeeProducts::split inside loadCatalogue (W:897-916);
  - connectionQuoteOffer, whose fee-refusal branch logs and calls feeRefusalAlert (W:2507-2513);
  - Part K's lookup.
  A second buildContext repeats all of these, plus the uCRM identity reads, beginTurn and linkToCrm.
- **Resolution:** Prefer dropping the leaf from the context already built (`unset($context['turn']['lead_ask'])`, and the leaf array when it is empty) rather than calling buildContext again. Otherwise state the repeated reads and log line; the alert is deduped by its 1440-minute key.

##### N-25 · interaction · major

- **Body:** §G.2 items 7 and 7b; §G.3.1 and §O O12 (a)
- **At 3767406:** lib/HumanTakeover.php:38-43, :124-167; workers/AiReplyWorker.php:2633-2678
- **Finding:** After a QF YES or payment hand-over, the customer has been told 'A colleague will prepare your quotation … and send it to you on WhatsApp shortly', and staff are told to make the uCRM quotation. The conversation is then needs_human, which does not pause the assistant. Item 7b blocks only team_message, inbox_reply and handset_media, never `escalated` (HumanTakeover::judge, :124-167). Item 7 reads only Part K's quotedAnswer, which the AI's own quotation never sets. So a later model turn can append 'So we can send you a written quotation, may I have your full name and email address?'. QF §QF.6.9 also accepted the question while the YES window is open. The question then sits next to a quotation that already ends with 'Reply YES'.
- **Resolution:** Put it to the owner (see the open questions). If the question is to be held, add an item 7c: no reply row of this conversation carries `cq_yes`, read with VoiceAck::metaHas('metadata','"cq_yes":'), and optionally no cq row inside connection_quote_yes_hours. Add cases and a weakened copy.

##### N-26 · gap · minor

- **Body:** §G.3.4 (the answer is recorded through <<LEAD>>); §P
- **At 3767406:** workers/AiReplyWorker.php:2641-2669
- **Finding:** QF's payment check (PaymentClaim) needs only conditions 1-6, not condition 7. A reply to Part N's question that also states a payment (for example 'I have paid, John, j@x') gets the fixed payment reply and a hand-over, with no model call. So the name and email in it are not captured as a LEAD.
- **Resolution:** Record it in §P as a known limit. The salesperson asks for the name and email, as QF §QF.6.9 says for the YES turn.

##### N-27 · stale-claim · blocker

- **Body:** §L 'the 5.18.108 release layer' (R4-HS1, R5-HS1) and §M 'Throughout', as they bind every Part N hunk
- **At 3767406:** tests/fixtures/r108_revert.php:27-104; tests/quote_followup/YB_boundary.php:7-40
- **Finding:** At 3767406 this layer exists for Part QF. tests/fixtures/r108_revert.php defines R108_BASE 771a3c1, R108_MARK '5\.18\.108…root docs/77 §', R108_DECLARED, R108_HELD and R108_SETTINGS. YB_boundary.php judges `$ctx->root` directly, and FX XB01-XB05 judge r108_less(); tests/quote_followup/_lib.php has r108_outside.
  Following §L as written fails in two ways:
  - a Part N hunk marked '5.18.108 (root docs/77 §…)' would be attributed to 5.18.108 and reverted against 771a3c1;
  - YB would fail on Part N's new migration (R108_HELD holds `migrations/` byte for byte) and on its hunks in the QF-declared files AiReplyWorker.php, BrainContext.php, DishNetAiBrain.php and tools/set_config.php.
  Root docs/77 is now Part QF's design.
- **Resolution:** Name a 5.18.109 layer:
  - tests/fixtures/r109_revert.php with base 3767406, its own R109_MARK naming this document's future root number, and R109_DECLARED/HELD/SETTINGS (lead_ask_enabled, lead_ask_after, lead_ask_text, bot_custom_instructions_web);
  - r108_less built on r109_less;
  - YB and FX XB01-XB05 judging the r109-less root;
  - an r109_outside check;
  - manifest.json and SAFETY.md set to 5.18.109.

##### N-28 · interaction · minor

- **Body:** Part FW (docs/80 §FW.3.9, A10/R16 prompt check)
- **At 3767406:** —
- **Finding:** The 5.18.109 deploy compares HMACs of promptPreview() over 12 fixed conversations, with every switch as found, after applying each part's declared sentence replacements. Each replacement must occur exactly once in each declared case. Part N's prompt changes depend on turn.lead_ask (needs lead_ask_enabled, off at the deploy), N-6's exclusion (lead_ask_enabled), and bot_custom_instructions_web (absent until v11).
- **Resolution:** State that Part N declares no replacements, and add a case showing its prompt is 5.18.108's with lead_ask_enabled off and the web addition unset.

##### N-29 · interaction · minor

- **Body:** Part XT (docs/78); §K H2; migration 093
- **At 3767406:** workers/AiReplyWorker.php:247
- **Finding:** XT reads its tag list wherever Part X's list is read, including noAiHolds at W:247. That comes before buildContext, so a tagged number never reaches Part N's leaf, captureContact, QF's check or the question. XT takes migration 094 'if Part H's wa_price_hi is 093' (docs/78:251); 093 also carries Part N's lead_ask_at.
- **Resolution:** In §K H2, the test number must also not carry the No Auto Reply tag. Keep lead_ask_at in 093 whatever happens to Part H, so XT's 094 stands.

##### N-30 · gap · minor

- **Body:** §K H2; §N ('added for N and L', 'shared with docs/76 §N')
- **At 3767406:** —
- **Finding:** 5.18.108 added switches whose state changes Part N's outcome: the metadata form and condition 7 (connection_quote_full_enabled), and the QUOTATION wording (both QF switches). Both are off since 18 Dec, and their switch-on moved to Part FW's owner steps. The §N values were read on 5 Dec.
- **Resolution:** §N:
  - read quote_fees_enabled and connection_quote_full_enabled;
  - re-read the settings text's sha256 (still v10?) and bot_instructions_mode after FW's owner steps (fw-wording.sh writes the three tax keys, not bot_custom_instructions).
  §K H2:
  - note the full layout's state;
  - the check message must not be a YES or payment message inside a YES window;
  - Part N's steps are printed by the 5.18.109 --after-only under Part N's name (FW §FW.3.9).

##### N-31 · moved · minor

- **Body:** §L re-point 'tests/test_brain_context.php:92 and :94'
- **At 3767406:** tests/test_brain_context.php:92, :94
- **Resolution:** Re-point :92 and :94 deliberately, as planned; the line numbers are the same.

##### N-32 · moved · minor

- **Body:** §G.1-§G.2 citations in unchanged files (WaInbound.php:183-199, ShopBotPayload.php:122-160, DishNetTools.php:129-135, ClientSearchIndex.php:93, AiLeadService.php:149-152/:301/:365-387, LeadMatcher.php:24/:40-46/:45, evo_webhook.php:187-193, ConversationService.php:246-249, cron/inbound_mail.php:67, InboundMailWorker.php:254-258)
- **At 3767406:** —
- **Resolution:** The citations hold as they stand.

##### N-33 · moved · minor

- **Body:** Header (migration 093 for wa_conversations.lead_ask_at); §L T-A (tests/test_bank_store.php:289-290)
- **At 3767406:** migrations/092_wa_no_ai.sql; tests/test_bank_store.php:289-290
- **Resolution:** 093 is free. T-A's re-point stands at the same lines.

##### N-34 · gap · minor

- **Body:** §L 'N and L' re-map cases
- **At 3767406:** —
- **Finding:** QF moved the cases that need Part N or Part L to 5.18.109: QF58, QF71 (the YES message creates the number-only lead at Part N's count; the control is one message below), MQF27 (the YES check placed before captureContact) and MQF50. QF66b's two controls through the real path are also pending (QF doc :1556-1559).
- **Resolution:** List them in §L with Part N's cases. QF71 and MQF27 are joint with Part L, and QF66b's end-to-end case runs with Part N's real append and lead_ask record.

#### R.3.L Part L (body §H)

**Summary of the re-map.**

Nothing Part L wants exists at 3767406. No number_only, alertable_at, created_at_utc, crm_created_by_plugin, leadSource, lead_contact_enabled, ai_identified_lead, LEADSYNC, ai_crm_lead_sync_since or captureContact appears anywhere in the plugin. 5.18.108 left almost every file Part L builds on byte for byte: UcrmLeadSync, AiLeadService, CrmApiClient, SqliteStore, KycService, NotificationService, QuoteTracker, sales_followup(_report), the two lead crons, tabs/sales/leads.php, post_leads, post_sync, LeadMatcher, DishNetTools, QuotationService, CustomerEmails, ConversationService, InboundMailWorker, and every lead test. Their citations hold line for line.

The files 5.18.108 did change, and where Part L's lines moved:
- workers/AiReplyWorker.php: W:452→474, W:520→551, W:538-544→569-575, askBrain W:328→335, the contract build :706→737.
- webhook.php, +56 lines before client.add: :863-987→:919-1043, :650-664→:706-720, :2440-2446→:2496-2502, the 5.18.105 marker :954→:1010.
- lib/BrainContext.php :168-169→:172-173.
- lib/DishNetAiBrain.php :1634→:1676 and :417→:424.
- lib/FollowUpPolicy.php :41→:85 and :146-160→:190-204.
- cron/followup_run.php :170→:174.
- tools/set_config.php :642-670→:700-728 and :673→:731.
- tests/test_quote_summary.php M control :511-524→:671-695.

Conflicts with Part QF:
- **The YES/payment turn (major).** 5.18.108 put quotationYesTurn() directly before askBrain (W:334-335). "After Part E's check, before askBrain" no longer says whether a YES or payment turn creates a number-only lead and queues its uCRM sync. This needs an order decision, and the owner should answer whether such a turn files a lead.
- **The release layer (blocker).** The draft's "5.18.108 release layer" (r108_revert.php, R108_DECLARED, the marker "5.18.108 (root docs/77 §…)") now exists as Part QF's, and its marker pattern R108_MARK would claim Part L's hunks. Part L needs a 5.18.109 layer against 3767406 and its own root docs number.
- **The M control (major).** test_quote_summary's M control already reads the planted copy through the r108 layer, but only after r105_planted_outside (:678). Item 11's skip near the 5.18.105 marker at :1010 needs the r109 layer before :678.

Wrong statements and gaps:
- **The empty-name change in BrainContext::build() (major).** The draft says no other context changes. That is false: InboundMailWorker can pass an empty name, on South Sudan too.
- **The readings (major).** The N-HL readings for L were written on 5 Dec, but no result is recorded anywhere: N-HL4, N-HL10, N-HL11 and identity_enabled. NL-Z4 depends on them.
- **The rollback (major).** Part L has no rollback statement. Part FW's deploy rule requires one: say what comes back on 5.18.108, and switch the sync off first.

Where Part L meets the other 5.18.109 parts:
- Part XT: in client.add and client.edit, its retry list, and migration 094.
- Part FW: set_config, the deploy's owner steps and rollback, and A10/R16, which needs no Part L replacement.

QF features with no effect on Part L: FeeProducts, the archived-plan rule, own_len/threadText, escalateYes's key, and the full layout's reply metadata. The one exception is escalateYes's hand-over text, which meets item 12's "Customer" client: a minor note to staff.

##### L109-C1 · conflict · major

- **Body:** §H item 1 'Where: after Part E's check and before askBrain (§G.2)'; §G.2 'One order (NL-R8)'; §H item 1 'Its sync (NL-R10)'
- **At 3767406:** workers/AiReplyWorker.php:326-335 — 5.18.108 marker :331-333, $ai = $this->quotationYesTurn(...) :334, if ($ai === null) $ai = $this->askBrain($context) :335; quotationYesTurn :2633-2679 (fixed reply, cq_yes, escalate false, no 'lead'); hand-over after the send :489-496
- **Finding:** 5.18.108 put Part QF's payment and YES check directly before askBrain. On Uganda with connection_quote_full_enabled on, a typed turn that answers the assistant's quotation (QuoteYes) or claims a payment (PaymentClaim) never reaches the model. It sends a fixed reply and hands the chat to a person on its own key (escalateYes). 'After Part E's check, before askBrain' therefore no longer decides whether captureContact() runs on such a turn. If it runs before quotationYesTurn, a YES or payment turn whose count is reached creates a number-only lead and queues crm.lead.sync. The sync then makes a uCRM lead client named 'Customer' (item 12) at the very moment staff are told to 'make the uCRM quotation'. Part N's strict item-3 rebuild would also run on a turn that never asks the model. §G.2's one order (Part E → Part U → captureContact → strict item 3 → askBrain) has no place for the QF check.
- **Resolution:** State the order explicitly. Recommended, by N-3's own principle that a fixed-reply turn creates no lead: Part E's check → Part U's recompute → quotationYesTurn() → only when it returns null: captureContact(), its sync emit, strict item 3 → askBrain. That turns line :335 into a block. Keep line :334 byte for byte, because MQF15 (tests/quote_followup/mutants_QF.php:46) anchors on it. Give the new hunk its own 5.18.109 marker in its added lines: it sits within 30 lines below the 5.18.108 marker at :331. Add a worker case with both QF switches on: a YES and a payment claim on a number-only prospect whose count is reached gives no lead and no crm.lead.sync event, and a weakened copy that runs captureContact first is caught. If the owner prefers that such a turn files the lead (open question), the order becomes captureContact before quotationYesTurn, and the case flips.

##### L109-C2 · conflict · blocker

- **Body:** §L 'the 5.18.108 release layer (review 4, R4-HS1)' and 'an r108_outside check (R5-HS1)'; §L test_quote_summary bullet ('an R108_DECLARED entry', 'a 5.18.108 (root docs/77 §…) marker on every new hunk'); §M 'Throughout'
- **At 3767406:** tests/fixtures/r108_revert.php (new in 5.18.108: R108_BASE 771a3c1, R108_MARK '#5\.18\.108[^\n]{0,40}root docs/77 §#u' :31, R108_DECLARED :36-97, R108_SETTINGS :100-105, R108_HELD :108-111); tests/fixtures/r107_revert.php:352-357 (r107_less_build reads r108_less); tests/quote_followup/YB_boundary.php (5.18.108's own boundary, judging $ctx->root directly, :12-14); tests/quote_followup/_lib.php:277-283 (r108_outside); root docs/77 is Part QF's design
- **Finding:** The draft tells every Part L hunk to carry 'a 5.18.108 (root docs/77 §…) marker', and to create tests/fixtures/r108_revert.php with R108_DECLARED, R108_HELD and R108_SETTINGS. All of these now exist and belong to Part QF. Built as written:
  - Part L's hunks would match R108_MARK, so the r108 layer would revert them against 771a3c1 as if they were Part QF's;
  - Part L's entries would go into QF's R108_DECLARED;
  - YB01–YB05, which judge the raw root, would fail on every 5.18.109 file.
- **Resolution:** Rename the layer for 5.18.109. Add tests/fixtures/r109_revert.php against 3767406, with R109_DECLARED, R109_HELD, R109_SETTINGS and R109_MARK. Use a marker '5.18.109 (root docs/NN §…)', where NN is this draft's own root number once it is published: not 77 (Part QF), 78 (Part XT), 79 (Part QP) or 80 (Part FW). Build r108_less on r109_less, as r107_less_build reads r108_less today. Re-point YB01–YB05 to r109_less of the root, and add r109_outside to _lib.php. Declare Part L's files (the list under files) in R109_DECLARED. This is shared by every 5.18.109 part, so build it with the first one (§M 'Throughout').

##### L109-C3 · conflict · major

- **Body:** §L 'tests/test_quote_summary.php's M control (:511-524) (review 8, NL-8-1; review 9, NL-9-5)'
- **At 3767406:** tests/test_quote_summary.php:671 ($offM), :678 r105_planted_outside, :680-689 the 5.18.108 layer (r108_base, r108_planted_outside, r108_revert_file against 771a3c1, left === 1), :692 r105_revert_file, :695 the assertion; the 5.18.105 LN-16 marker is webhook.php:1010; the planted anchor 'Quotation email sent to' is webhook.php:316
- **Finding:** 5.18.108 already re-pointed the M control for its own layer. It placed that layer after r105_planted_outside (:678), which reads the raw planted copy. Item 11's skip belongs in client.add's welcome block (:972-1017) and its mailbox branch (:1024-1040), within 31 lines of the 5.18.105 marker at :1010. r105_planted_outside would therefore refuse the copy, as NL-9-5 predicted. r108_revert_file would also leave two unmarked hunks, not one: the planted character plus 5.18.109's. NL-9-5's remedy ('5.18.108's revert against 771a3c1 before :518', 'the r108-less webhook.php', 'an R108_DECLARED entry') names the wrong release and the wrong line.
- **Resolution:** Re-point the M control on purpose, never weakened. Read the planted copy through the 5.18.109 layer first: r109_planted_outside, then r109_revert_file against 3767406, which must leave exactly one unmarked hunk. Do this before r105_planted_outside (:678); the existing r108 step (:680-689) and the r105 step (:692) follow unchanged. Add an R109_DECLARED entry for tests/test_quote_summary.php. Part XT's client.add hunk (L109-I1) is taken out by the same r109 step.

##### L109-S1 · stale-claim · major

- **Body:** §H item 12 'What the assistant is told' — 'So build() leaves name out when it is empty … displayName never returns an empty name …, so no other context changes (review 6, NL-6-2)'; §L 'a case where build() gets an empty name'
- **At 3767406:** lib/BrainContext.php:172-173 (customer.name, always set); BrainContext::build callers: workers/AiReplyWorker.php:737, lib/InboundMailWorker.php:294, web_chat.php:411 (anonymous); lib/InboundMailWorker.php:268-272 (name = companyName ?: first+last ?: mail from_name — can be ''); lib/DishNetAiBrain.php:1676 ('- Name: ' . ($cust['name'] ?? 'unknown'))
- **Finding:** 'No other context changes' is not true, at 3767406 or at 771a3c1. The e-mail drafter (InboundMailWorker) also builds its context through BrainContext::build. For an identified client with no company, first or last name, on a mail with no from_name, it passes an empty name. Today that prints 'Name: ' (blank); with build() dropping the empty name it would print 'Name: unknown'. BrainContext has no tenant gate, so South Sudan's e-mail drafts would change too, which breaks the draft's 'South Sudan byte for byte unchanged'.
- **Resolution:** Either drop the empty name in the worker before it calls build() (AiReplyWorker:737 and Part U's recompute), on Uganda only, and leave BrainContext::build unchanged; or keep the change in build() and state the e-mail drafter's change on both tenants as accepted. Recommended: the worker-side drop. Add a case: an e-mail draft with an empty name gives the same prompt as at 3767406, on both tenants, and a weakened copy that puts the drop back in build() is caught.

##### L109-G1 · gap · major

- **Body:** §N 'How they are read (5 Dec) … sections N-HL1–N-HL13'; §N uCRM (organizations, leadSource id), 'Added by review 9' (ai_crm_lead_sync ever on, clients named by their phone), 'Added by review 3' (client.add posts, welcomes, identity_enabled); §H item 11 'The mailbox (NL-Z4) … If §N shows identity_enabled on, the reservation on conversion … is designed before §K H2'
- **At 3767406:** same reader (root scripts/, not in the plugin); 5.18.108 deployed 18 Dec
- **Finding:** The readings for Part L were written and handed over on 5 Dec. No result for N-HL1–N-HL13 is recorded in this draft, docs/07 or wip/; only N-E and N-V/N-U results are (§Y.9, §Z). So the following are unknown: the leadSource attribute's id, whether ai_crm_lead_sync is or was ever on, how many uCRM clients the sync named by their phone (NL-9-6), whether uCRM posts client.add, how many welcomes went out, and identity_enabled. NL-Z4's conditional design (the mailbox reserved on conversion) cannot be settled. The values would in any case be read again on the deployed 5.18.108.
- **Resolution:** Before the 5.18.109 build, the owner runs the N-HL sections on the installed 3767406 and records the values in §N. If identity_enabled is on, design NL-Z4's reservation on conversion (client.edit, see L109-I2) before §K H2. Check that the reader still runs on 5.18.108 (read only), as Part FW's readings did.

##### L109-G2 · gap · major

- **Body:** §H (no rollback statement for Part L); §K; docs/80 §FW.3.9 'The rollback to 5.18.108 … It says what comes back'
- **At 3767406:** 5.18.108's readers ignore every Part L field: cron_leads.php:76/:374 and cron_lead_alerts.php:54/:195 (no O4 skip); lib/QuoteTracker.php:785-795 (clientOf accepts TRUSTED_LINKS only); webhook.php:972-1040 (welcome and mailbox for every non-KYC client); lib/UcrmLeadSync.php:93-104 (no cutoff), :378-386 (names a nameless client by its phone)
- **Finding:** 5.18.109's deploy must say what a rollback to 5.18.108 brings back (Part FW's rule), and Part L says nothing. On a rollback while ai_crm_lead_sync is on:
  - **O8 is broken:** 5.18.108 has no cutoff, so leads from before the switch-on sync at their next crm.lead.sync event.
  - **The welcome returns:** the plugin's own lead clients get the client.add welcome and a mailbox again.
  - **Leads named by their phone:** new nameless clients are named by their phone again.
  - **Number-only leads enter the drip, the alerts and the rota:** the O4 skip is gone.
  - **The quote chase may not stop on payment:** conversations linked ai_identified_lead are no longer accepted by QuoteTracker::clientOf.
- **Resolution:** Add a rollback paragraph to §H and to the 5.18.109 deploy's rollback text. Switch ai_crm_lead_sync and lead_contact_enabled off first, alongside Part FW's 'both QF switches off first'. Then list what comes back: the five points above. The stored lead fields, LEADSYNC marks and ai_crm_lead_sync_since are left in place and are inert on 5.18.108.

##### L109-A1 · already-built · minor

- **Body:** §L 'the 5.18.108 release layer (R4-HS1)': r107_less on r108_less, FX XB01–XB05 re-pointed, an r108_outside check (R5-HS1); NL-9-5's M-control read through the 5.18.108 layer
- **At 3767406:** tests/fixtures/r108_revert.php (new); tests/fixtures/r107_revert.php:189-195 (R107_HELD), :250 (r107_hunks), :352-357 (r107_less_build on r108_less); tests/quote_followup/FX_defects.php:419 (XB judges r108_less), XB01 :432, XB05 :497; tests/quote_followup/_lib.php:271-276 (r107_outside), :277-283 (r108_outside); tests/test_quote_summary.php:680-689
- **Finding:** 5.18.108 built for Part QF every release-layer mechanism this bullet asked for: the r108 layer, r107_less on r108_less, XB01–XB05 on r108_less, r108_outside, and the M control read through the r108 layer. None of it carries Part L.
- **Resolution:** Reuse the pattern one release on (L109-C2): r109_revert.php, r108_less on r109_less, YB01–YB05 on r109_less, r109_outside, and the M control's r109 step (L109-C3). Re-cite the moved lines above.

##### L109-M1 · moved · minor

- **Body:** §H item 1 'Its sync (NL-R10): The post-send emit (W:452) sits inside if (!empty($ai['lead']))'; §H item 10 'Only AiReplyWorker queues the sync (W:452)'
- **At 3767406:** workers/AiReplyWorker.php:437 (if), :459 (capture), :474 (emit); consumer workers/UcrmLeadWorker.php:23, :50 (unchanged); cron/event_processor.php:64
- **Resolution:** Re-cite W:474. If the number-only emit is added near the LEAD block, any hunk at :437-439 sits within 30 lines of the 5.18.108 marker at :409 and must carry its own 5.18.109 marker. The recommended emit site is at captureContact (L109-C1), not here.

##### L109-M2 · moved · minor

- **Body:** §H item 12 'where the identity enters it (W:520)'; §H item 4 'links the conversation with ai_identified (W:538-544)'; §G.2 exit (b) 'the contract path (W:263, :570)', cited by item 4
- **At 3767406:** workers/AiReplyWorker.php:551 ($ctx['customer'] = $id['data']['customer']), :569-575 (linkToCrm, LINK_AI :574), :266 (replyRoleOrRefuse), :601 (case CHANNEL_SALES), :737 (return \BrainContext::build)
- **Resolution:** Re-cite.

##### L109-M3 · moved · minor

- **Body:** §H item 12 'BrainContext::build, which always sets name (lib/BrainContext.php:168-169)'; 'The CUSTOMER block (lib/DishNetAiBrain.php:1634, which :417 says to use)'; 'the account name … (cron/followup_run.php:170, crm_client_name)'
- **At 3767406:** lib/BrainContext.php:172-173; lib/DishNetAiBrain.php:1676, :424; cron/followup_run.php:174
- **Resolution:** Re-cite. For BrainContext, see L109-S1.

##### L109-M4 · moved · minor

- **Body:** §H item 4 '(lib/FollowUpPolicy.php:41, 146-160)'
- **At 3767406:** lib/FollowUpPolicy.php:85 (TRUSTED_LINKS, unchanged value), :190-204 (contentLevel, unchanged)
- **Resolution:** Re-cite. Part L still does not change FollowUpPolicy.

##### L109-M5 · moved · minor

- **Body:** §H item 10 'A hook there, beside the InstallAuth one (tools/set_config.php:642-670), writes ai_crm_lead_sync_since … in the same saveOverrides call (:673)'
- **At 3767406:** tools/set_config.php:700-728 (InstallAuth hook), :731 (PluginConfig::saveOverrides($dataDir, [$key => $new])), :51 (ai_crm_lead_sync); 5.18.108's checks :572-601 (QF switch order, yes hours, yes replies) and :604-609 (digit warning)
- **Resolution:** Re-cite :700-728 and :731. Decide 'off to on' from PluginConfig::read, as QF's checks do, so a refusal changes nothing. Write the stamp in the :731 call alongside $key.

##### L109-M6 · moved · minor

- **Body:** §H item 11: webhook.php:863-987, :944-952, :968-984, :869, :916-931, :650-664 (whEventOnce), :977 (reserveForClient), :2440-2446 (client.edit); §L test_quote_summary bullet 'the 5.18.105 marker at :954'
- **At 3767406:** webhook.php:919-1043 (client.add, byte-identical), :925 (client read), :972-987 ($kycClient), :1000-1008 (welcome text and send), :1024-1040 (identity_enabled reservation), :1033 (reserveForClient, still the only caller), :706-720 (whEventOnce), :2496-2502 (client.edit early return, still reserves nothing), :1010 (5.18.105 LN-16 marker)
- **Resolution:** Re-cite. Item 11's skip and the mailbox branch (:1024-1040) lie 14-30 lines below the 5.18.105 marker at :1010. Each Part L hunk there must carry its own 5.18.109 marker in its added lines, so that r109_hunks claims it and r105_hunks never does, as the draft already asks for Part H's return under 5.18.107's marker.

##### L109-M7 · moved · minor

- **Body:** §H items 1–12, §L and §P citations in files 5.18.108 left unchanged
- **At 3767406:** identical lines: git diff 771a3c1 3767406 is empty for every one of these files; tests/test_multi_number_routing.php check 20 is :614
- **Resolution:** No change. The I5 version pin in test_quote_company.php moves to 5.18.109 with the release, not with Part L.

##### L109-S2 · stale-claim · minor

- **Body:** Header 'Before 5.18.108 is built … 5.18.108 is cut from 5.18.107'; §H item 3 'A lead whose crm_client_id came from before 5.18.108'; §H item 10 'Such leads predate the deploy'; §K 'H2 — N and L' (the 5.18.108 deploy); §M M2
- **At 3767406:** 5.18.108 = 3767406, deployed 18 Dec
- **Finding:** Several sentences still name the wrong release: they should say 5.18.109, which is cut from 5.18.108 (3767406). In item 3, provenance is absent for any client linked before 5.18.109, not 5.18.108. The meaning is unchanged.
- **Resolution:** Replace the version names in Part L's text: 5.18.108 → 5.18.109 where the draft means the release that ships Part L, and 5.18.107 → 5.18.108 where it means the deployed baseline.

##### L109-S3 · stale-claim · minor

- **Body:** §L deliberate re-points 'tests/test_bank_store.php:289-290: 093 becomes the last migration (T-A)'
- **At 3767406:** tests/test_bank_store.php:289-290 (still pins 092_wa_no_ai.sql; 5.18.108 added no migration); docs/78 §XT.4.1 (Part XT takes 094 'if Part H's wa_price_hi is 093')
- **Finding:** With Part XT in 5.18.109, 094 will be the last migration, not 093. Part L itself adds no migration: its fields live in the leads JSON, and its mark lives in notification_dedup, which ensureDedupTable creates.
- **Resolution:** Re-point the pin once, to the 5.18.109 release's last migration (094 if Part XT ships, else 093), with Part H, N and XT. Nothing for Part L.

##### L109-S4 · stale-claim · minor

- **Body:** §H item 4 'The read-only sales report keeps its own copy of the rule (tools/sales_followup_report.php:51, 262-268)'
- **At 3767406:** tools/sales_followup_report.php:50 still cites lib/FollowUpPolicy.php:41; the constant is now at :85
- **Finding:** Part L edits this file (clientOf accepts ai_identified_lead). The comment two lines above its TRUSTED_LINKS now cites the wrong line.
- **Resolution:** When Part L touches the file, correct the comment to :85, or cite the constant by name only.

##### L109-G3 · gap · minor

- **Body:** §K H2 ('Note whether Part Q is on, for item 8's check'; the check from a number uCRM does not hold); §K preamble ('Turn them on one at a time, in this order')
- **At 3767406:** tools/set_config.php:577-584 (quote_fees_enabled before connection_quote_full_enabled); docs/80 §FW.3.10 steps 4-9 (replace docs/77 §QF.16); docs/78 §XT.4.14
- **Finding:** 5.18.109's switch-on now also contains Part FW's steps (the wording, the KB, then quote_fees_enabled and connection_quote_full_enabled) and Part XT's. H2's place among them is not stated. Under the full layout, a YES or payment answer to the assistant's quotation bypasses the model (L109-C1), so H2's test chat must not answer YES to a quotation the assistant sent. H2 notes only Part Q's state.
- **Resolution:** Place H2 relative to §FW.3.10 and §XT.4.14 in the 5.18.109 step list that the deploy prints after a PASSED --after-only (docs/80 §FW.3.9). At H2, also note quote_fees_enabled and connection_quote_full_enabled. Name the expected outcome if the test number answers YES, per the decision on L109-C1.

##### L109-G4 · gap · minor

- **Body:** §H item 12 (O17 'Customer'); §K H2 'Staff find it there by the number'
- **At 3767406:** workers/AiReplyWorker.php:2763-2783 (yesReason: '… make the uCRM quotation with the Regulatory Fee and Support Charges'); webhook.php:937-972 (client.add duplicate-phone alert to the admin)
- **Finding:** Part QF's YES and payment hand-over tells the salesperson to make the uCRM quotation. With Part L's sync on, the prospect may already exist in uCRM as a lead client named 'Customer' (item 12). A salesperson who creates a new client for the quotation makes a duplicate, which client.add then reports to the admin as a 'Possible Duplicate Client'. Part FW is expected to reword yesReason (it drops Support Charges).
- **Resolution:** Add to §K H2's staff note: before making a uCRM quotation from a hand-over, find the client by the phone, since a number-only lead appears as 'Customer'. Optionally, add to yesReason (Part FW's rewording) the phrase 'the client may already exist in uCRM as a lead; find it by the number'. Recorded as a known limit in §P.

##### L109-G5 · gap · minor

- **Body:** §L release layer (YB05-style settings check); §H Settings
- **At 3767406:** tests/fixtures/r108_revert.php:100-105 (R108_SETTINGS); tests/quote_followup/YB_boundary.php:89-126 (YB05: no setting beyond the declared ones)
- **Finding:** Part L's added lines read new settings: lead_contact_enabled, lead_source_value and ai_crm_lead_sync_since. They also read existing settings in new files: identity_enabled and ai_crm_lead_sync in webhook.php's skip, and lead_ask_enabled for the closed-lead rule. The 5.18.109 boundary's settings check needs them declared.
- **Resolution:** Declare in R109_SETTINGS: lead_contact_enabled, lead_source_value, ai_crm_lead_sync_since. Add any existing key that the YB05-style check reports as newly read by an added line.

##### L109-G6 · gap · minor

- **Body:** §H item 4 (O14 'ai_identified_lead'); §H item 12 (O17 'Customer')
- **At 3767406:** tabs/engage/followups.php:43-50 ($provenance has no 'ai_identified_lead'), :134-137 (unknown method shown grey under its raw name; the card's name is crm_client_name, else the phone)
- **Finding:** This gap exists at 771a3c1 too; it is not caused by 5.18.108. A conversation linked ai_identified_lead shows on the Follow-ups screen with a grey raw label, 'ai_identified_lead'. Its card's name is its uCRM name, which for a number-only lead's client is 'Customer' (O17), so the phone that tells staff who it is never shows. Nothing in Part L mentions the screen.
- **Resolution:** Add 'ai_identified_lead' => ['warn', 'uCRM lead (not an account)'] to $provenance. Show the phone when crm_client_name is 'Customer' or equals the phone, the same rule item 12 applies to the prompt. Uganda wording only; add one case.

##### L109-G7 · gap · minor

- **Body:** §H item 3b ('ExistingCustomer::LIVE_STATUSES (read through DishNetTools::strictServiceRows)'); §M 'M0 — E', 'M2 — N and L'
- **At 3767406:** not present: lib/DishNetTools.php has no strictServiceRows, and there is no lib/ExistingCustomer.php; DishNetTools is in R108_HELD (tests/fixtures/r108_revert.php:109)
- **Finding:** Item 3b depends on Part E's not-yet-built strictServiceRows() and LIVE_STATUSES (§Y.3 C5). 5.18.108 left DishNetTools byte for byte, so these still do not exist. The dependency stands: item 3b can be built only after M0 in 5.18.109.
- **Resolution:** Keep M2 after M0 in 5.18.109. If Part E is dropped or deferred, item 3b must name another strict services read before it can be built.

##### L109-I1 · interaction · minor

- **Body:** §H item 11 ('The skip … for a client whose own uCRM record (fetched at :869) …'); §L 'no welcome for the plugin's own lead'
- **At 3767406:** webhook.php:925 (client read), :928-929 (index upsert); docs/78 §XT.4.3: Part XT wraps :925 with NoAiTagSync::noteRead(…) and runs NoAiTagSync::onWebhook after :928-929
- **Finding:** Part XT changes the same client.add handler. It wraps the read that item 11's skip uses, and adds a step before the welcome. noteRead returns the read unchanged and onWebhook never changes the answer, so the skip sees the same $client. Both are 5.18.109 hunks in one handler. Part L's client.add tests (the handler on its own connection, uuid, identity_enabled) run with XT's code present.
- **Resolution:** Re-anchor item 11 on the text, not lines, after XT lands. Run Part L's client.add cases with no_ai_tag_enabled off and on, to show that XT's step leaves the skip, the welcome key claim and the reservation unchanged. The M control's r109 step (L109-C3) takes both hunks out.

##### L109-I2 · interaction · minor

- **Body:** §H item 11 'The mailbox (NL-Z4) … the reservation on conversion (client.edit with isLead now false …)'
- **At 3767406:** webhook.php:2466 (read), :2467-2489 (cache refresh), :2491-2502 (KYC lookup and the early return for a client with no application); docs/78 §XT.4.3: Part XT's onWebhook runs after :2489 and before :2491
- **Finding:** A plugin lead client has no KYC application, so a reservation on conversion (if §N shows identity_enabled on) must run before the early return at :2500-2502. That is the slot Part XT's onWebhook takes.
- **Resolution:** If NL-Z4 is designed (L109-G1), place it after XT's onWebhook and before :2491. Write the order down, so neither part's anchor moves the other, and test both with XT's switch off and on.

##### L109-I3 · interaction · minor

- **Body:** §H items 5, 11 (every sync create fires client.add); §P
- **At 3767406:** docs/78 §XT.4.2 step 2(b)-(c) (a read is UNKNOWN if the tag field or contacts is absent; N-XT2b to read), §XT.4.10 (2-hour alert)
- **Finding:** Every client Part L's sync creates raises client.add, and Part XT reads that client's tags. If N-XT2b shows that uCRM omits an empty tags or contacts field, every plugin lead client becomes UNKNOWN. It then joins XT's retry list and the 2-hour alert. Part L would multiply that noise by the number of leads synced.
- **Resolution:** No change to Part L. Record it in §P, and in Part XT's design if N-XT2b shows the omission: the retry list will then grow with each lead the sync creates.

##### L109-I4 · interaction · minor

- **Body:** §H item 1 'When'
- **At 3767406:** workers/AiReplyWorker.php:247 (noAiHolds, before buildContext); docs/78 §XT.4.7 (Part XT's held() at :247)
- **Finding:** Part X's hold, and Part XT's tag hold at the same place, settle the turn before buildContext. A listed or tagged number therefore never reaches captureContact and never gets a number-only lead. Part L needs no extra gate.
- **Resolution:** None. One sentence in §H item 1, plus one case: a tagged number whose count is reached gives no lead.

##### L109-I5 · interaction · minor

- **Body:** §H Settings; §H item 12 (prompt); §L 'The plugin's lead quotation … To: Valued Customer'
- **At 3767406:** tools/set_config.php :155-205 (Part FW rewords help texts here); lib/QuotationService.php:543 (prints QuoteTaxLine::TEXT, which Part FW changes); root scripts/deploy-5.18.108.sh:2360-2390 (A10/R16: twelve promptPreview cases, customer 'Test Customer' or null)
- **Finding:** Part FW and Part L both change tools/set_config.php, in different places: FW the tax keys' help, L the new flags near :49-56 and the stamp hook at :700-731. A10/R16 needs no declared replacement for Part L, for two reasons:
  - its twelve cases call promptPreview() directly with names that are not phones, so neither the worker's rule nor BrainContext::build is on that path;
  - Part L changes no prompt sentence.
  Part L's lead-quotation case must not compare the whole quotation, because Part FW changes the tax line printed at :543.
- **Resolution:** Re-anchor on text. In Part L's QuotationService cases, assert only the 'To:' line. State in §L that Part L adds no A10/R16 replacement.

##### L109-I6 · interaction · minor

- **Body:** §H item 1 (captureContact before askBrain, whatever the reply turns out to be)
- **At 3767406:** workers/AiReplyWorker.php:2504-2514 (a FEE refusal keeps the offer, feeRefusalAlert, then the colleague line and a hand-over at reply time); docs/80 §FW.3.10 (connection_quote_full_enabled off alone: every connection quotation refused and handed to staff)
- **Finding:** Under 5.18.108's fee refusal, a price turn that ends with the colleague line and a hand-over still created its number-only lead before askBrain, as 5.18.107's escalated turns did. That includes Part FW's 'full layout off alone' state, where every connection quotation is refused. Nothing breaks, but it is not stated.
- **Resolution:** State it in §H item 1 or §P. An escalated turn, a fee-refused one included, creates the number-only lead, and Part N asks nothing on it (item 9).

#### R.3.E Part E (body §Y)

**Summary of the re-map.**

Part E is not built at 3767406. None of these exist: lib/ExistingCustomer.php, ExistingCustomerSendFailed, DishNetTools::liveServices or strictServiceRows, AlertService::existingCustomer, or any existing_customer_* key. Most of what §Y relies on is in files that 5.18.108 did not touch, so those citations keep their lines: DishNetTools, ConversationService, HumanTakeover, VoiceAck, MediaWorker, evo_webhook, EvoWebhookGuard, WaSendBudget, NoAiAlert, LineOwner, ChannelContext, OfferAudience, QuoteTracker, BurstMerge, WorkerBase, CrmApiClient, wa_watchdog, followup_scan, EmailReplyPolicy, WaSeenMarks, QuotedAlert and the others. Several citations moved: the worker's lines, mostly by +3 before the send and +20 to +88 after it, plus AlertService, Handover, FollowUpPolicy, followup_run, DishNetAiBrain and QuoteInPlay.

Three things change what the design must say:

1. **The check's position (conflict).** 5.18.108 placed Part QF's YES/payment check at W:331-335, exactly where Part E's check goes. Part QF's own design already settled the order: Part E runs first, and QF58 moved to 5.18.109 (root docs/77 :700-708, :962, :1910). So Part E's check goes after W:330 and before W:331. §Y.3's statement that nothing between the check and askBrain makes a reply must be corrected.

2. **A new "a colleague will…" promise (major gap).** The YES/payment fixed reply, followed by its hand-over, is invisible to Part E's arming forms 2 and 3. Without a fix, a second automated promise can follow it.

3. **The release layer (blocker).** The layer §L/§M asks Part E to build — the 5.18.108 layer (r108_revert.php, with "5.18.108 (root docs/77 §…)" markers) — now exists and belongs to Part QF. Built as written, Part E's hunks would be taken as 5.18.108's. Part E must join the shared 5.18.109 layer (r109_revert.php, which docs/80 also names) under the number this draft is published as.

Smaller points:
- **already-built:** AlertService::handover's keyed routing (`<key>`, `<key>:owner`), and set_config's escalation-word and 1–168-hour refusal blocks, are ready patterns for Part E.
- **own_len and threadText:** Part E's stored row must carry no own_len, so QF treats it as operator text: it is not a model reply, and the follow-up gate reads it whole.
- **Part XT:** wa_no_ai_tag sits ahead of Part E exactly as wa_no_ai does, but it changes NoAiAlert and re-anchors mutants_X. So "Part X's tests run unmodified" now holds for Part E only.
- **Part FW:** its both-modes strip and its A10/R16 prompt check need nothing from Part E. The 5.18.109 deploy script must print H0.
- **Readings:** N-E1 is read and LIVE_STATUSES [1, 3] stands, because 5.18.108 changed nothing N-E1–N-E4 read.
- **Migrations:** none (093 is Part H/N's, 094 Part XT's).

##### E-01 · conflict · major

- **Body:** §Y.3 'Where' (draft 1051-1069); §Y.4 rows Part Q / Part K (1223-1225); root docs/77 §QF.6.2 (:700-708), :962, §QF.12 (:1910)
- **At 3767406:** W:326-330 voice re-check; W:331-334 QF comment and quotationYesTurn(); W:335 askBrain fallback
- **Finding:** At 3767406, handle() calls Part QF's payment/YES check `$ai = $this->quotationYesTurn($convId, $channel, $phone, $message, $voiceTurn);` (W:331-334) between the voice turn's re-check (W:326-330) and `if ($ai === null) $ai = $this->askBrain($context);` (W:335). That is exactly where §Y.3 puts Part E's check.

  §Y.3 says that nothing between the check and askBrain makes a model call or a lead write, apart from Part U's recompute and captureContact. At 3767406 the YES check also sits there. It sends a fixed reply (QF_YES_REPLY, QF_YES_UNSURE or QF_PAID_REPLY, W:2603-2607) and hands over after the send through escalateYes (W:489-496, W:2785). escalateYes calls Handover::escalate, which writes needs_human, a wa.escalation event and an alert on `escalate:conv:<id>:yes|paid:<row>`.

  Part QF's design already fixed the order for 5.18.109. Part E's check comes first, then Part U's recompute, then Part L's captureContact, then the YES check, then the strict item-3 re-check, then askBrain. Its words: "Part E… Its check runs first. An existing customer gets Part E's reply, never this one" (docs/77 :962). QF58 was moved to 5.18.109 (docs/77 :1910).

  The six inherited hand-over paths are still exactly six before the check. escalateYes, and the fee refusal inside connectionQuoteStep (W:2505-2513), both run after it.
- **Resolution:** 1. Insert Part E's check after W:330 and before Part QF's comment at W:331. That hunk sits directly above a 5.18.108-marked hunk, so it must carry its own 5.18.109 marker.
  2. Amend §Y.3: no model call, no lead write and no Part QF YES/payment reply happens between the check and askBrain, except Part U's recompute and captureContact. Name the YES check (W:334) among the steps that follow.
  3. Add a §Y.4 row: "Part QF, a YES or a payment claim to a live assistant quotation (full layout on) → Part E's fixed reply and alert; never the YES reply, no escalate:conv:<id>:yes|paid alert, no wa.escalation (QF58)".
  4. Add to the 'What Part E's own code never does' list: no YES/payment reply, and no escalateYes.

##### E-02 · gap · major

- **Body:** §Y.5 form 3 (draft 1270-1276); §Y.11 (1538-1553); review 1 R1-A12
- **At 3767406:** —
- **Finding:** 5.18.108 added a new automated 'a person will reply' message: the YES/payment fixed reply (W:2603-2607).
  - It is stored as role assistant, with metadata {channel, own_len:0, cq_yes:{of,kind,option}} (replyMeta, W:2815).
  - It is followed by Handover::escalate with alreadyAnswered=true, so no holding line is sent and none is stored with "handover":true.

  Part E's forms do not see it:
  - Form 3 reads only `"handover":true` rows and wa_voice_acks.
  - Form 2 excludes `escalated`, and HumanTakeover::judge returns `escalated` only after team_message, inbox_reply and handset_media (HumanTakeover.php:121-166).

  This matters when Part E did not recognise the customer on the YES turn: Part E was off or out of scope, an E4 read failed, the index missed, or the claim write threw. If that customer writes again inside existing_customer_reply_hours, Part E sends its fixed reply as a second automated promise. That is the R1-A12 case form 3 was built to stop for holding lines.
- **Resolution:** 1. Form 3 also counts an outbound assistant row whose metadata matches `VoiceAck::metaHas('metadata', '"cq_yes":')` inside the window. Compare created_at with UtcClock::stamp, as for the holding line.
  2. The typing guard stays on form 1 only.
  3. Add an EX case: a YES reply row inside the window, then a typed message → no fixed reply, the in-window alert, the mark.
  4. Add a weakened copy: the cq_yes arming removed.
  5. §K H0's check number must also have had no YES/payment reply in the window.

##### E-03 · gap · minor

- **Body:** §Y.3 A3, storeMessage metadata (draft 1166-1172)
- **At 3767406:** —
- **Finding:** At 3767406 the worker's own reply row takes its metadata from replyMeta() (W:414-416, defined at W:2815).
  - With the full layout off, it is the old string.
  - On Uganda with connection_quote_full_enabled on, it is an array with own_len, and with cq or cq_yes where they apply.

  Two Part QF readers key on own_len:
  - yesModelAsked (W:2716-2732) treats every assistant row carrying own_len as a 'model reply'.
  - FollowUpPolicy::threadText (FollowUpPolicy.php:45-77) reads an own_len row as its prefix only, with operator texts stripped.

  Part E's row is {channel, source: existing_customer}, an array encoded once, with no own_len. So Part QF reads it as operator text: never 'the newest model reply', and always scanned whole by the follow-up gate. That is the right outcome, but §Y does not say it.
- **Resolution:** State that Part E's row never carries own_len, cq or cq_yes. Like the holding line, it is fixed operator text. Two consequences follow:
  - QF's condition 7 never reads it.
  - The gate scans it whole in both threadText modes, so the escalation-word refusal on existing_customer_reply_text stays load-bearing.

  Pin the exact metadata keys in an EX case, run once with connection_quote_full_enabled on and once off.

##### E-04 · gap · minor

- **Body:** §Y.11 known limits (draft 1521-1561); E4
- **At 3767406:** —
- **Finding:** When Part E fails open, the turn goes 'to the assistant'. The fail-open cases are a failed C5 read, a claim write that throws, conversation 0, an out-of-scope number, or the switch off. At 3767406 such a turn continues into quotationYesTurn (W:334).

  Part QF's conditions 5 and 6 cannot see Part E's earlier fixed reply or its mark:
  - condition 5 is HumanTakeover::since, and Part E's row is no person;
  - condition 6 is yesEscalatedSince, and Part E writes no wa.escalation.

  So inside Part E's window, an E4 turn that is a YES or a payment claim to a live full-layout quotation gets QF's reply and hand-over after Part E's fixed reply.
- **Resolution:** Add it to §Y.11 as a stated limit: it is E4 applied to Part QF's fixed path, and needs no code change. Add one EX case that pins it.

##### E-05 · already-built · minor

- **Body:** §Y.7 (draft 1312-1317, 1328-1345); §Y.2 Alerts (1009-1025)
- **At 3767406:** —
- **Finding:** AlertService::handover() now takes `string $key = ''` (AlertService.php:96). Its keyed branch (:99-117) repeats the routing exactly:
  - the owner's copy goes on `<key>:owner` through notifyTo;
  - the central copy goes on `<key>` unless wa_handover_copy_central is off, and always when there is no owner or the owner has no phone.

  That is the key-suffix convention §Y.7 specifies, and wa_handover_copy_central is already read by an added 5.18.108 line (R108_SETTINGS).

  Its texts ('🔴 … the AI needs a human') and its fixed 30-minute cooldown are the hand-over's, not Part E's. The unkeyed branch is now at :118-136.
- **Resolution:** 1. Write existingCustomer() as a mirror of the keyed branch (:102-117), with Part E's own texts and keys and a cooldown of existing_customer_alert_cooldown_hours×60. The keys are existing:conv:<id>[:doubt|:failed][:try<n>], plus :owner and :quote.
  2. Do not route it through handover(). mutants_K V34a/V34b and mutants_F V34w-b anchor handover() and escalate() lines.
  3. Place existingCustomer() so that its 5.18.109 hunk does not merge with handover()'s 5.18.108 hunk.
  4. Re-cite 'routes exactly as handover()' as AlertService.php:96-137.

##### E-06 · already-built · minor

- **Body:** §Y.6 settings and validation (draft 1290-1308)
- **At 3767406:** —
- **Finding:** tools/set_config.php at 3767406 already holds, in Part QF's block (:572-601, just before `$warn = [];` at :603), the two refusal kinds Part E needs:
  - an escalation-word refusal for a reply text (connection_quote_yes_reply and _unsure, :593-601, EmailReplyPolicy::scanForEscalation);
  - a whole-hours 1–168 refusal (connection_quote_yes_hours, :586-592).

  The same block also holds the switch-order refusals (:574-585). tenant_profile's enum refusal is at :481-489 and the placeholder refusal at :471-476.

  §Y.6 gives the two hours keys as 'a whole number 1–168, else 12/3' but does not say whether set_config refuses an out-of-range value. Part QF both refuses and falls back at read time.
- **Resolution:** 1. Add Part E's blocks after :601, with 5.18.109 markers: existing_customer_reply_text refused for an escalation word or more than 300 characters; existing_customer_scope refused unless sales or all.
  2. State whether _reply_hours and _alert_cooldown_hours are refused at set_config. Recommended: refuse, as connection_quote_yes_hours does, and keep the read-time fallback.
  3. Add the five $FLAGS entries after Part QF's (:158-173).
  4. Part E needs no order check against quote_fees_enabled or connection_quote_full_enabled.

##### E-07 · stale-claim · blocker

- **Body:** §L 'the 5.18.108 release layer' (draft 2713-2740), §M 'Throughout' (2746-2747), §Y.13
- **At 3767406:** —
- **Finding:** §L/§M tell every part, Part E included, to build the 5.18.108 layer:
  - tests/fixtures/r108_revert.php, with R108_DECLARED, R108_HELD and R108_SETTINGS;
  - a `5.18.108 (root docs/77 §…)` marker on every hunk;
  - r107_less built on r108_less;
  - FX XB01–XB05 re-pointed.

  Part QF built all of that in 5.18.108:
  - r108_revert.php:27-112, with R108_MARK `5\.18\.108[^\n]{0,40}root docs/77 §` at :30;
  - r107_revert.php now reads r108_less first;
  - FX_defects.php:419 makes XB01–XB05 judge r108_less;
  - YB_boundary.php adds YB01–YB05.

  root docs/77 is now Part QF's design. If Part E's hunks carry the marker as written, r108_less takes them out as 5.18.108's, and the YB checks fail:
  - YB01: ExistingCustomer.php and the other new files are undeclared;
  - YB03: lib/DishNetTools.php is in R108_HELD (r108_revert.php:107-110);
  - YB04: the tree cannot be reduced to 771a3c1's.

  The §L citations are also stale. R107_HELD is at r107_revert.php:189-195 (was 186-193), and FX XB01–XB05 at FX_defects.php:413-536.
- **Resolution:** Build into the shared 5.18.109 layer that Part FW names (docs/80:393, tests/fixtures/r109_revert.php):
  1. R109_DECLARED entries for each Part E file.
  2. R109_SETTINGS with the five existing_customer_* keys.
  3. The marker `5.18.109 (root docs/NN §Y…)`, where NN is the number this draft gets when published. It is not 77, which is Part QF's.
  4. r108_less_build reads r109_less first, as r107_less_build now reads r108_less.
  5. YB01–YB05 judge r109_less(root).
  6. An r109_outside check for every copy a layered boundary judges: XBM7 in lib/QuotedAlert.php, U24 in cron/followup_send.php, QN8 in tests/test_quote_company.php. None of them is in a file Part E changes.

  Rewrite §L/§M's paragraph accordingly.

##### E-08 · stale-claim · minor

- **Body:** §Y.7 'NoAiAlert is therefore not touched, and Part X's tests run unmodified: NA00–NA20, XW00–XW10 and NM1–NM39' (draft 1319-1321); §Y.12 'Part X's suites run unmodified' (1684)
- **At 3767406:** —
- **Finding:** The statement is true of Part E alone at 3767406: NoAiAlert.php, X_noai.php, XW_noai_web.php and mutants_X.php are all unchanged by 5.18.108.

  But 5.18.109 also carries Part XT. Part XT gives the private NoAiAlert::recipient() a trailing `bool $byLead = true`, adds `tagged()`, and re-anchors Part X's weakened copies (docs/78 :461, :487-492).
- **Resolution:** Reword the statement: Part E touches none of NoAiAlert, X_noai.php, XW_noai_web.php or mutants_X.php; Part XT changes NoAiAlert and re-anchors mutants_X (docs/78 §XT.4.7–§XT.4.8). Run Part E's suite after Part XT's re-anchoring.

##### E-09 · interaction · minor

- **Body:** §Y.2 (1000-1001), §Y.4 Part X row (1218), §Y.12 Precedence (1666), §K H0 (2307-2311), A5 (1192)
- **At 3767406:** —
- **Finding:** Part XT's held() covers both lists. It replaces Part X's read at W:247 (noAiHolds, W:2060-2072) and in onDead's noAiDead (call at W:1751, defined at W:2092-2109), and it also changes the watchdog (wa_watchdog.php:80-97) and the other sites (docs/78 :433-444).

  Part E's own-claim look-up, typing guard and check all run after W:247, and A5 runs after noAiDead. So a tag-held number never reaches Part E, exactly as a wa_no_ai number never does.

  §Y and §K H0 name only wa_no_ai.
- **Resolution:** 1. §Y.2: 'Part E writes no wa_no_ai or wa_no_ai_tag row'.
  2. §Y.4: add a row 'Part XT (tag-held) → no reply; XT's alert (NoAiAlert::tagged)'.
  3. §Y.12: add a precedence case with a tag-held number.
  4. §K H0: the check number carries no 'No Auto Reply' tag.
  5. Merge note: Part E's A5 branch goes after the noAiDead line that Part XT edits.

##### E-10 · interaction · minor

- **Body:** §Y.2 Follow-ups, §Y.6 (built-in text), §K, the 5.18.109 release
- **At 3767406:** —
- **Finding:** Part FW touches three things Part E meets:
  1. FollowUpPolicy::threadText gains a second strip, in both modes, of the plugin's fixed sentences on outbound rows (docs/80 §FW.3.5, :254-264). Part E's built-in text is not on its legacy list and need not be: EmailReplyPolicy::scanForEscalation at 3767406 matches neither the built-in text nor the E1 example (both 'escalate' => false).
  2. FW's A10/R16 prompt check applies every part's declared prompt replacements (§FW.3.9, :398-405). Part E changes no prompt.
  3. FW's 5.18.109 deploy script prints each part's owner steps after a PASSED --after-only (:439-441).
- **Resolution:** 1. Part E declares no prompt replacement to A10/R16 and no strip entry.
  2. Part E gives the 5.18.109 deploy script and its rehearsal (scripts/harness/deploy-5.18.109/) its owner step H0 and its after-copy checks: the five keys absent, and ExistingCustomer::LIVE_STATUSES === [1, 3] in the installed copy.

##### E-11 · stale-claim · minor

- **Body:** §Y.12 test id (draft 1565-1566)
- **At 3767406:** —
- **Finding:** The list of existing prefixes is stale. At 3767406 tests/quote_followup also holds QB, QG, QT, QV, QY and YB from 5.18.108, with mutants_QF.php, and Part XT claims XT_tag.php and mutants_XT.php (docs/78 :591). EX is still unused, and sections are loaded by glob (tests/test_quote_followup.php:35, :44).
- **Resolution:** Update the list. Keep EX_existing.php and mutants_EX.php.

##### E-12 · stale-claim · minor

- **Body:** §M M0 'it needs N-E1 read first' (2748); §N 'N-E1 blocks M0' (2763); §Y.13 last line (1743)
- **At 3767406:** —
- **Finding:** N-E1 was read on 3 Dec and 5 Dec (§Y.9), and LIVE_STATUSES is pinned at [1, 3]. 5.18.108 changed nothing that N-E1–N-E4 read: DishNetTools, ConversationService and the registry are unchanged, and the worker's log line 'identified customer, %d live service(s)' only moved, from W:586 to W:617.
- **Resolution:** Say that N-E1 is read and M0 is no longer blocked. An optional re-run of scripts/part-e-readings.sh on the deployed 3767406 would only refresh the counts from 5 Dec.

##### E-13 · gap · minor

- **Body:** §K H0 (2302-2318), the switch order (2299-2300); §K H2 (2343)
- **At 3767406:** —
- **Finding:** §K orders H0–H3 only. 5.18.109 also carries:
  - Part FW's owner steps (docs/80 §FW.3.10 steps 4–9), which include Part QF's switch-on: quote_fees_enabled, then connection_quote_full_enabled;
  - Part XT's steps (docs/78 §XT.4.14).

  H0's check stays valid with QF's switches on, because Part E wins on a YES (E-01). Its number conditions need the additions from E-02 and E-09. H2's 'Part E (on since H0) … intercepts it' still holds; the YES check now follows captureContact, per docs/77 §QF.6.2.
- **Resolution:** In the cross-part §K, keep H0 with no switch prerequisites, and state that Part E may go on before or after QF's switch-on. Add the two H0 conditions: no tag-held number, and no YES/payment reply in the window.

##### E-14 · gap · minor

- **Body:** §Y.12 tests and weakened copies (1563-1728); root docs/77 QF58 (:1547), §QF.12 (:1910)
- **At 3767406:** —
- **Finding:** QF58 ('Part E's existing customer → Part E's reply, never the YES one') was moved by Part QF to 5.18.109 and is now Part E's to carry. §Y.12 has a weakened copy for 'the check moved before Part X', but none for the check moved after Part QF's YES check. Its E3 equality cases were written for a single follow-up scan mode, but at 3767406 threadText has two (own_len on and off).
- **Resolution:** 1. Add QF58 to EX, or to QY with Part E on. Set both QF switches on and give the customer a live cq row inside connection_quote_yes_hours. 'YES 1' and a payment claim then each give Part E's reply and alert, no escalate:conv:<id>:yes|paid key, no wa.escalation and no cq_yes row. Control: Part E off → QF's reply.
  2. Add a weakened copy that places Part E's check after quotationYesTurn, caught by QF58.
  3. Run the E3 cases with connection_quote_full_enabled on and off.

##### E-15 · stale-claim · minor

- **Body:** §Y.2 Follow-ups (draft 1033-1040); §Y.8 gate row (1361)
- **At 3767406:** —
- **Finding:** At 3767406 the follow-up gate reads FollowUpPolicy::threadText($thread, $qfOwnOnly, $config). The call is at cron/followup_run.php:129-131 (getMessages, then threadText), $qfOwnOnly = FeeProducts::fullOn() is set at :40-42, and threadText is at FollowUpPolicy.php:45-77. Gate 6 moved to FollowUpPolicy.php:377-386.

  Under the full layout, model rows are read as their own_len prefix with operator texts removed. Rows without own_len, Part E's included, are read whole. Part FW adds the both-modes outbound strip.
- **Resolution:** Re-cite the lines and say Part E's row is read whole in every mode. The conclusion stands: a text with an escalation word would close follow-ups as escalated, and the built-in text matches none.

##### E-16 · moved · minor

- **Body:** §Y.3 order list (1051-1061), own-claim look-up (1071-1089), typing guard (1091-1098)
- **At 3767406:** W:234, 238, 247, 253-259, 266-274, 213/269-271, 215(+726), 281, 286, 280-290, 294, 299-305, 243-247, 313, 318, 321, 565, 573, 326-330, 335
- **Resolution:** Re-cite the lines. The own-claim look-up goes before W:266 and the typing guard before W:313.

##### E-17 · moved · minor

- **Body:** §Y.2 six inherited hand-over paths (988-999); §Y.4; §Y.11
- **At 3767406:** W:266-274, 1781-1783, 1795-1817, 299-305, 2190-2218, 326-329, 1736-1760
- **Resolution:** Re-cite the lines and keep 'six'.

##### E-18 · moved · minor

- **Body:** §Y.3 A2–A5 (1156-1204); §Y.2 conversation 0 (980-981); §Y.3 re-run (1077-1081); §Y.5 time zones (1277-1278)
- **At 3767406:** W:389-391, 392-401, 403, 408-413(+414-416), 1719-1722, 1804-1806, 1736(+1751), 1885-1886, 1660-1671, 1614-1620, 487(+489-496)
- **Resolution:** Re-cite the lines. Part E's A2–A4 branch stays its own and returns before W:342. Its A5 branch goes after W:1751.

##### E-19 · moved · minor

- **Body:** §Y.2 identity and services (921-953), alerts (1010-1013), §Y.4 (1223-1228), C5 (1115-1118)
- **At 3767406:** W:543, 607-620, 623-627, 644-649, 2237-2242, 2250-2272, 2343-2356, 1039, 1922, 205/208, 2129-2139, 913
- **Resolution:** Re-cite the lines.

##### E-20 · moved · minor

- **Body:** §Y.2, §Y.7, §Y.8, F-D (941-943), E8 (1323-1326)
- **At 3767406:** —
- **Resolution:** Re-cite the lines. F-D and F-C stay outside Part E.

##### E-21 · moved · minor

- **Body:** §Y.2, §Y.5, §Y.8, §Y.9 citations to files 5.18.108 did not change
- **At 3767406:** —
- **Resolution:** No change to these citations.

##### E-22 · gap · minor

- **Body:** §Y.3 C5 'the raw list is kept beside the context' (1115-1118); §Y.13 build steps
- **At 3767406:** —
- **Finding:** Integration details the design does not yet give:
  - The per-turn reset now ends with `$this->qfOpts = null;` (W:218).
  - The services lists to keep are read at W:609 (sales) and W:625 (support).
  - The 5.18.109 layer's YB05-like check will judge Part E's added runtime lines against QFU_I_RULES (PHP 7.4) and its settings list.
  - wa_handover_copy_central is already read by an added 5.18.108 line, so it is not new to R109_SETTINGS.
  - The design does not say where ExistingCustomerSendFailed lives.
- **Resolution:** 1. Reset Part E's own per-turn state (the kept services list and the claim result) in the W:213-218 block.
  2. Keep the list at W:609 and W:625.
  3. Name the file for ExistingCustomerSendFailed, for example lib/ExistingCustomerSendFailed.php or a class inside lib/ExistingCustomer.php.
  4. Keep the added code PHP 7.4-clean.
  5. Declare the five keys in R109_SETTINGS.

##### E-23 · interaction · minor

- **Body:** §Y.3 C4/C5; §Y.4 Part Q row; 'What Part E's own code never does'
- **At 3767406:** —
- **Finding:** These 5.18.108 changes are neither read nor bypassed in any way that matters to Part E:
  - FeeProducts::split (archived plans out, fees out of hardware; W:901-910, wrapped in try/catch);
  - the full layout (ConnectionQuote::renderFull);
  - guardReply's fee sums and the own_text/cq record (W:996-1007, W:1267-1299);
  - BrainContext's fee leaves;
  - the prompt's FEES and QUOTATION rules;
  - set_config's switch order.

  C5 reads only the status of service rows, and Part E makes no model call. Archiving plans under QF-O15 does not change a service's status, so customers on an archived '– existing customers' plan still count. On Part E's fail-open path the turn is 3767406's, with QF's prompt, guard and YES check.
- **Resolution:** Nothing to change. Optionally say in §Y.4 that the switches quote_fees_enabled and connection_quote_full_enabled have no effect on Part E's turn.

##### E-24 · moved · minor

- **Body:** §L H-04 (2425), S-02 (2463), N-3 (2500-2503); §P (2866-2868, 2883, 2905-2906)
- **At 3767406:** —
- **Resolution:** No change beyond the E-01 order wording, and re-citing FollowUpPolicy's lines.

#### R.3.VU Parts V and U (body §Z)

**Summary of the re-map.**

I checked every location Parts V and U cite at 3767406, reading the code with git show and git diff 771a3c1 3767406.

**Part V (win-back).** 5.18.108 changed none of its files. lib/WinBack.php, cron/customer_reminders.php, cron/master.php, lib/NotifyGate.php, lib/NotificationService.php, cron_maintenance.php, lib/DishNetTools.php, tests/fixtures/fake_ucrm_notify.php, tests/fixtures/notify_reminders_side.php, tests/test_reminders_one_path.php, tests/quote_followup/X_noai.php and tests/quote_followup/mutants_X.php are byte-identical, so every Part V citation holds at the same line.

**Part U (standing in the prompt).** 5.18.108 changed none of the behaviour Part U relies on:
- has_service from statuses [1, 3];
- the BrainContext customer block;
- the posture block;
- the DATA Status and Service lines;
- the support number's raw "status N" lines;
- the override path;
- the external-brain payload.

Those citations have only moved:
- worker lines from W:488 on by +31, the reply path by +7;
- lib/DishNetAiBrain.php by +7, +42 and +59;
- lib/BrainContext.php by +4;
- webhook.php's service.end handler by +56.

**Already built:** nothing. There is no liveServices, no strictServiceRows, no ExistingCustomer, neither switch and no standing leaf at 3767406. The only LIVE_STATUSES that exists is KitAttributeIntake's [1, 2, 3], which means something different.

**Where 5.18.108 collides with this part:**
1. Part QF's quotationYesTurn (W:331-335) now sits between the voice turn's R4 re-check and askBrain. "Before askBrain (W:328)" no longer places Part U's recompute; it has to be placed together with Part E's re-map.
2. The release layer described in §L and §M is stale. tests/fixtures/r108_revert.php already exists for Part QF. R108_MARK matches the very marker the draft prescribes ("5.18.108 … root docs/77 §"). YB01-YB05 judge the root against 771a3c1, with lib/DishNetTools.php, cron/master.php and migrations/ held byte for byte. So Parts V and U need a 5.18.109 layer (r109_revert.php, R109_SETTINGS) and their own root docs number in the markers.
3. The recompute must rebuild only through BrainContext::build from the kept input array. That array now carries products.fees, which QF's guard price sums read (W:1275). Re-running buildContext would also re-run FeeProducts::split, connectionQuoteOffer and quotedLookup.

**Where it meets Part XT (docs/78).** XT rewrites WinBack::noAiHold and its call, citing WinBack lines that Part V's restructure moves. XT's win-back cases assume win-back runs unconditionally, as in 5.18.108. With Part V's switch off, it now makes no request at all. Turning win-back on (H0c) before XT's switch exposes tagged clients.

**Where it meets Part FW (docs/80).** It meets only:
- tools/set_config.php, in different entries;
- the release layer and the deploy script's owner-step printing;
- the A10/R16 prompt check, which needs no Part U replacement as long as every brain change is keyed on customer.standing being present.

**No conflict with:**
- guardReply's tail, the send path, replyMeta and own_len;
- FollowUpPolicy::threadText and cron/followup_run.php;
- PaymentClaim, escalateYes and set_config's QF order checks;
- web_chat.php, which carries no customer.

The 5 Dec readings (N-V1–N-V3, N-U1) predate 5.18.108's deploy and must be read again.

##### VU-01 · moved · minor

- **Body:** §Z.1.1, §Z.1.2, §Z.4 (Part V code citations)
- **At 3767406:** lib/WinBack.php:1-115 (same)
- **Resolution:** None. Keep the citations; mark them verified at 3767406.

##### VU-02 · moved · minor

- **Body:** §Z.1.4 (existing tests that change)
- **At 3767406:** tests/quote_followup/X_noai.php:441-490
- **Resolution:** None for the lines. Add NM28 (WinBack.php:107 inside noAiHold) to §Z.1.4's anchor list. Part V leaves it alone; Part XT re-anchors it (see VU-11). For NA17, prefer `nx_book($ctx, $evo, 'na17', ['winback_ended_enabled' => '1'])` through nx_book's existing $extra argument (X_noai.php:21-26), rather than changing nx_book for every NA case.

##### VU-03 · moved · minor

- **Body:** §Z.2.1, §Z.2.2, §Z.4, §Y.3 (W: citations used by Part U)
- **At 3767406:** workers/AiReplyWorker.php:321-335, 543, 565, 573, 598, 606-620, 623-627, 734-762, 862-867
- **Resolution:** Re-point every W: citation in §Z to the 3767406 numbers.

##### VU-04 · moved · minor

- **Body:** §Z.2.1, §Z.2.2 (DishNetAiBrain citations)
- **At 3767406:** lib/DishNetAiBrain.php:216-249, 1168, 1673-1685, 776-786, 1894-1903
- **Resolution:** Re-point. The nearest QF markers sit 30 lines or more from Part U's edit sites: :186 above the posture block, and :1832 (the FEES block) above SERVICES. Give each Part U hunk its own 5.18.109 marker.

##### VU-05 · moved · minor

- **Body:** §Z.2.1, §Z.2.2, §Z.4, §Z.1.3
- **At 3767406:** lib/BrainContext.php:170-183; webhook.php:2428-2453
- **Resolution:** Re-point BrainContext and webhook. Write the full path lib/CustomerAccountService.php:77; the design omits lib/.

##### VU-06 · moved · minor

- **Body:** §Z.1.2 step 5, §Z.2.2 (settings), §K
- **At 3767406:** tools/set_config.php:46-306 ($FLAGS)
- **Resolution:** Add winback_ended_enabled and customer_standing_enabled to $FLAGS in their own block, marked 5.18.109, outside QF's :149-173 group. Report both in sf_show after :862, beside Part E's line.

##### VU-10 · conflict · major

- **Body:** §Z.2.2 (the recompute 'before askBrain'), §Y.3 (where), §L N-3 cases (ii)/(ii′)/NL-R8
- **At 3767406:** workers/AiReplyWorker.php:321-335
- **Finding:** The design places Part E's check, then Part U's recompute, then Part N/L's captureContact, all 'before askBrain (W:328)'. 5.18.108 inserted Part QF's payment/YES turn there. At W:331-335, `$ai = $this->quotationYesTurn(...)` runs right after the voice turn's R4 re-check, and the model is asked only `if ($ai === null)`. A YES or payment hit is fixed text whose hand-over follows the send on its own key. quotationYesTurn reads Part K's $this->quotedAnswer (W:2650), set inside buildContext (W:726), and never the context. So 'before askBrain' no longer says whether the recompute runs before or after the YES turn.
- **Resolution:** Fix the order jointly with Part E's re-map. Recommended: Part E's check, then Part U's recompute, then Part N/L's capture, all before W:334 quotationYesTurn. The recompute makes no request and only rebuilds $context, so placing it there costs nothing. It must not touch quotedAnswer, quoteRows, quoteFigures, qfOpts or $message. Add a US case: Parts U and QF full layout on, a YES after a cq quotation → QF's fixed reply and escalateYes, with the recompute having no effect.

##### VU-11 · conflict · major

- **Body:** §Z.1.2 steps 3b/4/6/7, §Z.1.4 anchors; docs/78 §XT.4.7 (win-back row and noAiHold)
- **At 3767406:** lib/WinBack.php:59-74, 103-114
- **Finding:** Part XT (root docs/78, 5.18.109) changes the same code:
  - `$noAi = $this->noAiHold($phone)` (:68) becomes `noAiHold($phone, $clientId, $client)`, which holds by held(), by heldClient($clientId), and, with no_ai_tag_enabled on, when the record already fetched at :59 is a complete TAGGED read;
  - its citations (:46, :59-74, :61-63, :103-114, :109) are 3767406 lines that Part V's rewrite of run() moves.

  XT's tests assert that with no tag row each site 'equals 5.18.108's'. In 5.18.108, win-back reads statuses 3/5 unconditionally. In 5.18.109 with winback_ended_enabled off, run() makes no uCRM request and sends nothing, so XT's win-back cases would see nothing. NM27 (:69) and NM28 (:107) are both affected.
- **Resolution:** Build Part V before XT's WinBack change; XT says it re-anchors on the text (docs/78:18). Write one shared final order in both designs:
  - in-window status-2 row → strict read of the client's services → archived check (V3) → noAiHold($phone, $clientId, $client) (XT) → claims → send.
  - Keep `if ($noAi !== '') {` verbatim for NM27; XT re-anchors NM28.
  - XT's win-back cases set winback_ended_enabled on and give their fake rows status 2.
  - Part V's count line includes holds; say whether a tag hold is counted as held or skipped.
  - Add a joint case: a TAGGED former customer with a status-2 service in the window, both switches on → not sent, nothing claimed.

##### VU-12 · conflict · major

- **Body:** §L 'the 5.18.108 release layer' (applies to Parts E, V and U)
- **At 3767406:** tests/fixtures/r108_revert.php:27-113; tests/quote_followup/YB_boundary.php:7-120
- **Finding:** 5.18.108's own boundary, section YB (tests/quote_followup/YB_boundary.php), judges the working tree against 771a3c1 directly:
  - YB01: every changed or added file must be in R108_DECLARED. lib/WinBack.php, the new test files and lib/ExistingCustomer.php are not;
  - YB03: R108_HELD keeps lib/DishNetTools.php, cron/master.php and migrations/ byte for byte (tests/fixtures/r108_revert.php). Parts E/V/U change DishNetTools (liveServices $short, strictServiceRows);
  - YB05: every setting an added line reads must be read already at 771a3c1 or listed in R108_SETTINGS. winback_ended_enabled and customer_standing_enabled are not.

  As it stands, 5.18.109's V/U lines fail YB01, YB03 and YB05.
- **Resolution:** Build a 5.18.109 layer, tests/fixtures/r109_revert.php, as docs/80 §FW.3.8 also requires:
  - R109_DECLARED: WinBack.php, DishNetTools.php, AiReplyWorker.php, DishNetAiBrain.php, BrainContext.php, set_config.php, sales_followup.php, the tests and fixtures;
  - R109_HELD and R109_MARK;
  - R109_SETTINGS including both switches;
  - r108_less_build() reads r109_less() first;
  - YB01-YB05 judge r109_less(root).

  The same applies to every older check §L lists. Note that R107_HELD moved to r107_revert.php:189-195 (cited :186-193).

##### VU-20 · stale-claim · blocker

- **Body:** §L release layer ('tests/fixtures/r108_revert.php with R108_DECLARED, R108_HELD and R108_SETTINGS, and a `5.18.108 (root docs/77 §…)` marker on every new hunk'), §M 'Throughout … the 5.18.108 release layer'
- **At 3767406:** tests/fixtures/r108_revert.php:27-31 (R108_BASE, R108_MARK)
- **Finding:** Cannot be followed as written.
  - tests/fixtures/r108_revert.php already exists: it is Part QF's layer, with 54 declared entries.
  - root docs/77 is now Part QF's design (docs/77-uganda-quotation-fields-5-18-108-design.md).
  - R108_MARK is `#5\.18\.108[^\n]{0,40}root docs/77 §#u`. A V/U hunk carrying the prescribed marker would be attributed to 5.18.108 and reverted by r108_less, and the files would still be undeclared in YB01.
- **Resolution:** Re-label the whole draft as 5.18.109, cut on 3767406. Publish it under its own root docs number (docs/NN). Mark every V/U hunk `5.18.109 (root docs/NN §Z…)`. Re-word §L and §M to the r109 layer (VU-12). Each part's code comments cite its own doc number.

##### VU-21 · stale-claim · minor

- **Body:** §Z scope paragraph ('All of it is read from release/5.18.107 (771a3c1)'), §L ('Every part of 5.18.108 … Parts E, V and U'), header lines 1-62
- **At 3767406:** (n/a)
- **Finding:** The part is now built in 5.18.109 on 3767406 (5.18.108, deployed 18 Dec), not in 5.18.108 on 771a3c1.
- **Resolution:** Update the base commit and release number throughout §Z and the V/U lines of §K, §L and §M.

##### VU-22 · stale-claim · minor

- **Body:** §Z.1.5 (N-V1–N-V3, 'Read 5 Dec 07:49 UTC'), §Z.2.4 (N-U1, 'Read 5 Dec'), §K H0c ('Read 5 Dec: N-V3 shows none, so it goes on after the deploy'), §Z.3 V1
- **At 3767406:** (n/a)
- **Finding:** The readings date from 5 Dec, before 5.18.108's deploy (18 Dec). N-V1's 'first run reaches at most two services' described a run on 5 Dec. 5.18.108 left WinBack unchanged, so N-V3 should still be zero. However, a code-3 (suspended) service appearing in uCRM since then would be treated as ended by today's statuses-3 query. V1's branch (on at the deploy, or after it) rests on N-V3.
- **Resolution:** Re-run N-V1, N-V2, N-V3 and N-U1 (scripts/part-e-readings.php :184-228 and :351) on the 5.18.108 server before the 5.18.109 build and deploy. Re-state V1's branch and §K H0c from the new N-V3.

##### VU-23 · stale-claim · minor

- **Body:** §Z.2.2 'The contract … tests/test_brain_context.php:139 changes with this section's reference'
- **At 3767406:** tests/test_brain_context.php:139
- **Finding:** test_brain_context.php:139 asserts that the keys of a fixture built without has_service are exactly ['name','is_lead']. tests/test_prospect_sales.php:105 and test_shopbot_payload.php:155 make the same assertion. If standing travels only when the caller set it, none of these changes. No test pins CONTRACT['customer']: test_brain_context.php:90 and KP08 (KP_prompt.php:140) pin only the count of 17, and a new leaf does not change that count. So the contract change would go untested.
- **Resolution:** Leave :139 unchanged. Add an assertion `CONTRACT['customer'] === ['name','is_lead','has_service','standing']`, plus a value check: only the six values travel, and anything else is dropped. List test_prospect_sales.php :75-102 and :233-244 among the tests that must pass untouched with the switch off.

##### VU-30 · gap · major

- **Body:** §Z.2.2 ('On the sales lines it builds the context again through BrainContext::build')
- **At 3767406:** workers/AiReplyWorker.php:734-759, 1275-1299, 901-911
- **Finding:** Since 5.18.108 the sales context carries products.fees under quote_fees_enabled (BrainContext.php:73-76, :232-245; FeeProducts::split in loadCatalogue W:901-911). QF's guard derives its permitted fee sums from $ctx['products']['fees'] of the context askBrain receives (W:1275-1299). The rebuild must therefore keep the full input array of W:737-759: products via salesCatalogue, message, history, location, voice, line_owner, quotation and turn. Re-running buildContext instead would re-run FeeProducts::split, connectionQuoteOffer (W:731/W:2490, which resets quoteFigures and can raise feeRefusalAlert) and quotedLookup (W:726).
- **Resolution:** State that the worker keeps the sales BrainContext::build input beside the context, in a per-turn property. Reset it in handle()'s reset block (W:212-218, beside QF's `$this->qfOpts = null;` at :218, on its own marked line). The recompute changes only customer.has_service and customer.standing, then calls BrainContext::build again. On support and accounts it patches the legacy $ctx['customer'] in place. Add a case: Parts U and E on, quote_fees_enabled on, the recompute runs → the guard still permits a fee total.

##### VU-31 · interaction · minor

- **Body:** §Z.2.2 posture table, U1; docs/77 §QF.6 (QuoteYes, PaymentClaim)
- **At 3767406:** workers/AiReplyWorker.php:331-335, 2633-2678, 2815-2833
- **Finding:** Part QF's YES or payment turn (W:334, conditions at W:2633-2678) answers with fixed text and never calls the model. On those turns neither the standing nor the posture applies, whatever the standing is. With the full layout on, a former customer's acceptance of the assistant's quotation is handled by QuoteYes before the model. U1's 'ESCALATE when they want to reconnect' governs only the model's turns. replyMeta writes no cq record when the turn escalates (W:2828), so a `former` reply that both quotes and escalates leaves no YES record, and the customer's next YES goes to the model.
- **Resolution:** Add one sentence to §Z.2.2. Add a US case: `former`, full layout on, price question → <<QUOTATION>> placed with a cq record; a YES next turn → QuoteYes's fixed reply. Whether Part E's existing customers ever reach QuoteYes is Part E's re-map question.

##### VU-32 · interaction · minor

- **Body:** §Z.2.2 `former` posture (U1), §Z.4
- **At 3767406:** lib/FeeProducts.php:62-67
- **Finding:** QF's archived-plan rule removes plans uCRM marks `archived === true` from the assistant's PLANS on Uganda (FeeProducts.php:62-67), and from the public feed (PublicPriceFeed.php:39). A former customer's old plan may be archived, so the model cannot quote it. The U1 posture's 'answer as you would a new connection … ESCALATE when they want to reconnect' already covers this. The win-back text names the service's own name (WinBack.php:47) and is unaffected.
- **Resolution:** Record it in §Z.4 as a known limit. No change.

##### VU-33 · gap · minor

- **Body:** §Z.1.2 step 3b (V3), step 7 (counts)
- **At 3767406:** lib/WinBack.php:57-60
- **Finding:** The design says 'isArchived true' and 'an absent flag counts as not archived'. 5.18.108's archived-plan rule reads exactly `=== true` (FeeProducts.php:66-67; PublicPriceFeed.php:39), while ClientSearchIndex reads the flag loosely (:85, :94). The design also does not say whether an archived skip or a could-not-read skip increments run()'s `skipped`, which the caller prints in 'Win-back done — sent=N, skipped=N' (customer_reminders.php:65). NA17's strict `['sent' => 1, 'skipped' => 2]` (:469) has neither case, so it does not settle the question.
- **Resolution:** Read `($client['isArchived'] ?? null) === true` exactly. Any other value means not archived, matching the QF plan rule. State that archived and could-not-read skips are counted in `skipped` (or not), as well as in their own counts.

##### VU-34 · gap · minor

- **Body:** §Z.1.2 step 4, step 6; §Z.1.4
- **At 3767406:** lib/WinBack.php:38, 51
- **Finding:** The old task's file guard (WinBack::oldKeys, :38; `isset($old[$key])`, :51) is relied on by test_reminders_one_path section 5 ('to8', :324): WB603 is named only in winback_log.json. The new per-client claim code must still honour it, and say what happens when one service of a client's group is in the old file.
- **Resolution:** Add to step 4: a WB<id> in winback_log.json counts as claimed. A group in which any in-window service is claimed or in the old file sends nothing. Section 13's re-pointed copy still drops both the dedup check and the claim.

##### VU-35 · gap · minor

- **Body:** §Z.2.2 support service lines; 'Off, the prompt is byte for byte today's'
- **At 3767406:** lib/DishNetAiBrain.php:1894-1903
- **Finding:** The posture and the DATA line are keyed on customer.standing being present. The design does not say how the brain knows to print active/ended/suspended in place of 'status N' on the support number (DishNetAiBrain.php:1899). The brain does not read the switch. Part FW's deploy check A10/R16 (docs/80 §FW.3.9) compares promptPreview HMACs over twelve fixed conversations (scripts/deploy-5.18.108.sh:2371-2381). Those conversations carry no services and no standing, and the check declares each part's sentence replacements.
- **Resolution:** Gate the support status words on the same signal: standing present on ctx['customer'], or the worker mapping the status before the brain. Never make them unconditional. State that Part U declares no A10/R16 replacement and leaves the golden section G (24 prompts) unchanged. Add a weakened copy that maps the words unconditionally, caught by a switch-off case with services.

##### VU-36 · interaction · major

- **Body:** §K H0c (V on after the deploy), §Z.3 V1; docs/78 XT-O12/§XT.4.14; docs/80 FW-G1
- **At 3767406:** (n/a)
- **Finding:** Today win-back never sends (N-V3). Turning winback_ended_enabled on makes it send to former customers. Until Part XT's no_ai_tag_enabled is on, a client carrying 'No Auto Reply' is held only if staff put its numbers on Part X's list (XT-O12). FW-G1 stops the deploy for tagged clients only at deploy time.
- **Resolution:** Order H0c after XT's switch-on step, or state the accepted exposure in §K. The 5.18.109 deploy's after-only output prints each part's owner steps (docs/80 §FW.3.9), so §K H0b and H0c must go into that merged list, in that order.

##### VU-37 · gap · minor

- **Body:** §Z.1.2 step 2, §Z.2.2 (`lead`/`registered` = 'services read and none'); docs/78 §XT.4.2 (`[]`/`{}`)
- **At 3767406:** lib/CrmApiClient.php:486-488
- **Finding:** Part XT measured that `[]` and `{}` decode alike in CrmApiClient::request (:486-488 at 3767406). strictServiceRows treats an empty array as a real empty list. So a `{}` answer reads as 'no other service' in Part V (the win-back is sent) and as `lead`/`registered` in Part U. The same holds for an empty paged-list page (stop).
- **Resolution:** State it as an accepted limit (uCRM returns `[]` for an empty list), or record it in §Z.4. No code change is needed unless the owner wants it guarded.

##### VU-38 · gap · minor

- **Body:** §Z.1.2 switch-off line ('One extra line says Win-back off'), step 7 (counts)
- **At 3767406:** cron/customer_reminders.php:62-68
- **Finding:** cron/customer_reminders.php is in QF_HELD['F'] (tests/quote_followup/declared.php:176) and is R107-declared. The design does not say where the 'Win-back off' line and the counts line are written.
- **Resolution:** Log both from inside WinBack through $this->log, so the caller stays byte for byte. Its 'Win-back done — sent=N, skipped=N' line (:65) is unchanged.

##### VU-39 · gap · minor

- **Body:** §Z.2.2 (the switch), §Y.6 ('read every turn')
- **At 3767406:** workers/AiReplyWorker.php:2145 (freshConfig), 2643
- **Finding:** 5.18.108 reads its YES switches from a fresh configuration (freshConfig(), W:2643). Part U's switch has no stated read point.
- **Resolution:** State that customer_standing_enabled is read per turn from the worker's configuration, as Part K's and Part Q's switches are, or from a fresh read. Part E's switch should match.

##### VU-40 · gap · minor

- **Body:** §Z.1.4 'New cases (VB…)', §Z.2.3 'New cases (US…)', §L new test files
- **At 3767406:** tests/quote_followup/ (sections A…YB)
- **Finding:** No test file or runner section is named for Parts V and U. tests/quote_followup already has section 'U' (U_unjam.php, with UB1-UB7 weakened copies judged by the layered boundary) and section 'WB' (WB_burst.php).
- **Resolution:** Name the files, for example tests/quote_followup/VB_winback.php with mutants_VB.php, and US_standing.php with mutants_US.php. Choose section ids that collide with neither 'U' nor 'WB'. Declare them in R109_DECLARED.

##### VU-41 · gap · minor

- **Body:** §Z.2.2 (liveServices serves 'the support prompt'), §Y.3 C5
- **At 3767406:** lib/DishNetTools.php:158-180
- **Finding:** The support DATA block reads getCustomerServices' normalised keys: name, plan_name, status and active_to (DishNetAiBrain.php:1897-1901; DishNetTools.php:165-174). The design says liveServices' rows must have an integer id and status, but not that they keep this shape. Raw uCRM rows (activeTo, servicePlanName) would drop 'active until' and the plan names from the support prompt.
- **Resolution:** State that liveServices returns getCustomerServices' normalised rows, keeping `_raw`, or that the support branch normalises them before $ctx['services'].

##### VU-42 · gap · minor

- **Body:** §Z.4 'Other screens keep their own, contradictory status maps'
- **At 3767406:** lib/KitAttributeIntake.php:55
- **Finding:** A constant named LIVE_STATUSES already exists at 3767406: KitAttributeIntake::LIVE_STATUSES = [1, 2, 3], commented '1 active, 2 prepared, 3 suspended' (:54-55). Parts V and U must use ExistingCustomer::LIVE_STATUSES [1, 3] (Part E, not yet built). Nothing Part V or U wants is already built.
- **Resolution:** Add it to §Z.4's list of contradictory status maps. Tests reference ExistingCustomer::LIVE_STATUSES by class.

##### VU-43 · gap · minor

- **Body:** §K, §Z.1.2 step 5, §Z.2.2 settings; docs/80 §FW.3.3/§FW.3.9
- **At 3767406:** tools/set_config.php:187-207; lib/DishNetAiBrain.php:1832-1848
- **Finding:** Part FW also edits tools/set_config.php: the help texts of ai_fact_prices and ai_fact_kit_taxes at :187-207. It edits DishNetAiBrain.php around :1100 and the TAX rule, and the FEES block (:1832-1848). None overlaps Part U's sites (:216-249, :1673-1685, :1894-1903). Both parts declare entries in the shared r109_revert.php.
- **Resolution:** State that there is no overlap. Keep V/U's $FLAGS entries in their own marked block. Build order between FW and V/U does not matter for these files, but the r109 layer's declared reasons must name each part.

---

## The body: the draft as written (771a3c1, for 5.18.108), unchanged

What follows is the draft word for word. Read it with §R.0–§R.3 above, which win over it.

#### 77 — Uganda: a "Hi" after a price reply, a same-day reminder, name and email, and leads (5.18.108 draft, carried from docs/76 on 25 November 2026)

**Status:** DRAFT; nothing is built. Parts H, S, N and L are carried over, re-mapped against 5.18.107 on 3 Dec and
reviewed nine times since; each finding is cited where it was applied (the third review's as R3-… and NL-Y…, the
fourth's as R4-… and NL-Z…, the fifth's as R5-… and NL-5-…, the sixth's as R6-… and NL-6-…, the seventh's as RV7-…
and NL-7-…, the eighth's as RV8-… and NL-8-…, the ninth's as RV9-… and NL-9-…). The ninth found nothing major, and
**the tenth (3 Dec, on `7c8f80d`) found nothing at all**: the review of these four parts is complete.
Part E (§Y) was designed on 2 Dec and reviewed four times (§Y.14–§Y.17). Parts V and U (§Z, win-back and a customer's
standing in the prompt) were asked for and designed on 3 Dec, and reviewed three times (§Z.6–§Z.8).
Part QF (the AI quotation carries the staff summary's fields: fees, monthly support, payment, Reply YES) was asked
for and designed on 10 Dec, reviewed four times, and lives in its own file: `78-uganda-quotation-fields-5-18-108-draft.md`. **Re-scoped 11 Dec (owner: "QF alone first (Recommended)"): 5.18.108 ships Part QF alone; every other part of this draft (H, S, N, L, E, V/U) moves to 5.18.109, unchanged.**

- **Why this file exists.** On 25 Nov the owner split the next version in two. 5.18.107 keeps the quotation built in
  code (Part Q), quoted customers (Part K), the "assistant off" list (Part X), F-1, F-7, F-8 and the week's items
  (docs/76). **5.18.108 gets Parts H, S, N and L** (and Part E, §Y, asked for on 28 Nov and designed on 2 Dec), carried here from docs/76 as it stood on 21 Nov after
  six reviews. The part sections, the step bodies and the decisions are word for word; §L and §P are word for word
  apart from one paragraph docs/76's review 7 found dropped and restored; §N is a selection. Review 7 (docs/76 §R.9,
  R7-R11) also corrected the step numbering below, one stale release number (§H.3) and two §N values.
- **The section letters are docs/76's**, kept so that every cross-reference still resolves: §C (Part H), §F (Part S),
  §G (Part N) and §H (Part L) are here. **A reference to any other section (§A, §B, §D, §E, §I, §J, §X, §R, …) means
  docs/76's.** The parts of §K, §L, §M, §N, §O and §P that belong to these four parts are collected at the end of this
  file under their own letters. Part E keeps its tests, decisions and limits in §Y.10–§Y.12; §K (step H0), §M (M0)
  and §N point to it.
- **Before 5.18.108 is built**, this draft is re-mapped against 5.18.107's code and reviewed, for three reasons:
  - it was written against `release/5.18.106`, and 5.18.107 changes the reply path it builds on (Parts Q, K and X, and
    the week's items in docs/76 §W, among them one reply per burst of messages);
  - **migration 092 is now Part X's alone** (`wa_no_ai`). `wa_price_hi` (§C.2) and `wa_conversations.lead_ask_at`
    (§G) move to 5.18.108's own migration, **093** (5.18.107 shipped 092 as its last);
  - **`turn.lead_ask` (§G.2) is not built in 5.18.107.** 5.18.107 adds the `turn` leaf with one boolean,
    `quotation_offer`. Part N adds `lead_ask` to it.
- **What review 6 asked for here and was never reviewed** (docs/76 §R.7): the changes in §B.6, §H (the switch list,
  §H.1, §H.10), O1b, O1c and these parts' tests.
- **The owner's decisions for these parts were answered on 3 Dec** (§O): O1, O1b, O1c, O2, O3, O4, O5, O6, O8, O9,
  O12, O14 (added by the re-map), O16 (added by its third review) and O17 (its eighth), every one as recommended. Part E's E5–E10 were
  answered on 3 Dec too (§Y.10), and V3 (win-back skips an archived client) on 5 Dec (§Z.3). O7, O10, O11 and O13 were answered on 25 Nov (docs/76 §O).
- **Scope:** Uganda only (`StaffJobsGate::applies`), each part with its own switch, off by default; South Sudan byte for
  byte unchanged. 5.18.108 is cut from 5.18.107 and can be deployed only after it.

Paths below are relative to `dishnet-hybrid-sudan/` unless they start with `docs/` (this repository's root `docs/`).

**Asked for** (owner, 18–20 Nov; paraphrased, no customer data; numbered as in docs/76):

1. **A "Hi" after prices.** After the assistant gives prices, if the customer does not answer within 4 minutes, send a
   short "Hi" from our side, so the customer feels a person is there. Choices recorded on 20 Nov:
   - the text is a setting, default "Hi";
   - an on/off switch, off until the owner turns it on;
   - at most once per conversation;
   - silent if the customer wrote back, a colleague replied or took over, the customer said STOP, or the number is staff;
   - the same sending limits as the reminders;
   - every send logged.
3. **A same-day reminder**, instead of the first reminder only after 24 hours.
4. **Name and email:** ask for them after 4–5 messages.
5. **uCRM leads.**
   - Create one also for a customer who gave only their number, filed under the number until a name arrives.
     *(3 Dec, O17: in uCRM the client is called "Customer" until a name arrives, with the number on its contact; the
     plugin's Leads page files it under the number.)*
   - Set the client custom attribute **Lead source** (key `leadSource`, attribute 8, not visible in the client zone) to
     "WhatsApp (online)".
   - Fix the three gaps: a late name, a late email, an existing client matched by phone.

---

## C. Part H — one "Hi" after a reply that gave prices

### C.1 What counts as "a reply that gave prices"

The turn counts as priced when **any** of these holds:

- **Text.** `guardReply` sets `$ai['priced']` at the end of every path that returns a reply to send:
  - **When it is computed.** On `guardReply`'s final return. In 5.18.107 that is after any Part Q block (W:960-963),
    `PlanFenceGuard` (:971), `KitTaxNote` (:982), W.3's office line (:994-1000) and Part K's `quotedTurn()` (:1004).
    So it describes the text actually sent. The guard-block and catch returns are never priced. *(Re-mapped 3 Dec,
    H-05.)*
  - **Where it is written** *(review 3, R3-H1)*. The final `return $this->quotedTurn($ai, $ctx, $prompt);` (W:1004)
    becomes `$ai = $this->quotedTurn(…);`, then the flag, then `return $ai;`. The weakened copy KRM6 anchors on that
    return line (`tests/quote_followup/mutants_KR.php:27-32`), so it is re-pointed (§L).
  - **The test.** An amount read by `ReplyPrivacyGuard::amountsIn($reply, plain)` is in **`permittedPrices()`**, or in
    this turn's **block figures**. `permittedPrices()` is a new helper split out of `permittedAmounts()`, which reuses
    it, so the guard's allowlist is unchanged. The block figures are §D.6's separate list.
  - **The move is verbatim** *(review 4, R4-H4)*. The moved lines keep their text, their indentation and the
    `$values` name, and `permittedAmounts()` calls the helper rather than keeping a copy. Weakened copies in
    `tests/test_ai_indoor_routers.php:345-351` and `tests/test_ai_unlimited_and_network.php:533-538` anchor on those
    lines, each of which must occur exactly once.
  - **What `permittedPrices()` holds.** Catalogue-derived values only:
    - hardware and accessory prices and their permitted subset sums;
    - the network-equipment and access-point/router multiples;
    - plan prices ×1–12.

    Never the customer's words, the prompt's digit runs, the customer, account, services, customer-phone or push-name
    walks, or any other scalar. So a payment number, the office number or a figure the customer typed never makes a
    reply priced.
  - **An account figure is not a price** *(H-02)*. With `ai_sales_on_all_numbers` on, the accounts and support numbers
    load the catalogue too (W:604, :619). A balance or an invoice for N months of a plan equals a plan price × N, so
    **every amount anywhere in this turn's `$ctx['account']` and `$ctx['services']`** (balance, an invoice's total and
    amount due, the last payment, a service's own price, their `_raw` included), compared on absolute value, never makes
    the reply priced. The balance is negative for a customer in credit (`lib/DishNetTools.php:255-266`), which is why
    Part K's floor compares `abs()` (W:2317) *(review, H-02a)*.
  - **A turn with a live quotation is never priced**: any turn on which `quotedLive() !== null`, whether Part K
    refused, the floor replaced the reply, the pointer went, or the floor let a reply through (W:2256-2265).
- **Quotation.** `ConnectionQuote::build()` returned ok and its block was placed. Never `COLLEAGUE_LINE`, which goes
  through the same branch and escalates (W:2463, :2473).
- **Flyer.** `maybeSendFlyer()` now returns the plans flyer row it **stored** this turn (its id and time), or null.
  - The turn counts when a row came back. `$ai['send_flyer']` is never read for this: it stays set when the flyer was
    skipped (no file, the cooldown, a failed send).
  - The flyer counts because it carries the plan list, and the FLYER rule tells the model to keep the text short
    (`lib/DishNetAiBrain.php:626-633`).

**Not priced:**
- a `SAFE_FALLBACK` reply;
- a turn that escalated, since a person owes this customer an answer;
- a turn with a live quotation (Part K);
- a voice acknowledgement;
- a photo or document by itself: the prompt ties neither to prices (`lib/MediaLibrary.php:274-312`). A priced text reply
  that also sent one is still priced; the anchor follows it (below);
- a reply that may have been sent (it returns before the bookkeeping, §B.1).

**The anchor** is the turn's **last stored outbound row of any kind**: the text, photo, document or flyer row, whichever
has the highest id. *(H-01: in 5.18.107 the photo and document rows are stored after the text row and before the flyer,
W:399-411, so anchoring on the text row would let gate 3 see them and end every such "Hi" as `superseded`.)*
`maybeSendPhoto` and `maybeSendDocument` return the row they stored, as `maybeSendFlyer` does.

### C.2 The record — `wa_price_hi` (migration 093)

**One row per priced turn:**
- **who and where:** `id`, `conversation_id`, `channel`, `phone` (international digits);
- **the turn:** `inbound_message_id`, the priced turn's own inbound row, found by the event's `wa_message_id`;
- **the anchor:** `anchor_message_id` UNIQUE, `anchor_at` (UTC), and `due_at` = anchor + `price_hi_minutes`;
- **the claim:** `claim_token`, `claimed_at`, `send_started_at`;
- **the outcome:** `outcome` (`NULL` · `claimed` · `sent` · `skipped` · `failed` · `uncertain`), `reason` (a fixed code),
  `wa_message_id`;
- **when:** `created_at`, `settled_at`.

**Where it is written.** In `AiReplyWorker::handle()`'s never-throw section, **after the photo, document and flyer steps
(after W:411) and before the lead block (W:412)**, so the flyer's outcome is known. In 5.18.107 the section continues
after the lead block with Part K's alert (W:465) and the hand-over (W:467-475).

**What it must have.**
- `handle()` keeps the id `storeMessage()` returns for the text row. If that is null, the row is looked up by
  `wa_message_id`.
- **If the anchor row, or the turn's inbound row, cannot be found, no `wa_price_hi` row is written.** Neither id is
  ever null.

**When it is written.** Only on Uganda (`StaffJobsGate::applies($config, $dataDir)`, review 7, RV7-2), when the switch is on and `convId > 0`. An error writing it costs the "Hi", never the
reply.

**Any later reply settles a pending row.** Every AI reply on the conversation, priced or not, settles a still-pending
row as `skipped: superseded`, from the same section, **under the same Uganda check** *(review 8, RV8-H2)*.

**Its own try.** The write and the settle sit in a `try` of their own inside the post-send block (W:371-478). That
block is one `try` whose `catch` (W:476) would otherwise skip the lead capture, its `crm.lead.sync` emit (W:415-460),
Part K's alert (W:465) and the hand-over (W:467-475). So a failure here costs only the "Hi"; the reply has already
been sent (W:343). The settle needs this as much as the write: it runs on every reply, escalated and Part K turns
included, which are never priced *(review 9, RV9-H1)*.

**One seam** *(review 9, RV9-H2)*. The write and the settle go through one object that a protected factory on
`AiReplyWorker` returns, with every statement passing through one method, as `burst()` (W:1787-1795) and
`BurstMerge::run()` (`lib/BurstMerge.php:178`) do. A test subclass, as `tests/quote_followup/wb_worker.php` does
for the burst, can then record and count the statements, and make the write or the settle throw.

**The phone is erasable** *(H-11)*: `wa_price_hi.phone` gets an erase-only trigger, as 089's ledger tables have
(`was_phone_erase_only`, `wsm_phone_erase_only`), and `sf_erase` (`tools/sales_followup.php:770-826`) blanks it with
its own count line. **`sf_erase` also settles every unsettled row of that phone `skipped: erased`**, and the pass
refuses a row whose phone is blank. `sf_erase` records no opt-out and leaves `wa_conversations.phone` as it is, so
gate 12 alone would not stop it *(review 2, RH-2)*.

**The migration** follows 089–092:
- it checks itself into `_schema_checks`;
- its comments and statements obey the splitter's rules;
- there is no `CREATE` or `INDEX` in the self-check.

### C.3 The timer — exact when possible, master as the safety net

1. **Sleepers, spawned by `run_worker.php`, never by `handle()`.**
   - `handle()` records each distinct **15-second bucket** among the `due_at` values it writes during the run.
   - After `AiReplyWorker::run()` returns, when WorkerBase has already released its lock, `run_worker.php` spawns one
     `php cron/price_hi.php --wake <due_at>` per recorded bucket. It uses the webhook's `@exec` pattern
     (`evo_webhook.php:517-555`, `@exec` at :550).
   - The spawned shell **closes every descriptor above 2 before it execs PHP**, so a sleeper never keeps a lock its parent
     held. That includes master's own lock, when `run_worker` runs inside master.
   - Uganda only. South Sudan's `run_worker.php` spawns nothing.
2. **The script.**
   - It **refuses a `--wake` more than 30 minutes away, judged on the requested `due_at` before any rounding**. Since
     `price_hi_minutes` is at most 30, it never refuses a legitimate wake.
   - It sleeps until the **end of that wake's 15-second bucket**, then runs one pass. The pass handles every row due by
     then.
   - A per-bucket lock file keeps it to one sleeper per bucket.
3. **Master.** A Uganda-only job, `price_hi` (interval 60, so every cycle), runs the same pass. A row waits for master only
   when its sleeper died or its spawn failed. It is then about 5 minutes late, still inside the 10-minute lateness limit.
   - **Its place in the list** *(review 5, R5-H2)*: before `notify_retry`, next to `ai_reply`
     (`cron/master.php:194`). Ruling R1's four lines then stay last, straight after `notify_retry`, as
     `tests/test_cron_keepalive_order.php:100-102`, `tests/wa_offers/I_job.php:79-85` (I03) and the offers switch's
     own precondition (`lib/OfferSwitch.php:512-527`, `master_lines`) require. The job is not appended at the end,
     although master's comment there (`:303-307`) invites it.
4. **One pass at a time**, under `flock` on the job's lock. The order inside a pass, as `OfferSender` does it:
   1. **The stale sweep, two-sided** (`OfferSender.php:261-272`):
      - a row `claimed` for longer than one send can last **with `send_started_at` set** is settled `uncertain`
        (`stale_claim`) and never sent;
      - one **without it** goes back to `NULL`, since it never reached WhatsApp.
   2. **The claim.** Each due row is claimed with a token: `UPDATE … SET outcome = 'claimed', claim_token = ?,
      claimed_at = … WHERE id = ? AND outcome IS NULL`.
   3. **The gates.** Gates 1–14 (§C.4) run on the claimed row. A skip settles it `WHERE id = ? AND outcome = 'claimed'
      AND claim_token = ?`.
   4. **The release.** Gate 15 (spacing or the hourly cap), and gate 9 when the assistant-off list cannot be read
      *(H-07a)*, **release** the claim, setting `outcome = NULL` under the
      token. The row is pending again, and gate 2 or a later reply can still end it.
   5. **The stamp.** `send_started_at` is stamped under the token **immediately before** `sendText`.
5. **Too late is never.** A row due more than `price_hi_max_late_minutes` ago (default 10) is settled `skipped: too_late`
   and never sent.

### C.4 The gates, run on the claimed row in this order

| # | Gate | Code |
|---|---|---|
| 1 | switch off, not Uganda, `ai_enabled` off, or the sending ledger off (`wa_send_ledger` not `on`): gates 14 and 15 read `wa_auto_sends`, which is written only while the ledger is on | `off` |
| 2 | more than `price_hi_max_late_minutes` past `due_at` | `too_late` |
| 3 | any outbound row with an id above `anchor_message_id` on **any conversation of the phone that is not category `staff`**: assistant, plugin (a quotation sent on the support number included) or agent | `superseded` |
| 4 | the customer wrote, in either way: (a) an inbound row with an id above `inbound_message_id` on any conversation of the phone; (b) a `wa_seen_marks` row with direction `in` for the phone, on any channel, with `seen_at` at or after the priced turn's inbound row's `created_at`, the same window as (a); both are written with `datetime('now')` (`migrations/089:147`, `lib/ConversationService.php:784-785`) *(review 8, RV8-H1)*. No time clause on (a): ids are what order them | `replied` |
| 5 | a person acted: `HumanTakeover::since($pdo, $phone, $convIds, anchor) !== null`, which is time-bounded (§I.1) | `person` |
| 6 | the AI's pause is running (`human_active` and within `wa_human_cooldown_minutes`) | `paused` |
| 6b | the conversation is in state `needs_human`: a person owes this customer an answer, as `FollowUpPolicy::mayAutoSend` already rules (`:133-136`). Production held 452 such conversations on 3 Dec *(H-03)* | `needs_human` |
| 6c | the conversation's `status` is not `active`: a colleague closed or archived it in the Inbox, **at any time**, which writes no message or event (`includes/api/api_whatsapp.php:437-443`). Nothing reopens a closed chat: a new message finds the row as it is (`lib/ConversationService.php:228-244`), and the assistant keeps answering there, since `handle()` never reads `status`. So a chat ever closed never gets a "Hi". The enquiry ladder opens no new follow-up on such a chat (`cron/followup_scan.php:111`), though one already open goes on, as today *(review 2, RH-1; review 3, R3-H2; review 4, R4-H1)*. **A second writer:** `cron_wa_bot.php:46-52` closes every chat silent for 24 hours. It is commented out of master (`cron/master.php:229`) but could run from a crontab; if it runs, no returning customer ever gets a "Hi" (§N) *(review 4, R4-H2)* | `closed` |
| 7 | an `ai.reply` or `ai.voice_ack` for any conversation of the phone is `pending`, `processing`, or `failed` with attempts left | `busy` |
| 8 | a live quotation for the phone, or `unknown`, when Part K's switch is on (`QuoteInPlay::forPhone`); this fails towards fewer messages | `quoted` |
| 9 | a colleague's or staff number (`ColleagueNumbers`, `StaffDirectory`), or a number on the "assistant off" list (Part X, `NoAiList::listedId`). **A list that cannot be read releases the claim**, as gate 15 does, so a later pass retries and gate 2 ends the row; it is never sent *(H-07)* | `staff` / `no_ai` |
| 10 | `AutomationPolicy::refusal()` not empty | `policy` |
| 11 | `OwnedNumberHold` holds the channel | `held` |
| 12 | `ContactOptOut::blocks(phone, channel, CLASS_PROACTIVE)`, which is what STOP records | `opted_out` |
| 13 | outside the reminders' window, `FollowUpPolicy::withinSendingWindow` (Monday to Saturday, 08:00–20:00), unless the owner chooses otherwise (O2) | `window` |
| 14 | another row of this conversation (`id <> ?`) **sent, uncertain or claimed** within the period of decision O1; then, if the owner chooses O1b, an automated message of the person kinds already went to this phone today (`phone_today`, `lib/WaSendBudget.php:319-326`); then, under decision O1c, the daily limit for the "Hi" | `once` / `phone_today` / `daily_cap` |
| 15 | the handset's ledger spacing or hourly proactive cap not met, read from `wa_auto_sends` as `WaSendBudget::claim` reads it (`:275-317`) | **releases** the claim (§C.3.4) |

### C.5 The send, the row and the ledger

1. **The send.** `EvolutionApiService::sendText($channel, $phone, $text, ContactOptOut::CLASS_PROACTIVE)`. A STOP then
   blocks it at the transport as well.
2. **On success:**
   - **Claim the echo first** (`EvoWebhookGuard::claim`, as `followup_send.php:358-365` does). An unclaimed short "Hi" is
     stored as "Team" and sets `human_active` for good.
   - **Then store it:** direction out, role **`assistant`**, agent **`DishNet AI`**, the `wa_message_id`, metadata
     `{source: price_hi, price_hi_id}` passed as an array, so `storeMessage` encodes it once (H-11).
   - **Record it in the ledger:** `WaSendBudget::record($handset, 'other', 'price_hi:<id>', 'sent', ['wa_message_id' =>
     <the send's key id>])`. Every existing caller passes the id, because `HumanTakeover`'s "not ours" exclusions key
     on it (`lib/HumanTakeover.php:174-190`). Without it, a "Hi" echo stored as "Team" would read as a person acting
     *(review 2, RH-3)*.
   - **Settle the row** `sent`.
3. **On failure:** the row is settled `failed`. It is never retried.
   - **Refused by the send policy** (`EvolutionApiService::policyRefused`) → `skipped: policy`, **no ledger row** (a
     recorded ref would make `record()`'s INSERT OR IGNORE drop a later real one, as `followup_send.php:338-349`
     explains), never retried *(H-09)*.
   - **Suppressed by an opt-out at the transport** → `skipped: opted_out`, no ledger row.
4. **When it may have been sent:** the row is settled `uncertain`, and the ledger row is recorded as may-have-been-sent
   (with `wa_message_id` whenever the answer carried one),
   as `followup_send` and `VoiceAck` do, so spacing counts it. It is never sent again. The remaining risk is in §P.
5. **A colleague's typed "Hi" is never treated as automation**, however much it looks like `price_hi_text`.

**Why not a new ledger kind.** `wa_auto_sends.kind` is fixed by a CHECK (089:86-100). Rebuilding the append-only ledger
under its `was_never_deleted` and `was_identity_fixed` triggers would put the record of every automated send at risk.

**What being `other` means.**
- It is not proactive (`WaSendBudget::PROACTIVE`).
- It counts in every claimer's spacing (`:275-283`).
- It does not count in the proactive caps or `phone_today`.

**So:**
- **A "Hi" never cancels or skips another sender for the day.** It is not proactive, so it counts in neither the caps nor
  `phone_today`. Billing reminders, win-back and briefs are record-only and are never deferred.
- **It can delay one.** Every claimer on the same handset is deferred `spacing` until the "Hi" row's `claimed_at` plus
  `wa_send_gap_min_s` (default 60 s). This holds whichever customer that claimer is for. The claimers wait for their next
  pass: quote chase steps, claim-mode enquiry follow-ups (`followup_send`, up to about 300 s later), offers (released to
  `retry_at`), the staff daily list and voice acks.
- Gate 15 holds the "Hi" to spacing and the hourly cap. Gate 14 adds O1b's per-person rule and O1c's daily limit, if the
  owner chooses them.
- **Without O1c, the "Hi" is bounded only** by the window, by spacing (about one a minute per handset), by the hourly
  gate when other senders have filled the hour, and by O1. That departs from the recorded "the same sending limits as the
  reminders", so O1c asks the owner.

### C.6 Settings, screen, tool, log

| Key | Default | Notes |
|---|---|---|
| `price_hi_enabled` | off | refuses to turn on while `wa_send_ledger` is not `on` (gate 1) |
| `price_hi_text` | `Hi` | at most 160 characters; **refused if it contains a digit, or if `EmailReplyPolicy::scanForEscalation` matches it**: the stored "Hi" is in the 60-message thread the follow-up gate scans, so an escalation word would close every enquiry follow-up as `escalated` *(H-08, as Part E's §Y.6)*. A matching stored value falls back to `Hi` with a warn line |
| `price_hi_minutes` | 4 | 2–30 |
| `price_hi_max_late_minutes` | 10 | 1–60 |
| `price_hi_daily_cap` | — | only under O1c (b): the "Hi"'s own daily limit per WhatsApp number |
| period (O1), window (O2), per-person rule (O1b), daily limit (O1c) | — | the owner's decisions |

**O1c in the code's terms.**
- **Option (a)** counts, inside gate 14 only, on the handset and the Kampala `local_day`:
  - the proactive rows of `wa_auto_sends` (`proactive = 1`);
  - plus the "Hi"'s own rows (kind `other`, `ref LIKE 'price_hi:%'`).

  It skips the "Hi" once that count reaches `wa_send_daily_cap` (default 60), the ledger's per-handset daily cap. That
  cap counts **every proactive row, claimed or recorded** (the daily cap `WaSendBudget.php:308-316`, the hourly cap
  `:299-306`; `PROACTIVE` at `:40`): quote chase steps, offers, follow-ups, payment reminders, **win-back** (Part V
  turns it on), briefs and the staff list *(H-10, H-10a)*. In the recorded state no enquiry reminder
  claims: they run in record mode, limited only by `followup_daily_cap` (3 per number per UTC day, §B.5). Counting the
  "Hi" against that limit instead would allow about three a day per number.
- **Option (b)** counts only the "Hi"'s own rows against `price_hi_daily_cap`.
- **Either way** the count is read in the pass, so `WaSendBudget::claim()` and every other sender are unchanged. Both
  counts read `wa_auto_sends`, which is written only while the ledger is on; that is why gate 1 requires it.

- **Where they are set:** Engage → WhatsApp → AI setup, and `tools/set_config.php` (declared in `$FLAGS`).
- **The log:** one line per decision, with the conversation id and the reason code, **never the phone**.

### C.7 How the "Hi" meets the rest

- **Enquiry ladder.**
  - The "Hi" moves `last_agent_at` only. The ladder counts from `last_customer_at`, so the "Hi" neither resets nor
    blocks it.
  - A customer who answers the "Hi" starts a new quiet spell and closes any open follow-up (CASE C,
    `cron/followup_close.php:53-58`).
  - Since the "Hi" never cancels another sender, **a customer can get a "Hi" and a same-day reminder on the same day.**
- **Quote chase and offers** are never cancelled by the "Hi". At most one spacing gap or their next pass delays them.
  With O1b, the "Hi" yields to them when they went first.
- **Part X:** a number on the "assistant off" list never gets a "Hi" (gate 9). A priced reply cannot happen there anyway:
  the assistant does not answer.
- **Quotations.**
  - A quoted customer gets no "Hi": a turn with a live quotation is never priced (§C.1), and gate 8 skips a live
    quotation at send time.
  - Gate 3 skips the row when a quotation is sent on the support or accounts number during the wait.
- **Part E** *(H-04)*.
  - While C1–C5 hold, an existing customer's turn returns before `askBrain`, so no reply to them is ever priced.
  - Their fixed reply follows a new inbound row, so gate 4 ends any pending row, and it is stored as an assistant row,
    so gate 3 does too.
  - The assistant can still answer an existing customer, and may price:
    - when C1–C5 fail: an E4 outage, a failed services read, conversation 0, an ambiguous identity, or the switch off;
    - and, with C1–C5 holding, when Part E's claim cannot be written (A2).

    Gate 6b holds the "Hi" only where Part E's mark is on **this** conversation. It is never on a `human_active` chat
    (about 16 % on 3 Dec), where Part E does not mark, nor on another conversation of the same phone *(H-04a)*.
- **The five salesperson lines** *(HS-12)*. They are staff-owned channels, so `OwnedNumberHold` holds them (gate 11)
  unless `wa_followups_on_owned_numbers` is on. Neither the "Hi" nor the same-day reminder goes there while it is off.
- **A chat a colleague once answered** *(HS-13)*. It stays `human_active` (§Y.2, about 16 % on 3 Dec). It can still
  get a "Hi", because gate 6 is timed (5 minutes in production). It never gets an enquiry follow-up, the same-day
  reminder included, because the ladder's check is untimed (`cron/followup_scan.php:112`).
- **A chat ever closed in the Inbox** *(review 3, R3-H2)*. Gate 6c is untimed, and nothing sets `status` back to
  `active`, so such a chat never gets a "Hi", although the assistant still answers and prices there. No new enquiry
  follow-up is opened there (`cron/followup_scan.php:111`), but one already open when the chat was closed goes on,
  Part S's step included, as today: only the scan reads `status` *(review 4, R4-H1)*.
- **Burst merge** (on in production) *(HS-14)*. A burst merged into one priced reply writes one row, whose
  `inbound_message_id` is the newest event's row. An older event carried by a newer one writes and settles nothing.

---

## F. Part S — a same-day reminder

### F.1 The schedule becomes a function

`FollowUpPolicy::schedule(array $config, ?string $dataDir): array` replaces the constant's readers:
- on Uganda with `followup_same_day_enabled` on: `[1 => N, …]`, with N = `followup_first_hours` (default 3, range
  1–12), in the shape the owner chooses (decision O3);
- otherwise: `[1 => 24, 2 => 72]`, exactly as today.

**South Sudan does not change.**

**How it reaches the readers.** `FollowUpService` is built with a PDO only, at 14 production sites. So the schedule is
passed in where it is needed, and the constructor stays as it is:

| Reader | How it gets the schedule |
|---|---|
| `open()` | from `cron/followup_scan.php:195`, passed in |
| `recordSend()` | from `cron/followup_send.php:419`, passed in, for its `nextDueAfterSend` call (`lib/FollowUpService.php:780`) |
| `cron/followup_scan.php:119` and `isFollowable` (`lib/FollowUpPolicy.php:404`, called at `followup_scan.php:149`) | from the config |
| `FollowUpPolicy::dueAt` | takes the schedule as a parameter. `open()` passes what it got from the scan; `nextDueAfterSend` passes what it got from `recordSend`, both for the customer anchor and in its gap lines (`:264-265`) |
| `cron/followup_run.php` (the WAIT cap at `:189-192`) and the evaluator's same-day flag | from the config *(review 2, RS-2)*. **The run works the flag out**, from `$ugRun` (`StaffJobsGate::applies($config, $dataDir)`: the gate needs the data directory, `lib/StaffJobsGate.php:9-11`), the switch and `$fu['last_customer_at']`, and sets it in a field of `$fu` on a line before the `evaluate()` call. The evaluator's constructor (`lib/FollowUpEvaluator.php:36-40`) is unchanged, and its prompt reads only that field *(review 4, R4-S2)*. The call at `:175` is unchanged, because `tests/test_pilot_safety.php:594-599` anchors on it *(review 3, R3-S1)*; so are the lines `tests/quote_followup/mutants_U.php:245-255` anchor on |
| `tools/followup_doctor.php:88`, `:108` and `:113` | the same config as `:88`: the candidate query, the "qualifies N h after" message and the `isFollowable()` call |
| the training page (`tabs/help/training.php:340`) and the owner's report (repository-root `scripts/enquiry-followup-report.php:290-325`, not under the plugin) | text and query updated |

**`nextDueAfterSend` uses the schedule passed in for both the customer anchor and the floor.**
- **The "replace" shape `[1 => N, 2 => 72]` only:** step 2 comes no earlier than 24 h after the step-1 send.
- **Everywhere else** the gap formula stays: send + (SCHEDULE[n] − SCHEDULE[n−1]).
  - With `[1 => 24, 2 => 72]` that is 48 h, checked by value on South Sudan and on Uganda with the switch off.
  - Under the "add" shape `[1 => N, 2 => 24, 3 => 72]` every step uses it: step 2 comes at send + (24 − N), and step 3
    at send + 48 h.
- **Under "add",** the per-row `max_attempts` written at `:125` is the Uganda value, because the gate and the close job
  read only the row.

### F.2 What "same day" gives in practice

- A customer who writes at 10:00 gets the reminder at about 13:00 (N = 3), once the run has judged it.
- A customer who writes after 17:00 gets it at the next opening, 08:00 the next working day. The window is unchanged.
- **Who it reaches** *(re-mapped 3 Dec, HS-12, HS-13)*. Only chats no colleague has ever answered: the ladder's check
  on `human_active` is untimed (`cron/followup_scan.php:112`), and about 16 % of conversations were `human_active` on
  3 Dec. And not the five salesperson lines while `wa_followups_on_owned_numbers` is off (`OwnedNumberHold`).
- **Part E** *(S-02)*.
  - After Part E's fixed reply, the existing customer counts as quiet for `isFollowable`, since either side speaking last
    counts (`lib/FollowUpPolicy.php:379-390`). So the scan opens a follow-up for them.
  - Under Part S the run asks the model about 3 hours later instead of 24.
  - The draft never sends itself: the content level is `account` for an `ai_identified` link, and the chat is
    `needs_human`. But it lands in the approval queue the same day and uses one of the run's limited model calls
    (`followup_run_limit`).
  - E3 keeps follow-ups running, so this is stated, not removed.

### F.3 At most one enquiry follow-up a day per person

With S on, the run and the sender refuse a second enquiry follow-up to the same phone on the same Kampala day, whatever
the ledger mode. The row is deferred to the next opening. Without this, every reply from the customer starts a new spell,
and each spell earns its own same-day reminder.

### F.4 Capacity: the owner must raise two numbers

- **`followup_daily_cap`** is **3 per number per UTC day** (recorded live). With a same-day step, the first three
  same-day reminders use the whole day's cap. O3 asks for the new value.
- **`followup_run_limit`**: 2 every 10 minutes judges 288 follow-ups a day, each a model call.

### F.5 The drafter

- **On a same-day step the evaluator's prompt says not to name the day of the customer's message at all**: no
  "today", "yesterday" or "this morning". The run decides it is a same-day step and passes that in `$fu` (§F.1);
  `cron/followup_run.php:175` stays as it is (R3-S1, R4-S2).
  - **Why a prohibition, not "it is today"** *(review 4, R4-S1)*. A draft can leave on a later Kampala day than it
    was written: an approved draft held for the window (`cron/followup_send.php:227-228`), a step §F.3 defers to the
    next opening, or an approval-only draft (§F.2) a person approves the next day. Nothing re-writes a draft before it
    is sent; its only age limit is `followup_max_age_hours` (`:207-209`). Wording that names no day stays true
    whenever the draft goes.
- A `WAIT` verdict on a same-day step is capped at the next step's due time where the WAIT's due is set,
  `cron/followup_run.php:189-192`. The evaluator's own clamp of `next_due_hours` (`lib/FollowUpEvaluator.php:238-240`)
  stays as it is. *(Re-mapped 3 Dec, S-01.)*

### F.6 Settings

| Key | Default |
|---|---|
| `followup_same_day_enabled` | off |
| `followup_first_hours` | 3 |
| `followup_daily_cap` | raised by the owner |

---

## G. Part N — name and email after N messages

### G.1 The count

The inbound rows of the conversation (`wa_messages`, `direction = 'in'`).

**Counted:**
- text rows;
- voice notes (`media_type = 'audio'`), whether the body is still `[AUDIO]` or already a transcript.

**Not counted:**
- the STOP message;
- the bare placeholders `[IMAGE]`, `[DOCUMENT]`, `[VIDEO]`, `[STICKER]`, `[CONTACT]` and `[OTHER]` (`lib/WaInbound.php:183-199`);
- a bare `[LOCATION]`; a readable pin (`[LOCATION] lat, lng …`) counts as text.

Reactions are never stored. `wa_conversations.message_count` cannot serve: it counts both directions.

**Burst merge** (on in production since 1 Dec) *(re-mapped 3 Dec, N-10)*. N inbound rows can arrive in one burst and
get one reply (W:315), so the question can come on the conversation's first reply. The count stays on inbound rows.
O9's question says so.

### G.2 When

The conditions fall in two groups.
- **Items 1–7 and 7b** are decided in `buildContext()`, before the model is asked. They set `turn.lead_ask`, which
  travels into the context as §D.4 describes, sales and legacy channels alike. The leaf controls only §G.3.2's "end
  without a question of your own" line.
  - **The leaf is merged, never assigned** *(N-1)*. In 5.18.107 the worker assigns `$ctx['turn'] = ['quotation_offer' =>
    true]` (W:701), and `BrainContext::CONTRACT['turn']` is `['quotation_offer']` alone (`lib/BrainContext.php:102`,
    built at :268-271). So W:701 becomes `$ctx['turn']['quotation_offer'] = true`, the worker writes
    `$ctx['turn']['lead_ask'] = true`, `CONTRACT['turn']` becomes
    `['quotation_offer', 'lead_ask']`, and `build()` carries each leaf on its own, only as a true boolean.
  - **After Part E's check, before `askBrain`** *(N-3, N-4)*, the worker runs Part L's `captureContact()` (§H item 1)
    and then re-checks item 3 strictly. If it fails, it drops `turn.lead_ask` and builds the context again, as Part U's
    recompute does (§Z.2.2). A turn Part E answers with its fixed reply therefore creates no lead and asks nothing.
  - **Part U's recompute** (§Z.2.2) also re-decides exit (b) and items 1–7b, and rebuilds `turn`.
  - **One order** *(review, NL-R8)*: Part E's check → Part U's recompute → `captureContact()` → strict item 3 (drop
    `lead_ask` and rebuild if it fails) → `askBrain`. The recompute therefore never sets the leaf again after the strict
    check dropped it, and `captureContact()` uses the exit (b) decided after the recompute.
- **Items 8–10** depend on the model's reply. They are checked again **after the guard**, before `lead_ask_text` is
  appended (§G.3.1).

The offer flag is never used as a stand-in for item 8. With Q on, that would switch Part N off on almost every prospect
turn.

1. **The LEAD instruction is in this turn's prompt.** One shared predicate, beside the prospect predicate, so the gate
   cannot drift from `buildSystemPrompt`:
   - `ai_lead_capture` is on;
   - `ai_qualification` is on;
   - the number sells;
   - the prompt is not in override mode with a non-empty custom text;
   - and `shopbot_ai_url` is empty: the external brain never gets the "no question" line, since `ShopBotPayload`
     carries no `turn` (`lib/ShopBotPayload.php:122-160`) *(N-9)*.

   Otherwise nothing could record the answer, so the question is not asked and `lead_ask_at` is not used up.
2. **The prospect test**, as one shared predicate that `prospectRules` and Part N both use. It takes explicit inputs,
   with three exits:
   - (a) a selling number;
   - (b) no identified customer;
   - (c) not an ambiguous identity.

   **On exit (b):** the worker decides it, because only the worker holds the client id and the lead store.
   - **Where it applies:** on every line with registry role `sales` (the sales number and the salesperson lines), the
     contract path (W:263, :570) *(L-4)*.
   - **What happens:** when the matched uCRM client is one this plugin created as a lead, the worker passes the brain a
     context **without `customer`**. That means the lead carries `crm_created_by_plugin`, the client is still a lead
     by **uCRM's own flag** (read as the next bullet says, never the context's `is_lead`, which folds in `clientType` 1
     and stays true after uCRM converts the client, L-4) or that flag is unreadable, and it has no service.
     `prospectRules` then works as for any prospect, and the sign-up posture is skipped (§H.4).
   - **uCRM's own flag** *(review 3, NL-Y2)* is read one way wherever this design reads it (here, §H item 4, O14 and
     Part U's standing):
     - `customer._raw.isLead` when uCRM's full record was fetched;
     - on the index-row fallback, `_raw.is_lead`. `identifyCustomerByPhone` keeps the index row when
       `GET clients/{id}` fails (`lib/DishNetTools.php:129-135`), and `ClientSearchIndex` derives `is_lead` from
       `isLead` alone (`lib/ClientSearchIndex.php:93`), so it is the same flag;
     - otherwise the flag is **unreadable**. For exit (b) and O14, a plugin-provenance client whose flag is unreadable
       counts as a lead: in a full outage both uCRM reads fail, which is the case exit (b) is for (§Z.2.2).
   - **With Part U on (§Z.2.2)** this exit is decided on the standing: provenance, a lead flag that is not false, and a
     standing that is none of `existing`, `former` and `other`.
   - **Support and accounts keep today's posture** for such a client: `customer` stays present, with no prospect block.
     Their legacy context also loads `account` and `services` for an identified caller, so dropping `customer` alone
     would contradict itself. An accounts prompt would say "not identified" next to an ACCOUNT block. Their CUSTOMER
     block never names the caller by their phone number (§H item 12, NL-5-1).
3. **Something will hold the answer.** **One rule decides "the lead that will hold the answer"**, for `captureContact()`,
   this item, item 6 and `capture()` alike *(review, NL-R2)*. On Uganda, `AiLeadService::linkedIndex` skips closed leads,
   as `LeadMatcher` does (`lib/AiLeadService.php:365-387`; `lib/LeadMatcher.php:45`). That changes 5.18.107's
   `capture()`: an answer on a conversation whose linked lead was marked won, lost or dead (`LeadMatcher::CLOSED`,
   `lib/LeadMatcher.php:24`) lands on the open lead, not the closed one. **With no open lead**, `existing()` finds
   none, so the creation floor decides (`lib/AiLeadService.php:149-152`): a qualified LEAD creates a new open lead, a
   won customer's included, where 5.18.107 enriched the closed lead *(review 4, NL-Z9)*. **It applies only while `lead_ask_enabled` or `lead_contact_enabled` is on** *(review 3, NL-Y10)*; with both
   off, `linkedIndex` and `capture()` are 5.18.107's. In `buildContext`, provisionally: a lead already exists for the phone, or
   `lead_contact_enabled` is on (Part L creates one). **Then strictly, after `captureContact()`** *(N-4)*: a lead that is
   not closed exists for this phone now (`LeadMatcher` skips closed leads, `lib/LeadMatcher.php:40-46`). If not,
   `turn.lead_ask` is dropped. Otherwise the answer could fall below the lead floor (`lib/AiLeadService.php:149-152`)
   and be recorded nowhere.
4. **The count** has reached `lead_ask_after` (decision O9, default 4).
5. **No conversation of this phone** has `lead_ask_at` set, so a person is asked once, whatever number they write to.
6. **The lead for this phone lacks a real name or an email.**
7. **No quotation in play** (when Part K is on): `quotedAnswer === null`, neither live nor `unknown`, as Part Q reads
   it (W:2411) *(N-7)*.
7b. **No colleague has replied in this conversation** *(N-5)*: `HumanTakeover::since($pdo, $phone, [$conv], start)` returns
   none of `team_message`, `inbox_reply` or `handset_media`, as Part E's form 2 reads it (§Y.5). **`start` is a fixed early time**
   (`1970-01-01 00:00:01`), so the whole conversation counts. A colleague can act before any counted inbound row:
   - opening the chat from the handset or the Inbox, or answering a first message that was a bare `[IMAGE]` *(review,
     NL-R1)*;
   - **sending a voice note, photo or document from the handset before the conversation exists.** That records only a
     seen mark, keyed by phone and channel, and the conversation is created later by the customer's first message
     (`evo_webhook.php:187-193`; `lib/ConversationService.php:246-249`). So even its `created_at` comes too late
     *(review 2, NL-X1)*. With a 5-minute pause in production and `human_active` never cleared, the
   assistant resumes 5 minutes after a salesperson's reply; without this item it could then ask that salesperson's
   customer for their name and email. The same item gates Part L's number-only creation.
8. **(After the guard.) The turn placed no Part Q block.** The question waits for the next eligible turn. `guardReply`
   sets `$ai['quotation_placed'] = true` only when the built block, not `COLLEAGUE_LINE`, was placed (W:960-962), and
   item 8 reads that field *(N-8)*.
9. **(After the guard.) The reply is not** a `SAFE_FALLBACK` (a guard block or a guard error), a Part K refusal or floor, a
   builder refusal at reply time, or an escalation (`$ai['escalate']` set).

10. **(After the guard.) Item 6 again**, against the stored lead merged with this turn's cleaned `$ai['lead']`: a name
   not equal to the phone and a valid email. A customer who typed both in the message that reached the count is not
   asked for them, and `lead_ask_at` stays empty. This turn's LEAD is merged only after the send (W:412-460), so the
   stored lead alone would still lack them *(review 2, NL-X2)*.

When items 1–7b hold, the worker sets **`turn.lead_ask`** in `buildContext()`. The question is appended only when the leaf
is set **and** items 8, 9 and 10 hold after the guard.

### G.3 How

1. **The question.** After the guard, when `turn.lead_ask` is set and items 8–10 hold, code adds `lead_ask_text` as the
   last line of the reply. Its default follows decision **O12**:
   - **(a), recommended:** "So we can send you a written quotation, may I have your full name and email address?"
   - **(b):** "So our team can follow up with you, may I have your full name and email address?"
2. **One question only.** On that turn the both-paths helper (§E.2.1) reads `turn.lead_ask` and adds: "this turn, end
   without a question of your own; the system adds one".
   - **It carries its own precedence** *(N-2)*, as Part Q's marker line does (`lib/DishNetAiBrain.php:645-646`): "In that
     reply this holds whatever else these instructions say, including any instruction to ask for a name or an email."
     In append mode the settings text comes last in the prompt (`:272`).
   - **The settings text's NAME AND EMAIL paragraph is removed by a guarded script, v11**, not by hand. It refuses unless
     the saved text is v10 by sha256 (`fb5bf654…bc2f`). It removes the paragraph at an anchor that must occur exactly
     once, keeps v10 at mode 0600, and mirrors both stores, as `scripts/assistant-text-v10.sh` did. **It also refuses
     unless the installed plugin is 5.18.108 and `lead_ask_enabled` is on**, as the v10 script refused on its version
     and switches (repository-root `scripts/assistant-text-v10.sh:19-21`): saved with the switch off, nobody would be
     asked (NL-R7) *(review 3, NL-Y8)*.
   - **The website chat reads the same text** *(review 3, NL-Y8)*. `web_chat.php` loads the same settings (`:76`) and
     builds the same brain (`:270`), which appends the custom text with no transport check
     (`lib/DishNetAiBrain.php:261-272`). So v11 also takes the NAME AND EMAIL paragraph out of the website's prompt,
     and nothing asks there instead: Part N runs only in the WhatsApp worker. **The e-mail drafter reads it too**
     (`cron/inbound_mail.php:67`; medium `email`, no transport, `lib/InboundMailWorker.php:254-258`), so its drafts
     lose the paragraph under either O16 choice *(review 4, NL-Z8)*. Decision **O16**. Under O16 (b), v11
     moves the paragraph, word for word, into a website-only addition (`bot_custom_instructions_web`, appended only
     on transport `web`), and the v10-restore empties that setting as it restores v10.
   - **Its result is checked** *(review, NL-R6)*. The text lives only on the server (the repository is public), so
     V11's hash cannot be fixed in review as V10's was. Instead the script saves only a result that is exactly v10 with
     that one paragraph removed: re-inserting the paragraph at its place must give V10 byte for byte. It records the
     result's sha256 beside the kept v10, and **the v10-restore refuses unless the saved text matches that record**, or
     is already V10.
   - **Its v10-restore** is a separate script behind a typed `RESTORE`. It is handed over separately, never in one
     block with the save (CLAUDE.md "Always").
3. **Marking it asked.** `lead_ask_at` is written **only when the question was actually appended**:
   - in the never-throw section after a successful send;
   - in its own try/catch, in the may-have-been-sent branch (W:356-365), when the text sent carried it.

   Otherwise it stays empty, and the question moves to the next eligible turn. That includes 5.18.107's F-7 branch: a
   reply an opt-out suppressed sends nothing (W:350-354) *(C-1)*.
4. **The answer** is recorded as today: `<<LEAD {name, email}>>` → `AiLeadService`. Part L makes a real name replace the
   number.
5. **What the answer turn sets off**, under today's prospect rules:
   - The model is told that a customer who wants a quotation sent by email is a hand-over. It confirms the team will
     send it, records `quote_requested` and the email in the LEAD line, and writes `<<ESCALATE>>` (or `<<QUOTE>>`).
   - The lead is captured first (W:412-460).
   - Then the conversation becomes `needs_human`, and staff are alerted at most once per 30 minutes.
   - Enquiry follow-ups, Part S's included, are drafted but not sent automatically. No "Hi" follows.
   - The AI does not pause, and open follow-ups are not closed as human: neither happens for `needs_human`.
   - Under O12 (a) this is the intended outcome: every answer becomes a quotation for the salesperson to send. Under (b)
     the neutral wording makes the hand-over less likely, but does not prevent it.
   - **With Part Q on** *(N-6)*, the offer flag is set on the answer turn too (W:2402-2434). The QUOTATION line
     (`lib/DishNetAiBrain.php:638-646`) would then compete with the prospect rule that sends an emailed quotation to a
     person (`:500-506`). **The QUOTATION line excludes "a quotation to be sent to an email address"**, so a reply to
     Part N's question that asks for one keeps the hand-over above.
     - **The exclusion carries its own precedence sentence**, as N-2's line does, because v10's QUOTATIONS paragraph is
       appended after it and still says to write the marker when offered *(review, NL-R3)*.
     - **It is added only while `lead_ask_enabled` is on, and only on WhatsApp**, so 5.18.107's Part Q prompt is
       unchanged at the deploy. The website chat sets the same offer leaf (`web_chat.php:405`), and the code keeps its
       prompt byte for byte: the exclusion is gated to transport `whatsapp` *(review 2, NL-X8)*. What v11 does to the
       shared settings text is §G.3.2's (O16).
     - The customer may also already hold the code-built quotation in chat; O12's question says so.

### G.4 Settings

| Key | Default |
|---|---|
| `lead_ask_enabled` | off; **needs** `ai_lead_capture`, `ai_qualification` and a prompt not overridden by custom text; the AI setup screen, the settings tool and the deploy script's A4 check report all three |
| `lead_ask_after` | 4 |
| `lead_ask_text` | the question in §G.3; **refused by `set_config` when `EmailReplyPolicy::scanForEscalation` matches it**, and a matching stored value falls back to the built-in text, as H-08 does. It is appended to a stored reply that the follow-up gate scans. A test pins that O12's two defaults match no word *(review 2, NL-X7)* |

Right after the switch is on, in the same step (§K H2), the v11 script removes the NAME AND EMAIL paragraph from the
settings text (§G.3.2, N-2). The 5.18.108 rollback restores v10 first. **Turning `lead_ask_enabled` off later also
needs the v10-restore** *(review, NL-R7)*: with v11 saved and the switch off, nobody would be asked for a name or an
email at all.

---

## H. Part L — leads and uCRM

**Which switch each item obeys** (Uganda only throughout):
- **only the creation of new number-only leads** (item 1's `captureContact()`): `lead_contact_enabled`, and inside it
  `AiLeadService::enabled()` as item 1 says;
- **keyed on what is stored, whatever the switch says:** item 1's O4 skip in every automatic or bulk assigner, the
  marker's clearing with `alertable_at`, and item 2's "a name equal to the phone counts as empty" all follow what is
  stored: the `number_only` marker, or, for item 2, the stored name itself (L-5); item 4 follows the stored
  provenance. So switching L off neither releases marked leads into the
  drip and the alerts, nor hides for good a lead whose customer later gives a name or a requirement;
- items 3, 3b, 5, 6 and 7, and item 8's check of an explicit organization: `lead_contact_enabled`, inside the sync that
  `ai_crm_lead_sync` runs. With `lead_contact_enabled` off, the sync writes no `crm_created_by_plugin`, makes no
  `GET custom-attributes` and sets no new flag, so it is today's apart from items 10 and 11, and item 12's "Customer"
  for a nameless lead *(review 9, NL-9-7, NL-9-2)*;
- item 9 (shown to staff): always; it only reads;
- item 12 (the uCRM name "Customer" inside the sync, the prompt, the follow-up's account name and the lead
  quotation): Uganda, whatever the switch says, keyed on the stored name (NL-9-2);
- item 10 (the cutoff) and item 11 (no welcome): `ai_crm_lead_sync` on, whatever `lead_contact_enabled` says;
- **the closed-lead rule** (§G.2 item 3, NL-R2): `lead_ask_enabled` or `lead_contact_enabled` on; with both off,
  5.18.107's `linkedIndex` *(review 3, NL-Y10)*.

1. **A number-only lead.**
   - **When:** Part N's count is reached, §G.2's predicates 1, 2 and 7b hold, and no lead exists for the phone.
   - **Where:** after Part E's check and before `askBrain` (§G.2), so a turn Part E answers with its fixed reply never
     creates a lead *(N-3)*.
   - **Its sync** *(review, NL-R10)*: the lead it creates is queued for `crm.lead.sync` right after it is created. The
     post-send emit (W:452) sits inside `if (!empty($ai['lead']))` and would not see it.
   - **How:** `AiLeadService::captureContact()` creates one with `source 'whatsapp_online'`, `customer_name` = the phone,
     **requirement left empty**, and a separate marker field, `number_only = 1`.
     - A later LEAD requirement fills the empty field through the existing `merge()`.
     - No placeholder ever sits in `requirement`.
   - **When the marker clears.** Inside the same `withLock` merge, as soon as the stored lead holds either:
     - a `customer_name` whose `LeadMatcher::key` differs from the phone's; or
     - a non-empty requirement.
   - **Which switches it obeys:** `AiLeadService::enabled()` (`ai_lead_capture`), exactly as `capture()` does.
   - **Origin and owner:** it takes the same `withOrigin()` and `withOwner()` as `capture()`.
     - **On a salesperson's own number** it is created assigned to that line's owner, protected by
       `OwnedLead::isProtected` from creation, so the drip never sees it.
     - **On every other number** it stays unassigned.
   - **Alerts (decision O4).** Recommended: while `number_only` is set, the lead is **skipped by every automatic or
     bulk assigner of unassigned leads**, and shown as "WhatsApp (online), number only":
     - `cron_leads` and `cron_lead_alerts`;
     - the Sales → Leads page's daily rota, which runs whenever the page is opened and puts every open, unprotected
       lead on a caller's list for the day (`tabs/sales/leads.php:62-85`) *(review 3, NL-Y9)*;
     - the instant drip, which runs when an agent marks a lead won or lost and hands that agent leads from the
       unassigned pool (`includes/post/post_leads.php:286-328`), and the admin's smart-distribute (`:527-678`)
       *(review 4, NL-Z6)*.

     Each of the five gets a test. A person can still assign such a lead by hand from the lead. The admin's leave-cover
     reassignment (`includes/post/post_sync.php:1412-1439`) moves only open leads already owned by or assigned to the
     absent agent, so an unassigned number-only lead is never among them; one on a salesperson's own number moves with
     its owner's leads, as any lead does *(review 5, NL-5-6)*.
   - **The alert clock restarts when the marker clears.**
     - The merge writes `alertable_at` in UTC (`UtcClock::stamp()`), and `cron_lead_alerts` reads it with
       `UtcClock::parse` and measures from **the later of `alertable_at` and `assigned_at`**, falling back to
       `created_at`. An `assigned_at` written by the spawned worker is in UTC but read as Kampala time, so it can only
       look earlier than it was, never later; the later-of rule therefore still picks the right stamp. So a later drip assignment, or the 72-hour stale reassignment
       (which re-stamps `assigned_at`), starts the sequence again on its own schedule.
     - Today the AI merge is the only writer that can give an existing lead a name or a requirement. The Sales → Leads
       edit form posts `update_lead`, which nothing handles. **A handler that can rename a lead already exists,
       `save_lead`** (`includes/post/post_leads.php:68-129`), though nothing posts to it *(L-6)*. If the form is ever
       pointed at it, or any other lead editor is written, it must clear `number_only` and write `alertable_at` by the
       same rule.
     - **The two lead crons save stale copies** *(L-3)*. `cron_leads.php` loads the whole leads table at :76 and saves it
       at :374, every 4 hours, sending messages in between. `cron_lead_alerts.php` loads at :54 and saves at :195, every
       5 minutes. `SqliteStore::save` rewrites the whole table (`lib/SqliteStore.php:423-440`), so a merge in between
       is undone: a cleared marker reverts, and a new number-only lead can vanish. **M2 moves both crons' writes into
       `withLock`**, re-reading under the lock and applying per-lead changes by id, as `AiLeadService` writes
       (`:163`). **Uganda only** (`StaffJobsGate::applies`): South Sudan keeps today's `save`, byte for byte, with a
       case that says so *(review 2, NL-X5)*. The Leads page's rota loads the whole table (`tabs/sales/leads.php:8`)
       and saves it (`:84`) in the same way, within one request; its save moves into `withLock` with the crons', by
       the same rule *(found while applying NL-Y9)*.
     - No `wa_*` alert flag is ever set while the marker is on.
     - Without this, a lead assigned at creation on a salesperson's number would be escalated to the supervisor about 5
       minutes after the agent's first alert, because its deadline would run from the creation-time assignment.
   - **The opportunity floor:** it bypasses `whyNotQualified` on purpose. `capture()`'s floor is unchanged, so
     `test_ai_lead_capture.php:46-61` is **not** re-pointed; `captureContact()` has its own cases *(T-1)*.
2. **A late name.** The merge treats a `customer_name` equal to the phone (compared by `LeadMatcher::key`) as empty, so
   the first real name replaces it and the marker clears. A name a salesperson typed is never overwritten. **This is
   keyed on the stored name, whatever the marker says** *(L-5)*: `capture()` already stores the phone as the name of
   every lead it creates without one (`lib/AiLeadService.php:301`), and `merge()` fills only empty fields
   (`:326-334`), so those leads could never be renamed either. **Uganda only** (`StaffJobsGate::applies`): `merge()` is
   shared with South Sudan, which stays byte for byte unchanged *(NL-R13, NL-R15)*.
3. **Provenance.** Only the create branch of `UcrmLeadSync` (inside its `withLock` callback, near `:180`) writes
   `crm_created_by_plugin = 1`. `writeBack` (`lib/UcrmLeadSync.php:518`) does not. A lead whose `crm_client_id` came from before 5.18.108, or
   from a match by phone, has no such field, and takes the matched-by-phone path below.
   - **A create whose answer was lost** *(review 5, NL-5-3)*. A POST can time out or fail after uCRM has made the
     client (`lib/CrmApiClient.php:463`, `:481-483`). The sync then writes nothing and retries
     (`lib/UcrmLeadSync.php:176-188`), and the retry finds the client by phone and links it through `writeBack`,
     with no provenance. So before the POST the sync records on the lead that a create was attempted
     (`crm_create_attempted_at`, UTC) **and the name it sends** (`crm_create_attempted_name`). When a later pass finds
     by phone, for such a lead, a client that is `isLead` and carries that recorded name, it writes the provenance
     with the link. The name is the one sent, not `splitName` of the lead at the later pass: Part N asks on the turn
     the lead is created, and a real name merged before the next successful pass would otherwise fail the comparison
     *(review 6, NL-6-3)*. Exit (b), O14, Lead source (item 5) and the late name (item 6) then hold for it.
3b. **The matched-by-phone path meets Part E** *(L-2)*. With Part E on, a client with a live service whom the worker
   identifies never reaches the model, so never produces a lead. Those that still reach this path include existing
   customers the worker missed: an E4 outage gives `no_match`, conversation 0, a claim that could not be written. And
   `UcrmLeadSync::findByPhone` compares the last 9 digits with no country check (`lib/UcrmLeadSync.php:211-260`). So:
   - `CustomerIdentity::same` is applied **before `writeBack`**, not only before the email write (item 7);
   - when the matched client holds a service in `ExistingCustomer::LIVE_STATUSES` (read through
     `DishNetTools::strictServiceRows`), the lead is linked but gets `crm_sync_flag = existing_customer`, no Lead source
     and no name or email write. It is Part E's missed case, shown to staff, not a lead. **The flag is written after
     `writeBack`**, which clears `crm_sync_flag` (`lib/UcrmLeadSync.php:525`) *(NL-R11)*;
   - **when `CustomerIdentity::same` fails**, the lead is not linked and is flagged `phone_mismatch`. **When the services
     read fails**, it is not linked and the sync retries on its next pass *(NL-R11)*.
4. **A synced lead stays a prospect on the sales lines** (every line with role `sales`). A client carrying the plugin's
   provenance, still a lead by uCRM's own flag or with that flag unreadable (§G.2 item 2), and with no service, does
   not make the caller "identified" there: the worker drops `customer` (§G.2). With Part U on, the exit is decided on
   the standing (§Z.2.2): provenance, a lead flag that is not false, and a standing that is none of `existing`,
   `former` and `other`. Support and accounts keep today's posture. Leads a colleague or the KYC form created
   keep the sign-up posture everywhere.
   - **Its follow-ups** *(L-1, decision O14)*. Once the sync creates the uCRM client, every later turn identifies the
     person, and 5.18.107 links the conversation with `ai_identified` (W:538-544). That is a trusted method, so the
     content level becomes `account` (`lib/FollowUpPolicy.php:41, 146-160`) and no enquiry follow-up sends itself,
     Part S's included. Recommended: link a plugin-provenance client that is still a lead by uCRM's own flag, or whose flag is unreadable
     (§G.2 item 2), with a method outside
     `TRUSTED_LINKS` (`ai_identified_lead`), so the conversation stays at the `enquiry` level. No account data exists for
     it.
   - **The quote chase must still know the client** *(review, NL-R4)*. `QuoteTracker::clientOf` takes the conversation's
     client only for a trusted method (`lib/QuoteTracker.php:785-795`), stores it once per quotation (`:169`), and the
     chase's `paid` and `registered` stops are keyed on it (`:394-435`), as is Part K's `lagFacts` (`:650-658`). So
     `clientOf` also accepts `ai_identified_lead`. It is used for attribution, not disclosure. Without that, a customer
     who pays at the office could still be chased. **The read-only sales report keeps its own copy of the rule**
     (`tools/sales_followup_report.php:51, 262-268`, pinned equal by `tests/test_sales_followup_report.php:244-246`,
     K08). Its `TRUSTED_LINKS` stays equal to `FollowUpPolicy::TRUSTED_LINKS`, so K08 holds unchanged; its `clientOf`
     (`:262-268`) accepts `ai_identified_lead` beside that list, as QuoteTracker's does, with its own case, so its
     "reg" and "paid" columns agree with the chase *(review 2, NL-X6; review 3, NL-Y4)*.
5. **Lead source.** After a create, `UcrmLeadSync` sets the attribute in its own `PATCH clients/{id}` call, never in the
   create payload.
   - It finds the attribute by key `leadSource` (`GET custom-attributes`, cached per pass).
   - The value is `lead_source_value` (default `WhatsApp (online)`).
   - It does this only on clients with the plugin's provenance.
   - A missing or doubled attribute is a flag on the lead, never a failed create.
   - The id is never hard-coded: attribute 1 on Uganda is the EFRIS TIN.
6. **A late name in uCRM.** For a client with provenance: `GET clients/{id}`; only while its name is still the
   placeholder, `PATCH` firstName and lastName. The placeholder is "Customer" (item 12, O17), or the phone for a client
   an earlier sync named.
7. **A late email in uCRM.**
   - **A client with provenance and no email:** the email is added to the contact, as
     `CustomerIdentityService::writeEmailToCrm` does.
   - **Any other client** (decision O5). Recommended: only when that client has **no email at all**, and only after
     `CustomerIdentity::same` confirms the match with the country check. Otherwise the lead is flagged for staff.
   - **A lead flagged `existing_customer`** (item 3b) gets no name or email write from items 6 and 7, on any later
     pass, and its flag is never replaced by theirs: `flag()` overwrites `crm_sync_flag` (`lib/UcrmLeadSync.php:533-545`)
     *(review 3, NL-Y11)*. Once linked, every later sync takes the "already ours" path (`:105-111`), whose GPS
     patch stays 5.18.107's.
8. **The organization.**
   - 5.18.99's rule stays: with `ucrm_lead_organization_id` unset, the lead goes to the quoting organization, checked
     against `GET organizations`; otherwise `quote_org_missing`.
   - The only new check: **an explicit `ucrm_lead_organization_id` is validated against `GET organizations`**. If it is
     not listed, nothing is created and the lead is flagged.
   - Decision O6 asks which organization the owner wants.
9. **Visible to staff.** The lead card shows `crm_sync_flag` and `crm_sync_error`, read-only.
10. **Only leads created after the switch-on** (decision O8).
    - **The stamp's writer.** No screen saves `ai_crm_lead_sync`; its only writer is `tools/set_config.php`. A hook there,
      beside the InstallAuth one (`tools/set_config.php:642-670`), writes `ai_crm_lead_sync_since` (UTC) in the same
      `saveOverrides` call (`:673`) when the switch goes from off to on.
      - A re-save while it is already on keeps the old stamp.
      - `--clear ai_crm_lead_sync` leaves the stamp alone, and the next switch-on overwrites it.
      - The stamp is declared so that `--key` refuses it: it cannot be typed.
    - **The cutoff.** `syncLead` returns `skipped` (`created before the sync was on`, shown as `crm_sync_flag`) for any
      lead created earlier. `created_at` cannot be used: its zone is the writing process's (§B.6). So `capture()` and
      `captureContact()` also write `created_at_utc` with `UtcClock::stamp()`, and the cutoff compares that with
      `ai_crm_lead_sync_since` through `UtcClock::parse`. Only `AiReplyWorker` queues the sync (W:452), and only for the
      leads those two write.
    - **No stamp.** On Uganda, with the switch on and the stamp missing or unreadable (an older tool, a hand-edited
      override), `syncLead` returns `skipped` (`sync start time not recorded`). That fails closed. South Sudan reads no
      stamp and skips nothing. "On Uganda" is decided the codebase's way, by `TenantProfile::current(config, dataDir)`,
      as `QuoteOrganization::setting` does.
    - **No creation time.** A lead whose `created_at_utc` is missing or unreadable is `skipped` with its own reason
      (`lead creation time not recorded`), never synced: the same fail-closed rule. Such leads predate the deploy, so
      O8 already keeps them out.
    - **So** an old lead given a late name or a LEAD merge never reaches uCRM by itself.
11. **No welcome for the plugin's own lead clients** *(review 3, NL-Y1)*.
    - **Why.** uCRM posts `client.add` for every client the sync creates. The plugin's handler
      (`webhook.php:863-987`) sends every client the KYC form did not make a WhatsApp welcome saying an account has
      been created and the team will complete the connection (`:944-952`). With `identity_enabled` on it also reserves
      a DishNet mailbox (`:968-984`). A prospect would be told an account exists, greeted as "Customer" (item 12), or
      by their own number where the sync still names by it (§P). No setting turns the
      message off: `NotificationService::send` hands it to `sendVia` (`:1573`), which checks only the opt-out and
      dry-run (`:2346-2354`) *(review 4, NL-Z10)*.
    - **The mark.** Before the create, the sync writes and commits a mark for the phone's last 9 digits
      (`LEADSYNC:<digits>`, in the book, never in a log), as the KYC form marks a username before its request
      (`lib/KycService.php:69-80`). The event can arrive before the write-back, so the lead's `crm_client_id` cannot be
      what the handler reads.
      - **Where, and when it cannot be written** *(review 5, NL-5-2, NL-5-4)*. It is written just before `withLock`
        (`lib/UcrmLeadSync.php:167`), after `defaults()` has resolved the organization, so a refused organization
        leaves no mark. **If the mark cannot be written, the sync does not POST**: it returns `failed`, and the queue
        retries. `markSignup` logs and carries on (`lib/KycService.php:77-79`), but here a POST without a mark would
        send the prospect that welcome.
      - **Outside `withLock`, on its own** *(review 4, NL-Z1)*. The create runs inside the `withLock('leads.json')`
        callback (`lib/UcrmLeadSync.php:167-182`, the POST at `:264`), and that callback runs in one SQLite
        transaction (`lib/SqliteStore.php:806`). A mark written there would become visible only at its commit, with
        the write-back, and its write would hold the book's write lock across the uCRM call (up to 30 s,
        `lib/CrmApiClient.php:463`), stalling every other writer of the book.
      - **Its own writer, refreshing its time on every create attempt** *(review 4, NL-Z3)*: not `dedupMark`, whose
        `INSERT OR IGNORE` keeps the first attempt's time (`lib/NotificationService.php:3297-3309`). A create that
        failed, then succeeds more than 24 hours later, still finds a fresh mark.
    - **The skip.** On Uganda, the handler sends no welcome and reserves no mailbox for a client whose own uCRM record
      (fetched at `:869`) is `isLead`, **that is not a KYC client** (the handler's own `$kycClient`: no KYC
      application and no `KYCNEW` mark, `webhook.php:916-931`) **and has no username**, and whose phone carries a mark
      less than 24 hours old. Every KYC credit sale is created `isLead` (`lib/KycService.php:774-776`), with a
      username; the plugin's own payload has none (`lib/UcrmLeadSync.php:322-332`). So a KYC client for a marked
      phone keeps today's welcome and mailbox *(review 5, NL-5-2)*. It logs one line with the
      client id, never the number. The mark is read with its own query, not `dedupCheck`, which answers "not marked"
      on an error (`lib/NotificationService.php:3278-3290`): while `ai_crm_lead_sync` is on, a mark that cannot be
      read counts as present for an `isLead` client.
      - **It does not consume the mark, and it claims the event's `welcome` key** (`whEventOnce`,
        `webhook.php:650-664`) as the welcome path does. uCRM can deliver the same event again; with the mark consumed
        and the key unclaimed, the second delivery would send the welcome *(review 4, NL-Z2)*.
    - **The mark's life** *(review 4, NL-Z3)*. The sync's next pass deletes marks older than 24 hours, and `sf_erase`
      (`tools/sales_followup.php:770-826`) deletes the erased phone's mark, as it blanks Part H's rows.
    - **The mailbox** *(review 4, NL-Z4)*. `client.add` is the only place a DishNet mailbox is reserved
      (`webhook.php:977` is the only caller of `reserveForClient`), and uCRM's conversion of a lead raises
      `client.edit`, which reserves nothing (`:2440-2446`). So with `identity_enabled` on, a skipped lead that later
      becomes a customer gets no mailbox automatically (§P). If §N shows `identity_enabled` on, the reservation on
      conversion (`client.edit` with `isLead` now false, for a client whose reservation was skipped, keyed on the
      client id) is designed before §K H2.
    - **A lead a person creates in uCRM** carries no mark and keeps today's welcome. South Sudan's handler is
      unchanged (§P).
    - It is in the build before `ai_crm_lead_sync` can go on (§K H2) *(moved back under item 11, review 6, NL-6-4)*.
12. **A number-only lead is called "Customer" in uCRM** *(owner, 3 Dec, O17)*. This withdraws the senders reviews 6
    and 7 added one by one (`quote.add`, `sendManualQuote`, `emailQuotePdf`, the invoice reminders, win-back, the
    e-mail drafter) and staff renaming before a uCRM action (NL-6-1 in part, NL-7-1, NL-7-2), and settles review 8's
    NL-8-2…NL-8-5. NL-5-1's prompt and follow-up rule, NL-6-1's lead quotation, NL-6-2 and NL-7-3 stand, below
    *(review 9, NL-9-1)*.
    - **Why.** In 5.18.107 the sync names a client with no name by its phone (`splitName`,
      `lib/UcrmLeadSync.php:378-386`), and `capture()` stores the phone as the name of every lead it creates without one
      (L-5). Every message that greets by the uCRM name would then say "Dear 2567…": `quote.add`, `invoice.add`,
      `payment.add`, `service.add`, `service.activate` and others in `webhook.php`, their e-mails (which greet by
      `first_name`, `lib/CustomerEmails.php:80-88`), the invoice reminders, win-back, `cron_quote_wa.php`'s Flow B and
      uCRM's own quotation document. Patching them one by one reached more than twenty senders, most of them in files
      older releases hold byte for byte.
    - **The rule.** On Uganda, whatever `lead_contact_enabled` says (keyed on what is stored, as item 2 is; review 9,
      NL-9-2), when a lead's name is empty or its `LeadMatcher::key`
      equals the phone's (non-empty) key, the sync's payload (`lib/UcrmLeadSync.php:318-345`) gives `firstName`
      **"Customer"**, an empty `lastName`, and the contact's name "Customer". The phone stays on the contact
      (`contacts[0].phone`), and the note still says "Created by the WhatsApp assistant." In the plugin the lead keeps
      the phone as its name and shows as "WhatsApp (online), number only" (item 1), so it is still filed under the
      number there. Every sender that greets by the uCRM name then says "Customer", the word most of them already use
      when a name is missing, and **none of them changes**. A number-only lead created while L was on and synced
      after it went off is still called "Customer". J8 is unaffected: its lead has a real name and no marker. South
      Sudan's naming is unchanged.
    - **The late name** (item 6) replaces "Customer" while the client carries the plugin's provenance and its name is
      still exactly "Customer" with an empty last name, or still equals the phone (a client an earlier sync named). A
      name a person typed in uCRM is never overwritten.
    - **What the assistant is told.** A client can still carry its phone as its name: one 5.18.107's sync created, if
      it was ever on (§N, NL-9-6), or one a person named so. On Uganda, the customer's name is left out of the context when its
      `LeadMatcher::key` is non-empty and equals the phone's, where the identity enters it (W:520), keeping the rest of
      `customer`. The CUSTOMER block (`lib/DishNetAiBrain.php:1634`, which `:417` says to use) then reads "Name:
      unknown". On the sales lines, and in Part U's recompute, the context passes through `BrainContext::build`, which
      always sets `name` (`lib/BrainContext.php:168-169`) and would print a blank "Name:". So `build()` leaves `name`
      out when it is empty. `displayName` never returns an empty name (it falls back to "Customer",
      `lib/DishNetTools.php:585-590`), so no other context changes *(review 6, NL-6-2)*. The same applies to the account
      name an account-level follow-up is given (`cron/followup_run.php:170`, `crm_client_name`).
    - **The plugin's own quotation from a lead** prints the lead's name as "To:" (`lib/QuotationService.php:158`,
      `:514`), and a number-only lead's name is its phone. That one path uses its existing fallback, "Valued
      Customer", under the same rule.
    - **An empty key matches nothing**: `LeadMatcher::key` returns '' for fewer than 9 digits
      (`lib/LeadMatcher.php:27-31`), so a real name never equals an empty phone key *(review 7, NL-7-3)*.
    - The prompt, follow-up and lead-quotation rules are **keyed on the stored name, whatever the switch says**, as
      item 2 is; South Sudan is unchanged.

**Settings:**
- `lead_contact_enabled` (off; needs `ai_lead_capture`);
- `lead_source_value`;
- `ai_crm_lead_sync_since` (written by the tool, never typed).

## Y. Part E — an existing customer writes: one fixed reply, then staff (owner, 28 Nov; designed 2 Dec, reviews 1–4 applied)

**Request** (owner, 28 Nov, paraphrased, no customer data): stop the assistant's automatic replies to people who are
already DishNet customers, as uCRM shows them.

### Y.1 The owner's decisions, 28 Nov (asked in the conversation, answered there)

| | Question | Answer |
|---|---|---|
| **E1** | What does an existing customer get when they write? | **One fixed short reply** (for example "Thanks, our customer care team will get back to you shortly"), then staff take over. Not silence, and not the assistant |
| **E2** | Who counts as an existing customer? | A uCRM client with a service that is **active or suspended** (suspended is usually unpaid). A client whose services have all **ended** is a former customer and gets the assistant as before: they may be buying again |
| **E3** | Do enquiry follow-ups, offers and win-back messages stop for them too? | **No.** Only the assistant's reply changes. Invoices, receipts and payment reminders go as today |
| **E4** | If uCRM cannot be reached when the message arrives? | **The assistant replies as normal.** At worst an existing customer gets an assistant reply during the outage, as happens today |

### Y.2 What the code does today (read from `release/5.18.107`, commit `771a3c1`)

Paths are relative to `dishnet-hybrid-sudan/`; `W:` is `workers/AiReplyWorker.php`.

**Identity and services**

- **F-A — the first draft of this section named the wrong identity function.** The reply worker does **not** call
  `CustomerIdentity::resolve()`. It calls `DishNetTools::identifyCustomerByPhone()` (`lib/DishNetTools.php:67-137`;
  W:512), which shares only the comparison `CustomerIdentity::same()` with it. `resolve()` serves only the legacy
  `WaAutoReplyService` (`lib/WaAutoReplyService.php:667`), which the code itself calls "not the path running in
  production" (`lib/UcrmCustomerDataGateway.php:204-205`).
  - The live function reads the local `client_search_index.json` first. It asks uCRM (`clients?phone=`, then
    `clients?search=`) **only when the index matched nothing**, then reads `clients/{id}` for the record. One client →
    found; several → `ambiguous`; none → `no_match`.
  - **A uCRM outage is not an error here.** `CrmApiClient::request()` returns `null` on a network or HTTP failure
    (`lib/CrmApiClient.php:486-488`), and the function reads that as no match (`?? []`). With an index hit and uCRM
    down, the turn is still identified, from the index row (`DishNetTools.php:131-136`).
  - No cache and no timeouts are set: each uCRM request may take up to 30 s (`CrmApiClient.php:463, 477`).
    `withTimeouts(3, 5)` exists, and `QuoteChase` uses it (`lib/QuoteChase.php:246`).
- **F-D — the customer's `is_lead` is not uCRM's lead flag.** `normaliseCustomer()` sets it when `isLead` is true **or
  `clientType` is 1** (`DishNetTools.php:594`). Paying clients can keep `clientType` 1:
  - KYC creates a paid "Regular Customer" with `clientType` 1 and `isLead` false (`lib/KycService.php:774-776,
    806-807`);
  - FTTH creates confirmed clients with `clientType` 1 (`lib/FtthCrmService.php:116-117`);
  - the plugin turns 1 into 2 only when it posts a payment itself (`CrmApiClient.php:114-123`).

  Today's sales prompt prints *"Status: Prospect, not yet a customer"* from the same flag
  (`lib/DishNetAiBrain.php:1635-1636`). So a paying customer whose record still has `clientType` 1 is described to the
  model as a prospect. Part E does not use `is_lead` (§Y.3, C4). The prompt's use is recorded here for its own
  decision.
- **Services are read on two of the three department numbers, and the read cannot tell an outage from "no service".**
  - The sales number and every line with registry role `sales` count services with status 1 or 3 into
    `customer.has_service`, with the comment "1 active, 3 suspended" (W:576-589). The support number passes the raw
    list to its prompt (W:592-595). **The accounts number reads no services**, only `getAccount` (the balance, the
    latest unpaid invoice and the last payment; W:613-617).
  - `DishNetTools::getCustomerServices()` returns `ok` with an **empty list** when uCRM fails (`DishNetTools.php:163`).
    **Corrected 3 Dec (review of §Z, U-4):** a non-empty list is not always a real answer. A non-JSON HTTP 200 becomes
    `['raw' => …]` (`CrmApiClient.php:491`), which maps to one row with a null status (`DishNetTools.php:163-172`).
    **A list whose every row has an integer `id` and an integer `status` can only come from a real uCRM answer.**
- **F-B — the code disagrees with itself about the uCRM service status codes.** Only `1 = active` is unanimous.
  - The worker and `CustomerAccountService` (`:329-332`) read 3 as **suspended**.
  - `WinBack` (`lib/WinBack.php:39-40`) and the old `cron_maintenance.php:1215` read 3 as **ended** ("varies by UCRM
    version").
  - `includes/api/api_crm_misc.php:2289-2292`, which calls itself authoritative, has 3 "Suspended (admin)" **and** 4
    "Suspended (no pay)".
  - `includes/api/api_whatsapp.php` holds two more maps (`:134`/`:977` and `:390`), each different from all of these.

  The only live evidence in the repository is one Uganda service with status 1. **The live mapping is UNVERIFIED** and
  is read in production before the build (§Y.9, N-E1).
- **F-C — a consequence for win-back, outside Part E.** If the production read confirms 3 = suspended, `WinBack`'s
  "ended services" query (`statuses[]=3`) picks **suspended** services. Existing customers who have not paid would then
  be sent win-back messages as former customers. E3 keeps win-back unchanged, so Part E does not touch it. It is
  recorded here for its own decision once N-E1 is read.

**The turn and its conversation**

- **One reply worker at a time.** `AiReplyWorker` takes a per-class `flock` (`LOCK_EX | LOCK_NB`) before it claims any
  event (`workers/WorkerBase.php:62-64, 96-99, 212-219`; `run_worker.php` relies on it). Two of its events therefore
  never run at once. Other processes (the webhook, cron) do write the same SQLite database.
- **In production a conversation starts in state `new`** — measured on 3 Dec (§Y.9): 4,963 `new`, 1,007
  `human_active`, 452 `needs_human`, and **no `bot_active` row at all**. The column's default is migration 046's `new`
  (`migrations/046_wa_autoreply_state.sql:14`). `ConversationService`'s own `CREATE TABLE` default, `bot_active`
  (`lib/ConversationService.php:86, 155`), applies only to a book created from scratch, as in the tests. Review 1's R1-C7
  read the code alone and was wrong for production. **Nothing ever clears `human_active`**: a
  chat a colleague has answered once stays `human_active` after the pause expires (W:277-287).
- **Conversation 0 is shared.** A message whose inbound store failed is queued with conversation id 0
  (`evo_webhook.php:494-497`; W:1797-1798). The assistant stores its reply only when the id is above 0 (W:383).
- **The hand-over (`Handover::escalate`, `lib/Handover.php:20-83`) is not what E3 allows.** It writes `needs_human`
  **and** a `wa.escalation` event. The pair:
  - holds offers for 72 h (`OfferAudience` `person_handling`, `OfferAudience.php:46, 215-216`);
  - can stop a quotation chase as `taken` (`QuoteTracker.php:336`);
  - makes the acknowledgement of a voice note received within 30 minutes after it skip as `person_active`
    (`VoiceAck.php:48, 171`; `HumanTakeover.php:161-164`).
- **Six paths in today's code hand a turn over by themselves, before Part E's check could run:**
  1. a refusal at the reply route (W:263-271): `replyRoleOrRefuse` escalates when the chat's number cannot be confirmed
     (W:1701-1703), and `refusedByPolicy` escalates for a non-silent policy reason (W:1715-1729);
  2. a voice transcript whose note came before a message that has already been answered (W:296-302, :2102-2130). Any
     `role = 'assistant'` outbound row counts as that answer, the fixed reply included;
  3. a voice turn after its reply mode was switched off (W:323-326);
  4. a voice note whose chat number cannot be confirmed: a person is told and no holding line is sent
     (`workers/MediaWorker.php:156-172`);
  5. a reply-mode voice note that cannot be fetched or transcribed, with the holding line (`MediaWorker.php:258, 320,
     484` → `Handover::escalate`);
  6. a run that dies before the check (`onDead`, W:1656-1680). `onDead` receives the last attempt's exception
     (`WorkerBase.php:141`). A5 tells Part E's own turns apart by their claim and by that exception.
- **Part X (5.18.107, `wa_no_ai`) is not what E3 allows either.** A `wa_no_ai` row stops enquiry follow-ups, chases,
  offers and win-back. Part E writes no such row.
- **An uncertain send has no message id, so its echo cannot be claimed.** If it was delivered, the echo is stored as
  "Team" (`evo_webhook.php:212-233`) and sets `human_active`. `HumanTakeover` then counts it as a team message: the
  chase can close as `taken`, offers are held 72 h, the follow-up scan skips the chat, and the assistant pauses. This
  file records the same mechanism for Part H's uncertain "Hi" (§P).

**Alerts**

- **Two recipient rules exist today.**
  - **A hand-over** alerts the line's salesperson only when the line's `handover_to` is `owner`, with a copy to the
    central number unless `wa_handover_copy_central` is off. Otherwise it alerts the central number alone
    (`lib/AlertService.php:96-125`; W:2149-2154). The default `handover_to` is `department`
    (`lib/ChannelContext.php:57`).
  - **Part X's alert** (`NoAiAlert::recipient()`, private, `lib/NoAiAlert.php:78-113`) goes to the line owner whenever
    there is one, else to the lead's assigned salesperson, else to the central number. It never sends a central copy.

  A partner-owned line has no `LineOwner` (`lib/LineOwner.php:47`).
- **Every alert delays proactive sends a little.** With `wa_send_ledger` on, `AlertService` records each alert as a
  settled ledger row of kind `other` (`AlertService.php:142-153`; `lib/WaSendBudget.php:737-758`), with
  `gap_s = wa_send_gap_min_s` (`WaSendBudget.php:427-431`).
  - The proactive spacing check takes the latest `claimed_at + gap_s` over **every** row on the handset
    (`WaSendBudget.php:278-288`). So the next chase, follow-up or offer claim on the sales handset waits up to that gap
    (60 s by default).
  - It is a delay, never a stop, and every alert today has the same effect.
- **AlertService's own lock is check-then-set, not atomic.** It reads with `load()`, then writes in a separate
  `withLock` and swallows a failed write (`AlertService.php:124-131, 205-239`). Part E does not copy it (§Y.5).
- **The watchdog pages about unanswered chats.** `cron/wa_watchdog.php` pages the central number once per customer
  message left unanswered for `alert_patience_minutes` (default 10). It does so only between `alert_hours_from` and
  `alert_hours_to` (default 07–21; `:47-53, 99-111`). Part X's numbers are filtered out (`:79-95`).

**Follow-ups**

- **The fixed text is read by one follow-up gate.** `FollowUpPolicy::gate` scans the **last 60 messages, outbound rows
  included** (`cron/followup_run.php:126-127`; `ConversationService.php:857-861`; `FollowUpPolicy.php:333-340`). It
  looks for `EmailReplyPolicy::ESCALATION_WORDS` (`lib/EmailReplyPolicy.php:111-117`) and on a match closes the
  follow-up as `escalated`.
  - The match is on whole words, after lowercasing and collapsing spaces (`:122-133`).
  - **A fixed text containing one of those words would stop enquiry follow-ups**, against E3. The words include
    "complaint", "cancel my", "terminate" and "refund".
  - The text proposed in §Y.6 and the E1 example match none of them. Review 1 ran `scanForEscalation` on both.
- **An identified conversation's follow-ups never send themselves today.**
  - `buildContext` links every identified conversation with method `ai_identified` (W:542;
    `ConversationService.php:402-411`). That method is in `FollowUpPolicy::TRUSTED_LINKS`, so the content level is
    `account`.
  - `mayAutoSend` refuses anything not at the `enquiry` level (`FollowUpPolicy.php:112-114`). It does so **before** it
    reads the conversation's state (`:133-136`).
  - The draft is still written, for a person to approve (`followup_run.php:205-217`).

### Y.3 The design

**Where.** One check in `handle()`, **after `buildContext` and the voice turn's R4 re-check (W:318-327), and before
Part U's recompute and Part N/L's `captureContact()` (§G.2)**, all of which come before `askBrain` (W:328). No model
call and no lead write happens between the check and `askBrain` except those *(re-map review 2, NL-X3)*. Everything that runs before it today keeps running before it, in the same order (review 1
verified each line):
- the burst-carried check (W:231) and the colleague (J8) filing (W:235);
- **Part X** (W:244) and the DishNet-number check (W:251-258);
- the reply route and its policy (W:263-271);
- **the human pause** (W:278) and `answeredMeanwhile` (W:283);
- the burst step-aside (W:291) and the voice gates (W:296-302);
- the typing indicator (W:310) and **the burst gather** (W:315);
- `buildContext` (W:318), with `beginTurn` (W:534) and `linkToCrm` (W:542).

So:
- Part X wins: a listed number never reaches the check.
- A colleague's pause holds the turn exactly as today.
- With `ai_burst_merge_enabled` on, a burst of texts reaches the check once, as one turn.
- The identity is the one this turn already resolved, and the conversation is already linked to its uCRM client. What
  follow-ups and offers read about the conversation is therefore what they read today.
- No model call is made: no lead capture, no Part Q quotation, no Part K substitution.

**An addition before the reply route (W:263): the own-claim look-up.** When the install is Uganda, C2 holds, and the
conversation's claim (§Y.5) names **this event's id**, the turn goes straight to A1. That happens before the reply route,
the human pause and `answeredMeanwhile`, and whatever identity and services would say on this attempt. The switch is
not read here, because the claim is Part E's own record of a reply that may already have gone. It is a local read with
no uCRM request.

A re-run of an event that already claimed — after a crash, or after an update that was swallowed — therefore never:
- reaches the model (a second reply);
- reaches an inherited hand-over path;
- waits behind the human pause that the unclaimed echo of its own reply set. That echo is stored as "Team" with
  `human_active` (§Y.2), and a parked event is dropped after `wa_parked_max_minutes` (W:1580-1591).

It runs after Part X (W:244) and the DishNet-number check (W:251-258), so both still win. Before the reply route the
worker has resolved neither the line's owner (W:211, set only at W:266-268) nor Part K's quotation (W:213, set only
in `buildContext`). The look-up path therefore resolves both itself before A1 alerts, so the alert follows E10 and E8
on a re-run too:
- the owner through `LineOwner::of($evo->channelContext($channel), …)` with the registry on, as
  `MediaWorker::handover` does without a reply route (`MediaWorker.php:353-365`);
- the quotation through the local `quotedLookup($phone)`, with Part K on.

**An addition before the typing indicator (W:310): the typing guard.** The typing indicator is not shown when all of
these hold:
- C1–C3 below hold (all local);
- **Part E's own claim row** for the conversation is armed (§Y.5).

Without the guard, a customer inside the window would see "typing…" and then nothing; Part X skips the indicator for
the same reason (W:240-244). Holding lines, voice acknowledgements and colleagues' replies never affect the guard, so
a prospect after a hand-over still sees "typing…".

**Who counts** (`lib/ExistingCustomer.php`, new). All of these, in this order. The first that fails means "not an
existing customer", and the assistant answers as today.

- **C1** — Uganda (`StaffJobsGate::applies`) and the switch `existing_customer_enabled` on.
- **C2** — the conversation id is above 0. Conversation 0 is shared (§Y.2), so neither a window nor a mark can belong
  to it.
- **C3** — the number is in scope (`existing_customer_scope`, §Y.6). The scope covers:
  - every line with registry role `sales`: the sales number, each salesperson's line, and partner-owned lines;
  - with scope `all`, also the support and accounts numbers.

  The website chat never reaches this worker: it has its own path, `web_chat.php`.
- **C4** — the turn identified **exactly one** client: not ambiguous, not unknown. **Neither `is_lead` nor `clientType`
  is read** (F-D). C5 alone decides, as E2 says. C4 reads the worker's resolved client id (`turnIds['customer_id']`),
  **never the context after Part N/L's exit (b)**, which may have dropped `customer` (§G.2).
- **C5** — the client has at least one service whose status is in `ExistingCustomer::LIVE_STATUSES`.
  - **A well-formed non-empty list decides, either way.** On the sales lines and the support number, `buildContext`
    has already read the client's services, and the raw list is kept beside the context, as Part Q keeps its catalogue
    rows. A list whose every row has an integer `id` and `status` can only come from a real uCRM answer (§Y.2). So a
    live status means existing, and none means not existing. No further request is made.
  - **A list from the strict read (Part U on, §Z.2) decides even when empty**: an empty answer from `liveServices` is a
    real uCRM answer, so no second request is made.
  - **Otherwise an empty list, a malformed one, or no list, means Part E reads the services itself.** No list happens
    on the accounts number. The read is one `GET clients/{id}/services` with **short timeouts** (connect 3 s, total
    5 s), through `DishNetTools::liveServices($clientId, $short = true)`, which is new.
    - Unlike `getCustomerServices()`, it returns an **error** when uCRM answered nothing, or answered anything but a
      list whose every row has an integer `id` and `status`.
    - That rule lives in one static function, `DishNetTools::strictServiceRows(?array $answer)`, which Part V also
      applies to its own injected uCRM client (§Z.1.2).
    - Part U (§Z.2) calls `liveServices` with `$short = false` for the context's own read.
  - **A failed read sends the turn to the assistant (E4)**, with one log line: *"conv N: existing-customer check could
    not read services — the assistant answers"*.
  - **The set.** `LIVE_STATUSES` is a constant, **pinned at `[1, 3]`** from the production read N-E1 (§Y.9): 1 read as
    "Active" and 2 as "Ended" in uCRM, so the standard numbering holds and 3 is "Suspended". Every other status,
    "ended" among them, does not count (E2: a former customer gets the assistant).
  - **The safeguard.** No suspended service existed on 3 Dec, so 3 is unobserved. Part E logs one warn line, with no
    client data, whenever it sees a service status outside `{1, 2, 3}`, so a new or unexpected code shows in the log.

With the switch off, no extra uCRM request is made and the turn is byte for byte today's. With it on, the only extra
request is C5's own read, and only for an empty or absent list.

**What it does** for an existing customer.

- **A1 — Is the window armed?** (§Y.5). If it is, nothing is sent to the customer. The chat gets the Inbox mark
  (below) and the event is done. The alert (§Y.7) depends on what armed the window, and the claim's **state** decides,
  whichever event owns it:

  | Armed by | Alert |
  |---|---|
  | a claim still `claimed` — this event's own, or another event's (a crash or a swallowed update left it unsettled) | the claim becomes `doubtful`; the doubtful alert |
  | a claim `doubtful` | the doubtful alert, whose key stops a repeat |
  | a claim `sent` that is this event's own (a re-run) | the after-reply alert, whose key stops a second copy |
  | a claim `sent` by another event, or forms 2 and 3 | the in-window alert, if its cooldown allows |

  Another event's `claimed` claim is read the same way as an own one, because with burst merging on a newer message's
  gather can take over an older event that crashed (`BurstMerge.php:129-160`), so the older event never runs again.
  Only one reply worker runs (§Y.2), so a `claimed` claim found by a handler is always one left unsettled.
- **A2 — Claim the window, then send.** The claim is written before the send (§Y.5), with this event's id, the client
  id and the state `claimed`.
  - A claim that cannot be written (the store throws) sends the turn to the assistant, with one log line. Part E fails
    open, as E4 does.
  - Then the fixed reply (§Y.6) goes on the number the customer wrote to: `sendText(channel, phone, CLASS_REPLY)`.
- **A3 — On a confirmed send.** Everything here is caught and logged and never throws, as the worker's own
  bookkeeping after a send is (W:369-371). The `sent` claim already prevents a second send, and a throw here would
  only make the turn's last attempt look like a failure. The order is today's reply path's:
  - `claimOwnEcho` first, because the echo can arrive before the bookkeeping (W:372-381);
  - then the claim becomes `sent`;
  - then `storeMessage` with role `assistant`, agent `DishNet AI`, **`event_key = 'wa_existing_customer'`**,
    metadata `{channel, source: existing_customer}`, and **`wa_message_id` = the send's key id**. The metadata is an
    array, encoded once. The id is today's backstop against the echo (W:388-393; `ConversationService.php:743-747`).
    `claimOwnEcho` can fail silently (`EvoWebhookGuard.php:175-182`; W:1639-1642), and without the id an echo
    arriving after the store would be stored as "Team" and set `human_active`. Like the assistant's own
    replies, the row is never read as a colleague typing (`HumanTakeover.php:30, 195-199`), and no reader treats an
    unknown `event_key` specially: each filters with its own list;
  - then the Inbox mark, the alert (§Y.7), and one log line: *"conv N: existing customer, M live service(s) — fixed
    reply sent"*. The log line has no phone number, no name and no client id.

  **No `wa.escalation` event is written**, so the 72-hour offer hold, the chase's `taken` and the voice `person_active`
  skip are not triggered (§Y.8).
- **A4 — When the send is not confirmed**, Part E's own branch runs; it never calls `refusedByPolicy` or `Handover`.
  Every row below also gets the Inbox mark.

  | Outcome | The claim | Then |
  |---|---|---|
  | Refused by the send policy because the registry could not be read (`registry_unreadable`) | released | throw `ExistingCustomerSendFailed`; `EventBus` retries, as `refusedByPolicy` does today (W:1720-1723): nothing was sent |
  | Refused by the send policy for any other reason | released | one log line naming the policy's reason; the alert |
  | Suppressed by an opt-out (only a `SCOPE_ALL` opt-out blocks `CLASS_REPLY`) | released | one log line; the alert |
  | May have been sent (`mayHaveBeenSent`) | **`doubtful`**, kept | one log line; the "may not have reached them" alert; nothing stored; no retry |
  | Any other failure (certainly not sent) | released | throw `ExistingCustomerSendFailed`; `EventBus` retries, and the retry reaches the check again |

  If a claim update or release itself throws, the error is logged and swallowed. A claim left at `claimed` is read
  later as doubtful (A1); a release that failed leaves the window armed (§Y.11). The in-window branch of A1 never
  throws either.
- **A5 — When every attempt has failed.** `onDead` (W:1656) runs after Part X's re-check (`noAiDead`). It recognises a
  Part E turn by either of two signs:
  - the exception is `ExistingCustomerSendFailed`;
  - the conversation's claim names this event, in any state.

  For a Part E turn it does this instead of today's hand-over:
  - no `Handover`;
  - no holding line;
  - the Inbox mark;
  - the alert A1 would send for that claim, or, with no claim (the send certainly failed and the claim was released),
    the "could not be sent" alert.

  Any other turn keeps today's path.

**The Inbox mark** is `UPDATE wa_conversations SET state = 'needs_human' … WHERE id = ? AND state NOT IN
('needs_human', 'human_active')`. It is applied wherever Part E alerts staff: A1, A3, every row of A4, and A5. The chat
shows "Needs Reply". A colleague's `human_active` is never downgraded (§Y.11 says what that costs).

**What Part E's own code never does:** call `Handover::escalate` or `refusedByPolicy`; write a `wa_no_ai` row; ask the
model; capture a lead; send a holding line. The six paths in §Y.2 that hand a turn over by themselves come before the
check and are inherited unchanged (§Y.4, §Y.11). A re-run of a Part E event never reaches them (the own-claim look-up).

### Y.4 How it meets the rest

| Meets | What happens | Why |
|---|---|---|
| **Part X** (`wa_no_ai`) | No reply, Part X's alert | Part X runs first (W:244); A5 runs after `noAiDead` |
| **Human pause** (a colleague replied within `wa_human_cooldown_minutes`) | Parked behind the pause, as today | The pause runs before the check |
| **A colleague replied earlier, the pause has ended (or the reply was a handset photo, which sets no pause), the window is not armed by a claim** | No fixed reply: a colleague's reply inside the window arms it (§Y.5). The alert goes. "typing…" is shown first (§Y.11) | Staff have already taken over |
| **W.1, burst on** | One fixed reply to the burst | The gather runs before the check |
| **W.1, burst off**, or a message that asks for a person (it never steps aside, W:1834) | The first gets the fixed reply; the others fall inside the window | §Y.5 |
| **Part K on, live quotation** | The fixed reply, not the quotation pointer; no `QuotedAlert`; the Part E alert names the quotation and also goes to its owner (E8) | The check comes before `askBrain`, where the substitution happens (W:2255-2268), and before the post-send `QuotedAlert` (W:465) |
| **Part K off** | The fixed reply; the alert goes by the ordinary rule | Part K's lookup runs only with `quoted_no_prices_enabled` on (W:2162-2184) |
| **Part Q** | Never offered | No model call |
| **Parts N and L** | No question, no number-only lead, `lead_ask_at` untouched | `captureContact()` and the question run after the check (§G.2) |
| **A message asking for a person** | The fixed reply. The W.3 office line does not follow | `asksForHuman` and the office line are inside `askBrain` (W:989) |
| **Voice notes, acknowledgement modes** | **Unchanged** (E9): the acknowledgement and today's hand-over. A fixed reply inside the window does not stop a later acknowledgement, so the customer may get both (§Y.11) | The acknowledgement is its own event (W:203, :2041-2051), and `VoiceAck` reads no Part E row |
| **Voice notes, mode `reply`** | The transcript's turn gets the fixed reply, unless the note came before a message already answered: then today's out-of-order hand-over, before the check | W:296-302 |
| **Voice notes, mode switched off mid-turn, or a note that cannot be fetched or transcribed** | Today's hand-over with the holding line | W:323-326; `MediaWorker.php:258, 320, 484` |
| **A voice note whose chat number cannot be confirmed** | Today's hand-over, with no holding line | `MediaWorker.php:156-172` |
| **A refused reply route** | Today's hand-over | W:263-271 |
| **Conversation 0** | The assistant, as today | C2 |
| **A partner-owned line** (role `sales`) | In scope under `sales`; the alert goes to the central number | No `LineOwner` (`LineOwner.php:47`) |
| **The website chat** | Unchanged | Its own path, `web_chat.php` |
| **South Sudan** | Byte for byte unchanged | C1 |
| **A colleague's number, a DishNet number** | Unchanged | Filtered before the check |
| **A Part E send that fails on every attempt** | No hand-over; the mark and the alert | A5 |
| **A re-run of a Part E event** | A1, whatever this attempt's identity, services, route or pause would say | The own-claim look-up (§Y.3) |

### Y.5 The repeat rule

The fixed reply goes **at most once per conversation in `existing_customer_reply_hours`** (default 12).

**The claim.** One row per conversation, `conv:<id>`, in `existing_customer_locks.json` in the plugin's store, holding
`{client_id, event_id, state, at, alert, tries}`.
- `state` is `claimed`, `sent` or `doubtful`. A released claim is removed.
- `alert` records whether Part E's last alert for this claim certainly went (`AlertService` reported it sent), and
  `tries` how many times it was attempted (§Y.7).
- `at` is a Unix time, so no time zone enters.
- The claim is read and written inside one `SqliteStore::withLock` callback, which returns whether it was armed.
- Only one reply worker runs at a time (§Y.2), so two Part E claims never race. A webhook or cron write that holds the
  database longer than its busy timeout makes the claim throw, and the turn goes to the assistant (A2).
- Rows older than 8 days are pruned on each write. That is longer than the longest window.

**Armed** means any of these, measured from now back `existing_customer_reply_hours`:

1. **Part E's own claim**, for **the same client id**, with `at` inside the window. A claim for another client (a
   reassigned number) is not armed; the new claim replaces it.
2. **A colleague replied inside the window.** This is read through `HumanTakeover::since($pdo, $phone, [$conv],
   start)` returning `team_message`, `inbox_reply` or `handset_media` (`lib/HumanTakeover.php:38, 121-168`, `judge()`'s clauses at :136-166); `escalated`
   does not count. `since()` already:
   - reads the Inbox's image and media rows, whose `sent_at` is Kampala time, against a Kampala bound
     (`LOCAL_EVENTS`, :29);
   - leaves out sends the ledger knows are ours.

   `ConversationService::humanRepliedSince` is **not** used. It compares those rows as UTC, which arms the window up to
   3 h too long, and it has no ledger exclusion. A "Team" row from the unclaimed echo of an uncertain automated send
   still counts, as it does for the chase and offers. Staff have taken over, so no automatic promise is needed.
3. **Another automated "a person will reply" message was sent inside the window:**
   - a hand-over holding line, read from `wa_messages` with `VoiceAck::metaHas('metadata', '"handover":true')`;
   - or a voice acknowledgement with outcome `sent` or `uncertain` in `wa_voice_acks`, as `VoiceAck::ackedWithin` reads
     it.

   Both compare `created_at` with `UtcClock::stamp()` of a Unix time, as `ackedWithin` does.

Forms 1 and 3 therefore use Unix times and `UtcClock`, and form 2 uses `since()`'s own handling of the Kampala rows. The
worker's two process zones (UTC and Africa/Kampala, W:1534-1540) give the same answer for all three.

Only form 1 hides the typing indicator (§Y.3), and only form 1 tells the A1 exception which event owns the window.

**Inside the window** the customer is sent nothing more. The team hears again through the in-window alert, when its
cooldown allows (§Y.7), and through the watchdog. The watchdog pages the central number about a message left
unanswered for 10 minutes between 07:00 and 21:00 (§Y.2). Part E does not filter its conversations out of the
watchdog: a chat whose second message has no reply is exactly what the watchdog is for (E7).

**After the window**, the next message gets the fixed reply again. Changing the text does not reset the window: the
rule reads the claim, not the body.

### Y.6 Settings (all in `tools/set_config.php`, Uganda only, read every turn)

| Key | Type | Default | Validation |
|---|---|---|---|
| `existing_customer_enabled` | bool | absent = **off** | — |
| `existing_customer_scope` | text | `all` (E6) | `sales` or `all`. Anything else is refused, as `tenant_profile`'s value is; an unreadable stored value reads as `all` |
| `existing_customer_reply_text` | text | blank = the built-in text | Refused when `EmailReplyPolicy::scanForEscalation` matches it (§Y.2), or when it is longer than 300 characters. A matching value stored around the tool is not used: the built-in text goes and a warn line is logged. No placeholders |
| `existing_customer_reply_hours` | number | 12 | a whole number 1–168, else 12 |
| `existing_customer_alert_cooldown_hours` | number | 3 | a whole number 1–168, else 3 |

The two refusals are new per-key blocks in `set_config.php`, of the same kind as its existing enum and placeholder
refusals. Every key is added to `$FLAGS`.

**The built-in text** (E5, chosen 3 Dec): *"Thank you for contacting DishNet. Our customer care team
will get back to you shortly."*
- It matches no escalation word: review 1 ran the scan, and a test pins it.
- On a salesperson's own line it goes from that salesperson's number, so the wording must suit both.

`tools/sales_followup.php show` reports the switch and the scope beside the other parts' switches.

### Y.7 The alert

**Who (E10, decided 3 Dec: the line's hand-over setting, as for every hand-over today).** A new
`AlertService::existingCustomer()` routes exactly as `AlertService::handover()` does, with the same `LineOwner` that
the worker's `handoverOwner()` resolves:
- **the line's salesperson** when the line's `handover_to` is `owner`, with a central copy unless
  `wa_handover_copy_central` is off;
- **the central number** on every other line, the department numbers and partner lines included.

**Part X's rule was not chosen** (the line owner always, else the lead's salesperson, else the central number, with no
central copy). `NoAiAlert` is therefore not touched, and Part X's tests run unmodified: NA00–NA20, XW00–XW10 and
NM1–NM39.

**With Part K on and a live quotation** (Part K's lookup, made in `buildContext`), **the quotation's owner is alerted as
well** (E8), through `QuoteInPlay::recipient()`, unless that is the same phone (compared as digits, as
`QuotedAlert::handoverDigits` does). The alert names the quotation's reference, with no amount. With Part K off, no
quotation is known, and the ordinary rule alone applies.

**Keys and cooldown.** Each kind of alert has its own key, so one kind's cooldown never swallows another:

| Alert | Key (also suffixed `:owner` and `:quote` for those recipients) |
|---|---|
| after a fixed reply, and inside the window | `existing:conv:<id>` |
| may not have reached them | `existing:conv:<id>:doubt` |
| could not be sent | `existing:conv:<id>:failed` |

**An alert whose own send did not certainly go.** `AlertService` keeps a key after a send that may have gone
(`AlertService.php:124-147`), so a plain retry would be held by the cooldown. During an Evolution outage every fixed
reply is doubtful, and so is its alert. Part E therefore records the alert's result on the claim. On a later message,
when A1 finds the claim's alert not sent, it sends that alert again under the same key with `:try<n>` appended, then
records the new result. It does this at most three times per claim. Otherwise, after an outage, the customer's next
message would get no reply (E7) and the team no alert, leaving only the watchdog in its hours.

Each has the cooldown `existing_customer_alert_cooldown_hours`. Every alert goes through `AlertService`, so it is a
`CLASS_STAFF` message from the sales channel, with a Message Log row. With the ledger on it also writes a row of kind
`other`, which delays proactive sends by up to `wa_send_gap_min_s` (§Y.2).

**Texts** (no message content is quoted):
- after a fixed reply: *"👤 DishNet: <display name> (+<number>), an existing customer, wrote on <line>. They were sent
  the fixed reply. Please answer them."*
- inside the window: *"…wrote again on <line>. No automatic reply was sent to this message. Please answer them."*
- doubtful: *"…the fixed reply may not have reached them. Please answer them."*
- failed: *"…the fixed reply could not be sent. Please answer them."*
- When the conversation is `human_active`, every text adds *"The Inbox may show this chat as Active."* (§Y.11).

### Y.8 Why E3 holds, sender by sender

| Sender | What it reads | What Part E writes |
|---|---|---|
| Enquiry follow-ups — scan | the staff category (`cron/followup_scan.php:57`, and `:149` → `FollowUpPolicy.php:396-398`), `wa_no_ai` (`:85`), `human_active` (`:112`) | none of these |
| Enquiry follow-ups — auto-send | the content level, already `account` for an identified conversation; then `needs_human`/`human_active` | the level is unchanged; the drafts were already waiting for a person |
| Enquiry follow-ups — gate | the last 60 messages' words; `human_active` | the fixed text matches no escalation word (§Y.6) |
| Offers | `wa_no_ai`, the staff category, `HumanTakeover` `escalated` (needs a `wa.escalation` event), inbound words, `followup_recent` (quote and enquiry kinds) | none of these: no event, no `wa_no_ai` row, ledger kind `other` |
| Quotation chase | `taken` (needs `escalated` or a team message), `answered` (any inbound) | no event, no agent row; the inbound is the customer's, as today |
| Win-back | services, `wa_no_ai` | neither |
| Invoices, receipts, payment reminders | no conversation state | nothing they read |
| Voice acknowledgements | `human_active`, `person_active` (needs `escalated`), a holding-line row | none of these |

**The one state Part E writes, `needs_human`,** is read by:
- `mayAutoSend`, which already refuses for these conversations;
- the Inbox and the navigation badge, which only count;
- `HumanTakeover`, but only together with a `wa.escalation` event, which Part E never writes. Review 1 found no path
  that could pair an old event with Part E's mark: `cron_wa_bot.php`, the only reset, is not scheduled.

**Three effects on E3's senders remain, stated rather than hidden:**
- **A delay, not a stop.** Each alert's ledger row spaces the next proactive claim on the sales handset by up to
  `wa_send_gap_min_s` (§Y.2). It is sized in N-E2.
- **A doubtful fixed reply that did arrive.** Its echo is stored as "Team" and sets `human_active` (§Y.2). That has
  the same effects as Part H's uncertain "Hi" (§P): the assistant pauses, the chase can close as `taken`, offers wait
  72 h, and the follow-up scan skips the chat. A colleague answering would have the same effects.
- **The mark outliving its identity.** `needs_human` is never cleared. If the number later belongs to someone who is
  not linked, such as a reassigned number or an E4 turn with an index miss, `beginTurn` clears the link and keeps the
  state (`ConversationService.php:600-608`). That conversation's enquiry follow-ups then wait for a person instead of
  sending themselves. Today's hand-over mark has the same effect.

The six inherited hand-over paths (§Y.2) write `wa.escalation`. For a Part E customer they behave as they do today
for anyone; Part E adds none of them.

### Y.9 Production values to read before the build

**How they are read:** one read-only command, `scripts/part-e-readings.sh` (with `scripts/part-e-readings.php`), run by
the owner on the host:
- **uCRM is only read (GET).** It prints, per service status code, the count and one example client id, service id and
  plan name. It asks for each code 0–9 that the full list did not show, and prints N-E4's split.
- **The book is opened read-only.**
- **What else it prints:** the settings N-E2 names, the registry's roles and hand-over settings, the conversation
  states, N-E3's inbound counts, and the worker's identified-turn lines.
- **It prints no name, phone number, e-mail, address, service name or key.** Rehearsed against a fake uCRM and book:
  - the book, the settings and the data folder are unchanged;
  - nothing personal appears in the log;
  - uCRM down, uCRM ignoring the offset, and a list that hides a status are each reported;
  - an argument, a root-owned book and a missing plugin are each refused.

**First reading, 3 Dec 05:56 UTC** (installed `771a3c1`). The uCRM sections and three book sections read. The N-E3 and
log sections did not: the reader's own alias `role` clashed with `wa_messages.role`, which the rehearsal's fake table
lacked. Fixed, with each book section isolated so one failure no longer stops the rest; a re-run was asked for.

- **N-E1:**
  - 55 services in all: **code 1 — 37 services (32 clients); code 2 — 18 services (17 clients)**;
  - asked directly for each code 0 and 3–9, uCRM holds none. **No service has code 3 or 4 today: there is no suspended
    service to observe.**
    **Corrected 2 Jan 2027 (root `docs/83` §5, §7.5):** N-E1 counted any answer that was not a row at the code asked, an
    error included, as none (`scripts/part-e-readings.php:143-150`). On 2 Jan uCRM answered HTTP 400 at code 9, so
    "none" at 9 was never measured. At 0 and 3–8 the 2 Jan reading found empty answers, and "no service at 3 or 4"
    stands on that reading.
  - The owner is reading the word uCRM shows for each of the two examples (they are in the owner's log, not here).
    **Code 1: "ACTIVE"; code 2: "ENDED"**, each on the example service's own page (`/crm/client/service/<id>`; two
    screenshots, 3 Dec). **N-E1 is complete.**
- **N-E4:**
  - code 1: 7 clients with `clientType` 1, 25 with `clientType` 2, none with `isLead`. **So 7 of the 32 clients with a
    code-1 service are called "Prospect, not yet a customer" by today's sales prompt (F-D)**;
  - code 2: 2 with `clientType` 1, 10 with `clientType` 2, and 5 absent from the client list (archived clients, by the
    look of it — consistent with code 2 being "ended").
- **N-E2 settings:**
  - `wa_send_ledger` on; `wa_human_cooldown_minutes` **5**;
  - `ai_burst_merge_enabled` on; `quoted_no_prices_enabled` on; `wa_voice_ack_enabled` on;
  - voice mode on the sales number `dry_run`: notes get the acknowledgement and a hand-over, and mode `reply` is not
    in use;
  - absent, so their defaults apply: `wa_send_gap_min_s`, `wa_handover_copy_central` (copy on), `wa_parked_max_minutes`,
    `alert_hours_from`/`_to`, `alert_patience_minutes`.
- **N-E2 lines:** one sales, one support and one accounts department line; **five salesperson lines with `handover_to`
  `owner`**. Under E10 the salesperson is alerted there, with the central copy.
- **N-E2 states:** see §Y.2. **About 16 % of conversations are `human_active`** and would show "Active", not "Needs
  Reply" (§Y.11).
- **What it settles** (both words read, 3 Dec):
  - The standard uCRM numbering holds: 1 active, 2 ended. 3 = suspended is then the only reading of 3 that fits. It
    stays **unobserved**, because no service is suspended today.
  - `LIVE_STATUSES = [1, 3]` is pinned (§Y.3, C5), with the warn-line safeguard.
  - **F-C, confirmed as two defects in `WinBack`.** It asks uCRM for `statuses[]=3`, then 5, as its "ended" services
    (`lib/WinBack.php:39-40`).
    - **Today it finds no former customer at all.** The 18 ended services are code 2, and codes 3 and 5 do not exist.
    - **The first suspended service would be treated as ended.** A customer who has not paid would then be sent
      win-back messages as a former customer.

    A separate decision for the owner, outside Part E.

**Second reading, 3 Dec 05:58 UTC: every section read.** The uCRM, settings, lines and states sections are identical to
the first.

- **N-E3, inbound messages a day, 19 Nov – 2 Dec** ("linked" = in a chat linked to a uCRM client today; not every linked
  client has a live service):

  | Line role | Inbound a day | Of which linked |
  |---|---|---|
  | sales (the department line and the five salesperson lines) | 105–244 | 0–19, mostly 0–8 |
  | support | 13–168 | 0–79, mostly 40–80 |
  | accounts | **none at all in 14 days** | — |

  No conversation's channel fell outside the registry ("other": none).
- **N-E2, the worker's identified sales turns, 10–28 Nov** (the log has no such line after 28 Nov):
  - **0 turns a day with a live service**;
  - 1–6 a day identified with none.
- **What it meant for E6 (then scope `sales`): Part E would almost never fire.** Put back to the owner the same day, who
  chose **sales and support**: scope `all` (§Y.10).
  - Existing customers write to the **support** number, about 40–80 messages a day in chats linked to a client. On the
    sales lines the worker saw none with a live service in 18 days.
  - The owner's request was to stop the assistant answering existing customers, so this goes back to the owner as a
    question; it is not changed here.
  - In practice `all` means sales and support, since the accounts number had no inbound messages at all.
  - The cost of including support: a customer reporting a fault there gets the fixed reply and waits for staff, instead
    of the assistant's troubleshooting.
  - Sizing with support included: at most one fixed reply per chat in 12 hours, and alerts at most every 3 hours per
    chat. That is on the order of tens of alerts a day, each delaying proactive sends by up to `wa_send_gap_min_s`
    (absent, so its default).

**Third reading, 5 Dec 07:49 UTC: every section read** (installed `771a3c1`; the reader now also prints N-V1–N-V3 and
N-U1, §Z.1.5 and §Z.2.4). Counts only; the owner's log holds the example ids, not this file.
- **N-E1:** 58 services: **code 1 — 40 services (35 clients); code 2 — 18 services (17 clients)**. Asked directly for
  each other code 0–9: none exists. Still no suspended service; `LIVE_STATUSES` stays `[1, 3]`.
  **Corrected 2 Jan 2027:** as on 3 Dec (above): at 9 this "none" was never measured (root `docs/83` §5, §7.5).
- **N-E4:** code 1: 7 clients with `clientType` 1 and 28 with `clientType` 2, none `isLead`; code 2: 2, 10, and 5
  absent from the client list, as on 3 Dec.
- **N-E2:** the settings, the lines and their hand-over targets are unchanged. States: `new` 5055, `human_active` 1008
  (about 15 %), `needs_human` 461 (about 7 %).
- **N-E3, 21 Nov – 5 Dec:** sales 45–244 inbound a day, 0–8 of them in linked chats; support 13–168, 0–79 linked;
  accounts still none.
- **N-E2, the worker's identified sales turns, 12 Nov – 3 Dec:** none with a live service; 1–5 a day with none.
- **Nothing here changes Part E's decisions** (§Y.10): scope `all` still means sales and support in practice, and the
  support number is where the fixed reply will mostly fire.

- **N-E1 — the live service status codes.**
  - A read-only query prints, for every status code with a non-zero count, the count and **one service id** carrying
    that code. A service id is a number; no client data is printed.
  - The owner opens each of those services in uCRM and reports only the word it shows: active, suspended, ended,
    prepared, and so on.
  - `LIVE_STATUSES` is pinned to every code whose word is "active" or any kind of "suspended", so a no-pay suspension
    with a code of its own is caught too.
  - The same reading settles F-C.
- **N-E2 — sizing.**
  - Fixed replies and alerts a day: from the worker log, the lines *"identified customer, N live service(s)"* per day
    on the sales lines with N > 0.
  - Extra uCRM requests a day: identified turns whose list was empty, plus accounts-number turns under `all`.
  - The alerts' total spacing delay: alerts × `wa_send_gap_min_s`.
  - Read `wa_send_ledger`, `wa_send_gap_min_s`, `wa_handover_copy_central`, `wa_human_cooldown_minutes`,
    `alert_hours_from`/`_to`, `alert_patience_minutes`, and each sales line's `handover_to`.
- **N-E3 — the support and accounts numbers.** Inbound turns per day by identified customers on each, to inform E6.
- **N-E4 — F-D's size.** A read-only count of clients holding a service at a live status, split by `clientType` and
  `isLead`: how many paying customers today's sales prompt calls prospects. Not needed for Part E.

### Y.10 Decisions for the owner — answered 3 Dec

The owner chose every recommendation ("go with your recommandation", 3 Dec). E6 was then revised the same day, after
the second production reading (§Y.9) showed that existing customers write to support, not to the sales lines.

| | Question | Decided |
|---|---|---|
| **E5** | The fixed reply's exact words. On a salesperson's own line they go from that salesperson's number too | The text in §Y.6. It must match no word on the escalation list |
| **E6** | Which numbers: the sales lines only, or also support and accounts? | **Sales and support** (scope `all`; the accounts number is included too and had no inbound messages in 14 days). Revised 3 Dec from "sales lines only": with it, Part E would almost never have fired (§Y.9). Accepted cost: a customer reporting a fault on support gets the fixed reply and waits for staff, instead of the assistant's troubleshooting |
| **E7** | The repeat window, what happens inside it, the alert's cooldown, and the watchdog | 12 hours; inside it nothing goes to the customer, only the alert; cooldown 3 hours; the watchdog stays on for these chats |
| **E8** | Who is also alerted when the existing customer holds a live quotation (Part K on) | The quotation's owner, with its reference |
| **E9** | Voice notes in the acknowledgement modes, and a voice acknowledgement after a fixed reply | Unchanged: the acknowledgement already hands over to a person. The customer may get the fixed reply and an acknowledgement close together. The alternative changes `VoiceAck` and `MediaWorker` to count a fixed reply inside the window as already said |
| **E10** | Who gets the alert: the line's hand-over setting, or Part X's rule? | **The line's hand-over setting**, as every hand-over today: the salesperson only on a line set to hand over to its owner, and the central desk copied by default |

F-C (win-back and status 3) and F-D (the prompt's "Prospect") are separate decisions. They are asked once N-E1 and
N-E4 are read.

### Y.11 Known limits

- **Nobody new is identified.** A number uCRM does not hold, or holds for several clients, gets the assistant.
- **During a uCRM outage an existing customer gets the assistant (E4).** So does one whose empty or absent list needs
  Part E's own read, when that read takes longer than 5 s. Identity keeps today's 30 s timeouts.
- **A store that cannot take the claim sends the turn to the assistant (A2).** A release that fails leaves the window
  armed: the next message inside it gets no fixed reply, but the alert still goes.
- **A chat a colleague has ever answered stays `human_active`** (nothing clears it, §Y.2). It shows as "Active" rather
  than "Needs Reply"; the alert says so. Overwriting `human_active` is not the fix: the follow-up scan and gate read it
  as handled, so E3 would change.
- **The typing guard reads the claim before identity is known.** A turn inside an armed claim that then turns out not
  to be an existing customer is answered by the assistant without "typing…". That happens on an E4 turn, a service
  that ended inside the window, or a reassigned number.
- **The six inherited hand-over paths (§Y.2)** hand a Part E customer's turn over as they do anyone's, with the
  `wa.escalation` event's effects. Paths 1, 2 and 4 send no holding line; paths 3, 5 and 6 may, when `ai_handover_message` is
  set. The out-of-order voice check counts the fixed reply
  as an answer, like any assistant reply. A re-run of a Part E event never reaches them.
- **The typing guard reads form 1 only.** An existing customer whose window is armed only by form 2 or form 3 sees
  "typing…" and then gets nothing.
  - Form 3 is the E9 flow: an acknowledgement and its hand-over, then a typed message. A hand-over sets `needs_human`,
    not `human_active`, so no pause stops the turn first.
  - Form 2 has two triggers:
    - a colleague's reply from the handset with a photo, voice note or document leaves only a seen mark
      (`evo_webhook.php:191-194`; `WaSeenMarks.php:69-75`). That mark sets no `human_active`, so no pause applies,
      whatever `wa_human_cooldown_minutes` is;
    - an Inbox reply older than a pause that is shorter than the window.

  Widening the guard to forms 2 and 3 would bring back R2-M01: prospects losing "typing…".
- **A release that fails after a certain send failure** leaves the claim at `claimed`. The event's re-run then reads it
  as doubtful: the reply is not sent again, and the alert says it may not have reached them. It needs two failures in a
  row.
- **A voice acknowledgement can follow a fixed reply** inside the window, since `VoiceAck` reads no Part E row (E9).
  The reverse order is covered (§Y.5, form 3).
- **The three effects in §Y.8 that remain:** the spacing delay, the doubtful reply that arrived, and the mark outliving
  its identity.
- **If `linkToCrm` failed for the turn** (it is non-fatal), the conversation's follow-ups are at the `enquiry` level and
  the mark stops one from sending itself. It is logged when it happens.
- **At night the watchdog is silent.** A message inside both the window and the alert's cooldown therefore pages
  nobody until the alert hours open or the cooldown ends.
- **The alert carries the customer's display name and number**, as Part X's and the hand-over's do. The log lines
  carry neither.

### Y.12 Tests (`tests/quote_followup/EX_existing.php`, cases EX00–; weakened copies `mutants_EX.php`)

**The id.** `EX` is unused: the existing prefixes are A AK B C D E F FX G H HA I J K KP KR L M N OH Q QP QR QW TR U WB WD
X XW, and `E` is taken by `E_number.php` and `mutants_E.php`.

**The set-up.** Fictitious numbers only. uCRM, Evolution and the clock are fakes. The store is the real `SqliteStore`
on a temporary database. Every case counts the uCRM requests made. Conversations start in `new`, as in production
(§Y.2); the mark's cases also start one in `bot_active`, as a book created from scratch has.

- **Off and out of scope:**
  - switch off → the model is asked, with **no** extra uCRM request and no typing change;
  - South Sudan with the switch on → unchanged;
  - conversation 0 → the assistant;
  - scope `sales` → the support and accounts numbers unchanged;
  - scope `all` → the fixed reply there too;
  - a partner line → in scope, with the alert to the central number.
- **Who counts (C4, C5):**
  - one service at 1 → the fixed reply;
  - at 3 → the fixed reply (as pinned);
  - all ended → the assistant, **with no extra request**;
  - no services → the assistant;
  - `clientType` 1 with `isLead` false and a live service → the fixed reply;
  - `isLead` true with a live service → the fixed reply;
  - ambiguous → the assistant;
  - unknown → the assistant.
- **Requests (C5):**
  - a sales line whose context list holds a live status → no extra request;
  - the support number, likewise → no extra request;
  - an empty context list → one short read;
  - the accounts number under `all` → one short read.
- **E4:**
  - Part E's read fails (null, timeout, HTTP 500) → the assistant and one log line;
  - identity fails → the assistant.
- **The action (A3):**
  - exactly one outbound row with `event_key = 'wa_existing_customer'`, role `assistant`;
  - the claim `sent`;
  - `needs_human` set from `bot_active`, and from `new` and `closed`;
  - **`human_active` left as it is**, and the alert says so;
  - no `wa.escalation` event, no `wa_no_ai` row, no lead, no model call.
- **The alert:**
  - `handover_to` `owner` → the salesperson plus the central copy;
  - the copy off → the salesperson alone;
  - `department` → central;
  - Part K on, with a live quotation → its owner too, naming the reference;
  - its owner being the line's salesperson → one alert, not two;
  - Part K off → the ordinary rule;
  - each text, with its own key.
- **Repeat (§Y.5):**
  - a second message inside the window → nothing sent, no typing indicator, and the in-window alert only after its
    cooldown;
  - an armed claim seeded with the conversation in `new` → the in-window mark;
  - after the window → the fixed reply again;
  - burst on, three texts → one reply;
  - burst off → one reply;
  - a holding line inside the window → no fixed reply;
  - a voice acknowledgement `sent`, or `uncertain`, inside the window → no fixed reply;
  - a colleague's reply inside the window → no fixed reply. The set-up pins `wa_human_cooldown_minutes` below the
    window, with the reply older than the pause; otherwise the pause parks the turn first;
  - form 2 with a staff-named row and with a "Team" row → armed; a "DishNet Plugin" row (an invoice) → not armed;
  - a colleague's Inbox image sent within 3 h of the window's end → not armed;
  - a claim for another client → the fixed reply;
  - a changed text → still inside the window;
  - a claim older than 8 days → pruned;
  - a value of `_reply_hours` or `_alert_cooldown_hours` outside 1–168 → 12 and 3;
  - an unreadable scope → `all`.
- **Time zones:** the arming read under both UTC and Africa/Kampala, with a holding line written between 00:00 and
  03:00 Kampala time, as §L does for Part H.
- **The typing guard:**
  - a prospect with a holding line inside the window → "typing…" shown;
  - an out-of-scope number with a holding line → "typing…" shown;
  - an armed claim → none;
  - an armed claim with the switch off → "typing…" shown;
  - an armed claim on the support number under `sales` → "typing…" shown;
  - an existing customer armed only by form 3 → "typing…" shown, then nothing (the stated limit).
- **Sends (A1, A2, A4, A5):**
  - may-have-been-sent, then a second message → nothing sent, the doubtful alert, the mark;
  - `storeMessage` forced to throw → caught, no retry, one reply in all;
  - the echo arriving while the claim is updated → claimed as ours, not stored as "Team";
  - a crash after the send whose unclaimed echo arrives as "Team" before the re-run → the re-run goes to A1 before the
    pause: no hand-over, the doubtful alert carrying "The Inbox may show this chat as Active.", and `human_active`
    left as it is;
  - a re-run on a line whose `handover_to` is `owner` → the salesperson and the central copy are alerted; with Part K
    on and a live quotation → its owner too;
  - `EvoWebhookGuard::claim` failing and the echo arriving after the store → de-duplicated by `wa_message_id`: no
    "Team" row, the state unchanged;
  - Evolution answering 502 to every POST for 40 minutes, then a message after it recovers → nothing to the customer,
    the doubtful alert sent under `:try2`;
  - a colleague's handset image inside the window, then a typed message → "typing…" shown, nothing sent, the in-window
    alert;
  - a re-run whose uCRM read now fails, or whose service has ended → no model call, still A1;
  - an own claim `doubtful` on a re-run → the doubtful alert once, the mark;
  - another event's `claimed` claim (a burst gather took over a crashed event) → the claim made `doubtful`, the doubtful
    alert;
  - `registry_unreadable` at the send → the claim released, a retry, one reply in all;
  - a re-run of the same event with its claim `sent` → no send, the mark, and the after-reply alert at most once;
  - a re-run with its claim still `claimed` → no send, the doubtful alert, the mark;
  - suppressed, and refused by policy → no hand-over, the claim released, the alert, the mark;
  - another failure → a retry, one reply in all;
  - every attempt failing → no `wa.escalation`, no holding line, the "could not be sent" alert, the mark;
  - the claim write throwing → the assistant;
  - the last attempt of a Part E turn failing on something other than `ExistingCustomerSendFailed`, with its claim
    present → no hand-over (A5 by the claim).
- **Precedence:**
  - Part X listed → no reply;
  - the human pause → parked;
  - a voice transcript in mode `reply` → the fixed reply;
  - a transcript answered out of order → today's hand-over;
  - an acknowledgement mode → unchanged;
  - a refused reply route → today's hand-over;
  - a note that cannot be transcribed → today's hand-over.
- **E3:** for each sender in §Y.8, its verdict after Part E equals its verdict for a control conversation that got an
  assistant reply instead, apart from the three stated effects, which each have their own case:
  - the spacing delay;
  - a doubtful reply whose echo arrives unclaimed;
  - a reassigned number after Part E's mark.
- **The watchdog:** an unanswered message inside the window is listed by `findUnanswered` after the patience time.
- **Settings:**
  - `set_config` refuses a text with each escalation word, a text over 300 characters, and a scope other than the two;
  - a stored text with an escalation word falls back to the built-in text;
  - the built-in text matches none.
- **Logs:** no phone number, no name and no client id in any line Part E writes.
- **Part X's suites run unmodified.**
- **Weakened copies** (each must fail at least one case above):
  - the switch ignored;
  - the Uganda gate removed;
  - conversation 0 let through;
  - the scope ignored;
  - an ended status counted;
  - `is_lead` used to exclude;
  - a failed read treated as "existing";
  - a non-empty context list re-read;
  - ambiguous not excluded;
  - the repeat rule removed;
  - the claim's client id ignored;
  - the claim written after the send;
  - the claim released on may-have-been-sent;
  - an own `claimed` claim re-sent instead of treated as doubtful;
  - the holding-line arming removed;
  - the voice-acknowledgement arming removed;
  - the colleague arming removed;
  - the arming read in local time;
  - the typing guard reading the holding line;
  - the typing guard ignoring C1–C3;
  - the in-window mark removed;
  - the own-claim look-up removed, or moved after the human pause;
  - A1 deciding by the claim's owner instead of its state;
  - `registry_unreadable` not retried;
  - a throw after a confirmed send left uncaught;
  - the echo claimed after the claim update;
  - form 2 read through `humanRepliedSince`;
  - A5 recognising the exception class only;
  - the look-up path alerting without resolving the owner or the quotation;
  - `wa_message_id` left off the stored row;
  - the alert retry removed, or not bounded at three;
  - the typing indicator shown inside the window;
  - `Handover::escalate` or `refusedByPolicy` called from Part E's branch;
  - A5 removed, so the dead path hands over;
  - a `wa_no_ai` row written;
  - the check moved before Part X;
  - `human_active` overwritten;
  - the mark missing on the doubtful path;
  - the escalation-word refusal removed;
  - the alert's routing changed;
  - the quotation owner dropped;
  - the doubtful alert sharing the main key;
  - a phone number in a log line.

**Built (19 Dec, 5.18.109 task #39, branch `wip/5.18.109-y12`).** M2 left §Y.12's alert routing, burst, form 2, the
`registry_unreadable` send, A5, the watchdog and E3 owed. They are cases EX18–EX28, EX27b and EX40–EX44, with copies
MEX24–MEX46; Part U's VU-30 (§R.4) is US13–US14 with MUS15–MUS16. Mapping them found three places where Part E's code
departed from this section, and each is fixed to match it:
- **D1, §Y.3 A4** ("every row below also gets the Inbox mark"): the two rows that release and retry —
  `registry_unreadable` and a certain failure — now mark before they throw;
- **D2, §Y.7** ("the alert names the quotation's reference"): with a live quotation every copy names it, with no amount,
  so a salesperson who owns both the line and the quotation, and so gets no separate `:quote` copy, is told it too;
- **D3, §Y.7** ("compared as digits, as `QuotedAlert::handoverDigits` does"): the central number is compared in
  international form, so one handset saved as `0700 …` and as `+256 …` gets one alert, not two (KR17's case for Part K).
Two cases rest on decompositions the code forces, and say so: the ledger is append-only (migration 089: no claim's time
is changed and no row under 400 days old is deleted), so EX42 reads the alert's real row and probes the spacing of a row
of that shape planted at a fixed time in a fresh book; and since D1 marks the failing attempt itself, EX27b calls A5
directly on an unmarked chat to prove A5's own mark.
The full run found one test defect that is not Part E's, fixed in the test (`e13b216`): `test_master_104.php` D03 masked
only the header's `(Ns ago,` and not each row's "last run" column, the same clock, so a run landing a second later failed
it (L05). The layer declares the file (`f77eac4`). Results are in `wip/build-5.18.109/MILESTONES.md`, entry #39.

### Y.13 Build order and migration

No migration: the claim lives in the plugin's store, as `AlertService`'s locks do. **M0 — E** comes before the other
parts' steps (§M):

1. `DishNetTools::liveServices`;
2. `ExistingCustomer`, with the claim;
3. `ExistingCustomerSendFailed`;
4. `AlertService::existingCustomer`;
5. the check, the own-claim look-up, the typing guard and the `onDead` branch in the worker;
6. the settings;
7. the tests.

Under the routing decided in E10, `NoAiAlert` is not touched. M0 needs N-E1 read first, to pin `LIVE_STATUSES`.

### Y.14 Review 1 (2 Dec; two read-only reviewers against `771a3c1`)

**21 findings, all confirmed against the code, none refuted. 53 claims verified**, among them the step order in
`handle()`, every sender in §Y.8, and the escalation-word scan run on the proposed text. The ids are review 1's: R1-C
for the claims reviewer, R1-A for the adversary. They are not the owner's decisions E1–E10.

| Finding | What it found | Applied |
|---|---|---|
| R1-A01 (major) | `is_lead` is set by `clientType` 1: paying customers would have got the assistant | C4 reads neither flag; F-D; N-E4; tests |
| R1-A02 (major) | Only a stored row armed the window: a doubtful send, a failed store or a crash would send the fixed reply twice | The claim before the send (§Y.5); A2–A4 |
| R1-C1, R1-A09 (major) | Moving `NoAiAlert::recipient()` breaks NM13's anchor; the NA range is NA00–NA20 | The recommended routing leaves `NoAiAlert` alone; the alternative makes it public without moving it (§Y.7) |
| R1-A03 | Conversation 0 is shared | C2 |
| R1-A04 | The watchdog pages about in-window messages; nobody is paged at night | §Y.5, §Y.11, E7 |
| R1-A05 | "typing…" then nothing, inside the window | The typing guard (§Y.3) |
| R1-A06 | `human_active` is never cleared, so the Inbox mark is skipped on chats staff have ever answered | §Y.11; the alert says so |
| R1-A07 | Inherited paths still hand over; the policy refusal escalated | Part E's own branch (A4); the paths listed |
| R1-A08 | Test section `E` is taken | `EX` |
| R1-A10 | Part X's rule ignores each line's hand-over setting; partner lines | E10; partner lines named |
| R1-A11 | Alert ledger rows delay proactive sends | §Y.2, §Y.8, N-E2 |
| R1-A12 | Two automated promises after a holding line or a voice acknowledgement | §Y.5, form 3 |
| R1-A13, R1-C2 | E8 works only with Part K on | Stated; a test with Part K off |
| R1-A14 | A slow uCRM: the context's read succeeded where Part E's short read would fail | The context's list decides (C5) |
| R1-C3 | `QuotedAlert` is sent after the send, not in `askBrain` | §Y.4 |
| R1-C4 | The gate reads the last 60 messages | §Y.2 |
| R1-C5 | The scan row's citations | §Y.8 |
| R1-C6 | The voice `person_active` skip lasts 30 minutes after the event | §Y.2 |
| R1-C7 | Conversations start in `bot_active`, not `new` | §Y.2, §Y.12 |

### Y.15 Review 2 (2 Dec; two read-only reviewers on the revised section)

**20 findings, all confirmed, 23 claims verified.** The reviewers disagreed on one point: whether two reply workers
can run at once. **They cannot**: `AiReplyWorker` takes a per-class `flock` before claiming any event
(`WorkerBase.php:96-99, 212-219`). The "two workers claiming at once" case of review 1's version was replaced by a
re-run of the same event, and by a store that cannot be written. R2-M is the mechanisms reviewer, R2-C the consistency
reviewer.

| Finding | What it found | Applied |
|---|---|---|
| R2-C02 (major) | `onDead` receives the exception, so Part E's own failures need not end in a hand-over | A5; `ExistingCustomerSendFailed` |
| R2-C03 (major) | N-E1 could not reveal a separate no-pay code | One service id per code, each opened by the owner |
| R2-C01 (major), R2-M05 | The claim recorded no owner or state: a crash re-run could say "no reply was sent" when one was | `{client_id, event_id, state, at}`; the A1 exception; a key per alert kind |
| R2-M01, R2-C04 | The typing guard read holding lines, so prospects and out-of-scope numbers lost "typing…" | The guard reads only Part E's claim, after C1–C3 |
| R2-M02, R2-C12 | A non-empty list was read again, and N-E2 counted the wrong turns | A non-empty list decides either way; N-E2 re-based |
| R2-M03, R2-C14 | "Atomic" was claimed on a check-then-set precedent; a claim that throws had no rule | One reply worker at a time (§Y.2); a claim that throws sends the turn to the assistant; AlertService is no longer cited as a model |
| R2-M04, R2-C07 | The Inbox mark was missing on the doubtful, refused, suppressed, in-window and re-run paths | The mark wherever Part E alerts |
| R2-C05 | A fixed reply does not stop a later voice acknowledgement; an uncertain acknowledgement was not counted | E9 states both orders; form 3 reads `wa_voice_acks` |
| R2-C06 | Two inherited paths were missing: the route refusal and a note that cannot be transcribed | Five paths (§Y.2) |
| R2-C08 | `needs_human` outlives a reassigned number | §Y.8, §Y.11, a test |
| R2-C09 | A doubtful reply that arrived is stored as "Team" through its echo | §Y.2, §Y.8, a test |
| R2-C10 | Two numbered lists in §Y.3, and review ids that read like decisions | C1–C5, A1–A5; R1- and R2- ids |
| R2-C11 | §K had no step for Part E; the header and §M's introduction were stale | H0 in §K; the header; §M |
| R2-C13 | The claim had no client id, and colleagues' replies did not arm the window | Form 1's client id; form 2 |
| R2-C15 | Eight rules had no case | Each has one in §Y.12 |

### Y.16 Review 3 (2 Dec; two read-only reviewers on `be8a995`)

**15 findings, all confirmed, 30 claims verified.** R3-F is the reviewer checking review 2's fixes; R3-A is the fresh
adversary.

| Finding | What it found | Applied |
|---|---|---|
| R3-A01 (major) | A re-run re-read identity and services first: an outage or an ended service on that attempt sent the assistant's reply after the fixed one | The own-claim look-up, before the route and the pause (§Y.3) |
| R3-F1 (major) | A crash after a delivered send: the unclaimed echo set `human_active`, so the re-run was parked and dropped and nobody was told | The same look-up, which runs before the pause |
| R3-F2, R3-A05 | The `sent` update came before `claimOwnEcho`, opening a window for the echo to be stored as "Team" | A3 in today's order: echo, then `sent`, then the store |
| R3-A02 | A1 decided by the claim's owner, not its state: an own `doubtful` claim and a burst-gathered crashed event had no rule | A1's table by state |
| R3-A03 | `registry_unreadable` at the send would have left the first message unanswered | Retried, as today (A4) |
| R3-A04 | A throw after a confirmed send on the last attempt ended in today's hand-over | A3 never throws; A5 also recognises the claim |
| R3-F3, R3-A06 | Form 2 named a function that compares Kampala rows as UTC and has no ledger exclusion | `HumanTakeover::since()` (§Y.5) |
| R3-F4 | One MediaWorker citation was a refused route with no holding line | Six paths (§Y.2, §Y.4) |
| R3-A07 | Form 3 arms the window but not the typing guard | Stated (§Y.11), with a case |
| R3-A08 | Three cases could not catch their copies without pinned set-ups | Set-ups pinned; two copies added (§Y.12) |
| R3-F5, R3-A09 | H0's check failed on a correct build for a chat staff had answered | H0's preconditions (§K) |
| R3-F6 | The header, §K's introduction and §N did not mention Part E | Updated |

### Y.17 Review 4 (3 Dec; two read-only reviewers on `3a9b7d2`, with the decisions recorded)

**8 findings, all minor and all confirmed, 30 claims verified.** Two pairs found the same thing, so 6 points were
applied. The rounds have converged: 21, 20, 15, then 8 minor findings, none breaking E1–E4 or a decision outside a
narrow case.

| Finding | What it found | Applied |
|---|---|---|
| R4-01, R4-1 | On a re-run the look-up path had resolved neither the line's owner nor the quotation, so its alert went to the central number only | The look-up resolves both (§Y.3); a case |
| R4-3 | A3's stored row had no `wa_message_id`, the backstop when `claimOwnEcho` fails silently | Added (A3); a case |
| R4-4 | During an Evolution outage the doubtful alert also fails, and its key then holds the retry | The claim records the alert's result; A1 retries under `:try<n>`, at most three times (§Y.5, §Y.7); a case |
| R4-2 | Form 2 also shows "typing…" then nothing, and a handset photo needs no pause | §Y.11, §Y.4; a case |
| R4-02 | A case expected the mark where the echo had already set `human_active` | The case corrected |
| R4-03, R4-04 | Which inherited paths send a holding line; `since()`'s citation | Corrected (§Y.11, §Y.5) |

---

## Z. Parts V and U — win-back that finds ended services, and a customer's standing in the prompt (owner, 3 Dec; designed 3 Dec, reviews 1–3 applied)

**Request** (owner, 3 Dec, answering §Y.9's findings F-C and F-D): "Fix both". Both come from the production reading
of 3 Dec:
- uCRM status 1 is "Active" and 2 is "Ended";
- no service has a code from 3 to 9 today. 3 is "Suspended" by uCRM's standard numbering, unobserved;
- 7 of the 32 clients holding a code-1 service have `clientType` 1 with `isLead` false.

**Scope**, as for every part: **Uganda only** (`StaffJobsGate::applies`), each part with its own switch, **off by
default**, and South Sudan byte for byte unchanged. Paths are relative to `dishnet-hybrid-sudan/`, and `W:` is
`workers/AiReplyWorker.php`. All of it is read from `release/5.18.107` (`771a3c1`), mapped by two read-only mappers
on 3 Dec and reviewed by two more (§Z.6).

### Z.1 Part V — win-back finds ended services

#### Z.1.1 What the code does today

- **The Uganda win-back** is `lib/WinBack.php`.
  - `cron/customer_reminders.php:62-68` runs it once a day between 09:00 and 17:00 (`cron/master.php:295`, gate
    `reminders`, Uganda through `StaffJobsGate`).
  - It has **no switch of its own**. `NotifyGate::WINBACK_OPTOUT` is defined (`lib/NotifyGate.php:33`) and read nowhere.
  - `run()` returns `['sent' => n, 'skipped' => n]`, which the caller logs as *"Win-back done — sent=N, skipped=N"*
    (`cron/customer_reminders.php:65`).
- **It asks uCRM for status 3, then for 5 if that list is empty**, as the "ended" services: `clients/services?statuses[]=3
  &limit=500` (`WinBack.php:39-40`). **It never asks for 2**, which production reads as "Ended".
- **It never checks a returned service's own status.** It reads only `id`, `clientId`, the name and `activeTo`
  (`:44-48`), and trusts uCRM's filter. Nothing in the repository proves that uCRM applies `statuses[]`: every caller
  assumes it, one comment hedges, and the test fake applies it (`tests/fixtures/fake_ucrm_notify.php:65-75`). It reads
  one page with no offset.
- **Who qualifies:**
  - `activeTo` falls 7–10 days before today, inclusive (`:41-49`);
  - no other service of the client has status **1** (`:53-57`). That read is `get(…) ?? []` (`:54`), so **a failed
    read counts as "no other service"**;
  - the client has a contact phone (`:62`);
  - the number is not on the assistant-off list (`:68-74`);
  - the claim `WB<service id>` succeeds (`:76`). The claim is **per service**, so a client with two ended services in
    the window gets two messages half a second apart (`:50-51, 76-80`).
- **The send** is a fixed text, "We Miss You — DishNet Africa": the customer's name, "your <service> service ended on
  <date>", "reconnection offers", the accounts phone and the support link (`lib/NotificationService.php:1116-1134`).
  - It goes from the accounts sender as `CLASS_PROACTIVE`, so STOP holds it.
  - It is recorded in the ledger as kind `winback`.
- **What happens today depends on whether uCRM applies the filter:**
  - **If it does** (the expected reading), both lists are empty and win-back sends nothing. None of the 18 ended
    services can ever be reached.
  - **If it does not**, the first list is every service. Code-2 customers whose `activeTo` falls in the window are
    reached by accident. An **active** customer whose `activeTo` falls there, and who has no other code-1 service,
    is told their service ended. Which holds was **unknown**, so it was read before the build. **Read 5 Dec: uCRM applies the filter (N-V2), and
    win-back has never sent (N-V3).** So today win-back sends nothing, and keeping it off at the deploy changes nothing.
  - **The first suspended service** (code 3), with the filter applied, would be treated as ended: a customer who has
    not paid would be sent "your service ended… we'd love to have you back".
- **South Sudan's copy** (`cron_maintenance.php:1203-1284`) has the same queries and runs only off Uganda. **It is not
  changed**, under the scope rule.
- **The `activeTo` field.** The owner's screenshot of an "Ended" service (3 Dec) shows its active period with an end
  date. That the API's `activeTo` carries it is **verified**: all 18 ended services carry it (N-V1, 5 Dec).

#### Z.1.2 The design

- **The switch, `winback_ended_enabled`, is read inside `WinBack::run()`** from the `$config` it already receives.
  - Absent or off → **no uCRM request and nothing sent**. `run()` returns `['sent' => 0, 'skipped' => 0]`; its shape is
    unchanged, so the caller still logs "Win-back done". One extra line says *"Win-back off"*.
  - A caller that passes no config, as two test fixtures do, gets "off".
  - **"Off changes nothing" holds only if uCRM applies the filter** (§Z.1.1). If N-V2/N-V3 show win-back messages are
    going today, switching on at the deploy keeps them going, under the corrected rule (decision V1).
- **With the switch on:**
  1. **Ended means status 2, checked on each row.**
     - The list is read with `clients/services?statuses[]=2`, paged with `limit=500&offset=…`.
     - Paging stops at an empty page, a short page, a repeated first page, or 40 pages; the last two are logged.
     - **Only rows whose own integer `status` is 2 are kept**, so the result is right whether or not uCRM applies the
       filter. Codes 3 and 5 are never asked for.
  2. **The client's other services are read strictly.** WinBack reads them with **its own injected uCRM client**, as
     today (`$this->crm->get("clients/{$clientId}/services")`, `WinBack.php:54`), and passes the answer to
     `DishNetTools::strictServiceRows()` (§Y.3 C5). That returns an error, rather than an empty list, for a failed or
     malformed answer. `DishNetTools::liveServices` cannot be used here: it builds its own client from `ucrm.json` and
     cannot take an injected one (`lib/DishNetTools.php:33, 666-676`), so the test fakes would never be reached.
     - **When that read fails, the service is skipped and not claimed.** A later run inside the 4-day window tries
       again. The skip is counted as *could not read*, with one warn line.
  3. **The client is still a customer, and is skipped, when any other service has a status other than 2 or 5.**
     - A live service (`ExistingCustomer::LIVE_STATUSES`, `[1, 3]`) counts, so a client suspended on another service is
       not a former customer.
     - So does any other code (prepared, quoted, deferred, and so on; none exists today): a returning client whose new
       service is being set up is not sent "we miss you".
     - **Code 5 is ignored.** It is "Obsolete" by uCRM's standard numbering and by the code's own comment
       (`cron_maintenance.php:1215`): a service replaced by another one, not a service being set up. A former customer
       who once changed plan would otherwise be skipped for ever. No code 5 exists today.
     - The rule is simply "any other service whose status is not 2 or 5", so the one count, *skipped as still a
       customer*, covers both a live service and another code.
  3b. **An archived client is skipped** *(owner, 5 Dec, V3)*. When the client's own record (`clients/{id}`, read at
     `WinBack.php:59`) has `isArchived` true, the service is skipped and **not claimed**, and counted as *archived*. A
     person filed that client away; unarchiving it in uCRM lets a later run inside the window send. An absent flag
     counts as not archived, so the existing fakes, whose clients carry no such field, keep their results. The check
     comes before the assistant-off hold and the claim. 5 of the 18 ended services of 5 Dec belong to clients absent
     from uCRM's client list, archived by the look of it (§Z.1.5).
  4. **One message per client, not one per service.** The client's ended services in the window are grouped, and only
     the latest is named.
     - The claim `WB<service id>` is taken for **every status-2 service of the client that ended within the last 10
       days**, not only those in today's window. They are taken from both lists: the client's rows in the paged ended
       list (which always holds the in-window service) and the status-2 rows of the client's own read (step 2).
     - So a second service that ended a day or two later, which enters the window on a later run, finds its claim
       taken and sends nothing.
  5. **The setting.** `winback_ended_enabled` is a bool. Absent means off, and it applies to Uganda only. It is added
     to `$FLAGS` in `tools/set_config.php`, and `tools/sales_followup.php show` reports it beside Part E's switch.
  6. **Everything else stays as today:**
     - the 7–10-day window;
     - the contact phone;
     - the assistant-off hold;
     - the claim before the send;
     - `CLASS_PROACTIVE`;
     - the fixed text;
     - the ledger kind.
  7. **One log line of counts**, with no phone and no name. It counts services read, those kept at status 2, those in
     the window, clients skipped as still customers, skipped as *could not read*, skipped as *archived* (V3), and messages sent.
     - Rows whose own status is not 2, although the request asked for 2, also get one warn line. That means uCRM
       ignores the filter.
- **What the first days after switching on will do:** reach the code-2 services whose `activeTo` fell 7–10 days before
  each run. The 18 ended services of 3 Dec mostly ended earlier and fall outside the window, so **there is no
  back-catalogue burst**. N-V1 counts it.

#### Z.1.3 How it meets the rest

- **Part E.** A client with only ended services is not an existing customer (§Y.3 C5), so when they answer a win-back
  message the assistant replies, as E2 intends. The message comes from the accounts sender; the accounts number is in
  Part E's scope, but a former customer gets the assistant there too.
- **The `service.end` webhook message** (`webhook.php:2372-2397`) is unchanged.
- **E3:** unchanged. Part V writes nothing that Part E reads.

#### Z.1.4 Tests

**Existing tests that change, deliberately.** Each is listed here because §Y.7 says Part X's suites run unmodified for
Part E, and these edits are Part V's, not Part E's.

- **`tests/fixtures/notify_reminders_side.php:31`** builds `WinBack` with no config. It now passes `$config` and
  `$dataDir`, with `winback_ended_enabled` on in the harness's config.
  - Without that, `tests/test_reminders_one_path.php` section 5 (`:321`, `:323`) and both section-13 weakened copies
    (`:418-422`) would see nothing sent and fail.
  - Its ended services (`$winbackRun`, `:156-180`) move from status 3 to 2.
- **NA17** (`tests/quote_followup/X_noai.php:441-490`):
  - its fake's services gain `status 2`. They carry no status field today (`:449-451`), so the row check would drop
    them;
  - its book's config (`nx_book`) sets the switch on;
  - **its third run, which passes no config (`:487-489`), now sends nothing.** Its assertion and its label ("a caller
    that passes no tenant: nothing changes") are re-pointed on purpose, to "a caller that passes no config: win-back is
    off";
  - the strict assertion at `:469`, which pins the sends, the claims (`['WB72']`) and `$r === ['sent' => 1,
    'skipped' => 2]`, still holds. Service 72 is claimed from the paged ended list (step 4). `run()`'s shape is unchanged, and the
    strict read of the client's services uses the injected fake (step 2). The fake's `clients/{id}/services` answer,
    `[]` (`:453`), is a well-formed empty list, so it is read as "no other service", as today.
- **Anchors of existing weakened copies:**
  - **the assistant-off hold line** (`WinBack.php:69`) is kept verbatim, so NM27 (`tests/quote_followup/mutants_X.php:
    101-103`) still finds it;
  - **the claim lines change** (step 4), so section 13's second weakened copy, "win-back on the old file guard again"
    (`tests/test_reminders_one_path.php:413-416`, anchored on `WinBack.php:51` and `:76`), is re-pointed to the new
    claim code. It still asserts that a run without the claim sends twice.
- **The fake uCRM** (`tests/fixtures/fake_ucrm_notify.php:89`) gains `limit`/`offset` handling, so a paging case can be
  told apart from a repeated-page case.

**New cases (VB…):**
- switch off → no uCRM request, nothing sent, "Win-back off";
- a code-2 service in the window → one message;
- a code-3 service in the window → none;
- a fake that **ignores** the filter and returns codes 1, 2 and 3 → only the code-2 row is used, plus the warn line;
- 501 ended services → two pages;
- a repeated first page → stop, plus the warn line;
- another service of the client at 3, or at 0 → skipped as still a customer;
- the client's services read fails (HTTP 500) → skipped, not claimed, retried on the next run;
- two ended services in the window for one client → one message, both claimed;
- two ended services that ended one day apart → one message on the first day, nothing the next;
- a client with one service at 2 and one at 5 → the message, naming the code-2 service;
- an archived client with a code-2 service in the window → skipped, not claimed, counted as *archived*; the same client
  unarchived before a later run inside the window → the message (V3);
- South Sudan's copy → unchanged (its existing cases).

**Weakened copies:**
- the row check removed;
- the archived check removed (V3);
- 3 queried as ended;
- other non-ended codes ignored;
- a failed read treated as "none";
- a claim per service only;
- the switch ignored;
- the claim limited to today's window;
- code 5 counted as "still a customer";
- paging removed.

#### Z.1.5 Production values to read before the build (counts only)

- **N-V1:** among the code-2 services, how many have `activeTo` set, and how many fall in each of the last 30 days. It
  sizes the first days and shows whether `activeTo` carries the end date.
- **N-V2:** whether uCRM applies `statuses[]=2`: one request, compared row by row with the full list.
- **N-V3:** whether win-back has sent anything since 5.18.107: the `WB%` keys in `notification_dedup` and the kind
  `winback` rows in `wa_auto_sends`, by day.

With N-V2, N-V3 decides whether "off" at the deploy changes anything (V1).

**Read 5 Dec 07:49 UTC** (§Y.9, third reading):
- **N-V1:** all 18 code-2 services carry `activeTo`. 12 ended in the last 30 days, on eight days between 8 and 27 Nov;
  two fall in the window of a run on 5 Dec (ended 25–28 Nov). **So the first run reaches at most two services, and
  after that about one every two or three days: no burst.**
- **N-V2:** uCRM applies `statuses[]=2`: 18 rows, none at another status, the same 18 as the full list.
- **N-V3:** no `WB` claim in `notification_dedup` at all: win-back has never sent. **So V1's first branch holds: the
  switch goes on after the deploy (§K H0c), not at it.**
- **5 of the 18 belong to clients absent from uCRM's client list**, archived by the look of it. Asked on its own,
  the owner chose **V3**: win-back skips an archived client (step 3b).

**All three, and N-U1 (§Z.2.4), are read by the same read-only command as Part E's (`scripts/part-e-readings.sh`,
§Y.9).** It uses both the full list and the `statuses[]=2` list, each row by its own status, so a default list that
leaves ended services out is still counted. Rehearsed against a fake uCRM that applies the filter and one that
ignores it.

### Z.2 Part U — a customer's standing in the prompt

#### Z.2.1 What the code does today

- **The label's source.** `DishNetTools::normaliseCustomer` sets `is_lead` when uCRM's `isLead` is true **or
  `clientType` is 1** (`lib/DishNetTools.php:594`).
  - The brain prints *"Status: Prospect, not yet a customer"* or *"Status: Existing customer"* from it
    (`lib/DishNetAiBrain.php:1635-1636`), on every number.
  - Production has 7 paying clients with `clientType` 1 and `isLead` false.
  - The plugin's own uCRM probe calls `clientType` 1 a "residential person" (`lib/EfrisInvoiceMapper.php:103-106`).
  - E-mail drafts already use `isLead` alone (`lib/InboundMailWorker.php:273`).
- **The second customer line**, *"Service: has a live service with us"* / *"Service: none active yet — sign-up in
  progress"*, follows `has_service` (`DishNetAiBrain.php:1638-1639`).
- **The sales posture** (`:209-241`, sales only) also follows `has_service`:
  - false → *"IN OUR BILLING SYSTEM BUT HAS NO ACTIVE SERVICE YET — a sign-up in progress. A colleague has probably
    just created their account and sent a quotation… Carry the sale through"*;
  - true or absent → service mode.
  - `has_service` is set on the sales lines only, from statuses `[1, 3]` (W:576-589).
- **Where the context is built.** On the sales lines `buildContext` returns `BrainContext::build(...)` (W:703-728),
  which keeps only `name`, `is_lead` and `has_service` (`lib/BrainContext.php:166-179`; `_raw` is never present).
  On support and accounts the legacy context reaches the brain whole (W:731).
- **Contradictions measured** (mapper, 3 Dec), per kind of identified client:

  | Client | Sales today | Support today |
  |---|---|---|
  | (a) `clientType` 2, a code-1 service | Existing customer, service mode | Existing customer, "status 1" |
  | (b) `clientType` 1, `isLead` false, a code-1 service | **"Prospect"** beside "has a live service" and service mode | **"Prospect"** beside "status 1" |
  | (c) `clientType` 1, only code-2 services (a former customer) | "Prospect" and the **sign-up posture** ("a colleague … sent a quotation") | "Prospect" beside "status 2" |
  | (d) `clientType` 2, only code-2 services | **"Existing customer" beside "sign-up in progress"** | "Existing customer" beside "status 2" |
  | (e) `isLead` true, no services | "Prospect" and the sign-up posture | "Prospect" |
  | (f) identified, no services, not a lead | the label follows `clientType`; the sign-up posture | the label only |

- **The support number shows raw status integers** ("status 1", "status 2", `DishNetAiBrain.php:1835-1844`), while its
  role text speaks of "suspended or expired" (`:1127`).
- **A uCRM read failure on the sales lines looks like "no service".** `getCustomerServices` returns `ok` with `[]`
  (`DishNetTools.php:163`), so during an outage a customer with a live service gets the sign-up posture. The comment
  at W:575-576 says the opposite: "a failed read leaves the key out".
- **With Part E on (scope `all`)** a client in (a) or (b) normally never reaches the model on WhatsApp. The exceptions
  are conversation 0, a failed services read (E4) and a claim that cannot be written (§Y.3). Cases (c)–(f) still do,
  and (a)/(b) do whenever Part E is off.

#### Z.2.2 The design

- **The switch:** `customer_standing_enabled`, Uganda only, off by default. Off, the prompt is byte for byte today's.
- **Where it is computed: inside `buildContext`, before `BrainContext::build`**, so the new leaf passes through the
  contract like every other.
  - On the sales lines and the support number, `buildContext` reads the services itself, with Part U on, through
    `DishNetTools::liveServices($clientId, false)` (§Y.3 C5): today's timeouts, but an **error** on failure or on a
    malformed answer instead of an empty list.
  - That list also serves the sales `has_service` and the support prompt. Part E's C5 reads it and takes it as decisive
    even when empty (§Y.3), so no extra request is made.
  - **The setting.** `customer_standing_enabled` is a bool. Absent means off, and it applies to Uganda only. It is added
    to `$FLAGS` in `tools/set_config.php` and reported by `tools/sales_followup.php show`.
  - `buildContext` also keeps uCRM's own `isLead` (from `_raw`), which `is_lead` cannot give, because it folds in
    `clientType`. It is read as §G.2 item 2 says: `_raw.isLead`, or `_raw.is_lead` on the index-row fallback
    *(review 3, NL-Y2)*.
- **One standing per turn**, a new leaf `customer.standing`, with six values:

  | Standing | When | The DATA line |
  |---|---|---|
  | `existing` | a service in `LIVE_STATUSES` | *"Status: Existing customer — has a live service with us"* |
  | `former` | services read; none live; every service at status 2 or 5 (5, "Obsolete", is a superseded service) | *"Status: Former customer — their service has ended"* |
  | `lead` | services read and none; uCRM's own lead flag true (§G.2 item 2) | *"Status: Prospect in our billing system — no service yet"* |
  | `registered` | services read and none; that flag false or unreadable | *"Status: In our billing system — no service yet"* |
  | `other` | services read; none live; at least one at a code other than 2 or 5 | *"Status: In our billing system"* (no claim about service) |
  | `unknown` | the services were not read: a failure, or the accounts number | *"Status: In our billing system"* (no claim about service) |

  - `clientType` is never read.
  - `other` also writes Part E's warn line (§Y.3 C5), since no such code exists today.
  - **With a standing present, this one line replaces both the Status line and the Service line** (`DishNetAiBrain.php:
    1635-1639`), so no "sign-up in progress" can sit beside "former" or "unknown".
  - **The accounts number** reads no services in `buildContext`.
  - **When Part E's own read (§Y.3 C5) then succeeds**, after Part U's read failed or on the accounts number, the
    worker recomputes the standing and `has_service` from Part E's rows before `askBrain`. On the sales lines it builds
    the context again through `BrainContext::build`, so the contract still governs. A turn Part E sends on to the
    assistant then carries the true standing: `former`, `lead`, `registered` or `other`, instead of `unknown`.
  - With Part E off, or when its read fails too, the accounts number stays `unknown`.
- **Part N/L's exit (b)** (§G.2 item 2, §H item 4) drops `customer` on every line with registry role `sales` for a
  lead the plugin created (NL-R14).
  With Part U on it is decided on the standing:
  - plugin provenance, uCRM's own lead flag true or unreadable (§G.2 item 2, NL-Y2), and a standing that is none of
    `existing`, `former` and `other` → drop `customer`, so the prospect rules apply. In an outage, a plugin-created lead is far more likely a prospect than a customer;
  - any other standing → keep `customer`.

  Today a failed read gives `has_service` false, so the lead is dropped. This keeps that outcome.
- **The sales posture follows the standing:**

  | Standing | Posture |
  |---|---|
  | `existing`, `unknown` | service mode, as today when `has_service` is absent. The outage case comes back to the comment's intent |
  | `lead`, `registered`, `other` | the sign-up posture, as today. `other` is a service being prepared, quoted or deferred, which is what the sign-up posture was written for, and Part V reads the same codes the same way (§Z.1.2 step 3) |
  | `former` | **a new posture, worded by the owner (U1)** |

  **Where:** the posture block in `DishNetAiBrain::buildSystemPrompt` (`lib/DishNetAiBrain.php:213-242`) reads
  `customer.standing` first when it is present, and holds the `former` text (U1). With no standing it falls back to
  today's `has_service` logic, which keeps South Sudan and the golden prompts of section G unchanged.

  The wording for `former` (U1, chosen 3 Dec): *"THIS PERSON WAS A DISHNET CUSTOMER; THEIR SERVICE HAS ENDED. They may be coming back.
  Welcome them, answer as you would a new connection, and ESCALATE when they want to reconnect. Do not assume a
  quotation was sent."*

  In override mode (`bot_instructions_mode = override`) no posture block is sent, as today
  (`DishNetAiBrain.php:738-748`); the DATA line still is.
- **The support number's service lines gain their meaning:** "status 1" becomes *"active"*, 2 *"ended"*, 3
  *"suspended"*, and any other code keeps *"status N"*.
- **The contract.** `BrainContext::CONTRACT` gains the leaf `standing` (its six values) deliberately, and
  `tests/test_brain_context.php:139` changes with this section's reference.
- **What is not changed:**
  - `normaliseCustomer` and its `is_lead`. South Sudan, `ai_tools.php`, `ShopBotPayload`, the dashboards and the
    customer app read it;
  - e-mail drafts;
  - the external-brain payload. `tests/test_shopbot_payload.php:155` stays as it is.

#### Z.2.3 Tests

- **Golden prompts:** `tests/test_sales_numbers.php` section G compares 24 prompts by hash with the 5.18.88 brain. With
  the switch off it must pass untouched.
- **New cases (US…):** each kind (a)–(f), plus `other`, on sales, support and accounts:
  - the standing;
  - the one DATA line, with **no "sign-up in progress" text in it for `former`, `unknown` or `other`**;
  - the posture.
- **The outage:** the services read fails, or answers non-JSON → `unknown` and service mode, with no sign-up text.
- **`other`:** a client whose only service is at code 0 → the sign-up posture, and no "EXISTING DISHNET CUSTOMER"
  text. A client with services at 2 and 5 only → `former`.
- **The recompute:** Part U's read fails, then Part E's read shows code 2 only → `former` and its posture, not
  `unknown`. On the accounts number, Part E's read showing nothing → `registered` or `lead`.
- **Exit (b):** Parts L and U on, a plugin-created lead, the services read failing → `customer` dropped and the
  prospect rules. **Run at M2**, with Part L's provenance (§Z.5, M-1; NL-R14).
- **Exit (b) in a full outage** *(review 3, NL-Y2)*: the identity from the index row (`is_lead` 1), and both uCRM reads
  failing → `customer` dropped, the prospect rules, and the conversation linked `ai_identified_lead`. Its control
  *(review 4, NL-Z5)*: the same outage with the index row at `is_lead` 0 (a converted plugin client) → `customer`
  kept and the link `ai_identified`. Run at M2.
- **The external brain** (`shopbot_ai_url` set): in both outage forms, its payload carries no `has_service`, as
  §Z.4 states.
- **Mixed and missing flags:**
  - a lead (`isLead` true) with a live service → `existing`;
  - an index-row fallback (`_raw.is_lead`, no `isLead`), with the services read and none: `is_lead` 1 → `lead`;
    0 or absent → `registered` (NL-Y2).
- **Part E on:** (a)/(b) never reach the model; (c)–(f) carry their standing.
- **Support:** the service lines read "active", "ended" and "suspended".
- **Weakened copies:**
  - `clientType` read again;
  - a failed read treated as "none";
  - `former` given the sign-up posture;
  - the Service line kept beside the standing;
  - the accounts number given `lead`;
  - the switch ignored;
  - the leaf leaked into `ShopBotPayload`.

#### Z.2.4 Production value to read before the build

- **N-U1:** the split of identified clients into (a)–(f) and `other`: counts of clients by `isLead` × the kinds of
  service they hold. Counts only.

**Read 5 Dec** (384 clients in uCRM's list): a live service — 35, none `isLead`; no service — 9 not `isLead` and 334
`isLead`; only ended services — 6, none `isLead`. So today's standings would be `existing` 35, `lead` 334,
`registered` 9, `former` 6, and `other` none, since no code but 1 and 2 exists. The 7 `clientType` 1 clients with a
live service (N-E4) are among the 35 `existing` that today's prompt calls prospects (F-D).

### Z.3 Decisions for the owner — answered 3 Dec

The owner chose every recommendation (3 Dec).

| | Question | Decided |
|---|---|---|
| **V1** | When does win-back start reaching ended customers? | Switch `winback_ended_enabled` on after the deploy, once N-V1–N-V3 are read. It sends only to services that ended 7–10 days earlier, one message per client, so there is no burst. If N-V3 shows win-back messages going today, switch it on at the deploy so they do not stop |
| **V2** | The win-back message's text ("We Miss You — DishNet Africa…", fixed today) | Keep it. Reviewing it is the owner's option |
| **U1** | The words of the new "former customer" posture on the sales lines | The text in §Z.2.2 |
| **V3** | *(asked 5 Dec, after the readings)* Should win-back message a client archived in uCRM? | **No**: skipped, not claimed and counted; unarchiving the client in uCRM lets a later run inside the window send (§Z.1.2 step 3b) |
| **U2** | Switch on together with Part E, or after? | Together. With Part E on, the assistant mostly meets former customers, leads and registered clients: exactly the cases Part U makes truthful |

### Z.4 Known limits

- **An archived client is never won back** (V3). A person who wants one won back unarchives the client in uCRM first.
- **South Sudan's win-back copy keeps the same defect**: statuses 3 and 5, sent as transactional, with a file guard
  that repeats. It is out of scope by the release rule and recorded for South Sudan.
- **Code 3 = "Suspended" is unobserved.** Part E's warn line (§Y.3 C5) and Part U's `other` are the first signals of
  a surprise.
- **Part U adds no standing for the external brain** (`shopbot_ai_url` set; W:831-836). Its payload keeps `is_lead` and
  `has_service` (`lib/ShopBotPayload.php:146-149`). One thing does change there: with Part U on, a failed or malformed
  services read leaves `has_service` out, where today it is false. So during an outage the external brain gets service
  mode instead of the sign-up posture, which is the same correction as in-process.
- **Other screens keep their own, contradictory status maps.**
  - In the Inbox chat header, `includes/api/api_whatsapp.php:390` reads 2 as "Suspended", and 30 places give codes a
    meaning (mapper, 3 Dec).
  - These are staff screens, not the assistant, and are recorded for a later cleanup.
- **The prospect label on staff screens and in the customer app** still follows `clientType` 1
  (`CustomerAccountService.php:77`). Unchanged.

### Z.5 Build order

**M0b** (§M) comes after M0 (Part E):
1. `liveServices`' `$short` parameter;
2. Part V in `WinBack`, then its fixture and test edits;
3. Part U in `buildContext` (with the recompute after Part E's read), `BrainContext`, the brain's DATA line and its
   posture block, then its tests. **Part N/L's exit (b) on the standing is built in M2**, which reads the provenance only
   §H item 3 writes, and depends on M0b *(re-map, M-1)*.

### Z.6 Review 1 (3 Dec; two read-only reviewers on `adc5178`)

**18 findings, all confirmed, 42 claims verified.** V- and U- are the claims reviewer's; V-n and U-n the adversary's.

| Finding | What it found | Applied |
|---|---|---|
| V-T1, V-1 (major) | The switch off by default breaks existing win-back tests (sections 5 and 13, NA17), and the design said NA17's assertions were unchanged | Where the switch is read; the three test edits listed, NA17's third run re-pointed on purpose (§Z.1.4) |
| V-F1, V-2 (major) | A failed read of the client's other services would send "your service ended" to a live customer | The strict read; skip and do not claim on failure (§Z.1.2, step 2) |
| U-D1, U-2 (major) | The DATA Service line would still say "sign-up in progress" beside the new standing | One line replaces both (§Z.2.2) |
| U-4 | A non-JSON 200 becomes a one-row list: "non-empty" is not "real". This also corrects Part E (§Y.2, §Y.3 C5) | Only lists of well-formed rows count; `liveServices` rejects the rest |
| U-B1, U-3 | The standing computed after Part E's check would bypass the contract; `isLead` was not kept | Computed inside `buildContext` before the build; `isLead` kept |
| U-C1, U-1 | The accounts rule contradicted the table | Accounts is always `unknown` |
| U-C2, V-4 | Codes neither live nor ended had no rule | `other` in Part U; skip as still a customer in Part V |
| V-3 | Two ended services gave two messages | One message per client per run |
| V-5 | "Off changes nothing" holds only if uCRM applies the filter | Stated; N-V2 and N-V3; V1 |
| V-T2 | The fake ignores `limit`/`offset` | It gains them |
| U-S1 | Part U has no effect with `shopbot_ai_url` set | §Z.4 |
| U-L1 | A citation off by one line | W:575-576 |

### Z.7 Review 2 (3 Dec; two read-only reviewers on `d788617`, with the decisions recorded)

**14 findings (10 distinct), all confirmed, 41 claims verified.**

| Finding | What it found | Applied |
|---|---|---|
| ZV-1, V-A1 (major) | The strict read through `liveServices` cannot reach WinBack's injected uCRM client, so NA17's first run would send nothing | `DishNetTools::strictServiceRows()`, applied by WinBack to its own client (§Z.1.2 step 2); NA17 unchanged, explained (§Z.1.4) |
| V-A2 | Two services that ended a day apart still gave two messages on two days | Every status-2 service ended in the last 10 days is claimed (step 4); a case |
| ZU-1, U-A1 | `other` was given service mode, unlike today and unlike Part V's reading of the same codes | The sign-up posture (§Z.2.2); a case |
| ZV-2, V-A4 | The changed claim lines break the anchors of section 13's weakened copy | Re-pointed, stated; the hold line kept verbatim for NM27 (§Z.1.4) |
| VU-A3 | Neither new switch was declared in the settings tool | Both in `$FLAGS`, reported by `sales_followup show` (§Z.1.2, §Z.2.2); §K names the tool |
| ZU-2 | C5 would read again after a strict empty answer | C5 takes a strict empty answer as decisive (§Y.3) |
| ZU-3, U-A2 | "Part U changes nothing for the external brain" was not quite true | §Z.4 corrected; a case |
| ZU-4 | "(a)/(b) never reach the model with Part E on" overstated it | The three exceptions named (§Z.2.1) |
| ZK-1 | §K said every switch stays off, but H0c may turn win-back on at the deploy | The exception named |
| ZK-2 | H0b's check passes on support whatever Part U does | It names the sales lines |

### Z.8 Review 3 (3 Dec; two read-only reviewers on `2937fc9`)

**7 findings (6 distinct), all minor and all confirmed; 33 claims verified.** The rounds went 18, 14, then 7, none of
them major.

| Finding | What it found | Applied |
|---|---|---|
| Z-1, ZR-V1 | Which list the claims come from was ambiguous; read one way, NA17's claim `WB72` would be lost | Both lists named (step 4); NA17's claim explained, citation corrected to `:469` |
| ZR-VU3 | Code 5 ("Obsolete", a superseded service) was read as "being set up" | 5 ignored in Part V; counted with 2 for `former` in Part U; cases |
| ZR-U1 | With Parts E and U on, the standing stayed `unknown` after Part E's own read succeeded | The worker recomputes it from Part E's rows and rebuilds the context (§Z.2.2); a case |
| ZR-U2 | How the standing meets Part N/L's exit (b) in an outage | Decided on the standing (§Z.2.2, §G.2); a case |
| Z-3 | Where the `former` posture lives, missing from the build order | The posture block named (§Z.2.2, §Z.5) |
| Z-2 | The weakened copy "live set reduced to 1" could not be caught | Removed; "code 5 counted as still a customer" added |

---

## K. The owner's settings after the deploy (these parts)

The steps for H, N/L and S from docs/76 §K as it stood on 21 Nov, renumbered H1–H3 here so that "§K step 3" cannot
mean both W.1 (docs/76) and H. H0 is Part E's (§Y). 5.18.107's own steps are docs/76 §K steps 0–5.

**Amended 20 Dec (§R.6.5, RVC-9; the owner's O-4 and O-5):** no switch may be on at stage A (RD8); 5.18.109 ships only
H0, H0b and H0c of the steps below, in O-4's order (RD22: the same-day FW steps and O15, then H0 and H0b, then Part QF's
switch-on, then H0c last — or first, right after the deploy, only if stage A reads win-back sending, RD13/RD33); every
test uses a staff member's own phone on a staff-only test client (RVS-13, QD33), never a customer's number. H1–H3
belong to the later release with Parts H, S, N and L.

**Amended 31 Dec (root `docs/82` AC-O2 (a), the owner's *"Part U only (Recommended)"*):** H0 is not taken: Part E
stays off until Part AC retires it (AC-D22). H0b is taken alone. Its live test from a staff-only test client is
replaced, on the owner's choice of the same day (*"Read-only check (Recommended)"*), by `scripts/standing-readings.sh`
(N-SU1 to N-SU5). It is read only: through the installed code, it shows what the assistant is told about each
identified client who wrote in lately, without Part U and with it, run before the switch and again after. The
`--after-only` keeps printing H0 while `existing_customer_enabled` reads off; that command is not run.

All switches stay off at the deploy, except `winback_ended_enabled` when H0c says otherwise. Turn them on one at a time,
**in this order**, with `tools/set_config.php`, and check each with a test from a non-staff number.

- **H0 — E (Part E, §Y).** `LIVE_STATUSES` is already pinned in the build from N-E1, so there is nothing to set for it.
   - The decisions of 3 Dec are the defaults: scope `all` (E6), the built-in text (E5), 12 hours and 3 hours (E7).
     Nothing is set but the switch.
   - Turn on `existing_customer_enabled`.
   - Check it from a number that:
     - uCRM holds for exactly one client, with an active service;
     - is not on the staff list or on the assistant-off list;
     - writes to a sales line or the support number, in a chat **no colleague has ever answered**, or to a line it has
       never written to;
     - has had no holding line, voice acknowledgement or colleague's reply in the last `existing_customer_reply_hours`.

     Expected:
     - one fixed reply, "Needs Reply" in the Inbox, and the alert to the expected person (E10);
     - a second message → no reply, only the in-window alert once its cooldown allows.

     A chat a colleague has answered shows "Active" instead, and its alert says so. A colleague's reply inside the
     human pause parks the message, as today.

- **H0b — U (§Z.2), together with Part E (U2, decided 3 Dec):** turn on `customer_standing_enabled` right after H0. Check it from a number
  uCRM holds for a former customer (only ended services), **writing to the sales number or a salesperson's line**. The
  posture exists only there; on support or accounts the check would pass whatever Part U does. The assistant's reply
  should welcome them back, and must not speak of a quotation already sent.
- **H0c — V (§Z.1, V1, decided 3 Dec):** after the read-only check N-V1–N-V3, turn on `winback_ended_enabled`. If N-V3
  shows win-back sending today, it is turned on at the deploy instead, so nothing stops. **Read 5 Dec: N-V3 shows
  none, so it goes on after the deploy.** Check the next day's win-back log line:
  its counts show services read, kept at status 2, in the window, and sent.

- **H1 — H:** check that `wa_send_ledger` is `on` (the switch refuses otherwise), then `price_hi_enabled` on. Check it
  *(K-1a)* from a number uCRM does not hold with a live service, writing to a department number (not a salesperson's
  line, gate 11), in a chat no colleague has answered, not `needs_human` (gate 6b) and never closed in the Inbox
  (gate 6c, R3-H2), with no live quotation (gate 8),
  inside Monday to Saturday 08:00–20:00 (gate 13).
- **H2 — N and L.**
   - Check that `ai_lead_capture` and `ai_qualification` are on, and that the prompt is not in override mode with custom
     text.
   - Then turn on `lead_ask_enabled` and `lead_contact_enabled`, and in the same step run the v11 settings-text script
     (§G.3.2), which removes the NAME AND EMAIL paragraph.
   - Check it from a number **uCRM does not hold at all** (a client without the plugin's provenance fails item 2), that
     has **never been asked** (`lead_ask_at` empty on all its conversations, item 5), that is not on the staff or
     assistant-off list, and whose chat no colleague has answered. Its lead, if it has one, must not already hold
     both a real name and an email (item 6), and it must hold no live or `unknown` quotation, since Part K is on in
     production (item 7). Otherwise Part E (on since H0), or item 2, 5, 6, 7 or 7b, intercepts it *(K-1, NL-R12;
     review 3, NL-Y7)*.
     Note whether Part Q is on, for item 8's check.
   - `ai_crm_lead_sync` goes on only on the owner's word, after decision O6. The build carries §H item 11, so the
     plugin's own lead clients get no welcome; after switch-on, check that the first synced lead's number received
     no message from uCRM's `client.add` (NL-Y1).
   - A number-only lead appears in uCRM as **"Customer"**, with the number on its phone contact (§H item 12, O17).
     Staff find it there by the number, or from the plugin's Leads page.
- **H3 — S:** raise `followup_daily_cap`, then turn on `followup_same_day_enabled`. Check it under the same conditions
  as H1 *(K-1a)*. An existing customer's same-day step is a draft that waits for approval (§F.2), not a send.

---

## L. Tests (these parts)

Carried from docs/76 §L. New test files: `test_price_hi.php`, `test_followup_same_day.php`,
`test_lead_contact.php`. How cases are driven, and the weakened copies, as docs/76 §L says.

**H — the "Hi"**
- **What counts as priced:**
  - a flyer-only priced turn is anchored on the flyer row;
  - a failed flyer, or one held by the cooldown, is anchored on the text row;
  - a payment number, an office number or a figure the customer typed is not priced;
  - a balance reply on the accounts number whose amount equals a plan price is not priced (H-02); nor a partly paid
    invoice's total, a credit balance, or a support reply quoting the customer's own service price (H-02a);
  - a priced text reply plus a photo and no flyer is anchored on the photo row and sends a "Hi" (H-01);
  - a `COLLEAGUE_LINE` turn is not priced; a reply the Part K floor let through is not priced (H-05).
- **The customer moves first:**
  - two inbound messages, the second answered without a price, send no "Hi";
  - a photo stored after the priced turn's inbound row, before the anchor or in the same second, sends no "Hi";
  - a reply on another number of the phone sends no "Hi";
  - a reaction to the priced reply during the wait → the "Hi" is sent, so the behaviour is pinned (R6-5);
  - **gate 4 (b)** *(review 7, RV7-1)*, with the ledger on: a view-once or disappearing reply during the wait, which
    leaves only an `in` seen mark and no row (`lib/ConversationService.php:1163-1199`, `evo_webhook.php:296-302`),
    gives `replied`, on this channel and on another channel of the phone. A mark before the priced turn's inbound row
    does not stop the "Hi"; a mark between that row and the anchor does, as a stored row does (RV8-H1). A weakened
    copy without clause (b) is caught by the first case, and one bounded by `anchor_at` by the between case.
- **Our side moves first:**
  - a quotation sent on the support number during the wait sends no "Hi";
  - a live quotation at send time sends no "Hi".
- **The timer:**
  - two priced turns in one worker run, in different buckets, are each sent within 15 seconds of their own `due_at`
    with no master pass;
  - `price_hi_minutes` = 30 with an early spawn is accepted;
  - a worker killed by a fatal while a sleeper is alive does not make the next `run_worker` skip.
- **Claims and limits:**
  - the first "Hi" is not refused by its own claim;
  - a spacing deferral is sent on a later pass, or ended by gate 2, and never becomes uncertain;
  - a stale claim from a pass that died before the send neither becomes uncertain nor blocks a later "Hi";
  - an uncertain "Hi" is never sent twice.
- **Every silence the owner named**, each gate alone, each with a weakened copy that removes only that gate:
  - gate 5: a colleague takes over in the Inbox during the wait, with no outbound row → `person`;
  - gate 6: the AI pause is running at send time → `paused`;
  - gate 6, timed *(review 3, R3-H3)*: a `human_active` chat whose `last_human_reply_at` is older than
    `wa_human_cooldown_minutes`, with no colleague activity after the anchor → the "Hi" is sent. A weakened copy that
    reads gate 6 as `state = human_active` alone is caught by this case;
  - gate 6b: the conversation is `needs_human` → `needs_human` (H-03);
  - gate 6c: the conversation is closed in the Inbox during the wait → `closed` (RH-1); one closed before the priced
    turn → `closed` too (R3-H2);
  - gate 7: an `ai.reply` or `ai.voice_ack` for the phone is pending, processing, or failed with attempts left → `busy`;
  - gate 9: the number becomes a staff or colleague number after the priced turn → `staff`; the number is put on the
    "assistant off" list → `no_ai`; the list cannot be read → the claim is released, never sent, with a weakened copy
    that treats a throw as "not listed" (H-07);
  - gates 10 and 11: the policy refuses the channel → `policy`; an owned-number hold → `held`;
  - gate 12: STOP recorded for the phone before the send, on this channel or another → `skipped: opted_out`, not
    `failed`;
  - gate 13: due outside Monday to Saturday, 08:00–20:00 → `window`;
  - gate 14: a second priced turn after a sent, uncertain or claimed "Hi" inside the O1 period → `once`; with O1b,
    another automated message already sent to the phone that day → `phone_today`; with O1c, the daily limit reached →
    `daily_cap`.
- **The daily limit (O1c):**
  - under (a), the handset's proactive rows plus its earlier "Hi" rows for the Kampala day reaching
    `wa_send_daily_cap` → `daily_cap`. "Hi"s alone, with no other sender that day, also reach it. A weakened copy that
    counts only `proactive = 1` rows (so a "Hi" never counts) is caught;
  - under (b), only the "Hi" rows count, against `price_hi_daily_cap`;
  - the count reads each row's Kampala `local_day`, never its UTC date: a row written between 00:00 and 03:00 Kampala
    time, which is still the previous UTC day, counts towards that Kampala day;
  - `WaSendBudget::claim()` and the other senders are unchanged.
- **The send's other outcomes** (H-09): refused by the policy → `skipped: policy`, no ledger row; suppressed by an
  opt-out → `skipped: opted_out`, no ledger row.
- **The text** (H-08): `set_config` refuses a `price_hi_text` with an escalation word; a stored one falls back to `Hi`;
  the default matches none.
- **Part E** (H-04): a Part E fixed reply during the wait → no "Hi".
- **Erasure** (H-11a, RH-2): a row erased before its due is never sent; the trigger refuses any change to
  `wa_price_hi.phone` except the erase;
  `sales_followup.php erase` blanks it and prints a count line with no number; another phone's row is unchanged.
- **Under production's settings** (HS-14): the H cases run with burst merge on and Part K on; a case that needs separate
  turns keeps an off copy. A merged burst writes one row on the newest event's inbound row; a carried older event
  writes nothing and leaves a pending row pending.
- **The ledger off:** with `wa_send_ledger` not `on`, the pass ends every due row `off` (gate 1) and sends nothing, and
  `price_hi_enabled` refuses to turn on. A weakened copy without the ledger check is caught.
- **Gate 1's other conditions** *(review 7, RV7-2)*: the switch turned off with a row pending ends it `off` with no
  send, and a weakened copy whose gate 1 ignores the switch is caught; `ai_enabled` off ends it `off`.
- **South Sudan** *(review 7, RV7-2)*: with `price_hi_enabled` set in its settings, no `wa_price_hi` row is written,
  `run_worker.php` spawns no `--wake`, and the reply is today's byte for byte. **No `wa_price_hi` statement is issued
  at all**, counted through the seam (§C.2) as WB25 counts the burst's (`tests/quote_followup/WB_burst.php:780-789`)
  *(review 8, RV8-H2; review 9, RV9-H2)*. Weakened copies without the Uganda gate on the write, and on the settle,
  are each caught: a settle that skips the gate changes no row on South Sudan, so only the count shows it.
- **The post-send block survives a failure here** *(RV8-H2, split by review 9, RV9-H1)*, each through the seam:
  - a priced turn carrying a LEAD, the write made to throw → the lead is captured and `crm.lead.sync` emitted;
  - an escalating turn, and a Part K turn, with a pending row present, the settle made to throw → the hand-over and
    the Part K alert still run.

  Weakened copies without the inner `try`, and with only the write inside it, are each caught (the second by the
  settle case).

**S — the same-day reminder**
- the one-a-day rule in record mode; and *(review 5, R5-S3)* the run deferring a second same-day evaluation for the
  phone, the sender refusing with the ledger off and in claim mode, and a weakened copy that counts from
  `wa_auto_sends` (written only while the ledger is on), caught by the ledger-off case;
- the schedule reaching `open()` and `recordSend()`;
- **the doctor:** with same-day on, the candidate window and the printed hours both use `followup_first_hours`; with it
  off, they print 24;
- step 2 at exactly send + 48 h on South Sudan and on Uganda with the switch off;
- **the "add" shape `[1 => N, 2 => 24, 3 => 72]`:**
  - after a punctual step-1 send, step 2 is due at exactly `last_customer_at` + 24 h, which is send + (24 − N);
  - after step 2, step 3 is due at exactly send + 48 h;
  - a weakened copy in which `dueAt` reads the constant must fail;
  - a weakened copy that applies the 24-hour step-2 floor under "add" must fail;
- **the "replace" shape `[1 => N, 2 => 72]`:** step 2 comes no earlier than 24 h after the step-1 send.
- **Part E** (S-02): a Part E fixed reply, then the same-day step → a draft that never sends itself, counted against
  the run limit.
- **The WAIT cap** (S-01) is asserted where `followup_run.php` sets the WAIT's due; a weakened copy in which the run's
  cap reads the constant schedule is caught (RS-2).
- **The same-day line in the evaluator's prompt** *(review 4, R4-S3)*:
  - Uganda, S on, the evaluation on the customer's Kampala day: the line is present, and it forbids naming the day;
  - the same follow-up evaluated on the next Kampala day: the line is absent;
  - S off on Uganda, and South Sudan: the prompt is 5.18.107's byte for byte;
  - the routes by which a draft leaves on a later day (the window hold, the §F.3 deferral, next-day approval): the
    draft sent is the one written, with no re-write;
  - weakened copies: the flag set without the Uganda gate (with no data directory, `StaffJobsGate` reads South
    Sudan, `tests/test_staff_jobs_gate.php:76-79`), and the line phrased as "the customer wrote today". Each is
    caught.

**N and L — name, email and leads**
- **The count:** what it includes and leaves out.
- **No question is asked when:**
  - `ai_lead_capture` is off;
  - `ai_qualification` is off;
  - override mode with custom text;
  - L is off and no lead exists;
  - on the support number with sales-on-all off.
- **When the question is asked:**
  - a Q-and-N turn defers it;
  - a guard-blocked turn, an escalated turn, and a turn whose builder refused at reply time each carry no question and
    leave `lead_ask_at` empty;
  - a may-have-been-sent reply counts as asked only when it carried the question;
  - a second number of the same phone is not asked again;
  - one worker run carries the "no question" line only on the turn N fires;
  - each case has a weakened copy that appends on the leaf alone.
- **Re-map cases (3 Dec):**
  - **the contract** (N-1): `lead_ask` alone travels; `quotation_offer` alone is byte for byte today's; both travel; a
    non-true `lead_ask` never travels. `tests/test_brain_context.php:92` and `:94` are re-pointed deliberately, because
    5.18.107 pins `turn` to one leaf;
  - **the merge in the worker** *(review 3, NL-Y6)*: Part Q on and the offer set, items 1–7b holding, and the model
    writes no `<<QUOTATION>>` → the prompt carries the "no question" line, and the reply ends with `lead_ask_text`. A
    weakened copy that keeps W:701's assignment after `lead_ask` is set is caught;
  - **Part E** (N-3): Part E on, a plugin-created lead, the services read failing, then (i) C5 shows a live service →
    the fixed reply, no lead, no `lead_ask_at`; (ii) **with Part U on**, C5 shows code 2 only → `customer` kept, no
    `lead_ask`; (ii′) **with Part U off**, the same → `customer` dropped by exit (b), as 5.18.107's failed read gives
    (NL-R9); and a case where the strict check fails with Part U's recompute active (NL-R8);
  - **item 3** (N-4): `captureContact()` made to throw → no question, `lead_ask_at` empty;
  - **item 10** (NL-X2): the counted message carries both name and email → no question, `lead_ask_at` empty; a weakened
    copy that ignores `$ai['lead']` is caught;
  - **the closed lead** (NL-R2): a closed AI lead linked to the conversation, then Parts N and L on → the answer lands
    on the open lead and its marker clears; South Sudan's `capture()` unchanged; on Uganda with both switches off,
    5.18.107's outcome: the LEAD enriches the closed lead, and a weakened copy without the switch gate is caught
    (NL-Y10); **a won lead** linked to the conversation, no open lead, Part N alone on, a qualified LEAD → a new open
    lead, through the floor (NL-Z9);
  - **item 7b** (N-5, NL-R1): a colleague's reply earlier in the conversation → no question, no number-only lead; also a
    handset "Team" row and a seen mark **before** the first inbound row; an "out" seen mark written **before the
    conversation row exists**; weakened copies that drop the item, that start from the first inbound row, or that start
    from `created_at`, are caught (NL-X1);
  - **item 7** (N-7): Part K's `unknown` → no question;
  - **item 8** (N-8): a weakened copy that ignores `quotation_placed` is caught;
  - **the external brain** (N-9): `shopbot_ai_url` set → no question;
  - **the answer turn with Part Q on** (N-6, NL-R3): `quotation_offer` set, v10's settings text appended in append
    mode, the customer asks for an emailed quotation → the hand-over, not the code-built quotation; with
    `lead_ask_enabled` off → 5.18.107's Part Q prompt byte for byte; the website chat's prompt byte for byte with
    `lead_ask_enabled` on and off, given the same settings text (NL-X8). Under O16 (b), v11's website-only addition
    appears on the website chat alone (NL-Y8);
  - **the count under burst merge** (N-10): N rows in one burst → one reply, which may carry the question.
- **Re-map cases for L (3 Dec):**
  - **L-4**: a converted client (`isLead` false, `clientType` 1) is not dropped by exit (b); a weakened copy that reads
    `is_lead` is caught; **in a full outage** (the identity from the index row, `is_lead` 1, both uCRM reads failing)
    `customer` is dropped and the link is `ai_identified_lead`, outside `TRUSTED_LINKS` *(review 3, NL-Y2)*; and the
    same outage with the index row at `is_lead` 0 (a converted plugin client) keeps `customer` and links
    `ai_identified`. A weakened copy that reads only `_raw.isLead` finds no flag there, counts it as a lead, and is
    caught by this second case; the first is its positive control *(review 4, NL-Z5)*;
  - **L-5**: a lead `capture()` created with the phone as its name is renamed by a later LEAD name, on Uganda with
    `lead_contact_enabled` off too; on South Sudan it is not; a weakened copy without the Uganda gate is caught
    (NL-R15);
  - **L-2**: the reply worker sees `no_match` during an outage, then the sync finds a client with a live service →
    linked, flagged `existing_customer`, no Lead source, and no name or email PATCH;
  - **L-2, the other branches** *(review 3, NL-Y5)*: `CustomerIdentity::same` fails → not linked, flagged
    `phone_mismatch`; the services read fails → not linked, the sync returns `failed` and retries on its next pass.
    Each has a weakened copy that links anyway;
  - **an `existing_customer` lead later** *(review 3, NL-Y11)*: a later LEAD with a name and an email, then a later
    sync → no name or email write to that client, and the flag stays `existing_customer`. A weakened copy in which
    item 7's O5 branch runs is caught;
  - **L-1**: a number-only lead synced, the next turn → the conversation's content level stays `enquiry` (under O14's
    recommendation); a quotation sent while linked `ai_identified_lead`, then a cashbook payment by that client → the
    chase stops (NL-R4);
  - **a name equal to the phone** *(review 5, NL-5-1)*: a plugin-provenance client still named by its phone writes to
    the support number and to the accounts number → the CUSTOMER block's Name is unknown, the rest of `customer`
    kept; an account-level follow-up for a converted such client gets no name; South Sudan unchanged; a weakened
    copy without the Uganda gate is caught;
    *(review 6)* the same converted client on a sales line → "Name: unknown", not a blank name, and a case where
    `build()` gets an empty name (NL-6-2);
  - **"Customer" in uCRM** *(O17)*: on Uganda with `lead_contact_enabled` on, the sync creates a number-only lead's
    client, and a `capture()` lead's with no name, as `firstName` "Customer", an empty `lastName`, the contact named
    "Customer" and the phone on it; a named lead as today. With `lead_contact_enabled` off, a number-only lead created
    while it was on and synced after → still "Customer"; a weakened copy that gates the naming on the switch is
    caught (NL-9-2). With `lead_contact_enabled` set in South Sudan's settings, a nameless lead is still named by its
    phone, byte for byte today's, and a weakened copy without the Uganda gate is caught there (NL-8-6, NL-9-4). Then a `quote.add` for that client → "Dear Customer" on WhatsApp and in the e-mail's greeting
    line, with `webhook.php`'s quote path unchanged. Item 6: a later real name replaces "Customer"; a client a person
    renamed in uCRM is not overwritten; a weakened copy that patches whatever the name is caught. The plugin's lead
    quotation for a number-only lead → "To: Valued Customer"; a lead with a real name keeps it, and so does one with a
    real name and a phone of fewer than 9 digits, which `sendLeadQuote` still sends to (`lib/QuotationService.php:157`,
    `:221-231`); a weakened copy that drops the non-empty check is caught by that case (NL-7-3, NL-9-3);
  - **a create whose answer was lost** *(review 5, NL-5-3)*: the POST times out but uCRM keeps the client → the next
    pass links it with provenance, and exit (b) and O14 hold; a weakened copy that ignores
    `crm_create_attempted_at` is caught. The POST is lost, then a LEAD name is merged before the next successful pass →
    still linked with provenance; a weakened copy that compares with `splitName` of the lead at that pass is caught
    (NL-6-3);
  - **L-3**: a merge between a cron's load and its save survives, on Uganda, for both crons and the Leads page's
    rota. On South Sudan both crons and the rota keep today's whole-table `save`, so the same merge is undone as today;
    weakened copies without the Uganda gate, one for the crons and one for the rota, are each caught *(review 3,
    NL-Y5; review 4, NL-Z7)*.
- **The answer turn:** under O12 (a), the lead is captured with the email, `needs_human` is set and one alert is sent;
  under O12 (b), the neutral wording.
- **A synced lead on the accounts number** with sales-on-all on: the prompt never holds both "not identified" and an
  ACCOUNT block.
- **Leads and uCRM:**
  - a synced lead stays a prospect, while a KYC-created lead keeps the posture;
  - a linked (not created) client receiving a late email takes the O5 path;
  - a number-only lead on a salesperson's number is assigned and protected; on a central number it stays unassigned
    until the marker clears;
  - **the Leads page's rota** *(review 3, NL-Y9)*: the page opened while a number-only lead on a central number is
    open → it is on nobody's daily list; after the marker clears, the next opening assigns it;
  - **the instant drip and smart-distribute** *(review 4, NL-Z6)*: an agent marks a lead won with a number-only lead
    in the pool → it is not handed out; an admin's smart-distribute → it stays unassigned;
  - **no welcome for the plugin's own lead** *(review 3, NL-Y1)*: the sync creates a number-only lead's client, and
    uCRM's `client.add` arrives before the write-back → no customer message and no mailbox reservation. A client a
    person creates in uCRM as a lead, with no mark, still gets the welcome. *(Review 4.)* The handler runs on its own
    connection while the POST is outstanding, because an in-process test on the same PDO would see an uncommitted
    mark (NL-Z1). The same event delivered twice after the skip, on Uganda, with a uuid and `identity_enabled` on →
    no welcome and no mailbox reservation; only the reservation tells a consumed mark apart, since the event key stops
    the welcome either way (NL-Z2, NL-5-5). A KYC credit-sale client for a marked phone → today's welcome and its
    mailbox (NL-5-2). A KYC client with no application yet, its `KYCNEW` mark made to fail and a username set, for a
    marked phone → today's welcome and its mailbox; it is the race `markSignup`'s carrying on leaves, where only the
    username tells the two apart (NL-6-5). The mark's write made to throw → no POST, no client, no welcome (NL-5-4). A create that fails, then
    succeeds more than 24 hours later → no welcome; `sf_erase` removes the phone's mark (NL-Z3). An e-mail draft's
    prompt gets no website-only addition under O16 (b) (NL-Z8). Weakened copies are each caught: without the skip;
    with a skip on `isLead` alone; with the mark written inside the `withLock` callback; with the mark consumed;
    with `dedupMark` as its writer; and without the username check (NL-6-5);
  - an old lead after switch-on is not synced;
  - an explicit organization that is not listed is refused.
- **The number-only lead's fields:**
  - a number-only lead, then a LEAD with a requirement: the stored requirement is the model's, and the marker clears;
  - a number-only lead, then a LEAD with only a location: the marker stays, and no alert goes;
  - a weakened copy that seeds a placeholder requirement fails the first case.
- **The alert clock:**
  - a number-only lead on a salesperson's number gets its name hours later. Three runs of `cron_lead_alerts`, at the
    clear time, then 45 and 60 minutes later, give the agent's alert, then the warning, then the escalation;
  - a number-only lead on a central number clears, and the drip assigns it hours later; and a lead whose marker cleared
    is later reassigned by the 72-hour stale rule. In both, the runs are timed from the assignment or reassignment:
    - at it: the agent's alert;
    - 5 minutes later: nothing (no warning, no escalation);
    - 45 minutes after: the warning;
    - 60 minutes after: the escalation;
  - a weakened copy that keeps the creation-time clock is caught; one that reads `alertable_at` ahead of a later
    `assigned_at` is caught at the 5-minute run, where it escalates.
- **L switched off:** with L on, a number-only lead is created on a salesperson's number and another on a central
  number; then L goes off.
  - runs of `cron_leads` and `cron_lead_alerts` give no drip and no alert; the Leads page opened, a lead marked won
    (instant drip, with `lead_auto_assign_enabled` on) and smart-distribute run each leave the number-only lead
    unassigned and off the daily list *(review 5, NL-5-7)*;
  - a LEAD with a requirement, or a name alone, then clears the marker and writes `alertable_at`;
  - the sequence that follows is the agent's alert, nothing at +5 minutes, the warning at +45 and the escalation at +60,
    timed from the clear or from the later drip assignment;
  - a weakened copy that gates the skip on the switch is caught at the +5-minute run, by the escalation; and one per
    assigner (the rota, the instant drip, smart-distribute) that gates its skip on the switch is each caught.
- **The sync cutoff:**
  - off → on writes the stamp, and a re-save keeps it;
  - a missing stamp on Uganda gives `skipped`, and nothing goes to uCRM;
  - a lead with no `created_at_utc`, or an unreadable one, gives `skipped` (`lead creation time not recorded`);
  - the worker on UTC, the install on Africa/Kampala, and a lead created seconds after the stamp: synced, both when the
    sync runs in the same process and when it runs under the Kampala zone. A weakened copy that converts `created_at`
    from the install's zone is caught;
  - South Sudan is unchanged.
- **Which switch:** J8 under `ug_off` and `ug_off_word`, given the stamp and with `lead_contact_enabled` off, is still
  ce7ac388's byte for byte (no `crm_created_by_plugin`, no `GET custom-attributes`, no flag). A §D case with
  `lead_contact_enabled` on: provenance is written, Lead source is PATCHed when the fake serves `leadSource`, and a
  missing attribute sets the flag.

**Deliberate re-points for these parts**, each with its reason written in the test (carried from docs/76 §L, revised by
the re-map of 3 Dec):
- `tests/test_bank_store.php:289-290`: 093 becomes the last migration, as 5.18.107 re-pointed it for 092 *(T-A)*;
- `tests/test_wa_send_budget.php` HK07 (`:824-851`): the "Hi"'s send site in `cron/price_hi.php` joins the `$classes`
  map, classed as sent then recorded as `other`. Its variable keeps the name `$evo`, so the inventory sees it *(T-B)*;
- `tests/test_brain_context.php:92` and `:94`: the `turn` contract's second leaf (N-1);
- `tests/test_quote_summary.php`'s M control (`:511-524`) *(review 8, NL-8-1)*. It plants one character into the raw
  `webhook.php`, reads it through `r105_revert_file` against `994d660` only (`:520`), and asserts exactly one unmarked
  hunk (`:523`). Item 11's skip adds a 5.18.108 hunk to `webhook.php`, so the count becomes two; the skip also sits
  within 31 lines of the 5.18.105 marker at `:954`, so `r105_planted_outside` (`:518`) refuses the copy. The control
  is re-pointed to plant into the r108-less `webhook.php`, or to put the planted copy written into `$ctlM` through
  5.18.108's revert against `771a3c1` before `r105_planted_outside` (`:518`), so that both `:518` and `:520` read the
  reverted copy *(review 9, NL-9-5)*, with an `R108_DECLARED` entry. Item 12 no longer touches
  `webhook.php`'s quote path (O17);
- `tests/test_plan_fence.php` (`:116-162`) *(review 5, R5-H1)*: its sweep fails any `cron/`, `workers/` or `lib/` file
  that calls `sendText(` without an entry in its ledger. `cron/price_hi.php` gains `'price_hi.php' => 'fixed'`, with
  its reason in the test: the text is the operator's `price_hi_text`, which `set_config` validates, and it carries no
  model output, so the plan fence does not apply, as for `VoiceAck.php` and `Handover.php`.
  **The entry stands outside the array**, as `$ledger['price_hi.php'] = 'fixed';` after the closing `];` and its
  comment (`:147-150`), before `$found = [];` *(review 6, R6-1)*. QN10 (`tests/quote_followup/mutants_N.php:42-60`)
  deletes `:131-146` and is judged through `r105_less`, which sits on `r107_less` and so on `r108_less`. An entry
  inside the array would either fall in the 30 lines above that deletion or merge with it into one hunk; either way
  `r108_less` would put the deleted lines back, and QN10 would no longer be caught;
- `tests/test_master_104.php`, for the new job *(review 5, R5-H2)*: D01 (the OFF (switch) list and the count line)
  and, if the job has no `flag`, section B's dark-dispatch comparison. `tests/test_cron_keepalive_order.php` and
  `tests/wa_offers/I_job.php` I03 are **unchanged**, since the job stands before `notify_retry` (§C.3);
- `tests/test_staff_whatsapp.php:231`: the weakened copy "the scan following up a conversation filed staff" is
  anchored on `cron/followup_scan.php:149`, which Part S changes to pass the schedule. It is re-anchored on the new
  call with the same weakening: `false` in place of `$colleagues !== null`, the schedule argument kept, so the copy
  weakens the colleague exclusion and still runs *(review 2, RS-1; review 5, R5-S1)*. Dropping the argument instead
  would move the schedule array into the `bool` slot, and under `strict_types` the scan would die with a TypeError: a
  crash, not a caught weakening. The schedule parameter of `isFollowable`, `dueAt`, `nextDueAfterSend`, `recordSend`
  and `open()` is **optional, with today's schedule as its default** *(review 4, R4-S4)*, and **last**: `open()`'s
  third (after `$ctx`), `isFollowable`'s fifth (after `$colleaguesExcluded`), `recordSend`'s seventh (after `$chase`)
  *(review 5, R5-S2)*. So the existing callers keep their meaning unchanged:
  - `test_followup_policy.php`;
  - `test_followup_lifecycle.php`: `isFollowable` (`:75`, `:213`), `dueAt` and `open()` (`:76-243`), `recordSend` with
    five arguments (`:107`, `:114`);
  - `test_followup_cadence.php`: `nextDueAfterSend` with three, nine calls;
  - `open()` with one argument: `tests/test_staff_whatsapp.php:168`, `:185`; `test_pilot_safety.php:226`, `:232`;
    `test_sales_numbers.php:752`, `:760`; `test_sales_pilot.php:219`; `test_multi_number_routing.php:399`; and the
    `tests/quote_followup` sections; with two, `tests/quote_followup/U_unjam.php:61`;
  - `isFollowable` with four: `tests/test_staff_whatsapp.php:199`; with three: `:201` *(review 6, R6-3)*;
- `tests/quote_followup/mutants_KR.php` KRM6 (`:27-32`): its second edit anchors on guardReply's final
  `return $this->quotedTurn(…)` (W:1004), which Part H's priced flag rewrites (§C.1). It is re-anchored on the new final
  lines with the same weakening: Part K moved before the code-appended blocks, the final call removed, the flag kept
  *(review 3, R3-H1)*. **Its second edit spans the new `$ai = $this->quotedTurn(…);` line and the flag line after it.**
  Edit 1 inserts that same line before the fence, and the copy applies edits in order, each anchor exactly once
  (`tests/quote_followup/_lib.php:244-252`), so the line alone would be found twice *(review 4, R4-H3)*;
- `test_ucrm_lead_sync.php`: **no re-point** *(review 3, NL-Y3)*. It runs as South Sudan (no tenant key, `:74`), so
  neither §3's single GPS PATCH nor §5 (`known_phone`) changes: Lead source (item 5) needs provenance, which needs
  `lead_contact_enabled`, and item 3b is Uganda-only under it. Items 3b and 5 get new Uganda cases with
  `lead_contact_enabled` on instead *(review 2, NL-X4)*;
- **the sync cutoff's re-points.** Each existing case that switches the sync on with no stamp **on a Uganda tenant**
  (`TenantProfile::current`) is given a stamp, with the reason written in the test:
  - `test_quote_company.php` §D, its Uganda cases (`qc_book('uganda')`), so that the `quote_org_missing` cases still
    reach their own reason. Its seeded lead (`:1239`) also gets a `created_at_utc` later than the stamp;
  - `tests/fixtures/quote_company_journey.php` J8, scenarios `ug_off` and `ug_off_word`. The stamp, and a
    `created_at_utc` on the seeded lead (`:598`), are given on both trees that §S compares byte for byte (ce7ac388's
    ignores both), so their `leads` tables stay equal and, with `lead_contact_enabled` off (§H), the comparison still
    holds;
  - `test_multi_number_routing.php` check 20 (two clients created, both leads linked). Its leads are created by the real
    worker, which writes `created_at_utc`, so only a stamp from before that run is needed, whatever zone
    `mn_open_zone` picks.

  The cases that run as South Sudan need no stamp: `test_ucrm_lead_sync.php` (no tenant key),
  `test_event_processor_protected.php`, `test_lead_path_batch0.php` and `test_lead_switches.php`. Of these, only
  `test_event_processor_protected.php` changes, and that change is 5.18.107's, for Part X (docs/76 §L).
- `tools/cron_status.php` (a tool, not a test) shows the new job; `test_master_104`'s change is the R5-H2 entry above,
  and its order checks are unchanged *(review 6, R6-2)*;
- the cadence tests: **no re-point**; they keep their meaning (R5-S2), and Part S adds new Uganda cadence cases (§L S)
  *(review 6, R6-2)*;
- **the 5.18.108 release layer** *(review 4, R4-HS1)*. 5.18.107's boundary tests judge the working tree directly:
  - `tests/fixtures/r107_revert.php:186-193` holds `R107_HELD` byte for byte, among them `lib/FollowUpPolicy.php`,
    `lib/FollowUpService.php`, `lib/AlertService.php`, `cron/master.php`, `cron/followup_run.php` and `migrations/`;
  - FX XB01–XB05 (`tests/quote_followup/FX_defects.php:413-533`) compare the tree with the declared set;
  - `QF_HELD` (`tests/quote_followup/declared.php:165-190`) holds `run_worker.php`, `tools/set_config.php`,
    `lib/FollowUpPolicy.php` and `cron/followup_run.php`;
  - I3 (`tests/test_quote_company.php:1812-1816`) and H06 (`tests/voice_ack/H_static.php:120-124`) judge through
    `r107_less` / `r107_file`.

  Every part of 5.18.108 changes some of these, Parts E, V and U included. So, as docs/76 §I rule 6 and its §L
  "Also" line did for 5.18.107:
  - `tests/fixtures/r108_revert.php` with `R108_DECLARED`, `R108_HELD` and `R108_SETTINGS`, and a
    `5.18.108 (root docs/77 §…)` marker on every new hunk in any file an older boundary judges;
  - `r107_less()` built on `r108_less()` of the judged root, so 5.18.107's boundary keeps judging its own tree;
  - FX XB01–XB05, and every other check that judges the root directly, re-pointed to the r108-less root;
  - 5.18.108's own boundary section, the version pins, `manifest.json` and `SAFETY.md`;
  - **an `r108_outside` check** *(review 5, R5-HS1)*, as `r107_outside` is (`tests/quote_followup/_lib.php:271-276`):
    every weakened copy a layered boundary judges (XBM1–7, UB1–7, QN8) plants its line outside every 5.18.108
    marker's 30-line window. **Copies that delete lines** (QN10 and its like) are covered too: no 5.18.108 hunk merges
    with the deleted span or carries a marker in the 30 lines above it *(review 6, R6-1)*. UB6 already sits at the 31-line minimum below 5.18.107's marker in
    `cron/followup_send.php` (marker `:177`, plant `:208`), a file Part S changes: a 5.18.108 marker anywhere in
    `:178-207` would make `r108_less` put UB6's planted line back silently, and U24 would stop catching it. So
    §F.3's hunk in `cron/followup_send.php` is placed at or below the window check (`:227`).

  **Part H's final-return rewrite (W:1004) sits 3 lines below 5.18.107's marker (W:1001)**, inside the 30 lines by
  which `r107_hunks` attributes a hunk to 5.18.107 (`tests/fixtures/r107_revert.php:245-265`). Its own 5.18.108
  marker therefore stands in its added lines.

---

## M. Build order (these parts)

The steps for H, N/L and S from docs/76 §M as it stood on 21 Nov, renumbered M1–M3 here (M0 is Part E's, §Y.13); 5.18.107's own steps are
docs/76 §M steps 1–5.

- **Throughout, every part (E, V and U included):** the 5.18.108 release layer (§L, R4-HS1), built with the first
  part and extended by each one after it.
- **M0 — E:** §Y.13 — no migration; it needs N-E1 (§Y.9) read first.
- **M0b — V and U:** §Z — no migration; after M0, because both use `ExistingCustomer::LIVE_STATUSES` and Part U uses
  `DishNetTools::liveServices`.
- **M1 — H:** migration 093, the record, the sleepers and the job, the gates, the send.
- **M2 — N and L:** the column (093), the count, the predicates, the question, the number-only lead, the provenance, the
   uCRM paths, the sync cutoff. Also: the `turn` contract's second leaf (N-1); exit (b) on the standing, after M0b
   (M-1); the two lead crons' writes and the Leads page's rota save moved into `withLock` (L-3, NL-Y9); no welcome for the
   plugin's own lead clients, its mark written outside `withLock` (§H item 11, NL-Y1, NL-Z1–NL-Z3); the v11 settings-text script and its separate
   restore (N-2).
- **M3 — S:** the schedule function and its readers. Last, because it waits on decision O3.

---

## N. Production values to read before the build (these parts)

**Part E's values are in §Y.9 (N-E1–N-E4). N-E1 blocks M0: `LIVE_STATUSES` is pinned from it.**

**How they are read (5 Dec):** the same read-only command as Part E's, `scripts/part-e-readings.sh`, sections N-HL1–N-HL13.
Counts, codes, dates and setting values only; a phone, URL or secret key as set or absent; the custom text as its length
and sha256; every uCRM request a GET on five named paths; crontab lines as schedule fields only. Where a reading can only
approximate what this list asks (the "priced" replies, the quiet spells), the output says which way it errs.

From docs/76 §N, the values only these parts need; read again when 5.18.108 is designed:

- **Leads:** `ai_lead_capture`, `ai_qualification`, `ucrm_lead_organization_id`, `lead_alert_enabled`,
  `lead_auto_assign_enabled`, `lead_drip_size`, `lead_assignee_ids`, and the number of active sales agents.
- **Follow-ups:** `followup_daily_cap`, `followup_run_limit`, `followup_auto_send`, `followup_enabled`; and for the
  "Hi", `wa_send_daily_cap`, `wa_send_hourly_cap`. **Read on 3 Dec** (§Y.9): `wa_send_ledger` on,
  `wa_human_cooldown_minutes` 5, `wa_send_gap_min_s` absent (60 s).
- **Added by the re-map (3 Dec):** `quote_chase_enabled`, `offers_test_enabled`, `offers_live_enabled` (whether
  enquiries claim, H-10); `wa_followups_on_owned_numbers` (HS-12); `connection_quote_enabled`, `ai_hardware_expert`,
  `wa_flyer_cooldown_hours` (whether §C.1's Quotation and Flyer clauses fire, H-15).
- **The server:** whether a per-minute crontab runs master.
- **uCRM:** the organizations; the client attribute with key `leadSource` (its id, expected 8).
- **Volumes:** conversations per day reaching 4 inbound messages; replies per day that §C.1 would call priced, by line
  role (with `ai_sales_on_all_numbers`, H-02).
- **For O3's daily limit** *(review 6, R6-4)*: per line, per Kampala day over 30 days, the conversations whose customer
  went quiet for at least 3 hours (the follow-ups the scan would open), and the enquiry follow-ups opened and sent
  today. The cap counts per channel per day (`cron/followup_run.php`, `sentTodayOn`), so §K H3's value is read off
  this. Counts only.
- **Added for N and L by the re-map (3 Dec, counts and settings only):** the saved settings text's sha256 (it must be
  v10, `fb5bf654…bc2f`, before v11 runs); `shopbot_ai_url`; `lead_call_deadline_minutes` and `lead_supervisor_phone`
  (the alert-clock cases assume 60); and how many open leads have a name equal to their phone (L-5). **Added by review
  9:** whether `ai_crm_lead_sync` is on, or was ever on (`ai_crm_actions.json`'s `crm_sync_created` rows), and how
  many uCRM clients the plugin's sync created whose name equals their phone (§H item 12, NL-9-6).
- **Added by review 3 (3 Dec, counts and settings only):** conversations whose `status` is not `active`, by line role
  (gate 6c, R3-H2); whether uCRM posts `client.add` to the plugin, and how many welcomes the handler sent, from the
  plugin's webhook log over 30 days; and `identity_enabled` (§H item 11, NL-Y1; NL-Z4 decides whether the reservation
  on conversion is needed). **Added by review 4:** whether `wa_bot_enabled` or `wa_auto_reply_enabled` is set, and
  whether `cron_wa_bot.php` is in the server's crontab (gate 6c's second writer, R4-H2).
- **Shared with docs/76 §N, read again with this list:** `bot_instructions_mode` and whether `bot_custom_instructions`
  is empty (Part N's gate 1, §G.2, and step H2), and `ai_sales_on_all_numbers` (gate 1's "the number sells").

---

## O. Decisions for the owner (these parts; answered 3 Dec)

Carried from docs/76 §O.

**Answered 3 Dec** (asked in the conversation, with every recommendation shown; the owner took them all):
- **O1** — at most once per conversation, **ever**;
- **O1b** — **no**: the "Hi" is sent even when another automated message went that day;
- **O1c** — **(a)**: the "Hi" counts towards the ledger's daily limit per number (`wa_send_daily_cap`);
- **O2** — **the reminders' hours**, Monday to Saturday 08:00–20:00; outside them it is skipped;
- **O3** — **replace**, after **3 hours**; the new daily limit per number is set from the volume reading in §N ("For
  O3's daily limit"), so
  that number is still to be filled in from the reading;
- **O4** — **(b)**;
- **O5** — only when that client has **no email at all**; otherwise the lead is flagged for staff;
- **O6** — **the quoting organization**, the 5.18.99 rule;
- **O8** — **only leads created after the switch-on**;
- **O9** — **4**;
- **O12** — **(a)**;
- **O14** — **yes**: link it as `ai_identified_lead`;
- **O16** — **(b)**: the website keeps asking;
- **O17** — **"Customer"** *(asked on its own, 3 Dec, after review 8)*: a number-only lead's uCRM client is called
  "Customer" until a real name arrives, with the number on its contact (§H item 12).

The table keeps each question and its recommendation as they were asked.

**Added on 26 Nov (docs/76 §O, O15): plans that are not internet plans.** The live catalogue (docs/76 §N.1) has two
active service plans that are not internet plans: "ICT Consultancy Services" and "Monthly AI ShopBot Hosting & API Usage
Charges". `DishNetTools::getProducts()` keeps every active plan, so the assistant may offer them as connection plans.
The owner chose to **hide them from the assistant**, keeping them active in uCRM for billing. To be designed in this
release: which plans the assistant offers (for example only those `PublicPriceFeed` or `catalogue.json` names as
internet plans), Uganda only, with the website chat and the quotation builder reading the same list.

| | Question | Recommended |
|---|---|---|
| **O1** | "Hi" at most once per conversation. As recorded this means **ever**, since a conversation is one row per number and channel. Or **once a day**? | the recorded choice, **ever**, unless a returning customer should get another "Hi" on another day |
| **O1b** | Should the "Hi" be skipped when another automated message (reminder, quote chase step, offer, enquiry follow-up) already went to the customer that day? Whatever you choose, a "Hi" never stops a later reminder, chase step or offer that day. | **no**: the "Hi" follows a live chat within minutes, and it stays bound by spacing |
| **O1c** | Should the "Hi" have a daily limit per WhatsApp number? Without one, it is bounded only by the hours (O2), spacing (about one a minute, so about 60 an hour per number) and O1. The hourly cap holds a "Hi" only when other automatic messages have already filled the hour: every proactive message, claimed or only recorded (quote chase steps, offers, follow-ups, payment reminders, win-back, briefs, the staff list); "Hi"s never count towards it. The options: (a) the sending ledger's daily limit per number (`wa_send_daily_cap`, default 60 a day), shared with all of those, the "Hi"s counting towards it; (b) a separate daily limit for the "Hi" alone; (c) no daily limit. Today's enquiry reminders do not use (a): their limit is 3 per number per day (`followup_daily_cap`), which would allow only about three "Hi"s a day. | **(a)**: the ledger already spaces the "Hi"; its daily limit adds the only count that includes the "Hi"s |
| **O2** | "Hi" hours | **the reminders' hours**, Monday to Saturday 08:00–20:00 (as recorded). Outside them it is skipped, not kept for the morning. |
| **O3** | Same-day reminder: **replace** the 24-hour reminder (same day + 3 days, two reminders) or **add** one (same day + next day + 3 days, three)? After how many hours? The new daily limit per number (today 3)? | replace; after 3 hours; a daily limit set from the volume in §N |
| **O4** | A number-only lead: (a) assigned like any lead, with the agent's alert, the warning and the supervisor escalation; (b) in Sales → Leads with no alerts until a name or a requirement arrives (assigned at once only on a salesperson's own number, as today); (c) only in uCRM | **(b)** |
| **O5** | A late email for a client already in uCRM, matched by phone | only if that client has no email at all; otherwise flag it for staff |
| **O6** | Which uCRM organization do leads go to? Today, with no setting, they go to the quoting organization (company 1, the 5.18.99 rule). Keep that, or name another? | keep the quoting organization unless you say otherwise |
| **O8** | Leads captured before the uCRM sync is switched on: send them? | no: only leads created after the switch-on (enforced by a recorded time) |
| **O9** | Ask for name and email after how many customer messages? With burst merge on (production), several messages can arrive in one burst and get one reply, so the question can come on the first reply | 4 |
| **O12** | The name-and-email question. (a) "So we can send you a written quotation, may I have your full name and email address?": when the customer answers, the assistant hands the chat to the salesperson to send a quotation (alert, chat marked as needing a reply, no automatic follow-ups after it). (b) "So our team can follow up with you, …": the hand-over is less likely, but can still happen. With Part Q on, the customer may already hold the code-built quotation in chat (§G.3.5) | **(a)**: it is what you asked the question for ("so we can send them quotation") |
| **O14** | *(re-map, 3 Dec, L-1)* A lead the plugin synced to uCRM (still a lead there): keep sending its enquiry follow-ups automatically, Part S's same-day reminder included? Today's linking would mark it as an account and stop them | **Yes**: link it as `ai_identified_lead`, outside the trusted methods, so it stays at the enquiry level. It has no account data. The quote chase still recognises the client, so a payment stops the chase as today |
| **O16** | *(review 3, NL-Y8)* The website chat uses the same assistant text as WhatsApp. Taking the "ask for name and email" paragraph out for WhatsApp (where Part N then asks once, in code) also stops the website chat asking visitors for them, and nothing asks there instead. (a) Accept that. (b) Keep the website asking: the paragraph moves, word for word, into a website-only addition. E-mail reply drafts lose the paragraph under both choices (NL-Z8) | **(b)**: the website keeps asking as it does today |
| **O17** | *(review 8, 3 Dec)* What a lead who gave only their number is called in uCRM until a real name arrives: "Customer", or their phone number. Many messages, and uCRM's own quotation document, greet by the uCRM name | **"Customer"**: every one of them then says "Dear Customer", with no change to those senders |

---

## P. Known limits (these parts)

Carried from docs/76 §P.

- **The timer.** The "Hi" arrives 4 minutes, plus at most 15 seconds, after the reply while its sleeper survives.
  Otherwise it arrives at master's next cycle, about 5 minutes later, or never if that is past the lateness limit.
- **An uncertain "Hi"** has no message id, so its echo cannot be claimed. If it was delivered:
  - it is stored as "Team";
  - it pauses the AI for the cooldown;
  - through F-3, it keeps the ladder off that conversation.

  The pass counts these in its log line (docs/73 §H.4.21).
- **An existing customer answered by the assistant** (H-04, H-04a) can get a "Hi": during a uCRM outage, when Part E's
  claim cannot be written, on a `human_active` chat (never marked), or where only another conversation of the phone
  carries Part E's mark.
- **A chat ever closed in the Inbox** never gets a "Hi" (gate 6c is untimed and nothing reopens a chat), although the
  assistant still answers and prices there *(review 3, R3-H2)*. An enquiry follow-up already open on it goes on, as
  today; none is opened after the close (R4-H1).
- **The ledger race** (H-15): the "Hi" is recorded only after its send, and a record row cannot be in flight, so another
  claimer on the same handset can claim while a slow "Hi" send is in progress.
- **A reaction is not an answer** *(review 6, R6-5)*. A WhatsApp reaction to the priced reply (a thumbs-up on the
  price list) stores no row (`lib/ConversationService.php:1163-1199`), writes no seen mark (`lib/WaSeenMarks.php:25-37`,
  `evo_webhook.php:299-302`) and queues nothing (`:486-491`), so no gate sees it and the "Hi" still goes 4 minutes
  later. This matches the owner's rule, "if the customer does not answer".
- **The text-only classifier.** What the flyer image shows is never read. A reply that only refers back to an earlier
  flyer, with no amount, is not priced.
- **A same-day reminder for a message after 17:00** goes out the next morning.
- **Parts N and L** *(re-map, 3 Dec)*:
  - `UcrmLeadSync::findByPhone` still matches on the last 9 digits; `CustomerIdentity::same` now guards the link and
    the email write (L-2), but a missed existing customer is only flagged, not routed to Part E;
  - under burst merge the question can come on the first reply (N-10);
  - until M2 lands, the two lead crons and the Leads page's rota can undo a merge (L-3). After it, other request-time
    writers that load and save the whole leads table still can, between their load and their save: the lead actions
    in `includes/post/post_leads.php` (among them `:268`→`:284`, `:291`→`:324`, `:541`→`:678`),
    `lib/QuotationService.php:237-249`, `includes/api/api_leads.php` and `api/index.php`; also the leave-cover
    reassignment (`includes/post/post_sync.php:1420`→`:1439`), the CSV lead import (`includes/post/post_admin.php:468`→
    `:537`) and the WhatsApp lead recovery (`lib/LeadRecoveryService.php:462`→`:532`). Such a save can also undo the
    sync's create write-back, `crm_created_by_plugin` included. Each window is one request long; M2 does not move
    them *(review 4, NL-Z7; review 5, NL-5-6)*;
  - a number-only lead appears in uCRM as "Customer" until a real name arrives, whatever `lead_contact_enabled` says;
    staff find it by its phone contact or from the plugin's Leads page (§H item 12, O17, NL-9-2);
  - with `identity_enabled` on, a plugin-created lead that later becomes a customer gets no DishNet mailbox
    automatically, unless the reservation on conversion is built (§H item 11, NL-Z4);
  - South Sudan's `client.add` handler still welcomes every client its sync creates, leads included, while its sync
    is on (§H item 11, NL-Y1);
  - under O16 (a), the website chat no longer asks for a name or an email once v11 is saved (NL-Y8); under either
    choice, e-mail reply drafts no longer carry that paragraph (NL-Z8);
  - turning `lead_ask_enabled` off alone leaves v11 saved, so nobody is asked for a name or email until the
    v10-restore runs (NL-R7).
- **The same-day reminder reaches only chats no colleague has ever answered**, and none on the salesperson lines while
  `wa_followups_on_owned_numbers` is off (§F.2).
- **An existing customer's quiet spell after Part E's fixed reply** gets an approval-only draft about 3 hours later,
  counted against `followup_run_limit` (§F.2).
