# The 5.18.109 rehearsal's fixtures — what builds each, where it starts, what reads it, and what rehearse.sh calls

Drafts in this folder (none run; syntax checks only: `php -l`, `python3 -m py_compile` into a scratch folder):

- `rh109-seed.php` — the plants and their undos (MAP-seed §3), rh108-seed.php carried op by op.
- `rh109q.py` — the Python readers (MAP-seed §4), rh108q.py carried mode by mode, plus the new readers.
- `rh109-read.php` — the read-only PHP readers (MAP-seed §4) and H12's proof.

Abbreviations as MAP-seed.md: B109 = the interim build `…/scratchpad/d109/full1.sh` (sha256 `ca28f68f…6221`), H108 =
`scripts/harness/deploy-5.18.108/rehearse.sh`, pin = `d8aa5ce`, base = `3767406`. The wrapper names below are the
skeleton's (`rehearse.sh` beside this folder, assembled from `work/part*.sh`): `seed109`, `seedk109`, `sd109`, `seedcode109`,
`read109`, `q109`, `rq109`, `pinroot109`, `pin093_109`, `KEEP109`, `H109`, `kept109`, and `BASE109` = `$H109/base109/$P`, a
3767406 tree. **Round 4: every line this file cites is re-read in the FINAL round-4 skeleton** — `rehearse.sh` sha256
`e898f57d…cee6b0`, 3,694 lines; `work/partA.sh` `e8bbb270…`, `work/partD.sh` `43bfc36a…`, `work/partF.sh` `31ea3afd…` — and
every wrapper, helper and check it names is built there: nothing here is marked "to change" any more. What this half still
asks of the skeleton after round 4 is §5's last list, the interface of this half's round-4 readers.

**Round 2.** This revision applies the round-2 decisions (F16 with the switches ON at S0, the keep discipline, `mlog_pad`
measured at padding time, the never-boot-by-accident control case, CH-4's four checkout lines, the seed's names in the
skeleton) and every finding of round 1's check (§7, last table, says how each was taken).

**Round 3.** The round-3 decisions as this layer applies them — F16's consequence (the follow-ups stay ON from S0, so every
case after S0 is bound by a per-case rule, F16; 109-10's Evolution reading counts what those cases assert), no file of a
step's under `/tmp` (§1), and the keep's own record (every keep names its data folder; nd_make and fu_age put the book back
themselves on a refusal) — and every item of round 2's check on this half (§7, the round-2 table).

**Round 4 (the last paper round: the development trial of part 2 and 109.0 comes next).** The round-4 decisions as this
layer applies them — a step's `/tmp` entries (§1: the snapshot carries only what devsnap109 is told; this layer makes none of
its own, and SQLite's `etilqs_*` is a step's own name); pre6d COUNTS `FollowUpService::expireStale` instead of assuming it
away (FS-18; F16 step 6: `rh109q.py fuwin`'s new `expire=`, with `expireappr=` and `closable=` beside it); pre5a's and
pre6a's refusal branches in the seed's interface order (F14; F16 step 2); option (c) asserts its follow-up rows SENT
(`rh109q.py fusent`, F16); a case that posts to the stand-in's webhook declares its reply with `evoout109` (F16) — and every
item of round 3's check on this half (§7, the round-3 table): coded refusals on every path a case reads (`(fuage:failed)`,
`(keep:notone)`), `nd_back` after a failed self-back, what follows a (c) send, the hooks' `TMPDIR`, FS-17's and FS-12's
words, one printed form for hours in every reader (FS-19), and every citation and label of the final skeleton (§4). Where a
mechanism stays doubtful it is made to fail LOUDLY and early (a refusal by code, an `unread`, a `differs`), never to pass.

Fictitious data only: numbers `+2567001090NN`, the mark `RH109SECRET-`, product ids 1091–1096, amounts UGX 271,828,
314,159 and 61,803. No product, plan or person is named in any draft: the catalogue's names are read from the pin tree
in memory.

---

## 1. How rehearse.sh runs the three files

