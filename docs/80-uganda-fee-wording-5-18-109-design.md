# Part FW: plain quotation wording, the Regulatory Fee as one plain line, no Support Charges (design, draft 2, 18 December 2026)

**Status:** DESIGN ONLY. Nothing is built, and nothing changes on the server or in uCRM. Draft 2 takes review 1 (21
findings, 7 of them major; §FW.8). It rests on the owner's decisions of 18 December (FW-D1…FW-D4, §FW.4) and two
read-only research passes over the deployed release (`wip/design-fee-wording/research-18dec.md`, kept verbatim).
- **Still open, and the owner's:** the exact wording (FW-O7) and the other open questions of §FW.4, and the readings of
  §FW.5, which come before the build. N-FW1 and N-FW2 can each send the design back to the owner.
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
- on the proposed sentences: *"make is simple wording try to not metioned clearly"*. The owner also asked for wording
  that would make the fee confusing; that part was declined. The wording stays short and names no tax office, but it
  still names the fee the customer pays (§FW.4, FW-D3);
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
| No Support Charges | The assistant lists "Support Charges — 50,000 one-time" under HARDWARE and may add it into a total (Research I13, M10) | Withheld everywhere the assistant, the public feed, the shop and the tools API read, from the copy |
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
   feed publishes it too (Research I25). The tools API's products call (`R/ai_tools.php:93-95`) returns
   `getProducts()` unsplit (C8). The staff forms most likely offer it as hardware: by N-QF1's reading it passes
   `badProduct` and is spelled like no plan. That is UNVERIFIED; the forms were not run for it.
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

- **One sentence, for all three settings, byte-identical** (proposed; the owner confirms it, FW-O7):
  **"Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit
  price."** It is 113 bytes, sha256 prefix `f2c14af15851`, with no digit, and clean under the scan (measured).
  - **It is true under both layouts.** Under the live block the totals leave the fee out, and the sentence says it is
    paid on top. Under the full layout the block prints its own line instead (`QuoteTaxLine::TEXT`), and the note is held
    back (below). Outside a block, under a bare kit price, it says what the customer will pay besides.
  - So **no switch state and no rollback ever needs it restored** (C2, O2, O6). The interim sentence's restore problem
    goes away.
- **It is written right after the deploy, whatever the switches read** (FW-O3): §FW.3.10's first step after the copy.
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
    `KitTaxNote::apply`. Matching `QuoteTaxLine::TEXT` anywhere in a reply is **not** a rule. A model reply that says
    "inclusive of all taxes" in its own words still gets the note, which is the only plain mention of the fee there;
  - the "UCC"+"tax" rule stays, for a model that paraphrases.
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
- **The withhold acts on every list**, on Uganda, **before** `FeeProducts::split`'s `quote_fees_enabled` return:
  - `split` drops withheld rows from the hardware **and** the accessory lists. All four callers get it at once: the
    worker, the website chat, `ai_check` and `ai_eval`. The guard reads the data after the split, so a withheld price
    can no longer sum into a permitted total;
  - `PublicPriceFeed::build`, which already has the Uganda gate through `$dataDir`, drops withheld names from **all** its
    lists;
  - the tools API's products call (`R/ai_tools.php:93-95`) applies the same split on Uganda (C8).
- **The staff forms** are not changed in code: they are byte-identical since 5.18.103. The owner keeps the product off
  them on the plugin's uCRM catalogue screen ("Keep off the forms", `ucrm_cat_hidden`; §FW.3.10). Staff also get a rule:
  **never put Support Charges on a quotation** (O10).
- **The product in uCRM** (FW-O4): leave it, or archive it. With the code withhold, archiving costs the assistant
  nothing, and the staff forms skip archived products by themselves (`R/lib/UcrmQuoteLines.php:297-300`). Whether uCRM's
  own quotation screen hides archived products is UNVERIFIED. Deleting it is not recommended, because what uCRM 4.5.33
  does to past quotations that carry it is unknown (Research M11).
- **Every hard-coded Support Charges text goes** (Research I19, I23, M12):
  - the FEES list's monthly line and the money rule's monthly sentence;
  - the full layout's QUOTATION sentences;
  - `channelRules`' "regulatory fee, mount and support charges";
  - the YES hand-over reason, from "… with the Regulatory Fee and Support Charges" to "… with the Regulatory Fee";
  - `set_config`'s help;
  - `ai_check`'s QF-CK3 (§FW.3.7).
