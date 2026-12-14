# Part XT: a uCRM client tag "No Auto Reply" stops the assistant (design, draft 3, 14 December 2026)

**Status:** DESIGN ONLY. Nothing is built, and nothing changes on the server or in uCRM.
- **Draft 3 is simpler than draft 2. The software only ever adds holds. Only a staff member lifts one.** A complete read that shows the tag gone, or a held number gone, marks the row "waiting for staff" and nothing more. The mass-lift guard, the confirming reads, the tag-confirmation read, the approval step and the runs table's approval columns existed only for automatic release, so they are gone. Automatic release is now an owner decision (XT-O9). §XT.8 records review 2: P4 and 12 new problems, and how each was resolved.
- Part XT is proposed for **5.18.109**. By the owner's word, 5.18.108 is Part QF alone (`docs/77-uganda-quotation-fields-5-18-108-design.md:3-7`; `docs/07-change-control.md:17432`).
- It is for Uganda only. **The writers** (the webhook path, the job and "Check a client now") sit behind a switch that is off at the deploy. **The readers do not.** From the deploy they read the new table. Nothing writes that table until the switch is on, so it stays empty and behaviour is unchanged until then. §XT.4.11 states what guards this, and §XT.4.14 the test that proves it. South Sudan stays byte for byte as it is.
- §XT.6's readings come before the build. Facts the code cannot settle are marked **UNVERIFIED** wherever they are used.

**Asked for** (the owner, 14 Dec, paraphrased): in uCRM (`crm.dishnetuganda.com`) the owner created a client tag "No Auto Reply" (the uCRM page `…/crm/system/other/client-tags/19`) and put it on a client. They want this: "if we put this tag, our AI does not auto-reply".

**Paths.**
- `R/` is `dishnet-hybrid-sudan/` in `release/5.18.108`. The design was read at `f8881d4`. The branch now stands at cut 3, `3767406`, which differs from `f8881d4` only under `tests/`, so every line number outside `tests/` is unchanged. Where 5.18.109's other parts move a line, the build re-anchors on the text, never on the number.
- Paths that start `docs/` or `scripts/` are from the repository root. "D76" is `docs/76-uganda-quotation-quoted-no-ai-week-5-18-107-design.md`.

**Names.**
- **"The tag"** is the uCRM client tag the owner named "No Auto Reply". Its id is 19 by the owner's URL (N-XT1 confirms it). **"A tagged client"** carries it.
- **"Part X's list"** is `wa_no_ai`, migration 092.
- **"A complete read"** is one uCRM answer about one client that passes every positive control of §XT.4.2:
  - the record's `id` is the client asked for;
  - its tag field is present and is a list;
  - its `contacts` field is present and is a list;
  - each contact carries a `phone` field.
  
  Anything else is **UNKNOWN**, and UNKNOWN never changes anything.
- **"A mark"** is the state of a held row that a complete read no longer supports: "tag removed — waiting for staff", or "number removed — waiting for staff". A marked row still holds its number.
- **"The retry list"** holds the clients the plugin must read again.
- No client, name or phone number appears in this document.

---

## XT.1 The answer

**Yes, it is possible, and most of it already exists.**
- 5.18.107's Part X has been live on Uganda since 30 Nov: pushed that day (`docs/07-change-control.md:17273`) and deployed the same day (`:17281`). For a number on its list it already does everything the owner asks for:
  - no AI reply, no voice acknowledgement, no follow-up, no quote chase, no offer and no win-back;
  - invoices, receipts and reminders still go;
  - staff are told when the number writes in.
- What Part X lacks is the link from a uCRM tag to the numbers it should hold. Part X is keyed by phone only, and its only writers are two admin staff screens.
- The plugin can already read a client's tags: the VIP guard does it (`R/lib/StarlinkBlockService.php:1017-1076`). It can also re-read a client when uCRM says the client changed (`R/webhook.php:2456-2489`).

**The recommended design, in one sentence:** a second list, `wa_no_ai_tag`, holds the exact numbers on a tagged client's own contacts, and every place that reads Part X's list today reads it too.
- The `client.edit` and `client.add` webhooks add rows at once. That takes seconds, if N-XT5 confirms that uCRM sends `edit` when a tag is added.
- A periodic job reconciles every client and retries every client whose read failed. It is the backstop.
- **Nothing lifts a row by itself.** A complete read may show the tag gone, or a held number gone from the client's contacts. The row is then marked "waiting for staff" and shown on the AI setup screen beside Part X's list, and a staff member presses Release.
- The rows staff added to Part X's list are never touched.
- For a held number, the assistant behaves exactly as under Part X.
- uCRM is never called while a message is being answered.

**What it cannot promise.**
- **The tag takes effect from the last complete read of that client.** A client tagged while the plugin cannot read uCRM is **not** held until a read succeeds (§XT.3.1). After 2 hours with no successful reconcile read, staff get one alert a day.
- **A tagged client is held only on the numbers on their uCRM contacts that the converter accepts.** Two cases are answered by the assistant until staff add the number to Part X's list by hand:
  - a tagged client who writes from a number that is not on their uCRM contacts;
  - a tagged client whose contact phone the converter refuses.
  
  The AI setup screen lists the tagged clients with a refused phone, by client id (§XT.4.9).
- **Removing the tag does not turn the assistant back on by itself.** A staff member releases the number (§XT.4.6).

**What the owner can do today, with no code:** add the tagged client's number(s) on Engage → WhatsApp → AI setup → "Numbers the assistant never answers" (`R/tabs/engage/wa_ai_setup.php:1156-1169`). It works at once. Those entries stay valid after Part XT ships, because the sync never touches staff rows (§XT.4.6).

---

## XT.2 What exists to build on

### XT.2.1 Part X's list (migration 092)

**The table.** `wa_no_ai` (`R/migrations/092_wa_no_ai.sql:13-28`) has these columns:
- `id`;
- `phone`: international digits, no `+`, 10–15 digits, no leading 0 (`:23`);
- `reason`: optional, at most 200 characters;
- `added_by`: required (`:25`);
- `added_at`, `active`, `lifted_by` and `lifted_at`.

**Its rules:**
- one active row per number (`:29`);
- rows are never deleted (`:31-32`);
- what was added is fixed (`:33-34`);
- a row is lifted once and stays lifted (`:35-37`).

Both update triggers **name their columns**. The self-check expects 5 objects (`:48-50`). The file's construction rules for trigger bodies are at `:5-10`.

**What it does not know.** Nothing in it knows a uCRM client or a tag:
- there is no client id, no source and no sync;
- `reason` is free text, and `added_by` is a staff name (`:16-17`);
- D76 says only "The list covers every channel" (D76:854) and that staff "type the real number on the AI setup screen" (D76:888).

**The phone form.** `NoAiList::convert()` (`R/lib/NoAiList.php:51-71`):
- it refuses a blank entry (`:53`);
- it runs `PhoneNumber::international` with the tenant and removes the `+` (`:55-59`);
- for Uganda (dial code 256, nine national digits), a `0` after 256 is dropped and any other length is refused (`:62-69`);
- a foreign number is kept as typed;
- a number it cannot read is refused, never stored as raw digits (`:56-57`).

**Matching.** `listedId()` (`:89-98`) removes non-digits and requires **exact equality** with an active row. It has no last-9-digit fallback, and it **throws** when the list cannot be read. Two other readers use the same table:
- `anyActive()` (`:101-106`), whose one caller is the win-back (`R/lib/WinBack.php:109`);
- `activePhones()` (`:109-116`), whose one caller is the watchdog (`R/cron/wa_watchdog.php:87`).

**The writers.**
- `add()` is idempotent and refuses a blank `by` (`:122-144`).
- `lift()` works by row id (`:147-154`).

They are called only from the AI setup screen (`R/tabs/engage/wa_ai_setup.php:305-340`) and the Inbox toggle (`R/includes/api/api_whatsapp.php:43-92`). Both are in effect admin-only (`R/lib/WhatsAppAccess.php:55-63`, `:82`, `:103-110`).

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

So an unreadable list holds every Uganda customer's **messages**, as D76 §X.5 decided (D76:955-987). It does not silence the watchdog's page, because paging staff is not messaging a customer (D76:952-953).

**Still sent** (D76:923; `R/tabs/engage/wa_ai_setup.php:1158-1161`):
- invoices, receipts and payment reminders;
- anything staff send or trigger. That includes `cron_quote_wa.php` and the `client.add` welcome (`R/webhook.php:975-1017`; the text is built at `:1000`, sent at `:1005` and logged at `:1011`).

**Staff see.**
- The message stays in the Inbox, unread. A listed number is never handed over, so the chat is never marked "Needs Reply" (D76:899, :954). Decision X-O1 (D76:2166) covers only the unreadable list.
- One alert goes, by `NoAiAlert::listed` (`R/lib/NoAiAlert.php:48-59`), under the key `no_ai:<row>` (`:36-40`). The cooldown is `no_ai_alert_cooldown_hours`, default 3 (`:24-34`). The recipient is the first of these (`:78-113`):
  - the line owner, when the channel registry is on (`:81-87`);
  - the conversation's lead, read by conversation id (`:91-96`);
  - otherwise `LeadMatcher::find` by phone, the first open lead whose last nine digits match (`:97-100`; `R/lib/LeadMatcher.php:27-48`);
  - the central number.
- **The conversation's lead link is not exact either.**
  - `AiLeadService::capture` sets it automatically. The worker calls it after a reply that carries a lead (`R/workers/AiReplyWorker.php:459`). It takes the lead already linked to the conversation, else `LeadMatcher::findIndex` on the last nine digits (`R/lib/AiLeadService.php:168-169`), and writes that lead to `wa_conversations.lead_id` (`:210`, `:396-401`).
  - Two staff link actions also match by the last nine digits (`R/api/index.php:1091-1093`; `R/includes/api/api_leads.php:354-358`).

**The switch.** There is none: "The list itself is the switch" (D76:988).

### XT.2.3 The VIP tag precedent