| File | Run as | Environment | Wrapper |
|---|---|---|---|
| `rh109-seed.php ROOT DATA OPS` | uid 1000 (`setpriv`), cwd `$H109/v` | `DN_VAULT_FILE` (the sandbox copy, as `seed108`), `RH109_RANGE=2567001090`, the clock (`LD_PRELOAD`, `RH104_CLOCK_FILE`), `TMPDIR="$H109/v"` (`rehearse.sh:1336`); stderr to `$H109/v/seed.err` (`:1337`); `RH109_PIN_ROOT` optional — unset, the seed reads `$H109/pin/dishnet-hybrid-sudan` (the file's own folder + `pin/…`), which `work/partD.sh:140` unpacks from Git and chowns to 1000 | `seed109 ROOT OPS [DATA]` (`rehearse.sh:1329–1340`; `none(…)` at `:1339`), `seedk109 ROOT OP TAG [FIELDS]` (`:1346`), `sd109` (`:1341`), `seedcode109` (`:1345`) |
| `rh109-read.php MODE …` | uid 1000, cwd `$H109/v`, the clock | `TMPDIR="$H109/v"` (`rehearse.sh:1348`); for `wbshow`: `PATH`, `LD_PRELOAD`, `RH104_CLOCK_FILE` are passed on to the tool; `fu` takes an optional MAXAGE (`"$FUMAX109"`, the jobs' max age) | `read109` (`rehearse.sh:1347–1349`) |
| `rh109q.py MODE …` | root, `python3 -I` | none; `qw109` finds the pin tree beside itself by default | `q109` (`rehearse.sh:1253`), `rq109` (`:1257`: the book checkpointed first; `unread` on failure) |

**The three hooks that run the seed directly** (`touch109h12.hook` — `stray093` and `stray093_undo`, tag `h12`, root `$PD`;
`touch109sc.hook` — `sc_add`, tag `sc109touch`, root `$(pinroot109)`) bypass `seed109` and pass the same environment,
`TMPDIR="@H109@/v"` included (round 4: `rehearse.sh:2219`, `:2222`, `:2234`; `thook109` at `:2241` fills the placeholders, the
data folder passed literally, so their keeps are taken on the same `$DATA` the later `seedk109` undos name).

**A copy** (for `rh109-read.php fu`/`wbshow`, and the only place `fu_add` plants) is a folder in `$H109/` holding
`plugin.sqlite3` (a SQLite backup of the live book), `kyc_config.json` and `config.json` copied, and the marker file
`.rh109-copy`; every file owned by uid 1000. pre6b builds one inline at `$H109/fucopy` (`rehearse.sh:3211–3222`: a Python
backup of the checkpointed book, the two files copied, the marker, `chown -R 1000:1000`, mode 700) — accepted as drafted
(no `cpy109` helper exists or is needed). Without the marker the reader refuses (exit 2) and `fu_add` refuses
(`fuadd:notcopy`): neither ever touches the live data folder. No master pass, no range sweep and no snapshot reads
`$H109/fucopy`, and the step removes it before it ends.

**Keep discipline (binding).** Every seed op takes `keep` (`$KEEP109`) and `tag`. **After every case's undo, `kept109`
reads 0 — no exception and no "only where the case needs it".** A plant whose state a run consumed (a deploy, a rollback,
a repair, a halving, a boot) is still undone before `reset109`: its answer then says `since=moved`, never a refusal —
except `stray093_undo`/`p093trg_undo`, which drop exactly their one object and assert the rest across the DROP. A
refusal *before* an op keeps anything keeps nothing (the codes below say which); a refusal *after* it leaves the keep,
which that op's own undo clears (`since=already`) — **except `nd_make` and `fu_age` (round 3), the two plants of S0, which
on a refusal after their keep put the book back themselves and keep nothing** (the message says "the book put back as
kept, nothing kept" or "the book unchanged, nothing kept" after its code; "could NOT be put back: fu_age_back <tag> clears
it" in the one case where the put-back itself failed). The only plants made part of S0 are `nd_make` and `fu_age` at
109-pre, each by `settle109` (its keep taken away after its state is asserted) — never by leaving a keep behind.

**What `kept109` counts (round 3).** `kept109` (`rehearse.sh:1290`, `find "$KEEP109" -mindepth 1 | wc -l`) counts FILES.
Every answer now carries `kept_files` — how many files its tag holds in the keep after the op — so a case that expects a
keep to stand reads `kept109` = the sum of `kept_files` over the tags still kept, never a number typed from this table:
a book keep is three files (`.db`, `.meta`, `.after`; the kept copy made rollback-journal, so no `-wal`/`-shm` ever
stands beside it — FS-16), a `setk109`/`taxtext109` keep four (`.meta`, `.k`, `.s`, `.after`, one fewer for a place that
was absent), a file keep (`mlog_*`, `whlog_add`) three (`.orig` only where the file existed), `store_keys109` and
`sc_add` three, `p093trg`/`stray093` two (`.meta`, `.after`). Every undo answers `kept_files=0`.

**A keep belongs to one data folder (round 3).** Every keep records the real path of the data folder it was taken from;
every undo, `settle109` included, refuses another folder with `(keep:otherdata)` before it puts anything back. `fu_back`
also refuses a folder without the marker, `(fuback:notcopy)`, as `fu_add` does. So `fu_back pre6b-fu` given the live
data folder by mistake changes nothing.

**A boot by an accepted `setk109`/`taxtext109` writes migration.log (round 3).** Their mirror boots the code root's store,
whose runner appends one WARNING line per mismatched file (`boot_warnings`, 071's where the chain keeps it) — and may halve
the log if it stands over 262,144 bytes. Their undo puts k and s back, **never the log**; the answer's `mlog=` says how the
boot left it (`same`, `added:<n>`, `halved`, `moved`). A case that reads `logmig109` or the log's size after one either
reads them first, or wraps the op in `mlog_pad`/`mlog_back`'s keep; `reset109` restores the log (pre12's snapshot holds it).

**No file of this layer under `/tmp` (rounds 3 and 4, the decisions on a step's temporary files).** None of the three
helpers writes under `/tmp`: `rh109-seed.php` replaces a file through a sibling in its own folder and renames it, and its
euid fallback (no `posix`) reads `/proc/self/status`; `seed109`'s stderr and vault copy are `$H109/v/seed.err` and
`seed-vault.json` (`rehearse.sh:1330–1338`); `rh109-read.php` writes only in h12proof's own DIR under `$H109` (its `TMPDIR`
set to that DIR, for itself and the repair it runs — the repair's to its book's folder), and runs `sales_followup.php` with
`TMPDIR` = the copy; `rh109q.py` writes nothing (`mode=ro`, `query_only`). Every PHP run of this layer — `seed109`
(`:1336`), `read109` (`:1348`) and the three hooks (`:2219`, `:2222`, `:2234`, round 4) — has `TMPDIR="$H109/v"`, so even
SQLite's own temporary files stand in the sandbox. The Python readers run as root with no `TMPDIR`: SQLite opens any
temporary file it needs already unlinked, so none stands in `/tmp`; one that outlived its process would be named
`etilqs_*`, a name the step's own processes give (`devres109.sh:104`, `DR109_TMPOWN`). **Round 4's rule, as it binds this
layer:** a step's snapshot carries only `$SB` and its start snapshot's own entries (`devsnap109.sh`'s `tmprule109`); an
entry made in `/tmp` during the step is removed at the step's EXIT where it is provably the step's own (its owner root or
the book's, made since the step began, a name `DR109_TMPOWN` lists, held open by nothing) and is otherwise ONE FAIL naming
it at the boundary — so a helper of this layer that ever wrote under `/tmp` would surface by name at the first step that
did it, never ride into a snapshot.

**Answers.** One line of JSON (`sd109 JSON KEY` reads a field): `op`, `fixture`, `places`, `kept`, `what`, `kept_files`
(round 3), then the op's counts. Exit 2: refused before anything was opened. Exit 3: refused after N ops.

**Refusals are matched by their code, never their prose.** The seed writes `refused after N: <Class> <message>` to
stderr with the message lowercased and stripped to `[a-z0-9_ :.()-]`; `seed109` then keeps the first 160 bytes of
`$H109/v/seed.err` with every other byte made `_`, inside `none(…)`. So the prose a case might match is changed twice.
Every refusal a case relies on carries a code in parentheses straight after the op's name, which survives both
strippings and lies inside the 160 bytes. **The complete list (round 4; the seed's header carries the same — 33
codes in 12 families, every family one `seedcode109`'s pattern names, `rehearse.sh:1345`):**
`(bootsafe:apply:<file>)`, `(bootsafe:warn:<file>)`, `(bootsafe:noledger)`, `(bootsafe:nomigrations)`,
`(bootsafe:unread:<file>)`, `(wbadd:ledger:off)`, `(wbadd:ledger:notable)`, `(wbadd:ledger:recorded:<n>:<m>)`,
`(fuadd:notcopy)`, `(fuadd:edge:<h>:<max>)`, `(fuback:notcopy)`, `(fuage:unparsed)`, `(fuage:notug)`, `(fuage:maxage)`,
`(fuage:notable)`, `(fuage:phone:<nn>:0)`, `(fuage:others:<n>)`, `(fuage:notinwin:<n>)`, `(fuage:notmoved)`,
`(fuage:notaged:<w>:<ow>:<al>:<n>)`, **`(fuage:failed)`** (round 4), `(nd:notmade)`, `(mlogpad:long:<size>)`,
`(mlog:notlines)`, `(ledger093:notwhole)`, `(ledger093:notabsent)`, `(p093:inledger)`, `(settle:for)`, `(settle:nd)`,
`(settle:fuage:<w>:<ow>:<al>)`, `(keep:kept)`, **`(keep:notone)`** (round 4), `(keep:otherdata)`. Refused BEFORE their op
keeps anything: every `bootsafe:`, `wbadd:ledger:off`/`notable`, `fuadd:`, `fuback:`, `fuage:` but
`notmoved`/`notaged`/`failed`, `mlogpad:`, `mlog:`, `ledger093:`, `p093:`, `keep:kept`, `keep:notone`. Refused AFTER the
keep: `wbadd:ledger:recorded` (then `wb_back` clears it), and `fuage:notmoved`, `fuage:notaged`, `fuage:failed`,
`nd:notmade` (which put the book back themselves, above). Refused by an undo or a settle, leaving the plant's keep as it
stood: `keep:otherdata`, `fuback:notcopy` (nothing put back) and `settle:` (the plant's own undo — `nd_back`, `fu_age_back`
— then clears it). A case greps `none(` and the code in the wrapper's answer (or in `$H109/v/seed.err`); `seedcode109` reads
`family:word`, and a refusal with none reads `refused:nocode` in the skeleton's branches — itself a finding.

**No code-less refusal on a path a case reads (round 4, round 3's check).** Three paths could refuse without one: anything
other than the explicit throws inside nd_make's and fu_age's self-put-back blocks (a `PDOException` such as `SQLITE_BUSY`
at `beginTransaction` or an `UPDATE`, a `TypeError` or an exception from `NotificationService`), and the book keep's own
failure. Now nd_make's carries `(nd:notmade)` and fu_age's `(fuage:failed)` in front of any message that holds no code of
its own (the put-back's words after it, as before), and the book keep's refusal carries `(keep:notone)` — "the backup did
not complete as one rollback-journal file", and anything else that throws while it keeps (the SQLite3 extension, the copy's
own read, the `.meta` write) — having first taken away the keep's own `.db` and journals (and a `.meta` only where it began
writing one), so `(keep:notone)` keeps nothing. The test "holds a code" is `rh109_coded()`, the same twelve families.

---

## 2. Findings measured while drafting (they bind the fixtures)

| # | Finding | Evidence | What it changes |
|---|---|---|---|
| **FS-1** | **MAP-seed §4's `mg093r` "with executescript" would read every 093 object `differs`.** 093's `CREATE TABLE wa_price_hi` carries `--` comments inside its column list; the runner strips comments before it executes each statement (`MigrationRunner::splitStatements` → `stripComments`), and SQLite stores the executed text in `sqlite_master.sql`. `executescript` passes the comments through. | pin `migrations/093_price_hi_lead_ask.sql` (column notes); pin `lib/MigrationRunner.php:92–163`, `:218`. | `rh109q.py mg093r` ports `stripComments` and `splitStatements` and executes statement by statement, as the script's own `mg093` (B109:7122–7161) and `scripts/repair-093.php`'s `reference()` do. |
| **FS-2** | **The revived thread's inbound row must NOT carry the UCC sentence.** The pin's `ugandaText` strips the fixed sentences from OUTBOUND rows only ("An inbound row stays whole"); an inbound "UCC" escalates under both roots, so the pin would read `due=0`. | pin `lib/FollowUpPolicy.php:101`, `:119`; `lib/EmailReplyPolicy.php:113` (`'ucc'`). | `fu_add`: the customer's question carries no escalation word (checked); the assistant's reply carries `QuoteTaxLine::LEGACY[0]` (checked to escalate under the whole-text scan — the control). MAP-seed §3's "an inbound row and the assistant's last outbound row carry …" is read as "a thread of an inbound row, and the assistant's reply carrying …". |
| **FS-3** | **The four follow-up jobs, measured: on Uganda nothing whose customer last wrote beyond `followup_max_age_hours` is opened, drafted or sent.** `followup_scan` opens a follow-up only where `c.last_customer_at >= now − followup_max_age_hours` (default 336) and `<= now − SCHEDULE[1]` (24 h); `followup_run`'s `due()` on Uganda skips an open row whose own copy of `last_customer_at` is older (`staleBefore`); `followup_send` closes an approved enquiry draft `expired` when its conversation's `last_customer_at` is older, before any send; `followup_close` expires such open rows. `fu_add` writes conversations and messages only, never a `followups` row. 3767406 and the pin are identical here (`git diff` over the scan, the sender, the close and `FollowUpService`: empty; `followup_run` differs in two lines, threadText's fourth argument). | pin `cron/followup_scan.php:61`, `:115`, `:120` (the candidate SQL); `lib/FollowUpService.php:173–196` (`due()`), `:198–203` (`staleBefore`), `:546–558` (`approvedDrafts`); `cron/followup_send.php:48`, `:89`, `:122`, `:208–212`; `cron/followup_close.php:33`. | **Round-2 decision (F16):** S0 runs `followup_enabled` and `followup_auto_send` ON, as production does (RD14). Before 109-pre turns them on, `fu_age` ages out every conversation the chain left inside the window or newer, and every open enquiry follow-up's copy — so on Uganda master's pass has nothing to open, draft or send; `settle109` makes that S0. `fu_add` plants on a copy alone (`fuadd:notcopy` elsewhere), out of the window (`ago_h` ≥ max + 24) for F16's reading and inside it (`ago_h` ≤ max − 1, round 3) for the window reader's positive control — the band between refused (`fuadd:edge`). |
| **FS-4** | **LK-CA2 never counts H12 as a 093 failure or a FAIL.** `lk_rows_judge`: stray shape — 093's self-check adds exactly `093_price_hi_lead_ask.sql:6/6` where MG-G1 read 093 absent → `ok "… but one added …"` (B109:8864); trigger shape — no row is added → `ok "every _schema_checks row unchanged"` (B109:8863). LK-CA2 uses `ok`/`bad` only, never `bad093`. | B109:8847–8870 (`lk_rows_judge`), :8872–8879 (`lk_ca2`), :7655 (`lkrows`' `sc=` form). | F17's verdict is **PASSED — 093 NOT WHOLE, exit 0** (where nothing else fails): its 093 failures are MG-CA1's (`bad093`, B109:9910, `rp=fix`) and MG-CA2's (`bad093`, B109:9960: a first deploy's own run with MG-CA1 not whole). The open question (MAP-seed §9 Q5) is answered: neither. |
| **FS-5** | **The stand-in web boots the store BEFORE the H9 redirect point.** Its public.php: the head, 107's three pre-boot lines (probes and `.noboot107`), then the boot `$store = SqliteStore::create($dataDir);`, then every `$spend` hook, then `$page = $_GET['page'] ?? '';`, before which every release's redirect hook is inserted. | H93:234 (boot), :236 (`$spend`), :275 (`$page`); H107:448–461 (`.noboot107` before the boot); H108:1501 (`.redirect108` before `$page`). | **N17a / F21 "after 093's boot":** `.redirect109` alone — V1's GET boots the installed 5.18.109 store (093 applied), then answers 302. **N17b / F21 "before 093's boot":** `.noboot109` (H1′, before the boot) armed at the DEPLOY hold — V1's GET answers 503 with no boot, so the rollback runs with 093 unapplied; `.redirect109` is never reached (do not arm it; if armed, it is removed unspent and said). V1's failure line therefore reads the 503, not the 302. |
| **FS-6** | **Halving needs a write, and drops only what lies before the cut.** The runner halves `migration.log` only inside `log()`, only when the file is already OVER 262,144 bytes, by keeping `substr(…, 131072)` from the next newline on — and writes its own line in front of what it keeps, `'[' . date('Y-m-d H:i:s') . "] --- earlier entries trimmed ---\n"` (54 bytes); a boot that applies nothing and logs no WARNING writes no line. A line that starts before that cut is dropped; one after it survives the first halving, standing at P′ = P − cut + 54 (round 3: `mlog_pad`'s `paroff093_after`, measured from those same texts, never assumed). | pin `lib/MigrationRunner.php:294–320` (the trim line `:314`). | `mlog_pad {"over":n}` pads to 262,144 + n bytes **measured on the log's real size at padding time** (refused `mlogpad:long:<size>` where it is that long already) and reports, from the padded bytes, `cut=`, `paroff093=` and the PARTIAL/OK lines for 093 the cut drops and keeps (`-` where nothing would be halved). The boot that halves must write a line: 071's WARNING, where the chain keeps production's 071 mismatch (`ledgerx109 cks071` against the md5 of `$PD/migrations/071_dpo_payments.sql`); where it does not, F17a is NOT ESTABLISHED, never passed. Where the PARTIAL line lies after the cut, two rounds (F17a). |
| **FS-7** | **The base has no `QuoteTaxLine::LEGACY` or `KitTaxNote::LEGACY`.** | `git diff 3767406 d8aa5ce -- lib/QuoteTaxLine.php lib/KitTaxNote.php`. | The seed reads the pin's sentences from the pin tree in a child PHP process (never the code root's classes); `rh109q.py` reads them from the class files' text; `rh109-read.php sentences` and `rh109q.py sentences109` print the same sha line — each other's control. |
| **FS-8** | `NotificationService::dedupMark` answers **true on an error**; `WaSendBudget::recordNotify` writes **nothing, silently**, without `wa_send_ledger=on`, Uganda or `evo_instance_account`. | base `lib/NotificationService.php:3297–3309`; `lib/WaSendBudget.php:690–715`, `:416–440`. | `wb_add` reads each claim back and counts the ledger's winback rows before and after; it refuses — `(wbadd:ledger:off)`, `(wbadd:ledger:notable)`, `(wbadd:ledger:recorded:<n>:<m>)` — rather than trust either answer. |
| **FS-9** | **The display variables are exactly 20**: owner_cmds' 19 (B109:10548–10566) and `FW_WORDING_CMD` (B109:8280). HANDOFF's table sums to 20; partDV asserts the set equal to it, each once (`partDV.py:341–344`). | grep of `^\s*[A-Z][A-Z0-9_]*_CMD="` over B109 (the other nine `_CMD`s name no writer). | `verbs109`'s `cmds=` lists them **in text order: `FW_WORDING_CMD` first** (8280 < 10548), while `ctx["dv109"]["vars"]` puts it last. `VB109_WANT` is measured on the final script, never typed. |
| **FS-10** | **108's text rule would count nine 109 lines as runs.** Lines whose `note`/`bad093`/`stop` text names `fw-wording.sh` or `repair-093.sh` sit in case arms or after `then` (B109:9486, 9487, 9489, 9910, 9960–9962, 10052), and `RB_STAYS="…"` (B109:10382) assigns text naming `fw-wording.sh`. rb_var's prints are case arms (B109:10576–10583), as are EVU-G1's repairs (B109:8549–8551). | B109, the lines named. | `verbs109` judges each hit by the simple command it stands in (its word `echo printf note ok bad bad093 notyet stop hdr`, after a case pattern, `then`/`do`/`else` or `[ … ] \|\|`), at depth 0, inside quotes, in a pipeline that runs nothing (a descriptor's copy `>&2` allowed). A plain `NAME="…"` is assigned text; such names are tracked (`textvars=`) and must be printed only. |
| **FS-11** | **The repair's own `standing()` reads both H12 shapes as REPAIRABLE once the plant is gone,** and the stray kept as UNREPAIRABLE. Stray: `idx_wph_conv` absent → missing 1, `_schema_checks` 6/6 → REPAIRABLE; kept → `idx_wph_conv` present as a TABLE → "IN ANOTHER SHAPE" → UNREPAIRABLE. Trigger: `_schema_checks` row absent → REPAIRABLE (the trigger has another name; `standing()` never sees it); the repair's INSERT aborts while the trigger stands → rolled back. | `scripts/repair-093.php:88–150`, `:160–190`. | The proof (§3, F17) asserts each, by running the tool exactly as its wrapper does. |
| **FS-12** | **CH-4 is four checkout lines per deploy script, not three.** Each of `scripts/deploy-5.18.93.sh` … `107.sh` holds exactly four `checkout -q` lines: two forward — `"$EXPECTED_PLUGIN_COMMIT"` (the deploy, guarded by `if [ -n "$PIN_CHECKOUT" ]`, and `PIN_CHECKOUT=1` is assigned once, unconditionally, at the top level of each script) and `"$BASELINE_COMMIT"` (the rollback, unconditional) — and two returns, `"$ref"` and `"$DEPLOY_REF"`; 60 over the fifteen. Each script names `bash "$REPO/scripts/deploy-hybrid.sh"` on exactly **three** code lines (round 3, re-measured): **two executed deploys**, each one or two lines after its forward checkout in the same function, and **one `--check`**, `echo "  --check says:"; bash "$REPO/scripts/deploy-hybrid.sh" --check 2>&1 \| sed 's/^/     /'` (byte for byte: five spaces in the `sed`, round 4; `ch4rule109` matches the line only up to `--check`, `rehearse.sh:384–421`) — one line, the `--check` run after the echo on it. That `--check` installs nothing: deploy-hybrid.sh exits after printing at its line 102–106, having read only the existence of `$SRC/manifest.json` (the working tree's), the container's mount and record, and `git log -1 -- $PLUGIN` (Git's history, not the tree's files). 45 such lines over the fifteen: 30 deploys, 15 `--check`. | grep over the fifteen scripts at HEAD (e.g. `scripts/deploy-5.18.107.sh:13843` `BASELINE_COMMIT`, `:13844` deploy-hybrid, `:13846` `$ref`, `:13882` `EXPECTED_PLUGIN_COMMIT`, `:13884` deploy-hybrid, `:13890` `$DEPLOY_REF`; `:12122` `PIN_CHECKOUT=1`; the `--check` line `:12315`, and `deploy-5.18.93.sh:1207`); `scripts/deploy-hybrid.sh:70–106`. | §5 CH-4 is written with 4 checkout lines per script (60 in all) and 3 deploy-hybrid lines (2 deploys and 1 `--check`; 30 and 15), its control the totals. |
| **FS-13** | **Turning the follow-up switches on is safe on S0 only after the window is empty, and the shape of "empty" is three counts.** Conversations inside the window or newer (`win`), open enquiry follow-ups whose copy is not stale (`openwin`), approved enquiry drafts whose conversation is not stale (`approvedlive`). The chain ran 106 with `followup_enabled` on and planted approved drafts (H106 pre3b, 1k1), so none of the three can be assumed 0 at S0. | H106:926–940, :1294–1300; FS-3's lines. | `fu_age` and `settle109 {"for":"fu_age"}` assert all three 0 in PHP; `rh109q.py fuwin` reads them again in Python, with the scan's own candidate SQL (asserted to stand in `followup_scan.php`, `sql=same`) as `cand=`; its positive control is an in-window thread `fu_add` plants on a copy. |
| **FS-14** | **A refusal's words do not reach a case intact.** The seed's exit path lowercases and strips the message to `[a-z0-9_ :.()-]` (commas and `=` go: round 1's `ledger=off` read `ledgeroff`), and `seed109` keeps 160 bytes of stderr with other bytes made `_`. | `rh109-seed.php` exit path; `work/partD.sh` `seed109`. | Every refusal a case matches carries a code `(word:…)` straight after the op's name (§1). |
| **FS-15** | **The jobs read `followup_max_age_hours` through the INSTALLED root; round 2's seed and skeleton each read it another way.** `followup_scan`, `FollowUpService::due()`/`staleBefore()` and the sender read `(float)($config['followup_max_age_hours'] ?? 336)` from `PluginConfig::load($pluginRoot = $PD, $DATA)`: `$PD/data/config.json` (p), `$DATA/config.json` (d), `$DATA/kyc_config.json` (k), a later file winning a key; the vault holds no such key; a file the process cannot read is treated as absent. Round 2's seed read p from `$BASE109/data/config.json` (a Git tree's), the skeleton from k alone. | pin and 3767406 `cron/followup_scan.php:61`, `lib/FollowUpService.php:200`, `:208`; `lib/PluginConfig.php:53` (`load`), `:75` (`read`), `:82–91` (`files`), `:113–128` (`readJsonFile`); `lib/ConfigVault.php` `VAULT_KEYS` (no follow-up key, both commits). | **Round 3:** the seed's `fu_age`, `fu_add` and `settle109` take `"jobs_root":"$PD"` and read p from it, answering `max_age_h`, `max_from` (p, d, k or default), `max_unread`; `rh109q.py fumax KF PF DF ROOT` reads the same three files the same way (as the data folder's owner would, by mode bits) → `FUMAX109`, which `fuwin109` and `read109 fu` are given. F16 asserts the PHP and Python readings equal. **Round 4:** the scan's default is read from the jobs' own `cron/followup_scan.php` by fumax's pattern in all three readers (the seed through `jobs_root`, `read109 fu` through ROOT) — no reader of this layer types 336 any more; and the hours are printed in one form everywhere (FS-19). |
| **FS-16** | **A book keep was not a fixed number of files.** The live book is WAL (`SqliteStore`'s `PRAGMA journal_mode = WAL`); SQLite's backup copies its header, file format bytes 18–19 = 2, so the kept copy opened WAL on every later open and could leave `-wal`/`-shm` beside it — `kept109`, which counts files, could read 3, 4 or 5 for one book keep. | pin `lib/SqliteStore.php:153–175`; SQLite's file format (offsets 18–19) and its backup, which resets them only for a WAL destination. Reasoned from SQLite's source, **not measured** (nothing is run here). | **Round 3:** `$bookKeep` converts the copy on a fresh connection (read, then `PRAGMA journal_mode = DELETE`), reads bytes 18–19 back from the file (1 and 1) and refuses the keep — `keep: the backup did not complete as one rollback-journal file` — where they are not, or a `-wal`/`-shm` stands: a book keep is exactly three files, and every answer says `kept_files`. |
| **FS-17** | **No case of MAP-rehearse §6 brings an inbound message** — the one thing that makes a follow-up candidate once the switches are on. `last_customer_at` moves only on a `direction = 'in'` row; the seed's only message writers are `cq_add` (the assistant's rows, `direction` out) and `fu_add` (a copy alone); `whlog_add` writes `webhook_log.json`, never a conversation; no case of §6 posts to the stand-in's `evo_webhook.php` or runs any MESSAGE mode of `rh104-live.php` (its webhook, its inbound and outbound sends): `master104` runs its `schedule` mode only (`scripts/harness/deploy-5.18.104/rehearse.sh:1277`, round 4's correction of round 3's "runs `rh104-live.php`", which every master pass does) — MAP-rehearse's `webhook` hits are N1b's file and N18's late webhook records. | pin `lib/ConversationService.php:831–833`; MAP-rehearse §6 (grep `webhook`, `inbound`, `storeMessage`); this seed's `cq_add`, `fu_add`, `whlog_add`. | F16's per-case rule (round 3) names, case by case, why no case as mapped needs (a), (b) or (c), and binds any case build step 3 adds that does bring one. |
| **FS-18** | **pre6d's pass closes stale follow-ups — correct behaviour, so it is COUNTED, never assumed away (round 4).** On Uganda `followup_close` first runs its loop over `allOpen(200, 'enquiry')` (due_at order), closing a row whose conversation is gone (`cancelled`), whose customer wrote since (`replied`), whose conversation a colleague holds (`human_closed`), whose number opted out (`opted_out`) or whose attempts are spent with nothing armed (`exhausted`); then `FollowUpService::expireStale(staleBefore, 200, …)`: every open enquiry follow-up whose copy AND conversation last wrote before staleBefore closes `expired` (`cancelled` where the conversation is gone), oldest first, at most 200; its line is `[followup_close] closed=<the loop's> expired=<n>`, and none where both are 0. After `fu_age` every open enquiry copy and every conversation is stale (`109-pre6a'`: `openwin=0`, `win=0`), so expireStale selects every open enquiry row, up to 200. `close()` touches the row alone, never a draft, and `fuwin`'s `approved` counts approved drafts on OPEN rows — so an approved draft on a row that closes leaves the count (and the sender's list) with it. | 3767406 and the pin alike: `cron/followup_close.php:43–82` (the loop), `:88–95` (expireStale and its line); `lib/FollowUpService.php:218–239` (`expireStale`), `:394–411` (`close`: the row only), `:546–557` (`approvedDrafts`: `f.closed_at IS NULL`); `cron/followup_send.php:208–212` (a stale approved draft's row closed `expired`). Every query fragment `rh109q.py` relies on read from Git and found exactly once in each commit (round 4). | `rh109q.py fuwin` answers, under the pass's clock and max age, **`expire=`** (expireStale's own query — its four fragments asserted to stand once in ROOT's `FollowUpService.php`, its `200` and its `staleBefore($config, time())` call in ROOT's `followup_close.php`; `differs` otherwise, `absent` without the tables), **`expireappr=`** (approved enquiry drafts on exactly those rows) and **`closable=`** (the loop's closes by every case but the opt-out, which reads `ContactOptOut` and is not ported: a LOWER BOUND of the line's `closed=`). pre6d (the decision) expects open′ = open − expire, the line `closed=0 expired=<expire>`, and approved unchanged — which holds only where `expireappr` is 0 (§5, the round-4 interface: where it is not, the exact reading is approved − expireappr, and `closable` ≥ 1 makes `closed=0` false). Either way a difference FAILs pre6d loudly, with the readings beside it. |
| **FS-19** | **The jobs' hours were printed three ways (round 3's check).** Python printed `%g` (six significant digits), the seed's JSON a round-trip form, `read109 fu` PHP's `(string)` (14 digits): a configured `336.1234567` would read as differing between the PHP and Python windows (pre6a″ FAILs), and worse, `fumax` handed the TRUNCATED value on as `FUMAX109`, so `fuwin` and `read109 fu` judged a slightly different window from the jobs'. | `rh109q.py` `hours_word`, `fuwin`'s `max_h`; `rh109-seed.php` `rh109_hours`; `rh109-read.php fu`'s `max_h` (round 3's texts). | **One form (round 4):** a whole number as an integer; any other as the shortest decimal that reads back as the same double — Python's `repr`, the seed's JSON float under `serialize_precision -1` (read by `sd109` as Python's `repr` of the same double), `rh109-read.php`'s `json_encode` under the same setting — so `FUMAX109` is the jobs' own value to the bit. A value of 1e9 hours or more, or one whose shortest form needs an exponent, is refused in every reader (`unread:ValueError`; the seed's `(fuage:maxage)`; `fu=unread(hours)`), never printed another way. |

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
  removed. **The readers' controls — 109-infra n (`rehearse.sh:2706–2719`, its one check at `:2717–2719`), read on the chain's
  book as 108-9 left it, BEFORE 109-pre (never S0), each answer below exactly what that check expects:**
  - `bookdig109` and `logsha109` read (16 hex each); `kept109` 0 and `stk109` 0;
  - `ledgerx109` → `mig092=1 mig093=0` and `last=` the first three characters of `migc108 "$B109F" last` (the baseline's last
    migration, read from Git); its other fields are 109-pre0's (`rehearse.sh:2800`: `rows=`, `sc092=5/5`, `obj093=0`,
    `col093=0`, `sc093=missing`), not infra n's;
  - `uplans109` → `rows=` as many plans as the stand-in's own state holds (read there by Python, never typed);
  - partD's shell `keys109` → each of the eight new keys `----` (absent in p, d, k and s);
  - `fumax109` (`:1277`, read at `:2709`) → `fumax=<hours>` or `-`, never `unusable` or `unread:` (FS-15, FS-19); `FUMAX109`
    is its value from here on;
  - `fuwin109` (`:1276`) → `fuwin=read … sql=same now=clock` (the scan's own candidate SQL stands in 3767406's
    `followup_scan.php`; read under the clock with the jobs' max age). Its zero and that zero's control are later steps':
    109-pre6a' reads `win=0 cand=0 later=0 openwin=0 opendue=0 approvedlive=0` on S0 (`:3208`), and 109-pre6b' finds the one
    in-window thread on the copy, `win=1 cand=1` (`:3237`) — the zero has a control that can fail;
  - `[ ! -e "$DATA/.rh109-copy" ]` → `nomarker`, here and again at 109-pre8 (`:3293`): the live data folder never holds the
    copy marker, which with the keep's own folder (`keep:otherdata`) keeps `fu_add` and `fu_back` off the live book;
  - **FS-7's two readings, each the other's control (round 4: now called):** `read109 sentences "$(pinroot109)"` and
    `rq109 sentences109 "$(pinroot109)"` (`:2714`) the same line, starting `sentences=read fw=` → `agree`;
  - **`mg093r109`** (`:1289`, called at `:2714`) → `mig093=0 cks=- sc=missing objects=0/5 objsql=none col=0 colsql=none
    table=0 last=<migc108 "$B109F" last> after=0 at=-` — the last read from Git (`MGL0_109`), never typed.
  No other reader of this layer is read at infra n: `wb109`, `kb109`, `prods109`, `ucat109`, `kyc109`, `qw109`,
  `places109` and `fusent109` are first read at the 109-pre step §4 names, each against its own expected line there.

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
  each put back to `1` by the same tool; no seed op. Turning a switch off is always safe; putting it back on is safe for
  **the chain's conversations**, which F16 aged out at S0 and which only grow older as the clock moves. It says nothing
  about a conversation a later case brings: that is F16's per-case rule's (round 3), and F13's variants (N8, from S0)
  bring none (FS-17).
- **Read by:** `rq109 places109 … followup_enabled followup_auto_send` (`v1`/`v0` in k and s); FW-N1's `fe=`/`fa=`.

### F14 — win-back (WB-N1; RD13, RD33)

- **none (S0):** pre5a (partG's label) `seedk109 "$BASE109" nd_make pre5-nd` → `nd=made` (or `nd=already`: nothing
  kept, no settle); where made, at once `seedk109 "$BASE109" settle109 pre5-nd '"for":"nd_make"'` → `for=nd_make
  claims=0` (the table and its one non-WB row asserted, the keep taken away: S0's state). The ops read `nd_make|settle109`;
  there is no op `nd_settle` (`an op this helper does not know`, exit 2). Built at `rehearse.sh:3060–3095`, read by `wb109`
  at 109-pre5 (`:3100`). A refusal after nd_make's keep, `(nd:notmade)` (round 4: also the code of anything else that threw
  there), puts the book back itself and keeps nothing (§1). **Its branch follows the seed's interface order (round 4,
  `:3079–3092`):** ONE FAIL naming the code (109-pre5a, `:3084–3085`: `refused:<family:word>`, or `refused:nocode`); THEN
  109-pre5a′ asserts `kept109` 0 (`:3087–3088`); and only where it is not 0 — the message then says the put-back itself
  failed — `seedk109 "$BASE109" nd_back pre5-nd`, its answer and the new `kept109` said in a note (`:3089–3092`), so nothing
  of pre5-nd stands to 109-pre12. A `settle109` refusal (`(settle:nd)`, `(keep:otherdata)`) leaves nd_make's keep: the
  branch at `:3069–3075` runs `nd_back pre5-nd` and records one FAIL with `kept109` 0.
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

### F16 — the follow-ups: S0 with both switches on, nothing in the window, the revived threads on a copy, and every case after S0 (RD14)

**The decision (round 2):** production runs `followup_enabled` and `followup_auto_send` ON (RD14), so S0 has them on.
Before they are turned on, every conversation the chain left inside `followup_scan`'s window is made ineligible —
aged out through the seed's own op, recorded and asserted; `fu_add`'s threads are planted outside the window **and on
a copy** (where the range-free reading does not look: `$H109/fucopy`, removed in the same step — so the live book never
holds 109's numbers at S0 and no later range sweep meets them); and a control reading after master's pass asserts the
Evolution stand-in received nothing outside a run.

**The decision (round 3):** the switches stay ON from S0 on. So every case after S0 that brings an inbound message is
bound by the per-case rule below, and 109-10's Evolution reading counts exactly what those cases assert. Every reader of
the window uses the jobs' own max age (FS-15), printed in one form (FS-19).

**The decisions (round 4):** pre6d counts what `followup_close` closes instead of assuming it away (FS-18); pre6a's refusal
branch follows the seed's interface order; option (c) asserts its follow-up rows sent; a case that posts to the stand-in's
webhook declares its Evolution reply apart.

- **Builds (109-pre6-0 … 6d, §4; built in the skeleton at `rehearse.sh:3132–3275`):**
  0. **The jobs' max age (`:3144`):** `FUMX109="$(fumax109)"` — `rq109 fumax "$DATA/kyc_config.json" "$PD/data/config.json"
     "$DATA/config.json" "$BASE109"` (`:1277`) → `fumax=<hours|-> from=<p|d|k|default> unread=<places|-> scan=<the scan's
     default>`; `FUMAX109="$(kv109 "$FUMX109" fumax)"` (`-`: no file decides, and `fuwin109` reads the scan's own default from
     its text). Every `fu_age`, `fu_add` and `settle109` below carries `"jobs_root":"$PD"`, so that the seed reads place p —
     and, since round 4, the scan's default — from the installed plugin, as the jobs do.
  1. **Read as found (109-pre6-0, `:3145–3149`):** `kvs109 kjv|sjv followup_enabled` and `followup_auto_send`; `fuwin109`
     (`:1276`) → `fuwin=read convs=<n> win=<w> cand=<c> later=<l> open=<o> openwin=<ow> opendue=<od> approved=<a>
     approvedlive=<al> expire=<x> expireappr=<xa> closable=<cl> max_h=<h> quiet_h=24 sql=same now=clock` — whatever the chain
     left, recorded in the check and its note (`expire=`, `expireappr=`, `closable=` are round 4's, FS-18). The check
     asserts `fuwin=read`, `sql=same`, `now=clock`, `max_h` hours, `fumax` usable, and `max_h` = `FUMAX109` (or the scan's
     default where it is `-`): `FUMAXN109`, the hours every later step compares with.
  2. **Age out (109-pre6a, `:3157–3208`):** `FAG109="$(seedk109 "$BASE109" fu_age pre6-age '"beyond_h":48,"jobs_root":"'"$PD"'"')"`
     → either `fuage=none kept=none kept_files=0` (nothing to age: no settle; 109-pre6a at `:3182`), or `fuage=aged
     kept=book kept_files=3 aged=<n> aged_fu=<m> shift_s=<s> shift_h=<h> ids=<first 40> ids_sha=<16 hex> ids_all=<every id>
     fuids=… fuids_sha=… fuids_all=… win0=<w> openwin0=<ow> approvedlive0=<al> max_age_h=<h> max_from=<p|d|k|default>
     max_unread=<…|-> cfgroot=jobs phones=- … win=0 openwin=0 approvedlive=0 dig=<16 hex>`. Then, only where it kept the book,
     `seedk109 "$BASE109" settle109 pre6-age '"for":"fu_age","jobs_root":"'"$PD"'"'` (`:3161`) → `for=fu_age
     since=as-planted win=0 openwin=0 approvedlive=0 max_age_h=<h> max_from=<…> kept_files=0` (109-pre6a, `:3163–3165`).
     Asserted beside them:
     - **the record of what moved** (109-pre6a″′, `:3166–3171`): `shift_s=<s>`, `ids=<ids_all>` and `fuids=<fuids_all>`,
       three lines, in `$R109/fu_age-pre6-age.ids` (0600); `idsha109` (`:3155`) of each list = `ids_sha`/`fuids_sha`, and
       `idsn109` (`:3156`) of each = `aged`/`aged_fu`: every aged row is in the step's record after `settle109` has taken the
       kept book away, and old stamp = new stamp + `shift_s`;
     - **the two readings of the max age agree** (109-pre6a″, `:3200–3205`, in both of fu_age's answering branches):
       `sd109 "$FAG109" max_age_h` = `kv109 "$FW6A_109" max_h` (both in FS-19's one form), `max_from` = `kv109 "$FUMX109"
       from`, `max_unread` = `kv109 "$FUMX109" unread`, `cfgroot` = `jobs`;
     - **`fuwin109` again** (109-pre6a', `:3208`): `win=0 cand=0 later=0 openwin=0 opendue=0 approvedlive=0 sql=same
       now=clock`; `kept109` 0.
     - **A refusal** (`none(…)`) is matched by its code. `(fuage:unparsed)`, `(fuage:notug)`, `(fuage:maxage)`,
       `(fuage:notable)`, `(keep:notone)`, `(keep:kept)` come before the keep; `(fuage:notmoved)`, `(fuage:notaged:…)` and —
       round 4 — `(fuage:failed)` after it, and fu_age then puts the book back itself and keeps nothing (§1). **The `*)`
       branch (`:3183–3197`) in the seed's interface order:** ONE FAIL naming the code (109-pre6a, `:3189–3190`:
       `refused:<family:word>` from `seedcode109`, or `refused:nocode`); THEN 109-pre6a″′ asserts `kept109` 0 (`:3192–3193`);
       and only where it is not 0 — the message then says the book "could NOT be put back" — `seedk109 "$BASE109" fu_age_back
       pre6-age`, its answer and the new `kept109` said in a note (`:3194–3196`), never a keep left to reach S0 (109-pre12
       reads `kept109` 0). A `settle109` refusal (`(settle:fuage:…)`, `(keep:otherdata)`) leaves fu_age's keep: the branch
       at `:3173–3178` runs `fu_age_back pre6-age` and records ONE FAIL with `kept109` 0 — and S0 is not made.
  3. **The revived follow-ups, on the copy** (109-pre6b, `:3209–3234`; `$H109/fucopy` built at `:3211–3222`; `ago_h`
     `AGO6B_109` = `FUMAXN109`'s whole part + 48, `:3223`): `seed109 "$BASE109" '[{"op":"fu_add",…,"tag":"pre6b-fu",
     "threads":3,"ago_h":<that>,"jobs_root":"'"$PD"'"}]' "$H109/fucopy"` (`:3224`) → `window=out copy=1 max_from=<fumax's
     from> kept_files=3`; `read109 fu "$BASE109" "$H109/fucopy" "$FUMAX109"` → `fu=read threads=3 esc=3 due=0 outwin=3 ug=1
     own=0 arity=3 max_h=<FUMAXN109>`; `read109 fu "$(pinroot109)" "$H109/fucopy" "$FUMAX109"` → `fu=read threads=3 esc=0
     due=3 outwin=3 ug=1 own=0 arity=4 max_h=<FUMAXN109>` (`:3225`); then `fu_back` with the same tag and folder (`:3226`;
     `kept_files=0`). An `ago_h` from max to max + 23 is refused `(fuadd:edge:<h>:<max>)` before anything is kept; `fu_back`
     refuses a folder without the marker `(fuback:notcopy)` and a keep taken from another folder `(keep:otherdata)` —
     nothing put back.
  4. **The window reader's positive control, on the same copy** (109-pre6b', `:3227–3237`): `fu_add` tag `pre6b-in` with
     `"threads":1,"ago_h":30` (and `jobs_root`) → `window=in past_quiet=1`; `fuwin109 "$H109/fucopy"` → `win=1 cand=1
     sql=same` (the same reading that reads 0 on the live book finds the one planted thread); `fu_back` tag `pre6b-in`, then
     `win=0`; the copy removed; `kept109` 0; `grep -rlaE "$RX109" "$DATA"` → 0.
  5. **Switch on** (109-pre6c, `:3238–3254`): 5.18.108's own `set_config` (`setcfg106`), `followup_enabled 1` then
     `followup_auto_send 1`, each only where the chain's value is not on in both places (`onv109`, `:3240`), each its own
     line asserted (`  followup_enabled = 1`), as the owner's printed form runs (H106 1h's shape); then `places109 …
     followup_enabled followup_auto_send` → `k:v1,s:v1` for both.
  6. **The control after master's pass** (109-pre6d, `:3255–3275`; round 4, FS-18): the clock moved into
     `followup_send`'s sending hours (`kwin106`: 09:00 Kampala on a day that is not a Sunday — outside them no send could
     happen and the reading would prove nothing); BEFORE the pass `evo_calls` and `fuwin109` under the pass's clock and max
     age — its `expire=` (what `FollowUpService::expireStale`'s own query selects: X), `open=` (O) and `approved=` (A)
     (`:3266`, `:3269`); one pass, `master104 109-pre6d followup_close followup_scan followup_run followup_send` (`:3267`;
     master104 is not yet wrapped here — mwrap109 comes at 109-pre12″); AFTER it `evo_calls` and `fuwin109` again. Expected
     (`:3273–3274`): a weekday, inside the window; master's exit 0; `RUN` once for each of the four jobs in master's own
     output; the Evolution stand-in called 0 times; `cand=0 opendue=0 approvedlive=0`; **`open=` O − X and `approved=` A**
     (`:3270`); and **`followup_close`'s own last line `[followup_close] closed=0 expired=X`**, or no such line where X is 0
     (`:3271–3272`). A missing or non-numeric `expire=` (`differs`: a fragment of expireStale's query no longer stands in
     ROOT's text; `absent`; `unread:`) makes the expected value `unread:…`, a loud FAIL. **Read with it (round 4, not
     asserted by the skeleton):** `expireappr=` — the approved drafts on exactly the rows X counts, which leave `approved`
     when those rows close: the decision's "approved as many as before" holds only where it is 0, and where it is not the
     exact reading is A − expireappr (§5, the round-4 interface); `closable=` — the closes `followup_close`'s loop makes
     before expireStale, every case but the opt-out (a lower bound): where it is not 0, `closed=0` is false. Either way the
     difference FAILs pre6d by itself, the readings beside it. Then 109-10's reading of Evolution holds from S0 on.
- **Starts from:** S0 under construction (after pre5b).
- **Read by:** pre11's `--check` (FW-N1 **1:1 in capitals**, and its note naming `followup_auto_send` and "about 300
  follow-ups a month"); the same copy shape through the installed root (`read109 fu "$PD" COPY "$FUMAX109"` reads as the
  pin); every case after S0 (the per-case rule); 109-10's Evolution reading.
- **Not settled, never:** `fu_add` (copy only). **Undo where a case needs the stamps back:**
  `seedk109 "$BASE109" fu_age_back <tag>` (book back; only before a settle).

**Every case after S0 — the per-case rule (round 3, binding; round 4's additions marked).** The switches are on from S0.
So a case that brings an inbound message (anything that stores a `direction = 'in'` row: `ConversationService::storeMessage`
sets `last_customer_at` to that message's time, pin `lib/ConversationService.php:831–833`), then moves the clock past
`FollowUpPolicy::SCHEDULE[1]` (24 h, read from the root's text) and runs master's pass, may open a follow-up — and, with
auto-send on and inside the sending hours, send it through the Evolution stand-in. Each such case names, in its own
heading and before it is built, exactly one of three (the plumbing: `rehearse.sh:2415–2536`; the partH notes
`:3541–3630` bind the same rule):

| Option | What the case does | Its exact calls |
|---|---|---|
| **(a) within the schedule** | every master pass of the case runs before its inbound message's time + SCHEDULE[1] | after each pass `mpcheck109 <label>` (`:2495`: `cand=0`); its own conversations are the pass's `later=` (`mplast109 later`, `:2468`) |
| **(b) aged out** | its own conversation(s) aged out after the readings that need them, before the pass that could act | `fuage109 <tag> NN…` (`:2511`) — that is `seedk109 "$BASE109" fu_age <tag> '"beyond_h":48,"phones":["NN",…],"jobs_root":"'"$PD"'"'` → `fuage=aged phones=NN,… win=0 openwin=0 approvedlive=0`, no code — refused `(fuage:others:<n>)` where anything else lies in the window (a finding, never aged away), `(fuage:notinwin:<n>)` where no conversation of its number does, `(fuage:phone:<nn>:0)` where its number holds none (every conversation on the number is its own, one a channel); then, as the case's LAST act before `reset109` — no master pass between them, since it puts the conversation back inside the window — `fuageback109 <tag>` (`:2519`: `fu_age_back`, `kept_files=0`; `since=moved` after a pass), `kept109` 0 |
| **(c) asserted** | the follow-up(s) it sends are part of the case | `evoexp109 <tag> <n> <NN>…` (`:2477`) before the one pass that sends — its n conversations by their numbers of 109's range, one each, all different (else an anchor-missing line and NO declaration, so the pass's own candidates and sends FAIL `mpcheck109` — never a silent pass); the pass's `mpre109` (`:2448`) consumes it and records `expect=<n> etag=<tag> phones=<2567001090NN,…>` with the pass's start `at=` (`MPAT109`); `mpost109` (`:2458`) reads **`rq109 fusent`** right after the pass (`fusent109 SINCE PHONES`, `:1282`; round 4) and records `sends=<n> fus=<m>`; `mpcheck109` (`:2495–2510`) then asserts `cand=<n>`, `opendue=0`, `approvedlive=0`, the Evolution stand-in called n times by that pass, `rc=0`, **`sends=<n>` and `fus=<n>`** — each of the case's conversations' follow-up row SENT in that pass (round 4: the row is the skeleton's reading, never only the case's own); `<tag> <n>` stands in `$R109/evo-expected.txt` |

**Option (c), what binds after the send (round 4, round 3's check):** after its sending pass the follow-up stays OPEN
with its next stage's `due_at` (`recordSend` arms `nextDueAfterSend`; 3767406 `lib/FollowUpService.php:752–793`). So the
sending pass is the case's last before `reset109`; or the case ages those conversations out by (b) before any later pass;
or it declares the next stage as another (c) with its own count. Any other later pass reads `opendue ≥ 1` and FAILs
(`mpcheck109`). **Requests per send are NOT ESTABLISHED:** one Evolution request a send is assumed until the first (c) case
is built and measures it; any other count FAILs there, loudly, and is then measured, never typed (partH, `:3582–3586`).

**A case that posts to the stand-in's webhook to see Part E answer (round 4).** The reply it causes goes through Evolution
outside every run and every master pass: the case declares it with **`evoout109 <tag> <n>`** (`:2489`) — `<tag> <n> run` in
`$R109/evo-expected.txt`, a run-like call of the case's, never a follow-up send — and asserts its own delta (`evo_calls`
before and after, `idle104` between). It still names (a), (b) or (c) for any master pass after it.

**A follow-up job run OUTSIDE master104** (a cron file through `dk104 exec`, `tools/sales_followup.php`) is bracketed by
`mpre109 <label>` before it and `mpost109 <rc>` after it, as master104's wrapper does, so that `mpcheck109` asserts it like
a pass (round 4, partH).

**Every master pass a case runs from S0 on (binding, every case, whatever it brings):** master104 — which master106 calls —
is wrapped once at 109-pre12″ (`mwrap109`, `:2469`; installed at `:3527–3540`), so every pass records, before it, its window
(`fuwin109`'s `cand=`, `opendue=`, `approvedlive=` among its fields) and `evo_calls`, and after it master's exit status,
`evo_calls` again and `sends=`/`fus=` (`-` where no (c) was declared) into `$R109/mpass109.log`; `mpcheck109` asserts each
pass once — per pass the line `<cand>|<opendue>|<approvedlive>|<evo delta>|<rc>|<sends>|<fus>` against
`<x>|0|0|<x>|0|<xs>|<xs>`, `x` the declared count (0 unless (c)) and `xs` `x`, or `-` where `x` is 0 (`:2502–2503`, label
`<LABEL> F16 master pass <label>`), and a (c) declared but never consumed is one FAIL (`:2507`). `reset109` (`:2537–2574`)
asserts after it puts S0 back `fuwin109` → `win=0 cand=0 openwin=0 opendue=0 approvedlive=0 sql=same` (`'<lab> fw'`,
`:2570–2572`) and then runs `mpcheck109 "<lab> mp"` (`:2573`) — so no case's conversation can reach the next case. A helper
that puts S1 back (build step 3) makes the same two readings.

**The cases as mapped (MAP-rehearse §6), step by step — none brings an inbound message (FS-17), so none needs (a), (b) or
(c).** Each step's own `# F16:` line, the second line of its block in `rehearse.sh`, reads "none" with this reason; a case build
step 3 adds that does bring one changes its step's line first:

| Step | Cases | Inbound message? | Why not |
|---|---|---|---|
| A1 | N1, N2 | no | tree swaps, ledger092 plants (the ledger and schema, never wa_messages), --checks and refused deploys |
| A1b | N3 | no | ledger093 plants (the ledger and schema, never wa_messages), one boot of the installed store applying the pin's 093, --checks, refused deploys and repair-093.sh --status |
| A2 | N4, N5 | no | the switches through `setk109`, `store_keys109` and the printed tools; Part E's four settings planted (F8), never a reply |
| A3 | N6–N10 | no | SA's plans (the stand-in), the tax texts (`taxtext109`), `wb_add` (claims in `notification_dedup`, rows in `wa_auto_sends`), F13's switch variants, the attestation |
| B1 | N11, N12 | no | deploys with hooks, mlog_add/mlog_back, a boot of the installed store at the hold (boot109); no master pass |
| B2 | N13, N15 | no | deploys with hooks, ledger093 (absent) and stray093 and their undos; two master passes (N13a, N13a2: master106, bracketed, mpcheck109 at the next reset109) |
| B2b | N16 | no | deploys with hooks (.sc109touch, 5.18.107's .alter092touch107), mlog_add, rh107-seed's ledger092, the stand-in's plans (u99_set); no master pass |
| B3 | N14 | no | a deploy with H12, `stray093` and its undo |
| B4 | N17, N17a, N17b | no | deploys with `.noboot109`/`.redirect109`/`.rbfail109`, `p093trg` |
| C | N18, N19 | no | D1 with 4b's late webhook records (whlog_add writes webhook_log.json alone, never a conversation); 5b's and 5c's runs over 5.18.109's own install |
| C2 | N20 | no | master_schedule plants through rh107-seed's sched ops (the store's own row, never a conversation), 108-7's planted [master] lines in plugin.log, master's close passes |
| D | N21–N23 | no | the wording, Knowledge Base and O15 tools |
| E | N24–N27 | no | EVU-ON reads `LIVE_STATUSES` and the tool's `show`; no customer writes |
| F | N28a/b, N31 | no | wb_add, the owner_cmds copy, taxtext109, the stand-in's plans, the store row, fw-wording.sh |
| F2 | N28's S1 cases, N29, N30, N32, N33 | no | the state file's WB_A lines, the printed set_config commands, the owner_cmds copy and H14 (.noowner109), setk109 and taxtext109, the store row (store_keys109), fw-wording.sh |
| G | N34 and its (h), 8h's YES windows (F27) | no | `cq_add` stores the **assistant's** rows (`direction` out) on conversations it makes: `last_customer_at` stays NULL, and the scan's SQL requires `last_customer_at IS NOT NULL` |
| H1 | N35–N38 | no | rollbacks, redeploys, the printed switch commands |
| H2 | N39, N40 | no | rollbacks, redeploys, the printed switch commands |
| H2b | N41–N43 | no | a typed rollback not verified and its put-back by hand, a ledger093 plant (the ledger and schema, never wa_messages), a master close pass (bracketed, mpcheck109), RB_NOTHING runs, the printed switch commands |
| I | N44, N45 | no | the final redeploy and the one-block rule |
| Z | N46 | no | readings only; its Evolution reading is `evoz109` |

Parts E, V and U's existing-customer replies are not exercised by any case of §6: E's fixed reply is read through its
settings and the switch tool's `show` (N5, N24, N32), never by a customer's message. If build step 3 adds such a case — a
message through the stand-in's webhook, to see Part E answer — it is the first case this rule binds: it declares its reply
with `evoout109` and names (a), (b) or (c) for any pass after it.

**109-10's Evolution reading (rounds 3 and 4): `evoz109 <LABEL>`** (`:2524`). Every pass asserted first (`mpcheck109`);
then the calls outside every run since S0 (Evolution's count and the run counter recorded at 109-pre12″, `:3533`) equal the
sum of `$R109/evo-expected.txt`'s counts — follow-up sends (`<tag> <n>`, `evoexp109`) and webhook replies (`<tag> <n> run`,
`evoout109`), each sum said apart — 0 while it holds no line; a line of any other form is counted and FAILs. Any other call
is a FAIL naming the pass it fell in, by `mpcheck109`'s own line. pre6d is that reading's own control: in the sending hours,
both switches on, the window empty — no call.

- **Consequence, recorded (round 2, scoped in round 3):** ageing moves `last_customer_at` for the chain's conversations,
  and other readers of it exist (pin `cron/wa_watchdog.php`, `lib/AlertService.php`, `lib/OfferAudience.php`). Whether any
  109 case reads one of the chain's conversations by that stamp is NOT ESTABLISHED here (MAP-rehearse §6 names none; the
  development trial reads it); `fu_age`'s `ids_all`, `fuids_all` and `shift_s` (and the step's record of them) say
  exactly which were moved and by how much, and `fuwin`'s `later=` how many stood newer than the quiet mark. **Round 4:**
  pre6d's pass then closes every open enquiry follow-up so aged, `expired` (FS-18) — the aged copies' rows are history from
  S0 on, by the product's own rule.

