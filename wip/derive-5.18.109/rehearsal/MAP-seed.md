# The 5.18.109 rehearsal: map of the fixtures

This map covers the seeds, the readers and every seeded state in `scripts/harness/deploy-5.18.109/`.

It is carried from `scripts/harness/deploy-5.18.108/` and covers that harness's fixture layer only:
- `rh108-seed.php`, which becomes `rh109-seed.php`;
- `rh108q.py`, which becomes `rh109q.py`;
- one new read-only PHP reader, `rh109-read.php`;
- every fixture or seeded state that `rehearse.sh` builds: the stand-in docker, uCRM, container and web server, the books, the vault, the catalogues, the settings and the tax texts.

The cases that consume each fixture are named, with what each fixture must make them read. The cases' own check lines are the case map's work.

**Abbreviations**

| Short form | Means |
|---|---|
| H108:n | `scripts/harness/deploy-5.18.108/rehearse.sh` (4,853 lines) at HEAD |
| S108:n | `rh108-seed.php` (720 lines) |
| Q108:n | `rh108q.py` (480 lines) |
| B109:n | the interim build, `…/scratchpad/d109/full1.sh` (18,404 lines, sha256 `ca28f68f…6221`) |
| pin | `d8aa5ce` (full form in `wip/derive-5.18.109/partB.py:85`) |
| live, base | `3767406` |
| D81 | root `docs/81-uganda-price-hi-same-day-leads-5-18-109-design.md` |
| H103, H102, H104, H106, H107 | the earlier harnesses in the chain |

Every number below is fictitious unless it is read from Git or from the script:
- the range is `+2567001090NN`;
- the secret mark is `RH109SECRET-`;
- product ids are 1091–1096;
- amounts are UGX 271,828 and 314,159.

No name of a product, plan or person is written here. Where a real name is needed in the sandbox, it is read from the pin's catalogue in Git into a 0600 file, as 108 did with `KITN108` (H108:2783–2787).

---

## 1. The design this implements

**RD25 (D81 §R.6.3), quoted:**

> **The rehearsal** (`scripts/harness/deploy-5.18.109/`) starts from 5.18.108 live as it is: `3767406`, QF off in all four places, K, Q and W.1 on, v10, 092 last, O-9's sentence at a fictitious amount reached the way the owner reached it, no E, V, U or O15 key. It is chained on 5.18.108's rehearsal and recorded in parts if one session cannot hold it (§QF.15.8's R2). It runs: stage A's refusals (a QF switch on, NS-B1, an E, V or U switch on, 094, a partial 093, the attestation declined); V1's automatic rollback with 093 applied; the first deploy; `--after-only`; the same-day steps as printed (fw-wording.sh, KB part 1, O15's ids and a refused "12,x"); H0 and H0b; the switch-on; the full layout off alone; both off; `fw-wording.sh --restore` and apply again; declined rollbacks, then rollbacks from each text state and with an E switch left on; a `--redeploy` with 093 present and whole; the one-block rule over every output. Each run alone; fictitious numbers only.

**Amendments that add fixture needs**

D81 §R.6.5:
- **RD27:** V1 before and after 093's boot; a rollback with 093 absent at its stage A.
- **RD28:** QL-G1's product rows: id, name and the two flags.
- **RD30:** `--after-only` after the same-day steps, after H0/H0b and after the switch-on; a `--redeploy` after RD19's switch-offs with O15's ids kept.
- **RD31:** a put-back by hand with QF and E left on.
- **RD33:** the win-back counts and their controls.
- **RD35:** a PARTIAL 093 after the copy, then its summary, then `scripts/repair-093.sh`, then a PASSED `--after-only`.
- **RD39:** no restore line, ever.
- **RD40:** NOTAGGED or LISTED, with type-ahead drained first.

D81 §R.6.6:
- **The keyed closing line** of PASSED — 093 NOT WHOLE has four keys:
  - not whole established;
  - the ledger did not answer;
  - in the ledger but unread;
  - only not yet applied.
- **The PARTIAL rule:**
  - a FAIL in a first deploy's own run, or where MG-CA1 read 093 not whole;
  - history (a note) under MG-CA1's whole reading, naming another boot where an OK line stands beside it, and a repair by hand where none does;
  - not established in `--after-only`.
- **The repair is named only for its shape:** `mg093_fix`, `objsql=part`.
- **RD19's rollback readings.**

**Derivation hand-offs** (HANDOFF.md:250–253; drafts):
- the measuring run prints one `RH-NOTE PERSONA (for the derivation's record): …` line and one `MEASURE ONLY` line, then `persona109.py <log> <pin in full>`;
- the tree guard counts `tests/fixtures/fw_prompt.php` in;
- NOTAGGED or LISTED is typed before DEPLOY;
- the summary's classes must all occur: WB_A sending/none/unread, FW_OFFFORMS yes/no/unread, owner_cmds unknown, each wording class, and each verdict (PASSED 0, PASSED — 093 NOT WHOLE 0, NOT YET 3, FAILED 1).
- **draft_partSA open question 6:** an archived kit plan gives a capitals note and the deploy proceeds.
- **fix1/fix2:** `objsql=part`, a row after 093 and stray objects first meet a real book in the rehearsal.

---

## 2. Measured findings that bind the fixtures

Each was read for this map from Git or from the files named. None is inferred.

| # | Finding | Evidence | What the fixture layer must do |
|---|---|---|---|
| **FX-1** | **Two checks in 108's harness now fail on any re-run.** Since `246a725` the clone receives `3302c88`'s six wording files (H108:954), but H108:972 (108-infra a) and H108:4500 (108-9e) still compare the clone's copies with `HEAD:`. Four of the six differ between `3302c88` and HEAD: `tax-wording-now.sh`, `tax-wording-restore.sh`, `qf-wording-switch-on.sh` and `qf-wording-restore.sh`. The two `.php` files are the same. | `git diff 3302c88 HEAD` per file; `git show 246a725 -- …/deploy-5.18.108/rehearse.sh` changed only H108:954 and the pre7 check. | The 109 cut of 108's harness makes **three asserted edits**. (1) `H108_DIR` at H108:67 is re-pointed to `../deploy-5.18.108`, as 108's cut re-pointed 107's folder line. (2) H108:972 `show "HEAD:` becomes `show "3302c88:`, asserted once. (3) H108:4500 likewise. Otherwise 108's part re-runs with two inherited FAILs, to be reported and never absorbed. **For the derivation's owner:** 108's harness at HEAD is no longer its record's. |
| **FX-2** | **The attestation drains type-ahead.** `fw_tag` reads up to 999 characters with a 0.2 s timeout from `/dev/tty` before it asks (B109:9527). The DEPLOY prompt reads `/dev/tty` with no drain (B109:15583–15584). `run108` writes its one answer at once (H108:1162–1164); with `--hold`, it writes when a file appears. | B109:9517–9537; H108:1141–1167. | `run109` gains `--answers 'KEY1\|WORD1;KEY2\|WORD2'`. Each WORD is written into the pty only after its KEY, a registered text of the script, has appeared in the run's tee'd stream. `--hold` delays the last answer only. `--typeahead WORD` is written at once, to prove the drain. |
| **FX-3** | **FW-G1 (b)–(c) is NOT ESTABLISHED unless uCRM's products include each kit's product under a catalogue kit match name.** `kitfound` must equal `SA_KITS` (B109:9497–9498). The stand-in's products are 102's `RH102SECRET-` rows (H102:514–522), which match nothing. The fee and the withheld product are matched by `ShopCatalogue::feeNameKeys()` and `::withheldNameKeys()` of the pin's catalogue (B109:7932–7953). | B109:7909–8003 (the fw mode), 9472–9516. | The seed adds kit, fee and withheld product rows to the stand-in's `base.json` (fixture F2). Their names come from `assets/shop/catalogue.json` at the pin, read from Git into a 0600 `FWN109`. |
| **FX-4** | **5.18.108's `set_config` refuses a digit in `ai_fact_kit_taxes` and `ai_fact_prices`.** | `3767406:tools/set_config.php:655`. | The legacy, other and mixed tax classes are fixtures through `PluginConfig::saveOverrides` (F12). The interim and O-9 classes come from the owner's own tools (F11). |
| **FX-5** | **109's partB writes `MEASURED_STATE` (a Name) where 108's 0c reader takes a constant.** The reader uses `v.elts[1].value` (H108:113–131). | `wip/derive-5.18.109/partB.py:85–97`. | 109-0c resolves module-level string Names before it reads the states. It must read `measured=5 expected=-`, as today. |
| **FX-6** | **`fw-wording.sh` keeps a copy that persists and is never overwritten.** A second write refuses while a differing kept copy exists. | `scripts/fw-wording.sh:49`, `:155–160`; `--restore` renames it (`:122–123`). | `snap109` adds `$SALES104/fw-wording-kept.json` (absent at S0) to its paths. `snap108` (H108:1678–1684) lists no file of the sales log folder. |
| **FX-7** | **`repair-093.sh` logs to `/root/dnb-5.18.109` unless `DNB_REPAIR_LOG_DIR` is set.** Its backups `repair-093-before-*.sqlite3` go into the data folder. | `scripts/repair-093.sh:52`, `:75`, `:154`. | `run_line109c` adds `DNB_REPAIR_LOG_DIR="$OUT109"` beside `DNB_SALES_LOG_DIR` (H108:1171–1173). `drest104` replaces the data folder whole (H104's `drest104`), so `reset109` counts the backups first, moves them to the case folder and says so. |
| **FX-8** | **The measured-tree rule counts `tests/fixtures/fw_prompt.php` in.** | `partT.py:614–616`; `tree108e` H108:161 drops all of `tests/`. | `tree109e` keeps exactly that one `tests/` path. Its control: the pin's tree minus `tests/` has exactly one `tests/` line. |
| **FX-9** | **The chain exits with Part QF's switches at `'0'` in k and s** (108-9g's offs; H108:4585–4587). Production never wrote them: the switch-on was suspended (docs/77 §QF.15.9). RD25 says "QF off in all four places". | H108:4581–4587. | 109-pre clears both with 5.18.108's own `set_config --clear`, `connection_quote_full_enabled` first, so that S0 is production's: absent. The `'0'`-present form stays a variant (F5). See open question 1. |
| **FX-10** | **`notification_dedup` is created lazily** (`NotificationService::ensureDedupTable`, pin `lib/NotificationService.php:3264`). WB-N1 reads `absent` as unread (B109:8624–8625). The owner's readings found 0 claims ever with the table read (owner-decisions.md, N-V3). | B109:7849–7905, 8596–8630. | S0 must hold the table with no `WB` key (F14). |
| **FX-11** | **`UcrmCatalogue` writes re-read their gate inside the lock** (`QuoteOrganization::setting`). | pin `lib/UcrmCatalogue.php:359–371`; `rh103-cat.php:11–12`: the sandbox's gate is open through the Uganda profile, quoting organization #1. | The hidden-product and standard records are made through the chain's own `cat103` (H103:265–270) on the INSTALLED root. The answer kind is asserted not to be `gate`. |
| **FX-12** | **The chain's PART 1 (chain2) is still valid.** Since `6cbd536`, no file that harnesses 93–107 read has changed: only 108's and 109's own files and the owner's tools changed, and none of the 93–107 harnesses names them (grep). `snap2` exists (2.2 G, `chain.counts PASS=3551 FAILN=3`, end 14 Dec 05:03Z). | `git diff --name-only 6cbd536 HEAD -- scripts/`; `…/b108rh/snap2`. | Part 1 is reused (§8). |

