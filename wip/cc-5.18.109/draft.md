## 20–30 Dec — 5.18.109: on Uganda, the Regulatory Fee is one plain line on top of the kit price (its own priced line at Part QF's switch-on) and Support Charges is no longer quoted, the quotation line and the code defaults saying "inclusive of all taxes" and naming no tax office (Part FW, live at the copy, no switch); uCRM service plans named by id leave the assistant's prices (O15, `ai_plan_exclude_ids`, absent until the owner sets it); an existing customer gets one fixed reply, then staff (Part E); win-back finds the services uCRM marks ended (Part V); a customer's standing in the prompt from uCRM's own lead flag and services (Part U); and, on both tenants, uCRM's balance read the right way round in all eight readers — a negative balance is owed — and a balance that could not be read never "clear" (F-AC1, F-AC11, no switch). Parts E, V and U are each off, migration 093 is added and read by nothing, and South Sudan's code changes only by F-AC1, which South Sudan takes only after N-AC18 has read its sign there. `release/5.18.109` = `3dceff8`, one commit on 5.18.108 (`3767406`), re-cut twice: cut 1 `d8aa5ce` (20 Dec), cut 2 `d351a5b` (28 Dec, the re-cut for F-AC1 on the owner's answer to AC-O15, *"Inside 5.18.109"*), cut 3 `3dceff8` (28 Dec, the owner's answer of 28 Dec that a balance that could not be read alerts the accounts team only, with no field-engineer job). `scripts/deploy-5.18.109.sh` (`cb21d6c`; 18,535 lines, sha256 `2f1c7e04dd30d5ee…`, derived twice on cut 3, byte for byte the same) is pinned to it. The release suite on cut 3: pass E3, 318 files, 25,017 passed, 13 failed, 5.18.108's known 13 line for line; pass E4 the same, every file's record equal to E3's. The rehearsal's record (29–30 Dec): 5,362 passed, 3 failed, all 3 the chain's, 0 in 5.18.108's and 5.18.109's own sections. `release/5.18.109` is local and not pushed. Still to come, each on the owner's word: the push, the `--check`, the deploy, the `--after-only` and the quarantine's `--check`.

**Request.** Five requests of the owner, paraphrased with no customer data (the release's `SAFETY.md`, *Why*):

- **26 Nov (O15):** two active uCRM service plans are not internet plans. The assistant must not offer them; they stay
  active in uCRM for billing. No part carried it until now (root `docs/81` §R.2).
- **28 Nov (Part E):** stop the assistant's automatic replies to people who are already DishNet customers, as uCRM shows
  them (root `docs/81` §Y). The owner's decisions E1–E4, the same day:
  - one fixed short reply, then staff take over;
  - a uCRM client with a service that is active or suspended counts; a client whose services have all ended gets the
    assistant as before;
  - enquiry follow-ups, offers and win-back go on; invoices, receipts and payment reminders go as today;
  - if uCRM cannot be reached, the assistant replies as normal.
- **3 Dec (Parts V and U):** *"Fix both"*, of the production findings F-C (win-back asks uCRM for the wrong "ended"
  status) and F-D (paying clients labelled "Prospect") (§Z). Decisions V1, V2, U1 and U2 on 3 Dec, and V3 on 5 Dec
  (§Z.3).
- **18–19 Dec (Part FW):** quote the Regulatory Fee as one plain line on top of the kit price, stop quoting Support
  Charges, and say "inclusive of all taxes" without naming a tax office (root `docs/80`). Decisions FW-D1–FW-D4 on
  18 Dec; FW-O1–FW-O8, the exact words among them (FW-O7), on 19 Dec (§FW.4).
- **28 Dec (F-AC1):** the owner's answer to AC-O15, *"Inside 5.18.109"*, with F-AC1's three new texts approved as
  drafted (root `docs/82` §AC.16). The live plugin read uCRM's `accountBalance` backwards in eight places (on this uCRM
  a negative balance is what the customer owes), and showed a balance it could not read as "clear" (F-AC11). The review
  of cut 2 then found that the hand-over for an unread balance also filed a uCRM job for the field engineer and
  WhatsApped him (FAC1-CODE-01). The owner's answer the same day: *"Fix it in 5.18.109"*, the accounts alert only.

The scope is the owner's A-19 (19 Dec, O-8: *"Ship FW first (Recommended)"*): Part FW and O15, with Parts E, V and U
each built and off. Migration 093, built for Parts H and N, ships with its table and column unused. Parts H, S, N, L and
XT were never built, and move to a later release (root `docs/80` §FW.9.1, root `docs/81` §R.5). The owner's answers of
20 Dec set the order of the steps after the deploy: O-4 *"Fees first, then rest"*, O-5 *"Start after a check"* (§R.0,
§R.6 RD22).

