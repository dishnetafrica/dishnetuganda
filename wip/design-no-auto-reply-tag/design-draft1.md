# Part XT: a uCRM client tag "No Auto Reply" stops the assistant (design, 14 December 2026)

**Status:** DESIGN ONLY. Nothing is built, and nothing changes on the server or in uCRM.
- Part XT is proposed for **5.18.109**. 5.18.108 is Part QF alone, by the owner's word (`docs/77-uganda-quotation-fields-5-18-108-design.md:3-7`; `docs/07-change-control.md:17432`).
- It is for Uganda only. Every new behaviour sits behind a switch that is off at the deploy. South Sudan stays byte for byte as it is.
- §6's readings come before the build. Three facts the design depends on cannot be settled from the code and are marked **UNVERIFIED** wherever they are used.

**Asked for** (the owner, 14 Dec, paraphrased): in uCRM (`crm.dishnetuganda.com`) the owner created a client tag "No Auto Reply" (the uCRM page `…/crm/system/other/client-tags/19`) and put it on a client. They want this: "if we put this tag, our AI does not auto-reply".

**Paths.**
- `R/` is `dishnet-hybrid-sudan/` in `release/5.18.108` (`f8881d4`). Line numbers are 5.18.108's. Where 5.18.109's other parts move a line, the build re-anchors on the text, never on the number.
- Paths that start `docs/` or `scripts/` are from the repository root.
- "D76" is `docs/76-uganda-quotation-quoted-no-ai-week-5-18-107-design.md`.

**Names.**
- "The tag" is the uCRM client tag the owner named "No Auto Reply". Its id is 19 by the owner's URL; N-XT1 confirms it.
- "A tagged client" is a uCRM client that carries the tag.
- "Part X's list" is `wa_no_ai`, migration 092.
- No client, name or phone number appears in this document.

---

## XT.1 The answer

**Yes, it is possible, and most of it already exists.**
- 5.18.107's Part X is live on Uganda since 30 Nov (`docs/07-change-control.md:17141`). For a number on its list it already does everything the owner asks for:
  - no AI reply, no voice acknowledgement, no follow-up, no quote chase, no offer and no win-back;
  - invoices, receipts and reminders still go;
  - the salesperson is told when the number writes in.
- What Part X lacks is the link from a uCRM tag to the numbers it should hold. Part X is keyed by phone only, and its only writers are two admin staff screens.
- The plugin can already read a client's tags: the VIP guard does it (`R/lib/StarlinkBlockService.php:1017-1076`). It can also re-read a client when uCRM says the client changed (`R/webhook.php:2456-2489`).

**The recommended design, in one sentence:** a sync-owned second list, `wa_no_ai_tag`, holds the exact numbers on a tagged client's own contacts, and every place that reads Part X's list today reads it too:
- the sync is fed by the `client.edit` webhook and a periodic job;
- it never deletes, and never touches the numbers staff added;
- the assistant's behaviour for a held number is exactly Part X's;
- uCRM is never called while a message is being answered.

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
- What was added is fixed (`:33-34`).
- A row is lifted once and stays lifted (`:35-37`).
- The self-check expects 5 objects (`:48-50`).

**What it does not know.** Nothing in it knows a uCRM client or a tag:
- there is no client id, no source and no sync;
- `reason` is free text, and `added_by` is a staff name (`:16-17`);
- D76 only says "the list covers every channel" (D76:854) and "staff type the real number on the AI setup screen" (D76:888).

**The phone form.** `NoAiList::convert()` (`R/lib/NoAiList.php:51-71`):
- it runs `PhoneNumber::international` with the tenant and removes the `+` (`:55-59`);
- for Uganda (dial code 256, nine national digits), a `0` after 256 is dropped and any other length is refused (`:62-69`);
- a foreign number is kept as typed;
- a number it cannot read is refused, never stored as raw digits (`:56-57`).

**Matching.** `listedId()` (`R/lib/NoAiList.php:89-98`):
- it removes non-digits, then requires **exact equality** with an active row;
- there is no last-9-digit fallback;
- it **throws** when the list cannot be read.
- `anyActive()` and `activePhones()` read the same table (`:101-117`).

**The writers:**
- `add()` is idempotent and refuses a blank `by` (`:122-145`).
- `lift()` works by row id (`:147-154`).
- They are called only from the AI setup screen (`R/tabs/engage/wa_ai_setup.php:305-340`) and the Inbox toggle (`R/includes/api/api_whatsapp.php:43-92`). Both are in effect admin-only (`R/lib/WhatsAppAccess.php:55-63`, `:82`, `:103-110`).

### XT.2.2 Where Part X holds a number (every site re-reads the list; there is no cache)

