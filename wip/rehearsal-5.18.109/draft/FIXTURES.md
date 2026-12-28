# The 5.18.109 rehearsal's fixtures — what builds each, where it starts, what reads it, and what rehearse.sh calls

Drafts in this folder (none run; syntax checks only: `php -l`, `python3 -m py_compile` into a scratch folder):

- `rh109-seed.php` — the plants and their undos (MAP-seed §3), rh108-seed.php carried op by op.
- `rh109q.py` — the Python readers (MAP-seed §4), rh108q.py carried mode by mode, plus the new readers.
- `rh109-read.php` — the read-only PHP readers (MAP-seed §4) and H12's proof.

Abbreviations as MAP-seed.md: B109 = the interim build `…/scratchpad/d109/full1.sh` (sha256 `ca28f68f…6221`), H108 =
`scripts/harness/deploy-5.18.108/rehearse.sh`, pin = `d8aa5ce`, base = `3767406`. The wrapper names below are the ones the
rehearse.sh draft beside this folder already uses (`work/partD.sh`: `seed109`, `seedk109`, `sd109`, `read109`, `q109`,
`rq109`, `pinroot109`, `pin093_109`, `KEEP109`, `H109`, `kept109`; `rehearse.sh`: `BASE109` = `$H109/base109/$P`, a 3767406
tree). Where this file names a wrapper rehearse.sh does not have yet, it says so ("to add").

**Round 2.** This revision applies the round-2 decisions (F16 with the switches ON at S0, the keep discipline, `mlog_pad`
measured at padding time, the never-boot-by-accident control case, CH-4's four checkout lines, the seed's names in the
skeleton) and every finding of round 1's check (§7, last table, says how each was taken).

Fictitious data only: numbers `+2567001090NN`, the mark `RH109SECRET-`, product ids 1091–1096, amounts UGX 271,828,
314,159 and 61,803. No product, plan or person is named in any draft: the catalogue's names are read from the pin tree
in memory.

---

## 1. How rehearse.sh runs the three files

| File | Run as | Environment | Wrapper |
|---|---|---|---|
| `rh109-seed.php ROOT DATA OPS` | uid 1000 (`setpriv`), cwd `$H109/v` | `DN_VAULT_FILE` (the sandbox copy, as `seed108`), `RH109_RANGE=2567001090`, the clock (`LD_PRELOAD`, `RH104_CLOCK_FILE`); `RH109_PIN_ROOT` optional — unset, the seed reads `$H109/pin/dishnet-hybrid-sudan` (the file's own folder + `pin/…`), which `work/partD.sh:127` already unpacks and chowns to 1000 | `seed109 ROOT OPS [DATA]`, `seedk109 ROOT OP TAG [FIELDS]` (as drafted) |
| `rh109-read.php MODE …` | uid 1000, the clock | for `wbshow`: `PATH`, `LD_PRELOAD`, `RH104_CLOCK_FILE` are passed on to the tool | `read109` (as drafted) |
| `rh109q.py MODE …` | root, `python3 -I` | none; `qw109` finds the pin tree beside itself by default | `q109`, `rq109` (as drafted) |

**A copy** (for `rh109-read.php fu`/`wbshow`, and the only place `fu_add` plants) is a folder in `$H109/` holding
`plugin.sqlite3` (a SQLite backup of the live book), `kyc_config.json` and `config.json` copied, and the marker file
`.rh109-copy`; every file owned by uid 1000. `work/partG.sh` pre6b already builds one inline at `$H109/fucopy` — accepted
as drafted (a `cpy109 TAG` helper is optional). Without the marker the reader refuses (exit 2) and `fu_add` refuses
(`fuadd:notcopy`): neither ever touches the live data folder. No master pass, no range sweep and no snapshot reads
`$H109/fucopy`, and the step removes it before it ends.

**Keep discipline (binding).** Every seed op takes `keep` (`$KEEP109`) and `tag`. **After every case's undo, `kept109`
reads 0 — no exception and no "only where the case needs it".** A plant whose state a run consumed (a deploy, a rollback,
a repair, a halving, a boot) is still undone before `reset109`: its answer then says `since=moved`, never a refusal —
except `stray093_undo`/`p093trg_undo`, which drop exactly their one object and assert the rest across the DROP. A
refusal *before* an op keeps anything keeps nothing (the codes below say which); a refusal *after* it leaves the keep,
which that op's own undo clears (`since=already`). The only plants made part of S0 are `nd_make` and `fu_age` at
109-pre, each by `settle109` (its keep taken away after its state is asserted) — never by leaving a keep behind.

**Answers.** One line of JSON (`sd109 JSON KEY` reads a field): `op`, `fixture`, `places`, `kept`, `what`, then the
op's counts. Exit 2: refused before anything was opened. Exit 3: refused after N ops.

**Refusals are matched by their code, never their prose.** The seed writes `refused after N: <Class> <message>` to
stderr with the message lowercased and stripped to `[a-z0-9_ :.()-]`; `seed109` then keeps the first 160 bytes of
`$H109/v/seed.err` with every other byte made `_`, inside `none(…)`. So the prose a case might match is changed twice.
Every refusal a case relies on carries a code in parentheses straight after the op's name, which survives both
strippings and lies inside the 160 bytes: `(bootsafe:apply:<file>)`, `(bootsafe:warn:<file>)`, `(bootsafe:noledger)`,
`(wbadd:ledger:off)`, `(wbadd:ledger:notable)`, `(wbadd:ledger:recorded:<n>:<m>)`, `(fuadd:notcopy)`,
`(fuage:unparsed)`, `(fuage:notug)`, `(fuage:maxage)`, `(fuage:notable)`, `(fuage:notaged:…)`, `(mlogpad:long:<size>)`,
`(mlog:notlines)`, `(ledger093:notwhole)`, `(ledger093:notabsent)`, `(p093:inledger)`, `(settle:for)`,
`(settle:nd)`, `(settle:fuage:…)`, `(keep:kept)`. A case greps `none(` and the code in the wrapper's answer (or in
`$H109/v/seed.err`).

---

## 2. Findings measured while drafting (they bind the fixtures)

