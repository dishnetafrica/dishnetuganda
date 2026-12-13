# 5.18.107 rehearsal machinery, for 5.18.108 (13 Dec; a read-only map for `scripts/harness/deploy-5.18.108/`, to be built)

This map plays the role for 5.18.108 that `wip/rehearsal-5.18.107/map-mechanics.md` played for 5.18.107. Every path is under `/home/user/dishnetuganda` unless it is absolute.

**Abbreviations**

| Short | File |
|---|---|
| **R7** | `scripts/harness/deploy-5.18.107/rehearse.sh` (2,135 lines) |
| **R6** | `scripts/harness/deploy-5.18.106/rehearse.sh` |
| **R4** | `scripts/harness/deploy-5.18.104/rehearse.sh` |
| **R99** | `scripts/harness/deploy-5.18.99/rehearse.sh` |
| **R102** | `scripts/harness/deploy-5.18.102/rehearse.sh` |
| **ROOT** | `scripts/harness/quarantine-stray-store/rehearse.sh` |
| **S7** | `scripts/deploy-5.18.107.sh` (16,306 lines) |
| **I8** | the interim build, `/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/qfb/review108/deploy-5.18.108.interim2.sh` (16,448 lines) |
| **D77** | `docs/77-uganda-quotation-fields-5-18-108-design.md` |
| **D07** | `docs/07-change-control.md` |
| **DS8 / DR8** | `wip/rehearsal-5.18.108/dev/devsnap108.sh` and `devres108.sh` |
| **CF** | `wip/rehearsal-5.18.108/dev/chain1-failures.md`, as of HEAD `c060703`. It gained two lines while this map was being made. |

---

## 1. The cut

### 1.1 The anchor and its assertions (R7 read directly)

**The anchor** is R7:2002, exactly once (0-based index 2001, more than 1900):
`echo; echo "== 107-10. what the rehearsal left behind, over 104's, 105's, 106's and 107's records alike: the sweeps, the fixtures' leftovers, the chain's failure files =="`
DS8:14–19 already cuts on this text.

**What precedes the anchor:**
- The last `== 107-` heading before it is 107-9's, at R7:1968: `echo; echo "== 107-9. the final redeploy (NS-G1 GO with '0'), …`.
- The last code line is 107-9zz's check, at R7:1993. Its label `"107-9zz the exit: ` occurs once in the cut (DS8:19 asserts the same).
- Lines 1994–2001 are box comments only.
- In 107-cut's shape (R7:153–159) the cut also asserted the last heading and that nothing but comments sits between the last check and the anchor. The 108 cut should carry both assertions.

**The one re-point.** R7:45 `H107_DIR="$(cd "$(dirname "$0")" && pwd)"` becomes `…"$0")/../deploy-5.18.107" && pwd)"`. Assert, as R7:166–174 did for R6:
- the line occurs exactly once;
- the next line starts with `H107_ROOT=` (R7:46);
- there are at least 40 lines before it (there are 44, so 107-cut's bound of ≥50 does not fit);
- it comes before `\nH106_HARNESS107=` (R7:137);
- it is replaced once, the new line is present once and the old one nowhere, with the length arithmetic.

**The other `$0` uses in R7 need no edit.** They are at R7:162, 166 and 167, inside the quoted Python heredoc (inert), and at R7:1356, an awk `$0` inside single quotes.

**The development-runner block** runs from the one line beginning `H108_PREFIX="$(mktemp)"` to the one line that is exactly `rm -f "$H108_PREFIX"`. DR8:87–90 cuts on exactly these two lines, so the rehearsal must carry each once. Everything after them must work in either shell.

**R7's own guards still run when 108 sources the cut** (R7:40–135):
- F107 is pinned with T1 (R7:49–56);
- 5.18.107's partB MEASURED all read measured (R7:59–72);
- `rh107q.py verbs107` and `rh106q.py verbs` give their readings, and the 6-plant control holds (R7:79–113);
- F106 is pinned to the baseline (R7:115–119);
- both wrappers are committed and equal to HEAD (R7:121–124);
- the ROOT carries W.8 (R7:129–134).

R7 then cuts and sources R6 (R7:137–189), which builds the whole chain. A 108 checkout must keep all of this true.

### 1.2 What 107-9 hands over (R7:1962–1993, and what earlier sections left)

| Item | State at the cut | Evidence |
|---|---|---|
| Release serving | `$P107` = `771a3c1` (5.18.107), from 107-9a's `--redeploy`. The record is in short form (deploy-hybrid's `%h`). | R7:1970, check R7:1993 |
| K / Q / W.1 | k (kyc_config.json): K `"0"`, Q absent, W.1 `"0"`. The store row mirrors them, because set_config and the switch tool both save through `PluginConfig::saveOverrides`. | R7:1993 (`nsd107`, R7:1763); 1976 and 1986 run K and W.1 on, then off; `771a3c1:lib/PluginConfig.php:308–358` |
| Ladder steps | Steps 1–6 on (`L2ON107` = `L2ON106`, the chase in claim mode, from 107-pre1). 107-9z's `--after-only` PASSED with them. | R7:290, 813–816, 1992 |
| Settings text | The RH107SECRET- text planted at 107-pre5, in k and the store row (`places k,s`). Its sha prefix is `TX107`. | R7:821–823, 1073 |
| Book | 092 applied: `mig092=1`, `wa_no_ai=table`. D11's deploy applied it after `reset107`; the redeploys kept it. | R7:1132 (107-4b's form), 1753–1761 |
| 107's run folder `$OUT107` | `state-5.18.107.env` plus `.prev-*`, `rollback-state-*.env`, `lk-key-5.18.107`, `ql-key-*`, `cih-rows-*`, backups. The logs of the commands run as printed (`seton-*`/`setoff-*`) sit in `$OUT107` itself until the next `fresh107`. | R7:239, 343–350, 1411 |
| `$R107` | `run-*.txt`, `mutants/`, `logs/`, `case/`, `boot/`, `ucrm/`, `evo/`, `kept/` (should be empty), `nskept`, `stk`, `snap/pre` | R7:240, 705, 1010, 1158 |
| Records links | `$RECS/dnb-5.18.105` → `$OUT105` (from 106-pre1d, R6:914). **There is no `$RECS/dnb-5.18.106` and no `$RECS/dnb-5.18.107`:** R7 has no `ln -s`. | grep of R7 |
| Quarantine | No `qcheck106` after 107-9a's redeploy copy. A14 of any later deploy-mode run needs one. | R7:1970–1993 |
| Clock | `CLKF104` offset, forward only. Beyond the chain's offset, 107 added: +601 s per `master106`, +3 s per H2 firing, +420 s (107-7b), and +2 days + 600 s (107-8Rp, R7:1902). | R7:1334–1337, R6:413–421 |
| Servers | Five are found from the code; devsnap captures every ` -S ` server that names `$SB` (DS8). | see list below |
| Hooks in the stand-ins (all unarmed) | public.php: `rh107c_probe`, `rh107b_probe`, `.noboot107`, `rh107_probe`, `.redirect107(lock)`. docker: `.boot107`, `.rbfail107` (after 106's `.ujfail106` and 104's). datebin/touch: `.plant092touch107`, `.alter092touch107`. evo router: `rh106-refuse.list` (removed). | R7:443–461, 586–638, 535–563, 644–663, 426–429 |
| W.8 | Applied in `$SB/bin/docker` (107-infra g, "carried" or "applied") | R7:486–512 |
| EXIT trap | `cleanup107; <the chain's trap>` | R7:781–789 |
| Counters | `FAIL_PRE107` (R7:207); 107's failures so far are in `$FAILN`/`$PASS` | |