---

## 3. `rh108-seed.php` becomes `rh109-seed.php`, op by op

The discipline is carried unchanged:
- **Keep first and put back byte for byte.** Plants report `as-planted`, `already` or `moved` (S108:28–35, S108:222–226).
- **The release's own classes where one exists:** `PluginConfig::saveOverrides`, the store's `load()` and `save()`, `ConversationService`, `NotificationService`, `WaSendBudget`, `SqliteStore::appendWithId`. Elsewhere a fixture, and its answer says `"fixture":1`.
- **The server guard** (S108:308–313).
- **Owner only** (S108:326–329).
- **One line of JSON, counts only** (S108:91–96).

| S108 lines | Piece | Decision | Why and how |
|---|---|---|---|
| 100–114 | constants | **change** | `RH109_MARK='RH109SECRET-'`. `RH109_RANGE='2567001090'`. `RH109_F092` is kept. Add `RH109_F093='093_price_hi_lead_ask.sql'` and `RH109_O093` = its five names (`wa_price_hi`, `idx_wph_anchor`, `idx_wph_due`, `idx_wph_conv`, `wph_phone_erase_only`, B109:7134). Add `RH109_SC='rh109_sc109touch'` with no SECRET mark (S108:78–80's reason) and `RH109_TRG='rh109_p093'`. The key lists are in the next row. |
| 102–104 (`RH108_SW`, `_YES`, `_PROSE`) | allowed keys | **change** | Kept: QF's two switches and K, Q and W.1 (RD7 keeps NS-G1 on them). Kept: the three YES settings (QD29 carried). Added: `RH109_EVU` = `existing_customer_enabled`, `winback_ended_enabled`, `customer_standing_enabled`. Added: `RH109_E4` = `existing_customer_scope` (a word of at most 8 letters, or `''`), `existing_customer_reply_hours` and `existing_customer_alert_cooldown_hours` (a number of at most 4 digits, so that `0` and `169` are plantable as generic-writer states), and `existing_customer_reply_text` (prose: an `RH109SECRET-` text of at most 300 bytes, with no escalation word, checked through the given root's `EmailReplyPolicy::scanForEscalation`). Added: `ai_plan_exclude_ids` (`/^[0-9a-z,]{1,40}$/`, so that `12,x` is plantable). The three tax keys are refused here; `taxtext109` writes them. |
| 117–198 (`rh108_bad`, text/token rules) | validation | **change** | It takes the lists above. `rh109_text` also refuses an escalation word for `existing_customer_reply_text`. The ops list adds the new ops (below). |
| 271–281 (`rh108_store`) | the store without a boot | **carry** | `create()` minus the boot. Still needed: 093 must not be applied by accident. |
| 284–302 (`bookdig`, `has`) | digest | **carry** | |
| 340–357 (`$bootSafe`) | no boot by accident | **change** | Today it refuses unless every `.sql` file is ledgered and 092 is at its md5 (S108:353). 109 also refuses when the code root holds `093_price_hi_lead_ask.sql` and the ledger lacks it (a boot would apply it, which MG-CA1 and LK-CA2 count). It refuses when 093 is ledgered at another md5 (a boot would log a 093 WARNING, which MG-CA2 counts), and it treats 092 and 093 alike. Its control is a dedicated case: `setk109` on a 5.18.109 root after `ledger093 absent` must refuse "a boot … would apply 093". |
| 359–405 (`fRead`, `fPut`, `sRaw`, `sPut`, `places`, `common`) | the k/s readers and writers | **carry** | |
| 407–417 (`m092`, `scRows`) | 092 reading | **carry**; **add** `m093` | `m093` gives: ledger rows; checksum (first 16); `_schema_checks` row found/expected or missing; objects n/5; the column `lead_ask_at` 0 or 1; the last ledger row; rows after 093. These mirror mg093's fields (B109:7122–7161). The shape comparison (`objsql`) is the reader's, in Q109 (§4). |
| 419–457 (`bookKeep`, `bookBack`) | the book kept and put back by SQLite's backup | **carry** | Every new book op uses them. |
| 468–488, 489–500 | `store_keys108`, `_undo` | **carry, renamed** `store_keys109`, `_undo` | The s place alone, for EVU-G1/EVU-B1 in s (an integer `1`) and the off-present `0` case. |
| 501–522, 523–543 | `setk108`, `_undo` | **carry, renamed** `setk109`, `_undo` | k and s together through `saveOverrides`: the generic writer that RD8's refusal names, and the only writer of the eight keys on 5.18.108 (D81 RD8: 5.18.108's `set_config` refuses them, measured). |
| 544–575 | `ledger092`, `_undo` | **carry** | 109's MG-G1 still requires 092 whole with nothing else unexpected (RD5's "anything else"). The `absent`, `noledger` and `someobjects` plants are refused at stage A. |
| 576–637 | `cq_add`, `cq_back` | **carry** (marks re-pointed) | QD29's open YES windows are counted by `rb_pre109` and named by RD20's statement. |
| 638–680 | `whlog_add`, `whlog_back` | **carry** | D1's late records at the hold (108-4b, one release on). |
| 681–709 | `sc_add`, `sc_back` | **carry** (`rh109_sc109touch`) | LK-CA2 accepts exactly `+093:6/6` where MG-G1 read 093 absent (RD5). A stray row at stamp_copy's touch must FAIL it (108-4f, one release on). |
| *new* | **`ledger093 {"what":…}`, `ledger093_undo`** | **new** (fixture; book kept, one transaction, read back by `m093`) | Five values of `what`: <br>• `absent`: 093 removed from whole. The trigger, three indexes and table are dropped; `lead_ask_at` is dropped with the views dance (save every view's SQL, drop the views, `DROP COLUMN`, re-make each view byte for byte, one transaction; `scripts/harness/repair-093/run.sh:203–214`); the `_schema_checks` and ledger rows are deleted. Use: RD27's rollback with 093 absent at its stage A, and the "not yet applied" key. <br>• `row094`: on S0 (093 absent), insert `094_a_later_file.sql` with a 32-hex fictitious checksum after 092. MG-G1's "refuses 094" at a first deploy (RD5). <br>• `rowafter`: on a whole 093, the same row after 093. A redeploy's MG-G1 refuses (not `mg093_fix`: `after=1`). <br>• `cks`: on a whole 093, the ledger checksum rewritten. Recorded once but not at the reviewed md5, so it is UNREPAIRABLE. <br>• `partial`: on a whole 093, `idx_wph_due` and the trigger dropped and the `_schema_checks` row deleted (repair harness `$PARTIAL`, run.sh:200). `objsql=part`, `sc=missing`, so `mg093_fix` is true. Use: a redeploy's MG-G1 refusal naming the repair, and the case where the repair is followed by MG-G1 GO. |
| *new* | **`p093trg`, `p093trg_undo`** | **new** (fixture; the runner's own PARTIAL) | Plants `CREATE TRIGGER rh109_p093 BEFORE INSERT ON _schema_checks WHEN NEW.migration = '093_price_hi_lead_ask.sql' BEGIN SELECT RAISE(ABORT, 'rh109 planted partial'); END`. The message carries no SECRET mark, because the runner writes it into its own PARTIAL line. It is refused unless 093 is absent from the ledger. Measured from the pin's runner (`lib/MigrationRunner.php:220–255`): the abort is not a "safe" error, so the boot logs `PARTIAL: 093_price_hi_lead_ask.sql — 7 ok, 1 skipped: …`, records 093 at the reviewed md5, makes all five objects and the column, and writes no `_schema_checks` row. mg093 then reads `sc=missing objects=5/5 objsql=same col=1`, so `mg093_fix` is true (B109:2055–2061): the repair's one shape. The undo drops only the trigger and asserts the rest of the book unchanged (a digest of every object but that trigger). It must run before `repair-093.sh`: with the trigger in place the repair's INSERT aborts and its transaction rolls back (repair harness S11's shape). |
| *new* | **`mlog_add {"lines":[{"kind":"ok"\|"partial"\|"warning","file":"093"\|"092","ago_s":n}]}`, `mlog_back`**; **`mlog_pad {"bytes":n}`** | **new** (fixture; `migration.log` kept first with its mode) | Lines in the runner's own shape: `'[' . date('Y-m-d H:i:s') . '] ' . msg` (pin `MigrationRunner.php:297–320`). Uses: a PARTIAL beside an OK line (the note naming "another boot that ran 093 whole at the same time"), a PARTIAL as history under a whole 093 (a redeploy's note), and a WARNING for 093. `mlog_pad` brings the file just under `LOG_MAX_BYTES` (262,144), so that the next runner write halves it and drops the PARTIAL line. This is §R.6.6's "before or after halving". The padding lines name no migration. |
| *new* | **`taxtext109 {"what":"legacy"\|"fw"\|"other"\|"mixed"}`, `_undo`** | **new** (fixture through `saveOverrides`; k and s together; kept like `setk`) | The texts come from the given root's own classes and are never typed. <br>• `legacy`: `QuoteTaxLine::LEGACY[0]`, a recorded UCC form. <br>• `fw`: `KitTaxNote::DEFAULT_NOTE` (Part FW's plain sentence). <br>• `other`: an `RH109SECRET-` text with no digit. <br>• `mixed`: one key set to the interim sentence while the other two keep theirs. <br>Read back by Q109 `qw109` in the classes of `rb_qw` (B109:10402–10464). The answer prints classes, never a text. |
| *new* | **`wb_add {"claims":n,"ago_d":d,"ledger":n}`, `wb_back`** | **new** (release writers; book kept) | Claims go through the given root's `NotificationService::dedupMark("WB<id>")`, the guard 3767406's WinBack writes just before a send (`3767406:lib/WinBack.php:50`, `:76`). Ids are fictitious service ids. `ago_d` rewrites `sent_at` after the write. Ledger rows go through `WaSendBudget::recordNotify(…, 'ops_win_back', …)`, which maps the event to kind `winback` (`3767406:lib/WaSendBudget.php:76`). If the ledger is off, the op says `ledger=off` and refuses when nothing was written. Read back by `wb109` in the wb mode's own counters (45 days for claims, 60 for the ledger). |
| *new* | **`wb_drop`, `wb_back`** | **new** (fixture) | `notification_dedup` renamed, book kept. Gives WB_A = unread (B109:8624). |
| *new* | **`nd_make`** | **new** (release writer, once, in 109-pre) | Where `notification_dedup` is absent, it is created through `NotificationService::dedupMark('RH109-nd-0')`, a non-WB key. That is production's reading: the table is there, with 0 claims (FX-10). Kept like the book. |
| *new* | **`kyc_add {"rows":[{"as":"withheld"\|"kit","active":true\|false\|null}]}`, `kyc_back`** | **new** (release writer: `SqliteStore::appendWithId` on `kyc_devices.json`, as `rows_add102` does, H102:285–290) | Hardware-list rows titled with the pin's catalogue name for the withheld product or a kit (from `FWN109`, never typed). `active` null means `is_active` is missing, which api/index.php counts as active (B109:7990–7996). Gives FW-G1 (d): `kyc=n:a1:a2:rows`. |
| *new* | **`fu_add {"threads":n,"ago_h":h}`, `fu_back`** | **new** (release writers: `ConversationService::ensureConversation` and `::storeMessage`, as `cq_add`) | Enquiry threads in 109's range. In each, an inbound row and the assistant's last outbound row carry `QuoteTaxLine::LEGACY[0]`, read from the pin's class. These are the follow-ups FW's strip revives (§FW.5.2 N-FW5): 3767406's scan closes them as escalated on "ucc"; the pin's `FollowUpPolicy::threadText` on Uganda strips the sentence (pin `lib/FollowUpPolicy.php:46–71`). |
| *new* | **`kb_edit {"key":…}`, `kb_back`** | **new** (fixture; book kept) | One `knowledge_items` row is made operator-edited (`updated_by` set to an `RH109SECRET-` label), so that KB part 1's dry run reports it and skips it (`tools/seed_knowledge.php` header). |
| 715–720 | output and exit codes | **carry** | |

Every op keeps `keep` and `tag`. `KEEP109` must read 0 after each case's undo (108's `kept108`, H108:1007).