| # | Finding | Evidence | What it changes |
|---|---|---|---|
| **FS-1** | **MAP-seed §4's `mg093r` "with executescript" would read every 093 object `differs`.** 093's `CREATE TABLE wa_price_hi` carries `--` comments inside its column list; the runner strips comments before it executes each statement (`MigrationRunner::splitStatements` → `stripComments`), and SQLite stores the executed text in `sqlite_master.sql`. `executescript` passes the comments through. | pin `migrations/093_price_hi_lead_ask.sql` (column notes); pin `lib/MigrationRunner.php:92–163`, `:218`. | `rh109q.py mg093r` ports `stripComments` and `splitStatements` and executes statement by statement, as the script's own `mg093` (B109:7122–7161) and `scripts/repair-093.php`'s `reference()` do. |
| **FS-2** | **The revived thread's inbound row must NOT carry the UCC sentence.** The pin's `ugandaText` strips the fixed sentences from OUTBOUND rows only ("An inbound row stays whole"); an inbound "UCC" escalates under both roots, so the pin would read `due=0`. | pin `lib/FollowUpPolicy.php:101`, `:119`; `lib/EmailReplyPolicy.php:113` (`'ucc'`). | `fu_add`: the customer's question carries no escalation word (checked); the assistant's reply carries `QuoteTaxLine::LEGACY[0]` (checked to escalate under the whole-text scan — the control). MAP-seed §3's "an inbound row and the assistant's last outbound row carry …" is read as "a thread of an inbound row, and the assistant's reply carrying …". |
| **FS-3** | **The four follow-up jobs, measured: on Uganda nothing whose customer last wrote beyond `followup_max_age_hours` is opened, drafted or sent.** `followup_scan` opens a follow-up only where `c.last_customer_at >= now − followup_max_age_hours` (default 336) and `<= now − SCHEDULE[1]` (24 h); `followup_run`'s `due()` on Uganda skips an open row whose own copy of `last_customer_at` is older (`staleBefore`); `followup_send` closes an approved enquiry draft `expired` when its conversation's `last_customer_at` is older, before any send; `followup_close` expires such open rows. `fu_add` writes conversations and messages only, never a `followups` row. 3767406 and the pin are identical here (`git diff` over the scan, the sender, the close and `FollowUpService`: empty; `followup_run` differs in two lines, threadText's fourth argument). | pin `cron/followup_scan.php:61`, `:115`, `:120` (the candidate SQL); `lib/FollowUpService.php:173–196` (`due()`), `:198–203` (`staleBefore`), `:546–558` (`approvedDrafts`); `cron/followup_send.php:48`, `:89`, `:122`, `:208–212`; `cron/followup_close.php:33`. | **Round-2 decision (F16):** S0 runs `followup_enabled` and `followup_auto_send` ON, as production does (RD14). Before 109-pre turns them on, `fu_age` ages out every conversation the chain left inside the window or newer, and every open enquiry follow-up's copy — so on Uganda master's pass has nothing to open, draft or send; `settle109` makes that S0. `fu_add` plants on a copy alone (`fuadd:notcopy` elsewhere), out of the window (`ago_h` ≥ max + 24) for F16's reading and inside it for the window reader's positive control. |
| **FS-4** | **LK-CA2 never counts H12 as a 093 failure or a FAIL.** `lk_rows_judge`: stray shape — 093's self-check adds exactly `093_price_hi_lead_ask.sql:6/6` where MG-G1 read 093 absent → `ok "… but one added …"` (B109:8864); trigger shape — no row is added → `ok "every _schema_checks row unchanged"` (B109:8863). LK-CA2 uses `ok`/`bad` only, never `bad093`. | B109:8847–8870 (`lk_rows_judge`), :8872–8879 (`lk_ca2`), :7655 (`lkrows`' `sc=` form). | F17's verdict is **PASSED — 093 NOT WHOLE, exit 0** (where nothing else fails): its 093 failures are MG-CA1's (`bad093`, B109:9910, `rp=fix`) and MG-CA2's (`bad093`, B109:9960: a first deploy's own run with MG-CA1 not whole). The open question (MAP-seed §9 Q5) is answered: neither. |
| **FS-5** | **The stand-in web boots the store BEFORE the H9 redirect point.** Its public.php: the head, 107's three pre-boot lines (probes and `.noboot107`), then the boot `$store = SqliteStore::create($dataDir);`, then every `$spend` hook, then `$page = $_GET['page'] ?? '';`, before which every release's redirect hook is inserted. | H93:234 (boot), :236 (`$spend`), :275 (`$page`); H107:448–461 (`.noboot107` before the boot); H108:1501 (`.redirect108` before `$page`). | **N17a / F21 "after 093's boot":** `.redirect109` alone — V1's GET boots the installed 5.18.109 store (093 applied), then answers 302. **N17b / F21 "before 093's boot":** `.noboot109` (H1′, before the boot) armed at the DEPLOY hold — V1's GET answers 503 with no boot, so the rollback runs with 093 unapplied; `.redirect109` is never reached (do not arm it; if armed, it is removed unspent and said). V1's failure line therefore reads the 503, not the 302. |
| **FS-6** | **Halving needs a write, and drops only what lies before the cut.** The runner halves `migration.log` only inside `log()`, only when the file is already OVER 262,144 bytes, by keeping `substr(…, 131072)` from the next newline on; a boot that applies nothing and logs no WARNING writes no line. A line that starts before that cut is dropped; one after it survives the first halving. | pin `lib/MigrationRunner.php:294–320`. | `mlog_pad {"over":n}` pads to 262,144 + n bytes **measured on the log's real size at padding time** (refused `mlogpad:long:<size>` where it is that long already) and reports, from the padded bytes, `cut=`, `paroff093=` and the PARTIAL/OK lines for 093 the cut drops and keeps (`-` where nothing would be halved). The boot that halves must write a line: 071's WARNING, where the chain keeps production's 071 mismatch (`ledgerx109 cks071` against the md5 of `$PD/migrations/071_dpo_payments.sql`); where it does not, F17a is NOT ESTABLISHED, never passed. Where the PARTIAL line lies after the cut, two rounds (F17a). |
| **FS-7** | **The base has no `QuoteTaxLine::LEGACY` or `KitTaxNote::LEGACY`.** | `git diff 3767406 d8aa5ce -- lib/QuoteTaxLine.php lib/KitTaxNote.php`. | The seed reads the pin's sentences from the pin tree in a child PHP process (never the code root's classes); `rh109q.py` reads them from the class files' text; `rh109-read.php sentences` and `rh109q.py sentences109` print the same sha line — each other's control. |
| **FS-8** | `NotificationService::dedupMark` answers **true on an error**; `WaSendBudget::recordNotify` writes **nothing, silently**, without `wa_send_ledger=on`, Uganda or `evo_instance_account`. | base `lib/NotificationService.php:3297–3309`; `lib/WaSendBudget.php:690–715`, `:416–440`. | `wb_add` reads each claim back and counts the ledger's winback rows before and after; it refuses — `(wbadd:ledger:off)`, `(wbadd:ledger:notable)`, `(wbadd:ledger:recorded:<n>:<m>)` — rather than trust either answer. |
| **FS-9** | **The display variables are exactly 20**: owner_cmds' 19 (B109:10548–10566) and `FW_WORDING_CMD` (B109:8280). HANDOFF's table sums to 20; partDV asserts the set equal to it, each once (`partDV.py:341–344`). | grep of `^\s*[A-Z][A-Z0-9_]*_CMD="` over B109 (the other nine `_CMD`s name no writer). | `verbs109`'s `cmds=` lists them **in text order: `FW_WORDING_CMD` first** (8280 < 10548), while `ctx["dv109"]["vars"]` puts it last. `VB109_WANT` is measured on the final script, never typed. |
| **FS-10** | **108's text rule would count nine 109 lines as runs.** Lines whose `note`/`bad093`/`stop` text names `fw-wording.sh` or `repair-093.sh` sit in case arms or after `then` (B109:9486, 9487, 9489, 9910, 9960–9962, 10052), and `RB_STAYS="…"` (B109:10382) assigns text naming `fw-wording.sh`. rb_var's prints are case arms (B109:10576–10583), as are EVU-G1's repairs (B109:8549–8551). | B109, the lines named. | `verbs109` judges each hit by the simple command it stands in (its word `echo printf note ok bad bad093 notyet stop hdr`, after a case pattern, `then`/`do`/`else` or `[ … ] \|\|`), at depth 0, inside quotes, in a pipeline that runs nothing (a descriptor's copy `>&2` allowed). A plain `NAME="…"` is assigned text; such names are tracked (`textvars=`) and must be printed only. |
| **FS-11** | **The repair's own `standing()` reads both H12 shapes as REPAIRABLE once the plant is gone,** and the stray kept as UNREPAIRABLE. Stray: `idx_wph_conv` absent → missing 1, `_schema_checks` 6/6 → REPAIRABLE; kept → `idx_wph_conv` present as a TABLE → "IN ANOTHER SHAPE" → UNREPAIRABLE. Trigger: `_schema_checks` row absent → REPAIRABLE (the trigger has another name; `standing()` never sees it); the repair's INSERT aborts while the trigger stands → rolled back. | `scripts/repair-093.php:88–150`, `:160–190`. | The proof (§3, F17) asserts each, by running the tool exactly as its wrapper does. |
| **FS-12** | **CH-4 is four checkout lines per deploy script, not three.** Each of `scripts/deploy-5.18.93.sh` … `107.sh` holds exactly four `checkout -q` lines: two forward — `"$EXPECTED_PLUGIN_COMMIT"` (the deploy, guarded by `if [ -n "$PIN_CHECKOUT" ]`, and `PIN_CHECKOUT=1` is assigned once, unconditionally, at the top level of each script) and `"$BASELINE_COMMIT"` (the rollback, unconditional) — and two returns, `"$ref"` and `"$DEPLOY_REF"`; 60 over the fifteen. Each script runs `bash "$REPO/scripts/deploy-hybrid.sh"` exactly twice, each on the line after (or one line after) its forward checkout, in the same function. | grep over the fifteen scripts at HEAD (e.g. `scripts/deploy-5.18.107.sh:13843` `BASELINE_COMMIT`, `:13844` deploy-hybrid, `:13846` `$ref`, `:13882` `EXPECTED_PLUGIN_COMMIT`, `:13884` deploy-hybrid, `:13890` `$DEPLOY_REF`; `:12122` `PIN_CHECKOUT=1`). | §5 CH-4 is written with 4 per script and 60 in all, its control the total. |
| **FS-13** | **Turning the follow-up switches on is safe on S0 only after the window is empty, and the shape of "empty" is three counts.** Conversations inside the window or newer (`win`), open enquiry follow-ups whose copy is not stale (`openwin`), approved enquiry drafts whose conversation is not stale (`approvedlive`). The chain ran 106 with `followup_enabled` on and planted approved drafts (H106 pre3b, 1k1), so none of the three can be assumed 0 at S0. | H106:926–940, :1294–1300; FS-3's lines. | `fu_age` and `settle109 {"for":"fu_age"}` assert all three 0 in PHP; `rh109q.py fuwin` reads them again in Python, with the scan's own candidate SQL (asserted to stand in `followup_scan.php`, `sql=same`) as `cand=`; its positive control is an in-window thread `fu_add` plants on a copy. |
| **FS-14** | **A refusal's words do not reach a case intact.** The seed's exit path lowercases and strips the message to `[a-z0-9_ :.()-]` (commas and `=` go: round 1's `ledger=off` read `ledgeroff`), and `seed109` keeps 160 bytes of stderr with other bytes made `_`. | `rh109-seed.php` exit path; `work/partD.sh` `seed109`. | Every refusal a case matches carries a code `(word:…)` straight after the op's name (§1). |

---

## 3. The fixtures, numbered (MAP-seed §7)

Each entry: **Builds** (the op or command), **Starts from** (the state), **Read by** (readers and cases), **rehearse.sh
calls** (exactly). `$P` = `dishnet-hybrid-sudan`; `$PD` = the installed plugin; `$DATA` = the live data folder.

### F1 — the sweep files (the control of every "never printed")

- **Builds:** rehearse.sh alone (no seed op).
  - `FWN109` (0600): **four lines, in this order — the fee's, the withheld product's, the standard kit's and the mini
    kit's first `match` name** — from `git show $PIN:$P/assets/shop/catalogue.json`, by asserted Python (kinds `fee`,
    `withheld`, `kit` with `option` standard/mini; one each, else refuse). Never typed.
  - `AMOUNTS109` (0600): `271828`, `271,828`, `314159`, `314,159` — and every other fictitious price planted in the
    stand-in (pre1's withheld price 61,803: `61803`, `61,803`), since a price the sweep does not hold is a price it
    cannot catch.
  - `NM109F`: `RH109SECRET-` beside 108's names file.
- **Starts from:** 109-infra (before 109-pre).
- **Read by:** every 109-10 sweep (`grep -cFf`); `rh109q.py prods109`/`kyc109` as drafted (`work/partD.sh` passes
  FWN109: `cat=names`, one spelling per item — the one `kyc_add` writes; the pin root also works: `cat=ok`).
- **rehearse.sh calls:** the sweeps (a) over every run output, `$OUT109` log, state file and sheet (0 hits; 0600 sheets
  counted, never printed); (b) the positive control: `fee-amount-now.sh`'s log and `fw-wording.sh`'s log in `$SALES104`
  each hold the amount ≥ 1 and the fee name ≥ 1; (c) a planted control file holding one name and one amount, found, then
  removed. **The readers' controls (infra n):**
  - `[ "$(read109 sentences "$(pinroot109)")" = "$(q109 sentences109 "$(pinroot109)")" ]` and the line starts
    `sentences=read fw=` — the PHP classes and the Python text reading agree;
  - `rq109 mg093r "$DATA/plugin.sqlite3" "$(pinroot109)/migrations/017_wa_conversation_store.sql" "$(pin093_109)"` on S0
    reads `mig093=0 cks=- sc=missing objects=0/5 objsql=none col=0 colsql=none table=0 last=092_wa_no_ai.sql after=0 at=-`;
  - `rq109 ledgerx "$DATA/plugin.sqlite3"` carries `mig093=0 … obj093=0 typed093=0 col093=0 coltype093=- after093=0`;
  - each new reader answers `…=read` (or its documented `absent`) on S0, never `unread:`;
  - `fuwin109` on S0 (after pre6a) reads `win=0 cand=0 … sql=same now=clock`, and on the copy with one in-window thread
    (F16 step 4) `win=1 cand=1` — the zero has a control that can fail.

### F2 — the stand-in uCRM's products (FW-G1 b–c, FW-CA1)

- **Builds:** 109-pre1, asserted Python on `$U99/base.json` (rehearse.sh's): fee 1091 (UGX 271,828), withheld 1092
  (61,803), kit-standard 1093, kit-mini 1094, each named with FWN109's line (read from the 0600 file in memory), every
  other key and row unchanged, mode 0600, the replace atomic; then `u99_set`.
- **Starts from:** S0 under construction (after pre1, partG's label).
- **Read by:** `prods109` as drafted (`rq109 prods109 "$U99/state.json" "$FWN109"`) → `prods=read prows=<n> kitfound=2
  wh=1:0 whp=1092 kitp=1093,1094 feep=1091 fee=1 kits=2/2 cat=names` (with the pin root as CAT, `cat=ok`; ids are
  fictitious, printable). The deploy's FW-G1 (b)–(c)
  (`kitfound=2`); FW-CA1; pre11; D1; RVS-12; RD32.
- **Variants** (each by `u99_set`, put back after): **F2a** 1092 `archived:true` → `wh=1:1`; **F2b** a second row 1096
  named like the withheld product → `wh=2:0`, `whp=1092,1096` (with only 1092 hidden, `ucat109 … kept=1/2`); **F2c** the
  fee's price by `price_of {"1091":314159}` (H102:594–606) → `qw109 … ref=ne` against 271828.
- **Weakened copy:** the fw mode with `SA_KITS` one more → FW-G1 (b),(c) NOT ESTABLISHED on the same state.
- **Note (map conflict):** MAP-rehearse §5 pre2 prices the fee at 123,456 and N21 at 234,567. The two maps must not both
  stand: this draft follows MAP-seed (271,828 / 314,159), and AMOUNTS109 holds whichever set rehearse.sh plants.

### F3 — O15's plans (O15-CA1, RD34, RD38)

- **Builds:** pre1's two plan rows at the ids `FW_O15_IDS` holds (read from the script, B109: `FW_O15_IDS="10,12"`),
  `RH109SECRET-` names, periods copied from a base row. Then the printed `O15_SET_CMD` (`run_line109c ""`).
- **The refused `12,x`:** the same printed line, the value alone replaced (asserted once) → exit 1, the pin's text `is
  not a list of uCRM plan ids`, k and s unchanged by digest.
- **F3a (unusable stored):** `seedk109 "$PD" setk109 o15bad '"keys":{"ai_plan_exclude_ids":"12,x"}'` → `places=k,s`;
  undone by `seedk109 "$PD" setk109_undo o15bad`.
- **Starts from:** S1 (same-day steps); F3a from S0 or S1.
- **Read by:** `rq109 places109 "$DATA/kyc_config.json" "$DATA/plugin.sqlite3" "$PD/data/config.json" "$DATA/config.json" ai_plan_exclude_ids`
  → `ai_plan_exclude_ids=k:set,s:set,p:absent,d:absent` (never the value; written in `places109`'s form — partD's shell
  `keys109` reads the same fact as `ai_plan_exclude_ids:--xx`); EVU-N1 `exn=`; O15-CA1.

### F4 — E, V or U switches on (EVU-G1 at stage A, EVU-B1 at the hold)

- **Builds**, one plant per case, each undone:
  - p: `fxs107 p … '{"existing_customer_enabled":"1"}'` (chain's); d: `fxs107 d … '{"winback_ended_enabled":"true"}'`;
  - k alone: `fxs107 k … '{"customer_standing_enabled":"yes"}'`;
  - s alone: `seedk109 "$PD" store_keys109 evus '"keys":{"existing_customer_enabled":1}'` (an integer 1; `places=s`);
    undo `seedk109 "$PD" store_keys109_undo evus`;
  - k and s: `seedk109 "$PD" setk109 evuks '"keys":{"existing_customer_enabled":"1","winback_ended_enabled":"1","customer_standing_enabled":"1"}'`;
    undo `setk109_undo evuks`.
- **F4b** (off values present, GO): `setk109` with `"0"`, `"false"`, `"off"`; `store_keys109` with `""` or `0`.
- **F4c** (EVU-B1): the same plants as a `hold109` action after NOTAGGED is typed.
- **Starts from:** S0 (`reset109` after each). **Read by:** `rq109 places109 … existing_customer_enabled winback_ended_enabled customer_standing_enabled`
  (`v1`/`v0`/`absent` per place, `places109`'s form; partD's shell `keys109` reads presence only, `x`/`-` per place in the
  order p d k s); EVU-G1, EVU-B1; `data94` unchanged.
- **Note:** `setk109` refuses on a root whose migrations hold a file the ledger lacks — on S0 use `$PD` (3767406: no 093
  file); after D1 `$PD` is 5.18.109 with 093 whole: fine either way.

### F5 — Part QF's switches on (NS-G1, NS-B1, carried)

- **Builds:** 108-3a…3e's plants re-pointed: `setk109`/`store_keys109` over `quote_fees_enabled`,
  `connection_quote_full_enabled` (and K, Q, W.1, the YES settings), on S0 **with the keys absent** (pre1).
- **F5a (the chain's form):** `seedk109 "$PD" setk109 qf0 '"keys":{"connection_quote_full_enabled":"0","quote_fees_enabled":"0"}'`
  → GO; undo `setk109_undo qf0`.
- **Read by:** `rq109 places109 … quote_fees_enabled connection_quote_full_enabled` (`absent` at S0, `v0` under F5a: a
  distinction partD's shell `keys109` cannot make — it names the eight new keys only); NS-G1, NS-B1.

### F6 — the catalogue screen's records (FW-G1 b–c, RVS-12)

- **Builds:** pre2 through the chain's own `cat103 "$PD" OPS` (H103:265–270; the writers re-read their gate in the
  lock): install 9105; two standards `{"op":"standard","replace":null,"plan":{"sp":501,"p":9101},"hw":[{"p":1093,"q":1}],"install":true,"actor":$ADMIN102}`
  and the same with 1094. **The owner's steps 2 and 3:** each standard replaced (`"replace":<id>`) with hw plus
  `{"p":1091,"q":1}`; `{"op":"hidden","product":1092,"hidden":true,"actor":$ADMIN102}`. Every answer's kind asserted
  not `gate`.
- **MAP-rehearse's `rh109-seed keepoff_add`** is this `cat103` hidden op: no seed op duplicates the release's writer.
- **Starts from:** S0 (pre2); steps 2–3 from S3.
- **Read by:** `rq109 ucat109 "$DATA/plugin.sqlite3" "w=1092;k=1093,1094;f=1091"` → S0: `std=2:2:0:0 kept=0/1
  hidden=-` (records and force= as the chain left them, measured); after steps 2–3: `std=2:2:2:0 kept=1/1 hidden=1092`.
  With `-` as IDS: `kept=? std=<n>:?:?:?` (the fw mode's own form where no ids are known). It must equal the deploy's
  `std=` and `kept=`.
- **Variants:** F6a a standard carrying 1092 → `std=`'s fourth count 1, FW_OFFFORMS no; F6b `"hidden":false` → `kept=0/1`;
  F6c `u99_set products_500_at=<n>` (measured from a control run's `limits.log`, as H108:1583–1615) → FW-G1 (b),(c)
  NOT ESTABLISHED, `--after-only src=none`, FW_OFFFORMS unread.

### F7 — the hardware list (FW-G1 d)

- **S0 holds no such row** (the decision; production's is unrecorded): `kyc109` as drafted (`rq109 kyc109
  "$DATA/plugin.sqlite3" "$FWN109"`) → `kyc=0:0:0:<rows>` (or `kyc=absent` where the table is absent).
- **Builds (variants):** `seedk109 "$PD" kyc_add kyc1 '"rows":[{"as":"withheld","active":null}]'` → `kyc=1:0:1:<rows+1>`
  (api/index.php counts a missing `is_active`: FW_OFFFORMS no); with `"active":false` → `kyc=1:0:0:…` (yes, if the rest
  hold). Undo `seedk109 "$PD" kyc_back kyc1`. The seed's answer carries `active_api_retailer` and `active_api_index` —
  the same two counters.
- **Read by:** FW-G1 (d), RVS-12.

### F8 — Part E's four settings, reported and never judged (RD8, RD30)

- **Builds:** `seedk109 "$PD" setk109 e4 '"keys":{"existing_customer_scope":"sales","existing_customer_reply_hours":"24","existing_customer_alert_cooldown_hours":"6","existing_customer_reply_text":"RH109SECRET- a fixed reply of the rehearsal"}'`
  (the reply text is checked by the root's `EmailReplyPolicy::scanForEscalation`; `fixture=1`). Undo `setk109_undo e4`.
- **F8a (the FAILED class):** one of them changed by `setk109` as a `hold109` action after LK-B1's baseline → LK-CA1 FAIL,
  **FAILED, exit 1**.
- **Read by:** `rq109 places109 … existing_customer_scope existing_customer_reply_hours existing_customer_alert_cooldown_hours existing_customer_reply_text`
  (`set` in k and s; partD's shell `keys109`: `x` in k and s); EVU-N1; LK-CA1.

### F9 — kit plans (SA, draft_partSA question 6; RD34)

- **Builds:** rehearse.sh's `pl3_109 kit` (H108:2788–2805 one release on): a plan named as the standard kit's plan, archived
  `true` → SA-G1 capitals note, GO. **F9a:** the same row not archived at 1095, then `O15_SET_CMD` with only the value
  replaced by `1095` → `--after-only` O15-CA1 FAIL naming 1095, `O15_CLEAR_CMD` printed once; run as printed → the key
  absent (`rq109 places109 … ai_plan_exclude_ids` → `k:absent,s:absent,…`).
- **Read by:** `rq109 plans109 "$U99/state.json"` (`plans108` answers too) — `trueids=` and `listed=`.

### F10 — the attestation (FW-G1 e; RD12 e, RD40)

- **Builds:** rehearse.sh's typist (`run109 --type KEY=WORD`, `--ahead`, `--notty`); keys are registered texts read
  from the script (B109:9421, 15583). No seed op.
- **Read by:** the state file (`FW_TAG=NOTAGGED@…`), the run's text; `data94` and the tree for "nothing changed".

### F11 — the tax texts through the owner's tools (RD12 a, RD19, RD32)

- **Builds:** pre3 (partG's label) `cd $REPO && bash scripts/fee-amount-now.sh` (its header's `git pull` removed, asserted), YES typed →
  **o9**; `fee-amount-restore.sh` (RESTORE) → interim; `FW_WORDING_CMD` without its pull (YES) → fwamt; `fw-wording.sh
  --restore` (RESTORE) → o9 and the kept copy renamed; again (YES) → fwamt; with F2c's price → refresh; 5.18.109's
  `set_config --clear` on the three → absent.
- **Read by:** `q109 qw109 "$DATA/kyc_config.json" "$DATA/plugin.sqlite3" 271828` (the pin tree beside the reader by
  default; a 4th argument names another) → after pre3: `qw=read kt=o9 fp=o9 tl=o9 st=o9 kts=o9 fps=o9 tls=o9 sts=o9
  ks=same one=yes amt=same ref=eq` (the wrapper as drafted: `qw109 271828`). Its classes are `rb_qw`'s (B109:10386–10464), ported; `one=` is over all six values
  (k and s). Compared with the script's FW-G1 (a) where both read: "readers disagree" is a FAIL.

### F12 — the tax texts as fixtures (classes no tool writes)

- **Builds:** `seedk109 "$PD" taxtext109 tx '"what":"legacy"'` (also `fw`, `other`, `interim`, `fwamt`, `absent`,
  `mixed`, `mixedfw`; `mixed`/`mixedfw` take `"key":"<one of the three>"`, default `connection_quote_tax_line`); undo
  `seedk109 "$PD" taxtext109_undo tx`. From S0's o9 texts: `interim` is O-9's text less its amount (sha prefix asserted),
  `fwamt` Part FW's sentence at the texts' own amount, `mixed` one key interim (the others o9), `mixedfw` one key fwamt
  (MAP-rehearse N30's "O-9 in two, FW-with-amount in one"). The answer gives each key's class and `st=`, never a text.
- **Read by:** `qw109` (as F11); stage A's FW-G1 (a) (all classes); `--after-only`'s RD32 keying; `rb_pre109`'s readings
  in "rollbacks from each text state" (no restore line, RD39); the summary's wording classes.
- **Note:** `taxtext109` boots (saveOverrides mirrors through `SqliteStore::create`): on S0 use `$PD` (3767406).

### F13 — the follow-up switches (FW-N1)

- **S0: `1:1`** (the round-2 decision, F16: both on, as production runs them) — FW-N1's production reading, in capitals.
- **Builds (variants):** 5.18.108's own `set_config` (`followup_auto_send 0` → `1:0`; `followup_enabled 0` → `0:*`),
  each put back to `1` by the same tool; no seed op. Turning a switch off is always safe; putting it back on is safe
  because the window is empty at S0 (F16) and stays so as the clock moves.
- **Read by:** `rq109 places109 … followup_enabled followup_auto_send` (`v1`/`v0` in k and s); FW-N1's `fe=`/`fa=`.

### F14 — win-back (WB-N1; RD13, RD33)

- **none (S0):** pre5a (partG's label) `seedk109 "$BASE109" nd_make pre5-nd` → `nd=made` (or `nd=already`: nothing
  kept, no settle); where made, at once `seedk109 "$BASE109" settle109 pre5-nd '"for":"nd_make"'` → `for=nd_make
  claims=0` (the table and its one non-WB row asserted, the keep taken away: S0's state). The ops read `nd_make|settle109`;
  there is no op `nd_settle` (`an op this helper does not know`, exit 2).
- **sending:** `seedk109 "$PD" wb_add wb1 '"claims":1,"ago_d":10,"ledger":0'`; ledger only
  `'"claims":0,"ago_d":0,"ledger":1'` (needs `wa_send_ledger` on and `evo_instance_account`: else refused with the code
  `(wbadd:ledger:off)` before anything is kept, `(wbadd:ledger:notable)` without `wa_auto_sends`, or
  `(wbadd:ledger:recorded:<n>:<m>)` after the keep — then `wb_back` clears it); not counted
  `'"claims":1,"ago_d":50,"ledger":0'` (the 45-day window). The answer says `fixture=1` whenever a claim was written
  (its `sent_at` is rewritten by a direct UPDATE), `fixture=0` for ledger rows alone. Undo `seedk109 "$PD" wb_back wb1`.
- **unread:** `seedk109 "$PD" wb_drop wbx` (the table renamed); undo `wb_back wbx`.
- **Read by:** `wb109` as drafted (`rq109 wb109 "$DATA/plugin.sqlite3" "$(fnow104)" "$DEPLOY109"`) → S0 `wb=read table=present claims=0
  claimsall=0 ledgertable=present ledgern=0 ledgerby=- sql=same now=clock`; sending `claims=1`; the 50-day claim
  `claims=0 claimsall=1`; unread `table=absent claims=absent`. **Pass the clock (`fnow104`)**: without it the reader uses
  the wall clock (`now=wall`), which a resumed sandbox's clock may stand days from. `sql=same` asserts the reader's SQL is
  the script's text (B109:7866–7876). WB_A in the state file (sending/none/unread); `req109 … clients/services` around
  master's passes.
- **Weakened copy:** the wb mode's 45 days as 60 → the 50-day claim counts: caught.

### F15 — the Knowledge Base (RD22, RD37)

- **Builds:** pre5b (partG's label) 3767406's own `tools/seed_knowledge.php` (no flag) as the book's owner. **Variant:**
  `seedk109 "$PD" kb_edit kbe '"key":"TBC_REGULATORY"'` (its `updated_by` an RH109SECRET- label, its text unchanged — it
  differs from the pin's seed, so KB part 1 reports it under "Edited by hand" and leaves it); undo `kb_back kbe`.
- **Read by:** `kb109` as drafted (`rq109 kb109 "$DATA/plugin.sqlite3" "$H109/basekb/$P" "$(pinroot109)"`: the
  baseline's seed by `git archive`, a plugin root the reader joins `tools/knowledge_seed.json` onto) → S0 `rows=34 seed=34 edited=0 TBC_REGULATORY=seed:same-base
  RULE_NEVER_CALCULATE_TAX=seed:same-base FEE_REGULATORY=absent TOTAL_TO_GET_CONNECTED=seed:same-base` (measured from Git:
  those three rows differ between base and pin, FEE_REGULATORY is the pin's alone; rows= is the chain's book, measured);
  after KB1 the first three `seed:same-pin`; after KB2 TOTAL `seed:same-pin`; with kb_edit `TBC_REGULATORY=edited:same-base`
  and unchanged by KB1. Without the two seed files the reader prints `seed:-` (not compared).

### F16 — the follow-ups: S0 with both switches on, nothing in the window, and the revived threads on a copy (RD14)

**The decision (round 2):** production runs `followup_enabled` and `followup_auto_send` ON (RD14), so S0 has them on.
Before they are turned on, every conversation the chain left inside `followup_scan`'s window is made ineligible —
aged out through the seed's own op, recorded and asserted; `fu_add`'s threads are planted outside the window **and on
a copy** (where the range-free reading does not look: `$H109/fucopy`, removed in the same step — so the live book never
holds 109's numbers at S0 and no later range sweep meets them); and a control reading after master's pass asserts the
Evolution stand-in received nothing outside a run.

- **Builds (109-pre6-0 … 6d, §4):**
  1. **Read as found:** `kvs109 kjv|sjv followup_enabled` and `followup_auto_send`; the window by Python —
     `rq109 fuwin "$DATA/plugin.sqlite3" "$(fnow104)" "${FUMAX109:--}" "$BASE109"` (**to add**: `fuwin109`) →
     `fuwin=read convs=<n> win=<w> cand=<c> later=<l> open=<o> openwin=<ow> opendue=<od> approved=<a>
     approvedlive=<al> max_h=336 quiet_h=24 sql=same now=clock` — whatever the chain left, recorded.
  2. **Age out:** `seedk109 "$BASE109" fu_age pre6-age '"beyond_h":48'` → either `fuage=none kept=none` (nothing to
     age: no settle), or `fuage=aged kept=book aged=<n> aged_fu=<m> shift_h=<h> ids=<first 40> ids_sha=<16 hex>
     win0=<w> openwin0=<ow> approvedlive0=<al> … win=0 openwin=0 approvedlive=0`. Then, only where it kept the book,
     `seedk109 "$BASE109" settle109 pre6-age '"for":"fu_age"'` → `for=fu_age since=as-planted win=0 openwin=0
     approvedlive=0`. `fuwin109` again: `win=0 cand=0 later=0 openwin=0 opendue=0 approvedlive=0`. `kept109` 0. The
     ids are the record of what was aged; the book digest before is in the answer (`dig`).
  3. **The revived follow-ups, on the copy** (as `work/partG.sh` pre6b drafts it, ago_h from the jobs' own max age):
     `seed109 "$BASE109" '[{"op":"fu_add","keep":"'"$KEEP109"'","tag":"pre6b-fu","threads":3,"ago_h":<max+48>}]' "$H109/fucopy"`
     → `window=out copy=1`; `read109 fu "$BASE109" "$H109/fucopy"` → `fu=read threads=3 esc=3 due=0 outwin=3 ug=1
     own=0 arity=3`; `read109 fu "$(pinroot109)" "$H109/fucopy"` → `fu=read threads=3 esc=0 due=3 outwin=3 ug=1 own=0
     arity=4`; then `fu_back` with the same tag and data folder (`since=as-planted`).
  4. **The window reader's positive control, on the same copy:** `fu_add` tag `pre6b-in` with `"threads":1,"ago_h":30`
     → `window=in`; `rq109 fuwin "$H109/fucopy/plugin.sqlite3" "$(fnow104)" "${FUMAX109:--}" "$BASE109"` →
     `win=1 cand=1` (the same reading that reads 0 on the live book finds the one planted thread); `fu_back` tag
     `pre6b-in`; the copy removed; `kept109` 0; `grep -rlaE "$RX109" "$DATA"` → 0.
  5. **Switch on:** 5.18.108's own `set_config`, `followup_enabled 1` then `followup_auto_send 1`, each only where the
     chain's value is not on, each its own line asserted (`  followup_enabled = 1`), as the owner's printed form runs
     (H106 1h's shape).
  6. **The control after master's pass:** `evo_calls` read; one master pass with `followup_close`, `followup_scan`,
     `followup_run` and `followup_send` due (`master104 TAG followup_close followup_scan followup_run followup_send`),
     the clock inside `followup_send`'s sending hours (H106 `sender106 --window`'s rule: 09:00 Kampala on a day that is
     not a Sunday) — outside them a send could not happen and the reading would prove nothing; master's output holds
     `RUN` for each of the four; `evo_calls` unchanged; `fuwin109` again `cand=0 opendue=0 approvedlive=0`. Then
     109-10's 108-10a reading (Evolution outside every run) holds from S0 on.
- **Starts from:** S0 under construction (after pre5b).
- **Read by:** pre11's `--check` (FW-N1 **1:1 in capitals**, and its note naming `followup_auto_send` and "about 300
  follow-ups a month"); after the copy, the same copy shape through the installed root (`read109 fu "$PD" COPY` reads as
  the pin); 109-10's Evolution reading.
- **Not settled, never:** `fu_add` (copy only). **Undo where a case needs the chain's stamps back:**
  `seedk109 "$BASE109" fu_age_back <tag>` (book back; only before a settle).
- **Consequence, recorded:** ageing moves `last_customer_at` for the chain's conversations, and other readers of it exist
  (pin `cron/wa_watchdog.php`, `lib/AlertService.php`, `lib/OfferAudience.php`). Whether any 109 case reads one of the
  chain's conversations by that stamp is NOT ESTABLISHED here (MAP-rehearse §6 names none; the development trial reads
  it); `fu_age`'s `ids=`/`ids_sha=` say exactly which were moved, and `fuwin`'s `later=` how many stood newer than the
  quiet mark. With the switches on, a case that brings an inbound message makes a candidate a day later on the clock;
  `reset109` returns to S0 between cases, and 109-10's Evolution reading counts any send outside a run.

### F17 — 093 PARTIAL by the runner itself (RD35, §R.6.6; the main chain)

- **The proof first — both shapes, each its own gate (decided: "accepted only after its in-memory proof"):**
  - `mkdir -m 700 "$H109/h12p-stray" && : > "$H109/h12p-stray/.rh109-copy" && chown -R 1000:1000 "$H109/h12p-stray"`;
    `read109 h12proof "$(pinroot109)" "$REPO/scripts/repair-093.php" "$H109/h12p-stray" stray` → expected
    `h12=ok shape=stray pass1=88 partial=1 ok=7 skipped=1 safe=no sc=6/6 objects=4/5 keep=UNREPAIRABLE kept_repair=- standing=REPAIRABLE repair=WHOLE`
    (88 = the pin's 89 migration files less 093; measured from Git). This gates H12 (`.part093touch109`,
    `.part093keep109`): `H12OK109=held` (as `work/partF.sh` drafts it, with its own Python proof beside it).
  - The same in `"$H109/h12p-trigger"` with `trigger` → `h12=ok shape=trigger pass1=88 partial=1 ok=7 skipped=1
    safe=no sc=missing objects=5/5 keep=- kept_repair=rolledback standing=REPAIRABLE repair=WHOLE`. **This gates
    F17b and F17c** (`H12TRG109=held`, **to add**). Where it is not added or does not hold, F17b and F17c are not run
    and one explicit FAIL says so ("the trigger shape's proof did not hold"), never a silent skip.
  - Each folder removed after; nothing of the proof touches the live book.
  - What it asserts: the runner's own result for 093 is `partial` with 7 ok and 1 skipped; the error is the expected
    one (`there is already a table named idx_wph_conv` / `rh109 planted partial`) and **not** in the runner's safe list
    (the list ported and asserted to stand in the pin's `MigrationRunner.php` text, each needle once); 093 recorded at
    its file's md5 as the ledger's last row; the self-check row 6/6 (stray) or missing (trigger); one PARTIAL line and no
    OK line in migration.log; `standing()` (the repair's own, `DN_R093_MODE=status`) UNREPAIRABLE with the stray kept,
    REPAIRABLE with the plant gone; the trigger kept, the repair rolls back with the book unchanged (F17b); the repair on
    the plant-gone copy reads WHOLE.
- **H12 (`.part093touch109` — MAP-rehearse §3.3's name, §8):** at stamp_copy's touch, as the book's owner:
  `[{"op":"stray093","keep":"$KEEP109","tag":"h12"}]` with root `$PD`, one boot (`@H107@/boot.php`), then
  `[{"op":"stray093_undo","keep":"$KEEP109","tag":"h12"}]` — exactly what `work/partF.sh:298–313` does. Variant
  `.part093keep109` skips the undo (the stray stays: UNREPAIRABLE); the case then calls `seedk109 "$PD" stray093_undo
  h12` before `reset109` (`since=as-planted`), so `kept109` reads 0.
- **Starts from:** S0; `armpt109` at the hold; D1 with NOTAGGED and DEPLOY typed.
- **Read by:**
  - `rq109 logmig "$DATA/migration.log"` → `partial093=1 ok093=0 pcause093=stray`;
  - `mg093r109` → `mig093=1 cks=10e44115ee40fc28 sc=6/6 objects=4/5 objsql=part col=1 colsql=same table=1 last=093_price_hi_lead_ask.sql after=0 at=…`,
    equal field by field to the deploy's own `mg093` reading of the same copy ("readers disagree" otherwise);
  - `ledgerx109` → `obj093=4 typed093=4`;
  - the verdict **PASSED — 093 NOT WHOLE, exit 0**: MG-CA1 `bad093` naming `scripts/repair-093.sh` (`mg093_fix` true:
    B109:2052–2058), MG-CA2 `bad093` (first deploy's own run), **LK-CA2 ok "but one added, exactly …:6/6"** (FS-4),
    the closing line keyed (B) "a rollback cannot repair it …".
- **Then:** `bash scripts/repair-093.sh --status` → REPAIRABLE; `bash scripts/repair-093.sh`, REPAIR typed → WHOLE (its
  backup `repair-093-before-*.sqlite3` in the data folder: `reset109` counts and moves it, FX-7; its log in `$OUT109`,
  `DNB_REPAIR_LOG_DIR`); `--after-only` PASSED, MG-CA2's PARTIAL line a note "a repair by hand" (no OK line beside it).
- **F17a (halving), measured on the log as it is at padding time:**
  1. **Preconditions, read first, each recorded:** `logmig109` → `size=<S> paroff093=<P> partial093=1`; and
     `ledgerx109`'s `cks071=` against `md5sum < "$PD/migrations/071_dpo_payments.sql" | cut -c1-16`. **Equal** (the
     chain keeps no 071 mismatch) → no boot of either root writes a line, nothing would halve the log: F17a is
     **NOT ESTABLISHED** — one explicit line says so, and nothing is padded. Different → a boot logs 071's WARNING:
     the halving's write.
  2. **One round, where `P < 131072`:** `seedk109 "$PD" mlog_pad pad '"over":56'` → `size0=<S> size=262200 over_max=1
     cut=<c> paroff093=<P> p093_dropped_by_halving=1 p093_kept_by_halving=0 ok093_dropped_by_halving=0
     ok093_kept_by_halving=0`; then `boot109` (one line written: 071's WARNING, after the halving); `logmig109` →
     `mk=1 partial093=0 w071>=1`.
  3. **Two rounds, where `P ≥ 131072`** (the first cut keeps it): pad (tag `pad`) → `p093_kept_by_halving=1`; `boot109`;
     `logmig109` → `mk=1 partial093=1 paroff093=<P′>`, with `P′ < 131072`; pad again (tag `pad2`, `'"over":56'`) →
     `p093_dropped_by_halving=1`; `boot109`; `logmig109` → `partial093=0`. `mlog_pad` refuses `(mlogpad:long:<size>)`
     where the log is already that long: a boot then halves it as it stands, and the case reads the answer it would have
     had by `logmig109`'s `size=` before the boot.
  4. `--after-only` PASSED with MG-CA2's "no OK line" note.
  5. **Always undone, before `reset109`:** `seedk109 "$PD" mlog_back pad2` (where used) then `seedk109 "$PD" mlog_back
     pad` → `since=moved` (the halving rewrote the file) — never a refusal; `kept109` reads 0.
- **F17b (the repair refused while the trigger stands; gated on `H12TRG109`):** the trigger shape (F17c) without
  `p093trg_undo` → the repair's transaction rolls back, `bookdig109` unchanged; then `p093trg_undo` and the repair → WHOLE.
- **F17c (MAP-seed's trigger shape, `sc=missing objsql=same`; gated on `H12TRG109`):** `seedk109 "$PD" p093trg p093` as a
  `hold109` action after DEPLOY is typed (5.18.108 still installed: no boot applies 093 before the copy; the trigger is on
  `_schema_checks`, which the copy does not touch) → after the run `mg093r109 … sc=missing objects=5/5 objsql=same col=1`,
  `logmig109 … pcause093=trigger`, LK-CA2 ok "unchanged" (FS-4); `seedk109 "$PD" p093trg_undo p093` →
  `since=as-planted`; then the repair → WHOLE. `kept109` 0.
- **Weakened copy:** MG-CA2's branch with the first-deploy key removed → PASSED with no 093 failure: caught.

### F18 — 093 from other bytes at the copy

- **Builds:** rehearse.sh's hook (MAP-seed H13 `.o093touch[=comment|shape]`; MAP-rehearse calls its H13 `.mgread109` —
  **the two maps number H13/H14 differently: the names are what bind**): the installed `migrations/093_…sql` replaced in
  place (kept first by `pk109`) — `comment` appends one SQL comment line (md5 differs, objects same); `shape` makes
  `idx_wph_due ON wa_price_hi(due_at)` (objsql differs).
- **Read by:** `mg093r` (`cks=` not the reviewed md5's prefix; `objsql=same` / `differs`), `ledgerx` (`cks093=`),
  `logmig` (`warning093>=1` on the next redeploy with the right bytes back); MG-CA1 not whole, no tool named.

### F19 — 093 plants on books (MG-G1, RD5)

- **On S0 (093 absent):** `seedk109 "$PD" ledger093 l94 '"what":"row094"'` → `mig093=0 last=094 after=1` → NO-GO;
  `seedk109 "$PD" ledger093 lco '"what":"colonly"'` (MAP-rehearse N3f) → `mig093=0 col=1` → NO-GO. Undo
  `ledger093_undo l94 '"what":"row094"'` etc. A plant whose starting state is not the one it names refuses with
  `(ledger093:notabsent)` / `(ledger093:notwhole)` before anything is kept.
- **On S1 (093 whole):** `ledger093 … "rowafter"` (N3b: `after=1`), `"cks"` (`cks=0123456789abcdef`: UNREPAIRABLE),
  `"partial"` (N3d: `sc=missing objects=3/5`: REPAIRABLE, **its NO-GO names the repair**; `repair-093.sh --status` agrees),
  `"coltype"` (N3e: `coltype=INTEGER`: UNREPAIRABLE, no tool named). Each undone; `bookdig109` as before.
- **"absent"** (from whole; F21's rollback with 093 absent, F20 (d)): everything of 093 taken off, the column dropped with
  every view made again byte for byte (the repair harness's `dropcol`), the two rows deleted → `mig093=0 objects=0/5
  col=0 last=092`.
- **Read by:** `ledgerx109`, `mg093r109`; MG-G1; `--check --redeploy` GO with 093 whole (R7 `same`).
- **Note:** the seed judges "whole" by ledger, checksum (the pin's file md5), self-check row, objects by name and type,
  column type, last row and nothing after — the SQL text is the readers' (`mg093r`, the script's `mg093`).

### F20 — the keyed closing line's other keys

- **(b) the ledger did not answer** and **(c) in the ledger but unread:** rehearse.sh's own (a lock-holder; 017 at mode
  000 kept by `pk109`) — or MAP-rehearse's H13/H14 docker hooks answering `?PDOException`. No seed op.
- **(d) not yet applied:** where the copy's boot has applied 093 by MG-CA1's wait line, `seedk109 "$PD" ledger093 l93a
  '"what":"absent"'` as a `hold109` action at that line; where it has not (no boot yet), `.noboot109` (N13a) is the way —
  `ledger093 absent` refuses a 093 that is not whole, with the code `(ledger093:notwhole)` and nothing kept. Then
  `boot109` re-applies 093; undo `ledger093_undo l93a '"what":"absent"'` before `reset109` (`since=moved`); `kept109` 0.
  (F20 (b) and (c) follow MAP-seed's means, §8; MAP-rehearse's two docker hooks are the other half's to keep or drop.)

### F21 — V1 and 093 (RD27)

- **After 093's boot:** `.redirect109` alone (FS-5). **Before 093's boot:** `.noboot109` at the hold (FS-5: a 503, no
  boot; `.redirect109` not armed). Then `master106` (5.18.108's runner applies 093 from the file left on disk), read by
  `ledgerx109` (`mig093=1`) and `logmig109` (`ok093=1`).
- **A rollback with 093 absent at its stage A:** on S1, `seedk109 "$PD" ledger093 l93r '"what":"absent"'`, then
  `--rollback` with ROLLBACK typed; afterwards `ledger093_undo l93r '"what":"absent"'` (`since=moved`), `kept109` 0,
  then `reset109`.

### F22 — an E switch left on through a rollback (RD31)

- **Builds:** `EC_ON_CMD` as printed (H0); the QF on pair as printed; no seed op.
- **Read by:** `rq109 places109 … existing_customer_enabled` (`k:v1,s:v1`, then `k:v0,s:v0` after `EC_REPAIR_CMD`).

### F23 — owner_cmds unknown

- **Builds:** rehearse.sh's hook (MAP-seed H14 `.noowner109` in the stand-in docker; MAP-rehearse N29 a reader-control
  copy whose `owner_cmds` returns 1). No seed op.
- **Read by:** `rq109 blocks109 …` (`setcfg:0 kb:0` on the run) and the summary's text.

### F24 — the one-block rule and the static guard

- **`rq109 blocks109 FILE…`** over every kept output → `mixed=0 adjacent=0 named=0 restore=0` (kinds deploy, check,
  redeploy, after, rollback, putback, setcfg, o15, repair, kb, fwword, restore; named = six-space lines naming
  part-e-readings.sh, dnb-ai-check.sh, fee-wording-readings.sh or repair-093.sh). Its control: a planted file; the control
  on the control: N45's copy dropping the prose lines → `adjacent>=1`.
- **`q109 verbs109 "$SRC109"`** → expected on a correct script: `setrun=0 probe=2 probes=qca6:1,scca1:1 wording=0
  retired=0 cmds=FW_WORDING_CMD,QF_FULL_OFF_CMD,… (20) printed-only=20` and `textvars-printed-only` equal to
  `textvars` (`RB_STAYS` among them); `at=-`. **VB109_WANT is this line measured on the final script, never typed.**
  `VBX109_WANT` stays rh108q.py's reading.

### F25 — PERSONA (RD16; the measuring run)

- **State read (pre10-0):** `qw109 271828` → `st=o9 one=yes`; `rq109 places109 … quote_fees_enabled
  connection_quote_full_enabled` → absent in all four places; partD's shell `keys109` over the eight new keys → `----`
  each; K, Q, W.1 `v1` in k and s; `ahe109` on; and, since round 2, `followup_enabled` and `followup_auto_send` `v1` in k
  and s (F16) — PERSONA is measured on S0 as production holds it.
  The rest is rehearse.sh's (slicing `PERSONA_PHP`, `pers109`).

### F26 — the copy did not complete; the rollback record read wrong once (carried)

- H8 `.dhfail109`, H7 `.rbfail109` — rehearse.sh's hooks. No seed op.

### F27 — NS-B1/EVU-B1 at the hold; late webhook records; YES windows (carried)

- `seedk109 "$PD" whlog_add wh '"records":[{"received_at":"…","message":"RH109SECRET- …"}]'` at the hold (108-4b), undo
  `whlog_back wh`; `seedk109 "$PD" cq_add cq '"rows":[…]'` before `rb_pre109` (108-8h), undo `cq_back cq`;
  `sc_add` by H10′ (`.sc109touch`: the row `rh109_sc109touch` 1/1), undo `sc_back`.

### F28 — never a boot by accident: `$bootSafe`'s own control case (MAP-seed §3, the S108:340–357 row)

`setk109` and `taxtext109` write through `PluginConfig::saveOverrides`, whose mirror boots the code root's store and so
its runner. Both refuse, **before anything is kept or written**, where that boot would apply a migration the ledger
lacks or log a checksum WARNING for 092 or 093. The control proves the refusal reads the **ledger against the root**,
not the root's name.

- **F28a — S0 (093 absent), a 5.18.109 root:** `B0=$(bookdig109); K0=$(sha256sum < "$DATA/kyc_config.json")`;
  `seedk109 "$(pinroot109)" setk109 bs '"keys":{"quote_fees_enabled":"0"}'` → `none(…(bootsafe:apply:093_price_hi_lead_ask.sql)…)`
  (stderr: `refused after 0: RuntimeException setk109: (bootsafe:apply:093_price_hi_lead_ask.sql) a boot from this code
  root would apply it …`); `bookdig109` = B0, kyc_config.json = K0, `places109 … quote_fees_enabled` still absent in k
  and s, `kept109` 0 (nothing kept under `bs`). The same with `taxtext109 bs '"what":"other"'` → the same code.
  - **Positive control, the same book:** `seedk109 "$BASE109" setk109 bs '"keys":{"quote_fees_enabled":"0"}'` →
    `places=k,s kept=k,s boot_warnings=<n>`; `seedk109 "$BASE109" setk109_undo bs` → `since_k=as-planted
    since_s=as-planted`; `kept109` 0.
- **F28b — S1 (5.18.109 installed, 093 whole), the case MAP-seed names:** `seedk109 "$PD" ledger093 l93c '"what":"absent"'`
  → `mig093=0`; `seedk109 "$PD" setk109 bs '"keys":{"quote_fees_enabled":"0"}'` → `(bootsafe:apply:093_price_hi_lead_ask.sql)`,
  `bookdig109` unchanged across the refusal, `kept109` 1 (the `l93c` keep alone); positive control on `"$BASE109"` →
  accepted (3767406 carries no 093 file), then `setk109_undo bs`; then `seedk109 "$PD" ledger093_undo l93c
  '"what":"absent"'` → `since=as-planted`; `kept109` 0.
- **F28c — S1, 093 recorded at another md5:** `seedk109 "$PD" ledger093 l93k '"what":"cks"'`; `setk109` on `"$PD"` →
  `(bootsafe:warn:093_price_hi_lead_ask.sql)`, nothing changed; on `"$BASE109"` → accepted, then undone;
  `ledger093_undo l93k '"what":"cks"'`; `kept109` 0.
- **The control on the control:** the very root F28a refused, `"$(pinroot109)"`, on S1 with 093 whole at the reviewed md5
  → `setk109` accepted (`boot_warnings` = the chain's other mismatches, 071's where present), then undone: the refusal
  follows the ledger, not the root.
- **Starts from:** S0 (F28a), S1 (F28b, F28c). `reset109` after.

---

## 4. 109-pre (S0) — the seed and reader calls, step by step

Keyed to the rehearse.sh draft's own labels (`work/partG.sh`: pre0 … pre12 with 0d, 2b, 2c, 5a, 5b, 6b); the second
column names the MAP-seed §6 step each carries (MAP-rehearse §5 numbers differently again: §8). The follow-up steps are
split per the round-2 decision into 6-0, 6a, 6b, 6c and 6d (**to add / renumber** in rehearse.sh: today's pre6 only notes
the switches).

| rehearse.sh | MAP-seed | Call (this layer's part) | Expected |
|---|---|---|---|
| pre0, pre0′, pre0″ | pre0 | `ledgerx109`; partD's shell `keys109` over the eight new keys (its own control); `qw109` | `last=092 mig093=0`; each new key `-` in p, d, k and s; QF `'0'` in k and s; texts interim |
| pre0d | pre0d | — | — |
| pre1 | pre0q | 5.18.108's `set_config --clear` (full first, then fees), each its own line | `rq109 places109 "$DATA/kyc_config.json" "$DATA/plugin.sqlite3" "$PD/data/config.json" "$DATA/config.json" quote_fees_enabled connection_quote_full_enabled` → `k:absent,s:absent,…` for both |
| pre2 | pre1 | asserted Python on `$U99/base.json` (F2, F3) | `prods109` (FWN109, as drafted) → `kitfound=2 wh=1:0 fee=1 kits=2/2 cat=names` |
| pre2b | pre2 | `cat103 "$PD" …` (F6) | `ucat109` → `std=2:2:0:0 kept=0/1`; no answer kind `gate` |
| pre2c | pre3 | none (F7) | `kyc109` → `kyc=0:0:0:<n>` |
| pre3-0, pre3, pre3′ | pre4 | `fee-amount-now.sh` (F11) | `qw109 271828` → `st=o9 sts=o9 ks=same one=yes amt=same ref=eq`; again → nothing to do |
| pre4 | pre8 | none | pre0″'s reading again |
| pre5a, pre5 | pre6 | where `wb109` reads `table=absent`: `seedk109 "$BASE109" nd_make pre5-nd`, then **`seedk109 "$BASE109" settle109 pre5-nd '"for":"nd_make"'`** (F14; there is no op `nd_settle`) | ops `nd_make\|settle109`; `wb109` → `table=present claims=0 claimsall=0 ledgern=0 sql=same now=clock`; `kept109` 0 |
| pre5b | pre5 | 3767406's `seed_knowledge.php` (F15) | `kb109` → `TBC_REGULATORY=seed:same-base … FEE_REGULATORY=absent` |
| **pre6-0** | pre7 | read as found: `kvs109` for the two switches; `fuwin109` (F16 step 1) | recorded, whatever the chain left |
| **pre6a** | pre7 | `seedk109 "$BASE109" fu_age pre6-age '"beyond_h":48'`; where `kept=book`, `seedk109 "$BASE109" settle109 pre6-age '"for":"fu_age"'` (F16 step 2) | `win=0 openwin=0 approvedlive=0`; `fuwin109` → `win=0 cand=0 later=0 openwin=0 opendue=0 approvedlive=0 sql=same now=clock`; `kept109` 0 |
| **pre6b** | pre7 | on `$H109/fucopy` only: `fu_add` `pre6b-fu` (ago_h max + 48) → `read109 fu` through `$BASE109` and the pin → `fu_back`; `fu_add` `pre6b-in` (ago_h 30) → `rq109 fuwin` on the copy → `fu_back`; the copy removed (F16 steps 3–4) | base `threads=3 esc=3 due=0 outwin=3 ug=1 own=0 arity=3`; pin `threads=3 esc=0 due=3 outwin=3 ug=1 own=0 arity=4`; the copy's `fuwin` `win=1 cand=1`; `kept109` 0; `$RX109` in `$DATA`: 0 |
| **pre6c** | pre7 | 5.18.108's `set_config`: `followup_enabled 1`, `followup_auto_send 1`, each only where the chain's is not on (F16 step 5) | each `  <key> = 1` once; `places109 … followup_enabled followup_auto_send` → `k:v1,s:v1` |
| **pre6d** | pre7 | master's pass with the four follow-up jobs due, in followup_send's hours (F16 step 6) | `RUN` for each; `evo_calls` unchanged; `fuwin109` `cand=0 opendue=0 approvedlive=0` |
| pre7 | — (MAP-rehearse pre7) | none | the RH107SECRET- text |
| pre8 | pre9 | none | `$RX109` in `$DATA`, `$PD/data`, `$RECS`, `$U99`: 0 — fu_add never wrote the live book |
| pre9 | — (MAP-rehearse pre9) | none | `plans109` (`plans108`) as 108-pre8 left them, with O15's two |
| pre10 | pre10 | PERSONA (F25) | — |
| pre11, 11e, 11f | pre11 | 5.18.109 `--check` | FW-G1 (a)–(d), **FW-N1 1:1 in capitals**, WB-N1 none, MG-G1 absent; `req109 … products` / `service-plans` as a 5.18.108 `--check` asks |
| pre12 | pre12 | `snap109` | `kept109` 0 at S0 |

---

## 5. What rehearse.sh must call or change, per piece (MAP-seed §5), as it touches this layer

**Accepted as drafted** (round 1 asked for changes that were not needed; each works with these readers as they stand):
`wb109` passing `"$(fnow104)"` and `"$DEPLOY109"` (a byte-identical copy of the script: `sql=same` reads the same);
`kb109` passing `"$H109/basekb/$P"` (`kb_seed` joins `tools/knowledge_seed.json` onto a plugin root) and
`"$(pinroot109)"`; `prods109` and `kyc109` passing `"$FWN109"` (`cat=names`: one spelling per item, which is the one
`kyc_add` writes); `ucat109 … "${PRODIDS109:--}"`; `uplans109 … plans108`; `ureq109 … service-plans` (with or without the
slash); `read109 fu` through `"$BASE109"` (a 3767406 tree — no `ref/base` tree is needed); the copy built inline at
`$H109/fucopy` (no `cpy109` needed); no `kb-base.json` (nobody makes one, nobody needs one). Comment only:
`logmig109`'s fields are `ok092= partial092= warning092= ok093= partial093= warning093= w071= pcause093= mk= mkt= size=
okoff092= okoff093= paroff093= owner= lines=` (no `trim=`).

**Substantive — what rehearse.sh must call:**
1. **`settle109`, never `nd_settle`** (the decision: the seed's names bind): pre5a calls
   `seedk109 "$BASE109" settle109 pre5-nd '"for":"nd_make"'` and expects the ops `nd_make|settle109`.
2. **F16 as decided (§3 F16, §4 pre6-0 … 6d):** `fu_age` + `settle109 {"for":"fu_age"}` before the switches go on; F16's
   threads and the window control on `$H109/fucopy` only; the switches on by 5.18.108's own `set_config`; the control
   after master's pass. Wrapper **to add**:
   `fuwin109() { rq109 fuwin "${1:-$DATA}/plugin.sqlite3" "$(fnow104)" "${FUMAX109:--}" "$BASE109"; }` (`FUMAX109` as
   pre6b reads it; `-` = the scan's own default read from its text).
3. **`rq109 places109`** where a case reads a key's class in k, s, p and d (`KEY=k:…,s:…,p:…,d:…`; the Python mode was
   `keys109` in round 1 and is renamed: the shell function `keys109 [K-FILE]` of `work/partD.sh` keeps its name and its
   own form, `<key>:<p><d><k><s>` with `-`/`x`/`?`, for the eight new keys). Each F-row below says which form its
   expectation is written in.
4. **Refusals matched by code** (§1): e.g. F14's ledger-off case greps `(wbadd:ledger:off)`, F28 greps
   `(bootsafe:apply:093_price_hi_lead_ask.sql)`.
5. **0d:** the three helpers parse (`php -l`, `ast.parse`), no `__pycache__` beside them — as `work/partA.sh:206–210`
   does. (A stale `__pycache__/rh109q.cpython-311.pyc` from round 1 was in this folder; it is removed.)
6. **infra h:** the H12 proof in **both** shapes before any case that needs it: stray gates H12 (`H12OK109`, as drafted);
   trigger gates F17b/F17c (`H12TRG109`, to add) — `read109 h12proof … trigger` → `h12=ok shape=trigger … sc=missing
   objects=5/5 keep=- kept_repair=rolledback standing=REPAIRABLE repair=WHOLE`.
7. **infra m (cleanup109):** `stray093_undo` where `idx_wph_conv` is a TABLE (never an index: the undo refuses to touch
   093's own); `p093trg_undo` where `rh109_p093` stands (and `LEFT109` lists the trigger); `$H109/fucopy` and the h12p
   folders removed; then `kept109` = 0.
8. **infra n:** the readers' controls (F1), plus `fuwin`'s: on S0 `sql=same now=clock`, and on the copy the in-window
   thread found (F16 step 4).
9. **snap109/reset109:** the repair's backups counted and moved (FX-7); `kept109` 0 at S0 (pre5a and pre6a settle their
   plants with `settle109`; nothing else is ever settled).
10. **109-0 (chain2 reuse, the decision):** the assertions, measured now and re-measured at the record's commit:
    - **CH-1** `git diff --name-only 6cbd536 <record commit> -- scripts/deploy-hybrid.sh scripts/deploy-5.18.9[3-9].sh scripts/deploy-5.18.10[0-7].sh scripts/harness/deploy-5.18.9[3-9]/ scripts/harness/deploy-5.18.10[0-7]/`
      is empty (measured: empty at HEAD);
    - **CH-2** `git diff --name-only 6cbd536 <record commit> -- $P/` is exactly
      `$P/ucrm_pdf_templates/quotation_uganda/template.html.twig` (measured);
    - **CH-3** no file of CH-1's set names `ucrm_pdf_templates` or `template.html.twig` (grep: 0, measured), nor the
      basename of any file `git diff --name-only 6cbd536 <record> -- scripts/` lists outside `scripts/harness/` (measured:
      none — `scripts/lib/ai_check.php` is read only by `dnb-ai-check.sh`, which no chain file names);
    - **CH-4** installs come from commits: `install_commit` is `git -C "$REPO" archive "$1:$P"` (H93:305–309), and
      **each `scripts/deploy-5.18.N.sh` (N = 93 … 107) holds exactly four `checkout -q` lines — two forward,
      `"$EXPECTED_PLUGIN_COMMIT"` and `"$BASELINE_COMMIT"`, and two returns, `"$ref"` and `"$DEPLOY_REF"` — and runs
      `bash "$REPO/scripts/deploy-hybrid.sh"` exactly twice, each in the function of, and right after, a forward checkout
      of a pinned commit**; the deploy's forward checkout is inside `if [ -n "$PIN_CHECKOUT" ]`, and each script assigns
      `PIN_CHECKOUT=1` exactly once, at the top level (FS-12). **Control:** over the fifteen, `checkout -q` lines total
      **60**, forward 30, returns 30, executed deploy-hybrid lines 30;
    - controls: CH-1's diff over `scripts/harness/deploy-5.18.108/` is non-empty; CH-3's grep finds `deploy-hybrid.sh`
      in the same set.

---

## 6. Ops and readers, at a glance

**rh109-seed.php** — carried: `store_keys109`, `setk109`, `ledger092`, `cq_add`, `whlog_add`, `sc_add` (each with its
undo/back). New: `taxtext109`, `ledger093`, `p093trg`, `stray093`, `mlog_add`, `mlog_pad` (`{"over":n}`, round 2),
`mlog_back`, `wb_add`, `wb_drop`, `wb_back`, `nd_make`, `nd_back`, `kyc_add`, `kyc_back`, `fu_add` (a copy only, round 2),
`fu_back`, **`fu_age`, `fu_age_back`** (round 2), `kb_edit`, `kb_back`, `settle109` (`{"for":"nd_make"|"fu_age"}`). There
is no `nd_settle`. Every op takes `keep` and `tag`; the field rules are in the file's header.

**rh109q.py** — `verbs109`, `ledger`, `ledgerx`, `logmig`, `sched`, `evstat`, `bookdig`, `plans109` (`plans108`),
`req109`, `blocks109`, `prods109`, `ucat109`, `kyc109`, `wb109`, `kb109`, `qw109`, `sentences109`, `mg093r`,
**`places109`** (round 1's `keys109`, renamed), **`fuwin`** (round 2).

**rh109-read.php** — `fu`, `wbshow`, `sentences`, `h12proof` (`stray` and `trigger`).

---

## 7. The engineering decisions, as this layer applies them

| Decision | Here |
|---|---|
| S108H :972 and :4500 re-pointed to `3302c88` in the 109 cut only | rehearse.sh's cut (FX-1's E2, E3); nothing in these files reads 108's harness. 5.18.108's own harness is unchanged. |
| 109-pre clears Part QF's two switches with 5.18.108's own `set_config --clear` (full first); `'0'` present kept as a variant | pre1 (§4); F5a plants `'0'` in k and s through `setk109`; `places109` reads `absent` / `v0`. |
| H12's real PARTIAL accepted only after its in-memory proof — its own step, not run now | `rh109-read.php h12proof` (F17), **both shapes, each its own gate**: stray → H12, trigger → F17b/F17c. |
| The stand-in web's boot line vs the H9 redirect point, measured | FS-5: boot first (H93:234 before :275). N17a = `.redirect109` alone; N17b = `.noboot109` (a 503, no boot). |
| Part 2 runs twice (development, then the record) | Part 2 runs 108's sections with rh108-seed.php and rh108q.py, unchanged; nothing here is in it. These files enter at part 3 (109-0d). The development mode (`RH109_MODE=dev`, the interim script by path and sha256) touches nothing here: no reader of this layer reads the script but `verbs109` and `wb109`, which take the script they are given. |
| Chain2 reused as part 1 only if 109-0 asserts from Git that no 93–107 stage reads the working tree's plugin files | §5 item 10, CH-1…CH-4, **CH-4 with four checkout lines per script (60 in all)**, measured at HEAD; re-measured at the record's commit. |
| Resuming puts the sandbox clock at the snapshot's reading plus 60 s | Every stamp these files write is the clock's (`time()` under the preload); `wb109` and `fuwin` take `fnow104` (now=clock); `fu_age`'s window is the clock's, and an aged stamp only grows older as the clock moves on. |
| Display variables: exactly 20; VB109_WANT measured on the final script | FS-9; `verbs109`'s `cmds=` lists 20 in text order, `FW_WORDING_CMD` first. In development and measuring runs the reading is "not yet measured" (the skeleton's rule); this reader is the same in every mode. |
| Seed: FX-9 as above | No plant: the clear is 5.18.108's tool; the `'0'` variant is `setk109`. |
| Seed: F17 — which way LK-CA2 counts a missing 093 `_schema_checks` row | FS-4: neither a 093 failure nor a FAIL — LK-CA2 reads `ok` ("unchanged" with no row; "one added, 6/6" with the stray's row). |
| Seed: F7 — S0 holds no such hardware-list row | pre2c plants nothing; `kyc_add` only as F7's variants. |
| **Round 2 — F16: S0 with both switches ON** | F16 and §4 pre6-0 … 6d: `fu_age` + `settle109`, readings by `fuwin` before and after, `fu_add` on a copy only (both its out-of-window threads and the in-window control), the switches on by 5.18.108's `set_config`, master's pass with the Evolution count unchanged. **The range-free reading:** the threads are planted where it does not look (the copy, removed), never excluded from it. |
| **Round 2 — the seed's names in the skeleton** | `settle109 {"for":"nd_make"}` (no `nd_settle`); hook names per §8. |
| **Round 2 — the keep discipline** | §1: `kept109` 0 after every undo; `mlog_back` always (F17a step 5); `fu_add` never settled; refusals before a keep keep nothing. |
| **Round 2 — `mlog_pad` measured at padding time** | `{"over":n}`; refused where the log is that long; the answer measured on the padded bytes; two rounds where the PARTIAL line lies after the cut; NOT ESTABLISHED without a line-writing boot (F17a). |
| **Round 2 — the bootSafe control case** | F28 (a, b, c and the control on the control). |
| **Round 2 — CH-4's four checkout lines** | FS-12; §5 item 10. |

**Round 1's check findings, each taken:**

| # | Finding | How |
|---|---|---|
| 0 | F16 settled fu_add's threads into the live book (range sweeps would fail) | `fu_add` refuses outside a copy (`fuadd:notcopy`); `settle109` no longer accepts `fu_add`; F16 uses the copy, removed in the step. |
| 1 | Switching the follow-ups on in the live book could send outside a run | Superseded by the round-2 decision (S0 has them on): made safe by `fu_age` + `settle109`, read by `fuwin`, with the control after master's pass (F16). Not "never switch on". |
| 2 | `nd_settle` does not exist | Kept the seed's name: `settle109 {"for":"nd_make"}`; §4 pre5a, §5 item 1. |
| 3 | No bootSafe control case; refusal text changed by the exit path | F28; every bootSafe refusal carries `(bootsafe:apply:<file>)` / `(bootsafe:warn:<file>)`. |
| 4 | F17a's halving depends on the log's real size; drop/keep printed when nothing halves | `mlog_pad {"over":n}` measured at padding time; `-` when not over the limit; F17a's preconditions, two rounds, NOT ESTABLISHED without 071's line. |
| 5 | F17a left the mlog keep | Always `mlog_back` before `reset109` (F17a step 5), `since=moved` accepted. |
| 6 | CH-4 counted three checkout lines | Four per script, 60 in all, measured (FS-12, §5). |
| 7 | `ledger=off` read `ledgeroff` | Codes: `(wbadd:ledger:off)`, `(wbadd:ledger:notable)`, `(wbadd:ledger:recorded:<n>:<m>)` (F14). |
| 8 | wb_add said fixture 0 after rewriting `sent_at` | `fixture` is 1 whenever a claim was written. |
| 9 | The report's F16 reading contradicted the register | Restated: pin `threads=3 esc=0 due=3 outwin=3 ug=1 own=0 arity=4`; base `esc=3 due=0 outwin=3 arity=3`. |
| 10 | §4 numbered unlike the rehearse draft | §4 re-keyed to partG's labels with a MAP-seed column; §8 row added. |
| 11 | `keys109` named two readers | Python mode renamed `places109`; partD's shell `keys109` unchanged; each F-row names its form. |
| 12 | Needless wrapper changes requested | Marked accepted as drafted (§5); only the substantive requests remain. |
| 13 | F17b/F17c had no proof gate | The trigger shape's proof gates them (`H12TRG109`, to add); otherwise not run, one explicit FAIL. |

## 8. The two maps differ — how this draft resolves each

| Point | MAP-seed | MAP-rehearse | Here |
|---|---|---|---|
| H12's plant and hook | `.p093touch` → `p093trg` (sc missing) | §3.3 `.part093touch109` → `stray093` (6/6), `.part093keep109` | **MAP-rehearse §3.3 followed, as the later amendment.** Both maps were committed together (3d9be04, 27 Dec), but MAP-rehearse's open question 3 on exactly this hook was decided afterwards ("H12's real PARTIAL accepted only after its in-memory proof"), which makes §3.3's H12 the binding text. MAP-seed's `p093trg` stays as F17c, a `hold109` action (no hook of its own). |
| H13, H14 | `.o093touch[=comment\|shape]` (F18), `.noowner109` (F23) | `.mgread109`, `.mg093read109` (F20 b, c) | **MAP-seed's names win** (the rule: no later amendment covers these). Different hooks for different purposes under colliding numbers; the names bind, the numbers do not. F20 (b) and (c) follow MAP-seed's means (a lock-holder; 017 at mode 000, kept by `pk109`); MAP-rehearse's two docker hooks are not this layer's and need no seed op. |
| 109-pre's numbering | pre0, 0d, 0q, 1 … 12 (§6) | pre0 … 12, other meanings (§5) | Keyed to the rehearse draft's own labels (partG: pre0 … 12 with 0d, 2b, 2c, 5a, 5b, 6b; round 2 adds 6-0, 6a, 6c, 6d), with a MAP-seed column (§4). |
| The follow-up switches at S0 | on, "only where the chain differs" | noted as found | **The round-2 decision:** on, after `fu_age` (F16). |
| The fee's price | 271,828; F2c 314,159 | 123,456; N21 234,567 | MAP-seed's; AMOUNTS109 must hold whichever rehearse.sh plants (and 61,803, the withheld product's). |
| 094's ledger row | `094_a_later_file.sql` | `094_rh109.sql` | The repair harness's `094_a_later_file.sql`. |
| Support product kept off | `cat103` hidden | `rh109-seed keepoff_add` | `cat103` (the release's writer); no seed op. |
| "093 in another shape" (N3e) and "the column alone" (N3f) | — | named | `ledger093 coltype`, `ledger093 colonly`. |
| `rh109q keys` | — | named | `places109` (round 1's `keys109`, renamed for the clash with partD's shell function). |
| `mg093r`'s reference | `executescript` | — | The runner's own split, ported (FS-1). |

## 9. Not done here

- Nothing was run: the drafts are syntax-checked only (`php -l` on PHP 8.3.6; `py_compile` into a scratch folder; PHP 7.4
  syntax kept by reading — no `match`, nullsafe, union types, named arguments, `str_contains`, or `isset()` on a
  constant). Every expected line above is a reading to be measured in the development trial, never a typed value; where
  a run reads otherwise, the case is a finding.
- The SQLite error text for H12's stray (`there is already a table named idx_wph_conv`) and for the trigger (`rh109
  planted partial` within PDO's message) is what `h12proof` asserts; it was not executed here.
- `fu_age` has not met the chain's real book: how many conversations it ages, and whether any stamp is not of the
  release's form (`fuage:unparsed`), are the development trial's first reading. Its effect on the other readers of
  `last_customer_at` (wa_watchdog, AlertService, OfferAudience) is recorded, not measured.
- Whether the chain keeps 071's checksum mismatch (so that a boot writes a line, F17a) is unmeasured; F17a says NOT
  ESTABLISHED where it does not.
- rehearse.sh's own pieces (hooks, typist, sweeps, steps, the pre6 split, `fuwin109`, `H12TRG109`) are the other half's;
  §5 lists what they call.
