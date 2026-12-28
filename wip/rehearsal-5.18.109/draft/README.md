# Rehearsal 5.18.109 — build step 1 drafts (not run; checkpoint)

Drafts of `scripts/harness/deploy-5.18.109/` (MAP-rehearse.md §7.3 item 1; MAP-seed.md §3–§7), written into the
session's scratchpad by read-only agents and copied here as a checkpoint. **Nothing here has been executed**: the
5.18.109 release suite holds the machine; only `bash -n`, `php -l`, `py_compile` and `ast.parse` were run.

- Round 1 (`wf_4b84cff3-41a`): skeleton + step machinery + 109-pre, and the seed files. Its checkers found 4 blockers
  and about 16 important problems (records written into the worktree, a deadlock between part 2, the measuring run and
  the derive, a wrong cut assertion, op-name mismatches, the follow-up switches).
- Round 2 (`wf_0db0c719-11f`): 42 of 43 findings resolved; a development mode on the interim script; records outside
  the worktree until post109 copies them; snap3 kept; recovery of an interrupted step; S0's follow-ups ON with the
  chain's conversations aged out of the scan window (`fu_age`) and fu_add only on a copy. Four important findings
  remained.
- Round 3 (`wf_bfbf6068-aa3`) and round 4 (`wf_29fd474b-b00`): those four and the halves' mismatches; follow-up
  sends accounted per case (`mpre109`/`mpost109`/`mpcheck109`, `evo-expected.txt`); one /tmp rule (`tmprule109`) for
  the snapshot, the step's EXIT and seq109's re-read; the record written `.pending` and renamed `.done` as the very
  last act; FIXTURES aligned to the final skeleton. Round 4's checker: ready for a development trial of part 2 and
  109.0 once the suite ends, with two important points, **fixed by hand on 28 Dec**: pre6d's want is open − expire :
  approved − expireappr, with `109-pre6d-0` asserting `closable=0` before the pass; and the /tmp sweep removes
  nothing while any run matching seq109's BUSYRX goes beside the step (the step is then not finalized). A trial must
  not overlap the release suite, the 21:05 UTC same-window cashbook check, a test run or a deploy script.
- Steps A1–Z are placeholders (`unbuilt109`, exit 70) for build step 3. `VB109_WANT`/`VBX109_WANT` are measured on the
  final script, never typed.
- `work/` holds the part files `rehearse.sh` is assembled from, and the registry generator.
- **Live copies since 28 Dec:** `rehearse.sh`, `rh109q.py`, `rh109-seed.php`, `rh109-read.php` and `FIXTURES.md` in
  `scripts/harness/deploy-5.18.109/`, and `devres109.sh`, `devsnap109.sh`, `seq109.sh` and `post109.sh` in
  `wip/rehearsal-5.18.109/dev/`, byte for byte these drafts when copied (where `rehearse.sh`'s header and `seq109.sh`'s
  PRECONDITION expect them). From then on every edit is made there, and this folder stays the checkpoint it was.