### F17 — 093 PARTIAL by the runner itself (RD35, §R.6.6; the main chain)

- **The proof first — both shapes, each its own gate (decided: "accepted only after its in-memory proof"):**
  - `mkdir -m 700 "$H109/h12p-stray" && : > "$H109/h12p-stray/.rh109-copy" && chown -R 1000:1000 "$H109/h12p-stray"`;
    `read109 h12proof "$(pinroot109)" "$REPO/scripts/repair-093.php" "$H109/h12p-stray" stray` → expected
    `h12=ok shape=stray pass1=88 partial=1 ok=7 skipped=1 safe=no sc=6/6 objects=4/5 keep=UNREPAIRABLE kept_repair=- standing=REPAIRABLE repair=WHOLE`
    (88 = the pin's 89 migration files less 093, measured from Git; the skeleton computes the whole line, `H12SX109` at
    `rehearse.sh:2159`, from Git's tree and the script — pass1 the pin's migration files less one, ok `MIG109_STMTS` less one,
    sc `MIG109_SC`, objects 093's own self-check's names less one — never typed). This gates H12 (`.part093touch109`,
    `.part093keep109`): `H12OK109=held` (`:2167`, which also needs its own shell proof `h12proof109`, `:2144`).
  - The same in `"$H109/h12p-trigger"` with `trigger` → `h12=ok shape=trigger pass1=88 partial=1 ok=7 skipped=1
    safe=no sc=missing objects=5/5 keep=- kept_repair=rolledback standing=REPAIRABLE repair=WHOLE`. **This gates
    F17b and F17c** (`H12TRG109=held`, `rehearse.sh:2168`, its expected line `H12TX109` computed at `:2160`; both proofs'
    readings and their folders asserted at `:2169–2172`, 109-infra h). Where it
    does not hold, F17b and F17c are not run and one explicit FAIL says so ("the trigger shape's proof did not hold"),
    never a silent skip.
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
  `[{"op":"stray093_undo","keep":"$KEEP109","tag":"h12"}]` — exactly what the `touch109h12.hook` does (`work/partF.sh:361–375`,
  in `rehearse.sh` at `:2213–2227`; each seed run with `TMPDIR="@H109@/v"`, round 4). Variant
  `.part093keep109` skips the undo (the stray stays: UNREPAIRABLE); the case then calls `seedk109 "$PD" stray093_undo
  h12` before `reset109` (`since=as-planted`), so `kept109` reads 0.
