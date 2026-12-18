# Part XT: a uCRM client tag "No Auto Reply" stops the assistant (design, draft 6, 14 December 2026)

**Status:** DESIGN ONLY. Nothing is built, and nothing changes on the server or in uCRM. Draft 6 is the design **as the owner decided it** on 14 Dec (XT-D1…XT-D4, quoted in §XT.5):
- only staff release a hold;
- national-form phones are read as Ugandan;
- **there is no scheduled re-check of every client**;
- a tagged client gets exactly Part X's effect on the customer. Which staff member is told is narrower than Part X's rule on purpose, and is put to the owner as a refinement of XT-D4 (XT-O3, §XT.4.8).

Draft 5 took review 4 and the owner's decisions; draft 6 takes review 5 (§XT.8). The working drafts, the maps and every review are in `wip/design-no-auto-reply-tag/`. Still open: XT-O3 (which staff member is told) and §XT.6's readings.
- Proposed for **5.18.109**. 5.18.108 is Part QF alone (`docs/77-uganda-quotation-fields-5-18-108-design.md:3-7`; `docs/07-change-control.md:17432`).
- Uganda only. Everything that reads uCRM for the tag sits behind a switch that is off at the deploy. The local readers do not, and they change nothing until a row exists (§XT.4.9). South Sudan stays byte for byte as it is.
- §XT.6's readings come before the build. **If N-XT5 shows that uCRM sends no change notice when a tag is added, the design goes back to the owner before anything is built** (`wip/design-no-auto-reply-tag/owner-decisions.md`, last paragraph).

**Asked for** (the owner, 14 Dec, paraphrased): in uCRM (`crm.dishnetuganda.com`) the owner created the client tag "No Auto Reply" (`…/crm/system/other/client-tags/19`) and put it on a client. They want this: "if we put this tag, our AI does not auto-reply".

**Paths.**
- `R/` is `dishnet-hybrid-sudan/` in `release/5.18.108`. It was read at `f8881d4`, and re-read for draft 5 at cut 3, `3767406`, which differs only under `tests/`.
- Where 5.18.109's other parts move a line, the build re-anchors on the text.
- Paths that start `docs/`, `scripts/` or `wip/` are from the repository root. "D76" is `docs/76-uganda-quotation-quoted-no-ai-week-5-18-107-design.md`.

**Names.**
- **The tag** is the uCRM client tag "No Auto Reply". Its id is 19 by the owner's URL, and N-XT1 is to confirm it (N-XT1 has not run, and its path is UNVERIFIED: §XT.6.1). **A tagged client** carries the tag.
- **Part X's list** is `wa_no_ai`, migration 092. **The converter** is `NoAiList::convert()` (`R/lib/NoAiList.php:51-71`).
- **A complete read** is one uCRM answer about one client that passes three checks (§XT.4.2):
  - its `id` is the client asked for;
  - its tag field and its `contacts` field are present, and each is a list;
  - every contact is an object, and every phone key §XT.4.2 reads holds null or a string when present. An absent phone key is no number, not UNKNOWN.
- **UNKNOWN** is any other answer, an empty one (`{}` or `[]`) included. UNKNOWN never adds, marks or lifts a hold, and it never clears a mark. It puts the client on the retry list.
- **A mark** is the state of a held row that a complete read no longer supports. It reads "uCRM no longer shows the tag" or "…this number". **A marked row still holds its number** until a staff member releases it.
- **The retry list** holds the clients whose last read failed or was UNKNOWN.
- **National form** is a leading 0 then nine digits, or nine bare digits (`R/lib/PhoneNumber.php:57-58`).
- No client, name or phone number appears in this document.

---

## XT.1 The answer

**Yes, and most of it exists.**
- Part X (5.18.107) has been live on Uganda since 30 Nov (`docs/07-change-control.md:17273`, `:17281`).
- For a number on its list, Part X already does what the owner asks. AI setup's note names the reply, the follow-up, the offer and the win-back, what still goes, and who is told (`R/tabs/engage/wa_ai_setup.php:1158-1161`). The voice acknowledgement and the quote chase are in D76 §X.3's list (D76:894, :904), and §XT.4.7 lists every site. In all:
  - no AI reply, voice acknowledgement, follow-up, quote chase, offer or win-back;
  - invoices, receipts and reminders still go;
  - staff are told when the number writes in.
- What Part X lacks is a link from a uCRM tag to the numbers it should hold. It is keyed by phone, and its only writers are two admin screens (§XT.2.1).
- The plugin already reads a client's tags (`R/lib/StarlinkBlockService.php:1017-1076`). It also re-reads a client when uCRM reports a change (`R/webhook.php:2456-2489`).

**The design.** A second list, `wa_no_ai_tag`, holds the phones on a tagged client's own uCRM record that the converter accepts, under the keys the plugin's own `CustomerIdentity::phonesOf` reads ("Every phone a client record carries, wherever uCRM happens to put it"): top-level `phone`, `mobile` and `telephone`, and each contact's `phone` and `mobile` (`R/lib/CustomerIdentity.php:197-212`). Every place that reads Part X's list reads this one too, with Part X's effect on the customer (XT-D4).

The tag reaches the plugin in three ways, and no other (XT-D3):
1. **uCRM's change notices.** `client.edit` and `client.add` already re-read the one client; a new step applies that read (§XT.4.3).
2. **The retry list.** A small job reads again any client whose read failed or was UNKNOWN (§XT.4.4).
3. **"Check this client now".** A staff button on the AI setup screen (§XT.4.8).

The rest of the design:
- While any client has waited on the retry list for more than 2 hours, staff get one alert a day (§XT.4.10).
- **Nothing lifts a hold by itself** (XT-D1). When a complete read no longer shows the tag, or a held number, the row is marked. A staff member checks uCRM and presses Release.
- Staff rows on Part X's list are never touched. One thing changes for a number a tag row also holds: its alert goes to the line owner, else central, never to the lead's salesperson (§XT.4.8; XT-O3, put to the owner).
- uCRM is never called while a message is being answered.

**What it cannot promise.**
- **A tag change that uCRM does not notify is learnt only by the button.** That covers two cases:
  - a notice lost while the plugin was down or unreachable. Whether uCRM redelivers is UNVERIFIED (`docs/45-crm-notification-communication-audit-2026-09-30.md:361`);
  - every client tagged before the switch is turned on (§XT.4.14).

  Nothing alerts on a notice that never came. Whether uCRM notifies a tag change at all is reading N-XT5. If it does not, the design goes back to the owner.
- **A client whose notice arrives while the plugin cannot read uCRM is not held until a read succeeds.** It is retried, and staff are alerted after 2 hours (§XT.3).
- **XT-D2's accepted risk.** A phone in national form, typed without its country code, becomes a Uganda number, as the converter reads it (`R/lib/PhoneNumber.php:57-58`).

  If such a phone really belongs to another country, the number held is someone else's. That number gets no AI reply, and staff are told when it writes in. The tagged client writes from their real number and is answered, just as they would be if the phone were not read at all.
- **A limit of the converter, not an owner's decision: 11 or more digits with no `+` or `00` are read as already carrying a country code, and kept as typed** (`R/lib/PhoneNumber.php:53-55`), as they are for Part X's staff entries. XT-D2 asked only about national form, and this case is read the same under either answer. If such a phone is a foreign national number, the number held is someone else's, with the outcome above. The remedy is the phone corrected in uCRM, with its country code, then Check. N-XT4 counts the form.
- **A limit of the converter: a foreign number written with its trunk 0 after the country code (`+254 0…`, for example) is stored with the 0 and never matches.** The converter drops that 0 only after the install's own dial code (`R/lib/NoAiList.php:62-69`) and keeps another country's number as typed (`:70`). The sender's digits are compared exactly (§XT.4.5; `R/evo_webhook.php:244-246`), so the tagged client is answered, and nothing is refused or listed. Part X's staff entries follow the same rule, but there staff see the stored form after saving (D76:850); a tag row is written with nobody watching. So the screen flags every tag row that is not a Uganda number (§XT.4.8), and N-XT4 counts the form. The remedy is the phone corrected in uCRM, then Check; or, once the client writes in, the Inbox toggle on that chat, which adds the number the client writes from (`R/includes/api/api_whatsapp.php:83`).
- **Not held: a number that is not on the client's uCRM record under a key §XT.4.2 reads, or a phone the converter refuses.** Which keys this uCRM fills is UNVERIFIED (N-XT2, N-XT4). A client whose WhatsApp number sits only under another key, such as `contacts[].phones[]` (which `ClientSearchIndex` falls back to: `R/lib/ClientSearchIndex.php:74-82`), is answered from it, and is listed only when no phone was read at all.
  - Refused phones are listed by client id (§XT.4.8).
  - Part X's own `add()` refuses the same phone (`R/lib/NoAiList.php:130-131`).
  - The remedy is one of two acts. Correct the phone in uCRM and press Check. Or, once the client writes in, press the Inbox toggle on that chat. The toggle adds the number the client writes from, as international digits (`R/includes/api/api_whatsapp.php:83`).
- **Removing the tag does not turn the assistant back on by itself** (XT-D1).

**Today, with no code:** add the number on Engage → WhatsApp → AI setup → "Numbers the assistant never answers" (`R/tabs/engage/wa_ai_setup.php:1156-1169`). It works at once, and it stays valid after Part XT ships.

---

## XT.2 What exists to build on

### XT.2.1 Part X's list (migration 092)

**The table** `wa_no_ai` (`R/migrations/092_wa_no_ai.sql:13-28`) has these columns:
- `phone`: international digits, no `+`, 10–15 digits, no leading 0 (`:23`);
- `reason`;
- `added_by`, which is required (`:25`);
- `added_at`, `active`, `lifted_by` and `lifted_at`.

Its rules:
- one active row per number (`:29`);
- rows are never deleted (`:31-32`);
- what was added is fixed (`:33-34`);
- a row is lifted once and stays lifted (`:35-37`);
- a self-check of 5 objects (`:48-50`), and the trigger-body rules at `:5-10`.

It has no client or tag column (`R/migrations/092_wa_no_ai.sql:13-28`).

**The converter:**
- it refuses a blank entry (`R/lib/NoAiList.php:53`), and anything `PhoneNumber::international` cannot read (`:55-58`);
- for Uganda, it drops a 0 after 256 and refuses any other length (`:62-67`);
- it keeps another country's number as typed (`:70`).

`PhoneNumber` reads a phone this way (`R/lib/PhoneNumber.php:44-58`):
- `00…` and `+…` are international;
- 11 or more digits are international, kept as typed;
- a leading 0 plus nine digits, or nine bare digits, are national;
- anything else is refused.

The AI setup form passes what staff type to the converter through `add()` (`R/tabs/engage/wa_ai_setup.php:321`).

**Matching is exact.**
- `listedId()` (`:89-98`) strips non-digits and requires equality with an active row. It throws when the list cannot be read.
- `anyActive()` (`:101-106`) has one caller, the win-back (`R/lib/WinBack.php:109`).
- `activePhones()` (`:109-116`) has one caller, the watchdog (`R/cron/wa_watchdog.php:87`).

**The writers.**
- `add()` is idempotent, refuses a blank `by`, and runs the converter (`:122-144`).
- `lift()` works by row id (`:147-154`).
- They are called only from the AI setup screen (`R/tabs/engage/wa_ai_setup.php:305-340`) and the Inbox toggle (`R/includes/api/api_whatsapp.php:43-92`). Both are in effect admin-only (`R/lib/WhatsAppAccess.php:55-63`, `:82`, `:103-110`).

### XT.2.2 How Part X alerts

`NoAiAlert::listed` (`R/lib/NoAiAlert.php:48-59`):
- its key is `no_ai:<row>` (`:36-40`);
- its cooldown is `no_ai_alert_cooldown_hours`, default 3 (`:24-34`);
- from `onDead`, it goes to the central number (`:56`).

Otherwise `recipient()` (`:78-113`) takes the first of these that applies:
- the line owner, when the channel registry is on (`:81-87`);
- the conversation's stored lead (`:91-96`);
- `LeadMatcher::find`, the first open lead whose last nine digits match (`:97-100`; `R/lib/LeadMatcher.php:27-48`);
- the central number.

**The stored lead link is not exact either.**
- `AiLeadService::capture` falls back to `LeadMatcher::findIndex` on the last nine digits (`R/lib/AiLeadService.php:168-169`, `:210`).
- Two staff link actions match the same way (`R/api/index.php:1091-1093`; `R/includes/api/api_leads.php:354-358`).

A held number is never handed over, so its chat is never marked "Needs Reply" (D76:899, :954). There is no switch: "The list itself is the switch" (D76:988).

### XT.2.3 How a client's tags reach the plugin

