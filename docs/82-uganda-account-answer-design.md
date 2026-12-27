# Part AC: the account answer. An existing customer asks about their account, and the assistant answers from uCRM (design, draft 1, 27 December 2026)

**Status: DESIGN ONLY, draft 1.** Nothing is built, and nothing changes on the server or in uCRM.
- **Not reviewed yet.** No reviewer has checked this draft, and none of §AC.14's readings has run.
- **Two owner answers come before anything else:**
  - **AC-O1:** what changes for Part E. Part E's E1 runs opposite to this request.
  - **AC-O2:** the switch-on order 5.18.109 already planned.
- **Release.** Proposed for the first release after Part XT (AC-O12). 5.18.109 (cut 1, `d8aa5ce`) is not touched; 5.18.108 is live.
- **Scope.** Uganda only. Every switch is off at the deploy. South Sudan stays byte for byte as it is.

**Asked for** (the owner, 27 Dec, lightly cleaned): *"Another challenge we are facing: if a customer is already a DishNet customer and active, our AI should know all about it — how much is pending, how much the customer needs to pay if they want to reactivate, which plan they already subscribe to. Our AI should know our customers very well, and the AI gets the information from uCRM. This way, if a customer asks something, the AI answers almost like a mature after-sales support or account team."*

**Paths.**
- **`R/`** is `dishnet-hybrid-sudan/` on `release/5.18.109` at cut 1, `d8aa5ce`. **`W:`** is `R/workers/AiReplyWorker.php`.
- **Live (5.18.108, `3767406`) is the same here.** Every file this design reads for identity and money is byte-identical between the two: `CustomerIdentity`, `CustomerDataTools`, `UcrmCustomerDataGateway`, `Handover`, `webhook.php` and `CustomerAccountService`.
  - What 5.18.109 adds is marked **(5.18.109, off)**: Parts E, U and V, `liveServices()`, and `BrainContext`'s `standing`.
- **Other paths.** Paths starting `docs/`, `wip/` or `scripts/` are from the repository root.
- **Moved lines.** Where a later release moves a line, the build re-anchors on the text.

**Names.**
- **An existing customer** is Part E's E2: a uCRM client with a service at an active or suspended code (`LIVE_STATUSES = [1, 3]`, `R/lib/ExistingCustomer.php:26`). **A former customer** has ended services only.
- **The billing number** is the phone uCRM's own senders already use for a client: the first contact that has a phone.
  - The invoice reminders read it so, and fall back to that contact's `phones[0]` (`R/lib/InvoiceReminders.php:16, 133-136`).
  - The pause message on `service.suspend` reads contacts' `phone` alone (`R/webhook.php`, the `service.suspend` case).
  - N-AC5 measures how often the two differ.
- **A matched customer** passes the identity rule of §AC.5.
- **The account block** is the lines §AC.7 renders from uCRM. **The money lines** are the block's amounts.
- **An AC turn** is defined in §AC.4.3. **A hold** is defined in §AC.10.3.
- **UNKNOWN** is any read that fails, times out, is malformed, or disagrees with another read. UNKNOWN is never read as zero, as "nothing owed" or as "no account".
- **Placeholders only.** No client, person's name, phone number, plan or product name, or real amount appears in this document. Amounts in examples are placeholders such as `<CUR> <amount>`.

---

## AC.1 The answer

**Yes. The safe shape for it is already in the code base:** Part Q/QF's quotation.
- The model writes `<<QUOTATION>>`. Code builds every figure from uCRM's rows, and refuses rather than guesses (`R/lib/ConnectionQuote.php:12-15, 30-35`).
- Part AC applies the same rule to a customer's own account:
  1. **The model never sees an account figure.** It sees the account's shape in words: how many services, whether anything is to pay, whether a service is paused. It decides only one thing: show the account (`<<ACCOUNT>>`), or hand over (`<<ESCALATE …>>`).
  2. **Code reads uCRM live and checks the figures agree.** For example, the unpaid invoices must add up to uCRM's own outstanding figure. Code then renders one fixed block after the model's sentences, as `ConnectionQuote` does.
  3. **The guard is stricter on these turns.** The model's own text may carry no amount of any size, and no digit at all when the block is placed (§AC.7.5).
  4. **The identity rule is stricter than today's.** The block goes only to the number uCRM's reminders already send this client's invoices to, and only when no other client holds that number (§AC.5).
  5. **Anything that could bind the company goes to a person.** That covers a payment claim, a dispute, a discount, a waiver, more time, a refund, a downgrade, a cancellation, and anything about another person's account (§AC.9, §AC.10).

**What it changes for the owner.**
- Part E (5.18.109, off) gives every existing customer one fixed sentence, then staff, and *"not the assistant"* (E1, 28 Nov; scope `all`, E6).
- O-4 (20 Dec) schedules Part E and Part U to go on next.
- Part AC needs E1 narrowed or reversed (AC-O1). The interim order is AC-O2. §AC.4.2 says plainly what changes.

**What it cannot promise.**
- **A payment the customer has made, but that nobody has recorded in uCRM yet, does not show** (`docs/31:30-33`). So "I have paid" is always a hand-over, and it holds back the money lines (§AC.10.3).
- **A number the network has given to a new person still reads as the old client.** The block goes where the reminders already go, and no worse (§AC.6, §AC.17).
- **A customer writing from a number that is not their billing number gets no account answer.** Examples: a spouse, an accountant, or a second phone. They get a colleague (§AC.5).
- **What "reactivate" costs is the owner's decision (AC-O5),** and four facts behind it have never been read on the server (§AC.8).

---

## AC.2 Goal and non-goals

**Goal.** An existing customer can ask, in their own words, any of these on a Uganda WhatsApp number:
- *"Which plan am I on?"*
- *"Is my service active?"*
- *"How much do I owe?"* or *"What is pending?"*
- *"How much do I pay to get back on?"*
- *"When did you last receive my payment?"*
- *"How do I pay?"*

They get uCRM's own figures, in a fixed, readable form, from the same chat, at any hour. Anything beyond the facts goes to a colleague with the reason stated.

**Non-goals.**
- **It does not take, confirm, record or match a payment,** and it never marks an invoice paid (`R/lib/DishNetAiBrain.php:1195-1198`).
- **It does not change uCRM.** Not a plan, a service, a suspension, a date, a contact, a tag or a note.
- **It does not reactivate anything, or say when service returns.** uCRM reactivates (the `service.activate`, `unsuspend`, `suspend_cancel` and `postpone` events, `R/webhook.php:2096-2240, 2310-2346`).
- **It does not negotiate.** No discount, waiver, extension, payment plan, credit or refund (`R/tools/knowledge_seed.json` `RULE_DISCOUNTS_TO_SALES`; `R/lib/EmailReplyPolicy.php:40-61`, NEVER_AUTO).
- **It sends no proactive account message.** The assistant never starts a conversation about money (`R/lib/FollowUpPolicy.php:18-31, 174-181`). Invoices, receipts and reminders are unchanged.
- **It does not identify anyone from a typed name, account number or invoice number** (`R/lib/CustomerIdentity.php:42-44`).
- **It does not serve former customers.** An ended service is a new sale, handled by Part U's former posture and Part V's win-back (§AC.4).
- **It does not cover the website chat** (which must *"never appear to"* see an account, `R/lib/DishNetAiBrain.php:615-617`), **e-mail drafts, voice notes or media.** Those paths are unchanged (E9 stands).
- **South Sudan is untouched.**
- **It does not migrate the support and accounts numbers to the `BrainContext` contract.** That is B3.5 (`R/lib/BrainContext.php:355-376`). AC replaces their account data only on its own turns (AC-D16).

---

## AC.3 What exists today (measured, read only)

### AC.3.1 Identity: how a number becomes a client

**`DishNetTools::identifyCustomerByPhone()`** runs once per turn (`W:568-581`; `R/lib/DishNetTools.php:67-139`).
1. It reads `client_search_index` first. Each row holds **one phone per client**: the first contact's `phone`, else that contact's `phones[0]`, else the client-level `phone` or `mobile` (`R/cron_sync.php:467-477`).
2. It asks uCRM (`clients?phone=`, then `clients?search=`, `limit=10`, comparing `contacts[].phone` only) **only when the index matched nobody** (`:89-110`).

