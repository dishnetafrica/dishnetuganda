# Part QP: after a YES, the assistant takes and confirms the name, uCRM makes the quotation, and its PDF reaches the customer (design, draft 4, 15 December 2026)

**Status:** DESIGN ONLY, draft 4. **QP-D1 to QP-D16 DECIDED 19 Dec: the owner accepted every recommendation of §QP.3** (`wip/design-quote-pdf/owner-decisions.md`). Nothing is built, and nothing changes on the server or in uCRM. The working drafts, the map and every check are in `wip/design-quote-pdf/`.

- **The map.** Facts were mapped read-only from release 5.18.108 (`3767406`) by two agents
  (`wip/design-quote-pdf/map1.json`). `R/` is `dishnet-hybrid-sudan/` there.
- **Review 1, of draft 1** (two lenses, each sent to a refuter, `review1.json`): 30 findings, 23 confirmed and 7
  partly, none refuted.
- **The check of draft 2** (`verify2.json`) found:
  - 14 of the 30 fully taken and 16 partly;
  - 14 new imprecisions, one of them wrong: "Prepared by" cannot be set on the quotation.
- **The check of draft 3** (`verify3.json`) found 6 earlier items still open and 13 new ones (F1–F13).
- **Draft 4 maps every item** (§QP.9).
- **Proposed for 5.18.110, after 5.18.109,** whose Parts L, N and XT it touches (§QP.7). The build re-maps on
  5.18.109.

**Asked for** (the owner, 15 Dec, paraphrased with no customer data): today the assistant sends the connection
quotation on WhatsApp as a block of text. Instead, the system should make a proper quotation, as a PDF from the
business's uCRM quotation template, and send it. The assistant can ask the customer's name for it.

## QP.1 What already exists — measured on `3767406`

- **Delivery exists, from the support line.**
  - Every quotation created in uCRM for a client with a contact phone and an amount above 0 fires `quote.add`
    (`R/webhook.php:2920-3421`).
  - **What the handler does, in order:**
    1. It mails the client, if the client has an e-mail address (`whQuotationEmail`, `:2963-2965`).
    2. It builds the "Quotation & Order Summary" text. The text ends with the payment lines, then "Reply *YES* to
       proceed", the contacts and the sign-off (`:3010-3184`).
    3. It moves a draft to Open.
    4. It answers uCRM.
    5. It claims the one-sender ledger (`QuoteWaLedger`).
    6. It waits 5 s.
    7. It fetches the PDF that uCRM renders with the organization's template (`quotes/{id}/pdf`, three tries).
    8. It sends the text, then the PDF as a WhatsApp document, both from the **support** line.
  - Every existing quotation sender can send only on support or accounts.
  - **Without a PDF,** the text goes alone and the PDF is queued (`pdf_pending`, retried by `cron_quote_wa.php`).
  - **With `wa_send_pdf` off,** every PDF send is dropped, and a PDF that was fetched is not queued either.
- **The fallback sender sends a different layout.**
  - `cron_quote_wa.php` Flow B (it needs `quote_wa_cron_enabled`; unset means on) sends any unclaimed quotation.
  - It sends `QuotationService::buildProformaMessage`: no One-time/First-month split, no payment lines, no YES line.
- **A KYC client's quotation is diverted.**
  - For a client with a KYC application, with `kyc_messages_like_crm` off, `quote.add` writes the new quotation onto
    that application and does not send (`:2976-3007`).
  - For an application already sent, the quotation is then never sent on WhatsApp.
