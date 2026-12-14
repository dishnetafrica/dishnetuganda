uCRM-side map for "client tag 19 = the assistant does not auto-reply". Read only: I edited, ran and tested nothing. Code paths are relative to b108/dishnet-hybrid-sudan/ (release/5.18.108, f8881d4). Root docs are /home/user/dishnetuganda/docs/.

ANSWER IN ONE LINE: It is possible. The plugin already reads uCRM tags, writes them, and refreshes a client on `client.edit`, and it has a working "assistant never answers" gate keyed by phone (`wa_no_ai`, 092). Three things are UNVERIFIED and need server readings first: the field name and shape of tags on this uCRM; whether tagging fires a webhook; and whether `clients?phone=` filters.

## 1. How the plugin calls uCRM

**The client class: `lib/CrmApiClient.php`**
- **Configuration.**
  - A manual override applies when both `crm_base_url` and `crm_auth_token` are set. It sends the header `x-auth-token` (:56-60).
  - Otherwise the address and key come from `ucrm.json` (`{root}/ucrm.json`, then `{root}/data/ucrm.json`). It uses `ucrmLocalUrl`, falling back to `ucrmPublicUrl`, plus `/api/v2.1`, with the header `X-Auth-App-Key: pluginAppKey` (:63-79).
- **Timeouts.** 30 s total by default (:463). `withTimeouts(connect, total)` gives a clone with shorter limits (:94-101); QuoteChase uses `withTimeouts(3,5)` in a worker (`lib/QuoteChase.php:246`).
- **Retries.** None inside `request()` (:455-489). Retries exist only in callers' own queues, for example `cron_sync.php:220-291`.
- **Errors.**
  - A transport error or an HTTP status of 400 or above returns null, with `getLastError()` (:485-487).
  - A 2xx with a non-JSON body returns `['raw'=>…]`.
  - Callers rely on null meaning failure and [] meaning a genuinely empty answer (`lib/UcrmLeadSync.php:197-216`).
- **Cache.** The client class has none.
- **SSL.** Verification is on unless `UCRM_SKIP_SSL_VERIFY=1`; `UCRM_CA_CERT` is optional (:573-582).
- **Webhook endpoint calls** exist (:499-555), but `webhooks/endpoints` answers 404 on this uCRM (docs/07-change-control.md:965-967).
- **A second, odd client.** `WaAutoReplyService::getCrm()` builds its own client from `crm_base_url` + `crm_api_key`, not from `fromUcrm` (`lib/WaAutoReplyService.php:634-646`). That is the legacy path, inert per docs/76 §X.3.

**Where a client is fetched, and the fields read**
- **`GET clients/{id}`:**
  - `webhook.php:925` (`client.add`), `:1912` (`service.suspend`, passed to the VIP check), `:2466` (`client.edit`, via `whVerified`: the posted body is never trusted);
  - `lib/DishNetTools.php:132` (the full record after identity), `:146`;
  - `lib/WaAutoReplyService.php:678`;
  - `lib/ClientInvoiceCacheRefresher.php:140`;
  - `CrmApiClient::post()` before a payment (`lib/CrmApiClient.php:118`).
- **`GET clients?direction=DESC&limit=100`:** `cron_sync.php:195`, `includes/api/api_crm_sync.php:44`.
- **`GET clients?limit=100&offset=`:** the manual admin full pull, `includes/api/api_crm_misc.php:214`.
- **Phone queries:** `clients?phone=` / `clients?search=` (section 2), `clients?query=` (`lib/EmailCustomerMatcher.php:122`).
- **Fields read:**
  - `id`, `firstName`, `lastName`, `companyName`, `username`;
  - `contacts[].phone`, `contacts[].phones[0].number`, `contacts[].email`, and top-level `phone`/`mobile`/`telephone`;
  - `isLead`, `isArchived`, `isActive`, `clientType`, `accountBalance`, `status`;
  - `attributes[]`, with `key`/`name`/`value`/`customAttributeId` (`lib/ClientSearchIndex.php:65-101`, `lib/CustomerIdentity.php:196-211`, `lib/EfrisInvoiceMapper.php:324`, `lib/PluginQuotePdf.php:111`, `includes/api/api_crm_misc.php:405-407`).

