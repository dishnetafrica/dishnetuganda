# The 5.18.108 rehearsal — build notes (13 Dec)

Drafts are made by read-only agents (`parts/drafts/`), each with its own notes and open questions there; this file
records how each question is settled before the part is integrated into `parts/`. The design (`design.md`) binds.

## Part 1 (header, 108-0 guards, 108-cut) and `rh108q.py`

- **Header:** its A13 paragraph described the withdrawn re-run rule; replaced by design §B.10 as revised (run alone;
  A13's and R18's lines kept for reading; no case re-run).
- **verbs108's `probe=1`** is Q-CA6's carried refusal run of set_config on a throwaway data folder (`--value disabled`),
  identified narrowly by both its `DN_DATA_DIR="$d"` and its key. Accepted: it is not a run of a Part QF command.
- **`cmds=` in the script's order** (`QF_RESTORE_CMD` first, then owner_cmds' six), as measured on I4. 108-10k's
  expected line uses the script's order; map-cases 10k's listing order is not a requirement.
- **The control gains R7's three inherited plants** (qftool, wrapper, verbs) on rh108q.py's copy of those rules, and (review
  1, P123-1) a twelfth, a command chained after an echo on one line — eleven plants and the inert line in all — so every
  rule the reader carries has a plant that bites.
- **blocks108's stricter `mixed=`** (any line holding two or more classified commands) is accepted; `named=` is used by
  108-9h (QD24: the two reading scripts never on a six-space line).
- **The number range** stays in 108-infra (it needs the sandbox), as R7's 107-infra j.
- **Weakened copies' anchors are registered texts** (`qt108`), so qtcheck108 counts them before any case; `anc108` takes
  `$(qtv108 KEY)`.
- **The registry:** every part's `qt108` lines are inserted by the assembler between part 1's two marker lines, and
  nowhere else; anywhere else the run refuses at 108-0q (fails closed).
