# Part FW draft 2 — review 2 (18 Dec), two lenses, verbatim

## lens: code — 10 findings

### review 1 fixes
- C1: yes — §FW.3.3 now specifies every piece: load() keeps 'withheld', resolve() skips it, the key readers stay by kind, withheldNameKeys() is new, the split drops from hardware and accessories before the switch return, the feed drops from all lists, and ai_tools is covered. §FW.3.8 adds tests through getProducts→split, test_shop_part1's photo exemption, a load→accessory weakened copy, and QB QF12/QF16/Q08. A sketch of exactly this passes test_shop_part1 48/0 with only the exemption changed, and withholds in split (off, fees on, both on), in the Uganda feed and in the shop. South Sudan's lists are unchanged.
- C2: partly — Fixed: one sentence true under both layouts, --restore not gated on the switches, the switch order before a rollback, and QD14's reason corrected (5.18.108's catalogue quotes Support Charges monthly). Not fixed: the rollback statement and §FW.6 still omit that the public feed (the website's kit cards) and the tools API carry Support Charges again (A9).
- C3: yes — The effective tail text (never an empty needle) and a full-block flag replace the TEXT-anywhere rule, with the two cases review 1 asked for. The flag can be derived exactly where the worker already tests it: $quoteBlock !== null && !== COLLEAGUE_LINE && is_array($this->qfOpts) (AiReplyWorker.php:1004), reset per event at :218. Build note: ConnectionQuote::text() is private, so a public resolver is needed. web_chat never calls KitTaxNote (A10).
- C4: partly — The mechanism (declared replacements, then cases=12 same=12; QG proves the FEES and QUOTATION texts) answers C4. But 'each asserted to occur exactly once' is wrong per prompt: the sentence is in 2 of the 12 (measured). The cases must be declared (A1).
- C5: yes — MQF1/MQF3 are kept against a test-only monthly-fee fixture, and MQF49 is retired with FEE_NOTE. But §FW.3.3 removes the prompt's generic monthly wording while the month code stays, which is a new inconsistency (A2).
- C6: yes — N-FW5 compares the kept pre-11 Dec values by sha256 against 0c7bae58753c (old TEXT, 79 bytes) and afa4b4c70f61 (DEFAULT_TAX_LINE, 92 bytes). I recomputed both from 3767406. The legacy list matches git history (e076632, 65b1ace).
- C7: partly — Step 5 uses --refresh-seeded --only with --dry-run first. FEE_REGULATORY's route is left unstated. --only inserts it only if it is in knowledge_seed.json, and otherwise refuses with exit 2 (A5).
- C8: partly — ai_tools.php gets the split. But the whole split also moves the Regulatory Fee out of hardware under quote_fees_enabled, which changes the API shape (A6). The staff readers C8 named (import-from-ucrm, price_check, and the preflight) are still not mentioned. import-from-ucrm can put Support Charges on the plugin's Hardware screen, which the KYC form offers (A7).
- O5: partly — The code side is complete, as for C1, and the tests go through getProducts→split and the whole feed. FW-CA1 does not say what rows it runs on (no new GET), what controls it uses (5.18.108's p<id> renaming defeats a name-based withhold), or how the feed's 10-minute cache affects it (A8).

### A1 (minor) — §FW.3.9 (A10/R16, the declared sentence replacements)
- claim: A10/R16 take 5.18.108's prompt and apply every part's declared sentence replacements, 'each asserted to occur exactly once', with Part FW's at DishNetAiBrain.php:1100, then require cases=12 same=12.
- truth: PERSONA_PHP builds twelve prompts plus a control (scripts/deploy-5.18.108.sh:2364-2395), not one. I measured promptPreview at 3767406 with PERSONA_PHP's twelve contexts, ai_sales_on_all_numbers both 0 and 1. 'a regulatory or UCC charge, a delivery fee' occurs once in sales and once in sales_identified, and zero times in support, account, web, email, the six owner cases and the control. 'Exactly once' per prompt fails on ten of the twelve. 'Exactly once' over all twelve, or 'at most once', does not pin where the sentence is.
- why: Built literally per prompt, the check refuses a correct release (NO-GO at A10). Loosened to 'at most once', it passes even if the sentence moved or was never replaced, which is the weakness C4 was meant to remove.
- fix: Each replacement declares the cases it must occur in, exactly once in each (Part FW: sales and sales_identified), and zero occurrences in every other case and the control. The replacement is applied in the base root's PERSONA_PHP run, before the HMAC. Then cases=12 same=12.
- evidence: scripts/deploy-5.18.108.sh:2364-2395 (PERSONA_PHP cases), :1606, :13085, :15181. Probe scratchpad fw-review2/lensA/probes/persona_count.php on rel/: sales 1, sales_identified 1, every other case 0, for both settings of ai_sales_on_all_numbers. R/lib/DishNetAiBrain.php:1099-1101.

### A2 (minor) — §FW.3.3 ('every hard-coded Support Charges text goes') vs §FW.3.4 ('the month code stays covered')
- claim: §FW.3.3 removes 'the FEES list's monthly line and the money rule's monthly sentence'. §FW.3.4 keeps the generic monthly-fee branches of kitFees, renderFull and the guard, tested against a QB fixture with a test-only monthly fee.
- truth: The FEES list's monthly text is generic code, not Support Charges text. DishNetAiBrain.php:1838-1844 prints `$when` by period, and anything not 'month' falls to 'one-time, with each kit'. FEES_MONEY_RULE (:73-75) is likewise generic. load() still accepts period 'month' (ShopCatalogue.php:53-58). kitFees adds it to month_sum (ConnectionQuote.php:353), renderFull prints it 'per month' (:299), and the guard permits (plan+Mf)×m (AiReplyWorker.php:1283, :1293-1296). Its F sums take only 'once' fees.
- why: With the prompt's month branches removed and month support kept everywhere else, any monthly fee is described to the model as one-time and as belonging in the total to get connected. That includes the design's own test fixture and any later catalogue fee. renderFull and the guard treat it as monthly, so a total the model sums by the prompt is blocked by the guard. The spec contradicts itself, and the QG monthly pins (QF30's 'every month' line) have no stated direction.
- fix: Choose one. (a) Keep the prompt's generic monthly branches, which name no product, and drop them from the 'hard-coded Support Charges text' list. Test them with the same test-only monthly fixture as MQF1/MQF3. (b) Make load() refuse period 'month', remove the month code everywhere, and retire MQF1/MQF3 with the reason. Option (a) is the smaller change.
- evidence: R/lib/DishNetAiBrain.php:73-75, :1835-1846. R/lib/ShopCatalogue.php:53-58. R/lib/ConnectionQuote.php:211-217, :299, :353. R/workers/AiReplyWorker.php:1277-1297. research-18dec.md I19 (names exactly these generic texts).

### A3 (minor) — §FW.3.6 ('Plan prices… settles the plan-price question')
- claim: RULE_NEVER_CALCULATE_TAX now says the listed prices are inclusive, 'which settles the plan-price question the research raised (Research I18, M17)'.
- truth: The prompt's own hard-coded TAX rule is unchanged by the design. In the sales channel, on every non-quotation turn, it still says: 'Never assume the prices you hold are tax-inclusive, and never assume they are tax-exclusive … If a tax line is not in your data, give the total as the sum of the listed prices and say plainly that the quotation confirms the tax treatment.' Measured: the sentence is in the sales and sales_identified prompts. test_total_to_get_connected.php:63-66 pins it. The PRICES fact (the FW sentence) covers kits only.
- why: For a plan, installation or accessory price, the model is told by the Knowledge Base to 'say so when asked' that prices are inclusive. The absolute channel rule tells it never to assume that and to defer to the quotation. Research I18's risk ('For plan prices the model will say the quotation confirms the tax treatment') stands, and the design records it as settled.
- fix: Choose one. (a) On Uganda only, so South Sudan's prompt stays byte for byte, reword the rule's second half to defer to a stated fact in PRICES or approved knowledge. Re-point test_total_to_get_connected:63-66 for Uganda, and add the replacement to A10/R16's declared list (sales and sales_identified, per A1). (b) Withdraw 'settles' and record plan-price hedging as a known limit in §FW.6.
- evidence: R/lib/DishNetAiBrain.php:1105-1115 (sales channelRules, the non-offer branch). R/tests/test_total_to_get_connected.php:63-66. Probe persona_count.php with NEEDLE='say plainly that the quotation confirms the tax treatment': sales 1, sales_identified 1. research-18dec.md I18, M17.

### A4 (minor) — §FW.3.6 (TBC_REGULATORY title vs the new FEE_REGULATORY fact)
- claim: TBC_REGULATORY's title becomes 'licensing or legality questions, and who sets the Regulatory Fee or why — not its amount…', and a new fact FEE_REGULATORY answers 'What is the Regulatory Fee'.
- truth: A tbc row silences its whole topic. KnowledgeBase::promptBlock tells the model to reply only with HOLDING_LINE and hand over for every tbc title (KnowledgeBase.php:100-103). The codebase records this exact failure: a tbc row beside a fact on the same topic, where the model 'was instructed to answer and to refuse the same question, and took the safer branch' (KnowledgeSeeder.php:15-22). The regression guard written for it, test_knowledge_seed.php:38-49, checks only the public-IP strings, so it cannot see a tbc title naming the Regulatory Fee beside a fact about it.
- why: 'What is this Regulatory Fee for?' reads as both 'what' (the fact) and 'why' (the tbc). If the model takes the safer branch, FEE_REGULATORY, which O12 added so the fee is explained without naming a tax office, is never used. Fee questions become holding lines and hand-overs.
- fix: Keep the fee out of the tbc title, for example 'licensing or legality questions, and which authority regulates Starlink'. The fact then answers what the fee is, and anything about who sets it still matches 'legality/regulator'. In any case, extend test_knowledge_seed's tbc-versus-fact guard to 'regulatory fee' and add a case for it.
- evidence: R/lib/KnowledgeBase.php:81-103. R/lib/KnowledgeSeeder.php:15-22. R/tests/test_knowledge_seed.php:38-49. R/tools/knowledge_seed.json (TBC_REGULATORY kind tbc).

### A5 (minor) — §FW.3.10 step 5 / §FW.3.6 (how FEE_REGULATORY gets into the live table)
- claim: Step 5: the seeded rows through seed_knowledge.php --refresh-seeded --only=…, --dry-run first; the edited rows on the screen; 'and the new FEE_REGULATORY row'. Its route is not stated.
- truth: --only does insert a missing key, but only one present in the installed tools/knowledge_seed.json. --only filters the seed items, and a key the seed lacks is refused with exit 2, 'not in knowledge_seed.json' (seed_knowledge.php:61-65). KnowledgeSeeder::apply then runs INSERT OR IGNORE, counted as 'added', with status defaulting to 'approved' and updated_by 'seed' (KnowledgeSeeder.php:33-58; migration 064). Seeding runs only when someone runs the tool. A row typed on the AI Knowledge Base screen instead is human-written for good, and no later seed correction reaches it (C7's own reason).
- why: Listed apart from the --only run, FEE_REGULATORY reads as typed by hand. That is the error-prone, permanently protected route C7 removed for the other rows. If it is meant for the seed but left out of --only, the dry run never shows it.
- fix: State that FEE_REGULATORY is added to knowledge_seed.json and included in --only=TBC_REGULATORY,TOTAL_TO_GET_CONNECTED,RULE_NEVER_CALCULATE_TAX,FEE_REGULATORY. The dry run must report it as '1 would be added' when N-FW3 says absent. A screen entry is used only if N-FW3 finds a hand-made row already there.
- evidence: R/tools/seed_knowledge.php:55-76. R/lib/KnowledgeSeeder.php:31-80. R/migrations/064_knowledge_base.sql:18-28 (status DEFAULT 'approved').

### A6 (minor) — §FW.3.3 (the tools API, C8)
- claim: The tools API's products call (ai_tools.php:93-95) 'applies the same split on Uganda'.
- truth: The same split does more than withhold. Under quote_fees_enabled it also takes the Regulatory Fee row out of `hardware` and adds a `fees` list of status entries, carrying a price only when the status is ok (FeeProducts.php:78-97). Measured on a sketch with fees on: hardware 'Starlink Standard Kit, Professional Installation'; fees 'Regulatory Fee:ok'. ai_tools.php returns getProducts' shape to ShopBot (ai_tools.php:10-25), and no consumer of it has ever been given `fees`.
- why: After the switch-on, a ShopBot or external client reading `hardware` loses the Regulatory Fee entirely. That is the opposite of FW-D4 (one plainly named line) on that surface, and an unannounced contract change on a machine API.
- fix: Factor the withhold into its own function (for example FeeProducts::withhold(), dropping withheld names from hardware and accessories on Uganda). split(), PublicPriceFeed::build and ai_tools.php's products call each use it, and ai_tools.php does not get the fee move. Otherwise, state the shape change for ShopBot and test it.
- evidence: R/ai_tools.php:10-25, :93-95. R/lib/FeeProducts.php:57-99. Probe scratchpad fw-review2/lensA/probes/withhold.php on sk/ ([fees on] line).

### A7 (minor) — §FW.1 row 3 / §FW.3.3 (readers left unsplit, not named)
- claim: Support Charges is 'withheld everywhere the assistant, the public feed, the shop and the tools API read'. Review 1's C8 also named tools/price_check.php and tools/import-from-ucrm.php, and draft 2 says nothing about them.
- truth: Three staff tools still read getProducts() unsplit: import-from-ucrm.php:53, price_check.php:42 and production-preflight.php:370. import-from-ucrm --import writes every unsplit hardware row it does not already hold into kyc_devices.json as active, with its uCRM product id (:133-163). The KYC form offers any active non-fiber row (UcrmQuoteLinks::offeredKit, :108-111), priced through that link. This applies whenever the uCRM catalogue's direct mode is off (UcrmCatalogue.php:8-10). 'Keep off the forms' (ucrm_cat_hidden) is a direct-mode record and does not reach those rows. The preflight prints the row as 'one-time', and price_check lists it as something 'the AI can quote'.
- why: These are staff-only, but import-from-ucrm is a route by which Support Charges reaches a quotation form at 50,000 after FW-D2. The design's step 1 and staff rule do not cover it. The other two print misleading text.
- fix: Name the three as deliberately unsplit staff readers. Then either skip withheld names in import-from-ucrm's hardware import on Uganda, or add to step 1: if the plugin's Hardware screen holds a Support Charges row, set it inactive. FW-G1 should read whether such a row exists.
- evidence: R/tools/import-from-ucrm.php:53, :131-163. R/lib/UcrmQuoteLinks.php:104-111. R/lib/UcrmCatalogue.php:8-10. R/tabs/sales/ucrm_catalogue.php:120-121. R/production-preflight.php:368-393. R/tools/price_check.php:42, :110-121.

### A8 (minor) — §FW.3.9 FW-CA1 (the withhold's after-copy check)
- claim: FW-CA1 checks 'the withheld name in no list of getProducts() → split(), the feed, the shop or the tools API', after the copy, on a copy, through the installed code.
- truth: There are three gaps. (1) 5.18.108's after-copy checks run the installed code on stage A's own uCRM rows, with no new uCRM request, and count every GET (SA-CA1, deploy-5.18.108.sh:7406-7418; Q-CA3, :5646). A literal getProducts() after the copy issues fresh GETs. (2) That pattern replaces each row's name with 'p<id>' (:7408-7409). A name-based withhold cannot be checked that way, so FW-CA1 needs a planted row named exactly as the withheld item (dropped in every list) and a near-miss (kept). (3) prices.php serves public_prices_cache.json verbatim for 10 minutes (:46-50), and keeps serving it while uCRM returns nothing (:63). The served feed can therefore carry Support Charges after the copy even when build() is clean. 5.18.108 named exactly this cache (QD18, QD34; :8284, :8313). The shop re-resolves and is safe (shop.php:65-66).
- why: Following O5's 'through getProducts()' at deploy time breaks the script's GET discipline. Following 5.18.108's renaming pattern makes the check vacuous. Saying nothing about the cache leaves the after-check's 'no withheld name in the feed' untrue of what the website actually reads.
- fix: Specify FW-CA1 as follows. Run the installed DishNetTools mapping, then split, then the feed, the shop and the tools-API path, on stage A's own product rows, with no uCRM request. Keep real names in memory only and never print them. Plant two controls: an exact 'Support Charges' row that must be dropped from every list, and an accessory-named row that must be kept. Name the feed's 10-minute cache and its stale-beats-broken rule in the note, as QD18/QD34 did.
- evidence: scripts/deploy-5.18.108.sh:7406-7418, :5646, :8284, :8313. R/prices.php:46-50, :63. R/shop.php:36-66.

### A9 (minor) — §FW.3.9 rollback, §FW.3.3 last bullet, §FW.6 (what a rollback brings back) — C2 residue
- claim: A rollback to 5.18.108 'says what comes back': the URA/UCC line, 'Support Charges in the assistant's HARDWARE as a one-time item, unless the product has been deleted', and the 'ucc' closings.
- truth: 5.18.108 also publishes the product in the public price feed's `hardware` list. It is neither an accessory nor a plan mirror (PublicPriceFeed.php:70-90; measured at rel/: '[feed ug] hardware: Support Charges, …'). The website renders that list as kit cards (:54-61). The tools API returns it too. Review 1's C2 named 'the feed'. Draft 2 names only the assistant's HARDWARE.
- why: After a rollback, the customer-facing website shows a Support Charges card at 50,000 within 10 minutes. Neither the rollback printout nor §FW.6 warns the owner of it.
- fix: Add 'the public price feed's hardware list (the website's kit cards, up to 10 minutes later) and the tools API' to the rollback's list, to §FW.3.3's last bullet and to §FW.6's known limits.
- evidence: R/lib/PublicPriceFeed.php:54-61, :70-90. R/ai_tools.php:93-95. Probe withhold.php on rel/dishnet-hybrid-sudan. review1.md C2 truth ('and the feed').

### A10 (minor) — §FW.3.2 ('It is true under both layouts … Outside a block, under a bare kit price, it says what the customer will pay besides')
- claim: The FW sentence, as the kit note, tells the customer about the fee under a bare kit price outside a block.
- truth: Only the WhatsApp worker appends the kit note (AiReplyWorker.php:1029-1033 is the only KitTaxNote::apply caller). web_chat.php appends the connection block or WEB_LINE and nothing else (:430-454; no KitTaxNote reference in the file). On the website a bare kit price therefore carries no fee sentence. The fee appears only if the model chooses to list it. Inside the 5.18.107 block, the sentence is printed on both surfaces through connection_quote_tax_line. Under the full layout, renderFull's '✅ All prices are inclusive of all taxes.' sits under a Total that includes the fee, which is true on both surfaces.
- why: The claim, and §FW.3.8's 'plain kit-price reply: the note is appended' cases, describe WhatsApp only. FW-D4's plain fee mention outside a block is absent on the website, and nothing records it.
- fix: Choose one. (a) State in §FW.3.2 and §FW.6 that the website chat appends no kit note, as at 3767406. (b) Apply KitTaxNote in web_chat.php on Uganda after the block, with the full-block flag derived from the web build's layout, and add a test.
- evidence: R/web_chat.php:430-454 (grep KitTaxNote: 0 hits in 517 lines). R/workers/AiReplyWorker.php:1029-1033. R/lib/ConnectionQuote.php:241-255 (render ignores surface), :306-310.

### verified
- Sentences recomputed: TEXT 'All prices are inclusive of all taxes.' 38 bytes, 2811e092abdf. FW sentence 113 bytes, f2c14af15851. FEE_REGULATORY 135 bytes, 3a833bcf82b2. None has a digit, and scanForEscalation is clean on each, on the new wa_answer and on the YES reason. 'regulator' is an escalation word, but \bregulator\b does not match 'Regulatory'.
- Legacy constants at 3767406: TEXT 79 bytes, 0c7bae58753c. DEFAULT_TAX_LINE 92 bytes, afa4b4c70f61. DEFAULT_NOTE 94 bytes, 658ba94de4e8. FEE_NOTE 179 bytes (no UCC). The earlier forms are in e076632 and 65b1ace.
- (1) Withheld kind, every catalogue reader at 3767406. load() (:42, :53-58), resolve() (:175-177), accessoryNameKeys, feeItems, feeNameKeys, slugForName (feed accessories only). ConnectionQuote::build (kits only). NetworkEquipment::starlinkRouters (accessory+Router only). shop_products_sync (accessory only). UcrmQuoteLines:904/1206 (groups a non-accessory as kit, the same as kind 'fee' today, so 'staff forms not changed' holds). webhook whQuoteFees and feeNameKeys. ai_check QF-CK3 (reads the kits' fees from the installed catalogue). Sketch on a copy: test_shop_part1 48/0; split drops in all three switch states; Uganda feed clean; South Sudan unchanged; the shop skips it.
- The split's callers are the worker (:906), web_chat (:385), ai_check, ai_eval, plus ai_tools as proposed. getProducts' 60-second cache holds unsplit rows, so the withhold applies from the copy. The guard's permitted amounts walk the split ctx only (AiReplyWorker.php:1193-1297).
- (2) Full-block flag: the worker places the block only in guardReply (:1010-1012) before KitTaxNote (:1029-1033). The flag is derivable from $quoteBlock/qfOpts, reset per event. No other path appends a block. web_chat.php never calls KitTaxNote.
- (3) The FW sentence under the 5.18.107 block (render() ignores the surface, so the same on the website) and outside it on WhatsApp: true as worded, structurally like the interim ('charged on top of the kit price'). Under the full layout the block prints the fee line and '✅ ' . TEXT under a Total that includes it (renderFull :306-310). True on both surfaces.
- (4) threadText's callers: cron/followup_run.php:130-131 and tools/followup_doctor.php:150-160, both on getMessages() (SELECT *, so direction and role are present). Part S's same-day reminder goes through followup_run's gate (wip draft §F.1). QuoteChase:186-190 and OfferAudience:235-240 scan inbound rows only. Stripping only exact fixed sentences from outbound rows (assistant, agent, staff) leaves every other word, so a staff member's own escalation words are not hidden. I found no new risk.
- (5) PERSONA_PHP uses products [], no turn and the server config. Part FW's only change visible in A10's contexts is the :1100 sentence, in sales and sales_identified only (measured).
- (6) FEE_NOTE readers: KitTaxNote.php:38/48; QG QF30b; QT QF59; mutants MQF49; r108_revert; set_config.php:202-207 (help); SAFETY.md:579. Scripts: qf-wording.php:154 guards with defined(); qf-wording-switch-on.sh and the qf-wording harness (to be retired); deploy-5.18.108.sh:15 (comment only). No runtime reader outside KitTaxNote.
- (7) seed_knowledge --only inserts a missing key that is in the seed file (INSERT OR IGNORE, status defaults to approved) and refuses one that is not. The new TOTAL answer is 595 characters (limit 600 or 1000), the wa_answer 258 (limit 300). The pinned phrases 'never folded into the total' and 'a levy or any statutory figure' are present.
- fw-wording.sh's one-call write is feasible: PluginConfig::saveOverrides takes several keys and mirrors them into the store row (PluginConfig.php:308-348).

### unchecked
- Live values: the three settings, the Knowledge Base rows, kyc_devices.json (whether a Support Charges row exists), whether the uCRM catalogue's direct mode is on, and the kept pre-11 Dec values.
- Parts H, S, N, L, E, V/U and XT are not built, so their declared prompt replacements and their interaction with FW-CA1 could not be checked. Part U is off by default and does not reach PERSONA_PHP's contexts (read from the draft only).
- What the model actually does with the contradictory TAX instructions (A3) or with the tbc/fact overlap (A4). No model call was made.
- Who calls ai_tools.php?tool=products on Uganda, if anyone.
- The full test suite was not run. Only test_shop_part1 was run on the sketch (48/0), plus probes of split, the feed, shop resolve and persona prompt counts.
- All probes ran on PHP 8.3.6; production runs 8.1.
- Whether uCRM's own quotation screen hides archived products, and uCRM API behaviour in general.
- The website (dishnet-web-uganda): how it renders the feed today, beyond PublicPriceFeed's own comment.

## lens: owner — 11 findings

### review 1 fixes
- O1: partly — The owner is now quoted in full, and the exact words became FW-O7, to be confirmed before any bytes are pinned. The header still asserts a stronger reading of the declined part ('make the fee confusing'), and FW-O7 neither states what was declined nor asks about the reading (B10).
- O2: partly — The 'paid on top' sentence is true under both layouts, --restore is not gated on the switches, DEFAULT_TAX_LINE becomes that sentence and the rollback prints no restore: the wording half is fixed. The new fault section misstates the fault switch-off. With quote_fees_enabled still on, every quotation is refused ('full_off') and handed to a colleague; the live block does not return (B1).
- O3: partly — Added: a known-limits section, the staff rule, step 2 gated on N-FW2, N-FW2's question covering the switch-on, and N-FW6. Not delivered: any channel by which staff see the rule (B7), and a count after the switch-on. N-FW6's 30-day rerun after step 2 cannot measure the rule (B6).
- O4: yes — The header names H, S, N, L, E, V/U and XT. A10/R16 use declared replacements with same=12, and FEES/QUOTATION are proved by QG. The guard change comes after Part H's permittedPrices. Part S's reminders appear in §FW.3.5 and FW-O2. The after-only prints each part's steps.
- O5: yes — load() keeps 'withheld'. resolve() skips it, and the key readers exclude it. split drops it from both hardware and accessories, the feed from all its lists, and the tools API too. Tests go through getProducts() → split() and the whole feed, with a weakened copy for load(). Checked against ShopCatalogue/DishNetTools/PublicPriceFeed at 3767406.
- O6: yes — The 'paid on top of the kit price' variant is the proposed sentence: 113 bytes, f2c14af15851, no digit, scan clean (measured). URA leaves the assistant's words in the first session after the deploy.
- O7: partly — The forms act, the standard-record fee line and the template paste are now 'now' acts. The KB rows go right after the copy, by the seeder. Step 7 checks the settings' prefix and N-FW3. Still missing: step 3's check (pdf_template_doctor) cannot see clause 2, and the paste is not given as an exact Twig line (B5).
- O8: yes — 314 is restated as a first-match count. N-FW5 re-scans 30 days of closings and compares the kept pre-11 Dec values by sha256. FW-O2 waits for that number.
- O9: partly — Both stop rules now send any non-zero count to the owner, and N-FW2's question covers the sentence, the fact, the records and the switch-on. A NOT READ, partial or zero-denominator reading still passes in silence, and N-FW1's object is undefined (B6).
- O10: yes — The rollback says Support Charges returns to HARDWARE unless the product is deleted (correct: 5.18.108's getProducts skips no archived product). 'Archive' is offered in FW-O4, and the staff rule exists. Its delivery is B7.
- O11: yes — The full texts are given. wa_answer keeps 'Then [plan] at [price] per month.', the rule treats a stated inclusive price as a fact, and the pinned phrases are kept. Plan prices are settled as inclusive rather than left open, which matches the owner's 27 Sep words in QuoteTaxLine.php:5-8. The new 'not a tax' clause is a separate problem (B4).
- O12: partly — FEE_REGULATORY is added and put to the owner in FW-O7, and the TBC title is narrowed. Its last sentence, 'Its amount is in our price list', is untrue for every price list a customer can see (B3).
- O13: partly — The risk is recognised, but the chosen order, XT's steps before the next follow-up run, cannot happen. The after-only that prints the steps cannot PASS until the follow-up jobs have run after the copy (ME-CA1). It is safe today only because no client is tagged (docs/78:804) (B2).

### B1 (major) — §FW.3.10 'A fault, a switch-off, a rollback' (docs/80:413-416); §FW.3.9 rehearsal ('a fault switch-off')
- claim: "A fault in the full block: switch connection_quote_full_enabled off alone. The live block returns, and the FW sentence is true under it. Nothing is restored." It also says this section replaces docs/77's remedy.
- truth: With quote_fees_enabled still on and the full layout off, ConnectionQuote::build() refuses every quotation with fee code 'full_off' (R/lib/ConnectionQuote.php:155). Measured on a copy of 3767406 with a Uganda config: {"ok":false,"fee":"full_off"}. The live block does not come back. On WhatsApp the worker keeps the offer on a fee refusal (R/workers/AiReplyWorker.php:2504-2513). At reply time it puts COLLEAGUE_LINE ('A colleague will send you the full quotation shortly.') in place of the block and escalates the turn (:2555-2578). It also sends staff a daily alert: '…customers asking the price are handed to a person — check the fee products in uCRM' (:2587-2595). On the website every price question gets WEB_LINE and an escalation (R/web_chat.php:402, :443-450). docs/77, which this section replaces, described this correctly: 'The assistant's quotation then goes to a colleague with a hand-over on each offer' (docs/77:2550-2553). The live block returns only when quote_fees_enabled goes off as well.
- why: This is the owner's fault procedure. Following it, the owner expects customers to see the old block. In fact every price enquiry on WhatsApp becomes a hand-over to staff, and every website enquiry is sent to WhatsApp, for as long as the fault lasts. Staff also get an alert that blames the uCRM fee products, which is wrong for a deliberate switch-off. The rehearsal's 'fault switch-off' scenario would be written against the wrong expected state. The owner also loses the real choice docs/77 offered: full off alone (hand-overs, FEES list kept) or both off (old block, fee left out of its totals, sentence says 'paid on top').
- fix: Restate the fault case. Full off alone: every connection quotation goes to a colleague on WhatsApp and to WhatsApp from the website, and staff get the daily fee-refusal alert. Both off, full first: the old block returns under the FW sentence. Say which the owner should choose and when. Say that the alert's wording does not fit a deliberate switch-off; a reworded alert would be an option. Set the rehearsal's fault switch-off expectation to match.
- evidence: git show 3767406:dishnet-hybrid-sudan/lib/ConnectionQuote.php:152-155; workers/AiReplyWorker.php:2504-2513, :2555-2578, :2587-2595; web_chat.php:395-405, :438-451. Probe: scratchpad fw-review2/lensB/probe/p1.php gives {"ok":false,"fee":"full_off","reason":"fee products are enabled; the full layout is off"}. docs/77:2550-2553 against docs/80:414-416.

### B2 (minor) — §FW.3.5 'With Part XT' (docs/80:243-246); §FW.3.10 step 6 (:398); review 1 O13
- claim: The release puts Part XT's steps 'in the same session as the copy, before the next follow-up run, so that a revived follow-up never reaches a tagged client.'
- truth: That order cannot happen. The deploy prints the owner's steps only after a PASSED --after-only (§FW.3.9). The inherited --after-only cannot PASS until all four follow-up jobs (followup_close, _scan, _run, _send) have started and returned after the copy: ME-CA1 reads NOT YET until then (scripts/deploy-5.18.108.sh:556-561, :8317-8345). So at least one follow-up run with FW-O2's strip, which is in force from the copy, always comes before XT's steps. The risk is nil today only because no client carries the tag (docs/78:804, the owner, 18 Dec).
- why: The mitigation for O13 is impossible as written. A builder cannot meet it, and a tag added between now and the deploy would reopen O13's window without anyone noticing.
- fix: Replace 'before the next follow-up run' with a precondition that can be checked. Stage A (FW-G1, or XT's) reads how many clients carry tag id 19. If any do, the deploy waits until their numbers are on Part X's list (XT-O12). Alternatively, record that no client is tagged and make that the condition. Mark O13 as resolved that way.
- evidence: scripts/deploy-5.18.108.sh:556-561 (the --after-only waits for ME-CA1) and :8317-8345 (ME-CA1 needs each follow-up job's last_run later than COPY_AT); docs/80:246, :398; docs/78:804, :721-737 (XT.4.14).

### B3 (minor) — §FW.3.6 FEE_REGULATORY (docs/80:280-283); FW-O7 (:446)
- claim: The new fact reads: 'The Regulatory Fee is a one-time registration fee for each Starlink kit, paid on top of the kit price. Its amount is in our price list.'
- truth: No price list the customer can see shows the Regulatory Fee:
- the website's kit cards keep only names matching /kit|package/ (dishnet-web-uganda/site/assets/js/prices.js:193, :259);
- the shop skips 'fee' items (R/lib/ShopCatalogue.php:175-177);
- the website's 'Total today' leaves the fee out (FW-O6, Research I37).
The amount appears only in the JSON feed and in the assistant's own data (HARDWARE, or FEES).
- why: The model repeats a stated fact, so it will send customers to a 'price list' that does not show the fee, instead of giving the amount it holds. That points away from the figure, which is the blurring that FW-D3 declined.
- fix: End the fact with something true wherever it is repeated. Drop the second sentence. Or replace it with an instruction to the model that is not a customer sentence: quote its amount exactly from the live catalogue. Put the revised text to the owner in FW-O7, with a new sha256.
- evidence: dishnet-web-uganda/site/assets/js/prices.js:188-193, :259; git show 3767406:dishnet-hybrid-sudan/lib/ShopCatalogue.php:175-177; research-18dec.md I25, I37; docs/80:282-283, :446.

### B4 (minor) — §FW.3.6 RULE_NEVER_CALCULATE_TAX (docs/80:274-279); §FW.4
- claim: The reworded rule adds: 'Our listed prices are inclusive of all taxes; say so when asked. The one-time Regulatory Fee is not a tax: it is its own line…'
- truth: 'The Regulatory Fee is not a tax' is a new factual claim. None of FW-D1–FW-D4 decides it, it is not among FW-O7's three sentences, and the research did not establish it. The owner's own 27 Sep words grouped the 'UCC registration fees' with 'all the taxes' (R/lib/KitTaxNote.php:5-8). The interim the owner approved on 11 Dec calls it 'the kit's registration fee' and says nothing about whether it is a tax. The sentence is there to reconcile 'inclusive of all taxes' with 'fee on top', which is exactly the point the owner should see.
- why: The assistant would tell customers who ask that the fee is not a tax. That is a classification of a regulator's charge that nobody verified and the owner never stated, and it is decided outside the open questions.
- fix: Drop 'is not a tax:'. 'The one-time Regulatory Fee is its own line, at the price in the live catalogue' keeps the rule's purpose. Otherwise, add the sentence to FW-O7 for the owner to confirm.
- evidence: docs/80:277; owner-decisions.md (FW-D1–FW-D4); git show 3767406:dishnet-hybrid-sudan/lib/KitTaxNote.php:5-8; docs/77 §QF.11 QF-O12 (the interim's wording).

### B5 (minor) — §FW.3.10 step 3 (docs/80:389-391)
- claim: Paste 'All prices are inclusive of all taxes.' into uCRM's template clause 2, in place of the URA/UCC sentence and 'Nothing is added on top.'. Then check it with tools/pdf_template_doctor.php on a staff-only test quotation.
- truth: Two problems.

First, clause 2 is a Twig conditional: `{% if totals.taxes|length > 0 %}VAT is itemised in the totals on page 1.{% else %}All prices include all taxes — URA taxes and UCC charges are already in them. Nothing is added on top.{% endif %}` (R/ucrm_pdf_templates/quotation_uganda/template.html.twig:273). The step gives no exact before/after text, so a hand edit can drop the VAT branch or break the Twig.

Second, pdf_template_doctor does not read clause 2. In the PDF it checks only for Sudan markers and the words 'Uganda', 'UGX' and 'TIN' (tools/pdf_template_doctor.php:233-247). It prints none of the text, and it deletes the PDF unless --keep is given (:228, :248). It also needs a quotation:
- without --quote it reads the newest one, a customer's (:152-166);
- making a new test quotation fires quote.add, which WhatsApps the client (docs/77 §QF.16 step 7);
- no staff-only test client is named;
- whether uCRM re-renders an existing quotation with the new template is UNVERIFIED.
- why: A broken template stops every quotation PDF. A wrong paste can also pass unnoticed, because the named check would report 'ok' either way. Review 1's O7 check, 'shows the new clause 2', is not delivered.
- fix: Give the exact whole Twig line to copy (the repository's 5.18.109 clause 2), with the VAT branch kept. Make the check `--quote <id> --keep`, with the owner reading clause 2 in the kept file. Or add a clause-2 line to the doctor, or to a reading: the PDF text contains 'inclusive of all taxes' and neither 'URA' nor 'UCC'. Name the quotation to use: an existing one, or a quotation for XT's staff-only test client (docs/78 §XT.6.2). State that re-rendering is UNVERIFIED.
- evidence: git show 3767406:dishnet-hybrid-sudan/ucrm_pdf_templates/quotation_uganda/template.html.twig:273; tools/pdf_template_doctor.php:142-166, :224-248; docs/77 §QF.16 step 7; docs/80:389-391.

### B6 (minor) — §FW.5 N-FW1, N-FW2, N-FW6 (docs/80:451-473); review 1 O9
- claim: N-FW1: 'Any count above zero goes back to the owner before the build.' N-FW2: 'Any kit invoice without the fee goes to the owner.' N-FW6 runs 'again after step 2' over 'the last 30 days'.
- truth: The stop rules fire only on a positive count.
- N-FW1's reader has already failed once: uCRM's surcharge list 'answered something that is not a list' (docs/07, 18 Dec). N-QF13's per-service part covers only Residential and Lite.
- If N-FW1 reads nothing or part of the services, or N-FW2 finds no kit invoice (for example, kit sales invoiced under labels the kit test misses), both rules pass in silence. That is the zero-over-zero case the project's credible-evidence rule calls INDETERMINATE.
- 'A recurring Support Charges item' names no uCRM object.
- N-FW2 also bears on a text that is live now: the interim says 'charged on top of the kit price' (since 11 Dec). A contradicting result is therefore a live question, not only a question before the build.
- A 30-day N-FW6 run after step 2 mostly counts quotations from before step 2. Nothing counts after the switch-on, which is when 'two totals' begins.
- why: The build, and the customer-facing sentences, could go ahead on a reading that could not see anything. A finding that makes today's live sentence untrue would also wait for the build.
- fix: Each reading prints its denominator: services read of services billing, and kit invoices found. NOT READ, PARTIAL or a zero denominator stops the build as a non-zero count does. Define N-FW1's objects:
- service surcharges on every plan's billing services;
- invoice items labelled like Support Charges over a stated window.
Say that a contradicting N-FW2 goes to the owner at once, because the interim live today makes the same claim. Give N-FW6 a --since window that starts at step 2, and run it again after the switch-on.
- evidence: docs/07-change-control.md:17842-17846 (N-QF13: surcharge list NOT READ); scripts/part-e-readings.php:1475-1556 (per-service part limited to $qfResPlans; NOT READ handling); CLAUDE.md 'Credible evidence'; docs/80:452-473.

### B7 (minor) — §FW.3.3 (docs/80:183-184); §FW.3.10 step 2 (:385-388); §FW.6 known limits; review 1 O3
- claim: 'Staff also get a rule: never put Support Charges on a quotation'. Every kit quotation carries the Regulatory Fee line. The known limits say 'The staff rule and N-FW6 cover this'.
- truth: The design names no way for staff to receive the rule. There is no line on the uCRM catalogue screen or the forms (both byte-identical since 5.18.103), no training card (tabs/help/training.php), and no wording in an alert. Review 1's O3 fix asked for the rule 'on the forms screen too'. The only check is N-FW6, and by B6 its window does not measure the rule.
- why: Two of the known limits, the understated Total and the two totals for one sale, rest entirely on a rule no member of staff is shown.
- fix: Name the channel. Options: a staff-only note on the uCRM catalogue screen or the training card, both cheap and outside the forms' frozen code, or the owner's own instruction to staff, recorded as such. Say what happens when N-FW6 shows the rule is not followed.
- evidence: docs/80:183-184, :385-388, :489-494; review1.md O3 fix; git show 3767406:dishnet-hybrid-sudan/tabs/help/training.php:321-323.

### B8 (minor) — §FW.3.3 (coverage of FW-D2); §FW.5
- claim: Support Charges is withheld 'everywhere the assistant, the public feed, the shop and the tools API read'. The staff forms are handled by 'Keep off the forms'.
- truth: The retailer and KYC hardware list is a separate copy: kyc_devices.json. tools/import-from-ucrm.php fills it from the unsplit getProducts() hardware, which includes Support Charges (:52-55). The retailer app serves every active row of it (R/api/index.php:197-206). Review 1 listed it as unchecked, and draft 2 neither withholds it nor reads it.
- why: If an import put a Support Charges row there, retailers can still offer it on the app or KYC path, against FW-D2 ('no Support Charges anywhere quoted'), and nothing in the design would show it.
- fix: Add a reading flag: is there an active kyc_devices row named like Support Charges, yes or no. If yes, the owner deactivates it on the Hardware screen. Make import-from-ucrm skip withheld names.
- evidence: git show 3767406:dishnet-hybrid-sudan/tools/import-from-ucrm.php:1-55; api/index.php:197-206; tabs/sales/hardware.php:21; review1.md lens code 'unchecked' (kyc_devices.json).

### B9 (minor) — §FW.3.3 (docs/80:181); §FW.5 (:474)
- claim: 'The tools API's products call applies the same split on Uganda (C8)', and so 'no reading is needed'.
- truth: FeeProducts::split under quote_fees_enabled moves every fee row out of `hardware` and into a new `fees` list of entries (R/lib/FeeProducts.php:78-99). Applied as a whole to ai_tools.php?tool=products (R/ai_tools.php:93-95), it removes the Regulatory Fee from the `hardware` that ShopBot reads, from the switch-on onwards. C8's own fix offered 'or just the withhold', and the reading of whether ShopBot is used on Uganda was dropped.
- why: If any external client reads this endpoint, it would quote a total to get connected without the 437,036 fee after the switch-on. That is the understatement this Part exists to remove.
- fix: Apply only the withhold (drop withheld names from every list) in ai_tools.php, not the fee split. Or keep the reading (is ai_tools_token set; recent ai_tools calls) and decide from it.
- evidence: git show 3767406:dishnet-hybrid-sudan/lib/FeeProducts.php:78-99; ai_tools.php:9-25, :93-95; review1.md C8 fix; docs/80:181, :474.

### B10 (minor) — Header 'Asked for' (docs/80:20-22); FW-D3 (:428); FW-O7 (:446); review 1 O1
- claim: 'The owner also asked for wording that would make the fee confusing; that part was declined.'
- truth: The source records only 'make is simple wording try to not metioned clearly' and the designer's reading that it 'blurs the fee' (owner-decisions.md:13-16). The owner was never asked which he meant. Review 1 O1 noted he may have meant 'do not name UCC and URA clearly'. 'Make the fee confusing' is stronger than the source. FW-O7 asks the owner to confirm the bytes, but does not say what was declined and does not ask about the reading.
- why: The design record attributes to the owner a request to confuse customers that he may not have made. The proposed wording satisfies both readings, so nothing is gained by asserting the harsher one.
- fix: Quote neutrally, for example: 'the owner also asked that it not be spelled out ("try to not metioned clearly"); the wording names no tax office and still names the fee'. In FW-O7, state the two readings and that the fee stays named either way, and ask the owner to confirm.
- evidence: wip/design-fee-wording/owner-decisions.md:13-16; docs/80:20-22, :428, :446; review1.md O1 'why'.

### B11 (minor) — §FW.6 known limits (docs/80:488-498); §FW.3.6 TOTAL_TO_GET_CONNECTED; §FW.3.10 steps 5 and 8
- claim: The known limits list the staff quotation without the fee, 'two totals for one sale' after the switch-on (staff against AI), messages already sent, the rollback and the website.
- truth: From step 5 (the Knowledge Base, first session after the deploy) until a switch-on with no date, the assistant itself gives two 'TOTAL TO GET CONNECTED' figures. The live block's total leaves the fee out (R/lib/ConnectionQuote.php:221, :246). The model's own list, used whenever the block is not offered (another number, a Part K live quotation, a non-fee refusal), is now told to include 'the one-time Regulatory Fee' in the TOTAL. The rewritten row (§FW.3.6) and wa_answer say so. The two differ by 437,036 under the same label. Part of this exists today, but the design makes it explicit and does not record it.
- why: A customer can get two different totals to get connected from the assistant in one conversation. The switch-on that ends this waits on N-FW1, N-FW2 and the owner's choice.
- fix: Add it to §FW.6, with its end condition (the switch-on). In FW-O3 or the switch-on step, say that this period should be short once the readings allow.
- evidence: git show 3767406:dishnet-hybrid-sudan/lib/ConnectionQuote.php:221-223, :246-248; lib/DishNetAiBrain.php:1084-1090 (the non-offer list rule); docs/80:256-268 (the new TOTAL texts), :488-498.

### verified
- The FW-O7 and KB texts, measured on 3767406's EmailReplyPolicy::scanForEscalation:
- TEXT: 38 bytes, sha 2811e092abdf;
- FW sentence: 113 bytes, f2c14af15851;
- FEE_REGULATORY: 135 bytes, 3a833bcf82b2;
- the new RULE, TOTAL and wa_answer texts.
None has a digit, and none escalates. The pinned phrases 'never folded into the total' and 'a levy or any statutory figure' are present.
- Fault state, measured on an extracted copy with a Uganda config: quote_fees_enabled=1 with connection_quote_full_enabled=0 makes ConnectionQuote::build return fee 'full_off'. The worker keeps the offer and ends the turn with COLLEAGUE_LINE plus a hand-over (and the daily alert). The website ends it with WEB_LINE.
- Stage reading, WhatsApp summary of a uCRM quote. Before the deploy: the URA/UCC TEXT. After the copy, switches on or off: 'All prices are inclusive of all taxes.' After a rollback: URA/UCC again. With switches on, a hand-added Support Charges line counts in One-time, because support-charges is no longer a fee key. 'then' is the active plan price (webhook.php:3029-3158).
- Stage reading, uCRM PDF: unchanged until the owner pastes clause 2, and it stays new after a rollback. Clause 2 is a Twig if/else with a VAT branch (template.html.twig:273).
- Stage reading, live block, before fw-wording.sh: the 5.18.107 totals without the fee, under the interim (URA) tail. After fw-wording.sh: the FW sentence as the tail, true because it says the fee is paid on top, though it gives no amount. KitTaxNote holds the note back by stripos of the identical key (KitTaxNote.php:94), so this holds after a rollback to 5.18.108 too.
- After the switch-on, 'paid on top of the kit price' is still accurate. renderFull prints the fee as its own line, and One-time = kit + install + fee + mount (ConnectionQuote.php:214, :297). Under the proposed full-block flag the note never sits beside that block. In free replies it correctly says what is paid besides the kit price.
- FW-D1 is met: the old block's Monthly is the plan price (:247), the full layout's is plan + month_sum = plan with no monthly fee (:215), and the summary's 'then' is the active plan price. FW-D4 is met after the switch-on. FW-D3: no new text names a tax office; URA remains only in the KB EFRIS row and UCC in the Privacy policy, both under FW-O5; a rollback brings the URA/UCC TEXT back, which is stated.
- Where customers can see prices: the website kit cards show only /kit|package/ names (prices.js:193, :259), and the shop skips 'fee' items (ShopCatalogue.php:175-177). So the Regulatory Fee amount is not on any customer-visible price list.
- pdf_template_doctor checks only Sudan markers and Uganda/UGX/TIN in the PDF, prints no text, and reads the newest quotation by default (tools/pdf_template_doctor.php:142-166, :224-248).
- The 5.18.108 deploy's ME-CA1 requires all four follow-up jobs to have run after the copy before an --after-only can PASS (deploy-5.18.108.sh:556-561, :8317-8345). docs/78:804 records that no client carries the tag yet (18 Dec).
- Readings feasibility:
- part-e-readings' uCRM path allow-list already includes surcharges, clients/services/{id}/service-surcharges, invoices and quotes (:59);
- N-QF13's per-service surcharge part covers only Residential and Lite (:1500-1556);
- N-FW3 (seeded/edited flags), N-FW4 (N-QF6) and N-FW5 (book reads plus the kept file's sha) are buildable read-only.
- FeeProducts::split under quote_fees_enabled moves fee rows from hardware into a 'fees' list (FeeProducts.php:78-99). ai_tools.php returns getProducts() unsplit today (:93-95).
- The retailer app serves active kyc_devices.json rows (api/index.php:197-206). import-from-ucrm.php fills that file from the unsplit getProducts hardware.
- 'Keep off the forms' is offered only for products listed under 'Hardware offered' (tabs/sales/ucrm_catalogue.php:146-151). A product the forms already refuse needs no act.
- Part U and Part N are behind switches that are off by default ('Off, the prompt is byte for byte today's', wip draft §Z.2.2). So A10's replacement method with same=12 is not broken by them while they stay off.

### unchecked
- Live values: the three settings, the KB rows (seeded or edited), uCRM's current clause 2 (whether 'Nothing is added on top.' is already gone), and the kept pre-11 Dec values.
- Whether uCRM 4.5.33 re-renders an existing quotation's PDF with the current template. This decides whether step 3 can be checked without a new quotation.
- N-QF13's per-service surcharge result of 18 Dec: docs/07 records only the definitions list as NOT READ, and the log is not in the repository.
- Whether kit sales are invoiced in uCRM under labels a kit test would match (N-FW2's denominator), and whether invoice items expose productId.
- Whether ShopBot or any other client calls ai_tools.php?tool=products on Uganda. Whether kyc_devices.json holds an active Support Charges row, and whether the retailer app is used there.
- What the model actually writes with the new KB rows (for example 'is the Regulatory Fee a tax?' or 'where is the price list?'). No model call was made.
- Whether the other 5.18.109 parts (H, S, L, E, V) declare prompt changes that apply while their switches are off. That is outside this lens.
- Production runs PHP 8.1; the probes ran on the local PHP 8.3 against copies of 3767406.
