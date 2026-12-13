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
- **The control gains R7's three inherited plants** (qftool, wrapper, verbs) on rh108q.py's copy of those rules — ten
  plants in all — so every rule the reader carries has a plant that bites.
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
