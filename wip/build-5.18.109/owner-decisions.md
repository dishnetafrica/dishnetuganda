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

## 20 Dec, the release cut's questions (PLAN A-20 CC-22; drafts in the cut map, asked with the deploy script's design)

Asked on 20 Dec, after cut 1 (`d8aa5ce`), before the deploy script's design (root docs/81 §R.6). Each answer is the
recommended one.

| Id | Question as asked | Answer |
|---|---|---|
| O-4 | After the 5.18.109 update is installed, in what order should its new features be switched on? (Every one arrives switched off; the new fee wording works at once.) | **"Fees first, then rest (Recommended)".** Same day: the fee sentence with the amount (`fw-wording.sh`), the AI's fee notes (Knowledge Base part 1), hiding the two non-internet plans (O15), then the checks. Next: Part E and Part U together (H0, H0b). Then Part QF's full quotation once the owner's uCRM steps are done (FW steps 7–9). Last: Part V (H0c) |
| O-5 | Should win-back messages to customers whose service has ended start with this update, even though the "No Auto Reply" tag only starts working in a later update? | **"Start after a check (Recommended)".** The owner runs the read-only readings (N-V1–N-V3) before the deploy; Part V goes on as the last step, with Part X's list ("Numbers the assistant never answers") the only hold for a former customer until Part XT ships. If the readings show today's win-back sending, Part V goes on right after the deploy instead (§Z.3 V1), so nothing stops |
| O-TAG | This update brings back about 300 follow-up messages a month that the old "UCC" wording was blocking. Does any client in uCRM carry the "No Auto Reply" tag right now? | **"None, I confirm (Recommended)".** Stage A's FW-G1 tag line is a typed owner attestation: no client carries the tag, or every tagged client's numbers are on Part X's list. Any other answer is NO-GO with nothing changed (A-9, R1-16) |
| O-IDS | To hide the two non-internet plans (ICT Consultancy Services and the AI ShopBot hosting charge) from the AI, we need their uCRM plan numbers. How will you give them? | **"From the readings log (Recommended)".** The owner runs the read-only readings before the deploy and sends the log file; N-QF13 lists every plan as id and name. The two ids are sent back for the owner's OK, and the owner's own `set_config ai_plan_exclude_ids` after the deploy uses them |

**Not asked; the design's recommended default stands** (each recommended "no change" or already settled):
- O-KB1: the Knowledge Base's three fee and tax notes (part 1) go in on the deploy day, right after the fee sentence,
  with a trial run first (docs/80 §FW.3.10 step 5); the total note waits for the switch-on.
- O-PAUSE: the fee sentence with the amount stays through a pause of the full quotation and through a rollback; nothing
  is run for either (docs/80 §FW.3.9; O-10).
- O-8E: Part E's alert stays as built, with no "replied YES / paid" clause (PLAN §3.3 O-8, "no change").

### The readings before the deploy (20 Dec, 05:19:59 UTC; `scripts/part-e-readings.sh` on `3767406`, the owner's log, exit 0)

Every section read; uCRM 22 GET, 0 refused. What the release needs from it (counts and ids only):
- **O15's two plans (O-IDS):** N-QF13 lists 8 service plans; the two that are not internet plans are **id 10** ("ICT
  Consultancy Services") and **id 12** ("Monthly AI ShopBot Hosting & API Usage Charges"). Neither is 2 or 3 (the two
  Residential plans). None reads archived. **Confirmed by the owner, 20 Dec:** "Yes, hide 10 and 12 (Recommended)" —
  the printed same-day step is `set_config ai_plan_exclude_ids 10,12`, the owner's own command after the deploy.
- **Win-back (O-5, RD13):** N-V3 — **0 win-back claims, ever**. 5.18.108's win-back asks uCRM for status 3, then 5;
  N-E1 finds only codes 1 (49 services, 39 clients) and 2 (21 services, 20 clients), so it has never had anything to
  send. Part V off at the copy therefore stops nothing, and H0c is printed last (O-5's main branch, not V1's). N-V2: uCRM
  applies `statuses[]=2` (21 rows, all at 2). N-V1: 7 services ended in the last 30 days.
- **Part U (N-U1):** a live service 39 clients (isLead no); only ended services 8; no services 394 (384 leads).
- **The tax texts (FW-G1 a):** all three hold O-9's sentence with the amount, one text (as expected).
- **The standard records (FW-G1 c, N-QF5):** records 10 and 11 carry neither fee — the owner's FW step 2 is not done
  (needed before Part QF's switch-on, not before the deploy). Support Charges is product 43, present (FW-G1 b).
- **The revived follow-ups (RD14, N-QF11):** 339 enquiry follow-ups closed "escalated" in 30 days, 333 of them with
  "ucc" in the reason; `followup_auto_send` on, `followup_daily_cap` 20 per line per day (N-HL1, N-HL9: sales-001 and
  sales-003 already reach the cap on 6 and 4 days in 30). From the copy, FW's strip keeps such follow-ups open, so the
  cap paces them.
- **The settings text:** v10 in every layer (N-HL2). `ai_crm_lead_sync` off, `identity_enabled` off.