- **Gate:** in force from the copy on Uganda, with no switch (FW-O1), as 5.18.108's archived-plan skip was.
- **A rollback to 5.18.108 brings Support Charges back** into the assistant's HARDWARE as a one-time item, because
  5.18.108 has no withhold. The rollback says so (§FW.3.9).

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
- **The month code stays covered.** The generic monthly-fee branches of `kitFees`, `renderFull` and the guard stay in the
  code, tested against a QB fixture catalogue with a test-only monthly fee. MQF1 and MQF3 keep catching their mutations
  there (C5).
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
- **With Part XT** (O13): XT holds a tagged client only after the owner's XT steps, which are to switch on and press
  "Check this client now" for each client already tagged (docs/78 §XT.4.14). The release's order puts those steps in the
  same session as the copy, before the next follow-up run, so that a revived follow-up never reaches a tagged client.

### FW.3.6 The prompt and the Knowledge Base

- `R/lib/DishNetAiBrain.php:1100`'s "a regulatory or UCC charge, a delivery fee" becomes "the Regulatory Fee, a delivery
  fee" (Research I17, M4).
- The seed file (`R/tools/knowledge_seed.json`) is reworded, and a row whose live copy is still as seeded is corrected by
  `tools/seed_knowledge.php --refresh-seeded --only=<keys>`, after a `--dry-run` (C7). Only a row the owner has edited goes
  to the owner's AI Knowledge Base screen. N-FW3 says which is which. docs/77 §QF.8.2's recommended texts name Support
  Charges and are not to be used. The full new texts follow. None has a figure, a tax office or Support Charges.
  - **TBC_REGULATORY**, title: *licensing or legality questions, and who sets the Regulatory Fee or why — not its amount,
    which is in the price list*.
  - **TOTAL_TO_GET_CONNECTED**, `answer`: *Never answer this with the kit price alone. Give it as a list — the kit, the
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
    not a tax: it is its own line, at the price in the live catalogue. Where a charge is unclear, say the quotation confirms
    it and hand over.* The pinned phrases "never folded into the total" and "a levy or any statutory figure" are kept
    (`test_total_to_get_connected`).
  - **New, FEE_REGULATORY** (a fact; O12; the owner confirms it, FW-O7). Title: *What is the Regulatory Fee*. Answer: *The
    Regulatory Fee is a one-time registration fee for each Starlink kit, paid on top of the kit price. Its amount is in our
    price list.* (135 bytes, sha256 prefix `3a833bcf82b2`, no digit, scan clean; measured.) Without it, the model answers
    "what is this fee?" from general knowledge, and the likely answer names the tax office the owner removes.
  - Kept: the row saying invoices carry an official URA EFRIS fiscal code. It states a fact about invoices, not a price
    (FW-O5).
- **Plan prices.** RULE_NEVER_CALCULATE_TAX now says the listed prices are inclusive, which settles the plan-price
  question the research raised (Research I18, M17). The PRICES fact (the FW sentence) speaks of kits, and the rule covers
  every listed price.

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
  - N-FW1 to N-FW6 are added (§FW.5).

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
  text enters them. The check takes 5.18.108's prompt and applies **every part's declared sentence replacements**, each
  asserted to occur exactly once, Part FW's being the one at `DishNetAiBrain.php:1100`. It then requires
  `cases=12 same=12`. Measured: Part FW alone changes exactly the `sales` and `sales_identified` cases. The FEES and
  QUOTATION texts are proved by the QG tests, not by A10/R16.
- **FW-G1 (stage A, read only):**
  - the three settings' sha256 prefixes, reported;
  - whether the Support Charges product is present, kept off the forms, or archived;
  - whether the standard records carry the Regulatory Fee line.
- **FW-CA1 (after the copy, on a copy, through the installed code):**
  - the withheld name in no list of `getProducts()` → `split()`, the feed, the shop or the tools API;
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
    HARDWARE as a one-time item, unless the product has been deleted; and the "ucc" follow-up closings (O10).