- **Starts from:** S0; `armpt109` at the hold; D1 with NOTAGGED and DEPLOY typed.
- **Read by:**
  - `rq109 logmig "$DATA/migration.log"` → `partial093=1 ok093=0 pcause093=stray`;
  - `mg093r109` → `mig093=1 cks=${PIN093MD5_109:0:16} sc=6/6 objects=4/5 objsql=part col=1 colsql=same table=1 last=093_price_hi_lead_ask.sql after=0 at=…`
    (`PIN093MD5_109`, `rehearse.sh:1248`: the md5 of the pin's 093 computed from the file, never typed),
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
  2. **Round 1:** `PAD1_109="$(seedk109 "$PD" mlog_pad pad '"over":56')"` → `size0=<S> size=262200 over_max=1 cut=<c>
     paroff093=<P> p093_dropped_by_halving=<0|1> p093_kept_by_halving=<1|0> ok093_dropped_by_halving=0
     ok093_kept_by_halving=0 paroff093_after=<P′|-> kept_files=3`; then `boot109 f17a-1` (`boot109 LABEL`,
     `rehearse.sh:1938`) → `booted` — one line written, 071's WARNING, after the halving; then `logmig109`. Where the pad's
     own answer said `p093_dropped_by_halving=1`: `mk=1 partial093=0 w071>=1` — F17a holds, go to step 4.
  3. **Further rounds, only where the pad's own answer said `p093_kept_by_halving=1`** (round 3: never assumed from P,
     since the runner writes its 54-byte trim line in front of what it keeps — FS-6 — so P′ = P − cut + 54 can still stand
     at or past 131072): `logmig109` must read `mk=1 partial093=1 paroff093=<P′>` with P′ equal to that pad's
     `paroff093_after` ("readers disagree" otherwise); then pad again on the log as that boot left it — tag `pad2`, then
     `pad3`, each `'"over":56'`, each measured at padding time — and `boot109 f17a-2` (`f17a-3`) after each, until a pad
     answers `p093_dropped_by_halving=1`; after its boot `logmig109` → `partial093=0`. **At most three rounds:** where
     `pad3` still answers `p093_kept_by_halving=1`, F17a is NOT ESTABLISHED — one explicit line, never passed and never a
     FAIL of the script. `mlog_pad` refuses `(mlogpad:long:<size>)` where the log is that long already (nothing kept): a
     boot then halves it as it stands, and the case records `logmig109` before and after that boot as a round with no pad.
  4. `--after-only` PASSED with MG-CA2's "no OK line" note.
  5. **Always undone, before `reset109`, in reverse order:** `seedk109 "$PD" mlog_back pad3`, then `pad2` (each where
     used), then `seedk109 "$PD" mlog_back pad` → each `since=moved` (its boot halved the file) — never a refusal — and
     the log byte for byte as before round 1; `kept109` reads 0.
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
  `boot109 f20d` re-applies 093; undo `ledger093_undo l93a '"what":"absent"'` before `reset109` (`since=moved`); `kept109` 0.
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
  `sc_add` by H10′ (`.sc109touch`, armed by `armsc109`, `rehearse.sh:1948`; the `touch109sc.hook` at `:2228–2238` runs it
  with root `$(pinroot109)`, tag `sc109touch` and `TMPDIR="@H109@/v"`, round 4: the row `rh109_sc109touch` 1/1), undo
  `seedk109 "$(pinroot109)" sc_back sc109touch` — as 109-infra h's own control does it (`:2296–2299`).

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
    `places=k,s kept=k,s boot_warnings=<n> mlog=<same where n is 0, else added:<n>> kept_files=4`; `seedk109 "$BASE109"
    setk109_undo bs` → `since_k=as-planted since_s=as-planted kept_files=0`; `kept109` 0. **The boot's WARNING lines stay
    in migration.log** (round 3, §1): `setk109_undo` puts back k and s, never the log, so F28 reads `logmig109` and the
    log's size only before its first accepted `setk109`, and its `reset109` puts the log back (pre12's snapshot).
