# Part QP: after a YES, the assistant takes the name, uCRM makes the quotation, and its PDF reaches the customer (design, draft 1, 15 December 2026)

**Status:** DESIGN ONLY. Nothing is built, and nothing changes on the server or in uCRM. The facts below were mapped
read-only from release 5.18.108 (`3767406`) by two agents (`wip/design-quote-pdf/map1.json`); `R/` is
`dishnet-hybrid-sudan/` there. Proposed for **5.18.110**, after 5.18.109 (Parts H, S, N, L, E, V/U and XT).

**Asked for** (the owner, 15 Dec, paraphrased with no customer data): today the assistant sends the connection
quotation on WhatsApp as a block of text. The owner wants the system to make a proper quotation, as a PDF from the
business's uCRM quotation template, and send that instead; the assistant can ask the customer's name for it.

## QP.1 What already exists — measured

**Delivery exists.** Every quotation created in uCRM for a client with a contact phone and an amount above 0 fires
`quote.add`. The plugin's handler (`R/webhook.php:2920-3421`) moves a draft to Open, takes the one-sender claim
(`QuoteWaLedger`), waits 5 s, fetches the PDF that uCRM renders with the organization's quote template
(`$apiBase/quotes/{id}/pdf`, three tries), and sends the customer the "Quotation & Order Summary" text and then the
PDF as a WhatsApp document — both from the **support** line. Without a PDF it sends the text alone and queues the PDF
(`pdf_pending`). `cron_quote_wa.php` Flow B, every 5 minutes, sends any unclaimed quotation the same way. **So a
quotation made in uCRM already reaches the customer as uCRM's PDF.**

**Creation exists only for staff, and only for an existing uCRM client.** There are five creation sites
(`docs/71` §F); every one needs a `crm_client_id`, a staff or admin actor, and (on Uganda) a client filed under the
quoting organization (`QuoteOrganization`, refusals R1–R7). The lines come only from uCRM through `UcrmQuoteLines`'
admin-made links — "no name is matched" (D14) — and the staff resolver adds **neither** of 5.18.108's two fees.
`makeQuotation` has the one idempotency guard (R-M4: read `billing/quotes?clientId=` first, refuse if one exists).

**A lead writer exists, switched off.** `UcrmLeadSync` creates a uCRM lead (`isLead`, first/last name, a contact with
the phone, the organization) from the assistant's lead record. It is behind `ai_crm_lead_sync`, off in production
since 7 Oct. With no name it files the lead under the phone number — which the PDF would then print as the client's
name. It matches existing clients by the last 9 digits only.

**The welcome.** `client.add` (`R/webhook.php:919-1043`) sends "🎉 Welcome to DishNet! … Your account has been
created" to the new client's first phone, unless a KYC sign-up mark exists. It never checks `isLead`. Whether uCRM
raises `client.add` for a lead is UNVERIFIED.

**The YES (5.18.108).** `quotationYesTurn` runs before the model. A YES that names an option answers "A colleague will
prepare your quotation for Option {n} …" and hands the chat to a salesperson (`escalateYes`). The `cq` record holds the
option, the kit's name and the plan's name only — no amount, no id, no customer name.

**Nothing on the assistant's path creates a uCRM quotation** (`docs/25`'s "Phase 3", not started).

## QP.2 The proposal

Behind a new switch, **`whatsapp_quote_pdf_enabled`**, off at the deploy, Uganda only, needing both of 5.18.108's
switches on:

1. **The YES.** The customer replies YES 1 or YES 2 within 5.18.108's window. Instead of 5.18.108's fixed reply, the
   assistant asks: *"To prepare your quotation for Option {n}, please send your full name as it should appear on the
   quotation."* — unless the number already belongs to exactly one uCRM client of the quoting organization
   (`CustomerIdentity`: the country code must agree), in which case step 2 is skipped.
2. **The name.** The next customer message is read before the model (a new `QpNameTurn`, with its own conversation
   state: the option, the `cq` row, the time asked). It is taken as a name only if it is 2–60 characters of letters,
   spaces, hyphens and apostrophes, with at least two words and no digit or link. Otherwise the assistant asks once
   more; a second miss hands the chat to a salesperson. A person from our side, or a hand-over, ends the state.
3. **The quotation is made off the reply path**, by a queued job (as `UcrmLeadWorker` is):
   - **every check runs before anything is written to uCRM** (`docs/71:237`: creating a quotation *is* sending it):
     the option's standard quotation is resolved through the admin links (plan, kit, installation, mount, and both
     fees under `quote_fees_enabled`); every line passes `badProduct`; the total equals the total the customer was
     shown (the amounts are stored in `cq` at the time of the quotation — a new field, amounts and ids only); the
     daily cap is not reached; no quotation for this conversation and option in the last 24 h;
   - **the client:** the matched client, or a new **lead** in the quoting organization with the name and the
     WhatsApp number, carrying the sign-up mark so that `client.add` sends no welcome;
   - **the quotation:** posted once, with R-M4's guard first, read back and compared (`quote_mismatch`);
   - any refusal hands the chat to a salesperson with the reason. A lead made before a refusal stays, and the alert
     names it.
4. **Delivery** is the existing one: `quote.add` sends the summary text and uCRM's PDF. Which number sends it is
   QP-D4 below.
5. **The hand-over** follows as in 5.18.108, the alert naming the quotation number.

## QP.3 Decisions for the owner

| | Question | Recommended |
|---|---|---|
| **QP-D1** | Send the PDF at once, or after a salesperson approves the draft? | **At once**, as asked, inside the caps below. Approval would need `quote.add` to stop auto-approving drafts |
| **QP-D2** | What to ask the customer | **Full name only.** E-mail stays optional, asked by the salesperson |
| **QP-D3** | A new lead in uCRM: send uCRM's welcome? | **No** — "Your account has been created" is false for a lead |
| **QP-D4** | Which number sends the quotation | **The sales chat where the customer said YES.** Today staff quotations leave from the support line, so the customer would get it from a second number |
| **QP-D5** | A number that already belongs to a uCRM client | **Use that client** when exactly one matches, in the quoting organization, country code agreeing; otherwise ask the name and make a lead |
| **QP-D6** | A daily cap on automatic quotations | **20 a day**, then a hand-over |
| **QP-D7** | The text quotation before the YES | **Kept.** The PDF is the formal quotation, after the YES and the name |
| **QP-D8** | Quotation numbers | **uCRM's own sequence**, as staff quotations |

## QP.4 Readings needed before building (read only)

- **N-QP1** Does the live uCRM serve an Open quotation's PDF, rendered with organization 1's template?
  (`tools/pdf_template_doctor.php` on a recent staff quotation; the records contradict each other.)
- **N-QP2** Does uCRM raise `client.add` (and `quote.add`) for a lead client? (The webhook log, read only.)
- **N-QP3** Which handset the support and sales instances name.
- **N-QP4** The production values of `ai_crm_lead_sync`, `quote_wa_cron_enabled`, `wa_send_pdf`,
  `kyc_messages_like_crm`, `kyc_quote_send_via_crm`, `quote_email_via_plugin`, `multi_number_channels_enabled`.
- **N-QP5** The standard quotations in force for both options, with both fee products linked and priced.
- **N-QP6** Which template organization 1 renders with today, and whether it is the repository's
  `R/ucrm_pdf_templates/quotation_uganda` — the owner's `template-v6.zip` would settle the second half (not opened).

## QP.5 What this design does NOT do

It does not change the text quotation, `QuoteYes`, the staff creation paths or the template. It sends nothing from
the support line that is not sent today. It makes no South Sudan change.
