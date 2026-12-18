# 77 — Uganda: the AI quotation carries the staff summary's fields — fees, monthly support, payment, Reply YES (5.18.108, Part QF: design 10 December 2026, built 11–12 December)

**Status: BUILT as 5.18.108, not deployed.** 5.18.108 is Part QF and nothing else (owner, 11 Dec: "QF alone first
(Recommended)"). It is cut on 5.18.107 (`771a3c1`). The parts drafted for 5.18.108 in
`wip/design-5.18.107/77-uganda-price-hi-same-day-leads-5-18-108-draft.md` (H, S, N, L, E and V/U) move to 5.18.109
unchanged; that draft becomes 5.18.109's document.

- **§QF.1–§QF.11 are the design**, doc 78 of the drafts at revision 4, reviewed four times (§QF.R), with the owner's
  answers of 10 and 11 Dec. They are carried here word for word, so that every marker "5.18.108 (root docs/77 §QF.x)"
  in the code resolves to the text it was built from. Their "Nothing is built" is the design's own status on 10 Dec.
- **§QF.12** says what building Part QF alone changed (11 Dec). **§QF.13** is the build record: files, tests, weakened
  copies and the review. **§QF.14** is the release. **§QF.15** is the deploy script. **§QF.16** is the owner's steps
  after the deploy, in order: the plan operation and the Support Charges surcharge (QF-O15, QF-O16), then the switches.
  Where §QF.12–§QF.16 and an earlier section differ, the later section is right.
- Where §QF.1–§QF.11 say "doc 77's §K–§P", or "the switch-on step (doc 77 §K, H4)", read §QF.13–§QF.16.
- Every path under `dishnet-hybrid-sudan/` is written `R/…` in §QF.1–§QF.11 (5.18.107's tree); §QF.12 onwards cite the
  5.18.108 tree by path relative to `dishnet-hybrid-sudan/`.

## QF. Part QF — the quotation carries the staff summary's fields: fees, monthly support, payment, Reply YES (owner, 10 Dec)

**Status:** REVISED DRAFT, revision 4, 10 Dec. Review 4 is applied. It follows:
- Review 1: 13 confirmed findings, 19 minor findings and the integrator's rulings R1–R9;
- Review 2: 6 confirmed findings, 13 minor findings and the rulings S1–S6;
- Review 3: 4 confirmed findings and 13 minor findings;
- Review 4: 8 confirmed findings and 12 minor findings, with the integrator's ruling T1 on QF-O9;
- the owner's answers of 10 Dec. QF-O1, QF-O2, QF-O3 and QF-O9 are decided. QF-O4 to QF-O8 and QF-O10 keep their recommended defaults, which the owner did not change.

The records are in §QF.R. Nothing is built. Uganda only. Every new behaviour sits behind a switch that is off at the deploy. South Sudan stays byte for byte as it is. **No switch and no assistant setting changes before the release** (R6). The owner's corrections of uCRM prices reach the live assistant's figures within 60 seconds, as every price does; §QF.9 says what that does before the switch-on. **The switch-on no longer waits on an owner question.** It waits on readings and checks (§QF.9). It does not wait on the plan-price operation either; doing that operation first is recommended (§QF.9 step 2).

**Paths.** `R/` is the released 5.18.107 tree (commit `771a3c1`). `W:` is `R/workers/AiReplyWorker.php`. Paths that start `docs/`, `wip/`, `scripts/` or `dishnet-web-uganda/` are from the repository root. Line numbers are 5.18.107's. Where a doc 77 part (H, N, L, E, U) moves a line, the build re-anchors on the text, never on the number.

**Names.** "The 10 Dec staff quotation" is the uCRM quotation whose staff summary the owner sent on 10 Dec. Only its line prices are quoted here.

**Asked for** (owner, 10 Dec, paraphrased, no customer data): the AI's WhatsApp quotation must carry every field of the staff order summary that uCRM's `quote.add` sends. That means:
- the package lines: kit, plan, installation, Regulatory Fee, pivot mount, Support Charges;
- One-time, First month and the monthly amount after it, and Total;
- the tax sentence and the payment lines;
- "Reply YES to proceed".

This applies to the Standard Kit and the Mini Kit, each with its Residential plan.

### QF.1 Summary

**The owner's decisions, 10 Dec (binding):**

| | Decision | Where it lands |
|---|---|---|
| **D1** | The **Regulatory Fee** is the same one-time fee on every kit, Standard and Mini. The 10 Dec staff quotation carried UGX 437,036 as a uCRM PRODUCT line. | One uCRM product, named on both kits in `catalogue.json` (§QF.4) |
| **D2** | **Support Charges** is paid **every month**. On the 10 Dec staff quotation it was UGX 50,000, a uCRM PRODUCT whose unit the PDF prints as "Monthly". It belongs with the plan in the monthly amount, never in the one-time total. Today the staff summary counts it in One-time. That defect is fixed too. | The block's Monthly (§QF.3); the staff summary (§QF.5); the AI's price list (§QF.4.5) |
| **D3** | Residential (up to 350 Mbps) is UGX 285,185 a month and Residential Lite is UGX 203,704 (decided 23 Nov, `docs/07-change-control.md:17095-17099`). Whether the uCRM **service plans** already carry those prices is read first (N-QF2). The staff summary's "then 329,000" is a stale price on a plan of that name: the active plan's, or an inactive twin's (§QF.2.3 item 4). | Readings first, then an owner operation designed from them; no release (§QF.9 steps 1–2) |
| **D4** | The AI's quotation ends with the payment lines and "Reply YES". A customer's YES alerts a salesperson, who makes the uCRM quotation. That quotation then sends the staff summary and the PDF, and Part K applies from then on. | §QF.6 |

**The owner's answers, 10 Dec (binding; §QF.10.5):**

| | Answer | Where it lands |
|---|---|---|
| **QF-O1** | The Regulatory Fee **is** the UCC registration fee. | The tax wording: the block keeps `QuoteTaxLine::TEXT`, and the two facts the model repeats name no UCC charge (§QF.3.3, §QF.8.2). Two Knowledge Base rows are reworded (§QF.8.2) |
| **QF-O2** | A Mini connection carries the **same** Support Charges, UGX 50,000 every month. One fee product serves both kits. | §QF.3.4, §QF.4.1. The Mini kit's and Mini mount's prices as sold are still read from uCRM (N-QF3, §QF.9 step 4) |
| **QF-O3** | uCRM **already bills** Support Charges every month. | One confirming check in the switch-on step (§QF.9 sub-step 2b); no waiting on a question |
| **QF-O9** | Existing customers **keep their current price**. | Read first: every Residential plan, active and inactive, and what each group of services on it bills (§QF.9 step 1). The plan-price operation is then designed from those facts and reviewed before anything in uCRM changes (§QF.9 step 2) |

**Rules kept:**
- Every figure comes from uCRM at reply time, never from the settings text or the Knowledge Base.
- The code refuses rather than guesses.
- Uganda only.
- New behaviour sits behind a switch, off by default.
- "A line you do not have is named, never dropped" (`R/lib/DishNetAiBrain.php:1058-1063`).
- Part Q's both-options rule O11 (docs/76 §O, 25 Nov) stands: both options in full, Standard first.

**What changes for the customer** (after the one switch-on step, §QF.8, §QF.9):
- **Lines.** The AI's quotation lists six lines per option, in the staff summary's order: kit, plan, installation, Regulatory Fee, pivot mount, Support Charges. The plan line and the Support Charges line say "per month".
- **Totals.** Each option shows One-time, "First month: … (then … per month)" and Total, in the staff summary's words.
- **Correct amounts.** One-time no longer understates the cost by the Regulatory Fee. The monthly amount includes Support Charges, on both kits (QF-O2).
- **The tax sentence** is the staff summary's (`R/lib/QuoteTaxLine.php:27`). It is true beside the printed Regulatory Fee line, which is the UCC registration fee (QF-O1). The block's own default credits the UCC fee to the kit price (`R/lib/ConnectionQuote.php:40`). It is no longer used.
- **A kit price given outside the quotation** carries a note that the one-time Regulatory Fee comes on top of it, never that the fee is inside it (§QF.8.2).
- **The payment lines** follow, exactly as the staff summary prints them (`R/lib/PaymentOptions.php:48-54`). A fixed lead-in comes first and ties payment to the official quotation: "How to pay, once your quotation is confirmed:" (R1, §QF.3.3).
- **The closing.** The quotation ends "Reply *YES 1* for Option 1 or *YES 2* for Option 2 to proceed." A YES gets a short fixed answer: a colleague will prepare the quotation.
- **A payment claim.** A customer who states plainly that they have paid gets a short fixed answer and is handed to a person, who checks the payment (R1, S1, S2, §QF.6.11). This applies after the AI's quotation, before any hand-over.
  - A question about paying is never taken as a claim.
  - After a hand-over, a person is already handling the chat and sees the message in the Inbox.
  - No code records or matches a payment.
- **A fee product missing or doubtful in uCRM.** A fee product may be missing, doubtful, taxable, or labelled differently from its name in uCRM. The customer then gets no code-built quotation and no price list of the model's own. A price question gets the colleague line, the chat is handed to a person, and staff are alerted. This is exactly what happens today for a refused item at reply time (R5, §QF.3.6).

**What changes for staff:**
- **A YES alerts a person** through today's hand-over path, on its own alert key. The alert names the option and reminds the salesperson of both fees. The chat shows "Needs Reply" in the Inbox.
- **The staff summary moves Support Charges** from One-time to the monthly figures. "Then … per month" is the plan's service-plan price plus the fee's uCRM product price. When any part is unknown, no "then" is printed at all (R4, §QF.5).
- **Inactive plans.** When an inactive plan has the same spelling as an active one, "then …" reads the active plan (§QF.5.3). The website stops listing the inactive one (§QF.5.6).
- **The AI's general price list** shows the two fees under their own heading, as one-time or monthly. It never shows them under HARDWARE as "one-time" (§QF.4.5).
- **"UCC" and the follow-ups.** Our own quotation's tax line says "UCC". That word no longer makes the plugin close a follow-up as "escalated" when it comes from code-built text. Nor does it when the model repeats an operator fact word for word (R2, §QF.7.3).
  - A paraphrase in the model's own words still closes one (§QF.10.4).
  - Neither recommended fact carries an escalation word (S5, §QF.8.2).
- **Standard quotation records.** Every one in force for a kit must carry both fee products before the switch-on (QF-CK3, §QF.9).
- **The uCRM quotation is still made by hand.** The salesperson makes it. Nothing here creates a uCRM quotation.

**Order of operations (R6).**
- **Before the release,** the owner only takes read-only readings and corrects uCRM data the owner owns.
  - The plan readings come first (N-QF2, N-QF10; QF-O9, §QF.9 step 1). The plan-price operation is then designed from them as its own short step and reviewed before anything in uCRM changes, with a before/after invoice check and an explicit undo (§QF.9 step 2).
  - The live assistant's figures follow corrected prices within 60 seconds. The owner chooses when to correct them (§QF.9, QF-O10).
- **The tax-wording settings and the two Knowledge Base rows** change only together with the switches.
- **Switching on is one step.** It comes after:
  - the fee products are verified: one row each, a whole price, not taxable, no tax, and no other invoice label (§QF.9 step 5);
  - N-QF3 is read, and the Mini kit and Mini mount carry their prices as sold (QF-O2, §QF.9 steps 4 and 10);
  - the plan readings are taken (N-QF2, N-QF10, §QF.9 step 1). The plan-price operation itself is not a condition (§QF.9 step 2).
- **Inside the switch-on session,** before the switches:
  - one confirming check of the monthly billing (QF-O3);
  - the standard records carry both fees (QF-CK3).

No owner question gates it any more, and neither does the plan-price operation. If the switch-on comes first, the AI's monthly figure and the staff summary's "then" read the same plan and show the same price, old or new, so they do not disagree with each other. Doing the plan operation first is recommended (§QF.9 step 2). §QF.9 has the steps.

**Pre-existing defects found** (§QF.10.4):
- The live 5.18.107 block's totals leave out the Regulatory Fee.
- Its default tax line says the UCC fee is in the kit price. So does the kit-tax note's default. Since QF-O1, that is known to be false.
- If the two fees are already uCRM products, the live assistant already lists Support Charges under HARDWARE as "one-time".

No safe interim step exists without a release (§QF.9 step 5).

### QF.2 What the code does today

#### QF.2.1 Two builders, and the race between them

- **The AI block** is built by `ConnectionQuote::build()` and `render()` (`R/lib/ConnectionQuote.php:120-196`). The model writes `<<QUOTATION>>`, and the worker places the block after the model's checked text (W:2441-2474, W:957-962).
- **The staff summary** is built inline in the `quote.add` webhook (`R/webhook.php:2864-3074`). Every quotation created in uCRM fires it.
- **The staff summary is one of two staff layouts.**
  - Send Quotation, the lead quotes and KYC each claim the quotation right after creating it. Whoever claims first sends (`R/webhook.php:3134-3168`, `QuoteWaLedger::claim`).
  - When the plugin's screens win, the customer gets `QuotationService::buildProformaMessage` instead (`R/lib/QuotationService.php:474`). That layout has no One-time/First-month split, no payment lines and no "Reply YES".
  - **Which layout a given customer gets: UNVERIFIED.**
  - The 10 Dec staff quotation carried the webhook layout. The plugin's forms would have refused its 285,185 / 329,000 pair (`R/lib/UcrmQuoteLines.php:402-407`). So it was most likely made in uCRM's own screen (UNVERIFIED).
- The text goes as `ops_quote_created`, and the PDF as `ops_quote_pdf` with its own short caption. Both go from the **support** line (`R/webhook.php:3241-3249`).

#### QF.2.2 Field by field

| Field | Staff summary (`R/webhook.php`) | AI block today (`R/lib/ConnectionQuote.php`) |
|---|---|---|
| Header, greeting, thank-you | "Quotation & Order Summary", "Dear <uCRM name>" (`:2899-2900`, `:3023-3025`) | none |
| Order number | the uCRM quote number, else its id (`:2887`, `:3026`) | none: no uCRM quotation exists |
| Location | only when the client has a street or city (`:3005-3011`, `:3028-3030`) | none |
| Package title | "Starlink Package" when a label holds "starlink" or "kit" (`:2977`, `:3020`, `:3032`) | "*Option n: <kit> with <plan>*", once per option (`:182`) |
| Item lines | one 📦 line per uCRM quote item, with its label and line total, and "x<qty>" when the quantity is above 1 (`:3035-3048`) | three lines: kit, installation, mount (`:183-185`) |
| Kit | quote line (10 Dec: 1,744,000) | uCRM product: exactly one row by `nameKey` over the match list (`:150-152`) |
| Plan as a line | yes (10 Dec: 285,185, the product line) | **no**: only in the title and the first-month line (`:182`, `:187`) |
| Installation | quote line (10 Dec: 200,000) | the product the direct-mode `install` record names, by id (`:84-108`, `:137-141`) |
| Regulatory Fee | quote line (10 Dec: 437,036) | **none** |
| Pivot mount | quote line (10 Dec: 377,000) | the accessory row `catalogue.json` names (`:153`) |
| Support Charges | quote line (10 Dec: 50,000) | **none** |
| One-time | every line not spelled like a uCRM service plan (`:2988-2990`, `:3053`). 10 Dec: 2,808,036, **Support Charges included** | kit + installation + mount (`:164`, `:186`) |
| First month | the plan lines' own totals (`:2984`, `:3054`). It reads "First N months" when the plan line's quantity is N (`:381-387`) | the service plan's price (`:187`) |
| "then … per month" | the uCRM **service plan** spelled like the line (`:2986`, `:3055`). It is read from **every** plan, active or not, and the last match wins (`:359-378`). A plan with no usable price adds 0 (`:2986`). 10 Dec: 329,000 | "then the same price per month" (`:187`) |
| Total | the sum of the item totals; the quote's own total only when that sum is 0 (`:2881-2885`, `:3061`) | one-time + plan price (`:166`, `:188`) |
| Tax sentence | `QuoteTaxLine::TEXT` (`:3064`; `R/lib/QuoteTaxLine.php:27`) | `connection_quote_tax_line`, whose default credits the UCC fee to the kit price (`:40`, `:193`) |
| Transport | none | "Transport is charged extra.", unless set to `omit` (`:39`, `:191-192`, `:220-225`) |
| Payment | `PaymentOptions::quoteLines` (`:3066`): Airtel Money first, only when `pay_airtel_merchant` is set; then Cash / Transfer / Card (`R/lib/PaymentOptions.php:48-54`) | none |
| Reply YES | "✅ Reply *YES* to proceed." (`:3067`). Fixed text: **no code acts on the answer** | "Which option suits you better?" (`:41`, `:194`) |
| Contact | two settings (`:3070`) | none |
| 📧 | the e-mail of the **first client contact that has one** (`:3014-3017`), printed under DishNet's contact numbers (`:3070-3071`). The phone is the first contact that has a phone (`:2901-2904`), so on a client with several contacts they can be different people | none |
| Sign-off | Uganda wording (`:3074`) | none |
| Options | one package, the quote's | always both, Standard first (`:37`, `:143-167`) |

#### QF.2.3 What follows from the table

1. **The AI understates both totals.** It leaves out the Regulatory Fee, and it leaves Support Charges out of the monthly amount.
   - With the 10 Dec staff quotation's prices, the AI's Standard one-time would read 2,321,000 where the summary reads 2,808,036.
   - The difference is exactly 437,036 + 50,000.
   - Whether the uCRM products carry those prices: UNVERIFIED.
   - Part Q has been on since 1 Dec (`docs/07-change-control.md:17374-17377`), so this is live today: a pre-existing defect (§QF.10.4).
2. **The block's default tax line contradicts a separate fee line.** It says the UCC fee is inside the kit price (`R/lib/ConnectionQuote.php:40`). It sits under the understated totals (`:189-195`). Since QF-O1 (the Regulatory Fee is the UCC registration fee), that sentence is known to be false. So is `KitTaxNote::DEFAULT_NOTE` (`R/lib/KitTaxNote.php:30-31`).
3. **Support Charges is called "one-time" in two places.**
   - The staff summary puts it in One-time, because no service plan is spelled like it (`R/webhook.php:2988-2990`).
   - If it is a uCRM product, the AI's general price list already shows it under HARDWARE as "one-time", and the Regulatory Fee with it (`R/lib/DishNetTools.php:414-455`; `R/lib/DishNetAiBrain.php:1760-1766`).
     - When the block is not offered, the model is told to add "any other one-time charge in your data" into TOTAL TO GET CONNECTED (`:1042-1048`).
     - The guard permits those sums (W:1147-1175).
   - No 5.18.107 setting removes a product from the assistant's list.
     - `getProducts()` filters out only plan mirrors and catalogue accessories (`R/lib/DishNetTools.php:410-455`).
     - `public_price_exclude` reaches only the website (`R/lib/PublicPriceFeed.php:24`).
   - The 10 Dec staff quotation's PDF types all six lines PRODUCT, so both fees are **probably** catalogue products already. Whether they are: **UNVERIFIED** (N-QF1). If they are, this is a live, pre-existing defect (§QF.10.4).
4. **"then 329,000" comes from a service plan.** There are two possible causes (`R/webhook.php:370-376`; `docs/07-change-control.md:17388-17395`):
   - plan 3 was not repriced as decided on 1 Dec; or
   - an inactive twin with the same spelling won the last-match loop.

   **Which of the two: UNVERIFIED.** The 30 Nov `--check` refused no plan as `price_differs`, so the 1 Dec record says the plans "most likely already carry the same prices" as products 6 and 7 (`docs/07-change-control.md:17391-17395`). That does not settle it: a twin is refused as `plan_twin` before `price_differs` is checked (`R/lib/UcrmQuoteLines.php:473-475` against `:404-407`). §QF.9 step 1 reads it (N-QF2).
5. **"Reply YES" has no handler.** The only related rule escalates a "yes" from a uCRM client with no service (`R/lib/DishNetAiBrain.php:229-231`). A prospect who answers the AI has no uCRM record.
6. **No WhatsApp code handles "I have paid" or a transaction ID** (R1, checked in R/):
   - `PaymentOptions` says nothing connects an Airtel payment to uCRM: the customer sends the transaction ID and a person records it (`R/lib/PaymentOptions.php:14-16`, `:71-78`).
   - `tests/test_airtel_money.php` covers four things (sections A–E): printing the lines in the summary and the e-mails, the prompt, the guard, and the preset answer. Nothing in it receives a payment claim.
   - Only the prompt has rules for it:
     - absolute rule 1 forbids inventing a payment status (`R/lib/DishNetAiBrain.php:335-338`);
     - only the accounts role says "payments the customer says they already made: hand over" (`:1113`).
   - The only payment-claim detector is the e-mail one, `EmailIntentClassifier::HARD_SIGNALS['payment_claim']` (`R/lib/EmailIntentClassifier.php:47-51`). Its phrases match questions about paying too, so it is not reused (§QF.6.11).
   - The reseller wallet's `payment_proof` upload (`R/lib/RechargeService.php:18`) is a different flow and is not used.
   - Once a uCRM quotation exists, Part K's tracker watches for a **recorded** payment (`R/lib/QuoteTracker.php:394-424`): a payment message we sent, the cashbook, a collection, or KYC cash. It never reads a customer's claim. For a prospect with no uCRM client it finds nothing (`:405-406`).
7. **Editing the settings text cannot add these lines.** Since v10, the QUOTATIONS paragraph defers to the code-built block (`scripts/assistant-text-v10.sh:8-14`).

### QF.3 The AI block after the change

#### QF.3.1 Inputs

- **The rows.** The same kept raw rows as Part Q (`W:187`, `W:872`), now with a fourth list, `fees`, split out of `hardware` (§QF.4.5).
- **The pairing.** The catalogue pairing, now with each kit's `fees` (§QF.4.1).
- **The installation.** By id (O16), unchanged (`R/lib/ConnectionQuote.php:84-108`).
- **The config.** `pay_airtel_merchant` (through `PaymentOptions`), `connection_quote_transport`, and the two new switches.
- **The surface.** `build()` gains a trailing optional parameter, `string $surface = 'whatsapp'`. The website passes `'web'` (§QF.3.7). Every caller is named:
  - the worker at offer time and at reply time (W:2416, W:2457): the default;
  - the website at offer time and at reply time (`R/web_chat.php:386`, `:428`): `'web'`;
  - the root check (`scripts/lib/ai_check.php:418`): the default, and `'web'` in a second line of its report.

`build()` gains nothing else. It still only reads: it writes, sends and logs nothing (`R/lib/ConnectionQuote.php:32`).

#### QF.3.2 One option

- **The order of the lines** is the staff summary's order on the 10 Dec staff quotation: kit, plan, installation, the one-time fees, mount, the monthly fees.
- **The fees** come in the order of their `fees` list (§QF.4.1).
- **The emoji and labels** are the staff summary's (`R/webhook.php:3044-3061`).

```
*Option <n>: <kit name> with <plan name>*
📦 <kit name> — UGX <kit>
📦 <plan name> — UGX <plan> per month
📦 <installation name> — UGX <installation>
📦 <one-time fee name> — UGX <fee>            (one line per one-time fee)
📦 <mount name> — UGX <mount>
📦 <monthly fee name> — UGX <fee> per month   (one line per monthly fee)
💰 One-time: UGX <one-time>
💰 First month: UGX <monthly> (then UGX <monthly> per month)
🏷️ *Total: UGX <total>*
```

**The arithmetic** is done by code, never by the model:
- **One-time** = kit + installation + every one-time fee + mount.
- **Monthly** = plan + every monthly fee.
- **First month** = Monthly.
  - Under D3, the first month costs the plan's price. The AI block has no first-month discount.
  - The staff summary can still show one, because it reads the quote line (`R/webhook.php:2984`). See §QF.10.4.
- **"then … per month"** = Monthly. It is printed even when it equals the first month, so the customer reads the same form in both messages.
- **Total** = One-time + First month.

**"per month" is new.** The staff summary does not print it on the plan and monthly-fee lines. It sits beside a PDF that prints each item's unit. The AI block has no PDF beside it, so the line says it.

#### QF.3.3 After both options, once

```
Transport is charged extra.                                      (connection_quote_transport, as today)
✅ All prices include all taxes — URA taxes and UCC charges are already in them.   (QuoteTaxLine::TEXT)

How to pay, once your quotation is confirmed:                    (ConnectionQuote::PAY_LEAD)
💳 Cash / Transfer / Card                                         (PaymentOptions::quoteLines, verbatim)
✅ Reply *YES 1* for Option 1 or *YES 2* for Option 2 to proceed.
```

- **The tax line** is `QuoteTaxLine::TEXT`, read from the class, so the staff summary and the AI block share one wording. It is not reworded (R2).
  - **QF-O1 (owner, 10 Dec): the Regulatory Fee is the UCC registration fee.** So "UCC charges are already in them" is true here. The fee line is one of the prices, printed above the sentence, and the totals include it.
  - The sentence is never placed under a bare kit price. Outside the block, the kit-tax note says the fee comes on top of the kit price (§QF.8.2).
  - `connection_quote_tax_line` is not read in this layout (§QF.8).
  - The text contains "UCC" and "tax". So `KitTaxNote::apply`'s own-words check adds no second note (`R/lib/KitTaxNote.php:82-84`; it runs after the block, W:982-989).
  - "UCC" is also on the escalation word list (`R/lib/EmailReplyPolicy.php:111-117`). So the follow-up's scan must not read this block: §QF.7.3.
- **The payment lead-in** is a code constant, `ConnectionQuote::PAY_LEAD`, never a setting (R1).
  - It says that payment follows the official quotation.
  - That quotation carries the number the payment fact asks customers to use as the reference (`R/tools/ai_facts.php:197`). The staff summary prints "Order:" above its payment lines (`R/webhook.php:3026`, `:3066`).
  - It holds no figure and no escalation word.
- **The payment lines** are `PaymentOptions::quoteLines($config)`, byte for byte (`R/lib/PaymentOptions.php:32-54`). Only what is configured is printed:
  - `pay_airtel_merchant` unset, or not a merchant id: one line;
  - set: the Airtel line first, then "Or Cash / Transfer / Card".

  The USSD code ends its line, so it shares no asterisk with the bold "YES" line (`:44-47`). The staff summary prints the same sequence today.
- **The transport line** stays (decision O7, 25 Nov, docs/76 §O; QF-O7, recommended default, not changed by the owner, 10 Dec). It is the only line the staff summary does not carry. §QF.10.4 covers two contradictions: the website says delivery is included, and so does the uCRM PDF's clause 2.
- **The closing** is a code constant, `ConnectionQuote::YES_CLOSING`, never a setting.
  - §QF.6's handler depends on its exact form. A reworded closing could ask a question the handler does not answer.
  - `connection_quote_closing` is not read in this layout.
- **Why "YES 1 / YES 2".** O11 keeps two options, so a bare "YES" cannot say which one. The closing asks for the number. A bare YES is still honoured, with the option "not stated" (§QF.6.4).
- **What is not carried, and why.** The owner's list does not name these fields either.
  - The header, greeting and order number: no uCRM quotation exists yet, and the model's own sentence comes first.
  - The location: the AI holds none.
  - The contact line: the customer is already writing to us.
  - The 📧 line: it is a client contact's own address, not ours (`R/webhook.php:3014-3017`).
  - The sign-off.

#### QF.3.4 Worked example

**Standard, at the 10 Dec staff quotation's prices.** Whether the uCRM products carry these prices: UNVERIFIED (N-QF3). The plan is at D3's 285,185.

```
*Option 1: Starlink Standard Kit with Residential (up to 350 Mbps)*
📦 Starlink Standard Kit — UGX 1,744,000
📦 Residential (up to 350 Mbps) — UGX 285,185 per month
📦 Professional Installation — UGX 200,000
📦 Regulatory Fee — UGX 437,036
📦 Pivot Mount | Standard 4 and 4 X, Enterprise — UGX 377,000
📦 Support Charges — UGX 50,000 per month
💰 One-time: UGX 2,758,036
💰 First month: UGX 335,185 (then UGX 335,185 per month)
🏷️ *Total: UGX 3,093,221*
```

- **One-time:** 1,744,000 + 200,000 + 437,036 + 377,000 = **2,758,036**.
- **Monthly:** 285,185 + 50,000 = **335,185**.
- **Total:** 2,758,036 + 335,185 = **3,093,221**. That is the same Total as the 10 Dec staff summary.
- **Only the split differs.** The summary read One-time 2,808,036 and First month 285,185, with Support Charges on the wrong side (D2).

**Mini, where its prices are not known:**
- *K* is the Mini kit's uCRM price: 2,549,000 on 26 Nov (`docs/76:2126`); today UNVERIFIED, read by N-QF3.
- *M* is the Mini pivot mount's price: 377,000 on 26 Nov; today UNVERIFIED, read by N-QF3.
- The installation is the same record for both options (`R/lib/ConnectionQuote.php:137-141`).
- **The fees are the same products on both kits.** D1 decides it for the Regulatory Fee. QF-O2 (owner, 10 Dec) decides it for Support Charges: UGX 50,000 every month, on Mini as on Standard.

```
*Option 2: Starlink Mini Kit with Starlink Residential Lite ( up to 100 Mbps)*
📦 Starlink Mini Kit — UGX K
📦 Starlink Residential Lite ( up to 100 Mbps) — UGX 203,704 per month
📦 Professional Installation — UGX 200,000
📦 Regulatory Fee — UGX 437,036
📦 Pivot Mount | Mini — UGX M
📦 Support Charges — UGX 50,000 per month
💰 One-time: UGX K + M + 637,036
💰 First month: UGX 253,704 (then UGX 253,704 per month)
🏷️ *Total: UGX K + M + 890,740*
```

- **One-time:** K + 200,000 + 437,036 + M = K + M + 637,036.
- **Monthly:** 203,704 + 50,000 = 253,704.
- **Total:** K + M + 637,036 + 253,704 = K + M + 890,740.
- **Illustration only:** at the 26 Nov kit and mount prices, that is One-time 3,563,036 and Total 3,816,740.

#### QF.3.5 The guard's list

- **Each option carries its layout.** `build()` marks every option `'layout' => 'full'` or `'q107'`. So `ConnectionQuote::figures($options)` (`R/lib/ConnectionQuote.php:204-214`) knows which figures to return without a config.
- **In the full layout** it returns three figures per option: One-time, Monthly (= First month) and Total.
- **In the 5.18.107 layout** it returns what it returns today.
- The item prices are already catalogue values (§QF.7.1).

#### QF.3.6 A fee product that is missing, ambiguous, zero, not whole, or not set up as the staff forms require

**The choice: the whole quotation is refused, both options, exactly as for any other item today.**

| Case | Behaviour |
|---|---|
| No uCRM product matches a fee's exact name (split status `missing`) | refusal: "the fee <name> is not in the catalogue" |
| Two or more products match (split status `duplicate`, with the count) | refusal: "the fee <name> matches n rows", the wording of `exactlyOne` (`R/lib/ConnectionQuote.php:275-279`) |
| The price is missing, zero, negative or not whole (split status `unpriced`) | refusal: "no usable price for <name>" (`priceRows`, `:244-264`, `:255`) |
| The one matching product is taxable, has a tax, or has an invoice label not keyed like its name (split status `unfit`, with `why`: `taxable`, `tax_id` or `label`) | refusal: "the fee <name> is not set up as the staff forms require (<why>)". It is the staff forms' every-line rule, `badProduct` (`R/lib/UcrmQuoteLines.php:1297-1315`; docs/71:147-154) |
| A kit names a fee slug the catalogue does not define, or a fee has no `period` | refusal: "the <option> entry names an unknown fee" |
| The fee row is also a kit, the installation or a mount (the split's `id` equals theirs) | refusal, as `:156` refuses a kit that is the installation |
| `connection_quote_full_enabled` on with `quote_fees_enabled` off | refusal: "fee products are not enabled" |
| `quote_fees_enabled` on with the full layout off (5.18.107 layout) | refusal: "fee products are enabled; the full layout is off" (§QF.3.8) |

`build()` never sees the raw fee rows. It reads the split's one entry per fee, whose `status`, `count`, `id` and `why` carry what these refusals need (§QF.4.5).

Every case above is a **fee refusal**. Its reason carries a fixed code and names no price.

**Why the `unfit` case.** The plugin's own staff forms refuse a product that fails the every-line rule. Their reasons are recorded in the code and in docs/71:
- "uCRM could add tax to the line, and the cash would not equal the quotation's total" (`R/lib/UcrmQuoteLines.php:42`, `:1306-1307`);
- "uCRM may print the invoice label, and the WhatsApp summary splits the plan line by its key" (`:1310-1312`; docs/71:152-154).

Two failures follow if a fee passes that the forms refuse:
- **A taxable fee.** The AI block and the staff summary would say "All prices include all taxes", while uCRM's PDF and invoice add VAT on top. The template prints tax rows and a Total Due that includes them (`R/ucrm_pdf_templates/quotation_uganda/template.html.twig:154-161`, `:273`). The staff summary's total is the untaxed sum of the items (`R/webhook.php:2881-2885`).
- **A mismatched invoice label.** The staff summary would no longer recognise the line as monthly (§QF.5.1).

So a fee is gated at least as strictly as the forms gate it.

**How a fee refusal ends (R5).** It ends exactly as a refused item does at reply time today: the colleague line, a hand-over and the staff alert. It never falls back to the model's own price list.
- **Today, an offer-time refusal only logs a line** and leaves the flag unset (W:2403-2427). Nobody is told. The prompt then switches to its non-offer rules (`R/lib/DishNetAiBrain.php:1042-1048`, `:1253-1258`, `:1825-1826`):
  - Mini first;
  - the mount kept out of the total;
  - the model's own list.
- **The change, in `connectionQuoteOffer()` (W:2416-2420).** When `build()` returns a fee refusal and either fee switch is on, the flag is **still set**, with `quoteFigures` empty. The worker remembers the reason for the turn.
  - The prompt therefore carries the `<<QUOTATION>>` wording (the full layout's while that switch is on, §QF.7.2), and none of the non-offer rules.
  - When the model writes the marker, `connectionQuoteMarker()` builds again over the same kept rows and gets the same refusal. It then takes today's reply-time branch (W:2465-2473):
    - `ConnectionQuote::COLLEAGUE_LINE` as the block;
    - `escalate`, with "the connection quotation could not be built; send it by hand".
  - The post-send hand-over (W:467-475) then marks `needs_human`, emits `wa.escalation` and sends the staff alert.
  - Every other refusal (a kit, plan, installation or mount fault) keeps today's offer-time behaviour, unchanged.
- **The staff are told even when no customer asks.** A fee refusal also sends one alert through `AlertService::notify` (`R/lib/AlertService.php:64`):
  - key `connection_quote:fee_refused:<code>`, cooldown 1,440 minutes;
  - text: "the connection quotation cannot be built (<code>); customers asking the price are handed to a person — check the fee products in uCRM.";
  - no price, no phone, no customer text.
- **The website** does the same.
  - At offer time the flag `$_quoteOffer` is kept on a fee refusal (`R/web_chat.php:385-391`). This is a **new line placed after** `$_quoteOffer = !empty($_qb['ok']);`, which CQM31 anchors (`R/tests/quote_followup/mutants_Q.php:145-146`). The anchored line stays byte for byte and occurs exactly once.
  - At reply time it gives `WEB_LINE` and escalates (`:428-436`).
- **When else does a reply-time refusal happen?** The reply-time build reads the same kept rows (W:2457). So it refuses only when something outside those rows changes between the offer and the reply: the installation record in the store, or an exception.
- **No half-built quotation is ever sent.**

**Why not print "Regulatory Fee — to be confirmed" and go on:**
- **The block exists to give the total.** A code-built Total with a line missing "reads as complete and is not". That is exactly the failure the named-never-dropped rule exists for (`R/lib/DishNetAiBrain.php:1058-1063`).
- **A block with a TBC line and no Total** would be a weaker copy of the staff summary: the opposite of the request.
- **A zero is not "no fee".** D1 and QF-O2 say every kit carries both fees. A kit without a fee is a catalogue edit, reviewed with a release. It is never a price typed as 0 in uCRM.
- **Refusing still honours the named-never-dropped rule.**
  - The colleague line promises the full quotation.
  - Outside a quotation turn, the FEES list names a fee it has no single price for as "to be confirmed" (§QF.4.5).
  - `ai_fact_prices` names both fees (§QF.8.2).

#### QF.3.7 The website chat

The website builds the same block (`R/web_chat.php:384-386`, `:428`), with `build(..., 'web')` (§QF.3.1). There are two differences:
- **No payment lead-in, no payment lines and no YES closing.**
  - The visitor is anonymous, the widget cannot receive a colleague's message, and nothing on the website handles a YES.
  - The closing is a new constant, `ConnectionQuote::WEB_CLOSING`: "To go ahead, message us on WhatsApp and a colleague will prepare your quotation."
  - The website's QUOTATION prompt paragraph says the same, with no YES, payment or "how to pay" sentence (§QF.7.2).
- **Everything else is the same:** the six lines, One-time, First month, Total, transport and tax. The website must not understate the cost either.

A fee refusal gives `WEB_LINE` and an escalation (§QF.3.6).

#### QF.3.8 The switches off

- With `connection_quote_full_enabled` off and `quote_fees_enabled` off, `render()` and `figures()` are 5.18.107's byte for byte. Part Q's weakened copies in `tests/quote_followup/mutants_Q.php` anchor on those lines. Each anchor must still occur exactly once.
- **With `quote_fees_enabled` on and the full layout off, the 5.18.107 layout refuses** ("fee products are enabled; the full layout is off"). The refusal ends as §QF.3.6 says.
  - **Why:** that layout's totals leave out the Regulatory Fee, while the prompt would hold a FEES list saying the fee belongs in the total (§QF.4.5). The two must never be live together.
  - The refusal is a new early check in `build()`. No anchored line moves.

### QF.4 Where the fee prices come from

#### QF.4.1 `catalogue.json`: a `fee` kind, and a kit field `fees`

Two new items:

```json
{ "slug": "regulatory-fee",  "kind": "fee", "name": "Regulatory Fee",  "match": ["Regulatory Fee"],  "period": "once" },
{ "slug": "support-charges", "kind": "fee", "name": "Support Charges", "match": ["Support Charges"], "period": "month" }
```

- **On each kit** (`R/assets/shop/catalogue.json:249-251`, `:267-269`): `"fees": ["regulatory-fee", "support-charges"]`, beside `option`, `mount` and `plan`.
- **D1:** both kits name the same `regulatory-fee` slug. That gives one product, one price and one place to change it.
- **D2:** Support Charges carries `"period": "month"`, in a file that is reviewed with the code.
- **QF-O2 (owner, 10 Dec):** a Mini connection carries the same Support Charges, UGX 50,000 every month. So both kits name the same `support-charges` slug: one product, one price.
  - No second fee item is designed.
  - **A known limit, not a branch.** Suppose the owner later changes the support charge for one kit only. That is a catalogue edit reviewed with a release, as for any kit without a fee (§QF.3.6). The same release changes:
    - the FEES heading "charged with every kit";
    - the Support Charges line;
    - the money rule;
    - the recommended `ai_fact_prices`, which all say "every kit" (§QF.4.5, §QF.8.2);
    - the guard's (plan + Mf) sums (§QF.7.1).

    It is never a price typed differently in uCRM (§QF.10.4).
- **No price lives here,** as the file's own note requires (`:2`).
- **No image.** A fee is not shown in the shop, so it has no photo (§QF.4.6).
- **Exact names only.** `match` holds exactly the uCRM product's name, with no variants. A fee is matched one way only, so a second spelling in uCRM is a refusal, never a silent choice.
- **The names.** "Regulatory Fee" and "Support Charges" are the 10 Dec staff quotation's line labels.
  - If N-QF1 reads products with those exact names, the build pins them.
  - If N-QF1 reads neither, the build pins these labels (D1, D2). The owner then creates the products with exactly those names in the switch-on step (§QF.9).
  - If N-QF1 reads a near spelling or a duplicate, the build waits for the owner's correction in uCRM.

**Why the catalogue, and not the staff's standard quotation records** (`R/lib/UcrmCatalogue.php:16-20`):
- **What a standard record holds:** `title`, `plan {sp, p}`, `hw [{p, q}]` and `install` (`:16-20`).
- **For it:** product ids, and one package definition for staff and AI.
- **Against it:**
  - it has no option marker, only a free-text title, so deciding which record is Standard would be a guess;
  - it has no notion of a monthly item: every `hw` line is shaped as one-time, so D2 would still need a marker somewhere else;
  - its contents are UNVERIFIED (2 records were in force on 26 Nov, `docs/76:2127`). Whether they carry the fee lines is read by N-QF5;
  - an edit on the uCRM catalogue screen would change what the AI quotes, with no review.
- **The staff summary needs a fee list too.** Its D2 fix (§QF.5) does, and the catalogue serves both.
- **The standard records are kept as a check, not a source.** The read-only check reports, for each standard record, three things (§QF.10.1, QF-CK3):
  - whether it carries the catalogue pairing's products;
  - whether it carries both fee products;
  - whether Support Charges sits at the quantity of the record's plan line.

  **It is a switch-on condition, and it is run again after any edit to a standard record** (§QF.9 sub-step 2c).
  - A standard record is a one-click fill that stays editable (`R/tabs/sales/send_quote.php:149-156`, `:580-590`).
  - So QF-CK3 checks the templates, never the quotation actually sent (§QF.10.4).
  - Send Quotation pre-fills from a record. It does not build the quotation from it.

#### QF.4.2 `ShopCatalogue::load()`

- **Today a `fee` item would read as an accessory.**
  - The loader reads the kind as `'kind' => … === 'kit' ? 'kit' : 'accessory'` (`R/lib/ShopCatalogue.php:42`).
  - `accessoryNameKeys()` would then put both fees among the accessories (`:76-84`), and the AI would read them as optional extras.
  - **So the json and the loader ship together.** A test loads the shipped json with the shipped loader.
- **`load()` keeps `kind: fee` with its `period`.** The period must be `once` or `month`. Anything else drops the item, so a kit that names it is refused.
- **A kit's `fees`** is kept as a list of slugs, only on a kit marked with an option, as `mount` and `plan` are (`:51-58`).
- **Two new helpers, both read-only:** `feeItems()` (slug → name, match, period) and `feeNameKeys()` (nameKey → period).

#### QF.4.3 Matching

Fees are matched as the mount is today:
- by `nameKey`: trimmed, lowercased, inner spaces collapsed, otherwise exact (`R/lib/ShopCatalogue.php:65-68`);
- over the `fees` rows;
- with exactly one row (`R/lib/ConnectionQuote.php:150-155`).

Never `ShopCatalogue::resolve()`'s first-wins lookup.

#### QF.4.4 One-time or monthly is the catalogue's word, never the uCRM unit

- **The uCRM unit is free text.** It is typed in uCRM: product 6's unit was once typed "Monhtly" (`docs/07-change-control.md:17391-17392`). The plugin copies units into quote lines without reading them (`R/lib/UcrmQuoteLines.php:1317-1325`).
- **The catalogue decides.** A fee whose uCRM unit disagrees with its `period` is still priced by the catalogue. The read-only check reports the disagreement (QF-CK2).

#### QF.4.5 The fees leave the AI's HARDWARE list

Today every product that is neither a plan mirror nor a catalogue accessory becomes HARDWARE (`R/lib/DishNetTools.php:414-455`). The prompt prints each HARDWARE row as "one-time" (`R/lib/DishNetAiBrain.php:1760-1766`). Under D2 that is wrong for Support Charges.

**One helper: `FeeProducts::split($data, $config, $dataDir)`**, new in `R/lib/FeeProducts.php`.
- **For each catalogue fee,** it moves the hardware rows whose `nameKey` is that fee's name out of `hardware`. It then adds one entry to `$data['fees']`. The entry holds:
  - the name and the period;
  - a `status`;
  - the `count` of matched rows;
  - the matched `id` when exactly one row matched;
  - `why` for `unfit`;
  - a price only when the status is `ok`.
- **The statuses:**
  - **`ok`:** exactly one row, with a whole positive price, that passes the staff forms' every-line rule (below). The entry carries that price and that id.
  - **`missing`:** no row.
  - **`duplicate`:** two or more rows. No id and no price are carried.
  - **`unpriced`:** exactly one row, with no usable price. Its id is carried, no price.
  - **`unfit`:** exactly one row, with a whole positive price, that fails the every-line rule. Its id and `why` are carried, no price.
- **The every-line rule** (`badProduct`, `R/lib/UcrmQuoteLines.php:1297-1315`; docs/71:147-154). It is read from the row's `_raw`, which `DishNetTools::mapHardwareItem` keeps (`R/lib/DishNetTools.php:362-370`). All three must hold:
  - `_raw.taxable` is false or empty (`why` `taxable` otherwise);
  - `_raw.taxId` is null or absent (`tax_id`);
  - `_raw.invoiceLabel` is empty, or its `ShopCatalogue::nameKey` equals the name's (`label`).

  It uses `nameKey`, not the forms' looser `PublicPriceFeed::planKey`. The staff summary recognises a fee by the `nameKey` of the line label (§QF.5.1). So a label that is `planKey`-equal but not `nameKey`-equal would pass the forms and still not be recognised. The entry never carries `_raw`.
- **Every status but `ok` is unconfirmed.** The prices of non-`ok` rows are dropped, not carried. So none reaches the prompt or the guard's product walk (W:1143-1145). The status is a word, the count a small integer, and `why` a word. The id is a product id, as every hardware row's id already is in that walk.
- **`build()` reads these entries, never raw rows.** `quoteRows` is `salesCatalogue()` of the same split data (W:872). It refuses by status, and uses `id` for the same-id refusal (§QF.3.6). No raw fee row is kept under any key, so none reaches the legacy context either.
- **Its gate:** Uganda and `quote_fees_enabled`. Uganda is read with `StaffJobsGate::applies` and the data directory, as `ConnectionQuote::on` reads it (`:53-61`). With the gate closed it returns `$data` unchanged.

**The split is not done inside `getProducts()`.** That result is cached for 60 seconds in a file keyed on the uCRM URL alone (`R/lib/DishNetTools.php:378-395`), and South Sudan calls it too. So the split runs after the cache, in four callers:
1. **The worker,** in `loadCatalogue()` (`W:868-872`). It runs once on `$products['data']`, before the worker fills both `$ctx['products']` and `quoteRows`.
   - So all of these read the same rows: the sales prompt, the support and accounts prompts with sales-on-all, the block and the guard.
   - On South Sudan the gate is false, and both are as today.
2. **The website chat,** before `BrainContext::catalogue()` (`R/web_chat.php:379`).
3. **The root check,** `scripts/lib/ai_check.php`, the same way. It reads the catalogue as the worker does (`:416-421`).
4. **The consistency eval,** `R/tools/ai_eval.php`, before it passes the data as `$ctx['products']` (`:44-46`, `:75`). Without it the eval would test a prompt customers never get, which defeats its purpose.

**`BrainContext::build`** carries `fees` (name, price, period) beside `hardware` wherever it is present (`R/lib/BrainContext.php:213-230`). The split's `status`, `count`, `id` and `why` are not listed, so they never travel there.
- `BrainContext::CONTRACT['products']` gains `fees.name`, `fees.price` and `fees.period` (`:68-72`). The class's rule is that a key travels only once it is listed there and reviewed (`:21-29`).
- **The external brain** (`ShopBotPayload::CONTRACT`, `R/lib/ShopBotPayload.php:68-70`) is not changed. It carries no accessories today either, so it carries no fees. With `shopbot_ai_url` set, the external brain sees no FEES list (§QF.10.4).

**The prompt** prints a new list after HARDWARE (`R/lib/DishNetAiBrain.php:1761`), only where `fees` is present (R8):

```
FEES (live from our system — quote these exactly; charged with every kit):
- Regulatory Fee — price <p> one-time, with each kit
- Support Charges — price <p> every month, with the plan, when the customer buys a kit; with their own kit: to be confirmed by a colleague
```

- **An unconfirmed fee** prints as "- <name> — price to be confirmed by a colleague, <one-time with each kit | every month, with the plan, when the customer buys a kit>". It is named, never dropped, and carries no figure.
- **The heading says "with every kit"** (R8). It is true of both fees on both kits: D1 for the Regulatory Fee, QF-O2 (10 Dec) for Support Charges. The website offers "I already have a kit", with "a managed DishNet plan" among the choices (`dishnet-web-uganda/site/assets/js/prices.js:286-291`).
- **A customer with their own kit and a DishNet plan.** D2 ties Support Charges to the plan, not to the kit, so whether such a customer pays it is **not decided** (QF-O11, still open). Until the owner answers, the Support Charges line says so, and the model is given no basis for either monthly figure. The guard would permit both (§QF.7.1), so the wording, not the guard, is what prevents a guess.

**The money rule.** The "MONEY IS TWO SEPARATE THINGS" sentences (`:1033-1035`, `:1568`) gain one sentence, only while `fees` is present: "A FEES item marked every month is a recurring charge like a plan; a FEES item marked one-time belongs in the total to get connected when the customer buys a kit; for a customer with their own kit, a colleague confirms the monthly charges."

**Off Uganda, or with the switch off,** no `fees` key exists, and every prompt is byte for byte today's.

#### QF.4.6 Every other reader of the catalogue

Each reader learns the new kind, and a test pins each one:
- **The shop.** `ShopCatalogue::resolve()` skips `kind: fee` (`R/lib/ShopCatalogue.php:133-139`): a fee item is neither shown nor counted as missing.
  - The shop resolves catalogue items against the priced feed rows (`R/shop.php:58-65`), and `ShopPage` renders only what `resolve()` returns (`R/lib/ShopPage.php:23`, `:43`). So the shop and the page need no change of their own.
  - Without the skip, a matching uCRM product would show as a shop item.
- **The shop sync** (`R/tools/shop_products_sync.php:93`, `:122`) already acts only on `kit` and `accessory`. A test proves a fee is never created or repriced.
- **Network equipment** (`R/lib/NetworkEquipment.php:128`) reads accessories only. Unchanged, and pinned.
- **The staff forms' accessory grouping** (`R/lib/UcrmQuoteLines.php:1206`): fees are not accessories, so they stay with the hardware there, as today.
- **The website feed** (`R/lib/PublicPriceFeed.php:51`): unchanged for fees (§QF.5.6).
- **Two existing tests read the catalogue's shape.** Both are re-pointed at M-QF1, each with its reason written in the test:
  - Q08 (`R/tests/quote_followup/Q_connection.php:196-199`) requires every item without `option` to be one of exactly 20, each with exactly eight keys. It is re-pointed to count accessories by `kind`, and to pin the fee items' own keys (`slug`, `kind`, `name`, `match`, `period`).
  - `R/tests/test_shop_part1.php:43-48` requires every item's photo on disk. Kind `fee` is exempt, and the count of 20 accessories and 2 kits is kept.
- **A third test needs no change, because of where the skip sits.** `R/tests/test_shop_part1.php:71-77` calls `resolve()` on the shipped catalogue and asserts 19 missing items (22 items, 3 resolved). With the skip inside `resolve()`, the two fee items are not counted and the 19 holds. QF16 asserts that it still passes.

### QF.5 The staff summary fix (D2)

#### QF.5.1 How a monthly fee line is recognised

- **By the catalogue only:** a quote line counts as a monthly fee when the `nameKey` of its label is a fee name with `period: month`.
- **Not by the uCRM unit** (§QF.4.4). A typed unit can be wrong or missing, and quote lines from uCRM's own screen carry whatever was typed.
- **The label is the product's name** only while the product's invoice label is empty or keyed like its name. §QF.4.5's every-line rule makes that a condition of using the product's price (§QF.5.2), and §QF.9 step 5 checks it in uCRM.
- **The gate:** `quote_fees_enabled`, inside the existing Uganda branch (`$ugPlans !== false`, `R/webhook.php:2980`).

#### QF.5.2 How it enters the figures (R4)

**The rule.**
- Monthly = the plan lines + the monthly-fee lines. The plan never moves to One-time.
- "Then … per month" = each plan line's service-plan price + each monthly fee's uCRM **product** price.
- If any part of "then" is unknown, no "then" part is printed at all: never a partial figure.

In the Uganda loop (`R/webhook.php:2980-2992`), under the switch:
- **A monthly fee line** goes into its own accumulators: `$feeMonthly` (the line totals) and `$feeQtys` (its quantities). It is **not** added to `$planQtys`, so "First month" / "First N months" still follows the plan lines (`:381-387`).
- **A one-time fee line** stays in One-time, as today.
- **After the loop:**
  - **No plan line was recognised** (`$planQtys` empty): the fee stays in `$hwTotal`, exactly as today. `$monthlyTotal` stays 0, so no split is printed, only the Total (`:3050`). This change never puts the plan in One-time.
  - **A monthly fee's quantity differs from the plan lines' quantity:** no split is printed, only the Total. "First 3 months" over a fee for one month, or "First month" over a fee for three, would not match its label.
  - **Otherwise:** `$monthlyTotal += $feeMonthly`, and the split prints.
  - **A quotation with no one-time item** (a plan and Support Charges only: an own kit, a renewal). Both of today's branches require `$hwTotal > 0` (`R/webhook.php:3050`, `:3056`), so with the fee moved out of `$hwTotal` neither would print, and the customer would read only the Total. So under the switch the First-month line, with its "then", prints whenever `$monthlyTotal > 0` and a plan line was recognised, and One-time prints only when `$hwTotal > 0`. These are new lines before `:3050`; the anchored lines stay byte for byte (§QF.5.7).
- **"Then … per month"** is printed only when **every** part is known:
  - every recognised plan line's key maps to a usable service-plan price: not an active twin (§QF.5.3), and not a null `planPrice()` (`R/lib/PublicPriceFeed.php:100-110`); and
  - every monthly fee resolves to exactly one uCRM product with a whole positive price that passes §QF.4.5's every-line rule.

  Then it is the sum of the plan prices and the fee product prices.
- **When any part is unknown,** a flag, `$thenUnknown`, is set. The line then reads "First month: UGX <monthly>" with no "(then …)". One log line names the key or the fee, never a price.
- **The fee's "then" is the product price, never the quote line's** (R4). The quote line may carry a discount, as the code says of the plan (`:3051-3052`). The first-month figure still uses the quote lines, as today.

**Where the fee prices come from.** A new helper, `whQuoteFees($crm, $config, $dataDir, $event)`. It is called on a new line right after the `$ugPlans = …` line, only when `$ugPlans` is an array and the switch is on.
- It reads uCRM's service plans and products, one GET each.
- It returns two things:
  - the plan map, with the active-plan rule applied (§QF.5.3);
  - each fee's product price, or null. A product that is not `ok` by §QF.4.5's rule (missing, duplicated, unpriced, taxable, with a tax, or with another invoice label) gives null, so `$thenUnknown` is set.
- **Why a second read of the service plans.** `whQuotePlans` keeps no active flag (`R/webhook.php:359-378`), and its call line is a test anchor (§QF.5.7). The cost is one more uCRM GET per quotation, under the switch only.
- **If either read fails,** `$thenUnknown` is set. Fees are still recognised by their label, because that needs no uCRM.

So on the 10 Dec staff quotation, the figures change as follows. This assumes the plan is repriced (D3) and the Support Charges product carries 50,000 (UNVERIFIED).

| | Today | After |
|---|---|---|
| One-time | 2,808,036 | 2,758,036 |
| First month | 285,185 (then 329,000 per month) | 335,185 (then 335,185 per month) |
| Total | 3,093,221 | 3,093,221: unchanged, because it is the sum of the items (`:2881-2885`) |

- **Several months.** A Support Charges line with quantity 3, beside a plan for 3 months, adds 3 × 50,000 to "First 3 months" and 50,000 to "then". How staff enter support on a multi-month quote: UNVERIFIED (N-QF7).
- **The item lines are not changed.** They are the quote's own.
- **The split still needs `$ugPlans` from uCRM.** When uCRM cannot list its plans, there is no split at all, as today (`:2981`, `:365-368`).

#### QF.5.3 The inactive twin (D3)

- **Today:** `whQuotePlans` reads every plan, and the last spelling match wins (`R/webhook.php:359-378`).
- **Under `quote_fees_enabled`:** an active plan wins over an inactive one with the same `planKey`.
- **Two active plans with one key** keep that key in the map **with a null price**.
  - The line still counts as a plan, so it stays out of One-time.
  - `$thenUnknown` is set, so no "then" is printed anywhere in the summary (§QF.5.2).
  - One log line names the key, never a price.
- This only removes a stale figure. The real fix is still the owner's clean-up in uCRM (§QF.9 step 3).

#### QF.5.4 What is not changed

- **`QuotationService::buildProformaMessage`** (`R/lib/QuotationService.php:474`): it has no One-time/monthly split to correct. Its missing YES and payment lines are recorded in §QF.10.4.
- **South Sudan:** the Uganda branch is not entered (`R/webhook.php:2968`).
- **The 📧 line** keeps the first contact's e-mail (§QF.2.2). This is recorded in §QF.10.4.

#### QF.5.5 The e-mail and the PDF

The e-mail copy (`R/webhook.php:2908`) and the uCRM PDF are not changed. The PDF prints each unit as uCRM holds it. Its clause 2 is the owner's to edit in uCRM (§QF.9 step 6).

#### QF.5.6 The website price feed

**The fees need no change there.**
- The kit grid and the order flow keep only feed `hardware` rows named like a kit or a package (`dishnet-web-uganda/site/assets/js/prices.js:186-196`, `:259`).
- The price slots fill only elements that name an item (`:144-156`), and none names a fee.
- So neither fee ever shows as a kit card.
- `public_price_exclude` has no writer:
  - `tools/set_config.php` refuses any key it does not manage (`R/tools/set_config.php:387-394`), and no screen sets it;
  - it is read only at `R/lib/PublicPriceFeed.php:24`.

  So the draft's owner step for it is dropped.

**The inactive plans do need a change.**
- `R/prices.php:61-65` reads every service plan, and `PublicPriceFeed::build` publishes every plan with a name and a price (`R/lib/PublicPriceFeed.php:27-39`).
- The website sells plans (`prices.js:51`) and lists every feed plan (`:200-262`). The assistant skips inactive plans (`R/lib/DishNetTools.php:402`).
- So an inactive twin at 329,000 is on the website today, beside 285,185 from the AI and the staff summary.
- **The change:** under `quote_fees_enabled` on Uganda, `build()` skips a plan whose `isActive` is present and false, or whose `archived` is true. This matches `DishNetTools.php:402`.
  - `build()` gains a trailing optional `?string $dataDir = null` for the Uganda gate (`R/lib/StaffJobsGate.php:18`). Both callers pass it: `R/prices.php:65` and `R/shop.php:48`.
  - Both callers share `public_prices_cache.json` for 10 minutes (`R/prices.php:46-49`, `R/shop.php:36-40`). So a change can take up to 10 minutes to show.
- **It is not the only remedy.** Whether uCRM 4.5.33 returns those fields for an inactive plan is UNVERIFIED (`docs/72:1146`; `docs/70:344` warns against relying on archiving). The owner's step 3 (§QF.9) comes first.

#### QF.5.7 Tests this touches

`R/tests/test_quote_summary.php` builds weakened copies of `webhook.php` on exact anchors. It refuses a copy whose anchor is not unique (`:337-345`). The anchors include:
- `if ($ugPlans !== false) {` (`:356`);
- `$perMonth     += (float)($ugPlans[$pk] ?? 0);` (`:362`);
- the `$ugPlans  = whQuoteIsUganda(…) ? whQuotePlans($crm, $changeType) : false;` line (`:377`, `:384`).

**Every anchored line stays byte for byte** and occurs exactly once. The fee branch, the `$thenUnknown` flag and the `whQuoteFees` call are new lines beside them. A new case (QF27) asserts each anchor still occurs exactly once.

### QF.6 YES (D4)

#### QF.6.1 What is recorded, where, and for how long

**Where.** On the reply row the worker already stores (W:383-396).

**How it is stored.**
- Today the worker passes `'metadata' => json_encode(['channel' => $channel])` (W:394), which is already a string. `storeMessage` then encodes it again (`R/lib/ConversationService.php:797`). The column therefore holds a JSON **string literal**, not an object.
- Under `connection_quote_full_enabled` on Uganda, the worker passes the metadata **as an array**, so it is encoded once. Doc 77 does the same (H-11, `wip/…/77-…-draft.md:236-238`).
- No production reader depends on the old form. Every metadata reader goes through `VoiceAck::metaHas`, which matches both (`R/lib/VoiceAck.php:425-433`).

When this turn placed a block in the new layout, the metadata gains:

```json
"cq": { "v": 1, "yes": true, "opts": [ {"n": 1, "option": "standard", "kit": "<name>", "plan": "<name>"},
                                       {"n": 2, "option": "mini",     "kit": "<name>", "plan": "<name>"} ] }
```

- It holds product names only: no amount, no phone, and none of the customer's text.
- **No migration.** The row exists anyway, and its id and `sent_at` are the quotation's identity and time.
- **It comes from the final reply.**
  - `guardReply()` sets `$ai['cq']` only on its safe path, where the full-layout block is placed (W:957-962).
  - When the guard blocks the model's text, the turn gets `SAFE_FALLBACK` (W:1027-1035) and no `cq`.
  - A marker that only succeeded is not enough. Doc 77 §C.1 sets its flag the same way.

**Part N's question is recorded too.** Doc 77 Part N may append its name-and-email question after the guard (§G.3.1, `wip/…/77-…-draft.md:556-558`). On any reply row where it does, the worker adds `"lead_ask": true` to the same metadata array, whether or not the row carries `cq`. Condition 7 reads it (§QF.6.3).

**Not recorded when:**
- the conversation id is 0 (the worker stores no row, W:383);
- the send was uncertain or refused, because the worker returns before the bookkeeping (W:342-366; §QF.10.4);
- the guard blocked the model's text;
- the block was the colleague line;
- the layout is 5.18.107's (switch off), or the reply is the website's;
- **the turn hands over.** `$ai['escalate']` is set by the model's `<<ESCALATE>>`, or by `<<QUOTE>>`, which sets it (`R/lib/DishNetAiBrain.php:2074-2079`). Two reasons:
  - **The window would be closed at once.** The post-send hand-over follows the store (W:467-475).
  - **Conditions 5 and 6 could not see it.** It usually lands in the same second as the row. Both clocks have one-second resolution: the row's `sent_at` is `gmdate('Y-m-d H:i:s')` (`R/lib/ConversationService.php:817`), and the event's `created_at` is `datetime('now')` (`R/migrations/001_event_queue.sql:26`). `HumanTakeover`'s `escalated` clause compares strictly (`R/lib/HumanTakeover.php:162-164`, `:211-214`).

**How long a YES counts:** `connection_quote_yes_hours`, default 72 (QF-O5: recommended default, not changed by the owner, 10 Dec), measured from the row's `sent_at`. The row itself lives as long as the message does.

**The YES turn's own reply row** gets `"cq_yes": {"of": <quotation row id>, "kind": "yes" | "paid", "option": "standard" | "mini" | null}`. The read-only check counts these rows by `VoiceAck::metaHas` on both stored forms, never by `json_extract` on one form.

**The reader.**
- Rows are found with `VoiceAck::metaHas('metadata', '"cq":')` and decoded in PHP: decode once, and if the result is a string, decode again.
- A row that cannot be read is a "no".

#### QF.6.2 Where the check runs

One check in `handle()`, placed:
- **after** `buildContext` (W:318), because it needs Part K's answer, `quotedAnswer`, which is read there;
- **after** the voice turn's re-check (W:323-327);
- **after** three steps of doc 77, in doc 77's one order (`wip/…/77-…-draft.md:456-466`):
  - the Part E check;
  - Part U's recompute;
  - Part L's `captureContact()`. It is code-driven and asks nothing, so it still runs on a YES turn.
    - It **only creates**, and only when all of these hold: Part N's count is reached, §G.2's predicates 1, 2 and 7b hold, and no lead exists for the phone (`wip/…/77-…-draft.md:651-653`). It then queues the lead's `crm.lead.sync`.
    - Below the count a YES creates no lead.
    - The YES turn has no model output, so the post-send `capture()` (W:420-458) does not run either;
- **before** the strict item-3 re-check and `askBrain` (W:328).

**Everything that runs before `buildContext` today still runs first, in its order:**
- the burst-carried check;
- the staff number;
- Part X (W:244);
- the DishNet-number check;
- the reply route;
- **the human pause** (W:278) and `answeredMeanwhile`;
- the burst step-aside and gather (W:315).

#### QF.6.3 When the check applies — the YES window (R3)

**The window opens** when a reply row with `cq` is stored. **It ends only on:**
- a person's message from our side;
- a new uCRM quotation for that customer, **for good**: whatever later happens to that quotation, converted, declined or expired, the window does not reopen (R3, S3);
- a hand-over;
- its time limit.

**It survives the plugin's own automatic messages:**
- Part H's "Hi" (doc 77 §C.5, `source: price_hi`);
- Part S reminders and enquiry follow-ups (`source: followup`, `R/cron/followup_send.php:410-413`);
- offers (`source: offer`, `R/lib/OfferSender.php:440-444`);
- quote-chase steps;
- the turn's own photo, document and flyer rows;
- the assistant's later replies.

All of these must hold:
1. Uganda (`voiceUg()`), with `connection_quote_enabled` and `connection_quote_full_enabled` on, re-read each turn.
2. A typed turn (`origin` is not `voice`), on a conversation whose id is above 0.
3. `quotedAnswer === null`: no live uCRM quotation, and not `unknown`.
   - This closes the window while a uCRM quotation is live.
   - On its own it would only pause it. `QuoteInPlay::forPhone()` answers null again once that quotation converts, is declined or passes `valid_until` (`R/lib/QuoteInPlay.php:45-47`, `:87-89`). With Part K off it is always null. Condition 3b is what ends the window.
   - **3b. No uCRM quotation for this phone was sent after the `cq` row's `sent_at`, in any status.** A new public read-only method, `QuoteInPlay::sentAfter(\PDO $pdo, string $phone, string $sinceUtc, int $now): ?bool`, reads the same two sources as the private `newest()` (`:110-130`):
     - `quote_tracker` rows of any status with `sent_at` after the `cq` row's and at or before now;
     - the 48-hour lag rows (`lagRows`, `:138-176`): quotations stored on the phone's conversations through a `QuoteSendEvidence` event that the tracker has not derived yet.

     It answers true when one exists, false when none, and null on a read error. The check treats true and null as "no".
     - It does not depend on `quoted_no_prices_enabled`.
     - The AI's own quotation row is not read by it: it carries no `QuoteSendEvidence` event or number.
     - **It implements S3 as "sent on WhatsApp to this phone".** Both sources derive from the plugin's WhatsApp send evidence on this phone's conversations. Some quotations exist but are not visible to it, and do not end the window (§QF.10.4):
       - one e-mailed only;
       - one sent to another contact's phone;
       - one deferred;
       - one older than 48 hours with tracking off.
4. **The quotation:** the newest reply row of this conversation that carries `cq`, read in **any** identity epoch (§QF.6.9), with `sent_at` younger than `connection_quote_yes_hours`.
5. **No person from our side since it:** `HumanTakeover::since($pdo, $phone, [$convId], <its sent_at>)` returns null (`R/lib/HumanTakeover.php:38-43`). Its four clauses, in order (`judge()`, `:121-167`):
   - `team_message` and `inbox_reply`: the Inbox's own rows;
   - `handset_media`: a colleague's handset rows;
   - `escalated`: the conversation is still `needs_human`, and a `wa.escalation` event for it is newer than the quotation (`:161-166`).
     - A hand-over's state stays `needs_human` until a colleague acts in the Inbox (`R/includes/api/api_whatsapp.php:335`, `:1091`, `:1127`). Nothing in the worker clears it.
   - It treats "DishNet Plugin", "DishNet AI" and the auto-reply as automation (`:28-30`).
   - Any code, `unreadable_time` and `escalated` included, is a "no". So a hand-over usually ends the window through condition 5 too; condition 6 is the state-independent form.
6. **No hand-over since it:** no `events` row of type `wa.escalation` for this conversation with `created_at` **at or after** its `sent_at`.
   - The comparison is `>=`. An event in the quotation's own second counts as after it. That is the conservative side, at one-second resolution (§QF.6.1).
   - `Handover::escalate` emits that event on every hand-over (`R/lib/Handover.php:32`). It is stored at `R/lib/EventBus.php:97-100`, with `created_at` in UTC (`R/migrations/001_event_queue.sql:26`).
   - Done events are pruned after 30 days (`R/lib/EventBus.php:390-397`). That is longer than the 168-hour maximum window.
   - The YES turn's own hand-over therefore ends the window, so a second YES goes to the model.
7. **The last thing said to the customer after a model reply asks no other question.**
   - **When it counts as a question.** The newest **model reply** since the quotation counts as asking a question when either of these holds. So does the quotation row itself.
     - its own words (the `own_len` prefix, §QF.7.3) contain "?"; or
     - its metadata carries `lead_ask: true` (§QF.6.1).

       Doc 77 Part N appended its name-and-email question after the guard, outside `own_len` (§G.3.1, `wip/…/77-…-draft.md:556-558`; O12 (a), `:2845`). By design, the model's own words on that turn carry no "?" (§G.3.2, `:560-561`).

       A row read in the old string form goes through the same `metaHas` plus second-decode reader. As a fallback, a body that ends with the configured `lead_ask_text`, or with either built-in O12 default, counts too.

     Then this message goes to the model, which answers that question. The window stays open for the next message.
   - **A model reply** is an assistant row whose metadata carries `own_len`, and nothing else.
     - Under the full switch, every reply stored at W:383-396 carries it when its body starts with the model's own text (§QF.7.3).
     - Condition 7 reads only rows since a `cq` row, and a `cq` row exists only under that switch. So no other rule is needed for older rows.
     - The role alone does not decide it. These are stored with the same role and carry no `own_len`, so none of them is a model reply:
       - Part H's "Hi" (`source: price_hi`, stored with the same role and agent label as a model reply, `wip/…/77-…-draft.md:236-238`);
       - the hand-over's holding line (`{handover: true}`, `R/lib/Handover.php:66-72`);
       - follow-ups and offers;
       - the worker's own photo, document and flyer rows, stored with no metadata at all (W:1362-1369, `:1415-1422`, `:1482-1489`);
       - `SAFE_FALLBACK` rows;
       - a reply some later step replaced.

     So a `price_hi_text` such as "Hi, any questions?", or a caption with a "?", does not close the YES (R3).
   - The fixed YES and payment replies store `own_len` 0, so they never ask a question.
8. The turn's message, after the burst gather, is a YES (§QF.6.4).

The payment check (§QF.6.11) uses conditions 1–6, with 3b, and its own test (S1).

**On any doubt or any read error,** the check answers "no" and the turn goes to the model, as today. It logs one line, with no text and no phone.

#### QF.6.4 What counts as YES

**Normalising,** in this order:
1. A keycap digit becomes its digit ("1️⃣", that is "1" U+FE0F U+20E3, becomes "1").
2. The message is lowercased.
3. Every punctuation mark, the asterisks of "*YES 1*" included, is **replaced by a space**, never removed. So "YES-1", "yes,2" and "yes.1" keep the option apart from the word.
4. Remaining emoji are removed, and spaces are collapsed within each line.
5. **Repeated burst lines count once.** The burst gather joins the messages with newlines (W:1921). A line identical, after steps 1–4, to an earlier line of the same gathered message is dropped. The lines are then joined with single spaces.
6. **A run of two or more yes words in a row becomes one.** So "Yes" then "Yes 1" reads "yes yes 1", then "yes 1"; "YES 1" sent twice reads "yes 1".
7. **Greetings and courtesy words are removed**, the same words the payment grammar accepts (§QF.6.11):
   - an optional greeting at the start: hi, hello, dear, good morning, good afternoon, good evening;
   - optional courtesy words at the end: please, thanks, thank you, sir, madam.

The raw text is kept for one test: any "?" in it makes the message not a YES.

**The whole normalised text must match.** It is at most 80 characters after step 5, and at most 40 after step 7:
- **a yes word:** `yes`, `yes please`, `yeah`, `yep`, `yea`, `sure`, `proceed`, `go ahead`, `ok yes`, `okay yes`, `yes ok`, `yes okay`;
- optionally followed, or preceded, by **an option:** `1` / `2`, `one` / `two`, `option 1`, `opt 1`, `no 1`, `standard`, `standard kit`, `mini`, `mini kit`. A yes word directly followed by `1` or `2` with no space also counts. That covers "yes1", the closing's "YES 1" typed without its space.

**The option:**
- 1 is the first option printed and 2 the second, in the recorded order (`opts`, Standard first).
- `standard` and `mini` match the `option` key.
- **When none is named, or two named options disagree** ("yes 1 mini"), the option is "not stated". The code never guesses. "Yes 1" then "Yes 2" in one burst reads "yes 1 yes 2". It matches nothing and goes to the model.

**Not a YES:**
- "ok", "okay", 👍 or "thanks" on their own: these are acknowledgements, not acceptance;
- an option without a yes word ("option 2", "I'll take the mini"): the model handles it (§QF.6.10);
- anything longer, or anything with a question in it ("yes but is transport included?");
- languages other than English (QF-O6: recommended default, not changed by the owner, 10 Dec).

#### QF.6.5 False positives

The risk is a YES given to some other question. It is bounded four ways:
- **The window** (§QF.6.3). It ends on a person's message, a hand-over, a new uCRM quotation or its time limit.
- **Condition 7.** A "yes" straight after an assistant reply that asked a question goes to the model, which answers that question. This includes a reply that carries Part N's appended name-and-email question.
- **The closing.** The quotation's last line asks exactly this question.
- **The strict grammar.** A sentence never matches.

**What is left, and accepted:**
- A customer who answers "yes" to the quotation, within the window, meaning something else.
- A "yes" to an automatic follow-up's or offer's own question ("are you still interested?"). R3 keeps the window open across those messages, so it counts, with the option not stated: the fixed "which option" reply and an alert.

Each costs one alert and one short fixed reply, and the salesperson reads the chat. A payment claim has its own bounds (§QF.6.11).

**The other side: a real YES the grammar misses.** It goes to the model, whose fallback (§QF.6.10) escalates on the generic key `escalate:conv:<id>`, with no option recorded. A hand-over in the 30 minutes before can swallow that alert, and only the Inbox then shows the YES (§QF.10.4). Steps 5–7 of the normalising take the common burst and courtesy shapes, so this is rarer.

#### QF.6.6 What the customer is answered

**Fixed text, not the model.**
- The model would add nothing a person will not say better.
- It might invent a date or a payment step, which `R/lib/DishNetAiBrain.php:229-231` forbids.
- A model call also costs time.

**The two texts** (QF-O8: the defaults, recommended, not changed by the owner, 10 Dec):
- **Option stated** (`connection_quote_yes_reply`), default: "Thank you! A colleague will prepare your quotation for Option {n} ({kit} with {plan}) and send it to you on WhatsApp shortly."
- **Option not stated** (`connection_quote_yes_reply_unsure`), default: "Thank you! A colleague will contact you shortly to confirm which option you prefer and send your quotation."

The uCRM summary comes from the support line (`R/webhook.php:3241-3249`), which may not be the line the customer wrote to. So the texts say "on WhatsApp", never "here".

**Rules for the texts:**
- `{n}`, `{kit}` and `{plan}` come from `opts`.
- **No digit.** A setting that holds a digit is ignored and the default is used, so no figure can be typed into it. `tools/set_config.php` already warns the same way for two other keys (`:597-600`).
- **No escalation word** (doc 77's H-08 rule, `wip/…/77-…-draft.md:280`).
  - `set_config` refuses a value that `EmailReplyPolicy::scanForEscalation` matches (`R/lib/EmailReplyPolicy.php:122-133`).
  - A stored value that matches falls back to the default, with one warn line.
  - Neither default matches.
- **What this does and does not prove.** It proves only that the YES replies add no escalation word. The quotation block's own tax line does contain "UCC". So the follow-up's scan is changed to read only the model's own words (§QF.7.3).

**The turn:**
- `$ai` is set to `['reply' => <fixed text>, 'escalate' => false, 'escalate_reason' => <reason>, 'cq_yes' => …]`.
- **`escalate` is false on purpose.** The hand-over is made by `escalateYes` on every path after the send, never by the anchored generic block (§QF.6.7).
  - `quotedAlertAfterSend(…, !empty($ai['escalate']))` (W:465) then receives false.
  - A YES turn has no Part K step anyway: condition 3 requires `quotedAnswer === null`.
- `askBrain` is not called. The turn goes on at the point of no return (W:342). So the existing send, the opt-out, the policy refusal, the uncertain-send rule and the echo claim all apply. §QF.6.7 says which hand-over each path makes.
- The text is operator text, so `guardReply` is not run on it, as for Part K's `quoted_reply_text`.
- Its stored row carries `own_len` 0 (§QF.7.3): none of it is the model's.

#### QF.6.7 The staff alert

**Today's hand-over path:** `Handover::escalate` (`R/lib/Handover.php:20-83`), through `AlertService::handover` (`R/lib/AlertService.php:96-119`). It:
- marks the chat `needs_human` and emits `wa.escalation`, so the Inbox shows it;
- on a salesperson's own line, alerts the line's owner and sends the central copy; otherwise it alerts the central number;
- sends no holding line when `$alreadyAnswered` is true. The fixed reply has gone, so it is true.

**Its own alert keys, so that a YES alert is never swallowed.**
- Today the keys are `escalate:conv:<id>` (central) and `escalate:conv:<id>:owner` (the line's owner). Each has a 30-minute cooldown per key (`:100`, `:106`, `:113`). A hand-over in the 30 minutes before the YES would silence the YES alert.
- So:
  - `AlertService::handover` gains a trailing optional `string $key = ''`. When it is set, the central copy uses `<key>` and the owner copy uses `<key>:owner`, so neither copy silences the other. The keyed path is a new early branch, `if ($key !== '') { … }`, placed between `:98` and `:99`, which repeats the owner and central routing with the given key. Lines 99-100, 106 and 113 stay byte for byte: `R/tests/test_sales_numbers.php:1590-1592` ("the hand-over ignores the owner") anchors lines 99-100, and its runner fails unless the anchor occurs exactly once (`:1604`);
  - `Handover::escalate` gains a trailing optional `string $alertKey = ''`, after `?LineOwner $owner`;
  - the YES turn passes `escalate:conv:<id>:yes:<quotation row id>`;
  - the payment turn passes `escalate:conv:<id>:paid:<quotation row id>` (§QF.6.11).
- Every existing call stays as it is.

**Where the YES turn's hand-over is made.** The worker gains a private `escalateYes(int $convId, string $channel, string $phone, string $reason, string $key, bool $alreadyAnswered)`. It calls `Handover::escalate` with the key, on all four paths after the send. **Each branch is new lines placed so that no anchored line moves or is re-indented.** No new line contains an anchored line as a substring.
- **Sent (W:467-475).** A new block placed directly **before** the anchored `if (!empty($ai['escalate'])) {` line calls `escalateYes(…, true)` when `$ai['cq_yes']` is set.
  - The YES or payment turn carries `escalate` false (§QF.6.6), so the anchored block then does nothing.
  - The anchored line, its comment and today's call stay byte for byte, in the same order and at the same distance.
  - `R/tests/test_handover_message.php:134-140` takes the 600 characters after the first occurrence of the anchor and requires `escalate(…, true)` there. It still holds.
  - Measured in review 3: a branch **inside** the `if` pushes today's call past those 600 characters (today's call ends at offset 546), and the regex fails.
  - `escalateYes(` does not match that test's `escalate\(` pattern.
- **Opt-out suppressed (W:350-354).** A new block, with its own `return`, is placed above the untouched `if (!empty($send['suppressed']) && $this->voiceUg()) {` line. On a YES or payment turn under that same condition, it logs its own line, "conv {$convId}: YES or payment reply not sent — opted out; handed to a person", with no message text and no phone (QF55), and calls `escalateYes`. It never repeats today's log line, which XM7 anchors. The reason is "no reply sent: this number has opted out of automatic messages — the customer replied YES to Option n, <kit> with <plan>: make the uCRM quotation with the Regulatory Fee and Support Charges" (or "… says they have paid …" on a payment turn).
  - Four weakened copies anchor nearby lines (`R/tests/quote_followup/mutants_FX.php`; each anchor must occur exactly once, `:7`; the runner fails a copy whose anchor is found other than once, `R/tests/quote_followup/_lib.php:246`):
    - XM3 anchors the 8-space `if (!empty($send['suppressed']) && $this->voiceUg()) {` line;
    - XM4 anchors the 12-space `$this->escalate(… 'no reply sent: this number has opted out of automatic messages', true);` line (`:21-22`);
    - XM5 anchors `'no reply sent: this number has opted out of automatic messages', true);`;
    - XM7 anchors the 12-space prefix of today's log line, `$this->log('info', "conv {$convId}: the reply was not sent — this number has opted out` (`:30-32`). Any copy of that line indented 12 spaces or more would contain it.
  - Each still occurs exactly once and is not re-indented. The new reason is built so that `…messages', true);` does not occur in it.
- **Uncertain send (W:357-363).** Inside the `mayHaveBeenSent` branch, a new statement with its own `return`, placed before today's `escalate` call. On a YES or payment turn it calls `escalateYes`. The reason is "the reply may not have reached the customer — they replied YES to Option n, <kit> with <plan>: check the chat, then make the uCRM quotation with the Regulatory Fee and Support Charges".
- **Refused by the send policy (W:344-348).** Today `refusedByPolicy()` does one of two things:
  - for an `AutomationPolicy::silent` reason, it returns silently, with no hand-over (W:1718-1720);
  - otherwise it calls the generic `escalate()` on the default key (W:1726-1727).

  On a YES or payment turn the first would lose the YES, and the second would let a hand-over in the previous 30 minutes swallow the alert. So:
  - `refusedByPolicy()` gains a trailing optional `?array $yes = null`. W:346 passes `$ai['cq_yes'] ?? null`. The pre-send call at W:270 stays byte for byte, because `R/tests/test_pilot_safety.php:1560` anchors on it.
  - **A non-silent reason** on a YES or payment turn: `escalateYes` with that turn's key and the combined reason "no reply sent: this chat's number may not send the assistant's reply now (<why>) — the customer replied YES to Option n, <kit> with <plan>: make the uCRM quotation with the Regulatory Fee and Support Charges" (or "… says they have paid …" on a payment turn).
  - **A silent reason** on a YES or payment turn: today's log line, then one `AlertService::notify` on that turn's key, with the same kind of reason. There is no hand-over, as today for a silent reason.
  - `registry_unreadable` still throws, as today: nothing was sent and nothing recorded, and EventBus's retry runs the check again.

**The worker's private `escalate()` keeps its name and signature.**
- Four tests reflect on it: `R/tests/test_handover_message.php:73`, `:118`; `R/tests/voice_media/handover_drive.php:48`; `R/tests/voice_ack/F_reply.php:137-139`.
- No test reflects on `Handover::escalate` or `AlertService::handover` (grep of `R/tests`, 10 Dec).

**The reason** appears in the alert after the "—" (`:98-116`). On the sent path it reads one of:
- "the customer replied YES to the assistant's connection quotation — Option 1, <kit> with <plan>; no uCRM quotation sent on WhatsApp to this number is known since: make the uCRM quotation with the Regulatory Fee and Support Charges";
- "… — option not stated: ask which, then make the uCRM quotation with the Regulatory Fee and Support Charges".

It is fixed text. It carries no amount, like Part K's alert (`R/lib/QuotedAlert.php:91-98`), and no escalation word. "Is known" is deliberate: condition 3b sees only quotations sent on WhatsApp to this phone (§QF.6.3).

**Routing is QF-O4** (recommended default, not changed by the owner, 10 Dec).
- Part X routes to the line owner, then the lead's assigned salesperson, then the central number (`R/lib/NoAiAlert.php:78-113`).
- The design takes the hand-over routing, because it also marks the chat for the Inbox.

#### QF.6.8 What the salesperson sees, and what is logged

- **The alert:** the customer's number, as every hand-over alert names it, the option, the kit, the plan, and the reminder of both fees.
- **The Inbox:** the chat in "Needs Reply", with the AI's quotation and its figures above the YES.
- **The worker log:** one line: "conv <id>: YES to the connection quotation (option 1 | not stated) — fixed reply sent, handed to a person". No message text, no phone and no amount.
- **The Message Log row** that `AlertService::record` writes holds the alert text (`R/lib/AlertService.php:168-190`). That text contains none of the customer's words.

#### QF.6.9 How it meets the rest

**Part K.**
- After the salesperson's uCRM quotation, the window ends for good (R3, S3).
  - While that quotation is live, `quotedAnswer` is set and condition 3 fails.
  - Once it converts, is declined or expires, condition 3 passes again. Condition 3b still fails, because a uCRM quotation was sent after the AI's (§QF.6.3).
- A YES to the staff summary's own "Reply YES" stays unhandled, as today (§QF.10.4).
- `HumanTakeover::since` counts takeovers only after the quotation was sent (`R/lib/QuoteTracker.php:336`). The YES hand-over comes first, so it does not mark the later quotation `taken`. A test pins this.

**Part H (doc 77 §C).**
- The quotation turn stays "priced" (§C.1, the Quotation clause), so the "Hi" may follow it after `price_hi_minutes`.
- **A YES after the "Hi" is still handled** (R3): the "Hi" is the plugin's own message and does not end the window.
- A YES before the "Hi" silences the "Hi" by the "Hi"'s own gate. The hand-over's `needs_human` silences it too (gate 6b).
- The fixed YES reply is never priced. It carries no amount, and it does not pass through `guardReply`, where §C.1 sets the flag.

**The burst merge (docs/76 §W.1).**
- The check reads the gathered message.
- "Yes" then "option 2" within the window read as "yes option 2", and count.
- "Yes" then "Yes 1", or "YES 1" sent twice, read as one YES (§QF.6.4 steps 5–6).
- "Yes" then a question read as one sentence, and go to the model.
- With the burst off, "Yes" alone counts (option not stated), and the next message goes to the model.
- Messages that ask for a person (`asksForHuman`) are never merged (§W.1) and are handled as today.

**The assistant-off list (Part X).** `noAiHolds` returns first (W:244), so such a number never reaches the check.

**Part E (doc 77 §Y).** Its check runs first. An existing customer gets Part E's reply, never this one.

**Parts N and L (doc 77 §G, §H).**
- `captureContact()` runs before the check (§QF.6.2).
  - So the YES message can create the number-only lead, with its `crm.lead.sync`, exactly when Part N's count is reached and §G.2's predicates hold (`wip/…/77-…-draft.md:651-653`).
  - It never updates a lead.
  - Below the count a YES creates none, and the salesperson's uCRM quotation is then the first record.
- The YES turn asks no question, because there is no model output. The salesperson asks for the name and e-mail that the uCRM quotation needs.
- Part N's count includes the YES message.
- **Part N's question after the AI quotation.** Part N's item 8 blocks only the turn that placed the block (`wip/…/77-…-draft.md:538-541`). Its item 7 reads only `quotedAnswer` (`:527`), which the AI's own quotation never sets. So the next eligible model turn can end with the code-added question "So we can send you a written quotation, may I have your full name and email address?" (O12 (a), `:2845`).
  - That row carries `lead_ask: true` (§QF.6.1). So a bare "Sure" or "Yes" next is condition 7's case. It goes to the model, which reads it as the answer to that question, and no `:yes:` alert is sent.
  - The window stays open, so a later "YES 1" is handled (QF66b).
  - The AI is not paused, so a name and e-mail sent next are still captured by the model's lead line.

**The identity epoch.**
- The number may become a uCRM client after the quotation, through doc 77 Part L or through staff. The epoch then advances (`R/lib/ConversationService.php:586-610`), and the model's history no longer holds the quotation (`:635-660`).
- Condition 4 reads the `cq` row in any epoch, because it holds product names only. So the YES is still handled.

**The human pause.** A colleague's reply parks the turn before the check (W:278). A colleague's message also fails condition 5.

**The website.** It prints no YES closing and has no check. Its prompt carries no YES or payment sentence (§QF.7.2).

**Voice.** A voice YES goes to the model (§QF.6.10). A misheard transcript must not raise an alert.

#### QF.6.10 What the model does with a YES the code did not take

- The QUOTATION instruction gains one sentence, on WhatsApp only (§QF.7.2).
- Take a customer who accepts an option of a quotation the system sent, in words of their own or by voice. The model writes one sentence saying a colleague will prepare the quotation, then `<<ESCALATE>>`. The hand-over carries the generic reason, on the generic key (§QF.6.5).
- This is the fallback, not the main path. Like every model rule, it holds only at the level of the prompt.
- **It sees only part of the quotation.**
  - History bodies are cut to 400 characters (W:642), and Option 1 alone is longer.
  - On a later turn the model sees its own sentence and the start of Option 1.
  - It does not see Option 2, the payment lines or the closing (§QF.10.4).

#### QF.6.11 A payment claim after the AI's quotation (R1, S1, S2)

**What it reuses.**
- The hand-over path of §QF.6.7.
- **Not** the e-mail classifier's phrase list, `EmailIntentClassifier::HARD_SIGNALS['payment_claim']` (`R/lib/EmailIntentClassifier.php:47-51`).
  - It is a substring test over a haystack that has lost every "?" (`:100`, `:251-256`).
  - Each of four questions contains one of its `payment_claim` phrases and passes that substring test: "Is payment made before installation?", "Where do I send the proof of payment?", "Is the payment done through Airtel?" and "Once I have deposited the money, when do you install?".
  - Run through the released class, the first three return `payment_claim`. The fourth returns `schedule_request`, because `HARD_SIGNALS` lists `schedule_request` ("when do you install", `:42`) before `payment_claim` and the first match wins (`:40-51`, `:96-102`).
  - The quotation's own last lines invite exactly those questions. So the WhatsApp check has its own test.

No code records, matches or confirms a payment. A person does, from the transaction ID, as `PaymentOptions` already says (`R/lib/PaymentOptions.php:14-16`). Nothing here is a new payment flow.

**When it applies (S1).** Only while **no hand-over has happened** since the AI's quotation: conditions 1–6 of §QF.6.3, with 3b, must hold. Condition 7 is not applied: a clear statement of payment is not an answer to a question.
- **The case it is for:** a customer who pays without saying YES, and says so.
- **After a hand-over,** a YES hand-over included, a person is already handling the chat. The payment check does not fire.
  - The message goes to the model as today. Its prompt rule (§QF.7.2) answers in one sentence that a colleague will check the payment, with `<<ESCALATE>>`.
  - The person handling the chat sees the message in the Inbox, where the chat already shows "Needs Reply".
- It runs before the YES test, at the same place (§QF.6.2).

**What counts as a payment claim (S2).** `PaymentClaim::match(string $raw): ?string`, new in `R/lib/PaymentClaim.php`, returns `phrase`, `txn_id` or null. It acts only on a **clear statement that money was sent**. Anything doubtful returns null, and the turn goes to the model as today.

1. **Refused first,** on the raw text:
   - any "?";
   - more than 80 characters after normalising.
2. **Normalising:**
   - lowercase;
   - curly apostrophes become straight;
   - a "." or "-" with a letter or digit on both sides is **kept**, so a reference such as an invented "MP210.1234X" stays one token;
   - a straight apostrophe with a letter on both sides is **kept**, so "i've", "we've" and "haven't" stay whole words (a curly one is already straight by then);
   - every other punctuation mark becomes a space;
   - emoji are removed;
   - spaces are collapsed.
3. **Refused next, if any of these words occurs anywhere, as a whole word:**
   - **question words:** what, when, where, how, why, which, who, whose, can, could, should, shall, will, would, may, might, do, does, did, is, are, am;
   - **conditional and timing words:** if, once, before, after, until, tomorrow, later, soon, going;
   - **negation:** not, no, never, yet, haven't, havent, hasn't, hasnt, didn't, didnt, can't, cant, won't, wont.

   A statement that happens to contain one ("payment is done") is refused too. That is deliberate: such a message goes to the model, which has the same instruction.
4. **A phrase claim:** the whole normalised message, after an optional greeting at its start (hi, hello, dear, good morning, good afternoon, good evening) and optional courtesy words at its end (thanks, thank you, sir, madam), is one of these completed forms:
   - `paid`, `paid already`, `already paid`;
   - a subject, then a completed verb phrase. The subject is `i`, `we`, `i have`, `we have`, `i've` or `we've`, optionally followed by `already`. The verb phrase is one of `paid`, `sent the money`, `sent the payment`, `transferred the money`, `deposited the money` or `made the payment`;
   - `payment done`, `payment made`, `payment sent`, `payment completed`, `money sent`.

   Each form may be followed by one optional channel phrase: `via airtel`, `via airtel money`, `on airtel`, `by airtel`, `through airtel`, `via mobile money`, `by bank` or `to your account`. That may be followed by one optional reference: `id`, `ref`, `reference`, `transaction id` or `txn`, then one token of the shape in item 5.
5. **A transaction-ID claim:** the whole message, trimmed, is one token of the following shape:
   - 8 to 30 characters, made only of letters, digits, "." and "-";
   - at least 4 digits;
   - at least 2 letters, counted without a currency word at its start or at its end (`ugx`, `ush`, `shs`, `sh`, `ug`) and without an "x" between two digits.

   About the shape:
   - **Amounts are refused.** "UGX2758036", "Shs335185" and "2x377000", amounts and quantities as the quotation prints them, are refused, and so are "335185shs", "2758036UGX" and "50000ugx", the common way of writing an amount with the currency after it. An amount alone states no payment.
   - **Phone numbers are refused.** A digits-only token is refused, so a phone number never matches.
   - **One-letter IDs go to the model.** A token with a single letter goes to the model, the conservative side.
   - **Airtel's real format is not guessed.** The shape is deliberately generic, and **Airtel's real transaction-ID format is UNVERIFIED**.
   - **N-QF12 sizes it** before the switch-on: it counts such single-token messages, with amount-shaped tokens in a group of their own.

A pasted Airtel SMS is longer than 80 characters, or contains words the forms above do not take. It goes to the model, as before.

**What happens.**
- The customer gets one fixed text, a code constant: "Thank you. A colleague will check your payment and contact you on WhatsApp shortly." It holds no figure and no escalation word (QF-O8: the default, not changed by the owner, 10 Dec).
- `askBrain` is not called. The hand-over goes through `escalateYes`:
  - key `escalate:conv:<id>:paid:<quotation row id>`;
  - reason "the customer says they have paid after the assistant's connection quotation; no uCRM quotation sent on WhatsApp to this number is known since — check the payment, then make the uCRM quotation with the Regulatory Fee and Support Charges";
  - no amount and none of the customer's text.
- The row gets `cq_yes` with `kind: paid`.
- **The hand-over ends the window** (conditions 5 and 6), so a second claim goes to the model. No separate once-per-quotation guard is needed.

**False positives.** The tests of items 1 to 5 make a question about paying, or an amount alone, go to the model (QF77). What is left, and accepted: a plain "paid", or an ID-shaped token that means something else. Each costs one fixed reply and one alert, and the person reads the chat.

**What it does not catch.**
- A pasted Airtel SMS, or a claim in words the forms do not take. It goes to the model, which has the prompt rule of §QF.7.2. N-QF12 counts such messages.
- A photo of a receipt is a media message and goes the media path, as today.
- A claim after a hand-over or a person's message, or outside the window, goes to the model as today (S1).
- **After the salesperson's uCRM quotation,** the window has ended (condition 3b). Part K's tracker sees the payment once a person records it (`R/lib/QuoteTracker.php:394-424`). That path is unchanged.

### QF.7 The reply guard, the prompt and the follow-up scan

#### QF.7.1 The guard

In `permittedAmounts()` (W:1135-1243):

- **The block's figures** reach the guard as today: `$quoteFigures`, while the turn's flag holds (W:1103, `:1236-1238`).
  - §QF.3.5 says what the list holds in the new layout.
  - On a fee refusal the list is empty (§QF.3.6).
- **The fee prices** are permitted by the walk over every scalar under `$ctx['products']` (`:1143-1145`), and `fees` lives there. An unconfirmed fee carries no price (§QF.4.5), so none is permitted.
- **New sums,** only while `$ctx['products']['fees']` is present, and only from fees with a confirmed price:
  - **One-time:** every permitted hardware subset sum, alone and with each accessory sum (`:1170-1175`), **plus F**.
    - F is the sum of the one-time fees.
    - Only the full F is added. Every kit carries every one-time fee, so a sum with only some of the fees is not a valid total.
    - If any one-time fee is unconfirmed, no F sum is added.
  - **Monthly:** (plan price + Mf) × 1 to 12, beside today's plan price × 1 to 12 (`:1215-1218`).
    - Mf is the sum of the monthly fees. Every plan gets it, because both kits carry the same monthly fee (QF-O2).
    - If any monthly fee is unconfirmed, none is added.
- **Doc 77 Part H splits `permittedPrices()` out of `permittedAmounts()`, verbatim** (§C.1). Part H decides "priced" from that list (`wip/…/77-…-draft.md:75-86`).
  - These additions go into `permittedPrices()`, as new lines after the moved ones.
  - **So do the bare fee prices and Mf × 1 to 12.** After the split the fees are no longer hardware rows, and `permittedPrices()` holds only catalogue-derived values, not the product walk. Without them, a reply that states only a fee would no longer be "priced", and the "Hi" would stop following it.
  - The moved lines are untouched, and so are the weakened copies anchored on them (`tests/test_ai_indoor_routers.php:345-351`, `tests/test_ai_unlimited_and_network.php:533-538`).
  - Build order: §QF.10.2.
- **Not changed:**
  - The guard still checks only the model's own text; the block is appended after it (W:957-962).
  - The block's arithmetic is checked by tests, never at reply time.
  - There is still no name↔price check (docs/76 §P).
  - Today's fee-less hardware sums stay permitted. The guard is not a completeness check (§QF.10.4).
- **The root check** (`scripts/lib/ai_check.php`) passes the same figures, as today (docs/76 §D.6).

#### QF.7.2 The prompt — `<<QUOTATION>>`

These changes apply only while `turn.quotation_offer` is set **and** `connection_quote_full_enabled` is on. Otherwise every sentence stays byte for byte.

**`actionMarkers()`** (`R/lib/DishNetAiBrain.php:636-646`). The QUOTATION paragraph is offered on every transport but e-mail (`quotationOffer()`, `:656-661`), the website included (`R/web_chat.php:405` sets the flag). So the new sentence depends on the transport. This sentence:

> In that reply never type a kit, installation, mount, plan or total figure yourself … the system adds the options, the totals and the closing question

becomes, **on WhatsApp** (`$transport !== 'web'`):

> In that reply never type a kit, installation, fee, mount, plan, support, monthly or total figure yourself, and ask no question of your own: the system adds both options with every line, the monthly amount, the totals, how to pay and how to say yes. If the customer then accepts an option of a quotation the system sent, in words of their own, say in one sentence that a colleague will prepare their quotation, type no figure, and write <<ESCALATE>>. If the customer says they have already paid, say in one sentence that a colleague will check the payment, type no figure, and write <<ESCALATE>>. If the customer asks how to pay, say that a new customer pays once their quotation is confirmed and uses its number as the payment reference, and type no figure.

and, **on the website** (`$transport === 'web'`):

> In that reply never type a kit, installation, fee, mount, plan, support, monthly or total figure yourself, and ask no question of your own: the system adds both options with every line, the monthly amount and the totals. If the customer then wants to go ahead, or says they have already paid, say in one sentence that they should message us on WhatsApp, where a colleague will help them, and type no figure.

- **Why the website gets its own wording.** On the website the block ends with `WEB_CLOSING` (§QF.3.7), no payment lines are printed, and the widget cannot receive a colleague's message. The website's escalation only marks `needs_human` and alerts (`R/web_chat.php:465-480`). Doc 77 §G.3.5 gates its own QUOTATION-line addition to WhatsApp for the same reason (`wip/…/77-…-draft.md:609-612`, NL-X8).
- The rest of the paragraph is kept word for word: the marker last, `<<QUOTATION>>` again when the totals are asked about, and its precedence sentence.
- **The anchored lines.** CQM10 (`R/tests/quote_followup/mutants_Q.php:58-61`) anchors two string lines of this paragraph:
  - "rather than repeating a figure. In that reply this holds whatever else these instructions say, ";
  - the line ending "a request for a name or an email.\n".

  The new wording replaces only the sentence before them, chosen by the switch and the transport into a variable. Both anchored lines stay byte for byte and occur exactly once.
- The WhatsApp payment sentence copies the accounts role's rule (`:1113`) into the sales prompt, where the quotation lives.
- **The "how to pay" sentence.** The live payment fact, which the model repeats character for character (W:943-946), invites a customer to pay by Airtel Money and "send the transaction ID … here", and to use a quotation or invoice number as the reference (`R/lib/PaymentOptions.php:71-78`, `R/tools/ai_facts.php:196-200`). A prospect after the AI's quotation has no such number. The sentence ties paying to the official quotation, as `PAY_LEAD` does. `ai_fact_payment` itself is not reworded: `tools/ai_facts.php --uganda` writes it, with the account details. QF31 pins the sentence.

**`channelRules()`** (`:1036-1041`). "each with its kit, installation, mount, totals and monthly plan" becomes "each with its kit, plan, installation, regulatory fee, mount and support charges, its totals and the monthly amount".

**The data block.** The FEES list and the money-rule sentence (§QF.4.5), under `quote_fees_enabled`.

**Not changed:**
- the named-never-dropped rule (`:1058-1063`). With FEES present, it finds the fees in the data;
- the TAX rule (`:1064-1068`);
- the Mini-first fallback (`:1253-1258`), which applies only when the block is not offered. A fee refusal now keeps the block offered (§QF.3.6).

**The settings text.** v10 already defers to the block (`scripts/assistant-text-v10.sh:8-14`), so no new settings text is needed. Doc 77 Part N's v11 must keep that deferral.

#### QF.7.3 The follow-up's escalation scan reads only the model's own words (R2)

**Today:**
- `cron/followup_run.php` builds `thread_text` from the last 60 messages, in and out (`R/cron/followup_run.php:126-138`). `getMessages` has no direction filter (`R/lib/ConversationService.php:846-863`).
- Gate 6 closes the follow-up as "escalated" on any escalation word (`R/lib/FollowUpPolicy.php:333-340`).
- `tools/followup_doctor.php` builds the same text (`R/tools/followup_doctor.php:149-156`).
- "ucc" is on the list (`R/lib/EmailReplyPolicy.php:111-117`), matched as a whole word (`:122-133`).
- So any quotation block stored in the chat closes its enquiry follow-up, and doc 77 Part S's same-day reminder with it.
- This is live today. The 5.18.107 block's default tax line and `KitTaxNote`'s default both say "UCC" (`R/lib/ConnectionQuote.php:40`; `R/lib/KitTaxNote.php:30-31`).
- The full layout would make it unconditional, because its tax line is a constant.

**The ruling.** The staff tax sentence is not reworded. "ucc" stays on the list, because a customer's "I will take this to the UCC" must still escalate. Instead, the scan never reads the code-built text.

**The writer — the worker.** Under `connection_quote_full_enabled` on Uganda:
- In `guardReply()`'s safe branch, before the block is appended (W:957-961), the worker keeps the model's own text: `''` when `$ownEmpty`, else `rtrim($ai['reply'])`.
- Everything appended after it is operator text: the block, the plan fence, the kit note and the office line (W:961-998). So is doc 77 Part N's appended question (§QF.6.1).
- At the store (W:383-396), the metadata array gains `own_len`: the byte length of that text, after the same `trim` as W:334.
  - It is set **only when** the stored body starts with that text.
  - A reply that some later step replaced gets no `own_len`.
- The fixed YES and payment replies store `own_len` 0.

**The reader — one helper.** `FollowUpPolicy::threadText(array $msgs, bool $ownOnly, array $config = [])` builds the text.
- **It takes the config.** It needs it to strip the configured operator texts, because `DishNetAiBrain::operatorText()` reads `ai_fact_prices` and the kit-tax note from the config (`R/lib/DishNetAiBrain.php:841-866`). `FollowUpPolicy` loads no configuration today (`R/lib/FollowUpPolicy.php:3-6`).
- **Both callers pass the config they already hold:** `R/cron/followup_run.php:126-127` (it holds `$config`, `:39`) and `R/tools/followup_doctor.php:149`, `:156`. So the doctor shows the run's verdict.
- With `$ownOnly` false the config is not read.

With `$ownOnly` (Uganda and the full switch):
- an inbound row: its whole body;
- an outbound row a person wrote: its whole body;
- an assistant row with `own_len`: only that prefix, **with every verbatim operator text removed** before the scan;
- any other row: its whole body, as today. This covers older rows, a holding line, a guard fallback, and the plugin's follow-ups, offers and "Hi". Those plugin texts are stored with no escalation word (doc 77 H-08).

**Why the own-words prefix is stripped too.** The model may repeat an operator fact word for word:
- the prompt presents the PRICES fact as "a stated fact you may repeat" (`R/lib/DishNetAiBrain.php:1012-1016`);
- the kit-tax note comes back as history;
- `KitTaxNote` already allows for the model saying it in its own words (`R/lib/KitTaxNote.php:82-84`).

A repeat of a sentence that names "UCC" would close the follow-up through the model's own words. So, inside the prefix, the helper removes every occurrence of the texts below. It ignores case and collapses whitespace as `scanForEscalation` does (`R/lib/EmailReplyPolicy.php:124`).
- each value of `DishNetAiBrain::operatorText($config)`, read at scan time. That list already holds `ai_fact_prices` and the kit-tax note, and the guard already treats it as public (`R/lib/DishNetAiBrain.php:841-866`);
- the fixed constants `QuoteTaxLine::TEXT`, `KitTaxNote::DEFAULT_NOTE` and `ConnectionQuote::DEFAULT_TAX_LINE`, because the config may have changed since the row was stored.

The recommended `ai_fact_prices` and `ai_fact_kit_taxes` carry no escalation word at all (S5, QF-O1, §QF.8.2). So this matters mainly for rows written while older wordings were live. **A paraphrase is not caught:** "UCC fees are included", in the model's own words, still closes the follow-up (§QF.10.4).

Gate 6 itself (`R/lib/FollowUpPolicy.php:333-340`) is not changed. South Sudan passes `$ownOnly` false and builds today's bytes.

**The other scans need no change:**
- QuoteChase and OfferAudience read inbound rows only (`R/lib/QuoteChase.php:186-187`; `R/lib/OfferAudience.php:232-240`).
- The e-mail classifier reads the customer's own words (`R/lib/EmailIntentClassifier.php:90`, `:107`).
- `FollowUpPolicy:115` scans only the drafted follow-up.

**What stays.** Rows stored before the switch-on still carry the 5.18.107 block whole (§QF.10.4).

### QF.8 Settings

#### QF.8.1 New keys

All are in `tools/set_config.php`, Uganda only, and read every turn.

| Key | Default | Gates |
|---|---|---|
| `quote_fees_enabled` | **off** | Recognising the catalogue's fees outside the block: the AI's FEES list and guard sums (§QF.4.5, §QF.7.1); the staff summary's monthly fees and active-plan rule (§QF.5.2-§QF.5.3); the website feed's inactive-plan filter (§QF.5.6); `KitTaxNote::FEE_NOTE` for an unset kit-tax key (§QF.8.2). While it is on, the 5.18.107 layout refuses (§QF.3.8) |
| `connection_quote_full_enabled` | **off** | The block's new layout (§QF.3), the website variant, the `cq` and `lead_ask` records, the YES and payment checks (§QF.6), the prompt wording (§QF.7.2), the metadata stored as an array with `own_len`, and the follow-up's own-words scan (§QF.7.3). **Needs** `connection_quote_enabled` and `quote_fees_enabled` on, with their own prerequisites (docs/76 §D.7) |
| `connection_quote_yes_hours` | 72 | §QF.6.3 condition 4. Whole hours, 1 to 168; any other value reads as 72 |
| `connection_quote_yes_reply` | the §QF.6.6 text | The answer to a YES that states an option. A digit or an escalation word in it makes it fall back to the default |
| `connection_quote_yes_reply_unsure` | the §QF.6.6 text | The answer to a YES that states no option. The same two rules |

**The two switches move together, in order.**
- `set_config` refuses to turn `connection_quote_full_enabled` on while `quote_fees_enabled` is off.
- It refuses to turn `quote_fees_enabled` off while `connection_quote_full_enabled` is on.
- So switching on is fees, then full; switching off is full, then fees.
- `set_config` also refuses a YES-reply value that `scanForEscalation` matches (§QF.6.6).
- If the config is edited by other means, the runtime treats "full on, fees off" as a fee refusal (§QF.3.6), never as the 5.18.107 layout.

**Turning a switch off reverses what it gates**, with two exceptions:
- records already made stay;
- the pair has the one order above.

A `cq` row recorded while `connection_quote_full_enabled` was on is not acted on after the switch goes off, because the switch is re-read at YES time (condition 1).

#### QF.8.2 Keys and Knowledge Base rows to reword — only in the switch-on step (R6)

The owner sets the keys with `tools/set_config.php`, and edits the two rows on the AI Knowledge Base screen. None may hold a figure. The live values are not reproduced here: each is named by its key, with the recommended wording.

**QF-O1 (owner, 10 Dec): the Regulatory Fee is the UCC registration fee.** It settles the wording:
- The block's tax line stays `QuoteTaxLine::TEXT`. It is true there, because the fee line is printed beside it (§QF.3.3).
- No fact that the model repeats names "UCC" or any other word on `EmailReplyPolicy::ESCALATION_WORDS` (`R/lib/EmailReplyPolicy.php:111-117`; S5). Checked with the released `scanForEscalation`: "Regulatory" is not the whole word "regulator".
- Nothing outside the block may say that a kit price contains the fee.

| Key or row | Today | Recommended |
|---|---|---|
| `connection_quote_tax_line` | Read by the 5.18.107 layout only. Its built-in default says the UCC fee is in the kit price (`R/lib/ConnectionQuote.php:40`); since QF-O1, that is known to be false | **No change.** The full layout does not read it, and the 5.18.107 layout refuses while `quote_fees_enabled` is on (§QF.3.8) |
| `ai_fact_kit_taxes` | The operator's own wording, appended under any kit price (`R/lib/KitTaxNote.php:30-40`). The built-in default credits the UCC registration fee to the kit (`:30-31`); since QF-O1, that is known to be false | **In the switch-on step:** "The kit price includes URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price; its amount is in our price list." See the notes below the table |
| `ai_fact_prices` | The PRICES fact (`R/lib/DishNetAiBrain.php:1012-1016`), which the prompt offers as "a stated fact you may repeat". docs/42 §11 records the live value, set on 27 Sep, as naming the UCC charges | **In the switch-on step:** "All our prices include all taxes. Every kit we sell carries a one-time Regulatory Fee, the kit's registration fee, and its plan carries monthly Support Charges; their amounts are in the price list." See the notes below the table |
| `connection_quote_closing` | Read by the 5.18.107 layout only | No change. The full layout does not read it: its closing is a constant (§QF.3.3) |
| `connection_quote_transport` | Read by both layouts | No change (QF-O7: recommended default, not changed by the owner, 10 Dec) |
| Knowledge Base row TBC_REGULATORY | A "to be confirmed" row titled "regulatory, licensing or legality questions" (`R/tools/knowledge_seed.json:86-88`). It sends every regulatory question to a person, a question about the Regulatory Fee included | **In the switch-on step:** narrow its title to "licensing or legality questions — not the Regulatory Fee, the kit's one-time registration fee, which is in the price list". Licensing and legality questions still go to a person |
| Knowledge Base row TOTAL_TO_GET_CONNECTED | Leaves "a regulatory or UCC charge" to be confirmed, and says not to assume the prices include tax (`:199-203`). Both contradict the block | **In the switch-on step:** answer — "Never answer this with the kit price alone. Give it as a list — the kit, the installation, the one-time Regulatory Fee and any other one-time charge in the live catalogue — then a clearly labelled TOTAL TO GET CONNECTED, then the monthly amount separately: the plan plus the monthly Support Charges when the customer buys a kit (with their own kit, a colleague confirms the monthly charges), never folded into the total. A charge that belongs on the list but has no price in the catalogue is named as still to be confirmed, never left out. Our prices include all taxes; never calculate a tax or state a rate." Its WhatsApp answer gains a "• Regulatory Fee — [from catalogue]" line before the total, and its last line reads "Then [plan] plus Support Charges per month when you buy a kit; with your own kit, a colleague confirms the monthly charges." (QF-O11) Placeholders only, no figure |

**Notes on `ai_fact_kit_taxes`:**
- **No "UCC" and no escalation word** (S5). The model may repeat the note, which comes back as history.
- **No digit.**
- **It never claims the fee is inside the kit price.** That claim is the defect that QF-O1 exposes.
- **Under `quote_fees_enabled`, an unset key reads this text** as a new constant, `KitTaxNote::FEE_NOTE`, never `DEFAULT_NOTE`. So the false default cannot come back after the switch-on.
- **In a block turn the note is still suppressed.** `KitTaxNote`'s own-words check (`UCC` and `tax`, `:82-84`) still suppresses it, because the block's tax line holds both words.
- **Off the switch, nothing changes.** `DEFAULT_NOTE` is unchanged.

**Notes on `ai_fact_prices`:**
- **It lets the model name a fee it has no price for** (§QF.3.6).
- **No "UCC" and no other escalation word** (S5), so a model that repeats it never closes a follow-up.
- **"Every kit … its plan"** is true of both kits (D1, QF-O2).
- **QF59 pins it.**

- **Why not now (R6).**
  - The live 5.18.107 block prints no fee line, and its totals leave out the Regulatory Fee.
  - `QuoteTaxLine::TEXT` under those totals would tell the customer that all charges are already in them. The recommended price fact and Knowledge Base rows would name a fee that the live block's total leaves out.
  - No assistant setting changes before the release.
  - The live kit-tax wording and the 5.18.107 tax line are known to be false since QF-O1. That is a pre-existing defect, ending at the switch-on (§QF.10.4). QF-O10 ships it as soon as possible.
- **Keep a copy.** Before the switch-on step, the owner keeps a copy on the server, never in chat, so the switch-off step can restore them:
  - the two current texts;
  - the two Knowledge Base rows' current title and answers.

  N-QF6 records each setting as length and sha256.
- **Digits.** `tools/set_config.php` warns on any digit in `ai_fact_prices` and `ai_fact_kit_taxes` (`:597-600`). None of the recommended wordings has one.
- **The Knowledge Base rows are not changed by the release.** The seeder never overwrites an edited row (`R/lib/KnowledgeSeeder.php:60-73`), and the seed file is not edited here. Whether the live rows are the seeded ones: UNVERIFIED. The owner edits them on the screen in the switch-on session. All four recommended texts scan clean (QF59).
- **The September promise.** `ai_fact_kit_taxes` no longer keeps "UCC". The 27 Sep wording promised the UCC registration fee inside the kit price (docs/42). QF-O1, with D1's separate fee line, makes that promise false. The follow-up scan still strips the old texts from rows written while they were live (§QF.7.3).

### QF.9 The owner's actions, in order

**The rule (R6).** No switch, no assistant setting and no Knowledge Base row changes before the release.
- Before the release the owner only reads, and corrects uCRM data the owner already owns: plan, kit, installation and mount prices, twin plans, and, only through the operation step 2 designs and reviews, the plan prices and anything it sets on existing services.
- **The live assistant reads that data within 60 seconds, as it reads every price, so its figures change.** The live 5.18.107 block computes One-time as kit + installation + mount, and its total as One-time + plan (`R/lib/ConnectionQuote.php:164-166`), with neither fee.
  - **After steps 2, 3 and 4,** at the 10 Dec staff quotation's prices, the live block reads:
    - One-time 2,321,000 (1,744,000 + 200,000 + 377,000);
    - First month 285,185, "then the same";
    - Total 2,606,185.

    The true figures are 2,758,036, 335,185 and 3,093,221. So it understates One-time by 437,036 (the Regulatory Fee), every monthly figure by 50,000 (Support Charges), and the Total by 487,036.
  - **Until the switch-on, the staff summary is unchanged,** because its fix sits under `quote_fees_enabled`. At the same prices it reads:
    - One-time 2,808,036, with Support Charges counted there (D2);
    - First month 285,185, then 285,185 once steps 2 and 3 are done;
    - Total 3,093,221.

    **So the later staff summary reads 487,036 higher than the live AI block on One-time and on Total, and the same on every monthly figure.** Both leave the 50,000 monthly Support Charges out of "then".
  - **Before step 4**, the kit product may still hold the 26 Nov reading of 3,200,000, and the installation 150,000 (`docs/76:2126`). The live block's Standard one-time is then 3,727,000:
    - 968,964 above the true 2,758,036;
    - 918,964 above the staff summary's 2,808,036.

    Whether the products still hold those prices: UNVERIFIED (N-QF3). Before step 2, the block's monthly figure is whichever plan price the live assistant reads (UNVERIFIED, §QF.2.3 item 4).
  - The switch-on no longer waits on an owner question (QF-O2, QF-O3 decided). This period lasts until the release and the switch-on, which ship as soon as possible (QF-O10).
  - **The owner chooses** whether to do steps 2 and 4 now, which D3 allows, or in the switch-on session, just before sub-step 3 (QF-O10). Step 2 always comes after step 1's readings and its own review.
- Each step has its check. Send the **log file**, not the terminal.

**Before the release:**

0. **The readings (§QF.10.3, N-QF1 to N-QF12).** Read-only. N-QF1 first: whether the two fee products already exist, and how they are set up.
1. **The plan readings, before anything about plan prices is decided (QF-O9, owner, 10 Dec: existing customers keep their current price).** Read-only. Nothing in uCRM changes in this step.
   - **Why the facts come first.** Which price the Residential plans carry today is UNVERIFIED, and the record points both ways:
     - the 26 Nov reading had the active plans at 329,000 and 249,000 (`docs/76:2126`), and the 10 Dec staff summary printed "then 329,000";
     - the 1 Dec record says the plans "most likely already carry the same prices" as products 6 and 7, 285,185 and 203,704 (`docs/07-change-control.md:17391-17395`);
     - neither settles it. The 10 Dec "then 329,000" may come from an **inactive** plan of the same name, because `whQuotePlans` reads every plan and the last match wins (`R/webhook.php:370-376`). And "none refused as `price_differs`" proves nothing either way (§QF.2.3 item 4).

     So a fixed recipe written before the readings could keep a price that has already changed, or keep customers sold at D3's price since 23 Nov at the old one.
   - **a. N-QF2:** every Residential and Residential Lite plan, active and inactive, by id: active or not, its 1-month price, and its taxable flag and tax keys (§QF.10.3).
   - **b. N-QF10:** per plan id, inactive plans included, the services that are not ended, in groups by billing status and by start before or on/after 23 Nov (D3). For each group: what the last and the next recurring invoices bill **for that plan line**, and the Support Charges, discount and tax rows on the same invoices (§QF.10.3).
     - Counts and amounts only: no client name, number or e-mail.
     - Whether a service carries a price of its own is counted only if the field can be read with a control. Otherwise the reading reports it as **NOT READABLE**, and never guesses a field.
   - **c. What the readings can show, and what each means for QF-O9.** This is not a decision; step 2 starts from it:
     - **The active plan still at 329,000 / 249,000, and existing invoices bill that.** Lowering the plan would change those invoices, unless each of those services keeps its own price.
     - **The active plan already at 285,185 / 203,704, and existing invoices already bill it.** D3 has already reached those customers. The owner is told plainly, with counts and the invoice month it began, and decides what QF-O9 means for them: leave today's bill, or restore a previous price per service, by hand in uCRM. Any restore is the owner's own act, never a tool from us.
     - **Services on an inactive plan still at the old price.** They keep it as long as that plan is never repriced (step 3 renames or deletes, and never reprices).
     - **Services started on or after 23 Nov.** Their quotation carried D3's plan price. They are a separate group for the owner, and are never kept at the old price by default.
   - **Never a bulk tool from us that writes uCRM.** No script in this repository changes a service, a plan or an invoice.
2. **The plan-price operation: designed from step 1's facts as its own short step, and reviewed before anything in uCRM changes.** D3's prices are "Residential (up to 350 Mbps)" 285,185 and "Starlink Residential Lite ( up to 100 Mbps)" 203,704. The operation is not written here as a recipe, because which case of step 1 c applies is known only from the readings. Its design is sent for review with the step-1 log, and must hold all of these:
   - **What it changes, and for whom.** Which plan prices change, and to what. Which groups from step 1 c it protects, and how.
     - A protected service keeps the plan line's own price for its billing period, as uCRM shows it before any discount, Support Charges or tax. Never an amount taken from an invoice total.
     - A service started on or after 23 Nov is never kept at the old price without the owner's explicit say.
     - Where step 1 shows a plan already at D3's price, this step changes nothing for that plan; the owner's decision from step 1 c applies.
   - **That the protection holds before any customer's plan changes.** If it relies on a service's own price, the field is identified first, and shown to work on something no customer is billed on, such as the owner's own test service on a throwaway plan. If that cannot be shown, the plan change waits and the owner decides again.
   - **A before/after check.** A few services, named by id in the owner's own notes, never in chat or the log, one from each group step 1 found (a discounted one included, if any). Their upcoming invoices are noted line for line, every line and any tax row, before the change, and read again straight after it, in the same sitting, before uCRM's next recurring-invoice run.
   - **An explicit undo.** If any upcoming invoice moves that should not, put the plan's previous 1-month price back at once, confirm the same invoices read as before, and report. Nothing else is tried in that sitting.
   - **The rules that stay:**
     - keep products 6 and 7 at the plans' prices. The staff forms refuse a pair whose prices differ (`R/lib/UcrmQuoteLines.php:402-407`);
     - do **not** rename the plan to product 7's spelling. Part Q matches the plan's exact name (`R/assets/shop/catalogue.json:251`);
     - every change is the owner's own act in uCRM's screen.
   - **Check afterwards:** `scripts/dnb-ai-check.sh` (report) shows both plans at the prices set, under PLANS, and step 1's readings are run again.
   - **The release and the switch-on do not depend on this step.** The AI quotation's Monthly and the staff summary's "then" read the same active plan (§QF.3.2, §QF.5.3).
     - **If the switch-on comes first,** while a plan still carries an old price, the customer sees that old price on both sides, plus Support Charges: the AI's Monthly and First month, and the staff summary's "then". The two agree with each other; they disagree only with D3.
     - A staff quotation whose plan line was typed at D3's price shows that line's price in its First month, as for any price typed on a quote (§QF.10.4).
     - **Recommended: do this step before the switch-on.**
3. **No twin plans.**
   - List every service plan, active **and inactive**.
   - There must be exactly one per name, ignoring case, spaces, punctuation and the word "Starlink". That is the summary's rule (`R/lib/PublicPriceFeed.php:120-125`).
   - **An inactive twin that no service uses:** delete it. N-QF10 counts services by plan id, the inactive plan included.
   - **An inactive twin that services still use:** rename it to a clearly different name. The website still lists it until the release's plan filter is on, because `public_price_exclude` has no writer (§QF.5.6).
   - **Check, before the release:**
     - N-QF2 reads one plan per key.
     - The public price feed (`public.php?page=prices`, `R/public.php:791-793`) lists one plan per residential name.
     - Any plan still at the stale price carries the new, clearly different name.
     - A renamed twin still in use **is** on the feed at its old price. `PublicPriceFeed::build` publishes every plan with a name and a price, active or not (`R/lib/PublicPriceFeed.php:27-39`, read at `R/prices.php:61-65`). That is expected on this branch, not a failure.
   - **Check, after the switch-on:** the feed lists no inactive plan (QF28; switch-on sub-step 5).
4. **The kit, installation and mount prices actually sold.**
   - The 10 Dec staff quotation shows the Standard kit at 1,744,000 and the installation at 200,000. The 26 Nov reading had 3,200,000 and 150,000 (`docs/76:2126`).
   - Whether uCRM changed, or the prices were typed onto that one quotation: UNVERIFIED.
   - Set the products to the prices sold: the Standard kit, the Mini kit, both pivot mounts, and the installation product that the uCRM catalogue's `install` record names. The Mini prices are read from uCRM by N-QF3 and confirmed as sold (QF-O2, step 10).
   - The live block's figures change with them (the rule above); the owner chooses when (QF-O10).
   - **Never type a different price on a quote** for the same items. The AI quotes uCRM's prices.
   - **Check:** the report's HARDWARE and ACCESSORIES lines.
5. **The two fee products: read, do not change.**
   - **If N-QF1 finds both** (likely, because the 10 Dec staff quotation used them as PRODUCT lines), each must pass all of these:
     - exactly one product with that exact name;
     - a whole-number, positive price;
     - **not taxable;**
     - **no tax** (`taxId` empty);
     - **the invoice label empty, or the same as the name** (by `nameKey`).

     These are the staff forms' every-line rule (§QF.4.5). The 10 Dec PDF printed the template's no-taxes clause ("… Nothing is added on top"), so no tax was applied to its fee lines. Whether the products are flagged taxable is still read here.
     - The unit text is read too. A unit that disagrees with the catalogue is reported (QF-CK2), and it is not a stop.
     - **A failure is corrected by the owner in uCRM, never by a release.** The build and the switch-on wait for it.
     - **If N-QF10 shows existing invoices carry a Support Charges line,** a correction of that product gets the same before/after check of services named by id as step 2, with its undo: the product's previous setting put back.
     - **Record the pre-existing defect.** The live assistant lists both fees under HARDWARE as "one-time" today. When the block is not offered, it may add Support Charges into the connection total (§QF.2.3 item 3).
     - **The safe interim step: none without a release.** No 5.18.107 setting removes a product from the assistant's list. Each step that does exist breaks a rule:
       - a settings sentence changes the live assistant (R6), and would only contradict the HARDWARE label at prompt level;
       - deleting or renaming the products breaks the staff quotations that use them.

       The remedy is the release and the switch-on step, as soon as possible (QF-O10).
   - **If N-QF1 finds neither:** do **not** create them before the release. Created now, they would become HARDWARE "one-time" items in the live assistant until the switch (§QF.2.3 item 3). They are created in the switch-on step.
   - **If N-QF1 finds only one, a near spelling or a duplicate:** report it. The build waits for the owner's correction (§QF.4.1).
6. **The uCRM PDF's clause 2** (QF-O7: recommended default, not changed by the owner, 10 Dec). The 10 Dec PDF still prints "… UCC charges are already in them. Nothing is added on top." The repository's template has the same sentence (`R/ucrm_pdf_templates/quotation_uganda/template.html.twig:273`).
   - O7 left that sentence for the owner to edit in uCRM (docs/76:2016-2018), and the AI block says transport is charged extra.
   - Keep "Transport is charged extra." in the AI block, and remove "Nothing is added on top." in uCRM's own template.
   - "UCC charges are already in them" stays for a kit quotation that prints the Regulatory Fee line, which is the UCC registration fee (QF-O1). On a kit quotation without that line the sentence is false (§QF.10.4).
   - **Check:** a test quotation's PDF.
7. **Never rename the six exact names, nor the two fee names.** The six are "Starlink Standard Kit", "Starlink Mini Kit", "Pivot Mount | Standard 4 and 4 X, Enterprise", "Pivot Mount | Mini", "Residential (up to 350 Mbps)" and "Starlink Residential Lite ( up to 100 Mbps)". A rename refuses both options, until a release edits `catalogue.json`.
8. **The read-only check.** Run `scripts/dnb-ai-check.sh`, then `scripts/dnb-ai-check.sh --ask`.
   - Before 5.18.108, ask mode says whether Part Q's 5.18.107 block builds (`scripts/lib/ai_check.php:416-421`).
   - After 5.18.108, it also says whether the full layout builds, and why not (QF-CK1), and reports the standard records (QF-CK3).
9. **QF-O3 is decided (owner, 10 Dec): uCRM already bills Support Charges every month.** Nothing is waited on.
   - **One confirming check stays, in the switch-on step** (sub-step 2b).
     - The AI block, the FEES list, the guard and the staff summary's "then" all take the amount from the Support Charges **product**.
     - A recurring charge on a service has its own amount, set elsewhere, and no code reads it (grep of R/, 10 Dec).
     - If the two differ, the quotation promises one monthly figure and uCRM bills another. That is the R7 failure in another form.
   - **Before the release, read-only (N-QF10):** how existing customers' recurring invoices carry Support Charges, as counts per amount on their last and next invoices, and by which mechanism: a recurring charge on the service, a separate service, the product added by hand, or another the owner names. A mechanism the reading cannot see is reported as NOT READABLE, and the owner names it.
10. **QF-O2 is decided (owner, 10 Dec): a Mini connection carries the same Support Charges, UGX 50,000 every month.** One fee product serves both kits (§QF.4.1).
    - **What remains:** N-QF3 reads the Mini kit's and the Mini pivot mount's prices, and step 4 sets the two products to the prices as sold.
    - **Check:** a Mini test uCRM quotation, compared with N-QF1 and N-QF3.
    - **Why the switch-on still waits for the prices.** O11 puts both options in every quotation, so from the switch-on every customer reads a Mini figure. A price not confirmed as sold would break "refuse rather than guess".

**After the deploy: one switch-on step** (doc 77 §K, a new step H4, after H0–H3). **No owner question gates it.** It runs only when all of these hold:
- step 1's readings have been taken (N-QF2, N-QF10). The plan-price operation of step 2 is **not** a condition: if the switch-on comes first, the customer reads the plan price uCRM holds, the same in the AI's Monthly and the staff summary's "then" (step 2). Doing step 2 first is recommended;
- the Mini kit and Mini mount products carry the prices as sold (N-QF3, steps 4 and 10). They are set in step 4 or, if the owner deferred step 4, in this session before sub-step 3;
- the fee products pass step 5's conditions, or are created inside this step.

In one session, in this order:
1. **Keep a copy** of the current `ai_fact_kit_taxes`, `ai_fact_prices` and the two Knowledge Base rows on the server (§QF.8.2).
2. **Only if the fee products do not exist yet:**
   - create "Regulatory Fee" (one-time) and "Support Charges" (unit "Monthly"), each exactly once. Give each the owner's price as a whole number, **not taxable, with no tax, and with the invoice label empty or equal to the name**;
   - then run N-QF1 and the report: one row each, at a whole price, passing all three of step 5's set-up conditions;
   - **record in the log** that this sub-step created them. Switching off needs to know (below).

   From here until sub-step 3, the live assistant lists them under HARDWARE. Keep this to minutes.

   **If the owner left step 4 for this session** (QF-O10), do it here, with its check, before sub-step 3. Step 2 may also be done here, before sub-step 3, but only as reviewed (step 2), with its before/after check and its undo.

   2b. **The monthly-billing check (QF-O3).**
   - One test client's upcoming recurring invoice must show Support Charges at the Support Charges product's price (N-QF1).
   - If it does not, stop. If sub-step 2 created the products, delete them. The switch-on waits until the two amounts agree.
   - **Which side may move.** Never an existing service's recurring Support Charges. Only the product moves, and only to the owner's decided UGX 50,000 (QF-O2), with step 2's before/after check where existing invoices draw on it (step 5). If existing customers are billed another amount, that is recorded for the owner under QF-O9 (§QF.10.5); it is not a 2b remedy.

   2c. **The standard quotation records (QF-CK3).** Run the report.
   - Every standard record in force that carries a Starlink kit must name both fee products, with Support Charges at the quantity of the record's plan line (§QF.5.2).
   - If a record lacks one, the owner adds it on the uCRM catalogue screen now, then runs QF-CK3 again until it is clean. Records are priced live, so no figure is typed.
   - This is done in this session, not before. Until the release, the 5.18.107 staff summary still counts Support Charges in One-time.
   - Run QF-CK3 again after any later edit to a standard record.
3. **Switch on:** `quote_fees_enabled` 1, then `connection_quote_full_enabled` 1. `set_config` refuses the other order (§QF.8.1).
4. **The wording:** `ai_fact_kit_taxes` and `ai_fact_prices`, then the two Knowledge Base rows, as §QF.8.2 recommends. Tax wording and these rows change only here, with the switches (R6).
5. **Checks:**
   - the report shows FEES, and no fee under HARDWARE; ask mode says the full layout builds; QF-CK3 is clean;
   - the report's PLANS lines are recorded in the log. If they are not D3's prices, the customer reads that price in the AI's Monthly and in the staff summary's "then" alike (step 2); that is recorded, not a stop;
   - a test uCRM quotation from staff shows Support Charges in "First month", and a "then" that includes it;
   - the public price feed lists no inactive plan (QF28);
   - **first chat:** from a non-staff number with no live quotation, in a chat no colleague has answered:
     - ask the price of getting connected → the block of §QF.3.4, with live figures, the lead-in and the payment lines;
     - reply "YES 1" → the fixed reply, "Needs Reply" in the Inbox, and the alert naming Option 1 and both fees;
     - reply "yes" again → the model answers (the hand-over ended the window);
   - **second chat, optional:** wait for Part H's "Hi" after the quotation, then reply "YES 2" → still handled (R3);
   - **third chat, optional:** the payment check.
     - After the quotation, ask a question that is not about payment, such as "How long does installation take?".
     - Then confirm in the Inbox that the chat is **not** in "Needs Reply". If it is, the model handed over and the check does not apply: use a new chat.
     - Then send "I have paid" → the fixed payment reply and the `:paid:` alert (S1, S2).
   - **fourth chat, optional:** the payment check after a hand-over.
     - After the quotation, ask "Where do I send the payment?". The sales role may hand billing questions over (`R/lib/DishNetAiBrain.php:1100-1102`).
     - If the Inbox then shows "Needs Reply", send "I have paid" → **the model** answers, and no `:paid:` alert is sent (S1).

**Switching off** is also one step, in reverse: `connection_quote_full_enabled` 0, then `quote_fees_enabled` 0, then restore the two texts and the two Knowledge Base rows from the copy.
- **What it leaves behind.**
  - With `quote_fees_enabled` off, `FeeProducts::split` returns the data unchanged. The live assistant again lists both fees under HARDWARE as "one-time".
  - When the block is not offered, the model is told to add "any other one-time charge in your data" into TOTAL TO GET CONNECTED (`R/lib/DishNetAiBrain.php:1042-1048`, `:1760-1766`).
  - The restored tax texts may still say the UCC fee is inside the kit price, beside a separate Regulatory Fee item. Since QF-O1, that is known to be false.
- **If switch-on sub-step 2 created the fee products** (its log says so) **and no uCRM quotation uses them yet:** delete both as part of switching off. The state before the switch-on is then restored.
- **Otherwise** (they existed before, or a quotation uses them): switching off brings back the pre-existing defect of §QF.9 step 5, and the owner is told so in the switch-off step. The remedy is a fix release and a new switch-on, as for the pre-existing case.
- Fee lines added to standard records in sub-step 2c stay. They are correct for staff quotations either way.

### QF.10 Tests, build order, production values, limits, questions

#### QF.10.1 Tests

Test files: `tests/quote_followup/QF_build.php`, `QF_summary.php`, `QF_yes.php`, `QF_web.php`, `QF_prompt.php` and `QF_followup.php`. The weakened copies go in `mutants_QF.php`. `L_south_sudan.php` is extended. Fixtures use invented phone numbers, names and transaction references, and no merchant id.

**Unit — the builder (`QF_build.php`):**
- QF01: the 10 Dec staff quotation's prices give exactly the §QF.3.4 Standard text, with the figures 2758036, 335185 and 3093221.
- QF02: the Mini option with symbolic prices: One-time = K + M + 637036, Monthly = Lite + 50000, Total = K + M + 687036 + Lite (K + M + 890740 at D3's Lite of 203,704).
- QF03: the line order, and "per month" on exactly the two monthly lines.
- QF04: `PAY_LEAD` comes first, then the payment lines, byte-equal to `PaymentOptions::quoteLines()`, with the merchant unset and set. `PAY_LEAD` holds no digit and no escalation word.
- QF05: the tax line is byte-equal to `QuoteTaxLine::TEXT`. With `connection_quote_tax_line` and `connection_quote_closing` set to sentinels, neither sentinel appears in the text.
- QF06: each §QF.3.6 case refuses both options, with a fee-refusal code that names no price.
  - The builder is fed the split's entries, never raw rows.
  - The entries: `missing`; `duplicate` (count 2, "matches 2 rows"); `unpriced`; `unfit` with each `why` (`taxable`, `tax_id`, `label`); and an `ok` entry whose `id` equals the kit's.
- QF07: a fee whose uCRM unit disagrees with its `period` changes nothing.
- QF08: with both switches off, the 5.18.107 bytes and figures.
- QF09: `quote_fees_enabled` off with the full switch on is a fee refusal. `quote_fees_enabled` on with the full switch off makes the 5.18.107 layout refuse.
- QF15: `build(…, 'web')` gives the website variant, and the default gives WhatsApp's. `figures()` returns each layout's figures from the options' `layout` alone.
- QF78 (QF-O2): the shipped catalogue names `regulatory-fee` and `support-charges` on **both** kits. The Mini block carries the Support Charges line, with Monthly = Lite + 50000.

**Unit — the catalogue (`QF_build.php`):**
- QF10: the shipped json loads with the shipped loader: two fees, and two kits naming both slugs.
- QF11: no fee among `accessoryNameKeys()`.
- QF12: the shop, the shop sync and network equipment ignore fees.
- QF13: `FeeProducts::split` does nothing off Uganda or with the switch off, and moves exactly the two rows when on.
- QF13b: each status:
  - no row → `missing`;
  - two matching rows → one `duplicate` entry with count 2, no id, and neither price carried;
  - one row with no usable price → `unpriced` with its id;
  - one usable row → `ok` with its price and id;
  - one usable row that is taxable, or has a `taxId`, or has an invoice label whose `nameKey` differs from the name → `unfit` with its `why` and id, and no price;
  - an invoice label equal to the name by `nameKey` → `ok`.

  No raw fee row, and no `_raw`, is left anywhere under `$data`.
- QF13c: each of the four callers applies the split: the worker, `web_chat.php`, `scripts/lib/ai_check.php` and `tools/ai_eval.php`.
- QF14: the 60-second cache file holds the unsplit rows.
- QF16: Q08 and `test_shop_part1.php` pass, re-pointed as §QF.4.6 says. `test_shop_part1.php:71-77` passes unchanged: `resolve()` neither shows nor counts a fee, so 19 items are still missing.
- QF17: `BrainContext::CONTRACT` lists the three fee leaves, `build()` carries them, and `ShopBotPayload` carries none.

**Unit — the staff summary (`QF_summary.php`),** driving `R/webhook.php`'s `quote.add` with a fake uCRM:
- QF20: the 10 Dec staff quotation's six lines, with the Support Charges product at 50,000 → One-time 2,758,036, First month 335,185, then 335,185, Total 3,093,221.
- QF21: the same with the switch off → today's bytes.
- QF22: an inactive twin at 329,000 → the active plan's price.
- QF23: two active twins, with Support Charges present → no "then" at all, and one log line. One-time and First month are still right.
- QF23b: a plan label that no service plan matches, plus Support Charges → no split, and the Total byte-equal to today.
- QF23c: a recognised plan with no usable price, plus Support Charges → no "then".
- QF23d: the Support Charges product missing, duplicated or unreadable → the split prints, with no "then".
- QF23e: the Support Charges quote line discounted → First month uses the line, and "then" uses the product's 50,000.
- QF23f: the Support Charges product taxable, or with an invoice label not keyed like its name → the split prints, with no "then".
- QF23g: a plan line and a Support Charges line with no one-time item → First month 335,185 (then 335,185 per month) and Total 335,185, with no One-time line. Switch off: today's bytes.
- QF24: Support Charges with quantity 3, beside a plan with quantity 3.
- QF24b: Support Charges with quantity 1 beside a plan for 3 months, and quantity 3 beside a plan for 1 → no split.
- QF25: uCRM cannot list plans → no split, as today.
- QF26: South Sudan bytes.
- QF27: each anchor of `R/tests/test_quote_summary.php` occurs exactly once, and that suite passes.

**The website feed (`QF_summary.php`):**
- QF28: under the switch on Uganda, an inactive plan is left out of the feed through both callers. Switch off, or on South Sudan: today's bytes.

**Unit — the prompt and the guard (`QF_prompt.php`):**
- QF30: the FEES list, its heading "charged with every kit" and the money-rule sentence appear only on Uganda with the switch on. An unconfirmed fee prints "to be confirmed", with no figure. The Support Charges line says "when the customer buys a kit" and leaves an own-kit customer to a colleague (QF-O11).
- QF30b: `KitTaxNote`.
  - Under `quote_fees_enabled` with `ai_fact_kit_taxes` unset, the note is `KitTaxNote::FEE_NOTE`. Under a reply that states only a bare kit price, the appended note:
    - says the Regulatory Fee comes on top of the kit price;
    - has no "UCC";
    - does not say the fee is "already in it".
  - In a block turn the note is still suppressed.
  - With the switch off, `DEFAULT_NOTE` as today.
- QF31: the WhatsApp QUOTATION paragraph, with its YES, payment and "how to pay" sentences, changes only with the full switch. The "how to pay" sentence ties paying to the confirmed quotation and holds no digit. CQM10's two anchored lines occur exactly once.
- QF31b: the website prompt (`$transport === 'web'`) under the full switch carries the website wording, with no YES, "already paid … colleague will check" or "how to pay" sentence. With the switch off, today's bytes.
- QF32: a test-only catalogue has **two** one-time fees.
  - The guard permits every block figure, the fee prices, every hardware sum + F, and (plan + Mf) × m.
  - It refuses a hardware sum + one of the two fees.
  - With an unconfirmed fee, no F or Mf sum is added.
- QF33: the root check reports the same list.
- QF34: `permittedPrices()` holds each fee price and Mf × 1 to 12, so a reply stating only a fee is "priced".

**End to end (`QF_yes.php`),** through the worker with the fake Evolution, in the release layer of doc 77 §L:
- QF40: a price question → the block is placed, and the reply row's `cq` is recorded, with names only.
  - The raw column, read through the real `ConversationService`, decodes to an object with `cq.yes`.
  - Control: a row stored in the old string form is still recognised.
- QF40b: the guard blocks the model's own text → `SAFE_FALLBACK`, and no `cq`.
- QF41: "YES 1" → the fixed reply with Option 1's names, `needs_human`, `wa.escalation`, the alert with the key `escalate:conv:<id>:yes:<row>` naming both fees, no holding line, no model call.
- QF41b: the same on a salesperson's own line → the owner alert on `…:yes:<row>:owner` and the central copy on `…:yes:<row>`, both sent.
- QF41c: "YES-1", "yes,2", "Yes1", "Yes 1️⃣", "*YES 2*" and "yes-mini" → Option 1, 2, 1, 1, 2 and the Mini option. "yes?" → the model.
- QF41d: burst and courtesy shapes.
  - A burst of "Yes" + "Yes 1" → Option 1.
  - A burst of "YES 1" + "YES 1" → Option 1, with one alert.
  - "Yes 1 thank you" and "Hello, yes 2" → Options 1 and 2.
  - A burst of "Yes 1" + "Yes 2" → the model.
- QF42: "yes" → option not stated.
- QF43: "yes 1 mini" → option not stated.
- QF44: a hand-over alert 10 minutes before → the YES alert still goes.
- QF45: a second "yes" → the model (the YES hand-over ended the window).
- QF46: a colleague's message after the quotation → the model.
- QF47: a voice "yes" → the model.
- QF48: past `connection_quote_yes_hours` → the model.
- QF49: a live quotation (Part K) → the model.
- QF50: a burst of "Yes" + "option 2" → one YES, for Option 2.
- QF51: a burst of "Yes" + a question → the model.
- QF52: conversation 0 → no record and no YES.
- QF53: an uncertain send → no record.
- QF54: the full switch turned off after the quotation → the model.
- QF55: the log lines hold no message text and no phone (asserted on the captured log).
- QF56: the YES hand-over does not stop a later uCRM quotation as `taken`.
- QF57: Part H's "Hi" is not scheduled after the YES reply.
- QF58: Part E's existing customer → Part E's reply, never the YES one.
- QF59: see `QF_followup.php`.
- QF64: quotation → Part H's "Hi" row (`source: price_hi`) → "YES 1" → handled, key `escalate:conv:<id>:yes:<cq row>`.
- QF64b: the same with `price_hi_text` "Hi, any questions?" → handled.
  - Likewise after a holding line (`{handover: true}`) whose text contains "?", where the window is otherwise still open.
  - Likewise after a flyer row whose caption contains "?".
  - Control: a model reply asking a question → the model.
- QF65: quotation → an enquiry follow-up row → "yes" → handled, option not stated.
- QF66: quotation → a model reply whose own words ask a question → "yes" → the model; then "YES 1" → handled.
- QF66b: quotation → a later model turn with Part N's question appended (count reached, lead present, the row's `lead_ask: true`).
  - "Sure" → the model, with no `:yes:` alert. Then "YES 1" → handled.
  - Control: the same turn without the question → "Sure" is handled as a YES, option not stated.
  - Control: a row in the old string form that ends with the configured `lead_ask_text` → "Sure" → the model.
- QF67: a quotation whose own model text asks a question → "yes" → the model.
- QF68: a hand-over between the quotation and the YES → the model.
- QF69: the number becomes a uCRM client between the quotation and the YES → handled.
- QF70: the YES turn on the three other send paths.
  - Opt-out-suppressed, uncertain, and refused by the send policy for a non-silent reason → `escalateYes` with the YES key and the combined reason, no holding line.
  - A silent policy reason → the log line and one `notify` on the YES key, no hand-over.
  - The same three for a payment turn, on the `:paid:` key.
  - W:270's anchored line is byte for byte (`test_pilot_safety.php` passes).
- QF71: with the fixture at Part N's count (`lead_ask_after`) and §G.2's predicates holding, the YES message creates the number-only lead and queues `crm.lead.sync`. Control: one message below the count, a YES creates no lead.
- QF72: "I have paid" after the quotation:
  - in the window, before any hand-over → the fixed payment reply, the key `escalate:conv:<id>:paid:<row>`, no model call;
  - an ID-shaped token alone (invented, e.g. "AB12345678") → the same;
  - after a YES hand-over, the conversation still `needs_human` → **the model** (S1), no `:paid:` alert; the chat stays in "Needs Reply";
  - a second claim after the first payment hand-over → the model;
  - after a colleague's message, after a uCRM quotation sent later than the AI's, or past the window → the model.
- QF72b: a quotation turn that hands over (`<<ESCALATE>>`, and separately `<<QUOTE>>`).
  - No `cq` is recorded. "YES 1" and "I have paid" next → the model.
  - Control: a `wa.escalation` event in the quotation row's own second ends the window (condition 6, `>=`).
- QF73: a fee refusal at offer time with the full switch on:
  - a price question gets `COLLEAGUE_LINE`, `needs_human` and the hand-over alert, never the model's own list;
  - one `connection_quote:fee_refused:<code>` alert is sent, and none for the same code again within the day.
- QF74: `R/tests/test_handover_message.php` and `R/tests/voice_ack/F_reply.php` still pass.
- QF74b: each anchor that the new code sits beside occurs exactly once, and its harness runs clean, each weakened copy applying and being caught:
  - `test_handover_message.php`'s `if (!empty($ai['escalate']))`;
  - XM3, XM4, XM5 and XM7 in `mutants_FX.php`. XM7's anchor occurs exactly once: the new opt-out block logs its own line;
  - CQM10 and CQM31 in `mutants_Q.php`;
  - `R/tests/test_sales_numbers.php:1590-1592`'s two-line anchor in `R/lib/AlertService.php`, and that suite passes.
- QF76: R3's end event (S3), with the switch for Part K on and off:
  - an AI quotation, then a uCRM quotation sent without a hand-over, set paid → "yes" and "I have paid" each → the model;
  - the same with that uCRM quotation declined, and with it past `valid_until` → the model;
  - the same with the uCRM quotation only in the 48-hour lag rows, not yet derived → the model;
  - `sentAfter` throwing → "no", the model;
  - control: a uCRM quotation sent **before** the AI's does not end the window; the AI's own quotation row is not read as a uCRM quotation.
- QF77: `PaymentClaim::match` (S2), unit cases. **Each of these is null:**
  - "Is payment made before installation?", "Where do I send the proof of payment?", "Is the payment done through Airtel?", "Once I have deposited the money, when do you install?";
  - "have you received my payment", "paid to which number", "I have paid?", "Can I pay later? I have paid for the kit elsewhere";
  - "I have not paid yet", "I will pay tomorrow", "did you receive the money I sent", "payment is done";
  - "I haven't paid", refused by the negation rule (item 3), not only by the forms;
  - a message of more than 80 characters that contains "i have paid";
  - a digits-only token, such as an invented phone number;
  - the amount-shaped tokens "UGX2758036", "Shs335185" and "2x377000", the suffix forms "335185shs", "2758036UGX" and "50000ugx", and a one-letter token such as "A12345678".

  **Each of these matches:**
  - as `phrase`: "I have paid", "paid", "Already paid", "I've paid", "I’ve paid" (curly apostrophe), "We've paid", "we have paid", "I sent the money via Airtel", "Payment done", "Hello, I have paid, thank you", "I have paid, ref AB12345678" and "I have paid, ref MP210.1234X";
  - as `txn_id`: "AB12345678" alone.

  A separate assertion pins the classifier statement of §QF.6.11: the released `EmailIntentClassifier::classify` returns `payment_claim` for the first three questions and `schedule_request` for the fourth.
- QF75: `set_config` refuses three things: an escalation word in either YES reply, turning the full switch on with fees off, and turning fees off with the full switch on. A stored YES reply with an escalation word falls back to the default.

**The follow-up scan (`QF_followup.php`):**
- QF59: a thread holds the full block (with "UCC charges") and a YES reply, with the full switch on.
  - `FollowUpPolicy::gate` leaves the follow-up open, and the doctor gives the same verdict. Both build the text through `threadText(…, $config)`.
  - Control: the customer's own "I will report you to UCC" closes it.
  - Control: with the switch off, today's bytes and today's verdict.
  - These each scan clean (S5, QF-O1):
    - the two YES defaults and the payment reply;
    - the recommended `ai_fact_prices` and `ai_fact_kit_taxes` of §QF.8.2;
    - the two recommended Knowledge Base texts of §QF.8.2;
    - the two reworded `tools/set_config.php` help strings for `ai_fact_prices` and `ai_fact_kit_taxes` (M-QF4).
  - An assistant row whose own words repeat the configured PRICES fact, or the configured kit-tax note, word for word → the follow-up stays open, and the doctor gives the same verdict.
  - The same for a repeat of `KitTaxNote::DEFAULT_NOTE` with the key since changed.
  - Control: a paraphrase in the model's own words ("UCC fees are included") still closes it, as §QF.10.4 records.

**The website (`QF_web.php`):**
- QF60: the full block, with no lead-in and no payment lines, ending with `WEB_CLOSING`.
- QF61: a refusal at reply time gives `WEB_LINE`.
- QF62: a fee refusal at offer time keeps the flag, and gives `WEB_LINE` and an escalation. CQM31's anchored line occurs exactly once.

**The read-only check:**
- QF-CK1: ask mode reports whether the full layout builds, with the refusal's reason.
- QF-CK2: it reports a fee whose unit disagrees with its period.
- QF-CK3: it reports each standard quotation record in force that carries a Starlink kit and does not satisfy all three of these:
  - it carries the catalogue pairing's products;
  - it names both fee products;
  - Support Charges sits at the quantity of its plan line.

  It is a switch-on condition (§QF.9 sub-step 2c).

**Weakened copies (`mutants_QF.php`).** Each must be caught by the cases named:

| Copy | What it breaks | Caught by |
|---|---|---|
| MQF1 | Support Charges counted in One-time in the block | QF01, QF02 |
| MQF2 | the Regulatory Fee left out of One-time | QF01 |
| MQF3 | First month = plan only | QF01 |
| MQF4 | a missing fee printed as "to be confirmed" instead of a refusal | QF06 |
| MQF5 | `split()` marks two matching fee rows `ok`, taking the first row's price and id | QF06, QF13b |
| MQF6 | `ShopCatalogue::load` maps `fee` to `accessory` | QF10, QF11 |
| MQF7 | the split done inside `getProducts`, before the cache | QF14 |
| MQF8 | the staff summary recognising monthly by the uCRM unit, not the catalogue | QF07, QF20 (unit "Monhtly") |
| MQF9 | the monthly fee's quantity added to `$planQtys` | QF24 |
| MQF10 | the inactive twin still wins | QF22 |
| MQF11 | the window kept open after a person's message | QF46 |
| MQF12 | the YES grammar matched by substring | QF51, and a "yes but…" case |
| MQF13 | the option guessed when two disagree | QF43 |
| MQF14 | the YES alert on the default key | QF44 |
| MQF15 | the YES turn calls the model | QF41 |
| MQF16 | the message text in the YES log line | QF55 |
| MQF17 | guard sums with part of F | QF32 |
| MQF18 | the website block with the YES closing | QF60 |
| MQF19 | the switch-off render not byte-equal | QF08, and the `mutants_Q.php` anchors |
| MQF20 | fees folded into Monthly with no recognised plan line | QF23b |
| MQF21 | a "then" made of the fee alone, or of the known parts | QF23, QF23c, QF23d |
| MQF22 | the fee's "then" taken from the quote line | QF23e |
| MQF23 | the worker keeps the `json_encode` string at W:394 | QF40 |
| MQF24 | the window ended by Part H's "Hi" | QF64 |
| MQF25 | a YES taken straight after a model question | QF66, QF67 |
| MQF26 | `cq` set from the marker's success, not the safe path | QF40b |
| MQF27 | the YES check placed before `captureContact()` | QF71 |
| MQF28 | the payment check dropped | QF72 |
| MQF29 | the follow-up scan reads the whole assistant body | QF59 |
| MQF30 | an offer-time fee refusal drops the flag | QF73, QF62 |
| MQF31 | one key for the owner and the central copy | QF41b |
| MQF32 | the `cq` reader limited to the current epoch | QF69 |
| MQF33 | the feed keeps an inactive plan | QF28 |
| MQF34 | the opt-out, uncertain or policy-refused path uses the generic `escalate()`, or a silent reason sends nothing | QF70 |
| MQF35 | the payment check ignores the hand-over: condition 6 not applied, or `escalated` treated as a pass | QF72 (after a YES hand-over → the model) |
| MQF36 | condition 3b dropped: a uCRM quotation only pauses the window | QF76 |
| MQF37 | the payment test reuses `HARD_SIGNALS['payment_claim']` by substring, without the question, length and negation filters | QF77 |
| MQF38 | the follow-up scan does not strip verbatim operator text from the own-words prefix | QF59 (the repeated PRICES fact) |
| MQF39 | condition 7 keys on the assistant role alone | QF64b |
| MQF40 | YES normalising removes punctuation instead of replacing it, and removes a keycap digit with the emoji | QF41c |
| MQF41 | YES normalising without the repeat collapse (burst lines and yes words) | QF41d |
| MQF42 | condition 7 ignores `lead_ask` (the `own_len` prefix alone) | QF66b |
| MQF43 | the split marks a taxable, taxed or mislabelled fee `ok`, or `whQuoteFees` uses its price | QF13b, QF06, QF23f |
| MQF44 | `cq` recorded on a turn that hands over, or condition 6 compared with a strict `>` | QF72b |
| MQF45 | the transaction-ID shape without the currency and multiplier refusal, at the start or at the end of the token | QF77 |
| MQF46 | the Mini kit without `support-charges` in its `fees` | QF78, QF02 |
| MQF47 | the website QUOTATION paragraph carries the WhatsApp YES and payment sentences | QF31b |
| MQF48 | payment normalising splits a reference token at "." or "-" | QF77 ("ref MP210.1234X") |
| MQF49 | under `quote_fees_enabled`, an unset kit-tax key still reads `DEFAULT_NOTE` | QF30b |
| MQF50 | the sent-path YES branch placed inside the anchored `if`, pushing today's call out of the 600-character window | QF74, QF74b |
| MQF51 | payment normalising replaces a straight apostrophe between letters with a space | QF77 ("I've paid", "I’ve paid", "We've paid") |
| MQF52 | the switch's split keeps the `$hwTotal > 0` gate | QF23g |

**The control on the controls:** each copy is run and must fail its named cases before the suite counts as green.

#### QF.10.2 Build order (no migration)

- **M-QF0:** read N-QF1 to N-QF12. The fee names in `catalogue.json` are pinned from N-QF1, or from D1/D2's labels when N-QF1 finds no products (§QF.4.1).
- **M-QF1:**
  - `catalogue.json` (both fee slugs on both kits, QF-O2), `ShopCatalogue::load()` and its helpers;
  - `FeeProducts::split`, with its statuses (`unfit` and the every-line rule included), and its four callers;
  - `BrainContext::CONTRACT`;
  - the other readers (§QF.4.6), the fee skip inside `ShopCatalogue::resolve()`, and the re-pointed Q08 and `test_shop_part1.php`.
- **M-QF2:** the staff summary (§QF.5), `whQuoteFees` with the same every-line rule, the anchors of `test_quote_summary.php`, and the feed's inactive-plan filter with its two callers.
- **M-QF3:**
  - the builder's full layout, `PAY_LEAD`, the `surface` parameter and the website variant, and `figures()`;
  - the 5.18.107 layout's refusal while fees are on;
  - the fee-refusal path at offer time, with its daily alert (§QF.3.6), and the website's flag on a new line after CQM31's anchor.
- **M-QF4:** the prompt (the WhatsApp and website wordings, CQM10's lines kept), the guard sums, and `KitTaxNote::FEE_NOTE`. Also the `tools/set_config.php` help strings for `ai_fact_prices` and `ai_fact_kit_taxes` (`:171-173`, `:183-185`). Today they recommend a sentence naming "UCC", an escalation word, and describe an unset kit-tax key as "the UCC registration fee" wording. For Uganda they are reworded to name no escalation word, to give §QF.8.2's recommended wordings, and to say that an unset kit-tax key under `quote_fees_enabled` reads `KitTaxNote::FEE_NOTE`. QF59 scans both. This comes **after doc 77's M1**, which creates `permittedPrices()`.
- **M-QF5:**
  - the metadata as an array, the `cq` record (none on a turn that hands over), and the `lead_ask` record;
  - the YES and payment checks, with the new normalising, `QuoteInPlay::sentAfter()` (condition 3b), and `PaymentClaim`;
  - `escalateYes()` on its four paths, placed beside the anchored lines, never inside them;
  - `refusedByPolicy()`'s optional `$yes`, and the optional keys on `Handover::escalate` and `AlertService::handover`.

  This comes after doc 77's Parts L and N, so the check sits after `captureContact()`, and the `lead_ask` writer sits where Part N appends its question.
- **M-QF6:** `own_len`, and `FollowUpPolicy::threadText()` with the config, the operator-text stripping, and its two callers (§QF.7.3).
- **M-QF7:** `scripts/lib/ai_check.php` (QF-CK1 to QF-CK3) and the readings sections.
- **Throughout:** the release layer (doc 77 §L) grows with each step. The settings keys and their refusals go into `tools/set_config.php`, beside Part Q's (`:147-157`).

#### QF.10.3 Production values to read before the build

These are added to `scripts/part-e-readings.sh` as sections N-QF1 to N-QF12. The readings are read-only and print only:
- counts, codes, product and plan names, and prices;
- a setting as set or absent, and a text as its length and sha256.

They never print a phone, a name, an e-mail or the merchant id.

- **N-QF1:** uCRM products whose `nameKey` equals "regulatory fee" or "support charges", or contains "regulatory", "support" or "ucc". For each:
  - id, exact name, price, and whether it is whole;
  - unit text;
  - taxable flag, and whether `taxId` is set;
  - whether the invoice label is empty, equal to the name by `nameKey`, or different.

  **First line: whether both fee products exist, and whether each passes step 5's set-up conditions** (R6, §QF.9 step 5).
- **N-QF2:** every service plan, active and inactive, whose `planKey` equals either residential plan's. For each: id, active or not, the 1-month price, and the taxable flag with every other key containing "tax" that the row returns, with its value or "absent" (the method of `R/tools/tax_probe.php`; a `taxId` on a service plan is UNVERIFIED and never assumed). This explains "then 329,000", and it is the first reading of §QF.9 step 1.
- **N-QF3:** the current prices of the kit, mount and installation products: both kits and both mounts, against the 10 Dec staff quotation and `docs/76:2126`.
  - For each: the taxable flag and whether `taxId` is set (§QF.10.4).
  - It feeds QF-O2's remaining part (the Mini prices as sold) and the live effect of §QF.9 step 4.
- **N-QF4:** the direct-mode `install` record in force and its product id, and that it is exactly one product row.
- **N-QF5:** the standard quotation records in force. For each:
  - its product ids and quantities;
  - whether it carries the Regulatory Fee product and the Support Charges product;
  - whether Support Charges sits at the plan line's quantity.

  The owner sees before the build whether the records need the edit of §QF.9 sub-step 2c.
- **N-QF6:** settings:
  - the `connection_quote_*` keys, `ai_fact_prices` and `ai_fact_kit_taxes`;
  - `public_price_exclude` (names only);
  - `pay_airtel_merchant` (set or absent only);
  - `quoted_no_prices_enabled`, `quote_tracking_enabled`, `ai_burst_merge_enabled`, `followup_enabled` and `shopbot_ai_url` (set or absent only). `quote_tracking_enabled` decides whether condition 3b sees a uCRM quotation older than 48 hours (§QF.10.4).
- **N-QF7:** uCRM quotations of the last 60 days that carry a Regulatory Fee or Support Charges line. Counts by unit text and by quantity, and how many carry a plan line with quantity above 1.
- **N-QF8:** over the last 14 days, the "connection quotation placed" and "refused" log lines. Counts only, refusals by reason.
- **N-QF9:** over the last 30 days, the customer messages that came within 72 h of a placed quotation and that the §QF.6.4 grammar would take, after its normalising. Counts only, to size the alerts.
- **N-QF10:** the services on each residential plan, **by plan id, inactive plans included** (QF-O9, §QF.9 steps 1–3). For each plan, the services that are not ended, in groups:
  - by billing status: billing (active or suspended), or not yet billing (any other status);
  - by start before 23 Nov (D3), or on or after it. The start or activation field is UNVERIFIED: the reading names the field it used, or reports the split as NOT READABLE.

  For each group:
  - what the last recurring invoice and the next (upcoming) one bill **for that plan line**: a count of services per amount, and per invoice month for the last one. Never the invoice total, and never `totalPrice`: the plugin's service reader takes `totalPrice ?? price` (`R/lib/UcrmCustomerDataGateway.php:61`), which every service has. An upcoming invoice uCRM does not expose is reported as NOT READABLE;
  - on the same invoices, counts of services with a discount line, with a Support Charges line (per amount), and with any tax row; and how Support Charges reaches them, as §QF.9 step 9 says;
  - how many carry a price of their own, **only if that field can be read with a control.** The reading names the field it counts (`hasIndividualPrice`, which `R/includes/api/api_crm_misc.php:1793` reads, is a candidate, UNVERIFIED for uCRM 4.5.33). It prints that field for one service known to carry its own price at exactly the plan's price and one known not to. If the two do not read differently, or no such pair exists, it reports **NOT READABLE** and counts nothing.

  Counts and amounts only: no name, number or e-mail. It is run in §QF.9 step 1, and again after step 2.
- **N-QF11:** enquiry follow-ups closed "escalated" in the last 30 days, split by whether the reason names "ucc". Counts only. It sizes the live effect of §QF.7.3.
- **N-QF12:** customer messages within 72 h of a placed quotation, counted in five groups. Counts only. It sizes the false positives before the switch-on (S2).
  - those `PaymentClaim::match` takes as a phrase;
  - those it takes as an ID-shaped token;
  - amount-shaped single tokens it refuses (a currency word at the start or the end, or an "x" multiplier);
  - those that contain an e-mail `payment_claim` phrase but fail the new test, split by whether they contain "?" or a question word;
  - other single tokens of letters and digits.

#### QF.10.4 Known limits

- **Pre-existing, live today (§QF.2.3):**
  - the 5.18.107 block's totals leave out the Regulatory Fee and Support Charges;
  - its default tax line, and `KitTaxNote`'s default, credit the UCC fee to the kit price. Since QF-O1 that is known to be false. R6 keeps the live wording until the switch-on step;
  - if the fee products exist, the assistant lists Support Charges under HARDWARE as "one-time", and may add it into the connection total when the block is not offered;
  - there is no safe interim step without a release (§QF.9 step 5). These defects end at the switch-on step, which ships as soon as possible (QF-O10);
  - the owner's price corrections before the switch-on leave the live block understating by exactly the two fees. Meanwhile the staff summary reads 487,036 higher on One-time and Total (§QF.9, the rule);
  - switching off brings the HARDWARE "one-time" listing back, unless the switch-on created the fee products and they are deleted (§QF.9, switching off).
- **No first-month discount in the AI block.** By construction, First month equals Monthly (D3). The staff summary still prints the quote line's figure, so a discount typed by staff shows only there.
- **The AI quotes uCRM's catalogue, and staff may type other prices on a quote.** The later staff summary can then differ from the AI's quotation. Prices may also change between the YES and the uCRM quotation.
- **A uCRM quotation made without the fee lines** carries a lower Total than the AI's: 487,036 lower at the 10 Dec staff quotation's prices. This holds whether it comes from a template or is made by hand, and no code compares the two.
  - QF-CK3 checks only the standard records, which are one-click fills that stay editable, never the quotation actually sent.
  - The YES and payment alerts remind the salesperson of both fees (§QF.6.7).
  - **Its tax sentence is then false.** The staff summary prints `QuoteTaxLine::TEXT` on every Uganda quotation, whatever lines it holds (`R/webhook.php:3064`), and the PDF's clause 2 says the UCC charges are already in the prices. Under QF-O1 that holds only beside the Regulatory Fee line. On a kit quotation without it, the later invoice adds the fee the sentence said was included.
- **The other staff layout** (`buildProformaMessage`) has no split, no payment lines and no YES. Which layout a customer gets is a race (§QF.2.1).
- **A YES to the staff summary has no handler,** as today. Only the AI's quotation gets one (D4).
- **An uncertain send records nothing.** A YES after it goes to the model.
- **A turn that hands over records no `cq`** (§QF.6.1). A YES after it goes to the model, and a person already holds the chat.
- **A YES counts only inside the window** (§QF.6.3), in English, typed. Everything else falls to the model's prompt-level rule (§QF.6.10).
- **The model's fallback for a YES the code misses** escalates on the generic key, with no option recorded. A hand-over in the 30 minutes before swallows its alert, and only the Inbox shows the YES (§QF.6.5).
- **Condition 3b sees a uCRM quotation only through the tracker, or for 48 hours through the lag rows** (§QF.6.3). It implements S3 as "sent on WhatsApp to this phone".
  - With `quote_tracking_enabled` off, a uCRM quotation sent more than 48 hours earlier no longer ends the window (N-QF6 reads the switch).
  - A quotation e-mailed only, sent to another contact's phone, or deferred is not seen at all.
  - So the alert reasons say "no uCRM quotation sent on WhatsApp to this number **is known** since", never that none exists. A salesperson may find one already made.
- **A "yes" to an automatic follow-up's or offer's own question** counts as a YES with the option not stated (§QF.6.5).
- **On a later turn, the model sees only the first 400 characters of the quotation** (W:642). Its fallback for "I'll take the mini" must work from that.
- **After an identity change,** the model's history drops the quotation (`R/lib/ConversationService.php:635-660`). The code check still handles a YES.
- **Paying before the uCRM quotation.**
  - The lead-in says to pay once the quotation is confirmed.
  - A clear payment claim inside the window, before any hand-over, is handed to a person (§QF.6.11). After a hand-over the person already handling the chat sees it in the Inbox, and the model answers with its prompt rule (S1).
  - A question about paying, or an amount alone, always goes to the model (S2).
  - A token shaped like a transaction ID, sent alone, counts as a claim (§QF.6.11). A pasted SMS, or a claim in other words, goes to the model, and a receipt photo goes the media path.
  - The AI's Total leaves out transport, and prices may change before the uCRM quotation.
- **The follow-up scan** reads only the model's own words, and only from rows stored after the switch-on. Older rows still carry the 5.18.107 block whole. Their "UCC" still closes a follow-up until they leave the last 60 messages (§QF.7.3).
- **A paraphrase still closes a follow-up.** The scan strips operator texts only when the model repeats them word for word (§QF.7.3). "UCC fees are included", in the model's own words, still closes the enquiry follow-up and Part S's reminder. N-QF11 sizes it.
- **The guard is not a completeness check.** It still permits today's fee-less hardware sums (docs/76 §P). So outside a quotation turn, a model-typed total that leaves out the fee can pass.
- **The kit, mount and installation rows' tax flags are not checked by code.** `ConnectionQuote::priceRows` reads no tax flag, in either layout. Only the fees get the every-line rule. N-QF3 reads the flags, and the owner corrects a taxable row in uCRM.
- **Nor are the residential service plans' tax flags.** The full layout prints the plan as its own "per month" line under "All prices include all taxes" (`R/lib/QuoteTaxLine.php:27`), where 5.18.107's default covered kit prices only (`R/lib/ConnectionQuote.php:40`). If a plan were taxable, the monthly invoice would exceed the quoted Monthly. N-QF2 reads each plan's taxable flag and tax keys; a taxable plan is reported, and the owner corrects it in uCRM. The last measurement, 26 Sep, found no tax rate in uCRM and `taxable` empty on all 5 plans (`docs/07-change-control.md:1338-1345`). It is re-read, never assumed.
- **One Support Charges product for both kits** (QF-O2). A later different charge for one kit is a catalogue edit reviewed with a release, together with the wordings that say "every kit" (§QF.4.1). It is never a price typed differently in uCRM.
- **Existing customers' prices (QF-O9)** are kept by an owner operation designed from the readings and reviewed (§QF.9 steps 1–2). No code checks it. N-QF10 and the before/after check of services named by id are the evidence. A change that should not happen shows only on an upcoming invoice, hence the undo. The own-price field, the start-date field and the Support Charges mechanism may read NOT READABLE; the operation's design then says what it relies on instead.
- **The external brain** (`shopbot_ai_url`) receives no FEES list (§QF.4.5).
- **The website and marketing wording are untouched:**
  - the kit cards' "including delivery, installation and the first month" (`dishnet-web-uganda/site/assets/js/prices.js:128`);
  - the order text "Total today: <kit price>" (`:434-440`);
  - the feed's "All prices VAT inclusive" (`R/lib/PublicPriceFeed.php:86`);
  - the marketing images' baked-in monthly figures (`dishnet-marketing/compare-story.html:41-63`);
  - **the website's monthly figures leave out Support Charges.**
    - Every plan card reads "<plan>/month", and every kit card "then internet from <cheapest plan>/month" (`dishnet-web-uganda/site/assets/js/prices.js:120-127`, `:138`).
    - The order text the website opens in WhatsApp reads "Total today: <kit> · then <plan>/month" (`:440`).
    - After the switch-on, the AI block and the staff summary give plan + Support Charges, so the two differ by exactly the support charge.
    - The order text is sent **into** the chat, where the guard permits customer-typed figures (F-6). So the model may repeat "<plan>/month" beside a block that says more.
    - Whether the website should show plan + Support Charges, or say "plus monthly support": QF-O12.
- **The website lists every plan uCRM returns** until the release's filter is on. The filter works only if uCRM returns the active flag (§QF.5.6).
- **Transport, against "delivery included" and "nothing added on top".** The block says transport is charged extra (O7, QF-O7). Three sources say otherwise:
  - the website says delivery is included;
  - so does the seeded row OBJECTION_CHEAPER_KIT (`R/tools/knowledge_seed.json:113-117`);
  - the uCRM PDF's clause 2 says nothing is added on top, until the owner removes that sentence (§QF.9 step 6).
- **The Knowledge Base's seeded rows.**
  - A release does not change them: the seeder never overwrites an edited row (`R/lib/KnowledgeSeeder.php:60-73`).
  - TBC_REGULATORY and TOTAL_TO_GET_CONNECTED contradict the block today. The owner rewords both in the switch-on step (§QF.8.2). Whether they are live: UNVERIFIED.
  - OBJECTION_CHEAPER_KIT is not reworded here (QF-O7: the website is fixed separately).
- **There are still five tax wordings,** though the two quotations now share one, and the facts the model repeats no longer credit the fee to the kit. The five:
  - `ConnectionQuote::DEFAULT_TAX_LINE`, with the switches off only;
  - `KitTaxNote::DEFAULT_NOTE`, with the key unset and `quote_fees_enabled` off only;
  - `PublicPriceFeed`'s `vat_note`;
  - the brain's TAX rule (`R/lib/DishNetAiBrain.php:1064-1068`);
  - `QuoteTaxLine::TEXT`.
- **The staff summary's 📧 line** is the first client contact's e-mail. It may belong to a different person than the phone the summary is sent to (§QF.2.2). Not changed here.
- **Unchanged guard limits** (docs/76 §P):
  - there is still no name↔price check outside the block;
  - figures the customer typed are still permitted (F-6);
  - the website chat still has no guard (F-5).
- **A customer with their own kit and a DishNet plan:** whether Support Charges applies is QF-O11, still open. Until then the FEES line leaves it to a colleague; the guard permits both monthly figures (§QF.4.5).
- **No code compares the billed support amount with the product.** The AI and the staff summary read the Support Charges product. Equality with what uCRM bills is an owner check, made in the switch-on step (§QF.9 sub-step 2b). Existing customers' recurring Support Charges is never the side that moves; N-QF10 reads it, and a product correction that existing invoices draw on gets step 2's before/after check and undo. uCRM's monthly billing itself is the owner's answer to QF-O3.
- **One kit per option.** A customer who wants two kits gets the per-kit block, and the salesperson quotes the rest.
- **The YES hand-over holds offers for 72 h** (`OfferAudience`, doc 77 §Y.2). This is intended: the customer is buying.

#### QF.10.5 Questions for the owner — answered 10 Dec, and what remains

**Decided by the owner, 10 Dec (binding):**

| | Question | Decision |
|---|---|---|
| **QF-O1** | Is the Regulatory Fee the UCC registration fee? | **Yes** (owner, 10 Dec). The block keeps `QuoteTaxLine::TEXT`, true beside the printed fee line (§QF.3.3). `ai_fact_kit_taxes` says the fee comes on top of the kit price, and `ai_fact_prices` names the fee as the kit's registration fee. Neither names UCC or any escalation word (S5). TBC_REGULATORY is narrowed to licensing and legality, and TOTAL_TO_GET_CONNECTED names the fee (§QF.8.2). The "until answered" branch is removed |
| **QF-O2** | The Mini option: Support Charges on Mini, and the Mini prices as sold. | **The same Support Charges, UGX 50,000 every month, on Mini** (owner, 10 Dec): one fee product on both kits (§QF.4.1). The "different amount" and "no support on Mini" branches are removed. A later change is a known limit, a catalogue edit with a release (§QF.10.4). **Still read before the switch-on:** the Mini kit's and Mini mount's prices as sold (N-QF3, §QF.9 steps 4 and 10) |
| **QF-O3** | Does uCRM bill Support Charges every month? | **Yes, already** (owner, 10 Dec). The switch-on keeps one confirming check: a test client's upcoming recurring invoice shows Support Charges at the product's price (§QF.9 sub-step 2b). It no longer waits on a question |
| **QF-O9** | If existing services follow the plan price, should existing customers' bills change to D3's prices? | **No: existing customers keep their current price** (owner, 10 Dec). **How, revised by Review 4 (ruling T1):** the facts are read first, because the plans may already carry D3's prices. N-QF2 reads every Residential plan, active and inactive, with its price; N-QF10 reads, per plan and per group, what the services bill for the plan line, counts and amounts only, with any field it cannot read reported as NOT READABLE (§QF.9 step 1). The plan-price operation is then designed from those facts and reviewed before anything in uCRM changes, with a before/after check of services named by id and an explicit undo: the plan's previous price put back (§QF.9 step 2). If the readings show D3 already reached existing customers, the owner is told and decides what QF-O9 means for them. Services sold since 23 Nov are never kept at the old price by default. Never a bulk tool from us that writes uCRM. Neither the release nor the switch-on waits for the operation; doing it first is recommended |

**Recommended defaults, not changed by the owner, 10 Dec:**

| | Question | Default kept |
|---|---|---|
| **QF-O4** | Who gets the YES alert? Either the hand-over routing (the line owner on a salesperson's line, otherwise the central number), or Part X's routing (the line owner, then the lead's assigned salesperson, then the central number). | The hand-over routing, because it also marks the chat for the Inbox (§QF.6.7) |
| **QF-O5** | How long after the quotation does a YES count? | 72 hours |
| **QF-O6** | Should YES words in other languages (Luganda, Swahili) count? | English only, until the owner gives the words |
| **QF-O7** | Keep "Transport is charged extra." while the website says delivery is included and the uCRM PDF's clause 2 says nothing is added on top? | Keep it (O7); remove "Nothing is added on top." in uCRM's template (§QF.9 step 6); fix the website separately |
| **QF-O8** | The two fixed YES replies (§QF.6.6), the payment reply (§QF.6.11) and the payment lead-in (§QF.3.3). | The default texts as written |
| **QF-O10** | The windows before the switch-on: (a) the live HARDWARE "one-time" listing if the fee products exist; (b) whether to do the plan-price operation (step 2, designed from step 1's readings) and correct the kit and mount prices (step 4) now or in the switch-on session. | (a) Ship the release and the switch-on as soon as possible; no owner question gates it any more. (b) The owner's choice: the design works either way, with step 1's readings always before step 2; step 2 first is recommended (§QF.9 step 2) |

**Still open (not answered on 10 Dec):**

| | Question | Recommended |
|---|---|---|
| **QF-O11** | Does a customer who brings their own kit and takes a DishNet plan pay Support Charges? D2 ties the charge to the plan; D1 ties the Regulatory Fee to the kit. | Until it is answered, the FEES line and the money rule leave it to a colleague (§QF.4.5). The answer changes that wording in a release. It does not gate the switch-on |
| **QF-O12** | The website's monthly figures (plan cards, "then internet from", the order text's "then …/month") show the plan alone. Show plan + Support Charges, or add "plus monthly support"? | Decide before or with the switch-on, beside QF-O7; a website change, not this release (§QF.10.4) |

### QF.11 The readings of 11 Dec and the owner's answers (11 Dec)

**The readings** (`scripts/part-e-readings.sh`, run on the server on 11 Dec, commit `c8dd638`; counts and amounts only):
- **N-QF1:** both fee products exist once and pass §QF.9 step 5: Regulatory Fee (UGX 437,036, unit "Time") and Support Charges (UGX 50,000, unit "Monthly"); neither taxable, labels equal to the names. So the pre-existing defect of §QF.10.4 is live: the assistant lists both under HARDWARE as one-time.
- **N-QF2:** exactly one plan of each name, no inactive twin. Residential (plan 3) costs **UGX 329,000**, Residential Lite (plan 2) **UGX 249,000**; neither carries D3's price. "Then 329,000" on the staff summary is simply plan 3's price. Neither plan is taxable.
- **N-QF3/N-QF4:** Standard kit 1,744,000; Mini kit 1,307,000; both mounts 377,000; installation (product 3, the record in force) 200,000.
- **N-QF5:** the two standard quotations carry neither fee, and the Mini one has no mount.
- **N-QF7:** 10 of 339 quotations in 60 days carried a fee line.
- **N-QF8/N-QF9/N-QF12:** 11 blocks placed in 14 days, 20 in 30 days; 68 replies within 72 h, one of them a YES by §QF.6.4; no payment claim. The YES and payment paths will be low in volume.
- **N-QF10:** all 34 billing Residential services and 5 Lite services are billed the plan's price (329,000 / 249,000, the 14 Residential services started after 23 Nov included, apart from prorated first invoices). **No last plan invoice carries Support Charges.** The own-price field is NOT READABLE (no control pair), so a per-service pin cannot be verified by reading.
- **N-QF11:** 321 follow-ups closed "escalated" in 30 days, **314 of them for "ucc"** (`EmailReplyPolicy::scanForEscalation`, a whole-word match, reason "the thread mentions \"ucc\""). Enquiry follow-up sends stopped from 7 Dec. This is §QF.7.3's defect, measured on the live install.

**The owner's answers, 11 Dec (binding):**

| | Answer | What it changes |
|---|---|---|
| **QF-O12** | Reword the tax sentences **now**, before the release. | An interim exception to R6, because N-QF11 measured the cost. `scripts/tax-wording-now.sh` sets `ai_fact_kit_taxes`, `ai_fact_prices` and `connection_quote_tax_line` to one sentence: "Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price." One text for all three, so `KitTaxNote::apply` finds it already present under a block and never adds it twice (`R/lib/KitTaxNote.php:82`). No digit, clean under the scan, true in the 5.18.107 layout (its totals leave the fee out, and the line says it comes on top). Support Charges is left out until uCRM bills it monthly. The old values are kept on the server; `scripts/tax-wording-restore.sh` is the only way back. §QF.8.2's switch-on wordings replace this one at the switch-on |
| **QF-O13** | New Residential customers pay **UGX 285,185** a month; existing customers stay at 329,000. | D3 stands for new customers only. Since the own-price field cannot be read (N-QF10), the plan operation (§QF.9 step 2) is designed next from these facts, with an undo, and approved before anything in uCRM changes |
| **QF-O14** | Support Charges is billed **every month from now on** for new customers. | Today no customer is billed it monthly (N-QF10). How uCRM bills it each month for a new service is designed with QF-O13's operation. The AI says "per month" only after the switch-on, which waits for that billing to be in place (R7) |
| **QF-O15** | **A new plan, not a price change.** Today's two plans are renamed (for example "Residential (up to 350 Mbps) – existing customers") and archived; their 39 customers stay on them, untouched. New plans carry the exact names "Residential (up to 350 Mbps)" (285,185) and "Starlink Residential Lite ( up to 100 Mbps)" (203,704). Support Charges becomes one uCRM **surcharge** of UGX 50,000, added to each new service when it is activated, so uCRM bills it every month with the plan. | Replaces §QF.9 steps 1–2's per-service pin, which N-QF10 showed cannot be verified. The renamed plans' `planKey`s differ from the exact names, so no twin reaches the staff summary (`R/webhook.php:359-378`). Products 6 and 7 already carry the new prices, so the staff forms' price check passes (`R/lib/UcrmQuoteLines.php:402-407`). **The release adds:** the assistant's plan list skips archived plans as the staff forms do (`R/lib/DishNetTools.php:402` reads only `isActive`; `R/lib/UcrmQuoteLines.php:300` also reads `archived`), and so does the public price feed. **A reading before the switch-on (N-QF13):** each plan's `isActive`/`archived`/`organizationId` flags as uCRM returns them, the surcharges defined, and the surcharges on the billing Residential and Lite services. Whether uCRM 4.5.33 lets a plan in use be archived, and whether its API lists archived plans: UNVERIFIED until then |
| **QF-O16** | **With the release.** The plan operation and the Support Charges surcharge happen in the switch-on session of 5.18.108, never before. | Until the release the assistant would list an archived plan beside the new one. The switch-on step (doc 77 §K, H4) gains, before `quote_fees_enabled`: create the surcharge; rename and archive the two plans; create the two new plans; read N-QF13 and `scripts/dnb-ai-check.sh` (the price list shows only the new plans). **Undo:** archive the new plans, rename the old ones back and un-archive them (no customer's bill moves either way) |

### QF.12 Building Part QF alone (11 Dec)

The owner chose to ship Part QF alone as 5.18.108 ("QF alone first (Recommended)"). None of doc 77 is built in it. Each place where this design leans on doc 77 is settled as follows; nothing else in §QF.1–§QF.11 changes.

| Where the design names doc 77 | In 5.18.108 |
|---|---|
| §QF.7.1: the new sums go into Part H's `permittedPrices()` | No `permittedPrices()` exists. The F and (plan + Mf) sums are new lines in `permittedAmounts()`, after today's sums; the bare fee prices are already permitted by its product walk. QF34 and Part H's own split move to 5.18.109. |
| §QF.6.2: the check after Part E, Part U and `captureContact()` | None of them exists. The YES and payment check sits after `buildContext`, after the voice turn's re-check, and before the strict re-check and `askBrain`. QF58, QF71 and MQF27 move to 5.18.109. |
| §QF.6.1, §QF.6.3 condition 7: the `lead_ask` record | No writer (Part N is not built). Condition 7 already reads `lead_ask: true`, so 5.18.109 only adds the writer. The body-suffix fallback for `lead_ask_text` waits for Part N, whose setting does not exist yet. QF66b runs on a planted row. |
| §QF.6.3, §QF.6.9: Part H's "Hi" rows | None are written in 5.18.108. QF64, QF64b and MQF24 run on a planted row with `source: price_hi`, which is how Part H will store it. QF57 moves to 5.18.109. |
| doc 77 §K step H4, doc 77 §L | 5.18.108's own switch-on step and its own test sections: `QB` (builder and catalogue), `QS` (staff summary and feed), `QG` (prompt and guard), `QY` (YES and payment), `QT` (the follow-up scan), `QV` (website), with the weakened copies in `mutants_QF.php`. |

**The QF.11 additions, as built:**
- **Archived plans (QF-O15).** On Uganda, the assistant's plan list skips a plan uCRM marks `archived`, exactly as the staff forms do (`R/lib/UcrmQuoteLines.php:300`). This is in force from the copy, with no switch: the switch-on archives the two old plans **before** `quote_fees_enabled`, so a skip under that switch would list them beside the new plans for the rest of the session. An archived plan is one uCRM itself no longer sells, so only a plan already archived today is affected at the deploy; N-QF13 reads how many there are before the deploy. South Sudan keeps today's list.
- **The website feed** skips an archived plan the same way, on Uganda, from the copy. Its inactive-plan skip stays under `quote_fees_enabled` (§QF.5.6), because an inactive plan may be on the website today by choice.
- **N-QF13** is added to the readings: each plan's `isActive`, `archived` and `organizationId` as uCRM returns them, the surcharges defined, and the surcharges on the billing Residential and Lite services. Counts and amounts only.
- **The switch-on step** gains the plan operation of QF-O15/QF-O16, before `quote_fees_enabled`, with its undo. Sub-step 2b (QF-O3) checks that the Support Charges surcharge's price equals the Support Charges product's price, because the quotation reads the product and uCRM bills the surcharge.

### QF.13 The build record (11–12 Dec)

#### QF.13.1 What was built

`release/5.18.108` is one commit on `release/5.18.107` (`771a3c1`). Against `771a3c1` it changes or adds 49 files:
38 changed and 11 added. Every one is declared, with its reason, in `tests/fixtures/r108_revert.php` (`R108_DECLARED`),
and every changed hunk carries the marker `5.18.108 (root docs/77 §…)` within the 30 lines above it. Section YB proves
both (§QF.13.2). Paths are relative to `dishnet-hybrid-sudan/`.

**Runtime, changed (20):**
- `assets/shop/catalogue.json` — both kits name `"fees": ["regulatory-fee", "support-charges"]`; two fee items with
  their exact uCRM names, one `period: once`, one `period: month` (§QF.4.1).
- `lib/ShopCatalogue.php` — `kind: fee` items kept with their period; `feeItems()`, `feeNameKeys()`; a kit keeps its
  fee slugs; `resolve()` skips fees.
- `lib/BrainContext.php` — the contract gains `fees.name`, `fees.price`, `fees.period`.
- `lib/ConnectionQuote.php` — the full layout (§QF.3): `PAY_LEAD`, `YES_CLOSING`, `WEB_CLOSING`, the surface
  (`whatsapp` or `web`), `figures()` by layout, and the fee refusals (`fees_off`, `full_off`, `unread`, `unknown`,
  `missing`, `duplicate`, `unpriced`, `unfit`, `same_row`).
- `lib/DishNetAiBrain.php` — the FEES list after HARDWARE; the money sentence; the full layout's QUOTATION sentence for
  WhatsApp and the website.
- `lib/KitTaxNote.php` — `FEE_NOTE`, used when the key is unset and `quote_fees_enabled` is on.
- `lib/PublicPriceFeed.php`, `prices.php`, `shop.php` — on Uganda an archived plan leaves the feed from the copy; an
  inactive one under `quote_fees_enabled` (§QF.5.6, §QF.12).
- `lib/QuoteInPlay.php` — `sentAfter()`.
- `lib/AlertService.php`, `lib/Handover.php` — a hand-over on its own key (`escalate:conv:<id>:yes|paid:<row>`).
- `lib/FollowUpPolicy.php`, `cron/followup_run.php`, `tools/followup_doctor.php` — the follow-up scan reads only the
  model's own words, with the operator texts stripped, under `connection_quote_full_enabled` (§QF.7.3).
- `webhook.php` — `whQuoteFees()`; the staff summary's monthly fees split out of One-time, under
  `quote_fees_enabled` (§QF.5).
- `web_chat.php`, `tools/ai_eval.php` — the split before the catalogue; the website surface.
- `tools/set_config.php` — the five keys and their refusals (§QF.8.1).
- `workers/AiReplyWorker.php` — the split; the guard's sums; the fee refusal at offer time and its alert; the
  quotation record `cq`; the YES and payment turn before the model; the hand-overs on the four paths (§QF.6, §QF.7.1).

**Runtime, added (3):** `lib/FeeProducts.php` (the split, the every-line rule), `lib/QuoteYes.php` (§QF.6.4's
grammar), `lib/PaymentClaim.php` (§QF.6.11's grammar).

**Release files (2):** `manifest.json` (the version line, 5.18.107 → 5.18.108) and `SAFETY.md` (the VERSION LOG).

**Tests, changed (16):** `tests/fixtures/r107_revert.php`,
`tests/quote_followup/{_lib,FX_defects,M_logging,mutants_FX,Q_connection}.php`,
`tests/test_quote_summary.php`, `tests/test_shop_part1.php`, the five distributor tests' version pins
(`tests/test_distributor_{apply,link_ucrm,notify,registry,territory}.php`), and three more version pins, found by
the release suite's first pass (§QF.14.1): `tests/test_bank_boundaries.php` (the pin and its weakened copy),
`tests/test_cashbook_physical_list.php` and `tests/test_quote_company.php` (I5).

**Tests, added (8):** `tests/fixtures/r108_revert.php` and, in `tests/quote_followup/`, `QB_build.php`,
`QG_prompt.php`, `QY_yes.php`, `QV_web.php`, `QT_followup.php`, `YB_boundary.php` and `mutants_QF.php`.

No migration. No setting is written by the release. Both switches, `quote_fees_enabled` and
`connection_quote_full_enabled`, read off when absent. South Sudan: every runtime change is behind
`TenantProfile`'s Uganda test or a switch only Uganda's tools set.

**Outside the plugin (the repository root):** `scripts/lib/ai_check.php` gains QF-CK1–QF-CK3 (§QF.10.1): the fee
products listed under FEES, each fee's unit checked, the standard records counted, and whether the full layout builds.
`scripts/part-e-readings.php` gains N-QF13 (§QF.16, before the deploy, step 1).

#### QF.13.2 Tests

Sections of `tests/test_quote_followup.php`, each a file in `tests/quote_followup/`:
- **QB** (`QB_build.php`): QF00–QF17 with QF13b–QF13d, QF15, QF28b and QF78 — the catalogue's fee kind, the split and
  its statuses, Uganda's archived plans, BrainContext's fee leaves, the cache's only writer, the full layout (its lines,
  sums, tail, refusals, switches and website variant), and QF06b (§QF.13.4 R-1).
- **QG** (`QG_prompt.php`): QF30–QF32 with QF30b and QF31b, and QF75 — the prompt, the guard, the kit note, the settings.
- **QY** (`QY_yes.php`): QF40–QF77 with QF41b, QF41d, QF70b, QF72c, QF72d, QF75b and QF76b–QF76d — the record, the YES
  and payment turns, every send path, the window and its conditions (bursts, voice, Part K on and off, the lag rows),
  the hand-over keys asserted, read errors, a fee refusal at offer time (§QF.13.4, §QF.13.6).
- **QV** (`QV_web.php`): QF60–QF62, the website chat.
- **QT** (`QT_followup.php`): QF59, the follow-up scan, with the placed-text case.
- **YB** (`YB_boundary.php`): 5.18.108's own boundary against `771a3c1` — exactly the declared files change, every hunk
  carries the marker, `manifest.json` changes its version line only, the layer taken out gives `771a3c1` back, and every
  added runtime line passes `php -l` and the PHP 7.4 rules and reads no setting outside `R108_SETTINGS`.

And section QF of `tests/test_quote_summary.php`: QF20–QF28 with QF23h, the staff summary through the real `webhook.php`
with a fake uCRM.

The older boundaries are re-pointed, never weakened: `r107_less_build()` takes 5.18.108 out first (`r108_less()`), XB
judges `r108_less()` of the tree, and the summary's planted-character control reads through the 5.18.108 layer.

**One older test re-pointed for the calendar, not for this release:** M02's inbound message and quotation were dated
30 Oct 2026. `quote_chase`'s first tracking run reads back 30 days from the real clock, so they fell out of it on 29 Nov
and M02's two controls failed on every run after, on `771a3c1` too. They are now dated three Kampala days before the
real clock, and the daily list runs on the next Monday-to-Saturday morning after them.

#### QF.13.3 Weakened copies

73, each caught by the section that guards it: QB 14, QG 8, QY 39, QV 1, QT 2 (`mutants_QF.php`, MQF1–MQF73 less those
not carried) and the staff summary's 9 (MQF8–MQF10, MQF20–MQF22, MQF21b, MQF43b, MQF52, in `tests/test_quote_summary.php`).
The 18 added by the two reviews are named in §QF.13.4 and §QF.13.6.
- **Not carried, each for its reason** (the file's header): MQF24 (the same edit as MQF39); MQF26 (unobservable: the
  record also needs the closing in the stored body); MQF27 and MQF50 (no Part L or N in 5.18.108); MQF32 (no epoch bound
  exists to remove; QF69 reads the source).
- **Redefined:** MQF9, "the monthly fee's quantity not compared with the plan lines'". As designed it is unobservable in
  this build.
- **MQF29** was missed on the first run: the tax line is in the strip list, so the case could not see the removal. The
  placed-text case, a transport line carrying a word the scan reacts to, now catches it.
- **5.18.107's XBM7** stopped being caught once 5.18.108 existed: its planted key stood on a worker line inside 5.18.108's
  marker window, so the 5.18.108 layer put the line back before XB read it. It moves to `lib/QuotedAlert.php`, which
  5.18.108 never touches, and declares `r108_outside`. The copy runner (`tests/quote_followup/_lib.php`) now refuses a
  copy so declared unless it stands outside every 5.18.108 marker's window. Shown both ways: the old placement reads "no
  unmarked hunk … the 5.18.108 layer would put the planted edit back", the new one passes.

#### QF.13.4 The build review (11 Dec)

Four reviewers, one per area (the money, YES and payment, the catalogue and prompt, safety across the diff), each
finding checked by a separate verifier that tried to refute it.
- **R-1, confirmed, fixed.** With both switches on, an installation record naming a fee product's id read as a missing
  installation: the split had taken the fee row out of hardware. That is a plain refusal, which drops the flag and lets
  the model use its own price list — against §QF.3.6 and R5. Now, under the full layout, an installation found in no
  hardware row whose id is a fee's is the fee refusal `same_row`, and one beside a fee the split found twice is
  `duplicate`. An installation in no row at all stays the plain refusal. QF06b, with both controls; MQF56.
  `kitFees()`'s own `same_row` loop stays as a guard: the split makes it unreachable for a kit or a mount.
- **R-2, confirmed, fixed.** `QuoteInPlay::sentAfter()` keeps its own read errors and answers null, and the YES check
  read that as a silent no. It now writes one line naming neither the text nor the number. QF76b, with its control;
  MQF57.
- **Refuted:** that the kit note acts on South Sudan. `KitTaxNote` sits behind `ai_hardware_expert`, its Uganda gate, and
  with `quote_fees_enabled` at its default nothing differs from 5.18.107 on any install.

The second review (design conformance, test coverage against §QF.10.1, and the fixes): §QF.13.6.

#### QF.13.5 Known limits the build adds

- **The surcharge and the product are two amounts.** The quotation, the FEES list, the guard and the staff summary read
  the Support Charges product; uCRM bills the surcharge staff add to each new service. No code compares them; N-QF13
  prints both, and §QF.16 step 3 checks them before the switch-on.
- **A new service without the surcharge** bills less than the AI quoted. No code checks it; N-QF13 counts, per plan, the
  billing services with and without it.
- **The archived-plan skip reads only `archived === true`,** as the staff forms do. A uCRM that answers `1` keeps the
  plan in the assistant's list; N-QF13 prints the flag exactly as uCRM gives it (§QF.16, before the deploy, step 1).

#### QF.13.6 The second review (11 Dec): design conformance, test coverage, and the fixes

Four reviewers, each with a verifier that tried to refute every finding: conformance to §QF.3–§QF.5, conformance to
§QF.6–§QF.8, coverage against §QF.10.1's case list, and the three fixes of §QF.13.4. 23 findings: 21 confirmed, 2
refuted. Every confirmed one is taken.

**Code, four (each minor):**
- **C1.** `whQuoteFees()` logged a line for every key two active plans share, whether or not the quotation carried that
  plan, and the summary loop logged the carried one again. Now only the summary loop writes it, once, for a plan the
  quotation carries (§QF.5.3: one log line). QF23 counts exactly one `quotation summary:` line; QF23h, a twinned plan
  the quotation does not carry, writes none and prints "then".
- **C2.** The payment grammar's optional reference (`ref`, `txn` …) took any 8–30 character token. It is now held to
  item 5's shape (§QF.6.11), the same function as the single-token rule: a bare number, an amount or letters alone is
  refused and the turn goes to the model. QF77 gains the four; MQF58.
- **C3.** Two more read errors were silent: the settings unreadable, and the newest `cq` row unreadable (another shape,
  or a time that does not parse). Each is now a no with its one line (§QF.6.3). QF76d; MQF68.
- **C4.** Condition 7 skipped an unreadable newest model reply and judged an older one, so a "yes" to the model's own
  question could be taken as a YES. An unreadable newest model reply is now a doubt: the model answers, with one line.
  QF76d; MQF69.

**Tests, seventeen.** Each case below is new or now asserts what §QF.10.1 asks, and each is shown to fail on the
weakened copy named beside it.
- **MQF36** anchored on the line R-2 rewrote, so it could no longer be made; re-pointed at R-2's line. MQF39 and MQF45
  re-pointed the same way after C4 and C2.
- **The missing halves of two summary copies:** MQF21b (the plan side: a "then" of the fee alone; QF23 and QF23c) and
  MQF43b (`whQuoteFees` taking an unfit fee's price; QF23f).
- **QF47** (a voice "yes") and **QF52** (conversation 0), on the check itself as the worker calls it, with a typed
  control; MQF59. Voice replies need settings R1–R4 a test book does not carry, so the check is called directly.
  QF52's guard has no observable copy: with conversation 0 there is no `cq` row to find.
- **QF53**, an uncertain send of the quotation turn: no record, so "YES 1" next goes to the model.
- **QF70b**, every send path QF70 lists: uncertain (YES and payment), opt-out (payment), a refusal not silent (payment),
  a silent refusal (YES), each on its own key and never the default; MQF60.
- **QF76c**, after a later uCRM quotation set paid, declined, past its validity, or only in the 48-hour lag rows,
  "yes" and "I have paid" each go to the model, with Part K on and off, and a control with none; MQF61, MQF62, MQF64.
- **QF72d**, "I have paid" after a colleague's message, after a later uCRM quotation, or past the window; MQF63.
- **The keys asserted:** QF41 (`escalate:conv:<id>:yes:<row>`, never the default), QF64 (the `cq` row's key), QF72
  (`…:paid:<row>`); MQF65.
- **QF75**: the other reply key refused by set_config too (MQF72); and **QF75b**, a stored reply sent with its options
  filled in, or, with a digit or an escalation word, the built-in text with one warn line (MQF66).
- **QF31b** compares the website prompt, both switches off, with 5.18.107's: the same context given, in a process of
  its own, to the brain of this tree with 5.18.108 taken out. A control shows the full switch does change it; MQF70.
- **QF32** asserts the guard's own sums with no block figures passed (kit + mount + F, plan + Mf); MQF71.
- **QF41b** end to end: `escalateYes` with a salesperson's line and owner in place alerts the owner on `<key>:owner`
  and the central number on `<key>`; a department line only the central number; MQF67.
- **QF69** drives the identity change (the conversation's epoch moves between the quotation and the YES) and the YES
  is still handled.
- **QF14** asserts the property: no runtime file but `lib/DishNetTools.php` names the 60-second cache file, and that
  file never calls the split, so the cache holds only unsplit rows.
- **QF50, QF51, QF41d** through the worker's own gather of a burst; MQF73. **QF56**: the YES hand-over does not mark the
  uCRM quotation made after it as taken, and a colleague's message after it does.
- **QF13c's fourth caller,** `scripts/lib/ai_check.php`, is not in the release tree: the server runs it from the
  development branch, where its fee report (QF-CK1–QF-CK3) is checked. The case says so.

**Refuted, kept as notes:**
- That the root check lacks the split. The release tree carries a stale copy; the one the server runs is the
  development branch's, which has it.
- That R-1's duplicate branch misattributes a missing installation. When a fee is duplicated, the full layout refuses
  as a fee refusal in every case; the design ranks no installation fault above a fee fault.

### QF.14 The release (11–12 Dec)

- **`release/5.18.108`** is one commit on `release/5.18.107` (`771a3c1`), built from the local work commits of
  `release/5.18.108` squashed into one. It is pushed only on the owner's word, as every release since 5.18.88.
- **The release files:**
  - `manifest.json`: the version line, 5.18.107 → 5.18.108. Nothing else in it changes (YB02 checks the hunk);
  - `SAFETY.md`: the 5.18.108 section of the VERSION LOG;
  - the eight version pins, 5.18.107 → 5.18.108: the five distributor tests
    (`tests/test_distributor_{apply,link_ucrm,notify,registry,territory}.php`), `tests/test_bank_boundaries.php`,
    `tests/test_cashbook_physical_list.php` and `tests/test_quote_company.php`.
- **Its work record** is saved on the development branch as `wip/release-5.18.108.patch` (`git diff 771a3c1..HEAD`), so
  that the build survives a lost container before the owner's word.
- **The release suite** (`tests/run.sh`, every `test_*.php` with its weakened copies) runs twice on the release commit.
  The results are recorded in §QF.14.1. A failure on `771a3c1` as well, or a check that needs the live container, is
  named there with its reason; any other failure stops the release.
- **The release commit's message** names what is live from the copy (the archived-plan skip, nothing else), what is built
  and off (`quote_fees_enabled`, `connection_quote_full_enabled`), the settings, the test sections and the weakened
  copies, and that South Sudan is unchanged.

- **Cut 1, `ba8f787`** (11 Dec). **Cut 2, `f8881d4`** (13 Dec): cut 1 with three test files corrected, nothing else —
  one commit on `771a3c1` still, its message unchanged. Suite pass E3 on cut 1 found them (§QF.14.1); each is a test
  that 5.18.108's own change left stale, never a runtime defect:
  - `tests/test_quote_tax_line.php`: it required `set_config.php`'s help for `ai_fact_prices` to recommend the
    quotations' sentence; M-QF4 reworded that help on purpose (the old one named "UCC", an escalation word, M4). It now
    requires the switch-on sentence and the UCC wording gone.
  - `tests/voice_media/mutants_K.php` (V34a, V34b): `Handover::escalate` now passes the turn's key to the alert
    (§QF.6.7), so their anchor named a line that no longer exists (found 0 times). Re-pointed to the new line; what each
    weakened copy weakens is unchanged.
  - `tests/voice_ack/mutants_F.php` (V34w-b): `escalateYes()` calls `Handover::escalate` with the same arguments, so the
    anchor was found twice. It now runs to `escalate()`'s own last line.
  - The delta grows from 49 files (38 changed, 11 added; 495 kept) to **52 (41 changed, 11 added; 492 kept)**: two of
    the three were in 5.18.107's kept list, one in its delta. The runtime files are unchanged (20 changed, 3 added).
    The derivation's expectations moved with it (§QF.15.7); the work record is regenerated against `f8881d4`.
- **Cut 3, `3767406`** (14 Dec): cut 2 with three lines of one test fixture added, nothing else — one commit on
  `771a3c1` still, its message unchanged. Cut 2 changed the three files above but did not declare them in
  `tests/fixtures/r108_revert.php`'s `R108_DECLARED` (5.18.108's list of every file it changes, through which each older
  boundary takes 5.18.108 out before judging the tree). So every boundary that walks `tests/` read them as undeclared:
  suite pass E4 on cut 2 found it in `test_log_mask` (D1, "the 49 declared entries (91 files)" where E3 on cut 1 read
  89; D4), and section YB would have refused all three. Each of the three hunks already carries the marker "5.18.108
  (root docs/77 §…", so declaring them is the whole fix. `R108_DECLARED` now holds 52 entries, exactly Git's delta
  `771a3c1..3767406` (none undeclared, none extra). The delta's counts are unchanged (52: 41 changed, 11 added; the
  runtime files 20 changed, 3 added); the tree outside `tests/` is cut 2's, byte for byte, so PERSONA's measurement on
  `f8881d4` stands (partT's own rule). **The gap that let it through:** cut 2 was checked by running the three
  corrected files alone (§QF.15.7), not the boundaries that read the declared list; cut 3 is checked by every runner that
  reads a revert layer (eleven) and the three files, alone (§QF.14.1).

#### QF.14.1 The release suite

**Pass E3 on cut 1 `ba8f787`** (13 Dec 06:41:53 – 12:04:44 UTC, Sunday): 317 files, 24,240 passed, 30 failed. It ran
beside the rehearsal chain (a development run), against the rule that a suite pass runs alone (known limit 6, root
docs/07 26 Oct). Each of the 30, classified — the uncertain ones by a lone re-run of the file on cut 1 **and** on
`771a3c1` the same hour, and by two read-only readers each (the second set to refute the first; every verdict upheld):

| Lines | File | Class | Reason |
|---|---|---|---|
| 7 | `test_install_authorisation` ×2, `test_mail_quote`, `test_migration_integrity`, `test_secure_file` ×3 | container | the seven container-only checks (5.18.104's known limit 11) |
| 4 | `test_quote_tax_line` ×1, `test_voice_media` V34a/V34b, `test_voice_ack` V34w-b | **5.18.108's** | stale tests, corrected in cut 2 (§QF.14); after the correction each file passes alone (29/0, 255/0; voice_ack's other lines below) |
| 8 | `test_pilot_safety` | time | its own message: "NOT RUN: it is Sunday between 07:00 and 19:00 UTC"; fails the same on `771a3c1` |
| 1 | `test_sales_followup_tool` CK12 | time | it claims a chase on the real Kampala day, and the send window is shut all Kampala Sunday (Sat 21:00 – Sun 21:00 UTC); the same on `771a3c1` |
| 3 | `test_wa_send_budget` HK11 | time | the daily list's claim on the real Kampala day, the same window; the same on `771a3c1` |
| 6 | `test_voice_ack` L05, O05, P04 | date-aged | fixed fixture dates (5 Nov) against a prune on the real clock: they pass only from about 31 Oct to 3 Dec 2026, so they fail on every run since; nothing they read changed in 5.18.108, and `771a3c1` fails exactly these six the same hour (336 ok, 6 failed; V34w-b passes there) |
| 1 | `test_pdf_link_token` | load | the server deletes the temporary PDF after sending it, and the test looks the moment the body arrives; passes alone (re-run 73/0) |

The lone re-runs (12:05–12:40 UTC): `wip/suite-5.18.108/E3-rerun7-summary.txt`; the readers' verdicts:
`wip/suite-5.18.108/E3-classification.json`. **None is a runtime defect of 5.18.108.** The four lines that were 5.18.108's are corrected in cut 2. The date-aged
voice_ack lines are 5.18.107's tests: named here, not fixed in this release (Part QF alone); their fix is a separate
test-maintenance task, as `s1_s2_probe.php`'s is.

**Suite pass E4, on cut 2** (14 Dec 14:51 UTC, alone; stopped at 16:14 UTC at file 166 of 317): 10,982 ok, 4 FAIL —
`test_install_authorisation` ×2 (container-only) and `test_log_mask` D1/D4, which read cut 2's three corrected tests as
undeclared (D1's walk 91 files where E3's read 89). That is cut 2's defect, and cut 3 declares the three (§QF.14). E4
was stopped rather than run on: every remaining boundary that walks `tests/` would have failed for the same cause. Its
`test_customer_pwa` left one `php -S` server running after removing its folder (a `proc_open` of a command string runs
it through `sh -c`, so `proc_terminate` signals the shell and the server survives): a test leak, not 5.18.108's, stopped by
its pid and recorded.

**Cut 3's check** (14 Dec 16:15–19:35 UTC, alone, on `3767406`, clean before and after): every runner that judges the
tree through a revert layer (eleven) and the three corrected test files, one by one as `tests/run.sh` runs them. A machine
restart at about 19:10 UTC killed the run inside `test_quote_company`; its leftovers in `/tmp` were removed by name, and the
seven runners from there were run again from the start. **7,433 passed, 6 failed**: `test_voice_ack`'s six date-aged lines
(L05, O05, P04 ×2, above), and nothing else. `test_log_mask` D1 reads 89 files again (46 changed, as E3); section YB reads
exactly the 52 declared entries; `test_quote_company` 300/0, `test_quote_followup` 2,040/0, `test_quote_from_ucrm`
1,729/0 (each E3's count). Logs: `cut3_batch.log`, `cut3_batch_b.log` (the session's scratchpad). `test_quote_company`'s
stand-in Evolution server leaves its state file in `/tmp` (keyed by port, never removed): a test leak, removed by name.
**The two passes this section requires now run on cut 3, each alone, outside the Kampala Sunday.**

**Pass E5, on cut 3 `3767406`** ran 14 Dec 20:12:02 to 15 Dec 02:09:53 UTC. It ran alone, on a Monday night in Kampala, and the tree was clean before and after.
- **The count.** 317 files, 24,282 checks passed and 13 failed. That counts `ok` and `FAIL` lines, as E3 was counted.
- **The 13 failures are all known, and none is 5.18.108's:**
  - the seven container-only checks, exactly as E3 had them: `test_install_authorisation` ×2, `test_mail_quote`, `test_migration_integrity` and `test_secure_file` ×3;
  - the six date-aged lines in `test_voice_ack`: L05, O05 and P04, two each.
- **Nothing in the time class failed.** The Sunday-only failures of E3 did not occur.
- **What did not recur.** Neither cut-1 failure recurred: the four stale lines and `test_pdf_link_token`'s load case.
- **Cut 3 reads as declared.** `test_log_mask` D1 reads exactly 49 declared entries (89 files). Section YB reads exactly the 52 declared entries against `771a3c1`. `test_quote_from_ucrm` ran its full mutant set for about 2 h 20 min; that is its usual length, not a hang.
- **The same test leak as E4.** `test_customer_pwa` again left its `php -S` server running after removing its folder. It was stopped by its pid while E5 ran on; the test had ended hours before. Recorded as above.

**Pass E6, on cut 3** ran 15 Dec 02:10:53 to 08:28:04 UTC, alone, on a weekday, and the tree was clean before and after.
- **The count.** 317 files, 24,282 passed and 13 failed: **E5's exact 13, line for line** (a `diff` of the two FAIL
  lists is empty).
- **Cut 3 reads as declared again.** D1 reads 49 declared entries (89 files), and YB01 the 52.
- **The same leak.** `test_customer_pwa` left its server again, stopped by its pid.
- **The result.** E5 and E6 are the two clean passes on cut 3 that this section requires. Every failure in each is
  on the known lists, and none is 5.18.108's.

### QF.15 `scripts/deploy-5.18.108.sh` — the design (11 Dec, before any derivation)

#### QF.15.1 How it is made

- **Derived from `scripts/deploy-5.18.107.sh` exactly as committed** (`abf0a25`, 16,306 lines), by asserted edits in
  `wip/derive-5.18.108/`, the 5.18.107 driver and its parts carried and re-pointed (`d107lib.py` as `d108lib.py`).
  Every edit asserts its anchor, its count, its replacements and its result; any failure exits non-zero and writes
  nothing. The driver takes the release commit as a parameter and refuses one that is not a full 40-hex hash, not one
  commit on `771a3c12fd92cf195ed51b480becd8e21b9939ed`, not saying 5.18.108 in its manifest (its parent 5.18.107), or
  touching a path outside `dishnet-hybrid-sudan/`. Derived twice, byte for byte the same; `bash -n` on the result.
- **Every count, list and sha256 is read off Git at the release commit, never typed.** The figures below were read on
  the work branch (49 files: 38 changed, 11 added; the kept list 495; 20 runtime changed, 3 added) and are expectations
  the driver re-reads at the cut; a difference is refused, never adjusted.
- **5.18.107's edits are not re-run.** They transformed 5.18.106's text. Its Git assertions are reused, re-pointed.
- **The map.** Six read-only readers went through every part of the 5.18.107 derivation against the 5.18.108 build and
  wrote, for each, what is carried, what must change, what retires and what is added, each with its evidence
  (`wip/derive-5.18.108/MAP.md`, 11 Dec; 14 parts and a completeness critic, about 170 changes and 75 questions). The
  map is the derivation's work list. The decisions below answer its questions; where the map and this section differ,
  this section is right.
- **Reviewed before it is derived, and the derivation reviewed after,** as §T was for 5.18.107.

#### QF.15.2 What 5.18.108 changes for the deploy, in one paragraph

No migration (092, 5.18.107's, is in the live ledger since 30 Nov 13:44:13 UTC). Two new switches, both off and absent
on the live install. One behaviour live from the copy with no switch: on Uganda, a uCRM service plan with `archived`
exactly `true` leaves the assistant's plan list and the public feed. 5.18.107's three switches (K, Q, W.1) are on and
are 5.18.108's too, unchanged. The rollback goes to `771a3c1`, whose burst code is the same as 5.18.108's, so no drain
is needed. The owner's steps after a PASSED `--after-only` are §QF.16's.

#### QF.15.3 Decisions (QD1–QD31), each with its reason

| | Decision | Reason |
|---|---|---|
| **QD1** | **COPY_MARK** moves to `workers/AiReplyWorker.php`. The derivation asserts it is in the delta and exists at `771a3c1`. | `stamp_copy` touches only the delta; `cron/followup_send.php` is not in it. The worker runs every `ai.reply`. |
| **QD2** | **The PREV chain grows by one** (PREV11), so 5.18.97's stray-quarantine reading stays in reach. | The rule 5.18.106 and 5.18.107 followed; dropping it is its own decision, not this release's. |
| **QD3** | **092 is a carried file.** A0: the pin adds no migration; 089–092 at the pin by sha256 and md5, unchanged since `771a3c1`. | 5.18.108 has no `migrations/` path. |
| **QD4** | **MG-G1 accepts only 092 present and whole.** Absent is NO-GO: "open the plugin once, then run this again", nothing changed (QF-G1's 088 precedent). | Under a live 5.18.107 an absent 092 is a fault, never a first deploy. |
| **QD5** | **Retired, every first-apply path:** QF-G2's absent pair, neg092 (K6's list follows), MG-CA1's wait (`mgledger`, MG_WAIT), MG-CA2, `db_mig107`, `lk_mg_g1`, the one-row `_schema_checks` acceptance (K4b becomes "exact equality only", with a weakened copy that re-adds the one-row branch). R7 and RB judge "same" again. | 5.18.108's first boot and a rollback to 5.18.107 both apply no migration. Keeping them would only widen what is accepted. |
| **QD6** | **MG-CA1** is one fresh-copy reading, no wait. **NA-CA1 stays.** One informational note after the copy names a 092 checksum WARNING as the copy's own rewrite of the same bytes (TD12), only when MG-CA1 and NA-CA1 hold and the installed 092 reads its sha256 — the note's own reading, not R1's: 092 is not in 5.18.108's delta, so R1 does not read it (corrected 13 Dec). An installed 092 changed after the copy therefore fails no check: the ledger (MG-CA1) and the reader (NA-CA1) bind the book, the file binds only this note. | Every copy rewrites the applied 092 with the same bytes; a boot mid-write may log a transient WARNING. |
| **QD7** | **The FAILED summary's lead** keeps one migration case: NA-CA1's probe-1 throw, "NO UGANDA CUSTOMER GETS AN AI REPLY". The other MG_SAY cases go. | That consequence can still follow a 5.18.108 copy; the others describe 092's first apply. |
| **QD8** | **VN-CA4 in `--after-only` takes OF-CA3's form:** one note that the deploy run judged it, and no baseline read. QF_COPY_UNIX stays in the state file for the late/same/before split only. | The 30 Nov defect ("prints its baseline as not taken"): its counts come from VN_BASE and QF_BASE, which `--after-only` never reads back, so reading QF_COPY_UNIX alone would not fix it (design review). |
| **QD9** | **The `MIG107_*` names stay** for the carried constants. | MIG104's precedent. |
| **QD10** | **NS-G1 and NS-B1 judge the two new switches only,** in four places (the plugin file, the data file, the KYC file and the store row), each with its positive control. Either reading on refuses, at stage A and on `--redeploy`, and the refusal names the places that read on. K, Q and W.1 are reported as found, never judged. | The owner may turn K, Q or W.1 off; that is legitimate. The new switches must be off at the copy. set_config writes both the KYC file and the store row, and the staff summary reads the store row first. |
| **QD11** | **The writers are re-measured on `771a3c1`:** the derivation asserts that no 5.18.107 file writes `quote_fees_enabled` or `connection_quote_full_enabled` except through the generic store and file writers, so the NO-GO's claim "no 5.18.107 tool sets it" holds. | §T.4 measured this for 5.18.106; the admin screens write the store row directly. |
| **QD12** | **The ladder keep list gains** the two switches, the three new settings, `ai_fact_kit_taxes` and `ai_fact_prices`. LK-AO then names §QF.16's switch-on and wording as changes since the deploy. | The owner sees what changed since the deploy, and nothing is written by the script. |
| **QD13** | **Copies read as live:** the copy keep list gains `quote_fees_enabled`, `connection_quote_full_enabled`, `quoted_no_prices_enabled` and `connection_quote_enabled`. | With K and Q live, a copy reading through the prompt builder or the builder must see them as the live install does. |
| **QD14** | **Before a rollback,** in this order, each its own command with text between, logging in `/root/dnb-5.18.108`: `connection_quote_full_enabled` 0, `quote_fees_enabled` 0, then the wording restore of QD25 when rb_pre108 reads the texts are not QF-O12's interim sentence (one word per key, never a value). **If a switch is left on through a rollback,** rb108 says in capitals which places read on, and the repair is 5.18.108's own set_config run from the release checkout against the data folder (it writes the KYC file and the store row together), printed as its own command. Never a hand edit of one file: the store row would stay on. The rollback writes nothing. | 5.18.107's set_config does not manage the two keys; a later redeploy would refuse, or put them in force at the copy. A rollback after §QF.16 step 6 would otherwise leave the switch-on wording live under 5.18.107's layout, which §QF.8.2 forbids. |
| **QD15** | **No drain before a rollback.** Retired: `rb_drain`, the drain's counts, `BD_A`, BD_OFF_CMD, BD_DRAIN_CMD, W1_ON_CMD. The derivation asserts `lib/BurstMerge.php` and the worker's burst code byte for byte at `771a3c1` and the pin. | The rollback target runs the same burst code. |
| **QD16** | **Renamed:** `rb_pre107`/`rb107` → `rb_pre108`/`rb108`, RB107 → RB108. | One name per release, as before. |
| **QD17** | **The settings-text reading stays, re-pointed to v10** (`fb5bf654fb7f`, 5,945 bytes), a plain note; rb_pre108 reads "v10 is 5.18.107's own — nothing to restore". | v10 is live since 30 Nov; the full layout relies on its deferral. |
| **QD18** | **The archived plans at stage A,** from the uCRM catalogue reading's own rows (no extra request): how many plans read `archived` exactly `true`, their ids, any other form of the flag as a capitals note, and — in capitals, by id, never the name — any archived plan whose name is one Part Q's catalogue gives a kit, which is a NO-GO until the owner decides. **After the copy,** on the same rows, the installed `FeeProducts::split` and the installed `PublicPriceFeed::build` (with the data folder) each drop exactly those ids, with a positive control (a planted archived row dropped) and a negative one (a planted `1` kept). The texts name the feed's 10-minute cache. | The one change in force at the copy, both halves, read before and after; a second GET would change the request counts. An archived catalogue plan would make Part Q refuse on every turn from the copy. |
| **QD19** | **QF-N5** reports `slow_jobs` only with a positive control (a `[master]` line read); otherwise NOT ESTABLISHED. Its `durations=` half stays. Only master's own lines are counted, `SLOW JOB` and the largest cycle alike (13 Dec, from the rehearsal's map: with the control held, a `SLOW JOB` line in another's form still counted). | The 30 Nov record: `slow_jobs=0` counted lines master never writes. |
| **QD20** | **ME-CA2** watches `ai_reply` and `inbound_mail`, each its own line. The ME_PHP `plugin.log` half retires (its control has never held on this host). | Both jobs load the changed brain; the log half has judged nothing since 5.18.106. |
| **QD21** | **LM** re-points its same-file rule (`webhook.php` changes; `evo_webhook.php` and `cron/wa_watchdog.php` rejoin the kept list). LM-CA2 reads `received_at`, and reads zone-less stamps in the plugin's zone (`dn_tz()` of the installed tree, as ME_PHP does), with a positive control: a record planted after the copy reads late. The new log lines carry no number (the build review); the header says so. | The 30 Nov record's defects. Both sinks stamp zone-less local time, so counting them undated would judge nothing (design review). |
| **QD22** | **AC_L1_SUMS** is re-derived from the pin (`webhook.php` changes), and AC-CA2 compares 5.18.108's `webhook.php` with `771a3c1`'s, switches off: "same" holds because every 5.18.108 hunk is behind `FeeProducts::on`, or is `whQuoteFees`' definition. | First time since 5.18.104 that AC-CA2 compares two different files. |
| **QD23** | **PERSONA's signatures are MEASURED on the release commit** with K and Q on, in the rehearsal, on PHP 8.1 where the rehearsal can run it, else 8.3 with the reason recorded. | Production runs PHP 8.1.34; the brain changes. |
| **QD24** | **The owner's steps,** printed only after a PASSED `--after-only`, keyed on LK-AO's reading of the two switches: both off → §QF.16's steps in its order, by step number; both on → "the switch-on is done (LK-AO)" and the switch-off reference only; one on, or not read → that state named and no uCRM step printed. The on pair (`quote_fees_enabled` 1, then `connection_quote_full_enabled` 1) are display variables, each alone, text between; the full one only where LK-AO reads `connection_quote_enabled` on, otherwise a note that Q must be on first. The read-only commands (`scripts/part-e-readings.sh`, `scripts/dnb-ai-check.sh`) are named in plain text, not display variables. The uCRM acts are text only. **No product name, plan name or amount is printed;** the steps point to §QF.16. | The header's rule: never a product's name or a price in the log. Steps 2 and 3 are creations in uCRM and must not be printed again once done. K5 accepts display variables only in its two known forms. |
| **QD25** | **The wording is two scripts of their own,** built and rehearsed before the switch-on (as v10 and the v9-restore were). **The save** (§QF.16 step 6) keeps a copy of the three texts (and names the two Knowledge Base rows the owner updates on their screen) immediately before it writes, refuses unless both switches read on, and refuses to overwrite a kept copy that exists. **The restore** puts the kept copy back after a typed `RESTORE`, and is shown to run on the 5.18.108 tree and on `771a3c1` alike. `scripts/tax-wording-restore.sh` is not the restore: it brings back the pre-11 Dec texts. Built 11 Dec: `scripts/qf-wording-switch-on.sh` and `scripts/qf-wording-restore.sh`, with `scripts/qf-wording.php`; rehearsed on the first cut (`scripts/harness/qf-wording`: 34 passed, 0 failed; 15 weakened copies, each caught). | No command exists today for either, and the wrong restore would bring "UCC" back. Saving the switch-on texts while the 5.18.107 layout is in force is the state §QF.8.2 forbids (design review). |
| **QD26** | **Q's live tests are not a gate** for the switch-on; §QF.16 step 7's first chat exercises the block. Recorded in the owner's steps. | Q's tests are still unreported (no spare phone); the full layout replaces the block they would test. |
| **QD27** | **The rollback paragraph** says a rollback further back is that release's own script and its own steps, without naming it. | Z14 bans the older script names in the text. |
| **QD28** | **K1's act clause** covers the two new keys and K's, Q's and W.1's (`quoted_no_prices_enabled`, `connection_quote_enabled`, `ai_burst_merge_enabled`): none is ever written by the deploy or its rollback outside display text. Weakened copies for each. | All five are the owner's; K, Q and W.1 are on. |
| **QD29** | **rb_pre108 notes the open YES windows:** assistant rows carrying `cq` within `connection_quote_yes_hours` (72 by default), a count only. | A rollback ends the YES check; the owner sees how many customers it may affect. |
| **QD30** | **A rollback after §QF.16 step 2** lists the renamed, archived old plans again beside the new ones (5.18.107 reads `isActive` only). The rollback paragraph and rb_pre108 say so. The remedy is §QF.16 step 2's undo, given whole wherever a rollback text gives it: first the exact names off the new plans (deleted where no service uses them, otherwise renamed and archived), and only then the old ones renamed back and un-archived; archiving alone is never offered, because 5.18.107 and the staff summary ignore it. | Two plans under one exact name make Part Q refuse on every turn and the staff summary print whichever uCRM lists last (design review). |
| **QD31** | **The rehearsal models production as it is now:** `771a3c1` live with 092 applied (88 ledger rows); K, Q and W.1 on in the files and the store row; the settings text v10; the interim tax sentences; and archived plans in the fake uCRM, `true` and `1`. It is chained on 5.18.107's rehearsal. | Its measured values must be production's, not 30 Nov's. |

**Added by the design review (11 Dec), QD32–QD34:**

| | Decision | Reason |
|---|---|---|
| **QD32** | **A Part QF fault after the switch-on** (the block, the fees or the YES check) is remedied by switching off `connection_quote_full_enabled` alone. The assistant's quotation then refuses (`full_off`) and goes to a colleague with a hand-over on each offer; the FEES list and the staff summary's monthly split stay right. Both switches off only before a rollback. | With `quote_fees_enabled` off the fees return to HARDWARE as one-time and the 5.18.107 block leaves them out of its totals — the pre-existing defect this release ends (§QF.9 step 5). |
| **QD33** | **The rehearsal's test chats use a staff number only,** and §QF.16's test client (steps 3 and 7) holds only a staff number and e-mail; its test service is ended and deleted before uCRM's next recurring-invoice run, with a check that no test service remains on the new plans. | Creating an active service sends a WhatsApp, a welcome e-mail and an app push; a quotation is WhatsApped to its client. |
| **QD34** | **The feed's cache is named wherever the feed is checked:** the website reads the change up to 10 minutes later (`public_prices_cache.json`, and `max-age=300` in browsers). | §QF.16 step 2's and step 7's feed checks must wait for it. |

#### QF.15.4 What the script never does

As 5.18.107's: it writes no setting, runs no switch tool's `on`, `off`, `set` or `erase`, and changes nothing in uCRM —
no plan, no surcharge, no product. Its rollback writes nothing either. A deploy command and its rollback are never
handed over in one block.

#### QF.15.5 Order

1. This design reviewed; its findings taken. 2. The derivation, against the release commit. 3. Its reviews, each fixed
in the derivation, never in the script. 4. The rehearsal, chained on 5.18.107's. 5. The two wording scripts of QD25.
6. The owner's readings (N-QF13), then the `--check`, then the deploy, each one command at a time.

#### QF.15.6 The design review (11 Dec)

Two lenses, correctness against the code and the precedent, and safety along the owner's path; every finding went to a
verifier that tried to refute it. 22 findings: 13 confirmed, 9 partly confirmed, none refuted. All are taken.
- **Nine important, several found by both lenses, in QD14, QD25, QD30, QD32, QD33 and §QF.16:** the plan undo takes the exact names off the new
  plans before the old ones are renamed back, never archiving alone; the rollback restores the wording too; one
  wording script at §QF.16 step 6, keeping its copy just before it saves, refusing unless both switches read on; the
  store row in the repair for a switch left on through a rollback; a Part QF fault is remedied by the full switch
  alone, because switching the fees off brings back the pre-existing defect; the test client holds only staff contacts
  and its test service is ended before the next invoicing run; and an archived plan carrying a catalogue name stops the
  deploy until the owner decides.
- **The minor ones,** in QD8, QD18, QD21, QD24, QD28, QD34 and §QF.16: VN-CA4 takes OF-CA3's form; the feed's half of
  the archived skip is read after the copy too; LM-CA2 reads zone-less stamps in the plugin's zone with a positive
  control; the owner's steps are keyed on the switches' state and the full command printed only where Q reads on; the
  read-only commands are named, not display variables; K1 covers all five switches; the feed's cache is named; the
  ai_check reading is worded for the other plans; and products 6 and 7 appearing between steps 2a and 2b is named.

#### QF.15.7 The derivation (13 Dec)

- **Made as §QF.15.1 says,** in `wip/derive-5.18.108/` against cut 1 (`ba8f787`). Parts A and B were written by hand
  (11 Dec). Parts MG to H were drafted by read-only agents on the script after A and B, and Z and keepcheck108 on the
  script after A to H; each was run in order, and every anchor that did not land was fixed in the part.
- **Where two drafts edited the same text, one part owns it:** R7's comment, its "the same" clause and 5.18.98's R7
  history are partMG's; QF-N5 (QD19) is partSA's, as MAP.md files it (it counts master's own `] [master] ` lines and
  holds `max_cycle_s` and `slow_jobs` to that control); the lk mode's comment is partNS's; partR re-points the database
  header after partMG. A check that ran before the part owning its text leaves it to partZ, which asserts it over the
  whole result.
- **The drafts' open questions, answered by the safest reading where the design is silent:**
  - QD4: a book with some of 092's objects but no ledger row is the not-whole NO-GO; "open the plugin once" only for none.
  - QD18: plans not read at stage A make SA-G1 a capitals NOT ESTABLISHED note, not a refusal (an archived catalogue
    plan makes Part Q refuse, never guess, so the failure is safe). Any `archived` neither true nor false, null included,
    is "another form". Ids are logged, never names. In `--after-only` SA-CA1 is a note: no stage-A rows there, and a
    second request would change the request counts.
  - QD8: `QF_COPY_UNIX` stays in the state file as a record. QD29: the open YES windows are rb_pre108's only.
  - QD14: the repair archives `lib/`, `profiles/` and `tools/`, what set_config reaches; that `sh`, `mktemp` and `tar`
    exist in the uCRM container is the rehearsal's and N-QF13's to show.
  - QD21: the header says the new log lines carry no number; LM-CA2 prints its zone, a note, not a stop.
  - QD23: PERSONA is measured by the rehearsal; until then the driver writes only an interim build
    (`DERIVE_ALLOW_EXPECTED=1`, said on its last line).
- **The derivation review** (two read-only lenses, correctness against the design and the code, and safety along the
  owner's path; every finding sent to a refuter): 9 findings, none refuted — 4 confirmed, 5 partly, the refuters'
  corrected fixes taken. All fixed in the parts:
  - **S1 (important):** the plan undo is given whole wherever a rollback text gives it — the new plans renamed *and
    archived*, the old ones renamed back *and un-archived* — asserted in each text. Shortened, it left the old plans
    archived under their catalogue names, and a later redeploy stops at SA-G1.
  - **S2 (important):** the owner's steps begin with step 0, N-QF13 first, and a uCRM creation it shows done is never done
    again (a second surcharge or a second plan under one exact name makes Part Q refuse on every turn, QD30); after a
    redeploy a capitals line says steps 1–4 *may* already be done. Never "they were done".
  - S3: with Q off, the fees-on line is printed for reference only, never run from that log. S4: rb108 reads the three tax
    texts again after the put-back and prints QD25's restore alone where they are not the interim sentence. S5: rb108's
    next step names commands the log really prints.
  - F1, F2: where a switch reads on in `p` or `d`, set_config's repair (k and s only) cannot clear it — NS-G1's refusal and
    rb_pre108 now say to send the log file first. F3: `rb_kq` says "unread", never "off", when a place could not be read
    (it keys QD24's steps and QD14's notes). F4: SA-G1 and SA-CA1 are named in the header and the names line.
- **The fix check** (a second read-only pass over the nine fixes): S1–S4 and F1–F4 fixed, S5 partly; 8 small new
  defects, all fixed in the parts:
  - rb108's tax-text variable is local; its comment, the header, the rollback paragraph and the summary's rollback
    line all name the re-read and QD25's restore.
  - The restore after the put-back is to run once that run has ended and before any `--redeploy`, and the two Knowledge
    Base rows go back with it; rb108's next-step note differs for the automatic rollback, which prints no further
    command.
  - Step 0's text gives QD30's reason, speaks of a creation, never a step, and sends a renamed plan not yet archived to
    step 2c; the header and the step list's comment name step 0.
  - With Q off, the fees-on line is labelled to be run from that `--after-only`'s own steps, together with the second;
    a not-read switch state prints LK-AO's `unread` and `nsctl` words.
- **Two more, from the rehearsal's design (13 Dec):** QF-N5 counts only master's own lines (QD19), and QD6's note no
  longer calls its own reading of the installed 092 "R1" (R1 reads only 5.18.108's changed files; QD6).
- **Cut 2 (13 Dec, §QF.14):** the driver refused it first — "Git reports 11 added and 41 changed, not 11 and 38" —
  as it must; partA's, partH's and partT's expectations moved to 41 changed, 492 kept, 52 at the pin (the two kept-list
  test files added to LEAVES), each asserted. The script differs from cut 1's only in those counts, the pin and the
  sha256 lists. **Derived twice on `f8881d4`, byte for byte the same: sha256 `3aeea3a7dee0b6e6…`, 16,463 lines, 349
  edits.** The rehearsal measures PERSONA on cut 2.
- **PERSONA measured, and the committed script (14 Dec).** The rehearsal's measuring mode (`REHEARSE_MEASURE108`, from a
  development snapshot of 5.18.107's chain run alone; MEASURE ONLY, never a record) built production's state on cut 2
  with K, Q and W.1 on in the files and the store row and stopped after its note: 52 ok, 0 FAIL. Both signatures read
  `cases=12 same=12 differs=- control=same base-ignores=no` — 5.18.105's carried value — measured on `f8881d4` on PHP
  8.3.6, because the rehearsal's container has no PHP 8.1 (the stand-in docker runs the host's php; production runs
  8.1.34). `persona108.py` wrote them into partT by asserted edits after a dry run. `control=same` is required (the
  control's prompt must not change either); `base-ignores=no` is the comparison's own proof that it sees a one-field
  difference (QD23). **Derived twice without `DERIVE_ALLOW_EXPECTED`, byte for byte the same: sha256
  `3aeea3a7dee0b6e6…`, 16,463 lines, 349 edits** — the interim build's bytes, because the measured value equals the
  carried one and the script's comment already says it is measured; only the driver's status moved from expected to
  measured. That is `scripts/deploy-5.18.108.sh`.
- **Cut 3 (14 Dec): derived again, and two guards held first.** The driver refused twice before it wrote anything:
  - **Z23** found a number of four or more digits that 5.18.107's script did not carry: cut 3's short commit id, `3767406`,
    which has no letter, as `f8881d4` had. The id is Git's, computed from the pin, so Z23 now leaves exactly that one token
    out of its comparison; every other new number is still refused (its planted-number weakened copy is still caught).
  - **partB's MEASURED** stood for cut 1's runtime tree, which counts `tests/fixtures/` in, and cut 3 changes a fixture.
    `measure108.sh` ran again on `3767406`: every value as on cut 1 (UG_PIN_SIGNATURE, EP_NOAI_PIN_UG, EP_NOAI_DONE, T1
    548/0, T4 20/0), its `771a3c1` control as measured on 27 Nov. MEASURED_ON moved to cut 3. PERSONA's rule leaves
    `tests/` out whole, so its measurement on `f8881d4` stands.
  **Derived twice on `3767406`, byte for byte the same: sha256 `e0851a10aeb3714d…`, 16,463 lines, 349 edits**; it differs
  from cut 2's script in four lines only — the pin (short, full, and the comment naming it) and `r108_revert.php`'s sha256.
- **The result on cut 1, interim** (`DERIVE_ALLOW_EXPECTED=1`), derived twice, byte for byte the same: sha256
  `c461ee9c71121484…`, 16,459 lines, 349 edits (after the fix check `15391b8e430e4541…`, 16,456 lines; before it
  `9b552e539220b0e4…`, 16,448 lines); partZ's Z1–Z24 and its 56 weakened copies, keepcheck108's K1–K7 with
  its 135 weakened copies and 19 pass controls, the folder check and `bash -n` all hold. Its two PERSONA values are
  5.18.105's, standing in until the rehearsal measures them (QD23).

#### QF.15.8 The rehearsal's record (18 Dec)

**In two parts** (amendment R2, `wip/rehearsal-5.18.108/design.md` §E), because a run from scratch needs about 18 hours
and this container ends a session at a hard 12.5 hours and was rebooted at other times; three attempts from scratch were
killed or stopped (the build notes).
- **Part 1, chain2:** 5.18.107's whole chain, from scratch and alone (13–14 Dec, `6cbd536`): 3,551 ok, 3 FAIL — known limit
  10's. No file the chain reads has changed since.
- **Part 2:** 5.18.108's own sections from chain2's end state, declared before it started (trial r3, 18 Dec 06:30–08:48
  UTC, `a5913ab`, the script `309111b`): **4,073 passed, 3 failed — the chain's three; 5.18.108's own 522 passed, 0
  failed.** Its first attempt (trial r2) failed six checks of 108-8 on one harness race, fixed in `eeefafa`; the script
  was not at fault.

#### QF.15.9 After the deploy: the `--after-only` and the owner's decisions (18 Dec)

- **Deployed 18 Dec, copy 19:33:49 UTC: PASSED, 239 ok, 0 failed.** The `--after-only` at 19:54:17 UTC: **157 ok, 1
  FAILED, 27 notes.** R19 (the quarantine) and ME-CA1 (the follow-up jobs) passed; the seven ladder steps that are on
  each PASS. The record is root `docs/07-change-control.md`, 5.18.108's entry.
- **The failure, QC-ON3:** both of the uCRM catalogue's standard quotations unusable. **Not the release's, proved:** the
  deciding code (`R/lib/UcrmQuoteLines.php`, `UcrmCatalogue.php`, `UcrmQuoteLinks.php`, `CrmApiClient.php`,
  `QuoteOrganization.php`) is byte-identical in `771a3c1` and `3767406`; `PublicPriceFeed` changed only `build()`, and
  `ShopCatalogue::accessoryNameKeys()` gives the same 20 keys under each release's own code and catalogue; the deploy
  scripts' probe is byte-identical; both releases' code gave byte-identical `offered()` and `standardFrom()` output over
  generated catalogues, and broken copies change it (controls). The 19:26 `--check`, before the copy, already read
  QC-N2 "2 defined, 0 usable".
- **The cause, uCRM's data:** products 6 and 7 repriced to 285,185 and 203,704 between 1 and 10 Dec, their service plans
  left at 329,000 and 249,000 (§QF.11 N-QF2; N-QF13). `planRules` refuses both plans (`price_differs`,
  `R/lib/UcrmQuoteLines.php:402-407`), and both products fall to the hardware loop and are refused as spelled like a plan
  (`like_plan`). Plans offered 5 → 3; the 18 Dec counts (8 plans, 56 products; 3 plans and 33 hardware offered; 17 bad,
  2 `like_plan`, 3 `plan_no_product`, 2 `price_differs`) are reproduced from that cause alone.
- **The owner's decisions, 18 Dec:**
  - **The price as billed.** New customers are quoted the plans uCRM bills, Residential 329,000 and Lite 249,000.
    **Supersedes QF-O13 and QF-O15:** no new plans, no rename, no archive. The owner sets products 6 and 7 to the plans'
    prices in uCRM, which should bring both plans and both standard quotations back without a re-save (their stored
    service-plan and product ids are unchanged), unless a hardware item in one also fails: `standardFrom()` stops at
    the plan, so that would not show until then. The `--after-only` then reads QC-ON3 again.
  - **No Support Charges** (*"if we are doing billed charges no need to put support charges"*). **Supersedes QF-O14.**
    `quote_fees_enabled` and `connection_quote_full_enabled` stay off: the full layout carries Support Charges on both
    kits (`assets/shop/catalogue.json`'s `fees`). Off, the pre-existing defect of §QF.10.4 stays: the assistant lists
    the Support Charges product under HARDWARE as a one-time item, and its product list skips no archived product
    (`R/lib/DishNetTools.php:413-418`), so archiving the product in uCRM does not remove it from the replies.
  - **New tax wording**, without "URA taxes and UCC charges". The sentence is `QuoteTaxLine::TEXT`
    (`R/lib/QuoteTaxLine.php:27`), printed under the Total by `R/webhook.php:3173` (a uCRM quote's WhatsApp summary),
    `R/lib/QuotationService.php:543` (the app and KYC quotes), `R/lib/PluginQuotePdf.php:494` and, switched on,
    `R/lib/ConnectionQuote.php:308`: a release changes it. The uCRM PDF template's clause 2 is the owner's, in uCRM. The
    assistant's three tax settings hold QF-O12's interim sentence, which names URA and is changed by settings alone.
  - **The Regulatory Fee stays a plain one-time line** (owner, 18 Dec: *"Plain fee line"*, over folding it into the
    kit price). The owner asked for simple wording that does not spell things out. The proposal keeps it short, names
    no tax office and still names the fee the customer pays: under every quotation's Total, "All prices are inclusive
    of all taxes."; the assistant's three tax settings, "Kit prices are inclusive of all taxes. Each kit also has a
    one-time Regulatory Fee." Both are designed for 5.18.109, with the strip lists that keep the old sentences out of
    the follow-up scan.
- **The second `--after-only`, 18 Dec 20:18:45 UTC: PASSED, 158 ok, 0 failed, 27 notes**, after the owner set
  products 6 and 7 to 329,000 and 249,000. QC-ON3: both standard quotations usable; the forms offer 5 plans again
  (20 not offered: 17 `bad`, 3 `plan_no_product`), as on 30 Nov. R19 and ME-CA1 pass.
- **§QF.16 is suspended.** As written it creates the new plans (QF-O15) and quotes Support Charges (QF-O14). Its
  redesign, with the wording, is 5.18.109's. A PASSED `--after-only` still prints §QF.16's steps by number: they are
  not to be followed.

### QF.16 The owner's steps, before and after the deploy (12 Dec; revised after the design review)

> **Suspended 18 Dec (§QF.15.9).** The owner chose the plan prices as billed and no Support Charges, which supersede
> QF-O13, QF-O14 and QF-O15. The steps below are kept as the record; they are not to be followed.

This replaces §QF.9's "After the deploy: one switch-on step" with the plan operation of QF-O15 and QF-O16 (§QF.11)
and §QF.12's amendments. §QF.9's steps 0–10 before the release are done or settled by the 11 Dec readings (§QF.11):
both fee products exist and pass step 5; there is no twin plan; the kit, Mini, mount and installation prices are read;
step 1's per-service pin is replaced by QF-O15's new plans; QF-O2, QF-O3 and QF-O9 are decided. Every act in uCRM below
is the owner's own, in uCRM's screen. No script in this repository writes uCRM. Send the **log file**, never the
terminal, after each command.

**Before the deploy:**

1. **N-QF13** (`scripts/part-e-readings.sh`, read only). It prints each plan's `isActive`, `archived`,
   `organizationId` and `public` flags as uCRM returns them, the surcharges defined, and the surcharges on the billing
   Residential and Lite services, as counts per surcharge and amount.
   - **The line to read first:** "archived exactly true … N". 5.18.108 leaves those plans out of the assistant's plan
     list and the website's price feed from the copy, on Uganda (§QF.12).
   - **If one of them is a plan Part Q's catalogue names** (`Residential (up to 350 Mbps)` or `Starlink Residential Lite
     ( up to 100 Mbps)`), the deploy waits for the owner's decision: from the copy, Part Q would refuse on every turn.
     The deploy's stage A refuses it too (QD18).
   - Whether uCRM returns an `archived` flag at all, and in what form (`true`, or `1`): only `true` counts, as in the
     staff forms (`lib/UcrmQuoteLines.php:300`). A form other than `true` is reported, and step 3c below waits for a
     decision, because an archived plan would then stay in the assistant's list.
2. **The deploy** (§QF.15), with both switches off. Nothing a customer reads changes at the deploy, except that an
   archived plan, if step 1 found one, leaves the assistant's list and, up to 10 minutes later, the feed.

**After the deploy: the switch-on, in one session, in this order.** It runs only after the deploy's `--after-only`
reads PASSED, and only once the two wording scripts of QD25 are built and rehearsed. The deploy prints these steps
after a PASSED `--after-only` while both switches read off, by step number, with no name and no amount (QD24).

0. **N-QF13 first** (read only, its log in `/root/dnb-sales`). Where it shows step 1's surcharge defined, or the two
   new plans under the exact names, that creation was done before (a rollback or a full switch-off keeps them) and is
   never done again: a second plan under one exact name makes Part Q refuse on every turn and the staff summary print
   whichever uCRM lists last (QD30), and a second surcharge leaves the monthly billing ambiguous. Where it shows the two
   renamed plans not yet archived, step 2c is still to do. Go on from the first act it shows undone. After a redeploy
   the deploy adds a capitals line: steps 1–4 *may* already be done.
1. **The surcharge.** Create one uCRM surcharge, "Support Charges", UGX 50,000, not taxable, no tax, its invoice label
   empty or equal to the name.
2. **The plans (QF-O15).**
   - a. Rename plan 3, "Residential (up to 350 Mbps)", to "Residential (up to 350 Mbps) – existing customers", and
     plan 2, "Starlink Residential Lite ( up to 100 Mbps)", to "Starlink Residential Lite ( up to 100 Mbps) – existing
     customers". Their 39 services stay on them and keep their price (QF-O9, QF-O13).
   - b. **At once,** create the two new plans with the **exact** names "Residential (up to 350 Mbps)", 1-month price
     285,185, and "Starlink Residential Lite ( up to 100 Mbps)", 1-month price 203,704; in the same organization as
     the old ones; not taxable, as the old ones are (N-QF2).
   - c. Archive the two renamed plans. **If uCRM refuses to archive a plan that services use,** stop: undo (below) and
     report; the switch-on waits for a decision.
   - **Keep a, b and c to minutes.** Between a and b no plan carries the exact names: Part Q's block refuses, the
     assistant lists the renamed plans at their old prices, and products 6 and 7 (spelled like the plans) stop being
     plan mirrors, so they show under HARDWARE and in the feed. Between b and c the old and the new plans are both
     listed.
   - **Check, after the caches:** N-QF13 again — the old plans read `archived` true (or are no longer listed at all,
     which uCRM 4.5.33 may do: UNVERIFIED until then), the new ones present and active, the surcharge listed at UGX
     50,000 "(equal to the product)". Then `scripts/dnb-ai-check.sh`: among the Residential and Residential Lite plans,
     only the two new ones, at 285,185 and 203,704, and neither "– existing customers" plan (the other plans stay
     listed as before); no product 6 or 7 under HARDWARE (after the 60-second catalogue cache). The public feed after its
     10-minute cache: the same. Products 6 and 7 already carry the new prices (§QF.11), so the staff forms' price check
     passes.
   - **Undo, at any point before step 5:** first take the exact names off the new plans — delete them where no service
     uses them, otherwise rename them (for example "… – withdrawn") and archive them — and only then rename the old
     plans back and un-archive them. Delete the surcharge if no service carries it. **Never undo by archiving alone:**
     the staff summary and 5.18.107 ignore `archived`, so two plans under one exact name would make Part Q refuse and the
     staff summary print whichever uCRM lists last. No customer's bill moves either way.
3. **The monthly billing check (QF-O3, as amended in §QF.12).**
   - The surcharge's price must equal the Support Charges product's price. N-QF13 prints both, side by side, and says
     "equal to the product" or "DIFFERENT from the product". The quotation reads the product; uCRM bills the surcharge.
   - **One test client whose only contact is a staff number and a staff e-mail:** a new service on the new Residential
     plan, with the surcharge added. Its upcoming recurring invoice shows the plan at 285,185 and Support Charges at
     50,000. If not, stop; the switch-on waits. Creating an active service sends the client a WhatsApp, a welcome
     e-mail and an app push, which is why the client holds only staff contacts.
   - **Then end and delete the test service before uCRM's next recurring-invoice run,** and check N-QF13: no test service
     remains on the new plans, and its invoice was never sent.
   - **From now on, staff add the surcharge to every new Residential and Lite service when it is activated.** No code
     checks this (§QF.13.5). N-QF13's third part counts, per plan, the billing services with and without it.
4. **The standard quotation records (QF-CK3).** Every standard record in force that carries a Starlink kit must name
   both fee products, with Support Charges at the quantity of the record's plan line. The owner adds any missing one on
   the uCRM catalogue screen, then runs the report again until it is clean.
5. **Switch on:** `quote_fees_enabled` 1, then `connection_quote_full_enabled` 1. `set_config` refuses the other order
   (§QF.8.1). Part Q (`connection_quote_enabled`) must read on; the deploy prints the second command only where it does.
6. **The wording** (QD25's save script, `scripts/qf-wording-switch-on.sh`; its restore is
   `scripts/qf-wording-restore.sh`): it keeps a copy of `ai_fact_kit_taxes`, `ai_fact_prices` and
   `connection_quote_tax_line` (QF-O12's interim sentence since 11 Dec) immediately before it saves §QF.8.2's
   switch-on texts, and refuses unless both switches read on. The two Knowledge Base rows are updated by the owner on
   their screen, as §QF.8.2 gives them, after the script.
7. **Checks:** run `--after-only` again (it now names the switch-on as changes since the deploy). Then §QF.9's
   switch-on checks (its sub-step 5): FEES in the report and no fee under HARDWARE; ask mode says the full layout builds
   (QF-CK1); QF-CK3 clean; the public price feed, at least 10 minutes after step 2c, lists no inactive or archived plan;
   the first chat, and the optional second, third and fourth chats, from a staff number. **A test uCRM quotation** is
   made only for the step-3 test client (staff contacts only), because the plugin WhatsApps every new quotation to its
   client: it must show Support Charges in "First month" and in "then". Part Q's own live tests (still unreported)
   are not a gate: this step exercises the same block in its full layout (QD26).

**A fault after the switch-on** (the block, the fees or the YES check): switch off `connection_quote_full_enabled`
alone (QD32). The assistant's quotation then goes to a colleague with a hand-over on each offer, and the FEES list and
the staff summary's monthly split stay right. Switching `quote_fees_enabled` off too brings back the pre-existing defect
(the fees listed under HARDWARE as one-time, and left out of the 5.18.107 block's totals; §QF.9 step 5).

**Switching off entirely** (before a rollback, QD14): `connection_quote_full_enabled` 0, then `quote_fees_enabled` 0,
each its own command, then QD25's restore of the kept texts after its typed `RESTORE`, and the two Knowledge Base rows
put back on their screen. **What that leaves:** the fees under HARDWARE as one-time again, and the 5.18.107 block
without them — the pre-existing defect. The plans and the surcharge stay: new customers keep the new plans and the
surcharge, and the assistant quotes the new plans' prices. The plan operation is undone only on its own, by step 2's
undo, and only if no new service uses the new plans.

### QF.R Review record

**Review 1: 13 confirmed findings and 19 minor findings, 10 Dec.** The integrator's rulings R1–R9 are applied as written. There is one line per finding: what changed, and where.

**Confirmed:**
- **C1** (YES alert on the default key; no call site for `escalateYes`): §QF.6.7; QF41b, QF70, QF74; MQF31, MQF34.
  - `escalateYes` is called on the sent path, and on the opt-out and uncertain paths with combined reasons. Review 3's M2 moved the sent-path branch from inside W:467's `if` to before it.
  - The owner copy uses `<key>:owner`. The test_handover_message anchor is kept. `F_reply.php:137` is added to the reflecting tests.
  - The verifier's severity (minor) is noted; the gaps are closed either way.
- **C2** (metadata double-encoded): §QF.6.1; QF40 raw-column case and control; MQF23. Stored as an array under the switch, read in both forms with `metaHas` plus a second decode, cite corrected to W:394.
- **C3** (Part H's "Hi" disables YES): superseded by R3, which is wider. The window survives every automatic message, not only `price_hi`. §QF.6.3, §QF.6.9; QF64, QF65; MQF24.
- **C4** ("UCC" in the tax line closes follow-ups; QF59 proves nothing): §QF.7.3; QF59 rewritten in `QF_followup.php`; MQF29.
  - Per R2, the tax sentence is kept, and the follow-up scan reads only the model's own words. The false claim in §QF.6.6 is removed.
  - The owner question the finding proposed is not needed after R2.
- **C5** (partial "then" from the fee alone): an all-or-nothing `$thenUnknown`; the twin key kept with a null price. §QF.5.2, §QF.5.3; QF23 with Support Charges, QF23c; MQF21.
- **C6** (plan dropped from the monthly figures): §QF.5.2; QF23b; MQF20.
  - The fee folds into Monthly only when a plan line is recognised. Otherwise there is no split, as today (R4).
  - The finding's "likely twin" claim stays UNVERIFIED, as the verifier ruled.
- **C7** (offer-time fee refusal is silent): §QF.3.6, §QF.8.1, §QF.7.1; QF73, QF62, QF75; MQF30.
  - Per R5, the flag is kept on a fee refusal, so the reply-time path gives the colleague line, the hand-over and the alert. A daily staff alert is added.
  - `set_config` refuses the wrong switch order. §QF.1 is corrected. QF32 uses two one-time fees.
  - The finding's "fall back to the 5.18.107 layout" option is rejected, as the verifier advised.
- **C8** (live block understates; "set it now" tax line): §QF.2.3, §QF.3.8, §QF.8.2, §QF.9, §QF.10.4; QF09.
  - Per R6, "set it now" is withdrawn, and the tax wording changes only in the switch-on step.
  - The live understatement is recorded as pre-existing, with no interim step. The 5.18.107 layout refuses while fees are on.
  - The verifier's interim wording is not used, because R6 forbids live changes before the release.
- **C9** (creating the fee products before the release): §QF.4.1, §QF.9 step 5 and the switch-on step, §QF.10.2 M-QF0, QF-O10.
  - Step 5 is read-only before the release. If absent, the products are created only inside the switch-on step. If they exist, the live defect is recorded.
  - The verifier's "switch fees on before creating the products" is replaced by R6's order: verify, then one switch-on step.
- **C10** (monthly promised before QF-O3): §QF.9 step 9, §QF.10.5 QF-O3. Per R7, QF-O3 gated the whole switch-on step, named every reader, and had an owner check on a recurring invoice. The owner answered it on 10 Dec. The check is kept inside the switch-on step.
- **C11** (same UCC effect; YES replies lack H-08): §QF.6.6, §QF.8.1, §QF.10.3; QF75.
  - The follow-up fix is R2's (§QF.7.3). The two YES replies get the H-08 rule, in `set_config` and at read time. N-QF11 sizes the live effect.
  - R2 narrows the finding's "inbound rows only" option to "the model's own words", so a colleague's own words still count.
- **C12** (website publishes inactive plans; a rename keeps 329,000 public): §QF.5.6, §QF.9 step 3; QF28; MQF33.
  - Step 3 deletes an unused twin, or renames it, with a feed check. The feed gains an inactive-plan filter under the switch. N-QF10 counts by plan id.
  - The `public_price_exclude` half of the verifier's fix is dropped, because that key has no writer (M14).
- **C13** (payment before a quotation; "I have paid" unhandled): §QF.2.3 item 6, §QF.3.3, §QF.6.11, §QF.7.2; QF04, QF72; MQF28. Per R1:
  - the lead-in `PAY_LEAD`;
  - a payment-claim check that reuses the e-mail phrase list and the hand-over path (Review 2 replaced the phrase list by S2's own test);
  - a prompt sentence;
  - N-QF12.

  Part K's existing payment detection is recorded as the path after the uCRM quotation.

**Minor:**
- **M1** (`cq` from the final reply): set only on the guard's safe path. §QF.6.1; QF40b; MQF26.
- **M2** (Q08 and test_shop_part1 break): both named and re-pointed. §QF.4.6; QF16; M-QF1.
- **M3** (test_quote_summary anchors): every anchored line kept byte for byte; the switch logic is on new lines. §QF.5.7; QF27.
- **M4** (no way to pick the website variant): `build(…, $surface)` with every caller named; `layout` marked on each option. §QF.3.1, §QF.3.5; QF15.
- **M5** (history cut at 400 characters): §QF.6.10, §QF.10.4. Recorded as a limit, not changed. Feeding the model a summary of `cq` would be a new prompt input this part does not need: the code check handles the main path.
- **M6** (fee prices missing from `permittedPrices()`): added, with Mf × 1 to 12. §QF.7.1; QF34.
- **M7** (FEES list with a missing or duplicate fee): an unconfirmed entry, "to be confirmed", no prices carried, no F or Mf sums. §QF.4.5, §QF.7.1; QF13b, QF30, QF32.
- **M8** (`BrainContext::CONTRACT` not updated): three fee leaves added; `ShopBotPayload` left as it is, and recorded. §QF.4.5, §QF.10.4; QF17.
- **M9** (the feed needs a data directory; two callers; shared cache): applied to the inactive-plan filter, the only feed change left. §QF.5.6; QF28.
- **M10** (alert wiring; one key swallows the central copy): the same fix as C1. §QF.6.7; QF41b.
- **M11** (an identity change hides the quotation): the `cq` row is read in any epoch; the model's loss of history is recorded. §QF.6.3 condition 4, §QF.6.9, §QF.10.4; QF69; MQF32.
- **M12** ("send it here" while the summary comes from the support line): the texts say "on WhatsApp". §QF.6.6, §QF.6.11.
- **M13** (the fee's "then" from the quote line; a quantity mismatch): "then" uses the product price (R4), and a quantity mismatch prints no split. §QF.5.2; QF23e, QF24b; MQF22.
- **M14** (the website never shows fees as cards; `public_price_exclude` has no writer): the §QF.5.6 rationale is corrected, and the fee exclusion and the owner step are dropped. §QF.5.6, §QF.8.2, §QF.9.
- **M15** ("every Starlink connection"): the heading is "charged with every kit" and the per-line wording "with each kit", and the same in `ai_fact_prices` and the money rule (R8). §QF.4.5, §QF.8.2; QF30.
- **M16** (the PDF says "Nothing is added on top"): an owner step and QF-O7. §QF.9 step 6, §QF.10.4, QF-O7.
- **M17** (📧 is the first contact with an e-mail): the description is corrected and recorded as a limit, not changed. §QF.2.2, §QF.3.3, §QF.5.4, §QF.10.4.
- **M18** (YES skips Part L's lead): the check moves after `captureContact()`. §QF.6.2, §QF.6.9; QF71; MQF27.
- **M19** (YES after the model's own question): handled as condition 7, which also covers later model replies. §QF.6.3, §QF.6.5; QF66, QF67; MQF25. The finding's fix was to record `cq.yes` only when the text has no "?". It is replaced by a check at YES time, so the window itself is not lost (R3).

**Also changed by the rulings:**
- The customer's quotation number is replaced by "the 10 Dec staff quotation" throughout.
- §QF.1 gains the order of operations and the pre-existing defects (R6).

**Review 2 (6 confirmed + 13 minor, 10 Dec).** The integrator's rulings S1–S6 are applied as written. No finding was refuted. One line per finding: what changed, and where.

**Confirmed:**
- **C1** (the payment check cannot fire after a YES: condition 5's `escalated` clause): per **S1**, the payment check now applies only while no hand-over has happened, with conditions 1–6 and 3b.
  - After a hand-over the message goes to the model and the person sees it in the Inbox.
  - The claim "a hand-over does not end it" is removed. Condition 5 now names `judge()`'s fourth clause.
  - Where: §QF.1, §QF.6.3, §QF.6.11, §QF.10.4; QF72 rewritten; MQF35.
  - The finding's fix (treat `escalated` as a pass, plus a once-per-quotation guard) is not used: S1 rules the other way, and the hand-over then ends the window by itself.
- **C2** (R3: a uCRM quotation only pauses the window): per **S3**, condition 3b, `QuoteInPlay::sentAfter()`, ends the window for good when a uCRM quotation was sent after the AI's, in any status, for both checks.
  - Where: §QF.6.3, §QF.6.9, §QF.6.11, §QF.10.2; §QF.10.3 (N-QF6 reads `quote_tracking_enabled`); §QF.10.4 (the "Part K off" limit replaced by the narrower 48-hour one); QF76; MQF36.
  - The verifier's severity (minor) is noted; S3 binds either way.
  - Review 3's M12 records that 3b implements S3 as "sent on WhatsApp to this phone".
- **C3** (the same defect as C1, found from the money lens): resolved by the same S1 change. §QF.6.11; QF72's "after a YES hand-over" case now expects the model; MQF35. The "second claim" question the verifier left open is answered: the first payment hand-over ends the window, so a second claim goes to the model.
- **C4** (the reused `payment_claim` phrases match questions): per **S2**, a WhatsApp-specific `PaymentClaim::match` replaces the reuse.
  - It refuses any "?", any question, conditional or negation word, and more than 80 characters.
  - It accepts only whole-message completed forms or an ID-shaped token.
  - Where: §QF.6.11; QF77 with the four questions and more; MQF37; N-QF12 counts by group.
  - The ID shape is generic and Airtel's format is recorded as UNVERIFIED, because S2 asks for a shape and the standing rule forbids guessing the real one.
- **C5** ("UCC charges" in the price fact closes follow-ups through the model's words): per **S5**, the recommended `ai_fact_prices` carries no "UCC" and no other word on `ESCALATION_WORDS`, checked with the released scan.
  - As the finding proposed, the own-words prefix is also stripped of every verbatim operator text and the three fixed tax constants.
  - The paraphrase limit is recorded, and §QF.1 no longer overstates R2.
  - Where: §QF.1, §QF.7.3, §QF.8.2, §QF.10.4; QF59 extended; MQF38.
  - The verifier's correction is applied: the live value has named UCC since 27 Sep (docs/42 §11), so the change removes the word rather than adding it. Its severity (minor) is noted.
- **C6** (the switch-on does not wait for QF-O2): per **S4**, the switch-on waited for the owner's answer on the Mini option: the kit and mount prices as sold, and Support Charges on Mini.
  - Where: §QF.1 order of operations, §QF.3.4, §QF.4.1, §QF.9 step 10 and the switch-on conditions, §QF.10.5 QF-O2; QF78.
  - The finding's "refuse Option 2 at Mini" is rejected, as the verifier advised: a fee refusal refuses both options, and O11 requires both.
  - The owner answered QF-O2 on 10 Dec (same Support Charges). The prices as sold remain a switch-on condition.

**Minor:**
- **M1** (condition 7 reads Part H's "Hi" as a model reply): a model reply is defined as a row the worker stored, and the "Hi" and the holding line are excluded. §QF.6.3 condition 7; QF64b; MQF39. Review 3's M5 narrowed the definition to rows with `own_len`.
- **M2** (the split hands the builder entries with no id or count): each entry carries `status`, `count` and `id`, and `build()` refuses by status. No raw fee row is kept under any key. §QF.3.6, §QF.4.5; QF06, QF13b; MQF5 rewritten.
- **M3** (`test_shop_part1.php:76` counts 19 missing): the fee skip moves into `ShopCatalogue::resolve()`, so the shop and the page need nothing and the 19 holds. §QF.4.6, §QF.10.2; QF16.
- **M4** (a policy-refused YES or payment turn loses the YES): `refusedByPolicy()` gains an optional `$yes`.
  - A non-silent reason calls `escalateYes`, and a silent reason logs and sends one `notify` on the turn's key.
  - W:270's anchored line is unchanged.
  - Where: §QF.6.7, §QF.10.2; QF70; MQF34 extended.
- **M5** (step 3's feed check contradicts its rename branch): split into a check before the release (a twin still at the stale price carries the new name) and a check after the switch-on (no inactive plan, QF28). §QF.9 step 3 and switch-on sub-step 5.
- **M6** ("a YES creates or updates the lead"): `captureContact()` only creates, and only at Part N's count with §G.2's predicates. §QF.6.2, §QF.6.9; QF71 pinned at the count with its below-count control.
- **M7** (`tools/ai_eval.php` misses the split): it is the fourth caller. §QF.4.5, §QF.10.2; QF13c.
- **M8** (the recurring-billing check proves presence, not amount): the billed amount must equal the product's price.
  - Where: §QF.9 step 9 and the switch-on, §QF.10.4, QF-O3.
  - After the owner's QF-O3 answer, the comparison is the switch-on's sub-step 2b, which stops on a difference.
- **M9** (switching off reintroduces HARDWARE "one-time"): the switch-off step states what it leaves behind.
  - Products created at the switch-on are recorded, and deleted on switching off when no quotation uses them; otherwise the reintroduced defect is named.
  - Where: §QF.9 sub-step 2 and switching off, §QF.10.4.
- **M10** (the website's monthly figures leave out Support Charges): recorded as a limit, and a new owner question, QF-O12, is added rather than folded into QF-O7, because it is a separate website decision. §QF.10.4, §QF.10.5.
- **M11** (own-kit customer with a plan: Support Charges undecided): "buys none" is removed as a statement of fact.
  - The FEES line and the money rule leave an own-kit customer to a colleague, and QF-O11 is added.
  - Where: §QF.4.5, §QF.8.2 (`ai_fact_prices` ties the charge to "its plan"), §QF.10.4, §QF.10.5; QF30.
- **M12** (steps 2 and 4 change the live figures; "its behaviour does not change"): the claim is replaced by the actual effect, exactly the two fees understated until the switch-on.
  - The owner chooses when to do steps 2 and 4 (QF-O10 (b); switch-on note before sub-step 3).
  - Where: Status line, §QF.1, §QF.8.2, §QF.9 rule and step 4, §QF.10.4, §QF.10.5.
  - The finding's "about 6,185 today" is not used: which plan the live assistant reads today is UNVERIFIED (§QF.2.3 item 4).
  - Review 3's M9 corrected the comparison with the staff summary.
- **M13** (YES normalising loses "YES-1", "yes,2", "Yes1", keycaps): a keycap becomes its digit, punctuation is replaced by a space, "yes1" is accepted, and any "?" in the raw text is not a YES. §QF.6.4; QF41c; MQF40.

**Review 3 (4 confirmed + 13 minor, 10 Dec).** No finding was refuted. Every finding is applied, except where an owner's answer made its branch moot. One line per finding: what changed, and where.

**Confirmed:**
- **C1** (condition 7 cannot see doc 77 Part N's appended name-and-email question, so a "Sure" to it is taken as a YES): the verifier's corrected fix is applied.
  - The worker records `lead_ask: true` on a reply row where Part N appends its question. Condition 7 counts that row as asking a question, with a body-tail fallback for old string-form rows. `own_len` is not widened.
  - §QF.6.5's bound now names Part N's question, and §QF.6.9 explains the path.
  - Where: §QF.6.1, §QF.6.3 condition 7, §QF.6.5, §QF.6.9, §QF.10.2 (after Part N); QF66b with two controls; MQF42.
  - The verifier's severity (minor) is noted.
- **C2** (fee products pass whatever their taxable flag and invoice label): the staff forms' every-line rule (`badProduct`) is added to `FeeProducts::split` with `nameKey`, as the verifier specified.
  - A new status `unfit`, with `why`, gives a fee refusal with its own code. `whQuoteFees` applies the same rule. N-QF1 reads `taxId` and the invoice label.
  - Step 5 states the conditions and stops on a failure. Switch-on sub-step 2 creates the products not taxable, with no tax and no other label.
  - The kit, mount and installation rows' unchecked tax flag is recorded as a limit, and N-QF3 reads it.
  - Where: §QF.3.6, §QF.4.5, §QF.5.1, §QF.5.2, §QF.9 step 5 and sub-step 2, §QF.10.3, §QF.10.4; QF06, QF13b, QF23f; MQF43.
  - The verifier's severity (minor) is noted.
- **C3** (nothing makes the uCRM quotation after a YES carry the two fees): the verifier's corrected fix is applied.
  - QF-CK3 also checks both fee products and the Support Charges quantity, and is a switch-on condition run in the switch-on session (sub-step 2c).
  - N-QF5 prints, for each record, whether it carries each fee.
  - The YES and payment alert reasons say "with the Regulatory Fee and Support Charges".
  - §QF.4.1's "cannot drift apart unseen" is reworded. Two limits are recorded: a quotation without the fee lines is lower, and QF-CK3 checks only the editable templates.
  - Where: §QF.1, §QF.4.1, §QF.6.7, §QF.6.11, §QF.9 sub-step 2c, §QF.10.1 QF-CK3, §QF.10.3, §QF.10.4.
  - The finding's premises are corrected as the verifier ruled: the records' contents are UNVERIFIED until N-QF5, and Send Quotation only pre-fills from a record.
- **C4** (QF-O2 could be answered "no Support Charges on Mini", with no design path): **made moot by the owner's QF-O2 answer** (same Support Charges, UGX 50,000 every month, on Mini).
  - The "different amount" branch is removed, and the "none on Mini" branch is not designed. The texts saying "every kit" are now true.
  - A later change for one kit is recorded as a known limit: a catalogue edit with a release, together with those texts and the guard.
  - QF78 now pins both fee slugs on both kits, with MQF46.
  - Where: §QF.1, §QF.3.4, §QF.4.1, §QF.4.5, §QF.7.1, §QF.9 step 10, §QF.10.1, §QF.10.4, §QF.10.5.

**Minor:**
- **M1** (a hand-over on the quotation's own turn is invisible to conditions 5 and 6 at one-second resolution): two changes.
  - No `cq` is recorded on a turn that hands over (`<<ESCALATE>>` or `<<QUOTE>>`).
  - Condition 6 compares with `>=`. Condition 5's strict comparison is `HumanTakeover`'s own and is not changed.
  - Where: §QF.6.1, §QF.6.3; QF72b; MQF44.
- **M2** (the YES branch inside the anchored `if` breaks `test_handover_message.php`; other anchors not named): the sent-path branch is placed before the anchored line, with `escalate` false on a YES or payment turn. The opt-out and uncertain branches are new statements with their own `return`.
  - XM3, XM4, XM5, CQM10 and CQM31 are named. The website flag is a new line after CQM31's anchor.
  - Where: §QF.3.6, §QF.6.6, §QF.6.7, §QF.7.2; QF74b; MQF50.
- **M3** (the new QUOTATION sentences reach the website prompt): the YES, payment and "how to pay" sentences are gated to WhatsApp. The website gets its own wording matching `WEB_CLOSING`, following doc 77 §G.3.5's own gate. §QF.3.7, §QF.6.9, §QF.7.2; QF31b; MQF47.
- **M4** (`threadText` has no configuration but must strip `operatorText($config)`): it takes `array $config = []`, passed by both callers. §QF.7.3; QF59.
- **M5** (condition 7's "row stored before the switch-on" clause cannot be decided): dropped. A model reply is an assistant row with `own_len`; photo, document, flyer and fallback rows are named as excluded. §QF.6.3 condition 7; QF64b.
- **M6** (a reference token can never hold the "." or "-" item 5 allows): payment normalising keeps "." and "-" between letters or digits. §QF.6.11; QF77 ("ref MP210.1234X"); MQF48.
- **M7** (the released class classifies the fourth question as `schedule_request`): the rationale now says each question contains a `payment_claim` phrase and passes the substring test. The released class returns `payment_claim` for three and `schedule_request` for the fourth. §QF.6.11; QF77 pins it.
- **M8** (the recommended `ai_fact_kit_taxes` tells a customer the UCC charges are inside a bare kit price): settled by QF-O1.
  - The recommended note says the fee comes on top of the kit price and names no UCC charge.
  - Under `quote_fees_enabled`, an unset key reads `KitTaxNote::FEE_NOTE`, never the false default.
  - Where: §QF.1, §QF.3.3, §QF.8.2, §QF.10.4; QF30b, QF59; MQF49.
  - The finding's "make the switch-on wait for QF-O1" is not needed: QF-O1 is answered.
- **M9** (§QF.9 misstated the gap before the switch-on): restated and recomputed.
  - Against the live AI block, the staff summary reads 487,036 higher on One-time and Total, and the same on every monthly figure. Both leave out the 50,000.
  - Before step 4, the AI's one-time can read above both: 968,964 above the true figure and 918,964 above the staff summary.
  - Where: §QF.9 the rule, §QF.10.4.
- **M10** (repeated or courteous YES messages fall to the model): normalising gains three steps:
  - repeated burst lines count once;
  - a run of yes words becomes one;
  - the payment grammar's greetings and courtesy words are removed.

  The swallowed-fallback risk is recorded. Where: §QF.6.4, §QF.6.5, §QF.6.9, §QF.10.4; QF41d; MQF41.
- **M11** (the transaction-ID shape matches a currency amount): a token needs at least two letters, counted without a leading currency word or an "x" between digits. Where: §QF.6.11; QF77 null cases; MQF45; N-QF12 counts amount-shaped tokens apart.
- **M12** (the alerts state as fact that no uCRM quotation was sent since; S3 narrowed silently): both reasons now say "no uCRM quotation sent on WhatsApp to this number is known since", and "so that is true when it is sent" is dropped.
  - Condition 3b records that it implements S3 as "sent on WhatsApp to this phone". A created but unsent quotation leaves no WhatsApp send evidence for `sentAfter` to read.
  - Where: §QF.6.3, §QF.6.7, §QF.6.11, §QF.10.4.
- **M13** (the switch-on's third test asks a payment question first, which the sales role hands over): the third chat now asks a non-payment question first and checks the Inbox before "I have paid". A fourth chat checks the post-hand-over path: the model, and no `:paid:` alert. Where: §QF.9 sub-step 5.

**Owner's answers (10 Dec).** One line per item: what changed, and where.
- **QF-O1** (decided: the Regulatory Fee is the UCC registration fee):
  - the block keeps `QuoteTaxLine::TEXT`, true beside the fee line;
  - `ai_fact_kit_taxes` and `ai_fact_prices` name the fee as the kit's registration fee with no escalation word (S5);
  - `KitTaxNote::FEE_NOTE` replaces the false default under the switch;
  - TBC_REGULATORY and TOTAL_TO_GET_CONNECTED get recommended wordings, with no figures, edited in the switch-on step;
  - the "if QF-O1 finds" and "until answered" branches are removed.

  Where: §QF.1, §QF.2.3, §QF.3.3, §QF.8.2, §QF.9 sub-steps 1 and 4 and switching off, §QF.10.4, §QF.10.5; QF30b, QF59.
- **QF-O2** (decided: Mini carries the same Support Charges, UGX 50,000 every month): one fee product on both kits. The second-fee-item and "none on Mini" branches are removed, and a later change is a known limit. The Mini kit and mount prices as sold are still read (N-QF3) before the switch-on. Where: §QF.1, §QF.3.4, §QF.4.1, §QF.4.5, §QF.7.1, §QF.9 step 10 and conditions, §QF.10.2, §QF.10.4, §QF.10.5; QF78.
- **QF-O3** (decided: uCRM already bills Support Charges every month): the switch-on no longer waits on a question. One confirming check, a test client's recurring invoice at the product's amount, becomes switch-on sub-step 2b. Where: §QF.1, §QF.9 step 9 and sub-step 2b, §QF.10.4, §QF.10.5.
- **QF-O4** (recommended default, not changed by the owner, 10 Dec): the hand-over routing. §QF.6.7, §QF.10.5.
- **QF-O5** (recommended default, not changed by the owner, 10 Dec): 72 hours. §QF.6.1, §QF.10.5.
- **QF-O6** (recommended default, not changed by the owner, 10 Dec): English only. §QF.6.4, §QF.10.5.
- **QF-O7** (recommended default, not changed by the owner, 10 Dec): keep "Transport is charged extra." and remove "Nothing is added on top." in uCRM's template. §QF.3.3, §QF.8.2, §QF.9 step 6, §QF.10.5.
- **QF-O8** (recommended default, not changed by the owner, 10 Dec): the default fixed texts. §QF.6.6, §QF.6.11, §QF.10.5.
- **QF-O9** (decided: existing customers keep their current price):
  1. N-QF10 counts services per plan, inactive plans included, with their own-price count and what they bill.
  2. The owner pins each service's price in uCRM by hand. The field name is UNVERIFIED, with how to recognise it.
  3. Two or three upcoming invoices are checked before and after.

  If uCRM cannot pin a price, the plan change waits. Never a bulk tool from us that writes uCRM. Step 2 now follows step 1's after-check. Where: §QF.1, §QF.9 steps 1–2 and conditions, §QF.10.3, §QF.10.4, §QF.10.5.
- **QF-O10** (recommended default, not changed by the owner, 10 Dec): ship as soon as possible. With QF-O2 and QF-O3 answered, no owner question gates the switch-on. (b) stays the owner's choice, with step 1 before step 2. Where: Status line, §QF.1, §QF.9, §QF.10.5.
- **QF-O11 and QF-O12** were not answered on 10 Dec and stay open. Neither gates the switch-on. §QF.10.5.

**Review 4 (8 confirmed + 12 minor, 10 Dec).** No finding was refuted. The integrator's ruling T1 governs C1–C7: the plan-price change is not written as a fixed recipe before the facts are read. One line per finding: what changed, and where.

**Confirmed:**
- **C1** (QF-O9 assumed the plans still at 329,000 / 249,000; the record says they may already carry D3's prices): per T1, §QF.9 step 1 is read-only readings first (N-QF2, N-QF10), with the case "already repriced": D3 has reached those customers, the owner is told and decides. The "Why" line is no longer stated as fact. The verifier's severity (minor) is noted. §QF.1 (D3, QF-O9, order of operations), §QF.9 rule and steps 1–2, §QF.10.5 QF-O9 and QF-O10.
- **C2** (a pin that does not hold is seen only after step 2; no revert; N-QF10's field has no control): per T1, step 2 is designed from the facts and reviewed. It must show its protection works on something no customer is billed on, read services named by id straight after the change, and undo by putting the plan's previous price back. N-QF10 counts an own-price field only with a control, else NOT READABLE. §QF.9 step 2, §QF.10.3 N-QF10, §QF.10.4.
- **C3** (a service's billed amount may include a discount, Support Charges or tax): N-QF10 reads the plan line, never the invoice total or `totalPrice`, and counts discount, Support Charges and tax rows. Step 2 keeps a protected service at the plan line's own price, before any of those, and compares invoices line for line. §QF.9 steps 1–2, §QF.10.3.
- **C4** (customers sold at D3's price since 23 Nov would be pinned at the old one): N-QF10 splits by start before or after 23 Nov and by billing status. That group is never kept at the old price by default. §QF.9 steps 1–2, §QF.10.3, §QF.10.5.
- **C5** (no branch for a plan already at D3's price): the same change as C1, and §QF.2.3 item 4 says why the 30 Nov check settles nothing (`plan_twin` before `price_differs`). §QF.2.3, §QF.9 step 1.
- **C6** (the switch-on could go ahead with the plans at the old price): per T1, neither the release nor the switch-on depends on the plan operation. What the customer then sees is stated: the AI's Monthly and the staff summary's "then" read the same plan and show the same price. Doing the plan operation first is recommended, and sub-step 5 records the plan prices. The finding's new switch-on condition is not added, as T1 rules. The verifier's severity (minor) is noted. Status line, §QF.1, §QF.9 step 2, the switch-on conditions and sub-step 5.
- **C7** (Support Charges corrections and 2b could change existing invoices unseen): how existing invoices carry Support Charges becomes a required reading (step 9, N-QF10). 2b never moves an existing service's recurring charge, only the product, and only to the decided 50,000. A step-5 correction of a product existing invoices draw on gets step 2's before/after check and undo. The verifier's severity (minor) is noted. §QF.9 steps 5 and 9, sub-step 2b, §QF.10.3, §QF.10.4.
- **C8** (the plans' taxable flag is not read): N-QF2 reads each residential plan's taxable flag and tax keys. A known limit beside the kit rows' one names the plans under the tax sentence, with the 26 Sep measurement to be re-read. The verifier's severity (minor) is noted. The optional code refusal of a taxable plan is not added. §QF.10.3, §QF.10.4.

**Minor:**
- **M1** (the opt-out block would repeat XM7's anchor): the block logs its own line; XM7 is named. §QF.6.7; QF74b.
- **M2** (keying `AlertService::handover` would move a `test_sales_numbers.php` anchor): the keyed path is a new early branch, and the anchor is added to QF74b. §QF.6.7; QF74b.
- **M3** (normalising turned "I've" into "i ve"): a straight apostrophe between letters is kept. QF77 gains "We've paid" and "I haven't paid"; MQF51. §QF.6.11.
- **M4** (`set_config`'s help texts still recommend the UCC wording): reworded in M-QF4; QF59 scans them. §QF.10.1, §QF.10.2.
- **M5** (N-QF10's own-price field has no reader): the field is named and counted only with a control, else NOT READABLE (with C2). §QF.10.3.
- **M6** (the tax sentence is false on a kit quotation without the fee line): a known limit, and step 6's reasoning is scoped to quotations that carry the line. The optional QF-CK3 wording is not added. §QF.9 step 6, §QF.10.4.
- **M7** (a plan + Support Charges quotation would lose its monthly line): under the switch the First-month line no longer needs `$hwTotal > 0`. §QF.5.2; QF23g; MQF52.
- **M8** (an amount with the currency after it read as a transaction ID): the currency word is ignored at the end too. §QF.6.11, §QF.10.3 N-QF12; QF77; MQF45.
- **M9** (the same apostrophe defect as M3): the same fix, and QF77 gains the curly "I’ve paid".
- **M10** (the live payment fact invites a prospect to pay now): the WhatsApp QUOTATION paragraph gains a "how to pay" sentence; `ai_fact_payment` is not reworded, because `tools/ai_facts.php --uganda` writes it. §QF.7.2; QF31.
- **M11** (TOTAL_TO_GET_CONNECTED added Support Charges for an own-kit customer): both texts are scoped to a customer who buys a kit (QF-O11). §QF.8.2.
- **M12** (QF02 fixed Lite in Total): Total = K + M + 687036 + Lite. §QF.10.1.