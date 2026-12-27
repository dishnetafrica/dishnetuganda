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
