# F-109-S1 fix design: every read of a client's services through `clients/services?clientId=N`

Status: DESIGN, DECIDED by the owner on 31 Dec 2026 (§9, the box at its head). Nothing is built.
Code read: the installed plugin, release 5.18.109, commit `3dceff8`. Plugin paths are from the plugin root.
`scripts/…` and root `docs/NN` are the work repository's.

Labels. **MEASURED**: the read-only run of 31 Dec 2026 17:38 UTC (`scripts/standing-readings.php`), an earlier
measurement it names (with its date), or a scratch run on PHP 8.3.6 (said so each time; never on production's PHP
8.1.34 or on 7.4). **READ**: from code or a record, with file:line. **INFERRED**: a conclusion, not observed.
Scratch files named here (`v2/…`, `v3/…`, `v4/…`, `v5check/…`, `v6check/…`, `adv-v3/…`, `verify/…`) are kept in
`wip/design-client-services/scratch/`, each re-run for the final text (31 Dec); run one with `php <file>`.
No phone number, name, key, client id or client's data appears here, and none may appear in anything this design
adds. The client numbers in §6 (1 to 3, 7, 8, 11, 21) are test fixtures, never real clients.
Two findings: **F-109-S1**, the per-client path (§1.1–§1.4), and **F-109-S2**, a forged KYC cancel (§1.5).

## 1. What was measured, and what the code does today on Uganda

### 1.1 Measured

- **MEASURED on 23 Sep**, not since: uCRM 4.5.33 (root `docs/07:2401`, "measured 23 Sep"); UISP 3.0.159 and uCRM
  4.5.33 both in the 23 Sep server check (**READ** the work repository's `dishnet-hybrid-sudan/docs/120…:234`). An
  upgrade since then is not excluded.
- **MEASURED** `GET clients/{id}/services` answered HTTP 405 for 33 of 33 clients, each a different client. The
  slowest answer was 1.0 s, so not a time-out (root `docs/07:18151-18153`).
- **MEASURED** `GET clients/services?clientId=N&limit=100` answered all 33 with a JSON list. 12 of 33 held a service.
  No answer was a full page of 100 (`docs/07:18153-18154`).
- **For those 33 clients only, not for every client.** How: N-SU6 ran the installed `DishNetTools::liveServices`
  through a client that answers the list path (**READ** `scripts/standing-readings.php:800-806`). That client refuses
  a row whose `clientId` is not the asked integer (`:295-296`). `strictServiceRows` refuses a row whose `id` or
  `status` is not an integer (`DishNetTools.php:222-224`).
  - **MEASURED**: every row carried an integer `clientId` equal to N: all 33 answers were usable lists, every row
    naming the asked client (`docs/07:18153-18154`).
  - **INFERRED**: every row carried an integer `id` and `status`. A refused row would make that chat's standing
    `unknown`. The printed standings hold no `unknown` (sales former 1, lead 14; support existing 10, former 2,
    lead 9, registered 2; `docs/07:18155-18156`), and the counts print only keys that are present (**READ**
    `standing-readings.php:127-133`). The counts are per chat (38), not per client (33).
- **Reported by N-SU1** (the same run): the assistant on; Part U (`customer_standing_enabled`) off; Part E
  (`existing_customer_enabled`) off; the prompt in append mode, with custom text set; `shopbot_ai_url` not set; the
  channel registry on. **UNVERIFIED here**: no record in the repository copies N-SU1's values (**READ**: not in root
  `docs/07`, `docs/81` or `wip/build-5.18.109/MILESTONES.md`), and the run's log is not in the repository.
  - What the records do say (**READ**): Parts E, V and U were each off at deployment (root `docs/07:17917`); Part U
    "is not switched on" and "stays off" (`:18147`, `:18160`); Part E stays off by the owner's AC-O2 (a)
    (`:18131-18132`). N-SP5 reads every switch again (§7.1).
- **MEASURED** earlier: the full services list held every ended service, status 2 (5 Dec, N-V2). Uganda held services at
  codes 1 and 2 only; asked for every other code 0–9, none existed, so no suspended (code 3) service (3 and 5 Dec, N-E1,
  root `docs/81:4327-4330`, `:4393-4394`). **Corrected 2 Jan 2027:** N-E1 read an error as "none" (**READ**
  `scripts/part-e-readings.php:143-150`), and on 2 Jan uCRM answered HTTP 400 at code 9, so "none" at 9 was never
  measured; at 0 and 3–8 the 2 Jan reading found empty answers (§7.5).
- **The 26 Sep runs.** **READ** root `docs/39:64`: two runs of `scripts/journey-audit.sh` on 26 Sep, the `--identity`
  and `--chain` runs for one client, at 08:40–08:41 and at 09:44. Root `docs/39:69` records the client's service at
  status 1, with price, since-date and period. Only the `--identity` block prints those (**READ** at HEAD
  `journey-audit.sh:357-358`). The `--chain` block reads at `:755` and prints id, plan, status and attributes
  (`:761`) and the kit serials (`:762`), never price, since-date or period. `docs/39` does not name the path.
  - The script was first committed at 10:47 UTC on 26 Sep (`a2ea19f`), after both runs. So the code that ran is not
    in git. In `a2ea19f` both blocks GET `clients/services?clientId=$cid` (`:337` and `:728`; `:357` and `:755` at
    HEAD).
  - **INFERRED** from the committed script: the list path answered on 26 Sep. Root `docs/07:18558-18561` now says
    this, and names the first committed version's line as 337 (**READ** `:18560`, corrected in the work
    repository's `53d73f9`).
- **NOT MEASURED**: South Sudan's uCRM (version, either path); whether the filtered list returns every status code;
  whether `offset` works with `clientId`; whether uCRM caps a page below 100; whether the singular `status[]=` filter
  is honoured. **INFERRED**: the per-client path takes only POST (the fix does not care; Q10).

### 1.2 Why a 405 reads as "no services"

**READ** `lib/CrmApiClient.php`: a cURL error returns null (`:486`); `if ($code >= 400) { ... return null; }`
(`:488`); a 2xx that is not JSON, or is a JSON scalar, returns `['raw' => $raw]` (`:489`). Nothing throws and
nothing is logged. So `?? []` turns every null (a cURL error or an HTTP code of 400 or more) into an empty list, and
no `try/catch` around a read ever sees one. A non-JSON or scalar 2xx is not null: it reaches the caller as
`['raw' => …]` (§1.4 S11, S17). `lastError` is set on every null return and never cleared on success.

### 1.3 The nineteen sites (where, and who reaches them)

The per-client path is GET at 19 call sites in 11 files, all outside `tests/`. **MEASURED** this revision with the
§6.4 pattern over the installed tree's `*.php` and `*.js` files outside `tests/`: 25 lines in 11 files (no `.js`
file matches). They are:
- the 19 call sites;
- the hyphenated probe `clients-services?clientId=` (`api_crm_misc.php:2041`, row S16's neighbour), a different path
  whose answer is NOT MEASURED;
- three lines of text that name the old path: the class comment (`DishNetTools.php:8`), a comment
  (`api_crm_misc.php:243`) and the dry-run's step text (`:1550`);
- two lines of code, not text: the deep-inspect conclusion's lookups of `$result['api_paths']` by the old path
  (`api_crm_misc.php:2108-2109`), which S16 rewrites.

Over every file outside `tests/` the same pattern finds 27 lines in 13 files (**MEASURED**). The two more are plugin
documents: `docs/100-ucrm-domain-b-identity-census.md:234`, a false positive (a table line naming two paths), and
`docs/UGANDA-STARLINK-KIT-LINKAGE-MAP.md:134`, which describes the sibling Data Report plugin's read (not in this
tree). The zip carries `docs/` (**READ** `build-zip.sh:35`), so the scan and the deploy's check cover `*.php` and
`*.js` only (§6.4). `strictServiceRows` (`DishNetTools.php:220`) is not a call site. Staff API handlers get `$crm`
from `public.php:948` (**READ**).

| # | Site (file:line) | Reached by (READ) | Gate (READ) |
|---|---|---|---|
| S1 | `lib/DishNetTools.php:163` | worker sales `:637`, support `:656` (Part U off); `ai_tools.php:119` | both |
| S2 | `lib/DishNetTools.php:195` | Part U `:637`, `:656`; Part E `:2962` | Uganda; both switches |
| S3 | `lib/WinBack.php:100` | daily `customer_reminders` run, Part V | Uganda; Part V switch |
| S4 | `includes/post/post_kyc.php:359` | admin "Cancel / Return" of an application | both; admin |
| S5 | `cron_maintenance.php:1240` | the 02:00 win-back | South Sudan only (`:1207`) |
| S6 | `lib/WaAutoReplyService.php:759` | accounts balance reply `:545`; model tools | both; its own url, key |
| S7 | `lib/UcrmCustomerDataGateway.php:243` | shadow compare, worker `:878` | both; `ai_shadow_compare` |
| S8 | `includes/api/api_whatsapp.php:130` | `wa_crm_raw_debug`, typed URL only | both; admin (`:119`) |
| S9 | `includes/api/api_whatsapp.php:390` | `wa_crm_client_info`: Inbox header, support app bar | both; Inbox roles |
| S10 | `includes/api/api_whatsapp.php:990` | `wa_customer_360`: support app sheet | both; Inbox roles |
| S11 | `includes/api/api_scheduling.php:301` | `scheduling_job_detail` | both |
| S12 | `includes/api/api_install_auth.php:83` | `install_auth_prefill` | Uganda; `install_auth_enabled` |
| S13 | `includes/api/api_retailer.php:602` | `customer_invoices`: Service Status Check tab | both; signed in (`:87`) |
| S14 | `includes/api/api_retailer.php:624` | `customer_360`: Customer 360 tab | both; signed in (`:87`) |
| S15 | `includes/api/api_crm_misc.php:3521` | `sl_payment_restore_audit`: Stuck Payments panel | both; admin |
| S16 | `includes/api/api_crm_misc.php:2040` | `crm_deep_inspect`, typed URL only | both; admin |
| S17 | `includes/api/api_crm_misc.php:1780` | `crm_client_inspect`, typed URL only | both; admin |
| S18 | `includes/api/api_crm_misc.php:1617` | `splynx_invoice_dryrun`, typed URL only | both; admin |
| S19 | `includes/api/api_crm_misc.php:2220` | `fiber_invoice_arch`, typed URL only | both; admin |

`:87` in S13 and S14 is the sign-in gate in `includes/api_handlers.php` (**READ**).

Switches on the server: Part U and Part E are off (**READ** in the records, §1.1; N-SU1 reported both off, UNVERIFIED
here). **NOT MEASURED**: Part V's switch (`winback_ended_enabled`), the shadow (`ai_shadow_compare`), install
authorisation (`install_auth_enabled`), whether `ai_tools_token` is set, and whether S6's own client is built
(`WaAutoReplyService.php:696-698`). Part V is off by default (**READ** `WinBack.php:48-51`). N-SP5 reads the
unmeasured ones.

### 1.4 What people see today on Uganda, and what write is skipped

Every "seen" cell is **INFERRED** from the MEASURED 405 and the READ chain. Nobody has looked at a screen.

| # | Seen today on Uganda | Write skipped (READ) |
|---|---|---|
| S1 | Sales: every identified, unambiguous client, payers too: "sign-up in progress". Support: no services. | none |
| S2 | Not called (both switches off, §1.1). If on: Part E fails open; Part U `unknown`. | E's claim, send |
| S3 | Not called if off (default). If on: every client "could not be read"; no win-back ever goes. | WB claims, send |
| S4 | Admin told "CRM services ended." or "CRM services suspended." False: uCRM is unchanged (§1.5). | both PATCHes |
| S5 | Not reached on Uganda. South Sudan: not measured. | — |
| S6 | Likely never reached (INFERRED; settings NOT MEASURED). If reached: no Services line; tools "not found". | none |
| S7 | If the shadow is on: two 405s per identified support turn; the shadow log says "absent". | none |
| S8 | "services: 0 found" for every client. The tool hides the very 405 it exists to find. | none |
| S9 | No plan in the Inbox header or the support app bar, and no word that the read failed. | none |
| S10 | The support app's Customer 360 says "No services" for every client. | none |
| S11 | JSON `services: []`. No in-repo screen renders it. | none |
| S12 | If on (default off): Service never comes from uCRM; no note says so. | none |
| S13 | Service Status Check: "Services (0)" and "No active services found" for every client. | none |
| S14 | Customer 360 tab: "Services 0" and "No services" for every client. | none |
| S15 | Payers with no `sl_kits.json` entry silently left out; the panel may say all were restored. | Unblock offer |
| S16 | `has_ucrm_services` reads "YES" for every client: `'not array' > 0` is true in PHP 8. | none |
| S17 | `services: []` beside the client's real record. | none |
| S18 | `active_services: []`, so no invoice is proposed. | none |
| S19 | `services: []` beside a fixed text saying uCRM has no service records. | none |

- S1, **READ**: on sales the read runs only for a client who is identified, not ambiguous, and has a customer record
  (`AiReplyWorker.php:635`); on support, for any identified client (`:654`). `:646` sets `has_service` false;
  `DishNetAiBrain.php:245-256` gives the sign-up posture.
  - **MEASURED** (N-SU6): in the run's window no paying client wrote on sales (`docs/07:18159-18160`), so the payer
    case was not observed; it is INFERRED.
  - With the read fixed and Part U on, support's service lines would show for 20 chats that show none today. With
    today's read, Part U on would tell 15 sales chats (14 leads, 1 former customer) they are an existing customer
    (`docs/07:18156-18159`).
- S4, **READ**: "Suspend only" sends `status 2` (`:366`), which is ended (`api_crm_misc.php:2290-2291`; N-V2), to
  each service at status 1 (`:365`). "End service" sends `status 5` and `activeTo` today (`:364`) to every service
  not already at 5 (`:363`), ended code-2 services included (INFERRED: their end date is rewritten). The flash at
  `:369` is unconditional. Only the 405 stops these writes today, on Uganda. Past cancellations: §3, S4, and N-SP6.
- S11, S17: a 2xx that is not JSON throws `TypeError` today (`api_scheduling.php:303`; `api_crm_misc.php:1782`,
  `:1795`). **MEASURED** in scratch on PHP 8.3.6: the same `$s['id']` on a string throws. Production's PHP 8.1.34
  (root `docs/58:664`, E-1) is INFERRED to do the same; it was not run.