**The comparison** is `CustomerIdentity::same` (`R/lib/CustomerIdentity.php:105-117`):
- the last nine digits must be equal;
- the country codes must agree when both numbers state one.

**The outcomes:**
- **Several clients:** `ambiguous`. The assistant reveals nothing (`R/lib/DishNetAiBrain.php:1687-1691`), and nothing is sent proactively (`W:602-615`).
- **None:** `no_match`.
- **A uCRM failure:** read as no match (`docs/81:3289-3292`).

**The gap this design must close.**
- Suppose a number is client A's first contact and client B's second contact. The index finds A, so uCRM is never asked, and the turn is **identified as A, not ambiguous** (`R/lib/DishNetTools.php:90, 598-604`).
- The fallback also skips the client-level phones and contacts' `mobile`. `CustomerIdentity::resolve()` reads all five keys (`R/lib/CustomerIdentity.php:197-212`), but it serves only the older auto-reply path.

**What is never read back into identity:**
- a staff-made link on the conversation. Identity is resolved fresh from the phone every turn (`W:696-700`);
- a name or account number the customer types.

### AC.3.2 What the model sees about a known customer

| Number | In the prompt today | Evidence |
|---|---|---|
| Sales lines | Name; "Prospect" or "Existing customer" (from `is_lead`, which folds in `clientType` 1, so some paying clients read "Prospect"); has a live service yes or no. **No money**, by contract | `W:628-651, 770-796`; `R/lib/BrainContext.php:66-69, 116-136`; F-D, `docs/81:3294-3304` |
| Support | Name and status; `THEIR SERVICES: <plan> — status <n>, active until <date>`. No money | `W:653-660`; `R/lib/DishNetAiBrain.php:1941-1954` |
| Accounts | `ACCOUNT:` balance (positive read as owed), **one** invoice, **one** last payment. Each read is `limit=1` with no order. No currency | `W:677-687`; `R/lib/DishNetTools.php:293-318, 684-711`; `R/lib/DishNetAiBrain.php:1965-1987` |

**Where existing customers actually write** (`docs/81:3812, 3820`):
- to **support**, about 40 to 80 messages a day in linked chats;
- the accounts number, the only one with money in its prompt, had **no inbound message in 14 days**.

**No number tells the model:**
- the total pending;
- every unpaid invoice;
- what the customer pays a month;
- why a service is paused;
- what resumes it.

### AC.3.3 The controlled tool layer, built and unused

`CustomerDataTools` holds the architecture `BrainContext` chose: account facts *"are answered on demand by the controlled tool layer, never injected because they exist"* (`R/lib/BrainContext.php:49-52`).
- **Five brain tools:** balance, plan, service status, latest invoice and last payment (`R/lib/CustomerDataTools.php:180-183`).
- **The customer id comes only from the server.**
- **No live reply uses it.** *"The worker has no live instance today"* (`W:821-823`). Only the older auto-reply path and an off-by-default shadow compare call it.
- **Its gateway has three defects for this use:**
  - the invoice read has no status filter and no order (`R/lib/UcrmCustomerDataGateway.php:83`);
  - code 4 reads as "blocked";
  - it reads the balance sign one way, when the code base disagrees about the sign (§AC.3.5).

### AC.3.4 The guard

`ReplyPrivacyGuard` replaces a whole reply whose amounts or identifiers are not permitted. The customer then gets `SAFE_FALLBACK`, and the turn hands over (`R/lib/ReplyPrivacyGuard.php:31-52, 247-249`; `W:1028-1033`).

**Three measured blind spots matter here:**
1. **Small amounts are not read.** It reads amounts with thousands separators, and 5 or more plain digits only when `ai_hardware_expert` is on (`R/lib/ReplyPrivacyGuard.php:100-132`). An amount under 1,000 is not read at all.
2. **Every figure the customer typed is permitted** (`W:1339-1347`). A figure the customer suggests can be repeated back as ours.
3. **Raw records are permitted wholesale.** On support and accounts the permitted set walks the legacy `customer`, `services` and `account` arrays whole, `_raw` included (`W:1231-1233`). So every scalar of the full uCRM records is permitted, even values the prompt never showed.

### AC.3.5 Three contradictions the readings must settle

1. **The sign of `accountBalance`.**
   - Positive means owed in the assistant's path (`R/lib/DishNetTools.php:310-311`; `R/lib/DishNetAiBrain.php:1972`; `R/lib/CustomerDataTools.php:389`).
   - Positive means credit in `R/webhook.php:449`, `R/cron_wallet_sync.php:15` and `R/includes/api/api_retailer.php:792-800`.
   - One side is wrong (N-AC1).
2. **Invoice status numbers.** Either 0 draft / 1 unpaid / 2 partly paid / 3 paid / 4 void (`R/includes/api/api_crm_misc.php:1802-1805`, and every unpaid reader), or 1 draft … 6 overdue (`R/lib/CustomerAccountService.php:206-216`) (N-AC2).
3. **Service status labels.**
   - Production shows codes 1 and 2 only. **Code 3 has never been observed** (`wip/build-5.18.109/owner-decisions.md`, 20 Dec readings).
   - Four maps in the code disagree (`docs/81:3314-3321`) (N-AC4).

### AC.3.6 What "reactivate" means in this business, as far as the repository shows

- **Uganda's published terms:** monthly plans are billed in advance. *"If a month is not paid, the service pauses automatically at the end of the paid period and resumes when your payment is applied … There is no reconnection fee"* (`R/profiles/uganda.json`, `terms_text.billing`). `legal.fees` is null.
- **The pause message the plugin already sends** names an *"Amount to resume"* (`whUnpaidInvoiceFacts`, `R/webhook.php:500-523`).
  - That amount is the sum of `amountToPay` over the unpaid invoices (statuses 1 and 2, `limit=10`).
  - With none readable, it is the client's outstanding figure.
  - With prepaid wording, it also says *"no reconnection fee"* (`R/webhook.php:1990-2006`; `R/lib/CustomerEmails.php:416-456`).
- **The dunning comment:** *"Uganda is PREPAID … no reconnection fee applies"* (`R/lib/OverdueDunningHelpers.php:42-45`).
- **The catalogue** names no reconnection or late-fee product (`R/lib/FeeProducts.php:1-40`).
- **Never read on the server:**
  - `billing_model`'s value on Uganda;
  - uCRM's own suspension, late-fee and automatic-reactivation settings;
  - whether any invoice line is a reconnection fee (`docs/45:251`; `docs/74:538`).
- **South Sudan differs:** a late fee and a fixed reconnection fee in its profile (`R/profiles/south-sudan.json:81-84`). That is one reason AC is Uganda only.

---

## AC.4 How Part AC meets the other parts

### AC.4.1 Part by part

