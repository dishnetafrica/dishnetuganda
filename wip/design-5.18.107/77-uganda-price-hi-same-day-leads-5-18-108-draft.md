# 77 — Uganda: a "Hi" after a price reply, a same-day reminder, name and email, and leads (5.18.108 draft, carried from docs/76 on 25 November 2026)

**Status:** DRAFT; nothing is built. Parts H, S, N and L are carried over, re-mapped against 5.18.107 on 3 Dec and
reviewed nine times since; each finding is cited where it was applied (the third review's as R3-… and NL-Y…, the
fourth's as R4-… and NL-Z…, the fifth's as R5-… and NL-5-…, the sixth's as R6-… and NL-6-…, the seventh's as RV7-…
and NL-7-…, the eighth's as RV8-… and NL-8-…, the ninth's as RV9-… and NL-9-…). The ninth found nothing major, and
**the tenth (3 Dec, on `7c8f80d`) found nothing at all**: the review of these four parts is complete.
Part E (§Y) was designed on 2 Dec and reviewed four times (§Y.14–§Y.17). Parts V and U (§Z, win-back and a customer's
standing in the prompt) were asked for and designed on 3 Dec, and reviewed three times (§Z.6–§Z.8).
Part QF (the AI quotation carries the staff summary's fields: fees, monthly support, payment, Reply YES) was asked
for and designed on 10 Dec, reviewed four times, and lives in its own file: `78-uganda-quotation-fields-5-18-108-draft.md`. **Re-scoped 11 Dec (owner: "QF alone first (Recommended)"): 5.18.108 ships Part QF alone; every other part of this draft (H, S, N, L, E, V/U) moves to 5.18.109, unchanged.**

- **Why this file exists.** On 25 Nov the owner split the next version in two. 5.18.107 keeps the quotation built in
  code (Part Q), quoted customers (Part K), the "assistant off" list (Part X), F-1, F-7, F-8 and the week's items
  (docs/76). **5.18.108 gets Parts H, S, N and L** (and Part E, §Y, asked for on 28 Nov and designed on 2 Dec), carried here from docs/76 as it stood on 21 Nov after
  six reviews. The part sections, the step bodies and the decisions are word for word; §L and §P are word for word
  apart from one paragraph docs/76's review 7 found dropped and restored; §N is a selection. Review 7 (docs/76 §R.9,
  R7-R11) also corrected the step numbering below, one stale release number (§H.3) and two §N values.
- **The section letters are docs/76's**, kept so that every cross-reference still resolves: §C (Part H), §F (Part S),
  §G (Part N) and §H (Part L) are here. **A reference to any other section (§A, §B, §D, §E, §I, §J, §X, §R, …) means
  docs/76's.** The parts of §K, §L, §M, §N, §O and §P that belong to these four parts are collected at the end of this
  file under their own letters. Part E keeps its tests, decisions and limits in §Y.10–§Y.12; §K (step H0), §M (M0)
  and §N point to it.
