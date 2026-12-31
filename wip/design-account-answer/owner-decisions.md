# Part AC (the account answer): the owner's decisions

Design: root `docs/82-uganda-account-answer-design.md` (draft 1, 27 Dec, not reviewed yet). Each question was asked in
plain words, with the design's recommended answer first.

## 27 Dec

| Id | Question as asked | Answer |
|---|---|---|
| AC-O1 | Part E (built, still off) gives every existing customer one fixed message, then staff — your choice of 28 Nov. With the AI now answering account questions, what should existing customers get? | **"AI answers everything"** — not the recommended answer. The AI handles existing customers on any topic, faults and complaints included. Part E's "one fixed message, then staff" is replaced, not narrowed; what still binds the company (a payment claim, a dispute, a waiver, more time, a refund, a downgrade or cancellation, another person's account) remains a hand-over (§AC.9, §AC.10). |
| AC-O3 | Before the AI shows someone their account, how sure must we be that the WhatsApp number is that customer's own? | **"Billing number only (Recommended)".** Only the phone uCRM already sends that client's invoice reminders to, and only if no other client has it; anyone else gets a colleague. |
| AC-O4 | May the AI tell a matched customer the money figures — what is to pay, each unpaid invoice, the last payment — without any further check? | **"Yes, show amounts (Recommended)".** |
| AC-O5 | What should the AI say a suspended customer must pay to reactivate? | **"Total of unpaid invoices (Recommended)".** The sum still to pay on unpaid invoices, shown only when it matches uCRM's own outstanding figure. |

**Still to ask:** AC-O2 (what happens until Part AC is built — 5.18.109's printed steps switch Part E on next, which
AC-O1 now runs against); AC-O6 to AC-O14 (the design's recommendations stand until asked).

**Consequences for the design (draft 2):** §AC.4.2 and the turn order of §AC.4.3 follow AC-O1 (b): the assistant
answers existing customers on every topic, with the account block where the identity rule holds; Part E's fixed reply
retires when AC ships; the never-do list and the hand-overs of §AC.9–§AC.10 stand unchanged.

## 31 Dec

The owner asked to start Parts E and U, the next of 5.18.109's printed steps (O-4, RD22). Before any command, AC-O2 was
put to them, as asked:

| Id | Question as asked | Answer |
|---|---|---|
| AC-O2 | Switching on Part E means every existing customer gets one fixed sentence and then waits for a colleague, on every line, until Part AC is built (tens of chats a day for staff). On 27 Dec you chose that the AI should answer existing customers on everything (Part AC), which retires Part E. Part U only adds each client's true standing (customer, former customer, lead) to the AI, so no paying client is treated as a prospect. Which should go on now? | **"Part U only (Recommended)"** — (a). Part U goes on now (H0b alone); Part E stays off, and its switch is refused on from the AC release (AC-D22). This re-decides U2 ("U together with E", root `docs/81` §Z.2) and leaves H0 untaken. |
| (Part U's check) | How should we check that Part U works? The printed test needs a uCRM test client holding a staff member's own phone, its test service activated, ended and deleted before uCRM's next invoice run, with uCRM's and the plugin's messages to that phone; or a read-only check, built first, that shows from real recent chats and live uCRM data how the AI will see each client, before and after the switch, creating nothing and messaging no one, but not showing the AI's actual reply. | **"Read-only check (Recommended)"** — `scripts/standing-readings.sh` (N-SU1 to N-SU5), run before Part U's switch and again after. |

**Still to ask:** AC-O4 and AC-O5 again, on the corrected rationale; AC-O6 to AC-O14, AC-O16 and AC-O17.
