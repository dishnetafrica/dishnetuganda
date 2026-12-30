PART X MAP (5.18.107's assistant-off list, as built in release/5.18.108). Read-only; nothing written or run.
R = /tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/b108/dishnet-hybrid-sudan
D76 = /home/user/dishnetuganda/docs/76-uganda-quotation-quoted-no-ai-week-5-18-107-design.md (§X is lines 827-989)
Status: 5.18.107 was DEPLOYED on 30 Nov (docs/07-change-control.md:17141). So Part X is live on Uganda today. The list starts empty.

BOTTOM LINE FOR THE TAG REQUEST
- Part X is keyed by PHONE ONLY. Nothing in it knows about uCRM clients, tags or client ids.
  - No `source` column, no client id, no sync.
  - Its only writers are two admin-only staff screens.
- "Tag 19 on a client ⇒ the assistant does not answer" therefore needs a new path from client to tag to phone(s) to the Part X effect. Part X itself cannot do it.
- The enforcement side already does everything the owner asked for:
  - no AI reply, no voice acknowledgement, no follow-ups, no quote chase, no offers, no win-back;
  - invoices, receipts and reminders still go;
  - salesperson alert.
- Interim with no code: staff can add the tagged client's number(s) on Engage → WhatsApp → AI setup, today.

1. STORE, PHONE FORM, MATCHING, WRITERS

1a. Table `wa_no_ai`, from R/migrations/092_wa_no_ai.sql. It is the only table 092 creates, plus the shared `_schema_checks` self-check row at :42-50.
- Columns (:13-28):
  - `id` INTEGER PK AUTOINCREMENT;
  - `phone` TEXT NOT NULL;
  - `reason` TEXT (optional, at most 200 characters, for staff only);
  - `added_by` TEXT NOT NULL (the staff user's name);
  - `added_at` TEXT, default now;
  - `active` INTEGER, default 1;
  - `lifted_by`, `lifted_at`.
- CHECKs:
  - `active IN (0,1)` (:22);
  - phone is 10-15 digits, no leading 0, digits only (:23);
  - reason at most 200 (:24);
  - `added_by` not blank (:25);
  - active rows have no lifted fields, and lifted rows have both (:26-27).
- Unique index `idx_wna_active` on (phone) WHERE active=1 (:29). It is unique among active rows only, so the same number can be re-added after a lift, as a new row.
- Triggers:
  - `wna_never_deleted`: DELETE aborts (:31-32);
  - `wna_identity_fixed`: an UPDATE of id, phone, reason, added_by or added_at aborts (:33-34);
  - `wna_lift_once`: a row is lifted once and stays lifted (:35-37).
- Self-check: it expects 5 objects (:48-50).

1b. Phone form: `NoAiList::convert()` (R/lib/NoAiList.php:51-71).
- It runs `PhoneNumber::international($raw, tenant)` and strips the '+' (:55-59).
- Rules for the tenant's dial code (:60-69; Uganda dial_code 256, nsn_length 9, R/profiles/uganda.json:7-8):
  - dial code + '0' + 9 digits: the 0 is dropped;
  - dial code + any other length: refused with a message;
  - another country's number: kept as typed.
- A number the converter cannot read is refused, never stored as raw digits (:56-57).
- `convertRaw()` uses `TenantProfile::current` (:74-83).
- The underlying `PhoneNumber::withDialCode`:
  - an entry starting '+' or '00', or 11 or more digits, is kept as typed (R/lib/PhoneNumber.php:54-57);
  - otherwise a national trunk 0 is dropped and the dial code added (:58-59);
  - `MIN_INTERNATIONAL` is 10 (:32).

1c. Matching: `listedId($phone)` (NoAiList.php:89-98).
- It strips non-digits, then `SELECT id … WHERE phone = ? AND active = 1`: exact equality.
- There is no last-9-digit fallback.
- It throws when the list cannot be read.
- Other readers: `anyActive()` (:101-106) and `activePhones()`, a set (:109-117).
- The webhook's phone is the digits of `senderPn`, else `remoteJid` (R/evo_webhook.php:244-246). That is already international digits; an `@lid` jid gives '' (R/lib/EvolutionApiService.php:780-791).
- Several numbers per person: there is no concept of it.
  - One row is one phone. Nothing groups rows by person or client.
  - The Inbox toggle adds only the open chat's phone.
  - WinBack checks only the FIRST uCRM contact with a phone (R/lib/WinBack.php:61).

1d. Writers. There are two, both through `NoAiList::add()` (:122-145) and `lift()` (:147-155).
- `add()`:
  - is idempotent: an already-active number returns `already=true` (:133-134, plus race handling at :139-142);
  - refuses a blank `by` and a reason over 200 characters (:124-129).
- `lift()`:
  - is by row id;
  - runs `UPDATE … WHERE id=? AND active=1`, recording `lifted_by` and `lifted_at` (:150-154).
- (i) Engage → WhatsApp → AI setup: R/tabs/engage/wa_ai_setup.php.
  - Handler: actions `no_ai_add` and `no_ai_lift` (:305-340).
    - Uganda gate (:312).
    - Session token check `NoAiGuard::check` (:314).
    - `added_by` is the staff user's name, else `staff #<id>` (:318).
    - The confirmation shows the stored form, "Saved as +…" (:326-327).
  - Card "Numbers the assistant never answers" (:1146-1191):
    - an add form with phone and an optional reason (:1163-1169);
    - up to 300 rows, active first, including the history (:1154; NoAiList.php:166-171);
    - a Remove button per active row (:1181-1186).
  - The screen is admin-only:
    - R/lib/WhatsAppAccess.php:103-110 (`allowsTab`: only `wa_inbox` is ever grantable);
    - wa_ai_setup.php:5-11;
    - R/public.php:2900 ('*admin').
- (ii) The Inbox toggle "🔕 Assistant off for this number" / "🤖 Assistant on":
  - UI: R/tabs/engage/wa_inbox.php:213 (button), :346 (loaded on opening a chat), :581-603 (script; the confirm text at :598).
  - API: R/includes/api/api_whatsapp.php:43-92, actions `wa_no_ai_status` and `wa_no_ai_toggle`. The checks:
    - Uganda only, else 404 (:48);
    - POST only (:50);
    - the request must be JSON (:51; `NoAiGuard::jsonRequest`, R/lib/NoAiGuard.php:58-62);
    - the session token (:52-54; `NoAiGuard::token`/`check`, NoAiGuard.php:36-55; `$_SESSION['dn_no_ai_token']`, 32 random bytes);
    - the evidence rule (:78-79; `NoAiGuard::evidence`, NoAiGuard.php:68-91).
  - The evidence rule refuses:
    - a website chat;
    - an `@lid` chat whose phone is the jid's digits;
    - a phone never seen as `customer_phone` on an `ai.reply` or `ai.voice_ack` event, and done events are pruned after 30 days.
  - It adds `'+' . digits` (:83) and lifts by row id (:89-91).
  - Role: in effect admin-only.
    - The blanket `wa_` guard is at api_whatsapp.php:21-28.
    - Non-admin roles get only `INBOX_ACTIONS` (WhatsAppAccess.php:55-63, :82). Neither `wa_no_ai_*` action is in that list.
- No CLI tool, cron or sync writes the table. A grep of the whole release tree finds no other writer.

1e. Audit and log lines. Each names the row id and the staff id, never the phone.
- `[wa_no_ai] list row #N added|already active on the AI setup screen by staff #id` (wa_ai_setup.php:325-326).
- `… lifted on the AI setup screen …` (:333).
- `… added from the Inbox by staff #id` (api_whatsapp.php:85).
- `… lifted from the Inbox …` (:91).
- The table itself is the record: `added_by`/`added_at` and `lifted_by`/`lifted_at`, with no deletion.

2. ENFORCEMENT SITES
The Uganda gate everywhere is `StaffJobsGate::applies` (TenantProfile id = 'uganda'; false on any doubt; memoised per process; R/lib/StaffJobsGate.php:18-35).

2a. evo_webhook.php, step 8b1 (:388-421). This is at ARRIVAL.
- The message is already stored (`importEvoMessage`, :291).
- 8b1 runs after the colleague and DishNet-number skips (8a and 8a2, :339-357) and after STOP (8b), and before 8b2 (assistant off on the channel) and the empty-text skip.
- It reads the list on Uganda only (:397-408). The NoAiList object is memoised per request (:136).
- If the number is listed, it emits `wa.no_ai_alert` (entity conversation, priority 3, created_by `evo_webhook`). The payload is `channel`, `customer_phone`, `conversation_id` and `no_ai_id` (:409-417).
- A read error emits nothing and writes one log line without the phone (:419-420).
- The webhook does NOT stop the `ai.reply` emit (:460+). The workers hold the number.

2b. R/workers/AiReplyWorker.php. This is at REPLY TIME: the list is re-read for every event.
- Event types on Uganda: `ai.reply`, `ai.voice_ack`, `wa.no_ai_alert` (:103-113).
- The alert event is routed at the top of `handle()`, beside `voice_ack` (:209-211). Its handler is `handleNoAiAlert` (:2075-2089).
- `handle()` order:
  - required fields (:226-229);
  - W.1 carried check (:234);
  - staff number (:238);
  - `noAiHolds` (:247), which is BEFORE the registry policy, the route, the human pause (:281), typing (:313) and `buildContext`/brain (:321).
- `noAiHolds` (:2059-2072):
  - listed: logs the row id, sends the alert under `no_ai:<row>`, and returns true, so the event is settled done with no model call and nothing sent;
  - unreadable: throws, so the attempt is counted (never `WorkerDefer`).
- Voice acknowledgement: `noAiAckSkip` (:2111-2126), called at :2133. It skips when the number is listed AND when the list is unreadable.
- `onDead`:
  - a dead alert event re-sends only the alert, never a hand-over (:1744);
  - otherwise `noAiDead` (:1751; body :2092-2108): listed, or still unreadable, means no `escalate()`; one central alert and one log line;
  - only a readable list without the number reaches `escalate` (:1761).
- Consequence: a listed number's conversation is never auto-linked to uCRM by the worker. `linkToCrm` runs inside `buildContext` (:569-575), which is never reached.

2c. R/workers/MediaWorker.php: voice notes.
- The check sits in `handover()`, the one funnel (:349; `noAiHolds` at :380-406).
- Listed: no `Handover::escalate`, so no `needs_human`, no `wa.escalation`, no holding line.
- Unreadable: no hand-over, plus one central alert keyed `no_ai_unreadable:media:<id>`.
- The transcript stays for staff.

2d. Enquiry follow-ups.
- R/cron/followup_scan.php:85, Uganda block :74-85: SQL `NOT EXISTS (SELECT 1 FROM wa_no_ai n WHERE n.active=1 AND n.phone = c.phone)`.
  - This compares the stored conversation phone raw, with no digit stripping.
  - An unreadable list fails the whole statement, so nothing is opened.
- R/cron/followup_send.php:177-193 (with `$fsUg`, :82):
  - a listed enquiry draft is closed `cancelled` with "assistant off for this number" (counter `enquiry_no_ai`);
  - while unreadable it is held and stays approved (`enquiry_no_ai_unreadable`).
- R/cron/followup_run.php, the AI drafting pass, reads no list. A follow-up opened before the number was listed can still get a model-written draft, which the sender then closes. That costs model spend only; nothing is sent.

2e. Quote chase: R/lib/QuoteChase.php (Uganda via `on()`, :61-68).
- `open()` (:110-116):
  - listed: the quotation gets `chase_hold='no_ai'` (:133-135);
  - unreadable: it waits.
  - A held row is never chased again, even after a lift: the query takes only `chase_hold IS NULL` (:101).
- `preSendCheck()` (:393-401):
  - listed: the follow-up is closed `no_ai`;
  - unreadable: `no_ai_unreadable`, held.
- The helper `noAi()` (:409-416) returns true, false, or null when the list is unreadable.

2f. Offers: R/lib/OfferAudience.php.
- `no_ai` is the last exclusion code (:50-53).
- Loaded in `lists()` (:175). An unreadable list gives `audience_unreadable:no_ai`, which stops the start and the send (:161-168).
- `lists()` is called by `build()` (preview and Start, :314) and by `judge()` (each recipient before its send, :376).
- Offers are Uganda only (R/lib/OfferSwitch.php:77).

2g. Win-back: R/lib/WinBack.php, called from R/cron/customer_reminders.php:64, which is Uganda only (:4-7).
- This is the ONLY place Part X reads a uCRM-sourced phone.
- It reads the client's first contact phone (:61), then `convertRaw`, then `listedId` (`noAiHold`, :103-114).
- Outcomes:
  - listed: skipped;
  - unconvertible while the list holds any row: skipped;
  - unreadable: skipped.
- It counts as skipped, leaves `WB<id>` unmarked, and logs without the phone (:68-74).

2h. Watchdog: R/cron/wa_watchdog.php:80-97.
- On Uganda, chats whose digits are in `activePhones()` are dropped, so the central number is not paged about a listed number.
- An unreadable list filters nothing and pages as before.

2i. cron/event_processor.php:63-64.
- `wa.no_ai_alert` is in Uganda's worker-owned list, so the cron loop never claims or drops it as unknown.

2j. Not checked, by design or not built.
- The "Hi" (Part H, gate 9) is designed in D76:903 but NOT built in 5.18.108; it moves to 5.18.109 (docs/77:1909-1912).
- The old auto-reply path, `WaMessageProcessor`, carries no list check. D76:913-922 made it conditional on a reading that showed the path inert.
- The website chat (`web_chat.php`, calls the brain directly at :431) reads no list. A web visitor has no number.
- `dishnet-ai/` (a sibling AI WhatsApp plugin) has its own `evo_webhook.php` and reads no list. docs/55:206 records it as "not in the production plugin listing".

2k. What still goes.
- Invoices, receipts and payment reminders.
- Anything staff send or trigger: Inbox replies, KYC and quotation messages through NotificationService. This includes `cron_quote_wa.php` (KYC and manual uCRM quotes) and the `client.add` welcome WhatsApp (R/webhook.php:919-935). Neither reads the list.
- The salesperson alert.
- The WhatsApp card on the AI setup screen states the same (wa_ai_setup.php:1158-1161).

2l. What the customer sees and what staff see.
- Customer: nothing automatic. No typing, reply, holding line, voice acknowledgement, follow-up or offer.
- Inbox:
  - The message shows as usual, unread.
  - It is NOT set to "🔴 Needs Reply", which is `state = needs_human`, set only by a hand-over (wa_inbox.php:191, :290, :342). This holds even when the list is unreadable (decision X-O1, D76:2166).
  - In the open chat, the toggle reads "🤖 Assistant on" when the number is listed (wa_inbox.php:590-592).
- Staff alert: `NoAiAlert::listed` (R/lib/NoAiAlert.php:48-59).
  - Text: "🔕 DishNet: <chat display name> (+number) wrote on WhatsApp (<channel>). The assistant is off for this number, so nobody has answered yet. Open Engage → WhatsApp → Inbox."
  - Recipient, the first of (:78-113):
    - the line owner, if the registry is on;
    - the lead's assigned active salesperson (the conversation's lead, else `LeadMatcher` by phone);
    - otherwise the central `alert_whatsapp` (R/lib/AlertService.php:51-54).
  - Key `no_ai:<row id>`, cooldown applied (:36-40, :55-57). So the webhook's event, the worker backstop and a dead event never double up.
- Unreadable-list alert: `NoAiAlert::unreadable` (:65-75), central only, keyed `no_ai_unreadable:conv:<id>` or `…:media:<id>`.

2m. Timing.
- Checked at arrival, for the alert only.
- Checked again at handling time by every sender: reply, acknowledgement, media hand-over, onDead, scan, send, chase open and pre-send, offer build and judge, win-back run, watchdog run.
- Each check is a live SELECT with no cache. Only the Uganda gate is memoised; the webhook also memoises the list object per request.
- A lift takes effect on the next event.
- Effects that are permanent:
  - events already settled done are not re-answered;
  - follow-up closes and the quote-chase `no_ai` hold stay (D76:3145).

3. SWITCHES, SETTINGS, SCOPE
- There is no on/off switch: "the list itself is the switch". An empty, readable list changes nothing (D76:988; SAFETY.md:641).
- `no_ai_alert_cooldown_hours`: default 3, a whole number of hours from 1 to 168, anything else gives 3 (NoAiAlert.php:24-34).
  - It is read from `$config`.
  - It is NOT in `tools/set_config.php`'s list: a grep finds no `no_ai` there (`quoted_alert_cooldown_hours` is at :145).
- Scope:
  - Uganda only, through `StaffJobsGate` at every site.
  - South Sudan never reads the list.
  - The migration runs everywhere, created empty (092:1-5).
- Fail rule while the list cannot be read (D76:955-987; SAFETY.md:654-655): no Uganda customer gets an AI reply. Each `ai.reply` retries without a model call and dies into one central alert per conversation, with no hand-over.
- Cache: none, beyond the memoised Uganda gate (StaffJobsGate.php:16, :28-31; AiReplyWorker.php:2018-2029).

4. OTHER SOURCES OF NUMBERS: NOT ANTICIPATED
- No `source` column, no client id, no sync, no external writer.
  - `reason` is free text for staff.
  - `added_by` is a staff name.
  - D76 says only "the list covers every channel" (D76:854) and "staff type the real number on the AI setup screen" (D76:887).
- Schema constraints on any future source:
  - `wna_identity_fixed` names its columns explicitly (092:33). A new column added by ALTER would not be protected unless that trigger is recreated.
  - Unique-active-only (092:29) and lift-once (092:35-37) mean a "re-tag" must INSERT a new row.
  - `lift()` needs a non-blank `by` (NoAiList.php:150).
- Nearest precedents in the code (not Part X):
  - (a) `StarlinkBlockService::isVipClient` checks a uCRM client tag (R/lib/StarlinkBlockService.php:1017-1075):
    - by id first (`starlink_block_vip_tag_id`, default 84, which is South Sudan's CRM, :1036-1038), then by name (`starlink_block_vip_tag_name`, 'NO_AUTO_BLOCK');
    - from the fresh client's `tags[]` (`id`, `name`), else from `ucrm_clients_cache.json`;
    - plus an explicit client-id list.
  - (b) The `client.edit` uCRM webhook re-fetches `GET clients/{id}` and refreshes that client in the cache, "so any tag changes … are visible immediately" (R/webhook.php:2456-2489).
  - (c) `customer_lookup.php:29-30` reads tag names from the cache.
  - (d) `api_crm_misc.php:2412` and `StarlinkBlockBridge.php:304` read `attributes ?? tags ?? clientTags`, with `attributes` FIRST.
  - (e) The cache's minute-by-minute "delta" sync fetches only `clients?direction=DESC&limit=100` (R/cron_sync.php:184-206; R/includes/api/api_crm_sync.php:43-56). A tag on an older client reaches the cache only through `client.edit` or a full pull.
  - (f) Phone to client: `DishNetTools::identifyCustomerByPhone` matches the last 9 digits, first in `client_search_index.json`, then uCRM `clients?phone=` / `clients?search=` (R/lib/DishNetTools.php:29, :67-100).
  - (g) `wa_conversations.crm_client_id` is set by `linkToCrm` (R/lib/ConversationService.php:402-412). Callers: the worker (never reached for a listed number), the manual Inbox link (api_whatsapp.php:410), bulk matching (api_whatsapp.php:430, :625) and cron_wa_sync.php:223.

UNVERIFIED (the code cannot settle these; the reading that would):
- U1. Whether this uCRM's `GET /api/v1.0/clients/{id}` returns `tags` as `[{id, name, …}]` including tag 19, and whether it carries a non-empty `attributes` key, which readers (d) would read instead of `tags`. Settled by reading one client's JSON on the server for the tagged client. The uCRM version recorded for the host is 4.5.33 (docs/120 §1.3, as cited in CLAUDE.md).
- U2. Whether uCRM fires `client.edit` when a tag is added to or removed from a client. Settled by the plugin's webhook log after tagging and untagging a test client.
- U3. Whether `crm.dishnetuganda.com`'s webhook endpoint for this plugin subscribes to `client.edit`. Settled by uCRM System → Webhooks, or the plugin's webhook log.
- U4. Whether `clients?direction=DESC` orders by modification or by id. The code's comment assumes modification (api_crm_sync.php:42). Settled by comparing the response with a just-edited old client.
- U5. Whether a uCRM filter by tag exists (for example `clients?tagIds[]=19`). Nothing in the code calls one. Settled by the server's uCRM API docs, or one read-only GET.

TESTS THAT PIN PART X: R/tests/quote_followup/X_noai.php, XW_noai_web.php, mutants_X.php, WB_burst.php; R/tests/voice_ack/A_gates.php and mutants_A.php; R/tests/test_event_processor_protected.php.