- **Creation exists only for staff and existing clients.**
  - **The five creation sites** (`docs/71` §F) each need a `crm_client_id`, a staff or admin actor and, on Uganda, a
    client of the quoting organization (`QuoteOrganization`, R1–R7).
  - **The request shape.** The KYC paths POST `clients/{id}/quotes` with `items`, on the admin token when
    `crm_auth_token` is set, else the plugin's key (`KycService.php:2581-2632`). The other shape, `billing/quotes`
    with `invoiceItems`, is proven only against test fakes.
  - **Standard quotations** are `UcrmCatalogue` records (plan, hardware, installation). They are priced live by uCRM
    ids (`standardFrom`). They are offered only in **direct mode**, and only while the catalogue gate is open
    (`UcrmCatalogue::direct()`, `::gateOpen()`; `QuotationService.php:1117`). Nothing maps the assistant's option to
    one of them.
  - **The fees.** The staff resolver adds neither of 5.18.108's two fees.
  - **R-M4.** `quotationInUcrm` refuses on an existing quotation, or for an existing customer on one made since the
    submission. It is private and keyed on a KYC application.
  - **Creating a quotation is sending it** (`docs/71:237`), so every check runs before the POST.
- **"Prepared by".**
  - The template prints the **client's** `salesPerson` custom attribute (`template.html.twig:18-22`), else a fixed
    person's name.
  - The only writer is `UcrmClientTarget::patchSalesPerson`: a best-effort PATCH of a newly created client, never in
    the create request, because an unknown attribute fails the create. Existing customers are never patched
    (`docs/71` §I, `:370-384`).
  - The fallback is a known limit for Send Quotation, lead and existing-customer (KYC `handleExisting`) quotations
    (`docs/71:386-387`).
- **A lead writer exists, switched off.**
  - `UcrmLeadSync` creates a uCRM lead with the name, a contact phone and the organization. `ucrm_lead_organization_id`
    can override the organization.
  - It needs a plugin lead row: it runs under `withLock('leads.json')`, 5.18.108's own lock, and refuses on an
    ambiguous phone or a read error.
  - It answers "disabled" while `ai_crm_lead_sync` is off, which it has been since 7 Oct.
  - With no name it files the lead under the phone number.
- **The welcome.**
  - `client.add` sends "Welcome to DishNet! … Your account has been created" with no `isLead` check (`:919-1043`).
    The KYC sign-up mark stops it only for a client with a username, and never while `kyc_messages_like_crm` is on.
  - The duplicate-client alert (`:937-969`), which carries the typed name, and the e-mail identity reservation run
    regardless.
  - 5.18.109's Part L item 11 designs a lead skip, a `LEADSYNC` mark. Its read is fail-closed only while
    `ai_crm_lead_sync` is on.
- **The YES (5.18.108).**
  - `quotationYesTurn` runs before the model. A YES that names an option answers "A colleague will prepare your
    quotation …", and `escalateYes` then hands the chat over in the same turn.
  - The opt-out, policy-refused and uncertain send branches also hand over, keyed on `cq_yes` (`AiReplyWorker.php:354,
    :359-363, :378-381`).
  - A number on the no-AI list never reaches the YES turn: the worker stops before it (`:243-247`).
  - `cq` holds the option and the kit's and plan's names only.
- **Who reads `cq`, and what reaches the model:**

  | Reader | What it reads | Reaches the model? |
  |---|---|---|
  | `replyMeta` (`AiReplyWorker.php:2811-2833`) | writes `cq`, `cq_yes` | — |
  | `yesNewestCq` (`:2680-2698`), used by `quotationYesTurn` | `cq` | no |
  | `yesModelAsked` (`:2718-2727`) | `own_len`, `lead_ask` from the `cq` row on | no |
  | the staff inbox (`includes/api/api_whatsapp.php:282, :307`) | whole rows, `cq` included | no: staff only |
  | the model's history (`ConversationService.php:655, :859`; `AiReplyWorker.php:670-693`; `WaAutoReplyService.php:1169-1175`; `web_chat.php:314-318`) | whole rows | **body only**: `AiReplyWorker.php:690-693` passes the text alone |
  | the follow-up scan (`FollowUpPolicy.php:65`; `cron/followup_run.php:129-130`) | `own_len` | no |

  `BrainContext` passes no message metadata to the model (`:31`, `:129`).
- **`QuoteInPlay::forPhone`** answers "none" for every phone while `quoted_no_prices_enabled` is off
  (`QuoteInPlay.php:66-81`).
