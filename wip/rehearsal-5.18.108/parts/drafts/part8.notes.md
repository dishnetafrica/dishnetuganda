Part 8 (rehearse.part8.sh) drafted read-only: 108-9 (9-0, 9a–9g with 9g'–9g5, 9h, 9h', 9zz) and 108-10 (10-0, 10-0', 10a–10k with 10e', 10f', 10h'), then the RESULT line in R7's exact form, with `[ "$FAILN" = 0 ]` as the last command. There are 34 checks: 18 in 108-9 and 16 in 108-10.

What I verified, in memory only (no file written):
- **Syntax.** `bash -n` passes on both sections.
- **Assembler rules.** No qt108 line appears in the code. The part opens with a `# ═` box line, so the assembler's first-line rule is met.
- **Texts and keys.** Every key the part quotes is registered, either in parts 1–3's texts or in my 41 `p8.*` lines. Every `p8.*` text is used. Each COUNT was measured on I4 with Python `str.count`. Each texts line round-trips through `shlex.split` to (`qt108`, key, text, count).
- **No typed values.** There is no commit, hash, line number or 108-range number in the code (all grep 0).
- **cmd9_108.** It renders the script's own assignments of the five display commands. For all five I4 assignment lines, its output is byte-equal to bash's own evaluation of the same line (`QF_FEES_ON_CMD`, `QF_FULL_ON_CMD`, `QF_FULL_OFF_CMD`, `QF_FEES_OFF_CMD`, `QF_RESTORE_CMD`).
- **blocks108 on the controls.**
  - 9h's reader control file reads `mixed=1 named=1 adjacent=0`, so the expected value is `110`.
  - Two set_config six-space lines with no prose between them read `adjacent=1`, which is 9h's control-on-the-control shape.
- **The tools' own lines.** Each is counted once in its tool: `== saved: …`, `bash scripts/qf-wording-switch-on.sh`, `== restored. The copy is renamed`, and `THE TWO PART QF SWITCHES DO NOT BOTH READ OFF`.
- **QW_SAVE.** The regex finds each of the two QW_SAVE texts in qf-wording.php exactly once.
- **Kit-plan names.** Counted only, never shown: the pin's two kit-plan names occur 0 times in I4, the wording tools and R7.

Entry and exit states:
- **Entry (9a).** As design §F step 10 leaves it: 771a3c1 serving, Part QF "0" in k and s, the texts interim, K/Q/W.1 "1". 9a also asserts that no `qf-wording-kept.json` exists, because 9e's switch-on refuses if one does.
- **Exit.** 9zz asserts S1′: P108 serving, REDEPLOY=1, K/Q/W.1 "1", Part QF "0" in k and s, texts interim, nothing kept, LEFT108 none. 108-10j asserts the same end state plus the checkout's status as found.

Helper names are new and suffixed so they cannot collide with parts 4–7: cmd9_108, qw9_108, lnew9_108, spq108, sub108, sweep108, sweepx108, sweepall108, sweep104_108, wlogs108, keptj108, allrec108, recs108, shts108, nhit108, tmpl108, snapsha108.

How 108-10 is read:
- **Sweeps.** 107's four sweep lists are re-read from R7, with the backslash-continued line joined; 104's three from `$H104_HARNESS105`, as R7 did.
- **Run alone.** ALONE108 is now a check: both the 108-infra reading and a fresh one must be 0. The control is this rehearsal's own process, found via part 3's PGC108.
- **A13/R18.** The kept lines are summarised by reading kind. `dropped` must be 0, and each must read `held` somewhere.

