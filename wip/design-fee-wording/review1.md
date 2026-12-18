# Part FW draft 1 — review 1 (18 Dec), two lenses, verbatim

## lens: code — 8 findings

### C1 (major) — §FW.3.3 (catalogue, withheldNameKeys, staff forms); §FW.3.8
- claim: The support-charges item becomes kind 'withheld' keeping its match list; ShopCatalogue::withheldNameKeys() reads the withheld items; FeeProducts::split drops hardware rows so named; the staff forms are not changed. No change to ShopCatalogue::load(), resolve() or test_shop_part1 is named.
- truth: At 3767406 ShopCatalogue::load() keeps only 'kit' and 'fee' as kinds: every other kind becomes 'accessory' (ShopCatalogue.php:42, :53-58). A 'withheld' item therefore turns into an accessory unless load() is changed. Measured on an extracted copy with only the catalogue change: load() gives support-charges kind=accessory, accessoryNameKeys() contains 'support charges', resolve() returns a shop item 'Support Charges 50000', and test_shop_part1.php fails 3 ("20 accessories and 2 kits" got 21/2; "every item has its photo on disk": support-charges; "the 19 without a priced uCRM product are hidden"). Even with load() changed to keep 'withheld' (a second sketch, plus the split drop), resolve() still counts it, because it skips only 'fee' (:175-177), and test_shop_part1 fails 2 (the photo check at tests/test_shop_part1.php:48 exempts only 'fee', and the hidden count goes 19→20).
- why: Built as written, the code does the opposite of FW-D2. DishNetTools::getProducts moves the product from HARDWARE into ACCESSORIES (DishNetTools.php:447-454). The assistant can then still quote Support Charges at 50,000 as an optional extra, and the guard's accessory sums permit it (AiReplyWorker.php:1205-1213). The split's hardware-only drop never sees the row. The public feed publishes it under accessories (PublicPriceFeed.php:63, :84-86) and the shop page shows it. The staff forms group it as an accessory (UcrmQuoteLines.php:889, :904, :1206), so the claim 'the staff forms are not changed' fails too. The suite fails on test_shop_part1, which §FW.3.8 does not list.
- fix: Add to §FW.3.3:
- load() keeps kind 'withheld' as its own kind (like 'fee', with no period).
- resolve() skips 'withheld' as it skips 'fee'.
- accessoryNameKeys() stays kind === 'accessory', and withheldNameKeys() is new.
- Add a weakened copy 'load maps withheld to accessory', in the manner of MQF6.
- Add test_shop_part1.php (the photo exemption and the hidden count) and QB's QF12/QF16 to §FW.3.8's re-pointed pins.
- Add a case: the withheld name is in none of HARDWARE, ACCESSORIES, feed.hardware, feed.accessories or the shop's items.
- evidence: git show 3767406:dishnet-hybrid-sudan/lib/ShopCatalogue.php:42 "'kind' => (string)($it['kind'] ?? 'accessory') === 'kit' ? 'kit' : 'accessory'"; :53-58 (only 'fee' is kept); :89-97; :175-177. Probe scratchpad fw-review/lens1/probe_load.php on sk1 (catalogue only) and sk2 (load + withheldNameKeys + split drop); test_shop_part1 run in each tree: 3767406 48/0, sk1 45/3, sk2 46/2.