- **F28b — S1 (5.18.109 installed, 093 whole), the case MAP-seed names:** `seedk109 "$PD" ledger093 l93c '"what":"absent"'`
  → `mig093=0 kept_files=3` (L93C109, its answer); `seedk109 "$PD" setk109 bs '"keys":{"quote_fees_enabled":"0"}'` →
  `(bootsafe:apply:093_price_hi_lead_ask.sql)`, `bookdig109` unchanged across the refusal, and **`kept109` = `sd109
  "$L93C109" kept_files` = 3** — the `l93c` keep alone: `kept109` counts files, and a book keep is `.db`, `.meta` and
  `.after` (§1, FS-16; round 2 wrote 1, which counted tags); positive control on `"$BASE109"` → accepted (3767406 carries
  no 093 file), `kept109` 3 + its `kept_files` (4), then `setk109_undo bs` → `kept109` 3 again; then `seedk109 "$PD"
  ledger093_undo l93c '"what":"absent"'` → `since=as-planted kept_files=0`; `kept109` 0.
- **F28c — S1, 093 recorded at another md5:** `seedk109 "$PD" ledger093 l93k '"what":"cks"'`; `setk109` on `"$PD"` →
  `(bootsafe:warn:093_price_hi_lead_ask.sql)`, nothing changed; on `"$BASE109"` → accepted, then undone;
  `ledger093_undo l93k '"what":"cks"'`; `kept109` 0.
- **The control on the control:** the very root F28a refused, `"$(pinroot109)"`, on S1 with 093 whole at the reviewed md5
  → `setk109` accepted (`boot_warnings` = the chain's other mismatches, 071's where present, and `mlog` saying the same
  count added), then undone: the refusal follows the ledger, not the root.
- **Starts from:** S0 (F28a), S1 (F28b, F28c). `reset109` after.

---

## 4. 109-pre (S0) — the seed and reader calls, step by step

