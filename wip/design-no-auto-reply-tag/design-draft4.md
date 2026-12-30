# Part XT: a uCRM client tag "No Auto Reply" stops the assistant (design, draft 4, 14 December 2026)

**Status:** DESIGN ONLY. Nothing is built, and nothing changes on the server or in uCRM.
- **The software only adds holds and marks them. Only a staff member lifts one** (as in draft 3). Draft 4 applies review 3 (§XT.8):
  - an empty answer is never a read, and a pass completes only with a positive control;
  - a number on both lists alerts by the tag's rule;
  - only phones written with a country code are held;
  - whether the client list is complete is now a reading;
  - the retry share of the budget is guaranteed;
  - "Stop retrying" is kept on a durable row.
- Part XT is proposed for **5.18.109**. By the owner's word, 5.18.108 is Part QF alone (`docs/77-uganda-quotation-fields-5-18-108-design.md:3-7`; `docs/07-change-control.md:17432`).
- It is for Uganda only. **Everything that reads uCRM for the tag sits behind a switch that is off at the deploy**: the webhook path, the job, "Check a client now" and the win-back's check.
  - **The local readers are not behind it.** From the deploy they read the new table. Nothing writes that table until the switch is on, so behaviour is unchanged until then (§XT.4.11; the test is in §XT.4.14).
  - South Sudan stays byte for byte as it is.
- §XT.6's readings come before the build. Facts the code cannot settle are marked **UNVERIFIED** wherever they are used.

**Asked for** (the owner, 14 Dec, paraphrased): in uCRM (`crm.dishnetuganda.com`) the owner created a client tag "No Auto Reply" (the uCRM page `…/crm/system/other/client-tags/19`) and put it on a client. They want this: "if we put this tag, our AI does not auto-reply".

**Paths.**
- `R/` is `dishnet-hybrid-sudan/` in `release/5.18.108`. The design was read at `f8881d4`. The branch now stands at cut 3, `3767406`, which differs from `f8881d4` only under `tests/`, so every line number outside `tests/` holds. Where 5.18.109's other parts move a line, the build re-anchors on the text.
- Paths that start `docs/`, `scripts/` or `wip/` are from the repository root. "D76" is `docs/76-uganda-quotation-quoted-no-ai-week-5-18-107-design.md`.

**Names.**
- **"The tag"** is the uCRM client tag "No Auto Reply". Its id is 19 by the owner's URL, and N-XT1 confirms it. **"A tagged client"** carries the tag.
- **"Part X's list"** is `wa_no_ai`, migration 092.
- **"A complete read"** is one uCRM answer about one client that passes every control of §XT.4.2:
  - its `id` is the client asked for;
  - its tag field and its `contacts` field are present, and each is a list;
  - each contact carries a `phone` key.
- **"UNKNOWN"** is any other answer, **an empty answer (`{}` or `[]`) included**.
  - UNKNOWN never adds, marks or lifts a hold, and it never clears a mark.
  - It may put the client on the retry list, and it is counted.
- **"A complete pass"** is a reconcile pass that read at least one row with a positive id **and** saw the control client (§XT.4.4). Any other pass is **INDETERMINATE**.
- **"A mark"** is the state of a held row that a complete read no longer supports. It reads "uCRM no longer shows the tag" or "uCRM no longer shows this number", and the row waits for staff. **A marked row still holds its number.**
- **"Written with a country code"** means a phone that `PhoneNumber` reads as international: it has a leading `+`, a `00` prefix, or 11 or more digits (`R/lib/PhoneNumber.php:49-56`).
  - A phone in **national form** has a leading 0, or is 9 bare digits (`:57-58`).
  - A phone in national form is **ambiguous** (§XT.2.5).
- **"The retry list"** holds the clients the plugin must read again.
- No client, name or phone number appears in this document.

---

## XT.1 The answer

**Yes, it is possible, and most of it already exists.**
- 5.18.107's Part X has been live on Uganda since 30 Nov. It was pushed that day (`docs/07-change-control.md:17273`) and deployed the same day (`:17281`).
- For a number on its list, Part X already does everything the owner asks for:
  - no AI reply, voice acknowledgement, follow-up, quote chase, offer or win-back;
  - invoices, receipts and reminders still go;
  - staff are told when the number writes in.
- What Part X lacks is a link from a uCRM tag to the numbers it should hold. Part X is keyed by phone only, and its only writers are two admin screens.
- The plugin can already read a client's tags: the VIP guard does it (`R/lib/StarlinkBlockService.php:1017-1076`). It can also re-read a client when uCRM says the client changed (`R/webhook.php:2456-2489`).

**The recommended design:** a second list, `wa_no_ai_tag`, holds the exact numbers on a tagged client's own contacts that are written with a country code. Every place that reads Part X's list reads this list too.
- **The webhooks.** `client.edit` and `client.add` add rows at once. That takes seconds, if N-XT5 confirms that uCRM sends `edit` when a tag is added.
- **The job.** A periodic job retries every client whose read failed. It also reconciles every client the uCRM list returns. It is the backstop.
- **Nothing lifts a row by itself.** When a complete read no longer shows the tag, or a held number, the row is marked and shown on the AI setup screen. A staff member checks the client in uCRM and presses Release.
- Staff rows on Part X's list are never touched.
- For a held number, the assistant behaves exactly as under Part X.
- uCRM is never called while a message is being answered.

**What it cannot promise.**
- **The tag takes effect from the last complete read of that client.** A client tagged while the plugin cannot read uCRM is **not** held until a read succeeds (§XT.3.1). After 2 hours with no successful read, staff get one alert a day.
- **Only contact phones written with a country code are held** (XT-O19). The assistant answers these until staff act:
  - a number that is not on the client's uCRM contacts;
  - a contact phone in national form, which may be another country's number (§XT.2.5);
  - a phone the converter refuses.

  The screen lists such clients by id (§XT.4.9).
- **The remedy** is one of two acts:
  - retype the phone in uCRM with its country code. The next complete read holds it, or "Check a client now" does at once;
  - add the number the client actually writes from on Part X's list. The Inbox toggle takes it from the chat itself.

  A refused uCRM phone cannot be added to Part X's list as typed, because `add()` runs the same converter (`R/lib/NoAiList.php:130-131`).
- **A client the uCRM list does not return is held only by the webhook, the retry list or "Check a client now"** (§XT.4.4). Leads and archived clients may be such clients. Whether the list omits them is UNVERIFIED (N-XT3).
- **Removing the tag does not turn the assistant back on by itself.** A staff member releases the number (§XT.4.6).

**What the owner can do today, with no code:** add the number on Engage → WhatsApp → AI setup → "Numbers the assistant never answers" (`R/tabs/engage/wa_ai_setup.php:1156-1169`).
- It works at once.
- It stays valid after Part XT ships, because the sync never touches staff rows.

---

## XT.2 What exists to build on

### XT.2.1 Part X's list (migration 092)

**The table.** `wa_no_ai` (`R/migrations/092_wa_no_ai.sql:13-28`) has these columns:
- `id`;
- `phone`: international digits, no `+`, 10–15 digits, no leading 0 (`:23`);
- `reason`: optional, at most 200 characters;
- `added_by`: required (`:25`);
- `added_at`, `active`, `lifted_by` and `lifted_at`.

**Its rules.**
- One active row per number (`:29`).
- Rows are never deleted (`:31-32`).
- What was added is fixed (`:33-34`).
- A row is lifted once and stays lifted (`:35-37`).
- Both update triggers name their columns.
- The self-check expects 5 objects (`:48-50`). The construction rules for trigger bodies are at `:5-10`.

**It knows no client and no tag.**
- There is no client id, no source and no sync.
- `reason` is free text, and `added_by` is a staff name (`:16-17`).
- D76 says only "The list covers every channel" (D76:854) and that staff "type the real number on the AI setup screen" (D76:888).

**The converter.** `NoAiList::convert()` (`R/lib/NoAiList.php:51-71`):
- it refuses a blank entry (`:53`);
- it runs `PhoneNumber::international` with the tenant and drops the `+` (`:55-59`);
- for Uganda (dial code 256, nine national digits), it drops a `0` after 256 and refuses any other length (`:62-69`);
- it keeps a foreign number as typed;
- it refuses a number it cannot read, and never stores raw digits (`:56-57`).

**Matching.**
- `listedId()` (`:89-98`) removes non-digits and requires **exact equality** with an active row. It has no last-9-digit fallback, and it **throws** when the list cannot be read.
- `anyActive()` (`:101-106`) has one caller, the win-back (`R/lib/WinBack.php:109`).
- `activePhones()` (`:109-116`) has one caller, the watchdog (`R/cron/wa_watchdog.php:87`).

**The writers.**
- `add()` is idempotent, refuses a blank `by` and runs the converter (`:122-144`, `:130-131`).
- `lift()` works by row id (`:147-154`).
- They are called only from the AI setup screen (`R/tabs/engage/wa_ai_setup.php:305-340`) and the Inbox toggle (`R/includes/api/api_whatsapp.php:43-92`).
- Both are in effect admin-only (`R/lib/WhatsAppAccess.php:55-63`, `:82`, `:103-110`).

### XT.2.2 Where Part X holds a number (every site re-reads the list; there is no cache)

| Site | Source | A listed number | The list cannot be read |
|---|---|---|---|
| Arrival, step 8b1 | `R/evo_webhook.php:392-421` | one `wa.no_ai_alert` event | no alert; one log line without the phone (`:418-420`) |
| AI reply, before the brain | `R/workers/AiReplyWorker.php:247`, `:2060-2072` | settled done, no model call, nothing sent | throws; the attempt is counted |
| The alert event | `:2075-2089` | the alert under `no_ai:<row>` | — |
| `onDead` | `:2092-2109` | no hand-over; one central alert (`:2048-2054`) | no hand-over; one central alert `no_ai_unreadable:conv:<id>` |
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

**What staff see.**
- The message stays in the Inbox, unread. A listed number is never handed over, so the chat is never marked "Needs Reply" (D76:899, :954). Decision X-O1 (D76:2166) covers only the unreadable list.
- One alert goes, by `NoAiAlert::listed` (`R/lib/NoAiAlert.php:48-59`):
  - its key is `no_ai:<row>` (`:36-40`);
  - its cooldown is `no_ai_alert_cooldown_hours`, default 3 (`:24-34`);
  - `onDead` sends it to the central number (`:56`).
- Otherwise the recipient is the first of these that applies (`:78-113`):
  - the line owner, when the channel registry is on (`:81-87`);
  - the conversation's lead, read by conversation id (`:91-96`);
  - `LeadMatcher::find`, the first open lead whose last nine digits match (`:97-100`; `R/lib/LeadMatcher.php:27-48`);
  - the central number.

**The conversation's lead link is not exact either.**
- `AiLeadService::capture` sets it. The worker calls it after a reply that carries a lead (`R/workers/AiReplyWorker.php:459`).
  - It takes the lead already linked to the conversation, else `LeadMatcher::findIndex` on the last nine digits (`R/lib/AiLeadService.php:168-169`).
  - It writes that lead to `wa_conversations.lead_id` (`:210`, `:396-401`).
- Two staff link actions also match by the last nine digits (`R/api/index.php:1091-1093`; `R/includes/api/api_leads.php:354-358`).

**The switch.** There is none: "The list itself is the switch" (D76:988).

### XT.2.3 The VIP tag precedent

