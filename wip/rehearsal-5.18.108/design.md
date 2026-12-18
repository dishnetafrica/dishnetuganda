# The 5.18.108 rehearsal — design (13 Dec)

The rehearsal of `scripts/deploy-5.18.108.sh` that root docs/77 §QF.15.5 requires (QD31: it models production as it
is now, and it measures PERSONA, QD23). It is built from the two maps in this folder: `map-mechanics.md` (M8, the
machinery one release on) and `map-cases.md` (the cases, 108-pre to 108-10). This document takes the decisions the
maps leave open, fixes the build order, and says what is a record and what is not. Where it says nothing, the maps
stand.

## A. What it is

- **Where:** `scripts/harness/deploy-5.18.108/` — `rehearse.sh`, `rh108-seed.php`, `rh108q.py`. Nothing else in the
  repository changes for it, except asserted, counted insertions into the stand-ins at run time (M8 §2.4), as every
  rehearsal since 5.18.99 has made them.
- **How it is chained:** it cuts 5.18.107's `rehearse.sh` at its 107-10 heading and sources the cut (M8 §1.1), with
  the one re-point of `H107_DIR` and every assertion of M8 §1.4. So a record run replays the whole chain, quarantine →
  5.18.93 … 5.18.107, and then 108-pre to 108-10.
- **Names** (one release on, as 107 was from 106): the harness's own paths `H108_DIR`, `H108_ROOT`, `H108` (the pin's
  tree, `$H108/pin/$P`); its run folder `R108`; the deploy's folder `OUT108`; functions with the suffix `108`; the mark
  `RH108SECRET-`; the number range `RH108_RANGE=2567001080` (M8 §2.7, proved free); notes `RH-NOTE`.
- **The release under test** is `DEPLOY108 = $REPO/scripts/deploy-5.18.108.sh`, **the committed final script**
  (`DERIVE_ALLOW_EXPECTED` unset, PERSONA measured). A record run refuses anything else (§C).

## B. Decisions on the maps' open questions

1. **PERSONA is measured by a measuring run, not by the record run** (M8 §4.3). `REHEARSE_MEASURE108=<file>` is the
   only mode that accepts an interim build: `<file>` is the derivation's interim output (`DERIVE_ALLOW_EXPECTED=1`),
   taken as `DEPLOY108` in place of the committed script; the 108-0 guard then requires partT's `PERSONA_MEASURED_ON`
   and `PERSONA_MEASURED_PHP` empty, and the run stops after 108-pre10's `RH-NOTE`, exit 0, with the closing line
   `MEASURE ONLY — not a record of 5.18.108's rehearsal`. Without the flag the guard refuses while partT's two fields
   are empty; with it, it refuses once they are set. (The script's bytes cannot tell: where the measured values equal
   the carried ones, the final script is the interim's bytes, M8 §4.3 — so the guard reads partT.) The measuring run is made from the development snapshot (`devres108` over the chain's
   107-9 state, `wip/rehearsal-5.18.108/dev/`), never presented as a record; the record run later cross-checks the
   values through A10 and R16 (silent oks) and RB (which prints `$PS_RB`), from scratch.
