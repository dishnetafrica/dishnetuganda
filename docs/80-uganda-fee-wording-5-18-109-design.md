# Part FW: plain quotation wording, the Regulatory Fee as one plain line, no Support Charges (design, draft 1, 18 December 2026)

**Status:** DESIGN ONLY. Nothing is built, and nothing changes on the server or in uCRM. Draft 1 is written from the
owner's decisions of 18 December (FW-D1…FW-D4, §FW.4) and two read-only research passes over the deployed release
(`wip/design-fee-wording/research-18dec.md`, kept verbatim). It has not been reviewed yet.
- Proposed for **5.18.109**, beside Part XT (`docs/78-uganda-no-auto-reply-tag-5-18-109-design.md`). The owner: *"5.18.109
  ok continue"*.
- Uganda only. South Sudan stays byte for byte as it is.
- Part FW **revises Part QF** (`docs/77-uganda-quotation-fields-5-18-108-design.md`, deployed 18 Dec, its two switches
  off). It supersedes docs/77's QF-O13, QF-O14 and QF-O15 and its switch-on (§QF.16, suspended by §QF.15.9).

**Asked for** (the owner, 18 Dec, after 5.18.108's deploy; the full words are in `wip/design-fee-wording/owner-decisions.md`):
- quote the plans as uCRM bills them — *"329,000 (as billed)"* — and products 6 and 7 set to those prices (done 18 Dec);
- *"if we are doing billed charges no need to put supoprt charges"*;
- *"lets remove ucc and ura charnges are included design some better wording"*, *"make is simple wording"*;
- the Regulatory Fee: *"Plain fee line"*.

**Paths.** `R/` is `dishnet-hybrid-sudan/` at `3767406` (5.18.108, deployed). Paths that start `docs/`, `scripts/` or
`wip/` are from the repository root. "Research Ix / Mx" is an item of `wip/design-fee-wording/research-18dec.md`
(I = the inventory pass, M = the mechanisms pass), each with its own file:line evidence.

**Names.**
- **The quotation line** is `QuoteTaxLine::TEXT` (`R/lib/QuoteTaxLine.php:27`), printed under the Total of every Uganda
  quotation.
- **The three tax settings** are `ai_fact_kit_taxes` (the kit note), `ai_fact_prices` (the PRICES fact) and
  `connection_quote_tax_line` (the tail of the live assistant quotation). All three hold QF-O12's **interim sentence**
  since 11 Dec 05:25 UTC (sha256 prefix `bd5a8cbf75be`, read again 18 Dec 19:21).
- **The live block** is Part Q's 5.18.107 layout (`ConnectionQuote::render()`, `R/lib/ConnectionQuote.php:221-255`), on
  since 5.18.107. **The full layout** is 5.18.108's (`renderFull()`), behind `connection_quote_full_enabled`, off.
- **The fees**: the uCRM products "Regulatory Fee" (UGX 437,036, unit "Time") and "Support Charges" (UGX 50,000, unit
  "Monthly"), as N-QF1 read them (docs/77 §QF.11). No client, name or phone number appears in this document.

---

## FW.1 The answer

**Yes, and most of it is already built.** 5.18.108 shipped Part QF's fee handling switched off. Part FW keeps it, takes
Support Charges out of it, and changes three sentences:

| The owner asked | Today, on the live server | After 5.18.109 |
|---|---|---|
| No "UCC and URA" in quotations | Every quotation ends "All prices include all taxes — URA taxes and UCC charges are already in them." (`QuoteTaxLine::TEXT`, four printers, Research I1–I6) | "**All prices are inclusive of all taxes.**" from the copy; the owner pastes the same into uCRM's PDF clause 2 |
| No tax office in the assistant's words | The three settings say "Kit prices include URA taxes. …" | "**Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee.**" in the switch-on session |
| No Support Charges | The assistant lists "Support Charges — 50,000 one-time" under HARDWARE and may add it into a total (Research I13, M10) | Withheld everywhere the assistant and the public feed read, from the copy |
| The plan price as billed | Already so: the live block's Monthly is the service plan's price | Unchanged: 329,000 / 249,000 |
| The Regulatory Fee as one plain line | The live block leaves it out of both totals; only the tail sentence names it, with no amount (Research I12, M15) | After the switch-on: its own priced line, counted in One-time and in the Total |

Two things the owner did not ask for come with it, because the old wording causes them (§FW.3.5, §FW.3.6):
- **The follow-up closures on "UCC".** N-QF11 measured 314 of 321 escalated enquiry follow-ups in 30 days closed for the
  word "ucc", most of it the plugin's own sentence. New wording stops new ones; the messages already sent keep closing
  follow-ups unless the scan learns to skip the plugin's own fixed sentences.
- **The prompt's "a regulatory or UCC charge"** invites the model to write "UCC" itself.

---

## FW.2 What exists (from the research, verified at `3767406`)

1. **The quotation line is one constant with four printers**, all customer-facing, all Uganda only (Research I1–I5):
   the quote.add WhatsApp summary (`R/webhook.php:3173`), the app and KYC quotes (`R/lib/QuotationService.php:543`), the
   plugin's quote PDF (`R/lib/PluginQuotePdf.php:494`) and the full layout (`R/lib/ConnectionQuote.php:308`, off).
   uCRM's own PDF template has its own copy in clause 2 (`R/ucrm_pdf_templates/quotation_uganda/template.html.twig:273`),
   which only the owner can change, in uCRM (Research I6).
2. **Three code defaults still name URA and UCC** and come back if a setting is cleared (Research I8, I9):
   `ConnectionQuote::DEFAULT_TAX_LINE`, `KitTaxNote::DEFAULT_NOTE` and `KitTaxNote::FEE_NOTE` (URA only).
3. **The duplicate guard.** Under the live block the kit note is held back only because `connection_quote_tax_line`
   equals `ai_fact_kit_taxes` byte for byte (`stripos`, `R/lib/KitTaxNote.php:94`). The second guard, "the reply already
   says it in its own words", is keyed on the word "UCC" (`:96`) and stops working once no wording carries it.
   Measured (Research M5, M6): three identical keys → one sentence; one key different → two sentences under the block.
4. **Support Charges reaches the model** as "Support Charges — price 50000 one-time" under HARDWARE: `getProducts` keeps
   every uCRM product (`R/lib/DishNetTools.php:413-418`), and `FeeProducts::split` returns before touching fees while
   `quote_fees_enabled` is off (`R/lib/FeeProducts.php:78`). Archiving or renaming the product in uCRM does not remove it;
   only deleting it does (Research M10, M11). The public price feed publishes it too (Research I25). The staff forms
   most likely offer it as hardware: by N-QF1's reading it passes `badProduct` (a whole price, not taxable, its label
   its name) and is spelled like no plan. UNVERIFIED: the forms were not run for it.
