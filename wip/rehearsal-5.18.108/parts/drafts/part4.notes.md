rehearse.part4.sh — design §F step 2 (108-1, 108-2, 108-3), S0 to S0; ends in reset108 "108-3z" and the closing check 108-3z. Nothing was written, run or changed: every check below ran in memory.

What was checked:
- The whole content (647 lines; sha256 of its UTF-8 bytes 09143428fcf8a0a7…afcb) passes `bash -n` together with parts 1–3, piped in memory.
- No `qt108` line is in the code. The first line is a section rule (# ═), which assemble108.py exempts.
- I copied the content out and compared it line by line with the syntax-checked text: 0 lines differ. I did the same for the texts output: 76 of 76 lines match.
- Texts: 76 new `p4.*` keys, none clashing with part1–3.texts.
  - Each is shlex-parseable as `qt108 KEY 'TEXT' COUNT`.
  - Each COUNT is the text's occurrences in I4 (`/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/qfb/review108/deploy-5.18.108.interim4.sh`: sha256 c461ee9c71121484…, 16459 lines), counted with Python.
  - Every count is 1, except `p4.putdep` = 2, and three asserted absences at 0: `p4.mgg1w`, `p4.mgca2w`, `p4.notv9`. Each absence has a positive control at run time: the same text is found at least once in DEPLOY107.
- Every key the code reads through qtv108/qtr108/pf108/qtc108 is registered either here or in part 1–3 texts.
- Reused keys, not registered again:
  - inf108: stopp, nochg, notep, okp, nsb1, nsok, nsb1tail, sag1zero, checkgo.
  - The rest: mg1a108, mg1b108, qfg2108, neg092108, nsok108, nsfnote108, nsfon108, nsyes108, satxt108, satxto108, sarow108, sarowo108, satail108, saplans108, saplanst108, sanoflag108, saother108, sag1108.
- Ties: `p4.stopfmt`, `p4.putshow`, `p4.pbqw`, `p4.n5echo`, `p4.n5echo2` and `p4.katal` are registered only so that 108-0q counts them. They pin the script shape this part's composition relies on.
- Every weakened copy's anchor is a registered text of count 1, and every replacement text occurs 0 times in I4.
- Every function and variable the part's guard names is defined by parts 1–3 or by the chain (scripts/harness/deploy-5.18.44 … 5.18.107/rehearse.sh). Each was checked by grep.
- No phone number and no typed hash or commit. Two comments that named the baseline commit were reworded to "the baseline's".
- Fictitious ids: PC108=1083, beside part 3's PA108=1081 and PB108=1082. The plan-id lists are sorted numerically, so the expected "$PA108,$PC108" and "$PB108,$PC108" hold.
- The real kit-plan name: written at run time from Git at the pin into `$SB/kitn108.pat` (0600, O_EXCL, two lines: the name and its variant). It is never typed.
  - Every SA output is grep-asserted free of both lines. The file is left in place for part 8's sweeps.
  - I checked read-only, printing no name: the pin's catalogue has exactly one standard kit with a plan.
  - I also checked that ShopCatalogue::nameKey at the pin lowercases and collapses whitespace, so the 3m′ variant (swapcase, spaces doubled) normalizes to the same key.

Names for later parts:
- Set here: STK108 (plus pk108, pb108, stk108), pf108, qtc108, stopblk108, six108, blkcmp108, line108.
- Readings at S0: O2A108 and T2A108 (2a's --check at S0), AT2A108, D0_108, B0_108, L0_108, LX0_108, DG0_108.
- Also: KITN108 and PC108.
- The 2d–2f loop keeps its ledger reading in LXF108, not XL108, because part 2's XL108 (the exclusion lists) must not be overwritten.

Deliberate choices:
- 2d, 2e and 2f use rh107-seed.php's `ledger092 partial|checksum|rename` and `ledger092_undo` (through seedk107, KEEP107), because rh108-seed's ledger092 has only absent, noledger and someobjects.
- 3j′'s held ACTION is line108, not run_line108c. run_line108c would take over the run counter, rc/last and the stand-in records while the held run owns them.
- 3k and 3q read 2a's --check, made at S0, instead of re-running it.
- 3n's N is computed, not typed. It is the position, among all service-plans requests in 2a's record, of the plug (app-key) client's second request. That is QL-G1's raw read, by I4's client order: the resolver first, then the raw read.
  - It counts all service-plans requests because H11's plans_500_nth counts every service-plans line in requests.log.
  - It is asserted equal to 108-pre11's PLANREQ108.
- QF-N5 follows I4 and design §B.15: only lines containing `] [master] ` count (I4's n5 reader has `if (strpos($l, '] [master] ') === false) continue;`). 3p′ therefore reads slow_jobs=1.
  - The weakened copy removes that continue line and must read slow_jobs = 2 + the SLOW JOB lines already in the found log (S5F108).
- 3h runs after 3i, so that no byte-level reading follows K off/on before 108-3z's reset108. An RH-NOTE records snapeq108 and the book digest after 3h.
- migration.log is kept and put back (pk108/pb108) around setk108 in 3e and 3i, because its boot may append WARNING lines.
- H1 (.noboot107) is armed for all of 2b–2f and disarmed for 2b′ and at 2z.

Files read (all read only):
- /home/user/dishnetuganda/CLAUDE.md
- /home/user/dishnetuganda/wip/rehearsal-5.18.108/design.md, map-cases.md, map-mechanics.md, build-notes.md, assemble108.py
- /home/user/dishnetuganda/wip/rehearsal-5.18.108/parts/rehearse.part1.sh, rehearse.part2.sh, rehearse.part3.sh, part1.texts, part2.texts, part3.texts, rh108-seed.php, rh108q.py
- /home/user/dishnetuganda/scripts/harness/deploy-5.18.107/rehearse.sh and the earlier chain harnesses
- /home/user/dishnetuganda/scripts/harness/deploy-5.18.99/rh99-ucrm.php
- The I4 path above and deploy-5.18.107.sh beside it.

OPEN QUESTIONS
- Map vs script, 3p′ (the script is followed). map-cases says 3p′ reads slow_jobs=2 and that its weakened copy changes $est. I4's n5 reader skips every line without '] [master] ' (`if (strpos($l, '] [master] ') === false) continue;`) and design §B.15 (13 Dec) agrees, so 3p′ reads slow_jobs=1. The weakened copy instead removes that continue line, and is caught reading slow_jobs = 2 + S5F108. Please confirm map-cases is to be corrected.
- 2d–2f use rh107-seed.php's existing ledger092 partial, checksum and rename ops (seedk107/KEEP107), because rh108-seed.php's ledger092 offers only absent, noledger and someobjects. Is reusing the R7 helper acceptable, or should rh108-seed gain these three forms?
- 2d-w, 2e-w and 2f-w expect QF-G2 to stop on its trial copy with the same not-whole reading ('092-on-the-trial-copy(<reading>)'). That second floor is read from I4's wording and is unverified until a trial: if the trial copy's runner re-verifies or repairs schema checks differently, the expected 'yes' in the fourth field may not hold for 'partial'.
- H1 (.noboot107) is armed for all of 2b–2f; the map arms it only for 2b and 2c. If any stage-A --check boots the live store through the stand-in, H1 changes what it sees. The per-case 'plant held' checks would expose this. Please confirm arming it for 2d–2f is wanted.
- 1a–1f use a plain deploy run (run108c with no flag; 1d --rollback, 1f --move-list-only), as the map words them, not --check as R7 did. A plain run stops at BASE_DIFFERS before any question, so nothing is typed. Please confirm.
- My reading of 3f: off values left present (p '0', d 'off', k 'false' and '', s 0 for both) read off in all four places, so NS-G1 is ok and the run is GO. This rests on I4's off rule (registered anchor p4.nsctlanc ends `$v === 'false' || $v === 'off' || $v === 'no'; };`) together with its earlier clauses for '' and '0', which I read but did not register.
- S0 premises this part asserts rather than assumes: LK-G1 at S0 reports no file/store disagreement (2a checks the note with key list '-'), and plugin.log as found holds no '] [master] ' line (3o0 asserts this). If the chain's plugin.log does hold master lines, 3o0 fails loudly rather than mis-reading.
- 3h and 3j′ restore values, not necessarily bytes: K is turned off and on with 5.18.107's own printed set_config lines. Byte-level S0 is restored only by reset108 at 108-3z, and the RH-NOTE after 3h records what moved. Is this acceptable under design §F, or should a reset108 follow 3h directly (costing one more reset)?
- 3j-w runs the weakened copy produced by weak108 with R108_MUTANT_OUT=1 through csb1run108, then removes it with rm -f. Please confirm that weak108's copy path convention is the one 108-3z's find (hidden .*.sh in $REPO/scripts newer than DEPLOY108) watches.
