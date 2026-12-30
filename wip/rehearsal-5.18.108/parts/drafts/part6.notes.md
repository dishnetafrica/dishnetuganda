I drafted part 6 and its 74 registered texts; nothing was run or written. Every section passes `bash -n`, checked from stdin.

**How the texts were checked.** Every text is counted in I4 (`deploy-5.18.108.interim4.sh`). To prove the shell quoting is exact, I evaluated the qt108 lines through a stub `qt108` and recounted what bash actually received: all 74 match I4's counts. No key is registered twice, and none clashes with a key in part1/2/3.texts.

**How each check was checked.**
- Every `qtr108` rendering was simulated in Python against I4: each placeholder is present and no `$` is left afterwards.
- Every weakened-copy replacement is derived from its registered anchor and checked to suit weak108's assertions. That review found one defect, now fixed: `printf 'off'` is a substring of the rb_kq anchor, so weak108 would have refused it. It now carries a marker comment.

**What the part calls.** Parts 1–3 by their real signatures, and the chain's helpers. For 108-7 that includes `schedL107`, `schedath107`, `seedk107`, `sd107`, `clkfwd107` and `mstamp107`: as the map says, the sched plants go through rh107-seed.php, with KEEP107 as the keep folder. rh108-seed.php has no sched op.

**New helpers, all local to this part.** Names end in `6_108` or `7_108`, following R7's numbering such as `back4_107`. I grep-checked that none appears in parts 1–3 or in R7 or R6.
- `cntp6_108`, `lnx6_108`, `lnp6_108`, `ord6_108`, `okid6_108`, `own6_108`, `kitpat6_108`, `names6_108`, `amt6_108`, `blk6_108`, `off6_108`
- `qfc6_108`: renders the owner_cmds assignments with owner104, PDD104_IN, the script's default container, IN_CONTAINER and LOGW108.
- `wchg6_108`, `rbq6_108`, `pbl6_108`, `ao7_108`, `sdrop7_108`, `sback7_108`, `me2plant7_108`, `me2back7_108`, `why7_108`, `me2_7_108`
- `STK7_108` is this part's own keep folder. I did not use `STK108`, because part 4 owns that name (map-cases 1a).

**Values from other parts.**
- From part 3: `KITS108` and `NAMES108`.
- From the chain: `NAMES102`, `AMOUNTS102` and `QOFF107`.
- `KITN108` (part 4) is used only if it names a non-empty file. Otherwise the kit plan names are piped from the pin's catalogue in Git, never typed or written. Its count is checked against `KITS108`.

**Entry and exit.** The part expects S1 exactly as step 5 leaves it, and asserts this in 108-S1: STATE108 still in place, REDEPLOY empty, nothing kept, nothing armed. Its exit is asserted in 108-6z: S1 with both Part QF switches `"1"` in k and s, set by 6a's own printed commands, and K, Q and W.1 `"1"`. The state file, LK key, `<data>/config.json` and the budget are as at entry. Nothing is left kept, armed or weakened, and `ancc108` reports no bad anchor.

**Removals.** Every `rm` is guarded with `${VAR:?}`.

**Weakened-copy keys.** p6-qfaoq, p6-step0, p6-lkunr, p6-kqoff, p7-me2jobs, p7-me2elif.