5. **Part QF's full layout runs with the Regulatory Fee alone** once the catalogue's kits name only it: measured on a
   sketch catalogue, `once_sum=437036 month_sum=0` (Research M13). At `3767406` it cannot: with Support Charges present
   it quotes it monthly, and with the product missing it refuses every quotation.
6. **The follow-up scan never strips the plugin's own sentences in production.** `threadText()` strips them only when
   `$ownOnly = FeeProducts::fullOn()` (`R/lib/FollowUpPolicy.php:47`), and `own_len` is written only under the full
   switch, so no production row has it (Research M1). Every outbound row is scanned whole; "ucc" is an escalation word.
7. **The tools.** 5.18.108's `set_config` manages all three keys but writes one per run, so the keys differ between
   runs (Research M7). `tax-wording-now.sh` refuses on 5.18.108 and writes the fixed interim sentence; **`tax-wording-
   restore.sh` has no version check and would put the pre-11 Dec UCC texts back** (Research I30, M8).
   `qf-wording-switch-on.sh` writes texts that name Support Charges and URA (Research I29).
8. **5.18.108's rollback** reads the three keys against the interim sentence's sha256 and, for any other text, prints a
   capitals warning pointing at `qf-wording-restore.sh`, which then refuses for want of a kept copy (Research M9). It
   does not block a rollback.