The designs are root `docs/80` (Part FW, as built in §FW.9), root `docs/81` (§R the release layer and O15, §Y Part E,
§Z Parts V and U) and root `docs/82` §AC.16 (F-AC1, F-AC11). Where they and an earlier spec differ, they are right. The
build record is `wip/build-5.18.109/MILESTONES.md`. The release is root `docs/81` §R.5, and the deploy script §R.6.

### Release notes (Uganda only but for F-AC1; root `docs/80`, root `docs/81` §R, §Y, §Z, root `docs/82` §AC.16, the release's `SAFETY.md`)

Every runtime change but F-AC1 sits behind `StaffJobsGate::applies`, `TenantProfile`'s Uganda test or a Uganda switch,
so South Sudan runs exactly as before but for F-AC1's eight balance readers (`SAFETY.md`, *What*). Migration 093 is
applied there too, and stays empty.

- **Part FW** (no switch: in force on Uganda from the copy, FW-O1).
  - The quotation line, `QuoteTaxLine::TEXT`, reads "All prices are inclusive of all taxes." (`lib/QuoteTaxLine.php`).
    It prints under the Total of the WhatsApp summary the plugin sends for a quote made in uCRM (`quote.add`) and of
    the app and KYC quotes; after the options' Totals in the full layout once Part QF's switch is on; and in term 1 of
    the plugin's quote PDF when that quote carries no tax (§FW.2, §FW.3.1).
  - The code defaults `KitTaxNote::DEFAULT_NOTE` and `ConnectionQuote::DEFAULT_TAX_LINE` read "Kit prices are
    inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit price."
    (`lib/KitTaxNote.php`, `lib/ConnectionQuote.php`). `KitTaxNote::FEE_NOTE` is retired into it. No code default names
    a tax office.
  - The Regulatory Fee's own priced line, counted in One-time and the Total, comes with Part QF's full layout, whose
    switch-on is still to come. Until then the live block's totals leave the fee out, and the sentence says it is paid
    on top (§FW.3.4, §FW.6).
  - The three tax settings already saved are read as before. They hold O-9's sentence with the fee's amount, written on
    the server on 19 Dec. The owner's `scripts/fw-wording.sh` writes Part FW's sentence, with the amount read from uCRM,
    after the deploy (O-10).
  - Support Charges is withheld in the data:
    - `assets/shop/catalogue.json`: the product's kind is `withheld`, and both kits carry the Regulatory Fee alone;
    - `FeeProducts::withhold` runs first in `split()`, before its `quote_fees_enabled` test, so the assistant, the
      website chat and the guard's sums never see it. The public price feed, the tools API's products answer and the
      hardware import (`tools/import-from-ucrm.php`) leave it out too;
    - `tools/price_check.php` and `production-preflight.php` still list it, marked "(withheld from the assistant)".
  - The kit note's duplicate guard reads the quotation block's effective tax line, and a flag the worker passes when it
    placed Part QF's full block (`KitTaxNote::apply`, `workers/AiReplyWorker.php`).
  - The follow-up scan strips the plugin's own fixed tax sentences, current and earlier, from outbound rows before it
    looks for an escalation word (`FollowUpPolicy::threadText`'s `$uganda`). A customer's own words are scanned as
    before.
    - Measured on 19 Dec (N-FW5): with the strip, 308 of the 318 closes the scan escalated in 30 days would not have
      escalated.
    - So about 300 enquiry follow-ups a month become due again from the copy. Rows already closed stay closed.
  - The prompt's two declared replacements, on Uganda (`tests/fixtures/fw_prompt.php`): "a regulatory or UCC charge"
    becomes "the Regulatory Fee", and the TAX rule defers to a stated fact that the prices are inclusive of all taxes.
  - The Knowledge Base seed (`tools/knowledge_seed.json`) gains FEE_REGULATORY and rewords three rows. The owner writes
    FEE_REGULATORY, TBC_REGULATORY and RULE_NEVER_CALCULATE_TAX after the deploy (Knowledge Base part 1);
    TOTAL_TO_GET_CONNECTED waits for Part QF's switch-on (part 2).
  - Also: `set_config`'s helps; the uCRM template's clause 2 (`ucrm_pdf_templates/quotation_uganda/template.html.twig`),
    which the owner pastes into uCRM, and `tools/pdf_template_doctor.php`'s clause check; the quotation rule on the
    staff training card (`tabs/help/training.php`).
  - **South Sudan:** unchanged by Part FW. The kit note runs only where the hardware module is on; the withhold, the
    strip, the training card's rule and the prompt's two replacements are Uganda's, and Part FW changes no byte of
    South Sudan's prompt (F-AC1's ACCOUNT block, below, does).