`StarlinkBlockService::isVipClient` (`R/lib/StarlinkBlockService.php:1017-1076`) checks three things, in this order:
- an explicit client-id list (`:1021-1028`);
- the tag id `starlink_block_vip_tag_id`, default 84 (`:1037`);
- otherwise the tag name `NO_AUTO_BLOCK`, case-insensitive (`:1038`, `:1066-1067`).

Where it reads the tags:
- from the fresh client's `tags`, when that record's `id` is the client's (`:1042-1043`);
- else from `ucrm_clients_cache` (`:1046-1050`);
- an absent field reads as no tags (`:1043`);
- a cache error fails open (`:1052-1057`).

Its comment reads "Production tag (DishNet CRM): crm.dishnetafrica.com/…/client-tags/84" (`:1036`).
- That host is South Sudan's CRM, per the platform document (`R/docs/00-MUST-READ-DISHNET-PLATFORM.md:88-90`). Tag ids are per CRM.
- docs/45 marks this path "Prod NV", not verified in production (`docs/45-crm-notification-communication-audit-2026-09-30.md:90`).

### XT.2.4 How a client's tags reach the plugin

**`client.edit`** (`R/webhook.php:2456-2489`):
- It re-reads the client from uCRM and never trusts the posted body (`:2466`).
- `whVerified` (`:697-703`) catches **only** null. It then ends the request with 200 "skipped".
- It refreshes the cache and the search index only when the answer's `id` is the client's (`:2467`).
- Its comment says the refresh makes tag changes "visible immediately" (`:2461-2465`). That is an assumption, not a measurement (N-XT5).
- It returns early when no KYC application matches (`:2500-2503`), so new logic must sit before that.

**With a matching application, it writes the application.** It sends messages in one direction only:
- **Lead to regular.** The messages go only when the application is a lead and uCRM's `isLead` is false (`$converted = $wasLead && !$isNowLead`, `:2531-2533`). An absent `isLead` counts as a lead (`:2532`).
  - "Lead Converted!" goes to the registering agent, if they have a phone (`:2552`; sent at `:2558`).
  - "Welcome to DishNet!" goes to the customer, if a phone is present (`:2566`; sent at `:2572`).
- **Regular to lead.** It writes `is_lead` and sends nothing (`:2575-2579`).

**`client.add`** re-reads the client (`:925`) and upserts the index (`:928`). It then does three more things:
- it checks for a duplicate phone, alerting the admin (`:937-973`);
- it sends the welcome (`:975-1017`);
- with `identity_enabled` on, it reserves an e-mail identity (`:1024-1040`).

**Redelivery is UNVERIFIED.**
- docs/45 records "Whether uCRM retries or redelivers: **NV**" (`docs/45-…:361`). After an answer of 200 it probably does not, so today a `client.edit` whose re-read fails is lost.
- The endpoint sends "Any event" (`docs/07-change-control.md:963-969`).
- uCRM events are handled inside the request. Only Splynx events are queued (`R/webhook.php:767-782`).

**The cache is partial.** It is refreshed in five places:
- the delta sync, for the first 100 clients of uCRM's own order (`R/cron_sync.php:184-206`; `R/includes/api/api_crm_sync.php:43-56`);
- `client.edit`, for that one client;
- `ClientInvoiceCacheRefresher` (`R/lib/ClientInvoiceCacheRefresher.php:134-154`), on some invoice and payment events (`R/webhook.php:1225`, `:1632`, `:3835-3887`);
- `ReportingService::refreshFromUcrm`, which fills only an empty cache (`R/lib/ReportingService.php:441-446`);
- the manual full pull (`R/includes/api/api_crm_misc.php:198-225`).

`R/main.php:440-445` says the same.

**No list read names leads or archived clients.**
- Every client list call passes only `limit`, `offset` or `direction` (`R/cron_sync.php:195`; `R/includes/api/api_crm_misc.php:215`, `:1944`; `R/lib/ReportingService.php:444`).
- The index stores `isLead` and `isArchived` when a row carries them (`R/lib/ClientSearchIndex.php:93-94`).
- Nothing records whether the list returns every lead and every archived client. N-XT3 reads it.

**The client class** (`R/lib/CrmApiClient.php`):
- its default timeout is 30 s (`:463`); `withTimeouts()` gives a shorter clone (`:94-101`);
- it never retries;
- `request()` keeps only the body (`:455-490`), so no total count is available from a header;
- a transport error returns null (`:486`), and so does every HTTP status of 400 or above, 404 included (`:488`);
- a 2xx answer that is not JSON returns `['raw' => …]` (`:489`);
- it decodes with `json_decode(…, true)` (`:487`), so a JSON `{}` and a JSON `[]` both become an empty PHP array;
- `UcrmLeadSync` reads such an empty list as "no clients" (`R/lib/UcrmLeadSync.php:439-445`).

**The scheduler** (`R/cron/master.php`):
- **Cadence.** It runs on uCRM's heartbeat of about five minutes (`:105-108`; `R/main.php:263-276`). `master_budget_seconds` defaults to 300 (`:109-110`).
- **Master does not stop a job.** It stops **dispatching** once its deadline passes (`:329-332`), but it never stops a job that is already running. Its per-job `set_time_limit` counts CPU time, not waiting (`R/lib/JobBudget.php:5-9`).
- **Jobs that wait on the network bound themselves**, as `quote_chase` does (`R/cron/quote_chase.php:40-45`; `R/lib/QuoteChase.php:240`):
  - `JobBudget::seconds(own, $_m_deadline, now)` gives the seconds a run may spend, and 0 means "do not start" (`:14-16`);
  - `JobBudget::mayStart($until, inflight)` is true when now + inflight ≤ until (`:18-20`).
- **A Uganda job behind a switch** is one line in the job table, gated at `:337-342`. Dispatch is in table order (`:327`).
- **The 5.18.104 block stands last**, so a slow cycle defers it (`:303-306`). Within it, "offers_send is last … ai_media before it serves customers already waiting" (`:307`, `:310-311`).

### XT.2.5 Phone to client: why the hold needs none, and which phones are safe

**The strict matcher.** `CustomerIdentity::resolve` (`R/lib/CustomerIdentity.php:127-191`) requires the last 9 digits to be equal.
- It compares the country code only when both numbers state one (`:88-97`, `:105-117`).
- Two candidates are AMBIGUOUS.

**The loose matchers**, unsafe for a gate:
- `LeadMatcher` (`R/lib/LeadMatcher.php:27-48`, `:52-60`);
- `client_search_index.phone_norm LIMIT 1`;
- the `phone_tail` and `bulk_rematch` conversation links (`R/cron_wa_sync.php:216-226`).

The manifest warns that loose matching "can identify the WRONG customer and disclose their balance" (`R/manifest.json:124-126`).

**Part XT goes the other way, from the client to its own phones.** The sender is compared by exact equality, and the alert follows the same rule (§XT.4.9).

**A national-form phone is ambiguous.**
- `PhoneNumber::withDialCode` drops a trunk 0 and puts the install's code in front of any 9-digit rest (`R/lib/PhoneNumber.php:57-58`). The converter accepts the result (`R/lib/NoAiList.php:55-70`).
- So another East African number typed in uCRM as `07…` becomes a Uganda number. Two things then go wrong:
  - a stranger may be held under the tag's label and client id;
  - the tagged client writes from their real number and is answered.
- Staff entries show "Saved as +…" (`R/tabs/engage/wa_ai_setup.php:327-328`). An automatic sync has no one to look.

**So the sync stores only phones written with a country code** (XT-O19).

**The client's `countryId` cannot settle this today.**
- The code reads `countryId` off list rows (`R/lib/UcrmLeadSync.php:448`).
- KYC-created clients are written with `countryId` null (`R/lib/KycCrmSync.php:532`).
- Which id is Uganda in this uCRM is UNVERIFIED (N-XT4).

### XT.2.6 A latent defect found while mapping (recorded, not fixed here)

Three readers look for tags in `$client['attributes'] ?? $client['tags'] ?? $client['clientTags']`:
- `R/lib/StarlinkBlockBridge.php:304`;
- `R/includes/api/api_crm_misc.php:2412`;
- `R/tabs/admin/starlink_suspensions.php:252`, which reads the attributes first, then clientTags, then tags.

Elsewhere `attributes` means uCRM custom attributes (`R/lib/EfrisInvoiceMapper.php:324`; `R/lib/PluginQuotePdf.php:111`). So a record that carries `attributes`, even an empty one, never reaches `tags`.

Whether uCRM returns `attributes` on a client is UNVERIFIED (N-XT2). **Part XT never reads `attributes` for tags**; it reads only the field N-XT2 names.

---

## XT.3 The options

| | A: ask uCRM per message | A′: use the identity the worker already fetched | B: sync into Part X's own table | **C: a second list, add-only by software (recommended)** | D: use the conversation's uCRM link, or the cache |
|---|---|---|---|---|---|
| **How** | Every holding site resolves the sender to a client, then reads its tags | After `identifyCustomerByPhone` (`R/workers/AiReplyWorker.php:543`), read the tag from `_raw` | Webhook and job add and lift rows in `wa_no_ai`, marked with their source | Webhook and job add rows to `wa_no_ai_tag` and mark them; staff release them; `NoAiList` reads both tables at every site | At message time, check the tag of `wa_conversations.crm_client_id` or of the cached client |
| **Tag to effect** | Immediate | Immediate | Seconds by webhook (N-XT5), else the job | Additions: as B. Removals: a mark, then a staff release | As fresh as the link or the cache |
| **uCRM cannot be read** | Either all go silent, or tagged clients get replies | The identity fails, so a tagged client gets a reply | Last state kept; a tag added meanwhile is not held | Nothing changes; a tag added meanwhile is not held; the client is retried; staff are alerted (§XT.3.1) | Stale |
| **Load** | 1–3 uCRM calls per message, and per recipient for offers | None extra | One GET per 100 clients, or per client (§XT.4.4) | As B | None |
| **Wrong customer** | Phone-to-client resolution on every message | Strict, but replies only | None for phones written with a country code; national form misread unless refused (§XT.2.5) | As B: national form is not stored | **Loose links** (`phone_tail`, last writer wins) |
| **Covers** | Only sites given a uCRM call | Replies only; typing already shown (`:313` before `:321`) | Every Part X site | Every Part X site | Only sites changed |
| **Schema** | A cache store | None | ALTER of a live table, a new unique index, a recreated trigger | **Three new tables; 092 untouched** | None |

**A is rejected on the outage question alone.**
- Failing closed silences every Uganda customer after a 30 s wait (`R/lib/CrmApiClient.php:463`).
- Failing open answers tagged clients exactly when uCRM cannot be read.
- A also puts uCRM calls, and a phone-to-client lookup, on every message.

**A′ is too narrow.** It runs after "typing…" (`R/workers/AiReplyWorker.php:313`, then `:321`, `:543`). It misses the voice acknowledgement, media, follow-ups, quote chase, offers, win-back and the watchdog.

**B fights Part X's own rules.** One active row per phone (`092:29`) creates three problems:
- a staff row and a tag row cannot coexist;
- two tagged clients cannot share a number;
- untagging would lift what staff meant to keep.

The fix would replace a live index and recreate a trigger that names its columns (`092:33`).

**D is rejected.** Its links come from loose matchers (§XT.2.5), and the cache is partial (§XT.2.4).

**C is recommended.**
- Part X's table, screens and meaning are unchanged.
- Every site already goes through `NoAiList` or one of two SQL lines, so the effect is identical at every site.
- uCRM is never on the message path.
- Staff and tag entries are independent.
- Software never lifts a hold.

### XT.3.1 Failure direction, decided