---

## FW.3 The design

### FW.3.1 The quotation line (FW-D3), from the copy

- `QuoteTaxLine::TEXT` becomes **"All prices are inclusive of all taxes."** (38 bytes, no digit, clean under the released
  `scanForEscalation`; Research I1, M3). Its docblock records the owner's 18 Dec words beside the 27 Sep ones.
- A new `QuoteTaxLine::LEGACY` list holds the sentences it replaces, for the follow-up scan (§FW.3.5): the old TEXT and
  its 5.18.49 form ending " Nothing is added on top."
- The four printers read the constant and need no change. The plugin's PDF term 1 then reads "All prices in UGX. All
  prices are inclusive of all taxes." — kept as it is (a second code change for the repetition is not worth a pin).
- The repository's uCRM template clause 2 becomes the same sentence, without "Nothing is added on top." (QF-O7). **The
  owner pastes it into uCRM's quotation template** (§FW.3.10); no release reaches uCRM.
- Not changed: the other tax notes, which name no tax office — the feed's "All prices VAT inclusive", the shop's "All
  prices include VAT", the delivery notes' "taxes included where applicable" (Research I7). Aligning them is FW-O6.

### FW.3.2 The assistant's sentence (FW-D3), the defaults and the duplicate guard

- **The sentence**, for all three settings, byte-identical: **"Kit prices are inclusive of all taxes. Each kit also has a
  one-time Regulatory Fee."** (83 bytes, sha256 prefix `5316490a9f9c`, no digit, clean under the scan; Research I11).
- **It is written in the switch-on session (§FW.3.10 step 4), not before** (FW-O3). Before the switch-on the live block
  leaves the fee out of its totals, and the interim's "charged on top of the kit price" is what tells the customer so;
  the staff summary would still name URA and UCC until the deploy; and 5.18.108's rollback would print a false warning.
- **A new script writes it**, `scripts/fw-wording.sh` (modes `--status`, apply, `--restore`), on the 11 Dec pattern
  (Research M7):
  - refuses unless 5.18.109 is installed and both Part QF switches read on;
  - keeps the three current values in its own new file (mode 0600), refusing if a differing kept copy exists;
  - writes all three keys in **one** `saveOverrides` call, so they never differ;
  - reads them back from the configuration file and the store row;
  - asks for a typed YES; its restore asks for a typed RESTORE and puts back exactly what it kept.
- **The code defaults** become the same sentence on Uganda, so clearing a key can never bring URA or UCC back:
  `KitTaxNote::DEFAULT_NOTE` and `FEE_NOTE`, and `ConnectionQuote::DEFAULT_TAX_LINE`. Their old texts move to the legacy
  list (§FW.3.5). South Sudan's notes are untouched (`KitTaxNote::note()` is Uganda's).
- **The duplicate guard** gains a rule that does not depend on a word: the note is held back when the reply already
  contains `QuoteTaxLine::TEXT` or `connection_quote_tax_line`'s value (case-insensitive). The "UCC"+"tax" rule stays,
  for a model that paraphrases. Under the full layout the block's own line then holds the note back (today it does so
  only through "UCC"; Research I5, M6).
- **`set_config`'s help** (Research I26): the tax line's "keep UCC and tax in it" becomes "use exactly the text of
  `ai_fact_kit_taxes`"; the recommended texts become the FW sentence; Support Charges and URA leave the help; the digit
  warning extends to `connection_quote_tax_line`.
- **Retired, refusing with a pointer to `fw-wording.sh`:** `tax-wording-now.sh`, `tax-wording-restore.sh` (which would
  put UCC back) and `qf-wording-switch-on.sh` / `qf-wording-restore.sh` (which name Support Charges). Each keeps its
  record; each gains a first-line refusal, never a deletion.