| Part | What it is | With AC | Owner re-decides? |
|---|---|---|---|
| **E** (5.18.109, off) | An existing customer gets one fixed sentence, then staff; scope `all`; 12-hour window; alert (`docs/81` §Y) | **Narrowed (AC-O1, recommended):** on an AC turn an account question gets the account answer. Everything else from that customer still goes Part E's way: the fixed reply, window, claim and alert, exactly as built. Part E also still covers every existing customer whom AC cannot serve: for example, one writing from a number that is not their billing number, or one whose account read failed | **Yes: E1** (AC-O1); O-4's order (AC-O2) |
| **U** (5.18.109, off) | The customer's standing from uCRM's own `isLead`, not `clientType` (`R/lib/CustomerStanding.php:41-66`) | **Required.** AC serves standing `existing` only, and reuses U's strict services read and status words. AC cannot be switched on while U is off (§AC.12) | No (U2 stands under AC-O2's recommendation) |
| **V** (5.18.109, off) | Win-back for ended services | **Unchanged.** AC never serves ended-only clients. Reconnecting an ended service is a new service: a sale, with the former posture's hand-over (`R/lib/DishNetAiBrain.php:241-244`) | No |
| **X** (live) | `wa_no_ai`: numbers the assistant never answers | **Unchanged, and first.** A listed number gets nothing from AC (`W:255-259`) | No |
| **XT** (designed, not built) | uCRM's "No Auto Reply" tag holds a client's numbers | **AC ships after XT (AC-O12, recommended).** The tag is never read from AC's own client read as the hold: that is option A′, rejected in `docs/78:208-216` | Re-attest O-TAG at the switch-on |
| **QP** (`docs/79`, decided 19 Dec, built after 5.18.109) | After a YES, uCRM's quotation PDF. Its decision *"Pay page only"* points the PDF to the website's pay page | **Reuses two things.** QP-D5's "usable client" is the core of AC's identity rule: exactly one client, uCRM answered, the quoting organization, *"its first contact phone is this number"*. AC also links the same pay page, through the same `contact_pay_url` setting (`docs/31:46-54`) | No |
| **Q/QF** (live) | The model writes a marker; code places the block; the guard sums | **The pattern AC copies.** `<<ACCOUNT>>` and `<<QUOTATION>>` never go in one reply (AC-D9). An existing customer asking for an extra line or an upgrade is still a normal sale (AC-O8) | No |
| **K** (live) | *"Never state a price, a total or a monthly figure"*, except the accounts number's ACCOUNT values (`R/lib/DishNetAiBrain.php:740-762`) | **On an AC turn the exception goes.** The model states no figure at all; code places them | No (it narrows the model's authority) |
| The accounts number's ACCOUNT block (live) | Balance, one invoice and one payment in the prompt | **Replaced on AC turns** (AC-D16). Unchanged with AC off. Its sign defect, if N-AC1 confirms one, is F-AC1, to be fixed on its own | See F-AC1 |
| `CustomerDataTools` (built, unused) | The controlled tool layer | **Its rule is kept, its gateway is not** (AC-D3): the customer id comes from the server only, and no method takes an id | No |
| Reminders, receipts, the pause message (live) | uCRM's senders | **Unchanged.** They are the yardstick for AC-O4 | No |

### AC.4.2 What changes for Part E, plainly

**On 28 Nov** the owner asked the assistant to stop replying to existing customers. The decisions were:
- **E1:** *"One fixed short reply … then staff take over. Not silence, and not the assistant."*
- **E6** (3 Dec): that applies on support too, because existing customers write there.
- **O-4** (20 Dec): Part E and Part U go on next.

**On 27 Dec** the owner asked for the assistant to answer existing customers about their account *"like a mature after-sales support or account team"*. **Both cannot hold for the same message.** AC-O1 offers three ways:
- **(a), recommended: narrow E1.** Account questions go to the assistant, which answers with the block. Everything else from an existing customer keeps Part E's behaviour: a fault, a complaint, a request, a chat. This changes exactly what was asked now, keeps the 28 Nov choice for the rest, and can be widened later with one setting (`account_answer_scope = all`).
- **(b) reverse E1.** The assistant answers existing customers on everything. Part E stays off for good, except where AC cannot serve.
- **(c) keep E1 whole.** No account answers on the numbers existing customers use.

**Until AC is built, nothing of the new request can be delivered.** So AC-O2 recommends keeping O-4 as decided: Part E and Part U go on together after the fees. Part E's fixed reply then serves the 28 Nov request in the meantime, and AC narrows it when it ships.

**E2 to E4 and E7 to E10 stand:**
- E2's definition of an existing customer is AC's too;
- follow-ups, invoices and reminders are unchanged (E3);
- when uCRM cannot be read, the assistant replies as normal (E4). AC adds no new rule for a failed identity. A failed **account** read on an identified customer makes account questions a hand-over (§AC.11).

### AC.4.3 The order in a turn (Uganda; AC on)

The order is 5.18.109's D-2 (`docs/81` §R.0), with AC inserted at one point:

1. Part X's hold, and Part XT's once built.
2. The human pause and `human_active`.
3. Typing.
4. `buildContext`, with Part U's strict read.
5. The voice re-check.
6. **AC's eligibility.** A turn is an **AC turn** only when all of these hold:
   - the switch is on, and the number is in `account_answer_lines`;
   - U's standing is `existing`;
   - the identity rule of §AC.5 matches;
   - the client is not VIP (AC-O10);
   - AC's reads are complete and consistent (§AC.7.4).

   A hold (§AC.10.3) does not stop an AC turn; it changes what the block shows.
7. **Not an AC turn:** Part E's check, exactly as built. If AC's read failed on an identified existing customer, the prompt says *"account answer: unavailable right now"*, so the model hands over account questions rather than improvising (§AC.11).
8. **An AC turn:** U's recompute, then `captureContact()`, then QF's YES check, unchanged. Then the model, with the line's ordinary prompt plus the AC section (§AC.7.1). The reply is then handled in one of three ways:
   - **it places `<<ACCOUNT>>`:** the block is rendered and checked (§AC.7.5), then sent;
   - **it hands over:** `Handover::escalate` with the AC reason (§AC.10);
   - **anything else:**
     - under scope `account` with Part E on, the model's text is dropped, and Part E's path runs as built;
     - under scope `account` with Part E off, or under scope `all`, the reply goes through the ordinary guard, plus AC's amount rule (§AC.7.5).

**Why the model routes, not code.** Part E decides before the model, but "is this an account question?" is a language judgement. A keyword list would either miss *"am I still on?"* or catch *"can I pay for a second kit?"*.
- The model's choice is bounded. It can only place a block that code renders, or hand over.
- Under scope `account`, its other replies are discarded in favour of Part E's fixed text.

---

## AC.5 The identity rule: when a number is "this client"

### AC.5.1 The options

| | Rule | For | Against |
|---|---|---|---|
| **ID-A (recommended): the billing-number rule** | All of these: (1) today's turn identity names exactly one client; (2) **no other client holds the number under any phone key**, read from an AC-only table of every phone of every client (AC-D6) and, if N-AC5 shows uCRM's search covers contact phones, from a live `clients?search=` too; (3) a live read of that client shows the number **as its billing number**; (4) the client is in the quoting organization, not archived, and not a lead (`isLead` false); (5) U's standing is `existing` | The block goes only where uCRM's own reminders and pause message already send this client's invoices, so it discloses nothing to a number that does not already receive it. It closes §AC.3.1's gap. It is QP-D5's "usable client", already decided for an existing client | A customer writing from a second phone, or a family member's, gets a colleague rather than an answer |
| ID-B: today's turn identity | Exactly one client by the index or the fallback, as the accounts number uses today | No new reads | A number on A's first contact and B's second contact discloses A's account, confidently (`R/lib/DishNetTools.php:598-604`) |
| ID-C: a staff-confirmed link | A colleague confirms once, in the Inbox, that this chat is this client. AC answers only while the turn's identity equals the confirmed link | The strongest provenance (*"stored once, with provenance"*). About forty clients hold a live service, so it is feasible | A colleague's step for every customer before the first answer. A reassigned number still matches. It needs a confirm and un-confirm screen |

**Failure direction.** Every doubt means **not matched**. A not-matched existing customer goes Part E's way, or gets the ordinary reply with account questions handed over. Never an answer for "the most likely" client (`R/lib/CustomerIdentity.php:37-40`; `R/lib/DishNetTools.php:60-62`).

### AC.5.2 Zero, one or several