**The rule: the tag takes effect from the last complete read of the client.** Adding late is the only unsafe delay. Lifting late only keeps a client held longer, which is why nothing lifts by itself.

1. **The message path reads only local tables.** If they cannot be read, each site does what Part X does today (§XT.2.2, last column; D76:955-987).
2. **UNKNOWN never adds, marks or lifts a hold, and never clears a mark.** Each of these is UNKNOWN:
   - null: a transport error, or any HTTP status of 400 or above, **404 included** (`R/lib/CrmApiClient.php:486`, `:488`);
   - `['raw' => …]` (`:489`);
   - **an empty answer, `{}` or `[]`** (`:487`);
   - a record of another id;
   - a record without its tag list or its contacts;
   - a contact without a `phone` key;
   - a page that is not a list.

   An UNKNOWN by-id read puts the client on the retry list. An UNKNOWN list row is counted. A held client stays held, and an untagged client stays answered.
3. **A client tagged while the plugin cannot read uCRM is NOT held until a complete read.** The plugin's reads can fail while staff still use uCRM's own screens:
   - a revoked or narrowed app key;
   - a timeout (`:94-101`, `:463`);
   - a rate limit or a uCRM error;
   - a proxy that answers empty.
4. **The mitigations. These four are all the design claims:**
   - **(a)** Every run that is not deferred retries at least the least recently tried client on the retry list. A client is never dropped on a 404 (§XT.4.4).
   - **(b)** The reconcile catches up within one complete pass of the add source. In `sweep` mode that pass may take hours (UNVERIFIED). Clients the list omits are not covered (N-XT3).
   - **(c)** After `no_ai_tag_read_fail_hours` (default 2) with no successful read, the central number gets one alert a day. It counts deferred and failed runs (§XT.4.12).
   - **(d)** An INDETERMINATE pass raises one alert a day. A single client unreadable for `no_ai_tag_unread_days` is listed by client id, with its own daily alert.
5. **The interim is always available.** Staff can add the number on Part X's list at once (§XT.1).
6. **Nothing lifts a row by itself.** None of these can give a tagged client AI replies; at worst they mark rows:
   - a tag deleted or renumbered in uCRM;
   - a change in how uCRM returns tags;
   - one `client.edit` per tagged client (UNVERIFIED);
   - an empty JSON object as a tag field (`:487`).

   A run that marks two or more clients raises an alert (§XT.4.12).

**Not covered, stated plainly.**
- If master does not run, there are no retries and no alerts.
- If `alert_whatsapp` is empty, an alert is recorded and not sent (`R/lib/AlertService.php:64-69`).

The screen still shows the state.

---

## XT.4 The recommended design (C) in detail

### XT.4.1 Data: one migration, three new tables (092 untouched)

**The migration number.** It takes the next free number in 5.18.109.
- Part H's `wa_price_hi` is drafted as 093 (`wip/design-5.18.107/77-uganda-price-hi-same-day-leads-5-18-108-draft.md:122`), so this is **094** if both ship.
- It is built as 089–092 are: dark and additive, with a self-check row in `_schema_checks` (`092:39-50`), and with 092's construction rules for trigger bodies (`092:5-10`).

**`wa_no_ai_tag`**, one row per tagged client and number:
- `id` INTEGER PK AUTOINCREMENT;
- `crm_client_id` INTEGER NOT NULL, CHECK > 0;
- `tag_id` INTEGER NOT NULL, CHECK > 0: the configured id when the row was added;
- `phone` TEXT NOT NULL, with 092's phone CHECK (`092:23`);
- `added_by` TEXT NOT NULL, by CHECK one of `ucrm-webhook`, `ucrm-sync`, or `staff #N` (the staff id that pressed "Check a client now");
- `added_at`, default now;
- `mark`: NULL, `tag_removed` or `number_removed`. `marked_at` is set exactly when `mark` is (CHECK);
- `active` INTEGER, default 1, CHECK IN (0, 1);
- `lifted_by` and `lifted_at`. Both are NULL on an active row, and both are set on a lifted one.
  - **`lifted_by` must be `staff #N`**: CHECK `lifted_by GLOB 'staff #[1-9]*' AND substr(lifted_by, 8) NOT GLOB '*[^0-9]*'`.
  - There is no value the sync could write to lift a row.

**Its indexes and triggers:**
- `idx_wnat_client_phone`, UNIQUE (`crm_client_id`, `phone`) WHERE active = 1. Two tagged clients may share a number, each with its own row.
- `idx_wnat_phone` on (`phone`) WHERE active = 1, for the exact lookup.
- `wnat_never_deleted`, as 092's (`:31-32`).
- `wnat_identity_fixed`: BEFORE UPDATE OF `id, crm_client_id, tag_id, phone, added_by, added_at`.
- `wnat_lifted_frozen`: BEFORE UPDATE WHEN `OLD.active = 0`, **with no column list**.
  - A lifted row cannot be re-activated. Neither its lifted fields, nor the mark it carried, nor any column a later migration adds can change.
  - That gives 092's "lifted once, stays lifted" without the gap in 092's named-column list (`092:35-37`; review 1, problem 10).
  - A weakened copy whose column list leaves out `mark` must be caught.

**`wa_no_ai_tag_pending`, the retry list.** It holds no phone and no name.
- `crm_client_id` INTEGER PRIMARY KEY, CHECK > 0;
- `first_failed_at` NOT NULL, default now;
- `last_tried_at`;
- `tries` INTEGER NOT NULL DEFAULT 0, CHECK ≥ 0;
- `last_error`, CHECK IN (`no_connection`, `not_found`, `http`, `not_the_record`, `incomplete`, `local`);
- **`stopped_by` and `stopped_at`**: both NULL, or both set, with `stopped_by` a `staff #N` (the same CHECK as `lifted_by`).

**When a row leaves the list.** Only after a complete read of that client has been applied, and only while `stopped_by` is NULL.

**"Stop retrying" sets `stopped_by`, and the stopped row is the durable record of that act.**
- Two triggers, `wnatp_stop_kept_upd` and `wnatp_stop_kept_del`, refuse any UPDATE or DELETE of a row whose `stopped_by` is set.
- The job skips stopped rows.
- The retry write is `ON CONFLICT … DO UPDATE … WHERE stopped_by IS NULL`, so it leaves a stopped row untouched.

**It is never deleted on a 404.**
- A wrong base URL, a moved API prefix or a misrouting proxy answers 404 for every client.
- A negative result needs a positive control (CLAUDE.md, "Credible evidence"), and a 404 carries none.

**Why a table and not the event queue.** After `max_attempts` an event becomes `dead` (`R/lib/EventBus.php:244-262`; backoff `:269`). An outage longer than its attempts would drop the very additions this list exists to keep.

**`wa_no_ai_tag_runs`**, one row per job run. It holds no phone and no name.
- `id`, `started_at`, `finished_at`;
- `budget_s` and `deferred` (0/1);
- `mode`, and the pass cursors;
- `pass_end`: NULL, `complete` or `indeterminate`; and `control_seen` (0/1);
- `reads_ok` (0/1). It is 1 only when the reconcile itself got at least one list row with a positive id, or a record whose id is the one asked.
  - An empty answer never sets it.
  - The retry list's re-reads never set it.
- the counts: `retried`, `retry_cleared`, `pages`, `clients_read`, `incomplete`, `tagged`, `added`, `marked`, `tag_removed_clients`, `cleared`, `phones_national`, `phones_refused`, `name_differs`;
- `tag_name_seen`: the name uCRM gave the configured id;
- `national_clients`, `refused_clients` and `incomplete_clients`: client ids only, at most 50 each;
- `note`.

The job prunes rows older than 30 days, but never the newest row with `reads_ok`. **The runs table records no staff act.**

The self-check expects **10** objects: three tables, two indexes and five triggers.

### XT.4.2 The one per-client rule, `NoAiTagSync::applyClient(array $client, int $expectedId, string $by): array`

Every path calls this one function: the webhook, the job and "Check a client now".
- It runs in one transaction per client.
- It has no "in job" flag, because a mark lifts nothing and is therefore safe on every path.

1. **Gates.** It acts only on Uganda (`StaffJobsGate::applies`), with `no_ai_tag_enabled` on and `no_ai_tag_id` a positive integer. Otherwise it does nothing.
2. **A complete read, or UNKNOWN.** Every one of these must hold:
   - **(a) The record.** `$expectedId > 0` and `(int)($client['id'] ?? 0) === $expectedId`.
     - This stops `['raw' => …]`, which passes `whVerified` (`R/webhook.php:697-703`). The cache refresh uses the same test (`:2467`).
     - It also stops an empty answer, which has no id.
     - For a list row, the page must be a list and the row's own `id` a positive integer.
   - **(b) The tags.** The field N-XT2 names (expected `tags`) is present and is a list. Each element is an object with an integer `id`. `attributes` is never read (§XT.2.6).
   - **(c) The contacts.** `contacts` is present and is a list. Each contact is an object with a `phone` key whose value is null or a string. Other phone keys are read only if N-XT4 shows uCRM uses them (XT-O6).

   Otherwise the read is UNKNOWN: nothing is added, marked or cleared. The caller then acts by kind of read:
   - a by-id read puts the client on the retry list;
   - a list row is counted `incomplete`, with its client id.

   **"A list"** is an array whose keys are 0…n−1. Two notes:
   - `pages()` compares the keys with `range(0, count − 1)`, which calls `[]` "not a list" (`scripts/part-e-readings.php:85`; read, not run). The job does not copy that line.
   - An empty tag or contacts field passes (b) or (c). That includes a `{}` that decodes to `[]` (`R/lib/CrmApiClient.php:487`). This is one reason a mark lifts nothing.
3. **The tag state.** The client is **TAGGED** when some element's `id` equals `no_ai_tag_id` as integers. Otherwise it is **UNTAGGED**.
   - The name never decides anything.
   - A name that differs from `no_ai_tag_name` (case-insensitive, trimmed) is counted `name_differs` and shown on the screen.
4. **The numbers.** Each contact's `phone` is taken in turn:
   - a null or blank phone is no number;
   - a phone in **national form** is counted `phones_national`, with its client id, and is not stored;
   - every other phone goes through `NoAiList::convert()` with the install's tenant. The accepted numbers form the set S;
   - a refused phone is counted `phones_refused`, with its client id.

   No number is ever logged.
5. **TAGGED.** Three steps:
   - an active row is added for each number in S that has none. A unique-index conflict counts as done;
   - the mark is cleared on each active row whose number is in S;
   - each active row whose number is not in S is marked `number_removed`, **unless the client has a national-form or refused phone**. That phone may be the same number retyped, so the client is listed instead.
6. **UNTAGGED.** Every active row of the client is marked `tag_removed`.
7. **It never lifts.** A mark is set or cleared only by `UPDATE … WHERE id = ? AND active = 1`, and `marked_at` changes only when the mark changes. Staff rows in `wa_no_ai` are never read or written by this function.

**A tag deleted in uCRM** may fire one `client.edit` per tagged client (UNVERIFIED). If it does:
- every row is marked;
- nothing is released;
- the many-marked alert goes (§XT.4.12).

### XT.4.3 The webhook path (fast; on any failure, retry)

**Where it goes in `R/webhook.php`:**
- **In `client.edit`**, the read at `:2466` becomes `whVerified('client', $clientId, NoAiTagSync::noteRead(…, $clientId, $crm->get("clients/{$clientId}")))`.
  - `NoAiTagSync::onWebhook(…, $client, $clientId)` runs after the cache refresh (`:2467-2489`).
  - It runs **before** the KYC lookup and its early return (`:2491-2503`).
