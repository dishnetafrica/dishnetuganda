# wip/ — work in progress, kept here only so a container restart cannot lose it

`release-5.18.109.patch` is `git diff 3767406..<the local release/5.18.109 tip>`: the 5.18.109 release being built
(Parts H, S, N, L, E, V/U, FW and XT; the plan is `build-5.18.109/PLAN.md`), not yet a release. Apply with `git apply` on a
checkout of `3767406` (`release/5.18.108`). It is replaced at each milestone. Nothing here is deployed or deployable.
From M1 on it is the diff to the local `wip/5.18.109-next` tip, the milestone being built while the previous one's
suites run on `release/5.18.109`; the release branch is fast-forwarded to it once those suites pass.

`release-5.18.108.patch` is `git diff 771a3c1..<the local release/5.18.108 tip>`: the 5.18.108 release being built (Part QF
alone; wip/design-5.18.107/78-…, §QF.12), not yet a release. Apply with `git apply` on a checkout of `origin/release/5.18.107`
(`771a3c1`). It is replaced at each milestone. Nothing here is deployed or deployable.

`release-5.18.103.patch` is `git diff 1a0ea5f..<the local release/5.18.103 tip>`: the 5.18.103 release being built
(root `docs/72` §G), not yet a release. Apply with `git apply` on a checkout of `origin/release/5.18.102` (`1a0ea5f`).
It is replaced at each milestone and the folder is removed when the release branch is pushed on the operator's word.
Nothing here is deployed or deployable.

`design-5.18.107/` holds two design drafts, not yet reviewed in their present form and not yet in root `docs/`:
`76-…-5-18-107-design.md`, the 5.18.107 design as re-scoped on 25 Nov (Parts Q, K, X, F-1, F-7, F-8 and the week's items,
Part W), and `77-…-5-18-108-draft.md`, Parts H, S, N and L carried to 5.18.108 word for word. Each moves to root `docs/`
once its review findings are taken. Nothing in them is built.

`release-5.18.104.patch` is `git diff 221c9dc..994d660`: the 5.18.104 release (root `docs/73`), one commit on
`origin/release/5.18.103` (`221c9dc`). `release/5.18.104` = `994d660` was pushed on the operator's word on 7 Nov, so the
patch is now only a copy of it. Apply with `git apply` on a checkout of `221c9dc`. Nothing here is deployed.

`release-5.18.105.patch` is `git diff 994d660..7835906`: the 5.18.105 release (root `docs/74`), one commit on
`origin/release/5.18.104` (`994d660`), re-cut on 14 Nov after suite pass A3 (the first cut, `f764699` of 9 Nov, is kept
under `refs/keep/5.18.105-cut1`; root `docs/74` §S.1). `release/5.18.105` is NOT on origin: it is
pushed only on the operator's word, and until then this patch is the only copy a container restart cannot lose. Apply
with `git apply` on a checkout of `994d660`. Nothing here is deployed.

`derive-5.18.105/` derives `scripts/deploy-5.18.105.sh` from `scripts/deploy-5.18.104.sh` by asserted text edits — parts
A, B, LK, R, V, O, P, L, H, C and Z, each asserting its anchor, its count, its replacements and its result — and renders
`scripts/sales-followup-report.sh` again for the new pin: `python3 -I derive105.py REPO RELEASE_REPO PIN_FULL`, with
RELEASE_REPO a clone holding `7835906` (PIN_FULL, the full id of `release/5.18.105`). Run twice, it writes byte-identical
files, and the committed script and report wrapper are that output.

`derive-5.18.104/` derives `scripts/deploy-5.18.104.sh` from `scripts/deploy-5.18.103.sh` by asserted text edits — parts
A, B, F, R, H, V, O, P, C, T and Z, each asserting its anchor, its count, its replacements and its result — and renders
`scripts/sales-followup-report.sh` from `report_wrapper.sh.txt`: `python3 -I derive104.py REPO RELEASE_REPO PIN_FULL [OUT]`,
with RELEASE_REPO a clone holding `994d660` (PIN_FULL, the full id of `release/5.18.104`). Run twice, it writes
byte-identical files, and the committed script and report wrapper are that output (root `docs/07`, 5.18.104's entry).
`scripts/sales-followup.sh`, the switch tool's wrapper, is written by hand; the derivation only parses it (`bash -n`).

`derive-5.18.103/` derives `scripts/deploy-5.18.103.sh` from `scripts/deploy-5.18.102.sh` by asserted text edits
(each part asserts its anchor, its count, its replacements and its result): `python3 -I derive103.py REPO RELEASE_REPO
PIN_FULL OUT`, with RELEASE_REPO a checkout of release/5.18.103 at PIN_FULL. NOT for use yet: the pin is a work-in-progress
commit, the script is unrehearsed and under review; it is re-derived on the final release commit.
`scripts/deploy-5.18.103.sh` is that derivation's current output, committed so the rehearsal being written can read it:
NOT for use — it pins a work-in-progress commit that is not cut on 1a0ea5f, so its stage A refuses every run (A0), and
release/5.18.103 is not on origin.

`tests-5.18.103/` holds three tools used on the release's copy of `tests/test_quote_from_ucrm.php`, none of them part
of the release. `plantable_qfu.php TREE` reads every weakened copy and says which cannot be planted on TREE (each
anchor exactly once, applied in order as the runner applies them); it writes nothing. `reanchor_qfu.py TREE` rewrites
the 20 copies whose code 5.18.103 moved (19) or that 5.18.102's round 11 had already left unplantable (ML79's refusal
copy) so each plants the same fault where the code now lives; every edit asserts its anchor, count and result.
`remaining_qfu.php TREE LOG` prints, as one anchored --mutants regex, the copies a log does not show caught.
