# Completeness critique of wip/derive-5.18.109/MAP.md (5.18.109 derivation map)

**Scope.** I read all 3,182 lines of MAP.md. I compared it with root docs/81 §R.6.3 (RD1–RD26) and §R.6.5 (RD27–RD40 and the unnumbered findings). I checked claims against `scripts/deploy-5.18.108.sh`, abbreviated S108 below (309111b; sha256 e0851a10…, 16,463 lines, the same as the working tree), against the pin worktree (d8aa5ce) and against 3767406. All of it was read-only.

**Main finding.** MAP.md was committed (5916343) before §R.6.5 (a77df69). It names none of RD27–RD40: `grep -c RD27…RD40` gives 0 for each. Several of its proposals contradict §R.6.5.

**Code that already exists.**
- `derive109.py` and `d109lib.py` exist (27c10cd). The driver already takes O15's ids as a parameter (derive109.py:5, :57-67), so the driver half of RD38 has landed outside the map.
- `derive109.py:52` still lists the twelve 5.18.108 parts, with no partEVU and no partFW.
- `scripts/repair-093.sh` exists (27c10cd).

## 1. Decisions not landed

**RD27 — 093's rollback and `--after-only` halves.** Mostly landed in partMG, the RD5 revival map and keepcheck K4b:
- `lk_mg_g1` reads DBS_A in rollback;
- RB is `either` only where 092 was last at the rollback's stage A;
- R7 is `loose either`;
- partR's RB_LAST clause says 5.18.108's runner applies 093 at the next boot.

Not landed: RVC-14's QC-RB1 note wording, "applied by it if absent at a rollback". partH H4 still says "passed over once applied" only, and partA leaves the wording open. **partA and partH** must use RVC-14's sentence.

**RD28 — product rows.** partFW adds `fwrows` (id, name, archived, isActive; no price, no request), so the decision is covered. Two problems:
- partFW edits partSA's QO lines (see Conflicts).
- FW-CA1's −2 control is "a catalogue accessory". RD28 says the −1 and −2 controls are both **hardware rows** run through DishNetTools' mapping, split, the feed, the shop and the tools API. **partFW** must make −2 a hardware row that is kept.

**RD29 — keepcheck coverage.** Partly landed (K1 gains the three switches; K6 gains neg093; K5 gains the new display variables). Not landed:
- K1's act clause must also cover Part E's four settings and `ai_plan_exclude_ids`, each with a weakened copy. The map leaves this as a Question.
- There must be a K1 exception for SC-CA1's single run site covering all its keys, not only the QF order control.
- "keepcheck refuses an empty display variable" is missing.
- K5's known forms must include H0, H0b, H0c, both Knowledge Base commands and fw-wording.sh.

Owner: **keepcheck109**.

**RD30 — after-copy judging. The map is contrary.**
- EVU-CA1 says "on a first deploy the keys must be absent", keyed on MG_G1. RD30 says the three switches are judged **off (absent or 0), never "absent"**, and the other five keys **as stage A read them** (LK-B1 → LK-CA1 equality).
- EVU-CA1 and O15-CA1 are "one note" in `--after-only`. RD30 says all eight keys are judged against LK-AO, an **-ON check** runs where a switch reads on (E: `LIVE_STATUSES` plus show; U: show; V: show), and O15-CA1 checks the set ids dropped and a planted id kept. Its key-absent item runs only where the key is absent.
- EVU-CA1's whole-line show match `…: off; scope all` must take the scope from stage A's reading, because the five keys are only reported.

Owners: **partEVU** and **partFW**.

**RD31 — rollback words per key.** Landed in partR's recommendations: rb109 reads E/V/U, the QF pair gets the installed off pair, and pb_para is worded per key. **Contrary:** partEVU's Question proposes `--clear` for the E/V/U repair. RD31 fixes it at **value 0**, which is RD8's repair in REPAIR_RHS's shape. **partDV and partEVU** must drop `--clear`.

