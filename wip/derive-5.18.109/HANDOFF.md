# The derivation's hand-offs between parts (5.18.109)

What each written part leaves for a later one: anchors it keeps intact, ctx keys it sets, texts it leaves for another
part to reword, and names it uses ahead of the part that defines them. A later part reads this before it is written;
partZ and keepcheck109 assert what is marked for them. The order is CRITIC.md §3's: A, B, MG, NS, SA, EVU, ME, L, R, FW,
DV, T, H, Z, then keepcheck109. S108 = scripts/deploy-5.18.108.sh as committed (309111b).

## Written and passing on cut 1 (d8aa5ce)

| Part | Edits | Commit |
|---|---|---|
| partA | 45 | 9cfc5b8 |
| partB | 24 | bbea602 |
| partMG | 44 | d3008ec |
| partNS | 16 | (drafted, wf_d37fa81c-c52) |
| partSA | 23 | (drafted, wf_d37fa81c-c52) |
| partEVU | 9 | (drafted, wf_be60c5b2-c6c) |
| partME | 9 | eef742b |
| partL | 4 | e29e085 |
| partR | 26 | (drafted, wf_be60c5b2-c6c; its "CANNOT TURN IT OFF" mustnot narrowed to 5.18.108's two QF wordings, since
  partEVU's EVU-G1 note rightly says 5.18.108's tools cannot turn E, V or U off) |

## ctx keys

- partA: `added`, `changed`, `kept`, `n_added`, `n_changed`, `n_kept`, `n_pin`, `from_kept`, `from_pin`, `neither`,
  `runtime_changed`, `runtime_added`, `base_src` (771a3c1 — 5.18.108's `base106` is gone), `n_src` (5.18.108's list
  sizes — `n107` is gone), `v_older`/`v_old`/`v_new`, `mig_added`, `lib_added`, `prev_chain`, `qc_rb1_words`,
  `qc_rb1_ctl`, `qc_rb1_control`, `parth_folder_lines`.
- partB: `measured` (five values, "expected" until measure109.sh runs on the pin), `grep_sweep` (39, 3),
  `ep_closure`, `defined_by_later_parts` ([("MIG109_LAST", …)]).
- partMG: `mig109` (sha, md5, stmts, objects, column), `mg109` (retired, revived, new names — for partZ's and
  keepcheck's lists).
- partSA: `named_ahead` ((code, part) pairs: EVU-G1, EVU-N1, WB-N1, FW-G1, FW-N1, FW-CA1, O15-CA1), `sa_rows_f`,
  `sa_v10`, `sa_kits`.
- partL: `lm_n`, `lm_ln_n`, `lm_files`, `lm_held_in_tests`, `lm_log_lines`.
- partEVU: `evu` (modes, codes EVU-G1/EVU-B1/EVU-N1/WB-N1/EVU-CA1/EVU-ON/SC-CA1, `vault_modes` ["ex", "wb"],
  `stage_call`, `r_last`, `state_line`, `state_keys` WB_A/WB_CLAIMS/WB_LEDGER, `display_vars`, `claims_days` 45,
  `ledger_days` 60, `sc_inputs`, `sc_run_site`, `sc_folder`).
- partR: `qf_interim_sha` ("bd5a8cbf75be"), `rb109` (order, qf, evu, loop, funcs, retired, dv_off, dv_repair,
  qw_fields, qw_classes, statement); appends ("EVU-B1", "partEVU") to `named_ahead`.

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

## For partT

- lm_stage's call-site comment "in 771a3c1 and as installed" (S108:13772-13773).
- MODE_NOTE's web-direct sentence ("A web-direct application is handled by $BASELINE_VERSION exactly as
  $EXPECTED_VERSION handles it") is carried by partR unverified for 5.18.109: partT re-verifies it against the delta
  (Parts E and U, existing-customer handling, the sales follow-up) or rewords it.
- E#26 (S108:8578) is partT's; partSA leaves it alone.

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

## Open, outside the parts

- scripts/repair-093.sh's gate is widened to 5.18.108 with 093's file on disk (7f974c8); its harness has not run
  yet (task #46).
- RVC-14's record: "the tool is 994d660's bytes" was stale since 5.18.107, not only at 5.18.109 (partNS's finding);
  docs/81 §R.6.5's row to be corrected.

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