- **The template** prints `client.name` as BILL TO. The quotation is valid 7 days, and payment is acceptance.

**Nothing on the assistant's path creates a uCRM quotation.**

## QP.2 The flow

Behind a new switch, **`whatsapp_quote_pdf_enabled`**, off at the deploy. It applies on Uganda only, under §QP.5's
prerequisites. "Hand over" means the 5.18.108 hand-over (`needs_human`, the alert), with this part's own key and a
reason naming what happened.

1. **The YES.** The customer replies YES 1 or YES 2 within 5.18.108's window and under its conditions.
   - **Checked at once,** before anything is promised. A read error counts as a hit. What each hit does:

     | Hit | Outcome |
     |---|---|
     | The number is held (Part X, or XT in 5.18.109) | nothing: the worker has already stopped |
     | Part K on, with a live quotation | Part K's own answer |
     | Part K on, with an unknown quotation | the model's ordinary answer, as in 5.18.108; QP does not start |
     | A hand-over in this conversation in the last 7 days, before or after the quotation (Part N's included) | 5.18.108's reply and hand-over: a salesperson already has the chat |
     | The caps are reached (QP-D6), or a QP attempt is already open for this phone | 5.18.108's reply and hand-over |
     | An opt-out of either scope | 5.18.108's reply and hand-over |
     | A live or unknown quotation, whatever Part K's switch says | 5.18.108's reply and hand-over |

     The last check is a new read, `QuoteInPlay::forPhoneAlways`. It shares `forPhone`'s rules without its switch,
     and keeps UNKNOWN on a read error.
   - **Otherwise** an **attempt is claimed** (atomic, in Kampala days). The caps count these claims, so they bound
     every lead made. The attempt holds the option, the `cq` row and the time.
   - **What the turn writes.** It writes `cq_qp`, not `cq_yes`. The sent path's `escalateYes` reads only `cq_yes`. The
     opt-out, policy-refused (silent or handing over) and uncertain branches are changed to treat `cq_qp` exactly as
     `cq_yes`: the YES reason, a QP key, `yesNotify`. Each is tested.
   - **The reply,** for a new prospect: *"To prepare your quotation for Option {n} ({kit} with {plan}), please send your
     full name as it should appear on the quotation."*
   - **The reply,** for a usable client (step 3): *"We will prepare your quotation for Option {n} for {name on the
     account}. Reply OK to confirm."* Any other answer hands over; no name is changed in uCRM.
   - **The attempt stays open only when that reply was delivered.** Otherwise:
     - an opt-out or an uncertain send hands over, as 5.18.108 does;
     - a silent policy refusal closes the attempt with one alert on the QP key and no hand-over, as 5.18.108's
       `yesNotify` does;
     - **a turn that throws before a confirmed send releases its claim**, so the EventBus retry finds no open attempt
       and asks the question again. A dead-lettered turn's claim is released by `onDead`'s hand-over. Both have tests.
2. **The name, then its confirmation.** The next customer message is read before the model.
   - **Precedence, and its order.** The message's own handling runs first; the attempt is closed after it, with
     `alreadyAnswered` true, so no holding line is added and condition 6 never stops that handling:
     - **a stop phrase** (`ContactOptOut::detect`): its opt-out handling, then the attempt closes with one hand-over;
     - **a payment claim** (`PaymentClaim`): its fixed reply and hand-over, and the attempt closes silently;
     - **a new YES** (`QuoteYes`): the attempt closes silently and the YES is handled by 5.18.108 (its reply and
       hand-over);
     - **a question** (any `?`): the model answers, the attempt stays open, and it does not count as a miss.

     Each case has a test inside an open attempt.
   - **Lead-ins** such as "my name is" or "it's" are stripped.
   - **A name** is 2–4 words, each a letter word of 2–30 characters, with no digit, link or emoji. A voice note is not a
     name: it goes to the model, and the attempt stays open. A burst-merged message is read whole.
   - **The customer is told:**

     | When | The reply |
     |---|---|
     | Not a name (first time) | *"Please send just your full name, as it should appear on the quotation."* |
     | Not a name again | hand over: *"A colleague will prepare your quotation and send it to you shortly."* |
     | A name | *"We will prepare the quotation for {name}. Reply OK to confirm, or send the correct name."* |
     | OK | *"Thank you — your quotation is being prepared."* |

     Only OK queues the job. OK is a fixed, small grammar, distinct from QuoteYes.
   - **The name is data.** It never enters the prompt, and alerts show it quoted.
   - **A name Part N captured earlier is not used.** The name is always asked here.
   - **The attempt ends** when a person from our side writes, on a hand-over (a `wa.escalation` since the `cq` row), or
     after **2 h** with no valid answer. Each ends with a hand-over keyed `escalate:conv:<id>:qp:<cq row>`. The
     customer is told nothing more on a time-out.