- **O15** (`ai_plan_exclude_ids`, absent: nothing changes).
  - It holds uCRM service-plan ids, comma-separated positive whole numbers. A listed plan leaves:
    - the assistant's plan list (`FeeProducts::excludePlans`, after the archived-plan rule in `split()`, so its four
      callers and the quotation builder lose it together);
    - the public price feed (`lib/PublicPriceFeed.php`);
    - the tools API's products answer (`ai_tools.php`).
  - `set_config` refuses any other value, and saves nothing.
  - It is not applied in the two unsplit staff reports (`SAFETY.md`, *Known limits*).
  - The owner's step after the deploy sets the two ids the readings of 20 Dec listed, `10,12` (RD22, RD38).
  - **South Sudan:** unchanged. Off Uganda the data is returned as it came.
- **Part E** (`existing_customer_enabled`, off). Its settings:
  - `existing_customer_scope`: `sales` or `all`; blank is `all`;
  - `existing_customer_reply_text`: at most 300 characters, no escalation word; blank is the built-in text;
  - `existing_customer_reply_hours`: 1–168, default 12;
  - `existing_customer_alert_cooldown_hours`: 1–168, default 3.

  What it does, and where:
  - A WhatsApp turn from a number uCRM holds for exactly one client with a service at status 1 (active) or 3
    (suspended) gets one fixed reply, then staff (`lib/ExistingCustomer.php`). The built-in reply is "Thank you for
    contacting DishNet. Our customer care team will get back to you shortly."
  - Staff are told through one alert (`AlertService::existingCustomer`), routed as the line's hand-over, and the Inbox
    mark. The alert names a live quotation's reference, never an amount.
  - The claim is made before the send, so a doubtful send is never repeated. Inside `existing_customer_reply_hours`
    nothing automatic follows.
  - uCRM unreadable: the assistant replies as before (E4). Follow-ups, offers, win-back, invoices and reminders are
    unchanged (E3).
  - `set_config` refuses a scope other than `sales` or `all`, hours outside 1–168, and a reply over 300 characters or
    holding an escalation word. `tools/sales_followup.php show` reports the switch.
  - **South Sudan:** off whatever the switch reads (`StaffJobsGate`).
- **Part V** (`winback_ended_enabled`, off).
  - On, win-back asks uCRM for status 2, uCRM's "Ended", in pages of 500 (at most 40), and keeps only rows whose own
    status is 2 (`lib/WinBack.php`):
    - the client's other services are read strictly, and a failed read skips the client, unclaimed;
    - a client with another service at any status but 2 or 5 is still a customer, and is skipped;
    - an archived client is skipped, unclaimed;
    - one message goes per client, naming the latest service, and one log line of counts, with no phone and no name.
  - Off, win-back makes no uCRM request and sends nothing. 5.18.108's asked uCRM each day for status 3, then 5 when that
    list was empty, and never for 2; the 5 Dec reading found it had never sent. So from the copy the old win-back stops
    until Part V is on.
  - **South Sudan:** unchanged. `lib/WinBack.php` runs only from `cron/customer_reminders.php`, which runs only on
    Uganda (`NotifyGate::REMINDERS`). South Sudan's own win-back, in `cron_maintenance.php`, is not touched.
- **Part U** (`customer_standing_enabled`, off).
  - On, the prompt carries an identified customer's standing, one of six: `existing`, `former`, `lead`, `registered`,
    `other` or `unknown`. Each is read from the customer's uCRM services and uCRM's own lead flag, never from
    `clientType` (`lib/CustomerStanding.php`; `customer.standing` in `lib/BrainContext.php`).
    - One DATA line replaces the Status and Service lines, so a paying client is never called a prospect.
    - On the sales lines, a former customer gets the former posture, in the owner's words (U1).
    - On the support number, status codes 1, 2 and 3 read "active", "ended" and "suspended".
  - Off, Part U adds nothing to the prompt: the standing, its DATA line and the support number's status words appear
    only with a standing present.
  - **South Sudan:** off whatever the switch reads (`StaffJobsGate`).
