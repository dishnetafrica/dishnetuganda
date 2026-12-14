# Part XT: a uCRM client tag "No Auto Reply" stops the assistant (design, draft 2, 14 December 2026)

**Status:** DESIGN ONLY. Nothing is built, and nothing changes on the server or in uCRM.
- Draft 2 applies all 19 problems found by review 1. §XT.8 records each problem and how it was resolved. Four of them changed the design, not only the wording: the failure direction (§XT.3.1), "lifts only in the job" (§XT.4.4), the alert's recipient (§XT.4.9) and N-XT5 (§XT.6).
- Part XT is proposed for **5.18.109**. 5.18.108 is Part QF alone, by the owner's word (`docs/77-uganda-quotation-fields-5-18-108-design.md:3-7`; `docs/07-change-control.md:17432`).
- It is for Uganda only. Every new behaviour sits behind a switch that is off at the deploy. South Sudan stays byte for byte as it is.
- §XT.6's readings come before the build. Several facts the design depends on cannot be settled from the code. They are marked **UNVERIFIED** wherever they are used.

**Asked for** (the owner, 14 Dec, paraphrased): in uCRM (`crm.dishnetuganda.com`) the owner created a client tag "No Auto Reply" (the uCRM page `…/crm/system/other/client-tags/19`) and put it on a client. They want this: "if we put this tag, our AI does not auto-reply".

**Paths.**
- `R/` is `dishnet-hybrid-sudan/` in `release/5.18.108`. The design was read at `f8881d4`. The branch now stands at cut 3, `3767406`, which differs from `f8881d4` only in `tests/fixtures/r108_revert.php`, so every line number outside `tests/` is unchanged. Where 5.18.109's other parts move a line, the build re-anchors on the text, never on the number.
- Paths that start `docs/` or `scripts/` are from the repository root.
- "D76" is `docs/76-uganda-quotation-quoted-no-ai-week-5-18-107-design.md`.

**Names.**
- "The tag" is the uCRM client tag the owner named "No Auto Reply". Its id is 19 by the owner's URL; N-XT1 confirms it.
- "A tagged client" is a uCRM client that carries the tag.
- "Part X's list" is `wa_no_ai`, migration 092.
- "A read" is one uCRM answer the plugin could use: a list page that is a list, or a client record whose `id` is the client asked for.
- No client, name or phone number appears in this document.

---

## XT.1 The answer

**Yes, it is possible, and most of it already exists.**
- 5.18.107's Part X has been live on Uganda since 30 Nov. It was pushed that day (`docs/07-change-control.md:17273`) and deployed the same day (`:17281`). For a number on its list it already does everything the owner asks for:
  - no AI reply, no voice acknowledgement, no follow-up, no quote chase, no offer and no win-back;
  - invoices, receipts and reminders still go;
  - the salesperson is told when the number writes in.
- What Part X lacks is the link from a uCRM tag to the numbers it should hold. Part X is keyed by phone only, and its only writers are two admin staff screens.
- The plugin can already read a client's tags: the VIP guard does it (`R/lib/StarlinkBlockService.php:1017-1076`). It can also re-read a client when uCRM says the client changed (`R/webhook.php:2456-2489`).

**The recommended design, in one sentence:** a sync-owned second list, `wa_no_ai_tag`, holds the exact numbers on a tagged client's own contacts, and every place that reads Part X's list today reads it too:
- the `client.edit` and `client.add` webhooks may **add** rows at once, but never lift one;
- a periodic job reconciles every client, retries every read that failed, and is the **only** place a row is lifted, after a confirming read and under a mass-lift guard;
- it never deletes, and never touches the numbers staff added;
- the assistant's behaviour for a held number is exactly Part X's;
- uCRM is never called while a message is being answered.

**What it cannot promise.** The tag takes effect from the last successful read of uCRM. A client tagged while the plugin cannot read uCRM is **not** held until a read succeeds (§XT.3.1). After 2 hours of failed reads, staff get one alert a day telling them to use Part X's list meanwhile.

**What the owner can do today, with no code:** add the tagged client's number(s) on Engage → WhatsApp → AI setup → "Numbers the assistant never answers" (`R/tabs/engage/wa_ai_setup.php:1156-1169`). It works at once. Those entries stay valid after Part XT ships, because the sync never touches staff rows (§XT.4.6).

---

## XT.2 What exists to build on

### XT.2.1 Part X's list (migration 092)

**The table.** `wa_no_ai` (`R/migrations/092_wa_no_ai.sql:13-28`) has:
- `id`;
- `phone`: international digits, no `+`, 10–15 digits, no leading 0 (`:23`);
- `reason`: optional, at most 200 characters;
- `added_by`: required, not blank (`:25`);
- `added_at`, `active`, `lifted_by` and `lifted_at`.

**Its rules:**
- A unique index on `phone` among active rows (`:29`) means one active row per number.
- Rows are never deleted (`:31-32`).
- What was added is fixed (`:33-34`). That trigger names its columns: `id, phone, reason, added_by, added_at`.
- A row is lifted once and stays lifted (`:35-37`). That trigger names `active, lifted_by, lifted_at` only.
- The self-check expects 5 objects (`:48-50`). The file's construction rules for trigger bodies are at `:5-10`.

**What it does not know.** Nothing in it knows a uCRM client or a tag:
- there is no client id, no source and no sync;
- `reason` is free text, and `added_by` is a staff name (`:16-17`);
- D76 only says "The list covers every channel" (D76:854) and that staff "type the real number on the AI setup screen" (D76:888).

**The phone form.** `NoAiList::convert()` (`R/lib/NoAiList.php:51-71`):
- it runs `PhoneNumber::international` with the tenant and removes the `+` (`:55-59`);
- for Uganda (dial code 256, nine national digits), a `0` after 256 is dropped and any other length is refused (`:62-69`);
- a foreign number is kept as typed;
- a number it cannot read is refused, never stored as raw digits (`:56-57`).

**Matching.** `listedId()` (`R/lib/NoAiList.php:89-98`):
- it removes non-digits, then requires **exact equality** with an active row;
- there is no last-9-digit fallback;
- it **throws** when the list cannot be read.
- `anyActive()` (`:101-106`) and `activePhones()` (`:109-116`) read the same table. Today `anyActive()` has one caller, the win-back (`R/lib/WinBack.php:109`), and `activePhones()` has one, the watchdog (`R/cron/wa_watchdog.php:87`).

**The writers:**
- `add()` is idempotent and refuses a blank `by` (`:122-144`).
- `lift()` works by row id (`:147-154`).
- They are called only from the AI setup screen (`R/tabs/engage/wa_ai_setup.php:305-340`) and the Inbox toggle (`R/includes/api/api_whatsapp.php:43-92`). Both are in effect admin-only (`R/lib/WhatsAppAccess.php:55-63`, `:82`, `:103-110`).

### XT.2.2 Where Part X holds a number (every site re-reads the list; there is no cache)

| Site | Source | A listed number | The list cannot be read |
|---|---|---|---|
| Arrival, step 8b1 | `R/evo_webhook.php:392-421` | one `wa.no_ai_alert` event | no alert; one log line without the phone (`:418-420`) |
| AI reply, before the brain | `R/workers/AiReplyWorker.php:247`, `:2060-2072` | settled done, no model call, nothing sent | throws; the attempt is counted |
| The alert event | `:2075-2089` | the alert under `no_ai:<row>` | — |
| `onDead` | `:2092-2109` | no hand-over; one alert | no hand-over; one central alert `no_ai_unreadable:conv:<id>` |
| Voice acknowledgement | `:2112-2126` | skipped | skipped |
| Voice notes | `R/workers/MediaWorker.php:380-406` | no `Handover::escalate` | no hand-over; one central alert `no_ai_unreadable:media:<id>` |
| Enquiry follow-up scan | `R/cron/followup_scan.php:85` | left out in the SQL | the statement fails; nothing is opened |
| Follow-up send | `R/cron/followup_send.php:177-193` | the draft is closed | the draft is held and stays approved |
| Quote chase | `R/lib/QuoteChase.php:110-116`, `:393-401`, `:409-416` | `chase_hold='no_ai'`, never chased again (`:101`) | the quotation waits; a draft is held |
| Offers | `R/lib/OfferAudience.php:159-166`, `:175` | excluded | `audience_unreadable:no_ai` stops the start and the send |
| Win-back | `R/lib/WinBack.php:61-74`, `:103-114` | skipped; it reads only the client's first contact phone (`:61-63`) | skipped (`:111-113`) |
| Watchdog | `R/cron/wa_watchdog.php:80-97` | not paged | **nothing filtered; pages as before** (`:93-94`) |

So an unreadable list holds every Uganda customer's **messages**, as D76 §X.5 decided (D76:955-987). It does not silence the watchdog's page, because paging staff is not messaging a customer (D76:952-953). The webhook raises no alert for it; the workers' own checks cover the replies.

**Still sent** (D76 §X.3, D76:923; `R/tabs/engage/wa_ai_setup.php:1158-1161`):
- invoices, receipts and payment reminders;
- anything staff send or trigger, including `cron_quote_wa.php` and the `client.add` welcome (`R/webhook.php:975-1017`; the text is built at `:1000`, sent at `:1005` and logged at `:1011`).

**Staff see:**
- The message stays in the Inbox, unread. A listed number is never handed over, so `needs_human` is never set and the chat is never marked "Needs Reply". That is D76 §X.3–§X.4's rule: "Never `Handover::escalate`" (D76:899, :954). Decision X-O1 (D76:2166) is a different rule: it covers only the unreadable list, where an event that dies is not marked red.
- One alert goes, by `NoAiAlert::listed` (`R/lib/NoAiAlert.php:48-59`). The recipient is the first of (`:78-113`):
  - the line owner;
  - the conversation's lead (`:91-96`), else **`LeadMatcher::find` by phone** (`:97-100`): the first open lead whose last nine digits match (`R/lib/LeadMatcher.php:27-48`);
  - the central number.