`StarlinkBlockService::isVipClient` (`R/lib/StarlinkBlockService.php:1017-1076`) checks three things, in this order:
- an explicit client-id list (`:1021-1028`);
- the tag id `starlink_block_vip_tag_id`, default 84 (`:1037`);
- otherwise the tag name, default `NO_AUTO_BLOCK`, case-insensitive (`:1038`, `:1066-1067`).

Where it reads the tags:
- from the fresh client's `tags`, when that record's `id` is the client's (`:1042-1043`), else from `ucrm_clients_cache` (`:1046-1050`);
- an absent field reads as no tags (`?? []`, `:1043`);
- a cache error fails open (`:1052-1057`).

Its comment reads "Production tag (DishNet CRM): crm.dishnetafrica.com/…/client-tags/84" (`:1036`). That host is South Sudan's CRM, per the platform document (`R/docs/00-MUST-READ-DISHNET-PLATFORM.md:88-90`); tag ids are per CRM. docs/45 marks this path "Prod NV", not verified in production (`docs/45-crm-notification-communication-audit-2026-09-30.md:90`).

### XT.2.4 How a client's tags reach the plugin

**`client.edit`** (`R/webhook.php:2456-2489`):
- It re-reads the client from uCRM and never trusts the posted body (`:2466`).
- `whVerified` (`:697-703`) catches **only** null. It then ends the request with 200 "skipped".
- It refreshes the cache and the search index only when the answer's `id` is the client's (`:2467`).
- Its comment says the refresh makes tag changes "visible immediately" (`:2461-2465`). That is an assumption, not a measurement (N-XT5).
- It returns early when no KYC application matches (`:2500-2503`), so new logic must sit before that.
- With a matching application whose `is_lead` disagrees with uCRM's `isLead`, it sends two WhatsApps: "Lead Converted!" and "Welcome to DishNet!" (`:2531-2577`; sends at `:2558`, `:2572`).

**`client.add`** re-reads the client (`:925`) and upserts the index (`:928`). It then does three more things:
- it checks for a duplicate phone, alerting the admin (`:937-973`);
- it sends the welcome (`:975-1017`);
- with `identity_enabled` on, it reserves an e-mail identity (`:1024-1040`).

**Redelivery is UNVERIFIED.** docs/45 records "Whether uCRM retries or redelivers: **NV**" (`docs/45-…:361`). After an answer of 200 it probably does not. So a `client.edit` whose re-read fails is, today, lost. The endpoint sends "Any event" (`docs/07-change-control.md:963-969`).

uCRM events are handled inside the request. Only Splynx events are queued (`R/webhook.php:767-782`).

**The cache is partial.** It is refreshed in five places:
- the delta sync, for the first 100 clients of uCRM's own order (`R/cron_sync.php:184-206`; `R/includes/api/api_crm_sync.php:43-56`);
- `client.edit`, for that one client;
- `ClientInvoiceCacheRefresher` (`R/lib/ClientInvoiceCacheRefresher.php:134-154`) on some invoice and payment events (`R/webhook.php:1225`, `:1632`, `:3835-3887`);
- `ReportingService::refreshFromUcrm`, which fills only an empty cache (`R/lib/ReportingService.php:441-446`);
- the manual full pull (`R/includes/api/api_crm_misc.php:198-225`).

`R/main.php:440-445` says the same.

**The client class** (`R/lib/CrmApiClient.php`):
- its default timeout is 30 s (`:463`); `withTimeouts()` gives a shorter clone (`:94-101`);
- it never retries;
- a transport error returns null (`:486`), and so does every HTTP status of 400 or above, 404 included (`:488`);
- a 2xx answer that is not JSON returns `['raw' => …]` (`:489`);
- it decodes with `json_decode(…, true)` (`:487`), so a JSON `{}` and a JSON `[]` both become an empty PHP array.

**The scheduler** (`R/cron/master.php`):
- It runs on uCRM's heartbeat of about five minutes (`:105-108`; `R/main.php:263-276`).
- Master stops **dispatching** once its deadline passes (`:329-332`), but never stops a job that is already running. Its per-job `set_time_limit` (`:399-400`) counts CPU time, not waiting (`R/lib/JobBudget.php:5-9`).
- Jobs that wait on the network bound themselves:
  - with `JobBudget::seconds(own, $_m_deadline, now)`, as `quote_chase` does (`R/cron/quote_chase.php:40-45`);
  - and with `JobBudget::mayStart($until, seconds)` before each uCRM call, as the quote chase does (`R/lib/QuoteChase.php:240`; `R/lib/JobBudget.php:15-20`).
- A Uganda job behind a switch is one line in the job table, gated at `:337-342`.
- The 5.18.104 block stands last, so a slow cycle defers it (`:303-306`). Within that block, "offers_send is last: the lowest priority (C3) and the only ban-risk sends; ai_media before it serves customers already waiting" (`:307`, `:310-311`).

### XT.2.5 Phone to client: why the hold needs none

**The strict matcher.** `CustomerIdentity::resolve` (`R/lib/CustomerIdentity.php:127-191`) requires the last 9 digits to be equal. It compares the country code only when both numbers state one (`:88-97`, `:105-117`). Two candidates are AMBIGUOUS.

**The loose matchers**, unsafe for a gate:
- `LeadMatcher` (`R/lib/LeadMatcher.php:27-48`, `:52-60`);
- `client_search_index.phone_norm LIMIT 1`;
- the `phone_tail` and `bulk_rematch` conversation links (`R/cron_wa_sync.php:216-226`).

The manifest warns that loose matching "can identify the WRONG customer and disclose their balance" (`R/manifest.json:124-126`).

**Part XT goes the other way, from the client to its own phones.** The sync stores each of the tagged client's contact phones exactly, and an arriving sender is compared by exact equality. **The alert follows the same rule.** Part X's recipient can reach a last-9 match twice: through the stored lead link and through `LeadMatcher` (§XT.2.2). A tag row's alert uses neither (§XT.4.9).

### XT.2.6 A latent defect found while mapping (recorded, not fixed here)

Three readers look for tags in `$client['attributes'] ?? $client['tags'] ?? $client['clientTags']`:
- `R/lib/StarlinkBlockBridge.php:304`;
- `R/includes/api/api_crm_misc.php:2412`;
- `R/tabs/admin/starlink_suspensions.php:252`, which uses the order attributes, then clientTags, then tags.

Elsewhere `attributes` means uCRM custom attributes (`R/lib/EfrisInvoiceMapper.php:324`; `R/lib/PluginQuotePdf.php:111`). So a record that carries `attributes`, even an empty one, never reaches `tags`. Whether uCRM returns `attributes` on a client is UNVERIFIED (N-XT2). **Part XT never reads `attributes` for tags.** It reads only the field N-XT2 names.

---

## XT.3 The options

| | A: ask uCRM per message | A′: use the identity the worker already fetched | B: sync into Part X's own table | **C: a second list, add-only by software (recommended)** | D: use the conversation's uCRM link, or the cache |
|---|---|---|---|---|---|
| **How** | Every holding site resolves the sender to a client, then reads its tags | After `identifyCustomerByPhone` (`R/workers/AiReplyWorker.php:543`), read the tag from `_raw` | Webhook and job add and lift rows in `wa_no_ai`, marked with their source | Webhook and job add rows to `wa_no_ai_tag` and mark them; staff release them; `NoAiList` reads both tables at every site | At message time, check the tag of `wa_conversations.crm_client_id` or of the cached client |
| **Tag to effect** | Immediate | Immediate | Seconds by webhook (N-XT5), else the job | Additions: the same as B. Removals: a mark, then a staff release | As fresh as the link or the cache |
| **uCRM cannot be read** | Either all go silent, or tagged clients get replies | The identity fails, so a tagged client gets a reply | Last state kept; a tag added meanwhile is not held | Nothing changes; a tag added meanwhile is not held; the client is retried; staff are alerted (§XT.3.1) | Stale |
| **Load** | 1–3 uCRM calls per message, and per recipient for offers | None extra | One GET per 100 clients, or per client (§XT.4.4) | The same as B | None |
| **Wrong customer** | Phone-to-client resolution on every message | Strict, but replies only | None | None | **Loose links** (`phone_tail`, last writer wins) |
| **Covers** | Only sites given a uCRM call | Replies only; typing already shown (`:313` before `:321`) | Every Part X site | Every Part X site | Only sites changed |
| **Schema** | A cache store | None | ALTER of a live table, a new unique index, a recreated trigger | **Three new tables; 092 untouched** | None |

**A is rejected on the outage question alone.** Failing closed silences every Uganda customer after a 30 s wait (`R/lib/CrmApiClient.php:463`). Failing open answers tagged clients exactly when uCRM cannot be read. A also puts uCRM calls, and a phone-to-client lookup, on every message.

**A′ is too narrow.** It runs after "typing…" (`R/workers/AiReplyWorker.php:313`, then `:321`, `:543`). It misses the voice acknowledgement, media, follow-ups, quote chase, offers, win-back and the watchdog.

**B fights Part X's own rules.** One active row per phone (`092:29`) creates three problems:
- a staff row and a tag row cannot coexist;
- two tagged clients cannot share a number;
- untagging would lift what staff meant to keep.

The fix would replace a live index and recreate a trigger that names its columns (`092:33`).

**D is rejected.** Conversation links come from loose matchers (§XT.2.5), and the cache is partial (§XT.2.4).

**C is recommended.**
- Part X's table, screens and meaning are unchanged.
- Every site already goes through `NoAiList` or one of two SQL lines, so the effect is identical at every site.
- uCRM is never on the message path.
- Staff and tag entries are independent.
- Software never lifts a hold.

### XT.3.1 Failure direction, decided

**The rule: the tag takes effect from the last complete read of the client.** Adding late is the only unsafe delay. Lifting late is harmless, because the client is merely held a little longer. That is why nothing lifts by itself.

