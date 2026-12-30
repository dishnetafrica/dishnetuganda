# 5.18.108 rehearsal — the case map (13 Dec; read-only, for `scripts/harness/deploy-5.18.108/`, to be built)

This map plays the role for 5.18.108 that `wip/rehearsal-5.18.107/map-cases.md` played for 5.18.107. It lists every gate, reading, note and printed text that 5.18.108's script adds or changes, as cases the rehearsal must exercise.

## 0. Notation and conventions

**Sources**

| Short | What |
|---|---|
| **I8** | the interim build, `/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/qfb/review108/deploy-5.18.108.interim2.sh` — 16,448 lines, sha256 `9b552e53…`. Line numbers below are I8's. |
| **D77** | `docs/77-uganda-quotation-fields-5-18-108-design.md`: §QF.15 (QD1–QD34, QF.15.4–QF.15.7) and §QF.16 |
| **R7** | `scripts/harness/deploy-5.18.107/rehearse.sh` |
| **M8** | the mechanics mapper's report, for helpers, plants and the time budget |

**When the final script differs from I8.** If the rehearsal's PERSONA measurement differs from the carried values, partT changes `PERSONA_SIGNATURE` and `PERSONA_RB_SIGNATURE` (I8:1598–1599) and their provenance comment. The line numbers must then be re-taken from the final `DEPLOY108`. Each quoted text below is quoted from I8 with its variables rendered: `$BASELINE_VERSION` = 5.18.107, `$BASELINE_COMMIT` = 771a3c1, `$EXPECTED_VERSION` = 5.18.108, `$EXPECTED_PLUGIN_COMMIT` = ba8f787.

**Output and exit**

- The line helpers print these prefixes (I8:1875–1878):

  | Helper | Prints |
  |---|---|
  | `ok` | `  ok    ` |
  | `bad` | `  FAIL  ` |
  | `note` | `  note  ` |
  | `notyet` | `  wait  ` |

- `stop` (I8:1881–1886) prints `  STOP: …`, then one of two lines, and exits 1:
  - `  Nothing was changed. Send the log file.`;
  - `  Nothing further was done. Send the log file.` once `TOUCHED=1`, which is set when DEPLOY or ROLLBACK has been typed.
- Exit status: PASSED 0, FAILED 1 (I8:16446), NOT YET 3 (I8:16447).

**Every NO-GO case asserts:**
- `Nothing was changed.`;
- `data94` as before;
- `installed108 "$B108F"` = 0, meaning every file of the delta is still 771a3c1's;
- tidy108 moves the refused run's state file and LK key into its case folder.

**State file.** `$OUT/state-5.18.108.env` (I8:842), with `OUT=${DNB_OUT:-/root/dnb-5.18.108}` (I8:841). In a deploy, `STATE_W` is the state file.

**Keys written:**

| Where | Keys |
|---|---|
| I8:13863–13911, before GO | `DEPLOYED_AT`, `FROM_COMMIT`, …, `DB_BEFORE` (13871), `REDEPLOY` (13876), `TN_A_*`, `CIH_A_*`/`VAULT_A` |
| After DEPLOY (13957) | `QF_G1`, `QF_BASE`, `QF_COPY_AT`, `LK_MAP`, `LK_ON`, `LK_SKIP`, `LK_AT` |
| 13961 | `QF_COPY_UNIX` |
| 13980 | `COPY_AT` |
| Rollback (13935) | `RB_COPY_AT` |

**Keys no longer written (QD5, QD15):** `MG_G1`, `MG_CA2_SEEN`, `BD_A`.