3. **The client: never a duplicate, and only on an unambiguous answer.**
   - **A usable client** is exactly one uCRM client with all of these:
     - uCRM answered;
     - it is in the quoting organization;
     - its first contact phone is this number;
     - it has no KYC application;
     - its name is a real name: not digits, not the phone, not "WhatsApp lead" or "Customer".
   - **An unknown number, uCRM having answered:** a new **lead**, made by **QP's own writer, `QpLeadCreate`**, not by
     `UcrmLeadSync::syncLead`. `syncLead` answers "disabled" while `ai_crm_lead_sync` is off, and its own phone lookup
     could link a client step 3 never vetted. `QpLeadCreate`:
     - **shares `UcrmLeadSync`'s POST** (`postClient`) under 5.18.108's `withLock('leads.json')`, and refuses unless the
       answer is a new client;
     - **sends the confirmed name and the WhatsApp number only:** no e-mail, location or other lead field;
     - **files the lead in the quoting organization.** A lead-organization setting that names another refuses before any
       write;
     - **writes the plugin lead row itself** (the conversation's, created if missing, past `AiLeadService::capture`'s
       gates). It also writes Part L's provenance fields itself, whatever `lead_contact_enabled` says.
     - **The QP mark.** It is written and **committed before the lock is taken**, by Part L's own mark writer: no mark,
       no POST. `client.add` reads it **fail-closed whatever `ai_crm_lead_sync` says**, and skips the welcome and the
       e-mail identity reservation. This extends Part L's skip to QP's mark, under Part L's conditions: an `isLead`
       client, not a KYC client, no username, a mark under 24 h.
     - **What follows from the skip.** While QP is on, an unreadable book drops the welcome for any person-made `isLead`
       client, as Part L already accepts. A QP lead that later converts gets its mailbox through Part L's
       reservation-on-conversion, tied to `identity_enabled` (N-QP4).
     - **The duplicate-client alert** still runs. It is a staff alert, and it is right if another index row shares the
       number's last 9 digits.
     - **`salesPerson`**, per QP-D9, is a best-effort PATCH after the create (`patchSalesPerson`), before the
       quotation.
   - **Anything else** is a hand-over, and nothing is created. That covers ambiguous, another organization, a
     mismatch, a KYC client and a read error.
4. **The lines** come from the option's **standard quotation**, one assigned per option by an admin (QP-D10):
   - **What it holds:** the plan, kit, mount, installation and both fee products, as the record's lines. Direct mode
     must be on and the catalogue gate open, or the attempt hands over.
   - **Pricing.** Priced live by `standardFrom`, and every line re-checked (`badProduct`, its price).
   - **The comparison.** It is made **line by line** with what the text block showed. Those ids and prices are stored
     with `cq` at the time of the quotation, as an optional field; `cq` stays `v: 1`. A test proves that an old row and
     a new one both read through `yesNewestCq`, and that a row with `v` ≠ 1 still reads as an error.
   - **Any difference,** or an unassigned option, hands over before anything is written.
   - **In the summary,** `quote.add` already recognises the two fee lines by label under `quote_fees_enabled`
     (`:3029-3056`).
