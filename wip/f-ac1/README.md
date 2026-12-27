# F-AC1 — the balance read backwards (a live defect of 5.18.108)

On this business's uCRM a **negative** client `accountBalance` is what the customer owes (measured live on 26 Sep 2026:
root docs/37 §B and §I). Five readers read it the other way round: DishNetTools::getAccount's owes/in_credit and the
prompt's ACCOUNT block (the accounts line's assistant), CustomerDataTools' get_my_balance, the older WhatsApp path's
fixed balance answer, and the staff Inbox chat header — and a sixth found while drafting, the staff collect-payment
screen (tabs/sales/collect_payment.php). Root docs/82 §AC.16; wip/design-account-answer/review-1.json `f_ac1`.

**Drafted, not applied** (`wf_40c86bff-7a9`, read-only): `BalanceSign.php` (one shared rule: owes = below -0.01,
in credit = above 0.01, clear between — the readers' own threshold, so only the direction changes),
`test_balance_sign.php` (every reader for an owing, an in-credit and a clear fictitious client; nine weakened copies),
and `edits-d8aa5ce.txt` (19 anchored edits on the release line, each found once). Checked in memory on d8aa5ce: 43 of
43 cases, 9 of 9 copies caught; php -l clean. Where it ships — inside 5.18.109 (a re-cut) or a release of its own — is
the owner's decision (AC-O15). Open: collect_payment.php's two labels; ShadowCompare's labels; get_my_balance's signed
amount; South Sudan's Inbox byte-identity test (J06) changes with the header.