- The key is `no_ai:<row>` (`:36-40`). The cooldown is `no_ai_alert_cooldown_hours`, default 3 (`:24-34`).

**The switch.** There is none: "The list itself is the switch" (D76:988).

### XT.2.3 The VIP tag precedent

`StarlinkBlockService::isVipClient` (`R/lib/StarlinkBlockService.php:1017-1076`) checks, in this order:
- an explicit client-id list (`:1021-1028`);
- the tag id `starlink_block_vip_tag_id`, default 84 (`:1037`);
- otherwise the tag name `starlink_block_vip_tag_name`, default `NO_AUTO_BLOCK`, compared case-insensitively (`:1038`, `:1066-1067`).

**Where it reads tags:**
- It reads `tags` from the fresh client when that record's `id` is the client's (`:1042-1043`), else from `ucrm_clients_cache` (`:1046-1050`).
- An absent field reads as no tags (`?? []`, `:1043`). A cache error fails open (`:1052-1057`).
- Its comment reads "Production tag (DishNet CRM): crm.dishnetafrica.com/…/client-tags/84" (`:1036`). The comment names no country. That `crm.dishnetafrica.com` is South Sudan's CRM comes from the platform document (`R/docs/00-MUST-READ-DISHNET-PLATFORM.md:88-90`). Tag ids are per CRM.

**Unproven in production.** docs/45 marks this path "Prod NV", not verified in production (`docs/45-crm-notification-communication-audit-2026-09-30.md:90`).

### XT.2.4 How a client's tags reach the plugin

**`client.edit`** (`R/webhook.php:2456-2489`):
- It re-reads the client from uCRM, never trusting the posted body (`:2466`).
- `whVerified` (`:697-703`) ends the request with 200 "skipped" when that read returns null. It catches **only** null.
- It refreshes that client in `ucrm_clients_cache` and the search index, but only when the answer's `id` is the client's (`:2467`).
- Its comment says this is "so any tag changes … are visible immediately" (`:2461-2465`). That is an assumption, not a measurement (§XT.6, N-XT5).
- It returns early when no KYC application matches (`:2500-2503`). New logic must sit before that.
- When an application **does** match, and uCRM's `isLead` is false while the application's `is_lead` is true, it sends a "Lead Converted!" WhatsApp to the agent and a "Welcome to DishNet!" WhatsApp to the customer (`:2531-2577`; sends at `:2558`, `:2572`). This matters for any deliberate tag change (§XT.6.2).

**`client.add`** also re-reads the client (`R/webhook.php:925`) and upserts the index (`:928`). It then checks for a duplicate phone, alerting the admin (`:937-973`). It sends the welcome (`:975-1017`) and, with `identity_enabled`, reserves a DishNet e-mail identity (`:1024-1040`).

**Whether uCRM delivers an event again** after an answer of 200 "skipped" is UNVERIFIED. docs/45 records "Whether uCRM retries or redelivers: **NV**" (`docs/45-crm-notification-communication-audit-2026-09-30.md:361`). An answer of 200 suggests it will not. So a `client.edit` whose re-read fails is, today, simply lost.

**The uCRM endpoint** sends "Any event", read by the operator in the uCRM UI (`docs/07-change-control.md:963-969`).

**Handling is synchronous.** uCRM events are handled inside the request; only Splynx events are queued (`R/webhook.php:767-782`).

**The cache is partial.** It is refreshed in these places:
- the delta sync, for the first 100 clients of uCRM's own order (`clients?direction=DESC&limit=100`; `R/cron_sync.php:184-206`; `R/includes/api/api_crm_sync.php:43-56`);
- `client.edit`, for that client (`R/webhook.php:2467-2489`);
- `ClientInvoiceCacheRefresher::refreshClientRecord` (`R/lib/ClientInvoiceCacheRefresher.php:134-154`), which re-reads the whole client on `invoice.add` (`R/webhook.php:1225`), `payment.add` (`:1632`), and the block for `service.outage`, `invoice.edit`, `invoice.delete` and `payment.edit` (`:3835-3887`);
- `ReportingService::refreshFromUcrm`, which pulls `clients?limit=1000` only into an **empty** cache (`R/lib/ReportingService.php:441-446`);
- the manual admin full pull (`R/includes/api/api_crm_misc.php:198-225`).

`main.php`'s own comment says the same: "the webhook and ClientInvoiceCacheRefresher refresh the clients they touch" (`R/main.php:440-445`). So a tag on an older client reaches the cache only when uCRM sends an event that touches that client, or on a manual pull. The cache stays partial, and option D stays rejected.

**The client class** (`R/lib/CrmApiClient.php`):
- its default timeout is 30 s (`:463`); `withTimeouts()` makes a shorter clone (`:94-101`);
- it never retries;
- a transport error returns null (`:486`), and so does any HTTP status of 400 or above (`:488`);
- **a 2xx answer that is not JSON returns `['raw' => …]` (`:489`)**, which is not null.

**The scheduler** (`R/cron/master.php`):
- It runs on uCRM's roughly five-minute heartbeat (`:105-108`; `R/main.php:263-276`).
- Master stops **dispatching** once its deadline passes (`:329`), but it never stops a job that is already running. Its per-job `set_time_limit` (`:399-400`) counts CPU time, not waiting (`R/lib/JobBudget.php:5-9`). A job that waits on uCRM can therefore run far past 60 s of wall time and past `master_budget_seconds` (`:109-110`).
- Jobs that wait on the network bound themselves with `JobBudget::seconds(own, $_m_deadline, now)`, as `quote_chase` does (`R/cron/quote_chase.php:41`). They check `JobBudget::mayStart($until, seconds)` before each uCRM call, as the quote chase does before each GET (`R/lib/QuoteChase.php:240`).
- A Uganda job behind a switch is one line in the job table (`:308-311`), gated at `:337-342`. The 5.18.104 jobs stand last on purpose, so a slow cycle defers them and never the jobs before them (`:302-305`).

### XT.2.5 Phone to client: why the hold needs none

The plugin has strict and loose matchers.
- **Strict.** `CustomerIdentity::resolve` (`R/lib/CustomerIdentity.php:127-191`) uses `same()` (`:105-117`):
  - the last 9 digits must be exactly equal;
  - the country code is compared **only when both numbers state one**. A number with no country prefix, including one written with the trunk 0, agrees with any country (`:88-97`, `:114-115`);
  - two candidates are AMBIGUOUS.
- **Loose matchers**, unsafe for a gate:
  - `LeadMatcher` takes the first open lead on the last 9 digits (`R/lib/LeadMatcher.php:27-48`);
  - `client_search_index.phone_norm LIMIT 1`;
  - the `phone_tail` and `bulk_rematch` conversation links, where the last writer wins (`R/cron_wa_sync.php:216-226`).
- The manifest warns that loose matching "can identify the WRONG customer and disclose their balance" (`R/manifest.json:124-126`).

**Part XT goes the other way, from the client to its own phones.** The sync reads the tagged client's own contact phones and stores each one exactly. When a message arrives, its sender number is compared by exact equality. The hold never looks a client up from a phone.

**The alert is a separate matter.** Part X's alert recipient can fall back to `LeadMatcher` (`R/lib/NoAiAlert.php:97-100`). Part XT's tag rows do not use that fallback (§XT.4.9).

### XT.2.6 A latent defect found while mapping (recorded, not fixed here)

**Three readers look in the wrong place first.** They read `$client['attributes'] ?? $client['tags'] ?? $client['clientTags']`:
- `R/lib/StarlinkBlockBridge.php:304`;
- `R/includes/api/api_crm_misc.php:2412`;
- `R/tabs/admin/starlink_suspensions.php:252`, which reads attributes, then clientTags, then tags.

**Why that is wrong.** Elsewhere the code treats a client's `attributes` as uCRM custom attributes (`R/lib/EfrisInvoiceMapper.php:324`; `R/lib/PluginQuotePdf.php:111`). So when a client record carries an `attributes` key, even an empty one, these readers never reach `tags`, and an id match can hit a custom attribute. Whether uCRM returns `attributes` on a client is UNVERIFIED (N-XT2).

**The rule for Part XT:** it never reads `attributes` for tags. It reads only the one field N-XT2 names.

---

## XT.3 The options

| | A: ask uCRM per message | A′: use the identity the worker already fetched | B: sync into Part X's own table | **C: a sync-owned second list (recommended)** | D: use the conversation's uCRM link, or the cache |
|---|---|---|---|---|---|
| **How** | Every holding site resolves the sender to a client, then reads its tags (with a cache) | After `identifyCustomerByPhone` (`R/workers/AiReplyWorker.php:543`), read the tag from `_raw` | Webhook and job add and lift rows in `wa_no_ai`, marked with their source | Webhook adds and job adds and lifts in `wa_no_ai_tag`; `NoAiList` reads both tables at every site | At message time, check the tag of `wa_conversations.crm_client_id` or of the cached client |
| **Tag to effect** | Immediate; the cache TTL with a cache | Immediate | Seconds with the webhook (N-XT5); else up to the job's cycle | Additions: the same as B. Removals: the job's next run | Depends on the link or cache freshness |
| **uCRM cannot be read** | Either the whole assistant goes silent, or tagged clients get replies: both wrong | The identity fails, so a tagged client gets a reply | Last read state kept; nothing lifted; a tag added meanwhile is **not** held until a read succeeds | The same as B, with the pending re-reads and the alert of §XT.3.1 | Stale |
| **Load** | 1–3 uCRM calls per message, and per recipient for offers and follow-ups | None extra | One GET per 100 clients per job run (or per client, §XT.4.4); the webhook adds none | The same as B, plus one confirming GET per lifted client | None |
| **Wrong customer** | Phone-to-client resolution on every message (last 9 digits, shared phones, ambiguity) | The strict path, but only for replies; an ambiguous sender is not held | None: client to its own phones | None: client to its own phones | **Loose links** (`phone_tail`, last writer wins) |
| **Covers** | Only the sites given a uCRM call | Replies only; typing is already shown (`:313` before `:321`); no voice acknowledgement, media, follow-ups or offers | Every Part X site | Every Part X site | Only the sites changed |
| **Schema** | None, plus a cache store | None | ALTER of a live table, a new unique index, a recreated trigger | **Three new tables; 092 untouched** | None |

