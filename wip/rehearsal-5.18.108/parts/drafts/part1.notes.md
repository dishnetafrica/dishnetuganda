PART 1 = rehearse.sh from the shebang through 108-cut and a short "== 108-0." record section; then rh108q.py (after the separator line).

What part 1 does, in order:
- Header (5.18.108's, R7:1–40's shape), set -u.
- 108-0 guards: server refusal and path guard (R7's); H108_DIR, H108_ROOT, F108, F107_108, V108_EARLY (derived from F108's own name).
- 108-0a the measuring mode (design §B.1). It defines MEASURE108, the absolute path of REHEARSE_MEASURE108's file (empty in a record run), and SRC108, DEPLOY108's source: the measure file, or "$H108_ROOT/$F108" committed and equal to HEAD.
- 108-0b the pins, read with sv108e (P108_EARLY, P108F_EARLY, T1_EARLY108, REL108_EARLY, B108_EARLY, B108F_EARLY):
  - the full pin is 40 hex and is the checkout's object, and the short pin resolves to it alone;
  - EXPECTED_VERSION = V108_EARLY, RELEASE_BRANCH = release/V108_EARLY, and the pin is contained in refs/heads/ or refs/remotes/origin/ of that branch;
  - F107 is pinned to the baseline the script names (R7:115–119 one on).
- 108-0c the derivation's values:
  - partB MEASURED (MSR108_EARLY), read as R7 reads 107's;
  - partT read with ast (PT108_EARLY, "on=<40hex|empty|malformed> php=<set|empty|blank>"), each name assigned exactly once at module level to a string. Record mode needs a 40-hex commit, php=set, and partT's tree rule re-checked by tree108e (git ls-tree outside "$PLUGIN/tests/"), with a positive control that the pin's listing is read and the filter removes tests. Measure mode needs on=empty php=empty. PON108_EARLY = the measured commit; PLUG108_EARLY = the script's PLUGIN.
- 108-0d the helpers rh108q.py and rh108-seed.php beside the file, each parsing, and no __pycache__.
- 108-0e the three wording scripts committed and equal to HEAD.
- 108-0q the quoted-text registry:
  - It defines declare -A QT108 QTN108, the array QTK108, and qt108 KEY 'TEXT' COUNT, which refuses a duplicate key, a non-plain key, an empty text, a text ending in a newline, or a non-numeric count.
  - qtv108 KEY prints the text. An unknown KEY goes to stderr and to $SB/anchor-missing, prints a non-matching marker, and returns 1.
  - qtcheck108 FILE prints "n=N bad=KEY:found/registered,…|- control=caught|missed|none". Its control is the first held text at its count+1, plus a text that is not in the script, both named by the same reading.
  - Then QTR108="$(qtcheck108 "$SRC108")". It refuses an empty registry, a drift (naming each KEY with found/registered), or a missed control.
  - ASSEMBLER: every part's "texts" lines (part 1's own included) must sit between the two marker lines "# ┄┄ 108-0q the registry: …" and "# ┄┄ 108-0q the registry ends ┄┄", and nowhere else. Otherwise the run refuses: an empty registry, or vtail108 unregistered.
- 108-0s the static guard:
  - verbs108 on SRC108 must equal VB108_WANT, measured on I4.
  - rh107q.py verbs107 must equal VBX108_WANT, also measured on I4.
  - The seven-plant control plus an inert control-on-the-control must equal VBC108_WANT. Each plant is inserted before the registered tail, and the first differing field is reported.
