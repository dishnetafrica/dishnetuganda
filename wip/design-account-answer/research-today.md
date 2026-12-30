# An existing customer on WhatsApp: what the plugin does today (read-only measurement)

## 0. Where the code was read

- **`R:`** means `dishnet-hybrid-sudan/` at the release commit `d8aa5ce` (5.18.109, `R:manifest.json:8`). It is checked out at `/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/b109/dishnet-hybrid-sudan/`.
- **`W:`** means `R:workers/AiReplyWorker.php`.
- **`H:`** means `/home/user/dishnetuganda/dishnet-hybrid-sudan/` at HEAD `f369cdb`. HEAD is the development branch, and it carries this plugin at manifest 5.18.98 (`H:manifest.json:8`). It has no `lib/ExistingCustomer.php`, no `lib/CustomerStanding.php` and no `liveServices()`. Its identity rule is the same one: `H:lib/DishNetTools.php:577` calls `CustomerIdentity::same`.
- **Live is 5.18.108.** I compared `git show release/5.18.108:…` with `d8aa5ce`:
  - **Byte-identical:** `lib/CustomerIdentity.php`, `lib/CustomerDataTools.php`, `lib/UcrmCustomerDataGateway.php`, `lib/Handover.php`, `webhook.php`, `lib/CustomerAccountService.php`.
  - **Changed in 5.18.109:** `lib/DishNetTools.php` (+`liveServices`/`strictServiceRows`), `lib/BrainContext.php` (`standing`), `lib/DishNetAiBrain.php`, `W:` and `lib/AlertService.php`.
  - So everything below is live behaviour, unless it is marked **(5.18.109, off)**.
- Root `docs/…` and `wip/…` are read at HEAD.

## Short answer

1. **Identity.** A WhatsApp number becomes one uCRM client only on an exact match of the last 9 digits, plus the country code when both numbers state one. When two clients match, the result is "ambiguous" and the assistant discloses nothing. Leads and clients are matched alike. The match reads one phone per client from a local index, and falls back to uCRM only when the index finds nobody.
2. **What the model knows about the account, by number:**
   - On sales it knows only the customer's name, a lead/customer label and whether they have a live service.
   - On support it knows plan names, raw status numbers and "active until" dates. It sees no money.
   - On accounts it knows the balance, one invoice and the last payment.
   - **No number** tells the model the total pending, every unpaid invoice, the price of the plan the customer pays, why a service is suspended, or what reactivation costs.
3. Existing customers write to **support**, about 40–80 messages a day in linked chats. The accounts number had no inbound messages in 14 days (root `docs/81…:3812, 3820`). So the one number that has balance data receives no traffic.
4. **An allow-listed account tool layer is already built.** `CustomerDataTools` answers balance, plan with price, service status, latest invoice and last payment. The in-process assistant does not use it. It is used only by the older WASender/WhatsML auto-reply path and by a shadow comparison that is off by default.
5. **Part E (5.18.109, off)** goes the opposite way to the new request. Every client with an active or suspended service gets one fixed sentence, and staff are alerted; the assistant never answers them. This is the owner's decision E1 of 28 Nov.
6. **The repository contradicts itself** on three facts an account answer depends on: the sign of `accountBalance`, the numbering of invoice statuses, and the labels for service statuses. Only the server can settle them (§6).
7. **Reactivation.**
   - The plugin's own Uganda wording says there is **no reconnection fee**, and that the amount which resumes service is the sum of the unpaid invoices' `amountToPay`.
   - Whether Uganda is actually configured as prepaid (`billing_model`) has never been read on the server.

---

## 1. How an inbound WhatsApp number is matched to a uCRM client

### 1.1 The assistant's path (every number, every turn)

`W:568-581` calls `DishNetTools::identifyCustomerByPhone($phone)` once per turn. The steps (`R:lib/DishNetTools.php:67-139`):

| Step | What is compared | Evidence |
|---|---|---|
| Fewer than 9 digits | An error, "too short to identify safely" | `:69-72` |
| 1. The local index (`client_search_index`) | Each row's **single** `phone` field against the incoming number, through `CustomerIdentity::same` | `:79-87`, `:618-625` |
| 2. uCRM, **only if step 1 matched nobody** | `clients?phone=<last 9>&limit=10`, then `clients?search=<last 9>&limit=10`. It compares **`contacts[].phone` only** | `:89-110` |
| Result | 0 matches is `no_match`. More than 1 distinct client is `ambiguous`, never a guess. Exactly 1 re-reads `clients/{id}` and normalises it | `:112-138` |

**The comparison rule** is `CustomerIdentity::same` (`R:lib/CustomerIdentity.php:105-117`):
- Both numbers need at least 9 digits.
- The last 9 digits must be **equal**. This is not a suffix test.
- Where both numbers carry a country code, the codes must agree. A trunk `0` is not treated as a country code (`:88-97`).

