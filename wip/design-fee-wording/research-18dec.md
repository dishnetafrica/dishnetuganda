# Part FW research (18 Dec), two read-only researchers, verbatim

# inventory

## summary

Read-only inventory at 3767406 (5.18.108, deployed), plus scripts/ and docs/ in the working tree. Nothing in the repository was changed.

D-A is one constant, QuoteTaxLine::TEXT (lib/QuoteTaxLine.php:27). Four printers use it, and all of them reach customers:
- the quote.add WhatsApp summary (webhook.php:3173);
- buildProformaMessage (QuotationService.php:543);
- the plugin's quote PDF (PluginQuotePdf.php:494);
- the full layout (ConnectionQuote.php:308), which is switched off.

Changing TEXT is a release change. About 12 test files pin the literal or rely on its "UCC". The uCRM template's clause 2 is the owner's to paste.

D-B is settings only. All three keys hold the interim sentence today (sha256 prefix bd5a8cbf75be, recomputed). The D-B sentence measures 83 bytes, sha256 prefix 5316490a9f9c, no digit, and passes the released escalation scan. D-A also passes (38 bytes).

Three conditions for D-B:
- **The three keys must be byte-identical.** Under the live 5.18.107 block, KitTaxNote's "already present" check is the only thing that prevents a second tax sentence. Its own-words check needs "UCC", which no wording will contain any more. Measured: with the same text in all three keys no note is added; with D-A as the tax line and D-B as the note, the note is appended.
- **The code defaults still name URA and/or UCC:** ConnectionQuote::DEFAULT_TAX_LINE, KitTaxNote::DEFAULT_NOTE and FEE_NOTE. Clearing a key brings them back.
- **tax-wording-restore.sh has no release check.** It would restore the pre-11 Dec texts, which say UCC.

D-C main finding: with Part QF's switches off, the Support Charges product reaches the model as a HARDWARE "one-time" item at UGX 50,000 (DishNetTools.php:413-418; DishNetAiBrain.php:1803-1810). No product is skipped as archived or inactive, so archiving it in uCRM does not remove it. Removing it needs a 5.18.109 code change or deleting the product. Every other Support Charges path sits behind the two switches: the catalogue fees, the FEES list, the full layout, the guard's Mf sums, the YES alert text, the staff-summary monthly split, and the ai_check QF-CK1/CK3 checks. The public price feed also publishes both fee products.

D-D main finding: the live 5.18.107 block prints no Regulatory Fee line. Its "TOTAL TO GET CONNECTED" leaves out UGX 437,036. The D-B sentence drops the interim's "charged on top" and gives no amount, so the fee is not yet "one plainly named one-time item" in the assistant's quotation.

Follow-up scan (FollowUpPolicy): the strip list only runs under connection_quote_full_enabled, which stays off. D-A stops new "ucc" closures from staff summaries, which are stored in the thread (NotificationService.php:2457-2490). Older rows keep closing follow-ups until they leave the last 60 messages.

deploy-5.18.108.sh:
- After D-B, its rollback (rb_pre108/rb108) would print QD25's restore, which refuses.
- A10 and R16 need re-deriving only if 5.18.109 changes the prompt or its data.
- QS-CA1, V13 and R22 are unaffected. V13 already pins "UCC" ×0 in the Terms and the Privacy policy.

## items (53)

### I1. dishnet-hybrid-sudan/lib/QuoteTaxLine.php:27 (docblock :3-26) @3767406
- decision: D-A
- what: [CUSTOMER-FACING] QuoteTaxLine::TEXT = 'All prices include all taxes — URA taxes and UCC charges are already in them.' The one constant behind four printers (the next four items).
- change: 5.18.109:
- Set the constant to 'All prices are inclusive of all taxes.'
- Rewrite the docblock, which quotes the 27 Sep 'UCC and URA charges' wording.
- Keep the old string as a legacy constant for the follow-up strip list.
It is a code constant, so only a release changes it.
- risk: - Every Uganda quotation changes at once.
- About 12 test files pin the literal or its 'UCC' (see the test items).
- A staff quotation without a Regulatory Fee line still says all prices are inclusive, under a Total the later invoice may exceed (docs/77 §QF.10.4).
- evidence: - git show 3767406:…/lib/QuoteTaxLine.php:27.
- docs/77 §QF.15.9.
- docs/07 5.18.108 entry, the owner's decisions.
- Measured with the released EmailReplyPolicy: D-A is 38 bytes, sha256 prefix 2811e092abdf, no digit, scan clean.

### I2. dishnet-hybrid-sudan/webhook.php:3170-3176 (Uganda gate :3024); thread storage lib/NotificationService.php:2457-2490 @3767406
- decision: D-A
- what: [CUSTOMER-FACING] The quote.add 'Quotation & Order Summary' prints '✅ ' . QuoteTaxLine::TEXT under the Total on Uganda only, then the payment lines and 'Reply *YES* to proceed.' The sent text is stored as an outbound agent row in the conversation, so follow-up gate 6 reads its 'UCC'.
- change: None in webhook.php: it reads the constant. With D-A, new summaries stop adding 'ucc' to threads (N-QF11 measured 314 of 321 escalated closures in 30 days for 'ucc').
- risk: - Summaries already stored keep closing enquiry follow-ups until they leave the last 60 messages.
- QS-CA1 pins only the sign-off and gate lines of webhook.php, so it is unaffected.
- evidence: - webhook.php:3173.
- NotificationService.php:2457-2490 (storeMessage, direction out, role agent).
- FollowUpPolicy.php:47, :377-386.
- docs/77 §QF.11 N-QF11.

### I3. dishnet-hybrid-sudan/lib/QuotationService.php:541-543 (callers :112, :225, :305, :430; api/index.php:1768; cron_quote_wa.php:185, :330) @3767406
- decision: D-A
- what: [CUSTOMER-FACING] buildProformaMessage (app, KYC and cron-sent quotes) prints '✅ ' . QuoteTaxLine::TEXT under '💰 *TOTAL:' on Uganda, gated by QuoteTaxLine::applies.
- change: None: it reads the constant.
- risk: test_quote_tax_line §3 pins it through its APPROVED literal. Its comparison with 4c01d1c (the class with one added line) still holds once APPROVED is updated.
- evidence: - QuotationService.php:543.
- tests/test_quote_tax_line.php:89-113.

### I4. dishnet-hybrid-sudan/lib/PluginQuotePdf.php:485-495 (gate :153-163) @3767406
- decision: D-A
- what: [CUSTOMER-FACING] The plugin's fallback quotation PDF, Uganda term 1: 'All prices in UGX. ' + ('VAT is itemised in the totals.' | QuoteTaxLine::TEXT) + " Prices may change with 30 days' notice."
- change: None required. With D-A it reads 'All prices in UGX. All prices are inclusive of all taxes.' — a repetition. Rewording it, for example to 'All prices in UGX, inclusive of all taxes.', would be a separate code change.
- risk: Low. G1 and MG2 reference the constant and the code line, not the literal.
- evidence: - PluginQuotePdf.php:494.
- tests/quote_from_ucrm/G_documents_screens.php:130-133.
- tests/quote_from_ucrm/mutants_G.php:25-27.

### I5. dishnet-hybrid-sudan/lib/ConnectionQuote.php:305-311 (renderFull tail :308) @3767406
- decision: D-A, D-C
- what: [CUSTOMER-FACING only while connection_quote_full_enabled is on; it is OFF and stays off] The full layout prints '✅ ' . QuoteTaxLine::TEXT after both options, then PAY_LEAD, the payment lines and YES_CLOSING.
- change: - Nothing for D-A itself.
- With D-A the line no longer contains 'UCC', so KitTaxNote's own-words check would append the kit note under the full block, giving two tax sentences. The full-layout redesign must treat QuoteTaxLine::TEXT as a tax note already present.
- risk: Latent while the switch is off. Measured with the released KitTaxNote: tax line D-A plus note D-B gives appended=YES.
- evidence: - ConnectionQuote.php:308.
- KitTaxNote.php:94-98.
- Probe in scratchpad qw-agents/inventory/probe.php.

### I6. dishnet-hybrid-sudan/ucrm_pdf_templates/quotation_uganda/template.html.twig:5-6, :273 @3767406 (the owner loads it in uCRM)
- decision: D-A
- what: [CUSTOMER-FACING] Clause 2, used when the quote carries no tax lines: 'All prices include all taxes &mdash; URA taxes and UCC charges are already in them. Nothing is added on top.' The header comment cites the same wording.
- change: - Repository template: 'All prices are inclusive of all taxes.', also dropping 'Nothing is added on top.' (QF-O7).
- The owner pastes the new clause 2 into uCRM's template. No release reaches uCRM.
- risk: - Until the owner pastes it, every uCRM quotation PDF still names URA and UCC.
- Whether the owner already removed 'Nothing is added on top.' is UNVERIFIED.
- Tests that pin it: test_quote_tax_line §4 (:120-137) and weakened copy :186; test_kit_tax_note.php:180-183.
- Harnesses that pin it: scripts/harness/quotation-template/rehearse.sh:54 and render.php:13.
- evidence: - template.html.twig:273.
- docs/77 §QF.15.9 ('the uCRM PDF template's clause 2 is the owner's').
- QF-O7.

### I7. dishnet-hybrid-sudan/lib/PublicPriceFeed.php:98; lib/ShopPage.php:35; shop.php:91; templates/delivery_starlink.html:66; templates/delivery_fiber.html:64 @3767406
- decision: D-A
- what: [CUSTOMER-FACING] Other tax notes, none naming a tax office:
- 'All prices VAT inclusive' (the feed, shown on the website and the shop page);
- 'All prices include VAT' (ShopPage default);
- 'All prices as invoiced, taxes included where applicable.' (delivery notes).
- change: None required by D-A or D-B. Aligning them to 'All prices are inclusive of all taxes.' is the owner's choice.
- risk: Inconsistent wording only.
- evidence: Grep at 3767406 for inclusive/VAT wordings.

