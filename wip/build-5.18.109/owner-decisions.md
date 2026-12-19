# 5.18.109: the owner's decisions during the build

## 19 Dec, after the re-map (PLAN.md §3.3, asked in plain words)

| Id | Question as asked | Answer |
|---|---|---|
| O-3 | A new customer, known only by their phone number, replies YES to the assistant's quotation (or says they have paid). Should the system also save them as a lead at that moment (and, with the uCRM lead sync on, create their uCRM client "Customer")? | **"Yes, save the lead (Recommended)".** QF's reviewed order stands (docs/77 M18, QF71, MQF27): `captureContact()` and its emit before `quotationYesTurn()`. |
| O-2 | After a YES or payment hand-over, should the assistant still ask for name and email on a later reply? And while its own quotation waits for a YES (72 h)? | **"No, in both cases (Recommended)".** Part N gains item 7c: no `cq_yes` row in the conversation, and no `cq` row younger than `connection_quote_yes_hours`. |
| O-1 | Should Part S's same-day reminder go about 3 h after a customer goes quiet while they hold the assistant's own quotation ("Reply YES", 72 h)? | **"Wait for the 72 hours (Recommended)".** The skip is in the run, before the model call, keyed on the newest `cq` row younger than `connection_quote_yes_hours`; Uganda only; with its own case and weakened copy. |
| O-7 | If a priced reply also asked for name and email (Part N), should Part H's "Hi" still be sent? | **"No Hi on that reply (Recommended)".** A turn that appended N's question writes no `wa_price_hi` row. M6 builds the write; M7 adds this clause (A-14). |

## 19 Dec, the Regulatory Fee missing from the assistant's quotations

The owner pasted an assistant reply (no person's name or number in it; prices and plan names only) whose totals leave the Regulatory Fee
out, and wrote: *"we have to provide proper prmot that ai reply with regulatory charges as well currently is not quoting
in any message"*. Measured at `3767406`: the reply was typed by the model (its amounts read "2,150,000 UGX" and it has no
"TOTAL WITH THE FIRST MONTH" line; `ConnectionQuote::render()` prints "UGX 2,150,000" and that line); its last sentence is
the kit note (`KitTaxNote::apply`), which holds QF-O12's interim sentence and names the fee with no amount. Part FW
(docs/80 §FW.1) is the designed fix: the fee as its own priced line in the block and, at the switch-on, in the model's own
TOTAL (TOTAL_TO_GET_CONNECTED, B11).

| Id | Question as asked | Answer |
|---|---|---|
| O-8 | How should Part FW be scheduled (planned as M5, with the release waiting for every part)? | **"Ship FW first (Recommended)".** FW is built right after M3; 5.18.109 is cut with Parts E, V, U (all off) and FW. H, S, N, L and XT move to the next release. |
| O-9 | Until that release, should the quotation's closing sentence state the Regulatory Fee's amount (a settings change on the server; the TOTAL line still leaves the fee out; a typed amount does not follow uCRM)? | **"Yes, add the amount now (Recommended)".** The amount is read from uCRM's "Regulatory Fee" product when the command runs, never typed. All three tax texts get the same sentence, as on 11 Dec, because `KitTaxNote::apply` skips the kit note only when the exact sentence is already in the reply (`R/lib/KitTaxNote.php:82`): changing the closing sentence alone would print the old one under it. |

**O-9's result, 19 Dec 15:39:50 UTC** (`scripts/fee-amount-now.sh`, the owner's log, installed `3767406`): before, all
three texts held the interim sentence of 11 Dec, file and store row the same; uCRM listed 56 products, exactly one named
"Regulatory Fee" (product id 59, UGX 437,036); answered YES; after, all three hold the sentence with the amount UGX
437,036, read back from the file and the store row. The assistant names the fee with its amount from its next reply; its
totals still leave the fee out until Part FW's switch-on. The way back is `scripts/fee-amount-restore.sh`, its own
command; it comes before any rollback of 5.18.108.

## 19 Dec, the fee sentence after the deploy (the critics' CC-01, `map-FW.json`)

| Id | Question as asked | Answer |
|---|---|---|
| O-10 | When 5.18.109 is deployed, what should the assistant's fee sentence say until the full quotation is switched on? Today (O-9) it names URA and the amount; the approved FW sentence (FW-O7) has no amount; FW-O3 wrote it right after the deploy. | **"FW words with the amount (Recommended)".** Right after the deploy, whatever the switches read (FW-O3 kept): *"Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee of UGX <amount>, paid on top of the kit price."* — the amount read from uCRM's one product named "Regulatory Fee" when `fw-wording.sh` runs, never typed; a later price change is followed by running it again. No tax office named (FW-D3); the amount stays (O-9). The code defaults (`DEFAULT_NOTE`, `DEFAULT_TAX_LINE`) stay the FW sentence without an amount, since code cannot know the price. |
