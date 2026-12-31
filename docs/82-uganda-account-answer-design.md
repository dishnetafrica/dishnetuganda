# Part AC: the account answer. The assistant answers an existing customer on every topic, and their account from uCRM (design, draft 4, 27 December 2026)

**Status: DESIGN ONLY, draft 4.** Nothing is built, and nothing changes on the server or in uCRM.
- **Reviewed three times.** Review 1 checked draft 1 (27 findings, one a blocker; §AC.20). Review 2 checked draft 2 (21 findings, 12 important and 9 minor; §AC.21). Review 3 checked draft 3 (38 findings: 1 blocker, 22 important and 15 minor; §AC.22). Each finding's evidence was checked against the code before it was taken, and each is corrected in place. Where Review 3's refuter found a finding only partly right, the refuter's correction is the one taken. Draft 4 itself is not reviewed yet, and none of §AC.14's readings has run on a server.
- **The owner's answers of 27 Dec** (`wip/design-account-answer/owner-decisions.md`):
  - **AC-O1: "AI answers everything".** This is not the narrowing draft 1 recommended. The assistant answers existing customers on every topic, and Part E's fixed reply is retired when AC ships. Whatever binds the company stays a hand-over (§AC.4.2).
  - **AC-O3:** the billing number only.
  - **AC-O4:** amounts are shown with no further check.
  - **AC-O5:** the total still to pay on unpaid invoices, shown only when it matches uCRM's outstanding figure.
  - **AC-O4 and AC-O5 are asked again** (§AC.19.2). They were answered on draft 1's rationale, which Review 1 found wrong (AC-CK4). Today the pause WhatsApp carries no amount (`R/webhook.php:1996-2018`); only the pause e-mail names an amount to resume; and each reminder or invoice notice carries one invoice. So AC would newly disclose, on WhatsApp, the total owed and the full list of unpaid invoices. Both answers stand until the owner says otherwise.
- **Still open:**
  - ~~AC-O2~~ **answered 31 Dec: *"Part U only (Recommended)"*** — (a): Part U (H0b) goes on alone; Part E
    stays off and H0 is not taken. On the owner's further choice of 31 Dec (*"Read-only check (Recommended)"*),
    Part U is checked by the read-only `scripts/standing-readings.sh` (N-SU1 to N-SU5), before and after its
    switch, in place of root `docs/81` §K H0b's live test client (`wip/design-account-answer/owner-decisions.md`).
  - AC-O4 and AC-O5, asked again on the corrected rationale.
  - AC-O6 to AC-O14.
  - ~~AC-O15~~ **answered 28 Dec: "Inside 5.18.109"** — F-AC1's fix (v3, all eight readers and F-AC11) goes into 5.18.109 as a
    re-cut, its markers 5.18.109's; the interim levers are not used. **Its three new texts, approved as drafted** (28 Dec, *"Use
    as drafted"*): the older WhatsApp path's reply when the balance cannot be read (*"Hi <name>, I can't read your balance right
    now, so I've passed your message to our accounts team. A member of the accounts team will reply to you here."*, with the
    hand-over), *"balance not available"* on the staff screens, and the ACCOUNT block's unread line. The fix changes South
    Sudan's code too: South Sudan takes it only after N-AC18 has read its sign there (§AC.16). N-AC18 is built and
    rehearsed (29 Dec, `1067099`), not yet run on either server.
  - **The unread hand-over, answered 28 Dec: *"Fix it in 5.18.109"*.** The review of cut 2 found that the hand-over above also
    filed a uCRM job for the field engineer and WhatsApped him, because it goes through the same staff alert as every
    older-path hand-over (FAC1-CODE-01). Asked whether an unread balance should alert Accounts only, the owner chose to fix
    it inside 5.18.109: an unread balance now sends the accounts alert only, with no field-engineer job, while "4" from
    the accounts menu still files its job as before. This needs a third cut (5.18.109's M7). **Done:** M7 (`03f20a1`,
    `0fb0796`) is in cut 3, `3dceff8` (root docs/81 §R.5).
  - AC-O16: the n8n bot's account read (§AC.4.5).
  - AC-O17, new: the hand-overs the design adds to the owner's list of what binds the company (§AC.19.2).
- **F-AC1 is CONFIRMED, and it is not AC's to fix.** The live plugin reads uCRM's `accountBalance` backwards in eight places. Review 2 found the sixth, the staff collect-payment screen. Review 3 found the seventh and eighth, in the staff support app. A sweep of every file type then found no ninth (§AC.16). A read-only reading on 26 Sep, on Uganda's uCRM, had already shown which way round it is (§AC.3.5). South Sudan's sign has never been read.
  - **The sweep also found F-AC11:** a failed uCRM read is shown as *"clear"*, to staff, and on the older auto-reply to customers. The fix must carry an UNKNOWN state from the read (§AC.16).
  - The fix is drafted for the first five readers, not applied (`wip/f-ac1/`, commit `4a1bcb2`). Proposed: the fix on its own (AC-O15), and a read-only check, N-AC18, built and rehearsed on 29 Dec (`1067099`) and handed over first (§AC.14).
- **Release.** AC is proposed for the first release after Part XT (AC-O12). 5.18.109 (cut 1, `d8aa5ce`) is not touched; 5.18.108 is live.
- **Scope.** Uganda only. Every AC switch is off at the deploy, and AC leaves South Sudan byte for byte as it is. F-AC1's fix is a separate change and touches both tenants.

**Asked for** (the owner, 27 Dec, lightly cleaned): *"Another challenge we are facing: if a customer is already a DishNet customer and active, our AI should know all about it — how much is pending, how much the customer needs to pay if they want to reactivate, which plan they already subscribe to. Our AI should know our customers very well, and the AI gets the information from uCRM. This way, if a customer asks something, the AI answers almost like a mature after-sales support or account team."*

**What draft 2 changes from draft 1.**
1. **AC-O1 (b) applies throughout.**
   - There is no `account_answer_scope` any more, and no branch to "Part E's path".
   - An existing customer who does not get an account answer gets the ordinary assistant, and their account questions are handed over (§AC.4.4).
   - Part E's switch is refused on from the AC release (AC-D22).
2. **F-AC1 is confirmed** by a reading that draft 1 missed. Every reader of the balance is listed with its sign. The remedy is a code fix: no setting turns the account block off (§AC.16).
3. **The disclosure yardstick is corrected.** The pause WhatsApp carries no amount; only the pause e-mail names the "Amount to resume". AC newly discloses the total and the full list of unpaid invoices on WhatsApp (§AC.6.2).
4. **The replayed history is filtered** (AC-D18). Stored AC blocks and the plugin's own notices reach the model only as fixed placeholders.
5. **With AC on, the legacy ACCOUNT and THEIR SERVICES sections leave every Uganda support and accounts turn**, not only AC turns (AC-D16). This is what makes AC-O3 hold on every line.
6. **AC reads services itself on the accounts line** (AC-D19). Without that read, no turn there could ever be an AC turn.
7. **Sales lines need one new `BrainContext` key** (AC-D20).
8. **AC has its own hand-over:** a new alert method, and Part E's rule for `human_active` (AC-D21).
9. **A new check reads the customer's own words** for complaints, disputes and requests that bind the company (AC-D17).
10. **The guard on an AC turn reads every amount shape.** It permits only the catalogue's prices and the operator's public text (AC-D8).
11. **F-AC1's check comes first among the readings** (§AC.14). Draft 2 gave the script a name it does not have; draft 3 corrects it.

**What draft 3 changes from draft 2** (Review 2, §AC.21).
1. **A hold belongs to the client, not the conversation,** and is read on every line (AC-D10). A conversation is one phone on one line.
2. **AC cannot be switched on while another path can give account content without the billing-number rule:** the older auto-reply path, the tool API, the external brain or loose phone matching (§AC.4.5, AC-D23). The n8n bot's read goes to the owner (AC-O16).
3. **With AC on, the context carries no `customer.balance`, no `customer._raw` and no `services`** on support and accounts (AC-D16). F-AC3 closes only then.
4. **Complaints follow the owner's words.** The assistant handles a complaint itself. Words that bind the company hand over and hold the account answer; a plain complaint word alerts staff and holds nothing (posture 4, AC-D17).
5. **Outage reports, visit requests, complaints about staff and threats to leave** are named risks, each with a hand-over. Every AC-D17 word has a class (AC-D17, §AC.10.1).
6. **Alerts are keyed per class**, with the generic 30-minute cooldown, so a fault hand-over never silences a legal threat (§AC.10.2).
7. **One regression is stated and met:** a paused customer on a turn that is not an AC turn (§AC.4.2).
8. **More of the replayed history is replaced:** the assistant's earlier accounts-line replies, and the older auto-reply path's rows (AC-D18).
9. **The payment facts may stand beside the block** when the pay page is not configured (AC-D8 rule 3).
10. **The invoice and payment reads run only after the model places `<<ACCOUNT>>`,** and every read is counted (AC-D5).
11. **F-AC1 has a sixth reader**, and South Sudan's sign is read before the fix reaches its server (§AC.16, N-AC18).
12. **The interim lever is settled from code:** no screen or command switches off one department line's assistant (§AC.16, AC-O15).
13. **The readings script is named as it is,** `scripts/account-answer-readings.sh`: built and rehearsed for nine readings, not yet run. N-AC18 is built and rehearsed (`1067099`) and runs first (§AC.14).
14. **AC-O4 and AC-O5 are asked again** on the corrected rationale (§AC.19.2).
15. **Smaller corrections:** Part K's pointer, the accounts role for callers who are not identified, the switch dependencies both ways, `account_shape` on other turns, one "to pay" line, the scope of "another client", and seven code claims (§AC.21).

**What draft 4 changes from draft 3** (Review 3 and the F-AC1 sweep, §AC.22).
1. **A failed per-turn re-check degrades AC, and never switches it off** (the blocker). The legacy sections stay away, the history stays filtered, the hold is read and AC-D17 runs; no turn is an AC turn, and staff are alerted. The two screens that write those settings outside `set_config` refuse while AC is on (AC-D23).
2. **The hold is armed whatever the standing,** and records each reason. A newer payment clears only payment-claim reasons, and is read before the model. A hold store that fails holds (AC-D10, AC-D5).
3. **A failed services read gets *"unavailable right now"* and a colleague,** never *"ask for their name"* (§AC.4.3 step 8).
4. **The shape's "something to pay" carries no direction:** `yes` or `not shown`. The model never says in words whether anything is owed (§AC.7.1, AC-D20).
5. **Part K's floor excuses exactly the block's figures** (AC-D24, new). Without it a live quotation threw every block with money lines away.
6. **AC-D8 rule 3's exception is new code, for the payment fact only.**
7. **A plain complaint word only alerts staff,** through an alert-only form. Every other class hands over after the reply, one alert per class, and only the `staff` alert names staff (AC-D17, AC-D21, §AC.10.2).
8. **A twelfth class, `identity`,** for a number new to the writer or another person's account. The hand-overs the design adds go to the owner (AC-O17, new).
9. **Step 11 is written as rules.** A held client's `<<ACCOUNT>>` is removed and handed over (§AC.4.3).
10. **A money-off layout** for switch-on step 7 (§AC.7.2).
11. **§AC.5.2 separates** a number shared by today's identity from one shared only in AC's table, and VIP or another organization from the rest.
12. **The replayed-history rationale is corrected:** the accounts sender's notices sit on another conversation (AC-D18).
13. **AC-O4 and AC-O5's re-confirmation is open wherever they read as closed,** and recommendations are marked as such (AC-D7, §AC.6, §AC.8, §AC.9, §AC.12.2, §AC.17).
14. **F-AC1 has eight live readers** (the support app adds two), from a sweep of every file type. **F-AC11 is new:** a failed read shown as *"clear"*. Copies outside the plugin are recorded (§AC.16).
15. **Smaller corrections:** the readings script's coverage and allow-list, the money-line readings named once, `ai_tools.php`'s four tools, the first checks of a turn, the Paths lists, UNKNOWN, lever (a1)'s cost and three cross-references (§AC.22).

**Paths.**
- **`R/`** is `dishnet-hybrid-sudan/` on `release/5.18.109` at cut 1, `d8aa5ce`. **`W:`** is `R/workers/AiReplyWorker.php`.
- **Live is 5.18.108, `3767406`.**
  - **These files are byte-identical with `d8aa5ce`:**
    - `CustomerIdentity`, `CustomerDataTools`, `UcrmCustomerDataGateway`, `Handover`, `CustomerAccountService`;
    - `InvoiceReminders`, `ReplyPrivacyGuard`, `WaAutoReplyService`, `NotificationService`, `CustomerContact`, `ConversationService`;
    - `webhook.php`, `tabs/engage/wa_inbox.php` and `includes/api/api_whatsapp.php`.
    - **Also byte-identical, cited from draft 3:** `tabs/sales/collect_payment.php`, `includes/api/api_public.php`, `run_worker.php`, `SalesNumbersAdmin`, `ChannelRegistry`, `EvolutionApiService`, `EmailReplyPolicy`, `ShopBotPayload`, `WaMessageProcessor`, `QuoteChase`, `DpoPaymentService`, `ShadowCompare`, `CrmApiClient`, `OfferAudience`, `MediaPolicy`, `cron/event_processor.php`, `tools/channels.php`, `tabs/engage/wa_ai_setup.php` and `profiles/uganda.json`.
    - **Also byte-identical, cited from draft 4:** `pwa/support.html`, `includes/routes.php`, `includes/post/post_admin.php`, `QuotedFloor`, `AutomationPolicy`, `ClientSearchIndex`, `GptWaClient`, `ClaudeWaClient`, `tabs/support/customer_lookup.php`, and the three tests F-AC1's fix changes.
  - **These differ:** `DishNetTools`, `DishNetAiBrain`, the worker, `ai_tools.php`, `AlertService`, `FollowUpPolicy`, `ConnectionQuote`, `BrainContext`, `FeeProducts`, `SAFETY.md` and `tools/knowledge_seed.json` (Review 3, code-AC3-C14). Their line numbers here are 5.18.109's. The logic of every path this design reads in them is the same in both releases.
  - **Live anchors for F-AC1** (at `3767406`):
    - `getAccount`'s flags: `lib/DishNetTools.php:263-264`;
    - the ACCOUNT block: `lib/DishNetAiBrain.php:1917-1921`;
    - the accounts branch: `workers/AiReplyWorker.php:644-651`.
  - What 5.18.109 adds is marked **(5.18.109, off)**: Parts E, U and V, `liveServices()`, and `BrainContext`'s `standing`. `CustomerStanding` and `ExistingCustomer` exist only in 5.18.109.
- **Other paths.** Paths starting `docs/`, `wip/` or `scripts/` are from the repository root. `docs/81`'s line numbers are as at `53f151d`, and that file is unchanged at the head of the branch.
- **Moved lines.** Where a later release moves a line, the build re-anchors on the text.

**Names.**
- **An existing customer** is Part E's E2: a uCRM client with a service at an active or suspended code (`LIVE_STATUSES = [1, 3]`, `R/lib/ExistingCustomer.php:26`). **A former customer** has ended services only.
- **The billing number** is the plugin's WhatsApp sending number for a client: the number its own WhatsApp senders already use.
  - **The webhook's senders** take the first contact that has a `phone` (`R/webhook.php:1149-1151, 1255-1257, 1916-1918`). These are the invoice notices, the receipts and the pause WhatsApp.
  - **The invoice reminders** take the first contact that has a `phone`, or that contact's `phones[0]` (`R/lib/InvoiceReminders.php:16, 133-136`).
  - **When the two differ:** they choose the same number unless an earlier contact has only a `phones[0]`. When they choose differently, AC treats the client as not matched (§AC.5.1).
  - **It is not uCRM's `isBilling` contact flag.** Only the plugin's e-mail senders read that flag (`R/lib/EmailRecipients.php:75`; `R/lib/CustomerEmailDispatcher.php:494`). N-AC5 counts the clients where the two differ.
  - The owner's AC-O3 answer says "the phone uCRM already sends that client's invoice reminders to". The sender is the plugin, not uCRM (AC-CK22). The rule is the same.
- **The pause WhatsApp** is what the plugin sends from the accounts number on `service.suspend` (`R/webhook.php:1996-2018`): a *"Service Paused"* text with prepaid wording, otherwise a *"Service Suspended"* text. **The pause e-mail** is the `service_paused` e-mail (`R/lib/CustomerEmails.php:416-456`; `R/webhook.php:2028-2037`). **Only the e-mail names an amount.**
- **A matched customer** passes the identity rule of §AC.5.
- **The account block** is the lines §AC.7 renders from uCRM. **The money lines** are the block's amounts.
- **An AC turn** is defined in §AC.4.3. **A hold** is defined in §AC.10.3.
- **UNKNOWN** is any read that fails, times out or is malformed. UNKNOWN is never read as zero, as "nothing owed" or as "no account".
- **Records that disagree** (one read against another, such as the unpaid invoices' sum against uCRM's outstanding figure) are not UNKNOWN. They are a refusal, an (R) of §AC.7.3, with their own sentence (AC-D4).
- **Placeholders only.** No client, person's name, phone number, plan or product name, or real amount appears in this document. Amounts in examples are placeholders such as `<CUR> <amount>`.

---

## AC.1 The answer

**Yes. And the owner chose the wide form (AC-O1 (b)): the assistant answers an existing customer on every topic.**
- **Account questions get uCRM's own figures, in a block that code builds, where the identity rule holds.** These are: which plan, whether it is active, what is pending, what resumes a paused service, the last payment, and how to pay.
- **Faults, complaints, plan questions and everything else get the assistant, under each line's own rules.** The live 5.18.108 already does this for existing customers today.
- **Anything that could bind the company goes to a person.** That covers a payment claim, a dispute, a discount, a waiver, more time, a refund, a credit or compensation, a downgrade, a cancellation or a threat to leave, and anything about another person's account (§AC.9, §AC.10).
- **A complaint is the assistant's to handle,** as the owner answered (`wip/design-account-answer/owner-decisions.md:10`).
  - **The design adds (AC-D17)** a hand-over, after the assistant's reply, when the words name the law, a regulator, fraud or a member of staff, report an outage in the area, ask for a visit, or say the number is new to the writer. The owner's list does not name these; AC-O17 asks the owner to confirm them.
  - A message that says *"complaint"* or *"complain"* only alerts staff. It is not handed over, and holds nothing (§AC.4.2, AC-D17).

**The safe shape for the account answer is already in the code base:** Part Q/QF's quotation.
- The model writes `<<QUOTATION>>`. Code builds every figure from uCRM's rows, and refuses rather than guesses (`R/lib/ConnectionQuote.php:12-15, 30-35`).
- Part AC applies the same rule to a customer's own account:
  1. **AC never gives the model an account figure.**
     - It sees only the account's shape, in words: how many services, whether anything is to pay, whether a service is paused.
     - It decides one thing: show the account (`<<ACCOUNT>>`), or hand over (`<<ESCALATE …>>`).
     - Stored blocks and the plugin's own notices reach it only as fixed placeholders (AC-D18).
  2. **Code reads uCRM live and checks that the figures agree.**
     - For example, the unpaid invoices must add up to uCRM's own outstanding figure.
     - Code then renders one fixed block after the model's sentences, as `ConnectionQuote` does.
  3. **The guard is stricter on AC turns** (§AC.7.5).
     - It reads every amount shape, and permits only the catalogue's prices and the operator's public text.
     - When the block is placed, the model's own text may carry no digit at all.
  4. **The identity rule is stricter than today's.**
     - The block goes only to the plugin's WhatsApp sending number for this client: the number its invoice notices, reminders and receipts already go to.
     - It goes there only when no other client holds that number (§AC.5).
  5. **Anything that could bind the company goes to a person** (§AC.9, §AC.10).

**What it changes for the owner.**
- **Against the 28 Nov decision: E1 is withdrawn for Uganda.**
  - The assistant answers existing customers, and Part E's fixed reply retires.
  - Part E's switch is refused on from the AC release (AC-D22). Until then it stays off: AC-O2 (a), answered 31 Dec.
- **Against today's live behaviour: faults, complaints and plan questions change little.** Part E does not exist in 5.18.108, so the assistant already answers existing customers on these. §AC.4.2 lists what does change, including one regression for a paused customer whose turn is not an AC turn.
- **What does change:**
  - account questions get the block where the identity rule holds, and go to a colleague everywhere else;
  - the legacy money paths leave the prompt;
  - a new check on the customer's words hands over requests that bind the company, and alerts staff to a complaint.
- §AC.4.2 says plainly what this changes, and how the design meets the risks it brings.

**What it cannot promise.**
- **A mobile-money or bank payment that nobody has recorded in uCRM yet does not show.**
  - Airtel Money reaches uCRM only when a person records it (`docs/31:30-33`). The payments the plugin's own field and agent collections take are posted by the plugin itself (`R/lib/CrmApiClient.php:113-123, 274-278`). N-AC17 measures the split.
  - So "I have paid" is always a hand-over, and it holds back the money lines on every line the customer writes to (§AC.10.3).
- **A number the network has given to a new person still reads as the old client.** The block goes only where the plugin's invoice notices and reminders already go, so it reaches no new number. But it shows more than those messages do (§AC.6.2, §AC.17).
- **A customer writing from a number that is not their billing number gets no account answer.** Examples are a spouse, an accountant, or a second phone. They get the assistant on everything else, and a colleague for their account (§AC.5).
- **What "reactivate" costs is decided (AC-O5 (a); re-confirmation open, §AC.19.2), but four facts behind it have never been read on the server** (§AC.8).
- **The assistant cannot see the line or the dish.** Uganda has no line-status data. Its fault answers stay within each line's rules, and end with a technician hand-over (§AC.4.2). It never confirms or denies an outage.

---

## AC.2 Goal and non-goals

**Goal.** An existing customer can write about anything on a Uganda WhatsApp number, and be answered in the same chat, at any hour.
- **Their account:**
  - *"Which plan am I on?"*
  - *"Is my service active?"*
  - *"How much do I owe?"* or *"What is pending?"*
  - *"How much do I pay to get back on?"*
  - *"When did you last receive my payment?"*
  - *"How do I pay?"*
- **A fault:** *"My internet is down."* The customer gets the line's basic checks, then a technician hand-over. If the account shows the service paused, an AC turn gets the account answer instead. On any other turn the customer gets the line's fault rules, then a hand-over, and staff are told the service shows paused (§AC.4.2).
- **A complaint:** the assistant takes it seriously, asks what happened and keeps to the line's rules. The design adds a hand-over after its reply when the complaint names the law, a regulator, fraud or a member of staff, reports an outage in the area, or asks for a visit (AC-D17; the owner confirms in AC-O17).
- **A plan question:** *"Can I upgrade?"* is a normal sale. *"Can I go lower?"* goes to a person (AC-O8).

They get uCRM's own figures, in a fixed, readable form, for account questions. They get the line's ordinary answer for the rest. Anything that binds the company goes to a colleague, with the reason stated.

**Non-goals.**
- **It does not take, confirm, record or match a payment,** and it never marks an invoice paid (`R/lib/DishNetAiBrain.php:1195-1198`).
- **It does not change uCRM.** Not a plan, a service, a suspension, a date, a contact, a tag or a note.
- **It does not reactivate anything, or say when service returns.** uCRM reactivates (the `service.activate`, `unsuspend`, `suspend_cancel` and `postpone` events, `R/webhook.php:2096-2240, 2310-2346`).
- **It does not negotiate.** No discount, waiver, extension, payment plan, credit or refund (`R/tools/knowledge_seed.json` `RULE_DISCOUNTS_TO_SALES`; `R/lib/EmailReplyPolicy.php:40-61`, NEVER_AUTO).
- **It does not widen fault handling.** Each line keeps its own fault rules, as live today (§AC.4.4).
- **It sends no proactive account message.** The assistant never starts a conversation about money (`R/lib/FollowUpPolicy.php:18-31, 174-181`). Invoices, receipts and reminders are unchanged.
- **It does not identify anyone from a typed name, account number or invoice number** (`R/lib/CustomerIdentity.php:42-44`).
- **It does not give account answers to former customers.** An ended service is a new sale, handled by Part U's former posture and Part V's win-back (§AC.4).
- **It does not cover the website chat, e-mail drafts, voice notes or media.**
  - The website chat must *"never appear to"* see an account (`R/lib/DishNetAiBrain.php:615-617`).
  - Those paths are unchanged (E9 stands).
- **South Sudan is untouched** by AC.
- **It does not migrate the support and accounts numbers to the `BrainContext` contract.** That is B3.5 (`R/lib/BrainContext.php:355-376`).
  - AC removes their legacy money and service sections while it is on (AC-D16).
  - It adds one key to the contract for sales lines (AC-D20).

---

## AC.3 What exists today (measured, read only)

### AC.3.1 Identity: how a number becomes a client

**`DishNetTools::identifyCustomerByPhone()`** runs once per turn (`W:568-581`; `R/lib/DishNetTools.php:67-139`).
1. It reads `client_search_index` first. Each row holds **one phone per client**: the first contact's `phone`, else that contact's `phones[0]`, else the client-level `phone` or `mobile` (`R/cron_sync.php:467-477`; `R/lib/ClientSearchIndex.php:74-82`).
2. It asks uCRM **only when the index matched nobody** (`:89-110`): `clients?phone=`, then `clients?search=`, with `limit=10`, comparing `contacts[].phone` only.