**A is rejected on the outage question alone.**
- If A fails closed, every uCRM slowness first waits a timeout (30 s by default, `R/lib/CrmApiClient.php:463`), then silences the assistant for every Uganda customer.
- If A fails open, a tagged client gets AI replies exactly when uCRM cannot be read.
- It also puts uCRM calls on every message, and resolves a client from a phone on every message, which is the direction that mismatches.

**A′ is too narrow.**
- It runs after the "typing…" indicator (`R/workers/AiReplyWorker.php:313`, then `:321` and `:543`), so a tagged client would see typing, then nothing.
- It misses the voice acknowledgement, media hand-over, follow-ups, quote chase, offers, win-back and the watchdog.

**B fights Part X's own rules.**
- `idx_wna_active` allows one active row per phone (`092:29`). So:
  - a staff row and a tag row cannot coexist;
  - two tagged clients cannot share a number;
  - a tag row would make a later staff "Add" answer `already` (`R/lib/NoAiList.php:133-134`), and untagging would then lift what the staff member meant to keep.
- The fix replaces a live table's unique index and recreates `wna_identity_fixed`. That trigger names its columns (`092:33`), so new columns are unprotected until it is recreated.
- The Inbox "Assistant on" would lift a tag row that the sync re-adds minutes later.

**D is rejected.** Conversation links come from loose matchers (§XT.2.5). The cache is partial (§XT.2.4).

**C is recommended.**
- Part X's table, screens and meaning are unchanged. The tag gets its own rows, which only the sync writes and lifts.
- The effect is identical at every site, because every site already goes through `NoAiList` or one of two SQL lines.
- uCRM is never on the message path.
- Staff and tag entries are independent: a staff entry survives untagging, and the sync can never lift it.

### XT.3.1 Failure direction, decided

**The rule: the tag takes effect from the last successful read of uCRM.** Adding late is the only unsafe delay. Lifting late is harmless: a client stays held a little longer.

1. **The message path reads only local tables.** If those tables cannot be read, each site does what Part X does today (§XT.2.2, last column): every customer's messages are held, the watchdog still pages, and the webhook raises no alert. This is Part X's rule, unchanged (D76:955-987).
2. **When the sync cannot read uCRM, it changes nothing.** No row is added or lifted. A client already held stays held. An untagged client stays answered.
3. **A tagged client added while the plugin cannot read uCRM is NOT held until a read succeeds.** The plugin's reads can fail while staff still use uCRM's own screens:
   - any transport error, or any HTTP status of 400 or above, returns null (`R/lib/CrmApiClient.php:486`, `:488`);
   - so a revoked or narrowed app key, a timeout (`withTimeouts`, `:94-101`; 30 s by default, `:463`), a rate limit or a uCRM error each looks like "cannot read";
   - a tag added in the uCRM screens during such a failure is not seen. Until a read succeeds, that client keeps getting AI replies.
4. **The mitigations. All three are in this design, and they are all it claims:**
   - **(a) A failed re-read is recorded and retried.** When the webhook's re-read of a client fails, the client id goes into `wa_no_ai_tag_pending` (§XT.4.1, §XT.4.3) before `whVerified` answers "skipped". Every job run re-reads the waiting clients until each one reads. This closes the gap of §XT.2.4: without it, a lost `client.edit` is lost for good.
   - **(b) The job's reconcile catches up after any outage.** Each run continues a full pass over uCRM's clients (§XT.4.4). The time to catch up is one full pass, which depends on how additions can be found (N-XT3, N-XT4b). If neither the list nor a tag filter carries the tag, the backstop is a slow sweep of one GET per client. Its limit is the length of one sweep, which may be hours (§XT.4.4 (c)).
   - **(c) Staff are told.** When the sync's reads have failed for longer than `no_ai_tag_read_fail_hours` (default 2), the central number gets **one alert a day**. It names the tag sync and tells staff to put the client's number on Part X's list meanwhile (§XT.4.12).
5. **The interim is always available.** Staff can add the number on Part X's list at once (§XT.1).
6. **Every lift happens in the job.** Before a lift, a second read of that one client, just before the lift, must still show the client untagged (or the number gone). The lift also runs under the mass-lift guard (§XT.4.4). The webhook never lifts.
7. **What a read must show before a lift.** The record's `id` must be the client's, and it must carry a readable tag list without the tag. A missing field, a refused page, a timeout or a `['raw' => …]` answer is never read as "untagged" (§XT.4.2).

**What this does not cover, stated plainly.** If master does not run at all, neither the retries nor the alert happen (§XT.4.12). If `alert_whatsapp` is empty, the alert is recorded and not sent (`R/lib/AlertService.php:64-69`). The screen still shows the state.

---

## XT.4 The recommended design (C) in detail

### XT.4.1 Data: one migration, three new tables (092 untouched)

**The migration number.** It takes the next free number in 5.18.109. Part H's `wa_price_hi` is drafted as 093 (`wip/design-5.18.107/77-uganda-price-hi-same-day-leads-5-18-108-draft.md:122`), so this is **094** if both ship. It is created as 089–092 are: dark, additive, with a self-check row in `_schema_checks` (`092:39-50`), and with 092's construction rules for trigger bodies (`092:5-10`).

**`wa_no_ai_tag`**, one row per tagged client and number:
- `id` INTEGER PK AUTOINCREMENT;
- `crm_client_id` INTEGER NOT NULL, CHECK > 0;
- `tag_id` INTEGER NOT NULL, CHECK > 0: the configured id when the row was added;
- `phone` TEXT NOT NULL, with **092's own phone CHECK** (10–15 digits, no leading 0, digits only);
- `added_by` TEXT NOT NULL, CHECK IN (`ucrm-webhook`, `ucrm-sync`, `staff-check`);
- `added_at` TEXT, default now;
- `active` INTEGER, default 1;
- `lifted_by`, `lifted_at`;
- `lift_reason`, CHECK IN (`untagged`, `phone_removed`, `released`):
  - active rows have none of the three lifted fields;
  - lifted rows have all three.

**Its indexes and triggers:**
- `idx_wnat_client_phone`, UNIQUE (`crm_client_id`, `phone`) WHERE active = 1. Two tagged clients may share a number, each with its own row.
- `idx_wnat_phone` on (`phone`) WHERE active = 1, for the exact lookup.
- `wnat_never_deleted`: as 092's (`:31-32`).
- `wnat_identity_fixed`: BEFORE UPDATE OF `id, crm_client_id, tag_id, phone, added_by, added_at`.
- `wnat_lift_once`: BEFORE UPDATE OF `active, lifted_by, lifted_at, lift_reason`, WHEN `OLD.active = 0 OR NEW.active <> 0`, as 092's (`:35-37`).
  - **`lift_reason` is in its column list.** 092's lift-once trigger names only `active, lifted_by, lifted_at` (`092:35`). Copied as it stands, it would let a lifted row's reason be rewritten from `untagged` to `released`, and the CHECK would still pass. That is the weakness §XT.3 holds against option B. A weakened copy that leaves `lift_reason` out must be caught (§XT.4.14).

**`wa_no_ai_tag_pending`**, the clients whose re-read failed, waiting to be read:
- `crm_client_id` INTEGER PRIMARY KEY, CHECK > 0;
- `source`, CHECK IN (`ucrm-webhook`, `staff-check`, `ucrm-sync`);
- `first_failed_at` TEXT NOT NULL, default now;
- `last_tried_at` TEXT;
- `tries` INTEGER NOT NULL DEFAULT 0, CHECK ≥ 0;
- `last_error`, CHECK IN (`no_connection`, `http`, `not_the_record`), or NULL.

It is a work queue, not a record. A row is **deleted** when its client is read, or when uCRM answers 404 for it (counted `gone` in the run row). It has no never-deleted trigger. It holds no phone and no name. The record of what happened is the rows of `wa_no_ai_tag` and of the runs table.

**Why a table and not the event queue.** The event queue retries with backoff, but after `max_attempts` an event becomes `dead` and "requires manual intervention" (`R/lib/EventBus.php:244-262`; backoff `:269`). An outage longer than its attempts would drop the very additions this exists to keep. The pending table has no attempt limit: it is retried until read.

**`wa_no_ai_tag_runs`**, one row per job run:
- `id`, `started_at`, `finished_at`;
- `complete` (0/1): this run finished a full pass over the clients;
- the counts: `pages`, `clients_read`, `tagged_clients`, `tags_unreadable`, `added`, `lifted`, `phones_refused`, `lifts_held`, `pending_read`, `pending_waiting`, `pending_gone`, `confirm_failed`, `name_differs`;
- `reads_ok` (0/1): at least one read succeeded in this run;
- `tag_confirmed` (1, 0, or NULL when no lift was due);
- `refused_clients`: client ids only, at most 50;
- `approved_by`, `approved_at`: an admin's approval of this run's held removals (§XT.4.4);
- `note`.

It holds no phone and no name. The job prunes run rows older than 30 days. This table is for the screen and the alerts, not a record of acts.

The self-check expects **8** objects: the three tables, the two indexes and the three triggers.

