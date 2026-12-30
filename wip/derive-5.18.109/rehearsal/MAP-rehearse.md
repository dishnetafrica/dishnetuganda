
# MAP — `scripts/harness/deploy-5.18.109/rehearse.sh`, carried forward from 5.18.108's

This map covers `rehearse.sh` only. `rh109-seed.php` and `rh109q.py` are named where `rehearse.sh` needs an op or a reader from them; their own maps are separate parts. The design that binds it is root `docs/81` §R.6.3 RD25, amended by §R.6.5 and §R.6.6. Its record pattern is root `docs/77` §QF.15.8 (R2). Where this map and those sections differ, the design is right.

Some short names used throughout:
- **S108H** is `scripts/harness/deploy-5.18.108/rehearse.sh` (4,853 lines). Line numbers are its own.
- **I109** is the interim build `…/scratchpad/d109/full1.sh` (18,404 lines, sha256 `ca28f68f…6221`). Line numbers are its own and stay put when PERSONA's values are recorded, because those replace values in place.
- **Pin**: `d8aa5ce9e64b6d1de3d2ee340587b5efd8b61c38`. **Baseline**: `3767406`.

---

## 0. RD25, quoted, and what amends it

> **RD25 — The rehearsal** (`scripts/harness/deploy-5.18.109/`) starts from 5.18.108 live as it is: `3767406`, QF off in all four places, K, Q and W.1 on, v10, 092 last, O-9's sentence at a fictitious amount reached the way the owner reached it, no E, V, U or O15 key. It is chained on 5.18.108's rehearsal and recorded in parts if one session cannot hold it (§QF.15.8's R2). It runs: stage A's refusals (a QF switch on, NS-B1, an E, V or U switch on, 094, a partial 093, the attestation declined); V1's automatic rollback with 093 applied; the first deploy; `--after-only`; the same-day steps as printed (fw-wording.sh, KB part 1, O15's ids and a refused "12,x"); H0 and H0b; the switch-on; the full layout off alone; both off; `fw-wording.sh --restore` and apply again; declined rollbacks, then rollbacks from each text state and with an E switch left on; a `--redeploy` with 093 present and whole; the one-block rule over every output. Each run alone; fictitious numbers only. *(Reason: §QF.15.8's pattern; docs/80 §FW.3.9's list as cut by A-19.)*

These rows add cases. Each case is placed in §6.
- **RVC-1 / RD27:** V1 is run both before and after 093's boot, and there is a rollback with 093 absent at its own stage A.
- **RVC-5 / RVS-2 / RD30:** a PASSED `--after-only` after the same-day steps, after H0/H0b and after the switch-on. Then a `--redeploy` after RD19's switch-offs, with O15's ids kept.
- **RVC-6 / RD31:** a put-back by hand with QF and E left on.
- **RVS-6 / RD39:** V1 and every rollback must print no restore line.
- **RVS-1 / RD35:** a PARTIAL 093 → its summary → the repair → `--after-only` PASSED.
- **§R.6.6:**
  - the keyed closing line, in four forms;
  - the repair named only for its shape (`mg093_fix`); a 093 reading that did not answer is a NO-GO of its own;
  - the PARTIAL rule: judged only where MG-CA1 did not read 093 whole; history otherwise; `MG_CA2_SEEN=partial`;
  - RD19's readings after a rollback (S5, S6, N5).
- **Hand-offs from the derivation:**
  - partT and HANDOFF: exactly one `RH-NOTE PERSONA` line and one `MEASURE ONLY` line; the tree guard counts `tests/fixtures/fw_prompt.php` in.
  - partFW: type NOTAGGED or LISTED before DEPLOY.
  - partH: the summary is run in each class — WB_A sending, none or unread; FW_OFFFORMS yes, no or unread; owner_cmds unknown; each wording class; each verdict, including PASSED — 093 NOT WHOLE.
  - partZ: four verdicts with their exit codes; FW-G1 (e) with type-ahead drained, NOTAGGED, LISTED and a decline; MG-G1 with 093 absent, present, not whole, and 092 absent; SC-CA1's folder dropped; EVU-G1's NO-GO with its repair printed; EVU-CA1 agreeing and disagreeing; O15's kit match printing `O15_CLEAR_CMD` alone; `rb_pre109`'s prompt and nothing-to-roll-back.
  - partSA (open question 6): an archived kit plan gives a capitals note and the deploy goes on.
  - fix1 and fix2: the first real book for `objsql=part`, `mg093_fix`, stray objects, a ledger row after 093, and the runner's own PARTIAL and OK lines.

---

## 1. Facts measured for this map (read-only, 27 Dec)

1. **S108H changed after its own record.** The record ran on `eeefafa` (sha256 `35a5b59f…`); the file at HEAD is `756376ea…`. Commit `246a725` (19 Dec) rewrote two lines:
   - :954 now takes the six wording files from `3302c88`, because HEAD retired the wrappers. Each retired wrapper refuses first.
   - pre7-0's comparison at :2030 now uses `3302c88`.

   **Two comparisons still read `HEAD:`**: :972 (108-infra a, expects 6 equal files) and :4500 (108-9e-0). HEAD's four retired `.sh` wrappers are two lines longer than the copies. Run as they stand, 108-infra a reads 2 instead of 6, and 108-9e-0 reads `differs`.
2. **Nothing else the 108 chain reads has changed since that record (`a5913ab..HEAD`).** That covers `wip/derive-5.18.108/`, `scripts/deploy-5.18.108.sh` and the harnesses for 5.18.106 and 5.18.107. Since chain2 (`6cbd536`), harnesses 93–107, their deploy scripts and `deploy-hybrid.sh` are unchanged too. The plugin's working tree changed in one Twig template only (`16c3c35`).
3. **S108H's 456 registered quoted texts, counted on I109:**

   | Result | Count | Keys |
   |---|---|---|
   | Same count | 274 | — |
   | Re-counted | 20 | `inf108.failp` 2→3, `failedw` 17→18, `nsg1` 50→52, `nsb1` 25→28, `nsb1tail` 1→2, `r7id` 41→59, `dbthe` 19→20, `lkca2` 21→25, `scunch` 1→2, `acrosscopy` 4→5, `noneset108` 1→2, `p4.nsb1t` 1→2, `p5.scsep` 105→109, `p5.nottaken` 3→7, `p5.mgca2` 3→39, `p5.kmg` 2→6, `p7.me2` 24→25, `rb8.nsnogo` 1→2, `p8.pereads` 10→14, `p8.aicheck` 6→7 |
   | Registered at 0, now present — 5.18.109 revives 5.18.107's machinery | 6 | `p4.mgg1w` 0→1, `p4.mgca2w` 0→4, `p5.afterwait` 0→1, `p5.kmc` 0→11, `p8.wmg1` 0→1, `p8.wmgca2` 0→14 |
   | Registered at 0, still 0 | 7 | `inf108.rb125`, `neg092108`, `p4.notv9`, `p5.kbd`, `p7.cj107`, `rb8.applied`, `p8.wbda` |
   | Gone (registered above 0, now 0) | 149 | by group: inf108 4, PERSONA/SA/MG one-offs 13, p4 20, p5 15, p6 30, p7 2, p8 21, rb8 44 |

   The gone keys include the core runner texts `inf108.rbhdr`, `rolltail`, `v1stop2` and `dbjok`.
4. **The attestation drains type-ahead** (`fw_tag`, I109:9522–9537): `read -r -s -n 1 -t 0.2` from `/dev/tty`, up to 999 characters, **before** the question is printed. S108H's `run108` writes its answer into the pty at the start (:1155–1158), so under 5.18.109 that answer would be drained. Every deploy and `--redeploy` run needs a prompt-keyed typist (§3.1).
5. **partB at the pin has another shape from 5.18.108's.** `MEASURED[k][1]` is the name `MEASURED_STATE` (`= "measured"`, `MEASURED_ON = d8aa5ce…`), not a string constant. S108H's reader (:113–127, `v.elts[1].value`) would fail on it.
6. **persona109.py's rules:**
   - Exactly one `RH-NOTE PERSONA (for the derivation's record): ` line and one line starting `MEASURE ONLY` in the log.
   - Each of the four keys once.
   - Both signatures must be `cases=12 same=12 differs=- control=same base-ignores=no`.
   - The commit given must be the pin in full.
   - The PHP text must be `8.1.x` or `8.3.x — <reason>`.
   - partT's two fields must still be empty.

   The 108 chain prints its own RH-NOTE PERSONA line (S108H:2225). **A measuring log that contains the chain would be refused.**
7. **The interim build's PERSONA:**
   - `persona_state BASE OTHER [FIXTURE]` (I109:2595–2601); `FW_PROMPT` and `FW_PROMPT_SHA` at I109:1767.
   - Three comment lines sit between the heredoc's `)"` and `persona_state() {`. S108H's slicer (:2117–2131) asserted that nothing lies between them.
   - The `PIN_ROOT` archive includes `$PLUGIN/$FW_PROMPT` (I109:14231).
   - Calls: A10 at I109:14702 and R16 at I109:16821 pass the fixture; RB at I109:17319 does not.
8. **Tools the steps print, and their guards:**
   - `fw-wording.sh`, `repair-093.sh` and `fee-amount-now.sh` each refuse while `pgrep -f 'deploy-5\.18\.[0-9]+\.sh'` matches. In the repair harness's first run that pattern matched agents' shells.
   - `repair-093.sh` logs to `DNB_REPAIR_LOG_DIR` (default `/root/dnb-5.18.109`), takes a `flock` and reads REPAIR from `DNB_TTY_IN`.
   - `fw-wording.sh` and `fee-amount-now.sh` log to `DNB_SALES_LOG_DIR` and read YES or RESTORE from `DNB_TTY_IN`.
   - `FW_WORDING_CMD` (I109:8280) is the header form, `git pull` included.
9. **Disk:** 26 GB free. `snap2` is 2.2 GB (`…/scratchpad/b108rh/snap2`, 13–14 Dec, `PASS=3551 FAILN=3`). Record part 2 of 5.18.108 (trial r3) took 2 h 17 min.

---

## 2. Every piece of S108H, carried, changed or retired