| Site | Source | What a listed number gets |
|---|---|---|
| Arrival, step 8b1 | `R/evo_webhook.php:392-421` | one `wa.no_ai_alert` event; a read error gives one log line without the phone |
| AI reply, before the brain | `R/workers/AiReplyWorker.php:247`, `:2060-2072` | settled done, no model call, nothing sent; a read error throws (the attempt is counted) |
| The alert event | `:2075-2089` | the alert under `no_ai:<row>` |
| `onDead` | `:2092-2109` | no hand-over; one alert |
| Voice acknowledgement | `:2112-2126` | skipped (also when the list is unreadable) |
| Voice notes | `R/workers/MediaWorker.php:380-406` | no `Handover::escalate` |
| Enquiry follow-up scan | `R/cron/followup_scan.php:82-85` | left out in the SQL; an unreadable list fails the statement |
| Follow-up send | `R/cron/followup_send.php:177-193` | the draft is closed, or held while unreadable |
| Quote chase | `R/lib/QuoteChase.php:110-116`, `:393-401`, `:409-416` | `chase_hold='no_ai'`, never chased again (`:101`) |
| Offers | `R/lib/OfferAudience.php:173-175` | excluded; unreadable gives `audience_unreadable:no_ai` |
| Win-back | `R/lib/WinBack.php:61-74`, `:103-114` | skipped; it reads only the client's first contact phone (`:61-62`) |
| Watchdog | `R/cron/wa_watchdog.php:80-97` | not paged |

**Still sent** (D76 §X.3; `R/tabs/engage/wa_ai_setup.php:1158-1161`):
- invoices, receipts and payment reminders;
- anything staff send or trigger, including `cron_quote_wa.php` and the `client.add` welcome (`R/webhook.php:919-935`).

**Staff see:**
- The message stays in the Inbox, unread. It is never marked "Needs Reply" (X-O1, D76:2166).
- One alert goes, by `NoAiAlert::listed` (`R/lib/NoAiAlert.php:48-59`). The recipient is the line owner, else the lead's salesperson, else the central number (`:78-113`). The key is `no_ai:<row>` (`:36-40`). The cooldown is `no_ai_alert_cooldown_hours`, default 3 (`:24-34`).

**The failure rule while the list cannot be read** (D76:955-987): no Uganda customer gets an AI reply. D76:961 notes that this is why the deploy script checks 092.

**The switch.** There is none: "the list itself is the switch" (D76:988).

### XT.2.3 The VIP tag precedent

`StarlinkBlockService::isVipClient` (`R/lib/StarlinkBlockService.php:1017-1076`) checks, in this order:
- an explicit client-id list (`:1021-1028`);
- the tag id `starlink_block_vip_tag_id`, default 84 (`:1037`);
- otherwise the tag name `starlink_block_vip_tag_name`, default `NO_AUTO_BLOCK`, compared case-insensitively (`:1038`, `:1066-1067`).

**Where it reads tags:**
- It reads `tags` from the fresh client (`:1043`), else from `ucrm_clients_cache` (`:1046-1050`).
- A cache error fails open (`:1052-1057`).
- Its comment says tag 84 lives on the South Sudan CRM (`:1036`). Tag ids are per CRM.

**Unproven in production.** docs/45 marks this path "Prod NV", not verified in production (`docs/45-crm-notification-communication-audit-2026-09-30.md:90`).

### XT.2.4 How a client's tags reach the plugin

**`client.edit`** (`R/webhook.php:2456-2489`):
- It re-reads the client from uCRM, never trusting the posted body (`:2466`; `whVerified` at `:697-703` ends the request with 200 "skipped" when the read fails).
- It refreshes that client in `ucrm_clients_cache` and the search index.
- Its comment says this is "so any tag changes … are visible immediately" (`:2461-2465`). That is an assumption, not a measurement (§XT.6, N-XT5).
- It returns early when no KYC application matches (`:2500-2503`). New logic must sit before that.

**`client.add`** also re-reads the client (`R/webhook.php:925`).

**The uCRM endpoint** sends "Any event", read by the operator in the uCRM UI (`docs/07-change-control.md:963-969`).

**Handling is synchronous.** uCRM events are handled inside the request; only Splynx events are queued (`R/webhook.php:767-782`).

**The cache is not a full mirror.** The delta sync fetches only `clients?direction=DESC&limit=100` (`R/cron_sync.php:184-206`; `R/includes/api/api_crm_sync.php:43-56`). The full pull is a manual admin action (`R/includes/api/api_crm_misc.php:198-225`). So a tag on an older client reaches the cache only through `client.edit`.

**The client class** (`R/lib/CrmApiClient.php`):
- its default timeout is 30 s (`:463`); `withTimeouts()` makes a shorter clone (`:94-101`);
- it never retries;
- a failure returns null (`:485-487`).

**The scheduler** (`R/cron/master.php`):
- It runs on uCRM's roughly five-minute heartbeat (`:105-108`; `R/main.php:265-275`).
- Each job has its own interval, and a job is limited to 60 s (`:396-399`).
- A Uganda job behind a switch is one line in the job table (`:308-311`, gated at `:337-341`).

### XT.2.5 Phone to client: why this design needs none

The plugin has strict and loose matchers.
- **Strict.** `CustomerIdentity::resolve` (`R/lib/CustomerIdentity.php:126-191`) requires the last 9 digits exactly, the country code agreeing, and two candidates to be AMBIGUOUS.
- **Loose matchers**, unsafe for a gate:
  - `LeadMatcher` takes the first match on the last 9 digits (`R/lib/LeadMatcher.php:28-46`);
  - `client_search_index.phone_norm LIMIT 1`;
  - the `phone_tail` and `bulk_rematch` conversation links, where the last writer wins (`R/cron_wa_sync.php:216-226`).