### XT.4.2 The one per-client rule, `NoAiTagSync::applyClient(array $client, int $expectedId, string $by, bool $inJob): array`

Every path calls this one function: the webhook, the job, and the admin's "Check a client now". It runs in one transaction per client.

1. **Gates.** Uganda (`StaffJobsGate::applies`), `no_ai_tag_enabled` on, and `no_ai_tag_id` a positive integer. Otherwise it does nothing.

2. **Is this the client's record?** `$expectedId` must be positive, and `(int)($client['id'] ?? 0) === $expectedId`. Otherwise the state is **UNKNOWN**, and nothing changes.
   - The reason: `whVerified` catches only null (`R/webhook.php:697-703`). A 2xx answer that is not JSON arrives as `['raw' => …]` (`R/lib/CrmApiClient.php:489`) and passes it. Without this check, such an answer has no tag list and could read as UNTAGGED. The cache refresh makes the same check (`R/webhook.php:2467`).
   - For a row of a list page, `$expectedId` is the row's own `id`, which must be a positive integer. The page itself must be a list, as `pages()` requires (`scripts/part-e-readings.php:84`). A page that is not a list is a failed page.

3. **The tag state, read from the field N-XT2 names (expected `tags`). Never `attributes` (§XT.2.6).**
   - The field is absent, or not a list: **UNKNOWN**. Nothing changes for this client; it is counted `tags_unreadable`.
   - The list holds an element that is not an object: **UNKNOWN** (the legacy string form, `R/lib/StarlinkBlockService.php:1068-1071`).
   - Otherwise, **TAGGED** when some element's `id` equals `no_ai_tag_id` as integers, and **UNTAGGED** when none does.
   - **The name never decides an addition.** When the element with the configured id carries a name other than `no_ai_tag_name` (case-insensitive), the run counts `name_differs` and the screen shows it. A name that differs does block every lift (§XT.4.4).

4. **The numbers: the client's own contacts only.**
   - Each contact's `phone` field, and any other phone key N-XT4 shows uCRM uses, goes through `NoAiList::convert()` with the install's tenant.
   - Accepted numbers form the set S. A refused one is counted and its client id noted; the number is never logged.
   - Fields outside `contacts` are not read unless N-XT4 shows uCRM puts numbers there (XT-O6).

5. **When the client is TAGGED, on any path:** an active row is added for each number in S that has none. A unique-index conflict means another path added it first, and counts as done. Additions happen at once, on every path, because adding late is the only unsafe delay.

6. **Lifts are only proposed here, and only when `$inJob` is true.** The function returns them as "due"; it lifts nothing itself.
   - TAGGED: an active row whose number is no longer in S is due `phone_removed`, **but only when no number of this client was refused in step 4**. A refused number may be the same number retyped badly, so the old row stays until it is fixed.
   - UNTAGGED: every active row of this client is due `untagged`.
   - With `$inJob` false (the webhook, "Check a client now"), nothing is due. The next job run reads the client and proposes the lifts there.

7. **When the client is UNKNOWN:** nothing changes, and nothing is due.

Staff rows in `wa_no_ai` are never read or written by this function.

### XT.4.3 The webhook path (fast, add-only)

**Where it goes in `R/webhook.php`:**
- in `client.edit`, the read at `:2466` becomes `whVerified('client', $clientId, NoAiTagSync::noteRead(…, $clientId, $crm->get("clients/{$clientId}")))`. Then `applyClient($client, $clientId, 'ucrm-webhook', false)` runs after the cache refresh (`:2467-2489`) and **before** the KYC lookup and its early return (`:2491-2503`);
- in `client.add`, the same pass-through wraps the read at `:925`, and `applyClient` runs after the index upsert (`:928-929`).

**`noteRead` is a pass-through.** It returns its answer unchanged. On Uganda, with the switch on, it puts the client id into `wa_no_ai_tag_pending` when that answer is null, or is not a record whose `id` is the client's. It records `last_error` as `no_connection`, `http` or `not_the_record`, and never a response body. `whVerified` then answers exactly as today: a null still answers 200 "skipped" (`:697-703`). The pass-through is what stops a failed re-read from being lost (§XT.2.4).

**It never lifts.** A client read UNTAGGED here changes nothing; the job reads it again and decides (§XT.4.4). The reason: deleting or renumbering the tag in uCRM may fire one `client.edit` per tagged client. That is UNVERIFIED, and N-XT5 cannot settle it read-only. If the webhook could lift, those events would release every tagged number one client at a time, and the job's guard would never see it.

**Its rules:**
- Both calls are wrapped in try/catch. A failure writes one `whLog` line without a number, and never changes the webhook's answer.
- It does nothing on `client.delete` or `client.archive` (`:3896-3899`) by default (XT-O8).

**Its latency is seconds, IF uCRM sends `edit` when a tag is added.** That is UNVERIFIED (N-XT5). Production does show `edit` firing when a client is created (`docs/07-change-control.md:957-960`). Because the webhook only adds, only the **addition** event matters; whether removing a tag fires `edit` no longer matters to the design.

### XT.4.4 The job path (the reconcile, the retries and every lift)

**The job.** `no_ai_tag_sync` in `R/cron/master.php`: `'interval' => 540, 'uganda' => true, 'flag' => 'no_ai_tag_enabled'`. It goes last in the job table, beside the 5.18.104 jobs, so a slow cycle defers it and never an earlier job (`:302-305`). The interval of 540 carries the heartbeat margin: "540 gives C5's 600 s" (`:306`), as `quote_chase` uses it (`:308`). The margin itself is explained beside `notify_retry` (`:299-301`).

**Its time.** The job bounds itself, because master will not stop it (§XT.2.4):
- `$until = now + JobBudget::seconds(NoAiTagSync::RUN_S, $_m_deadline, now)`, with `RUN_S` = 60. When that gives 0, the run is deferred and writes one line, as `quote_chase` does (`R/cron/quote_chase.php:40-45`).
- Every uCRM GET uses `withTimeouts(5, 20)`, and starts only when `JobBudget::mayStart($until, 20)`, as the quote chase checks before each GET (`R/lib/QuoteChase.php:240`).
- When the budget runs out, the run stops reading, applies what it may, and records itself partial. A cursor carries the pass across runs.

**Each run, in this order:**

1. **The pending re-reads, oldest first.** One `GET clients/{id}` each, then `applyClient($row, $id, 'ucrm-sync', true)`.
   - When the record is read, the pending row is deleted.
   - A 404 deletes it as `gone`, and the client's rows stay (XT-O8).
   - Any other failure keeps it, with `tries` + 1.

2. **The reconcile pass.** It continues the pass from its cursor. How additions are found depends on N-XT3 and N-XT4b; the build sets `no_ai_tag_add_source` from those readings (§XT.4.10):
   - **(a) `list`: the client list carries the tag field (N-XT3).** The job pages `clients?limit=100&offset=…`. It stops on the first page that does not answer or is not a list, and it detects a repeated page, as `pages()` does (`scripts/part-e-readings.php:73-92`). Each row goes through `applyClient($row, (int)$row['id'], 'ucrm-sync', true)`. A pass is complete when a short page ends it. Catch-up after an outage: one pass.
   - **(b) `filter`: a uCRM tag filter exists (N-XT4b).** One filtered read per run lists the tagged clients, and each is read by id. The clients that already have active rows are re-read by id too, so their removals are seen. Catch-up: the next run that reads.
   - **(c) `sweep`: neither.** The job pages the list for ids only, then reads each client by id, as many as its budget allows, with a cursor by client id. **This is the backstop, and its limit is the sweep's length.** With C clients and g reads per run, one sweep takes about C ÷ g runs of at least 540 s each. C comes from N-XT3, and the seconds per GET from N-XT2. Neither is measured, so the sweep's length is UNVERIFIED. A tag added while the webhook did not deliver, or before the switch-on, is held within one sweep. If the sweep is long, XT-O11 lets the owner choose instead to rely on the webhook, the pending re-reads and "Check a client now" for additions, saying so on the screen.
   - In every mode, the job also re-reads by id each client that has active rows and was not read this run, within its budget. That is how removals are seen.

3. **The lifts, under the guard.** The run gathers the due lifts that `applyClient` returned. It lifts **nothing** when either of these holds:
   - **More than `no_ai_tag_max_client_lifts` clients (default 3) have due lifts.** It records `lifts_held` and sends one central alert (`AlertService::notify`, key `no_ai_tag_lifts_held`, `no_ai_alert_cooldown_hours`).
   - **The tag is not confirmed.** If N-XT1 shows `client-tags` answers, the job reads it, and the configured id must be present with the name `no_ai_tag_name` (case-insensitive). If N-XT1 shows the path answers 404, the build leaves the read out; the configured id with that name must then have been seen on some client within the last complete pass. Not confirmed: one central alert, key `no_ai_tag_unconfirmed` ("the tag may have been deleted, renamed or renumbered").

   Within the limit, each client's lifts wait for **a confirming read**: one more `GET clients/{id}` just before the lift. The lift happens only when that read also shows the client UNTAGGED, or the number gone with no refused number. A failed confirming read lifts nothing for that client this run, counts `confirm_failed`, and puts the client into the pending list. The lift sets `lifted_by = 'ucrm-sync'`, `lifted_at`, and `lift_reason`, by `UPDATE … WHERE id = ? AND active = 1`.

4. **An admin's approval.** "Approve the held removals" (§XT.4.9) records `approved_by` and `approved_at` on the run that held them. The next run may then lift up to that run's `lifts_held` clients, even if the tag is not confirmed, each still after its own confirming read. If that run finds more clients due than were approved, it holds them all again. The approval is spent by that one run.

5. **The record.** One `wa_no_ai_tag_runs` row and one log line (§XT.4.13). Then the read-failure check (§XT.4.12).

