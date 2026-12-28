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
  remain for round 3.
- Steps A1–Z are placeholders (`unbuilt109`, exit 70) for build step 3. `VB109_WANT`/`VBX109_WANT` are measured on the
  final script, never typed.
- `work/` holds the part files `rehearse.sh` is assembled from, and the registry generator.