**The VIP precedent** reads `tags` from a fresh record whose `id` is the client's, else from the cache (`R/lib/StarlinkBlockService.php:1017-1076`, `:1036-1043`).
- It matches first by the id `starlink_block_vip_tag_id`, then by name.
- The default id is 84, a tag on South Sudan's CRM (`R/docs/00-MUST-READ-DISHNET-PLATFORM.md:88-90`).
- Tag ids are per CRM, so Part XT has no built-in id.

**`client.edit`:**
- It re-reads the client and never trusts the posted body (`R/webhook.php:2466`).
- `whVerified` catches only null. It then answers 200 "skipped" (`:697-703`).
- The cache and the index are refreshed only when the answer's `id` is the client's (`:2467`).
- The comment says tag changes become "visible immediately". That is an assumption (`:2461-2465`).
- It returns early when no KYC application matches (`:2500-2503`), so new logic sits before that.

With a KYC application, `client.edit` sends messages only on lead conversion: `$isNowLead = $client['isLead'] ?? true; $converted = $wasLead && !$isNowLead` (`:2531-2533`).
- **An absent `isLead` counts as a lead. Only an `isLead` that uCRM returns as false sends.**
- "Lead Converted!" goes to the registering agent, if they have a phone (`:2552`, `:2558`).
- "Welcome to DishNet!" goes to the customer, if a phone is present (`:2566`, `:2572`).
- Regular to lead sends nothing (`:2577-2581`).

**`client.add`:**
- re-reads the client (`:925`) and upserts the index (`:928`);
- checks for a duplicate phone and alerts the admin (`:937-973`);
- sends the welcome (`:975-1017`);
- may reserve an e-mail identity (`:1024-1040`).

The existing `client.delete` and `client.archive` block handles e-mail identities and reads no tag (`:3896-3930`).

**Delivery:**
- the endpoint takes "Any event" (`docs/07-change-control.md:963-969`);
- production shows `edit` firing when a client is created (`:957-960`);
- whether adding a tag fires `edit` is UNVERIFIED (N-XT5), and so is redelivery (`docs/45-…:361`);
- uCRM events are handled inside the request. Only Splynx events are queued (`R/webhook.php:767-782`).

**`CrmApiClient`:**
- its default timeout is 30 s (`R/lib/CrmApiClient.php:463`), and `withTimeouts()` gives a shorter clone (`:94-101`);
- it never retries;
- a transport error, and any status of 400 or more, 404 included, return null (`:486`, `:488`);
- a 2xx answer that is not JSON returns `['raw' => …]` (`:489`);
- `{}` and `[]` both decode to an empty array (`:487`).

**Master:**
- It runs on uCRM's heartbeat of about five minutes, with a 300 s budget (`R/cron/master.php:105-110`).
- It stops dispatching at its deadline, but it never stops a job that is already running (`:327-332`; `R/lib/JobBudget.php:5-9`).
- A Uganda job behind a switch is one line in the job table (`R/cron/master.php:308-311`; for example `quote_chase` at `:308`). The dispatch loop reads its `uganda` and `flag` keys at `:336-342`.
- Intervals carry the heartbeat margin: 240 gives a cadence of about 300 s (`:299-301`, `:306`).

### XT.2.4 Phone to client, and the latent `attributes` defect

**Part XT goes from a client to its own phones, never from a phone to a client.** None of the loose matchers is used. The manifest warns that loose matching "can identify the WRONG customer" (`R/manifest.json:124-126`). The loose matchers are:
- `LeadMatcher` (`R/lib/LeadMatcher.php:27-60`);
- `client_search_index.phone_norm LIMIT 1`;
- the `phone_tail` and `bulk_rematch` links (`R/cron_wa_sync.php:216-226`).

**The latent defect.** Three readers take tags from `attributes` first. Two read `attributes ?? tags ?? clientTags`, and one reads `attributes ?? clientTags ?? tags`:
- `R/lib/StarlinkBlockBridge.php:304`;
- `R/includes/api/api_crm_misc.php:2412`;
- `R/tabs/admin/starlink_suspensions.php:252`, the second order.

Elsewhere `attributes` means uCRM custom attributes (`R/lib/EfrisInvoiceMapper.php:324`; `R/lib/PluginQuotePdf.php:111`). This is recorded, not fixed here. **Part XT never reads `attributes`**; it reads only the field N-XT2 names.

---

## XT.3 The options, and the failure direction

- **A, ask uCRM on every message: rejected.**
  - Failing closed silences every Uganda customer after a 30 s wait (`R/lib/CrmApiClient.php:463`).
  - Failing open answers tagged clients exactly when uCRM cannot be read.
  - It also resolves a phone to a client on every message.
- **A′, read the tag from the identity the worker fetches (`R/workers/AiReplyWorker.php:543`): rejected.** It runs after "typing…" (`:313`, `:321`). It misses the voice acknowledgement, media, follow-ups, quote chase, offers, win-back and the watchdog.
- **B, put tag rows in `wa_no_ai`: rejected.** One active row per number (`092:29`) means:
  - a staff row and a tag row cannot coexist;
  - two tagged clients cannot share a number;
  - untagging would lift what staff meant to keep.
- **D, use the conversation's uCRM link or the cache: rejected.** The links come from loose matchers, and the cache is partial (`R/cron_sync.php:184-206`; `R/lib/ClientInvoiceCacheRefresher.php:134-154`).
- **C, a second list that software only adds to and marks: chosen.**
  - Part X's table, screens and meaning are unchanged.
  - Every site already reads through `NoAiList` or one SQL line, so the effect is identical.
  - uCRM stays off the message path.
  - Staff entries and tag entries are independent.

**The failure direction.** The tag takes effect from the last complete read of the client. Adding late is the only unsafe delay. Lifting late only keeps a client held longer, which is why nothing lifts by itself.
1. **The message path reads only local tables.** If they cannot be read, each site does what Part X does today (§XT.4.7, column "List unreadable"; D76:955-987).
2. **UNKNOWN changes no hold.** Each of these is UNKNOWN:
   - null: a transport error, or any status of 400 or more, 404 included;
   - `['raw' => …]`;
   - `{}` or `[]`;
   - a record of another id;
   - a record without its tag list or its contacts;
   - a contact that is not an object, or a phone key that holds neither null nor a string. An absent phone key is no number, not UNKNOWN.
3. **The plugin's reads can fail while staff still tag clients in uCRM's own screens.** The causes include a revoked key, a timeout, a rate limit, or a proxy that answers empty. Such a client is held only once a read succeeds.
4. **Marking cannot give a tagged client AI replies.** At worst, these mark rows, and a marked row still holds:
   - a deleted or renumbered tag;
   - a reshaped tag field;
   - an empty tag object on a record that carries a contact (`R/lib/CrmApiClient.php:487`; §XT.4.2 step 6).

**Not covered.**
- If master does not run, nothing is retried or alerted.
- With `alert_whatsapp` empty, an alert is recorded and not sent (`R/lib/AlertService.php:64-69`).

The screen still shows the state.

---

## XT.4 The design in detail

### XT.4.1 Data: one migration, four new tables (092 untouched)

**The migration number.** It takes the next free number in 5.18.109: **094**, if Part H's `wa_price_hi` is 093 (`wip/design-5.18.107/77-uganda-price-hi-same-day-leads-5-18-108-draft.md:122`).
- It is dark and additive, like 089–092.
- It follows 092's trigger-body rules (`092:5-10`).
- Its self-check row in `_schema_checks` (`092:39-50`) expects **11** objects: four tables, two indexes and five triggers.

"A staff actor" below means this CHECK: `x GLOB 'staff #[1-9]*' AND substr(x, 8) NOT GLOB '*[^0-9]*'`.

**`wa_no_ai_tag`**, one row per tagged client and number:
- `id` INTEGER PK AUTOINCREMENT;
- `crm_client_id` and `tag_id`, INTEGER NOT NULL, CHECK > 0;
- `phone` TEXT NOT NULL, with 092's CHECK (`092:23`);
- `added_by` NOT NULL: `ucrm-webhook`, `ucrm-retry`, or a staff actor (from Check);
- `added_at`;
- `mark`: NULL, `tag_removed` or `number_removed`. `marked_at` is set exactly when `mark` is (CHECK);
- `active`, 0 or 1, default 1;
- `lifted_by` and `lifted_at`: both NULL while the row is active, and both set once it is lifted. `lifted_by` must be a staff actor.

Its indexes:
- `idx_wnat_client_phone`, UNIQUE (`crm_client_id`, `phone`) WHERE active = 1. Two tagged clients may share a number, each with its own row.
- `idx_wnat_phone` on (`phone`) WHERE active = 1.

Its triggers:
- `wnat_never_deleted`, as `092:31-32`;
- `wnat_identity_fixed`: BEFORE UPDATE OF `id, crm_client_id, tag_id, phone, added_by, added_at`;
- `wnat_lifted_frozen`: BEFORE UPDATE WHEN `OLD.active = 0`, **with no column list**. A lifted row, its mark, and any column a later migration adds all stay as they are. This closes the gap in 092's named column list (`:35-37`).

**The CHECK on `lifted_by` constrains its form, not its author.** Any code could write `staff #1`. What keeps lifts manual is that no writer except Release is coded to set `active = 0`. A test proves the active count falls on no other path (§XT.4.12).

**`wa_no_ai_tag_pending`, the retry list.** It holds no phone and no name.
- `crm_client_id` INTEGER PK, CHECK > 0;
- `first_failed_at` NOT NULL;
- `last_tried_at`;
- `tries`, at least 0;
- `last_error`, one of `no_connection`, `not_found`, `http`, `not_the_record`, `incomplete` or `local`.

A client leaves the list in only two ways: a complete read of it is applied, or a staff member stops retrying it.
- **Never on a 404.** A wrong base URL or a misrouting proxy answers 404 for every client, and a negative result needs a positive control (CLAUDE.md, "Credible evidence").
- **Why a table and not the event queue:** a queued event goes `dead` after `max_attempts` (`R/lib/EventBus.php:244-262`).

**`wa_no_ai_tag_stops`, the record of "Stop retrying":**
- `id` PK;
- `crm_client_id`, above 0;
- `last_error`, as above;
- `stopped_by`, a staff actor;
- `stopped_at`.

`wnats_never_updated` and `wnats_never_deleted` refuse any UPDATE or DELETE. Stopping deletes the pending row and inserts the stop in one transaction. So a later failed read of that client puts it back on the retry list.

**`wa_no_ai_tag_unheld`**: what a tagged client's last complete read could not hold. It holds no phone and no name.
- `crm_client_id` PK, above 0;
- `refused`, at least 0;
- `no_phone`, 0 or 1;
- `seen_at`;
- CHECK `refused > 0 OR no_phone = 1`.

Only `applyClient` writes or deletes it. It is a working list, not a record.

### XT.4.2 The one per-client rule, `NoAiTagSync::applyClient(array $client, int $expectedId, string $by): array`

The webhook, the retry job and Check all call this function. It runs in one transaction per client.

1. **Gates.** It acts only when all three hold, and otherwise does nothing:
   - the install is Uganda (`StaffJobsGate::applies`, `R/lib/StaffJobsGate.php:18-35`);
   - `no_ai_tag_enabled` is on;
   - `no_ai_tag_id` is a positive integer.
2. **A complete read, or UNKNOWN.** On UNKNOWN, the caller puts the client on the retry list (§XT.4.3–4). A complete read needs all three of these:
   - **(a)** `$expectedId > 0` and `(int)($client['id'] ?? 0) === $expectedId`. This stops `['raw' => …]`, which passes `whVerified`. It also stops an empty answer, which has no id. The cache refresh uses the same test (`R/webhook.php:2467`).
   - **(b)** The tag field N-XT2 names (expected: `tags`) is present and is a list (keys 0…n−1, `[]` included). Each element is an object with an integer `id`. `attributes` is never read. Whether this uCRM sends the tag field and `contacts` when they are empty is UNVERIFIED. N-XT2 reads a tagged client, whose tag field is present by construction, so N-XT2b reads a client with no tag and no contact. **If either field is omitted when empty**, this rule makes every notice of such a client UNKNOWN: it joins the retry list, is named in the 2-hour alert, and buries a tagged client's real failure among clients that carry no tag. Step 2 then changes before the build, and the change goes back to the owner.
   - **(c)** `contacts` is present and is a list, and each contact is an object. The phone keys are the five `CustomerIdentity::phonesOf` reads (`R/lib/CustomerIdentity.php:197-212`): top-level `phone`, `mobile` and `telephone`, and each contact's `phone` and `mobile`. Each is optional: an absent key gives no number, and the read stays complete, because requiring a key would make every record UNKNOWN for a key this uCRM never sends. A key that is present must hold null or a string, or the read is UNKNOWN (`incomplete`). `contacts[].phones[]`, which `ClientSearchIndex` falls back to (`R/lib/ClientSearchIndex.php:74-82`), is not read. If N-XT2 or N-XT4 shows that this uCRM uses it, the build reads it too (XT-O6).