**Tag writes (the plugin does write tags)**
- `PATCH clients/{id}/add-tag/{tagId}`: `cron_sync.php:119`, `lib/KycService.php:1133`, `lib/KycCrmSync.php:286`, `includes/post/post_admin.php:846`. Tag ids are constants 52, 53 and 54 (`lib/KycService.php:35-37`).
- Nothing in the plugin calls remove-tag, reads tag definitions (`client-tags`) or filters the client list by tag.

**The tag-reading precedent (the VIP / `NO_AUTO_BLOCK` guard)**
- **`lib/StarlinkBlockService.php:1017-1076`.**
  - Explicit id list first: `starlink_block_vip_clients`.
  - Then tag id `starlink_block_vip_tag_id` (default 84), then the name `starlink_block_vip_tag_name` (default `NO_AUTO_BLOCK`), case-insensitive (:1037-1038, :1064-1067).
  - It reads `$freshClient['tags']` (:1043). Otherwise it reads `ucrm_clients_cache` `tags` (:1045-1050). A cache error fails open (:1052-1057).
  - Tag 84 is on the South Sudan CRM (`crm.dishnetafrica.com`, :1036), not Uganda's.
- **Live use:** `service.suspend` fetches `clients/{id}` and passes it in (`webhook.php:1912`, `:1952`, `:2051`).
- **Three other copies read a different field first:** `$c['attributes'] ?? $c['tags'] ?? $c['clientTags']`.
  - `lib/StarlinkBlockBridge.php:304`. This is the local fallback, used only when `StarlinkBlockService` is unavailable (:283-290).
  - `includes/api/api_crm_misc.php:2412`, which also accepts `tagId`/`tagName` (:2414-2415).
  - `tabs/admin/starlink_suspensions.php:252`, ordered attributes, then clientTags, then tags.
  - `tabs/support/customer_lookup.php:30` reads `tags[].name`.

**What the code knows of the real field name**
- **FINDING (latent bug).** Everywhere else the code treats `attributes` on a client as uCRM custom attributes (`key`/`name`/`value`/`customAttributeId`): EfrisInvoiceMapper:324, PluginQuotePdf:111, `includes/widgets/fiber_status.php:43`, api_crm_misc:405. So `attributes ?? tags` never reaches `tags` when the client JSON carries an `attributes` key, even an empty one. An id match could then hit a custom-attribute row instead.
- **UNVERIFIED in the repository:** whether this uCRM returns tags as `tags`, and with which element keys (`id`, `name`?).
  - No test fixture, docs record or measured key list exists.
  - docs/45-crm-notification-communication-audit-2026-09-30.md:90 marks the VIP path "Prod NV" (not verified in production).
  - Whether the LIST endpoint (`GET clients?…`) includes tags at all, or only `GET clients/{id}`, is also UNVERIFIED.
- **Readings that would establish it (read only).**
  - Extend root `scripts/part-e-readings.php`, which already has a GET-only wrapper allowing `clients` (:57-68) and paging (`pages()`, :73-92).
  - Print the union of top-level keys over the client list, whether `tags` and `attributes` are present, the key set of `tags` elements, the count of clients whose tags include id 19, and the `name` seen with id 19. No names or phones.
  - Then the same for one `GET clients/{id}` of the tagged client.

## 2. Phone to client, and client to phones

**Client to phones.** The plugin never calls a contacts endpoint. Phones come from the client object: top-level `phone`/`mobile`/`telephone` and `contacts[].phone`/`mobile` (`CustomerIdentity::phonesOf`, `lib/CustomerIdentity.php:196-211`). The index builder adds a `contacts[].phones[0].number` fallback (`lib/ClientSearchIndex.php:74-82`).

