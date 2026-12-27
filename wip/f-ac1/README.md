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

## The reader sweep, 27 Dec (`wf_850110b6-fda`, read-only; `sweep.json`)

Two independent searches across every file type (one from where the balance is read, one from where a sign is judged),
then a critic that reconciled them and chased each gap. **Eight live backwards readers in the plugin**, all
byte-identical at `3767406` and `d8aa5ce`, none tenant-gated:

| # | Where (at 3767406) | Who sees it |
|---|---|---|
| 1 | `lib/DishNetTools.php:263-264`, getAccount's owes/in_credit | the external assistant through `ai_tools.php`, when its token is set |
| 2 | `lib/DishNetAiBrain.php:1918-1921`, the ACCOUNT block | the model on the accounts line, then the customer |
| 3 | `lib/CustomerDataTools.php:382-389`, get_my_balance | the model on the older auto-reply AI path (Claude only); the shadow compare logs |
| 4 | `lib/WaAutoReplyService.php:542-559`, accountsBalance | customers on the older accounts auto-reply |
| 5 | `tabs/engage/wa_inbox.php:349-368`, the Inbox chat header | staff |
| 6 | `tabs/sales/collect_payment.php:929-967, 991-1009`, the search labels and the selected card | staff collecting money |
| 7 | `pwa/support.html:758-770`, the support app's CRM bar (`wa_crm_client_info`) | staff in the support app |
| 8 | `pwa/support.html:1046-1081`, the support app's customer-360 sheet (`wa_customer_360`) | staff in the support app |

7 and 8 were found by Review 3 of docs/82 (AC3-C1) and confirmed by the sweep; `notes.json`'s "wa_customer_360 has no
in-repo reader" is wrong. The JavaScript readers should draw a server-computed state, never the raw number.

**Not live, recorded:** `lib/GptWaClient.php:197-241` (dormant: its callers pass a minimal context) and
`lib/ClaudeWaClient.php:321-373` (dead: the context is stripped first) label a signed value "Outstanding balance". Outside
the plugin, `dishnet-ai/` (an older fork, not in the production plugin list, docs/55:206), `hybrid-plugin/` (a staging
copy) and the root `dishnet-hybrid-sudan.zip` (a 5.2.3 build) carry copies of readers 1 and 2. None is reached by the
fix; any of them would re-seed the defect if installed. **The records disagree on `dishnet-ai/`:** the root CLAUDE.md
calls it a plugin running on the DishNet server, docs/55:206 says it is not in the production listing. If it is
installed, readers 1 and 2 are live there too. To confirm on the server.

**Right, not defects:** every reader of `accountOutstanding` (always positive when owed): the webhook's suspension skip,
the resume e-mail and the postpone line (`webhook.php:1920-1925, 2226-2236, 2327-2329`), and the three uCRM e-mail
templates. The negative-as-owed readers of `accountBalance` listed in docs/82 §AC.16 stand.

**New, and the fix must cover it (F-AC11 in docs/82, sign-independent; first written here as F-AC4, an id docs/82
already uses): a failed uCRM read shows as "clear".**
`includes/api/api_whatsapp.php:378, 939` default the balance to 0, so the Inbox, the support app's bar and its 360 sheet
show "clear" when the live read failed; and `WaAutoReplyService.php:675-681` keeps the index row when the live read
fails, so `:542` reads 0 and the customer is told the account is clear. `BalanceSign::state()` keyed on the number alone
would still say "clear" there: the fix needs an UNKNOWN state carried from the read, never inferred from 0.

**Probably not rendering on Uganda (to confirm on the server):** where `client_search_index` is the structured table
(migrations 054/074), the index has no `bal` and no `search` key, so reader 6's search labels and `customer_lookup`'s
list colour read nothing, and `c.search.indexOf` throws (`collect_payment.php:930`; `customer_lookup.php:248`).

**Tests that pin the backwards direction and change with the fix:** `tests/test_ai_brain.php:150, 154`;
`tests/test_brain_customer_tools.php:180, 194-195`; `tests/test_customer_data_tools.php:109`.

**Still open:** South Sudan's sign has never been read (N-AC18 reads it before the fix reaches that server); whether the
external assistant's token or the older paths are on in production; whether `customer_lookup.php:315`'s fallback field
exists and which way it runs.