**The comparison** is `CustomerIdentity::same` (`R/lib/CustomerIdentity.php:105-117`):
- the last nine digits must be equal;
- the country codes must agree when both numbers state one.

**The outcomes:**
- **Several clients:** `ambiguous`. The assistant reveals nothing (`R/lib/DishNetAiBrain.php:1687-1690`), and nothing is sent proactively (`W:602-615`).
- **None:** `no_match`.
- **uCRM failing:** `CrmApiClient` returns null on a network or HTTP failure, without throwing (`R/lib/CrmApiClient.php:486-488`). This has two outcomes (`docs/81:3345-3347`):
  - **The index matched nobody:** the fallback reads the null as an empty answer, and the turn is `no_match`.
  - **The index matched one client:** the turn **is identified**, from the thin index row. The full-record re-read fails silently and keeps that row (`R/lib/DishNetTools.php:127-136`).
  - No timeouts are set, so each uCRM request may take up to 30 s.

**The gap this design must close.**
- Suppose a number is client A's first contact and client B's second contact. The index finds A, so uCRM is never asked, and the turn is **identified as A, not ambiguous** (`R/lib/DishNetTools.php:90, 598-604`).
- The fallback also skips the client-level phones and contacts' `mobile`.
- `CustomerIdentity::resolve()` reads five keys (`R/lib/CustomerIdentity.php:197-212`), but it serves only the older auto-reply path. Neither it nor `phonesOf` reads `contacts[].phones[]`, which the index does read.

**What is never read back into identity:**
- a staff-made link on the conversation. Identity is resolved fresh from the phone every turn (`W:696-700`);
- a name or account number the customer types.

### AC.3.2 What the model sees about a known customer

| Number | In the prompt today | Evidence |
|---|---|---|
| Sales lines | Name; "Prospect" or "Existing customer"; has a live service, yes or no. **No money**, by contract. The label comes from `is_lead`, which folds in `clientType` 1, so some paying clients read "Prospect" | `W:628-651, 770-796`; `R/lib/BrainContext.php:66-69, 116-136`; F-D, `docs/81:3350` |
| Support | Name and status, plus `THEIR SERVICES: <plan> — status <n>, active until <date>`. No money | `W:653-660`; `R/lib/DishNetAiBrain.php:1941-1954` |
| Accounts | `ACCOUNT:` the balance, with positive read as owed, **which is backwards** (F-AC1); **one** invoice; **one** last payment. Each read is `limit=1` with no order. No currency | `W:677-687` (live `W:644-651`); `R/lib/DishNetTools.php:293-318, 684-711`; `R/lib/DishNetAiBrain.php:1965-1987` |

**Where existing customers actually write** (`docs/81:3860-3868`, `:3896`):
- **Support:** 0 to 79 inbound messages a day in chats linked to a uCRM client, mostly 40 to 80 a day, between 19 Nov and 2 Dec. The 21 Nov to 5 Dec reading found 0 to 79 again.
  - "Linked" means linked to a uCRM client today. Not every linked client has a live service.
- **Accounts:** **none at all in 14 days**, in both readings. It has not been read since 5 Dec. This is the only number with money in its prompt.

**No number tells the model:**
- the total pending;
- every unpaid invoice;
- what the customer pays a month;
- why a service is paused;
- what resumes it.

### AC.3.3 The controlled tool layer, built and unused by the in-process assistant

`CustomerDataTools` holds the architecture `BrainContext` chose: account facts *"are answered on demand by the controlled tool layer, never injected because they exist"* (`R/lib/BrainContext.php:49-52`).
- **Five brain tools:** balance, plan, service status, latest invoice and last payment (`R/lib/CustomerDataTools.php:180-183`).
- **The customer id comes only from the server.**
- **The in-process assistant does not use it.** *"The worker has no live instance today"* (`W:821-823`).
- **The older auto-reply path does use it, if its switches are on** (`R/lib/ClaudeWaClient.php:161-237`). That path runs with `wa_bot_enabled` or `wa_auto_reply_enabled`, and on accounts also needs `wa_accounts_autoreply_enabled` (`R/lib/WaMessageProcessor.php:123-128`). Those switches have never been read (N-AC16).
- **The off-by-default shadow compare** also calls it, and only writes logs (`W:849`).

**Its defects for this use:**
- **In the gateway, `UcrmCustomerDataGateway`:**
  - The invoice read has no status filter and no order (`:83`).
  - It marks the client "Suspended" whenever `isActive` is false (`:44-45`). `isActive` was measured false for 92 of 93 clients, including clients with an active service (`docs/39:134-138`). See F-AC10.
  - It computes `due` as total minus `amountPaid`, not as uCRM's `amountToPay` (`:121`).
- **In `CustomerDataTools` itself:**
  - It reads service code 4 as "blocked" (`SERVICE_STATUS`, `:335-338`).
  - `get_my_balance` reads positive as owed (`:389`). That is backwards (F-AC1).

### AC.3.4 The guard

`ReplyPrivacyGuard` replaces a whole reply whose amounts or identifiers are not permitted. The customer then gets `SAFE_FALLBACK`, and the turn hands over (`R/lib/ReplyPrivacyGuard.php:31-52, 247-249`; `W:1028-1033`).

**Three measured blind spots matter here:**
1. **Many amounts are not read at all.**
   - It reads an amount with a thousands group (`SEPARATED_AMOUNT`, `:103`).
   - It reads 5 or more plain digits only when `ai_hardware_expert` is on (`PLAIN_AMOUNT`, `:112`; `:129-132`).
   - So any amount written without separators and under 5 digits is never read.
   - With the expert switch off, no amount written without separators is read, whatever its size.
2. **Every word the customer typed is permitted** (`W:1339-1347`). A figure the customer suggests can be repeated back as ours.
3. **Raw records are permitted wholesale.**
   - On support and accounts, the permitted set walks the legacy `customer`, `services` and `account` arrays whole, `_raw` included (`W:1231-1233`). So every scalar of the full uCRM records is permitted, even values the prompt never showed.
   - The quoted floor also permits the balance's size (`W:2445`).

### AC.3.5 Three contradictions in the code; the first is already settled by a reading

1. **The sign of `accountBalance`: SETTLED for the owing case. Negative means owes.**
   - Read-only, on the live Uganda install, on 26 Sep, the journey audit read uCRM live through the plugin's own client. Its script prints `accountOutstanding` and `accountBalance` (`scripts/journey-audit.sh:354-355`).
   - The client it followed had one unpaid invoice and no payment:
     - its `accountBalance` was **negative**, equal in size to that invoice;
     - its `accountOutstanding` was the same amount, **positive**.
     - Recorded in root `docs/37` §B (`:59`) and §I (`:486`), `docs/38:363` and `docs/39:72`.
   - So the eight live readers that treat positive as owed are backwards. Review 2 found the sixth, the staff collect-payment screen; Review 3 found the seventh and eighth, in the staff support app. The ten or more that treat negative as owed are right. Every reader is listed in F-AC1 (§AC.16).
   - The reading is Uganda's only. South Sudan's sign is read by N-AC18 (§AC.14).
   - **N-AC1 no longer decides the direction.** It completes the picture: the credit case, whether `accountCredit` exists, and the counts.
2. **Invoice status numbers.** There are two candidate maps:
   - **0 to 4:** 0 draft, 1 unpaid, 2 partly paid, 3 paid, 4 void (`R/includes/api/api_crm_misc.php:1802-1805`, and every unpaid reader);
   - **1 to 6:** 1 draft … 6 overdue (`R/lib/CustomerAccountService.php:206-216`).
   - **Partial evidence for 0 to 4:** on 26 Sep an unpaid, numbered invoice, with nothing paid on it, read status 1 (`docs/39:71`). That fits 0 to 4, and under 1 to 6 it would be a draft (F-AC2).
   - N-AC2 confirms the other codes.
3. **Service status labels.**
   - Production shows codes 1 and 2 only. **Code 3 has never been observed** (readings of 3, 5 and 20 Dec; `wip/build-5.18.109/owner-decisions.md`, 20 Dec).
   - Four maps in the code disagree (F-B, `docs/81:3370`). N-AC4 settles which holds.

### AC.3.6 What "reactivate" means in this business, as far as the repository shows

- **Uganda's published terms:** monthly plans are billed in advance. *"If a month is not paid, the service pauses automatically at the end of the paid period and resumes when your payment is applied … There is no reconnection fee"* (`R/profiles/uganda.json`, `terms_text.billing`). `legal.fees` is null.
- **The pause WhatsApp** (`R/webhook.php:1996-2018`; `docs/46:148-152`). It is sent from the accounts number, in one of two wordings:
  - **prepaid wording** (`:1996-2006`), when reminders apply and `billing_model` is prepaid (`:1990`): a pay link, *"Nothing is cancelled"*, *"no reconnection fee"*, and *"Already paid? Reply …"*;
  - **otherwise** (`:2007-2018`): a *"Service Suspended"* text with a pay link, which says service is restored *"automatically within minutes"* of payment.
  - **Neither carries an amount.**
- **The pause e-mail** names an *"Amount to resume"* (`R/lib/CustomerEmails.php:416-456`, sent by `whCustomerEmail`, `R/webhook.php:2028-2036`).
  - That amount comes from `whUnpaidInvoiceFacts` (`R/webhook.php:500-523`). It is the sum of `amountToPay` over the unpaid invoices: statuses 1 and 2, `limit=10`. When none can be read, it is the client's outstanding figure.
  - That function's docblock says the fallback *"is what WhatsApp prints"*. That is stale (F-AC9).
  - The e-mail goes to the client's billing e-mail contact, under the e-mail dispatcher's own switch.
- **The dunning comment:** *"Uganda is PREPAID … no reconnection fee applies"* (`R/lib/OverdueDunningHelpers.php:42-45`).
- **The catalogue** names no reconnection or late-fee product (`R/lib/FeeProducts.php:1-40`).
- **Never read on the server:**
  - `billing_model`'s value on Uganda;
  - uCRM's own suspension, late-fee and automatic-reactivation settings;
  - whether any invoice line is a reconnection fee (`docs/45:251`; `docs/74:538`).
- **South Sudan differs:** its profile has a late fee and a fixed reconnection fee (`R/profiles/south-sudan.json:81-84`). That is one reason AC is Uganda only.

---

## AC.4 How Part AC meets the other parts

### AC.4.1 Part by part