**The strict rule: `lib/CustomerIdentity.php:126-191` (`resolve`)**
- Matching (:103-117):
  - the last 9 digits must be exactly equal;
  - the country code must agree when both numbers state one;
  - fewer than 9 digits gives UNUSABLE;
  - every candidate is collected, and two or more gives AMBIGUOUS: never first-match-wins.
- **Source 1:** the local `client_search_index`, which holds one phone per client.
- **Source 2:** always the API, `clients?phone=<last9>&limit=25`, else `clients?search=`. Results are re-checked; the API is treated as a shortlist (:157-177).
- Used by `WaAutoReplyService::lookupCrmClient` (`lib/WaAutoReplyService.php:666-686`).

**The path the Uganda assistant actually uses: `DishNetTools::identifyCustomerByPhone`**
- Location: `lib/DishNetTools.php:67-139`, called at `workers/AiReplyWorker.php:543`.
- Local index first. The API (`clients?phone=` then `?search=`, limit 10, `contacts[].phone` only) is tried **only when the index found nothing** (:89-109). The same `CustomerIdentity::same` rule applies (:571-577).
- Ambiguous gives `found:false, reason:ambiguous`. Identified fetches the full `clients/{id}`, and `normaliseCustomer` keeps it as `_raw` (:592-603).
- So, when identified, the worker already holds the full uCRM record, including whatever tag field exists, with no extra call.
- The default 30 s timeout applies to these calls (`fromUcrm` at :666-676).
- **Ordering matters:** the existing assistant-off gate `noAiHolds()` runs at AiReplyWorker:247, **before** identity at :543.
- The loose legacy matching is gated by `tools_legacy_phone_match`. Its warning in `manifest.json:124-126`: it "can identify the WRONG customer and disclose their balance".

**Weaker matchers to avoid for a gate**
- **`lib/LeadMatcher.php:28-46`:** last 9 digits, no country code, first match wins. It runs over local `leads.json`, not uCRM.
- **`client_search_index.phone_norm`** (last 9 digits, `lib/ClientSearchIndex.php:54-58`), with `LIMIT 1` / `LIMIT 5` lookups: `includes/api/api_public.php:63`, `lib/KycService.php:637`, `includes/api/api_retailer.php:471`, `lib/KycCrmSync.php:573`.
- **Conversation links `wa_conversations.crm_client_id` with `crm_link_method`** (`lib/ConversationService.php:73-95`, :380-385):
  - `phone_tail` and `bulk_rematch` come from a last-9 map in which the last writer wins on a collision (`cron_wa_sync.php:216-226`, `includes/api/api_whatsapp.php:418-431`, `:620-627`);
  - `ai_identified` comes from the strict path (AiReplyWorker:566-569).
- **`UcrmLeadSync::findByPhone`** (`lib/UcrmLeadSync.php:191-240`): last 9 against `contacts[].phone`; ambiguous is refused.

**UNVERIFIED:**
- whether uCRM honours `clients?phone=` (the code falls back to `search` and re-checks everything);
- the phone form uCRM contacts hold (local or international).

The `wa_no_ai` form is international digits. The converter is `NoAiList::convert` (`lib/NoAiList.php:51-73`), used the same way as WinBack (docs/76 §X.3).

## 3. uCRM webhooks

**Entry and authentication**
- Entry: `public.php?page=crm_webhook`, which requires `webhook.php` (`public.php:835-839`). The legacy `page=webhook` route is also accepted (`lib/WebhookRegistrar.php:39-42`).
- Optional `crm_webhook_key`, or plaintext `webhook_secret` in `X-Crm-Key` (`webhook.php:799-832`). On Uganda the endpoint has no secret field, so `crm_webhook_key` stays unset; every entity is re-read from uCRM (docs/07-change-control.md:967-973).