- The manifest warns that loose matching "can identify the WRONG customer and disclose their balance" (`R/manifest.json:124-126`).

**Part XT goes the other way, from the client to its own phones.** The sync reads the tagged client's own contact phones and stores each one exactly. When a message arrives, its sender number is compared by exact equality. No phone-to-client lookup happens anywhere, so no client can be mismatched.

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
| **How** | Every holding site resolves the sender to a client, then reads its tags (with a cache) | After `identifyCustomerByPhone` (`R/workers/AiReplyWorker.php:543`), read the tag from `_raw` | Webhook and job add and lift rows in `wa_no_ai`, marked with their source | Webhook and job write `wa_no_ai_tag`; `NoAiList` reads both tables at every site | At message time, check the tag of `wa_conversations.crm_client_id` or of the cached client |
| **Tag to effect** | Immediate; the cache TTL with a cache | Immediate | Seconds with the webhook (N-XT5); else up to the job interval | The same as B | Depends on the link or cache freshness |
| **uCRM down** | Either the whole assistant goes silent, or tagged clients get replies: both wrong | The identity fails, so a tagged client gets a reply | Last known state kept; nothing released | Last known state kept; nothing released | Stale |
| **Load** | 1–3 uCRM calls per message, and per recipient for offers and follow-ups | None extra | One GET per 100 clients per job run (or per tagged client); the webhook adds none | The same as B | None |
| **Wrong customer** | Phone-to-client resolution on every message (last 9 digits, shared phones, ambiguity) | The strict path, but only for replies; an ambiguous sender is not held | None: client to its own phones | None: client to its own phones | **Loose links** (`phone_tail`, last writer wins) |
| **Covers** | Only the sites given a uCRM call | Replies only; typing is already shown (`:313` before `:321`); no voice acknowledgement, media, follow-ups or offers | Every Part X site | Every Part X site | Only the sites changed |
| **Schema** | None, plus a cache store | None | ALTER of a live table, a new unique index, a recreated trigger | **Two new tables; 092 untouched** | None |

**A is rejected on the outage question alone.**
- If A fails closed, every uCRM slowness first waits a timeout (30 s by default, `R/lib/CrmApiClient.php:463`), then silences the assistant for every Uganda customer.
- If A fails open, a tagged client gets AI replies exactly when uCRM is unreachable.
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

**The rule: a tagged client never gets an AI reply because uCRM was unreachable, and a uCRM outage never silences the assistant for everyone else.**

1. **The message path reads only local tables.** If those tables cannot be read, every Uganda customer is held. This is Part X's rule, unchanged (D76:955-987).
2. **When the sync cannot read uCRM, it changes nothing.** No row is added or lifted. A tagged client stays held, and an untagged client stays answered.
3. **Why this is safe.** The tag lives in uCRM, so while uCRM is unreachable nobody can add or remove it either. The last state read is the current state, except for the window between a tag change and the next successful read (§XT.4.12). That window is closed by the webhook (seconds, if N-XT5 confirms) or by the next job run.
4. **What a read must show before a lift.** A client's rows are lifted only when that client's record was read and carried a readable tag list without the tag. A missing field, a refused page or a timeout is never read as "untagged" (§XT.4.2).

---

## XT.4 The recommended design (C) in detail

### XT.4.1 Data: one migration, two new tables (092 untouched)

**The migration number.** It takes the next free number in 5.18.109. Part H's `wa_price_hi` is drafted as 093 (`wip/design-5.18.107/77-uganda-price-hi-same-day-leads-5-18-108-draft.md:122`), so this is **094** if both ship. It is created as 089–092 are: dark, additive, with a self-check row in `_schema_checks` (`092:39-50`).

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
  - active rows have no lifted fields;
  - lifted rows have all three.

**Its index and triggers:**
- `idx_wnat_client_phone`, UNIQUE (`crm_client_id`, `phone`) WHERE active = 1. Two tagged clients may share a number, each with its own row.
- `idx_wnat_phone` on (`phone`) WHERE active = 1, for the exact lookup.
- `wnat_never_deleted`, `wnat_identity_fixed` (`id`, `crm_client_id`, `tag_id`, `phone`, `added_by`, `added_at`) and `wnat_lift_once`, as 092's three.

**`wa_no_ai_tag_runs`**, one row per job run:
- `id`, `started_at`, `finished_at`;
- `complete` (0/1);
- the counts: `pages`, `clients_read`, `tagged_clients`, `tags_unreadable`, `added`, `lifted`, `phones_refused`, `lifts_held`;
- `refused_clients`: client ids only, at most 50;
- `note`.

It holds no phone and no name. The job prunes rows older than 30 days. This table is for the screen and the staleness alert, not a record of acts: the rows of `wa_no_ai_tag` are that record.

The self-check expects **7** objects.

### XT.4.2 The one per-client rule, `NoAiTagSync::applyClient(array $client, string $by)`