| S108H lines | What it does | For 5.18.109 | Why, with evidence |
|---|---|---|---|
| 1–61 | Header | **Changes.** It says what 5.18.109's rehearsal is. It names the R2 parts and the step records (§7), says the measuring run is made **from a snapshot only**, and lists the tools run as printed. | Fact 6; RD25. |
| 63–71 | Server guard, `H108_DIR`, `H108_ROOT`; refuses `/root/dnb-*` | **Carried.** Adds: refuse when `REHEARSE_MEASURE108` is set. Assert that `/root/dnb-5.18.109` does not exist before and after the run. | The sourced 108 cut reads `REHEARSE_MEASURE108`. `repair-093.sh` defaults its log folder under `/root`. |
| 72–86 | 0a: the committed script, or `REHEARSE_MEASURE108` | **Changes** to `REHEARSE_MEASURE109=<interim>` (`MEASURE109`/`SRC109`). In measuring mode it also refuses unless the shell was restored from snap3 (`RH109_RESTORED=1` from `devres109`). | Fact 6: the chain's own PERSONA line would break persona109. |
| 87–112 | 0b: pins read from the script; baseline = 5.18.108's own pin | **Carried, re-pointed.** `F109`; `F108_109=scripts/deploy-5.18.108.sh`; `BASELINE_COMMIT 3767406` = 5.18.108's `EXPECTED_PLUGIN_COMMIT`. | RD1. |
| 113–160 | 0c: partB's MEASURED and partT's PERSONA fields, by `ast` | **Changes.** partB's reader resolves the `MEASURED_STATE` name. It requires `MEASURED_STATE == "measured"`, every entry's `[1]` either that name or the literal `"measured"`, and `MEASURED_ON` the pin in full. partT's reader is carried. | Fact 5. |
| 161–176 | Tree guard (`tree108e`: the plugin tree outside `tests/`) and `PON108_EARLY` | **Changes** to `tree109e`: outside `tests/`, **with `$PLUG/tests/fixtures/fw_prompt.php` counted in**. Its control: the filtered pin tree holds exactly one `tests/` line, the fixture's; the whole tree has more lines than the filtered one. | partT.py:615–617; partT's open question 1. |
| 178–183 | 0d: helpers beside the file parse; no `__pycache__` | **Carried** for `rh109q.py` and `rh109-seed.php`. | — |
| 184–189 | 0e: the three wording wrappers committed and HEAD's | **Changes.** The tools 5.18.109 runs as printed must be committed and equal to HEAD: `fee-amount-now.sh` with `fee-amount.php`; `fw-wording.sh` with `fw-wording.php`; `repair-093.sh` with `repair-093.php`. The 108 chain's own 0e still runs inside the cut. | Fact 8. |
| 191–240 | `qt108`, `qtv108`, `qtcheck108` with its own control | **Carried** as `qt109`… | Design §B.9's rule. |
| 241–698 | The registry, 456 texts | **Changes wholesale.** Re-register each text on the final script, with its count measured by `str.count` and never guessed. Carry the 274 by key. Re-count the 20. **Invert** the 6 count-0 absence registrations: 5.18.109 writes `MG_G1=` and `MG_CA2_SEEN=` again (I109:15597, :9950). Keep the 7 that stay 0. Replace the 149 that are gone with 5.18.109's own texts. New families: `inf109.*`, `tag109.*` (attestation), `mg9.*` (093), `evu.*`, `fw.*`, `o15.*`, `ow.*` (owner's steps), `rb9.*`, `v109.*` (verdicts). | Fact 3. |
| 699–705 | Refuse before the chain when a text drifts | **Carried.** | — |
| 707–771 | 0s: static guard `VB108_WANT` (7 display variables, 11 plants, controls) | **Changes.** `VB109_WANT` is **measured on the final script**, never typed here. Its parts: the 20 display variables in assignment order (owner_cmds' 19 + `FW_WORDING_CMD`); `QF_RESTORE_CMD` and the QF repair pair gone; `probe` counting Q-CA6's and SC-CA1's throwaway runs; `wording=0` also covering `fw-wording.sh`, `repair-093.sh` and `seed_knowledge.php`, which are never run. **One plant per display variable** (20), plus R7's three inherited plants, the chained plant and the inert plant. `VBX109_WANT` is read by 5.18.108's reader (`rh108q.py verbs108`). | HANDOFF "Display variables"; `ctx dv109`. |
| 773–884 | 108-cut: 107's harness cut before 107-10, one folder line re-pointed, assertions (a)–(c), b2 (`qcheck106` one real second on) | **Changes to 109-cut** (§3.2). Cut S108H before its 108-10 heading (:4600). Re-point `H108_DIR` (:67). **Re-point :972 and :4500's `HEAD:` to `3302c88:`**, asserted once each — or record them as two known failures (open question 1). In part-2 mode, remove the 108 cut's own sourcing block (`H108_PREFIX="$(mktemp)"` … `rm -f "$H108_PREFIX"`). b2 is carried as it stands: the cut defines it. | Fact 1; snap2 holds 107's chain-end shell (`chain.counts`). |
| 886–916 | 108-0 checks after the chain | **Carried** as 109-0. Adds `FAIL_PRE109` and the RH-NOTE naming the chain's three known failures (known limit 10) plus the two above, if not re-pointed. | — |
| 918–938 | infra 0 and baselines (`AM0`, `WF0`, `BR0`, `ST0`, `WL0`, hook counters) | **Carried.** Adds `RF0`/`DF0`/`BF0` for 108's hooks (`rbfail108`, `dhfail108`, `sc108touch`); none may fire under 109. | — |
| 939–975 | infra a: script into the clone; `sv108`; `MW_*` | **Carried.** Adds: the tools of fact 8 are compared with HEAD's in the clone. The fetch logic for `release/5.18.109` is carried. | — |
| 976–1096 | infra b: folders, readers, `seed108`, ladder reference, `digest108` / `dgr108` with control | **Carried and re-pointed:** `OUT109`, `STATE109`, `LKF109` (`lk-key-5.18.109`), `R109`, `H109`. `XL109` reads `$X`/`$NS`/`$NSF` and the new E/V/U list lines; the `digest109` set gains the eight new keys (RD10). | RD10; RD8. |
| 1097–1118 | infra c: the delta from Git; `installed108`; `left108` | **Carried.** 72 changed, 17 added (3 runtime). `left109` must read 0 at every reset (install_commit removes added files). | I109 `EXPECTED_*`. |
| 1119–1131 | infra d: step pairs `ONP108`, `expect108` | **Carried.** | — |
| 1132–1347 | The runners | **Changes** (§3.1): every deploy-mode run is typed by prompt. `verd109` reads 4 verdicts. `aft109` accepts `PASSED093`. `rbx109`/`dredeploy109`/`v1run109` re-pointed. | Facts 3, 4. |
| 1349–1369 | infra e: `LEFT108`, the chain's leftovers | **Carried:** `LEFT109` = `LEFT108` plus 109's own triggers. | — |
| 1370–1384 | infra f/g: web server on the clock; W.8 | **Carried.** | — |
| 1385–1617 | infra h: `boot108`, H7, H8, H9, H10, H11 and controls | **Carried, re-pointed:** H7′ `.rbfail109`; H8′ `.dhfail109` (blocker = the first added runtime file's path); H9′ `.redirect109`; H10′ `.sc109touch`; H11 `plans_500_nth` reused. **New hooks** H1′, H2′, H12, H13, H14 (§3.3), each with an armed/unarmed control. | §3.3. |
| 1618–1673 | infra i: `anc108`, `weak108`, `ancc108`, `mutant108` with control | **Carried.** | — |
| 1674–1721 | `snap108`, `snapeq108`, `reset108` (S0 by `--check`) | **Changes** (§3.4). `snap109` adds the sales folder's kept copies (the fee-amount one; `fw-wording-kept.json` absent) and the stand-in's base and state. `reset109` asserts `left109=0`, 092 last, 093 absent, then a 5.18.109 `--check` GO that asks nothing. | 093's file stays on disk after a rollback (RD20). |
| 1722–1745 | infra j/k: own numbers proved free, written forms | **Carried:** `+2567001090NN`, `RH109_RANGE=2567001090`, proved free with the same reading; 106's range is its control. Mark `RH109SECRET-`. | Fictitious numbers only. |
| 1746–1754 | infra l: the pin's 092 | **Carried** (092 unchanged). **Adds infra l′:** the pin's 093 — its sha256 = `MIG109_SHA`, its md5 = `MIG109_LAST_MD5`, its `_schema_checks` count 6, each read from the script. | RD5. |
| 1755–1835 | infra m/n: EXIT trap `cleanup108`; `alone108`; readers answer | **Carried:** `cleanup109` (109's triggers first, the stand-in back to base, H12's stray table dropped where present, the 0600 names files). `alone109` also counts **any process matching `deploy-5\.18\.[0-9]+\.sh` that is not this run's** (fact 8). | Fact 8. |
| 1837–2104 | 108-pre: production state through the real writers | **Changes** to 109-pre (§5). | RD25's opening sentence. |
| 2105–2232 | pre10: PERSONA measured | **Changes** (§4). | Facts 6, 7. |
| 2233–2292 | pre11: 5.18.108 `--check` GO; SA's added requests; A14's copy time | **Carried** as 109-pre11 on 5.18.109's texts. The GO line also carries the "will be asked" sentence (I109:17748). A14 reads `$RECS/dnb-5.18.108` (link to `OUT108`, pre0d′). | — |
| 2293–2302 | pre12: snapshot | **Carried:** `snap109`, S0. | — |
| 2303–2948 | 108-1, 108-2, 108-3 | Case by case in §6 (N1–N10). | — |
| 2949–3252 | 108-5 part one, 108-4 part one, 8n and 8n′ | Case by case in §6 (N11–N17). | — |
| 3253–3442 | D1, S1, 5b, 5c | §6 N18, N19. | — |
| 3443–3618 | 108-7: ME-CA1 and ME-CA2 | **Carried** (§6 N20), plus `customer_reminders` (RVC-11). | `p7`: 25 same, 1 re-counted. |
| 3619–3773 | 108-6: owner's steps keyed on LK-AO (§QF.16 steps 0–7) | **Retires as content** (RD23, RVS-15, RD39; `p6`: 30 of 48 gone). **Its mechanics carry** into N21–N33: render each printed command from its assignment (`qfc6_108` → `cmd109`), run a refused order first, plant off/on through the generic writer, show "unread" in two forms (the real plant and the reader control). | Fact 3. |
| 3774–4353 | 108-8: rollbacks | **Changes** (N34–N43). Carried: declined rollbacks per state, 8h YES windows (RD20), 8o not verified, 8j typed with everything off, 5f redeploy, 8k repairs as printed with 8k5 "nothing left behind", 8l p planted, 8k6 RB_NOTHING. **Retire** the QD25 restore cases (8f, 8f0, 8m), 6b's REDEPLOY capitals and 8i's QD30 plans note. | `rb8`: 44 of 71 gone; I109 prints no REDEPLOY capitals. |
| 4354–4588 | 108-9: final redeploy, owner's steps as printed, 9h one-block rule | **Changes** to N44–N45. | — |
| 4589–4853 | 108-10: run alone, A13/R18, sweeps, failure files, end state, static, RESULT | **Carried** as 109-10 (N46), over 104's to 109's records. **Inverts** 10k's "no record holds `MG_G1=` or `MG_CA2_SEEN=`" for 109's records; `BD_A=` stays absent (I109 writes none). | Fact 3; I109:15597, :9950. |

---

## 3. Mechanics

### 3.1 The runners: a typist keyed on prompts

**`run109`** replaces `run108` (S108H:1142–1167). It keeps everything `run108` did: the run's `.pre`/`.t0`/`.t1`/`.rc`, vault, exec, scan, tok, uCRM and Evolution counts, `a13keep`, `r18keep` and `REHEARSE_KEEP`. It adds:
- `--type KEY=ANSWER`, repeatable and ordered. The feeder waits until KEY, a registered text, is in the run's own stream, then writes ANSWER and a newline. The stream file `R109_STREAM` is now always set. A wait that times out after 300 s is appended to `wait104.fail` and closes the pipe, so the script reads end of input.
- `--ahead WORD`: written as soon as the stage-A GO line appears, before the attestation, for the type-ahead case.
- `--notty`: run under `setsid` with no controlling terminal and stdin `/dev/null`, so `/dev/tty` cannot be opened.
- The environment adds `DNB_REPAIR_LOG_DIR=$OUT109` beside `DNB_SALES_LOG_DIR=$SALES104` (the same for `run_line109c`).

Helpers built on it:
- **`dep109`**: `--type "$(qtv109 tag109.prompt)=NOTAGGED" --type "$(qtv109 inf109.typedeploy)=DEPLOY"`.
- **`csb1run109`, `v1run109`**: NOTAGGED typed at its prompt; the hold at "Type DEPLOY" as in `hold108`.
- **`rbx109`, `rbhold109`, `rbno109`**: typed at "Type ROLLBACK to put". Rollback mode has no drain; typing by prompt keeps one form.
- **`run_line109c WORD LINE`**: carried (S108H:1170–1188). It runs a printed line exactly as printed, the word typed through the pty — **except `FW_WORDING_CMD`**. For that one the rehearsal asserts that the printed line equals `cmd109 FW_WORDING_CMD`, then removes ` && git pull origin $BRANCH`, asserted exactly once, and runs the rest. This keeps M8 §3.3's "never the header's git pull" (S108H:4484–4486).
- **`verd109`**: returns `PASSED | PASSED093 | FAILED:<n> | NOTYET | none`. PASSED093 is read from the line `  5.18.109 (<mode>): PASSED — 093 NOT WHOLE: every other check passed, and <n> of migration 093's failed (the lead above).` (I109:17996), registered.
- **`aft109 LABEL VERDICT`**: also takes `PASSED093`. It expects exit 0, no FAIL from FAIL-class checks, the NOT WHOLE line, and the closing line in the form the case names (§3.5).
- **`nogo109`**: carried (S108H:1222–1224).
- **`nogo109b`**: new, for B1 refusals (NS-B1, EVU-B1). It expects `Nothing was copied` (I109:8564), DEPLOY already typed, no backup added, and the live install unchanged.

### 3.2 The chain: the 109 cut of S108H

- **Source:** S108H cut at its single line `echo; echo "== 108-10. what the rehearsal left behind, …"` (:4600). The last heading before it is `108-9`. The last code line is the check labelled `"108-9zz `, once in the cut; between that line and the anchor there are only comment lines.
- **Edits.** Each is asserted for its anchor count, its replacement count and its result length:
  - **E1:** `H108_DIR="$(cd "$(dirname "$0")" && pwd)"` → `…/../deploy-5.18.108`, as 108 did for 107.
  - **E2, E3:** the two `show "HEAD:$f108"` comparisons (:972, :4500) → `show "3302c88:$f108"` — or not edited, with the two FAILs recorded (open question 1).
  - **E4 (part-2 mode only):** remove the 108 cut's own block from `H108_PREFIX="$(mktemp)"` to `rm -f "$H108_PREFIX"`, each once. The shell comes from snap2 instead.
- **Assertion (a):** each of these starts exactly one line of the cut — the 108 variables 109 reads, 108's guards, and every 108 function head 109 calls. Those include `run108`/`run108c`/`run_line108c`, `hold108`, `dredeploy108`, `rbx108`, `aft108`, `kvs108`/`jv108`/`js108`, `qtr108`, `owner104`, `cmd9_108`, `qw9_108`, `LEFT108`, `cleanup108`, `alone108`, `stk108` and `wleft108`.
- **Assertion (b)/(c):** after sourcing (or restoring), each is defined or set.
- **Snapshot.** At the end of the cut, a snapshot hook (§7) writes **snap3**: 5.18.108 serving after its `--redeploy` (S1′ of 108), QF '0' in k and s, the tax texts interim, K/Q/W.1 '1', archived plans A and B in the stand-in.

### 3.3 Hooks: carried, re-pointed and new

Each hook is inserted by asserted Python into the stand-in docker, the `datebin/touch` hook or the web `public.php`, at a registered anchor, with its counter on disk. Each has a control: unarmed it changes nothing; armed it fires once at its moment, then is spent.

| Hook | Where | Fires | Case |
|---|---|---|---|
| H7′ `.rbfail109` | docker, at the record read | A read naming the pin, then one naming the baseline, answers `0000000` once | N41 |
| H8′ `.dhfail109` | docker inspect of `/data`, only from `deploy-hybrid.sh` without `--check` | A blocker folder made where the release adds its first runtime file, so deploy-hybrid stops before its record | N11 5h |
| H9′ `.redirect109` | web, the sign-in page while the installed manifest says 5.18.109 | One 302. **Assert, in its control, whether the stand-in boots the store before the redirect point** (the boot line's position against `$page = …`): the ledger shows 093 applied or not after one redirected request. N17 relies on both orders. | N17 |
| H10′ `.sc109touch` | touch hook at `stamp_copy` | One extra `_schema_checks` row through `sc_add` | N16 |
| **H1′ `.noboot109`** (107's H1 revived) | web, before the boot line | 503 with a fixed body; no boot while armed | N13a, N17b, N42 |
| **H2′ `.plant093touch109`** (107's H2 revived) | touch hook at `stamp_copy` | One boot of the installed store (the pin's runner applies 093 whole); the clock 3 s on | N12a |
| **H12 `.part093touch109`** (new) | touch hook at `stamp_copy`, after H2′ | Through `rh109-seed` as the book's owner: (1) `stray093` makes a table named as 093's last index in the live book; (2) one boot, so the pin's runner applies 093 and logs **its own** `PARTIAL: 093_price_hi_lead_ask.sql — … there is already a table named …`; (3) `stray093_undo` drops that table. Result: 093 recorded once with the pin's md5 as the last row, `_schema_checks` 6/6, its last index absent — `repair-093.sh`'s **REPAIRABLE**. **Variant `.part093keep109`** skips (3): the other shape, UNREPAIRABLE. | N14, N15 |
| **H13 `.mgread109`** (new) | docker, the exec whose argv carries the word `mgledger` | Answers `?PDOException` for every reading in one run (spent when the run ends), so MG-CA1's wait ends **unread** | N13b |
| **H14 `.mg093read109`** (new) | docker, the next exec with argv word `mg093` after arming | Answers `?PDOException` once. Armed at the DEPLOY hold, so MG-G1's stage-A read is not touched and only stage R's fresh-copy read fails. | N13c |

**H12 must be checked before it is built.** Its claimed outcome must be shown in memory on a book made by the pin's runner, as the repair harness checked its 14 states: the error text is not in the runner's safe list, the self-check row counts the stray table as present (6/6), and after the drop `standing()` reads REPAIRABLE.

### 3.4 Snapshots, reset and states

| State | What it is |
|---|---|
| **S0** | 109-pre's end (`snap109`) |
| **S1** | 5.18.109 serving after D1, with `REDEPLOY` empty |
| **S1′** | After a `--redeploy` |

`reset109 LABEL` returns to S0 from anywhere:
1. `install_commit 3767406` and `chown`.
2. `drest104 pre109`.
3. Restore the files by sha256: migration.log, p/d/k, the stand-in's base and state, the kept copies in the sales folder.
4. Remove `flip-seen`; move kept entries a case left behind aside (said); `tidy109`; `qcheck106`.
5. Run a 5.18.109 `--check` and assert, through registered texts:
   - the record names the baseline; 092 on disk at the pin's sha256; no 093 file on disk (`left109=0`);
   - the snapshot's files back; the stand-in at its base; no trigger left; nothing kept;
   - MG-G1 `absent`, NS-G1 ok, EVU-G1 ok, EVU-N1 noting the five keys absent;
   - SA's notes as the snapshot's plans give them;
   - the "will be asked" sentence, and no `Type NOTAGGED` prompt;
   - GO, nothing changed.

### 3.5 Assertion families, each carried with its 109 form

1. **Verdict and exit status.**

   | Verdict | Exit |
   |---|---|
   | PASSED | 0 |
   | PASSED — 093 NOT WHOLE | 0, its own line |
   | NOT YET | 3 |
   | FAILED | 1 |
   | NO-GO (stop) | 1 |
   | Option error | 64 |

   FAIL lines from `bad093` count toward `MG093_FAIL`, never `FAIL`: the checks line reads `…, and N of migration 093's, counted apart (never a reason to roll back)`. **The keyed closing line** (`MG093_WHY`, I109:17972–17977) is asserted in the form the case sets up:
   - **(B)** a recorded 093 not whole → `a rollback cannot repair it and would block every redeploy until its repair`;
   - **(U)** `MG_WAIT` unread → `whether a boot has applied 093 is not established — …`;
   - **(R)** `MG093_SAY` unread → `whether it is whole is not established — …`;
   - **(W)** otherwise → `the runner applies it at the next boot under either release; --after-only reads it again`.

   It is asserted in each of its three homes: the NOT WHOLE closing line, NOT YET's `093:` line, and FAILED's `…, and N of migration 093's besides … DO NOT ROLL BACK FOR THIS — nothing reads 093; <why>; send the log.` No 093 line may say that an AI reply stops (RD6/RD35).
2. **Refusals.**
   - Stage A: the NO-GO text, then `Nothing was changed. Send the log file.`; exit 1; no question asked; `quiet109` shows nothing changed.
   - B1 (NS-B1, EVU-B1): `Nothing was copied`; DEPLOY already typed.
   - Attestation declined: the `FW-G1 (e) declined at <UTC>` note, the NO-GO (FW-G1 e) line, "Nothing was changed", **no `FW_TAG` line in the state file** (the stop comes before the `printf`), no backup added.
3. **The state file** (`sget109`, the last line wins). After a deploy it holds:
   - `MG_G1=absent|present`, `QF_COPY_UNIX` ≤ `COPY_AT`;
   - `MG_CA2_SEEN=1|partial|0|nowait`;
   - `WB_A`, `WB_CLAIMS`, `WB_LEDGER`;
   - `FW_TAG=NOTAGGED@<UTC>` or `LISTED@…`;
   - `FW_B`, `FW_WHP`, `FW_KITP`, `FW_FEEP`, `FW_KITPL` — ids only;
   - `REDEPLOY` empty or 1; plus 5.18.108's keys.

   No price and no name are in any state file: grep the names files and the fictitious amounts' digit forms, expecting 0; the control is that the same reading finds them in the fw-wording log.
4. **Logs.** Each printed command, run as printed, writes its own log in `$OUT109`, mode 600, holding the line it printed. `fw-wording-*.log` and `fee-amount-now-*.log` sit in the sales folder, mode 600. The repair's log and `repair-093.lock` (empty, mode 600) are in `$OUT109`. Every run's last line asks for the LOG FILE.
5. **Names, numbers, amounts.**
   - The fee and support products' names and every kit plan's name are read from Git at run time into 0600 files (`NAMES109`, `KITA109`) and are never typed.
   - The fictitious amounts (§5) may appear only in the fee-amount and fw-wording logs and kept copies. **A count of 0 is required in every run's output, every `$OUT109` log and every state file.**
6. **The one-block rule** (N45), over every output, the tools' too.
7. **A13/R18** kept per run; `locks=dropped` is a FAIL; no case is re-run (§7.4).
8. **"Never printed".** No `qf-wording-restore`, `QF_RESTORE_CMD`, `QD25`, `INTERIM SENTENCE AFTER THE ROLLBACK`, `§QF.16`, `N-QF13 FIRST` or `surcharge and plans` in any output (RD39, RVS-15). `scripts/repair-093.sh` never appears on a command line, only in prose.

---

## 4. The measuring run (PERSONA)

**Mode:** `REHEARSE_MEASURE109=…/scratchpad/d109/full1.sh`, restored from **snap3** by `devres109`, never from scratch (fact 6).
- **109-0a** refuses unless partT's `PERSONA_MEASURED_ON` and `PERSONA_MEASURED_PHP` are both `""` and `RH109_RESTORED=1`.
- **109-0b** prints `RH-NOTE 109-0: MEASURE ONLY — … (sha256 <16>…)`. That line must **not** begin with `MEASURE ONLY`: persona109 counts lines starting with it. S108H's note (:902) already puts it after `RH-NOTE 108-0:`; keep that.

The steps run in order:

1. **pre10-0, the state PERSONA reads.** QF off in four places; K, Q and W.1 '1' in file and store row; O-9's sentence in all three texts, classed by `FA_RE` and round trip, never by a sha of the sentence; `ai_hardware_expert` on; the RH107SECRET- settings text; no E, V, U or O15 key; 3767406 serving.
2. **Slice PERSONA's code from the script.** Take `PERSONA_PHP` and `persona_state` from `DEPLOY109` with registered boundaries. Re-register `pstate109` (`persona_state() {   # persona_state BASE_ROOT OTHER_ROOT [FIXTURE] — …`) and the two exec lines (I109:2598, :2600). Allow exactly the three `# ` comment lines between `PHP\n)"\n` and the function, asserted.
3. **Roots.**
   - `BASE`: `git archive 3767406 CHK_PARTS`.
   - `PIN`: `git archive d8aa5ce CHK_PARTS AP_TEST LEGAL_TEST FW_PROMPT`, as the script's own line (I109:14231).
   - `NEG`: BASE with the brain's `return $this->buildSystemPrompt($context);` given an appended line, asserted.
   - **New fixture controls:**
     - `FXZ`: a copy of the pin's fixture with replacement 1's old text altered, so it occurs 0 times. Its sha differs, so it is passed with the copy's own sha (a `pers109` environment override of `FW_PROMPT_SHA` for this call only).
     - `FXS`: the real fixture with a wrong `FW_PROMPT_SHA`.
4. **`pers109 BASE OTHER [FIXTURE]`.** Run the sliced code as the script runs it, with `FW_PROMPT_SHA` the script's own, under the clock, as the book's owner.

**Assertions:**
- `PSA` = `persona_state BASE PIN PIN/FW_PROMPT`, the A10 form. Expected `cases=12 same=12 differs=- control=same base-ignores=no`.
- `PSR` = `persona_state BASE <the pin's whole tree> <fixture>`, the R16 form; must equal PSA.
- `PSB` = `persona_state BASE <installed 3767406>`, with no fixture: the RB form, the same value.
- `PSN` (NEG) reads every case differing and `control=differs`: caught.
- `FXZ` answers `?repl:sales:0`, or the `?repl:<case>:0` form the code gives; a zero count must refuse.
- `FXS` answers `?repl:fixture`.
- Both signatures are RD16's value. **Anything else is a finding for the design, never recorded**: the run says so and the engineer stops.

**PHP:** `pre10'` carried (S108H:2196–2207). `PROD` is read from partT's `PERSONA_PROV` (`production runs PHP 8.1.34`). The text is `8.3.6 — no PHP 8.1 in the rehearsal's container (/usr/bin/php8.3 only; the stand-in docker runs the host's php); production runs 8.1.34`, read through the exec path, never typed.

**Output:** exactly one line:

`  note  RH-NOTE PERSONA (for the derivation's record): PERSONA_SIGNATURE="…" PERSONA_RB_SIGNATURE="…" PERSONA_MEASURED_ON="<d8aa5ce… in full>" PERSONA_MEASURED_PHP="…" — measured with QF off, K, Q and W.1 on, O-9's sentence at a fictitious amount, no E, V, U or O15 key (RD16, QD23)`

S108H:2225's trailing comparison clause is kept. Its own text holds no second `KEY="` form, so persona109's `findall` reads each key once. Then:

`RESULT: <p> passed, <f> failed — of them <FAIL_PRE109> before 5.18.109's own sections, <f−pre> since`

`MEASURE ONLY — not a record of 5.18.109's rehearsal`

The exit status is `[ FAILN = FAIL_PRE109 ]`.

**Afterwards, by hand, each its own command:**
1. `python3 -I wip/derive-5.18.109/persona109.py <log> d8aa5ce9e64b6d1de3d2ee340587b5efd8b61c38 --dry-run`
2. The same without `--dry-run`.
3. Derive twice without `DERIVE_ALLOW_EXPECTED`, byte for byte the same.
4. Commit `scripts/deploy-5.18.109.sh`.

**In the record run:** 109-0b requires `on=<40 hex> php=set` and `tree109e(ON) == tree109e(pin)`. pre10″ cross-checks PSA, PSB and the PHP text against the committed script's `PERSONA_SIGNATURE`/`PERSONA_RB_SIGNATURE` and partT, as S108H:2208–2221 did.

---

## 5. 109-pre — production now (S0), through the real writers

**Entry (snap3):** 108's S1′.

| Step | What it does | What is asserted |
|---|---|---|
| pre0 | What 108-9 handed over | 3767406 (5.18.108) serving, the baseline = `P108`; K/Q/W.1 '1' in k and s; QF '0' in k and s; texts interim (`qw9_108`); ledger rows = migration files at 3767406, last 092; 093 not on disk. |
| pre0d | Link `$RECS/dnb-5.18.108` → `OUT108` | It carries `COPY_AT`, so 5.18.109's PREV_STATE and A14 read 108's records (S108H:1946–1950's form). |
| pre1 | **QF '0' → absent**, as production has them | Production never set them (QF.15.9). Each key cleared with 5.18.108's installed `set_config --clear`, full first, run as 5.18.108's DV_OWNER form with `--clear` (keepcheck K5's known form). Each line asserted; the key absent in k and s. Open question 2: keep '0' instead. |
| pre2 | The stand-in uCRM's products | Atomic, asserted Python on `base.json`, as pre8 did. **The fee product** (name read from the pin's own exact-name rule in `scripts/fee-amount.php`, into 0600 `NAMES109`) gets a **fictitious whole price, 123456**. **The support product** (name from the pin's catalogue `fees`, the same file) is present, not archived, at a fictitious price, not kept off the forms. Two kit hardware rows mirror the pin's kits (names from Git, `KITA109`). Asserted: rows kept, other keys unchanged, mode 0600; the products route serves them. |
| pre3 | **O-9 the way the owner reached it** | Precondition: no process matches the tools' pattern; `scripts/fee-amount-now.sh` is HEAD's. Run as the owner ran it (`cd $REPO && bash scripts/fee-amount-now.sh`, YES typed through the pty, the header's `git pull` left out). Its saved line; exit 0; the three texts in k and s classed `o9` with amount equal to 123456 by round trip, never printed; its kept copy mode 600. Control: run again → nothing to do. |
| pre4 | E, V, U and O15 keys absent | All eight new keys absent in p, d, k and s, read by `rh109q` keys. Measured fact behind it: 5.18.108's `set_config` refuses all eight. |
| pre5 | Win-back today | `notification_dedup` present with 0 `WB*` rows; `wa_auto_sends` with 0 winback rows. |
| pre6 | Follow-ups | `followup_auto_send` as the workers read it, noted (RD14). |
| pre7 | Settings text | The RH107SECRET- text (v10 cannot be planted; S108H:1982–1988's note carried). |
| pre8 | Own numbers | Range, forms and names files (infra j/k's reading again at S0). |
| pre9 | Archived plans | A and B from 108 still in the stand-in; SA reads them as 108 did. |
| pre10 | PERSONA | §4. **The measuring run stops here.** |
| pre11 | 5.18.109 `--check` on S0 | GO: MG-G1 absent, QF-G2 093 ok with 8 statements and 6/6 plus neg093, NS-G1 ok, EVU-G1 ok, EVU-N1 five keys absent, SA notes, SA-G1 as a capitals note, FW-G1 (a)–(d) and FW-N1, WB-N1 none, the "will be asked" sentence, no prompt. A13 kept. A14 reads 5.18.108's copy time via pre0d. pre11e (SA adds no uCRM request) is carried. |
| pre12 | Snapshot | `snap109` → S0, with its control (S108H:2293–2301). |

---

## 6. Scenarios, numbered by step

Each case keeps its plant first and puts it back. Each weakened copy is run with `mutant109`, its output kept apart and the copy removed.

### Step A1 — stage A: BASE_DIFFERS and MG-G1 (S0 → S0)

- **N1 — BASE_DIFFERS** (S108H 108-1 :2403–2532), carried.
  - 1a: `tools/set_config.php` the pin's → NO-GO before any reading, with the put-back paragraph whole (`pb_para`'s per-key rule).
  - 1b: set_config the baseline's and **another changed file the pin's** — the first `EXPECTED_CHANGED` entry other than COPY_MARK, set_config and manifest, because webhook.php is no longer in the delta (RD17).
  - 1c: edited by hand.
  - 1d/1f: `--rollback` and `--move-list-only` over 1a's tree.
  - 1e: manifest says 5.18.109.
  - 1z: S0 again.
  - The `p4.pb*` texts (gone) are re-registered from I109's `pb_para` (I109:10784).
- **N2 — MG-G1 on 092** (108-2 :2558–2652), carried. 2a GO; 2b 092 absent with H1′ armed; 2b′ the remedy (5.18.108's runner applies 092 at a boot); 2c/2c′; 2d–2f.
  - **2a′ inverts:** 5.18.109 writes `MG_G1=` and `MG_CA2_SEEN=` (`p4.mgg1w` 1, `p4.mgca2w` 4). Asserted on the script and in D1's state file (N18).
- **N3 — MG-G1 on 093** (new; RD5, §R.6.6 N6). Each run is a `--check` then a deploy, both refused, `nogo109`. Plants go through `rh109-seed ledger093` on the live book (kept first), under 5.18.108.

  | Case | Plant | Expected |
  |---|---|---|
  | N3a | 093 present and whole: a whole 093 via the pin's runner on the live book (`boot` with the pin's migrations folder copied beside it) — the state a rollback leaves | GO; MG-G1's "a redeploy after a rollback" ok line; `MG_G1=present` |
  | N3b | **094 after a whole 093** (`_migrations` row `094_rh109.sql`) | NO-GO with the `…or a migration after 093` wording |
  | N3c | **094 with 093 absent** | NO-GO |
  | N3d | **A partial 093 in the repairable shape** (recorded, the last index absent) | NO-GO **naming `scripts/repair-093.sh`**. The same state through `repair-093.sh --status` reads REPAIRABLE, nothing changed — the two agree. |
  | N3e | **A partial 093 in another shape** (`lead_ask_at` INTEGER; or recorded from other bytes) | NO-GO saying no tool of this release repairs the book; the repair not named. `--status` reads UNREPAIRABLE. |
  | N3f | 093's column alone, with no ledger row | NO-GO |
  | N3g | **093 unread** — a docker hook answers stage A's `mg093` exec once with `?x` | NO-GO "NOT ESTABLISHED"; no claim about the ledger (N6) |

  Every NO-GO reads "Nothing was changed", exit 1, never the question.

  **Weakened copies:**
  - `mg093_fix` always true → N3e names the repair: caught.
  - MG-G1's `""|"?"*` arm removed → N3g falls to the "not whole" text: caught.
  - QF-G2's neg093 not run → its negative control's line missing: caught.

### Step A2 — the switches (S0 → S0)

- **N4 — NS-G1 and NS-B1 on QF** (108-3 :2673–2781), carried.
  - 3a/3b: on in p or d (fixtures) → NO-GO **with no command printed** (partNS S4), plus the p/d capitals.
  - 3c–3e: k alone, s alone, both through `saveOverrides`.
  - 3f: off values present.
  - 3g: the weakened copy counting '1' as off.
  - 3i: a YES setting.
  - 3h/3j′: K off and on by 5.18.108's printed lines.
  - **3j: NS-B1** — `connection_quote_full_enabled` set in k at the DEPLOY hold, **after NOTAGGED typed** → `nogo109b`.
  - **The remedy run** (RD7): 5.18.108's own off pair, `cmd9_108 p8.asgfulloff` then `p8.asgfeesoff`, run as rendered, full first → `--check` GO.
- **N5 — EVU-G1, EVU-B1, EVU-N1** (new; RD8, RVC-4).
  - For each of `existing_customer_enabled`, `winback_ended_enabled` and `customer_standing_enabled` (generic writer `setk109`, as a FIXTURE: 5.18.108's tools refuse the keys): on in k+s → NO-GO naming `key:k+s`, then **`EC_REPAIR_CMD` (or `WB_…`/`CS_…`) printed alone** with `  <key> = 0` noted.
  - **Run the printed repair as printed** under 5.18.108: the git-archive pipe into a `mktemp -d` folder as the owner. Assert `  <key> = 0`, exit 0, the folder gone (8k5's reading with its control) → `--check` GO with `0` present.
  - The same key in **s alone**, and **in p**, **in d**: the p/d capitals "SEND THE LOG FILE BEFORE ANYTHING ELSE", and the repair writes k and s only (8l's shape: after it a `--check` still refuses on p).
  - Off values present (`0`, `false`, `off`) → ok.
  - **EVU-B1:** E set in k at the DEPLOY hold → `nogo109b`.
  - **EVU-N1:** Part E's four settings and `ai_plan_exclude_ids` planted → reported with places and O15's id count, never judged, GO.
  - Weakened copy: evuctl forced ok with the rule's in-memory '1' read as off → caught by the plant in k reading GO.
  - Undo each plant; S0 by `reset109`.

### Step A3 — stage A readings and the attestation (S0 → S0)

- **N6 — SA** (3k–3n, 3q), carried on 5.18.109's texts.
  - **3m′ is new in meaning:** plan C, archived exactly true and carrying a kit's plan name (`KITN109`), now gives a **capitals note and GO** where 5.18.108 refused (RD11; partSA's open question 6).
  - 3n is carried with H11 and `plans_500_nth` measured.
- **N7 — QF-N5** (3o–3p′, with the weakened copy), carried.
- **N8 — FW-G1 (a)–(d) and FW-N1** (RD12, RD14, RD28). One `--check` per text state. States through the generic writer (fixtures, kept first): S0's O-9; interim; FW plain (`QuoteTaxLine::TEXT` read from the pin); FW with an amount; a recorded UCC form (from the script's own class list); an RH109SECRET- text; empty; mixed. Each is reported as its class, never refused and never with the amount.
  - (b): the support product present, archived, absent (stand-in `u99_set`).
  - (c): the standard records.
  - (d): an active row named like the support product in `kyc_devices.json`, on a copy.
  - FW-N1 names `followup_auto_send` and "about 300 follow-ups a month".
  - No line holds the fictitious amount.
- **N9 — WB-N1** (RD13, RD33).

  | Case | Setup | Expected |
  |---|---|---|
  | (none) | S0 | "win-back today … controls held", WB_A none |
  | (sending) | `rh109-seed wb_add`: one `WB<id>` claim through NotificationService's own dedup writer, dated today on the clock, plus one winback ledger row | capitals "TODAY'S WIN-BACK IS SENDING" |
  | (table absent) | `notification_dedup` renamed on the copy-side plant, kept first | "NOT ESTABLISHED" |
  | (reader control) | a copy whose `wb` mode answers `?x` | "COULD NOT BE READ" |

  `WB_A` is written only by a deploy, so it is asserted in N28.
- **N10 — FW-G1 (e), the attestation** (RD12e, RD40). Each run is from S0, each a deploy (no `--redeploy` unless named).

  | Case | Typed | Expected |
  |---|---|---|
  | N10a | `--check`; `--check --redeploy` | The sentence (I109:17748) present; no `Type NOTAGGED` prompt; GO; nothing changed |
  | N10b | `no` at the prompt | Declined: note, NO-GO (FW-G1 e) text, "Nothing was changed", exit 1, no `Type DEPLOY` line, no `FW_TAG` in the state file, no backup |
  | N10c | `--ahead NOTAGGED`, then `no` at the prompt | **Declined**: the early NOTAGGED was drained |
  | N10d | `--notty` | Declined: no terminal is no answer |
  | N10e | `LISTED`, then `no` at Type DEPLOY | "attested LISTED at <UTC>" ok line; `not confirmed`; nothing changed |
  | N10f | NOTAGGED then not DEPLOY | = N11 5a |

  Weakened copy: the drain loop removed. Under N10c's typing it reads `attested NOTAGGED` then `not confirmed`, because the `no` lands at DEPLOY: caught.

### Step B — variant first deploys (S0 → deploy → reset, each)

- **N11 — 108-5 part one** (:3023–3070), carried.
  - 5a: NOTAGGED, then `no` at DEPLOY.
  - 5d: `--after-only` while 5.18.108 serves.
  - 5e: `--rollback` while 5.18.108 serves (RB_NOTHING): "nothing to roll back"; no restore line; the five switches read off.
  - 5h: `.dhfail109` → "deploy-hybrid.sh stopped before it wrote the container's record".
- **N12 — 093's first apply** (107's D2–D10, revived for 093).

  | Case | Setup | Expected |
  |---|---|---|
  | N12a | H2′ (boot at stamp_copy) | PASSED; `QF_COPY_UNIX ≤ applied_at < COPY_AT`; MG-CA1 ok; MG-CA2 OK line; R7 `applied`; LK-CA2 exactly `+093:6/6` |
  | N12b | The pin's runner booted at the DEPLOY hold (`csb1run109` action: `boot109` with the pin's migrations) | MG-CA1 note "093 was applied before this copy began … A0 makes such a 093 harmless"; PASSED |
  | N12c | 093's checksum WARNING appended to migration.log at the hold, beside the OK line | MG-CA2 tar-straddle note; PASSED |
  | N12d | migration.log unwritable to the owner at the hold (restored after) | "NOT ESTABLISHED — NO OK LINE FOR 093 … THOUGH THE LEDGER HOLDS IT"; `MG_CA2_SEEN=0` |
  | N12e | **A PARTIAL line planted before the run, 093 then applied whole** (FIXTURE, the runner's form) | MG-CA2 **note** with no OK-line clause; **never a repair in a first deploy's own run** (review N4); PASSED |
  | N12f | **OK and PARTIAL lines both** (the PARTIAL planted, then the boot's OK) | the note names **another boot that ran 093 whole at the same time**; PASSED |
- **N13 — the keyed closing line's forms** (§R.6.6 N1/N2). Each is a deploy from S0.

  | Case | Setup | Expected |
  |---|---|---|
  | N13a (W) | `.noboot109` armed at the hold; disarmed after the run | MG-CA1 "not in the live migration ledger after a wait of 60 s"; R7 "DID NOT MOVE" as `bad093`; `MG_CA2_SEEN=nowait`; **PASSED — 093 NOT WHOLE**, exit 0, lead "WAS NOT IN THE LIVE LEDGER …", closing line (W). Then `master106` boots, so 093 is applied, and `aft109` reads **PASSED**: R7 loose either, MG-CA1 ok, MG-CA2 OK line now. |
  | N13b (U) | H13 armed at the hold | `MG_WAIT=unread`; lead "COULD NOT BE SEEN … AT THE END OF MG-CA1'S WAIT"; closing (U); PASSED093, exit 0 |
  | N13c (R) | H14 armed at the hold | MG-CA1 "093 could not be read on a fresh copy … NOT ESTABLISHED"; lead "COULD NOT BE READ AFTER THE COPY"; closing (R); PASSED093 |
  | N13d (B) | — | = N14 |

  **Weakened copy:** WHY93's first arm reading `MG093_BROKEN` from a misspelled name → N14 prints (W) where (B) is due: caught.
- **N14 — the PARTIAL chain** (review 1; RVS-1; §R.6.6). One chain, from S0.
  1. **Deploy** with H12 armed at the hold (NOTAGGED, DEPLOY). Expected:
     - H12 spent once; the PARTIAL line is the runner's own (log093 reader: `PARTIAL=1 OK=0`);
     - MG-CA1 FAIL "093 on a fresh copy … is not whole (…objsql=part…)", **naming `scripts/repair-093.sh`**;
     - MG-CA2 FAIL "holds a PARTIAL line for 093 (1)" (judged: `rp=fix`, first deploy);
     - R7 `applied`; LK-CA2 `+093:6/6`;
     - **PASSED — 093 NOT WHOLE**, exit 0; lead "MIGRATION 093 IS NOT WHOLE (… MG-CA1)"; closing **(B)**;
     - the checks line counts 093's apart;
     - state `MG_G1=absent`, `MG_CA2_SEEN=partial`; the deploy run's owner steps: none (WB_A none);
     - the rollback block: "nothing to switch off".
  2. **NOT YET form:** `--after-only` before master's pass (`pollrun`, as 108-7's no-cycle case) → NOT YET, exit 3, its `093: N of its checks failed … DO NOT ROLL BACK FOR THIS … (B)` line, AFTER_CMD alone.
  3. **FAILED form:** a weakened copy with SA-CA1's positive control flipped (4d1's anchor) and `--after-only` → FAILED, exit 1, `…, and N of migration 093's besides … (B) …`.
  4. `master106`, then `aft109 PASSED093`. The owner's steps are printed with "(093 NOT WHOLE above: none of these steps waits on 093 …)"; FW_WORDING_CMD is printed (texts O-9).
  5. **`repair-093.sh --status`** as its header gives it, `git pull` left out: REPAIRABLE, exit 0, nothing changed, no lock taken.
  6. **`repair-093.sh`**, REPAIR typed:
     - Precondition: nothing matches the tools' pattern.
     - Expected: backup made beside the book (VACUUM INTO, checked); three PHP runs as the book's owner and none as root beyond the two JSON reads; WHOLE read back; its next step named for 5.18.109 (the deploy's `--after-only`, its own command); log and lock in `$OUT109`, mode 600; ledger unchanged.
  7. **`aft109 PASSED`:** MG-CA1 ok; MG-CA2 **note** "from a boot that ran it in part … MG-CA1 reads 093 whole now … a repair by hand", with no OK line beside it; plus "stage R of the deploy read a PARTIAL line for it instead (MG_CA2_SEEN=partial)".

  **Weakened copies:**
  - MG-CA2's judged arm ignoring `rp` (only first-deploy) → in step 7 the note still reads; then a copy dropping `[ -z "$ok3" ]` → step 7 FAILS on MG-CA2: caught.
  - The repair's REPAIRABLE gate removed is the repair harness's W1; not repeated here.
- **N15 — other shape after the copy.** `.part093keep109`: the stray table stays. MG-CA1 FAIL **without** naming the repair ("no tool of this release repairs the book"); lead (B); `--status` UNREPAIRABLE, exit 1. `reset109`.
- **N16 — 4c/4c′, 4d1–4d4, 4e/4e′, 4f** (:3078–3224), carried on 092 and SA-CA1. **4f** with `.sc109touch`: LK-CA2 FAIL "a _schema_checks row changed across the copy", where only `+093:6/6` is allowed.
- **N17 — V1's automatic rollbacks** (RVC-1; RD39).
  - **N17a, after 093's boot:** `.redirect109` armed at the hold, in H9′'s boot-first order. V1 FAIL, ROLLING BACK; RB109 LK-RB1 against LK-B1; RB's ledger rule `either` (stage A read 093 absent); **no restore line**; `pb_para v1` with no QF line; exit 1; 3767406 serving. Then `qcheck106`, then a 5.18.109 `--check --redeploy`: MG-G1 **present** (093 applied before the rollback), GO.
  - **N17b, before 093's boot:** `.noboot109` and `.redirect109` together. Boot-first, H1′'s 503 comes before the boot and the redirect point: V1 FAIL '→ 503 after 0 redirect(s)', `.redirect109` unspent, **no automatic rollback** (V1 rolls back only on a redirect); FAILED, exit 1, 093 never booted, keyed (W). Then the owner's `--rollback`, ROLLBACK typed, `.noboot109` taken away at its hold — a rollback with 093 absent at its stage A (RD27): PASSED; RB's ledger rule `either` reads 'moved by exactly 093, applied at a boot'; LK-RB1's rows '+093:6/6' keyed on the rollback's stage-A ledger; 093 whole with applied_at ≥ RB_COPY_AT — 3767406's runner at the put-back's first boot applies the file left on disk (RD20/RVC-1). Then `master106` under 5.18.108 (093 already whole) and `--check --redeploy`: MG-G1 present, GO. *(Amended at part 3's integration: B4's decision (a), a typed rollback — rh109-b3 notes-B4 B4-2.)*
  - **N17c, not verified:** `.rbfail109` beside it. The rollback's stop: PUTBACK_HAZARD, `pb_para rb` per key.

### Step C — D1 and S1 (S0 → S1)

- **N18 — D1, the first deploy.** `dep109` (NOTAGGED at its prompt, DEPLOY at its prompt), 4b's late webhook records at the hold, carried. Expected:
  - PASSED, exit 0, A13/R18 kept;
  - `FW-G1 (e) attested NOTAGGED at <UTC>`; state `FW_TAG=NOTAGGED@…`;
  - MG-G1 absent; MG-CA1 ok; MG-CA2 OK; R7 applied; LK-CA2 `+093:6/6`;
  - after the copy, the three switches judged **off** and the other five as stage A read them (RD30); `LIVE_STATUSES [1,3]`; `show` off;
  - FW-CA1 ok (planted −1/−2 controls; every printer's tax line; strip; cache named);
  - O15-CA1 key-absent build equal to withhold-only;
  - **SC-CA1** refusals and controls (`12,x` refused; `7, 41` accepted on a throwaway folder; the folder dropped; never printed);
  - EVU-CA1 equal to stage A's show; WB_A none → **no owner step in the deploy summary**;
  - the state-file keys of §3.5(3);
  - the rollback block: "all five read off … nothing to switch off now" (QF absent); `RB_BACK`/`RB_STAYS` printed alone.

  4a's ordering (NS-B1, EVU-B1, LK-B1, 6 s pause, baselines) and 4h (AC-CA2 now comparing identical files, RD17) are carried. Then `master106` and `aft109 PASSED`. **The owner's steps:**
  - "the same day": the wording step prints `FW_WORDING_CMD` (class `o9:same`) with RVS-11's sentence;
  - KB part 1, both commands;
  - O15 (`exn=0`) prints `O15_SET_CMD`;
  - the checks; H0 and H0b with commands;
  - QF: FW_OFFFORMS `no` → "NOT YET: … No command is printed";
  - H0c **last**, with the Part X sentence and `WB_ON_CMD`.

  Every printed command equals `cmd109 <VAR>`.
- **N19 — 5b, 5c** (:3421–3442), carried. Also `5c′`: AFTER_CMD alone after the STOP.
- **N20 — 108-7, ME-CA1 and ME-CA2** (:3443–3618), carried on 5.18.109's job list (RD18). **Adds 7f:** `customer_reminders` FAIL-only. A planted `[master]` start with no return in master's own format, a later cycle begun → FAIL. Before its 09:00–17:00 window on the clock → a note, not a FAIL (RVC-11).

### Step D — the same-day steps, as printed (S1 → S1)

- **N21 — the wording.**
  1. Precondition: no process matches `deploy-5\.18\.[0-9]+\.sh`.
  2. Run `FW_WORDING_CMD` as printed with the pull removed (§3.1), YES typed: `== saved …`, exit 0; the kept copy (O-9's three) mode 600, holding the amount 123456 only in it and the log; k and s classed `fwamt`.
  3. `fw-wording.sh --status` → read only.
  4. `master106`, then `aft109 PASSED` (**RD30, after the same-day steps** — after N23). Step 4 reads "Done … The price was not compared … run it again if the fee's price changes".
  5. Control: `fw-wording.sh` again → "nothing to do".
  6. **Price changed:** `u99_set price_of=<fee id>:234567`. `--after-only` still reads "Done" (not compared). `fw-wording.sh` YES → saves the new amount; the kept copy stays the first write's. Then put the price back with `u99_set`.
- **N22 — Knowledge Base part 1.**
  - `KB1_DRY_CMD` as printed: its one line reports the fee row as 1 to be added; **no KB row written** (KB digest by key before = after); its log.
  - `KB1_CMD` as printed: added 1, corrected n; the row present.
  - Control: the dry run again → none.
  - **Hand edit** (`rh109-seed kb_edit` on a seeded row) → the dry run reports it edited by hand, the write leaves it alone; undone.
- **N23 — O15.**
  - **The owner's typo first:** the printed line with `--value 12,x` in place of the confirmed ids (asserted one substitution) → exit 1, "is not a list of uCRM plan ids", the key absent in k and s.
  - Then `O15_SET_CMD` as printed → `  ai_plan_exclude_ids = <ctx o15_ids>`, k and s set.
  - `aft109 PASSED`: O15-CA1 names each id against the two confirmed and the planted id kept; the key-absent item skipped; step O15 "Done" (`exn=2`); LK-AO names the key as changed since the deploy.

### Step E — H0, H0b, the switch-on (S1 → S1)

- **N24 — H0 and H0b.** `EC_ON_CMD`, then `CS_ON_CMD`, each as printed: `  … = 1`. Then `aft109 PASSED` (**RD30, after H0/H0b**): EVU-ON — E: `LIVE_STATUSES` and `show` read on; U: `show`. H0 and H0b read "done". The H0/H0b text carries RVS-13's test-number rule.
- **N25 — FW_OFFFORMS gating the QF on pair** (RVS-12).
  - **no** (N18's state): "NOT YET … No command is printed".
  - **unread:** a state-file fixture appending empty `FW_WHP=` (kept first) → "NOT ESTABLISHED — FW-G1 (b)–(d) … NO SWITCH COMMAND IS PRINTED".
  - **Reader control:** a copy whose `fw` mode answers `?x` → the same.
  - **yes:** `rh109-seed keepoff_add` — the support product kept off the forms through the installed catalogue's own setter, by `FW_WHP` from the state file, never typed. `--after-only` prints the AI-check QF-CK3 sentence and `QF_FEES_ON_CMD`, then the second command (Q on).
  - **yes with Q off:** Q off by its printed line, run as printed → capitals, the first command "for reference only", "The second … is not printed". Q back on.
- **N26 — the switch-on as printed.**
  1. **The refused order:** `QF_FULL_ON_CMD` first → set_config's own refusal, nothing saved.
  2. `QF_FEES_ON_CMD` → `  quote_fees_enabled = 1`.
  3. `QF_FULL_ON_CMD` → `= 1`.
  4. `aft109 PASSED` (**RD30, after the switch-on**): on/on; step 8 printed with `KB2_DRY_CMD`, then `KB2_CMD`.
  5. Run both, with the counts lines and the TOTAL row present.
  6. `aft109 PASSED`; the rollback block prints the two QF off commands, prose between.
- **N27 — the full layout off alone, then both off.**
  - `QF_FULL_OFF_CMD` as the summary printed it → `= 0`; `aft109 PASSED` on/off: "half done … no command".
  - `QF_FEES_OFF_CMD` → `= 0`; `aft109` off/off: since FW_OFFFORMS reads yes, the on pair is printed again.

### Step F — the summary's classes (S1 with fixtures, each undone)

- **N28 — H0c's three placements** (RD33, RVC-16).
  - **Deploy run, sending:** from S0, `wb_add` planted, then `dep109` → stage A capitals "SENDING"; after PASSED the summary's "the owner's steps … one now" block with H0c **first** and `WB_ON_CMD`; state `WB_A=sending`. Then `master106` and `aft109`: order `h0c fw kb o15 ck h0 qf` (H0c first). Reset.
  - **Deploy run, unread:** from S0, the WB-N1 reader-control copy → summary "win-back today NOT ESTABLISHED …"; no H0c command in the deploy summary; state `WB_A=unread`. Then `--after-only` → H0c **last** with "ITS PLACE IS NOT ESTABLISHED".
  - **none:** N18 → H0c last.
  - **after-only from the state file:** append `WB_A=sending` to S1's state file (kept first) → H0c first; remove `WB_A` lines → `wb_rec` "HOLDS NO WIN-BACK READING", H0c last with "NOT ESTABLISHED".
  - **H0c done:** `WB_ON_CMD` as printed → `aft109` "Done — LK-AO reads winback_ended_enabled on"; then `WB_OFF_CMD`.
- **N29 — owner_cmds unknown.** A reader-control copy whose `owner_cmds` returns 1: its first line, registered, becomes `return 1`.
  - Expected: PASSED; each step arm that prints a command prints "NO COMMAND CAN BE PRINTED … NEVER AS ROOT; SEND THE LOG FILE" instead (KB, O15, H0, H0b, QF, H0c), and no six-space line holds `tools/set_config.php` or `seed_knowledge.php`.
  - The rollback block, with E on: "<key> not read off: no command is printed …".
  - `FW_WORDING_CMD` is still printed: it does not depend on owner_cmds.
- **N30 — the wording classes** (RD32). `--after-only` per class, each set by the generic writer (kept first):
  - interim, absent (all three removed), FW plain, legacy → the `fw-wording.sh` command;
  - `fwamt` → Done;
  - mixed (O-9 in two, FW-with-amount in one) and other → capitals "NOT ONE TEXT … SEND THE LOG FILE", no command;
  - unread (reader control) → NOT ESTABLISHED.
  - For mixed: `fw-wording.sh` refuses it, nothing changed. Run it to prove the printed sentence true.
- **N31 — O15 kit match** (RD34). The stand-in gains plan X carrying the standard kit's plan name (`KITN109`, 3m's mechanism). `ai_plan_exclude_ids` is set to X through the printed command, its value altered by asserted substitution.
  - `aft109 FAILED`: O15-CA1 FAIL naming X, and **`O15_CLEAR_CMD` alone between blank lines**.
  - Run it as printed → the key cleared. `aft109 PASSED`. Then restore the confirmed ids by `O15_SET_CMD`.
- **N32 — EVU-CA1 disagreeing.** `winback_ended_enabled` set **in the store row alone** (generic writer) → `aft109 FAILED` on EVU-CA1: the reader on, the tool's show off, deliberately, partH's words. Undone → PASSED.
- **N33 — `fw-wording.sh --restore`, then apply again.**
  - Restore, `no` typed → nothing changed.
  - Restore, `RESTORE` typed → the three back to O-9's; the kept copy renamed `fw-wording-kept-restored-*.json`.
  - `aft109` → the wording command printed again.
  - `fw-wording.sh`, YES → FW with the amount; a new kept copy.

### Step G — declined rollbacks (S1, each answered `no`, `rbq109` "nothing changed")

- **N34 — `rb_pre109` per state** (RD19, S5/S6/N5, RD39). Each is asserted on registered `rb9.*` texts, with no restore line.

  | Case | State | Expected |
  |---|---|---|
  | (a) | QF both on (N26's state) | capitals; QF off commands alone, full first, prose between |
  | (b) | On in p too (fixture) | p capitals |
  | (c) | QF fees alone on | — |
  | (d) | E on; V on; U on, each alone (printed commands) | capitals; `EC/WB/CS_OFF_CMD` alone, in RD19's order |
  | (e) | All five off | nothing to switch off |
  | (f) | d undecodable (fixture) | S6/N5's sentences: "the reading will not change on its own … ROLLBACK is typed once each printed command has run …" and "send the log first where p or d could not be read" |
  | (g) | Texts `fwamt`, `o9`, interim, mixed | one text → "true under 5.18.108's live block: nothing to restore"; mixed named |
  | (h) | 8h's YES windows (QD29/RD20) with control | — |
  | (i) | Any | the ROLLBACK prompt's default `RB_PRE_SAY` |

### Step H — typed rollbacks and redeploys (S1 → S1′)

- **N35 — rollback from FW-with-amount, all off** (`rbx109`). Expected:
  - PASSED; 3767406 serving; every changed file the baseline's; LK-RB1; master 5.18.108's; QC-RB1 over the 17 added files (093's file named as reached by 3767406's runner glob); QC-RB2; D2=A;
  - RB's ledger rule `same` (093 present at stage A);
  - **no restore line**; the texts "nothing to restore"; `RB_BACK` printed; `qcheck106`.
- **N36 — `--redeploy` with 093 present and whole** (RD30: O15's ids kept).
  - `--check --redeploy` → GO, MG-G1 present, EVU-N1 notes the O15 ids.
  - `--redeploy`, NOTAGGED and DEPLOY typed → PASSED; `REDEPLOY=1`; R7 `same`; LK-CA2 exact with no row added; MG-CA1 "applied by an earlier deploy" note; MG-CA2 "no OK line … a redeploy"; `MG_G1=present`; `MG_CA2_SEEN=0`; O15's key kept → S1′.
- **N37 — rollback from the O-9 state.** `fw-wording.sh --restore` first, then `rbx109` → texts O-9 "nothing to restore". Then `--check --redeploy` and `--redeploy`.
- **N38 — rollback from the interim state and from a mixed set** (fixtures). Each: RB109 names the class and prints no restore. Redeploy.
- **N39 — rollback with E left on.**
  - `EC_ON_CMD` as printed; ROLLBACK typed anyway. Before the question: capitals plus `EC_OFF_CMD` alone. After the put-back: "existing_customer_enabled READS ON … AFTER THE ROLLBACK" and **`EC_REPAIR_CMD` alone** (RD31).
  - Run `EC_REPAIR_CMD` as printed under 5.18.108 → `= 0`; the mktemp folder gone (8k5's reading and control).
  - `--check --redeploy` → EVU-G1 ok; `--redeploy`.
- **N40 — rollback with QF left on.** Both on, ROLLBACK typed. RB109 QF capitals with **5.18.108's own off pair** in true words, never "cannot turn it off": the refused order first (fees while full is on → refused), then full, then fees.
- **N41 — not verified, then put back by hand** (RVC-6). `.rbfail109` armed, with QF full on and E on, ROLLBACK typed. The stop: `PUTBACK_HAZARD`, then `pb_para rb` — the QF keys "on either tree", E "on the pin's tool, else the repair". `PUTBACK_CMD` alone. Run it as printed, then the repairs as printed → 3767406, all off.
- **N42 — a rollback with 093 absent at its stage A** (RVC-1/RD27). From S0, deploy with `.noboot109` (N13a's state), no boot since. `rbx109` → RB's ledger rule `either`; LK-RB1 through `lk_mg_g1`. Then `master106` (5.18.108's runner applies 093 from the file on disk) and `--check --redeploy` → MG-G1 present.
- **N43 — `--rollback` while 5.18.108 serves (RB_NOTHING) after the repairs** (8k6 carried): the five read off; a `--check` reads NS-G1 and EVU-G1 ok with '0' present.

### Step I — the final redeploy and the one-block rule

- **N44.** `dredeploy109` → S1′. `master106`. `aft109 PASSED`: the owner's steps read done where done — wording Done, O15 Done, H0/H0b done, QF off/off with the pair printed (FW_OFFFORMS yes), H0c as WB_A reads. This is the exit state.
- **N45 — the one-block rule** (9h carried, :4567–4580).
  - `blk109` over every `run-*.txt`, the tools' outputs included. **Kinds:** set_config `--key` lines (QF, E, V, U, O15, `--clear`), the git-archive repairs, `seed_knowledge.php`, `fw-wording.sh`, and the deploy, rollback, redeploy, `--after-only`, `--check` and put-back commands.
  - Expected: no line holding two commands; no two command lines without a prose line between; no reading script (`part-e-readings.sh`, `dnb-ai-check.sh`, `fee-wording-readings.sh`) and no `repair-093.sh` on a command line.
  - The reader's control is a planted file.
  - **The control on the control:** a copy whose summary rollback block drops its two prose lines per key. Its `--after-only` with two switches on prints the commands adjacent, and `adjacent ≥ 1` must be caught. That run is made in N26's on/on state and read here, like 9h's.

### Step Z — 109-10 (S108H 108-10, carried, plus 109's own)

- **N46:**
  - Run alone: `alone109`, including the tools' pattern.
  - A13 and R18 summaries; Evolution not called by any run; uCRM GETs only (the fee read included); no token copy.
  - Sweeps over 104's to 109's records.
  - The fictitious amounts only where allowed; names files 0 hits; numbers.
  - LK key files mode 600; the stand-in's `/tmp`; SC-CA1's and the repairs' mktemp folders gone.
  - Fixtures' leftovers: `LEFT109` none, kept 0, no weakened copy in the clone, no stray H12 table.
  - Web log: no new Fatal or Parse error.
  - Failure files: 106's, 107's and 108's sections against their baselines, and 109's own: anchor-missing, `wait104.fail`, bad-runs, `ancc109`.
  - End state: S1′, everything as N44 left it.
  - **Static:** `verbs109` = `VB109_WANT`; the script unchanged since infra a; 109's records hold `MG_G1=` and `MG_CA2_SEEN=` (10k inverted) and no `BD_A=`.
  - `/root/dnb-5.18.109` absent.
  - The RESULT line.

---

## 7. Run order, resuming after a restart, and the record's parts

### 7.1 The step machinery (`wip/rehearsal-5.18.109/dev/`, development and record alike)

- **`devsnap109 SNAPDIR`** is a function the harness calls at a **step boundary** (a top-level marker line `# ══ STEP109 <id> ══`, asserted once each). It does the following:
  1. Checkpoints the book.
  2. Saves trap, options, functions and variables (devsnap108's rule).
  3. Records each server process's argv, env, cwd, out, err and owner, then stops them.
  4. `tar`s `$SB` plus its own `/tmp` entries.
  5. Writes `where` and `clock` (the clock's reading `fnow104`).
  6. Writes **`$REC/step-<id>.done`** atomically by rename. It holds: PASS, FAILN, FAIL_PRE109, the step's own passed and failed counts, start and end UTC, the sha256 of the harness, the script, the step's log and the snapshot tar, and the id of the snapshot the step started from.
  7. Exits 0.
- **`devres109 SNAP=<snap(id-1)> STEP=<id>`** is devres108 (fact 9's file), re-pointed:
  1. Unpacks; refuses if `$SB` exists.
  2. Re-records the quarantine's identities.
  3. Re-spawns the servers and maps their PIDs.
  4. **Puts the clock at the snapshot's own reading plus 60 s**, by rewriting the offset file. Asserted: `fnow104 − clock ∈ [60,120]`.
  5. Exports `RH109_RESTORED=1`.
  6. Runs the harness text: 109-0's early guards (from the top to the sourcing block), **skips** the sourcing block, skips everything after it up to `# ══ STEP109 <id> ══`, runs to the next marker, then calls `devsnap109`.
- **`seq109.sh`** runs the steps in order:
  - It skips a step whose `.done` exists.
  - Before each step it waits until nothing else runs. The pattern covers rehearsals, `tests/run.sh`, the release suite's runner (from 21:00 UTC, `suite_resume.sh`), and **any process matching `deploy-5\.18\.[0-9]+\.sh`**. Patterns are written so they cannot match themselves.
  - It keeps at most **three snapshots**: `snap2`, the latest done step's, and the one being written. The older is deleted only after the newer step's `.done` is written. Disk is 26 GB; a snapshot is about 2.5 GB.
  - It writes a status line per step: start, end, verdict.
  - It runs detached. A session end leaves it running; a reboot kills it, and the next start resumes at the first step without `.done`.
- **Where things live.** Snapshots and step records go in the scratchpad (`rh109/`), which survived reboots before (snap2 since 14 Dec). Each step's `.done` and the tail of its log are copied into `wip/rehearsal-5.18.109/record/` for the engineer to commit as the record.

### 7.2 The steps and the record's parts

| Part | Steps | Starts from | Ends at | Content |
|---|---|---|---|---|
| **1** | — | — | snap2 | **chain2**, 13–14 Dec, `6cbd536`: 3,551 ok, 3 FAIL (known limit 10). Reused as part 1 **if** 109-0 asserts from Git that nothing the chain reads changed since `6cbd536` — fact 2, re-checked at the record's commit. |
| **2** | P2.1 108-pre to 108-3z; P2.2 108-5 and 108-4 part one with 8n/8n′; P2.3 D1, S1, 5b/5c, 108-7; P2.4 108-6 and 108-8 step 7; P2.5 108-8 steps 8–10; P2.6 108-9 | snap2 (part-2 mode: E4 removes the 108 cut's own sourcing block) | **snap3** | 5.18.108's own sections through the 109 cut. Boundaries are 108's own `echo; echo "== 108-…"` headings, each top level. Expected: 108's own checks pass, except 108-10's (cut), and the chain's three FAILs (plus two if E2/E3 are not taken). |
| **3** | 109.0 (109-0 after the chain, 109-infra, 109-pre, snap109 = S0); A1 (N1–N2); A1b (N3); A2 (N4–N5); A3 (N6–N10); B1 (N11, N12); B2 (N13, N15); B2b (N16); B3 (N14); B4 (N17, F17b/F17c); C (N18, N19); C2 (N20); D (N21–N23); E (N24–N27, N45's control run); F (N28a/b with N31); F2 (N28's S1 cases, N29, N30, N32, N33); G (N34); H1 (N35–N38); H2 (N39–N40); H2b (N41–N43); I (N44–N45); Z (N46) — 21 steps, five of them split at case boundaries before the first trial (part 3's integration, rh109-b3 INTEGRATION.md) | snap3 and each step's own | — | 109's own sections. Each step should run under 60 minutes; the first development trial measures each, and a step over 60 minutes is split at a case boundary. |

### 7.3 Order of work (design §D's order, one release on)

1. Build the guards, the cut, the machinery and 109-pre. Make **dev snap3** by running part 2 from snap2.
2. **The measuring run** from dev snap3, with `REHEARSE_MEASURE109=full1.sh`. It stops after pre10 with `MEASURE ONLY`. Then persona109 (`--dry-run` first), derive twice byte-identical, commit the script.
3. Build steps A1–Z, each tried from its development snapshot. A script defect goes back to the derivation, and partZ and keepcheck109 are re-run.
4. The harness's review (two read-only lenses: cases and mechanics), with a refuter.
5. **The record.** Part 2, then part 3, on the committed script and harness, alone, **declared before it starts**. Its result is recorded whatever it is. Development snapshots are never the record's.

### 7.4 Rules for resuming

- A step whose `.done` exists is never re-run, whatever its FAILs: no case is re-run to get a pass (design §B.10).
- A step interrupted by a reboot or a session kill has no `.done`. Its partial log is kept as `step-<id>.attempt-<n>.log`, named in the record as an interrupted attempt, not a result. The step is then run again **whole**, from its start snapshot.
- A `locks=dropped` in a completed step is that case's FAIL.
- Every step's first act is 109-0's guards: the script, the pins, partB/partT, the quoted texts and the static guard, read again. A changed file refuses the step.
- The record's total is the sum of the parts' `.done` counts:

  `RESULT: <Σ passed>, <Σ failed> — of them <chain's 3 (+2)> before 5.18.109's own sections`

  It is written by `post109.sh` from the `.done` files, never from memory.