- S12, **READ** `api_install_auth.php:83-113`: the quotation's service wins when it names one (`:111`), else uCRM's
  (`:83-87`, never today), else the KYC offer (`:108`), else the default (`:113`). (`:105` is the equipment's title.)
- S16: executed in scratch on PHP 8.3.6; production's PHP 8.1.34 (root `docs/58:664`, E-1) has the same rule
  (INFERRED).

### 1.5 F-109-S2: a forged KYC cancel (pre-existing; READ, never exercised)

Found while mapping S4. This fix did not cause it, but it changes what this fix may do.

**Already recorded by the project** (**READ**), and the reason it built an own-page check:
- The form token is one value per day for everyone. `csrfToken()` is an HMAC of the date and a secret, with no
  session (`public.php:90-96`). `csrfCheck()` accepts today's and yesterday's (`:102-114`, `:108-111`).
- It is printed on the PUBLIC sign-in page: `csrfField()` inside the `do_login` form (`public.php:2074-2075`, on
  `page=login`, `:1965`). uCRM serves `public.php` without authentication (a comment, `post_handlers.php:75-76`).
- The staff session cookie is `SameSite=None`, `Secure`, `HttpOnly` (`public.php:53-63`), set so uCRM's iframe can
  post.
- The project's own notes say so: `BankGate.php:120-121` (the token "is printed on the login page"; the cookie is
  `SameSite=None`), `post_sync.php:701-703` (the global gate's skip fields; the token "the same for everyone all
  day"), `NoAiGuard.php:9-12` ("another site can fetch it and send it"). So the Bank, Offers and sync handlers check
  for themselves: `csrfCheck()`'s answer AND not `CustomerSession::crossSite()` AND `BankGate::fromOwnPage('POST')`
  (`post_bank.php:46`; `post_offers.php:56`; `post_sync.php:740`, `:910`, `:1016`, `:1123`).

**What is new** (**READ**): `kyc_admin_delete` (`post_kyc.php:280-282`) and `kyc_admin_edit` (`:212-214`) lack that
own-page check. Each calls `csrfCheck()` and drops its answer; `csrfCheck()` returns false on a bad token and never
stops the request (`public.php:102-114`). Their only other guard is `requireAdmin`, which serves the session's
cached record (`RetailerAuth.php:145-149`, `:190-198`).

Two routes past the global gate (`post_handlers.php:100-116`), which runs before `post_kyc.php` is required (`:122`):
- **Route 1, the day's token** (**INFERRED**). Another site's server fetches today's token from the public sign-in
  page. A page on that site can make a signed-in admin's browser post `action=kyc_admin_delete` with it. The global
  gate passes it, and the cancel runs. No skip field is needed.
- **Route 2, a skip field** (**INFERRED**). The gate is skipped when the POST carries a `cb_action` other than `''`
  (`:102`, `:110`), or a non-empty `sc_action`, `adv_action`, `exp_action`, `st_action`, `hq_action`, `inv_action`,
  `fc_action`, `fq_action` or `_wai_action` (`:104-108`). A forged post with one of these needs no token at all.
  **READ**: nothing required before `kyc_admin_delete` reads those fields (`post_auth.php`; `post_kyc.php:1-279`).
- The gate also exempts four actions by name (`:109`). Two are this design's concern (below); the other two are
  `do_login`, the sign-in, and `create_agent`, whose handler uses the token's answer (`post_auth.php:10`).
- Either route also needs (**INFERRED**, not exercised): an `app_id`, a small integer, likely guessable; an admin
  signed in, in that browser; and that browser sending the `SameSite=None` cookie with another site's top-level
  POST. The browser's behaviour and uCRM's proxy in front of the plugin are NOT MEASURED. No request was built or
  sent.

What the cancel then writes (**READ**):
- the application marked cancelled (`post_kyc.php:303-314`); a stock-return record when `equipment_status` is
  returned or pending (`:317-326`); with a refund amount, an approved cash-book refund out (`:328-352`); the admin
  WhatsApp and the activity log (`:373-382`).
- Today, on Uganda, step 4's read fails (§1.4 S4), so uCRM is not changed. Once the services read works, with the
  PATCH armed, the same forged post would PATCH the client's services in uCRM (`:360-367`): "End service" every
  service not already at 5, ended code-2 ones included, to 5 with `activeTo` today; "Suspend only" every service at
  1, to 2 (ended). INFERRED: the end date of a service already ended would be rewritten.
- **South Sudan.** S4 has no tenant gate (§4), and South Sudan's per-client path is NOT MEASURED (§1.1). If it
  answers there, this PATCH is armed there TODAY, independent of this fix (§4).

`kyc_admin_edit` (`post_kyc.php:212-277`) has the same gap (**READ**). It writes the application's fields, mobile,
email and status among them (`:222-223`), and, when the name changes, PATCHes the client's name in uCRM
(`:256-265`). INFERRED: either route reaches it. It is recorded with F-109-S2.

**The same class, outside this fix** (**MEASURED** this revision: `grep -rnP --include='*.php' 'csrfCheck\(\)\s*;'`
over the installed tree outside `tests/` gives 20 lines in 8 files, each a bare `csrfCheck();` or
`if (function_exists('csrfCheck')) csrfCheck();`). Besides the two KYC lines, 18 lines in 7 files:
- `includes/post/post_sync.php:43`, `:118`, `:201`, `:313`, `:375`, `:507`, `:524`, `:540`;
- `tabs/admin/settings.php:40`, `:168`, `:192`, `:213`;
- `tabs/admin/dpo_payments.php:38`, `:86`; `tabs/admin/kit_intake.php:48`; `tabs/admin/efris.php:32`;
  `tabs/engage/wa_ai_setup.php:50`; `tabs/accounts/opening_balances.php:27`.

Two of the gate's named exemptions have handlers that check no token (**READ**): `cashbook_set_rate`
(`post_handlers.php:109`; `post_cashbook.php:703-712`: `requireLogin`, admin or accountant, then it sets the
exchange rate) and `kyc_reupload_docs` (`:109`; `post_kyc.php:130-132`: `requireLogin` only).

What else gates each of these twenty (how a tab is reached, what it writes) was not read. None is claimed
exploitable. They belong to a separate design.

**Consequence for this fix:** the disarm of §3 S4 (Q2) is REQUIRED, not optional. The PATCH may be re-armed only
when the cancel handler:
- uses `post_bank.php:46`'s own-page check: `csrfCheck()`'s answer AND not `CustomerSession::crossSite()` AND
  `BankGate::fromOwnPage('POST')` (**READ** `CustomerSession.php:99-111`, `BankGate.php:124-134`);
- re-reads the admin fresh, as `post_sync.php:698-700` describes (`requireAdmin` reads the session's cached record,
  which can be stale); and
- PATCHes live services only, codes 1 and 3 (Q2): today "End service" also rewrites ended ones.

Even then, the own-page check trusts the whole uCRM origin, not only this plugin (§8).

## 2. The one shared read

### 2.1 Name and place

`UcrmClientServices::read($crm, int $clientId): UcrmServicesResult`, a static method of a new final class in
`lib/UcrmClientServices.php`. The same file holds the small result class and its exception. No dependencies. Why:

- Every site already holds a uCRM client. The read needs only its `get()`, and `getLastError()` when present. One
  `require_once` brings it into the worker, the post and API handlers, the cron and WinBack.
- Not an instance method on `CrmApiClient`. The read-only check refuses to run when `CrmApiClient` has a public
  instance method its GET-only subclasses do not override (**READ** `standing-readings.php:319-324`); statics are
  exempt (`:321`). Some test fakes are duck-typed, with `get()` only (**READ** `VB_winback.php:39-43`).
- Not on `DishNetTools` (734 lines, needs a store and config): staff endpoints would load all of it for one static.
- `DishNetTools::strictServiceRows()` is **kept**, as a public wrapper that delegates to the new rule. The plugin's
  SAFETY.md RULE 1 forbids deleting or renaming an existing function, and asks that an old signature keep working
  with default parameters (**READ** `SAFETY.md:17-24`). Its two callers (`DishNetTools.php:195`, `WinBack.php:100`)
  move to the new read; after that nothing in the plugin calls it. **MEASURED** grep today: those two lines and the
  weakened copy `mutants_VB.php:24-25` are its only users.

  ```php
  /** Kept by SAFETY.md RULE 1. A services answer cannot be judged without its client: with no client id it refuses. */
  public static function strictServiceRows($answer, int $clientId = 0): ?array
  {
      if ($clientId <= 0) return null;
      $r = \UcrmClientServices::check($answer, $clientId);
      return $r->ok() ? $r->rows() : null;
  }
  ```

  Called the old way, with no client id, it answers null for every answer, `[]` included. That is the new rule's
  meaning: a rule applied without a client id must not pass anything. The SAFETY.md entry records why (§6.5).
- PHP 7.4 compatible: the plugin's SAFETY.md RULE 5, "PHP 7.4 ONLY", binds every file (**READ** `SAFETY.md:46-57`:
  no `match`, no enums, no `readonly`, no named arguments). No constructor promotion either (PHP 8.0 syntax).

### 2.2 The request

One GET: `clients/services?clientId=N&limit=100`. It is the plugin's own (**READ** `CustomerAccountService.php:321`,
`tools/assign_kit.php:141`), and the one measured on 31 Dec (N-SU6). No status filter: callers filter locally. Only
`statuses[]=` is measured honoured (N-V2, `statuses[]=2`). The singular `status[]=`, used at
`lib/InvoiceReminders.php:142` and `cron_maintenance.php:663`, `:953`, is NOT MEASURED (N-SP4 compares the two).

### 2.3 The rule and the result

```php
final class UcrmClientServices
{
    const LIMIT = 100;

    /** One GET, then check(). Never throws; every failure is a refusal with a fixed reason. */
    public static function read($crm, int $clientId): UcrmServicesResult { /* below */ }

    /** Pure: the rule alone. */
    public static function check($a, int $clientId): UcrmServicesResult
    {
        if ($clientId <= 0) return UcrmServicesResult::refused('no client');   // added in step 1 (§6.6)
        if (!is_array($a)) return UcrmServicesResult::refused('not a list');
        if (count($a) === 1 && array_key_exists('raw', $a) && !is_array($a['raw']))
            return UcrmServicesResult::refused('not JSON');
        if ($a !== [] && array_keys($a) !== range(0, count($a) - 1)) return UcrmServicesResult::refused('not a list');
        if (count($a) >= self::LIMIT) return UcrmServicesResult::refused('full page');
        foreach ($a as $r) {
            if (!is_array($r)) return UcrmServicesResult::refused('a row that is not a record');
            if (!is_int($r['clientId'] ?? null)) return UcrmServicesResult::refused('a row with no integer clientId');
            if ($r['clientId'] !== $clientId) return UcrmServicesResult::refused('a row for another client');
            if (!is_int($r['id'] ?? null)) return UcrmServicesResult::refused('a row with no integer id');
            if (!is_int($r['status'] ?? null)) return UcrmServicesResult::refused('a row with no integer status');
        }
        return UcrmServicesResult::read($a);
    }
}

final class UcrmServicesResult implements \IteratorAggregate, \Countable, \JsonSerializable
{
    /** @var bool */ private $ok;          // true only when every row passed check()
    /** @var string */ private $why;       // '' when ok; otherwise a fixed reason, never uCRM's text
    /** @var array|null */ private $rows;
    private function __construct(bool $ok, string $why, ?array $rows) { /* sets the three */ }
    /** Factories for check() alone; the source scan forbids them outside this file (§6.4). */
    public static function read(array $rows): self { return new self(true, '', $rows); }
    public static function refused(string $why): self { return new self(false, $why, null); }
    public function ok(): bool { return $this->ok; }
    public function why(): string { return $this->why; }
    public function rows(): array { /* throws UcrmServicesNotRead when not ok; else the rows */ }
    public function getIterator(): \Traversable { /* always throws: iterate rows(), after testing ok() */ }
    public function count(): int { /* always throws: count rows(), after testing ok() */ }
    #[\ReturnTypeWillChange]
    public function jsonSerialize() { /* always throws: send rows() or null, never the result */ }
}

final class UcrmServicesNotRead extends \RuntimeException {}
```