3. **The tag state.** The client is **TAGGED** when an element's `id` equals `no_ai_tag_id` as integers. Otherwise it is **UNTAGGED**.
   - The name decides nothing.
   - A name other than `no_ai_tag_name` (trimmed, case-insensitive) is noted in the log line and in Check's result.
4. **The numbers.**
   - A null or blank phone is no number.
   - Every other phone, under every key step 2(c) reads, goes through the converter with the install's tenant. So national form becomes a Uganda number (XT-D2), exactly as a staff entry on AI setup does. The same phone under two keys is one number.
   - The accepted numbers form the set S. A refused phone is counted.
   - No number is ever logged.
5. **TAGGED.**
   - An active row is added for each number of S that has none. A unique-index conflict counts as done.
   - The mark is cleared on each active row whose number is in S.
   - The client's other active rows are marked `number_removed` **only when S is not empty and no phone was refused**. Two cases mark nothing:
     - **a refused phone**, because it may be the same number mistyped;
     - **an empty S with nothing refused.** This is UNKNOWN for marking, and it marks nothing. It may be a real client with no phone. It may also be a `contacts` of `{}`, which the decoder cannot tell from `[]` (`R/lib/CrmApiClient.php:487`). **So one TAGGED answer can never mark every row of a client.** An UNTAGGED one can (step 6). The read is otherwise complete, so the client leaves the retry list. It is listed as `no_phone`, and the next notice or Check reads it again.
   - The client's `wa_no_ai_tag_unheld` row is written when a phone was refused or `no_phone` holds. Otherwise it is deleted.
6. **UNTAGGED.** Every active row of the client is marked `tag_removed`, and its unheld row is deleted. **One exception: when the tag field is empty, the rows are marked only if `contacts` holds at least one contact.** An empty tag field may be a real `[]` or a `{}`, which the decoder cannot tell apart (`R/lib/CrmApiClient.php:487`), and the contact is the positive control that the record is a real client's. With an empty tag field and no contact, the answer is UNKNOWN for marking: nothing is marked and its unheld row is kept as it was; the read is otherwise complete, so the client leaves the retry list; and Check's result says "untagged, nothing marked: no tag and no contact". The rows still hold. The ambiguity is accepted here, and not for `contacts` (step 5), because a real untag of a client whose only tag was this one answers an empty tag field, and it must be able to mark. A tag field that lists other tags is its own control.
7. **It never lifts.**
   - A mark is set or cleared only by `UPDATE … WHERE id = ? AND active = 1`.
   - `marked_at` changes only when the mark changes.
   - `wa_no_ai` is never read or written here.
   - A complete read takes the client off the retry list in the same transaction.

### XT.4.3 The webhook path

**Where it goes in `R/webhook.php`:**
- **In `client.edit`**, the read at `:2466` becomes `whVerified('client', $clientId, NoAiTagSync::noteRead(…, $clientId, $crm->get("clients/{$clientId}")))`.
  - `NoAiTagSync::onWebhook(…, $client, $clientId)` runs after the cache refresh (`:2467-2489`).
  - It runs **before** the KYC lookup and its early return (`:2491-2503`).
- **In `client.add`**, the same pass-through wraps `:925`, and `onWebhook` runs after the index upsert (`:928-929`).
- No extra uCRM call is made.

**What runs, in order:**
1. **A null read.** `noteRead` puts the client on the retry list before `whVerified` answers 200 "skipped", and returns the read unchanged. The error is `no_connection`, `not_found` or `http`, from `getLastError()` (`R/lib/CrmApiClient.php:333`).
2. **`onWebhook` calls `applyClient(…, 'ucrm-webhook')`.** The client goes on the retry list in either of two cases:
   - the read is UNKNOWN (`not_the_record`, which includes an empty answer, or `incomplete`);
   - the call throws, a locked database included (`local`).
3. **Recording the retry is its own statement, in its own try.** If even that fails, one `whLog` line is written without a number, and nothing else happens.

**What does not change.**
- The webhook's answer never changes.
- Part XT does nothing on `client.delete` or `client.archive` (XT-O8).

**The latency is seconds, if uCRM sends `edit` when a tag is added** (N-XT5). Whether removing a tag fires `edit` decides only how soon a mark appears.

### XT.4.4 The retry job

**The job.** `no_ai_tag_retry` in `R/cron/master.php`, with `'interval' => 240, 'uganda' => true, 'flag' => 'no_ai_tag_enabled'`. It goes in the 5.18.104 block, immediately before `offers_send`, which stays last (`:307`, `:311`).

**Each run, in this order:**
1. **The budget, before anything else.** A job in this block is to ask before any work that waits on the network, so that it does not carry a cycle past `master_budget_seconds` (`R/lib/JobBudget.php:5-9`; `R/cron/master.php:304-305`). An alert is a WhatsApp send, so it is counted in B, as `quote_daily_list` counts its own send (`R/cron/quote_daily_list.php:9-10`, `:44`; `R/lib/QuoteDailyList.php:447`). `JobBudget`, as the code defines it (`R/lib/JobBudget.php:14-20`):
   - `seconds(own, deadline, now) = max(0, min(own, deadline − now))`;
   - `mayStart(until, inflight, now = time()) = now + inflight ≤ until`.

   At the start of the run it takes `start = time()`, `B = JobBudget::seconds(60, $_m_deadline, start)` and `until = start + B`. Every GET uses `withTimeouts(5, 20)`, so a GET lasts at most 20 s (`R/lib/CrmApiClient.php:98`, `:463`).
   - **B < 20: the run is deferred.** It sends no alert, makes no GET and writes one log line. `quote_chase` defers only at 0 (`R/cron/quote_chase.php:40-45`); this job also defers when one GET cannot fit.
2. **The alert checks** (§XT.4.10). Their conditions are local reads. Each send starts only while `mayStart(until, 20)` holds, read from `time()`. 20 s is what `QuoteDailyList::SEND_S` counts for one AlertService send (`R/lib/QuoteDailyList.php:65-66`, `:447`). It is a count, not a bound: `sendText` can retry a connection that never completed (`R/lib/EvolutionApiService.php:871-879`), as in the daily list. A send not started is not recorded, so its key's cooldown does not begin, and a later run with budget sends it. A send happens at most once a day per key.
3. **The GETs.** The job reads the retry list, least recently tried first.
   - **The first GET is checked with `mayStart(until, 20, start)` when the run started no alert send.** (A send is a call to `AlertService::notify`, whatever it answers, a cooldown included, so the test is deterministic.) That is true for every B ≥ 20, so a clock that has moved past `start` cannot refuse it. After a send, the first GET is checked from `time()`, as the later ones are.
   - **Each later GET starts only while `mayStart(until, 20)` holds**, read from `time()`.
4. **One `GET clients/{id}` per client, and each client at most once per run.**
   - A complete read is applied (`applyClient($row, $id, 'ucrm-retry')`), and the client leaves the list.
   - Anything else keeps the client, a 404 or an empty answer included. It gets `tries` + 1, `last_tried_at` and `last_error`.
5. **One log line** (§XT.4.11).

**The arithmetic, in whole seconds.**
- `time()` truncates. Take a GET that starts while `time()` = t, with t + 20 ≤ until. It ends before t + 1 + 20, which is at most until + 1.
- With no alert sent, the first GET starts before `start + 1`, so it ends before start + 21, which is at most until + 1. After a send, the first GET is checked from `time()`, as in the line above.
- **So every GET ends before `until + 1`.**
- With B = 60, GETs start while `time()` ≤ start + 40. That is at most three if each takes the full 20 s and no alert was sent, and more if they return sooner.
- With 20 ≤ B < 40, the first GET starts. Others start only while `time()` ≤ start + B − 20.

### XT.4.5 The matching rule

- The sender's number is the webhook's international digits: `senderPn`, else `remoteJid` (`R/evo_webhook.php:244-246`).
- It is compared by **exact string equality** with `wa_no_ai_tag.phone` among active rows. There is no last-9 rule, no `LIKE` and no country guessing.
- A sender with no number is skipped before any hold (`:247-253`; `R/lib/EvolutionApiService.php:786-791`).

### XT.4.6 Add, mark and release

| Event | Result |
|---|---|
| The tag is put on a client | A row for each phone §XT.4.2 reads that the converter accepts: at once by the webhook, if N-XT5 confirms; otherwise only when a staff member presses Check |
| … while the plugin cannot read uCRM, or the webhook's apply fails | The client goes on the retry list, which every run that is not deferred reads again. After 2 h, one alert a day |
| The tag was put on before the switch went on, or its notice was lost | **Not held until a staff member presses Check** (§XT.1) |
| A number is added to, removed from or changed on a tagged client | At the next complete read, a new row is added. The old row is marked "uCRM no longer shows this number", unless a phone was refused or no phone is left; then the client is listed |
| The tag is removed | At the next complete read, every row of the client is marked "uCRM no longer shows the tag", unless the tag field is empty and the record carries no contact (§XT.4.2 step 6). **The rows still hold** |
| A staff member presses Release | After the confirmation, the row gets `lifted_by = staff #N`. The number is answered from its next new message, unless another row or a staff row holds it. If the client still carries the tag, its next complete read adds a new row, and the confirmation says so |
| The client is tagged again before release | Its next complete read clears the mark |
| Two tagged clients share a number | Two rows. The number is held until both are released |
| A tagged and an untagged client share a number | Held (XT-O5) |
| Staff added the number on Part X's list too | Both hold it, and releasing either row leaves the other. The alert follows the tag's rule: the line owner, else central, without Part X's salesperson step (§XT.4.7, §XT.4.8; XT-O3) |
| The client writes from a number not on its uCRM record under a key read, its phone is refused, or its foreign phone carries a trunk 0 after the country code | **Answered** until staff correct uCRM and press Check, or press the Inbox toggle on the chat (§XT.1) |
| The client is archived or deleted in uCRM | **Its rows stay held, unmarked.** Part XT does nothing on `client.delete` or `client.archive` (`R/webhook.php:3896-3930`), so nothing in Part XT reads the client again because of the archive or delete. A later `client.edit` for it re-reads it through §XT.4.3, and so does Check; whether uCRM sends an `edit` when it archives a client is UNVERIFIED. Staff release the rows. If uCRM answers that Check with an error, the read is UNKNOWN, and the client waits on the retry list until a staff member stops retrying it. What uCRM answers for an archived or deleted client is UNVERIFIED (XT-O8) |
| The tag is renamed | Still held. The log and Check show the other name |
| The tag is deleted, or recreated under a new id | Rows are marked only for clients whose notice arrives; whether one arrives per client is UNVERIFIED. Nothing is released. The many-marks alert goes at two clients in a day (§XT.4.10). The owner sets the new id, or staff release the rows |
| `no_ai_tag_enabled` is turned off | The writers stop, and the rows still hold. Staff release them row by row (XT-O10) |

**After a release, the assistant answers only the next new message.**
- Closed follow-ups stay closed.
- A quotation held `chase_hold='no_ai'` is never chased again (`R/lib/QuoteChase.php:101`; D76:3145).

### XT.4.7 The holding sites: exactly Part X's effect on the customer (XT-D4)

`R/lib/NoAiList.php` keeps `listedId()`, `anyActive()` and `activePhones()` for the staff list only. It gains three readers:
- **`held(string $phone): ?array`** compares exact digits over both tables. It **throws** when either table cannot be read. It returns null, or `['staff' => N|null, 'tag' => M|null, 'client' => C|null, 'mark' => …]`. A marked row holds exactly as an unmarked one.
- **`heldClient(int $clientId): ?array`** returns the active tag rows of one client, by its exact id.
- **`heldPhones(): array`** returns both tables' active phones. It throws when either table cannot be read.

**The alert rule.** Whenever `held()` returns a `tag` id, the alert is the new `NoAiAlert::tagged` (§XT.4.8), never `listed()`. That holds whichever list's row it finds first, and whether or not a staff row also holds the number. So no number that a tag row holds reaches the stored lead link or `LeadMatcher`. **This is where Part XT differs from Part X**, whose alert also tries the lead's salesperson (§XT.4.8, XT-O3).