The plugin's own comment explains why this replaced a plain last-9 test: a +256 and a +211 number that share nine digits (`R:lib/DishNetTools.php:595-617`).

**The emergency switch.** `tools_legacy_phone_match` restores suffix matching in both directions (`R:lib/DishNetTools.php:74, 620-622`). Its manifest text warns that this "can identify the WRONG customer and disclose their balance" (`R:manifest.json:124-128`).

**What the index holds.** `buildSearchIndex` stores **one phone per client** (`R:cron_sync.php:467-477`; `R:lib/ClientSearchIndex.php:74-82`). It takes the first contact's `phone`, else that contact's `phones[0].number`, else the client-level `phone`/`mobile`.
- **Columns:** `id, name, phone, phone_norm` (the last 9 digits), `service` (plan names), and the flags `email, is_lead, is_archived, is_active, client_type, has_service, has_invoice` (`R:migrations/054_sqlite_state_tables.sql:50-57`; `R:migrations/074_client_search_index_flags.sql:7-13`). There is **no balance column**.
- **Who is in it:** leads are included; nothing filters them out.
- **How it is fed:**
  - the delta sync of "the first 100 clients of uCRM's own order" on each master run (`R:main.php:443-446`);
  - the webhook's upsert on `client.add`/`client.edit` (`R:webhook.php:928`);
  - `ClientInvoiceCacheRefresher` (`R:lib/ClientInvoiceCacheRefresher.php:216`).

**What each outcome does in the worker:**
- **Identified.**
  - The conversation is linked with method `ai_identified` (`W:595-601`).
  - The id goes to `turnIds` for the guard's audit (`W:623`).
  - The history replays only within this identity (`W:690-706`).
- **Ambiguous.**
  - `markIdentityAmbiguous` is set, so proactive follow-ups refuse to send (`W:602-615`).
  - The prompt says *"This number matches MORE THAN ONE customer … Ask for their full name or account number. Reveal nothing until then."* (`R:lib/DishNetAiBrain.php:1687-1691`).
- **A lookup error.** It is logged and treated as not identified (`W:569-572`).

**Never read back into identity:**
- A name or account number the customer types. The worker has no such path; only the prompt asks for it.
- A staff-made link on the conversation. `crm_client_id` and `crm_link_method` are written (`R:lib/ConversationService.php:380-385, 402-412`), but identity is resolved fresh from the phone every turn (`W:567-593`; comment `W:696-700`).
- So an ambiguous caller, or a customer writing from a number uCRM does not hold, stays "not identified" for the assistant **even after staff link the chat**.

### 1.2 Part E and Part U (5.18.109, both off)

- **Part E** uses the same turn identity (`W:2955`) and refuses an ambiguous one (`W:2956`).
  - It takes the services list `buildContext` read, if it is well-formed. Otherwise it makes its own strict read with timeouts of 3 s to connect and 5 s in total (`W:2959-2969`; `R:lib/DishNetTools.php:188-213`).
  - A client counts as "existing" with at least one service at status **1 or 3** (`R:lib/ExistingCustomer.php:26, 143-150`).
- **Part U** reads uCRM's own lead flag: `_raw.isLead`, or `_raw.is_lead` on an index-row fallback, and **never** `clientType` (`R:lib/CustomerStanding.php:46-52`).
  - It gives one of six standings, computed from the services (`:55-66`).
  - Today's label, by contrast, is `is_lead = isLead OR clientType == 1` (`R:lib/DishNetTools.php:641`). That is how paying clients are labelled "Prospect" (root `docs/81…` §Z.2.1).

### 1.3 Every other matcher in the plugin (none feeds the in-process assistant)

