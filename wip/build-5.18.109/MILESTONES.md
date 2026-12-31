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

## M3 — Parts V and U (`51d0897`, `71d1546`, `73e609f`, `162f47f`), 19 Dec

**Part V** (root docs/81 §Z.1): `lib/WinBack.php` behind `winback_ended_enabled` (off: no uCRM request); ended means
status 2, checked on each row; the list read in pages of 500, at most 40, a repeated first page stops it; the client's
other services read strictly (a failed read skips, unclaimed); still a customer when another service is not 2 or 5; an
archived client skipped, unclaimed; one message per client, the latest named, the client's other status-2 services ended
within 10 days claimed with it; one counts line, no phone, no name. **Part U** (§Z.2): `lib/CustomerStanding.php` (new),
`customer.standing` in `BrainContext::CONTRACT`, the brain's posture (former: U1), one CUSTOMER line and the support
status words, each only with a standing present; the worker's strict read on sales and support, `unknown` on accounts, the
kept sales input, Part E taking U's strict list as decisive, and the recompute after Part E's check.

| Runner | What ran | Result |
|---|---|---|
| `test_quote_followup.php` | section VB, copies MVB1–MVB12 | 36 passed; all 12 caught |
| `test_quote_followup.php` | section US, copies MUS1–MUS14 | 65 passed; all 14 caught (US12 added after: in the full run below) |
| `test_quote_followup.php` | every section, with MVB, MUS, MEX, NM, XBM, UB, QN and ZBM copies | **1,678 passed, 1 failed**; 126 copies caught. The failure was MEX6's copy, whose anchor Part U changed (Part E's C5 line); re-anchored on purpose (`162f47f`), then EX01 with MEX6: 6 passed, caught |
| `test_reminders_one_path.php` | in full | 94 passed, 0 failed (its win-back harness switches Part V on, status 2; section 13's two copies still caught) |
| 78 runners that load WinBack, the worker, the brain, BrainContext, CustomerStanding, DishNetTools, ExistingCustomer, ShopBotPayload, `set_config` or `sales_followup` | each in full, 900 s each | 0 failed except `test_install_authorisation` (2, identical on `3767406`); `test_quote_company_mutants` reached 900 s in its copies with no failure, as at M2 |

Re-pointed on purpose: the reminders harness (switch on, status 2), NA17 (switch on, status 2 rows; its no-configuration
run is now "off"), MEX6. Not changed, unlike §Z.1.4's list: `tests/fixtures/fake_ucrm_notify.php` (section VB pages with
its own fake, which honours limit and offset). Owed before the cut (task #39): VU-30's fee-total case for the recompute.
Moved with Parts N and L (A-19): §Z.2.3's exit (b) cases.

`release/5.18.109` is fast-forwarded to M3 (`162f47f`).

**Next, by the owner's O-8 (A-19): Part FW**, then the release of E, V, U and FW.

## M5 — Part FW and O15 (`2ccb198` … `8730577`, seven commits), 19 Dec

**Part FW** (root docs/80 §FW.3, built as §FW.9 records): the quotation line "All prices are inclusive of all taxes." and
one assistant sentence for the three tax settings and the code defaults ("Kit prices are inclusive of all taxes. Each kit
also has a one-time Regulatory Fee, paid on top of the kit price."; `FEE_NOTE` retired), the kit note's duplicate guard
(the block's effective tax line, the full-block flag), Support Charges withheld from the copy on Uganda (`withheld` in the
catalogue; `FeeProducts::withhold` before the split; the feed, the tools API, the import, the staff reports), the
follow-up scan's strip of the plugin's own old sentences on Uganda (`threadText`'s `$uganda`, `ownRows`), the prompt's two
declared replacements on Uganda, the Knowledge Base seed (FEE_REGULATORY and three rows reworded), `set_config`'s helps,
the template's clause 2 and `pdf_template_doctor`'s clause check. **O15**: plans left out by id (`ai_plan_exclude_ids`).
Every hunk carries its marker; the layer declares every file.

| Runner | What ran | Result |
|---|---|---|
| `test_quote_followup.php` | section FW, copies MFW1–9, MFW18–20, MPX1–6 | 55 passed; all 18 copies caught |
| `test_quote_followup.php` | the strip's copies MFW35a–g with MQF29 and MQF38 | 45 passed; all caught |
| `test_quote_followup.php` | QB with MQF1–7, 18, 19, 43, 46, 56 | 115 passed; all caught |
| `test_quote_followup.php` | every section, with the MFW, MPX, MQF, XBM, UB, QN, NM and ZBM copies | **1,813 passed, 0 failed; 160 copies caught** |
| `test_quote_tax_line.php`, `test_kit_tax_note.php` | in full, with their copies | 36 and 89 passed; 5 and 14 copies caught |
| `test_sales_numbers.php` | in full | 164 passed, 0 failed after G's anchor fix (`8730577`): 6464204's brain carries "same amount in opposite directions." inside a longer string |
| `test_total_to_get_connected`, `test_knowledge_seed`, `test_airtel_money`, `test_quote_summary` | in full | 73, 45, 58 and 102 passed, 0 failed |
| 92 runners that name a file M5 changed (any of 24 file names) | each in full, 900 s each | **6,147 checks ok.** Non-zero exits: `test_install_authorisation` (2), `test_cli_data_dir` (9) and `test_mail_quote` (1, an e-mail subject wrapped) — **each fails identically on `3767406`**, run beside it; `test_quote_company_mutants` reached 900 s in its copies with no failure, as at M2 and M3. `test_bot_stays_awake` and `test_wa_send_budget` print the word FAIL inside passing lines (logged text) |

**The root tools** (§FW.9.3), each with its harness: `fw-wording` 73/0 (S13: the readers' copies of the two amount
patterns equal FA_RE and FW_RE), `fee-amount` 74/0 (its scripts refuse on 5.18.109), `qf-wording` 34/0,
`fee-wording-readings` 304/0 (S30, R28, R29; on the 5.18.109 tree only the four expected Knowledge Base lines differ),
`ai_check` against the four plugin tests that read it (on 5.18.109 and on 5.18.108), and the part-e-readings rehearsal in
scratch on 5.18.107, 5.18.108 and 5.18.109 (10 weakened copies caught).

The restart-safe series `m5-wip.mbox` holds the seven commits (`5567ced`'s message said eight; it is seven).

`release/5.18.109` is fast-forwarded to M5 (`8730577`), locally (a release branch is pushed only on the owner's word);
`wip/release-5.18.109.patch` is `git diff 3767406 release/5.18.109` again (79 files).

**Next:** the cases owed before the cut (task #39; drafted on `wip/5.18.109-y12`, with three fixes to Part E where its
code departed from root docs/81: D1, D2, D3), then the release cut of E, V, U and FW.

## #39 — the cases owed before the cut: §Y.12 and VU-30 (`be1dcda`, `dfcaea8`, `e13b216`, `f77eac4`), 19 Dec

**Part E's owed cases** (root docs/81 §Y.12): EX18–EX28, EX27b and EX40–EX44 for the alert routing (owner, central
number, quote owner), Part K on and off, the burst, form 2, `registry_unreadable`, A5's dead path, the watchdog and E3's
per-sender vectors, with copies MEX24–MEX46. **Part U's VU-30** (§R.4): US13–US14, with copies MUS15–MUS16. Mapping
them found three places where Part E's code departed from §Y, each fixed to match it: **D1** (§Y.3 A4) the two rows that
release and retry mark the chat before they throw; **D2** (§Y.7) with a live quotation every alert copy names its
reference; **D3** (§Y.7) the central number is compared in international form, so one handset saved two ways gets one
alert. EX42 reads the alert's real ledger row and probes a row of that shape in a fresh book, because the ledger is
append-only (migration 089); EX27b calls A5 directly, because D1 makes the failing attempt mark the chat itself.

| Runner | What ran | Result |
|---|---|---|
| `test_quote_followup.php` | sections EX and US, and the new copies MEX24–MEX46, MUS15–MUS16 | EX and US pass; all 25 new copies caught (MEX38 re-pointed to EX27b) |
| `test_quote_followup.php` | every section, with the MEX, MUS, MVB, XBM, UB, QN, NM and ZBM copies (on `dfcaea8`) | **1,836 passed, 1 failed; 145 copies caught.** The one failure, L05, is below |
| `test_master_104.php` | in full, with its copies, after `e13b216` | 60 passed, 0 failed; 13 copies caught. L05 then 3 passed, 0 failed |
| `test_quote_followup.php` | section ZB after `f77eac4`; then ZB, YB, N, FX and U with the ZBM, QN, UB and XBM copies | 21 passed, 0 failed (80 declared entries); then **200 passed, 0 failed, 32 copies caught** |
| 43 runners that name `AlertService`, `AiReplyWorker` or the existing-customer path | each in full, 900 s each | **2,771 checks ok.** One non-zero exit: `test_wa_send_budget`, HK11 (3 lines), below |

**L05 / D03 (fixed, test only, `e13b216`).** L05 runs `test_master_104.php` sections B and D. D03 compares
`cron_status --all` on the judged tree with 221c9dc's, over one data dir, and masked only the header's `(Ns ago,`. Each
row's "last run" column is the same clock, so a second run landing in the next second read `61s` against `60s`. A scratch
probe showed it: runs 1.2 s apart differ only in that column, and with no gap they match. With the widened mask they
match, and a planted change to the `at` column, the state or `every` is still caught. Present since 5.18.104 (`994d660`).
The layer declares the file (`f77eac4`); without that, ZB01, ZB04 and ZB07 fail, which is the control.

**`test_wa_send_budget` HK11 (not changed; the clock).** The sweep ran at 00:11 on Sunday in Kampala. HK11's daily list
claim answered `window` (the send budget's 08:00–20:00 Kampala, never Sunday, on the real clock), so its two controls and
HK12's L-ON reading fail. **Identical on `3767406` and on `8730577`, run beside it at the same hour**; the same runner
passed in M5's sweep by day. The release suite must run it inside the send window.

`wip/5.18.109-next` and `release/5.18.109` are fast-forwarded to `f77eac4`, locally; `wip/release-5.18.109.patch` is
`git diff 3767406 release/5.18.109` again (80 files). The restart-safe series is `y12-wip.mbox` (four commits after
`8730577`).

**Next:** the release cut of E, V, U and FW.

## The cut — cut 1 (`d8aa5ce`), 20 Dec

One commit on `3767406`, its tree byte for byte `fa59fd5`'s: 89 files (72 changed, 17 added), ZB 22/0, the seven quick
pin runners 921/0. Then the cut-1 check, root docs/81 §R.5: every runner that reads a revert layer or carries a version
pin, each alone, whole, with its weakened copies.

| Run | What ran | Result |
|---|---|---|
| `cut109/layer.sh`, 04:22–06:19 UTC, under `ulimit -v 6000000` | bank_boundaries, cashbook_physical_list (and its mutants), catalogue_direct, log_mask, quote_agent_copy, quote_company (and its mutants), quote_followup | 0 FAIL, except `test_catalogue_direct` 533 ok / 10 FAIL — node cannot start under the limit, so its browser cases did not run (§R.5). quote_from_ucrm was cut short by the 09:01 restart |
| `cut109/layer2.sh`, 09:02–11:59 UTC, no limit | catalogue_direct again, quote_from_ucrm, quote_summary, sales_followup_tool, sales_numbers, voice_ack, voice_switches, wa_offers | catalogue_direct **526 / 0**; quote_from_ucrm 1,729 / 0; sales_followup_tool 394 / 1; voice_ack 336 / 6; the rest 0 FAIL |
| the two failing runners on `3767406`, 14:05–14:14 UTC | sales_followup_tool, voice_ack | **the same seven lines**: 394 / 1 and 336 / 6 |

**16 runs, 8,522 ok, 7 FAIL — the cut holds.** The seven FAILs are the known classes of root docs/77 §QF.14.1:
- CK12 is the time class: the send window is shut all Kampala Sunday;
- L05, O05 and P04, two lines each, are date-aged fixtures.

**Binding, learnt here:** no run that drives a browser sets `ulimit -v`.

**Measured on the cut** (partB's MEASURED, `c0f0ff6`): `measure109.sh` finished at 14:02 UTC. Its control, 3767406, gave
5.18.108's values of 14 Dec, and the pin gave the same five:
- the UG and SS signatures, and the assistant-off probe for both tenants;
- T1 548/0 and T4 20/0/0.

**The repair's rehearsal** (`scripts/harness/repair-093/run.sh`, root docs/81 §R.6.5): the first run, 14:03, was not a
result — the repair's deploy guard matched the drafting agents' shells, and S3's plant met migration 027's broken view.
The second, 15:20, found three faults in the harness itself (S2's expected count, S8's reading across rebuilds, and a
W1 that two layers masked). After the fixes, two runs alone: **79 passed, 0 failed, 7 of 7 copies caught**. The repair's
review is still owed.

**The derivation** (`wip/derive-5.18.109/`): fourteen parts and keepcheck109, drafted read-only by agents in five
rounds and installed byte for byte, with three asserted changes of mine (partA's and partB's three product names
described; partR's one narrowed refusal; partH's D9 comment). Derived twice at 20:09–20:29 UTC, **byte-identical**:
18,329 lines, sha256 `d0392d21…c267`, 361 edits, every rule and weakened copy of partZ (34 rules, 117 copies) and
keepcheck109 (10 rules, 201 copies) as designed. Interim: PERSONA awaits the rehearsal's measurement.

**The machine restarted three times on 20 Dec** (09:01, 14:01, 19:01 UTC); each killed the suite's scheduler, and it
was started again each time (now pid 485).

**Next:** the release suite's two passes (Mon 21 Dec, from 00:00 UTC, outside the Kampala Sunday); the derivation
review; the rehearsal.

**The suite, 21–27 Dec: no pass has completed yet.** The machine restarted at 00:01:45 UTC on 21 Dec, just before the
scheduler's 00:00 start, so E1 was started by hand at 00:02:03; it was cut again at 01:14 UTC, with no FAIL of its own
before the cut. The restarts came every five hours (09:01, 14:01, 19:01 and 00:01 UTC, then 13:01 on 27 Dec), and one
pass takes about six (5.18.108's E5 and E6), so a pass can never finish in one go. **The suite is therefore made
resumable** (`wip/build-5.18.109/suite/suite_resume.sh`, a copy of the scratchpad's): tests/run.sh's own loop — every
test_*.php in its glob order, each with a ConfigVault of its own — with each finished file recorded with its exit code,
so a run after a restart skips the files done and runs the one a restart cut short again from its start; the log
marks where the pass resumed. Tested on a fake tree: a whole-group kill mid-file, then a resume, completes the pass with
the cut file run once whole. `sched2.sh` starts E1 then E2 from Sun 27 Dec 21:00 UTC (Kampala Monday 00:00), and an
hourly check-in starts it again after any restart.

**E1 started at 21:00:01 UTC on 27 Dec, and the first real stop showed a defect.** At 21:04:44 the tracked task that
keeps the machine awake reached its two-hour limit and was stopped, and E1 with it, 19 files in. The fake-tree test
had not caught it: the old trap on TERM removed the vaults and then *let the loop go on*, so `test_bank_screen.php`,
the file running, was recorded done with **rc 143**, and the resume at 21:05:41 skipped it. **Amended** (the runner's
header says how): INT, TERM and HUP now exit before anything is recorded, and a file whose last record is 129, 130 or
143 runs again on the next resume; 137 stays a result, since a SIGKILL on its own may be the kernel's. Tested on a
fake tree, with a TERM to the whole group in the middle of a file and a stale 143 record: nothing was recorded for the
cut file, and the resume ran both again and ended rc 0. Installed by rename, so the E1 run in progress keeps the old
copy. The next stop (the tracked task's limit, about 23:05 UTC) resumes with the new one, which runs
`test_bank_screen.php` again. **E1's record is not read for the release until that file's last record is a real
result.**

**The 23:05:41 stop, as expected, still ran the old runner, and showed its defect again, worse.** It recorded
`test_quote_from_ucrm.php` as rc 143, then ran `test_quote_pdf_token.php` (rc 0) *after* its trap had removed the vault
folder, then died, leaving `test_quote_summary.php` running with no parent. I stopped that process (it was this run's).
`test_quote_pdf_token.php` was marked by hand to run again (a record `rerun`, with a line in the log saying why), which
the runner now accepts. The resume at 23:06:24 is the first under the fixed runner: it runs `test_bank_screen.php`,
`test_quote_from_ucrm.php`, `test_quote_pdf_token.php` and `test_quote_summary.php` again, in their order.

**E1 complete, 28 Dec 01:27:56 UTC** (started 27 Dec 21:00:01, resumed at 21:05, 23:06 and 01:06 after each tracked
task's limit; the tree clean before and after, commit `d8aa5ce`). By each file's last record: **317 files, 24,732 ok,
16 FAIL**, in seven files:
- **5.18.108's known 13** (root docs/77 §QF.14.1, E5/E6 line for line): the seven container-only checks
  (`test_install_authorisation` ×2, `test_mail_quote`, `test_migration_integrity`, `test_secure_file` ×3) and
  `test_voice_ack`'s six date-aged lines (L05, O05, P04, two each).
- **Three more, one cause:** `test_cashbook_physical_list`'s control *"both the maintenance and the daily-report reads
  hold cash and not-cash rows"* read the daily report empty (`got [true,["cash","noncash"],[],true]`), and
  `test_cashbook_physical_list_mutants`' two lines fail because they first run that test. The test plants its rows on
  Kampala dates (`date_default_timezone_set('Africa/Kampala')`, :117), but its reader (:657-658) takes today and
  yesterday under PHP's default zone, UTC; from 21:00 to 24:00 UTC the two dates differ. E1 ran it at about 21:1x UTC
  (Kampala Monday 00:1x). **E2 passed it at about 01:50 UTC**, both files 0. This is a time class of the test, not
  the cut's; §R.5 names it only once `3767406` is shown to fail it in the same window, so both commits run it alone
  inside 21:00-24:00 UTC on 28 Dec, after E2 has ended.
- **Named, 28 Dec 22:02–22:07 UTC** (`cut109/cashbook_window.sh`, after the cut-3 check, each file alone): `3767406` and
  `d8aa5ce` failed the same three lines — 495 ok / 1 FAIL and 4 ok / 2 FAIL on each (the mutant runner stops at its
  failed control). A time class shared with the live release.

**The two-hour limit, worked around (28 Dec 05:07 UTC).** Each tracked task's stop (03:06 and 05:06 in E2) was clean
under the fixed runner, but each cut the file running: at 05:06 `test_quote_from_ucrm.php` (about two hours alone) had
run 65 minutes. From 05:07 the runner runs **detached** (`setsid nohup … sched2.sh`, its own session), and a separate
tracked task that only sleeps while the runner lives keeps the container awake (it stayed up from 27 Dec 19:04 under
tracked tasks). The keepalive's limit kills only its sleep; it is restarted, never the runner. A container restart
would still kill the detached runner; the resumable runner covers that case as before.

**E2 complete, 28 Dec 07:12:18 UTC** (started 01:27:56, resumed at 03:06 and 05:07; the tree clean before and after,
commit `d8aa5ce`). By each file's last record: **317 files, 24,778 ok, 13 FAIL — 5.18.108's known 13, line for line as
E1 had them** (the seven container-only checks and `test_voice_ack`'s six date-aged lines). `test_cashbook_physical_list`
read 496/0 and its mutants 49/0. Every other file reads the same counts in both passes; the 46 checks between the two
totals are those two files alone (`wip/build-5.18.109/suite/classify.py`, each file's last record; its output for both
passes is `E1E2-summary.txt` beside it, and E1's 13 other lines `diff` empty against E2's). The declared readings agree in both
passes: ZB01 exactly the 89 declared entries against `3767406` and ZB04's control (1,487 files kept), YB01 the 52 against
`771a3c1`, `test_log_mask` D1 the 49 (89 files).
- **What ran beside the passes, stated.** No test file, rehearsal or deploy script ran beside either pass. Read-only
  review agents did (the rehearsal drafts' rounds 3 and 4, during E2: syntax checks and in-memory php/node checks), and
  during E1, from about 23:10 to 00:45 UTC, the F-AC1 drafts' own checks (php CLI in the scratchpad: no server, no
  database, no file the suite reads). No line failed in either pass that is not on the lists above.
- **Leftovers, stopped and removed.** After E2, five `php -S` servers of the passes were still running: two of
  `test_customer_pwa` (one per pass, started 21:28 and 02:18 — the leak E4 to E6 recorded) and the three stand-ins of the
  `test_quote_summary` run the old runner orphaned at 23:05 (`fake_ucrm_kyc.php`, `fake_evo_server.php` and its router).
  Each was stopped by its pid at 07:13 UTC, its command line read first. Four `/tmp` folders of cut runs
  (`dn_quotesum_16488`, and the `qfu-`/`qc99m-` folders of the runs cut at 23:05, 03:06 and 05:06) were removed by name,
  none held by a process. The suite's usual test leftovers (111 `/tmp` entries since 27 Dec 21:00) are left, as on any run.
- **Still open: E1's three cashbook lines.** They are classified only by the same-window check: both commits, each
  alone, inside 21:00-24:00 UTC tonight (`cut109/cashbook_window.sh`, 21:05 UTC). If `3767406` fails the same control in
  that window, they are a time class of the test and §R.5 names them; if it passes where `d8aa5ce` fails, the release
  stops.

**The rehearsal's development trial started at 07:14:47 UTC** (`seq109.sh dev`, detached, on the interim script
`ca28f68f…`; `RH109_HOME=/home/user/rh109`): part 2's six steps, which it stops after (the measuring run is by hand).
The harness and machinery were committed in place first (`5e16682`: `scripts/harness/deploy-5.18.109/`,
`wip/rehearsal-5.18.109/dev/`, byte for byte the drafts), and the chain's worktree `/home/user/t108` was moved to a new
local branch `wt-rh109` there, clean; the snapshot's clone (`6cbd536`) is its ancestor, so it can fast-forward. Four
superseded 5.18.108 development-trial keeps (6.4 GB, scratchpad) were deleted for room; 26 GB free at the start.
- **Round 5 (`d50e266`).** P2.1's first attempt failed 108-pre4 and 108-pre6 (and their primes): 5.18.107's
  `--after-only` said the checkout had 4 locally edited tracked files. The cause was the clone, forwarded to the
  branch's tip, where `246a725` retired four wording wrappers that 5.18.108's own harness copies back from `3302c88`.
  A part-2 step now forwards the clone to 5.18.108's record commit `bb8420c`, asserting that those wrappers and the two
  deploy scripts are what part 2 needs. P2.1 was re-tried (`--retry P2.1`, the first attempt's records kept as
  `retried-1`), and the sequence relaunched at 07:36:51 UTC.
- **Part 2 passed** (07:37–09:50 UTC): P2.1 195, P2.2 71, P2.3 76, P2.4 89, P2.5 55, P2.6 32 — **518 passed, 0
  failed** of their own, 4,069 and 3 with the chain's (its own 3). One process of this session (a read-only agent's
  shell) ran beside P2.3 at 09:09; development finalizes that step, and a record would not.
- **PERSONA measured; the script committed.** The first measuring run (09:51 UTC, from P2.6's snapshot) measured RD16's
  value. It also failed four of the harness's own checks, each on an expected value written wrong in the harness: wleft108
  prints `0:1`, never `none`; 108's numbers are never literal, so infra j's control is 106's range; and `grep -c` had
  counted two commands on one line. Fixed in round 6 (`06c9eee`); the second run (09:55 UTC) read **4,136 passed, 3
  failed, 0 since 5.18.109's own sections**. `persona109.py` recorded it in partT, and the script was derived twice
  without `DERIVE_ALLOW_EXPECTED`. Both runs are byte-identical and equal the interim build, `ca28f68f…`, 18,404 lines.
  The script is committed as `scripts/deploy-5.18.109.sh` (root docs/81 §R.6.6). Next: the sequence resumes at 109.0 on
  the committed script, then A1–Z as build step 3 drafts them.
- **The rehearsal found a real defect (round 3 of the derivation).** Step 109.0 on `948eefe`'s script (10:17–10:20
  UTC): 74 passed, 8 failed, every failure the first `--check`'s NO-GO at QF-G1. `qf_php` passed `QF_PHP` (139,711
  bytes in 5.18.109, against 5.18.108's 88,589) to `php -r` as one argument, over the kernel's 131,072-byte limit;
  `execve` refused it ("Argument list too long"), so nothing ran. On the server stage A would have stopped the same way,
  having changed nothing. Fixed: `qf_php` feeds the program on standard input (partFW C19), partZ's Z35 refuses any
  program that size as an argument (three weakened copies), and keepcheck109's K6 requires the new form. Derived twice,
  byte-identical, `464dad5d…`, 18,407 lines; recommitted (root docs/81 §R.6.6). Next: 109.0 again (`--retry 109.0`).
- **The second real defect (round 4), and a harness gap (round 7).** 109.0 again (10:56–10:58 UTC): the `--check` now stopped
  at QF-G3, `existingCustomerTurn` unclassified. HK07's send-site table was 3767406's, never re-read from the pin's
  `tests/test_wa_send_budget.php`. Fixed by partEVU C11: the table is read off Git, its change asserted to be Part E's one
  entry, and the scan, count and handle controls asserted to be the pin's. A hash sweep found no other stale carried value.
  The step's other `--check` stopped at A14: the sandbox lacked the quarantine `--check` the owner ran after 5.18.108
  (root docs/07, `f28c1ce`). 109-pre0e now runs it (`08926a5`). Tried by hand on a local throwaway commit (never pushed):
  109.0 **83 passed, 0 failed**. Then derived twice, byte-identical and equal to the tried copy, `1dc0e4e6…`, 18,409 lines.

**Review 1 of the derivation** (root docs/81 §R.6.6): 19 findings, none refuted; fixed in cf6d4e2 (derivation) and
2a59ae0 (the repair tool). The fix check (`wf_0243f961-110`): 12 of the 14 derivation findings fixed, S1 and S6
partly; six new minor findings N1–N6 in the derivation and two in the repair tool. **The second round** (`5ef1c8e`)
fixed them; the derivation derived twice byte-identical (`ca28f68f…`, 18,404 lines, partZ 136 copies, keepcheck109 201),
and the repair harness, run alone twice, read **275 passed, 0 failed, 13 of 13 copies caught** (root docs/81 §R.6.6).

## M6 — F-AC1, the balance sign (`c4eafbd`, `3811be0`), 28 Dec

The owner answered AC-O15 on 28 Dec, *"Inside 5.18.109"*, and approved F-AC1's three new texts as drafted (root docs/82
§AC.16). **What it fixes:** on this uCRM a negative `accountBalance` is what the customer owes, and eight places read it
the other way round; a balance uCRM could not give read as clear (F-AC11). One rule, `lib/BalanceSign.php`, now decides
owes, in credit, clear or unknown, and the eight readers use it. It is not tenant-gated: South Sudan takes 5.18.109 only
after N-AC18 has read its sign there.

- **The fix is `wip/f-ac1/v4`:** v3 with its markers re-pointed from 5.18.110 to 5.18.109, and the seven lines of its
  test that named 5.18.109 re-pointed to 5.18.108; proved to differ from v3 in nothing else, file for file. v4's round 2
  then adds one marker comment line (`wip/f-ac1/v4/edits.txt`), applied as `3811be0` (below).
- **The release layer:** `R109_MARK` admits root docs/82; `R109_DECLARED` gains the 16 new files and extends the reasons of
  `lib/DishNetTools.php` and `lib/DishNetAiBrain.php`; SAFETY.md's 5.18.109 entry names F-AC1 on both tenants.
- **Checks before the cut:** `test_balance_sign` 224/0; the three amended tests (`test_ai_brain`, `test_brain_customer_tools`,
  `test_customer_data_tools`) 153/0, 110/0 and 72/0; `test_staff_jobs_south_sudan` 52/0. Sections ZB and YB with their
  copies first read **798 passed, 5 failed**: the "4" branch's line in `lib/WaAutoReplyService.php` had moved, and a pure
  deletion carried no marker. Round 2 (`3811be0`) puts a marker comment where the line was; then **803 passed, 0 failed**.

## The cut — cut 2 (`d351a5b`), 28 Dec

Cut 2, `d351a5ba59990f8631aeeb27d6b46d489b88558c` (13:26 UTC), is one commit on `3767406` with `3811be0`'s tree: **105
files** (cut 1's 89 and 16 more), cut 1's author date, and cut 1's message with F-AC1's clause. Cut 1 is kept as
`refs/keep/5.18.109-cut1`; `release/5.18.109`, `refs/keep/5.18.109-wip` and `wip/release-5.18.109.patch` moved, locally
(root docs/81 §R.5).

- **The cut check** runs alone from 13:29 UTC in its own worktree: the layer-reading and version-pinned runners and F-AC1's
  own, each alone, the browser-driven three without `ulimit -v`.
- **The derivation on cut 2** (`d2468fe`, `0de817e`): the parts refused, one claim after another, until each claim F-AC1
  made false was rewritten and asserted from Git again — the counts, the Inbox note, "South Sudan unchanged", the masked
  lines in `lib/WaAutoReplyService.php`, and the rollback statement, which now says F-AC1's readers come back backwards.
  Interim result 18,448 lines, `0177b4fd…`. PERSONA is interim again: cut 1's measurement does not stand for cut 2's tree
  (root docs/81 §R.6.6).

**Next, each alone:** the cut check's end; `measure109.sh`; the PERSONA measuring run; the derivation twice without
`DERIVE_ALLOW_EXPECTED`; the rehearsal from 109.0; the suite's two passes. *(Superseded by cut 3, below. Besides PERSONA,
partB's five MEASURED values were interim too: they were measured on cut 1, so `measure109.sh` runs again on the cut.)*

## The review of cut 2, and M7 (`03f20a1`, `0fb0796`), 28 Dec

**The review** (six lenses, each with an adversarial verifier, then a critic; root docs/81 §R.6.6, *Round 4*): no check
of the deploy stops or misjudges on cut 2. Confirmed: the summary still described cut 1, the rollback statement named
half of what comes back, the copy window was a real risk (a fatal on the staff Inbox's poll path, then V4), and F-AC1's
unread hand-over also filed a job for the field engineer and WhatsApped him (FAC1-CODE-01).

**The owner's answer: *"Fix it in 5.18.109"*** — the accounts alert only. **M7:** `alertStaff()` and `handToAccounts()`
take `$fieldJob`, default true; only the unread path passes false, so "4" and every other alert stay as they were. The
test runs the older path's turns against a fake uCRM on 127.0.0.1 and a fictitious engineer: an unread balance files no
job and sends him no WhatsApp, "4" files one and sends one (the control). An independent review of M7 found no blocker;
its round 2 (`0fb0796`) makes the test fail closed when the fake does not start, stops the fake on any exit, and fixes
the texts. Checks: `test_balance_sign` 236/0; `test_quote_followup` ZB+YB 803/0; `test_ai_minimal_context`,
`test_guard_blocks_send`, `test_payment_details`, `test_plan_fence`, `test_price_check_plain` and `test_log_mask` 0
failed.

**The derivation's round 4** (`05512f1`), drafted by a second workflow and corrected for M7: the summary names F-AC1;
the rollback statement names both directions; the copy window is closed (`cw_place`: the three added lib classes
placed first, each by its pinned sha256); a stage-A note reads the older auto-reply's switches. Interim on cut 3: 18,533
lines, `c9aa563e…`.

## The cut — cut 3 (`3dceff8`), 28 Dec

Cut 3, `3dceff8434995ee2d423ca6ac031d4074ee25e49` (18:07 UTC), is one commit on `3767406` with `0fb0796`'s tree: **105
files**, cut 2's set, four of them changed by M7. Cut 2 is kept as `refs/keep/5.18.109-cut2`; `release/5.18.109` and
`refs/keep/5.18.109-wip` moved, locally; `wip/release-5.18.109.patch` is the diff of 3767406 and cut 3; M6 and M7 are
saved as `wip/build-5.18.109/m6-m7-wip.mbox`. The cut-2 check was stopped at 17:08 UTC: all green so far but
`test_voice_ack`'s six date-aged failures, and every runner runs again on cut 3. The cut-3 check (`cut3check.sh`: cut
2's list and the five other tests that load the WhatsApp service) runs from 18:07 UTC.

**The cut-3 check: the cut holds** (18:07:56–21:53:45 UTC, `cut109/cut3check.sh`, each runner alone, the tree clean
before and after). It read 30 runners, **9,664 ok, 6 FAIL**: `test_voice_ack`'s six date-aged lines, and `3767406`
fails the same six in the same hour (21:55 and 21:57 UTC, 336 ok / 6 FAIL on both). Its runners:
- `test_balance_sign` 236/0;
- `test_quote_followup` 2,461/0;
- `test_quote_from_ucrm` 1,729/0;
- `test_catalogue_direct` 526/0, without `ulimit -v`.

**The cashbook check** (22:02–22:07 UTC) named E1's three lines a time class; see E1 above.

**`measure109.sh` on cut 3** (22:14 UTC): the control `3767406` as on 14 Dec, cut 3 the same five values (T1 548/0,
T4 20/0); partB's `MEASURED_ON` moved to cut 3.

**PERSONA on cut 3** (22:29 UTC, from P2.6 on interim build 5): RD16's value, PHP 8.3.6. The run read 4,137 passed and
3 failed, the chain's 3, none since; `persona109.py` recorded it in partT.

**`scripts/deploy-5.18.109.sh`, derived on cut 3 twice without `DERIVE_ALLOW_EXPECTED`** (22:31–22:48 UTC): byte for
byte the same, `2f1c7e04…`, 18,535 lines, 377 edits. keepcheck109 (201 copies, 32 controls), the folder check, `bash -n`
and the 748 registered texts hold. It replaces cut 1's `1dc0e4e6…`.

**Next, each alone:** the rehearsal from 109.0 (N11p–N11r included); the suite's two passes on cut 3.

## The rehearsal (`scripts/harness/deploy-5.18.109/`), 28–30 Dec

The whole account is root docs/81 §R.6.7. In brief: the record ran all 28 steps on the committed script `2f1c7e04…`
(cut 3's); the development trials ran part 3 on it, with part 2's records carried from 28 Dec 07:37–09:50 on the
interim build `ca28f68f…` (above).

- **Development trials on cut 3's script** (28 Dec 22:51 UTC – 29 Dec 17:41 UTC, `seq109.sh dev`): **fourteen findings,
  R7-1–R7-14 — thirteen harness defects and one behaviour of the script (R7-13); no script defect.** Each defect was
  fixed and committed before the next trial. R7-13: the printed put-back's two checkouts (no `-q`) print 5.18.108's
  release subject in two lines git writes, and the harness exempts exactly those two lines (FIXTURES F1 (a)). The
  exemption is the owner's to accept, or a later release makes both checkouts `-q`; the script is final for 5.18.109.
- **The review of R7-1–R7-13** (two read-only reviewers, each with an adversarial verifier): no vacuous check among
  R7-1–R7-12; in `ea0e05e`, six confirmed findings fixed and R7-13 reclassified as above.
- **The closing pass** (29 Dec 11:28–17:41 UTC, from 109.0 on `ea0e05e`): 5,360 passed, 4 failed — the chain's 3, and
  109-N41c's last field, R7-14: its path was built from `DATE_TS98`, which is LOGW's literal `$(date …)` text, so it
  named no file. Fixed in `7949c37` (`pblog109` reads the run folder's one put-back log by pattern; its own control
  109-N41c-l), tested alone under P2.6's shell options, with four weakened copies each failing it, and reviewed
  (`wf_e8352747-83f`: no other check reads a path built from printed text).
- **The record** (29 Dec 18:01:40 – 30 Dec 02:28:44 UTC), declared on `7949c37`: part 1 chain2's counts, then the 28
  steps P2.1–Z, each run once, each 0 failed. **5,362 passed, 3 failed — all 3 the chain's (part 1); 5.18.108's own
  sections 0, 5.18.109's 0.** Every check of `post109.sh` holds. H2b, 43/0, is R7-14's first run inside a step. Files:
  `wip/rehearsal-5.18.109/record/record/` (`1db2f0c`).
- **F-109-V1**, older than this release (027's view orders by a column 002's table lacks): nothing in 5.18.109 renames or
  drops a column; for a later release.

**The suite on cut 3** (`wip/build-5.18.109/suite/c3/`, copies of the scratchpad's `cut109c3/`: E1/E2's resumable
runner, pinned to `3dceff8` in `/home/user/r109c3-suite`, and `sched3.sh`, which runs E3 then E4, refuses beside the
rehearsal and sleeps through a Kampala Sunday): E3 started at 02:41:51 UTC on 30 Dec, then E4.
- **E3 complete, 06:56:00 UTC**, never resumed, the tree clean before and after: **318 files, 25,017 ok, 13 FAIL — the
  known 13, line for line as E1 and E2.** Against E2 only `test_balance_sign` (new, 236/0),
  `test_staff_jobs_south_sudan` (52, was 51) and `test_wa_offers` (933, was 931) differ, by F-AC1's declared lines: the
  239 checks between the totals. ZB01 reads the 105 declared entries, YB01 the 52, `test_log_mask` D1 the 49. Cashbook
  496/0 and 49/0, between 02:56 and 03:30 UTC. Nothing but git and GitHub ran beside it. `c3/E3-summary.txt`
  (`classify.py`, and `c3/perfile.py` against E2); docs/81 records it after "Measured on cut 3".
- **E4 complete, 11:25:42 UTC**, never resumed, the tree clean before and after: **318 files, 25,017 ok, 13 FAIL — the
  known 13 again, every file's record equal to E3's** (`perfile.py`; against E2, E3's three differences). ZB01 105, YB01
  52, D1 49, as in E3. Cashbook 496/0 and 49/0, between 07:10 and 07:45 UTC. Beside it ran the writing of E3's record,
  its commit and push (`b1fe1af`), and the session's watchers; no test file, rehearsal, deploy script, agent or
  workflow. The session restarted at 09:36:22 UTC; that stopped two watchers, not the runner (`sched3.sh` kept its pid;
  no resume in the log). `c3/E4-summary.txt`. The counts are `classify.py`'s `ok` lines, as for every pass
  (`test_whatsapp_admin_only` reports 104 and prints 63).
- **Checked after E4 by an independent read-only verifier** (27 claims): two corrections taken into docs/81 — `/tmp`
  also took the restart's own diagnostic files, and what the counts count — and the six `test_voice_ack` lines measured
  rather than assumed: alone on cut 3, then on `3767406` (11:37:49–11:42:29 UTC), 336 ok and the same six FAIL lines on
  each (`c3/voiceack_pair_e4.sh`, `c3/voiceack-pair-E4.txt`).
- **The leak:** `test_customer_pwa`'s `php -S` from E3 (03:30:13) and from E4 (07:45:42) were stopped by pid at 11:26
  UTC, each command line read first; no `php -S` is left.
- **The release suite holds on cut 3: the known 13, named, in both passes, and nothing else** — six shared with
  `3767406`, measured, and seven that need the live container.

**The docs/07 entry** (`## 20–30 Dec — 5.18.109`, written before the push; its draft and verification in
`wip/cc-5.18.109/`): verified claim by claim — 296 claims in eight sections, each WRONG or UNVERIFIABLE one rechecked
by a second agent, and 10 more from a completeness critic: 21 corrections. A second run over every changed line
confirmed all 25 of its claims. Three corrections were dates that came from root docs/81, corrected there too (the
20–21 Dec restarts, §R.6.6's review date, the fix check's), and a docs/81 sentence lost when `5ef1c8e` wrote it is
restored. Known limit 1's "two sentences" of the release's `SAFETY.md` were three, and the verification found three more
wrong or too broad: it now lists six, for 5.18.110 to correct; none changes what the release does.

**Pushed, 30 Dec 12:59 UTC**, on the owner's word (*"Push the release"*): GitHub's `release/5.18.109` reads
`3dceff8434995ee2d423ca6ac031d4074ee25e49`, cut 3 (`git ls-remote`, 12:59:08); recorded in docs/07. The fw-wording
harness's default commit moved from `259b24b` to `3dceff8`: run alone, 73 passed, 0 failed, as at M5.

**N-AC18 on Uganda, 30 Dec 13:43 UTC** (read only, installed `3767406`): exit 0; **the sign AGREES** — the 26 owing
clients all negative; the accounts number shares support's instance, 0 customer messages on it since 5 Dec. Recorded in
docs/07 and root docs/82 §AC.16.

**The `--check`, 30 Dec 14:17:58 UTC: GO — 83 ok, 0 failed, 77 notes** (installing `3dceff8`; 46 uCRM GETs; nothing
changed). One note holds the deploy back: LK-ON reads the daily list's own check (step 4, Q2-ON) FAIL on today's book,
through 5.18.108's own tool, where it PASSED on 18 Dec. The deploy notes it, but the `--after-only`'s QF-ON2 would read
FAILED, so the installed tool's `--check list` is read first. Recorded in docs/07.

**The list's check, read alone (14:43:51 UTC): FAIL missed** — on 26 Dec all three lists missed, `tries_exhausted`
(WhatsApp largely down that day; N-AC18 and the report's marks agree), every other day clean. By design it stays FAIL
(root docs/73 §H.2.11.3) until the step is turned on again, which re-stamps `quote_daily_list_since`. In docs/07.

**Re-stamped, 14:48 UTC**, on the owner's word (*"Re-stamp, then deploy"*): `on list` exit 0 (Q1-ON PASS), then
`--check list` NOT_YET too_soon — a note in the deploy and the `--after-only` alike.

**DEPLOYED, 30 Dec — the copy at 14:56:13 UTC: PASSED, 260 ok, 0 failed, 107 notes**; the container serves `3dceff8`;
093 applied whole at the first boot; every new switch off; 61 uCRM GETs, nothing else. The copy fell inside the advised
14:55–15:10 UTC window (the run began 14:49:27) and ended before 15:00; the Cashbook's code is unchanged. R19 and ME-CA1
not yet conclusive, by design. Recorded in docs/07; stage A GO; NOTAGGED attested at 14:55:35 UTC, typed by the owner.

**The `--after-only`, 17:08:48 UTC: PASSED — 170 ok, 0 failed, 35 notes**: R19 the quarantine holds (the retry job at
17:00:13, after the copy); ME-CA1 PASS; every step that is on PASS but `list`, NOT_YET as re-stamped. It printed the
owner's steps (RD22); Part QF's switch-on reads NOT YET until the owner's uCRM step 1. Recorded in docs/07.

**The quarantine's `--check`, 17:20:27 UTC: PASSED — 9 ok, 0 failed, 2 notes** (K2, K7, as after 5.18.108); K13 the
retry job at 17:15:06 UTC made nothing. **5.18.109 is deployed and checked.**

**Step 4, the wording, 17:21:58 UTC**: Part FW's sentence with the fee's amount (read from uCRM) in all three tax texts,
read back matching in the file and the store row; the old texts kept for `--restore`. Recorded in docs/07.

**Step 5, the Knowledge Base's first part**: the dry run 1 to add, 2 to correct; the write 1 added, 2 corrected.

**O15**: `ai_plan_exclude_ids = 10,12` saved (the owner's two plans of 20 Dec).

**Step 6, the `--after-only` again (from about 18:23 UTC): PASSED — 171 ok, 0 failed, 36 notes.** LK-AO names the
three tax texts and `ai_plan_exclude_ids`; O15-CA1 names the two ids as the owner's; Part QF's switch-on still NOT YET.

**Step 6, the AI check (18:52:49 UTC, no model call):** Part FW's sentence with the amount in all three texts, no
withheld name in any list, plans 10 and 12 left out. QF-CK3 1 of 2 complete: record #12 lacks its kit's pivot mount.
Two findings recorded as known limits 4 and 5 in docs/07: F-109-P1 (the price check and the fee, older than 5.18.109)
and F-109-A1 (the AI check's wrong hint).

**Step 6, N-FW3 (19:26:49 UTC, exit 0):** step 5's three rows clean; TOTAL_TO_GET_CONNECTED still 5.18.108's text
until the switch-on (B11), which also makes F-109-P1 more likely; the other readings as answered on 19 Dec. Step 6 done.

**The price-check count (F-109-P1), built on the owner's "Build the count":** `scripts/price-check-readings.sh`,
read only. Its harness passes 307 of 307, twice, with 46 weakened copies each caught. Three reviews found 24, 11 and 3
defects; all were fixed. Recorded in docs/07, known limit 4.

**The price-check count (31 Dec 04:15:07 UTC, exit 0, every reading made):** from 1 Dec, the price check refused 33
of the AI worker's tries (21 before O-9, 9 from O-9 to the copy, 3 since), each one hand-over and one holding reply:
0.7 % of the replies judged before O-9 and after it; 3 of 165 since the copy, too few to tell. F-109-P1 is bounded by
those numbers, not named. Recorded in docs/07, known limit 4.

**Parts E and U (31 Dec):** the owner chose Part U alone, Part E staying off until Part AC retires it (root
docs/82 AC-O2 (a)), and a read-only check of Part U in place of H0b's live test. `scripts/standing-readings.sh`
(N-SU1 to N-SU5) shows, through the installed code, what the assistant is told about each identified client who wrote
in lately, without Part U and with it; it sends nothing and only reads uCRM. Its harness passes 364 of 364, twice,
with 65 weakened copies each caught. Four reviews found 17, 11, 7 and 3 defects; all were fixed. Recorded in docs/07,
the owner's step 2. The price-check harness gained one weakened copy: 308 of 308.

**The check's first run (31 Dec 14:37 UTC):** every read of a client's services failed (F-109-S1, docs/07 known
limit 6), so nothing could be judged and Part U stays off. Read against the code, the failure also means that today
every identified client on the sales lines, paying clients included, is told "none active yet — sign-up in
progress"; and that with Part U on, every one of them, leads included, would be told they are an existing customer.
The check was extended (`deb4526`): each failure's kind, the time taken, and N-SU6, the same clients read
through the services list the rest of the plugin uses, shown only where that list is filtered by client, with the
sales chats Part U on would wrongly call existing customers counted by standing. Harness 682 of 682, twice; 135
weakened copies of the reader and 9 of the wrapper, each caught.

**The extended check's run (31 Dec 17:38 UTC):** every `clients/{id}/services` GET answered HTTP 405 (33 of 33);
`clients/services?clientId=N` answered all 33 with the client's own rows, 12 holding a service. With Part U on and
the read as it is, 15 sales chats (14 leads, 1 former customer) would be told they are an existing customer. A
first sweep finds the installed code GETs the per-client path at 19 call sites in 11 files (docs/07 known limit 6).

**The fix, designed (root `docs/83`):** one shared read through the services list, each row checked by its own
`clientId`, at all 19 sites and the reads already on that list. Found on the way: the KYC cancel's uCRM change
has done nothing on Uganda since the 405 began, yet tells the admin it did; and F-109-S2, a KYC cancel a page on
another site could post through a signed-in admin's browser (read, never exercised), so that change stays off
until the handler checks where a post came from. Five review rounds; the probes are in
`wip/design-client-services/scratch/`.

**Decided 31 Dec, all as recommended (docs/83 §9):** its own small release, next; F-109-S2 designed separately,
next; on a refused read, uCRM's own lead flag only if N-SP7 counts no lead holding a live service.

**Next:** the shared read's file, then the readings N-SP1 to N-SP7 for the owner, then the build; Part U waits for
it. Part QF's
switch-on once the owner's uCRM step 1 is done (and record #12's mount); Part V last. Meanwhile, the count again in
about a week, when window C holds about as many replies as B.