- **`q108 MODE ARGS`** is the wrapper of rh108q.py (R7's q107 one release on), defined in 108-infra; its modes
  `plans108`, `planreq108` and ledgerx's `obj092=`/`last=` are named to the case parts.
- **PERSONA_MEASURED_PHP** in record mode must read `8.1.x` or `8.3.x — <reason>` (design §B.2), not only non-empty.

## `rh108-seed.php`

- **`sc_add`'s row is `rh108_sc108touch`,** a fixed name without the RH108SECRET- mark: it is a schema-check name, not a
  text a person reads, and LK-CA2 prints every name into a run file the sweep counts. 4f expects
  `rh108_sc108touch:1/1` in LK-CA2's after-list, then `sc_back`.
- **Undo shapes as drafted:** every undo takes `keep`/`tag`; `setk108_undo` and `sc_back` added so every plant has a
  byte-for-byte put-back. Every case asserts `since=as-planted` on its put-back, except where the map's order makes
  `already` the truth (8h: `setk108_undo` after `cq_back` reads `since_s=already`), which that case asserts instead.
- **A setk108 and a book put-back never share one seed call** (saveOverrides' store connection stays open).
- **Migration-log counts** are deltas taken around the case's own acts: setk108's boot may append a carried checksum
  WARNING (071's, from the chain), counted in its `boot_warnings`.
- **2c'** expects `mig092=0 cks=- sc=missing objects=2/5 objsql=differs table=1 at=-` (the runner pairs the ledger row
  with its `_schema_checks` row).
- **The fixture flag:** 0 only where setk108 writes a switch or hours value through the release's own saveOverrides;
  1 otherwise. No case plants a YES-reply text (the mark holds digits; the worker would refuse it).

## Part 2 (108-infra)

- **`plans_500_nth` counts requests since `requests.log` was last emptied,** and run108 empties it before every run, so
  "the Nth request of a run" and design §B.12's "after the state was written" coincide for 3n; the knob is inserted
  here once, and 3n only sets it (`u99_set 'plans_500_nth=N'`, N from `ureq108`).
- **`reset108` moves a keep entry a case left aside with an RH-NOTE** (the snapshot restores the state, checked by
  drest104 and snapeq108). Every such move is counted, and 108-10 lists the cases; a case that states it puts back its
  own plant must leave none.
- **seed108 runs the sandbox copy `$H108/rh108-seed.php`** (uid 1000 must read it; compared byte for byte with the
  checkout's), as R7 did.
- **Field names part 2 assumed** from parts 1 and the seed are verified at integration (grep of rh108q.py and
  rh108-seed.php) and at the first trial.
- **v1run108 arms `.redirect108` at the DEPLOY hold** (map-cases 8n); 8n′ and 8o arm `.rbfail108` themselves.
- **5h's blocker** (a folder at `lib/FeeProducts.php`) stops deploy-hybrid's tar after some files are in place, as
  5.18.91's 1ad: 5h's expectations allow it, and reset108's `install_commit` removes the folder.
- **rbx108 asserts the put-back and LK-RB1; the state-dependent RB108 readings are the cases'** (8a, 8f, 8g, 8h, 8j).
- **ALONE108 becomes a check, not a note,** at 108-infra and again at 108-10: a run beside the suite or another
  rehearsal is not clean (design §B.10).
- **dev/devres108.sh copied `RH108`,** which nothing defines: corrected to `H108` (81060b0).

## Part 3 (108-pre)

- **pre11e's comparison** uses 5.18.108's own `--check` with `sa_stage` taken out (weakened copy `sacall108`): a
  5.18.107 `--check` stops at once while 5.18.107 serves. Accepted.
- **`$RECS/dnb-5.18.107` is linked to `$OUT107` in 108-pre** (production has 30 Nov's state file, which 5.18.108's
  PREV_STATE reads), as 106-pre1d linked 105's; pre11 then asserts A14's reading of the copy time. Should a
  `STRAY_Q_FAILED` line in a chain state file make A14 refuse, that is a finding about the sandbox, recorded, not
  worked around.
- **One registered key per text across the parts:** the assembler keeps an identical line once and refuses a key with
  two texts; parts 2 and 3 register no key twice (checked).
- The open readings — qip/cq in pre11b's note, the tax keys unset before pre7, snapeq108's naming of `state.json` —
  are settled by the first trial, never by assumption.

## Parts 4–8 (the cases) — integration, 13 Dec

**Integration edits made:** ALONE108 is now a check at 108-infra (`108-infra o`), as well as at 108-10; part 3 links
`$RECS/dnb-5.18.107` to `$OUT107` (pre0d, 106-pre1d's form) and judges pre11's A13 reading (`108-pre11a`, held), its
`a13keep108` output captured, never printed bare.

**Where the map and the script differ, the script is right** (each case follows the script; map-cases is not edited —
it is a record of I8): 3p′ reads `slow_jobs=1` since 13 Dec (design §B.15) and its weakened copy removes the
`continue`; GUARD's wait stands in the V section before stage R, not after it (4a); `cron/followup_send.php`'s mtime is
rewritten by the tar, and what QD1 needs is that `stamp_copy` does not give it the copy's time (4a asserts that);
6g's not-read wording is I4's (`unread=`/`nsctl=`); 8e runs on the off pair, because rb_kq answers `on` before it
tests an unread place; a printed command's exit status is tee's 0 (every printed line ends in `| ( umask 077; exec tee
… )`), so a refusal is read from the tool's own words and from k, s, p and d unchanged, never from an exit status
(6d′, 8k1, 8k2).

**Accepted as drafted:** 2d–2f through rh107-seed's existing ledger092 forms (partial, checksum, rename) — the
release-independent op on the same book; H1 armed for all of 2b–2f (a boot during a stage-A run would be a fault the
per-case "plant held" checks expose); 1a–1f as plain runs that stop at BASE_DIFFERS; 3h's and 3j′'s values restored with
5.18.107's printed lines and S0's bytes by 108-3z's reset108; part 5's opening reset108 kept until the first trial shows
part 4's exit is exactly S0; 4c′'s verdict recorded, not asserted (design §B.16), until a trial measures it; 5b
answered `no`; 6a's amounts reading kept (it can only find more, never excuse); master106 before each plant in 108-6;
7c/7d/7e2–7e5 verdicts recorded, tightened after the first trial; 8h's `cq_back` `since=moved` and the 3,700 s clock
step (forward only, later parts read the clock, never assume it); 8i asserted once over every rb_pre108 read; 8j's
no-wait as the difference from the declined rollback before it (< 125 s); 9h's control-on-the-control made right after
9f; 10b's request counts as a subset of 5.18.107's of the same mode; sheets swept with the chain's names, their
NAMES108/KITN108 hits counted, never printed (design §B.5).

**Settled by the first trial, never by assumption:** QF-G2's second floor on 2d–2f; 8n′'s path (the H7 hook answering
deploy-hybrid's own read first); 8o's `live=$B108`; 6e's half-on `--after-only` PASSED (R16 and AC-CA2); 6d's exact LK-AO
list; 9e's and 8f's Knowledge Base rows in the sandbox's book; part 5's extra reset.

**Texts outside DEPLOY108** (the wording scripts' and set_config's own lines) are asserted in their own files (grep -c
in the tool, or `git show` at B108F/P108F), not registered; the registry is the script's alone. The assembler's
duplicate-key comparison reads a `$'…'` text by shlex (not bash): it only ever compares a key with itself, and none is
registered twice, so nothing depends on it.

## Review 1 (pre-trial, 13 Dec) — applied

`review1.json`: 20 findings, each with a refuter's verdict (2 blockers, 3 majors, 13 minors confirmed; 1 partly; 1
refuted). Fixed: 59 anchored edits proposed by a read-only workflow (`fix1-edits.json`), applied all-or-nothing with
each anchor counted once; devres108's evidence folder renamed DR108_KEEP (P123-3); and three of the fixers' own
loose ends — weak108 now records a copy that came out byte for byte the script (`weak108:<name>:unchanged`), 108-9c and
108-10c search every kit's plan (`KITA108`, built by 108-6's kitpat6_108, with a set-coverage and a liveness check)
instead of KITN108 alone (P6-1's root cause), and 108-0s's label counts eleven plants. Left, with reasons: 8i's
reading of RB107's drain text is the registry's static truth (counted 0 in the script at 108-0q), not a measurement —
the wait is measured once, in 8j, from the stage-B header to the prompt; 8m and 8k are not timed (a further declined
rollback each, beyond a minimal fix). After the fixes: callcheck108 0 findings; 4,785 lines; 450 registered texts
counted n=450 bad=- control=caught on the cut-2 build; the static guard's control reads all twelve as designed.

## Development runs (13–14 Dec) — not a record

- **chain2** (5.18.107's whole chain, alone, into snap2; 13 Dec 16:33 – 14 Dec 05:03 UTC): **3,551 ok, 3 FAIL** — the
  three of known limit 10 (98-0, 99-0, 100-0), before 5.18.107's sections. Every chain1 failure that overlapped the
  suite passed (`dev/chain1-failures.md`): known limit 6.
- **Reviews 2 and 3** (`review2-measure.json`, `review3-fixdiff.json`): the measuring path's checkout, head and
  untracked harness (seq108 v2, devres108's PID remap); wleft108 spares `.qpin.sh`; KITA108 controlled itself.
- **seq108 v2 waited 30 minutes for nothing** after the chain ended: its `pgrep -f devsnap108` matched a watcher whose
  grep filter held that word. v3 writes every pattern so it cannot match its own text (`devsna[p]108`), and a watcher
  must not name the programs the sequencer waits on.
- **devres108 refused snap2 at once (rc 2, nothing changed):** the snapshot's list of new `/tmp` entries held
  `environment-manager-<n>.diag.log`, the container's own log, created beside the chain (a restart notice at 05:02)
  and still written to; the tarball held it too, so unpacking would have overwritten the live file. devres108 now skips
  `/tmp/environment-manager-*` in its check and `--exclude`s it on unpacking (shown on snap2: 53,265 members → 53,264,
  the one excluded; the control without the pattern lists it); devsnap108 leaves such files out of a new snapshot.

- **Trial 1** (14 Dec 06:04–09:00 UTC, alone, devres108 from snap2 on the committed script `4a95858`, the harness of
  `4a95858`'s parts — before review 4's fixes): **RESULT 4,072 passed, 3 failed; 5.18.108's own sections 521 passed,
  0 failed.** The three are the snapshot's (known limit 10, FAIL_PRE108=3, attributed at 108-cut and 108-10j). 108-10i:
  every asserted edit, anchor, plant, registered text and rendering found, no bounded wait timed out; 108-10j's end
  state as designed; 108-10k the script as rehearsed reads as 108-0s read it. Review 4's watch item measured on its own
  runs: 7c (run 1150), 7d (1151) and 7e2–7e5 (1154–1157) each read PASSED, exit 0, no FAIL line — the `PASSED|agree`
  that ao7v108 now asserts.

## Review 4 (the built harness, 14 Dec) — applied

`review4-built.json`: nine minor findings in two lenses, coverage (C-…) and soundness (S-…), each with a verifier's
verdict — six confirmed, three partly (C-pre11-A14, C-4a-QD34, S-5), those three applied in the verifier's corrected
form. The four C findings and S-2 are fixed in parts 3–8; S-1, S-3, S-4 and S-5 in parts 2, 6 and 8, with design §B.6
corrected (S-5). Every new registered text is counted on the script with grep -cF (1 each) for 108-0q; every negative reading this
review adds has its positive control in the same state. The count-0 absences at 2a, 4h, 5f′ and 9b″ are not new: they
are the script's static truth (108-0q), each now paired in the same check with read107 over 5.18.107's own runs — a
control of the reading's form, not of the same state (review 5, V-4).

- **C-pre11-A14.** Part 3's "pre11 then asserts A14's reading of the copy time" was not built; it is now **108-pre11f**.
  The latest COPY_AT in `$RECS/dnb-$BV108`'s state file or beside it (5.18.107's own record, re-read by the script's
  rule) must be named in A14's ok line on pre11's `--check` as utc_of renders it (`a14prev108`, deploy :13338), and
  A14's "no copy time" note (`a14none108`, its words up to the path, :13334) must be absent: the clause is the note's
  positive control in the same state, the two being the script's two branches. The control on the control is one more
  `--check`, with `DNB_PREV_OUT` at an empty folder under `$R108/case`: GO, the note naming that folder's state file, no
  clause. The finding's "the link may not take effect" is dropped (pre0d reads the very path PREV_STATE resolves to);
  what pre11f adds is the script's own reading, so an inherited `DNB_PREV_OUT` or a changed A14 reader now fails it.
  Left: no case makes the PREV_COPY gate refuse (nor did 106-pre1d) — a further case, beyond this reading.
- **C-4a-QD34.** QD34's cache clause is read wherever the feed is checked: `p5.sacache` (the SA-CA1 ok line after "(the
  controls)", deploy :8313) joined to `p5.saokkeep` in 4a''' (map-cases 4a) and, as extra coverage, in 4d4; `p5.saaftc`
  (the `--after-only` note's tail, :8300) joined to `p5.saafter` in 4i (4d5); and, in 6a, step 2's and step 7's cache
  sentences (`p6.s2c` :16306, `p6.s7c` :16352), each counted once beside the step lines (ten 1s).
- **C-5f-applied.** 5f′'s `rb8.applied` (count 0) now carries pre11a's control in the same check: the same reading over
  `$R107/run-*.txt` finds the text in 5.18.107's own redeploys (dredeploy107, 107 rehearse.sh:1759) — `read107`; its
  `neg092108` field gets the same control. The label says the script holds neither (108-0q) instead of reporting a
  finding about the run.
- **C-4h-afterwait.** 4h's `p5.afterwait` (count 0) carries the same control: 5.18.107's MG-CA1 FAIL line holds the text
  in 107-5h's deploy (107 rehearse.sh:1703), a run file under `$R107` — `read107`. The label calls the absence the
  script's static truth, never a finding about D1; 4h's 'MG-CA2' and 'waiting up to' (counts 3 and 1) stay readings of
  the run.
- **S-2.** Resolved once at each site of the class, in pre11a's form (pre11a unchanged): 2a's `neg092108`, 4h's
  `p5.afterwait`, 5f′'s `rb8.applied` and `neg092108`, and 9b″'s `neg092108` are each paired with `read107` over
  `$R107/run-*.txt` in the same check and labelled as the script's static truth (108-0q), the reading shown to bite on
  5.18.107's runs. 8i's rb125 stays the one count-0 reading left with a reason (Review 1).
- **S-1.** 108-10f reads the weakened copies by name with `wleft108` (every scripts/.*.sh but .qpin.sh, its own planted
  control), expected `0:1`, wleft108 joining part 8's function preflight; 108-infra e makes the same by-name count
  inline (wleft108 is defined in part 5), expected `0:1:0` (none beside .qpin.sh, its planted control counted once, none
  after); the `-newer` counts stay only as further fields. Every typed run checks out f8881d4 or 771a3c1, whose trees
  hold neither deploy script, so Git rewrites both and `-newer` is blind to any copy made before 108-9b's `--redeploy`
  (steps 7–10's mutants), as to 107-1…107-8's at infra e — review 1's P5-2 mechanism.
- **S-3.** 7c, 7d and 7e2–7e5 now assert their run's verdict and its agreement through `ao7v108` (part 6): the verdict
  as verd108 reads it, then the exit status and the FAIL lines against it in 6g's E6G_108 form (PASSED 0/none, NOTYET
  3/none, FAILED:n 1/n), expected `PASSED|agree` in all six. PASSED is read off the script, not assumed: every reading
  these cases plant is a note "which holds back nothing" (ME-CA1's unread and no-copy-time notes, deploy :8457, :8499;
  ME-CA2 FAIL-only; LM-ON :8194 and R19 :15225 only note without COPY_AT; on an unreadable schedule slr_last_run reads
  0, an R19 note), notyet's one call is ME-CA1's wait (:8467), and 7a and 7e6 read PASSED on the same S1. This
  supersedes the deferral "verdicts recorded, tightened after the first trial" for these cases (Parts 4–8, above): a
  trial that reads otherwise is a finding against the case, never an expectation to adjust.
- **S-4.** rbx108 reads `dgr108` at both ends (part 2): one lk reading gives the digest and lk's `unread=` field, and
  the reading's control in the same state is the same lk reading with an undecodable stand-in for kyc_config.json (0600
  in `$H108/v`, removed at once), which must read `unread=k` — expected `16:-:k` before and after the rollback, beside
  "kept", so a place unread at both readings no longer reads as kept (8j, 8m, 8k; P7-5's flaw, as in rbkmap108). dg108
  now calls `lkl108`, lk's whole line with the same arguments, so digest108 is unchanged and the two readings cannot
  drift. Citation corrected: dg108 is rehearse.sh:1055, digest108 :1056 (part2.sh:153–154).
- **S-5**, in the verifier's first corrected form: the `.redirect108lock` half is removed — arm108's `lock` argument,
  the stand-in insertion's `$spend('.redirect108lock')` and its `@touch` of the index lock, and LEFT108's and
  cleanup108's entries — and design §B.6's "(8n)" is corrected. No case of 108's needs the put-back's own checkout to
  refuse (106-7e's use; 8n′ and 8o arm `.rbfail108`, H7), and the stand-in, run as uid 1000, cannot create the
  root-owned clone's `.git/index.lock` without 106's `chmod o+w` (v1run106), so its firing could never be shown.
  108-infra h now asserts the stand-in names no `'.redirect108lock'` (0), 107's half in the same file its control (1),
  and the insertion asserts the same, with no new index-lock path. 108-10f's `lock106` reading gets a planted control in
  108's own state: absent, a lock planted and read present by lock106 and by LEFT108 (through LEFT107, `index.lock`),
  removed by unlock106 — `absent:present:index.lock:absent`. lock106's "present" is also shown on this clone at
  106-infra k.

- **Trial 2** (14 Dec 09:01–11:57 UTC, alone, from snap2, the harness of `131d773`'s parts — review 4's fixes, before
  review 5's): **RESULT 4,073 passed, 3 failed; 5.18.108's own sections 522 passed, 0 failed** — trial 1's 521 and the
  new 108-pre11f (A14 read 5.18.107's copy time, 2027-01-29T13:21:35Z on the clock, and the empty-folder control took
  the other branch). Every review 4 reading held where it runs: infra e and 10f by name, the H9 rework, 4a‴/4d4/4i's
  cache clause, 4h/2a/5f′/9b″'s read107 controls, 7c/7d/7e2–7e5's `PASSED|agree`, 6a's two cache lines, and rbx108's
  `16:-:k` at 8j, 8m and 8k. The three are the snapshot's (known limit 10).

## Review 5 (review 4's fix diff, 14 Dec) — applied

`review5-fixdiff.json`: seven minor findings on `1e0d15d`, correctness (D-…) and soundness (V-…), each verified — one
confirmed, five partly, one refuted. Applied, 14 anchored edits all-or-nothing:

- **D-1.** 6a placed nothing: it counted the two QD34 cache lines anywhere. It now reads them in place, with ord6_108,
  step 2 < its cache line < step 3, and step 7 < its cache line, each expected `ordered`.
- **D-2.** dgr108's control file is planted and removed in `$H108/v`; the removal is now part of the reading (`+left`
  if it stays, so `16:-:k` fails). The sandbox's own removal at exit already covered an interrupted run.
- **D-3.** The read107 labels claimed a particular 5.18.107 run; the reading finds the text in some run file under
  `$R107`. Reworded to say exactly that, with the run that printed it in brackets as a pointer, not a reading.
- **V-2.** S-4's flaw was left at three more digest readings: S0's DG0_108 (108-1-0, whose `read` field a sha16 of an
  empty map would also pass), 3h* and 3j′*. Each now carries dgr108's `unread` and control, expected `-:k`. 3z needs
  none: snapeq108 and data94 in the same check read every place against S0. digest108 already checkpoints the WAL as
  dgr108 does, and data94 is a logical dump, so the added reading moves nothing another field reads.
- **V-4.** The Review 4 preamble's "every new negative reading" is reworded: the count-0 absences paired with read107 are
  the script's static truth with a control of the reading's form, not of the same state.
- **V-1** (optional, no behaviour change) not taken; **V-3** refuted — map-cases is a record and is not edited.

These readings were not exercised by trial 2 (D-1, V-2 at S0/3h/3j′ run before the point trial 2 had reached when
they were made; D-2's form runs in 8j/8m/8k): trial 3 runs them.

- **Trial 3** (14 Dec 11:58–14:49 UTC, alone, from snap2, the harness of `7ab14af`'s parts — reviews 4 and 5 applied):
  **RESULT 4,073 passed, 3 failed; 5.18.108's own sections 522 passed, 0 failed**, the three the snapshot's (known
  limit 10). Review 5's readings held where they run: 108-1-0's `-:k` at S0, 3h* and 3j′* "no place unread", 6a's two
  cache lines in place, and dgr108's removal read inside rbx108 at 8j, 8m and 8k. These parts are the record run's
  harness, assembled whole into `scripts/harness/deploy-5.18.108/`.

## Trial 4 and the record run — sequencing (14 Dec)

Trial 4 runs the cut-3 deploy script (`309111b`, sha256 `e0851a10…`) on the harness of `2ac121d`, which is unchanged.
Trial 3 ran the cut-2 script. The two differ in 4 lines: the pin, its full form, the comment naming it, and
`r108_revert.php`'s sha256.

- **Trial 4 was skipped at 20:10 UTC (seq108 v7).** Since `2ac121d` the harness is committed in the branch. The
  sequencer's preparation still made a local trial commit, so `git commit` found nothing to commit, the `&&` chain
  failed, and the checkout read as *not prepared*. The trial never started; nothing was restored and nothing ran.
- **record108 v2 passed its wait at once.** Its pattern `' seq108 done$'` matched its own start line, *"…waiting for
  seq108 done"*. It was refused only because the checkout was not prepared, so it did not start beside E5. Stopped by
  hand.
- **Fixed in `b808b30`:**
  - seq108 v5 resets a LOCAL TRIAL commit, or fast-forwards a HEAD the tip contains. It commits only if the assembly
    changed the checkout. `PASSES=` runs no suite pass.
  - record108 waits for a timestamp followed by exactly `seq108 done`, and its own start line no longer contains it.
  - `post108.sh` waits for v7's last line after E6, then runs trial 4 alone. It starts the record run (HARNESS_COMMIT
    `309111b`) only if trial 4's own sections show no FAIL line and its RESULT's failures all come before them.
  - Its verdict was checked on trial 3's log (clean) and on five altered copies (each refused).

- **Trial 4** started 15 Dec 08:30 UTC, after E6, from snap2, on the cut-3 script. The checkout was fast-forwarded to
  `77d36a7`; the parts assembled to the committed harness, so no local commit was made.
  - **108-0a failed:** `got '|base107|measured', want 'full|base107|measured'`. The check reads whether the pin's
    short id resolves to its full form in the clone, before 108-infra fetches the release branch.
  - **Why, and why it is a trial artifact.**
    - In a devres108 trial the clone is snap2's (14 Dec 05:04), fast-forwarded only on `wt-rh108`. Cut 3 (`3767406`,
      14 Dec ~16:15) is on `release/5.18.108` and postdates the snapshot. Cut 2 predated it, which is why trials 1–3
      passed this check.
    - 108-infra a then fetches the release branch and finds the pin, so the rest of the trial runs on cut 3.
    - A record run clones the checkout at the chain's start, every branch included, so its clone holds cut 3 from
      the beginning.
  - **Consequence.** `post108` refuses the record run on any FAIL line, by design. If 108-0a is trial 4's only failure,
    the record run is started by hand, once `after108`'s Part XT rehearsal has finished: `record108.sh` with
    HARNESS_COMMIT `309111b`, alone.
  - **Result** (08:30:13–11:55:06 UTC): 4,072 passed, 4 failed. Three are the snapshot's (known limit 10: 98-0, 99-0
    and 100-0); the fourth is 108-0a. **5.18.108's own sections: 521 passed, 1 failed.** These are trial 3's 522
    checks, and 108-0a is the only one to read differently. Every reading reviews 4 and 5 added passed again, now on
    the cut-3 script.
  - `post108` refused the record run at 11:56:06 UTC, as designed (*"108-0 sections 1, FAIL lines 1, failed '4',
    before '3'"*).
  - **Checked before the record run:** the chain's first rehearsal makes its clone with `git clone --no-hardlinks` of
    this checkout, which copies every local branch. `release/5.18.108` here is `37674067…`, a commit object. So the
    record run's clone holds the pin before 108-0 reads it.

- **The record run, attempt 1 (record108 v4, 15 Dec 12:00 UTC on `e07e26b`), was killed** when the session restarted;
  its log stops at 12:38:37 in 97-pre, at 513 ok and 0 FAIL. The machine rebooted; `/tmp` kept its files.
- **Attempt 2 (v5, 18 Dec 01:46 on `3553c49`) was stopped by hand at 02:23**, at 733 ok and 1 FAIL: 97-3, *"the deploy
  left the quarantine as it was, no copy of the code on the host or in /tmp, and never called Evolution"*, read
  `…3000` against `…3010`. Its `left_tmp97` counted 0 against a start count of 1.
  - **Cause, traced:** 5.18.97's harness makes `/tmp/dnb-5.18.97-cih-rhcontrol` at line 442 and removes it at line 447.
    Attempt 1's last check is line 429's, so it was killed between the two and left the folder behind. Attempt 2's
    start count (line 169) counted it, line 447 removed it, and 97-3 read one fewer.
  - **My error:** after the reboot I removed only attempt 1's `/tmp/tmp.*` folders, not everything it left in `/tmp`.
  - Attempt 2's own leftovers (its sandbox, eleven `tmp.*` files and one `dnb-5.18.97-code-*` folder) were removed.
    Then `/tmp` held nothing of the chain's own names (`dnb*`, `rh*`, `dn-master-lock-*`, `dn_autopull_*`). The
    release suites' `dn_*` folders stay: no harness of the chain names them, and attempt 2 passed its clean sections
    with them present.
  - **A rule for any later restart:** before a record run, `/tmp` must hold nothing the chain names, checked by
    name, not by age.
- The trial-4 log and both attempts' logs hold no "command not found", "unbound variable" or "syntax error" line.
- **Attempt 3 (v6, 18 Dec 02:28 on `af6118f`) was killed by a container reboot at 03:37:45**, in 99-1, at 1,231 ok and only
  98-0 and 99-0 failed. Measured from the container's own diagnostics: every session ends with SIGTERM, three of them at
  exactly 12.5 hours, and two reboots killed runs. A run from scratch needs about 18 hours, so **amendment R2** (design §E,
  `c1e16ea`) makes the record two parts: chain2 (from scratch, alone, 3,551 ok, 3 known FAIL) and 5.18.108's sections from
  its snapshot, declared before they start. `devres108` now refreshes every branch into the snapshot's clone.
- **Part 2, attempt 1 (trial r2):** 108-0a passed, as a fresh clone would make it. It started half an hour late: my own
  watcher's filter held the word the runner's quiet check looks for, so the runner waited on it (watchers must write such
  words in bracket form — the standing rule, broken by me once). Result: **4,067 passed, 9 failed** — the chain's three and
  six of 5.18.108's own, all in 108-8 and all from 108-8o's `--check` beginning in its rollback's copy second (A14 refused
  the redeploy after it, rightly). Every case after step 8 passed. Fixed in the harness (`eeefafa`).
- **Part 2, attempt 2 (trial r3, 18 Dec 06:30:44–08:48:00 UTC, on `a5913ab`) — THE RECORD's second part, declared before it
  started: 4,073 passed, 3 failed** (the chain's three, before 5.18.108's own sections); **own 522 passed, 0 failed**.
  108-8o-RD and 8j passed with the one-second wait; 108-10j read the end state as designed; the log holds no shell error.
