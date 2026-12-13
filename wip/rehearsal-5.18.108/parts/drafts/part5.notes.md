The part is rehearse.part5.sh: design §F steps 3–5. Its 80 texts are each counted with Python on I4 (deploy-5.18.108.interim4.sh, sha256 c461ee9c…), quoted shell-safe, and checked to round-trip through shlex.split as the assembler parses them. All keys are p5.*, so no key collides with parts 1–3. I also reuse texts registered by part 2 (inf108.okp, notep, failp, stopp, nochg, notconfw, typedeploy, typerb, passed, failedw, nsb1, nsok, nsb1tail, mgca1ok, r7id, dbthe, r7when, dbjok, lkca2, scunch, acrosscopy, lkrb1ok, v1fail, rollhd, rolltail, v1stop, sag1zero, r18ok) and by part 3 (saplans108, sanoflag108). Every one of them still counts as registered on I4. No commit, hash, line number or file count is typed: P108, B108, the delta count (GA108+GM108), the ledger rows, the checksums, PERSONA_RB_SIGNATURE, MASTER, ME2_JOBS, MIG107_LAST, COPY_MARK and the plan ids are all read from the script, from Git, from the earlier parts' variables or from the stand-in's state.

**Step 3**
- It opens with reset108 to S0 (see question 1), then runs:
  - 5a: a deploy answered no.
  - 5d: --after-only stops at "the container serves 771a3c1, not ba8f787".
  - 5e: RB_NOTHING. It expects PASSED with exit 0, following R7's precedent at 107-8Rd*. It also checks RB PERSONA against the script's PERSONA_RB_SIGNATURE.
  - 5h: armdh108 at the hold. It checks the note, the stop with rc=2, PUTBACK_HAZARD, pb_para deploy and PUTBACK_CMD standing alone, then dhunblock108 and reset108.
- rc=2 is tar's fatal exit status under deploy-hybrid's set -e, the same as 5.18.91's 1ad. The partial copy is written to an RH-NOTE, not asserted (build notes).

**Step 4**
- Every case starts from reset108, and every plant is put back with its undo.
- 4c and 4c′ use rh107-seed's log_keep/log_add at the hold. 4c′ also arms .alter092touch107. It asserts the note is withheld while MG-CA1 and NA-CA1 hold, which shows r1 alone withheld it. The verdict, the FAIL ids and the WARNING count go in an RH-NOTE, as design §B.16 says. The installed 092 is kept with cp -p in STK108 (defined with ${STK108:-…}) and put back. The weakened copy (r1 dropped) is a held mutant run.
- 4d1–4d3 are mutant108 deploys. Each expects FAILED:1, with SA-CA1's line the only FAIL.
- 4d4 builds 108-3l's plans from base.json minus PA108/PB108, then u99_set back.
- 4e (rename), its weak copy (MG_SAY never set) and 4e′ (checksum) use rh107-seed ledger092 at the hold, then ledger092_undo.
- 4f arms armsc108. It checks that the sc_add row is in LK-CA2's after-list and not its before-list, then runs sc_back.
- 8n is v1run108 plus one more check.
- 8n′ does not call v1run108: v1run108 asserts the verified stop, which cannot hold there. It uses hold108 with arm108+armrb108 instead. It checks pb_para v1 and that live= is 771a3c1, because the hook is spent after it fires.

**Step 5**
- D1 is a held deploy whose hold action is whlog_add, writing records W1–W4 stamped from fnow104/mstamp107. W1's number is ph108 81.
- The order of the main lines is checked with order106 (from R6's cut; its presence is asserted at the top).
- It checks COPY_AT is COPY_MARK's mtime and 5.18.107's mark is untouched. The state file holds REDEPLOY empty and none of the retired keys.
- Stage R (4g) and AC-CA2 (4h) are checked, with Git confirming that webhook.php differs.
- LM-CA2 must read webhook_log.json:2/1.
- Then master106, then aft108 PASSED $L2ON108, covering LM-ON, 4d5 and 4i.
- The two weakened 4b copies run as --after-only, then whlog_back.

The closing check asserts S1: P108 serving, REDEPLOY empty, K/Q/W.1 "1", Part QF absent in k and s, 092 whole with its last row MIGL108, the stand-in at base, nothing kept, no trigger. Every deploy-mode case keeps a13keep108 under its own name and asserts held; every run that reaches stage R does the same with r18keep108.

OPEN QUESTIONS
- Part 4 is not drafted yet, so step 2's exit (S0) cannot be relied on here. The part opens with reset108 "108-5-S0" (reset108 reaches S0 from anywhere and reports anything a case left kept). Part 4 should still assert its own exit state in its closing check. If part 4 is guaranteed to end exactly at S0, this extra reset (one --check plus qcheck106) can be dropped.
- map-cases 4a lists the GUARD wait ("waiting 3s for the first requests") after stage R. In I4 it comes before stage R: it is in the V section (I4's printf of '  …     waiting %ss for the first requests on the code now installed' comes before hdr "R. $EXPECTED_VERSION installed" and mg_after). The script is right, so the order check puts GUARD between "container serves" and MG-CA1. map-cases should be corrected.
- map-cases 4a says cron/followup_send.php's mtime "is not moved". deploy-hybrid's tar rewrites every file of the tree with the working tree's mtimes, so the file's mtime does change. What QD1 needs is that stamp_copy does not give it the copy's time. The part asserts exactly that: the file is not in the delta, and its mtime is earlier than QF_COPY_UNIX on the rehearsal's clock, which is days ahead of the wall clock. Confirm that reading.
- 4d4 needs "3l's uCRM state", which part 4 builds. Part 4 is not written, so this part rebuilds the same state from base.json by asserted Python: the plans without PA108 and PB108. If part 4 defines a shared variable for 3l's plans, 4d4 should use it instead.
- 4c′ (design §B.16): the note is asserted withheld; the verdict, the FAIL ids and migration.log's 092 WARNING count go in an RH-NOTE. The boots after the copy read an altered 092 against the ledger's md5, so they log real checksum WARNINGs. Whether any check after the copy FAILs on the altered file (map: none, since R1 reads only the delta) is recorded, not asserted, as the design asks. Should the PASSED verdict be asserted once the first trial confirms it?
- 8n′ arms .redirect108 and .rbfail108 together at the DEPLOY hold. The H7 hook matches deploy-hybrid's own read_live (docker exec ucrm cat .deployed-commit) as well as the script's live_commit. So the first read naming 771a3c1 after the hook has seen ba8f787 is deploy-hybrid's: it gets 0000000, deploy-hybrid exits 1, and do_rollback does not verify. The stop's 'live=' then reads the true 771a3c1, which the part asserts. Part 2's comment talks about 'a rollback's record read wrong once'. Confirm this is the intended path, and not only the script's own read.
- Part 3 calls a13keep108 "108-pre11" without capturing its output, so 'held' is printed as a stray line in the log. This part always captures it inside a check. Part 3 could do the same.
- A shlex-based reader of part3.texts parses qt108 phpend108 $'\nPHP\n)"\npersona_state() {' as the literal text $\nPHP\n… with backslashes, not newlines. The assembler accepts it and inserts the line verbatim, and bash reads it correctly, so the registry itself is fine. But the assembler's same-key comparison and any Python cross-check see a different text from the one bash registers. Worth a note in the assembler.