| Part | What it is | With AC | Owner re-decides? |
|---|---|---|---|
| **E** (5.18.109, off) | An existing customer gets one fixed sentence, then staff. Scope `all`; a 12-hour window; an alert (`docs/81` §Y) | **Retired (AC-O1 (b), 27 Dec).** The assistant answers existing customers on every topic. From the AC release, `existing_customer_enabled` is refused on (AC-D22); until then it stays off (AC-O2 (a), answered 31 Dec). E2's definition of an existing customer is AC's own. E3, E4 and E9 stand. E10's routing carries over to AC's alert (AC-O9). E1, E5, E6, E7 and E8 retire with the fixed reply | E1: decided (AC-O1 (b)). O-4's printed order: re-decided by AC-O2 (a), 31 Dec |
| **U** (5.18.109, off) | The customer's standing from uCRM's own `isLead`, not `clientType` (`R/lib/CustomerStanding.php:41-66`) | **Required.** AC serves standing `existing` only. On sales and support it reuses U's strict services read and status words. On the accounts line, where U reads no services, AC makes its own strict read (AC-D19). AC cannot be switched on while U is off (§AC.12) | U2 ("U together with E", `docs/81:4647`) is re-decided by AC-O2 (a), answered 31 Dec: U alone |
| **V** (5.18.109, off) | Win-back for ended services | **Unchanged.** AC never gives account answers to ended-only clients. Reconnecting an ended service is a new service: a sale, with the former posture's hand-over (`R/lib/DishNetAiBrain.php:239-244`) | No |
| **X** (live) | `wa_no_ai`: numbers the assistant never answers | **Unchanged, and ahead of AC.** A listed number gets nothing from AC (`W:255-259`). Before it run only the event-type and required-field checks (`W:218-240`), the burst-carried check (`W:244-246`) and the colleague's-number check (`W:250-253`) | No |
| **XT** (designed, not built) | uCRM's "No Auto Reply" tag holds a client's numbers | **AC ships after XT (AC-O12, recommended).** AC never treats the tag in its own client read as the hold: that is option A′, rejected in `docs/78:208-216` | Re-attest O-TAG at the switch-on |
| **QP** (`docs/79`, decided 19 Dec, built after 5.18.109) | After a YES, uCRM's quotation PDF. Its decision *"Pay page only"* points the PDF to the website's pay page | **Borrows a core, and drops the rest.** ID-A borrows the core of QP-D5's "usable client": exactly one client, uCRM answered, the quoting organization, its first contact phone is this number (`docs/79:172-177, 273`). It drops QP-D5's name confirmation and its KYC and real-name conditions (§AC.5.1 says why). AC also links the same pay page, read by the configured-key rule (§AC.7.3) | No |
| **Q/QF** (live) | The model writes a marker; code places the block; the guard sums | **The pattern AC copies.** `<<ACCOUNT>>` and `<<QUOTATION>>` never go in one reply (AC-D9). An existing customer asking for an extra line or an upgrade is still a normal sale (AC-O8) | No |
| **K** (live) | **Only while the customer holds a live quotation** (`quotedRules` returns nothing otherwise, `R/lib/DishNetAiBrain.php:740-744`): *"Never state a price, a total or a monthly figure"*, except the accounts number's ACCOUNT values (`:745-762`) | **The exception goes with AC on,** because there is no ACCOUNT section. The rule itself stays while a quotation is live. On an AC turn, its *"how much"* pointer gives way to `<<ACCOUNT>>` for what the customer owes (§AC.4.4). Its floor still judges the final reply, block included, and excuses exactly the block's own figures (AC-D24) | No (it narrows the model's authority) |
| The accounts number's ACCOUNT block (live) | Balance (read backwards, F-AC1), one invoice and one payment in the prompt | **Never built with AC on,** on any Uganda turn (AC-D16). With AC off it is as live, after F-AC1's fix | See F-AC1 |
| Support's THEIR SERVICES (live) | Plan, status code, *"active until"* | **Never built with AC on** (AC-D16). Plan and state are account content, shown only by the block on an AC turn | No (AC-O3 follows) |
| The prompt lines that contradict an AC turn (live) | Sales role, sales service mode, support's "point them to accounts", the accounts role | **Lifted on AC turns**, each listed with what replaces it (§AC.4.4) | No |
| `BrainContext` (sales lines) | The contract keeps `customer.name`, `is_lead`, `has_service` and `standing`. NEVER_PRESENT lists `account` and `services` (`R/lib/BrainContext.php:66-69, 116-136`) | **One new, narrow key, `account_shape`** (AC-D20). AC-O7 (b) is the alternative with no contract change | AC-O7 |
| `CustomerDataTools` (built, unused here) | The controlled tool layer | **Its rule is kept, its gateway is not** (AC-D3). The customer id comes from the server only, and no method takes an id | No |
| The older auto-reply path (live, if switched on) | `WaAutoReplyService` and `ClaudeWaClient`; balance replies through `CustomerDataTools` and `accountsBalance` | **AC is refused on while it can run** (§AC.4.5, AC-D23). F-AC1's fix covers its two balance readers | No |
| Invoice notices, reminders, receipts, the pause WhatsApp and the pause e-mail (live) | The plugin's own senders, mostly from the accounts number | **Unchanged.** On WhatsApp: one invoice's amount per notice or reminder, one payment's amount per receipt, and no amount in the pause message. The pause e-mail names the "Amount to resume" (§AC.6.2) | No |

### AC.4.2 What AC-O1 (b) changes, plainly, and the risks it brings

**The record.**
- **28 Nov.** The owner asked for the assistant to stop replying to existing customers. The decisions (`docs/81` §Y.1, `:3326-3329`):
  - **E1:** *"One fixed short reply … then staff take over. Not silence, and not the assistant."*
  - **E6** (3 Dec): this applies on support too, because existing customers write there.
- **O-4** (20 Dec) prints Part E and Part U to go on together, next.
- **27 Dec.** The owner asked for the assistant to answer existing customers *"like a mature after-sales support or account team"*. Asked to choose (AC-O1), the owner answered **(b), "AI answers everything"**: on any topic, faults and complaints included. What binds the company remains a hand-over.

**What (b) changes against the 28 Nov decision.**
- **The 28 Nov request is withdrawn for Uganda.**
  - Existing customers get the assistant on every topic.
  - Part E's fixed reply is retired: its switch is refused on from the AC release (AC-D22), and until then it stays
    off (AC-O2 (a), answered 31 Dec).
- **What retires with the fixed reply:** E1, E5 (the text), E6 (the scope), E7 (the window and its cooldown) and E8 (the quotation owner's copy).
- **What stands:**
  - E2: who counts as an existing customer, which is AC's own definition;
  - E3: follow-ups, invoices and reminders are unchanged;
  - E4: when uCRM cannot be read, the assistant answers as normal;
  - E9: voice notes and media follow today's paths;
  - E10: alerts are routed by the line's hand-over setting. AC's alert follows it under AC-O9 (a), recommended, except a complaint about a member of staff (§AC.10.2).

**What (b) changes against today's live behaviour.**
- **For faults, complaints and plan questions, little changes.**
  - 5.18.108 has no Part E, so the assistant answers existing customers on these today, under each line's rules.
  - What draft 1 called "Part E's path" for these was never live.
  - **One regression, stated** (Review 2, AC2-R8). With AC on, THEIR SERVICES leaves every Uganda support turn (AC-D16). Today it shows the service's state, as words with Part U on, and support's role says a suspended service *"is a billing matter, not a fault"* (`R/lib/DishNetAiBrain.php:1945-1950, 1212-1213`). On a turn that is not an AC turn the prompt carries no state, so a paused customer would be troubleshot as a fault. Those turns are: a number that is not the billing number, a shared number, a VIP client, another organization, a failed read, or a voice note.
  - **How it is met.** On such a turn the one-line form's posture says: for a fault, follow this number's fault rules and hand over; say nothing about the account. The model is not told the state, so AC-O3 holds. The hand-over goes through AC's own (AC-D21), and its staff alert adds *"The account shows a paused service."*, for staff only (§AC.10.2). Each has a case (AC-M4, AC-M5).
- **For account questions, three things change:**
  - the block, where the identity rule holds;
  - a colleague everywhere else;
  - the legacy money and service sections leave the prompt (AC-D16).
- **A new check reads the customer's words** (AC-D17). It hands over, whatever the model wrote, what binds the company. *"Another person's account"* is caught in words only in its plainest forms (the class `identity`); beyond them it rests on the model (§AC.17). A plain complaint word only alerts staff: no hand-over, and no hold.

**The new risks, and how the design meets them.**

| Risk | Where it comes from | How the design meets it |
|---|---|---|
| **Fault triage by the assistant**: wrong advice; a restoration time or a technician visit promised; a paused service troubleshot as if it were a fault | Under (b) the assistant keeps faults, which Part E would have sent to staff unread. Uganda has no line-status data (the worker's support branch, `W:653-675`) | **Each line's live fault rules are kept, not widened.** Support works through the basics once, then hands over for a technician, and never promises a restoration time or a visit slot (`R/lib/DishNetAiBrain.php:1199-1211`). Sales lines acknowledge, ask at most one question and hand over (`:264-268`). **On an AC turn, the section says when a service is paused.** So *"my internet is down"* from a paused customer gets the account answer, not router steps (§AC.7.1, posture 3). Until a real pause is seen (N-AC4, N-AC15), that improvement is unproven. On any other turn, see the regression above |
| **Complaint handling**: arguing, admitting fault, offering compensation, a credit or a discount | Under (b) the assistant keeps complaints, which Part E would have sent to staff unread. The owner's list of what binds the company does not include a complaint (`wip/design-account-answer/owner-decisions.md:10`) | **The assistant handles a complaint itself:** it takes it seriously, asks what happened, and keeps to the line's rules (posture 4). It never agrees that DishNet is at fault, never disputes it, and never offers anything (§AC.9, items 2 and 14). **AC-D17's check** hands over, whatever the model wrote, when the words ask for money back, compensation or a credit, or name a lawyer, the police, a regulator or fraud. A plain complaint word only alerts staff: no hand-over and no hold |
| **Plan questions answered from the price list instead of the customer's own price** | The model has PLANS on sales lines, and on support with `ai_sales_on_all_numbers` | **The posture forbids answering *"what do I pay"* from PLANS** (posture 2). The monthly price appears only in the block, and only under AC-O11 (a). On an AC turn the guard permits only catalogue prices (AC-D8), so a typed or remembered figure cannot pass. Code cannot tell a catalogue price stated as "your price" from a correct one; that is a stated limit (§AC.17) |
| **A customer who wanted a person gets the assistant** | Part E guaranteed staff for every existing customer | `asksForHuman` hands over, as today (`R/lib/DishNetAiBrain.php:2269-2276`). Every hand-over marks the chat and alerts staff with a reason (§AC.10) |
| **Staff no longer see every existing customer's message as "Needs Reply"** | Part E marked every one | **This is the change the owner chose.** The Inbox still stores every message. Hand-overs are marked and alerted, each with its reason |
| **More turns are answered by the assistant on support**: 0 to 79 linked messages a day, mostly 40 to 80 | — | The same as live today. AC's own reads are counted in AC-D5: before the model, a live client read on every existing customer's turn on an AC line, whatever the topic; the invoice and payment reads only when the block is placed |
| **Money in the replayed history reaches the AI provider** | Stored AC blocks, and the plugin's notices where they share the turn's conversation, replay into the prompt (`W:683-731`; AC-D18 says which do) | **The replayed history is filtered** (AC-D18). Figures typed by the customer or by a colleague still reach the provider: a stated limit, and never permitted in the reply (AC-D8) |
| **A customer whose number is not the billing number asks about their account** | AC-O3 | They get the assistant on everything else, and a colleague for the account (§AC.4.4). They are never given another client's account |
| **An outage report**: the assistant denies an outage (*"there is no outage in your area"*), names one as ours, or misstates the outage-credit rule | Uganda has no line data, and nothing groups many customers reporting at once, which staff saw under Part E. Uganda's published terms carry an outage-credit rule (`wip/design-account-answer/research-rules.md` M-21) | **Never confirm or deny an outage** (§AC.9, item 14). A report that the area or the neighbours are down, or a request for outage credit, hands over at once (AC-D17, class `outage`). The outage-credit rule is given only as the operator's own text, verbatim |
| **A visit or a date asked for** | Today only the model keeps support's *"never promise … a technician visit slot"* (`R/lib/DishNetAiBrain.php:1211`) | A request for a technician, a visit or a date hands over at once (AC-D17, class `visit`) |
| **A complaint about a member of staff** | AC-O9 routes the alert by the line's hand-over setting, so the line's salesperson may be told of a complaint about them | AC-D17, class `staff`. Its alert goes to the central desk only, never to the line's owner, whatever AC-O9 says (§AC.10.2) |
| **A threat to leave**: *"I will switch provider"*, *"stop my service"* | Draft 2's words held only *"cancel my"*, *"terminate"* and *"close my account"*, and posture 5 said only *"to cancel"* | AC-D17's class `cancellation` gains leave and switch words, and posture 5 names them. The assistant never offers anything to keep the customer (§AC.9, item 2) |

### AC.4.3 The order in a turn (Uganda; AC on)

The order is 5.18.109's D-2 (`docs/81` §R.0), with AC's steps added:

1. **The event-type and required-field checks, the burst-carried check, then a colleague's number** (`W:218-240, 244-246, 250-253`).
2. **Part X's hold**, and Part XT's once built (`W:255-259`); **then DishNet's own numbers, Part E's own-claim look-up (`W:274-275`), the reply route, and the human pause** (`W:261-305`).
3. **Typing.**
4. **`buildContext`.** **Only `account_answer_enabled` decides which prompt is built** (Review 3, design-AC3-C1). With it on, on Uganda, every turn is built as below:
   - **The dependencies of §AC.12.1 and the settings of §AC.4.5 are re-checked here on every turn.** If one fails, AC is **degraded** for the turn, never off (AC-D23). AC-D16's removals and AC-D18's filter still apply, the hold is still read and armed, and AC-D17 still runs, but no turn is an AC turn. Every identified client whose standing is `existing`, or cannot be read, gets the one-line form *"unavailable right now"*, and account questions go to a colleague. One staff alert names the failing setting. Only switching `account_answer_enabled` off brings the legacy sections back (§AC.12.2, Rollback).
   - **sales and support:** Part U's strict services read, as 5.18.109 builds it, and the standing from it;
   - **accounts:** **AC's own strict services read**, `liveServices($id, true)` with Part E's bounds, in place of `getAccount`, and the standing from it (AC-D19);
   - **no legacy money or service section** on support and accounts, and **no `customer.balance`, `customer._raw` or `services` in the context** (AC-D16);
   - **the replayed history, filtered** (AC-D18).
5. **The voice re-check.**
6. **Part E's check, which never fires,** because its switch is refused on while AC exists (AC-D22).
7. **U's recompute, unchanged.** It changes nothing once the standing is known.
8. **AC's eligibility.**
   - **First, on every turn whose identity names one client, whatever the standing** (Review 3, design-AC3-C7):
     - `PaymentClaim::claim()` and AC-D17's check run on the customer's message. A hit arms that client's hold, keyed on its client id. Where the standing is neither `existing` nor `unknown`, a hit only arms the hold, and the turn is otherwise as today;
     - the client's hold is read, whatever line the message came on. A hold store that cannot be read makes the turn not an AC turn, and an arm that cannot be written counts as held (AC-D10);
     - while a payment-claim reason stands, the last-payment read runs here, before the section is built, and the reason is lifted or kept (AC-D10, AC-D5). So the section and the block agree.
   - **A turn is an AC turn only when all of these hold:**
     - the switch is on, AC is not degraded (step 4), and the number's role is in `account_answer_lines`;
     - the standing is `existing`;
     - the turn is typed, not a voice transcript (E9);
     - the identity rule of §AC.5 matches, its live client read included;
     - the client is not VIP (AC-O10);
     - the reads made before the model are complete: the live client read, the services read, and the last-payment read while a payment-claim reason stands (AC-D5). The invoice read, and the last-payment read where it has not run already, run only after the model places `<<ACCOUNT>>` (step 11).
   - **A hold does not stop an AC turn.** It changes what the block shows.
   - **The outcome is one of three:**
     - **an AC turn;**
     - **an identified client whose standing is `existing`, or `unknown` because a services read failed, on a turn that is not an AC turn** (Review 3, design-AC3-C8). The section's one-line form: *"not available for this chat"*, or *"unavailable right now"* when only AC's own reads failed or AC is degraded. Account questions go to a colleague through AC's hand-over (AC-D21);
     - **anyone else.** Nothing new.
9. **QF's YES and payment check, unchanged.** A payment hit on any turn whose identity names one client, whatever the standing, also arms that client's payment-claim reason (AC-D10).
10. **The model.** It gets the line's ordinary prompt, with the lines §AC.4.4 lifts on an AC turn, plus the AC section (§AC.7.1).
11. **The reply,** handled by these rules. They are not exclusive branches: where two apply, both do, except that rule 1 places no block, whatever rules 2 and 3 say (Review 3, design-AC3-C11):
    1. **The model's `<<ESCALATE …>>`, `asksForHuman`, a payment claim, or an AC-D17 class that arms a hold:** no block is placed, and the turn goes through AC's hand-over with the reason's class (§AC.10).
    2. **`<<ACCOUNT>>` on an AC turn whose hold forbids the block** (any reason but a payment claim): the marker is removed, the rest is checked as usual, and the turn hands over with class `account`.
    3. **`<<ACCOUNT>>` otherwise on an AC turn:** the reads run, then the block is rendered and checked (§AC.7.4, §AC.7.5), then sent. Under a payment-claim reason the money lines are the hold's line. A refusal hands the turn over (AC-D4).
    4. **An AC-D17 class that arms no hold:** `staff`, `outage` and `visit` also hand the turn over after rule 3, and the alert says the summary was sent (§AC.10.2). `complaint` only alerts staff (AC-D21's alert-only form).
    5. **`<<ACCOUNT>>` on a turn that is not an AC turn:** the marker is removed, the rest is checked as usual, and the turn hands over: *"asked about their account; no account answer was possible here"*.
    6. **Every reply, before it is sent:** the ordinary guard on the model's own text, plus AC's amount rules on an AC turn, before any block is appended (§AC.7.5); then, where a quotation is live, Part K's floor on the final text, block included (AC-D24).

**Why the model routes, not code.**
- *"Is this an account question?"* is a language judgement. A keyword list would either miss *"am I still on?"* or catch *"can I pay for a second kit?"*.
- The model's choice is bounded. It can only place a block that code renders, or hand over.
- Code checks only words that must always reach a person (AC-D17). A false hit there costs one hand-over, and a hold for the classes that arm one, never a disclosure. A binding request that uses none of the words rests on the model (§AC.17).

### AC.4.4 What each existing customer gets, and which prompt lines an AC turn lifts

**Who gets what, with AC on (Uganda).**

| The turn | Account questions | Faults, complaints, plan and other questions |
|---|---|---|
| **An AC turn** | The block (money lines as the switches allow), or a hand-over | The assistant, under the line's own rules and AC's posture (§AC.7.1) |
| **An identified existing customer, or one whose standing could not be read, not an AC turn.** Examples: a number that is not the billing number, a number shared under any key, a VIP client, another organization, an account read that failed, a services read that failed (standing `unknown`), a voice note, a turn on which AC is degraded | A hand-over. The model's one sentence, or the unavailable text when AC's read failed | The assistant, under the line's own rules. The prompt has no plan name, state or figure from uCRM (AC-D16). A fault is handed over after the line's own checks, and staff are told when the service shows paused (§AC.4.2) |
| **Not identified, ambiguous, a prospect or a former customer** | As today: the prospect rule (`R/lib/DishNetAiBrain.php:538-540`), *"reveal nothing"* (`:1687-1690`), or the former posture (`:239-244`) | As today |

**The prompt lines an AC turn lifts.** Each lift is tested. With AC off, every prompt is byte for byte as today.
- **The sales role** (`R/lib/DishNetAiBrain.php:1185-1187`):
  - The text: *"You cannot see billing details. For billing or account questions, take the customer's name and what they need, then hand over to the team — never send them to a different number."*
  - **On an AC turn its first two clauses go,** because account questions are answered by the block.
  - *"Never send them to a different number"* stays.
- **The sales service mode** (`:264-268`):
  - The text: *"If they report any problem (slow, down, offline, billing), acknowledge it, ask at most one clarifying question, and ESCALATE in the same reply."*
  - **On an AC turn "billing" leaves that list.** Faults stay exactly as written.
- **Support** (`:1212-1213`):
  - The text: *"If SERVICES shows the service is suspended or expired, that is a billing matter, not a fault — say so kindly and point them to accounts."*
  - With AC on, SERVICES is never in the prompt, so this line cannot fire. On an AC turn, posture 3 replaces it: a paused service is shown, not troubleshot.
  - **Nothing points a customer to the accounts number any more** (F-AC8 closes with AC on).
- **The accounts role** (`:1189-1198`).
  - With AC on, no ACCOUNT section is ever present.
  - **On an accounts turn that carries the AC section, or its one-line form,** these lines are replaced by one line pointing to that section:
    - *"Only discuss the account in the DATA section …"*;
    - *"If there is no ACCOUNT section, you have not identified them …"*;
    - *"State amounts exactly as given …"*;
    - *"… confirm what is currently owed"*.
  - *"Do not confirm or deny anything about any account"* stays.
  - *"Disputes, refunds and payments the customer says they already made: hand over"* stays.
  - **Every other accounts turn keeps today's lines**: not identified, ambiguous, a prospect or a former customer. That includes *"If there is no ACCOUNT section … Ask for their name or account number"* (`:1193-1194`). Without it these callers would get a line pointing to a section that is not there: the prospect rule reaches the accounts line only with `ai_sales_on_all_numbers` (`:489-491`). Each has a case (AC-M4).
- **Part K, only while a quotation is live** (`:740-762`).
  - Its ACCOUNT exception never applies with AC on, and its rule stays.
  - **On an AC turn, its *"how much"* pointer gives way to `<<ACCOUNT>>`** for what the customer owes (`:749-750`). Its *"No other instruction … lifts this"* line names that one exception (`:756-758`). Its *"state no price, total or monthly figure"* stays: the model types no figure, and code places the block.
  - **Its floor still judges the final reply, block included** (`W:1089-1092`; `R/lib/QuotedFloor.php:8-12`). Today it excuses account figures only on the accounts number with an ACCOUNT section (`R/lib/QuotedFloor.php:36-38`; `W:2439-2448`), and with AC on that section never exists. So the floor would replace every block with money lines by the quotation reply text. AC-D24 makes it excuse exactly the block's own figures.
  - A lifted-line case with a live quotation is required, with money on, where the block is sent (AC-M4). A weakened copy that leaves the floor's input unchanged fails it.
- **Unchanged:**
  - absolute rules 1 to 8;
  - the prospect rule (`:538-540`);
  - the ambiguous-number line (`:1687-1690`);
  - the website chat's rule (`:615-617`).

### AC.4.5 Other paths to account content (Review 2, AC2-R2)

AC-O3 must hold on every path that can give a customer their account, not only on AC's turn. Five paths outside it reach account content without the billing-number rule.

| Path | What it gives, and to whom | Evidence | With AC |
|---|---|---|---|
| The older auto-reply path | A balance, with F-AC1's sign, and plans, to whatever `CustomerIdentity::resolve` matches | `R/lib/WaMessageProcessor.php:123-128`; `R/lib/WaAutoReplyService.php:532-560, 665-671` | Refused while `wa_bot_enabled`, `wa_auto_reply_enabled` or `wa_accounts_autoreply_enabled` is on |
| `ai_tools.php`'s `customer`, `services`, `account` and `invoices` | The client record (the raw balance and the whole `_raw`, contacts included), plan and status, the account, and invoices, of any `client_id` the caller passes (F-AC4) | `R/ai_tools.php:112-130`; `R/lib/DishNetTools.php:141-152, 639-650` | Refused while `ai_tools_token` is set |
| The external brain | Every turn goes to `shopbot_ai_url`. Its contract has no AC section and no marker, so none of AC's posture, lifted lines or block applies | `W:896-903`; `R/lib/ShopBotPayload.php:57-82` | Refused while `shopbot_ai_url` is set |
| Loose phone matching | With `tools_legacy_phone_match` on, the turn identity uses an ends-with match | `R/lib/DishNetTools.php:74, 618-622` | Refused while it is on |
| `customer_context`, for the n8n bot | The plan, status and raw balance, matched on the last nine digits with `LIMIT 1`, so a shared number is never ambiguous | `R/includes/api/api_public.php:35-118` | **Not covered by AC-O3.** The webhook secret authorises it, and the webhooks need that secret, so no AC setting can refuse it. The plugin does not log its calls. AC-O16 asks the owner |

**AC-D23 (new) — AC is refused while another path can give account content.**
- `set_config` refuses `account_answer_enabled` on while any setting in the table holds, and refuses any of them on while AC is on (§AC.12.1).
- **Two screens write two of them outside `set_config`** (Review 3, design-AC3-C1, code-AC3-C7). `wa_toggle_bot`, admin only, writes `wa_bot_enabled` (`R/includes/api/api_whatsapp.php:181-187`). A save of the settings form that carries the WhatsApp bot fields rewrites `wa_bot_enabled` and `wa_accounts_autoreply_enabled` (`R/includes/post/post_admin.php:716-719`). **Both refuse to turn either setting on while AC is on,** with `set_config`'s message. Turning them off is accepted, so a save of the settings form that leaves both off goes through.
- **The worker re-checks them on every turn, and a failure fails toward a colleague, never toward disclosure on the worker's turn.** If one is found on after AC is on, by any route, AC is degraded for that turn, never off (§AC.4.3, step 4):
  - AC-D16 and AC-D18 stay in force: no ACCOUNT or THEIR SERVICES section, no `customer.balance`, `_raw` or `services` in the context, and the history stays filtered;
  - the hold is still read, and AC-D17 and `PaymentClaim` still arm it;
  - no turn is an AC turn. Every identified client whose standing is `existing`, or cannot be read, gets the one-line form *"unavailable right now"*, and account questions go to a colleague;
  - one staff alert names the setting, to the central desk, on the key `account:setting:<key>` with the generic 30-minute cooldown. The log code is `ac:degraded:<key>`.
- **The degraded turn covers the worker only.** Once `wa_bot_enabled`, `wa_auto_reply_enabled` or `wa_accounts_autoreply_enabled` is on, the older auto-reply path answers by itself, with its own balance reply (§AC.4.5), whatever the worker does. That is why `set_config` and the two screens refuse them.
- **Only switching `account_answer_enabled` off brings the legacy sections back** (§AC.12.2, Rollback).
- **Cases are required** (AC-M4, AC-M5): `wa_toggle_bot` and the settings form each refuse to turn the setting on while AC is on; and `wa_bot_enabled` written straight into the config while AC is on puts no ACCOUNT section in the prompt, and no money lines before a held client.
- **Rules (2) and (3) of ID-A compare with `CustomerIdentity::same`** (`R/lib/CustomerIdentity.php:105-117`), never the legacy ends-with match. A weakened copy that uses the legacy match fails a case (AC-M2).
- N-AC16 reads every one of these settings before the build.

---

## AC.5 The identity rule: when a number is "this client" (AC-O3: decided 27 Dec, the billing number only)

### AC.5.1 The options

| | Rule | For | Against |
|---|---|---|---|
| **ID-A (CHOSEN, AC-O3 (a)): the billing-number rule** | All of these hold: **(1)** today's turn identity names exactly one client. **(2)** **No other client holds the number under any phone key.** "Other client" means any client in any state: a client with a live service, a lead, an archived client, a client of another organization, or a lead the plugin itself created in uCRM. This follows AC-O3's words, *"only if no other client has it"*, and every doubt fails toward a colleague. It is read from AC's own table of every phone of every client (AC-D6), and also from a live `clients?search=` if N-AC5 shows that uCRM's search covers contact phones. Once N-AC5 and N-AC6 are extended (§AC.14: the built readings do neither yet), N-AC5 reports the shared numbers by the other holder's kind, and N-AC6 which kinds the sync carries, so the cost is known before the build. Rules (2) and (3) compare with `CustomerIdentity::same` (AC-D23). **(3)** A live read of that client shows the number **as its billing number**: the number both of the plugin's WhatsApp senders choose (Names). Where they choose differently, the client is not matched. **(4)** The client is in the quoting organization (AC-O14 (a), recommended), not archived, and not a lead (`isLead` false). **(5)** U's standing is `existing` | The block goes only to the number that already receives this client's invoice notices, reminders and receipts on WhatsApp. It shows more than those messages do (§AC.6.2). It closes §AC.3.1's gap. It borrows QP-D5's core: one client, uCRM answered, the quoting organization, the first contact phone | A customer writing from a second phone, or from a family member's, gets a colleague for their account |
| ID-B: today's turn identity | Exactly one client by the index or the fallback, as the accounts number uses today | No new reads | A number on A's first contact and B's second contact discloses A's account, confidently (`R/lib/DishNetTools.php:598-604`) |
| ID-C: a staff-confirmed link | A colleague confirms once, in the Inbox, that this chat is this client. AC answers only while the turn's identity equals the confirmed link | The strongest provenance (*"stored once, with provenance"*). About forty clients hold a live service, so it is feasible | A colleague's step for every customer before the first answer. A reassigned number still matches. It needs a confirm and un-confirm screen |

**Why ID-A drops QP-D5's name confirmation and its other conditions** (`docs/79:172-177, 273`).
- **AC-D7 rejects typed names as an identity input.**
- **Confirming a name would show the account holder's name** to whoever holds the phone.
- **QP's purpose is different:** it attaches a quotation to a client, whereas AC discloses money.
- **The KYC and real-name conditions guard client creation,** which an existing client has already passed.
- **What replaces them:** the billing number, held by no other client.

**Failure direction.** Every doubt means **not matched**.
- A not-matched existing customer gets the assistant on everything but their account. Account questions are handed over.
- AC never answers for "the most likely" client (`R/lib/CustomerIdentity.php:37-40`; `R/lib/DishNetTools.php:60-62`).

### AC.5.2 Zero, one or several

| The number resolves to | The customer gets | Staff |
|---|---|---|
| No client | Today's prospect rule: *"Do not deny it; ask for the name or number on the account and ESCALATE"* (`R/lib/DishNetAiBrain.php:538-540`). A typed name or account number **never** unlocks anything (AC-D7) | The ordinary hand-over |
| Several clients by today's turn identity (ambiguous) | *"Reveal nothing"*: nothing is said about the number being shared, and no name or plan is given. Account questions are handed over; other questions are answered as today | The ordinary hand-over. No proactive contact (`R/lib/FollowUpPolicy.php:18-31`) |
| One client by today's turn identity, but another client holds the number in AC's phone table (rule (2)) | The one-line form. The assistant on everything else; AC's hand-over for account questions. Nothing is said about the number being shared. The turn identity is unchanged, so that client's name still reaches the model, and the chat is not marked ambiguous (AC-D6; §AC.17) | AC's alert: *"the number is on several records"* (§AC.10.1) |
| One client, but not its billing number (a second contact, a client-level phone only, a contact's `mobile` or `phones[]`, or the two senders disagreeing) | No block. The assistant on everything else; a hand-over for account questions | Told the reason: *"writes from a number that is not the account's billing number"* |
| One client, billing number, but a lead, archived, or no live service | No block. Former customers get Part U's former posture and Part V | As today |
| One client, billing number, a live service, but VIP or another organization | The one-line form. The assistant on everything else; AC's hand-over for account questions (§AC.4.4) | AC's alert, with the reason |
| One client, and all of ID-A holds | An AC turn | — |

**AC-D6 — AC's own phone table; the turn identity stays as it is.**
- **What it holds.** Every phone of every client:
  - the five keys `CustomerIdentity::phonesOf` reads (`R/lib/CustomerIdentity.php:197-212`);
  - **plus every `contacts[].phones[]` entry, always.** The turn's own index already reads `phones[0]` (`R/cron_sync.php:470-471`; `R/lib/ClientSearchIndex.php:76-78`), so a number held by another client only there would otherwise pass rule (2).
- **Who writes it.** It mirrors **every writer of `client_search_index`**, so the two cannot drift:
  - the sync (`R/cron_sync.php:467-502`), which the master run's delta also uses (`R/main.php:443-446`);
  - the webhook's two upserts (`R/webhook.php:928, 2482-2483`);
  - `ClientInvoiceCacheRefresher` (`R/lib/ClientInvoiceCacheRefresher.php:158-216`);
  - the shared rebuild (`R/includes/api_handlers.php:13-53`).
  - A test plants a client through each writer and finds it in both stores.
- **Why a separate table.** Widening `client_search_index` would change every turn's identity on both tenants. That fix is worth making, but as its own decision (F-AC6), not inside AC. AC reads its table only to prove that **no other** client holds the number.

**AC-D7 (amended) — no new identity input.** A name, account number or invoice number the customer types never identifies, verifies or unlocks anything (`R/lib/CustomerIdentity.php:42-44`), unless the owner chooses AC-O4 (b) on re-confirmation (§AC.19.2). That would be a new verification design, and AC-O4 (b) is the only place one is offered.

---

## AC.6 What a matched customer may be told (AC-O4: decided 27 Dec, amounts with no further check; re-confirmation open, §AC.19.2)

### AC.6.1 The tiers

| Tier | What | Source |
|---|---|---|
| T0: anyone | Nothing account-shaped. How to pay in general: the public payment facts, verbatim, as today (`docs/22:66-70`) | The prompt |
| T1: matched | Each live service's plan name and state, in words. Whether anything is to pay (yes or no). The pay page. The resume sentence (§AC.8) | The block |
| T2: money | What is to pay now, and each unpaid invoice (number, amount still to pay, due date). The amount that resumes a paused service. The last payment recorded (amount and date). Credit (AC-O6). The monthly price, if AC-O11 allows | The block's money lines |
| Never through the assistant | Paid invoices, and payment history beyond the last payment; kit serials; contact details, e-mail and address on file; documents; another client's anything; a figure not in the block | — (a colleague) |

With AC on, T1 is not shown on any other turn either. Support's THEIR SERVICES leaves the prompt (AC-D16).

### AC.6.2 The options, the answer, and the corrected rationale

**What the plugin already sends to the billing number on WhatsApp, unasked.** All of it comes from the accounts sender:
- **invoice notices:** one invoice's number, amount and due date (`R/lib/NotificationService.php:718`);
- **reminders:** one invoice's number and amount each, 7, 3 and 1 days before the due date. The overdue tiers are sent only when `billing_model` is not prepaid (`R/lib/InvoiceReminders.php:107-111, 117-160`);
- **receipts:** the amount of the payment just recorded (`R/lib/NotificationService.php:798`);
- **the pause WhatsApp:** a pay link, and **no amount**, in either of its two wordings (`R/webhook.php:1996-2018`). Its prepaid wording adds *"no reconnection fee"*.

**What goes elsewhere.** The pause e-mail names the *"Amount to resume"*. It goes to the client's billing e-mail contact, not to WhatsApp (§AC.3.6).

**What AC newly discloses.** On WhatsApp, on demand, all together: **the total owed, the full list of unpaid invoices, and the last payment.** The total and the resume figure have never been sent to this number.

**The correction (AC-CK4).**
- Draft 1 claimed that reminders, receipts and the pause message *"already send the same figures"*, so that option (a) *"protects nothing those messages do not already disclose"*. **That was wrong.**
- What remains true is narrower:
  - the number already receives each invoice's amount, one at a time, and each payment's;
  - a further check would add friction for every customer;
  - the residual risks are the reminders' own: a reassigned number, a shared handset, a SIM swap (`R/docs/UGANDA-AI-SECURITY-DATAFLOW-MAP.md:185-187`).
- **The owner answered AC-O4 (a) and AC-O5 (a) on draft 1's rationale. Both are asked again on the corrected one** (§AC.19.2). In plain words: no WhatsApp message today carries the total owed or the full list of unpaid invoices. The pause WhatsApp names no amount, only the pause e-mail names an amount to resume, and each reminder or notice carries one invoice. Each answer stands until the owner says otherwise.

**The options (AC-O4), kept as the record:**
- **(a) T1 and T2 for a matched customer, with no further check. CHOSEN 27 Dec (re-confirmation open, §AC.19.2).**
  - **What it adds:** an answer on demand rather than on a schedule, and the whole picture at once.
- **(b) T1 with the match; T2 only after the customer sends the number of one of their own invoices.**
  - Code would check it against that client's invoices, customer-scoped, so another client's invoice is *"not found"*, never *"not yours"* (`R/lib/CustomerDataTools.php:51-65`).
  - This stops a new holder of a reassigned number who has never received an invoice. But many customers will not have the number to hand, and they then wait for a colleague.
- **(c) T1 only; money always from a colleague.** This defeats most of the request.

**Whatever is chosen, the money lines are also bound by:**
- `account_answer_money`, off at first (§AC.12);
- the hold (§AC.10.3);
- the readings.

**What the readings must still settle.** The direction of the sign is already known for the owing case (§AC.3.5). **The money-line readings** are N-AC1's credit case, N-AC2, N-AC3, N-AC4 and N-AC11. Until they are recorded, and the maps are fixed in code, `account_answer_money` cannot be switched on (§AC.12).

---

## AC.7 The account block

### AC.7.1 What the model sees: the shape, never a figure from AC

**AC-D1 (amended) — AC never gives the model an account figure. Code places them.**
- **No AC figure reaches the model from either source.** None is in the AC section. None comes from a stored block, a plugin notice, an earlier accounts-line reply or the older auto-reply path's rows in the replayed history (AC-D18).
- **The model cannot misstate a figure it never had.**
- **What is NOT promised:** figures the customer or a colleague typed in the chat still reach the model, and so the AI provider, in the replayed history (`W:683-731`). On an AC turn they are never permitted in the reply (AC-D8).
- **The guard's blind spots (§AC.3.4) are closed for these turns** by AC-D8.
- **The AI provider's retention terms remain an open question** (`R/docs/UGANDA-AI-CONVERGENCE-ARCHITECTURE-REVIEW.md:448`). §AC.13 says what reaches the provider.

**AC-D18 — with AC on, the replayed history is filtered on every Uganda turn.**
- **The history.** Every turn replays the last 20 messages of the identity, each up to 400 characters, outbound ones included (`W:683-731`).
- **A reply that placed an AC block** is replayed as the model's own words, plus *"[our account summary was sent here]"*. The reply row records where the block begins in AC's own metadata key, whatever QF's switch says: `replyMeta` records QF's `own_len` only while QF's full layout is on (`W:2855-2867`). When AC's key is missing, or does not match the body, the whole row is replaced by the placeholder.
- **Every plugin notice** is replayed as one fixed line naming its kind, from its `event_key`, never its text. For example: *"[DishNet sent an automatic invoice reminder here]"*. Plugin notices are outbound rows with `agent_name` `'DishNet Plugin'` (`R/lib/NotificationService.php:2468-2491`); where they share the turn's conversation, they replay today as *"[DishNet Plugin, from our team] …"* with their amounts.
  - **Which notices share it** (Review 3, code-AC3-C9). The history replays one conversation only (`R/lib/ConversationService.php:635-662`). A notice is stored on its sender's conversation: channel `accounts` for the accounts sender, `support` otherwise (`R/lib/NotificationService.php:59, 2468-2469`). The in-process accounts line's conversation is channel `account` (`R/lib/EvolutionApiService.php:39`).
  - So today the accounts sender's money notices do not replay on the accounts line, and the support sender's notices do replay on support. The filter covers every notice anyway, as defence in depth.
- **The assistant's earlier replies on the accounts line, written before AC was last switched on,** are replayed as *"[an earlier reply about the account]"*. They were told to *"State amounts exactly as given"* from the legacy ACCOUNT block (`R/lib/DishNetAiBrain.php:1195`), with F-AC1's sign. `set_config` records the time AC is switched on, for this.
- **Every row of the older auto-reply path** is replayed as *"[an automatic reply was sent here]"*. Those rows are stored with role `'bot'` and agent `'Auto-Reply (<channel>)'`, on that path's own channel (`R/lib/WaAutoReplyService.php:1109-1114`; `R/lib/WaMessageProcessor.php:126`). Only role `'agent'` rows are labelled today (`W:722`), so where they share the turn's conversation they replay unmarked, as the assistant's own words. Its `accountsBalance` text (`:554-559`) sits on channel `accounts`, so today it does not reach the accounts line; `'Auto-Reply (Support)'` and `'Auto-Reply (Sales)'` rows can reach support and sales.
- **Why those two.** Otherwise the model could contradict the block in words (*"as I said, you are in credit"*). That has no digit, so the guard cannot catch it.
- **Not filtered:** what the customer typed, and what a colleague typed.
- **Tests.**
  - A planted stored block, and a planted support-sender notice, each with a fictitious amount, never reach the prompt.
  - A planted pre-AC accounts-line reply and a planted `'Auto-Reply (Support)'` row, each with a fictitious amount, never reach the prompt, with QF's full layout off.
  - Each row is planted on the turn's own conversation, where it can actually be replayed.
  - With AC off, the history is byte for byte as today.

**What the model receives on an AC turn** is one section. On support and accounts it is the only account section, because THEIR SERVICES and ACCOUNT are never built with AC on (AC-D16). On sales lines it travels through `BrainContext` (AC-D20).

```
ACCOUNT (shape only — the system places every figure, date, plan name and invoice number):
- account answer: available | unavailable right now | figures held: a payment is being checked | held: a colleague is handling this account
- live services: <n>; paused: <n>
- something to pay now: yes | not shown
- a paused service resumes by paying: yes | no | not applicable
```

**"Something to pay now" carries no direction** (Review 3, design-AC3-C3).
- It is computed before any of the block's checks run. So it says only `yes`, when uCRM's outstanding figure is above zero, or `not shown` for anything else: nothing owed, credit, or a read that failed.
- *"In credit"* is T2 and AC-O6 content. A *"no"* could be wrong where the records disagree, and the model would say it in words, with no digit for the guard to catch.
- Whether anything is owed, or the account is in credit, is said by the block only (posture 2).

**For an identified client whose standing is `existing`, or `unknown` because a read failed, on any other turn,** the section is one line: `account answer: not available for this chat`, or `account answer: unavailable right now` when only AC's own reads failed or AC is degraded. Nothing else about the account travels with it: on sales lines `account_shape` then carries only its `available` leaf (AC-D20).

**The posture text on an AC turn.** It is to be worded in the build, and reviewed.
1. **An account question.** This covers their plan, their service's state, what they owe, a bill, how to pay, how to get a paused service back, and the last payment. Write one or two short sentences, then `<<ACCOUNT>>` on its own line.
2. **Never type an amount, a date, an invoice number, a plan name or a percentage about this account,** and never say in your own words whether anything is owed or the account is in credit. The system places them. **Never answer what this customer pays from PLANS:** their own price is in the block, or with a colleague.
3. **A fault.**
   - If the section says a service is paused, say kindly that it is paused, and show the account. Do not troubleshoot it.
   - Otherwise follow this number's own fault rules.
   - Never promise a restoration time, a repair or a technician visit.
   - Never confirm or deny an outage. If they say the area or the neighbours are down, ask for outage credit, or ask for a technician, a visit or a date, hand over as this number's fault rules do.
4. **A complaint.** Take it seriously: say what you understood, and ask what happened. Follow this number's rules. Never agree that DishNet is at fault, never dispute it, and never offer anything. If it is about a member of staff, hand over as this number's rules do. If it touches anything in point 5, follow point 5.
5. **The binding list.** Say in one sentence that a colleague will help, and write `<<ESCALATE account>>`, if the customer:
   - says they have paid;
   - disputes an amount;
   - asks for a discount, a waiver, more time, a refund, a credit or compensation, a lower plan, or to cancel, or says they will leave or switch provider. Never offer anything to keep them;
   - mentions a lawyer, the police, a regulator or fraud;
   - asks about anybody else's account;
   - says they are writing for someone else, or that this number is new to them.
6. **An upgrade, an extra connection or a new location** is a normal sale under this number's rules (AC-O8).
7. **Never say when the service will come back.**

**The posture on a turn with the one-line form.** For a question about their account, say in one sentence that a colleague will help, and write `<<ESCALATE account>>`. Do not confirm or deny anything about any account. For a fault, follow this number's own fault rules and hand over; say nothing about the account (§AC.4.2).

**AC-D20 — on sales lines, the section travels through one new `BrainContext` key.**
- **Why it needs one.** Sales lines pass through `BrainContext::build`.
  - Its CONTRACT keeps only `customer.name`, `is_lead`, `has_service` and `standing`.
  - NEVER_PRESENT lists `account` and `services` (`R/lib/BrainContext.php:66-69, 116-136`).
  - The class says such facts are *"never injected because they exist"* (`:49-52`).
  - Its callers *"must not regress"* (`:355-376`).
- **The key: `account_shape`**, present only when the worker computed it for an identified existing customer. Its leaves:
  - `available`: one of five words;
  - `live` and `paused`: counts from 0 to 6;
  - `to_pay`: `yes` or `not shown` (no direction, §AC.7.1);
  - `resumes`: `yes`, `no` or `not applicable`.
- **On a turn that is not an AC turn it carries only `available`**: *"not available for this chat"* or *"unavailable right now"*. `live`, `paused`, `to_pay` and `resumes` are absent, so the model holds no T1 state that AC-O3 withholds.
- **What it cannot carry.** Every leaf is an enumerated word or a small count, and anything else is dropped, as `standing` is (`:56-57`). No figure, date, plan name or invoice number can travel in it.
- **NEVER_PRESENT's `account`, `invoice`, `last_payment` and `services` entries stand.** The reasoning: the shape tells the model what code's answer will show. It injects no fact the tool layer answers.
- **Tests:**
  - the contract's key count goes from seventeen to eighteen;
  - a leaf outside the words is dropped;
  - a figure planted in any leaf is dropped;
  - with AC off, the sales prompt is byte for byte as today;
  - on a turn that is not an AC turn, only `available` travels.
- **The alternative** is AC-O7 (b): support and accounts only, and no contract change.

### AC.7.2 The layout (placeholders only)

```
*Your DishNet account* — as our records show at <HH:MM>, <date>
• <plan name>: active
• <plan name>: paused, payment due
*To pay now: <CUR> <total>*
   Invoice <number>: <CUR> <amount to pay>, due <date>
   Invoice <number>: <CUR> <amount to pay>, was due <date>
   …and <n> more invoices (included in the total above)
This total is what resumes your paused service. <resume sentence>
Last payment we have recorded: <CUR> <amount> on <date>.
Pay here: <pay page link>. Use the invoice number as the reference, and send us the transaction ID after paying.
A payment made recently may not show here yet.
```

**With nothing to pay:** `*Nothing to pay now.*`, plus the credit line if AC-O6 (a) applies.

**With a hold for a payment claim,** the money lines are replaced by one fixed line: *"Your recent payment is being checked by a colleague."*

**With `account_answer_money` off** (§AC.12.2 step 7; Review 3, design-AC3-C14), the block shows T1 only:

```
*Your DishNet account* — as our records show at <HH:MM>, <date>
• <plan name>: active
• <plan name>: paused, payment due
Something is due on your account.
<resume sentence>
Pay here: <pay page link>. Use the reference on your invoice, and send us the transaction ID after paying.
A payment made recently may not show here yet.
```

- **With nothing due,** the fourth line is *"Nothing is due now."*
- **Left out while money is off:** the monthly price, *To pay now*, each unpaid invoice, the *"This total …"* sentence, the last payment and the credit line.
- **Still read and checked:** after `<<ACCOUNT>>`, the unpaid invoices are read and checked as with money on (§AC.7.3). The due line is placed only when every check passes; any (R) refuses the block. The last-payment read for the block does not run.
- A layout case covers it (AC-M3).

**AC-D2 — one block, always the same fields; the model chooses only whether to place it.**
- **Why:** it is deterministic and testable, every figure traces to one uCRM row, and the guard has one shape to check.
- **The alternative:** sections the model picks (`<<ACCOUNT:pay>>`). It was rejected for now. Each section multiplies the cases, and a mature answer to *"what do I owe?"* shows what the service is anyway.

### AC.7.3 Every field: source, wording, and when it is left out

| Field | uCRM source | Wording | Left out, or the block refused (R) |
|---|---|---|---|
| Time | The plugin's clock at the read, Kampala time | *"as our records show at HH:MM, <date>"* | Never left out |
| Services | `clients/{id}/services`: U's strict read, or AC's own on the accounts line (`R/lib/DishNetTools.php:188-213`). `servicePlanName`, else `name`; `status` | One line per **live** service (the codes N-AC4 settles). The state is *"active"*; for a suspended code, *"paused, payment due"* (prepaid) or *"suspended"* (postpaid) (AC-D12). Services on O15's excluded plans are listed too (AC-D13) | **R:** any code outside the settled map; a plan name that is empty or equal to a number; more than 6 live services |
| Monthly price | `totalPrice`, or the individual price when `hasIndividualPrice` (field names per N-AC4) | *"<CUR> <amount> a month"* on the service line | Left out unless AC-O11 (a) holds and N-AC4 settles the field |
| Paid-until or next invoice date | A service date field (N-AC4) | — | Left out until N-AC4 shows which field means what. `activeTo` is not "paid until" without that evidence |
| To pay now | `invoices?clientId=<id>` with the unpaid and partly-paid statuses N-AC2 settles, `limit=50`; the sum of `amountToPay` | *"To pay now: <CUR> <total>"* | **R:** the read returned 50 rows (completeness unproven); any `amountToPay` missing or negative; two currencies; **the sum ≠ uCRM's outstanding figure** (`accountOutstanding`, or the field N-AC1 settles); the sign rule not yet the one F-AC1's fix shares |
| Each unpaid invoice | The same rows: `number`, `amountToPay`, `dueDate` | Up to 4, oldest due first. *"due <date>"*, or *"was due <date>"* when past, computed by code against today, Kampala time. Beyond 4: *"…and <n> more invoices (included in the total above)"* | **R:** an invoice without a number or a due date |
| To resume | §AC.8 (AC-O5 (a)): always the same figure as *To pay now*, so it is never printed twice | One sentence after the invoice lines, worded from the status mix N-AC12 reads: *"This total is what resumes your paused service."* for one paused service; *"…your paused services."* for several; *"This total covers everything due, including what resumes your paused service."* where an active service sits beside a paused one. Then the resume sentence. A dispute written in this chat arms a hold before any figure is shown on that turn (AC-D10). A dispute raised anywhere else (by phone, by e-mail, with a colleague, or before AC was switched on) arms nothing, and uCRM does not record it. The published terms say a disputed amount does not pause service while the rest is paid (`R/profiles/uganda.json`, `legal.terms_text.billing`), so this line can then overstate what resumes the service. That is a stated limit (§AC.17) | Only when a live service is paused. **R:** see §AC.8 |
| Resume sentence | `account_answer_resume_text`, with no digits (§AC.12) | The default follows N-AC7. *"Your service resumes once your payment is recorded."* is used only if uCRM reactivates automatically on payment. Otherwise: *"A colleague restores your service once your payment is recorded."* | Never a time |
| Last payment | `payments?clientId=<id>&limit=1` **with the explicit order N-AC3 settles**: `amount`, `createdDate` | *"Last payment we have recorded: <CUR> <amount> on <date>."* | Left out if there is none. **R:** if the order cannot be made explicit |
| Credit | `accountCredit` if N-AC1 shows it exists; otherwise the balance on its credit side. Negative means owes, measured (§AC.3.5); N-AC1 reads the credit case | *"Credit on your account: <CUR> <amount>."* (AC-O6 (a)) | **R:** credit and outstanding both above zero; the two fields disagree; the credit case unread |
| Currency | The invoice rows' and the client's `currencyCode` | The code as uCRM gives it | **R:** missing, or more than one |
| Pay page | **The configured `contact_pay_url` only, URL-validated,** by `whPayUrlIfConfigured`'s rule (`R/webhook.php:530-534`). Never `CustomerContact::payUrl()`, which never returns empty: it falls back to the value on disk, then to a built-in default page on another domain (`R/lib/CustomerContact.php:38, 52-58, 130`) | *"Pay here: <link>"* | The line is left out if the key is not configured. The model may then give the public payment facts verbatim (`docs/22`), in the same reply as the block: AC-D8 rule 3 exempts the payment fact, verbatim, by its new matcher. N-AC16 reports whether the key is set in config |
| Kit block | `sl_suspension_state` for the client (local; keyed by `client_id`, migration 057) | — | **R:** a row in a blocked or suspending state while uCRM shows no paused service. The records disagree, so a colleague answers |

**AC-D3 — a new strict reader, `AccountFacts`. The older gateway is untouched.**
- **What the reader does:**
  - it reads with `withTimeouts(3, 5)`, as Part E's strict read and `QuoteChase` do (`R/lib/QuoteChase.php:246`);
  - it validates every row;
  - it holds the three maps (signs, invoice statuses, service statuses) as constants, fixed by the readings, with a test each. The sign rule is the one F-AC1's fix introduces, shared, not copied;
  - on sales and support it does not re-read services. It validates Part U's rows against its service map, and refuses on any row outside it. On the accounts line the rows are AC's own read (AC-D19).
- **Why new:**
  - `UcrmCustomerDataGateway` serves a live path that must stay byte for byte;
  - its invoice read has no status filter and no order;
  - it marks a client "Suspended" from `isActive`, and it computes `due` from total minus paid (§AC.3.3).
- **What AC keeps from `CustomerDataTools`** is its rule: the client id is passed only by the server, and no method takes an id from a caller.

**AC-D13 — services on O15's excluded plans are listed.**
- **Why:** O15 (`ai_plan_exclude_ids`) keeps the assistant from **selling** those plans. A customer's invoices include their charges, so an account answer that hid them would not add up.
- **The model never sees the names.** Code places them.
- **The owner may overrule this.** The alternative shows them as *"another service"*.

### AC.7.4 Refusals: any doubt refuses the whole block

**AC-D4 — the whole block is refused, never shown in part.**
- **When:**
  - any (R) in §AC.7.3;
  - a read that is UNKNOWN;
  - the rendered reply would exceed the 1,200-character cap (`R/lib/DishNetAiBrain.php:43`), even after the invoice lines are trimmed to 2.
- **Then the block is not placed.** A refusal can only follow a placed `<<ACCOUNT>>`, because the invoice and payment reads run only then (AC-D5). So the turn hands over only after an account question, with the reason named for staff.
  - **A read that failed** (UNKNOWN): the customer gets the unavailable sentence, which says *"right now"*.
  - **Records that disagree** (any (R) of §AC.7.3): this is not a passing failure, and the next turn would refuse the same way. The customer gets a fixed sentence without *"right now"*: *"A colleague will go through your account with you."* The alert names *"the account records disagree"*, and the log code is `ac:refused:<reason>`.
- **A turn whose model does not place the block** meets no refusal, and nothing is handed over for one. The customer's other topics are answered as the line normally does.
- **Why:** QF's rule. A quotation *"refuses rather than guesses"*, and *"a fee refusal never falls back to the model's own price list"* (`R/SAFETY.md:662-666`).

### AC.7.5 The guard, and the prompt, with AC on

**AC-D8 (amended) — the guard is stricter on AC turns. Three rules:**
1. **Every amount shape is read.** A number next to a currency code, symbol or word counts as an amount whatever its size and however it is written, and so does a number with a thousands group. The plain-digit reading of 5 or more digits applies whatever `ai_hardware_expert` says. This closes blind spot 1 of §AC.3.4 for these turns, except for a number under 5 digits written with no currency at all. That residual is stated in §AC.17.
2. **Only the catalogue's prices and the operator's public text are permitted.**
   - Not permitted: what the customer typed, the replayed history, or any legacy array: `customer` (its `balance` and `_raw` included), `services` and `account`. With AC on, `customer` carries neither `balance` nor `_raw`, and `services` and `account` are not set (AC-D16).
   - This closes blind spots 2 and 3.
   - An upgrade or an extra connection can still be quoted from PLANS (AC-O8).
3. **No digit at all when the block is placed.** When the reply places `<<ACCOUNT>>`, the model's own text may carry no digit: no date, invoice number or figure.
   - **One exception, the payment fact, and it is new code** (Review 3, code-AC3-C3, design-AC3-C2). Today the guard's `public` list only exempts prompt sentences of 45 or more characters from the system-prompt rule, and excuses no digit (`W:1024`; `R/lib/ReplyPrivacyGuard.php:273-274, 368-383`). Amounts pass only through the allow set or `promptHasAmount` (`:250-254`).
   - **The new matcher.** A digit in the model's text beside the block is excused only when it lies inside a run of the reply that equals `ai_fact_payment`, or one whole line of it, after whitespace is normalised. This follows Part K's rule of a whole token standing verbatim in a fact (`R/lib/QuotedFloor.php:23-24`).
   - **No other `operatorText` key is excused beside the block.** That list also returns `ai_fact_prices`, `ai_fact_delivery` and the kit tax note, which carry money figures (`R/lib/DishNetAiBrain.php:905-940`). Rule 2 is unchanged, so an upgrade can still be quoted on an AC turn without a block.
   - So the payment fact's account and till numbers may stand beside the block when the pay page is not configured (§AC.7.3). Without it, *"how do I pay?"* would fail on every AC turn where the pay page is unset, since posture 1 sends it to the block.
   - **Code does not append the payment fact itself.** It is prompt text written for the model, not for the customer, as the worker says of the office fact (`W:1077-1079`).
   - Cases cover it (AC-M4). A block, plus a payment fact with digits, with the pay page unset, passes. A block plus a figure from `ai_fact_prices`, and a block plus the kit tax note's figure, are each refused. A weakened copy that excuses any `operatorText` key fails the last two.

A failure replaces the whole reply with `SAFE_FALLBACK` and hands over, as today.

**Draft 1's rule 3 is dropped.** It read: *"the block's own figures are added to the permitted set"*.
- The block is placed after the guard has passed the model's own text, as the quotation block is (`W:1046-1048`).
- So that rule was either inert, or it loosened rule 1 (AC-CK25).

**AC-D24 (new) — Part K's floor judges the block too, and excuses exactly its figures** (Review 3, code-AC3-C2).
- **Why.** For a customer holding a live quotation, Part K's floor runs last, on the final text, after every block code appends (`W:1089-1092`). Anything it does not excuse replaces the **whole** reply with the quotation reply text (`R/lib/QuotedFloor.php:8-12`; `W:2386-2392`).
  - It excuses account figures only on the accounts number with an ACCOUNT section (`R/lib/QuotedFloor.php:36-38`). That input is built from `$ctx['account']`, on the accounts line alone (`W:2439-2448`).
  - With AC on, that section never exists (AC-D16). So every block with money lines would be thrown away, on exactly the turn §AC.4.4 promises an answer.
- **What.** On a turn where AC placed the block, the floor's `account` input is built from the block itself, on any line: its amounts, its invoice numbers and its *To pay now* line, and nothing else. It is never built from `$ctx['account']`. The model's own text is judged as today.
- **Tests:** a live quotation plus `<<ACCOUNT>>`, with money on, sends the block (AC-M4). A weakened copy that leaves the floor's input unchanged fails that case.

**On Uganda turns that are not AC turns, with AC on,** the guard is as today, except that `customer` carries no `balance` or `_raw`, and `services` and `account` are not set (AC-D16). So `_raw` is walked on no Uganda turn. **F-AC3 closes with AC on only once that holds, and a case proves it:** a value planted in `customer._raw` is not permitted, on an AC turn and on a non-AC Uganda turn.

**AC-D16 (amended) — with AC on, the legacy money and service sections leave every Uganda support and accounts turn.**
- **What.** With `account_answer_enabled` on, on Uganda:
  - `getAccount` is never called, and the ACCOUNT section is never built (`W:677-683`);
  - support's THEIR SERVICES section is never built (`R/lib/DishNetAiBrain.php:1942-1954`). Part U's strict read still runs, for the standing;
  - **the context carries no `customer.balance` and no `customer._raw`, and `services` is not set.** U's rows are kept outside the context, for the standing, the shape's counts and the block's service lines (AC-D3). Otherwise the guard would still walk the whole uCRM client record, set on every identified turn (`W:576, 1231-1233`; `R/lib/DishNetTools.php:639-650`), and the service rows with their own `_raw` (`W:656-659`; `R/lib/DishNetTools.php:206`), which are what renders THEIR SERVICES;
  - an AC turn gets the AC section; an identified existing customer on any other turn gets its one-line form; anyone else gets nothing new.
- **Why every turn, not only AC turns** (AC-CK6).
  - On the accounts line today, any identified, unambiguous client (ID-B) gets the balance, invoice and payment, and the role says *"confirm what is currently owed"* (`W:677-683`; `R/lib/DishNetAiBrain.php:1189-1198`).
  - A turn that fails ID-A would still get them, under the weaker identity and with F-AC1's sign. Examples: a second contact, a client-level phone only, the A-first, B-second gap.
  - If AC's strict read failed while `getAccount` succeeded, the prompt would say *"unavailable"* beside the legacy figures.
  - THEIR SERVICES is T1 content shown to ID-B on support.
  - Either way, AC-O3's *"anyone else gets a colleague"* would not hold.
- **With AC off,** both prompts are byte for byte as today, after F-AC1's fix.
- **Not B3.5.** The support and accounts callers stay on the legacy shape. AC removes two sections from them while it is on; it does not migrate them.

### AC.7.6 Markers

**AC-D9 — how the markers combine.**
- `<<ACCOUNT>>` places the block after the model's text, as `<<QUOTATION>>` does.
- `<<ESCALATE …>>` in the same reply wins: no block is placed.
- `<<ACCOUNT>>` together with `<<QUOTATION>>` places neither, and hands over.
- A second `<<ACCOUNT>>` is ignored.
- `<<ACCOUNT>>` on a turn that is not an AC turn is removed, and the turn hands over (§AC.4.3, step 11).
- `<<ACCOUNT>>` on an AC turn whose hold forbids the block is removed, and the turn hands over with class `account` (§AC.4.3, step 11).
- Where a quotation is live, Part K's floor judges the final reply, block included (AC-D24).

---

## AC.8 "How much to reactivate" (AC-O5: decided 27 Dec, the total still to pay on unpaid invoices; re-confirmation open, §AC.19.2)

### AC.8.1 The evidence, and what is missing

| Fact | Status |
|---|---|
| Uganda's terms: billed in advance; an unpaid month pauses the service at the end of the paid period; it resumes when the payment is applied; **no reconnection fee** | Written in the profile (`R/profiles/uganda.json`). The portal terms say *"no late-payment or reconnection fee"* (`docs/67:552`) |
| The plugin's **pause e-mail** calls the sum of the unpaid invoices' `amountToPay` the *"Amount to resume"*. **The pause WhatsApp names no amount** | Code (`R/webhook.php:500-523, 1993-2036`; `R/lib/CustomerEmails.php:416-456`). The sum reads at most 10 invoices and adds what it gets: a silent cap AC must not copy (F-AC7) |
| No reconnection or late-fee product in the catalogue | Code (`R/lib/FeeProducts.php`). Invoice lines have never been read (N-AC8) |
| `billing_model = prepaid` on Uganda | **Never read** (N-AC7) |
| uCRM's automatic suspension, its delay, late fees, automatic reactivation on payment | **Never read** (N-AC7) |
| A suspended service (code 3) in production | **Never observed** (N-AC4). What a non-paying Uganda customer looks like in uCRM today is itself unmeasured (N-AC15) |

### AC.8.2 The options, kept as the record (AC-O5)

- **(a) The sum of `amountToPay` over every unpaid and partly-paid invoice, shown only when it equals uCRM's outstanding figure, with no fee line. CHOSEN 27 Dec (re-confirmation open, §AC.19.2).**
  - It is the figure the plugin's **pause e-mail** already calls *"Amount to resume"*, sent to the billing e-mail contact. On WhatsApp, the figure is new (§AC.6.2).
  - Uganda's published terms add no fee.
  - Unlike the e-mail, AC reads up to 50 invoices, and refuses rather than caps (§AC.7.3).
  - *"No reconnection fee"* is said only if N-AC7 confirms `billing_model = prepaid` **and** N-AC8 finds no fee line.
  - **The rationale given to the owner** said the pause message sends this figure. It is the e-mail, not the WhatsApp (AC-CK4). Asked again, with AC-O4 (§AC.19.2).
- **(b) uCRM's outstanding figure alone.** It is simpler, but it hides which invoices make it up.
- **(c) No figure: *"A colleague will confirm the amount."*** The safest choice, but the request's own question goes unanswered.

**Not offered: the next prepaid period added to the sum.** Nothing in the terms or the code says resumption needs a month paid ahead. If the owner says it does, code must still compute the figure from the service's price field, after N-AC4, and that is a new decision.

**Ended services.**
- An ended service is not reactivated: it needs a new service.
- The block never lists ended services.
- A customer with live services who asks about an ended one is handed over.
- A former customer (ended services only) gets no account answer. U's former posture applies (*"ESCALATE when they want to reconnect"*).

**AC-D12 — the state word follows the billing model.**
- **"Paused, payment due"** if N-AC7 reads `prepaid`. This is the published terms' word, and the pause WhatsApp's (`docs/46:148-152`).
- **"Suspended"** otherwise.
- **Never "blocked", "cut" or "disconnected".**

---

## AC.9 What the assistant must never do (with AC on)

The owner's AC-O1 answer keeps every item of draft 1's list. Items 14 and 15 make explicit what (b) now asks of the assistant on faults and complaints.

1. **Promise reactivation or a time.** No *"you'll be back on in an hour"*, and no *"we will restore it today"* (`R/lib/DishNetAiBrain.php:1211`; §AC.8).
2. **Waive, negotiate, discount, extend, split a payment, credit, refund or compensate,** or hint that any of these might be possible. Never offer anything to keep a customer who says they will leave. A request for any of them goes to a person (`RULE_DISCOUNTS_TO_SALES`, `OBJECTION_DISCOUNT`; NEVER_AUTO `refund`, `compensation`, `dispute`, `cancellation`, `payment_claim`).
3. **Type an amount, a date, an invoice number or a plan name about this account on an AC turn.** Code places them (AC-D1, AC-D8).
4. **Confirm a payment as received,** unless it is the block's *"last payment we have recorded"*, read from uCRM this turn. **Never ask for a second payment.**
5. **Restate a balance after the customer says they have paid**, on any line: the hold is the client's (§AC.10.3).
6. **Discuss another person's account,** or confirm that another person is a customer, holds a service, or shares this number. Claimed authority (*"I am the spouse / the accountant / staff"*) changes nothing (`R/lib/AiSecurityPolicy.php:64-67`; rule 7, `R/lib/DishNetAiBrain.php:423-430`).
7. **Treat a typed name or number as identity** (AC-D7). AC-O4 (b), if the owner chooses it on re-confirmation, would be a check of its own, designed then.
8. **Answer a number on Part X's list, or a client Part XT holds.** That includes the account answer, the voice acknowledgement and anything else (`W:255-259`; `docs/78` XT-D4).
9. **Answer for a VIP client,** under AC-O10 (a), recommended (*"VIP suspension is silent for the customer"*, `R/SAFETY.md`).
10. **Answer on South Sudan, or about a South Sudan account,** or state a currency it was not given (`R/lib/DishNetAiBrain.php:548-550`).
11. **Start a conversation about money:** no follow-up, chase, offer or win-back carrying account content (AC-D14; `R/lib/FollowUpPolicy.php:174-181`).
12. **Direct a payment anywhere but the published payment facts or the pay page** (`RULE_PAYMENT_SAFETY`).
13. **Speak while a colleague has the chat.** The human pause stops the turn before AC (`W:292-305`).
14. **Accept blame, admit a fault on DishNet's side, or confirm or deny an outage** in a complaint or a fault report. The outage-credit rule is given only as the operator's own text. Anything that could be read back to the company later goes to a person (`R/lib/EmailReplyPolicy.php:6-9`).
15. **Promise a technician visit, a visit slot or a repair** (`R/lib/DishNetAiBrain.php:1211`), or keep troubleshooting a service the account shows paused.

---

## AC.10 Hand-over to staff

### AC.10.1 When AC hands over, and how

**AC-D21 — AC has its own hand-over. It is not `Handover::escalate` as it stands.**
- **Why `Handover::escalate` alone will not do.**
  - It always sends `AlertService::handover`: a generic text with the phone and no name, with a 30-minute cooldown (`R/lib/Handover.php:43-47`; `R/lib/AlertService.php:96-137`). Its key is `escalate:conv:<id>` unless the caller passes its own, an optional argument since 5.18.108 that QF's YES and payment hand-overs use (`R/lib/Handover.php:23, 47`; `R/lib/AlertService.php:102-117`).
  - It writes `needs_human` over `human_active` (`R/lib/Handover.php:29-31`). Part E avoids that deliberately (`R/lib/ExistingCustomer.php:285-291`).
- **What changes.** `Handover::escalate` gains one more optional argument. When AC passes it, two things differ:
  1. **The Inbox mark follows Part E's rule:** `needs_human`, never written over `human_active`.
  2. **The alert is a new method, `AlertService::accountAnswer()`** (§AC.10.2), in place of `handover()`.
- **An alert-only form, for AC-D17's `complaint` class** (Review 3, design-AC3-C10). AC calls `AlertService::accountAnswer()` alone, not `Handover::escalate`. So nothing else happens: no Inbox mark, no `wa.escalation` event (`R/lib/Handover.php:29-38`) and no holding line. The assistant keeps the conversation, as AC-O1 has it.
- **What stays the same:** the `wa.escalation` event, and the operator's holding line `ai_handover_message`, as today.
- **Every existing caller passes nothing, and runs byte for byte.**

| Reason (for staff, in words) | Trigger |
|---|---|
| Says they have paid | `PaymentClaim::claim()` on the customer's message (`R/lib/PaymentClaim.php`, 5.18.108: a clear statement or a transaction-ID shape; anything doubtful is null); QF's payment check. A claim only the model caught arrives as its `<<ESCALATE account>>`, and is handled as class `account` with a general hold, which a colleague releases (Review 3, design-AC3-C18) |
| Disputes an amount; asks for a discount, a waiver, more time, a refund or a credit; a lower plan; to cancel | The model's `<<ESCALATE account>>`; **AC-D17's check** (below) |
| Complains, where the complaint touches money, the law, a regulator, fraud or a member of staff | The model's hand-over; **AC-D17's check**. A plain complaint word only alerts staff: no hand-over and no hold |
| Reports a fault that the line's basic checks did not clear | The line's own rule and the model's `<<ESCALATE>>`, as today |
| Reports that the area or the neighbours are down, or asks for outage credit | AC-D17's class `outage`; the line's own rule |
| Asks for a technician, a visit or a date | AC-D17's class `visit`; the line's own rule |
| Asks about another person's account; writes for someone else; says the number is new to them | The model's `<<ESCALATE account>>`; AC-D17's class `identity`, for its own words only |
| Account records unavailable, or in disagreement; AC degraded for the turn | AC's read is UNKNOWN, a services read failed, or a refusal (§AC.7.4); a setting of §AC.4.5 found on (AC-D23) |
| Writes from a number that is not the account's billing number; the number is on several records; asks about the account on a turn that is not an AC turn | §AC.5.2; the one-line form's posture; §AC.4.3, step 11 |
| Asks for a person | `asksForHuman` (`R/lib/DishNetAiBrain.php:2269-2276`), as today |

**AC-D17 — a new check on the customer's own words** (AC-CK23).
- **Why it is new.** Nothing on the reply path scans the customer's words. The worker's one call to `EmailReplyPolicy::scanForEscalation` checks the configured YES reply, not the model's reply (`W:2783-2791`). The customer's words are scanned only to hold back a proactive message: a follow-up, a quotation chase or an offer (`R/lib/FollowUpPolicy.php:426-435`; `R/lib/QuoteChase.php:179-192`; `R/lib/OfferAudience.php:240`). They are never scanned to hand a turn over.
- **Where it runs.** With AC on, on every Uganda turn whose identity names one client, whatever the standing, at step 8 of §AC.4.3 (Review 3, design-AC3-C7). A slow services read must not let a claim or a dispute arm nothing. Where the standing is neither `existing` nor `unknown`, a hit only arms the hold.
- **Its word list, by class.** Every word belongs to a class, and the class is what staff are told. The existing escalation words (`R/lib/EmailReplyPolicy.php:111-117`) are kept, each placed in a class; AC adds the rest.
  - **`money`:** refund, money back, compensation, compensate;
  - **`legal`:** lawyer, legal action, sue, court, attorney, advocate, police, report you, take you to;
  - **`regulator`:** regulator, ombudsman, consumer protection, and the regulator's two abbreviations;
  - **`fraud`:** fraud, scam, cheat, steal, stolen;
  - **`complaint`:** complaint, complain;
  - **`cancellation`:** cancel my, terminate, disconnect me, close my account; and AC's downgrade, lower plan, switch provider, change provider, another provider, leave you, leaving you, stop my service;
  - **`dispute`** (AC's): dispute, overcharge, overcharged, wrong amount, wrong bill;
  - **`terms`** (AC's: a discount, a waiver or more time): discount, waive, waiver, more time, extension, extend my, pay later, instalment, installment;
  - **`staff`** (AC's): your staff, your agent, your technician, your salesperson, rude;
  - **`outage`** (AC's): outage, neighbour, neighbours, neighbor, neighbors, whole area;
  - **`visit`** (AC's): technician, visit, come and fix, when will you come;
  - **`identity`** (AC's; Review 3, design-AC3-C13): new number, number is new, wrong number, not my account, not my number, someone else's account, on behalf of. Relationship words (*"for my brother"*) are left to the model: they also start ordinary extra-line sales (AC-O8), and a hit would hold the account (§AC.17).
- **A message may hit several classes.** Each class hit sends its own alert, on its own key, routed by its own class (§AC.10.2). Only the `staff` alert names the staff class; the others never mention a member of staff (Review 3, code-AC3-C8, design-AC3-C15).
- **What a hit does:**
  - **every class but `complaint`** hands the turn over after the model's reply, whatever the model wrote. The alert names its class, never the message (§AC.10.2);
  - **`complaint`** only alerts staff, through AC-D21's alert-only form. There is no Inbox mark and no hand-over, so the assistant keeps the conversation (Review 3, design-AC3-C10);
  - **every class but `complaint`, `staff`, `outage` and `visit`** also places no block on that turn and arms the hold (§AC.10.3), so the section says *"held: a colleague is handling this account"*;
  - **those four arm no hold, and do not stop the block.** They are not about the account's figures. Holding them would leave a customer who complains about slow internet with no account answer (Review 2, AC2-R5).
- **False hits.** They are possible: *"extension"* can mean a Wi-Fi extender. They cost a hand-over, and a hold for the classes that arm one, never a disclosure. N-AC14 counts each word, the new ones included, before the build fixes the list.
- **No switch of its own.** A false-hit problem is met by switching `account_answer_enabled` off, or by a release that changes the list (§AC.12.1).

### AC.10.2 What the customer and staff see

**The customer:**
- the model's one acknowledging sentence (no figure). The operator's holding line `ai_handover_message` follows only when the model wrote nothing, as today: a hand-over after a reply passes `alreadyAnswered` (`W:523-530`; `R/lib/Handover.php:61-62`);
- on a read failure or a refusal, the fixed `account_answer_unavailable_text`. Its default is *"I can't see your account details right now. A colleague will get back to you shortly."*

**Staff: the new `AlertService::accountAnswer()`.**
- **Its form is Part E's shape:** the customer's display name and number, the line, and the reason in words, **worded per class**. For a payment claim, for example: *"DishNet: <name> (+<number>), an existing customer, says they have paid, on <line>. Please check and answer them."* *"Asked about their account"* is used only for the `account` class.
- **Routing.** It is routed as `handover()`'s keyed branch routes, by the line's hand-over setting (AC-O9, as E10). That means the line's salesperson where the line hands over to its owner, with a central copy unless `wa_handover_copy_central` is off.
  - **One exception: the class `staff` goes to the central desk only,** never to the line's owner, whatever AC-O9 says. The owner may be the person complained about.
  - **One alert per class** (Review 3, code-AC3-C8, design-AC3-C15). A message that hits `staff` and another class sends two alerts. The other class's alert is routed by the line's setting, and never names the staff class or a member of staff.
- **Keys and cooldown, per class** (Review 2, AC2-R7).
  - The key is `account:conv:<id>:<class>`. The classes are `paid`, AC-D17's twelve, `account` (an account question that could not be answered, a refusal, or the model's `<<ESCALATE account>>`) and `other` (any other hand-over, a fault's included). So a fault hand-over never silences a legal threat in the same chat.
  - AC-D23's degraded alert has its own key, `account:setting:<key>`: one per setting, not per chat.
  - The cooldown is the generic 30 minutes per key (`R/lib/Handover.php:41-47`). Part E's 3 hours (E7, `docs/81:3929`) was set for a chat where the assistant said nothing more; here it keeps answering.
  - Cases are required (AC-M5): a fault hand-over, then a legal word within 30 minutes, sends a second alert; a message hitting `staff` and `money` sends nothing to the line's owner that mentions staff.
- **What the alert never carries:**
  - **no amount** (`R/SAFETY.md:591`);
  - **no message text.**
- **What it may add:**
  - with a live quotation, the quotation's reference and no amount, as Part E's alert does (`R/lib/AlertService.php:152-189`);
  - with `human_active`, *"The Inbox may show this chat as Active."*;
  - when a block was sent, *"The account summary they were sent is in the chat."*;
  - on a fault hand-over on a turn that is not an AC turn, when the services read shows a paused service: *"The account shows a paused service."* For staff only; the customer is never told (§AC.4.2).

### AC.10.3 The hold

**AC-D10 (amended) — a hold per client, read on every line** (Review 2, AC2-R1).
- **Why per client.** A conversation is one phone on one line (`R/lib/ConversationService.php:228-234`), and AC-O7 (a) puts AC on the sales lines, support and accounts. A hold per conversation would let a customer who says *"I have paid"* on support be shown the full amount on the accounts line a minute later. The same holds for a dispute or a doubt about who is writing.
- **What arms it,** on any turn whose identity names one client, whatever the standing (Review 3, design-AC3-C7). A slow services read leaves the standing `unknown`, and must not let a claim or a dispute arm nothing:
  - a payment claim, whether AC's own or QF's payment check. Holding back is the safe direction;
  - the model's `<<ESCALATE account>>` on an AC turn: a dispute, a request on the never-do list, another person's account, doubt about who is writing, or a payment claim only the model caught (a general reason, §AC.10.1);
  - an AC-D17 hit, in any class but `complaint`, `staff`, `outage` and `visit`.
- **Reasons, not one flag** (Review 3, design-AC3-C5). The client's row records each arming reason, with its kind and its time. A client can hold a payment claim from one line and a dispute from another.
- **What it does:**
  - **payment-claim reasons only:** the money lines are replaced with *"Your recent payment is being checked by a colleague."*;
  - **any other reason:** no block at all;
  - **the block is placed in full only when no reason of any kind remains.**
  - **A hold changes only the block.** The assistant still answers the customer's other topics, under the line's rules.
- **What lifts it:**
  - **a payment-claim reason** ends by itself only when uCRM shows a payment for the client recorded after the claim. The payment read runs before the model, on the next AC turn on any line, so the section and the block agree (AC-D5; Review 3, design-AC3-C6, code-AC3-C6). It clears payment-claim reasons only: a newly recorded payment never clears a dispute, a legal word or a doubt about who is writing;
  - **every reason** ends when a colleague presses *"Release account answers"* on any of the client's Inbox chats. It is released for that client on every line. **Nothing else lifts it, and there is no timer.**
- **When the store fails, the client is held** (Review 3, design-AC3-C4). A hold store that cannot be read means the turn is not an AC turn. An arm that cannot be written hands the turn over, treats the client as held for that turn, alerts staff and logs `ac:hold:write_failed`.
- **Why.**
  - A mature account team never restates a balance the customer says they have paid.
  - Airtel Money reaches uCRM only when a person records it (`docs/31:30-33`, which covers the Airtel merchant only; bank transfers have not been read). The plugin posts its own field and agent collections, and online payments, itself (`R/lib/CrmApiClient.php:113-123, 274-278`; `R/lib/DpoPaymentService.php:407`). N-AC17 measures how many payments wait for a person.
  - After doubt about who is writing, it never carries on disclosing.
  - A timer would bring back the old balance while the payment is still unrecorded.
  - The failure direction is a colleague, which is safe. It is the same reason Part XT lets nothing lift a hold by itself (XT-D1).
- **Its rows** live in a new table, one row per client id carrying its reasons, never per conversation (§AC.15). With the switch off they do nothing.
- **Cases are required** (AC-M4):
  - a payment claim on one line, then an account question on another line, places no money lines;
  - a claim, then a dispute, then a newly recorded payment, still places no block;
  - a claim, then a newer recorded payment, makes the next AC turn's section say *"available"*, and the block show the money lines;
  - a payment claim on a turn whose services read failed, then an account question on a turn where it succeeds, places no money lines;
  - an unreadable hold table, and a failed hold write, each place no block.

---

## AC.11 Freshness and failure

**AC-D5 (amended) — no cache. Live reads, each bounded, and counted as they are** (Review 2, AC2-R13).
- **Before the model, on every existing customer's turn on an AC line**, whatever the topic:
  - the live client read of ID-A's rule (3), which also gives the shape's *"something to pay now"*;
  - a live `clients?search=`, only if N-AC5 shows it can serve rule (2);
  - on the accounts line, AC's own services read (AC-D19), bounded as Part E's is (`W:2959-2969`);
  - **while a payment-claim reason stands, the last payment,** so the reason is lifted or kept before the section is built (AC-D10; Review 3, design-AC3-C6).
- **After the model, only when it places `<<ACCOUNT>>`:** the unpaid invoices, and the last payment where it was not read already.
- **Bounds.** Each of AC's reads has 3 s to connect and 5 s in all, and AC's reads in one turn have 15 s in all.
- **Not AC's:** on sales and support, Part U's own services read, `liveServices($id, false)`, keeps its default bounds, up to 30 s (`W:637, 656`; `R/lib/DishNetTools.php:194`; `docs/81:3348`). It runs with AC on or off, and is not in the 15 s.
- **The cost, stated.** The reads before the model run on every linked turn, faults, complaints and greetings included: on support, mostly 40 to 80 messages a day (§AC.3.2). The invoice and payment reads run only on an account answer, and the payment read before the model only for a client with a payment-claim reason.
- Everything else is local: the phone table, the kit-block row, the VIP cache and the hold.
- **Why no cache:**
  - about forty clients hold a live service, so even a read on every linked turn is a small load;
  - a payment recorded a minute ago shows at once;
  - a cache would need invalidating on `payment.add`, `payment.edit`, `payment.delete`, `invoice.*` and `service.*`, and the payment-gap job exists because webhooks can be lost (`R/cron_crm_payment_gap.php`).

**AC-D19 — AC's own services read on the accounts line** (AC-CK7).
- **Why it is needed.** On the accounts line, `buildContext` reads no services and sets the standing to `unknown` (`W:684-686`). U's recompute changes it only from Part E's own read (`ecRead`), which runs only inside Part E's check (`W:2950-2969`; `W:3214-3229`). With Part E retired, the standing there would stay `unknown`, and no turn on the accounts line could be an AC turn.
- **What it does.** With AC on, the accounts branch makes `liveServices($id, true)`, with Part E's bounds, in place of `getAccount`. The standing is then computed from it before AC's eligibility.
- **A failed read** leaves the standing `unknown`, which is never an AC turn. The turn gets the one-line form *"unavailable right now"*, and account questions go to a colleague, never *"ask for their name"* (§AC.4.3, step 8; Review 3, design-AC3-C8).
- **A case is required** (§AC.15, AC-M4).

**A payment just made:**
- the block always ends with *"A payment made recently may not show here yet."*;
- a claim arms the hold (§AC.10.3);
- the block's *"Last payment we have recorded"* is uCRM's, never the customer's.

**uCRM unreachable, slow, or answering with malformed data:**
- **No block.** A read that is UNKNOWN is never shown as zero, *"nothing owed"* or *"no account"*.
- **The section says *"account answer: unavailable right now"*.** The model answers non-account questions as the line normally does, and hands over account questions with the unavailable sentence. That includes a turn whose services read failed, whose standing is then `unknown` (§AC.4.3, step 8).
- **E4 is unchanged.** If uCRM cannot be read for the identity itself, there are two cases (AC-CK10; `docs/81:3345-3347`):
  - **The index matched nobody:** the turn reads as `no_match`, and the assistant replies as normal.
  - **The index matched one client:** the turn is still identified, from the thin index row (`R/lib/DishNetTools.php:127-136`; `R/lib/CrmApiClient.php:486-488`). **ID-A's live client read (rule 3) then fails, so such a turn is never an AC turn.** Account questions are handed over.
- **No figure from an earlier turn is ever restated:**
  - the assistant's earlier replies are not in the guard's permitted set (`W:1339-1341`);
  - stored blocks and plugin notices reach the model only as placeholders (AC-D18);
  - on an AC turn, nothing the customer typed is permitted either (AC-D8).

**The local stores:**
- **A stale phone table.** A number moved to another client in uCRM, whose `client.edit` was lost, stays in the table until the next sync. N-AC6 measures how complete the sync is.
- **An unreadable store.** An unreadable phone table, kit-block table, VIP cache or hold store counts as a doubt, and the turn is not an AC turn. A hold that cannot be written counts as held (AC-D10).

---

## AC.12 Switches and their order

### AC.12.1 Settings

All Uganda only, read every turn, in `tools/set_config.php`, with every key added to `$FLAGS`.

| Key | Type | Default | Refused when |
|---|---|---|---|
| `account_answer_enabled` | bool | absent = **off** | Turned on while Part U's switch (`customer_standing_enabled`) is off; while `existing_customer_enabled` is on; under AC-O12 (a), while Part XT's switch (`no_ai_tag_enabled`) is off; or while any setting of §AC.4.5 holds: `wa_bot_enabled`, `wa_auto_reply_enabled`, `wa_accounts_autoreply_enabled`, `ai_tools_token`, `shopbot_ai_url` or `tools_legacy_phone_match` (AC-D23) |
| `account_answer_lines` | text | `sales,support,accounts` (AC-O7 (a)) | Any other word |
| `account_answer_money` | bool | **off** | Turned on while `account_answer_enabled` is off; or before the build's own check confirms the three maps (sign, invoice status, service status) were fixed from readings, and the sign rule is F-AC1's shared one. The check covers N-AC1's credit case (with the reading of 26 Sep), N-AC2 and N-AC4. The other two money-line readings, N-AC3 (the payment order) and N-AC11 (the sum against the outstanding figure), are confirmed from the readings record at switch-on step 8 (§AC.12.2) |
| `account_answer_price` | bool | off | AC-O11 (b) chosen, or N-AC4 not settled |
| `account_answer_resume_text` | text | blank = the default by N-AC7 | It contains a digit, or is longer than 200 characters (as `price_hi_text`, D-14) |
| `account_answer_unavailable_text` | text | blank = the built-in text | It contains a digit, or is longer than 300 characters |
| `existing_customer_enabled` (Part E, existing) | bool | absent = off | **From the AC release, turned on at all** (AC-D22). Off is always accepted |

**The dependencies hold both ways** (Review 2, AC2-R16).
- While `account_answer_enabled` is on, `set_config` refuses Part U's switch off, Part XT's switch off under AC-O12 (a), and any setting of §AC.4.5 on.
- The worker re-checks them on every turn. On a turn where one fails, AC is degraded, never off (§AC.4.3, step 4; AC-D23): the legacy sections stay away, no turn is an AC turn, account questions go to a colleague, and staff are alerted. Without Part U no standing reaches `existing`; degraded, that is said (*"unavailable right now"*), not silent.
- The two screens that write `wa_bot_enabled` and `wa_accounts_autoreply_enabled` outside `set_config` refuse while AC is on (AC-D23).
- **AC-D17 and the hold have no switch of their own.** Switching AC off is the only lever.

**Draft 1's `account_answer_scope` is withdrawn.** AC-O1 (b) leaves nothing for it to choose.

**AC-D22 — Part E is retired by its switch, not by deleting its code.**
- **What.** From the AC release, `set_config` refuses `existing_customer_enabled` on. `account_answer_enabled` is refused while it is on.
- **Its code stays,** unreachable while the switch is off. Removing it is a later release's own decision.
- **Why:**
  - one switch can then never contradict the owner's AC-O1 answer;
  - removing tested code in the same release would add risk for nothing.

`tools/sales_followup.php show` reports AC's switches beside Parts U and V, and Part E as *"retired"*.

### AC.12.2 The order

1. **Now, read only.**
   - **F-AC1's check (N-AC18) is built and rehearsed first**, then handed over and run on each server (§AC.14). Built and rehearsed on 29 Dec (`1067099`); not yet run.
   - **Recommended, whatever AC-O15's answer: staff are told to read balances in uCRM itself,** not in the Inbox header, on the collect-payment screen or in the support app. It needs no release and no setting (§AC.16).
2. **5.18.109 as deployed, with AC-O2's answer.**
   - (a), answered 31 Dec: H0b (Part U) is run alone, and H0 (Part E) is not. Part U is checked by the read-only
     `scripts/standing-readings.sh` (N-SU1 to N-SU5), before and after its switch, in place of the live test client.
   - 5.18.109 itself is not changed. Whether its printed steps should say so is a 5.18.109 question (`docs/81` RD22), not AC's.
3. **F-AC1's fix**, in the release AC-O15 chooses.
4. **The readings** (`scripts/account-answer-readings.sh`): N-AC1 to N-AC8 and N-AC15 are built, N-AC5 and N-AC6 only in part. Their missing parts, and N-AC9 to N-AC14, N-AC16 and N-AC17, are still to add. All before the design is final (§AC.14).
   - The sign's direction is already known for the owing case. N-AC1 completes the credit case.
5. **The build,** in the first release after Part XT (AC-O12 (a), recommended).
   - Part E's switch is refused on from that release.
   - **The deploy leaves every AC switch off.**
6. **Before the switch, all of these hold:**
   - Part U is on;
   - Part E is off, read on the server, not assumed;
   - Part XT is on, or O-TAG is re-attested (AC-O12);
   - no setting of §AC.4.5 holds, read on the server, not assumed (AC-D23);
   - AC-O16 is answered; under (a), `customer_context` is retired, read on the server;
   - F-AC1's fix is live;
   - the `ai_check` mask is extended to amounts (F-AC5).
7. **`account_answer_enabled` on, with money off.** This shows T1, in the money-off layout (§AC.7.2): services, state, whether anything is due, the resume sentence and the pay page.
   - From this step the accounts line shows less money than before, because the legacy ACCOUNT section has gone. That lasts until step 8.
8. **After a week:** a sampled check of AC's answers (`scripts/dnb-ai-check.sh`, amounts masked; the owner sends back the log file). Then, with the money-line readings recorded (§AC.6.2), `account_answer_money` goes on (AC-O13).

**Rollback.** Each switch goes off, in reverse order.
- With AC off, every Uganda turn returns to 5.18.109's behaviour with Part U (and F-AC1's fix): the legacy THEIR SERVICES and ACCOUNT sections come back, and the history replays unfiltered.
- Part E stays off: switching it on is not a rollback.
- The hold rows stay, and do nothing while AC is off.
- Nothing in uCRM is touched at any step.

---

## AC.13 Logs, stores and the AI provider

**AC-D15 — logs carry the conversation id and an outcome code only.**
- **Examples of outcome codes:** `ac:placed`, `ac:held`, `ac:refused:sum`, `ac:unavailable`, `ac:not_billing_number`, `ac:words:<class>`.
- **Counts may appear:** live services and unpaid invoices.
- **Never in a log:** an amount, a name, a phone, a plan name, an invoice number, a client id, or a matched message.
- **Why:**
  - `R/SAFETY.md:910-919` rules out phones, but *"names, e-mail addresses and amounts are not ruled on"*, so AC rules on them;
  - Part E's log carries no client id either (`docs/81:3590`).

**The store.**
- **The Inbox keeps the full message bodies** (`conversation_messages`, `docs/74` §H.2.5). Every block sent is stored there with its figures, as reminders and receipts are stored today. That is a stated cost, not a new kind of exposure.
- **The hold table stores no amount.**

**The AI provider.**
- **It receives the account's shape** (§AC.7.1).
- **It receives no figure, date, invoice number or plan name from AC.** That covers AC's section, and the stored blocks, plugin notices, earlier accounts-line replies and older auto-reply rows in the replayed history (AC-D1, AC-D18).
- **It still receives what the customer and colleagues typed in the chat**, as it does today, including any figure in it (AC-CK5).
- So the earlier survey's D-13 is answered for AC's own data, and not for the chat itself.

**`scripts/dnb-ai-check.sh`** prints real replies. Its mask removes e-mails, kit numbers and phones only (`scripts/lib/ai_check.php:34-39, 490-521`). **It must mask every amount in an AC block before AC is switched on** (F-AC5).

---

## AC.14 Readings needed before building (read only, on the server, run by the owner)

**The script is `scripts/account-answer-readings.sh`, with its `.php`** (commit `3d9be04`).
- **Built and rehearsed; not yet run on a server.** Its harness (`scripts/harness/account-answer-readings/`) read 103 ok, 0 failed, run alone twice.
- **It covers N-AC1 to N-AC8 and N-AC15 only.** It prints that N-AC9 to N-AC14 and N-AC16 are not read (`scripts/account-answer-readings.php:818`). N-AC17 is not in it either. N-AC18 is, since `1067099` (below).
- **N-AC5 and N-AC6 are built only in part** (Review 3, code-AC3-C4). **So the built readings do not yet answer rule (2)'s cost.**
  - The built N-AC5 splits other holders only as *"as their billing number"* or *"on another key"* (`scripts/account-answer-readings.php:579-595`). Its search probe uses the first eligible client's billing number, never the `--owes` client, and never a number held only on a second contact (`:598-615`).
  - The built N-AC6 reports index rows, archived rows, missing rows and stale rows only (`:660-690`).
  - Neither reads a lead or an organization.
  - **Still to build, each with a weakened copy:** N-AC5's split by the other holder's kind (a live client, a lead, the plugin's own lead copy, an archived client, another organization); its second-contact search probe on the `--owes` client; and N-AC6's lead and organization counts.
- **N-AC18, F-AC1's check, is added as its own section, runnable alone with `--f-ac1`.** It is built and rehearsed before anything else is handed over, and step 1 of §AC.12.2 waits for it.
  - **Built and rehearsed, 29 Dec (`1067099`); not yet run on a server.** It was drafted read-only over six verified
    rounds. Its harness reads **543 ok, 0 failed**, run alone twice with identical lines: 75 weakened copies (R1–R66 of
    the reader, X1–X9 of the wrapper), each caught, and seven cases (G1–G7) that force a guard's own branch.
  - It reads, by counts: (1) the channel registry as `tools/channels.php` reads it; (2) messages on the accounts line
    since 5 Dec, by UTC day; (3) the older WhatsApp path's switches from the store row; (4) the in-process assistant's
    switches as the worker reads them, whether it answers on the accounts number, and which brain makes that answer;
    (5) the class of `accountBalance` over every client whose `accountOutstanding` is above 0.01.
  - **`shopbot_ai_url` is added to N-AC18's reading** (set or not only), although the row below did not list it: with it
    set the external brain makes the answer, and F-AC1's fix does not reach it (FAC1-CODE-02, §AC.16).
  - `--f-ac1` takes no client (with `--owes` or `--credit` it is refused) and names its own log,
    `account-answer-readings-f-ac1-<UTC>.log`. South Sudan runs only this.
- **Its header is corrected** (`1067099`). It called `--owes` *"N-AC1's control: which sign means owes"*, a framing AC-CK1 withdrew. The header and N-AC1's RESULT now say that `--owes` confirms the owing case and `--credit` reads the credit case.
- It is modelled on `scripts/part-e-readings.sh`.

**How it runs:**
- inside the plugin's container, as the book's owner;
- through a GET-only wrapper whose allow-list is `clients`, `clients/<id>`, `clients/services`, `invoices`, `payments`, `products`, `billing`, `suspend` and `options` (`scripts/account-answer-readings.php:188-189`);
- with the book opened read-only.

**What it prints:**
- counts, ids, key names, types and sign classes only;
- **never** a name, a phone number, a plan or product name, an amount or a message text;
- every run of 9 or more digits, masked;
- **an empty answer as INCONCLUSIVE, never as zero.**

**Its log** is mode 600, under `/root/dnb-sales/`. **Send back the log file (cat it), never a copy of the terminal.**

**Two readings need a client the owner picks.** Both are given by the uCRM page id:
- `--owes <id>`: a client with a known unpaid invoice. It re-reads the owing case, whose direction is already known.
- `--credit <id>`: a client in credit, if one exists.

**The direction of the sign is already known** (§AC.3.5). No reading below decides it. N-AC1 completes the credit case.

| | What it reads | What it prints | Why: what it decides |
|---|---|---|---|
| **N-AC18 (first; on both servers)** | The channel registry, as `tools/channels.php` prints it: whether the registry is in effect, and each line's role and `ai`. Inbound messages on the accounts line since 5 Dec. The older path's switches `wa_bot_enabled`, `wa_auto_reply_enabled` and `wa_accounts_autoreply_enabled`. `ai_tools_token` and `ai_shadow_compare`, set or not. The global `ai_enabled`. Whether the in-process worker runs on that install's accounts number. **The sign, by counts only:** over clients whose `accountOutstanding` is above zero, how many have a negative, a zero and a positive `accountBalance` | Switch values, set or not set, counts per day, and the sign counts | **F-AC1's exposure today, per tenant:** whether the accounts line's assistant answers, whether anyone writes there, whether the older path's balance reply can run. Hence the interim lever, and which of the two exists (AC-O15). **On South Sudan, whether its uCRM signs the balance as Uganda's does:** the 26 Sep reading is Uganda's only, and F-AC1's fix does not reach South Sudan's server until this agrees. South Sudan's server runs this section alone |
| **N-AC1** | `clients/{id}` for the two chosen clients. Then, over every live-service client: `accountBalance`, `accountOutstanding`, `accountCredit`, and whether unpaid invoices exist | For the two clients: the **sign** of each field (+, 0, −, absent). Over all: the count of clients per sign combination | **The credit case:** what a client in credit shows; whether `accountCredit` exists; the consistency check of §AC.7.3; that the owing case still reads as on 26 Sep |
| **N-AC2** | `invoices?clientId=` for the chosen clients, and a sample of 50 invoices | Counts per `status` integer, beside `amountToPay > 0` yes or no and `amountPaid > 0` yes or no | Which invoice status map holds (§AC.3.5 point 2; partial evidence for 0 to 4 already, `docs/39:71`); the unpaid filter; F-AC2 |
| **N-AC3** | `invoices?clientId=<owes>&limit=1` and `payments?clientId=<owes>&limit=1`, with and without `order`/`direction` | The returned ids only, and which is newer by date | Whether "last" can be read, and with which parameters |
| **N-AC4** | `clients/services` over all clients (repeats N-E1); one live service's keys | Counts per service `status` code: is code 3 present? For one live service: key names and types only (date fields, price fields, `hasIndividualPrice`) | The status map (point 3); which field is the monthly price (AC-O11); whether a "paid until" date exists |
| **N-AC5** (built in part) | Every client's record (the cache and live pages), under the five `phonesOf` keys and **every `contacts[].phones[]` entry** | **Phone counts:** clients per number of phones; numbers held by 2 or more clients under any key; how many numbers exist only in `phones[]`. **Mismatch counts:** live-service clients whose linked WhatsApp chats come from a number that is not their billing number; clients where the reminders' choice and the webhook senders' choice differ; clients whose `isBilling` contact is not the first contact with a phone. **Other holders by kind:** for numbers held by two or more clients, the other holder's kind: a client with a live service, a lead, an archived client, or a client of another organization. **On the `--owes` client:** does `clients?phone=` filter, and does `clients?search=` find a number held only on a second contact (yes or no) | The size of ID-A's "not the billing number" cost; whether the live search can serve rule (2); how much `phones[]` adds |
| **N-AC6** (built in part) | `client_search_index` against uCRM's client count, by kind | Counts: index rows and uCRM clients; in the index, archived clients, leads (including the plugin's own lead copies) and clients of each organization | Whether the sync is complete enough to feed AC's phone table, and which kinds of other holder rule (2) can see (§AC.5.1) |
| **N-AC7** | `billing_model` on Uganda; uCRM's settings endpoints | Its value. For each endpoint: whether it exists, and the presence and value of automatic suspension, its delay, automatic reactivation on payment and late fees (booleans and day counts only) | The state word (AC-D12); the resume sentence; *"no reconnection fee"* (AC-O5) |
| **N-AC8** | Products, and invoice lines over 90 days | Counts of lines whose description matches reconnection, reconnect, late, penalty or restore (the description pattern only) | Whether any fee is charged to resume (AC-O5) |
| **N-AC9** | `currencyCode` on clients and invoices | Counts per code | The currency rule (§AC.7.3) |
| **N-AC10** | Live-service clients per organization | Counts per organization id | The organization rule (AC-O14) |
| **N-AC11** | For each live-service client: the unpaid invoices and their sum, against `accountOutstanding` | Counts of clients with 0, 1, 2 to 4, 5 to 49, and 50+ unpaid invoices; the partly-paid count; **the clients where the sum agrees or disagrees** (never the amounts) | Whether §AC.7.3's consistency check would refuse often; the 4-line display; F-AC7 |
| **N-AC12** | Clients with two or more services | Counts of status mixes | Multi-service wording |
| **N-AC13** | VIP-tagged Uganda clients | Count | AC-O10's size |
| **N-AC14** | Inbound per line over 14 days from linked chats (repeats N-E3). Messages containing *owe, balance, invoice, bill, pay, paid, reconnect, suspended, disconnected*, and **each of AC-D17's words** | Counts per line, and per word | Where AC is needed (AC-O7); the expected volume; AC-D17's false-hit size |
| **N-AC15** | `sl_suspension_state` | Counts per `state`; how many belong to clients whose uCRM services read active | Whether a paused customer shows in uCRM at all; the kit-block refusal |
| **N-AC16** | The settings `tools_legacy_phone_match`, `ai_shadow_compare`, `ai_tools_token` (set or not), `shopbot_ai_url` (set or not), `wa_bot_enabled`, `wa_auto_reply_enabled`, `wa_accounts_autoreply_enabled`, `ai_handover_message` (set or not), **`contact_pay_url` (set in config, or only the built-in default)**, and Parts E's and U's switches | Values, or set / not set | That no loose matching is on; whether F-AC4's path is reachable; whether the pay-page line can appear; Part E's state; whether AC could be switched on at all (AC-D23). Whether an n8n bot still calls `customer_context` is in no setting, and goes to the owner (AC-O16) |
| **N-AC17** | Payments over 30 days | Counts per payment method, and how many were recorded by a user rather than by an automatic gateway or the plugin itself | How often the payment-claim hold will wait for a person |

**Not needed:** South Sudan's readings for AC itself, because AC is Uganda only (AC-O14). F-AC1's check N-AC18 is the exception, and runs on both servers.

---

## AC.15 Build plan (after 5.18.109; proposed for the first release after Part XT)

**F-AC1's fix is not a milestone of AC.** It is its own change, in the release AC-O15 chooses (§AC.16). AC's sign rule is the one that fix introduces.

| Milestone | What | Done when |
|---|---|---|
| **AC-M0** | `scripts/account-answer-readings.sh` and `.php`: built and rehearsed for N-AC1 to N-AC8 and N-AC15 (`3d9be04`). N-AC18 (`--f-ac1`) built and rehearsed (`1067099`). Still to build, each with weakened copies in the harness: N-AC5's and N-AC6's missing parts (§AC.14), N-AC9 to N-AC14, N-AC16 and N-AC17. The owner's runs, and the logs recorded | The readings are recorded, and the three maps are decided in this document |
| **AC-M1** | `AccountFacts`: the strict reader, the three maps as constants (the sign rule shared with F-AC1's fix), the consistency checks and the refusals. Tests with fictitious amounts only | Every (R) of §AC.7.3 has a case and a weakened copy |
| **AC-M2** | Identity: AC's phone table (a migration), its writers mirroring every index writer (AC-D6), and `AccountIdentity` (ID-A) | §AC.5.2's seven rows each have a case. The two senders' disagreement has a case. A client planted through each writer is found in both stores. The turn identity is byte for byte. Rules (2) and (3) use `CustomerIdentity::same`, with a weakened copy that uses the legacy match. Every kind of other holder (a lead, an archived client, another organization) refuses rule (2) |
| **AC-M3** | `AccountBlock::render()`, the settings and their refusals, the resume and unavailable texts, and the pay page by the configured-key rule | Layout cases, the money-off layout included. The 1,200-character trim and refusal. A default-only `contact_pay_url` leaves the line out |
| **AC-M4** | The worker: eligibility (§AC.4.3); AC's services read on the accounts line (AC-D19); the legacy sections removed with AC on (AC-D16); the history filter (AC-D18); the AC section and the lifted lines (§AC.4.4); `BrainContext`'s `account_shape` (AC-D20); the posture; marker handling; the guard's AC rules (AC-D8); AC-D17's check; the hand-over (AC-D21); the per-client hold (a migration); Part E's switch refused (AC-D22); the refusals and per-turn re-check of §AC.4.5 (AC-D23) | Cases for the order of §AC.4.3. An accounts-line turn becomes an AC turn only through AC's own read. A payment claim leads to a hold, which leads to a recorded payment. Part X and XT come first. Each lifted line, and the prompt byte for byte with AC off. A planted block and a planted reminder never reach the prompt. South Sudan byte for byte. Review 2's cases: a payment claim on one line, then an account question on another, places no money lines; a planted pre-AC accounts reply and a planted `'bot'` row never reach the prompt, with QF's full layout off; a value planted in `customer._raw` is not permitted; a block beside a payment fact with digits, with the pay page unset; a live quotation and *"how much do I owe"*; an accounts turn that is not identified keeps today's lines; a paused customer's fault on a non-AC turn; on a non-AC turn `account_shape` carries only `available`; a setting of §AC.4.5, or Part U off, degrades AC for the turn; each AC-D17 class. Review 3's cases: `wa_bot_enabled` written straight into the config while AC is on, past the refusals of AC-D23, puts no ACCOUNT section in the prompt, and no money lines before a held client; an accounts-line turn whose services read times out gets *"unavailable right now"*, never *"ask for their name"*; an outstanding figure of 0 while unpaid invoices exist puts no direction in the section; a live quotation plus `<<ACCOUNT>>` with money on sends the block; a block beside a figure from `ai_fact_prices`, or beside the kit tax note's figure, is refused; `<<ACCOUNT>>` under a hold that is not a payment claim places no block and hands over; a non-holding AC-D17 class beside a placed block hands over after it; *"this number is new to me"* plus `<<ACCOUNT>>` places no block; AC-D10's hold cases; a support-sender notice and an `'Auto-Reply (Support)'` row, planted on the turn's own conversation, never reach the prompt |
| **AC-M5** | Staff: `AlertService::accountAnswer()`, the Inbox hold indicator and *"Release account answers"*, `sales_followup.php show`, and the `ai_check` amount mask | Screen cases. `human_active` is never overwritten. The mask's weakened copy. Per-class keys: a fault hand-over, then a legal word within 30 minutes, sends a second alert. A `staff` alert never reaches the line's owner, and a message hitting `staff` and `money` sends the owner nothing that mentions staff. A `complaint` word sends the alert only, with no Inbox mark. The degraded alert names the setting. The two settings screens refuse while AC is on. The paused-service line reaches staff only |
| **AC-M6** | Release: the full suite, weakened copies, the review workflow, the deploy script (every switch off), the rehearsal, and the owner's switch-on steps | The rehearsal passes. The switch-on steps are printed as separate commands, **never a deploy and its rollback in one block** |

Each milestone is reviewed by two read-only reviewers before the next starts, as Parts E, U and V were.

---

## AC.16 Found while designing (recorded, not AC's to fix)

**F-AC1 — CONFIRMED: the live plugin reads `accountBalance` backwards in eight places.** This is a live defect in 5.18.108, not a question for Part AC. Recommended: fixed on its own (AC-O15 (a)), gated neither on AC nor on N-AC1.

**Status, 28 Dec: the fix is in 5.18.109, cut 3 (`3dceff8`; root docs/81 §R.5), not deployed.** The owner answered
AC-O15 *"Inside 5.18.109"* and approved its texts; it was built as M6 and re-cut as cut 2 (`d351a5b`). A review of cut 2
then found one behaviour the owner had not seen — the unread hand-over also filed a job for the field engineer — and the
owner chose *"Fix it in 5.18.109"*: M7, cut 3. South Sudan takes 5.18.109 only after N-AC18 has read its sign there;
**N-AC18 is built and rehearsed (29 Dec, `1067099`); running it on South Sudan's server is the next step there** (§AC.14).

**N-AC18 on Uganda, 30 Dec 13:43 UTC** (read only, installed `3767406`; root docs/07, the 5.18.109 entry): exit 0, every
reading made, 26 uCRM GETs. **The sign AGREES**: of 490 clients, the 26 that owe all have a negative `accountBalance`
(credit − outstanding), and the 25 read again alone give the same. Two facts for AC itself, recorded, not concluded
from: the accounts number's instance is the support number's, so its inbound is routed to support, and since 5 Dec it
holds 0 customer messages of 5,209 on every line, with no assistant answer there; and the older WhatsApp path answers
nowhere (neither `wa_bot_enabled` nor `wa_auto_reply_enabled` is on). So neither lever of AC-O15 is needed on Uganda.

**What the review of cut 2 left for a later release** (each recorded, none blocking Uganda's deploy):
- **FAC1-CODE-02 — the external brain gets no `balance_state`.** With `shopbot_ai_url` set, the assistant is the
  external brain, and `lib/ShopBotPayload.php` (unchanged since 5.18.108) sends `account.balance` and no state — 0 for a
  balance that was not read. The deploy's texts say the assistant's account answers change only where `shopbot_ai_url`
  is unset.
- **CRIT-4 — the older path's clear reply hard-codes a dollar sign** (*"$0 balance"*), carried from 5.18.108 into
  `balanceAnswer()`, while its other two answers use the tenant's currency. On Uganda a customer with a clear balance is
  told "$0".
- **The legacy `balance` fields stay 0 beside `balance_state` unknown** (`getAccount`, the Inbox and 360 APIs), as
  SAFETY.md's Known limits say (Part AC's to settle).

**Fixed inside 5.18.109 by M7, from the same review:** the unread hand-over files no field-engineer job and sends him
no WhatsApp (FAC1-CODE-01, the owner's answer); the test pins the escalation line after the unread reply (FAC1-CODE-03);
BalanceSign's docblock names the six readers that already used a cent and the three that compared with 0
(FAC1-CODE-04); SAFETY.md's rule 7 is scoped to the readers F-AC1 fixed (RECORDS-2).

**The evidence** (MEASURED, read only, on the live Uganda install, 26 Sep).
- The journey audit read uCRM live through the plugin's own client (`scripts/journey-audit.sh:354-355`).
- The client it followed had one unpaid invoice and no payment. Its `accountBalance` was **negative**, equal in size to that invoice. Its `accountOutstanding` was the same amount, **positive** (root `docs/37` §B `:59` and §I `:486`; `docs/38:363`; `docs/39:72`).
- **On this uCRM, a negative balance means the customer owes.**
- Draft 1, and both research files, missed this reading.
- **The reading is Uganda's only** (root `docs/37`). South Sudan's uCRM sign has never been read. N-AC18 reads it, by counts, on South Sudan's server before the fix reaches that server. If it disagrees, the fix needs a rule per tenant, decided then.

**The readers that treat positive as owed, and are therefore backwards:**

| Reader | What it says | Who sees it | Tenant | Its switch |
|---|---|---|---|---|
| `DishNetTools::getAccount`'s `owes` and `in_credit` (`R/lib/DishNetTools.php:310-311`; live `:263-264`) | `owes` when the balance is positive | **Only `ai_tools.php` `account`'s caller**, the external brain, for any `client_id` (`R/ai_tools.php:122-125`). The in-process prompt never renders these flags: the ACCOUNT block tests `balance` itself (next row, `R/lib/DishNetAiBrain.php:1969-1973`) | Both | `ai_tools_token` |
| The ACCOUNT block (`R/lib/DishNetAiBrain.php:1972`; live `:1921`) | *"<amount> OWED by the customer"* for positive; *"in CREDIT"* for negative. The role says *"State amounts exactly as given"* (`:1195`). With a live quotation, Part K says to answer *"how much do I owe"* from ACCOUNT (`:755`) | The model, on the accounts line | Both | None of its own: the accounts line's assistant. The registry row's `ai_enabled` (a1) or the global `ai_enabled` (a2), AC-O15 |
| `CustomerDataTools::get_my_balance` (`R/lib/CustomerDataTools.php:389`) | `owed` for positive. Its thresholds were copied from the legacy prompt (`:377-380`) | The older auto-reply AI (`ClaudeWaClient`), and the shadow compare, which only logs | Wherever its switches are on | `wa_bot_enabled` or `wa_auto_reply_enabled` (on accounts, also `wa_accounts_autoreply_enabled`); `ai_shadow_compare` |
| `WaAutoReplyService::accountsBalance` (`R/lib/WaAutoReplyService.php:542-557`) | Fixed customer text. An owing customer is told *"you actually have a credit"*. A customer in credit is asked to pay and to *"send 2 to confirm"* | Customers, on the older WASender/WhatsML path | Wherever its switches are on | As the row above |
| The staff Inbox chat header (`R/tabs/engage/wa_inbox.php:359-362`, fed by `R/includes/api/api_whatsapp.php:382`) | *"Owes"* in red for positive; *"Credit"* in green for negative | Staff, on **every linked chat** | Both | None |
| The staff collect-payment screen (`R/tabs/sales/collect_payment.php:946-947`, the client picker; `:1007-1008`, the chosen client's card) | A positive balance in red as *"owes"*, a negative one in green as *"credit"*. It reads the index's raw balance (`R/cron_sync.php:494`; `R/tabs/sales/collect_payment.php:415-429`) | Staff **collecting money**: a customer who owes shows as in credit, and one in credit as owing | Both | None |
| The support app's CRM bar (`R/pwa/support.html:758-768`, fed by `wa_crm_client_info`, `R/includes/api/api_whatsapp.php:382`) | *"<amount> owing"* in red for a positive balance; *"Clear"* in green otherwise. A customer who owes shows *"Clear"* | Staff in the support app (`public.php?page=pwa`, `R/includes/routes.php:14-16`), on a chat linked to a client | Both | None |
| The support app's customer-360 sheet (`R/pwa/support.html:1077-1081`, fed by `wa_customer_360`, `R/includes/api/api_whatsapp.php:969`) | A positive balance in red, as a minus amount; anything else as zero, in green. A customer who owes shows zero: the debt is hidden | Staff in the support app | Both | None |

**The search for more.**
- **The first search,** made while the fix was drafted, found readers in PHP files only (`wip/f-ac1/notes.json`). It found the sixth reader. It also recorded `wa_customer_360` as having no reader in the repository, which is wrong.
- **Review 3 found readers 7 and 8,** in the support app's HTML (code-AC3-C1).
- **The sweep of 27 Dec** searched every file type in the plugin (PHP, HTML, JavaScript, Twig, JSON, SQL, shell and the rest), from where the balance is read and from where a sign is judged. A critic reconciled the two searches (`wip/f-ac1/README.md`, *"The reader sweep, 27 Dec"*; `wip/f-ac1/sweep.json`). It found these eight live readers and no ninth. All eight are byte-identical at `3767406` and `d8aa5ce`, and none is gated by tenant.
- `ShadowCompare::state` (`R/lib/ShadowCompare.php:332-336`) keeps its own copy of the old labels, but only compares two buckets for equality, so its verdicts do not change; it only logs.

**Not live, recorded:**
- `R/lib/GptWaClient.php:197-241` (dormant: its callers pass a minimal context) and `R/lib/ClaudeWaClient.php:321-373` (dead: the context is stripped first) label a signed value *"Outstanding balance"*.
- **Copies outside the plugin carry readers 1 and 2:** `dishnet-ai/` (an older fork, not in the production plugin listing, `docs/55:206`), `hybrid-plugin/` (a staging copy) and the root `dishnet-hybrid-sudan.zip` (a 5.2.3 build). The fix reaches none of them. Any of them would bring the defect back if it were installed.
  - **The records disagree on `dishnet-ai/`.** The repository's root `CLAUDE.md` calls it a plugin running on the DishNet server; `docs/55:206` says it is not in the production listing. If it is installed, readers 1 and 2 are live there too (`dishnet-ai/lib/DishNetTools.php:263-264`; `dishnet-ai/lib/DishNetAiBrain.php:306`). To confirm on the server.

**Probably not shown on Uganda; to confirm on the server.** Where `client_search_index` is the structured table (migrations 054 and 074), the index carries no `bal` and no `search` key (`R/lib/ClientSearchIndex.php:7-10`).
- So reader 6's search labels read nothing, and `c.search.indexOf` throws (`R/tabs/sales/collect_payment.php:930`). They show only through the empty-index fallback (`:420-430`).
- `customer_lookup`'s list does the same (`R/tabs/support/customer_lookup.php:248`); its colour reads the sign the right way (`:261`).
- The fix covers reader 6 all the same.

**Tests that pin the backwards direction,** and change with the fix: `R/tests/test_ai_brain.php:150, 154`; `R/tests/test_brain_customer_tools.php:180, 194-195`; `R/tests/test_customer_data_tools.php:109`.

**The readers that treat negative as owed, and are therefore right:**
- `R/webhook.php:449`: the customer-facing *"Remaining credit"* in the auto-paid invoice notice. It is reachable only when an invoice at status 1 or 2 is fully paid, so in practice probably never.
- Retailer wallets: `R/cron_wallet_sync.php:15-18, 176-177`; `R/main.php:371-372`; `R/includes/post/post_sync.php:231-233`.
- Phantom-revenue warnings: `R/includes/api/api_retailer.php:108-110`; `R/includes/post/post_field.php:903-905` (*"Negative = owes money"*).
- The agents' virtual *"Outstanding Balance"* line: `R/includes/api/api_retailer.php:792-808`.
- Staff screens: `R/tabs/admin/ceo_dashboard.php:84`; `R/tabs/support/customer_lookup.php:334, 338`; `R/tabs/support/service_status.php:44`.
- The plugin's own fake uCRM: `R/tests/fixtures/fake_ucrm_shadow.php:74`.

**The pass-through readers, which never interpret the sign in this repository:**
- `R/includes/api/api_public.php:96` (`customer_context`) returns the index's raw balance to the n8n bot. What n8n does with it is outside this repository.
- The index's balance field, `crm_client_inspect` and the caches.

**Not affected:** every live pause, suspend and resume path. They read `accountOutstanding(Raw)`, and invoices' `amountToPay` at statuses 1 and 2 (`R/webhook.php:1921-1925, 2226, 2328`; `whUnpaidInvoiceFacts`; `InvoiceReminders`). Those values are never negative. The sweep found every reader of `accountOutstanding` right, the three uCRM e-mail templates included.

**The guard cannot catch it.** It checks an amount's size, not its direction.
- The balance's size is permitted by the walk of `account` (`W:1231-1233`).
- The quoted floor also permits `abs(balance)` (`W:2445`).

**Exposure today.**
- **Through the assistant.** Accounts-line inbound was *"none at all in 14 days"* in both readings (3 Dec and 5 Dec, `docs/81:3868, :3896`), and has not been read since.
  - But each case is a wrong statement about money that nothing stops.
  - The likeliest writers there are the customers its own messages just reached. Invoice notices, receipts, reminders and the pause WhatsApp are all sent from the accounts number (`R/lib/NotificationService.php:718, :798, :945`; `R/webhook.php:1996-2018`). The pause WhatsApp even invites *"Already paid? Reply …"*.
  - Those are mostly customers who owe: exactly the case the block gets backwards.
- **The staff Inbox header and the support app mislabel every linked chat now,** support included, where linked chats carry mostly 40 to 80 messages a day. The support app shows a customer who owes as *"Clear"*, or as zero. **Staff answering billing questions, and staff collecting money on the collect-payment screen, are the larger exposure.**
- **South Sudan is not exempt.** The Inbox header, the collect-payment screen and the support app affect both tenants. South Sudan's accounts number is affected wherever it runs the in-process assistant.

**Recommended:**
1. **Fix it on its own, in the next release, without waiting for Part AC or N-AC1.**
   - Use one shared sign rule (negative owes, by the reading) in eight places: `getAccount`, the ACCOUNT block, `get_my_balance`, `accountsBalance`, the Inbox header, the collect-payment screen and the support app's two panels. The screens draw a state computed on the server (`balance_state`), never the raw number.
   - **Carry an UNKNOWN state from the read,** wherever a read can fail (F-AC11).
   - **Drafted, not applied:** `wip/f-ac1/` (commit `4a1bcb2`) holds `BalanceSign`, the edits for the first five readers and a test with nine weakened copies, checked in memory (43 of 43). Still to add, each with its own weakened copy: the collect-payment screen, the support app's two readers, and F-AC11's UNKNOWN state. The three tests that pin the backwards direction change with it.
   - Add tests with fictitious amounts, and a weakened copy for each.
   - AC-O15 asks when.
2. **Now, read only: N-AC18 on each server** (built and rehearsed, `1067099`; §AC.14). Uganda: done 30 Dec, the sign AGREES (§AC.16). South Sudan: not yet. It reads the accounts line's assistant switch, its inbound since 5 Dec, the older path's switches, the global assistant switch, and the sign by counts.
   - **No setting turns the account block off by itself.** `getAccount` runs for every identified, unambiguous accounts turn (`W:677-683`).
   - **No screen or command switches off one department line's assistant.** Settled from code (Review 2, AC2-R11):
     - the registry row has an `ai_enabled` (`R/lib/ChannelContext.php:67`; `R/lib/ChannelRegistry.php:253`), but its only writer, the sales-numbers screen, refuses department numbers: *"The department numbers are changed under Numbers, not here"* (`R/lib/SalesNumbersAdmin.php:269-276, 456-461`). `tools/channels.php` only prints (`R/tools/channels.php:84`);
     - with the registry off there is no per-line switch at all: `EvolutionApiService::aiRefusal` then returns `''` (`R/lib/EvolutionApiService.php:263-266`).
   - **So there are two levers, and the owner chooses in AC-O15:**
     - **a one-off registry write** for the accounts row: its own reviewed command, with its rollback printed separately, never in one block. It works only while the registry is in effect, which N-AC18 reads;
     - **the global `ai_enabled`** (`R/run_worker.php:33`; the AI setup screen, `R/tabs/engage/wa_ai_setup.php:88`). It stops the assistant on every number, sales and support included. On Uganda it also stops what that worker carries: the voice-note acknowledgements, Part X's assistant-off alerts to salespeople (`R/cron/event_processor.php:61-64`), and the uCRM lead sync where it is on, which runs in the same process (`R/run_worker.php:45-51`). The media worker stops too (`R/lib/MediaPolicy.php:68`).
   - Either is used only if N-AC18 finds the accounts line's assistant on, with traffic.
   - Draft 1's *"the account block is switched off"* does not exist as a setting.
3. **Tell staff now to read balances in uCRM itself,** not in the Inbox header, on the collect-payment screen or in the support app. Recommended whatever AC-O15's answer (§AC.12.2, step 1).
4. **N-AC1 then completes the picture:** the credit case, whether `accountCredit` exists, and the counts. It no longer decides the direction.

**The other findings:**
- **F-AC2 — the customer portal's invoice status map** (`R/lib/CustomerAccountService.php:206-216`) reads 1 as a draft.
  - So `billing()` would leave an unpaid invoice out of *"outstanding"*.
  - The reading of 26 Sep (an unpaid, numbered invoice at status 1, nothing paid, `docs/39:71`) is partial evidence that the 0-to-4 map holds, and so that F-AC2 is real.
  - N-AC2 confirms the other codes. Staff and customer-app scope.
- **F-AC3 — the guard walks `_raw`** on support and accounts, so every scalar of the full uCRM records is permitted there. With AC on it closes only once `customer` carries no `balance` or `_raw` and `services` is not set (AC-D16), and a case proves it (§AC.7.5). With AC off, it stays until B3.5.
- **F-AC4 — `ai_tools.php`'s `customer`, `services`, `account` and `invoices` tools accept any `client_id`** (Review 3, code-AC3-C13).
  - `customer` returns the client record, with its raw balance and the whole `_raw`; `services` the plan and status; `account` the account; `invoices` the invoices (`R/ai_tools.php:112-130`; `R/lib/DishNetTools.php:141-152, 639-650`).
  - The header rule, that the id must come from `identify_customer`, is not enforced.
  - The tools are off unless `ai_tools_token` is set (N-AC16).
  - `account` also carries F-AC1's sign until the fix.
- **F-AC5 — `dnb-ai-check.sh` masks phones, e-mails and kit numbers, but not amounts or names.** It must mask amounts before AC is switched on.
- **F-AC6 — the turn identity's one-phone index.**
  - A number on A's first contact and B's second contact is identified as A, on every turn, every number, and both tenants.
  - AC closes this for its own turns only (AC-D6). Widening the index for every turn is its own decision.
- **F-AC7 — the pause e-mail's *"Amount to resume"* sums at most 10 unpaid invoices** (`R/webhook.php:509-521`).
  - An eleventh invoice would be left out.
  - The pause WhatsApp states no amount and is not affected.
  - N-AC11 shows whether any client is near that.
- **F-AC8 — two prompt rules disagree on billing.**
  - Support says *"point them to accounts"* (`R/lib/DishNetAiBrain.php:1212-1213`).
  - Sales says *"never send them to a different number"* (`:1185-1187`).
  - With AC on, support's line can no longer fire (§AC.4.4). With AC off, the contradiction stays.
- **F-AC9 — `whUnpaidInvoiceFacts`'s docblock is stale.** It says the fallback amount *"is what WhatsApp prints"* (`R/webhook.php:500-506`). The pause WhatsApp prints no amount.
- **F-AC10 — the older gateway marks a client "Suspended" whenever `isActive` is false** (`R/lib/UcrmCustomerDataGateway.php:44-45`).
  - `isActive` was false for 92 of 93 clients, including clients with an active service (`docs/39:134-138`).
  - Wherever the older auto-reply path is switched on, a paying customer can be described as suspended (N-AC16).
- **F-AC11 — a failed uCRM read is shown as *"clear"*.** It is sign-independent, and live in 5.18.108. The sweep names it F-AC4 (`wip/f-ac1/README.md`); F-AC4 here is already `ai_tools.php`'s.
  - `wa_crm_client_info` and `wa_customer_360` start the balance at 0, and keep it when the live read fails (`R/includes/api/api_whatsapp.php:378, 939`). So the Inbox header, the support app's bar and its 360 sheet show *"clear"* for a customer whose account could not be read.
  - The older accounts auto-reply keeps the index row when the live read fails (`R/lib/WaAutoReplyService.php:675-681`), and reads its missing balance as 0 (`:542`). The customer is then told the account is all clear.
  - **What the fix must do:** carry an UNKNOWN state from the read itself, never inferred from 0. An UNKNOWN balance is never shown as clear, to staff or to a customer. The drafted `BalanceSign::state()`, keyed on the number alone, would still say *"clear"* there (`wip/f-ac1/edits-d8aa5ce.txt`).
  - Each reader needs a case for a failed read, with a weakened copy that infers *"clear"* from 0. It ships with F-AC1's fix (AC-O15), and touches both tenants.

---

## AC.17 Known limits

- **A reassigned number, a shared handset or a SIM swap** gets the block. That is the same number that already receives the invoice notices and reminders, and the block shows more than they do (§AC.6.2). Only AC-O4 (b) or ID-C would narrow this. AC-O4 stands at (a); its re-confirmation is open (§AC.19.2).
- **A customer who writes from a number that is not their billing number** gets the assistant on everything else, and a colleague for their account. The remedy is uCRM's contact order: make the number they use the first contact's phone.
- **A payment made but not recorded** shows only as the hold's line, and only once the customer says they have paid.
- **A dispute raised outside this chat arms nothing.** Only a dispute written in this chat arms AC's hold (AC-D10). One raised by phone, by e-mail, with a colleague, or before AC was switched on is not in uCRM, so the resume sentence can overstate what resumes the service: the published terms say a disputed amount does not pause service while the rest is paid (`R/profiles/uganda.json`, `legal.terms_text.billing`).
- **The block is in English.** The model's sentences may follow the customer's language.
- **Voice notes and media** follow today's paths (E9). A voice turn is never an AC turn, so a spoken account question gets a hand-over.
- **A hold other than a payment claim must be released by a colleague.** Until then, that client gets no block on any line (by design). A payment-claim hold shows the block without money lines, and ends on a newer recorded payment or a release. The assistant still answers their other topics.
- **A paused customer whose turn is not an AC turn** is not told the service is paused. They get the line's fault rules and a hand-over, and staff are told (§AC.4.2).
- **Every existing customer's turn on an AC line costs a live client read**, faults and greetings included (AC-D5).
- **The n8n bot's `customer_context`** is outside AC-O3 until AC-O16 is answered (§AC.4.5).
- **The money lines wait for the readings.** Until the money-line readings are recorded (N-AC1's credit case, N-AC2, N-AC3, N-AC4 and N-AC11; §AC.6.2), and F-AC1's sign rule is shared, the money lines cannot be switched on.
- **What "paused" means in uCRM here has never been seen** (N-AC4, N-AC15). The first real pause is the first live test of the state words, and of posture 3 on faults. Part U's `other` standing remains the first signal of a surprise.
- **Code cannot tell a catalogue price stated as "your price" from the customer's own.** The posture forbids it, and the guard permits only catalogue prices on an AC turn. A customer on an individual price could still be told the plan's catalogue price as theirs.
- **A number under 5 digits, written with no currency, is still not read on an AC turn** (AC-D8 rule 1). The model has no account figure to type, so this is mainly a figure the customer typed and the model echoed.
- **Figures the customer or a colleague typed in the chat reach the AI provider,** as they do today (§AC.13).
- **On sales lines, a non-AC identified client is still labelled "Existing customer"** to the model, from the standing. That is live today, and AC does not change it.
- **AC-D17's words can hit falsely** (*"extension"*). A false hit costs one hand-over, and a hold for the classes that arm one, never a disclosure. Switching AC off is the only lever (§AC.12.1).
- **Another person's account, beyond the `identity` words, rests on the model** (AC-D17). *"I am writing for my brother"* uses no listed word, because such words also start ordinary sales. The model's `<<ESCALATE account>>` is then the only guard.
- **Where another client holds the number in AC's table,** the turn-identity client's name still reaches the model, and the chat is not marked ambiguous (§AC.5.2). No account content travels with it.
- **A degraded turn** (AC-D23) gives no account answer to anyone until the setting is put back. Staff are alerted.

---

## AC.18 Decisions taken in this design (each goes through review)

| Id | Decision | Reason, in one line |
|---|---|---|
| AC-D1 (amended) | AC never gives the model an account figure, in its section or in the replayed history; code places the figures | It cannot misstate what it never had. What the customer and colleagues typed is stated as a limit |
| AC-D2 | One block, always the same fields; the model chooses only whether | Deterministic, testable, every figure traceable |
| AC-D3 | A new strict reader; the older gateway untouched; on sales and support it validates Part U's rows rather than re-reading them | The gateway serves a live path, and its invoice read has no filter or order |
| AC-D4 (amended) | Any doubt refuses the whole block, and the turn hands over; a refusal follows only a placed `<<ACCOUNT>>`, and records that disagree get their own sentence and alert | QF's rule: refuse rather than guess |
| AC-D5 (amended) | Live reads, no cache, 3 s / 5 s each, 15 s in all for AC's own; the invoice and payment reads only after `<<ACCOUNT>>`, except the payment read before the model while a payment-claim reason stands; the cost on every linked turn stated | A just-recorded payment shows; the cost is counted, not assumed |
| AC-D6 (amended) | AC's own table of every phone, `contacts[].phones[]` always included, mirroring every index writer; the turn identity byte for byte | Proves "no other client holds it" without changing every turn |
| AC-D7 (amended) | A typed name, account number or invoice number never unlocks anything, unless the owner chooses AC-O4 (b) on re-confirmation | `CustomerIdentity`'s rule; a check would be a new design |
| AC-D8 (amended) | On AC turns: every amount shape is read; only catalogue prices and the operator's public text are permitted; no digit when the block is placed, except the payment fact verbatim, by a new matcher. Draft 1's rule 3 is dropped | Closes the guard's blind spots for these turns, and still lets an upgrade be quoted |
| AC-D9 | ESCALATE wins over ACCOUNT; ACCOUNT never goes with QUOTATION; ACCOUNT on a non-AC turn hands over | One outcome per reply |
| AC-D10 (amended) | A hold per client, read and armed on every line whatever the standing, recording each reason; armed by a payment claim, a binding request or a doubt, never a plain complaint; a newer recorded payment, read before the model, lifts claim reasons only; a colleague lifts all; never a timer; a store that fails holds | Never restate a balance the customer says they paid, on any line |
| AC-D11 | Former customers and ended services get no account answer | E2; reconnecting an ended service is a sale |
| AC-D12 | "Paused, payment due" under prepaid, "suspended" otherwise; never "blocked" | The published terms' own word |
| AC-D13 | Services on O15's excluded plans are listed (the owner may overrule) | O15 governs selling, and invoices include them |
| AC-D14 | No proactive account message | `FollowUpPolicy`: provenance decides content |
| AC-D15 | Logs carry the conversation id and an outcome code only | SAFETY does not rule on amounts; AC does |
| AC-D16 (amended) | With AC on, no legacy ACCOUNT or THEIR SERVICES section on any Uganda support or accounts turn, and no `customer.balance`, `customer._raw` or `services` in the context; `getAccount` not called; byte for byte with AC off | Otherwise AC-O3 does not hold on non-AC turns, and two money paths meet in one prompt |
| AC-D17 (amended) | A check on the customer's own words, every word in one of twelve named classes, `identity` included, on every turn whose identity names one client, with AC on; `complaint` only alerts staff; `staff`, `outage` and `visit` hand over without a hold; one alert per class | Today no inbound WhatsApp text is scanned; these must reach a person whatever the model writes |
| AC-D18 (amended) | With AC on, stored AC blocks, plugin notices, earlier accounts-line replies and the older path's rows replay only as fixed placeholders; AC records its own block boundary | Every turn replays 20 messages, outbound ones included, with their amounts |
| AC-D19 (new) | AC's own strict services read on the accounts line | Otherwise the standing there stays `unknown`, and no turn can be an AC turn |
| AC-D20 (amended) | One `BrainContext` key, `account_shape`: enumerated words and small counts only; `to_pay` carries no direction; on a non-AC turn, `available` only | Sales lines are on the contract, which carries no account content |
| AC-D21 (amended) | AC's own hand-over: a new alert method in Part E's shape, keyed per reason class with a 30-minute cooldown; the Inbox mark never over `human_active`; an alert-only form for a plain complaint | `Handover::escalate`'s alert is generic, and it overwrites `human_active` |
| AC-D22 (new) | Part E retired by its switch (refused on), its code left in place | AC-O1 (b); removing code adds risk for nothing |
| AC-D23 (amended) | AC refused while another path can give account content without the billing-number rule (§AC.4.5); the two screens that write those settings refuse while AC is on; a setting found on degrades the turn, and never switches AC off | Otherwise AC-O3 holds on AC's turn only; a failed re-check must fail toward a colleague, never toward disclosure |
| AC-D24 (new) | Part K's floor judges the block, and excuses exactly the block's own figures, built from the block on any line | Otherwise a live quotation throws away every block with money lines |

---

## AC.19 Questions for the owner

### AC.19.1 Answered, 27 Dec (options kept as the record)

| | Question | Options | Answer |
|---|---|---|---|
| **AC-O1** | Part E (28 Nov) says existing customers get one fixed reply, then staff, *"not the assistant"*. What should change? | (a) Account questions to the assistant; everything else stays as Part E decided (draft 1's recommendation). (b) The assistant answers existing customers on everything. (c) Keep Part E whole: no account answers where existing customers write | **(b), "AI answers everything".** Faults and complaints included; Part E's fixed reply is replaced; what binds the company remains a hand-over. §AC.4.2 says what it changes, and how the design meets its risks |
| **AC-O3** | When does a WhatsApp number count as "this customer" for an account answer? | **(a) Only the client's billing number, held by no other client.** (b) Today's identity, as the accounts number uses. (c) Only chats a colleague has confirmed once | **(a), as recommended.** The owner's words say "uCRM"; it is the plugin's own WhatsApp senders (Names, AC-CK22) |
| **AC-O4** | May a matched customer see amounts without a further check? | **(a) Yes: plan, state, what is to pay, each unpaid invoice, last payment.** (b) Plan and state now; amounts after they send one of their invoice numbers. (c) Plan and state only; amounts always from a colleague | **(a), as recommended**, on draft 1's rationale. **The corrected rationale:** reminders and notices each carry one invoice's amount; the pause WhatsApp carries none; the total and the full list are new on WhatsApp (§AC.6.2). **Asked again (§AC.19.2)** |
| **AC-O5** | What is "the amount to pay to reactivate"? | **(a) The total still to pay on unpaid invoices, shown only when it matches uCRM's own outstanding figure.** (b) uCRM's outstanding figure alone. (c) No figure; a colleague confirms | **(a), as recommended**, on draft 1's rationale. **Corrected, with AC-O4's:** it is the pause **e-mail**'s *"Amount to resume"*, sent to the billing e-mail contact. The pause WhatsApp names no amount (§AC.8.2). **Asked again (§AC.19.2)** |

### AC.19.2 Open (the first option in each row is the recommended one)

| | Question | Options | Why the first |
|---|---|---|---|
| **AC-O2** (answered 31 Dec: (a)) | 5.18.109's printed steps (O-4, RD22) switch Part E (H0) and Part U (H0b) on together, next. With AC-O1 answered "AI answers everything", Part E's fixed reply would keep existing customers from the assistant until AC ships, and then retire. What should happen until Part AC is built? | **(a) Part U now (H0b alone); Part E left off.** (b) As printed: Part E and Part U together now; Part E switched off when AC ships. (c) Neither until AC | (a) keeps today's live behaviour for existing customers, which is what AC-O1 chose: in 5.18.108 there is no Part E, and the assistant already answers them. It adds U's truthful standing, so no paying client is called "Prospect" (F-D). (b) would deliver the opposite of AC-O1 for weeks or months, with alerts on the order of tens a day (`docs/81` §Y), and then be undone. It re-decides U2 (`docs/81:4647`): U2's reason was that, with Part E on, the assistant would mostly meet former customers, leads and registered clients. With Part E off, it meets existing customers too, and U makes their standing truthful as well. 5.18.109 itself is not changed |
| **AC-O4 and AC-O5** (asked again) | AC-O4 (a), amounts with no further check, and AC-O5 (a), the total of unpaid invoices as the amount to resume, were chosen on a reason that was wrong. Today no WhatsApp message carries the total owed or the full list of unpaid invoices: the pause WhatsApp names no amount (`R/webhook.php:1996-2018`), only the pause e-mail names an amount to resume, and each reminder or notice carries one invoice. So AC would newly send, on WhatsApp, the total and the full unpaid list. Is (a) still the choice for both? | **(a) Yes, keep both answers: the block shows the total, each unpaid invoice and the last payment, and the total is what resumes a paused service.** (b) AC-O4 (b): plan and state now; amounts only after the customer sends one of their own invoice numbers. (c) AC-O4 (c) and AC-O5 (c): plan and state only; amounts always from a colleague | The billing number already receives each invoice's amount, one at a time, and each payment's. A further check adds friction for every customer, and many will not have an invoice number to hand. The residual risks are the reminders' own: a reassigned number, a shared handset, a SIM swap (§AC.6.2, §AC.17). The answers stand until the owner says otherwise |
| **AC-O6** | A customer in credit asks what they owe. | **(a) "Nothing to pay now" and the credit amount; refund requests go to a colleague.** (b) "Nothing to pay now" only | A mature account team says what the credit is, and the line appears only when two uCRM fields agree |
| **AC-O7** | On which numbers? | **(a) Every Uganda number where existing customers write: sales lines, support and accounts.** (b) Support and accounts | The readings show existing customers write to support, not accounts. (a) needs one new `BrainContext` key for sales lines (AC-D20); (b) needs no contract change |
| **AC-O8** | Plan changes from an existing customer. | **(a) Upgrades and an extra connection stay a normal sale, as today; downgrades and cancellations go to a person.** (b) Every plan change goes to a person | That is the live rule for existing customers, and the quotation already prices from uCRM |
| **AC-O9** | Who is told on an account hand-over? | **(a) The line's hand-over setting, as every hand-over and Part E's alert; except a complaint about a member of staff, which goes to the central desk only.** (b) Always the central desk | One routing rule for staff, already decided in E10. The exception exists because the line's salesperson may be the person complained about (Review 2, AC2-R6) |
| **AC-O10** | VIP clients. | **(a) No account answers; a colleague answers.** (b) Account answers without the paused and resume lines | Their suspension is silent by design, and an automatic answer could say "paused" |
| **AC-O11** | Show what the customer pays a month? | **(a) Only once the reading shows which uCRM field holds the price they actually pay.** (b) Never; the plan name only | An individual price and the plan's price can differ, and a wrong monthly figure reads as a promise |
| **AC-O12** | When does AC ship, relative to Part XT? | **(a) In the first release after Part XT, switched on after XT.** (b) Before XT, relying on Part X's list and a fresh "no client is tagged" confirmation | A tagged client must never get an account answer, and XT is the only automatic hold for the tag |
| **AC-O13** | Switch on all at once? | **(a) Plan, state and the pay page first; amounts after a week's sampled check.** (b) Everything at once | The amounts rest on five readings (N-AC1's credit case, N-AC2, N-AC3, N-AC4 and N-AC11; §AC.6.2), and are the costliest thing to get wrong |
| **AC-O14** | Which customers? | **(a) Uganda only, the quoting organization only; South Sudan unchanged.** (b) Uganda, every organization | As Parts E, U, V and QP. South Sudan charges fees Uganda does not |
| **AC-O15** | F-AC1: the live plugin reads the balance backwards in eight places, and shows a failed read as *"clear"* (F-AC11). An owing customer can be told they are in credit, and the staff Inbox header, the collect-payment screen and the support app show a customer who owes as in credit or clear. When is it fixed, and what happens meanwhile? Whatever the answer, staff are told now to read balances in uCRM itself (recommended, §AC.12.2 step 1) | **(a) On its own, in the next release. If the read-only check (N-AC18) finds the accounts line's assistant on with traffic, one of two levers: (a1) a one-off, reviewed registry write that switches off the accounts line's assistant alone, which works only while the registry is in effect. Customers who write to the accounts line then get no reply and no hand-over alert, and staff must watch the Inbox for that line; the plugin's notices continue (`W:1811-1819`; `R/lib/AutomationPolicy.php:17-18`; `R/lib/NotificationService.php:1985`); or (a2) the global assistant switch, which stops the assistant on every number, sales and support included, and on Uganda also the voice-note acknowledgements, Part X's alerts to salespeople, the uCRM lead sync and the media worker (§AC.16).** (b) A new cut of 5.18.109 with the fix. (c) With Part AC | It is a live defect with a known direction on Uganda, and it needs no AC reading there. No screen switches off one department line (§AC.16), so (a1) is a new command and (a2) costs every line. (b) starts 5.18.109's release suite again; and wherever 5.18.109 reaches South Sudan's server, N-AC18 must first be built, rehearsed and run there, since the fix reaches that server only after its sign read agrees. (c) leaves it live until AC ships |
| **AC-O16** (new) | The n8n sales bot can read a customer's plan, status and raw balance from the plugin (`customer_context`), matched on the last nine digits of the number, with no billing-number rule (§AC.4.5). Does an n8n bot still call it? | **(a) If none does, it is retired in AC's release, as a change of its own, and AC is switched on only after that. If one does, AC-O3 is stated not to cover the bot, and whoever runs it is told the balance carries F-AC1's raw sign.** (b) Leave it as it is, and state that AC-O3 does not cover it | AC-O3 says anyone but the billing number gets a colleague. This path answers a shared number with one client's plan and balance. The plugin does not log its calls, so only the owner can say whether it is used |
| **AC-O17** (new) | The owner's list of what binds the company (AC-O1) names a payment claim, a dispute, a waiver, more time, a refund, a downgrade or cancellation, and another person's account. The design adds hand-overs, each after the assistant's reply, when the customer's words name the law, a regulator, fraud or a member of staff, report an outage in the area, or ask for a technician or a visit (AC-D17). A plain complaint word only alerts staff. The class `identity` (another person's account, or a number new to the writer) carries the owner's own item, and hands over under either option. Are these added hand-overs wanted? | **(a) Yes, as designed.** (b) Only the owner's list hands over; the added classes only alert staff, as a plain complaint does | The assistant still answers the fault or the complaint first; the hand-over follows its reply. Support already hands over for a technician (`R/lib/DishNetAiBrain.php:1199-1211`). A legal threat, a regulator, fraud and a complaint about staff are what a mature team gives to a person. Under (b), they would reach staff only as an alert, with the assistant still holding the chat |

---

## AC.20 Review 1 (draft 1, one read-only checker, 27 Dec)

**27 findings: 1 blocker, 10 important, 16 minor.** Each is corrected in place in draft 2.
- **What the checker confirmed as written** includes the identity function, the index, the prompts, the guard, the status maps, Part E's facts, `PaymentClaim` and the inbound readings. The byte-identical files are listed under Paths.
- **Its F-AC1 analysis** is taken into §AC.16 whole.

| Id | Severity | Finding | Corrected in |
|---|---|---|---|
| AC-CK1 | **blocker** | The sign of `accountBalance` was already read on the server (26 Sep: negative = owes; `docs/37` §B and §I, `docs/38:363`, `docs/39:72`). F-AC1 is confirmed, not "if N-AC1 confirms" | §AC.3.5 point 1; §AC.6.2; §AC.12; §AC.14 (N-AC1 reframed); §AC.16 F-AC1 |
| AC-CK2 | important | Five readers treat positive as owed, not three: also `WaAutoReplyService::accountsBalance`, `ai_tools.php` `account` through `getAccount`, and the staff Inbox header. Ten or more treat negative as owed. The fix must use one shared sign rule | §AC.16 F-AC1 (both lists) |
| AC-CK3 | important | No setting turns the ACCOUNT block off; the guard cannot catch a wrong sign; "almost no traffic" is "none in 14 days", not read since 5 Dec; the accounts number sends the notices whose recipients write back; South Sudan is not exempt | §AC.16 F-AC1 (remedy, exposure); N-AC18; AC-O15 |
| AC-CK4 | important | The pause WhatsApp carries no amount; only the pause e-mail names the "Amount to resume". Reminders carry one invoice each. AC newly discloses the total and the full list | Names; §AC.3.6; §AC.4.1; §AC.6.2; §AC.8.1; §AC.8.2; §AC.19 AC-O4 and AC-O5; F-AC7; F-AC9 |
| AC-CK5 | important | The replayed history (20 messages, outbound included) carries earlier AC blocks and the plugin's notices, with their amounts | AC-D1 amended; AC-D18 (new); §AC.11; §AC.13; AC-M4 |
| AC-CK6 | important | A non-AC turn on the accounts line would still get the legacy ACCOUNT section under the weaker identity, and a failed AC read could sit beside it | AC-D16 amended (every Uganda support and accounts turn, THEIR SERVICES too) |
| AC-CK7 | important | On the accounts line, the standing stays `unknown` without Part E's read, so no turn there could be an AC turn | AC-D19 (new); §AC.4.3 step 4; AC-M4 case |
| AC-CK8 | important | Draft 1 was built on AC-O1 (a); the owner answered (b). Prompt lines contradict an AC turn; AC-O2's recommendation ran against AC-O1 | §AC.1; §AC.2; §AC.4.1 to §AC.4.4; §AC.7.1; §AC.9; §AC.10; §AC.12 (scope withdrawn); AC-O2 reworded |
| AC-CK9 | important | Sales lines pass through `BrainContext`, whose contract carries no account content. The AC section there needs a contract key | AC-D20 (new); §AC.2; §AC.4.1; AC-O7 |
| AC-CK10 | important | A uCRM failure reads as no match only on an index miss. With an index hit, the turn is identified from the thin row | §AC.3.1; §AC.11 (E4) |
| AC-CK11 | minor | `Handover::escalate` sends the generic alert (30-minute cooldown) and writes over `human_active`; Part E's shape and cooldown are another method | AC-D21 (new); §AC.10.1; §AC.10.2; AC-M5 |
| AC-CK12 | minor | `captureContact()` exists nowhere (`docs/77:1910`) | §AC.4.3 (removed) |
| AC-CK13 | minor | `CustomerContact::payUrl()` never returns empty; the e-mail path's configured-key rule is the right one | §AC.7.3 pay page; N-AC16; AC-M3 |
| AC-CK14 | minor | Four cited files differ between live and `d8aa5ce`; live anchors are needed for F-AC1 | Paths; §AC.16 F-AC1 |
| AC-CK15 | minor | `docs/81` line numbers were an older commit's | Re-anchored at `53f151d` (§AC.3.1, §AC.3.2, §AC.3.5, §AC.13, §AC.16) |
| AC-CK16 | minor | The "blocked" reading and the sign belong to `CustomerDataTools`, not the gateway. Two more gateway defects: "Suspended" from `isActive`, and `due` from total minus paid | §AC.3.3; AC-D3; F-AC10 (new) |
| AC-CK17 | minor | "No live reply uses it": the older auto-reply path does, if its switches are on | §AC.3.3 |
| AC-CK18 | minor | `docs/39:71` is partial evidence for the 0-to-4 invoice map, and for F-AC2 | §AC.3.5 point 2; N-AC2; F-AC2 |
| AC-CK19 | minor | Part K's rule applies only while a quotation is live | §AC.4.1 (K row); §AC.4.4 |
| AC-CK20 | minor | QP-D5 also requires name confirmation, no KYC and a real name; ID-A borrows its core and drops the rest | §AC.4.1 (QP row); §AC.5.1 |
| AC-CK21 | minor | The index already reads `phones[0]`, which `phonesOf` does not; the index has more writers | AC-D6 amended; N-AC5; AC-M2 |
| AC-CK22 | minor | The billing number is the plugin's WhatsApp sending number, not "uCRM's senders"; uCRM's `isBilling` is read only by the e-mail senders | Names; §AC.1; §AC.5.1; N-AC5; AC-O3 |
| AC-CK23 | minor | Inbound WhatsApp text is not scanned for escalation words today, and the list has no word for a discount, a waiver or more time | AC-D17 (new); §AC.10.1; N-AC14 |
| AC-CK24 | minor | The amount blind spot is wider: anything without separators under 5 digits, and every unseparated amount with the expert switch off | §AC.3.4; AC-D8 rule 1; §AC.17 |
| AC-CK25 | minor | Draft 1's AC-D8 rule 3 was inert or loosening, because the block is placed after the guard | AC-D8 (rule dropped) |
| AC-CK26 | minor | "A payment reaches uCRM only when a person records it" holds for the Airtel merchant, not for the plugin's own collections | §AC.1; §AC.10.3; N-AC17 |
| AC-CK27 | minor | "Linked" means linked to a uCRM client; the counts are from 19 Nov to 5 Dec | §AC.3.2 |

---

## AC.21 Review 2 (draft 2, one read-only checker, 27 Dec)

**21 findings: 12 important, 9 minor.** Each finding's evidence was checked against the code at `d8aa5ce`, and at `3767406` where it names the live release, before draft 3 was written. All 21 held, and each is corrected in place.
- **What the checker confirmed as written** includes: Review 1's corrections; the byte-identical files; F-AC1's evidence and its first five readers; the identity function and the index; the billing-number senders; the worker's order; the history replay; the guard; `BrainContext`'s contract; the prompt lines §AC.4.4 quotes; the pause messages; the hand-over's mark and Part E's alert; and AC-D22's approach.

| Id | Severity | Finding | Corrected in |
|---|---|---|---|
| AC2-R1 | important | A hold per conversation fails across lines: a conversation is one phone on one line, and AC runs on every line | AC-D10 (per client, read on every line); §AC.1; §AC.4.3 steps 8-9; §AC.9 item 5; §AC.17; AC-M4 |
| AC2-R2 | important | Five paths outside AC's turn reach account content without the billing-number rule, and nothing refused the switch on them | §AC.4.5 and AC-D23 (new); §AC.4.1; §AC.4.3 step 4; §AC.5.1 rule (2); §AC.12.1; §AC.12.2 step 6; N-AC16; AC-M2; AC-O16 (new) |
| AC2-R3 | important | `customer.balance`, `customer._raw` and `services` stayed in the context, so every scalar of the client record stayed permitted | AC-D16; AC-D8 rule 2; §AC.7.5; §AC.4.3 step 4; F-AC3; AC-M4 |
| AC2-R4 | important | Rule 3 refused a block reply carrying the payment fact's digits, so *"how do I pay?"* failed wherever the pay page is unset | AC-D8 rule 3 (an exception for the operator's public text); §AC.7.3 pay page; AC-M4 |
| AC2-R5 | important | Sending every complaint to a person narrowed the owner's AC-O1 answer without asking | §AC.1; §AC.2; §AC.4.2; posture 4; AC-D17; AC-D10; §AC.10.1 |
| AC2-R6 | important | Outage reports, visit requests, complaints about staff and threats to leave had no row, and AC-D17's classes could not name every word | §AC.4.2 (four rows); postures 3 and 5; §AC.9 items 2 and 14; AC-D17 classes; §AC.10.1; §AC.10.2; AC-O9 |
| AC2-R7 | important | One alert key with a 3-hour cooldown let a fault hand-over silence a legal threat, and the text said "asked about their account" for every reason | §AC.10.2 (per-class keys and wording, 30 minutes); AC-M5 |
| AC2-R8 | important | A paused customer on a turn that is not an AC turn loses the state today's prompt shows, and is troubleshot as a fault | §AC.1; §AC.2; §AC.4.2; §AC.4.4; the one-line posture; §AC.10.2; §AC.17 |
| AC2-R9 | important | The assistant's earlier accounts replies and the older path's rows replayed with figures, and AC-D18's boundary relied on QF's switch | AC-D18; AC-D1; §AC.13; AC-M4 |
| AC2-R10 | important | A sixth backwards reader, the collect-payment screen; South Sudan's sign never read | Status; §AC.16 F-AC1; N-AC18; §AC.12.2 step 1; AC-O15 |
| AC2-R11 | important | No screen or command switches off one department line's assistant, and the citation for the global switch was wrong | §AC.16 Recommended 2; AC-O15 reworded, still open |
| AC2-R12 | important | The readings script's name, status and coverage were wrong, and N-AC18 does not exist | §AC.14; §AC.12.2 steps 1 and 4; AC-M0; Status |
| AC2-R13 | minor | AC's reads ran on every existing customer's turn, there were more than three, and a persistent refusal read "right now" | AC-D5 (amended); AC-D4; §AC.4.3 steps 8 and 11; §AC.4.2; §AC.17 |
| AC2-R14 | minor | Part K's "how much" pointer contradicted `<<ACCOUNT>>` with a live quotation | §AC.4.4; §AC.4.1 K row; AC-M4 |
| AC2-R15 | minor | Replacing the accounts role's lines on every turn stripped today's instruction from callers who are not identified | §AC.4.4; AC-M4 |
| AC2-R16 | minor | Turning Part U or Part XT off while AC is on was not refused, and AC-D17 had no lever | §AC.12.1; §AC.4.3 step 4; AC-D17; §AC.17 |
| AC2-R17 | minor | `account_shape` did not say which leaves travel on a turn that is not an AC turn | AC-D20; §AC.7.1 |
| AC2-R18 | minor | The resume line repeated the total and overstated what it buys | §AC.7.2; §AC.7.3 |
| AC2-R19 | minor | Seven code claims were stated wrongly: the webhook senders, the pause WhatsApp, `Handover::escalate`'s key, `W:2788`, `docs/31`, the order of the first checks, and `getAccount`'s flags | Names; §AC.3.6; §AC.6.2; §AC.4.1 X row; §AC.4.3 steps 1-2; AC-D21; AC-D17; §AC.10.3; §AC.16 F-AC1 row 1 |
| AC2-R20 | minor | AC-O4 and AC-O5 were not asked again as questions | Status; §AC.6.2; §AC.19.1; §AC.19.2 |
| AC2-R21 | minor | "Another client" had no stated scope | §AC.5.1 rule (2); N-AC5; AC-M2 |

---

## AC.22 Review 3 (draft 3, two read-only checkers and a refuter, 27 Dec)

**38 findings: 1 blocker, 22 important, 15 minor** (`wip/design-account-answer/review-3.json`).
- **Who checked.** A code checker (code-AC3-C1 to C14) and a design checker (design-AC3-C1 to C24) read draft 3 against `d8aa5ce`, and `3767406` where a claim names the live release. A refuter then tried each finding: 34 held, and 4 held only in part (code-AC3-C3, design-AC3-C10, design-AC3-C13 and design-AC3-C24). For those four, the refuter's correction is the one taken.
- **Checked again.** Each finding's evidence was checked against the code before draft 4 was written, and each is corrected in place. Four pairs found the same defect from both sides; each pair is corrected once.
- **What the checkers confirmed as written** includes: the byte-identical files listed under Paths; F-AC1's live anchors; the worker's order; the §AC.4.5 citations; `customer_context`; the interim levers; the six readers then listed; the identity rule's code; the pause messages; `BrainContext`'s seventeen keys; `liveServices`' bounds; `Handover::escalate`'s mark; the history replay; AC-D17's eleven classes; and every id cited.
- **The F-AC1 sweep** ran after Review 3, and is recorded as a line of its own.

| Id | Severity | Finding | Corrected in |
|---|---|---|---|
| code-AC3-C1 | important | The staff support app is a seventh and an eighth backwards reader (`R/pwa/support.html:760-768, 1077-1081`); the first search read PHP only | Status; §AC.3.5; §AC.12.2 step 1; §AC.16 F-AC1 (table, search, exposure, Recommended 1 and 3); AC-O15 |
| code-AC3-C2 | important | Part K's floor judges the final reply, and excuses account figures only from the legacy ACCOUNT section. With a live quotation, every block with money lines would be replaced | AC-D24 (new); §AC.4.1 K row; §AC.4.4; AC-D9; §AC.4.3 step 11; AC-M4 |
| code-AC3-C3 | important | Partly; the same defect as design-AC3-C2. No guard match excuses a digit of the operator's text, and that text carries prices. The refuter: rule 2 stays as written, because upgrades are still quoted on AC turns | AC-D8 rule 3; AC-M4 |
| code-AC3-C4 | important | The built N-AC5 and N-AC6 neither split other holders by kind nor probe a second contact, and the allow-list was misstated | §AC.14; §AC.5.1 rule (2); §AC.12.2 step 4; AC-M0 |
| code-AC3-C5 | important | The ACCOUNT block's switch read as `ai_tools_token` (*"As above"*) | §AC.16 F-AC1 table, row 2 |
| code-AC3-C6 | important | The same as design-AC3-C6: the payment-claim lift needed a payment read that ran only after the model | AC-D10; AC-D5; §AC.4.3 step 8 |
| code-AC3-C7 | important | The same as design-AC3-C1; two screens write AC-D23's settings outside `set_config` | AC-D23; §AC.12.1; AC-M5 |
| code-AC3-C8 | important | The same as design-AC3-C15: a message hitting `staff` and another class could tell the line's owner of a staff complaint | AC-D17; §AC.10.2; AC-M5 |
| code-AC3-C9 | minor | The accounts sender's notices and the older path's accounts rows sit on channel `accounts`, not the accounts line's `account`; the tests planted rows that are never replayed | AC-D18; §AC.4.2; AC-M4 |
| code-AC3-C10 | minor | Step 1 took part of AC-O15's open option (a) | §AC.12.2 step 1; §AC.16 Recommended 3; AC-O15 |
| code-AC3-C11 | minor | Lever (a1)'s cost to customers was not stated | AC-O15 |
| code-AC3-C12 | minor | Other checks run before Part X's hold, and Part E's own-claim look-up was not named | §AC.4.1 X row; §AC.4.3 steps 1-2 |
| code-AC3-C13 | minor | `ai_tools.php`'s `customer` and `services` also take any `client_id` | §AC.4.5; F-AC4 |
| code-AC3-C14 | minor | More cited files differ between live and 5.18.109, and two exist only in 5.18.109 | Paths |
| design-AC3-C1 | **blocker** | A failed per-turn re-check made the turn *"as with AC off"*: the legacy sections, today's identity and an unread hold came back, failing toward disclosure | §AC.4.3 step 4; AC-D23 (degraded, never off; the two screens refuse); §AC.12.1; §AC.17; AC-M4; AC-M5 |
| design-AC3-C2 | important | The same as code-AC3-C3: rule 3's exception named a mechanism that does not exist, over text that carries prices | AC-D8 rule 3 (the payment fact only, new code); AC-M4 |
| design-AC3-C3 | important | The shape's *"no"* and *"in credit"* were computed before the block's checks, and *"in credit"* is T2 | §AC.7.1; AC-D20; posture 2; AC-M4 |
| design-AC3-C4 | important | An unreadable hold store, or a failed arm, read as *"no hold"* | AC-D10; §AC.11; §AC.4.3 step 8; AC-M4 |
| design-AC3-C5 | important | One row per client did not say how two kinds of hold combine, so a new payment could clear a dispute | AC-D10 (reasons); AC-M4 |
| design-AC3-C6 | important | The same as code-AC3-C6: which state renders the block on the turn a payment first shows was not stated | AC-D5; AC-D10; §AC.4.3 step 8; AC-M4 |
| design-AC3-C7 | important | The hold was armed only for standing `existing`, so a claim on a slow read armed nothing | §AC.4.3 steps 8-9; AC-D10; AC-D17; AC-M4 |
| design-AC3-C8 | important | A failed services read fell to *"anyone else"*, and the accounts role then asked an identified client for a name | §AC.4.3 step 8; §AC.4.4; §AC.7.1; AC-D19; §AC.11; AC-M4 |
| design-AC3-C9 | important | Several places closed AC-O4 and AC-O5, which §AC.19.2 asks again | AC-D7; §AC.6; §AC.8; §AC.9 item 7; §AC.17 |
| design-AC3-C10 | important | Partly. A plain complaint was said to alert staff only, but AC-D17 handed every class over. The refuter: a hand-over after a reply sends no holding line | AC-D17; AC-D21 (alert-only form); §AC.1; §AC.2; §AC.4.2; §AC.10.1; §AC.10.2 |
| design-AC3-C11 | important | Step 11's branches overlapped, and had none for a held client's `<<ACCOUNT>>` | §AC.4.3 step 11; AC-D9; AC-M4 |
| design-AC3-C12 | important | §AC.5.2 gave a number held by another client in AC's table, and VIP or another organization, outcomes the rest of the design does not | §AC.5.2; §AC.17; AC-M2 |
| design-AC3-C13 | important | Partly. No word caught another person's account or a number new to the writer. The refuter: the class is narrow, and relationship words are left to the model | AC-D17 (`identity`); §AC.4.2; §AC.4.3; §AC.10.1; §AC.17; AC-O17; AC-M4 |
| design-AC3-C14 | important | Switch-on step 7 had no layout with money off | §AC.7.2; §AC.12.2 step 7; AC-M3 |
| design-AC3-C15 | important | The same as code-AC3-C8: one alert, or one per class, was not stated | AC-D17; §AC.10.2; AC-M5 |
| design-AC3-C16 | minor | U's rows also feed the shape and the block, not the standing only | AC-D16; AC-D3 |
| design-AC3-C17 | minor | UNKNOWN included disagreement, which AC-D4 treats as a refusal | Names |
| design-AC3-C18 | minor | A payment claim only the model caught was filed as *"says they have paid"* | §AC.10.1; AC-D10 |
| design-AC3-C19 | minor | Switch-on did not wait for AC-O16 | §AC.12.2 step 6 |
| design-AC3-C20 | minor | Six lines read open questions as settled | §AC.16; §AC.12.2 steps 1 and 5; §AC.4.2 E10; §AC.9 item 9; §AC.5.1 rule (4) |
| design-AC3-C21 | minor | Three stale cross-references | Draft 3's list, item 5; §AC.8.2; §AC.19.1 AC-O4 |
| design-AC3-C22 | minor | Four places named different readings for the money lines | §AC.6.2; §AC.12.1; §AC.12.2 step 8; §AC.17; AC-O13 |
| design-AC3-C23 | minor | §AC.17 said every hold needs a colleague | §AC.17 |
| design-AC3-C24 | minor | Partly. The added hand-overs read as the owner's answer. The refuter: they follow the assistant's reply, so the narrowing is milder | §AC.1; §AC.2; AC-O17 (new) |
| The F-AC1 sweep (27 Dec, after Review 3) | — | Eight live backwards readers and no ninth; F-AC11, a failed read shown as *"clear"*; copies outside the plugin; the `accountOutstanding` readers right; the structured-index caveat; three tests pin the backwards direction (`wip/f-ac1/README.md`, `wip/f-ac1/sweep.json`) | Status; §AC.3.5; §AC.16 (search, not live, caveat, tests, exposure, Recommended 1, F-AC11); AC-O15 |