OPEN QUESTIONS
- Map 9c asks for 9c's printed QF_FEES_ON_CMD/QF_FULL_ON_CMD to be 'equal to 6a's'. Part 6 is not built and its variable names are unknown. This part instead holds every printed Part QF command (9c, 9f, 9g) against the script's own assignment, rendered with this sandbox's values (cmd9_108). In memory, that rendering is byte-equal to bash's evaluation of I4's five assignment lines, so 6a's lines are equal by transitivity. If part 6 keeps 6a's printed lines in a variable, a direct equality can be added to 9c.
- Map 9g places 'then rbq108' after the restore. rbq108 compares data94, the state file and the LK key with readings rbno108 took just before its own run, and the restore rewrites kyc_config.json and so moves data94. So rbq108 is called directly after the declined rollback, and the restore follows it. A second declined rollback (9g4/9g5) then reads the texts interim: 'nothing to restore', no restore printed.
- 9h's control on the control (map: delete the prose line between the summary's two off commands; an --after-only with the switches on then reads adjacent ≥ 1) cannot run at 9h, because 9g has already switched both off. Its weakened --after-only is made right after 9f, behind master106, and kept in mutants/. 9h reads it, beside 9f's unweakened run of the same state reading 0. In I4 the deleted line sits near 16420, not 16410 as the map says; it is quoted by text, registered count 1.
- 10b 'as many service-plans GETs as a 5.18.107 run of the same mode': implemented as 108's set of counts ⊆ 107's, both non-empty, per kind (GO --check; PASSED deploy or --redeploy). Each count comes from the run's own ucrm record through planreq108. A 108 run under a uCRM state 107 never had could fall outside 107's set: 3n's plans_500_nth (if a 500 triggers a retry), or a different crm_auth_token state (requests through the token client too). The check names both sets, for classification at the first trial.
- 10e′ carries M8's '10e' (R7's 107-10e: 107's numbers and its marker in data) beside the map's own 10e (the /tmp leftovers). Two changes from R7:
- R7's control 'the book holds 107's numbers' relied on bytes left in freed pages, which 108's writes may reuse. It is replaced by the same regex finding them in FORMS107 and FORMS108. The marker's control stays the book's live store row (the 107-pre5 settings text).
- 108's RH108SECRET- is not judged in the data folders. The archived plans' names come from uCRM, and the plugin's caches of uCRM plans (for example prices.php's public_prices_cache.json) may hold them by design. The 108 range is judged there strictly.
- Sheets: QL's sheets list uCRM plans by name, so the RH108SECRET- archived names will appear in them. NM108F (which contains RH108SECRET-) would therefore hit every sheet. Sheets of every release are split out by path and scanned with NM107F (the chain's names) and FORMS108. Their NAMES108 and KITN108 hits are counted, never printed (design §B.5). All other records are scanned with NM108F, FORMS108, NAMES108 and KITN108, each expected 0.
- KITN108 is assumed to be part 4's (case 3m) variable naming a 0600 file of the pin's kit-plan names, with no empty lines. The 108-9 preamble refuses when KITN108 is unset. 10c checks it: non-empty, 0600, no empty line, and live against the pin's catalogue in Git. If part 4 uses another name or shape, integration must align it. NAMES102 is optional: its 9c reading reads 'unread', and fails, when it is not set.
- The keep entries reset108 moves aside (`$R108/case/<label>/kept-superseded`) are copies of the data. They are excluded from the sweeps, like backups, and the cases are listed in an RH-NOTE. Whether any case that claims to put back its own plant appears there is left to the reader of that note: build notes, part 2.
- 10f′ judges plugin.log for 'RH107SECRET- a thrown error' (R7's own reading) and for any RH108SECRET- line (108-7a′'s planted `[master] ERROR … RH108SECRET-`). This assumes part 7 removes those plants. If 7a′ keeps them by design, the reading must say so in part 7, not be dropped here.
- 9-0 asserts that neither UCRM_CONTAINER nor IN_CONTAINER is exported in the rehearsal's environment: run108 passes the environment through, and the renderings use the script's own defaults. A development runner that exports either would be named by that check.
- Build notes say ALONE108 'becomes a check, not a note, at 108-infra and again at 108-10'. Part 2's 108-infra prints it as an RH-NOTE ('never a verdict of its own'). 108-10-0 checks the 108-infra value as well as its own fresh reading, so the requirement is met at 108-10. Part 2 may still want its own check.
- 9e relies on the sandbox's book letting qf-wording.php's 'keep' read the two Knowledge Base rows; otherwise the switch-on refuses. Part 7's 8f relies on the same, so the first trial of either shows it.
- 10f's LEFT108 ⊇ LEFT107 control creates `$SB/.plant092touch107` and `$SB/.sc108touch` for a moment. No run happens between creating and removing them, and both fire only inside a deploy run's date-folder touch under RH106_TOUCH, so neither can fire.
