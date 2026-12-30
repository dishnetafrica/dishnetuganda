# Part QP: after a YES, the assistant takes and confirms the name, uCRM makes the quotation, and its PDF reaches the customer (design, draft 2, 15 December 2026)

**Status:** DESIGN ONLY. Nothing is built, and nothing changes on the server or in uCRM.
- Facts were mapped read-only from release 5.18.108 (`3767406`) by two agents (`wip/design-quote-pdf/map1.json`).
  `R/` is `dishnet-hybrid-sudan/` there.
- Draft 1 was reviewed through two lenses, correctness and safety/completeness, each sent to a refuter
  (`review1.json`). The review raised 30 findings: 23 confirmed in full, 7 partly, none refuted. All are taken (§QP.8).
- **Proposed for 5.18.110, after 5.18.109.** It builds on three parts of 5.18.109:
  - Part L: the lead sync's provenance and its welcome skip;
  - Part N: the name question;
  - Part XT: the tag holds.

  So it must be re-mapped on 5.18.109 before it is built (§QP.7).

**Asked for** (the owner, 15 Dec, paraphrased with no customer data): today the assistant sends the connection
quotation on WhatsApp as a block of text. Instead, the system should make a proper quotation, as a PDF from the
business's uCRM quotation template, and send it. The assistant can ask the customer's name for it.

## QP.1 What already exists — measured

- **Delivery exists, from the support line.**
  - Every quotation created in uCRM for a client with a contact phone and an amount above 0 fires `quote.add`.
  - The handler (`R/webhook.php:2920-3421`) does these in order:
    1. it moves a draft to Open;
    2. it answers uCRM;
    3. it claims the one-sender ledger (`QuoteWaLedger`);
    4. it fetches the PDF that uCRM renders with the organization's template (`quotes/{id}/pdf`, three tries);
    5. it sends the client's first contact phone the "Quotation & Order Summary" text and then the PDF as a WhatsApp
       document.
  - Both go from the **support** line. Every existing quotation sender can send only on support or accounts.
  - The summary ends with the payment lines and "Reply *YES* to proceed".
  - Without a PDF, the text goes alone and the PDF is queued. This needs `wa_send_pdf` on, and
    `quote_wa_cron_enabled` for the queue.
- **The fallback sender sends a different layout.** `cron_quote_wa.php` Flow B sends any unclaimed quotation as
  `QuotationService::buildProformaMessage`: no One-time/First-month split, no payment lines, no YES line.
- **A KYC client's quotation is diverted.** For a client with a KYC application, with `kyc_messages_like_crm` off,
  `quote.add` writes the new quotation onto that application and does not send (`:2976-3007`). For an application
  already sent, the quotation is then never sent on WhatsApp.
- **Creation exists only for staff and existing clients.**
  - There are five creation sites (`docs/71` §F), each needing a `crm_client_id`, a staff or admin actor and, on
    Uganda, a client of the quoting organization (`QuoteOrganization`, R1–R7).
  - **Standard quotations** are `UcrmCatalogue` records (plan, hardware, installation). They are priced live by uCRM
    ids (`standardFrom`, direct mode) and offered only while the catalogue gate is open. Nothing maps the assistant's
    option to one of them.
  - Neither of 5.18.108's two fees is added by the staff resolver.
  - `quotationInUcrm` (R-M4) refuses on any existing quotation, or for an existing customer on one made since the
    submission. It is private and keyed on a KYC application.
  - Creating a quotation **is** sending it (`docs/71:237`), so every check runs before the POST.
- **A lead writer exists, switched off.**
  - `UcrmLeadSync` creates a uCRM lead with the first and last name, a contact phone and the organization (which
    `ucrm_lead_organization_id` can override). It is behind `ai_crm_lead_sync`, off since 7 Oct.
  - With no name it files the lead under the phone number.
  - It refuses on an ambiguous phone or a read error ("a duplicate client is worse than a lead that waited"), and
    POSTs under the leads lock.
- **The welcome.** `client.add` sends "Welcome to DishNet! … Your account has been created" with no `isLead` check.
  - The KYC sign-up mark stops it only for a client with a username, and never while `kyc_messages_like_crm` is on.
  - The duplicate-client alert and the e-mail identity reservation run regardless.
  - 5.18.109's Part L item 11 designs a lead skip: a `LEADSYNC` mark, fail-closed.