- **In `client.add`**, the same pass-through wraps `:925`, and `onWebhook` runs after the index upsert (`:928-929`).

**What runs, in order:**
1. **The re-read fails (null).** `noteRead` puts the client on the retry list before `whVerified` answers 200 "skipped".
   - The error is `no_connection`, `not_found` or `http`, from `getLastError()`.
   - `noteRead` returns its answer unchanged.
2. **`onWebhook` calls `applyClient`.** The client goes on the retry list in either case:
   - the read is UNKNOWN (`not_the_record`, which includes an empty answer, or `incomplete`);
   - `applyClient` throws for any reason, a busy or locked database included (`local`).
3. **Recording the retry is its own statement in its own try.** If even that fails, one `whLog` line is written without a number, and nothing else.

The webhook's answer never changes. By default the path does nothing on `client.delete` or `client.archive` (`:3896-3899`; XT-O8).

**The bound when every step on this path fails.** The client is held at the job's next complete read of it:
- within one complete pass (`list`);
- at the next run that reads it (`filter`);
- within one sweep (`sweep`).

The pass and sweep lengths are UNVERIFIED (N-XT2, N-XT3, N-XT7). If master does not run, only "Check a client now" reads the client.

**The latency is seconds, IF uCRM sends `edit` when a tag is added.**
- That is UNVERIFIED (N-XT5).
- Production does show `edit` firing when a client is created (`docs/07-change-control.md:957-960`).
- Whether removing a tag fires `edit` decides only how soon a mark appears.

### XT.4.4 The job path (the retries and the reconcile)

**The job.** `no_ai_tag_sync` in `R/cron/master.php`, with `'interval' => 540, 'uganda' => true, 'flag' => 'no_ai_tag_enabled'`.
- It goes in the 5.18.104 block, **immediately before `offers_send`** and after `ai_media` (`:310-311`). So `:307` stays true.
- Dispatch is in table order (`:327`). So a cycle that reaches `offers_send` has already refreshed the holds that offers read.
- If master's deadline stops dispatching (`:329-332`), both jobs are deferred together.
- The sync's own budget can push `offers_send` to the next cycle. Offers are the lowest priority, so that is the right way round.
- The interval carries the heartbeat margin. It is explained at `:306` and used by `quote_chase` at `:308`; the reason is at `:299-301`.

**Its time.** The job bounds itself, because master will not stop it. With `RUN_S` = 60, and `GET_S` = 20 (every GET uses `withTimeouts(5, 20)`):
- **The budget.** `B = JobBudget::seconds(RUN_S, $_m_deadline, start)`, and `$until = start + B`.
- **B < GET_S: the run is deferred.** No GET could end in time, because `mayStart` needs now + 20 ≤ until (`R/lib/JobBudget.php:18-20`).
  - The run writes a runs row with `deferred = 1`, and one line.
  - `quote_chase` defers only at 0 (`R/cron/quote_chase.php:40-45`); this job also defers when one GET cannot fit.
- **The retry share is guaranteed.** Retry GETs start while `mayStart(start + R, 20)`, where `R = max(GET_S, intdiv(B, 2))`.
  - Since B ≥ 20 in a run that is not deferred, the first retry GET always starts when the list holds a client.
- **The reconcile** then starts GETs while `mayStart($until, 20)`. With an empty retry list it has the whole budget.
- **The arithmetic:**
  - B = 60: retry GETs may start until start + 10 s, and reconcile GETs until start + 40 s;
  - B = 30: one retry GET starts at once, and the reconcile gets a GET only if that one returned within 10 s;
  - 20 ≤ B < 40: the reconcile may get no GET. The run records that (`clients_read` 0, `budget_s` B), and the read-failure alert counts such runs apart from uCRM failures (§XT.4.12).
- There are no confirming reads, so no step waits for budget kept back for a later one.

**Each run, in this order:**

1. **The retry list**, least recently tried first, skipping stopped rows. One `GET clients/{id}` per client.
   - A complete read is applied (`applyClient($row, $id, 'ucrm-sync')`), and the client leaves the list.
   - Anything else keeps the client, a 404 or an empty answer included. It gets `tries` + 1, `last_tried_at` and `last_error`.
2. **The reconcile pass**, continuing from its cursor, in the mode `no_ai_tag_add_source` sets (§XT.4.10):
   - **(a) `list`.** The job pages `clients?limit=100&offset=…`.
     - A page that does not answer, or is not a list, stops the run, and the cursor is kept.
     - A repeated page is detected as `pages()` does (`scripts/part-e-readings.php:73-92`).
     - Each row goes through `applyClient($row, (int)$row['id'], 'ucrm-sync')`. An incomplete row is counted, never acted on.
     - A short page, or an empty one (`[]` or `{}`), ends the pass.
     - This mode is chosen only if N-XT3 shows two things: that list rows carry the tag field and contacts with `phone`, and that they equal the by-id record.
   - **(b) `filter`.** One filtered read lists the tagged clients. Each is read by id, unless its list row is complete.
     - **A client's absence from a filtered answer never marks it.**
     - So clients with active rows that the filter did not return are read by id, from a second cursor on client id, within the budget.
   - **(c) `sweep`.** The job pages the list for ids only, then reads clients by id, from a cursor on client id.
     - With C clients and g reads per run, one sweep takes about C ÷ g runs of at least 540 s each.
     - C comes from N-XT3, and the seconds per GET from N-XT2. Both are UNVERIFIED; see XT-O11.
   - **In every mode:**
     - a complete read during the pass also takes the client off the retry list;
     - a client can cross the cursor when another client is deleted mid-pass. It is then read in the next pass. The list's order is UNVERIFIED (N-XT3).
3. **The pass's positive control.** A pass is **complete** only when it read at least one row with a positive id **and** saw the **control client**, `no_ai_tag_control_client_id` (§XT.4.10):
   - in `list` or `sweep` mode, the control client's row appears in the pages;
   - in `filter` mode, it appears in the filtered answer, so it must carry the tag.

   **Any other ending is INDETERMINATE:** an empty first page, an empty filtered answer, or a pass that ended before the control client.
   - An INDETERMINATE pass undoes nothing: each complete read of a single client during the pass stands on its own controls.
   - It marks nothing from absence. It restarts the pass, and it is alerted (§XT.4.12).

   **Why this control.** The code offers no other:
   - `request()` returns no total (§XT.2.4);
   - `client_search_index` never deletes a row (no production code does), so its count includes deleted clients.

   **The residue.** A pass cut short by an empty answer after the control client is not caught. If N-XT3 shows the list is ordered by id, a control client with a high id narrows that.
4. **The record.** One runs row and one log line (§XT.4.13), then the alert checks (§XT.4.12).

**How long a mark takes.** One complete pass (`list`), one cycle of the second cursor (`filter`) or one sweep (`sweep`).
- At best that is about ten minutes: an interval of 540 on a heartbeat of about 300 s (`R/cron/master.php:105-108`, `:306`).
- It takes longer on a short budget. N-XT7 reads the real cadence. UNVERIFIED.

A late mark keeps a client held longer, which is the safe direction.

**Clients the list does not return.** No list read names leads or archived clients, and none has been measured (§XT.2.4).
- If the list omits them, `list` and `sweep` never read them.
- Such a client is held only by:
  - the webhook, if N-XT5 holds;
  - the retry list, but only after a webhook whose re-read failed;
  - "Check a client now".
- A tagged lead whose webhook was lost is then never held, and no alert says so.

XT-O20 decides what follows from N-XT3.

### XT.4.5 The matching rule when a message arrives

- The sender's number is the webhook's international digits: `senderPn`, else `remoteJid` (`R/evo_webhook.php:244-246`).
- It is compared by **exact string equality** with `wa_no_ai_tag.phone` among active rows. There is no last-9 rule, no `LIKE` and no country guessing.
- An `@lid` sender with no number never reaches a hold, because the webhook skips that message entirely (`R/evo_webhook.php:247-253`; `R/lib/EvolutionApiService.php:786-791`).

### XT.4.6 Add, mark and release

| Event | Result |
|---|---|
| The tag is put on a client | A row for each contact number written with a country code that the converter accepts: at once by the webhook (seconds, if N-XT5 confirms), else at the job's next complete read |
| The same, while the plugin cannot read uCRM | **Not held until a complete read.** The client is on the retry list, which every run that is not deferred retries. After 2 h with no successful read, one alert a day |
| The webhook's re-read or apply fails | The client goes on the retry list. If that write fails too, it is held at the job's next complete read (§XT.4.3) |
| A number is added to a tagged client | A new row at the next complete read |
| A number is removed from, or changed on, a tagged client | The old row is marked "uCRM no longer shows this number", unless the client has a national-form or refused phone. Any new number is added |
| The tag is removed from a client | Every row of that client is marked "uCRM no longer shows the tag". **They still hold** |
| A staff member presses Release | Staff check the client in uCRM first. The row is lifted with `lifted_by = staff #N`, and the number is answered from the next new message, unless another row or a staff row holds it. If the client still carries the tag, the next complete read adds a new row, and the confirmation says so |
| The client is tagged again before release | The mark is cleared, and the row holds as before |
| Two tagged clients share a number | Two rows. The number is held until both are released |
| A tagged and an untagged client share a number | Held (XT-O5) |
| Staff added the number on Part X's list too | Both hold it. Releasing either row leaves the other. Its alert follows the tag's rule (§XT.4.9) |
| A tagged client writes from a number not on their contacts, or one in national form, or one the converter refuses | **Answered** until staff retype the phone in uCRM with its country code, or add the number the client writes from on Part X's list. The screen lists such clients by id |
| A client is archived or deleted in uCRM | Its rows stay. Its reads fail (404 for archived clients is UNVERIFIED), so it stays on the retry list. After `no_ai_tag_unread_days` it is listed by client id with a daily alert. Staff release its rows, and may stop retrying it (XT-O8) |
| The tag is renamed in uCRM | Still held. The screen shows the name that differs |
| The tag is deleted, or recreated under a new id | Every tagged client's rows are marked; **nothing is released**; the many-marked alert goes. The owner sets the new id (the next complete reads clear the marks), or staff release the rows |
| `no_ai_tag_enabled` is turned off | The writers stop, and the rows still hold. Staff release them row by row (XT-O10) |

**After a release, the assistant answers the next new message.** Nothing already settled is answered again:
- closed follow-ups stay closed;
- a quotation held `chase_hold='no_ai'` is never chased again (`R/lib/QuoteChase.php:101`; D76:3145).

### XT.4.7 The readers: one list API, two sources

**In `R/lib/NoAiList.php`:**
- **`listedId()`, `anyActive()` and `activePhones()` keep their meaning: the staff list only** (`:89-116`, `:133-134`).
- **New `held(string $phone): ?array`**, by exact digit equality over both tables. It **throws** when either table cannot be read.
  - It returns null, or `['staff' => N|null, 'tag' => M|null, 'client' => C|null, 'mark' => …]` with at least one id set.
  - **Whenever `tag` is set, the alert is `NoAiAlert::tagged`, whether or not a staff row also holds the number.** `listed()` is used only when `tag` is null.
  - So a number on both lists never reaches the lead link or `LeadMatcher`.
- **New `heldClient(int $clientId): ?array`**: the active tag rows of one uCRM client, by its exact id.
- **New `heldPhones(): array`**: the union of both tables' active phones. It throws when either table cannot be read. Its one caller is the watchdog.