1. **The message path reads only local tables.** If they cannot be read, each site does what Part X does today (§XT.2.2, last column). This is Part X's rule, unchanged (D76:955-987).
2. **UNKNOWN is never a change.** Each of these is UNKNOWN:
   - a null answer: a transport error, or any HTTP status of 400 or above, **404 included** (`R/lib/CrmApiClient.php:486`, `:488`);
   - a non-JSON answer (`['raw' => …]`, `:489`);
   - a record of another id;
   - a record without its tag list or its contacts;
   - a contact without a `phone` field;
   - a page that is not a list.
   
   An UNKNOWN answer adds nothing, marks nothing and clears no mark. A client already held stays held, and an untagged client stays answered.
3. **A client tagged while the plugin cannot read uCRM is NOT held until a complete read.** The plugin's reads can fail while staff still use uCRM's own screens: through a revoked or narrowed app key, a timeout (`:94-101`, `:463`), a rate limit or a uCRM error.
4. **The mitigations. These four are all the design claims:**
   - **(a)** A client whose read failed goes on the retry list (§XT.4.1). Every job run retries it, and it is **never dropped on a 404**.
   - **(b)** The reconcile catches up after any outage, within one pass of the add source (§XT.4.4). In `sweep` mode that pass may take hours (UNVERIFIED).
   - **(c)** After `no_ai_tag_read_fail_hours` (default 2) with no successful reconcile read, the central number gets one alert a day (§XT.4.12).
   - **(d)** A single client that stays unreadable for `no_ai_tag_unread_days` is listed by client id, with its own daily alert. It is never reported as "uCRM cannot be read".
5. **The interim is always available.** Staff can add the number on Part X's list at once (§XT.1).
6. **Nothing lifts a row by itself.** A complete read that shows the tag gone, or a held number gone, only marks the row, and a staff member releases it. So none of these can give a tagged client AI replies; at worst it marks rows:
   - a tag deleted or renumbered in uCRM;
   - a change in how uCRM returns tags;
   - one `client.edit` per tagged client (UNVERIFIED);
   - an empty JSON object decoded as an empty list (`:487`).

**What this does not cover, stated plainly.**
- If master does not run at all, there are no retries and no alerts.
- If `alert_whatsapp` is empty, an alert is recorded and not sent (`R/lib/AlertService.php:64-69`).

The screen still shows the state.

---

## XT.4 The recommended design (C) in detail

### XT.4.1 Data: one migration, three new tables (092 untouched)

**The migration number.** It takes the next free number in 5.18.109. Part H's `wa_price_hi` is drafted as 093 (`wip/design-5.18.107/77-uganda-price-hi-same-day-leads-5-18-108-draft.md:122`), so this is **094** if both ship. It is built as 089–092 are:
- dark and additive;
- with a self-check row in `_schema_checks` (`092:39-50`);
- with 092's construction rules for trigger bodies (`092:5-10`).

**`wa_no_ai_tag`**, one row per tagged client and number:
- `id` INTEGER PK AUTOINCREMENT;
- `crm_client_id` INTEGER NOT NULL, CHECK > 0;
- `tag_id` INTEGER NOT NULL, CHECK > 0: the configured id when the row was added;
- `phone` TEXT NOT NULL, with 092's phone CHECK (`092:23`);
- `added_by` TEXT NOT NULL, by CHECK one of three values:
  - `ucrm-webhook`;
  - `ucrm-sync`;
  - `staff #N`, the staff id that pressed "Check a client now".
- `added_at` TEXT, default now;
- `mark` TEXT: NULL, `tag_removed` or `number_removed`. `marked_at` is set exactly when `mark` is (CHECK);
- `active` INTEGER, default 1, CHECK IN (0, 1);
- `lifted_by` and `lifted_at`. Both are NULL on an active row and both are set on a lifted one. **`lifted_by` must be `staff #N`** (CHECK `lifted_by GLOB 'staff #[1-9]*' AND substr(lifted_by, 8) NOT GLOB '*[^0-9]*'`). There is no value the sync could write to lift a row.

**Indexes and triggers:**
- `idx_wnat_client_phone`, UNIQUE (`crm_client_id`, `phone`) WHERE active = 1. Two tagged clients may share a number, each with its own row.
- `idx_wnat_phone` on (`phone`) WHERE active = 1, for the exact lookup.
- `wnat_never_deleted`, as 092's (`:31-32`).
- `wnat_identity_fixed`: BEFORE UPDATE OF `id, crm_client_id, tag_id, phone, added_by, added_at`.
- `wnat_lifted_frozen`: BEFORE UPDATE ON `wa_no_ai_tag` WHEN `OLD.active = 0`, **with no column list**.
  - It freezes a lifted row whole: the row cannot be re-activated, and neither its lifted fields nor the mark it carried when released can change, nor any column a later migration adds.
  - With the CHECKs, it gives 092's rule: a row is lifted once and stays lifted.
  - It does so without 092's named-column list (`092:35-37`), whose gap review 1 found (problem 10).
  - A weakened copy with a column list that leaves out `mark` must be caught (§XT.4.14).

**`wa_no_ai_tag_pending`, the retry list:**
- `crm_client_id` INTEGER PRIMARY KEY, CHECK > 0;
- `first_failed_at` TEXT NOT NULL, default now;
- `last_tried_at` TEXT;
- `tries` INTEGER NOT NULL DEFAULT 0, CHECK ≥ 0;
- `last_error`, CHECK IN (`no_connection`, `not_found`, `http`, `not_the_record`, `incomplete`, `local`).

It is a work queue, and it holds no phone and no name. **A row is deleted in two cases only:**
- after a complete read of that client has been applied;
- when a staff member presses "Stop retrying" (§XT.4.9).

**It is never deleted on a 404.** A wrong base URL, a moved API prefix or a misrouting proxy answers 404 for every client. A negative result needs a positive control (CLAUDE.md, "Credible evidence"), and a 404 carries none.

**Why a table and not the event queue.** After `max_attempts` an event becomes `dead` (`R/lib/EventBus.php:244-262`; backoff `:269`). An outage longer than its attempts would drop the very additions this list exists to keep.

**`wa_no_ai_tag_runs`**, one row per job run:
- `id`, `started_at`, `finished_at`;
- `mode` (`list`, `filter` or `sweep`), and the pass cursors;
- `pass_complete` (0/1);
- `reads_ok` (0/1): 1 when the reconcile itself got at least one good answer, either a list page that is a list or a record whose id is the one asked. The retry list's re-reads never set it;
- the counts: `retried`, `retry_cleared`, `pages`, `clients_read`, `incomplete`, `tagged`, `added`, `marked`, `cleared`, `phones_refused`, `name_differs`;
- `tag_name_seen`: the tag's own name that uCRM gave the configured id;
- `refused_clients` and `incomplete_clients`: client ids only, at most 50 each;
- `note`.

It holds no phone and no name. The job prunes rows older than 30 days, but never the newest row with `reads_ok`. **It records no act:** nothing a staff member does is written only here.

The self-check expects **8** objects: three tables, two indexes and three triggers.

### XT.4.2 The one per-client rule, `NoAiTagSync::applyClient(array $client, int $expectedId, string $by): array`

Every path calls this one function: the webhook, the job and "Check a client now". It runs in one transaction per client. It has no "in job" flag, because a mark lifts nothing and is therefore safe on every path.

1. **Gates.** It acts only on Uganda (`StaffJobsGate::applies`), with `no_ai_tag_enabled` on and `no_ai_tag_id` a positive integer. Otherwise it does nothing.

2. **A complete read, or UNKNOWN.** Every one of these positive controls must hold:
   - **(a) The record.** `$expectedId > 0` and `(int)($client['id'] ?? 0) === $expectedId`.
     - A `['raw' => …]` answer passes `whVerified`, which catches only null (`R/webhook.php:697-703`). This check stops it, as the cache refresh does (`:2467`).
     - For a list row, the page must be a list and the row's own `id` a positive integer.
   - **(b) The tags.** The field N-XT2 names (expected `tags`) is present and a list. Each element is an object with an integer `id`. `attributes` is never read (§XT.2.6).
   - **(c) The contacts.** `contacts` is present and a list. Each contact is an object carrying a `phone` key whose value is null or a string. Other phone keys are read only if N-XT4 shows uCRM uses them (XT-O6).

   Anything else is **UNKNOWN**: nothing is added, marked or cleared. The caller then acts by kind of read:
   - a by-id read puts the client on the retry list;
   - a list row is counted `incomplete`, with its client id.

   **"A list"** is an array whose keys are 0…n−1, and `[]` is an empty list. That test has two limits:
   - a JSON `{}` also decodes to `[]` (`R/lib/CrmApiClient.php:487`), so an empty object cannot be told from an empty list. This is one reason a mark lifts nothing;
   - `pages()` compares the keys with `range(0, count − 1)` (`scripts/part-e-readings.php:85`). For `[]` that is `[0, −1]`, so it calls an empty page "not a list" (read, not run). The job does not copy that line.

3. **The tag state.** The client is **TAGGED** when some element's `id` equals `no_ai_tag_id` as integers. Otherwise it is **UNTAGGED**.
   - The name never decides anything.
   - When that element's name differs from `no_ai_tag_name` (case-insensitive, trimmed), the run counts `name_differs`, and the screen shows the name seen.

4. **The numbers.** Each contact's `phone` goes through `NoAiList::convert()` with the install's tenant.
   - A null or blank phone is no number, not a refusal.
   - The accepted numbers form the set S.
   - A refused number is counted and its client id noted. The number itself is never logged.

5. **TAGGED.** Three steps:
   - an active row is added for each number in S that has none (a unique-index conflict counts as done);
   - the mark is cleared on each active row whose number is in S;
   - each active row whose number is not in S is marked `number_removed`, **unless the client has a refused number**. A refused number may be the same number retyped badly, so the client is listed among refused phones instead.

6. **UNTAGGED.** Every active row of the client is marked `tag_removed`.

7. **It never lifts.** A mark is set or cleared only on an active row, by `UPDATE … WHERE id = ? AND active = 1`. `marked_at` changes only when the mark changes.

Staff rows in `wa_no_ai` are never read or written by this function.

**A tag deleted in uCRM.** It may fire one `client.edit` per tagged client (UNVERIFIED). If it does, every row is marked, and nothing is released.