| The number resolves to | The customer gets | Staff |
|---|---|---|
| No client | Today's prospect rule: *"Do not deny it; ask for the name or number on the account and ESCALATE"* (`R/lib/DishNetAiBrain.php:538-540`). A typed name or account number **never** unlocks anything (AC-D7) | The ordinary hand-over |
| Several clients (ambiguous), under any key | *"Reveal nothing"*: nothing is said about the number being shared, and no name or plan is given. Account questions are handed over | The ordinary hand-over. No proactive contact (`R/lib/FollowUpPolicy.php:18-31`) |
| One client, but not its billing number (a second contact, a client-level phone only, a contact's `mobile`) | No block. Part E's path (if on) or a hand-over for account questions | Told the reason: *"writes from a number that is not the account's billing number"* |
| One client, billing number, but a lead, another organization, archived, VIP, or no live service | No block. Former customers get Part U's former posture and Part V | As today |
| One client, all of ID-A | An AC turn | — |

**AC-D6 — an AC-only phone table; the turn identity stays as it is.**
- **What.** A new table holds every phone of every client under the five keys `CustomerIdentity::phonesOf` reads, plus `contacts[].phones[]` if N-AC5 shows this uCRM uses it. It is filled by the writers that feed the search index today: the sync, `client.add` and `client.edit`.
- **Why a separate table.** Widening `client_search_index` would change every turn's identity on both tenants. That is a fix worth making, but as its own decision (F-AC6), not inside AC. AC reads the table only to prove that **no other** client holds the number.

**AC-D7 — no new identity input.** A name, account number or invoice number the customer types never identifies, verifies or unlocks anything (`R/lib/CustomerIdentity.php:42-44`). Using one would be a new verification design. AC-O4's option (b) is the only place one is offered.

---

## AC.6 What a matched customer may be told, and what only after a further check

### AC.6.1 The tiers

| Tier | What | Source |
|---|---|---|
| T0: anyone | Nothing account-shaped. How to pay in general (the public payment facts, verbatim, as today: `docs/22:66-70`) | The prompt |
| T1: matched | Each live service's plan name and state in words. Whether anything is to pay (yes or no). The pay page. The resume sentence (§AC.8) | The block |
| T2: money | What is to pay now and each unpaid invoice (number, amount still to pay, due date). The amount that resumes a paused service. The last payment recorded (amount and date). Credit (AC-O6). The monthly price, if AC-O11 allows | The block's money lines |
| Never through the assistant | Paid invoices and payment history beyond the last payment; kit serials; contact details, e-mail and address on file; documents; another client's anything; a figure not in the block | — (a colleague) |

### AC.6.2 The options

- **(a), recommended: T1 and T2 for a matched customer, with no further check.** The invoice reminders (7, 3 and 1 days before, and the overdue tiers), the receipts and the pause message already send the same figures, unasked, to that same number (`R/lib/InvoiceReminders.php:133-163`; `R/webhook.php:500-523`). A further check would add friction and protect nothing those messages do not already disclose.
  - **What it adds:** an answer on demand rather than on a schedule.
  - **Its residual risk is the reminders' own:** a reassigned number, a shared handset, a SIM swap (`R/docs/UGANDA-AI-SECURITY-DATAFLOW-MAP.md:185-187`).
- **(b) T1 with the match; T2 only after the customer sends the number of one of their own invoices.** Code checks it against that client's invoices, customer-scoped, so another client's invoice is *"not found"*, never *"not yours"* (`R/lib/CustomerDataTools.php:51-65`). This stops a new holder of a reassigned number who has never received an invoice. But many customers will not have the number to hand, and they then wait for a colleague.
- **(c) T1 only; money always from a colleague.** This defeats most of the request.

**Whatever is chosen, the money lines are also bound by:**
- `account_answer_money` (off at first, §AC.12);
- the hold (§AC.10.3);
- the readings.

Until N-AC1 to N-AC3 and N-AC11 are read and the maps are fixed in code, `account_answer_money` cannot be switched on (§AC.12).

---

## AC.7 The account block

### AC.7.1 What the model sees: the shape, never a figure

**AC-D1 — the model never sees an account figure. Code places them.**
- **The model cannot misstate a figure it never had.**
- **Nothing money-shaped goes to the AI provider,** whose retention terms are an open question (`R/docs/UGANDA-AI-CONVERGENCE-ARCHITECTURE-REVIEW.md:448`).
- **The guard's blind spots (§AC.3.4) stop mattering for these figures,** because none of them is typed.

**What the model receives on an AC turn** is one section that replaces THEIR SERVICES and ACCOUNT on that turn (AC-D16):

```
ACCOUNT (shape only — the system places every figure, date, plan name and invoice number):
- account answer: available | unavailable right now | figures held: a payment is being checked
- live services: <n>; paused: <n>
- something to pay now: yes | no | in credit
- a paused service resumes by paying: yes | no | not applicable
```

**The posture text** (to be worded in the build, and reviewed):
1. When the customer asks about their plan, their service's state, what they owe, a bill, how to pay, or how to get a paused service back, write one or two short sentences, then `<<ACCOUNT>>` on its own line.
2. Never type an amount, a date, an invoice number, a plan name or a percentage. The system places them.
3. If the customer says they have paid; disputes an amount; asks for a discount, a waiver, more time, a refund, a credit, a lower plan or to cancel; asks about anybody else's account; or says they are writing for someone else or that this number is new to them: say in one sentence that a colleague will help, and write `<<ESCALATE account>>`.
4. Never say when the service will come back.

### AC.7.2 The layout (placeholders only)

```
*Your DishNet account* — as our records show at <HH:MM>, <date>
• <plan name>: active
• <plan name>: paused, payment due
*To pay now: <CUR> <total>*
   Invoice <number>: <CUR> <amount to pay>, due <date>
   Invoice <number>: <CUR> <amount to pay>, was due <date>
   …and <n> more invoices (included in the total above)
*To resume the paused service: <CUR> <amount>.* <resume sentence>
Last payment we have recorded: <CUR> <amount> on <date>.
Pay here: <pay page link>. Use the invoice number as the reference, and send us the transaction ID after paying.
A payment made recently may not show here yet.
```

**With nothing to pay:** `*Nothing to pay now.*`, plus the credit line if AC-O6 (a) applies.

**With a hold for a payment claim,** the money lines are replaced by one fixed line: *"Your recent payment is being checked by a colleague."*

**AC-D2 — one block, always the same fields; the model chooses only whether.**
- **Why:** it is deterministic and testable, every figure traces to one uCRM row, and the guard has one shape to check.
- **The alternative:** sections the model picks (`<<ACCOUNT:pay>>`). It was rejected for now because each section multiplies the cases, and a mature answer to *"what do I owe?"* shows what the service is anyway.

### AC.7.3 Every field: source, wording, and when it is left out

| Field | uCRM source | Wording | Left out, or the block refused (R) |
|---|---|---|---|
| Time | The plugin's clock at the read, Kampala time | *"as our records show at HH:MM, <date>"* | Never left out |
| Services | `clients/{id}/services` (U's strict read, `R/lib/DishNetTools.php:188-213`): `servicePlanName`, else `name`; `status` | One line per **live** service (the codes N-AC4 settles). The state is *"active"*, or for a suspended code *"paused, payment due"* (prepaid) or *"suspended"* (postpaid) (AC-D12). Services on O15's excluded plans are listed too (AC-D13) | **R:** any code outside the settled map; a plan name empty or equal to a number; more than 6 live services |
| Monthly price | `totalPrice`, or the individual price when `hasIndividualPrice` (field names per N-AC4) | *"<CUR> <amount> a month"* on the service line | Left out unless AC-O11 (a) and N-AC4 settle the field |
| Paid-until or next invoice date | A service date field (N-AC4) | — | Left out until N-AC4 shows which field means what. `activeTo` is not "paid until" without that evidence |
| To pay now | `invoices?clientId=<id>` with the unpaid and partly-paid statuses N-AC2 settles, `limit=50`; the sum of `amountToPay` | *"To pay now: <CUR> <total>"* | **R:** the read returned 50 rows (completeness unproven); any `amountToPay` missing or negative; two currencies; **the sum ≠ uCRM's outstanding figure** (`accountOutstanding`, or the field N-AC1 settles); N-AC1 not yet fixed in code |
| Each unpaid invoice | the same rows: `number`, `amountToPay`, `dueDate` | Up to 4, oldest due first. *"due <date>"*, or *"was due <date>"* when past (computed by code against today, Kampala). Beyond 4: *"…and <n> more invoices (included in the total above)"* | **R:** an invoice without a number or due date |
| To resume | §AC.8 (AC-O5) | *"To resume the paused service: <CUR> <amount>."*, then the resume sentence | Only when a live service is paused. **R:** see §AC.8 |
| Resume sentence | `account_answer_resume_text`, no digits (§AC.12) | Default by N-AC7: *"Your service resumes once your payment is recorded."* only if uCRM reactivates automatically on payment; otherwise *"A colleague restores your service once your payment is recorded."* | Never a time |
| Last payment | `payments?clientId=<id>&limit=1` **with the explicit order N-AC3 settles**: `amount`, `createdDate` | *"Last payment we have recorded: <CUR> <amount> on <date>."* | Left out if none. **R:** if the order cannot be made explicit |
| Credit | `accountCredit`, or the sign N-AC1 settles | *"Credit on your account: <CUR> <amount>."* (AC-O6 a) | **R:** credit and outstanding both above zero; the two fields disagree |
| Currency | the invoice rows' and the client's `currencyCode` | The code as uCRM gives it | **R:** missing, or more than one |
| Pay page | `CustomerContact::payUrl($config)` (`contact_pay_url`) | *"Pay here: <link>"* | The line is left out if unset; the model may still give the public payment facts verbatim (`docs/22`) |
| Kit block | `sl_suspension_state` for the client (local; keyed by `client_id`, migration 057) | — | **R:** a row in a blocked or suspending state while uCRM shows no paused service. The records disagree, so a colleague answers |

**AC-D3 — a new strict reader, `AccountFacts`. The older gateway is untouched.**
- **What the reader does:**
  - reads with `withTimeouts(3, 5)`, as Part E's strict read and `QuoteChase` do (`R/lib/QuoteChase.php:246`);
  - validates every row;
  - holds the three maps (signs, invoice statuses, service statuses) as constants, fixed by the readings, with a test each.
- **Why new:**
  - `UcrmCustomerDataGateway` serves a live path that must stay byte for byte;
  - its invoice read has no status filter and no order;
  - its status map disagrees with production's.
- **What AC keeps from `CustomerDataTools`** is its rule: the client id is passed only by the server, and no method takes an id from a caller.

**AC-D13 — services on O15's excluded plans are listed.**
- **Why:** O15 (`ai_plan_exclude_ids`) keeps the assistant from **selling** those plans. A customer's invoices include their charges, so an account answer that hid them would not add up.
- **The model never sees the names.** Code places them.
- **The owner may overrule this.** The alternative shows them as *"another service"*.

### AC.7.4 Refusals: any doubt refuses the whole block

**AC-D4 — the whole block is refused, never shown in part.**
- On any (R) in §AC.7.3, on a read that is UNKNOWN, or when the rendered reply would exceed the 1,200-character cap (`R/lib/DishNetAiBrain.php:43`), even after the invoice lines are trimmed to 2, **the block is not placed.**
- The customer gets the unavailable sentence and the turn hands over, with the reason named for staff.
- **Why:** QF's rule. A quotation *"refuses rather than guesses"*, and *"a fee refusal never falls back to the model's own price list"* (`R/SAFETY.md:662-666`).

### AC.7.5 The guard on an AC turn

**AC-D8 — the guard is stricter on AC turns. Four rules:**
1. **No amount ever.** The model's own text may carry no amount-shaped token: a currency code, symbol or word next to a number, **of any size, whoever typed it first**. This closes blind spots 1 and 2 of §AC.3.4 for these turns.
2. **No digit at all when the block is placed.** When the reply places `<<ACCOUNT>>`, the model's text may carry no digit at all: no date, invoice number or figure.
3. **The block's own figures are added to the permitted set,** as QF's are.
4. **`_raw` is not walked on an AC turn.** The legacy arrays are not in its context (AC-D16), which closes blind spot 3.

A failure replaces the whole reply with `SAFE_FALLBACK` and hands over, as today.

**AC-D16 — on an AC turn, the AC section replaces THEIR SERVICES and ACCOUNT.** With AC off, or on a non-AC turn, the support and accounts prompts are byte for byte as today. **Why:** the money path must not run twice in two shapes, and B3.5's migration is not AC's to do.

### AC.7.6 Markers

**AC-D9 — how the markers combine.**
- `<<ACCOUNT>>` places the block after the model's text, as `<<QUOTATION>>` does.
- `<<ESCALATE …>>` in the same reply wins: no block is placed.
- `<<ACCOUNT>>` together with `<<QUOTATION>>` places neither, and hands over.
- A second `<<ACCOUNT>>` is ignored.

---

## AC.8 "How much to reactivate"

### AC.8.1 The evidence, and what is missing

| Fact | Status |
|---|---|
| Uganda's terms: billed in advance; an unpaid month pauses the service at the end of the paid period; it resumes when the payment is applied; **no reconnection fee** | Written in the profile (`R/profiles/uganda.json`); portal terms *"no late-payment or reconnection fee"* (`docs/67:552`) |
| The plugin's own pause message calls the sum of the unpaid invoices' `amountToPay` the *"Amount to resume"* | Code (`R/webhook.php:500-523`). It reads at most 10 invoices and adds what it gets: a silent cap AC must not copy |
| No reconnection or late-fee product in the catalogue | Code (`R/lib/FeeProducts.php`). Invoice lines never read (N-AC8) |
| `billing_model = prepaid` on Uganda | **Never read** (N-AC7) |
| uCRM's automatic suspension, its delay, late fees, automatic reactivation on payment | **Never read** (N-AC7) |
| A suspended service (code 3) in production | **Never observed** (N-AC4). What a non-paying Uganda customer looks like in uCRM today is itself unmeasured (N-AC15) |

### AC.8.2 The options (AC-O5)

- **(a), recommended: the sum of `amountToPay` over every unpaid and partly-paid invoice, shown only when it equals uCRM's outstanding figure, with no fee line.**
  - It is the figure the plugin already sends as *"Amount to resume"*, and Uganda's published terms add no fee.
  - Unlike the pause message, AC reads up to 50 invoices and refuses rather than caps (§AC.7.3).
  - *"No reconnection fee"* is said only if N-AC7 confirms `billing_model = prepaid` **and** N-AC8 finds no fee line.
- **(b) uCRM's outstanding figure alone.** Simpler, but it hides which invoices make it up, and one wrong sign reading flips it.
- **(c) No figure: *"A colleague will confirm the amount."*** The safest choice, and the request's own question goes unanswered.

**Not offered:** the next prepaid period added to the sum. Nothing in the terms or the code says resumption needs a month paid ahead. If the owner says it does, the figure must still be computed by code from the service's price field, after N-AC4, and that is a new decision.

**Ended services.** An ended service is not reactivated: it needs a new service. The block never lists ended services. A customer with live services who asks about an ended one is handed over. A former customer (ended services only) is not served by AC: U's former posture applies (*"ESCALATE when they want to reconnect"*).

**AC-D12 — the state word follows the billing model.**
- **"Paused, payment due"** if N-AC7 reads `prepaid`: the published terms' and the prepaid pause message's own word (`docs/46:148-152`).
- **"Suspended"** otherwise.
- **Never "blocked", "cut" or "disconnected".**

---

## AC.9 What the assistant must never do (with AC on)

1. **Promise reactivation or a time.** No *"you'll be back on in an hour"*, and no *"we will restore it today"* (`R/lib/DishNetAiBrain.php:1211`; §AC.8).
2. **Waive, negotiate, discount, extend, split a payment, credit, refund or compensate,** or hint that any might be possible. A request for any of them goes to a person (`RULE_DISCOUNTS_TO_SALES`, `OBJECTION_DISCOUNT`; NEVER_AUTO `refund`, `compensation`, `dispute`, `cancellation`, `payment_claim`).
3. **Type an amount, a date, an invoice number or a plan name on an AC turn.** Code places them (AC-D1, AC-D8).
4. **Confirm a payment as received** unless it is the block's *"last payment we have recorded"*, read from uCRM this turn. **Never ask for a second payment.**
5. **Restate a balance after the customer says they have paid** (the hold, §AC.10.3).
6. **Discuss another person's account,** or confirm that another person is a customer, holds a service, or shares this number. Claimed authority (*"I am the spouse / the accountant / staff"*) changes nothing (`R/lib/AiSecurityPolicy.php:64-67`; rule 7, `R/lib/DishNetAiBrain.php:423-430`).
7. **Treat a typed name or number as identity** (AC-D7).
8. **Answer a number on Part X's list, or a client Part XT holds.** That includes the account answer, the voice acknowledgement and anything else (`W:255-259`; `docs/78` XT-D4).
9. **Answer for a VIP client** (AC-O10; *"VIP suspension is silent for the customer"*, `R/SAFETY.md`).
10. **Answer on South Sudan, or about a South Sudan account,** or state a currency it was not given (`R/lib/DishNetAiBrain.php:548-550`).
11. **Start a conversation about money:** no follow-up, chase, offer or win-back carrying account content (AC-D14; `R/lib/FollowUpPolicy.php:174-181`).
12. **Direct a payment anywhere but the published payment facts or the pay page** (`RULE_PAYMENT_SAFETY`).
13. **Speak while a colleague has the chat.** The human pause and `human_active` stop the turn before AC (`W:292-305`).

---

## AC.10 Hand-over to staff

### AC.10.1 When AC hands over

**Every hand-over goes through `Handover::escalate` with a reason** (`R/lib/Handover.php:20-84`):
- the Inbox mark `needs_human` ("Needs Reply");
- the `wa.escalation` event;
- the alert, routed by **the line's hand-over setting** (AC-O9, as E10).

| Reason (for staff, in words) | Trigger |
|---|---|
| Says they have paid | `PaymentClaim::claim()` on the customer's message (`R/lib/PaymentClaim.php`, 5.18.108: a clear statement or a transaction-ID shape; anything doubtful is null), or the model's `<<ESCALATE account>>` |
| Disputes an amount; asks for a discount, waiver, more time, refund, credit; a lower plan; to cancel | The model's `<<ESCALATE account>>`; the escalation words (`R/lib/EmailReplyPolicy.php:111-116`) |
| Asks about another person's account; writes for someone else; says the number is new to them | The model's `<<ESCALATE account>>` |
| Account records unavailable, or disagree | AC's read is UNKNOWN, or a refusal (§AC.7.4) |
| Writes from a number that is not the account's billing number; the number is on several records | §AC.5.2 |
| Asks for a person | `asksForHuman` (`R/lib/DishNetAiBrain.php:2269-2276`), as today |

### AC.10.2 What the customer and staff see

**The customer:**
- the model's one acknowledgement sentence (no figure), then the operator's holding line `ai_handover_message` if one is set, as today;
- on a read failure or a refusal, the fixed `account_answer_unavailable_text`. Its default is *"I can't see your account details right now. A colleague will get back to you shortly."*

**Staff:**
- **The alert's form.** Part E's shape: the customer's display name and number, the line, and the reason in words (`R/lib/AlertService.php:152-189`). For example: *"DishNet: <name> (+<number>), an existing customer, asked about their account on <line>. They say they have paid. Please check and answer them."*
- **No amount** is ever in an alert (`R/SAFETY.md:591`).
- **When a block was sent,** the alert adds *"The account summary they were sent is in the chat."*
- **Cooldown.** Part E's 3 hours, per conversation.

### AC.10.3 The hold

**AC-D10 — a hold per conversation:**
- **What arms it:**
  - a payment claim;
  - any AC hand-over for a dispute, a request on the never-do list, another person's account, or doubt about who is writing.
- **What it does:**
  - **a payment-claim hold** replaces the money lines with *"Your recent payment is being checked by a colleague."*;
  - **any other hold** places no block at all.
- **What lifts it:**
  - **a payment-claim hold** ends by itself only when uCRM shows a payment for the client recorded after the claim (read on the next AC turn);
  - **every hold** ends when a colleague presses *"Release account answers"* on the Inbox chat. **Nothing else lifts it, and there is no timer.**
- **Why.**
  - A mature account team never restates a balance the customer says they have paid, and a payment reaches uCRM only when a person records it (`docs/31:30-33`).
  - After doubt about who is writing, it never carries on disclosing.
  - A timer would bring back the old balance while the payment is still unrecorded.
  - The failure direction is a colleague, which is safe. It is the same reason Part XT lets nothing lift a hold by itself (XT-D1).
- **Its rows** live in a new table, one row per conversation (§AC.15). With the switch off they do nothing.

---

## AC.11 Freshness and failure

**AC-D5 — no cache. Live reads, each bounded.**
- **The reads:** at most three uCRM reads per AC turn (the client, the unpaid invoices, the last payment), each with 3 s to connect and 5 s in all, and 15 s for the three together. U's services read is reused, as Part E reuses it (`W:2959-2969`). Everything else is local: the phone table, the kit-block row and the VIP cache.
- **Why no cache:**
  - about forty clients hold a live service, and account questions are few, so a live read costs little;
  - a payment recorded a minute ago shows at once.
  - A cache would need invalidating on `payment.add`, `payment.edit`, `payment.delete`, `invoice.*` and `service.*`, and the payment-gap job exists because webhooks can be lost (`R/cron_crm_payment_gap.php`).

**A payment just made:**
- the block always ends with *"A payment made recently may not show here yet."*;
- a claim arms the hold (§AC.10.3);
- the block's *"Last payment we have recorded"* is uCRM's, never the customer's.

**uCRM unreachable, slow or answering malformed data:**
- **No block.** A read that is UNKNOWN is never shown as zero, *"nothing owed"* or *"no account"*.
- **The prompt says *"account answer: unavailable right now"*.** The model answers non-account questions as the line normally does, and hands over account questions with the unavailable sentence.
- **E4 is unchanged.** If uCRM cannot be read for the identity itself, the turn is not identified and the assistant replies as normal.
- **No figure from an earlier turn is ever restated.** The assistant's earlier replies are not in the guard's permitted set (`W:1339-1341`), and on an AC turn the model never saw them as figures.

**The local stores:**
- **Stale phone table:** a number moved to another client in uCRM, whose `client.edit` was lost, stays in the table until the next sync. N-AC6 measures how complete the sync is.
- **Unreadable stores:** an unreadable phone table, kit-block table or VIP cache counts as a doubt, and the turn is not an AC turn.

---

## AC.12 Switches and their order

### AC.12.1 Settings

All Uganda only, read every turn, in `tools/set_config.php`, and every key added to `$FLAGS`.

| Key | Type | Default | Refused when |
|---|---|---|---|
| `account_answer_enabled` | bool | absent = **off** | Turned on while Part U's switch is off; or, under AC-O12 (a), while Part XT's switch is off |
| `account_answer_scope` | text | `account` (AC-O1 a) | Not `account` or `all` |
| `account_answer_lines` | text | `sales,support,accounts` (AC-O7 a) | Any other word |
| `account_answer_money` | bool | **off** | Turned on while `account_answer_enabled` is off, or before the build's own check confirms the three maps were fixed from readings |
| `account_answer_price` | bool | off | AC-O11 (b) chosen, or N-AC4 not settled |
| `account_answer_resume_text` | text | blank = the default by N-AC7 | It contains a digit, or is longer than 200 characters (as `price_hi_text`, D-14) |
| `account_answer_unavailable_text` | text | blank = the built-in text | It contains a digit, or is longer than 300 characters |

`tools/sales_followup.php show` reports the switches beside Parts E, U and V.

### AC.12.2 The order

1. **5.18.109 as decided,** with AC-O2's answer for Part E and Part U.
2. **The readings N-AC1 to N-AC17,** before the design is final (§AC.14).
3. **The build,** in the first release after Part XT. **The deploy leaves every AC switch off.**
4. **Before the switch, all of these hold:**
   - Part U on;
   - Part XT on, or O-TAG re-attested (AC-O12);
   - the `ai_check` mask extended (F-AC5).
5. **`account_answer_enabled` on, with money off.** Services, state and the pay page only.
6. **After a week:** a sampled check of AC's answers (`scripts/dnb-ai-check.sh`, amounts masked; the owner sends back the log file). Then `account_answer_money` on (AC-O13).
7. **Optionally, later:** `account_answer_scope = all` (AC-O1 b).

**Rollback.** Each switch off, in reverse order. The hold rows stay, and do nothing while AC is off. Nothing in uCRM is touched at any step.

---

## AC.13 Logs, stores and the AI provider

**AC-D15 — logs carry the conversation id and an outcome code only.** Examples of outcome codes: `ac:placed`, `ac:held`, `ac:refused:sum`, `ac:unavailable`, `ac:not_billing_number`.
- **Counts may appear:** live services and unpaid invoices.
- **Never in a log:** an amount, a name, a phone, a plan name, an invoice number or a client id.
- **Why:**
  - `R/SAFETY.md:910-919` rules out phones but *"names, e-mail addresses and amounts are not ruled on"*, so AC rules on them;
  - Part E's log carries no client id either (`docs/81:3534`).

**The store.**
- **The Inbox keeps the full message bodies** (`conversation_messages`, `docs/74` §H.2.5). Every block sent is stored there with its figures, as reminders and receipts are stored today. That is a stated cost, not a new kind of exposure.
- **The hold table stores no amount.**

**The AI provider** receives the account's shape (§AC.7.1) and never a figure, a date, an invoice number or a plan name from the account (AC-D1). That answers the earlier survey's D-13 by construction.

**`scripts/dnb-ai-check.sh`** prints real replies. Its mask removes e-mails, kit numbers and phones only (`scripts/lib/ai_check.php:34-39, 490-521`). **It must mask every amount in an AC block before AC is switched on** (F-AC5).

---

## AC.14 Readings needed before building (read only, on the server, run by the owner)

**One new script, `scripts/account-answer-readings.sh`,** with its `.php`, modelled on `scripts/part-e-readings.sh`.

**How it runs:**
- inside the plugin's container, as the book's owner;
- through a GET-only wrapper whose allow-list adds `invoices`, `payments`, `clients/[0-9]+/services` and the settings endpoints `crm_check_settings` probes;
- with the book opened read-only.

**What it prints:**
- counts, ids, key names, types and sign classes only;
- **never** a name, a phone number, a plan or product name, an amount or a message text;
- it masks every run of 9 or more digits.
- **An empty answer is printed INCONCLUSIVE, never as zero.**

**Its log** is mode 600, under `/root/dnb-sales/`. **Send back the log file (cat it), never a copy of the terminal.**

**Two readings need a client the owner picks.** Both are given by the uCRM page id: `--owes <id>` (a client with a known unpaid invoice) and `--credit <id>` (one in credit), if one exists.

| | What it reads | What it prints | Why: what it decides |
|---|---|---|---|
| **N-AC1** | `clients/{id}` for the two chosen clients; then over every live-service client: `accountBalance`, `accountOutstanding`, `accountCredit`, and whether unpaid invoices exist | For the two: the **sign** of each field (+, 0, −, absent). Over all: counts of clients per sign combination | **Which sign means "owes"** (§AC.3.5 point 1); whether `accountCredit` exists; the consistency check of §AC.7.3; F-AC1 |
| **N-AC2** | `invoices?clientId=` for the chosen clients and a sample of 50 invoices | Counts per `status` integer, beside `amountToPay > 0` yes/no and `amountPaid > 0` yes/no | Which invoice status map holds (point 2); the unpaid filter |
| **N-AC3** | `invoices?clientId=<owes>&limit=1` and `payments?clientId=<owes>&limit=1`, with and without `order`/`direction` | The returned ids only, and which is newer by date | Whether "last" can be read, and with which parameters (point 4 of the earlier survey) |
| **N-AC4** | `clients/services` over all clients (repeats N-E1); one live service's keys | Counts per service `status` code (is code 3 present?). For one live service: key names and types only (date fields, price fields, `hasIndividualPrice`) | The status map (point 3); which field is the monthly price (AC-O11); whether a "paid until" date exists |
| **N-AC5** | Every client's record (the cache and live pages), under the five `phonesOf` keys and `contacts[].phones[]` | Counts: clients per number of phones; numbers held by 2 or more clients under any key; live-service clients whose linked WhatsApp chats come from a number that is not their billing number; clients whose reminder phone and pause-message phone differ. On the `--owes` client: does `clients?phone=` filter, and does `clients?search=` find a number held only on a second contact (yes/no) | The size of ID-A's "not the billing number" cost; whether the live search can serve rule (2); whether `contacts[].phones[]` is used |
| **N-AC6** | `client_search_index` against uCRM's client count | Counts: index rows, uCRM clients, archived clients in the index | Whether the sync is complete enough to feed the AC phone table |
| **N-AC7** | `billing_model` on Uganda; uCRM's settings endpoints | Its value. For each endpoint: exists or not, and the presence and value of automatic suspension, its delay, automatic reactivation on payment and late fees (booleans and day counts only) | The state word (AC-D12); the resume sentence; *"no reconnection fee"* (AC-O5) |
| **N-AC8** | Products and invoice lines over 90 days | Counts of lines whose description matches reconnection, reconnect, late, penalty or restore (description pattern only) | Whether any fee is charged to resume (AC-O5) |
| **N-AC9** | `currencyCode` on clients and invoices | Counts per code | The currency rule (§AC.7.3) |
| **N-AC10** | Live-service clients per organization | Counts per organization id | The organization rule (AC-O14) |
| **N-AC11** | Per live-service client: unpaid invoices and their sum against `accountOutstanding` | Counts: clients with 0, 1, 2–4, 5–49, 50+ unpaid invoices; partly-paid count; **clients where the sum agrees or disagrees** (never the amounts) | Whether §AC.7.3's consistency check would refuse often; the 4-line display |
| **N-AC12** | Clients with two or more services | Counts of status mixes | Multi-service wording |
| **N-AC13** | VIP-tagged Uganda clients | Count | AC-O10's size |
| **N-AC14** | Inbound per line over 14 days from linked chats (repeats N-E3); messages containing *owe, balance, invoice, bill, pay, paid, reconnect, suspended, disconnected* | Counts per line, and per word | Where AC is needed (AC-O7); the expected volume |
| **N-AC15** | `sl_suspension_state` | Counts per `state`; how many belong to clients whose uCRM services read active | Whether a paused customer shows in uCRM at all; the kit-block refusal |
| **N-AC16** | The settings `tools_legacy_phone_match`, `ai_shadow_compare`, `ai_tools_token` (set or not), `shopbot_ai_url` (set or not), `wa_bot_enabled`, `wa_auto_reply_enabled`, `wa_accounts_autoreply_enabled`, `ai_handover_message` (set or not), `contact_pay_url` (set or not), and Part E's and U's switches | Values, or set/not set | No loose matching on; whether F-AC4's path is reachable; the pay-page line |
| **N-AC17** | Payments over 30 days | Counts per payment method, and how many were recorded by a user rather than an automatic gateway | How often the payment-claim hold will wait for a person |

**Not needed:** South Sudan's readings, because AC is Uganda only (AC-O14).

---

## AC.15 Build plan (after 5.18.109; proposed for the first release after Part XT)

| Milestone | What | Done when |
|---|---|---|
| **AC-M0** | `scripts/account-answer-readings.sh` and `.php`, a harness with weakened copies, the owner's run, and the log recorded | The readings are recorded and the three maps are decided in this document |
| **AC-M1** | `AccountFacts`: the strict reader, the three maps as constants, the consistency checks and the refusals. Tests with fictitious amounts only | Every (R) of §AC.7.3 has a case and a weakened copy |
| **AC-M2** | Identity: the AC phone table (a migration), its writers on the sync, `client.add` and `client.edit`, and `AccountIdentity` (ID-A, or the owner's choice) | §AC.5.2's five rows each have a case. The turn identity is byte for byte |
| **AC-M3** | `AccountBlock::render()`, the settings and their refusals, the resume and unavailable texts | Layout cases. The 1,200-character trim and refusal |
| **AC-M4** | The worker: eligibility (§AC.4.3), the AC section in the prompt, the posture, marker handling, the guard's AC rules (§AC.7.5), the Part E interplay under both scopes, the hand-over reasons, and the hold (a migration) | Cases for the order of §AC.4.3; a payment claim to a hold to a recorded payment; Part X and XT first; South Sudan byte for byte |
| **AC-M5** | Staff: the alert's reasons, the Inbox hold indicator and *"Release account answers"*, `sales_followup.php show`, and the `ai_check` amount mask | Screen cases; the mask's weakened copy |
| **AC-M6** | Release: the full suite, weakened copies, the review workflow, the deploy script (every switch off), the rehearsal, and the owner's switch-on steps | The rehearsal passes. The switch-on steps are printed as separate commands, **never a deploy and its rollback in one block** |

Each milestone is reviewed by two read-only reviewers before the next starts, as Parts E, U and V were.

---

## AC.16 Found while designing (recorded, not AC's to fix)

- **F-AC1 — the live accounts number may state the balance backwards.**
  - **Today:** its ACCOUNT block reads a positive `accountBalance` as *"OWED"*; three other places read positive as credit.
  - **If N-AC1 confirms positive means credit,** that block tells an owing customer they are *"in CREDIT"*, and the reverse. The accounts number has had almost no traffic, so the exposure is small.
  - **Recommended:** a defect fix of its own, as soon as N-AC1 is read. If the fix cannot ship quickly, the accounts number's account block is switched off.
- **F-AC2 — the customer portal's invoice status map** (`R/lib/CustomerAccountService.php:206-216`) would leave unpaid invoices out of *"outstanding"* if the 0–4 map holds. N-AC2 settles it. Staff and customer-app scope.
- **F-AC3 — the guard walks `_raw`** on support and accounts, so every scalar of the full uCRM records is permitted on those numbers. AC removes this on its own turns; legacy turns keep it until B3.5.
- **F-AC4 — `ai_tools.php`'s `account` and `invoices` tools accept any `client_id`.** The header rule that the id must come from `identify_customer` is not enforced (`R/ai_tools.php:117-130`). The tools are off unless `ai_tools_token` is set (N-AC16).
- **F-AC5 — `dnb-ai-check.sh` masks phones, e-mails and kit numbers, but not amounts or names.** It must mask amounts before AC is switched on.
- **F-AC6 — the turn identity's one-phone index.** A number on A's first contact and B's second contact is identified as A on every turn, every number, both tenants. AC closes this for its own turns only (AC-D6). Widening the index for every turn is its own decision.
- **F-AC7 — the pause message sums at most 10 unpaid invoices and states the sum** (`R/webhook.php:509-521`). An eleventh invoice would be left out of *"Amount to resume"*. N-AC11 shows whether any client is near that.
- **F-AC8 — two prompt rules disagree on billing.**
  - Support says *"point them to accounts"* (`R/lib/DishNetAiBrain.php:1212-1213`).
  - Sales says *"never send them to a different number"* (`:1185-1187`).
  - With AC on, a billing question on support is answered there. With AC off, the contradiction stays.

---

## AC.17 Known limits

- **A reassigned number, a shared handset or a SIM swap** gets the block, exactly as it already gets the reminders. Only AC-O4 (b) or ID-C narrows this.
- **A customer who writes from a number that is not their billing number** gets a colleague, not an answer. The remedy is uCRM's contact order: the number they use made the first contact phone.
- **A payment made but not recorded** shows only as the hold's line, and only once the customer says they have paid.
- **The block is in English.** The model's sentences may follow the customer's language.
- **Voice notes and media** follow today's paths (E9). A spoken account question gets the voice path's hand-over.
- **A colleague must release a hold.** Until then that conversation gets no block (by design).
- **Money waits for the readings.** Until N-AC1 to N-AC4 and N-AC11 are read, the money lines cannot be switched on.
- **What "paused" means in uCRM here has never been seen** (N-AC4, N-AC15). The first real pause is the first live test of the state words; Part E's warn line and Part U's `other` remain the first signals of a surprise.

---

## AC.18 Decisions taken in this draft (each goes through review)

| Id | Decision | Reason, in one line |
|---|---|---|
| AC-D1 | The model never sees an account figure; code places them | It cannot misstate what it never had, and nothing money-shaped reaches the AI provider |
| AC-D2 | One block, always the same fields; the model chooses only whether | Deterministic, testable, every figure traceable |
| AC-D3 | A new strict reader; the older gateway untouched | The gateway serves a live path and its invoice read has no filter or order |
| AC-D4 | Any doubt refuses the whole block, and the turn hands over | QF's rule: refuse rather than guess |
| AC-D5 | Live reads, no cache, 3 s/5 s each, 15 s in all | Few clients, few turns; a just-recorded payment shows |
| AC-D6 | An AC-only table of every phone; the turn identity stays byte for byte | Proves "no other client holds it" without changing every turn |
| AC-D7 | A typed name, account or invoice number never unlocks anything | `CustomerIdentity`'s rule; a check would be a new design |
| AC-D8 | On AC turns: no amount of any size in the model's text, no digit when the block is placed, no `_raw` | Closes the guard's three blind spots for these turns |
| AC-D9 | ESCALATE wins over ACCOUNT; ACCOUNT never goes with QUOTATION | One outcome per reply |
| AC-D10 | A hold after a payment claim or doubt; lifted by a newer recorded payment (claims) or a colleague, never a timer | Never restate a balance the customer says they paid |
| AC-D11 | Former customers and ended services are not served | E2; reconnecting an ended service is a sale |
| AC-D12 | "Paused, payment due" under prepaid, "suspended" otherwise; never "blocked" | The published terms' own word |
| AC-D13 | Services on O15's excluded plans are listed (the owner may overrule) | O15 governs selling; invoices include them |
| AC-D14 | No proactive account message | `FollowUpPolicy`: provenance decides content |
| AC-D15 | Logs carry the conversation id and an outcome code only | SAFETY does not rule on amounts; AC does |
| AC-D16 | On AC turns the AC section replaces THEIR SERVICES and ACCOUNT; elsewhere byte for byte | One money path, not two; B3.5 is not AC's |

---

## AC.19 Questions for the owner

**The first option in each row is the recommended one.**

| | Question | Options | Why the first |
|---|---|---|---|
| **AC-O1** | Part E (28 Nov) says existing customers get one fixed reply, then staff, *"not the assistant"*. What should change? | **(a) Account questions to the assistant; everything else stays as Part E decided.** (b) The assistant answers existing customers on everything. (c) Keep Part E whole: no account answers where existing customers write | It gives exactly what was asked now, keeps the 28 Nov choice for faults and complaints, and can be widened later with one setting |
| **AC-O2** | O-4 (20 Dec) switches Part E and Part U on next. Until Part AC is built, what should happen? | **(a) As planned: E and U together now; AC narrows E when it ships.** (b) U alone now; E stays off until AC. (c) Neither until AC | Nothing of the new request can be delivered before AC exists, so the 28 Nov choice still serves best in the meantime |
| **AC-O3** | When does a WhatsApp number count as "this customer" for an account answer? | **(a) Only the client's billing number (the phone reminders go to), held by no other client.** (b) Today's identity, as the accounts number uses. (c) Only chats a colleague has confirmed once | The answer then goes only where uCRM already sends that client's invoices |
| **AC-O4** | May a matched customer see amounts without a further check? | **(a) Yes: plan, state, what is to pay, each unpaid invoice, last payment.** (b) Plan and state now; amounts after they send one of their invoice numbers. (c) Plan and state only; amounts always from a colleague | Reminders and the pause message already send the same figures to the same number unasked |
| **AC-O5** | What is "the amount to pay to reactivate"? | **(a) The total still to pay on unpaid invoices, shown only when it matches uCRM's own outstanding figure.** (b) uCRM's outstanding figure alone. (c) No figure; a colleague confirms | It is what the plugin's pause message already calls "Amount to resume", and Uganda's terms add no fee |
| **AC-O6** | A customer in credit asks what they owe. | **(a) "Nothing to pay now" and the credit amount; refund requests go to a colleague.** (b) "Nothing to pay now" only | A mature account team says what the credit is, and the line appears only when two uCRM fields agree |
| **AC-O7** | On which numbers? | **(a) Every Uganda number where existing customers write: sales lines, support and accounts.** (b) Support and accounts. (c) Accounts only | The readings show existing customers write to support, not accounts |
| **AC-O8** | Plan changes from an existing customer. | **(a) Upgrades and an extra connection stay a normal sale, as today; downgrades and cancellations go to a person.** (b) Every plan change goes to a person | That is the live rule for existing customers, and the quotation already prices from uCRM |
| **AC-O9** | Who is told on an account hand-over? | **(a) The line's hand-over setting, as every hand-over and Part E's alert.** (b) Always the central desk | One routing rule for staff, already decided in E10 |
| **AC-O10** | VIP clients. | **(a) No account answers; a colleague answers.** (b) Account answers without the paused and resume lines | Their suspension is silent by design, and an automatic answer could say "paused" |
| **AC-O11** | Show what the customer pays a month? | **(a) Only once the reading shows which uCRM field holds the price they actually pay.** (b) Never; the plan name only | An individual price and the plan's price can differ, and a wrong monthly figure reads as a promise |
| **AC-O12** | When does AC ship, relative to Part XT? | **(a) In the first release after Part XT, switched on after XT.** (b) Before XT, relying on Part X's list and a fresh "no client is tagged" confirmation | A tagged client must never get an account answer, and XT is the only automatic hold for the tag |
| **AC-O13** | Switch on all at once? | **(a) Plan, state and the pay page first; amounts after a week's sampled check.** (b) Everything at once | The amounts rest on four readings and are the costliest thing to get wrong |
| **AC-O14** | Which customers? | **(a) Uganda only, the quoting organization only; South Sudan unchanged.** (b) Uganda, every organization | As Parts E, U, V and QP. South Sudan charges fees Uganda does not |