**Why the guard exists.** A tag deleted and recreated under a new id, or a uCRM change to tag ids, would otherwise release every tagged number at once. The webhook cannot do it (§XT.4.3), and the job holds it.

**The one lift outside the job.** "Release all" is a staff act, offered only while the switch is off, when the job is not dispatched at all (`R/cron/master.php:339-342`). It lifts every active row `released`, with `lifted_by` naming the staff id. It reads no uCRM.

### XT.4.5 The matching rule when a message arrives

- The sender's number is the webhook's international digits: `senderPn`, else `remoteJid` (`R/evo_webhook.php:244-246`).
- It is compared by **exact string equality** with `wa_no_ai_tag.phone` among active rows. There is no last-9 rule, no `LIKE` and no country guessing.
- **An `@lid` sender with no number never reaches a hold.** `phoneFromJid` gives '' for an `@lid` jid (`R/lib/EvolutionApiService.php:786-791`). When both give '', the webhook skips the message entirely: `$skipped++; continue;` (`R/evo_webhook.php:247-253`). It is not stored, and no `ai.reply` is queued. The assistant never answers it, so there is nothing to hold.

### XT.4.6 Add and remove semantics

| Event | Result |
|---|---|
| The tag is put on a client | Rows for each contact number: at once by the webhook (seconds, if N-XT5 confirms), else at the job's next read of that client (§XT.4.4 (a)–(c)) |
| The tag is put on a client while the plugin cannot read uCRM | **Not held until a read succeeds.** A failed webhook re-read waits in the pending list and is retried every run. After `no_ai_tag_read_fail_hours`, one alert a day (§XT.3.1) |
| A number is added to a tagged client | A new row on the next read of that client, by either path |
| A number is removed from, or changed on, a tagged client | Lifted `phone_removed` by the job, after a confirming read and under the guard, unless the client has a number the converter refuses (§XT.4.2 step 6) |
| The tag is removed from a client | Lifted `untagged` by the job's next run that reads the client, after a confirming read and under the guard. The webhook lifts nothing |
| Two tagged clients share a number | Two rows; the number is held until both are untagged |
| A number shared by a tagged and an untagged client | Held, because the tagged client claims it (XT-O5) |
| Staff added the number on Part X's list too | Both hold it. Untagging lifts only the tag row, and the staff row stays |
| Staff lift their own row | Only the staff row is lifted; a tag row still holds the number |
| A client is archived or deleted in uCRM | Its rows stay, and the screen shows "client not read since …" (XT-O8) |
| The tag is renamed in uCRM | Still held (the id decides additions); the name differs, so lifts are blocked and staff are alerted |
| The tag is deleted, or recreated with a new id | The tag is not confirmed, so the job lifts nothing and alerts. The owner sets the new id, or approves the held removals |
| uCRM fires one `client.edit` per tagged client when the tag is deleted (UNVERIFIED) | Each is re-read; nothing is lifted, because the webhook never lifts |
| `no_ai_tag_enabled` turned off | The sync stops; existing rows still hold. An admin "Release all" (shown only while the switch is off) lifts them `released` (XT-O10) |

**After a lift, the assistant answers the next new message.** Nothing already settled is re-answered:
- closed follow-ups stay closed;
- a quotation held `chase_hold='no_ai'` is never chased again, because the chase reads only `chase_hold IS NULL` (`R/lib/QuoteChase.php:101`; "closes are permanent", D76:3145).

### XT.4.7 The readers: one list API, two sources

**In `R/lib/NoAiList.php`:**
- **`listedId()` keeps its meaning**: the staff list only. The two screens and `add()`'s idempotency use it (`:89-98`, `:133-134`).
- **`anyActive()` and `activePhones()` keep their meaning**: the staff list only (`:101-116`). Neither becomes a union.
- **New `held(string $phone): ?array`**, with exact digit equality:
  - `['source' => 'staff', 'id' => N]` when there is a staff row;
  - otherwise `['source' => 'tag', 'id' => M, 'client' => C]`;
  - otherwise null.
  - It **throws** when either table cannot be read.
- **New `heldClient(int $clientId): ?array`**: the active tag rows of one uCRM client, by its exact id.
- **New `heldPhones(): array`**: the union of both tables' active phones, as a set. It throws when either table cannot be read. Its one caller is the watchdog.

**Every holding site moves to `held()`.** For a number on the staff list, the behaviour is unchanged. A number held only by a tag row gets the same effect, with the tag row's alert (§XT.4.9):

| Site | Change |
|---|---|
| `R/evo_webhook.php:409-421` | `held()`. The event carries `no_ai_id` for staff rows (as today) or `no_ai_tag_id` for tag rows. A read error: one log line, no alert, as today |
| `R/workers/AiReplyWorker.php` `noAiHolds` `:2060-2072`, `noAiDead` `:2092-2109`, `noAiAckSkip` `:2112-2126` | `held()`; a tag row's alert is `NoAiAlert::tagged` |
| `handleNoAiAlert` `:2075-2089` | Accepts either id; today it drops an event without `no_ai_id` (`:2082-2084`), and it still drops one with neither |
| `R/workers/MediaWorker.php:380-406` | `held()` |
| `R/cron/followup_send.php:177-193` | `held()` |
| `R/cron/followup_scan.php:85` | A second `NOT EXISTS (SELECT 1 FROM wa_no_ai_tag t WHERE t.active = 1 AND t.phone = c.phone)` |
| `R/lib/QuoteChase.php:409-416` | `held() !== null` |
| `R/lib/OfferAudience.php:175` | A second `$col('no_ai', 'SELECT phone FROM wa_no_ai_tag WHERE active = 1')`, under the same code |
| `R/lib/WinBack.php:103-114` | See below |
| `R/cron/wa_watchdog.php:87` | `heldPhones()`. If it throws, nothing is filtered and the watchdog pages as before, as today (`:93-94`) |
| Part H's "Hi" gate 9 (5.18.109, if built; D76:901) | `held()` |

**The win-back keeps Part X's rule for numbers it cannot convert.** Today, while the staff list holds any row, a contact phone the converter refuses is held (`R/lib/WinBack.php:109`). If `anyActive()` became a union, one tag row would hold the win-back of every client with such a phone, even with the staff list empty. That would change the behaviour for untagged clients. So:
- the `unconvertible` rule still reads `anyActive()`, the staff list only;
- a converted number is held when `held()` finds it, staff or tag;
- a client is held when `heldClient($clientId)` finds any of its rows. The client id is exact (`:46`). This holds a tagged client whose first contact phone differs from the numbers stored;
- with the switch on and an id set, the win-back also reads the tag from the record it already fetched (`:59`), through `NoAiTagSync`'s tag-state rule (§XT.4.2 steps 2–3). TAGGED holds. This makes no extra uCRM call. It also holds a tagged client whose numbers the converter refused, which has no rows.
- XT-O13 lets the owner choose the union instead.

**Part X's weakened copies** (`R/tests/quote_followup/mutants_X.php`) anchor on these call sites. They are **re-anchored, never deleted**, and each must still be caught.

### XT.4.8 What is suppressed

Exactly Part X's set (§XT.2.2), because the same sites read it:
- no AI reply, typing indicator, voice acknowledgement or holding line;
- no hand-over from a voice note;
- no enquiry follow-up, quote chase, offer or win-back;
- no watchdog page.

**Still sent:** invoices, receipts, payment reminders, and anything staff send or trigger, including the `client.add` welcome (`R/webhook.php:975-1017`). XT-O2 and XT-O3 let the owner narrow or widen this.

### XT.4.9 What staff see

**The Inbox** (`R/tabs/engage/wa_inbox.php:581-603`; `R/includes/api/api_whatsapp.php:43-92`):
- `wa_no_ai_status` also returns `source` (`staff`, `tag` or `both`) and, for a tag row, `client_id`.
- **Held by the tag only:** a label, not a button, reads "🏷️ Assistant off: uCRM tag". Its title reads: "Client #C carries the uCRM tag "No Auto Reply". Remove the tag in uCRM to turn the assistant back on. The change shows within about ten minutes."
- **Both:** today's staff button, plus the label.
- **`wa_no_ai_toggle`:**
  - `off:false` on a tag-only number answers **409**, "The uCRM tag holds this number. Remove it from client #C in uCRM." Nothing is lifted.
  - `off:true` on a tag-held number adds a staff row under today's evidence rule (`:78-79`). The message says the entry keeps the number off even if the tag is removed.
- A held number is never handed over, so the chat is never marked "Needs Reply", as in Part X (D76:899, :954).

**The alert for a tag row: `NoAiAlert::tagged`, new, beside `listed`.**
- **The text** names the cause: "🔕 DishNet: <chat display name> (+number) wrote on WhatsApp (<channel>). The assistant is off for this number because the client carries the uCRM tag "No Auto Reply", so nobody has answered yet. Open Engage → WhatsApp → Inbox."
- **The key** is `no_ai_tag:<row>`. The cooldown is the same `no_ai_alert_cooldown_hours`.
- **The recipient is the first of:**
  - the line owner, when the registry is on (`R/lib/NoAiAlert.php:82-86`);
  - the lead linked to this conversation, `wa_conversations.lead_id`, read by conversation id (`:91-96`). That link is set by staff's own Inbox and lead actions (`R/api/index.php:1093`, `:1145`; `R/includes/api/api_leads.php:358`, `:419`). Nothing is compared by phone at alert time;
  - otherwise the central `alert_whatsapp`.