| Site | Source | Part X's effect for a held number | List unreadable (unchanged) | Part XT |
|---|---|---|---|---|
| Arrival, step 8b1 | `R/evo_webhook.php:392-421` | one `wa.no_ai_alert` event | no alert; one log line (`:418-420`) | `held()`. The event carries `no_ai_tag_id` whenever a tag row holds the number, else `no_ai_id` |
| AI reply | `R/workers/AiReplyWorker.php:247`, `:2060-2072` | settled done; no model call; nothing sent | throws; the attempt is counted | `held()` |
| The alert event | `:2075-2089` | the alert under `no_ai:<row>` | — | Accepts either id; `no_ai_tag_id` goes to `tagged()`. An event with neither is still dropped (`:2082-2084`) |
| `onDead` | `:2092-2109`, `:2048-2054` | no hand-over; one central alert | central `no_ai_unreadable:conv:<id>` | `held()`. With `tag` set, `tagged()`, with the same `$central` flag |
| Voice acknowledgement | `:2112-2126` | skipped | skipped | `held()` |
| Voice notes | `R/workers/MediaWorker.php:380-406` | no `Handover::escalate` | central `no_ai_unreadable:media:<id>` | `held()` |
| Follow-up scan | `R/cron/followup_scan.php:85` | left out in the SQL | the statement fails; nothing is opened | A second `NOT EXISTS (SELECT 1 FROM wa_no_ai_tag t WHERE t.active = 1 AND t.phone = c.phone)` |
| Follow-up send | `R/cron/followup_send.php:177-193` | the draft is closed | the draft is held | `held()` |
| Quote chase | `R/lib/QuoteChase.php:110-116`, `:393-401`, `:409-416` | `chase_hold='no_ai'`, never chased again | the quotation waits | `held() !== null` |
| Offers | `R/lib/OfferAudience.php:175` | excluded | `audience_unreadable:no_ai` stops the start and the send | The exact set; see below |
| Win-back | `R/lib/WinBack.php:59-74`, `:103-114` | skipped; it reads only the first contact phone (`:61-63`) | skipped | `noAiHold($phone, $clientId, $client)`; see below |
| Watchdog | `R/cron/wa_watchdog.php:80-97` | not paged | nothing filtered; pages as before (`:93-94`) | `heldPhones()` |
| Part H's "Hi" gate 9 (5.18.109, if built; D76:901) | — | — | — | `held()` |

**Offers: tag rows bypass the loose fallback.**
- Part X's rows go through `$add` (`R/lib/OfferAudience.php:147-158`). When `digits()` cannot read a value, `$add` falls back to its last nine digits (`:153-157`), and that loose set is matched at `:295`.
- `digits()` returns null for a stored 10-digit number. Such a number has no `+` and fewer than 11 digits, so it is read as national, at the wrong length (`:58-63`; `R/lib/PhoneNumber.php:53-58`).
- The converter does store such numbers. So the loose branch **is** reachable for a tag row.
- The tag rows are therefore read with `$col('no_ai', 'SELECT phone FROM wa_no_ai_tag WHERE active = 1')`, straight into the exact set, and never through `$add`. Each phone is put in with `$L['sets']['no_ai'][$p] = true`, when `$phone` is null or equals `$p`.
- A stored phone is already in the form `excludedBy` compares (`:281`, `:295`), and only Uganda numbers can be offered at all (`:281-282`).
- So the effect on every tagged number equals Part X's, and no untagged customer loses an offer to a last-9 match (CLAUDE.md: never match a phone loosely).
- Part X's own rows keep `$add`.

**The win-back's `noAiHold($phone, $clientId, $client)`** holds in four ways:
- when `held()` finds the converted number;
- when `heldClient($clientId)` finds a row of the client (the id is exact, `:46`);
- with the switch on, when the record the win-back already fetched (`:59`) is a complete read and TAGGED. That covers a tagged client with no row (all its phones refused, or its tag never noticed), with no extra uCRM call;
- the `unconvertible` rule, which still reads `anyActive()`, the staff list only (`:109`; XT-O13).

Part X's weakened copies (`R/tests/quote_followup/mutants_X.php`) are re-anchored, never deleted.

**Suppressed: exactly Part X's set.**
- no AI reply, typing indicator, voice acknowledgement or holding line;
- no hand-over from a voice note;
- no follow-up, quote chase, offer or win-back;
- no watchdog page.

**Still sent:** invoices, receipts and payment reminders, and anything staff send or trigger. That includes the `client.add` welcome (`R/webhook.php:975-1017`; D76:923).

### XT.4.8 What staff see

**The Inbox** (`R/tabs/engage/wa_inbox.php:581-603`; `R/includes/api/api_whatsapp.php:43-92`):
- **The status.** `wa_no_ai_status` also returns `source` (`staff`, `tag` or `both`) and, for a tag row, `client_id` and `mark`.
- **Held by the tag only.** A label, not a button, reads "🏷️ Assistant off: uCRM tag". When the row is marked, it adds "— uCRM no longer shows it; waiting for staff".
- **The label's title follows the mark:**
  - unmarked: "Client #C carries the uCRM tag "No Auto Reply". To turn the assistant back on, remove the tag in uCRM, then release the number on Engage → WhatsApp → AI setup.";
  - `tag_removed`: "Client #C carried the uCRM tag when this number was added; uCRM no longer shows it. Check uCRM, then release the number on AI setup.";
  - `number_removed`: "uCRM no longer shows this number on client #C. Check uCRM, then release the number on AI setup."
- **Held by both.** Today's staff button, plus the label.
- **`wa_no_ai_toggle`, `off:false`:**
  - **On a tag-only number**, it answers **409**: "The uCRM tag holds this number. Remove it from client #C in uCRM, then release it on AI setup." Nothing is lifted.
  - **On a number held by both**, it lifts the staff row (`:89-92`). Instead of today's "The assistant is on for this number again." (`:92`), it answers: "Removed from the list, but the uCRM tag still holds this number (client #C): the assistant stays off."
  - AI setup's message "Removed from the list. The assistant answers this number again." (`R/tabs/engage/wa_ai_setup.php:334`) gets the same check, through `held()`.
- **`wa_no_ai_toggle`, `off:true`**, on a tag-held number, adds a staff row under today's evidence rule (`:78-79`).

**The tag alert, `NoAiAlert::tagged`, is new, beside `listed`.**
- **The text:** "🔕 DishNet: <chat display name> (+number) wrote on WhatsApp (<channel>). The assistant is off for this number because the client carries the uCRM tag "No Auto Reply", so nobody has answered yet. Open Engage → WhatsApp → Inbox."
- **The key** is `no_ai_tag:<row>`. The cooldown is `no_ai_alert_cooldown_hours`.
- **The recipient is the line owner, else the central `alert_whatsapp`.** From `onDead`, it is central.
- **This differs from Part X's alert, on purpose.** Part X tells the line owner, else the lead's assigned salesperson (the stored link, else `LeadMatcher`), else central (`R/lib/NoAiAlert.php:78-113`; D76:938-943). The customer-facing effect is exactly Part X's; only the staff alert's recipient is narrower, because both lead sources can match on the last nine digits (§XT.2.2; CLAUDE.md: never match a phone loosely). It also covers a staff row whose number a tag row holds: that number's alert loses the salesperson step it has today. **The owner did not decide this.** XT-D4 as recorded says only that staff are told, so this is a refinement of XT-D4, put to the owner as XT-O3 (§XT.5).
- **How `NoAiAlert` changes.** The private `recipient()` (`R/lib/NoAiAlert.php:78-113`) gains a trailing `bool $byLead = true`. `tagged()` passes false, which skips the whole lead block (`:88-111`).
- **So it reads neither `wa_conversations.lead_id` nor `LeadMatcher`.** Either could reach another customer's salesperson, and a stored link may be older than the tag.
- Part X's rows that no tag row shares keep their rule (D76:942; XT-O14).
- **Part X's note on AI setup gains one sentence.** It says "the customer's salesperson is told when the number writes in" (`R/tabs/engage/wa_ai_setup.php:1159-1161`), which is untrue for a number a tag row also holds. It adds: "For a number the uCRM tag also holds, the line owner, else the central number, is told instead." With the removal message above (`R/tabs/engage/wa_ai_setup.php:334`), that is all that changes on Part X's part of the screen.

**Engage → WhatsApp → AI setup gains a part, "Held by the uCRM tag".** It sits under `R/tabs/engage/wa_ai_setup.php:1156-1190`, is admin-only, and checks the session token (`NoAiGuard::check`). It shows, in this order:
- **The state.** The switch, the tag id and its name, and who is told when a held number writes in: the line owner, else the central number, never the customer's salesperson.
- **Waiting for staff**, listed first.
  - Each marked row shows its +number, client # and since when, with a **Release** button.
  - The mark is worded as something to check: "uCRM no longer shows the tag on client #C — check the client in uCRM before releasing", or "uCRM no longer shows this number on client #C — check uCRM before releasing".
  - A banner shows when two or more clients were marked in the last 24 hours (§XT.4.10).
- **Waiting to be read.**
  - Each client on the retry list, by id, with since when, tries, its last error and **Stop retrying**. A `not_found` error reads "not found: archived or deleted?".
  - The clients past `no_ai_tag_read_fail_hours` come first.
  - Then the stops, each with who stopped it and when.
- **Tagged, not all held** (`wa_no_ai_tag_unheld`), by client id:
  - "N phone(s) refused by the converter — correct the phone in uCRM and press Check, or press the Inbox toggle on the chat the client writes from";
  - "No phone was read for this client (top-level phone, mobile or telephone, or a contact's phone or mobile) — nothing was marked; check uCRM".
- **The active rows:** +number, client #, added by and since when, each with **Release**. A row whose number does not start with the install's dial code is flagged: "Not a Uganda number; kept as uCRM has it. If a 0 follows its country code, it never matches a sender: correct the phone in uCRM and press Check, or press the Inbox toggle on the chat the client writes from."
- **The history:** the lifted rows, who lifted each, when, and the mark each carried.
- **Check this client now**, shown only while the switch is on.
  - The admin types a client id. The screen makes one `GET clients/{id}`, with `withTimeouts(5, 20)`.
  - It then runs `applyClient(…, 'staff #N')`.
  - It shows the result: tagged, untagged or unknown; the rows added and marked; the phones refused; and the tag's name, if it differs.
  - An UNKNOWN read puts the client on the retry list.

**Release asks for confirmation:** "Open client #C in uCRM first. Release only if the tag (or the number) is really gone. A tag deleted or renumbered in uCRM marks every tagged client it is noticed on that still carries a contact or another tag." On an unmarked row, it adds that the client carried the tag at its last read, so the next read will hold the number again.

**Every staff act is durable.** Each needs a staff id above 0 (`$retailer['id']`, as `R/tabs/engage/wa_ai_setup.php:318` reads it), and each is also logged:
- **Release** sets `lifted_by` on a row that is then frozen and never deleted;
- **Stop retrying** inserts a `wa_no_ai_tag_stops` row that is never changed or deleted;
- **Check** sets `added_by` on each row it adds. Its log line names the staff id and the client id, even when it adds nothing.

### XT.4.9 Configuration, scope and the switch

| Key | Default | Meaning |
|---|---|---|
| `no_ai_tag_enabled` | off | The switch for everything that reads uCRM for the tag. It is also master's `flag` |
| `no_ai_tag_id` | none | The tag id: 19, after N-XT1. The VIP default, 84, belongs to South Sudan's CRM (`R/lib/StarlinkBlockService.php:1036-1037`) |
| `no_ai_tag_name` | none | "No Auto Reply". Shown when uCRM gives the id another name. It decides nothing |
| `no_ai_tag_read_fail_hours` | 2 | Whole hours from 1 to 168 before a client waiting on the retry list is alerted |

**`tools/set_config.php`** gains these keys. It refuses to turn the switch on without a positive id and a name that is not blank (XT-O18).

**Uganda only, at every site:**
- the webhook path and the screen, through `StaffJobsGate::applies`;
- the job, with `'uganda' => true`;
- the readers, which are already Uganda-gated.

The migration runs everywhere and creates the tables empty. South Sudan never reads them.

**Behind the switch:**
- `noteRead` and `onWebhook`;
- the job (`R/cron/master.php:339-342`);
- Check;
- the win-back's read of the record it already fetched.

**Not behind the switch:** the local readers, the Inbox status, the screen, Release and Stop retrying. Turning the switch off must never release every hold at once.

**Why behaviour is unchanged until the switch is on.** Until then, nothing writes `wa_no_ai_tag`, and an empty, readable table holds nothing. This is Part X's own rule (D76:988).

**The trade.** A missing or unreadable table makes the readers throw, and each site then does what Part X does for an unreadable list. The deploy script refuses when the self-check row is missing, as 5.18.107's did for 092 (D76:961).

### XT.4.10 Failure rules and alerts