### C2 (major) — §FW.3.9 (rollback) vs §FW.3.2 (FW-O3)
- claim: The rollback to 5.18.108 reads the three settings. The interim sentence and Part FW's sentence are both said to be valid under 5.18.108, so no restore is printed for either. Part QF's switches go off first, as QD14 says.
- truth: With the switches off, 5.18.108 prints the 5.18.107 layout. Its totals leave the Regulatory Fee out (ConnectionQuote.php:221-223) and its tail prints connection_quote_tax_line (:253). The rollback turns the switches off first, so after it the block reads 'Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee.' under a TOTAL TO GET CONNECTED that is 437,036 short, with no 'on top'. That is exactly the state §FW.3.2 gives as the reason to write the sentence only after the switch-on ('the interim's "charged on top of the kit price" is what tells the customer so'). The rollback also:
- puts the URA/UCC QuoteTaxLine::TEXT back in every quotation;
- puts Support Charges back into the assistant's HARDWARE (50,000, one-time) and the feed.
Neither is said. The design gates fw-wording.sh on 5.18.109 being installed and both switches on. If --restore shares that gate, it cannot run after the switches go off or after the rollback. Only three separate set_config runs would remain, and they write one key per run (set_config.php:731). The QD14 reason is also wrong here: 5.18.108 manages both keys. The switches must go off because 5.18.108's catalogue would quote Support Charges monthly.
- why: A rollback, or any switch-off on 5.18.109 itself, understates the cost to get connected by UGX 437,036 per option without saying the fee comes on top. That is a customer-facing harm the design itself identified. Breaching FW-D2 and FW-D3 during a rollback goes unsaid, and the restore path may be unreachable.
- fix: Specify the order for both a 5.18.109 switch-off and a rollback:
1. While 5.18.109 is installed and before the switches go off, run fw-wording.sh --restore to put the interim back. --restore must not require the switches on.
2. Then turn the switches off, connection_quote_full_enabled first.
3. Then roll back.
The rollback reading treats 5316490a9f9c as 'restore first' and prints that command. It never treats the FW sentence as valid under 5.18.108. It also says that a rollback brings back the UCC quotation line and Support Charges in the assistant's data and the feed.
- evidence: git show 3767406:dishnet-hybrid-sudan/lib/ConnectionQuote.php:221-223, :241-255 (render), :253. Sketch run (runner/tests/quote_followup/FW_probe.php, both off): the block's totals are 2,321,000 and 2,650,000, with no fee line. docs/80 §FW.3.2 second bullet. scripts/deploy-5.18.108.sh:8903-8907 (QD14's reason: 771a3c1's set_config cannot manage the keys).

### C3 (minor) — §FW.3.2 (the duplicate guard's word-free rule)
- claim: The note is held back when the reply already contains QuoteTaxLine::TEXT or connection_quote_tax_line's value (case-insensitive).
- truth: Part 1, the empty-value case. On PHP 8, stripos($reply, '') returns 0, not false (measured on 8.3.6). A cleared connection_quote_tax_line is absent from the config: saveOverrides unsets the key on '' (PluginConfig.php:323), and the block then prints DEFAULT_TAX_LINE through ConnectionQuote::text() (:371). Read literally, 'its value' is '', so the rule holds the note back on every reply. Measured with the rule as written: on 'The Starlink Standard Kit is UGX 1,744,000.' with the tax line cleared, the note is held back. 5.18.108's KitTaxNote appends it.

Part 2, the TEXT case. The rule fires on any reply that contains 'All prices are inclusive of all taxes.'. §FW.3.6's own TOTAL_TO_GET_CONNECTED text puts that phrase in front of the model, so a model-written answer that says it loses the only sentence naming the Regulatory Fee.
- why: The kit note is the plain mention of the one-time Regulatory Fee (FW-D4) under a kit price outside the block. Suppressing it on unrelated replies hides the fee.
- fix: Match the effective tail text only:
- the value, or DEFAULT_TAX_LINE when the value is blank, as ConnectionQuote::text() resolves it;
- never an empty needle;
- apply the QuoteTaxLine::TEXT match only when this turn appended the full layout's block. The worker knows this: $quoteBlock !== null and layout full. Pass it as a flag to KitTaxNote::apply.
Add test cases:
- the tax line cleared, on a plain kit-price reply: the note is appended;
- a model reply that contains TEXT but no block: the note is appended.
- evidence: git show 3767406:dishnet-hybrid-sudan/lib/KitTaxNote.php:94; lib/PluginConfig.php:323; lib/ConnectionQuote.php:253, :371-375; workers/AiReplyWorker.php:1008-1037 (the block is appended before KitTaxNote). Probe: scratchpad fw-review/lens1/ktn.php; php -r 'var_dump(stripos("abc",""));' gives int(0).

### C4 (minor) — §FW.3.9 (A10/R16)
- claim: A10/R16: the prompt differs from 5.18.108's by exactly the FW lines (the UCC line, the FEES and QUOTATION texts behind the switches). PERSONA is re-measured, never carried.
- truth: A10 and R16 compare HMACs of DishNetAiBrain::promptPreview() for 12 fixed contexts. The contexts use products [], the server's own configuration (both switches off) and no quotation_offer turn flag. The FEES list, the money-rule sentence, the full-layout channel text and QF_QUOTATION_* therefore never appear in any compared prompt, and a hash comparison cannot show that two prompts differ 'by exactly' some lines. Measured on extracted copies, with only DishNetAiBrain.php:1100 reworded: exactly 'sales' and 'sales_identified' change. The comparison would then read 'cases=12 same=10 differs=sales,sales_identified'.
- why: As specified, the check cannot be built. A builder either carries a meaningless signature or loosens A10 to 'any difference'. Neither proves that the prompt changed only where Part FW meant it to.
- fix: Specify the mechanism: in the baseline root's prompt, replace the one old sentence with the new one (assert exactly one occurrence), then require 'cases=12 same=12'. Alternatively, state the expected signature 'differs=sales,sales_identified'. Say explicitly that the FEES and QUOTATION texts are proved by the QG tests, not by A10 or R16.
- evidence: scripts/deploy-5.18.108.sh:1606 (PERSONA_SIGNATURE), :2359-2395 (PERSONA_PHP: products [], no turn flag), :13079-13086, :15175-15182. Probe: scratchpad fw-review/lens1/persona.php over rel/ and sk3/; the diff shows only sales and sales_identified.

### C5 (minor) — §FW.3.8 (weakened copies)
- claim: MQF1/MQF2/MQF46/MQF53/MQF71 re-anchored or retired with their reason; every other pin re-pointed.
- truth: Two weakened copies that §FW.3.8 does not name become behaviourally identical to the real code:
- MQF3 ('First month = the plan only', which replaces $plan['price'] + $f['month_sum'] with $plan['price']). After Part FW no kit carries a monthly fee, so month_sum is always 0.
- MQF49 (FEE_NOTE replaced by DEFAULT_NOTE). §FW.3.2 makes DEFAULT_NOTE and FEE_NOTE the same sentence.
MQF1 has the same problem: month_sum added to One-time is 0. The runner counts a copy that is not caught as a failure.
- why: The suite cannot pass. Either these copies are retired, which the list omits, or the tests keep a synthetic monthly-fee catalogue fixture so that the still-present month branches of kitFees, renderFull and the guard stay covered.
- fix: Add MQF3 and MQF49 to §FW.3.8 with their disposition. Either:
- retire them, recording why (no monthly fee exists, and the two notes are one sentence); or
- keep the generic month code covered by a QB fixture catalogue with a test-only monthly fee.
For MQF49 also decide whether FEE_NOTE should remain a separate constant at all.
- evidence: git show 3767406:dishnet-hybrid-sudan/tests/quote_followup/mutants_QF.php:12-20 (MQF1, MQF3), :135-137 (MQF49); tests/test_quote_followup.php header (an uncaught copy is a failure); lib/ConnectionQuote.php:214-215.

### C6 (minor) — §FW.3.5 (the legacy list)
- claim: The legacy list (the old TEXT and its 27 Sep form, the old DEFAULT_NOTE and its 5.18.48 form, the old DEFAULT_TAX_LINE) covers the plugin's own old UCC sentences; per Research M2, their lengths match docs/07's 11 Dec record.
- truth: Git history confirms these five are every form of the three constants:
- 65b1ace: DEFAULT_NOTE with 'Nothing is added on top.';
- e076632: TEXT with the same ending;
- 771a3c1/3767406: the current forms.
The pre-11 Dec setting values were appended verbatim as the kit note (ai_fact_kit_taxes, 92 bytes) and offered to the model as the PRICES fact (ai_fact_prices, 79 bytes). They match DEFAULT_TAX_LINE (92) and the old TEXT (79) by length only. No hash is recorded in the repository, and the texts exist only in /root/dnb-sales/tax-wording-kept.json on the server.
- why: If either value differs by a single character, every older reply that carries it keeps closing enquiry follow-ups. §FW.3.5's 'this brings enquiry follow-ups back to work' then does not hold.
- fix: Add a read-only reading, or an FW-G1 item: tax-wording.php's describe mode already prints the sha256 prefix of each kept value. Compare these to the legacy constants (0c7bae58753c for the old TEXT, afa4b4c70f61 for DEFAULT_TAX_LINE). Report only match or no match. If a value does not match, its text has to enter the legacy list before the build.
- evidence: docs/07-change-control.md:17424-17426 (92 and 79 bytes, 'saying UCC', no hash). scripts/tax-wording.php describe mode. Measured lengths: old TEXT 79 (sha 0c7bae58753c), DEFAULT_TAX_LINE 92 (afa4b4c70f61), DEFAULT_NOTE 94. git show 65b1ace and e076632 for the earlier forms.

### C7 (minor) — §FW.3.6 / §FW.3.10 step 5 (the Knowledge Base rows)
- claim: The live rows are the owner's, on the AI Knowledge Base screen; the seeder never overwrites an edited row. The owner rewords the three rows on the screen.
- truth: The seeder corrects any row still exactly as seeded (updated_by='seed'), but only when it runs with --refresh-seeded. tools/seed_knowledge.php offers --refresh-seeded --only=KEY[,KEY] --dry-run, the route deploy-5.18.45.sh used for one row. A hand edit sets the row as human-written, so no later seed correction can ever reach it.
- why: N-FW3 already reads whether each row is seeded or edited. For seeded rows the design makes the owner retype three long texts, which is error-prone and makes them permanently 'protected', when an existing, dry-runnable tool would apply the reviewed seed text exactly.
- fix: In §FW.3.10 step 5:
- for rows N-FW3 reports as seeded, run seed_knowledge.php --refresh-seeded --only=TBC_REGULATORY,TOTAL_TO_GET_CONNECTED,RULE_NEVER_CALCULATE_TAX, with --dry-run first;
- only rows reported as edited go to the owner's screen.
- evidence: git show 3767406:dishnet-hybrid-sudan/lib/KnowledgeSeeder.php header and apply() (UPDATE … WHERE updated_by='seed'); tools/seed_knowledge.php header (--refresh-seeded, --only, --dry-run); scripts/deploy-5.18.45.sh:293-302.

### C8 (minor) — §FW.1 table / §FW.3.3 (where Support Charges is withheld)
- claim: Support Charges is withheld everywhere the assistant and the public feed read: in the split's four callers and the feed.
- truth: ai_tools.php?tool=products is the machine API ShopBot calls (bearer ai_tools_token). It returns DishNetTools::getProducts() unsplit, so Support Charges stays in its hardware list after Part FW. Staff tools such as tools/price_check.php and tools/import-from-ucrm.php also read the unsplit list; these are staff-only.
- why: If any external brain or ShopBot client still calls this endpoint on Uganda, it keeps receiving Support Charges as a one-time item. FW-D2 says 'no Support Charges anywhere quoted'.
- fix: Either apply FeeProducts::split (or just the withhold) in ai_tools.php's products tool on Uganda, or record that the endpoint is unused on Uganda (an N-FW reading: is ai_tools_token set, and are there recent ai_tools calls in the log). Name it either way.
- evidence: git show 3767406:dishnet-hybrid-sudan/ai_tools.php:9-25 (ShopBot's surface), :93-95 (case 'products' => $tools->getProducts()). grep of getProducts callers: ai_tools.php, web_chat.php, workers/AiReplyWorker.php, tools/ai_eval.php, tools/price_check.php, tools/import-from-ucrm.php, production-preflight.php.

### verified
- The quotation line: QuoteTaxLine::TEXT is at lib/QuoteTaxLine.php:27. It has exactly four printers: webhook.php:3173, QuotationService.php:543, PluginQuotePdf.php:494 and ConnectionQuote.php:308. No other plugin code prints it.
- The new sentences' sizes and hashes, recomputed: 'All prices are inclusive of all taxes.' is 38 bytes, sha256 prefix 2811e092abdf. The FW sentence is 83 bytes, 5316490a9f9c. The interim is 142 bytes, bd5a8cbf75be.
- KitTaxNote: the 'already present' check is stripos at :94, and the UCC+tax rule is at :96. The worker appends Part Q's block before KitTaxNote::apply (AiReplyWorker.php:1008-1037), so a rule keyed on the block's line can see it.
- Support Charges reaches the model: DishNetTools.php:413-418 applies no product filter, and FeeProducts::split returns at :78 before touching fees.
- The four callers: the worker (:906), web_chat (:385), ai_check (:149, and :367/:500 for QF-CK1) and ai_eval (:50) each split before the context and the builder read the data. The worker's permittedAmounts walks ctx['products'], which holds the split data. web_chat has no amount guard.
- The full layout with the Regulatory Fee alone, measured with renderFull on a sketch where load() keeps 'withheld' and the split drops it (plans 329,000/249,000):
- One-time 2,758,036 (437,036 included), First month 329,000 '(then UGX 329,000 per month)', Total 3,087,036;
- no Support Charges line; figures 2758036, 329000, 3087036, 2027036, 249000, 2276036;
- no Regulatory Fee product: refused with fee 'missing';
- the website variant builds;
- both switches off: the 5.18.107 layout as before, with the Regulatory Fee still under HARDWARE.
- The staff summary: with support-charges no longer a fee, feeNameKeys holds only 'regulatory fee' => once. A Support Charges line typed by staff then falls to hwTotal (One-time) under both switch states, and 'then' is the active plan price (webhook.php:3029-3067, whQuoteFees :391-434).
- The follow-up scan:
- FollowUpPolicy.php:47 returns the raw join when ownOnly is false;
- own_len is written only under the full switch (AiReplyWorker.php:2817-2826);
- getMessages is SELECT *, so threadText receives direction, role and metadata;
- outbound rows are direction 'out' (assistant, agent, bot) and customer rows 'in'; the quote.add summary is stored as out/agent, 'DishNet Plugin' (NotificationService.php:2475-2490);
- the other escalation scans (QuoteChase, OfferAudience) read inbound rows only.
- The legacy list against git history: KitTaxNote 65b1ace and QuoteTaxLine e076632 (the 'Nothing is added on top.' forms) and the 771a3c1/3767406 forms. The other UCC texts that 5.18.94 removed were e-mail and legal only. deploy A18 recorded that ai_identity_line and wa_flyer_caption do not say UCC.
- PublicPriceFeed::build's Uganda gate goes through $dataDir (:31-35), and both callers pass it (prices.php:66, shop.php:49). Products that are neither an accessory nor a plan mirror are published under hardware (:70-90).
- deploy-5.18.108.sh:
- PERSONA_SIGNATURE is at :1606, with A10 at :13079-13086 and R16 at :15175-15182;
- rb_pre108 is notes only; its capitals warning points to qf-wording-restore.sh, which refuses with no kept copy (qf-wording-restore.sh:47);
- QF_INTERIM_SHA is bd5a8cbf75be.
The wording scripts:
- tax-wording-now.sh's WANT_COMMIT is 771a3c1;
- tax-wording-restore.sh has no version check;
- set_config writes one key per run (:731) and refuses the wrong switch order (:574-583).
- Staff forms: the 'Keep off the forms' action (ucrm_cat_hidden) exists, and UcrmQuoteLines excludes inactive or archived product rows (:296-305).

### unchecked
- Live values were not read: the three settings, the Knowledge Base rows, wa_flyer_caption and ai_identity_line, public_price_exclude, and the kept files on the server.
- Production runs PHP 8.1 (per the research); every probe here ran on PHP 8.3.6.
- uCRM was not checked: whether its products API returns archived flags, what deleting a product used on past quotes does, and whether the staff forms are in direct or link mode on the live install.
- Whether ShopBot, or anything else, calls ai_tools.php?tool=products on the Uganda install.
- Whether the plugin's own Hardware screen (kyc_devices.json, filled by import-from-ucrm.php) holds a Support Charges row offered by the app or KYC quote forms.
- Whether the quote.add summary lands in the same conversation that enquiry follow-ups scan (support channel vs sales); I only read that ensureConversation keys on phone + channel.
- The 5.18.109 deploy script and rehearsal do not exist yet, so FW-G1 and FW-CA1 could not be checked for feasibility beyond reading 5.18.108's equivalents.
- Interactions with Part XT (docs/78) in the same release.
- docs/77 section-by-section claims; that is the other lens.
- The full test suite was not run. I ran test_shop_part1 and the QF sections Q, QB, QG, QT, QV and QY against a sketch, which only confirms the pins §FW.3.8 already expects to change, plus test_shop_part1.

## lens: owner — 13 findings

### O1 (major) — FW.4 (FW-D3); header 'Asked for' line 15; FW.3.2
- claim: FW-D3 is listed under 'The owner's decisions, 18 December 2026: DECIDED' with the two exact sentences, and quotes the owner as *"make is simple wording"*.
- truth: The source records the owner's words on the sentences in full as *"make is simple wording try to not metioned clearly"* (wip/design-fee-wording/owner-decisions.md:14). It records the sentences only as 'Proposed' (:17-19), and says the part asking for less explicit wording 'was declined' (:15-16). Nothing records the owner seeing or accepting the declined, final wording. docs/80:15 and :282 cut the quote before 'try to not metioned clearly'. The design then pins the exact bytes: sha256 5316490a9f9c in fw-wording.sh, the readings, ai_check and the tests (FW.3.2, FW.3.7, FW.3.8).
- why: A decision the owner never confirmed is presented as binding, and the part of the request that was refused is hidden by the shortened quote. If the owner wants other words, every pin, script and test is rebuilt. If the owner meant 'do not name UCC and URA clearly' rather than 'blur the fee', the decline rests on a misreading that the owner was never asked about.
- fix: Quote the owner in full in the header and in FW.4. Move the two exact sentences into a new open question, FW-O7, that says what was declined and why (a fee the customer pays is named, never blurred). Ask the owner to confirm the exact bytes before the build pins 5316490a9f9c. Leave FW-D3 as decided only for 'no tax office named, short wording'.
- evidence: owner-decisions.md:13-19 against docs/80-uganda-fee-wording-5-18-109-design.md:15 and :282 (the same quote, shortened). git log: de0f224 'proposed wording without tax-office names'.

### O2 (major) — FW.3.2, FW.3.9 (rollback), FW.3.10 (no switch-off), FW-O3
- claim: FW.3.2 holds the FW sentence back until the switch-on because 'before the switch-on the live block leaves the fee out of its totals, and the interim's "charged on top of the kit price" is what tells the customer so'. FW.3.9 says that after a rollback to 5.18.108 'the interim sentence and Part FW's sentence are both valid under 5.18.108 (neither names Support Charges or UCC), so no restore is printed'. FW.3.2 also sets ConnectionQuote::DEFAULT_TAX_LINE to the FW sentence.
- truth: (1) Wherever the 5.18.107 layout prints, the FW sentence sits under totals that leave the fee out, which is the exact state FW.3.2 refuses to create. The layout prints after a rollback following the switch-on, after both switches go off on 5.18.109, and after `connection_quote_tax_line` is cleared before the switch-on. Measured with 3767406's ConnectionQuote::render and KitTaxNote::apply, the three keys at the FW sentence: 'TOTAL TO GET CONNECTED WITH INSTALLATION: UGX 2,321,000 … Transport is charged extra. / Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee.', with the note held back ('the note is already present'). Nothing tells the customer the fee is extra. (2) The rollback bullet tests the wrong property: 'names neither Support Charges nor UCC' is not 'true under the 5.18.107 layout'. (3) FW.3.10 replaces docs/77 §QF.16 but drops its 'A fault after the switch-on' and 'Switching off entirely' procedures (docs/77:2541-2556), and FW.3.10's 'Gone from' list does not say they went. No step restores the kept interim before the switches go off. (4) fw-wording.sh 'refuses unless 5.18.109 is installed and both Part QF switches read on', and the design does not say whether `--restore` is bound by the same rule. If it is, the kept interim cannot be put back once the switches are off, or after a rollback.
- why: Every rollback or switch-off after the switch-on leaves customers reading a connection total that leaves out 437,036 per option, with no word that the fee is extra. By the design's own reasoning that is untrue. A deploy script built to this design prints 'no restore' in exactly that case.
- fix: Add a switch-off and fault section to FW.3.10. Run `fw-wording.sh --restore` (typed RESTORE) before `connection_quote_full_enabled` 0 and `quote_fees_enabled` 0. `--restore` must work on 5.18.109 whatever the switches read. The 5.18.109 rollback must print that restore, as a refusal to go on, whenever the three keys read 5316490a9f9c. Set DEFAULT_TAX_LINE, which only the 5.18.107 layout reads, to a sentence that says the fee is on top. Alternatively, adopt one sentence that is true under both layouts (see O6), for example '…Each kit also has a one-time Regulatory Fee, paid on top of the kit price.', so that no restore is ever needed.
- evidence: docs/80:110-112, :120-121, :247-249, :269-270. docs/77:2541-2556. R/lib/ConnectionQuote.php:221-223 (one_time = kit + install + mount), :244-255 (the tail prints connection_quote_tax_line or DEFAULT_TAX_LINE). R/lib/KitTaxNote.php:94. Probe: scratchpad fw-review/lens2/scripts/p2.php run on the 3767406 tree.

### O3 (major) — FW.3.1, FW.3.10 step 1, the missing Known limits section
- claim: The new TEXT, 'All prices are inclusive of all taxes.', goes under every quotation's Total from the copy. The only fee act is 'add the Regulatory Fee to both standard quotation records' in the switch-on session. docs/80 has no known-limits section.
- truth: The quote.add summary prints '✅ ' . QuoteTaxLine::TEXT under every Uganda Total, whatever lines the quotation holds (R/webhook.php:3168-3173). So do the proforma (R/lib/QuotationService.php:543), the plugin PDF (R/lib/PluginQuotePdf.php:494) and uCRM's clause 2. N-QF7 found only 10 of 339 quotations in 60 days carrying any fee line, and N-QF5 found that neither standard record carries the fee (docs/77 §QF.11). Hand-made kit quotations will therefore go on showing a Total without the 437,036 fee under 'All prices are inclusive of all taxes.'. QF-CK3 checks only the standard records. The research flagged this (research I1 risk, I38 risk) and docs/77 §QF.10.4 listed it ('Its tax sentence is then false'), but docs/80 neither records it nor adds a staff rule. After the switch-on, the AI's quotation includes the fee while a uCRM quotation made without it is 437,036 lower. Nothing in the design compares the two or says so.
- why: If N-FW2 shows the fee is invoiced on kit sales, the customer is told 'inclusive of all taxes' under a total that the invoice later exceeds. They also see two totals for one purchase (the AI's after a YES, the staff quotation's). That is the customer harm this review was asked to look for.
- fix: Add a Known limits section that carries this forward from docs/77 §QF.10.4. Add a staff rule in FW.3.10: every quotation that carries a Starlink kit carries the Regulatory Fee line. The YES alert already says 'with the Regulatory Fee'; put the rule on the forms screen too. Add a recurring count (N-QF7's shape: kit quotations without the fee line) as a reading after the switch-on. Make the rule depend on N-FW2 in both directions: invoiced means binding; not invoiced means the sentence and FW-D4 go back to the owner.
- evidence: R/webhook.php:3168-3173. docs/77:1781-1785 (QF.10.4) and §QF.11 (N-QF5, N-QF7). docs/80:258-261 (only the standard records). research-18dec.md I1 and I38 'risk'.

### O4 (major) — Header ('beside Part XT'), FW.3.9 (A10/R16, after-only printing), FW-O2
- claim: Part FW is 'Proposed for 5.18.109, beside Part XT'. A10/R16: 'the prompt differs from 5.18.108's by exactly the FW lines'. 'A PASSED --after-only prints §FW.3.10's steps instead.'
- truth: The record puts Parts H, S, N, L, E and V/U into 5.18.109 as well (docs/07-change-control.md:17432, :17542, :17601; docs/78:760, XT-O1 'beside H, S, N, L, E and V/U'; docs/79:14 and §QP.7, '5.18.109's Parts L, N and XT'). (1) Part U puts the customer's standing into the prompt (wip/design-5.18.107/77-…-draft.md §Z.2), and A10 hashes promptPreview over twelve conversations, an identified customer among them (scripts/deploy-5.18.108.sh:2364-2395). So 'exactly the FW lines' cannot pass. (2) Part H moves the guard's fee sums into a new permittedPrices() (docs/77:1089-1091, §QF.12 table), while FW removes the Mf sums in permittedAmounts() (FW.3.4, research I22). The two edits are not ordered. (3) Part S's same-day reminders are enquiry follow-ups gated by the same scan, so FW-O2 also brings back same-day reminders, not just 24/72 h follow-ups. (4) The after-only would print FW's steps but not XT's §XT.4.14 or the other parts' settings (wip draft §K).
- why: The deploy's prompt check as specified NO-GOs a correct release. The guard can be built inconsistently. The owner would decide FW-O2 without knowing that it also releases same-day reminders.
- fix: Name every part in 5.18.109 in the header. Specify A10/R16 as the 5.18.108 prompt with all parts' declared changes applied, never 'exactly the FW lines'. Order FW's guard change after Part H's permittedPrices split and state where the F sums live. Restate FW-O2's effect with Part S on. Have the after-only print each part's owner steps.
- evidence: docs/80:6, :237-239, :246. docs/07:17432, :17542, :17601. docs/78:760. docs/79:14, :331-342. docs/77:1089-1091. scripts/deploy-5.18.108.sh:2364-2395.

### O5 (major) — FW.3.3 (the 'withheld' kind), FW.3.9 FW-CA1, FW.3.8
- claim: The support-charges item 'becomes kind withheld'. ShopCatalogue::withheldNameKeys() is added. FeeProducts::split 'drops hardware rows whose name key is withheld'. The feed's 'withheld names leave its hardware list'. FW-CA1 checks that 'the feed's hardware carries no withheld name'.
- truth: At 3767406, ShopCatalogue::load() turns every kind other than 'kit' and 'fee' into 'accessory' (R/lib/ShopCatalogue.php:42, :53-57), and the design does not change load(). Measured on a copy whose catalogue sets support-charges to kind 'withheld' with the loader unchanged: accessoryNameKeys() contains 'support charges', and resolve() returns 'Support Charges kind=accessory price=50000', which is a shop item. PublicPriceFeed::build puts it under accessories, so its hardware list reads 'Regulatory Fee, Starlink Standard Kit' and FW-CA1 passes. DishNetTools::getProducts moves accessory-keyed rows out of hardware (R/lib/DishNetTools.php:447-454), so split()'s hardware-only drop finds nothing. The model then sees the row under 'ACCESSORIES (optional extras, one-time … quote these exactly)' (R/lib/DishNetAiBrain.php:1863).
- why: A build that follows the design as written publishes Support Charges at 50,000 in the shop, the website feed's accessories and the assistant's ACCESSORIES list. That is the opposite of FW-D2. The planned checks (split over hardware rows, the feed's hardware) would pass anyway.
- fix: State that load() keeps 'withheld' as its own kind, or keeps it a 'fee' with `withheld: true`. accessoryNameKeys(), feeItems(), feeNameKeys() and resolve() must all skip it. The withhold must act on every list (hardware and accessories, in split() and in the feed) and on the shop. Tests and FW-CA1 must go through getProducts() → split() and through the whole feed (all lists), not through hand-made hardware rows.
- evidence: R/lib/ShopCatalogue.php:42, :91-99, :170-186. R/lib/PublicPriceFeed.php:61-90. R/lib/DishNetTools.php:447-454. Probes: scratchpad fw-review/lens2/scripts/p1.php and p4.php (output 'accessories: Support Charges').

### O6 (minor) — FW-O3, FW.3.2 (the sentence), FW.1 table row 2
- claim: FW-O3 offers two choices, 'now, or in the switch-on session', and recommends the session. The FW sentence drops 'charged on top of the kit price'.
- truth: There is a third option, and it meets FW-D3 from the deploy while staying true under the live layout: 'Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit price.' It is short, names no tax office and has no digit. Under the recommended option, URA stays in all three settings (the block's tail, the kit note and the PRICES fact) until a session that waits on N-FW1 to N-FW3 and on the owner's acts. That could be indefinite (N-FW2's stop rule), and FW-O3 does not say so. After the switch-on, the kit note still serves bare kit prices outside the block. docs/77 §QF.8.2 required that note to say the fee 'comes on top of it' (docs/77:1232-1236), and 'Each kit also has' only implies that.
- why: FW-D3 ('remove ucc and ura') stays unmet in the assistant for an open-ended time without the cost being stated. The bare-kit-price note is weaker than the rule it replaces.
- fix: Put the 'on top' variant to the owner in FW-O3 (or FW-O7, see O1) as the recommended text for all three keys, written at the deploy. It also removes O2's restore problem. If the owner keeps the shorter sentence, state in FW-O3 that URA stays named until the switch-on.
- evidence: docs/80:110-112, :290. docs/77:1232-1236 and §QF.8.2's notes. KitTaxNote::FEE_NOTE at R/lib/KitTaxNote.php:38-39 ('charged on top of the kit price').

### O7 (minor) — FW.3.10 steps 1, 5, 6; FW.3.6
- claim: All of the owner's acts happen 'Only after a PASSED --after-only, in one session': keep Support Charges off the forms, add the fee to the standard records, paste clause 2 (step 1), and edit the Knowledge Base rows (step 5). Step 1 is titled 'In uCRM'.
- truth: None of these needs the release or a switch. 'Keep off the forms' already exists at 3767406, on the plugin's own uCRM catalogue screen, not in uCRM (R/tabs/sales/ucrm_catalogue.php:150; R/includes/post/post_sync.php:1195). The standard records are also kept on that screen. With the fee line on the records, today's TEXT is true by QF-O1. Clause 2 is the owner's own uCRM template. TBC_REGULATORY and RULE_NEVER_CALCULATE_TAX ('a UCC charge', knowledge_seed.json:209) carry the same 'UCC' that FW removes from the prompt from the copy, for the reason given at docs/80:52. Holding these acts back keeps URA and UCC in every uCRM PDF and Support Charges on the forms until the switch-on. Step 6 also never checks that the acts landed: no read of the live PDF (tools/pdf_template_doctor.php reads it through the API), no check of the three settings' sha after step 4, and no check of the KB flags (N-FW3).
- why: Customer-facing defects that need no release stay live for as long as the switch-on is delayed. A skipped act goes unnoticed.
- fix: Move the forms act, the standard-record fee line, the template paste and the two UCC-only Knowledge Base rows to 'now, or right after the copy', each independent of the switches. Retitle step 1. Add to step 6: the settings read 5316490a9f9c, pdf_template_doctor on the staff-only test quotation shows the new clause 2, and N-FW3 shows no UCC, URA or Support Charges.
- evidence: docs/80:256-267, :52. R/tabs/sales/ucrm_catalogue.php:150. R/tools/knowledge_seed.json:86-88, :206-209. R/tools/pdf_template_doctor.php:5-18.

### O8 (minor) — FW.1, FW.3.5, FW-O2
- claim: 'N-QF11 measured 314 of 321 … closed for the word "ucc", most of it the plugin's own sentence'. The strip 'brings enquiry follow-ups back to work'. The legacy list covers the pre-11 Dec settings.
- truth: scanForEscalation returns the first word in list order (R/lib/EmailReplyPolicy.php:111-117, :125-132). 'ucc' comes before 'complaint', 'cancel my', 'terminate', 'disconnect me' and others, so 314 counts threads whose first match was 'ucc', not threads that would come back. Measured: the old TEXT plus a customer's 'cancel my order' reports 'ucc', and without the TEXT reports 'cancel my'. 'Most of it the plugin's own sentence' is inferred, not measured, as is the link to 'sends stopped from 7 Dec'. The pre-11 Dec values (92 and 79 bytes) are matched to DEFAULT_TAX_LINE and the old TEXT by length only (docs/07:17424-17426; research M2), and are kept on the server for comparison. On safety, the strip cannot hide a customer's escalation: inbound rows are never stripped, only exact fixed sentences are removed, and every other word still matches (verified).
- why: The owner decides FW-O2, a customer-visible change, without its size. The promise may hold only in part if a pre-11 Dec value differs from the constant it was matched to.
- fix: Add a reading, N-FW5 (counts only): over 30 days of follow-ups closed as escalated, re-scan each thread with the proposed strip and count those that would no longer escalate. Compare the kept pre-11 Dec values in /root/dnb-sales/tax-wording-kept.json with the legacy list by sha256. State the result in FW-O2.
- evidence: R/lib/EmailReplyPolicy.php:111-132. R/cron/followup_run.php:129-131. docs/07:17424-17426. Probe: scratchpad fw-review/lens2/scripts/p3.php.

### O9 (minor) — FW.5 (N-FW1, N-FW2)
- claim: N-FW1: 'FW-D1 and FW-D2 hold only if no billing service carries it.' N-FW2: 'If most do not, the wording goes back to the owner before anything is built.'
- truth: N-FW1 has no stop rule. If it counts services billed Support Charges, the plan-only Monthly (329,000 / 249,000) understates their bill and FW-D2's premise ('billed charges') fails, yet the design goes on. N-FW2's 'most' is loose: 'Each kit also has a one-time Regulatory Fee' is untrue for every kit sale without it. N-FW2 also gates FW-D4, because the full layout prints the fee in every AI quotation, but only 'the wording' is sent back.
- why: A contradicting reading would not stop a build that then tells customers something false: an understated monthly bill, or a fee they are not charged.
- fix: N-FW1: any non-zero count goes back to the owner before the build. N-FW2: report the count of kit invoices without the fee. Any non-zero count goes to the owner as a question covering both the sentence and the switch-on (FW-D4), with a threshold the owner sets.
- evidence: docs/80:300-307. docs/77 §QF.11 N-QF7 (10 of 339) and N-QF10.

### O10 (minor) — FW-O4, FW.3.3, FW.3.9 (rollback)
- claim: FW-O4: 'Leave it (withheld by code, kept off the forms) or delete it?' The rollback bullet covers only the wording.
- truth: (1) A rollback to 5.18.108 brings Support Charges back into HARDWARE as 'price 50000 one-time', because 5.18.108 has no withhold (R/lib/DishNetTools.php:413-418; R/lib/FeeProducts.php:78). The guard then permits totals that include it (research M10). Neither FW-O4 nor the rollback says so. (2) FW-O4 leaves out 'archive'. With the code withhold, archiving costs the assistant nothing, and it keeps the product off the staff forms by itself, since they skip archived rows (R/lib/UcrmQuoteLines.php:297-300). It probably also keeps it off uCRM's own quotation screen, which 'Keep off the forms' does not reach (UNVERIFIED). (3) A Support Charges line that staff add by hand in uCRM is still printed and counted as one-time in the summary (R/webhook.php, the hwTotal branch of the item loop). No staff rule covers it.
- why: FW-D2 quietly fails after any rollback. Staff can still quote the product in uCRM's own screen.
- fix: State in FW-O4 and in the rollback's printout that a rollback reinstates Support Charges in the assistant unless the product is deleted. Offer 'archive' as an option, and recommend it if N-QF13-style flags show uCRM returns `archived`. Add a staff rule: never put Support Charges on a quotation.
- evidence: R/lib/DishNetTools.php:413-418. R/lib/FeeProducts.php:78. R/lib/UcrmQuoteLines.php:297-300. R/webhook.php:3047-3069. docs/80:146-147, :247-249, :292.

### O11 (minor) — FW.3.6 (Knowledge Base texts)
- claim: TOTAL_TO_GET_CONNECTED's WhatsApp answer 'gains "• Regulatory Fee — [from catalogue]" before the total, and its last line reads "Then [plan] per month."' Its answer says 'All prices are inclusive of all taxes'. RULE_NEVER_CALCULATE_TAX changes only 'a UCC charge' → 'a regulatory fee'.
- truth: The seeded WhatsApp answer ends 'Then [plan] at [price] per month.\nYour quotation confirms any regulatory charge and the tax treatment.' (R/tools/knowledge_seed.json:203). Replacing its last line gives two 'Then' lines. Replacing the 'Then' line drops [price]. Either reading is broken. The kept RULE row still says 'Never assume a listed price includes tax … Where the treatment is unclear, say the quotation confirms it and hand over' (:209), and the PRICES fact covers kit prices only (the FW sentence). The new TOTAL row asserts that all prices are inclusive. The model is told three different things about plan prices. The research raised the plan-price scope as an open question (research I18, M17), and the design drops it without saying so.
- why: The owner pastes these texts by hand on the Knowledge Base screen, so an ambiguous text becomes a broken live answer. Contradictory rules make the model hedge or hand over on plan prices while every quotation says 'All prices are inclusive of all taxes.'
- fix: Give each row's full replacement text verbatim. Keep 'Then [plan] at [price] per month.' and replace only the last line, for example with 'All prices are inclusive of all taxes.'. Reword RULE_NEVER_CALCULATE_TAX so that a stated inclusive price is a fact, not an assumption. Record the plan-price scope of ai_fact_prices as an open question.
- evidence: R/tools/knowledge_seed.json:199-209. R/lib/DishNetAiBrain.php:1050-1054, :1105-1115. docs/80:194-206.

### O12 (minor) — FW.3.2 (the sentence), FW.3.6 (TBC_REGULATORY)
- claim: The new texts name the fee as 'a one-time Regulatory Fee' and narrow TBC_REGULATORY to 'not the Regulatory Fee, the kit's one-time fee, which is in the price list'.
- truth: Today, the interim, FEE_NOTE (R/lib/KitTaxNote.php:38-39) and docs/77's TBC title all say what the fee is: 'the kit's registration fee'. FW drops that from every text, and it also takes the Regulatory Fee out of the hand-over row. Asked 'what is this Regulatory Fee?', the model has no fact and no hand-over, so it answers from general knowledge. The likely answer is UCC. That names the tax office FW-D3 removes, and in the model's own words it closes the follow-up ('ucc' paraphrases are never stripped, FW.3.5).
- why: This brings back the word the owner asked to remove, through the one question customers are most likely to ask about a named fee.
- fix: Either keep 'Regulatory Fee' questions on the TBC (hand-over) row, or add one plain Knowledge Base fact with no tax office and no figure, for example 'The Regulatory Fee is a one-time registration fee for each Starlink kit; its amount is in our price list.', and put it to the owner with FW-O7 (O1).
- evidence: R/lib/KitTaxNote.php:38-39. R/tools/knowledge_seed.json:86-88. docs/77 §QF.8.2 TBC row. docs/80:108-109, :196-198.

### O13 (minor) — FW-O2 with Part XT (docs/78 §XT.4.14)
- claim: The both-modes strip is in force from the copy (FW-O2).
- truth: XT's holds start only after the owner's XT steps: switch on, then press 'Check this client now' for every client already tagged, because no notice from before the switch is replayed (docs/78 §XT.4.14 steps 1-2). Until then, a tagged client whose number is not on Part X's list, and whose enquiry follow-ups were being closed by the plugin's 'ucc', can be sent a follow-up that FW-O2 revived.
- why: The owner's 'No Auto Reply' intent can be broken in the window between the copy and XT's steps.
- fix: In the release's order of steps, have XT's steps 1-2 run in the same session, right after the copy and before the next follow-up run. Alternatively, restate XT-O12 (put tagged clients on Part X's list first) as a precondition of the deploy.
- evidence: docs/78:721-737 (XT.4.14), :760-772 (XT-O12). docs/80:176-188.

### verified
- Sentence lengths and hashes, computed: the new TEXT is 38 bytes (sha256 2811e092abdf), the FW sentence 83 bytes (5316490a9f9c), the interim 142 bytes (bd5a8cbf75be). None has a digit, and none matches the released scan.
- QuoteTaxLine::TEXT (R/lib/QuoteTaxLine.php:27) has four printers. The quote.add summary prints it on every Uganda Total, whatever lines the quote holds (webhook.php:3168-3173). The others are the proforma (QuotationService.php:543), the plugin PDF term 1 (PluginQuotePdf.php:493-495) and renderFull (ConnectionQuote.php:308). uCRM clause 2 has its own copy (template.html.twig:273).
- The 5.18.107 layout leaves the Regulatory Fee out of both totals, and its tail prints connection_quote_tax_line or DEFAULT_TAX_LINE (ConnectionQuote.php:221-223, :244-255). The full layout's Monthly is the plan plus month fees, so with only a once fee it is the plan as billed (ConnectionQuote.php:211-216, kitFees).
- KitTaxNote's duplicate guard is stripos of the note (:94) or 'UCC'+'tax' (:96). With three identical keys the note is held back under the live block (measured).
- Support Charges reaches the model with the switches off: getProducts has no product filter (DishNetTools.php:413-418), and split() returns before fees (FeeProducts.php:78). The public feed publishes it under hardware (PublicPriceFeed.php:70-90).
- threadText strips only with $ownOnly (FollowUpPolicy.php:47), and only from role-assistant rows that carry own_len. Gate 6 scans the last 60 messages (followup_run.php:129-131). Staff Inbox sends and plugin sends are both stored as role 'agent' (api_whatsapp.php:328; NotificationService.php:2477-2480).
- FW-O2 safety: inbound rows are untouched, only exact fixed sentences are removed, and other escalation words still match, so a customer's escalation cannot be hidden. The follow-up scan already skips phones with a quote chase or a quotation in play (followup_scan.php:63-69, :86-94), so revived follow-ups do not double-chase quoted customers.
- 'Keep off the forms' exists at 3767406 on the plugin's uCRM catalogue screen, admin only (tabs/sales/ucrm_catalogue.php:150; post_sync.php:1195). The staff forms skip archived products (UcrmQuoteLines.php:297-300).
- A10's prompt comparison hashes promptPreview with products [] (deploy-5.18.108.sh:2364-2395). So the HARDWARE withholding does not change A10's hashes, but the 'regulatory or UCC' line does (sales cases).
- Part XT and Part FW touch AiReplyWorker.php in separate places (XT: :247, :2060-2072; FW: :1270-1299, :2766). XT's follow-up holds sit in followup_scan SQL and followup_send, FW's strip in threadText, so the code paths do not conflict.
- Stage reading, before the deploy: the summary and the PDF say 'URA taxes and UCC charges are already in them'. The block's totals leave out the fee and its tail is the interim sentence (URA, 'charged on top'). HARDWARE lists the Regulatory Fee 437,036 and Support Charges 50,000, both as one-time. PRICES and the kit note are the interim.
- After the copy, switches off: the summary carries the new TEXT, while the PDF is unchanged until the owner pastes clause 2. Block, PRICES and kit note are unchanged (interim, URA). Support Charges is withheld if O5 is fixed. The prompt line has no UCC, but the live KB rows still do.
- Switch-on: between quote_fees_enabled and connection_quote_full_enabled, every block is refused with the colleague line and a hand-over, by design. After full on: the Regulatory Fee line, One-time including it, Monthly as the plan, and the new TEXT. The interim kit note is held back by the word-free rule. After fw-wording.sh, PRICES and the kit note are the FW sentence.
- After a rollback to 5.18.108: the old TEXT with UCC returns on summaries and 'ucc' closings resume. The PDF keeps the owner's pasted clause. The 5.18.107 block carries the FW sentence under totals without the fee (O2), and Support Charges returns to HARDWARE as one-time (O10).

### unchecked
- The live values: the three settings, the KB rows (seeded or edited), uCRM's clause 2 and whether 'Nothing is added on top.' was already removed. Also the kept pre-11 Dec values in /root/dnb-sales/tax-wording-kept.json.
- What the owner meant by 'try to not metioned clearly' (blur the fee, or not name UCC and URA), and whether '5.18.109 ok continue' was meant as acceptance of the proposed sentences.
- Whether the Regulatory Fee is invoiced on kit sales (N-FW2), and whether any service is billed Support Charges (N-FW1).
- Whether uCRM 4.5.33 hides archived products from its own quotation screen, and whether its products API returns an `archived` flag.
- Whether the 'Keep off the forms' button is offered for Support Charges (it shows only for products that pass the forms' rules). The forms were not run.
- Whether Parts H, S, N, L, E and V/U are still planned for 5.18.109 beyond what docs/07, docs/78 and docs/79 record.
- Whether quote.add summaries are stored in the conversation that enquiry follow-ups scan (inferred from NotificationService.php:2457-2490, not traced end to end).
- What the model actually writes, for example when asked what the Regulatory Fee is. No model call was made.
- Production runs PHP 8.1; the probes ran on the local PHP 8.3 against copies of 3767406.
