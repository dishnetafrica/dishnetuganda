# The derivation's hand-offs between parts (5.18.109)

What each written part leaves for a later one: anchors it keeps intact, ctx keys it sets, texts it leaves for another
part to reword, and names it uses ahead of the part that defines them. A later part reads this before it is written;
partZ and keepcheck109 assert what is marked for them. The order is CRITIC.md §3's: A, B, MG, NS, SA, EVU, ME, L, R, FW,
DV, T, H, Z, then keepcheck109. S108 = scripts/deploy-5.18.108.sh as committed (309111b).

## Written and passing on cut 1 (d8aa5ce)

| Part | Edits | Commit |
|---|---|---|
| partA | 45 | 9cfc5b8; a7fc840 (one comment describes the withheld product) |
| partB | 24 | bbea602; c0f0ff6 (MEASURED); a7fc840 (Q-CA1's texts describe the products) |
| partMG | 44 | d3008ec |
| partNS | 16 | f1e7502 (drafted, wf_d37fa81c-c52) |
| partSA | 23 | f1e7502 (drafted, wf_d37fa81c-c52) |
| partEVU | 9 | c731be1 (drafted, wf_be60c5b2-c6c) |
| partME | 9 | eef742b |
| partL | 4 | e29e085 |
| partR | 26 | c731be1 (drafted, wf_be60c5b2-c6c; its "CANNOT TURN IT OFF" mustnot narrowed to 5.18.108's two QF wordings, since
  partEVU's EVU-G1 note rightly says 5.18.108's tools cannot turn E, V or U off) |
| partFW | 10 | a7fc840 (drafted, wf_4a3c15db-882; sha256 cf6c5626…, installed byte for byte) |
| partDV | 2 | a7fc840 (drafted, wf_4a3c15db-882; sha256 2d9021e6…, installed byte for byte; its display-only rule ran over
  partFW's text in the chain and passed) |
| partT | 76 | fba63f0 (drafted, wf_ceb33b57-ea5; sha256 67fc3334…, installed byte for byte) |
| partH | 73 | fba63f0 (drafted, wf_ceb33b57-ea5; sha256 1b794b2c…, then one asserted change: D9's summary comment takes 5.18.109's
  range and clause from partT's Git fact, ctx["t109"]["d9"] — partH was drafted beside partT and could not see it) |
| partZ | 0 (rules) | (drafted, wf_2f64506e-512; sha256 cb0e6b57…, installed byte for byte): Z1–Z34, 117 weakened copies
  each refused by its own rule alone, 3 pass controls |
| keepcheck109 | 0 (rules) | (drafted, wf_2f64506e-512; sha256 3a3f75e0…, installed byte for byte): K1–K7 with K4b, K5b, K5c;
  201 weakened copies, 32 pass controls, 3 folder-check copies |
| persona109.py | — | fba63f0 (drafted with partT; records the rehearsal's PERSONA measurement into partT's interim fields) |

**Derived twice, byte-identical (20 Dec, 20:09–20:29 UTC, `DERIVE_ALLOW_EXPECTED=1`):** 18,329 lines, sha256
`d0392d219dfc98beb3d2864c17b9e83fb5f34512f38c9144c2b5b23b5114c267`; the parts' edits 361 in all (A 45, B 24, MG 44,
NS 16, SA 23, EVU 9, ME 9, L 4, R 26, FW 10, DV 2, T 76, H 73, Z 0). An INTERIM build: PERSONA_SIGNATURE and
PERSONA_RB_SIGNATURE await the rehearsal's measurement (persona109.py), so nothing is written to scripts/ yet. (The
commit messages of a7fc840 and fba63f0 give 239 and 387 edits; the true counts are 212 for A–DV and 361 for A–H.)

**Review 1 (21 Dec; root docs/81 §R.6.6):** 19 findings, none refuted; fixed by 63 asserted edits drafted read-only
(`wf_3a3a1ece-2ed`; drafts/fix1_derivation.notes.json) — partMG 20, partH 17, partEVU 11, partZ 8, partR 5, partFW 2;
keepcheck109 unchanged. partMG now makes 45 edits (362 in all). The repair tool's fixes are in 2a59ae0. Their A..H chain
gives 18,376 lines, sha256 `e078fd2d…e708`. **Second round** (the fix check's N1–N6, `5ef1c8e`; drafts/fix2_*.notes.json):
33 edits (partMG 11, partZ 11, partH 9, partR 2); partMG now 45, 362 in all. **Derived twice byte-identical, 27 Dec
14:40–14:57 UTC: 18,404 lines, `ca28f68f…6221`**, partZ 34 rules / 136 copies, keepcheck109 10 rules / 201 copies.

## ctx keys

- partA: `added`, `changed`, `kept`, `n_added`, `n_changed`, `n_kept`, `n_pin`, `from_kept`, `from_pin`, `neither`,
  `runtime_changed`, `runtime_added`, `base_src` (771a3c1 — 5.18.108's `base106` is gone), `n_src` (5.18.108's list
  sizes — `n107` is gone), `v_older`/`v_old`/`v_new`, `mig_added`, `lib_added`, `prev_chain`, `qc_rb1_words`,
  `qc_rb1_ctl`, `qc_rb1_control`, `parth_folder_lines`.
- partB: `measured` (five values, "expected" until measure109.sh runs on the pin), `grep_sweep` (39, 3),
  `ep_closure`, `defined_by_later_parts` ([("MIG109_LAST", …)]).
- partMG: `mig109` (sha, md5, stmts, objects, column), `mg109` (retired, revived, new names — for partZ's and
  keepcheck's lists; since review 1 also `fix`, MG093_FIX — mg093_fix, the one shape scripts/repair-093.sh repairs;
  mg093 can now read `objsql=part`).
- partSA: `named_ahead` ((code, part) pairs: EVU-G1, EVU-N1, WB-N1, FW-G1, FW-N1, FW-CA1, O15-CA1), `sa_rows_f`,
  `sa_v10`, `sa_kits`.
- partL: `lm_n`, `lm_ln_n`, `lm_files`, `lm_held_in_tests`, `lm_log_lines`.
- partEVU: `evu` (modes, codes EVU-G1/EVU-B1/EVU-N1/WB-N1/EVU-CA1/EVU-ON/SC-CA1, `vault_modes` ["ex", "wb"],
  `stage_call`, `r_last`, `state_line`, `state_keys` WB_A/WB_CLAIMS/WB_LEDGER, `display_vars`, `claims_days` 45,
  `ledger_days` 60, `sc_inputs`, `sc_run_site`, `sc_folder`).
- partR: `qf_interim_sha` ("bd5a8cbf75be"), `rb109` (order, qf, evu, loop, funcs, retired, dv_off, dv_repair,
  qw_fields, qw_classes, statement); appends ("EVU-B1", "partEVU") to `named_ahead`.
- partFW: `fw` (modes fw/fx/ox, codes, `vault` — QF_PHP's whole list, S108's ten plus ex, wb, fw, fx, ox —
  `state_keys` FW_TAG/FW_B/FW_WHP/FW_KITP/FW_FEEP/FW_KITPL, `for_parth` FW_OFFFORMS/FW_BCD_SAY/FW_TAG,
  `display_vars` [O15_CLEAR_CMD], `r_last` `o15_after "${ICODE_R:-}"`, `state_line`, `tag_call`, `stage_call`,
  `go_line`, `o15_ids_line` FW_O15_IDS="10,12"); appends ("O15_CLEAR_CMD", …) to `defined_by_later_parts`.
- partDV: `dv109` (vars — the twenty —, owner, top, rhs, labels, set_config — the fifteen naming it —, repair, off, on,
  qf_on, o15_value, kb_only, kb_new_rows [FEE_REGULATORY], fw_header, retired, printed_by, owner_cmds_calls — 6 at
  partDV's turn —, cut).
- partT: `t109` (fw_prompt, fw_prompt_sha, persona_state "expected" until persona109 records, persona, d9, z17 — BR1's
  and Q-G1's new heads —, helped, hw_range, web_direct_calls); `measured` gains PERSONA_SIGNATURE and
  PERSONA_RB_SIGNATURE as expected, so derive109 refuses the committed script until persona109 records them.
- partH: `h_title`, `h_own`, `h_owner_head` (printed twice), `h_names`, `h_verdict` (since review 1 three elements:
  "PASSED — 093 NOT WHOLE", its closing line with the keyed `$MG093_WHY`, and WHY93, the block that keys it), `h_checks`, `h_owner_cmds` (7 guards), `h_steps` (the eleven printed owner-step lines in source order:
  FW_WORDING_CMD, KB1_DRY_CMD, KB1_CMD, O15_SET_CMD, EC_ON_CMD, CS_ON_CMD, QF_FEES_ON_CMD, QF_FULL_ON_CMD, KB2_DRY_CMD,
  KB2_CMD, WB_ON_CMD).

## For partEVU

- partNS (C1) writes, in the lk mode's line, the fields EVU-G1 and EVU-B1 read: `evu=` (the three switches read on,
  `key:place`), `evuctl=` (ok|bad), `evuread=` (`ec:`, `cs:`, `wbrow:` — the pin's readers), `evux=` (the five
  reported keys, `key:places`), `exn=` (O15's id count, or `?Class`).
- partNS keeps intact: the two `ns_check` call lines, and the line before `# lk_stage_a SUB — …` (partEVU inserts
  evu_check before that line and its calls after the two ns_check calls).
- RD9's assertions on 3767406's writers (no file names any of the eight keys; set_config refuses unmanaged keys; the
  generic writers) and the E/V/U reader inventory are partEVU's alone (C3): partNS dropped them.
- The codes partSA names ahead must be used exactly: EVU-G1, EVU-N1, WB-N1 (and FW-G1, FW-N1, FW-CA1, O15-CA1 for
  partFW).
- partSA owns the sx mode (bounded by `case 'rbn':`), the sa_stage call line and stage R's lines; partEVU inserts after
  them (C5, C7, C8). partMG owns the state-file printf; partEVU inserts its own after it (C10).
- RD31: the E/V/U repair sets value 0, never `--clear`.

## For partR

- partL leaves lm_rb1's "(RB108)" to partR to rename (S108:8213).
- partMG owns db_judge, R7 and RB's call (C12): partR re-points only the database section's other comments.
- C11: partR owns the tax-text class reader (QF_INTERIM_SHA, RBQW_PHP, rb_qw_interim); partFW and RD32 call it.
- C16: partR owns the summary comment S108:16390-16399 only; :16385 stays byte for byte.
- C17: the PUTBACK_HAZARD comment (S108:12427-12436) keeps 5.18.108's line split; neither partR nor partT uses
  lines_between across it.

## For partFW

- partSA's QO lines (the QO /tmp list, QO_ROWS, qo_run) keep their code byte for byte; partFW adds `fwrows` with a
  comment line of its own beside its block (C6, partSA's open question).
- An empty `SA_ROWS_F` means "not read" for FW-CA1 and O15-CA1.
- RD34's kit match: the kit names are not exported by the sa mode (`ctx["sa_kits"]` is a count); partFW re-derives the
  match.
- C4: partFW is the one writer of QF_PHP's vault list (the full list, written last). It must add partEVU's `ex` and
  `wb` (`ctx["evu"]["vault_modes"]`): without them both read no copy vault and EVU-CA1's controls fail closed (bad or
  NOT ESTABLISHED, never a false pass) — a broken release check all the same.
- partEVU's anchors for partFW: its modes go after partEVU's ex/wb modes and before `    case 'rbn':`; fw_stage after
  the evu_stage call line (`ctx["evu"]["stage_call"]`); fw_after and o15_after after `sc_after "${ICODE_R:-}"` (the
  `r_last` key); any state line after partEVU's `printf 'WB_A=%s\nWB_CLAIMS=%s\nWB_LEDGER=%s\n'` (`state_line`).
- The tax-text reader is partR's: `rb_qw [REF]` → `qw=read kt= fp= tl= st= one= amt= ref= yh= yhs=` or
  `qw=unread(<why>)`; helpers rb_qw_word CLASS, rb_qw_say LINE, rb_qw_live LINE, rb_qw_note WHEN LINE; RBQW_PHP and
  QF_INTERIM_SHA at top level. FW-G1 a calls it or reuses RBQW_PHP — never a second classifier. Which amount is
  passed as REF (RD32) is partFW's and partH's to decide; no partR caller passes one.

## For partDV

- owner_cmds is carried byte for byte from S108 (from `# owner_cmds — 5.18.108 (root docs/77 §QF.15.3 QD14, QD24,
  QD32): ` to its closing `}`); in the result it is followed directly by the comment line starting `# rb_var KEY
  off|repair —`.
- It must assign all eight of rb_var's variables — QF_FULL_OFF_CMD, QF_FEES_OFF_CMD, EC_OFF_CMD, WB_OFF_CMD,
  CS_OFF_CMD, EC_REPAIR_CMD, WB_REPAIR_CMD, CS_REPAIR_CMD — UNCONDITIONALLY whenever it returns 0: rb_var runs under
  `set -u` and expands each once (`printf '%s' "$VAR"`), so one left conditional aborts the rollback's printing.
- The repairs (RVC-4, RD31): the pin's set_config from the release commit's git archive, run as the book's owner in a
  folder of its own under the container's /tmp, removed after, against the data folder, value 0, never `--clear`.
  partEVU prints `      $X_REPAIR_CMD` alone and then notes the line `  <key> = 0`.
- The top-level QF_RESTORE_CMD block (from `# 5.18.108 (root docs/77 §QF.15.3 QD14, QD25; root docs/76 §T.8's rule,
  carried): the named display variables`) and the old QF repair pair are partDV's to retire: after partR nothing
  outside that block names them (RD7, RD39).

## For partH

- Verdict (RD35): `MG093_FAIL` counts 093's failures apart from FAIL (bad093); `MG093_SAY` names the first (wait,
  unread, whole, partial). A run with FAIL=0, NOT_YET=0 and MG093_FAIL>0 is "PASSED — 093 NOT WHOLE": DO NOT ROLL BACK
  FOR THIS, send the log; the owner's steps are printed. The "checks" line must count MG093_FAIL. MG_SAY=na stays
  NA-CA1's probe 1 alone.
- partA's guard allows two header lines naming /root/dnb-5.18.108 (`parth_folder_lines`, S108:574, :592): partH
  rewrites them; partZ's Z14 sweeps the result.
- From partEVU: `$WB_A` (sending | none | unread) places H0c — sending: right after a PASSED deploy; none: last;
  unread: NOT ESTABLISHED, N-V3 reads it. In --after-only WB_A comes from the state file through wb_rec inside
  evu_after. Codes to name: EVU-G1, EVU-B1, EVU-N1, WB-N1, EVU-CA1, EVU-ON, SC-CA1. A switch set only in the store row
  reads 1 in the pin's reader and off in the tool's show (V's show reads PluginConfig::read): --after-only reports it
  as FAIL, deliberately; partH words that case.
- From partR: RB_BACK and RB_STAYS are reused by name, never retyped. The header lines and the summary's names lines
  still naming rb_pre108/rb108/RB108 (S108 ~16008, 16011, 16236, 16342, 16347) are partH's; QCV1_SAY is untouched.
  The summary's fault remedy covers Part QF only (docs/80 §FW.3.10); whether E, V and U get a sentence (each switch 0
  alone) is partH's to decide against docs/81 — no RD says so yet, so none may be invented.
- Header texts left for partH: the QF repair text (S108:614) and "THE SWITCHES (NS; QD10, QD11)" (S108:126); SA-G1
  as a refusal (S108:113, :137-141, :800) and "SA-G1 and SA-CA1 are $EXPECTED_VERSION's own" (S108:16006); the
  summary's "ME-CA2 on ai_reply and inbound_mail, RB107 as RB108" (S108:16011); 093's header and option prose
  (S108:118-122, :162, :625, :649, :752, :774).

- From partFW: `FW_OFFFORMS` (yes | no | unread), `FW_BCD_SAY` and `FW_TAG`. Part QF's switch-on pair is printed only
  where FW_OFFFORMS reads yes, with FW_BCD_SAY beside it and the AI check's QF-CK3 named as the gate for the standard
  records (RVS-12). In --after-only FW-G1 (b)'s present and archived counts are stage A's (FW_B, from the state file;
  no uCRM request is added, RD28) and the text says so.
- RD32: no part keeps a price. If the wording step compares an amount, partH reads it in memory only, never prints it,
  and names where it is read; otherwise it says the price was not compared.
- From partDV, the variables partH alone prints (`ctx["dv109"]["printed_by"]`): QF_FEES_ON_CMD and QF_FULL_ON_CMD (still
  expanded at S108's owner block, which partH rewrites), EC_ON_CMD (H0), CS_ON_CMD (H0b), WB_ON_CMD (H0c), O15_SET_CMD,
  KB1_DRY_CMD, KB1_CMD, KB2_DRY_CMD, KB2_CMD and FW_WORDING_CMD. Each but FW_WORDING_CMD after `if owner_cmds; then`;
  each alone, with text between, inside echo or printf double quotes only (partDV's display-only rule). Beside them:
  set_config's `  <key> = <value>` line (for O15 `  ai_plan_exclude_ids = 10,12`); beside the two dry runs, RD37's
  "the dry run opens the live store" (it runs pending migrations before it rolls its own transaction back), and part
  1's dry run reports FEE_REGULATORY as 1 to be added where it is absent; beside FW_WORDING_CMD, RVS-11's sentence
  (its log in /root/dnb-sales and the AI check's carry the fee's amount, never a name or a number), that it asks for
  YES, and that it refuses while any deploy-5.18.N.sh runs, so it runs after this script has ended.
- The header's and the summary's `qf-wording-restore` and `QD25` (result lines ~154, 159, 576, 596, 617, 17236,
  17241) are partH's to reword; after partH none may remain in printed text (RD39).

## For partT

- lm_stage's call-site comment "in 771a3c1 and as installed" (S108:13772-13773).
- MODE_NOTE's web-direct sentence ("A web-direct application is handled by $BASELINE_VERSION exactly as
  $EXPECTED_VERSION handles it") is carried by partR unverified for 5.18.109: partT re-verifies it against the delta
  (Parts E and U, existing-customer handling, the sales follow-up) or rewords it.
- E#26 (S108:8578) is partT's; partSA leaves it alone.
- From partFW: a deploy (and --redeploy) now asks FW-G1 (e)'s one question (RD40's sentence, read from docs/81) after GO
  and before DEPLOY; only NOTAGGED or LISTED goes on. --check prints that it will be asked (the GO line). The
  rehearsal types NOTAGGED (or LISTED) before DEPLOY.

## For partZ and keepcheck109

- Assert `${MIG109_LAST}` (named by partB's A0 ok line) is defined in the result.
- Re-run partB's grep sweep over the whole result (later parts add literal greps of delta files).
- Consume `ctx["named_ahead"]`: each code printed by the whole script.
- `ctx["mg109"]`: MG-CA2 is a code again; neg092, QF_G2_NEG092, db_mig107 and MIG107_STMTS/_BAD/_SEEN/_SCB/_SC2/_NX stay
  retired; keepcheck's K4b requires the one-row branch; K6's MigrationRunner modes are trial, neg and neg093.
- A 093 failure line may never say the AI reply stops (RD6, RD35) — partMG asserts it on its own text; partZ on the
  whole result.
- nsctl (carried, RD7) iterates $NSP, so a cut place list would pass its own control; partZ may guard $NSP's line.
- SC-CA1 (partEVU) has one run site (`ctx["evu"]["sc_run_site"]`): a docker exec of the INSTALLED set_config with
  --key/--value on a throwaway /tmp folder — a K1/K5/Z2 exception (no live state changes; the folder is dropped).
  Its inputs are fixed: refused `12,x` is RD15's own text (12 is also one of O15's ids — allowed here as RD15 types
  it), accepted control `7, 41`, never printed. Stage R's order is sa_after, evu_after, sc_after (Z13).
- K6/Z24: partEVU's ex and wb modes use no MigrationRunner and no CrmApiClient; wb opens the book read-only.
- partR re-based the rollback's printing: rb_var holds one `printf '%s' "$VAR"` per variable; rb_show is called twice
  with off (rb_pre109, rb109) and once with repair (rb109); pb_para one rb_var with "$how"; the summary one rb_var
  with off. Z22/KEY_LOOP/PB_LOOP/K5 counts carried from 5.18.108 move to this shape. The ROLLBACK prompt's default is
  `${RB_PRE_SAY:-the switches not read}`. `ctx["qf_interim_sha"]` is present once in the result.
- partFW: codes FW-G1, FW-N1, FW-CA1, O15-CA1; modes fw, fx, ox use no MigrationRunner and no CrmApiClient and read
  configuration through PluginConfig::read; Z13's stage R order is sa_after, evu_after, sc_after, fw_after,
  o15_after; Z15: O15_CLEAR_CMD printed once, alone between blank lines; `NOTAGGED` already occurs twice before partFW
  (partR's text), so no part may mustnot it. The O15 ids appear literally from the parameter in three places —
  FW_O15_IDS="10,12" (partFW), `--value 10,12` in O15_SET_CMD (partDV) and SC-CA1's `12,x` (partEVU) — and are
  accepted by reading `ctx["o15_ids"]`, never by a typed literal.
- partDV: replace 5.18.108's DISPLAY_VARS, TOP_DV and REPAIR_SET with `ctx["dv109"]["vars"]` (20), ["FW_WORDING_CMD"]
  and `ctx["dv109"]["repair"]`; the retired names (`ctx["dv109"]["retired"]`) stay absent result-wide; after partH,
  refuse `qf-wording-restore`, `QF_RESTORE_CMD` and `QD25` in printed text (RD39); re-run the display-only rule over the
  whole result once partH's sites exist. Final printing sites: QF off pair — rb_var through rb_pre109, pb_para, the
  summary, rb109; E/V/U off — rb_var through rb_pre109, pb_para, the summary; E/V/U repairs — evu_repair plus rb_var
  (rb109, pb_para); O15_CLEAR_CMD — partFW; the rest partH's.
- At partH's turn (A…H, 20 Dec, checked by hand): partDV's display-only rule holds over the whole result (every one of
  the twenty expanded only inside echo or printf double quotes); none of qf-wording-restore, QF_RESTORE_CMD, QD25,
  "INTERIM SENTENCE AFTER THE ROLLBACK", "N-QF13 FIRST", §QF.16 or the QF repair pair remains; no catalogue name more
  often than S108, no new number of four or more digits. partZ asserts all of it.
- From partT: Z17's phrases become `ctx["t109"]["z17"]`; PERSONA's new phrases ("with Part FW's two declared Uganda
  wordings put in", "root docs/81 §R.6 RD16"); FW_PROMPT and FW_PROMPT_SHA (one line after PERSONA_RB_SIGNATURE).
- From partH: keepcheck109 selects QF_FEES_ON_CMD and QF_FULL_ON_CMD from `h_steps` by name, never by position
  (keepcheck108 read [0] and [1]); RD35's closing line appears three times (the 093 verdict, NOT YET's 093 line,
  FAILED's 093 branch); the header's test-file list names PH_price_hi and the "No Auto Reply" attestation, which RD23's
  H/XT refusals must allow. "PASSED — 093 NOT WHOLE" exits 0, as PASSED does; the verdict text tells them apart.
- Z23 by hand at partDV's turn (A…DV, 20 Dec): no name of the pin's catalogue (24) more often than S108 carries it,
  no new number of four or more digits. partA's and partB's three texts that named the fee and the withheld product
  now describe them ("the kit's one-time fee", "the support product Part FW withholds"), as partFW does.
- keepcheck109 (RD29, RD36): K5's known forms are exactly `ctx["dv109"]["rhs"]` — DV_OWNER, its --clear variant, the
  re-keyed REPAIR_RHS, the seed tool's form and the header form; refuse a display variable naming tools/set_config.php
  without `2>&1 | sed '/^  AI SETTINGS\$/,\$d'` right before its $(LOGW …), and an empty one; K1's act clause exempts
  owner_cmds' display lines. Drop keepcheck108's QF_RESTORE_CMD forms and weakened copies.

## Open, outside the parts

- scripts/repair-093.sh's gate is widened to 5.18.108 with 093's file on disk (7f974c8); its harness passes, 79 passed,
  0 failed, 7 of 7 copies caught, twice (f504bad; root docs/81 §R.6.5). Its review is still owed before the hand-over.
- RVC-14's record ("the tool is 994d660's bytes" stale since 5.18.107, partNS's finding) is corrected in docs/81
  §R.6.5, measured from Git (20 Dec).
- FW_WORDING_CMD keeps fw-wording.sh's header form, `git pull` included, as RVS-11 says ("as its header gives it").
  The pull can move the server's checkout to a newer branch tip before the next `--after-only`, the same exposure as
  every printed RUNBOOK_CMD. Kept; recorded for the derivation review.
- The repair keeps 5.18.108's short `$EXPECTED_PLUGIN_COMMIT` (K5's known form; A0 asserts it names the full pin).
- getDataDir (the seed tool) and the script's PDD_IN agree where uCRM's ucrm.json names pluginDataDir, the normal
  case; asserted from Git, not measured on the server.
- The rehearsal (from partT and partH): the measuring run prints exactly one `RH-NOTE PERSONA (for the derivation's
  record): …` line and one `MEASURE ONLY` line, then `python3 -I wip/derive-5.18.109/persona109.py <log> <commit>`;
  persona109 refuses any signature but RD16's expected one; the tree guard counts tests/fixtures/fw_prompt.php in.
  The summary runs in the classes partH tested: WB_A sending/none/unread, FW_OFFFORMS yes/no/unread, owner_cmds
  unknown, each wording class, each verdict.
- From partZ and keepcheck109, for the derivation review:
  - the names line's "RB107 as RB109" is kept: the line says these checks are 5.18.107's own, carried and re-pointed,
    as 5.18.108's said "RB107 as RB108";
  - partZ types five measurements of this result (Z14's HIST, Z16's six NOT_YET gates and three AFTER_CMD lines, Z23's
    NEW_WORDS — Last, Next, None — and Z34's 22-claim inventory): a later wording change must re-measure them;
  - Z32's O15_CLEAR_CMD defined-ahead check has no copy refused by Z32 alone (Z2 and Z20 also refuse its removal);
  - keepcheck F1/F2: R8's carried quotation fixture (S108:15004–15011) holds two prices the design records name, and a
    kit's display name is carried from S108 — both 5.18.108's text, unchanged by 5.18.109; RD24 concerns the tax
    texts. Not widened, not changed; for the review;
  - one derive takes about ten minutes (partZ about 3, keepcheck109 about 7).
- RVC-15: QuotationService's WhatsApp line and webhook.php's summary are judged as each file's one line evaluated
  through the installed QuoteTaxLine::TEXT, not rendered end to end (that needs uCRM or the webhook entry point);
  ConnectionQuote and PluginQuotePdf are rendered. For the derivation review.

## Display variables (fixed 20 Dec, before partR, partEVU, partFW, partDV and partH are written)

Assigned by partDV alone (owner_cmds' forms: DV_OWNER `-u $DB_OWNER … $(LOGW …)`, REPAIR_RHS the pin's git archive in
the owner's mktemp folder); every other part names them and prints each alone, with text between, never runs one.
Every printed set_config goes through the filter `sed '/^  AI SETTINGS$/,$d'` (RD36).

| Name | What | Printed by |
|---|---|---|
| QF_FULL_OFF_CMD, QF_FEES_OFF_CMD | Part QF's off pair (carried) | rb_pre109, pb_para, the summary, rb109 (RD19, RD31) |
| QF_FEES_ON_CMD, QF_FULL_ON_CMD | Part QF's on pair (carried) | partH's switch-on step (RD22, RVS-12) |
| EC_OFF_CMD, WB_OFF_CMD, CS_OFF_CMD | E, V, U at 0 through the installed 5.18.109 set_config | rb_pre109, pb_para, the summary (RD19) |
| EC_REPAIR_CMD, WB_REPAIR_CMD, CS_REPAIR_CMD | E, V, U at 0 through the pin's set_config from git archive (value 0, never --clear: RD31) | EVU-G1's refusal (RD8, RVC-4), rb109 and pb_para where the installed tool is 5.18.108's (RD31) |
| EC_ON_CMD, CS_ON_CMD, WB_ON_CMD | H0, H0b, H0c | partH (RD22; H0c per RD33/RVC-16) |
| O15_SET_CMD | `--key ai_plan_exclude_ids --value <ctx["o15_ids"]>` | partH's same-day step (RD22, RD38) |
| O15_CLEAR_CMD | `--key ai_plan_exclude_ids --clear` | O15-CA1's RD34 FAIL (partFW) |
| FW_WORDING_CMD | scripts/fw-wording.sh, its header form, without LOGW (RVS-11) | partH (RD22, RD32) |
| KB1_DRY_CMD, KB1_CMD, KB2_DRY_CMD, KB2_CMD | tools/seed_knowledge.php --refresh-seeded --only=… [--dry-run], -u $DB_OWNER (RD37) | partH |