**Every holding site moves to `held()`.** A marked row holds exactly as an unmarked one.

| Site | Change |
|---|---|
| `R/evo_webhook.php:409-421` | `held()`. The event carries `no_ai_tag_id` whenever a tag row holds the number, else `no_ai_id`. A read error writes one log line and raises no alert, as today |
| `R/workers/AiReplyWorker.php` `noAiHolds` `:2060-2072`, `noAiDead` `:2092-2109`, `noAiAckSkip` `:2112-2126` | `held()`. With `tag` set, the alert is `NoAiAlert::tagged`, which takes the same `$central` flag as `listed()` (`:2048-2054`) |
| `handleNoAiAlert` `:2075-2089` | Accepts either id, and `no_ai_tag_id` goes to `tagged()`. It still drops an event with neither (`:2082-2084`) |
| `R/workers/MediaWorker.php:380-406` | `held()` |
| `R/cron/followup_send.php:177-193` | `held()` |
| `R/cron/followup_scan.php:85` | A second `NOT EXISTS (SELECT 1 FROM wa_no_ai_tag t WHERE t.active = 1 AND t.phone = c.phone)` |
| `R/lib/QuoteChase.php:409-416` | `held() !== null` |
| `R/lib/OfferAudience.php:175` | A second `$col('no_ai', 'SELECT phone FROM wa_no_ai_tag WHERE active = 1')`, under the same code |
| `R/lib/WinBack.php:103-114` | `noAiHold($phone, $clientId, $client)`; see the note below |
| `R/cron/wa_watchdog.php:87` | `heldPhones()`. If it throws, nothing is filtered and the watchdog pages as before (`:93-94`) |
| Part H's "Hi" gate 9 (5.18.109, if built; D76:901) | `held()` |

**The win-back's `noAiHold($phone, $clientId, $client)`** holds in four ways:
- a converted number, when `held()` finds it;
- a client, when `heldClient($clientId)` finds any row of it (the id is exact, `:46`);
- with the switch on and an id set, a client whose record the win-back already fetched (`:59`) is a complete read and TAGGED (§XT.4.2, steps 2–3). That covers a tagged client with only national-form or refused phones, which has no row, and it makes no extra uCRM call;
- the `unconvertible` rule, which still reads `anyActive()`, the staff list only (`:109`). So one tag row never holds every client's unconvertible phone (XT-O13).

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
- **The status.** `wa_no_ai_status` also returns `source` (`staff`, `tag` or `both`) and, for a tag row, `client_id` and `mark`.
- **Held by the tag only.** A label, not a button, reads "🏷️ Assistant off: uCRM tag".
  - When the row is marked, it adds "— uCRM no longer shows it; waiting for staff".
  - Its title reads: "Client #C carries the uCRM tag "No Auto Reply". To turn the assistant back on, remove the tag in uCRM, then release the number on Engage → WhatsApp → AI setup."
- **Held by both.** Today's staff button, plus the label.
- **`wa_no_ai_toggle`, `off:false`:**
  - **On a tag-only number** it answers **409**: "The uCRM tag holds this number. Remove it from client #C in uCRM, then release it on AI setup." Nothing is lifted.
  - **On a number held by both**, it lifts the staff row (`:89-92`). Instead of today's "The assistant is on for this number again." (`:92`), it answers: "Removed from the list, but the uCRM tag still holds this number (client #C): the assistant stays off."
  - The AI setup screen's removal message, "…The assistant answers this number again." (`R/tabs/engage/wa_ai_setup.php:334`), gets the same check through `held()`.
- **`wa_no_ai_toggle`, `off:true`,** on a tag-held number adds a staff row, under today's evidence rule (`:78-79`).
- **Never "Needs Reply."** A held number is never handed over (D76:899, :954).

**The tag alert, `NoAiAlert::tagged`, is new, beside `listed`.**
- **When it is used:** whenever a tag row holds the number, whether or not a staff row holds it too.
- **The text:** "🔕 DishNet: <chat display name> (+number) wrote on WhatsApp (<channel>). The assistant is off for this number because the client carries the uCRM tag "No Auto Reply", so nobody has answered yet. Open Engage → WhatsApp → Inbox."
- **The key** is `no_ai_tag:<row>`. The cooldown is `no_ai_alert_cooldown_hours`.
- **The recipient** is the line owner, else the central `alert_whatsapp`.
  - The line owner is the owner of the DishNet line the customer wrote to, read from the channel when the registry is on (`R/lib/NoAiAlert.php:81-87`). No customer number is compared to find it.
  - From `onDead` the alert is central, as Part X's is (`:56`).
- **It reads neither `wa_conversations.lead_id` nor `LeadMatcher`.**
  - Both can be last-9 matches (`:91-100`; `R/lib/AiLeadService.php:168-169`, `:210`; `R/api/index.php:1091-1093`; `R/includes/api/api_leads.php:354-358`).
  - A lead link may have been stored before the client was tagged.
  - Either way, a customer's number, name and tag could reach another customer's salesperson.
- **How `NoAiAlert` changes.** The private `recipient()` (`:78-113`) gains a trailing `bool $byLead = true`.
  - When it is false, the lead block (`:88-111`) is skipped.
  - `tagged()` passes false, and `listed()` passes nothing.
- **Part X's own rows, held by no tag row, keep their rule:** the line owner, then the lead, then `LeadMatcher::find`, then central (D76:942). XT-O14 offers the owner the same change for Part X.

**Engage → WhatsApp → AI setup gains a second part, "Held by the uCRM tag".** It sits under `R/tabs/engage/wa_ai_setup.php:1156-1190`, is admin-only, and checks the session token (`NoAiGuard::check`). It shows, in this order:
- **The state:** the switch; the configured tag id; the name uCRM gave that id at the last complete read, noted when it differs; the add source; and the control client.
- **The reads:**
  - the end of the last run with `reads_ok`;
  - the progress of the current pass;
  - how the last pass ended: complete, or INDETERMINATE and why;
  - the deferred runs in the last day;
  - past the bound, the warning "uCRM has not been read for N hours: a client tagged since then is not held yet".
- **Waiting for staff**, listed first.
  - Each marked row shows its +number, client # and since when, with a **Release** button.
  - The mark is worded as something to check:
    - "uCRM no longer shows the tag on client #C — check the client in uCRM before releasing";
    - "uCRM no longer shows this number on client #C — check uCRM before releasing".
  - Release asks for a confirmation: "Open client #C in uCRM first. Release only if the tag (or number) is really gone. A tag deleted or renumbered in uCRM marks every tagged client at once."
  - When one run marked two or more clients `tag_removed`, a banner above the list says so.
- **Clients the sync cannot read:**
  - each client on the retry list for longer than `no_ai_tag_unread_days`, with client #, last error, since when, tries, and **Stop retrying**. A `not_found` error reads "uCRM answers not found: archived or deleted?";
  - clients on the list for less time, as a count;
  - the stopped clients, each with who stopped it and when.
- **Tagged clients whose phones are not held**, by client id, from the current and the last complete pass:
  - "written without a country code: retype it in uCRM with its country code";
  - "refused by the converter";
  - "record incomplete".

  For each, staff correct uCRM, or add the number the client writes from on Part X's list.
- **The active rows:** +number, client #, added by and since when, each with **Release**. On an unmarked row, the confirmation says the client still carried the tag at its last complete read, so the next read will hold the number again.
- **The history:** the lifted rows, who lifted each, when, and the mark it carried.
- **Check a client now**, shown only while the switch is on.
  - The admin types a client id. The screen makes one `GET clients/{id}`, with the short page-read timeouts (`R/lib/CrmApiClient.php:89-101`).
  - It then runs `applyClient(…, 'staff #N')`, which adds and marks at once.
  - It shows the result, with the national-form and refused counts.
  - An UNKNOWN read puts the client on the retry list.

**Staff acts are recorded on durable rows, and each is also logged.** Each act needs a staff id above 0 (`$retailer['id']`, as `wa_ai_setup.php:318` reads it):
- **Release** sets `lifted_by = staff #N` on a row that is never deleted;
- **Check a client now** sets `added_by = staff #N` on each row it adds. Its log line names the staff id and the client id, even when it adds nothing;
- **Stop retrying** sets `stopped_by = staff #N` on the retry row. That row can then never change and never be deleted.

### XT.4.10 Configuration (VIP-tag style)

| Key | Default | Meaning |
|---|---|---|
| `no_ai_tag_enabled` | off | The switch for everything that reads uCRM for the tag (§XT.4.11). It is also master's `flag` |
| `no_ai_tag_id` | **none** | The uCRM tag id: 19, after N-XT1 |
| `no_ai_tag_name` | **none** | The expected name, "No Auto Reply". The screen notes when uCRM gives the id another name. It decides nothing |
| `no_ai_tag_add_source` | **none** | `list`, `filter` or `sweep`, set from N-XT3 and N-XT4b |
| `no_ai_tag_control_client_id` | **none** | The pass's positive control (§XT.4.4). It must be an existing client, neither archived nor deleted. In `filter` mode it must carry the tag, so its contacts must be numbers staff hold. With an order by id (N-XT3), a high id is better |
| `no_ai_tag_read_fail_hours` | 2 | Whole hours from 1 to 168 (§XT.4.12) |
| `no_ai_tag_unread_days` | 1 | Whole days from 1 to 30 (§XT.4.12) |

**`tools/set_config.php`** gains these keys. It refuses to turn the switch on unless four things are set: a positive id, a name that is not blank, an add source, and a positive control client id.

**Why there is no built-in id.** Ids differ between CRMs. The VIP default, 84, points at South Sudan's CRM (`R/lib/StarlinkBlockService.php:1036-1037`; `R/docs/00-MUST-READ-DISHNET-PLATFORM.md:88-90`).

### XT.4.11 Scope and the switch

**Uganda only, at every site:**
- the webhook path and the screen, through `StaffJobsGate::applies` (`R/lib/StaffJobsGate.php:18-35`);
- the job, with `'uganda' => true`;
- the readers, which are already Uganda-gated.

The migration runs everywhere and creates the tables empty. South Sudan never reads them.

**Behind `no_ai_tag_enabled`:** everything that reads uCRM for the tag.
- The webhook path (`noteRead`, `onWebhook`).
- The job. Master dispatches it only while the switch is on (`R/cron/master.php:339-342`).
- "Check a client now".
- The win-back's read of the record it already fetched.

**Not behind it: the local readers.**
- They are `held()`, `heldClient()` and `heldPhones()` at every site of §XT.4.7, the second `NOT EXISTS`, the second `$col`, the Inbox status and the screen.
- Release and Stop retrying also work with the switch off.

**Why behaviour is unchanged until the switch is on.** From the deploy the readers read `wa_no_ai_tag`. Until the switch is on, nothing writes it, so it is empty, and an empty, readable table holds no number. This is Part X's own rule: "The list itself is the switch" (D76:988).

**The trade.** A missing or unreadable table makes the readers throw, and each site then does what Part X does for an unreadable list (§XT.4.12, first row).
- **The guard:** the deploy script refuses when the new self-check row is missing, as 5.18.107's did for 092 (D76:961).
- The readers are kept off the switch because turning it off would otherwise release every tag hold at once.

**The proof** (§XT.4.14):
- with the table present and empty, and no tagged client in the data, each holding site's events, sends and counters equal 5.18.108's on the same data;
- the positive control is one tag row for the sender, which must then hold at each site;
- the weakened copy "a missing table read as empty" must be caught.

### XT.4.12 Failure rules