---

## 4. `rh108q.py` becomes `rh109q.py`; plus `rh109-read.php`

Read-only: `mode=ro`, `query_only`, run with `python3 -I`. One line of key=value words, never a value, name, phone or price (Q108:1–13).

| Q108 lines | Mode | Decision | Why and how |
|---|---|---|---|
| 67–131, 134–148, 151–211 | `verbs108` (static guard) | **change** to `verbs109` | `WRITER` (Q108:144) adds `tools/seed_knowledge\.php` and `scripts/fw-wording\.sh`, the forms of the twenty display variables (B109:10546–10567, 8280). `WORDING` (Q108:147) becomes `scripts/fw-wording\.sh` (printed only). The retired `qf\|tax-wording-*` kinds must now count 0. `PROBE` (Q108:148) adds SC-CA1's throwaway-folder run (`sc_run`, B109:8714–8757: `DN_DATA_DIR` a `/tmp` folder, the values `12,x` and the control), counted apart. Expected: `setrun=0 wording=0 printed-only=<every display variable>`. |
| 214–252 | `ledger`, `ledgerx` | **change** | Add `mig093= cks093= sc093= obj093= col093= after093=` and keep `last=` (Q108:249–251). |
| 255–269 | `log092` | **change** to `logmig` | OK, PARTIAL and WARNING per file for 092 **and 093**, with `okoff`, `paroff`, the trim marker and the owner. MG-CA2's two lines are read per line, as in 108. |
| 272–315 | `sched`, `evstat`, `bookdig` | **carry** | |
| 318–366 | `plans108` | **carry** (renamed) | SA's rule is unchanged (D81 RD11). |
| 369–380 | `planreq108` | **change** to `req109 LOG PATH` | The same reader for any path. `service-plans` as before; `products` (FW adds no request, RD28: the count equals a 5.18.108 run's); `clients/services` (§R.6.2: 5.18.108's win-back asks uCRM daily for status 3, then 5, while 5.18.109's with Part V off asks none; read around master's passes). |
| 383–448 | `blocks108` | **change** to `blocks109` | Kinds added: `fwword` (`bash … scripts/fw-wording.sh`), `kb` (`tools/seed_knowledge.php`), `evurepair` (the pin's `git -C … archive` with `set_config` value 0: already 108's `repair` kind), `o15` (`set_config --key ai_plan_exclude_ids`). `restore` (`qf-wording-restore`) **must read 0** (RD39). `named` (QD24) is kept. |
| *new* | `prods109 JSON FWN` | **new** | The stand-in's products by FW-G1's name rule (the catalogue names in `FWN109`): `fee=n withheld=n:archived kits=found/2 ids=…`. A second reading of the rows the script reads, never the script's. |
| *new* | `ucat109 DB IDS` | **new** | `ucrm_catalogue`: present or absent, records, in force by kind, `hidden=` ids ∩ withheld ids, `std=n:k:f:w` by the fw mode's rule (B109:7973–7984). It must equal the script's `std=` and `kept=`. |
| *new* | `kyc109 DB FWN` | **new** | `kyc=n:a1:a2:rows`, the fw mode's counters (B109:7987–7996). |
| *new* | `wb109 DB` | **new** | `claims=` (45 days), `claimsall=`, `ledgern=` (60 days), `ledgerby=`, `table=present\|absent`. The wb mode's SQL is copied as text and asserted equal to B109:7866–7876. |
| *new* | `kb109 DB` | **new** | `knowledge_items`: rows, rows with `updated_by='seed'`, rows edited, and for each of `TBC_REGULATORY`, `RULE_NEVER_CALCULATE_TAX`, `FEE_REGULATORY` and `TOTAL_TO_GET_CONNECTED`: present, seed or edited, and the sha256-16 of its answer compared with `tools/knowledge_seed.json` at base and at pin (`same-base`, `same-pin`, `other`). |
| *new* | `qw109 KF DB REF` | **new** | The three tax texts in k and s by `rb_qw`'s classes (B109:10386–10464): `absent`, `fw`, `interim` (sha prefix `bd5a8cbf75be`), `legacy`, `fwamt` and `o9` (pattern plus number_format round trip), `other`, `mixed`. `amt=` same/differ, and `ref=eq\|ne` against REF, never printed. The pin's sentences are read from Git (`KitTaxNote`, `QuoteTaxLine`, `ConnectionQuote`), never typed. |
| *new* | `mg093r DB REF017 REF093` | **new** | A Python reading of 093's shape. The reference is built in memory with `executescript` over Git's 017 and 093 bytes. It gives `objsql=none\|same\|part\|differs` and `colsql`, in mg093's words (B109:7153–7160). It cross-checks the script's reading: where the two differ, the case FAILs as "readers disagree", never guesses. |
| 451–476 | `main` | **change** | The new modes. |