PHP has no package scope, so the two factories must be public for `check()` to call them. The constructor is
private, and the scan keeps the factories inside `lib/UcrmClientServices.php`. `ok` and `why` are private and read
through `ok()` and `why()`: PHP 7.4 has no `readonly` (SAFETY.md RULE 5), and a public field could be set to `true`
on a refusal. Writing a field from outside is an `Error`; reading or testing one, by any name (`??`, `isset`,
`empty`), throws a `LogicException` from `__get` and `__isset`. Without them `->rows ?? []` gave `[]` and
`->ok ?? true` gave `true` for a refusal, silently (**MEASURED** by the step-1 review; the build's case B09).

**Step 1 adds a first line to `check()`**: a client id of 0 or less is `no client`, as in `read()`. Under the sketch
above without it, `check([], 0)` was ok and `check(<own rows>, 0)` was `a row for another client`; a rule applied
without a client id must pass nothing (§2.1). The readings script's copy carries it.

A caller reaches `rows()` in one of two forms only (§6.4): on one line, `$r->ok() ? $r->rows() : <fallback>`
(form A); or inside a block opened by `if ($r->ok()) {` (form B):

```php
$r = UcrmClientServices::read($crm, $clientId);
if ($r->ok()) {
    foreach ($r->rows() as $s) { /* ... */ }
} else {
    /* the site's refusal branch, with $r->why() */
}
```

An early return on `!$r->ok()`, with `rows()` further down, is not used: a line scan cannot tell it from a forgotten
test.

`read()` first refuses, with no GET:
- a client id of 0 or less: `no client`;
- a missing client, one with no `get()`, or one whose `isConfigured()` exists and answers false: `no uCRM client`.
  Why: `CrmApiClient::fromUcrm` returns `new self('', '')` when nothing is configured (**READ**
  `CrmApiClient.php:82`, `isConfigured()` at `:334`). Its `get()` would then send to a bare path and fail as a cURL
  error, which would read `no connection` (INFERRED). Duck-typed fakes with no `isConfigured()` are read as today.

It catches a throwable as `threw <class>`. On a null answer it names the failure from `getLastError()`: `HTTP <code>`,
or `no connection` when `curl_error` is set, or `failed` when neither exists. `lastError` is set on every null return
(**READ** `:486`, `:488`), so it is this request's own. The reason never holds the body, `lastError['response']` or
the cURL message.

The `clientId` rule is N-SU6's (**READ** `standing-readings.php:295-296`). The `id` and `status` rule is
`strictServiceRows`' (**READ** `DishNetTools.php:222-224`). A row with no `clientId` is refused, never taken as the
asked client's: the pattern at **READ** `CustomerAccountService.php:328` must not be copied.

### 2.4 A full page is refused (Q8)

Chosen: refusal, reason `full page`, not an offset loop. Why:

- `offset` with `clientId` is NOT MEASURED. A loop on it can repeat page one or skip rows silently; WinBack needed
  a repeated-first-page guard for the same reason (**READ** `WinBack.php:65`).
- **MEASURED**: no client was near a full page. Refusing a real 100-service client is loud and safe.
- One request keeps Part E inside its 5 s budget (**MEASURED** slowest answer 1.0 s).
- `>=`, not `>`: a page of exactly 100 may be cut, as N-SU6 already notes (**READ** `:299`).
- **Assumption, stated:** uCRM honours `limit=100` and has no smaller server cap. NOT MEASURED. If it caps a page
  lower, a cut answer passes as complete. N-SP4 flags any sampled client whose full-list count exceeds its filtered
  count as "cut".

### 2.5 A refusal cannot be read as "no services"

Why a plain `null` for the rows is not enough, **MEASURED** in scratch (PHP 8.3.6): a `foreach` over null is only an
`E_WARNING`; it runs 0 times and throws nothing. `empty(null)` is true. **READ**: `tests/run.sh` checks only each
test's exit status (`php "$t" || fail=1`), and `QfCtx::run` catches only `Throwable`
(`tests/quote_followup/_lib.php:65-74`). So a null read as "no services" would pass the suite. Hence:

- `rows()` **throws** `UcrmServicesNotRead` when `ok()` is false. A caller that forgets `ok()` fails loudly, never
  silently (MEASURED in scratch, `v2/rule2.php`, and again with private fields, `v4/result4.php`).
- A field read or tested from outside (`->rows ?? []`, `->ok ?? true`, `isset`, `empty`) throws a `LogicException`
  (the build's B09). `get_object_vars()` from outside gives `[]` and cannot be made to throw (B10): only the scan
  (§6.4) can refuse it.
- A `foreach` over the result object itself throws (`getIterator`). Without that, a `foreach` from outside walks
  only visible fields; all three are private, so it would run 0 times, silently (**MEASURED** in scratch,
  `v4/result4.php`, a class with private fields and no interfaces).
- `(array)` on the result still exposes `ok`, `why` and the rows, under mangled keys (MEASURED in scratch,
  `v4/result4.php`: three keys). The source scan forbids it.
- A result put into a response would be sent, not refused. **MEASURED** in scratch (PHP 8.3.6), with classes that
  lack `JsonSerializable`: `json_encode(['services' => $r])` gives `{"services":{"ok":false,"why":"HTTP 405"}}` when
  `ok` and `why` are public (`v3/result3.php`, class `Plain`), and `{"services":{}}` when all three are private
  (`v4/result4.php`). Either way a screen's JS would read `svcs.length` as undefined and say "No active services
  found" (INFERRED). Hence `jsonSerialize()` always throws: **MEASURED** in scratch, it throws for a refusal and
  for a read alike. The `#[\ReturnTypeWillChange]` line keeps PHP 8.1+ quiet: **MEASURED** on 8.3.6, without it
  the class declaration raises a Deprecated notice, and with it none. On PHP 7.4 the line is a comment (INFERRED).
- `count()` on the result: without `Countable` it is a `TypeError` on PHP 8.3.6 (**MEASURED** in scratch). On PHP 7.4
  it would warn and return 1, which reads as "one service" (INFERRED, not run). Hence `count()` always throws:
  **MEASURED** in scratch.
- `empty($r)` is false for every result, refusal or not (**MEASURED** in scratch). The scan forbids it.
- Every new site test installs an error handler that turns `E_WARNING` and `E_NOTICE` into a failure. With it, a
  `foreach` over null throws (MEASURED in scratch).
- The primary guard against the old path is at run time: every fake records each path asked, and every site test
  asserts that no per-client or hyphenated path was asked (§6.2, §6.3). The source scan is a backstop (§6.4).
- Known limit: JSON `{}` and `[]` both decode to `[]`, and `get()` cannot tell them apart (**READ** `:487-489`).
- Known limit, harmless: a JSON object whose keys are `"0"` … `"n"` decodes to a PHP list and passes the list check
  (**MEASURED** in scratch, `verify/v1.php` and `v3/rule3.php`). Its rows must still carry the asked integer
  `clientId`, so no other client's row can pass.

### 2.6 Strict and lenient forms

One row rule for everyone. Callers differ only in what they do with a refusal:

- **Strict** (decides or writes): S1–S5, S15 and a `tools/assign_kit.php` run with `--service`. A refusal stops the
  decision or the write.
- **Shown to staff**: S8–S14, S16–S19 and an `assign_kit` run without `--service`. A refusal is shown as "could not
  be read", never as zero or "none".
- **Lenient** (array contract kept): S6 and S7, the duck-typed pair that must stay identical (**READ**
  `UcrmCustomerDataGateway.php:214-218`); `InvoiceReminders` and `CustomerAccountService` (§3.1). A refusal gives
  `[]` or today's fallback, written out as `$r->ok() ? $r->rows() : []` (form A, §6.4). The `clientId` rule still
  applies, so another client's plan name can never reach a reply or a reminder.

`getCustomerServices($id)` becomes `liveServices($id, false)`: one implementation, two names, no leniency left.

After that, `AiReplyWorker.php:637` and `:656` (`$usOn ? liveServices($clientId, false) :
getCustomerServices($clientId)`) have two identical branches (**READ**). They are **left byte for byte**:
simplifying them changes no behaviour and would change two more worker lines inside the release boundary. MUS3, the copy
anchored on `:636-637` (**READ** `mutants_US.php:17-20`), is retired (§6.2). A reader of those lines sees two names
for one read; the comment at `:636` stays true.

### 2.7 No cache

Not cached, per request or per run. The worker keeps one `DishNetTools` for its life (**READ**
`AiReplyWorker.php:70`), so a cache would show a service activated mid-chat as absent. Each site reads once per
request, turn, client or cancellation, at about 1 s (**MEASURED**). Part E's own second read, when buildContext's
rows are not well-formed (**READ** `AiReplyWorker.php:2961-2962`), needs Part E on, and is left as it is.

### 2.8 Logging on a refusal

The read logs nothing. Each caller writes one line with the fixed reason and no client data:

- Worker: `conv N: services not read (<why>) — <consequence>`. Today a failure logs nothing.
- WinBack and the South Sudan cron: their "could not be read" line, with `(<why>)`; they name the uCRM id only.
- Post and API handlers: the reason goes back to the signed-in staff member as `services_why`; no server log.

## 3. Site by site

Every site sends the one GET of §2.2, and never `clients/{id}/services`. Every site reaches `rows()` by one of the
two forms of §6.4, never by an early return.

- **S1** `getCustomerServices`: delegates to `liveServices($id, false)`. A refusal returns
  `err('Service lookup gave no well-formed answer: <why>')` and logs.
  - Sales, on a refusal: `has_service` is left out, so the posture is service mode, "THIS IS AN EXISTING DISHNET
    CUSTOMER" (**READ** `DishNetAiBrain.php:264`), as the code intends (`AiReplyWorker.php:633-634`). **This is the
    mechanism of the measured harm** (N-SU6: 15 sales chats, 14 leads, 1 former customer). The fix makes it rare;
    it does not remove it. Q3 asks whether uCRM's own lead flag should keep the sign-up posture on a refusal.
  - Support: no services block on a refusal, as today on any failure.
  - **Part E depends on S1 for a send.** With Part U off, Part E decides from buildContext's rows whenever they are
    well-formed and non-empty (**READ** `AiReplyWorker.php:2961`). It then claims (`:2995`), sends the fixed reply
    (`:3008`), stores it (`:3044`), marks (`:3054`) and alerts staff (`:3055`). So the `clientId` rule at S1 is
    load-bearing for a send, and must land before Part E is switched on. Today `DishNetTools.php:167` casts the id
    before `ExistingCustomer::wellFormed` (`ExistingCustomer.php:133-140`) checks `is_int`; the new rule makes that
    moot, because it refuses a string id first.
  - `ai_tools` answers 502, not 200 with `[]` (**READ** `ai_tools.php:158`). The class comment at
    `DishNetTools.php:7-8`, which names the old path, is corrected.
- **S2** `liveServices`: the same read on its clone `$c` (3 s / 5 s for Part E). Unchanged on a refusal: Part E logs
  "could not read services" and fails open, with no claim, send or alert; Part U's standing is `unknown`.
- **S3** WinBack: `$own = UcrmClientServices::read($this->crm, $clientId)`, then
  `$ownRows = $own->ok() ? $own->rows() : null;` (form A). On null, today's branch (`:101-104`): counted unread,
  logged with `$own->why()`, `continue`. No `dedupMark` for this client or any other, no send. The claims at
  `:137-141` then see only this client's rows, so another client's ended service can never be claimed.
- **S4** KYC cancel, step 4 (`post_kyc.php:354-371`). The path change alone would arm both PATCHes, so, in the same
  change:
  - the read in form B (§6.4): `if ($r->ok()) { … }`, the refusal in its `else`. On a refusal send no PATCH. The
    flash, the admin WhatsApp (`:377-378`) and `logActivity` (`:381-382`) say "CRM services NOT changed: they could
    not be read (<why>). Change them in uCRM by hand.";
  - **disarm the PATCH loop. This is REQUIRED, not optional** (F-109-S2, §1.5): with the read working and the PATCH
    armed, a forged cancel could end or suspend a client's services in uCRM. The admin is told "N service(s) read;
    none changed — change them in uCRM by hand";
  - re-arm only when the cancel handler uses `post_bank.php:46`'s own-page check and re-reads the admin fresh
    (§1.5), a PATCH touches live codes 1 and 3 only, and the owner has decided the codes and the scope (Q2). Then
    report "M of N changed" from `patch()`. Never "CRM services ended." unless a PATCH happened;
  - the form must stop promising a change. Today "CRM service action" offers "End service" (checked by default),
    "Suspend only" and "No action" (**READ** `tabs/sales/applications.php:613-624`, the default at `:617`). While
    disarmed, the three choices stay, because the choice is recorded on the application and in the WhatsApp and log;
    the heading reads "What should happen in uCRM (recorded only)", and a fixed line under it says "uCRM is not
    changed from here. Change the services in uCRM by hand.";
  - **past cancellations.** `kyc_admin_delete` is guarded by `requireAdmin` only: it calls `csrfCheck()` and drops its
    answer (`:280-282`; F-109-S2, §1.5). It marks the application cancelled, with `status 'cancelled'`,
    `crm_action`, `deleted_at` and the `crm_client_id` already on it (`:303-314`). Then step 4 GETs the per-client
    path, `?? []` turns the 405 into no rows, no PATCH runs, and the flash still says "CRM services ended." or "CRM
    services suspended." (`:369`). **So every cancellation with
    `crm_action` `end_service` or `suspend_only` since the 405 began changed nothing in uCRM** (READ chain + the
    MEASURED 405). Those clients' services may still be live and invoiced. When the 405 began is NOT MEASURED.
    N-SP6 lists them, for the owner alone (§7.1). Because "End service" is the default, most of them will carry
    `end_service` (INFERRED).
- **S5** South Sudan cron win-back: `$r = UcrmClientServices::read($crm, $clientId)`, then
  `$otherServices = $r->ok() ? $r->rows() : null;` (form A). On null, log and `continue`: write nothing to
  `winback_log.json`, neither `skip_active` nor a send time, and send nothing. On success keep today's rule. The
  `skip_active` write (`:1249`) also depends on the read: without the `clientId` rule, another client's live service
  would skip this client for good. Code 3 on South Sudan: §4.
- **S6, S7** the gateway pair: `$r = UcrmClientServices::read(...); return $r->ok() ? $r->rows() : [];`, both in
  one commit, identically. `WaAutoReplyService` gains a `require_once`.
- **S8** raw debug: on a refusal record "services NOT READ: <why>", never a count; rows only on success.
- **S9** Inbox header: add `services_state` (`known` or `unknown`). `tabs/engage/wa_inbox.php:369` and
  `pwa/support.html:779` show a grey "services not available" when `unknown`.
- **S10** support Customer 360: on a refusal `services: null` and `services_state: 'unknown'`. `support.html`
  renders "Services not available" before `:1108`, never "No services".
- **S11** job detail: `services` stays a list (an out-of-repo mobile client may iterate it). Add
  `services_read: 'ok' | 'unreadable' | 'no_client'`. The read refuses a non-JSON 2xx before the map at `:302-308`,
  so the `TypeError` of §1.4 goes.
- **S12** install prefill: add `services_read: 'found' | 'none' | 'unreadable'`, and in `scheduling.php`, beside
  the quotation note, "The customer's services could not be read from uCRM: check the service."
- **S13** Service Status Check: `services: null` and `services_read` on a refusal. **The JS change is mandatory:**
  `tabs/support/service_status.php:31` (`var svcs = d.data.services || [];`) turns null into `[]`, so with the JS
  unchanged the screen still says "No active services found". `:31` keeps null; `:41-42` show "Services could not
  be read from uCRM".
- **S14** Customer 360 tab: `services: null`, `summary.active_svcs: null`, `services_read: 'unreadable'`. In
  `customer_lookup.php`, `:309` keeps null, `:350` shows "—", and `:357-358` say "could not be read".
- **S15** Stuck Payments: form B, `if ($r->ok()) { foreach ($r->rows() …) } else { … }`. The `else` adds the client
  to `unchecked`, and the loop goes on to the next client. Return `unchecked_clients`.
  `tabs/admin/starlink_pauses.php:1253-1258` show an amber "N paying customer(s) could not be checked", never
  "all restored".
  The `clientId` rule matters most here: without it another client's KIT would be listed under a payer, with an
  Unblock button.
- **S16** deep inspect: one entry, the shared read. The conclusion is "YES" for rows, "NO" for a strict `[]`, and
  "NOT READ (<why>)" otherwise. `count` is a number or null, never a string. The hyphen probe is dropped (Q9).
- **S17–S19** diagnostics: `services: null` and `services_read: false`, with the reason, on a refusal. At S17 the
  read refuses a non-JSON 2xx before the map at `:1781-1796`. At S19 the client id comes uncast from an invoice row
  (`api_crm_misc.php:2167`, `:2212`), so it is cast `(int)` before the read: a null would raise a TypeError at the
  call, outside `read()`'s catch (**MEASURED** in scratch, PHP 8.3.6, `v6check/null_int.php`).
- PHP and JS ship together at S9, S10, S13, S14 and S15, or the screens keep saying "No services".

Status labels on staff screens. Rows will appear where none did, so wrong labels surface at once (**READ**):
- `api_whatsapp.php:395` calls 2 "Suspended" and 3 "Ended"; `:135` and `:991` leave 3 unlabelled;
- `service_status.php:44` shows 3 as "Active"; `customer_lookup.php:358` shows 3 as "Other";
- `tabs/support/scheduling.php:330` (`SVC_STATUS`, the S11/S12 screen) has 1 Active, 2 Ended, 3 Suspended, and
  4 "Prepared", 5 "Quoted";
- `tools/assign_kit.php:181-182` (the services it lists when no `--service` is given, §3.1) calls 1 "active",
  2 "postponed", 3 and 4 "suspended", 5 "ended", any other code "status N", and a missing one "status ?". So staff
  choosing a service see an ended service as "postponed".

Proposed (Q6): 1 Active, 2 Ended, 3 Suspended, and every other code "code N". Code 2 = ended is **MEASURED** (N-V2,
N-E1). Code 3 = suspended is the code's own reading (**READ** `ExistingCustomer.php:25-26`), and is **unobserved on
Uganda**: N-E1 saw only codes 1 and 2 (root `docs/81:4327-4330`, `:4393-4394`). The plugin's own tables disagree on
2, 4, 5 and 8 (**READ** `api_crm_misc.php:2289-2291`; `CustomerAccountService.php:329-332`; `api_scheduling.php:305`,
a comment; `scheduling.php:330`; `assign_kit.php:181-182`).

### 3.1 The reads already on the list path (Q4)

These already ask `clients/services?clientId=N`, without the `clientId` rule (**READ**). Recommended: all under the
same read and rule; South Sudan's two follow South Sudan's deployment (§4).

- `lib/InvoiceReminders.php:142` (Uganda). Today: a customer-facing reminder names `$svcs[0]['name']` (`:143`,
  `:150-163`), asked with the singular `status[]=1`. Under the rule: the shared read, the first row at status 1
  filtered locally; on a refusal, today's fallback name.
- `lib/CustomerAccountService.php:321-331`. Today: keeps a row with no `clientId` (`:328`), and drops another
  client's row while keeping the rest. It feeds the customer app (`api_customer_app.php:990-991`, `:1009-1010`).
  - The live read at `:321` runs only when the cache holds no row for this client (`:319`). So on a refusal there is
    nothing to fall back to: the services are `[]`, as today on any failure.
  - What that shows (**READ**): the customer app's account answer (`app_account`, `api_customer_app.php:982-997`)
    carries `services: []`. No plugin screen renders it: in the plugin, outside `tests/`, only `api_customer_app.php`
    names `app_account` (**MEASURED** grep). The work repository's `scripts/journey-audit.sh:423`, `:492` names it
    too, as an audit walk, not a screen. So the app's words are NOT READ. `tools/account_doctor.php` says "none —
    nothing will ever be invoiced" (`:172`), and the account's gaps say "No service on the account — nothing will
    ever be invoiced." (`CustomerAccountService.php:481-482`).
  - The change: an answer mixing own and foreign rows is refused whole, where today it keeps the own rows. With an
    empty cache that customer then gets `[]` (INFERRED from the code). The existing test cannot tell (§6.2).
- `cron_maintenance.php:663`, `:953` (South Sudan). Today: reminder text names `$services[0]['name']`, with
  `status[]=1`. Under the rule: as `InvoiceReminders`, when South Sudan takes the release.
- `tools/assign_kit.php:141`. Today: it reads only when uCRM is configured (`:140`); its ownership guard is skipped
  when the list is empty or the read failed (`if ($services !== [])`, `:154`); and `--commit` (`:56`) records kit
  ownership. Under the rule:
  - **with `--service`, it fails closed.** A refusal stops the run at the ownership check, exit non-zero, before
    any assignment is written. An empty list is refused, not skipped. An unconfigured uCRM is a refusal too (`no uCRM
    client`), where today the check is skipped;
  - **without `--service`, it proceeds as today.** It already allows an assignment with no service (`:168-185`). On a
    refusal it prints "Services could not be read from uCRM (<why>)" in place of the list or of "no service in
    uCRM", and lists none;
  - its status words (`:181-182`) follow Q6.

Filtering `InvoiceReminders` locally removes its dependence on the unmeasured `status[]=`. With an ignored filter it
could today name an ended service, or another client's (INFERRED).

## 4. South Sudan

- The same code serves both tenants. S1, S4, S6–S11 and S13–S19 have no tenant gate. S2, S3 and S12 are Uganda
  only. S5 is South Sudan only (**READ** `cron_maintenance.php:69`, `:1207`; `NotifyGate.php:54-58`).
- **READ**: South Sudan's code already GETs `clients/services?clientId=N&status[]=1` for its reminders
  (`cron_maintenance.php:663`, `:953`). Whether its uCRM answers, or applies either filter, is NOT MEASURED.
- What the fix would do there, by case (**INFERRED**; nothing is measured):
  - uCRM applies `clientId`: the same as Uganda.
  - uCRM ignores `clientId`, or lacks the path: every read is refused. Sales gives service mode, staff screens say
    "could not be read", and the 02:00 win-back sends nothing. Safe, but a change.
  - the per-client path works there today: the switch gains nothing and risks the case above.
- **Win-back and code 3.** South Sudan's win-back takes code 3, then 5, as "ended" (**READ**
  `cron_maintenance.php:1215-1218`). On Uganda code 3 is suspended (`ExistingCustomer::LIVE_STATUSES` `[1, 3]`). Left
  as it is (§8). Once S5's read works, it skips a client only when another service is at status 1 (`:1243`). So a
  client whose picked code-3 service is suspended, and who holds no other active service, is still sent a "we miss
  you" message. The fix does not widen this: today a failed read sends to everyone in the window (INFERRED).
- **F-109-S2 on South Sudan** (§1.5). S4 has no tenant gate, and South Sudan's per-client path is NOT MEASURED. If it
  answers there, the KYC PATCH is armed there TODAY, independent of this fix: a forged cancel could already end or
  suspend services there (INFERRED). The disarm (§3 S4, Q2) reaches South Sudan only with this release's
  deployment there (Q5).
- Recommended: tenant-neutral code, as F-AC1's `BalanceSign` was, and South Sudan takes the release only once its
  own reading reads CLEAN, as F-AC1 waits on N-AC18 (Q5). A per-tenant gate in code (a `NotifyGate` fix name) was
  considered and rejected: it keeps two paths at fifteen sites, with the old `?? []` collapse on South Sudan.
- The reading on South Sudan, read only, before deployment there: N-SP1 to N-SP7 (§7.1), N-SP6 included. N-SP2 there
  also compares the per-client rows with the filtered rows wherever the per-client path answers (same ids and
  statuses). N-SP6 there lists past cancellations as on Uganda; whether their PATCHes ran there depends on N-SP2.
  CLEAN needs a positive control: at least one client whose filtered answer holds a service. An empty answer for
  everyone proves neither the filter nor a service, and is INDETERMINATE.

## 5. Statuses

The fix removes no row that uCRM returns. It cannot restore a row uCRM leaves out. What each caller needs present:

| Caller | Codes it needs present | If a code is missing |
|---|---|---|
| Worker sales `has_service` (S1) | 1, 3 | a suspended-only payer is a "sign-up in progress" |
| Part U standing (S2) | all: 1, 3 existing; 2, 5 former; others | a former client becomes lead or registered |
| Part E (S1, S2) | 1, 3; known set 1, 2, 3 | a live client gets the assistant, not the fixed reply |
| WinBack "still a customer" (S3) | all but 2 and 5; and 2 for the claims | a suspended client is sent a win-back |
| South Sudan win-back (S5) | 1 | a live client is sent a win-back |
| KYC cancel (S4) | all | a service is not shown to the admin |
| Stuck Payments (S15) | any code naming a KIT | a paused payer is not listed (as today) |
| Invoice reminders (§3.1) | 1 | the reminder names no plan (fallback) |
| Staff screens, support block | all | a service is not shown |

- **MEASURED** (5 Dec, N-V2): the full list holds every ended service (code 2).
- **MEASURED** (2 Jan 2027, N-SP4 (b), §7.5): the full list, read to its end, holds 74 rows, at codes 1 (52) and 2 (22)
  only. Asked by code, uCRM answered an empty list at 0 and 3–8, with the filter not ignored, and HTTP 400 at 9. So no
  code-3 service can be observed today. That the asking form returns a row where one exists was last shown on 5 Dec
  (N-V2, `statuses[]=2`); the reader now shows it in the same run (below). **Corrected:** the 3 and 5 Dec N-E1 line
  ("none exists" at each other code 0–9) read an error as "none" (**READ** `scripts/part-e-readings.php:143-150`): at 9
  it was never measured.
- **MEASURED** (31 Dec, N-SU6), for the 33 clients only: integer `id`, integer `status` and the asked integer
  `clientId` on every row (§1.1). Standings `existing` and `former` were both judged. By the code (**READ**
  `CustomerStanding.php:55-66`), `existing` needs a row at 1 or 3, and `former` rows only at 2 or 5. So the filtered
  list returned live and ended codes (**INFERRED**). Which exact codes, and whether any code is left out, is NOT
  MEASURED.

**N-SP4**, the reading that would measure it, read only. The sample: the identified clients of the 100 most recent
chat numbers, drawn as N-SU6 draws them (a number of fewer than 9 digits is counted "too short to look up", not a
loss). Plus at most 3 clients drawn from the full list at each code it shows, and the first client uCRM gives when
asked by a code it does not show (§7.1 gives the limits).

1. (a) the filtered answer, `clientId=N&limit=100`.
2. (b) the full list, paged by `limit=500&offset=`, stopped on a repeated first page as WinBack does, grouped by
   `clientId`. For each code 0–9 the full list does not show, `statuses[]=k&limit=1`, in N-E1's form (**READ**
   `scripts/part-e-readings.php:141-148`), but a failed answer is never "none" (N-E1 read it so, §5). For each code 0–9
   it shows, the same request, as the probe form's control (§5): a code past 9 cannot be asked (the path takes one
   digit), and the control's clients are not sampled. A code with no service anywhere is reported "none exists", while
   that control holds (§5).
3. (c) for each code k from 0 to 9, `clientId=N&statuses[]=k&limit=100`. Every row must carry status k, or uCRM
   ignores that filter, and N-SP4 is INDETERMINATE (exit 3; that uCRM ignores the filter is then reported as a
   result).