OPEN QUESTIONS
- 6g, the real plant: I4 cannot tell me which checks fail when `<data>/config.json` does not decode. `PluginConfig::read` treats it as absent; the LK reading says `unread=d`; the qf_copy `conf` mode says `config=unreadable`. So the case asserts only what holds whatever the verdict. The summary's what-changed line says unread for both switches. The rollback block and the put-back paragraph print both off commands, because the script prints them whenever the mode is not rollback. There is no step 0, no uCRM step and no switch-on command. The 'none printed … Not read' lines appear only if the run PASSED, and there are no owner's steps otherwise. The verdict and the IDs of the failing checks go to `$R108/case/108-6g/fails` and an RH-NOTE. Design §B.14 wants 'which checks fail' asserted: the first development trial should fix that list, and it should then be written into the check.
- 6d′, the exit status: map-cases says 'exit 1', but the script is right to give 0. In I4's owner_cmds, QF_FULL_ON_CMD ends in `$(LOGW …)`, which is `2>&1 | ( umask 077; exec tee … )`. Run as printed through run_line108c (`bash -c`, no pipefail), its exit is tee's 0, so set_config's own exit 1 is not carried. The case asserts exit 0, the pin's own refusal text (counted once in Git's and in the installed set_config.php), k and s unchanged, and the refusal in the command's log. An RH-NOTE says so.
- 6g, the wording: map-cases quotes 'Not read (LK-AO above says why): no uCRM step and no command is printed.', but I4 prints 'Not read (LK-AO's reading: unread=$(kv …) nsctl=$(kv …)): no uCRM step and no' / 'command is printed. Run --after-only again' / '(check it, above), its own command, alone, and send the log file.' The script is right; the texts are registered from I4. Design §B.14 says 'no command is printed where it is not PASSED', but in every --after-only I4 still prints the rollback block's and pb_para's two off commands. I read the rule as covering no switch-on command and no uCRM step only.
- Map line numbers (I8) are not I4's. Examples: the step-0 echo is at I4:16284 (map 16276), the rb_kq anchor at I4:8959 (map 8952), ME2_JOBS at I4:8387 (map 8381). The texts are unchanged; none is quoted by line.
- 7c, 7d and 7e2–7e5: the run's verdict is recorded, not asserted, following R7 107-7c. What is asserted is each ME line, no ME-CA1 PASS where the map says so, and no FAIL from ME-CA1, ME-CA2 or LM-ON. 7b and 7e1 do assert their verdicts: FAILED:1 or NOTYET, and `fails`=1. The rest could be tightened to PASSED once the first trial shows nothing else fails.
- 6a, amounts: map-cases defines the check as names only (NAMES108, KITN108 and the catalogue's product names). I added an amounts reading over the owner's-steps block, using AMOUNTS102's whole parts plain and grouped, with a positive control on the stand-in's state.json. Keep it, or drop it to match the map?
- 5b is answered 'no', not 'DEPLOY'. While 5.18.108 serves, the script never asks, and went108 asserts no question was reached. If a build wrongly asked, 'no' stops it with nothing changed, where 'DEPLOY' would redeploy and break S1.
- master106 placement in 108-6: in 6c, 6g and 6f the close pass runs before the plant, and in 6d before the switch-on commands. That keeps master from ever running on a planted or switched-on state; ME-CA1 still reads PASS from the entries that pass leaves. The map says each case runs master106 'first'; confirm this placement satisfies it.
- 6d's exact LK-AO list names only quote_fees_enabled and connection_quote_full_enabled at @k and @s. This assumes 5.18.108's set_config stored Q's '1' in 6c′ as the same JSON value 5.18.107's stored at 108-pre3. Both are 'bool' flags on the same save path; set_config's diff from 771a3c1 to ba8f787 adds only Part QF's rules. The first trial will confirm it.
- Fixture texts: 7c's sched_raw and 6g's plant use 'RH108 not json {' with no RH108SECRET- mark, following R7's 'RH107 not json {', so no freed page of the book or the data folder holds the mark that 108-10 sweeps. 7a′'s ERROR line does carry the mark, as the map says; plugin.log is put back byte for byte.
- Typed value words, not script texts: the container 'ucrm' (cross-checked against the script's own CONTAINER default), the reading words on/off/unread, the LK fields 'd' and 'ok', the master job names (as in R7), and set_config's own Q output lines '  connection_quote_enabled = 0/1' (as part 3 types them). The Part QF switch-on lines are taken from the script's own promise sentences.