### FW.3.3 Support Charges withheld (FW-D2), from the copy

- **The catalogue** (`R/assets/shop/catalogue.json`): both kits' `fees` become `["regulatory-fee"]`. The
  `support-charges` item becomes kind **`withheld`**, keeping its `match` list, so the name is still known and refused.
- **`ShopCatalogue::withheldNameKeys()`**: the name keys of `withheld` items.
- **`FeeProducts::split`**, on Uganda, **before** its `quote_fees_enabled` return: drops hardware rows whose name key is
  withheld (Research M12). All four callers (the worker, the website chat, `ai_check`, `ai_eval`) get it at once, and the
  guard's sums read the data after the split, so a withheld price can no longer sum into a permitted total.
- **The public feed** (`PublicPriceFeed::build`, which already has the Uganda gate through `$dataDir`): withheld names
  leave its hardware list. The website shows no fee card either way (Research I25).
- **The staff forms** are uCRM-direct and byte-identical code since 5.18.103; they are not changed. The owner keeps the
  product off them on the uCRM catalogue screen ("Keep off the forms", `ucrm_cat_hidden`), §FW.3.10 step 1.
- **The product stays in uCRM** (FW-O4). Deleting it would also remove it, but what uCRM 4.5.33 does to past quotations
  that carry it is unknown (Research M11), and the code withholding holds even if it is ever re-created.
- **Every hard-coded Support Charges text goes** (Research I19, I23, M12): the FEES list's monthly line and the money
  rule's monthly sentence, the full layout's QUOTATION sentences, `channelRules`' "regulatory fee, mount and support
  charges", the YES hand-over reason ("… with the Regulatory Fee and Support Charges" → "… with the Regulatory Fee"),
  `set_config`'s help, `ai_check`'s QF-CK3 (§FW.3.7).
- **Gate: in force from the copy on Uganda, with no switch** (FW-O1), as 5.18.108's archived-plan skip was: the owner's
  decision is unconditional, and a switch that ships off would leave the defect live.

### FW.3.4 The Regulatory Fee as one plain line (FW-D4): Part QF's two switches, without Support Charges

Part QF's two switches keep their names and their order. What they switch on changes only by losing Support Charges:
- **`quote_fees_enabled`**: the Regulatory Fee leaves HARDWARE for the FEES list, **one-time**; no monthly fee exists. The
  staff summary's split (`whQuoteFees`) counts the Regulatory Fee in One-time, as it did; with `support-charges` no
  longer a fee, a Support Charges line a staff member adds by hand is counted as hardware (Research I24, M14) — the
  forms no longer offer it.
- **`connection_quote_full_enabled`**: the full layout — each option's kit, installation, mount and **"Regulatory Fee —
  UGX <uCRM price>"**, its One-time, its Monthly (**the plan as billed**), First month, Total, the payment lines and
  "Reply YES". Its refusals keep their rule — refuse rather than guess — for the Regulatory Fee only: a missing,
  duplicate or unfit product refuses the block and hands over, as §QF.3.6 designed.
- **The guard**: the one-time fee sums stay; the (plan + monthly fees) sums reduce to the plan's, since no monthly fee is
  carried (Research I22). The build verifies both by test, never by reading alone.
