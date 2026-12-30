# Part FW: plain quotation wording, the Regulatory Fee as one plain line, no Support Charges (design, draft 3, 19 December 2026)

**Status, 20 December 2026:** in the 5.18.109 release, cut 1 `d8aa5ce` (local; docs/81 §R.5), not deployed; the
deploy script's design is docs/81 §R.6.
**Status, 19 December 2026 (later):** BUILT in the 5.18.109 build (milestone M5, §FW.9), not deployed. Three owner
decisions came after this design and change it where §FW.9 says: A-19 (O-8, the release's scope), O-9 (the fee's amount in
the three tax texts now, done on the server) and O-10 (Part FW's sentence carries the amount). The text below is the design
as reviewed; §FW.9 is what was built.

**Status (draft 3):** DESIGN ONLY. Nothing is built, and nothing changes on the server or in uCRM. Draft 3 takes review 2 (21
findings, 1 of them major), after draft 2 took review 1 (21 findings, 7 major; §FW.8). It rests on the owner's decisions
of 18 December (FW-D1…FW-D4) and their answers of 19 December to FW-O1…FW-O7 (§FW.4), and on two read-only research
passes over the deployed release (`wip/design-fee-wording/research-18dec.md`, kept verbatim).
- **Still open:** the readings of §FW.5, which come before the build. The owner decided FW-O8 on 19 Dec (§FW.4). N-FW1 and N-FW2 can each send the design back to the owner.
  They were read on the server on 19 Dec 07:12 UTC (§FW.5.2). N-FW2 and N-FW1 went to the owner, who answered the same
  day (§FW.4, FW-R1, FW-R2): **the design stands as written.** Next: the owner's steps 1–3 (§FW.3.10), which need no
  release, and the build inside 5.18.109.
- Proposed for **5.18.109**. The owner: *"5.18.109 ok continue"*. The record already places Parts H, S, N, L, E and V/U
  there (`docs/07-change-control.md:17432`, `:17542`), and Part XT (`docs/78-uganda-no-auto-reply-tag-5-18-109-design.md`).
  §FW.3.9 gives the rules where Part FW meets them.
- Uganda only. South Sudan stays byte for byte as it is.
- Part FW **revises Part QF** (`docs/77-uganda-quotation-fields-5-18-108-design.md`, deployed 18 Dec with its two
  switches off). It supersedes docs/77's QF-O13, QF-O14 and QF-O15, and its switch-on (§QF.16), which §QF.15.9 suspended.

**Asked for** (the owner, 18 Dec, after 5.18.108's deploy, verbatim; all of it is in `wip/design-fee-wording/owner-decisions.md`):
- on the plan price: *"329,000 (as billed)"*, then *"ok let me make it simple let me put correct priceing on thodes
  products"* (done 18 Dec);
- *"if we are doing billed charges no need to put supoprt charges and also if possible lets remove ucc and ura charnges
  are included design some better wording"*;
- on the proposed sentences: *"make is simple wording try to not metioned clearly"*. That can be read two ways: do not
  name the tax offices clearly, or do not spell the fee out. The wording meets the first and not the second: it is short
  and names no tax office, and it still names the fee the customer pays (§FW.4, FW-D3). The owner approved the exact
  words on 19 Dec (FW-O7);
- on the Regulatory Fee: *"Plain fee line"* (rather than folding it into the kit price).

**Paths.** `R/` is `dishnet-hybrid-sudan/` at `3767406` (5.18.108, deployed). Paths that start `docs/`, `scripts/` or
`wip/` are from the repository root. "Research Ix / Mx" is an item of `wip/design-fee-wording/research-18dec.md`; "C"
and "O" numbers are review 1's (`wip/design-fee-wording/review1.md`). Each carries its own file:line evidence.

**Names.**
- **The quotation line** is `QuoteTaxLine::TEXT` (`R/lib/QuoteTaxLine.php:27`), printed under the Total of every Uganda
  quotation.
- **The three tax settings** are `ai_fact_kit_taxes` (the kit note), `ai_fact_prices` (the PRICES fact) and
  `connection_quote_tax_line` (the tail of the live assistant quotation). All three hold QF-O12's **interim sentence**
  since 11 Dec 05:25 UTC (142 bytes, sha256 prefix `bd5a8cbf75be`; read again 18 Dec 19:21).
- **The live block** is Part Q's 5.18.107 layout (`ConnectionQuote::render()`, `R/lib/ConnectionQuote.php:221-255`). **The
  full layout** is 5.18.108's `renderFull()`, behind `connection_quote_full_enabled`, which is off.
- **The fees** are the uCRM products "Regulatory Fee" (UGX 437,036, unit "Time") and "Support Charges" (UGX 50,000, unit
  "Monthly"), as N-QF1 read them (docs/77 §QF.11). No client, name or phone number appears in this document.

---

## FW.1 The answer

**Yes, and most of it is already built.** 5.18.108 shipped Part QF's fee handling switched off. Part FW keeps it, takes
Support Charges out of it, and replaces three sentences:

| The owner asked | Today, on the live server | After 5.18.109 |
|---|---|---|
| No "UCC and URA" in quotations | Every quotation ends "All prices include all taxes — URA taxes and UCC charges are already in them." (`QuoteTaxLine::TEXT`, four printers; Research I1–I6) | "**All prices are inclusive of all taxes.**" from the copy. The owner pastes the same sentence into uCRM's PDF clause 2 |
| No tax office in the assistant's words | The three settings say "Kit prices include URA taxes. …" | "**Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit price.**" Written right after the deploy, whatever the switches read (FW-O7, FW-O3) |
| No Support Charges | The assistant lists "Support Charges — 50,000 one-time" under HARDWARE and may add it into a total (Research I13, M10) | Withheld everywhere the assistant, the public feed, the shop, the tools API and the plugin's hardware import read, from the copy |
| The plan price as billed | Already so: the live block's Monthly is the service plan's price | Unchanged: 329,000 / 249,000 |
| The Regulatory Fee as one plain line | The live block leaves it out of both totals. Only the tail sentence names it, with no amount (Research I12, M15) | After the switch-on: its own priced line, counted in One-time and in the Total |

The old wording also causes two problems the owner did not ask about, and the design fixes them too (§FW.3.5, §FW.3.6):
- **Follow-ups closed on "UCC".** The scan closes an enquiry follow-up as escalated when the thread contains "ucc". N-QF11
  counted 314 of 321 such closings in 30 days whose first matched word was "ucc". The new wording stops new ones. The
  messages already sent keep closing follow-ups unless the scan learns to skip the plugin's own fixed sentences. How many
  that would bring back is N-FW5's to measure.
- **The prompt's "a regulatory or UCC charge"** invites the model to write "UCC" itself.

---

## FW.2 What exists (from the research and review 1, verified at `3767406`)

1. **The quotation line is one constant with four printers**, all of them customer-facing and Uganda only (Research
   I1–I5): the quote.add WhatsApp summary (`R/webhook.php:3173`), whatever lines the quotation holds; the app and KYC
   quotes (`R/lib/QuotationService.php:543`); the plugin's quote PDF (`R/lib/PluginQuotePdf.php:494`); and the full layout
   (`R/lib/ConnectionQuote.php:308`, off). uCRM's own PDF template has its own copy in clause 2
   (`R/ucrm_pdf_templates/quotation_uganda/template.html.twig:273`). Only the owner can change that one, in uCRM.
2. **Three code defaults still name URA and UCC**, and they come back if a setting is cleared (Research I8, I9):
   `ConnectionQuote::DEFAULT_TAX_LINE`, `KitTaxNote::DEFAULT_NOTE`, and `KitTaxNote::FEE_NOTE` (which names URA only).
3. **The duplicate guard.** Under the live block the kit note is held back only because `connection_quote_tax_line`
   equals `ai_fact_kit_taxes` byte for byte (`stripos`, `R/lib/KitTaxNote.php:94`). The second guard, "the reply already
   says it in its own words", is keyed on the word "UCC" (`:96`) and stops working once no wording carries it. Measured
   (Research M5, M6): with three identical keys there is one sentence; with one key different there are two under the
   block. `stripos` with an empty needle returns 0, not false, on PHP 8 (C3).
4. **Support Charges reaches the model** as "Support Charges — price 50000 one-time" under HARDWARE (Research M10):
   - `getProducts` keeps every uCRM product (`R/lib/DishNetTools.php:413-418`);
   - `FeeProducts::split` returns before touching fees while `quote_fees_enabled` is off (`R/lib/FeeProducts.php:78`).
   Archiving or renaming the product in uCRM does not remove it; only deleting it does (Research M11). The public price
   feed publishes it too, in its JSON (Research I25); the website's kit cards show only names matching /kit|package/,
   so it is no card. The tools API's products call (`R/ai_tools.php:93-95`) returns `getProducts()` unsplit (C8). Three
   staff tools read the unsplit list too (A7): `tools/import-from-ucrm.php` writes unsplit hardware rows into
   `kyc_devices.json`, which the KYC form and the retailer app offer when the uCRM catalogue's direct mode is off
   (`R/tools/import-from-ucrm.php:53`, `:131-163`; `R/api/index.php:197-206`); `tools/price_check.php` and
   `production-preflight.php` print it. The staff forms most likely offer it as hardware: by N-QF1's reading it passes
   `badProduct` and is spelled like no plan. That is UNVERIFIED; the forms were not run for it.
   **Only the WhatsApp worker appends the kit note** (`R/workers/AiReplyWorker.php:1029-1033`); the website chat appends
   the block or its web line and no note (`R/web_chat.php:430-454`; A10).
5. **The catalogue knows three kinds only.** `ShopCatalogue::load()` keeps `kit` and `fee`; every other kind becomes
   `accessory` (`R/lib/ShopCatalogue.php:42`, `:53-58`). `resolve()` skips only `fee` (`:175-177`). Measured (C1, O5): a new
   kind left to `load()` as it is becomes an accessory, so the assistant, the feed and the shop would show it as an
   optional extra.
6. **Part QF's full layout runs with the Regulatory Fee alone** once the catalogue's kits name only that fee. Measured
   with `renderFull` on a sketch (review 1, verified): One-time 2,758,036 (437,036 included), First month 329,000
   "(then UGX 329,000 per month)", Total 3,087,036, no Support Charges line. With no Regulatory Fee product, it refuses
   with fee "missing". At `3767406` it cannot run that way: with Support Charges present it quotes it monthly, and with
   that product missing it refuses every quotation.
7. **The follow-up scan never strips the plugin's own sentences in production.** `threadText()` strips them only when
   `$ownOnly = FeeProducts::fullOn()` (`R/lib/FollowUpPolicy.php:47`). `own_len` is written only under the full switch,
   so no production row has it (Research M1). Every row is scanned whole. Outbound rows are `direction` "out"; the
   quote.add summary is stored as out/agent (`R/lib/NotificationService.php:2475-2490`).
8. **The tools.** 5.18.108's `set_config` manages all three keys but writes one per run (Research M7).
   `tax-wording-now.sh` refuses on 5.18.108. **`tax-wording-restore.sh` has no version check and would put the pre-11 Dec
   UCC texts back** (Research I30, M8). `qf-wording-switch-on.sh` writes texts that name Support Charges and URA.
   `tools/seed_knowledge.php --refresh-seeded --only=… --dry-run` corrects a Knowledge Base row still as seeded (C7).
9. **5.18.108's rollback** reads the three keys against the interim's sha256. For any other text it prints a capitals
   warning that points at `qf-wording-restore.sh`, which then refuses for want of a kept copy (Research M9). It does not
   block a rollback.

---

## FW.3 The design

### FW.3.1 The quotation line (FW-D3), from the copy

- `QuoteTaxLine::TEXT` becomes **"All prices are inclusive of all taxes."** It is 38 bytes, sha256 prefix
  `2811e092abdf`, with no digit, and clean under the released `scanForEscalation` (measured). Its docblock records the
  owner's 18 Dec words beside the 27 Sep ones.
- A new `QuoteTaxLine::LEGACY` holds the sentences it replaces, for the follow-up scan (§FW.3.5): the old TEXT, and its
  5.18.49 form ending " Nothing is added on top."
- The four printers read the constant and need no change. The plugin's PDF term 1 then reads "All prices in UGX. All
  prices are inclusive of all taxes." It is kept as it is.
- The repository's uCRM template clause 2 becomes the same sentence, without "Nothing is added on top." (QF-O7). **The
  owner pastes it into uCRM's quotation template** (§FW.3.10). It needs no release, and no release reaches uCRM.
- The other tax notes name no tax office and are not changed: the feed's "All prices VAT inclusive", the shop's "All
  prices include VAT", and the delivery notes' "taxes included where applicable" (Research I7). FW-O6 covers the website.
- **Known limit, stated** (O3; carried from docs/77 §QF.10.4): the line prints under every Uganda Total, whatever the
  quotation holds. A staff quotation for a kit without the Regulatory Fee line shows a Total the invoice will exceed.
  The design does not change that by code. It gives a staff rule, a check and a count instead (§FW.3.10, §FW.5 N-FW6).

### FW.3.2 The assistant's sentence, the defaults and the duplicate guard

- **One sentence, for all three settings, byte-identical** (approved by the owner, 19 Dec; FW-O7):
  **"Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit
  price."** It is 113 bytes, sha256 prefix `f2c14af15851`, with no digit, and clean under the scan (measured).
  - **It is true under both layouts.** Under the live block the totals leave the fee out, and the sentence says it is
    paid on top. Under the full layout the block prints its own line instead (`QuoteTaxLine::TEXT`), and the note is held
    back (below). Outside a block, under a bare kit price, it says what the customer will pay besides.
  - So **no switch state and no rollback ever needs it restored** (C2, O2, O6). The interim sentence's restore problem
    goes away.
- **It is written right after the deploy, whatever the switches read** (FW-O3): §FW.3.10's first step after the copy.
  **Changed by O-10 (19 Dec, §FW.9):** the script writes the sentence with the fee's amount, "… a one-time Regulatory Fee
  of UGX <amount>, paid on top of the kit price.", the amount read from uCRM's product when it runs. The code defaults keep
  the sentence above, with no amount.
  URA then leaves the assistant's words from the first session.
- **A new script writes it**, `scripts/fw-wording.sh`, with the modes `--status`, apply and `--restore`, on the 11 Dec
  pattern (Research M7):
  - it refuses unless 5.18.109 is installed; it does **not** depend on the switches;
  - it keeps the three current values in its own new file (mode 0600), and refuses if a differing kept copy exists;
  - it writes all three keys in **one** `saveOverrides` call, so they never differ;
  - it reads them back from the configuration file and from the store row;
  - apply asks for a typed YES; `--restore` asks for a typed RESTORE and puts back exactly what it kept, whatever the
    switches read.
- **The code defaults** become the same sentence on Uganda, so clearing a key can never bring URA or UCC back:
  `KitTaxNote::DEFAULT_NOTE` and `ConnectionQuote::DEFAULT_TAX_LINE`. **`FEE_NOTE` is retired** into `DEFAULT_NOTE`, since
  the two would now be one sentence (C5); its MQF49 weakened copy is retired with that reason. The old texts move to the
  legacy list (§FW.3.5). South Sudan's notes are untouched, because `KitTaxNote::note()` is Uganda's.
- **The duplicate guard** gains rules that do not depend on a word (C3):
  - the note is held back when the reply contains the **effective tail text**: the tax line's value, or `DEFAULT_TAX_LINE`
    when the value is blank, as `ConnectionQuote::text()` resolves it. An empty needle is never used;
  - it is held back when **this turn appended the full layout's block**, which is a flag the worker passes to
    `KitTaxNote::apply`. The worker derives it where it already tests the block: `$quoteBlock !== null`, not the
    colleague line, and the full layout's options set (`R/workers/AiReplyWorker.php:1004`, reset per event at `:218`).
    `ConnectionQuote::text()` is private, so the effective tail text gets a public resolver. Matching
    `QuoteTaxLine::TEXT` anywhere in a reply is **not** a rule. A model reply that says "inclusive of all taxes" in its
    own words still gets the note, which is the only plain mention of the fee there;
  - the "UCC"+"tax" rule stays, for a model that paraphrases.
- **The website chat appends no kit note**, as at `3767406` (A10). On the website the sentence appears only as the live
  block's tail; a bare kit price there carries no fee sentence unless the model lists the fee. Recorded as a known limit
  (§FW.6), not changed.
- **`set_config`'s help** (Research I26). The tax line's "keep UCC and tax in it" becomes "use exactly the text of
  `ai_fact_kit_taxes`". The recommended texts become the FW sentence. Support Charges and URA leave the help, and the digit
  warning extends to `connection_quote_tax_line`.
- **Retired, refusing with a pointer to `fw-wording.sh`:** `tax-wording-now.sh`; `tax-wording-restore.sh`, which would put
  UCC back; and `qf-wording-switch-on.sh` and `qf-wording-restore.sh`, which name Support Charges. Each keeps its record and
  gains a first-line refusal. None is deleted.

### FW.3.3 Support Charges withheld (FW-D2), from the copy

- **The catalogue** (`R/assets/shop/catalogue.json`): both kits' `fees` become `["regulatory-fee"]`. The
  `support-charges` item becomes kind **`withheld`**, and keeps its `match` list so that the name is still known.
- **`ShopCatalogue`** learns the new kind (C1, O5):
  - `load()` keeps `withheld` as its own kind, with no period, as it keeps `fee`;
  - `resolve()` skips it, as it skips `fee`, so the shop never shows it;
  - `accessoryNameKeys()` stays `kind === 'accessory'`, and `feeItems()` and `feeNameKeys()` stay `kind === 'fee'`, so
    none of them returns it;
  - a new `withheldNameKeys()` returns its name keys.
- **The withhold is its own function**, `FeeProducts::withhold()` (A6, B9): on Uganda it drops rows whose name key is
  withheld from the hardware **and** the accessory lists, and does nothing else. It is used in four places:
  - `FeeProducts::split` calls it first, **before** its `quote_fees_enabled` return. All four callers get it at once: the
    worker, the website chat, `ai_check` and `ai_eval`. The guard reads the data after the split, so a withheld price
    can no longer sum into a permitted total;
  - `PublicPriceFeed::build`, which already has the Uganda gate through `$dataDir`, drops withheld names from **all** its
    lists;
  - the tools API's products call (`R/ai_tools.php:93-95`) applies **the withhold only**, never the fee move, so its
    `hardware` keeps the Regulatory Fee after the switch-on and its shape does not change for any client (C8, A6, B9);
  - `tools/import-from-ucrm.php` skips withheld names on Uganda, so it can no longer write a Support Charges row into
    `kyc_devices.json` (A7, B8). A row already there is the owner's to set inactive (§FW.3.10 step 1; N-FW7 reads it).
- `tools/price_check.php` and `production-preflight.php` stay deliberately unsplit: they are staff reports of what
  uCRM holds. Each prints a withheld row with "(withheld from the assistant)" (A7).
- **The staff forms** are not changed in code: they are byte-identical since 5.18.103. The owner keeps the product off
  them on the plugin's uCRM catalogue screen ("Keep off the forms", `ucrm_cat_hidden`; §FW.3.10). That button shows only
  for a product the forms offer, so a product the forms already refuse needs no act.
- **The staff rule** (O3, O10, B7): every quotation that carries a Starlink kit carries the Regulatory Fee line, and none
  carries Support Charges. It reaches staff two ways: the owner's own instruction to staff, recorded in the change log
  when given, and one line on the staff training card (`R/tabs/help/training.php`, the quotation card). N-FW6 measures
  it; when N-FW6 shows the rule is not followed, the count goes to the owner.
- **The product in uCRM** (FW-O4): leave it, or archive it. With the code withhold, archiving costs the assistant
  nothing, and the staff forms skip archived products by themselves (`R/lib/UcrmQuoteLines.php:297-300`). Whether uCRM's
  own quotation screen hides archived products is UNVERIFIED. Deleting it is not recommended, because what uCRM 4.5.33
  does to past quotations that carry it is unknown (Research M11).
- **Every hard-coded Support Charges text goes** (Research I19, I23, M12). The prompt's **generic** monthly-fee wording
  stays: the FEES list prints each fee's period, and the money rule speaks of monthly fees without naming a product
  (`R/lib/DishNetAiBrain.php:73-75`, `:1835-1846`). With no monthly fee in the catalogue it says nothing, and it is
  tested with the same test-only monthly-fee fixture as the month code (§FW.3.4; A2). What goes:
  - the full layout's QUOTATION sentences, where they name Support Charges;
  - `channelRules`' "regulatory fee, mount and support charges";
  - the YES hand-over reason, from "… with the Regulatory Fee and Support Charges" to "… with the Regulatory Fee";
  - `set_config`'s help;
  - `ai_check`'s QF-CK3 (§FW.3.7).
- **Gate:** in force from the copy on Uganda, with no switch (FW-O1), as 5.18.108's archived-plan skip was.
- **A rollback to 5.18.108 brings Support Charges back**, because 5.18.108 has no withhold: into the assistant's
  HARDWARE as a one-time item, the public feed's JSON (within its 10-minute cache), the tools API and the hardware
  import. The rollback says so (§FW.3.9; A9).

### FW.3.4 The Regulatory Fee as one plain line (FW-D4): Part QF's two switches, without Support Charges

Part QF's two switches keep their names and their order. What they switch on changes only by losing Support Charges:
- **`quote_fees_enabled`**: the Regulatory Fee leaves HARDWARE for the FEES list, as a **one-time** fee; no monthly fee
  exists. The staff summary's split (`whQuoteFees`) counts the Regulatory Fee in One-time, as it did. With
  `support-charges` no longer a fee, a Support Charges line that staff add by hand counts as hardware (Research I24,
  M14; verified in review 1). The staff rule above stops it.
- **`connection_quote_full_enabled`** turns on the full layout. Each option prints the kit, the installation, the mount
  and **"Regulatory Fee — UGX <uCRM price>"**, then its One-time, its Monthly (**the plan as billed**), First month, the
  Total, the payment lines and "Reply YES". Its refusals keep their rule, refuse rather than guess, now for the Regulatory
  Fee only. A missing, duplicate or unfit product refuses the block and hands over, as docs/77 §QF.3.6 designed.
- **The guard** keeps the one-time fee sums. The (plan + monthly fees) sums reduce to the plan's, since no monthly fee is
  carried (Research I22). The build verifies both by test. Part H (also in 5.18.109) moves the guard's price sums into a
  new `permittedPrices()` (docs/77:1089-1091), and Part FW's change is made after Part H's, where the fee sums then live
  (O4).
- **The month code stays covered.** The generic monthly-fee branches of `kitFees`, `renderFull`, the guard and the
  prompt's FEES list and money rule stay in the code, tested against a QB fixture catalogue with a test-only monthly fee.
  MQF1 and MQF3 keep catching their mutations there (C5, A2).
- **Not built:** a Regulatory Fee line in the 5.18.107 layout (Research M15's alternative). The full layout already prints
  the line, is built and rehearsed, and is what the owner asked for in Part QF. A second implementation in the old layout
  would be new code with no use after the switch-on. Until the switch-on the live block keeps its totals without the fee,
  and the FW sentence (§FW.3.2) says the fee is paid on top.

### FW.3.5 The follow-up scan: the plugin's own old sentences (FW-O2)

- `FollowUpPolicy::threadText()` gains a **second strip that runs in both modes, on Uganda**. It acts on **outbound rows
  only** (`direction` "out": the assistant's, the plugin's and staff sends), never on the customer's. It removes each
  occurrence of the plugin's own **fixed** sentences, matched after lower-casing and collapsing spaces:
  - the current `QuoteTaxLine::TEXT`, `KitTaxNote::DEFAULT_NOTE` and `ConnectionQuote::DEFAULT_TAX_LINE`;
  - the **legacy list**: the old TEXT and its 27 Sep form; the old `DEFAULT_NOTE` and its 5.18.48 form; the old
    `DEFAULT_TAX_LINE`. Review 1 checked this list against git history: these five are every form of the three constants
    (C6).
- **What stays scanned:** everything the customer writes, a staff member's own words, and any paraphrase. A customer's
  "UCC" still escalates, and "ucc" stays on the word list (Research M3). Review 1 verified that the strip cannot hide a
  customer's escalation (O8).
- The own_len strip of 5.18.108 (the full switch) is unchanged.
- **Effect:** rows already sent that carry the old sentences stop closing follow-ups as escalated. Rows already closed
  stay closed, and nothing reopens. With Part S on (5.18.109), the same scan also gates the same-day reminders, so they
  come back too (O4).
- **How many would come back is not known yet.** N-QF11's 314 counts threads whose *first* matched word was "ucc", and
  "ucc" comes before "cancel my" and other words in the list (O8). N-FW5 (§FW.5) re-scans 30 days of escalated closings
  with the strip and counts those that would no longer escalate. It also checks that the pre-11 Dec setting values on the
  server match the legacy list by sha256, since they were matched by length only. The owner decides FW-O2 with that
  number.
- **With Part XT** (O13, B2): XT holds a tagged client only after the owner's XT steps, which are to switch on and press
  "Check this client now" for each client already tagged (docs/78 §XT.4.14). Those steps cannot come before the next
  follow-up run: the `--after-only` that prints them cannot PASS until the four follow-up jobs have run after the copy
  (ME-CA1). So the condition is checked before the copy instead: **stage A counts the clients carrying the "No Auto
  Reply" tag, and if any do, the deploy stops until their numbers are on Part X's list** (docs/78 XT-O12). Today no
  client carries the tag (docs/78, the owner, 18 Dec).

### FW.3.6 The prompt and the Knowledge Base

- `R/lib/DishNetAiBrain.php:1100`'s "a regulatory or UCC charge, a delivery fee" becomes "the Regulatory Fee, a delivery
  fee" (Research I17, M4).
- **The prompt's TAX rule**, on Uganda only (A3): its second half, "Never assume the prices you hold are tax-inclusive,
  and never assume they are tax-exclusive … say plainly that the quotation confirms the tax treatment"
  (`R/lib/DishNetAiBrain.php:1105-1115`), defers instead to a stated fact: where the PRICES fact or approved knowledge
  says the listed prices are inclusive of all taxes, the model says so; otherwise the rule is unchanged. South Sudan's
  prompt stays byte for byte. `test_total_to_get_connected:63-66` is re-pointed for Uganda, and the replacement is
  declared to A10/R16 (§FW.3.9).
- The seed file (`R/tools/knowledge_seed.json`) is reworded, and gains FEE_REGULATORY. A row whose live copy is still as
  seeded, or is absent, is written by `tools/seed_knowledge.php --refresh-seeded --only=<keys>`, after a `--dry-run`
  (C7). `--only` inserts a missing key that the seed holds, as approved and seeded (`R/tools/seed_knowledge.php:55-76`;
  A5). Only a row the owner has already edited by hand goes to the AI Knowledge Base screen. N-FW3 says which is which.
  docs/77 §QF.8.2's recommended texts name Support Charges and are not to be used. The full new texts follow. None has a
  figure, a tax office or Support Charges.
  - **TBC_REGULATORY**, title: *licensing or legality questions, and which authority regulates Starlink*. The fee stays
    out of the tbc title: a tbc row silences its whole topic (`R/lib/KnowledgeBase.php:100-103`), and a tbc row beside a
    fact on the same topic makes the model take the safer branch (`R/lib/KnowledgeSeeder.php:15-22`; A4).
    `test_knowledge_seed`'s tbc-versus-fact guard is extended to "regulatory fee".
  - **TOTAL_TO_GET_CONNECTED** is written **at the switch-on**, not in the first session (B11). Its new text puts the
    Regulatory Fee into the model's own TOTAL, while the live block's total leaves it out until the full layout is on;
    written early, the assistant could give two totals in one chat. Its `answer`: *Never answer this with the kit price alone. Give it as a list — the kit, the
    installation, the one-time Regulatory Fee and any other one-time charge that is in the live catalogue — then a
    clearly labelled TOTAL TO GET CONNECTED, then the monthly plan separately after it, never folded into the total.
    Anything that belongs on the list but is not in the catalogue is named as a line still to be confirmed rather than
    left out: a total with a charge missing reads as complete and is not. All prices are inclusive of all taxes: never
    calculate a tax, never state a rate, and never add a tax on top.*
  - **TOTAL_TO_GET_CONNECTED**, `wa_answer` (O11: it keeps "Then [plan] at [price] per month."):
    ```
    Here's what it takes to get connected:
    • Starlink kit — [from catalogue]
    • Professional installation — [from catalogue]
    • Regulatory Fee — [from catalogue]
    TOTAL TO GET CONNECTED: [sum]
    Then [plan] at [price] per month.
    All prices are inclusive of all taxes.
    ```
  - **RULE_NEVER_CALCULATE_TAX**, `answer`: *Never state a VAT rate or amount, a levy or any statutory figure unless it
    appears in the live catalogue or approved knowledge. Never derive one by applying a percentage, and never add a tax on
    top of a listed price. Our listed prices are inclusive of all taxes; say so when asked. The one-time Regulatory Fee is
    its own line, at the price in the live catalogue. Where a charge is unclear, say the quotation confirms it and hand
    over.* It no longer says whether the fee is a tax: nobody established that, and the owner did not state it (B4). The
    pinned phrases "never folded into the total" and "a levy or any statutory figure" are kept
    (`test_total_to_get_connected`).
  - **New, FEE_REGULATORY** (a fact; O12). Title: *What is the Regulatory Fee*. Answer: *The Regulatory Fee is a one-time
    registration fee for each Starlink kit, paid on top of the kit price.* (102 bytes, sha256 prefix `94834703c405`, no
    digit, scan clean; measured.) Without it, the model answers "what is this fee?" from general knowledge, and the
    likely answer names the tax office the owner removes. The owner approved a version ending "Its amount is in our price
    list." on 19 Dec. Review 2 found that untrue: no price list a customer can see shows the fee (the website's kit cards
    show only kits, and the shop skips fees; B3). The model already holds the amount in its data. The owner decided the
    shortened text the same day (FW-O8: *"Drop that sentence"*).
  - Kept: the row saying invoices carry an official URA EFRIS fiscal code. It states a fact about invoices, not a price
    (FW-O5).
- **Plan prices.** RULE_NEVER_CALCULATE_TAX says the listed prices are inclusive, and the prompt's TAX rule now defers to
  that stated fact on Uganda (above). Together they settle the plan-price question the research raised (Research I18,
  M17). The PRICES fact (the FW sentence) speaks of kits.

### FW.3.7 Staff tools: `ai_check` and the readings

- `scripts/lib/ai_check.php` (Research I27):
  - QF-CK3 requires the **Regulatory Fee** on every standard quotation record that carries a kit, with no Support Charges
    and no quantity rule;
  - QF-CK1 builds the full layout from the new catalogue;
  - an unset kit note prints the new default, never a UCC text;
  - the FW sentence is labelled by its sha256 prefix, `f2c14af15851`;
  - a new line reports whether the withheld name appears in any list of the split data (it must not).
- `scripts/part-e-readings.php` (Research I28):
  - N-QF6 labels the FW sentence's prefix and the interim's;
  - N-QF13's surcharge part is retired (N-FW1 replaces it);
  - N-QF10 stays, as the evidence that the quoted price is the billed one;
  - N-FW1 to N-FW7 are added (§FW.5).

**As built (§FW.9.3):** each reader names the sentence with the amount (O-10) and O-9's sentence by pattern and a round
trip, never by a hash; part-e-readings' N-QF1 and N-QF5 treat Support Charges as withheld on a 5.18.109 plugin; N-FW1 to
N-FW7 stay in their own reader (`scripts/fee-wording-readings.sh`) and are not copied into part-e-readings.

### FW.3.8 Tests

Every pin the research and review 1 found is re-pointed, never deleted. Each changed behaviour gets a test that fails
on its weakened copy (Research I39–I52; C1, C3, C5):
- **The quotation line:**
  - `test_quote_tax_line`: APPROVED becomes the new TEXT; "names both URA and UCC" is inverted to "names no tax office";
    §4's template clause is re-pointed; §5's own-words case is re-made without UCC; the weakened copies are re-anchored;
  - `test_quote_summary` and `test_airtel_money`;
  - the four older-release comparisons that normalise the old sentence (`test_quote_company`, E10, F6) map both old forms
    to the new one.
- **The defaults and the duplicate guard:** `test_kit_tax_note`, Q08, Q09 and `qc_block`. New cases:
  - three identical keys;
  - one key different;
  - the tax line cleared, on a plain kit-price reply: the note is appended;
  - a model reply that contains TEXT but no block: the note is appended;
  - the full block appended: the note is held back;
  - a paraphrase with UCC.
- **Support Charges withheld:**
  - new cases go **through `getProducts()` → `split()` and through the whole feed**, never through hand-made rows. The
    withheld name is in none of HARDWARE, ACCESSORIES, the feed's lists, the shop's items or the tools API's answer,
    with both switches off and on;
  - a product re-created under the name is still withheld;
  - South Sudan is unchanged;
  - a new weakened copy where `load()` maps `withheld` to `accessory` must be caught;
  - `FeeProducts::withhold()` alone, in the tools API: `hardware` keeps the Regulatory Fee with `quote_fees_enabled` on,
    and the answer's shape is 5.18.108's (A6, B9);
  - `import-from-ucrm` skips a withheld row on Uganda and imports it on South Sudan;
  - the prompt's TAX rule: on Uganda it defers to a stated inclusive fact; South Sudan's prompt is byte for byte
    5.18.108's (A3);
  - `test_knowledge_seed`: the tbc-versus-fact guard covers "regulatory fee"; FEE_REGULATORY is seeded as a fact (A4, A5);
  - `test_shop_part1` is re-pointed: its photo exemption covers `withheld`, and the hidden count is kept;
  - QB's QF12 and QF16 and Q08 are re-pointed;
  - the QB, QV, QY and QG blocks lose the monthly fee;
  - MQF1 and MQF3 are kept against the test-only monthly-fee fixture (§FW.3.4); MQF2, MQF46, MQF53 and MQF71 are
    re-anchored; MQF49 is retired with its reason (§FW.3.2).
- **The scan:** QF59 is re-made, with its "ucc" control supplied explicitly. New cases for the both-modes strip:
  - an outbound fixed sentence is stripped;
  - the same words inbound still escalate;
  - a staff member's paraphrase still escalates.
- **The prompt line:** `test_total_to_get_connected:52`.
- **The boundary:** a 5.18.109 layer, `tests/fixtures/r109_revert.php`, declares every file Part FW changes with its
  reason, as `r108_revert` did (Research I52), beside the other parts' entries.

### FW.3.9 The release: the deploy script and the rehearsal (with Parts H, S, N, L, E, V/U and XT)

- **A10/R16, the prompt check** (C4, O4). A10 and R16 compare HMACs of `promptPreview()` over twelve fixed
  conversations, with `products` empty and both switches off as found. So no list of products and no FEES or QUOTATION
  text enters them. The check takes 5.18.108's prompt and applies **every part's declared sentence replacements**. Each
  replacement **declares the cases it occurs in**, and must occur exactly once in each of them and nowhere else, the
  control included (A1). It is applied in the base root's run, before the HMAC; then the check requires
  `cases=12 same=12`. Part FW declares two, both in `sales` and `sales_identified` only (measured): the sentence at
  `DishNetAiBrain.php:1100`, and the TAX rule's second half (§FW.3.6). The FEES and QUOTATION texts are proved by the QG
  tests, not by A10/R16.
- **FW-G1 (stage A, read only):**
  - the three settings' sha256 prefixes, reported;
  - whether the Support Charges product is present, kept off the forms, or archived;
  - whether the standard records carry the Regulatory Fee line;
  - whether `kyc_devices.json` holds an active row named like Support Charges (A7, B8);
  - **the number of clients carrying the "No Auto Reply" tag; above zero, the deploy stops** until their numbers are on
    Part X's list (B2; docs/78 XT-O12).
    **Amended 20 Dec (docs/81 R1-16, the owner's O-TAG answer, docs/81 §R.6 RD12):** XT's readings never came back, so
    the tag line is a typed owner attestation, not a computed count: the owner types `NOTAGGED` to confirm that no
    client carries the tag, or that every tagged client's numbers are on Part X's list; any other answer stops the deploy,
    nothing changed. The three settings are reported as classes (pattern and round trip), never by a sha256 prefix of a
    sentence that carries the amount (PLAN A-20, CC-05).
- **FW-CA1 (after the copy, on a copy, through the installed code)** (A8):
  - it runs the installed `DishNetTools` mapping, then `split`, the feed, the shop and the tools-API path, **on stage A's
    own product rows, with no uCRM request**, as 5.18.108's after-copy checks do. Real names stay in memory and are never
    printed;
  - two planted controls: a row named exactly "Support Charges", which must be dropped from every list, and an
    accessory-named row, which must be kept. 5.18.108's pattern of renaming each row `p<id>` is not used here: it would
    defeat a name-based withhold and make the check vacuous;
  - the served feed is not what `build()` returns for up to 10 minutes: `prices.php` serves its cache verbatim, and keeps
    serving it while uCRM returns nothing (`R/prices.php:46-50`, `:63`). The note names that cache, as 5.18.108's QD18
    and QD34 did;
  - the new TEXT in the three printers;
  - the new defaults;
  - the both-modes strip on a planted thread: an outbound legacy sentence is stripped, and the same text inbound still
    escalates.
- **After a PASSED `--after-only`**, it prints each part's owner steps, each under its part's name: §FW.3.10 for Part FW,
  docs/78 §XT.4.14 for Part XT, and the others'. It never prints docs/77 §QF.16.
- **The rollback to 5.18.108:**
  - Part QF's switches go off first, `connection_quote_full_enabled` first. The reason is that 5.18.108's catalogue would
    quote Support Charges monthly (C2); 5.18.108 manages both keys.
  - **No wording restore is needed**: the FW sentence is true under 5.18.108's live block (§FW.3.2), and the interim
    sentence too. Any other text is reported as found.
  - **It says what comes back:** the URA/UCC quotation line on every quotation; Support Charges in the assistant's
    HARDWARE as a one-time item, in the public feed's JSON (within its 10-minute cache), in the tools API and in the
    hardware import, unless the product has been deleted; the prompt's TAX rule as it was; and the "ucc" follow-up
    closings (O10, A9).
- **The rehearsal** (`scripts/harness/deploy-5.18.109/`) builds 5.18.108's live state (QF off, the interim sentence),
  then runs:
  - the deploy;
  - the after-check;
  - the steps of §FW.3.10, including `fw-wording.sh` and its restore;
  - the switch-on;
  - a fault switch-off of the full layout alone, expecting every connection quotation to go to a colleague (B1);
  - both switches off, expecting the live block under the FW sentence;
  - the rollback.
  Each run goes alone (known limit 6). Where a from-scratch record cannot finish in one container session, the record is
  kept in parts (5.18.108's amendment R2).

### FW.3.10 The owner's steps (replaces docs/77 §QF.16)

**Now, before the build: the readings** of §FW.5 (read only). N-FW1 and N-FW2 can send the design back to the owner.

**Now, needing no release** (O7). Each is the owner's act, each is independent, and each is checked afterwards:
1. On the plugin's uCRM catalogue screen, **keep Support Charges off the forms** (the button shows only if the forms
   offer it). If N-FW7 finds an active Support Charges row on the plugin's Hardware screen (`kyc_devices.json`), **set it
   inactive** there.
2. **Only if N-FW2 confirms the fee is charged on kit sales:** add the Regulatory Fee to both standard quotation records
   on the same screen. From then on the staff rule holds (§FW.3.3): **every quotation that carries a Starlink kit
   carries the Regulatory Fee line, and none carries Support Charges.** The owner tells staff, and the change log records
   when.
3. **uCRM's quotation template, clause 2.** In uCRM's template editor, find exactly this text:

   `All prices include all taxes &mdash; URA taxes and UCC charges are already in them. Nothing is added on top.`

   and replace it with exactly:

   `All prices are inclusive of all taxes.`

   Change nothing else on that line: its `{% if totals.taxes|length > 0 %}VAT is itemised …{% else %}` branch and its
   `{% endif %}` stay as they are (B5). The check: `tools/pdf_template_doctor.php --quote <id> --keep` on an existing
   quotation of XT's staff-only test client (docs/78 §XT.6.2), never a customer's. The owner reads clause 2 in the kept
   PDF. Whether uCRM re-renders an existing quotation with the current template is UNVERIFIED; if it does not, the check
   waits for that client's next quotation. 5.18.109's doctor adds the check itself: the PDF text says "inclusive of all
   taxes" and names neither URA nor UCC.

**After the deploy, in the first session:**
4. **The wording:** `scripts/fw-wording.sh`, typed YES. All three settings get the FW sentence in one write (with the
   fee's amount read from uCRM, O-10, §FW.9). This step
   does not depend on the switches.
5. **The Knowledge Base, first part:** TBC_REGULATORY, RULE_NEVER_CALCULATE_TAX and FEE_REGULATORY, through
   `seed_knowledge.php --refresh-seeded --only=TBC_REGULATORY,RULE_NEVER_CALCULATE_TAX,FEE_REGULATORY`, `--dry-run`
   first. The dry run reports FEE_REGULATORY as "1 would be added" where N-FW3 says it is absent (A5). A row N-FW3
   reports as edited by hand goes to the AI Knowledge Base screen instead. TOTAL_TO_GET_CONNECTED waits for the switch-on
   (step 8; B11).
6. **Checks:**
   - `--after-only` again;
   - the AI check, which reports the FW sentence's prefix, no withheld name in any list, and QF-CK3 clean where step 2 is
     done;
   - N-FW3, which reports no UCC, URA or Support Charges in the rows.

Part XT's steps (docs/78 §XT.4.14) are XT's own; stage A's tag count (§FW.3.9, FW-G1) keeps a revived follow-up away
from a tagged client before them.

**The switch-on, when the owner chooses, in one session.** Until it, the assistant's own TOTAL and the live block can
still differ by the fee, as today (§FW.6), so it should follow the readings soon:
7. `quote_fees_enabled` 1, then `connection_quote_full_enabled` 1, each its own command (`set_config` refuses the other
   order).
8. **The Knowledge Base, second part:** TOTAL_TO_GET_CONNECTED, through `seed_knowledge.php --refresh-seeded
   --only=TOTAL_TO_GET_CONNECTED`, `--dry-run` first (or the screen, if N-FW3 reports it edited by hand).
9. Checks:
   - `--after-only` again;
   - the AI check: the FEES list holds the Regulatory Fee and nothing else, and QF-CK1 builds;
   - test chats from a staff number only;
   - a test uCRM quotation only for XT's staff-only test client;
   - N-FW6 with its `--since` at the switch-on, a week later.

**A fault, a switch-off, a rollback** (B1; replaces docs/77's remedy and switch-off). There are two choices:
- **`connection_quote_full_enabled` off alone** (for a fault in the full block). With `quote_fees_enabled` still on,
  every connection quotation is refused (fee code `full_off`, `R/lib/ConnectionQuote.php:152-155`). On WhatsApp the
  customer reads "A colleague will send you the full quotation shortly." and the turn is handed to staff; on the website
  the price question goes to WhatsApp (`R/workers/AiReplyWorker.php:2555-2578`; `R/web_chat.php:438-451`). Staff get the
  daily fee-refusal alert, which blames the uCRM fee products: for a deliberate switch-off that wording is wrong, and the
  owner should expect it. The FEES list and the staff summary's split stay right. Choose it for a short fault.
- **Both off, `connection_quote_full_enabled` first.** The live block returns, its totals without the fee, under the FW
  sentence, which says the fee is paid on top. Choose it for a longer pause.
- **A rollback:** both switches off first, then the rollback (§FW.3.9). Neither choice needs the wording put back.
  `fw-wording.sh --restore` exists only to undo the wording itself, for example if the owner wants other words.
- **TOTAL_TO_GET_CONNECTED keeps its switch-on text through a pause.** The assistant's own TOTAL then includes the fee
  while the live block's leaves it out, as before the switch-on (§FW.6); the block's tail says the fee is paid on top.

Gone from docs/77's switch-on: the new plans and their undo (QF-O15), the surcharge and the billing test (QF-O3,
QF-O14), and the Support Charges quantity rule.

---

## FW.4 Decisions

### The owner's decisions, 18 December 2026: DECIDED

| | Decision | The owner's words |
|---|---|---|
| **FW-D1** | Quote the plans as uCRM bills them: Residential 329,000, Lite 249,000. No new plans. Supersedes QF-O13 and QF-O15 | *"329,000 (as billed)"*; *"ok let me make it simple let me put correct priceing on thodes products"* (done 18 Dec; the second `--after-only` PASSED) |
| **FW-D2** | No Support Charges anywhere quoted. Supersedes QF-O14 | *"if we are doing billed charges no need to put supoprt charges"* |
| **FW-D3** | No tax office named; short, simple wording. The fee the customer pays is still named | *"lets remove ucc and ura charnges are included design some better wording"*; *"make is simple wording try to not metioned clearly"*. Read as "do not name the tax offices", the wording meets it; read as "do not spell the fee out", it does not, by design (B10) |
| **FW-D4** | The Regulatory Fee is one plainly named one-time line | *"Plain fee line"* |

### The owner's answers, 19 December 2026: DECIDED

The owner answered FW-O1…FW-O7 in two questions: the exact words *"Approve as written"*, and the other six *"Accept
all"*.

| | Question | Decided |
|---|---|---|
| **FW-O1** | Support Charges withheld from the copy, or behind a switch? | **From the copy**, on Uganda, with no switch (§FW.3.3) |
| **FW-O2** | Should the follow-up scan skip the plugin's own old sentences? This brings back the enquiry follow-ups and same-day reminders those sentences were closing | **Yes, from the copy** (§FW.3.5). N-FW5 says how many before the build; a number far from expectations goes back to the owner |
| **FW-O3** | When is the assistant's sentence written? | **Right after the deploy**, whatever the switches read (§FW.3.2) |
| **FW-O4** | The Support Charges product in uCRM: leave it, archive it, or delete it? | **Leave it or archive it**; never delete it (§FW.3.3) |
| **FW-O5** | Keep the Privacy policy's "Uganda Communications Commission" disclosure and the "URA EFRIS fiscal code" invoice row? | **Keep both**: neither is a price claim |
| **FW-O6** | The website: "Total today" leaves the Regulatory Fee out (`prices.js`), and its notes say "VAT inclusive" | **Later, as a website change**, not in this release |
| **FW-O7** | The exact words | **Approved as written** for the quotation line ("All prices are inclusive of all taxes.", `2811e092abdf`) and the assistant's sentence ("Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit price.", `f2c14af15851`). The fee fact is FW-O8 |

### The owner's answer, 19 December 2026: DECIDED

| | Question | Decided |
|---|---|---|
| **FW-O8** | The fee fact as approved ends "Its amount is in our price list." No price list a customer can see shows the fee (B3). Drop that sentence, so the fact reads "The Regulatory Fee is a one-time registration fee for each Starlink kit, paid on top of the kit price."? | **Dropped** — *"Drop that sentence"* (102 bytes, `94834703c405`). The model already holds the amount in its data and quotes it from there |

### The owner's answers to the readings, 19 December 2026

| | Question | The owner's answer |
|---|---|---|
| **FW-R1** | The Regulatory Fee: invoices and quotations rarely carry it (N-FW2 45 of 47, N-FW6 85 of 114). How is it charged? | *"On top, always"*. Every kit buyer pays it on top; those without it are staff leaving it off. **FW-D4, FW-O7 and FW-O8 stand.** The kit invoices without a fee line are a billing question for the owner, outside this design |
| **FW-R2** | Support Charges: no service carries it monthly, and 1 invoice of 90 days has it (N-FW1). Is it still billed to anyone? | *"Some pay it monthly"*. That did not match uCRM (no monthly surcharge, one invoice in 90 days), so how they pay it was asked: *"Inside the plan price"*. It is part of the monthly price uCRM bills, so **FW-D1 (quote plans as billed) and FW-D2 (no Support Charges quoted) stand.** A Support Charges line added to a bill would charge it twice, which makes step 1 of §FW.3.10 (keep product 43 off the staff forms) more than tidiness |

---

## FW.5 Readings needed before building (read only, run by the owner)

Counts and flags only. No text, no amount beyond what the design already states, and no client. **Every reading prints
its denominator** (what it read, out of what it should have read). **A NOT READ, a PARTIAL read or a zero denominator
stops the build exactly as a contradicting count does**: a reading that could not see anything is INDETERMINATE, never
"clean" (B6).
- **N-FW1 — is Support Charges billed to anyone?** FW-D1 and FW-D2 hold only if no billing service carries it. N-QF10
  (11 Dec) found no last plan invoice with it. N-QF13's surcharge list (18 Dec) was NOT READ, because uCRM answered
  something that is not a list. N-FW1 repairs that reader and reads two things:
  - the service surcharges of **every** billing service, on every plan (N-QF13's per-service part covered only
    Residential and Lite), counting those named like Support Charges;
  - invoice items labelled like Support Charges over the last 90 days.
  It prints "services read: n of m" and "invoices read: n". **Any count above zero goes back to the owner before the
  build**: the plan-only monthly figure would understate those bills.
- **N-FW2 — is the Regulatory Fee charged on kit sales?** Over 60 days it counts the invoices that carry a Starlink kit
  (matched by the kit products' ids, printing how many it found), and of those, the ones that carry the Regulatory Fee.
  N-QF7 found only 10 of 339 quotations carrying a fee line. **Any kit invoice without the fee goes to the owner at once,
  not only before the build**: the interim sentence, live since 11 Dec, already says the fee is charged on top. The
  question covers the sentences, the FEE_REGULATORY fact, the standard records (step 2) and the switch-on, and the owner
  sets the threshold.
- **N-FW3 — the live Knowledge Base rows.** For TBC_REGULATORY, TOTAL_TO_GET_CONNECTED, RULE_NEVER_CALCULATE_TAX and
  FEE_REGULATORY, it reports whether each row is seeded, edited or absent, and whether it names UCC, URA or Support
  Charges. Flags only, never text.
- **N-FW4 — the three tax settings**, as sha256 prefixes. N-QF6 already prints them.
- **N-FW5 — the follow-up scan's effect** (C6, O8). Over 30 days of follow-ups closed as escalated, it re-scans each
  thread with the proposed strip and counts those that would no longer escalate, by the first word that remains. It
  compares the kept pre-11 Dec values (`/root/dnb-sales/tax-wording-kept.json`) with the legacy list by sha256 (old TEXT
  `0c7bae58753c`, old `DEFAULT_TAX_LINE` `afa4b4c70f61`), and reports match or no match. If either does not match, its
  text must be added to the legacy list before the build.
- **N-FW6 — kit quotations without the fee line** (O3). It counts the uCRM quotations that carry a Starlink kit, and of
  those, the ones without the Regulatory Fee, over a window given by `--since`. It runs once before the build (30 days),
  again with `--since` at step 2, and again with `--since` at the switch-on (B6). When it shows the staff rule is not
  followed, the count goes to the owner.
- **N-FW7 — the plugin's hardware list** (A7, B8): whether `kyc_devices.json` holds an active row named like Support
  Charges, and whether the uCRM catalogue's direct mode is on. Yes or no each.
- **No reading for the tools API** (C8): §FW.3.3 applies the withhold there, whoever calls it.

### FW.5.1 The command (written, rehearsed and reviewed 19 Dec)

One read-only command, run as root on the host:

    cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/fee-wording-readings.sh

`--since YYYY-MM-DD` sets N-FW6's window (from 00:00 Kampala, at most 90 days back); without it, the last 30 days. The
log is `/root/dnb-sales/fee-wording-readings-<UTC>.log`, mode 600; the owner sends it back with `cat`, never a copy of
the terminal. The wrapper (`scripts/fee-wording-readings.sh`) runs the reader (`scripts/fee-wording-readings.php`) in
the plugin's container as the book's owner, never as root, with the installed plugin's own uCRM client and settings.

**How it reads:**
- **uCRM** by GET alone, on products, surcharges, `clients/services`, each service's `service-surcharges`, invoices and
  quotations, with no query but `limit`, `offset` and `createdDateFrom`. Each request uses a fresh client, so its error
  is its own. An empty answer, a JSON object and a body that is not JSON are each reported as such. `createdDateFrom` is
  not trusted: rows are filtered by their own `createdDate`.
- **The book** is read from a `VACUUM INTO` copy made on a read-only connection, in a mode-700 folder in the container's
  `/tmp`. The copy is integrity-checked, read immutable, and removed when the reader ends. The wrapper also sweeps for
  copies before the reader, after it, and on exit, Ctrl-C included. A sweep that cannot run, or a folder it cannot
  remove, prints NOT CLEAN and exits 3. Like any reader of a WAL book, the read-only connection may leave
  `plugin.sqlite3-wal` and `-shm` beside the book, which the plugin then uses as its own. It never writes the book.
- **The kept pre-11 Dec values** are on the host. The wrapper hands the reader only each value's length and sha256: no
  text, and nothing on a command line.
- **N-FW5** rebuilds each gate-6 closing's thread from the rows stored by the closing (`created_at`), newest 60 in
  `getMessages`' order, with every body whole as the gate read it. It counts a thread only if it finds the recorded word
  first again. It then applies §FW.3.5's strip, to outbound rows only, and re-scans with the installed
  `EmailReplyPolicy::scanForEscalation`.
- **Denominators:** a reading that read nothing is INCONCLUSIVE, and a list read in part says so on its line for the
  owner. N-FW1 says "NOT settled" unless every service not ended, every service's surcharges, the invoices and uCRM's
  products were all read whole. A surcharge on a service whose id uCRM's surcharge list does not name counts as one that
  "cannot be identified".
- **Output:** counts, product and surcharge ids, status codes, dates, byte lengths, and sha256 prefixes in groups of
  four. No name, phone number, typed label, message, amount, or client or service id. At the end, one line per reading
  "for the owner". Exit 0: every reading made. Exit 3: something not read, read in part, INCONCLUSIVE, stopped or NOT
  CLEAN.

**Found while writing it:**
- `scripts/part-e-readings.php`'s `pages()` tested an empty page after the list check, where `range(0, -1)` is `[0, -1]`.
  So an empty list read as "not a list", most likely the cause of 18 Dec's N-QF13 NOT READ. A full page followed by an
  empty one also read as PARTIAL. Fixed: an empty first page is its own INCONCLUSIVE, under the reading that asks.
  `scripts/harness/part-e-pages/test.php` holds 12 cases; the original fails 6 of them.
- §FW.3.5's longer legacy forms contain the shorter ones: the 5.18.48 note contains the 94-byte note, and the 27 Sep
  TEXT contains the 79-byte TEXT. Either form of a pair strips the same "ucc". The list stays as §FW.3.5 writes it.

**Evidence:**
- **Rehearsal** (`scripts/harness/fee-wording-readings/run.sh`, alone, as root): a sandbox of 3767406 with a book built by
  the plugin's own migrations, a fake uCRM and a fake docker. It runs 29 scenarios and 39 weakened copies (28 of the
  reader, 11 of the wrapper), each caught, and passes 287 ok, 0 failed, twice.
- **Reviews:** two rounds, each with two independent lenses, and every finding adversarially verified. Round 1 found 15:
  1 major (N-FW1 could say "billed to no service" with a surcharge it could not identify) and 14 minor. Round 2 found 6
  minor. All were taken.

**Known limits:**
- Invoice and quotation status codes are printed as codes, because the repository contradicts itself on what they mean
  (research U7).
- Whether a surcharge line on an invoice carries `serviceSurchargeId` is unverified. Support Charges is matched by
  product id or exact name, and anything else named like "support" is printed as something to look at.
- The server runs PHP 8.1.34 and SQLite 3.48.0; the rehearsal ran under 8.3.6 and 3.45.1.

### FW.5.2 The result (19 Dec 2026, 07:12 UTC)

The owner ran §FW.5.1's command on the server and pasted the terminal; the log is
`/root/dnb-sales/fee-wording-readings-20261219T071237Z.log`. Installed commit `3767406`; the reader's sha256 began
`39e4 1622 b2b2`, which is commit `56c6e5f`. Every reading was made, exit 0. There were 56 uCRM GETs and none refused.
The scan's controls held, and the eight fixed sentences matched.

| Reading | Result | For the design |
|---|---|---|
| **N-FW1** | No service carries a surcharge (49 not ended, all 49 read; uCRM defines none). Of 195 invoices of 90 days, **1 carries the Support Charges product** (status code 2), and **3 more carry a line named like "support"**. | **Goes to the owner.** No service has it as a monthly charge, but one invoice billed it. FW-D2 rests on its not being billed |
| **N-FW2** | Of 162 invoices of 60 days, 47 carry a Starlink kit (30 by product id, 17 by name only). **Only 2 of the 47 carry the Regulatory Fee; 45 do not.** | **Goes to the owner at once.** The interim sentence, live since 11 Dec, says the fee is charged on top of the kit price, and so do FW-O7's sentence and FW-O8's fact |
| **N-FW3** | All four rows are as seeded, equal to the installed seed and approved. TOTAL_TO_GET_CONNECTED and RULE_NEVER_CALCULATE_TAX name UCC; FEE_REGULATORY is absent | As expected: §FW.3.6's rows can be replaced without overwriting a person's edit |
| **N-FW4** | All three settings, in the files and the store row alike, hold the interim sentence (142 bytes, `bd5a8cbf75be`) | As expected |
| **N-FW5** | The two kept values match the legacy list: `ai_fact_kit_taxes` is the old `DEFAULT_TAX_LINE`, `ai_fact_prices` the old `TEXT`, and `connection_quote_tax_line` was absent (null). Of 319 closings "escalated" in 30 days, 318 were by the gate (313 on "ucc"), and all 318 were rebuilt. **With the strip, 308 of 318 would no longer escalate.** What remains: "ucc" 3, each in a customer's own message, and "refund" 2, "scam" 2, "steal" 2, "complaint" 1 | FW-O2 (decided) stands. 308 is what N-QF11's 314 led us to expect; the legacy list needs no new text |
| **N-FW6** | Of 123 quotations since 19 Nov (19 outside the window skipped), 114 carry a kit. **85 of the 114 have no Regulatory Fee line.** By status code: 0: 74, 1: 11 | The same question as N-FW2 |
| **N-FW7** | The hardware list (4 rows) holds no Support Charges row. **Direct mode is in effect** (recorded on; the gate is open by the profile), so the KYC form lists uCRM's own items. **No product is hidden**, so the Support Charges product (id 43) is offered on the form. The 2 standard quotations in force carry neither fee | For FW-O4: hiding or archiving product 43 keeps it off the staff form |

**What N-FW2 and N-FW6 say.** In practice the fee is not charged as its own line: 45 of 47 kit invoices and 85 of 114
kit quotations have none. The reading cannot tell why. Three explanations fit:
- the fee was included in the kit price, as the pre-11 Dec wording said ("the UCC registration fee are already in it");
- the fee line began recently, so older invoices predate it (the fee product's id, 59, is among the newest);
- staff leave it off.

The first two would make the live interim sentence, and the approved new one, wrong for customers. **Put to the owner on
19 Dec, with N-FW1's single invoice.** The owner answered: the fee is charged on top, always (FW-R1), and Support Charges
is inside the plan price (FW-R2). The design stands. The kit invoices without a fee line remain the owner's billing
matter; the staff rule (§FW.3.3) and step 2 of §FW.3.10 address new quotations, and N-FW6 re-reads them at step 2 and at
the switch-on.

---

## FW.6 What this design does NOT do, and its known limits

**Not done:**
- It does not change any price in uCRM, create or archive a plan, or create a surcharge.
- It does not touch South Sudan, the website (`dishnet-web-uganda`), Part QP (docs/79, the PDF quotation), or the
  designs of the other 5.18.109 parts beyond §FW.3.9's rules.
- It does not switch anything on at the deploy. Part QF's switches stay off until the owner's session.
- It does not reopen a closed follow-up, and it does not take "ucc" off the escalation words.
- It does not print a Regulatory Fee line in the 5.18.107 layout (§FW.3.4).
- It does not add the kit note to the website chat (§FW.3.2).

**Known limits:**
- **A staff quotation without the fee line.** A staff quotation for a kit without the Regulatory Fee line shows "All
  prices are inclusive of all taxes." under a Total the invoice will exceed. The staff rule and N-FW6 cover this; no code
  does (§FW.3.1).
- **Two totals for one sale.** After the switch-on, the assistant's quotation includes the fee. A staff quotation made
  without it is 437,036 lower for the same sale. The same staff rule applies.
- **Two totals from the assistant, before the switch-on** (B11). Until the full layout is on, the live block's total
  leaves the fee out while the model's own list may include it, as it may today: the fee is in its data as a one-time
  item. The block's tail says the fee is paid on top. TOTAL_TO_GET_CONNECTED's new text, which makes the fee part of the
  model's TOTAL, is written only at the switch-on (§FW.3.10 step 8), and stays through a later pause.
- **The website chat** carries no kit note: a bare kit price there names the fee only if the model lists it (A10).
- **Messages already sent.** Without FW-O2, the messages already sent with the old sentences keep closing follow-ups
  until they leave the last 60 messages.
- **A rollback to 5.18.108** brings back the URA/UCC quotation line, Support Charges in the assistant's HARDWARE, the
  feed's JSON, the tools API and the hardware import, the prompt's TAX rule, and the "ucc" closings (§FW.3.9).
- **The website's "Total today"** leaves the fee out until the website is changed (FW-O6).

---

## FW.7 Order of work

1. The owner runs N-FW1…N-FW7 (§FW.5.1: written, rehearsed and reviewed 19 Dec, and handed over the same day).
2. If N-FW1 or N-FW2 contradicts the design, or any reading is INDETERMINATE, it goes back to the owner.
3. The design is revised if needed and reviewed again. Then it is built inside 5.18.109, after Part H's guard change.
4. The owner's "now" acts (§FW.3.10 steps 1–3) can happen at any time after step 2 of this list.

---

## FW.8 Review record

### Review 1 (draft 1 → draft 2), 18 Dec: two independent lenses, 21 findings (7 major)

The findings are in `wip/design-fee-wording/review1.md`, verbatim. Each was checked against the code or measured before
it was taken.

| Finding | Disposition |
|---|---|
| C1, O5 (major): a `withheld` kind becomes an accessory in `load()`; the assistant, feed and shop would show it | Taken: §FW.3.3 (`load`, `resolve`, the key readers, every list), §FW.3.8 (tests through `getProducts`, `test_shop_part1`, a new weakened copy) |
| C2, O2 (major): the FW sentence is false under the 5.18.107 layout after a switch-off or a rollback; `--restore` gated on the switches; QD14's reason misstated | Taken: one sentence true under both layouts (§FW.3.2), `--restore` not gated, no restore on switch-off or rollback (§FW.3.9, §FW.3.10), the reason corrected |
| O1 (major): the sentences were presented as decided, and the owner's words were shortened | Taken: quoted in full; the words became FW-O7, for the owner to confirm |
| O3 (major): staff quotations without the fee under "inclusive of all taxes"; no known-limits section | Taken: the staff rule, step 2, N-FW6, §FW.6 known limits |
| O4 (major): 5.18.109 also carries Parts H, S, N, L, E and V/U; A10/R16 specified as "exactly the FW lines"; guard order; Part S's reminders; after-only printing | Taken: the header, §FW.3.4 (after Part H), §FW.3.5 (Part S), §FW.3.9 (A10/R16 by declared replacements; each part's steps) |
| C3: an empty needle, and TEXT matched anywhere | Taken: the effective tail text and a full-block flag (§FW.3.2), with test cases |
| C4: A10/R16 cannot show "differs by exactly" | Taken: §FW.3.9 |
| C5: MQF1, MQF3 and MQF49 become undetectable | Taken: a test-only monthly-fee fixture; MQF49 retired with `FEE_NOTE` |
| C6, O8: the legacy list matched by length only; 314 is a first-match count | Taken: N-FW5 |
| C7: `seed_knowledge.php --refresh-seeded` exists | Taken: §FW.3.6, step 5 |
| C8: the tools API returns the unsplit list | Taken: the split applies there (§FW.3.3) |
| O6: a third option, "paid on top", true under both layouts | Taken: it is now the proposed sentence |
| O7: the uCRM acts need no release | Taken: steps 1–3 "now", each with its check |
| O9: no stop rules on N-FW1 and N-FW2 | Taken: any non-zero count goes to the owner before the build |
| O10: a rollback brings Support Charges back; archiving was not an option; no staff rule | Taken: §FW.3.3, §FW.3.9, FW-O4 |
| O11: the Knowledge Base texts were ambiguous; the plan-price scope | Taken: full texts in §FW.3.6; the RULE row settles plan prices |
| O12: nothing says what the fee is, so the model would guess "UCC" | Taken: FEE_REGULATORY, in FW-O7 |
| O13: XT's steps and revived follow-ups | Taken: §FW.3.5, step 6 |

### Review 2 (draft 2 → draft 3), 18–19 Dec: two independent lenses, 21 findings (1 major)

The findings are in `wip/design-fee-wording/review2.md`, verbatim. Review 2 judged review 1's fixes: of the 21, 9 held in
full and 12 in part; each part-fix is closed by a review 2 finding below.

| Finding | Disposition |
|---|---|
| B1 (major): with only the full layout off, every quotation is refused (`full_off`) and handed to a colleague; the live block does not return | Taken: §FW.3.10's fault section gives both choices and what each does; the rehearsal expects it |
| A1: "exactly once" fails per prompt; the cases must be declared | Taken: §FW.3.9, each replacement declares its cases |
| A2: removing the prompt's generic monthly text while the month code stays | Taken: the generic text stays, tested with the fixture (§FW.3.3, §FW.3.4) |
| A3: the prompt's TAX rule still says never assume inclusive | Taken: reworded on Uganda to defer to a stated fact (§FW.3.6), declared to A10/R16 |
| A4, B (O12 residue): a tbc row naming the fee beside a fact about it | Taken: the fee stays out of the tbc title; the seed guard extended |
| A5: FEE_REGULATORY's route into the live table | Taken: the seed and `--only`, with its dry-run count (§FW.3.10 step 5) |
| A6, B9: the whole split in the tools API moves the Regulatory Fee out of `hardware` | Taken: `FeeProducts::withhold()` alone there (§FW.3.3) |
| A7, B8: `import-from-ucrm` can put Support Charges on the plugin's Hardware list; two staff tools unnamed | Taken: the import skips withheld names; N-FW7; step 1; the two tools named |
| A8: FW-CA1's rows, controls and the feed's cache | Taken: stage A's rows, two planted controls, the cache named (§FW.3.9) |
| A9 (C2 residue): a rollback also brings Support Charges back in the feed's JSON and the tools API | Taken, corrected: the website shows it as no card (its kit cards are /kit\|package/ only), so the rollback list names the JSON, the tools API and the import |
| A10: the website chat appends no kit note | Taken: recorded (§FW.3.2, §FW.6) |
| B2 (O13 residue): XT's steps cannot come before the next follow-up run | Taken: stage A counts tagged clients and stops above zero (§FW.3.5, §FW.3.9) |
| B3 (O12 residue): "Its amount is in our price list" is untrue | Taken: FW-O8, the sentence dropped, for the owner to confirm |
| B4: "the Regulatory Fee is not a tax" was decided by nobody | Taken: dropped from RULE_NEVER_CALCULATE_TAX |
| B5 (O7 residue): clause 2 is a Twig conditional, and the doctor cannot see it | Taken: one exact find-and-replace inside the line; the check on XT's staff-only client with `--keep`; the doctor gains the check in 5.18.109 |
| B6 (O9 residue): silent passes on NOT READ or zero denominators; N-FW1's objects; N-FW6's window | Taken: denominators and INDETERMINATE stop rules; N-FW1's two objects; N-FW2 to the owner at once; `--since` for N-FW6 |
| B7 (O3 residue): no channel for the staff rule | Taken: the owner's instruction, recorded, and the training card line (§FW.3.3) |
| B10 (O1 residue): the owner's words read in the harsher sense | Taken: both readings stated; the wording meets the first |
| B11: two totals from the assistant before the switch-on | Taken: TOTAL_TO_GET_CONNECTED written at the switch-on; recorded in §FW.6 |
| C4, C7, C8 (review 1, partly) | Closed by A1, A5 and A6/A7 above |

---

## FW.9 Built: milestone M5 of the 5.18.109 build (19 December 2026)

### FW.9.1 Three owner decisions after the design (`wip/build-5.18.109/owner-decisions.md`, PLAN.md A-19)

| | Question | Decided |
|---|---|---|
| **O-8** | Build Part FW first and release it with what is built? | *"Ship FW first (Recommended)"*. **A-19:** the release is Parts E, V and U (each switched off) with FW and O15. Parts H, S, N, L and XT move to the next release. Migration 093 stays. §FW.3.9's rules for Parts H, S, N, L and XT apply when those parts ship |
| **O-9** | Put the fee's amount into the three tax texts now, before the release? | *"Yes, add the amount now"*. Done on the server on 19 Dec at 15:39:50 UTC (`scripts/fee-amount-now.sh`): the interim sentence with the amount read from uCRM, the same text in all three. On 5.18.109 that script and its restore refuse, pointing to `fw-wording.sh` |
| **O-10** | After the deploy: Part FW's sentence without the amount, or with it? | *"FW words with the amount (Recommended)"*. `fw-wording.sh` writes "Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee of UGX <amount>, paid on top of the kit price.", the amount read from uCRM's product named exactly "Regulatory Fee". The code defaults keep FW-O7's sentence without an amount |

### FW.9.2 The plugin (build branch `wip/5.18.109-next`)

The design of §FW.3.1–§FW.3.6 and §FW.3.8, with one change of detail. `FollowUpPolicy::threadText()` takes a fourth
parameter, `$uganda`, which its two callers pass from the tenant profile; the strip lives in its own function, which never
calls `threadText()` again (a weakened copy that forced the gate open recursed until the process was killed). Every
changed hunk carries its 5.18.109 marker, and the release layer (`tests/fixtures/r109_revert.php`) declares every file.

### FW.9.3 The staff tools (repository root)

- `scripts/fw-wording.sh` and `.php`: as §FW.3.2, with O-10's amount and the states O-9 left (its harness 73/0, with S13:
  the readers' copies of the two amount patterns are fee-amount.php's and fw-wording.php's exactly).
- `scripts/lib/ai_check.php`: each tax text named (FW's sentence, with or without the amount; O-9's; the interim), the
  quotation tax line, whether the three are one sentence, a quotation record carrying a withheld name, the withheld names in
  the lists, and the plans O15 leaves out.
- `scripts/part-e-readings.php`: N-QF6's labels; both N-QF13 surcharge readings retired, and their two GET paths taken out
  of its allow-list; N-QF1 and N-QF5 read Support Charges as withheld on a 5.18.109 plugin.
- `scripts/fee-wording-readings.php`: N-FW4 names O-9's sentence and FW's with the amount; its harness 304/0.
- Retired, each refusing with a pointer to `fw-wording.sh`: `tax-wording-now.sh`, `tax-wording-restore.sh`,
  `qf-wording-switch-on.sh`, `qf-wording-restore.sh`; and, on 5.18.109, `fee-amount-now.sh` and `fee-amount-restore.sh`.

The checks M5 ran are in `wip/build-5.18.109/MILESTONES.md`.
