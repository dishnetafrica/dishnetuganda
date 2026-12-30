# Part QP and the quotation PDF template: the owner's decisions

## 19 Dec (asked in plain words, after the Regulatory Fee interim)

The owner asked: *"now can we make one html temple which get value from ucrm and send customer as pdf does it make sense
as we are sending message and some time message doesnt read by customer how do you see make some better html template"*.

| Question as asked | Answer |
|---|---|
| Redesign uCRM's quotation PDF template now, alongside the Part FW build? Previews with sample data first; the owner pastes the approved version into uCRM; no release. | **"Yes, redesign it now (Recommended)".** Start from the repository's template, keep its terms and Service Agreement pages, make page 1 clearer (one total box with the Regulatory Fee line, then the monthly price, payment details, validity), read phone and e-mail from uCRM's organization. |
| The template file attached on 15 Dec (template-v6.zip): is it the live template, and may it be opened? | **"Yes, open it".** Opened once, into its own scratch folder, then deleted. Measured: its two files are **byte-identical** to `dishnet-hybrid-sudan/ucrm_pdf_templates/quotation_uganda/` as committed at `c3c2969` (zip sha256 prefix `0863d8396758`, `template.html.twig` `bac5646c071d`, `template.css` the same bytes). Nothing from it was written anywhere else. |
| Part QP's 16 open decisions (docs/79 §QP.3), each with a recommended answer: accept all? | **"Accept all recommended".** QP-D1 to QP-D16 are DECIDED as recommended in docs/79 §QP.3. QP is built after 5.18.109 and re-mapped on it (docs/79 §QP.7); A-19 moved Parts L, N and XT, which QP touches, to a later release, so QP's place in the order is settled when it is built. |

## 19 Dec (later): the four questions on the new quotation page 1 (`v3-page1.md`), asked with the previews

| Question as asked | Answer |
|---|---|
| A Starlink kit quoted without a Regulatory Fee line: add "Not in this total: the one-time Regulatory Fee that each Starlink kit carries, paid on top of the kit price. Please ask us for an updated quotation before you pay." under the total? | **"Yes, without amount (Recommended)".** The note shows, with no amount: uCRM cannot give the template the amount, and a typed one would go stale |
| Ways to pay besides bank transfer | **"Pay page only (Recommended)".** The PDF points to dishnetuganda.com/pay; no merchant ID, no mention of cards |
| The phone from uCRM's company settings (Organization) in the footer and the "Questions?" line: the number customers should call or WhatsApp? | **"Yes, use uCRM's number"** |
| "Total to pay now — paid in full before delivery or installation is scheduled", and a plan quantity of 2 or more read as "First 2 months": both always true? | **"Yes, both true (Recommended)"** |

Each answer keeps page 1 as built: nothing in the template changes.