- 108-cut:
  - H107_HARNESS108 (the name 108-10 needs to re-read 107's sweep lists) is set, then the H108_PREFIX block, from the one line beginning H108_PREFIX="$(mktemp)" to the one line exactly rm -f "$H108_PREFIX".
  - The python cut asserts every point of M8 §1.1 and §1.4: the anchor once and past 1900; the last heading is 107-9's; the last code line is the 107-9zz check, its label once; only comments follow it; the one re-point, with its assertions and length arithmetic.
  - It also checks that (a) each of these starts exactly one line: M8's variables, R7's guard lines (so sourcing runs them), and the 87 107 function heads of §1.3.
  - After the block: (b) declare -F over §1.3, R7's list, and standin_page, u99_set and u99_state_102; (c) non-empty for the §1.3 variables plus R7's list, and phones107.txt; the re-point took effect (H107_DIR, H107_ROOT); then FAIL_PRE108=$FAILN.
- "== 108-0." section: five check lines (108-0a, 108-0b by mode, 108-0q, 108-0s, 108-cut). Each re-reads its fact rather than echoing a guard. RH-NOTEs: MEASURE ONLY (measure mode), and FAIL_PRE108.

Names defined for other parts: SRC108, MEASURE108, H107_HARNESS108, the *_EARLY values, sv108e, tree108e, qt108, qtv108, qtcheck108, QTR108, VB108_WANT, VBX108_WANT, VBC108_WANT, FAIL_PRE108.

Expected of other parts:
- 108-infra copies "$SRC108" into DEPLOY108 (never "$R/$F108" in measure mode), and asserts cmp of the two and qtcheck108 "$DEPLOY108" = "$QTR108".
- It defines P108, P108F, V108, B108, B108F and BV108 from DEPLOY108.
- The 108-pre part stops after its RH-NOTE when MEASURE108 is non-empty, with the line "MEASURE ONLY — not a record of 5.18.108's rehearsal".
- Whoever wraps rh108q.py defines q108 (not in the binding names).

rh108q.py:
- verbs108 is new. It keeps 107's four counts by identical rules and adds setrun, probe, wording, cmds (display assignments naming a writer, in script order) and printed-only, through a small quote/substitution scanner. Measured on I4: lk=1 qftool=0 wrapper=0 verbs=0 setrun=0 probe=1 wording=0 cmds=QF_RESTORE_CMD,QF_FULL_OFF_CMD,QF_FEES_OFF_CMD,QF_FEES_ON_CMD,QF_FULL_ON_CMD,QF_FULL_REPAIR_CMD,QF_FEES_REPAIR_CMD printed-only=7. The plants were run in memory: each was caught on its own field and the inert one read the same.
- blocks108 is new: 8 kinds, "mixed" = any line holding 2 or more commands. It prints "files= cmds= mixed= adjacent= named= kinds= at=".
- Carried unchanged: ledger, log092, sched, evstat, bookdig. ledgerx appends obj092= and last=, which were tested on an in-memory book.
- New: plans108 (SA's archived rule, ids and counts only) and planreq108 (the order of the service-plans requests).

No file was written. The reader functions were exec'd from stdin against I4 and against in-memory inputs only.

OPEN QUESTIONS
- The expected verbs108 line counts probe=1. That is Q-CA6's carried set_config refusal run, on a throwaway data folder with --value disabled, so the script is not strictly 'set_config only inside display text'. The reader identifies it narrowly: the line must hold both DN_DATA_DIR="$d" and `set_config.php" --key ucrm_quote_organization_id --value disabled`. Confirm this reading is the one wanted, rather than setrun=1.
- cmds= lists the display variables in the order the script assigns them (QF_RESTORE_CMD first, then owner_cmds' six). map-cases 10k lists them in a different order (FEES_ON first). The expected line uses the script's order, measured on I4.
- Of the seven plants (one per display variable), two run the variable's command by its own text: QF_FEES_ON_CMD's set_config line, caught as setrun, and QF_RESTORE_CMD's script, caught as wording. The other five run the variable itself: eval, bare, printf | sh, $(sh -c …) inside an echo, and a bash -c case arm. No plant exercises the inherited qftool, wrapper or verbs rules in rh108q.py's copy; R7's guard covers them only in rh107q.py. Should R7's three inherited plants be added, which would make it ten plants?
- blocks108's mixed= is stricter than 107's: any line holding two or more classified commands, not only a rollback beside another. A static scan of I4 found no print line that prints two. Confirm the stricter rule. Also, scripts/qf-wording-switch-on.sh and tax-wording-now.sh are not classified, because I4 never prints them at six spaces.
- blocks108 also reports named= (six-space lines naming part-e-readings.sh or dnb-ai-check.sh, QD24) and kinds=. These are beyond the asked mixed/adjacent/cmds; 108-9h can use or ignore them.
- Design §C lists 'the number range free (M8 §2.7) with 106's range as the positive control' under 108-0. Part 1 does not include it. It needs the sandbox ($DATA, NAMES104), so it is left to 108-infra, as R7's 107-infra j did; the static checkout and Git parts could move into 108-0 if wanted.
- Design §C also lists 'every weakened copy's anchor count (anc108), before any case'. Part 1 provides the registry and qtcheck108 run on SRC108 before the chain is built. Weakened-copy anchors must therefore be registered through qt108 by the parts that define them, and their anc108 must use $(qtv108 KEY).
- The texts registry placement depends on the assembler inserting every part's qt108 lines between part 1's two registry marker lines. If they land elsewhere, the run refuses at 108-0q. That fails closed, but each part's author should know.
- rh108q.py's new modes plans108 and planreq108 (design §B.5, §B.12) and the ledgerx fields obj092= and last= (design §B.3; MG-G1 plants) are unknown to the parallel case parts unless they are told. No binding name wraps rh108q.py (no q108), so the orchestrator should give its wrapper a name.
- In record mode, PERSONA_MEASURED_PHP is checked only to be non-empty, as design §C says. It is not checked against §B.2's '8.3.x — reason' form.
- Measure mode does not check that the file it is given is actually an interim build. The bytes cannot tell, per design §B.1, so only partT's empty fields are enforced.