| Case | Result |
|---|---|
| `wa_no_ai_tag` cannot be read | `held()` and `heldPhones()` throw. Every Uganda AI reply is held and dies into one central alert per conversation, with no hand-over (D76:955-987). The watchdog filters nothing and pages. Step 8b1 logs one line |
| A read fails or is UNKNOWN, or `applyClient` throws | The client goes on the retry list. If even that write fails, one log line is written, and the client is held only at its next notice or Check |
| A 404, or an empty answer by id | UNKNOWN. The client is retried and never dropped |
| **A client on the retry list for longer than `no_ai_tag_read_fail_hours`, not stopped** | Listed first on the screen. **One central alert a day** (`AlertService::notify`, key `no_ai_tag_clients_unread`, cooldown 1440 minutes). It names the client ids, at most 10, then a count, each with its last error and tries. Text: "⚠️ DishNet: the "No Auto Reply" tag sync could not read uCRM client(s) #… for more than N hours (…). If one of them carries the tag, the assistant may answer them: add their number on Engage → WhatsApp → AI setup → Numbers the assistant never answers. The same screen lists them." **It never says uCRM is down.** The design reads no known-good client as a positive control, so each failure is reported as that client's |
| **Two or more clients marked in the last 24 hours** | A banner, and **one central alert a day** (key `no_ai_tag_many_marked`, cooldown 1440 minutes). It counts from `wa_no_ai_tag.marked_at`, whichever path made the mark (webhook, job or Check), and both kinds of mark. Text: "⚠️ DishNet: in the last day, N clients' "No Auto Reply" rows were marked because uCRM no longer showed the tag or a number. If nobody changed them, the tag may have been deleted or renumbered: check uCRM before releasing anything on Engage → WhatsApp → AI setup. Their numbers are still held." |
| A rollback to 5.18.108 | The old code ignores the new tables, so tag-held numbers get AI replies again. Staff rows are unaffected. The rollback note must say so |

**The limits of the alerts.**
- The job raises both alerts, inside its budget (§XT.4.4). So a master that does not run raises none, and a deferred run sends none until a later run has budget.
- With `alert_whatsapp` empty, `notify` records `no_alert_number` and sends nothing (`R/lib/AlertService.php:64-69`).

### XT.4.11 Log lines

None of these carries a phone number or a name.

- `[wa_no_ai_tag] row #N added for uCRM client #C (tag #T) by ucrm-webhook|ucrm-retry|staff #id`
- `[wa_no_ai_tag] row #N marked tag_removed|number_removed for uCRM client #C — waiting for staff`
- `[wa_no_ai_tag] row #N mark cleared for uCRM client #C (tagged again)`
- `[wa_no_ai_tag] row #N released by staff #id (mark: tag_removed|number_removed|none)`
- `[wa_no_ai_tag] client #C checked now by staff #id: tagged|untagged|unknown — added A, marked M, refused F[, tag named otherwise]`
- `[wa_no_ai_tag] client #C to read again (no_connection|not_found|http|not_the_record|incomplete|local)`
- `[wa_no_ai_tag] client #C: retrying stopped by staff #id`
- `[wa_no_ai_tag] retry run deferred: budget B s`, or `[wa_no_ai_tag] retry run: tried X, read Y, still waiting Z`
- the webhook's `whLog`: `no_ai_tag: client #C tagged|untagged|unknown — added A, marked M, refused F`
- the worker: `conv X: the assistant is off for this number (uCRM tag row #M, client #C) — not answered; staff alert …`

**The rows are the record of acts:**
- `wa_no_ai_tag`, which is frozen when lifted and never deleted;
- `wa_no_ai_tag_stops`, which is never changed or deleted.

### XT.4.12 Tests

The new files are `R/tests/quote_followup/XT_tag.php` and `R/tests/quote_followup/mutants_XT.php`. They are synthetic only: numbers from a fixed test range, and no real client.

**The assertions:**
- **The phone form (XT-D2).**
  - `+256…`, `00256…`, a 12-digit `256…`, `0…` with nine digits, and nine bare digits all store the same `256…`.
  - `+254…` is kept as typed. `+254`, then 0, then nine digits is stored with the 0, never equals a sender's digits, is neither refused nor listed, and is flagged on the screen (§XT.1).
  - An 11-digit string with no `+` is stored as typed. This is a limit of the converter, not XT-D2's risk (§XT.1), asserted so that it stays visible.
  - A refused phone is counted and listed, and never stored or logged.
  - A null or blank phone is no number.
- **UNKNOWN changes no hold, and puts the client on the retry list.** One case each:
  - null;
  - `['raw' => …]`;
  - `{}` and `[]`;
  - another id, or no id;
  - the tag field absent, not a list, or holding a bad element;
  - `contacts` absent or not a list;
  - a contact that is not an object, or a phone key holding neither null nor a string;
  - a 404.

  Also, a record with both `attributes` and `tags` is read from `tags` only. **Not UNKNOWN:** a contact with no phone key, and a record with no top-level phone key; each gives no number from that key. **Every key read:** a phone under each of the five keys of `CustomerIdentity::phonesOf` is held, and the same phone under two keys is one row.
- **The per-client rule:**
  - add, then an idempotent re-add;
  - `number_removed`, and none while a phone is refused;
  - **no mark when S is empty** while rows are held: `contacts` `[]`, `contacts` `{}`, or every phone null. The client is listed `no_phone`. **Positive control:** the same client with one other number does mark the missing one;
  - `tag_removed`. An empty tag field (`[]` or `{}`) with no contact marks nothing, and the client leaves the retry list. **Positive control:** the same answer with one contact marks;
  - a mark cleared on re-tagging;
  - shared numbers;
  - staff and tag rows independent in both directions.
- **Nothing lifts by itself.** The active count never falls on the webhook, the job, Check, a deleted tag, or any UNTAGGED read. **Positive control:** one Release lowers it by one. The schema refuses a `lifted_by` that is not a staff actor.
- **The schema.**
  - A lifted row cannot be re-activated, and neither its mark nor its lifted fields can change.
  - The identity columns are fixed, and nothing is deleted.
  - A stop row can be neither updated nor deleted.
  - After a stop, a failed read puts the client back on the retry list.
- **The webhook path.**
  - A failed re-read is on the retry list before the 200 "skipped".
  - `['raw' => …]` records `not_the_record`, an incomplete answer `incomplete`, and a locked database `local`.
  - When that write fails too, there is one log line and an unchanged answer.
  - The hook runs for a client with no KYC application, so it sits before `:2502`. It also runs on `client.add`.
- **The job**, with an injected clock through `mayStart`'s `$now`:
  - B = 19 makes no GET and sends no alert, even with one due;
  - B = 20 starts the first GET, even when the clock reads start + 1, when no alert was due;
  - an alert send starts only while `mayStart(until, 20)` holds; a send not started goes at a later run; after a send, the first GET is checked from `time()`;
  - no later GET starts that `mayStart` refuses;
  - with GETs that each take 20 s, every GET ends before `until + 1`, and B = 60 makes three;
  - each client is tried at most once per run, least recently tried first;
  - a 404 keeps the client on the list, and a complete read clears it;
  - the job stands immediately before `offers_send`.
- **The alerts.**
  - The unread alert goes after 2 h, once a day, and names ids. It does not go while every waiting client is younger, never counts a stopped client, and never says uCRM is down.
  - The many-marks alert goes at two clients within 24 h, counting webhook, job and Check marks of both kinds. It does not go at one client, and does not count marks older than 24 h.
- **The holding sites.**
  - Every site holds a tag-only number, marked or not.
  - Part X's scenarios run again with a tag row: `X_noai.php`, `XW_noai_web.php`, `WB_burst.php` and `R/tests/voice_ack/A_gates.php`.
  - **Offers.** A stored 10-digit foreign tag row does not exclude an untagged Uganda number with the same last nine digits. **Positive controls:** a tag row with the candidate's exact digits excludes it, and a Part X row with that 10-digit number still excludes it loosely, because Part X is unchanged.
- **The readers are inert on an empty table.**
  - With the switch off or on and no tag row, each site's events, sends and counters equal 5.18.108's.
  - One tag row holds at each site.
  - With the switch off and a row present, the number is still held.
  - An unreadable `wa_no_ai_tag` gives Part X's unreadable-list behaviour at each site.
- **The win-back.**
  - A refused phone, with only tag rows present, is not held by the `unconvertible` rule.
  - `heldClient` holds the client.
  - A complete TAGGED record with no row is held with the switch on, and not read with it off.