Every path (webhook, job, the admin's "check a client now") calls this one function. It runs in one transaction per client.

1. **Gates.** Uganda (`StaffJobsGate::applies`), `no_ai_tag_enabled` on, and `no_ai_tag_id` a positive integer. Otherwise it does nothing.

2. **The tag state, read from the field N-XT2 names (expected `tags`). Never `attributes` (§XT.2.6).**
   - The field is absent, or not a list: **UNKNOWN**. Nothing changes for this client; it is counted `tags_unreadable`.
   - The list holds an element that is not an object: **UNKNOWN** (the legacy string form, `R/lib/StarlinkBlockService.php:1068-1071`).
   - Otherwise, **TAGGED** when some element's `id` equals `no_ai_tag_id` as integers, and **UNTAGGED** when none does.
   - **The name never decides.** When the element with the configured id carries a name other than `no_ai_tag_name` (case-insensitive), the run counts `name_differs` and the screen shows it.

3. **The numbers: the client's own contacts only.**
   - Each contact's `phone` field, and any other phone key N-XT4 shows uCRM uses, goes through `NoAiList::convert()` with the install's tenant.
   - Accepted numbers form the set S. A refused one is counted and its client id noted; the number is never logged.
   - Fields outside `contacts` are not read unless N-XT4 shows uCRM puts numbers there (XT-O6).

4. **When the client is TAGGED:**
   - an active row is added for each number in S that has none (a unique-index conflict means another path added it first, and counts as done);
   - an active row of this client whose number is no longer in S is lifted (`phone_removed`), **but only when no number of this client was refused in step 3**. A refused number may be the same number retyped badly, so the old row stays until it is fixed.

5. **When the client is UNTAGGED:** every active row of this client is lifted (`untagged`), subject to the job's guard (§XT.4.4). The webhook path handles one client and needs no guard.

6. **When the client is UNKNOWN:** nothing changes.

Staff rows in `wa_no_ai` are never read or written by this function.

### XT.4.3 The webhook path (fast)

**Where it goes in `R/webhook.php`:**
- in `client.edit`, after the cache refresh (`:2467-2489`) and **before** the KYC lookup and its early return (`:2491-2503`);
- in `client.add`, after the index upsert (`:928-929`).

**What it does.** It passes the record already read from uCRM (`:2466`, `:925`) to `applyClient($client, 'ucrm-webhook')`, so it makes no extra uCRM call.

**Its rules:**
- It is wrapped in try/catch. A failure writes one `whLog` line without a number, and never changes the webhook's answer.
- When uCRM cannot be read, `whVerified` has already answered "skipped" (`:697-703`), so nothing changes.

**It does nothing on `client.delete` or `client.archive`** (`:3896-3899`) by default (XT-O8).

**Its latency is seconds, IF uCRM sends `edit` when a tag is added or removed.** That is UNVERIFIED (N-XT5). Production does show `edit` firing when a client is created (`docs/07-change-control.md:957-960`).

### XT.4.4 The job path (the backstop)

**The job.** `no_ai_tag_sync` in `R/cron/master.php`: `'interval' => 540, 'uganda' => true, 'flag' => 'no_ai_tag_enabled'`. 540 is the heartbeat-margin interval master already uses (`:300`, `:308`).

**What each run does depends on N-XT3 and N-XT4:**
- **(a) The client list carries the tag field.**
  - The job pages `clients?limit=100&offset=…` with `withTimeouts(5, 20)`, stopping on the first page that does not answer and detecting a repeated page, as `scripts/part-e-readings.php`'s `pages()` does (`:73-92`).
  - Each listed client goes through `applyClient($row, 'ucrm-sync')`.
  - If the pages do not fit in the 60 s job limit (`R/cron/master.php:396-399`), an offset cursor carries across runs. A cycle is complete when it wraps.
- **(b) Only `GET clients/{id}` carries tags.**
  - For **removals**, the job re-reads every client that has active rows, one GET each.
  - For **additions**, it uses a uCRM tag filter if N-XT4 finds one that works, else the webhook only. If neither works, additions come only from the admin's "Check a client now" (§XT.4.9), and the build says so plainly (XT-O11).

**The guard.** When one run would lift the rows of more than `no_ai_tag_max_client_lifts` clients (default 3), it lifts **none** of them:
- it records `lifts_held`;
- it sends one central alert (`AlertService::notify`, key `no_ai_tag_lifts_held`, the cooldown hours);
- the screen offers "Apply the held removals" (§XT.4.9).

**Why the guard exists.** A tag deleted and recreated under a new id, or a uCRM change to tag ids, would otherwise release every tagged number at once.

**After each run** the job writes one `wa_no_ai_tag_runs` row and one log line (§XT.4.13).

### XT.4.5 The matching rule when a message arrives

- The sender's number is the webhook's international digits (`R/evo_webhook.php:244-246`).
- It is compared by **exact string equality** with `wa_no_ai_tag.phone` among active rows. There is no last-9 rule, no `LIKE` and no country guessing.
- **An `@lid` sender** whose number is unknown gives an empty phone. It is not held, as in Part X (`R/lib/EvolutionApiService.php:780-791`).

### XT.4.6 Add and remove semantics

| Event | Result |
|---|---|
| The tag is put on a client | Rows for each contact number, by the webhook (seconds, N-XT5) or the next job run |
| A number is added to a tagged client | A new row on the next read of that client |
| A number is removed from, or changed on, a tagged client | Its row is lifted `phone_removed`, unless the client has a number the converter refuses (§XT.4.2 step 4) |
| The tag is removed from a client | Its rows are lifted `untagged` (the job's guard applies) |
| Two tagged clients share a number | Two rows; the number is held until both are untagged |
| A number shared by a tagged and an untagged client | Held, because the tagged client claims it (XT-O5) |
| Staff added the number on Part X's list too | Both hold it. Untagging lifts only the tag row, and the staff row stays |
| Staff lift their own row | Only the staff row is lifted; a tag row still holds the number |
| A client is archived or deleted in uCRM | Its rows stay, and the screen shows "client not read since …" (XT-O8) |
| The tag is renamed in uCRM | Still held (the id decides); the screen notes the name differs |
| The tag is deleted, or recreated with a new id | Removals are due for every client; the guard holds them and alerts. The owner sets the new id or applies the removals |
| `no_ai_tag_enabled` turned off | The sync stops; existing rows still hold. An admin "Release all" (shown only while the switch is off) lifts them `released` (XT-O10) |

**After a lift, the assistant answers the next new message.** Nothing already settled is re-answered:
- closed follow-ups stay closed;
- a quotation held `chase_hold='no_ai'` is never chased again, because the chase reads only `chase_hold IS NULL` (`R/lib/QuoteChase.php:101`; "closes are permanent", D76:3145).

### XT.4.7 The readers: one list API, two sources

**In `R/lib/NoAiList.php`:**
- **`listedId()` keeps its meaning**: the staff list only. The two screens and `add()`'s idempotency use it (`:89-98`, `:133-134`).
- **New `held(string $phone): ?array`**, with exact digit equality:
  - `['source' => 'staff', 'id' => N]` when there is a staff row;
  - otherwise `['source' => 'tag', 'id' => M, 'client' => C]`;
  - otherwise null.
  - It **throws** when either table cannot be read.
- **New `heldClient(int $clientId): ?array`**: the tag rows of one uCRM client.
- **`activePhones()` and `anyActive()`** become the union of both tables.

**Every holding site moves to `held()`.** The behaviour is otherwise unchanged:

| Site | Change |
|---|---|
| `R/evo_webhook.php:409-421` | `held()`. The event carries `no_ai_id` for staff rows (as today) or `no_ai_tag_id` for tag rows |
| `R/workers/AiReplyWorker.php` `noAiHolds` `:2060-2072`, `noAiDead` `:2092-2109`, `noAiAckSkip` `:2112-2126` | `held()` |
| `handleNoAiAlert` `:2075-2089` | Accepts either id; today it drops an event without `no_ai_id` (`:2082-2084`) |
| `R/workers/MediaWorker.php:380-406` | `held()` |
| `R/cron/followup_send.php:177-193` | `held()` |
| `R/cron/followup_scan.php:85` | A second `NOT EXISTS (SELECT 1 FROM wa_no_ai_tag t WHERE t.active = 1 AND t.phone = c.phone)` |
| `R/lib/QuoteChase.php:409-416` | `held() !== null` |
| `R/lib/OfferAudience.php:175` | A second `$col('no_ai', 'SELECT phone FROM wa_no_ai_tag WHERE active = 1')`, under the same code |
| `R/lib/WinBack.php:103-114` | `held()` on the converted number, **plus `heldClient($clientId)`**. The client id is exact, and win-back reads only the first contact's number (`:61-62`) |
| `R/cron/wa_watchdog.php:87` | The union, through `activePhones()` |
| Part H's "Hi" gate 9 (5.18.109, if built; D76:901) | `held()` |

**The alert key** is `no_ai:<row>` for staff rows (unchanged, so existing cooldowns carry over) and `no_ai_tag:<row>` for tag rows. The cooldown is the same `no_ai_alert_cooldown_hours`.

**Part X's weakened copies** (`R/tests/quote_followup/mutants_X.php`) anchor on these call sites. They are **re-anchored, never deleted**, and each must still be caught.

### XT.4.8 What is suppressed

Exactly Part X's set (§XT.2.2), because the same sites read it:
- no AI reply, typing indicator, voice acknowledgement or holding line;
- no hand-over from a voice note;
- no enquiry follow-up, quote chase, offer or win-back;
- no watchdog page.

**Still sent:** invoices, receipts, payment reminders, and anything staff send or trigger, including the `client.add` welcome. XT-O2 and XT-O3 let the owner narrow or widen this.

### XT.4.9 What staff see

**The Inbox** (`R/tabs/engage/wa_inbox.php:581-603`; `R/includes/api/api_whatsapp.php:43-92`):
- `wa_no_ai_status` also returns `source` (`staff`, `tag` or `both`) and, for a tag row, `client_id`.
- **Held by the tag only:** a label, not a button, reads "🏷️ Assistant off: uCRM tag". Its title reads: "Client #C carries the uCRM tag "No Auto Reply". Remove the tag in uCRM to turn the assistant back on."
- **Both:** today's staff button, plus the label.
- **`wa_no_ai_toggle`:**
  - `off:false` on a tag-only number answers **409**, "The uCRM tag holds this number. Remove it from client #C in uCRM." Nothing is lifted.
  - `off:true` on a tag-held number adds a staff row under today's evidence rule (`:78-79`). The message says the entry keeps the number off even if the tag is removed.
- The message is not marked "Needs Reply", as in Part X (X-O1).

**The alert.** `NoAiAlert::listed`'s text gains the cause for a tag row: "…The assistant is off for this number because the client carries the uCRM tag "No Auto Reply", so nobody has answered yet. Open Engage → WhatsApp → Inbox." The recipient rule is unchanged (`R/lib/NoAiAlert.php:78-113`). That rule only chooses who to tell; it never decides whether a number is held.

**Engage → WhatsApp → AI setup.** A second part under "Numbers the assistant never answers" (`R/tabs/engage/wa_ai_setup.php:1156-1190`), headed "Held by the uCRM tag". It is admin-only and checks the session token (`NoAiGuard::check`). It shows:
- the switch state, the configured tag id and name, and any "name differs" note;
- the last complete read, the last run (complete or partial), the stale warning, and the counts;
- the active rows: +number, client #, added by (webhook, sync or check), and since when;
- the history: lifted rows with their reason;
- the client ids with a number the converter refused, so staff can correct them in uCRM (never the number);
- the held removals, with **"Apply the held removals"**;
- **"Check a client now"**: the admin types a client id; one `GET clients/{id}`, then `applyClient(…, 'staff-check')`;
- **"Release all"**, offered only while the switch is off.

Every staff act logs the staff id.

### XT.4.10 Configuration (VIP-tag style)

| Key | Default | Meaning |
|---|---|---|
| `no_ai_tag_enabled` | off | The switch. It is also the master job's `flag`, and the webhook path checks it |
| `no_ai_tag_id` | **none** | The uCRM tag id; 19 after N-XT1. `tools/set_config.php` refuses to turn the switch on without a positive id |
| `no_ai_tag_name` | empty | The expected name ("No Auto Reply"); a check only, never a match |
| `no_ai_tag_max_client_lifts` | 3 | The job's guard (§XT.4.4) |
| `no_ai_tag_stale_hours` | 6 | The alert when no complete read happened for this long while the switch is on |

**Why there is no built-in id.** Ids differ between CRMs: the VIP's default 84 is South Sudan's (`R/lib/StarlinkBlockService.php:1036-1037`). A default would silently point at another CRM's tag.

**`tools/set_config.php`** gains these keys. `no_ai_alert_cooldown_hours` is not in its list today; adding it is optional and out of scope.

### XT.4.11 Scope

Uganda only, at every site:
- the webhook path and the screen through `StaffJobsGate::applies` (`R/lib/StaffJobsGate.php:18-35`);
- the job with `'uganda' => true`;
- the readers, which are already Uganda-gated.

The migration runs everywhere, empty. South Sudan never reads it.

### XT.4.12 Failure rules

| Case | Result |
|---|---|
| `wa_no_ai_tag` cannot be read (including a migration that failed to apply) | Every reader throws, so **every Uganda customer is held**: Part X's rule (D76:955-987). The 5.18.109 deploy script checks the new self-check row, as 5.18.107's checked 092 (D76:961) |
| uCRM cannot be read by the webhook | Skipped by `whVerified`; nothing changes |
| uCRM cannot be read by the job | Run recorded partial; nothing lifted for clients not read |
| No complete read for `no_ai_tag_stale_hours` | One central alert, then once per cooldown |
| The tag field is absent on every client read | Nothing changes; the screen says "uCRM's client records carry no tag list"; one central alert |
| The configured id is on no client in a complete read while rows are active | The guard holds every removal, plus an alert ("the tag may have been deleted or renumbered") |
| A rollback to 5.18.108 | The old code does not read `wa_no_ai_tag`, so tag-held numbers get AI replies again. Staff rows are unaffected. The rollback note must say so |

**The residual window.** A client tagged in uCRM may get one AI reply in the window between the tag and the next successful read:
- seconds, if N-XT5 confirms the webhook;
- otherwise up to one job interval plus the heartbeat. Master is expected every five minutes (`R/main.php:439-440`); N-HL12 reads the real cadence.

While that window matters (before the switch-on, or if N-XT5 fails), staff add the number on Part X's list at once (§XT.1).

### XT.4.13 Audit and log lines

None of these lines carries a phone number or a name.

- `[wa_no_ai_tag] row #N added for uCRM client #C (tag #T) by ucrm-webhook|ucrm-sync|staff-check`
- `[wa_no_ai_tag] row #N lifted (untagged|phone_removed|released) for uCRM client #C by <path or staff #id>`
- `[wa_no_ai_tag] run #R complete|partial: pages P, clients read N, tagged T, tags unreadable U, added A, lifted L, numbers refused F, removals held H`
- the webhook's `whLog`: `no_ai_tag: client #C tagged|untagged|tags unreadable — added A, lifted L`
- the worker: `conv X: the assistant is off for this number (uCRM tag row #M, client #C) — not answered; staff alert …`

**The rows are the record:** `added_by`/`added_at`, `lifted_by`/`lifted_at`/`lift_reason`. Nothing is ever deleted.

### XT.4.14 Tests

The new files are `R/tests/quote_followup/XT_tag.php` and `R/tests/quote_followup/mutants_XT.php`. They are synthetic only: numbers from a fixed test range, and no real client.

**What the assertions cover:**
- **The phone form:** local `0…`, `+256…`, `256 0…` and a foreign number each store the converter's form. A refused number is counted, never stored, and never logged.
- **Tag reading:** an absent field, a non-list or a string element gives UNKNOWN and changes nothing. A list with the id gives TAGGED. A list without it gives UNTAGGED. A matching name with another id decides nothing. A different name with the id still holds, and is flagged.
- **`attributes` is never read** (a record with both keys).
- **The per-client rule:**
  - add, then idempotent re-add;
  - `phone_removed`, and its freeze when a refused number exists;
  - `untagged`;
  - a number shared by two tagged clients;
  - a number shared by a tagged and an untagged client;
  - staff and tag rows independent in both directions;
  - "Release all" refused while the switch is on.
- **Every holding site of §XT.4.7 holds a tag-only number.** Part X's own scenarios (`X_noai.php`, `XW_noai_web.php`, `WB_burst.php`, `R/tests/voice_ack/A_gates.php`) run again with the number held by a tag row instead of a staff row.
- **An unreadable `wa_no_ai_tag` holds everyone, at every site.**
- **The webhook hook runs for a client with no KYC application.** This proves it sits before `:2502`.
- **The job's guard; a partial run lifts nothing for clients not read; the stale alert.**
- **The Inbox:** the status sources; 409 on "on" for a tag-only number; "off" on a tag-held number adds a staff row.
- **South Sudan:** nothing reads or writes the new tables.
- **No log line, alert or run row carries a test number**, by searching every output for the planted digits.

**The weakened copies** must each be caught:
- one per holding site, ignoring the tag table at that site only (about 12 copies);
- an absent tag field read as UNTAGGED;
- the name deciding;
- `attributes` read before `tags`;
- last-9 matching in `held()`;
- the sync lifting a staff row;
- `phone_removed` without the refused-number freeze;
- the guard off;
- the webhook hook placed after the KYC early return;
- the job dispatched on South Sudan;
- a log line printing the number;
- a missing table read as empty;
- `set_config` allowing the switch on without an id.

**The other suites:** Part X's suites and `R/tests/test_event_processor_protected.php` run unchanged.

### XT.4.15 The rehearsal and deploy checks

**The rehearsal** joins 5.18.109's chain. On a data directory built by 5.18.108:
- the migration applies, and its self-check row reads 7;
- a fake uCRM serves synthetic clients, one tagged with two contacts;
- a posted `edit` adds the rows, and an untag lifts them;
- with uCRM down, nothing changes;
- the guard holds a mass removal;
- then the 5.18.108 code opens the directory and ignores the new tables.

**The deploy script** refuses when the new self-check row is missing.

### XT.4.16 The owner's steps after the deploy

1. Set `no_ai_tag_id=19` and `no_ai_tag_name=No Auto Reply`.
2. Turn `no_ai_tag_enabled` on.
3. On the AI setup screen, check that the tagged client appears with as many rows as it has contact numbers, and that a complete read is shown.
4. On a test client carrying the owner's own test number, tag, write in, untag and write in. The first message gets no reply and one alert; the second gets an answer.
5. Lift the interim Part X entries for tagged clients, or keep them (they are independent).

---

## XT.5 Decisions for the owner (each with a recommended default)

| | Question | Recommended default |
|---|---|---|
| **XT-O1** | Which release? | **5.18.109**, as Part XT beside H, S, N, L, E and V/U. Its own release is the alternative. 5.18.108 stays QF alone |
| **XT-O2** | Does the tag stop only AI replies, or also follow-ups, quote chase, offers, win-back and the voice acknowledgement? | **All of them, exactly as Part X.** One meaning of "assistant off". Replies-only would need a second class of hold at every site |
| **XT-O3** | What does a message from a tagged client trigger for staff? | **Part X's alert** (salesperson, cooldown 3 h), with the tag named; not marked Needs Reply (X-O1). Alternative: also mark Needs Reply |
| **XT-O4** | When the tag is removed? | **Lift on the next read; answer from the next new message;** nothing earlier is re-answered, and quote-chase holds stay |
| **XT-O5** | A number shared by a tagged and an untagged client? | **Held** (a tagged client must not get AI). The untagged client then loses AI on that number too, and staff see why |
| **XT-O6** | Which numbers of a tagged client? | **Every contact's phone field.** Top-level fields only if N-XT4 shows uCRM uses them |
| **XT-O7** | Match the tag by name as well as id (as the VIP guard does)? | **Id only; the name is a check.** Names are editable, and a name match could pick up another tag |
| **XT-O8** | A tagged client archived or deleted in uCRM? | **Keep held and show it;** an admin releases it |
| **XT-O9** | The mass-removal guard? | **More than 3 clients in one run: hold all and alert** |
| **XT-O10** | Turning the switch off? | **The sync stops; rows still hold; "Release all" lifts them** |
| **XT-O11** | If N-XT3 to N-XT5 show neither the list, a tag filter nor the webhook carries the tag | **Ship removals by re-read, additions by "Check a client now"**, and say so on the screen. Or the owner keeps using Part X's manual list |
| **XT-O12** | Interim, before 5.18.109 | **Yes: staff add the tagged client's numbers on Part X's list now** |

---

## XT.6 Readings needed before building (read only, on the server)

**The reading script.** One new script, `scripts/no-ai-tag-readings.sh` (with its `.php`), written for this design as N-QF's were. It is modelled on `scripts/part-e-readings.sh`:
- it runs inside the plugin's container as the book's owner;
- it uses the installed plugin's uCRM client through a GET-only wrapper (as `GetOnlyCrm`, `scripts/part-e-readings.php:57-68`), whose allow-list adds `client-tags`;
- it opens the book read-only;
- every run of 9 or more digits is masked before printing;
- it writes its log at mode 600 under `/root/dnb-sales/`.

It prints counts, ids, key names and forms. It never prints a name, a phone number or an e-mail address.

**The command,** run as root on the host, on its own:

`cd /opt/dishnet && git pull origin <branch> && bash scripts/no-ai-tag-readings.sh <client id>`

The `<client id>` is the number in the tagged client's uCRM page address. **Send back the log file (cat it), never a copy of the terminal.**

| | Reading | What it prints | Settles |
|---|---|---|---|
| **N-XT1** | `GET client-tags` | Every tag's id and name; whether id 19 is named "No Auto Reply". If the path answers 404, it says so, and the owner reads the name on the uCRM page instead. **The path is UNVERIFIED** | The tag id |
| **N-XT2** | `GET clients/<client id>` | The top-level key names. Whether `tags` exists, its type, its element key names, whether id 19 is present and with which name. Whether `attributes` exists, and its element key names | The field name and shape (U1); the `attributes` defect (§XT.2.6) |
| **N-XT3** | `GET clients?limit=100&offset=…`, every page | Total clients, pages, seconds per page; whether list rows carry the tag field; how many clients carry id 19; whether paging repeats | Job path (a) or (b) (§XT.4.4) |
| **N-XT4** | Contact numbers across all clients | Counts per form only: local `0…`, `+256…`, `256…`, foreign, refused by `NoAiList::convert`. Contacts with more than one phone key, and which keys. Clients with 2 or more numbers. Numbers shared by 2 or more clients (a count). Any top-level phone keys | XT-O5, XT-O6 |
| **N-XT4b** | A tag filter on the client list | The owner reads uCRM's own API documentation on the server for a filter by tag. If one is named, one GET with it, whose count is compared with N-XT3's. A filter that answers every client is not used. **UNVERIFIED that one exists** | Job path (b) additions |
| **N-XT5** | Does a tag change fire `edit`? | The owner removes tag 19 from the tagged client, waits a minute, and puts it back. Then the script with `--since 30` counts `client.edit` entries for that client id in `webhook_log.json` (written by `whLog`, `R/webhook.php:141-160`, `:904`), with their times. The owner reads uCRM System → Webhooks → Request log for the same minutes (event types and response codes only). Side effect: today's `client.edit` handler runs (cache, index, KYC sync if an application matches), as for any edit staff make; nothing reads the tag today | The webhook path's latency (U2) |
| **N-XT6** | The webhook endpoint's event types | Already read as "Any event" (`docs/07-change-control.md:963-969`). The owner re-confirms on the same uCRM page; no command | U3 |
| **N-XT7** | How often master runs | `scripts/part-e-readings.php` section N-HL12 (`:950`), already written | The job's real latency |

**Not needed by this design:** whether `clients?direction=DESC` orders by modification time (U4). Part XT does not rely on the delta cache.

---

## XT.7 What this design does NOT do

- It does not change Part X's table, triggers, screens' meaning or staff entries. The sync never lifts a staff row.
- It never resolves a client from a phone number, and never matches on the last 9 digits.
- It never calls uCRM while a message is being answered.
- It does not stop invoices, receipts, payment reminders, staff messages or anything staff trigger (the `client.add` welcome, KYC and quotation messages through `NotificationService`).
- It does not cover:
  - the website chat, which has no number (`R/web_chat.php:431`);
  - an `@lid` sender without a number;
  - the sibling `dishnet-ai/` plugin (`docs/55:206`);
  - the inert legacy `WaMessageProcessor` path (D76 §X.3).
- It does not write tags to uCRM (no add-tag or remove-tag).
- It does not fix the `attributes ?? tags` defect (§XT.2.6), which is recorded for its own fix.
- It does not change the VIP guard.
- It does not re-answer messages, reopen closed follow-ups or lift quote-chase holds.
- It does not touch South Sudan.
- It does not ship in 5.18.108, and nothing is built until the owner approves this design and §XT.6's readings are back.