5. **The job,** queued off the reply path. It is at most **15 minutes** old, or it hands over.
   - **It refuses (hand over) on any hit or any read error,** checked at its start and again immediately before each
     uCRM write:
     - the switches, and every prerequisite of §QP.5, re-read;
     - Part X's and XT's holds;
     - an opt-out of either scope;
     - a person from our side, or an escalation since the `cq` row;
     - `AutomationPolicy` on the sales line;
     - `QuoteInPlay::forPhoneAlways`;
     - **the client's own quotations.** Refuse on any made since the `cq` row, on any Open or unexpired one, or if they
       cannot be read. This is a new check, `QpQuoteGuard`, outside `KycService`.
   - **Then, in order:**
     1. **The lead,** if one is needed (step 3).
     2. **An attempt record keyed on the uCRM client id,** expiring after 10 minutes, written **before** the POST.
     3. **One POST** `clients/{id}/quotes` with `items`, on the same credential rule as the KYC paths. uCRM's history
        then names that credential's user. It carries:
        - fixed `notes`: *"Prepared from your WhatsApp enquiry."*;
        - `adminNotes`: *"Made by the WhatsApp assistant, conversation {id}, option {n}."*
     4. **No `/send`.** uCRM's own `/send` is not called.
     5. **The read-back.** The quotation is read back and compared (`quote_mismatch`).
   - **The actor.** The local record names the actor `assistant`, a fixed system actor; no person is named. uCRM's own
     history names the credential's user (QP-D15).
   - **A refused POST** (a 401 or 403, the credential not allowed) creates nothing, and hands over.
   - **A lost POST answer** is recorded as *"may have been made: check uCRM, do not make another"*, with its own
     hand-over.
   - **An exception or a dead-lettered job** hands over with its own key, and nothing is retried after a POST was sent.
   - **A refusal after the customer's OK** sends the customer *"A colleague will finish your quotation and send it to
     you shortly."*, with the hand-over.