**Production endpoint, as read by the operator** (docs/07:956-971): Active, **Any event**, Verify SSL on. uCRM sends the old format, `changeType` `insert`/`edit`/`invitation` plus the entity name. The plugin normalises that to `client.add`/`client.edit` (`webhook.php:835-889`).

**Handled events** (the switch starts at `webhook.php:907`):
- test (:909);
- `client.add` (:919);
- `invoice.add` (:1046), `payment.add` (:1241);
- `service.add` (:1698), `service.suspend` (:1889), `unsuspend`/`activate`/`suspend_cancel` (:2095), `postpone` (:2309), `service.end` (:2428);
- `client.edit` (:2456);
- `quote.approve` (:2607), `job.add` (:2646), `ticket.add` (:2786), `invoice.draft_approved` (:2822), `quote.add` (:2920), `credit_note.add` (:3425), `client.message` (:3470), `near_due` (:3513), `overdue` (:3587), `payment.delete` (:3663);
- `invoice.edit`/`delete` and `payment.edit` (:3835);
- `client.delete`/`archive`/`invite` and `invoice.add_draft` (:3896);
- `service.edit`/`credit_card.add` (:3932);
- `job.edit`/`delete` (:3942).

Registrar list: `REQUIRED_EVENTS` (`lib/WebhookRegistrar.php:50-58`).

**Queueing.** uCRM events are handled **synchronously in the request**, not queued. Only Splynx events go to the EventBus (`webhook.php:767-782`). A few handlers emit follow-ups (`efris.submit`, :1086). `cron/event_processor.php` (master interval 30 s, `cron/master.php:161`) consumes the EventBus. On Uganda it leaves `ai.reply`, `ai.media`, `ai.voice_ack`, `crm.lead.sync` and `wa.no_ai_alert` to the workers (:63).

**`client.edit` today** (`webhook.php:2456-2604`):
- Fresh `GET clients/{id}` (:2466).
- Replaces that client in `ucrm_clients_cache` and upserts `client_search_index` (:2467-2489).
- Its comment says it does this so tag changes such as `NO_AUTO_BLOCK` are visible at once (:2461-2465). That is an assumption, not a measurement.
- It then answers early when no KYC application matches (:2502). New tag logic must sit before that line.
- `client.add` also does a fresh GET and an index upsert, but no cache write (:919-929).

**Does a tag change arrive as an event? UNVERIFIED.** No code, doc or log shows uCRM firing `edit` when a tag is added or removed, whether from the UI or from `add-tag`. Production does show `edit` firing on client creation (docs/07:957-960).
- **Reading:** a staff member adds, then removes, tag 19 on a test client. Then read uCRM's System → Webhooks → Request log (the view the operator used before, docs/07:956-963), or the plugin's `{data}/webhook_log.json`. That log is written by `whLog` (`webhook.php:141-160`), keeps the last 300 entries, and records "Received UCRM webhook: client.edit" with `entity_id` at :904.
- Whether uCRM retries a failed delivery is NV (docs/45:361).

**Cadence available for a periodic sync**
- `cron/master.php` is the single scheduler. It runs from a crontab line if one is installed (:16-17), from `main.php` on uCRM's roughly 5-minute heartbeat (`main.php:265-275`), and from the admin-page piggyback at most every 300 s (`public.php:2211-2221`).
- It has a 300 s budget (`master_budget_seconds`, :106-107), per-job intervals (:150-311), and a 60 s per-job time limit (:395-398).
- A new Uganda-only job follows the pattern `'uganda' => true, 'flag' => '<switch>'` (:308-311, gating at :331-337).
- Relevant existing jobs: `crm_sync` 60 (:167); `ai_reply` 60 (:194); `event_processor` 30.
- The main.php comment says master runs "about every five minutes" (`main.php:439-440`). Which driver production actually has is UNVERIFIED here.

## 4. Local mirrors of uCRM clients (SQLite `plugin.sqlite3`)