| Path | Purpose | Rule | Several clients? | Evidence |
|---|---|---|---|---|
| `CustomerIdentity::resolve` | Identity for the **older** WhatsApp auto-reply (`WaAutoReplyService::lookupCrmClient`). It serves the WASender webhook and the WhatsML poll, gated by `wa_bot_enabled`/`wa_auto_reply_enabled` | It reads **both** the index and uCRM (`limit=25`), and **all** phone fields (client `phone/mobile/telephone` and each contact's `phone/mobile`) | Ambiguous, never first-wins | `R:lib/CustomerIdentity.php:127-213`; `R:lib/WaAutoReplyService.php:665-668`; `R:wa_webhook.php:216-224`; `R:cron_wa_sync.php:193-205`; `R:lib/WaMessageProcessor.php:123` |
| `KycCrmSync::crmClientsWithPhone` | Before creating a uCRM client from a KYC form | Last-9 equality, **no country check**: the index `phone_norm`, the index rows, then uCRM `clients?search=` contacts | Any hit stops the creation for staff review; nothing is disclosed | `R:lib/KycCrmSync.php:181-195, 560-596` |
| Webhook `client.add` duplicate alert | Tells an admin that a new client shares a phone | Last 9, first hit | It alerts; it does not resolve | `R:webhook.php:937-965` |
| `api_public.php` `customer_context` | The n8n sales-bot endpoint, behind `webhook_secret` | Last 9, **first row wins** (`LIMIT 1` / `break`), no country check, no ambiguity. It returns a name and, when the row carries them, plans, status and balance | Picks one | `R:includes/api/api_public.php:35-121` |
| `ai_tools.php` | HTTP tools for the external brain (`shopbot_ai_url`). It is off unless `ai_tools_token` is set | `identify_customer` uses the assistant's rule. **But `account`/`invoices` accept any `client_id`**: the header's rule that the id must come from `identify_customer` on the same phone is not enforced in code | — | `R:ai_tools.php:20-30, 59-75, 86, 117-130` |
| `LeadMatcher` | The plugin's own `leads.json`, not uCRM | Last 9, first open lead wins | First wins | `R:lib/LeadMatcher.php:27-49` |
| `EmailCustomerMatcher` | E-mail only | Exact address, then company domain (free-mail domains never count), then a name in the text. Only "exact" is certain | First hit per grade | `R:lib/EmailCustomerMatcher.php:31-80, 105`. E-mail drafts get only the name and `isLead`, and only when certain: `R:lib/InboundMailWorker.php:263-275` |
| `UcrmClientTarget` | **Not a matcher.** It picks the organisation and custom fields when the plugin creates a client | — | — | `R:lib/UcrmClientTarget.php:7-41` |
| `PhoneNumber` | **Addressing, not lookup.** "ca_phone_normalize() (the last nine digits) stays the index key" | `ca_phone_normalize` strips leading zeros, then takes the last 9 | — | `R:lib/PhoneNumber.php:4-27`; `R:includes/api/api_customer_app.php:41-45` |
| The sibling `dishnet-ai/` | Its own `DishNetTools::phoneMatches` | Last-9 equality, **no country check** (the rule the hybrid plugin moved away from) | Ambiguous | `dishnet-ai/lib/DishNetTools.php:29, 403-412`. Its manifest warning: `dishnet-ai/manifest.json:124-128`. `dishnet-ai/lib/` has **no** `LeadMatcher.php`; the `LeadMatcher` is the hybrid plugin's |

**No identity cache.** Each turn reads the index and, if needed, uCRM live.

### 1.4 Matching gaps measured from the code

- **A second contact's number.** The WhatsApp number may sit on a client's **second** contact, or in a contact's `phones[]` beyond the first. Then the index misses it, and the uCRM fallback finds it only if no index row matched at all (`R:lib/DishNetTools.php:90`).
  - If client A holds the number on its first contact and client B on a second one, the turn is **identified as A, not ambiguous**.
  - The older path's `resolve()` would call this ambiguous.
- **Phone fields the fallback skips.** It compares `contacts[].phone` only: not the client-level `phone`/`mobile` and not contact `mobile` (`R:lib/DishNetTools.php:99-105`). `resolve()` reads all of them.
- **A short fallback list.** The fallback asks for at most 10 rows (`:94, 96`), where `resolve()` asks for 25.
- **A lead is matched like a client.** Only the label differs (`R:lib/DishNetTools.php:641`).

---

## 2. What account data the plugin reads from uCRM, and where

`CrmApiClient` is a generic `get(path)` against `{ucrmLocalUrl}/api/v2.1/`, using `X-Auth-App-Key` (`R:lib/CrmApiClient.php:16-21, 72-78, 87`). The endpoints live in the callers.

| Reader | Endpoints and fields | Tenant and switch | Reaches the assistant? |
|---|---|---|---|
| `DishNetTools::getAccount` | `clients/{id}` → `accountBalance` (or `balance`), with `owes = balance > 0.01` and `in_credit = balance < -0.01`. `invoices?clientId&statuses[]=1&statuses[]=2&limit=1`, falling back to **any** invoice `limit=1` → `number`, `total`, `amountToPay`, `dueDate`, `status`. `payments?clientId&limit=1` → `amount`, `createdDate`. **No order parameter** on either `limit=1` read | No tenant gate. Accounts number only, identified and unambiguous (`W:677-682`) | Yes, as the ACCOUNT block (§3). `R:lib/DishNetTools.php:293-318, 656-711` |
| `getCustomerServices` / `liveServices` (5.18.109) | `clients/{id}/services` → `name`/`servicePlanName`, `servicePlanId`, `status`, `activeTo`, plus the full row as `_raw` | No tenant gate. Read on sales (for `has_service`) and on support (as THEIR SERVICES) | Yes. `W:628-660`; `R:lib/DishNetTools.php:158-213` |
| `getInvoices` | `invoices?clientId&limit=N` | Only `ai_tools.php` calls it | No. `R:ai_tools.php:127-130` |
| `CustomerDataTools` + `UcrmCustomerDataGateway` | `clients/{id}`: status (Lead / Active / Suspended from `isActive`), `accountBalance`, `currencyCode`. Services: plan, `totalPrice`/`price`, `currencyCode`, status code, `activeTo`. `invoices?clientId&limit=5` (**no status filter, no order**; `due = total − amountPaid`). Last payment: amount, date, method | The tools read nothing from the context or the model; the customer id comes only from the server. `BRAIN_TOOLS` = balance, plan, service status, latest invoice, last payment | **Not in the in-process brain.** `DishNetAiBrain` sends no `tools` (`R:lib/DishNetAiBrain.php:2027-2048`). Used by the older `WaAutoReplyService` + `ClaudeWaClient` (`R:lib/WaAutoReplyService.php:1144-1200`; `R:lib/ClaudeWaClient.php:161-237`), and by the shadow compare behind `ai_shadow_compare`, off by default (`W:846-886`). `R:lib/CustomerDataTools.php:142-183, 292-464`; `R:lib/UcrmCustomerDataGateway.php:36-140` |
| `InvoiceReminders` | `invoices?statuses[]=1&statuses[]=2` (skips statuses 0, 3 and 4), `invoices/{id}` for a fresh `amountToPay`, `clients/{id}`, `clients/services?clientId&status[]=1` | **Uganda only** (`NotifyGate::REMINDERS` → `StaffJobsGate`). Overdue tiers are suppressed when `billing_model = prepaid` | No; reminders to customers. `R:lib/InvoiceReminders.php:45-49, 66-170`; `R:cron/customer_reminders.php:33-36`; `R:lib/NotifyGate.php:54-69` |
| Webhook `service.suspend` | `clients/{id}`: `accountOutstandingRaw`/`accountOutstanding`. `invoices?clientId&statuses[]=1&statuses[]=2&limit=10`, summing `amountToPay` as the **"Amount to resume"** | The prepaid wording applies only when `REMINDERS` (Uganda) **and** `billing_model = prepaid` | No; WhatsApp and e-mail to the customer. `R:webhook.php:507-523, 1921, 1990-2018`; `R:lib/CustomerEmails.php:416-456` |
| Webhook `service.activate`/`unsuspend`/`suspend_cancel`/`postpone` | `clients/services/{id}`, `clients/{id}`: outstanding, and the postpone date under three guessed field names | Both tenants | No. `R:webhook.php:2096-2240, 2310-2335` |
| Overdue ladder (`OverdueDunningHelpers`, `cron_overdue_email.php`) | `clients/{id}`, `invoices/{id}` | Refuses on `billing_model = prepaid`. The comment says "Uganda is PREPAID … no reconnection fee applies", and that absent means postpaid ("the Sudan install") | No. `R:lib/OverdueDunningHelpers.php:36-57, 98-107`; `R:cron_overdue_email.php:140-146` |
| `CustomerAccountService` | The caches `ucrm_clients/invoices/invoice_payments/services_cache.json`, with live fallbacks `clients/{id}` and `clients/services?clientId&limit=100`. Computes outstanding and overdue per currency | No tenant gate. The customer app/portal (`R:includes/api/api_customer_app.php:991, 1010, 1029`) and `tools/account_doctor.php` | No. `R:lib/CustomerAccountService.php:59-148, 177-262, 304-345` |
| Inbox chat header (`wa_crm_client_info`) | `clients/{id}` → `accountBalance`, `isLead`; `clients/{id}/services` | Staff | No. `R:includes/api/api_whatsapp.php:375-397` |
| `crm_client_inspect`, `crm_check_settings` | A client's services (with `raw_keys`), its last 5 invoices (with items and `raw_keys`), `accountBalance`, `accountOutstanding`. The settings probe tries `billing`, `suspend` and `options` | Staff diagnostics | No. `R:includes/api/api_crm_misc.php:1761-1908`; `R:includes/api/api_notifications.php:260-323` |
| `ReportingService` | Caches; `invoices?limit=1` and `clients?limit=1000` probes | Management screens, no tenant gate | No. `R:lib/ReportingService.php:180-460` |
| `RechargeService` | **No uCRM customer read**: retailer wallet top-up requests | — | No. Its header; the only "CRM" match is a comment at `R:lib/RechargeService.php:287` |
| `SspAdvanceService` | **No uCRM read**: field-staff cash advances in South Sudanese pounds | — | No. `R:lib/SspAdvanceService.php` header; no `crm` reference |

### 2.1 Contradictions inside the repository (an account answer cannot be built until they are read)

1. **The sign of `accountBalance`.**
   - **Positive means owed in:**
     - `getAccount` (`R:lib/DishNetTools.php:310-311`);
     - the accounts prompt, "OWED by the customer" (`R:lib/DishNetAiBrain.php:1969-1973`);
     - `CustomerDataTools::get_my_balance` (`R:lib/CustomerDataTools.php:382-390`);
     - the older balance reply (`R:lib/WaAutoReplyService.php:542, 553-557`).
   - **Positive means credit (negative means owed) in:**
     - `R:webhook.php:449` (`// positive = credit`);
     - `R:cron_wallet_sync.php:15-18` ("negative accountBalance = retailer owes DishNet");
     - `R:includes/api/api_retailer.php:792-800` (a negative balance becomes the amount due).
   - Both cannot be right for one uCRM. If the second is right, the accounts number tells an owing customer they are "in CREDIT".
2. **Invoice status numbers.**
   - **0 draft, 1 unpaid, 2 partially paid, 3 paid, 4 void** in `R:includes/api/api_crm_misc.php:1802-1805`. The unpaid readers use statuses 1 and 2 (`R:lib/InvoiceReminders.php:68, 99`; `R:lib/DishNetTools.php:689-691`; `R:webhook.php:510`).
   - **1 draft, 2 unpaid, 3 partial, 4 paid, 5 void, 6 overdue** in `R:lib/CustomerAccountService.php:206-216`.
   - Under the first map, the portal's `billing()` would class unpaid invoices as drafts and **leave them out of "outstanding"** (`:211, :230`).
3. **Service status labels.**
   - Production reads code 1 as "ACTIVE" and code 2 as "ENDED"; **code 3 has never been observed** (root `docs/81…` §Y.9; `wip/build-5.18.109/owner-decisions.md:66-70`).
   - The plugin's own maps disagree:
     - `R:includes/api/api_whatsapp.php:390` reads 2 as "Suspended" and 3 as "Ended";
     - `:134, :977` read 5 as "Suspended";
     - `CustomerDataTools` and `CustomerAccountService` read 3 as suspended (`R:lib/CustomerDataTools.php:335-338`; `R:lib/CustomerAccountService.php:329-331`).
4. **"Latest" invoice and "last" payment.** Both are `limit=1` with no `order`/`direction` (`R:lib/DishNetTools.php:691-692, 702`; `R:lib/UcrmCustomerDataGateway.php:83`). Other readers pass `direction=DESC` explicitly (`R:cron_crm_payment_gap.php:54`; `R:cron_crm_payment_reconcile.php:108`). Whether uCRM's default is newest-first is unverified.

---

## 3. What the AI's prompt receives about a known customer today

The sales number is on the `BrainContext` contract. **Support and accounts still pass the "legacy" context whole** (`W:747-798`; `R:lib/BrainContext.php:354-376`, "migration debt … B3.5 support migrates, then accounts").

| Number | What the prompt carries for an identified customer | Evidence |
|---|---|---|
| **Sales** | `CUSTOMER: Name`; `Status: Prospect, not yet a customer` / `Existing customer` (from `is_lead`); `Service: has a live service` / `none active yet — sign-up in progress` (from statuses 1 and 3). No plan, money or invoice: the contract's `customer` keeps only `name, is_lead, has_service[, standing]`, and lists account/invoice/services under `NEVER_PRESENT` | `W:628-651, 770-796`; `R:lib/BrainContext.php:66-69, 116-136, 174-190`; `R:lib/DishNetAiBrain.php:1717-1733` |
| Sales posture | Existing: *"service mode … If they report any problem (slow, down, offline, billing) … ask at most one clarifying question, and [escalate]"*. In billing with no service: the sign-up posture | `R:lib/DishNetAiBrain.php:235-273` |
| Sales role text | *"You cannot see billing details. For billing or account questions, take the customer's name and what they need, then hand over to the team"* | `R:lib/DishNetAiBrain.php:1185-1187` |
| **Support** | Name and status line, plus `THEIR SERVICES: <plan> — status <n>, active until <date>`. No balance | `W:653-660`; `R:lib/DishNetAiBrain.php:1941-1954` |
| Support role text | *"If SERVICES shows the service is suspended or expired, that is a billing matter, not a fault — say so kindly and point them to accounts"* | `R:lib/DishNetAiBrain.php:1212-1213` |
| **Accounts** | `ACCOUNT: Balance <abs> OWED / in CREDIT / nothing owed`; `Latest invoice <number>, <amountToPay> due, due <date>`; `Last payment <amount> on <date>`. No services list (none is read on this number) | `W:677-687`; `R:lib/DishNetAiBrain.php:1965-1987` |
| Accounts role text | *"Only discuss the account in the DATA section … State amounts exactly as given. Never round, estimate or project. You cannot take payments or mark an invoice paid … Disputes, refunds and payments the customer says they already made: hand over"* | `R:lib/DishNetAiBrain.php:1189-1198` |
| Prospect rule (no identity) | *"If they ask about a balance, an invoice or a fault on 'my line', they may well be a customer on another number. Do not deny it; ask for the name or number on the account and [escalate]"* | `R:lib/DishNetAiBrain.php:538-540` |

**Part U (5.18.109, off).**
- One `Status:` line, from `existing / former / lead / registered / other / unknown`, replaces the Status and Service lines (`R:lib/DishNetAiBrain.php:46-56, 1721-1730`).
- On support, codes 1, 2 and 3 read as "active / ended / suspended" (`:58, 1945-1949`).
- A "former customer" posture appears on sales (`:240-244`).
- The owner decided U2: switch Part U on **together with** Part E (root `docs/81…` §Z.3).

### 3.1 Every rule that stops the model typing an amount, a plan or a promise

- **Absolute rules** (`R:lib/DishNetAiBrain.php:363-437`):
  - **Rule 1:** never invent a "product name, price … account balance, invoice, payment or service status". Each must come from DATA; otherwise check and escalate (`:366-369`).
  - **Rule 1b:** no URL, address or phone number unless it is word for word in DATA (`:375-380`).
  - **Rule 2:** a null field is unknown (`:381-382`).
  - **Rule 3:** prices are fixed; no discount (`:383-385`).
  - **Rule 4:** never reveal another customer's information (`:386-391`).
  - **Rule 5:** not confident → hand over (`:398-399`).
  - **Rule 8:** on-topic, Uganda (`:65-70, 434`).
- **Part K** (live quotation):
  - The rule is *"Never state a price, a total or a monthly figure"*.
  - The only exception: on accounts the ACCOUNT values may be stated, and *"how much do I owe"* is answered from ACCOUNT (`R:lib/DishNetAiBrain.php:740-762`).
- **Part Q / QF.**
  - The model writes `<<QUOTATION>>`; code builds every figure from uCRM rows and refuses rather than guesses (`R:lib/ConnectionQuote.php:3-25`).
  - The prompt says "Never type those figures yourself" (`R:lib/DishNetAiBrain.php:1110-1117`).
- **The output guard.**
  - Every amount must be a value in the context or an exact sum of listed one-time prices (`W:1187-1300`).
  - Identifier shapes (invoice numbers, kit serials, phone numbers) must be in the allowlist (`R:lib/ReplyPrivacyGuard.php:55-80`).
  - A failing reply is **replaced whole** by `SAFE_FALLBACK` (*"I'm not able to complete that one automatically. I've passed it to our team…"*), and the turn hands over (`R:lib/ReplyPrivacyGuard.php:31-37, 50-52`; `W:1028-1033`). A guard error fails closed.
  - Measured side effect: the permitted set walks `customer`, `services` and `account` whole (`W:1231-1233`). On support and accounts those legacy arrays carry `_raw` (the full uCRM client, service, invoice and payment rows: `R:lib/DishNetTools.php:173, 206, 649, 680, 708`). So there, every scalar of those raw records is a permitted value, even the ones the prompt never shows.
- **Reply length** is capped at 1,200 characters (`R:lib/DishNetAiBrain.php:43, 2238-2239`).

---

## 4. How a conversation is handed to staff, and what Part E does

### 4.1 The ordinary hand-over

`W:1896-1908` calls `Handover::escalate` (`R:lib/Handover.php:20-84`), which:
- sets `wa_conversations.state = 'needs_human'` (`:29-31`);
- queues a `wa.escalation` event (`:33-37`);
- sends an alert through `AlertService::handover` (`:43-47`). The text is *"🔴 DishNet: the AI needs a human for <phone> (<channel>) — <reason>. Open Engage → WhatsApp → Inbox."*, with a 30-minute cooldown per conversation. On a salesperson's own line that salesperson is told too, and the central copy goes unless `wa_handover_copy_central` is off (`R:lib/AlertService.php:96-137`);
- sends the customer the operator's holding line `ai_handover_message` once, if one is set (`R:lib/Handover.php:61-80`).

**In the Inbox,** `needs_human` shows as the red **"Needs Reply"** tab and tag (`R:tabs/engage/wa_inbox.php:191, 290, 342`). A watchdog re-alerts on unanswered chats (`R:lib/AlertService.php:326`).

**Numbers the assistant never answers:**
- **Part X's list** (`wa_no_ai`, migration 092) stops a listed number before anything else and alerts staff. It is Uganda only (`W:259, 2100-2112`).
- **Part XT** (the uCRM "No Auto Reply" tag) is **design only, not built** (root `docs/78…:3-8`).

### 4.2 Part E (5.18.109, built and OFF)

- **Where it runs in the turn:** after `buildContext` and the voice re-check, before Part QF's YES check and the model (`W:338-360`; `W:2950-3061`).
- **When it fires (C1–C5)**, all of these must hold:
  - Uganda and `existing_customer_enabled` (`R:lib/ExistingCustomer.php:57-65`);
  - a number in scope: sales lines always; support and accounts with scope `all`, the default (`:68-82`);
  - exactly one identified client (`W:2955-2956`);
  - at least one service at status 1 or 3 (`W:2972-2973`).
  - Any read or claim failure, and the assistant answers as before (E4).
- **The fixed reply** (`R:lib/ExistingCustomer.php:33`): ***"Thank you for contacting DishNet. Our customer care team will get back to you shortly."***
  - `existing_customer_reply_text` may replace it: at most 300 characters, and never containing an escalation word (`:88-102`).
  - It is sent once per conversation per window, 12 hours by default (`:105-108`). Inside the window nothing goes to the customer.
  - The window is armed by Part E's own claim, by a colleague's reply, or by another automated "a person will reply" message (`:173-207, 252-279`; `W:2980-2992`).
- **Staff side:**
  - The Inbox mark is `needs_human`, never written over `human_active` (`R:lib/ExistingCustomer.php:285-291`).
  - The alert reads *"👤 DishNet: <name> (+<number>), an existing customer, wrote on <line>. They were sent the fixed reply. Please answer them."* It has window, doubt and failed variants and a 3-hour cooldown, and names a live quotation's reference with no amount (`R:lib/AlertService.php:152-189`; `W:3152-3174`).
  - **No account data is read or shown** to the customer, and none is added to the alert.

**Why it was designed so: the owner's decisions** (root `docs/81-uganda-price-hi-same-day-leads-5-18-109-design.md`):
- **The request, 28 Nov:** "stop the assistant's automatic replies to people who are already DishNet customers" (`:3263-3264`).
- **E1:** *"One fixed short reply … then staff take over. Not silence, and not the assistant."*
- **E2:** active **or suspended** counts as existing ("suspended is usually unpaid"). Ended counts as a former customer, who gets the assistant.
- **E3:** follow-ups, invoices and reminders are unchanged.
- **E4:** while uCRM is down, the assistant answers (`:3266-3273`).
- **E5, 3 Dec:** the text above.
- **E6:** scope `all`. It was revised from sales-only because the reading showed existing customers write to **support**. The record names the accepted cost: *"a customer reporting a fault there gets the fixed reply and waits for staff, instead of the assistant's troubleshooting"* (`:3864-3880`, readings `:3812-3830`).
- **E7:** 12-hour window, 3-hour cooldown. **E8:** the quotation owner is alerted too. **E10:** alerts are routed by the line's hand-over setting.
- **Switch-on order, 20 Dec (O-4):** Part E and Part U together, after the fee wording (`wip/build-5.18.109/owner-decisions.md:47`).
- **O-8E:** the alert stays as built (`:57`).
- **Known limits** recorded at `:3881-3922`, among them:
  - nobody new is identified;
  - a `human_active` chat shows "Active", not "Needs Reply";
  - the alert carries the customer's name and number.

---

## 5. What an account answer would need, and whether the plugin's client can read it today

| Needed for "know the customer" | uCRM source the code already uses | Read today? | Into the prompt today? | Open point |
|---|---|---|---|---|
| Balance, outstanding, credit | `clients/{id}`: `accountBalance`, `accountOutstanding(Raw)`, and `accountCredit` (referenced nowhere) | Yes (`R:lib/DishNetTools.php:299-304`; `R:webhook.php:1921`; `R:includes/api/api_crm_misc.php:1900-1901`) | Accounts number only, as `accountBalance` with the positive-is-owed reading | **The sign** (§2.1 point 1); whether `accountCredit` exists |
| Every unpaid invoice: number, amount, due date | `invoices?clientId&statuses[]=1&statuses[]=2` → `number`, `amountToPay`, `dueDate`, `total`, `amountPaid` | Yes: the webhook sums up to 10 (`R:webhook.php:507-523`); reminders read all (`R:lib/InvoiceReminders.php:66-75`) | Only **one** invoice, on accounts, order unverified (`R:lib/DishNetTools.php:684-695`) | **The status numbering** (§2.1 point 2) |
| Services: plan, price, status, dates | `clients/{id}/services` → `name`, `servicePlanName`, `servicePlanId`, `status`, `activeTo`, `activeFrom`, `price`/`totalPrice`, `hasIndividualPrice`, `invoicingPeriodType`, `nextInvoicingDayAdjustment` | Yes (`R:lib/DishNetTools.php:158-213`; `R:includes/api/api_crm_misc.php:1780-1795`) | Support: name, raw status and `activeTo`. Sales: yes/no only. **The price is never in a prompt** (it is in `_raw`) | Which price field is what the customer pays (individual price vs the plan's); status labels (§2.1 point 3) |
| Suspension reason and date | Nothing reads a reason. The postpone date is guessed from `servicePostponedTo`/`postponedTo`/`suspendedTo` (`R:webhook.php:2331-2335`) | **No** | No | Whether uCRM returns these fields at all |
| Payments | `payments?clientId&limit=1` (amount, `createdDate`); the gateway also reads the method | Yes, the last one only | Accounts: the last payment | The order of the `limit=1` read |
| What reactivation costs | Uganda's own texts: *"There is no reconnection fee — your service resumes as soon as your payment reaches us"*, with "Amount to resume" = the sum of unpaid `amountToPay`, else outstanding (`R:webhook.php:1990-2006, 507-523`; `R:lib/CustomerEmails.php:416-456`). Uganda profile: `legal.fees` is null, and its billing text says a month not paid "pauses … and resumes when your payment is applied … There is no reconnection fee" (`R:profiles/uganda.json:84, 95`). The dunning comment says "Uganda is PREPAID … no reconnection fee applies" (`R:lib/OverdueDunningHelpers.php:42-45`) | Partly: the amount the webhook computes at suspension | **Never in a prompt** | `billing_model` on Uganda is **not verified** (root `docs/45…:251`; `docs/74…:538`). uCRM's own late-fee, suspension and auto-reactivation settings have never been read |

**What the repository shows of this business's uCRM set-up** (descriptions only):
- **Service statuses in production:** only codes 1 (active) and 2 (ended) exist; there is no suspended service (`wip/build-5.18.109/owner-decisions.md:66-70`).
- **Client counts (N-U1):** about 35 to 39 clients hold a live service, a few hold only ended services, and several hundred are leads with no service (root `docs/81…:4576`; `owner-decisions.md:70`).
- **Catalogue fee products** (`FeeProducts`) are a regulatory fee (one-time, added to a connection quote) and a monthly support charge, which 5.18.109 withholds from the assistant. These are connection-quote items. **No reconnection or late-fee product** is named anywhere in the catalogue code (`R:lib/FeeProducts.php:1-40`).
- Two uCRM plans that are not internet plans are excluded from the assistant by id (`owner-decisions.md:62-65`).
- **South Sudan** differs:
  - its profile carries a late-fee percentage and a fixed USD reconnection fee (`R:profiles/south-sudan.json:81-84`; rendered by `R:lib/LegalContent.php:109-119`);
  - its plugin quotation PDF terms state both (`R:lib/PluginQuotePdf.php:406, 441`; `R:lib/QuotePdfService.php:43`; values not repeated here).

**Who reactivates.** uCRM reactivates a service (the events `service.activate`, `unsuspend`, `suspend_cancel` and `postpone`). The plugin reacts with messages and restores the Starlink devices; it does not decide reactivation (`R:webhook.php:2096-2240, 2310-2346`).

---

## 6. What only the server can tell (read-only readings, counts and ids only)

1. **The sign of `accountBalance`** on this uCRM (4.5.33 per `dishnet-hybrid-sudan/docs/120…:234`): one client with a known unpaid invoice and one in credit, `GET clients/{id}`, comparing `accountBalance`, `accountOutstanding` and `accountCredit`.
2. **Invoice status integers:** `GET invoices?clientId=` for invoices whose state is known (draft, unpaid, partly paid, paid, void). Does the 0–4 map or the 1–6 map hold?
3. **Default order** of `invoices?clientId=&limit=1` and `payments?clientId=&limit=1`.
4. **The `phone` filter:** does `clients?phone=` filter on this uCRM, or is it ignored?
5. **Phones and contacts:**
   - how many clients share a last-9 number across **all** contact phones (the true ambiguity rate);
   - how many live-service clients carry more than one contact phone;
   - how many have their WhatsApp number only on a second contact or a second `phones[]` entry, which the index misses.
6. **Archived clients:** are they in the index (the delta sync reads uCRM's default list)?
7. **`billing_model`** on Uganda and on South Sudan.
8. **uCRM's billing settings:** automatic suspension and its delay, automatic reactivation on payment, late fees, and any suspension or reconnection fee. Also whether the `billing`, `suspend` and `options` endpoints exist at all (`crm_check_settings`).
9. **A suspended service's `raw_keys`** (`crm_client_inspect`): does uCRM return a suspension reason, a suspended-from date or a postpone date? Which price field carries an individual price?
10. **Fee products:** is any product or invoice line a reconnection or late fee (by description only)?
11. **Code 3:** is any service at status 3 (suspended) now? It has never been observed.
12. **Switch values on each tenant:**
    - `tools_legacy_phone_match`, `ai_shadow_compare` (and any `conv N: shadow …` log lines), `ai_tools_token`, `shopbot_ai_url`;
    - `wa_bot_enabled` / `wa_auto_reply_enabled` (the older WASender/WhatsML path, which does use `CustomerDataTools`);
    - `wa_accounts_autoreply_enabled`, `evo_instance_account`, `ai_handover_message`, `ai_sales_on_all_numbers`.
13. **Freshness** of `ucrm_invoices_cache.json` and `ucrm_services_cache.json` (the portal's source).
14. **Inbound traffic per number** now, Uganda and South Sudan. The last Uganda reading had support 40–80 linked messages a day and accounts none.
15. **South Sudan:** does it run the in-process assistant (`AiReplyWorker`) at all, and on which numbers?