- **The rehearsal** (`scripts/harness/deploy-5.18.109/`) builds 5.18.108's live state (QF off, the interim sentence),
  then runs:
  - the deploy;
  - the after-check;
  - the steps of §FW.3.10, including `fw-wording.sh` and its restore;
  - the switch-on;
  - a fault switch-off;
  - the rollback.
  Each run goes alone (known limit 6). Where a from-scratch record cannot finish in one container session, the record is
  kept in parts (5.18.108's amendment R2).

### FW.3.10 The owner's steps (replaces docs/77 §QF.16)

**Now, before the build: the readings** of §FW.5 (read only). N-FW1 and N-FW2 can send the design back to the owner.

**Now, needing no release** (O7). Each is the owner's act, each is independent, and each is checked afterwards:
1. On the plugin's uCRM catalogue screen, **keep Support Charges off the forms**.
2. **Only if N-FW2 confirms the fee is charged on kit sales:** add the Regulatory Fee to both standard quotation records
   on the same screen. From then on, **every quotation that carries a Starlink kit carries the Regulatory Fee line, and
   none carries Support Charges** (the staff rule; O3, O10).
3. **Paste "All prices are inclusive of all taxes."** into uCRM's quotation template clause 2, in place of the URA/UCC
   sentence and "Nothing is added on top.". Then check it with `tools/pdf_template_doctor.php` on a staff-only test
   quotation.

**After the deploy, in the first session:**
4. **The wording:** `scripts/fw-wording.sh`, typed YES. All three settings get the FW sentence in one write. This step
   does not depend on the switches.
5. **The Knowledge Base:** the seeded rows through `seed_knowledge.php --refresh-seeded --only=…`, `--dry-run` first; the
   edited rows on the AI Knowledge Base screen; and the new FEE_REGULATORY row (§FW.3.6).
6. **Part XT's steps** (docs/78 §XT.4.14), before the next follow-up run (§FW.3.5).
7. **Checks:**
   - `--after-only` again;
   - the AI check, which reports the FW sentence's prefix, no withheld name, and QF-CK3 clean;
   - N-FW3, which reports no UCC, URA or Support Charges in the rows.

**The switch-on, when the owner chooses, in one session:**
8. `quote_fees_enabled` 1, then `connection_quote_full_enabled` 1, each its own command (`set_config` refuses the other
   order).
9. Checks:
   - `--after-only` again;
   - the AI check: the FEES list holds the Regulatory Fee and nothing else, and QF-CK1 builds;
   - test chats from a staff number only;
   - a test uCRM quotation only for a client whose contacts are staff's.

**A fault, a switch-off, a rollback** (O2; replaces docs/77's remedy and switch-off):
- A fault in the full block: switch `connection_quote_full_enabled` off alone. The live block returns, and the FW
  sentence is true under it. Nothing is restored.
- Both switches off, `connection_quote_full_enabled` first: the same.
- A rollback: both switches off first, then the rollback (§FW.3.9). The wording needs no restore. `fw-wording.sh
  --restore` exists only to undo the wording itself, for example if the owner wants other words.

Gone from docs/77's switch-on: the new plans and their undo (QF-O15), the surcharge and the billing test (QF-O3,
QF-O14), and the Support Charges quantity rule.

---

## FW.4 Decisions

### The owner's decisions, 18 December 2026: DECIDED

| | Decision | The owner's words |
|---|---|---|
| **FW-D1** | Quote the plans as uCRM bills them: Residential 329,000, Lite 249,000. No new plans. Supersedes QF-O13 and QF-O15 | *"329,000 (as billed)"*; *"ok let me make it simple let me put correct priceing on thodes products"* (done 18 Dec; the second `--after-only` PASSED) |
| **FW-D2** | No Support Charges anywhere quoted. Supersedes QF-O14 | *"if we are doing billed charges no need to put supoprt charges"* |
| **FW-D3** | No tax office named; short, simple wording. The fee the customer pays is still named: the part of the request that would blur it was declined | *"lets remove ucc and ura charnges are included design some better wording"*; *"make is simple wording try to not metioned clearly"* |
| **FW-D4** | The Regulatory Fee is one plainly named one-time line | *"Plain fee line"* |

### Still open, each with a recommended default

| | Question | Recommended |
|---|---|---|
| **FW-O1** | Support Charges withheld from the copy, or behind a switch? | **From the copy**, on Uganda, with no switch (§FW.3.3) |
| **FW-O2** | Should the follow-up scan skip the plugin's own old sentences? This brings back the enquiry follow-ups and same-day reminders those sentences were closing | **Yes, from the copy** (§FW.3.5), once N-FW5 has said how many. Without it, rows already sent keep closing follow-ups until they leave the last 60 messages |
| **FW-O3** | When is the assistant's sentence written? | **Right after the deploy**, whatever the switches read (§FW.3.2): it is true under both layouts |
| **FW-O4** | The Support Charges product in uCRM: leave it, archive it, or delete it? | **Leave it or archive it.** The code withholds it either way. Do not delete it (§FW.3.3) |
| **FW-O5** | Keep the Privacy policy's "Uganda Communications Commission" disclosure and the "URA EFRIS fiscal code" invoice row? | **Keep both**: neither is a price claim |
| **FW-O6** | The website: "Total today" leaves the Regulatory Fee out (`prices.js`), and its notes say "VAT inclusive". Change it? | **Later, as a website change**, not in this release |
| **FW-O7** | **The exact words.** Under every quotation: "All prices are inclusive of all taxes." For the assistant: "Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit price." The new Knowledge Base fact: "The Regulatory Fee is a one-time registration fee for each Starlink kit, paid on top of the kit price. Its amount is in our price list." | **These three, as written.** The build pins their bytes (sha256 prefixes `2811e092abdf`, `f2c14af15851`, `3a833bcf82b2`), so the owner confirms them first |

---

## FW.5 Readings needed before building (read only, run by the owner)

Counts and flags only. No text, no amount beyond what the design already states, and no client.
- **N-FW1 — is Support Charges billed to anyone?** FW-D1 and FW-D2 hold only if no billing service carries it. N-QF10
  (11 Dec) found no last plan invoice with it. N-QF13's surcharge part (18 Dec) was NOT READ, because uCRM answered
  something that is not a list. N-FW1 repairs that reader and counts, per plan, the billing services that carry a Support
  Charges surcharge or a recurring Support Charges item. **Any count above zero goes back to the owner before the
  build** (O9): the plan-only monthly figure would understate those bills.
- **N-FW2 — is the Regulatory Fee charged on kit sales?** Over 60 days it counts the invoices that carry a Starlink kit,
  and of those, the ones that carry the Regulatory Fee. N-QF7 found only 10 of 339 quotations carrying a fee line.
  **Any kit invoice without the fee goes to the owner as a question before the build** (O9). The question covers the
  sentence, the FEE_REGULATORY fact, the standard records (step 2) and the switch-on, and the owner sets the threshold.
- **N-FW3 — the live Knowledge Base rows.** For TBC_REGULATORY, TOTAL_TO_GET_CONNECTED, RULE_NEVER_CALCULATE_TAX and
  FEE_REGULATORY, it reports whether each row is seeded, edited or absent, and whether it names UCC, URA or Support
  Charges. Flags only, never text.
- **N-FW4 — the three tax settings**, as sha256 prefixes. N-QF6 already prints them.
- **N-FW5 — the follow-up scan's effect** (C6, O8). Over 30 days of follow-ups closed as escalated, it re-scans each
  thread with the proposed strip and counts those that would no longer escalate, by the first word that remains. It
  compares the kept pre-11 Dec values (`/root/dnb-sales/tax-wording-kept.json`) with the legacy list by sha256 (old TEXT
  `0c7bae58753c`, old `DEFAULT_TAX_LINE` `afa4b4c70f61`), and reports match or no match. If either does not match, its
  text must be added to the legacy list before the build.
- **N-FW6 — kit quotations without the fee line** (O3). It counts the uCRM quotations of the last 30 days that carry a
  Starlink kit, and of those, the ones without the Regulatory Fee. It runs once before the build, and again after step 2
  as the check on the staff rule.
- **Whether the tools API is called on Uganda** (C8): no reading is needed, since §FW.3.3 applies the split there.

---

## FW.6 What this design does NOT do, and its known limits

**Not done:**
- It does not change any price in uCRM, create or archive a plan, or create a surcharge.
- It does not touch South Sudan, the website (`dishnet-web-uganda`), Part QP (docs/79, the PDF quotation), or the
  designs of the other 5.18.109 parts beyond §FW.3.9's rules.
- It does not switch anything on at the deploy. Part QF's switches stay off until the owner's session.
- It does not reopen a closed follow-up, and it does not take "ucc" off the escalation words.
- It does not print a Regulatory Fee line in the 5.18.107 layout (§FW.3.4).

**Known limits:**
- **A staff quotation without the fee line.** A staff quotation for a kit without the Regulatory Fee line shows "All
  prices are inclusive of all taxes." under a Total the invoice will exceed. The staff rule and N-FW6 cover this; no code
  does (§FW.3.1).
- **Two totals for one sale.** After the switch-on, the assistant's quotation includes the fee. A staff quotation made
  without it is 437,036 lower for the same sale. The same staff rule applies.
- **Messages already sent.** Without FW-O2, the messages already sent with the old sentences keep closing follow-ups
  until they leave the last 60 messages.
- **A rollback to 5.18.108** brings back the URA/UCC quotation line, Support Charges in the assistant's HARDWARE, and the
  "ucc" closings (§FW.3.9).
- **The website's "Total today"** leaves the fee out until the website is changed (FW-O6).

---

## FW.7 Order of work

1. The owner answers FW-O1…FW-O7 and runs N-FW1…N-FW6.
2. If N-FW1 or N-FW2 contradicts the design, it goes back to the owner.
3. The design is revised and reviewed again. Then it is built inside 5.18.109, after Part H's guard change.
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
