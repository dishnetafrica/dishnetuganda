# 5.18.109: milestone results

Each milestone is checked as `PLAN.md` A-18 says: every section of each runner it touches, and the weakened copies of its
own sections and of the boundary sections that judge the tree through the chain of layers. Failures are compared with
`3767406` (the deployed 5.18.108) on the same runner before anything is called pre-existing.

## M0 — the release layer (`8dea443`), 19 Dec

| Runner | What ran | Result |
|---|---|---|
| `test_quote_followup.php` | ZB and YB with ZBM1–ZBM7 (first, 27 ok); then all 39 sections with QN, UB, XBM, ZBM copies | 1,437 passed, 0 failed; 32 copies caught |
| `test_quote_from_ucrm.php` | full, stopped by the 7,000 s limit | 1,701 ok, 0 failed; 340 of 368 copies caught before the stop |
| `test_catalogue_direct.php` | all sections, MI copies | 437 passed, 0 failed |
| `test_log_mask.php` | all sections, D and E-w copies | 323 passed, 0 failed |
| `test_plan_fence.php` | full | 55 passed, 0 failed |
| `test_quote_company.php` | all sections | 299 passed, 0 failed |
| `test_quote_summary.php` | full | 99 passed, 0 failed |
| `test_voice_ack.php` | all sections, VA- and VS- copies | 236 passed, 6 failed: L05, O05 and P04, a dated prune. **The same six fail on `3767406`**, line for line |

## M1 — migration 093 and section PH (`91e6143`), 19 Dec

| Runner | What ran | Result |
|---|---|---|
| `test_quote_followup.php` | PH, ZB and YB with MPH1–MPH7 and ZBM1–ZBM7 | 58 passed, 0 failed; 14 copies caught |
| `test_quote_followup.php` | A, N, FX, U, X and QY, no copies | 368 passed, 0 failed |
| `test_bank_store.php` | full | 255 passed, 0 failed (093 the last migration) |
| `test_quote_company.php` | all sections | 299 passed, 0 failed |
| `test_schema_doctor.php`, `test_migration_090.php`, `test_sl_block_retry_scope.php`, `test_sales_followup_report.php` | full | 19, 46, 86 and 57 passed, 0 failed |
| `test_migration_integrity.php` | full | 27 passed, 1 failed: "while the run that trimmed it is still recorded". **The same failure on `3767406`** |

`release/5.18.109` is fast-forwarded to M1 (`91e6143`).

## M2 — Part E, an existing customer gets one fixed reply, then staff (`91fa7bd`), 19 Dec

| Runner | What ran | Result |
|---|---|---|
| `test_quote_followup.php` | section EX, its weakened copies MEX1–MEX23 | 40 passed, 0 failed; all 23 copies caught (MEX9 re-anchored to a lintable plant; EX15 plants a v1 `cq` record Part QF recognises, so QF58's control shows Part QF's YES reply with Part E off) |
| `test_quote_followup.php` | all sections, with MEX, ZBM, QN, UB and XBM copies | 1,509 passed, 0 failed before the two fixes above; then EX 42/42 with MEX9 and MEX17 |
| `test_quote_followup.php` | ZB, YB, N, FX and U, with ZBM, QN, UB and XBM copies, after the three test re-points | 200 passed, 0 failed; 32 copies caught |
| 72 runners that load the worker, AlertService, DishNetTools, `set_config` or `sales_followup` | each in full, 900 s each | 7,685 checks ok. `test_catalogue_direct` and `test_quote_company_mutants` reached 900 s in their copies with no failure |
| the same, failures | compared with `3767406` | `test_install_authorisation` (2, an e-mail subject wrapped) and `test_voice_ack` (6, the dated prune) fail **identically on `3767406`**. Three were Part E's and are fixed, each re-pointed on purpose: `test_bot_stays_awake` (a fifth echo claim), `test_wa_send_budget` HK07 (a new send site, a reply), `test_pilot_safety` (a copy's anchor no longer unique). After the fixes: 59, 244 and 185 passed, 0 failed |

Not yet covered by section EX, to add with the parts that touch the same paths: §Y.12's alert routing cases
(owner/central/quote owner), the burst cases, form 2, the A5 dead path, `registry_unreadable`, the watchdog and E3's
per-sender cases. They are listed in docs/81 §Y.12 and stay owed before the cut.

`release/5.18.109` is fast-forwarded to M2 (`91fa7bd`).
