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
