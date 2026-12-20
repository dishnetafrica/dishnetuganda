# DishNet Hybrid — SAFETY RULES FOR CLAUDE
# ════════════════════════════════════════════
# READ THIS BEFORE EDITING ANY FILE. Updated: 2026-04-28 v4.21.9
#
# These rules exist because code has been broken by careless edits.
# Every rule here was learned the hard way.

## ⛔ RULE 0: READ BEFORE WRITE

Before editing ANY file:
1. Read MANIFEST.md (architecture + data flows)
2. Read THIS file (safety rules)
3. Read the FULL file you're about to edit — not just the function
4. Check the IMPACT MAP below to see what else uses this file
5. After editing, verify the file has no syntax errors: `php -l filename.php`

## ⛔ RULE 1: NEVER DELETE OR RENAME EXISTING FUNCTIONS

If a public method exists, other files depend on it. Search before removing:
```
grep -rn 'methodName' --include='*.php' .
```
If you need to change a method signature, keep the old signature working
with default parameters.

## ⛔ RULE 2: NEVER CHANGE SQL COLUMN NAMES OR TABLE SCHEMAS

cb_ledger, cash_advances, staff_expenses, staff_transfers, wa_conversations,
wa_messages, staff_cash_snapshots, staff_ledger — these have live data. If you need new
columns, add a NEW migration file (next number in migrations/).
NEVER ALTER or DROP existing columns.

## ⛔ RULE 3: NEVER CHANGE JSON FILE KEY NAMES

retailers.json, passbook.json, payment_collections.json, cash_handovers.json,
cash_expenses.json, cash_ins.json, kyc_applications.json — these are live
data on the server. If you rename a key, all existing records become unreadable.
ADD new keys; never rename or remove existing ones.

## ⛔ RULE 4: SAVE JSON BEFORE SNAPSHOT REBUILD

SnapshotService::rebuild() reads from DISK, not memory.
Pattern: modify data in memory → $store->save('file.json') → rebuild()
WRONG: modify data → rebuild() → save (rebuild sees stale data)

## ⛔ RULE 5: PHP 7.4 ONLY

FORBIDDEN syntax (will crash production):
- match() expressions
- Named arguments fn(name: $val)
- str_contains() / str_starts_with() / str_ends_with() WITHOUT polyfill
- Enum types
- Readonly properties
- Union types with & (intersection)
- Fibers
- First class callable syntax $fn(...)
- Array unpacking with string keys [...$assoc]

Every service file MUST have the polyfill block at the top if it uses
str_contains/str_starts_with/str_ends_with:
```php
if (!function_exists('str_contains')) { function str_contains(string $h, string $n): bool { return $n===''||strpos($h,$n)!==false; } }
if (!function_exists('str_starts_with')) { function str_starts_with(string $h, string $n): bool { return $n===''||strncmp($h,$n,strlen($n))===0; } }
if (!function_exists('str_ends_with')) { function str_ends_with(string $h, string $n): bool { return $n===''||substr($h,-strlen($n))===$n; } }
```

## ⛔ RULE 6: NEVER CHANGE THESE ENTRY POINTS

These URLs/paths are hardcoded in the PWA, in UCRM, and in cron jobs:
- public.php?page=api&action=... (NOT api/index.php)
- webhook.php
- wa_webhook.php
- evo_webhook.php
- main.php → cron/master.php
- manifest.json → "version": "1" (always string "1", never the plugin version)

## ⛔ RULE 7: PAYMENT UUIDs ARE SACRED

Cash: 6efe0fa8-36b2-4dd1-b049-427bffc7d369
Bank Transfer: 4145b5f5-3bbc-45e3-8fc5-9cda970c62fb
Mobile Money → Cash UUID
PaymentUuids::resolve() is the ONLY method for UUID lookup.
NEVER hardcode UUIDs outside PaymentUuids.php.

## ⛔ RULE 8: CASHBOOK AMOUNT IS ALWAYS USD

cb_ledger.amount = USD. SSP amounts converted at entry time.
Original SSP stored in ssp_amount + ssp_rate columns.
NEVER store SSP in the amount column.

5.18.68 clarification (Uganda books): `amount` is in the BOOK's base currency —
`dn_book_base()` — which is USD on South Sudan and UGX on Uganda (Phase A, 5.18.4x).
The substance of the rule is unchanged: SSP never goes in `amount`, and a USD row on a
UGX book keeps `currency = 'USD'` with its own stream. The same holds for every staff
cash record (cash_ins.json, staff_ledger): the "USD" bag is the base bag, so a reader
compares against `dn_book_base()`, never the literal 'USD'.

## ⛔ RULE 9: HANDOVER DOES NOT TOUCH CASHBOOK

Since v4.9.8, confirm_handover and admin_record_handover must NEVER
call CashbookService::addEntry(). Revenue is posted to cb_ledger by
webhook or nightly sync. Handover only updates wallet + snapshot.

## ⛔ RULE 10: ZIP BUILD MUST BE FROM INSIDE FOLDER

```bash
cd dishnet-hybrid-telecom && zip -r ../v4.x.x.zip .
```
Files MUST be at ZIP root. NOT inside a subdirectory.
manifest.json must be at root level of ZIP.

## ⛔ RULE 11: ALWAYS OUTPUT COMPLETE FILES

When editing a file, output the COMPLETE file — never partial snippets
that need manual merging. If the file is too large, use str_replace on
specific sections, but verify with `php -l` afterward.

## ⛔ RULE 11b: A SCHEDULED CRON SCRIPT MUST NEVER CALL exit()

cron/master.php runs every job with `include`, in its own process. exit() is
not a Throwable, so it walks past the try/catch around that include and ends
the master run — every job registered after the offender silently stops.

Use `return;`. It hands control back to master.php when included and ends the
script when run directly.

It fails backwards, which is why it went unnoticed for five days: the schedule
is saved after each job, so the offending script never records its own
timestamp. It reads as NEVER RUN while being dispatched every cycle, and the
job before it looks perfectly healthy.

Enforced by tests/test_cron_no_exit.php, which tokenises each scheduled script
rather than grepping it.

(Numbered 11b because two crons already cite "SAFETY.md RULE 11" for this rule
in their headers, from before RULE 11 came to mean something else.)

## ⛔ RULE 12: CASHBOOK DEDUP FORMAT

validation_ref format: PAY-{crmId} (since v4.9.10)
NEVER use the old CRM-PAY-{id} format.
Always dedup-check: SELECT id FROM cb_ledger WHERE validation_ref = ? LIMIT 1

## ⛔ RULE 13: ob_end_clean() BEFORE CSV HEADERS

Any CSV export in routes.php MUST call ob_end_clean() before
header('Content-Type: text/csv') to prevent HTML-in-CSV bug.

## ⛔ RULE 14: IDEMPOTENCY KEY FORMAT

Collections:   COL-{id}
Handover:      HOV-{id}
Revert:        REVHOV-{id}
Transfer:      TRF-{id}
Expense:       EXP-{id}
Wallet credit: WALCR-{ref}
NEVER reuse an idempotency key format for a different flow.


## ⛔ RULE 15: NEVER HARDCODE DATA PATHS WITH __DIR__

The plugin data directory is NOT inside the plugin folder.
UCRM stores it at /data/ucrm/data/plugins/dishnet-hybrid-telecom/data/
which is set in ucrm.json → pluginDataDir and resolved by getDataDir().

FORBIDDEN — these paths point to the installation folder, wiped on every update:
- __DIR__ . '/data/...'
- __DIR__ . '/../data/...'
- dirname(__DIR__) . '/data/...'
- dirname(__DIR__, 2) . '/data/...'