| Case | Result |
|---|---|
| `wa_no_ai_tag` cannot be read, including after a failed migration | `held()` and `heldPhones()` throw, so each site does what Part X does for an unreadable list (§XT.2.2, last column). Every Uganda customer's AI reply is held and dies into one central alert per conversation, with no hand-over (D76:955-987). The watchdog filters nothing and pages. Step 8b1 writes one log line and raises no alert. The deploy script checks the self-check row |
| The webhook's re-read fails, the read is UNKNOWN, or `applyClient` throws | The client goes on the retry list. If that write fails too, the job's next complete read holds it (§XT.4.3) |
| A 404, or an empty answer by id | UNKNOWN. The client stays on the retry list and is retried. **It is never dropped** |
| The job cannot read uCRM | The run is recorded partial. Nothing changes for clients not read, and the retry list stays |
| **No successful reconcile read for longer than `no_ai_tag_read_fail_hours`** | **One central alert a day** (`AlertService::notify`, key `no_ai_tag_reads_failing`, cooldown 1440 minutes). **The clock is only the end of the last run with `reads_ok`**, so a client on the retry list never moves it. Text: "⚠️ DishNet: the "No Auto Reply" tag sync has not read uCRM successfully for more than N hours. In that time: R runs, D deferred for lack of time in master's cycle, F that could not read uCRM (no runs at all means master has not run the job). A client tagged in uCRM since then is NOT held yet, so the assistant may answer them. Until this clears, add such a client's number on Engage → WhatsApp → AI setup → Numbers the assistant never answers." |
| **A pass ends INDETERMINATE** | Shown on the screen. **One central alert a day** (key `no_ai_tag_pass_indeterminate`), not sent while the row above holds. Text: "⚠️ DishNet: the "No Auto Reply" tag sync read uCRM's client list but could not confirm it was complete (control client #K not seen; in filter mode it must carry the tag). A client tagged since the last complete pass may not be held. See Engage → WhatsApp → AI setup." |
| **A client on the retry list for longer than `no_ai_tag_unread_days`, not stopped** | Listed on the screen by client id. **One central alert a day** names the client ids, at most 10, then a count (key `no_ai_tag_clients_unread`). It is not sent while the read-failure alert holds. Text: "⚠️ DishNet: the "No Auto Reply" tag sync could not read uCRM client(s) #… for more than N day(s). If one of them carries the tag, the assistant may still answer them: add their number on Engage → WhatsApp → AI setup → Numbers the assistant never answers. The same screen lists them." |
| A run reads records but none is complete | Nothing changes. The screen says "uCRM's client records lack a tag list or contacts", and one central alert goes a day (key `no_ai_tag_records_incomplete`) |
| **One run marks two or more clients `tag_removed`** | A banner on the screen, and one central alert (key `no_ai_tag_many_marked`, cooldown 1440 minutes). Text: "⚠️ DishNet: in one run, N clients lost the "No Auto Reply" tag in uCRM. If nobody removed it from them, the tag may have been deleted or renumbered: check it in uCRM before releasing anything on Engage → WhatsApp → AI setup. Their numbers are still held." |
| A rollback to 5.18.108 | The old code does not read the new tables, so tag-held numbers get AI replies again. Staff rows are unaffected. The rollback note must say so |

**The limits of the alerts.** The job raises them, so a master that does not run raises none. With `alert_whatsapp` empty, `notify` records `no_alert_number` and sends nothing (`R/lib/AlertService.php:64-69`).

**The residual window.** A client tagged in uCRM may get AI replies until the next complete read of that client:
- seconds, if N-XT5 confirms the webhook and the re-read succeeds;
- otherwise, the next run that is not deferred, for a client on the retry list;
- otherwise, within one complete pass of the add source. Master is expected about every five minutes (`R/main.php:442`; `R/cron/master.php:106`), and N-XT7 reads the real cadence;
- for as long as uCRM cannot be read.

While the window matters, staff add the number on Part X's list at once (§XT.1). It matters before the switch-on, during an outage, if N-XT5 fails, and for the phones §XT.1 names.

### XT.4.13 Log lines

None of these carries a phone number or a name.

- `[wa_no_ai_tag] row #N added for uCRM client #C (tag #T) by ucrm-webhook|ucrm-sync|staff #id`
- `[wa_no_ai_tag] row #N marked tag_removed|number_removed for uCRM client #C — waiting for staff`
- `[wa_no_ai_tag] row #N mark cleared for uCRM client #C (tagged again)`
- `[wa_no_ai_tag] row #N released by staff #id (mark: tag_removed|number_removed|none)`, one line per row
- `[wa_no_ai_tag] client #C checked now by staff #id: tagged|untagged|unknown — added A, marked M, national P, refused F`
- `[wa_no_ai_tag] client #C to read again (no_connection|not_found|http|not_the_record|incomplete|local)`
- `[wa_no_ai_tag] client #C: retrying stopped by staff #id`
- `[wa_no_ai_tag] run #R deferred: budget B s`
- `[wa_no_ai_tag] run #R complete|indeterminate|partial (list|filter|sweep): control seen|not seen, pages P, clients read N, incomplete I, tagged T, added A, marked M, cleared K, national Q, refused F, retried X, cleared from retry Y`
- the webhook's `whLog`: `no_ai_tag: client #C tagged|untagged|unknown — added A, marked M, national Q, refused F`
- the worker: `conv X: the assistant is off for this number (uCRM tag row #M, client #C) — not answered; staff alert …`

**The rows are the record.**
- `wa_no_ai_tag` carries `added_by`, `added_at`, `lifted_by` (always a staff id), `lifted_at`, and the mark frozen with the lifted row. Nothing in it is ever deleted.
- A stopped retry row carries `stopped_by` and `stopped_at`, and is never changed or deleted.
- The runs table is not a record of acts.

### XT.4.14 Tests

The new files are `R/tests/quote_followup/XT_tag.php` and `R/tests/quote_followup/mutants_XT.php`. They are synthetic only: numbers from a fixed test range, and no real client.

**The assertions:**
- **The phone form.**
  - `+256…`, `00256…`, `256…` (12 digits) and `+254…` are stored in the converter's form.
  - `0…` and 9 bare digits are counted national, listed, and never stored.
  - A refused phone is counted, never stored and never logged.
  - A null or blank phone is no number.
- **UNKNOWN adds, marks, lifts and clears nothing, and a by-id UNKNOWN puts the client on the retry list.** One case each:
  - null;
  - `['raw' => …]`;
  - `{}` and `[]` by id;
  - another id, or no id;
  - the tag field absent, not a list, or holding a bad element;
  - `contacts` absent or not a list;
  - a contact without `phone`;
  - a page that is not a list;
  - a 404.

  Also, a record with both `attributes` and `tags` is read from `tags` only.
- **The pass control.**
  - An empty first page, and an empty filtered answer, end INDETERMINATE, with `reads_ok` 0 and the alert.
  - A pass that never sees the control client is INDETERMINATE.
  - **Positive control:** a pass that reads one row and sees the control client completes.
- **The per-client rule:**
  - add, then an idempotent re-add;
  - `number_removed`, and none while the client has a national-form or refused phone;
  - `tag_removed`;
  - a mark cleared on re-tagging;
  - shared numbers;
  - staff and tag rows independent in both directions.
- **Nothing lifts by itself.** The count of active rows never falls on any path but Release: the webhook, every job mode, Check, a deleted tag, and every client read UNTAGGED. **Positive control:** one Release lowers it by one. The schema refuses a lift whose `lifted_by` is not `staff #N`.
- **The schema.**
  - A lifted row cannot be re-activated, and neither its mark nor its lifted fields can change.
  - The identity columns are fixed, and a row is never deleted.
  - A stopped retry row can be neither updated nor deleted. The job skips it, and the retry upsert leaves it untouched.
- **The webhook path.**
  - A failed re-read is on the retry list before the 200 "skipped".
  - `['raw' => …]` is recorded `not_the_record`, and an incomplete answer `incomplete`.
  - A locked database records `local`. When that write fails too, there is one log line and an unchanged answer.
  - The hook runs for a client with no KYC application, so it sits before `:2502`, and it runs on `client.add`.
- **The job.**
  - B = 19 is deferred: a runs row with `deferred = 1`, and no GET.
  - B = 20 and B = 30 each start exactly one retry GET.
  - At B = 60 the retry list starts no GET after start + 10, and the reconcile none after start + 40.
  - No GET starts that `mayStart` refuses.
  - The cursors resume.
  - Absence from a filtered answer never marks.
  - A 404 keeps the client on the retry list, and a complete read clears it.
  - The job stands immediately before `offers_send`.
- **The alerts.**
  - The read-failure alert fires after the bound, once a day, never while reconcile reads succeed, and counts deferred runs.
  - **It does not fire when one client keeps failing while the rest read.** Positive control: a run where every read fails does raise it.
  - The clients-unread alert, the INDETERMINATE alert, the records-incomplete alert, and the many-marked alert at two clients but not at one.
- **The holding sites.** Every site of §XT.4.7 holds a tag-only number, marked or not. Part X's scenarios run again with a tag row: `X_noai.php`, `XW_noai_web.php`, `WB_burst.php` and `R/tests/voice_ack/A_gates.php`.
- **The readers are inert on an empty table.**
  - With the switch off or on and no tagged client, each site's events, sends and counters equal 5.18.108's.
  - One tag row holds at each site.
  - With the switch off and a row present, the number is still held.
- **An unreadable `wa_no_ai_tag`** gives Part X's behaviour at each site, as §XT.2.2's last column states.
- **The win-back.**
  - An unconvertible phone with only tag rows present is not held by the `unconvertible` rule.
  - A client is held by `heldClient`.
  - A complete TAGGED record with only a national-form phone is held with the switch on, and not read with it off.