2. **PHP.** The text recorded in partT's `PERSONA_MEASURED_PHP` and in the `RH-NOTE`: `8.3.6 — no PHP 8.1 in the
   rehearsal's container (/usr/bin/php8.3 only; the stand-in docker runs the host's php); production runs 8.1.34`.
   The version is read through the same exec path the measurement uses (`php -r 'echo PHP_VERSION;'`), never typed;
   the note fails if it is not 8.3.x, so a changed container is said, not absorbed.
3. **The ledger at 108-pre has 88 rows, its last 092** — asserted, not noted. 771a3c1 carries 88 migration files
   (read from Git at `B108F`, never typed), and production's ledger holds 88 (QD31). A different count means the
   rehearsal does not model production: FAIL.
4. **`ai_hardware_expert` reads on** at 108-pre, as production's (root docs/07, 1 Dec: "ai_hardware_expert on, K on,
   Q off …" before K, Q and W.1). Read first, as the workers read it; where it does not read on, it is turned on with
   5.18.107's own `set_config`, the writer production used, before pre1. PERSONA and Part Q's offer both depend on it.
5. **Plan names.** The archived rows A and B carry `RH108SECRET-` names (kept in a 0600 `NAMES108`). The one case
   that needs a real kit-plan name (3m, 3m', 3m'') reads it at run time from the pin's `assets/shop/catalogue.json`
   (Git, never typed) into a 0600 `KITN108`; the stand-in's `state.json` (0644, like all its state) holds it only for
   those cases, `u99_set` puts the base back at once and again in `cleanup108`. The deploy script's output and logs
   must hold none of `NAMES108`/`KITN108` (grep -F -f, a count of 0). QL's sheets (0600) may carry plan names by
   design: counted at 108-10, never printed.
6. **Hooks** (M8 §2.4): `.redirect108` (8n), `.rbfail108` (8n', 8o), `.dhfail108` (5h, on
   5.18.91's rc=2 precedent: deploy-hybrid stops before it writes the record), `.sc108touch` (4f, at stamp_copy's
   touch under `RH106_TOUCH`). **No `.boot108`:** 5.18.108 has no first apply (QD5). Each insertion asserted (anchor
   count, order, replacement count, result) and each with its control: armed before a run that must not fire it,
   the counter reads 0; armed at its moment, 1. 107's `.boot107` and `.rbfail107` never fire under 108: their
   counters asserted 0 at 108-10. H2's `.alter092touch107` now lands (092 is on disk under 5.18.107): its 107 control
   (`nofile`) inverts and is asserted in the new form. **No `.redirect108lock`** (review 4, S-5): M8 §2.4 carried
   107's lock half, but no 108 case makes the put-back's own checkout refuse (106-7e's use of it; 8n' and 8o arm
   `.rbfail108`), and the stand-in, run as uid 1000, cannot create the root-owned clone's `.git/index.lock` without
   106's `chmod o+w`, so its firing could never be shown. It is not inserted: 108-infra h asserts the stand-in names
   none (107's half, still there, the control), and `lock106`'s 'absent' at 108-10f has its own planted control.
7. **`rh108-seed.php`** is new (rh107-seed refuses 108's range and Part QF's keys). It carries M8's ops
   (`store_keys108`, `setk108`, `ledger092` absent/noledger/someobjects and `_undo`, `cq_add`/`cq_back`,
   `whlog_add`/`whlog_back`, `sc_add`), requires `RH108_RANGE=2567001080` exactly, refuses any key outside Part QF's
   two switches, its three YES settings and K/Q/W.1, keeps first and puts back byte for byte, and prints no value.
8. **`rh108q.py`** carries `verbs108` and `blocks108` (107's readers one release on, M8 §2.6, case 9h). The expected
   `verbs108` line is measured on the final script and written into the harness with a seven-plant control (one per
   display variable), as 107's six-plant control; `blocks108` classifies set_config `--key` lines, the repair, the
   restore, and the five deploy and put-back kinds.
9. **Every quoted text is checked against the final script before any case runs.** The maps quote I8 (the interim
   build of 13 Dec morning) by line; the harness quotes texts, never line numbers, and a 108-0 check asserts each
   quoted text's count in `DEPLOY108` (the anchors of every weakened copy included). A text that drifted stops the
   run before a single case, naming the text.
10. **A13 and R18: every run alone** (M8 §6; known limit 6, root docs/07 26 Oct). A13 and R18 read `locks=dropped`
    when another process changes its locks while `/proc/locks` is read: 5.18.101's first trial met it beside the
    release suite, and the rule since is that a trial runs alone and the suite waits. chain1's failures (dev/
    chain1-failures.md) are that, the chain having been started beside the suite's pass E3. So: the record run, every
    development trial and every suite pass each run alone; every deploy-mode case still keeps A13's four `retry job … |
    locks=` lines and its verdict in `$R108/a13/<case>`, and every PASSED expectation R18's lines, so that a meeting
    with A13 is read at once for what it is. **No case is ever re-run:** a `locks=dropped` in the record run is a
    FAIL, and the run is not clean.
11. **Sweeps** (108-10c) add `$SALES104/tax-wording-kept.json` and `qf-wording-kept*.json` (no list covers them), the
    printed-command logs in `$OUT107` and `$OUT108`, and the patterns `NAMES108`, `KITN108`, `RH108SECRET-` and the
    108 range.
12. **SA-G1 "rows not read" (3n)** needs a stand-in knob: `plans_500_nth=N` in `rh99-ucrm.php` (an asserted
    insertion beside 102's route) answers the Nth `service-plans` request after the state was written with 500, and
    only that one. N is measured in the case, from a control `--check`'s `requests.log` (the index of QL-G1's raw
    read), never typed. `plans_500` (every request) stays the QL-G1 NO-GO case.
13. **Repairs write k and s only** (8l): after both repairs a `--check` still refuses on p, with 3a's capitals
    sentence. Asserted, not worked around.
14. **"Unread" (6g, 8e)** has two forms each: the real plant (an undecodable `<data>/config.json`), asserting what
    the script really does — which checks fail, and that no uCRM step and no command is printed where it is not
    PASSED — and a reader control (a weakened copy whose LK-AO reading returns `unread=`) that exercises the PASSED
    and unread print path. 8e's real plant reaches rb_pre108, which prints before ROLLBACK whatever else fails.
15. **QF-N5 counts only master's own lines** — tightened in partSA (13 Dec, docs/77 QD19): 3o' stays NOT
    ESTABLISHED, 3p reads `slow_jobs=1`, and 3p' (3p with a `SLOW JOB` line in another's form) reads `slow_jobs=1`,
    not 2. Weakened copy: the `continue` removed → 3p' reads 2 — caught.
16. **4c' — an installed 092 changed after the copy fails no check.** Recorded as a known limit (docs/77 QD6, 13
    Dec): the ledger (MG-CA1) and the reader (NA-CA1) bind the book, the file binds only QD6's note, which is
    withheld. The case asserts the note withheld and records the rest.
17. **Owner's steps as printed** (108-9) run every printed command alone, with its own log, through `run_line108c`,
    and the two wording scripts through the pty (YES, RESTORE typed), as the owner would; `part-e-readings.sh` and
    `dnb-ai-check.sh` are never run by the rehearsal (they read production's uCRM and the live AI), only checked to
    appear on prose lines.

## C. Guards (108-0)

- The cut of R7 and every assertion of M8 §1.1 and §1.4; `FAIL_PRE108=$FAILN`.
- `DEPLOY108` committed and equal to HEAD; its `EXPECTED_PLUGIN_COMMIT` = `P108F` = the release commit on
  `release/5.18.108` (local until the owner's word; its full form read from Git); its `BASELINE_COMMIT` = `P107` (read
  from both scripts, as R7 did one release back).
- partB's MEASURED all measured; partT's `PERSONA_MEASURED_ON` 40 hex characters whose tree outside tests/ is
  `P108F`'s (partT's own rule, re-checked here with Git) and its `PERSONA_MEASURED_PHP` non-empty — or, under
  `REHEARSE_MEASURE108` only, both empty (§B.1).
- `scripts/tax-wording-now.sh`, `scripts/qf-wording-switch-on.sh` and `scripts/qf-wording-restore.sh` committed and
  equal to HEAD (they are run as the owner runs them).
- The quoted-text check (§B.9) and every weakened copy's anchor count (`anc108`), before any case.
- The number range free (M8 §2.7) with 106's range as the reading's positive control.

## D. Order of work

1. **Build the guard, the cut, the machinery and 108-pre** (M8 §1–§3, cases pre1–pre12), `rh108-seed.php` with the
   ops 108-pre needs, and the measuring mode.
2. **The measuring run** from the development snapshot; partT updated with the two values and §B.2's PHP text;
   derive with `DERIVE_ALLOW_EXPECTED` unset; the final script committed (`scripts/deploy-5.18.108.sh`), with
   docs/77 §QF.15.7 updated. Only now does any deploy-mode case pass A10.
3. **Build 108-1 to 108-10**, in parts, each tried from the development snapshot (`devres108`), defects fixed in the
   harness or — where the script is wrong — in the derivation, never by weakening a case.
4. **The design review of the built harness** (two read-only lenses: the cases against the maps and the script; the
   mechanics — cut, hooks, plants, restores, sweeps — against M8), every finding sent to a refuter.
5. **The record run from scratch** — the whole chain and 108 — not concurrent with the release suite. Its result,
   time and failure files recorded in docs/77 §QF.15 and root docs/07.

## E. What is not a record

The measuring run, every development trial from the snapshot, and any run of an interim build. Only §D.5's run is
5.18.108's rehearsal record.

**Amendment R2 (18 Dec): the record in two parts, because a run from scratch cannot finish here.**
- **Measured:** 5.18.107's record run took 14 h 28 min (28–29 Nov), and 5.18.108's own sections add about 3 h 25 min (trial
  4), so a record from scratch needs about 18 hours. This container's session ends at a hard 12.5 hours (three ends at
  45,045 s, 45,057 s and 45,046 s), and it was also rebooted twice at other times, each killing the run in progress:
  15 Dec 12:38 (attempt 1, in 97-pre) and 18 Dec 03:37 (attempt 3, in 99-1). A session end without a reboot left
  background runs alive (chain2 and pass E6 each ran through one); a reboot never does.
- **Part 1 is chain2:** 5.18.107's whole chain from scratch, alone, on `6cbd536` (13 Dec 16:33 – 14 Dec 05:03 UTC): 3,551
  ok and the three FAILs of known limit 10. Between `6cbd536` and the record's commit, no file the chain reads changed:
  not one harness of 5.18.93 to 5.18.107, not one of their deploy scripts, not the plugin tree. Only 5.18.108's own
  script and harness were added, and Part XT's readings, which the chain never reads.
- **Part 2 is 108-pre to 108-10 from snap2 (chain2's end state)**, on the committed final script and harness, alone,
  through `seq108`'s trial mode. It is named the record's second part before it starts, and its result is recorded
  whatever it is. `devres108` first refreshes every branch of the clone from the checkout, as a fresh clone holds them;
  without that, 108-0a read the pin's short id as unresolved (trial 4).
- **What the two parts cannot show that one run would:** one process across the boundary. `devres108` restores the
  sandbox from the snapshot and starts its four servers again. Every case of 5.18.108 begins after that boundary, so
  every case's own state is built as in a run from scratch.
- A run from scratch stays the rule wherever it can finish.
- **Part 2, attempt 1 (trial r2, 18 Dec 04:13–06:2x UTC, on `c1e16ea`): 4,067 passed, 9 failed** — the chain's three and six
  of 5.18.108's own, all in 108-8 and all from one cause. 108-8o's quarantine `--check` began in the same clock second as
  its rollback's copy (18:00:11), so the `--redeploy` after it refused at A14 — rightly, since their order cannot be told
  — and 8o-RD′, 8j, 8j′ (twice) and 8i followed from that refusal. Every case after step 8 passed. **The harness was at
  fault, not the script:** it assumed a second between the two. Fixed in `eeefafa` (part 1, b2): one real second before
  every `--check` from 5.18.108's sections on. Part 2 runs again on that harness, declared before it starts.
- **Part 2, attempt 2 — the record's second part** (trial r3, 18 Dec 06:30:44–08:48:00 UTC, on `a5913ab`, the harness of
  `eeefafa`: 4,853 lines, sha256 `35a5b59f…`): **4,073 passed, 3 failed** — the chain's three, all before 5.18.108's own
  sections; **5.18.108's own 522 passed, 0 failed.** With part 1 (chain2), that is 5.18.108's rehearsal record. A development trial that finds a defect in the script sends it back to the derivation;
the derivation's reviews (partZ, keepcheck108) are re-run on the result.

## F. The run sequence (the cases of map-cases.md, in the order their states allow)

States: **S0** = 108-pre's end, `snap108` (771a3c1 serving; K, Q, W.1 on; the interim texts; archived rows A and B);
**S1** = 5.18.108 serving after a first deploy (`REDEPLOY` empty); **S1′** = after a `--redeploy` (`REDEPLOY=1`).
`reset108` returns to S0 from anywhere (M8 §2.5). Every case's plant is kept first and put back before the next.

| Step | Cases | From → to |
|---|---|---|
| 1 | 108-pre (pre0–pre12) | 107-9zz → S0 |
| 2 | 108-1 (1a–1f), 108-2 (2a–2f, 2b′ boots and `reset108`), 108-3 (3a–3q′; 3h turns K off and on again with 5.18.107's printed lines; 3j′ likewise) | S0 → S0 |
| 3 | 5a (DEPLOY not typed), 5d (`--after-only` under 771a3c1), 5e (`RB_NOTHING`), 5h (`.dhfail108`, then `reset108`) | S0 → S0 |
| 4 | the variant deploys, each `reset108` → deploy → judged: 4c, 4c′ (`.alter092touch107`), 4d1–4d3 (weakened copies), 4d4 (3l's uCRM state), 4e, 4e′, 4f (`.sc108touch`); then 8n and 8n′ (V1's automatic rollback, `.redirect108`, `.rbfail108`) | S0 → S0 |
| 5 | D1 (4a, with 4b's records at the hold; 4g, 4h in it), then `master106`, 4i and 4d5 (`aft108`) | S0 → S1 |
| 6 | 5b, 5c; 108-7 (7a–7e6, 7z); 108-6 on S1: 6a, 6c (Q off, then on), 6d′ (the refused order), 6g (both forms), 6f (planted, undone), then 6d (both on, as printed) | S1 → S1 with Part QF on |
| 7 | declined rollbacks: 8b, 8d, 8e (each planted and put back); 6e (connection_quote_full_enabled off as printed), 8c, quote_fees_enabled off as printed; 8a, 8g, 8h, 8i; the wording saved (switches on as printed, `qf-wording-switch-on.sh`, switches off as printed), 8f, QD25's restore as printed | → S1 |
| 8 | 8o (`.rbfail108`, a typed rollback not verified), `qcheck106`, `dredeploy108`; 8j (typed, switches off), 5f (`dredeploy108`), `master106`, 6b (the REDEPLOY capitals) | S1 → S1′ |
| 9 | 8m (wording saved, switches off, not restored; ROLLBACK typed; QD25's restore as printed under 771a3c1; `RB_NOTHING`), `dredeploy108` | S1′ → S1′ |
| 10 | 8k (both on as printed, ROLLBACK typed anyway), 5g (`--redeploy` refused while on), 8k1–8k5 (the repairs, as printed, in the refused order first), 8l (p planted, `--check` refuses on p, put back), 8k6 | S1′ → 771a3c1, Part QF "0" |
| 11 | 108-9 (9a–9g, 9h, 9z) | → S1′, the owner's steps done and undone |
| 12 | 108-10 | — |

The parts follow the steps: part4 = step 2; part5 = steps 3–5; part6 = step 6; part7 = steps 7–10; part8 = steps
11–12. A case that needs another's state names that step, never re-creates it by a shortcut.