### XT.4.3 The webhook path (fast; on any failure, retry)

**Where it goes in `R/webhook.php`:**
- **In `client.edit`**, the read at `:2466` becomes:
  
  `whVerified('client', $clientId, NoAiTagSync::noteRead(…, $clientId, $crm->get("clients/{$clientId}")))`
  
  Then `NoAiTagSync::onWebhook(…, $client, $clientId)` runs after the cache refresh (`:2467-2489`) and **before** the KYC lookup and its early return (`:2491-2503`).
- **In `client.add`**, the same pass-through wraps `:925`, and `onWebhook` runs after the index upsert (`:928-929`).

**What runs, in order:**
1. **The re-read fails (null).** `noteRead` puts the client on the retry list before `whVerified` answers 200 "skipped". The error is `no_connection`, `not_found` or `http`, taken from `getLastError()`. `noteRead` returns its answer unchanged.
2. **`onWebhook` calls `applyClient`.** The client goes on the retry list in either of these cases:
   - the read is UNKNOWN (`not_the_record` or `incomplete`);
   - `applyClient` throws for any reason, a busy or locked database included (`local`).
3. **Recording the retry is its own statement in its own try** (`INSERT … ON CONFLICT (crm_client_id) DO UPDATE …`). If even that fails, one `whLog` line without a number is written, and nothing else.

The webhook's answer never changes. The path does nothing on `client.delete` or `client.archive` (`:3896-3899`) by default (XT-O8).

**The bound when every step on this path fails.** The client is then held at the job's next complete read of it (§XT.4.4):
- in `list` mode, within one pass;
- in `filter` mode, at the next run that reads;
- in `sweep` mode, within one sweep.

The pass and sweep lengths are UNVERIFIED (N-XT2, N-XT3, N-XT7). While the switch is on and master runs, the bound always exists. If master does not run, only "Check a client now" reads the client.

**Its latency is seconds, IF uCRM sends `edit` when a tag is added.** That is UNVERIFIED (N-XT5). Production does show `edit` firing when a client is created (`docs/07-change-control.md:957-960`). Whether removing a tag fires `edit` decides only how soon a mark appears.

### XT.4.4 The job path (the retries and the reconcile)

**The job.** `no_ai_tag_sync` in `R/cron/master.php`, with `'interval' => 540, 'uganda' => true, 'flag' => 'no_ai_tag_enabled'`. It goes in the 5.18.104 block, **immediately before `offers_send`**, after `ai_media` (`:310-311`).
- `offers_send` stays last, so `:307` stays true, and `ai_media` still runs before both.
- In a cycle that reaches `offers_send`, the tag sync has already run if it was due, so offers read the holds it refreshed. If master's deadline stops dispatching first (`:329-332`), both are deferred together.
- The sync's own budget can push `offers_send` to the next cycle. Offers are the lowest priority, so that is the right way round.
- The interval carries the heartbeat margin: it is explained at `:306`, used by `quote_chase` at `:308`, and the reason is at `:299-301`.

**Its time.** The job bounds itself, because master will not stop it (§XT.2.4):
- `$until = now + JobBudget::seconds(NoAiTagSync::RUN_S, $_m_deadline, now)`, with `RUN_S` = 60. If that gives 0, the run is deferred and writes one line, as `quote_chase` does (`R/cron/quote_chase.php:40-45`).
- Every GET uses `withTimeouts(5, 20)` and starts only when `JobBudget::mayStart($limit, 20)` allows it (`R/lib/QuoteChase.php:240`).
- **The retry list may use only the first half of the run** (`$limit` = start + half). The reconcile uses the rest (`$limit` = `$until`). So a long retry list never starves the pass.
- No step waits for budget kept back for a later one: there are no confirming reads.

**Each run, in this order:**

1. **The retry list, least recently tried first.** One `GET clients/{id}` per client.
   - A complete read is applied (`applyClient($row, $id, 'ucrm-sync')`), and the client leaves the list.
   - Anything else, **a 404 included**, keeps the client, with `tries` + 1, `last_tried_at` and `last_error`.

2. **The reconcile pass.** It continues from its cursor, in the mode `no_ai_tag_add_source` sets (§XT.4.10):
   - **(a) `list`.** The job pages `clients?limit=100&offset=…`.
     - It stops on a page that does not answer or is not a list, and it detects a repeated page, as `pages()` does (`scripts/part-e-readings.php:73-92`), except for the `[]` test (§XT.4.2).
     - Each row goes through `applyClient($row, (int)$row['id'], 'ucrm-sync')`. An incomplete row is counted, never acted on.
     - A short or empty page completes the pass. One pass covers additions and marks for every client.
     - This mode is chosen only if N-XT3 shows that list rows carry the tag field **and** contacts with a `phone` field.
   - **(b) `filter`.** One filtered read lists the tagged clients. Each is read by id, unless its list row is complete.
     - **A client absent from a filtered answer is never read as untagged.** A mark comes only from a complete read of that client.
     - So clients with active rows that the filter did not return are read by id, from a second cursor on client id, within the budget.
   - **(c) `sweep`.** The job pages the list for ids only, then reads clients by id, from a cursor on client id, as the budget allows.
     - With C clients and g reads per run, one sweep takes about C ÷ g runs of at least 540 s each. C comes from N-XT3 and the seconds per GET from N-XT2. Both are UNVERIFIED.
     - If the sweep is long, see XT-O11.
   - Two more rules hold in every mode:
     - a complete read of a client during the pass also takes it off the retry list;
     - a client can move across the cursor when another client is deleted mid-pass. It is then read in the next pass. The list's order is UNVERIFIED (N-XT3).

3. **The record.** One `wa_no_ai_tag_runs` row and one log line (§XT.4.13), then the alert checks (§XT.4.12).

**How long a mark takes.** It appears within one pass (`list`), one cycle of the second cursor (`filter`) or one sweep (`sweep`).
- At best that is about ten minutes: an interval of 540 on a heartbeat of about 300 s (`R/cron/master.php:105-108`, `:306`).
- It takes longer when the budget is short. N-XT7 reads the real cadence. UNVERIFIED.

A late mark keeps a client held longer, which is the safe direction.

### XT.4.5 The matching rule when a message arrives

- The sender's number is the webhook's international digits: `senderPn`, else `remoteJid` (`R/evo_webhook.php:244-246`).
- It is compared by **exact string equality** with `wa_no_ai_tag.phone` among active rows. There is no last-9 rule, no `LIKE` and no country guessing.
- An `@lid` sender with no number never reaches a hold. The webhook skips the message entirely (`R/evo_webhook.php:247-253`; `R/lib/EvolutionApiService.php:786-791`).

### XT.4.6 Add, mark and release

| Event | Result |
|---|---|
| The tag is put on a client | Rows for each accepted contact number: at once by the webhook (seconds, if N-XT5 confirms), else at the job's next complete read |
| The same, while the plugin cannot read uCRM | **Not held until a complete read.** The client is on the retry list, which every run retries. After 2 h with no successful reconcile read, one alert a day |
| The webhook's re-read or apply fails | The client goes on the retry list. If that write fails too, it is held at the job's next complete read (§XT.4.3) |
| A number is added to a tagged client | A new row at the next complete read |
| A number is removed from, or changed on, a tagged client | The old row is marked "number removed — waiting for staff", unless the client has a refused phone. Any new number is added |
| The tag is removed from a client | Every row of that client is marked "tag removed — waiting for staff". **They still hold** |
| A staff member presses Release | The row is lifted with `lifted_by = staff #N`. The number is answered from the next new message, unless another row or a staff row holds it. If the client still carries the tag, the next complete read adds a new row, and the confirmation says so |
| The client is tagged again before release | The mark is cleared, and the row holds as before |
| Two tagged clients share a number | Two rows. The number is held until both are released |
| A tagged and an untagged client share a number | Held (XT-O5) |
| Staff added the number on Part X's list too | Both hold it. Releasing the tag row leaves the staff row |
| Staff lift their own row | The tag row still holds |
| A tagged client writes from a number not on their contacts, or one the converter refuses | **Answered**, until staff add the number to Part X's list. The screen lists the refused phones by client id |
| A client is archived or deleted in uCRM | Its rows stay. Its reads fail (404 is UNVERIFIED for archived clients), so it stays on the retry list. After `no_ai_tag_unread_days` it is listed by client id with a daily alert, and staff release its rows (XT-O8) |
| The tag is renamed in uCRM | Still held. The screen shows the name that differs |
| The tag is deleted, or recreated under a new id | Every tagged client's rows are marked; **nothing is released**. The owner sets the new id (the next complete reads clear the marks), or staff release the rows |
| `no_ai_tag_enabled` is turned off | The writers stop, and the rows still hold. Staff release rows one by one (XT-O10) |

**After a release, the assistant answers the next new message.** Nothing already settled is answered again:
- closed follow-ups stay closed;
- a quotation held `chase_hold='no_ai'` is never chased again (`R/lib/QuoteChase.php:101`; D76:3145).

### XT.4.7 The readers: one list API, two sources

**In `R/lib/NoAiList.php`:**
- **`listedId()`, `anyActive()` and `activePhones()` keep their meaning: the staff list only** (`:89-116`, `:133-134`).
- **New `held(string $phone): ?array`**, by exact digit equality. It returns the first of these that applies, and it **throws** when either table cannot be read:
  - `['source' => 'staff', 'id' => N]`;
  - `['source' => 'tag', 'id' => M, 'client' => C, 'mark' => …]`;
  - null.
- **New `heldClient(int $clientId): ?array`**: the active tag rows of one uCRM client, by its exact id.
- **New `heldPhones(): array`**: the union of both tables' active phones. It throws when either table cannot be read. Its one caller is the watchdog.

**Every holding site moves to `held()`.** A marked row holds exactly as an unmarked one.