**`ucrm_clients_cache`**
- One JSON blob row holding the raw client objects (BLOB_TABLES, `lib/SqliteStore.php:119-123`). A save deletes and rewrites the whole blob (:423-450).
- If uCRM sends tags, they are carried as sent.
- **Not a full mirror:**
  - The nightly full pull never worked and was retired (`main.php:432-447`).
  - The delta (`cron_sync.php:184-218`, at most every 120 s) fetches only `clients?direction=DESC&limit=100`. `$modifiedSince` is computed at :194 and never used, so only "the first 100 clients of uCRM's own order" refresh (main.php:440-442). The same 100 come from `bg_client_sync` (`api_crm_sync.php:14-61`, 90 s throttle).
  - Single clients are refreshed by `client.edit` (webhook.php:2467-2480) and `ClientInvoiceCacheRefresher` (:140-154).
  - The full pull is the manual admin `ucrm_pull_sync` (`api_crm_misc.php:198-225`).
- So a tag on an older client reaches the cache only through `client.edit`, which is UNVERIFIED for tag changes.

**`client_search_index`**
- Structured table: id, name, phone (one, the first contact's), `phone_norm` (last 9), service, email, `is_lead`/`is_archived`/`is_active`/`client_type`/`has_service`/`has_invoice` (`lib/ClientSearchIndex.php:27-36`, :86-100).
- **No tag column.** Written by `cron_sync.php:509-518` and by the webhook's `client.add`/`client.edit` upserts.

**`wa_conversations.crm_client_id`** plus the link method (above).

**`wa_no_ai`** (migration 092, `migrations/092_wa_no_ai.sql`)
- Phone-keyed (international digits); `added_by` is required; rows are lifted, never deleted (triggers); a unique index on active phones.
- Read by `NoAiList::listedId()` (`lib/NoAiList.php:89-98`) in every automatic sender:
  - `evo_webhook.php:396-420` (alert);
  - `workers/AiReplyWorker.php:247` / :2060-2072 (reply), :2090-2109 (`onDead`), :2112-2125 (voice acknowledgement);
  - `workers/MediaWorker.php:390`;
  - `cron/followup_send.php:183`, `lib/QuoteChase.php:413`, `lib/WinBack.php:107`, `lib/OfferAudience.php`, `cron/followup_scan.php`;
  - `cron/wa_watchdog.php:87`.
- A read error fails towards fewer messages (docs/76 §X.5).

## What this means for the design

1. The cheapest live check: inside AiReplyWorker after identity (:543 onwards), read the tag from `$ctx['customer']['_raw']` (already the fresh `clients/{id}`). It covers only an identified customer, it sits after the :247 gate, and it reaches no other sender.
2. Covering every sender would mean syncing tag 19 into `wa_no_ai`: `client.edit` adds or lifts rows for every contact phone of the client, plus a periodic master job paging `clients` as a backstop, because the cache is partial and the event is UNVERIFIED. Constraints:
   - `added_by`/`lifted_by` must be non-empty;
   - a lifted row stays, so a re-tag adds a new row;
   - phones go through `NoAiList::convert`, and refusals need handling;
   - a sync-added row must not lift a row staff added by hand;
   - a phone shared by two clients, one of them tagged, needs a rule.
3. Match the tag by id 19 first and by name as a fallback. Never read `attributes` first: that is the latent bug above. Never resolve the client with `LeadMatcher`, `phone_norm LIMIT 1`, or `phone_tail`/`bulk_rematch` links.
4. **Readings needed before building:**
   - (a) the tag field name and shape, on the list and on `clients/{id}`;
   - (b) whether `attributes` is present;
   - (c) whether tagging fires `edit`, from uCRM's Request log;
   - (d) whether `clients?phone=` filters;
   - (e) the form of contact phones.

   (a), (b), (d) and (e) can be added to root `scripts/part-e-readings.php`'s GET-only reader. (c) is an operator reading in the uCRM UI plus `webhook_log.json`.