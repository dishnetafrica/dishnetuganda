# Part FW readings — research (19 Dec), two read-only researchers, verbatim

# ucrm side

## summary

Read-only research on the uCRM side for N-FW1, N-FW2, N-FW6 and FW-G1's tag count. Nothing in the repository was changed. The only scratch files are under /tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/fw-readings-research/ucrm-side/ (an extracted CrmApiClient.php and webhook.php, and t/run.php, which measures pages()).

Main findings:
(1) Every uCRM read goes through CrmApiClient at {ucrmLocalUrl}/api/v2.1. A transport error or an HTTP status of 400 or more gives null. JSON `[]` and `{}` decode alike. Any other 2xx body that is not a JSON array, an empty body included, comes back as ['raw'=>…]. lastError is never cleared after a success.
(2) pages() at part-e-readings.php:85 returns rows=null with "not a list on page 1" in four cases: `[]`, `{}`, a raw body and any JSON object (measured on synthetic answers). After a page that is exactly the page size, an empty next page gives complete rows that are still flagged PARTIAL (exit 3).
(3) The only recorded "not a list" is N-QF13's surcharge list on 18 Dec (docs/07:17842-17846). It came on page 1 with a 2xx, and is consistent with an empty list (§QF.16's surcharge was never created). It is equally consistent with `{}`, a non-JSON body or a JSON object. No log, fixture or harness in the repo shows uCRM's answer to `surcharges` or `service-surcharges`.
(4) Invoices: `invoices?createdDateFrom=Y-m-d&limit=100&offset=` worked on 11 Dec (N-QF10). The repo keeps one verbatim live Uganda invoice (#1). Its item has type "product", productId 1 (the Starlink Mini Kit), label, price, quantity, total, unit, tax1-3Id and discountTotal. serviceId on service lines is inferred from N-QF10's per-service results. serviceSurchargeId and the item types for service or surcharge lines are UNVERIFIED. Invoice status codes contradict each other in the repo.
(5) clients/services: the default list includes ended services. N-V2 (5 Dec) measured that the statuses[] filter is honoured. Code 3 = suspended is assumed and has never been observed.
(6) Quotes: `quotes?createdDateFrom=` worked (339 read on 11 Dec). N-QF7 finds fee lines by label nameKey or by productId. Whether a quote line carries productId when read back is UNVERIFIED (SAFETY.md:1190).
(7) Kits are matched by the catalogue's match lists through ShopCatalogue::nameKey (trim, collapse whitespace, lower-case, exact). On 26 Nov the Mini kit was product 1 and the Standard kit product 2. The fee products' ids are not recorded anywhere in the repo.
(8) Tags: the plugin reads `tags` as [{id,name}]. Tag id 19 comes only from the owner's tag-page URL; N-XT1 has not run, and the client-tags path is UNVERIFIED. No client carries the tag (owner, 18 Dec). Whether the rows of the paged clients list carry `tags` is UNVERIFIED. N-E4 indicates the list leaves out archived clients. With nothing tagged, a zero count has no positive control.

## facts (17)

### U1. All readings (transport)
- source: R/lib/CrmApiClient.php at 3767406 (R = dishnet-hybrid-sudan/)
- fields: get(path) → request('GET'); auto-mode base = ucrm.json ucrmLocalUrl (else ucrmPublicUrl) + '/api/v2.1', header X-Auth-App-Key (:53-82, :77); a manual override uses crm_base_url as written, with x-auth-token
- behaviour: curl error → null, lastError={curl_error} (:486). HTTP>=400 → null, lastError={http_code,response} (:488); 404 included. Otherwise json_decode($raw,true): an array (list or object) is returned as is, and `[]` and `{}` both become [] (:487). A non-JSON body, an empty body (HTTP 204 or an empty 2xx) or a JSON scalar → ['raw'=>$raw] (:489). lastError is never cleared after a success. withTimeouts() makes one clone with lastError=[] (:94-101). Default timeout 30 s (:463). No retry.
- evidence: git show 3767406:dishnet-hybrid-sudan/lib/CrmApiClient.php lines 53-101, 455-490; docs/78:175-181 records the same
- unverified: The maximum `limit` uCRM accepts; whether any list endpoint wraps rows as {items,totalCount}. That wrapping is assumed only in a comment at R/includes/api/api_crm_misc.php:255-257. N-E1 proved clients/services is a flat list.

### U2. All paged readings (the existing reader)
- source: scripts/part-e-readings.php (working tree), GetOnlyCrm :57-68 and pages() :74-93
- fields: PATHS allow-list :59: clients/services/<n>/service-surcharges, clients/services, clients, organizations, custom-attributes, webhooks/endpoints, products, service-plans, invoices, quotes, surcharges, each followed by '?' or the end. So `clients?…` passes, but `clients/<id>` and `client-tags` are refused. pages() appends limit=<size>&offset=<i*size>.
- behaviour: MEASURED on synthetic answers (scratch t/run.php):
- `[]`, `{}`, ['raw'=>''], ['raw'=>'<html>'] and a JSON object each give rows=NULL with 'uCRM answered something that is not a list on page 1'. :85 runs before the `$rows === []` return at :86, which can never be reached.
- Exactly <size> rows, then `[]`: all rows are returned, with the note 'not a list on page 2'. The caller sets $partial and the exit is 3.
- Repeat detection compares only each page's first row id (:87-88).
- A refused path returns null without setting lastError, so its reason can be stale or 'no answer'.
- The wrapper's withTimeouts(5,60) at :103 builds one clone for the whole run, so lastError carries over between requests.
- evidence: scripts/part-e-readings.php:59, :65-66, :74-93, :103; php -r range(0,-1) → [0,-1] (PHP 8.3.6)
- unverified: none (code behaviour)

### U3. Item 7: every pages() caller
- source: scripts/part-e-readings.php
- fields: Each call with its page size and maximum pages
- behaviour: - :104 clients/services (500): empty means no services. Hit only if there are no services, or the count is an exact multiple of 500 (58 on 5 Dec). A null cascades: N-E4, N-V1/2, N-U1, N-QF10 and N-QF13's per-service part are all NOT READ.
- :150 clients (500): the client count is not recorded; an exact multiple of 500 gives PARTIAL.
- :179 clients/services?statuses[]=2 (500): N-V2 is NOT READ if no service has ended (there were 18 on 5 Dec).
- :1046 products (200): 40 on 26 Nov.
- :1083 service-plans (200): 8.
- :1185 quotes?createdDateFrom=-60d (100 per page, 50 pages): zero quotes gives NOT READ, and an exact multiple of 100 gives PARTIAL (339 on 11 Dec).
- :1372 invoices?createdDateFrom=-62d (100 per page, 100 pages): zero invoices gives $qfNot with $inv=[]; an exact multiple of 100 gives PARTIAL.
- :1479 surcharges (200): an empty list gives NOT READ.
Direct GETs outside pages():
- :136 statuses[]=<code>&limit=1 checks isset($rows[0]), so it is safe.
- :1516-1517 per-service surcharges guards `$rows !== [] &&`, so it is safe for `[]`. ['raw'] counts as failed, and an object `{}` counts as an empty list.
- evidence: lines cited; synthetic run
- unverified: The client and invoice counts on the server

### U4. Item 7: recorded 'not a list' results
- source: docs/07-change-control.md:17842-17846 (and its draft at wip/cc-5.18.108/draft.md:325); docs/77 §QF.11 (:1881-1892); wip/design-fee-wording/review2.md:176, :251; research-18dec.md:897
- fields: 18 Dec 19:20 UTC, installed 771a3c1: 'One reading NOT READ: uCRM's surcharge list answered something that is not a list (exit 3)'
- behaviour: It is the only recorded 'not a list'. It must have come on page 1: on a later page $qfSur would not be null and no NOT READ would print. It must also have been a 2xx: a status of 400 or more, or no connection, prints 'stopped answering'. The answer is therefore one of `[]`, `{}`, a non-JSON or empty body, or a JSON object. An empty list is the most likely, since §QF.16 step 1, which creates the surcharge, was due after the deploy and was suspended the same evening (docs/07:17896-17897). The 11 Dec run (c8dd638) recorded no NOTE and no NOT READ for products, plans, quotes or invoices.
- evidence: docs/07:17842-17846; part-e-readings.php:1479-1480
- unverified: Which of the four 2xx forms it was. The per-service part's 18 Dec result is not in the repo. 'One reading NOT READ' suggests the per-service read answered lists, perhaps all empty, but the log is not kept (review2.md:251).

### U5. N-FW1 / N-FW2: the invoice list
- source: part-e-readings.php:1372 (N-QF10); other reads in the plugin at 3767406
- fields: `invoices?createdDateFrom=YYYY-MM-DD&limit=100&offset=N`, with no status filter. Elsewhere in the plugin:
- R/cron/efris_sync.php:75 `invoices?createdDateFrom=…&limit=100`;
- `invoices?statuses[]=1&statuses[]=2`, `status[]=`, `billing/invoices?…` and `createdDateTo` are each tried with fallbacks (R/cron_overdue_email.php:184-216, R/cron_maintenance.php:730-738), because no single form is established;
- R/includes/api/api_crm_misc.php:275 `invoices?limit=&offset=`.
- behaviour: The path and createdDateFrom answered on 11 Dec: N-QF10 produced per-service amounts (docs/77:1890). N-QF10 does not check createdDate against the window (:1381-1395). N-QF7 does, for quotes (:1194).
- evidence: part-e-readings.php:1372-1395; docs/77:1890
- unverified: Whether createdDateFrom is honoured, inclusive, or read in which time zone (the reader sends a UTC date and uCRM dates carry +0300). Whether the default list includes drafts, voids and proformas. Whether offset was ever exercised for invoices (the count is unknown). The largest limit accepted.

### U6. N-FW1 / N-FW2: invoice and item fields
- source: R/tests/test_efris_mapper.php:98-112 at 3767406: 'Probe-confirmed shape (the live Uganda install, invoice #1 verbatim)'; docs/38:845-851
- fields: Invoice: id, clientId, number, status, createdDate ('2026-09-05T18:19:10+0300'), dueDate, taxableSupplyDate, currencyCode, subtotal, taxes[], total, amountPaid, totalTaxAmount, amountToPay, totalDiscount, proforma. Item: id, type ('product'), label ('Starlink Mini Kit'), price, quantity, total, unit ('Pc'), tax1Id, tax2Id, tax3Id, productId (1), discountTotal.
- behaviour: A kit sold as a product line carries productId and type 'product'. Invoice #1 has status 1 with amountPaid 0. serviceId appears on service (plan) lines: N-QF10 prints 'NOT READABLE' unless some item has a serviceId key (:1385, :1396), and it produced per-service amounts on 11 Dec. The product line in the probe has no serviceId key.
- evidence: test_efris_mapper.php:98-112; part-e-readings.php:1385-1396; docs/77:1890
- unverified: - the `type` values of service, surcharge or custom lines;
- whether a surcharge line carries serviceSurchargeId, serviceId, productId, or a label taken from the service surcharge's invoiceLabel or from the surcharge's name;
- whether a staff-typed line carries productId (QuotationService.php:379 says typed lines are sent without one).

### U7. N-FW1 / N-FW2: invoice status codes
- source: Comments at 3767406
- fields: status
- behaviour: The repo contradicts itself:
- 0 draft, 1 unpaid, 2 partial, 3 paid, 4 void: R/cron_invoice_notify.php:112, R/cron_maintenance.php:603, R/lib/EfrisInvoiceMapper.php:60, R/includes/api/api_crm_misc.php:1803-1804;
- 1 draft, 2 unpaid, 3 partial, 4 paid, 5 void, 6 overdue: R/lib/CustomerAccountService.php:206-213, R/includes/api/api_customer_app.php:1434; R/lib/ReportingService.php:310 skips 5 and 1.
The probe invoice (status 1, unpaid) supports the first. N-QF10 filters on no status.
- evidence: lines cited
- unverified: Which convention uCRM 4.5.33 uses

### U8. N-QF10's method in detail (the basis of 'no last plan invoice carries Support Charges')
- source: scripts/part-e-readings.php:1352-1446
- fields: Service rows: servicePlanId, status, id, activeFrom or invoicingStart, hasIndividualPrice, individualPrice. Invoice: createdDate, discount, taxes, totalTaxAmount. Item: serviceId, serviceSurchargeId, total (else price*quantity), type, label, productId.
- behaviour: 1. It keeps only services on the Residential and Lite plan ids ($qfResPlans, from N-QF2's planKey) and skips status 2 (:1359). 'billing' means status 1 or 3 (:1366).
2. It reads one invoice list of 62 days.
3. Per invoice, $sc sums every line whose nameKey is 'support charges' or whose productId is the Support Charges product (:1390), across the whole invoice.
4. Per service, it sums the lines with that serviceId and an empty serviceSurchargeId (:1392).
5. It keeps each service's latest invoice by a createdDate string comparison (:1394) and reports that invoice's $sc.
So it never looks at invoices without a Residential or Lite line, never at older invoices, and never at other plans. It prints no count of invoices read. It matches Support Charges only by the exact name or the product id.
- evidence: part-e-readings.php:1352-1446; docs/77:1890 (11 Dec: 34 + 5 billing services billed the plan price; no last plan invoice carries Support Charges)
- unverified: Whether a surcharge line would carry serviceSurchargeId. If it carried only a serviceId, its amount would be added to the plan amount at :1392.

### U9. N-FW1: the surcharges list
- source: part-e-readings.php:1475-1498 (N-QF13)
- fields: GET `surcharges` through pages() (200 per page). Row fields the reader assumes: id, name, price, taxable, taxId, invoiceLabel.
- behaviour: An empty list gives NOT READ (the pages() bug). Surcharges named Support Charges are matched by nameKey === 'support charges' (:1490). The plugin itself (3767406) never reads surcharges: a git grep for 'surcharge' finds only SAFETY.md:584, :608-609.
- evidence: part-e-readings.php:1479-1497; git grep at 3767406
- unverified: - that `surcharges` exists under /api/v2.1, and its row shape;
- what uCRM answers when no surcharge is defined. 9345d5f says N-QF13 was rehearsed against a fake uCRM in ten modes, but that fake is not committed. No fixture, log or harness in the repo serves surcharges.

### U10. N-FW1: the surcharges on each service
- source: part-e-readings.php:1500-1556
- fields: GET `clients/services/<id>/service-surcharges`. Row fields: surchargeId, price, invoiceLabel. The label is typed by staff, so it is compared and never printed (:1451, :1533-1534).
- behaviour: - Only services on the Residential and Lite plans, with status 1 or 3 (:1508-1510).
- At most 400 GETs (:1506).
- If the first three all fail, it stops asking (:1513).
- `[]` counts as read, with no surcharge. `{}` reads the same.
- ['raw'] and objects count as failed.
- $why comes from a lastError that may belong to an earlier request (:1519).
- If none is read and some failed, NOT READ.
- One GET per service: 40 services had code 1 on 5 Dec.
- evidence: lines cited
- unverified: The path under /api/v2.1, the row shape, whether price can be null (inherited from the surcharge), and the 18 Dec result

### U11. N-FW1 (every billing service), N-E1, N-V2
- source: part-e-readings.php:96-214; wip/design-5.18.107/77-uganda-price-hi-same-day-leads-5-18-108-draft.md:1407-1413, :1473-1476, :2033
- fields: Service rows: id, clientId, status, servicePlanId, servicePlanName, activeTo, activeFrom, invoicingStart, hasIndividualPrice, individualPrice, totalPrice or price
- behaviour: - The default `clients/services` list includes ended services (code 2).
- 5 Dec: 58 services, code 1 = 40 (35 clients), code 2 = 18 (17 clients). Each other code 0-9, asked for alone, returned none.
- The owner read code 1 as 'ACTIVE' and code 2 as 'ENDED' in uCRM.
- N-V2 (5 Dec): `statuses[]=2` is honoured (18 rows, none at another status, the same 18 as the full list).
- LIVE_STATUSES is [1,3]. Code 3 is ASSUMED to be suspended (draft:1131-1135); no service with code 3 has been seen.
- Only one page has been read (500 per page), so offset has never been exercised.
- evidence: cited
- unverified: That code 3 means suspended. Whether a service with code 4-9 can carry a billed surcharge. Whether the default list leaves out any status: on 5 Dec, the codes asked for one by one were none.

### U12. N-FW6, and N-QF7's method
- source: part-e-readings.php:1181-1215
- fields: `quotes?createdDateFrom=<UTC date -60d>` (100 per page, 50 pages). Quote: createdDate, items[]. Item: label, productId, unit, quantity.
- behaviour: - Rows older than 60 days are counted as $old and skipped (:1194).
- A fee line is one whose ShopCatalogue::nameKey(label) is 'regulatory fee' or 'support charges', or whose productId is the id of a product named exactly like a fee in N-QF1 (:1190, :1199).
- It filters on no quote status. A comment-only convention, 0 draft, 1 open, 2 approved, 3 rejected, 4 void, is at R/cron_quote_wa.php:279 and R/includes/api/api_products_admin.php:163.
- 11 Dec: 10 of 339 quotes carried a fee line (docs/77:1888).
- 339 is more than 100, so either offset was honoured or limit was ignored. Either way, pages() would have kept the first id's repeat from passing silently.
- The plugin also reads quotes through `billing/quotes?createdDateFrom=` (R/cron_quote_wa.php:270-271) and `billing/quotes/{id}` (R/lib/KycService.php:2380).
- evidence: cited
- unverified: - whether createdDateFrom is honoured (the $old count is not recorded);
- whether a quote line carries productId when read back. SAFETY.md:1190 at 3767406: 'What uCRM 4.5.33 does with a quote line's productId is not measured'. KycService::readBack stores each item's type and has_product_id on the server only (:2369-2412);
- the quote status codes.

### U13. N-FW2 / N-FW6: identifying a kit
- source: R/assets/shop/catalogue.json at 3767406; R/lib/ShopCatalogue.php; part-e-readings.php:1106-1121; R/webhook.php
- fields: The kit entries:
- mini-kit, catalogue.json:246-267: name 'Starlink Mini Kit'; match :258 = ['Starlink Mini Kit','Mini Kit','Starlink Mini'].
- standard-kit, :269-294: match :281 = ['Starlink Standard Kit','Standard Kit','Starlink Standard 4 X Kit','Standard 4 X Kit','Starlink Standard 4 Kit','Standard 4 Kit','Starlink Standard'].
- Both kits carry fees ['regulatory-fee','support-charges'] (:253, :276).
nameKey = mb_strtolower(trim(preg_replace('/\s+/u',' ',$name))) (ShopCatalogue.php:78-81): case and whitespace are ignored, punctuation counts, the match is exact.
- behaviour: - N-QF3 resolves the kit products as the uCRM product rows whose nameKey is in the slug's match list, and requires exactly one (:1110-1118).
- 26 Nov: Starlink Mini Kit is product 1, Starlink Standard Kit is product 2 (docs/76:2126). Invoice #1's kit line had productId 1.
- The quote.add summary uses label substrings, never productId: 'starlink' or 'kit' sets isStarlink (webhook.php:3044), and the first label matching /kit/i becomes kitName (:3066, :3074).
- No plugin code identifies a kit on an invoice. EFRIS maps by the lowercased label (EfrisInvoiceMapper.php:159-160), and salesByProduct groups by label (ReportingService.php:313-321).
- Staff-form lines send label = the uCRM product name plus productId (UcrmQuoteLines.php:411-417). Typed lines carry no productId (QuotationService.php:379, :1196).
- evidence: cited
- unverified: The current product ids, which could change if a product is recreated, so resolve them by name at run time. Whether every kit invoice line keeps its productId.

### U14. N-FW1 / N-FW2: the fee products
- source: catalogue.json:296-314; docs/77:1884; R/webhook.php:384-433 (whQuoteFees); part-e-readings.php:1043-1078 (N-QF1)
- fields: regulatory-fee: name and match ['Regulatory Fee'], period 'once'. support-charges: name and match ['Support Charges'], period 'month'. ShopCatalogue::load keeps kind 'fee' only for a period of once or month (:53-58).
- behaviour: - 11 Dec (N-QF1): each fee is one row. Regulatory Fee UGX 437,036, unit 'Time'; Support Charges UGX 50,000, unit 'Monthly'. Neither is taxable; each label equals its name.
- whQuoteFees and FeeProducts match product rows by nameKey against the match list (webhook.php:422-431).
- The plugin's own single-page reads guard an empty list correctly: whQuotePlans webhook.php:367 and whQuoteFees isList :399.
- evidence: cited
- unverified: The fee products' uCRM ids: N-QF1 printed them, but no document records them. Whether an archived product still appears in GET products (research-18dec M11).

### U15. FW-G1: how the plugin reads a client's tags
- source: R/lib/StarlinkBlockService.php:1017-1074; docs/78:143-148, :197-201; wip/design-no-auto-reply-tag/map-readings.json
- fields: `tags`: a list of objects with id and name. Legacy cache rows may hold plain string tags. Writes go through PATCH clients/{id}/add-tag/{tagId} (R/lib/KycService.php:1133, in the legacy layout only).
- behaviour: - isVipClient reads $freshClient['tags'] only when its id is the client's, otherwise the cached record's `tags`. It matches by (int)id, then by name, case-insensitively.
- Three other readers read `attributes ?? tags ?? clientTags`, or attributes ?? clientTags ?? tags: the latent defect, since `attributes` are custom attributes (docs/78:197-201).
- Tag id 19 comes from the owner's tag-page URL ending /client-tags/19 (docs/78:14, :22). no-ai-tag-readings.php:46 sets TAG_ID = 19 and TAG_NAME = 'No Auto Reply'.
- N-XT1 (GET client-tags) has not run, and its path is UNVERIFIED (docs/78:811; map-readings: no code GETs client-tags).
- 18 Dec: no client carries the tag (docs/78:804; docs/80:273-275).
- evidence: cited
- unverified: The tag id, the tag's name, the shape of the tag field on this uCRM (N-XT2 has not run), and whether GET client-tags exists

### U16. FW-G1: counting tagged clients in one paged read
- source: part-e-readings.php:150 (clients through pages()); R/cron_sync.php:195; R/includes/api/api_crm_misc.php:215; R/lib/ReportingService.php:444; wip/design-no-auto-reply-tag/verify3.json; draft:1417, :2036
- fields: `clients?limit=&offset=` passes part-e's PATHS. no-ai-tag-readings' PATHS are only `client-tags|clients/<id>` (no-ai-tag-readings.php:130).
- behaviour: - The plugin's cache (`ucrm_clients_cache`, a book table holding raw list and by-id rows) is filled from list rows, and isVipClient and customer_lookup.php:30 read `tags` from those rows. That is the South Sudan precedent only.
- N-E4 (3 and 5 Dec): 5 of the 17 clients with an ended service are absent from the `clients` list, archived by the look of it. So the list probably leaves out archived clients.
- No list call passes a lead or archived parameter. No tag filter is known: N-XT4b, a tag filter, was withdrawn (docs/78:820).
- evidence: cited
- unverified: - whether the list rows of this uCRM carry `tags` at all, and the same keys as the by-id record;
- whether leads and archived clients are listed;
- with no client tagged, a count of 0 has no positive control, so it is INDETERMINATE under docs/80:560-562 unless the reader shows that list rows carry other tags.

### U17. A model for strict guards
- source: scripts/no-ai-tag-readings.php
- fields: GetOnlyCrm::get :141-160; isList :97; jtype :80-95
- behaviour: - A fresh withTimeouts(5,30) clone for each GET, so getLastError describes that request (:146).
- ['raw'] is told apart as 'an empty body' or 'an answer that is not JSON' (:155-158).
- `[]` is accepted as a list (isList), and an empty answer is printed INCONCLUSIVE (:181-183).
- 404 is told apart from other failures.
- PHP notices are counted and placed, never their text (:57-62). An uncaught stop is placed (:63-66).
- The harness (scripts/harness/no-ai-tag-readings/) declares each block's assertion count and fails on a missing command (docs/78:911-921).
- evidence: cited
- unverified: none

## pitfalls
- pages() part-e-readings.php:85 makes [] (and {} and any non-JSON 2xx) NOT READ on page 1, and makes a complete read after an exact multiple of the page size PARTIAL (exit 3). Fix it by accepting $rows === [] before the list check, and print the page count read.
- [] and {} decode identically (CrmApiClient.php:487): an 'empty' surcharge list or service-surcharges answer cannot be told from an empty object; a zero there has no positive control on this uCRM (no surcharge is known to exist).
- A 2xx non-JSON or empty body becomes ['raw'=>…] (CrmApiClient.php:489) and must be reported as its own reason, not as 'not a list' (no-ai-tag-readings.php:155-158 does this).
- part-e's GetOnlyCrm shares one cloned client for the whole run (part-e-readings.php:65, :103), so getLastError() can name an earlier request's failure (used at :1519); use a fresh clone per GET as no-ai-tag-readings does.
- createdDateFrom is never proved honoured for invoices: N-QF10 counts whatever rows come back (no window check, no 'invoices read: n'). Filter by createdDate locally and print the out-of-window count, as N-QF7 does at :1194. The reader sends a UTC date while uCRM dates carry +0300.
- Invoice status codes contradict each other in the repo (0-4 vs 1-6 conventions); N-QF10/N-QF7 filter none, so drafts, voids, proformas and rejected/void quotes are all counted. Report counts per status and proforma flag rather than assume.
- N-QF10's 'no Support Charges' covers only the latest 62-day invoice of each Residential/Lite billing service; it saw nothing on kit-only invoices, other plans, or older invoices. N-FW1 needs every invoice in the window with its own denominator.
- Support Charges on an invoice may arrive as a product line (productId, label 'Support Charges'), a service-surcharge line (label = a typed invoiceLabel, serviceSurchargeId UNVERIFIED), or a typed custom line (no productId). Exact nameKey misses 'Support charge', 'Monthly support' etc.; print a looser 'support' count separately. If a surcharge line carries serviceId without serviceSurchargeId, N-QF10 (:1392) would have folded it into the plan amount.
- The per-service surcharge label (and invoice/quote labels generally) are typed by staff and may carry a customer's name: compare, never print (part-e-readings.php:1451). Invoice/quote rows also carry clientId and possibly names — print counts only.
- N-QF13's per-service read is restricted to Residential/Lite status 1/3 (:1508-1510) and caps at 400 with a stop after three initial failures; N-FW1 must cover every plan and print 'services read: n of m'.
- Kit matching: /kit/i (webhook.php:3066, :3074) also matches the accessory 'Travel Kit | Mini' (catalogue.json:152); nameKey is exact (punctuation counts), so typed variants are missed; productId on quote lines is unmeasured (SAFETY.md:1190) and typed lines have none. Match by both product id (resolved by name at run time; 26 Nov ids 1 Mini, 2 Standard) and label nameKey, and print each count separately.
- Latent in N-QF7/N-QF10: $feeIds is keyed (int)($r['id'] ?? 0) (:1190, :1377); a fee product row without an id would create key 0 and every line without productId would then match as a fee. Guard id > 0.
- The fake uCRM that rehearsed N-QF13 'in ten modes' (commit 9345d5f) is not in the repository; nothing shows the empty-surcharges case was rehearsed, and no harness exists for part-e-readings' uCRM sections.
- Status code 3 = suspended is assumed, never observed (draft:1131-1135); codes 4-9 were absent on 5 Dec only.
- FW-G1 tag count: list rows may lack `tags`, the list probably omits archived clients (N-E4) and possibly leads, tag 19 and the client-tags path are unconfirmed (N-XT1 not run), and with no tagged client a 0 is INDETERMINATE. Print rows read, rows carrying a `tags` list, rows with any tag, and rows with id 19; the local cache is partial and must not be used as the denominator.
- part-e's PATHS lacks client-tags and clients/<id>; no-ai-tag-readings' PATHS lacks the paged clients list — a combined reader needs both, still GET-only.
- Whether an archived uCRM product is still returned by GET products is UNVERIFIED (research-18dec M11); FW-G1's 'present, kept off the forms, or archived' cannot infer 'archived' from absence.

# book side

## summary

Book and runtime facts for N-FW3, N-FW4, N-FW5 and N-FW7, and for how a new reader should run. Plugin files were read at 3767406 with git show; scripts were read in the working tree. Some behaviour was measured in scratch on a git-archive extract of 3767406 with synthetic data, under PHP 8.3.6 and SQLite 3.45.1 (scratch scripts are in /tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/fw-readings-research/book-runtime/work/). Nothing in the repository was changed.

Main findings:
(1) Neither existing reader works on a copy of the book. part-e-readings opens the live book SQLITE_OPEN_READONLY with query_only. Measured here: on a closed WAL book that connection creates -wal and -shm and leaves them behind. no-ai-tag-readings waits until the plugin has the book closed, then reads it twice with immutable=1. Measured: immutable makes no side file but does not see rows still in a -wal. The VACUUM INTO copy used by the deploy and by sales-followup-report.sh has a server run on record (9 Nov, exit 0), so `sqlite:file:…?immutable=1` is proven under the server's PHP 8.1.34.
(2) knowledge_items is migration 064's table. The seeder writes updated_by='seed'. The admin tab's save writes the staff member's session name, or 'admin', and forces status 'approved'. The toggle flips status and leaves updated_by alone. At 3767406 FEE_REGULATORY is not in the seed, and TOTAL_TO_GET_CONNECTED and RULE_NEVER_CALCULATE_TAX name UCC.
(3) An "escalated" close is written three ways: by gate 6 (actor system), by the AI's ESCALATE_TO_HUMAN verdict (actor ai), and by a staff close. The matched word appears only in followup_events.detail, as 'escalated — the thread mentions "<word>" — a person must handle this'. Gate 6's text is the last 60 messages from getMessages (ordered by sent_at DESC, id DESC). Production has always joined whole bodies: 5.18.107 did, and 5.18.108 does with its switches off. Part S is not at 3767406.
(4) The three tax settings come from PluginConfig::read: three JSON files plus a vault gap-fill, values trimmed. None of the three keys is a vault key. The book's kyc_config store row can differ from the files. N-QF6 prints byte length and the first 12 hex of sha256.
(5) The kept file is on the host, root-owned, mode 600: one JSON line {kept_at, values:{three keys: string|null}}. The in-container reader cannot open /root.
(6) kyc_devices.json is the table kyc_devices in the book. Each row is id plus a JSON blob with title, is_active, type, ucrm_product_id and other fields. Readers disagree on what counts as active.
(7) The uCRM catalogue is the table ucrm_catalogue in the book. N-QF4 reads it with UcrmCatalogue::fromRecords($recs, true), which ignores the quoting-organization gate that the live forms apply.

## facts (19)

### B1. Runtime: how the two readers are launched (host side)
- source: scripts/part-e-readings.sh:32-69; scripts/no-ai-tag-readings.sh:36-95
- fields: CONTAINER=${UCRM_CONTAINER:-ucrm}; IN_CONTAINER=${IN_CONTAINER:-/data/ucrm/data/plugins/dishnet-hybrid-sudan}; LOG_DIR=${DNB_SALES_LOG_DIR:-/root/dnb-sales}; PDD; OWNER
- behaviour: Run as root on the host (cd /opt/dishnet && git pull … && bash scripts/<name>.sh). Before reading, each wrapper refuses when:
- docker is absent;
- $IN_CONTAINER/lib/CrmApiClient.php is missing in the container;
- the data dir cannot be found;
- there is no plugin.sqlite3;
- the book's owner cannot be read, or is uid 0.
PDD (the data dir) is ucrm.json's pluginDataDir, else $PLUGINS_IN/.dishnet-hybrid-sudan-data when its plugin.sqlite3 exists. <plugin>/data is never accepted.
OWNER is `stat -c %u:%g` of the book inside the container.
The reader is streamed on stdin. Commands:
- part-e: `docker exec -i -u $OWNER -e DN_DATA_DIR=$PDD ucrm php -d display_errors=stderr -- $IN_CONTAINER $PDD < reader 2>&1`;
- no-ai-tag adds `-d log_errors=0 -d error_log= -d opcache.enable_cli=0` and passes 5 more numeric args.
The code root is the INSTALLED plugin ($IN_CONTAINER): the reader require_once's its lib/PluginConfig.php and lib/CrmApiClient.php. The header prints .deployed-commit (tail -n1, hex only) and the reader's sha256 prefix: part-e as 12 chars plain, no-ai-tag in groups of four so the mask cannot eat it.
- evidence: part-e-readings.sh:46-69; no-ai-tag-readings.sh:68-95; docs/78:878 (the server's ucrm.json names no data folder, so the fallback branch is the live one).
- unverified: Whether the plugins dir is writable by the book owner on the server. This decides the vault path (see the vault fact).

### B2. Runtime: exit codes, log, mask, privacy
- source: scripts/part-e-readings.sh:24-30,40-41,60-62,113-116; scripts/no-ai-tag-readings.sh:26-32,44-46,82-102; scripts/part-e-readings.php:1557-1564; scripts/no-ai-tag-readings.php:31-66,603-608
- fields: log /root/dnb-sales/<name>-<date -u +%Y%m%dT%H%M%SZ>.log
- behaviour: umask 077. The log folder is chmod 700 and the log file is created then chmod 600.
Output goes through `mask` (sed -u -E 's/[0-9]{9,}/<digits>/g') and then `tee -a $LOG`. The last line is 'The log: <path> — send it back with:  cat <path>'. Owners are told to send the LOG, never the terminal.
Exit codes:
- part-e: 0 all read; 3 uCRM or a section NOT READ or PARTIAL; 1 wrapper refused; 2 reader bad args.
- no-ai-tag: also 3 for INCONCLUSIVE, a PHP notice, or a refused path; 255 for a PHP fatal.
Refused counts:
- part-e prints the refused-path count but does NOT fold it into rc (php:1555-1558).
- no-ai-tag folds it in (php:608).
The readers never print a name, phone, e-mail, address, key, message text, a service's own name, or an error body (no-ai-tag). An empty answer is INCONCLUSIVE, never 0 (no-ai-tag).
no-ai-tag's set_error_handler counts notices and prints only the line number and file (php:57-66).
- evidence: Read directly.
- unverified: —

### B3. Runtime: the GET-only uCRM client
- source: scripts/part-e-readings.php:57-69; scripts/no-ai-tag-readings.php:128-163; 3767406 lib/CrmApiClient.php:53-89,333,455-489
- fields: GetOnlyCrm::PATHS regex; gets; refused; getLastError(): http_code | curl_error | response
- behaviour: Both readers wrap CrmApiClient::fromUcrm($root, PluginConfig::read(...)).
The base URL is ucrm.json's local URL + /api/v2.1 (:77).
`get()` checks the path against an allow-list regex. Any other path, or any other method via __call, is counted and refused or throws.
CrmApiClient::request:
- returns null on HTTP >= 400 or a curl error, setting lastError;
- returns ['raw' => body] for a non-JSON 2xx body.
The two readers differ:
- part-e reuses one client, so getLastError() can describe an earlier request. A refused path also returns null, and pages() then reports it as 'no answer'.
- no-ai-tag clones withTimeouts(5,30) per request.
- evidence: Read directly; docs/78 §XT.6.3 (docs/78:850-870) records the stale-error and 404 lessons.
- unverified: —

### B4. Runtime: data dir, DN_DATA_DIR and the vault file
- source: 3767406 lib/bootstrap_data.php:26-68,118-185; lib/PluginConfig.php:75-91; lib/ConfigVault.php:36-75,126-148,168-188
- fields: DN_DATA_DIR; DN_VAULT_FILE; <plugins>/.dishnet-sudan.vault.json; <data>/config_vault.json
- behaviour: getDataDir trusts DN_DATA_DIR completely when set. The wrappers pass it with `-e`, and also pass the data dir as argv[2].
PluginConfig::read = normalise(ConfigVault::fill(files)). It writes nothing. fill() only gap-fills VAULT_KEYS that are absent or blank.
The vault path is chosen in this order:
- DN_VAULT_FILE if set;
- else dirname(pluginRoot)/.dishnet-sudan.vault.json, when that parent is_writable() by the running uid;
- else <data>/config_vault.json.
VAULT_KEYS contain no ai_fact_*, connection_quote_*, quote_fees_enabled or kyc key. tenant_profile IS a vault key.
The vault holds secrets, so a reader must never dump $config.
- evidence: git show 3767406:…ConfigVault.php (VAULT_KEYS listed; grep for tax/quote keys returns 0).
- unverified: Which vault path applies on the server for the book-owner uid.

### B5. Runtime: how the book is opened read-only; no existing reader makes a copy
- source: scripts/part-e-readings.php:269-281; scripts/no-ai-tag-readings.php:329-394; scripts/deploy-5.18.108.sh:2925-2960 (CIHV_PHP); scripts/sales-followup-report.sh:16-24,97-144; 3767406 tools/sales_followup_report.php:19-23,607
- fields: SQLITE_OPEN_READONLY, PRAGMA query_only, busy_timeout 5000; `sqlite:file:<book>?immutable=1`; VACUUM INTO
- behaviour: part-e opens the LIVE book read-only with query_only.
no-ai-tag:
- waits up to <wait> seconds (default 120) for no -wal, -shm or -journal;
- reads twice on fresh immutable read-only connections, each inside BEGIN…ROLLBACK with a sha256 digest of what it read;
- accepts the reading only if the digests are equal, the file's ino, size, mtime and ctime are unchanged, and no side file appeared.
The copy pattern of the deploy and of sales-followup-report.sh, run as the book's owner:
- mkdir -m 700 in the container's /tmp;
- check free space >= size×3+64 MB;
- VACUUM INTO, chmod 600, integrity_check, journal_mode=DELETE, secure_delete=ON;
- cut the kyc_config rows to the needed keys;
- point DN_VAULT_FILE at a cut vault copy;
- remove the folder in a trap.
VACUUM INTO opens the live book with a normal read-write connection, as the backup does.
- evidence: Measured in scratch (t_wal.php, t_imm.php; SQLite 3.45.1, PHP 8.3.6):
- a READONLY connection on a closed WAL book created plugin.sqlite3-wal and -shm and left both after close;
- an immutable connection created neither, but returned 1 of 2 rows while a writer held an uncheckpointed row in the -wal.
Server precedent: the sales follow-up report ran on a VACUUM INTO copy, read immutable, on 9 Nov with exit 0 (docs/07:16705-16707), so `file:` URIs plus immutable work under the server's PHP.
- unverified: The side-file behaviour was measured on 3.45.1, not on the server's 3.48.0. no-ai-tag-readings itself has not yet run on the server (task 27 is waiting for the owner's log).

### B6. Runtime: PHP and SQLite on the server
- source: docs/07-change-control.md:9239,11520,17850 (PHP 8.1.34 in the container); docs/07:11594 (SQLite 3.48.0 in backup copies); deploy-5.18.108.sh:12529
- fields: PHP_VERSION, sqlite_version
- behaviour: The container runs PHP 8.1.34. The book is SQLite 3.48.0. The dev sandbox here is PHP 8.3.6 with SQLite 3.45.1. Plugin code is written to be PHP 7.4 compatible.
- evidence: docs/07 entries.
- unverified: —

### B7. Runtime: what the no-ai-tag harness enforces (the model for a new reader's harness)
- source: scripts/harness/no-ai-tag-readings/run.sh:38-164,170-265,435-552; build.php:3-63; ucrm.php:13-15
- fields: scen ID desc N / scen_close; command_not_found_handle → $SB/cnf; declare -F loop; mkcopy; caught; leaks; snap
- behaviour: Must run as root, with setpriv, and alone (known limit 6).
Sandbox:
- `git archive 771a3c1` of the plugin;
- build.php makes a WAL book and closes it, failing if -wal or -shm remain; it writes ucrm.json with no pluginDataDir (as on the server) and kyc_config.json;
- a fake docker supports only `exec`, only container 'ucrm', runs under env -i, and applies -u via setpriv as uid 1000;
- a fake uCRM (`php -S`) logs 'METHOD URI key=APPKEY'.
Guards:
- every block declares its assertion count, and scen_close FAILS when a different number ran;
- every helper is checked with declare -F before the first scenario;
- command_not_found_handle appends to $SB/cnf, and the end check requires it empty (this caught S18 being skipped in silence);
- S1 asserts every file unchanged via sha256 snap(), the log mode is 600, the log equals the terminal, uCRM saw only GETs on the expected paths with the plugin key, and no PLANT_* string or fictitious digits leaked;
- weakened copies: mkcopy uses python3 -I and asserts each anchor occurs exactly once; caught() counts a copy only if it reached '== done: ' (a crash proves nothing). There are 23 reader copies (R) and 6 wrapper copies (X1–X6: log mode, a root book, out-of-range --since, mask removed, wrong PDD, stderr outside the mask).
- evidence: run.sh:52-74,161-164,249-264,518-552; docs/78:893-900.
- unverified: —

### B8. N-FW3: the Knowledge Base table
- source: 3767406 migrations/064_knowledge_base.sql:18-30; lib/KnowledgeBase.php:53-107
- fields: knowledge_items(id INTEGER PK AUTOINCREMENT, item_key TEXT NOT NULL UNIQUE, kind TEXT DEFAULT 'fact' [fact|rule|tbc], title TEXT NOT NULL, answer TEXT DEFAULT '', wa_answer TEXT DEFAULT '', status TEXT DEFAULT 'approved' [approved|disabled], updated_by TEXT DEFAULT '', updated_at TEXT DEFAULT strftime('%Y-%m-%dT%H:%M:%SZ','now')); index idx_kb_kind(kind,status)
- behaviour: Only status='approved' rows reach the prompt (load()).
In the prompt:
- a fact gives title plus answer cut to answerLimit (600, or 1000 with ai_qualification), plus wa_answer cut to 300;
- a rule gives its answer, or its title when the answer is empty;
- a tbc gives only its TITLE, in the 'no approved answer' list.
So a UCC mention past the cut, or in a disabled row, does not reach the prompt.
- evidence: Read directly.
- unverified: —

### B9. N-FW3: telling a seeded row from an edited one
- source: 3767406 lib/KnowledgeSeeder.php:31-80; tools/seed_knowledge.php:48-84; tabs/admin/knowledge_base.php:26-55
- fields: updated_by
- behaviour: The seeder runs INSERT OR IGNORE … updated_by='seed'. --refresh-seeded runs UPDATE … WHERE updated_by='seed', changing kind, title, answer and wa_answer but neither status nor updated_at. A row with updated_by != 'seed' whose content differs from the seed is reported 'protected'.
The admin tab's save is an upsert: updated_by = $_SESSION['agent_name'] ?? user_name ?? 'admin' (a person's name, never to be printed), status forced to 'approved', values trimmed. The toggle flips approved and disabled and leaves updated_by unchanged.
So:
- 'seeded' means updated_by==='seed'; such a row may still differ from the installed seed (an older seed);
- 'edited' means any other updated_by;
- a seeded row can be disabled.
seed_knowledge.php reads `__DIR__ . '/knowledge_seed.json'` ({_readme, items:[{item_key, kind, title, answer?, wa_answer?}]}) through SqliteStore::create(getDataDir()), which runs migrations, so it writes. A reader must never use it. Compare against the installed tools/knowledge_seed.json instead.
- evidence: Read directly.
- unverified: Whether any live row's updated_by is literally 'seed' after a human edit (not possible through the tab unless a session name is 'seed').

### B10. N-FW3: the four keys as shipped at 3767406
- source: 3767406 tools/knowledge_seed.json (34 items)
- fields: TBC_REGULATORY, TOTAL_TO_GET_CONNECTED, RULE_NEVER_CALCULATE_TAX, FEE_REGULATORY
- behaviour: - TBC_REGULATORY: kind tbc, title 'regulatory, licensing or legality questions', no answer or wa_answer (stored as ''); no UCC, URA or Support Charges.
- TOTAL_TO_GET_CONNECTED: a fact; its answer names 'a regulatory or UCC charge'; it has a wa_answer; no URA; no Support Charges.
- RULE_NEVER_CALCULATE_TAX: a rule; its answer names 'a UCC charge'; no wa_answer; no URA.
- FEE_REGULATORY: NOT in the 3767406 seed, so 'absent' is expected unless it was added by hand.
- evidence: Measured: php over `git show 3767406:…/knowledge_seed.json`, /\bucc\b/i, /\bura\b/i, /support\s+charges/i.
- unverified: The live rows (only N-FW3 can say).

### B11. N-FW5: the follow-up tables, close reasons and closed_at
- source: 3767406 migrations/070_followups.sql:11-65,119-131; migrations/089_quote_followups.sql:61-63; lib/FollowUpService.php:59-71,173-187,394-411
- fields: followups(id, conversation_id, channel, phone, crm_client_id, …, opened_at, last_customer_at, due_at, attempts, max_attempts, last_sent_at, closed_at, close_reason, opened_by, kind DEFAULT 'enquiry', quote_key); followup_events(id, followup_id, conversation_id, event, detail, actor, created_at); followup_drafts(…, verdict, reason, body, status, decided_by …)
- behaviour: There is no status column: open means closed_at IS NULL. close() sets closed_at = datetime('now') (UTC 'Y-m-d H:i:s'), sets close_reason, and logs event 'closed' (or 'opted_out') with detail '<reason> — <detail>', cut to 1000 chars (mb_substr), and the actor.
Closed rows are immutable and no row is ever deleted (triggers fu_closed_is_history and fu_never_deleted).
Close reasons seen in code: cancelled, staff, opted_out, human_closed, exhausted, escalated, vetoed, not_interested, replied, expired, superseded, send_failed, staff_cancelled, converted, no_ai, rollback, and AutomationPolicy codes.
due() takes only COALESCE(kind,'enquiry')='enquiry' rows, so gate 6 only ever closes enquiry rows.
- evidence: Read directly; N-QF11 used close_reason='escalated' AND closed_at >= datetime('now','-30 days') (part-e-readings.php:1440-1447).
- unverified: —

### B12. N-FW5: where an 'escalated' close comes from, and where the matched word is
- source: 3767406 cron/followup_run.php:145-158,200-204; lib/FollowUpPolicy.php:377-386; includes/api/api_followups.php:115-138
- fields: followup_events.event/detail/actor; followup_drafts.verdict
- behaviour: Three writers:
(a) Gate 6. First an 'evaluated' event, detail 'close at escalation — the thread mentions "<w>" — a person must handle this', actor system. Then a 'closed' event, detail 'escalated — the thread mentions "<w>" — a person must handle this', actor system.
(b) The AI's ESCALATE_TO_HUMAN verdict. A draft row with verdict 'ESCALATE_TO_HUMAN', then a close 'escalated' with detail 'escalated — <model reason>', actor 'ai'.
(c) A staff close through the API. reason 'escalated', detail = the staff note, actor = the staff name.
The matched word exists ONLY inside detail text. Nothing stores it as its own field.
- evidence: Measured: a synthetic thread holding KitTaxNote::DEFAULT_NOTE through FollowUpPolicy::gate gave {action:close, gate:escalation, reason:'the thread mentions "ucc" — a person must handle this'} (t_thread.php).
- unverified: —

### B13. N-FW5: the thread gate 6 scans
- source: 3767406 cron/followup_run.php:37-42,129-143; lib/ConversationService.php:846-869 (getMessages), :740-830 (storeMessage); lib/FollowUpPolicy.php:45-77; lib/FeeProducts.php:46-50; 771a3c1 cron/followup_run.php:126-127
- fields: wa_messages(id, conversation_id, direction 'in'|'out', role customer|agent|assistant|bot|system, body, media_type, media_url, agent_name, wa_message_id, event_key, metadata JSON (own_len on assistant rows), sent_at, created_at, identity_epoch, identity_key, location_lat/lng)
- behaviour: The thread is getMessages(conversation_id, 60): the newest 60 by sent_at DESC, id DESC (every direction and epoch), reversed to oldest first.
threadText($thread, $qfOwnOnly, $config):
- with $qfOwnOnly false it is implode("\n", bodies);
- $qfOwnOnly = FeeProducts::fullOn = connection_quote_full_enabled AND Uganda, OFF in production (switch-on suspended).
5.18.107 (771a3c1) also joined whole bodies, so every closing in the last 30 days scanned whole bodies.
The own_len path applies only to direction 'out', role 'assistant' rows whose metadata carries an int own_len.
Times:
- sent_at is UTC 'Y-m-d H:i:s' (gmdate default) unless the caller supplies one;
- created_at is datetime('now').
- evidence: Read directly.
- unverified: Whether every writer's caller-supplied sent_at uses the same format, so that a string compare with closed_at is valid.

### B14. N-FW5: the scan's word list and matching, and the legacy constants
- source: 3767406 lib/EmailReplyPolicy.php:111-133; lib/QuoteTaxLine.php:27; lib/KitTaxNote.php:30-31; lib/ConnectionQuote.php:44; e076632 (5.18.49) and 65b1ace (5.18.48)
- fields: ESCALATION_WORDS order: refund, money back, compensation, compensate, lawyer, legal action, sue, court, attorney, advocate, uccc, ucc, regulator, ombudsman, complaint, complain, fraud, scam, cheat, steal, stolen, cancel my, terminate, disconnect me, close my account, police, report you, take you to, consumer protection
- behaviour: scanForEscalation returns the FIRST word in list order that appears as /\bword\b/ (no /u) in ' '.strtolower(collapse \s+).' '. 'matched' is that word.
threadText's own strip normalises differently: mb_strtolower(trim(collapse \s+/u)), longest first, str_replace with ' '.
At 3767406:
- QuoteTaxLine::TEXT, 79 bytes, sha256 0c7bae58753c;
- ConnectionQuote::DEFAULT_TAX_LINE, 92 bytes, afa4b4c70f61;
- KitTaxNote::DEFAULT_NOTE, 94 bytes, 658ba94de4e8.
The 5.18.49 TEXT and the 5.18.48 DEFAULT_NOTE each add ' Nothing is added on top.'. Since 11 Dec the interim sentence is 142 bytes, sha256 bd5a8cbf75be, and contains no escalation word.
- evidence: Hashes recomputed here with php; legacy texts from `git show e076632/65b1ace`.
- unverified: —

### B15. N-FW5 / §FW.3.5: Part S same-day reminders at 3767406
- source: `git grep threadText 3767406` → only cron/followup_run.php:131 and tools/followup_doctor.php:160
- fields: —
- behaviour: Not present at 3767406. Part S is designed in wip/design-5.18.107/77-uganda-price-hi-same-day-leads-5-18-108-draft.md and moved to 5.18.109 (docs/07:17437-17440). tools/followup_doctor.php is not a read-only precedent: it calls SqliteStore::create and prints phone numbers.
- evidence: git grep.
- unverified: —

### B16. N-FW4: where the three tax settings are read, and how N-QF6 prints them
- source: 3767406 lib/PluginConfig.php:75-104 (read, files, normalise); run_worker.php:30-31; webhook.php:98-120; web_chat.php:65-80; scripts/part-e-readings.php:1162-1180; scripts/tax-wording.php:43-68
- fields: ai_fact_kit_taxes, ai_fact_prices, connection_quote_tax_line
- behaviour: Sources:
- PluginConfig merges <plugin>/data/config.json, then <data>/config.json, then <data>/kyc_config.json (later wins);
- the vault adds nothing for these keys;
- normalise() TRIMS every string.
The assistant worker uses PluginConfig::load (files). webhook.php puts the book's store row first (kyc_config table, id 0; `+` operator). web_chat fills gaps from the store row.
N-QF6's $txt prints for each value of PluginConfig::read:
- 'absent', or 'empty' (a non-scalar reads as empty);
- otherwise '<strlen> bytes, sha256 <first 12 hex>', plus ' ("omit")' when the value is omit.
N-QF6 never prints the store row. tax-wording.php status prints both the file and the store row (raw, untrimmed).
- evidence: docs/07:17424-17428: on 11 Dec all three were the new sentence in the file and the store row (142 bytes, bd5a8cbf75be); read again 18 Dec 19:21 (docs/07:~17894).
- unverified: Today's values (that is the reading itself).

### B17. N-FW5: the kept pre-11 Dec values
- source: scripts/tax-wording-now.sh:24-25,46,91-101; scripts/tax-wording.php:100-105,108-116; scripts/tax-wording-restore.sh:26,52-53
- fields: /root/dnb-sales/tax-wording-kept.json (host, root, mode 600, dir 700): one line {"kept_at":"<gmdate c>","values":{"ai_fact_kit_taxes":string|null,"ai_fact_prices":string|null,"connection_quote_tax_line":string|null}}, JSON_UNESCAPED_UNICODE|SLASHES
- behaviour: It was written once (never overwritten) by `keep` mode, from PluginConfig::read values (trimmed). A restore renames it to tax-wording-kept-restored-<UTC>.json.
The restore precedent gets it into the container as base64 in `-e DN_TW_KEPT=` (restore.sh:52-53). Running as the book owner, the reader cannot read /root.
tw_desc's hash is substr(hash('sha256', value), 0, 12) of the raw value, the same as the legacy hashes, so the comparison is exact.
- evidence: docs/07:17424-17426: before, ai_fact_kit_taxes was 92 bytes and ai_fact_prices 79 bytes, each saying UCC; connection_quote_tax_line was absent (null). 92 and 79 equal the lengths of DEFAULT_TAX_LINE and TEXT.
- unverified: That the kept values hash to afa4b4c70f61 and 0c7bae58753c: they matched by length only. Whether a restore has since renamed the file.

### B18. N-FW7: kyc_devices.json (the plugin's hardware list)
- source: 3767406 lib/SqliteStore.php:20-49,80-124,339-420,1077,1100-1104; includes/post/post_sync.php:549-636; tools/import-from-ucrm.php:131-163; lib/UcrmQuoteLinks.php:105-111; tabs/sales/kyc_form.php:44-48,1612-1618; api/index.php:197-206; includes/api/api_retailer.php:7; includes/api/api_products_admin.php:774-781
- fields: book table kyc_devices(id INTEGER PK, data TEXT JSON). Row keys: title (the hardware screen and the import), name (a legacy fallback: title ?? name), type (starlink|general|fiber; the import writes none), is_active (bool), sell_price, buy_price, price, sku, description, ucrm_product_id, id, created_at, imported_from 'ucrm-products', imported_at
- behaviour: It is a TABLE in plugin.sqlite3, a normal record array, not a .json file. A stale kyc_devices.json.migrated may exist from first boot. load() json_decodes each row and drops the ones that fail to decode.
'Active' differs by reader:
- the KYC form, api_retailer.php, the products push and UcrmQuoteLinks::offeredKit use !empty(is_active), and offeredKit also excludes type fiber;
- api/index.php's devices action (the retailer app) treats a missing is_active as true and a missing type as 'starlink'.
Direct mode: the KYC form shows uCRM's own items only when the gate is open (QuoteOrganization::setting on, with an int id) AND UcrmCatalogue::direct(); otherwise it shows the kyc_devices rows. api/index.php and api_retailer.php never check direct mode.
Fee names are matched by ShopCatalogue::nameKey (mb_strtolower, trim, collapsed spaces) against catalogue.json's match ['Support Charges'] and ['Regulatory Fee'].
- evidence: `git grep` found no UcrmCatalogue or direct() in api/index.php or api_retailer.php.
- unverified: Whether the live table holds a Support Charges row (that is N-FW7 itself); whether rows carry title or name.

### B19. N-FW7 / FW-G1: the uCRM catalogue's records (direct mode, kept-off ids, standard records)
- source: 3767406 lib/UcrmCatalogue.php:12-25,43,74-108,126-200,214; lib/QuoteOrganization.php:80-112; scripts/part-e-readings.php:1125-1160; scripts/deploy-5.18.108.sh:4272-4300
- fields: Table ucrm_catalogue (id, data JSON). Record: id, kind mode|install|hidden|standard; mode: on (bool); install and hidden: product_id, product_name; standard: title, plan{sp,p}, hw[{p,q}], install(bool); by_id, by_name (a person), at, at_ts, ended_at, ended_at_ts (null means in force), ended_by_id
- behaviour: N-QF4 reads `SELECT data FROM [ucrm_catalogue] ORDER BY id ASC`, json_decodes each row, then calls UcrmCatalogue::fromRecords($recs, true). Reading methods:
- direct(): exactly one mode record in force with on === true;
- hiddenIds(): in-force hidden product_ids that are positive ints, sorted;
- standards(): in-force standards that pass standardShape, by id.
fromRecords(…, true) bypasses the gate. Live behaviour needs QuoteOrganization::setting(config, dataDir) on (Uganda profile, plus a setting or profile id). That setting is printed by N-HL10.
fromStore never creates the table, but SqliteStore::load would. The deploy's QC checks whether the table existed before and after its read.
- evidence: Measured (t_cat.php on the 3767406 extract): one mode{on:true} gives direct=true; two mode records in force give false; on:1 (an int) gives false; open=false gives false; an ended hidden record is excluded from hiddenIds; a valid standard counts once.
- unverified: The live records (N-QF4 on 11 Dec; QC-N2 on 18 Dec read '2 defined, 0 usable' and later usable).

## pitfalls
- The task's premise is wrong: neither part-e-readings nor no-ai-tag-readings makes a read-only COPY of plugin.sqlite3. part-e opens the live book READONLY. Measured on SQLite 3.45.1, that creates and leaves -wal and -shm when the plugin has the book closed. Only the deploy (deploy-5.18.108.sh:2925-2960) and sales-followup-report.sh copy it, with VACUUM INTO as the owner.
- An immutable=1 connection does not see rows still in a -wal (measured). It is only valid when no -wal or -shm is beside the book, which is why no-ai-tag waits and reads twice. Reading immutable while the plugin holds the book gives a silently stale answer.
- Never open the book through SqliteStore::create, seed_knowledge.php, followup_doctor.php or import-from-ucrm.php. Each runs migrations or sets journal_mode, so each writes. followup_doctor.php also prints phone numbers.
- The mask (9 or more digits) can eat a printed sha256 prefix. A 12-hex prefix has about a 3% chance of holding 9 consecutive digits. Print hashes in groups of four, as no-ai-tag does, or print only match / no match.
- part-e's GetOnlyCrm reuses one client, so getLastError() can be stale. A refused path returns null and pages() reports it as 'no answer'. Its refused count is printed but never folded into the exit code. pages() reports an EMPTY list as 'not a list' because range(0,-1) is [0,-1] (known). Clone the client per request, and test `$rows === []` before checking that the keys run 0..n-1.
- close_reason 'escalated' has three writers: gate 6 (actor system), the AI's ESCALATE_TO_HUMAN (actor ai, detail = model text) and a staff close (actor = a staff name, detail = their note). Only gate-6 rows carry 'the thread mentions "<w>"'. N-FW5 must select actor='system' and parse the 'closed' event's detail with an anchored regex. It must never print the AI reason or the staff note.
- N-QF11's "ucc in the recorded reason" (part-e-readings.php:1440-1447) runs LIKE '%ucc%' over ANY event of the follow-up. That also matches 'uccc', 'success' and model or staff text, so it is not a reliable denominator for N-FW5.
- Re-scanning a past closing: getMessages takes the CURRENT last 60 by sent_at. To rebuild what the gate saw, filter sent_at <= closed_at, and probably created_at <= closed_at too, before taking the 60. Rows stored later with an earlier sent_at, or a pruned or deleted conversation (wa_prune_history, WebChatGuard), make the rebuild approximate. Report how many could not be rebuilt.
- In the last 30 days every gate-6 scan used whole bodies: 5.18.107 used implode, and 5.18.108 has fullOn off. Re-scan with whole bodies plus the proposed outbound-only strip, not with own_len.
- scanForEscalation returns the FIRST listed word present. 'refund', 'court', 'complain' and others come before or after 'ucc', so 'first word that remains' after the strip can be a word that was already in the thread before. The strip's normalisation (mb_strtolower, /u) differs from the scan's (strtolower, \b without /u). The 5.18.49 TEXT and the 5.18.48 DEFAULT_NOTE contain the shorter current forms, so strip longest first.
- PluginConfig::read trims every string. The store row (kyc_config, id 0) is untrimmed and can differ from the files. webhook.php reads the store row first, while the assistant worker reads the files. N-QF6 prints the files only.
- The kept file lives on the host in /root (mode 600). The in-container reader (book-owner uid) cannot open it. The only precedent passes it as base64 in `docker exec -e`, which puts the old text on a host command line while it runs. The values are the old public tax sentences, not secrets, but it should still be stated. The kept values are trimmed PluginConfig::read values, and connection_quote_tax_line is expected to be null.
- KB 'seeded' (updated_by='seed') does not mean 'equal to the installed seed'. Compare content as well. A seeded row may be status 'disabled' (the toggle keeps updated_by). An edited row's updated_by is a person's name, so print only seed / edited. FEE_REGULATORY is absent from the 3767406 seed.
- kyc_devices is a book table, not a file. A reader looking for kyc_devices.json finds nothing, or a stale .json.migrated, and prints a false zero. Readers disagree on 'active': api/index.php counts a missing is_active as active. The retailer endpoints ignore direct mode, so docs/80's 'when direct mode is off' is true of the KYC form only.
- UcrmCatalogue::fromRecords(…, true) ignores the quoting-organization gate. Report the gate (QuoteOrganization::setting) beside direct(). Never print by_name or product_name from the catalogue records, or a staff name from a follow-up actor.
- PDO SQLite `file:` URIs with immutable have one server-side proof: sales_followup_report.php ran on a copy on 9 Nov, exit 0. no-ai-tag-readings itself has not run on the server yet.