REQUIRED — always use $dataDir (resolved via getDataDir()):
- Every entry point (public.php, api/index.php, api/v2/router.php, webhook.php,
  cron_*.php, cron/*.php) MUST bootstrap with:
    require_once .../lib/bootstrap_data.php;
    $dataDir = getDataDir(<plugin_root>);
- Tab files and lib files inherit $dataDir from their entry point.
- Never derive a path from __DIR__ for anything stored between requests.

IF YOU SEE __DIR__ . '/data/' ANYWHERE OUTSIDE lib/bootstrap_data.php — IT IS A BUG.

## ⛔ RULE 16: SSP IMPREST — ADVANCE-LINKED EXPENSES NEVER POST TO cb_ledger

Added v4.20.3 after a real production bug.

When an SSP advance is issued to a staff member (e.g. Rupesh gives Aida an advance in SSP):
- cb_ledger gets ONE OUT entry (category "SSP Advance" / "Staff Advance"). This
  represents physical SSP cash leaving the main till. Cash is gone, period.
- cb_ssp_register gets a corresponding IN entry on the staff's side.

When that staff member later spends from this advance, the expense is approved:
- cb_ssp_register gets an OUT entry (per-category: Fuel, Misc, Water, etc.)
- staff_expenses row is marked 'approved'
- cash_advances.amount_spent is incremented
- staff_ledger gets a row
- cb_ledger MUST NOT GET ANOTHER OUT. The cash already left at advance time.

If you post another OUT to cb_ledger here, you double-count. Every approved expense
inflates cb_ledger SSP outflow above physical cash gone. This was the root cause of
the "system cash != physical cash" complaint that triggered this rule.

Code paths that MUST stay imprest-suppressed for SSP advance-linked expenses:
- ExpenseAdvanceService::approveExpense() — gated by `currency='SSP' AND advance_id > 0`
  → sets staff_expenses.cashbook_entry_id = -1 (sentinel)
- SspAdvanceService::mergeExpenseToLedger() — never posts to cb_ledger; only flips
  cb_ssp_register.merged_to_cb=1 / status='merged'
- workers/CashbookReconcileWorker.php Step 3 (orphan repost) — must skip
  `currency='SSP' AND advance_id IS NOT NULL` and cashbook_entry_id = -1 rows,
  otherwise the nightly worker undoes the suppression

If you ever add a NEW path that approves an SSP expense, gate the cb_ledger write
the same way.

NOT covered by this rule (still post to cb_ledger normally):
- Free-standing SSP expenses (no advance_id) — staff member pays from own pocket,
  reimbursement IS the cb_ledger OUT
- USD expenses (any) — USD imprest chain is separate and unchanged in v4.20.3
- SSP returns (staff gives leftover SSP back to office) — genuine cash IN to cb_ledger
- Salary, exchange, customer refund, and all other categories

Sentinel value reference:
- staff_expenses.cashbook_entry_id =  N (>0) — normal posted expense, cb_ledger row #N
- staff_expenses.cashbook_entry_id =  0      — orphaned/legacy/pre-fix; reconcile worker
                                                will check and post if needed
- staff_expenses.cashbook_entry_id = -1      — intentionally suppressed (imprest); leave alone

---

# 🗺️ IMPACT MAP — What Breaks What

## CRITICAL PATH: Money touches these files
If you edit ANY of these, money-related features can break:

```
lib/CashbookService.php
  ├── USED BY: api_cashbook.php, post_cashbook.php, post_field.php,
  │            api_cron_debug.php, api_retailer.php, webhook.php,
  │            cron_crm_payment_reconcile.php
  │
  ├── IF YOU BREAK addEntry() or addEntryRaw():
  │   → Cashbook stops recording
  │   → Webhook payments won't post
  │   → Field expenses won't record
  │
  └── IF YOU BREAK getBalance() or getSummary():
      → Dashboard shows wrong numbers
      → Daily report emails wrong data
      → Reconciliation breaks

lib/WalletService.php
  ├── USED BY: api_payments_admin.php, api_crm_sync.php,
  │            post_sales.php (via KYC), post_field.php,
  │            webhook.php, handover_queue.php
  │
  └── IF YOU BREAK credit()/debit():
      → Agent wallets go out of sync
      → KYC auto-payment fails
      → Handover confirmation fails

lib/SnapshotService.php
  ├── USED BY: post_field.php, webhook.php, handover_queue.php
  │
  └── IF YOU BREAK rebuild() or computeFromSource():
      → Field cash positions show wrong numbers
      → Rupesh sees wrong agent balances
      → Staff cash control dashboard breaks

lib/ExpenseAdvanceService.php
  ├── USED BY: post_field.php, post_cashbook.php,
  │            api_field_ops.php, staff_cashbooks.php
  │
  ├── IF YOU BREAK createAdvance()/submitExpense()/approveExpense():
  │   → Staff can't submit expenses
  │   → Advances can't be given
  │   → Approval flow breaks
  │
  └── v4.20.3 — RULE 16 GATE on approveExpense():
      → SSP + advance_id > 0  ⇒  cashbook_entry_id = -1, NO cb_ledger write
      → If you remove the gate, SSP cashbook double-counts every approval
      → If you change the sentinel value, update CashbookReconcileWorker.php Step 3

lib/SspAdvanceService.php
  ├── USED BY: post_cashbook.php, staff_cashbooks.php (quick_approve)
  │
  └── v4.20.3 — RULE 16: mergeExpenseToLedger() NEVER writes to cb_ledger.
      It only flips cb_ssp_register.merged_to_cb=1 / status='merged'. Reverting
      this re-introduces the double-count bug fixed in v4.20.3.

workers/CashbookReconcileWorker.php (Step 3 orphan repost)
  └── v4.20.3 — RULE 16: skips currency='SSP' AND advance_id IS NOT NULL rows.
      Reverting this breaks the v4.20.3 fix on the next cron run.

lib/SspImprestReportService.php (v4.20.4, READ-ONLY)
  ├── USED BY: tabs/accounts/ssp_imprest.php
  │
  ├── Methods: companyTotals(), imprestHolders(), holderHistory(), pAndLByCategory(), cashFlowSummary()
  │
  └── This service NEVER writes — it's a pure read layer over staff_ledger,
      cb_ledger, and staff_expenses. If you ever add a write method here,
      you've turned a reporting tab into a money path. Don't.

lib/FieldAgentService.php
  ├── USED BY: api_field_ops.php, post_field.php,
  │            tabs/sales/collect_payment.php
  │
  └── IF YOU BREAK logCollection()/submitRemittance():
      → Field collections stop working
      → Handover chain breaks

lib/StaffLedgerService.php + lib/StaffLedgerWriter.php
  ├── USED BY: api_staff_ledger.php, backfill_staff_ledger.php
  │   DUAL-WRITE FROM: KycService, post_sales, webhook, ExpenseAdvanceService,
  │                     StaffTransferService, post_field, handover_queue, staff_cashbooks
  │
  ├── IF YOU BREAK record()/voidByKey():
  │   → New ledger entries stop being written
  │   → Balance queries return stale data
  │   → BUT: primary write paths continue (dual-write is fail-safe)
  │   → Nightly backfill catches any gaps
  │
  └── Table: staff_ledger (migration 045)
      Idempotency keys: COL-/ADV-/ADVRET-/EXP-/FEXP-/HOV-/TRFOUT-/TRFIN-
      NEVER ALTER existing columns — use new migrations
```

## CRITICAL PATH: Authentication
```
lib/RetailerAuth.php
  ├── USED BY: public.php, api_handlers.php, post_handlers.php
  │
  └── IF YOU BREAK verify()/login():
      → NOBODY can log in
      → ALL API calls fail
      → Entire plugin is dead

lib/JwtAuth.php
  ├── USED BY: api_handlers.php (Bearer token check)
  │
  └── IF YOU BREAK:
      → PWA stops working
      → All authenticated API calls fail
```

## CRITICAL PATH: Starlink Auto-Block (v4.21.0+)
```
lib/StarlinkBlockService.php
  ├── USED BY: webhook.php (service.suspend, service.unsuspend, payment.add),
  │            cron_starlink_block_retry.php
  │
  ├── READS (cross-plugin, read-only):
  │   → ../dishnet-starlink-finance/data/sl_kits.json
  │   → ../dishnet-data-report/data/wifi_router_map.json
  │   → data/ucrm_clients_cache.json (for VIP tag check)
  │
  ├── CALLS (loopback HTTP):
  │   → dishnet-data-report/public.php?action=dr_wifi_get_config
  │   → dishnet-data-report/public.php?action=dr_wifi_get_status
  │   → dishnet-data-report/public.php?action=dr_wifi_pause_client
  │   → dishnet-data-report/public.php?action=dr_wifi_unpause_client
  │   → dishnet-data-report/public.php?action=dr_wifi_change_password
  │
  ├── IF YOU BREAK suspend()/restore():
  │   → Customers don't get blocked on suspension
  │   → OR worse: customers stay blocked after paying (more dangerous)
  │   → Inverse failure mode: erroneous block on a paying customer
  │     (ALWAYS test the dedup/recent-payment guard before deploying)
  │
  ├── IF YOU BREAK isVipClient():
  │   → IOM/UN/embassy customers get auto-blocked when their service
  │     suspends — diplomatic incident potential
  │   → Failure mode bias: prefer false positive (block VIP) only on
  │     cache load failure; never on logic error
  │
  └── Tables: sl_suspension_state, sl_suspension_log (migration 057)
      State machine values are referenced in code as constants —
      never change the string values without grep-checking all callers
```

**Starlink-specific safety rules:**

- **VIP suspension is silent for the customer (v4.21.2+)**: webhook.php's
  service.suspend case checks isVipClient() BEFORE sending any WA/FCM/block.
  If VIP, single admin alert + whResp(200), customer sees nothing. NEVER
  re-add customer-facing notifications inside the VIP path without
  explicit business sign-off — embassies/UN expect zero noise.

- The HTTP path to dishnet-data-report assumes session-less calls fall
  through to the action handlers (verified in dr_wifi_change.php line
  1778). If data-report adds auth gates to dr_wifi_* actions, this
  service breaks silently. Re-test after any data-report release.
- Every gRPC call goes through Starlink's cloud API. Rate limits exist —
  drWifiGrpcCall throttles starlink.com on 429/503. Don't loop blindly.
- Password restore depends on `original_pass_24` saved at suspend time.
  If that field is empty (gRPC failed during save_state), restore writes
  nothing useful — alertAdmin fires. Don't silently "succeed" with blank
  passwords.
- VIP guard checks ucrm_clients_cache.json. If cache is stale (no
  cron_sync ran for 24h), a NEW VIP client added today won't be in the
  cache and the tag check returns false (= no VIP protection). Always
  set the explicit starlink_block_vip_clients config list as a backstop.
- VIP tag matches on TAG ID first (config: starlink_block_vip_tag_id,
  default 84 = NO_AUTO_BLOCK on production CRM). Falls back to tag
  NAME (config: starlink_block_vip_tag_name, default 'NO_AUTO_BLOCK')
  if ID is missing. ID matching survives renames; name matching
  survives delete-and-recreate. If the tag is reorganized in UCRM,
  update both config keys.
- The SSID change is visible to anyone scanning WiFi — chosen value
  ('DishNet-PAY-NOW') is intentional. Don't change to anything that
  could be embarrassing if a journalist scans for networks near a UN
  compound.
- **Manual force-restore (v4.21.16+)**: Admin → Starlink Suspensions
  tab calls StarlinkBlockService::restore($cid, 'manual:<name>')
  directly. Idempotent (same as webhook path). If you change the
  signature of restore() or the side effects, audit
  tabs/admin/starlink_suspensions.php at the same time — the form
  passes only client_id and triggeredBy.

## CRITICAL PATH: WhatsApp
```
lib/WaBotService.php + lib/ConversationService.php
  ├── USED BY: wa_webhook.php, evo_webhook.php, cron_wa_bot.php,
  │            api_whatsapp.php
  │
  └── IF YOU BREAK handleIncoming():
      → Customer messages go unanswered
      → Bot stops responding
      → Inbox stops updating

lib/NotificationService.php
  ├── USED BY: webhook.php, post_field.php, cron_lte.php,
  │            api_crm_sync.php, many tabs
  │
  └── IF YOU BREAK send()/sendWhatsApp():
      → ALL WhatsApp notifications stop
      → Payment receipts not sent
      → Alerts not delivered
```

## CRITICAL PATH: KYC / Customer Onboarding
```
lib/KycService.php
  ├── USED BY: includes/post/post_kyc.php, api/index.php (POST /v1/kyc),
  │            cron_sync.php (CRM retry queue), includes/post/post_admin.php
  │
  ├── handleNew()       → creates new UCRM client + quote + (optional) cash payment
  ├── handleExisting()  → existing-customer additional service flow
  │                       creates a UCRM scheduling job assigned to Bidal
  │                       (v4.20.2+) — failure here is non-fatal, quote stands
  │
  ├── IF YOU BREAK process() or handleExisting()/handleNew():
  │   → Agents cannot register customers
  │   → Wallet debits stop firing for cash sales
  │   → No CRM client/quote creation
  │
  └── Returned data shape contract:
      Both handlers MUST return ['success'=>bool,'message'=>string,'data'=>array].
      'data' MUST include: crm_client_id, application_id, id (alias), quote_id,
      quote_ref, quote_created, amount_charged, wallet_debited.
      handleExisting() ADDITIONALLY includes (v4.20.2+):
        is_additional_service=true, crm_client_type='existing',
        crm_job_id, new_address, new_service_address, firstname, lastname,
        mobile, customer_type, connectivity_type, sales_type
      → post_kyc.php and api/index.php BRANCH on is_additional_service to
        route to NotificationService::kycAdditionalService() instead of
        kycSubmitted()+kycCrmCreated(). Removing the flag will silently
        revert to the misleading "New Registration" alert for existing
        customers and Bidal will lose the dedicated brief.
```

## CRITICAL PATH: LTE
```
lib/LteService.php + lib/MagmaApiClient.php
  ├── USED BY: cron_lte.php, api_lte.php, api_lte_admin.php
  │
  └── IF YOU BREAK:
      → LTE auto-suspend/reactivate stops
      → Subscribers can't be managed
      → LTE dashboard shows nothing
```

## UI TABS: Lower risk but visible
```
tabs/accounts/*.php  → Rupesh's screens (cashbook, handover, settlement)
tabs/sales/*.php     → Agent screens (collect, KYC, wallet)
tabs/admin/*.php     → Admin screens (settings, backup, updater, stock management)
tabs/support/*.php   → Bidal's screens (scheduling, dispatch, NOC, my equipment)
tabs/engage/*.php    → WhatsApp screens
tabs/lte/*.php       → LTE module screens
```

## CRITICAL PATH: Stock Management
```
lib/StockService.php
  ├── USED BY: api_stock.php, stock_dashboard.php, my_equipment.php
  │            (Phase 3: KycService, api_scheduling.php)
  │            (Phase 5: cron_lte_sync.php)
  │
  ├── IF YOU BREAK createUnit()/checkout()/install():
  │   → Stock tracking stops
  │   → Agent equipment assignments fail
  │   → Inventory counts go wrong
  │
  └── Tables: stock_categories, stock_units, stock_quantities,
      stock_movements (immutable), stock_purchases
      NEVER UPDATE/DELETE stock_movements — insert-only audit log
```
UI tabs are relatively safe to edit — they mostly READ data.
But if you change the HTML structure of a form, check that
the corresponding post_handler or API endpoint still receives
the same field names.

---

# ✅ PRE-EDIT CHECKLIST (copy-paste this before every edit)

```
□ Read the FULL file I'm about to edit
□ Searched for all callers: grep -rn 'functionName' --include='*.php' .
□ Confirmed PHP 7.4 compatible (no match/enum/named args)
□ Confirmed polyfills present if using str_contains etc.
□ Confirmed I'm not changing any method signature that has callers
□ Confirmed I'm not changing any JSON key names
□ Confirmed I'm not changing any SQL column names
□ If touching money flow: checked save-before-rebuild order
□ Noted the exact line range I'm changing for easy revert
```

# ✅ POST-EDIT VERIFICATION

```
□ php -l on every changed file (syntax check)
□ Searched for any new str_contains/str_starts_with usage → added polyfill
□ If new migration: confirmed next sequential number
□ If new API endpoint: confirmed it's registered in api_handlers.php
□ If new POST action: confirmed it's registered in post_handlers.php
□ If new cron: confirmed it's registered in cron/master.php
□ If new tab: confirmed it's registered in navigation.php
□ Test suite passes (if available): php run_tests.php
```

---

# 🔖 VERSION LOG (append after every session)

## 5.18.109 (root docs/81 §R.5; built 2026-12-20, re-cut 2026-12-28, not deployed) — both tenants: uCRM's balance read the right way round (F-AC1, root docs/82 §AC.16). Uganda: the Regulatory Fee as one plain line and Support Charges no longer quoted (Part FW, from the copy); plans left out of the assistant's prices by id (O15); an existing customer gets one fixed reply, then staff (Part E); win-back finds ended services (Part V); a customer's standing in the prompt (Part U); E, V and U each off; migration 093 added, unused

### Why
Four owner requests: on 28 Nov, stop the assistant's replies to people who are already DishNet customers (Part E); on
3 Dec, "Fix both" of the production findings F-C (win-back asks uCRM for the wrong "ended" status) and F-D (paying clients
labelled "Prospect"), Parts V and U; on 16–19 Dec, quote the Regulatory Fee as one plain line on top of the kit price,
stop quoting Support Charges, and say "inclusive of all taxes" without naming a tax office (Part FW, root docs/80); and
leave out of the assistant's prices the uCRM plans that are not internet plans (O15). The owner chose on 19 Dec to ship
Part FW first with what was built (O-8, PLAN A-19): Parts H, S, N, L and XT move to a later release. Migration 093,
built for Parts H and N, ships with its table and column unused.

And a fifth, on 28 Dec: the owner's answer to AC-O15, "Inside 5.18.109". The live plugin read uCRM's `accountBalance`
backwards in eight places (F-AC1: on this uCRM a negative balance is what the customer owes), and showed a balance it
could not read as "clear" (F-AC11). The release was re-cut to carry the fix (root docs/82 §AC.16).

The designs are root docs/80 (Part FW, as built in §FW.9) and root docs/81 (§R the release layer and O15, §Y Part E,
§Z Parts V and U). Where they and an earlier spec differ, they are right.

### What (Uganda only but for F-AC1: every other change is behind `StaffJobsGate::applies`, `TenantProfile`'s Uganda test or a Uganda switch, and South Sudan runs exactly as before but for F-AC1's eight balance readers)
- **F-AC1, both tenants, no switch** (root docs/82 §AC.16): `lib/BalanceSign.php` is the one rule — negative owes,
  positive is credit, a cent either way clear, and UNKNOWN for a balance the read did not give (F-AC11). Every reader
  asks it: `DishNetTools::getAccount` (owes, in_credit, `balance_state`), the prompt's ACCOUNT block (an unread balance
  is stated as not available), `CustomerDataTools`' get_my_balance (a missing balance is null, never 0), the older
  WhatsApp balance answer (an unread balance hands the chat to the accounts team: "Hi <name>, I can't read your balance
  right now, so I've passed your message to our accounts team. A member of the accounts team will reply to you here."
  and the time-of-day escalation line; the accounts alert only — unlike "4", no uCRM job for the field engineer, the
  owner's answer of 28 Dec),
  the Inbox chat header, the collect-payment screen and the support app's CRM bar and 360 sheet (each drawing a state
  the server computes; "balance not available"). `ShadowCompare` uses the rule; its verdicts are unchanged.
- **Part FW, in force from the copy, no switch:**
  - the quotation line and the code defaults say "All prices are inclusive of all taxes." / "Kit prices are inclusive
    of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit price." (`lib/QuoteTaxLine.php`,
    `lib/KitTaxNote.php`, `lib/ConnectionQuote.php`; `KitTaxNote::FEE_NOTE` retired). Settings already saved are read
    as before: the owner's `scripts/fw-wording.sh` writes FW's sentence with the fee's amount after the deploy (O-10);
  - Support Charges is withheld (`assets/shop/catalogue.json`, kind `withheld`; `FeeProducts::withhold` before the
    split), so the assistant, the public feed, the tools API, the import and the staff reports no longer quote it;
  - the kit note's duplicate guard reads the block's effective tax line; the follow-up scan strips the plugin's own old
    sentences (`FollowUpPolicy::threadText`'s `$uganda`); the prompt's two declared replacements; the Knowledge Base
    seed (`FEE_REGULATORY`); `set_config`'s helps; the template's clause 2 and `pdf_template_doctor`'s clause check.
- **O15** (`ai_plan_exclude_ids`, absent by default): uCRM service plans named by id leave the assistant's plan list,
  the public feed and the tools API. Absent, nothing changes.
- **Part E** (`existing_customer_enabled`, off; `existing_customer_scope`, `existing_customer_reply_text`,
  `existing_customer_reply_hours`, `existing_customer_alert_cooldown_hours`): a uCRM client with a service that is
  active or suspended gets one fixed reply (built-in: "Thank you for contacting DishNet. Our customer care team will get
  back to you shortly."), then staff, through one alert (`AlertService::existingCustomer`) and the Inbox mark; the claim
  is made before the send, so a doubtful send never repeats it (`lib/ExistingCustomer.php`). uCRM unreadable: the
  assistant replies as before (E4). Follow-ups, offers, win-back, invoices and reminders are unchanged (E3).
- **Part V** (`winback_ended_enabled`, off): win-back asks uCRM for status 2, uCRM's "Ended", checks each row's own
  status, reads every page, and sends one message per client. Off: 5.18.108's statuses 3 and 5.
- **Part U** (`customer_standing_enabled`, off): the prompt names one of six standings from uCRM's own lead flag and the
  services' statuses (`lib/CustomerStanding.php`, `customer.standing` in `BrainContext`), so a paying client is never
  called a prospect, and a former customer gets the former posture (U1).
- **Migration 093** (`093_price_hi_lead_ask.sql`): the `wa_price_hi` table and `wa_conversations.lead_ask_at`, additive,
  read by nothing in this release. A rollback leaves it, and 5.18.108 ignores it.
- **`manifest.json`**: the version line, 5.18.108 → 5.18.109. Nothing else in it changes.
- **Every new switch is off.** The owner's steps after the deploy are printed by `--after-only` (root docs/81 §R.5).

### Rules for whoever edits next
1. **Part E's claim comes before its send**, and every row of §Y.3 A4 marks the chat, the retried one too. A doubtful
   send is never repeated; uCRM unreadable means the assistant answers (E4), never silence.
2. **Part E changes the assistant's reply only.** Its alert names the live quotation's reference, never an amount, and
   compares numbers in international form (§Y.7).
3. **Support Charges is withheld on Uganda in the data, not in the guard.** The guard's sums stay byte for byte
   (PLAN A-20); a fee in doubt is still Part QF's fee refusal.
4. **No tax office is named in a code default.** The amount lives in the settings, written by `fw-wording.sh` from
   uCRM's "Regulatory Fee" product; the defaults carry the sentence without it.
5. **E, V and U off is 5.18.108, byte for byte**, except Part FW and an O15 id once set.
6. **The 5.18.109 boundary is `tests/fixtures/r109_revert.php`** (`R109_DECLARED`, `R109_HELD`, `R109_SETTINGS`,
   `R109_MARK`), judged by section ZB of `tests/test_quote_followup.php`. Every hunk in an existing file carries a
   `5.18.109 (root docs/78|80|81 §…)` marker in its own lines or in the 30 above it. A weakened copy within such a window
   declares `r109_outside`.
   Since the re-cut the marker may also name root docs/82 (F-AC1): `5.18.109 (root docs/78|80|81|82 §…)`.
7. **A balance's direction is `BalanceSign`'s alone.** The eight readers F-AC1 fixed ask it, and a new reader must too;
   the readers root docs/82 §AC.16 lists as already right still compare the sign themselves and are unchanged. A
   balance that was not read is UNKNOWN in every state these readers give — never "clear", never a figure; the legacy
   `balance` fields beside it stay 0 for compatibility (Known limits) (F-AC1, F-AC11).

### Tests
Sections of `tests/test_quote_followup.php`: EX (Part E), VB (Part V), US (Part U), FW (Part FW and O15), PH (migration
093's record) and ZB (the boundary), with the FW changes in QB, QG, QV, QY, QT and QP. 106 new weakened copies, each
caught: EX 46, VB 12, US 16, FW 18, PH 7 and ZB 7; mutants_QF carries MFW35a–g and MQF49b, and MQF49 is retired with its
reason. The older boundaries are re-pointed on purpose, never weakened: `r108_less_build()` takes 5.18.109 out first,
and YB judges `r109_less()` of the tree. The version pins move to 5.18.109.
F-AC1 (the re-cut): `tests/test_balance_sign.php` reads every reader for an owing, an in-credit, a clear and an unread
fictitious client, with its weakened copies; the older WhatsApp path's turns run against a fake uCRM of their own on
127.0.0.1 and a fictitious engineer of their own, so an unread balance is shown to file no field-engineer job and send
him no WhatsApp, while "4" still does both. The three tests that pinned the old direction (`test_ai_brain`,
`test_brain_customer_tools`, `test_customer_data_tools`) and the two byte-identity tests that now declare the Inbox
header's change on both tenants (J06, `test_staff_jobs_south_sudan`) are amended deliberately.

### Known limits
- **Part E reads uCRM on the turn**: during an outage an existing customer gets the assistant, as before (E4); the rest
  of root docs/81 §Y.11.
- **O15 in the two unsplit staff reports** is not applied (PLAN A-20, CS-2).
- **The amount in the tax sentence is the settings'**, read from uCRM when `fw-wording.sh` runs; a later price change in
  uCRM needs the script again (root docs/80 §FW.6).
- **Migration 093's table and column are unused** until Parts H and N ship.
- **South Sudan's uCRM sign has never been read.** F-AC1 is not tenant-gated, so South Sudan takes this release only
  after N-AC18 has read its sign on that server (root docs/82 §AC.16); if it disagrees, the fix needs a rule per tenant.
- **`getAccount` keeps `'balance' => 0.0` beside `balance_state` unknown, so do the Inbox API's and the 360 API's
  `balance`, and get_my_balance keeps uCRM's signed amount** (Part AC's to settle, root docs/82).
- The rest of root docs/81 §Z.4 and root docs/80 §FW.6.

## 5.18.108 (root docs/77 §QF.13, §QF.14; built 2026-12-11, not deployed) — Uganda: the AI quotation carries the staff summary's fields — the Regulatory Fee and Support Charges, One-time, First month and the monthly amount, Total, the payment lines and "Reply YES"; a YES or a payment claim hands the chat to a salesperson; the staff summary's monthly fees split out of One-time; archived plans leave the assistant's list; every new switch off; no migration

### Why
The owner's request of 10 Dec: the assistant's WhatsApp quotation must carry every field of the staff order summary uCRM
sends on `quote.add` — kit, plan, installation, Regulatory Fee, pivot mount, Support Charges; One-time, First month and
the monthly amount after it, Total; the tax sentence, the payment lines and "Reply YES" — for the Standard and the Mini
kit. The owner's decisions D1–D4 and QF-O1–QF-O16 (root docs/77 §QF.1, §QF.11). Two pre-existing defects end with it:
the assistant lists both fee products under HARDWARE as one-time, and the staff summary counts Support Charges in
One-time. The release is Part QF alone (owner, 11 Dec); Parts H, S, N, L, E and V/U move to 5.18.109.

The design is root docs/77 (Part QF). Where it and an earlier spec differ, docs/77 is right; its §QF.12–§QF.16 win over
its §QF.1–§QF.11.

### What (Uganda only: every change is behind `StaffJobsGate::applies` or a Uganda switch, and South Sudan runs exactly as before)
- **The fee products** (`quote_fees_enabled`, off): `assets/shop/catalogue.json` names both fees on both kits, one
  `period: once` (Regulatory Fee), one `period: month` (Support Charges). `lib/FeeProducts.php` splits the rows uCRM
  names like them out of hardware after the 60-second cache, each with a status: ok, missing, duplicate, unpriced or
  unfit (taxable, a tax id, or an invoice label unlike the name: the staff forms' every-line rule). The prompt lists
  them under FEES (`lib/DishNetAiBrain.php`, `lib/BrainContext.php`), never under HARDWARE.
- **The full layout** (`connection_quote_full_enabled`, off; needs `quote_fees_enabled` first, and set_config refuses the
  other order): `lib/ConnectionQuote.php` writes each option's lines, then One-time (kit, installation, the one-time fees,
  mount), First month and "then … per month" (plan + the monthly fees), and Total; the tax line `QuoteTaxLine::TEXT`; the
  payment lines (`PaymentOptions`); and "Reply YES 1 / YES 2" (the website: its own closing). Any fee in doubt is a fee
  refusal with its code — the flag kept, the colleague line, a hand-over and one daily staff alert — never the model's
  own price list.
- **YES and payment** (both switches on; `connection_quote_yes_hours`, 72; `connection_quote_yes_reply`,
  `connection_quote_yes_reply_unsure`): the placed quotation is recorded in the reply's metadata (`cq`). Within the
  window, on the conversation's newest quotation, with no uCRM quotation sent since, no colleague takeover and no
  hand-over since, and (for YES) no question from the model since, `lib/QuoteYes.php` or `lib/PaymentClaim.php` reads
  the message before the model is asked: a fixed reply, then a hand-over on its own key (`escalate:conv:<id>:yes|paid:
  <row>`) naming the option and both fees. Any doubt or read error: the model answers, one log line, no text, no phone.
- **The staff summary** (`webhook.php`, under `quote_fees_enabled`): the monthly fees leave One-time and join "then".
- **The follow-up scan** (under `connection_quote_full_enabled`): reads only the model's own words, with the operator
  texts stripped (`lib/FollowUpPolicy.php::threadText`).
- **The kit note**: `KitTaxNote::FEE_NOTE` when `ai_fact_kit_taxes` is unset and `quote_fees_enabled` is on.
- **Archived plans (no switch, from the copy)**: a service plan uCRM marks `archived` exactly `true` leaves the assistant's
  plan list and the public price feed, as the staff forms already leave it out. The feed's inactive-plan skip stays under
  `quote_fees_enabled`.
- **`manifest.json`**: the version line, 5.18.107 → 5.18.108. Nothing else in it changes.
- **Every new switch is off.** The owner's steps after the deploy are root docs/77 §QF.16: the Support Charges surcharge
  and the new plans in uCRM first, then `quote_fees_enabled`, then `connection_quote_full_enabled`.

### Rules for whoever edits next
1. **The block's figures come only from uCRM's rows**, fees included, through the split's entries. A doubtful fee is a
   fee refusal; never a figure from the catalogue or the prompt.
2. **A fee refusal never falls back to the model's own price list** (§QF.3.6, R5).
3. **The YES check answers no on any doubt.** It runs before the model, writes one line on a read error, and hands over on
   its own key, so the generic `escalate:conv:<id>` cooldown never swallows it.
4. **Both switches off is 5.18.107, byte for byte**, except the archived-plan skip.
5. **The 5.18.108 boundary is `tests/fixtures/r108_revert.php`** (`R108_DECLARED`, `R108_HELD`, `R108_SETTINGS`,
   `R108_MARK`), judged by section YB of `tests/test_quote_followup.php`. Every hunk in an existing file carries a
   `5.18.108 (root docs/77 §…)` marker in its own lines or in the 30 above it. A weakened copy within such a window
   declares `r108_outside`.

### Tests
Sections of `tests/test_quote_followup.php`: QB (the catalogue, the split and the builder), QG (the prompt, the guard, the
kit note and the settings), QY (the record, the YES and payment turns, the window, the keys), QV (the website), QT (the
follow-up scan) and YB (the boundary); and section QF of `tests/test_quote_summary.php` (the staff summary). 73 weakened
copies, each caught: QB 14, QG 8, QY 39, QV 1, QT 2, and the summary's 9. The older boundaries are re-pointed on purpose,
never weakened: `r107_less_build()` takes 5.18.108 out first, and XB judges `r108_less()` of the tree. The version pins
move to 5.18.108.

### Known limits
- **The surcharge and the product are two amounts.** The quotation reads the Support Charges product; uCRM bills the
  surcharge staff add to each new service. No code compares them (root docs/77 §QF.16 step 3).
- **A paraphrase still closes a follow-up**: the scan strips the operator texts only when the model repeats them word for
  word (§QF.10.4).
- **The website chat** has no YES check: its closing asks the visitor to message DishNet on WhatsApp.
- **The external brain** (`shopbot_ai_url`) gets no FEES list.
- The rest of §QF.10.4.

## 5.18.107 (root docs/76 §A, §M; built 2026-11-26, not deployed) — Uganda: the connection quotation built in code; a customer holding a live quotation gets no price from the assistant; the numbers the assistant never answers; one reply to a burst; the topic rule built in; the office line; the AI Knowledge Base screen reachable; a two-prices warning; four defect fixes; migration 092; every new switch off

### Why
The owner's requests of 18–25 Nov and the week after 5.18.106's deploy, each mapped read-only against `bf29cbd`:
- the assistant typed connection prices itself, and got totals wrong;
- a customer who already held a quotation was given other prices by the assistant and its enquiry follow-ups;
- some numbers must never get an AI reply, follow-up or offer (staff decide), while invoices and receipts still go;
- 58% of typed messages had a newer one within 15 minutes (§N.1), and each got its own reply;
- the assistant drifted off DishNet topics; "customer care" got the hand-over but no way to reach the office;
- the AI Knowledge Base screen could not be reached (F-9); a plan's two uCRM prices disagreed unseen;
- four defects: an enquiry follow-up made the assistant drop the customer's message (F-1); a reply an opt-out blocked
  was retried through the model (F-7); a STOP dropped the assistant's photo and flyer (F-8); the account block never had
  an invoice number (F-11).

The design is root docs/76 (5.18.107; Parts H, S, N and L moved to 5.18.108, docs/77). Where it and an earlier spec
differ, docs/76 is right.

### What (Uganda only: every change is behind `StaffJobsGate::applies`, and South Sudan runs exactly as before)
- **F-1, `cron/followup_send.php`**: an enquiry follow-up is stored as `DishNet Plugin`, never as role `agent`
  `DishNet`, so `answeredMeanwhile` no longer counts it as a colleague's reply.
- **F-7, `lib/EvolutionApiService.php` + the worker**: a reply an opt-out suppressed is final: no retry, no second
  model call; one hand-over through `escalate()` with `alreadyAnswered`, so no holding line; one log line, no phone.
- **F-8, `sendImage($class)`**: the worker's photo and flyer go as `CLASS_REPLY`; `NotificationService::sendImage`
  checks the transactional opt-out first, then sends as `CLASS_STAFF`. The default class stays `CLASS_PROACTIVE`.
- **F-11, `lib/DishNetTools.php`**: `normaliseInvoice` reads `number` when `invoiceNumber` is absent.
- **Part X, the "assistant off" list** (no switch: an empty, readable list changes nothing):
  - **migration 092**, table `wa_no_ai`: a row is lifted, never deleted (triggers), and the file verifies itself
    (`_schema_checks`, 5 of 5);
  - **`lib/NoAiList.php`**: the one reader and writer, and its converter (the tenant's dial code then `0` then a
    national number: the `0` is dropped; the dial code with any other length: refused; another country: kept);
  - **who changes it**: Engage → WhatsApp → AI setup (admins), and the Inbox toggle, which needs a token bound to the
    session, a JSON request and evidence that the phone is the person's real number (`lib/NoAiGuard.php`);
  - **what stops for a listed number**: AI replies (checked before the brain, no model call), the voice
    acknowledgement, the media worker's hand-overs, enquiry follow-ups (the scan's SQL; the sender closes
    `cancelled: assistant off for this number`), quote chase steps, offers and the win-back. Invoices, receipts,
    payment reminders and anything staff send still go;
  - **the alert** (`wa.no_ai_alert`, raised in `evo_webhook.php`; `lib/NoAiAlert.php`): to the line owner, then the
    lead's salesperson, then the central number; key `no_ai:<row id>`, cooldown `no_ai_alert_cooldown_hours` (3). The
    watchdog leaves listed numbers out;
  - **while the list cannot be read, no Uganda customer gets an AI reply**: each `ai.reply` retries without a model
    call, is counted, and dies to one central alert per conversation with no hand-over (docs/76 §X.5).
- **Part K, a customer holding a live quotation** (`quoted_no_prices_enabled`, off): `lib/QuoteInPlay.php` finds the
  live quotation (any doubt holds the price); the prompt gets the QUOTATION ALREADY SENT block; `lib/QuotedFloor.php`
  replaces a reply that still carries a figure with `quoted_reply_text`; `lib/QuotedAlert.php` alerts the quotation's
  owner (cooldown `quoted_alert_cooldown_hours`, 6); no AI-written enquiry follow-up to that phone (the scan, and the
  sender's close `superseded — a quotation is in play`). WhatsApp only: the website chat cannot know the visitor.
- **Part Q, the connection quotation** (`connection_quote_enabled`, off; needs `ai_hardware_expert`):
  `lib/ConnectionQuote.php` builds both options, Standard then Mini (kit, installation, mount, plan, and the total
  with the first month), from uCRM's own rows when the model writes `<<QUOTATION>>`. Any item missing, unpriced,
  duplicated, or a plan not priced for one month, is a refusal: the colleague line and a hand-over, never a guess.
  `assets/shop/catalogue.json` pairs each kit with its mount and plan; `web_chat.php` does the same without Part K.
  Settings: `connection_quote_transport`, `_tax_line`, `_closing`.
- **O7 (no switch, live at the deploy)**: "Nothing is added on top." leaves `QuoteTaxLine::TEXT`,
  `KitTaxNote::DEFAULT_NOTE` and set_config's price-fact description.
- **W.1, one reply to a burst** (`ai_burst_merge_enabled`, off; `ai_burst_merge_window_minutes`, 15): `lib/BurstMerge.php`.
  The newest typed message gathers the older unanswered ones within the window and answers them together; older texts
  share 1,500 characters; voice notes are never merged. `tools/sales_followup.php --check burst-drain` reads the marks a
  rollback would leave (read-only).
- **W.2, the topic rule** (`lib/TopicRule.php`): rule 8, STAY ON DISHNET TOPICS, among the absolute rules on WhatsApp
  and the website chat. No setting removes it.
- **W.3, the office line**: the customer-care hand-over also gives the approved `OFFICE_LOCATION`'s short answer (cut at
  400 characters). Blank that answer to stop it.
- **W.5, the AI Knowledge Base screen**: its own tab id `ai_knowledge` (admins), its links, a redirect and one
  confirmation after a save or a toggle, and a menu link under WhatsApp.
- **W.6, the two-prices warning**: the uCRM catalogue screen lists a plan whose service plan and product disagree, with
  both prices; the KYC form's admin hint gains one line.
- **`manifest.json`**: the version line, 5.18.106 → 5.18.107. Nothing else in it changes.
- **Every new switch is off.** Turn them on one at a time after the deploy, K before Q (with the v10 settings text),
  then W.1 (docs/76 §K).

### Rules for whoever edits next
1. **The list is read only through `NoAiList`.** A read error never becomes "not listed" for a customer message: the
   worker throws before the brain. Never delete a row; lift it.
2. **Part K fails closed.** `QuoteInPlay` answering `unknown` holds the price.
3. **Part Q's figures come only from uCRM's rows**, by exact name and product id. A doubtful item is a refusal, and a
   plan's price must be for one month. Never fill a gap from the catalogue or the prompt.
4. **Burst marks are parsed as integers** (`BurstMerge::marks()`), never with `LIKE`. Before any rollback of
   5.18.107: `ai_burst_merge_enabled` off, then `--check burst-drain` (docs/76 §K).
5. **Every prompt without the new blocks is byte for byte `bf29cbd`'s** (the golden files): rule 7's line, the
   marker's absence, the topic rule's placement.
6. **The 5.18.107 boundary is `tests/fixtures/r107_revert.php`** (`R107_DECLARED`, `R107_HELD`, `R107_SETTINGS`, `R107_MARK`), judged by
   section XB of `tests/test_quote_followup.php`. Every hunk in an existing file carries a `5.18.107 (root docs/76 §…)`
   marker in its own lines or in the 30 above it. A weakened copy within such a window declares `r107_outside`.

### Tests
Sections of `tests/test_quote_followup.php`: FX (F-1, F-7, F-8, F-11), XB (the boundary), X and XW (Part X in-process
and through the plugin), K, KP and KR (Part K), Q, QP, QR and QW (Part Q and O7), WB and WD (W.1 and its drain), TR
(W.2), HA (W.3), AK (W.5); and section W of `tests/test_catalogue_direct.php` (W.6). 279 weakened copies, each caught:
FX 26, X 39, K 46, KP 33, KR 30, Q 35, WB 39, TR 10, HA 9, AK 8, W 4.

The older boundaries are re-pointed on purpose, never weakened: `r106_less_build()` takes 5.18.107 out first
(`r107_less()`, against `bf29cbd` from Git), and the boundaries that render Uganda pages or read files 5.18.107 changes
(the bank and cashbook lists, `test_quote_company` S, `test_wa_offers` J06 and M03–M05, `test_catalogue_direct` E10,
`test_quote_from_ucrm` F6) judge the tree with 5.18.107 taken out, or the older release's run with O7 applied. South
Sudan is judged on the real tree. The version pins move to 5.18.107.

### Known limits
- **W.4 is not in this release**: `gpt-transcribe` as the code's default waits on voice step 7's check (docs/76 §W.4).
- **While the list cannot be read, every Uganda AI reply stops** (Part X); the conversations are not marked red (X-O1).
- **One reply to a burst** is decided before the model is asked; an older message can wait up to about an hour while
  the newer event retries; a rollback inside a burst can leave a marked message gathered by nobody unless the drain
  read 0 first (docs/76 §P).
- **The website chat** has no reply guard (F-5) and no Part K: a visitor holding a quotation can still get prices there.
- **A quoted customer's mixed reply** is replaced whole when the model types a figure anyway.
- **An owner whose first name is an ordinary word**, or a customer who shares it, can draw one wrong alert per
  quotation per 6 hours.
- **The topic rule is prompt-level**, like every absolute rule; email drafts never get it.
- **F-3, F-4, F-6, F-9 and F-10** are recorded, not changed (docs/76 §J).

## 5.18.106 (root docs/75 §C, §J; built 2026-11-15, not deployed) — Uganda: the enquiry follow-up sender unjammed — a draft Evolution keeps refusing is closed, a stale one is never sent, stale follow-ups expire, one follow-up per quiet spell, one approved draft per follow-up; no new setting; no migration

### Why
The read-only report of 15 Nov 2026 (`scripts/enquiry-followup-report.php`, root docs/75 §A) measured the enquiry sender
stopped behind ten drafts that Evolution refused with HTTP 400 on every pass: a failed draft stayed approved with no
limit, and `approvedDrafts(10)` returned the same ten every five minutes. Behind them the run kept drafting follow-ups
whose draft was already waiting (40 follow-ups held 1,979 drafts), which unjammed would have sent the same customer two
messages, and it spent its places on follow-ups whose customer had been quiet for weeks. The design is root docs/75;
where it and an earlier spec differ, docs/75 is right.

### What (Uganda only: every change is behind `StaffJobsGate::applies`, and South Sudan runs exactly as before)
- **F1, `cron/followup_send.php` + `FollowUpService::refusedWhileDelivering()`**: outside claim mode, a draft Evolution
  refused three times since its approval — a `400` to `sendText`, never an HTML page — closes `send_failed` ("Evolution
  refused it three times (HTTP 400) while the number delivered other messages"), counted `enquiry_tries_exhausted`. A
  refusal counts only when the same number delivered another outbound message between it and the refusal before it (for
  the first, since the approval), so a continuous outage's refusals never count, whatever the number delivers once it
  is back (review R106-RT-1; docs/75 §C F1 said "after the first of them"). A delivery is placed by when it was stored
  (`created_at`), never by `sent_at`, which the Inbox's media sends write in Kampala time and an import back-dates.
  Claim mode keeps its own `tries_exhausted`.
- **F2, the sender**: a draft whose customer last wrote longer ago than `followup_max_age_hours` (the scan's own limit,
  default 336) is closed `expired` ("the customer last wrote more than N hours ago") on the run's clock, before the
  sending window and before any claim; counted `enquiry_expired`. A misread limit (not a positive number) expires
  nothing.
- **F3, `cron/followup_close.php` + `FollowUpService::expireStale()`, and `cron/followup_run.php`**: after its own cases,
  the close job expires up to 200 open enquiry follow-ups a pass whose customer is quiet past the limit by the row AND
  by the conversation (a gone conversation closes `cancelled`), oldest first ("the customer last wrote at <time>, older
  than followup_max_age_hours N h"), and prints `expired=N` beside `closed=N`. The run's `due()` leaves such rows
  out.
- **F4, `cron/followup_scan.php`**: one follow-up per quiet spell — a conversation that already had one for its
  customer's last message, open or closed, is not opened again, with one second chance when that one closed
  `send_failed`; a new message starts a new spell.
- **F5, the run and the sender**: the run's `due()` leaves out a follow-up holding an approved draft, or an uncertain
  draft of its current attempt. A follow-up holding a pending draft stays in, as before: the run skips it itself, after
  its colleague, gone and owned-number closes (5.18.50's M1; docs/75 G9 also named pending, a build deviation). The
  sender handles one draft of a follow-up a pass (`enquiry_second_draft`); never sends a draft whose attempt is taken — a
  send recorded for it (the follow-up's attempts, or a `followup_sends` row for it), or a sibling sent or settled
  uncertain — but expires it (`enquiry_attempt_taken`, review R106-RT-3); and, after a send, marks the follow-up's other approved drafts `expired`, with one event. A pending draft
  is left for a person.
- **`manifest.json`**: the version line, 5.18.105 → 5.18.106. Nothing else in it changes.

### Rules for whoever edits next
1. **A refusal closes nothing unless the number is shown to be working.** F1 needs three `400`s to `sendText` since the
   draft's approval, each after an outbound delivery on the same channel since the refusal before it. Never loosen
   either half alone.
2. **"Too old" has one definition**: `followup_max_age_hours`, read as the scan reads it. A misread disables F2 and F3;
   it never falls back to a number.
3. **`due()` without its two new arguments is exactly 5.18.105's query.** Only the run on Uganda passes them.
4. **The 5.18.106 boundary is `tests/fixtures/r106_revert.php`** (`R106_DECLARED`, `R106_HELD`, `R106_MARK`), judged by
   `tests/quote_followup/U_unjam.php` U20–U24. Every hunk in an existing file carries a `5.18.106 (root docs/75 §…)`
   marker in its own lines or in the 30 above it. Edit the list and the marker together.

### Tests
`tests/quote_followup/U_unjam.php` (section U of `tests/test_quote_followup.php`): each of F1–F5 through the real crons
(the sender at a fixed Kampala moment; the run, the scan and the close job on the real clock), South Sudan unchanged
beside each, the 5.18.106 boundary against 7835906 from Git, and 5.18.106's added runtime lines under the PHP 7.4 rules
with no setting 7835906 does not already read (U24). `tests/quote_followup/mutants_U.php`: one weakened copy per fix,
per bound and per review finding, each caught. On the unfixed 5.18.105 tree, every case of a fix fails.

The older boundaries are re-pointed on purpose, never weakened: `r105_less_build()` takes 5.18.106 out first
(`r106_less()`, against 7835906 from Git), so every boundary that reads through the 5.18.105 layer meets 7835906's tree
as before, and `tests/log_mask` D judges `r106_less()` of the root. H03 places its enquiry row two days before the real
clock (F3 leaves a stale row out of the run's `due()`); G04 asserts claim mode's close is counted
`ledger_tries_exhausted`, never F1's count; the version pins move to 5.18.106.

### Known limits
- `followup_close` still reads only the 200 earliest-due rows for a reply (CASE C).
- Record mode's ledger keeps one row per ref, so a draft that fails and then succeeds loses its send from the ledger
  (5.18.104, §H.2.5.5). F1 makes it rarer.
- The Follow-ups screen still lists a pending draft of a closed follow-up until Reject.
- **A number that is down still holds the sender's ten places** outside claim mode: its refused drafts are neither
  closed by F1 (it delivers nothing) nor taken per handset, so while ten or more of them are the oldest approved drafts,
  every other number's enquiry drafts wait until F2/F3 expire the down number's customers (at most
  `followup_max_age_hours`). As before 5.18.106 (review R106-RT-2); claim mode takes one draft per handset.
- A follow-up holding a pending draft takes one of the run's places each pass until a person decides (as before).
- **A number that flaps** — down at each of three sender passes, up long enough between them to deliver something
  else — has its refused drafts closed `send_failed` although none was tried while it was up. It takes an outage timed
  to every pass; F4 gives the spell one second chance.
- **F4's two reads scan `followups` once per candidate conversation** (its only index on `conversation_id` is partial,
  open rows; so does 5.18.104's quote clause, by phone). Measured on synthetic books, one scan query: 8,000 conversations
  (800 quiet 1–14 days) and 6,000 follow-ups — 0.37 s before, 0.67 s with F4; 15,000/1,500/10,000 — 0.97 s, 2.1 s;
  30,000/3,000/20,000 — 3.6 s, 7.5 s. With `CREATE INDEX … ON followups(conversation_id, last_customer_at)` F4 costs
  nothing (0.48 s, 0.86 s, 3.8 s). Not added (docs/75 §G8): the scan runs once in ten minutes inside master's 300-second
  cycle. If it ever is slow, that index is one migration.

## 5.18.105 (root docs/74 §H.3.1; built 2026-11-09, not deployed) — Uganda: no phone number in any log line — 35 edits covering 37 log statements in 19 files, PluginLog::tail(), the report's BY NUMBER columns padded by characters; messages, sends, screens and stored records unchanged; no new setting; no migration

### Why
The owner's rulings of 8 and 9 Nov 2026 (root docs/07, 5.18.104's known limit 13). On 8 Nov: 5.18.104 deploys as built,
and 5.18.105 masks the four log lines that carried a customer's number, ready before step 12 (`offers-live`) is
switched on. Later on 9 Nov, after the design found about 25 more such lines on Uganda every day: 5.18.105 masks
**every** log line that can carry a phone number on Uganda (option B); the chase (step 6) does not wait for it, and
`offers-live` still does. The design is root docs/74; where it and an earlier spec differ, docs/74 is right.

### What (log text only; the same lines change on South Sudan, and nothing else does there)
- **LN-01 … LN-35** in the 19 log files: `evo_webhook.php`, `cron/staff_ssp_report.php`, `lib/QuotationService.php`,
  `lib/WaAutoReplyService.php`, `cron/bidal_summary.php`, `cron/cashbook_reconcile.php`, `cron/cash_carry_reminder.php`,
  `cron/wa_watchdog.php`, `cron_invoice_notify.php`, `cron_quote_wa.php`, `webhook.php`, `cron_evo_sync.php`,
  `cron_wa_sync.php`, `cron_overdue_email.php`, `cron_leads.php`, `cron_lead_alerts.php`, `includes/notify_actions.php`,
  `includes/post/post_kyc.php`, `includes/post/post_cashbook.php`. Where a line named its record already, the number is
  simply dropped; where it named nothing else, a record id takes its place (conversation #, client #, lead #, the
  invoice number); the webhook log's three phone fields show `••••` and the last two digits. `evoLog` masks every line
  centrally (`PluginLog::mask()`), so its three call sites are unchanged.
- **`lib/PluginLog.php`** gains `tail()`: `••••` and a number's last two digits, or `none` without a digit — the form the
  Sales numbers admin already shows.
- **`tools/sales_followup_report.php`**: the BY NUMBER row pads each cell by characters, not bytes, so `••••57` and a
  four-digit count print as two fields again.
- **`manifest.json`**: the version line, 5.18.104 → 5.18.105. Nothing else in it changes.
- The deploy never runs the switch tool, and a rollback goes back to 5.18.104 with every step as it was — which brings
  the numbers back in all 37 statements.

### Rules for whoever edits next
1. **On Uganda no log line carries a phone number.** A new or changed log line names an id, a count or a code. A
   number goes through `PluginLog::tail()`, or is not logged.
2. **5.18.104's rule 1, "a redeploy starts dark", governs a redeploy of 5.18.104 only.** 5.18.105's deploy and rollback
   keep every ladder key as found and never run the switch tool.
3. **The 5.18.105 boundary is `tests/log_mask/declared.php`** (section D of `tests/test_log_mask.php`). It loads the one
   list and marker, `R105_DECLARED` and `R105_MARK`, from `tests/fixtures/r105_revert.php` — the layer through which
   every older boundary reads 5.18.105 out — so there is one list, never two. Every hunk in an existing file carries a
   `5.18.105 (root docs/74 §H…)` marker in its own lines or in the 30 above it, and none carries 5.18.104's. Edit the
   list and the marker together, never one without the other.
4. **Names, e-mail addresses and amounts are not ruled on.** The ruling covers phone numbers only.

### Tests
`tests/test_log_mask.php` (sections under `tests/log_mask/`): each masked line driven through its real path with a
weakened copy that puts 994d660's line back, `tail()`, South Sudan, the chase's precondition, the boundary against
994d660 from Git, the logging rule on 5.18.105's lines and on the rest of the plugin, and the report's columns.

The older boundaries are re-pointed on purpose, never weakened, in one of two ways (`tests/fixtures/r105_revert.php`):
- **Through the layer**, `r105_less()`: the judged tree with 5.18.105 taken out against 994d660, read from Git. Read
  this way: quote_followup N and M01, quote_agent_copy J, catalogue_direct I (5.18.103's boundary) and quote_from_ucrm
  I (5.18.102's) from their I0, TL14's main scan and its set of files from Git, test_quote_company I4 for the files
  outside `QC_I4_102`, and test_quote_summary M (`webhook.php` through `r105_file()`, its two P7 hunks then taken out
  by their markers and the rest held to f2055baf; missed by the build, found by the suite).
- **By exact text**, `r105_revert()`: `includes/post/post_cashbook.php` with LN-35's marker line and logged line put
  back, each found exactly once — fixed text for that one file, not Git; every other file comes back as given. Read
  this way: test_bank_boundaries' `src102()` (section A, and the menu-link blocks F reads) and
  test_cashbook_physical_list M. A checks the result against 994d660's bytes from Git.

The weakened copies that plant an edit 5.18.105 did not make each assert, from the planted file, that the edit stands
outside every 5.18.105 marker's window and at least 31 lines from each; otherwise the copy is not made, a failure:
- through the layer: QN11 (N03) and QN8 (N04) in `tests/quote_followup/mutants_N.php` — QN8 moved from `CD_I_KEPT`,
  12 lines above catalogue_direct I0's marker, to test_quote_company's I3; MI7 (I2) in
  `tests/catalogue_direct/mutants_I.php`; MI5 (I3) and MI7 (I5), re-anchored to `logQuote()`, in
  `tests/quote_from_ucrm/mutants_I.php`; W-r105a (I4) in `tests/test_quote_company_mutants.php`;
- through `r105_revert()`: BM-r105 (A) in `tests/test_bank_boundaries.php` and W-r105 (M) in
  `tests/test_cashbook_physical_list_mutants.php`;
- in the test itself: M's control in `tests/test_quote_summary.php`, one character planted in the raw `webhook.php`
  and read through the layer's own `r105_revert_file()`, which must leave it (one unmarked hunk).

The other boundaries have no such copy of 5.18.105's. M01's and J's copies are 5.18.104's own; two of them, QM-M11 and
PW-J2, plant into 5.18.105 files (`tools/sales_followup_report.php`, `webhook.php`) and do not assert where they stand.
TL14's plant controls read their own copy, never the layer (gap 8). test_bank_boundaries F has none: the files it reads
through `src102()`, `includes/navigation.php` and `tabs/admin/ceo_dashboard.php`, are not ones `r105_revert()` changes.

5.18.104's TL40 control (`tests/sales_followup_tool/TL_tool.php`) is judged at one fixed moment, 7 Nov 2026 12:00
Kampala, not at `time()`: from 12 Nov its fixture chase fell before the steps' switch-on stamps, Q3-ON then answered as
Q5-ON, and the control failed on every run (root docs/74 §S.3).

## 5.18.104 (root docs/73 §H.2.3; built 2026-11-06, not deployed) — Uganda: the sales follow-up — a read-only report, quotations tracked and chased, a morning list per salesperson, voice notes heard through OpenAI with an instant reply meanwhile, offers on the Evolution numbers, the agent's copy of the quotation e-mail; one send ledger; everything OFF; South Sudan unchanged; migrations 089, 090, 091

### Why
The owner's decisions D8–D16 (root docs/72 §B), approved with every default on 5 Nov 2026 (root docs/73 §Q: Q1 is
unanswered, so the composed salesperson forms of the chase stay held while `sf_persona_confirmed` is unset). The design
is root docs/73: Part F (P1–P3 and what every part shares), Part V (P4, P5), Part O (P6), Part P (P7).

### What (Uganda only — `StaffJobsGate::applies($config, $dataDir)` first, then each part's own switch; all OFF)
- **P1** `tools/sales_followup_report.php`: a read-only report over a copy of the book. **P2** every Uganda quotation
  tracked (`quote_tracker`) and chased on day 1, 3 and 7 with the approved wording; it stops when the customer writes, a
  person takes over (C7, `lib/HumanTakeover.php`), STOP, acceptance or expiry. **P3** a morning list per salesperson
  (quote numbers and counts only) and the staff page `tabs/sales/my_quotes.php`.
- **P4/P5** voice notes fetched and transcribed through OpenAI in four rungs (measure, dry run, transcript to staff, the
  AI answers in text), each with its own check; until then an instant acknowledgement 07:00–21:00. The key is never
  printed: pages say "set" or "not set".
- **P6** offers on the Evolution numbers: an admin screen (`tabs/engage/wa_offers.php`) that exists only while the
  offers test step is on; a daily batch to customers warm in the last 30 days, from the number they chatted on, STOP on
  every message. **P7** the agent who made a quotation in a visible Cc of the plugin's quotation e-mail.
- **One ledger, one budget per handset** (`wa_auto_sends`, `lib/WaSendBudget.php`): every automated proactive send
  claims before it sends and settles after; replies and staff alerts are recorded, never deferred. At most 60 a day
  per number, 15 an hour, 60–180 s apart, 08:00–20:00 Kampala, never Sunday; chases first, offers use what is left.
- **cron/master.php**: four jobs LAST in `$_m_jobs`, in this order and with these bytes (ruling R1) — `quote_chase`
  540 s, `quote_daily_list` 240 s, `ai_media` 60 s, `offers_send` 240 s — each `'uganda' => true` with its `'flag'`; a
  job marked so is dispatched only on Uganda and only while its switch is on (no run, no schedule row).
  `tools/cron_status.php` lists a dark one `OFF (switch)` on Uganda and never lists the four on South Sudan.
- **Migrations 089, 090, 091** each verify themselves (a `_schema_checks` row); their tables stay empty off Uganda.

### Rules for whoever edits next
1. **Every 5.18.104 switch goes through `tools/sales_followup.php`** (`show`, `on`, `skip`, `off`, `--check`, `set`,
   `erase`, `doctor`) — never `tools/set_config.php`, never a hand edit. One order (C6): a step turns on only after the
   step before it passed its check. `off all --rollback` is the one rollback sequence, and a redeploy starts dark.
2. **A new automated WhatsApp sender claims in the ledger first** (`WaSendBudget::claim`, then `settle`); one that only
   reports sends is a record-only hook. Never send around the ledger on Uganda.
3. **Never reorder or rewrite master's four lines.** `tests/test_master_104.php`, `tests/test_cron_keepalive_order.php`
   and the offers switch's own precondition read them byte for byte; every new job bounds itself by `$_m_deadline`.
4. **Staff-facing WhatsApp texts carry quote numbers and counts only**; customer names only on a staff page, own leads
   only. New logs carry counts and fixed codes only.
5. **The boundary**: `tests/quote_followup/declared.php` is the one merged declared list of every file 5.18.104 adds or
   changes; `quote_followup N` holds the tree to it from Git against 221c9dc, and every hunk in an existing file
   carries a `5.18.104 (root docs/73 §H…)` marker. Edit the list and the marker together, never one without the other.

### Tests
`tests/test_quote_followup.php` (A–N and OH), `tests/test_wa_send_budget.php`, `tests/test_sales_followup_tool.php`,
`tests/test_master_104.php`, `tests/test_sales_followup_report.php`, the `tests/test_voice_*` files,
`tests/test_media_foundation.php`, `tests/test_migration_090.php`, `tests/test_openai_transcriber.php`,
`tests/test_wa_offers.php` and `tests/test_quote_agent_copy.php`, each with weakened copies that must fail it. The
5.18.103 boundaries now judge this tree with 5.18.104's declared files and hunks taken out (221c9dc, from Git).

## 5.18.103 (2026-11-01) — Uganda: plans and hardware straight from uCRM (the uCRM catalogue), behind an admin's switch; standard quotations in one click; nothing linked; South Sudan unchanged; no migration

### Why
The owner, 1 Nov, after 5.18.102's links proved hard to make by hand: *"i dont want to link plan … where it will show all
the plans from ucrm. remove or hide plugin plans"*, *"show all the things of hardware … same like website and give standard
one click predefined quote"*, and *"i will not create quotation from plugin until next build"* (root docs/72 §A, D6, D7).
The design is root docs/72 §G, reviewed adversarially before it was built (§G.15).

### What (all behind `QuoteOrganization::setting(...)['on']` with an integer id; and the uCRM catalogue's switch)
- **The switch, OFF until an admin turns it on** on the new uCRM catalogue screen (`tabs/sales/ucrm_catalogue.php`, tab
  `ucrm_catalogue`, Plans or Hardware permission — admins by default). Turning it on reads uCRM fresh and needs at least
  one plan offered and the installation product set and passing its rules; turning it off reads nothing. Off = 5.18.102
  exactly for the forms and the quotations: a deploy changes nothing an agent sees; an admin's menu (Plans or Hardware
  permission) gains the screen's entry, below.
- **The store: the table `ucrm_catalogue` in plugin.sqlite3, through `lib/UcrmCatalogue.php` (new)** — the switch, the
  installation product, the products kept off the forms, and up to ten standard quotations (ids only, never a price).
  One record per act, with who and when; a change ends the record in force and keeps it. Read only behind the gate, so
  South Sudan never gets the table. Never a configuration key (web and cron read the configuration from different
  places).
- **What is offered (`UcrmQuoteLines::offered()`)**: a plan is a uCRM pair — a service plan passing 5.18.102's rule 6 and
  exactly one counted product spelled like it (counted before judging) at its 1-month price; hardware is every counted
  product the website would show that passes 5.18.102's product rules, is not spelled like a plan, is not the
  installation and is not kept off, grouped kits / accessories as the website groups them. `public_price_exclude` is
  not read. Every item carries a token (sha256 over id, name, price in cents and unit, computed in PHP only).
- **The KYC form (switch on)** draws those items by uCRM id — no `package_choice`, `device_id` or `hw_cart_json` input at
  all — the standard-quotation buttons (fill, never submit), quantities up to 99, no Fiber card (0 Fiber plan rows on
  Uganda, QL-G1 of 1 Nov), and, when uCRM cannot be read, the last good list marked out of date with Cash disabled:
  Credit still goes in. Marker `ucrm_quote_form = 5.18.103-direct`.
- **A direct sale (`resolveDirect()`)** is priced once, before any write; a Cash sale collects exactly the total and is
  refused on a changed total or a changed item (`CASH_ITEM_CHANGED`, the tokens); a missing plan or an unreadable cart is
  refused before anything is written; an unpriced Credit sale is registered with its ids and `P1_DIRECT`. Stored with
  `quote_sale_entry = 'web-direct'` (5.18.102 reads it as `app`), `quote_item_ids`, the direct source mark; the server
  sets `package_choice` and `device_id` to `''` and rebuilds `hw_cart_json` (`id 0`, uCRM's names and prices, no product
  id) before the duplicate check, the uCRM create and the record.
- **The switch on:** a form opened before it, the retailer app and the mobile API are `app` (unpriced, as 5.18.102 reads
  them); **the switch off:** a direct form's post is refused ("reload the form"). Stored applications keep their branch
  whatever the switch says; with it on, a 5.18.102 web application gets no Make the quotation and the card says to make
  its quotation in uCRM by hand.
- **Retries and Make the quotation:** stored direct lines re-confirmed by the rules (never "kept off"); an unpriced one
  resolved again ("kept off" applying); the Cash rule (P2) and P3 as before; no link ids recorded. With the quoting
  organization off, KycCrmSync and `retry_quote` never quote a direct application.
- **Send Quotation and lead quotes (switch on):** uCRM's plans and hardware picked by id, the standard-quotation buttons;
  every picked line re-priced inside `QuotationService` (so the mobile API's sends too), a changed price refused, a
  `productId` on a line not picked removed; the sends' types, events and `quotes_log` rows unchanged.
- **The link store is frozen** while the switch is on: link saves and clears refused, a deleted plan or kit row ends no
  link. The Plans and Hardware screens show one card pointing to the uCRM catalogue.
- **The menu:** wherever the quoting organization is in force, the uCRM catalogue's entry for those who may see Plans or
  Hardware, whatever the switch says — with the switch off, the one change to the pages.
  `tests/test_cash_in_hand_p3b_south_sudan.php`, which holds the Cashbook, landing and CEO pages to 5.18.94's bytes,
  takes exactly that entry out and counts it (rewritten on purpose; two weakened copies of `navigation.php` show the
  count is not idle).
- **No migration.** `manifest.json` moves to 5.18.103 and the tests that pin the version move with it.

### Operator action (root docs/72 §G.14)
1. On the uCRM catalogue screen: set the installation product; keep off the forms any product that is not hardware (a
   fee, a service); read the plans offered and the reasons for the rest.
2. Add the standard quotation(s) the agents should press.
3. Turn the switch on. The screen lists the 5.18.102 web registrations still waiting with no quotation: make theirs in
   uCRM by hand.
4. Stock deduction at job completion matches cart titles to stock categories: title the categories as in uCRM (the deploy
   counts the hardware with no category of the same title).

## 5.18.102 (2026-10-27; D14, 28 Oct) — Uganda's plugin quotations take their lines and prices from the uCRM Product an admin linked to each plan, kit and the installation; a Cash sale collects the quotation's total; "Prepared by" filled; South Sudan unchanged; no migration

### Why
The operator, 27 Oct, of quotation 000314: *"currently plugin creating this quotation which is not good for us its
passes wrong information"* — and asked whether the plugin takes its prices from uCRM. It did not: every KYC line was
priced by the plugin (`customer_price`, the browser's kit price), the NOTES box carried internal text ("PENDING |
Auto-generated … Sales: … Priority: …"), "Prepared by" named nobody of ours, no installation line was ever added on a
Starlink sale, and the cash collected was computed apart from the quote. The operator's decisions (docs/71 §B, D1–D6):
keep the auto-quote and fix it; the installation is a separate line only when DishNet installs; a "Sales Person" client
attribute (key `salesPerson`) for "Prepared by"; no auto-quote when anything is unpriced, and the agent told; the cash
equals the quotation's total; cut on 5.18.101.

D14 — the operator, 28 Oct, *"use name of ucrm sync it with plugin"*; asked what they meant, they chose: *"Pick the
product per item — On the Plans and Hardware screens (Uganda), an admin picks the uCRM Product for each plan and kit
from a list. The plugin then shows that product's name and price and matches by that link, never by spelling. Nothing
is guessed."*, into 5.18.102, re-cut, retested and rehearsed before it is deployed (docs/71 §R.0). The first build
matched each item to a uCRM product by spelling; D14 replaces that with the link an admin makes.

### What (all behind `QuoteOrganization::setting(...)['on']`: the Uganda tenant, unless `ucrm_quote_organization_id` is 0/off)
- **`lib/UcrmQuoteLines.php` (new), the one resolver.** It reads uCRM's Products and Service Plans (`limit=500`, the
  quote's own client) and prices each item from the uCRM Product an admin linked to it, by id: a plan from its linked
  Product and its linked Service Plan's 1-month price (linked on the Plans screen), a kit from its linked Product
  (Hardware screen), the installation, when DishNet installs, from the Product linked on the Hardware screen's
  installation card. No name is matched, and `ucrm_product_id` is never read. An item without a valid link is
  unpriced: not linked, linked to a row since replaced, linked under another quoting organization, two active links
  (which count as no link), or a linked product or service plan uCRM no longer lists, archived, priced at 0, taxable,
  with more than 2 decimals or a differing invoice label. A kit and the installation linked to one product are both
  refused (rule 8). Fiber on Uganda is always unpriced. A failed read is never cached.
- **The link store: the table `ucrm_quote_links` in plugin.sqlite3, through `lib/UcrmQuoteLinks.php` (new).** One
  record per act of linking — the row by id and stamp, uCRM's ids, the quoting organization, the names at link time,
  the admin — and a relink or an unlink ends the record and keeps it (history). It is created lazily and read only
  behind the gate: 5.18.101 never reads it, and a rollback leaves it as it is (docs/71 §R.1, §R.7.4). The link and
  unlink writes (`ucrm_link_save`, `ucrm_link_clear`) are admin-only, judged on the account record re-read fresh by id,
  with the screen's own-page check; a relink or an unlink says how many applications were quoted under the previous
  link, and the Orders screen lists them (`&quote_link=N`).
- **The entry rule.** Only this release's web KYC form (`ucrm_quote_form` = 5.18.102) is priced. App and mobile-API
  sales, a form opened before the deploy, and every application saved before it are not, and are quoted in uCRM by
  hand (docs/71 §R.4.2).
- **Make the quotation** on the Orders card: admin only, for a web registration left with no quotation; the same
  implementation as `retry_quote` (`KycService::makeQuotation`); it never makes a second quotation — one uCRM already
  has for the client is found and recorded instead — and it records the `quote_link_ids` it used (docs/71 §R.4.8,
  §R.4.4).
- **Auto-Map and `set_product_mapping`** answer 409 on Uganda with the gate on: plans and kits are linked on the Plans
  and Hardware screens (docs/71 §R.2.6).
- **The KYC quote** (new and existing customers, the cron/admin retry, `retry_quote`, Make the quotation): made only
  from those lines, with productId; notes = the Settings prefix only; who sold, connection, priority and installation
  in adminNotes. An unpriced Credit sale is registered with no quote (P1; for a web sale with an item not linked yet,
  `P1_UNLINKED`: "Do not make it by hand — once the item is linked, an admin makes it from the Orders card") and the
  agent told; a Cash sale is refused before any write when it cannot be priced, when it does not post the total the
  form showed (`ucrm_total_seen`), or when a link changed while the form was open; over the auto-quote limit, P3. A
  retry never re-prices a Cash sale: it is quoted only when its lines total the cash collected (P2 otherwise).
- **The cash** — wallet check, debit, uCRM payment, `amount_charged`, collection — equals the quotation's total.
- **"Prepared by":** the client attribute keyed `salesPerson` (exactly one, never id 1) is PATCHed after the create and
  the company check, before any payment or quote, whether or not a quote follows. Best effort; ids only in the log.
- **The created quote is read back** and a mismatch (other prices, a tax uCRM added) recorded for the Orders card.
- **The form** shows each linked row by its uCRM name and price, asks "Who installs?", keeps one total for every place
  it shows one, and disables Cash when the total cannot be priced. **Send Quotation and leads:** plans priced through
  their links, the exact lead pre-fill, no 0-priced line sent, no lead notes in the customer's WhatsApp. **The fallback
  PDF:** Uganda's header and five terms. **No Delivery Acknowledgment PDF on Uganda.** **The product push** (Sync All,
  the per-row sync, the save-time sync) is refused on Uganda — prices are set in uCRM Products. The Orders card shows
  the installation answer and a mismatch.
- **No migration.** `manifest.json` moves to 5.18.102 and the tests that pin the version move with it.

### Operator action (docs/71 §R.6, which amends §M: steps 1, 2 and 4 keep §M's numbers; step 3 replaces its spelling rule)
1. Before the deploy, record 5.18.101's deployment in docs/07 (the 5.18.102 deploy script takes its baseline from it).
2. Add the uCRM client custom attribute "Sales Person", key exactly `salesPerson`.
3. Prepare uCRM and decide the picks: for each plan sold, one Product and one Service Plan spelled alike, with equal
   1-month prices, and no other service plan, active or not, spelled like that plan; no service plan carrying a price
   of its own other than its 1-month price, and fewer than 200 service plans in all; for each kit, a Product not
   spelled like any service plan; one installation Product, which no kit is linked to; each priced above 0, Taxable
   off, invoice label empty or the same as the name. Run the deploy script's `--check` (it changes nothing; its sheet
   lists, per plugin item, the uCRM items with the same spelling — a hint only), and decide each pick on paper, by
   uCRM id. No link is written before the deploy.
4. Leave Settings → "Quote notes prefix" empty, or put in it only text meant for customers.
5. Tell the agents before the copy: until an admin says it is done, Uganda sales are registered as Credit, or wait; no
   quotation is made by hand for a web KYC registration whose screen says "Do not make it by hand". Tell every admin:
   no link, unlink, or plan or kit save from the moment the deploy starts until it prints its last line.
6. Deploy, at a quiet hour.
7. Once the deploy has printed its last line, link as an admin: on Plans each active, non-Fiber plan; on Hardware each
   active, non-Fiber kit, and the installation card. The deploy prints the counts still to link. A kit row the import
   tool made for the installation product is deactivated rather than linked.
8. Run `--after-only`: it judges every link. Pass it only when every offered item resolves, or carry
   `--accept-unpriced` for items left unlinked on purpose. Then an admin presses **Make the quotation** on the Orders
   card of each web registration that shows it, after checking the customer in uCRM, and only where it has no
   quotation.
9. Tell the agents that Cash is back, and that the window's web registrations are quoted by an admin, never by hand.
   Every other registration left with no quotation is quoted in uCRM by hand, as its screen or its Orders card says.
10. The next real KYC quotation is the second proof.

### SAFETY
- Uganda only: every line, price, total, refusal, attribute, link and text 5.18.102 adds is read through
  `QuoteOrganization::setting(...)['on']`. With it off (`ucrm_quote_organization_id` 0 or off), and on South Sudan,
  every request, record, message, PDF and page is 5.18.101's, and the link store is never opened.
- One resolver, one join: a Uganda quote line is priced by `UcrmQuoteLines` from uCRM's Products and Service Plans,
  read with the quote's own client, and the link an admin made is the only join between a plugin item and a uCRM
  product. Never from the browser's title or price, `customer_price`, `ucrm_product_id`, a name, or a cached failure.
- Never send a line at price 0, and never match by name: an unlinked item, a link the row's stamp or organization no
  longer fits, two active links, a taxable line or an unreadable catalogue refuses a Cash sale before any write and
  leaves a Credit sale with no quote, the agent told why.
- The cash collected — wallet check, debit, uCRM payment, `amount_charged`, collection — is the quotation's total. A
  retry never re-prices a Cash sale.
- Never a second quotation: Make the quotation and `retry_quote` look for one uCRM already has for the client first,
  and a failure after the POST is never answered "No quotation was made". An answer without a quotation id (a timeout
  or a 5xx, which can follow a quotation uCRM made) says uCRM "did not confirm" it and that it may have been made.
- "Prepared by" is the client attribute found by its key `salesPerson`, exactly one, never id 1 and never South Sudan's
  ids; it is PATCHed after the create and the company check. A log line carries ids only.
- Internal text (who sold, connection, priority, installation) goes to `adminNotes`, never to the customer's `notes`.
- No product push on Uganda: prices are set in uCRM Products.
- Every quote-create path goes through the resolver and the company check before it ships; `test_quote_from_ucrm`
  section I holds the inventory of those paths.
- Tests: `tests/test_quote_from_ucrm.php`: 1353 passed, 0 failed, in ten sections A–I and L, without the
  weakened copies. By section: A 146, B 60, C 410, D 15, E 8, F 58, G 205, H 126 (its 71
  browser checks among them), I 30, L 295.
  - A: the resolver.
  - B: the KYC submission, its cash and its order of writes.
  - C: the retries, and Make the quotation.
  - D: "Prepared by".
  - E: the read-back.
  - F: Send Quotation and leads.
  - G: the PDFs, the push, Settings and the Orders card.
  - H: the KYC form, driven in headless Chromium.
  - I: the release's boundary, measured from Git against `f2055baf`. It covers the declared files, the kept files and
    migrations, a 5.18.102 marker on every runtime hunk, `php -l` and the PHP 7.4 rules on added PHP, the quote-create
    sites, the resolver's construction sites, and this entry.
  - L: the links — the store, the two actions, the judge, the picker, the link column, what was quoted under a link,
    and the gate off never opening the store.

  The weakened copies: 368, each one fault planted in a copy of the plugin, in `tests/quote_from_ucrm/mutants.php`
  and `mutants_<Letter>.php`. The review's first round ran all 285 it had on that round's final tree, and each was
  caught by the section that guards it (285 passed, 0 failed). Its second round (below) adds eight and re-anchors
  ML37b (its A and C halves); those, and the copies whose assertions it changed (ML19, ML19b–ML19i, ML57, ML70,
  ML83a–ML83c, MI11), were run on the second round's final tree, and each was caught. Rounds three to eleven
  (below) add ML85a–ML85l, ML86a–ML86k, ML87a–ML87g, ML88a–ML88e, ML89a–ML89e, ML90a–ML90m, ML91a–ML91g, ML92a–ML92l
  and MG26–MG28; those 75 were run on the final tree, and each was caught by the section that guards it
  (75 passed, 0 failed).
- `tests/test_quote_company.php` (5.18.99's) rewritten on purpose (docs/71 §P.3, §R.9.2): 291 passed, 0 failed
  (its weakened copies, `tests/test_quote_company_mutants.php`: 83 passed, 0 failed). Its S journey is still
  byte for byte `ce7ac388`'s for South Sudan and for Uganda with the setting off.
- Rewritten on purpose (docs/71 §R.9.2), each passing, 0 failed: `test_kyc_crm_messages` (60),
  `test_notify_kyc_quote_send` (26), `test_notify_kyc_race` (15), `test_quote_summary` M against `f2055baf` (57) and
  `test_bank_boundaries` (157); `test_kyc_crm_create` (147 passed) and `test_notify_quote_once` (20) run unchanged. The
  distributor and cashbook version pins and the two planted-date tests (docs/71 §P.3), each 0 failed:
  `test_distributor_apply` 61, `_link_ucrm` 33, `_notify` 66, `_registry` 59, `_territory` 47,
  `test_cashbook_physical_list` 496, `test_field_cash_in_currency` 48 and `test_staff_manual_entry_currency` 36.
- A review of D14 (five lenses: money, the gate, the flows, security, the tests; each finding verified) confirmed
  fourteen findings and refuted five. Each is fixed, with a test that fails without the fix and a weakened copy that
  the test catches:
  - a kit row deactivated with its link left in force was quoted beside the installation (rule 8 at use);
  - a failure after Make the quotation's POST was answered "No quotation was made";
  - a link save with the quoting-organization setting invalid said "changed — try again";
  - this entry still described the spelling rule;
  - Send Quotation's lead hint, its "not priced" alert, the form's installation reason (a title only), the Orders
    card's found-quotation line, and the form's default plan and kit by uCRM's names;
  - five test gaps: the gate off on the KYC paths, the Hardware picker, the cron retry's link ids, L19's posts, and
    C9 without the marker.
- A second round of that review confirmed six more findings, two of them one defect seen through two lenses, so five
  fixes. Each is fixed, or for the link save's order of checks pinned, with a test that fails without it and a
  weakened copy that the test catches:
  - the save let an inactive kit row be linked to the installation's product, which use then refused: rule 8's kit
    half now applies at save as at use, and an inactive row's refusal does not tell the admin to deactivate it;
  - an answer from uCRM with no quotation id, which a lost answer after a quotation it made also gives, was answered
    "uCRM did not make the quotation"; it now says uCRM did not confirm it and that it may have been made;
  - three test gaps: the link save's setting check coming after the admin and own-page checks, L19b's paths running
    to their end, and a control on this entry's own check.
- Rounds three to eleven checked each round's fixes, by behaviour and by tests, each finding shown by a run. None
  could duplicate a quotation. Fixed, each with a test that fails without it and a weakened copy that it catches:
  - after an answer that may follow a quotation uCRM made (a lost answer, an answer with no id, a Throwable inside
    `postQuote`), the Orders card still said "No quotation was made" with the stored refusal's "make it by hand". The
    application now records `quote_unconfirmed_at`, and with the gate on the card says "Making the last quotation
    did not finish" and "It may have been made in uCRM.", with a sentence that names Make the quotation only where
    its button is drawn. A press whose guard finds no quotation removes the key, by the row as stored; an
    unreadable list keeps it; a failed removal stops the press. A failed write of the key is logged, ids only,
    and never answers in place of the answer it follows. With the gate off the card is 5.18.101's byte for byte;
  - while a press is in flight (its claim younger than 15 minutes, no quotation recorded) the card says "Making a
    quotation for this application has not finished" and tells the reader not to make one by hand in uCRM but to
    wait and open the Orders screen again;
  - a press that died after its POST (a fatal error, a killed process) leaves only its claim. Once the claim has
    expired, and no refusal was recorded after it, the card says the last quotation did not finish; the press that
    takes over such a claim records `quote_unconfirmed_at` first, so the mark outlives the claim. A refusal
    recorded after a claim is shown as the refusal;
  - which came first, a claim or a refusal, is read from `quote_refused_ts`, an epoch the two refusal writers a press
    reaches now record beside `quote_refused_at`, never from that local time, which a change of zone shifts; a
    refusal with no epoch counts as before the claim, so the card errs to "did not finish"; and a claim is stamped
    after any refusal already recorded, so another request's refusal in the claim's own second, or one a clock step
    put ahead, never reads as the claim's own; that stamp moves only for a refusal less than 15 minutes ahead, an
    epoch past a claim's lifetime never settles it, and a press's own refusals are never stamped before its claim;
  - test gaps: a card that died passing as "no box", each card's sentences unpinned (then pinned only as substrings,
    then only to the first `</div>`, then not from the box's opening), an `\Error` after the POST, the key held from an earlier press, a refusal
    shortly, days or a year before the claim, a P1, P2 or R2 refusal after it, a claim and its refusal aged apart, the refusal's own text, a claim long expired, the key written under the
    claim's lock, a claim with no refusal at all, an expired claim with the gate off, and two checks (C19's
    `retry_quote` half, MG26) that did not show what their labels said.
- Limitation: no PHP 7.4 runs here. Section I and `test_quote_company` I6 check the 7.4 rules on the added PHP's
  tokens, and the server's PHP lints every changed file after the copy.

### Known limitations (recorded, accepted — docs/71 §N, §P, §R.6)
- Right after the copy nothing is linked: until an admin has linked every item the form offers, every Uganda Cash sale
  is refused and every web Credit sale is registered with no quotation (docs/71 §R.6).
- What uCRM 4.5.33 does with a quote line's `productId` is not measured; every KYC quote is read back after it is made.
- A Uganda credit KYC customer's payments each log "Delivery PDF generation failed … skipped" and read their payments
  once more (`webhook.php` kept byte for byte); with `kyc_messages_like_crm` off a Uganda Cash customer would get the
  "Request Confirmed!" welcome (docs/07 records it on since 25 Sep).
- The retailer app and the mobile API cannot answer "Who installs?" or send the total they showed: a Cash sale from them
  is refused, and a Credit Starlink New Connection gets no quotation (the Orders card says so; the app does not).
- Send Quotation's panel manual form is stopped by the page on a 0-priced line; its handler (`post_leads.php`, unchanged)
  drops such a line before the service could refuse it.
- The fallback PDF's tax rows assume a quote carries tax as an invoice does.
- Marking products taxable in uCRM stops automatic quotes until a VAT release.
- Two exposures the review found are older than this release, and 5.18.102 does not widen them (docs/71 §R.17):
  `postQuote` logs uCRM's whole quote answer, the staff's notes among it, for every KYC quotation, as 5.18.101 does;
  and the state-changing GET admin actions of `api_cron_debug.php`, `retry_quote` among them, accept the session
  cookie from another site. Make the quotation narrows the second for quotations (one quotation per client, a claim,
  the account re-read fresh). Both are left for a later release.

## 5.18.101 (2026-10-26) — the WhatsApp quotation summary signs off as DishNet Uganda (Uganda); South Sudan unchanged; no migration

### Why
The owner, 26 Oct: *"also can we update our wroding on whatsapp message we are sending instead of dishent internet
services use relevant wording ?"*. Every Quotation & Order Summary the quote.add webhook sends ended with
"🚀 *DishNet Internet Services*". Asked to choose, the owner picked
**"🛰️ *DishNet Uganda — Starlink, installation & support*"**, for Uganda only. South Sudan, which also sells fibre and
LTE, keeps its line.

### What
- **`webhook.php`, one line:** the summary's sign-off is the owner's wording when `$ugPlans !== false`, the gate the tax
  line already uses (5.18.49), and the old line otherwise. Nothing else in the message or its PDF changes, and
  neither `cron_quote_wa.php` nor `QuotationService` changes. The webhook sends that summary for a quote made in uCRM;
  on Uganda also for a KYC customer's quote (`kyc_messages_like_crm`, on since 25 Sep), and for a quote made on the
  quote screens (Send Quotation) whenever the webhook claims it first. QuotationService's own message
  (`buildProformaMessage()`) is the one the quote screens send when they claim it first, and the one
  `cron_quote_wa.php` sends as the fallback for a KYC or uCRM quote the webhook did not send. It ends "Thank you for
  choosing {company}!" and never carried the phrase.
- **No migration**, no setting, no new file. `manifest.json` moves to 5.18.101, and the tests that pin the version move
  with it.

### Operator action
None after the deploy. The next quotation made in uCRM for a Uganda customer, or by the KYC form, ends with the new
line when the webhook sends its summary, the usual way (see the known limitation below).

### SAFETY
- South Sudan: `tests/test_quote_summary.php` section A still proves its four summaries byte for byte against the
  goldens taken before 5.18.46, and section L that each still ends "DishNet Internet Services".
- Uganda: section L pins the owner's wording as written, not read from the code under test: once, at the very end,
  also when uCRM cannot list its plans, and with no "DishNet Internet Services" left.
- Section J gains two weakened copies of `webhook.php`, each caught: the Uganda line sent to South Sudan, and the old
  line kept for Uganda. Control: against 5.18.100's `webhook.php` the test fails (49 passed, 7 failed): L's three
  Uganda checks, J's two new copies whose anchor is not there, and M's code set and webhook span.
- Section M holds the release to its boundary, measured from Git against the 5.18.100 release commit (`8ff469f5`):
  outside tests and documents exactly `manifest.json` and `webhook.php` change; the manifest by its version line only;
  `webhook.php` by the sign-off alone (5.18.100's line put back gives `8ff469f5`'s file byte for byte); the 11
  declared tests and documents and no other; `php -l` passes. Seven planted faults — another runtime file, an untracked
  one, an undeclared test, a second manifest line, a second change in `webhook.php`, the old line kept beside the new,
  a syntax error — each fail it.

### Known limitations (recorded, accepted)
- Messages already sent are not changed.
- A quote whose WhatsApp the webhook does not send itself goes with QuotationService's own message, which carries
  neither line — as under 5.18.100: from the quote screens when they claim it first, or later from `cron_quote_wa.php`
  when the webhook's send record could not be written, the webhook never ran for it, or the cron reached it first.
- The "Welcome to DishNet Internet!" template on the WhatsApp screen (`ops_kyc_customer_welcome`, South Sudan numbers)
  is a separate, staff-editable template and is not touched.

## 5.18.100 (2026-10-23) — a technician can own a WhatsApp number on the WhatsApp AI screen (Uganda); the number stays a sales line; no migration

### Why
The operator, 23 Oct: a technician's own WhatsApp number, answered by the assistant, for sales and support — and he
stays a technician on install jobs. The owner's staff role was checked in one place only, the Salesperson numbers card
(`SalesNumbersAdmin`), which offered and accepted the three sales roles alone; the registry, migration 087 and every
runtime reader (LineOwner, the hand-over, the lead's owner, OwnedLead, the internal-number guard, the automated-send
policy) ask only "staff-owned and active". The operator's decisions (docs/65 §AE): **D6** a new work SIM, not his
personal WhatsApp; **D1** any technician role, labelled, and no technician's account flagged `is_admin` offered or
accepted; **D4** the number's role stays `sales`; **D2** the leads from his number are his, reached by a bookmark; D3,
D5, D7, D8 and D9 as recommended.

### What
- **The owner rule, one helper:** `SalesNumbersAdmin::TECHNICIAN_ROLES = ['support', 'support_leader',
  'support_engineer']` beside the untouched `SALES_ROLES` — written out, never `StaffDirectory::JOB_ROLES`, which holds
  `admin`. `ownerKind()` reads the staff row alone: `sales` (an active row with a sales role — 5.18.99's rule,
  unchanged), `technician` (an active row with a technician role and no `is_admin`), or `''` for an inactive row, an
  `is_admin` technician and every other role. `owners()` (was `salespeople()`) is the list both forms
  offer, by name, a technician labelled "— technician"; `eligibleOwner()` (was `salesperson()`) refuses at the add and
  at a new owner: "Choose the person the number belongs to.", "That staff member is not active.", "A number belongs to
  a salesperson (role sales, sales_staff or field_agent) or a technician (role support, support_leader or
  support_engineer) whose account is not an administrator's."
- **Unchanged:** the row the card writes — role `sales`, owner `staff`, portfolio `own`, hand-over `owner`, assistant
  on, added **disabled**, "Sales — <name>", id `sales-NNN` — `ACTIONS`, the switch-on gates and the department rules;
  and everything after the card: ChannelRegistry, migration 087, StaffDirectory (his role, so his install jobs),
  LineOwner, AlertService, AiLeadService, OwnedLead, InternalNumbers, AutomationPolicy, the worker, the brain and its
  persona, the webhook. No migration.
- **The card's words** (`tabs/engage/wa_ai_setup.php`): the intro, the empty list, the owner placeholder and the
  display-name example name both groups; the add hint and the taken-instance refusal say "person". The title stays
  *Salesperson numbers* (D9).
- **No narrowing for salespeople (after review):** the `is_admin` test binds a technician only. An `is_admin` account
  with a sales role is offered and accepted as in 5.18.99: D1 (*"Admin accounts stay excluded"*) was put to the
  operator about technicians, and narrowing salespeople would be its own decision. U9 pins both (an is_admin
  salesperson offered and accepted; an is_admin technician refused); X-h and X-k weaken each.
- **Tests only:** `tests/test_sales_numbers.php` U9 and S rewritten on purpose, U10 new (in process, and in the
  sandbox: the worker, his lead, the alert loop's seed, his job messages), R new (this release's boundary against
  ca05ada5, the 5.18.99 release commit); `tests/test_sales_numbers_mutants.php` (new, X-a … X-k);
  `tests/test_quote_company.php` section I measures 5.18.99's delta on ca05ada5 and holds the tree to it; the version
  pins.

### Operator action
- Before his number is added (docs/66, "A technician's number"): his staff row active, role `support`,
  `support_leader` or `support_engineer`, no `is_admin`, his own phone on it; his role holding no *All Leads (Admin
  View)* grant and his own module list without `all_leads` (else he sees every lead); `alert_whatsapp` set and not his
  phone; `wa_inbox_roles` unset or naming no role that owns a number; the new work SIM in his phone. Any of these not
  so: stop and ask — never change his role, his `is_admin` flag or his phone to fit the card.
- Only after the deploy run has finished: add the number (owner "<name> — technician"), pair, verify, register the
  webhook, switch on with the assistant off, then docs/66 step 5 with its loop test (5.5). Then section 6, its
  cross-visibility row checked as another technician too: no number's owner, salesperson or technician, sees another
  owner's leads.
- Give him the bookmark `?page=dashboard&tab=leads&f=all`, and tell him that only a call logged there stops the
  60-minute escalation: Call Now (or the lead's Call), an outcome, then Save & Next Lead.

### SAFETY
- Never reuse `StaffDirectory::JOB_ROLES` for the owner rule, never add `admin` to `TECHNICIAN_ROLES`, and read the rule
  only through `ownerKind()`. Its `is_admin` test is a technician's only: the sales rule stays 5.18.99's.
- The card never writes a staff row: a number's owner keeps his role, his phone and his install jobs.
- A technician's number is a sales line (`'role' => 'sales'`): no role field on the card and no new channel role
  without a migration and its own release — 087's CHECK texts are verified by the deploy scripts.
- `wa_inbox_roles` must name no role that owns a number — a sales role or, now, a technician role — or one owner reads
  another's customers.

### Known limitations (recorded, accepted)
- The assistant does not troubleshoot on his number and opens no ticket: every support question from a recognised
  customer is handed to him with the central copy (D4). A caller it does not recognise gets the sales posture.
- His phone's menu has no Leads link: the bookmark (D2). The 60-minute escalation goes to `lead_supervisor_phone`, else
  the first `is_admin` account with a phone; a WhatsApp reply does not stop it.
- Every active technician is on both owner lists (D1 is wider than one person); each number is still one admin's
  choice, with a reason and a trail row, added switched off.

## 5.18.99 (2026-10-20) — Uganda app customers and app quotes on one company (organization 1); Sync All admin-only

### Why
The operator, 20 Oct: Uganda's uCRM holds a second company besides organization 1, and the KYC form's rule "prefer
organization 2" (`UcrmClientTarget`) filed new app customers there, so their quotation came out under the wrong company.
The answer: *"always company 1"* — every new app customer is filed under organization 1, and a customer filed under
another organization is not quoted by the app: the salesperson is told plainly to move the customer to company 1 first.
Template 1006 becomes organization 1's default quote template in uCRM (the operator's step; no code sends a template
id). The real price list (uCRM Products) is the next release, not this one.

### What
- **The gate, Uganda only:** `lib/QuoteOrganization.php` (new). `setting()` reads the tenant exactly as
  `QuoteTaxLine::applies` does (TenantProfile, with the data directory) AND the quoting organization: the explicit key
  `ucrm_quote_organization_id`, else `profiles/uganda.json` `quoting.ucrm_organization_id` (1). `0/off/no/none/false`
  switch all of it off (5.18.98's behaviour); any other value that is not an organization number is `invalid`, and every
  user of the gate then refuses — never a guess. South Sudan carries no value and reads no other key.
- **Item 1 — KYC customers in the configured organization:** `UcrmClientTarget::forInstall()` (KycService and the
  KycCrmSync retry) uses the configured id when uCRM lists it; otherwise C1/C2, marked `config`, nothing posted, the
  application kept `pending`, and the amber line says what the retry job really does: "Once that is fixed it goes into
  the CRM at the next automatic retry. Automatic retries stop about two and a half days after this; then an admin
  retries it from Orders." (`KycCrmSync` counts a configuration refusal like any failure: ten attempts, then `failed`.)
- **Item 2 — the check before every Uganda app quote** (`QuoteOrganization::checkClient`, GETs only): KYC existing
  customer (before the first write; the CRM ID canonicalised first), KYC new and the retry (inside `postQuote`; from the
  create answer when it carries `organizationId`), Send Quotation Lead and Manual (box ticked or not), the LTE create
  through `createCrmQuote`, and the debug `retry_quote` (409). A client filed elsewhere gets R1 ("Move them to … (#1) in
  uCRM (or ask an admin to), then make the quote again"); R2–R7 for no organization, no such client, uCRM unreachable,
  the configured company missing, an invalid setting, a refused key. Nothing is created, written or sent; on KYC new
  and the retry the application records `quote_refused`, `quote_refused_text`, `quote_refused_at` (three JSON fields,
  no migration) and Orders shows "⚠ No quotation was made" — until a quote is made for it (`quote_created`), when the
  block goes. Every refusal line, a CRM ID that is not a number included, goes to PHP's log and `data/plugin.log`.
- **Item 3 — lead sync:** with `ucrm_lead_organization_id` unset, `UcrmLeadSync` files a lead client under the quoting
  organization once uCRM lists it, never "the commonest of 50"; otherwise the lead is flagged `quote_org_missing` and
  one plugin-log line names the lead id. An explicit lead key still wins.
- **Item 4 — the WhatsApp letterhead** names the client's own organization (`letterhead_client_id`, read on Uganda
  only); with no client (Cash Proforma, the preview) it is the quoting organization; when uCRM cannot be read the last
  fallback is the Uganda profile's name, phone and reply-to, never the South Sudan constants.
- **Item 5 — the fallback quote PDF** on Uganda gets the keys `PluginQuotePdf` reads (`street1`, `phone`, `email`,
  `website`) from the quote and the client's organization, prints "Kampala, Uganda", `Amount (UGX)` and the organization
  in "Prepared by", and never prints Juba, `+211`, `0925831111`, `dishnetafrica.com` or a default salesperson. The five
  new placeholders are replaced FIRST, with the old text as their value elsewhere, so South Sudan's HTML is byte for
  byte 5.18.98's.
- **Item 6 — security, every tenant:** `push_products_to_ucrm` ("Sync All") joins `$_gateAdminOnly`: a non-admin gets
  `403 Admin only.` for `dry_run=1` and `dry_run=0`, before any uCRM read.
- **Item 7 — a failed uCRM create on Send Quotation is shown** (Uganda): F7a (uCRM answered 4xx), F7k (401/403), F7u
  (anything uncertain: a curl error or timeout, a 5xx, a 2xx without a quotation number, an exception — "It may have
  been made, so check the customer's quotes in uCRM before trying again"). No plugin-only reference is sent in its
  place: no WhatsApp, no lead update, no log row.
- **`tools/set_config.php`** lists `ucrm_quote_organization_id` and validates it: an off word, or a number uCRM lists
  (read-only `GET organizations`); anything else is refused and nothing is saved. `--clear` returns it to the profile.
- **Unchanged:** prices and the product push (except item 6's gate), template ids, how existing uCRM quotes are read,
  the Cash Proforma (plugin-only), the `quote.add` webhook's own text, the three legacy queue processors, `master.php`,
  `main.php`, `webhook.php`, `api/index.php`, `public.php`, every other tab. No migration.
- **Tests only — the fake mail relay** (`tests/fixtures/fake_smtp_server.php`), found by this release's own suite on 20
  Oct (`test_install_authorisation` H3 counted the messages before a send and got 0, with forty-one sent): it wrote a
  conversation down only after it had said goodbye, and rewrote its transcript in place, so a test reading it at once
  could find it missing or empty. It now writes each message down before it answers "queued" and "bye", and replaces the
  transcript whole (written beside it, then renamed). The transcript ends up exactly as before. `tests/test_fake_smtp_relay.php`
  (new) holds it, and fails against 5.18.98's relay. No plugin code is involved.

### Operator action
- None is needed for the setting: the Uganda profile carries organization 1. To change it or switch it off:
  `php tools/set_config.php --key ucrm_quote_organization_id --value N` (or `--value 0`).
- In uCRM: make template 1006 organization 1's default quote template, and move app customers filed under the other
  company to organization 1. Do not make a test quote for a real customer.

### SAFETY
- Uganda only: never let `ucrm_quote_organization_id`, `letterhead_client_id`, `quote_refused*` or the F7 texts change a
  request, a text, a PDF or a page where `QuoteOrganization::setting()` is off; read the gate only through that method.
- Never guess a company: an invalid setting, a configured organization uCRM does not list, or an unreadable client is a
  refusal, never "prefer 2", "the selected one", "the only one" or "the commonest".
- The quote check comes before every write and only GETs; it reads with the same client that makes the quote. Every
  new quote-create path is guarded the same way before it ships.
- A refusal log line carries ids and organization numbers only — never a customer's name, phone, amount or an
  organization's name.
- Every file that names `QuoteOrganization` loads it itself (`require_once`); `PluginQuotePdf`'s five new placeholders
  stay first in `$replacements`.
- Keep `push_products_to_ucrm` admin-only on every tenant.

### Known limitations (recorded, accepted)
- A non-admin who presses Sync All now gets a 403 that the three bulk screens display as "Done… Created: 0"; the write
  is stopped, and the screens are unchanged so that South Sudan's pages stay byte-identical.
- The legacy queue processors are not gated; a client they create is still refused at quote time.
- Orders' Retry does not remake a refused KYC quote: the agent is sent to Send Quotation → Manual, which is checked.
- A Lead or Manual quote naming a uCRM client cannot be made while uCRM is unreachable (R4), even with the box unticked.
- An LTE quote create that fails without a refusal keeps the WhatsApp-only cash-proforma fallback.

## 5.18.98 (2026-10-19) — the Cashbook list shows physical cash only (Uganda); Ecobank and other accounts on their own read-only tab

### Why
The operator, 18 Oct: *"dont mix the bank with physical cash"*, *"keep physical cash as it is"*. Since 5.18.96 cash in
hand counts physical cash only, but the Cashbook's list and its export still listed the Ecobank, stock, supplier and
other non-cash entries beside the cash ones, each with an empty Balance. 5.18.97 put Ecobank's own balances on ECO
Bank. This release takes the non-cash entries off the cash list and keeps them, unchanged, on a tab of their own. The
physical cashbook stays: it is the Ledger, with cash, mobile money and entries with no account. Q1 (bank money recorded
with no account stays on the cash list) and Q2 (ECO Bank first) were confirmed; Q3–Q7 as the design recommends.

### What
- **Uganda only (rule A):** `CashbookService::cashOnlyRuleInForce()` and no SSP, the 5.18.96 gate, read once by the
  page (`$_cbRuleA`, now set above `$filters`) and once by the export (`$_csvRule2 = !$_hasSSP2 && rule`). On South
  Sudan, on any book that is not Uganda and on a Uganda book with SSP, every page, query and export is 5.18.97's.
- **The split is by location only.** `buildWhere()` honours two opt-in keys, `book` (`cash` / `noncash`) and
  `book_account`, only under rule A, appended last. Physical cash is a row with no account (NULL or 0) or on an account
  whose kind is exactly `cash` or `momo` (`CASH_IN_HAND_KINDS`), active or not; not cash is its exact complement, so
  every listed row is on exactly one side. No status term (rows awaiting approval, rejected or voided stay where their
  location puts them), no cast (a text id never reads as a number), no DDL on any read. `cashOnlyWhere()`,
  `cashInHand()` and the Balance streams are unchanged: every Balance figure is 5.18.97's, and cash in hand does not
  move anywhere.
- **The Ledger** lists `book=cash` (its counter, pager and rows one predicate), with a slate note *"Physical cash only:
  cash, mobile money and entries with no account. Ecobank and other accounts are under 🏦 Bank & other accounts."*, a
  line when a search also matches entries on the other tab, and a grey *awaiting approval* / *rejected* tag on cash
  entries that have no Balance for that reason. The hero, its "N entries in the book" and the Pending tab are
  unchanged.
- **🏦 Bank & other accounts**, a new tab after Ledger for the Ledger's audience (never a field agent, who still gets
  the Field Register): one button per bank account (active, or with entries in the project), then *Other accounts*
  (stock, supplier, director, share capital, payable, receivable, and ids naming no account, shown as *account not
  found*). No *All* button. Each button carries its count under the search and dates. Date, SR, particulars, account
  (digit runs masked), category, in and out in the row's own currency, ref, state (approved / awaiting approval /
  rejected / voided, voided struck through), source. **Read-only:** no menu, no selection, no bulk tools, no handover
  banner, no entry form. **No Balance column and no total**: the book holds only part of Ecobank's history. Its note
  links to ECO Bank only when `BankGate::showLink()` is true, adding `bk_acct` only for an account ECO Bank offers;
  anyone else reads that an administrator can see Ecobank's balances there.
- **Exports:** the cash export (↓ CSV, ↓ UGX only, ↓ USD only) lists `book=cash` under rule A, keeps its name, its
  layout and its Balance cells, reads account names with a SELECT only (`accountLabels()`), and gains one last column,
  **Entry state**. The new tab has its own export, one button at a time, `cashbook-other-accounts-<PROJ>-<ACCOUNT<id>|
  OTHER>-<date>.csv`, with no Balance column, formula-like text cells neutralised and never an account name or number
  in the file name; a field agent or field accountant asking for it gets their cash export. The three SSP layouts are
  untouched.
- **Nothing written.** No entry is created, changed, moved or deleted; no table or column is added; no write path,
  void path or approval changes. Files: `lib/CashbookService.php` (read-only additions), `tabs/accounts/cashbook.php`,
  `includes/routes.php`, and the new `lib/CashbookNonCashView.php`, `tabs/accounts/cashbook_noncash.php`,
  `includes/cashbook_noncash_csv.php`. ECO Bank, the sidebar, the CEO page and every bank-module file are 5.18.97's.

### Operator action
- None in the book. Bank money recorded with no account (customer payments by bank transfer, online or card, staff-app
  *Bank* payments) stays on the cash list and in cash in hand, as since 5.18.96 (Q1); it is moved one entry at a time
  with the bank-book work.
- To correct an entry on the new tab, ask: the tab is read-only, and a correction is its own reviewed step.

### SAFETY
- Uganda only: never let `book` or `book_account` change the SQL, a page or an export where rule A is off, and never
  gate the list, the tab or the export by anything but `$_cbRuleA` / `$_csvRule2`.
- Split the list by location only: never add a status term, a cast, `MONEY_KINDS` or DDL to `listLocationWhere()`, and
  never let the split reach `cashOnlyWhere()`, `cashInHand()` or a Balance stream.
- Keep the new tab read-only, with no Balance column and no total of any kind: no menu, selection, bulk form, void,
  delete or entry form on it, and never `currencyPositions`, `balancesByAccount`, `accountBalance` or `accountLedger`
  in it.
- Never gate the tab's ECO Bank link by anything but `BankGate::showLink()`, with its one call text; never by the
  page's own `$isAdmin`, which `cashbook.php` widens to accountants.
- The cash export keeps its Balance column and its Balance values; Entry state is appended last, on Uganda only.
- Nothing written: a read of the list, the tab or either export never writes a row, a table or a file.
- The tab's buttons hold every not-cash row exactly once: which bank accounts get a button is one rule,
  `CashbookService::BANK_BUTTON_IDS`, read by both `nonCashAccounts()` and the Other accounts clause. Never give either
  its own test of an id.

### Review (19 Oct), recorded and not changed here
- Neither Cashbook export asks the Cashbook tab's own permission (`$can('cashbook')`): a role refused the tab can still
  download the cash export, and under rule A the Bank & other accounts export. Not wider than 5.18.97, whose cash
  export already held every row. Its own step.
- `includes/routes.php`'s `$proj2` is NULL when a request carries no `cb_proj`, so the cash export then lists every
  project; and its field-agent line reads a record with no role as `''` where the page reads `'sales'`. Both lines are
  5.18.97's. The new export reads the project and the role the page's way.

## 5.18.97 (2026-10-18) — ECO Bank: Ecobank's own balances below the Cashbook, posted nowhere

### Why
Since 5.18.96 (P3b) cash in hand counts cash, mobile money and entries with no account, approved only: bank money is
not in it. The operator asked to see the Ecobank statement the way the Cashbook shows cash, and on 18 Oct said where
and how: *"down to cashbook show ECO Bank and then we have two hero section like ECO Bank UGX and ECO BANK USD"*. This
is D1 as docs/69 recommends it: bank balances on ECO Bank only. Those words supersede 5.18.68's "the accounts/bank model
is not shown" for ECO Bank's link only (and SPEC-bank's O9, "no menu link"); the 5.18.68 note still holds for Opening
Balances. It ships after P3b, on its own, and after the 5.18.95 photo-route fix, which is what keeps a stored statement
out of reach of a crafted address.

### What
- A new page, **ECO Bank**, Uganda only, at `?page=dashboard&tab=bank`. **ECO Bank below Cashbook**, gated by
  `BankGate::showLink()` only: the menu item under Accounts → Company Books, between Cashbook and Revenue Ledger, shows
  exactly when the page would open for that visitor (the session copy's admin flag, as the dispatcher's `*admin` reads
  it, then `open()`, then `allows('bank.view')` on the fresh record), and a hidden item prints nothing. Its label is
  fixed: no figure, count or badge. **On a phone**, where an administrator has no menu, the page is opened by its
  address or from the CEO page's Quick Links, right after 📒 Cashbook (Q15), by the same gate. The phone's More menu is
  unchanged.
- **Every account's card at once, never a total; the lines one account at a time.** One card per bank account the
  Cashbook's chart offers (active, a bank, in a book currency), in the book's currency order (UGX first), each from that
  account's own latest kept line and profile: Ecobank's available balance after that line, dated by it, the account
  ending and the statement it was kept from. A card is headed *ECO BANK <CUR>* only where the book's name for the
  account says Ecobank (`BankStatementStore::ecobankNamed()`, "eco" starting a word); any other bank account keeps its
  own masked name. A book currency with no active bank account gets a light-grey card saying so. An Ecobank account
  switched off while another bank account in its currency stays active simply has no card: the placeholder is drawn
  only for a currency with none. Each card links to its own lines and has its own upload, which opens with that card's
  account chosen. UGX and USD are never added together.
- **Upload, check, keep.** An Ecobank *Account Details* CSV, one account per file. `lib/EcobankDetailsCsv.php` checks
  the whole file (the 23 columns, dates, amounts in whole cents, the running-balance chain in the bank's line order, the
  closing balance); `lib/BankStatementStore.php` checks it against the chosen account (currency, last four digits, the
  lines already kept). **If any check fails, nothing is kept**, and the screen says which check failed in one fixed
  sentence. Keep adds only the lines not already kept. An account's first file asks once to link its last four digits.
- **The lines:** newest first, with Ecobank's own running balance; a month filter with its opening, in, out and closing;
  a CSV export of the lines on screen; a Statements tab with every check and kept file. The cards read *AS STATED BY
  ECOBANK*, slate grey, so they are never taken for the green and blue CASH IN HAND cards; only the small currency tag
  is coloured.
- **Migration 088:** five new tables (`bank_account_profiles`, `bank_checks`, `bank_statements`,
  `bank_statement_lines`, `bank_line_events`). No existing table changes. The emergency repair page refuses to drop any
  of the five.
- **The switch:** `bank_screen_enabled` (bool, `tools/set_config.php`). **Off after the deploy.** While it is off, and
  on any install that is not Uganda or where SSP can be booked, the tab, the upload and the export each refuse with
  fixed text and write nothing, and no link to ECO Bank is shown. `BankGate::open()` reads it through
  `PluginConfig::read()`, never from public.php's store copy of the settings.
- **Admins only.** `$_tabPerms['bank']` is `*admin`, and every page, upload and export re-reads the staff record
  (`BankGate::allows()`), never the session copy: an admin whose right was just removed, or who was deactivated, is
  refused on the next request, and loses the menu item on that page too. An upload needs the form token **and** a
  request that shows it came from this site's own page (`BankGate::fromOwnPage()`: `Sec-Fetch-Site: same-origin`, or
  else an Origin, or else a Referer, naming this host). A request that shows nothing, or shows another site, is
  refused, because the token is the same for every user and is printed on the login page. The export refuses a request
  another site started (a link or an image elsewhere), so no other site can write an export event in an admin's name.
  A visitor who is not signed in is sent to the login page before anything else is decided, so nothing tells them
  whether the screen is switched on.
- **The private folder:** `data/bank_statements/<account id>/` holds each kept file byte for byte (folders 0700, files
  0600). A checked file waiting to be kept sits in `data/bank_statements/.pending/` and is deleted on keep or discard,
  or at the next upload once it is two hours old. **Not under `uploads/`**, so it is not in the Google Drive backup,
  the admin backup download or the hourly local backup. No route serves it in v1. The lines themselves are in the
  plugin database, so they travel with every database backup.
- **Nothing posted.** No Cashbook entry is created, changed or deleted. The screen never reads `cb_ledger`; of the book
  it reads only the account list (`cb_accounts`). Cash in hand and every Cashbook page, export and report are
  unchanged. `lib/BankStatement.php`, `lib/BankImport.php` and `tools/bank_statement.php` are unchanged, and the screen
  does not use them.
- South Sudan: no screen and no link. 088's tables exist there and stay empty.

### Operator action
- None at the deploy: the switch stays off. Once the deploy has passed and the P3b cash count is recorded, the switch
  is handed over as its own command (`--key bank_screen_enabled --value 1`, inside the container). It is turned off
  with the same tool's `--clear`.
- On a phone: bookmark `?page=dashboard&tab=bank` on the plugin's page, or open ECO Bank from the CEO page's Quick
  Links.
- Do not open the downloaded CSV in Excel and save it before uploading: Excel rewrites the dates.

### SAFETY
- Never post a bank line to the Cashbook from this screen, and never make it read `cb_ledger`. Matching lines to the
  book is a later release of its own.
- Never put statement content in a flash, a log, an event, a URL or an error message: no name, account number,
  amount, description, reference or file name. A refusal says at most a line number, a date, a currency or the last
  four digits.
- Never move `bank_statements/` under `uploads/`, and never add a route that takes a path into it. A download route
  is its own reviewed change, built on 5.18.95's rule: refuse the path, then contain the file by `realpath`.
- Never widen `BankGate::GRANTS` (admins only) or read the switch from the store copy without an instruction. Widening
  it (Q11) is three lines together: `GRANTS`, `$_tabPerms['bank']` and `showLink()`'s first term.
- Never gate a link to ECO Bank by anything but `BankGate::showLink()`, called with its one call text, and never pass
  it a page's own `$isAdmin` (`cashbook.php` widens that to accountants) or a flag of the caller's own.
- Never put a figure, a count or a badge in the link: its label is fixed.
- Never add the cards together, show a total, or group the cards per currency: one card per account.
- Never read `cb_ledger` for a card: each card is its own account's `latestLine()` and `profile()`.
- Head a card "ECO BANK" only when `ecobankNamed()` says so; any other bank account keeps its own masked name.
- 088 is final as shipped: a change to it is a new migration.
- Never use a real statement as a fixture. `tests/fixtures/bank_statement_gen.php` invents every value.

## 5.18.96 (2026-10-17) — P3b: cash in hand counts cash only on the Uganda book (late entry)

*A late entry, added with 5.18.97 on 18 Oct: 5.18.96 shipped without one. It is written from docs/07's record of
5.18.96, and like that record it carries no figure.*

### Why
Under 5.18.95 cash in hand counted every entry not voided, on any account: bank, stock and supplier rows among them,
and entries not yet approved. The operator decided D2 = A for UGX and USD on 17 Oct (*"A for UGX and USD now"*), then
*"yes do it i will go with your recommadnation"*: P3b as designed, with D1 and X5. It was built as 5.18.95 and moved to
5.18.96 when the security release went first.

### What
- Uganda only, and only where the rule is in force: the Uganda tenant with no SSP, read from the service's own
  configuration (`StaffJobsGate::applies()` and no SSP). Everywhere else every page runs 5.18.95's code paths.
- **Cash in hand** counts approved entries that sit on no account or on a cash or mobile-money account. Ecobank, the
  other non-cash accounts, and pending and rejected entries are out; voided entries stay out. One predicate, in
  `cashInHand()` and in both running-balance streams, so the Cashbook's CASH IN HAND cards, its Balance column and
  CSV, the landing page and its project chips, the evening WhatsApp and `tools/cash_in_hand.php` all agree.
- An entry the rule leaves out stays in the Cashbook's list and export; its Balance is "—" on the page and empty in
  the CSV.
- **X5:** the CEO page's "UGX Position" and "USD Position" become "UGX Cash in hand" and "USD Cash in hand", all
  projects; "Today's Cash" becomes "Today's collections".
- **D1:** under the rule the Cashbook's "Cash balance is NEGATIVE" alert gives way to one red alert per currency whose
  cash in hand is below zero, in that currency's code; the Add Entry UGX pill shows UGX cash in hand.
- **USD reads below zero** under the rule, accepted on 17 Oct: dollars that arrived in the bank no longer count. It
  recovers as entries are put on their accounts.
- No migration; no entry, setting or switch changed. South Sudan, a South Sudan tenant without SSP, a Uganda tenant
  with SSP and a Uganda box whose gate fails run 5.18.95's SQL and pages verbatim.
- Deployed 18 Oct (copy 04:44:18 UTC) and PASSED; both pairs of after-checks PASSED.

### Operator action
- Count the cash and compare it with the two CASH IN HAND cards. On 18 Oct the USD count was below the card. The
  operator decided that D2 = A stays, to enter the gap as one cash-count difference not yet explained, and to void the
  unapproved 5 Oct balancing entry, made under 5.18.95's rule, so that nobody can approve it later; the steps were
  handed over to the operator.

### SAFETY
- Never count a bank, stock or supplier account, or an entry that is not approved, as cash in hand where the rule is
  in force. One predicate serves every reader, so no page, export, message or tool can disagree.
- Never change a book the rule does not cover: its pages stay 5.18.95's.
- Never approve a balancing entry made under 5.18.95's rule: it cancelled bank rows that rule wrongly counted as cash.

## 5.18.95 (2026-10-17) — security: photo route, repair key, EFRIS links, Splynx credentials

### Why
A design review of the Bank screen and a sweep that followed found four holes in the live code (5.18.94), on both
tenants. The repository is public, so anything written in the code is known to anyone.
- **K1** `?page=kyc_photo`: the path was cleaned with `str_replace(['..', '\\', NUL], '')`, which a dot, backslash,
  dot sequence survives, and the file was read with no containment. An admin, accountant, support leader or field
  accountant could read any file the web server can open, the database and the settings among them.
- **K2** `?page=emergency_repair` (before login): with no `data/emergency_repair_key.txt`, or an empty one, it fell
  back to a key printed in the Runbook, the Starlink Suspensions error box and EMERGENCY_RECOVERY.md (root docs/48
  PD-11), and offered drop_table, vacuum and clear_wal.
- **A2/D1** `?page=efris_pdf` (before login): the link token fell back to a key written in the code when
  `webhook_secret` was unset.
- **D5** the Splynx API key and secret were written in the code (public.php, cron_splynx_sync.php and the admin page
  `?page=splynx_patch`, which also printed them).

### What
- **K1:** the path is refused (400), never cleaned, when it is not a string, is empty, starts with `/`, holds a
  backslash or a NUL, or has an empty, `.` or `..` segment. The file served is the one `realpath()` finds inside the
  allow-listed folder it names, and a file; otherwise 404. Roles and the own-expense-photo rule are unchanged.
- **K2:** the key file is REQUIRED: at least 32 printable characters, no spaces, never containing the old built-in
  key. A disabled page and a wrong key get one and the same 403. `hash_equals`; a non-string key is refused. No
  answer prints the stored key: the action lines show `key=YOUR-KEY`. The Runbook and the Suspensions box no longer
  show a key. drop_table also refuses staff logins, sessions, the financial audit trail, customer identities,
  payment, photo and installation-authorisation tables, whatever the name's case.
- **A2/D1:** EFRIS links are minted and checked with `PdfLinkToken` under the install's own `pdf_link_secret`, from
  the store copy of kyc_config.json on both sides. No fallback key. A bad token and a missing file get the same 404.
  A link made before the deploy stops opening; it is made again from the EFRIS tab.
- **D5:** no Splynx key or secret in the code; they come only from Settings → Splynx. `?page=splynx_patch` answers
  410 and changes nothing.
- Unchanged: everything a legitimate user does, on both tenants. No migration, no setting, no switch.

### Operator action
- Put a repair key in `data/emergency_repair_key.txt` on the server **before** you need the page (e.g. the output
  of `openssl rand -hex 24`, written there on the server, never pasted anywhere).
- Replace the Splynx API key in Splynx and enter the new one under Settings → Splynx: the old values are public.

### SAFETY
- Never clean a path from a request; refuse it, then contain the file by `realpath`.
- Never add a fallback key, and never print a key in a page, a link, a doc or an error message.
- Never write a credential in the code: the repository is public.
- The v4.21.16 note below records the old repair default. It is history, superseded by this note.

## v4.21.114 (2026-06-19) — Emergency "Route all via Accounts" toggle

### Why
Support WhatsApp number got blocked in production. Needed a one-click
way to push ALL notifications (Support + Accounts channels) out via the
Accounts number until Support recovers — without editing code or
copy-pasting app keys around.

### Key fact (document so future code stops guessing)
WhatsApp sender routing is decided **purely by WASender app_key**, not by
the wa_support_number / wa_accounts_number fields. Those number fields are
labels/recipients only. `sendVia()`, `sendDocument()`, `sendImage()` all
pick the key with the same ternary:
`($sender === ACCOUNTS) ? accountsAppKey : appKey`.

### What
- New config flag `wa_force_accounts` (bool). Saved in
  `includes/post/post_admin.php` alongside the other wa_* keys.
- `lib/NotificationService.php` constructor: reads the flag; when ON,
  collapses `$this->appKey = $this->accountsAppKey`. Because all three
  send paths key off `$this->appKey` for the SUPPORT branch, this single
  override reroutes text + PDF + image sends to Accounts at once.
  `accountsAppKey` already falls back to `appKey` when unset, so the
  override is safe even with one key configured.
- `tabs/engage/whatsapp.php`: amber toggle under the App Key fields,
  mirrors the existing PDF-toggle markup (hidden value=0 + checkbox
  value=1). Shows an ACTIVE warning banner when ON.

### Caveats
- The Accounts App Key must be bound to a WORKING (non-blocked) WASender
  app/number. If both keys point to the same blocked app, the toggle does
  nothing — provision a fresh number first.
- Doubling all traffic onto one number risks getting it flagged too.
  Turn OFF once Support recovers; this is an emergency stopgap.

### SAFETY
- Additive only. No method signatures changed, no schema/JSON keys
  changed, no migration. PHP 7.4 compatible.
- When flag is OFF (default/absent), behaviour is identical to v4.21.113.


## v4.21.34 (2026-04-29) — Critical bridge KIT-resolution bug fix

### Why
Bhavin's screenshot revealed a serious bug in v4.21.29-33: every
bridge call (real webhook or synthetic test) was returning
`no_kits` / `0 restored` even for customers whose service names
clearly contained KIT serials.

Specifically:
- a real customer, by full name with their kit serial (not repeated here)
- a real business customer (its kit serial, not repeated here)
- a real customer, by full name with their kit serial (not repeated here)
- a real customer, by full name (not repeated here)
- All others on the audit list

The audit endpoint correctly extracted these same KITs and showed
"Ready to block" status. But the bridge couldn't see them.

### Root cause
`StarlinkBlockBridge::resolveClientKits()` Source B (UCRM service-
name regex fallback) was constructing CrmApiClient like this:

```php
$baseUrl = $this->config['crm_base_url'] ?? '';
$token   = $this->config['crm_auth_token'] ?? $this->config['crm_app_key'] ?? '';
if ($baseUrl !== '' && $token !== '') { ... call UCRM ... }
```

But this plugin doesn't store CRM config under keys
`crm_base_url` / `crm_auth_token`. Those are placeholder names
copied from a different plugin. Real config comes from
`ucrm.json` (auto-generated by UCRM at plugin install time).

So the if-branch was never entered. UCRM was never called.
service.name regex never ran. Source A (sl_kits.json, incomplete)
was the only source. Result: empty kits for almost every customer.

The audit endpoint dodged this bug because it has its own UCRM
client wired up earlier in the request — not via this same code
path.

### Fix
Use `CrmApiClient::fromUcrm($pluginRoot, $config)` factory, which:
1. Tries manual config override first (config['crm_base_url'] +
   config['crm_auth_token']) for compatibility
2. Falls back to ucrm.json (the actual production source —
   ucrmLocalUrl + pluginAppKey)
3. Returns a properly-configured client with the right auth header

Also: exception in this path now logs to
`data/sl_block_bridge.log` instead of being swallowed silently.

### Impact
After v4.21.34 deploy:
- Every webhook (`payment.add`, `service.suspend`, `unsuspend`,
  `postpone`) for a customer with a KIT in their service name
  will correctly resolve KITs and call data-report.
- The Block Manager 🧪 Test buttons will succeed for those
  customers (instead of returning no_kits).
- Stuck Payments audit will detect actual restore failures (not
  spurious ones from the resolution bug).

This is the bug that was making the whole v4.21.29 zero-click
flow look broken in production. It's a one-line root cause.

### REQUIRES
- No data-report change (existing v2.8.61 fine)

## v4.21.33 (2026-04-29) — Master.php triggers pause-extension every 10 min

### Why
After v4.21.32 + data-report v2.8.60 deployed, Cron Health panel
still showed "Cron has never run" — meaning UCRM's plugin scheduler
is not picking up data-report's `cron_test_block_extend.php` at all,
despite being registered in `dishnet-data-report/manifest.json`
crons[]. Root cause never confirmed (UCRM scheduler config, plugin
permissions, host cron daemon — could be any of them).

Bhavin's suggestion: "push in data-report simple logic which we using
fetching Connected Devices means who is under pause like human doing
button press every 10 min." That button already exists in
data-report — `dr_wifi_test_block_extend_now`, used by the WiFi
tab's "Extend Pauses (N)" button. So we don't need any new logic;
we need a different trigger.

Hybrid's `master.php` cron IS firing reliably (proven by webhooks
processing, wa_sync running, `sl_block_retry` running). Solution:
ride that path.

### What
**New: `cron_starlink_extend_pauses.php`** at Hybrid root. Each
run:
1. Reads shared internal-auth secret from `_dishnet_shared/internal_auth.json`
2. Resolves data-report URL from `ucrm.json`
3. cURL POST to `dr_wifi_test_block_extend_now` with
   `X-DishNet-Internal-Auth: <secret>` header
4. Logs result to `data/sl_extend_cron.log.json` (last 200)

**Registered in `cron/master.php`** at interval 600, right after
`sl_block_retry`:
```php
'sl_extend_pauses' => ['interval' => 600, 'script' => dirname(__DIR__) . '/cron_starlink_extend_pauses.php'],
```

**New endpoint `sl_extend_cron_health`** reads the new log file
and exposes the same shape data-report's health endpoint did.
Block Manager UI's Cron Health panel now reads from this Hybrid
endpoint.

**Banner copy refined** for "never ran" state — was "❌ broken,"
now "⏳ This is expected right after deploy; first tick within 10
min."

### What we didn't change
- data-report's `cron_test_block_extend.php` is still registered.
  If UCRM ever picks it up, both crons fire — second one no-ops
  via file lock. Idempotent.
- The actual extension logic on data-report side. Same code path
  WiFi tab's "Extend Pauses" button uses, same code path the
  registered cron would use. Just triggered from a path that
  works.

### REQUIRES
- data-report v2.8.61+ (extend_now whitelisted for internal-auth)

## v4.21.32 (2026-04-29) — Cron health: Run Now + heartbeat-aware banner

### Why
v4.21.31 deployed; Bhavin's screenshot showed "Cron has never run"
even though data-report's WiFi tab listed `Extend Pauses (9)` —
meaning the cron logic exists and there are 9 paused routers
needing extension. Root cause was on data-report side: cron
silently exits when state file is empty/missing without logging
anything. So the log was empty for the whole window before blocks
happened, even though cron was firing 144 times/day. data-report
v2.8.60 fixes that with a heartbeat file + always-log on early
exits.

### What
**▶ Run Now button** on the Cron Health card. Calls
`dr_wifi_test_block_extend_now` (same as data-report's "Extend
Pauses" button on the WiFi tab) — manually fires the cron logic.
Lets operator verify the path works without waiting 10 minutes.
After it runs, Cron Health auto-refreshes.

**Heartbeat-aware banner.** Reads both run log and heartbeat
file. New state: "Cron is firing but the run log is stale" —
fired when heartbeat is fresh but log is stale (means cron
starts but crashes partway through). Distinguishes "scheduler
not running" from "scheduler running, code broken."

**"Never ran" banner now lists 3 likely causes**:
1. Cron not registered (manifest crons array)
2. Plugin scheduler not running on host
3. Plugin installed but never reloaded

### REQUIRES
- data-report v2.8.60+

## v4.21.31 (2026-04-29) — Auto-pause cron health panel

### Why
Bhavin's question after v4.21.30: "how do we know that cron really
run after 10 min or not?" The block-extend cron (data-report) is
what makes pause-only mode actually work for new devices joining
after the initial block. If it stops, leakiness gets unbounded.

### What
**New card in Block Manager: Auto-Pause Cron Health.**
Sits between Currently Paused Dishes and Cleanup Needed. Shows:

- **Status banner** — green if cron fired <12 min ago, yellow if
  12–25 min (one tick missed), red if >25 min (broken). Banner
  text explains operationally what's happening.
- **4 KPIs** — runs in 24h (expected ~144), total new devices
  paused, total pause failures, expected.
- **Last 20 cron run table** — per run: when (relative + absolute),
  routers seen, processed, newly_paused (orange if >0), failures
  (red if >0), skipped count, duration.

Auto-loads on tab open. Refresh button for manual recheck.

### Endpoint
`dr_wifi_test_block_extend_health` (added in data-report v2.8.59).
Returns last_run_ts, status, 24h aggregates, and last 20 runs.
Read-only, no Starlink calls, cheap to poll.

### How to use
Open Block Manager. Scroll to the new card. If green: cron is
running on schedule, leak window is bounded to ~10 min. If yellow
on first load, refresh in 2-3 min — should turn green when the
next tick fires. If red persistently: check UCRM plugin manager
for the cron registration on dishnet-data-report.

### REQUIRES
- data-report v2.8.59+

## v4.21.30 (2026-04-29) — Verification tooling for the auto-restore bridge

### Why
v4.21.29 wired up the bridge for zero-click auto-block / auto-
restore. Bhavin's reasonable next question: "how do we verify
that if someone paid, system auto-unblocked?" Without visibility,
silent failures could pile up — a customer pays, dish stays
paused, support gets called.

### What

**Panel: Stuck Payments — Paid but Still Paused.**
For each customer who paid in the selected window (24h / 48h /
7d), check if their dish is still in data-report's
`wifi_test_block_state.json`. If yes, auto-restore didn't fire or
failed — they need manual intervention. Empty list = green ✓
banner showing "All Recent Payments Auto-Restored Cleanly". Any
rows = per-row Unblock button. New endpoint
`sl_payment_restore_audit`.

**Panel: Bridge Activity Log.**
Viewable history of every webhook-triggered bridge call. Each row:
when, kind (SUSPEND/RESTORE pill), customer + CRM #, trigger
(e.g. `webhook:payment.add`), outcome (OK / skipped / failed),
routers processed/failed, per-attempt detail (errors, notes). Two
filters: kind (suspend/restore/all), status (all/failed-only).
New endpoint `sl_bridge_events`.

**Structured event logging in `StarlinkBlockBridge`.**
Every `suspendClient` / `restoreClient` call writes a JSON event
to `data/sl_block_bridge_events.json`:
```
{ts, kind, client_id, triggered_by, ok, routers_processed,
 routers_failed, skipped_reason, note, attempts[]}
```
All return paths instrumented including early-return cases
(VIP-skipped, no-kits, nothing-paused, client-not-in-paused).
Auto-rotates at 2 MB (keeps last 2500 events).

### How to verify auto-restore worked
1. Process a payment in UCRM for a customer whose dish is
   currently paused.
2. Open Admin → Starlink Block Manager.
3. Scroll to **Bridge Activity Log**, click ⟳ Refresh.
4. Top row should be `RESTORE` / `webhook:payment.add` / `✓ OK` /
   `1 restored` for that customer's CRM ID.
5. Scroll to **Currently Paused Dishes**, click ⟳ Refresh —
   that customer's router should be gone.

### How to audit daily
1. Open **Stuck Payments** panel, lookback = 24h, click Refresh.
2. If empty: every payment auto-restored, system working.
3. If anyone listed: manual unblock via the row button. Then
   investigate via Bridge Activity Log filtering `client_id`.

### SAFETY
- All new endpoints admin-only (gated upstream).
- Read-only audit; no writes to money tables, no schema changes.
- Logging wrapped in try/catch — never breaks the bridge call.
- Log file capped at 2500 entries; old entries dropped.

### Addendum (same session) — synthetic bridge-test trigger

The audit + log panels above show what HAS happened. Bhavin pushed
back with a sharper version of the question: "how do we know that
what we built for add payment will restore the services or not?"
i.e. how do we verify the bridge works for a SPECIFIC customer
without waiting for a real payment?

Added two POST endpoints:
- `sl_bridge_test_restore` (POST {client_id}) — calls
  `StarlinkBlockBridge::restoreClient()` synchronously. Same code
  path as `webhook.php` case `payment.add`. Returns full attempts
  array with per-router success/error.
- `sl_bridge_test_suspend` (POST {client_id}) — mirror for the
  suspend path (same as webhook case `service.suspend`).

Both tag the event `triggered_by=ui:manual_test_<verb>:<admin>` so
synthetic tests are distinguishable from real webhook events in
the Bridge Activity Log.

UI: each row in the Suspended Customers table now shows a small
🧪 Test button (only when client has resolvable KIT and isn't VIP).
Click → confirm modal → synchronous bridge call → result modal
showing per-router attempts → audit/paused/bridge panels auto-
refresh after 800ms.

Successful test confirms the entire chain works: Hybrid endpoint →
StarlinkBlockBridge → KIT resolution → cURL with X-DishNet-Internal-
Auth header → data-report v2.8.58 auth gate → dr_wifi_lookup_by_kit
→ dr_wifi_test_block / test_unblock → gRPC to dish.

Files: `includes/api/api_crm_misc.php` (+2 endpoints),
`tabs/admin/starlink_pauses.php` (+1 button per row, +1 confirm
modal, +1 result modal).

## v4.21.29 (2026-04-29) — Auto-block on suspend, auto-restore on payment/postpone (zero-click)

### Why
Bhavin's ask: "if CRM gets payment it auto-unblock and also if we
postpone suspension it also auto-unblock for the duration we have
and future event of suspense it auto-block."

The webhook handlers (`service.suspend`, `payment.add`,
`service.unsuspend`, `service.postpone`) have always called
`StarlinkBlockService::suspend()` / `restore()` — but those methods
read from sl_kits.json + wifi_router_map.json directly and the
local file is incomplete in production. So the webhooks have
been firing but doing nothing for most customers since v4.21.0.

### What
**New: `lib/StarlinkBlockBridge.php`** (~370 lines) — thin server-
side wrapper around data-report's `dr_wifi_test_block` /
`dr_wifi_test_unblock`, called from PHP via cURL with an internal-
auth header. Same proven path the Block Manager UI uses, just
hitting it from the webhook handler instead of the browser.

**Methods:**
- `suspendClient(clientId, freshClient?, triggeredBy)` —
  VIP guard → resolve KITs (sl_kits.json + UCRM service.name regex)
  → for each KIT, GET `dr_wifi_lookup_by_kit` → POST
  `dr_wifi_test_block`. Idempotent: detects "already in test-block"
  error string from data-report and treats as success.

- `restoreClient(clientId, triggeredBy)` —
  Resolve client KITs → read data-report's
  `wifi_test_block_state.json` + `wifi_router_map.json` directly
  (server-side file reads, no auth needed) → for each router
  belonging to this client that's currently paused, POST
  `dr_wifi_test_unblock`. Idempotent: returns ok with 0 routers
  if nothing was paused.

**Webhook integrations** in `webhook.php`:
- `payment.add` → `restoreClient()` after existing instant-restore
  call. Bridge picks up customers blocked via Block Manager UI /
  WiFi tab (which write to data-report state, not Hybrid's table).
- `service.suspend` → `suspendClient()` after existing
  `StarlinkBlockService::suspend()` call. Bridge actually does the
  work via data-report.
- `service.unsuspend` / `activate` / `suspend_cancel` →
  `restoreClient()` after existing restore call. Bridge picks up
  any leftover paused routers.
- `service.postpone` → `restoreClient()` after existing restore
  call. Customer's dish unpauses for the postpone duration; if
  service.suspend fires again later (postpone expires), the
  suspend hook re-blocks.

All bridge calls wrapped in try/catch — failure logged via whLog
but webhook response is never broken.

### Server-to-server auth
Hybrid runs webhook handlers without an admin browser session, so
data-report's existing PHPSESSID/nms-session cookie gate would
reject server-to-server cURL. New mechanism:

- Shared secret file at `/data/.../plugins/_dishnet_shared/
  internal_auth.json` (sibling dir both plugins reach via dirname)
- Bridge auto-generates 24-byte hex secret on first use, writes
  atomically with LOCK_EX, chmod 0640
- Bridge sends `X-DishNet-Internal-Auth: <secret>` on every cURL
- Data-report v2.8.58 accepts the header as session-equivalent for
  5 whitelisted internal actions (test_block, test_unblock,
  test_block_status, lookup, lookup_by_kit)
- `hash_equals()` for timing-safe verification

Trust model: file lives on the same disk as both plugins; anyone
with file access already has root-equivalent control of the host.
Secret guards against accidental exposure via misconfigured proxy.

### What this unlocks (zero-click flows)
1. Customer doesn't pay → UCRM auto-suspends → `service.suspend`
   webhook → bridge → dish paused. (Was: silent fail since v4.21.0.)
2. Customer pays → `payment.add` webhook → bridge → dish restored.
   (Was: only worked for customers in `sl_suspension_state`.)
3. Admin postpones → `service.postpone` webhook → bridge → dish
   restored for postpone duration. When postpone expires and
   service.suspend fires, dish re-blocks automatically.

### REQUIRES
- `dishnet-data-report` v2.8.58+ (accepts `X-DishNet-Internal-Auth`)

### SAFETY
- Original `StarlinkBlockService` calls preserved alongside new
  bridge calls — bridge is additive, not a replacement. If
  StarlinkBlockService ever starts working again, both fire
  (idempotency on data-report side ensures no double-block).
- All bridge code wrapped in try/catch; webhook responses unchanged.
- VIP guard runs FIRST in `suspendClient()` — VIP customers never
  see a block call go out to data-report, even if everything else
  is misconfigured.
- Auth gate on data-report side is additive (header OR session) —
  no regression for any non-bridge flow.

## v4.21.28 (2026-04-29) — Starlink-only filter + cross-plugin already-paused

### What was wrong
Production deploy of v4.21.27 surfaced two issues:

1. **FTTH/LTE customers listed as "No KIT in title"**.
   The Cleanup Needed list had 9 customers but 7 were FTTH:
   - a real customer, by full name and client number (not repeated here) — `Service Plan FTTH100`
   - a real customer, by full name and client number (not repeated here) — `FTTH50`
   - a real customer, by full name and client number (not repeated here) — `FTTH100`
   - a real business customer (name not repeated here) — `FTTH-50` (×2 services)
   - a real customer, by full name and client number (not repeated here) — `FTTH100`
   - a real customer, by full name and client number (not repeated here) — `FTTH75`
   - a real customer, by full name and client number (not repeated here) — `FTTH50`

   These should never appear in a Starlink tool — they're on
   different infrastructure (Splynx/MikroTik for FTTH; Magma for
   LTE). Only 2 were genuine Starlink cleanup cases:
   a person and a business (real customers; names not repeated here).

2. **Customers paused via Block Manager / WiFi tab showed as "Ready
   to block"** instead of "Already paused". The audit's
   already_blocked check only consulted `sl_suspension_state`
   (Hybrid's table). Block Manager writes through data-report's
   `wifi_test_block_state.json` instead, so Hybrid never sees it.

### Fix
**Filter (audit endpoint):** `$rawSuspendedServices` is filtered to
Starlink-only before grouping. A service is included if its name
contains a KIT regex match (`\bKIT[A-Z0-9]{8,}\b/i`) OR its
`servicePlanName` contains "starlink" (case-insensitive). Non-
matching services counted in new `totals.non_starlink_skipped`.
UI shows this as a stat tile when relevant.

**Cross-plugin already-paused (audit endpoint):** After computing
KITs by client, the audit now reads:
- `dishnet-data-report/data/wifi_test_block_state.json` (which
  router_ids are currently paused)
- `dishnet-data-report/data/wifi_router_map.json` (router_id →
  kit_serial)

Builds the set of currently-paused KITs, then for each suspended
client, if any of their KITs is in that set, marks `already_blocked`.
Result: customers paused via WiFi tab manually (or Block Manager)
correctly classify as "Already paused" with the Unblock action,
not "Ready to block".

### UI label updates
- Stats tile "Suspended (UCRM)" → "Suspended Starlink"
- New stat tile (only shown when > 0): "Non-Starlink (FTTH/LTE)
  skipped"
- Meta line under audit toolbar updated to mention skipped count.

### What's still v4.22 plan
Webhook auto-flow (`service.suspend`, `payment.add`) still uses
the broken `StarlinkBlockService::suspend()` /
`resolveClientRouters()` chain. v4.22 rewires those service
methods to delegate to data-report HTTP. Once shipped: blocks
fire automatically on UCRM suspend, restores fire on payment.

## v4.21.27 (2026-04-29) — Full Starlink Block Manager UI

### Why
v4.21.26 added a read-only "Pauses (Live)" tab plus more console
commands. Bhavin pushed back: console workflow doesn't scale to the
team. Whoever runs accounts (Aida, Rupesh, Bidal) needs a UI they
can use without DevTools.

### What
**Rewrote `tabs/admin/starlink_pauses.php`** (now labelled "Starlink
Block Manager" in the sidebar) into a full operator UI with three
integrated panels:

1. **Suspended Customers (UCRM Live)** — checkbox-selectable table
   driven by `sl_audit_suspended`. Per-row "Block" button, plus
   toolbar buttons: "Block Selected (N)", "Block All Blockable",
   "↻ Retry Offline". Color-coded status pills (Ready / Already
   paused / VIP / No KIT in title). Modal confirm with customer
   list preview before bulk action. Live progress indicator
   highlights current row in yellow during sweep. 2-second gRPC
   throttle between calls.

2. **Currently Paused Dishes (Data Report Live)** — table driven
   by `dr_wifi_test_block_status`. Each row has Unblock button.
   Optional "Enrich with customer info" parallel-fetches
   `dr_wifi_lookup` per router (batched 4 at a time) to populate
   customer name, KIT, account.

3. **Cleanup Needed** (collapsible, auto-shown only when relevant)
   — list of customers whose UCRM service titles don't contain
   a KIT serial, with their current title for copy-paste sharing
   with whoever updates UCRM.

Plus a summary stats bar with 5 KPIs at the top.

### Endpoints used (all unchanged — UI only)
- Hybrid: `sl_audit_suspended` (GET, admin)
- Data Report: `dr_wifi_lookup_by_kit`, `dr_wifi_test_block`,
  `dr_wifi_test_unblock`, `dr_wifi_test_block_status`,
  `dr_wifi_lookup` (GET/POST as appropriate)

### Console script kept
`sl_manual_suspend.console.js` from v4.21.26 still works for
power-users / debugging. UI is the primary path; console is the
fallback.

### What's still v4.22 plan
Webhook auto-flow (`service.suspend`, `payment.add`) still uses the
broken `StarlinkBlockService` + local `wifi_router_map.json` chain.
Next session: rewrite those service methods to delegate to
data-report HTTP, then auto-pause-on-suspend and auto-restore-on-
payment will work without operator intervention.

### SAFETY
- Read-only by default; every action requires modal confirm.
- Admin-only.
- Same cache-busting + cache:'no-store' pattern from v4.21.26 so
  cross-plugin fetches get past UCRM's service worker.
- Tab registered in all three required places (per the standing
  rule): `$_tabFiles`, `$ALL_MODULES`, `includes/navigation.php`.

## v4.21.26 (2026-04-29) — Operator UI + console helpers

### Why
v4.21.25 got the manual-block flow working end-to-end via data-report
(8 of 16 dishes paused tonight, 5 offline-and-retryable, 3 already-
blocked, 9 with no KIT in service title). Bhavin asked for:

1. A way to retry the offline ones without re-running the full sweep
2. A clean-up list for the 9 customers whose UCRM service titles
   need a KIT serial added
3. A UI to view paused dishes and unblock individual ones (instead
   of having to switch to the Data Report plugin every time)

### What
**New tab: `tabs/admin/starlink_pauses.php`** (Admin → Starlink Pauses).
Read-only table showing dishes currently paused via data-report.
One-click unblock per row. JS-driven (browser fetches from
data-report directly via PHPSESSID, same pattern as the console
script). Cache-busting + cache:'no-store' bypasses UCRM's service
worker. Registered in all three required places: `$ALL_MODULES`,
`$_tabFiles`, `navigation.php`.

**Distinct from `starlink_suspensions` tab** — that one shows
Hybrid's own `sl_suspension_state` table (Hybrid's state machine).
This new tab shows data-report's `wifi_test_block_state.json` (the
actual gRPC pause state on each dish). Until v4.22's webhook
rewire, these can drift; this tab makes the data-report side
visible inside the same UI.

**Three new console commands** in `sl_manual_suspend.console.js`:

- `slListBlocked()` — calls `dr_wifi_test_block_status` for a
  quick listing of all currently paused routers.
- `slRetryOffline()` — re-runs just the customers from the last
  sweep that failed with `DEVICE_NOT_CONNECTED` / offline /
  unreachable. Reads `window.__slLastSweep`. Updates the persisted
  state with new outcomes so chained retries only target still-
  failing ones.
- `slKitCleanup()` — prints a copy-pasteable table of customers
  whose UCRM service titles don't contain a KIT serial. Suggests
  the title-format fix so future audits will catch them.

### What's NOT done yet (v4.22 plan)
- Webhook auto-flow still uses the broken `StarlinkBlockService`
  → `loadRouterMap()` chain. v4.22 will rewrite
  `StarlinkBlockService::suspend()` and `restore()` to delegate
  to data-report HTTP endpoints (same path the console + UI
  already use). Then `service.suspend` and `payment.add` webhooks
  will work correctly without code changes elsewhere.

### SAFETY
- New tab is read-only by default; unblock requires explicit click
  + JS confirm dialog.
- Admin-only.
- Per the standing rule, the new tab is wired in `$_tabFiles`,
  `$ALL_MODULES`, AND `includes/navigation.php` (sidebar) — three
  places, all updated.
- Cache-busting param + `cache:'no-store'` on every cross-plugin
  fetch — same workaround for UCRM's service worker as the console
  script.

### Lesson for SAFETY
- UCRM has a service worker (`public.php?page=app_sw`) that
  intercepts in-iframe fetches. Cross-plugin URLs trigger
  `Failed to fetch` / `ERR_FAILED` from inside the plugin iframe
  unless `cache:'no-store'` is set. Same URL works fine in a top-
  level browser tab.

## v4.21.25 (2026-04-29) — Console script: use data-report directly

### Why
v4.21.24 fixed KIT serial extraction but `slBlockOne(589)` still
returned `skipped_reason='no_routers'`. The third layer of the chain
(KIT → router_id) was failing because Hybrid's
`wifi_router_map.json` lookup didn't have entries for the suspended
customers — that map lives in `dishnet-data-report`, not Hybrid.

User pointed out the data-report WiFi tab already does end-to-end
blocking flawlessly via `dr_wifi_test_block`. Right architectural
question: don't recreate router lookup in Hybrid, call data-report's
existing endpoints.

### What changed
**Hybrid:** only the Chrome console script. PHP code unchanged.

`sl_manual_suspend.console.js` rewritten to:
- Audit via Hybrid `sl_audit_suspended` (unchanged)
- For each blockable customer:
  1. Call **`dr_wifi_lookup_by_kit`** (new in data-report v2.8.57)
     to translate kit_serial → router_id
  2. Call **`dr_wifi_test_block`** (existing in data-report) to
     actually pause via gRPC — same path as manual WiFi tab use
- New command **`slUnblockOne(clientId)`** — calls data-report
  `dr_wifi_test_unblock` for the resolved router

**Data Report (separate plugin):** ships v2.8.57 with new endpoint
`dr_wifi_lookup_by_kit`. Single new admin action ~80 lines, mirror
of existing `dr_wifi_lookup` but takes kit_serial instead of
router_id. Whitelisted in `$adminActions`.

### What didn't change
- `StarlinkBlockService` — kept as-is. Webhook auto-block path still
  uses it; if/when `wifi_router_map.json` is properly populated, it
  works. Manual sweep just bypasses it.
- Hybrid `sl_manual_suspend` endpoint — kept (still callable) but
  the new script doesn't use it.
- `sl_suspension_state` table — not written by the new flow. Manual
  blocks tracked only in data-report's test_block state. When
  customer pays, operator unblocks via data-report (or
  `slUnblockOne`); `payment.add` webhook's restore-on-payment path
  is irrelevant for these customers.

### Trade-off accepted
No automatic restore-on-payment for manually-blocked customers —
operator must unblock when payment received. Acceptable for the
26 backlog customers; long-term auto-restore needs `wifi_router_map`
populated for these KITs (separate work in data-report).

### Lesson for SAFETY
- When two plugins both touch the same data file, the plugin that
  writes it owns the endpoints around it. Don't duplicate-read
  across plugin boundaries.
- Admin session cookie (PHPSESSID) auto-flows between sibling
  plugins on same host — server-to-server HTTP works without
  passing tokens.

## v4.21.24 (2026-04-29) — KIT resolution multi-source

### What was wrong
v4.21.23 fixed the suspended-clients detection (26 found correctly via
live UCRM API + status codes 3/4). But every single one showed
`kit_count=0` and was skipped with action='skip (no KIT)'. Diagnosis:

- `sl_kits.json` doesn't have entries for these customers
- `getClientKitSerials()` only reads sl_kits.json
- → block code path returns `skipped_reason='no_routers'` even when
  the audit thinks they're blockable

So even when auto-block was technically working, it was failing
silently for the customers in production.

### Fix
Union of two KIT sources:

1. **sl_kits.json** with expanded field-name detection. UCRM JSON
   schemas vary — now also tries: `clientId`, `crmClientId`,
   `customer_id`, `customerId`, `assigned_client_id`, `assigned_to`,
   `kitSerial`. Plus the existing `client_id`/`crm_client_id`/etc.

2. **UCRM service.name regex.** Pattern: `/\bKIT[A-Z0-9]{8,}\b/i`.
   Picks up KITs embedded in service titles like
   `Site : ACME (KIT401723651PG7) : Service Plan Starlink...` —
   which is how DishNet's UCRM is populated.

   Service-name extraction only runs if sl_kits.json came up empty
   for the client → no extra round-trip when the JSON has the data.

### API changes
- Audit response rows now include `kit_source` field
  (`json` / `service_name` / `both` / `none`).
- Debug mode (`?debug=1`) reports:
  - `kits_json_loaded`, `kits_json_total` — is the JSON file
    even there, how many entries
  - `kits_by_source` — counts per source for the suspended set
  - `kits_sample_per_client` — first 8 client→KITs mappings
  - `router_map_path`, `router_map_total` — wifi_router_map.json
    in dishnet-data-report
  - `router_map_kits_matched_for_suspended` — how many suspended
    customers have at least one KIT that resolves to a router in
    data-report. **This is the real "blockable" count.** If a KIT
    isn't in the router map, the gRPC block call has nothing to
    target.

### Same fix in StarlinkBlockService
`getClientKitSerials()` in lib/StarlinkBlockService.php gets the same
multi-source treatment so the actual block code path matches what
the audit endpoint sees. Audit and block stay consistent.

### Tested
Regex tested against the 8 sample suspended service names from
production debug output: 6/8 matched. The 2 non-matches were
correct skips (one Starlink service whose title doesn't contain
the KIT — needs sl_kits.json fix or service title update; one
FTTH customer with no KIT, correctly excluded).

### Lesson for SAFETY
- Multi-source data resolution beats single-source brittleness.
  Anywhere code does `if ($X['client_id'] === ...)` against a JSON
  file UCRM didn't write itself, expect the schema to drift.
- UCRM service titles are the operator-controlled source of truth
  for KIT assignment in this install. Use them.

## v4.21.23 (2026-04-29) — sl_audit_suspended: live UCRM API call

### Why v4.21.22's fix wasn't enough
Production debug output revealed three problems:

1. **`client_search_index.json` is broken for status.** All 637
   clients show `status=''` — the index builder isn't capturing
   `client.status` from UCRM at all. This isn't a bug in v4.21.22,
   it's pre-existing.
2. **`ucrm_services_cache.json` is severely stale.** Showed only
   100 services with IDs 4-17 — old clients. Recently-active
   customers (1100-1300 range) absent entirely.
3. **My multi-signal filter included status=2** (which I assumed
   meant suspended). UCRM official codes are: 0=Prepared, 1=Active,
   **2=Ended**, **3=Suspended (admin)**, **4=Suspended (no payment)**,
   5=Quoted, 6=Inactive, 7=Cancelled, 8=Obsolete. Status 2 is
   "ended" services. So my filter was including all 100 stale ended
   services, mistakenly counting them as suspended → suspended_set
   had 44 fake entries → 0 blockable (since none of those old
   ended services have current KITs).

### Fix
Audit endpoint now calls UCRM API directly:
```
$crm->get('clients/services?statuses[]=3&statuses[]=4&limit=500')
```

- `statuses[]=3` = admin-suspended services
- `statuses[]=4` = no-payment-suspended services
- Same filter pattern as `cron_invoice_notify.php:226`
- Live data — no dependency on stale caches for the suspended set
- Falls back to fetch-all + local filter if the `statuses[]` filter
  syntax is rejected by the API
- Returns 502 with detailed error if UCRM is unreachable

Client metadata (name, phone, balance, tags) still comes from
`ucrm_clients_cache.json` for performance, with a per-client live
fetch fallback when the cache misses (e.g. brand-new client whose
cache hasn't refreshed).

### Debug mode now shows live data
- `api_strategy` used (filter syntax that worked)
- `raw_suspended_services` count
- `distinct_suspended_clients` count
- `service_status_histogram` (3 vs 4 split)
- 8 sample suspended services

### Authoritative reference
UCRM service status codes (per UISP REST API spec):
| Code | Meaning              |
|------|---------------------|
| 0    | Prepared            |
| 1    | Active              |
| 2    | Ended               |
| 3    | Suspended (admin)   |
| 4    | Suspended (no pay)  |
| 5    | Quoted              |
| 6    | Inactive            |
| 7    | Cancelled           |
| 8    | Obsolete            |

Documented here so future code stops guessing. Anywhere the codebase
uses different codes for "suspended", it's wrong (or pre-dates this
release and should be reviewed).

### Lesson for SAFETY
- **Don't trust local caches for "is currently suspended"** — they
  can be stale, partial, or never refreshed. Hit UCRM directly for
  authoritative status.
- The UCRM service status codes are FIXED — don't guess from sample
  data, use the table above.

## v4.21.22 (2026-04-29) — sl_audit_suspended: fix all-zero result

### What was wrong
v4.21.21's audit endpoint returned 0 across the board even when UCRM
had 28 suspended Starlink clients in its admin UI. Root cause:
`client_search_index.json` stores client.status as the raw value from
the UCRM API. `_buildClientSearchIndex()` defaults to `''` on
missing. UCRM's `client.status` field varies between integer
(5/6 for suspended in some installs), string (`'suspended'`,
`'active'`, `'lead'`), or empty/missing.

The old filter used `(int)$status === 5 || === 6` which casts both
`''` and `'suspended'` to `0` → silently filters everyone out.

### Fix
Audit now uses a UNION of three signal sources:

1. **Services cache** — any client with a service in
   `status ∈ [2, 4, 5]`. This is the same signal
   `accounts_dashboard.php:37` and `api_lte.php:24` use, and
   matches UCRM's web "Suspended clients" filter.
2. **Client status integer** — `status ∈ [5, 6]`.
3. **Client status string** — `status ∈ ['suspended', 'inactive',
   'archived']` (case-insensitive).

A client matched by ANY signal lands in the suspended set. Each row
carries `suspend_signals` (array) showing which signal(s) flagged
it. Totals expose `flagged_by_service` and `flagged_by_client`
sub-counts so data-quality issues are visible.

### Debug mode
`GET ?page=api&action=sl_audit_suspended&debug=1` returns:
- Cache sizes (index / clients / services / suspended set)
- `client_status_histogram` (raw values → counts)
- `service_status_histogram` (raw values → counts)
- 5 sample rows from each cache (with `gettype(status)`)

The Chrome script's new `slDebug()` calls this and pretty-prints.
Useful when audit returns zero — shows exactly what status shapes
are actually in the cache.

### Lesson for SAFETY
- `client_search_index.json`'s `status` field is **not** reliably
  numeric. Anywhere code does `(int)$idx['status'] === 5`, it's
  brittle.
- Prefer **service-status-based** detection where possible — that
  field IS reliably numeric in the services cache and is the
  authoritative signal for "is this customer's service suspended".

## v4.21.21 (2026-04-29) — Manual Starlink suspend tooling

### Why
- v4.21.17 confirmed auto-block was silently broken from v4.21.0
  through v4.21.16. Customers UCRM marked as suspended kept their
  internet.
- Manually pausing in dishnet-data-report bypasses
  StarlinkBlockService entirely, so `sl_suspension_state` doesn't get
  a row → `payment.add` webhook calls `restore()` which finds nothing
  → customer stays blocked even after paying.
- Need a way to retroactively block UCRM-suspended-but-not-actually-
  blocked customers via the same code path the webhook uses, so the
  state machine and restore-on-payment work for them.

### What
- Two admin-only endpoints appended to
  `includes/api/api_crm_misc.php`:
  - `GET  ?page=api&action=sl_audit_suspended` — read-only.
    Returns `{totals, rows, config}`. Each row has `client_id, name,
    phone, balance, plans, client_status, is_vip, vip_reason,
    kit_count, kit_serials, already_blocked, blockable`. Sorted
    blockable-first.
  - `POST ?page=api&action=sl_manual_suspend` — body
    `{client_id, mode}`. Loads StarlinkBlockService, calls
    `suspend()` with `triggeredBy='manual:<admin_name>'` and
    `eventType='admin.manual_suspend'`. Same code path as the
    webhook → state row, audit log, retry queue, restore-on-payment
    all work automatically.
- New file at plugin root: `sl_manual_suspend.console.js`. Operator
  pastes into Chrome DevTools Console while on the plugin page.
  Defines `slAudit() / slBlockAll() / slBlockOne() / slConfirm()`
  globals. `slAudit()` is read-only and pretty-prints
  `console.table`. `slBlockAll()` requires explicit
  `slConfirm("STARLINK_PROCEED")` to fire. 2-second delay between
  calls.

### Safety
- Audit endpoint READ-ONLY — no side effects.
- Suspend endpoint admin-only (`$isAdmin` guard).
- VIP guard runs server-side inside `StarlinkBlockService::suspend()`
  even though the audit also pre-checks — defense in depth.
- Idempotent (suspend code skips if client already in suspended
  state, returning `skipped_reason='already_suspended'`).
- Chrome script needs explicit `STARLINK_PROCEED` token to fire.
- `triggered_by_event='admin.manual_suspend'` and
  `suspended_by='manual:<name>'` make manual blocks distinguishable
  from webhook-driven blocks in the audit log.

## v4.21.20 (2026-04-29) — Real client IP capture (was proxy IP)

### What was wrong
- Customer App Logins dashboard (v4.21.19) showed every audit row with
  IP `172.18.251.6` — that's UCRM's internal Docker reverse-proxy IP,
  not the customer's actual IP.
- `REMOTE_ADDR` is always the proxy IP when running behind UCRM's
  reverse proxy. The real client IP arrives in `X-Forwarded-For`
  (chain — first entry is original client) or `X-Real-IP` (single).
- `RetailerAuth::webLogin()` had been doing this correctly for
  staff successful logins all along. Other call sites were naive.

### Fix
- New helper `getClientIp()` in `lib/bootstrap_data.php` (loaded from
  every entry point: public.php, api/index.php, main.php, webhook.php).
- Same fallback chain RetailerAuth uses; comma-handling for forwarded
  chains; idempotent via `if (!function_exists(...))` guard.
- Call sites updated:
  - `ca_audit()` in `includes/api/api_customer_app.php` —
    all customer app audit rows
  - `app_tos_consent` INSERT — legal consent records
  - `includes/post/post_auth.php` — failed staff login logging
    (successful path was already correct via RetailerAuth)
  - `includes/post/post_kyc.php` — KYC edit + refund audit_log
- Existing rows with IP=172.18.251.6 stay as-is — can't reconstruct
  historical IPs. New rows from v4.21.20 onward will be correct.

### Intentionally NOT touched
- `RetailerAuth::webLogin()` — already correct, inline pattern,
  zero risk if left alone.
- `LoginRateLimiter` — rate-limit identifier (kept as REMOTE_ADDR
  is fine for now; would need separate review).
- `EventBus`, other backend audit paths — low value, can sweep later.

### Lesson for SAFETY
- Anywhere you log a "user's IP", use `getClientIp()` not
  `$_SERVER['REMOTE_ADDR']`. The naked `REMOTE_ADDR` will always
  resolve to UCRM's internal proxy IP and is essentially useless
  for forensics, abuse detection, or legal evidence.

## v4.21.19 (2026-04-29) — Customer App Logins admin tab

- Mirrors the staff Access Log idea for the customer-facing app.
- Reads existing `app_audit_log` (written by `ca_audit()` in
  `includes/api/api_customer_app.php` since OTP login was introduced).
  No new schema needed.
- Self-heals `app_audit_log` + creates 3 indexes
  (`idx_app_audit_at`, `idx_app_audit_action_at`, `idx_app_audit_client`)
  for fast dashboard queries on busy installs.
- KPIs: logins today / 7d / 30d, unique users 30d, failures 7d,
  channel mix (phone vs email).
- "Who's Using The App" table per `crm_client_id` with name
  enrichment from `ucrm_clients_cache.json`, channel split, failure
  count, last seen, last IP.
- Anonymous failures (OTP attempts where the lookup failed before
  associating a `crm_client_id`) bucket separately so admin can spot
  abuse patterns.
- "Recent Failures" compact table with friendly reason labels.
- Channel detection: reads `login_mode` from details JSON (v4.21.7+);
  falls back to `@`-in-identifier heuristic for older rows.
- Wired in all three places (apply the v4.21.18 lesson):
  - `$_tabFiles` (router): `'app_logins' => 'tabs/admin/app_logins.php'`
  - `$ALL_MODULES` (permission map): admin-only
  - `includes/navigation.php`: link in Admin section after Access Log

## v4.21.18 (2026-04-29) — Starlink Suspensions nav link

- v4.21.16/17 missed that `$ALL_MODULES` in public.php is NOT what
  renders the side-nav. The actual nav is hand-coded in
  `includes/navigation.php`.
- Added the Starlink Suspensions link in the Admin section, after
  Access Log (line ~414), admin-only.
- Direct URL ?page=dashboard&tab=starlink_suspensions already worked
  in v4.21.17 — this release just makes the nav entry discoverable.

### Lesson for SAFETY
- When adding a tab, three places need updates, not two:
  1. `$_tabFiles` in public.php (router)
  2. `$ALL_MODULES` + `$_tabPerms` in public.php (permission/access map)
  3. **`includes/navigation.php`** (the actual rendered side-nav)
- `$ALL_MODULES` is permission metadata, not nav rendering.

## v4.21.17 (2026-04-29) — Self-heal sl_suspension_state + diagnosis of silent failure

### Critical operational finding
- v4.21.16 surfaced that `sl_suspension_state` and `sl_suspension_log` did
  not exist in production plugin.sqlite3 — despite migration 057 being
  recorded in `_migrations`.
- Implication: every UCRM `service.suspend` webhook since v4.21.0 was
  silently failing the auto-block step. The try/catch at webhook.php:1173
  swallowed "no such table" errors and returned 200 — so customers got
  the suspension WhatsApp, but no devices were ever paused, no SSID
  swapped. Suspended customers stayed online.
- Likely root cause: 057 ran while the DB was already in a partially-bad
  state. MigrationRunner catches "safe" errors and continues
  (lib/MigrationRunner.php:130–133), then marks the file as applied
  regardless of outcome (lines 139–143). 057 is recorded as applied;
  tables don't exist; runner never retries.

### Fix
- tabs/admin/starlink_suspensions.php now self-heals on render.
- Same pattern as duplicate_log.php uses for migration 054.
- `CREATE TABLE IF NOT EXISTS` for both tables with the full v4.21.5
  schema (including block_mode, bypass_event_count, last_bypass_at,
  bypass_alerted_at — from 058+059, which would have errored with
  "no such table" if 057's parent table wasn't there).
- Defensive ALTERs in try/catch handle the case where 057 ran but
  058/059 didn't.
- Green confirmation banner appears once when tables are first created.
- After this tab loads ONCE, future service.suspend webhooks will
  work end-to-end. The webhook code path was never broken — only the
  SQL backing was missing.

### Lesson for SAFETY
- "Migration applied" in `_migrations` ≠ "schema is correct".
- For any future feature that requires a new table, also add a
  defensive CREATE TABLE IF NOT EXISTS at the top of the consuming
  tab/service. Cheap, idempotent, makes the code robust to
  migration-runner edge cases.

## v4.21.16 (2026-04-29) — emergency_repair fix + Starlink Suspensions tab

### emergency_repair endpoint fix
- v4.21.15-and-earlier had the handler at public.php line 128, BEFORE
  `$dataDir = getDataDir(__DIR__)` ran on line 200. Result: PHP warned
  "Undefined variable $dataDir" and the DB path resolved to bare
  '/plugin.sqlite3' which couldn't be opened — masquerading as a real
  corruption error.
- Fixed: handler relocated to AFTER bootstrap_data.php require (now
  lines 126/149).
- Diagnostic output rewritten:
  - Full PRAGMA integrity_check (all rows, not integrity_check(1))
  - Per-table read probe loop — pinpoints exactly which tables fail
  - Auto-generated drop_table URLs per bad table found
- Four explicit actions: diagnose (default, read-only), clear_wal,
  drop_table&t=NAME&confirm=YES_DROP_NAME, vacuum.
- drop_table BLACKLISTS money/customer tables — refuses to touch
  cb_ledger, cb_ssp_register, staff_ledger, staff_expenses,
  wallet_topups, cash_handovers, payment_collections, payments,
  kyc_applications, leads, lte_subscribers, fiber_purchases,
  fiber_invoices, sl_kits, duplicate_confirmations.
- The endpoint is gated by data/emergency_repair_key.txt (default
  'DISHNET_REPAIR'). Drop also requires &confirm=YES_DROP_<name>.

### tabs/admin/starlink_suspensions.php (NEW)
- Admin-only tab giving operational visibility into the v4.21.0+
  Starlink auto-block subsystem.
- List view: KPI counters per state, filter chips, table of all
  rows in sl_suspension_state with customer name (from
  ucrm_clients_cache.json), router_id, KIT, mode (full/pause/bypass),
  retry count, bypass count, last error.
- Detail view (?client_id=N): per-router state breakdown, paused
  MAC lists, pre-existing-paused MACs, last 200 audit log entries
  from sl_suspension_log.
- Force Restore button (admin only, CSRF-protected) calls
  StarlinkBlockService::restore() with triggeredBy='manual:<name>'
  — same idempotent code path as service.unsuspend webhook.
- Defensive: graceful "migration 057 not run" message if tables
  are missing.
- Table is registered in $_tabFiles (key 'starlink_suspensions') and
  in the Admin menu group, between access_log and sync_queue.

## v4.21.7 (2026-04-28) — Email login option for customer portal
- Customer login (?page=customer_login) now has Phone | Email tabs.
- Email mode: looks up CRM client by email (ca_find_clients_by_email),
  sends OTP via SMTP (ca_send_otp_email), same TTL + rate limit as phone.
- Schema unchanged: app_otp_pending.phone column repurposed as generic
  identifier (emails contain @, phones don't, no collision possible).
- Both app_send_otp and app_verify_otp accept either field.
- SMTP uses existing DailyReportService config keys with UCRM fallback.

## v4.21.9 (2026-04-28) — Cashbook running balance: voided exclusion fix
- Two voided statuses exist in cb_ledger: 'voided' and 'voided_reconcile'.
- Dashboard balance always used status='approved' (correct, excludes both).
- CSV/ledger running balance used status != 'voided_reconcile' (WRONG —
  was counting 'voided' rows). Caused a USD drift visible to admins (the real amount is not repeated here).
- Fixed: getEntries() and getLedger() now use
  status NOT IN ('voided','voided_reconcile') for running-balance math.
- Voided rows REMAIN visible in row list (audit trail preserved).
- buildWhere() unchanged — voided rows still listed.
- api_cron_debug.php hov-entries query unchanged (debug endpoint, not balance).

## v4.21.8 (2026-04-28) — SMTP centralized + diagnostic tab
- New lib/MailService.php — single source of truth for outbound email.
  Reads only UCRM mailer settings (no plugin-level smtp_* config keys).
- New lib/OtpEmailTemplate.php — branded HTML+text OTP email matching
  the design demo. Replaces plain-text v4.21.7 version.
- New tab smtp_diagnostic — admin-only tool to test TCP/TLS/AUTH and
  send real test emails using the OTP template.
- ca_send_otp_email is now a thin wrapper. ~150 LOC of duplicated
  SMTP plumbing removed.

## v4.21.7 (2026-04-28) — Email login alongside WhatsApp
- Customer login (?page=customer_login) gets a Phone/Email tab switcher.
- Phone tab is default (preserves existing flow). Email tab for customers
  whose registered phone doesn't have WhatsApp.
- Email lookup uses client_search_index.json (already has email field).
- OTP via raw SMTP (smtp_* config, falls back to UCRM mailerHost etc).
- app_otp_pending.phone column reused as generic identifier (emails contain
  @, can't collide with phone strings).
- Rate limit 10/hour per identifier — both channels share the limit.
- 'Email not found' error guides customer to Phone tab (option 3).

## v4.21.6 (2026-04-28) — VIP cache freshness fix
- isVipClient() now accepts ?array $freshClient parameter. Webhook
  passes the just-fetched UCRM client object (existing API call,
  zero added latency) so tag check uses live data, not the stale
  daily-refreshed cache.
- suspend() entry point also accepts ?array $freshClient.
- client.edit webhook now refreshes ucrm_clients_cache.json for that
  one client immediately, so other read paths see fresh tags too.
- Net effect: customer tagged NO_AUTO_BLOCK at 9am is protected on the
  next suspend webhook (was previously: ~18 hour stale window until
  next 03:00 cache refresh).

## v4.21.5 (2026-04-28) — Staff-bypass detection
- processExtensionQueue() now distinguishes three classes of unpaused MAC:
  NEW DEVICE (pause), BYPASS (we paused it but staff unpaused via app —
  re-pause + alert), PRE-EXISTING (customer's own pause, leave alone).
- Bypass-event threshold = 3 events. Cooldown = 6h between admin alerts.
- Migration 059 adds bypass_event_count, last_bypass_at, bypass_alerted_at.
- WA template starlink_bypass_alert sends to whatsapp_admin_phone with
  customer name, count, device list. Cooldown prevents admin spam.

## v4.21.4 (2026-04-28) — Pause-only is production default
- New default block_mode = 'pause_only' (was 'full' in v4.21.0–v4.21.3).
- Pause-only skips SSID/password change — customer's existing WiFi password
  keeps working when service is restored. No support call to share new pass.
- Tradeoff: leaky for new devices joining after block. Mitigated by new
  processExtensionQueue() called every 10 min from existing
  cron_starlink_block_retry.php — re-pauses any new MAC on SUSPENDED +
  pause_only rows.
- Migration 058 adds block_mode column. Existing rows default to 'full'
  for backward compat (their original lifecycle completes correctly).
- Override via config: starlink_block_default_mode = 'full' if you want
  the old full-block behavior back.
- restore() only adds creds to WA payload for full-mode rows.

## v4.21.3 (2026-04-28) — Postpone lifecycle handling
- service.postpone webhook now does work (was previously no-op).
- New WA template '⏰ Service Temporarily Restored' explicitly warns
  customer their bill is still pending. Different from the regular
  '✅ Service Restored' (which implies they paid).
- Calls StarlinkBlockService::restore() to unpause devices, same code
  path as service.unsuspend.
- Writes data/recent_postpone_<clientId>.marker (3-min validity) so
  any concurrent service.unsuspend event suppresses its own WA to
  avoid customer getting two contradictory messages.
- Lifecycle is now: Active → Suspended → Postponed → Active again.
  All four states have distinct customer-facing messages.

## v4.21.2 (2026-04-28) — VIP suspension fully silent
- VIP early-skip moved into webhook.php (was only inside StarlinkBlockService).
- NO_AUTO_BLOCK clients now receive ZERO customer-facing signals on
  service.suspend: no WhatsApp, no FCM push, no device block.
- Single private admin WA ('🛡️ VIP Suspension Intercepted') is the only
  signal. Includes client name, CRM ID, service name, outstanding $.
- Internal VIP check inside StarlinkBlockService::suspend() remains as
  defense-in-depth for direct callers (manual override buttons, future API).
- VIP guard failure falls through to standard suspend (non-VIP behavior
  preserved). Logged for review.

## v4.21.1 (2026-04-28) — VIP tag matching ID-first
- isVipClient() now matches UCRM tag by ID first (config: 
  starlink_block_vip_tag_id, default 84), name fallback (default
  'NO_AUTO_BLOCK'). ID match survives rename, name match survives
  delete-and-recreate.

## v4.21.0 (2026-04-28) — Starlink auto-block on suspension
- New module: lib/StarlinkBlockService.php orchestrates per-router
  device pause + SSID/password change when UCRM fires service.suspend.
- Cross-plugin reads: sl_kits.json (Finance) → wifi_router_map.json (Data Report).
- gRPC bridged via loopback HTTP to dishnet-data-report's dr_wifi_* actions.
- New tables (migration 057): sl_suspension_state (state machine + saved
  original credentials + paused MAC list), sl_suspension_log (audit).
- Three webhook hooks: service.suspend (block), service.unsuspend
  (restore + WA enriched with original SSID/password), payment.add
  (instant restore, no wait for UCRM's unsuspend event).
- Cron retry: cron_starlink_block_retry.php every 10 min, 5-attempt cap,
  WA admin alert on exhaustion (state=error_manual_required).
- VIP guard: NO_AUTO_BLOCK tag in UCRM client OR config key
  starlink_block_vip_clients (CSV/array of client IDs) skips block,
  alerts admin instead. Critical for embassy/IOM/UN customers.
- Bypass-mode dishes (is_bypassed=true): live MACs paused but SSID/
  password change skipped (no Starlink WiFi to modify).
- Idempotent: duplicate webhook fires are no-ops once state is
  suspended/restored. State machine prevents partial-block races.

## v4.11.3 — Phase 1 SSP expense fix (2026-03-30)
- ROOT CAUSE: approveExpense() passed raw SSP value (e.g. 30,000) as `amount` to
  addEntryRaw() instead of the USD equivalent, AND never passed `ssp_amount` at all.
  This caused 12 expense_sync cb_ledger rows to show Payment SSP = 0, overstating
  company SSP balance by at least a real SSP amount, not repeated here (Diko alone, one month).
  quick_approve in staff_cashbooks.php had NO cb_ledger write at all.
- FIX 1 (lib/ExpenseAdvanceService.php): approveExpense() now computes
  _cbAmount = ssp_amount / rate for SSP expenses, passes ssp_amount + ssp_rate.
  SAFETY RULE 8 now enforced: cb_ledger.amount is always USD.
- FIX 2 (tabs/accounts/staff_cashbooks.php): quick_approve now writes to cb_ledger
  via addEntryRaw() (validation_ref='CEXP-{id}', source='expense_sync'). Non-fatal
  try/catch so approval never blocks on cashbook failure.
- BACKFILL (fix_expense_ssp_amounts.php): one-time idempotent script updates
  existing broken rows. Dry run default; &dry_run=0 to apply.
  Action: ?page=api&action=fix_expense_ssp_amounts
- DEPLOYMENT: Run fix_expense_ssp_amounts with dry_run=0 immediately after upload.


- ROOT CAUSE: Cash balances diverged across 5 data sources (payment_collections.json,
  cash_expenses.json, staff_expenses SQLite, cash_handovers.json, cash_advances SQLite,
  staff_transfers SQLite). StaffCashPositionService, SnapshotService, and SQLite VIEW
  all computed slightly different numbers. Caused a USD balance bug (Bidal), a USD mismatch (Diko),
  $0 vs a non-zero balance bug (amount not repeated here).
- FIX: New `staff_ledger` SQLite table — one row per cash movement, one balance query.
  Balance = SUM(in) - SUM(out) WHERE status NOT IN ('voided','cancelled')
- Migration 045: staff_ledger table with 8 indexes (idempotency, staff+currency, source,
  date, category, CRM payment, balance covering). UNIQUE index on idempotency_key.
- StaffLedgerService.php: record(), voidByKey(), voidBySource(), voidByCrmPayment(),
  balance(), position(), allPositions(), entries(), monthlySummary(), reconcileVsOld()
- StaffLedgerWriter.php: fail-safe dual-write helper — NEVER blocks primary write path.
  Methods: onCollection, onCollectionVoided, onCrmPaymentDeleted, onAdvanceIssued,
  onAdvanceReturn, onAdvanceCancelled, onExpenseApproved, onExpenseVoided,
  onHandoverConfirmed, onHandoverReverted, onTransferCreated, onTransferVoided
- backfill_staff_ledger.php: one-time idempotent import from all 6 sources. Detects
  unified expenses (Phase 3) to avoid double-counting. Transaction-wrapped.
- Dual-write integrated at 12 write points:
  KycService, post_sales, webhook payment.delete, ExpenseAdvanceService (4 methods),
  StaffTransferService (create+void), post_field confirm_handover,
  handover_queue (admin_record + revert), staff_cashbooks (quick_approve + void)
- API: 8 endpoints in api_staff_ledger.php (backfill, balance, position, positions,
  entries, reconcile, summary, stats)
- Idempotency keys: COL-{id}, ADV-{id}, ADVRET-{id}, EXP-{id}, FEXP-{id}, HOV-{id},
  TRFOUT-{id}, TRFIN-{id}
- SAFETY: staff_ledger is financial data — NEVER alter columns. Use new migrations.
  Dual-writes are fail-safe (try/catch, nightly backfill catches gaps).
- DEPLOYMENT: After upload, call API action=staff_ledger_backfill to populate from
  existing data. Then action=staff_ledger_reconcile to verify vs old sources.
  Phase 5 (switch reads) deferred to next session after reconciliation confirms match.
- DUAL-READ MODE (v4.11.3b): DualReadCashPosition replaces StaffCashPositionService at
  all 13 read points. Reads from BOTH staff_ledger AND old JSON/SQLite, compares, logs
  mismatches to data/ledger_mismatches.json. Returns ledger value. Admin sees red banner
  on mismatch. ROLLBACK: set ledger_enabled=false in config → instant revert to JSON.
- SSP FIX: cash_ins.json was missing from backfill (SOURCE 7). Added CIN-{id} idempotency
  keys. DualReadCashPosition::getSSPBalance() replaces 5 broken inline SSP calculations
  that were double-counting (JSON+SQLite) or undercounting (broken ssp_amount). Affects:
  staff_cashbooks hero, staff_cashbooks grid, my_account SSP balance, SSP expense guards.
- PARTIAL HANDOVER: Handover Queue "Record" button now has editable amount field (was
  hidden field locked to full balance). Backend validates amount <= cash position.
- Ledger Health tab: Settings → Ledger Health shows comparison table, mismatch log,
  Rebuild/Reconcile/Toggle buttons. Admin only.
- New idempotency key: CIN-{id} for cash_ins.json entries (SSP Received, Exchange, USD Received)

## v4.11.0 (2026-03-24) — HRM Module Phase 1A
- HRM Module: employee profiles, salary structures, payroll engine, leave management
- Migration 041: 8 new SQLite tables + payroll_ref on cb_ledger
- Personal pay guard: Salary, Transport Allowance, Food Allowance, Bonus, Employee Benefit no longer auto-link to cash_ins.json
- Payroll disbursements auto-post to cb_ledger with source='payroll'
- WhatsApp payslip notifications replace misleading "Cash Received" for salary
- 3 new services: HrmService, PayrollService, LeaveService
- 4 new tabs: HRM Dashboard, Employees, Payroll, Leave Management
- API: 25+ endpoints in api_hrm.php
- SAFETY: HRM tables have financial data — NEVER alter columns in hrm_disbursements or hrm_payroll_lines

## v4.10.3 (2026-03-20) — Fiber Finance Engine (P&L + Leakage + Sync + Import)
- FiberFinanceEngine.php: full P&L engine mirroring Fiber Finance plugin logic
  Revenue - Cost - Partner Share = Profit per plan, 3 profit modes (fixed/revenue_share/profit_share)
  Margin %, true margin (profit/(cost+partner)), revenue at risk, supplier payable
  Configurable status map via config['fiber_status_map']
- Splynx sync: pulls all customers + internet services, caches in SQLite,
  auto-maps customers to CRM by email → phone → name, enriches CRM status
  Status change logging on every transition (prune at 2000), churn analytics
- Leakage: Splynx active + CRM not active = cost exposure. Profit anomaly = reverse
- Auto-fix reconciliation with 30% mass change guard (force override available)
- Event audit log: emitEvent() to rotating file (5000 entries)
- Sync health: healthy (<2h) / stale (<6h) / critical (>6h)
- Profit leak plan flagging: is_leak if profit<0 or margin<threshold
- DATA IMPORT: lib/fiber_data_import.php reads Fiber Finance JSON backup
  Tested: 198 services, 154 customers, 4 plans, 7 invoices, 225 status changes
  Production P&L: real monthly revenue, cost, profit and margin figures (not repeated here)
- BACKGROUND CRON: cron_fiber_sync.php registered in master.php
  Splynx sync on configurable interval (default 60min), monthly snapshot on 1st,
  missing invoice alert on 10th, daily leakage + low margin WA alerts
- PERFORMANCE: calculateExpected() uses local SQLite cache (was Splynx API),
  lazy loading per sub-tab, single-pass buildKpiCache on Dashboard,
  getTrend batch queries (2 instead of 12), getDashboardStatsLight for badges
  Result: ~100x faster (5-15s → 10-50ms per page load)
- Migration 039: fiber_services_cache, fiber_customer_map, fiber_sync_log,
  fiber_status_changes, expanded fiber_plan_costs with revenue/partner/profit_mode
- 8 sub-tabs: Dashboard, Finance, Invoices, Reconcile, Leakage, Services, Customers, Plan Costs
- data/fiber_backup/ included with production data for one-click import

## v4.10.2 (2026-03-20) — Fiber Purchasing Reconciliation (All Phases)
- New module: Fiber Costs — supplier invoice tracking + reconciliation
  3 new SQLite tables: fiber_supplier_invoices, fiber_plan_costs, fiber_cost_snapshots
  (migration 038_fiber_purchases.sql)
- FiberPurchaseService.php: invoice CRUD, lifecycle (received→verified→approved→paid→posted),
  expected cost calculation from Splynx active services × plan costs, per-plan line-item
  reconciliation, plan cost history tracking, price change detection, leakage detection,
  monthly snapshots, missing invoice check, post-to-cashbook integration, dashboard stats, trend data
- api_fiber_purchase.php: 20 REST endpoints — invoices, reconciliation, plan costs, trend,
  snapshots, price changes, leakage, missing invoice check, post-to-cashbook
- tabs/accounts/fiber_costs.php: 4 sub-tabs (Dashboard, Invoices, Reconcile, Plan Costs)
  Dashboard: hero cards, alert banners (missing invoice, price changes), 6-month CSS bar chart,
  expected by-plan table, latest invoice summary
  Invoices: record with line items, status workflow buttons, variance column, post-to-cashbook
  Reconcile: period picker, expected vs actual side-by-side, per-plan drill-down with qty/cost diffs
  Plan Costs: CRUD with effective dates, supplier/plan history
- NotificationService: 5 new fiber methods — fiberInvoiceRecorded, fiberVarianceAlert,
  fiberPriceChangeAlert, fiberMissingInvoice, fiberInvoicePosted
- WA triggers: invoice recorded → admin, variance >5% → admin, post-to-cashbook → admin
- Navigation: "Fiber Costs" under Accounts section

## v4.10.1 (2026-03-20) — WhatsApp Notification Bugfixes + Failed Queue
- FIX: cash_declaration.php sendVia() had wrong argument order — sender/phone/message were swapped.
  Cash discrepancy alerts to admin were silently failing (message treated as phone → stripped → empty → skipped).
- FIX: cron_lte_usage.php sendAdmin() had event name as message, actual message buried in array.
  LTE safety guard alert was sending garbled text ("lte_safety_alert") instead of the real warning.
- NEW: Notification Queue — failed WA sends now auto-queue in SQLite (notification_queue table)
  with full message body preserved. Admin can view, retry (single/bulk), dismiss, and purge old items.
  Migration: 037_notification_queue.sql. UI: tabs/engage/failed_queue.php.
  API: notification_queue, notification_retry, notification_retry_bulk, notification_dismiss,
  notification_dismiss_all, notification_purge (all in api_notifications.php).
  sendVia() and sendDocument() both queue failures; retry detects document type and re-sends via
  sendDocument() for PDFs. Retry mode flag prevents re-queueing during retry attempts.

## v4.10.0 (2026-03-20) — Stock Management Phase 1
- New module: unified Stock Management across Starlink, Fiber, LTE, General equipment
- 5 new SQLite tables: stock_categories, stock_units, stock_quantities, stock_movements, stock_purchases
  (migration 036_stock_tables.sql)
- StockService.php: catalog CRUD, unit lifecycle (inbound/checkout/checkin/install/return/transfer/write_off),
  quantity tracking, purchases, dashboard stats, agent holdings, movement log, CSV export
- api_stock.php: 18 REST endpoints with role-based access control
- stock_dashboard.php: admin UI with 6 sub-tabs (Dashboard, Catalog, Inventory, Receive Stock, Movements, Holdings)
- my_equipment.php: field agent PWA view of checked-out items with check-in/install actions
- Seed catalog from existing kyc_devices.json on first run
- Invoice queue filter: only Fiber/Starlink installations notify accountant (not General Work jobs)
- routes.php: added PHP 7.4 polyfills, removed dead api-docs.html route

## v4.9.21 (2026-03-19)
- Cash chain auto-link: all 6 approval paths now create cash_ins.json for receiving staff
  (admin cashbook, API cashbook, approve_expense, approve_staff_payment, batch_approve_staff, quick_approve)
- WhatsApp: staffCashReceived() notification on all 6 paths via ACCOUNTS sender
- Delivery PDF: DeliveryPdfService generates T&C PDF on cash KYC submit, sends via WASender
  (templates/delivery_starlink.html, templates/delivery_fiber.html)
- kycCrmCreated() skips customer welcome when delivery PDF already sent (cash sales)
- serve_delivery_pdf endpoint for permanent HMAC-protected legal document serving
- Staff Cashbooks: SSP balance on tiles, list view toggle, filter (with balance), search, totals bar
- SSP hero card for support roles (support_leader, support) — shows SSP as primary balance
- Receipt photo link added to Diko's wallet ledger entries
- NotificationService: new staffCashReceived() method
- SSP Overview: new read-only tab (tabs/accounts/ssp_overview.php) — company-wide SSP position
  dashboard showing: summary cards (purchased/spent/circulation/pool/rate), per-person breakdown
  table with balance + % of total, chronological movement log with type filters, auto-link
  mismatch warnings. Registered in public.php + navigation.php.

## v4.9.20 (2026-03-19)
- Multi-contact KYC registration (up to 5 contacts per customer)
- PDF kill-switch: wa_send_pdf config flag disables all 6 PDF-via-WhatsApp flows
- SAFETY.md + MANIFEST.md guardrail system added

## v4.9.19 (2026-03-19)
- Currency separation: SSP excluded from USD running balance
- Separate CSV export per currency
- Dual-currency All view