- **Migration 093** (`migrations/093_price_hi_lead_ask.sql`; no switch).
  - It adds the table `wa_price_hi`, with three indexes and a trigger, and the column `wa_conversations.lead_ask_at`.
    It is additive, with no UPDATE, DELETE or backfill. Its self-check row in `_schema_checks` expects 6.
  - It was built for Parts H and N, which move to a later release, so nothing in this release reads it.
  - The plugin's own runner applies it at the copy's first boot. A rollback leaves it. Nothing in 5.18.108 reads it,
    and where it was still absent, 5.18.108's own runner applies it at its next boot (root `docs/81` §R.6.5, RD27).
  - `scripts/repair-093.sh` is an engineer's repair for one shape of a 093 that is not whole (RD35). The deploy names
    it for that shape only.
  - **South Sudan:** it runs on every install, South Sudan included. The table and the column stay empty there.
- **F-AC1 and F-AC11** (both tenants, no switch; root `docs/82` §AC.16).
  - `lib/BalanceSign.php` is the one rule. A negative `accountBalance` is owed and a positive one is credit; a cent or
    less either way is clear. A balance the read did not give is UNKNOWN, never clear.
  - The eight readers ask it:
    1. `DishNetTools::getAccount`: `owes`, `in_credit` and a new `balance_state`, read by the tools API's `account`;
    2. the prompt's ACCOUNT block: an unread balance is stated as not available;
    3. `CustomerDataTools`' get_my_balance: a missing balance is null, never 0;
    4. the older WhatsApp path's balance answer (`lib/WaAutoReplyService.php`). An unread balance hands the chat to the
       accounts team:
       - the state `needs_human`;
       - the reply "Hi <name>, I can't read your balance right now, so I've passed your message to our accounts team.
         A member of the accounts team will reply to you here.", then the escalation line;
       - that team's staff alert only. Unlike "4" from the accounts menu, it files no uCRM job for the field engineer
         and sends him no WhatsApp (the owner's answer of 28 Dec);
    5. the staff Inbox chat header;
    6. the collect-payment screen;
    7. the support app's CRM bar;
    8. the support app's customer-360 sheet.

    Readers 5 to 8 draw a state the server computes, and say "balance not available" when it is unknown
    (`includes/api/api_whatsapp.php`, `includes/api/api_crm_sync.php`, `tabs/engage/wa_inbox.php`,
    `tabs/sales/collect_payment.php`, `pwa/support.html`).
  - `ShadowCompare` uses the rule. Its verdicts are unchanged.
  - The support app's two panels and the collect-payment screen compared with 0. There a balance within a cent of
    zero now reads clear.
  - The older WhatsApp path answers only where `wa_bot_enabled` or `wa_auto_reply_enabled` is on (an admin's test
    action in the Inbox API, `wa_test_webhook`, calls it past that gate); on the accounts line,
    `wa_accounts_autoreply_enabled` too.
  - The assistant's account answers change only where `shopbot_ai_url` is unset. Where it is set, the external brain
    is sent the balance figure as before, and no `balance_state` (FAC1-CODE-02).
  - Kept for compatibility (`SAFETY.md`, *Known limits*): `getAccount`'s `balance` stays 0 beside `balance_state`
    unknown, and so do the Inbox API's and the 360 API's; get_my_balance keeps uCRM's signed amount.
  - **South Sudan:** F-AC1 is not tenant-gated, so the eight readers change there too, and the Inbox header's change is
    declared on both tenants.
    - South Sudan's uCRM sign has never been read.
    - South Sudan takes 5.18.109 only after N-AC18 has read its sign on that server: `scripts/account-answer-readings.sh
      --f-ac1`, built and rehearsed (`1067099`), not yet run on a server.
    - If the sign disagrees there, the fix needs a rule per tenant.
    - `scripts/deploy-5.18.109.sh` is Uganda's.
- **`manifest.json`:** the version line, 5.18.108 → 5.18.109. Nothing else in it changes.
- **Not in this release:**
  - Parts H, S, N, L and XT (A-19), never built. Part XT's tables would be migration 094.
  - Part QF's switch-on. Its two switches, `quote_fees_enabled` and `connection_quote_full_enabled`, stay off, and are
    5.18.109's too. The switch-on comes after the owner's uCRM steps (RD22).
  - From the review of cut 2, for a later release:
    - FAC1-CODE-02, the external brain's `balance_state`;
    - CRIT-4, the "$0 balance" in the older path's clear reply;
    - the legacy `balance` fields, which are Part AC's to settle.
  - Part AC itself (root `docs/82`). F-AC1's fix is not one of its milestones.
  - The website's "Total today" and its tax notes (FW-O6): a website change, later.
- **Files:** 105 differ from `3767406`: 86 changed and 19 added; 7,448 lines added and 357 removed (`git diff
  --name-status` and `--stat 3767406 3dceff8`).
  - Runtime: 36 changed and 4 added (`lib/BalanceSign.php`, `lib/CustomerStanding.php`, `lib/ExistingCustomer.php`,
    `migrations/093_price_hi_lead_ask.sql`). Plus `SAFETY.md` and `manifest.json`.
  - Tests: 48 changed and 15 added. They include the 5.18.109 boundary, `tests/fixtures/r109_revert.php`, judged by
    section ZB. Its `R109_DECLARED` lists all 105.
  - The deploy script checks the 483 files of 5.18.108 that the release must not touch (`PREV_KEPT_N=483`). Cut 1 had
    89 files: 72 changed, 17 added.
  - The work record `wip/release-5.18.109.patch` is `git diff 3767406 3dceff8`, byte for byte (sha256
    `eeb33ec62c6c648a…`).
- **Every new switch is off, and the deploy writes no setting.** Its rollback writes none either, and goes to `3767406`
  (§R.6.2, §R.6.4).
  - **At stage A,** any one of five switches read on is NO-GO, nothing changed: `quote_fees_enabled`,
    `connection_quote_full_enabled`, `existing_customer_enabled`, `winback_ended_enabled` and
    `customer_standing_enabled` (NS-G1, EVU-G1).
  - **Before the deploy:** the owner's readings, then the `--check` (§R.5).
  - **In the deploy run,** after GO and before DEPLOY, the owner types `NOTAGGED` (no uCRM client carries the "No Auto
    Reply" tag) or `LISTED` (every such client's numbers are on Part X's list). Anything else is NO-GO, nothing changed
    (RD12, RD40).
  - **After a PASSED `--after-only`,** in O-4's order, as the deploy prints them (RD22):
    1. the same day: `scripts/fw-wording.sh` (typed YES); the Knowledge Base part 1, `--dry-run` first; O15's two
       ids; then the checks (`--after-only` again, the AI check, N-FW3);
    2. next: H0 (Part E) and H0b (Part U), together (U2);
    3. then, once the owner's uCRM steps 1–3 are done: Part QF's switch-on in its order, with the Knowledge Base part
       2 and its checks;
    4. last: H0c (Part V). Where stage A reads win-back sending, H0c is printed first (O-5, RD13).

### Tests, the script, the rehearsal

- **The release's sections** (`SAFETY.md`, *Tests*).
  - The new sections of `tests/test_quote_followup.php` are EX (Part E), VB (Part V), US (Part U), FW (Part FW and
    O15), PH (migration 093's record) and ZB (the boundary). The FW changes are in Q, QB, QG, QV, QY, QT and QP.
  - 106 new weakened copies, each caught: EX 46, VB 12, US 16, FW 18, PH 7 and ZB 7. `mutants_QF` carries MFW35a–g
    and MQF49b; MQF49 is retired with its reason.
  - F-AC1's test is `tests/test_balance_sign.php`. It reads every reader for an owing, an in-credit, a clear and an
    unread fictitious client, with its weakened copies. The older WhatsApp path's turns run against a fake uCRM of
    their own on 127.0.0.1 and a fictitious engineer: an unread balance files no field-engineer job and sends him no
    WhatsApp, while "4" still does both.
  - Amended on purpose:
    - the three tests that pinned the old direction: `test_ai_brain`, `test_brain_customer_tools` and
      `test_customer_data_tools`;
    - the two byte-identity tests that now declare the Inbox header's change on both tenants: J06 and
      `test_staff_jobs_south_sudan`.
  - The older boundaries are re-pointed on purpose, never weakened: `r108_less_build()` takes 5.18.109 out first, and
    YB judges `r109_less()` of the tree. The eight version pins move to 5.18.109.
- **The milestones** (`wip/build-5.18.109/MILESTONES.md`). Each is checked on every runner it touches, and a failure is
  compared with `3767406` on the same runner before it is called pre-existing.
  - M5 (Part FW and O15): `tests/test_quote_followup.php`, every section with the MFW, MPX, MQF, XBM, UB, QN, NM and
    ZBM copies (160 of its 743): 1,813 passed, 0 failed, all 160 caught.
  - M5 again: 92 runners, 6,147 checks ok. The three that failed fail identically on `3767406`, and
    `test_quote_company_mutants` reached its 900 s limit with no failure.
- **Reviews.**
  - Root `docs/81` §R.4, review 1 (19 Dec): two lenses, each checked by an adversarial verifier. 22 findings, none
    refuted, all taken.
  - The review of cut 2 (28 Dec): six lenses, each with an adversarial verifier, then a critic. No check of the deploy
    stops or misjudges on cut 2. It confirmed findings in the script's texts and one real risk, the copy window, both
    fixed in the derivation's round 4 on cut 3 (`05512f1`); FAC1-CODE-01, -03 and -04 and RECORDS-2, which cut 3
    fixes (M7); and FAC1-CODE-02 and CRIT-4, left for a later release (root `docs/82` §AC.16).
  - An independent review of M7 found no blocker. Its round 2 (`0fb0796`) makes the test fail closed when the fake does
    not start.
- **The three cuts** (root `docs/81` §R.5). Each is one commit on `3767406`, with cut 1's author date.
  - **Cut 1:** `d8aa5ce`, 20 Dec 04:22:16 UTC. 89 files: 72 changed and 17 added. Section ZB on the cut edits: 22
    passed, 0 failed. The seven quick pin runners: 921 passed, 0 failed.
    - **The cut-1 check** (20 Dec 04:22–11:59 UTC): the 16 runners that read a revert layer or carry a version pin,
      each alone. 8,522 ok and 7 FAIL.
    - `3767406` fails the same seven lines in the same Kampala Sunday window: `test_sales_followup_tool` CK12 (the
      clock), and `test_voice_ack` L05, O05 and P04, two lines each (date-aged).
    - Binding, learnt here: no run that drives a browser sets `ulimit -v`. Under it node cannot start, and
      `test_catalogue_direct` read 533 ok and 10 FAIL; run again without it, 526 ok and 0 FAIL.
  - **Cut 2:** `d351a5b`, 28 Dec 13:26 UTC, the re-cut for F-AC1 (the build series' M6, `c4eafbd` then `3811be0`).
    - 105 files: cut 1's 89 and 16 more. `R109_DECLARED` goes from 89 to 105, and `R109_MARK` admits root docs/82.
    - Before the cut: `test_balance_sign` 224/0; the three amended tests 153/0, 110/0 and 72/0;
      `test_staff_jobs_south_sudan` 52/0; sections ZB and YB with their copies 803/0. The first run of ZB and YB read
      798/5: one unmarked pure deletion, fixed by round 2.
    - Its check was stopped at 17:08 UTC, superseded by cut 3. Cut 1 is kept as `refs/keep/5.18.109-cut1`, and cut 2 as
      `refs/keep/5.18.109-cut2`.
  - **Cut 3:** `3dceff8`, 28 Dec 18:07 UTC (M7, `03f20a1` then `0fb0796`).
    - `alertStaff()` and `handToAccounts()` take `$fieldJob`, default true, and only the unread path passes false.
    - 105 files, cut 2's set. Four differ from cut 2: `SAFETY.md`, `lib/BalanceSign.php`,
      `lib/WaAutoReplyService.php` and `tests/test_balance_sign.php`.
    - Before the cut: `test_balance_sign` 236/0; ZB and YB 803/0; the five other tests that load the service, with
      `test_log_mask`, 0 failed.
    - **The cut-3 check** (28 Dec 18:07:56–21:53:45 UTC, `cut109/cut3check.sh`): 30 runners, each alone, the tree
      clean before and after. 9,664 ok and 6 FAIL.
      - The six are `test_voice_ack`'s date-aged lines. `3767406` fails the same six in the same hour (21:55 and
        21:57 UTC, 336 ok / 6 FAIL on both).
      - Among the 30: `test_balance_sign` 236/0, `test_quote_followup` 2,461/0, `test_quote_from_ucrm` 1,729/0 and
        `test_catalogue_direct` 526/0, without `ulimit -v`.
- **Suite passes E1 and E2 on cut 1** (27 Dec 21:00:01 – 28 Dec 07:12:18 UTC, a Kampala Monday, each alone). They stand
  as cut 1's record.
  - The machine restarted every five hours on 20–21 Dec, and a pass takes about six, so the suite was made resumable
    (`wip/build-5.18.109/suite/`). Each finished file is recorded with its exit code, a cut file runs again whole, and
    each file is read by its last record.
  - **E2:** 317 files, 24,778 passed, 13 failed: 5.18.108's known 13, line for line. These are the seven
    container-only checks and `test_voice_ack`'s six date-aged lines.
  - **E1:** 317 files, 24,732 passed, 16 failed: the same 13, and three lines of one cause in
    `test_cashbook_physical_list` and its mutants. The test plants its rows on Kampala dates, but its reader takes today
    and yesterday in UTC, so from 21:00 to 24:00 UTC its daily report reads empty.
  - **Named, 28 Dec 22:02–22:07 UTC:** `3767406` failed the same three lines as `d8aa5ce`, each file alone. They are a
    time class of the test, shared with the live release.
  - The declared readings agree in both passes: ZB01 the 89 declared entries, YB01 the 52, `test_log_mask` D1 the 49.
  - No test file, rehearsal or deploy script ran beside either pass. Five leftover `php -S` servers were stopped by pid
    after E2.
- **Suite passes on cut 3** (from 30 Dec 02:41:51 UTC, a Kampala Wednesday, each alone; root `docs/81` §R.5 after
  "Measured on cut 3"). **E3** (02:41:51–06:56:00 UTC): 318 files, 25,017 passed, 13 failed, 5.18.108's known 13 line
  for line as E1 and E2. Against E2 only `test_balance_sign` (new, 236/0), `test_staff_jobs_south_sudan` and
  `test_wa_offers` differ, by F-AC1's declared lines; ZB01 reads the 105 declared entries. **E4** (06:56:00–11:25:42
  UTC): the same totals and the same 13, every file's record equal to E3's; the cashbook runners at 07:10–07:45 UTC.
  The session restarted at 09:36:22 UTC and stopped only its watchers; E4's log shows no resume. No test file,
  rehearsal, deploy script, agent or workflow ran beside either pass. The two leftover `php -S` servers, one per pass,
  were stopped by pid after E4. `test_voice_ack`'s six were then run alone on cut 3 and on `3767406`, back to back
  (11:37–11:42 UTC): the same six FAIL lines on each.
- **Measured on cut 3** (`measure109.sh`, 22:14 UTC, PHP 8.3.6). Its control, `3767406`, gave the values of 14 Dec.
  Cut 3 gave the same five: the Uganda and South Sudan event signatures, `wa.no_ai_alert` both ways, T1 548/0 and T4
  20/0/0.
- **`scripts/deploy-5.18.109.sh`** (`cb21d6c`).
  - It is derived from `scripts/deploy-5.18.108.sh` as committed (`309111b`, 16,463 lines) by 377 asserted edits in
    `wip/derive-5.18.109/`. Every count, list and sha256 in it is read off Git at the release commit.
  - It has 18,535 lines, sha256 `2f1c7e04dd30d5ee…`. It was derived twice on cut 3 without `DERIVE_ALLOW_EXPECTED`
    (22:31–22:48 UTC), byte for byte the same. The bytes equal interim build 4's.
  - keepcheck109's 201 weakened copies and 32 pass controls, the folder check's 3 copies, `bash -n` and the
    rehearsal's 748 registered texts hold. It replaces cut 1's `1dc0e4e6…` (`407cf26`).
  - **PERSONA measured on cut 3** (22:29 UTC, from P2.6 on interim build 5, PHP 8.3.6; MEASURE ONLY): 4,137 passed and
    3 failed, the chain's 3, none since. `persona109.py` recorded it in partT.
  - **Its design** is root `docs/81` §R.6, decisions RD1–RD26. The design review (20 Dec, two lenses) found 31
    findings, all taken (RD27–RD40).
  - **The derivation review** (20 Dec; its fixes 21 Dec): four lenses, each finding sent to a refuter. 19 findings,
    none refuted. Then a fix check (21 Dec) and a second round (27 Dec, `5ef1c8e`).
  - **Two real defects, found by the rehearsal's development trial and fixed in the derivation** (28 Dec):
    - Round 3: `QF_PHP` (139,711 bytes) was passed to `php -r` as one argument, over the kernel's 131,072-byte limit.
      Stage A's first `--check` would have stopped at QF-G1, having changed nothing. It now goes on standard input,
      and partZ's Z35 refuses the old form.
    - Round 4 (`407cf26`): QF-G3's send-site table was still `3767406`'s, so the `--check` stopped at Part E's new
      send site. It is now read off Git at the pin (partEVU C11).
  - **Round 4 on cut 3** (`05512f1`, the review of cut 2's findings):
    - the summary and the rollback statement name F-AC1, both ways round;
    - the copy window is closed: `cw_place` places the three added lib classes, each by its pinned sha256, before the
      copy;
    - stage A reads the older auto-reply's switches, as a note.
  - **Round 5 and its review** (28 Dec): BR1's words after a stop at the copy window, and three texts of the script
    corrected (interim build 4).
  - **What it never does:**
    - it writes no setting, in the deploy or in its rollback;
    - it changes nothing in uCRM (GETs only);
    - it runs no wording script and no `set_config` on the live install;
    - it never prints a phone number, a name or an amount;
    - it never shares a copyable block between a deploy command and a rollback command.
- **`scripts/repair-093.sh`** (RD35). Its harness, `scripts/harness/repair-093/`, was run alone twice on 27 Dec at
  `5ef1c8e`: 275 passed, 0 failed, 13 of 13 weakened copies caught.
- **The rehearsal** (RD25; `scripts/harness/deploy-5.18.109/`, committed since `5e16682`). It is chained on 5.18.108's,
  and starts from 5.18.108 live as it is (root `docs/81` §R.6.7).
  - **Development trials of part 3** on the committed script (28 Dec 22:51 – 29 Dec 17:41 UTC): thirteen harness
    defects, each fixed and committed before the next trial, and one behaviour of the script for the owner (R7-13,
    known limit 2 below); no script defect. The two defects found earlier, on interim builds, were the script's and
    were fixed in the derivation (rounds 3 and 4, root `docs/81` §R.6.6).
  - **The record** (29 Dec 18:01:40 – 30 Dec 02:28:44 UTC, declared on `7949c37`): 28 steps, each run once from the
    step before it, each with 0 failed. **5,362 passed, 3 failed**: all 3 the chain's, before even 5.18.107's
    sections; 0 in 5.18.108's own and 0 in 5.18.109's. Its files: `wip/rehearsal-5.18.109/record/record/` (`1db2f0c`).
- **Pushed:**
  - Not yet. `release/5.18.109` is local; it is pushed only on the owner's word.
- **The `--check`, the deploy, the `--after-only` and the quarantine's `--check`:**
  - Not yet. After the push, each its own command, each on the owner's word.

### Known limits (recorded — the release's `SAFETY.md`, *Known limits*, and these)

1. **Six sentences of the release's `SAFETY.md` are wrong or too broad.** Found while this entry was written and
   verified, after the cut; correcting them would mean a re-cut, so they are recorded here, for 5.18.110's `SAFETY.md`
   to correct (as 5.18.103's known limit 12 was recorded). None changes what the release does.
   - *What*, Part V: "Off: 5.18.108's statuses 3 and 5", and rule 5 of *Rules for whoever edits next*: "E, V and U off
     is 5.18.108, byte for byte". With `winback_ended_enabled` off, win-back makes no uCRM request and sends nothing
     (`lib/WinBack.php`, `run()`; root `docs/81` §Z.1.2). 5.18.108's win-back asked for statuses 3 and 5 and has never
     sent (N-V2, N-V3, read again on 20 Dec with `3767406` installed), so off changes nothing that has ever reached
     a customer. Rule 5 also leaves out F-AC1, which has no switch.
   - *Why*, Part FW's dates: "on 16–19 Dec". The request and FW-D1–FW-D4 are of 18 Dec and the answers of 19 Dec
     (root `docs/80`).
   - *What*, Part U: "the prompt names one of six standings". It carries one only for an identified customer
     (`workers/AiReplyWorker.php`, `$usOn`), as the line's text, not the name (`DishNetAiBrain::STANDING_LINES`).
   - *What*, migration 093: "A rollback leaves it, and 5.18.108 ignores it". Where 093 was still absent at a
     rollback, 5.18.108's own runner applies it at its next boot (root `docs/81` §R.6.5, RD27); nothing in 5.18.108
     reads it.
   - *Tests*: "the FW changes in QB, QG, QV, QY, QT and QP" leaves out Q (`tests/quote_followup/Q_connection.php`,
     Q08, Q09 and the tax line of its fixture `qc_block`).
2. **The printed put-back names 5.18.108's release subject** (root `docs/81` §R.6.7, R7-13). It runs two checkouts
   without `-q` (`git checkout 3767406`, then `git checkout -`), so git prints that commit's subject, which is public
   and names the fee product, in two lines: `HEAD is now at 3767406 …` and `Previous HEAD position was 3767406 …`. The
   rehearsal exempts exactly those two lines. The owner decides whether to accept them or make both checkouts `-q` in
   a later release; the script is final for 5.18.109.
3. **F-109-V1, older than this release:** migration 027's view `v_lte_pending_jobs` orders by a column that 002's
   `job_queue` does not have. SQLite accepts the view and fails on its use, and on any later `ALTER TABLE … RENAME` or
   `DROP COLUMN`. Nothing in 5.18.109 renames or drops a column, and 093's `ADD COLUMN` applies (root `docs/81` §R.6.7).
   A later migration that does must handle the view first. For a later release; the owner decides.