6. **Delivery** is `quote.add`'s, from the support line (QP-D4).
   - **Recognition, one rule.** Under the switch, on Uganda, `quote.add` reads the quotation it has already fetched
     (`whFetchFirst`, `:2933`), before it builds the summary (from `:3010`):
     - **When the quotation carries `adminNotes`,** the fixed QP text alone decides.
     - **When it carries none** (N-QP10 reads whether uCRM's GET returns it), the client id against an open attempt
       record decides. A staff quotation made for that client within the attempt's 10 minutes is then taken for a QP
       quotation and loses its YES line. That rare case is accepted, and a test pins it.
   - **What changes for a QP quotation.** The summary leaves out "Reply YES to proceed" (QP-D11). The payment lines
     stay: a formal quotation carries them, and the repetition is accepted.
   - **An unrecognised QP quotation** gets the ordinary summary. A staff quotation never carries the QP text.
   - **The sales chat** tells the customer, once the POST is confirmed: *"Your quotation {number} is on its way to you
     as a PDF from our support line."* Its wording is "on its way", because delivery happens in another process.
   - **Unchanged:** the ledger, Flow B's plain layout as the fallback, and the PDF queue. Flow B's layout is accepted
     when `quote.add` does not fire (N-QP2).
   - **E-mail.** A QP lead carries no e-mail (step 3), so `whQuotationEmail` sends nothing. A matched client with an
     e-mail is mailed, as every quotation is.
   - **Tracking.** `QuoteSendEvidence::madeBy` gains the class `assistant` for a quotation with an attempt record. A new
     owner rule, keyed on that record, makes the owner the sales line's owner, else none (QP-D12). Both are tested.
7. **The hand-over** follows every outcome, each with its own reason:
   - *"Quotation {number} made by the assistant: follow up"*;
   - a refusal, naming its reason;
   - the time-out;
   - the uncertain POST.

   Every attempt and its outcome is a local record that staff can see.

## QP.3 Decisions for the owner

| | Question | Recommended |
|---|---|---|
| **QP-D1** | Make and send the quotation at once, or after a salesperson approves? | **At once, after the customer confirms the name.** Approval would need `quote.add` to stop auto-approving drafts |
| **QP-D2** | What to ask the customer | **Full name only.** E-mail stays the salesperson's question |
| **QP-D3** | A new lead in uCRM: send uCRM's welcome, reserve a mailbox? | **Neither.** "Your account has been created" is false for a lead |
| **QP-D4** | Which number sends the quotation | **The support line, as every quotation today**, with a line in the sales chat saying so. Sending from the sales chat is a larger build: its own PDF send, retry and evidence |
| **QP-D5** | A number that already belongs to a uCRM client | **Use it only when the match is clean** (step 3), after the customer confirms the name on the account. A different name, or anything unclear, goes to a salesperson |
| **QP-D6** | Caps | **20 a day in all; 1 a day and 3 in 30 days per number**, counted at the YES. When the day's 20 are used, even by throwaway numbers, every further YES goes the 5.18.108 way: a salesperson, as today |
| **QP-D7** | The text quotation before the YES | **Kept.** The PDF is the formal quotation |
| **QP-D8** | Quotation numbers | **uCRM's own sequence** |
| **QP-D9** | "Prepared by" on the PDF | **The line owner's name**, else "DishNet Sales", set on new leads only. A matched existing client keeps theirs: patching an existing client's attributes could erase another one, such as the EFRIS TIN (`docs/71:382-384`) |
| **QP-D10** | Which uCRM quotation an option becomes | **An admin assigns one standard quotation per option** (Standard, Mini), with both fees, on the catalogue screen. It needs direct mode on |
| **QP-D11** | The summary's "Reply YES to proceed" on these quotations | **Left out.** The customer has already said YES. The payment lines stay |
| **QP-D12** | The quote chase, and whose quotation it is | **Chased as any tracked quotation**, under the chase's own switch. Owned by the sales line's owner (a new tracker rule), else nobody |
| **QP-D13** | The 7-day validity, "payment is acceptance", and stock | **Kept, as on every quotation.** A kit out of stock within the 7 days is handled by the salesperson, as today |
| **QP-D14** | A name the customer typed, unverified, written into a new uCRM lead that outlives the quotation | **Accepted after the customer's OK.** The lead's note, written by `QpLeadCreate`, says *"Created by the WhatsApp assistant; the name as the customer typed and confirmed it."* |
| **QP-D15** | uCRM's own history of who made each automatic quotation | **Accepted as whatever it names:** the admin token's user when `crm_auth_token` is set, else the plugin's key. The local record names `assistant` |
| **QP-D16** | A conversation a salesperson already had, before the quotation (Part N, or any hand-over in the last 7 days) | **QP does not start;** the 5.18.108 hand-over applies, so no second quotation is made |

## QP.4 Readings needed before building (read only)

A new read-only script, run by the owner, as `scripts/no-ai-tag-readings.sh` is.

| | Reading |
|---|---|
| **N-QP1** | Does uCRM serve an **Open** quotation's PDF, rendered with organization 1's template, for a quotation the owner names by id? (`tools/pdf_template_doctor.php` is not used: it writes, and can keep, a file in the data directory.) |
| **N-QP2** | Does uCRM raise `client.add` and `quote.add` for a lead client? (The webhook log, read only.) |
| **N-QP3** | Which handset the support and sales instances name |
| **N-QP4** | The production values of these settings and states:<br>• the quotation switches: `connection_quote_enabled`, `connection_quote_full_enabled`, `quote_fees_enabled`, `quoted_no_prices_enabled`, `quote_chase_enabled`;<br>• the lead settings: `ai_lead_capture`, `ai_crm_lead_sync`, `lead_contact_enabled`, `ucrm_lead_organization_id`;<br>• the sending settings: `wa_send_pdf`, `quote_wa_cron_enabled`, `multi_number_channels_enabled`;<br>• the KYC and e-mail settings: `kyc_messages_like_crm`, `kyc_quote_send_via_crm`, `quote_email_via_plugin`, the customer quotation e-mail switch, `identity_enabled`;<br>• the catalogue: direct mode and the gate;<br>• whether `crm_auth_token` is set |
| **N-QP5** | The standard quotations in force, their lines, and whether both fee products are among them |
| **N-QP6** | Which template organization 1 renders with, and whether it is the repository's `R/ucrm_pdf_templates/quotation_uganda`. The owner's `template-v6.zip` would settle the second half; it has not been opened |
| **N-QP7** | How many YES replies 5.18.108 would see a day: the volume the caps must hold |
| **N-QP8** | Whether the `salesPerson` custom attribute exists in uCRM |
| **N-QP9** | Which credential the KYC rule picks now (is `crm_auth_token` set?). Its permission is proved by the first QP quotation itself: a refused POST creates nothing and hands over |
| **N-QP10** | Whether uCRM's GET `quotes/{id}` returns `adminNotes`, for an existing quotation the owner names |

## QP.5 Switches, order and rollback

- **Prerequisites.** `whatsapp_quote_pdf_enabled` acts only when all of these hold:
  - 5.18.108's switches `connection_quote_enabled`, `connection_quote_full_enabled` and `quote_fees_enabled` are on;
  - `wa_send_pdf` is on;
  - `quote_wa_cron_enabled` is on (unset counts as on);
  - direct mode is on, and the catalogue gate is open;
  - the options are assigned (QP-D10).
- **What `set_config` enforces.** It manages only its own keys, so it refuses the switch unless 5.18.108's three are
  on, and refuses turning those three off while the switch is on.
- **The other prerequisites** are set elsewhere (the settings screens, the WhatsApp tab, the cron). So the job re-reads
  every prerequisite at its start and before each write, and refuses if any is off.
- **The order.** QP goes on last and off first.
- **Switching off** hands over every open attempt, and refuses every queued job before its first write.
- **A code rollback to 5.18.109** first switches QP off and runs that sweep.

## QP.6 What changes elsewhere

- **docs/77 §QF.6.1's invariant** for `cq` is amended from *no amount* to ***no customer data*** (no phone, no name,
  no customer text). The readers are listed in QP.1; the model's history passes the body only, so metadata never reaches the model.