- **The alert recipient.** Two leads are planted: one the conversation is linked to (as `AiLeadService::capture`'s last-9 match would link it), and an open lead with the same last nine digits.
  - For a tag-only number and **for a number on both lists**, the alert is `tagged()`, goes to the line owner, else central, and reaches neither lead's salesperson.
  - **Positive control:** the same number on the staff list alone reaches the linked lead's salesperson through `listed()`.
- **The Inbox.**
  - The status sources and the mark.
  - 409 on "on" for a tag-only number.
  - "on" for a number held by both lifts the staff row, and the answer says the tag still holds it. The AI setup removal message does the same.
  - "off" on a tag-held number adds a staff row.
- **Staff acts.** Release, Check and Stop retrying are each refused without a staff id. Each writes its row field and one log line.
- **South Sudan.** Nothing reads or writes the new tables, and the job is not dispatched.
- **No test number appears in any output.** Every log line, alert, run row and retry row is searched for the planted digits.

**The weakened copies.** Each must be caught:
- one per holding site, ignoring the tag table at that site only (about 12);
- each UNKNOWN read as a change: an absent tag field, absent contacts, a contact without `phone`, `['raw' => …]` or another id, and an empty answer;
- `reads_ok` set by an empty answer;
- a pass completed without its control client, or on an empty first page;
- a national-form phone stored;
- a 404 that drops the client from the retry list;
- the name deciding an addition;
- `attributes` read before `tags`;
- last-9 matching in `held()`;
- any automatic lift, by the webhook, the job or the check;
- a mark taken from absence in a filtered answer;
- `number_removed` without the national-or-refused exception;
- a mark not cleared on re-tagging;
- an `applyClient` failure not put on the retry list;
- the job ignoring `JobBudget`;
- deferral only at a budget of 0;
- the retry share as a plain half;
- the read-failure clock counting the retry list;
- the clients-unread alert sent while the read-failure alert holds;
- `anyActive()` made a union in the win-back, or the win-back's record check removed;
- a tag alert that reads the conversation's lead or `LeadMatcher`;
- a number on both lists alerted through `listed()`;
- the Inbox answering "on again" while a tag row holds the number;
- `wnat_lifted_frozen` with a column list that leaves out `mark`;
- Stop retrying that deletes or changes its row;
- the webhook hook after the KYC early return;
- the job after `offers_send`, or dispatched on South Sudan;
- a log line printing the number;
- a missing table read as empty;
- a staff act accepted without a staff id;
- `set_config` allowing the switch on without the id, the name, the add source or the control client.

**The other suites.** Part X's suites and `R/tests/test_event_processor_protected.php` run unchanged.

### XT.4.15 The rehearsal and deploy checks

**The rehearsal** joins 5.18.109's chain. On a data directory built by 5.18.108:
- the migration applies, and its self-check row reads 10;
- with the switch off and the table empty, a scenario matches 5.18.108's output;
- a fake uCRM serves synthetic clients: a control client; one tagged client with a `+256…` contact and a `0…` contact; and a lead;
- a posted `edit` adds one row and lists the client for its national-form phone;
- after an untag and an `edit`, the row is marked and still holds. A staff Release lifts it with `staff #N`, and a message is then answered;
- a number on both lists alerts the line owner, else central;
- with uCRM down, a posted `edit` only puts the client on the retry list. When uCRM returns, the job adds the rows;
- with every read answering 404, nothing leaves the retry list, and after the bound the read-failure alert goes;
- with every list page answering `[]` and every record `{}`, nothing is marked, every pass ends INDETERMINATE, and its alert goes;
- with one client failing while the rest read and the clock moved, the clients-unread alert goes and the read-failure alert does not;
- then the 5.18.108 code opens the directory and ignores the new tables.

**The deploy script** refuses when the new self-check row is missing.

### XT.4.16 The owner's steps after the deploy

1. Set four keys:
   - `no_ai_tag_id=19`;
   - `no_ai_tag_name=No Auto Reply`;
   - `no_ai_tag_add_source`, as the readings decided;
   - `no_ai_tag_control_client_id`, an existing client they name.
2. Turn `no_ai_tag_enabled` on.
3. On the AI setup screen, check four things:
   - the tagged client has one row per contact phone written with a country code;
   - the last pass is complete, with the control client seen;
   - the retry list is empty;
   - any client under "phones not held" is acted on.
4. Test on the same kind of client as §XT.6.2: an existing test client with no KYC application, whose only contact is a spare test number that staff hold, **written in uCRM with its country code**. Two kinds of number never reach the assistant, so the test number must be neither:
   - a colleague's number: the webhook keeps it for the team (`R/evo_webhook.php:326-337`, Uganda), and the worker stops it (`R/workers/AiReplyWorker.php:236-240`);
   - one of DishNet's own lines: with the channel registry on, the webhook keeps it for the team too (`R/evo_webhook.php:345-358`).

   Then:
   - Tag the client, wait for its row, and write in. **Expected:** no reply, and one alert, to the line owner of the number written to if it has one, else to the central number.
   - Untag the client, and wait until the screen shows "uCRM no longer shows the tag". Write in. **Expected:** still no reply.
   - Check uCRM, press Release, then write in again. **Expected:** an answer.
5. Lift the interim Part X entries for tagged clients, or keep them. The two lists are independent, and a number on both alerts by the tag's rule.

---

## XT.5 Decisions for the owner (each with a recommended default)

| | Question | Recommended default |
|---|---|---|
| **XT-O1** | Which release? | **5.18.109**, beside H, S, N, L, E and V/U. Its own release is the alternative. 5.18.108 stays QF alone |
| **XT-O2** | Does the tag stop only AI replies, or also follow-ups, quote chase, offers, win-back and the voice acknowledgement? | **All of them, exactly as Part X.** One meaning of "assistant off" |
| **XT-O3** | Who is told when a tagged client writes in? | **The line owner, else the central number**, cooldown 3 h, **also when the number is on Part X's list too.** Never the conversation's lead link and never a last-9 match. The chat is never handed over, so it is never marked Needs Reply. Alternative: also mark Needs Reply |
| **XT-O4** | When the tag is removed? | **The rows are marked "uCRM no longer shows the tag", and a staff member checks uCRM and presses Release.** The number is answered from the next new message. Nothing earlier is answered again, and quote-chase holds stay |
| **XT-O5** | A number shared by a tagged and an untagged client? | **Held.** The untagged client loses AI on that number too, and staff see why |
| **XT-O6** | Which contact field? | **Each contact's `phone` field.** Other keys only if N-XT4 shows uCRM uses them |
| **XT-O7** | Match the tag by name as well as id? | **Id only.** The name is shown on the screen when it differs, and decides nothing |
| **XT-O8** | A tagged client archived or deleted in uCRM? | **Keep it held and show it.** Staff release its rows, and may stop retrying it |
| **XT-O9** | **Release automatically when a complete read shows the tag gone?** | **No: staff release.** A deleted, renumbered or reshaped tag, or an empty JSON object (`R/lib/CrmApiClient.php:487`), would read as untagged and release every tagged number (review 1, problem 3). The guards against that let the release drip across runs, or needed confirming reads that `sweep` cannot budget (review 2, problems 2 and 3). Its benefit: untagging takes effect without a staff step |
| **XT-O10** | Turning the switch off? | **The writers stop, and the rows still hold.** Staff release them row by row. Alternative: a "Release all", offered only while the switch is off |
| **XT-O11** | If neither the client list (N-XT3) nor a tag filter (N-XT4b) carries the tag and the contacts? | **The sweep, whatever its length.** The screen shows its progress. Alternative, not recommended: additions from the webhook, the retry list and Check only; then a webhook whose retry write also failed is never caught |
| **XT-O12** | Interim, before 5.18.109 | **Yes: staff add the tagged client's numbers on Part X's list now** |
| **XT-O13** | Win-back, for a contact phone the converter refuses | **Keep Part X's rule: the staff list only (`anyActive()` unchanged).** The tag holds the win-back by number, by client id, and by the record the win-back already fetched. Alternative: the union, so any tag row holds every client's unconvertible phone |
| **XT-O14** | Part X's own alert recipient, which can reach a last-9 match through the stored lead link and `LeadMatcher` | **Keep it unchanged in 5.18.109** (D76:942, live since 30 Nov), and put the change to the owner on its own. A number held by a tag row already uses the tag's rule. Alternative: the tag rule for Part X too, re-anchoring Part X's weakened copies |
| **XT-O15** | Staff warning when the tag sync cannot read uCRM | **After 2 hours with no successful reconcile read, one central alert a day.** It counts deferred and failed runs, and points to the manual list |
| **XT-O16** | A client whose read keeps failing | **Retried every run that is not deferred, and never dropped on a 404.** After 1 day it is listed by client id, with one daily alert. Staff may stop retrying it; the stop is kept on the row. Alternative: give up automatically after N days |
| **XT-O17** | If the read-only N-XT5 is inconclusive, may staff make one deliberate tag change in uCRM (§XT.6.2)? | **Yes, once, on an existing test client with staff-held contacts and no KYC application. Never a new client.** Alternative: build without it |
| **XT-O18** | What must be set before the switch can go on? | **The id, the name, the add source and a control client.** The name shows when the id carries another name. The control client is the pass's positive control (§XT.4.4) |
| **XT-O19** | Which contact phones does the sync store? | **Only those written with a country code** (§XT.2.5). National-form phones are listed by client id, and staff retype them in uCRM or add the number the client writes from on Part X's list. If N-XT4 shows that most tagged clients' phones are in national form, the tag holds little until uCRM is corrected. Alternative: also accept national form when the client's `countryId` equals a configured id. That works only if N-XT4 shows `countryId` set on tagged clients, and KYC-created clients carry none (`R/lib/KycCrmSync.php:532`). A foreign number typed nationally on a client with a Uganda address would still be misread |
| **XT-O20** | If N-XT3 shows the client list omits leads or archived clients? | **Leads: use a list parameter that includes them**, found in uCRM's own API documentation on the server as N-XT4b is, proved by N-XT3's lead control, and read with a second cursor. If none exists, the screen states that tagged leads are held only by the webhook, the retry list and Check. **Archived clients: accept**, because their existing rows stay held (XT-O8) |

---

## XT.6 Readings needed before building

### XT.6.1 The readings (read only, on the server)

**The reading script.** One new script, `scripts/no-ai-tag-readings.sh`, with its `.php`, modelled on `scripts/part-e-readings.sh` (`:1-40`):
- it runs inside the plugin's container as the book's owner;
- it uses the installed plugin's uCRM client through a GET-only wrapper, as `GetOnlyCrm` does (`scripts/part-e-readings.php:57-68`). **The wrapper's allow-list adds `client-tags` and `clients/[0-9]+`.** The existing pattern allows `clients` only when it is followed by `?` or the end of the path (`:59`);
- it opens the book and `kyc_applications.json` read-only;
- it masks every run of 9 or more digits before printing;
- it writes its log at mode 600 under `/root/dnb-sales/`.

**What it prints.** Counts, ids, key names, forms and times. **An empty answer is printed INCONCLUSIVE, never as zero.** It never prints a name, a phone number, an e-mail address or a message text, and it changes nothing.

**The command,** run as root on the host, on its own:

`cd /opt/dishnet && git pull origin <branch> && bash scripts/no-ai-tag-readings.sh <client id>`

The `<client id>` is the number in the tagged client's uCRM page address. **Send back the log file (cat it), never a copy of the terminal.**

| | Reading | What it prints | Settles |
|---|---|---|---|
| **N-XT1** | `GET client-tags` | Every tag's id and name, and whether id 19 is named "No Auto Reply". A 404 is reported as such, and the owner then reads the name on the uCRM page. **The path is UNVERIFIED** | The tag id and its name |
| **N-XT2** | `GET clients/<client id>` | The top-level key names, including whether `countryId` is present. For `tags`: present or not, its type, its element keys, and whether id 19 is there and with which name. For `attributes`: present or not, and its element keys. For `contacts`: its type, its contacts' keys, and whether each carries `phone`. The seconds the GET took | A complete read's field names and shapes; the `attributes` defect (§XT.2.6); the seconds per GET |
| **N-XT3** | `GET clients?limit=100&offset=…`, every page | Total rows, pages and seconds per page. Whether list rows carry the tag field and `contacts` with `phone` (assumed at `R/lib/ClientSearchIndex.php:75-78` over `R/cron_sync.php:195-206`, never measured). Whether `<client id>` appears, and whether its list row has the same tags and contacts as its by-id record. Rows by `isLead` and by `isArchived` (true, false, absent). **The lead control:** of the plugin's KYC applications marked lead with a uCRM client id, how many appear in the pages (none existing: INCONCLUSIVE). How many rows carry id 19. Whether paging repeats, and whether the order is by id | Add source `list`, or not; whether the list returns leads and archived clients (XT-O20); the client count for the sweep; where a control client should sit |
| **N-XT4** | Contact phones, across all clients and separately across tagged clients | Counts per form only: written with a country code (`+256…`, `256…`, `00…`, foreign), national form (`0…`, 9 bare digits), and refused by `NoAiList::convert`. Tagged clients with only national-form phones. Contacts without a `phone` key. Contacts with more than one phone key, and which keys. Clients with 2 or more numbers. Numbers shared by 2 or more clients. Any top-level phone keys. For national-form phones: whether the client's `countryId` is absent, null, equal to the selected organization's `countryId`, or another (ids only) | XT-O5, XT-O6, XT-O19. Tagged clients with only national-form phones would hold nothing under XT-O19's default. Contacts without `phone` make a client UNKNOWN. Both are decided before the build |
| **N-XT4b** | A tag filter on the client list | The owner reads uCRM's own API documentation on the server for a filter by tag. If one is named, one GET with it. **Its control:** `<client id>` must appear in the answer. An empty answer is INCONCLUSIVE, never "no tagged clients". A filter that answers every client (N-XT3's count) is not used. **UNVERIFIED that one exists** | Add source `filter`, or not |
| **N-XT5** | Did the owner's own tagging fire `edit`? (read only) | From `webhook_log.json` (written by `whLog`, `R/webhook.php:141-160`; event and `entity_id` at `:904`; the last 300 entries kept, `:158`): the time span the log covers, and the time of each `client.edit` entry for `<client id>`. The owner then reads uCRM's System → Webhooks → Request log for the time they added the tag: event types and response codes only (`docs/07-change-control.md:956-963`). The Request log's retention is UNVERIFIED | Whether adding a tag fires `edit`. If neither log covers the moment, the result is inconclusive: see §XT.6.2 |
| **N-XT5b** | The test client for §XT.6.2 (only with `--test-client <id>`) | Whether the plugin holds a KYC application for that client id, and if so, whether its `is_lead` agrees with uCRM's `isLead` (yes or no). The client's contact count, and whether its phones are written with a country code | Whether §XT.6.2 can run without a message going out, and whether it can serve as the §XT.4.16 test and control client |
| **N-XT6** | The webhook endpoint's event types | Already read as "Any event" (`docs/07-change-control.md:963-969`). The owner re-confirms it on the same page | That `edit` is subscribed |
| **N-XT7** | How often master runs | Section N-HL12 of `scripts/part-e-readings.php` (`:950`), already written | The job's real latency |