### I8. dishnet-hybrid-sudan/lib/ConnectionQuote.php:44 (read at :253) @3767406
- decision: D-B
- what: [CUSTOMER-FACING when connection_quote_tax_line is unset or cleared] DEFAULT_TAX_LINE = 'Kit prices include all taxes — URA taxes and the UCC registration fee are already in them.' It names URA and UCC, and says the fee is inside the kit price, which QF-O1 showed is false. The live 5.18.107 block prints the key instead; it holds the interim sentence since 11 Dec.
- change: 5.18.109:
- Make the default the D-B sentence, so `set_config --clear` cannot bring URA or UCC back.
- Keep the old string as a legacy constant for the follow-up strip list.
- risk: Q09 pins it (Q_connection.php:224-227: names UCC and tax, and KitTaxNote leaves the block alone through its own-words check). qc_block also pins the literal (:96).
- evidence: - ConnectionQuote.php:44, :253.
- docs/77 §QF.8.2 table.
- docs/07:17423-17428 (connection_quote_tax_line was absent before 11 Dec).

### I9. dishnet-hybrid-sudan/lib/KitTaxNote.php:30-31, :38-39, :42-52 @3767406; appended by workers/AiReplyWorker.php:1027-1038; listed by lib/DishNetAiBrain.php:899-904
- decision: D-B
- what: [CUSTOMER-FACING when ai_fact_kit_taxes is unset] The built-in kit notes:
- DEFAULT_NOTE: 'The kit price includes all taxes — URA taxes and the UCC registration fee are already in it.'
- FEE_NOTE, used under quote_fees_enabled: 'The kit price includes URA taxes. Every kit also carries the one-time Regulatory Fee… its amount is in our price list.'
Appended under any model reply quoting a Starlink kit price.
- change: 5.18.109:
- An unset key reads the D-B sentence on both branches, so no URA or UCC wording remains as a default.
- Keep DEFAULT_NOTE's old text, and its 5.18.48 form with 'Nothing is added on top.', as legacy strip constants.
- risk: Tests that pin these texts:
- test_kit_tax_note.php APPROVED (:45), :69-70, :109;
- QG_prompt QF30b (:62-72: FEE_NOTE, 'charged on top of the kit price', no UCC);
- mutants_QF MQF49 (:135-136);
- QT_followup QF59 :48-50 (DEFAULT_NOTE stripped).
- evidence: KitTaxNote.php:30-52 at 3767406.

### I10. dishnet-hybrid-sudan/lib/KitTaxNote.php:82-100 (apply) @3767406
- decision: D-B, D-A
- what: How a second tax sentence is prevented:
- 'the note is already present': a case-insensitive match of the configured note anywhere in the reply;
- the own-words check: /\bUCC\b/ plus /\btax/.
After D-A and D-B no wording contains UCC, so the own-words check never fires. Under the live 5.18.107 block, the note is suppressed only if connection_quote_tax_line equals ai_fact_kit_taxes byte for byte.
- change: - Apply D-B to all three keys with one identical text.
- In 5.18.109, extend the own-words check, for example to 'inclusive of all taxes' or QuoteTaxLine::TEXT, so a model paraphrase or the full block is recognised.
- risk: - One differing character between the keys puts two tax sentences in every block reply.
- test_quote_tax_line.php:148-151 ('the reply already says it in its own words' with APPROVED) breaks once APPROVED is D-A.
- Q09 :226-227 relies on the UCC branch.
- evidence: Measured with the 3767406 KitTaxNote:
- all three keys D-B: not appended ('the note is already present');
- tax line D-A, note D-B: appended;
- tax line the old TEXT: not appended ('own words').

### I11. Live settings ai_fact_kit_taxes, ai_fact_prices, connection_quote_tax_line. Readers: lib/ConnectionQuote.php:253; lib/KitTaxNote.php:45; lib/DishNetAiBrain.php:886, :1050-1054; web_chat.php:398, :443 @3767406
- decision: D-B
- what: [CUSTOMER-FACING] Since 11 Dec 05:25 UTC all three hold the interim sentence: 'Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price.' (142 bytes, sha256 prefix bd5a8cbf75be, recomputed). It appears as:
- the 5.18.107 block's tail, on WhatsApp and the website chat;
- the kit note;
- the PRICES fact the model may repeat.
- change: Settings only, no release.
- Set all three to one byte-identical text: 'Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee.' (83 bytes, sha256 prefix 5316490a9f9c, no digit, scan clean — measured).
- Use tools/set_config.php (one command per key), or a new wording script with a kept copy and a restore.
- Keep a copy of the interim values first.
- risk: - The kit-note duplication risk described in the item above.
- The fee is missing from the live block (see the 5.18.107 layout item below).
- ai_fact_prices then covers kit prices only, so the model gives the TAX rule's hedge on plan prices.
- The deploy script's LK-AO reports the change as a note only.
- deploy-5.18.108's rollback reads the texts as 'not interim' (see the deploy-script item).
- evidence: - docs/07-change-control.md:17423-17428.
- scripts/tax-wording.php:36-37.
- docs/77 §QF.11 QF-O12 and §QF.15.9.

### I12. dishnet-hybrid-sudan/lib/ConnectionQuote.php:221-255 (render(), the 5.18.107 layout; live with connection_quote_enabled on) @3767406
- decision: D-D, D-C
- what: [CUSTOMER-FACING] The live assistant quotation prints:
- the kit, the installation and the mount;
- '*TOTAL TO GET CONNECTED WITH INSTALLATION*' = kit + installation + mount;
- 'First month: <service-plan price>, then the same price per month'.
It has no Regulatory Fee line, and neither total includes the fee. Only the tax line mentions it.
- change: - D-D, one plainly named one-time item: 5.18.109 prints '- Regulatory Fee — UGX <uCRM price>' from the one matching product and adds it to both totals. This is a fee-once variant of the 5.18.107 layout, with no Support Charges; it refuses when the product is missing, ambiguous or unfit, as FeeProducts does.
- D-C: Monthly is already the plan price as uCRM bills it (329,000 / 249,000).
- risk: - Today and under D-B, the total understates by UGX 437,036 per option.
- D-B drops the interim's 'charged on top' and gives no amount.
- Changing render() moves lines that Part Q's weakened copies (tests/quote_followup/mutants_Q.php, CQM*) and qc_block (Q_connection.php:81-97) anchor on.
- evidence: - ConnectionQuote.php:221-223, :246-248.
- docs/77 §QF.10.4, first bullet.
- §QF.11 N-QF1 (Regulatory Fee 437,036, unit 'Time').

### I13. dishnet-hybrid-sudan/lib/DishNetTools.php:411-455 (products :413-418; plan mirrors :430-440; accessories :447-454) and lib/DishNetAiBrain.php:1802-1810 @3767406
- decision: D-C, D-D
- what: [CUSTOMER-FACING via the model] With quote_fees_enabled off, every uCRM product that is neither a plan mirror nor a catalogue accessory goes to HARDWARE, printed as '- <name> — price <p> one-time'. This includes Support Charges (UGX 50,000, unit 'Monthly') listed as one-time, and the Regulatory Fee. No product is skipped as archived or inactive.
- change: D-C needs Support Charges out of the assistant's data with the switches off. Two options for 5.18.109:
- withhold a catalogue item marked as withheld on Uganda unconditionally, in FeeProducts::split or after getProducts;
- give products the staff forms' rule (isActive === false or archived === true ignored, UcrmQuoteLines.php:297-300), so the owner can archive the product.
The Regulatory Fee stays under HARDWARE as one-time, which is right for D-D.
- risk: The highest-impact D-C item:
- Outside a quotation turn the model can quote Support Charges as a one-time 50,000 and add it to a TOTAL TO GET CONNECTED.
- The guard permits it: hardware subset sums use only the first 6 rows (AiReplyWorker.php:1197-1203). Removing a row also shifts which rows are summed.
- Archiving the product in uCRM alone changes nothing here.
- evidence: - DishNetTools.php:413-418.
- DishNetAiBrain.php:1803-1810.
- docs/77 §QF.11 N-QF1 and §QF.15.9.

### I14. dishnet-hybrid-sudan/lib/FeeProducts.php:57-99 @3767406; callers workers/AiReplyWorker.php:901-906, web_chat.php:379-387, scripts/lib/ai_check.php:147, tools/ai_eval.php
- decision: D-C
- what: split():
- on Uganda, an archived plan leaves the plan list always (:62-76);
- fee rows leave HARDWARE only under quote_fees_enabled (:78), and Support Charges becomes a 'month' entry of the FEES list.
- change: This is the natural home for withholding Support Charges on Uganda with the switches off, without turning on the FEES list.
- risk: - All four callers change together.
- QB tests QF13, QF13b and QF13c pin today's behaviour.
- evidence: FeeProducts.php:62-99.