- **`quote.add`** gains QP's recognition (step 6). **`client.add`** gains the QP mark's welcome and reservation skip
  (step 3). Both apply on Uganda only, under the switch.
- **`QuoteSendEvidence` and `QuoteTracker`** gain the `assistant` class and the owner rule (step 6).
- **`AiReplyWorker`'s** opt-out, policy and uncertain branches gain `cq_qp` (step 1).
- **New automatic quotations leave the support line.** That number already sends every staff quotation. This is said
  plainly to the owner (QP-D4).
- **South Sudan is unchanged.**

## QP.7 Placement: 5.18.110, on 5.18.109

- **Part N** (5.18.109) asks for the name and e-mail after `lead_ask_after` messages (default 4). Under the decided
  O12 (a), its wording is about a written quotation, and its answer hands over. Its hand-over is model-driven and may
  come before or after the quotation:
  - **A name Part N captured is not used.** QP asks for the name again.
  - **Any hand-over in the conversation in the last 7 days**, Part N's included, before or after the quotation, keeps
    QP from starting (QP-D16). 5.18.108's condition 6 alone would see only one made after the `cq` row.
- **Part L.** QP's own writer records Part L's provenance fields. Part L's welcome skip is extended to read QP's mark,
  fail-closed, whatever `ai_crm_lead_sync` says, under Part L's conditions. The lock is 5.18.108's.
- **Part XT's** holding table gains QP's sites.
- **The build re-maps every fact above on 5.18.109.**

## QP.8 What this design does NOT do

- **The YES itself is unchanged.** The text quotation, `QuoteYes` and 5.18.108's YES for numbers or days past the caps
  stay as they are.