**RD32 — the wording step keyed by class. Not landed** (partH leaves it as a Question). `--after-only` re-reads the three texts with FW-G1(a)'s class reader and prints by class:
- fw-wording.sh for the interim sentence, O-9's, absent, FW plain or a UCC form;
- "done" for FW's sentence with an amount, with the round-tripped amount compared to the Regulatory Fee product's price (never printed), else "the price was not compared";
- for a mixed set, capitals and "send the log", with no command.

Owners: **partH** (the owner block) and the classifier's owner (see Conflicts C11). Note: RD28's rows carry no price, so the part must say where the compared price is read, in memory only. partFW's weakened copy "fwrows keeping price" must not forbid that comparison.

**RD33 — win-back at stage A. Contrary or partial in partEVU's WB-N1.**
- The claims window is 60 days. RD33 says the claims half covers at most 45 days (purged by cron_maintenance).
- WB-N1 makes "zero rows" read `unread`. RD33 wants "table absent" and "ledger off" as their own words, never 0.
- The positive control counts existing rows. RD33 wants **one planted WB row and one planted winback row on a throwaway copy**.
- Only `WB_A` goes to the state file. RD33 wants the **counts** written and re-read by `--after-only`.
- The note reads "STOPS AT THE COPY UNTIL PART V IS ON". RD33 wants "stops for good at the copy; Part V sends to services ended 7–10 days earlier".
- Wherever H0c is printed, it must also name Part X's list as the only hold, ask for the uCRM tag check, and ask that N-V1–N-V3 be re-run.
- RVC-16: where sending was read, H0c is printed in the **deploy run's** summary right after a PASSED deploy. partEVU's "AFTER A PASSED --after-only" is contrary.