**Helpers.** These are M8's, re-pointed one release on:
- runs: `run108`, `run108c`, `run_line108c WORD LINE`, `hold108`, `pollrun108`, `rbno108`, `rbq108`, `rbx108`, `aft108`, `dredeploy108`, `v1run108`;
- reset and weakened copies: `reset108` (from `snap108`), `anc108`/`mutant108`;
- readers: `printed108 OUT FRAGMENT`, `jv108 KEY` (k's value), and the store row's value read the same way.

**Carried 107/106/104 helpers:**
- plants: `fxs107`/`fxb107` (the p, d and k files), `seed107`/`seedk107` (rh107-seed: log, sched, budget, ledger092 partial/checksum/rename/sentinel, book_keep/back);
- stand-ins and clock: `u99_set`, `boot107`, `clkfwd107`, `mstamp107` (`TZ7_107`, measured as the installed `dn_tz()`, expected `Africa/Kampala`);
- runs and checks: `master106`, `qcheck106`, `KON107`/`QON107`/`W1ON107`/`KOFF107`/`QOFF107` (5.18.107's printed lines).

**New writer `rh108-seed.php`** (`RH108_RANGE=2567001080`, mark `RH108SECRET-`; every op keeps first and puts back byte for byte). Proposed ops:

| Op | What it does |
|---|---|
| `store_keys108` / `_undo` | the store row only (place s), for `quote_fees_enabled`, `connection_quote_full_enabled`, `connection_quote_yes_hours` |
| `setk108` | through `PluginConfig::saveOverrides` — k and its mirror s together. It is the "generic writer" the NO-GO names, and the only writer for states `set_config` refuses. |
| `ledger092 what=absent` | 092's five objects dropped, its `_schema_checks` row and ledger row deleted |
| `ledger092 what=noledger` | ledger and `_schema_checks` rows deleted, objects kept |
| `ledger092 what=someobjects` | table kept, the three triggers dropped, no ledger row |
| `ledger092_undo` | puts the book back |
| `cq_add` / `cq_back` | `wa_messages` assistant rows, with or without `cq` metadata |
| `whlog_add` / `whlog_back` | `webhook_log.json` records with a given `received_at` |
| `sc_add` | one `_schema_checks` row, for the hook below |

**New hooks.** Their insertion points are M8 §2.4.

| Hook | What it does |
|---|---|
| `.redirect108`(`lock`) | V1's redirect while the manifest says 5.18.108 |
| `.rbfail108` | the rollback's record read wrong once: P108, then P107 |
| `.dhfail108` | deploy-hybrid's copy fails after DEPLOY, the record not turned |
| `.sc108touch` | a `_schema_checks` row inserted at stamp_copy's touch, through `sc_add` |

H2's `.alter092touch107` now lands, because 092 is on disk under 5.18.107; its 107 control (`nofile`) inverts.

**A13 exposure** (M8 §6). Every deploy-mode case (`--check`, deploy, `--redeploy`) passes A13 (I8:13335) before `qf_stage` (I8:8569). Each such case records:
- A13's four `retry job … | locks=` lines (I8:13355–13358);
- each PASSED expectation, R18's lines (I8:15182–15187).

So an intermittent `locks=dropped` reads as an attribution, not as the case's own gate.

**Weakened copies.** Every anchor quoted below was counted in I8 with Python and occurs **exactly once** (at the line given), unless said otherwise. Each copy is `anc108 KEY 'anchor' 'replacement'` then `mutant108 NAME KEY -- ARGS`.

---

## 108-pre — production's state now (QD31), the snapshot, PERSONA

**Entry state** (R7's 107-9zz exit):
- `$P107` serving; K `"0"`, Q absent, W.1 `"0"`;
- steps 1–6 on; 092 applied (`mig092=1`);
- the RH107SECRET- settings text in k and s (`TX107`).

| Case | Plant (writer) | Run | Observable | Verdict |
|---|---|---|---|---|
| **pre1** K on | 5.18.107's printed command, as printed: `run_line108c "" "$KON107"` | — | `  quoted_no_prices_enabled = 1`; `jv108 quoted_no_prices_enabled` `"1"`; the store row `"1"` | saved |
| **pre2** v10 | **not plantable.** v10 and v9 are production's bytes, not in the repository; `scripts/assistant-text-v10.sh` refuses unless the text is v9. The RH107SECRET- text stays, said so. | — | SA reads "not v10" (3q) | recorded |
| **pre3** Q on | `run_line108c "" "$QON107"` | — | `  connection_quote_enabled = 1` | saved |
| **pre4** 5.18.107's `--after-only` | `master106` | `aft107 PASSED $L2ON107` | LK-AO names `connection_quote_enabled@k @s` and `quoted_no_prices_enabled@k @s` as changed since 107-9a | PASSED |
| **pre5** W.1 on | `run_line108c "" "$W1ON107"` | — | `SET ai_burst_merge_enabled = 1` | saved |
| **pre6** the final 5.18.107 `--after-only` (production, 1 Dec) | `master106` | `aft107 PASSED`; `qcheck106` | LK-AO `… changed since the deploy (…): ai_burst_merge_enabled@k ai_burst_merge_enabled@s connection_quote_enabled@k connection_quote_enabled@s quoted_no_prices_enabled@k quoted_no_prices_enabled@s` — exactly the three switches, file and store row; `nsd107` `"1"\|"1"\|"1"`, the store row likewise | PASSED |
| **pre7** the interim tax sentences (owner, 11 Dec) | `run_line108c "YES" "cd $REPO && bash scripts/tax-wording-now.sh"`. First assert the script is committed and equal to HEAD, and that `pgrep -f 'deploy-5\.18\.[0-9]+\.sh'` finds nothing. | typed YES | `== saved: the assistant uses the new sentence from its next reply ==`, exit 0; `$SALES104/tax-wording-kept.json` mode 600, holding the sandbox's *unset* values (said: production's 92- and 79-byte UCC texts are not planted). The three keys in k and s: each sha256 prefix is `bd5a8cbf75be` (= `QF_INTERIM_SHA`, I8:8902). Control: run it again → `All three already carry the new sentence: nothing to do.`, exit 0 | saved |
| **pre8** the archived plans (fake uCRM) | `$U99/base.json`, persistent: asserted Python, `plans` rows unchanged, atomic, mode 0600 kept. Add **A** {`archived: true`, `isActive: true`} and **B** {`archived: 1`}, each with an RH108SECRET- name; the names go to a 0600 `NAMES108`. Then `u99_set`; `u99_state` reads 5 plans. Done **after** pre6, so that 5.18.107's own QL/QC readings compare like with like. | — | the stand-in serves 5 plans, flags as planted | — |
| **pre9** the number range | M8 §2.7: 0 hits for `7001080NN`; data control on 106's range ≥ 1; 100 numbers appended to `NAMES104`; `phones108.txt`; `FORMS108` | — | — | free |

**pre10 — PERSONA measured (QD23)**

The measurement:
1. Extract `PERSONA_PHP` from `DEPLOY108`, asserted, between `PERSONA_PHP="$(cat <<'PHP'` (I8:2356) and its closing `PHP` (I8:2387).
2. Run it twice through the stand-in docker as `$(owner104)`, with a fresh salt:
   - **(a)** base = 771a3c1's code, other = `$H108/pin/$P` (`P108F`) → the `PERSONA_SIGNATURE` form;
   - **(b)** base = a 771a3c1 copy, other = the installed tree → the `PERSONA_RB_SIGNATURE` form.

The state at that moment: K and Q `"1"` in k and s (W.1 too), the interim texts in force, the RH107SECRET- settings text.

Controls:
- each result reads `control=same base-ignores=no`;
- a negative control, a code root whose `lib/DishNetAiBrain.php` is altered in a copy, reads `differs=…`.

Print `  note  RH-NOTE PERSONA (for the derivation's record): …` with:
- both strings;
- `P108F` in full;
- `php -r 'echo PHP_VERSION;'`, run through the same exec path: 8.3.6 here, against production's 8.1.34. The reason goes in `PERSONA_MEASURED_PHP`.

This is a measuring run. The record run cross-checks the values through A10 (I8:13074, silent ok), R16 (I8:15169) and RB (I8:15638, which prints `$PS_RB`).

**pre11 — a 5.18.108 `--check` on this state: GO**

The readings, by I8 line:

| Line | Reading |
|---|---|
| 8595 | `MG-G1 the copy's migration ledger holds 092 whole — its checksum …, its _schema_checks row 5 of 5, its five objects as the pin's 092 makes them — applied at … UTC by the ledger's own record: 5.18.108 adds no migration, and no boot applies 092 again` |
| 8693 | QF-G2 ok: `092 already in the copy's ledger since 5.18.107's first boot (MG-G1), passed over, no line logged`. No `negative control (092)` line (retired). |
| 7689 | `NS-G1 quote_fees_enabled and connection_quote_full_enabled read off in all four places their readers read` |
| 7691 | `NS-G1 K's, Q's and W.1's switches as found — reported, never judged (…): quoted_no_prices_enabled in k, s; connection_quote_enabled in k, s; ai_burst_merge_enabled in k, s read on` |
| 7692 | the readers' note: `fees:0,full:0,feesrow:0,qip:1,cq:1,bm:1` |
| 7694 | `NS-G1 the three YES settings, set per place, by key name (none acts while connection_quote_full_enabled is off): none set` |
| 8251 | the settings text, in 3q |
| 8253 | `SA StaffJobsGate::applies reads Uganda as the workers read it` |
| 8274 | `SA the uCRM service plans, as QL-G1 read them once through the plugin's own client (service-plans?limit=500; no request of SA's own): 5, 1 archived exactly true (ids <A>), 1 of them in the assistant's plan list today (5.18.107 leaves out only isActive false); 3 with no archived flag at all — …` |
| 8275 | `SA 1 uCRM SERVICE PLAN(S) CARRY archived IN A FORM OTHER THAN true OR false (IDS <B>): …` |
| 8279 | `SA-G1 none of the 1 plan(s) read archived exactly true is a plan Part Q's catalogue gives a kit (its 2 kits' plans, …` |
| 8621 | QF-N5, in 3o |
| 13074 | A10 ok (only if the carried PERSONA values hold; otherwise `NO-GO (D3)` at I8:13073, which is what the measuring run settles) |

Also:
- the run's `service-plans?limit=500` GETs in `requests.log` equal a 5.18.107 `--check`'s, because SA adds no request;
- the `RH108SECRET-` names (`NAMES108`) appear in no line of the run's output;
- the verdict at I8:16054 reads `  5.18.108 (check): GO — stage A holds.`

**pre12 — the snapshot.** `snap108` (M8 §2.5). It includes `$U99/base.json` and `$U99/state.json`, then `snapeq108` reads `same`.

**Time.** 5.18.108's own script: one `--check`, **0 s** of sleeps. Around it: two 5.18.107 `--after-only` runs (0 s unless ME-CA1 polls; `master106` moves the clock +601 s twice), five printed commands, `tax-wording-now` ×2 and the PERSONA reading. About 9 runs, **about 12 min**.

---

## 108-1 — BASE_DIFFERS and the put-back paragraph (5.18.108 changes both)

What changed since 5.18.107:
- `PUTBACK_HAZARD` (I8:12424) now reads `The put-back below copies 5.18.107's files and counts nothing.`
- `pb_para` (I8:9202–9233) is new. It reads only `tools/set_config.php` (`pb_tool`, I8:9184), reads no pin, runs no `docker exec`, and prints Part QF's switches, the repair and QD25's restore.

| Case | Plant | Run | Observable | Verdict / weakened copy |
|---|---|---|---|---|
| **1a** set_config the pin's | `cp -p $H108/pin/$P/tools/set_config.php $PD/tools/set_config.php`, kept first in `STK108` | `run108c` (a deploy, no answer reached) | See the 1a list below | NO-GO, exit 1. **Weak:** `case "$s" in pin) ws="runs" ;; base) ws="is refused (unmanaged)" ;; *) ws="may be refused" ;; esac` (9205) → swap the `pin)` and `base)` words; 1a then prints the repair, and 1b none — both caught |
| **1b** set_config 771a3c1's, another file mixed | `webhook.php` from the pin over `$PD/webhook.php` | `run108c` | `…not 5.18.107's: webhook.php…`; `…: 771a3c1's.`; each switch: `— it is refused (unmanaged):`, the off command, then ` A refusal changes nothing and saves nothing; the repair is 5.18.108's own set_config from the release commit, against the data folder — it writes the KYC file and the store row together; never a hand edit of one file — its own command, alone:`, then `QF_FULL_REPAIR_CMD` / `QF_FEES_REPAIR_CMD` alone, then `It prints the line "  <key> = 0" once it has saved.` | NO-GO |
| **1c** set_config edited by hand | one comment line appended to `$PD/tools/set_config.php` | `run108c` | `…: neither (an edit by hand).`; `— it may be refused:` plus the repair commands | NO-GO |
| **1d** the rollback over 1a's plant | 1a | `run108c --rollback` | I8:12506 `… This command rolls back only a deploy the record shows, so it changes nothing here.`, then the same `pb_para pre` | stop, exit 1 |
| **1e** the manifest says 5.18.108 | the pin's `manifest.json` over the installed one (record still 771a3c1) | `run108c` | I8:12469 `NO-GO: the container's record says 771a3c1, but the installed manifest says 5.18.108: a copy of 5.18.108 that did not complete …`, plus `pb_para pre` | NO-GO (this stop comes before BASE_DIFFERS) |
| **1f** `--move-list-only` over 1a | 1a | `run108c --move-list-only` | I8:12504 `NO-GO (Q-G1): …Nothing was read and nothing was changed.` plus `pb_para pre` | NO-GO (carried form) |

**What 1a prints:**
- I8:12502: `NO-GO: the container's record says 771a3c1 (5.18.107), but these installed files are not 5.18.107's: tools/set_config.php — a copy that did not complete …`, then `PUTBACK_HAZARD`.
- `pb_para pre`:
  - `BEFORE ANY PUT-BACK BY HAND (IT WRITES NOTHING): Part QF's two switches off, connection_quote_full_enabled first, …`;
  - `tools/set_config.php installed now, by sha256 on the host against the pin's and 771a3c1's: the pin's.`;
  - for each key: `<key> cannot be read (the run's latest reading of the keys): once 5.18.107's tools are installed none can turn it off. Its own command, alone, with its own log — it runs:`, then `QF_FULL_OFF_CMD` / `QF_FEES_OFF_CMD` alone on six-space lines;
  - `It prints the line "  <key> = 0" once it has saved; …`;
  - for fees, ` It is refused, with nothing saved, until connection_quote_full_enabled = 0 has saved.`;
  - **no** `A refusal changes nothing` and **no** repair command;
  - `Then, only if root docs/77 §QF.16 step 6's wording was saved, QD25's restore … runs on 5.18.108's tree and on 5.18.107's alike:`, `QF_RESTORE_CMD` alone, `Then the two Knowledge Base rows back …`;
  - ` (Stage A refused before the pin was staged: the keys were not read, so both switches' lines print.)`.
- Then `PUTBACK_CMD` alone (I8:12413). Exit 1.

Each plant is put back with `cp -p`, and `data94` reads as before. Rows 1a–1c also feed 108-10's one-block reading.

**Time.** 6 runs, each stopping in stage A: **0 s** of sleeps. About 6 min.

---

## 108-2 — MG-G1: 092 present and whole, or a refusal (QD3–QD5)

| Case | Plant | Run | Observable | Verdict |
|---|---|---|---|---|
| **2a** present, whole | none (`reset108`'s base) | `--check` | 8595 and 8693 as pre11; the state file of any later deploy holds no `MG_G1=` | GO |
| **2b** absent | `rh108-seed ledger092 what=absent` (book kept), with `.noboot107` armed so no 771a3c1 boot re-applies 092 during the run | `--check` | I8:8597 `NO-GO (MG-G1): the book's migration ledger has no 092 and the book none of its objects (mig092=0 cks=- sc=missing objects=0/5 objsql=none table=0 at=-), although 5.18.107 is live by its record, its manifest and its files (BR1): its code has not opened this book yet, and its runner applies 092 the first time it does. Open the plugin in uCRM once, then run this again. Nothing was changed.` After the run 092 is still absent: the plant held | NO-GO |
| **2b'** the remedy as worded | disarm `.noboot107`; `boot108` ("open the plugin once": 771a3c1's runner on the live book) | `--check` | 8595 present, with a new `applied at`; one `OK: 092_wa_no_ai.sql (` line added to `migration.log` | GO; then `reset108` |
| **2c** objects without a ledger row (QF.15.7: not whole, never "open the plugin once") | `ledger092 what=noledger`, `.noboot107` armed (a boot would re-run 092 over existing objects) | `--check` | I8:8598 `NO-GO (MG-G1): the book holds a 092 that is not whole (mig092=0 cks=- sc=missing objects=5/5 objsql=same table=1 at=-) — present with other bytes, or without its _schema_checks row 5 of 5, …` | NO-GO |
| **2c'** some objects | `ledger092 what=someobjects` | `--check` | 8598 with `objects=2/5` | NO-GO |
| **2d** partial | `seedk107 … ledger092 '"what":"partial"'` (existing op) | `--check` | 8598 with `mig092=1 … sc=missing …` | NO-GO |
| **2e** other checksum | `ledger092 what=checksum` | `--check` | 8598 with `cks=<other16>` | NO-GO |
| **2f** renamed table | `ledger092 what=rename` | `--check` | 8598 with `table=0` | NO-GO |

**Weakened copies** (each run on its plant; each caught by QF-G2's pairing, which QD5 keeps):

- **2b-w.** `cih_drop "$sub"; stop "NO-GO (MG-G1): the book's migration ledger has no 092` (8597; assert the count) → `MG_G1=absent; : "NO-GO (MG-G1): the book's migration ledger has no 092`.
  - On 2b there is no MG-G1 stop.
  - The run stops at I8:8692 `NO-GO (QF-G2): the one migration trial …: … 092:<extra>(MG-G1:absent)`, from the pairing `"present|$MIG107_LAST:none:none:-") ;;` (8666).
  - **Caught**: the case expects 8597's words.
- **2c-w.** `"mig092=0 cks=- sc=missing objects=0/5 objsql=none table=0 at=-")` (8596) → `"mig092=0 cks=- sc=missing objects="*)`. 2c then reads the "Open the plugin in uCRM once" wording. **Caught.**
- **2d-w.** `"mig092=1 cks=${MIG107_LAST_MD5:0:16} sc=5/5 objects=5/5 objsql=same table=1 at="*) MG_G1=present` (8594) → `"mig092=1 "*) MG_G1=present`.
  - On 2d, 2e and 2f MG-G1 reads ok.
  - QF-G2 then stops on `092-on-the-trial-copy(…)` (8670).
  - **Caught.** This proves the trial copy's reading is a second floor.

**Time.** About 10 `--check` runs plus one boot: **0 s** of sleeps. About 12 min.

---

## 108-3 — stage A: NS-G1/NS-B1, the archived plans (SA, SA-G1), QF-N5, the settings text

### NS-G1 (QD10, QD11)

These read on LK-G1's reading (`ns=`, `nsctl=`, `nsf=`, `nsread=`, `nstexts=`; I8:6540–6578). The off values are absent, `null`, `''`, `'0'`, `0`, `false`, `'false'`, `'off'` and `'no'`; anything else reads **on**.

| Case | Plant | Run | Observable | Verdict |
|---|---|---|---|---|
| **3a** p on | `fxs107 p ns3a '{"quote_fees_enabled":"1"}'` | `--check` | See the 3a texts below | NO-GO |
| **3b** d on | `fxs107 d ns3b '{"connection_quote_full_enabled":"1"}'` | `--check` | `connection_quote_full_enabled in d reads on`, with the capitals sentence | NO-GO |
| **3c** k only | `fxs107 k ns3c '{"quote_fees_enabled":"yes"}'` | `--check` | `quote_fees_enabled in k reads on`; no capitals sentence; LK-G1 `file and store disagree on: quote_fees_enabled` | NO-GO |
| **3d** s only | `rh108-seed store_keys108 {"connection_quote_full_enabled":1}` (an integer) | `--check` | `connection_quote_full_enabled in s reads on` | NO-GO |
| **3e** both, k and s | `rh108-seed setk108 {"quote_fees_enabled":"1","connection_quote_full_enabled":"1"}`, the generic writer the NO-GO names | `--check` | `quote_fees_enabled in k, s; connection_quote_full_enabled in k, s reads on` | NO-GO |
| **3f** off values left present | p `"0"`, d `"off"`, k `"false"` / `""`, s `0` (each its own writer) | `--check` | 7689 ok; LK-G1 notes the held settings | GO |
| **3g** the rule's control | none | `--check` of weakened `nsctl`: `$v === 'false' \|\| $v === 'off' \|\| $v === 'no'; };` (6555) → `… \|\| $v === 'no' \|\| $v === '1'; };` | I8:7683 `NO-GO (NS-G1): NOT ESTABLISHED — THE SWITCH RULE'S CONTROLS DID NOT HOLD (nsctl=bad)` | NO-GO; **caught** (base GO depends on the control) |
| **3h** K off, never judged (QD10) | `run_line108c "" "$KOFF107"` (5.18.107's printed line) | `--check` | GO; 7691 lists only `connection_quote_enabled in k, s; ai_burst_merge_enabled in k, s read on`. Then `KON107` again | GO |
| **3i** the YES settings note | `setk108 {"connection_quote_yes_hours":"24"}` | `--check` | 7694 `…: connection_quote_yes_hours in k, s` | GO; undo |

**The 3a texts:**
- LK-G1 (7654), its held clause: `; a setting held by a config.json is a note, compared after the copy (LK-CA1)`.
- I8:7687: `NO-GO (NS-G1): quote_fees_enabled in p reads on (p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s the store row; no value is read out). 5.18.108's two switches stay off at the deploy … No 5.18.107 file names either key: its set_config refuses both as unmanaged and the switch tool's set as undeclared; only a generic writer can carry one. WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). The repair is 5.18.108's own set_config, run from the release checkout against the data folder — it writes the KYC file and the store row together — connection_quote_full_enabled off first, then quote_fees_enabled, each its own command (…); never a hand edit of one file, which would leave the store row on; never this script.`
- No six-space command line.

**Weakened copy for the p/d wording:** `$(case ",$n," in *:p*|*:d*|*+p*|*+d*) printf` (7687) → `$(case ",$n," in *:x*) printf`. 3a and 3b lose the capitals sentence. **Caught.**

### NS-B1, at the DEPLOY hold (I8:13946; NS-B1 at 7727, before LK-B1's comparison and before the 6 s pause)

| Case | Plant | Run | Observable | Verdict |
|---|---|---|---|---|
| **3j** a QF switch | `hold108 … 'Type DEPLOY' DEPLOY -- fxs107 k nsb1 '{"connection_quote_full_enabled":"1"}'` | deploy | See the 3j texts below | NO-GO after DEPLOY, nothing copied |
| **3j'** control: K changed, not judged by NS | the ACTION runs `KOFF107` as printed | deploy | NS-B1 ok (7689, `…, read again after DEPLOY, before the copy`); then I8:7731 `NO-GO (LK-B1): a ladder key changed during this run — the switch tool was run meanwhile; nothing was copied (quoted_no_prices_enabled@k quoted_no_prices_enabled@s; …)` | NO-GO; `KON107` after |

**The 3j texts:**
- `NO-GO (NS-B1): connection_quote_full_enabled in k reads on … ; it was turned on during this run, after stage A. Nothing was copied. Send the log file`, then `Nothing further was done.`, exit 1.
- **No** `LK-B1` line and **no** `waiting 6 s`.
- 771a3c1 still serving; `installed108 $B108F` = 0.

**Weakened copy:** `ns_check NS-B1 "$o"` (7727) → `: ns_check NS-B1 "$o"`. The same plant then stops at LK-B1's words. **Caught.**

### SA, SA-G1 (QD18)

The rows come from QL-G1's own raw read: `sarows=`, stage A only (I8:4784–4797, 5443). The catalogue's kits are the pin's `assets/shop/catalogue.json` items with `kind` `kit` and `option` `standard` or `mini` (2 of them, `SA_KITS=2`, I8:8238).

| Case | Plant | Observable | Verdict |
|---|---|---|---|
| **3k** production's form | `reset108`'s base | as pre11: 8274 ids, 8275 capitals (B), 8279 ok | GO |
| **3l** none archived | `u99_set "plans=<base rows without A and B>"` | 8273 `SA the uCRM service plans, … : 3, none archived exactly true; 3 with no archived flag at all — …`; 8276 `SA-G1 no uCRM service plan reads archived exactly true` | GO |
| **3m** an archived plan carrying a kit's name | `u99_set "plans=<base + C>"`, where C = {`archived: true`, `name` = the `plan` of the pin's standard kit}. The name is **read at run time** from `git show "$P108F:$P/assets/shop/catalogue.json"`, never typed, and kept in a 0600 `KITN108` for 108-10. | See the 3m text below | NO-GO |
| **3m'** the name spelled differently | C's name with its case changed and its spaces doubled (Python on the read name) | the same NO-GO, because `ShopCatalogue::nameKey` lowercases and collapses whitespace | NO-GO |
| **3m''** a kit name with `archived: 1` | C with `archived: 1` | no SA-G1 stop; 8275 names C's id among the other forms; 8279 ok | GO |
| **3n** rows not read | a stand-in knob that answers 500 to the **second** `service-plans?limit=500` of a run only. `plans_500` stops earlier, at I8:5875 `NO-GO (QL-G1): uCRM's Products and Service Plans could not be read …`, before `qf_stage`. | 8267 `SA THE uCRM SERVICE PLANS' archived FLAGS WERE NOT READ AT STAGE A (QL-G1's raw read of service-plans?limit=500 through the plugin's own client kept no rows: …) — NOT ESTABLISHED, SA-G1 TOO: N-QF13 …` | GO (never a refusal, QF.15.7) |

**The 3m text** (I8:8278): `NO-GO (SA-G1): THE uCRM SERVICE PLAN(S) #<C> READ archived EXACTLY true AND CARRY THE NAME OF A PLAN PART Q'S CATALOGUE GIVES A KIT — FROM THE COPY, ON UGANDA, 5.18.108 LEAVES THEM OUT OF THE ASSISTANT'S PLAN LIST, SO PART Q'S QUOTATION WOULD REFUSE ON EVERY TURN. THE DEPLOY WAITS FOR THE OWNER'S DECISION (…). By id, never the name. Nothing was changed.` Before it, 8274 lists ids `<A>,<C>`. `grep -F -f KITN108` over the run's output gives 0. `u99_set` back at once, and again in `cleanup108`.

**Weakened copies:**
- **sa-kits** (a reader control, `SA_KITS=2;` → `SA_KITS=3;`):
  - on 3k: I8:8277 `NO-GO (SA-G1): NOT ESTABLISHED — 1 uCRM SERVICE PLAN(S) READ archived EXACTLY true (IDS <A>), AND PART Q'S CATALOGUE COULD NOT BE READ … (its kits' plans read: 2, 3 expected …)`;
  - on 3l: GO, because the control bites only where a plan reads true.
- **sa-true:** `if ($r['archived'] === true) {` (7381) → `== true`.
  - 3k reads `2 archived exactly true (ids <A>,<B>)` with no other-form note;
  - 3m'' turns into a NO-GO;
  - **caught.**

### QF-N5 (QD19)

Plants go on `$PD/data/plugin.log` (`$IN_CONTAINER/data/plugin.log`), kept with `cp -p`, as R7:1324 did.

| Case | Plant | Observable (I8:8621; mode `n5`, 6950–6971) |
|---|---|---|
| **3o** no `[master]` line | as found; if absent, one `[<mstamp>] [sales_followup] RH108SECRET- …` line | `QF-N5 durations=… reminders_last_run=… log=read master_lines=0 max_cycle_s=NOT-ESTABLISHED slow_jobs=NOT-ESTABLISHED — against reminder_hour (QF-N1); slow_jobs and max_cycle_s only where a [master] line is read, their positive control, else NOT-ESTABLISHED (root docs/77 §QF.15.3 QD19)` |
| **3o'** a `SLOW JOB` line not in master's form (the 30 Nov defect) | `[stamp] [cron] SLOW JOB followup_run 400s` | still `master_lines=0 … slow_jobs=NOT-ESTABLISHED` |
| **3p** the count against a `[master]` line | on 3o's file: `[<mstamp>] [master] Cycle complete in 7.5s` and `[<mstamp>] [master] SLOW JOB followup_run 412s` | `log=read master_lines=2 max_cycle_s=7.5 slow_jobs=1` |
| **3p'** 3p with 3o's line kept | — | `slow_jobs=2` — once the control holds every `SLOW JOB` line counts (recorded) |

**Weakened copy:** `$est = $lr === 'read' && $ml > 0;` (6968) → `$est = $lr === 'read';`. 3o' then reads `slow_jobs=1`. **Caught.**

### The settings text (QD17)

- **3q.** pre11's `--check` reads, at I8:8251: `SA the settings text (…): not v10 as the workers read it — its sha256 prefix is not the recorded fb5bf654fb7f; the store row: not v10. v10 is 5.18.107's own, … — a note`. It is lower case and a plain note; 5.18.107's capitals `NOT v9` are gone.
- **3q'** (a reader control): `anc108 sav10 'SA_TXT_V10="fb5bf654fb7f"' "SA_TXT_V10=\"${TX107:0:12}\""` (8238), then `--check`. It reads `v10 as the workers read it — its sha256 prefix is the recorded <TX107:0:12>` and `the store row: v10`. GO.

**Time.** About 26 runs. NS-B1 refuses before the 6 s pause (I8:7735), so **0 s** of sleeps. About 30 min.

---

## 108-4 — D1, the first deploy, PASSED, and everything after the copy

**4a — D1** (from `reset108`; `dep108`, DEPLOY typed). Expected, in order:

1. NS-B1 ok (7689, `…, read again after DEPLOY, before the copy`); LK-B1 ok (7734); `  …     waiting 6 s (busy_timeout plus 1 s) after LK-B1 …` (7735); QF-G1's baseline ok.
2. `gave the 49 installed file(s) …` — the count read from Git, never typed.
3. `  copy            at … — R19 judges from it`.
   - `COPY_AT` = the mtime of `$PD/workers/AiReplyWorker.php` (QD1, `COPY_MARK` I8:1790).
   - `cron/followup_send.php`'s mtime is not moved (it is not in the delta).
4. `ok container serves ba8f787`.
5. Stage R:
   - **MG-CA1** (8531), one reading: `MG-CA1 092 on a fresh copy after the copy, still whole: …`. No `waiting up to`, no `after a wait of`, no `MG-CA2` anywhere.
   - **NA-CA1** ok (8539).
   - **R7** (`db_judge`, 14969, strict): `R7 the database since this run's stage A: the migration ledger its last row the same (<rows>:092_wa_no_ai.sql:<cks16>; rows:last migration:checksum), the file … — 5.18.108 adds no migration`.
   - **LK-CA1** ok; **LK-CA2** `every _schema_checks row unchanged across the copy (<n> rows)`.
   - **SA-CA1** (8303): `SA-CA1 on stage A's own rows … each leave out exactly the 1 plan(s) stage A read archived exactly true (ids <A>) and keep every other; the planted archived true row left out by both and the planted archived 1 kept by both (the controls). … up to 10 minutes after the copy (public_prices_cache.json; browsers max-age=300 …)`.
   - **ME-CA1** a NOT YET note (8458, `the deploy run makes no poll`); **ME-CA2** one note per job (8475–8480: `ME-CA2 ai_reply (run_worker.php, …): …`, `ME-CA2 inbound_mail (cron/inbound_mail.php, …): …`).
   - **LM-CA1** ok; **LM-CA2** (8200), in 4b.
   - **AC-CA1** ok; **AC-CA2** ok (11415).
   - **R16** ok (15169); R18 ok.
6. `  …     waiting 3s for the first requests` (GUARD=3).
7. `  5.18.108 (deploy): PASSED.` (16243), exit 0.

The state file holds `QF_COPY_UNIX` and `COPY_AT`, `REDEPLOY=` empty, and **no** `MG_G1=`, `MG_CA2_SEEN=` or `BD_A=`.

| Case | Plant | Run | Observable | Verdict / weakened copy |
|---|---|---|---|---|
| **4b** LM-CA2: a late record and its zone (QD21) | in D1 itself, the hold ACTION `rh108-seed whlog_add` (webhook_log.json kept first) adds four records. **W1** `received_at` = `mstamp107(now+900)`, Kampala, zone-less, with a 108-range number in its message. **W2** the same instant written as UTC wall clock, zone-less. **W3** `mstamp107(now-3600)`. **W4** `<UTC wall clock of now+900>+00:00`, naming its zone. | D1; then `master106` and `aft108` | LM-CA2 (8200): `… a stamp that names no zone read in the plugin's zone, Africa/Kampala, and the reader's control held: …): … webhook_log.json:2/1 …` — W1 and W4 late, W1 with digits; W2 read in Kampala falls 3 h early; W3 early. The `--after-only` prints `LM-ON` with the same `webhook_log.json:2/1` (`COPY_AT` from the state file). `whlog_back` after. | note. **Weak (zone):** `return $z === null ? null : (new DateTime($v, $z))->getTimestamp();` (7987) → `return (new DateTime($v))->getTimestamp();`. **Weak (key):** drop `, 'received_at'` from the list at 7991. Each is run as an `--after-only` (LM-ON shares the reader), and each gives 8201 `… NOT ESTABLISHED — the plugin's zone could not be read or the reader's control did not hold (zone Africa/Kampala): …` — **caught** |
| **4b'** a real record | a uCRM webhook POST through the web stand-in after the copy: `whLog` stamps `received_at` = `date('Y-m-d H:i:s')` in the plugin's zone | `aft108` | LM-ON counts one more record (with-digits 0) | note (optional) |
| **4c** MG-CA1's transient-WARNING note (QD6) | hold ACTION `seed107 … log_add warning092` (log kept); count the WARNING lines first (`N0`) | deploy | 8555 `MG-CA1 migration.log holds <N0+1> checksum WARNING line(s) for 092 — the copy's own rewrite of the same bytes, which a boot read mid-write and passed over (…): MG-CA1 (…), NA-CA1 and R1 (the installed migrations/092_wa_no_ai.sql at the pin's sha256) hold, so the WARNING was transient` | PASSED |
| **4c'** the note withheld | 4c's plant plus `.alter092touch107` armed at the hold. H2 lands at stamp_copy, because 092 is on disk. | deploy | no 8555 note (`r1=bad`). MG-CA1 and NA-CA1 ok. **No line after the copy FAILs for the altered 092**: R1 reads only the 49-file delta. | PASSED (recorded; see open questions). **Weak:** `if [ -n "$ok1" ] && [ -n "$ok2" ] && [ "$r1" = "ok" ]; then` (8553) → drop `&& [ "$r1" = "ok" ]`; 4c' prints the note — **caught** |
| **4d1** SA-CA1's positive control | — | weakened deploy: `$in[-1] = ['id' => -1, 'name' => 'p-1', 'price' => 1, 'archived' => true];` (7421) → `'archived' => false` | 8300 `SA-CA1 the control did not hold: the planted row read archived true was not left out …` | FAILED — **caught** |
| **4d2** the negative control | — | `$in[-2] = [… 'archived' => 1];` (7422) → `'archived' => true` | 8301 `… the planted row read archived 1 was left out … — only true may count` | FAILED — **caught** |
| **4d3** the comparison | — | `w="-1"; [ "$SA_ARCH" = "-" ] \|\| w="-1,$SA_ARCH"` (8297) → `w="-1"` | 8304 `SA-CA1 the installed code does not leave out exactly the plans stage A read archived exactly true (<A>, beside the planted control -1): …` | FAILED — **caught** |
| **4d4** none archived | 3l's uCRM state | deploy | 8303 `… exactly the 0 plan(s) …` (`split=-1`, `feed=-1`) | PASSED |
| **4d5** `--after-only` | after D1 | `aft108` | 8290 `SA-CA1 judges the archived plans' skip in the deploy run, on stage A's own rows … --after-only reads none. …` | note |
| **4e** NA-CA1 throws: the one lead kept (QD7) | hold ACTION `ledger092 rename` (book kept) | deploy | See the 4e texts below | FAILED. **Weak:** `case "$NA_CA1_R\|$NA_P1" in "bad\|?"*) MG_SAY=na ;; esac` (8561) → `MG_SAY="" ;;`; the lead is missing — **caught** |
| **4e'** a checksum change: no lead | hold ACTION `ledger092 checksum` | deploy | 8533 MG-CA1 not whole (`cks` other). R7 FAIL: `R7 the migration ledger CHANGED since this run's stage A (…) — 5.18.108 adds no migration, and this run applies none`. No capitals lead. Verdict ends `— send the log file (never the cash sheet); do not roll back on your own unless staff or customers are affected.` | FAILED; undo, `reset108` |
| **4f** LK-CA2 exact only (QD5) | `.sc108touch` armed at the hold: one `_schema_checks` row through `rh108-seed sc_add` at stamp_copy's touch, after the baseline | deploy | `LK-CA2 a _schema_checks row changed across the copy (… → …) — none may be added or changed: neither 5.18.108's first boot nor a rollback to 5.18.107 applies a migration` | FAILED (the live counterpart of keepcheck's K4b) |
| **4g** R7 the same | — | D1 and 5f's `--redeploy` | the R7 line in 4a | ok |
| **4h** AC-CA2 (QD22) | — | D1 | 11415 ok: the two `webhook.php` files differ, cases 5 and 6 read `same` | ok |
| **4i** VN-CA4 (QD8) | — | `aft108` after D1 | `VN-CA4 judges what the deploy wrote in the deploy run, against VN-G6's baseline at the copy's start, which only that run reads (root docs/77 §QF.15.3 QD8)`; no `not taken` | note |

**The 4e texts** (stage A read 092 whole):
- 8533 MG-CA1 not whole (`table=0`);
- 8544 `NA-CA1 wa_no_ai does not read the way the worker reads it, … probe 1 threw`;
- R7 ok (the ledger is unchanged);
- the lead at I8:16239: `NO UGANDA CUSTOMER GETS AN AI REPLY: THE ASSISTANT-OFF LIST (wa_no_ai, 5.18.107'S MIGRATION 092) CANNOT BE READ THE WAY THE WORKER READS IT (NA-CA1 ABOVE, ITS FIRST PROBE) …`;
- the verdict `5.18.108 (deploy): <n> FAILED — a failure after the copy means the rollback (…), never an automatic one: Part QF's two switches off first where either reads on (QD14), then the rollback command, each alone, at the end of this summary.`;
- exit 1. Then `ledger092_undo` and `reset108`.

**Time.** About 11 deploys (D1, 4c, 4c', 4d1–4d4, 4e, 4e', 4f, plus 5f's in 108-5). Each costs **9 s** (6 s LK-B1 pause + 3 s GUARD; a FAILED deploy reaches GUARD too). About **90 s** of sleeps, plus 3 `--after-only` runs at 0 s. About 30 min.

---

## 108-5 — deploy variants

| Case | Plant | Run | Observable | Sleeps |
|---|---|---|---|---|
| **5a** DEPLOY not typed | — | deploy, answer `no` | `STOP: not confirmed`, `Nothing was changed.` | 0 s |
| **5b** deploy over a 5.18.108 install | D1's state | deploy | `the container already serves ba8f787 — skipping the deploy, running the checks` (then the `--after-only` form) | 0 s |
| **5c** `--check` over 5.18.108 | D1's state | `--check` | `--check is stage A before a deploy, and the container already serves ba8f787 (5.18.108) — run --after-only instead, its own command, alone:`, then `AFTER_CMD` alone | 0 s |
| **5d** `--after-only` under 771a3c1 | `reset108` | `--after-only` | `the container serves 771a3c1, not ba8f787` | 0 s |
| **5e** `--rollback` under 771a3c1 (`RB_NOTHING`) | `reset108` | `--rollback` | See the 5e texts below | 0 s |
| **5f** `--redeploy` after a typed rollback | `rbx108` from D1, then `dredeploy108` | `--redeploy` | See the 5f texts below | 3 s + 9 s |
| **5g** `--redeploy` refused | 108-8k's state, a switch left on in k and s through a rollback | `--redeploy` | 7687 `NO-GO (NS-G1): quote_fees_enabled in k, s; connection_quote_full_enabled in k, s reads on …`, before `Type DEPLOY` | 0 s |
| **5h** the copy did not complete (`.dhfail108` armed at the hold) | — | deploy | See the 5h texts below | 6 s |
| **5i** carried flags (`--without-bank-balance`, `--quote-company-off`, `--accept-unpriced`, `--move-list-only`; `--clear-switches` refused at parse) | — | one smoke each, optional | unchanged by 5.18.108 | 0–9 s |

**The 5e texts:**
- `the container already serves 771a3c1 (5.18.107) — nothing to roll back; running the rollback checks`;
- rb108: `LK-RB1 not judged: this run rolled nothing back …`;
- 9137 Part QF off; 9163 texts interim;
- no `Type ROLLBACK`; no GUARD (no backup).

**The 5f texts:**
- stage A: MG-G1 8595 (5.18.107's "applied by an earlier deploy" line gone); NS-G1 ok;
- the state file has `REDEPLOY=1` (13876);
- R7 "the same"; PASSED.

**The 5h texts:**
- `deploy-hybrid.sh stopped before it wrote the container's record (…)`;
- I8:13985 `deploy did not verify (rc=2): the container's record still names 771a3c1 (5.18.107), so the copy itself did not complete …`;
- `PUTBACK_HAZARD`;
- `pb_para deploy`:
  - no switch lines, because LK_B1 reads both off;
  - the restore paragraph;
  - ` NS-G1 and NS-B1 read quote_fees_enabled and connection_quote_full_enabled off before the copy (K, Q and W.1 are kept as found), so nothing here needs repair unless a switch was changed during the run, which the header forbids.`;
- `PUTBACK_CMD` alone; exit 1. Then `reset108`.

The printed command forms are at I8:1754–1766: `AFTER_CMD`, `ROLLBACK_CMD`, `REDEPLOY_CMD`, `QCHECK_CMD`, `RUNBOOK_CMD`. Each logs under `$OUT108` and is printed alone; 108-9h checks this.

**Time.** About 10 runs, about **25 s** of sleeps. About 12 min.

---

## 108-6 — `--after-only`: the owner's steps keyed on LK-AO (QD24), Q off, AC-CA2 and PERSONA with the switches on

Each case runs `master106` first, so that ME-CA1 reads PASS. The owner's steps print only after a PASSED run (I8:16260).

**6a — off/off, Q on** (after D1). `aft108 PASSED`. Expected:
- I8:16266 `  the owner's steps root docs/77 §QF.16 — 5.18.108 serves, this --after-only PASSED and LK-AO reads both of`.
- The step-0 line (16276) `0. First N-QF13 (scripts/part-e-readings.sh, read-only, its own command, its log in`; steps 1–7.
- `      $QF_FEES_ON_CMD` (16315), then prose, then `Then, only once that line has printed, the second — …` and `      $QF_FULL_ON_CMD` (16321).
- No REDEPLOY capitals.
- No product name, plan name or amount: `KITN108`, `NAMES108` and the uCRM product names in the sandbox's catalogue all grep 0.
- `scripts/part-e-readings.sh` and `scripts/dnb-ai-check.sh` appear on prose lines only, never on a six-space line.
- The summary's rollback block: `  both read off in every place by the run's latest reading of the keys — nothing to switch off now.` (16405).

**Weakened copies on 6a:**
- `if [ "$QF_AO_Q" = "on" ]; then` (16318) → `= "x"`: the full command is missing. **Caught.**
- The step-0 echo line (16276) deleted. **Caught.**

**The other states:**

| Case | Plant (writer) | Observable (I8) | Weakened copy |
|---|---|---|---|
| **6b** the REDEPLOY line | after 5f's `--redeploy` (`REDEPLOY=1`) | 16273 `THIS INSTALL WAS ROLLED BACK AND REDEPLOYED: IF THE SWITCH-ON SESSION RAN BEFORE THE ROLLBACK,` / `STEPS 1–4 MAY ALREADY BE DONE — READ N-QF13 FIRST (STEP 0).` — "may", never "were" | `"$(sed -n 's/^REDEPLOY=//p' "$STATE" 2>/dev/null \| tail -n1)" = "1"` (16272) → `= "x"` — **caught** |
| **6c** Q off | `run_line108c "" "$QOFF107"`. It calls the installed `set_config`, 5.18.108's, which manages Q. | 16310 `PART Q'S SWITCH, connection_quote_enabled, DOES NOT READ ON (LK-AO: off), AND Q MUST BE ON` … `DO NOT RUN THE LINE BELOW FROM THIS LOG:`, then `QF_FEES_ON_CMD`; 16324 `The second, connection_quote_full_enabled, is not printed: Part Q's switch does not read on.` No `QF_FULL_ON_CMD`. Then `QON107`. | — |
| **6d'** the refused order | `QF_FULL_ON_CMD` as printed by 6a, run **first** | `Not yet: quote_fees_enabled is off. Switch quote_fees_enabled on first, then this. Nothing was saved.`, exit 1; k and s unchanged | — |
| **6d** on/on | `QF_FEES_ON_CMD`, then `QF_FULL_ON_CMD`, as printed by 6a: `  quote_fees_enabled = 1`, `  connection_quote_full_enabled = 1` | See the 6d list below | — |
| **6e** one on (QD32's remedy) | `QF_FULL_OFF_CMD` as printed by 6d's run: `  connection_quote_full_enabled = 0` | 16355 `none printed: LK-AO reads quote_fees_enabled on and connection_quote_full_enabled off.`; 16362 `The switch-on is half done …, or a fault was remedied by switching connection_quote_full_enabled off alone (QD32)`. Then `QF_FEES_OFF_CMD`: `  quote_fees_enabled = 0`. | — |
| **6f** off/on (no set_config makes it) | `setk108 {"connection_quote_full_enabled":"1"}` with fees `"0"` | 16366 `connection_quote_full_enabled on with quote_fees_enabled off is not a state set_config makes …`; undo | — |
| **6g** unread (F3) | `<data>/config.json` made undecodable (fixture, kept) | if the run is PASSED: 16355 `… LK-AO reads quote_fees_enabled unread and connection_quote_full_enabled unread.` / `Not read (LK-AO above says why): no uCRM step and no command is printed.` If another check FAILs on the planted file, no steps print: record which (open question). | `[ "$(kv "$1" unread)" = "-" ] && printf 'off' \|\| printf 'unread'` (8952) → `printf 'off'`; 6g then prints the off/off steps — **caught** |

**What 6d expects:**
- LK-AO (7836): `… changed since the deploy (…): connection_quote_full_enabled@k connection_quote_full_enabled@s quote_fees_enabled@k quote_fees_enabled@s` (QD12).
- 16348 `the switch-on is done (LK-AO)`; no step reprinted.
- The rollback block (16409–16411): `connection_quote_full_enabled on, quote_fees_enabled on by the run's latest reading …`, `QF_FULL_OFF_CMD`, a prose line, `QF_FEES_OFF_CMD`.
- `pb_para sum`: `… reads on … it runs:` with no repair.
- **AC-CA2** ok (11415) with both live switches on: the drive runs under its own configuration (QD22).
- **R16** ok (15169): PERSONA with K, Q and Part QF on.

**Time.** About 9 `--after-only` runs plus about 7 printed commands: **0 s** of sleeps. About 14 min.

---

## 108-7 — ME-CA1 and ME-CA2 (QD20)

On D1's install. Each `sched` plant is kept and put back. `seed107` takes any job name (`rh107_job`).

| Case | Plant | Observable (I8) | Verdict |
|---|---|---|---|
| **7a** PASS | `master106` | 8445 `ME-CA1 PASS — … ; errors master caught are not judged — master records duration_ms 0 or more for a job that threw, so a caught throw reads PASS here; no log of master's is read (root docs/77 §QF.15.3 QD20)`; no `caught errors judged from plugin.log` | PASSED |
| **7a'** the retired log half | R7:1324–1335's `[master]` lines, plus `[master] ERROR followup_send: RH108SECRET- …` after the copy | still PASS, exit 0 (107-7a' read FAIL) | PASSED |
| **7b** poll, a cycle | `pollrun108` with followup_send at (L, −1); the action writes `event_processor` later | 8497 `ME-CA1 waiting up to …`; 8446 `ME-CA1 FAIL — followup_send started after the copy and never returned to master (duration_ms -1), and a later cycle has begun` | exit 1 |
| **7b'** poll, missed | the action re-dispatches followup_send | `the poll missed the window` | NOT YET, exit 3 |
| **7b''** poll, no cycle | budget 0, clock +420 s while polling | `master did not start a new cycle within the poll's bound: followup_send still read duration_ms -1`; 16245 `  5.18.108 (after-only): NOT YET — `, then `run it again after`, `The owner's steps (root docs/77 §QF.16) wait for a PASSED --after-only.`, and `AFTER_CMD` alone; no owner's-steps block | exit 3 |
| **7c** schedule unreadable | `sched_raw` | 8447 `ME-CA1 NOT ESTABLISHED — MASTER'S OWN RECORD COULD NOT BE READ FROM THE LIVE STORE`; 8473 for each job `ME-CA2 ai_reply NOT ESTABLISHED — …` and `ME-CA2 inbound_mail NOT ESTABLISHED — …` | no PASS line |
| **7d** copy time unknown | `COPY_AT` removed from the state file (kept, put back) | 8489 `ME-CA1 NOT ESTABLISHED — THE COPY'S TIME IS NOT KNOWN (unset), …; ME-CA2 likewise`; LM-ON `the copy's time is not known` | note |
| **7e1** ME-CA2 fail, per job (ai_reply, then inbound_mail) | job at (now−30, −1) plus `event_processor` (now, 5) | 8479 `ME-CA2 FAIL — ai_reply (run_worker.php, which loads workers/AiReplyWorker.php and through it lib/DishNetAiBrain.php, both changed by 5.18.108) started after the copy and never returned to master (duration_ms -1), and a later cycle has begun (an entry at …)`; likewise `inbound_mail (cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by 5.18.108)` | exit 1 |
| **7e2** running | (now, −1), nothing later | 8480 `… running since …, no later cycle yet — FAIL-only, a note` | note |
| **7e3** returned | (now, 5) | 8478 `… started after the copy and returned to master …` | note |
| **7e4** before the copy | (COPY_AT−60, 5) | 8477 `… not started since the copy …` | note |
| **7e5** no entry | drop the job | 8475 `… no entry in master's own record — not judged; a note` | note |
| **7e6** outside the two (the known limit) | (L, −1) on `quote_chase` (107-7d1's FAIL) and on `notify_retry`, plus a later cycle | no `ME-CA2 FAIL` line | PASSED |

**Weakened copies:**
- `ME2_JOBS="ai_reply inbound_mail"` (8381) → `ME2_JOBS="ai_reply"`: 7e1 for inbound_mail is missed. **Caught.**
- `elif [ "$n" -gt "$l" ]; then bad "ME-CA2 FAIL` (8479) → `elif false; then bad "ME-CA2 FAIL`. **Caught.**

**7z.** `master106`, then `aft108 PASSED`.

**Time.** About 16 `--after-only` runs. The three polls end at the action or the next read, about 5–10 s each; everything else is 0 s. About **25 s** of sleeps. About 22 min.

---

## 108-8 — the rollback (QD14–QD17, QD29, QD30) and V1's automatic rollback

**rb_pre108, before `Type ROLLBACK` (I8:13992).** Most cases are declined (`rbno108`, answer `no`). Each declined run asserts `STOP: not confirmed`, ba8f787 still serving, `data94` the same and no `RB_COPY_AT`. None prints `RB108 waiting`, a drain or `BD_` (QD15).

**8a — off pair**, after D1. Expected:
- 9032 `RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place (NS-G1's rule, on LK-RB0; its control held): nothing of Part QF's to turn off before the rollback`.
- 9055 `RB108 the three tax texts read QF-O12's interim sentence as the workers read them (ai_fact_kit_taxes interim, ai_fact_prices interim, connection_quote_tax_line interim; its sha256 prefix bd5a8cbf75be): nothing to restore`.
- 9069 `RB108 the settings text does not read v10 as the workers read it (other): a note — … this script prints no command that writes bot_custom_instructions`.
- 9078, the counts (8h).
- The plan note, 8i.
- The prompt: `Type ROLLBACK to put 5.18.107 (771a3c1) back over live ba8f787 — Part QF as LK-RB0 read it: connection_quote_full_enabled off, quote_fees_enabled off; K, Q and W.1 kept as they are; nothing written, …`.

| Case | Plant | Observable (I8) | Weakened copy |
|---|---|---|---|
| **8b** both on, k and s | 6d's state, made by the printed set_config commands | See the 8b texts below | — |
| **8c** fees only on | 6e's on/off state | only `QF_FEES_OFF_CMD`; no "then" line (9044 suppressed) | — |
| **8d** the p/d note | 8b plus `fxs107 p '{"connection_quote_full_enabled":"1"}'` | capitals `… READS ON IN p+k+s …`; 9036 `RB108 THE COMMANDS BELOW WRITE k AND s ONLY: WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE — RUNNING THE ROLLBACK AGAIN WILL READ IT ON AGAIN` | the case pattern at 9036 → `*[+]x[+]*` — **caught** |
| **8e** unread (F3) | `<data>/config.json` undecodable | `connection_quote_full_enabled COULD NOT BE READ; quote_fees_enabled COULD NOT BE READ (NS-G1'S RULE, ON LK-RB0): …`, both commands; prompt `… connection_quote_full_enabled unread, quote_fees_enabled unread …` | 8952 → `printf 'off'`; the 9032 off note appears instead — **caught** |
| **8f** the wording restore | 9f's state (wording saved via `qf-wording-switch-on.sh`) | See the 8f texts below | **Reader control:** `QF_INTERIM_SHA="bd5a8cbf75be"` (8902) → `"000000000000"` on 8a's state gives `(… other, … other, … other)` in capitals, so the comparison is live |
| **8g** the settings text | 8a; reader control `anc108 sav10` (as 3q') | 9069 (other); under the copy, 9068 `RB108 the settings text reads v10 as the workers read it (its sha256 prefix the recorded <TX107:0:12>): v10 is 5.18.107's own — nothing to restore` | — |
| **8h** the open YES windows and their control | See the 8h block below | See the 8h block below | See the 8h block below |
| **8i** the plan note (QD30, S1) | — | 9082 in every `rb_pre108` holds `first take the exact names off the new plans — deleted where no service uses them, otherwise renamed and archived — and only then rename the old ones back and un-archive them; never archiving alone`. Static counterpart: keepcheck. | — |

**The 8b texts:**
- 9035: `connection_quote_full_enabled READS ON IN k+s; quote_fees_enabled READS ON IN k+s (NS-G1'S RULE, ON LK-RB0): ONCE 5.18.107'S TOOLS ARE INSTALLED NONE CAN TURN IT OFF, AND A REDEPLOY REFUSES WHILE IT READS ON. ANSWER ANYTHING BUT ROLLBACK BELOW — NOTHING HAS BEEN CHANGED — TURN PART QF OFF NOW WITH 5.18.108'S OWN set_config, connection_quote_full_enabled FIRST, …`.
- `QF_FULL_OFF_CMD` alone (9039), the note (9041), 9044 `  then quote_fees_enabled, its own command, alone — refused, with nothing saved, until the line above has been printed:`, then `QF_FEES_OFF_CMD` alone (9046).
- The prompt: `… connection_quote_full_enabled on, quote_fees_enabled on …`.
- The printed commands equal 6d's (`printed108`).

**The 8f texts:**
- 9058 `THE THREE TAX TEXTS ARE NOT ALL QF-O12'S INTERIM SENTENCE AS THE WORKERS READ THEM (ai_fact_kit_taxes other, ai_fact_prices other, connection_quote_tax_line interim): … ANSWER ANYTHING BUT ROLLBACK BELOW — …`;
- `QF_RESTORE_CMD` alone (9062);
- the note at 9064.

Then the switch-off lines are run as printed, and `QF_RESTORE_CMD` is run as printed with RESTORE typed. A declined rollback afterwards reads 9055.

**8h — the open YES windows and their control.**
- **Plant.** First take the base counts from 8a. Then `rh108-seed cq_add`, with the book kept, adds assistant `out` rows:

  | Row | Conversation | `cq` | `sent_at` |
  |---|---|---|---|
  | Y1 | c1 | yes | now−1 h (UTC) |
  | Y2 | c2 | yes, in the escaped form | now−2 h |
  | Y3 | — | no | now−1 h |
  | Y4 | — | yes | now−80 h |
  | Y5 | — | yes | `RH108 not a time` |

- **Observable.** 9078 `RB108 the open YES windows: <n0+2> of the assistant's <c0+3> replies in the last 72 hours (connection_quote_yes_hours: default) carry a quotation record (cq), in <v0+2> conversation(s); 1 whose time does not parse, not counted — …`.
- **The control.** `setk108 {"connection_quote_yes_hours":"1"}`, then `clkfwd107 3700`, gives 9077 `RB108 the open YES windows are INDETERMINATE: no reply of the assistant's at all in the last 1 hours (connection_quote_yes_hours: set), so a count of 0 says nothing`. Then `cq_back` and undo.
- **Weakened copies:**
  - `nyes=*" ctl=0 "*)` (9077) → `ctl=X`: the control prints a count. **Caught.**
  - `if ((int)$r['cq'] === 1) { $n++; …` (7461) → `if (true) { $n++; …`. **Caught.**

### rb108, after the put-back (ROLLBACK typed, `rbx108`)

**8j — switches off.** Expected:
- RB108 master ok;
- LK-RB1 ok;
- 9137 `RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place after the rollback (…): Part QF leaves nothing on, and a later --redeploy is not refused for them`;
- 9163 `… nothing to restore`;
- LM-RB1 ok;
- RB `db_judge` (15838): `RB the database across the rollback: the migration ledger its last row the same …`;
- RB PERSONA (15638), which prints `($PS_RB)`;
- `RB_COPY_AT` = the mtime of `workers/AiReplyWorker.php` in `rollback-state-*.env`;
- `secs108` well under 125 s (no RB wait);
- 771a3c1 serving; then `qcheck106`.

**8k — a switch left on** (8b's state, ROLLBACK typed anyway). Expected:
- 9139 `connection_quote_full_enabled READS ON IN k+s; quote_fees_enabled READS ON IN k+s AFTER THE ROLLBACK (NS-G1'S RULE; …): 5.18.107'S set_config CANNOT TURN IT OFF — IT IS NOT ONE OF THE SETTINGS THAT TOOL MANAGES — AND A REDEPLOY OF 5.18.108 REFUSES WHILE IT READS ON. THE REPAIR IS 5.18.108'S OWN set_config, FROM THE RELEASE COMMIT, AGAINST THE DATA FOLDER: …`;
- `QF_FULL_REPAIR_CMD` alone (9144), the note (9146), the "then" line (9149), `QF_FEES_REPAIR_CMD` alone (9151), the note (9153);
- 9155 `RB108 then, after the quarantine's own --check …`;
- LK-RB1 ok, because the keys are unchanged across the rollback;
- the summary's `deploy again` paragraph.

Then, against the 771a3c1 install:

| Step | Run (as printed, `run_line108c`) | Expected |
|---|---|---|
| 8k1 | `QF_FULL_OFF_CMD` (the installed `set_config` is now 771a3c1's) | `"connection_quote_full_enabled" is not one of the settings this tool manages.`, exit 1; k and s unchanged |
| 8k2 | `QF_FEES_REPAIR_CMD` **first** | `Not yet: connection_quote_full_enabled is on. Switch it off first, then this. Nothing was saved.`, exit 1; `jv108 quote_fees_enabled` `"1"`; the store row `"1"` |
| 8k3 | `QF_FULL_REPAIR_CMD` | `  connection_quote_full_enabled = 0`, exit 0; kyc_config.json `"0"`; the store row `"0"`; the LK map changes only at that key `@k` and `@s` |
| 8k4 | `QF_FEES_REPAIR_CMD` | `  quote_fees_enabled = 0`; both `"0"` in k and s |
| 8k5 | (each repair) | See the 8k5 list below |
| 8k6 | `--rollback` (`RB_NOTHING`), then a 5.18.108 `--check` | 9137's off note and `LK-RB1 not judged`; then NS-G1 ok with `"0"` present — the GO a redeploy needs |

**8k5 — nothing left behind by each repair.** Before and after each one:
- no new `tmp.*` folder owned by 1000 in the stand-in exec's TMPDIR (`mktemp -d` runs on the host through the stand-in);
- no `vault.json` left under one;
- the live vault's sha256 and mtime unchanged;
- no new file in the data folder;
- the ledger unchanged (`set_config` runs no migration; `SqliteStore::create` applies none).

**8l — the p/d note after the put-back.** 8k's state plus `fxs107 p '{"quote_fees_enabled":"1"}'`. Expected:
- 9140 `RB108 THE REPAIR WRITES k AND s ONLY: WHERE A SWITCH READS ON IN p OR d AS WELL, SEND THE LOG FILE BEFORE ANYTHING ELSE — THIS SCRIPT NEVER WRITES EITHER`.
- After the repairs a `--check` still refuses with `quote_fees_enabled in p reads on`, plus 3a's capitals sentence. Then `fxb107 p`.
- **Weak:** the pattern at 9140 → `*[+]x[+]*`. **Caught.**

**8m — the tax texts after the put-back.** The wording is saved, the switches turned off as printed but **not** restored, then ROLLBACK typed. Expected:
- 9166 `THE THREE TAX TEXTS ARE NOT ALL QF-O12'S INTERIM SENTENCE AFTER THE ROLLBACK (ai_fact_kit_taxes other, ai_fact_prices other, connection_quote_tax_line interim): … ONCE THIS RUN HAS ENDED, PUT THE KEPT TEXTS BACK WITH QD25'S RESTORE, ITS OWN COMMAND, ALONE:`, then `QF_RESTORE_CMD` alone (9170).
- `QF_RESTORE_CMD` run as printed under 771a3c1, RESTORE typed: restored ("on 771a3c1 alike"). The kept copy is renamed `qf-wording-kept-restored-<UTC>.json`.
- `--rollback` (`RB_NOTHING`): 9163 `nothing to restore`.

**8n — V1's automatic rollback.** `v1run108`, with `.redirect108` armed at the DEPLOY hold. Expected:
- `V1 the sign-in page on the public address → … after <n> redirect(s)`;
- 14032 `  ROLLING BACK — the public address must never redirect. Every switch kept — K, Q and W.1 as found, 5.18.107's own; quote_fees_enabled and connection_quote_full_enabled read off from stage A to the copy (NS-G1, NS-B1): this run placed no Part QF quotation`;
- the QC-RB2 note;
- rb108: `LK-RB1 every ladder key, in every place, reads after the rollback exactly as before it (V1's automatic rollback: against the deploy's LK-B1)`, 9137, 9163, LM-RB1;
- the stop at 14037 `rolled back (serves 771a3c1); RB108 above reads the put-back — …`;
- exit 1, then `qcheck106`.

GUARD is not reached: **6 s**.

**8n' — not verified.** `.rbfail108` armed as well. Expected:
- 14038 `the automatic rollback did not complete — it did not verify (live=…): …`;
- `PUTBACK_HAZARD`;
- `pb_para v1`: no switch lines, the restore paragraph, the NS sentence;
- `PUTBACK_CMD` alone.

**8o — a typed rollback not verified.** `.rbfail108` armed. Expected:
- `the rollback did not verify (live=…).`, then `PUTBACK_HAZARD`;
- `pb_para rb`: switch lines where LK_RB0 read them on; `The three tax texts read QF-O12's interim sentence (rb_pre108): nothing to restore.`; ` rb_pre108 printed the off commands and the wording before ROLLBACK; if a switch was left on and 5.18.107's tools are now installed, the repair — … — is the route that remains.`;
- `PUTBACK_CMD`.

**Time.**

| Part | Runs | Sleeps |
|---|---|---|
| Declined rollbacks | about 8 | 0 s |
| Typed rollbacks (8j, 8k, 8m, 8o) | 4 | 3 s each |
| V1 runs | 2 | 6 s each |
| Redeploys between them | 3 | 9 s each |
| Repairs and restores | — | none |

About **55 s** of sleeps over about 25 runs. About 30 min.

---

## 108-9 — the final redeploy and the owner's steps run as printed; the one-block rule

| Step | Run | Expected |
|---|---|---|
| **9a** | — | 771a3c1 serving; Part QF `"0"` in k and s (8k's repairs); the three texts interim; K, Q and W.1 `"1"` |
| **9b** | `dredeploy108` (`--redeploy`) | NS-G1 ok with `"0"` present, plus the K/Q/W.1 note; MG-G1 8595; R7 the same; PASSED; `REDEPLOY=1` |
| **9c** | `master106`; `aft108 PASSED` | off/off with the REDEPLOY capitals (16273) and step 0; `QF_FEES_ON_CMD` / `QF_FULL_ON_CMD` printed and equal to 6a's |
| **9d** | step 5 as printed | `  quote_fees_enabled = 1`, then `  connection_quote_full_enabled = 1` |
| **9e** | step 6: `cd $REPO && bash scripts/qf-wording-switch-on.sh`, YES typed through the pty (`DNB_SALES_LOG_DIR=$SALES104`) | `== saved: the assistant uses the two texts from its next reply ==`, exit 0; `$SALES104/qf-wording-kept.json` mode 600 |
| **9f** | step 7: `master106`; `aft108 PASSED` | LK-AO names `ai_fact_kit_taxes@k ai_fact_kit_taxes@s ai_fact_prices@k ai_fact_prices@s connection_quote_full_enabled@k … quote_fees_enabled@s`; the steps read on/on (16348); AC-CA2 ok; R16 ok; the rollback block prints both off commands |
| **9g** | QD14's order, as printed | `QF_FULL_OFF_CMD`, then `QF_FEES_OFF_CMD` (from 9f's summary), each saving `0`; then `QF_RESTORE_CMD` (from a declined `rb_pre108`), RESTORE typed: interim again; then `rbq108` |

**9h — the one-block rule.** `blocks108` reads every `$R108/run-*.txt`. It is 107's `blocks107` widened to classify:
- `tools/set_config.php --key` lines;
- the repair (`git -C … archive … set_config.php`);
- `qf-wording-restore.sh`;
- the five deploy and put-back kinds.

Expected:
- `mixed=0 adjacent=0`, with `cmds` > 0;
- no six-space line names `scripts/part-e-readings.sh` or `scripts/dnb-ai-check.sh` (QD24: plain text only).

**The control on the control:** delete the prose line `echo "  then quote_fees_enabled, refused, with nothing saved, until that line has been printed:"` (16410). An `--after-only` with the switches on then reads `adjacent` ≥ 1. **Caught.**

**9z.** `master106`, then `aft108 PASSED`. The exit state:
- ba8f787 serving;
- K, Q and W.1 `"1"`;
- Part QF `"0"` in k and s;
- the texts interim;
- nothing kept, no trigger armed.

**Time.** **9 s** (one redeploy) plus 0 s. About 12 runs, about 15 min.

---

## 108-10 — sweeps over 104's to 108's records

| Item | Check |
|---|---|
| **10a** | Evolution: the `.n` sums over R108…R105 |
| **10b** | uCRM: GETs only over R108…R104. Each deploy-mode 5.18.108 run makes as many `service-plans?limit=500` GETs as a 5.18.107 run of the same mode, because SA and SA-CA1 add none. No `/tmp/dnb-5.18.10[4-8]-*` left. |
| **10c** | Records. Re-read 107's lists from R7 (`sweep107() { `, `sweepx107() { `, `sweepall107() { `, `sweepx106_107() { `; R7:2028–2043, after 107-10's heading) and 104's from `$H104_HARNESS105`. Add `$OUT108`'s files, including `seton-*`, `setoff-*`, `repair-*` and `qf-wording-restore-*` logs, and `$SALES104`'s `tax-wording-now-*.log`, `qf-wording-switch-on-*.log` and `qf-wording-restore-*.log`. Add **the kept JSONs no list covers**: `tax-wording-kept.json` and `qf-wording-kept*.json` (mode 0600, the sandbox's own values). In none of them: the 108 range, `RH108SECRET-`, `NAMES108`, `KITN108`. Sheets (0600) may hold plan names (QL): counted, never printed. |
| **10d** | The LK key files of 107 and 108: mode 0600, their values nowhere |
| **10e** | No `sa-plans.json` and no repair `mktemp` folder or vault copy left in the stand-in's `/tmp` (`cih_done`; 8k5) |
| **10f** | `LEFT108` ⊇ `LEFT107`. No `.*.sh` copy newer than `DEPLOY108` or `DEPLOY107` (107-10f was cut). No keep folder. No trigger (`.redirect108`, `.rbfail108`, `.dhfail108`, `.sc108touch`, `.noboot107`, `.alter092touch107`). `$U99/state.json` at its 108-pre base. |
| **10g** | The web log since `WF0X_107` |
| **10h–10i** | Failure files (`anchor-missing`, `wait104.fail`, `bad-runs` `run108-*`, `ancc107`, `ancc108`), as 107-10h and 107-10i |
| **10j** | The end state, as 9z; the checkout's status as found; `FAIL_PRE108` reported |
| **10k** | Static. `verbs108` on `DEPLOY108`: no switch-tool verb; `set_config` only inside display text; `cmds=QF_FEES_ON_CMD,QF_FULL_ON_CMD,QF_FULL_OFF_CMD,QF_FEES_OFF_CMD,QF_FULL_REPAIR_CMD,QF_FEES_REPAIR_CMD,QF_RESTORE_CMD`, each printed only — the expected line measured on the release script. No `state-5.18.108.env` holds `MG_G1=`, `MG_CA2_SEEN=` or `BD_A=`. The header's sentence `The new log lines carry no phone number, price or amount` (I8:21–22) is present. |

**Time.** 0 s; a few minutes of reading.

---

## Totals and order

| Section | Runs of 5.18.108's script (approx.) | Script sleeps and polls |
|---|---|---|
| 108-pre | 1 (+8 others) | 0 s |
| 108-1 | 6 | 0 s |
| 108-2 | 10 | 0 s |
| 108-3 | 26 | 0 s |
| 108-4 | 14 | ~90 s |
| 108-5 | 10 | ~25 s |
| 108-6 | 9 (+7 printed commands) | 0 s |
| 108-7 | 16 | ~25 s (3 polls) |
| 108-8 | 25 | ~55 s |
| 108-9 | 6 (+5) | 9 s |
| 108-10 | 0 | 0 s |
| **Total** | **~120** | **≈ 3.5 min** |

The wall time is dominated by the runs themselves. At about 1.4 min each (107's design estimate), 5.18.108's own sections take **about 2.5–3 h**, after the chain up to 107-9 (the 107 record run took 14 h 28 min in all).

**The PERSONA order** (M8 §4.3):
1. a measuring run, stopping after 108-pre10's `RH-NOTE`;
2. partT updated;
3. derive with `DERIVE_ALLOW_EXPECTED` unset;
4. commit;
5. the record run on the final `DEPLOY108`.

Until then, every deploy-mode run of the interim build stops at A10 (I8:13073) wherever the measured values differ from 5.18.105's.