- **Before 5.18.108 is built**, this draft is re-mapped against 5.18.107's code and reviewed, for three reasons:
  - it was written against `release/5.18.106`, and 5.18.107 changes the reply path it builds on (Parts Q, K and X, and
    the week's items in docs/76 §W, among them one reply per burst of messages);
  - **migration 092 is now Part X's alone** (`wa_no_ai`). `wa_price_hi` (§C.2) and `wa_conversations.lead_ask_at`
    (§G) move to 5.18.108's own migration, **093** (5.18.107 shipped 092 as its last);
  - **`turn.lead_ask` (§G.2) is not built in 5.18.107.** 5.18.107 adds the `turn` leaf with one boolean,
    `quotation_offer`. Part N adds `lead_ask` to it.
- **What review 6 asked for here and was never reviewed** (docs/76 §R.7): the changes in §B.6, §H (the switch list,
  §H.1, §H.10), O1b, O1c and these parts' tests.
- **The owner's decisions for these parts were answered on 3 Dec** (§O): O1, O1b, O1c, O2, O3, O4, O5, O6, O8, O9,
  O12, O14 (added by the re-map), O16 (added by its third review) and O17 (its eighth), every one as recommended. Part E's E5–E10 were
  answered on 3 Dec too (§Y.10), and V3 (win-back skips an archived client) on 5 Dec (§Z.3). O7, O10, O11 and O13 were answered on 25 Nov (docs/76 §O).
- **Scope:** Uganda only (`StaffJobsGate::applies`), each part with its own switch, off by default; South Sudan byte for
  byte unchanged. 5.18.108 is cut from 5.18.107 and can be deployed only after it.

Paths below are relative to `dishnet-hybrid-sudan/` unless they start with `docs/` (this repository's root `docs/`).

**Asked for** (owner, 18–20 Nov; paraphrased, no customer data; numbered as in docs/76):

1. **A "Hi" after prices.** After the assistant gives prices, if the customer does not answer within 4 minutes, send a
   short "Hi" from our side, so the customer feels a person is there. Choices recorded on 20 Nov:
   - the text is a setting, default "Hi";
   - an on/off switch, off until the owner turns it on;
   - at most once per conversation;
   - silent if the customer wrote back, a colleague replied or took over, the customer said STOP, or the number is staff;
   - the same sending limits as the reminders;
   - every send logged.
3. **A same-day reminder**, instead of the first reminder only after 24 hours.
4. **Name and email:** ask for them after 4–5 messages.
5. **uCRM leads.**
   - Create one also for a customer who gave only their number, filed under the number until a name arrives.
     *(3 Dec, O17: in uCRM the client is called "Customer" until a name arrives, with the number on its contact; the
     plugin's Leads page files it under the number.)*
   - Set the client custom attribute **Lead source** (key `leadSource`, attribute 8, not visible in the client zone) to
     "WhatsApp (online)".
   - Fix the three gaps: a late name, a late email, an existing client matched by phone.

---

## C. Part H — one "Hi" after a reply that gave prices

### C.1 What counts as "a reply that gave prices"

The turn counts as priced when **any** of these holds:

- **Text.** `guardReply` sets `$ai['priced']` at the end of every path that returns a reply to send:
  - **When it is computed.** On `guardReply`'s final return. In 5.18.107 that is after any Part Q block (W:960-963),
    `PlanFenceGuard` (:971), `KitTaxNote` (:982), W.3's office line (:994-1000) and Part K's `quotedTurn()` (:1004).
    So it describes the text actually sent. The guard-block and catch returns are never priced. *(Re-mapped 3 Dec,
    H-05.)*
  - **Where it is written** *(review 3, R3-H1)*. The final `return $this->quotedTurn($ai, $ctx, $prompt);` (W:1004)
    becomes `$ai = $this->quotedTurn(…);`, then the flag, then `return $ai;`. The weakened copy KRM6 anchors on that
    return line (`tests/quote_followup/mutants_KR.php:27-32`), so it is re-pointed (§L).
  - **The test.** An amount read by `ReplyPrivacyGuard::amountsIn($reply, plain)` is in **`permittedPrices()`**, or in
    this turn's **block figures**. `permittedPrices()` is a new helper split out of `permittedAmounts()`, which reuses
    it, so the guard's allowlist is unchanged. The block figures are §D.6's separate list.
  - **The move is verbatim** *(review 4, R4-H4)*. The moved lines keep their text, their indentation and the
    `$values` name, and `permittedAmounts()` calls the helper rather than keeping a copy. Weakened copies in
    `tests/test_ai_indoor_routers.php:345-351` and `tests/test_ai_unlimited_and_network.php:533-538` anchor on those
    lines, each of which must occur exactly once.
  - **What `permittedPrices()` holds.** Catalogue-derived values only:
    - hardware and accessory prices and their permitted subset sums;
    - the network-equipment and access-point/router multiples;
    - plan prices ×1–12.

    Never the customer's words, the prompt's digit runs, the customer, account, services, customer-phone or push-name
    walks, or any other scalar. So a payment number, the office number or a figure the customer typed never makes a
    reply priced.
  - **An account figure is not a price** *(H-02)*. With `ai_sales_on_all_numbers` on, the accounts and support numbers
    load the catalogue too (W:604, :619). A balance or an invoice for N months of a plan equals a plan price × N, so
    **every amount anywhere in this turn's `$ctx['account']` and `$ctx['services']`** (balance, an invoice's total and
    amount due, the last payment, a service's own price, their `_raw` included), compared on absolute value, never makes
    the reply priced. The balance is negative for a customer in credit (`lib/DishNetTools.php:255-266`), which is why
    Part K's floor compares `abs()` (W:2317) *(review, H-02a)*.
  - **A turn with a live quotation is never priced**: any turn on which `quotedLive() !== null`, whether Part K
    refused, the floor replaced the reply, the pointer went, or the floor let a reply through (W:2256-2265).
- **Quotation.** `ConnectionQuote::build()` returned ok and its block was placed. Never `COLLEAGUE_LINE`, which goes
  through the same branch and escalates (W:2463, :2473).
- **Flyer.** `maybeSendFlyer()` now returns the plans flyer row it **stored** this turn (its id and time), or null.
  - The turn counts when a row came back. `$ai['send_flyer']` is never read for this: it stays set when the flyer was
    skipped (no file, the cooldown, a failed send).
  - The flyer counts because it carries the plan list, and the FLYER rule tells the model to keep the text short
    (`lib/DishNetAiBrain.php:626-633`).

**Not priced:**
- a `SAFE_FALLBACK` reply;
- a turn that escalated, since a person owes this customer an answer;
- a turn with a live quotation (Part K);
- a voice acknowledgement;
- a photo or document by itself: the prompt ties neither to prices (`lib/MediaLibrary.php:274-312`). A priced text reply
  that also sent one is still priced; the anchor follows it (below);
- a reply that may have been sent (it returns before the bookkeeping, §B.1).

**The anchor** is the turn's **last stored outbound row of any kind**: the text, photo, document or flyer row, whichever
has the highest id. *(H-01: in 5.18.107 the photo and document rows are stored after the text row and before the flyer,
W:399-411, so anchoring on the text row would let gate 3 see them and end every such "Hi" as `superseded`.)*
`maybeSendPhoto` and `maybeSendDocument` return the row they stored, as `maybeSendFlyer` does.

### C.2 The record — `wa_price_hi` (migration 093)

**One row per priced turn:**
- **who and where:** `id`, `conversation_id`, `channel`, `phone` (international digits);
- **the turn:** `inbound_message_id`, the priced turn's own inbound row, found by the event's `wa_message_id`;
- **the anchor:** `anchor_message_id` UNIQUE, `anchor_at` (UTC), and `due_at` = anchor + `price_hi_minutes`;
- **the claim:** `claim_token`, `claimed_at`, `send_started_at`;
- **the outcome:** `outcome` (`NULL` · `claimed` · `sent` · `skipped` · `failed` · `uncertain`), `reason` (a fixed code),
  `wa_message_id`;
- **when:** `created_at`, `settled_at`.

**Where it is written.** In `AiReplyWorker::handle()`'s never-throw section, **after the photo, document and flyer steps
(after W:411) and before the lead block (W:412)**, so the flyer's outcome is known. In 5.18.107 the section continues
after the lead block with Part K's alert (W:465) and the hand-over (W:467-475).

**What it must have.**
- `handle()` keeps the id `storeMessage()` returns for the text row. If that is null, the row is looked up by
  `wa_message_id`.
- **If the anchor row, or the turn's inbound row, cannot be found, no `wa_price_hi` row is written.** Neither id is
  ever null.

**When it is written.** Only on Uganda (`StaffJobsGate::applies($config, $dataDir)`, review 7, RV7-2), when the switch is on and `convId > 0`. An error writing it costs the "Hi", never the
reply.

**Any later reply settles a pending row.** Every AI reply on the conversation, priced or not, settles a still-pending
row as `skipped: superseded`, from the same section, **under the same Uganda check** *(review 8, RV8-H2)*.

**Its own try.** The write and the settle sit in a `try` of their own inside the post-send block (W:371-478). That
block is one `try` whose `catch` (W:476) would otherwise skip the lead capture, its `crm.lead.sync` emit (W:415-460),
Part K's alert (W:465) and the hand-over (W:467-475). So a failure here costs only the "Hi"; the reply has already
been sent (W:343). The settle needs this as much as the write: it runs on every reply, escalated and Part K turns
included, which are never priced *(review 9, RV9-H1)*.

**One seam** *(review 9, RV9-H2)*. The write and the settle go through one object that a protected factory on
`AiReplyWorker` returns, with every statement passing through one method, as `burst()` (W:1787-1795) and
`BurstMerge::run()` (`lib/BurstMerge.php:178`) do. A test subclass, as `tests/quote_followup/wb_worker.php` does
for the burst, can then record and count the statements, and make the write or the settle throw.

**The phone is erasable** *(H-11)*: `wa_price_hi.phone` gets an erase-only trigger, as 089's ledger tables have
(`was_phone_erase_only`, `wsm_phone_erase_only`), and `sf_erase` (`tools/sales_followup.php:770-826`) blanks it with
its own count line. **`sf_erase` also settles every unsettled row of that phone `skipped: erased`**, and the pass
refuses a row whose phone is blank. `sf_erase` records no opt-out and leaves `wa_conversations.phone` as it is, so
gate 12 alone would not stop it *(review 2, RH-2)*.

**The migration** follows 089–092:
- it checks itself into `_schema_checks`;
- its comments and statements obey the splitter's rules;
- there is no `CREATE` or `INDEX` in the self-check.

### C.3 The timer — exact when possible, master as the safety net

1. **Sleepers, spawned by `run_worker.php`, never by `handle()`.**
   - `handle()` records each distinct **15-second bucket** among the `due_at` values it writes during the run.
   - After `AiReplyWorker::run()` returns, when WorkerBase has already released its lock, `run_worker.php` spawns one
     `php cron/price_hi.php --wake <due_at>` per recorded bucket. It uses the webhook's `@exec` pattern
     (`evo_webhook.php:517-555`, `@exec` at :550).
   - The spawned shell **closes every descriptor above 2 before it execs PHP**, so a sleeper never keeps a lock its parent
     held. That includes master's own lock, when `run_worker` runs inside master.
   - Uganda only. South Sudan's `run_worker.php` spawns nothing.
2. **The script.**
   - It **refuses a `--wake` more than 30 minutes away, judged on the requested `due_at` before any rounding**. Since
     `price_hi_minutes` is at most 30, it never refuses a legitimate wake.
   - It sleeps until the **end of that wake's 15-second bucket**, then runs one pass. The pass handles every row due by
     then.
   - A per-bucket lock file keeps it to one sleeper per bucket.
3. **Master.** A Uganda-only job, `price_hi` (interval 60, so every cycle), runs the same pass. A row waits for master only
   when its sleeper died or its spawn failed. It is then about 5 minutes late, still inside the 10-minute lateness limit.
   - **Its place in the list** *(review 5, R5-H2)*: before `notify_retry`, next to `ai_reply`
     (`cron/master.php:194`). Ruling R1's four lines then stay last, straight after `notify_retry`, as
     `tests/test_cron_keepalive_order.php:100-102`, `tests/wa_offers/I_job.php:79-85` (I03) and the offers switch's
     own precondition (`lib/OfferSwitch.php:512-527`, `master_lines`) require. The job is not appended at the end,
     although master's comment there (`:303-307`) invites it.
4. **One pass at a time**, under `flock` on the job's lock. The order inside a pass, as `OfferSender` does it:
   1. **The stale sweep, two-sided** (`OfferSender.php:261-272`):
      - a row `claimed` for longer than one send can last **with `send_started_at` set** is settled `uncertain`
        (`stale_claim`) and never sent;
      - one **without it** goes back to `NULL`, since it never reached WhatsApp.
   2. **The claim.** Each due row is claimed with a token: `UPDATE … SET outcome = 'claimed', claim_token = ?,
      claimed_at = … WHERE id = ? AND outcome IS NULL`.
   3. **The gates.** Gates 1–14 (§C.4) run on the claimed row. A skip settles it `WHERE id = ? AND outcome = 'claimed'
      AND claim_token = ?`.
   4. **The release.** Gate 15 (spacing or the hourly cap), and gate 9 when the assistant-off list cannot be read
      *(H-07a)*, **release** the claim, setting `outcome = NULL` under the
      token. The row is pending again, and gate 2 or a later reply can still end it.
   5. **The stamp.** `send_started_at` is stamped under the token **immediately before** `sendText`.
5. **Too late is never.** A row due more than `price_hi_max_late_minutes` ago (default 10) is settled `skipped: too_late`
   and never sent.

### C.4 The gates, run on the claimed row in this order

| # | Gate | Code |
|---|---|---|
| 1 | switch off, not Uganda, `ai_enabled` off, or the sending ledger off (`wa_send_ledger` not `on`): gates 14 and 15 read `wa_auto_sends`, which is written only while the ledger is on | `off` |
| 2 | more than `price_hi_max_late_minutes` past `due_at` | `too_late` |
| 3 | any outbound row with an id above `anchor_message_id` on **any conversation of the phone that is not category `staff`**: assistant, plugin (a quotation sent on the support number included) or agent | `superseded` |
| 4 | the customer wrote, in either way: (a) an inbound row with an id above `inbound_message_id` on any conversation of the phone; (b) a `wa_seen_marks` row with direction `in` for the phone, on any channel, with `seen_at` at or after the priced turn's inbound row's `created_at`, the same window as (a); both are written with `datetime('now')` (`migrations/089:147`, `lib/ConversationService.php:784-785`) *(review 8, RV8-H1)*. No time clause on (a): ids are what order them | `replied` |
| 5 | a person acted: `HumanTakeover::since($pdo, $phone, $convIds, anchor) !== null`, which is time-bounded (§I.1) | `person` |
| 6 | the AI's pause is running (`human_active` and within `wa_human_cooldown_minutes`) | `paused` |
| 6b | the conversation is in state `needs_human`: a person owes this customer an answer, as `FollowUpPolicy::mayAutoSend` already rules (`:133-136`). Production held 452 such conversations on 3 Dec *(H-03)* | `needs_human` |
| 6c | the conversation's `status` is not `active`: a colleague closed or archived it in the Inbox, **at any time**, which writes no message or event (`includes/api/api_whatsapp.php:437-443`). Nothing reopens a closed chat: a new message finds the row as it is (`lib/ConversationService.php:228-244`), and the assistant keeps answering there, since `handle()` never reads `status`. So a chat ever closed never gets a "Hi". The enquiry ladder opens no new follow-up on such a chat (`cron/followup_scan.php:111`), though one already open goes on, as today *(review 2, RH-1; review 3, R3-H2; review 4, R4-H1)*. **A second writer:** `cron_wa_bot.php:46-52` closes every chat silent for 24 hours. It is commented out of master (`cron/master.php:229`) but could run from a crontab; if it runs, no returning customer ever gets a "Hi" (§N) *(review 4, R4-H2)* | `closed` |
| 7 | an `ai.reply` or `ai.voice_ack` for any conversation of the phone is `pending`, `processing`, or `failed` with attempts left | `busy` |
| 8 | a live quotation for the phone, or `unknown`, when Part K's switch is on (`QuoteInPlay::forPhone`); this fails towards fewer messages | `quoted` |
| 9 | a colleague's or staff number (`ColleagueNumbers`, `StaffDirectory`), or a number on the "assistant off" list (Part X, `NoAiList::listedId`). **A list that cannot be read releases the claim**, as gate 15 does, so a later pass retries and gate 2 ends the row; it is never sent *(H-07)* | `staff` / `no_ai` |
| 10 | `AutomationPolicy::refusal()` not empty | `policy` |
| 11 | `OwnedNumberHold` holds the channel | `held` |
| 12 | `ContactOptOut::blocks(phone, channel, CLASS_PROACTIVE)`, which is what STOP records | `opted_out` |
| 13 | outside the reminders' window, `FollowUpPolicy::withinSendingWindow` (Monday to Saturday, 08:00–20:00), unless the owner chooses otherwise (O2) | `window` |
| 14 | another row of this conversation (`id <> ?`) **sent, uncertain or claimed** within the period of decision O1; then, if the owner chooses O1b, an automated message of the person kinds already went to this phone today (`phone_today`, `lib/WaSendBudget.php:319-326`); then, under decision O1c, the daily limit for the "Hi" | `once` / `phone_today` / `daily_cap` |
| 15 | the handset's ledger spacing or hourly proactive cap not met, read from `wa_auto_sends` as `WaSendBudget::claim` reads it (`:275-317`) | **releases** the claim (§C.3.4) |

### C.5 The send, the row and the ledger

1. **The send.** `EvolutionApiService::sendText($channel, $phone, $text, ContactOptOut::CLASS_PROACTIVE)`. A STOP then
   blocks it at the transport as well.
2. **On success:**
   - **Claim the echo first** (`EvoWebhookGuard::claim`, as `followup_send.php:358-365` does). An unclaimed short "Hi" is
     stored as "Team" and sets `human_active` for good.
   - **Then store it:** direction out, role **`assistant`**, agent **`DishNet AI`**, the `wa_message_id`, metadata
     `{source: price_hi, price_hi_id}` passed as an array, so `storeMessage` encodes it once (H-11).
   - **Record it in the ledger:** `WaSendBudget::record($handset, 'other', 'price_hi:<id>', 'sent', ['wa_message_id' =>
     <the send's key id>])`. Every existing caller passes the id, because `HumanTakeover`'s "not ours" exclusions key
     on it (`lib/HumanTakeover.php:174-190`). Without it, a "Hi" echo stored as "Team" would read as a person acting
     *(review 2, RH-3)*.
   - **Settle the row** `sent`.
3. **On failure:** the row is settled `failed`. It is never retried.
   - **Refused by the send policy** (`EvolutionApiService::policyRefused`) → `skipped: policy`, **no ledger row** (a
     recorded ref would make `record()`'s INSERT OR IGNORE drop a later real one, as `followup_send.php:338-349`
     explains), never retried *(H-09)*.
   - **Suppressed by an opt-out at the transport** → `skipped: opted_out`, no ledger row.
4. **When it may have been sent:** the row is settled `uncertain`, and the ledger row is recorded as may-have-been-sent
   (with `wa_message_id` whenever the answer carried one),
   as `followup_send` and `VoiceAck` do, so spacing counts it. It is never sent again. The remaining risk is in §P.
5. **A colleague's typed "Hi" is never treated as automation**, however much it looks like `price_hi_text`.

**Why not a new ledger kind.** `wa_auto_sends.kind` is fixed by a CHECK (089:86-100). Rebuilding the append-only ledger
under its `was_never_deleted` and `was_identity_fixed` triggers would put the record of every automated send at risk.

**What being `other` means.**
- It is not proactive (`WaSendBudget::PROACTIVE`).
- It counts in every claimer's spacing (`:275-283`).
- It does not count in the proactive caps or `phone_today`.

**So:**
- **A "Hi" never cancels or skips another sender for the day.** It is not proactive, so it counts in neither the caps nor
  `phone_today`. Billing reminders, win-back and briefs are record-only and are never deferred.
- **It can delay one.** Every claimer on the same handset is deferred `spacing` until the "Hi" row's `claimed_at` plus
  `wa_send_gap_min_s` (default 60 s). This holds whichever customer that claimer is for. The claimers wait for their next
  pass: quote chase steps, claim-mode enquiry follow-ups (`followup_send`, up to about 300 s later), offers (released to
  `retry_at`), the staff daily list and voice acks.
- Gate 15 holds the "Hi" to spacing and the hourly cap. Gate 14 adds O1b's per-person rule and O1c's daily limit, if the
  owner chooses them.
- **Without O1c, the "Hi" is bounded only** by the window, by spacing (about one a minute per handset), by the hourly
  gate when other senders have filled the hour, and by O1. That departs from the recorded "the same sending limits as the
  reminders", so O1c asks the owner.

### C.6 Settings, screen, tool, log

| Key | Default | Notes |
|---|---|---|
| `price_hi_enabled` | off | refuses to turn on while `wa_send_ledger` is not `on` (gate 1) |
| `price_hi_text` | `Hi` | at most 160 characters; **refused if it contains a digit, or if `EmailReplyPolicy::scanForEscalation` matches it**: the stored "Hi" is in the 60-message thread the follow-up gate scans, so an escalation word would close every enquiry follow-up as `escalated` *(H-08, as Part E's §Y.6)*. A matching stored value falls back to `Hi` with a warn line |
| `price_hi_minutes` | 4 | 2–30 |
| `price_hi_max_late_minutes` | 10 | 1–60 |
| `price_hi_daily_cap` | — | only under O1c (b): the "Hi"'s own daily limit per WhatsApp number |
| period (O1), window (O2), per-person rule (O1b), daily limit (O1c) | — | the owner's decisions |

**O1c in the code's terms.**
- **Option (a)** counts, inside gate 14 only, on the handset and the Kampala `local_day`:
  - the proactive rows of `wa_auto_sends` (`proactive = 1`);
  - plus the "Hi"'s own rows (kind `other`, `ref LIKE 'price_hi:%'`).

  It skips the "Hi" once that count reaches `wa_send_daily_cap` (default 60), the ledger's per-handset daily cap. That
  cap counts **every proactive row, claimed or recorded** (the daily cap `WaSendBudget.php:308-316`, the hourly cap
  `:299-306`; `PROACTIVE` at `:40`): quote chase steps, offers, follow-ups, payment reminders, **win-back** (Part V
  turns it on), briefs and the staff list *(H-10, H-10a)*. In the recorded state no enquiry reminder
  claims: they run in record mode, limited only by `followup_daily_cap` (3 per number per UTC day, §B.5). Counting the
  "Hi" against that limit instead would allow about three a day per number.
- **Option (b)** counts only the "Hi"'s own rows against `price_hi_daily_cap`.
- **Either way** the count is read in the pass, so `WaSendBudget::claim()` and every other sender are unchanged. Both
  counts read `wa_auto_sends`, which is written only while the ledger is on; that is why gate 1 requires it.

- **Where they are set:** Engage → WhatsApp → AI setup, and `tools/set_config.php` (declared in `$FLAGS`).
- **The log:** one line per decision, with the conversation id and the reason code, **never the phone**.

### C.7 How the "Hi" meets the rest

- **Enquiry ladder.**
  - The "Hi" moves `last_agent_at` only. The ladder counts from `last_customer_at`, so the "Hi" neither resets nor
    blocks it.
  - A customer who answers the "Hi" starts a new quiet spell and closes any open follow-up (CASE C,
    `cron/followup_close.php:53-58`).
  - Since the "Hi" never cancels another sender, **a customer can get a "Hi" and a same-day reminder on the same day.**
- **Quote chase and offers** are never cancelled by the "Hi". At most one spacing gap or their next pass delays them.
  With O1b, the "Hi" yields to them when they went first.
- **Part X:** a number on the "assistant off" list never gets a "Hi" (gate 9). A priced reply cannot happen there anyway:
  the assistant does not answer.
- **Quotations.**
  - A quoted customer gets no "Hi": a turn with a live quotation is never priced (§C.1), and gate 8 skips a live
    quotation at send time.
  - Gate 3 skips the row when a quotation is sent on the support or accounts number during the wait.
- **Part E** *(H-04)*.
  - While C1–C5 hold, an existing customer's turn returns before `askBrain`, so no reply to them is ever priced.
  - Their fixed reply follows a new inbound row, so gate 4 ends any pending row, and it is stored as an assistant row,
    so gate 3 does too.
  - The assistant can still answer an existing customer, and may price:
    - when C1–C5 fail: an E4 outage, a failed services read, conversation 0, an ambiguous identity, or the switch off;
    - and, with C1–C5 holding, when Part E's claim cannot be written (A2).

    Gate 6b holds the "Hi" only where Part E's mark is on **this** conversation. It is never on a `human_active` chat
    (about 16 % on 3 Dec), where Part E does not mark, nor on another conversation of the same phone *(H-04a)*.
- **The five salesperson lines** *(HS-12)*. They are staff-owned channels, so `OwnedNumberHold` holds them (gate 11)
  unless `wa_followups_on_owned_numbers` is on. Neither the "Hi" nor the same-day reminder goes there while it is off.
- **A chat a colleague once answered** *(HS-13)*. It stays `human_active` (§Y.2, about 16 % on 3 Dec). It can still
  get a "Hi", because gate 6 is timed (5 minutes in production). It never gets an enquiry follow-up, the same-day
  reminder included, because the ladder's check is untimed (`cron/followup_scan.php:112`).
- **A chat ever closed in the Inbox** *(review 3, R3-H2)*. Gate 6c is untimed, and nothing sets `status` back to
  `active`, so such a chat never gets a "Hi", although the assistant still answers and prices there. No new enquiry
  follow-up is opened there (`cron/followup_scan.php:111`), but one already open when the chat was closed goes on,
  Part S's step included, as today: only the scan reads `status` *(review 4, R4-H1)*.
- **Burst merge** (on in production) *(HS-14)*. A burst merged into one priced reply writes one row, whose
  `inbound_message_id` is the newest event's row. An older event carried by a newer one writes and settles nothing.

---

## F. Part S — a same-day reminder

### F.1 The schedule becomes a function

`FollowUpPolicy::schedule(array $config, ?string $dataDir): array` replaces the constant's readers:
- on Uganda with `followup_same_day_enabled` on: `[1 => N, …]`, with N = `followup_first_hours` (default 3, range
  1–12), in the shape the owner chooses (decision O3);
- otherwise: `[1 => 24, 2 => 72]`, exactly as today.

**South Sudan does not change.**

**How it reaches the readers.** `FollowUpService` is built with a PDO only, at 14 production sites. So the schedule is
passed in where it is needed, and the constructor stays as it is:

| Reader | How it gets the schedule |
|---|---|
| `open()` | from `cron/followup_scan.php:195`, passed in |
| `recordSend()` | from `cron/followup_send.php:419`, passed in, for its `nextDueAfterSend` call (`lib/FollowUpService.php:780`) |
| `cron/followup_scan.php:119` and `isFollowable` (`lib/FollowUpPolicy.php:404`, called at `followup_scan.php:149`) | from the config |
| `FollowUpPolicy::dueAt` | takes the schedule as a parameter. `open()` passes what it got from the scan; `nextDueAfterSend` passes what it got from `recordSend`, both for the customer anchor and in its gap lines (`:264-265`) |
| `cron/followup_run.php` (the WAIT cap at `:189-192`) and the evaluator's same-day flag | from the config *(review 2, RS-2)*. **The run works the flag out**, from `$ugRun` (`StaffJobsGate::applies($config, $dataDir)`: the gate needs the data directory, `lib/StaffJobsGate.php:9-11`), the switch and `$fu['last_customer_at']`, and sets it in a field of `$fu` on a line before the `evaluate()` call. The evaluator's constructor (`lib/FollowUpEvaluator.php:36-40`) is unchanged, and its prompt reads only that field *(review 4, R4-S2)*. The call at `:175` is unchanged, because `tests/test_pilot_safety.php:594-599` anchors on it *(review 3, R3-S1)*; so are the lines `tests/quote_followup/mutants_U.php:245-255` anchor on |
| `tools/followup_doctor.php:88`, `:108` and `:113` | the same config as `:88`: the candidate query, the "qualifies N h after" message and the `isFollowable()` call |
| the training page (`tabs/help/training.php:340`) and the owner's report (repository-root `scripts/enquiry-followup-report.php:290-325`, not under the plugin) | text and query updated |

**`nextDueAfterSend` uses the schedule passed in for both the customer anchor and the floor.**
- **The "replace" shape `[1 => N, 2 => 72]` only:** step 2 comes no earlier than 24 h after the step-1 send.
- **Everywhere else** the gap formula stays: send + (SCHEDULE[n] − SCHEDULE[n−1]).
  - With `[1 => 24, 2 => 72]` that is 48 h, checked by value on South Sudan and on Uganda with the switch off.
  - Under the "add" shape `[1 => N, 2 => 24, 3 => 72]` every step uses it: step 2 comes at send + (24 − N), and step 3
    at send + 48 h.
- **Under "add",** the per-row `max_attempts` written at `:125` is the Uganda value, because the gate and the close job
  read only the row.

### F.2 What "same day" gives in practice

- A customer who writes at 10:00 gets the reminder at about 13:00 (N = 3), once the run has judged it.
- A customer who writes after 17:00 gets it at the next opening, 08:00 the next working day. The window is unchanged.
- **Who it reaches** *(re-mapped 3 Dec, HS-12, HS-13)*. Only chats no colleague has ever answered: the ladder's check
  on `human_active` is untimed (`cron/followup_scan.php:112`), and about 16 % of conversations were `human_active` on
  3 Dec. And not the five salesperson lines while `wa_followups_on_owned_numbers` is off (`OwnedNumberHold`).
- **Part E** *(S-02)*.
  - After Part E's fixed reply, the existing customer counts as quiet for `isFollowable`, since either side speaking last
    counts (`lib/FollowUpPolicy.php:379-390`). So the scan opens a follow-up for them.
  - Under Part S the run asks the model about 3 hours later instead of 24.
  - The draft never sends itself: the content level is `account` for an `ai_identified` link, and the chat is
    `needs_human`. But it lands in the approval queue the same day and uses one of the run's limited model calls
    (`followup_run_limit`).
  - E3 keeps follow-ups running, so this is stated, not removed.

### F.3 At most one enquiry follow-up a day per person

With S on, the run and the sender refuse a second enquiry follow-up to the same phone on the same Kampala day, whatever
the ledger mode. The row is deferred to the next opening. Without this, every reply from the customer starts a new spell,
and each spell earns its own same-day reminder.

### F.4 Capacity: the owner must raise two numbers

- **`followup_daily_cap`** is **3 per number per UTC day** (recorded live). With a same-day step, the first three
  same-day reminders use the whole day's cap. O3 asks for the new value.
- **`followup_run_limit`**: 2 every 10 minutes judges 288 follow-ups a day, each a model call.

### F.5 The drafter

- **On a same-day step the evaluator's prompt says not to name the day of the customer's message at all**: no
  "today", "yesterday" or "this morning". The run decides it is a same-day step and passes that in `$fu` (§F.1);
  `cron/followup_run.php:175` stays as it is (R3-S1, R4-S2).
  - **Why a prohibition, not "it is today"** *(review 4, R4-S1)*. A draft can leave on a later Kampala day than it
    was written: an approved draft held for the window (`cron/followup_send.php:227-228`), a step §F.3 defers to the
    next opening, or an approval-only draft (§F.2) a person approves the next day. Nothing re-writes a draft before it
    is sent; its only age limit is `followup_max_age_hours` (`:207-209`). Wording that names no day stays true
    whenever the draft goes.
- A `WAIT` verdict on a same-day step is capped at the next step's due time where the WAIT's due is set,
  `cron/followup_run.php:189-192`. The evaluator's own clamp of `next_due_hours` (`lib/FollowUpEvaluator.php:238-240`)
  stays as it is. *(Re-mapped 3 Dec, S-01.)*

### F.6 Settings

| Key | Default |
|---|---|
| `followup_same_day_enabled` | off |
| `followup_first_hours` | 3 |
| `followup_daily_cap` | raised by the owner |

---

## G. Part N — name and email after N messages

### G.1 The count

The inbound rows of the conversation (`wa_messages`, `direction = 'in'`).

**Counted:**
- text rows;
- voice notes (`media_type = 'audio'`), whether the body is still `[AUDIO]` or already a transcript.

**Not counted:**
- the STOP message;
- the bare placeholders `[IMAGE]`, `[DOCUMENT]`, `[VIDEO]`, `[STICKER]`, `[CONTACT]` and `[OTHER]` (`lib/WaInbound.php:183-199`);
- a bare `[LOCATION]`; a readable pin (`[LOCATION] lat, lng …`) counts as text.

Reactions are never stored. `wa_conversations.message_count` cannot serve: it counts both directions.

**Burst merge** (on in production since 1 Dec) *(re-mapped 3 Dec, N-10)*. N inbound rows can arrive in one burst and
get one reply (W:315), so the question can come on the conversation's first reply. The count stays on inbound rows.
O9's question says so.

### G.2 When

The conditions fall in two groups.
- **Items 1–7 and 7b** are decided in `buildContext()`, before the model is asked. They set `turn.lead_ask`, which
  travels into the context as §D.4 describes, sales and legacy channels alike. The leaf controls only §G.3.2's "end
  without a question of your own" line.
  - **The leaf is merged, never assigned** *(N-1)*. In 5.18.107 the worker assigns `$ctx['turn'] = ['quotation_offer' =>
    true]` (W:701), and `BrainContext::CONTRACT['turn']` is `['quotation_offer']` alone (`lib/BrainContext.php:102`,
    built at :268-271). So W:701 becomes `$ctx['turn']['quotation_offer'] = true`, the worker writes
    `$ctx['turn']['lead_ask'] = true`, `CONTRACT['turn']` becomes
    `['quotation_offer', 'lead_ask']`, and `build()` carries each leaf on its own, only as a true boolean.
  - **After Part E's check, before `askBrain`** *(N-3, N-4)*, the worker runs Part L's `captureContact()` (§H item 1)
    and then re-checks item 3 strictly. If it fails, it drops `turn.lead_ask` and builds the context again, as Part U's
    recompute does (§Z.2.2). A turn Part E answers with its fixed reply therefore creates no lead and asks nothing.
  - **Part U's recompute** (§Z.2.2) also re-decides exit (b) and items 1–7b, and rebuilds `turn`.
  - **One order** *(review, NL-R8)*: Part E's check → Part U's recompute → `captureContact()` → strict item 3 (drop
    `lead_ask` and rebuild if it fails) → `askBrain`. The recompute therefore never sets the leaf again after the strict
    check dropped it, and `captureContact()` uses the exit (b) decided after the recompute.
- **Items 8–10** depend on the model's reply. They are checked again **after the guard**, before `lead_ask_text` is
  appended (§G.3.1).

The offer flag is never used as a stand-in for item 8. With Q on, that would switch Part N off on almost every prospect
turn.

1. **The LEAD instruction is in this turn's prompt.** One shared predicate, beside the prospect predicate, so the gate
   cannot drift from `buildSystemPrompt`:
   - `ai_lead_capture` is on;
   - `ai_qualification` is on;
   - the number sells;
   - the prompt is not in override mode with a non-empty custom text;
   - and `shopbot_ai_url` is empty: the external brain never gets the "no question" line, since `ShopBotPayload`
     carries no `turn` (`lib/ShopBotPayload.php:122-160`) *(N-9)*.

   Otherwise nothing could record the answer, so the question is not asked and `lead_ask_at` is not used up.
2. **The prospect test**, as one shared predicate that `prospectRules` and Part N both use. It takes explicit inputs,
   with three exits:
   - (a) a selling number;
   - (b) no identified customer;
   - (c) not an ambiguous identity.

   **On exit (b):** the worker decides it, because only the worker holds the client id and the lead store.
   - **Where it applies:** on every line with registry role `sales` (the sales number and the salesperson lines), the
     contract path (W:263, :570) *(L-4)*.
   - **What happens:** when the matched uCRM client is one this plugin created as a lead, the worker passes the brain a
     context **without `customer`**. That means the lead carries `crm_created_by_plugin`, the client is still a lead
     by **uCRM's own flag** (read as the next bullet says, never the context's `is_lead`, which folds in `clientType` 1
     and stays true after uCRM converts the client, L-4) or that flag is unreadable, and it has no service.
     `prospectRules` then works as for any prospect, and the sign-up posture is skipped (§H.4).
   - **uCRM's own flag** *(review 3, NL-Y2)* is read one way wherever this design reads it (here, §H item 4, O14 and
     Part U's standing):
     - `customer._raw.isLead` when uCRM's full record was fetched;
     - on the index-row fallback, `_raw.is_lead`. `identifyCustomerByPhone` keeps the index row when
       `GET clients/{id}` fails (`lib/DishNetTools.php:129-135`), and `ClientSearchIndex` derives `is_lead` from
       `isLead` alone (`lib/ClientSearchIndex.php:93`), so it is the same flag;
     - otherwise the flag is **unreadable**. For exit (b) and O14, a plugin-provenance client whose flag is unreadable
       counts as a lead: in a full outage both uCRM reads fail, which is the case exit (b) is for (§Z.2.2).
   - **With Part U on (§Z.2.2)** this exit is decided on the standing: provenance, a lead flag that is not false, and a
     standing that is none of `existing`, `former` and `other`.
   - **Support and accounts keep today's posture** for such a client: `customer` stays present, with no prospect block.
     Their legacy context also loads `account` and `services` for an identified caller, so dropping `customer` alone
     would contradict itself. An accounts prompt would say "not identified" next to an ACCOUNT block. Their CUSTOMER
     block never names the caller by their phone number (§H item 12, NL-5-1).
3. **Something will hold the answer.** **One rule decides "the lead that will hold the answer"**, for `captureContact()`,
   this item, item 6 and `capture()` alike *(review, NL-R2)*. On Uganda, `AiLeadService::linkedIndex` skips closed leads,
   as `LeadMatcher` does (`lib/AiLeadService.php:365-387`; `lib/LeadMatcher.php:45`). That changes 5.18.107's
   `capture()`: an answer on a conversation whose linked lead was marked won, lost or dead (`LeadMatcher::CLOSED`,
   `lib/LeadMatcher.php:24`) lands on the open lead, not the closed one. **With no open lead**, `existing()` finds
   none, so the creation floor decides (`lib/AiLeadService.php:149-152`): a qualified LEAD creates a new open lead, a
   won customer's included, where 5.18.107 enriched the closed lead *(review 4, NL-Z9)*. **It applies only while `lead_ask_enabled` or `lead_contact_enabled` is on** *(review 3, NL-Y10)*; with both
   off, `linkedIndex` and `capture()` are 5.18.107's. In `buildContext`, provisionally: a lead already exists for the phone, or
   `lead_contact_enabled` is on (Part L creates one). **Then strictly, after `captureContact()`** *(N-4)*: a lead that is
   not closed exists for this phone now (`LeadMatcher` skips closed leads, `lib/LeadMatcher.php:40-46`). If not,
   `turn.lead_ask` is dropped. Otherwise the answer could fall below the lead floor (`lib/AiLeadService.php:149-152`)
   and be recorded nowhere.
4. **The count** has reached `lead_ask_after` (decision O9, default 4).
5. **No conversation of this phone** has `lead_ask_at` set, so a person is asked once, whatever number they write to.
6. **The lead for this phone lacks a real name or an email.**
7. **No quotation in play** (when Part K is on): `quotedAnswer === null`, neither live nor `unknown`, as Part Q reads
   it (W:2411) *(N-7)*.
7b. **No colleague has replied in this conversation** *(N-5)*: `HumanTakeover::since($pdo, $phone, [$conv], start)` returns
   none of `team_message`, `inbox_reply` or `handset_media`, as Part E's form 2 reads it (§Y.5). **`start` is a fixed early time**
   (`1970-01-01 00:00:01`), so the whole conversation counts. A colleague can act before any counted inbound row:
   - opening the chat from the handset or the Inbox, or answering a first message that was a bare `[IMAGE]` *(review,
     NL-R1)*;
   - **sending a voice note, photo or document from the handset before the conversation exists.** That records only a
     seen mark, keyed by phone and channel, and the conversation is created later by the customer's first message
     (`evo_webhook.php:187-193`; `lib/ConversationService.php:246-249`). So even its `created_at` comes too late
     *(review 2, NL-X1)*. With a 5-minute pause in production and `human_active` never cleared, the
   assistant resumes 5 minutes after a salesperson's reply; without this item it could then ask that salesperson's
   customer for their name and email. The same item gates Part L's number-only creation.
8. **(After the guard.) The turn placed no Part Q block.** The question waits for the next eligible turn. `guardReply`
   sets `$ai['quotation_placed'] = true` only when the built block, not `COLLEAGUE_LINE`, was placed (W:960-962), and
   item 8 reads that field *(N-8)*.
9. **(After the guard.) The reply is not** a `SAFE_FALLBACK` (a guard block or a guard error), a Part K refusal or floor, a
   builder refusal at reply time, or an escalation (`$ai['escalate']` set).

10. **(After the guard.) Item 6 again**, against the stored lead merged with this turn's cleaned `$ai['lead']`: a name
   not equal to the phone and a valid email. A customer who typed both in the message that reached the count is not
   asked for them, and `lead_ask_at` stays empty. This turn's LEAD is merged only after the send (W:412-460), so the
   stored lead alone would still lack them *(review 2, NL-X2)*.

When items 1–7b hold, the worker sets **`turn.lead_ask`** in `buildContext()`. The question is appended only when the leaf
is set **and** items 8, 9 and 10 hold after the guard.

### G.3 How

1. **The question.** After the guard, when `turn.lead_ask` is set and items 8–10 hold, code adds `lead_ask_text` as the
   last line of the reply. Its default follows decision **O12**:
   - **(a), recommended:** "So we can send you a written quotation, may I have your full name and email address?"
   - **(b):** "So our team can follow up with you, may I have your full name and email address?"
2. **One question only.** On that turn the both-paths helper (§E.2.1) reads `turn.lead_ask` and adds: "this turn, end
   without a question of your own; the system adds one".
   - **It carries its own precedence** *(N-2)*, as Part Q's marker line does (`lib/DishNetAiBrain.php:645-646`): "In that
     reply this holds whatever else these instructions say, including any instruction to ask for a name or an email."
     In append mode the settings text comes last in the prompt (`:272`).
   - **The settings text's NAME AND EMAIL paragraph is removed by a guarded script, v11**, not by hand. It refuses unless
     the saved text is v10 by sha256 (`fb5bf654…bc2f`). It removes the paragraph at an anchor that must occur exactly
     once, keeps v10 at mode 0600, and mirrors both stores, as `scripts/assistant-text-v10.sh` did. **It also refuses
     unless the installed plugin is 5.18.108 and `lead_ask_enabled` is on**, as the v10 script refused on its version
     and switches (repository-root `scripts/assistant-text-v10.sh:19-21`): saved with the switch off, nobody would be
     asked (NL-R7) *(review 3, NL-Y8)*.
   - **The website chat reads the same text** *(review 3, NL-Y8)*. `web_chat.php` loads the same settings (`:76`) and
     builds the same brain (`:270`), which appends the custom text with no transport check
     (`lib/DishNetAiBrain.php:261-272`). So v11 also takes the NAME AND EMAIL paragraph out of the website's prompt,
     and nothing asks there instead: Part N runs only in the WhatsApp worker. **The e-mail drafter reads it too**
     (`cron/inbound_mail.php:67`; medium `email`, no transport, `lib/InboundMailWorker.php:254-258`), so its drafts
     lose the paragraph under either O16 choice *(review 4, NL-Z8)*. Decision **O16**. Under O16 (b), v11
     moves the paragraph, word for word, into a website-only addition (`bot_custom_instructions_web`, appended only
     on transport `web`), and the v10-restore empties that setting as it restores v10.
   - **Its result is checked** *(review, NL-R6)*. The text lives only on the server (the repository is public), so
     V11's hash cannot be fixed in review as V10's was. Instead the script saves only a result that is exactly v10 with
     that one paragraph removed: re-inserting the paragraph at its place must give V10 byte for byte. It records the
     result's sha256 beside the kept v10, and **the v10-restore refuses unless the saved text matches that record**, or
     is already V10.
   - **Its v10-restore** is a separate script behind a typed `RESTORE`. It is handed over separately, never in one
     block with the save (CLAUDE.md "Always").
3. **Marking it asked.** `lead_ask_at` is written **only when the question was actually appended**:
   - in the never-throw section after a successful send;
   - in its own try/catch, in the may-have-been-sent branch (W:356-365), when the text sent carried it.

   Otherwise it stays empty, and the question moves to the next eligible turn. That includes 5.18.107's F-7 branch: a
   reply an opt-out suppressed sends nothing (W:350-354) *(C-1)*.
4. **The answer** is recorded as today: `<<LEAD {name, email}>>` → `AiLeadService`. Part L makes a real name replace the
   number.
5. **What the answer turn sets off**, under today's prospect rules:
   - The model is told that a customer who wants a quotation sent by email is a hand-over. It confirms the team will
     send it, records `quote_requested` and the email in the LEAD line, and writes `<<ESCALATE>>` (or `<<QUOTE>>`).
   - The lead is captured first (W:412-460).
   - Then the conversation becomes `needs_human`, and staff are alerted at most once per 30 minutes.
   - Enquiry follow-ups, Part S's included, are drafted but not sent automatically. No "Hi" follows.
   - The AI does not pause, and open follow-ups are not closed as human: neither happens for `needs_human`.
   - Under O12 (a) this is the intended outcome: every answer becomes a quotation for the salesperson to send. Under (b)
     the neutral wording makes the hand-over less likely, but does not prevent it.
   - **With Part Q on** *(N-6)*, the offer flag is set on the answer turn too (W:2402-2434). The QUOTATION line
     (`lib/DishNetAiBrain.php:638-646`) would then compete with the prospect rule that sends an emailed quotation to a
     person (`:500-506`). **The QUOTATION line excludes "a quotation to be sent to an email address"**, so a reply to
     Part N's question that asks for one keeps the hand-over above.
     - **The exclusion carries its own precedence sentence**, as N-2's line does, because v10's QUOTATIONS paragraph is
       appended after it and still says to write the marker when offered *(review, NL-R3)*.
     - **It is added only while `lead_ask_enabled` is on, and only on WhatsApp**, so 5.18.107's Part Q prompt is
       unchanged at the deploy. The website chat sets the same offer leaf (`web_chat.php:405`), and the code keeps its
       prompt byte for byte: the exclusion is gated to transport `whatsapp` *(review 2, NL-X8)*. What v11 does to the
       shared settings text is §G.3.2's (O16).
     - The customer may also already hold the code-built quotation in chat; O12's question says so.

### G.4 Settings

| Key | Default |
|---|---|
| `lead_ask_enabled` | off; **needs** `ai_lead_capture`, `ai_qualification` and a prompt not overridden by custom text; the AI setup screen, the settings tool and the deploy script's A4 check report all three |
| `lead_ask_after` | 4 |
| `lead_ask_text` | the question in §G.3; **refused by `set_config` when `EmailReplyPolicy::scanForEscalation` matches it**, and a matching stored value falls back to the built-in text, as H-08 does. It is appended to a stored reply that the follow-up gate scans. A test pins that O12's two defaults match no word *(review 2, NL-X7)* |

Right after the switch is on, in the same step (§K H2), the v11 script removes the NAME AND EMAIL paragraph from the
settings text (§G.3.2, N-2). The 5.18.108 rollback restores v10 first. **Turning `lead_ask_enabled` off later also
needs the v10-restore** *(review, NL-R7)*: with v11 saved and the switch off, nobody would be asked for a name or an
email at all.

---

## H. Part L — leads and uCRM

**Which switch each item obeys** (Uganda only throughout):
- **only the creation of new number-only leads** (item 1's `captureContact()`): `lead_contact_enabled`, and inside it
  `AiLeadService::enabled()` as item 1 says;
- **keyed on what is stored, whatever the switch says:** item 1's O4 skip in every automatic or bulk assigner, the
  marker's clearing with `alertable_at`, and item 2's "a name equal to the phone counts as empty" all follow what is
  stored: the `number_only` marker, or, for item 2, the stored name itself (L-5); item 4 follows the stored
  provenance. So switching L off neither releases marked leads into the
  drip and the alerts, nor hides for good a lead whose customer later gives a name or a requirement;
- items 3, 3b, 5, 6 and 7, and item 8's check of an explicit organization: `lead_contact_enabled`, inside the sync that
  `ai_crm_lead_sync` runs. With `lead_contact_enabled` off, the sync writes no `crm_created_by_plugin`, makes no
  `GET custom-attributes` and sets no new flag, so it is today's apart from items 10 and 11, and item 12's "Customer"
  for a nameless lead *(review 9, NL-9-7, NL-9-2)*;
- item 9 (shown to staff): always; it only reads;
- item 12 (the uCRM name "Customer" inside the sync, the prompt, the follow-up's account name and the lead
  quotation): Uganda, whatever the switch says, keyed on the stored name (NL-9-2);
- item 10 (the cutoff) and item 11 (no welcome): `ai_crm_lead_sync` on, whatever `lead_contact_enabled` says;
- **the closed-lead rule** (§G.2 item 3, NL-R2): `lead_ask_enabled` or `lead_contact_enabled` on; with both off,
  5.18.107's `linkedIndex` *(review 3, NL-Y10)*.

1. **A number-only lead.**
   - **When:** Part N's count is reached, §G.2's predicates 1, 2 and 7b hold, and no lead exists for the phone.
   - **Where:** after Part E's check and before `askBrain` (§G.2), so a turn Part E answers with its fixed reply never
     creates a lead *(N-3)*.
   - **Its sync** *(review, NL-R10)*: the lead it creates is queued for `crm.lead.sync` right after it is created. The
     post-send emit (W:452) sits inside `if (!empty($ai['lead']))` and would not see it.
   - **How:** `AiLeadService::captureContact()` creates one with `source 'whatsapp_online'`, `customer_name` = the phone,
     **requirement left empty**, and a separate marker field, `number_only = 1`.
     - A later LEAD requirement fills the empty field through the existing `merge()`.
     - No placeholder ever sits in `requirement`.
   - **When the marker clears.** Inside the same `withLock` merge, as soon as the stored lead holds either:
     - a `customer_name` whose `LeadMatcher::key` differs from the phone's; or
     - a non-empty requirement.
   - **Which switches it obeys:** `AiLeadService::enabled()` (`ai_lead_capture`), exactly as `capture()` does.
   - **Origin and owner:** it takes the same `withOrigin()` and `withOwner()` as `capture()`.
     - **On a salesperson's own number** it is created assigned to that line's owner, protected by
       `OwnedLead::isProtected` from creation, so the drip never sees it.
     - **On every other number** it stays unassigned.
   - **Alerts (decision O4).** Recommended: while `number_only` is set, the lead is **skipped by every automatic or
     bulk assigner of unassigned leads**, and shown as "WhatsApp (online), number only":
     - `cron_leads` and `cron_lead_alerts`;
     - the Sales → Leads page's daily rota, which runs whenever the page is opened and puts every open, unprotected
       lead on a caller's list for the day (`tabs/sales/leads.php:62-85`) *(review 3, NL-Y9)*;
     - the instant drip, which runs when an agent marks a lead won or lost and hands that agent leads from the
       unassigned pool (`includes/post/post_leads.php:286-328`), and the admin's smart-distribute (`:527-678`)
       *(review 4, NL-Z6)*.

     Each of the five gets a test. A person can still assign such a lead by hand from the lead. The admin's leave-cover
     reassignment (`includes/post/post_sync.php:1412-1439`) moves only open leads already owned by or assigned to the
     absent agent, so an unassigned number-only lead is never among them; one on a salesperson's own number moves with
     its owner's leads, as any lead does *(review 5, NL-5-6)*.
   - **The alert clock restarts when the marker clears.**
     - The merge writes `alertable_at` in UTC (`UtcClock::stamp()`), and `cron_lead_alerts` reads it with
       `UtcClock::parse` and measures from **the later of `alertable_at` and `assigned_at`**, falling back to
       `created_at`. An `assigned_at` written by the spawned worker is in UTC but read as Kampala time, so it can only
       look earlier than it was, never later; the later-of rule therefore still picks the right stamp. So a later drip assignment, or the 72-hour stale reassignment
       (which re-stamps `assigned_at`), starts the sequence again on its own schedule.
     - Today the AI merge is the only writer that can give an existing lead a name or a requirement. The Sales → Leads
       edit form posts `update_lead`, which nothing handles. **A handler that can rename a lead already exists,
       `save_lead`** (`includes/post/post_leads.php:68-129`), though nothing posts to it *(L-6)*. If the form is ever
       pointed at it, or any other lead editor is written, it must clear `number_only` and write `alertable_at` by the
       same rule.
     - **The two lead crons save stale copies** *(L-3)*. `cron_leads.php` loads the whole leads table at :76 and saves it
       at :374, every 4 hours, sending messages in between. `cron_lead_alerts.php` loads at :54 and saves at :195, every
       5 minutes. `SqliteStore::save` rewrites the whole table (`lib/SqliteStore.php:423-440`), so a merge in between
       is undone: a cleared marker reverts, and a new number-only lead can vanish. **M2 moves both crons' writes into
       `withLock`**, re-reading under the lock and applying per-lead changes by id, as `AiLeadService` writes
       (`:163`). **Uganda only** (`StaffJobsGate::applies`): South Sudan keeps today's `save`, byte for byte, with a
       case that says so *(review 2, NL-X5)*. The Leads page's rota loads the whole table (`tabs/sales/leads.php:8`)
       and saves it (`:84`) in the same way, within one request; its save moves into `withLock` with the crons', by
       the same rule *(found while applying NL-Y9)*.
     - No `wa_*` alert flag is ever set while the marker is on.
     - Without this, a lead assigned at creation on a salesperson's number would be escalated to the supervisor about 5
       minutes after the agent's first alert, because its deadline would run from the creation-time assignment.
   - **The opportunity floor:** it bypasses `whyNotQualified` on purpose. `capture()`'s floor is unchanged, so
     `test_ai_lead_capture.php:46-61` is **not** re-pointed; `captureContact()` has its own cases *(T-1)*.
2. **A late name.** The merge treats a `customer_name` equal to the phone (compared by `LeadMatcher::key`) as empty, so
   the first real name replaces it and the marker clears. A name a salesperson typed is never overwritten. **This is
   keyed on the stored name, whatever the marker says** *(L-5)*: `capture()` already stores the phone as the name of
   every lead it creates without one (`lib/AiLeadService.php:301`), and `merge()` fills only empty fields
   (`:326-334`), so those leads could never be renamed either. **Uganda only** (`StaffJobsGate::applies`): `merge()` is
   shared with South Sudan, which stays byte for byte unchanged *(NL-R13, NL-R15)*.
3. **Provenance.** Only the create branch of `UcrmLeadSync` (inside its `withLock` callback, near `:180`) writes
   `crm_created_by_plugin = 1`. `writeBack` (`lib/UcrmLeadSync.php:518`) does not. A lead whose `crm_client_id` came from before 5.18.108, or
   from a match by phone, has no such field, and takes the matched-by-phone path below.
   - **A create whose answer was lost** *(review 5, NL-5-3)*. A POST can time out or fail after uCRM has made the
     client (`lib/CrmApiClient.php:463`, `:481-483`). The sync then writes nothing and retries
     (`lib/UcrmLeadSync.php:176-188`), and the retry finds the client by phone and links it through `writeBack`,
     with no provenance. So before the POST the sync records on the lead that a create was attempted
     (`crm_create_attempted_at`, UTC) **and the name it sends** (`crm_create_attempted_name`). When a later pass finds
     by phone, for such a lead, a client that is `isLead` and carries that recorded name, it writes the provenance
     with the link. The name is the one sent, not `splitName` of the lead at the later pass: Part N asks on the turn
     the lead is created, and a real name merged before the next successful pass would otherwise fail the comparison
     *(review 6, NL-6-3)*. Exit (b), O14, Lead source (item 5) and the late name (item 6) then hold for it.
3b. **The matched-by-phone path meets Part E** *(L-2)*. With Part E on, a client with a live service whom the worker
   identifies never reaches the model, so never produces a lead. Those that still reach this path include existing
   customers the worker missed: an E4 outage gives `no_match`, conversation 0, a claim that could not be written. And
   `UcrmLeadSync::findByPhone` compares the last 9 digits with no country check (`lib/UcrmLeadSync.php:211-260`). So:
   - `CustomerIdentity::same` is applied **before `writeBack`**, not only before the email write (item 7);
   - when the matched client holds a service in `ExistingCustomer::LIVE_STATUSES` (read through
     `DishNetTools::strictServiceRows`), the lead is linked but gets `crm_sync_flag = existing_customer`, no Lead source
     and no name or email write. It is Part E's missed case, shown to staff, not a lead. **The flag is written after
     `writeBack`**, which clears `crm_sync_flag` (`lib/UcrmLeadSync.php:525`) *(NL-R11)*;
   - **when `CustomerIdentity::same` fails**, the lead is not linked and is flagged `phone_mismatch`. **When the services
     read fails**, it is not linked and the sync retries on its next pass *(NL-R11)*.
4. **A synced lead stays a prospect on the sales lines** (every line with role `sales`). A client carrying the plugin's
   provenance, still a lead by uCRM's own flag or with that flag unreadable (§G.2 item 2), and with no service, does
   not make the caller "identified" there: the worker drops `customer` (§G.2). With Part U on, the exit is decided on
   the standing (§Z.2.2): provenance, a lead flag that is not false, and a standing that is none of `existing`,
   `former` and `other`. Support and accounts keep today's posture. Leads a colleague or the KYC form created
   keep the sign-up posture everywhere.
   - **Its follow-ups** *(L-1, decision O14)*. Once the sync creates the uCRM client, every later turn identifies the
     person, and 5.18.107 links the conversation with `ai_identified` (W:538-544). That is a trusted method, so the
     content level becomes `account` (`lib/FollowUpPolicy.php:41, 146-160`) and no enquiry follow-up sends itself,
     Part S's included. Recommended: link a plugin-provenance client that is still a lead by uCRM's own flag, or whose flag is unreadable
     (§G.2 item 2), with a method outside
     `TRUSTED_LINKS` (`ai_identified_lead`), so the conversation stays at the `enquiry` level. No account data exists for
     it.
   - **The quote chase must still know the client** *(review, NL-R4)*. `QuoteTracker::clientOf` takes the conversation's
     client only for a trusted method (`lib/QuoteTracker.php:785-795`), stores it once per quotation (`:169`), and the
     chase's `paid` and `registered` stops are keyed on it (`:394-435`), as is Part K's `lagFacts` (`:650-658`). So
     `clientOf` also accepts `ai_identified_lead`. It is used for attribution, not disclosure. Without that, a customer
     who pays at the office could still be chased. **The read-only sales report keeps its own copy of the rule**
     (`tools/sales_followup_report.php:51, 262-268`, pinned equal by `tests/test_sales_followup_report.php:244-246`,
     K08). Its `TRUSTED_LINKS` stays equal to `FollowUpPolicy::TRUSTED_LINKS`, so K08 holds unchanged; its `clientOf`
     (`:262-268`) accepts `ai_identified_lead` beside that list, as QuoteTracker's does, with its own case, so its
     "reg" and "paid" columns agree with the chase *(review 2, NL-X6; review 3, NL-Y4)*.
5. **Lead source.** After a create, `UcrmLeadSync` sets the attribute in its own `PATCH clients/{id}` call, never in the
   create payload.
   - It finds the attribute by key `leadSource` (`GET custom-attributes`, cached per pass).
   - The value is `lead_source_value` (default `WhatsApp (online)`).
   - It does this only on clients with the plugin's provenance.
   - A missing or doubled attribute is a flag on the lead, never a failed create.
   - The id is never hard-coded: attribute 1 on Uganda is the EFRIS TIN.
6. **A late name in uCRM.** For a client with provenance: `GET clients/{id}`; only while its name is still the
   placeholder, `PATCH` firstName and lastName. The placeholder is "Customer" (item 12, O17), or the phone for a client
   an earlier sync named.
7. **A late email in uCRM.**
   - **A client with provenance and no email:** the email is added to the contact, as
     `CustomerIdentityService::writeEmailToCrm` does.
   - **Any other client** (decision O5). Recommended: only when that client has **no email at all**, and only after
     `CustomerIdentity::same` confirms the match with the country check. Otherwise the lead is flagged for staff.
   - **A lead flagged `existing_customer`** (item 3b) gets no name or email write from items 6 and 7, on any later
     pass, and its flag is never replaced by theirs: `flag()` overwrites `crm_sync_flag` (`lib/UcrmLeadSync.php:533-545`)
     *(review 3, NL-Y11)*. Once linked, every later sync takes the "already ours" path (`:105-111`), whose GPS
     patch stays 5.18.107's.
8. **The organization.**
   - 5.18.99's rule stays: with `ucrm_lead_organization_id` unset, the lead goes to the quoting organization, checked
     against `GET organizations`; otherwise `quote_org_missing`.
   - The only new check: **an explicit `ucrm_lead_organization_id` is validated against `GET organizations`**. If it is
     not listed, nothing is created and the lead is flagged.
   - Decision O6 asks which organization the owner wants.
9. **Visible to staff.** The lead card shows `crm_sync_flag` and `crm_sync_error`, read-only.
10. **Only leads created after the switch-on** (decision O8).
    - **The stamp's writer.** No screen saves `ai_crm_lead_sync`; its only writer is `tools/set_config.php`. A hook there,
      beside the InstallAuth one (`tools/set_config.php:642-670`), writes `ai_crm_lead_sync_since` (UTC) in the same
      `saveOverrides` call (`:673`) when the switch goes from off to on.
      - A re-save while it is already on keeps the old stamp.
      - `--clear ai_crm_lead_sync` leaves the stamp alone, and the next switch-on overwrites it.
      - The stamp is declared so that `--key` refuses it: it cannot be typed.
    - **The cutoff.** `syncLead` returns `skipped` (`created before the sync was on`, shown as `crm_sync_flag`) for any
      lead created earlier. `created_at` cannot be used: its zone is the writing process's (§B.6). So `capture()` and
      `captureContact()` also write `created_at_utc` with `UtcClock::stamp()`, and the cutoff compares that with
      `ai_crm_lead_sync_since` through `UtcClock::parse`. Only `AiReplyWorker` queues the sync (W:452), and only for the
      leads those two write.
    - **No stamp.** On Uganda, with the switch on and the stamp missing or unreadable (an older tool, a hand-edited
      override), `syncLead` returns `skipped` (`sync start time not recorded`). That fails closed. South Sudan reads no
      stamp and skips nothing. "On Uganda" is decided the codebase's way, by `TenantProfile::current(config, dataDir)`,
      as `QuoteOrganization::setting` does.
    - **No creation time.** A lead whose `created_at_utc` is missing or unreadable is `skipped` with its own reason
      (`lead creation time not recorded`), never synced: the same fail-closed rule. Such leads predate the deploy, so
      O8 already keeps them out.
    - **So** an old lead given a late name or a LEAD merge never reaches uCRM by itself.
11. **No welcome for the plugin's own lead clients** *(review 3, NL-Y1)*.
    - **Why.** uCRM posts `client.add` for every client the sync creates. The plugin's handler
      (`webhook.php:863-987`) sends every client the KYC form did not make a WhatsApp welcome saying an account has
      been created and the team will complete the connection (`:944-952`). With `identity_enabled` on it also reserves
      a DishNet mailbox (`:968-984`). A prospect would be told an account exists, greeted as "Customer" (item 12), or
      by their own number where the sync still names by it (§P). No setting turns the
      message off: `NotificationService::send` hands it to `sendVia` (`:1573`), which checks only the opt-out and
      dry-run (`:2346-2354`) *(review 4, NL-Z10)*.
    - **The mark.** Before the create, the sync writes and commits a mark for the phone's last 9 digits
      (`LEADSYNC:<digits>`, in the book, never in a log), as the KYC form marks a username before its request
      (`lib/KycService.php:69-80`). The event can arrive before the write-back, so the lead's `crm_client_id` cannot be
      what the handler reads.
      - **Where, and when it cannot be written** *(review 5, NL-5-2, NL-5-4)*. It is written just before `withLock`
        (`lib/UcrmLeadSync.php:167`), after `defaults()` has resolved the organization, so a refused organization
        leaves no mark. **If the mark cannot be written, the sync does not POST**: it returns `failed`, and the queue
        retries. `markSignup` logs and carries on (`lib/KycService.php:77-79`), but here a POST without a mark would
        send the prospect that welcome.
      - **Outside `withLock`, on its own** *(review 4, NL-Z1)*. The create runs inside the `withLock('leads.json')`
        callback (`lib/UcrmLeadSync.php:167-182`, the POST at `:264`), and that callback runs in one SQLite
        transaction (`lib/SqliteStore.php:806`). A mark written there would become visible only at its commit, with
        the write-back, and its write would hold the book's write lock across the uCRM call (up to 30 s,
        `lib/CrmApiClient.php:463`), stalling every other writer of the book.
      - **Its own writer, refreshing its time on every create attempt** *(review 4, NL-Z3)*: not `dedupMark`, whose
        `INSERT OR IGNORE` keeps the first attempt's time (`lib/NotificationService.php:3297-3309`). A create that
        failed, then succeeds more than 24 hours later, still finds a fresh mark.
    - **The skip.** On Uganda, the handler sends no welcome and reserves no mailbox for a client whose own uCRM record
      (fetched at `:869`) is `isLead`, **that is not a KYC client** (the handler's own `$kycClient`: no KYC
      application and no `KYCNEW` mark, `webhook.php:916-931`) **and has no username**, and whose phone carries a mark
      less than 24 hours old. Every KYC credit sale is created `isLead` (`lib/KycService.php:774-776`), with a
      username; the plugin's own payload has none (`lib/UcrmLeadSync.php:322-332`). So a KYC client for a marked
      phone keeps today's welcome and mailbox *(review 5, NL-5-2)*. It logs one line with the
      client id, never the number. The mark is read with its own query, not `dedupCheck`, which answers "not marked"
      on an error (`lib/NotificationService.php:3278-3290`): while `ai_crm_lead_sync` is on, a mark that cannot be
      read counts as present for an `isLead` client.
      - **It does not consume the mark, and it claims the event's `welcome` key** (`whEventOnce`,
        `webhook.php:650-664`) as the welcome path does. uCRM can deliver the same event again; with the mark consumed
        and the key unclaimed, the second delivery would send the welcome *(review 4, NL-Z2)*.
    - **The mark's life** *(review 4, NL-Z3)*. The sync's next pass deletes marks older than 24 hours, and `sf_erase`
      (`tools/sales_followup.php:770-826`) deletes the erased phone's mark, as it blanks Part H's rows.
    - **The mailbox** *(review 4, NL-Z4)*. `client.add` is the only place a DishNet mailbox is reserved
      (`webhook.php:977` is the only caller of `reserveForClient`), and uCRM's conversion of a lead raises
      `client.edit`, which reserves nothing (`:2440-2446`). So with `identity_enabled` on, a skipped lead that later
      becomes a customer gets no mailbox automatically (§P). If §N shows `identity_enabled` on, the reservation on
      conversion (`client.edit` with `isLead` now false, for a client whose reservation was skipped, keyed on the
      client id) is designed before §K H2.
    - **A lead a person creates in uCRM** carries no mark and keeps today's welcome. South Sudan's handler is
      unchanged (§P).
    - It is in the build before `ai_crm_lead_sync` can go on (§K H2) *(moved back under item 11, review 6, NL-6-4)*.
12. **A number-only lead is called "Customer" in uCRM** *(owner, 3 Dec, O17)*. This withdraws the senders reviews 6
    and 7 added one by one (`quote.add`, `sendManualQuote`, `emailQuotePdf`, the invoice reminders, win-back, the
    e-mail drafter) and staff renaming before a uCRM action (NL-6-1 in part, NL-7-1, NL-7-2), and settles review 8's
    NL-8-2…NL-8-5. NL-5-1's prompt and follow-up rule, NL-6-1's lead quotation, NL-6-2 and NL-7-3 stand, below
    *(review 9, NL-9-1)*.
    - **Why.** In 5.18.107 the sync names a client with no name by its phone (`splitName`,
      `lib/UcrmLeadSync.php:378-386`), and `capture()` stores the phone as the name of every lead it creates without one
      (L-5). Every message that greets by the uCRM name would then say "Dear 2567…": `quote.add`, `invoice.add`,
      `payment.add`, `service.add`, `service.activate` and others in `webhook.php`, their e-mails (which greet by
      `first_name`, `lib/CustomerEmails.php:80-88`), the invoice reminders, win-back, `cron_quote_wa.php`'s Flow B and
      uCRM's own quotation document. Patching them one by one reached more than twenty senders, most of them in files
      older releases hold byte for byte.
    - **The rule.** On Uganda, whatever `lead_contact_enabled` says (keyed on what is stored, as item 2 is; review 9,
      NL-9-2), when a lead's name is empty or its `LeadMatcher::key`
      equals the phone's (non-empty) key, the sync's payload (`lib/UcrmLeadSync.php:318-345`) gives `firstName`
      **"Customer"**, an empty `lastName`, and the contact's name "Customer". The phone stays on the contact
      (`contacts[0].phone`), and the note still says "Created by the WhatsApp assistant." In the plugin the lead keeps
      the phone as its name and shows as "WhatsApp (online), number only" (item 1), so it is still filed under the
      number there. Every sender that greets by the uCRM name then says "Customer", the word most of them already use
      when a name is missing, and **none of them changes**. A number-only lead created while L was on and synced
      after it went off is still called "Customer". J8 is unaffected: its lead has a real name and no marker. South
      Sudan's naming is unchanged.
    - **The late name** (item 6) replaces "Customer" while the client carries the plugin's provenance and its name is
      still exactly "Customer" with an empty last name, or still equals the phone (a client an earlier sync named). A
      name a person typed in uCRM is never overwritten.
    - **What the assistant is told.** A client can still carry its phone as its name: one 5.18.107's sync created, if
      it was ever on (§N, NL-9-6), or one a person named so. On Uganda, the customer's name is left out of the context when its
      `LeadMatcher::key` is non-empty and equals the phone's, where the identity enters it (W:520), keeping the rest of
      `customer`. The CUSTOMER block (`lib/DishNetAiBrain.php:1634`, which `:417` says to use) then reads "Name:
      unknown". On the sales lines, and in Part U's recompute, the context passes through `BrainContext::build`, which
      always sets `name` (`lib/BrainContext.php:168-169`) and would print a blank "Name:". So `build()` leaves `name`
      out when it is empty. `displayName` never returns an empty name (it falls back to "Customer",
      `lib/DishNetTools.php:585-590`), so no other context changes *(review 6, NL-6-2)*. The same applies to the account
      name an account-level follow-up is given (`cron/followup_run.php:170`, `crm_client_name`).
    - **The plugin's own quotation from a lead** prints the lead's name as "To:" (`lib/QuotationService.php:158`,
      `:514`), and a number-only lead's name is its phone. That one path uses its existing fallback, "Valued
      Customer", under the same rule.
    - **An empty key matches nothing**: `LeadMatcher::key` returns '' for fewer than 9 digits
      (`lib/LeadMatcher.php:27-31`), so a real name never equals an empty phone key *(review 7, NL-7-3)*.
    - The prompt, follow-up and lead-quotation rules are **keyed on the stored name, whatever the switch says**, as
      item 2 is; South Sudan is unchanged.

**Settings:**
- `lead_contact_enabled` (off; needs `ai_lead_capture`);
- `lead_source_value`;
- `ai_crm_lead_sync_since` (written by the tool, never typed).

## Y. Part E — an existing customer writes: one fixed reply, then staff (owner, 28 Nov; designed 2 Dec, reviews 1–4 applied)

**Request** (owner, 28 Nov, paraphrased, no customer data): stop the assistant's automatic replies to people who are
already DishNet customers, as uCRM shows them.

### Y.1 The owner's decisions, 28 Nov (asked in the conversation, answered there)

| | Question | Answer |
|---|---|---|
| **E1** | What does an existing customer get when they write? | **One fixed short reply** (for example "Thanks, our customer care team will get back to you shortly"), then staff take over. Not silence, and not the assistant |
| **E2** | Who counts as an existing customer? | A uCRM client with a service that is **active or suspended** (suspended is usually unpaid). A client whose services have all **ended** is a former customer and gets the assistant as before: they may be buying again |
| **E3** | Do enquiry follow-ups, offers and win-back messages stop for them too? | **No.** Only the assistant's reply changes. Invoices, receipts and payment reminders go as today |
| **E4** | If uCRM cannot be reached when the message arrives? | **The assistant replies as normal.** At worst an existing customer gets an assistant reply during the outage, as happens today |

### Y.2 What the code does today (read from `release/5.18.107`, commit `771a3c1`)

Paths are relative to `dishnet-hybrid-sudan/`; `W:` is `workers/AiReplyWorker.php`.

**Identity and services**

- **F-A — the first draft of this section named the wrong identity function.** The reply worker does **not** call
  `CustomerIdentity::resolve()`. It calls `DishNetTools::identifyCustomerByPhone()` (`lib/DishNetTools.php:67-137`;
  W:512), which shares only the comparison `CustomerIdentity::same()` with it. `resolve()` serves only the legacy
  `WaAutoReplyService` (`lib/WaAutoReplyService.php:667`), which the code itself calls "not the path running in
  production" (`lib/UcrmCustomerDataGateway.php:204-205`).
  - The live function reads the local `client_search_index.json` first. It asks uCRM (`clients?phone=`, then
    `clients?search=`) **only when the index matched nothing**, then reads `clients/{id}` for the record. One client →
    found; several → `ambiguous`; none → `no_match`.
  - **A uCRM outage is not an error here.** `CrmApiClient::request()` returns `null` on a network or HTTP failure
    (`lib/CrmApiClient.php:486-488`), and the function reads that as no match (`?? []`). With an index hit and uCRM
    down, the turn is still identified, from the index row (`DishNetTools.php:131-136`).
  - No cache and no timeouts are set: each uCRM request may take up to 30 s (`CrmApiClient.php:463, 477`).
    `withTimeouts(3, 5)` exists, and `QuoteChase` uses it (`lib/QuoteChase.php:246`).
- **F-D — the customer's `is_lead` is not uCRM's lead flag.** `normaliseCustomer()` sets it when `isLead` is true **or
  `clientType` is 1** (`DishNetTools.php:594`). Paying clients can keep `clientType` 1:
  - KYC creates a paid "Regular Customer" with `clientType` 1 and `isLead` false (`lib/KycService.php:774-776,
    806-807`);
  - FTTH creates confirmed clients with `clientType` 1 (`lib/FtthCrmService.php:116-117`);
  - the plugin turns 1 into 2 only when it posts a payment itself (`CrmApiClient.php:114-123`).

  Today's sales prompt prints *"Status: Prospect, not yet a customer"* from the same flag
  (`lib/DishNetAiBrain.php:1635-1636`). So a paying customer whose record still has `clientType` 1 is described to the
  model as a prospect. Part E does not use `is_lead` (§Y.3, C4). The prompt's use is recorded here for its own
  decision.
- **Services are read on two of the three department numbers, and the read cannot tell an outage from "no service".**
  - The sales number and every line with registry role `sales` count services with status 1 or 3 into
    `customer.has_service`, with the comment "1 active, 3 suspended" (W:576-589). The support number passes the raw
    list to its prompt (W:592-595). **The accounts number reads no services**, only `getAccount` (the balance, the
    latest unpaid invoice and the last payment; W:613-617).
  - `DishNetTools::getCustomerServices()` returns `ok` with an **empty list** when uCRM fails (`DishNetTools.php:163`).
    **Corrected 3 Dec (review of §Z, U-4):** a non-empty list is not always a real answer. A non-JSON HTTP 200 becomes
    `['raw' => …]` (`CrmApiClient.php:491`), which maps to one row with a null status (`DishNetTools.php:163-172`).
    **A list whose every row has an integer `id` and an integer `status` can only come from a real uCRM answer.**
- **F-B — the code disagrees with itself about the uCRM service status codes.** Only `1 = active` is unanimous.
  - The worker and `CustomerAccountService` (`:329-332`) read 3 as **suspended**.
  - `WinBack` (`lib/WinBack.php:39-40`) and the old `cron_maintenance.php:1215` read 3 as **ended** ("varies by UCRM
    version").
  - `includes/api/api_crm_misc.php:2289-2292`, which calls itself authoritative, has 3 "Suspended (admin)" **and** 4
    "Suspended (no pay)".
  - `includes/api/api_whatsapp.php` holds two more maps (`:134`/`:977` and `:390`), each different from all of these.

  The only live evidence in the repository is one Uganda service with status 1. **The live mapping is UNVERIFIED** and
  is read in production before the build (§Y.9, N-E1).
- **F-C — a consequence for win-back, outside Part E.** If the production read confirms 3 = suspended, `WinBack`'s
  "ended services" query (`statuses[]=3`) picks **suspended** services. Existing customers who have not paid would then
  be sent win-back messages as former customers. E3 keeps win-back unchanged, so Part E does not touch it. It is
  recorded here for its own decision once N-E1 is read.

**The turn and its conversation**

- **One reply worker at a time.** `AiReplyWorker` takes a per-class `flock` (`LOCK_EX | LOCK_NB`) before it claims any
  event (`workers/WorkerBase.php:62-64, 96-99, 212-219`; `run_worker.php` relies on it). Two of its events therefore
  never run at once. Other processes (the webhook, cron) do write the same SQLite database.
- **In production a conversation starts in state `new`** — measured on 3 Dec (§Y.9): 4,963 `new`, 1,007
  `human_active`, 452 `needs_human`, and **no `bot_active` row at all**. The column's default is migration 046's `new`
  (`migrations/046_wa_autoreply_state.sql:14`). `ConversationService`'s own `CREATE TABLE` default, `bot_active`
  (`lib/ConversationService.php:86, 155`), applies only to a book created from scratch, as in the tests. Review 1's R1-C7
  read the code alone and was wrong for production. **Nothing ever clears `human_active`**: a
  chat a colleague has answered once stays `human_active` after the pause expires (W:277-287).
- **Conversation 0 is shared.** A message whose inbound store failed is queued with conversation id 0
  (`evo_webhook.php:494-497`; W:1797-1798). The assistant stores its reply only when the id is above 0 (W:383).
- **The hand-over (`Handover::escalate`, `lib/Handover.php:20-83`) is not what E3 allows.** It writes `needs_human`
  **and** a `wa.escalation` event. The pair:
  - holds offers for 72 h (`OfferAudience` `person_handling`, `OfferAudience.php:46, 215-216`);
  - can stop a quotation chase as `taken` (`QuoteTracker.php:336`);
  - makes the acknowledgement of a voice note received within 30 minutes after it skip as `person_active`
    (`VoiceAck.php:48, 171`; `HumanTakeover.php:161-164`).
- **Six paths in today's code hand a turn over by themselves, before Part E's check could run:**
  1. a refusal at the reply route (W:263-271): `replyRoleOrRefuse` escalates when the chat's number cannot be confirmed
     (W:1701-1703), and `refusedByPolicy` escalates for a non-silent policy reason (W:1715-1729);
  2. a voice transcript whose note came before a message that has already been answered (W:296-302, :2102-2130). Any
     `role = 'assistant'` outbound row counts as that answer, the fixed reply included;
  3. a voice turn after its reply mode was switched off (W:323-326);
  4. a voice note whose chat number cannot be confirmed: a person is told and no holding line is sent
     (`workers/MediaWorker.php:156-172`);
  5. a reply-mode voice note that cannot be fetched or transcribed, with the holding line (`MediaWorker.php:258, 320,
     484` → `Handover::escalate`);
  6. a run that dies before the check (`onDead`, W:1656-1680). `onDead` receives the last attempt's exception
     (`WorkerBase.php:141`). A5 tells Part E's own turns apart by their claim and by that exception.
- **Part X (5.18.107, `wa_no_ai`) is not what E3 allows either.** A `wa_no_ai` row stops enquiry follow-ups, chases,
  offers and win-back. Part E writes no such row.
- **An uncertain send has no message id, so its echo cannot be claimed.** If it was delivered, the echo is stored as
  "Team" (`evo_webhook.php:212-233`) and sets `human_active`. `HumanTakeover` then counts it as a team message: the
  chase can close as `taken`, offers are held 72 h, the follow-up scan skips the chat, and the assistant pauses. This
  file records the same mechanism for Part H's uncertain "Hi" (§P).

**Alerts**

- **Two recipient rules exist today.**
  - **A hand-over** alerts the line's salesperson only when the line's `handover_to` is `owner`, with a copy to the
    central number unless `wa_handover_copy_central` is off. Otherwise it alerts the central number alone
    (`lib/AlertService.php:96-125`; W:2149-2154). The default `handover_to` is `department`
    (`lib/ChannelContext.php:57`).
  - **Part X's alert** (`NoAiAlert::recipient()`, private, `lib/NoAiAlert.php:78-113`) goes to the line owner whenever
    there is one, else to the lead's assigned salesperson, else to the central number. It never sends a central copy.

  A partner-owned line has no `LineOwner` (`lib/LineOwner.php:47`).
- **Every alert delays proactive sends a little.** With `wa_send_ledger` on, `AlertService` records each alert as a
  settled ledger row of kind `other` (`AlertService.php:142-153`; `lib/WaSendBudget.php:737-758`), with
  `gap_s = wa_send_gap_min_s` (`WaSendBudget.php:427-431`).
  - The proactive spacing check takes the latest `claimed_at + gap_s` over **every** row on the handset
    (`WaSendBudget.php:278-288`). So the next chase, follow-up or offer claim on the sales handset waits up to that gap
    (60 s by default).
  - It is a delay, never a stop, and every alert today has the same effect.
- **AlertService's own lock is check-then-set, not atomic.** It reads with `load()`, then writes in a separate
  `withLock` and swallows a failed write (`AlertService.php:124-131, 205-239`). Part E does not copy it (§Y.5).
- **The watchdog pages about unanswered chats.** `cron/wa_watchdog.php` pages the central number once per customer
  message left unanswered for `alert_patience_minutes` (default 10). It does so only between `alert_hours_from` and
  `alert_hours_to` (default 07–21; `:47-53, 99-111`). Part X's numbers are filtered out (`:79-95`).

**Follow-ups**

- **The fixed text is read by one follow-up gate.** `FollowUpPolicy::gate` scans the **last 60 messages, outbound rows
  included** (`cron/followup_run.php:126-127`; `ConversationService.php:857-861`; `FollowUpPolicy.php:333-340`). It
  looks for `EmailReplyPolicy::ESCALATION_WORDS` (`lib/EmailReplyPolicy.php:111-117`) and on a match closes the
  follow-up as `escalated`.
  - The match is on whole words, after lowercasing and collapsing spaces (`:122-133`).
  - **A fixed text containing one of those words would stop enquiry follow-ups**, against E3. The words include
    "complaint", "cancel my", "terminate" and "refund".
  - The text proposed in §Y.6 and the E1 example match none of them. Review 1 ran `scanForEscalation` on both.
- **An identified conversation's follow-ups never send themselves today.**
  - `buildContext` links every identified conversation with method `ai_identified` (W:542;
    `ConversationService.php:402-411`). That method is in `FollowUpPolicy::TRUSTED_LINKS`, so the content level is
    `account`.
  - `mayAutoSend` refuses anything not at the `enquiry` level (`FollowUpPolicy.php:112-114`). It does so **before** it
    reads the conversation's state (`:133-136`).
  - The draft is still written, for a person to approve (`followup_run.php:205-217`).

### Y.3 The design

**Where.** One check in `handle()`, **after `buildContext` and the voice turn's R4 re-check (W:318-327), and before
Part U's recompute and Part N/L's `captureContact()` (§G.2)**, all of which come before `askBrain` (W:328). No model
call and no lead write happens between the check and `askBrain` except those *(re-map review 2, NL-X3)*. Everything that runs before it today keeps running before it, in the same order (review 1
verified each line):
- the burst-carried check (W:231) and the colleague (J8) filing (W:235);
- **Part X** (W:244) and the DishNet-number check (W:251-258);
- the reply route and its policy (W:263-271);
- **the human pause** (W:278) and `answeredMeanwhile` (W:283);
- the burst step-aside (W:291) and the voice gates (W:296-302);
- the typing indicator (W:310) and **the burst gather** (W:315);
- `buildContext` (W:318), with `beginTurn` (W:534) and `linkToCrm` (W:542).

So:
- Part X wins: a listed number never reaches the check.
- A colleague's pause holds the turn exactly as today.
- With `ai_burst_merge_enabled` on, a burst of texts reaches the check once, as one turn.
- The identity is the one this turn already resolved, and the conversation is already linked to its uCRM client. What
  follow-ups and offers read about the conversation is therefore what they read today.
- No model call is made: no lead capture, no Part Q quotation, no Part K substitution.

**An addition before the reply route (W:263): the own-claim look-up.** When the install is Uganda, C2 holds, and the
conversation's claim (§Y.5) names **this event's id**, the turn goes straight to A1. That happens before the reply route,
the human pause and `answeredMeanwhile`, and whatever identity and services would say on this attempt. The switch is
not read here, because the claim is Part E's own record of a reply that may already have gone. It is a local read with
no uCRM request.

A re-run of an event that already claimed — after a crash, or after an update that was swallowed — therefore never:
- reaches the model (a second reply);
- reaches an inherited hand-over path;
- waits behind the human pause that the unclaimed echo of its own reply set. That echo is stored as "Team" with
  `human_active` (§Y.2), and a parked event is dropped after `wa_parked_max_minutes` (W:1580-1591).

It runs after Part X (W:244) and the DishNet-number check (W:251-258), so both still win. Before the reply route the
worker has resolved neither the line's owner (W:211, set only at W:266-268) nor Part K's quotation (W:213, set only
in `buildContext`). The look-up path therefore resolves both itself before A1 alerts, so the alert follows E10 and E8
on a re-run too:
- the owner through `LineOwner::of($evo->channelContext($channel), …)` with the registry on, as
  `MediaWorker::handover` does without a reply route (`MediaWorker.php:353-365`);
- the quotation through the local `quotedLookup($phone)`, with Part K on.

**An addition before the typing indicator (W:310): the typing guard.** The typing indicator is not shown when all of
these hold:
- C1–C3 below hold (all local);
- **Part E's own claim row** for the conversation is armed (§Y.5).

Without the guard, a customer inside the window would see "typing…" and then nothing; Part X skips the indicator for
the same reason (W:240-244). Holding lines, voice acknowledgements and colleagues' replies never affect the guard, so
a prospect after a hand-over still sees "typing…".

**Who counts** (`lib/ExistingCustomer.php`, new). All of these, in this order. The first that fails means "not an
existing customer", and the assistant answers as today.

- **C1** — Uganda (`StaffJobsGate::applies`) and the switch `existing_customer_enabled` on.
- **C2** — the conversation id is above 0. Conversation 0 is shared (§Y.2), so neither a window nor a mark can belong
  to it.
- **C3** — the number is in scope (`existing_customer_scope`, §Y.6). The scope covers:
  - every line with registry role `sales`: the sales number, each salesperson's line, and partner-owned lines;
  - with scope `all`, also the support and accounts numbers.

  The website chat never reaches this worker: it has its own path, `web_chat.php`.
- **C4** — the turn identified **exactly one** client: not ambiguous, not unknown. **Neither `is_lead` nor `clientType`
  is read** (F-D). C5 alone decides, as E2 says. C4 reads the worker's resolved client id (`turnIds['customer_id']`),
  **never the context after Part N/L's exit (b)**, which may have dropped `customer` (§G.2).
- **C5** — the client has at least one service whose status is in `ExistingCustomer::LIVE_STATUSES`.
  - **A well-formed non-empty list decides, either way.** On the sales lines and the support number, `buildContext`
    has already read the client's services, and the raw list is kept beside the context, as Part Q keeps its catalogue
    rows. A list whose every row has an integer `id` and `status` can only come from a real uCRM answer (§Y.2). So a
    live status means existing, and none means not existing. No further request is made.
  - **A list from the strict read (Part U on, §Z.2) decides even when empty**: an empty answer from `liveServices` is a
    real uCRM answer, so no second request is made.
  - **Otherwise an empty list, a malformed one, or no list, means Part E reads the services itself.** No list happens
    on the accounts number. The read is one `GET clients/{id}/services` with **short timeouts** (connect 3 s, total
    5 s), through `DishNetTools::liveServices($clientId, $short = true)`, which is new.
    - Unlike `getCustomerServices()`, it returns an **error** when uCRM answered nothing, or answered anything but a
      list whose every row has an integer `id` and `status`.
    - That rule lives in one static function, `DishNetTools::strictServiceRows(?array $answer)`, which Part V also
      applies to its own injected uCRM client (§Z.1.2).
    - Part U (§Z.2) calls `liveServices` with `$short = false` for the context's own read.
  - **A failed read sends the turn to the assistant (E4)**, with one log line: *"conv N: existing-customer check could
    not read services — the assistant answers"*.
  - **The set.** `LIVE_STATUSES` is a constant, **pinned at `[1, 3]`** from the production read N-E1 (§Y.9): 1 read as
    "Active" and 2 as "Ended" in uCRM, so the standard numbering holds and 3 is "Suspended". Every other status,
    "ended" among them, does not count (E2: a former customer gets the assistant).
  - **The safeguard.** No suspended service existed on 3 Dec, so 3 is unobserved. Part E logs one warn line, with no
    client data, whenever it sees a service status outside `{1, 2, 3}`, so a new or unexpected code shows in the log.

With the switch off, no extra uCRM request is made and the turn is byte for byte today's. With it on, the only extra
request is C5's own read, and only for an empty or absent list.

**What it does** for an existing customer.

- **A1 — Is the window armed?** (§Y.5). If it is, nothing is sent to the customer. The chat gets the Inbox mark
  (below) and the event is done. The alert (§Y.7) depends on what armed the window, and the claim's **state** decides,
  whichever event owns it:

  | Armed by | Alert |
  |---|---|
  | a claim still `claimed` — this event's own, or another event's (a crash or a swallowed update left it unsettled) | the claim becomes `doubtful`; the doubtful alert |
  | a claim `doubtful` | the doubtful alert, whose key stops a repeat |
  | a claim `sent` that is this event's own (a re-run) | the after-reply alert, whose key stops a second copy |
  | a claim `sent` by another event, or forms 2 and 3 | the in-window alert, if its cooldown allows |

  Another event's `claimed` claim is read the same way as an own one, because with burst merging on a newer message's
  gather can take over an older event that crashed (`BurstMerge.php:129-160`), so the older event never runs again.
  Only one reply worker runs (§Y.2), so a `claimed` claim found by a handler is always one left unsettled.
- **A2 — Claim the window, then send.** The claim is written before the send (§Y.5), with this event's id, the client
  id and the state `claimed`.
  - A claim that cannot be written (the store throws) sends the turn to the assistant, with one log line. Part E fails
    open, as E4 does.
  - Then the fixed reply (§Y.6) goes on the number the customer wrote to: `sendText(channel, phone, CLASS_REPLY)`.
- **A3 — On a confirmed send.** Everything here is caught and logged and never throws, as the worker's own
  bookkeeping after a send is (W:369-371). The `sent` claim already prevents a second send, and a throw here would
  only make the turn's last attempt look like a failure. The order is today's reply path's:
  - `claimOwnEcho` first, because the echo can arrive before the bookkeeping (W:372-381);
  - then the claim becomes `sent`;
  - then `storeMessage` with role `assistant`, agent `DishNet AI`, **`event_key = 'wa_existing_customer'`**,
    metadata `{channel, source: existing_customer}`, and **`wa_message_id` = the send's key id**. The metadata is an
    array, encoded once. The id is today's backstop against the echo (W:388-393; `ConversationService.php:743-747`).
    `claimOwnEcho` can fail silently (`EvoWebhookGuard.php:175-182`; W:1639-1642), and without the id an echo
    arriving after the store would be stored as "Team" and set `human_active`. Like the assistant's own
    replies, the row is never read as a colleague typing (`HumanTakeover.php:30, 195-199`), and no reader treats an
    unknown `event_key` specially: each filters with its own list;
  - then the Inbox mark, the alert (§Y.7), and one log line: *"conv N: existing customer, M live service(s) — fixed
    reply sent"*. The log line has no phone number, no name and no client id.

  **No `wa.escalation` event is written**, so the 72-hour offer hold, the chase's `taken` and the voice `person_active`
  skip are not triggered (§Y.8).
- **A4 — When the send is not confirmed**, Part E's own branch runs; it never calls `refusedByPolicy` or `Handover`.
  Every row below also gets the Inbox mark.

  | Outcome | The claim | Then |
  |---|---|---|
  | Refused by the send policy because the registry could not be read (`registry_unreadable`) | released | throw `ExistingCustomerSendFailed`; `EventBus` retries, as `refusedByPolicy` does today (W:1720-1723): nothing was sent |
  | Refused by the send policy for any other reason | released | one log line naming the policy's reason; the alert |
  | Suppressed by an opt-out (only a `SCOPE_ALL` opt-out blocks `CLASS_REPLY`) | released | one log line; the alert |
  | May have been sent (`mayHaveBeenSent`) | **`doubtful`**, kept | one log line; the "may not have reached them" alert; nothing stored; no retry |
  | Any other failure (certainly not sent) | released | throw `ExistingCustomerSendFailed`; `EventBus` retries, and the retry reaches the check again |

  If a claim update or release itself throws, the error is logged and swallowed. A claim left at `claimed` is read
  later as doubtful (A1); a release that failed leaves the window armed (§Y.11). The in-window branch of A1 never
  throws either.
- **A5 — When every attempt has failed.** `onDead` (W:1656) runs after Part X's re-check (`noAiDead`). It recognises a
  Part E turn by either of two signs:
  - the exception is `ExistingCustomerSendFailed`;
  - the conversation's claim names this event, in any state.

  For a Part E turn it does this instead of today's hand-over:
  - no `Handover`;
  - no holding line;
  - the Inbox mark;
  - the alert A1 would send for that claim, or, with no claim (the send certainly failed and the claim was released),
    the "could not be sent" alert.

  Any other turn keeps today's path.

**The Inbox mark** is `UPDATE wa_conversations SET state = 'needs_human' … WHERE id = ? AND state NOT IN
('needs_human', 'human_active')`. It is applied wherever Part E alerts staff: A1, A3, every row of A4, and A5. The chat
shows "Needs Reply". A colleague's `human_active` is never downgraded (§Y.11 says what that costs).

**What Part E's own code never does:** call `Handover::escalate` or `refusedByPolicy`; write a `wa_no_ai` row; ask the
model; capture a lead; send a holding line. The six paths in §Y.2 that hand a turn over by themselves come before the
check and are inherited unchanged (§Y.4, §Y.11). A re-run of a Part E event never reaches them (the own-claim look-up).

### Y.4 How it meets the rest

| Meets | What happens | Why |
|---|---|---|
| **Part X** (`wa_no_ai`) | No reply, Part X's alert | Part X runs first (W:244); A5 runs after `noAiDead` |
| **Human pause** (a colleague replied within `wa_human_cooldown_minutes`) | Parked behind the pause, as today | The pause runs before the check |
| **A colleague replied earlier, the pause has ended (or the reply was a handset photo, which sets no pause), the window is not armed by a claim** | No fixed reply: a colleague's reply inside the window arms it (§Y.5). The alert goes. "typing…" is shown first (§Y.11) | Staff have already taken over |
| **W.1, burst on** | One fixed reply to the burst | The gather runs before the check |
| **W.1, burst off**, or a message that asks for a person (it never steps aside, W:1834) | The first gets the fixed reply; the others fall inside the window | §Y.5 |
| **Part K on, live quotation** | The fixed reply, not the quotation pointer; no `QuotedAlert`; the Part E alert names the quotation and also goes to its owner (E8) | The check comes before `askBrain`, where the substitution happens (W:2255-2268), and before the post-send `QuotedAlert` (W:465) |
| **Part K off** | The fixed reply; the alert goes by the ordinary rule | Part K's lookup runs only with `quoted_no_prices_enabled` on (W:2162-2184) |
| **Part Q** | Never offered | No model call |
| **Parts N and L** | No question, no number-only lead, `lead_ask_at` untouched | `captureContact()` and the question run after the check (§G.2) |
| **A message asking for a person** | The fixed reply. The W.3 office line does not follow | `asksForHuman` and the office line are inside `askBrain` (W:989) |
| **Voice notes, acknowledgement modes** | **Unchanged** (E9): the acknowledgement and today's hand-over. A fixed reply inside the window does not stop a later acknowledgement, so the customer may get both (§Y.11) | The acknowledgement is its own event (W:203, :2041-2051), and `VoiceAck` reads no Part E row |
| **Voice notes, mode `reply`** | The transcript's turn gets the fixed reply, unless the note came before a message already answered: then today's out-of-order hand-over, before the check | W:296-302 |
| **Voice notes, mode switched off mid-turn, or a note that cannot be fetched or transcribed** | Today's hand-over with the holding line | W:323-326; `MediaWorker.php:258, 320, 484` |
| **A voice note whose chat number cannot be confirmed** | Today's hand-over, with no holding line | `MediaWorker.php:156-172` |
| **A refused reply route** | Today's hand-over | W:263-271 |
| **Conversation 0** | The assistant, as today | C2 |
| **A partner-owned line** (role `sales`) | In scope under `sales`; the alert goes to the central number | No `LineOwner` (`LineOwner.php:47`) |
| **The website chat** | Unchanged | Its own path, `web_chat.php` |
| **South Sudan** | Byte for byte unchanged | C1 |
| **A colleague's number, a DishNet number** | Unchanged | Filtered before the check |
| **A Part E send that fails on every attempt** | No hand-over; the mark and the alert | A5 |
| **A re-run of a Part E event** | A1, whatever this attempt's identity, services, route or pause would say | The own-claim look-up (§Y.3) |

### Y.5 The repeat rule

The fixed reply goes **at most once per conversation in `existing_customer_reply_hours`** (default 12).

**The claim.** One row per conversation, `conv:<id>`, in `existing_customer_locks.json` in the plugin's store, holding
`{client_id, event_id, state, at, alert, tries}`.
- `state` is `claimed`, `sent` or `doubtful`. A released claim is removed.
- `alert` records whether Part E's last alert for this claim certainly went (`AlertService` reported it sent), and
  `tries` how many times it was attempted (§Y.7).
- `at` is a Unix time, so no time zone enters.
- The claim is read and written inside one `SqliteStore::withLock` callback, which returns whether it was armed.
- Only one reply worker runs at a time (§Y.2), so two Part E claims never race. A webhook or cron write that holds the
  database longer than its busy timeout makes the claim throw, and the turn goes to the assistant (A2).
- Rows older than 8 days are pruned on each write. That is longer than the longest window.

**Armed** means any of these, measured from now back `existing_customer_reply_hours`:

1. **Part E's own claim**, for **the same client id**, with `at` inside the window. A claim for another client (a
   reassigned number) is not armed; the new claim replaces it.
2. **A colleague replied inside the window.** This is read through `HumanTakeover::since($pdo, $phone, [$conv],
   start)` returning `team_message`, `inbox_reply` or `handset_media` (`lib/HumanTakeover.php:38, 121-168`, `judge()`'s clauses at :136-166); `escalated`
   does not count. `since()` already:
   - reads the Inbox's image and media rows, whose `sent_at` is Kampala time, against a Kampala bound
     (`LOCAL_EVENTS`, :29);
   - leaves out sends the ledger knows are ours.

   `ConversationService::humanRepliedSince` is **not** used. It compares those rows as UTC, which arms the window up to
   3 h too long, and it has no ledger exclusion. A "Team" row from the unclaimed echo of an uncertain automated send
   still counts, as it does for the chase and offers. Staff have taken over, so no automatic promise is needed.
3. **Another automated "a person will reply" message was sent inside the window:**
   - a hand-over holding line, read from `wa_messages` with `VoiceAck::metaHas('metadata', '"handover":true')`;
   - or a voice acknowledgement with outcome `sent` or `uncertain` in `wa_voice_acks`, as `VoiceAck::ackedWithin` reads
     it.

   Both compare `created_at` with `UtcClock::stamp()` of a Unix time, as `ackedWithin` does.

Forms 1 and 3 therefore use Unix times and `UtcClock`, and form 2 uses `since()`'s own handling of the Kampala rows. The
worker's two process zones (UTC and Africa/Kampala, W:1534-1540) give the same answer for all three.

Only form 1 hides the typing indicator (§Y.3), and only form 1 tells the A1 exception which event owns the window.

**Inside the window** the customer is sent nothing more. The team hears again through the in-window alert, when its
cooldown allows (§Y.7), and through the watchdog. The watchdog pages the central number about a message left
unanswered for 10 minutes between 07:00 and 21:00 (§Y.2). Part E does not filter its conversations out of the
watchdog: a chat whose second message has no reply is exactly what the watchdog is for (E7).

**After the window**, the next message gets the fixed reply again. Changing the text does not reset the window: the
rule reads the claim, not the body.

### Y.6 Settings (all in `tools/set_config.php`, Uganda only, read every turn)

| Key | Type | Default | Validation |
|---|---|---|---|
| `existing_customer_enabled` | bool | absent = **off** | — |
| `existing_customer_scope` | text | `all` (E6) | `sales` or `all`. Anything else is refused, as `tenant_profile`'s value is; an unreadable stored value reads as `all` |
| `existing_customer_reply_text` | text | blank = the built-in text | Refused when `EmailReplyPolicy::scanForEscalation` matches it (§Y.2), or when it is longer than 300 characters. A matching value stored around the tool is not used: the built-in text goes and a warn line is logged. No placeholders |
| `existing_customer_reply_hours` | number | 12 | a whole number 1–168, else 12 |
| `existing_customer_alert_cooldown_hours` | number | 3 | a whole number 1–168, else 3 |

The two refusals are new per-key blocks in `set_config.php`, of the same kind as its existing enum and placeholder
refusals. Every key is added to `$FLAGS`.

**The built-in text** (E5, chosen 3 Dec): *"Thank you for contacting DishNet. Our customer care team
will get back to you shortly."*
- It matches no escalation word: review 1 ran the scan, and a test pins it.
- On a salesperson's own line it goes from that salesperson's number, so the wording must suit both.

`tools/sales_followup.php show` reports the switch and the scope beside the other parts' switches.

### Y.7 The alert

**Who (E10, decided 3 Dec: the line's hand-over setting, as for every hand-over today).** A new
`AlertService::existingCustomer()` routes exactly as `AlertService::handover()` does, with the same `LineOwner` that
the worker's `handoverOwner()` resolves:
- **the line's salesperson** when the line's `handover_to` is `owner`, with a central copy unless
  `wa_handover_copy_central` is off;
- **the central number** on every other line, the department numbers and partner lines included.

**Part X's rule was not chosen** (the line owner always, else the lead's salesperson, else the central number, with no
central copy). `NoAiAlert` is therefore not touched, and Part X's tests run unmodified: NA00–NA20, XW00–XW10 and
NM1–NM39.

**With Part K on and a live quotation** (Part K's lookup, made in `buildContext`), **the quotation's owner is alerted as
well** (E8), through `QuoteInPlay::recipient()`, unless that is the same phone (compared as digits, as
`QuotedAlert::handoverDigits` does). The alert names the quotation's reference, with no amount. With Part K off, no
quotation is known, and the ordinary rule alone applies.

**Keys and cooldown.** Each kind of alert has its own key, so one kind's cooldown never swallows another:

| Alert | Key (also suffixed `:owner` and `:quote` for those recipients) |
|---|---|
| after a fixed reply, and inside the window | `existing:conv:<id>` |
| may not have reached them | `existing:conv:<id>:doubt` |
| could not be sent | `existing:conv:<id>:failed` |

**An alert whose own send did not certainly go.** `AlertService` keeps a key after a send that may have gone
(`AlertService.php:124-147`), so a plain retry would be held by the cooldown. During an Evolution outage every fixed
reply is doubtful, and so is its alert. Part E therefore records the alert's result on the claim. On a later message,
when A1 finds the claim's alert not sent, it sends that alert again under the same key with `:try<n>` appended, then
records the new result. It does this at most three times per claim. Otherwise, after an outage, the customer's next
message would get no reply (E7) and the team no alert, leaving only the watchdog in its hours.

Each has the cooldown `existing_customer_alert_cooldown_hours`. Every alert goes through `AlertService`, so it is a
`CLASS_STAFF` message from the sales channel, with a Message Log row. With the ledger on it also writes a row of kind
`other`, which delays proactive sends by up to `wa_send_gap_min_s` (§Y.2).

**Texts** (no message content is quoted):
- after a fixed reply: *"👤 DishNet: <display name> (+<number>), an existing customer, wrote on <line>. They were sent
  the fixed reply. Please answer them."*
- inside the window: *"…wrote again on <line>. No automatic reply was sent to this message. Please answer them."*
- doubtful: *"…the fixed reply may not have reached them. Please answer them."*
- failed: *"…the fixed reply could not be sent. Please answer them."*
- When the conversation is `human_active`, every text adds *"The Inbox may show this chat as Active."* (§Y.11).

### Y.8 Why E3 holds, sender by sender

| Sender | What it reads | What Part E writes |
|---|---|---|
| Enquiry follow-ups — scan | the staff category (`cron/followup_scan.php:57`, and `:149` → `FollowUpPolicy.php:396-398`), `wa_no_ai` (`:85`), `human_active` (`:112`) | none of these |
| Enquiry follow-ups — auto-send | the content level, already `account` for an identified conversation; then `needs_human`/`human_active` | the level is unchanged; the drafts were already waiting for a person |
| Enquiry follow-ups — gate | the last 60 messages' words; `human_active` | the fixed text matches no escalation word (§Y.6) |
| Offers | `wa_no_ai`, the staff category, `HumanTakeover` `escalated` (needs a `wa.escalation` event), inbound words, `followup_recent` (quote and enquiry kinds) | none of these: no event, no `wa_no_ai` row, ledger kind `other` |
| Quotation chase | `taken` (needs `escalated` or a team message), `answered` (any inbound) | no event, no agent row; the inbound is the customer's, as today |
| Win-back | services, `wa_no_ai` | neither |
| Invoices, receipts, payment reminders | no conversation state | nothing they read |
| Voice acknowledgements | `human_active`, `person_active` (needs `escalated`), a holding-line row | none of these |

**The one state Part E writes, `needs_human`,** is read by:
- `mayAutoSend`, which already refuses for these conversations;
- the Inbox and the navigation badge, which only count;
- `HumanTakeover`, but only together with a `wa.escalation` event, which Part E never writes. Review 1 found no path
  that could pair an old event with Part E's mark: `cron_wa_bot.php`, the only reset, is not scheduled.

**Three effects on E3's senders remain, stated rather than hidden:**
- **A delay, not a stop.** Each alert's ledger row spaces the next proactive claim on the sales handset by up to
  `wa_send_gap_min_s` (§Y.2). It is sized in N-E2.
- **A doubtful fixed reply that did arrive.** Its echo is stored as "Team" and sets `human_active` (§Y.2). That has
  the same effects as Part H's uncertain "Hi" (§P): the assistant pauses, the chase can close as `taken`, offers wait
  72 h, and the follow-up scan skips the chat. A colleague answering would have the same effects.
- **The mark outliving its identity.** `needs_human` is never cleared. If the number later belongs to someone who is
  not linked, such as a reassigned number or an E4 turn with an index miss, `beginTurn` clears the link and keeps the
  state (`ConversationService.php:600-608`). That conversation's enquiry follow-ups then wait for a person instead of
  sending themselves. Today's hand-over mark has the same effect.

The six inherited hand-over paths (§Y.2) write `wa.escalation`. For a Part E customer they behave as they do today
for anyone; Part E adds none of them.

### Y.9 Production values to read before the build

**How they are read:** one read-only command, `scripts/part-e-readings.sh` (with `scripts/part-e-readings.php`), run by
the owner on the host:
- **uCRM is only read (GET).** It prints, per service status code, the count and one example client id, service id and
  plan name. It asks for each code 0–9 that the full list did not show, and prints N-E4's split.
- **The book is opened read-only.**
- **What else it prints:** the settings N-E2 names, the registry's roles and hand-over settings, the conversation
  states, N-E3's inbound counts, and the worker's identified-turn lines.
- **It prints no name, phone number, e-mail, address, service name or key.** Rehearsed against a fake uCRM and book:
  - the book, the settings and the data folder are unchanged;
  - nothing personal appears in the log;
  - uCRM down, uCRM ignoring the offset, and a list that hides a status are each reported;
  - an argument, a root-owned book and a missing plugin are each refused.

**First reading, 3 Dec 05:56 UTC** (installed `771a3c1`). The uCRM sections and three book sections read. The N-E3 and
log sections did not: the reader's own alias `role` clashed with `wa_messages.role`, which the rehearsal's fake table
lacked. Fixed, with each book section isolated so one failure no longer stops the rest; a re-run was asked for.

- **N-E1:**
  - 55 services in all: **code 1 — 37 services (32 clients); code 2 — 18 services (17 clients)**;
  - asked directly for each code 0 and 3–9, uCRM holds none. **No service has code 3 or 4 today: there is no suspended
    service to observe.**
  - The owner is reading the word uCRM shows for each of the two examples (they are in the owner's log, not here).
    **Code 1: "ACTIVE"; code 2: "ENDED"**, each on the example service's own page (`/crm/client/service/<id>`; two
    screenshots, 3 Dec). **N-E1 is complete.**
- **N-E4:**
  - code 1: 7 clients with `clientType` 1, 25 with `clientType` 2, none with `isLead`. **So 7 of the 32 clients with a
    code-1 service are called "Prospect, not yet a customer" by today's sales prompt (F-D)**;
  - code 2: 2 with `clientType` 1, 10 with `clientType` 2, and 5 absent from the client list (archived clients, by the
    look of it — consistent with code 2 being "ended").
- **N-E2 settings:**
  - `wa_send_ledger` on; `wa_human_cooldown_minutes` **5**;
  - `ai_burst_merge_enabled` on; `quoted_no_prices_enabled` on; `wa_voice_ack_enabled` on;
  - voice mode on the sales number `dry_run`: notes get the acknowledgement and a hand-over, and mode `reply` is not
    in use;
  - absent, so their defaults apply: `wa_send_gap_min_s`, `wa_handover_copy_central` (copy on), `wa_parked_max_minutes`,
    `alert_hours_from`/`_to`, `alert_patience_minutes`.
- **N-E2 lines:** one sales, one support and one accounts department line; **five salesperson lines with `handover_to`
  `owner`**. Under E10 the salesperson is alerted there, with the central copy.
- **N-E2 states:** see §Y.2. **About 16 % of conversations are `human_active`** and would show "Active", not "Needs
  Reply" (§Y.11).
- **What it settles** (both words read, 3 Dec):
  - The standard uCRM numbering holds: 1 active, 2 ended. 3 = suspended is then the only reading of 3 that fits. It
    stays **unobserved**, because no service is suspended today.
  - `LIVE_STATUSES = [1, 3]` is pinned (§Y.3, C5), with the warn-line safeguard.
  - **F-C, confirmed as two defects in `WinBack`.** It asks uCRM for `statuses[]=3`, then 5, as its "ended" services
    (`lib/WinBack.php:39-40`).
    - **Today it finds no former customer at all.** The 18 ended services are code 2, and codes 3 and 5 do not exist.
    - **The first suspended service would be treated as ended.** A customer who has not paid would then be sent
      win-back messages as a former customer.

    A separate decision for the owner, outside Part E.

**Second reading, 3 Dec 05:58 UTC: every section read.** The uCRM, settings, lines and states sections are identical to
the first.

- **N-E3, inbound messages a day, 19 Nov – 2 Dec** ("linked" = in a chat linked to a uCRM client today; not every linked
  client has a live service):

  | Line role | Inbound a day | Of which linked |
  |---|---|---|
  | sales (the department line and the five salesperson lines) | 105–244 | 0–19, mostly 0–8 |
  | support | 13–168 | 0–79, mostly 40–80 |
  | accounts | **none at all in 14 days** | — |

  No conversation's channel fell outside the registry ("other": none).
- **N-E2, the worker's identified sales turns, 10–28 Nov** (the log has no such line after 28 Nov):
  - **0 turns a day with a live service**;
  - 1–6 a day identified with none.
- **What it meant for E6 (then scope `sales`): Part E would almost never fire.** Put back to the owner the same day, who
  chose **sales and support**: scope `all` (§Y.10).
  - Existing customers write to the **support** number, about 40–80 messages a day in chats linked to a client. On the
    sales lines the worker saw none with a live service in 18 days.
  - The owner's request was to stop the assistant answering existing customers, so this goes back to the owner as a
    question; it is not changed here.
  - In practice `all` means sales and support, since the accounts number had no inbound messages at all.
  - The cost of including support: a customer reporting a fault there gets the fixed reply and waits for staff, instead
    of the assistant's troubleshooting.
  - Sizing with support included: at most one fixed reply per chat in 12 hours, and alerts at most every 3 hours per
    chat. That is on the order of tens of alerts a day, each delaying proactive sends by up to `wa_send_gap_min_s`
    (absent, so its default).

**Third reading, 5 Dec 07:49 UTC: every section read** (installed `771a3c1`; the reader now also prints N-V1–N-V3 and
N-U1, §Z.1.5 and §Z.2.4). Counts only; the owner's log holds the example ids, not this file.
- **N-E1:** 58 services: **code 1 — 40 services (35 clients); code 2 — 18 services (17 clients)**. Asked directly for
  each other code 0–9: none exists. Still no suspended service; `LIVE_STATUSES` stays `[1, 3]`.
- **N-E4:** code 1: 7 clients with `clientType` 1 and 28 with `clientType` 2, none `isLead`; code 2: 2, 10, and 5
  absent from the client list, as on 3 Dec.
- **N-E2:** the settings, the lines and their hand-over targets are unchanged. States: `new` 5055, `human_active` 1008
  (about 15 %), `needs_human` 461 (about 7 %).
- **N-E3, 21 Nov – 5 Dec:** sales 45–244 inbound a day, 0–8 of them in linked chats; support 13–168, 0–79 linked;
  accounts still none.
- **N-E2, the worker's identified sales turns, 12 Nov – 3 Dec:** none with a live service; 1–5 a day with none.
- **Nothing here changes Part E's decisions** (§Y.10): scope `all` still means sales and support in practice, and the
  support number is where the fixed reply will mostly fire.

- **N-E1 — the live service status codes.**
  - A read-only query prints, for every status code with a non-zero count, the count and **one service id** carrying
    that code. A service id is a number; no client data is printed.
  - The owner opens each of those services in uCRM and reports only the word it shows: active, suspended, ended,
    prepared, and so on.
  - `LIVE_STATUSES` is pinned to every code whose word is "active" or any kind of "suspended", so a no-pay suspension
    with a code of its own is caught too.
  - The same reading settles F-C.
- **N-E2 — sizing.**
  - Fixed replies and alerts a day: from the worker log, the lines *"identified customer, N live service(s)"* per day
    on the sales lines with N > 0.
  - Extra uCRM requests a day: identified turns whose list was empty, plus accounts-number turns under `all`.
  - The alerts' total spacing delay: alerts × `wa_send_gap_min_s`.
  - Read `wa_send_ledger`, `wa_send_gap_min_s`, `wa_handover_copy_central`, `wa_human_cooldown_minutes`,
    `alert_hours_from`/`_to`, `alert_patience_minutes`, and each sales line's `handover_to`.
- **N-E3 — the support and accounts numbers.** Inbound turns per day by identified customers on each, to inform E6.
- **N-E4 — F-D's size.** A read-only count of clients holding a service at a live status, split by `clientType` and
  `isLead`: how many paying customers today's sales prompt calls prospects. Not needed for Part E.

### Y.10 Decisions for the owner — answered 3 Dec

The owner chose every recommendation ("go with your recommandation", 3 Dec). E6 was then revised the same day, after
the second production reading (§Y.9) showed that existing customers write to support, not to the sales lines.

| | Question | Decided |
|---|---|---|
| **E5** | The fixed reply's exact words. On a salesperson's own line they go from that salesperson's number too | The text in §Y.6. It must match no word on the escalation list |
| **E6** | Which numbers: the sales lines only, or also support and accounts? | **Sales and support** (scope `all`; the accounts number is included too and had no inbound messages in 14 days). Revised 3 Dec from "sales lines only": with it, Part E would almost never have fired (§Y.9). Accepted cost: a customer reporting a fault on support gets the fixed reply and waits for staff, instead of the assistant's troubleshooting |
| **E7** | The repeat window, what happens inside it, the alert's cooldown, and the watchdog | 12 hours; inside it nothing goes to the customer, only the alert; cooldown 3 hours; the watchdog stays on for these chats |
| **E8** | Who is also alerted when the existing customer holds a live quotation (Part K on) | The quotation's owner, with its reference |
| **E9** | Voice notes in the acknowledgement modes, and a voice acknowledgement after a fixed reply | Unchanged: the acknowledgement already hands over to a person. The customer may get the fixed reply and an acknowledgement close together. The alternative changes `VoiceAck` and `MediaWorker` to count a fixed reply inside the window as already said |
| **E10** | Who gets the alert: the line's hand-over setting, or Part X's rule? | **The line's hand-over setting**, as every hand-over today: the salesperson only on a line set to hand over to its owner, and the central desk copied by default |

F-C (win-back and status 3) and F-D (the prompt's "Prospect") are separate decisions. They are asked once N-E1 and
N-E4 are read.

### Y.11 Known limits

- **Nobody new is identified.** A number uCRM does not hold, or holds for several clients, gets the assistant.
- **During a uCRM outage an existing customer gets the assistant (E4).** So does one whose empty or absent list needs
  Part E's own read, when that read takes longer than 5 s. Identity keeps today's 30 s timeouts.
- **A store that cannot take the claim sends the turn to the assistant (A2).** A release that fails leaves the window
  armed: the next message inside it gets no fixed reply, but the alert still goes.
- **A chat a colleague has ever answered stays `human_active`** (nothing clears it, §Y.2). It shows as "Active" rather
  than "Needs Reply"; the alert says so. Overwriting `human_active` is not the fix: the follow-up scan and gate read it
  as handled, so E3 would change.
- **The typing guard reads the claim before identity is known.** A turn inside an armed claim that then turns out not
  to be an existing customer is answered by the assistant without "typing…". That happens on an E4 turn, a service
  that ended inside the window, or a reassigned number.
- **The six inherited hand-over paths (§Y.2)** hand a Part E customer's turn over as they do anyone's, with the
  `wa.escalation` event's effects. Paths 1, 2 and 4 send no holding line; paths 3, 5 and 6 may, when `ai_handover_message` is
  set. The out-of-order voice check counts the fixed reply
  as an answer, like any assistant reply. A re-run of a Part E event never reaches them.
- **The typing guard reads form 1 only.** An existing customer whose window is armed only by form 2 or form 3 sees
  "typing…" and then gets nothing.
  - Form 3 is the E9 flow: an acknowledgement and its hand-over, then a typed message. A hand-over sets `needs_human`,
    not `human_active`, so no pause stops the turn first.
  - Form 2 has two triggers:
    - a colleague's reply from the handset with a photo, voice note or document leaves only a seen mark
      (`evo_webhook.php:191-194`; `WaSeenMarks.php:69-75`). That mark sets no `human_active`, so no pause applies,
      whatever `wa_human_cooldown_minutes` is;
    - an Inbox reply older than a pause that is shorter than the window.

  Widening the guard to forms 2 and 3 would bring back R2-M01: prospects losing "typing…".
- **A release that fails after a certain send failure** leaves the claim at `claimed`. The event's re-run then reads it
  as doubtful: the reply is not sent again, and the alert says it may not have reached them. It needs two failures in a
  row.
- **A voice acknowledgement can follow a fixed reply** inside the window, since `VoiceAck` reads no Part E row (E9).
  The reverse order is covered (§Y.5, form 3).
- **The three effects in §Y.8 that remain:** the spacing delay, the doubtful reply that arrived, and the mark outliving
  its identity.
- **If `linkToCrm` failed for the turn** (it is non-fatal), the conversation's follow-ups are at the `enquiry` level and
  the mark stops one from sending itself. It is logged when it happens.
- **At night the watchdog is silent.** A message inside both the window and the alert's cooldown therefore pages
  nobody until the alert hours open or the cooldown ends.
- **The alert carries the customer's display name and number**, as Part X's and the hand-over's do. The log lines
  carry neither.

### Y.12 Tests (`tests/quote_followup/EX_existing.php`, cases EX00–; weakened copies `mutants_EX.php`)

**The id.** `EX` is unused: the existing prefixes are A AK B C D E F FX G H HA I J K KP KR L M N OH Q QP QR QW TR U WB WD
X XW, and `E` is taken by `E_number.php` and `mutants_E.php`.

**The set-up.** Fictitious numbers only. uCRM, Evolution and the clock are fakes. The store is the real `SqliteStore`
on a temporary database. Every case counts the uCRM requests made. Conversations start in `new`, as in production
(§Y.2); the mark's cases also start one in `bot_active`, as a book created from scratch has.

- **Off and out of scope:**
  - switch off → the model is asked, with **no** extra uCRM request and no typing change;
  - South Sudan with the switch on → unchanged;
  - conversation 0 → the assistant;
  - scope `sales` → the support and accounts numbers unchanged;
  - scope `all` → the fixed reply there too;
  - a partner line → in scope, with the alert to the central number.
- **Who counts (C4, C5):**
  - one service at 1 → the fixed reply;
  - at 3 → the fixed reply (as pinned);
  - all ended → the assistant, **with no extra request**;
  - no services → the assistant;
  - `clientType` 1 with `isLead` false and a live service → the fixed reply;
  - `isLead` true with a live service → the fixed reply;
  - ambiguous → the assistant;
  - unknown → the assistant.
- **Requests (C5):**
  - a sales line whose context list holds a live status → no extra request;
  - the support number, likewise → no extra request;
  - an empty context list → one short read;
  - the accounts number under `all` → one short read.
- **E4:**
  - Part E's read fails (null, timeout, HTTP 500) → the assistant and one log line;
  - identity fails → the assistant.
- **The action (A3):**
  - exactly one outbound row with `event_key = 'wa_existing_customer'`, role `assistant`;
  - the claim `sent`;
  - `needs_human` set from `bot_active`, and from `new` and `closed`;
  - **`human_active` left as it is**, and the alert says so;
  - no `wa.escalation` event, no `wa_no_ai` row, no lead, no model call.
- **The alert:**
  - `handover_to` `owner` → the salesperson plus the central copy;
  - the copy off → the salesperson alone;
  - `department` → central;
  - Part K on, with a live quotation → its owner too, naming the reference;
  - its owner being the line's salesperson → one alert, not two;
  - Part K off → the ordinary rule;
  - each text, with its own key.
- **Repeat (§Y.5):**
  - a second message inside the window → nothing sent, no typing indicator, and the in-window alert only after its
    cooldown;
  - an armed claim seeded with the conversation in `new` → the in-window mark;
  - after the window → the fixed reply again;
  - burst on, three texts → one reply;
  - burst off → one reply;
  - a holding line inside the window → no fixed reply;
  - a voice acknowledgement `sent`, or `uncertain`, inside the window → no fixed reply;
  - a colleague's reply inside the window → no fixed reply. The set-up pins `wa_human_cooldown_minutes` below the
    window, with the reply older than the pause; otherwise the pause parks the turn first;
  - form 2 with a staff-named row and with a "Team" row → armed; a "DishNet Plugin" row (an invoice) → not armed;
  - a colleague's Inbox image sent within 3 h of the window's end → not armed;
  - a claim for another client → the fixed reply;
  - a changed text → still inside the window;
  - a claim older than 8 days → pruned;
  - a value of `_reply_hours` or `_alert_cooldown_hours` outside 1–168 → 12 and 3;
  - an unreadable scope → `all`.
- **Time zones:** the arming read under both UTC and Africa/Kampala, with a holding line written between 00:00 and
  03:00 Kampala time, as §L does for Part H.
- **The typing guard:**
  - a prospect with a holding line inside the window → "typing…" shown;
  - an out-of-scope number with a holding line → "typing…" shown;
  - an armed claim → none;
  - an armed claim with the switch off → "typing…" shown;
  - an armed claim on the support number under `sales` → "typing…" shown;
  - an existing customer armed only by form 3 → "typing…" shown, then nothing (the stated limit).
- **Sends (A1, A2, A4, A5):**
  - may-have-been-sent, then a second message → nothing sent, the doubtful alert, the mark;
  - `storeMessage` forced to throw → caught, no retry, one reply in all;
  - the echo arriving while the claim is updated → claimed as ours, not stored as "Team";
  - a crash after the send whose unclaimed echo arrives as "Team" before the re-run → the re-run goes to A1 before the
    pause: no hand-over, the doubtful alert carrying "The Inbox may show this chat as Active.", and `human_active`
    left as it is;
  - a re-run on a line whose `handover_to` is `owner` → the salesperson and the central copy are alerted; with Part K
    on and a live quotation → its owner too;
  - `EvoWebhookGuard::claim` failing and the echo arriving after the store → de-duplicated by `wa_message_id`: no
    "Team" row, the state unchanged;
  - Evolution answering 502 to every POST for 40 minutes, then a message after it recovers → nothing to the customer,
    the doubtful alert sent under `:try2`;
  - a colleague's handset image inside the window, then a typed message → "typing…" shown, nothing sent, the in-window
    alert;
  - a re-run whose uCRM read now fails, or whose service has ended → no model call, still A1;
  - an own claim `doubtful` on a re-run → the doubtful alert once, the mark;
  - another event's `claimed` claim (a burst gather took over a crashed event) → the claim made `doubtful`, the doubtful
    alert;
  - `registry_unreadable` at the send → the claim released, a retry, one reply in all;
  - a re-run of the same event with its claim `sent` → no send, the mark, and the after-reply alert at most once;
  - a re-run with its claim still `claimed` → no send, the doubtful alert, the mark;
  - suppressed, and refused by policy → no hand-over, the claim released, the alert, the mark;
  - another failure → a retry, one reply in all;
  - every attempt failing → no `wa.escalation`, no holding line, the "could not be sent" alert, the mark;
  - the claim write throwing → the assistant;
  - the last attempt of a Part E turn failing on something other than `ExistingCustomerSendFailed`, with its claim
    present → no hand-over (A5 by the claim).
- **Precedence:**
  - Part X listed → no reply;
  - the human pause → parked;
  - a voice transcript in mode `reply` → the fixed reply;
  - a transcript answered out of order → today's hand-over;
  - an acknowledgement mode → unchanged;
  - a refused reply route → today's hand-over;
  - a note that cannot be transcribed → today's hand-over.
- **E3:** for each sender in §Y.8, its verdict after Part E equals its verdict for a control conversation that got an
  assistant reply instead, apart from the three stated effects, which each have their own case:
  - the spacing delay;
  - a doubtful reply whose echo arrives unclaimed;
  - a reassigned number after Part E's mark.
- **The watchdog:** an unanswered message inside the window is listed by `findUnanswered` after the patience time.
- **Settings:**
  - `set_config` refuses a text with each escalation word, a text over 300 characters, and a scope other than the two;
  - a stored text with an escalation word falls back to the built-in text;
  - the built-in text matches none.
- **Logs:** no phone number, no name and no client id in any line Part E writes.
- **Part X's suites run unmodified.**
- **Weakened copies** (each must fail at least one case above):
  - the switch ignored;
  - the Uganda gate removed;
  - conversation 0 let through;
  - the scope ignored;
  - an ended status counted;
  - `is_lead` used to exclude;
  - a failed read treated as "existing";
  - a non-empty context list re-read;
  - ambiguous not excluded;
  - the repeat rule removed;
  - the claim's client id ignored;
  - the claim written after the send;
  - the claim released on may-have-been-sent;
  - an own `claimed` claim re-sent instead of treated as doubtful;
  - the holding-line arming removed;
  - the voice-acknowledgement arming removed;
  - the colleague arming removed;
  - the arming read in local time;
  - the typing guard reading the holding line;
  - the typing guard ignoring C1–C3;
  - the in-window mark removed;
  - the own-claim look-up removed, or moved after the human pause;
  - A1 deciding by the claim's owner instead of its state;
  - `registry_unreadable` not retried;
  - a throw after a confirmed send left uncaught;
  - the echo claimed after the claim update;
  - form 2 read through `humanRepliedSince`;
  - A5 recognising the exception class only;
  - the look-up path alerting without resolving the owner or the quotation;
  - `wa_message_id` left off the stored row;
  - the alert retry removed, or not bounded at three;
  - the typing indicator shown inside the window;
  - `Handover::escalate` or `refusedByPolicy` called from Part E's branch;
  - A5 removed, so the dead path hands over;
  - a `wa_no_ai` row written;
  - the check moved before Part X;
  - `human_active` overwritten;
  - the mark missing on the doubtful path;
  - the escalation-word refusal removed;
  - the alert's routing changed;
  - the quotation owner dropped;
  - the doubtful alert sharing the main key;
  - a phone number in a log line.

### Y.13 Build order and migration

No migration: the claim lives in the plugin's store, as `AlertService`'s locks do. **M0 — E** comes before the other
parts' steps (§M):

1. `DishNetTools::liveServices`;
2. `ExistingCustomer`, with the claim;
3. `ExistingCustomerSendFailed`;
4. `AlertService::existingCustomer`;
5. the check, the own-claim look-up, the typing guard and the `onDead` branch in the worker;
6. the settings;
7. the tests.

Under the routing decided in E10, `NoAiAlert` is not touched. M0 needs N-E1 read first, to pin `LIVE_STATUSES`.

### Y.14 Review 1 (2 Dec; two read-only reviewers against `771a3c1`)

**21 findings, all confirmed against the code, none refuted. 53 claims verified**, among them the step order in
`handle()`, every sender in §Y.8, and the escalation-word scan run on the proposed text. The ids are review 1's: R1-C
for the claims reviewer, R1-A for the adversary. They are not the owner's decisions E1–E10.

| Finding | What it found | Applied |
|---|---|---|
| R1-A01 (major) | `is_lead` is set by `clientType` 1: paying customers would have got the assistant | C4 reads neither flag; F-D; N-E4; tests |
| R1-A02 (major) | Only a stored row armed the window: a doubtful send, a failed store or a crash would send the fixed reply twice | The claim before the send (§Y.5); A2–A4 |
| R1-C1, R1-A09 (major) | Moving `NoAiAlert::recipient()` breaks NM13's anchor; the NA range is NA00–NA20 | The recommended routing leaves `NoAiAlert` alone; the alternative makes it public without moving it (§Y.7) |
| R1-A03 | Conversation 0 is shared | C2 |
| R1-A04 | The watchdog pages about in-window messages; nobody is paged at night | §Y.5, §Y.11, E7 |
| R1-A05 | "typing…" then nothing, inside the window | The typing guard (§Y.3) |
| R1-A06 | `human_active` is never cleared, so the Inbox mark is skipped on chats staff have ever answered | §Y.11; the alert says so |
| R1-A07 | Inherited paths still hand over; the policy refusal escalated | Part E's own branch (A4); the paths listed |
| R1-A08 | Test section `E` is taken | `EX` |
| R1-A10 | Part X's rule ignores each line's hand-over setting; partner lines | E10; partner lines named |
| R1-A11 | Alert ledger rows delay proactive sends | §Y.2, §Y.8, N-E2 |
| R1-A12 | Two automated promises after a holding line or a voice acknowledgement | §Y.5, form 3 |
| R1-A13, R1-C2 | E8 works only with Part K on | Stated; a test with Part K off |
| R1-A14 | A slow uCRM: the context's read succeeded where Part E's short read would fail | The context's list decides (C5) |
| R1-C3 | `QuotedAlert` is sent after the send, not in `askBrain` | §Y.4 |
| R1-C4 | The gate reads the last 60 messages | §Y.2 |
| R1-C5 | The scan row's citations | §Y.8 |
| R1-C6 | The voice `person_active` skip lasts 30 minutes after the event | §Y.2 |
| R1-C7 | Conversations start in `bot_active`, not `new` | §Y.2, §Y.12 |

### Y.15 Review 2 (2 Dec; two read-only reviewers on the revised section)

**20 findings, all confirmed, 23 claims verified.** The reviewers disagreed on one point: whether two reply workers
can run at once. **They cannot**: `AiReplyWorker` takes a per-class `flock` before claiming any event
(`WorkerBase.php:96-99, 212-219`). The "two workers claiming at once" case of review 1's version was replaced by a
re-run of the same event, and by a store that cannot be written. R2-M is the mechanisms reviewer, R2-C the consistency
reviewer.

| Finding | What it found | Applied |
|---|---|---|
| R2-C02 (major) | `onDead` receives the exception, so Part E's own failures need not end in a hand-over | A5; `ExistingCustomerSendFailed` |
| R2-C03 (major) | N-E1 could not reveal a separate no-pay code | One service id per code, each opened by the owner |
| R2-C01 (major), R2-M05 | The claim recorded no owner or state: a crash re-run could say "no reply was sent" when one was | `{client_id, event_id, state, at}`; the A1 exception; a key per alert kind |
| R2-M01, R2-C04 | The typing guard read holding lines, so prospects and out-of-scope numbers lost "typing…" | The guard reads only Part E's claim, after C1–C3 |
| R2-M02, R2-C12 | A non-empty list was read again, and N-E2 counted the wrong turns | A non-empty list decides either way; N-E2 re-based |
| R2-M03, R2-C14 | "Atomic" was claimed on a check-then-set precedent; a claim that throws had no rule | One reply worker at a time (§Y.2); a claim that throws sends the turn to the assistant; AlertService is no longer cited as a model |
| R2-M04, R2-C07 | The Inbox mark was missing on the doubtful, refused, suppressed, in-window and re-run paths | The mark wherever Part E alerts |
| R2-C05 | A fixed reply does not stop a later voice acknowledgement; an uncertain acknowledgement was not counted | E9 states both orders; form 3 reads `wa_voice_acks` |
| R2-C06 | Two inherited paths were missing: the route refusal and a note that cannot be transcribed | Five paths (§Y.2) |
| R2-C08 | `needs_human` outlives a reassigned number | §Y.8, §Y.11, a test |
| R2-C09 | A doubtful reply that arrived is stored as "Team" through its echo | §Y.2, §Y.8, a test |
| R2-C10 | Two numbered lists in §Y.3, and review ids that read like decisions | C1–C5, A1–A5; R1- and R2- ids |
| R2-C11 | §K had no step for Part E; the header and §M's introduction were stale | H0 in §K; the header; §M |
| R2-C13 | The claim had no client id, and colleagues' replies did not arm the window | Form 1's client id; form 2 |
| R2-C15 | Eight rules had no case | Each has one in §Y.12 |

### Y.16 Review 3 (2 Dec; two read-only reviewers on `be8a995`)

**15 findings, all confirmed, 30 claims verified.** R3-F is the reviewer checking review 2's fixes; R3-A is the fresh
adversary.

| Finding | What it found | Applied |
|---|---|---|
| R3-A01 (major) | A re-run re-read identity and services first: an outage or an ended service on that attempt sent the assistant's reply after the fixed one | The own-claim look-up, before the route and the pause (§Y.3) |
| R3-F1 (major) | A crash after a delivered send: the unclaimed echo set `human_active`, so the re-run was parked and dropped and nobody was told | The same look-up, which runs before the pause |
| R3-F2, R3-A05 | The `sent` update came before `claimOwnEcho`, opening a window for the echo to be stored as "Team" | A3 in today's order: echo, then `sent`, then the store |
| R3-A02 | A1 decided by the claim's owner, not its state: an own `doubtful` claim and a burst-gathered crashed event had no rule | A1's table by state |
| R3-A03 | `registry_unreadable` at the send would have left the first message unanswered | Retried, as today (A4) |
| R3-A04 | A throw after a confirmed send on the last attempt ended in today's hand-over | A3 never throws; A5 also recognises the claim |
| R3-F3, R3-A06 | Form 2 named a function that compares Kampala rows as UTC and has no ledger exclusion | `HumanTakeover::since()` (§Y.5) |
| R3-F4 | One MediaWorker citation was a refused route with no holding line | Six paths (§Y.2, §Y.4) |
| R3-A07 | Form 3 arms the window but not the typing guard | Stated (§Y.11), with a case |
| R3-A08 | Three cases could not catch their copies without pinned set-ups | Set-ups pinned; two copies added (§Y.12) |
| R3-F5, R3-A09 | H0's check failed on a correct build for a chat staff had answered | H0's preconditions (§K) |
| R3-F6 | The header, §K's introduction and §N did not mention Part E | Updated |

### Y.17 Review 4 (3 Dec; two read-only reviewers on `3a9b7d2`, with the decisions recorded)

**8 findings, all minor and all confirmed, 30 claims verified.** Two pairs found the same thing, so 6 points were
applied. The rounds have converged: 21, 20, 15, then 8 minor findings, none breaking E1–E4 or a decision outside a
narrow case.

| Finding | What it found | Applied |
|---|---|---|
| R4-01, R4-1 | On a re-run the look-up path had resolved neither the line's owner nor the quotation, so its alert went to the central number only | The look-up resolves both (§Y.3); a case |
| R4-3 | A3's stored row had no `wa_message_id`, the backstop when `claimOwnEcho` fails silently | Added (A3); a case |
| R4-4 | During an Evolution outage the doubtful alert also fails, and its key then holds the retry | The claim records the alert's result; A1 retries under `:try<n>`, at most three times (§Y.5, §Y.7); a case |
| R4-2 | Form 2 also shows "typing…" then nothing, and a handset photo needs no pause | §Y.11, §Y.4; a case |
| R4-02 | A case expected the mark where the echo had already set `human_active` | The case corrected |
| R4-03, R4-04 | Which inherited paths send a holding line; `since()`'s citation | Corrected (§Y.11, §Y.5) |

---

## Z. Parts V and U — win-back that finds ended services, and a customer's standing in the prompt (owner, 3 Dec; designed 3 Dec, reviews 1–3 applied)

**Request** (owner, 3 Dec, answering §Y.9's findings F-C and F-D): "Fix both". Both come from the production reading
of 3 Dec:
- uCRM status 1 is "Active" and 2 is "Ended";
- no service has a code from 3 to 9 today. 3 is "Suspended" by uCRM's standard numbering, unobserved;
- 7 of the 32 clients holding a code-1 service have `clientType` 1 with `isLead` false.

**Scope**, as for every part: **Uganda only** (`StaffJobsGate::applies`), each part with its own switch, **off by
default**, and South Sudan byte for byte unchanged. Paths are relative to `dishnet-hybrid-sudan/`, and `W:` is
`workers/AiReplyWorker.php`. All of it is read from `release/5.18.107` (`771a3c1`), mapped by two read-only mappers
on 3 Dec and reviewed by two more (§Z.6).

### Z.1 Part V — win-back finds ended services

#### Z.1.1 What the code does today

- **The Uganda win-back** is `lib/WinBack.php`.
  - `cron/customer_reminders.php:62-68` runs it once a day between 09:00 and 17:00 (`cron/master.php:295`, gate
    `reminders`, Uganda through `StaffJobsGate`).
  - It has **no switch of its own**. `NotifyGate::WINBACK_OPTOUT` is defined (`lib/NotifyGate.php:33`) and read nowhere.
  - `run()` returns `['sent' => n, 'skipped' => n]`, which the caller logs as *"Win-back done — sent=N, skipped=N"*
    (`cron/customer_reminders.php:65`).
- **It asks uCRM for status 3, then for 5 if that list is empty**, as the "ended" services: `clients/services?statuses[]=3
  &limit=500` (`WinBack.php:39-40`). **It never asks for 2**, which production reads as "Ended".
- **It never checks a returned service's own status.** It reads only `id`, `clientId`, the name and `activeTo`
  (`:44-48`), and trusts uCRM's filter. Nothing in the repository proves that uCRM applies `statuses[]`: every caller
  assumes it, one comment hedges, and the test fake applies it (`tests/fixtures/fake_ucrm_notify.php:65-75`). It reads
  one page with no offset.
- **Who qualifies:**
  - `activeTo` falls 7–10 days before today, inclusive (`:41-49`);
  - no other service of the client has status **1** (`:53-57`). That read is `get(…) ?? []` (`:54`), so **a failed
    read counts as "no other service"**;
  - the client has a contact phone (`:62`);
  - the number is not on the assistant-off list (`:68-74`);
  - the claim `WB<service id>` succeeds (`:76`). The claim is **per service**, so a client with two ended services in
    the window gets two messages half a second apart (`:50-51, 76-80`).
- **The send** is a fixed text, "We Miss You — DishNet Africa": the customer's name, "your <service> service ended on
  <date>", "reconnection offers", the accounts phone and the support link (`lib/NotificationService.php:1116-1134`).
  - It goes from the accounts sender as `CLASS_PROACTIVE`, so STOP holds it.
  - It is recorded in the ledger as kind `winback`.
- **What happens today depends on whether uCRM applies the filter:**
  - **If it does** (the expected reading), both lists are empty and win-back sends nothing. None of the 18 ended
    services can ever be reached.
  - **If it does not**, the first list is every service. Code-2 customers whose `activeTo` falls in the window are
    reached by accident. An **active** customer whose `activeTo` falls there, and who has no other code-1 service,
    is told their service ended. Which holds was **unknown**, so it was read before the build. **Read 5 Dec: uCRM applies the filter (N-V2), and
    win-back has never sent (N-V3).** So today win-back sends nothing, and keeping it off at the deploy changes nothing.
  - **The first suspended service** (code 3), with the filter applied, would be treated as ended: a customer who has
    not paid would be sent "your service ended… we'd love to have you back".
- **South Sudan's copy** (`cron_maintenance.php:1203-1284`) has the same queries and runs only off Uganda. **It is not
  changed**, under the scope rule.
- **The `activeTo` field.** The owner's screenshot of an "Ended" service (3 Dec) shows its active period with an end
  date. That the API's `activeTo` carries it is **verified**: all 18 ended services carry it (N-V1, 5 Dec).

#### Z.1.2 The design

- **The switch, `winback_ended_enabled`, is read inside `WinBack::run()`** from the `$config` it already receives.
  - Absent or off → **no uCRM request and nothing sent**. `run()` returns `['sent' => 0, 'skipped' => 0]`; its shape is
    unchanged, so the caller still logs "Win-back done". One extra line says *"Win-back off"*.
  - A caller that passes no config, as two test fixtures do, gets "off".
  - **"Off changes nothing" holds only if uCRM applies the filter** (§Z.1.1). If N-V2/N-V3 show win-back messages are
    going today, switching on at the deploy keeps them going, under the corrected rule (decision V1).
- **With the switch on:**
  1. **Ended means status 2, checked on each row.**
     - The list is read with `clients/services?statuses[]=2`, paged with `limit=500&offset=…`.
     - Paging stops at an empty page, a short page, a repeated first page, or 40 pages; the last two are logged.
     - **Only rows whose own integer `status` is 2 are kept**, so the result is right whether or not uCRM applies the
       filter. Codes 3 and 5 are never asked for.
  2. **The client's other services are read strictly.** WinBack reads them with **its own injected uCRM client**, as
     today (`$this->crm->get("clients/{$clientId}/services")`, `WinBack.php:54`), and passes the answer to
     `DishNetTools::strictServiceRows()` (§Y.3 C5). That returns an error, rather than an empty list, for a failed or
     malformed answer. `DishNetTools::liveServices` cannot be used here: it builds its own client from `ucrm.json` and
     cannot take an injected one (`lib/DishNetTools.php:33, 666-676`), so the test fakes would never be reached.
     - **When that read fails, the service is skipped and not claimed.** A later run inside the 4-day window tries
       again. The skip is counted as *could not read*, with one warn line.
  3. **The client is still a customer, and is skipped, when any other service has a status other than 2 or 5.**
     - A live service (`ExistingCustomer::LIVE_STATUSES`, `[1, 3]`) counts, so a client suspended on another service is
       not a former customer.
     - So does any other code (prepared, quoted, deferred, and so on; none exists today): a returning client whose new
       service is being set up is not sent "we miss you".
     - **Code 5 is ignored.** It is "Obsolete" by uCRM's standard numbering and by the code's own comment
       (`cron_maintenance.php:1215`): a service replaced by another one, not a service being set up. A former customer
       who once changed plan would otherwise be skipped for ever. No code 5 exists today.
     - The rule is simply "any other service whose status is not 2 or 5", so the one count, *skipped as still a
       customer*, covers both a live service and another code.
  3b. **An archived client is skipped** *(owner, 5 Dec, V3)*. When the client's own record (`clients/{id}`, read at
     `WinBack.php:59`) has `isArchived` true, the service is skipped and **not claimed**, and counted as *archived*. A
     person filed that client away; unarchiving it in uCRM lets a later run inside the window send. An absent flag
     counts as not archived, so the existing fakes, whose clients carry no such field, keep their results. The check
     comes before the assistant-off hold and the claim. 5 of the 18 ended services of 5 Dec belong to clients absent
     from uCRM's client list, archived by the look of it (§Z.1.5).
  4. **One message per client, not one per service.** The client's ended services in the window are grouped, and only
     the latest is named.
     - The claim `WB<service id>` is taken for **every status-2 service of the client that ended within the last 10
       days**, not only those in today's window. They are taken from both lists: the client's rows in the paged ended
       list (which always holds the in-window service) and the status-2 rows of the client's own read (step 2).
     - So a second service that ended a day or two later, which enters the window on a later run, finds its claim
       taken and sends nothing.
  5. **The setting.** `winback_ended_enabled` is a bool. Absent means off, and it applies to Uganda only. It is added
     to `$FLAGS` in `tools/set_config.php`, and `tools/sales_followup.php show` reports it beside Part E's switch.
  6. **Everything else stays as today:**
     - the 7–10-day window;
     - the contact phone;
     - the assistant-off hold;
     - the claim before the send;
     - `CLASS_PROACTIVE`;
     - the fixed text;
     - the ledger kind.
  7. **One log line of counts**, with no phone and no name. It counts services read, those kept at status 2, those in
     the window, clients skipped as still customers, skipped as *could not read*, skipped as *archived* (V3), and messages sent.
     - Rows whose own status is not 2, although the request asked for 2, also get one warn line. That means uCRM
       ignores the filter.
- **What the first days after switching on will do:** reach the code-2 services whose `activeTo` fell 7–10 days before
  each run. The 18 ended services of 3 Dec mostly ended earlier and fall outside the window, so **there is no
  back-catalogue burst**. N-V1 counts it.

#### Z.1.3 How it meets the rest

- **Part E.** A client with only ended services is not an existing customer (§Y.3 C5), so when they answer a win-back
  message the assistant replies, as E2 intends. The message comes from the accounts sender; the accounts number is in
  Part E's scope, but a former customer gets the assistant there too.
- **The `service.end` webhook message** (`webhook.php:2372-2397`) is unchanged.
- **E3:** unchanged. Part V writes nothing that Part E reads.

#### Z.1.4 Tests

**Existing tests that change, deliberately.** Each is listed here because §Y.7 says Part X's suites run unmodified for
Part E, and these edits are Part V's, not Part E's.

- **`tests/fixtures/notify_reminders_side.php:31`** builds `WinBack` with no config. It now passes `$config` and
  `$dataDir`, with `winback_ended_enabled` on in the harness's config.
  - Without that, `tests/test_reminders_one_path.php` section 5 (`:321`, `:323`) and both section-13 weakened copies
    (`:418-422`) would see nothing sent and fail.
  - Its ended services (`$winbackRun`, `:156-180`) move from status 3 to 2.
- **NA17** (`tests/quote_followup/X_noai.php:441-490`):
  - its fake's services gain `status 2`. They carry no status field today (`:449-451`), so the row check would drop
    them;
  - its book's config (`nx_book`) sets the switch on;
  - **its third run, which passes no config (`:487-489`), now sends nothing.** Its assertion and its label ("a caller
    that passes no tenant: nothing changes") are re-pointed on purpose, to "a caller that passes no config: win-back is
    off";
  - the strict assertion at `:469`, which pins the sends, the claims (`['WB72']`) and `$r === ['sent' => 1,
    'skipped' => 2]`, still holds. Service 72 is claimed from the paged ended list (step 4). `run()`'s shape is unchanged, and the
    strict read of the client's services uses the injected fake (step 2). The fake's `clients/{id}/services` answer,
    `[]` (`:453`), is a well-formed empty list, so it is read as "no other service", as today.
- **Anchors of existing weakened copies:**
  - **the assistant-off hold line** (`WinBack.php:69`) is kept verbatim, so NM27 (`tests/quote_followup/mutants_X.php:
    101-103`) still finds it;
  - **the claim lines change** (step 4), so section 13's second weakened copy, "win-back on the old file guard again"
    (`tests/test_reminders_one_path.php:413-416`, anchored on `WinBack.php:51` and `:76`), is re-pointed to the new
    claim code. It still asserts that a run without the claim sends twice.
- **The fake uCRM** (`tests/fixtures/fake_ucrm_notify.php:89`) gains `limit`/`offset` handling, so a paging case can be
  told apart from a repeated-page case.

**New cases (VB…):**
- switch off → no uCRM request, nothing sent, "Win-back off";
- a code-2 service in the window → one message;
- a code-3 service in the window → none;
- a fake that **ignores** the filter and returns codes 1, 2 and 3 → only the code-2 row is used, plus the warn line;
- 501 ended services → two pages;
- a repeated first page → stop, plus the warn line;
- another service of the client at 3, or at 0 → skipped as still a customer;
- the client's services read fails (HTTP 500) → skipped, not claimed, retried on the next run;
- two ended services in the window for one client → one message, both claimed;
- two ended services that ended one day apart → one message on the first day, nothing the next;
- a client with one service at 2 and one at 5 → the message, naming the code-2 service;
- an archived client with a code-2 service in the window → skipped, not claimed, counted as *archived*; the same client
  unarchived before a later run inside the window → the message (V3);
- South Sudan's copy → unchanged (its existing cases).

**Weakened copies:**
- the row check removed;
- the archived check removed (V3);
- 3 queried as ended;
- other non-ended codes ignored;
- a failed read treated as "none";
- a claim per service only;
- the switch ignored;
- the claim limited to today's window;
- code 5 counted as "still a customer";
- paging removed.

#### Z.1.5 Production values to read before the build (counts only)

- **N-V1:** among the code-2 services, how many have `activeTo` set, and how many fall in each of the last 30 days. It
  sizes the first days and shows whether `activeTo` carries the end date.
- **N-V2:** whether uCRM applies `statuses[]=2`: one request, compared row by row with the full list.
- **N-V3:** whether win-back has sent anything since 5.18.107: the `WB%` keys in `notification_dedup` and the kind
  `winback` rows in `wa_auto_sends`, by day.

With N-V2, N-V3 decides whether "off" at the deploy changes anything (V1).

**Read 5 Dec 07:49 UTC** (§Y.9, third reading):
- **N-V1:** all 18 code-2 services carry `activeTo`. 12 ended in the last 30 days, on eight days between 8 and 27 Nov;
  two fall in the window of a run on 5 Dec (ended 25–28 Nov). **So the first run reaches at most two services, and
  after that about one every two or three days: no burst.**
- **N-V2:** uCRM applies `statuses[]=2`: 18 rows, none at another status, the same 18 as the full list.
- **N-V3:** no `WB` claim in `notification_dedup` at all: win-back has never sent. **So V1's first branch holds: the
  switch goes on after the deploy (§K H0c), not at it.**
- **5 of the 18 belong to clients absent from uCRM's client list**, archived by the look of it. Asked on its own,
  the owner chose **V3**: win-back skips an archived client (step 3b).

**All three, and N-U1 (§Z.2.4), are read by the same read-only command as Part E's (`scripts/part-e-readings.sh`,
§Y.9).** It uses both the full list and the `statuses[]=2` list, each row by its own status, so a default list that
leaves ended services out is still counted. Rehearsed against a fake uCRM that applies the filter and one that
ignores it.

### Z.2 Part U — a customer's standing in the prompt

#### Z.2.1 What the code does today

- **The label's source.** `DishNetTools::normaliseCustomer` sets `is_lead` when uCRM's `isLead` is true **or
  `clientType` is 1** (`lib/DishNetTools.php:594`).
  - The brain prints *"Status: Prospect, not yet a customer"* or *"Status: Existing customer"* from it
    (`lib/DishNetAiBrain.php:1635-1636`), on every number.
  - Production has 7 paying clients with `clientType` 1 and `isLead` false.
  - The plugin's own uCRM probe calls `clientType` 1 a "residential person" (`lib/EfrisInvoiceMapper.php:103-106`).
  - E-mail drafts already use `isLead` alone (`lib/InboundMailWorker.php:273`).
- **The second customer line**, *"Service: has a live service with us"* / *"Service: none active yet — sign-up in
  progress"*, follows `has_service` (`DishNetAiBrain.php:1638-1639`).
- **The sales posture** (`:209-241`, sales only) also follows `has_service`:
  - false → *"IN OUR BILLING SYSTEM BUT HAS NO ACTIVE SERVICE YET — a sign-up in progress. A colleague has probably
    just created their account and sent a quotation… Carry the sale through"*;
  - true or absent → service mode.
  - `has_service` is set on the sales lines only, from statuses `[1, 3]` (W:576-589).
- **Where the context is built.** On the sales lines `buildContext` returns `BrainContext::build(...)` (W:703-728),
  which keeps only `name`, `is_lead` and `has_service` (`lib/BrainContext.php:166-179`; `_raw` is never present).
  On support and accounts the legacy context reaches the brain whole (W:731).
- **Contradictions measured** (mapper, 3 Dec), per kind of identified client:

  | Client | Sales today | Support today |
  |---|---|---|
  | (a) `clientType` 2, a code-1 service | Existing customer, service mode | Existing customer, "status 1" |
  | (b) `clientType` 1, `isLead` false, a code-1 service | **"Prospect"** beside "has a live service" and service mode | **"Prospect"** beside "status 1" |
  | (c) `clientType` 1, only code-2 services (a former customer) | "Prospect" and the **sign-up posture** ("a colleague … sent a quotation") | "Prospect" beside "status 2" |
  | (d) `clientType` 2, only code-2 services | **"Existing customer" beside "sign-up in progress"** | "Existing customer" beside "status 2" |
  | (e) `isLead` true, no services | "Prospect" and the sign-up posture | "Prospect" |
  | (f) identified, no services, not a lead | the label follows `clientType`; the sign-up posture | the label only |

- **The support number shows raw status integers** ("status 1", "status 2", `DishNetAiBrain.php:1835-1844`), while its
  role text speaks of "suspended or expired" (`:1127`).
- **A uCRM read failure on the sales lines looks like "no service".** `getCustomerServices` returns `ok` with `[]`
  (`DishNetTools.php:163`), so during an outage a customer with a live service gets the sign-up posture. The comment
  at W:575-576 says the opposite: "a failed read leaves the key out".
- **With Part E on (scope `all`)** a client in (a) or (b) normally never reaches the model on WhatsApp. The exceptions
  are conversation 0, a failed services read (E4) and a claim that cannot be written (§Y.3). Cases (c)–(f) still do,
  and (a)/(b) do whenever Part E is off.

#### Z.2.2 The design

- **The switch:** `customer_standing_enabled`, Uganda only, off by default. Off, the prompt is byte for byte today's.
- **Where it is computed: inside `buildContext`, before `BrainContext::build`**, so the new leaf passes through the
  contract like every other.
  - On the sales lines and the support number, `buildContext` reads the services itself, with Part U on, through
    `DishNetTools::liveServices($clientId, false)` (§Y.3 C5): today's timeouts, but an **error** on failure or on a
    malformed answer instead of an empty list.
  - That list also serves the sales `has_service` and the support prompt. Part E's C5 reads it and takes it as decisive
    even when empty (§Y.3), so no extra request is made.
  - **The setting.** `customer_standing_enabled` is a bool. Absent means off, and it applies to Uganda only. It is added
    to `$FLAGS` in `tools/set_config.php` and reported by `tools/sales_followup.php show`.
  - `buildContext` also keeps uCRM's own `isLead` (from `_raw`), which `is_lead` cannot give, because it folds in
    `clientType`. It is read as §G.2 item 2 says: `_raw.isLead`, or `_raw.is_lead` on the index-row fallback
    *(review 3, NL-Y2)*.
- **One standing per turn**, a new leaf `customer.standing`, with six values:

  | Standing | When | The DATA line |
  |---|---|---|
  | `existing` | a service in `LIVE_STATUSES` | *"Status: Existing customer — has a live service with us"* |
  | `former` | services read; none live; every service at status 2 or 5 (5, "Obsolete", is a superseded service) | *"Status: Former customer — their service has ended"* |
  | `lead` | services read and none; uCRM's own lead flag true (§G.2 item 2) | *"Status: Prospect in our billing system — no service yet"* |
  | `registered` | services read and none; that flag false or unreadable | *"Status: In our billing system — no service yet"* |
  | `other` | services read; none live; at least one at a code other than 2 or 5 | *"Status: In our billing system"* (no claim about service) |
  | `unknown` | the services were not read: a failure, or the accounts number | *"Status: In our billing system"* (no claim about service) |

  - `clientType` is never read.
  - `other` also writes Part E's warn line (§Y.3 C5), since no such code exists today.
  - **With a standing present, this one line replaces both the Status line and the Service line** (`DishNetAiBrain.php:
    1635-1639`), so no "sign-up in progress" can sit beside "former" or "unknown".
  - **The accounts number** reads no services in `buildContext`.
  - **When Part E's own read (§Y.3 C5) then succeeds**, after Part U's read failed or on the accounts number, the
    worker recomputes the standing and `has_service` from Part E's rows before `askBrain`. On the sales lines it builds
    the context again through `BrainContext::build`, so the contract still governs. A turn Part E sends on to the
    assistant then carries the true standing: `former`, `lead`, `registered` or `other`, instead of `unknown`.
  - With Part E off, or when its read fails too, the accounts number stays `unknown`.
- **Part N/L's exit (b)** (§G.2 item 2, §H item 4) drops `customer` on every line with registry role `sales` for a
  lead the plugin created (NL-R14).
  With Part U on it is decided on the standing:
  - plugin provenance, uCRM's own lead flag true or unreadable (§G.2 item 2, NL-Y2), and a standing that is none of
    `existing`, `former` and `other` → drop `customer`, so the prospect rules apply. In an outage, a plugin-created lead is far more likely a prospect than a customer;
  - any other standing → keep `customer`.

  Today a failed read gives `has_service` false, so the lead is dropped. This keeps that outcome.
- **The sales posture follows the standing:**

  | Standing | Posture |
  |---|---|
  | `existing`, `unknown` | service mode, as today when `has_service` is absent. The outage case comes back to the comment's intent |
  | `lead`, `registered`, `other` | the sign-up posture, as today. `other` is a service being prepared, quoted or deferred, which is what the sign-up posture was written for, and Part V reads the same codes the same way (§Z.1.2 step 3) |
  | `former` | **a new posture, worded by the owner (U1)** |

  **Where:** the posture block in `DishNetAiBrain::buildSystemPrompt` (`lib/DishNetAiBrain.php:213-242`) reads
  `customer.standing` first when it is present, and holds the `former` text (U1). With no standing it falls back to
  today's `has_service` logic, which keeps South Sudan and the golden prompts of section G unchanged.

  The wording for `former` (U1, chosen 3 Dec): *"THIS PERSON WAS A DISHNET CUSTOMER; THEIR SERVICE HAS ENDED. They may be coming back.
  Welcome them, answer as you would a new connection, and ESCALATE when they want to reconnect. Do not assume a
  quotation was sent."*

  In override mode (`bot_instructions_mode = override`) no posture block is sent, as today
  (`DishNetAiBrain.php:738-748`); the DATA line still is.
- **The support number's service lines gain their meaning:** "status 1" becomes *"active"*, 2 *"ended"*, 3
  *"suspended"*, and any other code keeps *"status N"*.
- **The contract.** `BrainContext::CONTRACT` gains the leaf `standing` (its six values) deliberately, and
  `tests/test_brain_context.php:139` changes with this section's reference.
- **What is not changed:**
  - `normaliseCustomer` and its `is_lead`. South Sudan, `ai_tools.php`, `ShopBotPayload`, the dashboards and the
    customer app read it;
  - e-mail drafts;
  - the external-brain payload. `tests/test_shopbot_payload.php:155` stays as it is.

#### Z.2.3 Tests

- **Golden prompts:** `tests/test_sales_numbers.php` section G compares 24 prompts by hash with the 5.18.88 brain. With
  the switch off it must pass untouched.
- **New cases (US…):** each kind (a)–(f), plus `other`, on sales, support and accounts:
  - the standing;
  - the one DATA line, with **no "sign-up in progress" text in it for `former`, `unknown` or `other`**;
  - the posture.
- **The outage:** the services read fails, or answers non-JSON → `unknown` and service mode, with no sign-up text.
- **`other`:** a client whose only service is at code 0 → the sign-up posture, and no "EXISTING DISHNET CUSTOMER"
  text. A client with services at 2 and 5 only → `former`.
- **The recompute:** Part U's read fails, then Part E's read shows code 2 only → `former` and its posture, not
  `unknown`. On the accounts number, Part E's read showing nothing → `registered` or `lead`.
- **Exit (b):** Parts L and U on, a plugin-created lead, the services read failing → `customer` dropped and the
  prospect rules. **Run at M2**, with Part L's provenance (§Z.5, M-1; NL-R14).
- **Exit (b) in a full outage** *(review 3, NL-Y2)*: the identity from the index row (`is_lead` 1), and both uCRM reads
  failing → `customer` dropped, the prospect rules, and the conversation linked `ai_identified_lead`. Its control
  *(review 4, NL-Z5)*: the same outage with the index row at `is_lead` 0 (a converted plugin client) → `customer`
  kept and the link `ai_identified`. Run at M2.
- **The external brain** (`shopbot_ai_url` set): in both outage forms, its payload carries no `has_service`, as
  §Z.4 states.
- **Mixed and missing flags:**
  - a lead (`isLead` true) with a live service → `existing`;
  - an index-row fallback (`_raw.is_lead`, no `isLead`), with the services read and none: `is_lead` 1 → `lead`;
    0 or absent → `registered` (NL-Y2).
- **Part E on:** (a)/(b) never reach the model; (c)–(f) carry their standing.
- **Support:** the service lines read "active", "ended" and "suspended".
- **Weakened copies:**
  - `clientType` read again;
  - a failed read treated as "none";
  - `former` given the sign-up posture;
  - the Service line kept beside the standing;
  - the accounts number given `lead`;
  - the switch ignored;
  - the leaf leaked into `ShopBotPayload`.

#### Z.2.4 Production value to read before the build

- **N-U1:** the split of identified clients into (a)–(f) and `other`: counts of clients by `isLead` × the kinds of
  service they hold. Counts only.

**Read 5 Dec** (384 clients in uCRM's list): a live service — 35, none `isLead`; no service — 9 not `isLead` and 334
`isLead`; only ended services — 6, none `isLead`. So today's standings would be `existing` 35, `lead` 334,
`registered` 9, `former` 6, and `other` none, since no code but 1 and 2 exists. The 7 `clientType` 1 clients with a
live service (N-E4) are among the 35 `existing` that today's prompt calls prospects (F-D).

### Z.3 Decisions for the owner — answered 3 Dec

The owner chose every recommendation (3 Dec).

| | Question | Decided |
|---|---|---|
| **V1** | When does win-back start reaching ended customers? | Switch `winback_ended_enabled` on after the deploy, once N-V1–N-V3 are read. It sends only to services that ended 7–10 days earlier, one message per client, so there is no burst. If N-V3 shows win-back messages going today, switch it on at the deploy so they do not stop |
| **V2** | The win-back message's text ("We Miss You — DishNet Africa…", fixed today) | Keep it. Reviewing it is the owner's option |
| **U1** | The words of the new "former customer" posture on the sales lines | The text in §Z.2.2 |
| **V3** | *(asked 5 Dec, after the readings)* Should win-back message a client archived in uCRM? | **No**: skipped, not claimed and counted; unarchiving the client in uCRM lets a later run inside the window send (§Z.1.2 step 3b) |
| **U2** | Switch on together with Part E, or after? | Together. With Part E on, the assistant mostly meets former customers, leads and registered clients: exactly the cases Part U makes truthful |

### Z.4 Known limits

- **An archived client is never won back** (V3). A person who wants one won back unarchives the client in uCRM first.
- **South Sudan's win-back copy keeps the same defect**: statuses 3 and 5, sent as transactional, with a file guard
  that repeats. It is out of scope by the release rule and recorded for South Sudan.
- **Code 3 = "Suspended" is unobserved.** Part E's warn line (§Y.3 C5) and Part U's `other` are the first signals of
  a surprise.
- **Part U adds no standing for the external brain** (`shopbot_ai_url` set; W:831-836). Its payload keeps `is_lead` and
  `has_service` (`lib/ShopBotPayload.php:146-149`). One thing does change there: with Part U on, a failed or malformed
  services read leaves `has_service` out, where today it is false. So during an outage the external brain gets service
  mode instead of the sign-up posture, which is the same correction as in-process.
- **Other screens keep their own, contradictory status maps.**
  - In the Inbox chat header, `includes/api/api_whatsapp.php:390` reads 2 as "Suspended", and 30 places give codes a
    meaning (mapper, 3 Dec).
  - These are staff screens, not the assistant, and are recorded for a later cleanup.
- **The prospect label on staff screens and in the customer app** still follows `clientType` 1
  (`CustomerAccountService.php:77`). Unchanged.

### Z.5 Build order

**M0b** (§M) comes after M0 (Part E):
1. `liveServices`' `$short` parameter;
2. Part V in `WinBack`, then its fixture and test edits;
3. Part U in `buildContext` (with the recompute after Part E's read), `BrainContext`, the brain's DATA line and its
   posture block, then its tests. **Part N/L's exit (b) on the standing is built in M2**, which reads the provenance only
   §H item 3 writes, and depends on M0b *(re-map, M-1)*.

### Z.6 Review 1 (3 Dec; two read-only reviewers on `adc5178`)

**18 findings, all confirmed, 42 claims verified.** V- and U- are the claims reviewer's; V-n and U-n the adversary's.

| Finding | What it found | Applied |
|---|---|---|
| V-T1, V-1 (major) | The switch off by default breaks existing win-back tests (sections 5 and 13, NA17), and the design said NA17's assertions were unchanged | Where the switch is read; the three test edits listed, NA17's third run re-pointed on purpose (§Z.1.4) |
| V-F1, V-2 (major) | A failed read of the client's other services would send "your service ended" to a live customer | The strict read; skip and do not claim on failure (§Z.1.2, step 2) |
| U-D1, U-2 (major) | The DATA Service line would still say "sign-up in progress" beside the new standing | One line replaces both (§Z.2.2) |
| U-4 | A non-JSON 200 becomes a one-row list: "non-empty" is not "real". This also corrects Part E (§Y.2, §Y.3 C5) | Only lists of well-formed rows count; `liveServices` rejects the rest |
| U-B1, U-3 | The standing computed after Part E's check would bypass the contract; `isLead` was not kept | Computed inside `buildContext` before the build; `isLead` kept |
| U-C1, U-1 | The accounts rule contradicted the table | Accounts is always `unknown` |
| U-C2, V-4 | Codes neither live nor ended had no rule | `other` in Part U; skip as still a customer in Part V |
| V-3 | Two ended services gave two messages | One message per client per run |
| V-5 | "Off changes nothing" holds only if uCRM applies the filter | Stated; N-V2 and N-V3; V1 |
| V-T2 | The fake ignores `limit`/`offset` | It gains them |
| U-S1 | Part U has no effect with `shopbot_ai_url` set | §Z.4 |
| U-L1 | A citation off by one line | W:575-576 |

### Z.7 Review 2 (3 Dec; two read-only reviewers on `d788617`, with the decisions recorded)

**14 findings (10 distinct), all confirmed, 41 claims verified.**

| Finding | What it found | Applied |
|---|---|---|
| ZV-1, V-A1 (major) | The strict read through `liveServices` cannot reach WinBack's injected uCRM client, so NA17's first run would send nothing | `DishNetTools::strictServiceRows()`, applied by WinBack to its own client (§Z.1.2 step 2); NA17 unchanged, explained (§Z.1.4) |
| V-A2 | Two services that ended a day apart still gave two messages on two days | Every status-2 service ended in the last 10 days is claimed (step 4); a case |
| ZU-1, U-A1 | `other` was given service mode, unlike today and unlike Part V's reading of the same codes | The sign-up posture (§Z.2.2); a case |
| ZV-2, V-A4 | The changed claim lines break the anchors of section 13's weakened copy | Re-pointed, stated; the hold line kept verbatim for NM27 (§Z.1.4) |
| VU-A3 | Neither new switch was declared in the settings tool | Both in `$FLAGS`, reported by `sales_followup show` (§Z.1.2, §Z.2.2); §K names the tool |
| ZU-2 | C5 would read again after a strict empty answer | C5 takes a strict empty answer as decisive (§Y.3) |
| ZU-3, U-A2 | "Part U changes nothing for the external brain" was not quite true | §Z.4 corrected; a case |
| ZU-4 | "(a)/(b) never reach the model with Part E on" overstated it | The three exceptions named (§Z.2.1) |
| ZK-1 | §K said every switch stays off, but H0c may turn win-back on at the deploy | The exception named |
| ZK-2 | H0b's check passes on support whatever Part U does | It names the sales lines |

### Z.8 Review 3 (3 Dec; two read-only reviewers on `2937fc9`)

**7 findings (6 distinct), all minor and all confirmed; 33 claims verified.** The rounds went 18, 14, then 7, none of
them major.

| Finding | What it found | Applied |
|---|---|---|
| Z-1, ZR-V1 | Which list the claims come from was ambiguous; read one way, NA17's claim `WB72` would be lost | Both lists named (step 4); NA17's claim explained, citation corrected to `:469` |
| ZR-VU3 | Code 5 ("Obsolete", a superseded service) was read as "being set up" | 5 ignored in Part V; counted with 2 for `former` in Part U; cases |
| ZR-U1 | With Parts E and U on, the standing stayed `unknown` after Part E's own read succeeded | The worker recomputes it from Part E's rows and rebuilds the context (§Z.2.2); a case |
| ZR-U2 | How the standing meets Part N/L's exit (b) in an outage | Decided on the standing (§Z.2.2, §G.2); a case |
| Z-3 | Where the `former` posture lives, missing from the build order | The posture block named (§Z.2.2, §Z.5) |
| Z-2 | The weakened copy "live set reduced to 1" could not be caught | Removed; "code 5 counted as still a customer" added |

---

## K. The owner's settings after the deploy (these parts)

The steps for H, N/L and S from docs/76 §K as it stood on 21 Nov, renumbered H1–H3 here so that "§K step 3" cannot
mean both W.1 (docs/76) and H. H0 is Part E's (§Y). 5.18.107's own steps are docs/76 §K steps 0–5.

All switches stay off at the deploy, except `winback_ended_enabled` when H0c says otherwise. Turn them on one at a time,
**in this order**, with `tools/set_config.php`, and check each with a test from a non-staff number.

- **H0 — E (Part E, §Y).** `LIVE_STATUSES` is already pinned in the build from N-E1, so there is nothing to set for it.
   - The decisions of 3 Dec are the defaults: scope `all` (E6), the built-in text (E5), 12 hours and 3 hours (E7).
     Nothing is set but the switch.
   - Turn on `existing_customer_enabled`.
   - Check it from a number that:
     - uCRM holds for exactly one client, with an active service;
     - is not on the staff list or on the assistant-off list;
     - writes to a sales line or the support number, in a chat **no colleague has ever answered**, or to a line it has
       never written to;
     - has had no holding line, voice acknowledgement or colleague's reply in the last `existing_customer_reply_hours`.

     Expected:
     - one fixed reply, "Needs Reply" in the Inbox, and the alert to the expected person (E10);
     - a second message → no reply, only the in-window alert once its cooldown allows.

     A chat a colleague has answered shows "Active" instead, and its alert says so. A colleague's reply inside the
     human pause parks the message, as today.

- **H0b — U (§Z.2), together with Part E (U2, decided 3 Dec):** turn on `customer_standing_enabled` right after H0. Check it from a number
  uCRM holds for a former customer (only ended services), **writing to the sales number or a salesperson's line**. The
  posture exists only there; on support or accounts the check would pass whatever Part U does. The assistant's reply
  should welcome them back, and must not speak of a quotation already sent.
- **H0c — V (§Z.1, V1, decided 3 Dec):** after the read-only check N-V1–N-V3, turn on `winback_ended_enabled`. If N-V3
  shows win-back sending today, it is turned on at the deploy instead, so nothing stops. **Read 5 Dec: N-V3 shows
  none, so it goes on after the deploy.** Check the next day's win-back log line:
  its counts show services read, kept at status 2, in the window, and sent.

- **H1 — H:** check that `wa_send_ledger` is `on` (the switch refuses otherwise), then `price_hi_enabled` on. Check it
  *(K-1a)* from a number uCRM does not hold with a live service, writing to a department number (not a salesperson's
  line, gate 11), in a chat no colleague has answered, not `needs_human` (gate 6b) and never closed in the Inbox
  (gate 6c, R3-H2), with no live quotation (gate 8),
  inside Monday to Saturday 08:00–20:00 (gate 13).
- **H2 — N and L.**
   - Check that `ai_lead_capture` and `ai_qualification` are on, and that the prompt is not in override mode with custom
     text.
   - Then turn on `lead_ask_enabled` and `lead_contact_enabled`, and in the same step run the v11 settings-text script
     (§G.3.2), which removes the NAME AND EMAIL paragraph.
   - Check it from a number **uCRM does not hold at all** (a client without the plugin's provenance fails item 2), that
     has **never been asked** (`lead_ask_at` empty on all its conversations, item 5), that is not on the staff or
     assistant-off list, and whose chat no colleague has answered. Its lead, if it has one, must not already hold
     both a real name and an email (item 6), and it must hold no live or `unknown` quotation, since Part K is on in
     production (item 7). Otherwise Part E (on since H0), or item 2, 5, 6, 7 or 7b, intercepts it *(K-1, NL-R12;
     review 3, NL-Y7)*.
     Note whether Part Q is on, for item 8's check.
   - `ai_crm_lead_sync` goes on only on the owner's word, after decision O6. The build carries §H item 11, so the
     plugin's own lead clients get no welcome; after switch-on, check that the first synced lead's number received
     no message from uCRM's `client.add` (NL-Y1).
   - A number-only lead appears in uCRM as **"Customer"**, with the number on its phone contact (§H item 12, O17).
     Staff find it there by the number, or from the plugin's Leads page.
- **H3 — S:** raise `followup_daily_cap`, then turn on `followup_same_day_enabled`. Check it under the same conditions
  as H1 *(K-1a)*. An existing customer's same-day step is a draft that waits for approval (§F.2), not a send.

---

## L. Tests (these parts)

Carried from docs/76 §L. New test files: `test_price_hi.php`, `test_followup_same_day.php`,
`test_lead_contact.php`. How cases are driven, and the weakened copies, as docs/76 §L says.

**H — the "Hi"**
- **What counts as priced:**
  - a flyer-only priced turn is anchored on the flyer row;
  - a failed flyer, or one held by the cooldown, is anchored on the text row;
  - a payment number, an office number or a figure the customer typed is not priced;
  - a balance reply on the accounts number whose amount equals a plan price is not priced (H-02); nor a partly paid
    invoice's total, a credit balance, or a support reply quoting the customer's own service price (H-02a);
  - a priced text reply plus a photo and no flyer is anchored on the photo row and sends a "Hi" (H-01);
  - a `COLLEAGUE_LINE` turn is not priced; a reply the Part K floor let through is not priced (H-05).
- **The customer moves first:**
  - two inbound messages, the second answered without a price, send no "Hi";
  - a photo stored after the priced turn's inbound row, before the anchor or in the same second, sends no "Hi";
  - a reply on another number of the phone sends no "Hi";
  - a reaction to the priced reply during the wait → the "Hi" is sent, so the behaviour is pinned (R6-5);
  - **gate 4 (b)** *(review 7, RV7-1)*, with the ledger on: a view-once or disappearing reply during the wait, which
    leaves only an `in` seen mark and no row (`lib/ConversationService.php:1163-1199`, `evo_webhook.php:296-302`),
    gives `replied`, on this channel and on another channel of the phone. A mark before the priced turn's inbound row
    does not stop the "Hi"; a mark between that row and the anchor does, as a stored row does (RV8-H1). A weakened
    copy without clause (b) is caught by the first case, and one bounded by `anchor_at` by the between case.
- **Our side moves first:**
  - a quotation sent on the support number during the wait sends no "Hi";
  - a live quotation at send time sends no "Hi".
- **The timer:**
  - two priced turns in one worker run, in different buckets, are each sent within 15 seconds of their own `due_at`
    with no master pass;
  - `price_hi_minutes` = 30 with an early spawn is accepted;
  - a worker killed by a fatal while a sleeper is alive does not make the next `run_worker` skip.
- **Claims and limits:**
  - the first "Hi" is not refused by its own claim;
  - a spacing deferral is sent on a later pass, or ended by gate 2, and never becomes uncertain;
  - a stale claim from a pass that died before the send neither becomes uncertain nor blocks a later "Hi";
  - an uncertain "Hi" is never sent twice.
- **Every silence the owner named**, each gate alone, each with a weakened copy that removes only that gate:
  - gate 5: a colleague takes over in the Inbox during the wait, with no outbound row → `person`;
  - gate 6: the AI pause is running at send time → `paused`;
  - gate 6, timed *(review 3, R3-H3)*: a `human_active` chat whose `last_human_reply_at` is older than
    `wa_human_cooldown_minutes`, with no colleague activity after the anchor → the "Hi" is sent. A weakened copy that
    reads gate 6 as `state = human_active` alone is caught by this case;
  - gate 6b: the conversation is `needs_human` → `needs_human` (H-03);
  - gate 6c: the conversation is closed in the Inbox during the wait → `closed` (RH-1); one closed before the priced
    turn → `closed` too (R3-H2);
  - gate 7: an `ai.reply` or `ai.voice_ack` for the phone is pending, processing, or failed with attempts left → `busy`;
  - gate 9: the number becomes a staff or colleague number after the priced turn → `staff`; the number is put on the
    "assistant off" list → `no_ai`; the list cannot be read → the claim is released, never sent, with a weakened copy
    that treats a throw as "not listed" (H-07);
  - gates 10 and 11: the policy refuses the channel → `policy`; an owned-number hold → `held`;
  - gate 12: STOP recorded for the phone before the send, on this channel or another → `skipped: opted_out`, not
    `failed`;
  - gate 13: due outside Monday to Saturday, 08:00–20:00 → `window`;
  - gate 14: a second priced turn after a sent, uncertain or claimed "Hi" inside the O1 period → `once`; with O1b,
    another automated message already sent to the phone that day → `phone_today`; with O1c, the daily limit reached →
    `daily_cap`.
- **The daily limit (O1c):**
  - under (a), the handset's proactive rows plus its earlier "Hi" rows for the Kampala day reaching
    `wa_send_daily_cap` → `daily_cap`. "Hi"s alone, with no other sender that day, also reach it. A weakened copy that
    counts only `proactive = 1` rows (so a "Hi" never counts) is caught;
  - under (b), only the "Hi" rows count, against `price_hi_daily_cap`;
  - the count reads each row's Kampala `local_day`, never its UTC date: a row written between 00:00 and 03:00 Kampala
    time, which is still the previous UTC day, counts towards that Kampala day;
  - `WaSendBudget::claim()` and the other senders are unchanged.
- **The send's other outcomes** (H-09): refused by the policy → `skipped: policy`, no ledger row; suppressed by an
  opt-out → `skipped: opted_out`, no ledger row.
- **The text** (H-08): `set_config` refuses a `price_hi_text` with an escalation word; a stored one falls back to `Hi`;
  the default matches none.
- **Part E** (H-04): a Part E fixed reply during the wait → no "Hi".
- **Erasure** (H-11a, RH-2): a row erased before its due is never sent; the trigger refuses any change to
  `wa_price_hi.phone` except the erase;
  `sales_followup.php erase` blanks it and prints a count line with no number; another phone's row is unchanged.
- **Under production's settings** (HS-14): the H cases run with burst merge on and Part K on; a case that needs separate
  turns keeps an off copy. A merged burst writes one row on the newest event's inbound row; a carried older event
  writes nothing and leaves a pending row pending.
- **The ledger off:** with `wa_send_ledger` not `on`, the pass ends every due row `off` (gate 1) and sends nothing, and
  `price_hi_enabled` refuses to turn on. A weakened copy without the ledger check is caught.
- **Gate 1's other conditions** *(review 7, RV7-2)*: the switch turned off with a row pending ends it `off` with no
  send, and a weakened copy whose gate 1 ignores the switch is caught; `ai_enabled` off ends it `off`.
- **South Sudan** *(review 7, RV7-2)*: with `price_hi_enabled` set in its settings, no `wa_price_hi` row is written,
  `run_worker.php` spawns no `--wake`, and the reply is today's byte for byte. **No `wa_price_hi` statement is issued
  at all**, counted through the seam (§C.2) as WB25 counts the burst's (`tests/quote_followup/WB_burst.php:780-789`)
  *(review 8, RV8-H2; review 9, RV9-H2)*. Weakened copies without the Uganda gate on the write, and on the settle,
  are each caught: a settle that skips the gate changes no row on South Sudan, so only the count shows it.
- **The post-send block survives a failure here** *(RV8-H2, split by review 9, RV9-H1)*, each through the seam:
  - a priced turn carrying a LEAD, the write made to throw → the lead is captured and `crm.lead.sync` emitted;
  - an escalating turn, and a Part K turn, with a pending row present, the settle made to throw → the hand-over and
    the Part K alert still run.

  Weakened copies without the inner `try`, and with only the write inside it, are each caught (the second by the
  settle case).

**S — the same-day reminder**
- the one-a-day rule in record mode; and *(review 5, R5-S3)* the run deferring a second same-day evaluation for the
  phone, the sender refusing with the ledger off and in claim mode, and a weakened copy that counts from
  `wa_auto_sends` (written only while the ledger is on), caught by the ledger-off case;
- the schedule reaching `open()` and `recordSend()`;
- **the doctor:** with same-day on, the candidate window and the printed hours both use `followup_first_hours`; with it
  off, they print 24;
- step 2 at exactly send + 48 h on South Sudan and on Uganda with the switch off;
- **the "add" shape `[1 => N, 2 => 24, 3 => 72]`:**
  - after a punctual step-1 send, step 2 is due at exactly `last_customer_at` + 24 h, which is send + (24 − N);
  - after step 2, step 3 is due at exactly send + 48 h;
  - a weakened copy in which `dueAt` reads the constant must fail;
  - a weakened copy that applies the 24-hour step-2 floor under "add" must fail;
- **the "replace" shape `[1 => N, 2 => 72]`:** step 2 comes no earlier than 24 h after the step-1 send.
- **Part E** (S-02): a Part E fixed reply, then the same-day step → a draft that never sends itself, counted against
  the run limit.
- **The WAIT cap** (S-01) is asserted where `followup_run.php` sets the WAIT's due; a weakened copy in which the run's
  cap reads the constant schedule is caught (RS-2).
- **The same-day line in the evaluator's prompt** *(review 4, R4-S3)*:
  - Uganda, S on, the evaluation on the customer's Kampala day: the line is present, and it forbids naming the day;
  - the same follow-up evaluated on the next Kampala day: the line is absent;
  - S off on Uganda, and South Sudan: the prompt is 5.18.107's byte for byte;
  - the routes by which a draft leaves on a later day (the window hold, the §F.3 deferral, next-day approval): the
    draft sent is the one written, with no re-write;
  - weakened copies: the flag set without the Uganda gate (with no data directory, `StaffJobsGate` reads South
    Sudan, `tests/test_staff_jobs_gate.php:76-79`), and the line phrased as "the customer wrote today". Each is
    caught.

**N and L — name, email and leads**
- **The count:** what it includes and leaves out.
- **No question is asked when:**
  - `ai_lead_capture` is off;
  - `ai_qualification` is off;
  - override mode with custom text;
  - L is off and no lead exists;
  - on the support number with sales-on-all off.
- **When the question is asked:**
  - a Q-and-N turn defers it;
  - a guard-blocked turn, an escalated turn, and a turn whose builder refused at reply time each carry no question and
    leave `lead_ask_at` empty;
  - a may-have-been-sent reply counts as asked only when it carried the question;
  - a second number of the same phone is not asked again;
  - one worker run carries the "no question" line only on the turn N fires;
  - each case has a weakened copy that appends on the leaf alone.
- **Re-map cases (3 Dec):**
  - **the contract** (N-1): `lead_ask` alone travels; `quotation_offer` alone is byte for byte today's; both travel; a
    non-true `lead_ask` never travels. `tests/test_brain_context.php:92` and `:94` are re-pointed deliberately, because
    5.18.107 pins `turn` to one leaf;
  - **the merge in the worker** *(review 3, NL-Y6)*: Part Q on and the offer set, items 1–7b holding, and the model
    writes no `<<QUOTATION>>` → the prompt carries the "no question" line, and the reply ends with `lead_ask_text`. A
    weakened copy that keeps W:701's assignment after `lead_ask` is set is caught;
  - **Part E** (N-3): Part E on, a plugin-created lead, the services read failing, then (i) C5 shows a live service →
    the fixed reply, no lead, no `lead_ask_at`; (ii) **with Part U on**, C5 shows code 2 only → `customer` kept, no
    `lead_ask`; (ii′) **with Part U off**, the same → `customer` dropped by exit (b), as 5.18.107's failed read gives
    (NL-R9); and a case where the strict check fails with Part U's recompute active (NL-R8);
  - **item 3** (N-4): `captureContact()` made to throw → no question, `lead_ask_at` empty;
  - **item 10** (NL-X2): the counted message carries both name and email → no question, `lead_ask_at` empty; a weakened
    copy that ignores `$ai['lead']` is caught;
  - **the closed lead** (NL-R2): a closed AI lead linked to the conversation, then Parts N and L on → the answer lands
    on the open lead and its marker clears; South Sudan's `capture()` unchanged; on Uganda with both switches off,
    5.18.107's outcome: the LEAD enriches the closed lead, and a weakened copy without the switch gate is caught
    (NL-Y10); **a won lead** linked to the conversation, no open lead, Part N alone on, a qualified LEAD → a new open
    lead, through the floor (NL-Z9);
  - **item 7b** (N-5, NL-R1): a colleague's reply earlier in the conversation → no question, no number-only lead; also a
    handset "Team" row and a seen mark **before** the first inbound row; an "out" seen mark written **before the
    conversation row exists**; weakened copies that drop the item, that start from the first inbound row, or that start
    from `created_at`, are caught (NL-X1);
  - **item 7** (N-7): Part K's `unknown` → no question;
  - **item 8** (N-8): a weakened copy that ignores `quotation_placed` is caught;
  - **the external brain** (N-9): `shopbot_ai_url` set → no question;
  - **the answer turn with Part Q on** (N-6, NL-R3): `quotation_offer` set, v10's settings text appended in append
    mode, the customer asks for an emailed quotation → the hand-over, not the code-built quotation; with
    `lead_ask_enabled` off → 5.18.107's Part Q prompt byte for byte; the website chat's prompt byte for byte with
    `lead_ask_enabled` on and off, given the same settings text (NL-X8). Under O16 (b), v11's website-only addition
    appears on the website chat alone (NL-Y8);
  - **the count under burst merge** (N-10): N rows in one burst → one reply, which may carry the question.
- **Re-map cases for L (3 Dec):**
  - **L-4**: a converted client (`isLead` false, `clientType` 1) is not dropped by exit (b); a weakened copy that reads
    `is_lead` is caught; **in a full outage** (the identity from the index row, `is_lead` 1, both uCRM reads failing)
    `customer` is dropped and the link is `ai_identified_lead`, outside `TRUSTED_LINKS` *(review 3, NL-Y2)*; and the
    same outage with the index row at `is_lead` 0 (a converted plugin client) keeps `customer` and links
    `ai_identified`. A weakened copy that reads only `_raw.isLead` finds no flag there, counts it as a lead, and is
    caught by this second case; the first is its positive control *(review 4, NL-Z5)*;
  - **L-5**: a lead `capture()` created with the phone as its name is renamed by a later LEAD name, on Uganda with
    `lead_contact_enabled` off too; on South Sudan it is not; a weakened copy without the Uganda gate is caught
    (NL-R15);
  - **L-2**: the reply worker sees `no_match` during an outage, then the sync finds a client with a live service →
    linked, flagged `existing_customer`, no Lead source, and no name or email PATCH;
  - **L-2, the other branches** *(review 3, NL-Y5)*: `CustomerIdentity::same` fails → not linked, flagged
    `phone_mismatch`; the services read fails → not linked, the sync returns `failed` and retries on its next pass.
    Each has a weakened copy that links anyway;
  - **an `existing_customer` lead later** *(review 3, NL-Y11)*: a later LEAD with a name and an email, then a later
    sync → no name or email write to that client, and the flag stays `existing_customer`. A weakened copy in which
    item 7's O5 branch runs is caught;
  - **L-1**: a number-only lead synced, the next turn → the conversation's content level stays `enquiry` (under O14's
    recommendation); a quotation sent while linked `ai_identified_lead`, then a cashbook payment by that client → the
    chase stops (NL-R4);
  - **a name equal to the phone** *(review 5, NL-5-1)*: a plugin-provenance client still named by its phone writes to
    the support number and to the accounts number → the CUSTOMER block's Name is unknown, the rest of `customer`
    kept; an account-level follow-up for a converted such client gets no name; South Sudan unchanged; a weakened
    copy without the Uganda gate is caught;
    *(review 6)* the same converted client on a sales line → "Name: unknown", not a blank name, and a case where
    `build()` gets an empty name (NL-6-2);
  - **"Customer" in uCRM** *(O17)*: on Uganda with `lead_contact_enabled` on, the sync creates a number-only lead's
    client, and a `capture()` lead's with no name, as `firstName` "Customer", an empty `lastName`, the contact named
    "Customer" and the phone on it; a named lead as today. With `lead_contact_enabled` off, a number-only lead created
    while it was on and synced after → still "Customer"; a weakened copy that gates the naming on the switch is
    caught (NL-9-2). With `lead_contact_enabled` set in South Sudan's settings, a nameless lead is still named by its
    phone, byte for byte today's, and a weakened copy without the Uganda gate is caught there (NL-8-6, NL-9-4). Then a `quote.add` for that client → "Dear Customer" on WhatsApp and in the e-mail's greeting
    line, with `webhook.php`'s quote path unchanged. Item 6: a later real name replaces "Customer"; a client a person
    renamed in uCRM is not overwritten; a weakened copy that patches whatever the name is caught. The plugin's lead
    quotation for a number-only lead → "To: Valued Customer"; a lead with a real name keeps it, and so does one with a
    real name and a phone of fewer than 9 digits, which `sendLeadQuote` still sends to (`lib/QuotationService.php:157`,
    `:221-231`); a weakened copy that drops the non-empty check is caught by that case (NL-7-3, NL-9-3);
  - **a create whose answer was lost** *(review 5, NL-5-3)*: the POST times out but uCRM keeps the client → the next
    pass links it with provenance, and exit (b) and O14 hold; a weakened copy that ignores
    `crm_create_attempted_at` is caught. The POST is lost, then a LEAD name is merged before the next successful pass →
    still linked with provenance; a weakened copy that compares with `splitName` of the lead at that pass is caught
    (NL-6-3);
  - **L-3**: a merge between a cron's load and its save survives, on Uganda, for both crons and the Leads page's
    rota. On South Sudan both crons and the rota keep today's whole-table `save`, so the same merge is undone as today;
    weakened copies without the Uganda gate, one for the crons and one for the rota, are each caught *(review 3,
    NL-Y5; review 4, NL-Z7)*.
- **The answer turn:** under O12 (a), the lead is captured with the email, `needs_human` is set and one alert is sent;
  under O12 (b), the neutral wording.
- **A synced lead on the accounts number** with sales-on-all on: the prompt never holds both "not identified" and an
  ACCOUNT block.
- **Leads and uCRM:**
  - a synced lead stays a prospect, while a KYC-created lead keeps the posture;
  - a linked (not created) client receiving a late email takes the O5 path;
  - a number-only lead on a salesperson's number is assigned and protected; on a central number it stays unassigned
    until the marker clears;
  - **the Leads page's rota** *(review 3, NL-Y9)*: the page opened while a number-only lead on a central number is
    open → it is on nobody's daily list; after the marker clears, the next opening assigns it;
  - **the instant drip and smart-distribute** *(review 4, NL-Z6)*: an agent marks a lead won with a number-only lead
    in the pool → it is not handed out; an admin's smart-distribute → it stays unassigned;
  - **no welcome for the plugin's own lead** *(review 3, NL-Y1)*: the sync creates a number-only lead's client, and
    uCRM's `client.add` arrives before the write-back → no customer message and no mailbox reservation. A client a
    person creates in uCRM as a lead, with no mark, still gets the welcome. *(Review 4.)* The handler runs on its own
    connection while the POST is outstanding, because an in-process test on the same PDO would see an uncommitted
    mark (NL-Z1). The same event delivered twice after the skip, on Uganda, with a uuid and `identity_enabled` on →
    no welcome and no mailbox reservation; only the reservation tells a consumed mark apart, since the event key stops
    the welcome either way (NL-Z2, NL-5-5). A KYC credit-sale client for a marked phone → today's welcome and its
    mailbox (NL-5-2). A KYC client with no application yet, its `KYCNEW` mark made to fail and a username set, for a
    marked phone → today's welcome and its mailbox; it is the race `markSignup`'s carrying on leaves, where only the
    username tells the two apart (NL-6-5). The mark's write made to throw → no POST, no client, no welcome (NL-5-4). A create that fails, then
    succeeds more than 24 hours later → no welcome; `sf_erase` removes the phone's mark (NL-Z3). An e-mail draft's
    prompt gets no website-only addition under O16 (b) (NL-Z8). Weakened copies are each caught: without the skip;
    with a skip on `isLead` alone; with the mark written inside the `withLock` callback; with the mark consumed;
    with `dedupMark` as its writer; and without the username check (NL-6-5);
  - an old lead after switch-on is not synced;
  - an explicit organization that is not listed is refused.
- **The number-only lead's fields:**
  - a number-only lead, then a LEAD with a requirement: the stored requirement is the model's, and the marker clears;
  - a number-only lead, then a LEAD with only a location: the marker stays, and no alert goes;
  - a weakened copy that seeds a placeholder requirement fails the first case.
- **The alert clock:**
  - a number-only lead on a salesperson's number gets its name hours later. Three runs of `cron_lead_alerts`, at the
    clear time, then 45 and 60 minutes later, give the agent's alert, then the warning, then the escalation;
  - a number-only lead on a central number clears, and the drip assigns it hours later; and a lead whose marker cleared
    is later reassigned by the 72-hour stale rule. In both, the runs are timed from the assignment or reassignment:
    - at it: the agent's alert;
    - 5 minutes later: nothing (no warning, no escalation);
    - 45 minutes after: the warning;
    - 60 minutes after: the escalation;
  - a weakened copy that keeps the creation-time clock is caught; one that reads `alertable_at` ahead of a later
    `assigned_at` is caught at the 5-minute run, where it escalates.
- **L switched off:** with L on, a number-only lead is created on a salesperson's number and another on a central
  number; then L goes off.
  - runs of `cron_leads` and `cron_lead_alerts` give no drip and no alert; the Leads page opened, a lead marked won
    (instant drip, with `lead_auto_assign_enabled` on) and smart-distribute run each leave the number-only lead
    unassigned and off the daily list *(review 5, NL-5-7)*;
  - a LEAD with a requirement, or a name alone, then clears the marker and writes `alertable_at`;
  - the sequence that follows is the agent's alert, nothing at +5 minutes, the warning at +45 and the escalation at +60,
    timed from the clear or from the later drip assignment;
  - a weakened copy that gates the skip on the switch is caught at the +5-minute run, by the escalation; and one per
    assigner (the rota, the instant drip, smart-distribute) that gates its skip on the switch is each caught.
- **The sync cutoff:**
  - off → on writes the stamp, and a re-save keeps it;
  - a missing stamp on Uganda gives `skipped`, and nothing goes to uCRM;
  - a lead with no `created_at_utc`, or an unreadable one, gives `skipped` (`lead creation time not recorded`);
  - the worker on UTC, the install on Africa/Kampala, and a lead created seconds after the stamp: synced, both when the
    sync runs in the same process and when it runs under the Kampala zone. A weakened copy that converts `created_at`
    from the install's zone is caught;
  - South Sudan is unchanged.
- **Which switch:** J8 under `ug_off` and `ug_off_word`, given the stamp and with `lead_contact_enabled` off, is still
  ce7ac388's byte for byte (no `crm_created_by_plugin`, no `GET custom-attributes`, no flag). A §D case with
  `lead_contact_enabled` on: provenance is written, Lead source is PATCHed when the fake serves `leadSource`, and a
  missing attribute sets the flag.

**Deliberate re-points for these parts**, each with its reason written in the test (carried from docs/76 §L, revised by
the re-map of 3 Dec):
- `tests/test_bank_store.php:289-290`: 093 becomes the last migration, as 5.18.107 re-pointed it for 092 *(T-A)*;
- `tests/test_wa_send_budget.php` HK07 (`:824-851`): the "Hi"'s send site in `cron/price_hi.php` joins the `$classes`
  map, classed as sent then recorded as `other`. Its variable keeps the name `$evo`, so the inventory sees it *(T-B)*;
- `tests/test_brain_context.php:92` and `:94`: the `turn` contract's second leaf (N-1);
- `tests/test_quote_summary.php`'s M control (`:511-524`) *(review 8, NL-8-1)*. It plants one character into the raw
  `webhook.php`, reads it through `r105_revert_file` against `994d660` only (`:520`), and asserts exactly one unmarked
  hunk (`:523`). Item 11's skip adds a 5.18.108 hunk to `webhook.php`, so the count becomes two; the skip also sits
  within 31 lines of the 5.18.105 marker at `:954`, so `r105_planted_outside` (`:518`) refuses the copy. The control
  is re-pointed to plant into the r108-less `webhook.php`, or to put the planted copy written into `$ctlM` through
  5.18.108's revert against `771a3c1` before `r105_planted_outside` (`:518`), so that both `:518` and `:520` read the
  reverted copy *(review 9, NL-9-5)*, with an `R108_DECLARED` entry. Item 12 no longer touches
  `webhook.php`'s quote path (O17);
- `tests/test_plan_fence.php` (`:116-162`) *(review 5, R5-H1)*: its sweep fails any `cron/`, `workers/` or `lib/` file
  that calls `sendText(` without an entry in its ledger. `cron/price_hi.php` gains `'price_hi.php' => 'fixed'`, with
  its reason in the test: the text is the operator's `price_hi_text`, which `set_config` validates, and it carries no
  model output, so the plan fence does not apply, as for `VoiceAck.php` and `Handover.php`.
  **The entry stands outside the array**, as `$ledger['price_hi.php'] = 'fixed';` after the closing `];` and its
  comment (`:147-150`), before `$found = [];` *(review 6, R6-1)*. QN10 (`tests/quote_followup/mutants_N.php:42-60`)
  deletes `:131-146` and is judged through `r105_less`, which sits on `r107_less` and so on `r108_less`. An entry
  inside the array would either fall in the 30 lines above that deletion or merge with it into one hunk; either way
  `r108_less` would put the deleted lines back, and QN10 would no longer be caught;
- `tests/test_master_104.php`, for the new job *(review 5, R5-H2)*: D01 (the OFF (switch) list and the count line)
  and, if the job has no `flag`, section B's dark-dispatch comparison. `tests/test_cron_keepalive_order.php` and
  `tests/wa_offers/I_job.php` I03 are **unchanged**, since the job stands before `notify_retry` (§C.3);
- `tests/test_staff_whatsapp.php:231`: the weakened copy "the scan following up a conversation filed staff" is
  anchored on `cron/followup_scan.php:149`, which Part S changes to pass the schedule. It is re-anchored on the new
  call with the same weakening: `false` in place of `$colleagues !== null`, the schedule argument kept, so the copy
  weakens the colleague exclusion and still runs *(review 2, RS-1; review 5, R5-S1)*. Dropping the argument instead
  would move the schedule array into the `bool` slot, and under `strict_types` the scan would die with a TypeError: a
  crash, not a caught weakening. The schedule parameter of `isFollowable`, `dueAt`, `nextDueAfterSend`, `recordSend`
  and `open()` is **optional, with today's schedule as its default** *(review 4, R4-S4)*, and **last**: `open()`'s
  third (after `$ctx`), `isFollowable`'s fifth (after `$colleaguesExcluded`), `recordSend`'s seventh (after `$chase`)
  *(review 5, R5-S2)*. So the existing callers keep their meaning unchanged:
  - `test_followup_policy.php`;
  - `test_followup_lifecycle.php`: `isFollowable` (`:75`, `:213`), `dueAt` and `open()` (`:76-243`), `recordSend` with
    five arguments (`:107`, `:114`);
  - `test_followup_cadence.php`: `nextDueAfterSend` with three, nine calls;
  - `open()` with one argument: `tests/test_staff_whatsapp.php:168`, `:185`; `test_pilot_safety.php:226`, `:232`;
    `test_sales_numbers.php:752`, `:760`; `test_sales_pilot.php:219`; `test_multi_number_routing.php:399`; and the
    `tests/quote_followup` sections; with two, `tests/quote_followup/U_unjam.php:61`;
  - `isFollowable` with four: `tests/test_staff_whatsapp.php:199`; with three: `:201` *(review 6, R6-3)*;
- `tests/quote_followup/mutants_KR.php` KRM6 (`:27-32`): its second edit anchors on guardReply's final
  `return $this->quotedTurn(…)` (W:1004), which Part H's priced flag rewrites (§C.1). It is re-anchored on the new final
  lines with the same weakening: Part K moved before the code-appended blocks, the final call removed, the flag kept
  *(review 3, R3-H1)*. **Its second edit spans the new `$ai = $this->quotedTurn(…);` line and the flag line after it.**
  Edit 1 inserts that same line before the fence, and the copy applies edits in order, each anchor exactly once
  (`tests/quote_followup/_lib.php:244-252`), so the line alone would be found twice *(review 4, R4-H3)*;
- `test_ucrm_lead_sync.php`: **no re-point** *(review 3, NL-Y3)*. It runs as South Sudan (no tenant key, `:74`), so
  neither §3's single GPS PATCH nor §5 (`known_phone`) changes: Lead source (item 5) needs provenance, which needs
  `lead_contact_enabled`, and item 3b is Uganda-only under it. Items 3b and 5 get new Uganda cases with
  `lead_contact_enabled` on instead *(review 2, NL-X4)*;
- **the sync cutoff's re-points.** Each existing case that switches the sync on with no stamp **on a Uganda tenant**
  (`TenantProfile::current`) is given a stamp, with the reason written in the test:
  - `test_quote_company.php` §D, its Uganda cases (`qc_book('uganda')`), so that the `quote_org_missing` cases still
    reach their own reason. Its seeded lead (`:1239`) also gets a `created_at_utc` later than the stamp;
  - `tests/fixtures/quote_company_journey.php` J8, scenarios `ug_off` and `ug_off_word`. The stamp, and a
    `created_at_utc` on the seeded lead (`:598`), are given on both trees that §S compares byte for byte (ce7ac388's
    ignores both), so their `leads` tables stay equal and, with `lead_contact_enabled` off (§H), the comparison still
    holds;
  - `test_multi_number_routing.php` check 20 (two clients created, both leads linked). Its leads are created by the real
    worker, which writes `created_at_utc`, so only a stamp from before that run is needed, whatever zone
    `mn_open_zone` picks.

  The cases that run as South Sudan need no stamp: `test_ucrm_lead_sync.php` (no tenant key),
  `test_event_processor_protected.php`, `test_lead_path_batch0.php` and `test_lead_switches.php`. Of these, only
  `test_event_processor_protected.php` changes, and that change is 5.18.107's, for Part X (docs/76 §L).
- `tools/cron_status.php` (a tool, not a test) shows the new job; `test_master_104`'s change is the R5-H2 entry above,
  and its order checks are unchanged *(review 6, R6-2)*;
- the cadence tests: **no re-point**; they keep their meaning (R5-S2), and Part S adds new Uganda cadence cases (§L S)
  *(review 6, R6-2)*;
- **the 5.18.108 release layer** *(review 4, R4-HS1)*. 5.18.107's boundary tests judge the working tree directly:
  - `tests/fixtures/r107_revert.php:186-193` holds `R107_HELD` byte for byte, among them `lib/FollowUpPolicy.php`,
    `lib/FollowUpService.php`, `lib/AlertService.php`, `cron/master.php`, `cron/followup_run.php` and `migrations/`;
  - FX XB01–XB05 (`tests/quote_followup/FX_defects.php:413-533`) compare the tree with the declared set;
  - `QF_HELD` (`tests/quote_followup/declared.php:165-190`) holds `run_worker.php`, `tools/set_config.php`,
    `lib/FollowUpPolicy.php` and `cron/followup_run.php`;
  - I3 (`tests/test_quote_company.php:1812-1816`) and H06 (`tests/voice_ack/H_static.php:120-124`) judge through
    `r107_less` / `r107_file`.

  Every part of 5.18.108 changes some of these, Parts E, V and U included. So, as docs/76 §I rule 6 and its §L
  "Also" line did for 5.18.107:
  - `tests/fixtures/r108_revert.php` with `R108_DECLARED`, `R108_HELD` and `R108_SETTINGS`, and a
    `5.18.108 (root docs/77 §…)` marker on every new hunk in any file an older boundary judges;
  - `r107_less()` built on `r108_less()` of the judged root, so 5.18.107's boundary keeps judging its own tree;
  - FX XB01–XB05, and every other check that judges the root directly, re-pointed to the r108-less root;
  - 5.18.108's own boundary section, the version pins, `manifest.json` and `SAFETY.md`;
  - **an `r108_outside` check** *(review 5, R5-HS1)*, as `r107_outside` is (`tests/quote_followup/_lib.php:271-276`):
    every weakened copy a layered boundary judges (XBM1–7, UB1–7, QN8) plants its line outside every 5.18.108
    marker's 30-line window. **Copies that delete lines** (QN10 and its like) are covered too: no 5.18.108 hunk merges
    with the deleted span or carries a marker in the 30 lines above it *(review 6, R6-1)*. UB6 already sits at the 31-line minimum below 5.18.107's marker in
    `cron/followup_send.php` (marker `:177`, plant `:208`), a file Part S changes: a 5.18.108 marker anywhere in
    `:178-207` would make `r108_less` put UB6's planted line back silently, and U24 would stop catching it. So
    §F.3's hunk in `cron/followup_send.php` is placed at or below the window check (`:227`).

  **Part H's final-return rewrite (W:1004) sits 3 lines below 5.18.107's marker (W:1001)**, inside the 30 lines by
  which `r107_hunks` attributes a hunk to 5.18.107 (`tests/fixtures/r107_revert.php:245-265`). Its own 5.18.108
  marker therefore stands in its added lines.

---

## M. Build order (these parts)

The steps for H, N/L and S from docs/76 §M as it stood on 21 Nov, renumbered M1–M3 here (M0 is Part E's, §Y.13); 5.18.107's own steps are
docs/76 §M steps 1–5.

- **Throughout, every part (E, V and U included):** the 5.18.108 release layer (§L, R4-HS1), built with the first
  part and extended by each one after it.
- **M0 — E:** §Y.13 — no migration; it needs N-E1 (§Y.9) read first.
- **M0b — V and U:** §Z — no migration; after M0, because both use `ExistingCustomer::LIVE_STATUSES` and Part U uses
  `DishNetTools::liveServices`.
- **M1 — H:** migration 093, the record, the sleepers and the job, the gates, the send.
- **M2 — N and L:** the column (093), the count, the predicates, the question, the number-only lead, the provenance, the
   uCRM paths, the sync cutoff. Also: the `turn` contract's second leaf (N-1); exit (b) on the standing, after M0b
   (M-1); the two lead crons' writes and the Leads page's rota save moved into `withLock` (L-3, NL-Y9); no welcome for the
   plugin's own lead clients, its mark written outside `withLock` (§H item 11, NL-Y1, NL-Z1–NL-Z3); the v11 settings-text script and its separate
   restore (N-2).
- **M3 — S:** the schedule function and its readers. Last, because it waits on decision O3.

---

## N. Production values to read before the build (these parts)

**Part E's values are in §Y.9 (N-E1–N-E4). N-E1 blocks M0: `LIVE_STATUSES` is pinned from it.**

**How they are read (5 Dec):** the same read-only command as Part E's, `scripts/part-e-readings.sh`, sections N-HL1–N-HL13.
Counts, codes, dates and setting values only; a phone, URL or secret key as set or absent; the custom text as its length
and sha256; every uCRM request a GET on five named paths; crontab lines as schedule fields only. Where a reading can only
approximate what this list asks (the "priced" replies, the quiet spells), the output says which way it errs.

From docs/76 §N, the values only these parts need; read again when 5.18.108 is designed:

- **Leads:** `ai_lead_capture`, `ai_qualification`, `ucrm_lead_organization_id`, `lead_alert_enabled`,
  `lead_auto_assign_enabled`, `lead_drip_size`, `lead_assignee_ids`, and the number of active sales agents.
- **Follow-ups:** `followup_daily_cap`, `followup_run_limit`, `followup_auto_send`, `followup_enabled`; and for the
  "Hi", `wa_send_daily_cap`, `wa_send_hourly_cap`. **Read on 3 Dec** (§Y.9): `wa_send_ledger` on,
  `wa_human_cooldown_minutes` 5, `wa_send_gap_min_s` absent (60 s).
- **Added by the re-map (3 Dec):** `quote_chase_enabled`, `offers_test_enabled`, `offers_live_enabled` (whether
  enquiries claim, H-10); `wa_followups_on_owned_numbers` (HS-12); `connection_quote_enabled`, `ai_hardware_expert`,
  `wa_flyer_cooldown_hours` (whether §C.1's Quotation and Flyer clauses fire, H-15).
- **The server:** whether a per-minute crontab runs master.
- **uCRM:** the organizations; the client attribute with key `leadSource` (its id, expected 8).
- **Volumes:** conversations per day reaching 4 inbound messages; replies per day that §C.1 would call priced, by line
  role (with `ai_sales_on_all_numbers`, H-02).
- **For O3's daily limit** *(review 6, R6-4)*: per line, per Kampala day over 30 days, the conversations whose customer
  went quiet for at least 3 hours (the follow-ups the scan would open), and the enquiry follow-ups opened and sent
  today. The cap counts per channel per day (`cron/followup_run.php`, `sentTodayOn`), so §K H3's value is read off
  this. Counts only.
- **Added for N and L by the re-map (3 Dec, counts and settings only):** the saved settings text's sha256 (it must be
  v10, `fb5bf654…bc2f`, before v11 runs); `shopbot_ai_url`; `lead_call_deadline_minutes` and `lead_supervisor_phone`
  (the alert-clock cases assume 60); and how many open leads have a name equal to their phone (L-5). **Added by review
  9:** whether `ai_crm_lead_sync` is on, or was ever on (`ai_crm_actions.json`'s `crm_sync_created` rows), and how
  many uCRM clients the plugin's sync created whose name equals their phone (§H item 12, NL-9-6).
- **Added by review 3 (3 Dec, counts and settings only):** conversations whose `status` is not `active`, by line role
  (gate 6c, R3-H2); whether uCRM posts `client.add` to the plugin, and how many welcomes the handler sent, from the
  plugin's webhook log over 30 days; and `identity_enabled` (§H item 11, NL-Y1; NL-Z4 decides whether the reservation
  on conversion is needed). **Added by review 4:** whether `wa_bot_enabled` or `wa_auto_reply_enabled` is set, and
  whether `cron_wa_bot.php` is in the server's crontab (gate 6c's second writer, R4-H2).
- **Shared with docs/76 §N, read again with this list:** `bot_instructions_mode` and whether `bot_custom_instructions`
  is empty (Part N's gate 1, §G.2, and step H2), and `ai_sales_on_all_numbers` (gate 1's "the number sells").

---

## O. Decisions for the owner (these parts; answered 3 Dec)

Carried from docs/76 §O.

**Answered 3 Dec** (asked in the conversation, with every recommendation shown; the owner took them all):
- **O1** — at most once per conversation, **ever**;
- **O1b** — **no**: the "Hi" is sent even when another automated message went that day;
- **O1c** — **(a)**: the "Hi" counts towards the ledger's daily limit per number (`wa_send_daily_cap`);
- **O2** — **the reminders' hours**, Monday to Saturday 08:00–20:00; outside them it is skipped;
- **O3** — **replace**, after **3 hours**; the new daily limit per number is set from the volume reading in §N ("For
  O3's daily limit"), so
  that number is still to be filled in from the reading;
- **O4** — **(b)**;
- **O5** — only when that client has **no email at all**; otherwise the lead is flagged for staff;
- **O6** — **the quoting organization**, the 5.18.99 rule;
- **O8** — **only leads created after the switch-on**;
- **O9** — **4**;
- **O12** — **(a)**;
- **O14** — **yes**: link it as `ai_identified_lead`;
- **O16** — **(b)**: the website keeps asking;
- **O17** — **"Customer"** *(asked on its own, 3 Dec, after review 8)*: a number-only lead's uCRM client is called
  "Customer" until a real name arrives, with the number on its contact (§H item 12).

The table keeps each question and its recommendation as they were asked.

**Added on 26 Nov (docs/76 §O, O15): plans that are not internet plans.** The live catalogue (docs/76 §N.1) has two
active service plans that are not internet plans: "ICT Consultancy Services" and "Monthly AI ShopBot Hosting & API Usage
Charges". `DishNetTools::getProducts()` keeps every active plan, so the assistant may offer them as connection plans.
The owner chose to **hide them from the assistant**, keeping them active in uCRM for billing. To be designed in this
release: which plans the assistant offers (for example only those `PublicPriceFeed` or `catalogue.json` names as
internet plans), Uganda only, with the website chat and the quotation builder reading the same list.

| | Question | Recommended |
|---|---|---|
| **O1** | "Hi" at most once per conversation. As recorded this means **ever**, since a conversation is one row per number and channel. Or **once a day**? | the recorded choice, **ever**, unless a returning customer should get another "Hi" on another day |
| **O1b** | Should the "Hi" be skipped when another automated message (reminder, quote chase step, offer, enquiry follow-up) already went to the customer that day? Whatever you choose, a "Hi" never stops a later reminder, chase step or offer that day. | **no**: the "Hi" follows a live chat within minutes, and it stays bound by spacing |
| **O1c** | Should the "Hi" have a daily limit per WhatsApp number? Without one, it is bounded only by the hours (O2), spacing (about one a minute, so about 60 an hour per number) and O1. The hourly cap holds a "Hi" only when other automatic messages have already filled the hour: every proactive message, claimed or only recorded (quote chase steps, offers, follow-ups, payment reminders, win-back, briefs, the staff list); "Hi"s never count towards it. The options: (a) the sending ledger's daily limit per number (`wa_send_daily_cap`, default 60 a day), shared with all of those, the "Hi"s counting towards it; (b) a separate daily limit for the "Hi" alone; (c) no daily limit. Today's enquiry reminders do not use (a): their limit is 3 per number per day (`followup_daily_cap`), which would allow only about three "Hi"s a day. | **(a)**: the ledger already spaces the "Hi"; its daily limit adds the only count that includes the "Hi"s |
| **O2** | "Hi" hours | **the reminders' hours**, Monday to Saturday 08:00–20:00 (as recorded). Outside them it is skipped, not kept for the morning. |
| **O3** | Same-day reminder: **replace** the 24-hour reminder (same day + 3 days, two reminders) or **add** one (same day + next day + 3 days, three)? After how many hours? The new daily limit per number (today 3)? | replace; after 3 hours; a daily limit set from the volume in §N |
| **O4** | A number-only lead: (a) assigned like any lead, with the agent's alert, the warning and the supervisor escalation; (b) in Sales → Leads with no alerts until a name or a requirement arrives (assigned at once only on a salesperson's own number, as today); (c) only in uCRM | **(b)** |
| **O5** | A late email for a client already in uCRM, matched by phone | only if that client has no email at all; otherwise flag it for staff |
| **O6** | Which uCRM organization do leads go to? Today, with no setting, they go to the quoting organization (company 1, the 5.18.99 rule). Keep that, or name another? | keep the quoting organization unless you say otherwise |
| **O8** | Leads captured before the uCRM sync is switched on: send them? | no: only leads created after the switch-on (enforced by a recorded time) |
| **O9** | Ask for name and email after how many customer messages? With burst merge on (production), several messages can arrive in one burst and get one reply, so the question can come on the first reply | 4 |
| **O12** | The name-and-email question. (a) "So we can send you a written quotation, may I have your full name and email address?": when the customer answers, the assistant hands the chat to the salesperson to send a quotation (alert, chat marked as needing a reply, no automatic follow-ups after it). (b) "So our team can follow up with you, …": the hand-over is less likely, but can still happen. With Part Q on, the customer may already hold the code-built quotation in chat (§G.3.5) | **(a)**: it is what you asked the question for ("so we can send them quotation") |
| **O14** | *(re-map, 3 Dec, L-1)* A lead the plugin synced to uCRM (still a lead there): keep sending its enquiry follow-ups automatically, Part S's same-day reminder included? Today's linking would mark it as an account and stop them | **Yes**: link it as `ai_identified_lead`, outside the trusted methods, so it stays at the enquiry level. It has no account data. The quote chase still recognises the client, so a payment stops the chase as today |
| **O16** | *(review 3, NL-Y8)* The website chat uses the same assistant text as WhatsApp. Taking the "ask for name and email" paragraph out for WhatsApp (where Part N then asks once, in code) also stops the website chat asking visitors for them, and nothing asks there instead. (a) Accept that. (b) Keep the website asking: the paragraph moves, word for word, into a website-only addition. E-mail reply drafts lose the paragraph under both choices (NL-Z8) | **(b)**: the website keeps asking as it does today |
| **O17** | *(review 8, 3 Dec)* What a lead who gave only their number is called in uCRM until a real name arrives: "Customer", or their phone number. Many messages, and uCRM's own quotation document, greet by the uCRM name | **"Customer"**: every one of them then says "Dear Customer", with no change to those senders |

---

## P. Known limits (these parts)

Carried from docs/76 §P.

- **The timer.** The "Hi" arrives 4 minutes, plus at most 15 seconds, after the reply while its sleeper survives.
  Otherwise it arrives at master's next cycle, about 5 minutes later, or never if that is past the lateness limit.
- **An uncertain "Hi"** has no message id, so its echo cannot be claimed. If it was delivered:
  - it is stored as "Team";
  - it pauses the AI for the cooldown;
  - through F-3, it keeps the ladder off that conversation.

  The pass counts these in its log line (docs/73 §H.4.21).
- **An existing customer answered by the assistant** (H-04, H-04a) can get a "Hi": during a uCRM outage, when Part E's
  claim cannot be written, on a `human_active` chat (never marked), or where only another conversation of the phone
  carries Part E's mark.
- **A chat ever closed in the Inbox** never gets a "Hi" (gate 6c is untimed and nothing reopens a chat), although the
  assistant still answers and prices there *(review 3, R3-H2)*. An enquiry follow-up already open on it goes on, as
  today; none is opened after the close (R4-H1).
- **The ledger race** (H-15): the "Hi" is recorded only after its send, and a record row cannot be in flight, so another
  claimer on the same handset can claim while a slow "Hi" send is in progress.
- **A reaction is not an answer** *(review 6, R6-5)*. A WhatsApp reaction to the priced reply (a thumbs-up on the
  price list) stores no row (`lib/ConversationService.php:1163-1199`), writes no seen mark (`lib/WaSeenMarks.php:25-37`,
  `evo_webhook.php:299-302`) and queues nothing (`:486-491`), so no gate sees it and the "Hi" still goes 4 minutes
  later. This matches the owner's rule, "if the customer does not answer".
- **The text-only classifier.** What the flyer image shows is never read. A reply that only refers back to an earlier
  flyer, with no amount, is not priced.
- **A same-day reminder for a message after 17:00** goes out the next morning.
- **Parts N and L** *(re-map, 3 Dec)*:
  - `UcrmLeadSync::findByPhone` still matches on the last 9 digits; `CustomerIdentity::same` now guards the link and
    the email write (L-2), but a missed existing customer is only flagged, not routed to Part E;
  - under burst merge the question can come on the first reply (N-10);
  - until M2 lands, the two lead crons and the Leads page's rota can undo a merge (L-3). After it, other request-time
    writers that load and save the whole leads table still can, between their load and their save: the lead actions
    in `includes/post/post_leads.php` (among them `:268`→`:284`, `:291`→`:324`, `:541`→`:678`),
    `lib/QuotationService.php:237-249`, `includes/api/api_leads.php` and `api/index.php`; also the leave-cover
    reassignment (`includes/post/post_sync.php:1420`→`:1439`), the CSV lead import (`includes/post/post_admin.php:468`→
    `:537`) and the WhatsApp lead recovery (`lib/LeadRecoveryService.php:462`→`:532`). Such a save can also undo the
    sync's create write-back, `crm_created_by_plugin` included. Each window is one request long; M2 does not move
    them *(review 4, NL-Z7; review 5, NL-5-6)*;
  - a number-only lead appears in uCRM as "Customer" until a real name arrives, whatever `lead_contact_enabled` says;
    staff find it by its phone contact or from the plugin's Leads page (§H item 12, O17, NL-9-2);
  - with `identity_enabled` on, a plugin-created lead that later becomes a customer gets no DishNet mailbox
    automatically, unless the reservation on conversion is built (§H item 11, NL-Z4);
  - South Sudan's `client.add` handler still welcomes every client its sync creates, leads included, while its sync
    is on (§H item 11, NL-Y1);
  - under O16 (a), the website chat no longer asks for a name or an email once v11 is saved (NL-Y8); under either
    choice, e-mail reply drafts no longer carry that paragraph (NL-Z8);
  - turning `lead_ask_enabled` off alone leaves v11 saved, so nobody is asked for a name or email until the
    v10-restore runs (NL-R7).
- **The same-day reminder reaches only chats no colleague has ever answered**, and none on the salesperson lines while
  `wa_followups_on_owned_numbers` is off (§F.2).
- **An existing customer's quiet spell after Part E's fixed reply** gets an approval-only draft about 3 hours later,
  counted against `followup_run_limit` (§F.2).