- **The alert recipient.** Two leads are planted: one linked to the conversation (as `AiLeadService::capture`'s last-9 match would link it), and an open lead with the same last nine digits.
  - For a tag-only number, and for a number on both lists, the alert is `tagged()`. It goes to the line owner, else central, and reaches neither lead's salesperson.
  - **Positive control:** the same number on the staff list alone reaches the linked lead's salesperson through `listed()`.
  - Part X's note on AI setup carries the added sentence for numbers the tag also holds.
- **The Inbox.**
  - The sources, the mark, and the title for each mark.
  - 409 on "on" for a tag-only number.
  - "on" for a number held by both lifts the staff row, and the answer says the tag still holds the number. The AI setup removal message does the same.
  - "off" on a tag-held number adds a staff row.
- **Staff acts** are refused without a staff id. Each writes its durable field or row, and one log line.
- **South Sudan.** Nothing reads or writes the tables, and the job is not dispatched.
- **No test number appears where none belongs.** Every log line, and every row of `wa_no_ai_tag_pending`, `wa_no_ai_tag_stops` and `wa_no_ai_tag_unheld`, is searched for the planted digits. A refused phone is searched for everywhere, the alerts and `wa_no_ai_tag` included. The tag alert carries "(+number)" by design (§XT.4.8, as `NoAiAlert::who` does: `R/lib/NoAiAlert.php:116-128`), and `wa_no_ai_tag.phone` stores the held number (§XT.4.1); both are asserted to carry it. **Positive control:** the search finds the planted digits in `wa_no_ai_tag.phone`.

**The weakened copies.** Each must be caught:
- one per holding site, ignoring the tag table at that site only (about 12);
- each UNKNOWN read as a change: an absent tag field, absent contacts, a contact that is not an object, a phone key holding neither null nor a string, `['raw' => …]`, another id, an empty answer;
- a national-form phone not converted;
- a refused phone stored;
- one key of `phonesOf` not read (one copy per key), or an absent phone key read as UNKNOWN;
- a tag row that is not a Uganda number shown without its flag;
- the name deciding an addition;
- `attributes` read before `tags`;
- last-9 matching in `held()`;
- tag rows passed through OfferAudience's `$add`;
- any automatic lift, by the webhook, the job or Check;
- `number_removed` without the refused exception, or without the empty-S exception;
- an UNTAGGED answer with an empty tag field that marks with no contact, or that does not mark with one;
- a mark not cleared on re-tagging;
- an `applyClient` failure not put on the retry list;
- a 404 that drops a client;
- the job ignoring `JobBudget`, deferring only at 0, or checking the first GET with `time()` when no alert was sent;
- an alert sent before the budget is taken, while B < 20, or when `mayStart` refuses it;
- the unread alert saying uCRM is down, or counting stopped clients;
- the many-marks alert counting only one path or only one kind;
- `anyActive()` made a union, or the win-back's record check removed;
- a tag alert that reads the lead link or `LeadMatcher`;
- a number on both lists alerted through `listed()`;
- an Inbox title that ignores the mark, or "on again" while a tag row holds the number;
- `wnat_lifted_frozen` with a column list;
- Stop retrying that changes or deletes its row, or leaves the pending row;
- the webhook hook after the KYC early return;
- the job after `offers_send`, or dispatched on South Sudan;
- a log line printing the number;
- a missing table read as empty;
- a staff act accepted without a staff id;
- `set_config` allowing the switch on without the id or the name.

**The other suites.** Part X's suites and `R/tests/test_event_processor_protected.php` run unchanged.

### XT.4.13 The rehearsal and deploy checks

**The rehearsal** runs on a data directory built by 5.18.108:
- the migration applies, and its self-check row reads 11;
- with the switch off and the tables empty, a scenario matches 5.18.108's output;
- a fake uCRM serves synthetic clients: one tagged, with a `+256…` contact and a `0…` contact; one with a refused phone; and one whose `contacts` is `{}`;
- a posted `edit` adds two rows and lists the refused phone;
- an `edit` with `contacts` `{}` marks nothing;
- after an untag and an `edit`, the rows are marked and still hold. Release lifts them with `staff #N`, and a message is then answered;
- a number on both lists alerts the line owner, else central;
- with uCRM down, a posted `edit` only puts the client on the retry list. When uCRM returns, the job adds the rows;
- with every read answering 404, nothing leaves the retry list. After the bound, the unread alert goes, without the word "down";
- Stop retrying, then a failed `edit`, puts the client back on the list;
- then the 5.18.108 code opens the directory and ignores the new tables.

**The deploy script** refuses when the self-check row is missing.

### XT.4.14 The owner's steps after the deploy

1. Set `no_ai_tag_id=19` and `no_ai_tag_name=No Auto Reply`, then turn `no_ai_tag_enabled` on.
2. **Press "Check this client now" for every client already carrying the tag.** No notice from before the switch is replayed. The owner names these clients. N-XT4 prints the ids that the plugin's cache shows, but that list is partial.
3. On the AI setup screen, check three things:
   - one row per accepted phone, and each row flagged as not a Uganda number checked against uCRM;
   - an empty retry list;
   - any client under "Tagged, not all held" acted on.
4. Test on the client of §XT.6.2: an existing client with no KYC application, whose only contact is a spare number that staff hold. That number must be neither of these, because neither kind ever reaches the assistant:
   - a colleague's number: the webhook keeps it for the team (`R/evo_webhook.php:326-337`), and the worker stops it (`R/workers/AiReplyWorker.php:236-240`);
   - one of DishNet's own lines (`R/evo_webhook.php:345-358`).

   Then:
   - Tag the client, and see its row appear without pressing Check (N-XT5). Write in. **Expected:** no reply, and one alert, to the line owner of the number written to, else to the central number.
   - Untag the client, then press Check (or wait for a notice), and see "uCRM no longer shows the tag". Write in. **Expected:** still no reply.
   - Check uCRM, press Release, and write in again. **Expected:** an answer.
5. Keep or lift the interim Part X entries for tagged clients. The two lists are independent.

---

## XT.5 Decisions

### The owner's decisions, 14 December 2026: DECIDED

These were put to the owner after draft 4, each with a recommended default, and answered the same day. Their words, as written (`wip/design-no-auto-reply-tag/owner-decisions.md`):

| # | Question (as put) | Owner | Decision |
|---|---|---|---|
| **XT-D1** | When the tag is removed: should the AI start answering again only after a staff member presses "Release" on the AI setup screen? (recommended: yes; the alternative is automatic) | *"yes correct"* | **Staff release.** Nothing lifts a hold by itself (§XT.4.6, §XT.4.8) |
| **XT-D2** | Phones written like `07…` in uCRM: read as Ugandan numbers? (recommended: yes; the alternative holds only numbers written with a country code) | *"i will go with your recommadnaton"* | **National form is read as Ugandan**, by Part X's own converter. The risk is accepted, as stated in §XT.1 |
| **XT-D3** | A scheduled re-check of every uCRM client as a backstop? (recommended: no — rely on uCRM's change notices, retries, a "Check this client now" button and the 2-hour alert) | *"yes correct"* | **No scheduled re-check of every client** (§XT.4.3, §XT.4.4, §XT.4.8, §XT.4.10) |
| **XT-D4** | What a tagged client gets: exactly what the manual list (Part X) does today? (recommended: yes) | *"i go with your recommadnation"* | **Exactly Part X's effect**, at every site (§XT.4.7). Which staff member is told is narrower than Part X's rule: a refinement the owner has not decided (XT-O3) |

**Recorded with them:** if N-XT5 shows that uCRM sends no change notice when a tag is added, the design has no way to learn of a tag except the staff button. It then goes back to the owner before anything is built.

### Still open, each with a recommended default

| | Question | Recommended default |
|---|---|---|
| **XT-O1** | Which release? | **5.18.109**, beside H, S, N, L, E and V/U. 5.18.108 stays QF alone |
| **XT-O3** | Who is told when a number a tag row holds writes in? (a refinement of XT-D4, reopened by review 5) | **The line owner, else the central number, never the lead's salesperson**, for every such number, a staff row's included (§XT.4.8). Part X's alert also tries the lead's salesperson, by the stored link, else `LeadMatcher` (`R/lib/NoAiAlert.php:88-111`), and both can match on the last nine digits. Alternative: Part X's recipient exactly, loose matching included |
| **XT-O5** | A number shared by a tagged and an untagged client? | **Held.** The untagged client loses AI on that number too, and staff see why |
| **XT-O6** | Which phone keys? | **The five `CustomerIdentity::phonesOf` reads** (`R/lib/CustomerIdentity.php:197-212`): top-level `phone`, `mobile` and `telephone`, and each contact's `phone` and `mobile`, each optional. `contacts[].phones[]` only if N-XT2 or N-XT4 shows this uCRM uses it. Alternative: each contact's `phone` alone, which misses a WhatsApp number kept under another key |
| **XT-O7** | Match the tag by name as well as id? | **Id only.** A different name is shown, and it decides nothing |
| **XT-O8** | A tagged client archived or deleted in uCRM? | **Its rows stay held.** Staff release them (§XT.4.6) |
| **XT-O10** | Turning the switch off? | **The writers stop, and the rows hold.** Staff release them row by row. Alternative: a "Release all", offered only while the switch is off |
| **XT-O12** | Interim, before 5.18.109 | **Staff add the tagged client's numbers on Part X's list now** |
| **XT-O13** | Win-back, for a contact phone the converter refuses | **Keep Part X's rule** (`anyActive()`, the staff list only). The tag holds the win-back by number, by client id, and by the record the win-back already fetched. Alternative: the union, so any tag row holds every client's unconvertible phone |
| **XT-O14** | Part X's own alert recipient, which can reach a last-9 match | **Unchanged in 5.18.109** (D76:942, live since 30 Nov). Put the change to the owner on its own |
| **XT-O16** | A client whose read keeps failing | **Retried every run that is not deferred, never dropped on a 404, and alerted daily after 2 h.** Staff may stop retrying it, and the stop is recorded. Alternative: give up automatically after N days |
| **XT-O17** | If N-XT5 is inconclusive, may staff make one deliberate tag change (XT-S1)? | **Yes, once, on the test client of §XT.6.2. Never a new client** |
| **XT-O18** | What must be set before the switch can go on? | **The id and the name** |

**Settled by the decisions:**
- XT-O2, by XT-D4;
- not XT-O3, which draft 5 listed here: XT-D4 does not choose the staff alert's recipient, so XT-O3 is open again (above; review 5);
- XT-O4 and XT-O9, by XT-D1;
- XT-O15, by XT-D3;
- XT-O19, by XT-D2.

**Withdrawn with the scheduled re-check:** XT-O11 and XT-O20.

---

## XT.6 Readings needed before building

### XT.6.1 The readings (read only, on the server, run by the owner)

**The reading script.** One new script, `scripts/no-ai-tag-readings.sh`, with its `.php`, modelled on `scripts/part-e-readings.sh`:
- it runs inside the plugin's container, as the book's owner;
- it uses the installed plugin's uCRM client through a GET-only wrapper, as `GetOnlyCrm` does (`scripts/part-e-readings.php:57-68`). **The wrapper's allow-list adds `client-tags` and `clients/[0-9]+`.** Today `clients` passes only when it is followed by `?` or the end of the path (`:59`);
- it opens the book read-only (raw PDO, `query_only`), and reads `kyc_applications` and `ucrm_clients_cache` there: **both are tables of the book, not files** (§XT.6.3). Only `webhook_log.json` is a file;
- it masks every run of 9 or more digits before printing;
- it writes its log at mode 600 under `/root/dnb-sales/`.

**What it prints.** Counts, ids, key names, forms and times. **An empty answer is printed INCONCLUSIVE, never as zero.** It never prints a name, a phone number, an e-mail address or a message text, and it changes nothing.

**The command,** run as root on the host, on its own:

`cd /opt/dishnet && git pull origin <branch> && bash scripts/no-ai-tag-readings.sh <client id>`

The `<client id>` is the number in the tagged client's uCRM page address. **Send back the log file (cat it), never a copy of the terminal.**

**18 Dec: no client carries the tag yet** (the owner). Adding the tag fires `client.edit`, and for a client with a KYC application that can send messages (§XT.6.2). So the readings run in three steps, each its own command:
1. **Read only, nothing tagged.** The owner picks one client, best a staff or test record, and runs the script with that id twice: `<id> --test-client <id>`. N-XT1 reads the tags. N-XT2 shows that client's record with the tag ABSENT, which is expected here. N-XT4 reads the cache. N-XT5b says whether the plugin holds a KYC application for the client, and prints a WARNING if a `client.edit` on it would send "Lead Converted!" and "Welcome to DishNet!".
2. **Only if step 1 shows no application, or no WARNING,** the owner adds the tag to that client in uCRM and notes the time.
3. **Read only again,** within half an hour: `<id> --since 30 --test-client <id>`. N-XT2 then shows the tag field as uCRM sends it on a tagged client, and N-XT5 shows whether the tagging fired `client.edit`.

| | Reading | What it prints | Settles |
|---|---|---|---|
| **N-XT1** | `GET client-tags`. **The path is UNVERIFIED.** A 404 is reported as such, and the owner then reads the name on the uCRM page | Every tag's id and name, and whether id 19 is named "No Auto Reply" | The tag id and its name |
| **N-XT2** | `GET clients/<client id>` | The top-level key names. For `tags`: present or not, its type, its element keys, and whether id 19 is there and with which name. For `attributes`: present or not, and its element keys. For `contacts`: its type, its contacts' keys, and which of `phone`, `mobile` and `phones` each carries, with the type of each (null, a string, a number, a list or an object; never the value). For top-level `phone`, `mobile` and `telephone`: present or not, and the type. One client only; N-XT4 counts the keys over the cache. The seconds the GET took | A complete read's field names (§XT.4.2); the `attributes` defect; the seconds per GET |
| **N-XT2b** | `GET clients/<id>` for a client that carries no tag and no contact, picked by the owner in uCRM (only with `--untagged-client <id>`). N-XT2 cannot settle this: its client carries the tag, so the tag field is present by construction | Only, for the tag field (`tags`, `clientTags`, `attributes`), `contacts`, and top-level `phone`, `mobile` and `telephone`: present or absent, and its type (a list, an object, empty, a string, a number or null; `[]` and `{}` decode alike, `R/lib/CrmApiClient.php:487`). Nothing else. With no such client, one with no tag but some contacts settles the tag field alone, and `contacts` is printed INCONCLUSIVE | Whether this uCRM sends an empty tag field and an empty `contacts`, or omits them. If it omits either, §XT.4.2 step 2 changes before the build, and the change goes back to the owner (§XT.4.2 step 2(b)) |
| **N-XT4** | Phone forms over the records in `ucrm_clients_cache.json`, which is local and partial (§XT.3), and separately over the records whose tag field holds id 19 | Counts per key: how many records fill each of the five keys §XT.4.2 reads, and `contacts[].phones[]`. Counts per form, over the phones under those keys: `+…` or `00…` with the install's dial code; `+…` or `00…` with another; 11 or more digits with no `+` or `00`; national form; refused by the converter. For the second and third forms, how many have a 0 as their second, third or fourth digit, each count printed beside the one to three digits before that 0 and nothing else: a possible trunk 0 after a country code. A code such as 250 or 20 has a 0 of its own, so the prefix is what tells the two apart. Contacts without `phone`. Numbers shared by two or more clients. Records without `contacts`, and records without the tag field or with it empty, each counted apart. The client ids whose cached record holds id 19 (partial; for §XT.4.14 step 2) | The size of XT-D2's accepted risk, of the converter's 11-digit limit, of the foreign trunk-0 form and of the refused list; XT-O5; XT-O6 (which keys this uCRM fills); with N-XT2b, whether an empty tag field is omitted |
| **N-XT5** | Did the owner's own tagging fire `edit`? (read only) | From `webhook_log.json` (written by `whLog`, `R/webhook.php:141-160`; event and `entity_id` at `:904`; the last 300 entries kept, `:158`): the time span the log covers, and the time of each `client.edit` entry for `<client id>`. The owner then reads uCRM's System → Webhooks → Request log for the time they added the tag: event types and response codes only (`docs/07-change-control.md:956-963`). The Request log's retention is UNVERIFIED | **Whether adding a tag fires a notice. If it does not, the design goes back to the owner. If neither log covers the moment, the result is inconclusive: see XT-S1 (§XT.6.2)** |
| **N-XT5b** | The test client for §XT.6.2 (only with `--test-client <id>`) | Whether the plugin holds a KYC application for that client id, and if so, whether its `is_lead` agrees with uCRM's `isLead`. The client's contact count, and its phones' forms | Whether XT-S1 and the §XT.4.14 test can run with no message going out |
| **N-XT6** | The webhook endpoint's event types | Already read as "Any event" (`docs/07-change-control.md:963-969`). The owner re-confirms it on the same page | That `edit` is subscribed |
| **N-XT7** | How often master runs | Section N-HL12 of `scripts/part-e-readings.php` (`:950`), already written | The retry cadence |

**Withdrawn with XT-D3:** N-XT3 (the client list) and N-XT4b (a tag filter). They chose the source for the scheduled re-check.

**Not needed:** whether **removing** a tag fires `edit`. That decides only how soon a mark appears.

### XT.6.2 XT-S1: the owner's change test (a change to uCRM, not a reading)

**When it runs.** Only if N-XT5 is inconclusive, and only with the owner's yes (XT-O17).

**What it is.**
- On the test client, staff add tag 19, wait one minute, then remove it, so the client ends as it began.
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
- it refreshes the cache and the search index, which is local data only (`:2466-2489`);
- with no KYC application, it stops there (`:2500-2503`);
- **with an application**, it would write the application. If that application were a lead and uCRM returned `isLead` as false, it would send "Lead Converted!" to the agent and "Welcome to DishNet!" to the customer (`:2531-2572`). An absent `isLead` counts as a lead and sends nothing. That is why the test client must have no application.

Nothing reads the tag today, so the assistant's behaviour does not change.

---

### XT.6.3 Corrections found while writing the reader (14 Dec)

Two read-only agents mapped the installed release (`771a3c1`) for the reader. The map is `wip/design-no-auto-reply-tag/map-readings.json`. It changes four things above. The reader is `scripts/no-ai-tag-readings.{sh,php}`, with its rehearsal in `scripts/harness/no-ai-tag-readings/`. **It is written and rehearsed. Its first rehearsal (15 Dec) missed S18, which never ran; review 3 found that, and the fixed harness passed on 18 Dec (below).**

- **The cache and the applications are tables.**
  - `ucrm_clients_cache` and `kyc_applications` are tables of `plugin.sqlite3`, laid out by `SqliteStore` (`R/lib/SqliteStore.php:120-124`, `:388-396`):
    - the cache is one row, id 0, holding a JSON list of raw uCRM client records;
    - an application is one row each.
  - A reader looking for the `.json` files would find nothing, or a stale `*.json.migrated` backup, and print a false zero.
  - The reader never opens the book through `SqliteStore`, which writes on open.
- **The API is `/api/v2.1`, and a 404 looks like a lost connection.**
  - In auto mode the plugin's client calls `ucrmLocalUrl` + `/api/v2.1` (`R/lib/CrmApiClient.php:77`).
  - A 404 and a lost connection both come back as `null`; only `getLastError()` tells them apart. That error goes stale after a later success, so the reader uses a fresh client for each request.
  - Its error body is never printed.
- **The webhook log is short and unlocked.**
  - It keeps 300 entries, and one webhook writes at least three, so it covers about 60 to 75 webhooks.
  - It is written with no lock, so two webhooks at once can lose an entry.
  - A missing `client.edit` entry is therefore INCONCLUSIVE, never proof that no notice came. N-XT5 always sends the owner to uCRM's Request log as well.
- **N-XT1 prints the name of tag 19 only.** Every tag's id is printed, along with any other tag spelled "No Auto Reply" in any case. The other tags' names are not printed: they are not needed, and a tag can be named after a person.
- **A latent defect, recorded and not fixed here.**
  - `crm_client_id` is stored as text by some writers and as a number by others.
  - The `client.edit` handler finds the application by comparing as text (`R/webhook.php:2439`, in `771a3c1`), so it matches both.
  - It then writes through `updateOne(…, (string)$clientId)`, a SQL comparison that a number does not equal.
  - So for such a record the conversion messages can be sent while the write misses.
  - Whether the server holds such a record is UNVERIFIED. N-XT5b prints the stored type for the test client.

**Review 1 of the reader (14 Dec).** Two read-only lenses, privacy/read-only and correctness, each checked by an adversarial verifier (`wip/design-no-auto-reply-tag/review-readings1.json`): 14 findings, 11 confirmed and 3 partly; all applied, none refuted.
- **The blocker.** `getSource()` takes two arguments, so the first draft stopped at its header line.
- **The book.** The live book is in WAL mode, so even a read-only connection creates its `-wal` and `-shm`. It is now read as `scripts/bank-recon-r0.php` reads it: only while the plugin has it closed, waiting up to two minutes, opened immutable. Afterwards the file must not have moved and no side file may have appeared.
- **The rest:**
  - the webhook's log is read in the webhook's own zone (`dn_tz()` with no settings);
  - a null `isLead` counts as a lead, as the webhook reads it;
  - every early 0 is counted, so 250's own 0 and its trunk 0 are told apart;
  - a lead conversion's lines, and the rewrite five lines on, are found;
  - a null tag field is not called "sent, empty";
  - tag 19's name is printed only when it is "No Auto Reply";
  - PHP notices and errors are counted and placed, never their text;
  - PHP runs with no error-log file and no opcache;
  - the reader's sum is printed in fours, so the mask cannot hide it.
- **The rehearsal** gained the WAL book, eight scenarios (S8 to S15) and weakened copies R8 to R13. Every weakened copy must also reach its last line, so a crash cannot pass as caught.

**Review 2 of the reader (14 Dec)** covered review 1's fixes (`wip/design-no-auto-reply-tag/review-readings2.json`). It made 8 findings: 7 confirmed, 1 partly. All are applied.
- **A blocker in the rehearsal.** Its builder closed the book through a variable that a closure also held. The book stayed open, so its own "closed" check always failed and no scenario could ever have run.
- **The book is now read twice, as the precedent does.** The reader makes two readings on two fresh immutable connections. The result counts only if both digests are equal, the file did not move and no side file appeared. N-XT4 and N-XT5b are then worked out from the first reading in memory. A moved book, or a reading that fails, makes both of them NOT READ.
- **No false "YES".** A failed reading can no longer print an application that was never read. A torn reading no longer reaches N-XT5b's verdict.
- **The outcome scan also reports a failed cache refresh.**
- **The sandbox matches the server.** Its `ucrm.json` names no data folder, as on the server, so the wrapper's own branch is the one rehearsed. S16 rehearses the other branch.
- **The harness gained S16 to S18.** S18 pauses a copy between the two readings and changes the book three ways: the plugin opens it, the file is touched, and its rows change. Weakened copies R14 to R16 and X5 must each be caught.

**The rehearsal (15 Dec), and what was wrong with its record.** It ran once, alone, after 5.18.108's trial 4, from a fresh worktree of `e07e26b`: 189 passed, 0 failed.
- **The record first said every scenario ran, S1 to S18. That was wrong.** S18 never ran. Both of its blocks called `mkcopy` nine lines before the function was defined, so bash printed `mkcopy: command not found` twice and every check of S18 was skipped in silence. The summary still read ALL PASSED. I read only the ok and FAIL lines and missed those two lines.
- R14 to R16 were reported caught by checks that could not fail: each copy deletes, or makes unreachable, the very text its check then looked for.
- So the review-2 guard, two readings that must agree, had no execution evidence at all.

**Review 3 (15 Dec)** read the reader, the wrapper and the harness through two read-only lenses: privacy and read-only; correctness, PHP 8.1 and the harness's power. Their adversarial verifiers did not run (the usage limit stopped both), so I checked each finding against the code by hand (`wip/design-no-auto-reply-tag/review-readings3.json`). **9 findings, 6 distinct, all confirmed:**
- **S18 never ran** (major; both lenses found it, each with the arithmetic: 189 is every block but S18).
- **R14 to R16 could not fail** (major).
- No scenario raised a PHP notice, stopped the reader or wrote to its stderr, so "counted, never their text" and the stderr route through the mask were unrehearsed; the `cache refresh failed` branch had no fixture.
- When the install's country could not be read, N-XT4 printed a shared-number count of 0 and nothing counted the failure.
- With `--since`, a client's count covered the whole log, so an older notice could read as the answer for the window.
- The wrapper's header said "Two options" over three, and did not name exits 2 and 255.

Both lenses found no privacy leak and no PHP feature newer than 8.1 (the server's container runs 8.1.34; the rehearsal runs 8.3.6).

**Applied (18 Dec).**
- **The harness cannot skip in silence any more.** Every helper is defined before the first scenario, and the run refuses to start if one is missing. Every block declares how many assertions it makes, and a block that makes another number FAILS. A command the harness cannot find is recorded and FAILS at the end.
- **S18 now runs.** Its copies print a pause marker on stderr, and the change is made only once the log shows it, so it falls between the two readings. R14 to R16 are judged by the harm: counts printed from a book that moved.
- **New scenarios:** S19, a PHP warning, counted and placed, never its text; S20, the reader stopping, placed, never its text; S21, the reader's stderr through the mask and into the log; S22, the country unreadable; S23, `--since` with none of a client's notices in the window; S24, both refresh failures labelled. **New weakened copies:** R17 to R22 and X6.
- **The reader:** the converter's failure is counted once and printed first in N-XT4, and no verdict and no 0 is printed without the converter. With `--since`, each client's window count is printed beside its total, and none in the window is INCONCLUSIVE.
- **The wrapper's header** names three options and every exit.

**The rehearsal of the fixes (18 Dec, 02:24 UTC).** Run by hand, alone, from a clean worktree of `062d707`, between two 5.18.108 record runs: **268 passed, 0 failed, no "command not found" line, and no line in the log but checks, headers and the summary.**
- The count adds up: the blocks declare 240 assertions, each of the 27 blocks closes with one more, and one final check covers missing commands.
- S18 ran all three cases. R14 to R16 were each caught by the harm they do, with S18 as their positive control.
- S19 to S24, R17 to R22 and X6 each passed or were caught.
- **The guards were proved on the harness itself**, with two broken copies run alone:
  - with S18 calling a helper that does not exist (the 15 Dec defect), the run FAILED twice: "S18: 4 assertion(s) made, 12 declared", and the missing-command check;
  - with one check dropped from S2, it FAILED once: "S2: 4 assertion(s) made, 5 declared".

## XT.7 What this design does NOT do

- It does not change Part X's table, triggers, the meaning of its screens, or staff entries, except for a number that a staff row and a tag row both hold: its alert goes to the line owner, else central, without Part X's salesperson step, and Part X's note on AI setup says so; its removal message there and the Inbox toggle's answer say that the tag still holds the number (§XT.4.8; XT-O3, put to the owner). Nothing in Part XT lifts a staff row.
- **It never lifts a row by itself.** Every lift is a staff member's Release, recorded on the row.
- **It does not re-check every client on a schedule** (XT-D3). Three things are learnt only by "Check this client now", and nothing alerts on them:
  - a tag change that uCRM does not notify;
  - a notice that was lost;
  - a tag put on before the switch was turned on.
- It never resolves a client from a phone number. For a number a tag row holds, it never matches on the last nine digits: not for the hold, not for the offers exclusion, and not for the alert. Part X's own rows keep their decided rules (D76:942; XT-O14).
- It never calls uCRM while a message is being answered.
- It does not hold a client tagged while uCRM cannot be read, until a read succeeds. It retries, and it alerts after 2 hours.
- It does not hold a number that is not on the client's uCRM record under a key it reads, or a phone the converter refuses; refused phones are listed by client id. A foreign number written with a trunk 0 after its country code is stored and never matches; it is flagged on the screen, not listed. A phone typed without its country code is read as the converter reads it: XT-D2's accepted risk for national form, and a limit of the converter for 11 or more digits (§XT.1).
- It does not stop invoices, receipts, payment reminders, staff messages, or anything staff trigger.
- It does not cover:
  - the website chat, which has no phone number (`R/web_chat.php:23`). The brain is called directly there (`:430-433`);
  - the sibling `dishnet-ai/` plugin (`docs/55-ai-communication-layer-assessment-2026-10-04.md:206`);
  - the inert legacy `WaMessageProcessor` path (D76 §X.3).
- It writes no tag to uCRM. The one uCRM change in this document is the optional, owner-approved XT-S1 (§XT.6.2).
- It does not fix the `attributes ?? tags` defect (§XT.2.4), and it does not change the VIP guard.
- It does not answer messages again, reopen closed follow-ups or lift quote-chase holds.
- It does not touch South Sudan.
- It does not ship in 5.18.108. Nothing is built until the owner approves this design and §XT.6's readings are back.

---

## XT.8 Review record

### Review 1 (draft 1 → draft 2): 104 claims checked, 19 problems

1. **unsafe — "nobody can add the tag while uCRM is unreachable":** withdrawn. The tag takes effect from the last successful read, and mitigations were added (`R/lib/CrmApiClient.php:486`, `:488`).
2. **unsafe — a failed `client.edit` re-read was lost:** it is now recorded and retried. Redelivery is UNVERIFIED (`docs/45…:361`).
3. **unsafe — the webhook could lift past the guard:** made add-only in draft 2. Since draft 3, nothing lifts by itself.
4. **rule-breach — the alert could reach a salesperson through `LeadMatcher`:** `tagged()` skips it, and since draft 3 also skips the lead link. Since draft 4, that covers numbers on both lists too.
5. **unsafe — N-XT5 was not read-only:** it is now a log lookup, and the tag change is the owner's step XT-S1.
6. **wrong-fact — the cache claim:** corrected (§XT.2.3).
7. **wrong-fact — the 60 s job limit:** replaced by `JobBudget` (§XT.4.4).
8. **wrong-fact — `@lid`:** corrected; the webhook skips such a message (§XT.4.5).
9. **contradiction — "holds everyone at every site":** stated per site (§XT.4.7, §XT.4.10).
10. **contradiction — `lift_reason` unprotected:** removed. A lifted row is frozen whole (§XT.4.1).
11. **contradiction — the win-back union:** `anyActive()` stays staff-only (XT-O13).
12. **wording — `whVerified` passes `['raw' => …]`:** that answer is UNKNOWN (§XT.4.2).
13. **wording — the `GetOnlyCrm` regex:** `clients/[0-9]+` is added (§XT.6.1).
14. **wording — the welcome's lines:** `R/webhook.php:975-1017`.
15. **wording — X-O1 cited for "never Needs Reply":** now D76:899 and :954.
16. **wording — the deploy citation:** `docs/07-change-control.md:17273`, `:17281`.
17. **wording — "tag 84 lives on South Sudan's CRM":** the comment is quoted, with the platform document cited.
18. **wording — the 540 citation:** `R/cron/master.php:306`, `:308`, `:299-301`.
19. **wording — `CustomerIdentity`'s country rule:** corrected in draft 2.

### Review 2 (draft 2 → draft 3): 131 claims checked; P4 partly resolved; 12 new problems

- **P4 (partly) — the tag alert used the conversation's lead link:** the alert now goes to the line owner, else central, and reads neither lead source (§XT.4.8).
1. **wrong-fact — "the link is set by staff":** corrected. `AiLeadService::capture` and two staff actions link by the last nine digits (§XT.2.2).
2. **unsafe — the per-run guard let a release drip across runs:** withdrawn with automatic release (XT-D1).
3. **contradiction — no budget for confirming reads:** there are no confirming reads.
4. **unsafe — absent `contacts` gave an empty set:** `contacts` and each `phone` key are required (§XT.4.2).
5. **unsafe — a 404 deleted waiting clients:** a 404 is UNKNOWN and never drops a client (§XT.4.1).
6. **unsafe — an `applyClient` failure was dropped:** every failure after receipt goes on the retry list (§XT.4.3).
7. **unsafe — unheld numbers were not stated:** stated in §XT.1, §XT.4.6 and §XT.7.
8. **contradiction — "every new behaviour sits behind a switch":** the writers are behind it and the readers are not, with a guard and a test (§XT.4.9).
9. **contradiction — staff acts on a pruned table:** they are recorded on durable rows (§XT.4.8).
10. **wording — the job's place:** immediately before `offers_send` (§XT.4.4).
11. **wording — citations:** `scripts/part-e-readings.php:85`; `R/evo_webhook.php:326-337` and `:345-358`.
12. **wording — the read-failure clock:** superseded by XT-D3's per-client 2-hour alert (§XT.4.10).

### Review 3 (draft 3 → draft 4): 152 claims checked; review 2's P7 partly resolved; 11 new problems

- **P7 (partly) — the refused-number remedy was wrong:** Part X's `add()` refuses what the converter refuses (`R/lib/NoAiList.php:130-131`). The remedy is now uCRM corrected, or the Inbox toggle (§XT.1).
1. **unsafe — an empty answer completed a pass and set `reads_ok`:** an empty answer is UNKNOWN. The pass and `reads_ok` went with the scheduled re-check (XT-D3).
2. **rule-breach — a number on both lists alerted through `listed()`:** any number a tag row holds alerts through `tagged()`. It is tested with planted leads and a staff-only control (§XT.4.7, §XT.4.12).
3. **unsafe — a national-form phone was read as Ugandan:** draft 4 refused national form. XT-D2 reverses that, with the risk accepted (§XT.1).
4. **unverified-as-known — whether the client list is complete:** went with the scheduled re-check (XT-D3).
5. **contradiction — the budget arithmetic:** rewritten for the retry job alone (§XT.4.4).
6. **wrong-fact — the refused-phone remedy and the win-back:** the win-back reads the tag from the record it already fetched (`R/lib/WinBack.php:59`; §XT.4.7).
7. **wording — "UNKNOWN never changes anything":** it changes no hold, and it puts the client on the retry list (Names).
8. **wording — the Inbox toggle for a number on both lists:** the answer says the tag still holds it, and so does AI setup's removal message (`R/includes/api/api_whatsapp.php:92`; `R/tabs/engage/wa_ai_setup.php:334`).
9. **wording — marks were stated as facts:** a mark now reads "uCRM no longer shows…; check uCRM before releasing", and Release asks for a confirmation (§XT.4.8).
10. **wording — lead conversion:** corrected again in review 4, item 6.
11. **unverified-as-known — "Stop retrying" was only a log line:** it is now a `wa_no_ai_tag_stops` row (§XT.4.1).

### Review 4 (draft 4 → draft 5) and the owner's decisions: 182 claims checked; 5 partly resolved; 13 new problems

**The owner's decisions:**
- **XT-D1:** only staff release. Release asks for a confirmation, and every staff act is kept on a durable row (§XT.4.8).
- **XT-D2:** national form goes through the converter. Draft 4's refusal of it is withdrawn, and the risk is stated once (§XT.1).
- **XT-D3:** the reconcile pass is removed, with its modes, cursors, control client, runs table and budget split. What remains is the webhook, the retry job, Check and the 2-hour alert (§XT.4.3–4, §XT.4.10).
- **XT-D4:** exactly Part X's effect, in one table of sites (§XT.4.7).

**Review 4's partly-resolved items:**
- **Partly 1 — the pass's control did not reach the end of the list:** withdrawn with the reconcile.
- **Partly 3 — 11 or more digits read as international:** stated (§XT.1), tested (§XT.4.12), and counted by N-XT4. Draft 5 filed it under XT-D2's accepted risk; review 5 withdraws that (item 4).
- **Partly 5 — whole-second `mayStart`:** the first GET is checked against `start`, and every GET ends before `until + 1` (§XT.4.4).
- **Partly 9 — the many-marks alert counted one run's `tag_removed`:** it now counts `marked_at` over 24 hours, on every path, for both kinds of mark (§XT.4.10).
- **Partly 10 — lead conversion in the readings:** only an `isLead` returned as false sends; an absent one counts as a lead (`R/webhook.php:2531-2533`; §XT.2.3, §XT.6.2).
- **Resolved item 11, residue "no un-stop":** stops move to `wa_no_ai_tag_stops`, and a later failed read puts the client back on the list (§XT.4.1).

**Review 4's new problems:**
1. **unsafe — no control for the tail of the list:** withdrawn with the reconcile (XT-D3).
2. **unsafe — an 11-digit foreign national number stored as someone else's number:** stated (§XT.1). Draft 5 called it accepted under XT-D2; review 5 withdraws that (item 4).
3. **contradiction — the many-marks alert missed webhook marks:** it now counts from `marked_at` (§XT.4.10).
4. **unsafe — an empty `contacts` marked every row:** an empty S is UNKNOWN for marking. It marks nothing and lists the client (§XT.4.2).
5. **rule-breach — OfferAudience's loose fallback:** the loose branch is reachable for a stored 10-digit foreign number. So tag rows bypass `$add` and go into the exact set, with a test and a weakened copy (§XT.4.7).
6. **wrong-fact — "`isLead` false or absent":** corrected (§XT.2.3, §XT.6.2).
7. **contradiction — the budget's "always":** corrected as in partly 5. The alert count it named went with the reconcile.
8. **unverified-as-known — a filtered read's paging:** withdrawn with the reconcile.
9. **contradiction — archived or deleted clients in list and sweep modes:** their rows stay held and unmarked, nothing reads them again, and staff release them (§XT.4.6).
10. **wording — `lifted_by`'s CHECK:** it constrains the form. No writer except Release lifts, and a test proves it (§XT.4.1).
11. **wording — "offers read refreshed holds":** withdrawn; the job no longer refreshes holds.
12. **wording — the Inbox title contradicted the mark:** the title now follows the mark (§XT.4.8).
13. **wording — the web_chat citation:** now `R/web_chat.php:23` (no phone number) and `:430-433`. Line `:431` is the brain call itself, inside the `try` at `:430`, whose catch is at `:432`.

### Review 5 (draft 5 → draft 6): 160 claims checked; XT-D4 and review 4's item 2 partly resolved; 14 new problems

**The owner's decisions:** XT-D1, XT-D2 and XT-D3 are implemented. XT-D4 is implemented for the customer. The staff alert's recipient departs from Part X's and is put to the owner (XT-O3).

**Partly resolved:**
- **XT-D4 — the alert recipient:** stated as a departure from Part X's alert. Part X's note gains a sentence for numbers a tag row holds, and XT-O3 is open again as a refinement of XT-D4 (§XT.4.8, §XT.5, §XT.7).
- **Review 4's item 2 — 11 or more digits:** a limit of the converter, no longer attributed to XT-D2 (§XT.1, §XT.4.12, review 4 above).

**Review 5's new problems:**
1. **unsafe — only `contacts[].phone` was read:** the five keys `CustomerIdentity::phonesOf` reads are read, each optional. `contacts[].phones[]` waits on N-XT2 and N-XT4, N-XT4 counts every key, and the no-phone line names the keys read (§XT.4.2, §XT.4.8, XT-O6, §XT.6.1). Review 2's item 4 required every contact to carry `phone`; that is withdrawn: an absent key gives no number, `contacts` itself is still required, and an empty S still marks nothing (§XT.4.2 step 5).
2. **unsafe — a foreign number with its trunk 0 after the country code:** the converter is unchanged, so it is stored with the 0 and never matches. It is named as a limit, flagged on the screen and counted by N-XT4. The remedy is uCRM corrected and Check, or the Inbox toggle (§XT.1, §XT.4.8, §XT.7).
3. **contradiction — the tag alert's recipient is not Part X's:** stated as a departure, narrower on purpose, and put to the owner as a refinement of XT-D4 (XT-O3; §XT.4.7, §XT.4.8, §XT.5, §XT.7).
4. **unverified-as-known — 11 or more digits filed under XT-D2:** a limit of the converter, as for Part X's staff entries (§XT.1).
5. **contradiction — "no test number in any output":** scoped to the log lines, the pending, stops and unheld tables, and refused phones everywhere. The alert and `wa_no_ai_tag.phone` carry the held number by design, with a positive control (§XT.4.12).
6. **contradiction — "one answer can never mark every row":** true of a TAGGED answer only. An UNTAGGED answer with an empty tag field marks only when the record carries a contact (§XT.4.2 steps 5-6).
7. **unverified-as-known — whether uCRM omits an empty tag field or `contacts`:** reading N-XT2b; N-XT4 counts records without the tag field; an omitted field sends step 2 back to the owner before the build (§XT.4.2, §XT.6.1).
8. **contradiction — alert sends outside `JobBudget`:** the budget is taken first, and each send starts only while `mayStart(until, 20)` holds (§XT.4.4).
9. **wrong-fact — the three readers' order:** two read `attributes ?? tags ?? clientTags`, and one reads `attributes ?? clientTags ?? tags` (§XT.2.4).
10. **wording — the AI setup note's citation:** the voice acknowledgement and the quote chase are cited to D76:894 and :904 (§XT.1).
11. **wording — "knows no client and no tag":** cited to `R/migrations/092_wa_no_ai.sql:13-28` (§XT.2.1).
12. **unverified-as-known — tag id 19:** N-XT1 is to confirm it (Names).
13. **wording — the job table's lines:** `R/cron/master.php:308-311`; `:336-342` is the dispatch loop (§XT.2.3).
14. **wording — the archived client:** nothing in Part XT reads it again because of the archive or delete. A later `client.edit` would, and whether uCRM sends one is UNVERIFIED (§XT.4.6).
- **The checker's five leftovers**, applied by hand after the 69 edits: §XT.4.6's row reads every phone §XT.4.2 reads; the Release warning names only clients that still carry a contact or another tag; step 6's exception keeps the unheld row; a send is a call to `AlertService::notify`; the title says draft 6. The checker's correction labelled E60 was E59's sentence with the field types added: E59 took that text and E60 applied as proposed.