| Site | Change |
|---|---|
| `R/evo_webhook.php:409-421` | `held()`. The event carries `no_ai_id` for staff rows, as today, or `no_ai_tag_id` for tag rows. A read error writes one log line and raises no alert, as today |
| `R/workers/AiReplyWorker.php` `noAiHolds` `:2060-2072`, `noAiDead` `:2092-2109`, `noAiAckSkip` `:2112-2126` | `held()`. A tag row's alert is `NoAiAlert::tagged` |
| `handleNoAiAlert` `:2075-2089` | Accepts either id. It still drops an event with neither (`:2082-2084`) |
| `R/workers/MediaWorker.php:380-406` | `held()` |
| `R/cron/followup_send.php:177-193` | `held()` |
| `R/cron/followup_scan.php:85` | A second `NOT EXISTS (SELECT 1 FROM wa_no_ai_tag t WHERE t.active = 1 AND t.phone = c.phone)` |
| `R/lib/QuoteChase.php:409-416` | `held() !== null` |
| `R/lib/OfferAudience.php:175` | A second `$col('no_ai', 'SELECT phone FROM wa_no_ai_tag WHERE active = 1')`, under the same code |
| `R/lib/WinBack.php:103-114` | `noAiHold($phone, $clientId)`. A converted number is held when `held()` finds it, and a client is held when `heldClient($clientId)` finds any row of it (the id is exact, `:46`). The `unconvertible` rule still reads `anyActive()`, the staff list only (`:109`), so one tag row never holds every client's unconvertible phone (XT-O13) |
| `R/cron/wa_watchdog.php:87` | `heldPhones()`. If it throws, nothing is filtered and the watchdog pages as before (`:93-94`) |
| Part H's "Hi" gate 9 (5.18.109, if built; D76:901) | `held()` |

Part X's weakened copies (`R/tests/quote_followup/mutants_X.php`) are **re-anchored, never deleted**, and each must still be caught.

### XT.4.8 What is suppressed

Exactly Part X's set (§XT.2.2), because the same sites read it:
- no AI reply, typing indicator, voice acknowledgement or holding line;
- no hand-over from a voice note;
- no enquiry follow-up, quote chase, offer or win-back;
- no watchdog page.

**Still sent:** invoices, receipts, payment reminders, and anything staff send or trigger, including the `client.add` welcome (`R/webhook.php:975-1017`). XT-O2 lets the owner change this.

### XT.4.9 What staff see

**The Inbox** (`R/tabs/engage/wa_inbox.php:581-603`; `R/includes/api/api_whatsapp.php:43-92`):
- `wa_no_ai_status` also returns `source` (`staff`, `tag` or `both`) and, for a tag row, `client_id` and `mark`.
- **Held by the tag only:** a label, not a button, reads "🏷️ Assistant off: uCRM tag". When the row is marked, it adds "removed — waiting for staff release". Its title reads: "Client #C carries the uCRM tag "No Auto Reply". To turn the assistant back on, remove the tag in uCRM, then release the number on Engage → WhatsApp → AI setup."
- **Held by both:** today's staff button, plus the label.
- **`wa_no_ai_toggle`:**
  - `off:false` on a tag-only number answers **409**: "The uCRM tag holds this number. Remove it from client #C in uCRM, then release it on AI setup." Nothing is lifted.
  - `off:true` on a tag-held number adds a staff row, under today's evidence rule (`:78-79`).
- A held number is never handed over, so the chat is never marked "Needs Reply" (D76:899, :954).

**The alert for a tag row: `NoAiAlert::tagged`, new, beside `listed`.**
- **The text:** "🔕 DishNet: <chat display name> (+number) wrote on WhatsApp (<channel>). The assistant is off for this number because the client carries the uCRM tag "No Auto Reply", so nobody has answered yet. Open Engage → WhatsApp → Inbox."
- **The key** is `no_ai_tag:<row>`. The cooldown is `no_ai_alert_cooldown_hours`.
- **The recipient: the line owner, else the central `alert_whatsapp`.**
  - The line owner is the owner of the DishNet line the customer wrote to, read from the channel when the registry is on (`R/lib/NoAiAlert.php:81-87`). No customer number is compared to find it.
- **It reads neither `wa_conversations.lead_id` nor `LeadMatcher`.** Both can be last-9 matches. `LeadMatcher::find` matches at alert time (`:97-100`). The lead link may have been stored earlier by `AiLeadService::capture` (`R/lib/AiLeadService.php:168-169`, `:210`) or by a staff link (`R/api/index.php:1091-1093`; `R/includes/api/api_leads.php:354-358`), possibly before the client was tagged. Either way, a customer's number, display name and tag could reach another customer's salesperson.
- **How `NoAiAlert` changes.** The private `recipient()` (`:78-113`) gains a trailing `bool $byLead = true`. When it is false, the lead block (`:88-111`) is skipped. `tagged()` passes false, and `listed()` passes nothing.
- **Part X's own rows keep their rule, unchanged.** It is the line owner, then the conversation's lead (which may be a stored last-9 match), then `LeadMatcher::find` by phone, then central. D76 decided it: "the lead's assigned salesperson, by phone" (D76:942). XT-O14 offers the owner the same change for Part X.

**Engage → WhatsApp → AI setup: a second part, "Held by the uCRM tag".** It sits under "Numbers the assistant never answers" (`R/tabs/engage/wa_ai_setup.php:1156-1190`). It is admin-only and checks the session token (`NoAiGuard::check`). It shows:
- **the state:** the switch, the configured tag id, the name uCRM gave that id at the last complete read (with a note when it differs from `no_ai_tag_name`), and the add source;
- **the reads:**
  - the end of the last run with a successful reconcile read;
  - the progress of the current pass;
  - past the bound, the warning "uCRM has not been read for N hours: a client tagged since then is not held yet";
- **Waiting for staff**, listed first: each marked row with its +number, client #, mark and since when, and a **Release** button;
- **Clients the sync cannot read:**
  - each client on the retry list for longer than `no_ai_tag_unread_days`, with client #, last error, since when, tries, and **Stop retrying**;
  - a `not_found` error reads "uCRM answers not found: archived or deleted?";
  - clients on the list for less time appear as a count only;
- **Tagged clients with a phone the converter refuses**, and **clients whose records were incomplete**: client ids only, from the runs of the current and the last complete pass. Staff can correct uCRM or add the number by hand;
- **the active rows:** +number, client #, added by, since when, each with **Release**. On an unmarked row, the confirmation says the client still carried the tag at its last complete read, and that the next read will hold the number again;
- **the history:** lifted rows, who lifted each, when, and the mark it carried;
- **Check a client now**, shown only while the switch is on. The admin types a client id. The screen makes one `GET clients/{id}`, with the short timeouts page reads use (`R/lib/CrmApiClient.php:89-101`), then runs `applyClient(…, 'staff #N')`. It adds and marks at once. An UNKNOWN read puts the client on the retry list.

**Staff acts are recorded on the rows and in the log, never only in a pruned table** (review 2, problem 9). Each act needs a staff id above 0 (`$retailer['id']`, as `wa_ai_setup.php:318` reads it):
- **Release** sets `lifted_by = staff #N` on the row, which is never deleted, and writes one log line per row naming the staff id;
- **Check a client now** stores `added_by = staff #N` on every row it adds, and writes one log line naming the staff id and the client id, even when it adds nothing;
- **Stop retrying** removes the client from the retry list. Its log line, naming the staff id and the client id, is the record.

### XT.4.10 Configuration (VIP-tag style)

| Key | Default | Meaning |
|---|---|---|
| `no_ai_tag_enabled` | off | The writers' switch (§XT.4.11). It is also master's `flag` |
| `no_ai_tag_id` | **none** | The uCRM tag id: 19, after N-XT1 |
| `no_ai_tag_name` | **none** | The expected name ("No Auto Reply"). The screen notes when uCRM gives the id another name. It decides nothing |
| `no_ai_tag_add_source` | **none** | `list`, `filter` or `sweep`, set from N-XT3 and N-XT4b |
| `no_ai_tag_read_fail_hours` | 2 | Whole hours from 1 to 168 (§XT.4.12) |
| `no_ai_tag_unread_days` | 1 | Whole days from 1 to 30 (§XT.4.12) |

**`tools/set_config.php`** gains these keys. It refuses to turn the switch on unless three things are set: a positive id, a name that is not blank, and an add source.

**Why there is no built-in id.** Ids differ between CRMs. The VIP default, 84, points at South Sudan's CRM (`R/lib/StarlinkBlockService.php:1036-1037`; `R/docs/00-MUST-READ-DISHNET-PLATFORM.md:88-90`).

### XT.4.11 Scope and the switch

**Uganda only**, at every site:
- the webhook path and the screen through `StaffJobsGate::applies` (`R/lib/StaffJobsGate.php:18-35`);
- the job with `'uganda' => true`;
- the readers, which are already Uganda-gated.

The migration runs everywhere and creates the tables empty. South Sudan never reads them.

**Behind `no_ai_tag_enabled`: the writers.**
- The webhook path (`noteRead`, `onWebhook`).
- The job: master dispatches it only while the switch is on (`R/cron/master.php:339-342`).
- "Check a client now".

**Not behind it: the readers.** That is `held()`, `heldClient()` and `heldPhones()` at every site of §XT.4.7, the second `NOT EXISTS` in `followup_scan`, the second `$col` in `OfferAudience`, the Inbox status and the screen. Release also works with the switch off.
- From the deploy, these read `wa_no_ai_tag`. Until the switch is on, nothing writes it, so it is empty, and an empty, readable table holds no number. **Behaviour is unchanged until then.** This is Part X's own rule: "The list itself is the switch" (D76:988).
- **The trade.** A missing or unreadable table makes the readers throw, and each site then does what Part X does for an unreadable list (§XT.4.12, first row), whether the switch is on or off.
  - **The guard:** the deploy script refuses when the new self-check row is missing, as 5.18.107's did for 092 (D76:961).
  - The readers are kept off the switch because turning it off would otherwise release every tag hold at once.
- **The proof** (§XT.4.14): with the table present and empty, each holding site's events, sends and counters equal 5.18.108's on the same data.
  - The positive control is one tag row for the sender, which must then hold at each site. This shows the test reads the table it calls inert.
  - The weakened copy "a missing table read as empty" must be caught.