4. (d) for the sample, `clientId=N&status[]=1` against `clientId=N&statuses[]=1`: the same rows, or not (for
   `InvoiceReminders` and the South Sudan reminders).

Results, counts and codes only:
- per code: the number of sampled clients whose (a) lacks a row that (b) or (c) holds;
- "cut": the number of sampled clients whose (b) row count exceeds their (a) row count (a server page cap below 100);
- (d), one word per client: honoured; "not telling" (the client's (a) holds no row at a code other than 1);
  ignored; differs; `statuses[]=1` itself ignored; refused by the rule; or not read.

**CLEAN**: zero missing for every code, zero cut, and a control at each code that (b) or (c) shows exists: at least one
sampled client whose (a) holds a row at that code. A code that exists nowhere is "none exists", not a missing control;
code 9 may instead read "refused by uCRM", only under its own rule (below). On Uganda on 2 Jan 2027 asking by code found
none at 0 and 3–8 ((b)'s line), and uCRM answered HTTP 400 at 9 (§7.5). And nothing holds the reading back:
- N-SP4 is INDETERMINATE, never CLEAN, when (b) is incomplete (below), a code asking did not settle (a refusal at 9
  under the rule below settles it), an HTTP 400 asked by code is not read "refused by uCRM" under the rule below (at a
  code other than 9, never is), the probe form's control or (c)'s control does not hold, the probe form's control was
  asked at no code while a code exists (below), a (c) or (d) answer is refused by the rule, uCRM ignores `statuses[]` in
  (c) or `statuses[]=1` in (d), a code that exists has no control and no sampled client is found missing a row there (a
  code found missing needs no control: it is NOT CLEAN), a sampled client's (a) was not read, no code exists at all,
  asking by code says none exists where an answer holds one, or (with `--after`) the copy and the installed read differ;
- and PARTIAL when a code asking did not settle (INDETERMINATE too; a probe at 9 held for the rule below is printed
  under N-SP4, with no client in the sample too), a sampled client was not asked, a (c) or (d) answer was not had (a (c)
  answer at 9 refused under the rule is not counted), a chat number's client could not be identified or read, the
  readings of a client stopped on an error, or the sample was not read to its end.

**A code uCRM refuses: code 9 only (Q11, decided 2 Jan 2027).** The reader names the one code that may be read so
(`REFUSABLE = [9]`). Code 9 reads "refused by uCRM", never "none exists", only when all of these hold in the same run,
in the order the reader checks them: 9 is none of 1, 2, 3 and 5, the codes the plugin relies on; the probe at 9 answered
HTTP 400; every sampled client was reached and none of its readings stopped on an error (the log's
`not reached or not judged`); each sampled client's (c) at 9 answered HTTP 400, none otherwise (another HTTP code, no
connection, not asked); every other code's probe was had and settled it (at a code the list shows, the probe form's
control was had) and every (c) at it was had; the two controls below hold, each shown at one code at least (the probe
form's control returning a row at a code, and one client's (c) holding its (a)'s rows at a code); the full list was read
to its end, leaves out no code that asking by code found (no `the full list LEAVES OUT` line: a list shown to leave rows
out shows nothing by lacking one at 9), lacks no service row a sampled client's own answer holds at another code ((a),
with `--after` the installed read's too, or (c) where it honoured the filter, since one that ignored it leaves N-SP4
INDETERMINATE by itself) nor the row the probe form's control returned at a code the list shows, and holds no row it
could not count (no integer `clientId`, `id` or `status`) and no row at 9; no (a) or (c) answer holds a row at 9, and
every one was read (none refused by the rule; with `--after`, neither the copy's (a) nor the installed read's).
Otherwise N-SP4 is INDETERMINATE and names code 9 and the first condition that does not hold
(`HTTP 400 at code 9, not "refused by uCRM": <the condition>`); a probe at 9 that answered HTTP 400 is then also "not
settled by asking", INDETERMINATE and PARTIAL, as before. Where the full list shows 9, that probe is the probe form's
control there: INDETERMINATE, not PARTIAL (`the probe form's control not had at code(s) 9 (HTTP 400)`; in (b),
`not shown at 9 (HTTP 400)`, not the held line below). A refusal at any other code is never "refused": INDETERMINATE
(`HTTP 400 at code k, not "refused by uCRM": code k is not one uCRM may refuse (REFUSABLE: 9)`), so a new refusal (after
a uCRM upgrade, say) is never taken in silently. The reader checks at run time that `REFUSABLE` shares no code with 1,
2, 3 and 5; if it does, no code is refused and N-SP4 is INDETERMINATE on every run
(`REFUSABLE shares code(s) k with LIVE or ENDED: no code is read "refused by uCRM"`).