The servers at the cut:
- the web stand-in, relaunched by 107-infra f on the clock with opcache off (R7:471, `WEB_PID`);
- the website (`WEB_OK`);
- the uCRM stand-in `php -S … $U99/rh99-ucrm.php` (R99:772, `U99_PID`);
- the Evolution stand-in (`$SB/evo/router.php`);
- the fake OpenAI/cron stand-ins of 104, if up.

**Cut away with 107-10 and so judged by nobody unless 108-10 carries them** (R7:2002–2135):
- the Evolution and uCRM sums;
- 107's record sweeps: `sweep107`, `sweepx107`, `sweepall107`, `sweepx106_107` and `sweep104_107` are *defined* at R7:2028–2071, after the anchor, so they are **not in the cut**;
- the LK key files;
- the numbers and marker in data;
- the leftovers: LEFT107, weakened copies newer than `DEPLOY107`, empty keep folders, the NA-CA1 sentinel, 071's checksum against `LX4_107`, migration.log's mode;
- the web log;
- 106's and 107's failure files: `AM0_*`, `WF0_*`, `BR0_*`, `ancc106`/`ancc107`;
- the end state.

### 1.3 107 functions 108 can reuse (name, signature, R7 line)

**Release-independent, reusable as they are:**
- `sv107e FILE NAME` (50); `sv107 FILE NAME`, where FILE `""` means DEPLOY107 (223); `q107 MODE ARGS` (247); `kv107 LINE KEY` (248).
- `jv107 KEY`: k's value as JSON, or `absent` (1405).
- `nsd107`: K, Q and W.1 in k (1763).
- `printed107 OUTPUT FRAGMENT` (1404); `hasid107 OUTPUT PREFIX ID` (1764).
- `clkfwd107 SECONDS` (1334); `mstamp107 EPOCH`, using `TZ7_107` (1315).
- `cpr107` (461); `boot107 LABEL` (526; output to `$R107/boot`).
- `seed107 CODE-ROOT OPS-JSON` (738), `seedk107 ROOT OP TAG [FIELDS]` (803) and `sd107 JSON KEY` (747). These use rh107-seed.php, which **requires `RH107_RANGE=2567001070` exactly and refuses any key not in 5.18.107's switches and texts** (`rh107-seed.php:104–115, 282–283`). Usable for 107's ops: book_keep/back, sched*, budget*, log_*, ledger092*/071*, burst, noai, settext.
- `pinroot107` (748: `$H107/pin/$P`, now **771a3c1's tree, the baseline**).
- `ledger107`, `ledgerx107` (its `rows=` field is the ledger count), `log107`, `bookdig107`, `ms107`, `logsha107` and `kept107` (794–801).
- `fxs107 PLACE TAG JSON` and `fxb107 PLACE TAG` (1011–1013), through rh106-seed's `fx_file`. That takes any key, but refuses one already present (`rh106-seed.php:497`), and after 108-pre K/Q/W.1 sit in k. Also `fxsh107` (1062) and `nskept107` (1014).
- `rbcopy107` (1399, reads `$OUT107` only).
- The chain's helpers: `keep106`/`back106`, `mark106`/`cut106`, `qcheck106`, `master106`, `idle104`, `sf104c`, `setcfg106 KEY VALUE`, `seed106r`, `refuse106`, `evopost106`, `lock106`, `pubget`, `standin_page`, `v1read102`, `install_commit`, `dsnap104`/`drest104`, `u99_set`, `u99_state_102`, `clk_to104`/`fnow104`/`kday104`, `check`/`has`/`fails`/`okline`/`noteline`/`live`/`inst_ver`/`data94`.

**Release-bound (re-point to 108; see §2):**
- `LOGW107` (243), `digest107` (256), `left107` (269), `installed107 COMMIT` (270), `onall107 OUTPUT` (284), `expect107 STEP=STATE…` (285).
- `keysum107`, `backups107`, `states107` (296–298).
- `run107 [--answer W] [--hold F] [--script S] [--env K=V]… OPTS` (299), `run107c` (323), `run_line107c WORD LINE` (324).
- `last107`, `rc107`, `secs107`, `fresh107`, `tidy107 CASE`, `went107`, `quiet107`, `nogo107 LABEL TEXT OUT DIGEST LIVE`, `checkgo107 OUT`, `sget107 FILE KEY` (340–360).
- `aft107 LABEL VERDICT [STEP=STATE…]` (361); `rbx107 LABEL` (378).
- `hold107 LABEL KEY ANSWER [--script S] [--opt O] -- ACTION…` (392), `csb1run107` (407), `rbhold107` (408), `pollrun107` (409).
- `LEFT107` (413); `arm107 [lock]` (643).
- `anc107`, `weak107`, `ancc107`, `mutant107 NAME KEY… -- ARGS` (669–704).
- `snap107`, `snapeq107`, `reset107 LABEL` (706–737); `ph107 NN` (756); `cleanup107` (781).
- `ao107` (1157); `sdrop107`, `sback107`, `back4_107` (1159–1164); `schedL107`, `schedat107`, `schedath107` (1338–1340).
- `rbno107 [ANSWER] [--env K=V]` (1393); `rbq107` (1400); `worker107` (1476).
- `verd107 OUTPUT` (1527); `dep107` (1533); `dfail107` (1534); `pin092_107` (1535).
- `mig3_107` (1566), `arm4_107` (1592), `rbset107` (1752), `dredeploy107 LABEL` (1753), `plant2_107` (1811), `v1run107 LABEL [SCRIPT]` (1920).

**107 variables 108 reads:**
- **Pins and lists:** `P107`, `P107F`, `V107`, `B107`, `B107F`, `BV107`, `REL107`, `DEPLOY107`, `OUT107`, `STATE107`, `LKF107`, `R107`, `H107`, `ONP107`, `L2ON107`, `ADDED107`, `CHANGED107`, `CM107`, `ALLCSV107`, `SETCSV107`, `STEPMAP107`, `LAD107`. 108's baseline must equal 107's pin, read from both scripts, exactly as R7:233–234 did with `B107F` = `P106F`.
- **Commands printed by 5.18.107:** `KON107`, `QON107`, `W1ON107` (R7:1411; equal to `K9ON_107`/`Q9ON_107`/`W9ON_107`, R7:1973–1975), `KOFF107`, `QOFF107` (1432) and `BDOFF107`, `BDDR107` (1125).
- **Patterns:** `PR107`, `RX107`, `FORMS107`, `NM107F`, `$R107/phones107.txt`, `NAMES104` (with 107's 100 numbers appended, R7:767).
- **Text and folders:** `TX107`, `SETTXT107`, `P107R` (= `$PD`), `TZ7_107`, `NAS107`, `SNAP107`, `KEEP107`, `STK107`, `NSK107`, `AN107`.
- **Baselines for 108-10:** `AM0_107`, `WF0_107`, `BR0_107`, `ST0_107`, `WL0_107`/`WF0X_107` (since 107-infra f's relaunch), `LX4_107` (its `cks071`), `EVO0_107`, `FAIL_PRE107`, `TRAP0_107`.

### 1.4 The assertions a 108-cut must carry (as R7:176–206 did for R6)

**(a) Each of these starts exactly one line of the cut** (checked with Python on R7 up to the anchor; each reads 1):
- `H106_HARNESS107=`, `DEPLOY107=`, `OUT107="$SB/out107"; mkdir -p "$OUT107"; STATE107=`, `R107=`, `H107=`, `L2ON107=`, `ONP107=`, `CM107=`, `ADDED107=`, `CHANGED107=`;
- `P107="$(sv107`, `B107="$(sv107`, `REL107=`, `PR107=`, `RX107=`, `FORMS107=`, `NM107F=`, `SNAP107=`, `KEEP107=`, `AN107=`, `STK107=`;
- `P107R=`, `BDOFF107=`, `W1ON107=`, `KOFF107=`, `K9ON_107=`, `TX107=`, `SETTXT107=`, `LAD107=`, `NAS107=`, `TRAP0_107=`, `EVO0_107=`, `AM0_107=`, `ST0_107=`, `WL0_107=`, `TZ7_107=`, `FAIL_PRE107=`;
- and every function head listed in §1.3 written as `name() {`.

`NSK107`, `LX4_107` and `MS0_107` are assigned mid-line (R7:1010, 1148, 1314), so they get the presence check (c) only.

**(b) `declare -F` after sourcing:** the 107 functions of §1.3, plus every 106/105/104 name R7 itself requires (R7:190–200), because 108 calls them through the 107 layer.

**(c) Non-empty:** the §1.3 variables, plus R7:201–205's list.

**(d)** `FAIL_PRE108=$FAILN`.

---

## 2. What is re-pointed one release on

### 2.1 The run folder and the runners

- **Run folder** (R7:239 shape): `OUT108="$SB/out108"`; `STATE108="$OUT108/state-5.18.108.env"`; `LKF108="$OUT108/lk-key-5.18.108"`.

- **Keys I8 writes:**
  - stage B, after DEPLOY: `QF_G1`, `QF_BASE`, `QF_COPY_AT`, `LK_MAP`, `LK_ON`, `LK_SKIP`, `LK_AT` (I8:13957), then `QF_COPY_UNIX` (I8:13961), then `COPY_AT` (I8:13980);
  - `DEPLOYED_AT`, `FROM_COMMIT`, …, `Q_HOLDS_BEFORE`, `REG_BEFORE`/`B2C_BEFORE`/`POL_BEFORE`, `DB_BEFORE`, `BK_BEFORE`/`BANK_BEFORE`/`REDEPLOY`/`WITHOUT_BANK`, `TN_A_*`, `QG3_A`…`QG6_NOTED`, `QLG1_A`…`QCCAT_A` and `CIH_A_*`/`VAULT_A` go to `STATE_W` (I8:13844–13911), which is `rollback-state-$TS.env` in a rollback;
  - `RB_COPY_AT` (I8:13935); `STRAY_Q_FAILED` (I8:15220, 15682).
  - **`MG_G1` and `MG_CA2_SEEN` are no longer written** (I8:13958–13960; QD5). R7's 107-4e reads of them (R7:1141–1143) retire.
  - The key files are `QL_KEY_FILE` and `LK_KEY_FILE` (I8:13894, 13903). The earlier state file is kept as `.prev-$TS` (I8:13849).

- **`fresh108` and `tidy108`:** the same globs as R7:343–350, with `$V108`.

- **`run108`, `run108c`, `run_line108c`:** R7:299–339 with `DNB_OUT="$OUT108"`, `$R108/{rc,exec,scan,tok,vault,ucrm,evo,mutants}`, `run108-$n` in `bad-runs`, and `R108_STREAM`/`R108_MUTANT_OUT`. Keep:
  - `DNB_RECORDS="$RECS"`, because I8:1724 reads `PREV_STATE` from `$RECS/dnb-5.18.107/state-5.18.107.env`, and PREV2–PREV11 = 5.18.106 … 5.18.97 (I8:1731–1750);
  - `GUARD_SECONDS=3`, `RH106_TOUCH=1`, `FAKE_TODAY="$AFTER94"`, `DNB_SALES_LOG_DIR="$SALES104"`, `DNB_REPORT_DIR="$REPORT104"`, `DN_DATA_DIR`, and the `FAKE_*` scan, exec and token hooks.

- **Verdict texts are unchanged in form:**
  - `"  5.18.108 ($MODE): PASSED. Send this LOG FILE back …"` (I8:16243);
  - `"  5.18.108 (after-only): NOT YET — "` (I8:16245);
  - `"  5.18.108 (check): GO — stage A holds."` (I8:16054);
  - `Type DEPLOY` (I8:13946) and `Type ROLLBACK` (I8:13992).

  So `verd108`, `went108`, `checkgo108`, `nogo108` and `quiet108` are R7's with `V108`.

- **ONP108:** built from `DEPLOY108` as R7:281 builds ONP107, asserting none of 107's pairs is lost. `L2ON108="$L2ON107"`.

- **`installed108 COMMIT`:** over `git diff --diff-filter=AM $B108F $P108F -- $P`, tests excluded (R7:270–279). The delta read from Git is 25 non-test files, 3 of them added (lib/FeeProducts, PaymentClaim, QuoteYes). Compute it; never type it.

- **`digest108`:** `lib/SalesFollowupLadder.php` is **not** in 771a3c1→ba8f787's delta, so `LAD108` reads the same as `LAD107`. But the script's own LK reading adds K's, Q's and Part QF's keys as "settings" through its `$X` list (I8:6514–6519; QD12). rbx108's "every ladder key as before" must read that list from DEPLOY108 (asserted once, at run time). Using the ladder's lists alone would leave Part QF's switches and texts unseen.

### 2.2 `aft108`, `rbx108`, `dredeploy108`, `v1run108`

**`aft108`** is R7:361–377 with V108. Every `--after-only` now runs ME-CA2 on `ai_reply` and `inbound_mail` (QD20) and SA-CA1's note (I8:8290).

**`rbx108`** is R7:378–391 with `$B108`/`$BV108` and `installed108 "$B108F"`. Its readings:
- RB108's lines (I8:9007–9091): "nothing of Part QF's to turn off"; the tax texts "read QF-O12's interim sentence … nothing to restore"; the settings-text note; the open-YES-windows count; the QD30 plans note.
- **No 125 s wait.** QD15 retired it; 107's was at S7:8971–8974.
- Then `qcheck106`.

**`dredeploy108`** is R7:1753–1762. Its texts come from I8:
- MG-G1 present: `ok "MG-G1 the copy's migration ledger holds 092 whole …"` (I8:8595);
- MG-CA1 one fresh-copy reading (I8:8531);
- NS-G1's ok on the two new switches, plus the "K's, Q's and W.1's switches as found — reported, never judged" note (I8:7687–7690).

107's "092 already in the copy's ledger, applied by an earlier deploy" and "negative control (092) reset=1" go (QD5).

**`v1run108`** is R7:1920–1928. It arms **`.redirect108`** and expects:
- I8's V1 text and its automatic rollback line: `ROLLING BACK — the public address must never redirect. Every switch kept — K, Q and W.1 as found, 5.18.107's own; quote_fees_enabled and connection_quote_full_enabled read off …` (I8:14032);
- `$B108` serving, exit 1, then `qcheck106`.

### 2.3 The held runs and the boots

- **`hold108`, `csb1run108`, `rbhold108`, `pollrun108`:** R7:392–409 unchanged but for names.
  - Keys: `Type DEPLOY` (I8:13946), `Type ROLLBACK` (I8:13992), `ME-CA1 waiting up to` (I8:8497).
  - **NS-B1 at the DEPLOY hold:** the ACTION must be a **fixture writer**. 5.18.107's `set_config` refuses `quote_fees_enabled` and `connection_quote_full_enabled` as unmanaged (both absent from `771a3c1:tools/set_config.php`'s FLAGS, present at `ba8f787`, by grep). In I8, NS-B1 runs at I8:7727, **before** LK-B1 and before the 6 s pause.

- **`boot108`:** `$H107/boot.php` is generic (R7:514–520), so `boot108` = R7:526–531 writing to `$R108/boot/`.

### 2.4 The hooks: what each 107 trigger is keyed on (decide per hook)

| Hook | Keyed on | Under 108 |
|---|---|---|
| H1 `.noboot107` (R7:450) | Release-independent | Reusable as is |
| H2 `.plant092touch107` / `.alter092touch107` (R7:535–563, under `RH106_TOUCH`) | `.alter092…` appends an RH107SECRET- line to the **installed** 092 | Under 5.18.107, 092 is on disk, so it now fires. In 107 it recorded `nofile` (R7:579–582). Its control must change. |
| H4 `.boot107` (R7:586–606) | Fires only when `.deployed-commit` names P106 | **Never fires under 108.** A `.boot108` would key on P107, but 108 has no first apply (QD5). |
| H6 `.rbfail107` | Expects P107 then P106 | **Never fires.** `.rbfail108` would expect P108 then P107. |
| H5 `.redirect107(lock)` (R7:647–656) | Fires while the installed manifest says `"5.18.107"` | That is now **the baseline**, so it must stay unarmed. 108 needs `.redirect108`/`.redirect108lock` gated on `"5.18.108"`, with an `rh108_probe`, inserted after `.redirect107`'s line before `$page = …`. |

Insertion order assertions, as R7 did:
- docker: after `.rbfail107`'s block, before `row() { grep "^$1|" `;
- public.php: after `'.redirect107'`.

### 2.5 `snap108` and `reset108` (R7:705–737's shape)

Take the snapshot once, at the end of 108-pre:
- `dsnap104 pre108`: the book with the store row (K/Q/W.1 on, the tax texts), the data folder and the vault;
- `migration.log`, `config.json`, `kyc_config.json` and `$PD/data/config.json` by sha256;
- **new:** `$U99/base.json` and `$U99/state.json`, which hold the archived plans.

**`reset108 LABEL`:**
1. Assert `[ "$P107" = "$B108" ]`.
2. `install_commit "$P107"` (ROOT:297–301) and `chown -R 1000:1000 "$PD"`.
3. `drest104 pre108`; restore the files; `tidy108`; `qcheck106`.
4. Run a `--check` and assert:
   - the record names `$P107`;
   - drest prints `same`;
   - **092 is on disk at the pin's sha256** (107 asserted "no 092");
   - `snapeq108` reads `same`;
   - the stand-in's state is its 108-pre base;
   - the check is GO with **MG-G1 present** (I8:8595's text), NS-G1 ok, and SA's notes.

### 2.6 Weakened copies of 5.18.108's script

`anc108`, `weak108`, `ancc108` and `mutant108` are R7:668–704 with `DEPLOY108`, `$SB/anchors108`, `weak108:<key>` lines in `anchor-missing`, and copies at `$REPO/scripts/.NAME.sh`. 108-10f asserts no `.*.sh` newer than `DEPLOY108`, and none newer than `DEPLOY107`, because 107-10f's check was cut.

**The static guard is new.** `rh107q.py verbs107` expects `cmds=BD_OFF_CMD,BD_DRAIN_CMD,W1_ON_CMD printed-only=3` (R7:84), but QD15 retired all three. In I8, `QF_WRAPPER` appears only in a printed `show` line (I8:16200). The display variables are now:
- `QF_FEES_ON_CMD`, `QF_FULL_ON_CMD`, `QF_FULL_OFF_CMD`, `QF_FEES_OFF_CMD` (I8:8986–8989);
- `QF_FULL_REPAIR_CMD`, `QF_FEES_REPAIR_CMD` (I8:8990–8991);
- `QF_RESTORE_CMD` (I8:7480).

A `verbs108` reader is needed, with its expected line measured on the release script.

### 2.7 The number range +2567001080NN: proved free here

Regex, from RX107 one release on: `(^|[^0-9])(\+?256|0)?7001080[0-9]{2}([^0-9]|$)|0700 108 0[0-9]{2}`.

| Where | Hits |
|---|---|
| `scripts/harness` | 0 |
| `dishnet-hybrid-sudan/tests` (fixtures included) | 0 |
| The whole working tree, `.git` excluded | 0 |
| `git grep` at `ba8f787` (whole tree) | 0 |
| `git grep` at `771a3c1` (whole tree) | 0 |

**The control for the harness reading must be 106's range.** It appears literally (`deploy-5.18.106/rehearse.sh:557`, `:576`, `:1823`). 107's range appears in no harness file, because R7 composes its numbers from `PR107` (R7:754); RXC107 used 106's range too (R7:755).

At run time, as 107-infra j did (R7:757–766):
- the sandbox's data, records and `NAMES104` + `FORMS107`;
- a data control that still finds 106's range in `$DATA` (`NDC107 ≥ 1` was read at R7:763).

Then append 108's 100 numbers to `NAMES104`, build `phones108.txt` = `phones107.txt` + 108's, and `FORMS108` through `q105 phones4` (R7:767–771).

### 2.8 Marks, helpers, trap and 108-10

- **Marks:** RH108SECRET- (no `RH108SECRET` or `rh108` exists anywhere in the tree today). `NM108F` = `NM107F` + `RH108SECRET-`.
- **The seed helper:** rh107-seed.php cannot carry 108's range or Part QF's keys (`rh107-seed.php:104–115, 282–283`), so an `rh108-seed.php` with `RH108_RANGE=2567001080` is needed for the store-row plants of the two new switches (NS-G1's s place) and any YES-window (`cq`) rows (QD29).

- **The EXIT trap:** `cleanup108` first, removing 108's triggers and resetting `$U99/state.json` to its base (§3.4). Then `TRAP0_108="$(trap -p EXIT …)"`, which reads `cleanup107; …`, as R7:786–788.

- **108-10's sweeps over 104's to 108's records:**
  - **Re-read 107's lists from R7**, asserted, after 107-10's heading. Each of `sweep107() { `, `sweepx107() { `, `sweepall107() { ` and `sweepx106_107() { ` is a one-line definition (R7:2028–2043), read the way 107-10c'' re-read 104's three (R7:2051–2069).
  - `sweep106` (R6:531) and `sweep105` are still in the shell. 104's three lists are re-read from `$H104_HARNESS105` (R7:2053–2069).
  - Add:
    - `$OUT107`'s printed-command logs (covered by `sweep107`'s `"$OUT107"/*.log`);
    - `$SALES104/tax-wording-now-*.log` (covered by `sweep_files104`'s `"$SALES104"/*.log`, R4:4431);
    - **`$SALES104/tax-wording-kept.json`, which no list covers**;
    - the run-time pattern file of real kit-plan names (§3.4).
  - Carry 107-10a (Evolution: `.n` sums over R108…R105), 107-10b (uCRM GETs only over R108…R104, no `/tmp/dnb-5.18.10[4-8]-*`), 107-10d (lk-key files of 107 *and* 108), 10e, 10f (LEFT108 ⊇ LEFT107), 10g (web log since `WF0X_107`), 10h (107's failure files `AM0_107`→`AM0_108`, `ancc107`), 10i (108's own) and 10j.

---

## 3. Production's state now, through the real writers

### 3.1 K, Q and W.1 on

5.18.107's `tools/set_config.php` manages (FLAGS at `771a3c1:tools/set_config.php:44–247`):
- `quoted_no_prices_enabled` (:141), `quoted_reply_text`, `quoted_alert_cooldown_hours`;
- `connection_quote_enabled` (:150), `connection_quote_transport`, `connection_quote_tax_line`, `connection_quote_closing`;
- `ai_fact_kit_taxes`, `ai_fact_prices`, and the rest of the list.

It does **not** manage `ai_burst_merge_enabled`, `quote_fees_enabled` or `connection_quote_full_enabled` (grep counts 0 at 771a3c1). W.1 is the switch tool's `set` (`tools/sales_followup.php:147–152`, `sf_save` → `saveOverrides`).

**What it writes and prints:**
- It saves through `PluginConfig::saveOverrides` (:672–673): kyc_config.json, then the store row through `mirrorToStore` (`lib/PluginConfig.php:308–392`).
- It prints `\n  <key> = <value>\n` (:690), then the AI SETTINGS listing. The printed command cuts the listing with `sed '/^  AI SETTINGS$/,$d'` and tees `$OUT/seton-<key>-<UTC>.log` (S7:8922–8925).

**The real writers are 5.18.107's own printed commands, run as printed:**
1. `run_line108c "" "$KON107"`, then check `'  quoted_no_prices_enabled = 1'`. The form is 107-9c's (R7:1976–1977); 107-8c0 checks Q the same way (R7:1442–1444).
2. `run_line108c "" "$QON107"`, then check `'  connection_quote_enabled = 1'`.
3. `run_line108c "" "$W1ON107"`, then check `'SET ai_burst_merge_enabled = 1'` (R7:1416–1417).

**Production's order** (D07:17347–17400): K on, then v10, then Q on, then the `--after-only`, then W.1 on (1 Dec 07:00:06 UTC), then the final `--after-only` (PASSED, LK-AO naming exactly the three switches in the file and the store row).

Then `master106`, `aft107 PASSED $L2ON107` (5.18.107's `--after-only`; LK-AO names the switches) and `qcheck106`. Assert `nsd107` reads `"1"|"1"|"1"`, and the store row likewise (NS-G1's note in a later 108 `--check`, I8:7688).

The commands' logs land in `$OUT107` (the printed tee path) and in `$SALES104` (the wrapper). Both are swept at 108-10.

### 3.2 The settings text v10

v10's bytes are production's. They are not in this repository (`scripts/assistant-text-v10.sh:14–15`), and that script refuses unless the saved text is v9 (`fca936af…`, :38–39), which is not in the repository either. So **the RH107SECRET- text planted by 107-pre5 stays.** It was written through `PluginConfig::saveOverrides` by rh107-seed's `settext` (R7:821–823) and is in k and s.

How it reads:
- **SA's note** (I8:8250–8251): `SA the settings text (…): not v10 as the workers read it — its sha256 prefix is not the recorded fb5bf654fb7f; the store row: not v10. v10 is 5.18.107's own, …— a note (… QD17)`.
- **rb_pre108** (I8:9067–9070): `RB108 the settings text does not read v10 as the workers read it (other): a note — … this script prints no command that writes bot_custom_instructions`.

The v10 branch is shown only by a **reader control**: `anc108 sav10 'SA_TXT_V10="fb5bf654fb7f"' "SA_TXT_V10=\"${TX107:0:12}\""`. The anchor occurs once (I8:8238), and the comparison is `substr(hash('sha256',$t),0,12) === $v10` (I8:7358), the shape 107-3t' used (R7:1073–1079).

### 3.3 The interim tax sentences

**Yes, the rehearsal can run `scripts/tax-wording-now.sh` as the owner did** on 11 Dec 05:25:10 UTC (D07:17423–17428), as `run_line108c "YES" "cd $REPO && bash scripts/tax-wording-now.sh"`, never with `git pull`. The script is committed (`3044795`, an ancestor of HEAD), so it is in the clone. Assert that it is committed and equal to HEAD, as R7:121–124 does for the wrappers.

The conditions, each met in the sandbox:

| Condition | Where in the script | In the sandbox |
|---|---|---|
| Installed record `771a3c1` | `WANT_COMMIT`, :49 | P107's short form |
| `pgrep -f 'deploy-5\.18\.[0-9]+\.sh'` finds nothing | :64 | No harness path matches `deploy-5.18.NNN.sh` |
| `docker` on PATH, with `exec -i -u -e` | :71–72 | The stand-in supports all three (ROOT:463–470); `/data/...` args are mapped (ROOT:473) |
| PDD found | :56–57 | Through the fallback `$PLUGINS_IN/.$PLUGIN-data`: the sandbox's ucrm.json has no `pluginDataDir` (ROOT:303), and `DATA` is `$PLUGINS/.$P-data` (ROOT:205) |
| Book owner not root | :60–61 | `1000:1000` |
| `Type YES` on the tty | :106 | `script`'s pty carries it, as DEPLOY is answered; or set `DNB_TTY_IN`/`DNB_TTY_OUT` (:47–48) |
| Log folder | `LOG_DIR` | `DNB_SALES_LOG_DIR=$SALES104`, which `run_line*` sets |

**Effect:**
- `TW_NEW` (`scripts/tax-wording.php:37`, equal to `scripts/qf-wording.php:47`'s `QW_INTERIM`) goes into `ai_fact_kit_taxes`, `ai_fact_prices` and `connection_quote_tax_line`, in k and s.
- rb_pre108 then reads "the three tax texts read QF-O12's interim sentence … sha256 prefix bd5a8cbf75be … nothing to restore" (I8:8902, 9053–9055).

**Records it leaves:** `$SALES104/tax-wording-now-<UTC>.log` (swept) and **`$SALES104/tax-wording-kept.json`** (0600; no sweep list covers it).

In production the before values were 92- and 79-byte UCC texts. The sandbox's are absent, so the kept copy holds unset values. Say so; do not plant production's wording.

### 3.4 The fake uCRM: archived plans

**The server and its files:**
- **Server:** `php -S 127.0.0.1:$UPORT99 $U99/rh99-ucrm.php` (R99:771–772; `U99_URL`). `ucrm.json` points the plugin at it (R99:785ff).
- **Routes:** 102 inserted the service-plans route (R102:577–630): `/service-plans` answers `array_values($st['plans'])` **as stored, flags untouched**, with `plans_500` for unreadable (R102:608–611). Every request goes to `requests.log`, and the limit value to `limits.log`.
- **State:** `$U99/state.json`, written by `u99_set [KEY=JSON]…` from `$U99/base.json` with keys overridden. `state.json` is mode **0644** (R99:753–765); `base.json` is 0600 (R99:747).
- **Plans in base today:** R102 rewrote `base.json` (asserted, atomic, 0600; R102:505–536) with `plans` 501–503, RH102SECRET- names (R102:523–526), and **no `archived` or `isActive` key**. SA counts those as "noflag" (I8:8274).
- **Earlier precedents:**
  - a persistent base change: R102:505–536;
  - a one-case override: `u99_set "products=$ARCH103"` (R103:760), then `u99_set` back (R103:766);
  - the base check: `u99_state_102` (R102:632).

**How 108's script reads the plans.** The rows come from QL-G1's own raw read of `service-plans?limit=500`, and only when all of these hold:
- the catalogue read OK and the client is not `dbg` (I8:4779–4781);
- the plugin's own client (`plug`) and stage A (`sarows=`, `kind=a`; I8:4784–4797, 5442–5446).

SA counts `true`, `trueids`, `listed`, `other` (archived present, neither true nor false), `noflag`, `kitn` and `kit` (I8:7334–7346, 8262–8279).

**The plants:**
1. **Production state, persistent (QD31).**
   - Asserted Python on `base.json`: the `plans` rows unchanged, mode 0600 kept, an atomic replace.
   - Add one row `archived: true` and one `archived: 1`, each with an RH108SECRET- name into a 0600 names file (NAMES102's precedent, R102:504, 553–557). Then `u99_set`.
   - Expected at stage A: SA's ids note, the capitals "CARRY archived IN A FORM OTHER THAN true" note (I8:8275), and SA-G1 ok (I8:8279).
   - Expected after the copy: SA-CA1 ok (I8:8303).
2. **SA-G1's NO-GO, one case only.**
   - `u99_set "plans=<base plans + one archived:true row>"`. The row's name is read at run time from `git show "$P108F:$P/assets/shop/catalogue.json"`: items with `kind == "kit"`, field `plan`. The pin's catalogue has 2 kits, each carrying `plan`, matching `SA_KITS=2` (I8:8238).
   - The name is never typed into the harness.
   - Expected: `NO-GO (SA-G1): THE uCRM SERVICE PLAN(S) #<id> READ archived EXACTLY true AND CARRY THE NAME …` (I8:8278), by id.
   - `u99_set` back at once, and in `cleanup108`.
   - A 0600 run-time pattern file of those names, for 108-10's sweep.
3. **The not-established variant:** `u99_set 'plans_500=true'`. SA reads `norows`, so SA-G1 gives the capitals NOT ESTABLISHED note, never a refusal (I8:8266–8268; D77 §QF.15.7).

---

## 4. PERSONA (QD23)

### 4.1 What the script compares and where it prints

`PERSONA_PHP` (I8:2356–2387) builds `DishNetAiBrain::promptPreview` for 12 cases plus a control, on `PluginConfig::read($inst,$pdd)`. That is the server's own files; **K and Q on in k are what is read.** It hashes each prompt under `MAP_SALT`. `persona_state BASE OTHER` (I8:2389–2395) runs it twice through `docker exec -u $DB_OWNER`.

| Check | Mode | Compares | Prints the value? |
|---|---|---|---|
| **A10** (I8:13071–13075) | `MODE=deploy`, including `--check` | `BASE_ROOT` (`$CHK/base`, the live 771a3c1 copy, I8:12589) with `PIN_ROOT` | **Only in its NO-GO** (`"…($PS_A; expected $PERSONA_SIGNATURE)"`); the ok line has no value |
| **R16** (I8:15167–15170) | Stage R | `BASE_ROOT` with the installed 5.18.108 | Only in its `bad` |
| **RB** (I8:15637–15638) | After a rollback | `BASE_ROOT` with the installed 771a3c1 | In both ok and bad (`($PS_RB)`) |

So a run of the interim build shows a matching `PERSONA_SIGNATURE` only as silence. I8:1598–1599 carry 5.18.105's value: `cases=12 same=12 differs=- control=same base-ignores=no`.

### 4.2 How to measure it

The rehearsal measures it itself, at the end of 108-pre. The state then is:
- 771a3c1 serving, 092 applied;
- K, Q and W.1 on in k and s (§3.1);
- the interim tax texts and the RH107SECRET- text.

The steps:
1. Extract `PERSONA_PHP` from `DEPLOY108`, asserted, between the line `PERSONA_PHP="$(cat <<'PHP'` and its closing `PHP`, as `measure108.sh:17` extracts `EP_PHP`.
2. Run it through the stand-in docker as `$(owner104)`, with `IN_CONTAINER` and `PDD104_IN` as the script passes them and a fresh random salt:
   - base = 771a3c1's code (the installed `$PD`, or a Git archive of `B108F`), other = `$H108/pin/$P` (a Git archive of `P108F`, chowned to 1000 as R7:750 does). This gives **PERSONA_SIGNATURE**, the A10/R16 form.
   - base = 771a3c1 copy, other = the installed 771a3c1. This gives **PERSONA_RB_SIGNATURE**, the RB form.
3. Controls: the result's own `control=same base-ignores=no`, and a negative control (a code root whose brain is altered in a copy) that must read `differs=…`.
4. Print an `RH-NOTE PERSONA (for the derivation's record)`, as 107-pre6 did for A2 (R7:832). It carries both values, `P108F` in full, and `php -r 'echo PHP_VERSION;'` **run through the same stand-in exec path**.
5. After the derivation is re-run, the record run's own A10 (silent ok), R16 (silent ok) and RB (prints `$PS_RB`) cross-check it.

### 4.3 The interim build and the guard

**The order this forces.** The 108-0 guard must refuse an interim build, as R7:58–72 does. For 108, partB's MEASURED reads all measured (`MEASURED_ON` = `ba8f787`, all five measured). So the new check is partT's `PERSONA_MEASURED_ON`:
- non-empty;
- 40 hex characters;
- its tree outside tests/ equal to the pin's (`partT.py:412–418`).

The measurement therefore comes from a **measuring run**: a development runner over devsnap108, or an explicit measure-only mode that stops after 108-pre's RH-NOTE. The sequence is:
1. measuring run;
2. partT updated;
3. derive with `DERIVE_ALLOW_EXPECTED` unset (`derive108.py:175–178` refuses while any is pending);
4. commit;
5. record run.

If the values equal the carried ones, partT changes no line of the script (`partT.py:423–424` substitutes only on a difference), and the final script is the interim's bytes.

### 4.4 Recording the result

| Field | Value |
|---|---|
| `PERSONA` (`partT.py:71–72`) | the two measured strings |
| `PERSONA_MEASURED_ON` | `ba8f7876e6075efa62a4b2717c11288040154582` |
| `PERSONA_MEASURED_PHP` | the PHP text, with its reason (below) |

**PHP.** Only PHP 8.3.6 is installed: `/usr/bin/php` and `/usr/bin/php8.3`, plus `php-config8.3` and `phpize8.3`; no 8.1. ROOT:934 sets `PHPBIN="$(command -v php)"`, and the stand-in docker execs the host's php (ROOT:473–517). Production runs 8.1.34 (I8:1590; `partT.py:76–78`).

**How the reason is recorded.** `partT.py:413` requires only a non-empty `PERSONA_MEASURED_PHP`, and puts it into the provenance as "measured on ba8f787, PHP <text>" (`partT.py:416`). So the reason goes **in that string**. For example: `8.3.6 — no PHP 8.1 in the rehearsal's container (/usr/bin/php8.3 only; the stand-in docker runs the host's php); production runs 8.1.34`. The same reason goes in the RH-NOTE and in D77 §QF.15.7's derivation record.

---

## 5. The time budget

### 5.1 Every sleep and bounded poll in 5.18.108's script (I8)

| # | What | Where | When it runs | Cost |
|---|---|---|---|---|
| 1 | LK-B1's pause, `sleep 6` | I8:7735 | Deploy or `--redeploy`, after DEPLOY, only once NS-B1 (7727) and LK-B1 (7728–7732) pass | 6 s |
| 2 | GUARD, `sleep "$GUARD_SECONDS"` | I8:14333 | `MODE != after` and `BK` set, that is a deploy past `--check` or a rollback from 108 (I8:13767–13770) | Default 60 s (I8:843); **3 s in the rehearsal** (R7:307, 330) |
| 3 | ME-CA1's poll, `sleep 5` per read | I8:8492–8506 | `--after-only` only, and only when `me_judge` reads `wait`. Bound = budget + 300 + 60 (I8:8495–8496). Ends early on a newer cycle (8504). Never in the deploy run (I8:8458) | Up to 660 s at budget 300; 360 s at budget 0 (R7:1349–1350) |
| 4 | VN-M1's 090 wait | I8:9893 | Stage R: deploy and `--after-only`. 12 reads, 5 s apart, breaking on `mig090=1` | 0 s on the chain's book, where 090 is applied; up to 60 s otherwise |
| 5 | OF-M1's 091 wait | I8:10608 | Stage R, same rule | 0 s here; up to 60 s otherwise |
| 6 | Container restart, `sleep 10` ×12 | I8:13928 (rollback), I8:13973 (deploy) | Only when deploy-hybrid exits 2 with the record written | 0 s, or up to 120 s |
| 7 | V1 | I8:14008–14020; curl at I8:1894 | One request, no sleep | `--max-time 30` |
| 8 | AC-CA2's PHP waits | I8:11045–11051, 11127–11129, 11133–11134 | Stage R | Relay start up to 40 × 50 × 60 ms; each drive capped at 90 s; up to 3.3 s per drive for sessions |

**Retired against 5.18.107:**
- MG-CA1's bounded 60 s wait (S7:8419–8423; QD5);
- **RB107's 125 s** (S7:8971–8974; QD15). In 107 that cost 125 s on each of 5 typed rollbacks on the off path (design-v3.md:270).

### 5.2 Per case type (script sleeps only, rehearsal env)

- **`--check`, and every stage-A NO-GO** (A0 … qf_stage: MG-G1, LK-G1, NS-G1, SA-G1): 0 s.
- **DEPLOY answered anything else**, or an **NS-B1/LK-B1 refusal at the hold**: 0 s. Both refuse before the 6 s pause.
- **First deploy or `--redeploy` to PASSED** (D-type, `dredeploy108`): 6 s + 3 s, plus the bounded steps 4–8 at their normal 0. No ME-CA1 poll.
- **V1's automatic rollback** (`v1run108`): 6 s, then the V1 stop. GUARD comes after V (I8:14333 is later than 14037's stop), so it is not reached. Plus step 6 only on `rc=2`.
- **`--after-only`**: 0 s, or the poll's bound when ME-CA1 reads `wait`. Move the clock past the bound (R7:1352: +420 s at budget 0) so that it ends after one 5 s read.
- **Typed `--rollback`** (`rbx108`): 3 s, plus step 6 on `rc=2`. rb_pre108 (I8:9007–9091) never sleeps.
- **Declined `--rollback`** (`rbno108`, `rbhold108`): 0 s.
- **`RB_NOTHING`**, a rollback with 771a3c1 already serving: no backup (I8:13768), so 0 s.

### 5.3 The harness's own waits (carried)

- Held runs: poll 0.05 s up to 6000 times (300 s), logging `wait104.fail` on a timeout (R7:310, 396–397). `pollrun` acts 1 s after the poll line (R7:397).
- `master106`: moves the clock +601 s, then runs master for real (R6:413–421).
- `idle104`: waits for the webhook's workers (R4:1331).
- `qcheck106`: one quarantine `--check` (R6:376–380).
- Stand-in edit probes: 0.1 s up to 60 times (R7:458, 659).
- `devsnap108`: `sleep 2` on kill (DS8).

### 5.4 Scale

- 107's design estimated about 1.4 min per run (design-v3.md:270–272).
- The 107 record run of the whole chain took **14 h 28 min**: 28 Nov 20:13:23 to 29 Nov 10:41:50 UTC (design-v3-build-notes.md:209).
- 108's chain up to 107-9 costs about that, less 107-10, before 108's own sections.

---

## 6. A13: which 108 cases may meet it before their gate

### 6.1 What A13 and R18 read

**A13** (I8:13335–13369) runs only when `MODE=deploy`. That includes `--check` and `--redeploy` (I8:1842–1854). It runs `slr_run` four times: installed and pin, each on Uganda and South Sudan (I8:13353–13354).

Each run builds a throwaway layout in the container's `/tmp`:
- from the **code root's** `lib/`, `migrations/`, `profiles/` and `cron_starlink_block_retry.php` (I8:2471–2473);
- with its own vault (I8:2465) and its own `tenant_profile` (I8:2478);
- the stray store is made one migration behind (I8:2474–2476).

It reads master's POSIX locks from `/proc/locks` (I8:2492–2494). Any `locks=dropped` is a NO-GO naming `live-store-lock-dropped` (I8:13366–13367).

**R18** reads the installed code the same way in stage R, for deploy and `--after-only`, and fails on `locks=dropped` (I8:15185–15187). **RB does not judge locks** (I8:15654–15656).

In this container `/proc/locks` shows POSIX locks (5 lines read here), so the lock comparison is live rather than `n/a` (I8:13369).

### 6.2 108's own plants cannot change A13's inputs

A13 and R18 never read the live book, the settings files, the store row, the live vault or the uCRM stand-in. So none of these can move them:
- NS-G1 and NS-B1 switches in p, d, k or s;
- K/Q/W.1, the texts, v10;
- archived plans (SA-G1, SA-CA1);
- 092 in the book (MG-G1);
- state-file drops;
- migration.log, schedule and budget plants (ME-CA1, ME-CA2).

**The only inputs A13 and R18 take are code roots.** The pin's is Git's (I8:12589). The installed tree is changed only by these plants:

- **Mixed or edited installed trees** (the 107-1/BASE_DIFFERS kind). They stop at BASE_DIFFERS (I8:12495), **before** A13. In `--after-only` they meet R18, but a trailing comment changes nothing the retry job does.
- **H2's `.alter092touch107` or a "092 at other bytes" plant on the installed 092** (R7:556–561; QD6). Under 5.18.107, 092 is on disk, so the plant now lands. A comment line keeps the SS layout's migration of the stray store the same. It meets R18 in stage R, not A13.
- **South Sudan profile plants** (`tenant_profile` in k, the 107-3g kind for SA's StaffJobsGate note). They refuse at **A9** (I8:12984), the registry stop recorded in 107-3g" (R7:1116). That is before A12 and A13, so A13 is never reached.
- **Weakened pins:** 108's rehearsal has none. Every weakened copy is of the deploy script, and none touches `SLR_PHP` or A13.

### 6.3 Every deploy-mode 108 case whose gate comes after A13 is exposed

These meet A13 first if this kernel's South Sudan layout reads `locks=dropped` intermittently. CF records that for the quarantine's R18 ("R18 locks=dropped on the South Sudan layout … Intermittent") and fits it to 99 5g' (CF:7).

**Stage A, in order (I8):**
- before A13: A7 12248, A22a–g 12361, BASE_DIFFERS 12495, Q-G1 12550, A9 12984, A10 13067, A11 13076, A2 13165, A6 13193, A14 13241, A12 13331;
- **A13 13335**;
- after A13: A15 13371, A16 13389, A17 13406, A22-T1 13476, A23 13490, A24 13692, Q-G2–Q-G6 13712, and `qf_stage` 13759 (QF-G1–QF-G3, MG-G1, LK-G1, **NS-G1**, SA, **SA-G1**).

**Exposed:**
- every NS-G1 plant and its control copy (QD10);
- MG-G1's absent, partial and other-bytes cases (QD4);
- SA-G1's kit-plan NO-GO and its unread variant (QD18);
- LK-G1 plants;
- every GO `--check` (reset108's included);
- every first deploy and `--redeploy` (D-type, `dredeploy108`, `v1run108`): A13 runs in their stage A;
- the hold cases (NS-B1, LK-B1), because A13 ran earlier in the same run.

**Exposed through R18:** every PASSED expectation of a deploy or an `--after-only` (`aft108`).

**Immune:** gates before 13335 (A10's PERSONA, A6, A14, A9's SS-profile refusal, BASE_DIFFERS), and every rollback.

### 6.4 The inherited cases and how to tell them apart

**Inherited, not 108's.** These are cases of the chain that 108 re-runs, counted in `FAIL_PRE108`:
- 96 2d: a weakened pin, "a pin whose gate lost its tenant half", expected `NO-GO (A22-T1)`;
- 96 2f;
- 99 2d / 2d': "a library that turns rule A on for every tenant", expected A24;
- 99 5g' (R18);
- the quarantine's R18 case;
- plus the three known-limit-10 failures 98-0, 99-0 and 100-0 (CF:3, 6).

CF's hypothesis is a weakened pin that changes South Sudan's behaviour meeting A13 first. It is unconfirmed, to be confirmed with `REHEARSE_KEEP`.

**Proposed reading for 108's cases.** Each deploy-mode case also records A13's four `retry job … | locks=` lines (I8:13355–13358) and the A13 verdict. Each PASSED expectation records R18's line. A meeting with A13 or R18 then reads as an attribution, not as the case's own gate failing.