### XT.4.12 Failure rules

| Case | Result |
|---|---|
| `wa_no_ai_tag` cannot be read, including after a migration that failed | `held()` and `heldPhones()` throw, so each site does what Part X does for an unreadable list (§XT.2.2, last column). Every Uganda customer's AI reply is held and dies into one central alert per conversation, with no hand-over (D76:955-987). The watchdog filters nothing and pages. Step 8b1 writes one log line and raises no alert. The deploy script checks the self-check row |
| The webhook's re-read fails, the read is UNKNOWN, or `applyClient` throws | The client goes on the retry list. If that write fails too, the job's next complete read holds it (§XT.4.3) |
| A 404 | UNKNOWN. The client stays on the retry list and is retried. **It is never dropped** |
| The job cannot read uCRM | The run is recorded partial. Nothing changes for clients not read, and the retry list stays |
| **No successful reconcile read for longer than `no_ai_tag_read_fail_hours`** | **One central alert a day** (`AlertService::notify`, key `no_ai_tag_reads_failing`, cooldown 1440 minutes). **The clock is the end of the last run with `reads_ok`, and nothing else.** A client on the retry list never moves it, so one client that keeps failing never makes this alert claim that uCRM cannot be read. Text: "⚠️ DishNet: the "No Auto Reply" tag sync has not been able to read uCRM for more than N hours. A client tagged in uCRM since then is NOT held yet, so the assistant may answer them. Until this clears, add such a client's number on Engage → WhatsApp → AI setup → Numbers the assistant never answers." |
| **A client on the retry list for longer than `no_ai_tag_unread_days`** | Listed on the screen by client id, and **one central alert a day** naming the client ids: at most 10, then a count (key `no_ai_tag_clients_unread`). It is not sent while the row above holds. Text: "⚠️ DishNet: the "No Auto Reply" tag sync could not read uCRM client(s) #… for more than N day(s). If one of them carries the tag, the assistant may still answer them: add their number on Engage → WhatsApp → AI setup → Numbers the assistant never answers. The same screen lists them." |
| A run reads records but none is complete | Nothing changes. The screen says "uCRM's client records lack a tag list or contacts", and one central alert goes a day (key `no_ai_tag_records_incomplete`) |
| The tag is deleted or renumbered in uCRM | Rows are marked; nothing is released (§XT.4.6) |
| A rollback to 5.18.108 | The old code does not read the new tables, so tag-held numbers get AI replies again. Staff rows are unaffected. The rollback note must say so |

**Limits of the alerts, stated.** The job raises them, so a master that does not run raises none. With `alert_whatsapp` empty, `notify` records `no_alert_number` and sends nothing (`R/lib/AlertService.php:64-69`).

**The residual window.** A client tagged in uCRM may get AI replies until the next complete read of that client:
- seconds, if N-XT5 confirms the webhook and the re-read succeeds;
- otherwise, until the job reads the client. For a client on the retry list that is the next run. Otherwise it is within one pass of the add source (§XT.4.4). Master is expected about every five minutes (`R/main.php:442`; `R/cron/master.php:106`), and N-XT7 reads the real cadence;
- for as long as uCRM cannot be read (§XT.3.1).

While the window matters, staff add the number on Part X's list at once (§XT.1). It matters before the switch-on, during an outage, if N-XT5 fails, and for the numbers of §XT.1's limits.

### XT.4.13 Log lines

None of these carries a phone number or a name.

- `[wa_no_ai_tag] row #N added for uCRM client #C (tag #T) by ucrm-webhook|ucrm-sync|staff #id`
- `[wa_no_ai_tag] row #N marked tag_removed|number_removed for uCRM client #C — waiting for staff`
- `[wa_no_ai_tag] row #N mark cleared for uCRM client #C (tagged again)`
- `[wa_no_ai_tag] row #N released by staff #id (mark: tag_removed|number_removed|none)`, one line per row
- `[wa_no_ai_tag] client #C checked now by staff #id: tagged|untagged|unknown — added A, marked M`
- `[wa_no_ai_tag] client #C to read again (no_connection|not_found|http|not_the_record|incomplete|local)`
- `[wa_no_ai_tag] client #C: retrying stopped by staff #id`
- `[wa_no_ai_tag] run #R complete|partial (list|filter|sweep): pages P, clients read N, incomplete I, tagged T, added A, marked M, cleared K, numbers refused F, retried X, cleared from retry Y`
- the webhook's `whLog`: `no_ai_tag: client #C tagged|untagged|unknown — added A, marked M`
- the worker: `conv X: the assistant is off for this number (uCRM tag row #M, client #C) — not answered; staff alert …`

**The rows are the record.** They carry `added_by` and `added_at`, `lifted_by` (always a staff id) and `lifted_at`, and the mark frozen with the lifted row. Nothing in `wa_no_ai_tag` is ever deleted. The retry list and the runs table are not records of acts.

### XT.4.14 Tests

The new files are `R/tests/quote_followup/XT_tag.php` and `R/tests/quote_followup/mutants_XT.php`. They are synthetic only: numbers from a fixed test range, and no real client.

**What the assertions cover:**
- **The phone form.** Local `0…`, `+256…`, `256 0…` and a foreign number each store the converter's form. A refused number is counted, never stored and never logged. A null or blank contact phone is no number, not a refusal.
- **UNKNOWN changes nothing: no row, no mark, no cleared mark.** One case each:
  - null;
  - `['raw' => …]`;
  - another id, or no id;
  - the tag field absent, not a list, or holding an element that is not an object or has no integer id;
  - `contacts` absent or not a list;
  - a contact without a `phone` field;
  - a page that is not a list;
  - a 404.
  
  Two more cases: a record with both `attributes` and `tags` is read from `tags` only, and an empty page `[]` ends a pass as complete.
- **The per-client rule:**
  - add, then an idempotent re-add;
  - `number_removed`, and none while the client has a refused phone;
  - `tag_removed`;
  - a mark cleared when the client is tagged again with the number;
  - shared numbers;
  - staff and tag rows independent in both directions.
- **Nothing lifts by itself.** The count of active rows never falls on any path but Release: the webhook, the job in each mode, "Check a client now", a deleted tag, and every client read UNTAGGED. **Positive control:** one Release makes it fall by one. The schema refuses a lift whose `lifted_by` is not `staff #N`, `ucrm-sync` for example.
- **The schema.** A lifted row cannot be re-activated, and neither its mark nor its lifted fields can change. The identity columns are fixed, and a row is never deleted.
- **The webhook path:**
  - a failed re-read is on the retry list before the 200 "skipped";
  - a `['raw' => …]` answer is recorded `not_the_record`, and an incomplete one `incomplete`;
  - `applyClient` throwing on a locked database records `local`;
  - when that write fails too, there is one log line and the webhook's answer is unchanged;
  - the hook runs for a client with no KYC application, which proves it sits before `:2502`, and it runs on `client.add`.
- **The job:**
  - the budget defers a run;
  - no GET starts that `mayStart` refuses;
  - the retry list uses at most the first half of the budget;
  - the cursors resume;
  - a client absent from a filtered answer is never marked;
  - a 404 keeps the client on the retry list, and a complete read takes it off;
  - the job stands immediately before `offers_send` in master's table.
- **The alerts:**
  - the read-failure alert fires after the bound, once a day, and never while reconcile reads succeed;
  - **it does not fire when one client keeps failing while the rest read.** Positive control: a run where every read fails does raise it after the bound;
  - the clients-unread alert fires after N days, names client ids only, and is not sent while the read-failure alert holds;
  - the records-incomplete alert.
- **Every holding site of §XT.4.7 holds a tag-only number, marked or not.** Part X's scenarios run again with a tag row: `X_noai.php`, `XW_noai_web.php`, `WB_burst.php` and `R/tests/voice_ack/A_gates.php`.
- **The readers are inert on an empty table** (§XT.4.11):
  - with `wa_no_ai_tag` present and empty, and the switch off or on, each site's events, sends and counters equal 5.18.108's on the same data;
  - positive control: one tag row holds at each site;
  - with the switch off and a row present, the number is still held.
- **An unreadable `wa_no_ai_tag`** gives Part X's behaviour at each site, as §XT.2.2's last column states.
- **The win-back:**
  - an unconvertible phone with only tag rows present is not held by the `unconvertible` rule;
  - a tagged client is held by its id, through `heldClient`.
