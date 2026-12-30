# The Uganda quotation PDF, v3: a new page 1 (19 December 2026)

**Status:** built in the repository and rehearsed (19 Dec: 86 ok, 0 failed, on Twig 3.31.1 and Twig 2.16.1, every one of the 37 weakened copies failing by its own check); **not in uCRM.** The owner pastes it into uCRM's quotation template
when they approve it (no plugin release is needed). Asked for on 19 Dec (`owner-decisions.md`): *"Yes, redesign it now
(Recommended)"*, with previews from sample data first.

**The file:** `dishnet-hybrid-sudan/ucrm_pdf_templates/quotation_uganda/template.html.twig` on the root branch, 502 lines,
sha256 `8b4f37c0feecb403b8c032233458a14e93eccba8e12c430b417aa2799dc3fe93`. It replaces the live template (v2, 425 lines,
`bac5646c071d…`, byte for byte the attached template-v6.zip). `template.css` is unchanged. The plugin release tree's own
copy (v1) is a different file and is not touched.

## What changed

**Page 1 only, plus clause 2.** Lines 1–226 of v2 were replaced by the design workflow's winning page 1 (design A, with
seven parts of design B and three corrections; the workflow's result, two designs and the judge's scoring, stayed in the
session's scratch folder). Pages 2–4 are v2's byte for byte, except clause 2's sentence for a quotation without tax lines,
which becomes Part FW's "All prices are inclusive of all taxes." (root docs/80 §FW.3.1).

The new page 1, top to bottom:
- the header, with "Date of issue … · Valid for 7 days";
- who the quotation is for and who it is from, with no empty lines; DishNet's phone, e-mail and website from uCRM's
  Organization;
- **one box with uCRM's own total**: "Total to pay now", and inside it the lines already in that total — the Regulatory
  Fee (one-time) and the first month (or first N months) of the plan — then, beside it, **"Then each month"** with the
  plan's monthly price. Subtotal, discount and tax lines appear in the box when uCRM has them;
- three cells: how to pay (bank transfer with the quotation number as the reference; the pay page for Airtel Money), how
  long it is valid, what happens next;
- every uCRM line in uCRM's order, the fee and the plan tagged;
- the bank details (spliced unchanged from v2) beside a payment-reference callout;
- the customer's notes (never the staff-only notes), a "Questions?" line, and the governed-by sentence.

Nothing on page 1 adds amounts up: every figure is uCRM's own text.

**When a kit has no Regulatory Fee line** (most kit quotations today), the box says "Quotation total" and adds: *"Not in
this total: the one-time Regulatory Fee that each Starlink kit carries, paid on top of the kit price. Please ask us for an
updated quotation before you pay."* A Flex quotation says neither "to pay now" nor "each month": its own agreement sets
its payments.

## How it was assembled

`assemble.py` (kept in the session's scratch folder) asserted, and would have exited non-zero otherwise: v2's sha256; the
page-1 text's sha256; each splice marker once as a whole line, resolved from v2's own lines (the people's and the bank's
details are never retyped); clause 2's old sentence once; no marker left; 502 lines; the PAGE 2 marker on line 304; and
from that marker on, the file equal to v2 apart from clause 2.

## The rehearsal (`scripts/harness/quotation-template/`)

- `render.php`: clause 2's sentence is Part FW's; page 1 is pinned by its own checks on every sample (every line in the
  items table, uCRM's total and every tax line in the box, the discount exactly when there is one, the bank account once,
  the payment reference, the pay page, the validity, "Inclusive of all taxes." exactly when uCRM has no tax line, words it
  never says, the staff-only notes never, no citation, no empty line, balanced HTML); from the PAGE 2 marker on, every
  sample must be byte-identical to the baseline's apart from the listed T&C changes. Eight new samples (26 in all) cover a
  full kit quotation, a misspelt "Monhtly" unit with Support Charges, three months prepaid, a discount and VAT, a WhatsApp
  lead with staff-only notes, an empty organization record, a kit without a fee line and a twelve-line quotation.
- `rehearse.sh`: thirty-seven weakened copies, nine of them on page 1, each failing by the check that guards it.

## Known limits (from the judge's review)

- Which line is the monthly plan is read from its unit ("month", "Monthly", the "Monhtly" spelling), or, with no unit,
  a speed in Mbps in its label. A plan line with neither gets no "Then each month".
- "Then each month" prints the plan line's price, which equals what uCRM bills only while staff keep the plan products
  priced as billed.
- That uCRM's total includes the first month is inferred; no real uCRM PDF total has been recorded.
- A quantity of 2 or more on a plan line is read as months paid in advance.
- The bank details, the pay-page link and the 7-day validity are still typed in the template.
- uCRM's own wkhtmltopdf options are unknown, so how full page 1 is in uCRM's PDF is estimated (about 60% for five
  lines), not measured.

## Questions for the owner (asked with the previews, 19 Dec): ANSWERED — each as recommended (`owner-decisions.md`), so the template stands as built

1. A kit quotation without a Regulatory Fee line: show the "Not in this total" note? (Recommended: yes, without the
   amount, which uCRM cannot give the template.)
2. Ways to pay: is the pay page enough for Airtel Money? Do you take cards? (Recommended: the pay page; no card mention,
   since nothing on the website offers cards.)
3. Is the phone number in uCRM's company settings the one customers should call or WhatsApp?
4. Is every quotation paid in full before delivery or installation, and does a quantity of 2 or more on a plan line
   always mean months paid in advance?

## Loading it into uCRM (no plugin release needed)

The template in use is the `template-v6.zip` the owner sent on 15 Dec, byte-identical to the repository's v2
(`bac5646c071d…`, `owner-decisions.md`). So the new ZIP is uploaded whole; nothing needs pasting.

1. Upload `template-quotation-uganda-2026-12-19.zip` in uCRM's quote templates (beside the invoice templates). If asked
   for a name: "Quotation Uganda — new page 1 (19 Dec)".
2. Give it to the organization as its quote template, replacing the current one.
3. The proof is the next real quotation. Its PDF should have:
   - 4 pages, page 1 starting with the black box "Total to pay now" (or "Quotation total" when a kit has no Regulatory Fee
     line, with the "Not in this total" note);
   - page 2 unchanged, except clause 2 reading "All prices are inclusive of all taxes." when uCRM has no tax line;
   - pages 3–4, the Service Agreement, unchanged.

   `php tools/pdf_template_doctor.php --quote <id> --keep` keeps the PDF to open. **Do not make a test quotation for a
   real customer**: every new quotation goes to the client on WhatsApp.
4. To go back, give the previous template back to the organization; if it is no longer in uCRM's list, upload
   `template-v6.zip` first.

The ZIP is built like uCRM's exports (`template.html.twig`, then `template.css`, deflated, at a fixed timestamp), and was
sent to the owner on 19 Dec; it is not committed:

| File | sha256 |
|---|---|
| `template-quotation-uganda-2026-12-19.zip` | `680116084b273cfbaf91d257e71f6ffb0cf46074042d5a131b905f2cc0829afc` |
| — its `template.html.twig` | `8b4f37c0feecb403b8c032233458a14e93eccba8e12c430b417aa2799dc3fe93` |
| — its `template.css` (unchanged) | `654e406a5ebccb0fe44b059bf45170890b69f3e8190e1fbb7aedf825748c846e` |