- **It never calls `LeadMatcher::find`.** That fallback takes the first open lead whose last nine digits match (`R/lib/LeadMatcher.php:27-48`; `R/lib/NoAiAlert.php:97-100`). It could send a customer's number, display name and tag to the wrong salesperson.
- **How `NoAiAlert` changes.** The private `recipient()` (`:78-113`) gains a trailing `bool $byPhone = true`; when false, it skips `:97-100`. `tagged()` passes false. `listed()` passes nothing.
- **So Part X's own rows keep their rule, unchanged in behaviour.** D76 decided it: "the lead's assigned salesperson, by phone" (D76:942). Whether Part X's rows should drop the fallback too is the owner's decision, XT-O14.

**Engage → WhatsApp → AI setup.** A second part under "Numbers the assistant never answers" (`R/tabs/engage/wa_ai_setup.php:1156-1190`), headed "Held by the uCRM tag". It is admin-only and checks the session token (`NoAiGuard::check`). It shows:
- the switch state, the configured tag id and name, the add source (`list`, `filter` or `sweep`), and any "name differs" note;
- the read state: the last successful read, the last complete pass, the progress of the current pass, and **"uCRM has not been read for N hours: a client tagged since then is not held yet"** once the read-failure bound is passed;
- the pending re-reads: how many, and since when (client ids only);
- the counts of the last run;
- the active rows: +number, client #, added by (webhook, sync or check), and since when;
- the history: lifted rows with their reason;
- the client ids with a number the converter refused, so staff can correct them in uCRM (never the number);
- the held removals, with **"Approve the held removals"** (§XT.4.4 step 4);
- **"Check a client now"**: the admin types a client id. One `GET clients/{id}`, with short timeouts as page reads use since 5.18.102 (`R/lib/CrmApiClient.php:89-101`). Then `applyClient(…, 'staff-check', false)`. It adds at once; any removal waits for the next job run, and the screen says so. A failed read goes to the pending list;
- **"Release all"**, offered only while the switch is off.

Every staff act logs the staff id.

### XT.4.10 Configuration (VIP-tag style)

| Key | Default | Meaning |
|---|---|---|
| `no_ai_tag_enabled` | off | The switch. It is also the master job's `flag`, and the webhook path checks it |
| `no_ai_tag_id` | **none** | The uCRM tag id; 19 after N-XT1 |
| `no_ai_tag_name` | **none** | The expected name ("No Auto Reply"). It never decides an addition. A different name blocks every lift (§XT.4.4) |
| `no_ai_tag_add_source` | **none** | `list`, `filter` or `sweep`, set from N-XT3 and N-XT4b (§XT.4.4) |
| `no_ai_tag_max_client_lifts` | 3 | The job's guard (§XT.4.4) |
| `no_ai_tag_read_fail_hours` | 2 | The read-failure alert's bound, a whole number of hours from 1 to 168 (§XT.4.12) |

**`tools/set_config.php`** gains these keys. It refuses to turn the switch on unless the id is positive, the name is not blank and an add source is set. `no_ai_alert_cooldown_hours` is not in its list today; adding it is optional and out of scope.

**Why there is no built-in id.** Ids differ between CRMs. The VIP's default 84 points at a tag on `crm.dishnetafrica.com` (`R/lib/StarlinkBlockService.php:1036-1037`), which is South Sudan's CRM (`R/docs/00-MUST-READ-DISHNET-PLATFORM.md:88-90`). A default would silently point at another CRM's tag.

### XT.4.11 Scope

Uganda only, at every site:
- the webhook path and the screen through `StaffJobsGate::applies` (`R/lib/StaffJobsGate.php:18-35`);
- the job with `'uganda' => true`;
- the readers, which are already Uganda-gated.

The migration runs everywhere, empty. South Sudan never reads it.

### XT.4.12 Failure rules

| Case | Result |
|---|---|
| `wa_no_ai_tag` cannot be read (including a migration that failed to apply) | `held()` and `heldPhones()` throw, so each site does what Part X does for an unreadable list (§XT.2.2, last column). Every Uganda customer's AI reply is held and dies into one central alert per conversation, with no hand-over (D76:955-987). The watchdog filters nothing and pages as before. The webhook writes one log line and raises no alert. The 5.18.109 deploy script checks the new self-check row, as 5.18.107's checked 092 (D76:961) |
| The webhook's re-read fails | `whVerified` answers 200 "skipped", as today. The client waits in the pending list, and each job run retries it until it reads |
| The job cannot read uCRM | The run is recorded partial; nothing is added or lifted for clients not read; pending rows stay |
| A confirming read fails | No lift for that client this run; it goes to the pending list |
| **Reads have failed for longer than `no_ai_tag_read_fail_hours`** | **One central alert a day** (`AlertService::notify`, key `no_ai_tag_reads_failing`, cooldown 1440 minutes). The clock: the end of the last run with `reads_ok`, or the oldest pending row, whichever is older. Text: "⚠️ DishNet: the "No Auto Reply" tag sync has not been able to read uCRM for more than N hours. A client tagged in uCRM since then is NOT held yet, so the assistant may answer them. Until this clears, add such a client's number on Engage → WhatsApp → AI setup → Numbers the assistant never answers." |
| The tag field is absent on every client read | Nothing changes; the screen says "uCRM's client records carry no tag list"; one central alert |
| More than the guard's limit of clients due a lift, or the tag not confirmed | Nothing lifted; one central alert; the screen offers the approval (§XT.4.4) |
| A rollback to 5.18.108 | The old code does not read the new tables, so tag-held numbers get AI replies again. Staff rows are unaffected. The rollback note must say so |

**Limits of the alerts, stated.** The job raises them, so a master that does not run at all raises none. With `alert_whatsapp` empty, `notify` records `no_alert_number` and sends nothing (`R/lib/AlertService.php:64-69`).

**The residual window.** A client tagged in uCRM may get AI replies until the next successful read of that client:
- seconds, if N-XT5 confirms the webhook and the re-read succeeds;
- otherwise until the job reads it: the next run for a pending client, or within one pass of the add source (§XT.4.4 (a)–(c)). Master is expected about every five minutes (`R/main.php:442`; `R/cron/master.php:106`); N-XT7 reads the real cadence;
- for as long as uCRM cannot be read (§XT.3.1).

While that window matters (before the switch-on, during an outage, or if N-XT5 fails), staff add the number on Part X's list at once (§XT.1).

### XT.4.13 Audit and log lines

None of these lines carries a phone number or a name.

