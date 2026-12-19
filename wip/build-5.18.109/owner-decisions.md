# 5.18.109: the owner's decisions during the build

## 19 Dec, after the re-map (PLAN.md §3.3, asked in plain words)

| Id | Question as asked | Answer |
|---|---|---|
| O-3 | A new customer, known only by their phone number, replies YES to the assistant's quotation (or says they have paid). Should the system also save them as a lead at that moment (and, with the uCRM lead sync on, create their uCRM client "Customer")? | **"Yes, save the lead (Recommended)".** QF's reviewed order stands (docs/77 M18, QF71, MQF27): `captureContact()` and its emit before `quotationYesTurn()`. |
| O-2 | After a YES or payment hand-over, should the assistant still ask for name and email on a later reply? And while its own quotation waits for a YES (72 h)? | **"No, in both cases (Recommended)".** Part N gains item 7c: no `cq_yes` row in the conversation, and no `cq` row younger than `connection_quote_yes_hours`. |
| O-1 | Should Part S's same-day reminder go about 3 h after a customer goes quiet while they hold the assistant's own quotation ("Reply YES", 72 h)? | **"Wait for the 72 hours (Recommended)".** The skip is in the run, before the model call, keyed on the newest `cq` row younger than `connection_quote_yes_hours`; Uganda only; with its own case and weakened copy. |
| O-7 | If a priced reply also asked for name and email (Part N), should Part H's "Hi" still be sent? | **"No Hi on that reply (Recommended)".** A turn that appended N's question writes no `wa_price_hi` row. M6 builds the write; M7 adds this clause (A-14). |
