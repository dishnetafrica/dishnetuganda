PART 3 is 108-pre (pre0 to pre12) of rehearse.sh. It goes after part 2's 108-infra.

What I verified, without writing any file:
- The part is syntax-clean (`bash -n` from stdin).
- The 36 `qt108` lines were evaluated with their exact bash quoting and counted on I4 with Python: `n=36 bad=-`.
- These pieces were exec'd in memory against I4 and sample inputs:
  - PERSONA fragment cut: 40 lines, ends at `persona_state`'s brace, `bash -n` ok;
  - `qtr108` rendering of every template, plus its failure markers;
  - `lkao108`, `lkx108`, `pshape108` (ok, caught, missed, unread, inconsistent);
  - the ai_hardware_expert command derived from a KON107-shaped line;
  - `CHK_PARTS` expansion and `git archive` listing: 10 parts; the pin copy has the brain and `starlink_hardware.json` but no `network.json`.
- One slip: a `mktemp -d` in a test created an empty directory in the scratchpad. It was removed at once and nothing remains.

DEFINED HERE (the assembler should dedupe if another part defines the same):
- Helpers:
  - `qtr108 [echo:]KEY [PLACEHOLDER VALUE]…` renders a registered text, replacing each variable written as the script writes it. `echo:KEY` takes the literal echoed inside the text. On failure it writes `anchor-missing` and prints a marker that matches nothing. Useful to other parts.
  - `kvs108 KIND KEY…` reads k or s, as JSON or a 12-character sha prefix.
  - `ahe108` reads ai_hardware_expert as the workers read it.
  - `lkao108`, `lkx108`, `migc108`, `bs108`, `gs108`.
  - `pers108` runs the script's own `persona_state`; `pshape108` reads its result.
- Variables:
  - `NAMES108` (`$SB/names108.pat`, 0600); `PA108=1081`, `PB108=1082` (plan ids A and B);
  - `PL8_108` (the `plans108` reading of the S0 state); `KEPT108` (`$SALES104/tax-wording-kept.json`, for the 108-10c sweep); `QFS108`;
  - `PSA108`, `PSB108`, `PHPTXT108`; `O11_108`, `T11_108`;
  - `PLANREQ108` (pre11's service-plans requests, for 3n's N, design §B.12);
  - `SATV108`, `SAK108`, `KITS108`, `NSFK108`, `NSFM108`.
- The weakened-copy anchor `sacall108` (registered).

EXPECTED OF PART 2 (108-infra); 108-pre refuses at its start if any is missing:
- Functions:
  - `run108c`, `run_line108c`, `last108`, `rc108`, `fresh108`, `jv108`, `q108`;
  - `checkgo108` in R7's form (`yesnono0|0|0|samekey|0`);
  - `anc108 KEY ANCHOR REPL`;
  - `mutant108 NAME KEY… -- ARGS`, setting `MUT108` and `MUTT108` and running through `run108c`;
  - `a13keep108 CASE OUTPUT`;
  - `snap108` and `snapeq108`: "same", or basenames such as `state.json`; it takes `dsnap104 pre108`.
- Variables and files:
  - `DEPLOY108`, `P108`, `P108F`, `V108`, `B108`, `B108F`, `BV108`, `R108`, `H108`, `OUT108`;
  - `$H108/pin/$P`, readable by uid 1000;
  - `$R108/ucrm/run-<tag>.req` (requests.log per run);
  - `run_line108c` sets `DNB_SALES_LOG_DIR=$SALES104`.
- The number range: `PR108`, `RX108`, `FORMS108` (0600), `NM108F` (with `RH108SECRET-`), `$R108/phones108.txt`. pre9 only re-reads these at S0; the build notes keep the range in 108-infra.

DECISIONS:
- **PERSONA** is measured by the script's own `PERSONA_PHP` and `persona_state`, cut from DEPLOY108 at registered boundaries and run with the script's variables. The roots are built from the script's own `CHK_PARTS` line, as A10 builds them.
  - A10's form (a) and R16's form (the pin's whole tree) must read the same, because one `PERSONA_SIGNATURE` serves both.
  - RB's form (b) runs against `IN_CONTAINER`.
  - The negative control is an edited brain.
  - The PHP version is read through the same `docker exec`.
  - The PHP text is built from the measurement: binaries on the stand-in's PATH, and production's version from partT's `PERSONA_PROV`. Here it reproduces design §B.2's text exactly.
  - In the record run it also checks that the measurement equals DEPLOY108's pins and partT's `PERSONA` and `PERSONA_MEASURED_PHP`.
- **Measure mode** prints the RH-NOTE, the RESULT line and then the closing line. It exits 0 only if `FAILN == FAIL_PRE108`.
- **Texts not from DEPLOY108** are quoted inline, each counted in its own file at run time: 5.18.107's LK-AO text, the tax-wording tool's texts, and set_config/wrapper output (as R7 does).
- **ai_hardware_expert** is turned on by KON107 with its key replaced (asserted). 5.18.107's `set_config` manages it as a bool, but 5.18.107 prints no command for it.
- **Plans A and B** copy base rows 0 and 1, including their periods. The prices are 102's, so no new amount is introduced.

OPEN QUESTIONS
- A 5.18.107 --check cannot serve as the service-plans control: with 5.18.107 serving, it stops at once (S7: "--check is stage A before a deploy, and the container already serves"). pre11e compares instead with 5.18.108's own --check with sa_stage taken out (weakened copy sacall108). Confirm this replacement.
- a13keep108's signature is assumed to be `a13keep108 CASE OUTPUT`. mutant108 is assumed to set MUT108 and MUTT108 (R7's MUT107 and MUTT107, one release on) and to run through run108c, so that the requests are kept under $R108/ucrm/run-<tag>.req. Part 2 must match, or these calls change.
- $RECS/dnb-5.18.107 is not linked by R7 (M8 §1.2). Without it, 5.18.108's PREV_STATE is missing and A14 only notes 'no copy time recorded', where production has 30 Nov's. Should 108-pre or 108-infra link it to $OUT107, as 106-pre1d did? The risk: STRAY_Q_FAILED lines in OUT107's kept state files could make A14 refuse. pre0 only notes what it finds.
- pre9 re-reads part 2's number-range names (PR108, RX108, FORMS108, NM108F, $R108/phones108.txt), guessed one release on from R7's. If part 2 names them differently, pre9 FAILs.
- The pre12 control assumes snapeq108 names state.json when the stand-in's state differs, and that snap108 uses dsnap104 pre108 (M8 §2.5).
- pre11b's readers note expects 'fees:0,full:0,feesrow:0,qip:1,cq:1,bm:1', written inline as a reading's value (map-cases I8:7692), not a registered text. Is QuoteInPlay::on (qip) 1 with K and tracking on, and ConnectionQuote::on (cq) 1 with Q on, in the sandbox? This is unverified until a trial.
- pre7 asserts that the sandbox's three tax keys are unset before tax-wording-now.sh (kept copy n=3 unset=3), as map-cases says. A grep of every harness found no writer of these keys in the chain, but this is not proven at run time until a trial.
- Several of my texts (for example MG-G1's ok line and the A10 ok line) may also be registered by part 2's dredeploy108 or reset108. Duplicate keys refuse at 108-0q, so the assembler should keep one key per text.