- **Staff paths and the template are unchanged.** Neither are the ledger, Flow B or the PDF queue.
- **No customer-facing message comes from a number that does not send one today.**
- **It does not send from the sales chat (QP-D4).**
- **Nothing changes for South Sudan.**

## QP.9 Every finding, and where it is taken

The ids: C-R/S-R for review 1's two lenses, V for draft 2's coverage check, N for its new errors.

| Finding | Taken in |
|---|---|
| C-R1, S-R6: delivery cannot be from the sales chat | QP-D4: the support line; §QP.6; §QP.8 |
| C-R2, S-R1, V(S-R1): the name test, and the owner decision on a typed name | step 2; step 1's matched reply: no rename; QP-D14 |
| C-R3, C-R4, C-R5, S-R5: leads and matched clients | step 3 |
| C-R6, S-R4, V(S-R4), N4: the welcome, the alert, fail-closed | step 3: the QP mark, the duplicate alert kept; §QP.7 |
| C-R7, S-R3, V(S-R3), N7: the YES hand-over, time-out, texts, rollback | step 1 (`cq_qp` in every branch); step 2 (texts, 2 h); step 5 (exception, dead letter, refusal text); §QP.5 |
| C-R8, S-R12, V(C-R8): standard quotations, mode, fee lines | step 4; QP-D10; §QP.5; N-QP4 |
| C-R9, S-R2, V(C-R9): the job's re-checks, read errors | step 5 |
| C-R10, V(C-R10): R-M4 | step 5: `QpQuoteGuard` |
| C-R11, V(C-R11), N6: the YES line, payment lines, recognition | step 6; QP-D11 |
| C-R12, S-R10, V(C-R12), V(S-R10), N1: "Prepared by" | step 3 (a PATCH, new leads only); QP-D9 |
| C-R13, V(C-R13), N3: path, actor, credential | step 5; N-QP4; N-QP9 |
| C-R14, S-R15, V(C-R14), V(S-R15): `cq`'s invariant and readers | QP.1 (the readers); step 4 (the test); §QP.6 |
| C-R15: Flow B's layout | QP.1; step 6 |
| S-R7, V(S-R7): caps, their unit, throwaway numbers | step 1; QP-D6 |
| S-R8, V(S-R8), N2: a live quotation already held | `forPhoneAlways`, at the YES and in the job |
| S-R9, N9: 5.18.109 | §QP.7 |
| S-R11, V(S-R11): e-mail, validity, stock | step 5 (no `/send`); step 6 (e-mail); QP-D13 |
| S-R13, V(S-R13): readings | §QP.4 |
| S-R14, N5: switches | §QP.5 |
| N8: outcome per hit | step 1's table |
| N10: a corrected name for a matched client | step 1: OK only, otherwise a hand-over |
| N11: "made", not "sent" | step 6, step 7 |
| N12: docs/71's scope | QP.1, "Prepared by" |
| N13: the summary's ending; `wa_send_pdf` | QP.1, delivery |
| N14, F1: the counts | the header: 14 and 16; "maps every item" |
| C-R11, N6, F3, F4: one recognition rule | step 6; N-QP10 |
| N4, F10, S-R11: the lead writer, its payload, the e-mail | step 3 (`QpLeadCreate`); step 6 |
| N9, F9: Part N's hand-over before the quotation | step 1's table; step 2; §QP.7; QP-D16 |
| S-R10, F12: the tracker class and the owner | step 6; QP-D12; §QP.6 |
| S-R15: every reader of `cq` | QP.1's table; §QP.6 |
| F2: `client.add`, not `quote.add`, for the skip | §QP.6 |
| F5: Part K with an unknown quotation | step 1's table |
| F6: the silent policy refusal | step 1 |
| F7: a turn that throws or dead-letters | step 1 |
| F8: the order of the closing hand-over | step 2 |
| F11: the mark committed before the lock; Part L's conditions | step 3 |
| F13: uCRM's history; N-QP9 | step 5; QP-D15; N-QP9 |