- **Not built:** a Regulatory Fee line in the 5.18.107 layout (Research M15's alternative). The full layout already
  prints it, is built and rehearsed, and is what the owner asked for in Part QF; a second implementation in the old
  layout would be new code with no use after the switch-on.
- **Until the switch-on** the live block is unchanged: its totals leave the fee out, and the interim sentence (still in
  force) says it is charged on top. The switch-on session is short (§FW.3.10).

### FW.3.5 The follow-up scan: the plugin's own old sentences (FW-O2)

- `FollowUpPolicy::threadText()` gains a **second strip that runs in both modes, on Uganda**: from **outbound rows only**
  (the assistant's and the plugin's, never the customer's), it removes occurrences of the plugin's own **fixed**
  sentences, matched after lower-casing and collapsing spaces:
  - the current `QuoteTaxLine::TEXT`, `KitTaxNote::DEFAULT_NOTE`, `ConnectionQuote::DEFAULT_TAX_LINE`;
  - the **legacy list**: the old TEXT and its 27 Sep form, the old `DEFAULT_NOTE` and its 5.18.48 form, the old
    `DEFAULT_TAX_LINE` (Research M2 lists them, with their lengths against docs/07's 11 Dec record).
- What stays scanned: everything the customer writes, a staff member's own words, and any paraphrase. A customer's
  "UCC" still escalates; "ucc" stays on the word list (Research M3).
- The own_len strip of 5.18.108 (the full switch) is unchanged.
- **Effect:** the rows already sent that carry the old sentences stop closing enquiry follow-ups as escalated. N-QF11
  measured 314 such closings in 30 days, and enquiry follow-up sends stopped from 7 Dec. Rows already closed stay
  closed; nothing reopens. **This brings enquiry follow-ups back to work** — a customer-visible change the owner
  decides (FW-O2).

### FW.3.6 The prompt and the Knowledge Base

- `R/lib/DishNetAiBrain.php:1100`'s "a regulatory or UCC charge, a delivery fee" becomes "the Regulatory Fee, a delivery
  fee" (Research I17, M4). The prompt's hash changes, which the deploy script's A10/R16 must expect (§FW.3.9).
- The seed file (`R/tools/knowledge_seed.json`) is reworded for new installs. **The live rows are the owner's**, on the AI
  Knowledge Base screen; the seeder never overwrites an edited row (Research I33). §QF.8.2's recommended texts name
  Support Charges and are not to be used. The new texts, with no figure, no tax office and no Support Charges:
  - **TBC_REGULATORY**, its title: "licensing or legality questions — not the Regulatory Fee, the kit's one-time fee,
    which is in the price list".
  - **TOTAL_TO_GET_CONNECTED**, its answer: "Never answer this with the kit price alone. Give it as a list — the kit,
    the installation, the one-time Regulatory Fee and any other one-time charge in the live catalogue — then a clearly
    labelled TOTAL TO GET CONNECTED, then the plan's monthly price separately, never folded into the total. A charge
    that belongs on the list but has no price in the catalogue is named as still to be confirmed, never left out. All
    prices are inclusive of all taxes; never calculate a tax or state a rate." Its WhatsApp answer gains "• Regulatory
    Fee — [from catalogue]" before the total, and its last line reads "Then [plan] per month."
  - **RULE_NEVER_CALCULATE_TAX**: "a UCC charge" becomes "a regulatory fee".
  - Kept: the row saying invoices carry an official URA EFRIS fiscal code (an invoice fact, not a price claim; FW-O5).

### FW.3.7 Staff tools: `ai_check`, the readings

- `scripts/lib/ai_check.php` (Research I27): QF-CK3 requires the **Regulatory Fee** on every standard quotation record
  that carries a kit (no Support Charges, no quantity rule); QF-CK1 builds the full layout from the new catalogue; an
  unset kit note prints the new default, never a UCC text; the FW sentence is labelled by its sha256 prefix.
- `scripts/part-e-readings.php` (Research I28): N-QF6 labels `5316490a9f9c` as Part FW's and `bd5a8cbf75be` as the
  interim; N-QF13's surcharge part is retired; N-QF10 stays (it is the evidence that the quoted price is the billed one).

### FW.3.8 Tests

Every pin the research found is re-pointed, never deleted, and each changed behaviour gets a test that fails on its
weakened copy (Research I39–I52):
- the quotation line: `test_quote_tax_line` (APPROVED → the new TEXT; "names both URA and UCC" inverted to "names no tax
  office"; §4's template clause; §5's own-words case re-made without UCC; the weakened copies re-anchored),
  `test_quote_summary`, `test_airtel_money`, and the four older-release comparisons that normalise the old sentence
  (`test_quote_company`, E10, F6), which map both old forms to the new one;
- the defaults and the duplicate guard: `test_kit_tax_note`, Q08/Q09 and `qc_block`, new cases for the word-free rule
  (three identical keys; one key different; the full block's line; a paraphrase with UCC);
- Support Charges withheld: new cases in QB (the split drops it with both switches off and on; the feed drops it; a
  re-created product is still withheld; South Sudan unchanged), Q08 re-pointed, QB/QV/QY/QG blocks without the monthly
  fee, MQF1/MQF2/MQF46/MQF53/MQF71 re-anchored or retired with their reason;
- the scan: QF59 re-made (its "ucc" control supplied explicitly), new cases for the both-modes strip (outbound fixed
  sentence stripped; the same words inbound still escalate; a staff paraphrase still escalates);
- the prompt line: `test_total_to_get_connected:52`;
- the boundary: a 5.18.109 layer (`tests/fixtures/r109_revert.php`) declaring every changed file with its reason, as
  `r108_revert` did (Research I52).

### FW.3.9 The deploy script and the rehearsal

- `deploy-5.18.109.sh` is derived from 5.18.108's, with Part XT's checks and these:
  - **A10/R16**: the prompt differs from 5.18.108's by exactly the FW lines (the UCC line, the FEES and QUOTATION texts
    behind the switches); PERSONA is re-measured, never carried.
  - **FW-G1 (stage A, read only)**: the three settings' sha256 prefixes, reported (interim expected); the Support Charges
    product's presence, and whether it is kept off the forms; the standard records' Regulatory Fee lines.
  - **FW-CA1 (after the copy, on a copy through the installed code)**: the split withholds Support Charges with the
    switches as found; the feed's hardware carries no withheld name; the new TEXT in the three printers; the defaults;
    the both-modes strip on a planted thread (an outbound legacy sentence stripped, the same text inbound still
    escalates).
  - **No §QF.16 printing.** A PASSED `--after-only` prints §FW.3.10's steps instead.
  - **The rollback to 5.18.108** reads the three settings: the interim sentence and Part FW's sentence are both valid
    under 5.18.108 (neither names Support Charges or UCC), so no restore is printed for either; any other text is said as
    found. Part QF's switches go off first, as QD14 says.
- The rehearsal (`scripts/harness/deploy-5.18.109/`) builds 5.18.108's live state (QF off, the interim sentence) and runs
  the deploy, the after-check, the switch-on of §FW.3.10 and the rollback — each run alone (known limit 6), and in parts
  where a from-scratch record cannot finish in one container session (amendment R2 of 5.18.108's rehearsal).

### FW.3.10 The owner's steps after the deploy (replaces docs/77 §QF.16)

Only after a PASSED `--after-only`, in one session, one step at a time:
0. **Readings** (read only): N-QF13 (the fee products, the plans) and `scripts/dnb-ai-check.sh`.
1. **In uCRM, the owner's acts:** keep Support Charges off the forms on the uCRM catalogue screen; add the Regulatory
   Fee to both standard quotation records; paste "All prices are inclusive of all taxes." into the uCRM quotation
   template's clause 2 (in place of the URA/UCC sentence and "Nothing is added on top.").
2. **The AI check again**: QF-CK3 clean (the Regulatory Fee on both records).
3. **The switches**: `quote_fees_enabled` 1, then `connection_quote_full_enabled` 1, each its own command (`set_config`
   refuses the other order).
4. **The wording**: `scripts/fw-wording.sh`, typed YES — all three settings to Part FW's sentence in one write.
5. **The Knowledge Base rows** on the AI Knowledge Base screen (§FW.3.6).
6. **Checks**: `--after-only` again; the AI check (the FEES list holds the Regulatory Fee and nothing else; QF-CK1 builds);
   test chats from a staff number only; a test uCRM quotation only for a client whose contacts are staff's.

Gone from docs/77's switch-on: the new plans and their undo (QF-O15), the surcharge and the billing test (QF-O3/QF-O14),
the Support Charges quantity rule.

---

## FW.4 Decisions

### The owner's decisions, 18 December 2026: DECIDED

| | Decision | The owner's words |
|---|---|---|
| **FW-D1** | Quote the plans as uCRM bills them: Residential 329,000, Lite 249,000. No new plans. Supersedes QF-O13, QF-O15 | *"329,000 (as billed)"*; *"let me put correct priceing on thodes products"* (done 18 Dec; the second `--after-only` PASSED) |
| **FW-D2** | No Support Charges anywhere quoted. Supersedes QF-O14 | *"if we are doing billed charges no need to put supoprt charges"* |
| **FW-D3** | No tax office named; plain wording: "All prices are inclusive of all taxes." and "Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee." | *"lets remove ucc and ura charnges are included design some better wording"*; *"make is simple wording"*. Wording that blurs the fee was declined: the fee is still named |
| **FW-D4** | The Regulatory Fee is one plainly named one-time line | *"Plain fee line"* |

### Still open, each with a recommended default

| | Question | Recommended |
|---|---|---|
| **FW-O1** | Support Charges withheld from the copy, or behind a switch? | **From the copy**, Uganda, no switch (§FW.3.3) |
| **FW-O2** | Should the follow-up scan skip the plugin's own old sentences (bringing enquiry follow-ups back to work)? | **Yes, from the copy** (§FW.3.5). Without it, rows already sent keep closing follow-ups until they leave the last 60 messages |
| **FW-O3** | Write the assistant's new sentence now, or in the switch-on session? | **In the switch-on session** (§FW.3.2) |
| **FW-O4** | The Support Charges product in uCRM: leave it (withheld by code, kept off the forms) or delete it? | **Leave it** (§FW.3.3) |
| **FW-O5** | The Privacy policy's "Uganda Communications Commission" disclosure and the "URA EFRIS fiscal code" invoice row: keep? | **Keep both**: neither is a price claim |
| **FW-O6** | The website: "Total today" leaves the Regulatory Fee out (`prices.js`), and its notes say "VAT inclusive". Change? | **Later, as a website change**, not in this release |

---

## FW.5 Readings needed before building (read only, run by the owner)

- **N-FW1 — is Support Charges billed to anyone?** FW-D1 and FW-D2 hold only if no billing service carries it. N-QF10
  (11 Dec) found no last plan invoice with it; N-QF13's surcharge part (18 Dec) was NOT READ (uCRM answered something
  that is not a list). N-FW1 repairs that reader and counts, per plan, billing services carrying a Support Charges
  surcharge or a recurring Support Charges item. Counts only.
- **N-FW2 — is the Regulatory Fee charged on kit sales?** "Each kit also has a one-time Regulatory Fee" must be true.
  N-QF7 found only 10 of 339 quotations in 60 days carrying a fee line. N-FW2 counts, over 60 days, invoices that carry
  a Starlink kit, and of them those that carry the Regulatory Fee. Counts only. If most do not, the wording goes back to
  the owner before anything is built.
- **N-FW3 — the live Knowledge Base rows**: for TBC_REGULATORY, TOTAL_TO_GET_CONNECTED and RULE_NEVER_CALCULATE_TAX,
  whether each is the seeded text or edited, and whether it names UCC, URA or Support Charges. Flags only, never text.
- **N-FW4 — the three tax settings** as sha256 prefixes (N-QF6 already prints them).

---

## FW.6 What this design does NOT do

- It does not change any price in uCRM, create or archive a plan, or create a surcharge.
- It does not touch South Sudan, the website (`dishnet-web-uganda`), Part XT's design, or Part QP (docs/79, the PDF
  quotation).
- It does not switch anything on at the deploy. Part QF's switches stay off until the owner's session (§FW.3.10).
- It does not reopen a closed follow-up, and it does not take "ucc" off the escalation words.
- It does not print a Regulatory Fee line in the 5.18.107 layout (§FW.3.4).

---

## FW.7 Review record

None yet. Draft 1 goes to review before the owner reads it.
