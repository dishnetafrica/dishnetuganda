# Part XT — the owner's decisions (14 Dec 2026)

Put to the owner after draft 4, each with a recommended default; answered the same day. Their words, as written:

| # | Question (as put) | Owner | Decision |
|---|---|---|---|
| XT-D1 | When the tag is removed: should the AI start answering again only after a staff member presses "Release" on the AI setup screen? (recommended: yes; the alternative is automatic) | *"yes correct"* | **Staff release.** Nothing lifts a hold by itself. |
| XT-D2 | Phones written like `07…` in uCRM: read as Ugandan numbers? (recommended: yes; the alternative holds only numbers written with a country code) | *"i will go with your recommadnaton"* | **National form is read as Ugandan**, by Part X's own converter. A foreign number typed in national form is accepted as a known risk: its worst outcome is that a number gets no AI reply and staff are told. |
| XT-D3 | A scheduled re-check of every uCRM client as a backstop? (recommended: no — rely on uCRM's change notices, retries, a "Check this client now" button and the 2-hour alert) | *"yes correct"* | **No scheduled re-check of every client.** The tag reaches the plugin by uCRM's change notices, retries of failed reads, and the staff button; staff are alerted when reads keep failing for 2 hours. |
| XT-D4 | What a tagged client gets: exactly what the manual list (Part X) does today? (recommended: yes) | *"i go with your recommadnation"* | **Exactly Part X's effect**: no AI reply, voice acknowledgement, follow-up, quote chase, offer or win-back; invoices, receipts and reminders still go; staff are told when the number writes in. |

Consequence recorded for the build: if the reading of whether uCRM sends a change notice when a tag is added (N-XT5)
shows it does not, the design has no way to learn of a tag except the staff button — that goes back to the owner before
anything is built.
