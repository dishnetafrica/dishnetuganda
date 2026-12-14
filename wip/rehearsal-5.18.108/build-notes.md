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