**`rh109-read.php` (new; read-only PHP through a given code root, on a backup copy in the harness's own folder, never the live book):**
- `fu ROOT COPY`: the planted threads by the root's `FollowUpPolicy::threadText` plus `EmailReplyPolicy::scanForEscalation`, giving `esc=n due=n`.
- `wbshow ROOT DATA`: `tools/sales_followup.php show`'s E, V and U lines classed.

It is kept apart from the seed so that every seed op still keeps first.

---

## 5. `rehearse.sh`'s fixture pieces, piece by piece

| H108 lines | Piece | Decision | Why and how |
|---|---|---|---|
| 63–70 | the guards | **carry**; H108:67 re-pointed **in the cut only** (FX-1) | |
| 72–86 (0a) | measuring or record run | **change** | `REHEARSE_MEASURE109` takes the interim build (`full1.sh`). |
| 113–176 (0c) | partB and partT read | **change** | FX-5: resolve the Name. FX-8: `tree109e` replaces `tree108e` (H108:161). The record run requires partT's `PERSONA_MEASURED_ON` to be 40-hex; the measuring run requires it and `PERSONA_MEASURED_PHP` empty (both empty today, read with ast). |
| 178–183 (0d) | the helpers beside | **change** | `rh109q.py`, `rh109-seed.php` and `rh109-read.php` must parse, with no `__pycache__`. |
| 184–189 (0e) | the wording scripts committed | **change** | 109's own tools are checked tracked and equal to HEAD: `fee-amount-now.sh`, `fee-amount-restore.sh`, `fee-amount.php`, `fw-wording.sh`, `fw-wording.php`, `repair-093.sh`, `repair-093.php`. The six `3302c88` files stay the cut chain's concern. |
| 773–927 (cut) | the previous rehearsal cut and sourced | **change** | 109 cuts **108's** harness before `echo; echo "== 108-10.` (H108:4600; one occurrence; the last check before it is `"108-9zz …"`, H108:4587). It makes the three asserted edits of FX-1 and sources the result. |
| 928–937 (infra 0) | chain functions needed | **change** | Adds `cat103`, `rows_add102`, `fxs107`, `fxb107`, `u99_set`, `u99_state_102`, `install_commit`, `dsnap104`, `drest104` and `ADMIN102`. |
| 939–975 (infra a) | the script and tools into the clone | **change** | The script copied in. `WD109` = the seven owner tools of 0e, copied from HEAD into `$REPO/scripts/`. Every pin is read from the script (`EXPECTED_PLUGIN_COMMIT`, `BASELINE_COMMIT`, `MIG109_LAST`, `MIG109_LAST_MD5`, `MIG109_SC`, `FW_O15_IDS`, `FWG1E_Q`, `QF_INTERIM_SHA`). |
| 979–983 | folders | **carry**, renamed | `OUT109`, `R109`, `H109`, `KEEP109`. `STATE109` reads `state-5.18.109.env`. |
| 984–988 | pin tree and 092 | **carry** | Adds `pin093_109`, its sha256 and md5 checked against `MIG109_SHA` and `MIG109_LAST_MD5` (B109:997–999). |
| 992–1022 | readers | **carry**, renamed | `ledgerx109` and `logmig109`; new wrappers `prods109`, `ucat109`, `kyc109`, `wb109`, `kb109`, `qw109`, `mg093r109`. |
| 1024–1026 | numbers | **change** | `PR109='+2567001090'`. `RX109` is written like `RX108`. The control `RXC109` is 108's range. |
| 1027–1038 | `seed108`, `sd108`, `seedk108` | **carry**, renamed | They pass `RH109_RANGE`, under the clock, as uid 1000, with the vault copy (S108:37–38). |
| 1039–1096 | ladder and `$X` lists, `digest`, `dgr` | **carry** | The `$X` list is read from 109's script line, so the eight keys enter `SETX109` by themselves. |
| 1141–1186 | `run108`, `run_line108c` | **change** | FX-2 (`--answers`, `--typeahead`). FX-7 (`DNB_REPAIR_LOG_DIR`). Every run's requests log is kept, as now (H108:1159). |
| 1271–1284 | `hold108` | **change** | The hold key is reached only after the attestation's answer, so a DEPLOY-hold action fires after NOTAGGED or LISTED has been typed. |
| 1355–1368 (infra e) | `LEFT108` | **change** | Lists 109's triggers. |
| 1389–1399 | `boot108`, `arm*108` | **carry**, renamed; **add** the new arms | `armp093` (H12), `armo093` (H13), `armnoown109` (H14). |
| 1406–1453 | the H7 and H8 docker hook | **carry**, re-pointed | `.rbfail109` and `.dhfail109`, inserted after `.rbfail108`'s block. 108's hooks are asserted never to fire under 109, as 107's were under 108. |
| 1488–1516 | H9, `.redirect109` (V1) | **carry** | Needed twice: "V1's automatic rollback with 093 applied" and RD27's V1 before 093's boot (§7, F21). |
| 1517–1582 | H10, `.sc109touch` | **carry**, re-pointed | Calls `rh109-seed sc_add`. |
| 1583–1617 | H11, `plans_500_nth` | **carry** (the route is already in the stand-in) | |
| *new* | **H12 `.p093touch`** | **new** | In the same touch branch as H10: `rh109-seed p093trg` (F17). |
| *new* | **H13 `.o093touch[=comment\|shape]`** | **new** | In the same touch branch: the installed `migrations/093_…sql` replaced in place (kept first by `pk109`). `comment` appends one SQL comment line, so the md5 differs and the objects are the same. `shape` makes `idx_wph_due ON wa_price_hi(due_at)`, so `objsql` differs. The first boot then records 093 at another md5 (F18). |
| *new* | **H14 `.noowner109`** | **new** | In the stand-in docker: while armed, `exec ucrm stat -c %u:%g <book>` answers nothing with exit 1, so `DB_OWNER` is empty and `owner_cmds` returns 1 (B109:10546–10547). It is consumed for the whole run, and `LEFT109` lists it. |
| 1618–1673 (infra i) | weakened copies | **carry** | |
| 1674–1721 | `snap108`, `snapeq108`, `reset108` | **change** | Paths add `$SALES104/fw-wording-kept.json` (FX-6) and `$U99/base.json` with the new products and plans. The reset asserts `$PD/migrations/093_price_hi_lead_ask.sql` is **absent** (3767406 has none, and a rollback leaves it: RD20), removes it if present and says so. It counts and moves any `repair-093-before-*` (FX-7). Its `--check` expectations become 109-pre11's GO readings (§6). |
| 1722–1745 (infra j, k) | the range proved free | **carry** | 109's range. 108's is the control. |
| 1746–1754 (infra l) | the pin's 092 | **carry**; **add** 093 | 093's sha256 and md5 equal the script's `MIG109_*`. 093 is the only added migration (Git). |
| 1755–1824 (infra m) | cleanup | **change** | Also removes `.p093touch`, `.o093touch` and `.noowner109`, puts back the installed 093 file where H13 changed it, drops `rh109_p093` if left, and returns the stand-in's state to its base (the real catalogue names in it never outlive a case). |
| 1825–1834 (infra n) | readers' controls | **carry** | Adds each new reader's positive control (§7, F1). |
| 1857–1930 | `qtr`, `kvs`, `ahe`, `lkao`, `lkx`, `migc` | **carry** | `kvs109` reads the eight keys too. |
| 1931–2104 (pre0–pre9) | production's state | **replaced** by 109-pre (§6) | |
| 2105–2232 (pre10) | PERSONA measured | **change** (§7, F25) | |
| 2233–2292 (pre11, pre11e, pre11f) | a GO `--check` on S0 | **change** (§6, 109-pre11) | |
| 2293–2329 (pre12) | the snapshot | **carry** | |
| 2331–2341 | `pk108`, `pb108` | **carry** | |
| 2786–2829 | `PC108`, `KITN108`, `pl3_108`, `loose108` | **carry**, re-pointed | Used for SA's archived kit plan and for O15's kit-plan match (F9). |

---

## 6. S0 for 5.18.109: production now, at fictitious values (109-pre)

109-pre starts at 108-9zz's exit (S1′ of 108, H108:4581–4587):
- 3767406 serving after a `--redeploy`;
- K, Q and W.1 `"1"` in k and s;
- QF `"0"` in k and s;
- the interim sentence in the three tax keys;
- 092 last.

Each step below is one check (or a few). It writes through a release's own writer where one exists, and records its line in the part's result file. **The measuring run stops after step 109-pre10.**

| Step | What it makes | Writer | Assertion, with its control |
|---|---|---|---|
| pre0 | reads the hand-over | none | `live`=P108, version 5.18.108, 092 last (`ledgerx109 last=092`), `mig093=0`, no 093 file on disk. All eight new keys absent in p, d, k and s: `kvs109`, plus `fxs107 k probe` set and put back as the reading's control (H107's 107-3-0 shape). |
| pre0d | `$RECS/dnb-5.18.108` linked to `$OUT108` | link | 109's PREV_STATE and A14 read 5.18.108's records there (108-pre0d's shape, H108:1946–1951). |
| pre0q | QF's two keys made absent | 5.18.108's `set_config --clear`: `connection_quote_full_enabled` first, then `quote_fees_enabled`, each run as the tool's own `--clear` form | `kvs109` reads absent in k and s. FX-9; see open question 1. |
| pre1 | the stand-in uCRM's catalogue (F2, F3) | asserted Python over `$U99/base.json`, pre8's pattern (H108:2056–2081) | Products: fee 1091 (UGX 271,828), withheld 1092 (UGX 61,803), kit-standard 1093, kit-mini 1094, all fictitious prices. Plans at the two ids `FW_O15_IDS` holds (read from the script), named `RH109SECRET-`, periods copied from a base row (102's prices, so no new amount). Every other key and row is unchanged, mode 0600, the replace atomic. `u99_set` follows. |
| pre2 | the catalogue screen's records (F6) | `cat103 "$PD"`, as an admin (`ADMIN102`) | Install product 9105. Two standards, `{"sp":501,"p":9101}`, hw 1093 (the first) and 1094 (the second), each `install:true`. No fee, no withheld product. The withheld product is not hidden. `ucat109`: `std=2:2:0:0`, `hidden 0/1`. This is production's "records carry neither fee; FW step 2 not done" (owner-decisions.md, FW-G1 c). |
| pre3 | the hardware list | none | `kyc109`: no row named like the withheld product (open question 3). |
| pre4 | the tax texts reached as the owner reached O-9 (F11) | `cd $REPO && bash scripts/fee-amount-now.sh`, YES typed through the pty (its header's line with only `git pull origin …` removed, asserted like 108-pre0b's derivation, H108:1957–1965) | Exit 0. Its "saved" line (a registered text read from the tool). `qw109`: `o9` in k and s, one text, `amt=same`, `ref=eq` against the stand-in's fee price (compared, never printed). Its log is in `$SALES104`, mode 0600. **Control:** the same command again gives exit 0 and "nothing to do" (its own text), with nothing written. |
| pre5 | the Knowledge Base as production holds it (F15) | 3767406's own `tools/seed_knowledge.php` (no flag) through the stand-in docker as the book's owner | `kb109`: 34 rows, all `seed`, `FEE_REGULATORY` absent, the three 109 rows at `same-base`. |
| pre6 | win-back as production reads it (F14) | `nd_make` only where `notification_dedup` is absent | `wb109`: `table=present claims=0 claimsall=0 ledgern=0`. |
| pre7 | the revivable follow-ups (F16) | `fu_add {"threads":3,"ago_h":30}`; `followup_enabled` and `followup_auto_send` `1` through 5.18.108's own `set_config` only where the chain differs (production: on) | `rh109-read fu`: base root `esc=3`, pin root `due=3`. |
| pre8 | Part E, V, U and O15 | none | All eight keys still absent (pre0's reading again). |
| pre9 | 109's range | none | Free again after pre's writes (H108:2092–2103's reading). |
| **pre10** | **PERSONA measured** (F25) | | Prints `RH-NOTE PERSONA (for the derivation's record): …` and, in the measuring run, `MEASURE ONLY …`, then stops. |
| pre11 | a 5.18.109 `--check` on S0 | | GO, and it says the "No Auto Reply" question will be asked. MG-G1: 093 absent (first deploy). NS-G1 and EVU-G1 ok. FW-G1 (a): O-9's sentence, one text. FW-G1 (b): 1 present, 0 archived, kept off 0 of 1. FW-G1 (c): `2 — 2 carrying a kit, 0 fee, 0 withheld`. FW-G1 (d): 0. FW_OFFFORMS **no**. WB-N1 **none**. FW-N1 `1:1`, in capitals. SA's archived plans note (108's A and B) is a capitals note, never a refusal (RD11). No `FWN109` name and no `AMOUNTS109` amount appears in its output (§7, F1). |
| pre11e | FW and SA add no request | | `req109` over the `--check`'s record: `products` and `service-plans` asked as often as a 5.18.108 `--check` asks (108-pre11e's shape). |
| pre12 | `snap109` | | `snapeq109` reads `same`. |

---

## 7. The fixtures, numbered

For each fixture: setup, the commands and typed answers, its own assertions and control, the weakened copy where 108's pattern gives one, and the RD25 scenario that consumes it.

**F1 — the sweep files (the control of every "never printed")**
- **Setup:**
  - `FWN109` (0600): the fee, the withheld product and the two kits' first match names, from `git show <pin>:…/assets/shop/catalogue.json`, never typed.
  - `AMOUNTS109` (0600): `271828`, `271,828`, `314159`, `314,159`.
  - `NM109F`: `RH109SECRET-` beside 108's names.
- **Assertions:**
  - (a) Every deploy-run output, log, state file and sheet holds none of FWN109 or AMOUNTS109. QL's 0600 sheets are counted, never printed.
  - (b) **Positive control:** `fee-amount-now.sh`'s and `fw-wording.sh`'s own logs each hold the amount at least once (RVS-11 says their logs carry it) and the fee name at least once.
  - (c) A planted control file holding one name and one amount is found by the same grep, then removed (108-10's shape).
- **Consumer:** every run, and the 109-10 sweeps.

**F2 — products in the stand-in uCRM (FW-G1 b–c, FW-CA1)**
- **Setup:** pre1.
- **Assertions:**
  - `prods109`: `fee=1 withheld=1:0 kits=2/2`.
  - Over HTTP, `products?limit=500` answers 200 with every row.
  - A 5.18.109 `--check` reads `kitfound=2` (it notes FW-G1 (b),(c) as read, not NOT ESTABLISHED).
- **Weakened copy:** the fw mode with `SA_KITS` one more. FW-G1 (b),(c) then read NOT ESTABLISHED on the same state (a reader control, 108-3k-kits' shape, H108:2826–2830).
- **Variants:**
  - **F2a:** 1092 `archived:true`, giving `wh=1:1`.
  - **F2b:** a second row named like the withheld product, 1096, giving `wh=2:0`. With only 1092 hidden, kept off reads 1 of 2, so FW_OFFFORMS is no.
  - **F2c:** the fee's price changed through the stand-in's `price_of {"1091":314159}` toggle (H102:594–606). fw-wording then refreshes (RD32: "run it again"); `--after-only` reads `ref=ne` and the text "the price was not compared" or "run it again".
- **Consumer:** pre11; D1; RVS-12's switch-on; RD32.

**F3 — O15's plans (O15-CA1, RD34, RD38)**
- **Setup:** pre1's two rows at the `FW_O15_IDS` ids.
- **Commands:**
  - `O15_SET_CMD` as printed (its six-space line; `run_line109c ""`), giving `  ai_plan_exclude_ids = <ids>`.
  - **The refused `12,x`:** the same printed line with only the value replaced, asserted once. It exits 1 with the pin's text `is not a list of uCRM plan ids` (registered from the pin's `set_config`), and k and s are unchanged by digest.
- **Assertions:** `kvs109` `"<ids>"` in k and s. Then `--after-only` runs O15-CA1 with the ids dropped and named as the two confirmed.
- **Variant F3a (unusable stored):** `setk109 {"ai_plan_exclude_ids":"12,x"}`, the generic writer's state. Stage A reports it unusable (`exn=?…`), and `--after-only` reads `key=unusable`.
- **Consumer:** same-day steps; RD30's `--redeploy` with O15's ids kept.

**F4 — E, V and U switches on (EVU-G1 at stage A, EVU-B1 at the hold; RD8, RVC-4)**
- **Setup**, one plant per case, each put back:
  - p: `fxs107 p … '{"existing_customer_enabled":"1"}'`;
  - d: `fxs107 d … '{"winback_ended_enabled":"true"}'`;
  - k alone: `fxs107 k … '{"customer_standing_enabled":"yes"}'`;
  - s alone: `seedk109 store_keys109 … '"keys":{"existing_customer_enabled":1}'`;
  - k and s: `setk109` with all three `"1"`.
- **Assertions:**
  - NO-GO (EVU-G1) naming key and place, never a value, nothing changed (`data94` the same).
  - The repair is printed only for k and s (`EC/WB/CS_REPAIR_CMD`, each alone, with prose between).
  - For p and d, the capitals caveat and no command.
  - LK-G1 holds the settings as notes.
- **F4b:** off values present (`'0'`, `'false'`, `''`, `0`) give GO.
- **F4c, at the DEPLOY hold:** the same plants by `hold109` after NOTAGGED is typed give EVU-B1's NO-GO.
- **Weakened copies:** EVU-G1 with each place in turn left out of its set; each reads GO over its plant. EVU-G1's controls counting `'1'` as off give NOT ESTABLISHED on S0 (108-3g's shape).
- **Consumer:** "an E, V or U switch on".

**F5 — Part QF's switches on (NS-G1, NS-B1, carried)**
- **Setup:** 108-3a…3e's plants (H108:2673–2733), re-pointed, on S0 with the keys absent.
- **F5a:** `'0'` present (the chain's form), giving GO (FX-9).
- **Consumer:** "a QF switch on, NS-B1".

**F6 — the catalogue screen's records (FW-G1 b–c, RVS-12)**
- **Setup:** pre2. Then **the owner's steps 2 and 3** for the switch-on:
  - `cat103 "$PD"` replaces each standard (`"replace":<id>`) with hw plus `{"p":1091,"q":1}`;
  - `{"op":"hidden","product":1092,"hidden":true}`.
- **Assertions:** `ucat109` `std=2:2:2:0`, `hidden 1/1`. `--after-only` gives FW_OFFFORMS **yes**, prints the on pair `QF_FEES_ON_CMD` then `QF_FULL_ON_CMD`, each alone, with FW_BCD_SAY and QF-CK3 named.
- **Variants:**
  - **F6a:** a standard carrying 1092, giving no.
  - **F6b:** 1092 shown again (`"hidden":false`), giving no.
  - **F6c (unread):** `u99_set` with `products_500_at` (H103:436–447) at the ordinal of the plugin client's **raw** products read. Measured from a control run's `limits.log`, as 108's H11 measured N (H108:1583–1615). QL-G1's catalogue read passes, `fw-products.json` is not written, and FW-G1 (b),(c) read NOT ESTABLISHED. A deploy from that state writes no ids, so its `--after-only` reads `src=none`, giving FW_OFFFORMS **unread**.
- **Consumer:** "the switch-on"; the summary's FW_OFFFORMS yes, no and unread.

**F7 — the hardware list (FW-G1 d)**
- **Setup:**
  - `kyc_add` with `{"as":"withheld","active":null}` gives `kyc=1:0:1:n`, so FW_OFFFORMS is no.
  - With `active:false` it gives `1:0:0:n` (yes, if the rest hold).
- **Consumer:** FW-G1 (d) and RVS-12.

**F8 — Part E's four settings, reported and never judged (RD8, RD30)**
- **Setup:** `setk109` with `existing_customer_scope:"sales"`, `existing_customer_reply_hours:"24"`, `existing_customer_alert_cooldown_hours:"6"` and `existing_customer_reply_text:"RH109SECRET-…"`.
- **Assertions:** GO. EVU-N1 reports them by key and place. After the copy, LK-CA1 reads stage A's values the same.
- **F8a, the hold variant:** one of them changed at the DEPLOY hold, after LK-B1's baseline, gives LK-CA1 FAIL, so the verdict is **FAILED, exit 1**. This is the summary's FAILED class.

**F9 — kit plans (draft_partSA question 6; RD34)**
- **Setup:** `pl3_109 kit`, H108:2788–2805 one release on: a plan row named as the standard kit's plan, archived `true`.
- **Assertions:** SA-G1 gives a **capitals note and the deploy proceeds** (GO; RD11).
- **F9a:** the same row not archived, at a fictitious id 1095. Then `O15_SET_CMD` with only the value replaced by `1095`. `--after-only` gives O15-CA1 FAIL naming the id, with `O15_CLEAR_CMD` printed once, alone between blank lines. That command run as printed makes the key absent.

**F10 — the attestation (FW-G1 e; RD12 e, RD40)**
- **Commands:** `run109 --answers "<FWG1E_Q's text>|NOTAGGED;<Type DEPLOY's text>|DEPLOY"`. Both keys are registered texts read from the script (B109:9421, 15583).
- **Variants:**
  - `LISTED`;
  - a decline (`maybe`, or an empty line);
  - `--typeahead NOTAGGED` with **no** answer after the question.
- **Assertions:**
  - The ok line is "attested NOTAGGED at <UTC>". `FW_TAG=NOTAGGED@…` is in the state file.
  - A decline is NO-GO (FW-G1 e), with nothing changed (`data94` and the tree the same) and "declined" logged.
  - Type-ahead alone reads **declined**: it was drained.
  - `--check` and `--check --redeploy` print that it will be asked, and ask nothing.
- **Weakened copy:** the drain loop removed. The type-ahead case then reads attested NOTAGGED, so it is caught.

**F11 — the tax texts through the owner's tools (RD12 a, RD19, RD32)**
- **o9:** pre4.
- **interim:** `cd $REPO && bash scripts/fee-amount-restore.sh` on 5.18.108, RESTORE typed (its header form).
- **fwamt:** `FW_WORDING_CMD` as printed, `cd $REPO && git pull origin $BRANCH && bash scripts/fw-wording.sh`. It is run **without** its `git pull` (108-9e's rule, H108:4484–4486; the removal asserted once). YES is typed; the kept copy holds O-9's values.
- **`--restore`, then apply again:**
  - `bash scripts/fw-wording.sh --restore` with RESTORE gives o9 back, and the kept copy renamed.
  - The write again with YES gives fwamt.
  - Then `fw-wording.sh` with F2c's price gives a refresh: the kept copy stays (fw-wording.sh:158).
- **absent:** 5.18.109's `set_config --clear` on the three keys.
- **Controls:**
  - `qw109` after each.
  - On 5.18.109, `fee-amount-now.sh` refuses with RETIRED and changes nothing (its gate, `fee-amount-now.sh:52–57`).
  - On 5.18.108, `fw-wording.sh` refuses its write (fw-wording.sh:128).

**F12 — the tax texts as fixtures (classes no tool writes)**
- `taxtext109` with `legacy`, `fw`, `other` and `mixed`.
- **Consumer:**
  - stage A's FW-G1 (a), all eight classes;
  - `--after-only`'s RD32 keying, per class;
  - "rollbacks from each text state", whose `rb_pre109` reads each class and prints no restore line (RD39);
  - the summary's "each wording class".

**F13 — the follow-up switches (FW-N1)**
- `1:1` at S0. `1:0` and `0:*` through 5.18.108's own `set_config` (`followup_auto_send 0`, `followup_enabled 0`), each put back.

**F14 — win-back (WB-N1; RD13, RD33)**
- **none:** S0.
- **sending:**
  - `wb_add {"claims":1,"ago_d":10,"ledger":0}`, where claims count;
  - a second variant, ledger only;
  - `claims` with `ago_d:50`, which does not count (the 45-day window).
- **unread:** `wb_drop`.
- **Assertions:**
  - `sending` puts H0c right after a PASSED deploy, in the deploy run's summary (RVC-16).
  - `none` puts it last.
  - `unread` prints NOT ESTABLISHED and names N-V3.
  - `WB_A`, `WB_CLAIMS` and `WB_LEDGER` are in the state file; `--after-only` reads them back (`wb_rec`).
- **Requests:** `req109 … clients/services` around master's passes: before the copy, 5.18.108's customer_reminders asks for status 3, then 5 (the stand-in answers 404, which reads as empty); after the copy, with V off, none.
- **Weakened copy:** the wb mode's 45 days read as 60. The 50-day claim then counts, so it is caught.

**F15 — the Knowledge Base (RD22, RD37)**
- **Setup:** pre5, then `kb_edit {"key":"TBC_REGULATORY"}` as a variant.
- **Commands** (each printed line run as printed):
  - `KB1_DRY_CMD` reports `FEE_REGULATORY` as 1 to be added and the two rows to be corrected. `kb109` shows the book unchanged.
  - `KB1_CMD`: the three rows at `same-pin`.
  - At the switch-on, `KB2_DRY_CMD`, then `KB2_CMD`: `TOTAL_TO_GET_CONNECTED` at `same-pin`.
  - With `kb_edit`, the edited row is reported, skipped and unchanged.
- **Assertion:** the tool wrote `$DATA`'s book. Its `getDataDir` resolves to the sibling `.<plugin>-data`, the same folder as `PDD104_IN` (`lib/bootstrap_data.php:26–56`).

**F16 — the revived follow-ups (RD14)**
- **Setup:** pre7.
- **Assertions:**
  - Stage A's note names "about 300".
  - After the copy, `rh109-read fu` gives the pin `due=3`, base `esc=3`.
  - Master's pass after the copy is read for its Evolution calls (108-10a's reading, carried). See open question 4.

**F17 — 093 PARTIAL by the runner itself (RD35 and §R.6.6, the main chain)**
- **Setup:** S0. `armp093` is armed, then D1. H12 fires at stamp_copy's touch, and V1's first request boots the store.
- **Assertions:**
  - `logmig`: `partial093=1 ok093=0`.
  - `mg093r`: `sc=missing objects=5/5 objsql=same col=1`.
  - The verdict is **PASSED — 093 NOT WHOLE, exit 0**, with the closing line keyed to "a rollback cannot repair it and would block every redeploy until its repair".
  - The repair is named (`mg093_fix`). The owner's steps are printed.
- **Then:**
  - `p093trg_undo` (the trigger is dropped and nothing else).
  - `bash scripts/repair-093.sh --status` reads REPAIRABLE.
  - `bash scripts/repair-093.sh`, REPAIR typed, reads WHOLE: its backup is in the data folder and its log is in `$OUT109`.
  - `--after-only` reads PASSED. MG-CA1 reads whole. MG-CA2's PARTIAL line is now a note naming a repair by hand, since no OK line stands beside it.
- **F17a:** after F17, `mlog_pad` and a boot (`boot109`) halve the log. The PARTIAL line is dropped, and `--after-only` still reads PASSED with its "no OK line" note.
- **F17b:** without `p093trg_undo`, the repair's transaction rolls back and the book is unchanged (repair harness S11's shape).
- **Weakened copy:** the MG-CA2 branch with the first-deploy key removed. The run then reads PASSED with no 093 failure, so it is caught.
- **Note:** check whether LK-CA2 counts as a 093 failure (no `+093` row) or a FAIL. The case must read it from the script (open question 5).

**F18 — 093 from other bytes at the copy**
- **Setup:** H13 at the copy: `comment` or `shape`.
- **Assertions:**
  - MG-CA1 reads not whole and other. **No tool is named** (UNREPAIRABLE). The verdict is NOT WHOLE.
  - On the next `--redeploy`, after the right bytes are copied back, `logmig` reads `warning093>=1`, and MG-CA2's WARNING branch fires.
  - The undo puts the file back (`pb109`). The ledger stays: that is the state under test.

**F19 — 093 plants on books (MG-G1, RD5)**
- **On S0:**
  - `ledger093 row094` gives NO-GO (094), nothing changed.
  - `p093trg` with no boot, then `ledger093` is not applicable.
- **On S1 (093 whole):**
  - `ledger093 rowafter`, `cks` and `partial` each give MG-G1 NO-GO on `--redeploy`.
  - `partial`'s refusal **names the repair**. The other two name none.
  - Each is put back by `ledger093_undo`, and the book digest reads as before.
- **A `--redeploy` with 093 whole:** GO, MG-G1 present and whole, R7 `same`.
- **Consumer:** "094, a partial 093"; "a `--redeploy` with 093 present and whole".

**F20 — the keyed closing line's three other keys**
- **(b) the ledger did not answer:** a `hold109` action at MG-CA1's wait line (a registered text) starts a lock-holder. It holds `BEGIN EXCLUSIVE` on the live book as uid 1000 for 70 s, with the repair harness's `hold()` shape (`scripts/harness/repair-093/run.sh:274–279`). The keyed line reads "whether a boot has applied 093 is not established".
- **(c) in the ledger but unread:** at the same line, the installed `migrations/017_…sql` is made unreadable to the copy (mode 000, kept by `pk109`), so mg093 answers `?nofile`. The line reads "whether it is whole is not established". The file is put back after.
- **(d) not yet applied:** at the same line, `ledger093 absent` (the ledger is read and 093 is absent through the wait). The line reads "the runner applies it at the next boot". Then `boot109` re-applies 093, and the next `--after-only` reads whole.

**F21 — V1 and 093 (RD27)**
- **V1 after 093's boot** (RD25's case): `arm109` (H9). The redirect comes on V1's GET, after the boot that applied 093.
  - Assertions: the automatic rollback leaves 3767406 serving, with 093's table, column, row and file staying (RD20). No restore line is printed. `logmig ok093=1`.
- **V1 before 093's boot:** `arm109` together with a stand-in web hook that answers the first sign-in request with the redirect **before** the plugin boots. This is H9's `$spend` placed ahead of `public.php`'s bootstrap: an asserted insertion before H9's line (H108:1500–1508 shape).
  - Assertions: the rollback's stage A reads 092 last and 093 absent; RB's ledger rule is "either"; 3767406's runner applies 093 at its next boot. That boot is `boot109`; read it after.
- **A rollback with 093 absent at its stage A:** on S1, `ledger093 absent`, then `--rollback` with ROLLBACK typed.

**F22 — an E switch left on through a rollback (RD31)**
- **Setup:** `EC_ON_CMD` as printed (H0), then `--rollback` typed (and RD25's QF-left-on variant: the on pair as printed).
- **Assertions:**
  - `rb109` prints capitals plus `EC_REPAIR_CMD` alone.
  - Run as printed, it gives `  existing_customer_enabled = 0` (the pin's `set_config` from Git, in the container's mktemp folder, removed after: `docker.log` reads the `rm`).
  - For QF, 5.18.108's own off pair, `connection_quote_full_enabled` first, in true words.
- **A put-back by hand with QF and E left on:** `pb_para` printing per key (RD31).

**F23 — owner_cmds unknown**
- **Setup:** H14 armed for one `--after-only`.
- **Assertions:** none of the twenty display variables is printed, the summary says the owner is not known, and the verdict is read from the script.

**F24 — the one-block rule and the static guard**
- `blocks109` over every kept output: `mixed=0 adjacent=0 named=0 restore=0` (RD39).
- `verbs109` on the script: `setrun=0 wording=0`, every display variable printed-only.

**F25 — PERSONA (RD16; the measuring run)**
- **State:** 109-pre10-0 reads:
  - K, Q and W.1 `"1"` in k and s;
  - `qw109 o9`, one text;
  - `ai_hardware_expert` on;
  - the `RH107SECRET-` settings text;
  - the eight keys absent;
  - 3767406 serving.
- **Run:** `PERSONA_PHP` and `persona_state` are cut from the build (B109:2541–2601, the boundaries registered), and run through the stand-in docker as the book's owner. The roots are made by `CHK_PARTS` (B109:14228–14232): BASE (3767406) and PIN, with `$PLUGIN/$FW_PROMPT`.
- **Comparisons and their expected readings:**
  - (a) BASE vs PIN with FIXTURE: `cases=12 same=12 differs=- control=same base-ignores=no`.
  - (a′) BASE vs the pin's whole tree with FIXTURE: the same.
  - (b) BASE vs installed 3767406, no FIXTURE: the same (RB).
  - (n) BASE whose brain appends a line: all 12 differ.
  - **(n2) new:** a copy of the fixture with replacement 1's old text changed reads `?repl:<case>:0`. This proves RD16's zero-count refusal fires, not passes.
- **Output:**
  - One line, `RH-NOTE PERSONA (for the derivation's record): PERSONA_SIGNATURE="…" PERSONA_RB_SIGNATURE="…" PERSONA_MEASURED_ON="<pin in full>" PERSONA_MEASURED_PHP="8.3.x — <reason>"` (108's form, H108:2219).
  - Then, in the measuring run alone, `MEASURE ONLY — not a record of 5.18.109's rehearsal`, and exit.
- **Then (the derivation's):** `python3 -I wip/derive-5.18.109/persona109.py <log> <pin in full> --dry-run`, then the run without `--dry-run`, derive, commit.
- **Record run:** it compares the committed script's two signatures and partT's record (H108:2200–2216's shape).

**F26 — the copy did not complete; the rollback record read wrong once (carried)**
- H8 `.dhfail109` and H7 `.rbfail109`, one release on (108-5h, 8n′, 8o).

**F27 — NS-B1 and EVU-B1 at the DEPLOY hold; late webhook records; YES windows (carried)**
- `whlog_add` at the hold (108-4b), `cq_add` before `rb_pre109` (108-8h) and `sc_add` by H10 (108-4f), re-pointed.

---

## 8. Run order, resuming after a restart, and the record in parts

**The run order.** States: S0 (snap109), then S1 (D1 PASSED), then S2 (same-day steps), then S3 (H0 and H0b), then S4 (the owner's steps 2–3 and the switch-on), then the rollbacks, then S5 (a `--redeploy` with 093 whole), then 109-10. Every case from S0 calls `reset109` first.

1. **109-0, 109-infra:** the guards, the cut of 108's harness (FX-1's three edits), the hooks H7–H14, the readers' controls (F1). Then source the cut.
2. **109-pre:** pre0–pre12 (§6), giving S0. The measuring run stops at pre10 (F25).
3. **From S0, each reset to S0:**
   - stage A's refusals: F5, F4, F4c (the hold), F19 on S0 (094), F10 (decline and type-ahead), F9 (SA's capitals note gives GO);
   - FW-G1's classes: F6c and F7;
   - WB: F14's three classes;
   - the copy did not complete (F26);
   - V1 before and after 093's boot (F21);
   - FAILED (F8a);
   - **F17, the PARTIAL chain, through the repair and `--after-only` PASSED.**
4. **D1:** S0, then a deploy with NOTAGGED typed and `whlog` at the hold. PASSED, exit 0, WB_A none. Then master's pass and `--after-only` PASSED. This is S1 (snapshot).
5. **From S1:**
   - the same-day steps as printed: F11's fw-wording write; KB part 1 (F15); O15 (F3) and the refused `12,x`;
   - `--after-only` PASSED. This is S2.
   - F20 (b)–(d), each from S1.
6. **From S2:** H0 and H0b (`EC_ON_CMD`, `CS_ON_CMD`, each as printed), then `--after-only` PASSED with EVU-ON. This is S3.
7. **From S3:**
   - F6's owner steps 2 and 3;
   - `--after-only`: FW_OFFFORMS yes and the on pair printed;
   - the switch-on as printed, `QF_FEES_ON_CMD` then `QF_FULL_ON_CMD`;
   - KB part 2;
   - `--after-only` PASSED. This is S4.
   - Then `connection_quote_full_enabled` off alone, `--after-only`; both off, `--after-only`;
   - F11's `--restore` and apply again.
8. **Rollbacks:**
   - declined rollbacks: on, half on, off, a place unread, an E switch on, and RD19's `--check --redeploy` reading;
   - typed rollbacks from each text state (F11, F12), with nothing restored and no restore line;
   - F22, and F21's rollback with 093 absent;
   - after each, a `--check --redeploy` and a `--redeploy`.
9. **From S2, after RD19's offs with O15's ids kept:** a `--redeploy` with 093 whole (F19), giving S5. F19's S1 plants run here too.
10. **109-10:** the sweeps over every record (F1, F24), `LEFT109` none, `KEEP109` and `STK109` 0, 108's and 109's hooks' counters, and the range again.

**Resuming after a restart.** It follows 108's development tools (`wip/rehearsal-5.18.108/dev/devsnap108.sh`, `devres108.sh`, `seq108.sh`, `record108.sh`), one release on:
- **The unit of work is a step.** Each step runs from a snapshot that `devres109` restores: the shell's variables, functions, traps and options, the sandbox, the clock file and the four stand-in servers. Each step ends by writing the next snapshot with `devsnap109`.
- **Step boundaries:** after 109-pre (S0), after each of the rows of item 3 in groups of about 45 minutes, and after S1, S2, S3, S4 and S5.
- Each step's start, end and RESULT line (`PASS`, `FAIL`, its own count) go to `…/scratchpad/b109rh/seq109.status`, and its full output to `b109rh/part-<n>-<step>.log`.
- **After a restart,** `seq109` reads the status file and finds the last step whose end line and snapshot sha256 manifest are both present. It restores that snapshot and re-runs the interrupted step **whole**. The interrupted attempt is kept, marked "attempt n, interrupted at <UTC>", and never counted.
- No step is resumed in the middle: a case is never re-run on a half-built state.
- The scratchpad survived the earlier restarts (`b108rh/snap2`, 14 Dec, is still there). Each snapshot also carries a sha256 manifest, so a cleared or partial snapshot is refused, never used.
- **Everything runs alone:** nothing beside it, and certainly no release suite pass, which from 27 Dec 21:00 UTC must run alone. `seq109` waits for quiet as `record108.sh` does.

**The record in parts.** This extends R2 (docs/77 §QF.15.8; `wip/rehearsal-5.18.108/design.md` §E). Each part is declared before it starts, and its result is recorded whatever it is.
- **Part 1, chain2:** 5.18.107's whole chain, from scratch, on `6cbd536`. Reused: FX-12 shows that no file it reads has changed.
- **Part 2:** 5.18.108's own sections, 108-pre to 108-9zz, from `snap2`, on the current 108 harness with FX-1's edits, giving `snap3`. The expectation is 108's own: 522 passed, 0 failed, beside the chain's three inherited FAILs. Without FX-1's edits there would be two more.
- **Part 3:** 109-0, 109-infra and 109-pre from `snap3`, giving S0. The measuring run is a separate run from `snap3` before it and is never a record.
- **Parts 4 to n:** one per step above, each from the previous part's snapshot.
- **The last part:** 109-10's sweeps, over every part's records, which all sit in the last sandbox.
- **What the parts cannot show** that one run would: one process across a boundary. Every case's own state is built after a boundary, as in R2.

---

## 9. Open questions

1. **FX-9:** are Part QF's two keys absent in production, or `'0'`? Nothing records it; RD25 says only "off". S0 makes them absent, and F5a keeps `'0'` as a variant.
2. **F2's fee price:** fee-amount reads the price as `int` or `float`, and the stand-in serves it as given. 271828 is whole. A non-whole price, which fee-amount refuses, is not part of RD25.
3. **F7:** is any hardware-list row named like the withheld product in production? It is unrecorded, so S0 has none.
4. **F16:** should master's pass after the copy act on the revived threads? It would send through the Evolution stand-in outside any run, which 108-10a counts.
5. **F17:** with no `_schema_checks` row for 093, does LK-CA2 count as a 093 failure (`bad093`, so NOT WHOLE) or as a FAIL (so FAILED)? Only the script's text can say; the expected verdict must be read from it before the case is written.
6. **FX-1:** should 108's harness itself be corrected at HEAD (`3302c88:` at H108:972 and H108:4500), or should only 109's cut re-point it? Either way, 108's record at HEAD no longer equals the harness of its trial r3.