**What the log says.** N-SP4 (b) holds the probe's HTTP 400 at 9 back for this rule
(`asked by code, HTTP 400 at: 9 — judged in N-SP4 below, by root docs/83 §5's rule for a code uCRM refuses`); its
PARTIAL, if any, is printed under N-SP4. When the rule holds, the refused code stands in CLEAN's own line
(`CLEAN — …; code 9 refused by uCRM`) and in N-SP4's line for the owner whatever its word, after "none exists at", which
lists only the codes that answered empty. N-SP4 also prints
`refused by uCRM at: 9 (HTTP 400 to each of the N request(s) at it; every other code answered)`, N being the sampled
clients and the probe (22 on 2 Jan's counts), and
`(c) by code: …; M refused by uCRM (at 9: HTTP 400 ×M), not counted as not read`, M being the sampled clients. uCRM's
refusals still count among the run's failed requests: the requests line names them, beside N-SP2's HTTP 405s (`(of them,
HTTP 405 on clients/{id}/services, as N-SP2 expects: 21; HTTP 400 at code 9, read by N-SP4 as refused by uCRM: 22)` on 2
Jan's counts), so a CLEAN run's failures are not a fault. That part is printed only for a code N-SP4 read as refused. In
the failures by kind, the probe by code (`statuses[]=k&limit=1`) counts as `services asked by code`, apart from the full
list (`the services list`). The reader's own refusals (a path it will not ask, or a write) are counted apart on the same
line, as `request(s) refused by this reader (must be 0)` and `the store: … call(s) refused by this reader (must be 0)`.

**Controls added on 2 Jan 2027** (corrections, no decision: the first run showed them missing, §7.5):
- the probe form `statuses[]=k&limit=1` is also asked at each code 0–9 the full list shows (a code past 9 cannot be
  asked: the path takes one digit), and must return a row at that code. Otherwise INDETERMINATE:
  `the probe form shows no row where the list shows one, at code(s) k` (an empty answer, one that is not a list of
  records, or a row of another code), or `the probe form's control not had at code(s) k (<why>)` (the request failed or
  was not asked). N-SP4 (b) prints `the probe form's control, at each code 0-9 the full list shows: a row at each (…)`,
  `not shown at k (<why>)`, or `none to ask` where the list shows no code 0–9. With `none to ask` and a code that
  exists, the control was asked at no code in this run (a row the probe found at a code the list leaves out does not
  count): INDETERMINATE
  (`the probe form's control was shown at no code (the full list shows no code 0-9 to ask it at)`). On Uganda that is
  two more requests;
- "none exists" stands on that control: while the control does not hold, or was asked at no code, "none exists" is
  INDETERMINATE in (b) (`asked by code, none exists at: … (INDETERMINATE: <why>)`), in N-SP4
  (`none exists at: INDETERMINATE`) and on the owner line, as it is while the full list is incomplete. In N-SP4 and on
  the owner line it is INDETERMINATE too while a code asking did not settle (9 among them when its probe answered HTTP
  400 and the rule above does not hold), and while asking by code said none exists at a code where an answer holds a
  service (`asked by code, uCRM said none exists at k, yet an answer holds a service there`); (b)'s own line then lists
  the codes that answered empty with no `(INDETERMINATE: …)`, as on 2 Jan (§7.5). The answers that count there are the
  full list, a sampled client's (a) (with `--after`, the copy's and the installed read's) and every (c) answer, one that
  ignored its filter included; (d)'s rows are not kept;
- for each sampled client, (c) at each code 0–9 its (a) holds, when that (c) answer was read, must hold every row (a)
  holds there; and at each code 0–9 that exists, with a control and no client found missing a row there, at least one
  client's (c) must show it so. Otherwise INDETERMINATE:
  `(c) at a code a client's (a) holds lacks one of those rows (clients, by code: …)`, or
  `(c)'s control not shown at code k`. A (c) answer not had stays PARTIAL;
- (c)'s failures are printed by code and kind, not only as a total (`N not read (at k: HTTP 500 ×n, …)`);
- a limit, not a control: the installed client decodes an empty JSON object and an empty list alike (**READ**
  `lib/CrmApiClient.php:87`, `:487-489`: `get()` goes through `request()`, whose `json_decode($raw, true)` makes `{}`
  and `[]` the same empty array), so "none" cannot tell them apart.

With no client in the sample at all, N-SP4 reads `INDETERMINATE (no client in the sample)` (with `; the sample not
read` before the `)` when the sample was not read to its end) and judges nothing.

(d)'s other words ("honoured", "ignored", "differs", "not telling") are reported for the reminders and decide
nothing; the owner line says so. "`statuses[]=1` itself ignored" and "refused by the rule" do decide
(INDETERMINATE, above), and so does "not read" (PARTIAL, above).

**(b) can be partial.** If the repeated-first-page guard fires, a page fails, paging stops before the end (a run
limit), or 20 full pages are read and the list goes on (§7.1), (b) is incomplete. Then "missing", "cut" and "none
exists" are all INDETERMINATE, never CLEAN or 0, and the log says which page stopped it.

The fix does not wait for N-SP4 (a missing code is no worse than today's empty list); the switch-ons do (§7.3).

## 6. Tests

### 6.1 The rule alone

A table test of `check()` and `read()` with a path-recording fake. Each case asserts the one path
`clients/services?clientId=7&limit=100`, and never `clients/7/services`. **Every case asserts `ok()` and the exact
`why()`** ('' when ok), never `ok()` alone.

| Case | Expect |
|---|---|
| own rows (`clientId` 7, integer id and status); `[]`; 99 own rows | `ok`; `rows()` returns them |
| an object with keys `"0"` … decoding to a list of own rows | `ok` (§2.5, harmless) |
| own rows plus one row of client 8 | refused, `a row for another client` |
| `clientId` `"7"` (a string); no `clientId` | refused, `a row with no integer clientId` |
| `id` `"5"`; no `status`; a row that is a string | refused, each with its own reason |
| null: with `http_code` 405; with a `curl_error`; with no last error | `HTTP 405`; `no connection`; `failed` |
| `['raw' => '']`; `{items: [], totalCount: 0}` | refused, `not JSON`; `not a list` |
| 100 own rows | refused, `full page` |
| the fake throws; client id 0 | refused, `threw <class>`; `no client` with no GET |
| a client whose `isConfigured()` answers false | refused, `no uCRM client`, with no GET |
| `lastError['response']` holds a marker word | the marker is in no `why` |
| every refusal | `rows()` throws `UcrmServicesNotRead`; `foreach` over the result throws |
| every result, refused or read | `json_encode(['services' => $r])` and `count($r)` throw |
| the kept wrapper `strictServiceRows($a)`, no client id; `($a, 7)` | null for every answer, `[]` too; as `check()` |

Weakened copies, each caught by the case named: W1 no `clientId` equality (client 8); W2 loose `==` (the string);
W3 a missing `clientId` taken as the asked one (no clientId); W4 no full-page refusal, and W5 `>` for `>=`
(100 rows); W6 the `id` and `status` rule dropped (`"5"`); W7 null read as `[]` (405, cURL, no last error); W8 the old
path (the path assertion); W9 the not-JSON line dropped (the list check still refuses, as `not a list`; only the
reason assertion catches it); W10 the reason built from `lastError['response']` (the marker); W11 `rows()` returns
`[]` on a refusal (the throw case); W12 `jsonSerialize()` that does not throw (the `json_encode` case); W13 `count()`
that does not throw (the `count` case); W14 `isConfigured()` not asked (the unconfigured case); W15 the wrapper
keeps today's id-and-status rule when no client id is given (the wrapper case).

**Added by the build (step 1)**: cases for a row whose `status` is `"1"` (`a row with no integer status`), a client
whose `get()` throws a `TypeError` (`threw TypeError`), every read logging and printing nothing, and every field read
or test throwing; with weakened copies X1–X12 beside W1–W15 (X1 `check()`'s no-client line, X8 `\Exception` caught
for `\Throwable`, X9 presence for `is_int` on `status`, X10 a logged error, X11 and X12 no `__isset` or `__get`,
and others). The build's harness runs them all: 111 cases, 27 of 27 copies caught (§6.6).

**MEASURED** in scratch (PHP 8.3.6), three copies, each with `ok` and `why` as public fields (v3's form):
- `check()`'s cases, each asserting `ok` and the reason, and W1–W6 and W9 (`v3/rule3.php`). Each was caught as
  named. Also measured: W9 against `ok`-only assertions is caught by nothing, as the second review found.
- `read()`'s cases, the result object, and W7, W8, W10, W11 (`v2/rule2.php`).
- the unconfigured case, the `json_encode` and `count` cases, and W12–W14 (`v3/read3.php`).
- The private form of §2.3 (`ok()`, `why()`; `rows()` throwing; writing `->ok` an `Error`) is measured in
  `v4/result4.php` only; the table above has not been re-run against it. The wrapper case and W15 are not
  measured. The build's own test does both.

The readings script's own copy of the rule (§7.1), under its own class names, is run over this same table by its
harness, beside the build branch's file, loaded by a path argument. The case fails if any `ok()` or `why()`
differs. A weakened copy of the script's rule must fail it. When each runs is in §6.6.

### 6.2 Fakes and anchors

Rules for every fake:

- Its fallthrough answers **null (or throws)** for any `clients/services` path it does not model, never `[]`. A fake
  that answers `[]` lets a site test pass against a strict empty list for the wrong reason.
- The per-client path answers null with `http_code` 405, and is recorded.
- **Every fake records each path asked**, in order, and every site test reads that record: it asserts the list path
  and that no per-client or hyphenated path was asked. This runtime check is the primary guard against the old
  path; the source scan (§6.4) is a backstop. A fake that does not record paths today gains it.
- **Every fixture service row carries an integer `clientId`**, the client it belongs to. Today many carry none
  (**READ** `US_standing.php:125-129`, `EX_existing.php:199-201`, `fake_ucrm_shadow.php:51-55`, `:178-179`,
  `:189-191`). Under §2.3 each such row is refused, so every read in those tests would become a refusal.
- **A row meant to fail on its `id` or `status` carries the asked integer `clientId` too.** `check()` tests
  `clientId` first, so without it the row is refused as `a row with no integer clientId` and stops testing its own
  fault. Its case asserts its own reason. **READ**: `US_standing.php:36`'s `malformed` row has neither `status` nor
  `clientId`; `VB_winback.php:58`'s already carries `clientId`.
- **Every list-path fake filters by `clientId`.** Options, all on the list path: ignore the filter, cap the page, fail
  (null with an `http_code`), and answer a malformed row.
- Every existing weakened copy anchored on the old lines is re-aimed at the same fault in the new code, and shown
  still caught. Moving an anchor is not enough: a copy can become equivalent and survive.

| Fake or anchor (READ) | Today | Change |
|---|---|---|
| `quote_followup/US_standing.php:34`, `:41` | per-client answers; falls through to `[]` | list path; null fallthrough |
| `US_standing.php:36` (`malformed`) | a row with no `status` and no `clientId` | gains `clientId`; still no `status` |
| `US_standing.php:103` (`us_reads`) | counts per-client paths | counts list-path reads |
| `US_standing.php:125-129` (the five fixtures) | rows carry no `clientId` | each row gains it |
| `quote_followup/EX_existing.php:49`, `:51`; `:132` | the same; counts per-client paths | the same; counts the list |
| `EX_existing.php:199-201` | rows carry no `clientId` | each row gains it |
| `EX_existing.php:735` | the swap fires on a per-client path only | fires on the list path (else never) |
| `quote_followup/VB_winback.php:37-54` | any `clients/services?` path; `clientId` ignored | honours it; ignore option |
| `VB_winback.php:55-60` | per-client branch, with `fail` and `malformed` | 405; both options move to the list |
| `VB_winback.php:93-96`, VB02 `:131-132` | counts every `clients/services?` path | counts `statuses[]=2` only |
| `fixtures/fake_ucrm_notify.php:86-88` | per-client path answers rows | 405, recorded |
| `fake_ucrm_notify.php:57`, `:65-75` | fail key has no query; filter always honoured | query in key; ignore, cap |
| `fixtures/fake_ucrm_staff_jobs.php:155` | per-client path answers `[]` | 405; list path |
| `fixtures/fake_ucrm_shadow.php:50`, `:66`, `:78`, `:172`, `:177` | per-client rows or `[]` | list path; `clientId` |
| `fake_ucrm_shadow.php:188` (client 21) | per-client rows of "somebody else" | the foreign row an ignoring fake adds |
| `fixtures/fake_ucrm_quote_org.php:185` | per-client path answers `[]` | 405, recorded |
| `fake_ucrm_quote_org.php:259` | list path and PATCH `clients/services/{id}` reach this 404 | both modelled (below) |
| `quote_followup/X_noai.php:450-452` | any `clients/services?` path: three clients' rows | one client's, when named |
| `X_noai.php:454` | per-client path answers `[]` | null |
| `test_customer_account.php:47-56` (`FakeCrmForAccounts`) | substring match; ignores `clientId` | kept: the ignorer |
| `test_customer_account.php:316-323` | a foreign row alone; expects `[]` | kept; plus own-plus-foreign case |
| `test_balance_sign.php:234-245` (`bs_crm`) | falls through to `[]` | null for any services path |
| `test_shadow_runtime.php:237` | no read names client 21 | still holds; plus §6.3 S6, S7 |
| `test_shadow_runtime.php:261-263` | pins two per-client reads | pins two list-path reads |
| `test_equipment_assignment.php:281-282` | asserts no per-client path in the block service | unchanged; still holds |
| `quote_followup/mutants_US.php:17-20` (MUS3) | strict read swapped for `getCustomerServices` | retired (below) |
| `quote_followup/mutants_VB.php:24-25` (MVB6) | a failed read as "no other service" | re-aimed at the new read |
| `fixtures/r109_revert.php:60` | its text names `strictServiceRows` | unchanged: the function is kept (§2.1) |

Notes on the table:

- **X_noai.** Once S3 moves to the list path, WinBack's own-services read for client 1 would get clients 2 and 3's
  rows, be refused as `a row for another client`, and the X_noai test's outcome would change. Its list branch
  answers the ended list (no `clientId`) as today, and only the named client's rows when the path names one.
- **Shadow client 21.** `:188` is the fixture's "nobody may ever read this" client. Under the list path no request
  names it, so `:237` keeps holding. The new risk is client 21's row inside client 7's answer when uCRM ignores the
  filter; §6.3 S6, S7 cover it.
- **The customer-account case.** Today `:328` drops the foreign row and keeps the own one. Under the rule the mixed
  answer is refused whole, and with an empty cache the result is `[]`. The new case asserts that `[]`, and it fails
  on today's code, which would return the own row.
- **MUS3** replaces `$usOn ? liveServices($clientId, false) : getCustomerServices($clientId)` with
  `getCustomerServices($clientId)`. Once `getCustomerServices` delegates to `liveServices($id, false)` (§2.6), the
  copy behaves the same and survives, so the mutant run fails (INFERRED). It is retired. Its fault, a lenient read
  on the sales line, is caught by the new copy that keeps `?? []` in `getCustomerServices` (§6.3 S1).
- **MVB6** becomes: WinBack reads `$own->ok() ? $own->rows() : []`, so a refusal is "no other service". VB07 must
  still catch it. Its anchor today is WinBack's `strictServiceRows` line (**READ** `mutants_VB.php:24-25`).

**S4's harness exists in part.** `test_quote_company.php` drives `post_kyc.php` as an admin today, for `kyc_submit`
and for `kyc_crm_retry` (`:666`, `:697`, `:708`), through `qcj_post` (**READ**
`tests/fixtures/quote_company_journey.php:397-404`). Its prelude (`:368-394`) stubs `$auth->requireAdmin()`
(`QcjAuth`, `:381-385`) but not `csrfCheck()`, which `public.php:102` defines and `kyc_admin_delete` calls
(`post_kyc.php:280-282`; `kyc_crm_retry` at `:103-104` does not). So S4's harness extends `qcj_post` with a
`csrfCheck()` stub. Nothing drives `kyc_admin_delete` today.

It also records what the cancel tells the admin, not only the flash, so §3 S4's wording is asserted in all three:
- **the activity log.** The prelude's `logActivity` is a no-op, defined only when none exists (**READ**
  `quote_company_journey.php:380`). The harness defines a recording one before the prelude, and returns its lines
  with the flash.
- **the admin WhatsApp.** The real `sendAdmin` skips the send when no admin number is set (**READ**
  `NotificationService.php:1581-1584`). `qcj_book`'s configuration carries a fixture admin number and an Evolution
  address (`quote_company_journey.php:268`, `:270`), and `test_quote_company.php` points that address at its fake
  Evolution (`:158`, `:187`), which records each text sent (`fake_evo_server.php`, `text_calls`). The case asserts
  exactly one admin text with the new wording, so a skipped send fails it rather than passing as "no message".
  INFERRED: the send reaches the fake; not run.

What step 4 talks to there (**READ**): it builds its own client, `CrmApiClient::fromUcrm(__DIR__ . '/../..',
$config)` (`post_kyc.php:358`). With no manual uCRM in the book's configuration (`CrmApiClient.php:56-60`), that is
the tree's `ucrm.json`, which `qcj_book` writes naming the quote-org fake (`quote_company_journey.php:255-256`).
That fake answers the per-client path with `[]` (`fake_ucrm_quote_org.php:185`). It has no list-path services
handler and no PATCH `clients/services/{id}`: both reach its "not simulated" 404 (`:259`). It logs every request
(`:114-120`, served at `/__test/log`). So the fake gains:
- the per-client path at 405;
- `GET clients/services` filtered by `clientId`, with service rows that carry it, and the ignore, fail and malformed
  options of every list-path fake;
- PATCH `clients/services/{id}`, answered and logged, so a PATCH that happens is seen, not hidden by a 404.

"Zero PATCH" is then read from `/__test/log`: no `PATCH` to any `clients/services/` path.

### 6.3 Each site

Every site test: installs the strict error handler (§2.5); reads the fake's record of every path asked, and asserts
the list path and that no per-client or hyphenated path was asked (§6.2, the primary guard); and has its own "fix
reverted" weakened copy, the old path restored at that one site, which the site's test must fail.

- **S1, S2** (`us_work`, `ex_work`): a status-1 row gives "THIS IS AN EXISTING DISHNET CUSTOMER" on sales, not
  "sign-up in progress". With **Part E on and Part U off**, and a fake that ignores `clientId` (client 7's ended row,
  client 8's active row): no claim, no fixed reply, no alert, standing `unknown`, no `has_service`, the new log line.
  Caught: W1 (the reply goes), W8, and `?? []` kept in `getCustomerServices` (the sign-up posture).
- **S3** (`VB_winback`): no other live service, sent; another active service, skipped; filter ignored, client C
  skipped as unread, no `WB` key claimed for client D's service (checked by `dedupCheck`), nothing sent. Caught: W1
  (D's key claimed), W8.
- **S4** (the new harness, §6.2): the per-client path at 405: zero PATCH, "NOT changed". A failing filtered read:
  zero PATCH, "could not be read". A working read, disarmed: zero PATCH, "N read; none changed". An ignoring fake: no
  PATCH to client 11's service, and the wording "could not be read (a row for another client)". "Zero PATCH" is
  read from the fake's `/__test/log`. Each case asserts its wording in the flash, the recorded admin text and the
  recorded log line (§6.2). Caught: the old flash; a WhatsApp or log line
  that does not say nothing changed; any PATCH (the loop re-armed); W1.
- **S5** (`$maintenanceRun` of `test_reminders_one_path.php`, South Sudan): another status-1 service gives
  `skip_active`; a refused read gives no text and no `winback_log.json` entry. Caught: the old path, W1, and a log
  entry for an unread client.
- **S6, S7** (`test_balance_sign`, `test_shadow_runtime` section 5): another client's distinctive plan name never
  reaches the reply or `get_my_plan`. In the shadow test that client is client 21 (`fake_ucrm_shadow.php:188`): the
  ignoring fake adds its row to client 7's list answer, and its plan name must appear in no reply, tool answer or
  shadow log. Caught: W1, W8, and the pair changed differently (their paths differ).
- **S8–S19** (handlers run from source, as `test_balance_sign.php:843-848` does): own rows, another client's rows,
  a string `clientId`, null and `[]`, each asserting `services_read` or `services_state`. Render checks of the JS:
  with `services` null the page says "not available" or "could not be read", never "No services", "Services (0)"
  or "No active services found"; a status-3 row reads "Suspended". S16 with no services answers "NO" or "NOT READ",
  never "YES". S11 and S17 with a non-JSON 2xx: a refusal, no `TypeError`. Caught: PHP fixed with JS unchanged
  (S13: `|| []` kept), the old label maps, W1, W2.
- **§3.1 reads**: an ignoring fake never puts client 8's plan name in client 7's reminder. `assign_kit` with
  `--service`, and a refused read or an empty list, exits non-zero and writes nothing; without `--service`, a refused
  read proceeds, prints that services were not read, and lists none. `CustomerAccountService` with an empty cache and
  an own-plus-foreign answer gives `[]` (§6.2); today's code gives the own row, so the case fails on it.

### 6.4 The source scan (a backstop)

The primary guard is at run time (§6.2, §6.3): every fake records each path asked, and every site test asserts no
per-client or hyphenated path. The scan catches what a test does not drive.

**Scope.** `*.php`, `*.js` and `*.html` outside `tests/` (the fix edits `pwa/support.html`'s inline script at S9
and S10; no `*.html` file matches today, MEASURED). Not `docs/` and not other text: the zip carries `docs/` (**READ**
`build-zip.sh:35`, `zip -qr "$OUT" . -x '*.DS_Store' 'build-zip.sh' '.gitkeep'`), and docs name the old path as
history.

**The path.** No file in scope names the per-client path or the hyphenated probe. The pattern (PCRE):

```
clients/(?!services[/?'"])[^;\n]*?/services|clients-services
```

- It catches the six listed forms, **and no more**: braces (`"clients/{$id}/services"`), no braces
  (`"clients/$id/services"`), concatenation on one line (`'clients/' . $id . '/services'`, `DishNetTools.php:163`,
  `:195`), a leading slash (`"/clients/{$id}/services"`, `post_kyc.php:359`), `sprintf('clients/%d/services', …)`,
  and `clients-services`.
- **MEASURED** misses (`adv-v3/miss.txt`, re-run this revision): a concatenation split over two lines, `implode`,
  a path held in a `$base` variable, a split literal (`"serv" . "ices"`), and `"$p/services"`. The runtime guard
  covers these where a test drives the site; nothing covers them where none does.
- **MEASURED** false positives: a comment such as "reads clients/{id} then clients/services?clientId=N" matches.
  A query on the old path (`"clients/{$id}/services?x=1"`) matches too, which is right.
- It spares `clients/services/{id}` (one service by id, `webhook.php:1701`) and the list path itself.
- **MEASURED** this revision, over the installed tree outside `tests/`: `*.php` and `*.js` give 25 lines in 11
  files, none of them `.js` (§1.3): the 19 call sites, the hyphen probe, and five other lines (three text lines and
  two code lines). Over every file the count is 27 lines in 13 files; the two extra are docs (§1.3). On a planted
  file it caught each of the six forms and spared both allowed ones (`v3/planted.txt`). A grep for `clients/{` alone
  misses the two concatenated sites.
- The three text lines (the class comment, a comment, the dry-run's step text) and the two code lines (the
  deep-inspect conclusion's lookups, `api_crm_misc.php:2108-2109`) change in the same release, so within scope the
  scan needs no allow-list.

**A read result.** The rule applies to every variable assigned from `UcrmClientServices::read(` or
`UcrmClientServices::check(`, with or without a leading `\`. Every site names that variable `$svcRead` (with a
suffix where a site holds two), and the rule binds that name only, so an unrelated `$r` in the same file is not
judged (`api_scheduling.php:30` returns one, `:972` puts one in an array; MEASURED). Below, `$r` stands for it.
The class is named: a bare `::check(` would also match `OfferSchema::check(` (**READ** `lib/OfferSwitch.php:422-423`,
whose result goes to `implode()`).
- The result is always assigned to a local. It is never returned, passed to a function, or placed in an array.
  `lib/UcrmClientServices.php` itself is exempt: its `read()` returns `check()`'s result.
- Forbidden on the variable itself (not followed by `->`): `?? []`, `?: []`, `(array)`, `empty(`, `count(`,
  `json_encode(`, `get_object_vars(`, a bare `foreach`, `=> $r` (into an array, so a response), and copying it to
  another variable. Also forbidden: a field read, `$r->ok`, `$r->why` or `$r->rows` not followed by `(`.
- `->rows()` appears in one of two forms, and only these (§2.3):
  - **form A**: `$r->ok() ? $r->rows() : <fallback>`, on one line, one variable (§2.1's wrapper, §2.6's lenient
    form, S3, S5);
  - **form B**: inside a block opened by `if ($r->ok()) {` for the same variable, found by counting braces from
    that line (§2.3's caller, S4, S15).
  - The early-return form (`if (!$r->ok()) { …; continue; }`, then `rows()` lines later) and the `else` of a
    `!$r->ok()` test are not used, and the scan refuses them.
- `rows()` throwing is the run-time guard (§2.3). The scan is the backstop (INFERRED: a brace inside a string or a
  comment can mislead its count).

**The class.** `UcrmServicesResult::` appears only in `lib/UcrmClientServices.php`. `strictServiceRows(` appears
only at its definition in `lib/DishNetTools.php` (and in `tests/`): its two callers move to the new read, and the
wrapper stays for anything outside the tree (§2.1).

**Its control:** a planted line of each forbidden kind fails it, one line per kind and per path spelling above, the
early-return form included. Both allowed forms, an `OfferSchema::check(` line and an unrelated `$r` with
`return $r;` are spared.

### 6.5 The release layer (Q1 (a))

A small release of its own still carries the whole release layer:

- **SAFETY.md.** A new numbered rule naming the one read, as rule 7 names `BalanceSign` (**READ** `SAFETY.md:617`):
  "A client's services are read by `UcrmClientServices::read` alone, by `clients/services?clientId=N`, every row
  checked by its own `clientId`. A refusal is never 'no services'." The same entry records two things:
  - `DishNetTools::strictServiceRows` is **kept**, as a wrapper over the new rule, under RULE 1 (never delete or
    rename; old signatures keep working, **READ** `SAFETY.md:17-24`). Called the old way, with no client id, it
    answers null for every answer: kept in name, not in behaviour. No caller in the tree calls it that way (§2.1);
  - the new file is PHP 7.4 only, under RULE 5 (**READ** `SAFETY.md:46-57`): no `match`, no named arguments, no
    `str_*` without its polyfill, no enums, `readonly`, intersection types, fibers, first-class callables or
    string-key unpacking.

  The Tests paragraph names the new sections and their weakened copies.
- **Root `docs/07`.** The release's entry, committed before the push, as 5.18.109's was.
- **The boundary.** The release declares its own hunks, as `tests/fixtures/r109_revert.php` declares 5.18.109's
  (`SAFETY.md` rule 6, `:612-616`). Each newer layer takes its own hunks out first, so every older boundary meets
  the tree it was written against (**READ** `r109_revert.php:6-10`). So the new layer takes the fix's hunks out
  first, and 5.18.109's boundary then judges what is left (INFERRED: the new layer is not written). That fixture's
  text at `:60` names `strictServiceRows`; it stays true, because the function is kept (§2.1), and section ZB still
  passes.
- **The deploy script.** Derived from `scripts/deploy-5.18.109.sh` by asserted edits, derived twice byte for byte
  (root `docs/07:18253-18257`), and rehearsed from the chain, as 5.18.109's was (its record: `:18293-18295`). Its
  `--after-only` gains one check: no installed `*.php` or `*.js` file outside `tests/` matches the §6.4 path
  pattern (so none asks the per-client path or `clients-services` in the six forms it catches), with a planted
  control that must fail it. It checks `*.php`, `*.js` and `*.html` only, because the zip carries `docs/` (§6.4).
- **The copy window.** The derived deploy places the lib classes a release adds before anything else and asserts
  their number (`scripts/deploy-5.18.109.sh`, `cw_place`: three for 5.18.109). Here it is one,
  `lib/UcrmClientServices.php`, so a changed file may require it at its top.
- **The hand-over.** The deploy command and its rollback are never in one copyable block, in the chat or in a
  document (root `CLAUDE.md`, *Always*).
- **The readings script** of §7.1 and its harness live in the work repository. They are written and run before
  the release (§6.6 steps 2-3), and the comparison case runs again at the cut (step 5).

### 6.6 Order of work

1. **`lib/UcrmClientServices.php` first**, on the build branch, with the §6.1 table and its weakened copies. This
   fixes the rule's text: the readings script copies it, it does not design its own.
2. **The readings script** (§7.1), with its copy of `check()` and of `read()`'s reasons under class names of its
   own, and its harness. One harness case loads the build branch's file by a path argument, runs both copies over
   the §6.1 table, and fails if any `ok()` or `why()` differs. A weakened copy of the script's rule must fail it.
3. **Hand the readings to the owner** (§7.4 step 1), on Uganda, read only. N-SP4's result decides §5's answers
   (Q5) and the switch-ons, not the fix.
4. **Build the sites**: §3, §3.1, the fakes of §6.2 and the site tests of §6.3. If the readings change a reason or
   the rule, step 1 changes first and step 2's comparison runs again.
5. **At the cut, run the comparison case again**, against the cut's `lib/UcrmClientServices.php`. A difference
   stops the cut: the script would read a rule the release does not ship.

## 7. Readings on the server, read only

### 7.1 Before deployment (Uganda; South Sudan before its own deployment)

A small new script, `scripts/services-path-readings.sh` with its `.php`, on the project's pattern
(`scripts/standing-readings.sh` + `.php`, **READ** its header `:1-37`):

- **The wrapper** runs the `.php` inside the plugin's container as the user that owns the book, never as root, with
  the installed plugin's own client. It asks uCRM by GET only, sends nothing and writes nothing to the settings, the
  book or uCRM.
- **The client.** A GET-only subclass of the plugin's own client, with a fresh clone per request, so
  `getLastError()` is that request's own (the clone pattern of `scripts/standing-readings.php:221`,
  `withTimeouts(5, 30)`). Its `isConfigured()` passes through, as that script's wrappers do (`:213`).
  (`scripts/part-e-readings.php:68` only passes `getLastError()` through to the same client; it is not a clone.)
  - It answers a path it has already asked from memory, as `standing-readings.php:218` does, and keeps with each
    answer the error its request left. So a repeated path costs no GET and keeps its reason.
- **The book**, read one way: a copy made with SQLite's `VACUUM INTO` on a read-only connection, into a mode-700
  folder in the container's `/tmp`, read there and removed, as `standing-readings.sh:20-23` describes and
  `standing-readings.php:331-352` does. Never through `SqliteStore`, which writes on open (`:44-45`).
  - The sample's chats and client index (§5) and N-SP6's applications all come from that one copy.
  - The wrapper sweeps any copy before the reader, after it, and as it ends (`standing-readings.sh:84-93`). A copy
    not shown removed is exit 3, NOT CLEAN.
- **One run at a time.** The wrapper holds `flock -n` on `/root/dnb-sales/.services-path-readings.lock` (an empty
  file beside the logs, which moves with `DNB_SALES_LOG_DIR`) until its last process ends, and refuses (exit 1)
  while another run holds it. Before the reader starts it also refuses if a reader of another run is still running
  in the container (arguments `-- <plugin> <data dir> <days> <0|1> <12 hex>`), or if that scan cannot be made. As
  the scan's control, it first finds its own process's arguments the same way.
- **The container's tools** are asked once, as the book's owner, before anything is made: `tr` turning NULs into
  lines, `head -c`, `wc`, `stat -c "%u %a"`, `sed` on `/proc/N/stat`, and `kill -0`. A tool missing, or answering
  otherwise, is a refusal (exit 1).
- **A signal** (Ctrl-C, a dropped SSH session, a TERM). `docker exec` without a terminal does not pass it into the
  container, so the wrapper takes a signal only when the readings' pipeline has ended. As it ends, however it ends,
  it:
  - stops this run's reader in the container by its run token (TERM, up to 5 s, then KILL);
  - sweeps the book's copy and the private folder;
  - removes the private file unless the log names it;
  - after a signal, appends a line to the log saying the readings were interrupted (or, when the signal was taken
    once they had ended, `NOTE: a signal (<name>) reached this script while the readings ran: it was taken once
    they had ended, so the log above is whole and its == exit N == line stands`), then an `== after a signal: … ==`
    line saying whether this run's reader in the container was still running (`not running (it had ended, or had
    not started)` or `stopped now`) and what was left.
  A run the signal interrupted is exit 3; a signal taken when the readings had already ended changes no exit. If
  the log's writing itself ended with an error (`mask` or `tee` ended with a code other than 0), the log may be
  incomplete: the wrapper says so, `== interrupted: the log's writing ended with an error (exit N) — the log above
  may be incomplete; … ==` (`(exit N, <signal>)` when a signal came too), and exits 3; its cleaning line then begins
  `== after the log's writing ended with an error:` unless a signal came too.
- **Its own copy of the rule.** Before deployment the installed 5.18.109 has no `UcrmClientServices`, so the script
  carries its own copy of `check()` and of `read()`'s reasons, copied from the build branch's file (§6.6 step 1).
  - The comparison case loads the copy without running the reader: the reader returns right after its class
    definitions when the harness has defined `SPR_RULE_ONLY` before including it.
  - Its classes carry the script's own names, never `UcrmClientServices`, `UcrmServicesResult` or
    `UcrmServicesNotRead`. With `--after` the script loads the installed `lib/UcrmClientServices.php` beside its
    copy, and a second class of one name is a fatal error (**MEASURED** in scratch, PHP 8.3.6,
    `v5check/collide.php`: exit 255).
  - After deployment, with `--after`, it also runs the installed `UcrmClientServices::read` on every sampled
    client, through the same client. It reports whether the two reads agree on `ok()`, on `why()` and, when both
    read, on `rows()`; a throw from the installed read counts as a difference. Both judge one memoised answer. Any
    difference makes N-SP3 INDETERMINATE (exit 3). N-SP4 (a) is then judged on the installed read, with the copy's
    read beside it. N-SP6 is not run. The wrapper refuses `--after` (exit 1) when the installed plugin has no
    `lib/UcrmClientServices.php`.
- **The log**: `/root/dnb-sales/services-path-readings-<YYYYmmddTHHMMSSZ>.log` (UTC), mode 600, in a folder of mode
  700. `DNB_SALES_LOG_DIR` moves it, for a rehearsal.
  - It holds counts, codes, months and fixed words only: never a name, phone number, client, application or service
    id, or service name. As a backstop, any run of 9 or more digits is masked, as in `standing-readings.sh` (`:49`).
  - The run's last line on the terminal names the log and how to send it (`cat <log>`).
  - The owner sends back the **log file**, never the terminal and never N-SP6's private file, which sits beside the
    log as `services-path-readings-<same stamp>-ids.txt` (below).
- **Exit**, as the wrapper's header states it (`scripts/services-path-readings.sh`, its `# Exit:` paragraph):
  - 0: every reading made. The results for the owner are at the log's end. A reading that was made but is not
    CLEAN (N-SP4 NOT CLEAN: a code missing or a cut page) is still exit 0: it is a result, not a failure.
    N-SP3 NOT CLEAN (a client refused by the rule) is a result too, but never with exit 0: N-SP4 cannot judge that
    client's (a), or with `--after` finds the copy and the installed read differing on it, so N-SP4 is INDETERMINATE
    and the exit is 3.
  - 3: a reading NOT READ, PARTIAL or INDETERMINATE (§4, §5, §7.1), a request the reader refused, or a PHP notice;
    the reader stopped (it says why) or did not finish (`docker exec` ended with a code other than 0, 2, 3 or 255);
    the run was interrupted (Ctrl-C, a dropped SSH session, a TERM: never 129, 130, 141 or 143), or its log's
    writing ended with an error; or NOT CLEAN.
    That NOT CLEAN is about what a run left behind, not a reading's result: N-SP6's private file could not be
    copied out; it was not a regular file of the book's owner of at most 1 MiB in a folder of mode 700; it could not
    be checked for; the copy of the book or the private folder could not be shown removed from the container's
    `/tmp`; that `/tmp` held more folders of one kind than one run makes (another run's, removed unseen); or it
    held a private folder of ids whose file was not kept here (removed, unseen). A NOT CLEAN after exit 2 or 255
    keeps that exit.
  - With `--after`, a run that ends with any exit but 0 says so once more, after everything the reader printed,
    just before `== exit N ==`: `== Part U, this script's part: NOT held — this run ends with exit N (the lines
    above say why), and root docs/83 §7.3 needs exit 0: Part U stays off, whatever the block above says — send the
    log, and run this with --after again only when told ==`. When the log may be incomplete (a signal interrupted
    the readings, or the log's writing ended with an error), the line instead reads `== Part U, this script's part:
    NOT held — the log may be incomplete, and root docs/83 §7.3 needs exit 0: Part U stays off, whatever the block above
    says — send the log, and run this with --after again only when told ==`, after the `== interrupted: … ==` line,
    unless the log already holds the first form. So a `held` in the owner's block above cannot stand alone (§7.3).
  - 1: the wrapper refused before any reader ran, printing one line,
    `services-path-readings: REFUSED — <reason>. Nothing was changed.`, and making no log. The reasons: a wrong
    argument; `docker`, `timeout` or `flock` missing; `DNB_SP_TMP` not an absolute path; the reader not beside the
    wrapper; no installed plugin (`lib/CrmApiClient.php`, `lib/WaAutoReplyService.php`, `lib/PluginConfig.php`);
    `--after` with no installed `lib/UcrmClientServices.php`; no data directory, no book, or a book owner that
    cannot be read or is root; the container's tools not answering as expected; another run holding the lock; a
    reader of another run still running in the container, or that check not made; the token, the log folder, the
    lock file or the log file not made. It changed nothing but its own log folder and the empty lock file in it.
  - 2: the reader refused its arguments (the wrapper checks them first, so it should not happen).
  - 255: PHP itself stopped on a fatal error.
- **Its limits**, stated in its header as `standing-readings.sh` states its own (**READ** `:12-15`). It stops
  starting new work after **20 minutes**, after **3000 uCRM GETs**, or after **3 requests in a row that found no
  connection** (each may wait 30 s, under `withTimeouts(5, 30)`). Each limit reached is named in the log as PARTIAL,
  with what it did not read, and the exit is 3. **Never CLEAN.**
- **Its numbers** (proposed; the owner may change them):
  - the sample: the **100** most recent chat numbers (`--days`, default 14, as N-SU6), each costing at most **3**
    GETs to identify: only the record `clients/{id}` when the client index holds the number; otherwise
    `clients?phone=`, then `clients?search=` if that finds none, then the record (**READ** `DishNetTools.php:94`,
    `:96`, `:133`). So at most **100** clients. A number of fewer than 9 digits is counted "too short to look up" and
    costs none: the worker cannot identify it either (`MIN_PHONE_MATCH_DIGITS`, `:29`). It is not a loss, and the
    sample is not PARTIAL for it. Plus at most **3** clients per status code the full list shows, and the first
    client uCRM gives when asked by a code the list leaves out, for at most **10** codes;
  - per sampled client: N-SP2 **1** GET; N-SP3 and N-SP4 (a) **1**, shared (one path, memoised); N-SP4 (c) at most
    **10**; N-SP4 (d) **2**. So at most **14** each;
  - the full lists (N-SP4 (b), N-SP7): `limit=500`, at most **20** pages each (10,000 rows). A list not read to its end,
    or one of exactly 20 full pages (page 21 is not asked), is incomplete: an incomplete (b) is PARTIAL (NOT READ when
    its first page cannot be read) and makes N-SP4 and N-SP7 INDETERMINATE; an incomplete client list makes N-SP7
    INDETERMINATE. Plus at most **10** GETs by code, one at each code 0–9: the settling probe where the full list leaves
    the code out, the probe form's control where it shows it (§5);
  - N-SP6: at most **500** applications, one GET each. Past 500 it reads no more, counts those not reached, and is
    PARTIAL: exit 3;
  - N-SP7: at most **50** GETs, one record for each client with a live service that the client list leaves out.
    Past 50 the rest are not read, and N-SP7 is INDETERMINATE;
  - before deployment the worst case is about **2,720** GETs: 300 to identify, 130 clients × 14 = 1,820, 50 for the
    lists and codes, 50 for N-SP7's records, 500 for N-SP6. 130 holds while every code the full list shows is 0–9; a
    shown code outside 0–9 allows 140 clients (2,860; 2,360 after deployment). Each is under the 3000 limit (INFERRED,
    by sum). A Uganda-shaped rehearsal in the harness's sandbox (fictitious data: 100 numbers, 23 clients, 9
    cancellations) made 523 (before §5's probe-form control, which adds one GET at each code 0–9 the full list shows);
    every client with a live service was in its client list there, so N-SP7 read no record;
  - after deployment (`--after`, §7.2) N-SP6 is not run: its question is answered before the release (§7.4). The
    installed read asks N-SP3's path, which the client has memoised, so it adds no GET. The worst case is about
    **2,220** (INFERRED, by sum). Without the memo the installed read would add one GET per sampled client, up to
    130 (140 with a shown code outside 0–9). Every case is under the limit; a run that reaches it anyway is
    PARTIAL and names what it did not read;
  - time: the Part U check made 429 GETs in 51 s on 31 Dec, the slowest 1.0 s (**READ** root
    `docs/07:18152-18153`), about 0.12 s each. So 3000 GETs take roughly 6 minutes (INFERRED). At the slowest
    answer they would take 50 minutes, and the 20-minute limit stops the run first, as PARTIAL.
- **Its own harness**, `scripts/harness/services-path-readings/`, with weakened copies of the reader and the wrapper,
  each caught, as the project requires of a reader (the Part U check: 682 of 682, 135 copies of the reader and 9 of the
  wrapper, root `docs/07:18148-18149`). This one: 1,608 of 1,608 on 1 Jan 2027, 231 copies of the reader and 106 of the
  wrapper, each caught, in three runs, each run alone (§6.6 step 2). Among its cases:
  - **the comparison.** It loads the build branch's `lib/UcrmClientServices.php` from `SPR_BUILD_LIB` (by default
    the build checkout's file; at the cut, a file written by
    `git show <commit>:dishnet-hybrid-sudan/lib/UcrmClientServices.php`) and the script's copy, in one process, and
    fails if any `ok()` or `why()` differs over the §6.1 table. A weakened copy of the script's rule must fail it.
    It runs again at the cut, against the cut's file (§6.6 step 5);
  - **N-SP5's copy**: both keys set gives "yes" (below);
  - **the book**: a copy left in `/tmp` is swept and shown removed; a private folder that cannot be removed, or a
    container that cannot be asked, gives exit 3, NOT CLEAN;
  - **N-SP6 past 500 applications**: PARTIAL, exit 3.

| Reading | What it reads | Control |
|---|---|---|
| N-SP1 | which configuration `fromUcrm` uses, manual or `ucrm.json`, as a word (READ `CrmApiClient.php:53-82`) | — |
| N-SP2 | the per-client path's answer kind for the sample (Uganda: expect HTTP 405) | — |
| N-SP3 | the filtered path for the same sample, under the §2.3 rule; refusals by reason | ≥1 holds a service |
| N-SP4 | status coverage, cut pages and `status[]` against `statuses[]` (§5) | per code that exists |
| N-SP5 | the switches N-SU1 did not read; S6's client and `ai_tools_token`, as words (below) | in-memory "1"s |
| N-SP6 | the past KYC cancellations (below) | the copy checked; the table in it; ≥1 application |
| N-SP7 | uCRM's own leads holding a live service (below) | ≥1 lead; ≥1 live client |

**Words.**
- A reading reads NOT READ (nothing read), PARTIAL (read in part; what was not read is named), INDETERMINATE (read,
  but its control or a cross-check does not hold), or a result. The script never prints INCONCLUSIVE.
- The results: N-SP3 CLEAN (every sampled client read under the rule, with the control) or NOT CLEAN (clients
  refused by the rule, with the reasons); N-SP4 CLEAN or NOT CLEAN, as in §5; N-SP7 made, with Q3; N-SP6's counts,
  or "none to check".
- A reading's NOT CLEAN is a result, not a failure: N-SP4's gives exit 0; N-SP3's leaves N-SP4 INDETERMINATE
  (exit 3). The wrapper's own `== NOT CLEAN: … ==` lines are about what a run left behind (exit 3, under
  **Exit**). The `==` form and the exit tell them apart.
- The owner's block ends with one line on Part U (§7.3). The log's last reader line is
  `== done: every reading made — send the log ==` (exit 0), or
  `== done: N reading(s) NOT READ, PARTIAL or INDETERMINATE (<which>) — send the log ==` (exit 3; with
  `, K PHP notice(s)` before ` — send the log` when PHP raised any, and no ` (<which>)` when N is 0: notices
  alone). A reader that stops early ends instead with
  its own `== done: … ==` or `== the reader STOPPED: … ==` line (exit 3). The wrapper's own lines and
  `== exit N ==` follow it.

N-SP1 covers the client every site but S6 uses. S6 does not use `fromUcrm`: it builds its own client (below).

N-SP5 reads Part V (`winback_ended_enabled`), the shadow (`ai_shadow_compare`) and install authorisation
(`install_auth_enabled`) as the installed code reads them, with an in-memory "1" as each one's control, as N-SU1
does. It reads Parts U and E again, so a change since 31 Dec is seen. And it settles whether S6 is reached:
- `WaAutoReplyService::getCrm()` builds a client only when both `crm_base_url ?? ucrm_base_url` and
  `crm_api_key ?? ucrm_api_key` are truthy after `trim` (**READ** `WaAutoReplyService.php:696-698`), inside a
  `try` that swallows any `Throwable` (`:694`, `:701`). Its configuration is the book's `kyc_config.json` in all
  three places that build the service (**READ** `wa_webhook.php:44`, `:221`; `cron_wa_sync.php:28`, `:198`;
  `includes/api/api_whatsapp.php:202`, with `public.php`'s `$config`, `:512`).
- Details that decide the outcome (**READ**): `??` skips a key that is absent or null, but takes one that is
  present and empty; the file declares `strict_types=1` (`:2`), so `trim()` of a number or an array throws, and
  the `try` swallows it (no client); and `if ($url && $key)` is false for `"0"`.
- So N-SP5 **copies `:696-700` verbatim** (the test, the client built at `:699`, and the closing brace; the
  constructor asks nothing, **READ** `CrmApiClient.php:39-44`) and runs them over the book's configuration. It
  does not rebuild the logic by hand. The lines read `$this->config`, so the copy is a method of a small class of the
  script's own, with a
  public `$config` and a `$crm` property, inside the same `try … catch (\Throwable $e) {}`. Only the copy is
  strict: it is evaluated with its own `declare(strict_types=1);` at its head, because the reader is one file on
  stdin (`standing-readings.sh:108-110`) and a declare at its top would bind every call it makes (**MEASURED** in
  scratch, PHP 8.3.6: `v6check/strict_stdin.php`, and `v6check/eval_strict.php` for the eval'd declare).
  - **MEASURED** in scratch (PHP 8.3.6, `v5check/this_trap.php`): copied into a plain function, the lines raise an
    `Error` on `$this`, the copied `catch` swallows it, and the outcome is "no" with both keys set. As a method of a
    class with `$config` it is "yes".
- It reports each of the four keys as a word: absent, null, not a string, empty after trim, `"0"` after trim, or
  set. Then the outcome, "S6's client built: yes or no", from the copied lines; "not known" when the copy does not
  match the installed lines or its controls do not hold, and `NOT READ` with no copy of the book, each making N-SP5
  INDETERMINATE. Never a value.
- The harness compares the copied lines with the installed `:696-700`, byte for byte, indentation included. Its
  cases include "both keys set gives yes", which the plain-function form fails. A weakened copy (one `??` dropped, or
  `trim` dropped) must
  fail its cases.
- `ai_tools_token`: absent, empty or set, as a word.

**N-SP6 — past KYC cancellations.**
- Source: the application records (`kyc_applications.json` in the code; on this install a table of the book,
  **READ** `scripts/no-ai-tag-readings.php:14-15`), read from the one copy of the book (above).
- Which: `status` `cancelled`, `crm_action` in (`end_service`, `suspend_only`), `crm_client_id` > 0, counted by month
  of `deleted_at`.
- For each, the strict list read (§2.3), at most 500 (above). Counts: still holding a live service (1 or 3); not ended
  (none live, but one at a code other than 2, which is ended, or 5, where End service leaves a service: End service
  would have ended it, Suspend only would have left it, and Uganda showed no such code in Dec, §5); none live (every
  service at 2 or 5, or none at all); unread (its client's services not read under the rule: PARTIAL, exit 3); not
  reached (past 500, or past this run's limits: PARTIAL, exit 3).
- **Only counts go in the log.** The application ids and uCRM client ids go to a private file, for the owner alone:
  - `/root/dnb-sales/services-path-readings-<the log's stamp>-ids.txt`, beside the log, mode 0600. One line per
    cancellation, tab-separated: `still live`, `not ended`, `none live`, `unread` or `not reached`; `application <id>`;
    `client <id>`; `cancelled <YYYY-MM>` (or `cancelled no date`); the action;
  - named in the log by its path and line count; its contents never printed to the terminal or the log;
  - the reader writes it in a mode-700 folder of this run (`sp-private-<run token>`) in the container's `/tmp`, apart
    from the book's copy. It writes it under another name and renames it to `ids.txt` only once the whole file is
    written with its mode; if any of that fails, it removes what it wrote, so a file the log calls `NOT WRITTEN` is
    never copied out or named (a folder it could not remove is found by the wrapper, NOT CLEAN). The wrapper copies it
    out only if it is a regular file (not a link) of the book's owner, at most 1 MiB, in a folder of the owner's of mode
    700. It then checks the copy's lines and bytes, removes the folder and shows it removed. If the copy or its check
    fails, the run is NOT CLEAN (exit 3) and no file is kept. If only the folder cannot be shown removed afterwards, the
    run is NOT CLEAN too, but the file already copied is kept and named in the log: the owner still deletes it. A file
    the log does not name is removed as the wrapper ends;
  - never pasted and never sent; **the owner deletes it when done** (§7.4).
- "Still live" can be a later re-subscription, a "not ended" client holds a service End service would have ended (on a
  `suspend_only` line, one the cancel left alone), and for an "unread" or "not reached" one it is not known whether a
  service is still live. So each of the four is checked by hand in uCRM (§7.4). So is each "none live" one when N-SP4
  did not read CLEAN: N-SP6 reads the same filtered answer that N-SP4 judges (§5), which may then have left a live
  service out. The owner line says so, naming those it counts of the four, and "none live" too in that case, adding
  ` — "none live" is checked too: N-SP4 did not read CLEAN, and N-SP6 reads the same filtered answer`, and saying that
  the private file is named below the `== done: … ==` line; when it counts none of them, N-SP4 read CLEAN, and N-SP6
  read every application row and wrote the file, it ends ` — nothing to check by hand`. When the private file could not
  be written, that line says so instead, and the readings are run again for the ids. When a private file may have been
  written and none was kept here (the question whether one was written answered odd or not at all, the copy failing, or,
  with no file kept, a private folder of ids found in the container after the reader or not checked for there: a wrapper
  `== NOT CLEAN: … ==` line says which), the wrapper adds, before `== exit N ==`, `== N-SP6's ids, if it wrote any, were
  not kept here. If the N-SP6 line under "== for the owner ==" says to check clients "from the private file", there is
  no file to open: send this log, then run the readings again, without --after, to get the ids (root docs/83 §7.4 step
  2). If it asks for no check, the ids are not needed ==`, whatever N-SP6 wrote. Neither is printed with `--after`,
  which writes no private file. The wrapper still asks, with `--after`, whether one was left (a guard), so its
  `== NOT CLEAN: … ==` lines about N-SP6's file can appear there too: send the log as usual.
- The private file's line in the log names its path, says it is not the log, and gives the two commands to open it on
  the server (`less <path>`, `q` closes it) and to delete it when done (`rm <path>`). It says to open only the lines
  that begin with a word the N-SP6 line under `== for the owner ==` asks to check (`none live` needs nothing unless it
  is one of them); that if that line asks for none, there is nothing to open or report: the file is simply deleted; and
  that if the log holds no N-SP6 line under `== for the owner ==` at all (the reader did not finish), nothing is opened
  and the file is kept until you are told: the log is sent. It says to open each such line's client by the number after
  the word `client` (never the application's): with uCRM open in the browser, keep only `https://`, the server's name
  and its port if it has one, type `/crm/client/<that number>` after it, and before changing anything check that the
  number in the address is the one on the line (the address the owner knows can itself end in `/crm`; the plugin builds
  its links from the same part, **READ** `lib/crm_url.php:134-150`). It says never to search the Clients list for the
  number (the list can show an account number, `userIdent`, that is not this id: NOT MEASURED on Uganda), and to leave
  and count a client whose page shows none. It says to change a client's services only as §7.4 step 2 says, and gives
  that step's rules: what the cancel asked (with End service, to end each service that is Active or Suspended; with
  Suspend only, to suspend each one that is Active), to do that or choose to leave it, and to change nothing else; to
  leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line
  (a later sign-up); when the client holds more than one service, to leave one that started in that month, or any on a
  line reading `cancelled no date`, as one you cannot tell; and to leave any you cannot tell; that a service already
  Ended needs nothing, and on a Suspend only line neither does one that is not Active, and that neither is counted. It
  names the seven counts that step asks for, to be kept while checking and reported alone (never an id, a name or a
  phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to
  leave as they are; services left because they started after the month on the line; services left because you could not
  tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose
  page showed no client; then the `rm`.
- Control: the copy passes its integrity check (as `standing-readings.php:352` does), the table is in it, and it
  holds at least one application of any status. A row whose `data` is not a JSON object is not read: it is counted,
  and N-SP6 is INDETERMINATE, because a cancellation may be among those rows. "None to check" only when every row
  was read and none is a cancellation with End service or Suspend only and a uCRM client. INDETERMINATE, never 0,
  when the copy was not made, the table is missing, no application was read, or the private file could not be
  written.
- When the 405 began is NOT MEASURED; the months bound it only loosely.

**N-SP7 — uCRM's own leads holding a live service.** For Q3.
- From the full client list, paged as N-E4 does (**READ** `part-e-readings.php:155-171`), and the full services list
  (N-SP4 (b)): the number of clients with uCRM's own `isLead` true who hold a service at 1 or 3. Also the number
  whose `isLead` is absent.
- This is the flag `CustomerStanding::leadFlag` reads (`_raw.isLead`, or the index row's `is_lead`, which the index
  takes from `isLead` only: **READ** `CustomerStanding.php:46-52`, `ClientSearchIndex.php:93`). Never
  `DishNetTools`' `is_lead` (`:648`), which counts every `clientType` 1 client as a lead (F-D).
- A client holding a live service that the client list leaves out (archived, say: N-E4 found 5 code-2 clients
  missing from it, root `docs/81:4337-4338`, `:4395-4396`) has its own record read, `clients/{id}`, at most **50**
  of them,
  and its `isLead` judged the same way. The log says how many of the clients with a live service are in the client
  list, and what the records of the others say. Whether uCRM lets an archived client keep a live service is NOT
  MEASURED; this is why the records are read.
- Control: at least one client with `isLead` true, and at least one client holding a live service. Otherwise
  INDETERMINATE, never 0. The log says whether the control holds. N-SP7 is also INDETERMINATE in any of these cases:
  - either full list is incomplete (§5), or holds a row it could not read (no integer `id`; in the services list,
    no integer `clientId`, `id` or `status`);
  - the full services list leaves out a live code, whether asked by code or held by a sampled client's own answer;
  - it lacks a live row that a sampled client's own answer holds, or the live row the probe form's control returned at a
    live code the list shows;
  - it does not show a live code that asking did not settle;
  - a sampled client's own answer ((a), or (c) at a live code) could not be read;
  - a client holding a live service is not in the client list, and its own record was not read.
- NOT READ when the client list cannot be read at all, and PARTIAL when this run's limits were reached before it
  began (a limit reached while it pages or reads records makes it NOT READ or INDETERMINATE).
- The log states Q3's answer (§9) in one line:
  `Q3 (decided 31 Dec: (2) only if this counts 0 with its control holding; otherwise (1)): (2)`, then `. (2)
  means: a uCRM lead whose services cannot be read keeps the sign-up posture; (1) would mean: service mode for
  every read that fails. Nothing for you to do`; or `…: (1)`, then `. (1) means: service mode for every read that
  fails; (2) would mean: a uCRM lead whose services cannot be read keeps the sign-up posture. Nothing for you to
  do`. With `--after` it adds ` (the run before deployment settles Q3, root docs/83 §7.4 step 3: this line is for
  comparison)`, and the owner line's `Q3: (N)` is followed by ` (for comparison: the run before deployment settles
  Q3)`. Any INDETERMINATE reads (1). When N-SP7 is NOT READ or PARTIAL that line is not printed; its owner line
  ends `Q3: (1)`, with the same words after it with `--after`.
- **MEASURED earlier** (N-E4, 3 and 5 Dec): of the clients holding a code-1 service, none had `isLead` (root
  `docs/81:4335`, `:4395`). Not measured since.

### 7.2 After deployment (Uganda)

1. The Part U check, revised first. Its N-SU6 client refuses any path but `clients/{id}/services` (**READ**
   `standing-readings.php:286-301`), and the fixed code asks the filtered path, which `CRM_PATHS` already allows
   (`:92`). Its harness is run again. Expect 0 installed services reads failed or refused, and N-SU3 and N-SU4
   judged, not INCONCLUSIVE.
2. This script again, with `--after` (§7.1): the installed read on every sampled client, beside the script's copy; N-SP4
   (a) judged on the installed read; N-SP6 not run. Expect exit 0, `N-SP3 --after: … differ on none`, N-SP4 CLEAN (on
   Uganda, while uCRM still refuses 9: `CLEAN — …; code 9 refused by uCRM`, §5), its Part U line `held`, and no
   `== Part U, this script's part: NOT held … ==` after it. `N-SP2` still reads `HTTP 405`: that is uCRM's old
   per-client path, which the fix does not use, and its owner line says so.
3. The worker log over one day: `services not read` lines, by reason. Expect 0.
4. The owner opens Customer 360 for a client known to hold an Active service: that service is shown, and its status word
   is the one uCRM shows for it (Active; Q6 gives Active, Ended and Suspended for codes 1 to 3 and `code N` for any
   other, so a client holding only another code would not show uCRM's word).

Reasons differ by wrapper. The Part U check's GET-only wrappers return `[]` from `getLastError()` (`OnlyReads`,
**READ** `standing-readings.php:196`). So under them the installed read names any failed request `failed`, never
`HTTP 405`, and that check counts refusals; it never matches on the reason text. This script's client keeps each
request's own error (§7.1), so its comparison of the copy and the installed read includes `why()`. Both pass
`isConfigured()` through to the plugin's client (**READ** `:213`, `:283`, `:313`), so the new `no uCRM client`
check does not refuse them on a configured server.

### 7.3 What result means "switch Part U on"

All of these, after deployment:

- the Part U check exits 0, with N-SU3 to N-SU5 neither PARTIAL nor INCONCLUSIVE;
- every services read by the installed code answered and passed the rule;
- the control holds: at least one client with a live service is judged `existing`;
- this script with `--after` exits 0, with N-SP4 CLEAN (§5): no code missing, no cut page, a control at each code that
  exists, and "none exists" for the rest, or "refused by uCRM" at code 9 under its rule (§5); and `N-SP3 --after` agrees
  on every client ("differ on none"). Its Part U line
  then reads `held, if the log's == exit N == line below reads == exit 0 == — this run switches nothing, and Part U
  stays off: …` (the rest names what else §7.4 step 4 needs: the revised Part U check, a day of the worker's log and a
  look at Customer 360 for a client you know holds an Active service, what to say of that look (only whether Customer
  360 showed that service, and whether its status word is the one uCRM shows for it, never a name, a phone number or an
  id), and that the switch, once you are told, is Part U alone), and that line reads `== exit 0 ==`. After a signal
  taken once the readings had ended, a `NOTE: a signal (<name>) … its == exit N == line stands` line and an
  `== after a signal: … ==` line follow it; the exit stays 0. A run that ends with another exit says `NOT held` once
  more before its `== exit N ==`, with `Part U stays off`; an interrupted run, or one whose log's writing ended with an
  error, says it after its `== interrupted: … ==` line (§7.1, **Exit**). The run before deployment does not count: its
  N-SP4 judges the script's copy, not the installed read, and its Part U line says this run does not decide Part U;
- N-SU4 shows no lead or registered client told "THIS IS AN EXISTING DISHNET CUSTOMER";
- over one day after deployment, the worker log has 0 `services not read` lines (§7.2 step 3; with any other count this
  does not hold: its lines are read, by reason, and nothing is switched), and Customer 360 shows the Active service of a
  client known to hold one, with the status word uCRM shows for it (§7.2 step 4).

That is the evidence the owner needs; it switches nothing by itself. Switching Part U on is the owner's act (Part U
alone, Part E off: AC-O2 (a)). Part V needs the same N-SP4 result. Part E needs it too, and S1's rule (§3).

**2 Jan 2027 (§7.5).** With the reader as it ran (`4b80754842f1`), uCRM's HTTP 400 at code 9 made N-SP4 INDETERMINATE,
so this list could not be met on this uCRM, before or after deployment. Q11 (decided 2 Jan) lets code 9 read "refused by
uCRM" under its rule (§5); the `--after` run of §7.4 step 4 (a) uses the reader that carries it.

### 7.4 The owner's steps

1. Run the readings script on Uganda, as root, on its own (read only), from `/opt/dishnet`, after bringing the script
   there: `cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/services-path-readings.sh` (the
   same form as the fee-wording readings, root `docs/80:628`). Its last line is
   `The log: <path> — send it back with:  cat <path>`. Send the **log file** that way, never the terminal and never the
   private file. If the connection drops before that line appears, sign in again and run `date -u`, then
   `ls -t /root/dnb-sales/services-path-readings-*.log | head -1`: it names the newest log, and the date and time in its
   name are when that log was made, in UTC, the clock `date -u` shows, written without spaces (the fictitious
   `services-path-readings-20270101T162909Z.log` was made on 1 January 2027 at 16:29:09 UTC). If that is earlier than
   when you started this run (the time `date -u` shows now, less how long ago you started it), or `ls` answers
   `No such file or directory`, this run made no log: run the same command again. Otherwise look at it with `cat`: if
   its last line begins `== exit` or `== after`, send it that way (if it holds an `== interrupted: … ==` line, the log
   may not hold every reading: once it is sent, run the same command again; after deployment, with `--after` (step 4
   (a)), only when told, as its `NOT held` line says); if not, the run is still going: wait a few minutes and `cat` it
   again, and if after half an hour it still does not end that way, send it as it is. Never send a file whose name ends
   `-ids.txt`: that is the private file (step 2). If the script prints `services-path-readings: REFUSED — …`, no log was
   made and nothing in the container or the book was changed: send that one line.
2. If the log names N-SP6's private file (`/root/dnb-sales/services-path-readings-<stamp>-ids.txt`, mode 600), it stays
   on the server. It is not the log. After sending the log, open it there with `less <path>` (`q` closes it), with
   nobody else reading the screen; never take a picture of that screen or copy it into a message: carry each client
   number to the browser by typing it, or by pasting it alone into the address bar. Each line is one cancellation:
   `still live`, `not ended`, `none live`, `unread` or `not reached`, then the application id, the uCRM client id, the
   month, and what the cancel asked for: `end_service` (End service) or `suspend_only` (Suspend only). None made since
   the 405 began changed anything in uCRM (§9 Q2). Open only the lines that begin with a word N-SP6's line under
   `== for the owner ==` asks to check. A `none live` line needs nothing: its client holds no service, or only ones at
   code 2 (ended) or 5 (where End service leaves them), as far as the filtered answer shows. That answer is the one
   N-SP4 judges (§5): when N-SP4 did not read CLEAN, N-SP6's line names `"none live"` too, and those lines are opened as
   the others. If N-SP6's line is there and asks for none, there is nothing to open or report: delete the file. For each
   line to be opened, open its client by the number after the word `client` (never the application's): with uCRM open in
   the browser, keep only `https://`, the server's name and its port if it has one (for the fictitious
   `https://uisp.example.invalid:8443/crm/client/1`, that is `https://uisp.example.invalid:8443`), type
   `/crm/client/<that number>` after it, and before changing anything check that the number in the address is the one on
   the line (as the Part E readings do, `scripts/part-e-readings.php:136`; the plugin builds its links the same way,
   **READ** `lib/crm_url.php:134-150`). Never search the Clients list for the number: the list can show an account
   number that is not this id, and a search could open another client. If that page shows no client, leave it and count
   it. Otherwise look at the client's services, each with the status word and the start date uCRM shows for it. The
   cancel asked for every service of the client (**READ** `post_kyc.php:358-366`): End service for each one not at code
   5, ended code-2 ones included (§1.4, S4), and Suspend only for each one at code 1 (Active). By hand, in uCRM's words
   (Q6): for End service, end each service that is Active or Suspended; for Suspend only, suspend each one that is
   Active (the plugin itself would have set it to code 2, Ended, §1.4 S4: if you end it instead, count it as ended).
   Change nothing else. On an End service line, leave a service whose status word is none of Active, Suspended and
   Ended, and count it as one you could not tell: End service leaves code 5 alone, whose word is not recorded here (§3),
   and a `not ended` line's client holds no Active or Suspended service but at least one at a code other than 2 or 5,
   none of which Uganda showed in Dec (§5). A service that started after the cancellation's month was not there at the
   cancellation (a later re-subscription): leave it. The month cannot separate a service started in the cancellation's
   own month, nor any service on a line reading `cancelled no date`: if such a client holds more than one service, treat
   it as one you cannot tell. A service already Ended needs nothing, and for Suspend only neither does one that is not
   Active: neither is counted. For the rest, decide: do what the cancel asked, or leave it. If you cannot tell whether a
   service was there at the cancellation, leave it. This is Q2's check. Keep the counts as you go. When you are done,
   report back counts only, never an id, a name or a phone number: clients looked at (the lines you opened); services
   ended; services suspended; services you chose to leave as they are; services left because they started after the
   cancellation's month; services left because you could not tell (on an End service line, one whose status word is none
   of Active, Suspended and Ended included; on a Suspend only line such a service needs nothing and is not counted);
   clients whose page showed no client. Never paste or send the file. Delete it when done: `rm <path>`. If N-SP6's line
   asks for that check but the log names no private file (it says `NOT WRITTEN`, a wrapper line says
   `N-SP6's ids, if it wrote any, were not kept here`, or the log may be incomplete: an `== interrupted: … ==` line),
   send the log as in step 1, then run step 1 again for them. If the log names a private file but holds no N-SP6 line
   under `== for the owner ==` (the reader did not finish), open nothing and keep the file until you are told; send the
   log as in step 1.
3. Q1–Q10 were decided on 31 Dec (§9). The log of step 1 (before deployment) settles Q3: N-SP7's line reads
   `Q3 (…): (2)` only when it counts 0 uCRM leads holding a live service with its control holding, otherwise (1).
4. After deployment, once told the revised Part U check is ready: (a) this script again, with `--after`,
   `cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/services-path-readings.sh --after`, its
   log sent as in step 1; (b) the revised Part U check, with the command given with it, its log sent the same way; (c)
   §7.2 steps 3 and 4: a day of the worker's log, with the command given when you are told, its log sent the same way,
   and a look at Customer 360 for a client you know holds an Active service (say only whether Customer 360 showed that
   service, and whether its status word is the one uCRM shows for it; never a name, a phone number or an id). Switch
   nothing until you are told that all of it holds against §7.3; then switching Part U on is yours, Part U alone: Part E
   and Part V stay off (§7.3, AC-O2 (a)).

### 7.5 The first run, 2 Jan 2027 (Uganda, before deployment)

Run by the owner at 07:41 UTC, read only (installed `3dceff8`, the reader `4b80754842f1`); exit 3. Counts only. The text
sent was the terminal, not `cat` of the log: it carries the same lines, and nothing secret.

- **The requests:** 490 uCRM GETs in 51 s, the slowest 0.8 s; 0 refused by the reader, 0 not asked. 43 failed: 21 HTTP
  405 on `clients/{id}/services` (N-SP2), 1 HTTP 400 on `clients/services?statuses[]=9&limit=1` (N-SP4 (b)), and 21 HTTP
  400 on `clients/services?clientId=N&…`. By the log's counts each of those 21 is a (c) request, one per sampled client;
  at which code is not printed (INFERRED 9; not 1 or 3, since N-SP7 reads made). The reader now prints it (§5).
- **N-SP1:** all three configurations read `ucrm.json`. **N-SP5:** Parts U, E and V off; the shadow and install
  authorisation on; S6's client not built; `ai_tools_token` absent.
- **The sample:** 100 of 100 numbers read; 15 clients from the chats and 6 from the full list, 21 in all.
- **N-SP2:** HTTP 405 for all 21, as on 31 Dec. **N-SP3:** CLEAN, 21 read, the control 8 clients holding a service.
- **N-SP4:** INDETERMINATE and PARTIAL, for code 9 alone: missing none, cut 0, codes that exist 1 and 2, with a control
  at each; the full list 74 rows, at 1 (52) and 2 (22); an empty answer at 0 and 3–8; HTTP 400 at 9. Had 9 answered
  empty, the same code would read CLEAN on this data (a read-only review ran the reader's own N-SP4 lines over data of
  the log's counts). (d): `status[]=1` ignored for 7 clients, not telling for 14. So uCRM ignores the singular
  `status[]=1` with `clientId`, and §3.1's inference about `InvoiceReminders` is now **MEASURED**; it decides nothing
  (§5), and the fix filters locally.
- **N-SP7:** 510 clients read, 448 of them leads; 42 clients with a live service, all in the client list; 0 leads hold a
  live service; the control holds. **Q3 is (2)** (§9).
- **N-SP6:** 33 applications read; none was cancelled with End service or Suspend only and a uCRM client. Nothing to
  check by hand, and no private file. So the KYC cancel's false "CRM services ended." or "suspended." (§1.4, S4) touched
  no client on Uganda, as far as the book shows.
- **What follows:** Q11 (§9) and the controls of §5 went into the reader on 2 Jan 2027 (harness scenarios S161–S190,
  weakened copies R232–R292), before §7.4 step 4 (a). No re-run before deployment is needed: the fix does not wait for
  N-SP4 (§5).

## 8. Risks, and what is deliberately not changed

Risks:

- **The refusal posture keeps the measured harm's mechanism.** On any refusal, sales gives service mode, also to a
  lead (§3 S1). The fix lowers how often; Q3 decides whether uCRM's own lead flag narrows it further.
- **Past KYC cancellations may have left live, invoiced services** (§3 S4). N-SP6 finds them; the owner checks each.
- **F-109-S2, a forged KYC cancel** (§1.5, pre-existing, READ and never exercised). The day's token is printed on
  the public sign-in page, so a page on another site could make a signed-in admin's browser cancel an application:
  a stock-return record, a cash-book refund out when an amount is given, and today, on Uganda, nothing in uCRM. Once
  this fix makes the read work, an armed PATCH would also end or suspend that client's services in uCRM, and "End
  service" would rewrite the end dates of services already ended (INFERRED). So the disarm is REQUIRED (§3 S4, Q2).
  `kyc_admin_edit` has the same gap and PATCHes a client's name in uCRM (§1.5); this fix does not touch it.
- **South Sudan's PATCH may be armed today** (§4). If its per-client path answers, nothing in this fix reaches it
  until South Sudan takes the release (Q5).
- **The own-page check trusts the whole uCRM origin** (INFERRED, not tested). It accepts a POST whose
  `Sec-Fetch-Site` is `same-origin`, or, without that header, whose Origin or Referer names this host (**READ**
  `BankGate.php:124-134`). uCRM's own pages and every uCRM plugin's `public.php` share that origin, so a re-armed
  PATCH (Q2) would trust a post from any of them, not only from this plugin.
- Status coverage is NOT MEASURED (§5): Parts U, E and V wait for N-SP4. South Sudan is unread (§4).
- A client with 100 or more services is refused; none was measured near it. A page cap below 100 is assumed absent
  (§2.4). A 2xx `{}` reads as "no services".
- Behaviour on a refusal changes: `ai_tools` answers 502, staff screens say "could not be read", an `assign_kit`
  run with `--service` stops. Each is intended; each is visible.
- `CustomerAccountService`: an answer mixing own and foreign rows now gives the customer app no services, where
  today it keeps the own rows (§3.1). Only with an empty cache, and only when uCRM ignores the filter.
- A working read arms the KYC PATCH. It is disarmed, and that is REQUIRED (F-109-S2, Q2). Wrong status labels
  surface as soon as rows appear (Q6).
- The singular `status[]=` is unmeasured; the reminders stop depending on it (§3.1).
- The Part U check stops unless revised before the after-reading (§7.2). Test churn: fakes and anchors, a
  `clientId` on every fixture row, MUS3 retired and MVB6 re-aimed (§6.2).
- The readings script carries its own copy of the rule, under its own class names; one harness case holds it equal,
  and runs again at the cut (§7.1, §6.6).
- The request count does not grow: one GET per call, as today (S16 drops one).

Not changed, deliberately:

- `CrmApiClient::get()` (null on failure, `{}` read as `[]`, `lastError` never cleared); Part E's own second read
  (§2.7); the tools' "not found" at S6 and S7; the list sync `ucrm_pull_sync` (**READ** `api_crm_misc.php:245`).
- `install_auth_prefill`'s suggested set `[1, 4, 5]` (**READ** `api_install_auth.php:86`): it only pre-fills a field
  staff edit. The diagnostics' `=== 'active'` filters (`api_crm_misc.php:1619`, `:1845`).
- South Sudan win-back's ended codes 3, then 5 (**READ** `cron_maintenance.php:1215-1218`); code 2 is ended (N-V2).
  Its interaction with S5 is in §4.
- F-D, the "Prospect" Status line from `clientType` (`DishNetTools.php:648`): separate (§10).
- **F-109-S2's own fix** (§1.5): the own-page check and a fresh admin re-read on `kyc_admin_delete` and
  `kyc_admin_edit`. Recorded now, designed next, separately. This fix only keeps the PATCH disarmed until then.
- **The same-class handlers** (§1.5: eighteen lines in seven files that call `csrfCheck()` and drop its answer) and
  **the two exempt actions** whose handlers check no token (`cashbook_set_rate`, `kyc_reupload_docs`). Their own
  item, designed separately. None is claimed exploitable here.
- Each its own item: `getRawContent`'s TLS setting, `customer_360`'s missing role check, the cron's log of a name
  and phone (`cron_maintenance.php:1266`), the sibling data-report plugin's services read (not in this tree), and the
  customer app showing "no services" when the live read fails and the cache is empty (§3.1).
- `AiReplyWorker.php:637` and `:656`, whose two branches become identical (§2.6): left byte for byte.

## 9. Questions only the owner can answer

> **Decided 31 Dec 2026, every one as recommended** (the owner's answers to four questions):
> - **Q1: (a)**, a small release of its own, next, carrying only this fix and its readings.
> - **Q2:** the PATCH stays disarmed; **F-109-S2 gets a separate design next**, with the same-class handlers and
>   the two exempt actions; N-SP6 runs before the release and each listed client is checked by hand.
> - **Q3: (2) only if N-SP7 counts 0 uCRM leads holding a live service, with its control holding; otherwise (1).**
>   The readings decide it; the owner is told which.
> - **Q4 to Q10:** accepted as recommended.
>
> **Decided 2 Jan 2027:** **Q11: code 9 may read "refused by uCRM"**, under the rule of §5 (the owner's answer:
> "Count 9 as refused").

Most consequential first. Each has a recommended answer.

**Q1. Which release carries it?** The next release number is planned with other items. (a) A small release of its
own, next, carrying only this fix and its readings; or (b) inside the next planned release. **Recommended: (a).**
Parts U, E, V and AC wait on this read (§10). Payers may get the sign-up posture today, and staff screens show no
service for anyone. A small release is quick to rehearse, with its own readings. It still carries the whole
release layer (§6.5): a SAFETY.md rule, a docs/07 entry, a derived and rehearsed deploy script.

**Q2. KYC cancel: the PATCH is disarmed (required). When may it be re-armed, and are the past cancellations
checked?**
- The disarm is **REQUIRED, not a choice** (F-109-S2, §1.5). The cancel lacks the own-page check the project added
  to the Bank, Offers and sync handlers: it drops `csrfCheck()`'s answer (`post_kyc.php:280-282`). The global gate
  does not stop a forged post, which can carry the day's public token, or a skip field. Once the read works, an
  armed PATCH would let a forged post end or suspend a client's services in uCRM.
- What the PATCH does today (**READ** `post_kyc.php:363-366`): "Suspend only" sets code 2 on every service at 1.
  "End service" sets code 5 and `activeTo` today on every service not already at 5, ended code-2 ones included
  (INFERRED: their end dates are rewritten). Code 2 means ended (MEASURED, N-E1, N-V2). Whether uCRM 4.5.33 accepts a
  PATCH of `status` at all is NOT MEASURED, so "would end" is INFERRED. The admin is told "none changed; change them
  in uCRM by hand", and the form's "CRM service action" says it is recorded only (§3 S4).
- **Re-arm only when all of these hold:**
  - the cancel handler uses `post_bank.php:46`'s own-page check (the CSRF answer, not cross-site, from its own page)
    and re-reads the admin fresh (`post_sync.php:698-700`);
  - a PATCH touches live services only, codes 1 and 3, never an ended or other code; its test shows a code-2 row
    left untouched;
  - the owner has decided the codes, or uCRM's own end and suspend operations, and the scope (this application's
    service only).
  - A known limit remains: the own-page check trusts the whole uCRM origin, uCRM's own pages and every uCRM plugin's
    `public.php`, not only this plugin (§8; INFERRED, not tested).
- **F-109-S2 itself** (and `kyc_admin_edit` with it) is recorded now. **Recommended: design its fix next,
  separately**, with the same-class handlers and the two exempt actions of §1.5 as their own item. Until then the
  PATCH stays disarmed. On South Sudan the disarm arrives only with the release there (Q5).
- Past cancellations: on Uganda, every one with End or Suspend since the 405 began changed nothing in uCRM (§3 S4).
  **Recommended: run N-SP6 before the release, and check each listed client by hand in uCRM (§7.4).**

**Q3. On a refused read, what posture does sales give?**
- (1) Service mode for every refusal, as the code intends (`AiReplyWorker.php:633-634`). A lead whose read is
  refused is told they are an existing customer: the measured harm's mechanism (§3 S1).
- (2) A client whose uCRM record carries uCRM's **own** lead flag (`CustomerStanding::leadFlag`, `_raw.isLead`,
  `CustomerStanding.php:46-52`) keeps the sign-up posture on a refusal; everyone else, service mode.
  - With Part U off, the worker's sales branch does not read that flag today (it is read only on Part U's paths,
    **READ** `AiReplyWorker.php:3194`, `:3222`, `:3227`). So (2) is a small worker change.
  - With Part U on, a refusal is standing `unknown`, which Part U gives service mode by design (**READ**
    `DishNetAiBrain.php:237-238`, `AiReplyWorker.php:3187`). (2) would amend that rule for a uCRM lead too.
  - **Never** the `is_lead` behind today's "Status: Prospect, not yet a customer" (`DishNetAiBrain.php:1726`). It
    comes from `DishNetTools.php:648`, `$isLead = !empty($c['isLead']) || (int)($c['clientType'] ?? 2) === 1;`, which
    counts every residential client (`clientType` 1) as a lead. That is F-D, and why 4 paying clients were called
    "Prospect" in the run (N-SU6). It is not uCRM's own flag.
- **Recommended: (2) only if N-SP7 counts 0 uCRM leads holding a live service, with its control holding; otherwise
  (1).**

**Q4. Bring the reads already on the list path under the same rule (§3.1)?** **Recommended: yes, all of them**:
`InvoiceReminders.php:142` (a customer-facing reminder names the plan), `CustomerAccountService.php:321-331` (keeps a
row with no `clientId`; a mixed answer is then refused whole), and `tools/assign_kit.php:141`, whose `--service` run
must fail closed because `--commit` records kit ownership (its guard is skipped on an empty list, `:154`); a run
without `--service` proceeds, saying the services were not read. The South Sudan cron reminders
(`cron_maintenance.php:663`, `:953`) follow South Sudan's deployment.

**Q5. South Sudan: tenant-neutral code, deployed there only after its reading, or a per-tenant gate in code?**
**Recommended: tenant-neutral, deployment-gated**, as F-AC1. Every later release then waits for that reading there.
The disarm of S4 (Q2) reaches South Sudan only with that deployment. If N-SP2 there finds the per-client path
answering, the KYC PATCH is armed there today (§4, INFERRED); the owner may then want South Sudan's reading, or
F-109-S2's own fix, sooner.

**Q6. Fix the staff screens' status labels in the same release?** **Recommended: yes**: 1 Active, 2 Ended,
3 Suspended, and any other code shown as "code N", on every screen §3 lists, `scheduling.php:330` and
`tools/assign_kit.php:181-182` included. Otherwise ended services read "Suspended" in the Inbox header and
"postponed" in `assign_kit`'s list. Code 3's meaning is the code's own reading, unobserved on Uganda.

**Q7. Run N-SP4, N-SP6 and N-SP7 before the release, or only before switching Part U on?** **Recommended: before
the release**, in the order of §6.6: the shared read's file first, then the readings script with its copy of the
rule, then the readings, then the sites. The fix does not depend on N-SP4, but the switch-ons do; Q2 and Q3 need
N-SP6 and N-SP7; one run serves all three.

**Q8. A full page: refuse, or page with `offset`?** **Recommended: refuse.** Paging with `clientId` is not measured,
and no client was near 100.

**Q9. Drop the hyphen probe `clients-services?clientId=` from the deep-inspect tool?** **Recommended: yes.** No
other code uses it, and its answer is unmeasured.

**Q10. Measure whether the per-client path takes only POST (an `OPTIONS` request)?** It widens a GET-only reader.
**Recommended: no.** The fix does not depend on it.

**Q11. uCRM refuses code 9 (HTTP 400, §7.5): how does N-SP4 treat it?** (a) As "refused by uCRM", code 9 only, under
same-run controls (§5); (b) keep it blocking: then N-SP4 cannot read CLEAN on this uCRM, and §7.3 cannot be met.
**Recommended: (a). Decided 2 Jan 2027: (a).**

## 10. What this fix unblocks, and what it depends on

- **Part U** (`customer_standing_enabled`, off: READ in the records, root `docs/07:18147`, `:18160`).
  - Needs: its strict read (S2) to answer on Uganda. Today every such read is a 405, so N-SU3 to N-SU5 cannot be
    judged (`docs/07:18154-18155`).
  - Also needs: the Part U check revised (§7.2); the result of §7.3; the owner's switch, Part U alone (AC-O2 (a)).
- **Part E** (`existing_customer_enabled`, off: READ in the records, root `docs/07:17917`, `:18131-18132`).
  - Needs: S1's `clientId` rule, because buildContext's rows decide a send (`AiReplyWorker.php:2961`); and S2.
  - Also needs: N-SP4 CLEAN. It stays off until Part AC retires it (AC-D22; `docs/07:18131-18132`).
- **Part V** (`winback_ended_enabled`, NOT MEASURED; off by default).
  - Needs: S3. Today every client is "could not be read"; without the rule another client's rows reach the claims.
  - Also needs: N-SP4 CLEAN; the owner's switch.
- **Part AC** (designed, not built).
  - Its services row reads `clients/{id}/services` through `DishNetTools` (root `docs/82:759`): Part U's strict read,
    or AC's own on the accounts line (AC-D19, `liveServices($id, true)`). It must take the new read.
  - Also needs: Part U on. AC cannot be switched on while U is off (`docs/82:342`).

- **F-D is separate.** The "Prospect, not yet a customer" Status line comes from `DishNetTools.php:648`. This fix
  does not change it. Part U's standing line replaces it, so F-D closes only with Part U on (4 paying clients,
  `docs/07:18158`). Never use that `is_lead` for anything this fix decides (Q3).
- **What this fix depends on:** nothing in Parts U, E, V or AC; the owner's Q1; the readings before it (Q7); and,
  for South Sudan, its own reading (Q5).