- **The alert recipient.** The tag alert goes to the line owner, else to the central number. Two leads are planted:
  - one the conversation is already linked to (as `AiLeadService::capture`'s last-9 match would link it);
  - an open lead with the same last nine digits.
  
  Neither lead's salesperson is reached, and Part X's `listed()` keeps its rule.
- **The Inbox:** the status sources and the mark; 409 on "on" for a tag-only number; "off" on a tag-held number adds a staff row.
- **Staff acts:** Release, Check and Stop retrying are each refused without a staff id, and each writes one log line naming it.
- **South Sudan:** nothing reads or writes the new tables, and the job is not dispatched.
- **No test number appears in any output:** every log line, alert, run row and retry row is searched for the planted digits.

**The weakened copies.** Each must be caught:
- one per holding site, ignoring the tag table at that site only (about 12 copies);
- each UNKNOWN read as a change: an absent tag field, absent contacts, a contact without a phone field, and a `['raw' => …]` answer or another id;
- a 404 that drops the client from the retry list;
- the name deciding an addition;
- `attributes` read before `tags`;
- last-9 matching in `held()`;
- any automatic lift, by the webhook, the job or the check;
- a mark taken from a client's absence in a filtered answer;
- `number_removed` without the refused-phone exception;
- a mark not cleared when the client is tagged again;
- an `applyClient` failure not put on the retry list;
- the job ignoring `JobBudget`, or the retry list using the whole budget;
- the read-failure clock counting the retry list;
- the clients-unread alert sent while the read-failure alert holds;
- `anyActive()` made a union in the win-back;
- a tag alert that reads the conversation's lead or `LeadMatcher`;
- `wnat_lifted_frozen` with a column list that leaves out `mark`;
- the webhook hook placed after the KYC early return;
- the job placed after `offers_send`, or dispatched on South Sudan;
- a log line printing the number;
- a missing table read as empty;
- a staff act accepted without a staff id;
- `set_config` allowing the switch on without the id, the name or the add source.

**The other suites:** Part X's suites and `R/tests/test_event_processor_protected.php` run unchanged.

### XT.4.15 The rehearsal and deploy checks

**The rehearsal** joins 5.18.109's chain. On a data directory built by 5.18.108:
- the migration applies, and its self-check row reads 8;
- with the switch off and the table empty, a scenario matches 5.18.108's output;
- a fake uCRM serves synthetic clients, one of them tagged, with two contacts;
- a posted `edit` adds the rows;
- after an untag and an `edit`, the rows are marked and still hold. A staff Release lifts them with `staff #N`, and a message is then answered;
- with uCRM down, a posted `edit` only puts the client on the retry list. When uCRM returns, the job adds the rows;
- with every read answering 404 (a wrong base URL), nothing leaves the retry list, and after the bound the read-failure alert goes;
- with one client failing while the rest read and the clock moved, the clients-unread alert goes and the read-failure alert does not;
- then the 5.18.108 code opens the directory and ignores the new tables.

**The deploy script** refuses when the new self-check row is missing.

### XT.4.16 The owner's steps after the deploy

1. Set `no_ai_tag_id=19`, `no_ai_tag_name=No Auto Reply`, and `no_ai_tag_add_source` as the readings decided.
2. Turn `no_ai_tag_enabled` on.
3. On the AI setup screen, check three things:
   - the tagged client appears with as many rows as it has accepted contact numbers;
   - a successful reconcile read is recent;
   - the retry list is empty.
4. Test on the same kind of client as §XT.6.2: an existing test client with no KYC application, whose only contact is a spare test number that staff hold. Two kinds of number never reach the assistant, so the test number must be neither:
   - a colleague's number: the webhook keeps it for the team (`R/evo_webhook.php:326-337`, Uganda) and the worker stops it (`R/workers/AiReplyWorker.php:236-240`);
   - one of DishNet's own lines: with the channel registry on, the webhook keeps it for the team too (`R/evo_webhook.php:345-358`).
   
   Then:
   - Tag the client, wait for its row, and write in. **Expected:** no reply, and one alert, to the line owner of the number written to if it has one, else to the central number.
   - Untag the client, and wait until the screen shows "tag removed — waiting for staff". Write in. **Expected:** still no reply.
   - Press Release, then write in again. **Expected:** an answer.
5. Lift the interim Part X entries for tagged clients, or keep them. The two lists are independent.

---

## XT.5 Decisions for the owner (each with a recommended default)

| | Question | Recommended default |
|---|---|---|
| **XT-O1** | Which release? | **5.18.109**, beside H, S, N, L, E and V/U. Its own release is the alternative. 5.18.108 stays QF alone |
| **XT-O2** | Does the tag stop only AI replies, or also follow-ups, quote chase, offers, win-back and the voice acknowledgement? | **All of them, exactly as Part X.** One meaning of "assistant off" |
| **XT-O3** | Who is told when a tagged client writes in? | **The line owner, else the central number**, cooldown 3 h. Never the conversation's lead link and never a last-9 match. The chat is never handed over, so it is never marked Needs Reply. Alternative: also mark Needs Reply |
| **XT-O4** | When the tag is removed? | **The rows are marked "tag removed — waiting for staff", and a staff member presses Release.** The number is answered from the next new message. Nothing earlier is answered again, and quote-chase holds stay |
| **XT-O5** | A number shared by a tagged and an untagged client? | **Held.** The untagged client loses AI on that number too, and staff see why |
| **XT-O6** | Which numbers of a tagged client? | **Each contact's `phone` field.** Other keys only if N-XT4 shows uCRM uses them |
| **XT-O7** | Match the tag by name as well as id? | **Id only.** The name is shown on the screen when it differs, and decides nothing |
| **XT-O8** | A tagged client archived or deleted in uCRM? | **Keep it held and show it.** Staff release its rows and may stop retrying it |
| **XT-O9** | **Release automatically when a complete read shows the tag gone?** | **No: staff release.** The risks of automatic release: a tag deleted, renumbered or returned in a new shape would read as untagged and release every tagged number (review 1, problem 3). A per-run guard lets that release drip across runs without an alert, and on the 404 path the tag counted as confirmed from an earlier pass (review 2, problem 2). Confirming reads need budget kept for them, or in `sweep` mode untagging never takes effect (review 2, problem 3). An empty JSON object reads as an empty list (`R/lib/CrmApiClient.php:487`). Automatic release would bring back a windowed guard, confirming reads, tag confirmation from the current pass, an approval step and their records. Its benefit: untagging takes effect without a staff step |
| **XT-O10** | Turning the switch off? | **The writers stop, and the rows still hold.** Staff release them row by row. Alternative: a "Release all", offered only while the switch is off |
| **XT-O11** | If neither the client list (N-XT3) nor a tag filter (N-XT4b) carries the tag and the contacts? | **The sweep, whatever its length.** The screen shows its progress. Alternative, not recommended: additions from the webhook, the retry list and "Check a client now" only. Then a webhook whose retry write also failed is never caught |
| **XT-O12** | Interim, before 5.18.109 | **Yes: staff add the tagged client's numbers on Part X's list now** |
| **XT-O13** | Win-back, for a contact phone the converter refuses | **Keep Part X's rule: the staff list only (`anyActive()` unchanged).** The tag holds the win-back by number and by client id. Alternative: the union, so any tag row holds every client's unconvertible phone |
| **XT-O14** | Part X's own alert recipient, which can reach a last-9 match through the stored lead link and through `LeadMatcher` | **Keep it unchanged in 5.18.109** (D76:942, live since 30 Nov), and put the change to the owner on its own. Alternative: the tag rows' rule for Part X too (line owner, else central), re-anchoring Part X's weakened copies |
| **XT-O15** | Staff warning when the tag sync cannot read uCRM | **After 2 hours with no successful reconcile read, one central alert a day**, naming the tag sync and pointing to the manual list |
| **XT-O16** | A client whose read keeps failing | **Retried every run and never dropped on a 404.** After 1 day it is listed by client id, with one daily alert. Staff may stop retrying it. Alternative: give up automatically after N days |
| **XT-O17** | If the read-only N-XT5 is inconclusive, may staff make one deliberate tag change in uCRM (§XT.6.2)? | **Yes, once, on an existing test client with staff-held contacts and no KYC application. Never a new client.** Alternative: build without it |
| **XT-O18** | Must the tag's name be set to turn the switch on? | **Yes.** It is how the screen shows that the id now carries another name |

---

## XT.6 Readings needed before building

### XT.6.1 The readings (read only, on the server)

**The reading script.** One new script, `scripts/no-ai-tag-readings.sh`, with its `.php`, modelled on `scripts/part-e-readings.sh` (`:1-40`):
- it runs inside the plugin's container as the book's owner;
- it uses the installed plugin's uCRM client through a GET-only wrapper, as `GetOnlyCrm` does (`scripts/part-e-readings.php:57-68`). **The wrapper's allow-list adds `client-tags` and `clients/[0-9]+`.** The existing pattern allows `clients` only when it is followed by `?` or the end of the path (`:59`);
- it opens the book read-only;
- it masks every run of 9 or more digits before printing;
- it writes its log at mode 600 under `/root/dnb-sales/`.

It prints counts, ids, key names, forms and times. It never prints a name, a phone number, an e-mail address or a message text, and it changes nothing.

**The command,** run as root on the host, on its own:

`cd /opt/dishnet && git pull origin <branch> && bash scripts/no-ai-tag-readings.sh <client id>`

The `<client id>` is the number in the tagged client's uCRM page address. **Send back the log file (cat it), never a copy of the terminal.**

| | Reading | What it prints | Settles |
|---|---|---|---|
| **N-XT1** | `GET client-tags` | Every tag's id and name, and whether id 19 is named "No Auto Reply". A 404 is reported as such, and the owner then reads the name on the uCRM page. **The path is UNVERIFIED** | The tag id and its name |
| **N-XT2** | `GET clients/<client id>` | The top-level key names. For `tags`: present or not, its type, its element key names, and whether id 19 is present and with which name. For `attributes`: present or not, and its element key names. For `contacts`: its type, the key names of its contacts, and whether each carries `phone`. The seconds the GET took | The field names and shapes for a complete read; the `attributes` defect (§XT.2.6); the seconds per GET for the sweep |
| **N-XT3** | `GET clients?limit=100&offset=…`, every page | Total clients, pages and seconds per page. **Whether list rows carry the tag field, and `contacts` with a `phone` key** (the code assumes they do, `R/lib/ClientSearchIndex.php:75-78` over `R/cron_sync.php:195-206`, but it has never been measured). How many clients carry id 19. Whether paging repeats, and whether the order is by id | Add source `list`, or not; the client count for the sweep |
| **N-XT4** | Contact numbers across all clients | Counts per form only: local `0…`, `+256…`, `256…`, foreign, and refused by `NoAiList::convert`. **Contacts without a `phone` key** (a count). Contacts with more than one phone key, and which keys. Clients with 2 or more numbers. Numbers shared by 2 or more clients. Any top-level phone keys | XT-O5, XT-O6. A non-zero count of contacts without `phone` means those clients would read UNKNOWN and never be held, so it is decided before the build |
| **N-XT4b** | A tag filter on the client list | The owner reads uCRM's own API documentation on the server for a filter by tag. If one is named, one GET with it, whose count is compared with N-XT3's. A filter that answers every client is not used. **UNVERIFIED that one exists** | Add source `filter`, or not |
| **N-XT5** | Did the owner's own tagging fire `edit`? (read only) | From `webhook_log.json` (written by `whLog`, `R/webhook.php:141-160`; event and `entity_id` at `:904`; the last 300 entries are kept, `:158`): the time span the log covers, and the time of each `client.edit` entry for `<client id>`. The owner then reads uCRM's System → Webhooks → Request log for the time they added the tag: event types and response codes only (`docs/07-change-control.md:956-963`). The Request log's retention is UNVERIFIED | Whether adding a tag fires `edit`. If neither log covers the moment, the result is inconclusive: see §XT.6.2 |
| **N-XT5b** | The test client for §XT.6.2 (only with `--test-client <id>`) | Whether the plugin holds a KYC application for that client id, and if so, whether its `is_lead` agrees with uCRM's `isLead` (yes or no). The client's contact count | Whether §XT.6.2 can run without a message going out |
| **N-XT6** | The webhook endpoint's event types | Already read as "Any event" (`docs/07-change-control.md:963-969`). The owner re-confirms it on the same page | That `edit` is subscribed |
| **N-XT7** | How often master runs | Section N-HL12 of `scripts/part-e-readings.php` (`:950`), already written | The job's real latency |

**Not needed by this design:**
- whether `clients?direction=DESC` orders by modification time;
- whether **removing** a tag fires `edit`. It decides only how soon a mark appears.

### XT.6.2 An owner's step before the build: one uCRM change (not a reading)

**XT-S1 is a change to uCRM, not a reading.** It runs only if N-XT5 is inconclusive, and only with the owner's yes (XT-O17).

**What it is.** On the chosen test client, staff add tag 19, wait one minute, then remove it, so the client ends as it began. The script then runs with `--since 30 --test-client <id>` and counts that client's `client.edit` entries with their times. The owner reads uCRM's Request log for the same minutes.

**The test client must:**
- **already exist. Never create one for this.** Creating a client fires `client.add`, which sends the welcome WhatsApp (`R/webhook.php:975-1017`). It may also alert the admin about a duplicate phone (`:937-973`), and with `identity_enabled` on it reserves an e-mail identity (`:1024-1040`);
- hold only contacts that staff hold, never a customer's;
- have **no KYC application** in the plugin (N-XT5b).

**Its side effects, named.** Each tag change may fire `client.edit`. Today's handler then does three things:
- it refreshes the cache and the search index, which is local data only (`R/webhook.php:2466-2489`);
- with no KYC application, it stops there (`:2500-2503`);
- **with an application**, it writes the application, and it may send "Lead Converted!" and "Welcome to DishNet!" (`:2531-2577`). That is why the test client must have no application.

Nothing reads the tag today, so the assistant's behaviour does not change.

---

## XT.7 What this design does NOT do

- It does not change Part X's table, triggers, the meaning of its screens, or staff entries. Nothing in Part XT lifts a staff row.
- **It never lifts a row by itself.** Every lift is a staff member's Release, recorded on the row.
- It never resolves a client from a phone number, and never matches on the last 9 digits. That holds for the hold and for a tag row's alert, which reads neither the conversation's lead link nor `LeadMatcher`. Part X's own alert keeps its decided rule, which can (D76:942; XT-O14).
- It never calls uCRM while a message is being answered.
- **Until a complete read succeeds, it does not hold a client tagged while uCRM cannot be read** (§XT.3.1). It retries, catches up and tells staff, and no more.
- **It does not hold a tagged client on a number that is not on their uCRM contacts, or on one the converter refuses.** Staff add such a number to Part X's list. The screen lists the refused phones by client id.
- **It does not hold a client whose record is incomplete** (§XT.4.2). That client is listed by id.
- It does not stop invoices, receipts, payment reminders, staff messages, or anything staff trigger.
- It does not cover:
  - the website chat, which has no number (`R/web_chat.php:431`);
  - the sibling `dishnet-ai/` plugin (`docs/55:206`);
  - the inert legacy `WaMessageProcessor` path (D76 §X.3).
- It does not write tags to uCRM. The one uCRM change in this document is the optional, owner-approved XT-S1 (§XT.6.2).
- It does not fix the `attributes ?? tags` defect (§XT.2.6), and it does not change the VIP guard.
- It does not answer messages again, reopen closed follow-ups or lift quote-chase holds.
- It does not touch South Sudan.
- It does not ship in 5.18.108. Nothing is built until the owner approves this design and §XT.6's readings are back.

---

## XT.8 Review record

### Review 1 (draft 1 → draft 2)

Review 1 checked 104 claims and found 19 problems. They are recorded as resolved in draft 2. Where draft 3 changed a resolution, Review 2 below says so.

1. **unsafe — "nobody can add the tag while uCRM is unreachable":** withdrawn. The tag takes effect from the last successful read, and mitigations were added (`R/lib/CrmApiClient.php:486`, `:488`).
2. **unsafe — a failed `client.edit` re-read was lost:** it is now recorded and retried by the job. Redelivery is UNVERIFIED (`docs/45…:361`).
3. **unsafe — the webhook could lift past the guard:** made add-only in draft 2. **Draft 3:** nothing lifts by itself (§XT.4.2).
4. **rule-breach — the alert could reach a salesperson through `LeadMatcher`:** `NoAiAlert::tagged` skips it. **Draft 3** also skips the lead link (Review 2, P4).
5. **unsafe — N-XT5 was not read-only:** now a log lookup. The tag change is the owner's step XT-S1 (§XT.6.2).
6. **wrong-fact — the cache claim:** corrected (§XT.2.4).
7. **wrong-fact — the 60 s job limit:** replaced by `JobBudget` (§XT.4.4).
8. **wrong-fact — `@lid`:** corrected; the webhook skips such a message (§XT.4.5).
9. **contradiction — "holds everyone at every site":** stated per site, as Part X has it (§XT.2.2, §XT.4.12).
10. **contradiction — `lift_reason` unprotected:** **draft 3** has no `lift_reason`. A lifted row is frozen whole by `wnat_lifted_frozen`, with no column list (§XT.4.1).
11. **contradiction — the win-back union:** `anyActive()` stays staff-only (§XT.4.7, XT-O13).
12. **wording — `whVerified` passes `['raw' => …]`:** that answer is UNKNOWN (§XT.4.2).
13. **wording — the `GetOnlyCrm` regex:** `clients/[0-9]+` is added (§XT.6.1).
14. **wording — the welcome's lines:** `R/webhook.php:975-1017` (§XT.2.2).
15. **wording — X-O1 cited for "never Needs Reply":** now D76:899 and :954.
16. **wording — the deploy citation:** `docs/07-change-control.md:17273`, `:17281`.
17. **wording — "tag 84 lives on South Sudan's CRM":** the comment is quoted as it reads, with the platform document cited.
18. **wording — the 540 citation:** `R/cron/master.php:306`, `:308`, `:299-301`.
19. **wording — `CustomerIdentity`'s country rule:** corrected (§XT.2.5).

### Review 2 (draft 2 → draft 3)

Review 2 checked 131 claims. Eighteen of review 1's problems were resolved and P4 only partly. It found 12 new problems. Each is resolved below.

- **P4 (partly) — the tag alert still used the conversation's lead link, which can be a stored last-9 match:** the tag alert now goes to the line owner, else to the central number. It reads neither `wa_conversations.lead_id` nor `LeadMatcher`, and a test plants both kinds of lead (§XT.4.9). Part X's rows keep their rule, stated, and XT-O14 offers the same change.
1. **wrong-fact — "the link is set by staff":** corrected. `AiLeadService::capture` and two staff actions link by the last nine digits (`R/lib/AiLeadService.php:168-169`, `:210`, `:396-401`; `R/api/index.php:1091-1093`; `R/includes/api/api_leads.php:354-358`). Resolved with P4.
2. **unsafe — the per-run guard let a release drip across runs:** withdrawn with automatic release. A deleted or renumbered tag only marks rows (§XT.4.6), and the risk is named in XT-O9.
3. **contradiction — no budget for confirming reads, and an unstated removal latency:** there are no confirming reads. The retry list uses at most the first half of the budget. A mark's latency is stated and marked UNVERIFIED (§XT.4.4), and the Inbox no longer promises ten minutes.
4. **unsafe — absent `contacts` gave an empty set:** a complete read now requires `contacts` as a list and a `phone` field on each contact; otherwise it is UNKNOWN. N-XT3 and N-XT4 print both, and `list` mode is chosen only if list rows carry them (§XT.4.2, §XT.6.1).
5. **unsafe — a 404 deleted waiting clients:** a 404 is UNKNOWN. The client is retried and never dropped, and after N days it is shown by client id. It leaves the list only after a complete read, or by a staff act (§XT.4.1, §XT.4.4).
6. **unsafe — an `applyClient` failure was dropped:** every failure after receipt puts the client on the retry list, in its own statement and try. The bound if that fails too is stated (§XT.4.3).
7. **unsafe — numbers not on the contacts, and refused numbers, were not stated:** both are now in §XT.1, §XT.4.6 and §XT.7, with the interim. Refused phones are listed by client id (§XT.4.9).
8. **contradiction — "every new behaviour sits behind a switch":** restated. The writers are behind it and the readers are not. §XT.4.11 states the trade, the deploy guard, and the test with its positive control.
9. **contradiction — staff acts were recorded on a pruned table:** the approvals are gone. Release sets `lifted_by = staff #N` on the row, Check sets `added_by = staff #N`, and every staff act logs the staff id. The runs table records no act (§XT.4.9, §XT.4.13).
10. **wording — the job's place:** immediately before `offers_send`, so `R/cron/master.php:307` stays true and offers read the holds refreshed in the same cycle (§XT.4.4).
11. **wording — citations:** `scripts/part-e-readings.php:85` (§XT.4.2). `R/evo_webhook.php:326-337` covers colleagues on Uganda, and `:345-358` DishNet's own lines with the registry on (§XT.4.16).
12. **wording — the read-failure clock:** it is only the end of the last run with a successful reconcile read. A client that keeps failing is shown and alerted by client id, never as "uCRM cannot be read" (§XT.4.12).

**Also removed in draft 3, though no review asked:** "Release all", the `client-tags` confirmation read, `lift_reason`, the "in job" flag, and the win-back's own read of the record's tag. Every hold is now a row.