- `[wa_no_ai_tag] row #N added for uCRM client #C (tag #T) by ucrm-webhook|ucrm-sync|staff-check`
- `[wa_no_ai_tag] row #N lifted (untagged|phone_removed) for uCRM client #C by ucrm-sync after a confirming read`
- `[wa_no_ai_tag] row #N lifted (released) by staff #id`
- `[wa_no_ai_tag] client #C could not be read (no_connection|http|not_the_record) — waiting to be read again`
- `[wa_no_ai_tag] run #R complete|partial: pages P, clients read N, tagged T, tags unreadable U, added A, lifted L, numbers refused F, removals held H, pending read/waiting/gone X/Y/Z, confirming reads failed K`
- `[wa_no_ai_tag] removals held: D clients due, limit M | tag not confirmed — nothing lifted`
- the webhook's `whLog`: `no_ai_tag: client #C tagged|untagged|tags unreadable — added A (lifts are the sync's)`
- the worker: `conv X: the assistant is off for this number (uCRM tag row #M, client #C) — not answered; staff alert …`

**The rows are the record:** `added_by`/`added_at`, `lifted_by`/`lifted_at`/`lift_reason`. Nothing in `wa_no_ai_tag` is ever deleted.

### XT.4.14 Tests

The new files are `R/tests/quote_followup/XT_tag.php` and `R/tests/quote_followup/mutants_XT.php`. They are synthetic only: numbers from a fixed test range, and no real client.

**What the assertions cover:**
- **The phone form:** local `0…`, `+256…`, `256 0…` and a foreign number each store the converter's form. A refused number is counted, never stored, and never logged.
- **The record check:** a `['raw' => …]` answer, a record with another id and a record with no id each give UNKNOWN and change nothing. A list page that is not a list is a failed page.
- **Tag reading:** an absent field, a non-list or a string element gives UNKNOWN and changes nothing. A list with the id gives TAGGED; a list without it gives UNTAGGED. A matching name with another id decides nothing. A different name with the id still adds, is flagged, and blocks lifts.
- **`attributes` is never read** (a record with both keys).
- **The per-client rule:**
  - add, then idempotent re-add;
  - `phone_removed`, and its freeze when a refused number exists;
  - `untagged`;
  - a number shared by two tagged clients;
  - a number shared by a tagged and an untagged client;
  - staff and tag rows independent in both directions;
  - "Release all" refused while the switch is on.
- **Add-only outside the job:** the webhook and "Check a client now" add a TAGGED client's rows at once and never lift. An UNTAGGED read on those paths changes nothing.
- **The pending re-reads:** a failed webhook re-read records the client before the 200 "skipped" answer; a `['raw' => …]` answer records `not_the_record`; the job reads it later and adds the rows; a 404 closes it as `gone`; a row is never dropped for any other failure.
- **The job's lifts:** only after a confirming read; a failed confirming read lifts nothing; the guard holds more than the limit; an unconfirmed tag (absent, or another name) lifts nothing; an approval lets exactly the next run lift up to the held count; a partial run lifts nothing for clients not read.
- **The budget:** with master's deadline near, the run defers; it starts no GET that `JobBudget::mayStart` refuses; the cursor resumes.
- **The read-failure alert:** after the bound, exactly one alert in a day; none while reads succeed.
- **Every holding site of §XT.4.7 holds a tag-only number.** Part X's own scenarios (`X_noai.php`, `XW_noai_web.php`, `WB_burst.php`, `R/tests/voice_ack/A_gates.php`) run again with the number held by a tag row instead of a staff row.
- **An unreadable `wa_no_ai_tag` gives Part X's behaviour at each site**, asserted per site as §XT.2.2's last column states: the reply, `onDead`, the voice acknowledgement, the media hand-over, the scan, the send, the chase, the offers and the win-back hold; the watchdog filters nothing and pages; step 8b1 writes one log line and raises no alert.
- **The win-back:** an unconvertible phone with only tag rows present is not held by the `unconvertible` rule; a tagged client is held by its id; a TAGGED record with no stored rows is held.
- **The alert:** a tag row's alert goes to the line owner, else the conversation's lead, else central. It never reaches `LeadMatcher::find`, even when a lead with the same last nine digits exists. Part X's `listed()` keeps its rule.
- **The webhook hook runs for a client with no KYC application.** This proves it sits before `:2502`.
- **The Inbox:** the status sources; 409 on "on" for a tag-only number; "off" on a tag-held number adds a staff row.
- **The schema:** `lift_reason` cannot be changed on a lifted row, and cannot be set on an active one.
- **South Sudan:** nothing reads or writes the new tables.
- **No log line, alert, run row or pending row carries a test number**, by searching every output for the planted digits.

**The weakened copies** must each be caught:
- one per holding site, ignoring the tag table at that site only (about 12 copies);
- an absent tag field read as UNTAGGED;
- a `['raw' => …]` answer, or a record with another id, read as UNTAGGED;
- the name deciding an addition;
- `attributes` read before `tags`;
- last-9 matching in `held()`;
- the sync lifting a staff row;
- `phone_removed` without the refused-number freeze;
- the webhook path lifting;
- a lift without the confirming read;
- the guard off;
- the tag check off (lifting with the tag unconfirmed);
- a failed re-read not recorded as pending;
- a pending row dropped after a failure other than 404;
- the job ignoring `JobBudget`;
- the read-failure alert without its daily cooldown;
- `anyActive()` made a union in the win-back;
- a tag row's alert reaching `LeadMatcher::find`;
- `wnat_lift_once` without `lift_reason`;
- the webhook hook placed after the KYC early return;
- the job dispatched on South Sudan;
- a log line printing the number;
- a missing table read as empty;
- `set_config` allowing the switch on without the id, the name or the add source.

**The other suites:** Part X's suites and `R/tests/test_event_processor_protected.php` run unchanged.

### XT.4.15 The rehearsal and deploy checks

**The rehearsal** joins 5.18.109's chain. On a data directory built by 5.18.108:
- the migration applies, and its self-check row reads 8;
- a fake uCRM serves synthetic clients, one tagged with two contacts;
- a posted `edit` adds the rows; an untag changes nothing until the job runs, which lifts them after its confirming read;
- with uCRM down, a posted `edit` records a pending client and nothing else; when uCRM returns, the job reads it and adds the rows;
- with reads failing past the bound, one alert goes;
- the guard holds a mass removal, and an approval releases it on the next run;
- then the 5.18.108 code opens the directory and ignores the new tables.

**The deploy script** refuses when the new self-check row is missing.

### XT.4.16 The owner's steps after the deploy

1. Set `no_ai_tag_id=19`, `no_ai_tag_name=No Auto Reply`, and `no_ai_tag_add_source` as the readings decided.
2. Turn `no_ai_tag_enabled` on.
3. On the AI setup screen, check that the tagged client appears with as many rows as it has contact numbers, that the read state shows a recent successful read, and that the pending list is empty.
4. Test on the same kind of client as §XT.6.2: an existing test client whose only contact is a spare test number that staff hold, and that has no KYC application. The number must not be registered as a staff or DishNet number: the webhook keeps those for the team and never queues them for the assistant (`R/evo_webhook.php:339-357`; `R/workers/AiReplyWorker.php:236-240`).
   - Tag the client; wait until the screen shows its row; write in from the test number. Expected: no reply, and one alert (to the central number, since such a chat has no line owner or lead).
   - Untag the client; wait until the screen shows the row lifted, after the next job run; write in again. Expected: an answer.
5. Lift the interim Part X entries for tagged clients, or keep them (they are independent).

---

## XT.5 Decisions for the owner (each with a recommended default)

| | Question | Recommended default |
|---|---|---|
| **XT-O1** | Which release? | **5.18.109**, as Part XT beside H, S, N, L, E and V/U. Its own release is the alternative. 5.18.108 stays QF alone |
| **XT-O2** | Does the tag stop only AI replies, or also follow-ups, quote chase, offers, win-back and the voice acknowledgement? | **All of them, exactly as Part X.** One meaning of "assistant off". Replies-only would need a second class of hold at every site |
| **XT-O3** | What does a message from a tagged client trigger for staff? | **Part X's alert with the tag named:** line owner, else the conversation's lead, else central; never a last-9 match; cooldown 3 h. Never handed over, so never marked Needs Reply (D76:899, :954). Alternative: also mark Needs Reply |
| **XT-O4** | When the tag is removed? | **Lifted by the job's next run that reads the client, after a confirming read and under the guard; answered from the next new message.** The webhook never lifts. Nothing earlier is re-answered, and quote-chase holds stay |
| **XT-O5** | A number shared by a tagged and an untagged client? | **Held** (a tagged client must not get AI). The untagged client then loses AI on that number too, and staff see why |
| **XT-O6** | Which numbers of a tagged client? | **Every contact's phone field.** Top-level fields only if N-XT4 shows uCRM uses them |
| **XT-O7** | Match the tag by name as well as id (as the VIP guard does)? | **Id only for additions; the name is a check, and a differing name blocks every lift.** Names are editable, and a name match could pick up another tag |
| **XT-O8** | A tagged client archived or deleted in uCRM? | **Keep held and show it;** an admin releases it |
| **XT-O9** | The mass-removal guard? | **More than 3 clients due a lift in one run, or the tag not confirmed: lift none and alert.** An admin approval lets the next run lift the held clients, each after its confirming read |
| **XT-O10** | Turning the switch off? | **The sync stops; rows still hold; "Release all" lifts them.** It is the one lift outside the job, a staff act |
| **XT-O11** | If neither the client list (N-XT3) nor a tag filter (N-XT4b) carries the tag | **The slow sweep (`sweep`), one GET per client across runs, if N-XT2 and N-XT3 show one sweep fits in a day.** Otherwise: additions by the webhook, the pending re-reads and "Check a client now" only, said plainly on the screen. Either way the manual list stays the fast path |
| **XT-O12** | Interim, before 5.18.109 | **Yes: staff add the tagged client's numbers on Part X's list now** |
| **XT-O13** | Win-back, for a contact phone the converter refuses | **Keep Part X's rule, staff list only (`anyActive()` unchanged).** The tag holds the win-back by the client's id and by the record's own tag. Alternative: the union, so any tag row holds every client's unconvertible phone |
| **XT-O14** | Part X's own alert recipient, which can fall back to a last-9 lead match | **Keep it unchanged in 5.18.109** (D76:942 decided it); tag rows never use it. Alternative: drop the fallback for staff rows too, re-anchoring Part X's weakened copies |
| **XT-O15** | Staff warning when the tag sync cannot read uCRM | **After 2 hours of failed reads, one central alert a day**, naming the tag sync and pointing to the manual list |
| **XT-O16** | A failed re-read | **Retried every run until read; only a 404 closes it.** Alternative: give up after a number of days, with an alert |
| **XT-O17** | If the read-only N-XT5 is inconclusive, may staff make one deliberate tag change in uCRM (§XT.6.2)? | **Yes, once, on an existing test client with staff-held contacts and no KYC application; never a new client.** Alternative: build without it, and rely on the job and the pending re-reads |
| **XT-O18** | Must the tag's name be set to turn the switch on? | **Yes.** The name is what lets the job notice a deleted or reused tag before lifting |

---

## XT.6 Readings needed before building

### XT.6.1 The readings (read only, on the server)

**The reading script.** One new script, `scripts/no-ai-tag-readings.sh` (with its `.php`), written for this design as N-QF's were. It is modelled on `scripts/part-e-readings.sh` (`:1-40`):
- it runs inside the plugin's container as the book's owner;
- it uses the installed plugin's uCRM client through a GET-only wrapper, as `GetOnlyCrm` does (`scripts/part-e-readings.php:57-68`);
- **the wrapper's allow-list adds `client-tags` and `clients/[0-9]+`.** `GetOnlyCrm`'s pattern allows `clients` only when it is followed by `?` or the end of the path (`:59`). So `clients/<id>` (N-XT2) would be refused without the second addition;
- it opens the book read-only;
- every run of 9 or more digits is masked before printing;
- it writes its log at mode 600 under `/root/dnb-sales/`.

It prints counts, ids, key names, forms and times. It never prints a name, a phone number, an e-mail address or a message text. It changes nothing in uCRM or in the plugin.

**The command,** run as root on the host, on its own:

`cd /opt/dishnet && git pull origin <branch> && bash scripts/no-ai-tag-readings.sh <client id>`

The `<client id>` is the number in the tagged client's uCRM page address. **Send back the log file (cat it), never a copy of the terminal.**

| | Reading | What it prints | Settles |
|---|---|---|---|
| **N-XT1** | `GET client-tags` | Every tag's id and name; whether id 19 is named "No Auto Reply". If the path answers 404, it says so, and the owner reads the name on the uCRM page instead. **The path is UNVERIFIED** | The tag id; whether the job can confirm the tag by this path (§XT.4.4) |
| **N-XT2** | `GET clients/<client id>` | The top-level key names. Whether `tags` exists, its type, its element key names, and whether id 19 is present and with which name. Whether `attributes` exists, and its element key names. The seconds the GET took | The field name and shape; the `attributes` defect (§XT.2.6); the seconds per GET for the sweep |
| **N-XT3** | `GET clients?limit=100&offset=…`, every page | Total clients, pages, seconds per page; whether list rows carry the tag field; how many clients carry id 19; whether paging repeats | Add source `list`, or not (§XT.4.4); the client count for the sweep |
| **N-XT4** | Contact numbers across all clients | Counts per form only: local `0…`, `+256…`, `256…`, foreign, refused by `NoAiList::convert`. Contacts with more than one phone key, and which keys. Clients with 2 or more numbers. Numbers shared by 2 or more clients (a count). Any top-level phone keys | XT-O5, XT-O6 |
| **N-XT4b** | A tag filter on the client list | The owner reads uCRM's own API documentation on the server for a filter by tag. If one is named, one GET with it, whose count is compared with N-XT3's. A filter that answers every client is not used. **UNVERIFIED that one exists** | Add source `filter`, or not |
| **N-XT5** | Did the owner's own tagging fire `edit`? (read only) | From the plugin's `webhook_log.json` (written by `whLog`, `R/webhook.php:141-160`; event and `entity_id` at `:904`): the time span the log covers, and every `client.edit` entry whose `entity_id` is `<client id>`, with its time only. The log keeps the last 300 entries (`:158`), so the moment may have rotated out. The owner then reads uCRM's System → Webhooks → Request log for the time they put the tag on (event types and response codes only), as the operator did before (`docs/07-change-control.md:956-963`). The Request log's retention is UNVERIFIED | Whether adding a tag fires `edit` (the webhook path's latency). If neither log covers the moment, it is inconclusive: §XT.6.2 |
| **N-XT5b** | The test client for §XT.6.2 (only with `--test-client <id>`) | Whether the plugin holds a KYC application for that client id, and if so whether its `is_lead` agrees with uCRM's `isLead` (yes/no only). How many contacts the client has (a count) | Whether §XT.6.2 can run without a message going out |
| **N-XT6** | The webhook endpoint's event types | Already read as "Any event" (`docs/07-change-control.md:963-969`). The owner re-confirms on the same uCRM page; no command | That `edit` is subscribed |
| **N-XT7** | How often master runs | `scripts/part-e-readings.php` section N-HL12 (`:950`), already written | The job's real latency |

**Not needed by this design:**
- whether `clients?direction=DESC` orders by modification time. Part XT does not rely on the delta cache;
- whether **removing** a tag fires `edit`. The webhook never lifts (§XT.4.3).

### XT.6.2 An owner's step before the build: one uCRM change (not a reading)

**XT-S1 is a change to uCRM, not a reading.** It runs only if N-XT5 is inconclusive, and only with the owner's yes (XT-O17).

**What it is.** On the chosen test client, staff add tag 19, wait one minute, and then remove it, so the client ends as it began. Then the script runs with `--since 30 --test-client <id>`. It counts the `client.edit` entries for that client id in `webhook_log.json`, with their times. The owner reads the uCRM Request log for the same minutes.

**The test client must:**
- already exist. **Never create one for this.** Creating a client fires `client.add`, which sends the welcome WhatsApp to its contact (`R/webhook.php:975-1017`). It may alert the admin about a duplicate phone (`:937-973`). With `identity_enabled`, it reserves a DishNet e-mail identity (`:1024-1040`);
- hold only contacts that staff hold (a spare test number), never a customer's;
- have **no KYC application** in the plugin, as N-XT5b shows.

**Its side effects, named.** Each tag change may fire `client.edit`, and today's handler then runs:
- it re-reads the client and refreshes the cache and the search index (`R/webhook.php:2466-2489`). That is local data only;
- with no KYC application, it stops there (`:2500-2503`). Nothing is sent;
- **with a KYC application**, it updates the application. If the application's `is_lead` is true while uCRM's `isLead` is false, it sends "Lead Converted!" to the agent and "Welcome to DishNet!" to the customer's number (`:2531-2577`). That is why the client must have no application. A client whose application's lead state already agrees with uCRM's sends no message, but it still writes the application, so it is not used.

Nothing reads the tag today, so the assistant's behaviour does not change.

---

## XT.7 What this design does NOT do

- It does not change Part X's table, triggers, screens' meaning or staff entries. The sync never lifts a staff row.
- It never resolves a client from a phone number, and never matches on the last 9 digits: not in the hold, and not in a tag row's alert. Part X's own alert keeps its decided rule, which can (D76:942; XT-O14).
- It never calls uCRM while a message is being answered.
- It does not hold a client tagged while uCRM cannot be read until a read succeeds (§XT.3.1). It retries, catches up, and tells staff; no more.
- The webhook never lifts a row. Every lift but "Release all" is the job's, after a confirming read.
- It does not stop invoices, receipts, payment reminders, staff messages or anything staff trigger (the `client.add` welcome, KYC and quotation messages through `NotificationService`).
- It does not cover:
  - the website chat, which has no number (`R/web_chat.php:431`);
  - the sibling `dishnet-ai/` plugin (`docs/55:206`);
  - the inert legacy `WaMessageProcessor` path (D76 §X.3).
- It does not write tags to uCRM (no add-tag or remove-tag). The one uCRM change in this document is the optional, owner-approved XT-S1 (§XT.6.2), made by staff in uCRM's own screens.
- It does not fix the `attributes ?? tags` defect (§XT.2.6), which is recorded for its own fix.
- It does not change the VIP guard.
- It does not re-answer messages, reopen closed follow-ups or lift quote-chase holds.
- It does not touch South Sudan.
- It does not ship in 5.18.108, and nothing is built until the owner approves this design and §XT.6's readings are back.

---

## XT.8 Review record

Review 1 checked 104 claims and found 19 problems. Each is resolved below.

1. **unsafe — "nobody can add the tag while uCRM is unreachable":** withdrawn. §XT.3.1 now says the tag takes effect from the last successful read and that a client tagged meanwhile is not held. Three mitigations were added: pending re-reads, the reconcile and the daily alert (`R/lib/CrmApiClient.php:486`, `:488`).
2. **unsafe — a failed `client.edit` re-read was lost:** `noteRead` records it in the new `wa_no_ai_tag_pending` before `whVerified` answers, and the job retries it until read (§XT.4.1, §XT.4.3). Redelivery by uCRM is marked UNVERIFIED (`docs/45…:361`). The sweep backstop and its limit are stated (§XT.4.4 (c)).
3. **unsafe — the webhook could lift past the guard:** the webhook is now add-only. Every lift is the job's, after a confirming read, under a guard that also stops on an unconfirmed tag (§XT.4.3, §XT.4.4).
4. **rule-breach — the alert could reach a salesperson through `LeadMatcher`:** a new `NoAiAlert::tagged` uses line owner, then the conversation's lead, then central, with `recipient(…, $byPhone = false)`. Part X's rows keep their rule (XT-O14) (`R/lib/NoAiAlert.php:97-100`).
5. **unsafe — N-XT5 was not read-only:** N-XT5 is now a read-only log lookup. The tag change moved to the owner's step XT-S1, a named uCRM change on an existing test client with staff-held contacts and no KYC application, with its side effects named (§XT.6.2; `R/webhook.php:2531-2577`).
6. **wrong-fact — the cache claim:** corrected. `ClientInvoiceCacheRefresher` on several events, `ReportingService` into an empty cache, and `main.php`'s own comment are now listed; D stays rejected (§XT.2.4).
7. **wrong-fact — the 60 s job limit:** replaced by `JobBudget::seconds(RUN_S, $_m_deadline, now)` and `mayStart` before each GET, as `quote_chase` does (§XT.2.4, §XT.4.4; `R/lib/JobBudget.php:5-9`).
8. **wrong-fact — `@lid`:** corrected. The webhook skips such a message entirely, so nothing is held or left uncovered. The item was removed from §XT.7 (§XT.4.5; `R/evo_webhook.php:244-253`).
9. **contradiction — "holds everyone at every site":** the unreadable case is now stated per site as Part X has it, with the watchdog paging and 8b1 raising no alert. The tests assert each site (§XT.2.2, §XT.4.12, §XT.4.14).
10. **contradiction — `lift_reason` unprotected:** added to `wnat_lift_once`'s column list, with a weakened copy that leaves it out (§XT.4.1).
11. **contradiction — the win-back union:** `anyActive()` and `activePhones()` stay staff-only; a new `heldPhones()` serves the watchdog. The win-back holds by client id and by the record's own tag, and the union is offered as XT-O13 (§XT.4.7).
12. **wording — `whVerified` passes `['raw' => …]`:** `applyClient` now treats a record whose `id` is not the client's as UNKNOWN, and records it pending. It is tested (§XT.4.2 step 2).
13. **wording — the `GetOnlyCrm` regex:** the new allow-list adds `clients/[0-9]+` as well as `client-tags` (§XT.6.1; `scripts/part-e-readings.php:59`).
14. **wording — the welcome's lines:** now `R/webhook.php:975-1017`, built at `:1000`, sent at `:1005`, logged at `:1011` (§XT.2.2).
15. **wording — X-O1 cited for "never Needs Reply":** the no-hand-over rule is now cited to D76:899 and :954. X-O1 (D76:2166) is described as the unreadable-list rule only (§XT.2.2, §XT.4.9, XT-O3).
16. **wording — the deploy citation:** now `docs/07-change-control.md:17273` (pushed) and `:17281` (deployed) (§XT.1).
17. **wording — "tag 84 lives on South Sudan's CRM":** the comment is quoted as it reads, and South Sudan is cited to `R/docs/00-MUST-READ-DISHNET-PLATFORM.md:88-90` (§XT.2.3, §XT.4.10).
18. **wording — the 540 citation:** now `R/cron/master.php:306` (explained) and `:308` (used), with the margin at `:299-301` (§XT.4.4).
19. **wording — `CustomerIdentity`'s country rule:** corrected. The code is compared only when both numbers state one, and a number with no prefix agrees with any country (§XT.2.5; `R/lib/CustomerIdentity.php:88-117`).