**Not needed by this design:**
- whether `clients?direction=DESC` orders by modification time;
- whether **removing** a tag fires `edit`, which decides only how soon a mark appears.

### XT.6.2 An owner's step before the build: one uCRM change (not a reading)

**XT-S1 is a change to uCRM, not a reading.** It runs only if N-XT5 is inconclusive, and only with the owner's yes (XT-O17).

**What it is.**
- On the chosen test client, staff add tag 19, wait one minute, then remove it, so the client ends as it began.
- The script then runs with `--since 30 --test-client <id>` and counts that client's `client.edit` entries, with their times.
- The owner reads uCRM's Request log for the same minutes.

**The test client must:**
- **already exist. Never create one for this.** Creating a client fires `client.add`, which does three things:
  - it sends the welcome WhatsApp (`R/webhook.php:975-1017`);
  - it may alert the admin about a duplicate phone (`:937-973`);
  - with `identity_enabled` on, it reserves an e-mail identity (`:1024-1040`);
- hold only contacts that staff hold, never a customer's;
- have **no KYC application** in the plugin (N-XT5b).

**Its side effects, named.** Each tag change may fire `client.edit`. Today's handler then does this:
- it refreshes the cache and the search index, which is local data only (`R/webhook.php:2466-2489`);
- with no KYC application, it stops there (`:2500-2503`);
- **with an application**, it writes the application. If that application is a lead and uCRM's `isLead` is false or absent, it may send "Lead Converted!" to the agent and "Welcome to DishNet!" to the customer (`:2531-2572`). That is why the test client must have no application.

Nothing reads the tag today, so the assistant's behaviour does not change.

---

## XT.7 What this design does NOT do

- It does not change Part X's table, triggers, the meaning of its screens, or staff entries. Nothing in Part XT lifts a staff row.
- **It never lifts a row by itself.** Every lift is a staff member's Release, recorded on the row.
- It never resolves a client from a phone number, and never matches on the last 9 digits.
  - That holds for the hold.
  - It holds for every alert of a number a tag row holds, including one also on Part X's list.
  - Part X's own alert keeps its decided rule, which can match on the last 9 digits (D76:942; XT-O14).
- It never calls uCRM while a message is being answered.
- **It does not hold a client tagged while uCRM cannot be read, until a complete read succeeds** (§XT.3.1). It retries, catches up and tells staff, and no more.
- **It holds only contact phones written with a country code.** It does not hold a number that is not on the client's contacts, a phone in national form, or one the converter refuses. The screen lists those clients by id, and staff correct uCRM or add the number the client writes from.
- **It does not hold a client whose record is incomplete** (§XT.4.2). That client is listed by id.
- **It does not read clients the uCRM list omits, except by webhook, retry or Check** (§XT.4.4, XT-O20).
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

### Review 1 (draft 1 → draft 2): 104 claims checked, 19 problems

1. **unsafe — "nobody can add the tag while uCRM is unreachable":** withdrawn. The tag takes effect from the last successful read, and mitigations were added (`R/lib/CrmApiClient.php:486`, `:488`).
2. **unsafe — a failed `client.edit` re-read was lost:** it is now recorded and retried. Redelivery is UNVERIFIED (`docs/45…:361`).
3. **unsafe — the webhook could lift past the guard:** made add-only in draft 2. Since draft 3, nothing lifts by itself.
4. **rule-breach — the alert could reach a salesperson through `LeadMatcher`:** `tagged()` skips it, and since draft 3 also skips the lead link. Since draft 4 it covers numbers on both lists too.
5. **unsafe — N-XT5 was not read-only:** it is now a log lookup, and the tag change is the owner's step XT-S1.
6. **wrong-fact — the cache claim:** corrected (§XT.2.4).
7. **wrong-fact — the 60 s job limit:** replaced by `JobBudget` (§XT.4.4).
8. **wrong-fact — `@lid`:** corrected; the webhook skips such a message (§XT.4.5).
9. **contradiction — "holds everyone at every site":** stated per site (§XT.2.2, §XT.4.12).
10. **contradiction — `lift_reason` unprotected:** removed. A lifted row is frozen whole by `wnat_lifted_frozen` (§XT.4.1).
11. **contradiction — the win-back union:** `anyActive()` stays staff-only (XT-O13).
12. **wording — `whVerified` passes `['raw' => …]`:** that answer is UNKNOWN (§XT.4.2).
13. **wording — the `GetOnlyCrm` regex:** `clients/[0-9]+` is added (§XT.6.1).
14. **wording — the welcome's lines:** `R/webhook.php:975-1017`.
15. **wording — X-O1 cited for "never Needs Reply":** now D76:899 and :954.
16. **wording — the deploy citation:** `docs/07-change-control.md:17273`, `:17281`.
17. **wording — "tag 84 lives on South Sudan's CRM":** the comment is quoted, with the platform document cited.
18. **wording — the 540 citation:** `R/cron/master.php:306`, `:308`, `:299-301`.
19. **wording — `CustomerIdentity`'s country rule:** corrected (§XT.2.5).

### Review 2 (draft 2 → draft 3): 131 claims checked; P4 partly resolved; 12 new problems

- **P4 (partly) — the tag alert used the conversation's lead link:** the alert now goes to the line owner, else central, and reads neither lead source (§XT.4.9).
1. **wrong-fact — "the link is set by staff":** corrected. `AiLeadService::capture` and two staff actions link by the last nine digits (§XT.2.2).
2. **unsafe — the per-run guard let a release drip across runs:** withdrawn with automatic release (XT-O9).
3. **contradiction — no budget for confirming reads:** there are no confirming reads, and the mark latency is stated as UNVERIFIED (§XT.4.4).
4. **unsafe — absent `contacts` gave an empty set:** `contacts` and each `phone` key are required; N-XT3 and N-XT4 read them (§XT.4.2).
5. **unsafe — a 404 deleted waiting clients:** a 404 is UNKNOWN and never drops a client (§XT.4.1).
6. **unsafe — an `applyClient` failure was dropped:** every failure after receipt goes on the retry list, and the bound if that fails too is stated (§XT.4.3).
7. **unsafe — unheld numbers were not stated:** stated in §XT.1, §XT.4.6 and §XT.7. The remedy was corrected in review 3.
8. **contradiction — "every new behaviour sits behind a switch":** the writers are behind it and the readers are not, with a guard and a test (§XT.4.11).
9. **contradiction — staff acts on a pruned table:** they are recorded on durable rows (§XT.4.9).
10. **wording — the job's place:** immediately before `offers_send` (§XT.4.4).
11. **wording — citations:** `scripts/part-e-readings.php:85`; `R/evo_webhook.php:326-337` and `:345-358`.
12. **wording — the read-failure clock:** it is only the last run with `reads_ok` (§XT.4.12).

### Review 3 (draft 3 → draft 4): 152 claims checked; review 2's P7 partly resolved; 11 new problems

- **P7 (partly) — the refused-number remedy was wrong:** Part X's `add()` refuses what the converter refuses (`R/lib/NoAiList.php:130-131`). The remedy is now the number the client writes from, or uCRM corrected (§XT.1, §XT.4.6, §XT.4.9).
1. **unsafe — an empty answer completed a pass and set `reads_ok`:** an empty answer is now UNKNOWN, and `reads_ok` needs a row with a positive id or the record asked for. A pass completes only with a row and the control client; otherwise it is INDETERMINATE and alerted. N-XT4b's control is the known tagged client (§XT.4.4, §XT.4.12, §XT.6.1).
2. **rule-breach — a number on both lists alerted through `listed()`:** whenever a tag row holds a number, its alert is `tagged()`. It is tested with planted leads and a staff-only control (§XT.4.7, §XT.4.9, XT-O3).
3. **unsafe — a national-form phone was read as Ugandan (`R/lib/PhoneNumber.php:57-58`):** only phones written with a country code are stored, and the rest are listed by client id. See XT-O19, with N-XT4's counts (§XT.2.5, §XT.4.2).
4. **unverified-as-known — the list's completeness:** stated UNVERIFIED, with what the backstop then covers. N-XT3 reads leads and archived clients and compares a list row with its by-id record (XT-O20; §XT.4.4).
5. **contradiction — the budget arithmetic:** a run below one GET is deferred and recorded. The retry share is `max(20, B/2)`. The alert counts deferred and failed runs (§XT.4.4, §XT.4.12).
6. **wrong-fact — the refused-phone remedy and the win-back:** the remedy is fixed as in P7. The win-back again reads the tag from the record it already fetched (`R/lib/WinBack.php:59`) (§XT.4.7).
7. **wording — "UNKNOWN never changes anything":** now "never adds, marks or lifts a hold, or clears a mark; it may put a client on the retry list" (Names, §XT.3.1).
8. **wording — the Inbox toggle for a number on both lists:** the answer says the tag still holds it, and so does AI setup's removal message (`R/includes/api/api_whatsapp.php:92`; `R/tabs/engage/wa_ai_setup.php:334`).
9. **wording — marks were stated as facts:** a mark now reads "uCRM no longer shows…; check uCRM before releasing", and the Release confirmation says so. A run that marks two or more clients raises a banner and an alert (§XT.4.9, §XT.4.12).
10. **wording — lead conversion:** messages go only for a lead application whose uCRM `isLead` is false or absent, each only with a phone; regular to lead sends nothing (`R/webhook.php:2531-2579`; §XT.2.4).
11. **unverified-as-known — "Stop retrying" was only a log line:** it is now kept as `stopped_by = staff #N` on the retry row, which triggers keep unchanged and undeleted (§XT.4.1).
