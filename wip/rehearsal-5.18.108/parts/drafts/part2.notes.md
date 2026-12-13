PART 2 = rehearse.part2.sh: 108-infra. It is R7:212–806 one release on, plus the release-bound runners R7 defined later (verd/dep/dfail at R7:1527–1534, rbno/rbq/rbcopy at 1393–1400, dredeploy at 1753, v1run at 1920).

It runs after part 1's "== 108-0." section and before 108-pre.

HOW IT WAS CHECKED. Nothing was written to disk. The whole text was piped through bash -n (rc 0). The 9 embedded Python heredocs passed ast.parse, the 2 HOOK bodies passed bash -n, and the PHP insertion passed php -l. The `exec -a` parent-args trick H8's control relies on was exercised: argv0 shows in the docker's parent args with and without --check. All 70 registry lines were evaluated by bash with a stand-in qt108: they parse to the exact texts, none is empty or ends in a newline, and each count equals Python's str.count on I4 (deploy-5.18.108.interim4.sh, sha256 c461ee9c…).

ORDER OF THE PART:
- **108-infra 0** — adds declare -F for tag106, ug102, tables104 and qrun104c, and non-empty checks for MOUNT, PLUGINS, WPORT, W8P107, APPKEY99 and U99_URL, none of which 108-cut lists. Takes the baselines 108-10 reads: AM0_108, WF0_108, BR0_108, ST0_108, WL0_108, WF0X_108, and BF0_108/RF0_108 (the .boot107/.rbfail107 counters).
- **a** — copies "$SRC108" into DEPLOY108 (the interim build in measure mode) and asserts cmp, and that `qtcheck108 "$DEPLOY108"` = "$QTR108". Copies 6 wording files from $R and checks each equals HEAD's. Refuses unless R = H108_ROOT (record mode also needs SRC108 = $R/$F108, committed). Defines sv108, P108/P108F/V108/B108/B108F/BV108/REL108, and the mode words MW_AFTER108, MW_RB108, MW_DEP108, read from registered texts. The pins are checked against the *_EARLY values and against P107F (base107, on107).
- **b** — OUT108, STATE108, LKF108, R108 (adds a13/, r18/, alone/), H108 ($SB/rh108, holding the helpers, pin/ and ref/), KEEP108.
  - Pin helpers: pinroot108, pin092_108, PIN092SHA108, PIN092MD5_108.
  - Printed commands: LOGW108, EXP_AFTER108, EXP_ROLLBACK108, EXP_REDEPLOY108.
  - Readers: q108, kv108, ledger108, ledgerx108, log108, bookdig108, ms108, evst108, logsha108, uplans108, ureq108, blk108, kept108, printed108, jv108 (k), js108 (store row).
  - Numbers: PR108, RX108, RXC108, ph108.
  - Plants: seed108 (runs "$H108/rh108-seed.php", the sandbox copy), sd108, seedk108.
  - Ladder: LAD108, ALLCSV108, SETCSV108, STEPMAP108 (asserted equal to 107's).
  - LK lists: XCSV108, NSCSV108 and NSFCSV108, read from the script's $X/$NS/$NSF lines. SETX108; dg108; digest108 (the ladder plus the $X list), with a control that an X-only key changed in a copy of k moves the digest.
- **c** — CM108, ADDED108, CHANGED108 checked against Git's delta. left108; installed108 over `--diff-filter=AM B108F P108F`, tests excluded.
- **d** — ONP108, with none of 107's pairs lost. onall108, expect108, L2ON108="$L2ON107".
- **Runners** — keysum108, backups108, states108, run108, run108c, run_line108c, last108, rc108, secs108, fresh108, tidy108, went108, quiet108, nogo108, checkgo108, sget108, verd108, dep108, dfail108, aft108, rbcopy108, rbset108, rbx108, rbno108, rbq108, hold108, csb1run108, rbhold108, pollrun108.
  - run108 and run_line108c auto-keep A13/R18 lines under "run-<tag>".
  - a13keep108 / r18keep108 CASE OUT print held|dropped|stopped|partial|none (r18: held|dropped|bad|none) and write $R108/a13|r18/CASE. a13sum108 and r18sum108 count the dropped ones for 108-10.
  - dredeploy108 → S1′. v1run108 LABEL [SCRIPT] [--redeploy] arms .redirect108 at the DEPLOY hold (map-cases 8n).
- **e** — LEFT108 (= LEFT107's reading plus 108's triggers and the dhfail blocker), with the .zz108ctl.sh control.
- **f** — the web server is still on the clock: one server, opcache off, LD_PRELOAD and RH104_CLOCK_FILE read from /proc, cpr107 near the clock.
- **g** — W.8 carried.
- **h** — boot108 (writes $R108/boot) and the hook helpers arm108 [lock], armrb108, armdh108, armsc108, dhunblock108, DHB108 (= $PD/lib/FeeProducts.php, read from EXPECTED_ADDED), DC108. The hooks:
  - **H7** .rbfail108 and **H8** .dhfail108: one docker block after 107's, before row(); each with its control.
  - **H9** .redirect108 and .redirect108lock with rh108_probe, after .redirect107's line in public.php.
  - **H10** .sc108touch in datebin/touch after H2, through sc_add; its control ends with sc_back.
  - **H2** .alter092touch107 control inverted: it fires, then 092 is put back at the pin's sha.
  - **H11** plans_500_nth in rh99-ucrm.php (design §B.12), with its control.
- **i** — anc108 (refuses an anchor that is not a registered count-1 text), ancreg108, weak108, ancc108, mutant108, and the control.
- **Snapshot** — SNAP108, snap108 (also $U99 base.json and state.json), snapeq108, reset108 → S0. reset108 checks the record, drest, the 092 sha, snapeq, that u99 is at base, LEFT108 none, kept 0, MG-G1, NS-G1, SA's notes (ids computed from base.json) and GO. Keep entries a case left are moved aside with an RH-NOTE.
- **j/k** — the range proved free with 106's range as control; 100 numbers added to NAMES104; phones108.txt, FORMS108, NM108F.
- **l** — NAS108, SC092_108, and the pin's 092 sha/md5 equal to the script's MIG107_SHA/MIG107_LAST_MD5.
- **m** — cleanup108 (removes the triggers and the blocker, runs u99_set), TRAP0_108, the trap check, the ALONE108 note (also in $R108/alone/infra), EVO0_108.
- **n** — the final reader check: ledger "mig092=1 wa_no_ai=table"; obj092, sc092 and last from the script and from Git; the plans reader.

EXPECTED OF OTHER PARTS:
- 108-pre calls snap108 at its end and plants the archived rows in $U99/base.json.
- Cases pass anchors as `anc108 KEY "$(qtv108 QKEY)" REPL`.
- Case 3n uses `u99_set 'plans_500_nth=N'`, with N from `ureq108 TAG`. Do not insert the knob again.
- 4f arms with armsc108 at the hold; 5h with armdh108; 8n′/8o with armrb108.
- 108-10 reads BF0_108, RF0_108, AM0_108, WF0_108, BR0_108, ST0_108, WL0_108, WF0X_108, EVO0_108, a13sum108 and r18sum108, and must treat $R108/snap (0600 copies of base.json with RH108SECRET names) in its sweeps.
- The rh108q.py/rh108-seed.php fields relied on: plans108 (rows, true, trueids, noflag, plans_500, nth), planreq108 (n), ledgerx (obj092, sc092, last), the sc_add answer (op, kept), the sc_back answer (op, since).

OPEN QUESTIONS
- H11 (plans_500_nth) is inserted here in 108-infra because it is a stand-in insertion. Part 4 (case 3n) must not insert it again: its assertion would read the count as 3 and fail. The semantics follow 5.18.103's products_500_at: the Nth service-plans request recorded in requests.log since it was last emptied, and run108 empties it before every run. Design §B.12's wording is 'after the state was written'. Confirm the two are equivalent for 3n.
- reset108 moves any keep entries a case left into $R108/case/<lab>/kept-superseded and prints an RH-NOTE, rather than failing the reset. The basis is rh108-seed's note 'sc_back (or reset108)'; the snapshot restores the state, and the restore is checked by drest104 and snapeq108. Confirm this is wanted, or whether reset108 should FAIL when kept108 is not 0.
- seed108 runs the sandbox copy "$H108/rh108-seed.php", as R7 did: uid 1000 must read the file, and 108-infra b compares the copy byte for byte with the checkout's. The seed notes say "$H108_DIR/rh108-seed.php".
- Answer fields of rh108q.py and rh108-seed.php assumed but not seen in full (part 1's text was cut): planreq108 prints n=<service-plans requests>; ledgerx prints obj092=, sc092=N/N and last=NNN; sc_add's answer has op=sc_add and kept=_schema_checks; sc_back's has op=sc_back and since=as-planted.
- v1run108 arms .redirect108 at the DEPLOY hold, as map-cases 8n says, where R7's v1run107 armed it before a --redeploy. It takes [SCRIPT] [--redeploy]. It asserts only the verified path; 8n′ and 8o, with .rbfail108, are left to the cases (armrb108).
- In 5h the .dhfail108 blocker is a folder at lib/FeeProducts.php. tar fails on that one file, so deploy-hybrid exits under pipefail before the record, but the copy's other files are already in place, as in 5.18.91's 1ad. 5h's expectations on installed files must allow for that. reset108's install_commit removes the folder.
- rbx108 asserts PASSED, the installed files, digest108 (ladder plus the $X list), that the record was written, rb_pre108's header, LK-RB1 ok, and that the 107 text 'RB107 waiting 125 s' is absent. That text is registered at count 0. The state-dependent RB108 readings (tax texts, settings text, YES windows, the QD30 plans note) are left to the cases. Confirm M8 §2.2's 'its readings' does not require them inside rbx108.
- Thirteen keys are registered as ties and are not read through qtv108 in this part: r7call, lkca2call, logw, aftercmd, rbcmd, rdcmd, dhcall, dhcheck, livecommit, v1get, stamptouch, redeploystate, mig107sc. They pin the script lines that a hook or a composed text relies on, and 108-0q counts them. A few one-character pieces of glue remain inline, for example ')' after the SA ids. The mode words come from registered option-parsing texts.
- wip/rehearsal-5.18.108/dev/devres108.sh's devres_keep copies a variable RH108 that nothing defines. The binding names use H108 for "$SB/rh108". It probably should copy H108. That file is outside this part.
- The ALONE108 count of concurrent rehearsal or suite processes is an RH-NOTE, not a check. Design §B.10 makes a locks=dropped a FAIL of its case, and the kept A13/R18 lines record that.
- The 108-infra f check expects exactly one stand-in web server process, found with pgrep -f '-S 127.0.0.1:$WPORT -t $SB/web'. If devres108's re-spawn leaves a wrapper process with the same command line, this reads 2.