Owners: **partEVU** (the reading and the note) and **partH** (H0c's text and placement).

**RD34 — O15's ids against the kit plans. Not landed.** Where `ai_plan_exclude_ids` is set, `--after-only` matches its ids against Part Q's kit plans through the installed `split()`, using SA's kit match. A match is a FAIL naming the id, with the remedy (`set_config` clearing the key). Owners: **partFW** (O15-CA1's after-only branch) and **partDV** (the clearing command as a display variable in owner_cmds' form).

**RD35 — a failed 093 must never send the owner to a rollback. Not landed, and contrary in partH and partMG.**
- partH H12 sends the 093 cases to the FAILED line's else branch ("do not roll back on your own unless…").
- partMG routes 093's failures through `bad()`, and partH H3 says "a PARTIAL line is a FAIL".

RD35 requires:
- a separate verdict, **"PASSED — 093 NOT WHOLE"**, used when only 093's checks failed, closing with *DO NOT ROLL BACK FOR THIS … send the log*;
- the owner's steps printed under that verdict;
- no 093 case saying "no AI reply";
- MG-G1's refusal of a partial 093 naming `scripts/repair-093.sh`.

Owners:
- **partMG:** a separate 093 failure counter covering MG-CA1, MG-CA2, R7's 093 clause and LK-CA2's +093 row, and MG-G1's refusal text;
- **partH:** the fourth verdict, its summary and the owner-block gate (`FAIL=0` today);
- **partZ:** Z11 and Z16's verdict order, plus a rule with controls;
- **keepcheck:** whatever reads the verdict.

**RD36 — every printed set_config filtered.** The owner form already carries `sed '/^  AI SETTINGS$/,$d'`. Not landed:
- an explicit keepcheck rule, with a weakened copy, refusing any display variable that names `tools/set_config.php` without the filter;
- SC-CA1's accepted controls judged by their `key = value` line, never printed. The map judges the folder's contents instead.

Owners: **keepcheck109** and **partEVU** (SC-CA1).

**RD37 — the Knowledge Base commands. Partly landed; the map's Questions are answered by RD37.**
- Both the dry run and the write are display variables in owner_cmds' form: `docker exec -u $DB_OWNER … tools/seed_knowledge.php --refresh-seeded --only=… [--dry-run]` plus LOGW.
- They are printed only where DB_OWNER is known, never in the tool's header form, with the sentence "the dry run opens the live store".
- The derivation asserts that `getDataDir` resolves to the plugin's data folder.
- TOTAL_TO_GET_CONNECTED uses the same form.

Owners: **partDV** and **partH**.

**RD38 — O15's ids.** The parameter has landed in derive109.py; the map's driver section still says "nothing is required". Not landed: `--after-only` naming each excluded id, whether it is one of the two confirmed ids, and a pointer to the AI check's plan list. Owner: **partFW** (O15-CA1) or **partH**. keepcheck and partDV must read the ids from `ctx["o15_ids"]`, not type them.

**RD39 — no retired restore printed. Partial.**
- rb109's after-put-back reading must use RD19's classes. The map treats it as an optional plain note.
- partZ and keepcheck must also refuse "QD25" and "INTERIM SENTENCE AFTER THE ROLLBACK" in printed text (S108:9178 holds it today). The map has neither; QD25 is only a Question in partZ.

Owners: **partR**, **partZ** and **keepcheck109**.

**RD40 — the attestation's wording. Contrary in partFW's FW-G1(e).**
- The prompt asks two facts and accepts only `NOTAGGED`. RD40 asks one fact ("Type NOTAGGED if no client in uCRM carries the 'No Auto Reply' tag") and also accepts **LISTED** once every tagged client's numbers are on the list.
- Type-ahead must be **drained** before the question.
- The log must read "attested NOTAGGED at <UTC>" or "declined".

Owner: **partFW**. The partZ Z26 controls and the harness answer must follow.

**RD12(e), RD13, RD15 and RD22 — also contrary to the unnumbered §R.6.5 findings:**
- **RVC-11:** ME-CA2 gains `customer_reminders` (FAIL-only, with a note while its daily 09:00–17:00 run has not come). partME leaves this as a Question. Owner: **partME** (ME2_JOBS, me_ca2, stage R's heading).
- **RVC-14:** HELD must be partA108's list minus RD4's four. partA's "HELD += webhook.php" goes beyond this. QC_MIG_GLOB must be revived in 5.18.107's form; partA leaves the form open.
- **RVC-14:** "the tool is 994d660's bytes" (S108:7707-7709, :7811-7813) is false now that tools/sales_followup.php changes, and no part covers it. Owner: **partNS**, since it is lk-region text.
- **RVC-15:** FW-CA1 must render each printer through the installed code in memory (ConnectionQuote's tail, QuotationService, webhook.php's summary, PluginQuotePdf), with the new sentence present and neither "URA" nor "UCC" in each. The map only asserts the printers from Git. Owner: **partFW**.
- **RVS-11:** fw-wording.sh is printed **without LOGW, in its header form**, alone, beside a sentence saying its log and the AI check's carry the fee's amount. partDV proposes `$(LOGW fw-wording)`, which is contrary. Owners: **partDV** and **partH**.
- **RVS-12:** `--after-only` re-reads FW-G1 (b)–(d) and prints them beside the switch-on. The on pair is printed only where Support Charges reads kept off the forms, and QF-CK3 is named. partH keys only on QF_AO_Q. Owners: **partH** and **partFW**.
- **RVS-13:** H0 and H0b's test number is a staff member's own phone, held only by a staff-only test client whose test service is ended and deleted before the recurring-invoice run. partH's Question cited the opposite §K wording. Owner: **partH**.
- **RVS-15:**
  - RD20's win-back line must use the plain words "after a rollback, the old win-back sends again to customers whose service uCRM shows suspended, whatever the switch says; Part X's list still holds". Owner: **partR**.
  - partZ and keepcheck must refuse "N-QF13 FIRST" (S108:16286), which is missing from both lists.

**Covered in substance.** RD1–RD4, RD5–RD7, RD9–RD11, RD14, RD16–RD21, RD23 and RD24 are covered apart from the conflicts and amendments above. RD8 and RD9 are covered twice (see C1–C3). RD25 (the harness) and RD26 (process) are not derivation parts. The map's harness notes are the only coverage they need: NOTAGGED or LISTED before DEPLOY, and SA's pins.

## 2. Conflicts (two readers editing the same S108 text; owner by docs/77 §QF.15.7)

| # | S108 lines | Readers | Should own |
|---|---|---|---|
| C1 | lk mode :6548-6606, echo :6602-6604 | partNS ($NSE, notes) vs partEVU ($EVU, evuctl/evuread/evux/exn, echo) | **partNS** ("the lk mode's comment is partNS's"); it writes the evu fields and partEVU reads them |
| C2 | NS block :7669-7707; call lines :8612, :7737; LK-G1/LK-B1 comments :7652-7655, :7726-7728 | partNS ("name E, V and U beside QF's two") vs partEVU (its own evu_check and calls) | **partEVU** for every E/V/U text; partNS stays QF-only (RD7) |
| C3 | (derivation asserts only) RD9 | partNS and partEVU both | one part only: **partEVU** |
| C4 | QF_PHP vault list :6404 | partSA (asserts), partEVU (ex, wb), partFW (fw, fx, ox) | one writer, **partFW** (the last to run) with the full list; the others assert it |
| C5 | sx mode :7407-7449 (bounded by `case 'rbn':`) | partSA edits sx; partEVU and partFW insert modes before :7449 | **partSA**; the inserts must run after it (see Order) |
| C6 | QO `/tmp` list :4014; QO_ROWS :4792-4806; qo_run :5448-5451 | partSA (comments naming consumers) vs partFW (`fwrows`) | **partSA** (partSA.py:414-424 made them) |
| C7 | sa_stage call :8634 and inserts after it | partSA (rewrites the line) vs partEVU (`wb_stage`) and partFW (`fw_stage`) | **partSA** owns the line; EVU inserts after it, FW after EVU's line |
| C8 | stage R :15483-15488 and inserts after :15488 | partSA vs partEVU (evu_after, sc_after) and partFW (fw_after, o15_after) | **partSA**; then EVU, then FW |
| C9 | qf_stage comment :8574-8579 (partT E#26 at :8578); stage A comment and heading :13761-13770 | partSA, partMG, partNS, partEVU, partFW | **partSA** (5.18.108 precedent), naming every new check; partT keeps :8578 |
| C10 | state file :13970-13973 | partMG (`MG_G1=` and QF_COPY_UNIX) vs partEVU (`WB_A` and RD33's counts) | **partMG**; partEVU inserts its own printf after it |
| C11 | QF_INTERIM_SHA :8913, RBQW_PHP :8914-8956, rb_qw_interim :8956 | partR (copies FA_RE and FW_RE) vs partFW (strips the amount and compares; Z23-safe; equivalence checked against fw-wording.php) | **partR**; one design, decided before deriving; partFW and RD32 call it |
| C12 | R7 header :12161; db_judge :12175-12186; R7 :14965-14984; RB :15850 | partMG (revival) vs partR (lists :12161 and :12186) | **partMG** owns db_judge, R7 and RB's call; partR re-points only :12161, after partMG, and drops :12186 |
| C13 | LM-RB1 comment :8213-8216 ("(RB108)") | partL vs partR (rename to RB109) | **partL**, including RB109 |
| C14 | lk-key literal :179, inside the 5.18.105 paragraph :164-188 | partA vs partH (H3's second edit) | **partA**; partH drops that edit or anchors on partA's output |
| C15 | folder literals :574 and :592 (in H7, :566-581 and :590-622) | partH rewrites them; partA's folder guard (pA:474-478) refuses first | **partH**; the guard moves to partZ's Z14 |
| C16 | summary comment :16385-16399 | partR rewrites it; partH's owner-block `between` ends on :16385's first line | **partR** owns :16390-16399 only; :16385 stays byte for byte |
| C17 | PUTBACK_HAZARD comment :12427-12436 | partT (E#40 :12428, E#41 :12436) vs partR (:12431-12435) | keep 5.18.108's line split; neither uses lines_between across the block |
| C18 | rb109 QF block :9144-9169 (:9167's "reads NS-G1 … before … DEPLOY") | partR vs partFW (wants EVU-G1 and NOTAGGED named there) | **partR** |

## 3. Order

**Recommended:** partA, partB, partMG, partNS, partSA, **partEVU**, partME, partL, partR, **partFW**, partDV, partT, partH, partZ, then keepcheck109.

The map's proposal is A, B, MG, NS, **EVU, SA**, … . partEVU has to come after partSA because of C5, C7 and C8. Otherwise partSA's sx `lines_between` up to `case 'rbn':` would swallow EVU's modes, and partSA's rewrite of :8634 and :15483-15488 would remove EVU's anchors.

`derive109.py:52` must gain partEVU and partFW.

**Anchor dependencies:**

- **partEVU needs:**
  - partMG's state-file line (:13973);
  - partNS's NS block end `# lk_stage_a SUB` (:7707), which partNS also rewrites under RVC-14;
  - partNS's lk fields (C1);
  - partSA's :8634, :15488 and `case 'rbn':`.
- **partFW needs:**
  - partSA (QO lines, :8634, sacat);
  - partEVU (`sc_after`, `wb_stage`, the vault list);
  - partR's classifier (C11).
- **partR needs** partMG (:12161, RB_LAST's 093 clause) and partL (:8213).
- **partDV** must run after R, EVU and FW: it assigns their display variables and counts the sites.
- **partH needs:**
  - partA's :179 and :554/:564;
  - partMG's MG_SAY set and RD35's verdict;
  - partR's rb_pre109/rb109, its RB_PRE_SAY default, and :16385 left intact;
  - partDV's list;
  - EVU's and FW's codes, WB_A and the attestation.
- **partT** depends on partSA leaving :8578 alone and on partR's line split at :12427-12436.
- **partB** writes `${MIG109_LAST}` into A0's ok line (:12372) before partMG defines it, as in 5.18.107. partZ must assert that the variable is defined.
- **partZ** takes handovers from DV, H, MG (`mg109`, now meaning "revived") and R, plus EVU's and FW's codes. It should also re-run partB's grep sweep and partT's `$EXPECTED_VERSION` claims sweep over the result.
- **keepcheck109** must select FEES_ON and FULL_ON from `h_steps` by name, not by position.

## 4. Wrong claims (checked against the source text)

1. **partNS** puts the QF off pair at "S108:8996-8997". It is at **:8997-8998**; :8996 is owner_cmds' guard.
2. **partNS** puts the QF git-archive repair at "S108:8998-8999" (three places, including RD8's remedy "shape of S108:8998-8999" and its Question). The repairs are at **:9001-9002**; :8998-8999 are QF_FEES_OFF_CMD and QF_FEES_ON_CMD.
3. **partZ Z18**'s "surcharge" line list (:11, :110, :513, :515, :569, :607, :611, :720, :7671, :7697, :9013, :16289-16313, :16391) is wrong:
   - :11, :607, :9013 and :16391 hold no "surcharge" (they are QF-O15 and QD30 lines);
   - the printed MODE_NOTE at **:12993** holds one and is omitted;
   - the true lines are :110, :513, :515, :569, :611, :720, :7671, :7697, :12993, :16289, :16292, :16295, :16308, :16310, :16313;
   - the count, 16 occurrences on 15 lines, is right.
4. **partZ Z13** puts the STAGE_R anchors at "S108:14562, :15494, :15496, :15503, :15506" and the comment above mg_after at ":14561". The calls are at **:14563, :15495, :15497, :15504, :15507** and the comment at **:14562**; the cited lines are each one line early.
5. **partR** puts pb_para's QD25 restore clause at "S108:9233-9234", and its Retires puts pb_para's QF_RESTORE_CMD at ":9234". The restore is at **:9237-9238**, with QF_RESTORE_CMD at :9238. Lines :9233-9234 are the repair branch's "It prints the line" and `esac`.
6. **partZ** says "QF's order refusal still holds at the pin (d8aa5ce tools/set_config.php:159-161)". Lines 159-161 are the FLAGS comment. The refusal code is **:602-611**, with its messages at :606 and :610.
7. **partT** says "E#26 (S108:8578) and E#27 (S108:9872) sit inside" qf_stage's header and QF-G2's lines. **:9872 is inside vn_stage** (which starts at :9812); QF-G2 is :8641-8704. Only E#26 is in qf_stage's comment.
8. **partDV** cites fw-wording.sh as "refuses while deploy runs (:76-77); one argument at most (:62); LOG_DIR /root/dnb-sales (:48)". At HEAD these are **:73, :58 and :43**. partH's ":45" for LOG_DIR is also :43.
9. **The RD5 revival map** puts MigrationRunner's WARNING at "d8aa5ce:194". It is at **:195**; OK/PARTIAL at :252/:254 and the trim at :314 are right.
10. **partEVU** puts QF-G1's copy at ":8584". That line is the comment; the copy is made at **:8585**. Trivial.

## 5. Verified (checked true)

**Source and delta**
- S108 is 16,463 lines with sha256 e0851a10aeb3714d…, the same at 309111b and in the working tree.
- `git diff --name-status --no-renames 3767406 d8aa5ce` gives 17 A and 72 M. The migrations/ delta is A 093 alone.
- The 72 changed files split 19 / 38 / 15 against S108's lists (492 kept at :957-1448, 52 pinned at :1505-1556). The 15 "neither" names and the 19 LEAVES names are exactly as listed; kept = 487.
- PREV_KEPT_N=492 (:1451), PREV_CHANGED_N=41 (:1500), PIN_SHA_N=52 (:1559).
- BASELINE_COMMIT :836, its FULL :837, OUT :845, COPY_MARK :1798. The COPY_MARK prose is at :1794-1797, :13931, :13943 and :13988.

**Migration 093 and QC-RB1**
- 093: sha256 0f5f6675a481bd81…, md5 10e44115ee40fc28…, 8 statements (ALTER at :45, INSERT at :56-60, `'093…', 6`).
- MigrationRunner globs at :180.
- r109_revert.php: sha256 8500fa9af31ec7c3…; 23 of its lines name one of the 17 basenames; no 3767406 file names any of them. QC-RB1 (:15763-15810) holds 11 words, checks "22", and has the control 17.

**A14 and folder literals**
- The A14 loop anchor is at :13289 (count 1). The PREV9/10/11 message anchor occurs 3 times, at :13329, :13330 and :13339.
- Folder literals: :31, :179, :554 (twice), :564, :574, :592, :729, :845 and :3377.

**Counts in S108**
- `new MigrationRunner(`: 5 in S107, 3 in S108.
- "$EXPECTED_VERSION adds no migration" is on the 9 listed lines.
- §QF.16 on 51 lines; 771a3c1 on 77 lines (67 comment, 10 code).
- rb_pre108 on 17 lines, rb108 on 10, RB108 on 59, RB107 on 1.
- "Part V" on 54 lines (59 occurrences); the Regulatory Fee's and Support Charges' names 0 times each.
- 138 header lines over 120 characters (S107: 149).
- The partB grep sweep over 5.18.109's delta gives exactly 39 greps (AiReplyWorker 17, set_config 11, DishNetAiBrain 4, AlertService 3, BrainContext 2, followup_run 2), 28 judged at the pin, 10 at the base, 1 at either.

**partB's RB handover finding**
- RB's handover grep (:15554) reads 771a3c1's signature, while AlertService.php:96 at 3767406 and d8aa5ce carries `, string $key = ''`.
- R6's `$raw`, lineOwner and policyRefused needles read 1 at 3767406 and 2 at d8aa5ce.

**Numstats (3767406 → d8aa5ce)**
- tools/sales_followup.php 8/0, one hunk at @@ -860,6 +860,14, three show lines;
- AiReplyWorker 402/6; DishNetAiBrain 69/11; DishNetTools 47/0; WinBack 88/13; FollowUpPolicy 50/1; followup_run 2/1.

**set_config**
- FLAGS: 68 entries at 3767406, 76 at d8aa5ce.
- At 3767406: QF keys :161/:164; "not one of the settings" :410; `--clear` :418; order refusals :578/:582; saveOverrides :731; `key = value` :749; AI SETTINGS :310.
- At the pin: the eight keys at :178-:199; QF keys :163/:166; order refusals :606/:610; AI SETTINGS :338; saved :820; SC-CA1's messages at :634, :637-640, :645-646, :652 and :663.

**Pin code**
- WinBack: statuses 3 then 5 at 3767406:39-40; the off-path return at d8aa5ce:46-50.
- `LIVE_STATUSES = [1, 3]` at :26.
- QuoteTaxLine::TEXT at base :27 and pin :34 (prefix 2811e092abdf).
- FeeProducts' uganda return line at :65 and :117.
- fw-wording.php: stripping " of UGX <n>" from O-9's sentence gives FW_INTERIM, and from FW_RE's gives FW_PLAIN. FW_INTERIM_SHA equals S108:8913's QF_INTERIM_SHA.

**Rollback and owner_cmds block**
- owner_cmds :8995-9003; 6 call sites; off pair printed at :9050/:9057, :9226 and :16423/:16425; on pair at :16328/:16334.
- The twelve RB_FUNCS_108 are exactly the functions defined between :8896 and :9246.

**partZ and keepcheck**
- HIST=254, HS_MIN=28, 52 CONTROLS.
- Anchors at :1764, :1882, :1886, :16072, :16241, :16255, :16257, :16259, :16272, :16400, :16452, :16456, :16459-16460, :4025-4033, :4465, :4479, :8626, :8457/:8499, :8827 and :7317.
- Z17's and Z14's NONE counts and lines as listed.

**partB, partME, partL, partT anchors**
- partB: :1695, :13385-13386, :15525-15526, :1565-1583, :12318-12323, :12372, :12591, :14524-14559, :14901-14935.
- partME: head line :8317 (121 characters), MS_PHP :8360-8389, ME_JOBS/ME2_JOBS :8390-8391, me_ca2 :8474, me_ca1 :8496; master.php's customer_reminders is daily 09–17 (:295).
- partL: LM_HUNKS :7874, LM_N=39, LM_LN_N=35, LM_CONTROL_COMMIT :7918, LM-RB1 comment :8213-8216.
- partT: :11322-11323, :11412-11415, :1592-1607, :13079-13086, :15175-15182, :15648, :12545-12575, :12927 ("$BASELINE_VERSION's one Inbox change"), :16124, :15722-15730, :6116-6117, :2401, :12594-12601; PIN_SHA256S :1513/:1519/:1520/:1544 = Handover, prices, shop, webhook.

**Stage A, MG and the DEPLOY prompt**
- lk mode: $X has 15 keys (:6527); $NS is the two QF keys (:6560); the echo is at :6596-6604; $n1 at :6611-6620.
- Modes: mg :6775, na :6803, sa :7344, sx :7407, rbn :7449.
- MG-G1 :8594-8609; trial :8641; mg_after :8521-8573; state file :13970-13973.
- DEPLOY prompt :13957-13960; GO :13926; `--check`'s GO text :16067.

**Driver**
- derive108.py:49 holds 5.18.108's PARTS order.

No phone number, name or amount is quoted above.