### I15. dishnet-hybrid-sudan/assets/shop/catalogue.json:252-256, :275-279, :295-314 @3767406
- decision: D-C, D-D
- what: Both kits carry "fees": ["regulatory-fee", "support-charges"]. The fee items are regulatory-fee (period once) and support-charges (period month). They are read by the full layout, the FEES list, the staff-summary split and whQuoteFees, all behind the two switches, which are off.
- change: When the full layout is redesigned, remove 'support-charges' from both kits' fees and drop the item, keeping 'regulatory-fee'. Or leave the file unchanged while the switches stay off, and record why.
- risk: Tests that pin the file:
- Q08 (Q_connection.php:198-210: both kits name both fees, and the fee items' exact keys);
- QB QF10 (:249) and QF78 (:413);
- MQF46's anchor on the Mini kit's _note_fees text (mutants_QF.php:126-127);
- qb_standard and qb_mini.
- evidence: catalogue.json at 3767406, lines 245-315.

### I16. dishnet-hybrid-sudan/lib/FollowUpPolicy.php:36-77 (strip list :53), gate 6 :377-386; cron/followup_run.php:42, :129-131; tools/followup_doctor.php:35, :152-160; lib/EmailReplyPolicy.php:111-134 @3767406
- decision: D-A, D-B, D-C
- what: threadText strips operatorText(config), QuoteTaxLine::TEXT, KitTaxNote::DEFAULT_NOTE and ConnectionQuote::DEFAULT_TAX_LINE.
- It does so only from assistant rows carrying own_len, and only when $ownOnly = FeeProducts::fullOn(), which stays off under D-C.
- With the switch off every body is scanned whole, and the whole word 'ucc' closes the follow-up as escalated.
- change: - When 5.18.109 changes the constants, keep in the strip list: the old TEXT, its 5.18.49 form with ' Nothing is added on top.', the old DEFAULT_NOTE and its 5.18.48 form, the old DEFAULT_TAX_LINE, and the interim sentence.
- Decide whether stripping the plugin's own fixed texts should also run with the full switch off. Today it never runs.
- 'ucc' stays on the escalation list, so a customer's 'UCC' still escalates.
- risk: - Without decoupling from the switch, the strip lists do nothing in production.
- Rows already stored with 'UCC' keep closing enquiry follow-ups until they leave the last 60 messages.
- Tests: QT_followup QF59 (:26-54).
- evidence: - FollowUpPolicy.php:45-53.
- followup_run.php:42.
- docs/77 §QF.7.3, §QF.11 N-QF11.

### I17. dishnet-hybrid-sudan/lib/DishNetAiBrain.php:1099-1104 @3767406
- decision: D-B, D-D
- what: The sales prompt rule 'A LINE YOU DO NOT HAVE IS NAMED, NEVER DROPPED … a regulatory or UCC charge, a delivery fee'. It is present on every sales turn. It is not printed, but it invites the model to write 'UCC' to a customer, which also closes the follow-up through gate 6.
- change: Replace 'a regulatory or UCC charge' with 'the Regulatory Fee' or 'a regulatory fee'.
- risk: - A prompt change means the deploy script's A10/R16 PERSONA_SIGNATURE must be re-derived.
- tests/test_total_to_get_connected.php:52 pins the words 'regulatory or UCC'.
- evidence: DishNetAiBrain.php:1100; test_total_to_get_connected.php:52.

### I18. dishnet-hybrid-sudan/lib/DishNetAiBrain.php:1046-1054 (PRICES), :1105-1115 (TAX rule), :879-914 (operatorText) @3767406
- decision: D-B
- what: - PRICES is ai_fact_prices, offered as 'a stated fact you may repeat'.
- The TAX rule forbids assuming that prices are tax-inclusive or tax-exclusive unless a fact states it.
- operatorText lists ai_fact_prices and KitTaxNote::note, but not connection_quote_tax_line, which is covered only while it equals the other two.
- change: None in code. D-B's ai_fact_prices speaks of kit prices only; see open questions.
- risk: For plan prices the model will say the quotation confirms the tax treatment.
- evidence: DishNetAiBrain.php:1050-1054, :1105-1115.

### I19. dishnet-hybrid-sudan/lib/DishNetAiBrain.php:70-75 (FEES_MONEY_RULE), :669-680 (QF_QUOTATION_WA/WEB), :1076-1082 (channelRules), :1832-1848 (FEES list) @3767406
- decision: D-C
- what: Support Charges wording in the prompt, all behind quote_fees_enabled or connection_quote_full_enabled, both off:
- 'support, monthly' in QF_QUOTATION_WA/WEB;
- 'regulatory fee, mount and support charges' in channelRules;
- 'every month, with the plan, when the customer buys a kit' in the FEES list;
- the money rule's monthly sentence.
- change: In the full-layout redesign, remove the Support Charges and 'monthly fee' wording and keep the Regulatory Fee as one-time.
- risk: - The prompt's hash changes.
- Tests: QG_prompt QF30 (:43-60), QF31 and QF31b (:74-112); MQF53.
- evidence: DishNetAiBrain.php lines cited.

### I20. dishnet-hybrid-sudan/lib/BrainContext.php:73-76, :232-244 @3767406
- decision: D-C
- what: The contract's leaves fees.name, fees.price and fees.period. They travel only when the split ran under quote_fees_enabled.
- change: Keep, or narrow to one-time fees, in the redesign.
- risk: QB QF17 (:377).
- evidence: BrainContext.php:73-76.

### I21. dishnet-hybrid-sudan/lib/ConnectionQuote.php:135-231 (pair refusals :146-155, full sums :211-219), :297-302, :325-356 @3767406
- decision: D-C, D-D
- what: The full layout (switch off):
- Monthly = plan + monthly fees;
- 'First month: … (then … per month)' includes Support Charges;
- a '📦 Support Charges — UGX 50,000 per month' line;
- a missing or unfit Support Charges product refuses both options.
- change: In the redesign:
- Monthly = the plan price as billed;
- no monthly fee;
- fee refusals only for the Regulatory Fee.
- risk: Tests: QB_build QF01–QF09, QF06/06b, QF78; QV_web QF60–QF62; mutants MQF1 and MQF2.
- evidence: ConnectionQuote.php:211-219, :297-302.

### I22. dishnet-hybrid-sudan/workers/AiReplyWorker.php:1270-1299 @3767406
- decision: D-C
- what: The guard adds one-time fee (F) sums and (plan + Mf) × 1–12 sums, only while the context carries fees (switch on).
- change: Remove the Mf sums in the redesign, with Support Charges.
- risk: QG_prompt QF32 (:114-135); MQF71.
- evidence: AiReplyWorker.php:1270-1299.

### I23. dishnet-hybrid-sudan/workers/AiReplyWorker.php:2762-2782 (yesReason) @3767406
- decision: D-C, D-D
- what: The staff hand-over reason after a YES or a payment claim (full switch only): '… make the uCRM quotation with the Regulatory Fee and Support Charges'. It is staff-facing.
- change: Change it to '… with the Regulatory Fee'.
- risk: QY_yes.php:143 (QF41), :185 (QF44) and :605 pin 'Regulatory Fee and Support Charges'.
- evidence: AiReplyWorker.php:2766.

### I24. dishnet-hybrid-sudan/webhook.php:3027-3037, :3047-3069, :3126-3158; whQuoteFees :391-434 @3767406
- decision: D-C
- what: [CUSTOMER-FACING, the staff summary]
- Under quote_fees_enabled, a 'Support Charges' line joins 'First month' and 'then'.
- With the switch off (today), a Support Charges line on a uCRM quote is counted in '💰 One-time' (the else branch at :3059-3067), and 'then' is the plan's uCRM price alone.
- change: No change needed if nobody puts Support Charges on a quote; that is a staff instruction. The split and whQuoteFees go with the redesign.
- risk: - A staff quote carrying the product prints it as one-time. N-QF7: 10 of 339 quotes in 60 days carried a fee line.
- test_quote_summary.php QF20–QF26 (:418-506) pin the split.
- evidence: webhook.php:3052-3067, :3131-3158; docs/77 §QF.11 N-QF7.

### I25. dishnet-hybrid-sudan/lib/PublicPriceFeed.php:70-90 (served by prices.php:61-67 with a 10-minute cache; shop.php) @3767406
- decision: D-C
- what: [CUSTOMER-FACING, public JSON] Every product that is neither an accessory nor a plan mirror is published under hardware, so 'Support Charges' (50,000) and 'Regulatory Fee' (437,036) are in the public feed. The website's kit cards keep only names matching /kit|package/i (dishnet-web-uganda/site/assets/js/prices.js:193, :259), so neither fee becomes a card.
- change: Withhold Support Charges, either through public_price_exclude (a list of names in settings, no release; N-QF6 prints its value) or through the same code withholding as the DishNetTools item.
- risk: Low: data exposure only.
- evidence: PublicPriceFeed.php:71-90; prices.js:147, :193.

### I26. dishnet-hybrid-sudan/tools/set_config.php:154-155, :161-166, :184-192, :200-207, :574-583, :655 @3767406
- decision: D-B, D-C
- what: Staff-facing help and checks:
- connection_quote_tax_line: 'keep "UCC" and "tax" in it, or the kit note is added too';
- quote_fees_enabled: names Support Charges in the monthly figures;
- ai_fact_prices: recommends '…its plan carries monthly Support Charges…';
- ai_fact_kit_taxes: quotes FEE_NOTE, 'includes URA taxes';
- the digit warning covers only ai_fact_prices and ai_fact_kit_taxes.
- change: - Tax-line help: 'use exactly the text of ai_fact_kit_taxes'.
- Recommend the D-B sentence for all three keys.
- Drop Support Charges and URA from the help.
- Extend the digit warning to connection_quote_tax_line.
- risk: Tests that pin the help:
- test_quote_tax_line.php:152-157;
- QG_prompt QF75 (:159-164: 'names no UCC'; extend the check to URA);
- test_kit_tax_note.php:170-173.
- evidence: set_config.php lines cited.

### I27. scripts/lib/ai_check.php:186-201, :307-371, :495-500, :576-590 (working tree)
- decision: D-A, D-B, D-C, D-D
- what: Staff report from the root AI check:
- An unset kit note is printed as 'the approved wording: ' followed by DEFAULT_NOTE, which says UCC.
- 'price fact' is called 'the quotations' sentence' only when it equals QuoteTaxLine::TEXT.
- QF-CK3 calls a standard quotation complete only with both fee products and Support Charges at the plan's quantity, and tells staff to add a missing one 'before the switch-on'.
- QF-CK1 builds the full layout, Support Charges included.
- QF-CK2 compares the uCRM unit with the catalogue's period.
- change: - QF-CK3: require only the Regulatory Fee (D-D), or retire it.
- QF-CK1: retire until the redesign.
- Label the D-B sentence.
- Stop printing DEFAULT_NOTE's text.
- risk: - The report would tell staff to add Support Charges.
- Tests: test_quote_tax_line.php:158-162 and test_kit_tax_note.php:186-200 pin its strings.
- Harness: scripts/harness/ai-check/rehearse.sh:47, :202.
- evidence: ai_check.php:352-358.

### I28. scripts/part-e-readings.php:1013-1080 (N-QF1), :1154 (N-QF5), :1162-1180 (N-QF6), N-QF7, :1433 (N-QF10), :1449-1564 (N-QF13) (working tree)
- decision: D-B, D-C
- what: Read-only readings:
- the fee products;
- the standard quotations' fee lines;
- the three tax settings, as length and sha256 prefix only;
- quotes carrying fee lines;
- invoices carrying a Support Charges line;
- uCRM surcharges.
- change: No pin to change.
- N-QF6 could label 5316490a9f9c as D-B and bd5a8cbf75be as the interim.
- N-QF13's surcharge parts are obsolete under D-C.
- Keep N-QF10: it is the evidence that the quoted price is what is billed.
- risk: None.
- evidence: part-e-readings.php:1162-1180.

### I29. scripts/qf-wording.php:41-49 (QW_SAVE, QW_INTERIM); scripts/qf-wording-switch-on.sh:45-55, :81-110; scripts/qf-wording-restore.sh:47-50 (working tree)
- decision: D-B, D-C
- what: QD25's switch-on wording:
- ai_fact_kit_taxes 'The kit price includes URA taxes. …';
- ai_fact_prices '…its plan carries monthly Support Charges…'.
The save refuses unless both switches read on and FEE_NOTE equals its text. The restore needs its own kept copy.
- change: - Mark both scripts superseded, never to be run.
- If D-B is applied by script, write a new one (status/keep/apply/restore) that knows both the interim and D-B sha256 prefixes.
- risk: - Low while the switches stay off: the save refuses.
- After D-B, qf-wording-restore.sh refuses for want of a kept copy — and that is the restore deploy-5.18.108's rollback prints.
- Harness: scripts/harness/qf-wording/run.sh and mutants.py pin QW_SAVE.
- evidence: qf-wording.php:42-47.

### I30. scripts/tax-wording.php:36-37; scripts/tax-wording-now.sh:49, :63; scripts/tax-wording-restore.sh:3-15, :33 (working tree)
- decision: D-B
- what: - TW_NEW is the interim sentence.
- tax-wording-now.sh runs only on 771a3c1, so it refuses on the installed 5.18.108.
- tax-wording-restore.sh has no release check. It restores the pre-11 Dec texts kept in /root/dnb-sales/tax-wording-kept.json (ai_fact_kit_taxes 92 bytes and ai_fact_prices 79 bytes, both saying UCC), and clears connection_quote_tax_line, which was absent then.
- change: Retire tax-wording-restore.sh, or make it refuse unless the interim sentence is in force. Say so in the D-B step.
- risk: [CUSTOMER-FACING if run] It would put URA and UCC back in the kit note and the PRICES fact. The cleared tax line would fall back to DEFAULT_TAX_LINE (UCC) in the live block. 'ucc' follow-up closures would return.
- evidence: - docs/07:17423-17428.
- tax-wording-restore.sh has no WANT_COMMIT or version check (grep).

### I31. scripts/deploy-5.18.108.sh:7490, :8913-8956, :9010-9075, :9101-9175, :9211-9237, :16342-16348; LK :160-172, :6525-6527, :7565-7580, :7829-7845 (working tree; pinned 309111b)
- decision: D-B, D-C
- what: - QF_INTERIM_SHA = 'bd5a8cbf75be'.
- RBQW_PHP classifies each of the three keys as interim or other.
- rb_pre108 and rb108 print, in capitals, QD25's restore (qf-wording-restore.sh) unless all three keys are interim.
- A PASSED --after-only still prints §QF.16's steps by number (QD24), though §QF.16 is suspended.
- LK reads ai_fact_kit_taxes and ai_fact_prices; LK-AO reports a change only as a note.
- change: - Do not edit the pinned script; record instead that after D-B a 5.18.108 rollback's wording advice is stale. The D-B sentence is valid on 771a3c1 too, so there is nothing to restore.
- The 5.18.109 deploy script must treat D-B's sha as the expected state and must not print §QF.16's steps.
- risk: Someone following rb108's capitals would run a restore that refuses — or reach for tax-wording-restore.sh instead.
- evidence: deploy-5.18.108.sh:8913, :8956, :9065-9075, :16342-16348.

### I32. scripts/deploy-5.18.108.sh:1606 (PERSONA_SIGNATURE), A10 :13079-13087, R16 :15175-15182, QS-CA1 :11836-11885, V13 :14365-14382, R22 :15252-15270 (working tree)
- decision: D-A, D-B, D-C
- what: - A10 and R16 require the pin's prompt to equal the baseline's on the server's own configuration ('cases=12 same=12').
- QS-CA1 pins webhook.php's sign-off and gate lines.
- V13 requires 'UCC' ×0 in the public Terms and Privacy policy.
- R22 checks the legal documents through the installed code.
- change: For 5.18.109:
- A10 and R16 must expect a prompt difference if 5.18.109 changes the brain or its data (the HARDWARE withholding, the 'regulatory or UCC' rule, the FEES wording). D-B alone does not matter here: settings apply to the baseline and the pin alike.
- QS-CA1 is unaffected: D-A changes lib/QuoteTaxLine.php, not webhook.php.
- V13 already holds 'no UCC' in the legal documents.
- R22 is unaffected.
- risk: A carried 'same=12' would NO-GO a 5.18.109 whose prompt changes.
- evidence: deploy-5.18.108.sh:1606, :14366, :11839-11856.

### I33. dishnet-hybrid-sudan/tools/knowledge_seed.json:86-88 (TBC_REGULATORY), :199-203 (TOTAL_TO_GET_CONNECTED), :206-209 (RULE_NEVER_CALCULATE_TAX), :26 (genuine-hardware row) @3767406; lib/KnowledgeSeeder.php header (an edited row is skipped)
- decision: D-B, D-D
- what: [CUSTOMER-FACING via the model]
- TBC_REGULATORY sends every 'regulatory' question to a person, questions about the Regulatory Fee included.
- TOTAL_TO_GET_CONNECTED names 'a regulatory or UCC charge' and says never to assume prices are tax-inclusive. Its WhatsApp answer: 'Your quotation confirms any regulatory charge and the tax treatment.'
- RULE_NEVER_CALCULATE_TAX names 'a UCC charge'.
- Row :26 says invoices carry 'an official URA EFRIS fiscal code'.
- change: - The owner rewords the live rows on the AI Knowledge Base screen: name the one-time Regulatory Fee as a line, say prices are inclusive of all taxes, and name neither UCC nor URA.
- §QF.8.2's recommended texts carry Support Charges and must not be used.
- 5.18.109 updates the seed file for new installs.
- risk: - Whether the live rows are the seeded ones is UNVERIFIED.
- Tests: test_total_to_get_connected.php:76-89; QT_followup QF59 :69-70; test_price_check_plain.php:142 has a fixture reply with the WhatsApp answer's sentence.
- evidence: knowledge_seed.json lines cited; docs/77 §QF.8.2.

### I34. dishnet-hybrid-sudan/profiles/uganda.json:68-70; lib/LegalContent.php:259 @3767406
- decision: D-B (scope)
- what: [CUSTOMER-FACING] The Privacy policy names 'Uganda Communications Commission' as a regulator that may receive data where the law requires it. It is not a tax statement, and the abbreviation 'UCC' does not appear (V13 pins ×0).
- change: None recommended: it is a legal disclosure. The owner should confirm that D-B's 'no tax office named' does not cover it.
- risk: Low.
- evidence: uganda.json:68-70; deploy-5.18.108.sh:14366.

### I35. dishnet-hybrid-sudan/tabs/help/training.php:321 @3767406
- decision: D-A
- what: A staff training card: 'VAT is 18% … URA tax category A … configured once in uCRM'. Staff-facing, but it bears on whether 'inclusive of all taxes' is true.
- change: None by D-A.
- risk: It conflicts with N-QF2 (no plan is taxable) and with the 26 Sep reading (no tax rate in uCRM). The truth of the claim is the owner's question.
- evidence: training.php:321; docs/77 §QF.10.4.

### I36. dishnet-hybrid-sudan/SAFETY.md:545-610, :668-669 @3767406
- decision: D-C, D-A
- what: The 5.18.108 section of the VERSION LOG describes monthly Support Charges, the switch-on with the surcharge, and QuoteTaxLine::TEXT in the block.
- change: The 5.18.109 section records that D-A to D-D supersede it. No runtime effect.
- risk: Documentation only.
- evidence: SAFETY.md:545-610.

### I37. dishnet-web-uganda/site/assets/js/prices.js:120-138, :123, :128, :247, :278, :356, :434-440 (working tree, outside the plugin)
- decision: D-A, D-C, D-D
- what: [CUSTOMER-FACING, the website]
- 'VAT inclusive' notes.
- Kit cards say 'includes delivery, installation and your first month'.
- The order text reads 'Total today: <kit price> · then <plan>/month', with no Regulatory Fee.
- Monthly figures are the plan alone, which is now consistent with D-C.
- change: - D-D: 'Total today' leaves out the UGX 437,036 fee. This is a website change, not a plugin release.
- D-A alignment is optional.
- risk: The website's total understates the cost.
- evidence: prices.js lines cited; docs/77 §QF.10.4.

### I38. uCRM data, the owner's (as read by N-QF1, N-QF5, N-QF10; docs/77 §QF.11; docs/07 second --after-only)
- decision: D-C, D-D
- what: - Products 6 and 7 are now at the plans' prices, 329,000 and 249,000 (second --after-only PASSED, 158 ok / 0 failed, 397424f).
- Support Charges: one product, UGX 50,000, unit 'Monthly', not taxable.
- Regulatory Fee: one product, 437,036, unit 'Time'.
- The two standard quotations carry neither fee, and the Mini one has no mount (N-QF5).
- No last plan invoice of a billing service carries Support Charges (N-QF10).
- change: - D-C: staff stop adding Support Charges to quotations; the owner decides what happens to the product.
- D-D: add the Regulatory Fee to the standard quotation records, so staff summaries and PDFs name it.
- risk: A standard quotation without the fee prints 'All prices are inclusive of all taxes' under a Total that does not include it.
- evidence: docs/77 §QF.11; docs/07 5.18.108 entry (second --after-only).

### I39. dishnet-hybrid-sudan/tests/test_quote_tax_line.php:52, :57-60, :89-113, :120-137, :141-151, :152-157, :158-162, :183, :186 @3767406
- decision: D-A, D-B
- what: Pins:
- APPROVED is the old TEXT (:52), and TEXT must equal it (:57).
- TEXT 'names both' URA and UCC (:59).
- §3: the proforma's line under TOTAL.
- §4: the template's $pdfSentence, tied to APPROVED + ' Nothing is added on top.' (:129).
- §5: the PRICES fact equals APPROVED, and KitTaxNote's 'own words' reason (:148-151).
- The set_config help (:155-157) and ai_check's strings (:160-162).
- Weakened copies anchored on 'URA taxes and UCC charges are' in QuoteTaxLine.php (:183) and on $pdfSentence (:186).
- change: - Re-point APPROVED to D-A.
- Invert :59 into 'names no tax office'.
- Re-point §4 when the template changes.
- Replace :148-151, which relies on UCC.
- New anchors for the weakened copies at :183 and :186.
- risk: With unchanged anchors the weakened copies report 'its anchor occurs once' as failures, so the suite fails.
- evidence: git show 3767406:…/tests/test_quote_tax_line.php.

### I40. dishnet-hybrid-sudan/tests/test_quote_summary.php:236, :300-314 (section K, $TAXLINE :304), :391-400 (weakened copies), :418-506 (QF20–QF26) @3767406
- decision: D-A, D-C
- what: - The literal old tax line under the Total (:236, :304).
- Weakened copies anchored on the code line '. ($ugPlans !== false ? '✅ ' . QuoteTaxLine::TEXT …' — unchanged by D-A.
- The QF section pins the monthly split of Support Charges (switch on) and its One-time placement (switch off).
- change: - Re-point :236 and $TAXLINE to D-A.
- Rework the QF section if the split is redesigned or removed.
- risk: Literal pins fail.
- evidence: test_quote_summary.php lines cited.

### I41. dishnet-hybrid-sudan/tests/test_airtel_money.php:186, :193 @3767406
- decision: D-A
- what: The literal old tax line followed by the payment lines in the quote.add summary.
- change: Re-point to the D-A line.
- risk: Literal pins fail.
- evidence: test_airtel_money.php:186, :193.

### I42. dishnet-hybrid-sudan/tests/test_quote_company.php:1365-1368, :2218-2228; tests/catalogue_direct/E_send_quote.php:397-407 (E10); tests/quote_from_ucrm/F_send_quote.php:427-435 (F6) @3767406
- decision: D-A
- what: Comparisons of older releases' runs with this tree. Each normalises the old text ('… UCC charges are already in them. Nothing is added on top.') to the current TEXT by str_replace, with an O7 control.
- change: Make the normalisation map the old sentence, in both its forms, to the D-A sentence, and re-point the controls.
- risk: The byte comparisons fail once TEXT changes.
- evidence: Lines cited.

### I43. dishnet-hybrid-sudan/tests/quote_from_ucrm/G_documents_screens.php:130-133; tests/quote_from_ucrm/mutants_G.php:25-27 (MG2) @3767406
- decision: D-A
- what: G1 checks that PDF term 1 carries htmlspecialchars(QuoteTaxLine::TEXT). MG2 anchors on the code line.
- change: None: both follow the constant and the code line.
- risk: None.
- evidence: Lines cited.

### I44. dishnet-hybrid-sudan/tests/test_kit_tax_note.php:45, :69-70, :108-109, :120-121, :170-173, :180-183, :186-200 @3767406
- decision: D-B, D-A
- what: - APPROVED = DEFAULT_NOTE (UCC); note() returns it on Uganda.
- The 'own words' case uses UCC (:108); 'already present' (:109).
- set_config checks (:170-173).
- The template's clause 2 literal (:182).
- ai_check strings (:186-200).
- change: Re-point APPROVED if DEFAULT_NOTE changes; re-point :182 with the template; re-point the own-words cases if the check changes.
- risk: Literal pins fail.
- evidence: Lines cited.

### I45. dishnet-hybrid-sudan/tests/quote_followup/Q_connection.php:81-97 (qc_block, :96), :196-214 (Q08), :216-229 (Q09) @3767406
- decision: D-B, D-C, D-D
- what: - qc_block holds the literal DEFAULT_TAX_LINE (UCC).
- Q08 pins both kits naming both fees, and the fee items' exact keys.
- Q09 pins that DEFAULT_TAX_LINE names UCC and tax, and that KitTaxNote leaves the block alone by its own words.
- change: Re-point when DEFAULT_TAX_LINE, the catalogue's fees or the 5.18.107 layout (the Regulatory Fee line) change.
- risk: Pins fail.
- evidence: Lines cited.

### I46. dishnet-hybrid-sudan/tests/quote_followup/QB_build.php:66-105 (qb_standard, qb_mini, qb_block — :101 the literal old TEXT), QF01–QF17, QF78; tests/quote_followup/QV_web.php:29-38 (QF60) @3767406
- decision: D-A, D-C
- what: The expected full blocks, with Support Charges lines, Monthly = plan + 50,000, and the old tax line. QF05 (:166-168) and QV_web use the constant.
- change: - :101 goes to D-A, which QT_followup also uses.
- The blocks change with the full-layout redesign under D-C.
- risk: QF59's 'off' verdict assertion depends on qb_block's 'UCC' (see QT_followup).
- evidence: Lines cited.

### I47. dishnet-hybrid-sudan/tests/quote_followup/QT_followup.php:26-40, :42-54, :64-76 (QF59) @3767406
- decision: D-A, D-B, D-C
- what: - :31 asserts the scan's verdict 'ucc' with the switch off. It relies on the old TEXT inside qb_block.
- :43 uses the old TEXT as the configured PRICES fact.
- :48-50 strip DEFAULT_NOTE.
- :68-70 scan the recommended ai_fact_prices (with Support Charges) and the Knowledge Base texts.
- change: - Supply the 'ucc' control explicitly, from a customer row or a legacy constant.
- Add the legacy strings to the strip tests.
- Replace the recommended texts with D-B's and the new Knowledge Base wordings.
- risk: Assertion :31 fails once qb_block carries D-A.
- evidence: Lines cited.

### I48. dishnet-hybrid-sudan/tests/quote_followup/QG_prompt.php:43-60 (QF30), :62-72 (QF30b), :74-112 (QF31/QF31b), :114-135 (QF32), :137-165 (QF75) @3767406
- decision: D-B, D-C
- what: - The FEES list lines with Support Charges.
- FEE_NOTE: 'charged on top of the kit price', no UCC.
- The full-layout QUOTATION sentences.
- The Mf guard sums.
- The set_config help naming no UCC.
- change: Rework with the redesign and with FEE_NOTE. Extend QF75 to 'no URA'.
- risk: Pins fail.
- evidence: Lines cited.

### I49. dishnet-hybrid-sudan/tests/quote_followup/QY_yes.php:143 (QF41), :185 (QF44), :605 @3767406
- decision: D-C
- what: The staff alert must contain 'Regulatory Fee and Support Charges'.
- change: Re-point when yesReason drops Support Charges.
- risk: Pins fail.
- evidence: Lines cited.

### I50. dishnet-hybrid-sudan/tests/quote_followup/mutants_QF.php:12 (MQF1), :15 (MQF2), :126-127 (MQF46), :135-136 (MQF49), :141-142 (MQF53), :198 (MQF71) @3767406
- decision: D-B, D-C
- what: Weakened copies anchored on:
- Support Charges in One-time;
- the Mini kit's _note_fees and 'fees' text in catalogue.json;
- FEE_NOTE's 'return self::FEE_NOTE;';
- the FEES gate;
- the fee sums.
- change: Each anchor must still occur once after 5.18.109's edits; otherwise re-anchor or retire it.
- risk: Weakened copies whose anchors are not found are reported as failures.
- evidence: Lines cited.

### I51. dishnet-hybrid-sudan/tests/test_total_to_get_connected.php:52, :76-89; tests/test_price_check_plain.php:142 @3767406
- decision: D-B, D-D
- what: - The prompt must contain 'regulatory or UCC'.
- The seed rows TOTAL_TO_GET_CONNECTED and RULE_NEVER_CALCULATE_TAX: no rate, no price, 'never folded into the total', 'a levy or any statutory figure'.
- A fixture reply quotes the WhatsApp answer's sentence.
- change: Re-point :52 when the brain rule changes. The seed-row assertions survive a rewording without UCC if the pinned phrases are kept.
- risk: Pin fails.
- evidence: Lines cited.

### I52. dishnet-hybrid-sudan/tests/fixtures/r108_revert.php:40-80; tests/quote_followup/YB_boundary.php:24-89 @3767406
- decision: D-A, D-B, D-C, D-D
- what: 5.18.108's boundary layer: the declared changed and added files, each with its reason; every hunk carries the 5.18.108 marker; the tree less 5.18.108 equals 771a3c1.
- change: 5.18.109 needs its own layer (r109_revert) declaring the files these decisions touch: QuoteTaxLine, KitTaxNote, ConnectionQuote, FeeProducts and/or DishNetTools, DishNetAiBrain, set_config, the seed, the template.
- risk: Process only.
- evidence: r108_revert.php:62.

### I53. scripts/harness/ai-check/rehearse.sh:47, :202; scripts/harness/quotation-template/rehearse.sh:54, render.php:13; scripts/harness/qf-wording/run.sh, mutants.py; scripts/harness/deploy-5.18.108/rehearse.sh:2020-2032, :4486 (working tree)
- decision: D-A, D-B
- what: Harness pins:
- the 5.18.49 price-fact and clause 2 texts;
- QW_SAVE;
- TW_NEW and QF_INTERIM_SHA.
- change: Historical harnesses stay as their releases' record. New harnesses for 5.18.109's wording and deploy carry the D-A and D-B texts and the sha256 prefix 5316490a9f9c.
- risk: None for already-run releases.
- evidence: grep in scripts/harness.

## open questions
- D-C: does uCRM bill Support Charges to any new customer, or will it? N-QF10 found no plan invoice carrying it. If any new service is billed it, quoting 329,000 / 249,000 alone understates the monthly bill.
- D-C: what should happen to the Support Charges product in uCRM: delete it, archive it, or leave it?
- Archiving removes it from the assistant only if 5.18.109 adds an archived/inactive rule for products.
- The staff forms already ignore archived rows where uCRM returns the field; whether uCRM's product rows carry isActive or archived is UNVERIFIED.
- Should 5.18.109 withhold it in code regardless?
- D-D: the live assistant quotation (5.18.107 layout) prints no Regulatory Fee line, and its 'TOTAL TO GET CONNECTED' leaves out 437,036. Should 5.18.109 print 'Regulatory Fee — UGX <price>' in the block and include it in both totals, without Support Charges? Until then, is D-B's 'Each kit also has a one-time Regulatory Fee.' enough, or should 'charged on top of the total' stay?
- D-B: ai_fact_prices would speak only of kit prices, so the assistant hedges on whether plan prices include tax. Should it instead read 'All prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee.'? Then the three keys differ, and KitTaxNote's dedupe needs a code change.
- D-B: change the code defaults (KitTaxNote::DEFAULT_NOTE and FEE_NOTE, ConnectionQuote::DEFAULT_TAX_LINE) to the D-B sentence in 5.18.109, so clearing a key can never bring URA or UCC back? Recommended.
- D-D: add the Regulatory Fee product to the two standard quotation records, so staff summaries and PDFs name it under 'All prices are inclusive of all taxes'?
- D-A: the owner pastes 'All prices are inclusive of all taxes.' into uCRM's quotation template clause 2. Was 'Nothing is added on top.' already removed (QF-O7)?
- D-A: align the other notes to the D-A sentence, or keep them? They are 'All prices VAT inclusive' (feed, shop, website) and 'taxes included where applicable' (delivery notes).
- Is 'All prices are inclusive of all taxes' true for every line, given DishNet's VAT position? The training card says 18% standard-rated; uCRM had no tax rate on 26 Sep, and no plan is taxable (N-QF2).
- Knowledge Base:
- reword TBC_REGULATORY, TOTAL_TO_GET_CONNECTED and RULE_NEVER_CALCULATE_TAX on the screen;
- keep the 'official URA EFRIS fiscal code' row, which names URA about invoices, not prices?
- Does D-B's 'no tax office named' cover the Privacy policy's 'Uganda Communications Commission' regulator disclosure? Recommended: no.
- Follow-up scan: decouple stripping from connection_quote_full_enabled, which stays off, and add the legacy UCC wordings to the strip list? Or accept that old rows close follow-ups until they age out?
- How to apply D-B: three set_config commands, or a new keep/apply/restore script like the 11 Dec pattern? And retire tax-wording-restore.sh, which would bring the UCC wording back?
- Remove support-charges from catalogue.json in 5.18.109, or leave it while both switches stay off until the full layout is redesigned?

## unchecked
- The live values of the three tax settings now. Only docs/07's 11 Dec record (interim sentence, bd5a8cbf75be) and its 18 Dec 19:21 mention were read.
- The live Knowledge Base rows (whether they are the seeded texts or edited) and the live public_price_exclude value.
- The live uCRM quotation template's clause 2, and whether QF-O7's removal was done.
- Whether uCRM product rows carry isActive or archived fields. Only plans were read, by N-QF13.
- The live ai_identity_line text, which could carry a UCC claim. The repository's v10 settings text was checked: no UCC, URA, tax or fee wording.
- That the quote.add summary is stored in the same conversation the enquiry follow-up scans. Inferred from NotificationService.php:2457-2490 (ensureConversation on the 'support' or 'accounts' channel); not traced end to end.
- No test or suite was run; the inventory is read-only. Only a scratchpad probe of the released EmailReplyPolicy and KitTaxNote was run.
- The website repository (dishnet-web-uganda) beyond prices.js, and dishnet-marketing images.
- ucrm_email_templates: grep found no tax-inclusion sentence; e-mail bodies built in code were checked only through the grep.
- The customer app's invoice tax display (includes/api/api_customer_app.php:1527) shows uCRM's own tax names; it depends on uCRM data and was not checked.
- South Sudan: confirmed only through the gates (QuoteTaxLine::applies, StaffJobsGate); not exercised.

# mechanisms

## summary

I read everything at 3767406, extracted to /tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/qw-agents/mech-risk/dishnet-hybrid-sudan, and ran PHP 8.3.6 against that copy and two sketch copies: v109 (QuoteTaxLine::TEXT set to D-A) and v109cat (catalogue.json without support-charges). The scripts and their outputs are in .../qw-agents/mech-risk/run (exp1–exp4).

1. Follow-up scan. While Part QF's switches are off, which D-C keeps, the scan's strip list never runs. threadText() reads every message whole (FollowUpPolicy.php:47; $qfOwnOnly = FeeProducts::fullOn, cron/followup_run.php:42). own_len is only written under connection_quote_full_enabled (AiReplyWorker.php:2817), so no production row has it. Old rows that say "UCC" therefore keep closing follow-ups whatever TEXT says. D-A only stops new staff-summary rows from adding the word. If 5.18.109 only changes TEXT, the old sentence also drops off the strip list. A word-for-word repeat of it would then close a follow-up even with the switch on (exp1-v109). The strip list must keep three legacy UCC texts:
   - the old TEXT;
   - ConnectionQuote::DEFAULT_TAX_LINE;
   - KitTaxNote::DEFAULT_NOTE.
   The interim sentence, FEE_NOTE, the switch-on texts, D-A, D-B and "Regulatory Fee" all scan clean.

2. KitTaxNote. With the three keys byte-identical at D-B, the note is never added twice under the live 5.18.107 block (stripos, KitTaxNote.php:94). If the keys differ, the block shows two tax sentences; that includes the window while set_config writes one key at a time. The "UCC"+"tax" own-words check (KitTaxNote.php:96) changes behaviour only in the full layout: with TEXT at D-A the note is added under that block.

3. D-B by settings alone. It works mechanically: 5.18.108's set_config manages all three keys and writes both the KYC file and the store row. tax-wording-now.sh cannot do it: it refuses unless 771a3c1 is installed, its sentence is fixed, and its kept copy refuses a differing copy. A later 5.18.108 rollback does not block on D-B. But it reads D-B as "not the interim sentence", prints a wrong capitals warning, and points the operator to qf-wording-restore.sh, which refuses because there is no kept copy.

4. Support Charges. With the switches off the product reaches the model as "Support Charges — price 50000 one-time" under HARDWARE. The guard permits totals that include it. That contradicts D-C and N-QF10 (no plan invoice carries it). Archiving or renaming the product in uCRM does not remove it. Only deleting the product in uCRM, or a 5.18.109 change to FeeProducts::split that runs whatever quote_fees_enabled says, removes it. At 3767406, quote_fees_enabled cannot run with only the Regulatory Fee. Removing the catalogue entry alone puts the product back into HARDWARE as one-time.

5. Regulatory Fee. With the switches off it is a HARDWARE one-time item. The live block's totals leave it out, and only the tail sentence names it, with no amount. D-B also drops the interim's "charged on top of the kit price". A plain one-time line needs a 5.18.109 change: a priced line in the block, included in both totals and in the guard's figures.

## items (17)

### M1. dishnet-hybrid-sudan/lib/FollowUpPolicy.php:47 (with cron/followup_run.php:42,131; tools/followup_doctor.php:35,160; workers/AiReplyWorker.php:2817)
- decision: D-A, D-C
- what: With Part QF's switches off, threadText() returns every message whole and the strip list is never applied. $ownOnly comes from FeeProducts::fullOn(connection_quote_full_enabled). own_len is only written when that switch is on (replyMeta returns {channel} only when it is off), so no row in production has own_len.
- change: D-A alone does not stop follow-ups closing on rows already stored. To ignore the old texts while the switches stay off, 5.18.109 must strip the fixed legacy texts from outbound assistant and plugin rows in both modes, Uganda only, never from inbound rows. Otherwise record it as a known limit: rows that say UCC keep closing follow-ups until they leave the last 60 messages.
- risk: N-QF11 measured 314 of 321 'escalated' closings for 'ucc'. Rows that still say UCC keep closing enquiry follow-ups:
- pre-11 Dec 5.18.107 blocks with the default tax line;
- the pre-11 Dec kit note;
- staff-summary echoes, where they share the conversation.
D-A only ends new staff-summary rows.
- evidence: exp1-3767406.txt §3 (ownOnly=false):
- rows ending in the old TEXT, KitTaxNote::DEFAULT_NOTE or ConnectionQuote::DEFAULT_TAX_LINE → escalate=YES 'ucc';
- rows ending in the interim sentence or D-B → no.
§5: a row with no own_len, or an outbound 'agent' row, carrying the old TEXT → YES even with ownOnly=true.

### M2. dishnet-hybrid-sudan/lib/FollowUpPolicy.php:53,67-73
- decision: D-A, D-B
- what: The strip list is operatorText() of the current config plus QuoteTaxLine::TEXT, KitTaxNote::DEFAULT_NOTE and ConnectionQuote::DEFAULT_TAX_LINE. It applies only inside the own_len prefix, matched exactly after lower-casing and collapsing spaces. Changing TEXT to D-A takes the old UCC sentence off the list.
- change: 5.18.109 needs a legacy-text list that the strip always includes. It must keep:
(a) 'All prices include all taxes — URA taxes and UCC charges are already in them.' — the old TEXT. It is a substring of the 27 Sep variant that ended 'Nothing is added on top.', and it matches the pre-11 Dec 79-byte ai_fact_prices by length.
(b) 'Kit prices include all taxes — URA taxes and the UCC registration fee are already in them.' — DEFAULT_TAX_LINE. It matches the pre-11 Dec 92-byte ai_fact_kit_taxes by length.
(c) 'The kit price includes all taxes — URA taxes and the UCC registration fee are already in it.' — DEFAULT_NOTE. It is a substring of the 27 Sep note.
(b) and (c) need adding only if 5.18.109 rewords those constants. These need no strip because they carry no escalation word: the interim sentence (sha bd5a8cbf75be), FEE_NOTE, qf-wording's QW_SAVE texts, D-A, D-B, 'Regulatory Fee', 'Support Charges'. operatorText reads only the current settings, so the interim and 27 Sep values are covered only through these constants.
- risk: If the full layout is ever switched on with TEXT at D-A, a model that repeats the old sentence word for word from history closes the follow-up. Paraphrases ('UCC fees are included') and the prompt's own 'a regulatory or UCC charge' close it in every case.
- evidence: exp1-3767406.txt §4: with the old TEXT in own words → no (stripped).
exp1-v109.txt §4 (TEXT=D-A): OLD_TEXT and OLD_TEXT_27SEP → escalate=YES ucc. KIT_DEFAULT_NOTE and CQ_DEFAULT_TAX_LINE still stripped (constants unchanged). The paraphrase and the prompt line → YES in both trees.
Lengths computed: old TEXT 79 bytes, DEFAULT_TAX_LINE 92, DEFAULT_NOTE 94, against the docs/07-change-control.md:17424-17426 record (79 and 92 bytes before 11 Dec).

### M3. dishnet-hybrid-sudan/lib/EmailReplyPolicy.php:111-133
- decision: D-A, D-B, D-D
- what: scanForEscalation run on each text:
- old TEXT, its 27 Sep variant, DEFAULT_NOTE, the 27 Sep note, DEFAULT_TAX_LINE → escalate on 'ucc';
- interim sentence, FEE_NOTE, switch-on ai_fact_prices, D-A, D-B, 'Regulatory Fee', 'Support Charges' → clean.
'regulator' is matched as a whole word, so 'Regulatory' never fires.
- change: None to the word list: a customer's 'UCC' must still escalate. The new sentences are safe as written.
- risk: Low. Any future wording that names UCC, or 'regulator' as a whole word, re-arms the closings.
- evidence: exp1-3767406.txt §1 (identical in the v109 run).

### M4. dishnet-hybrid-sudan/lib/DishNetAiBrain.php:1100; tools/knowledge_seed.json:202,209
- decision: D-A, D-B
- what: The non-quotation sales prompt says 'a regulatory or UCC charge'. The seeded Knowledge Base rows TOTAL_TO_GET_CONNECTED and the tax row say 'a regulatory or UCC charge' and 'a UCC charge'.
- change: 5.18.109: reword the prompt line without 'UCC'. The owner rewords the live Knowledge Base rows on the AI Knowledge Base screen; the seeder never overwrites an edited row.
- risk: The model can say 'UCC' in its own words. That closes follow-ups (a paraphrase is never stripped) and breaks 'no tax office named anywhere customer-facing'.
- evidence: exp1 §4: 'a regulatory or UCC charge' in own words → escalate=YES ucc. grep of 3767406 lib and tools.

### M5. dishnet-hybrid-sudan/lib/KitTaxNote.php:94 (with workers/AiReplyWorker.php:1008-1037; lib/ConnectionQuote.php:250-255,371-375)
- decision: D-B
- what: Under the live 5.18.107 block, the kit note is held back by stripos(reply, note). The block's tail prints connection_quote_tax_line, and the note is ai_fact_kit_taxes. Both are trimmed and matched case-insensitively.
- change: Write all three keys in one saveOverrides call, or back to back. Never reword one key alone.
- risk: While the keys differ, the block shows two tax sentences: the tail line, then the D-B note. That happens during set_config's one-key-at-a-time window, and with any later single-key rewording.
- evidence: exp2-3767406.txt:
- A (all three D-B): appended=no, 'the note is already present', 1 occurrence.
- E/F (a trailing space): no.
- C (kit_taxes D-B, tax_line interim), D (the other way round), G (tax_line reworded 'carries a'): appended=YES; exp2b.txt shows both sentences under the block.

### M6. dishnet-hybrid-sudan/lib/KitTaxNote.php:96 (with lib/ConnectionQuote.php:44,308; tools/set_config.php:154-155)
- decision: D-A, D-B
- what: The own-words check is keyed on \bUCC\b plus \btax. In the full layout, today's TEXT (UCC + tax) holds the note back. With D-A as TEXT, the note IS added under the full-layout block, for a D-B key and for FEE_NOTE alike. In the live layout, an unset connection_quote_tax_line prints DEFAULT_TAX_LINE, which names UCC, and the own-words check then holds the note back.
- change: 5.18.109:
- if the full layout is ever re-enabled, decide the note's behaviour under the block by the block itself, not by the word 'UCC';
- reword DEFAULT_TAX_LINE and DEFAULT_NOTE, which name UCC and are false since QF-O1;
- fix set_config's help text for connection_quote_tax_line, which says to keep 'UCC' and 'tax' in it.
- risk: 'set_config --clear connection_quote_tax_line' today brings back the UCC default under every block. That line is false, names a tax office and closes follow-ups. Following the help text does the same. Neither is a risk while the full layout stays off.
- evidence: exp2-3767406.txt: H (tax_line absent) → appended=no 'the reply already says it in its own words'; full-layout tail with the old TEXT → no.
exp2-v109.txt: with TEXT=D-A → appended=YES (D-B and FEE_NOTE).
tools/set_config.php:155 help text.

### M7. dishnet-hybrid-sudan/tools/set_config.php:154,189,203,655,731; lib/PluginConfig.php:308-350
- decision: D-B
- what: 5.18.108's set_config manages all three keys. Each run writes kyc_config.json and mirrors into the store row. The mirror is best effort: a failure is silent and set_config reads nothing back. It saves one key per run. No warning fires on D-B (no digit).
- change: For D-B before 5.18.109 the safest tool is a new one-command script derived from tax-wording-now.sh:
- it checks the installed version is 3767406;
- it holds the D-B constant and keeps the current three values in its own new file;
- one saveOverrides call writes all three keys;
- it reads them back from the file and the store row;
- it asks for a typed YES;
- it has a matching restore.
Three set_config runs also work, accepting the window and an unverified store row.
- risk: Two tax sentences under the block between runs. The settings screens may show the old text if the mirror failed. Until 5.18.109, the staff summary still prints the old UCC TEXT beside D-B.
- evidence: set_config.php:731 saveOverrides([$key => $new]).
PluginConfig.php:349 mirrorToStore, 'deliberately NOT an error'.
The rollback's own text (deploy-5.18.108.sh) says set_config 'WRITE[S] k AND s ONLY'.

### M8. scripts/tax-wording-now.sh:49,62-63,93-96; scripts/tax-wording.php:37; scripts/tax-wording-restore.sh:26,33; scripts/qf-wording.php:42-47,191
- decision: D-B
- what: tax-wording-now.sh:
- writes a fixed sentence (TW_NEW, the interim);
- refuses unless installed commit 771a3c1 → refuses on 3767406;
- refuses when its kept copy (the pre-11 Dec UCC texts) differs from the current values.
tax-wording-restore.sh has no version check and would put the pre-11 Dec UCC texts back. qf-wording-switch-on refuses unless both switches are on, and writes texts that name Support Charges and URA.
- change: None of the existing scripts can write D-B. A new script is needed (see above). The owner should be told not to run tax-wording-restore.sh or qf-wording-switch-on.sh.
- risk: Running the wrong restore brings 'UCC' back into all three settings.
- evidence: Code read at the working tree; WANT_COMMIT="771a3c1" and the [ "${COMMIT:0:7}" = "$WANT_COMMIT" ] refusal; the kept-copy compare at :95-96.

### M9. scripts/deploy-5.18.108.sh:8909-8913,8945-8956,9064-9076,9173-9182,9237-9238; scripts/qf-wording-restore.sh:47
- decision: D-B
- what: rb_pre108 and rb108 read the three texts by sha256 prefix against QF_INTERIM_SHA=bd5a8cbf75be. D-B (sha 5316490a9f9c) reads 'other' for all three. rb_pre108 then prints: 'THE THREE TAX TEXTS ARE NOT ALL QF-O12'S INTERIM SENTENCE AS THE WORKERS READ THEM (…): UNDER 5.18.107 THE SWITCH-ON WORDING NAMES FEES ITS QUOTATION LEAVES OUT … ANSWER ANYTHING BUT ROLLBACK BELOW … PUT THE KEPT TEXTS BACK WITH … QD25'S RESTORE … THEN RUN THE ROLLBACK AGAIN'. It prints qf-wording-restore.sh, and rb108 repeats the warning after the put-back. qf-wording-restore.sh refuses: 'there is no kept copy at …/qf-wording-kept.json'.
- change: If D-B is applied before 5.18.109, either:
- record for the owner that this warning is expected and false for D-B, and to type ROLLBACK anyway; or
- change the rollback reading to accept D-B's hash (a reviewed script change).
5.18.109's deploy script must treat D-B as its expected state.
- risk: The rollback is not blocked: rb_pre108 is notes only ('never a refusal'), and NS-G1/NS-B1 judge only the two switches. But the warning is false (D-B is not the switch-on wording, and it names only the Regulatory Fee, as the interim does). Following it loops: restore refuses → run the rollback again → same warning.
- evidence: rb_qw_interim at :8956 requires kt, fp and tl all 'interim'; RBQW_PHP returns 'other' for any other non-empty value; restore's :47 refusal.

### M10. dishnet-hybrid-sudan/lib/DishNetTools.php:398-418,420-442; lib/BrainContext.php:69-76,214-218; lib/DishNetAiBrain.php:1071-1090,1803-1810; workers/AiReplyWorker.php:906,1185-1225
- decision: D-C
- what: How Support Charges reaches the assistant today:
- getProducts takes every uCRM product row, with no archived or inactive filter on products.
- It drops only plan mirrors and catalogue accessories.
- FeeProducts::split leaves fees in hardware while quote_fees_enabled is off.
- BrainContext carries name and price only, so the unit 'Monthly' never reaches the model.
- The prompt lists 'Support Charges — price 50000 one-time' under HARDWARE and says 'everything in HARDWARE is a ONE-TIME charge'.
- In turns without the quotation block the model is told to add 'any other one-time charge in your data' into TOTAL TO GET CONNECTED, and the guard permits hardware-subset sums that include 50,000.
- change: Stop it at the source: a uCRM deletion, or a 5.18.109 withhold (next two items).
- risk: The assistant can quote Support Charges as a one-time UGX 50,000 and fold it into the connection total. It is not billed: N-QF10 found no plan invoice carrying Support Charges. This contradicts D-C.
- evidence: exp3.txt 'switches off (live)': HARDWARE lists Regulatory Fee 437036 one-time and Support Charges 50000 one-time; no fees list.

### M11. uCRM product 'Support Charges' (owner act); dishnet-hybrid-sudan/lib/DishNetTools.php:383-395,413-418; lib/PublicPriceFeed.php:24-25,70-90
- decision: D-C
- what: Of the owner's options in uCRM, only deleting the product removes it from the assistant's replies, the website chat, the raw public feed, the guard's sums and the staff forms' product list. Archiving does not: products are not filtered, unless uCRM's API stops returning archived products (UNVERIFIED). Renaming leaves it under HARDWARE with its new name. Blanking the price makes the model say it will confirm. public_price_exclude reaches the website only.
- change: Before deleting:
- N-QF5 (standard quotations carry neither fee) and N-QF10 hold;
- read N-QF13's surcharges, a separate uCRM entity;
- check uCRM 4.5.33 allows deleting a product used on past quotations (N-QF7: 10 of 339 carried a fee line).
Undo: re-create it under the exact name. Nothing stores its id; FeeProducts and whQuoteFees match by name. The change shows within the 60 s catalogue cache and the 10 min feed cache.
- risk: Unknown uCRM behaviour when deleting a product that past quote or invoice lines used. It removes Part QF's Support Charges prerequisite, which D-C abandons anyway. If the product is ever re-created, the HARDWARE 'one-time' listing returns.
- evidence: exp3.txt 'switches off, Support Charges product DELETED': HARDWARE ends at the Regulatory Fee. docs/77 §QF.15.9's note that archiving does not remove it. DishNetTools.php:413-418 shows no product filter.

### M12. dishnet-hybrid-sudan/lib/FeeProducts.php:57-99 (line 78); assets/shop/catalogue.json (kits' 'fees', item 'support-charges'); lib/DishNetAiBrain.php:1080; workers/AiReplyWorker.php:2766; tools/set_config.php:162-163,189-192; lib/PublicPriceFeed.php:70-90; scripts/qf-wording.php:44; scripts/lib/ai_check.php:352-354
- decision: D-C
- what: The 5.18.109 code route. split() runs after the cache in all four callers: worker :906, web_chat :385, ai_check :149, ai_eval :50. The guard reads the data after the split. But split returns at :78 before touching fees while quote_fees_enabled is off. These places hard-code or assume Support Charges:
- DishNetAiBrain.php:1080 ('regulatory fee, mount and support charges');
- the YES and payment alert text (AiReplyWorker.php:2766);
- set_config help texts;
- qf-wording QW_SAVE;
- ai_check QF-CK3 (needs every kit fee on the standard records);
- the QB/QY/QG tests.
- change: In split, on Uganda only, drop hardware rows named like a 'withheld' catalogue item (keep the support-charges entry marked not quoted) before the quote_fees_enabled return. Gate: from the copy, as the archived-plan skip was, or a new switch; the owner decides. Also:
- remove 'support-charges' from both kits' fees;
- drop the withheld row from the public feed's hardware;
- reword the hard-coded texts;
- update ai_check and the tests.
- risk: Removing the catalogue item alone puts the uCRM product back under HARDWARE as one-time, even with quote_fees_enabled on. A gate that is off by default changes nothing until it is turned on.
- evidence: exp3b.txt (catalogue without support-charges), 'quote_fees_enabled on, Support Charges product present': HARDWARE shows 'Support Charges — price 50000 one-time'; the fees list holds the Regulatory Fee only.

### M13. dishnet-hybrid-sudan/lib/ConnectionQuote.php:152-155,211-218,297-299,331-341; lib/DishNetAiBrain.php:1833-1846
- decision: D-C, D-D
- what: Whether quote_fees_enabled could run with only the Regulatory Fee. Not at 3767406:
- fees on with full off → every Part Q block refused ('full_off');
- both on → each option prints 'Support Charges — UGX 50,000 per month' and adds it to Monthly;
- with the product deleted → kitFees refuses 'missing', the whole quotation is refused and handed over;
- the FEES prompt still lists 'Support Charges — price to be confirmed by a colleague, every month'.
- change: Only after the 5.18.109 catalogue change (and the withhold or the deletion) could the full layout carry the Regulatory Fee alone: One-time includes 437,036, Monthly is the plan only. The prompt, alert and wording texts also need the changes above.
- risk: Switching quote_fees_enabled on at 3767406 either quotes Support Charges (against D-C) or refuses every quotation.
- evidence: exp4: 3767406's catalogue with Support Charges missing → REFUSED fee=missing; sketch catalogue → ok once_sum=437036 month_sum=0.
exp3.txt: the fees-on cases.

### M14. dishnet-hybrid-sudan/webhook.php:3029-3062,391-433
- decision: D-C
- what: Staff summary with the switches off. A Support Charges line on a uCRM quote is counted in One-time (the hwTotal branch). whQuoteFees and the monthly-fee recognition run only under quote_fees_enabled. Nothing adds Support Charges unless staff put it on the quote.
- change: None if staff never add the line. Deleting the product (or 5.18.109's withhold, also in the staff forms) prevents it.
- risk: If staff add it by hand, the summary prints a 'monthly' product as one-time, under a tax line.
- evidence: Code read. docs/77 §QF.2.3 item 3.

### M15. dishnet-hybrid-sudan/lib/ConnectionQuote.php:221-223,241-255,264-277; lib/DishNetAiBrain.php:1803-1810,1084-1090
- decision: D-D, D-B
- what: How the Regulatory Fee reaches customers with the switches off:
- a HARDWARE item 'Regulatory Fee — price 437036 one-time';
- the 5.18.107 block lists kit, installation and mount, and both totals (TOTAL TO GET CONNECTED WITH INSTALLATION, TOTAL WITH THE FIRST MONTH) leave it out;
- only the tail sentence (connection_quote_tax_line) names it, with no amount;
- outside the block the model may or may not fold it into its own total.
- change: A plain one-time line needs 5.18.109 code:
- the 5.18.107 layout prints '- Regulatory Fee — UGX <price>' and includes it in both totals;
- the row is resolved like FeeProducts::entry: exact name, exactly one row, a whole price, not taxable, no taxId, label equal to the name — whatever quote_fees_enabled says;
- figures() returns the new totals so the guard permits them;
- a missing, duplicate or unfit fee row has a defined outcome (refuse as §QF.3.6, or 'to be confirmed').
The tail can then use D-A's sentence. The owner adds the Regulatory Fee to the standard quotation records, so staff and AI totals agree.
- risk: Today the block's 'TOTAL TO GET CONNECTED' understates by 437,036, with only a sentence and no amount. D-B drops the interim's 'charged on top of the kit price', so under today's block it is less clear the total leaves the fee out. Staff quotations usually lack the fee (N-QF5: standard quotations carry neither; N-QF7: 10 of 339), so the two totals can differ by 437,036.
- evidence: exp3.txt HARDWARE lines. exp2-3767406.txt A: the block's tail as rendered (transport, D-B, closing). ConnectionQuote.php:221 shows one_time = kit + install + mount.

### M16. dishnet-hybrid-sudan/lib/QuoteTaxLine.php:27; webhook.php:3173; lib/QuotationService.php:543; lib/PluginQuotePdf.php:494; lib/ConnectionQuote.php:308; ucrm_pdf_templates/quotation_uganda/template.html.twig:273
- decision: D-A
- what: D-A is a code-constant change, released in 5.18.109. Tests pin the old sentence:
- test_quote_tax_line.php:52-59 asserts URA and UCC are in TEXT;
- test_quote_summary.php:236,304;
- test_airtel_money.php:186,193;
- test_quote_company.php:1367-1368;
- the PDF clause, test_kit_tax_note.php:182 and test_quote_tax_line.php:124.
The repository's uCRM PDF template clause 2 still says 'URA taxes and UCC charges … Nothing is added on top.'
- change: 5.18.109: new TEXT, the pinned tests updated, the repository template's clause 2 reworded. The owner edits clause 2 in uCRM. The plugin's own PDF and the app/KYC summary follow TEXT automatically.
- risk: 'No tax office named anywhere customer-facing' is not met until the release and the uCRM template edit. Until then the staff summary (old TEXT) and the assistant (D-B, if applied) say different things in one chat.
- evidence: grep of 3767406 for QuoteTaxLine::TEXT and the sentence.

### M17. dishnet-hybrid-sudan/lib/DishNetAiBrain.php (PRICES fact, ~1046-1054)
- decision: D-B
- what: ai_fact_prices is the PRICES fact for listed prices. D-B, like the interim, speaks of kit prices only, while D-A on quotations says 'All prices'.
- change: Optional: decide whether the assistant's fact should also cover plan prices, as D-A does.
- risk: Low. On turns without the quotation block, the model keeps hedging on plan prices' tax treatment, as it does today.
- evidence: Prompt code read; unchanged from the interim.

## open questions
- Is the Regulatory Fee actually invoiced on every kit sale? Only 10 of 339 quotations in 60 days carried a fee line (N-QF7), and neither standard quotation carries it (N-QF5). If it is not invoiced, saying 'each kit also has' it overstates the cost. If it is, quotations without it understate it.
- Does any billing service carry a Support Charges surcharge or recurring item (N-QF13's third part)? D-C (quote what uCRM bills, 329,000 / 249,000) holds only if none does.
- Support Charges in uCRM: delete the product, or keep it and withhold it in 5.18.109's code? Does uCRM 4.5.33 allow deleting a product used on past quotations, and does its products API return archived products?
- The 5.18.109 Support Charges withhold: in force from the copy on Uganda (as the archived-plan skip was), or behind a new switch that is off by default?
- Apply D-B by settings now, with a new script, or wait for 5.18.109? If now, accept the 5.18.108 rollback's false capitals warning (type ROLLBACK anyway), or change that reading first?
- Until the block prints the fee line, should connection_quote_tax_line keep 'on top of the kit price', which D-B drops? All three keys must stay identical, or the kit note prints twice.
- Should 5.18.109 strip the fixed legacy UCC texts from the scan even with Part QF's switches off? The strip list is dormant while connection_quote_full_enabled stays off.
- Should 5.18.109 reword KitTaxNote::DEFAULT_NOTE and ConnectionQuote::DEFAULT_TAX_LINE? Both name UCC and are false since QF-O1. If so, they must move to the strip list's legacy texts.

## unchecked
- The live settings beyond the recorded readings (11 Dec, and 18 Dec 19:21 'interim'). That the pre-11 Dec 79- and 92-byte values equal the old TEXT and DEFAULT_TAX_LINE rests on matching length only; no hash was recorded.
- Whether the plugin and data config files hold any of the three keys in production.
- uCRM API behaviour: whether archived products are returned, and what deleting a product used on past quotations or invoices does.
- The live Knowledge Base rows' text, and the surcharges on services (N-QF13 results not seen).
- Whether staff-summary messages (sent from the support line, stored via the Evolution echo) end up in the conversations that enquiry follow-ups scan.
- Whether the staff forms (UcrmQuoteLines) actually offer Support Charges to staff; not run.
- No live model call: what the model actually writes is inferred from the prompt.
- Ran on PHP 8.3.6, not production's 8.1.
- deploy-5.18.108.sh's rb_pre108 and rb108 were read, not run.
- The full test suite was not run. The 5.18.109 changes were sketched in scratch copies, not built.