- **The YES (5.18.108).** `quotationYesTurn` runs before the model. A YES that names an option answers "A colleague
  will prepare your quotation …", and `escalateYes` then hands the chat over in the same turn. `cq` holds the option
  and the kit's and plan's names only.
- **The template.**
  - It prints `client.name` as BILL TO.
  - "Prepared by" is the client's `salesPerson` attribute, else a fixed person's name: a known limit for every
    non-KYC quotation (`docs/71:386-387`).
  - The quotation is valid 7 days, and payment is acceptance.

**Nothing on the assistant's path creates a uCRM quotation.**

## QP.2 The flow

Behind a new switch, **`whatsapp_quote_pdf_enabled`**, off at the deploy. It applies on Uganda only, and only with
5.18.108's two switches on (§QP.5).

1. **The YES.** The customer replies YES 1 or YES 2, within 5.18.108's window and under its conditions.
   - **Checked at once,** before anything is promised. Every check below is atomic, in Kampala days:
     - the caps: the daily total, and per phone across every line;
     - no QP attempt for this phone is open;
     - the phone is not held by Part X or XT;
     - no opt-out of either scope;
     - no live or unknown quotation (`QuoteInPlay::forPhone`, whatever Part K's switch says).
   - **On any hit:** 5.18.108's own reply and hand-over, unchanged.
   - **Otherwise:** a QP state opens, holding the option, the `cq` row and the time. The turn writes `cq_qp`, which
     does **not** trigger `escalateYes`.
   - **The customer is told:** *"To prepare your quotation for Option {n} ({kit} with {plan}), please send your full
     name as it should appear on the quotation."*

     When the number matches a usable client (step 3), the reply is *"We will prepare your quotation for Option {n}
     for {name on the account}. Reply OK to confirm, or send the correct name."*
   - **The state opens only when that reply was delivered.** An opt-out, policy refusal or uncertain send keeps
     5.18.108's hand-over.
2. **The name, then its confirmation.** The next customer message is read before the model.
   - **Precedence:** a stop phrase (`ContactOptOut::detect`), `PaymentClaim`, `QuoteYes` and anything with a `?` go to
     their own handling first, and close the state with a hand-over.
   - **Lead-ins** such as "my name is" or "it's" are stripped.
   - **A name** is 2–4 words, each a letter word of 2–30 characters, with no digit, link or emoji. Anything else gets
     one re-ask; a second miss hands over.
   - **A name** is echoed: *"We will prepare the quotation for {name}. Reply OK to confirm, or send the correct
     name."* Only OK (a fixed, small grammar distinct from QuoteYes) queues the job.
   - **The name is data.** It never enters the prompt, and alerts show it quoted.
   - **Ending the state:** a person from our side, a hand-over or no valid answer within **2 h** closes it, with a
     hand-over keyed `escalate:conv:<id>:qp:<cq row>`.
   - **Merged and voice messages.** A burst-merged message is read whole. A voice note is not a name: it goes to the
     model and the state stays open.
3. **The client** — never a duplicate, only an unambiguous answer.
   - **A usable client** is exactly one uCRM client, all of these true:
     - uCRM answered;
     - in the quoting organization;
     - its first contact phone is this number;
     - no KYC application;
     - its name is a real name (not digits, not the phone, not "WhatsApp lead"/"Customer").
   - **Unknown,** uCRM having answered: a new **lead** in the quoting organization, named from the confirmed name,
     with the WhatsApp number as its contact. It goes through `UcrmLeadSync`'s lock and provenance (5.18.109 Part L),
     and carries Part L's `LEADSYNC` mark. No welcome is sent and no e-mail identity is reserved; if the mark cannot be
     written, nothing is posted.
   - **Anything else** — ambiguous, another organization, a mismatch, a KYC client, a read error — is a hand-over, and
     nothing is created.
4. **The lines** come from the option's **standard quotation**, one assigned per option by an admin (QP-D10):
   - the plan, kit, mount, installation and both fee products, as the record's lines;
   - priced live by `standardFrom`, each line re-checked (`badProduct`, the price);
   - **compared line by line** with what the text block showed. The ids and prices are stored with `cq` at the time
     of the quotation, as an optional field, `cq` staying `v: 1`.

   Any difference, an unassigned option or a closed catalogue gate is a hand-over before anything is written.
5. **The job,** queued off the reply path, at most **15 minutes** old. It refuses (hand over) on any of these, checked
   at its start and again immediately before each uCRM write:
   - the switches;
   - Part X/XT's holds;
   - an opt-out of either scope;
   - a person from our side, or an escalation;
   - `AutomationPolicy` on the sales line;
   - a quotation since `cq`, and any Open or unexpired quotation of the client.

   Then:
   - the lead, if needed (step 3);
   - **one POST** `clients/{id}/quotes`, with `items`, on the plugin's own key. That is the KYC paths' proven shape;
     `billing/quotes` is proven only against fakes. It carries:
     - fixed `notes`: *"Prepared from your WhatsApp enquiry."*;
     - `adminNotes`: *"Made by the WhatsApp assistant, conversation {id}, option {n}."*;
     - `salesPerson`, set as QP-D9 decides.
   - uCRM's `/send` is **not** called.
   - The quotation is read back and compared (`quote_mismatch`).
   - **A lost POST answer** is recorded as *"may have been made: check uCRM, do not make another"*, with its own
     hand-over.
6. **Delivery** is `quote.add`'s, from the support line (QP-D4).
   - Under this switch, `quote.add` recognises a QP quotation by the local record of step 5. It then sends the summary
     **without** "Reply YES to proceed" (QP-D11), on Uganda only.
   - **The assistant tells the customer in the sales chat:** *"Your quotation {number} has been sent to you as a PDF
     from our support line."*
   - The ledger, Flow B's fallback layout and the PDF queue are unchanged. Flow B's plain layout is accepted when
     `quote.add` does not fire (N-QP2).
7. **The hand-over** follows on every outcome, each with its own reason: *"Quotation {number} made and sent: follow
   up"*, the refusal's reason, the time-out, or the uncertain POST.

   Every attempt and its outcome is a local record that staff can see.

## QP.3 Decisions for the owner

| | Question | Recommended |
|---|---|---|
| **QP-D1** | Make and send the quotation at once, or after a salesperson approves? | **At once, after the customer confirms the name.** Approval would need `quote.add` to stop auto-approving drafts |
| **QP-D2** | What to ask the customer | **Full name only.** E-mail stays the salesperson's question |
| **QP-D3** | A new lead in uCRM: send uCRM's welcome, reserve a mailbox? | **Neither.** "Your account has been created" is false for a lead |
| **QP-D4** | Which number sends the quotation | **The support line, as every quotation today**, with a line in the sales chat saying so. Sending from the sales chat is a larger build: its own PDF send, retry and evidence |
| **QP-D5** | A number that already belongs to a uCRM client | **Use it only when the match is clean** (step 3), after the customer confirms the name. Otherwise a salesperson takes it |
| **QP-D6** | Caps | **20 a day in all; 1 a day and 3 in 30 days per number**, then a hand-over |
| **QP-D7** | The text quotation before the YES | **Kept.** The PDF is the formal quotation |
| **QP-D8** | Quotation numbers | **uCRM's own sequence** |
| **QP-D9** | "Prepared by" on the PDF | **The line owner's name**, else "DishNet Sales" (the `salesPerson` attribute; N-QP8 reads whether it exists) |
| **QP-D10** | Which uCRM quotation an option becomes | **An admin assigns one standard quotation per option** (Standard, Mini), including both fees, on the catalogue screen |
| **QP-D11** | The summary's "Reply YES to proceed" on these quotations | **Left out.** The customer has already said YES |
| **QP-D12** | Chase these quotations (the quote chase) | **Yes, as any tracked quotation**, under the chase's own switch |
| **QP-D13** | The 7-day validity and "payment is acceptance" on an automatic quotation | **Kept, as on every quotation** |

## QP.4 Readings needed before building (read only)

A new read-only script, run by the owner, as `scripts/no-ai-tag-readings.sh` is.

| | Reading |
|---|---|
| **N-QP1** | Does uCRM serve an **Open** quotation's PDF, rendered with organization 1's template, for a quotation the owner names by id? (`tools/pdf_template_doctor.php` is not used: it writes, and can keep, a file in the data directory.) |
| **N-QP2** | Does uCRM raise `client.add` and `quote.add` for a lead client? (The webhook log, read only.) |
| **N-QP3** | Which handset the support and sales instances name |
| **N-QP4** | The production values of `ai_crm_lead_sync`, `ucrm_lead_organization_id`, `quote_wa_cron_enabled`, `wa_send_pdf`, `kyc_messages_like_crm`, `kyc_quote_send_via_crm`, `quote_email_via_plugin`, `multi_number_channels_enabled`, `identity_enabled`, `quoted_no_prices_enabled`, `quote_chase_enabled`, and the catalogue gate |
| **N-QP5** | The standard quotations in force, their lines, and whether both fee products are among them |
| **N-QP6** | Which template organization 1 renders with, and whether it is the repository's `R/ucrm_pdf_templates/quotation_uganda`. The owner's `template-v6.zip` would settle the second half; it has not been opened |
| **N-QP7** | How many YES replies 5.18.108 would see a day: the volume the caps must hold |
| **N-QP8** | Whether the `salesPerson` custom attribute exists in uCRM |

## QP.5 Switches, order and rollback

- **`set_config` refuses** `whatsapp_quote_pdf_enabled` unless all of these are on:
  - `connection_quote_enabled`;
  - `connection_quote_full_enabled`;
  - `quote_fees_enabled`;
  - `wa_send_pdf`;
  - `quote_wa_cron_enabled`;
  - Part L's lead skip.

  While it is on, `set_config` refuses turning any of them off.
- **The order.** QP goes on last and off first.
- **Switching off** hands over every open QP state and refuses every queued job before its first write.

## QP.6 What changes elsewhere

- **docs/77 §QF.6.1's invariant** for `cq` is amended: *no customer data* (no phone, no name, no customer text),
  instead of *no amount*. Every reader of `cq` is listed, and none passes metadata to the model.
- **`quote.add`** gains the QP recognition of step 6, Uganda only, under the switch.
- **New automatic quotations leave the support line.** That number already sends every staff quotation. This is said
  plainly to the owner (QP-D4).
- **South Sudan is unchanged.**

## QP.7 Placement

5.18.110 builds on 5.18.109:
- **Part N** asks for the name and e-mail before a written quotation. QP takes Part N's captured name as the
  candidate, still confirmed, and does not run while Part N's hand-over is in force.
- **Part L** is the lead sync's provenance and lock, and the welcome skip.
- **Part XT's** holding table gains QP's sites.

The facts above are 5.18.108's. **The build re-maps them on 5.18.109.**

## QP.8 Review 1's findings and where each is taken

| Finding | Taken in |
|---|---|
| Delivery cannot be from the sales chat through `quote.add` (C-R1, S-R6) | QP-D4 changed to the support line; §QP.6 |
| The name test accepts sentences, payments, stops (C-R2, S-R1) | step 2: precedence, lead-ins, confirmation, data |
| Ambiguous, other-organization or failed lookups made leads (C-R3) | step 3 |
| A phone-named client skipped the question (C-R4) | step 3: a real name only |
| A KYC client's quotation is diverted (C-R5, S-R5) | step 3: excluded |
| The KYC mark does not stop the welcome (C-R6, S-R4) | step 3: Part L's mark; QP-D3 |
| The YES hand-over and the state's limits (C-R7, S-R3) | step 1 (`cq_qp`), step 2 (2 h), step 7 |
| Standard quotations versus links; no mapping (C-R8, S-R12) | step 4; QP-D10 |
| The job re-checks nothing about the customer (C-R9, S-R2) | step 5 |
| R-M4's rule undefined (C-R10) | step 5 |
| The summary's third YES and repeated payment lines (C-R11) | step 6; QP-D11 |
| "Prepared by" (C-R12, S-R10) | QP-D9; N-QP8 |
| No creation path, actor, notes or `/send` (C-R13, S-R10) | step 5 |
| `cq`'s invariant (C-R14, S-R15) | §QP.6 |
| Flow B's layout (C-R15) | QP.1; step 6 |
| Caps incomplete (S-R7) | step 1; QP-D6 |
| A live quotation already held (S-R8) | step 1: `QuoteInPlay::forPhone` |
| 5.18.109's Parts N, L, XT (S-R9) | §QP.7 |
| E-mail and the 7-day validity (S-R11) | step 5 (no `/send`); QP-D13 |
| Readings insufficient; the doctor writes (S-R13) | §QP.4 |
| Switch order and dependencies (S-R14) | §QP.5 |