Keyed to every label the skeleton's 109-pre checks carry (`rehearse.sh:2791–3540`), **each label in the skeleton's own
bytes** (round 4): `'` is an ASCII apostrophe and `"` an ASCII double quote (rounds 1–2's labels: `109-pre0'`,
`109-pre0''`, `109-pre3'`, `109-pre6a'`, `109-pre6b'`, `109-pre10'`, `109-pre12'`, `109-pre10"`, `109-pre10"'`), while round
3's four use the prime glyphs (`109-pre5a′` U+2032, `109-pre6a″` U+2033, `109-pre6a″′` U+2033 U+2032, `109-pre12″` U+2033) —
so a grep of the log for a label written here finds it. The line column is the check's message line (its first line where
one label stands on several checks); the second column names the MAP-seed §6 step each carries (MAP-rehearse §5 numbers
differently again: §8). A row whose third column is "—" holds no call of this layer: the reading is rehearse.sh's own,
listed so that no label is missing.

| Label | Line(s) | MAP-seed | Call (this layer's part) | Expected (the check's own `want`, this layer's fields) |
|---|---|---|---|---|
| `109-pre0` | 2800 | pre0 | `ledgerx109` (`rq109 ledgerx`) | `rows=` as many as 3767406's migration files in Git (`migc108`), `last=` its last's first three characters, `mig092=1 sc092=5/5 mig093=0 obj093=0 col093=0 sc093=missing`; no 093 file on disk |
| `109-pre0'` | 2803 | pre0 | `kvs109`; `qw109` | Part QF's two `"0"` and K, Q, W.1 `"1"` in k and s; `qw=read st=interim sts=interim ks=same one=yes`; ahe on |
| `109-pre0''` | 2818 | pre0 | partD's shell `keys109` (its own control a planted copy of k) | each new key `----`; the control `existing_customer_enabled:--x-`, the rest unchanged; the copy gone |
| `109-pre0d` | 2825 | pre0d | — | `$RECS/dnb-5.18.108` is 108's run folder, its state file carrying `COPY_AT` |
| `109-pre1` | 2863 | pre0q | 5.18.108's `set_config --clear` (full first), each its own line | both `<key> cleared — back to the default.` lines, exit 0; `kvs109` k and s `absent` for both; K, Q, W.1 `"1"` |
| `109-pre2` | 2936 | pre1 | asserted Python on `$U99/base.json` (F2, F3); `prods109` (FWN109, then the pin root) | `prods=read kitfound=2 wh=1:0 whp=1092 kitp=1093,1094 feep=1091 fee=1 kits=2/2 cat=names`; the pin's catalogue `cat=ok kitp=1093,1094 wh=1:0`; O15's two plans; the four files 0600 |
| `109-pre2b` | 2996 | pre2 | `cat103 "$PD" …` (F6); `ucat109` | `uc=present std=2:2:0:0 kept=0/1`, in force `install:1,standard:2`; no writer's answer kind `gate` |
| `109-pre2c` | 3003 | pre3 | `kyc109` (F7) | `kyc=0:0:0:<n>` or `kyc=absent` — none |
| `109-pre3-0` | 3035 | pre4 | `qw109` | the tool HEAD's, its pattern biting, no log yet; `st=interim sts=interim` |
| `109-pre3` | 3041 | pre4 | `fee-amount-now.sh` (F11); `qw109 "$AMT1_109"` | exit 0, saved; `st=o9 sts=o9 ks=same one=yes amt=same ref=eq`; its log 600 holding the amount and the name |
| `109-pre3'` | 3045 | pre4 | the same command again; `qw109` | nothing to do, nothing saved, `ref=eq`, kyc_config.json as the first run left it |
| `109-pre4` | 3051 | pre8 | partD's shell `keys109` | the eight new keys `----` |
| `109-pre5a` | 3068, 3074, 3078, 3085, 3095 | pre6 | `wb109`; where `table=absent`: `seedk109 "$BASE109" nd_make pre5-nd`, then `seedk109 "$BASE109" settle109 pre5-nd '"for":"nd_make"'` (F14; no op `nd_settle`) | 3068: `nd_make\|settle109\|nd_make\|0\|0`; 3074: a settle refusal — `nd_back`, `kept109` 0, ONE FAIL (`refused:<code>` against `settled`); 3078: `nd=already`, nothing kept; 3085: nd_make's refusal, ONE FAIL naming its code (`refused:<family:word>` or `refused:nocode` against `made\|already`); 3095: win-back unread |
| `109-pre5a′` | 3088 | pre6 | `kept109` | 0 after nd_make's refusal (round 3's label); `nd_back pre5-nd` only where it is not, said (`:3089–3092`) |
| `109-pre5` | 3100 | pre6 | `wb109` | `wb=read table=present claims=0 claimsall=0 ledgertable=present ledgern=0 sql=same now=clock`; `kept109` 0 |
| `109-pre5b` | 3130 | pre5 | 3767406's `seed_knowledge.php` (F15); `kb109` | `kb=read`, rows and seed= as many as 3767406's seed in Git, `edited=0`, the four keys as Git gives them (`FEE_REGULATORY=absent`); no book inside the plugin |
| `109-pre6-0` | 3148 | pre7 | `fumax109`; `fuwin109`; `kvs109` (F16 steps 0–1) | `read\|same\|clock\|hours\|usable\|agree` — fuwin's `max_h` the hours fumax gives (or the scan's default where `-`); the whole fuwin line, `expire=` `expireappr=` `closable=` included (round 4), in the check and its note |
| `109-pre6a` | 3165, 3178, 3182, 3190 | pre7 | `seedk109 "$BASE109" fu_age pre6-age '"beyond_h":48,"jobs_root":"'"$PD"'"'`; where `kept=book`, `seedk109 "$BASE109" settle109 pre6-age '"for":"fu_age","jobs_root":"'"$PD"'"'` (F16 step 2) | 3165: `fu_age\|aged\|0\|0\|0\|3\|settle109\|fu_age\|0\|0\|0\|<max_age_h>\|<max_from>\|0`; 3178: a settle refusal — `fu_age_back`, `kept109` 0, ONE FAIL; 3182: `fu_age\|none\|0\|0`; 3190: fu_age's refusal, ONE FAIL naming its code (`refused:<family:word>` or `refused:nocode` against `aged\|none`) |
| `109-pre6a″′` | 3171, 3193 | pre7 | `$R109/fu_age-pre6-age.ids`; `kept109` | 3171: `600\|3\|<ids_sha>\|<aged>\|<fuids_sha>\|<aged_fu>\|<shift_s>\|seconds`; 3193: `kept109` 0 after fu_age's refusal; `fu_age_back pre6-age` only where it is not, said (`:3194–3196`) |
| `109-pre6a″` | 3204 | pre7 | `sd109` of fu_age's answer; `fuwin109`; `fumax109` | `max_age_h` = fuwin's `max_h` (FS-19's one form), `max_from` = fumax's `from`, `max_unread` = fumax's `unread`, `cfgroot=jobs` |
| `109-pre6a'` | 3208 | pre7 | `fuwin109` | `win=0 cand=0 later=0 openwin=0 opendue=0 approvedlive=0 sql=same now=clock`; `kept109` 0 |
| `109-pre6b` | 3234 | pre7 | on `$H109/fucopy` only: `fu_add` `pre6b-fu` (`ago_h` = `FUMAXN109`'s whole part + 48, `jobs_root`) → `read109 fu` through `$BASE109` and the pin, each with `"$FUMAX109"` → `fu_back` (F16 step 3) | `copied\|fu_add\|out\|1\|<fumax from>\|3\|read\|3\|3\|0\|3\|3\|<FUMAXN109>\|3\|0\|3\|3\|4\|<FUMAXN109>\|fu_back\|0` — base `esc=3 due=0 arity=3`, pin `esc=0 due=3 arity=4`, both `outwin=3 max_h=<FUMAXN109>` |
| `109-pre6b'` | 3237 | pre7 | the same copy: `fu_add` `pre6b-in` (`ago_h` 30) → `fuwin109 "$FUC109"` → `fu_back`; the copy removed (F16 step 4) | `fu_add\|in\|1\|1\|1\|same\|fu_back\|0\|gone\|0\|0` (`window=in past_quiet=1`; `win=1 cand=1 sql=same`, then `win=0`; gone; `kept109` 0; `$RX109` in `$DATA`: 0) |
| `109-pre6c` | 3247, 3254 | pre7 | 5.18.108's `set_config` (`setcfg106`): `followup_enabled 1`, `followup_auto_send 1`, each only where not on (F16 step 5); `places109` | 3247: `0\|1` for each key set; 3254: `followup_enabled:v1:v1,followup_auto_send:v1:v1\|onononon` |
| `109-pre6d-0` | — | 109-pre6d | `fuwin109` before the pass: `closable=` (FS-18; settled 28 Dec) | `closable=0` — its message carries the whole fuwin line |
| `109-pre6d` | 3275 | pre7 | `fuwin109` before the pass (its `expire=` X, `expireappr=` XA, `open=` O, `approved=` A) and after; master's pass with the four follow-up jobs, in followup_send's hours (F16 step 6, FS-18) | `weekday\|window\|0\|1,1,1,1\|0\|0\|0\|0\|<O−X>:<A−XA>\|<[followup_close] closed=0 expired=X, or none where X is 0>` — a non-numeric X, O or A reads `unread:…`, a FAIL |
| `109-pre7` | 3280 | — (MAP-rehearse pre7) | none (`kvs109 ksha`, `ssha`) | the RH107SECRET- text's sha prefix in k and s |
| `109-pre8` | 3293 | pre9 | none (`grep -rlaE "$RX109"`) | `100\|100\|0\|read\|600\|1\|nomarker` — fu_add never wrote the live book; `$DATA/.rh109-copy` absent |
| `109-pre9` | 3304 | — (MAP-rehearse pre9) | `uplans109` | 108-pre8's reading with two rows more (O15's two) |
| `109-pre10-0` | 3320 | pre10 | `places109` over QF's two and the two follow-up switches; `kvs109`; `qw109`; partD's shell `keys109` (F25) | QF `absent` in s, p and d (and k by `kvs109`); follow-ups `v1` in k and s; `st=o9`; ahe on; the eight new keys `----` |
| `109-pre10a`, `109-pre10`, `109-pre10'`, `109-pre10"`, `109-pre10"'`, `109-pre10*` | 3409, 3416, 3429, 3446, 3447, 3452 | pre10 | — (rehearse.sh's: PERSONA's cut and roots, the measurement, the PHP read through the exec path, partT's cross-check in a record run only, the roots removed) | — |
| `109-pre11a` | 3470 | pre11 | — | `held` (A13's readings kept) |
| `109-pre11` | 3472 | pre11 | 5.18.109 `--check` | GO, nothing changed |
| `109-pre11b` | 3475 | pre11 | — | MG-G1 093 absent; QF-G2 093 on a copy with its negative control; NS-G1 and EVU-G1 ok; EVU-N1 noted (F4, F5, F19) |
| `109-pre11c` | 3479 | pre11 | `kyc109` | WB-N1 none (F14); FW-G1 (a) O-9's sentence, one text (F11); FW-G1 (b)–(d) as F2, F6 and F7 read them, FW_OFFFORMS no |
| `109-pre11d` | 3487 | pre11 | — | FW-N1 as pre6c left the switches, `1:1` in capitals (F13, F16); no name, amount or plant name in the output |
| `109-pre11g` | 3495 | pre11 | `uplans109 "$U99/base.json"` (`trueids=`) | SA-G1 a capitals note naming the archived plans' ids (F9) |
| `109-pre11e` | 3506 | pre11 | `ureq109` (`rq109 req109`) | the `--check`'s products and service-plans requests equal those of a copy without SA's and FW's stages |
| `109-pre11f` | 3516 | pre11 | — | A14 reads 5.18.108's copy time through pre0d's link; its control with an empty `DNB_PREV_OUT` |
| `109-pre12` | 3523 | pre12 | `snap109`; `kept109` | `same\|snap\|0\|none` — nothing kept at S0 |
| `109-pre12'` | 3526 | pre12 | `uplans109` | the snapshot's control (the stand-in's state moved, named, put back) |
| `109-pre12″` | 3540 | pre12 | `mwrap109` (`:2469`); `mpre109` and `mpost109` once on a control file (their `fuwin109`, `evo_calls`; no (c) declared, so no `fusent109`) | `0:0\|kept\|1\|via106\|0\|0\|0\|evo\|0\|nolog\|noctl\|0\|evo0\|-:-` — the last field `sends:fus`, `-:-` where no send was declared (round 4) |

**The other labels this layer's readers stand in**, outside 109-pre:

| Label | Line(s) | Call (this layer's part) | Expected |
|---|---|---|---|
| `109-infra h` (the twelve checks `:2014` … `:2172`; this layer's are the last two) | 2170, 2172 | `read109 h12proof "$(pinroot109)" "$REPO/scripts/repair-093.php" "$H109/h12p-stray\|trigger" stray\|trigger` (F17) | 2170: the proofs' expected lines computed, their folders removed (`read\|0`); 2172: `H12TRG109` `held` |
| `109-infra n` | 2719 | F1's readers (`fumax109`, `bookdig109`, `logsha109`, `ledgerx109`, `uplans109`, `fuwin109`, `keys109`, `read109 sentences`, `rq109 sentences109`, `mg093r109`) | `read\|read\|0\|0\|1\|0\|<MIGL109>\|<NPL109>\|8\|read\|same\|clock\|usable\|nomarker\|agree\|mig093=0 cks=- sc=missing objects=0/5 objsql=none col=0 colsql=none table=0 last=<migc108 "$B109F" last> after=0 at=-` |
| `<lab> fw` (`reset109`) | 2572 | `fuwin109` after S0 is put back (F16) | `0\|0\|0\|0\|0\|same` (win cand openwin opendue approvedlive sql) |
| `<lab> mp` (`reset109`) | 2573 | `mpcheck109 "<lab> mp"` — one check a pass recorded since the last reading | each pass as the next row |
| `<LABEL> F16 master pass <label>` (`mpcheck109`) | 2503 | the pass's line in `$MPL109`: `mpre109`'s `fuwin109` and `evo_calls`; `mpost109`'s `evo_calls` and — after a declared (c) — `fusent109` | `<x>\|0\|0\|<x>\|0\|<xs>\|<xs>` against `cand\|opendue\|approvedlive\|evo delta\|rc\|sends\|fus`, `x` the declared count (0 unless (c)), `xs` `x` or `-` where `x` is 0 |
| `<LABEL> F16 option (c): a declared follow-up send was consumed by a master pass …` (`mpcheck109`) | 2507 | — | `none` (a declaration left over FAILs) |
| `<TAG> F16 option (b): …` (`fuage109`) | 2517 | `seedk109 "$BASE109" fu_age <tag> '"beyond_h":48,"phones":[…],"jobs_root":"'"$PD"'"'` | `fu_age\|aged\|<NN,…>\|0\|0\|0\|` (no code) |
| `<TAG> F16 option (b) undone …` (`fuageback109`) | 2522 | `seedk109 "$BASE109" fu_age_back <tag>` | `fu_age_back\|0\|` |
| `<LABEL> Evolution from S0 on …` (`evoz109`, step Z) | 2535 | `$R109/evo-expected.txt` (`evoexp109`'s `TAG N`, `evoout109`'s `TAG N run`) | `<their sum>\|0\|s0` — outside every run exactly the declared calls; no malformed line |

---

## 5. What rehearse.sh calls, per piece (MAP-seed §5), as it touches this layer — built, each line re-read (round 4)

**Accepted as drafted** (round 1 asked for changes that were not needed; each works with these readers as they stand):
`wb109` passing `"$(fnow104)"` and `"$DEPLOY109"` (`rehearse.sh:1286`; a byte-identical copy of the script: `sql=same`
reads the same); `kb109` passing `"$H109/basekb/$P"` (`kb_seed` joins `tools/knowledge_seed.json` onto a plugin root) and
`"$(pinroot109)"` (`:1287`); `prods109` and `kyc109` passing `"$FWN109"` (`:1268`, `:1270`; `cat=names`: one spelling per
item, which is the one `kyc_add` writes); `ucat109 … "${PRODIDS109:--}"` (`:1269`); `uplans109 … plans108` (`:1265`);
`ureq109 … service-plans` (with or without the slash); `read109 fu` through `"$BASE109"` (a 3767406 tree — no `ref/base`
tree is needed) with `"$FUMAX109"` as its third argument; the copy built inline at `$H109/fucopy` (`:3211–3222`; no
`cpy109` exists or is needed); no `kb-base.json` (nobody makes one, nobody needs one). Comment only: `logmig109`'s fields
(`:1260`) are `ok092= partial092= warning092= ok093= partial093= warning093= w071= pcause093= mk= mkt= size= okoff092=
okoff093= paroff093= owner= lines=` (no `trim=`).

**Built — what rehearse.sh calls (the round-3 "to change" items, every one now in the final skeleton):**
1. **`settle109`, never `nd_settle`** (the seed's names bind): pre5a calls `seedk109 "$BASE109" settle109 pre5-nd
   '"for":"nd_make"'` and expects the ops `nd_make|settle109` (`rehearse.sh:3060–3095`); its refusal branch in the seed's
   interface order — ONE FAIL by code, then 109-pre5a′ `kept109` 0, then `nd_back pre5-nd` only where it is not 0
   (`:3079–3092`, F14).
2. **F16 as decided (§3 F16, §4 pre6-0 … 6d)** — `rehearse.sh:3132–3275`; `fuwin109` `:1276`, `fumax109` `:1277`:
   - pre6-0 reads `fumax109` → `FUMAX109` (`:3144`) and `fuwin109` with it → `FUMAXN109` (`:3145`); `unusable` or `unread:`
     is a FAIL (`:3146–3148`);
   - every `fu_age`, `fu_add` and `settle109 {"for":"fu_age"}` carries `"jobs_root":"$PD"` (`:3157`, `:3161`, `:3224`,
     `:3227`); `read109 fu` takes `"${FUMAX109:--}"` as its third argument (`:3225`);
   - pre6a asserts the max age read twice the same (109-pre6a″, `:3200–3205`), writes `shift_s=`, `ids=` and `fuids=` into
     `$R109/fu_age-pre6-age.ids` (0600) and asserts each list's sha16 and count (109-pre6a″′, `:3166–3171`);
   - pre6a's `*)` branch (`:3183–3197`) in the seed's interface order — ONE FAIL naming the code, then 109-pre6a″′
     `kept109` 0, then `fu_age_back pre6-age` only where it is not 0 — and a `settle109` refusal's branch (`:3173–3178`);
   - pre6d (round 4, FS-18): `fuwin109` before the pass (`expire=`, `open=`, `approved=`) and after it; `open` = O − X,
     `approved` = A, followup_close's own line `closed=0 expired=X` (none where X is 0) (`:3266–3275`).
3. **`rq109 places109`** where a case reads a key's class in k, s, p and d (`KEY=k:…,s:…,p:…,d:…`; round 1's Python
   `keys109`, renamed; the shell function `keys109 [K-FILE]` of `work/partD.sh` keeps its name and its own form,
   `<key>:<p><d><k><s>` with `-`/`x`/`?`, for the eight new keys) — `places109` at `rehearse.sh:1285`, `keys109` at `:1295`.
   Each F-row says which form its expectation is written in.
4. **Refusals matched by code** (§1's complete list): `seedcode109` (`:1345`) reads `family:word` from `none(…)`, its
   twelve families every family of the list; a refusal with none reads `refused:nocode`. The partH notes quote the list at
   `:3548–3559`.
5. **0d:** the three helpers present, parsing (`python3 -I -c 'ast.parse…'`, `php -l`), and no `__pycache__` beside them —
   `work/partA.sh:298–301` (the same lines of `rehearse.sh`: partA is its head).
6. **infra h:** the H12 proof in **both** shapes before any case that needs it: the expected lines computed (`H12SX109`,
   `H12TX109`, `:2159–2160`), both `read109 h12proof` runs (`:2164–2165`), stray gating H12 (`H12OK109`, `:2167`, with the
   shell proof `h12proof109`, `:2144`), trigger gating F17b/F17c (`H12TRG109`, `:2168`); checked at `:2169–2172`.
7. **infra m (`cleanup109`, `:2615–2651`; its check `:2655`):** `stray093_undo` where `idx_wph_conv` is a TABLE (never an
   index: the undo refuses to touch 093's own); `p093trg_undo` where `rh109_p093` stands; then the same guarded Python drops
   exactly that object; `$H109/fucopy` and the h12p folders removed; a note where `KEEP109` is not empty as the run ends.
8. **infra n (`:2706–2719`):** the readers' controls, exactly as F1 lists them — `fumax109`, `fuwin109`, the copy marker
   absent, FS-7's two sentence readings agreeing, and `mg093r109` (round 4: both now called).
9. **`snap109` (`:2401`) / `reset109` (`:2537–2574`):** the repair's backups counted and moved (FX-7); `kept109` 0 at S0
   (pre5a and pre6a settle their plants with `settle109`; nothing else is ever settled); after it puts S0 back,
   `'<lab> fw'` — `fuwin109` → `win=0 cand=0 openwin=0 opendue=0 approvedlive=0 sql=same` (`:2570–2572`) — and
   `'<lab> mp'` — `mpcheck109` (`:2573`). A helper that puts S1 back (build step 3) makes the same two readings.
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
      `"$EXPECTED_PLUGIN_COMMIT"` and `"$BASELINE_COMMIT"`, and two returns, `"$ref"` and `"$DEPLOY_REF"` — and exactly
      three code lines naming `bash "$REPO/scripts/deploy-hybrid.sh"`: two executed deploys, each in the function of, and
      one or two lines after, a forward checkout of a pinned commit; and one `--check`, on the line
      `echo "  --check says:"; bash "$REPO/scripts/deploy-hybrid.sh" --check 2>&1 | sed 's/^/     /'`** (five spaces in the
      `sed`, byte for byte; FS-12: it installs nothing — it reads the working tree's `manifest.json` for its existence
      alone, the container's record and Git's history, prints, and exits at deploy-hybrid.sh's line 106); the deploy's
      forward checkout is inside `if [ -n "$PIN_CHECKOUT" ]`, and each script assigns `PIN_CHECKOUT=1` exactly once, at
      the top level. **Control:** over the fifteen, `checkout -q` lines total **60** (forward 30, returns 30),
      deploy-hybrid lines **45** (executed deploys 30, `--check` 15). Built: `ch4rule109` (`rehearse.sh:384–421`) prints
      `dh=` (the executed deploys) and `dhc=` (the `--check` lines), the expected `CH4X109` computed from the count of
      scripts (`:424`: `co=60 fwd=30 ret=30 dh=30 dhc=15 pin=15`), refused before any section where it does not hold
      (`:425`), and checked as 109-0g (`:1171–1172`);
    - controls: CH-1's diff over `scripts/harness/deploy-5.18.108/` is non-empty; CH-3's grep finds `deploy-hybrid.sh`
      in the same set.
11. **F16's per-case rule (every case built in step 3):** the plumbing at `:2415–2536` (`mpre109`, `mpost109`,
    `mplast109`, `mwrap109`, `evoexp109`, `evoout109`, `mpcheck109`, `fuage109`, `fuageback109`, `evoz109`), installed at
    109-pre12″ (`:3527–3540`); the partH notes bind it (`:3541–3630`), and each step's `# F16:` line names its option
    (`:3632` … `:3692`). Option (c) is asserted by its rows SENT (round 4: `fusent109`); a webhook reply by `evoout109`.
12. **109-10's Evolution reading:** `evoz109` (`:2524–2536`) — calls outside every run since S0 = the sum of
    `$R109/evo-expected.txt`, follow-up sends and webhook replies said apart; any other call FAILs, naming its pass.
13. **F17a:** `boot109 <LABEL>` (`:1938`; `f17a-1` … `f17a-3`); rounds driven by each pad's own
    `p093_dropped_by_halving`/`p093_kept_by_halving`, P′ checked against `paroff093_after`, at most three, NOT ESTABLISHED
    after; `mlog_back` in reverse order.
14. **Expected keep counts:** wherever a case expects `kept109` above 0, it reads the sum of the live tags' `kept_files`
    (F28b: `sd109 "$L93C109" kept_files`, 3), never a number typed from a tag count.
15. **`TMPDIR="$H109/v"`** in `seed109`'s and `read109`'s `env` (`:1336`, `:1348`) and in the three hooks' seed runs
    (`:2219`, `:2222`, `:2234`, round 4), so that even SQLite's own unlinked temporary files stand in the sandbox (§1).

**Round 4 — the interface of this half's new readers, and what the skeleton reads of them:**
- **`rq109 fuwin`** prints three more fields, after `approvedlive=` and before `max_h=`: `expire=<n|differs|absent>`,
  `expireappr=<n|differs|absent>`, `closable=<n|differs|absent>` (FS-18). **Settled after round 4's check (by hand,
  28 Dec):** the skeleton now reads all three at pre6d; its want is **open − expire : approved − expireappr**, and a new
  check **`109-pre6d-0`**, before the pass, wants `closable=0` (its message carries the whole fuwin line), so the close
  line's `closed=0` stands guarded. The decision's first wording, kept as the record of why:** `approved` as many as before holds only where `expireappr` is 0 (with every open row stale
  and ≤ 200 open, expireStale closes every one, so `expireappr` = A and the exact reading is A − expireappr); and
  `closed=0` only where `closable` is 0 (and the opt-out case, not ported, is 0 too) — both now in the want, above.
- **`rq109 fusent DB SINCE PHONES`** (new, argv length 5): SINCE an epoch `^[0-9]{9,11}$`, PHONES comma-joined digit
  strings `^[0-9]{6,15}$`, all different; read-only through `ro()`; one line `fusent=read sends=<n> fus=<m>` — `n` the
  `followup_sends` rows joined to their follow-up whose `sent_at` ≥ `gmdate(SINCE)` and whose follow-up's phone (digits) is
  one of PHONES, `m` the follow-ups on those phones whose `last_sent_at` ≥ `gmdate(SINCE)`; `absent` for a table the book
  lacks; `unread:<Error>`, exit 3, otherwise. Called as `fusent109 SINCE PHONES [DATA]` (`:1282`) by `mpost109` (`:2458`),
  PHONES `ph109 NN` with the `+` removed (`2567001090NN`).
- **Hours in one form** (FS-19): `fumax=`, `fuwin`'s `max_h=`, `read109 fu`'s `max_h=` and the seed's `max_age_h` (through
  `sd109`) agree to the bit; the skeleton's `FUMAXN109%%.*` (`:3223`) and its `[!0-9.]` test (`:3146`) read the same words.
- **Two new refusal codes**, `(fuage:failed)` and `(keep:notone)`: `seedcode109`'s families already cover both; the partH
  list (`:3548–3559`) lacks them — it says that a code the seed half gives a code-less path joins it, so the skeleton half
  adds them there.

---

## 6. Ops and readers, at a glance

**rh109-seed.php** — carried: `store_keys109`, `setk109`, `ledger092`, `cq_add`, `whlog_add`, `sc_add` (each with its
undo/back). New: `taxtext109`, `ledger093`, `p093trg`, `stray093`, `mlog_add`, `mlog_pad` (`{"over":n}`, round 2),
`mlog_back`, `wb_add`, `wb_drop`, `wb_back`, `nd_make`, `nd_back`, `kyc_add`, `kyc_back`, `fu_add` (a copy only, round 2;
round 3: three ways, `jobs_root`), `fu_back` (a copy only, round 3), **`fu_age`, `fu_age_back`** (round 2; round 3:
`phones`, `jobs_root`, the full record), `kb_edit`, `kb_back`, `settle109` (`{"for":"nd_make"|"fu_age"[,"jobs_root"]}`).
There is no `nd_settle`. Every op takes `keep` and `tag`; the field rules are in the file's header. Every answer carries
`kept_files`; every keep names its data folder (`keep:otherdata`). Round 4: no refusal a case reads goes out without a
code (`(fuage:failed)`, `(nd:notmade)` for anything that threw after the keep, `(keep:notone)` for the book keep itself);
the scan's default is read from the jobs' own `cron/followup_scan.php`; `max_age_h` written under
`serialize_precision -1` (FS-19).

**rh109q.py** — `verbs109`, `ledger`, `ledgerx`, `logmig`, `sched`, `evstat`, `bookdig`, `plans109` (`plans108`),
`req109`, `blocks109`, `prods109`, `ucat109`, `kyc109`, `wb109`, `kb109`, `qw109`, `sentences109`, `mg093r`,
**`places109`** (round 1's `keys109`, renamed), **`fuwin`** (round 2; round 4: `expire=`, `expireappr=`, `closable=`,
FS-18), **`fumax KF PF DF ROOT`** (round 3), **`fusent DB SINCE PHONES`** (round 4: F16 option (c)'s rows sent). Hours in
one form (`hours_word`, FS-19).

**rh109-read.php** — `fu` (round 3: optional MAXAGE, `max_h=` printed last; round 4: the scan's default from ROOT's text,
`max_h` in FS-19's form, `fu=unread(hours)` otherwise), `wbshow`, `sentences`, `h12proof` (`stray` and `trigger`).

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
| **Round 2 — CH-4's four checkout lines** | FS-12; §5 item 10 (round 3: and three deploy-hybrid lines, one a `--check`). |
| **Round 3 — F16's consequence: follow-ups ON from S0** | F16's per-case rule: three options, each with its exact calls (`fu_age`'s `phones` for (b)); the cases of MAP-rehearse §6 named one by one — none brings an inbound message (FS-17); every master pass from S0 on bracketed by `evo_calls` and `fuwin109`; `reset109` asserts the window empty; 109-10's Evolution reading = the sum of `$R109/evo-expected.txt`. |
| **Round 3 — a step's temporary files** | §1: none of the three helpers writes under `/tmp` (the seed's `tempnam()` euid fallback replaced by `/proc/self/status`); `TMPDIR="$H109/v"` for `seed109` and `read109` (§5 item 15). The cut body and the snapshot's rules are the skeleton half's. |
| **Round 3 — a SIGKILLed step; the record window** | The skeleton half's (`seq109.sh`, `devres109.sh`, `devsnap109.sh`). This layer's part: a keep belongs to one data folder (`keep:otherdata`) and S0's two plants never leave a keep on a refusal, so an interrupted step's leftover keep can neither be put back into another folder nor reach S0. |
| **Round 4 — `/tmp` entries made during a step** | The snapshot carries only `$SB` and the start snapshot's own entries; the step's own new entries are removed at its EXIT; any other is ONE FAIL naming it (the skeleton half's `tmprule109`, `DR109_TMPOWN`). This layer's part (§1): every PHP run of it — `seed109`, `read109` and, round 4, the three hooks — has `TMPDIR="$H109/v"`; the Python readers write nothing; SQLite's `etilqs_*` is a step's own name, so even one that outlived its process is removed, never carried. |
| **Round 4 — pre6d and `expireStale`** | FS-18, F16 step 6: `rh109q.py fuwin`'s `expire=` (expireStale's own query, its fragments asserted in ROOT's texts), read before the pass under its clock and max age; the skeleton asserts `open` = O − X, `approved` = A, followup_close's line `closed=0 expired=X`, Evolution unchanged. fu_age is unchanged: the rows it aged are what expireStale then closes, by the product's own rule. `expireappr=` and `closable=` beside it give the exact readings where the decision's two assumptions do not hold (§5, round-4 interface). |
| **Round 4 — the refusal branches in the seed's interface order** | F14 (pre5a, `rehearse.sh:3079–3092`) and F16 step 2 (pre6a, `:3183–3197`): ONE FAIL naming the code, THEN `kept109` 0 (109-pre5a′, 109-pre6a″′), the undo only where `kept109` is not 0. The seed makes the code always there (`(nd:notmade)`, `(fuage:failed)`, `(keep:notone)`; a code-less answer reads `refused:nocode`). |
| **Round 4 — F16 option (c) asserts its rows sent** | `rh109q.py fusent` (new mode), read by `mpost109` through `fusent109` right after the declared pass; `mpcheck109` asserts `sends` and `fus` equal to the declared count (F16, §4's `F16 master pass` row). |
| **Round 4 — a webhook reply is a run call** | `evoout109 <tag> <n>` writes `<tag> <n> run` into `$R109/evo-expected.txt`; `evoz109` sums both forms and says each apart (F16). |
| **Round 4 — FIXTURES in line with the final skeleton** | Every `rehearse.sh` and `work/part*.sh` line this file cites re-read in the final files; every 109-pre label in its own bytes (§4), round 3's four and `reset109`'s `fw`/`mp` among them; F1 lists exactly the readers 109-infra n calls. |

**Round 3's check of this half, each item taken (round 4):**

| Item | Finding | How |
|---|---|---|
| NP1 (important) | pre6d expected `open=` and `approved=` unchanged; `followup_close`'s `expireStale` closes every open enquiry follow-up fu_age aged (and any the chain left stale) | Decided: COUNT it. `rh109q.py fuwin` answers `expire=` (expireStale's own query, its fragments asserted in ROOT's texts), the skeleton expects `open` = O − X and the close line `closed=0 expired=X` (FS-18, F16 step 6, §4 `109-pre6d`). Beside it `expireappr=` (the approved drafts that leave `approved` with those rows) and `closable=` (the loop's closes, a lower bound): the exact readings where the decision's "approved as many as before" and `closed=0` do not hold — a loud FAIL until then (§5). |
| NP2 | Code-less refusals inside nd_make's and fu_age's self-put-back blocks and from the book keep | `(nd:notmade)` and new `(fuage:failed)` in front of any message without a code; the book keep's new `(keep:notone)`, its own files taken away first (nothing kept). `rh109_coded()` is the test, `seedcode109`'s twelve families. In the seed's header, §1 and §5; the partH list gains them on the skeleton's side (§5). |
| NP3 | The nd_back rule after a failed self-back was prescribed for fu_age only | F14 and §4: ONE FAIL by code, 109-pre5a′ `kept109` 0, `nd_back pre5-nd` only where it is not 0 (`rehearse.sh:3079–3092`), as pre6a. |
| NP4 | Option (c) said nothing of the passes after its send | F16: the sending pass is the case's last before `reset109`, or (b) ages the conversations out first, or the next stage is another (c) — else `opendue ≥ 1` FAILs (`mpcheck109`). |
| NP5 | The three hooks ran the seed without `TMPDIR` | Built on the skeleton's side (`rehearse.sh:2219`, `:2222`, `:2234`); §1 says so, with the hooks' roots and tags. |
| NP6 | FS-17 said no case "runs `rh104-live.php`" — every master pass does | FS-17: no case runs a MESSAGE mode of it; `master104` uses its `schedule` mode only (H104 `rehearse.sh:1277`). |
| NP7 | FS-12's `--check` line misquoted (two spaces, not five) | Quoted byte for byte in FS-12 and §5 item 10; `ch4rule109` matches the line only up to `--check`. |
| NP8 | Hours printed three ways; `FUMAX109` truncated; the seed's 336 typed | One form in every reader (FS-19): a whole number, else the shortest round-trip decimal (Python `repr`; PHP under `serialize_precision -1`); 1e9 hours or more, or a form needing an exponent, refused everywhere. The scan's default read from the jobs' own `followup_scan.php` by fumax's pattern in the seed and in `read109 fu`. |
| IM | Every citation stale against the round-3 skeleton | Every line re-read in the FINAL round-4 skeleton (sha256 `e898f57d…`); the header names the files' hashes. |
| IM | §4 lacked round 3's labels; prime glyphs where the skeleton uses ASCII | §4 rebuilt: every label in the skeleton's own bytes and lines, `109-pre5a′`, `109-pre6a″`, `109-pre6a″′`, `109-pre12″`, `reset109`'s `'<lab> fw'`/`'<lab> mp'` and `mpcheck109`'s per-pass label included. |
| IM | F1 listed two infra-n readers the skeleton never called, and a fuwin reading that belongs to `109-pre6a'` | Both now called by 109-infra n (`rehearse.sh:2714`, checked at `:2717–2719`); F1 restated to exactly that check; the fuwin zero moved to 109-pre6a', its control 109-pre6b'. |
| IM | pre6d's `open:approved` "same" wrong against the jobs | As NP1. |
| IM | Hooks bypassed `seed109`'s `TMPDIR` | As NP5. |
| Partly (§4 numbering; NP7; citations; a step's `/tmp` files) | Round 3's labels missing; citations stale; the hooks' `TMPDIR` | As the three IM rows above; and round 4's `/tmp` rule as it binds this layer (§1). |

**Round 2's check of this half, each item taken (round 3):**

| Item | Finding | How |
|---|---|---|
| NP1 | Follow-ups ON from S0: a case that brings an inbound message and moves the clock ≥ 24 h may send through Evolution, caught only at 109-10 | F16's per-case rule (options (a), (b), (c) with their calls; every pass bracketed; `reset109`'s reading; 109-10's sum); F13 scoped to the chain's conversations; the cases named one by one (FS-17: none as mapped). |
| NP2 | F28b expected `kept109 1`; it counts files (3) | `kept_files` in every answer; F28b `kept109` = `sd109 "$L93C109" kept_files` = 3; a book keep is exactly 3 files (FS-16). |
| NP3 | FUMAX109 from k alone; the seed read p from a Git tree; nothing compared them | `jobs_root` (the seed reads p from `$PD`), `max_from`/`max_unread` in every branch; `rq109 fumax` → FUMAX109; F16 asserts the two readings equal (FS-15). |
| NP4 | fu_add labelled `in` a thread between max and max + 24 | Three ways: `in` ≤ max − 1, `out` ≥ max + 24, between refused `(fuadd:edge)`; `past_quiet`. |
| NP5 | A book keep did not record its folder; fu_back had no marker check | Every keep records the data folder's real path; every undo refuses another `(keep:otherdata)`; fu_back refuses without the marker `(fuback:notcopy)`; infra n and pre8 assert `$DATA/.rh109-copy` absent. |
| NP6 | fu_age's record: 40 ids and a rounded shift | `ids_all`, `fuids_all`, `fuids_sha`, `shift_s` (exact); the step writes them to `$R109/fu_age-pre6-age.ids`. |
| NP7 | "to add" for things the skeleton defines | Each now "built" with its line (round 4: every line re-read in the final skeleton; nothing "to change" left, §5). |
| NP8 | FS-12/CH-4 said deploy-hybrid runs twice; each script has a third, `--check` | FS-12 and CH-4 name all three lines (2 deploys + 1 `--check`, 45 over the fifteen) and why the `--check` is harmless; `ch4rule109` to print `dhc=`. |
| NP9 | F17's expected line typed a hash | `cks=${PIN093MD5_109:0:16}`. |
| NP10 | F17a asserted P′ < 131072 without a basis | Each pad's own `p093_*_by_halving` drives the rounds; `paroff093_after` gives P′ (the runner's 54-byte trim line counted); at most three rounds, NOT ESTABLISHED after. |
| NP11 | An accepted setk109/taxtext109 appends boot lines to migration.log, unsaid | Said in the op's `what`, its answer's `mlog=`, §1 and F28; F28 reads the log only before its first accepted `setk109`. |
| NP12 | `(bootsafe:nomigrations)`, `(bootsafe:unread:<file>)` missing from the lists | In all three lists (the seed's header, §1, the interface). |
| IM | pre6a's `*)` branch left fu_age's keep after a refusal | fu_age (and nd_make) put the book back themselves on a refusal after the keep; the branch asserts `kept109` 0 and runs `fu_age_back` only where it is not 0. |
| IM | F17a wrote `boot109` with no LABEL; §4 missed labels | `boot109 f17a-<k>`, `boot109 f20d`; §4 lists every label of `rehearse.sh:2791–3540` (round 4: in the skeleton's own bytes, round 3's four included). |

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
| 13 | F17b/F17c had no proof gate | The trigger shape's proof gates them (`H12TRG109`, built: `rehearse.sh:2168`); otherwise not run, one explicit FAIL. |

## 8. The two maps differ — how this draft resolves each

| Point | MAP-seed | MAP-rehearse | Here |
|---|---|---|---|
| H12's plant and hook | `.p093touch` → `p093trg` (sc missing) | §3.3 `.part093touch109` → `stray093` (6/6), `.part093keep109` | **MAP-rehearse §3.3 followed, as the later amendment.** Both maps were committed together (3d9be04, 27 Dec), but MAP-rehearse's open question 3 on exactly this hook was decided afterwards ("H12's real PARTIAL accepted only after its in-memory proof"), which makes §3.3's H12 the binding text. MAP-seed's `p093trg` stays as F17c, a `hold109` action (no hook of its own). |
| H13, H14 | `.o093touch[=comment\|shape]` (F18), `.noowner109` (F23) | `.mgread109`, `.mg093read109` (F20 b, c) | **MAP-seed's names win** (the rule: no later amendment covers these). Different hooks for different purposes under colliding numbers; the names bind, the numbers do not. F20 (b) and (c) follow MAP-seed's means (a lock-holder; 017 at mode 000, kept by `pk109`); MAP-rehearse's two docker hooks are not this layer's and need no seed op. |
| 109-pre's numbering | pre0, 0d, 0q, 1 … 12 (§6) | pre0 … 12, other meanings (§5) | Keyed to the rehearse draft's own labels (partG: pre0 … 12 with 0d, 2b, 2c, 5a, 5b, 6b; round 2 adds 6-0, 6a, 6c, 6d; round 3 adds 5a′, 6a″, 6a″′ and 12″ in prime glyphs), each in the skeleton's own bytes, with a MAP-seed column (§4). |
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
- **Round 3, reasoned and not measured:** that SQLite's backup of the WAL book leaves a WAL header on the copy, and that a
  fresh connection's read followed by `journal_mode = DELETE` makes it a rollback-journal file with no `-wal`/`-shm`
  (FS-16). The seed does not rely on the reasoning: it reads bytes 18–19 back from the file and refuses the keep where
  they are not 1 and 1, or a `-wal`/`-shm` stands — so a wrong assumption stops the first plant loudly, in the
  development trial.
- **Round 3:** `rq109 fumax`'s "readable by the book's owner" is read from mode bits (it runs as root); an ACL or a
  folder's search permission it cannot see would show as a disagreement with the seed's `max_unread`, which F16 asserts
  — a FAIL, never a silent difference.
- The SQLite error text for H12's stray (`there is already a table named idx_wph_conv`) and for the trigger (`rh109
  planted partial` within PDO's message) is what `h12proof` asserts; it was not executed here.
- `fu_age` has not met the chain's real book: how many conversations it ages, and whether any stamp is not of the
  release's form (`fuage:unparsed`), are the development trial's first reading. Its effect on the other readers of
  `last_customer_at` (wa_watchdog, AlertService, OfferAudience) is recorded, not measured.
- Whether the chain keeps 071's checksum mismatch (so that a boot writes a line, F17a) is unmeasured; F17a says NOT
  ESTABLISHED where it does not.
- rehearse.sh's own pieces (hooks, typist, sweeps, steps, the pre6 split, `fuwin109`, `H12TRG109`, the F16 plumbing —
  all built) are the other half's; §5 lists what they call (items 1–15, each with its line in the final skeleton) and the
  interface of this half's round-4 readers.
- **Round 4, reasoned from the jobs' code and not measured:** how many open enquiry follow-ups and approved drafts the
  chain leaves (`open=`, `approved=` at 109-pre6-0), so whether pre6d's `expire=` is 0, and whether `expireappr=` and
  `closable=` are 0 as the decision's expectation needs (FS-18) — the development trial's first reading at 109-pre6d,
  where a difference FAILs with the readings beside it. `closable=` does not port the loop's opt-out case; where
  `followup_close` closes more than it says, the line's `closed=` shows it. Where more than 200 rows are open the loop's and
  expireStale's selections depend on SQLite's order among equal `due_at`/`last_customer_at` values, the same engine in PHP
  and Python but unmeasured here.
- **Round 4:** requests per follow-up send are NOT ESTABLISHED (one assumed; the first (c) case measures it, F16);
  `fusent`'s reading has met no real send (no (c) case is built yet).
- **Round 4:** that PHP's `json_encode` under `serialize_precision -1` and Python's `repr` give the same shortest decimal for
  every double is reasoned (both shortest round-trip), not measured; only `read109 fu`'s `max_h` depends on it — the
  seed's `max_age_h` reaches the comparison through `sd109`, Python's own `repr` of the same double — and a difference
  FAILs 109-pre6b loudly. The chain's value is whole (336, set by H106 1i6), so none of this is exercised unless the
  production configuration differs.
