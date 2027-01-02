#!/usr/bin/env bash
#
# run.sh — the harness for scripts/services-path-readings.{sh,php} (F-109-S1's readings N-SP1 … N-SP7, root docs/83
# §7.1-§7.4), as root, from any folder. It leaves nothing behind. Run it ALONE: never beside a release suite pass or a
# rehearsal.
#
# A sandbox install: the INSTALLED plugin tree (5.18.109, git archive 3dceff8), its ucrm.json (its URL the fake uCRM,
# fake-ucrm.php under `php -S`, which logs every request and answers only a GET), a data folder with kyc_config.json and
# a WAL-mode book built by build.php (fictitious records: planted PLANT_* strings, 07000004xx / 2567000004xx numbers,
# client ids 6001-6014, service ids 60010-60140 and application ids 4101-4111, and the fake's own rows for clients
# 7700-7710 and services 69800-69810 and 69990-69999, none of which may be printed), and a fake `docker` that runs
# `exec -u UID:GID -e K=V` through setpriv as uid 1000 and logs its arguments. Every count below was worked out by hand
# from build.php's comments; where a count depends on this run's request limit (S121), by a probe copy of the reader,
# recorded with the line it must give.
# Scenarios:
#   S1  the default run (Uganda, before deployment): every reading's lines; the private file (its lines, its mode, the
#       container's folder removed); privacy; read-only (the plugin's files and the book's rows unchanged, uCRM asked by
#       GET only, each path once, as uid 1000); no folder left; the log mode 600 = the terminal
#   S2  --days 1     S3 wrong arguments     S4 a root-owned book     S5 --after with no installed rule
#   S6  --after: the build's rule installed, read beside the copy: agree     S7 --after: an installed rule that differs
#   S8  a script whose rule takes the build's class names, with --after: PHP's fatal error (exit 255)
#   S9  the reader refusing its arguments (exit 2)
#   S10 every switch on    S11 ai_tools_token empty    S12 S6's client: built (two ways), and every key's word
#   S13 the installed lines differ from the copy: INDETERMINATE    S14 South Sudan: the per-client path answers; the
#       tenant-gated switches' controls do not hold    S15 the per-client path differing from the filtered one
#   S16 the manual configuration    S17 uCRM not configured
#   S18 the filtered path failing for one client    S19 ignoring clientId    S20 a status as a string
#   S21 empty for everyone (no control)    S22 a full page    S23 a row left out: N-SP4 NOT CLEAN, exit 0
#   S24 statuses[] ignored with clientId    S25 status[]=1 honoured, and answering []
#   S26 a code the full list leaves out (5)    S27 a live code it leaves out (3): N-SP7 INDETERMINATE
#   S28 the probe by code ignoring statuses[]    S29 a two-page full list    S30 the offset ignored    S31 a list that
#       never ends    S32 the full list failing    S33 the client list failing    S34 a lead holding a live service
#   S35 no lead at all    S36 no cancellation to check    S37 no kyc_applications table    S38 an empty one
#   S39 past 500 cancellations: PARTIAL    S40 more than 100 numbers    S41 no number in the period
#   S42 uCRM unreachable: the breaker    S43 uCRM answering 500 to everything    S44 an id the reader's paths refuse
#   S45 the time limit (a probe copy)    S46 the request limit (a probe copy)
#   S47 the private file not copied out    S48 the folders' and files' modes in the container (a probe copy)
#   S49 folders left by an interrupted run    S50 a private folder the owner cannot remove
#   S51 the container not asked    S52 the mask and stderr    S53 Ctrl-C while a copy exists    S54 a PHP warning
#   S55 a temporary folder too small for a copy    S56 the data directory    S57 no kyc_config table in the book
#   S58 the comparison case: the build's lib/UcrmClientServices.php beside the script's copy, over step 1's table; then
#       weakened copies of the script's rule (K1-K12), each caught, with the unchanged copy as the control
#   S59 S6's copied lines: byte for byte against the installed file, and over a table of settings; the plain-function
#       form fails "both keys set"; weakened copies (C1-C4), each caught, with the control
#   S60 no client in the sample    S61 the private file cannot be made (a probe copy)    S62 one (c) answer failing:
#       N-SP4 PARTIAL
#   S0  the guard itself: no opt-in, a docker that answers, a ucrm container listed, a docker probe that ends 124 or is
#       refused permission, a docker with no timeout to probe it, the server's two marks (/opt/dishnet itself, a git
#       checkout; and Traefik's folder — each in a mount namespace of its own), a decoy on the fake's port — each
#       refused, with a sandbox that passes as control; and two weakened copies of the guard (G1 the probe failing open,
#       G2 the old .deployed-commit mark), each shown to pass where the guard refuses
#   S63 a code with no sampled holder: no control    S64 a row left out of both (a) and (b), (c) holding it: missing,
#       NOT CLEAN, exit 0    S65 no live service anywhere: N-SP7's control    S66 a live code the full list leaves out
#       and asking fails (with a lead holding it; and with no sampled client holding it)    S67 a live code asked by
#       code says none, a client's own answer holds it    S68 a live row the full list lacks    S69 --after: an
#       installed rule that drops code 5: N-SP4 judged on it    S70 the sample drawn as N-SU6 draws it: the lines and
#       numbers set apart    S71 a client found whose record is not read (500), and one uCRM no longer has (404):
#       the number lost to the sample makes N-SP3 and N-SP4 PARTIAL
#   S72 the container not there, docker missing, the installed plugin incomplete: refused, no log    S73 whether the
#       private file exists cannot be asked, or is answered wrongly    S74 docker exec's own exit codes    S75 Ctrl-C
#       with the reader detached from the signal (as docker exec without a terminal): stopped, nothing written after,
#       the cleaning said in the log, exit 3
#   S76 an installed rule giving a reason made of planted text: never printed    S77 the private file kept only where
#       the log names it
#   Round 2 of the review — the reader: S78 a lead's live service in a full-list row with a string clientId, and a lead
#       whose client-list row has a string id: N-SP7 INDETERMINATE, never Q3 (2)    S79 a sampled client whose (a)
#       fails, or whose (c) fails at a live code: INDETERMINATE (at code 9, not live: the control, Q3 (2))    S80 a
#       client record that is a 2xx with no id (HTML; JSON without one): PARTIAL, exit 3    S81 more than 500
#       clients with the client list's second page failing: INDETERMINATE    S82 a live row the full list and the
#       client's own (a) both lack, which (c) gives: INDETERMINATE through (c)    S83 an active line with the
#       assistant off: set apart    S84 the channel registry's flag off with its table there (a paused line, a paused
#       department): nothing set apart by it, with the registry on as the control
#   Round 2 of the review — the wrapper: S85 a second Ctrl-C during the cleaning (the stop slowed): ignored, the
#       reader shown stopped, the copy removed, exit 3    S86 a TERM to the wrapper alone: the readings finish, then
#       it is taken, exit 0    S87 the stop refused (run as another user): said NO    S88 the stop hanging: given up
#       after 20 s, NOT KNOWN    S89 the private folder made first by another user, its file a link to the book: not
#       copied    S90 a private file over 1 MiB: not copied    S91 another run holding the lock: refused    S92 a
#       process shaped as another run's reader in the container: refused    S93 that check failing: refused
#       S94 another run's folders beside this run's: NOT CLEAN    S95 S75 with a docker client that dies of SIGINT
#   Round 3 of the review — the reader: S96 the sample NOT READ (no chat tables): N-SP3 and N-SP4 PARTIAL, never
#       CLEAN, the last line naming the sample (and S55, no copy of the book, now asserts the same)    S97 the sample
#       stopping on an error (a probe copy): "the sample: STOPPED", N-SP3 and N-SP4 PARTIAL    S98 the readings of each
#       client stopping on an error part-way (a probe copy): the clients after it counted, PARTIAL    S99 a code only a
#       sampled client's (a) holds, asked by code "none", (c) empty: INDETERMINATE, never "none exists" beside a
#       control    S100 application rows whose data is not JSON (all; one; one, with no cancellation among those
#       read): counted, N-SP6 INDETERMINATE, never "none to check"    S101 (d) with no result (refused by the rule;
#       statuses[]=1 ignored): INDETERMINATE    S102 chat numbers of 9 and 7 digits: the first looked up, the second
#       too short    S103 a (d) answer failing alone: N-SP4 PARTIAL    S104 a (c) answer refused by the rule:
#       INDETERMINATE    S105 no service anywhere: INDETERMINATE, "no code exists anywhere"
#   Round 3 of the review — the wrapper: S106 the container's own tools not answering (its tr passing NULs through;
#       the check itself failing): refused, no log    S107 the check for another run's reader unable to read the
#       container's processes: refused, never "readers 0", even beside such a reader    S108 the stop unable to read
#       them: NOT KNOWN, never "yes"
#   Round 4 of the review — the mutation sweep (each scenario holds lines a weakened copy found unasserted):
#       S109 N-SP6's private file with one condition broken at a time (a link; a folder of mode 755; another user's
#       file): not copied, nothing kept    S110 the log file not made (a folder where it would be): refused    S111 the
#       copy cut short: not kept; copied with head -c 1048576    S112 six refusals, each its own line: a relative
#       DNB_SP_TMP, the wrapper alone, no book, the owner unreadable, the log folder a file, the lock file a folder
#       S113 a host with no timeout, no flock, no od    S114 the container's head, stat, sed or kill broken in the check
#       of its tools    S115 after a Ctrl-C: a reader that ignores TERM killed; a container not asked; a folder not
#       removed    S116 exit 2 kept beside a NOT CLEAN
#     the reader: S117 run alone, refusing each argument (exit 2, nothing read), with its control    S118 the installed
#       plugin's stops (PluginConfig::read throwing, NoAiList missing, --after with no rule, a rule with no read(), a
#       uCRM client with a put())    S119 DishNetTools asking for a write, another stored file, a save: refused,
#       counted    S120 answers cut short or failing: (a) for one client; every clients/{id}/services; those and every
#       clientId= read failing in turn; the number search answering HTML    S121 the request limit inside the sample
#       (4, 8), one client's (a) (22), after N-SP3 (35), inside N-SP4 with a code-4 row (147, 161)    S122 the book: an
#       index that fails the integrity check; kyc_config not JSON; a manual PluginConfig under an empty crm_base_url
#       S123 N-SP5: "0" read as on; Part V off in the book, on in the settings file; S6's client unbuildable, or its
#       lines indented otherwise; a null token    S124 the sample: no wa_channels; the number search by phone, by name
#       failing; the phone search throwing    S125 N-SP4 (b): HTML; an object; a probe answering an object; eleven
#       codes; a row twice; a row at code 10    S126 N-SP2: one answer cut short; the filtered path not read; an
#       11-digit client id    S127 (a) throwing    S128 no chat tables, or a quiet book, and no service anywhere
#       S129 --after with the installed read() throwing    S130 N-SP7: held by (a) alone; a code-3 row with a string
#       clientId    S131 N-SP7: a live-service client the client list leaves out (archived): its record read — a lead;
#       not read — INDETERMINATE. And S31 now asserts the clients the endless list adds to the sample.
#   Round 5 — the owner block (root docs/83 §7.3, §7.4): S132 --after, a row left out: N-SP4 NOT CLEAN, so Part U NOT
#       held, by that alone, exit 0    S133 --after, no lead: NOT held by the INDETERMINATE reading alone    S134
#       --after, a PHP warning: NOT held by the notice alone    S135 --after, uCRM not configured: NOT held, N-SP3
#       --after not made among the reasons. And S1, S6, S7, S14, S18, S35, S42, S43 and S65 now assert Part U's line
#       as the owner block's last (not decided; held; NOT held, the difference named), N-SP6's instruction (unread
#       alone; not reached alone; none for none live), N-SP7's control (holds; does not hold, twice), the sample's
#       clients from the full list, and the 405 note (11 of 12 failures; none among 18; none with no failure).
#   Round 6 — Part U's line against the run's exit (root docs/83 §7.1 Exit, §7.3): S136 --after, Ctrl-C while the
#       reader runs: the wrapper's NOT held (interrupted) in the log after the interrupted line, and on the terminal
#       S137 --after, a TERM taken when the readings had ended: exit 0, no NOT held from the wrapper. And S73 (--after,
#       the private-file question failing: held in the owner's block, then the wrapper's NOT held with exit 3 just
#       before == exit 3 ==), S133 (exit 3 from a reading: the same line), S6 and S132 (exit 0: none), S73 and S85 (no
#       --after: none), S61 (N-SP6's instruction when the private file was not written), S129 (the DIFFER detail: the
#       copy's "read" or its own reason, the installed read's "threw RuntimeException"), S7 and S69 (a read is "read"
#       on either side) and S1 (the (d) note) now assert them.
#   Round 7 — the held line against the log's == exit N == (root docs/83 §7.1 Exit, §7.3, §7.4): S138 --after, exit 3
#       from the after-sweep alone (a private folder that cannot be removed): held in the owner's block, then the
#       wrapper's NOT held after the sweep's NOT CLEAN, just before == exit 3 ==    S139 --after, the real reader and a
#       TERM taken when the readings had ended: held, == exit 0 ==, then the NOTE and the cleaning's line    S140
#       N-SP6 counting all three words    S141 --after, an installed refusal with an empty reason: "failed". And S8
#       (exit 255: the wrapper's NOT held last), S47 and S73 (the ids not kept here, said; not with --after, not when
#       answered no), S1, S6, S14, S18, S39, S42 and S43 (the owner's lines: Part U, N-SP2's old path, N-SP4's note,
#       N-SP6's words; the private file's line; Q3's meaning) now assert them.
#   Round 8 — the log's writing, the cleaning's words, the not-kept line (root docs/83 §7.1, §7.3, §7.4): S142 the
#       reader leaving its copy of the book: this run's NOTE, once    S143 the log's writing stopped with no signal (a
#       tee that exits 1): the writer's line, the cleaning's line "after the log's writing stopped"; with --after, NOT
#       held once; exit 3    S144 --after, a Ctrl-C to the group once == exit 0 == is in the log, tee lingering: the
#       writer's line (exit 130, INT), NOT held once, no NOTE, exit 3    S145 --after, a Ctrl-C after the reader's
#       held line: NOT held once    S146 the private file's question answered odd, or not answered, with nothing
#       found: the not-kept line    S147 N-SP6 counting unread and not reached alone. And S1, S6 and S27 (Part U's
#       lines; Q3's line, each form exactly, and its note with --after), the numbers' line everywhere (a number counts
#       once), S36 (answered no, nothing found: no not-kept line), S73 and S89 (the not-kept line, answered no with
#       the ids removed unseen, and answered odd), S94 (two copies of the book: no NOTE), the stop's words in every
#       cleaning's line ("not running (it had ended)", "stopped now"), S86, S137 and S139 (the NOTE: the log whole),
#       the NOT held lines (exit N; the log incomplete) and the private file's line (uCRM's client page) now assert
#       them.
#   Round 9 — the words the owner acts on (root docs/83 §7.1, §7.3, §7.4): S148 the log's writing ending with an error
#       at mask (a sed that passes the log through, then exits 1): the writer's line (exit 1); with --after, NOT held
#       once; exit 3    S149 the reader's exit 255 under a tee that exits 1: the writer's line, the cleaning's line
#       last; with --after the pipeline's NOT held (exit 255) once, never the second form; exit 3    S150 the copy of
#       the private file failing, its folder gone by the after-sweep: the not-kept line from the question's yes alone
#       S151 a private folder that may remain, nothing written: the not-kept line from the after-sweep alone    S152
#       N-SP6 none live beside a row not read: never "nothing to check by hand". And S1, S6, S17, S65 and S135 (the Part
#       U lines; N-SP7's owner line, with --after for comparison, an early return too; N-SP6's ids line, its check and
#       "nothing to check by hand"), the private file's line (a "none live" line needs nothing; uCRM's client page;
#       counts back, never an id), the not-kept line, the log's writing "ended with an error", the log "may be
#       incomplete" and the cleaning's line (the stop's "or had not started"; each folder "in its /tmp") now assert
#       them.
#   Round 10 — N-SP6's fifth word and the words the owner acts on (root docs/83 §7.1, §7.3, §7.4): S153 N-SP6's not
#       ended against none live (build nolive endx6): an End service client at code 6 alone not ended; one at 2 and 5
#       alone, and those with no service, none live — the private file's first fields, the counts by month and in all,
#       the check naming "not ended" alone, never "nothing to check by hand"    S154 the private file not written, every
#       cancellation none live (S61's probe on nolive six5): INDETERMINATE, exactly, never "nothing to check by hand"
#       S155 --after, N-SP7's early returns on the client list and on a uCRM that stopped answering: each "for
#       comparison", exactly. And S1, S18, S34, S39, S61, S100 and S140 (6006's code-6 service: not ended, the second
#       of the four words), S65 and S152 (now nolive six5: every client none live), S6 (the held: what Customer 360
#       showed; Part U alone), the private file's line (every line none live: just delete it; the client's number,
#       uCRM's address kept to its server, the number checked; which services to change) and the not-kept line (the
#       ids not needed) now assert them.
#   Round 11 — "none live" checked when N-SP4 did not read CLEAN, and the words the owner acts on (root docs/83 §7.1,
#       §7.3, §7.4): S156 N-SP6's not ended by a middle row (build ne572: 6012's services at 5, 7 and 2, in that
#       order, cancelled in 2026-11 beside a still live and a none live): its private file line, its month's line and
#       the in-all line, exactly. And S21 and S82 (N-SP4 not CLEAN: "none live" among the words to check, with the
#       sentence that says why, never "nothing to check by hand"; S82's 6001 none live in the private file), S18 and
#       S140 (the same, beside unread and not reached), S65 (N-SP4 CLEAN, every cancellation none live: nothing to
#       check by hand, as S1's exact line has no sentence), S6 (the held: Customer 360 for a client you know holds a
#       service, the status word only, never a name, a phone number or an id) and the private file's line (only the
#       lines the N-SP6 line asks to check; step 2's rules in uCRM's words; counts back, never an id, a name or a phone
#       number) now assert them; S153 is renamed for what it holds.
#   Round 12 — "none live" under every N-SP4 word but CLEAN, and the words the owner acts on (root docs/83 §7.1,
#       §7.3, §7.4): S157 the private file not written under an N-SP4 NOT CLEAN (S61's probe on S82's build): "none
#       live" among the words to check, the sentence that says why, then INDETERMINATE, exactly. And S62 (N-SP4
#       PARTIAL) and S128 (N-SP4 with no word, every cancellation none live): "none live" to check, with the sentence,
#       exactly; S6 (the held: Customer 360 for a client you know holds an Active service, whether it showed that
#       service and whether its status word is uCRM's) and the private file's line ("none live" needs nothing unless it
#       is one of them; a log with no N-SP6 line: open nothing, keep the file; the seven counts, kept as you go) now
#       assert them.
#   Round 13 — the private file written whole, and the words the owner acts on (root docs/83 §7.1, §7.4): S158 the
#       private file written part-way (a probe copy: a cut line to ids.txt.part, the write failing) and S159 its rename
#       failing (a probe copy): the reader's NOT WRITTEN and S61's N-SP6 line, exactly; no file named, none kept in
#       the log folder (nor a .part), no line about a private folder of ids (the reader removed what it made); exit 3.
#       And S1 (the private file's line: a service already Ended needs nothing, and on a Suspend only line neither does
#       one that is not Active: count neither) now asserts it.
#   Round 14 — the private file written under another name, renamed to ids.txt only once whole (root docs/83 §7.1):
#       S160 the reader stopped between its write and its rename (a probe copy: a cut line to ids.txt.part, then
#       exit(137), which ends the reader there with a code the wrapper reads as docker exec's own): N-SP6's counts
#       made, its ids line never printed; the wrapper's "did not finish" (exit 137), its NOT CLEAN for 1 private folder
#       of ids removed unseen and the not-kept line, each exactly; no file named, none kept in the log folder (nor a
#       .part), nothing left in the container's /tmp; exit 3.
#   Round 16 — Q11, a code uCRM refuses, and the probe form's and (c)'s controls (root docs/83 §5; R20-R24): S161 the
#       2 Jan shape (build r400k9: the probe at 9 and every (c) at 9 answer HTTP 400, every other request answers):
#       CLEAN, code 9 refused by uCRM, never "none exists" at 9 nor PARTIAL, exit 0; with --after, Part U's held;
#       beside it the default run, CLEAN exactly, with the probe form's control (H12)    S162 the 400 from the probe
#       alone, from (c) alone, and (c) at 9 with one HTTP 500: INDETERMINATE, each naming the condition that failed
#       S163 a 400 at 3 (not shown, and shown) and at 7: never refused    S164 beside it another probe, or a control
#       probe, answering 500    S165 a client not reached (the limit at 161), or its (c) at 9 not asked (163)    S166
#       a row at 9 in (a) or (b); the full list not to its end, not read, or holding a row with no integer code; an
#       (a) not read; a (c) the rule refuses    S167 the probe form's control answering [] or 500    S168 (c)'s
#       control: a (c) lacking a row its (a) holds; (c) at 6 failing for every client (S167, S168: each beside the
#       2 Jan shape too, where code 9 is then never refused)    S169 REFUSABLE sharing
#       code 3 with LIVE (a probe copy): INDETERMINATE on every run, a 400 at 9 or at 3 never refused. And S1, S6,
#       S14, S18 and S70 (177 GETs: one control at each code the full list shows), S62 ((c)'s failure by code and
#       kind, exactly) and S121 (each limit 7 higher) now assert them.
#   Round 17 — the controls shown at no code, the other codes' (c), the control's verdicts, the owner's lines (root
#       docs/83 §5): S170 the 2 Jan shape with no client in the sample (the held PARTIAL once), beside a NOT CLEAN
#       reading (exit 0; --after: Part U NOT held) and a PARTIAL one: the refusal on the owner line whatever its word
#       S171 a full list at code 10 alone (the probe form's control has none to ask: INDETERMINATE, and "none exists"
#       INDETERMINATE in (b) and in N-SP4, as in S105 with no service anywhere); beside the 2 Jan
#       shape, with a code the list leaves out, with the full list empty, and with (a) empty for everyone: never
#       refused    S172 (c) at 0 failing for every client: beside the 2 Jan shape, never refused; beside (c) at 6
#       failing too, (c)'s control not shown at 6 alone    S173 the probe form's control answering a row of another
#       code    S174 a (c) row at 9 that its client's (a) lacks    S175 "none exists" under a control that does not
#       hold: INDETERMINATE in (b), in N-SP4 and for the owner; the requests line's HTTP 400s read as refused, with no
#       HTTP 405 beside them    S176 the PHP notice check's control (below). And S28 and S125 (the probe form's
#       control line, exactly), S161 (the requests line, exactly, --after too), S166 (the reason on a row with no
#       integer code), S167 (the owner line: none exists INDETERMINATE) and S169 (a LIVE code refusable, the clash
#       check removed, the LIVE/ENDED test kept: never refused) now assert them.
#   Round 18 — Q11 beside a code the full list leaves out, (b)'s qualifiers, every error level (root docs/83 §5):
#       S177 the 2 Jan shape beside a code the full list leaves out (hidden5): INDETERMINATE at 9, never refused, the
#       owner line exactly    S178 the offset ignored beside the probe form's control not holding: (b)'s two
#       qualifiers joined, exactly    S179 a probe answering 500 (at 8) alone: (b)'s none exists unqualified and
#       N-SP4's INDETERMINATE, pinned, not changed    S180 R255's and R250's shapes, where no code "LEAVES OUT",
#       beside the 2 Jan shape: code 1 left out of a list at 10 and of the probe alike; the offset ignored (the full
#       list not read to its end, its page holding codes 1-7): never refused    S181 and S182 the notice check's
#       controls for a deprecation (a copy calling strlen(null): the reader's php now reports every error level) and
#       for trap_run's record. And S30 ((b)'s qualified line, exactly), S32 and S105 (the control shown at no code,
#       exactly absent), S164 and S172 (N-SP4's none exists INDETERMINATE beside (b)'s unqualified line, and the
#       owner line, exactly) and S1, S119, S161 and S175 (the requests line's "refused by this reader") assert them.
#   Round 19 — Q11 beside a service row the full list lacks, and "none exists" where asking contradicts an answer
#       (root docs/83 §5): S183 the 2 Jan shape beside a code the list leaves out and the probe says none of
#       (hidden5 probe-empty5), where no code "LEAVES OUT": INDETERMINATE at 9 naming code 5, never refused, N-SP4's
#       none exists INDETERMINATE, (b)'s own line and the contradiction line unchanged, the owner line exactly
#       S184 a row the list lacks at a code it shows (bomit6001: 6001's code-1 row, code 1 still shown by others),
#       and a sampled client's rows given a string clientId by the list (6005, bstrlead): INDETERMINATE at 9 naming
#       code 1, never refused (the 2 Jan shape itself, refused at 9, is S161 H1's)    S185 the row held by the
#       client's (a) alone (its (c) refused by the rule), by its (c) alone ((a) leaving it out), and by the installed
#       read alone (--after, a copy of the rule planting a row at 1): each INDETERMINATE at 9 naming code 1
#       S186 the probe's row at a code left out, its client never sampled (x0 hidden0str): the leaves-out check
#       decides, the lacking-row check has nothing to name. And S99 (N-SP4's none exists INDETERMINATE, exactly, and
#       for the owner) and S166 (the row with no integer code, its client not sampled: nochat405) assert them.
#   Round 21 — the probe form's control's row, "none exists" against any answer's row, --after's copy not reading
#       (root docs/83 §5, §7.1): S187 the probe form's control returning at code 1 a row of a client the full list
#       holds none for (ctlout1): (b)'s LACKS line; beside the 2 Jan shape INDETERMINATE at 9 naming code 1, never
#       refused; alone N-SP4 CLEAN and N-SP7 INDETERMINATE, exactly    S188 "none exists" at 5 where only an answer
#       that ignored the filter holds a row there (cign5): N-SP4's none exists INDETERMINATE, the contradiction
#       naming 5; without cign5 none exists at 0, 5, 8    S189 --after, the 2 Jan shape, the copy not reading one (a)
#       the installed read reads: INDETERMINATE at 9 (an (a) not read), never refused    S190 the lacking-row reason
#       over two codes, in code order, the client lacking the higher code sampled first. And S6, S7, S69, S129, S141
#       and S185 (N-SP3 --after's label; the key where both read and their rows differ), S1, S119, S161 and S175 (the
#       requests line's nouns), S44 (the PARTIAL's words), S161 (the probe's own family), S58 and S59 (no PHP notice
#       in the comparison's and S6's cases' own runs, every error level reported) and S130 (N-SP7's owner line naming
#       the control's row too) assert them.
#   Round 22 — the probe form's control's row with no integer clientId or id, the id it must match, an ignored (c) at
#       a live code, the control's lacking row at a code not live (root docs/83 §5): S191 the control returning at
#       code 1 a row with no id (ctlnoid1): beside the 2 Jan shape (b)'s not-shown line, N-SP4's INDETERMINATE
#       control line, Q11's reason, never refused, and N-SP7's item on its owner line, exactly; alone N-SP4 not CLEAN
#       and N-SP7 INDETERMINATE, exactly; with --after Part U NOT held    S192 the same with a string id (ctlstrid1)
#       S193 the control's row matched by its id under its client: a fresh id under a client whose own code-1 row
#       the list keeps (ctlfresh1), and another client's id, which the list holds, under a client whose code-1 row
#       the list holds too (ctlcross1): each INDETERMINATE at 9 naming code 1, never refused    S194 the lead's (c)
#       at 1 ignoring its filter, its live row one the list and its (a) lack (cignlead): N-SP7 INDETERMINATE, Q3 (1),
#       exactly, beside the 2 Jan shape and alone    S195 the control's row at code 2 (not live) one the list lacks,
#       no HTTP 400 anywhere (ctlout2): (b)'s LACKS line beside N-SP4 CLEAN, N-SP7 made, Q3 (2), exit 0. And S161
#       (the 2 Jan shape's N-SP7: made, exactly) asserts them.
#   Round 23 — N-SP7 against the probe form's control, an ignored (c) at any code, and every answer that may hold a live
#       row N-SP7 does not check against the full list (root docs/83 §5, §7.1 N-SP7; Q3 is settled from N-SP7's line
#       alone, §7.4 step 3): S196 asking by code said none at code 3, live, which the full list does not show, while
#       the probe form's control does not hold — no row at 1 (no3 probe-empty1) or HTTP 500 at 2 (no3 ctl500k2) — and,
#       where the control was shown at no code (only10), the item's own words    S197 the lead's (c) at 4, not live,
#       ignoring its filter with a live row the full list and its (a) lack (cignlead4)    S198 the probe at 0 answering
#       the lead's code-1 row (pf0lead) or a JSON object (probeobj0)    S199 the control at 2, shown and not live,
#       answering the same (ctl2lead, ctlobj2)    S200 the lead's (c) at 4 refused by the rule, its live row in it
#       (cref4lead)    S201 the lead's (d) refused by the rule (dreflead) or ignoring statuses[]=1 (dsilead), its
#       live row in it    S202 the readings of each client stopping on an error at the third client (S98's probe
#       copy)    S203 N-SP4 (b) stopping on an error in the control at code 1, the full list read (a probe copy): each
#       N-SP7 INDETERMINATE, exactly, Q3 (1), exit 3, alone and, but for ctl500k2, only10, probeobj0, ctlobj2 and
#       dsilead, beside the 2 Jan shape. And S161 (the 2 Jan shape's N-SP7: made, exactly) and S194 (the ignored (c)'s
#       item in its new words) assert them.
# then weakened copies of the reader (R1-R311) and of the wrapper (X1-X106) — each must be caught, and each run must
# reach the reader's last line (a crashed copy proves nothing; the copies of a refusal or a stop, judged(), are judged
# on what they print instead) — with the unchanged reader and wrapper as their controls. R80-R158 and X34-X56 are the
# round-4 sweep's own copies (its ids in a comment on each), R159-R180 and X57 round 5's (the owner block), R181-R185
# and X58-X62 round 6's (Part U against the exit; three owner lines), R186-R191 and X63-X70 round 7's (the held line
# against the log's exit; the owner's lines; the not-kept line), R192-R196 and X71-X83 round 8's (the Part U lines;
# Q3's meaning and note; the numbers; the NOT held lines; the log's writing; the stop's words; the NOTEs; the not-kept
# line; uCRM's client page), each run against the scenario whose lines it would undo; X70 is round 8's now (the
# after-sweep's not-kept line), its round-7 check (answered no) now S73's own assertion; R197-R204 and X84-X93 round 9's
# (the words the owner acts on; the log's writing at mask and at exit 255; the not-kept line's two sources), each
# judged by what its change prints as well as by what it loses, as X73, X75, X77 and X83 now are; R205-R212 and
# X94-X97 round 10's (N-SP6's "not ended": the check, the words, the condition, code 5; "nothing to check by hand"
# without the file; N-SP7's early returns with --after; the held, the private file's line and the not-kept line back
# to round 9's, and the private file's line without each new sentence), each judged by what its change prints, and
# R188 and R204 now judged by what they print too; R213-R223 and X98-X100 round 11's (N-SP6's not ended by a middle
# row: a test of every row, of the first, of the last, ENDED with 7, the by-month order; "none live" when N-SP4 did not
# read CLEAN: the gate, the sentence, the words, the condition, the gate inverted; the held and the private file's line
# back to round 10's, and the private file's line without each new sentence), each judged by what its change prints,
# with X14, X82, X88, X94, X95 and X96 moved onto round 11's line (X88 now drops the words on "none live" alone);
# R224-R227 and X101-X104 round 12's (N-SP4 PARTIAL, and no word, taken as CLEAN; the sentence only where the file was
# written; the held and the private file's line back to round 11's; the private file's line without what to do when
# the log holds no N-SP6 line, without the seven counts, and with "unless that line names it too" again), each judged
# by what its change prints, with S77, X14, X68, X88, X94, X95, X98 and X99 moved onto round 12's line and R186,
# R193, R198, R212 and R223 onto round 12's held; R228-R230 and X105-X106 round 13's (the old direct write to ids.txt
# with no cleanup; the cleanup dropped; a failed rename not counted; the private file's line without the sentence on a
# service already Ended, and back to round 12's), each judged by what its change prints, with S77, X14, X94, X98 and
# X101 moved onto round 13's line; R231 round 14's (the private file written straight to ids.txt, its cleanup kept:
# S160's probe, the reader stopped between its write and its rename), judged by what its change prints (judged(): the
# copy is meant to stop before the reader's last line); R232-R252 round 16's (Q11's rule: any failure read as the
# refusal; (c) at 9, or every other code, not required; a live code refusable, with and without the run-time check;
# "none exists" at the refused code; the probe form's control not asked, its [] or its failure ignored; (c)'s control
# not tested, its refusal dropped, not required at each code; the refused (c) answers counted as not had; the probe's
# null read as none (R24); the held PARTIAL dropped; the refusal decided in (b); and each of Q11's conditions on the
# two controls and on the lists, dropped alone: refused over the failure), each judged by what its change prints,
# with R150's anchor moved onto round 16's line; R253-R266 round 17's (the reason on a row with no integer code back
# to round 16's words; N-SP4's and Q11's controls shown at no code, each dropped; the other codes' (c) not required;
# the control's two verdicts, each dropped; (c)'s row codes not read; the held PARTIAL with no sample dropped; the
# refusal on the owner line only when CLEAN; "none exists" under a failed control, in N-SP4 and in (b); the requests
# line's HTTP 400s said with nothing refused, and counted without the probe; "none exists" with the probe form's
# control asked at no code, in (b) and in N-SP4: R267-R268), each judged by what its change prints,
# with R238 judged on S167's line ("none to ask" where it reads "not shown at 3"), since round 17 makes that copy
# INDETERMINATE rather than CLEAN; R269-R274 round 18's (Q11's leaves-out check dropped; (b)'s incomplete-list
# qualifier dropped; N-SP4's control-at-no-code line without its full-list test, and without its code-exists test;
# N-SP4's none exists without its probes' test; the requests line back to round 17's words), each judged by what its
# change prints, with R250 and R255 moved onto S180's shapes, since round 18's leaves-out check decides S166's
# b-endless and S171's left-out case once the condition each copy drops is gone; R275-R281 round 19's (Q11's
# lacking-row check dropped, on S184's and S183's shapes; N-SP4's none exists without its contradiction test, on
# S99's shape, since on S183's the probe at 9 left unsettled keeps it INDETERMINATE by itself; the lacking-row check
# with the code asked kept in, on S166's a9; each of the (a), (c) and installed-read rows left out of it, on S185's
# shapes), each judged by what its change prints, with R253 moved onto nochat405 (the client whose row the list
# gives a string clientId not sampled) and R269 onto S186's shape, since round 19's check decides S166's bstrlead
# and S177's hidden5 first, and R255 judged by the reason that replaces its own: with the lacking-row check, the
# probe form's control shown at no code can no longer let a refusal through; R282-R292 round 21's (Q11's check on the
# control's row dropped, on S187's shape, and N-SP7's count of it; $contra without $rowAt, on S188's; Q11's "an (a)
# not read" without the copy's own (a), on S189's; N-SP3 --after's label back, and the key without "(their rows
# differ)", on S6's and S69's; the probe back in the services list's family, on S161's; the requests line's nouns back
# to round 18's, on S1's, and the PARTIAL's words back, on S44's; the lacking-row codes not sorted, on S190's; a
# deprecation where the comparison and S6's cases load the rule, judged by S58's and S59's notice checks), each
# judged by what its change prints, with R35, R63 and R153 judged by N-SP7's own line (on bomit6001 the probe form's
# control returns 6001's code-1 row too, which keeps Q3 at (1) and joins the owner line), R275, R279 and R280 by the
# control's-row reason that now follows the lacking-row check on their shapes, and R151's and R184's anchors given
# the comparison's fourth field; R293-R297 round 22's (the control's row with no integer clientId or id read as held,
# on S191's shape, and N-SP7's item on it dropped; the control's row matched by its client's code alone, on S193's
# fresh id, and by an id anywhere in the list, on S193's crossed id; N-SP7's item on an ignored (c) at a live code
# dropped, on S194's), each judged by what its change prints. No earlier scenario or copy moved: round 22's checks
# decide only shapes no earlier one builds, but for S24's and R7's c-ignored, where N-SP7 now reads INDETERMINATE,
# which neither asserts (R7 is still judged by N-SP4's line, which it drops); R298-R311 round 23's (N-SP7's item on
# "none" at a live code under a control that does not hold dropped, then without the control's failure, then without
# the control shown at no code; the ignored (c) back to a live code alone; the probe's and the control's part of the
# item on an answer not checked dropped, and each without the answer that is not a list of records; the item on a (c)
# refused at a code not live dropped; the item on a (d) not checked dropped, and without the (d) that ignored
# statuses[]=1; the items on the sampled clients not read and on (b) stopped dropped, each with its throw (caught():
# crash-ok); (b) never marked read to its end), each judged by what its change prints: N-SP7 made, Q3 (2), or for
# R300 and R311 the item's own line. Only S194's words and R297's anchor moved (the ignored (c)'s item no longer says
# "at a live code"). Round 23's items also decide N-SP7 on S24's c-ignored (INDETERMINATE since round 22, now naming
# every code and its (d)), S28's, S125's and S173's probe shapes, S101's dref and dsi, S105's, S128's, S170's, S171's
# and S180's nosvc and only10 (INDETERMINATE already, by the live-client control), S174's cign9, S188's cign5 and S98's
# copy, where N-SP7 reads INDETERMINATE, which none asserts; every copy on those shapes is judged by a (b), N-SP3,
# N-SP4 or N-SP6 line, or by a done line already naming N-SP7 (R150), none of which round 23 changes.
# A copy that could not be made, or was never run, is never
# judged (caught() and ran() refuse it, on the previous run's output): shown by a control before the copies (C0).
# Privacy is checked on EVERY run of the wrapper inside a scenario (its terminal and its log), not only where a block
# asserts it; the runs that plant text on purpose are named, each with its reason. Since round 17, so is the absence of
# a PHP notice, warning or error, in the reader's own form and in PHP's, on every run inside a scenario (the reader's
# and the wrapper's, rdalone and trap_run too); since round 18 of a deprecation too: the reader's php reports every
# error level (the fake docker and rdalone add error_reporting=-1; the wrapper's own line is unchanged). The runs that
# provoke one on purpose are named, each with its reason; S176, S181 (a deprecation) and S182 (trap_run) are its
# controls. Since round 21 S58 and S59 check their own runs of the comparison and of S6's cases too, every error level
# reported (R292 their control). The copies run outside the scenarios and are not checked: a copy's change may
# provoke one.
#
# Every block declares how many assertions it makes, and a block that makes another number FAILS. A command the harness
# cannot find is recorded and FAILS at the end, and every helper must be defined before the first scenario. Not
# date-bound: build.php dates every message from the moment it runs.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/guard.sh"   # first: before anything is made, refuse anywhere but a sandbox
SRCREPO="$(cd "$HERE/../../.." && pwd)"
COMMIT=3dceff8
PLUGIN=dishnet-hybrid-sudan
WRAP="$SRCREPO/scripts/services-path-readings.sh"; READ="$SRCREPO/scripts/services-path-readings.php"
BUILDLIB="${SPR_BUILD_LIB:-/home/user/f109s1-build/dishnet-hybrid-sudan/lib/UcrmClientServices.php}"   # step 1's rule (305fd51)
[ "$(id -u)" = 0 ] || { echo "run as root (it drops to uid 1000 for the container's user)"; exit 2; }
command -v setpriv >/dev/null || { echo "setpriv is needed"; exit 2; }
git -C "$SRCREPO" cat-file -e "$COMMIT^{commit}" 2>/dev/null || { echo "this checkout lacks $COMMIT"; exit 2; }
[ -f "$BUILDLIB" ] || { echo "the build's lib/UcrmClientServices.php is not at $BUILDLIB (SPR_BUILD_LIB moves it)"; exit 2; }

SB="$(mktemp -d /tmp/sprd-XXXXXX)"; chmod 755 "$SB"
LPID=""
cleanup() { [ -n "$LPID" ] && kill "$LPID" 2>/dev/null; [ -n "${DPID:-}" ] && kill "$DPID" 2>/dev/null; wait 2>/dev/null; mountpoint -q "$SB/tinytmp" 2>/dev/null && umount "$SB/tinytmp"; rm -rf "${SB:?}"; }
trap cleanup EXIT
: > "$SB/cnf"
command_not_found_handle() { printf '%s\n' "$1" >> "$SB/cnf"; printf 'harness: command not found: %s\n' "$1" >&2; return 127; }
PASS=0; FAIL=0; PRIVRUNS=0; NOTERUNS=0
ok()    { PASS=$((PASS + 1)); echo "  ok   $1"; }
bad()   { FAIL=$((FAIL + 1)); echo "  FAIL $1"; [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/       /' | head -30; return 0; }
check() { if [ "$1" = "$2" ]; then ok "$3"; else bad "$3" "got [$1], wanted [$2]"; fi; }
has()   { if grep -qF -- "$2" <<< "$1"; then ok "$3"; else bad "$3" "not found: $2"; fi; }
hasnt() { if grep -qF -- "$2" <<< "$1"; then bad "$3" "found: $2"; else ok "$3"; fi; }
SCEN=""; SCEN_WANT=0; SCEN_AT=0
scen() { scen_close; SCEN="$1"; SCEN_WANT="$3"; SCEN_AT=$((PASS + FAIL)); echo "-- $1 $2"; }
scen_close() {
  [ -n "$SCEN" ] || return 0
  local id="$SCEN" n=$((PASS + FAIL - SCEN_AT)); SCEN=""
  if [ "$n" = "$SCEN_WANT" ]; then ok "$id: all $n of its assertions made"
  else bad "$id: $n assertion(s) made, $SCEN_WANT declared — part of the block was skipped, or it changed without its count"; fi
}

# ── the sandbox ──────────────────────────────────────────────────────────────────────────────────────────────────────
mkdir -p "$SB/plugins" "$SB/bin" "$SB/logs" "$SB/ctmp" "$SB/ctmp2" "$SB/tinytmp"
chmod 1777 "$SB/ctmp" "$SB/ctmp2"
git -C "$SRCREPO" archive "$COMMIT" "$PLUGIN" | tar -x -C "$SB/plugins" || { echo "archive failed"; exit 2; }
chown -R 1000:1000 "$SB/plugins"   # as on a server where the plugin's user owns the tree: the reader could write there
P="$SB/plugins/$PLUGIN"; D="$SB/plugins/.$PLUGIN-data"
PORT=$(( 20000 + RANDOM % 20000 ))
: > "$SB/fake.log"; chmod 666 "$SB/fake.log"
build() { php -d log_errors=0 "$HERE/build.php" "$P" "$D" "http://127.0.0.1:$PORT" "$SB/fx.json" "$@" >/dev/null || { echo "build.php failed"; exit 2; }
          chown -R 1000:1000 "$D" "$P/ucrm.json" "$P/.deployed-commit"; chmod 755 "$SB/plugins"; chmod 644 "$SB/fx.json"; }
build
NONCE="$(od -An -N8 -tx1 /dev/urandom | tr -cd '0-9a-f')"
FAKE_FX="$SB/fx.json" FAKE_LOG="$SB/fake.log" FAKE_NONCE="$NONCE" php -S "127.0.0.1:$PORT" "$HERE/fake-ucrm.php" >/dev/null 2>&1 & LPID=$!
for _ in $(seq 50); do spr_fake_is_ours "$PORT" "$LPID" "$NONCE" && break; sleep 0.1; done
spr_fake_is_ours "$PORT" "$LPID" "$NONCE" || { echo "guard: REFUSED — the server on port $PORT is not this harness's fake uCRM (it did not start, or another process answers there)"; exit 2; }
: > "$SB/fake.log"

cat > "$SB/bin/docker" <<SH
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$SB/docker.log"
[ "\$1" = exec ] || { echo "fake docker: only exec" >&2; exit 1; }; shift
user=""; envs=(); inter=""; while :; do case "\$1" in -u) user="\$2"; shift 2 ;; -e) envs+=("\$2"); shift 2 ;; -i) inter=1; shift ;; *) break ;; esac; done
[ "\$1" = ucrm ] || { echo "Error: No such container: \$1" >&2; exit 1; }; shift
# the wrapper's first question, "is a reader of another run still running?" (its script ends echo "readers …"): failing
# alone (dockerfail-pre); dockerfail-sh spares it, so that the run starts and every later question fails
case "\$1 \${3:-}" in "sh "*'echo "readers '*) pre=1 ;; *) pre="" ;; esac
[ -f "$SB/dockerfail-pre" ] && [ -n "\$pre" ] && { echo "Error: container is restarting" >&2; exit 1; }
# the check of the container's own tools (its script ends echo "tools ok"): failing alone (dockerfail-probe); dockerfail-sh
# spares it too
case "\$1 \${3:-}" in "sh "*'echo "tools ok"'*) probe=1 ;; *) probe="" ;; esac
[ -f "$SB/dockerfail-probe" ] && [ -n "\$probe" ] && { echo "Error: container is restarting" >&2; exit 1; }
[ -f "$SB/dockerfail-sh" ] && [ "\$1" = sh ] && [ -z "\$pre" ] && [ -z "\$probe" ] && { echo "Error: container is restarting" >&2; exit 1; }
[ -f "$SB/dockerfail-cat" ] && { [ "\$1" = cat ] || [ "\$1" = head ]; } && { echo "Error: container is restarting" >&2; exit 1; }
# round 9 (code[2]): the copy of the private file failing once its folder is gone (dockerfail-headrm: head removes the
# folder of the file it is asked for, in the container's /tmp only, then fails), so that the after-sweep finds none
[ -f "$SB/dockerfail-headrm" ] && [ "\$1" = head ] && { d="\$(dirname -- "\${@: -1}")"; case "\$d" in "$SB"/ctmp*/sp-private-*) rm -rf -- "\${d:?}" ;; esac; echo "Error: container is restarting" >&2; exit 1; }
# the stop of this run's reader (its script holds kill -TERM): 2 s slow (dockerslow-stop), hanging 30 s (dockerhang-stop:
# the wrapper's timeout must end it), or run as uid 1001, which cannot signal the reader (dockerstop-as)
case "\$1 \${3:-}" in "sh "*"kill -TERM"*)
  [ -f "$SB/dockerslow-stop" ] && sleep 2
  [ -f "$SB/dockerhang-stop" ] && exec sleep 30
  [ -f "$SB/dockerstop-as" ] && user=1001:1001 ;; esac
# as the reader starts (the one interactive exec): another run's folders made in the container's /tmp after this run's
# first sweep (plantextra: one private folder, two copy folders), or this run's private folder made first by uid 1001,
# its ids.txt a link to the book (plantlink)
if [ -n "\$inter" ]; then
  tmpd=""; for e in "\${envs[@]}"; do case "\$e" in TMPDIR=*) tmpd="\${e#TMPDIR=}" ;; esac; done; tok="\${@: -1}"
  if [ -f "$SB/plantextra" ]; then for k in sp-private-0123456789ab sp-book-0123456789ab sp-book-0123456789ac; do mkdir -p "\$tmpd/\$k"; : > "\$tmpd/\$k/f"; chown -R 1000:1000 "\$tmpd/\$k"; chmod 700 "\$tmpd/\$k"; done; fi
  if [ -f "$SB/plantlink" ]; then mkdir -m 755 "\$tmpd/sp-private-\$tok"; ln -s "$D/plugin.sqlite3" "\$tmpd/sp-private-\$tok/ids.txt"; chown -h 1001:1001 "\$tmpd/sp-private-\$tok/ids.txt" "\$tmpd/sp-private-\$tok"; fi
  # round 4: one of the private file's conditions broken at a time, every other as the reader would make it: its ids.txt
  # a link to the book in a folder of the owner's of mode 700 (plantfl), the folder of mode 755 (plantdm), the file
  # uid 1001's, mode 644 (plantfo)
  if [ -f "$SB/plantfl" ]; then mkdir -m 700 "\$tmpd/sp-private-\$tok"; ln -s "$D/plugin.sqlite3" "\$tmpd/sp-private-\$tok/ids.txt"; chown -h 1000:1000 "\$tmpd/sp-private-\$tok/ids.txt" "\$tmpd/sp-private-\$tok"; fi
  if [ -f "$SB/plantdm" ]; then mkdir -m 755 "\$tmpd/sp-private-\$tok"; printf 'x\\n' > "\$tmpd/sp-private-\$tok/ids.txt"; chmod 600 "\$tmpd/sp-private-\$tok/ids.txt"; chown -R 1000:1000 "\$tmpd/sp-private-\$tok"; fi
  if [ -f "$SB/plantfo" ]; then mkdir -m 700 "\$tmpd/sp-private-\$tok"; printf 'x\\n' > "\$tmpd/sp-private-\$tok/ids.txt"; chmod 644 "\$tmpd/sp-private-\$tok/ids.txt"; chown 1000:1000 "\$tmpd/sp-private-\$tok"; chown 1001:1001 "\$tmpd/sp-private-\$tok/ids.txt"; fi
fi
# the question "did the reader write the private file?" alone: failing (dockerfail-ask), answered no (dockerlie-ask), or
# (round 8) answered odd (dockerodd-ask)
case "\$1 \${3:-}" in "sh "*"then echo yes"*)
  [ -f "$SB/dockerfail-ask" ] && { echo "Error: container is restarting" >&2; exit 1; }
  [ -f "$SB/dockerodd-ask" ] && { echo odd; exit 0; }
  [ -f "$SB/dockerlie-ask" ] && { echo no; exit 0; } ;; esac
# the reader's run (the one interactive exec): docker exec's own exit code instead (dockerexit holds it), or the reader
# detached from the signal, as a process in the container is when docker exec has no terminal (dockerdetach)
[ -n "\$inter" ] && [ -f "$SB/dockerexit" ] && { cat >/dev/null; exit "\$(cat "$SB/dockerexit")"; }
# round 18: the reader's php (the one interactive exec) reports every error level, whatever this host's php.ini masks
# (E_DEPRECATED here), so that the notice check below sees a deprecation too; the wrapper's own php line is unchanged
[ -n "\$inter" ] && [ "\$1" = php ] && set -- php -d error_reporting=-1 "\${@:2}"
umask 022   # a container's own umask: docker exec does not carry the wrapper's 077 into it
# a container whose tr passes NULs through (cat): for every command (dockerbrokentr), for the check for another run's
# reader alone (dockerbrokentr-pre), or for the stop of this run's reader alone (dockerbrokentr-stop)
CPATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
case "\$1 \${3:-}" in "sh "*"kill -TERM"*) stop=1 ;; *) stop="" ;; esac
if [ -f "$SB/dockerbrokentr" ] || { [ -f "$SB/dockerbrokentr-pre" ] && [ -n "\$pre" ]; } || { [ -f "$SB/dockerbrokentr-stop" ] && [ -n "\$stop" ]; }; then CPATH="$SB/brokentr:\$CPATH"; fi
# round 4: one of the tools the check of the container's tools asks for, broken for that check alone (dockerbroken-probe
# names it: head printing nothing, stat answering "unknown unknown", sed printing nothing, or a shell whose kill fails)
[ -f "$SB/dockerbroken-probe" ] && [ -n "\$probe" ] && CPATH="$SB/broken-\$(cat "$SB/dockerbroken-probe"):\$CPATH"
E=(env -i PATH="\$CPATH" HOME=/tmp "\${envs[@]}")
# round 4: the book's owner asked for and answered "unknown:unknown" (dockerstat-odd); the copy of the private file cut
# to its first 3 bytes (dockertrunc-head)
[ -f "$SB/dockerstat-odd" ] && [ "\$1" = stat ] && { echo "unknown:unknown"; exit 0; }
if [ -f "$SB/dockertrunc-head" ] && [ "\$1" = head ]; then setpriv --reuid="\${user%%:*}" --regid="\${user##*:}" --clear-groups "\${E[@]}" "\$@" | head -c 3; exit 0; fi
if [ -n "\$inter" ] && [ -f "$SB/dockerdetach" ]; then
  # a docker client that catches SIGINT and exits 130 (by default), or one that dies of it (dockerdie)
  if [ -f "$SB/dockerdie" ]; then trap 'trap - INT; kill -INT \$\$' INT; else trap 'exit 130' INT; fi
  setsid setpriv --reuid="\${user%%:*}" --regid="\${user##*:}" --clear-groups "\${E[@]}" "\$@" <&0 & wait \$!; exit \$?
fi
if [ -n "\$user" ]; then exec setpriv --reuid="\${user%%:*}" --regid="\${user##*:}" --clear-groups "\${E[@]}" "\$@"; else exec "\${E[@]}" "\$@"; fi
SH
chmod 755 "$SB/bin/docker"
mkdir -p "$SB/brokentr"; printf '%s\n' '#!/bin/sh' 'exec cat' > "$SB/brokentr/tr"; chmod 755 "$SB/brokentr" "$SB/brokentr/tr"   # the fake's broken tr
# round 4: the probe's broken tools (dockerbroken-probe): kill is the shell's own, so its shell is wrapped with a kill
# function that fails (a function outranks a regular builtin)
mkdir -p "$SB/broken-head" "$SB/broken-stat" "$SB/broken-sed" "$SB/broken-kill"
printf '%s\n' '#!/bin/sh' 'exit 0' > "$SB/broken-head/head"
printf '%s\n' '#!/bin/sh' 'echo "unknown unknown"' > "$SB/broken-stat/stat"
printf '%s\n' '#!/bin/sh' 'exit 0' > "$SB/broken-sed/sed"
printf '%s\n' '#!/bin/sh' '[ "$1" = -c ] || exit 2' 's="$2"; shift 2' 'exec /bin/sh -c "kill() { return 1; }
$s" "$@"' > "$SB/broken-kill/sh"
chmod 755 "$SB"/broken-* "$SB/broken-head/head" "$SB/broken-stat/stat" "$SB/broken-sed/sed" "$SB/broken-kill/sh"
# round 8 (R5): the log's writing stopped — a tee that passes the log through to the real one, then exits 1 (failtee), or
# then lingers until a signal ends it (slowtee); put first on the wrapper's PATH by run_wrap's RWPRE or trap_run's TRAPPRE
TEEBIN="$(command -v tee)"; mkdir -p "$SB/failtee" "$SB/slowtee"
printf '%s\n' '#!/bin/sh' "\"$TEEBIN\" \"\$@\"" 'exit 1' > "$SB/failtee/tee"
printf '%s\n' '#!/bin/sh' "\"$TEEBIN\" \"\$@\"" 'exec sleep 30' > "$SB/slowtee/tee"
chmod 755 "$SB/failtee" "$SB/slowtee" "$SB/failtee/tee" "$SB/slowtee/tee"
# round 9 (code[0]): the log's writing ending with an error at mask — a sed that, for mask's own two scripts alone, passes
# the stream through the real one, then exits 1 (failsed); every other use runs the real sed. Put first on the
# wrapper's PATH by run_wrap's RWPRE
SEDBIN="$(command -v sed)"; mkdir -p "$SB/failsed"
printf '%s\n' '#!/bin/sh' "case \"\$*\" in '-u -E s/[0-9]{9,}/<digits>/g'|'-E s/[0-9]{9,}/<digits>/g') \"$SEDBIN\" \"\$@\"; exit 1 ;; esac" "exec \"$SEDBIN\" \"\$@\"" > "$SB/failsed/sed"
chmod 755 "$SB/failsed" "$SB/failsed/sed"

# ── the helpers: every one defined here, before the first scenario ──────────────────────────────────────────────────
snap() { (cd "$SB/plugins" && find . -type f ! -name 'plugin.sqlite3-wal' ! -name 'plugin.sqlite3-shm' -print0 | sort -z | xargs -0 sha256sum); }
rowsdump() {  # every table's rows, in order, hashed: a write the -wal would hide shows here
  php -r '$p = new PDO("sqlite:file:" . $argv[1] . "?mode=ro", null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]); $o = "";
    foreach ($p->query("SELECT name FROM sqlite_master WHERE type = \"table\" ORDER BY name")->fetchAll(PDO::FETCH_COLUMN) as $t) {
      $o .= $t . ":" . hash("sha256", json_encode($p->query("SELECT * FROM [" . $t . "] ORDER BY rowid")->fetchAll(PDO::FETCH_NUM))) . "\n"; }
    echo hash("sha256", $o);' "$D/plugin.sqlite3"
}
run_wrap() {  # $1 = the wrapper (it reads the reader beside it); the rest = its arguments; TMPD overrides the temporary folder,
  # PWO runs it on a PATH without that command (pathwithout), RWPRE (round 8) puts a folder first on its PATH
  local w="$1"; shift; rm -f "$SB/logs/"services-path-readings-*; : > "$SB/docker.log"; : > "$SB/fake.log"
  local pth="${RWPRE:+$RWPRE:}$SB/bin:$PATH"; [ -n "${PWO:-}" ] && pth="$SB/bin:$SB/pw-$PWO"   # PWO: a PATH without that command
  OUT="$(PATH="$pth" UCRM_CONTAINER="${CONT:-ucrm}" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_SP_TMP="${TMPD:-$SB/ctmp}" bash "$w" "$@" 2>&1 </dev/null)"; RC=$?; RAN=1
  LOGF="$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
  PRIVF="$(ls "$SB/logs/"services-path-readings-*-ids.txt 2>/dev/null | head -1)"
  privrec
}
# every run inside a scenario: its terminal and its log hold nothing planted, no number, no id — except the runs that
# plant text on purpose (PLANTOK names the reason), whose own blocks assert what they show
privrec() {
  [ -n "$SCEN" ] || return 0
  noterec "$OUT" "$LOGT"
  PRIVRUNS=$((PRIVRUNS + 1))
  if [ -n "${PLANTOK:-}" ]; then printf '%s: exempt — %s\n' "$SCEN" "$PLANTOK" >> "$SB/privexempt"; return 0; fi
  local a b; a="$(leaks "$OUT")"; b="$(leaks "$LOGT")"
  [ "$a" = " none" ] && [ "$b" = " none" ] || printf '%s: terminal%s; log%s\n' "$SCEN" "$a" "$b" >> "$SB/privrec"
}
leaks() {  # $1 = text: every planted string, fictitious number or id it holds (the cat line and the hex fingerprint excluded)
  local t; t="$(grep -v -e '^The log: ' -e '^  installed commit [0-9a-f]\{7\} · the reader [0-9a-f ]*$' <<< "$1" | sed "s#$SB#<SB>#g")"; local leaked=""
  for s in $(grep -ohE 'PLANT_[A-Za-z0-9_]+' "$HERE/build.php" "$HERE/fake-ucrm.php" | sort -u); do grep -qF "$s" <<< "$t" && leaked="$leaked $s"; done
  for s in PLANT 0700000 '700000' '<digits>' 127.0.0.1 ":$PORT" 'example.invalid' '.invalid' 'PHP Warning' 'PHP Notice' 'PHP Deprecated' 'PHP Fatal' 'Stack trace'; do grep -qF -- "$s" <<< "$t" && leaked="$leaked $s"; done
  # the clients' ids (6001-6014, 6099, 7700-7710, 770001-770600), their services' (60010-60140, 69800-69810, 69990-69999,
  # 90000-90098, 990001-990600), the applications' (4101-4111, 880001-880600)
  grep -qE '(^|[^0-9.])(60(0[1-9]|1[0-4]|99)|77(0[0-9]|10)|770[0-9]{3}|60[01][0-9]{2}|601[0-4][0-9]|698(0[0-9]|10)|6999[0-9]|900[0-9]{2}|990[0-9]{3}|41(0[1-9]|1[01])|880[0-9]{3}|5[0-9]{6})([^0-9]|$)' <<< "$t" && leaked="$leaked an-id"
  printf '%s' "${leaked:- none}"
}
privacy() { check "$(leaks "$1")" " none" "$2: nothing planted, no number, no id, no name"; }
# round 17: how many lines of $1 report a PHP notice, warning or error, in either form: the reader's own line (its
# handler hides the text) or PHP's own (display_errors=stderr prints "Warning: …", a log "PHP Warning: …")
phpnotes() { grep -cE '^  \(a PHP notice or warning at line |(^|[^A-Za-z])(PHP )?(Warning|Notice|Deprecated|Fatal error|Parse error): ' <<< "$1"; }
noterec() {  # $1 the terminal, $2 the log: every run inside a scenario holds none, except the runs that provoke one on
  # purpose (NOTEOK names the reason), whose own blocks assert what they show
  [ -n "$SCEN" ] || return 0
  NOTERUNS=$((NOTERUNS + 1))
  if [ -n "${NOTEOK:-}" ]; then printf '%s: exempt — %s\n' "$SCEN" "$NOTEOK" >> "$SB/noteexempt"; return 0; fi
  local a b; a="$(phpnotes "$1")"; b="$(phpnotes "$2")"
  [ "$a:$b" = "0:0" ] || printf '%s: terminal %s; log %s\n' "$SCEN" "$a" "$b" >> "$SB/noterec"
}
ended() { grep -qE '^== done: ' <<< "$OUT"; }
lastowner() { awk '/^== for the owner ==$/ {f = 1; next} f && /^$/ {exit} f {l = $0} END {print l}' <<< "$OUT"; }   # the owner block's last line
pfl() {  # $1 = the line count, $2 = the kept file: the private file's line, as the wrapper prints it (root docs/83 §7.1)
  printf '  N-SP6'\''s private file (the application and uCRM client ids, %s line(s)): %s — mode 600. It is not the log: never send it or show it. Once the log is sent, open it on the server with:  less %s  (q closes it). Open only the lines that begin with a word the N-SP6 line under "== for the owner ==" asks to check ("none live" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under "== for the owner ==" at all (the reader did not finish), open nothing and keep the file until you are told: send the log. For each such line, open its client by the number after the word client (never the application'\''s): with uCRM open in the browser, keep only https://, the server'\''s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client'\''s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading "cancelled no date", as one you cannot tell; and leave any you cannot tell. A service already Ended needs nothing, and on a Suspend only line neither does one that is not Active: count neither. Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then delete the file with:  rm %s' "$1" "$2" "$2" "$2"
}
pfl12() {  # round 12's line (X106)
  printf '  N-SP6'\''s private file (the application and uCRM client ids, %s line(s)): %s — mode 600. It is not the log: never send it or show it. Once the log is sent, open it on the server with:  less %s  (q closes it). Open only the lines that begin with a word the N-SP6 line under "== for the owner ==" asks to check ("none live" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under "== for the owner ==" at all (the reader did not finish), open nothing and keep the file until you are told: send the log. For each such line, open its client by the number after the word client (never the application'\''s): with uCRM open in the browser, keep only https://, the server'\''s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client'\''s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading "cancelled no date", as one you cannot tell; and leave any you cannot tell. Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then delete the file with:  rm %s' "$1" "$2" "$2" "$2"
}
pfl11() {  # round 11's line (X101)
  printf '  N-SP6'\''s private file (the application and uCRM client ids, %s line(s)): %s — mode 600. It is not the log: never send it or show it. Once the log is sent, open it on the server with:  less %s  (q closes it). Open only the lines that begin with a word the N-SP6 line under "== for the owner ==" asks to check ("none live" needs nothing unless that line names it too); if there are none, there is nothing to open or report: just delete the file. For each such line, open its client by the number after the word client (never the application'\''s): with uCRM open in the browser, keep only https://, the server'\''s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client'\''s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading "cancelled no date", as one you cannot tell; and leave any you cannot tell. When every such line is checked, report back the counts that step asks for (never an id, a name or a phone number), then delete the file with:  rm %s' "$1" "$2" "$2" "$2"
}
pfl10() {  # round 10's line (X98)
  printf '  N-SP6'\''s private file (the application and uCRM client ids, %s line(s)): %s — mode 600. It is not the log: never send it or show it. Once the log is sent, open it on the server with:  less %s  (q closes it). A line that begins "none live" needs nothing; if every line does, there is nothing to open or report: just delete the file. For each other line, open its client by the number after the word client (never the application'\''s): with uCRM open in the browser, keep only https://, the server'\''s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client'\''s services only as root docs/83 §7.4 step 2 says: a service that started after the month on the line is a later sign-up (leave it), one already ended needs nothing, and if you cannot tell, or do not know its status word, leave it. When every such line is checked, report back the counts that step asks for (never an id), then delete the file with:  rm %s' "$1" "$2" "$2" "$2"
}
pfl9() {  # round 9's line (X94)
  printf '  N-SP6'\''s private file (the application and uCRM client ids, %s line(s)): %s — mode 600. It is not the log: never send it or show it. Once the log is sent, open it on the server with:  less %s  (q closes it). A line that begins "none live" needs nothing. For each other line, open its client by its id: with uCRM open in the browser, keep the address up to the part before the first /crm and type /crm/client/<client id> after it; never search the Clients list for the number, and if that page shows no client, leave it and count it. When every such line is checked, report back the counts root docs/83 §7.4 step 2 asks for (never an id), then delete the file with:  rm %s' "$1" "$2" "$2" "$2"
}
leftover() { find "$SB/ctmp" -mindepth 1 -maxdepth 1 -name 'sp-*' | wc -l | tr -cd '0-9'; }
gets() { grep -c '^GET ' "$SB/fake.log" | tr -cd '0-9'; }
notget() { grep -vc '^GET ' "$SB/fake.log" | tr -cd '0-9'; }
twice() { sort "$SB/fake.log" | uniq -d | wc -l | tr -cd '0-9'; }   # paths asked more than once
setmeta() {  # $1 = PHP statements on $u (ucrm.json, decoded): rewrites the sandbox's ucrm.json in place (its owner kept)
  php -r '$f = $argv[1]; $u = json_decode(file_get_contents($f), true); eval($argv[2]); file_put_contents($f, json_encode($u, JSON_UNESCAPED_SLASHES));' "$P/ucrm.json" "$1" \
    || { echo "setmeta failed"; exit 2; }
}
edit() {  # $1 = the file, then anchor/replacement pairs, each anchor exactly once (or, with ALL=1, at least once): asserted
  local f="$1"; shift
  python3 -I -c 'import sys, os
s = open(sys.argv[1]).read(); p = sys.argv[2:]; every = os.environ.get("ALL") == "1"
assert p and len(p) % 2 == 0, "pairs"
for a, b in zip(p[0::2], p[1::2]):
    n = s.count(a)
    assert (n >= 1 if every else n == 1), ("anchor", a[:70], n)
    s = s.replace(a, b)
    assert b == "" or b in s, ("replacement", b[:70])
open(sys.argv[1], "w").write(s)' "$f" "$@"
}
mkcopy() {  # $1 = id, $2 = which file (php|sh), then anchor/replacement pairs; sets W (the copy's wrapper) and R (its reader)
  # RAN is cleared here and set only by a run (run_wrap, trap_run): caught() and ran() never judge the last run's output
  local d="$SB/w-$1"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$READ" "$d/"; local f="$d/services-path-readings.$2" id="$1"; shift 2
  W="$d/services-path-readings.sh"; R="$d/services-path-readings.php"; RAN=""
  edit "$f" "$@" || { bad "$id: the copy could not be made"; OUT=""; RC=""; LOGF=""; LOGT=""; PRIVF=""; TRAPRC=""; TRAPLOG=""; TRAPOUT=""; return 1; }
}
# every form in which the reader reports an error it absorbed: a reading stopped on an error, or the reader stopped
CRASHRE=': STOPPED \(|NOT READ — [A-Za-z\\]+ at line|the reader STOPPED|PHP (Fatal|Parse) error'
caught() {  # $1 id, $2 yes|no, $3 what, $4 crash-ok when the copy is meant to stop on an error; a copy that did not
  # reach its last line proves nothing, and nor does one whose reading stopped on an error it was not meant to raise,
  # and nor does one that never ran (its copy not made): the output there is the previous run's
  if [ -z "${RAN:-}" ]; then bad "$1 not judged (the copy was not made, or never run: no output of its own)"
  elif ! ended; then bad "$1 not staged (the copy did not reach its last line)"
  elif [ "${4:-}" != crash-ok ] && grep -qE "$CRASHRE" <<< "$OUT"; then bad "$1 not staged (a reading stopped on an error)"
  elif [ "$2" = yes ]; then ok "$1 caught ($3)"; else bad "$1 NOT caught ($3)"; fi
}
ran() { [ -n "${RAN:-}" ] && return 0; bad "$1 not judged (the copy was not made, or never run: no output of its own)"; return 1; }   # caught()'s first test, for the copies judged by their own if
yn() { if grep -qF -- "$1" <<< "$OUT"; then echo yes; else echo no; fi; }   # the copy's output holds this line
ny() { if grep -qF -- "$1" <<< "$OUT"; then echo no; else echo yes; fi; }   # the copy's output lacks this line
nall() { local l; for l in "$@"; do grep -qF -- "$l" <<< "$OUT" || { echo yes; return; }; done; echo no; }   # lacks any of these
judged() {  # $1 id, $2 yes|no, $3 what: for the copies meant to stop before the reader's last line (a refusal, a stop);
  # a copy never run is still never judged
  if ! ran "$1"; then :; elif [ "$2" = yes ]; then ok "$1 caught ($3)"; else bad "$1 NOT caught ($3)"; fi
}
tjudge() { if ! ran "$1"; then :; elif grep -qF -- "$2" <<< "$TRAPLOG"; then bad "$1 NOT caught ($3)"; else ok "$1 caught ($3)"; fi; }   # the log of a trap_run lacks $2
standin() {  # a stand-in reader beside a copy of the wrapper: 10- and 9-digit runs on stdout and on stderr; sets W
  local d="$SB/w-standin"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$d/"; RAN=""
  printf '%s\n' '<?php' 'echo "out 0700000499 PLANT_STDOUT\nout9 700000491\n"; fwrite(STDERR, "err 0700000498\nerr9 700000492\n"); echo "== done: stand-in ==\n"; exit(0);' > "$d/services-path-readings.php"
  W="$d/services-path-readings.sh"
}
# S53 and X10: a stand-in reader beside a wrapper that makes a copy folder, says so, and sleeps; the wrapper is started in a
# session of its own and the whole session gets SIGINT (a Ctrl-C) once the log shows the copy exists.
trapin() {  # $1 = the wrapper to copy; $2, when given (round 8), a line the stand-in prints before TRAPMARK; sets W
  local d="$SB/w-trap" pre=""; rm -rf "$d"; mkdir -p "$d"; cp "$1" "$d/services-path-readings.sh"; RAN=""
  [ -n "${2:-}" ] && pre="echo base64_decode('$(printf '%s' "$2" | base64 -w0)') . \"\\n\"; "
  printf '%s\n' '<?php' "$pre"'$d = getenv("TMPDIR") . "/sp-book-trap00000001"; @mkdir($d, 0700); touch($d . "/book.sqlite3"); echo "TRAPMARK\n"; sleep(30); echo "== done: stand-in ==\n";' > "$d/services-path-readings.php"
  W="$d/services-path-readings.sh"
}
trap_run() {  # runs $W in a session of its own, as a terminal's foreground job has it (SIGINT and SIGPIPE at their
  # defaults: Python ignores SIGPIPE, and exec keeps that), signals it once its log shows TRAPMARK — TRAPSIG (INT by
  # default), to the whole session, or with TRAPWHO=main to the wrapper's own process alone — and again TRAPAGAIN
  # seconds later to the whole session when that is set; waits; sets TRAPLOG, TRAPRC and TRAPOUT (its terminal);
  # TRAPARGS, when set, is the wrapper's one argument (--after); TRAPMARKS, when set, is the text waited for instead of
  # TRAPMARK (S139 runs the real reader, which prints none); round 8: TRAPPRE puts a folder first on the wrapper's PATH,
  # TRAPWAIT is how many tenths of a second the mark is waited for (150 by default), TRAPDELAY seconds pass after it,
  # TRAPMARKX makes the mark a whole line (S144's == exit 0 ==, which Part U's held line also holds)
  rm -f "$SB/logs/"services-path-readings-*; : > "$SB/docker.log"
  PATH="${TRAPPRE:+$TRAPPRE:}$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_SP_TMP="$SB/ctmp" \
    python3 -I -c 'import os, signal, sys; signal.signal(signal.SIGINT, signal.SIG_DFL); signal.signal(signal.SIGPIPE, signal.SIG_DFL); os.setsid(); os.execvp(sys.argv[1], sys.argv[1:])' bash "$W" ${TRAPARGS:+"$TRAPARGS"} > "$SB/trap.out" 2>&1 < /dev/null & local sp=$!
  local n=0; until grep -qsF ${TRAPMARKX:+-x} -- "${TRAPMARKS:-TRAPMARK}" "$SB/logs/"services-path-readings-*.log || [ "$n" -ge "${TRAPWAIT:-150}" ]; do sleep 0.1; n=$((n + 1)); done
  [ -n "${TRAPDELAY:-}" ] && sleep "$TRAPDELAY"
  if [ "${TRAPWHO:-group}" = main ]; then kill -"${TRAPSIG:-INT}" "$sp" 2>/dev/null; else kill -"${TRAPSIG:-INT}" -- "-$sp" 2>/dev/null; fi
  if [ -n "${TRAPAGAIN:-}" ]; then sleep "$TRAPAGAIN"; kill -"${TRAPSIG:-INT}" -- "-$sp" 2>/dev/null; fi
  wait "$sp" 2>/dev/null; TRAPRC=$?; RAN=1
  TRAPLOG="$(cat "$SB/logs/"services-path-readings-*.log 2>/dev/null)"; TRAPOUT="$(cat "$SB/trap.out" 2>/dev/null)"
  noterec "$TRAPOUT" "$TRAPLOG"
}
# S75 and X13: a stand-in reader that says TRAPMARK, then 3 s later (unless it was stopped) writes this run's private
# folder of ids, as a reader the signal never reached would; run with the fake docker's dockerdetach switch.
detachin() {  # $1 = the wrapper to copy; sets W
  local d="$SB/w-detach"; rm -rf "$d"; mkdir -p "$d"; cp "$1" "$d/services-path-readings.sh"; RAN=""
  printf '%s\n' '<?php' 'echo "TRAPMARK\n"; sleep(3); $d = getenv("TMPDIR") . "/sp-private-" . $argv[5]; @mkdir($d, 0700); file_put_contents($d . "/ids.txt", "late\n"); sleep(3); echo "== done: stand-in ==\n";' > "$d/services-path-readings.php"
  W="$d/services-path-readings.sh"
}
# S86 and X18: a stand-in reader that says TRAPMARK, then 3 s later its last line, as a reader the signal never reached
termin() {  # $1 = the wrapper to copy; sets W
  local d="$SB/w-term"; rm -rf "$d"; mkdir -p "$d"; cp "$1" "$d/services-path-readings.sh"; RAN=""
  printf '%s\n' '<?php' 'echo "TRAPMARK\n"; sleep(3); echo "== done: stand-in ==\n";' > "$d/services-path-readings.php"
  W="$d/services-path-readings.sh"
}
# S91 and X24: the lock held by a process of the harness's own, until lockfree (flock -o: only that process holds it)
lockhold() { flock -o "$SB/logs/.services-path-readings.lock" sleep 30 & LKP=$!; local n=0; while flock -n "$SB/logs/.services-path-readings.lock" true 2>/dev/null && [ "$n" -lt 50 ]; do sleep 0.1; n=$((n + 1)); done; }
lockwait() { local n=0; until flock -n "$SB/logs/.services-path-readings.lock" true 2>/dev/null || [ "$n" -ge 100 ]; do sleep 0.1; n=$((n + 1)); done; }
lockfree() { pkill -P "$LKP" 2>/dev/null; kill "$LKP" 2>/dev/null; wait "$LKP" 2>/dev/null; LKP=""; }
# S92 and X25: a process shaped as another run's reader (its arguments "-- <plugin> <data dir> <days> <0|1> <12 hex>"),
# as the book's owner, until shapefree
shapehold() { setpriv --reuid=1000 --regid=1000 --clear-groups php -r 'sleep(30);' -- "$P" "$D" 14 0 abcdef012345 >/dev/null 2>&1 & SHP=$!; sleep 0.3; }
shapefree() { kill "$SHP" 2>/dev/null; wait "$SHP" 2>/dev/null; SHP=""; }
standin_left() {  # the detached stand-in of the last trap_run, found by its run's token: prints "alive" or "gone" as it is
  # now, then waits for it to end by itself (at most 10 s; then it is killed: the harness started it)
  local tok n=0 st=gone; tok="$(grep -E '^exec -i ' "$SB/docker.log" | tail -1 | awk '{print $NF}')"
  [[ "$tok" =~ ^[0-9a-f]{12}$ ]] || { echo "no-token"; return; }
  pgrep -f -- "$tok" >/dev/null 2>&1 && st=alive
  while pgrep -f -- "$tok" >/dev/null 2>&1 && [ "$n" -lt 100 ]; do sleep 0.1; n=$((n + 1)); done
  pkill -KILL -f -- "$tok" 2>/dev/null; echo "$st"
}
walplant() {  # frames left in the book's -wal, as a live plugin leaves them: a writer that never checkpoints, killed
  ( setpriv --reuid=1000 --regid=1000 --clear-groups php -r '$p = new PDO("sqlite:" . $argv[1]); $p->exec("PRAGMA wal_autocheckpoint = 0");
    $p->prepare("INSERT INTO wa_reply_templates (name, match_pattern, response_body) VALUES (?, ?, ?)")->execute(["PLANT_WALROW", "x", "y"]);
    posix_kill(getmypid(), 9);' "$D/plugin.sqlite3" >/dev/null 2>&1; true ) 2>/dev/null; return 0
}
walsum() { sha256sum "$D/plugin.sqlite3-wal" 2>/dev/null | cut -c1-16; }
mainsum() { sha256sum "$D/plugin.sqlite3" | cut -c1-16; }
instlib() { install -o 1000 -g 1000 -m 644 "${1:-$BUILDLIB}" "$P/lib/UcrmClientServices.php"; }   # "deployment": the rule installed
uninstlib() { rm -f "$P/lib/UcrmClientServices.php"; }
mode() { stat -c '%a' "$1" 2>/dev/null; }
gtry() { GOUT="$("$@" 2>&1)"; GRC=$?; }   # S0: a command and its exit
ctclean() { find "$SB/ctmp" -mindepth 1 -maxdepth 1 -name 'sp-*' -exec rm -rf {} +; }   # as root: what a scenario left on purpose
# ── round 4's helpers ──
pathwithout() {  # $1 = a command: $SB/pw-$1 holds a link to every command on this PATH but it (and never a docker); the
  # wrapper is run with PATH=$SB/bin:$SB/pw-$1 (run_wrap's PWO=$1)
  local d="$SB/pw-$1" p f n; rm -rf "$d"; mkdir -p "$d"
  local -a dirs; IFS=: read -r -a dirs <<< "$PATH"
  for p in "${dirs[@]}"; do
    [ -d "$p" ] || continue; case "$p" in "$SB"*) continue ;; esac
    for f in "$p"/*; do n="${f##*/}"; { [ "$n" = "$1" ] || [ "$n" = docker ]; } && continue; [ -x "$f" ] && [ ! -e "$d/$n" ] && ln -s "$f" "$d/$n"; done
  done
  [ -e "$d/$1" ] && { echo "pathwithout: $1 still there"; exit 2; }; return 0
}
rdalone() {  # the reader alone (RDR, else the reader), as the wrapper runs it in the container: uid 1000, the same
  # environment and php flags, these arguments; sets OUT (stdout and stderr) and RC, as run_wrap does; round 18: every
  # error level reported (error_reporting=-1), as the fake docker adds it to the wrapper's php line
  : > "$SB/fake.log"
  OUT="$(cd /tmp && setpriv --reuid=1000 --regid=1000 --clear-groups env -i PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin HOME=/tmp DN_DATA_DIR="$D" TMPDIR="$SB/ctmp" \
    php -d error_reporting=-1 -d display_errors=stderr -d log_errors=0 -d error_log= -d opcache.enable_cli=0 -- "$@" < "${RDR:-$READ}" 2>&1)"; RC=$?; RAN=1; LOGT=""; LOGF=""; PRIVF=""
  privrec
}
booksql() {  # SQL statements run on the sandbox's book as root, then checkpointed; its owner kept
  php -r '$p = new PDO("sqlite:" . $argv[1], null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
    foreach (array_slice($argv, 2) as $q) $p->exec($q); $p->exec("PRAGMA wal_checkpoint(TRUNCATE)"); $p = null;' "$D/plugin.sqlite3" "$@" \
    || { echo "booksql failed"; exit 2; }
  for x in -wal -shm; do [ -e "$D/plugin.sqlite3$x" ] && [ ! -s "$D/plugin.sqlite3$x" ] && rm -f "$D/plugin.sqlite3$x"; done
  chown -R 1000:1000 "$D"
}
bookkyc() {  # $1 = PHP statements on $k (the book's kyc_config row 0, decoded): written back, asserted one row
  php -r '$p = new PDO("sqlite:" . $argv[1], null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
    $k = json_decode((string)$p->query("SELECT data FROM kyc_config WHERE id = 0")->fetchColumn(), true); eval($argv[2]);
    $s = $p->prepare("UPDATE kyc_config SET data = ? WHERE id = 0"); $s->execute([json_encode($k)]); if ($s->rowCount() !== 1) exit(1);
    $p->exec("PRAGMA wal_checkpoint(TRUNCATE)"); $p = null;' "$D/plugin.sqlite3" "$1" || { echo "bookkyc failed"; exit 2; }
  for x in -wal -shm; do [ -e "$D/plugin.sqlite3$x" ] && [ ! -s "$D/plugin.sqlite3$x" ] && rm -f "$D/plugin.sqlite3$x"; done
  chown -R 1000:1000 "$D"
}
setcfg() {  # $1 = PHP statements on $k (the settings file, kyc_config.json, decoded): written back, its owner kept
  php -r '$f = $argv[1]; $k = json_decode(file_get_contents($f), true); eval($argv[2]); file_put_contents($f, json_encode($k, JSON_UNESCAPED_SLASHES));' "$D/kyc_config.json" "$1" \
    || { echo "setcfg failed"; exit 2; }
  chown 1000:1000 "$D/kyc_config.json"
}
libedit() {  # $1 = an installed lib file (lib/<name>), then anchor/replacement pairs (asserted by edit); the original kept
  # in $SB/libkeep until librestore
  mkdir -p "$SB/libkeep"; [ -e "$SB/libkeep/$1" ] || cp -p "$P/lib/$1" "$SB/libkeep/$1"; local f="$1"; shift
  edit "$P/lib/$f" "$@" || { bad "libedit $f: the edit could not be made"; return 1; }
}
librestore() { local f; for f in "$SB"/libkeep/*; do [ -e "$f" ] || continue; cp -p "$f" "$P/lib/${f##*/}"; rm -f "$f"; done; }
termignin() {  # $1 = the wrapper to copy; sets W: a stand-in reader that ignores TERM, says TRAPMARK, then sleeps 12 s
  local d="$SB/w-termign"; rm -rf "${d:?}"; mkdir -p "$d"; cp "$1" "$d/services-path-readings.sh"; RAN=""
  printf '%s\n' '<?php' 'pcntl_signal(SIGTERM, SIG_IGN); echo "TRAPMARK\n"; sleep(12); echo "== done: stand-in ==\n";' > "$d/services-path-readings.php"
  W="$d/services-path-readings.sh"
}
rdcase() {  # $1 = a case of S117 (and of its copies): the reader alone (RDR, else the reader), one argument wrong
  case "$1" in
    data)  rdalone "$P" "" 14 0 abcdef012345 ;;
    after) rdalone "$P" "$D" 14 2 abcdef012345 ;;
    token) rdalone "$P" "$D" 14 0 nothex ;;
    seven) rdalone "$P" "$D" 14 0 abcdef012345 extra ;;
    pc)    mv "$P/lib/PluginConfig.php" "$SB/pc.keep"; rdalone "$P" "$D" 14 0 abcdef012345; mv "$SB/pc.keep" "$P/lib/PluginConfig.php" ;;
    crm)   mv "$P/lib/CrmApiClient.php" "$SB/crm.keep"; rdalone "$P" "$D" 14 0 abcdef012345; mv "$SB/crm.keep" "$P/lib/CrmApiClient.php" ;;
  esac; ctclean
}
for f in ok bad check has hasnt scen scen_close build snap rowsdump run_wrap leaks privacy ended leftover gets notget twice setmeta edit \
         mkcopy caught ran yn ny standin trapin trap_run walplant walsum mainsum instlib uninstlib mode ctclean privrec detachin standin_left gtry termin lockhold lockwait lockfree shapehold shapefree \
         pathwithout rdalone booksql bookkyc setcfg libedit librestore termignin rdcase nall judged tjudge lastowner pfl pfl9 pfl10 pfl11 pfl12 \
         phpnotes noterec; do
  declare -F "$f" >/dev/null || { echo "harness: $f is not defined before the first scenario"; exit 2; }
done
TMPD=""

# The expected lines, counted by hand from build.php's comments.
N1PC="  PluginConfig — the worker (run_worker.php:31) and ai_tools: "
N1BK="  the book's kyc_config — the screens, the webhooks, the KYC cancel (S4), cron_maintenance (S5) and cron_sync: "
N1RM="  the book's kyc_config with PluginConfig under it — the reminders job (S3): "
WHO="  who each number is (DishNetTools::identifyCustomerByPhone): one client: 7 · several clients: 1 · no client: 1"
BLIST="  13 service row(s) read, to the list's end; by code: 1: 6 · 2: 2 · 3: 1 · 4: 1 · 5: 1 · 6: 1 · 7: 1"
ADDED="  added to the sample from the full list: 1: 3 · 4: 1 (by code: at most 3 a code it shows, and the first client asked by a code it leaves out)"
N3READ="  11 of 11 client(s) read; read: 11"
N3CLEAN="  CLEAN — every sampled client read under the rule, and the control holds"
N4CLEAN="  CLEAN — no code missing, no cut page, a control at each code that exists"
N4EXIST="  codes that exist (b, the codes asked one by one, or c): 1, 2, 3, 4, 5, 6, 7; a control (a sampled client whose (a) holds that code) at: 1, 2, 3, 4, 5, 6, 7"
DWORDS="  (d) status[]=1 against statuses[]=1: ignored: 6 · not telling (no row at another code): 5"
N7="  12 client(s) read, to the list's end; isLead true: 1; isLead absent: 1; clients with a live service (the full services list): 7"
Q32="  Q3 (decided 31 Dec: (2) only if this counts 0 with its control holding; otherwise (1)): (2)"
Q31="  Q3 (decided 31 Dec: (2) only if this counts 0 with its control holding; otherwise (1)): (1)"
WHONOID="  who each number is (DishNetTools::identifyCustomerByPhone): one client: 6 · several clients: 1 · no client: 1 · one client, no id: 1"
WHO9="  who each number is (DishNetTools::identifyCustomerByPhone): one client: 8 · several clients: 1 · no client: 1 · too short to look up: 1"
N4NOTE=' ("honoured", "ignored", "differs" and "not telling" are for the reminders and decide nothing, root docs/83 §5)'   # round 7
# round 17: the probe form's control when every request by code answers a JSON object (probeobj: S125, R259)
N4CTLOBJ="  the probe form's control, at each code 0-9 the full list shows: not shown at 1 (an answer that is not a list of records), 2 (an answer that is not a list of records), 3 (an answer that is not a list of records), 4 (an answer that is not a list of records), 5 (an answer that is not a list of records), 6 (an answer that is not a list of records), 7 (an answer that is not a list of records)"
N4SAMPLENR="  N-SP4: PARTIAL — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 1${N4NOTE} — PARTIAL (the sample not read)"
REQ='  uCRM: 177 GET, 5 answered from memory, 11 failed (no connection or an HTTP error) (of them, HTTP 405 on clients/{id}/services, as N-SP2 expects: 11), 0 not asked (this run'"'"'s limits), 0 request(s) refused by this reader (must be 0) · the store: 0 call(s) refused by this reader (must be 0)'
# round 9 (R1): the Part U lines name each step root docs/83 §7.4 step 4 needs (round 8's kept: R197 puts it back)
PARTU0="  Part U: not decided by this run, and it stays off — after deployment, root docs/83 §7.4 step 4 needs, each once you are told, this script with --after, the revised Part U check (the 31 Dec one does not count), a day of the worker's log and a look at Customer 360; this run switches nothing"
PARTU08="  Part U: not decided by this run, and it stays off — after deployment, root docs/83 §7.3 needs this script with --after and the revised Part U check (the 31 Dec one does not count); this run switches nothing"
PARTUP="  Part U, this script's part (root docs/83 §7.3: every reading made, N-SP4 CLEAN, N-SP3 --after differing on none): "
PARTUE=" — this run switches nothing, and Part U stays off"   # round 7: after NOT held (the reasons)
# round 7: the reader's held, which the log's == exit N == line below it decides (root docs/83 §7.3); round 12's words
# (round 8's to round 11's kept: R198, R212, R223 and R227 put them back)
PARTUH="held, if the log's == exit N == line below reads == exit 0 == — this run switches nothing, and Part U stays off: root docs/83 §7.4 step 4 also needs, each once you are told, the revised Part U check (the 31 Dec one does not count), a day of the worker's log and a look at Customer 360 for a client you know holds an Active service; send each log, say only whether Customer 360 showed that service, and whether its status word is the one uCRM shows for it (never a name, a phone number or an id), and switch nothing until you are told that all of it holds against root docs/83 §7.3 — then switching Part U on is yours, Part U alone: Part E and Part V stay off until you are told otherwise"
PARTUH11="held, if the log's == exit N == line below reads == exit 0 == — this run switches nothing, and Part U stays off: root docs/83 §7.4 step 4 also needs, each once you are told, the revised Part U check (the 31 Dec one does not count), a day of the worker's log and a look at Customer 360 for a client you know holds a service; send each log, say only whether Customer 360 showed that service with the status word uCRM shows for it (never a name, a phone number or an id), and switch nothing until you are told that all of it holds against root docs/83 §7.3 — then switching Part U on is yours, Part U alone: Part E and Part V stay off until you are told otherwise"   # round 11's (R227)
PARTUH10="held, if the log's == exit N == line below reads == exit 0 == — this run switches nothing, and Part U stays off: root docs/83 §7.4 step 4 also needs, each once you are told, the revised Part U check (the 31 Dec one does not count), a day of the worker's log and a look at Customer 360; send each log and say what Customer 360 showed, and switch nothing until you are told that all of it holds against root docs/83 §7.3 — then switching Part U on is yours, Part U alone: Part E and Part V stay off until you are told otherwise"   # round 10's (R223)
PARTUH9="held, if the log's == exit N == line below reads == exit 0 == — this run switches nothing, and Part U stays off: root docs/83 §7.4 step 4 also needs, each once you are told, the revised Part U check (the 31 Dec one does not count), a day of the worker's log and a look at Customer 360; send each log, and switch nothing until you are told that all of it holds against root docs/83 §7.3 — the switch is then yours"   # round 9's (R212)
PARTUH8="held, if the log's == exit N == line below reads == exit 0 == — this run switches nothing, and Part U stays off: it also needs the revised Part U check, run after deployment once you are told it is ready (the 31 Dec one does not count); send both logs, and switch nothing until both are read against root docs/83 §7.3 — the switch is then yours (root docs/83 §7.4 step 4)"
PUANY="== Part U, this script's part: NOT held"   # the wrapper's line, in either form
# round 8 (R4): the wrapper's NOT held, after an exit other than 0 and after an incomplete log
PUX3="== Part U, this script's part: NOT held — this run ends with exit 3 (the lines above say why), and root docs/83 §7.3 needs exit 0: Part U stays off, whatever the block above says — send the log, and run this with --after again only when told =="
PUX255="== Part U, this script's part: NOT held — this run ends with exit 255 (the lines above say why), and root docs/83 §7.3 needs exit 0: Part U stays off, whatever the block above says — send the log, and run this with --after again only when told =="
PUXI="== Part U, this script's part: NOT held — the log may be incomplete, and root docs/83 §7.3 needs exit 0: Part U stays off, whatever the block above says — send the log, and run this with --after again only when told =="
PUXI8="== Part U, this script's part: NOT held — the log is incomplete, and root docs/83 §7.3 needs exit 0: Part U stays off, whatever the block above says — send the log, and run this with --after again only when told =="   # round 8's (X90)
NCASK="== NOT CLEAN: whether N-SP6 wrote a private file could not be checked in the container: none was kept here — send the log =="
INTL="== interrupted: the readings were stopped by a signal (exit 130, INT) — the log above is incomplete; the last line says what was cleaned up — send the log =="
S129DIFF="  --after: this script's copy and the installed UcrmClientServices::read, on ok(), why() and (when both read) rows(): 0 agree; DIFFER on 11: copy \"read\", installed \"threw RuntimeException\": 11"
# round 7: N-SP6's instruction names the words it counts, in that order (root docs/83 §7.1, N-SP6); round 9 (R3): the
# private file named below the == done: … == line, the ids line saying so; nothing to check by hand when none is counted
N6HT=' — check each %s client by hand in uCRM, from the private file named below the == done: … == line (root docs/83 §7.4; Q2'\''s check)'
N6HT8T=' — check each %s client by hand in uCRM, from the private file (root docs/83 §7.4; Q2'\''s check)'   # round 8's (R204)
N6HT8="$(printf "$N6HT8T" '"still live" or "not ended"')"   # round 8's, with S1's words (R204)
N6IDS="  the application and uCRM client ids: 6 line(s) written to this run's private file (never printed: the wrapper copies it beside the log and names it below the == done: … == line, or says there that it could not)"
N6IDS8="  the application and uCRM client ids: 6 line(s) written to this run's private file (the wrapper copies it beside the log; never printed)"   # round 8's (R203)
N6NONE=" — nothing to check by hand"
N6HSL="$(printf "$N6HT" '"still live"')"; N6HUR="$(printf "$N6HT" '"unread"')"; N6HNR="$(printf "$N6HT" '"not reached"')"
N6HURNR="$(printf "$N6HT" '"unread" or "not reached"')"   # round 8
# round 10 (R1): "not ended" is the second of the four words, wherever this run counts it
N6HNE="$(printf "$N6HT" '"not ended"')"; N6HSLNE="$(printf "$N6HT" '"still live" or "not ended"')"
N6HSLNENR="$(printf "$N6HT" '"still live", "not ended" or "not reached"')"
N6HALL="$(printf "$N6HT" '"still live", "not ended", "unread" or "not reached"')"
# round 11 (R5): when N-SP4 did not read CLEAN, "none live" is a word to check, third in the order, and the line says
# why after its check (before any PARTIAL); with N-SP4 CLEAN nothing changes (S1, S65)
N6NLS=' — "none live" is checked too: N-SP4 did not read CLEAN, and N-SP6 reads the same filtered answer'
N6HNL="$(printf "$N6HT" '"none live"')"; N6HSLNENL="$(printf "$N6HT" '"still live", "not ended" or "none live"')"
N6HSLNENLUR="$(printf "$N6HT" '"still live", "not ended", "none live" or "unread"')"
N6HALLNL="$(printf "$N6HT" '"still live", "not ended", "none live", "unread" or "not reached"')"
N6HNWT=' — check each %s client by hand in uCRM: the private file could not be written, so run the readings again for their ids (root docs/83 §7.4; Q2'\''s check)'
N6HANDNW="$(printf "$N6HNWT" '"still live" or "not ended"')"
# round 12 (S157, R226): the private file not written under an N-SP4 that is not CLEAN, "none live" to check too
N6HNWNL="$(printf "$N6HNWT" '"still live", "not ended" or "none live"')"
# round 8 (R8): said before deployment wherever a private file may have been written and none is kept here; round
# 10's words (R4; round 8's and round 9's kept: X89 and X97 put them back)
N6NK="== N-SP6's ids, if it wrote any, were not kept here. If the N-SP6 line under \"== for the owner ==\" says to check clients \"from the private file\", there is no file to open: send this log, then run the readings again, without --after, to get the ids (root docs/83 §7.4 step 2). If it asks for no check, the ids are not needed =="
N6NK9="== N-SP6's ids, if it wrote any, were not kept here. If the N-SP6 line under \"== for the owner ==\" says to check clients \"from the private file\", there is no file to open: send this log, then run the readings again, without --after, to get the ids (root docs/83 §7.4 step 2). If it asks for no check, nothing more is needed for N-SP6 =="   # round 9's (X97)
N6NK8="== N-SP6's ids were not kept here: if the N-SP6 line under \"== for the owner ==\" asks you to check clients from the private file, there is no file to open — send this log, then run the readings again, without --after, to get the ids (root docs/83 §7.4 step 2) =="
CLEANL="  the container's copy of the ids (its private folder): removed — the file named above is now the only copy"
N2OLD=" — uCRM's old per-client path, as on 31 Dec; the fix does not use it"
# round 8 (R2): Q3's line says what its own answer means, then the other's; with --after, a note that the run before
# deployment settles Q3
Q3M2=". (2) means: a uCRM lead whose services cannot be read keeps the sign-up posture; (1) would mean: service mode for every read that fails. Nothing for you to do"
Q3M1=". (1) means: service mode for every read that fails; (2) would mean: a uCRM lead whose services cannot be read keeps the sign-up posture. Nothing for you to do"
Q3AFT=" (the run before deployment settles Q3, root docs/83 §7.4 step 3: this line is for comparison)"
# round 9 (R2): with --after, N-SP7's owner line too, the main line and the early returns
Q3C=" (for comparison: the run before deployment settles Q3)"
N7OWN="  N-SP7: made — 0 uCRM lead(s) holding a live service; control holds; 1 lead(s), 7 client(s) with a live service, 1 with isLead absent — Q3: (2)"
# round 8 (R5, R6, R7): the log's writing; the cleaning's words; the NOTE after a signal; the book's copy — round 9's
# words (R6, R7): the log's writing "ended with an error", the log "may be incomplete", the stop's "or had not started",
# each folder "in its /tmp" (round 8's kept: X91, X92 and X93 put them back)
WCL1="== interrupted: the log's writing ended with an error (exit 1) — the log above may be incomplete; the last line says what was cleaned up — send the log =="
WCLINT="== interrupted: the log's writing ended with an error (exit 130, INT) — the log above may be incomplete; the last line says what was cleaned up — send the log =="
WTERM="== interrupted: the log's writing ended with an error — the log may be incomplete =="
AFTW1="== after the log's writing ended with an error: this run's reader in the container: not running (it had ended, or had not started) · copy of the book in its /tmp: none there · private folder of ids in its /tmp: none there =="
AFTS0="== after a signal: this run's reader in the container: not running (it had ended, or had not started) · copy of the book in its /tmp: none there · private folder of ids in its /tmp: none there =="
WCL18="== interrupted: the log's writing stopped before its end (exit 1) — the log above is incomplete; the last line says what was cleaned up — send the log =="
NOTETERM="  NOTE: a signal (TERM) reached this script while the readings ran: it was taken once they had ended, so the log above is whole and its == exit N == line stands"
BOOKNOTE="  NOTE: this run's reader left its copy of the book in the container's /tmp: removed now"
CTLH="  the control (at least one lead, at least one client with a live service): holds"
CTLN="  the control (at least one lead, at least one client with a live service): does not hold"
PRIVWANT="$(printf 'still live\tapplication 4101\tclient 6001\tcancelled 2026-12\tend_service\nnone live\tapplication 4102\tclient 6003\tcancelled 2026-12\tsuspend_only\nstill live\tapplication 4103\tclient 6004\tcancelled 2026-11\tend_service\nnone live\tapplication 4107\tclient 6099\tcancelled 2026-11\tend_service\nnot ended\tapplication 4108\tclient 6006\tcancelled 2026-10\tsuspend_only\nnone live\tapplication 4109\tclient 6005\tcancelled no date\tend_service')"

# ── S0: the guard ────────────────────────────────────────────────────────────────────────────────────────────────────
scen S0 "the guard: each refusal, with this sandbox passing as the control" 24
GS=yes-this-is-not-the-server; mkdir -p "$SB/gt/d1" "$SB/gt/d2" "$SB/gt/d3" "$SB/gt/d4" "$SB/gt/d5" "$SB/gt/ov"
gtry env -u SPR_SANDBOX bash -c '. "$1/guard.sh"; echo PASSED' _ "$HERE"
check "$GRC" 2 "S0: no opt-in: refused"
has "$GOUT" "set SPR_SANDBOX=yes-this-is-not-the-server" "S0: no opt-in: the reason"
gtry env SPR_SANDBOX="$GS" bash -c '. "$1/guard.sh"; echo PASSED' _ "$HERE"
check "$GRC:$GOUT" "0:PASSED" "S0: the control: this sandbox passes"
printf '#!/bin/sh\nexit 0\n' > "$SB/gt/d1/docker"; chmod 755 "$SB/gt/d1/docker"
gtry env PATH="$SB/gt/d1:$PATH" SPR_SANDBOX="$GS" bash -c '. "$1/guard.sh"; echo PASSED' _ "$HERE"
check "$GRC" 2 "S0: a docker whose info answers: refused"
has "$GOUT" "a real docker answers here" "S0: the reason"
printf '#!/bin/sh\ncase "$1" in ps) echo other; echo ucrm; exit 0 ;; esac\necho "Cannot connect to the Docker daemon at unix:///var/run/docker.sock. Is the docker daemon running?" >&2; exit 1\n' > "$SB/gt/d2/docker"; chmod 755 "$SB/gt/d2/docker"
gtry env PATH="$SB/gt/d2:$PATH" SPR_SANDBOX="$GS" bash -c '. "$1/guard.sh"; echo PASSED' _ "$HERE"
check "$GRC" 2 "S0: a container named ucrm listed (info failing for want of a daemon): refused"
has "$GOUT" "a container named ucrm is listed here" "S0: the reason"
# a probe that fails for any reason but no daemon to reach is refused (F14): timeout's 124, and a refused permission
printf '#!/bin/sh\nexit 124\n' > "$SB/gt/d3/docker"; chmod 755 "$SB/gt/d3/docker"
gtry env PATH="$SB/gt/d3:$PATH" SPR_SANDBOX="$GS" bash -c '. "$1/guard.sh"; echo PASSED' _ "$HERE"
check "$GRC" 2 "S0: a docker whose probe ends 124 (as timeout's own end): refused"
has "$GOUT" "did not answer in time or could not run" "S0: the reason"
printf '#!/bin/sh\necho "permission denied while trying to connect to the Docker daemon socket at unix:///var/run/docker.sock" >&2; exit 1\n' > "$SB/gt/d4/docker"; chmod 755 "$SB/gt/d4/docker"
gtry env PATH="$SB/gt/d4:$PATH" SPR_SANDBOX="$GS" bash -c '. "$1/guard.sh"; echo PASSED' _ "$HERE"
check "$GRC" 2 "S0: a docker refused permission (a daemon may be there): refused"
has "$GOUT" "failed for a reason other than no daemon to reach" "S0: the reason"
# a docker binary, and no timeout to probe it with: refused (a PATH of nothing but that docker; bash named by its path)
printf '#!/bin/sh\necho "Cannot connect to the Docker daemon at unix:///var/run/docker.sock." >&2; exit 1\n' > "$SB/gt/d5/docker"; chmod 755 "$SB/gt/d5/docker"
gtry env PATH="$SB/gt/d5" SPR_SANDBOX="$GS" "$(command -v bash)" -c '. "$1/guard.sh"; echo PASSED' _ "$HERE"
check "$GRC" 2 "S0: a docker and no timeout: refused"
has "$GOUT" "and timeout is not" "S0: the reason"
# two weakened copies of the guard (F14), each run where the real one refuses: the probe failing open on any failure,
# and the mark the server does not have
mkdir -p "$SB/gt/g1" "$SB/gt/g2"; cp "$HERE/guard.sh" "$SB/gt/g1/"; cp "$HERE/guard.sh" "$SB/gt/g2/"
edit "$SB/gt/g1/guard.sh" '  spr_err="$(timeout -k 5 20 "$spr_real_docker" info 2>&1 >/dev/null)"; spr_rc=$?
  [ "$spr_rc" = 0 ] && spr_guard_fail "a real docker answers here ($spr_real_docker info)"
  case "$spr_rc" in 124|125|126|127|137) spr_guard_fail "a docker here did not answer in time or could not run ($spr_real_docker info: exit $spr_rc)" ;; esac
  case "$spr_err" in
    *"Cannot connect to the Docker daemon"*|*"failed to connect to the docker API"*"connect: no such file or directory"*|*"failed to connect to the docker API"*"connect: connection refused"*) ;;
    *) spr_guard_fail "a docker here failed for a reason other than no daemon to reach ($spr_real_docker info: exit $spr_rc)" ;;
  esac
' '  timeout -k 5 20 "$spr_real_docker" info >/dev/null 2>&1 && spr_guard_fail "a real docker answers here ($spr_real_docker info)"
' || bad "S0: G1 could not be made"
gtry env PATH="$SB/gt/d3:$PATH" SPR_SANDBOX="$GS" bash -c '. "$1/guard.sh"; echo PASSED' _ "$SB/gt/g1"; G1A="$GRC"
gtry env PATH="$SB/gt/d4:$PATH" SPR_SANDBOX="$GS" bash -c '. "$1/guard.sh"; echo PASSED' _ "$SB/gt/g1"
check "$G1A:$GRC:$GOUT" "0:0:PASSED" "S0: G1 caught — the guard probing as before (any failure passes) lets 124 and a refused permission through"
edit "$SB/gt/g2/guard.sh" 'for spr_mark in /opt/dishnet /etc/easypanel/traefik/config; do' 'for spr_mark in /opt/dishnet/.deployed-commit /etc/easypanel/traefik/config; do' || bad "S0: G2 could not be made"
gtry unshare -m bash -c 'mount -t tmpfs tmpfs /opt && mkdir -p /opt/dishnet/.git && SPR_SANDBOX="$2" bash -c ". \"\$1/guard.sh\"; echo PASSED" _ "$1"' _ "$SB/gt/g2" "$GS"
check "$GRC:$GOUT" "0:PASSED" "S0: G2 caught — the old mark (.deployed-commit) lets the server's checkout through"
# the server's marks, each in a mount namespace of this test's own (the host's /opt and /etc are never touched)
# /opt/dishnet itself is the mark (F14): on the server it is a git checkout, and .deployed-commit is never written there
gtry unshare -m bash -c 'mount -t tmpfs tmpfs /opt && mkdir -p /opt/dishnet/.git && SPR_SANDBOX="$2" bash -c ". \"\$1/guard.sh\"; echo PASSED" _ "$1"' _ "$HERE" "$GS"
check "$GRC" 2 "S0: /opt/dishnet (a checkout, no .deployed-commit in it): refused"
has "$GOUT" "/opt/dishnet exists" "S0: the reason"
gtry unshare -m bash -c 'mount -t tmpfs tmpfs /opt && SPR_SANDBOX="$2" bash -c ". \"\$1/guard.sh\"; echo PASSED" _ "$1"' _ "$HERE" "$GS"
check "$GRC:$GOUT" "0:PASSED" "S0: the control: the same namespace without the mark passes"
gtry unshare -m bash -c 'mount -t tmpfs tmpfs "$3" && mkdir -p "$3/u/easypanel/traefik/config" "$3/w" && mount -t overlay overlay -o "lowerdir=/etc,upperdir=$3/u,workdir=$3/w" /etc && SPR_SANDBOX="$2" bash -c ". \"\$1/guard.sh\"; echo PASSED" _ "$1"' _ "$HERE" "$GS" "$SB/gt/ov"
check "$GRC" 2 "S0: /etc/easypanel/traefik/config: refused"
has "$GOUT" "/etc/easypanel/traefik/config exists" "S0: the reason"
gtry unshare -m bash -c 'mount -t tmpfs tmpfs "$3" && mkdir -p "$3/u" "$3/w" && mount -t overlay overlay -o "lowerdir=/etc,upperdir=$3/u,workdir=$3/w" /etc && SPR_SANDBOX="$2" bash -c ". \"\$1/guard.sh\"; echo PASSED" _ "$1"' _ "$HERE" "$GS" "$SB/gt/ov"
check "$GRC:$GOUT" "0:PASSED" "S0: the control: the same overlay without the mark passes"
# the fake uCRM's proof: a decoy on another port, then a dead process on the real port
printf '%s\n' '<?php echo "decoy";' > "$SB/gt/decoy.php"; DPORT=$((PORT + 1))
php -S "127.0.0.1:$DPORT" "$SB/gt/decoy.php" >/dev/null 2>&1 & DPID=$!
for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$DPORT/" && break; sleep 0.1; done
if spr_fake_is_ours "$DPORT" "$DPID" "$NONCE"; then bad "S0: a decoy server (alive, answering) is not taken for the fake"; else ok "S0: a decoy server (alive, answering) is not taken for the fake"; fi
if spr_fake_is_ours "$PORT" "$LPID" "$NONCE"; then ok "S0: the control: this run's fake is recognised"; else bad "S0: the control: this run's fake is recognised"; fi
kill "$DPID" 2>/dev/null; wait "$DPID" 2>/dev/null
if spr_fake_is_ours "$PORT" "$DPID" "$NONCE"; then bad "S0: a dead process is never the fake, even with the port answering the nonce"; else ok "S0: a dead process is never the fake, even with the port answering the nonce"; fi
DPID=""

# ── S1 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S1 "the default run" 87
walplant; WAL0="$(walsum)"; MAIN0="$(mainsum)"
check "$([ -s "$D/plugin.sqlite3-wal" ] && echo frames || echo empty)" frames "S1: the book has frames in its -wal, as a live book does"
BEFORE="$(snap)"; ROWS0="$(rowsdump)"
run_wrap "$WRAP"
check "$RC" 0 "S1: exit 0"
has "$OUT" "  installed commit 3dceff8 · the reader " "S1: the header"
has "$OUT" "  the installed plugin's classes this reader calls: all present" "S1: the installed classes"
has "$OUT" "  the installed lib/UcrmClientServices.php (F-109-S1): absent (before deployment, as expected)" "S1: before deployment"
has "$OUT" "  the tenant profile: uganda" "S1: the tenant"
has "$OUT" "(14 days), the most recent 100" "S1: the period and the sample's size, by default"
has "$OUT" "  limits: 20 minutes, 3000 uCRM GETs, 3 requests in a row with no connection; full lists 20 pages of 500; N-SP6 500 applications" "S1: the limits, with numbers"
has "$OUT" "  uCRM: configured — asked by GET only, on these readings' paths" "S1: uCRM"
has "$OUT" "  the book's copy: made and read, integrity ok" "S1: the copy"
has "$OUT" "  the book's kyc_config (the screens, the webhooks, the KYC cancel, cron_maintenance and cron_sync read it): read" "S1: the book's settings"
has "$OUT" "${N1PC}ucrm.json (the plugin's app key)" "S1: N-SP1, PluginConfig"
has "$OUT" "${N1BK}ucrm.json (the plugin's app key)" "S1: N-SP1, the book"
has "$OUT" "${N1RM}ucrm.json (the plugin's app key)" "S1: N-SP1, the book over PluginConfig (the reminders job)"
has "$OUT" "  Part U (customer_standing_enabled): off — its controls: an in-memory \"1\" reads on, \"0\" reads off" "S1: N-SP5 Part U"
has "$OUT" "  Part E (existing_customer_enabled): off — its controls: an in-memory \"1\" reads on, \"0\" reads off" "S1: N-SP5 Part E"
has "$OUT" "  Part V (winback_ended_enabled): off — its controls: an in-memory \"1\" reads on, \"0\" reads off" "S1: N-SP5 Part V"
has "$OUT" "  the shadow (ai_shadow_compare): off — its controls: an in-memory \"1\" reads on, \"0\" reads off" "S1: N-SP5 the shadow"
has "$OUT" "  install authorisation (install_auth_enabled): off — its controls: an in-memory \"1\" reads on, \"0\" reads off" "S1: N-SP5 install authorisation"
has "$OUT" "  the reminders job (win-back) runs on this install: yes" "S1: N-SP5 the reminders job on Uganda"
has "$OUT" "  S6's lines (WaAutoReplyService::getCrm): this reader's copy matches the installed file, byte for byte, at :696-700" "S1: S6's copy found"
has "$OUT" "  its controls: both keys set builds a client — yes; none set — no; a number as the URL (strict types: trim() throws, the catch swallows it) — no" "S1: S6's controls"
has "$OUT" "  the book's kyc_config: crm_base_url absent · ucrm_base_url absent · crm_api_key absent · ucrm_api_key absent" "S1: S6's four keys"
has "$OUT" "  S6's client built: no — S6 is not reached: getCrm() gives none" "S1: S6's client"
has "$OUT" "  ai_tools_token (PluginConfig): absent" "S1: ai_tools_token"
has "$OUT" "  10 chat(s) with a message from the customer" "S1: the chats (before the period and OUT only left out)"
hasnt "$OUT" "  set apart, as N-SU6 sets them apart" "S1: nothing set apart here"
has "$OUT" "  NOTE: the book has no assistant-off list (wa_no_ai): no number is set apart for it" "S1: no assistant-off list, said"
has "$OUT" "  NOTE: the book has no staff table (retailers): no number is set apart as a staff member's" "S1: no staff table, said"
has "$OUT" "  9 number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); 9 read (the most recent 100 at most)" "S1: the numbers (one number on two lines once)"
has "$OUT" "  the client index: 11 row(s)" "S1: the index"
has "$OUT" "$WHO" "S1: who each number is"
has "$OUT" "  7 distinct client(s) from the chats" "S1: the chats' clients"
has "$OUT" "$BLIST" "S1: (b) the full list"
has "$OUT" "  asked by code, none exists at: 0, 8, 9" "S1: (b) the codes asked one by one"
has "$OUT" "$ADDED" "S1: the sample's second part"
has "$OUT" "  11 of 11 client(s) asked; by the kind of answer: HTTP 405: 11" "S1: N-SP2"
has "$OUT" "  every one HTTP 405, as on 31 Dec: this path reads no client's services here" "S1: N-SP2 said plainly"
has "$OUT" "$N3READ" "S1: N-SP3 read"
has "$OUT" "  the control, a client whose answer holds a service: 10 client(s)" "S1: N-SP3's control"
has "$OUT" "$N3CLEAN" "S1: N-SP3 CLEAN"
has "$OUT" "  missing, by code (clients whose (a) lacks a row (b) or (c) holds): none" "S1: N-SP4 missing"
has "$OUT" "  cut (clients whose (b) holds more rows than their (a)): 0" "S1: N-SP4 cut"
has "$OUT" "$N4EXIST" "S1: N-SP4 codes and controls"
has "$OUT" "$DWORDS" "S1: N-SP4 (d)"
has "$OUT" "$N4CLEAN" "S1: N-SP4 CLEAN"
has "$OUT" "$N7" "S1: N-SP7 its lists"
has "$OUT" "  uCRM leads holding a live service: 0" "S1: N-SP7's count"
has "$OUT" "$Q32" "S1: N-SP7 Q3"
has "$OUT" "  the copy: integrity ok; kyc_applications holds 10 application(s) of any status (the control)" "S1: N-SP6's control"
has "$OUT" "$(printf '  6 cancellation(s) with End service or Suspend only and a uCRM client; by month of deleted_at, the most recent first:\n    2026-12: still live: 1 · none live: 1\n    2026-11: still live: 1 · none live: 1\n    2026-10: not ended: 1\n    no date: none live: 1\n  in all: still live: 2 · not ended: 1 · none live: 3')" "S1: N-SP6 by month (a code-3 client live; a code-6 client not ended; no client, an action not counted, a string id counted)"
check "$(grep -cxF -- "$N6IDS" <<< "$OUT")" 1 "S1: N-SP6's ids, to the private file, which the wrapper names below the == done: … == line"
has "$OUT" "  N-SP6's private file (the application and uCRM client ids, 6 line(s)): $SB/logs/services-path-readings-" "S1: the private file named, with its line count"
check "$(grep -cxF -- "$(pfl 6 "$PRIVF")" <<< "$OUT")" 1 "S1: the private file's line: not the log, how to open it and how to delete it, the path each time"
check "$(grep -cxF -- "$CLEANL" <<< "$OUT")" 1 "S1: the container's copy of the ids removed, shown: the file named above is the only copy"
hasnt "$OUT" "$N6NK" "S1: the private file kept: no \"not kept here\" line"
check "$(cat "$PRIVF" 2>/dev/null)" "$PRIVWANT" "S1: the private file holds exactly the six ids' lines"
check "$(mode "$PRIVF")" 600 "S1: the private file mode 600"
has "$OUT" "$REQ" "S1: the requests (each path asked once, from memory after)"
has "$OUT" "  N-SP3: CLEAN — read: 11; control 10 client(s) holding a service" "S1: N-SP3 for the owner"
has "$OUT" "  N-SP4: CLEAN — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE}" "S1: N-SP4 for the owner"
has "$OUT" "  N-SP1: PluginConfig (the worker, ai_tools) — ucrm.json (the plugin's app key); the book's kyc_config (the screens, the webhooks, S4, S5, cron_sync) — ucrm.json (the plugin's app key); the book's over PluginConfig (the reminders job, S3) — ucrm.json (the plugin's app key)" "S1: N-SP1 for the owner"
check "$(grep -cxF -- "$N7OWN" <<< "$OUT")" 1 "S1: N-SP7 for the owner, exactly: no --after, no comparison note"
hasnt "$OUT" "$Q3C" "S1: no --after: no owner line \"for comparison\""
check "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HSLNE}" <<< "$OUT")" 1 "S1: N-SP6 for the owner: \"still live\" or \"not ended\" named, the two it counts"
check "$(grep -cxF -- "  N-SP2: HTTP 405: 11${N2OLD}" <<< "$OUT")" 1 "S1: N-SP2 for the owner: uCRM's old per-client path, which the fix does not use"
check "$(grep -cxF -- "${Q32}${Q3M2}" <<< "$OUT")" 1 "S1: Q3's line says what its (2) means, then what (1) would mean, exactly"
hasnt "$OUT" "$Q3AFT" "S1: no --after: Q3's line without the note that the run before deployment settles Q3"
has "$OUT" "$CTLH" "S1: N-SP7's control, said: holds"
has "$OUT" "  the sample: 9 of 9 number(s) read, 7 client(s) from the chats; with 4 from the full list, 11 client(s) in all" "S1: the sample for the owner, with the clients from the full list"
check "$(lastowner)" "$PARTU0" "S1: Part U not decided by this run, the owner block's last line"
has "$OUT" "== done: every reading made — send the log ==" "S1: the last line"
has "$OUT" "== exit 0 ==" "S1: the exit in the log"
check "$(gets)" 177 "S1: 177 GETs (round 16: one control at each of the 7 codes the full list shows)"
check "$(notget)" 0 "S1: uCRM asked by GET only"
check "$(twice)" 0 "S1: no path asked twice"
check "$(grep -cE '^exec -i -u 1000:1000 .* php .*-- ' "$SB/docker.log")" 1 "S1: the reader run once, as uid 1000"
check "$(snap)" "$BEFORE" "S1: the plugin's files unchanged"
check "$(rowsdump)" "$ROWS0" "S1: the book's rows unchanged"
check "$(mainsum)" "$MAIN0" "S1: the book file unchanged"
check "$(walsum)" "$WAL0" "S1: the -wal unchanged"
check "$(leftover)" 0 "S1: no folder left in the container's /tmp"
check "$(mode "$LOGF")" 600 "S1: the log mode 600"
check "$(mode "$SB/logs")" 700 "S1: the log folder mode 700"
check "${OUT:0:${#LOGT}}" "$LOGT" "S1: the log is what the terminal showed"
privacy "$OUT" "S1"
privacy "$LOGT" "S1 (the log)"
build

scen S2 "--days 1" 6
run_wrap "$WRAP" --days 1
check "$RC" 0 "S2: exit 0"
has "$OUT" "(1 day), the most recent 100" "S2: the period"
has "$OUT" "  8 number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); 8 read (the most recent 100 at most)" "S2: n411 (1 day 9 h ago) left out"
has "$OUT" "  6 distinct client(s) from the chats" "S2: six clients"
has "$OUT" "  10 of 10 client(s) asked; by the kind of answer: HTTP 405: 10" "S2: 6011 not sampled (code 1 already has three)"
privacy "$OUT" "S2"

scen S3 "wrong arguments" 14
for a in "--days 0" "--days 31" "--days x" "--after --after" "--days 3 --days 3" "--numbers 5" "--days"; do
  # shellcheck disable=SC2086
  run_wrap "$WRAP" $a
  check "$RC" 1 "S3: refused: $a"
  check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S3: no log made: $a"
done

scen S4 "a root-owned book" 4
chown 0:0 "$D/plugin.sqlite3"; run_wrap "$WRAP"; chown 1000:1000 "$D/plugin.sqlite3"
check "$RC" 1 "S4: refused"
has "$OUT" "the book is root's — this script never runs the reader as root" "S4: the reason"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S4: the reader never run"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S4: no log made"

scen S5 "--after with no installed rule" 4
run_wrap "$WRAP" --after
check "$RC" 1 "S5: refused"
has "$OUT" "--after: the installed plugin has no lib/UcrmClientServices.php (the fix is not deployed)" "S5: the reason"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S5: the reader never run"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S5: no log made"

scen S6 "--after: the build's rule installed, read beside the copy" 18
instlib; run_wrap "$WRAP" --after
check "$RC" 0 "S6: exit 0"
has "$OUT" " — read only — after deployment (--after) ==" "S6: the header says --after"
has "$OUT" "  the installed lib/UcrmClientServices.php (F-109-S1): present — --after: it reads every sampled client beside this script's copy" "S6: the installed rule found"
has "$OUT" "  --after: this script's copy and the installed UcrmClientServices::read, on ok(), why() and (when both read) rows(): 11 agree" "S6: agree on every client"
has "$OUT" "  N-SP3 --after: the copy and the installed read agree on 11, differ on none" "S6: for the owner"
has "$OUT" "  not run with --after: its question is answered before the release (root docs/83 §7.2, §7.4)" "S6: N-SP6 not run"
check "$PRIVF" "" "S6: no private file"
has "$OUT" "  uCRM: 176 GET, 11 answered from memory, 11 failed" "S6: the installed read answered from memory (one answer judged twice)"
has "$OUT" "$N3CLEAN" "S6: N-SP3 CLEAN"
check "$(grep -cxF -- "  N-SP2: HTTP 405: 11${N2OLD}" <<< "$OUT")" 1 "S6: N-SP2 for the owner, with --after too: uCRM's old per-client path"
hasnt "$OUT" "$N6NK" "S6: --after: no \"not kept here\" line"
check "$(lastowner)" "${PARTUP}${PARTUH}" "S6: Part U, this script's part: held, the owner block's last line"
check "$(grep -cxF -- "${Q32}${Q3M2}${Q3AFT}" <<< "$OUT")" 1 "S6: --after: Q3's line, then the note that the run before deployment settles Q3, exactly"
check "$(grep -cxF -- "${N7OWN}${Q3C}" <<< "$OUT")" 1 "S6: --after: N-SP7's owner line, then \"for comparison\", exactly"
hasnt "$OUT" "$PUANY" "S6: exit 0: no NOT held from the wrapper"
hasnt "$OUT" "$PARTU0" "S6: never \"not decided\" with --after"
has "$OUT" "== done: every reading made — send the log ==" "S6: the last line"
privacy "$OUT" "S6"
uninstlib

scen S7 "--after: an installed rule that reads a status given as a string" 7
cp "$BUILDLIB" "$SB/lib-weak.php"; edit "$SB/lib-weak.php" "if (!is_int(\$row['status'] ?? null))" "if (!isset(\$row['status']))"
instlib "$SB/lib-weak.php"; build strstatus; run_wrap "$WRAP" --after; build; uninstlib
has "$OUT" "  --after: this script's copy and the installed UcrmClientServices::read, on ok(), why() and (when both read) rows(): 10 agree; DIFFER on 1: copy \"a row with no integer status\", installed \"read\": 1" "S7: the difference counted, by its reasons"
has "$OUT" "  INDETERMINATE — the copy and the installed read differ: one of them is not the rule" "S7: INDETERMINATE"
has "$OUT" "  N-SP3 --after: the copy and the installed read agree on 10, DIFFER on 1 — INDETERMINATE" "S7: for the owner"
has "$OUT" "  INDETERMINATE — --after: the copy and the installed read differ on 1 client(s)" "S7: N-SP4 INDETERMINATE for the same reason, said under N-SP4"
has "$OUT" "  --after: (a) is judged on the installed UcrmClientServices::read" "S7: N-SP4 says which read it judges"
check "$(lastowner)" "${PARTUP}NOT held (a reading NOT READ, PARTIAL or INDETERMINATE; N-SP4 not CLEAN; N-SP3 --after differs on 1 client(s))${PARTUE}" "S7: Part U NOT held, the difference named"
check "$RC" 3 "S7: exit 3"

scen S8 "a script whose rule takes the build's class names, with --after: a fatal error" 5
mkcopy S8 php "final class SprServices
{" "final class UcrmClientServices
{" && ALL=1 edit "$R" "SprServices::" "UcrmClientServices::" && { instlib; PLANTOK="PHP's own fatal error is the subject" NOTEOK="PHP's own fatal error is the subject" run_wrap "$W" --after; uninstlib; }
check "$RC" 255 "S8: exit 255 (PHP's fatal error: two classes of one name)"
has "$OUT" "Cannot declare class UcrmClientServices" "S8: the reason PHP gives"
has "$OUT" "== exit 255 ==" "S8: in the log"
check "$(tail -n 3 <<< "$LOGT")" "$(printf '%s\n\n%s' "$PUX255" "== exit 255 ==")" "S8: --after, exit 255: the wrapper's NOT held (exit 255), the blank line and == exit 255 ==, last in the log"
check "$(tail -n 5 <<< "$OUT" | head -n 3)" "$(printf '%s\n\n%s' "$PUX255" "== exit 255 ==")" "S8: on the terminal too, in the same place"

scen S9 "the reader refusing its arguments" 3
mkcopy S9 sh '"$IN_CONTAINER" "$PDD" "$DAYS" "$AFTER" "$TOKEN" < "$READER"' '"$IN_CONTAINER" "$PDD" "31" "$AFTER" "$TOKEN" < "$READER"' && run_wrap "$W"
check "$RC" 2 "S9: exit 2"
has "$OUT" "services-path-readings: give the plugin's root, its data directory, a number of days (1-30), 0 or 1 for --after, and the run's token" "S9: the reason"
has "$OUT" "== exit 2 ==" "S9: in the log"

# ── N-SP5 ────────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S10 "every switch on" 9
build u-on e-on shadow-on tok v-on ia-on; run_wrap "$WRAP"; build
check "$RC" 0 "S10: exit 0"
has "$OUT" "  Part U (customer_standing_enabled): ON — its controls" "S10: Part U"
has "$OUT" "  Part E (existing_customer_enabled): ON — its controls" "S10: Part E"
has "$OUT" "  Part V (winback_ended_enabled): ON — its controls" "S10: Part V (from the book's settings)"
has "$OUT" "  the shadow (ai_shadow_compare): ON — its controls" "S10: the shadow"
has "$OUT" "  install authorisation (install_auth_enabled): ON — its controls" "S10: install authorisation (from the book's settings)"
has "$OUT" "  ai_tools_token (PluginConfig): set" "S10: ai_tools_token"
has "$OUT" "  N-SP5: Part U ON; Part E ON; Part V ON; the shadow ON; install authorisation ON; S6's client built: no; ai_tools_token set" "S10: for the owner"
privacy "$OUT" "S10"

scen S11 "ai_tools_token set to spaces" 2
build tok-empty; run_wrap "$WRAP"; build
has "$OUT" "  ai_tools_token (PluginConfig): empty" "S11: empty"
check "$RC" 0 "S11: exit 0"

scen S12 "S6's client: built two ways, and every key's word" 9
build s6-on; run_wrap "$WRAP"
has "$OUT" "  the book's kyc_config: crm_base_url set · ucrm_base_url absent · crm_api_key set · ucrm_api_key absent" "S12: the crm_ keys"
has "$OUT" "  S6's client built: yes — S6 is reached: getCrm() gives a client, so its services reads run" "S12: built"
privacy "$OUT" "S12 (s6-on)"
build s6-ucrm; run_wrap "$WRAP"
has "$OUT" "  the book's kyc_config: crm_base_url absent · ucrm_base_url set · crm_api_key absent · ucrm_api_key set" "S12: the ucrm_ keys"
has "$OUT" "  S6's client built: yes" "S12: built through the second ??"
build s6-words; run_wrap "$WRAP"; build
has "$OUT" "  the book's kyc_config: crm_base_url empty after trim · ucrm_base_url null · crm_api_key not a string · ucrm_api_key \"0\" after trim" "S12: each word"
has "$OUT" "  S6's client built: no" "S12: not built"
check "$RC" 0 "S12: exit 0"
privacy "$OUT" "S12 (s6-words)"

scen S13 "the installed lines differ from the copy" 4
cp "$P/lib/WaAutoReplyService.php" "$SB/wa.keep"; edit "$P/lib/WaAutoReplyService.php" "\$key = trim(\$this->config['crm_api_key'] ?? \$this->config['ucrm_api_key'] ?? '');" "\$key = trim(\$this->config['crm_api_key'] ?? '');"
run_wrap "$WRAP"; cp "$SB/wa.keep" "$P/lib/WaAutoReplyService.php"; chown 1000:1000 "$P/lib/WaAutoReplyService.php"
has "$OUT" "  S6's lines (WaAutoReplyService::getCrm): this reader's copy is NOT FOUND in the installed file" "S13: said"
has "$OUT" "  S6's client built: not known (the copy or its controls do not hold)" "S13: not known, never no"
has "$OUT" "  INDETERMINATE — not read, or its controls do not hold: S6" "S13: INDETERMINATE"
check "$RC" 3 "S13: exit 3"

scen S14 "South Sudan: the per-client path answers; the tenant-gated switches' controls do not hold" 9
build south; run_wrap "$WRAP"; build
has "$OUT" "  the tenant profile: south-sudan" "S14: the tenant"
has "$OUT" "  11 of 11 client(s) asked; by the kind of answer: answered: a list: 11" "S14: N-SP2 answered"
has "$OUT" "  where it answered a list, against the filtered path: the same ids and codes: 11" "S14: N-SP2 compared"
has "$OUT" "  Part U (customer_standing_enabled): off — its controls: an in-memory \"1\" reads OFF, \"0\" reads off" "S14: Part U's control fails (the tenant gate)"
has "$OUT" "  INDETERMINATE — not read, or its controls do not hold: Part U, Part E, install authorisation" "S14: INDETERMINATE"
has "$OUT" "  the reminders job (win-back) runs on this install: no (NotifyGate: not this tenant)" "S14: the reminders job"
has "$OUT" "  uCRM: 177 GET, 5 answered from memory, 0 failed (no connection or an HTTP error), 0 not asked" "S14: no failure, no 405 note"
hasnt "$OUT" "$N2OLD" "S14: N-SP2 answered: no word of the old per-client path"
check "$RC" 3 "S14: exit 3"

scen S15 "the per-client path differing from the filtered one" 2
build percli percli-differ; run_wrap "$WRAP"; build
has "$OUT" "  where it answered a list, against the filtered path: the same ids and codes: 10 · they differ: 1" "S15: counted"
check "$RC" 0 "S15: exit 0 (a result)"

scen S16 "the manual configuration" 5
build manual; run_wrap "$WRAP"; build
has "$OUT" "${N1PC}manual (crm_base_url and crm_auth_token)" "S16: N-SP1 manual"
has "$OUT" "${N1BK}ucrm.json (the plugin's app key)" "S16: the book's still ucrm.json"
has "$OUT" "${N1RM}manual (crm_base_url and crm_auth_token)" "S16: the reminders job: the book's settings over PluginConfig's, so manual"
check "$RC" 0 "S16: exit 0"
privacy "$OUT" "S16"

scen S17 "uCRM not configured" 8
build no-ucrm; run_wrap "$WRAP"; build
has "$OUT" "  uCRM: NOT configured" "S17: said"
has "$OUT" "${N1PC}none (neither manual settings nor ucrm.json)" "S17: N-SP1 none"
has "$OUT" "  NOT READ — uCRM is not configured for the plugin" "S17: NOT READ"
check "$(grep -cxF -- "  N-SP7: NOT READ — Q3: (1)" <<< "$OUT")" 1 "S17: N-SP7 NOT READ, Q3 (1), exactly: no --after, no comparison note"
has "$OUT" "  in all: unread: 6 (unread: no uCRM client: 6)" "S17: N-SP6 unread, never none live"
has "$OUT" "  N-SP2: NOT READ" "S17: N-SP2 for the owner"
check "$(gets)" 0 "S17: uCRM never asked"
check "$RC" 3 "S17: exit 3"

# ── N-SP3, N-SP4 ─────────────────────────────────────────────────────────────────────────────────────────────────────
scen S18 "the filtered path failing for one client" 7
build a500; run_wrap "$WRAP"; build
has "$OUT" "  11 of 11 client(s) read; read: 10 · HTTP 500: 1" "S18: the reason, as the rule gives it"
has "$OUT" "  NOT CLEAN — 1 client(s) refused by the rule (a result: the reasons above)" "S18: N-SP3 NOT CLEAN"
has "$OUT" "  INDETERMINATE — 1 client(s) whose (a) was not read" "S18: N-SP4 cannot judge it"
has "$OUT" "  in all: still live: 1 · not ended: 1 · none live: 3 · unread: 1 (unread: HTTP 500: 1)" "S18: N-SP6 unread, named"
check "$(grep -cxF -- "  N-SP6: still live: 1 · not ended: 1 · none live: 3 · unread: 1 of 6 cancellation(s)${N6HSLNENLUR}${N6NLS} — PARTIAL" <<< "$OUT")" 1 "S18: N-SP6's instruction: \"still live\", \"not ended\", \"none live\" (N-SP4 not CLEAN) or \"unread\", the sentence, then PARTIAL"
has "$OUT" "  uCRM: 177 GET, 5 answered from memory, 12 failed (no connection or an HTTP error) (of them, HTTP 405 on clients/{id}/services, as N-SP2 expects: 11), 0 not asked" "S18: of 12 failures, the 11 HTTP 405s noted"
check "$RC" 3 "S18: exit 3"

scen S19 "the filtered path ignoring clientId" 3
build unfiltered; run_wrap "$WRAP"; build
has "$OUT" "  11 of 11 client(s) read; a row for another client: 11" "S19: every client refused"
has "$OUT" "  INDETERMINATE — no client's answer holds a service: an empty answer for everyone proves neither the filter nor a service" "S19: no control"
check "$RC" 3 "S19: exit 3"

scen S20 "a status given as a string" 3
build strstatus; run_wrap "$WRAP"; build
has "$OUT" "  11 of 11 client(s) read; read: 10 · a row with no integer status: 1" "S20: refused"
has "$OUT" "  N-SP3: NOT CLEAN — read: 10 · a row with no integer status: 1; control 9 client(s) holding a service" "S20: for the owner"
check "$RC" 3 "S20: exit 3 (N-SP4 cannot judge that client)"

scen S21 "the filtered path empty for everyone" 6
build empty-all; run_wrap "$WRAP"; build
has "$OUT" "  the control, a client whose answer holds a service: 0 client(s)" "S21: the control"
has "$OUT" "  INDETERMINATE — no client's answer holds a service: an empty answer for everyone proves neither the filter nor a service" "S21: INDETERMINATE, never CLEAN"
hasnt "$OUT" "$N3CLEAN" "S21: not CLEAN"
check "$(grep -cxF -- "  N-SP6: none live: 6 of 6 cancellation(s)${N6HNL}${N6NLS}" <<< "$OUT")" 1 "S21: N-SP6: N-SP4 not CLEAN, so each \"none live\" client is to check, and the line says why, exactly"
hasnt "$OUT" "$N6NONE" "S21: every cancellation none live under an N-SP4 not CLEAN: never \"nothing to check by hand\""
check "$RC" 3 "S21: exit 3"

scen S22 "a full page" 2
build bigpage; run_wrap "$WRAP"; build
has "$OUT" "  11 of 11 client(s) read; read: 10 · full page: 1" "S22: refused"
check "$RC" 3 "S22: exit 3"

scen S23 "a row left out of the filtered path: N-SP4 NOT CLEAN, a result" 6
build omit; run_wrap "$WRAP"; build
has "$OUT" "$N3CLEAN" "S23: N-SP3 cannot see it: CLEAN"
has "$OUT" "  missing, by code (clients whose (a) lacks a row (b) or (c) holds): 2: 1" "S23: missing at code 2"
has "$OUT" "  cut (clients whose (b) holds more rows than their (a)): 1" "S23: cut"
has "$OUT" "  NOT CLEAN — code(s) missing: 2: 1; cut: 1 (a result)" "S23: NOT CLEAN"
has "$OUT" "  N-SP4: NOT CLEAN — missing 2: 1; cut 1;" "S23: for the owner"
check "$RC" 0 "S23: exit 0 (every reading made)"

scen S24 "statuses[] ignored with clientId" 3
build c-ignored; run_wrap "$WRAP"; build
has "$OUT" "  (c) by code: statuses[] IGNORED in 93 answer(s) (a row of another code)" "S24: counted"
has "$OUT" "  INDETERMINATE — uCRM ignores statuses[] with clientId" "S24: INDETERMINATE"
check "$RC" 3 "S24: exit 3"

scen S25 "status[]=1 honoured, and answering []" 4
build d-honour; run_wrap "$WRAP"
has "$OUT" "  (d) status[]=1 against statuses[]=1: honoured: 6 · not telling (no row at another code): 5" "S25: honoured"
check "$RC" 0 "S25: exit 0"
build d-empty; run_wrap "$WRAP"; build
has "$OUT" "  (d) status[]=1 against statuses[]=1: honoured: 4 · differs: 6 · not telling (no row at another code): 1" "S25: differs"
check "$RC" 0 "S25: exit 0 (d informs; it does not judge)"

scen S26 "a code the full list leaves out (5)" 6
build hidden5; run_wrap "$WRAP"; build
has "$OUT" "  12 service row(s) read, to the list's end; by code: 1: 6 · 2: 2 · 3: 1 · 4: 1 · 6: 1 · 7: 1" "S26: the full list without code 5"
has "$OUT" "  the full list LEAVES OUT code(s) 5: asked by code, uCRM holds a service at each" "S26: found by asking"
has "$OUT" "  asked by code, none exists at: 0, 8, 9" "S26: never 'none exists' for 5"
has "$OUT" "$N4CLEAN" "S26: N-SP4 CLEAN (a control at 5)"
has "$OUT" "$Q32" "S26: N-SP7 unaffected"
check "$RC" 0 "S26: exit 0"

scen S27 "a live code the full list leaves out (3)" 5
build hidden3; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — the full services list leaves out live code(s) 3" "S27: N-SP7 INDETERMINATE"
has "$OUT" "$Q31" "S27: Q3 (1)"
check "$(grep -cxF -- "${Q31}${Q3M1}" <<< "$OUT")" 1 "S27: Q3's line says what its (1) means, then what (2) would mean, exactly"
has "$OUT" "clients with a live service (the full services list): 6" "S27: 6004 not seen live"
check "$RC" 3 "S27: exit 3"

scen S28 "the probe by code ignoring statuses[]" 5
build probe-ignored; run_wrap "$WRAP"; build
# round 17 (F4), counted by hand: probe-ignored answers each control with the whole list's first row, 6001's service
# 60010 at code 1 (build.php's first client), so the control holds at 1 alone; at 2-7 it is a row of another code
check "$(grep -cxF -- "  the probe form's control, at each code 0-9 the full list shows: not shown at 2 (a row of another code), 3 (a row of another code), 4 (a row of another code), 5 (a row of another code), 6 (a row of another code), 7 (a row of another code)" <<< "$OUT")" 1 "S28: the probe form's control, exactly: held at 1 alone"
has "$OUT" "  PARTIAL — code(s) not settled by asking: 0 (statuses[] ignored (a row of another code)), 8 (statuses[] ignored (a row of another code)), 9 (statuses[] ignored (a row of another code))" "S28: named"
has "$OUT" "  none exists at: INDETERMINATE" "S28: none exists not said"
has "$OUT" "  INDETERMINATE — code(s) not settled by asking" "S28: N-SP4 INDETERMINATE"
check "$RC" 3 "S28: exit 3"

scen S29 "a two-page full list" 4
build bigb; run_wrap "$WRAP"; build
has "$OUT" "  613 service row(s) read, to the list's end; by code: 1: 606 · 2: 2 · 3: 1 · 4: 1 · 5: 1 · 6: 1 · 7: 1" "S29: both pages"
has "$OUT" "clients with a live service (the full services list): 607" "S29: N-SP7 over both pages"
has "$OUT" "$N4CLEAN" "S29: N-SP4 CLEAN"
check "$RC" 0 "S29: exit 0"

scen S30 "the offset ignored" 8
build bigb b-repeat; run_wrap "$WRAP"; build
has "$OUT" "  PARTIAL — the full list is incomplete: uCRM gave the first page again on page 2 (the offset is not honoured) — \"missing\", \"cut\" and \"none exists\" below are INDETERMINATE" "S30: stopped, said"
has "$OUT" "  INDETERMINATE — (b) incomplete" "S30: N-SP4 INDETERMINATE"
has "$OUT" "  INDETERMINATE — the full services list is incomplete" "S30: N-SP7 INDETERMINATE"
has "$OUT" "  none exists at: INDETERMINATE" "S30: none exists never said over an incomplete list"
has "$OUT" "  N-SP4: INDETERMINATE — missing not known; cut not known;" "S30: for the owner, missing and cut not known, never none"
hasnt "$OUT" "; none exists at 0" "S30: for the owner, no code said to have none"
# round 18 (F2): (b)'s line, exactly. The page read twice is build.php's 13 rows at codes 1-7 (1: 6, 2: 2 and one each
# at 3-7) and the first 487 of bigb's 600 code-1 rows: no row at 0, 8 or 9, whose probes each answer []
check "$(grep -cxF -- "  asked by code, none exists at: 0, 8, 9 (INDETERMINATE: the full list is incomplete)" <<< "$OUT")" 1 "S30: (b)'s none exists qualified by the incomplete list, exactly"
check "$RC" 3 "S30: exit 3"

scen S31 "a list that never ends" 6
build b-endless; run_wrap "$WRAP"; build
has "$OUT" "  10000 service row(s) read; by code: 1: 10000" "S31: twenty pages"
has "$OUT" "  added to the sample from the full list: 1: 3 · 4: 1 · 7: 1 (by code: at most 3 a code it shows, and the first client asked by a code it leaves out)" "S31: the clients the twenty pages add to the sample, a code at a time"
has "$OUT" "  PARTIAL — the full list is incomplete: 20 pages of 500 read and the list goes on" "S31: PARTIAL"
has "$OUT" "  none exists at: INDETERMINATE" "S31: none exists not said"
has "$OUT" "none exists at INDETERMINATE;" "S31: for the owner too"
check "$RC" 3 "S31: exit 3"

# round 18 (F3): defined where first used — S32 and S105 (absent), S171 (present), R271 and R272
N4CTL0="  INDETERMINATE — the probe form's control was shown at no code (the full list shows no code 0-9 to ask it at)"
scen S32 "the full list failing" 5
build b-fail; run_wrap "$WRAP"; build
has "$OUT" "  NOT READ — the full services list could not be read: page 1: HTTP 500" "S32: NOT READ"
has "$OUT" "  INDETERMINATE — (b) incomplete" "S32: N-SP4 INDETERMINATE"
has "$OUT" "$Q31" "S32: Q3 (1)"
check "$(grep -cxF -- "$N4CTL0" <<< "$OUT")" 0 "S32: never the control shown at no code where the full list was not read, exactly absent"
check "$RC" 3 "S32: exit 3"

# ── N-SP7 ────────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S33 "the client list failing" 3
build cl-fail; run_wrap "$WRAP"; build
has "$OUT" "  NOT READ — the client list could not be read: page 1: HTTP 500" "S33: NOT READ"
has "$OUT" "  N-SP7: NOT READ (the client list) — Q3: (1)" "S33: for the owner"
check "$RC" 3 "S33: exit 3"

scen S34 "a lead holding a live service" 5
build leadlive; run_wrap "$WRAP"; build
has "$OUT" "  uCRM leads holding a live service: 1" "S34: counted"
has "$OUT" "$Q31" "S34: Q3 (1)"
has "$OUT" "    no date: still live: 1" "S34: N-SP6: 4109's client now live"
has "$OUT" "  in all: still live: 3 · not ended: 1 · none live: 2" "S34: N-SP6 in all"
check "$RC" 0 "S34: exit 0"

scen S35 "no lead at all" 5
build noleads; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — the control: no client with isLead true" "S35: the control"
has "$OUT" "$Q31" "S35: Q3 (1), never (2) on a count of 0 without its control"
has "$OUT" "$CTLN" "S35: N-SP7's control, said: does not hold"
has "$OUT" "  N-SP7: INDETERMINATE (the control: no client with isLead true) — 0 uCRM lead(s) holding a live service; control does not hold; 0 lead(s)" "S35: for the owner: control does not hold"
check "$RC" 3 "S35: exit 3"

# ── N-SP6 ────────────────────────────────────────────────────────────────────────────────────────────────────────────
scen S36 "no cancellation to check" 5
build apps-none; run_wrap "$WRAP"; build
has "$OUT" "  cancelled with End service or Suspend only, with a uCRM client: none to check" "S36: none to check"
check "$PRIVF" "" "S36: no private file"
hasnt "$OUT" "$CLEANL" "S36: no private folder made"
hasnt "$OUT" "$N6NK" "S36: the question answered no, nothing found: no not-kept line"
check "$RC" 0 "S36: exit 0"

scen S37 "no kyc_applications table" 3
build no-apps-table; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — the book has no kyc_applications table: no application read (never 0)" "S37: INDETERMINATE"
check "$PRIVF" "" "S37: no private file"
check "$RC" 3 "S37: exit 3"

scen S38 "an empty kyc_applications table" 2
build apps-empty; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — no application of any status in the copy: the control does not hold (never 0)" "S38: INDETERMINATE"
check "$RC" 3 "S38: exit 3"

scen S39 "past 500 cancellations" 8
build apps-many; run_wrap "$WRAP"; build
has "$OUT" "    2026-09: still live: 495 · not reached: 105" "S39: the 500th reached, the rest not"
has "$OUT" "    no date: not reached: 1" "S39: the undated one last, not reached"
has "$OUT" "  in all: still live: 497 · not ended: 1 · none live: 2 · not reached: 106" "S39: in all"
check "$(grep -cxF -- "  N-SP6: still live: 497 · not ended: 1 · none live: 2 · not reached: 106 of 606 cancellation(s)${N6HSLNENR} — PARTIAL" <<< "$OUT")" 1 "S39: N-SP6's instruction: \"still live\", \"not ended\" or \"not reached\", the three it counts"
has "$OUT" "  PARTIAL — 106 application(s) not reached (past 500)" "S39: PARTIAL"
check "$(wc -l < "$PRIVF" | tr -cd '0-9')" 606 "S39: every one in the private file, reached or not"
check "$RC" 3 "S39: exit 3"
privacy "$OUT" "S39"

# ── the sample ───────────────────────────────────────────────────────────────────────────────────────────────────────
scen S40 "more than 100 numbers" 4
build many; run_wrap "$WRAP"; build
has "$OUT" "  104 number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); 100 read (the most recent 100 at most) — 4 older number(s) left out, as the sample's size asks" "S40: 100 read"
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client: 7 · several clients: 1 · no client: 92" "S40: who"
check "$RC" 0 "S40: exit 0"
privacy "$OUT" "S40"

scen S41 "no number in the period" 3
build quiet; run_wrap "$WRAP"; build
has "$OUT" "  0 number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); 0 read (the most recent 100 at most)" "S41: none"
has "$OUT" "  added to the sample from the full list: 1: 3 · 2: 1 · 3: 1 · 4: 1 · 6: 1 (by code" "S41: the sample from the full list alone"
check "$RC" 0 "S41: exit 0"

# ── limits and failures ──────────────────────────────────────────────────────────────────────────────────────────────
scen S42 "uCRM unreachable: the breaker" 8
build closed; run_wrap "$WRAP"; build
has "$OUT" "  PARTIAL — 6 number(s) not looked up: uCRM stopped answering (3 requests in a row found no connection)" "S42: the breaker"
has "$OUT" "  uCRM: 3 GET, " "S42: three requests, then none"
has "$OUT" "  in all: not reached: 6" "S42: N-SP6 not reached, never none live"
has "$OUT" "  N-SP7: PARTIAL, not read (uCRM stopped answering (3 requests in a row found no connection)) — Q3: (1)" "S42: N-SP7 PARTIAL, Q3 (1)"
has "$OUT" "  N-SP6: not reached: 6 of 6 cancellation(s)${N6HNR} — PARTIAL" "S42: N-SP6's instruction: \"not reached\" alone"
hasnt "$OUT" " from the full list, " "S42: no client from the full list: the sample's owner line adds nothing"
check "$RC" 3 "S42: exit 3"
privacy "$OUT" "S42"

scen S43 "uCRM answering 500 to everything" 6
build down; run_wrap "$WRAP"; build
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client, its record not read: 6 · several clients: 1 · look-up failed: 2" "S43: a failed look-up, never 'no client'; a record not read, never 'one client'"
has "$OUT" "  NOT READ — the full services list could not be read: page 1: HTTP 500" "S43: (b)"
has "$OUT" "  N-SP3: INDETERMINATE (no client in the sample)" "S43: N-SP3 (no client sampled: every record unread, as N-SU6 leaves them out)"
has "$OUT" "  N-SP6: unread: 6 of 6 cancellation(s)${N6HUR} — PARTIAL" "S43: N-SP6's instruction: \"unread\" alone"
hasnt "$OUT" "(of them, HTTP 405 on clients/{id}/services" "S43: 18 failures, none a 405: no note"
check "$RC" 3 "S43: exit 3"

scen S44 "an id the reader's paths refuse" 3
build bigid; run_wrap "$WRAP"; build
check "$(grep -cxF -- "  PARTIAL — a request or a call to the store was refused by this reader: something asked for what this reader does not allow" <<< "$OUT")" 1 "S44: PARTIAL, exactly (round 21: a request or a call to the store)"
check "$RC" 3 "S44: exit 3"
privacy "$OUT" "S44"

scen S45 "the time limit (a probe copy, 2 seconds)" 3
build slow; mkcopy S45 php 'const MAX_SECONDS = 1200;' 'const MAX_SECONDS = 2;' && run_wrap "$W"; build
has "$OUT" "this run's time limit of 2 seconds was reached" "S45: the reason"
has "$OUT" "  limits: 2 seconds, 3000 uCRM GETs" "S45: the limit printed with its number"
check "$RC" 3 "S45: exit 3"

scen S46 "the request limit (a probe copy, 10 requests)" 6
mkcopy S46 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 10;' && run_wrap "$W"
has "$OUT" "  NOT READ — the full services list could not be read: page 1: not asked (this run's limit of 10 uCRM requests was reached)" "S46: (b) not asked"
has "$OUT" "  uCRM: 10 GET, " "S46: ten requests"
has "$OUT" "  N-SP2: none — PARTIAL" "S46: N-SP2 PARTIAL, for the owner"
has "$OUT" "  N-SP3: PARTIAL — none; control 0 client(s) holding a service" "S46: N-SP3 PARTIAL, for the owner"
has "$OUT" "  PARTIAL — 7 client(s) not asked: this run's limit of 10 uCRM requests was reached" "S46: the clients not asked (the chats' seven; none added: no full list), named"
check "$RC" 3 "S46: exit 3"

# ── the private file, the folders, the wrapper ───────────────────────────────────────────────────────────────────────
scen S47 "the private file not copied out" 6
: > "$SB/dockerfail-cat"; run_wrap "$WRAP"; rm -f "$SB/dockerfail-cat"
has "$OUT" "== NOT CLEAN: N-SP6's private file could not be copied out of the container: none was kept here — send the log ==" "S47: said"
check "$(ls "$SB/logs/"services-path-readings-*-ids.txt 2>/dev/null | wc -l)" 0 "S47: no partial file kept"
check "$(leftover)" 0 "S47: the container's folder still removed"
check "$RC" 3 "S47: exit 3"
check "$(tail -n 3 <<< "$LOGT")" "$(printf '%s\n\n%s' "$N6NK" "== exit 3 ==")" "S47: the ids not kept here, said just before == exit 3 ==: the owner block's \"from the private file\" does not stand"
check "$(grep -cxF -- "$N6NK" <<< "$LOGT")" 1 "S47: said once"

scen S48 "the folders' and files' modes in the container, under its umask 022" 2
mkcopy S48 php "                @chmod(\$copy, 0600);" "                @chmod(\$copy, 0600); line('  PROBE book ' . decoct(fileperms(\$copyDir) & 0777) . ' ' . decoct(fileperms(\$copy) & 0777));" \
  "    umask(\$old);" "    umask(\$old); if (\$written) line('  PROBE ids ' . decoct(fileperms(\$pdir) & 0777) . ' ' . decoct(fileperms(\$pf) & 0777));" && run_wrap "$W"
has "$OUT" "  PROBE book 700 600" "S48: the copy of the book"
has "$OUT" "  PROBE ids 700 600" "S48: the private folder and file"

scen S49 "folders left by an interrupted run" 4
for k in sp-book-0123456789ab sp-private-0123456789ab; do mkdir -p "$SB/ctmp/$k"; : > "$SB/ctmp/$k/f"; chown -R 1000:1000 "$SB/ctmp/$k"; done
run_wrap "$WRAP"
check "$(grep -c "  NOTE: 1 folder(s) left by an interrupted earlier run were removed" <<< "$OUT")" 2 "S49: both kinds swept before"
has "$LOGT" "  NOTE: 1 folder(s) left by an interrupted earlier run were removed" "S49: in the log too"
check "$(leftover)" 0 "S49: none left"
check "$RC" 0 "S49: exit 0"

scen S50 "a private folder the book's owner cannot remove" 3
mkdir -m 755 "$SB/ctmp/sp-private-root00000001"; : > "$SB/ctmp/sp-private-root00000001/ids.txt"
run_wrap "$WRAP"; rm -rf "${SB:?}/ctmp/sp-private-root00000001"
has "$OUT" "  NOTE: 1 folder(s) left by an earlier run could NOT be removed" "S50: before"
has "$OUT" "== NOT CLEAN: a private folder of ids may remain in the container's $SB/ctmp (1 folder(s) could not be removed) — send the log ==" "S50: after"
check "$RC" 3 "S50: exit 3"

scen S51 "the container cannot be asked" 5
: > "$SB/dockerfail-sh"; run_wrap "$WRAP"; rm -f "$SB/dockerfail-sh"
has "$OUT" "  NOTE: the container's /tmp could not be checked for a folder left by an earlier run" "S51: before"
check "$(find "$SB/ctmp" -mindepth 1 -maxdepth 1 -name 'sp-private-*' | wc -l | tr -cd '0-9')" 1 "S51: the private folder is indeed still there (nothing could remove it)"
has "$OUT" "== NOT CLEAN: a copy of the book may remain in the container's $SB/ctmp (it could not be checked) — send the log ==" "S51: after, never taken for nothing left"
check "$PRIVF" "" "S51: the private file's line count could not be checked: none kept"
check "$RC" 3 "S51: exit 3"
ctclean

scen S52 "the mask (9 and 10 digits) and the reader's stderr" 6
standin; PLANTOK="a stand-in prints planted text and digits to prove the mask" run_wrap "$W"
has "$OUT" "out <digits> PLANT_STDOUT" "S52: stdout masked"
has "$OUT" "out9 <digits>" "S52: 9 digits masked"
has "$OUT" "err <digits>" "S52: stderr masked"
has "$OUT" "err9 <digits>" "S52: 9 digits on stderr masked"
has "$LOGT" "err9 <digits>" "S52: stderr in the log"
hasnt "$OUT$LOGT" "70000049" "S52: no digits anywhere"

scen S53 "Ctrl-C while a copy exists" 3
trapin "$WRAP"; trap_run
check "$(leftover)" 0 "S53: the trap swept the copy"
hasnt "$TRAPLOG" "== done: stand-in" "S53: the reader was stopped before its end"
has "$TRAPLOG" "TRAPMARK" "S53: the copy existed when the signal came"

scen S54 "a PHP warning: counted, never its text" 4
mkcopy S54 php "head('N-SP1 — which configuration" "trigger_error('PLANT_WARNTEXT', E_USER_WARNING); head('N-SP1 — which configuration" && NOTEOK="a PHP warning is the subject" run_wrap "$W"
has "$OUT" "  (a PHP notice or warning at line " "S54: counted"
has "$OUT" ", 1 PHP notice(s) — send the log ==" "S54: in the last line"
check "$RC" 3 "S54: exit 3"
privacy "$OUT" "S54"

scen S55 "a temporary folder too small for a copy" 12
mount -t tmpfs -o size=1m tmpfs "$SB/tinytmp" && chmod 1777 "$SB/tinytmp"
TMPD="$SB/tinytmp"; run_wrap "$WRAP"; TMPD=""
umount "$SB/tinytmp"
has "$OUT" "  the book's copy: NOT MADE — the container's temporary folder has too little space for a copy of the book" "S55: refused, room checked first"
has "$OUT" "  NOT READ — the book was not read: no number to identify" "S55: the sample NOT READ"
has "$OUT" "  INDETERMINATE — the copy of the book was not made: no application read (never 0)" "S55: N-SP6 INDETERMINATE"
has "$OUT" "  S6's client: NOT READ (no copy of the book)" "S55: S6 not read"
has "$OUT" "  Part V (winback_ended_enabled): NOT READ (no copy of the book)" "S55: N-SP5 Part V NOT READ"
has "$OUT" "${N1BK}not read" "S55: N-SP1 for the book not read"
has "$OUT" "${N1RM}not read" "S55: N-SP1 for the reminders job not read"
has "$OUT" "  N-SP3: PARTIAL — read: 7; control 7 client(s) holding a service (the sample not read)" "S55: N-SP3 PARTIAL, never CLEAN (the sample not read)"
has "$OUT" "$N4SAMPLENR" "S55: N-SP4 PARTIAL, never CLEAN (the sample not read)"
has "$OUT" "== done: 5 reading(s) NOT READ, PARTIAL or INDETERMINATE (N-SP5, the sample, N-SP3, N-SP4, N-SP6) — send the log ==" "S55: the last line names the sample"
check "$PRIVF" "" "S55: no private file"
check "$RC" 3 "S55: exit 3"

scen S56 "the data directory: <plugin>/data refused, pluginDataDir used, none found refused" 8
mkdir -p "$P/data"; cp "$D/plugin.sqlite3" "$P/data/plugin.sqlite3"; chown -R 1000:1000 "$P/data"
setmeta "\$u['pluginDataDir'] = '$P/data';"; run_wrap "$WRAP"
check "$RC" 1 "S56: <plugin>/data refused"
has "$OUT" "the plugin's data directory could not be found beside the plugin" "S56: its reason"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S56: the reader never run on the stray store"
mv "$D" "$SB/pdd"; setmeta "\$u['pluginDataDir'] = '$SB/pdd';"; run_wrap "$WRAP"; mv "$SB/pdd" "$D"
check "$RC" 0 "S56: ucrm.json's pluginDataDir used (the folder beside the plugin absent)"
has "$(cat "$SB/docker.log")" "DN_DATA_DIR=$SB/pdd " "S56: the reader given it"
rm -rf "${P:?}/data"; build; mv "$D" "$SB/dmoved"; run_wrap "$WRAP"; mv "$SB/dmoved" "$D"
check "$RC" 1 "S56: no data directory found: refused"
has "$OUT" "the plugin's data directory could not be found beside the plugin" "S56: its reason"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S56: no log made"

scen S57 "no kyc_config table in the book" 4
build no-kyc-table; run_wrap "$WRAP"; build
has "$OUT" "  the book's kyc_config (the screens, the webhooks, the KYC cancel, cron_maintenance and cron_sync read it): absent (no kyc_config table): read as no settings" "S57: said"
has "$OUT" "  S6's client built: no" "S57: S6 over no settings"
has "$OUT" "  INDETERMINATE — not read, or its controls do not hold: install authorisation" "S57: install authorisation over no settings: no tenant, so its \"1\" reads off — not known, never off"
check "$RC" 3 "S57: exit 3"

# ── S58: the comparison case ─────────────────────────────────────────────────────────────────────────────────────────
scen S58 "the comparison case: the build's rule beside the script's copy, over step 1's table" 24
CMP="$(php -d error_reporting=-1 -d display_errors=stderr "$HERE/compare.php" "$BUILDLIB" "$READ" 2>&1)"; CRC=$?   # round 21: every level
check "$CRC" 0 "S58: the unchanged copy agrees with the build on every case (the control)"
has "$CMP" "compare: 185 ok, 0 failed" "S58: every assertion"
check "$(phpnotes "$CMP")" 0 "S58: round 21: no PHP notice, warning, deprecation or error in the comparison's own run, every error level reported (R292 its control)"
for id in C02 C03 C04 R30 R31 R19 R29; do has "$CMP" "  ok   $id " "S58: $id run and agreed"; done
cmpcopy() {  # $1 id, $2 what, then anchor/replacement pairs on a copy of the reader: the comparison must fail on it
  local id="$1" what="$2"; shift 2; local f="$SB/k-$id.php"; cp "$READ" "$f"
  edit "$f" "$@" || { bad "$id: the copy could not be made"; return; }
  local o; o="$(php -d display_errors=stderr "$HERE/compare.php" "$BUILDLIB" "$f" 2>&1)"
  if [ $? -ne 0 ] && grep -qE '^compare: [0-9]+ ok, [1-9][0-9]* failed$' <<< "$o"; then ok "$id caught ($what)"; else bad "$id NOT caught ($what)" "$(tail -3 <<< "$o")"; fi
}
cmpcopy K1 "the clientId equality dropped (R05)" "            if (\$row['clientId'] !== \$clientId) return SprServicesResult::refused('a row for another client');
" ""
cmpcopy K2 "is_numeric for is_int on clientId (R06)" "if (!is_int(\$row['clientId'] ?? null))" "if (!is_numeric(\$row['clientId'] ?? null))"
cmpcopy K3 "check()'s own client-id guard dropped (C02-C04)" "    public static function check(\$answer, int \$clientId): SprServicesResult
    {
        if (\$clientId <= 0) return SprServicesResult::refused('no client');
" "    public static function check(\$answer, int \$clientId): SprServicesResult
    {
"
cmpcopy K4 "\\Exception caught for \\Throwable (R30)" "        } catch (\\Throwable \$e) {
            return SprServicesResult::refused('threw ' . self::className(\$e));" "        } catch (\\Exception \$e) {
            return SprServicesResult::refused('threw ' . self::className(\$e));"
cmpcopy K5 "isset for is_int on status (R31)" "if (!is_int(\$row['status'] ?? null))" "if (!isset(\$row['status']))"
cmpcopy K6 "isConfigured() not asked (R19)" "            if (method_exists(\$crm, 'isConfigured') && \$crm->isConfigured() !== true) {" "            if (false) {"
cmpcopy K7 "an anonymous class's name not cut at its NUL (R29)" "        return \$nul === false ? \$name : substr(\$name, 0, \$nul);" "        return \$name;"
cmpcopy K8 "a full page only past 100 (R16)" "if (count(\$answer) >= self::LIMIT)" "if (count(\$answer) > self::LIMIT)"
cmpcopy K9 "the not-JSON test dropped (R14, R27)" "        if (count(\$answer) === 1 && array_key_exists('raw', \$answer) && !is_array(\$answer['raw'])) {
            return SprServicesResult::refused('not JSON');
        }
" ""
cmpcopy K10 "the HTTP code not given (R11)" "return 'HTTP ' . \$last['http_code'];" "return 'failed';"
cmpcopy K11 "another path (limit=500)" "    const LIMIT = 100;" "    const LIMIT = 100;
    const ASKED = 500;" "'&limit=' . self::LIMIT;" "'&limit=' . self::ASKED;"
cmpcopy K12 "rows() answering [] when not read" "        if (!\$this->ok || \$this->rows === null) throw new SprServicesNotRead('services not read: ' . \$this->why);" "        if (!\$this->ok || \$this->rows === null) return [];"
php "$HERE/compare.php" "$BUILDLIB" "$SB/no-such-reader.php" >/dev/null 2>&1; check "$?" 2 "S58: the comparison refuses a script that is not there (exit 2, never a pass)"
o="$(sed 's/^if (defined(.SPR_RULE_ONLY.)) return;$/\/\/ no return/' "$READ" > "$SB/k-noreturn.php"; php "$HERE/compare.php" "$BUILDLIB" "$SB/k-noreturn.php" 2>&1)"
if grep -qE '^compare: [0-9]+ ok, [1-9][0-9]* failed$' <<< "$o" || ! grep -q '^compare: ' <<< "$o"; then ok "S58: a script that does not return after its rule is refused"; else bad "S58: a script that does not return after its rule is refused" "$(tail -3 <<< "$o")"; fi

# ── S59: S6's copied lines ───────────────────────────────────────────────────────────────────────────────────────────
scen S59 "S6's copied lines: byte for byte, over a table, the plain-function control, weakened copies" 9
S6O="$(php -d error_reporting=-1 -d display_errors=stderr "$HERE/s6cases.php" "$READ" "$P/lib/WaAutoReplyService.php" "$P/lib/CrmApiClient.php" 2>&1)"; S6RC=$?
check "$S6RC" 0 "S59: the unchanged copy passes every case (the control)"
has "$S6O" "s6: 21 ok, 0 failed" "S59: every assertion"
check "$(phpnotes "$S6O")" 0 "S59: round 21: no PHP notice, warning, deprecation or error in S6's cases' own run, every error level reported (R292 its control)"
check "$(sed -n 696,700p "$P/lib/WaAutoReplyService.php" | sha256sum | cut -c1-16)" \
      "$(php -r 'define("SPR_RULE_ONLY", 1); require $argv[1]; echo SPR_S6_LINES, "\n";' "$READ" | sha256sum | cut -c1-16)" "S59: the copy is :696-700, byte for byte (by its own hash)"
has "$S6O" "  ok   the control: run as a plain function, the same lines give no client for \"both keys set\" — that case fails them" "S59: the plain-function form fails 'both keys set'"
s6copy() {  # $1 id, $2 what, then anchor/replacement pairs on a copy of the reader: s6cases.php must fail on it
  local id="$1" what="$2"; shift 2; local f="$SB/c-$id.php"; cp "$READ" "$f"
  edit "$f" "$@" || { bad "$id: the copy could not be made"; return; }
  local o; o="$(php -d display_errors=stderr "$HERE/s6cases.php" "$f" "$P/lib/WaAutoReplyService.php" "$P/lib/CrmApiClient.php" 2>&1)"
  if [ $? -ne 0 ] && grep -qE '^s6: [0-9]+ ok, [1-9][0-9]* failed$' <<< "$o"; then ok "$id caught ($what)"; else bad "$id NOT caught ($what)" "$(tail -3 <<< "$o")"; fi
}
s6copy C1 "one ?? dropped" "            \$url = trim(\$this->config['crm_base_url'] ?? \$this->config['ucrm_base_url'] ?? '');
            \$key" "            \$url = trim(\$this->config['crm_base_url'] ?? '');
            \$key"
s6copy C2 "trim dropped" "            \$url = trim(\$this->config['crm_base_url'] ?? \$this->config['ucrm_base_url'] ?? '');
            \$key" "            \$url = (\$this->config['crm_base_url'] ?? \$this->config['ucrm_base_url'] ?? '');
            \$key"
s6copy C3 "run without its strict_types declare" 'eval("declare(strict_types=1);\nfinal class SprS6Probe' 'eval("final class SprS6Probe'
s6copy C4 "run as a plain function" "    \$c = spr_s6_class();
    \$p = new \$c();
    \$p->config = \$config;
    \$p->build();
    return \$p->crm instanceof \\CrmApiClient;" "    static \$f = null;
    if (\$f === null) { eval('function spr_s6_plain(array \$config) { \$crm = null; try {' . \"\\n\" . SPR_S6_LINES . \"\\n\" . '} catch (\\Throwable \$e) {} return \$crm; }'); \$f = 1; }
    return spr_s6_plain(\$config) instanceof \\CrmApiClient;"

scen S60 "no client in the sample: no number, no full list" 5
build quiet b-fail; run_wrap "$WRAP"; build
has "$OUT" "  N-SP2: INDETERMINATE (no client in the sample)" "S60: N-SP2 INDETERMINATE"
has "$OUT" "  N-SP3: INDETERMINATE (no client in the sample)" "S60: N-SP3 INDETERMINATE"
has "$OUT" "  N-SP4: INDETERMINATE (no client in the sample)" "S60: N-SP4 INDETERMINATE"
check "$(grep -c '  INDETERMINATE — no client in the sample' <<< "$OUT")" 3 "S60: said under each of the three"
check "$RC" 3 "S60: exit 3"

scen S61 "the private file cannot be made (a probe copy: its folder put where nobody can make one)" 7
mkcopy S61 php "    \$pdir = \$tmp . '/sp-private-' . \$token;" "    \$pdir = '/proc/sp-private-' . \$token;" && run_wrap "$W"
has "$OUT" "  the application and uCRM client ids: NOT WRITTEN — the private file could not be made" "S61: said"
has "$OUT" "  INDETERMINATE — the private file of ids could not be written: the owner cannot check the clients by hand" "S61: INDETERMINATE"
has "$OUT" "— INDETERMINATE (the private file)" "S61: for the owner"
has "$OUT" "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HANDNW} — INDETERMINATE (the private file)" "S61: the instruction: by hand, the readings run again for the ids"
hasnt "$OUT" "by hand in uCRM, from the private file" "S61: never \"from the private file\" when none was written"
check "$(ls "$SB/logs/"services-path-readings-*-ids.txt 2>/dev/null | wc -l)" 0 "S61: no private file"
check "$RC" 3 "S61: exit 3"

scen S62 "one (c) answer failing: N-SP4 PARTIAL" 6
build c500; run_wrap "$WRAP"; build
check "$(grep -cxF -- "  (c) by code: statuses[] honoured in every answer read; 1 not read (at 9: HTTP 500 ×1)" <<< "$OUT")" 1 "S62: (c) not read, counted by code and kind, exactly"
has "$OUT" "  PARTIAL — 1 (c) or (d) answer(s) not had" "S62: PARTIAL"
has "$OUT" "  N-SP4: PARTIAL — missing none; cut 0;" "S62: for the owner, PARTIAL, never CLEAN"
has "$OUT" "$N3CLEAN" "S62: N-SP3 unaffected"
check "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HSLNENL}${N6NLS}" <<< "$OUT")" 1 "S62: N-SP6: N-SP4 PARTIAL, so \"none live\" among the words to check, and the line says why, exactly"
check "$RC" 3 "S62: exit 3"

# ── N-SP4 and N-SP7: the review's cases ──────────────────────────────────────────────────────────────────────────────
scen S63 "a code no sampled client holds (6012's code 0, left out of the full list, asked by code with a string clientId)" 4
build x0 hidden0str; run_wrap "$WRAP"; build
has "$OUT" "  the full list LEAVES OUT code(s) 0: asked by code, uCRM holds a service at each" "S63: found by asking"
has "$OUT" "$ADDED" "S63: no client added for it (its clientId not an integer)"
has "$OUT" "  INDETERMINATE — no control at code(s) 0" "S63: no control: INDETERMINATE"
check "$RC" 3 "S63: exit 3"

scen S64 "a row left out of both (a) and the full list, (c) holding it" 5
build omit5both; run_wrap "$WRAP"; build
has "$OUT" "  missing, by code (clients whose (a) lacks a row (b) or (c) holds): 5: 1" "S64: missing, found through (c)"
has "$OUT" "  NOT CLEAN — code(s) missing: 5: 1; cut: 0 (a result)" "S64: NOT CLEAN"
hasnt "$OUT" "no control at code(s) 5" "S64: a missing code needs no control"
has "$OUT" "  N-SP4: NOT CLEAN — missing 5: 1; cut 0;" "S64: for the owner"
check "$RC" 0 "S64: exit 0 (a result)"

scen S65 "no live service anywhere, nor any at a code other than 2 or 5 (6006's code 6 at 5)" 6
build nolive six5; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — the control: no client with a live service" "S65: the control"
has "$OUT" "$Q31" "S65: Q3 (1)"
has "$OUT" "$CTLN" "S65: N-SP7's control, said: does not hold (no live service)"
check "$(grep -c '^  N-SP4: CLEAN — ' <<< "$OUT")" 1 "S65: N-SP4 CLEAN (the control: \"none live\" then needs no check)"
check "$(grep -cxF "  N-SP6: none live: 6 of 6 cancellation(s)${N6NONE}" <<< "$OUT")" 1 "S65: none live alone, every row read, the file written: nothing to check by hand, said"
check "$RC" 3 "S65: exit 3"

scen S66 "a live code the full list leaves out and asking fails" 9
build lead3 hidden3 probe500k3; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — live code(s) 3 not settled by asking: the full services list does not show them" "S66: not settled"
has "$OUT" "  INDETERMINATE — the full services list leaves out live code(s) 3" "S66: seen in the lead's own answer"
has "$OUT" "$Q31" "S66: Q3 (1), never (2)"
has "$OUT" "  N-SP7: INDETERMINATE (" "S66: for the owner"
check "$RC" 3 "S66: exit 3"
build hidden3 probe500k3 nochat404; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — live code(s) 3 not settled by asking: the full services list does not show them" "S66: no sampled holder: not settled, alone"
hasnt "$OUT" "  INDETERMINATE — the full services list leaves out live code(s) 3" "S66: nothing seen"
has "$OUT" "$Q31" "S66: Q3 (1)"
check "$RC" 3 "S66: exit 3"

scen S67 "a live code asked by code says none; a client's own answer holds it" 4
build hidden3 probe-empty3; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — the full services list leaves out live code(s) 3" "S67: N-SP7"
has "$OUT" "  INDETERMINATE — asked by code, uCRM said none exists at 3, yet an answer holds a service there" "S67: N-SP4"
has "$OUT" "$Q31" "S67: Q3 (1)"
check "$RC" 3 "S67: exit 3"

scen S68 "a live row the full list lacks, its code still shown" 3
build bomit6001; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — the full services list lacks live service row(s) a sampled client's own answer holds, at code(s) 1" "S68: N-SP7"
has "$OUT" "$Q31" "S68: Q3 (1)"
check "$RC" 3 "S68: exit 3"

scen S69 "--after: an installed rule that drops code 5: N-SP4 judged on the installed read" 5
cp "$BUILDLIB" "$SB/lib-drop5.php"; edit "$SB/lib-drop5.php" "        return UcrmServicesResult::read(\$answer);" "        return UcrmServicesResult::read(array_values(array_filter(\$answer, fn(\$r) => \$r['status'] !== 5)));"
instlib "$SB/lib-drop5.php"; run_wrap "$WRAP" --after; uninstlib
check "$(grep -cxF -- "  --after: this script's copy and the installed UcrmClientServices::read, on ok(), why() and (when both read) rows(): 10 agree; DIFFER on 1: copy \"read\", installed \"read\" (their rows differ): 1" <<< "$OUT")" 1 "S69: the rows differ, and the key says so, exactly (round 21)"
has "$OUT" "  --after: (a) is judged on the installed UcrmClientServices::read" "S69: said"
has "$OUT" "  missing, by code (clients whose (a) lacks a row (b) or (c) holds): 5: 1" "S69: the installed read's missing row"
has "$OUT" "  INDETERMINATE — --after: the copy and the installed read differ on 1 client(s)" "S69: N-SP4 INDETERMINATE"
check "$RC" 3 "S69: exit 3"

# ── the sample, as N-SU6 draws it ────────────────────────────────────────────────────────────────────────────────────
SETAPART="  set apart, as N-SU6 sets them apart: a staff member's number: 1 · line sales-7 (paused): 1 · on the assistant-off list: 1 · only photos, videos, stickers, documents or voice notes: 1 · the accounts line (N-SU6 reads sales and support only): 1"
WHO500="  who each number is (DishNetTools::identifyCustomerByPhone): one client: 6 · one client, its record not read: 1 · several clients: 1 · no client: 1"
scen S70 "the lines and numbers set apart (the registry on, a paused line, the assistant-off list, a colleague, a photo, the accounts line, a line of no role)" 7
build apart; run_wrap "$WRAP"; build
has "$OUT" "  16 chat(s) with a message from the customer; on other lines, not a WhatsApp role and not read (other: 1)" "S70: the chats"
has "$OUT" "$SETAPART" "S70: each set apart, named"
has "$OUT" "  9 number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); 9 read (the most recent 100 at most)" "S70: the numbers read"
has "$OUT" "$WHO" "S70: who each number is: none of the six looked up"
has "$OUT" "  7 distinct client(s) from the chats" "S70: the chats' clients"
check "$(gets)" 177 "S70: 177 GETs, as without them"
check "$RC" 0 "S70: exit 0"

scen S71 "a client found whose record is not read (500), and one uCRM no longer has (404)" 10
build rec500; run_wrap "$WRAP"
has "$OUT" "$WHO500" "S71: counted apart"
has "$OUT" "  PARTIAL — 1 client(s) found whose record could not be read: not in the sample, as N-SU6 leaves them out" "S71: PARTIAL"
# the number lost to the sample is lost to N-SP3 and N-SP4 too: PARTIAL, never CLEAN over a sample with a hole (F3)
has "$OUT" "  N-SP3: PARTIAL — read: 10; control 9 client(s) holding a service (the sample lost 1 number(s))" "S71: N-SP3 PARTIAL for the owner"
has "$OUT" "  N-SP4: PARTIAL — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 4${N4NOTE} — PARTIAL (the sample lost 1 number(s))" "S71: N-SP4 PARTIAL for the owner"
has "$OUT" "  6 distinct client(s) from the chats" "S71: not sampled from its chat"
check "$RC" 3 "S71: exit 3"
build rec404; run_wrap "$WRAP"; build
has "$OUT" "$WHO" "S71: a 404 is an answer: the index row kept"
has "$OUT" "  of the clients: 1 that uCRM no longer has (404): sampled from the client index row, as the worker keeps it" "S71: said"
has "$OUT" "  7 distinct client(s) from the chats" "S71: sampled"
check "$RC" 0 "S71: exit 0"

# ── round 2 of the review: N-SP7 over rows it could not read, the sample's losses, the lines set apart ────────────────
scen S78 "a lead's live service in a row the full services list gives unreadably, and a lead the client list gives unreadably: never Q3 (2)" 11
build leadlive nochat405; run_wrap "$WRAP"
has "$OUT" "  uCRM leads holding a live service: 1" "S78: the control: the lead's live service counted where the full list reads it"
has "$OUT" "$Q31" "S78: the control: Q3 (1)"
build leadlive bstrlead nochat405; run_wrap "$WRAP"
has "$OUT" "  14 service row(s) read, to the list's end; by code: 1: 6 · 2: 2 · 3: 1 · 4: 1 · 5: 1 · 6: 1 · 7: 1; 1 row(s) with no integer clientId, id or status, not counted" "S78: the row counted apart"
has "$OUT" "  INDETERMINATE — 1 row(s) of the full services list could not be read (no integer clientId, id or status): a live service there is not counted" "S78: N-SP7 INDETERMINATE"
has "$OUT" "$Q31" "S78: Q3 (1), never (2) on a count of 0 that left the row out"
check "$RC" 3 "S78: exit 3"
build leadlive lead2; run_wrap "$WRAP"
has "$OUT" "  uCRM leads holding a live service: 1" "S78: the control: with a second lead, the first's live service counted"
build leadlive clodd lead2; run_wrap "$WRAP"; build
has "$OUT" "  11 client(s) read, to the list's end; 1 row(s) with no integer id, not counted; isLead true: 1; isLead absent: 0; clients with a live service (the full services list): 8" "S78: the client row counted apart"
has "$OUT" "  INDETERMINATE — 1 row(s) of the client list could not be read (no integer id): not counted from the list (a client with a live service among them is read from its own record, above)" "S78: N-SP7 INDETERMINATE"
has "$OUT" "$Q31" "S78: Q3 (1), never (2) with the lead's row unread"
check "$RC" 3 "S78: exit 3"

scen S79 "a sampled client whose own answer was not read ((a) failing, or (c) failing at a live code): never Q3 (2)" 7
build a500; run_wrap "$WRAP"
has "$OUT" "  INDETERMINATE — 1 sampled client(s) whose own answer could not be read ((a), or (c) at a live code): the full services list is not checked against them" "S79: (a) failing: N-SP7 INDETERMINATE"
has "$OUT" "$Q31" "S79: (a) failing: Q3 (1)"
build c500k1; run_wrap "$WRAP"
has "$OUT" "  INDETERMINATE — 1 sampled client(s) whose own answer could not be read ((a), or (c) at a live code): the full services list is not checked against them" "S79: (c) failing at code 1: N-SP7 INDETERMINATE"
has "$OUT" "$Q31" "S79: (c) failing at code 1: Q3 (1)"
check "$RC" 3 "S79: exit 3"
build c500; run_wrap "$WRAP"; build
hasnt "$OUT" "sampled client(s) whose own answer could not be read" "S79: the control: (c) failing at code 9, not a live code: not counted"
has "$OUT" "$Q32" "S79: the control: Q3 (2)"

scen S80 "a client found whose record is a 2xx with no id (not JSON, or JSON without one): PARTIAL, exit 3" 9
build recnojson; run_wrap "$WRAP"
has "$OUT" "$WHONOID" "S80: not JSON: counted apart"
has "$OUT" "  PARTIAL — 1 client(s) found whose record gave no id (a 2xx that is not JSON, or a record without an id): not in the sample, as N-SU6 leaves them out" "S80: not JSON: PARTIAL"
has "$OUT" "  the sample: 9 of 9 number(s) read, 6 client(s) from the chats — PARTIAL (1 record(s) without an id)" "S80: not JSON: for the owner"
has "$OUT" "  N-SP3: PARTIAL — read: 10; control 9 client(s) holding a service (the sample lost 1 number(s))" "S80: not JSON: N-SP3 PARTIAL"
check "$RC" 3 "S80: not JSON: exit 3"
build recnoid; run_wrap "$WRAP"; build
has "$OUT" "$WHONOID" "S80: no id: counted apart"
has "$OUT" "  PARTIAL — 1 client(s) found whose record gave no id (a 2xx that is not JSON, or a record without an id): not in the sample, as N-SU6 leaves them out" "S80: no id: PARTIAL"
has "$OUT" "  N-SP4: PARTIAL — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 4${N4NOTE} — PARTIAL (the sample lost 1 number(s))" "S80: no id: N-SP4 PARTIAL"
check "$RC" 3 "S80: no id: exit 3"

scen S81 "more than 500 clients, the client list's second page failing: INDETERMINATE, never Q3 (2)" 6
build bigcl; run_wrap "$WRAP"
has "$OUT" "  612 client(s) read, to the list's end; isLead true: 1; isLead absent: 1; clients with a live service (the full services list): 7" "S81: the control: both pages read"
has "$OUT" "$Q32" "S81: the control: Q3 (2)"
build bigcl cl2fail; run_wrap "$WRAP"; build
has "$OUT" "  500 client(s) read; isLead true: 1; isLead absent: 1; clients with a live service (the full services list): 7" "S81: one page read, not to the list's end"
has "$OUT" "  INDETERMINATE — the client list is incomplete: page 2: HTTP 500" "S81: N-SP7 INDETERMINATE"
has "$OUT" "$Q31" "S81: Q3 (1)"
check "$RC" 3 "S81: exit 3"

scen S82 "a live row the full list and the client's own (a) both lack, which (c) gives: INDETERMINATE through (c)" 7
build bomit6001 aomit6001; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — the full services list lacks live service row(s) a sampled client's own answer holds, at code(s) 1" "S82: N-SP7 INDETERMINATE"
has "$OUT" "$Q31" "S82: Q3 (1)"
has "$OUT" "  N-SP4: NOT CLEAN — missing 1: 1; cut 0;" "S82: N-SP4 sees the row (a) lacks"
check "$(grep -cxF -- "$(printf 'none live\tapplication 4101\tclient 6001\tcancelled 2026-12\tend_service')" "$PRIVF" 2>/dev/null)" 1 "S82: 6001's cancellation reads none live in the private file, its live row left out of (a)"
check "$(grep -cxF -- "  N-SP6: still live: 1 · not ended: 1 · none live: 4 of 6 cancellation(s)${N6HSLNENL}${N6NLS}" <<< "$OUT")" 1 "S82: N-SP6: \"none live\" among the words to check (N-SP4 not CLEAN), and the line says why, exactly"
hasnt "$OUT" "$N6NONE" "S82: never \"nothing to check by hand\""
check "$RC" 3 "S82: exit 3"

scen S83 "a line that is active with the assistant off (ai_enabled 0): set apart, named" 3
build apart aioff; run_wrap "$WRAP"; build
has "$OUT" "  set apart, as N-SU6 sets them apart: a staff member's number: 1 · line sales-7 (the assistant is off there): 1 · on the assistant-off list: 1 · only photos, videos, stickers, documents or voice notes: 1 · the accounts line (N-SU6 reads sales and support only): 1" "S83: named"
has "$OUT" "$WHO" "S83: who each number is: not looked up"
check "$RC" 0 "S83: exit 0"

scen S84 "the channel registry's flag off with its table there (a paused line, a paused department): nothing set apart by it" 6
build apart salespaused; run_wrap "$WRAP"
has "$OUT" "  set apart, as N-SU6 sets them apart: line sales (paused): 11 · line sales-7 (paused): 1 · the accounts line (N-SU6 reads sales and support only): 1" "S84: the control: the registry on, the paused department and line set apart"
build apart regoff salespaused; run_wrap "$WRAP"; build
has "$OUT" "  16 chat(s) with a message from the customer; on other lines, not a WhatsApp role and not read (other: 1 · sales-7: 1)" "S84: sales-7 a line of no role, as without the registry"
has "$OUT" "  set apart, as N-SU6 sets them apart: a staff member's number: 1 · on the assistant-off list: 1 · only photos, videos, stickers, documents or voice notes: 1 · the accounts line (N-SU6 reads sales and support only): 1" "S84: no line set apart by the registry"
has "$OUT" "  9 number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); 9 read (the most recent 100 at most)" "S84: the sales line read"
has "$OUT" "$WHO" "S84: who each number is"
check "$RC" 0 "S84: exit 0"

# ── the wrapper: refusals, the private file, docker's own exits, Ctrl-C ───────────────────────────────────────────────
scen S72 "the container not there, docker missing, the installed plugin incomplete: refused, no log" 12
CONT=nosuch run_wrap "$WRAP"
check "$RC" 1 "S72: no such container: refused"
has "$OUT" "no installed plugin with lib/CrmApiClient.php at $P in the 'nosuch' container" "S72: the reason"
check "$(grep -c '' "$SB/docker.log"):$(grep -c '^exec nosuch test -f ' "$SB/docker.log")" "1:1" "S72: docker asked once, to test a file, and nothing else"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S72: no log made"
mkdir -p "$SB/nodocker"; ln -sf "$(command -v dirname)" "$SB/nodocker/dirname"; rm -f "$SB/logs/"services-path-readings-*; : > "$SB/docker.log"
OUT="$(PATH="$SB/nodocker" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" DNB_SP_TMP="$SB/ctmp" "$(command -v bash)" "$WRAP" 2>&1 </dev/null)"; RC=$?; LOGT=""; privrec
check "$RC" 1 "S72: no docker: refused"
has "$OUT" "docker is not available here" "S72: the reason"
check "$(grep -c '' "$SB/docker.log")" 0 "S72: no docker of any kind run"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S72: no log made"
mv "$P/lib/PluginConfig.php" "$SB/pc.keep"; run_wrap "$WRAP"; mv "$SB/pc.keep" "$P/lib/PluginConfig.php"
check "$RC" 1 "S72: no lib/PluginConfig.php: refused"
has "$OUT" "no installed plugin with lib/PluginConfig.php at" "S72: the reason"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S72: the reader never run"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S72: no log made"

scen S73 "whether the private file exists: the question failing, or answered no while it exists" 19
: > "$SB/dockerfail-ask"; run_wrap "$WRAP"; rm -f "$SB/dockerfail-ask"
has "$OUT" "== NOT CLEAN: whether N-SP6 wrote a private file could not be checked in the container: none was kept here — send the log ==" "S73: the question failing, said"
has "$OUT" "== NOT CLEAN: the container held 1 private folder(s) of ids whose file was not kept here: removed, unseen — send the log ==" "S73: the folder removed unseen, said"
check "$PRIVF" "" "S73: no private file"
check "$(leftover)" 0 "S73: the container's folder removed"
check "$RC" 3 "S73: exit 3"
hasnt "$OUT" "$PUANY" "S73: no --after: no NOT held from the wrapper, exit 3 notwithstanding"
check "$(tail -n 3 <<< "$LOGT")" "$(printf '%s\n\n%s' "$N6NK" "== exit 3 ==")" "S73: the question not answered: the ids not kept here, said just before == exit 3 =="
: > "$SB/dockerlie-ask"; run_wrap "$WRAP"; rm -f "$SB/dockerlie-ask"
hasnt "$OUT" "could not be checked in the container" "S73: answered no: nothing to say about the question"
has "$OUT" "== NOT CLEAN: the container held 1 private folder(s) of ids whose file was not kept here: removed, unseen — send the log ==" "S73: the after-sweep's count catches it"
check "$PRIVF" "" "S73: no private file"
check "$RC" 3 "S73: exit 3, never 0 with ids deleted unseen"
check "$(tail -n 3 <<< "$LOGT")" "$(printf '%s\n\n%s' "$N6NK" "== exit 3 ==")" "S73: answered no while the ids existed (removed, unseen): the not-kept line, just before == exit 3 =="
: > "$SB/dockerfail-ask"; instlib; run_wrap "$WRAP" --after; uninstlib; rm -f "$SB/dockerfail-ask"
has "$OUT" "== NOT CLEAN: whether N-SP6 wrote a private file could not be checked in the container: none was kept here — send the log ==" "S73: --after (no private file written): the question failing, said"
check "$RC" 3 "S73: --after: exit 3 by that alone (no folder for the after-sweep to find)"
hasnt "$OUT" "$N6NK" "S73: --after: no \"not kept here\" line (it writes no private file)"
check "$(lastowner)" "${PARTUP}${PARTUH}" "S73: --after: the owner block's last line, held only if the log's == exit N == line below reads == exit 0 =="
check "$(tail -n 4 <<< "$LOGT")" "$(printf '%s\n%s\n\n%s' "$NCASK" "$PUX3" "== exit 3 ==")" "S73: --after: the wrapper's NOT held (exit 3) after the NOT CLEAN line, just before the blank line and == exit 3 =="
check "$(grep -cF -- "$PUANY" <<< "$LOGT")" 1 "S73: --after: said once"
check "$(tail -n 6 <<< "$OUT" | head -n 4)" "$(printf '%s\n%s\n\n%s' "$NCASK" "$PUX3" "== exit 3 ==")" "S73: --after: on the terminal too, in the same place"

scen S74 "docker exec's own exit codes: the reader did not finish" 6
echo 137 > "$SB/dockerexit"; run_wrap "$WRAP"
has "$OUT" "== the reader did not finish: docker exec ended with exit 137 (the container, its php or a signal stopped it) — its readings are not all made ==" "S74: 137 said"
has "$OUT" "== exit 3 ==" "S74: exit 3 in the log"
check "$RC" 3 "S74: 137 is exit 3"
echo 1 > "$SB/dockerexit"; run_wrap "$WRAP"
has "$OUT" "== the reader did not finish: docker exec ended with exit 1 " "S74: 1 said"
check "$RC" 3 "S74: 1 is exit 3, never the wrapper's refusal"
echo 126 > "$SB/dockerexit"; run_wrap "$WRAP"; rm -f "$SB/dockerexit"
check "$RC" 3 "S74: 126 is exit 3"

scen S75 "Ctrl-C with the reader detached from the signal: stopped by its token, nothing written after" 7
: > "$SB/dockerdetach"; detachin "$WRAP"; trap_run; rm -f "$SB/dockerdetach"
check "$(standin_left)" gone "S75: the reader not alive once the wrapper ended"
check "$(leftover)" 0 "S75: nothing written in the container's /tmp after the wrapper ended"
has "$TRAPLOG" "TRAPMARK" "S75: the reader was running when the signal came"
hasnt "$TRAPLOG" "== done: stand-in" "S75: the reader never reached its end"
check "$(ls "$SB/logs/"services-path-readings-*-ids.txt 2>/dev/null | wc -l)" 0 "S75: no private file kept"
has "$TRAPLOG" "== after a signal: this run's reader in the container: stopped now · copy of the book in its /tmp: none there · private folder of ids in its /tmp: none there ==" "S75: the cleaning, said in the log"
check "$TRAPRC" 3 "S75: exit 3 (the readings cut short by the signal, however the shell saw it)"
ctclean

scen S76 "an installed rule giving a reason made of planted text and digits: never printed" 4
cp "$BUILDLIB" "$SB/lib-plant.php"; edit "$SB/lib-plant.php" "return UcrmServicesResult::refused('a row with no integer status');" "return UcrmServicesResult::refused('PLANT_WHY_STATUS 0700000488');"
instlib "$SB/lib-plant.php"; build strstatus; run_wrap "$WRAP" --after; build; uninstlib
has "$OUT" "installed \"another reason (not printed)\"" "S76: named as another reason"
check "$RC" 3 "S76: exit 3"
privacy "$OUT" "S76"
privacy "$LOGT" "S76 (the log)"

scen S77 "the private file kept only where the log names it (a probe copy that never prints the naming line)" 3
mkcopy S77 sh "        printf '\\n  N-SP6\\x27s private file (the application and uCRM client ids, %s line(s)): %s — mode 600. It is not the log: never send it or show it. Once the log is sent, open it on the server with:  less %s  (q closes it). Open only the lines that begin with a word the N-SP6 line under \"== for the owner ==\" asks to check (\"none live\" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under \"== for the owner ==\" at all (the reader did not finish), open nothing and keep the file until you are told: send the log. For each such line, open its client by the number after the word client (never the application\\x27s): with uCRM open in the browser, keep only https://, the server\\x27s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client\\x27s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading \"cancelled no date\", as one you cannot tell; and leave any you cannot tell. A service already Ended needs nothing, and on a Suspend only line neither does one that is not Active: count neither. Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then delete the file with:  rm %s\\n' \"\$N\" \"\$PRIV\" \"\$PRIV\" \"\$PRIV\"" "        :" && run_wrap "$W"
check "$(ls "$SB/logs/"services-path-readings-*-ids.txt* 2>/dev/null | wc -l)" 0 "S77: not named, so not kept (nor a part file)"
check "$(leftover)" 0 "S77: the container's folder removed"
check "$RC" 0 "S77: exit 0 (the copy was made; only its naming line is missing)"

# ── round 2 of the review: the wrapper's signals, its cleaning, the private file's shape, one run at a time ───────────
scen S85 "a second Ctrl-C while the cleaning runs: ignored, the reader found stopped, the copy removed, exit 3" 7
: > "$SB/dockerslow-stop"; trapin "$WRAP"; TRAPAGAIN=1 trap_run; rm -f "$SB/dockerslow-stop"
check "$(leftover)" 0 "S85: the copy removed"
has "$TRAPLOG" "== after a signal: this run's reader in the container: not running (it had ended, or had not started) · copy of the book in its /tmp: 1 removed · private folder of ids in its /tmp: none there ==" "S85: the cleaning, said in the log"
has "$TRAPLOG" "$INTL" "S85: interrupted, said in the log"
hasnt "$TRAPLOG$TRAPOUT" "$PUANY" "S85: no --after: no NOT held from the wrapper"
hasnt "$TRAPLOG" "== done: stand-in" "S85: the reader was stopped before its end"
has "$TRAPOUT" "== interrupted: the readings were stopped by a signal — the log is incomplete ==" "S85: said on the terminal"
check "$TRAPRC" 3 "S85: exit 3, never 130"

scen S86 "a TERM to the wrapper alone: the readings finish, then it is taken" 5
termin "$WRAP"; TRAPSIG=TERM TRAPWHO=main trap_run
has "$TRAPLOG" "== done: stand-in ==" "S86: the reader reached its end"
has "$TRAPLOG" "== exit 0 ==" "S86: the readings' own end reached"
has "$TRAPLOG" "$NOTETERM" "S86: said: taken once the readings had ended, the log whole and its == exit N == line standing"
has "$TRAPLOG" "== after a signal: this run's reader in the container: not running (it had ended, or had not started) · copy of the book in its /tmp: none there · private folder of ids in its /tmp: none there ==" "S86: the cleaning, said"
check "$TRAPRC" 0 "S86: exit 0: every reading the stand-in makes was made"

scen S87 "the reader not stopped (the stop refused its signals): said NO, exit 3" 3
: > "$SB/dockerdetach"; : > "$SB/dockerstop-as"; detachin "$WRAP"; trap_run; rm -f "$SB/dockerdetach" "$SB/dockerstop-as"
has "$TRAPLOG" "this run's reader in the container: NO (1 process(es) of this run still running)" "S87: said"
check "$(standin_left)" alive "S87: indeed still running (the harness ends it)"
check "$TRAPRC" 3 "S87: exit 3"
ctclean

scen S88 "the stop hanging: given up after 20 s, said NOT KNOWN" 4
: > "$SB/dockerhang-stop"; trapin "$WRAP"; T0="$(date +%s)"; trap_run; T1="$(date +%s)"; rm -f "$SB/dockerhang-stop"
has "$TRAPLOG" "this run's reader in the container: NOT KNOWN (the container could not be asked)" "S88: said"
check "$([ $((T1 - T0)) -lt 28 ] && echo bounded || echo "$((T1 - T0)) s")" bounded "S88: the call given up (the run ended within 28 s; the call hangs 30 s)"
check "$(leftover)" 0 "S88: the sweeps after it still ran"
check "$TRAPRC" 3 "S88: exit 3"

scen S89 "N-SP6's private folder made first by another user, its file a link to the book: not copied" 6
: > "$SB/plantlink"; run_wrap "$WRAP"; rm -f "$SB/plantlink"
has "$OUT" "== NOT CLEAN: N-SP6's private file is not a regular file of the book's owner of at most 1 MiB in a folder of the owner's of mode 700 (something else made it, or it is too large): not copied, none was kept here — send the log ==" "S89: said"
check "$(ls "$SB/logs/"services-path-readings-*-ids.txt* 2>/dev/null | wc -l)" 0 "S89: nothing kept here"
has "$OUT" "== NOT CLEAN: a private folder of ids may remain in the container's $SB/ctmp (1 folder(s) could not be removed) — send the log ==" "S89: the planted folder, not the owner's, cannot be removed: said"
has "$LOGT" "is not a regular file of the book's owner" "S89: in the log too"
check "$(tail -n 3 <<< "$LOGT")" "$(printf '%s\n\n%s' "$N6NK" "== exit 3 ==")" "S89: answered odd: the not-kept line, just before == exit 3 =="
check "$RC" 3 "S89: exit 3"
ctclean

scen S90 "N-SP6's private file over 1 MiB (a probe copy of the reader writing 1.2 MB): not copied" 3
mkcopy S90 php '    $body = implode("\n", $lines) . "\n";' '    $body = str_repeat("x\n", 600000);' && run_wrap "$W"
has "$OUT" "== NOT CLEAN: N-SP6's private file is not a regular file of the book's owner of at most 1 MiB in a folder of the owner's of mode 700 (something else made it, or it is too large): not copied, none was kept here — send the log ==" "S90: said"
check "$(ls "$SB/logs/"services-path-readings-*-ids.txt* 2>/dev/null | wc -l)" 0 "S90: nothing kept here"
check "$RC" 3 "S90: exit 3"

scen S91 "another run of this script under way here (it holds the lock): refused, no log" 4
lockhold; run_wrap "$WRAP"; lockfree
check "$RC" 1 "S91: refused"
has "$OUT" "another run of this script is under way here" "S91: the reason"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S91: no log made"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S91: the reader never run"

scen S92 "a reader of another run still running in the container: refused, no log" 4
shapehold; run_wrap "$WRAP"; shapefree
check "$RC" 1 "S92: refused"
has "$OUT" "a reader of another run of this script is still running in the 'ucrm' container" "S92: the reason"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S92: no log made"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S92: the reader never run"

scen S93 "that check failing (the container not answering it): refused, no log" 3
: > "$SB/dockerfail-pre"; run_wrap "$WRAP"; rm -f "$SB/dockerfail-pre"
check "$RC" 1 "S93: refused"
has "$OUT" "whether a reader of another run is still running in the 'ucrm' container could not be checked" "S93: the reason"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S93: no log made"

scen S94 "another run's folders in the container's /tmp beside this run's, after its first sweep: NOT CLEAN, exit 3" 5
: > "$SB/plantextra"; run_wrap "$WRAP"; rm -f "$SB/plantextra"
has "$OUT" "== NOT CLEAN: the container's $SB/ctmp held 2 folder(s) of one kind (copy of the book) after the reader, more than this run makes: another run's were removed, unseen — send the log ==" "S94: the copies, said"
hasnt "$OUT" "$BOOKNOTE" "S94: two copies of the book: no NOTE for this run's (the NOT CLEAN above says they were removed)"
has "$OUT" "== NOT CLEAN: the container's $SB/ctmp held 2 folder(s) of one kind (private folder of ids) after the reader, more than this run makes: another run's were removed, unseen — send the log ==" "S94: the private folders, said"
check "$(leftover)" 0 "S94: none left"
check "$RC" 3 "S94: exit 3"

scen S95 "Ctrl-C with a docker client that dies of SIGINT (S75's other form): interrupted, the reader stopped, exit 3" 4
: > "$SB/dockerdetach"; : > "$SB/dockerdie"; detachin "$WRAP"; trap_run; rm -f "$SB/dockerdetach" "$SB/dockerdie"
check "$(standin_left)" gone "S95: the reader not alive once the wrapper ended"
has "$TRAPLOG" "== interrupted: the readings were stopped by a signal (exit 130, INT)" "S95: interrupted, said"
has "$TRAPLOG" "== after a signal: this run's reader in the container: stopped now · copy of the book in its /tmp: none there · private folder of ids in its /tmp: none there ==" "S95: the cleaning, said"
check "$TRAPRC" 3 "S95: exit 3"
ctclean
# ── round 3 of the review ───────────────────────────────────────────────────────────────────────────────────────────
scen S96 "the sample NOT READ (no chat tables): N-SP3 and N-SP4 PARTIAL, never CLEAN; the last line names the sample" 8
build nochattables; run_wrap "$WRAP"; build
has "$OUT" "  NOT READ — the book has no wa_conversations or wa_messages table" "S96: the sample NOT READ"
has "$OUT" "  the sample: NOT READ (no chat tables)" "S96: for the owner"
has "$OUT" "  PARTIAL — the sample was not read to its end (above): the clients of the chats it did not reach are not read here" "S96: N-SP3 says why"
has "$OUT" "  N-SP3: PARTIAL — read: 7; control 7 client(s) holding a service (the sample not read)" "S96: N-SP3 PARTIAL for the owner, never CLEAN"
has "$OUT" "  PARTIAL — the sample was not read to its end (above): the clients of the chats it did not reach are not judged here" "S96: N-SP4 says why"
has "$OUT" "$N4SAMPLENR" "S96: N-SP4 PARTIAL for the owner, never CLEAN"
has "$OUT" "== done: 3 reading(s) NOT READ, PARTIAL or INDETERMINATE (the sample, N-SP3, N-SP4) — send the log ==" "S96: the last line names the sample"
check "$RC" 3 "S96: exit 3"

scen S97 "the sample stopping on an error (a probe copy: a throw at the third number): STOPPED, N-SP3 and N-SP4 PARTIAL" 7
mkcopy S97 php "        \$id = \$tools->identifyCustomerByPhone((string)\$ph);" "        if (\$read >= 3) throw new RuntimeException('probe'); \$id = \$tools->identifyCustomerByPhone((string)\$ph);" && run_wrap "$W"
has "$OUT" "  NOT READ — RuntimeException at line " "S97: the stop, where it happened"
has "$OUT" "  the sample: STOPPED (RuntimeException, above)" "S97: the sample STOPPED, for the owner"
has "$OUT" "  N-SP3: PARTIAL — read: 9; control 9 client(s) holding a service (the sample not read)" "S97: N-SP3 PARTIAL"
has "$OUT" "  N-SP4: PARTIAL — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 3${N4NOTE} — PARTIAL (the sample not read)" "S97: N-SP4 PARTIAL"
hasnt "$OUT" ": CLEAN — " "S97: nothing CLEAN"
has "$OUT" "== done: 3 reading(s) NOT READ, PARTIAL or INDETERMINATE (the sample, N-SP3, N-SP4) — send the log ==" "S97: the last line names the sample"
check "$RC" 3 "S97: exit 3"

scen S98 "the readings of each client stopping on an error at the third client (a probe copy): the nine after it counted" 7
mkcopy S98 php "        \$r = ['from' => \$from];" "        if (count(\$per) === 2) throw new RuntimeException('probe'); \$r = ['from' => \$from];" && run_wrap "$W"
has "$OUT" "  N-SP4: STOPPED (RuntimeException, above)" "S98: the stop, for the owner"
has "$OUT" "  PARTIAL — 9 client(s) not asked: the readings of each client stopped on an error (above)" "S98: N-SP2 counts them"
has "$OUT" "  N-SP2: HTTP 405: 2${N2OLD} — PARTIAL" "S98: N-SP2 PARTIAL (every answer a 405: the old path named, before PARTIAL)"
has "$OUT" "  PARTIAL — 9 client(s) not read: the readings of each client stopped on an error (above)" "S98: N-SP3 counts them"
has "$OUT" "  N-SP3: PARTIAL — read: 2; control 2 client(s) holding a service (9 client(s) not read: stopped on an error)" "S98: N-SP3 PARTIAL, never CLEAN"
has "$OUT" " — PARTIAL (9 client(s) not judged: stopped on an error)" "S98: N-SP4 PARTIAL"
check "$RC" 3 "S98: exit 3"

scen S99 "a code only a sampled client's (a) holds — the full list hides it, asked by code none, (c) empty: INDETERMINATE, and (round 19) N-SP4's none exists INDETERMINATE" 5
build hidden5 probe-empty5 cempty5; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — asked by code, uCRM said none exists at 5, yet an answer holds a service there" "S99: said"
check "$(grep -cxF -- "  none exists at: INDETERMINATE" <<< "$OUT")" 1 "S99: N-SP4: none exists INDETERMINATE (round 19: asking said none where an answer holds a service), exactly"
has "$OUT" "  N-SP4: INDETERMINATE — missing none; cut 0; codes that exist 1, 2, 3, 4, 6, 7; none exists at INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: asked by code, uCRM said none exists at 5, yet an answer holds a service there" "S99: for the owner"
hasnt "$OUT" "$N4CLEAN" "S99: never CLEAN"
check "$RC" 3 "S99: exit 3"

scen S100 "application rows whose data is not JSON (all; one; one, with no cancellation read): counted, N-SP6 INDETERMINATE" 11
build appsbad; run_wrap "$WRAP"; build
has "$OUT" "  the copy: integrity ok; kyc_applications holds 10 row(s): 0 application(s) of any status read (the control), 10 whose data is not a JSON object, not read" "S100: every row counted, none read"
has "$OUT" "  INDETERMINATE — 10 application row(s) whose data is not a JSON object: whether any is a cancellation to check is not known (never 0)" "S100: INDETERMINATE"
has "$OUT" "  N-SP6: INDETERMINATE (no application read: 10 row(s) whose data is not a JSON object)" "S100: for the owner, never none to check"
check "$RC" 3 "S100: exit 3"
build appsbad1; run_wrap "$WRAP"; build
has "$OUT" "  the copy: integrity ok; kyc_applications holds 10 row(s): 9 application(s) of any status read (the control), 1 whose data is not a JSON object, not read" "S100: one row counted, not read"
has "$OUT" "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HSLNE} — INDETERMINATE (1 application row(s) whose data is not a JSON object, not read)" "S100: the count a floor, for the owner"
check "$RC" 3 "S100: exit 3 (one row)"
build appsbad1 apps-none; run_wrap "$WRAP"; build
has "$OUT" "  cancelled with End service or Suspend only, with a uCRM client: none among the 9 read; 1 row(s) not read" "S100: none among those read, never none to check"
has "$OUT" "  N-SP6: INDETERMINATE (1 application row(s) whose data is not a JSON object; no cancellation among the 9 read)" "S100: for the owner"
hasnt "$OUT" "N-SP6: none to check" "S100: never none to check"
check "$RC" 3 "S100: exit 3 (none read)"

scen S101 "(d) with no result — its answers refused by the rule; statuses[]=1 ignored: INDETERMINATE, never CLEAN" 6
build dref; run_wrap "$WRAP"; build
has "$OUT" "  (d) status[]=1 against statuses[]=1: not telling (no row at another code): 1 · refused by the rule: 10" "S101: refused, counted"
has "$OUT" "  N-SP4: INDETERMINATE — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) not telling (no row at another code): 1 · refused by the rule: 10${N4NOTE} — INDETERMINATE: (d) answer(s) refused by the rule" "S101: INDETERMINATE (refused)"
check "$RC" 3 "S101: exit 3 (refused)"
build dsi; run_wrap "$WRAP"; build
has "$OUT" "  (d) status[]=1 against statuses[]=1: not telling (no row at another code): 5 · statuses[]=1 itself ignored: 6" "S101: ignored, counted"
has "$OUT" "  N-SP4: INDETERMINATE — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) not telling (no row at another code): 5 · statuses[]=1 itself ignored: 6${N4NOTE} — INDETERMINATE: (d): uCRM ignores statuses[]=1 with clientId" "S101: INDETERMINATE (ignored)"
check "$RC" 3 "S101: exit 3 (ignored)"

scen S102 "chat numbers of 9 and of 7 digits: the first looked up (one client), the second too short" 5
build nine shortnum; run_wrap "$WRAP"; build
has "$OUT" "$WHO9" "S102: one more client, one number too short"
has "$OUT" "  11 number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); 11 read (the most recent 100 at most)" "S102: both counted"
has "$OUT" "  8 distinct client(s) from the chats" "S102: the 9-digit number's client sampled"
has "$OUT" "  N-SP3: CLEAN — read: 12; control 11 client(s) holding a service" "S102: its client read"
check "$RC" 0 "S102: exit 0"

scen S103 "a (d) answer failing alone: N-SP4 PARTIAL" 4
build d500; run_wrap "$WRAP"; build
has "$OUT" "  (d) status[]=1 against statuses[]=1: ignored: 6 · not telling (no row at another code): 4 · not read: 1" "S103: counted"
has "$OUT" "  PARTIAL — 1 (c) or (d) answer(s) not had" "S103: PARTIAL"
has "$OUT" "  N-SP4: PARTIAL — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 4 · not read: 1${N4NOTE} — PARTIAL" "S103: for the owner, never CLEAN"
check "$RC" 3 "S103: exit 3"

scen S104 "a (c) answer refused by the rule: INDETERMINATE" 4
build crefk1; run_wrap "$WRAP"; build
has "$OUT" "  (c) by code: statuses[] honoured in every answer read; refused by the rule: a row with no integer status: 1" "S104: counted"
has "$OUT" "  INDETERMINATE — (c) answer(s) refused by the rule" "S104: INDETERMINATE"
has "$OUT" "  N-SP4: INDETERMINATE — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: (c) answer(s) refused by the rule" "S104: for the owner"
check "$RC" 3 "S104: exit 3"

scen S105 "no service anywhere: INDETERMINATE, no code exists anywhere; none exists INDETERMINATE (the probe form's control asked at no code)" 6
build nosvc; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — no code exists anywhere" "S105: said"
has "$OUT" "  N-SP4: INDETERMINATE — missing none; cut 0; codes that exist none; none exists at INDETERMINATE; (d) not telling (no row at another code): 7${N4NOTE} — INDETERMINATE: no code exists anywhere" "S105: N-SP4 for the owner"
check "$(grep -cxF -- "  asked by code, none exists at: 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 (INDETERMINATE: the probe form's control was shown at no code)" <<< "$OUT")" 1 "S105: (b)'s none exists INDETERMINATE (the probe form's control asked at no code), exactly"
has "$OUT" "  N-SP3: INDETERMINATE — read: 7; control 0 client(s) holding a service" "S105: N-SP3 for the owner"
check "$(grep -cxF -- "$N4CTL0" <<< "$OUT")" 0 "S105: never the control shown at no code where no code exists anywhere, exactly absent"
check "$RC" 3 "S105: exit 3"

scen S106 "the container's own tools not answering (its tr passing NULs through; the check itself failing): refused, no log" 8
: > "$SB/dockerbrokentr"; run_wrap "$WRAP"; rm -f "$SB/dockerbrokentr"
check "$RC" 1 "S106: refused (a tr passing NULs through)"
has "$OUT" "the tools this script needs in the 'ucrm' container (tr, head -c, wc, stat -c, sed, kill) could not be run there, or did not answer as expected" "S106: the reason (tr)"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S106: no log made (tr)"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S106: the reader never run (tr)"
: > "$SB/dockerfail-probe"; run_wrap "$WRAP"; rm -f "$SB/dockerfail-probe"
check "$RC" 1 "S106: refused (the check failing)"
has "$OUT" "the tools this script needs in the 'ucrm' container (tr, head -c, wc, stat -c, sed, kill) could not be run there, or did not answer as expected" "S106: the reason (the check failing)"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S106: no log made (the check failing)"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S106: the reader never run (the check failing)"

scen S107 "the check for another run's reader unable to read the container's processes: refused, never readers 0 — beside such a reader too" 6
: > "$SB/dockerbrokentr-pre"; run_wrap "$WRAP"
check "$RC" 1 "S107: refused"
has "$OUT" "whether a reader of another run is still running in the 'ucrm' container could not be checked" "S107: the reason"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S107: no log made"
shapehold; run_wrap "$WRAP"; shapefree; rm -f "$SB/dockerbrokentr-pre"
check "$RC" 1 "S107: refused beside such a reader"
has "$OUT" "whether a reader of another run is still running in the 'ucrm' container could not be checked" "S107: the reason beside such a reader"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S107: the reader never run"

scen S108 "the stop unable to read the container's processes, after a Ctrl-C with the reader detached: NOT KNOWN, never \"not running\" or \"stopped now\"" 5
: > "$SB/dockerdetach"; : > "$SB/dockerbrokentr-stop"; detachin "$WRAP"; trap_run; rm -f "$SB/dockerdetach" "$SB/dockerbrokentr-stop"
has "$TRAPLOG" "== after a signal: this run's reader in the container: NOT KNOWN (the container could not read its own processes: none was checked) · " "S108: said"
hasnt "$TRAPLOG" "this run's reader in the container: not running" "S108: never \"not running\" (a blind count is no count)"
hasnt "$TRAPLOG" "this run's reader in the container: stopped now" "S108: never \"stopped now\""
check "$(standin_left)" alive "S108: the reader was still running (the harness stops it)"
check "$TRAPRC" 3 "S108: exit 3"
ctclean

# ── Round 4 of the review (the mutation sweep): each scenario below holds lines a weakened copy found unasserted ────
PFSL="== NOT CLEAN: N-SP6's private file is not a regular file of the book's owner of at most 1 MiB in a folder of the owner's of mode 700 (something else made it, or it is too large): not copied, none was kept here — send the log =="
scen S109 "N-SP6's private file with one of its conditions broken at a time (a link in the owner's folder of mode 700; the owner's folder of mode 755; a file of another user's): not copied, nothing kept" 12
for k in plantfl plantdm plantfo; do
  : > "$SB/$k"; run_wrap "$WRAP"; rm -f "${SB:?}/${k:?}"
  has "$OUT" "$PFSL" "S109 ($k): said"
  check "$(ls "$SB/logs/"services-path-readings-*-ids.txt* 2>/dev/null | wc -l)" 0 "S109 ($k): nothing kept here"
  check "$(leftover)" 0 "S109 ($k): the folder removed"
  check "$RC" 3 "S109 ($k): exit 3"
  ctclean
done

scen S110 "the log file unable to be made (a folder where each of the next stamps' logs would be): refused, nothing run" 4
rm -f "${SB:?}/logs/"services-path-readings-*; for i in $(seq 0 20); do mkdir -p "$SB/logs/services-path-readings-$(date -u -d "@$(( $(date +%s) + i ))" +%Y%m%dT%H%M%SZ).log"; done
run_wrap "$WRAP" 2>/dev/null
find "$SB/logs" -mindepth 1 -maxdepth 1 -type d -name 'services-path-readings-*.log' -exec rmdir {} +
check "$RC" 1 "S110: refused"
has "$OUT" "services-path-readings: REFUSED — the log file $SB/logs/services-path-readings-" "S110: the reason"
has "$OUT" ".log could not be made. Nothing was changed." "S110: the reason's end"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S110: the reader never run"

scen S111 "the copy of N-SP6's private file cut short (3 bytes of it): not kept" 5
: > "$SB/dockertrunc-head"; run_wrap "$WRAP"; rm -f "${SB:?}/dockertrunc-head"
has "$OUT" "== NOT CLEAN: N-SP6's private file could not be copied out of the container: none was kept here — send the log ==" "S111: said"
check "$(ls "$SB/logs/"services-path-readings-*-ids.txt* 2>/dev/null | wc -l)" 0 "S111: nothing kept here (no part file either)"
check "$(leftover)" 0 "S111: the folder removed"
check "$RC" 3 "S111: exit 3"
check "$(grep -cE '^exec -u 1000:1000 ucrm head -c 1048576 ' "$SB/docker.log")" 1 "S111: copied with head -c 1048576 (never more than 1 MiB), once"
ctclean

scen S112 "six refusals before anything is made, each its own: a relative DNB_SP_TMP; the wrapper alone; no book at ucrm.json's data directory; the book's owner unreadable; the log folder a file; the lock file a folder" 18
TMPD=rel run_wrap "$WRAP"
check "$RC" 1 "S112: a relative DNB_SP_TMP: refused"
has "$OUT" "services-path-readings: REFUSED — DNB_SP_TMP must be an absolute path. Nothing was changed." "S112: its reason"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S112: no log made (DNB_SP_TMP)"
mkdir -p "$SB/w-alone"; cp "$WRAP" "$SB/w-alone/"; run_wrap "$SB/w-alone/services-path-readings.sh"
check "$RC" 1 "S112: the wrapper alone: refused"
has "$OUT" "services-path-readings: REFUSED — scripts/services-path-readings.php is missing beside this script. Nothing was changed." "S112: its reason"
check "$(grep -c '' "$SB/docker.log")" 0 "S112: no docker of any kind run (the wrapper alone)"
setmeta "\$u['pluginDataDir'] = '$D';"; mv "$D/plugin.sqlite3" "$SB/book.keep"; run_wrap "$WRAP"; mv "$SB/book.keep" "$D/plugin.sqlite3"; build
check "$RC" 1 "S112: no book at the data directory ucrm.json names: refused"
has "$OUT" "services-path-readings: REFUSED — no book at the data directory. Nothing was changed." "S112: its reason"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S112: no log made (no book)"
: > "$SB/dockerstat-odd"; run_wrap "$WRAP"; rm -f "${SB:?}/dockerstat-odd"
check "$RC" 1 "S112: the book's owner answered unknown:unknown: refused"
has "$OUT" "services-path-readings: REFUSED — the book's owner could not be read. Nothing was changed." "S112: its reason"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S112: no log made (the owner)"
mv "$SB/logs" "$SB/logs.keep"; : > "$SB/logs"; run_wrap "$WRAP" 2>/dev/null; rm -f "${SB:?}/logs"; mv "$SB/logs.keep" "$SB/logs"
check "$RC" 1 "S112: the log folder a file: refused"
has "$OUT" "services-path-readings: REFUSED — the log folder $SB/logs could not be made. Nothing was changed." "S112: its reason"
check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S112: the reader never run (the log folder)"
rm -f "${SB:?}/logs/.services-path-readings.lock"; mkdir "$SB/logs/.services-path-readings.lock"; run_wrap "$WRAP"; rmdir "$SB/logs/.services-path-readings.lock"
check "$RC" 1 "S112: the lock file a folder: refused"
has "$OUT" "services-path-readings: REFUSED — the lock file in $SB/logs could not be opened. Nothing was changed." "S112: its reason"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S112: no log made (the lock file)"

scen S113 "a host with no timeout, no flock, or no od (the token): refused, no log" 9
for t in timeout flock od; do pathwithout "$t"; done
PWO=timeout run_wrap "$WRAP"
check "$RC" 1 "S113: no timeout: refused"
has "$OUT" "services-path-readings: REFUSED — timeout is not available here (every call that cleans up is bounded by it). Nothing was changed." "S113: its reason"
check "$(grep -c '' "$SB/docker.log")" 0 "S113: no docker of any kind run (no timeout)"
PWO=flock run_wrap "$WRAP"
check "$RC" 1 "S113: no flock: refused"
has "$OUT" "services-path-readings: REFUSED — flock is not available here (it keeps a second run from starting beside this one). Nothing was changed." "S113: its reason"
check "$(grep -c '' "$SB/docker.log")" 0 "S113: no docker of any kind run (no flock)"
PWO=od run_wrap "$WRAP"
check "$RC" 1 "S113: no od: refused"
has "$OUT" "services-path-readings: REFUSED — no token could be made for this run. Nothing was changed." "S113: its reason"
check "$(ls "$SB/logs/"services-path-readings-*.log 2>/dev/null | wc -l)" 0 "S113: no log made (no od)"

TOOLSL="the tools this script needs in the 'ucrm' container (tr, head -c, wc, stat -c, sed, kill) could not be run there, or did not answer as expected"
scen S114 "the container's head, stat, sed or kill answering otherwise, in the check of its tools alone: refused, the reader never run" 12
for t in head stat sed kill; do
  echo "$t" > "$SB/dockerbroken-probe"; run_wrap "$WRAP"; rm -f "${SB:?}/dockerbroken-probe"
  check "$RC" 1 "S114: a broken $t: refused"
  has "$OUT" "$TOOLSL" "S114: the reason ($t)"
  check "$(grep -cE ' php .*-- ' "$SB/docker.log")" 0 "S114: the reader never run ($t)"
done

scen S115 "after a Ctrl-C: a reader that ignores TERM is killed; a container that cannot be asked, and a folder that cannot be removed, each said" 7
: > "$SB/dockerdetach"; termignin "$WRAP"; trap_run; rm -f "${SB:?}/dockerdetach"
has "$TRAPLOG" "== after a signal: this run's reader in the container: stopped now · " "S115: a reader ignoring TERM: stopped, said"
check "$(standin_left)" gone "S115: indeed gone (killed)"
check "$TRAPRC" 3 "S115: exit 3 (TERM ignored)"
ctclean
: > "$SB/dockerfail-sh"; termin "$WRAP"; TRAPSIG=TERM TRAPWHO=main trap_run; rm -f "${SB:?}/dockerfail-sh"
has "$TRAPLOG" "== after a signal: this run's reader in the container: NOT KNOWN (the container could not be asked) · copy of the book in its /tmp: NOT KNOWN (the container could not be asked) · private folder of ids in its /tmp: NOT KNOWN (the container could not be asked) ==" "S115: the container not asked: NOT KNOWN, each"
check "$TRAPRC" 3 "S115: exit 3 (not asked)"
ctclean
: > "$SB/plantlink"; termin "$WRAP"; TRAPSIG=TERM TRAPWHO=main trap_run; rm -f "${SB:?}/plantlink"
has "$TRAPLOG" "== after a signal: this run's reader in the container: not running (it had ended, or had not started) · copy of the book in its /tmp: none there · private folder of ids in its /tmp: 0 removed, 1 could NOT be removed ==" "S115: a folder that cannot be removed: said"
check "$TRAPRC" 3 "S115: exit 3 (a folder left)"
ctclean

scen S116 "the reader refusing its arguments, and whether it wrote a private file not asked: exit 2 kept, NOT CLEAN said" 4
mkcopy S116 sh '"$IN_CONTAINER" "$PDD" "$DAYS" "$AFTER" "$TOKEN" < "$READER"' '"$IN_CONTAINER" "$PDD" "31" "$AFTER" "$TOKEN" < "$READER"' && { : > "$SB/dockerfail-ask"; run_wrap "$W"; rm -f "${SB:?}/dockerfail-ask"; }
has "$OUT" "services-path-readings: give the plugin's root, its data directory, a number of days (1-30), 0 or 1 for --after, and the run's token" "S116: the reason"
has "$OUT" "== NOT CLEAN: whether N-SP6 wrote a private file could not be checked in the container: none was kept here — send the log ==" "S116: NOT CLEAN, said"
has "$OUT" "== exit 2 ==" "S116: in the log"
check "$RC" 2 "S116: exit 2 kept"
ctclean

# ── the reader, run alone (as the wrapper runs it in the container) ──
USAGE="services-path-readings: give the plugin's root, its data directory, a number of days (1-30), 0 or 1 for --after, and the run's token"
scen S117 "the reader alone, refusing each of its arguments: an empty data directory; --after 2; a token not of 12 hex; seven arguments; a root without lib/PluginConfig.php or lib/CrmApiClient.php — with its control" 20
rdalone "$P" "$D" 14 0 abcdef012345; ctclean
check "$RC" 0 "S117: the control: its arguments taken, exit 0"
has "$OUT" "== for the owner ==" "S117: the control: the owner's block"
for c in data after token seven pc crm; do
  rdcase "$c"
  check "$RC" 2 "S117 ($c): exit 2"
  has "$OUT" "$USAGE" "S117 ($c): the reason"
  hasnt "$OUT" "== for the owner ==" "S117 ($c): nothing read"
done

PCREAD='    public static function read(string $pluginRoot, string $dataDir): array
    {
'
scen S118 "the installed plugin's stops: PluginConfig::read throwing; NoAiList missing; --after with no rule (the reader alone); a rule with no read(); a uCRM client with a method the reader does not hold" 10
libedit PluginConfig.php "$PCREAD" "$PCREAD        throw new \\RuntimeException('probe');
" && run_wrap "$WRAP"; librestore
has "$OUT" "== the reader STOPPED: RuntimeException at line " "S118: PluginConfig::read throwing: the reader stopped, said"
check "$RC" 3 "S118: exit 3 (PluginConfig::read)"
mv "$P/lib/NoAiList.php" "$SB/noai.keep"; run_wrap "$WRAP"; mv "$SB/noai.keep" "$P/lib/NoAiList.php"
has "$OUT" "== done: the installed plugin is not the one this reader reads — send the log ==" "S118: NoAiList missing: said"
check "$RC" 3 "S118: exit 3 (NoAiList)"
rdalone "$P" "$D" 14 1 abcdef012345; ctclean
has "$OUT" "== done: --after needs the installed lib/UcrmClientServices.php — send the log ==" "S118: --after with no rule: said"
check "$RC" 3 "S118: exit 3 (--after, no rule)"
cp "$BUILDLIB" "$SB/lib-nr.php"; edit "$SB/lib-nr.php" 'public static function read($crm, int $clientId)' 'public static function readX($crm, int $clientId)'; instlib "$SB/lib-nr.php"; run_wrap "$WRAP" --after; uninstlib
has "$OUT" "== done: the installed lib/UcrmClientServices.php has no UcrmClientServices::read — send the log ==" "S118: a rule with no read(): said"
check "$RC" 3 "S118: exit 3 (no read())"
libedit CrmApiClient.php '    public function getLastError(): array' '    public function put(string $path, array $p = []): ?array { return null; }
    public function getLastError(): array' && run_wrap "$WRAP"; librestore
has "$OUT" "  the plugin's uCRM client has method(s) this reader does not hold to GET: SprCrm::put — the reader stops, nothing was read" "S118: a client with put(): said"
check "$RC:$(gets)" "3:0" "S118: exit 3, nothing asked of uCRM (put())"

TOOLS_AT='        $needle = substr($digits, -self::MIN_PHONE_MATCH_DIGITS);'
TOOLS_WRITE="$TOOLS_AT
        \$this->crm()->post('clients', []);"
TOOLS_LOAD="$TOOLS_AT
        try { \$this->store->load('kyc_config.json'); } catch (\\Throwable \$e) { }"
TOOLS_SAVE="$TOOLS_AT
        try { \$this->store->save('kyc_config.json', []); } catch (\\Throwable \$e) { }"
scen S119 "the installed DishNetTools asking for a write, another stored file, or a save: refused, counted, PARTIAL (the requests), exit 3" 10
libedit DishNetTools.php "$TOOLS_AT" "$TOOLS_WRITE" && run_wrap "$WRAP"; librestore
has "$OUT" " 1 request(s) refused by this reader (must be 0) · the store: 0 call(s) refused by this reader (must be 0)" "S119: a write: refused, counted"
has "$OUT" "  the sample: STOPPED (LogicException, above)" "S119: a write: refused by the reader's own exception, which stops the sample"
has "$OUT" ", the requests) — send the log ==" "S119: a write: named at the end"
check "$RC" 3 "S119: a write: exit 3"
libedit DishNetTools.php "$TOOLS_AT" "$TOOLS_LOAD" && run_wrap "$WRAP"; librestore
has "$OUT" " 0 request(s) refused by this reader (must be 0) · the store: 9 call(s) refused by this reader (must be 0)" "S119: another stored file: refused, counted"
has "$OUT" "== done: 1 reading(s) NOT READ, PARTIAL or INDETERMINATE (the requests) — send the log ==" "S119: another stored file: named at the end"
check "$RC" 3 "S119: another stored file: exit 3"
libedit DishNetTools.php "$TOOLS_AT" "$TOOLS_SAVE" && run_wrap "$WRAP"; librestore
has "$OUT" " 0 request(s) refused by this reader (must be 0) · the store: 9 call(s) refused by this reader (must be 0)" "S119: a save: refused, counted"
has "$OUT" "== done: 1 reading(s) NOT READ, PARTIAL or INDETERMINATE (the requests) — send the log ==" "S119: a save: named at the end"
check "$RC" 3 "S119: a save: exit 3"

scen S120 "uCRM answers cut short or failing: (a) for one client; clients/{id}/services for every client; those and every clientId= read failing in turn; the number search answering HTML" 10
build anc; run_wrap "$WRAP"; build
has "$OUT" "  N-SP3: PARTIAL — read: 10 · no connection: 1; control 9 client(s) holding a service" "S120: (a) cut short: no connection, PARTIAL"
has "$OUT" "  PARTIAL — 1 read(s) with no answer (no connection, this run's limits, or the client)" "S120: (a) cut short: in N-SP3"
check "$RC" 3 "S120: exit 3 ((a) cut short)"
build p2ncall; run_wrap "$WRAP"; build
has "$OUT" "  N-SP2: no connection (another reason): 11 — PARTIAL" "S120: every clients/{id}/services cut short: each said"
has "$OUT" "  N-SP3: CLEAN — read: 11; control 10 client(s) holding a service" "S120: an answer between them resets the count in a row: N-SP3 still read"
build altpc; run_wrap "$WRAP"; build
has "$OUT" "  N-SP3: INDETERMINATE — HTTP 500: 11; control 0 client(s) holding a service" "S120: an HTTP error between them resets the count in a row too"
has "$OUT" "  N-SP2: no connection (another reason): 11 — PARTIAL" "S120: and the cut answers each said"
build phonenojson; run_wrap "$WRAP"; build
has "$OUT" "  the sample: 9 of 9 number(s) read, 6 client(s) from the chats — PARTIAL (2 look-up(s) failed)" "S120: a number search answering HTML: a failed look-up"
has "$OUT" "  failed or not JSON, number searches: a 2xx that is not JSON: 2" "S120: counted as not JSON"
check "$RC" 3 "S120: exit 3 (HTML)"

scen S121 "this run's limit of uCRM requests reached inside the sample (4 and 8), inside one client's (a) (22), after N-SP3 (35), and inside N-SP4 with a code-4 row for a sampled client (147, 161)" 11
mkcopy L4 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 4;' && run_wrap "$W"
has "$OUT" "  the sample: 4 of 9 number(s) read, 3 client(s) from the chats — PARTIAL (this run's limit of 4 uCRM requests was reached) — PARTIAL (1 record(s) not read)" "S121 (4): a record cut by the limit: not read, said"
mkcopy L8 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 8;' && run_wrap "$W"
has "$OUT" "  the sample: 8 of 9 number(s) read, 6 client(s) from the chats — PARTIAL (this run's limit of 8 uCRM requests was reached) — PARTIAL (1 look-up(s) failed)" "S121 (8): a look-up cut by the limit: failed, said"
# round 16: N-SP4 (b) asks the probe form's control at each code the list shows (7 here) before any client's readings,
# so each limit that cuts a client's readings is 7 higher than round 15's (15, 28, 140, 154)
mkcopy L22 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 22;' && run_wrap "$W"
has "$OUT" "  N-SP3: PARTIAL — not asked (this run's limits): 1; control 0 client(s) holding a service" "S121 (22): one client's (a) cut: not asked, said"
has "$OUT" "  1 of 11 client(s) read; not asked (this run's limits): 1" "S121 (22): in N-SP3"
mkcopy L35 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 35;' && run_wrap "$W"
has "$OUT" "  PARTIAL — 10 client(s) not read: this run's limit of 35 uCRM requests was reached" "S121 (35): the clients N-SP3 did not read: said"
has "$OUT" "  N-SP6: not reached: 6 of 6 cancellation(s)${N6HNR} — PARTIAL" "S121 (35): N-SP6 not reached: said"
check "$RC" 3 "S121 (35): exit 3"
build c4
for g in 147 161; do
  mkcopy L$g php 'const MAX_GETS = 3000;' "const MAX_GETS = $g;" && run_wrap "$W"
  case "$g" in 147) t=3 ;; *) t=4 ;; esac
  has "$OUT" "  N-SP4: PARTIAL — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): $t${N4NOTE} — PARTIAL" "S121 ($g): N-SP4 PARTIAL by the clients it did not ask alone"
  has "$OUT" "== done: 5 reading(s) NOT READ, PARTIAL or INDETERMINATE (N-SP2, N-SP3, N-SP4, N-SP7, N-SP6) — send the log ==" "S121 ($g): N-SP4 named at the end"
done
build

BADINDEX=('CREATE TABLE zz (v INTEGER, w INTEGER)' 'CREATE INDEX zzi ON zz(v)' 'INSERT INTO zz VALUES (1, 2), (3, 4)' 'PRAGMA writable_schema = ON' "UPDATE sqlite_master SET sql = 'CREATE INDEX zzi ON zz(w)' WHERE name = 'zzi'")
N1BOOK="  N-SP1: PluginConfig (the worker, ai_tools) — ucrm.json (the plugin's app key); the book's kyc_config (the screens, the webhooks, S4, S5, cron_sync) — ucrm.json (the plugin's app key); the book's over PluginConfig (the reminders job, S3) — ucrm.json (the plugin's app key)"
N1MAN="  N-SP1: PluginConfig (the worker, ai_tools) — manual (crm_base_url and crm_auth_token); the book's kyc_config (the screens, the webhooks, S4, S5, cron_sync) — ucrm.json (the plugin's app key); the book's over PluginConfig (the reminders job, S3) — ucrm.json (the plugin's app key)"
scen S122 "the book: an index its table does not match (integrity fails); kyc_config not JSON; a manual PluginConfig under a book whose crm_base_url is empty" 6
booksql "${BADINDEX[@]}"; run_wrap "$WRAP"; build
has "$OUT" "  the book's copy: NOT MADE — the copy of the book fails its integrity check" "S122: the integrity check fails: not made"
check "$RC" 3 "S122: exit 3 (integrity)"
booksql "UPDATE kyc_config SET data = 'not json' WHERE id = 0"; run_wrap "$WRAP"; build
has "$OUT" "  the book's kyc_config (the screens, the webhooks, the KYC cancel, cron_maintenance and cron_sync read it): not JSON: read as no settings" "S122: kyc_config not JSON: read as no settings"
has "$OUT" "$N1BOOK" "S122: as the plugin reads it (no settings, not no book)"
build manual; bookkyc '$k["crm_base_url"] = "";'; run_wrap "$WRAP"; build
has "$OUT" "$N1MAN" "S122: the reminders job reads the book's empty crm_base_url over PluginConfig's"
check "$RC" 0 "S122: exit 0 (manual)"

ZERO_A="if (!filter_var(is_scalar(\$config['customer_standing_enabled'] ?? null) ? (string)\$config['customer_standing_enabled'] : '', FILTER_VALIDATE_BOOLEAN)) {"
ZERO_R="if ((string)(\$config['customer_standing_enabled'] ?? '') === '') {"
CTOR_A="        \$this->baseUrl    = rtrim(\$baseUrl ?: '', '/');"
CTOR_R="        if (strpos(\$baseUrl, '.invalid') !== false) throw new \\RuntimeException('probe');
$CTOR_A"
S6_A="            \$url = trim(\$this->config['crm_base_url'] ?? \$this->config['ucrm_base_url'] ?? '');"
S6_R="        \$url = trim(\$this->config['crm_base_url'] ?? \$this->config['ucrm_base_url'] ?? '');"
N5S6="  N-SP5: Part U off; Part E off; Part V off; the shadow off; install authorisation off; S6's client built: not known; ai_tools_token absent — INDETERMINATE (S6)"
scen S123 "N-SP5: an installed on-check that reads \"0\" as on; Part V off in the book, on in the settings file; S6's client unbuildable, or its lines indented otherwise; ai_tools_token null" 6
libedit CustomerStanding.php "$ZERO_A" "$ZERO_R" && run_wrap "$WRAP"; librestore
has "$OUT" "  N-SP5: Part U off (its controls do not hold); Part E off; Part V off; the shadow off; install authorisation off; S6's client built: no; ai_tools_token absent — INDETERMINATE (Part U)" "S123: \"0\" read as on: INDETERMINATE"
bookkyc '$k["winback_ended_enabled"] = "no";'; setcfg '$k["winback_ended_enabled"] = "1";'; run_wrap "$WRAP"; build
has "$OUT" "  Part V (winback_ended_enabled): off — its controls: an in-memory \"1\" reads on, \"0\" reads off" "S123: Part V read from the book, as the plugin reads it: off"
libedit CrmApiClient.php "$CTOR_A" "$CTOR_R" && run_wrap "$WRAP"; librestore
has "$OUT" "$N5S6" "S123: S6's client unbuildable (its control): INDETERMINATE"
libedit WaAutoReplyService.php "$S6_A" "$S6_R" && run_wrap "$WRAP"; librestore
has "$OUT" "$N5S6" "S123: S6's lines indented otherwise: not the copied lines, INDETERMINATE"
setcfg '$k["ai_tools_token"] = null;'; run_wrap "$WRAP"; build
has "$OUT" "  ai_tools_token (PluginConfig): absent" "S123: a null token: absent"
check "$RC" 0 "S123: exit 0 (null token)"

GET_A="    public function get(string \$path): ?array             { return \$this->request('GET',   \$path); }"
PHONE_R="    public function get(string \$path): ?array             { if (strncmp(\$path, 'clients?phone=', 14) === 0) throw new \\RuntimeException('probe'); return \$this->request('GET',   \$path); }"
A6002_R="    public function get(string \$path): ?array             { if (strpos(\$path, 'clientId=6002&limit=100') !== false) throw new \\RuntimeException('probe'); return \$this->request('GET',   \$path); }"
SAMPLE2="  the sample: 9 of 9 number(s) read, 6 client(s) from the chats — PARTIAL (2 look-up(s) failed)"
scen S124 "the sample: the channel registry on with no wa_channels table; the number search by phone, by name failing; the phone search throwing" 9
build apart; booksql 'DROP TABLE wa_channels'; run_wrap "$WRAP"; build
has "$OUT" "  NOT READ — the channel registry is on and the book has no wa_channels table: no line's role can be read" "S124: no wa_channels: NOT READ"
has "$OUT" "  the sample: NOT READ (no wa_channels)" "S124: for the owner"
build phone500; run_wrap "$WRAP"; build
has "$OUT" "  PARTIAL — 2 look-up(s) failed (uCRM gave no answer to the number search): those numbers are not in the sample" "S124: the phone search failing: PARTIAL"
has "$OUT" "$SAMPLE2" "S124: for the owner"
has "$OUT" "  N-SP3: PARTIAL — read: 11; control 10 client(s) holding a service (the sample lost 2 number(s))" "S124: the numbers lost make N-SP3 PARTIAL"
build search500; run_wrap "$WRAP"; build
has "$OUT" "  the sample: 9 of 9 number(s) read, 7 client(s) from the chats — PARTIAL (1 look-up(s) failed)" "S124: the name search failing: a failed look-up"
libedit CrmApiClient.php "$GET_A" "$PHONE_R" && run_wrap "$WRAP"; librestore
has "$OUT" "  who each number is (DishNetTools::identifyCustomerByPhone): one client: 6 · several clients: 1 · look-up failed: 2" "S124: the phone search throwing: failed look-ups"
has "$OUT" "$SAMPLE2" "S124: for the owner (throwing)"
check "$RC" 3 "S124: exit 3"

scen S125 "N-SP4 (b): the full list answering HTML, or an object; asked by code, an object; eleven codes with rows; a row twice; a row at code 10" 10
build bnojson; run_wrap "$WRAP"; build
has "$OUT" "  NOT READ — the full services list could not be read: page 1 is not JSON" "S125: HTML: not JSON"
build bobject; run_wrap "$WRAP"; build
has "$OUT" "  NOT READ — the full services list could not be read: page 1 is not a list" "S125: an object: not a list"
build probeobj; run_wrap "$WRAP"; build
has "$OUT" "  N-SP4: INDETERMINATE — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: code(s) not settled by asking" "S125: asked by code, an object: not settled, never none"
# round 17 (F4), counted by hand: probeobj answers every request by code with a JSON object, so at each code the full
# list shows (1-7) the control is an answer that is not a list of records
check "$(grep -cxF -- "$N4CTLOBJ" <<< "$OUT")" 1 "S125: asked by code, an object: the probe form's control not shown at 1-7, exactly"
build codes11; run_wrap "$WRAP"; build
has "$OUT" "  added to the sample from the full list: 0: 1 · 1: 3 · 2: 1 · 3: 1 · 4: 2 · 5: 1 · 6: 1 · 7: 1 · 8: 1 · 9: 1 (by code: at most 3 a code it shows, and the first client asked by a code it leaves out)" "S125: eleven codes: at most ten asked for (MAX_CODES)"
has "$OUT" "  N-SP4: INDETERMINATE — missing 0: 1 · 2: 1 · 3: 1 · 4: 1 · 5: 1 · 6: 1 · 7: 1 · 8: 1 · 9: 1; cut 9; codes that exist 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10; none exists at none; (d) ignored: 6 · not telling (no row at another code): 14${N4NOTE} — INDETERMINATE: no control at code(s) 10" "S125: eleven codes: judged"
build dupb; run_wrap "$WRAP"; build
has "$OUT" "  N-SP4: NOT CLEAN — missing none; cut 1; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9;" "S125: a row twice: cut, NOT CLEAN"
check "$RC" 0 "S125: exit 0 (NOT CLEAN is a reading made)"
build code10; run_wrap "$WRAP"; build
has "$OUT" "  N-SP4: NOT CLEAN — missing 10: 1; cut 1; codes that exist 1, 2, 3, 4, 5, 6, 7, 10; none exists at 0, 8, 9;" "S125: a row at code 10: missing at 10, NOT CLEAN"
check "$RC" 0 "S125: exit 0 (code 10)"

scen S126 "N-SP2: a clients/{id}/services answer cut short for one client; the filtered path failing where the per-client path answers a list; a full-list row for an 11-digit client id" 7
build p2nc; run_wrap "$WRAP"; build
has "$OUT" "  11 of 11 client(s) asked; by the kind of answer: HTTP 405: 10 · no connection (another reason): 1" "S126: cut short: no connection"
has "$OUT" "  PARTIAL — 1 answer(s) not had (no connection, or this run's limits)" "S126: PARTIAL in N-SP2"
has "$OUT" "  N-SP2: HTTP 405: 10 · no connection (another reason): 1 — PARTIAL" "S126: for the owner"
build percli a500; run_wrap "$WRAP"; build
has "$OUT" "  where it answered a list, against the filtered path: the filtered path not read: 1 · the same ids and codes: 10" "S126: the filtered path not read, counted"
build bbigid; run_wrap "$WRAP"; build
has "$OUT" "  12 of 12 client(s) asked; by the kind of answer: HTTP 405: 11 · no answer and no error recorded: 1" "S126: an 11-digit client id: no answer, counted"
has "$OUT" "  N-SP2: HTTP 405: 11 · no answer and no error recorded: 1 — PARTIAL" "S126: PARTIAL"
check "$RC" 3 "S126: exit 3"

scen S127 "N-SP3: (a) throwing for one client: no answer, PARTIAL, never refused" 3
libedit CrmApiClient.php "$GET_A" "$A6002_R" && run_wrap "$WRAP"; librestore
has "$OUT" "  11 of 11 client(s) read; read: 10 · threw RuntimeException: 1" "S127: said"
has "$OUT" "  PARTIAL — 1 read(s) with no answer (no connection, this run's limits, or the client)" "S127: PARTIAL"
check "$RC" 3 "S127: exit 3"

scen S128 "no chat tables, or a quiet book, and no service anywhere: N-SP3 and N-SP4 INDETERMINATE, the sample named" 5
build nochattables nosvc; run_wrap "$WRAP"; build
has "$OUT" "  N-SP3: INDETERMINATE (no client in the sample; the sample not read)" "S128: N-SP3, the sample not read"
has "$OUT" "  N-SP4: INDETERMINATE (no client in the sample; the sample not read)" "S128: N-SP4, the sample not read"
build quiet nosvc; run_wrap "$WRAP"; build
check "$(grep -c '^  INDETERMINATE — no client in the sample$' <<< "$OUT")" 3 "S128: a quiet book: INDETERMINATE in each of N-SP2, N-SP3 and N-SP4"
has "$OUT" "== done: 4 reading(s) NOT READ, PARTIAL or INDETERMINATE (N-SP2, N-SP3, N-SP4, N-SP7) — send the log ==" "S128: named at the end"
check "$(grep -cxF -- "  N-SP6: none live: 6 of 6 cancellation(s)${N6HNL}${N6NLS}" <<< "$OUT")" 1 "S128: N-SP6: N-SP4 with no word (it returned early), so each \"none live\" client is to check, and the line says why, exactly"

RDTHROW_A='    public static function read($crm, int $clientId): UcrmServicesResult
    {
'
scen S129 "--after with the installed read() throwing: the copy and it differ, and N-SP4 judges on the installed (not read)" 6
cp "$BUILDLIB" "$SB/lib-th.php"; edit "$SB/lib-th.php" "$RDTHROW_A" "$RDTHROW_A        throw new \\RuntimeException('probe');
"; instlib "$SB/lib-th.php"; run_wrap "$WRAP" --after; uninstlib
has "$OUT" "  N-SP3 --after: the copy and the installed read agree on 0, DIFFER on 11 — INDETERMINATE" "S129: DIFFER on every client"
has "$OUT" "; 11 client(s) whose (a) was not read; --after: the copy and the install" "S129: N-SP4 judged on the installed read"
check "$RC" 3 "S129: exit 3"
has "$OUT" "$S129DIFF" "S129: each side as it happened: the copy read, the installed read threw"
hasnt "$OUT" "another reason (not printed)" "S129: neither side another reason"
build a500; instlib "$SB/lib-th.php"; run_wrap "$WRAP" --after; uninstlib; build
has "$OUT" "  --after: this script's copy and the installed UcrmClientServices::read, on ok(), why() and (when both read) rows(): 0 agree; DIFFER on 11: copy \"HTTP 500\", installed \"threw RuntimeException\": 1 · copy \"read\", installed \"threw RuntimeException\": 10" "S129: the copy's own reason where it did not read"

scen S130 "N-SP7: a sampled client's (c) at a live code empty and the full list leaving its row out; a code-3 row with a string clientId, code 3 hidden" 3
build bomit6001 cempty1; run_wrap "$WRAP"; build
has "$OUT" "  N-SP7: INDETERMINATE (the full services list lacks live service row(s) a sampled client's own answer holds, at code(s) 1; the full services list lacks the live service row the probe form's control returned at code(s) 1)" "S130: held by (a) alone: INDETERMINATE (round 21: the probe form's control returned that row, 6001's at 1, too)"
build hidden3 nochat404 probestr3; run_wrap "$WRAP"; build
has "$OUT" "  N-SP7: INDETERMINATE (the full services list leaves out live code(s) 3)" "S130: code 3 hidden, its probe row's clientId a string: INDETERMINATE"
check "$RC" 3 "S130: exit 3"

scen S131 "N-SP7: a client with a live service the client list leaves out (archived): its own record read — a lead; not read: INDETERMINATE" 8
build arclead; run_wrap "$WRAP"; build
has "$OUT" "  of the clients with a live service, in the client list: 7 of 8; not in it: 1 — their own records: isLead true: 1" "S131: the record read"
has "$OUT" "  uCRM leads holding a live service: 1" "S131: a lead holding a live service"
has "$OUT" "$Q31" "S131: Q3 (1)"
check "$RC" 0 "S131: exit 0"
build arclead arc404; run_wrap "$WRAP"; build
has "$OUT" "  INDETERMINATE — 1 client(s) with a live service are not in the client list and their record was not read: whether any is a lead is not known" "S131: the record not read: INDETERMINATE"
has "$OUT" "$Q31" "S131: Q3 (1) (not read)"
hasnt "$OUT" "$Q32" "S131: never Q3 (2)"
check "$RC" 3 "S131: exit 3"

# ── Round 5: the owner block (root docs/83 §7.3, §7.4) — Part U's line, judged with --after, one condition at a time ──
scen S132 "--after, a row left out of the filtered path: every reading made, N-SP3 --after differing on none, N-SP4 NOT CLEAN — Part U NOT held, by N-SP4 alone" 6
build omit; instlib; run_wrap "$WRAP" --after; uninstlib; build
has "$OUT" "  N-SP3 --after: the copy and the installed read agree on 11, differ on none" "S132: N-SP3 --after differs on none"
has "$OUT" "  N-SP4: NOT CLEAN — missing 2: 1; cut 1;" "S132: N-SP4 NOT CLEAN, on the installed read"
has "$OUT" "== done: every reading made — send the log ==" "S132: every reading made"
check "$(lastowner)" "${PARTUP}NOT held (N-SP4 not CLEAN)${PARTUE}" "S132: Part U NOT held (N-SP4 not CLEAN), the owner block's last line"
hasnt "$OUT" "$PUANY" "S132: exit 0: no NOT held from the wrapper"
check "$RC" 0 "S132: exit 0 (a result)"

scen S133 "--after, no lead (N-SP7 INDETERMINATE), N-SP4 CLEAN, N-SP3 --after differing on none — Part U NOT held, by the reading alone" 6
build noleads; instlib; run_wrap "$WRAP" --after; uninstlib; build
has "$OUT" "  N-SP4: CLEAN — " "S133: N-SP4 CLEAN"
has "$OUT" "  N-SP3 --after: the copy and the installed read agree on 11, differ on none" "S133: N-SP3 --after differs on none"
check "$(lastowner)" "${PARTUP}NOT held (a reading NOT READ, PARTIAL or INDETERMINATE)${PARTUE}" "S133: Part U NOT held (N-SP7 INDETERMINATE), the owner block's last line"
check "$RC" 3 "S133: exit 3"
check "$(tail -n 4 <<< "$LOGT")" "$(printf '%s\n%s\n\n%s' "== done: 1 reading(s) NOT READ, PARTIAL or INDETERMINATE (N-SP7) — send the log ==" "$PUX3" "== exit 3 ==")" "S133: the wrapper's NOT held (exit 3, from a reading) after the reader's last line, just before == exit 3 =="
has "$OUT" "$PUX3" "S133: on the terminal too"

scen S134 "--after, a PHP warning and every reading otherwise made — Part U NOT held, by the notice alone (a probe copy)" 4
mkcopy S134 php "head('N-SP1 — which configuration" "trigger_error('PLANT_WARNTEXT', E_USER_WARNING); head('N-SP1 — which configuration" && { instlib; NOTEOK="a PHP warning is the subject" run_wrap "$W" --after; uninstlib; }
has "$OUT" "== done: 0 reading(s) NOT READ, PARTIAL or INDETERMINATE, 1 PHP notice(s) — send the log ==" "S134: the notice, in the last line"
has "$OUT" "  N-SP4: CLEAN — " "S134: N-SP4 CLEAN"
check "$(lastowner)" "${PARTUP}NOT held (a reading NOT READ, PARTIAL or INDETERMINATE)${PARTUE}" "S134: Part U NOT held (the PHP notice), the owner block's last line"
check "$RC" 3 "S134: exit 3"

scen S135 "--after, uCRM not configured: N-SP3 --after not made — Part U NOT held, every reason named; N-SP7's early return for comparison" 5
build no-ucrm; instlib; run_wrap "$WRAP" --after; uninstlib; build
has "$OUT" "  N-SP3: NOT READ" "S135: N-SP3 NOT READ"
hasnt "$OUT" "  N-SP3 --after: " "S135: no N-SP3 --after line"
check "$(lastowner)" "${PARTUP}NOT held (a reading NOT READ, PARTIAL or INDETERMINATE; N-SP4 not CLEAN; N-SP3 --after not made)${PARTUE}" "S135: Part U NOT held, N-SP3 --after not made among the reasons"
check "$(grep -cxF -- "  N-SP7: NOT READ — Q3: (1)${Q3C}" <<< "$OUT")" 1 "S135: --after: N-SP7's early return, then \"for comparison\", exactly"
check "$RC" 3 "S135: exit 3"

# ── Round 6: Part U's line against the run's exit (root docs/83 §7.1 Exit, §7.3) ──
scen S136 "--after, Ctrl-C while the reader runs: NOT held (interrupted) in the log after the interrupted line, and on the terminal" 7
instlib; trapin "$WRAP"; TRAPARGS=--after trap_run; uninstlib
check "$(tail -n 3 <<< "$TRAPLOG")" "$(printf '%s\n%s\n%s' "$INTL" "$PUXI" "== after a signal: this run's reader in the container: not running (it had ended, or had not started) · copy of the book in its /tmp: 1 removed · private folder of ids in its /tmp: none there ==")" "S136: the interrupted line, then NOT held, then the cleaning's line, last"
check "$(grep -cF -- "$PUANY" <<< "$TRAPLOG")" 1 "S136: said once (the readings' own end never reached)"
hasnt "$TRAPLOG" "== exit " "S136: no == exit N == in the log"
check "$(grep -A1 -F -- "== interrupted: the readings were stopped by a signal — the log is incomplete ==" <<< "$TRAPOUT" | tail -n 1)" "$PUXI" "S136: on the terminal, after the interrupted line"
has "$TRAPLOG" " — read only — after deployment (--after) ==" "S136: the run was an --after run (the control)"
check "$TRAPRC" 3 "S136: exit 3"
check "$(leftover)" 0 "S136: the copy removed"
ctclean

scen S137 "--after, a TERM taken when the readings had ended: exit 0, no NOT held from the wrapper" 6
instlib; termin "$WRAP"; TRAPSIG=TERM TRAPWHO=main TRAPARGS=--after trap_run; uninstlib
has "$TRAPLOG" " — read only — after deployment (--after) ==" "S137: the run was an --after run (the control)"
has "$TRAPLOG" "== exit 0 ==" "S137: the readings' own end reached, exit 0"
has "$TRAPLOG" "$NOTETERM" "S137: the signal, said: the log whole, its == exit N == line standing"
has "$TRAPLOG" "== after a signal: this run's reader in the container: not running (it had ended, or had not started) · copy of the book in its /tmp: none there · private folder of ids in its /tmp: none there ==" "S137: the cleaning, said"
hasnt "$TRAPLOG$TRAPOUT" "$PUANY" "S137: no NOT held from the wrapper, in the log or on the terminal"
check "$TRAPRC" 0 "S137: exit 0"
ctclean

# ── Round 7: the held line against the log's == exit N == (root docs/83 §7.1 Exit, §7.3), and the owner's lines ──
scen S138 "--after, exit 3 from the after-sweep alone (a private folder that cannot be removed): held in the owner's block, then the wrapper's NOT held after the sweep's NOT CLEAN" 6
mkdir -m 755 "$SB/ctmp/sp-private-root00000001"; : > "$SB/ctmp/sp-private-root00000001/ids.txt"
instlib; run_wrap "$WRAP" --after; uninstlib; rm -rf "${SB:?}/ctmp/sp-private-root00000001"
S138NC="== NOT CLEAN: a private folder of ids may remain in the container's $SB/ctmp (1 folder(s) could not be removed) — send the log =="
has "$OUT" "== done: every reading made — send the log ==" "S138: every reading made (the control: the exit 3 is the sweep's alone)"
check "$(lastowner)" "${PARTUP}${PARTUH}" "S138: the owner block's last line: held, if the log's == exit N == line below reads == exit 0 =="
check "$(tail -n 4 <<< "$LOGT")" "$(printf '%s\n%s\n\n%s' "$S138NC" "$PUX3" "== exit 3 ==")" "S138: the log's last lines: the sweep's NOT CLEAN, the wrapper's NOT held, the blank line, == exit 3 =="
check "$(tail -n 6 <<< "$OUT" | head -n 4)" "$(printf '%s\n%s\n\n%s' "$S138NC" "$PUX3" "== exit 3 ==")" "S138: on the terminal too, in the same place"
check "$(grep -cF -- "$PUANY" <<< "$LOGT")" 1 "S138: said once"
check "$RC" 3 "S138: exit 3"

scen S139 "--after, the real reader (S6's fixture) and a TERM taken when the readings had ended: held; == exit 0 ==, then the NOTE and the cleaning's line; no NOT held" 6
instlib; W="$WRAP"; TRAPMARKS="== services-path-readings — " TRAPSIG=TERM TRAPWHO=main TRAPARGS=--after trap_run; uninstlib
has "$TRAPLOG" " — read only — after deployment (--after) ==" "S139: the run was an --after run (the control)"
check "$(OUT="$TRAPLOG"; lastowner)" "${PARTUP}${PARTUH}" "S139: the owner block's last line: held, in the new wording"
check "$(tail -n 4 <<< "$TRAPLOG")" "$(printf '%s\n\n%s\n%s' "== exit 0 ==" "$NOTETERM" "$AFTS0")" "S139: == exit 0 ==, then the NOTE and the cleaning's line after it, last"
hasnt "$TRAPLOG$TRAPOUT" "$PUANY" "S139: no NOT held from the wrapper, in the log or on the terminal"
check "$TRAPRC" 0 "S139: exit 0"
check "$(leftover)" 0 "S139: nothing left in the container's /tmp"
ctclean

scen S140 "N-SP6 counting still live, not ended, unread and not reached: the instruction names all four, in that order" 3
build a500 apps-many; run_wrap "$WRAP"; build
has "$OUT" "  in all: still live: 1 · not ended: 1 · none live: 2 · unread: 496 · not reached: 106 (unread: HTTP 500: 496)" "S140: the four counted"
check "$(grep -cxF -- "  N-SP6: still live: 1 · not ended: 1 · none live: 2 · unread: 496 · not reached: 106 of 606 cancellation(s)${N6HALLNL}${N6NLS} — PARTIAL" <<< "$OUT")" 1 "S140: N-SP6's instruction: \"still live\", \"not ended\", \"none live\" (N-SP4 not CLEAN), \"unread\" or \"not reached\", the sentence, then PARTIAL"
check "$RC" 3 "S140: exit 3"

scen S141 "--after, an installed read refusing with an empty reason: that side is \"failed\", never \"read\"" 3
cp "$BUILDLIB" "$SB/lib-empty.php"; edit "$SB/lib-empty.php" "return UcrmServicesResult::refused('a row with no integer status');" "return UcrmServicesResult::refused('');"
instlib "$SB/lib-empty.php"; build strstatus; run_wrap "$WRAP" --after; build; uninstlib
has "$OUT" "  --after: this script's copy and the installed UcrmClientServices::read, on ok(), why() and (when both read) rows(): 10 agree; DIFFER on 1: copy \"a row with no integer status\", installed \"failed\": 1" "S141: the installed side \"failed\", its reason empty"
hasnt "$OUT" "installed \"read\"" "S141: never \"read\" for a side that did not read"
check "$RC" 3 "S141: exit 3"

# ── Round 8: the log's writing, the cleaning's words, the book's NOTE, the not-kept line (root docs/83 §7.1, §7.3) ──
scen S142 "the reader leaving its copy of the book (a probe copy, R14's edit): this run's NOTE, once; the exit unchanged" 3
mkcopy S142 php "    if (\$copyDir !== null && is_dir(\$copyDir)) { foreach (glob(\$copyDir . '/*') ?: [] as \$f) @unlink(\$f); @rmdir(\$copyDir); }" "" && run_wrap "$W"
check "$(grep -cxF -- "$BOOKNOTE" <<< "$OUT")" 1 "S142: one copy of the book left: this run's NOTE, once"
check "$(leftover)" 0 "S142: the copy removed by the wrapper's sweep"
check "$RC" 0 "S142: exit 0 (the NOTE changes no exit)"

scen S143 "the log's writing ended with an error, no signal (a tee that passes the log through, then exits 1): said in the log and on the terminal; with --after, NOT held once; exit 3" 10
RWPRE="$SB/failtee" run_wrap "$WRAP"
check "$(tail -n 4 <<< "$LOGT")" "$(printf '%s\n\n%s\n%s' "== exit 0 ==" "$WCL1" "$AFTW1")" "S143: == exit 0 ==, then the writer's line (exit 1) and the cleaning's line, which begins == after the log's writing ended with an error:, last"
has "$OUT" "$WTERM" "S143: said on the terminal"
hasnt "$LOGT$OUT" "$PUANY" "S143: no --after: no NOT held from the wrapper"
hasnt "$LOGT" "  NOTE: a signal (" "S143: no signal, no NOTE"
check "$(mode "$PRIVF")" 600 "S143: the private file kept (the log names it)"
check "$RC" 3 "S143: exit 3, whatever == exit N == the readings printed"
instlib; RWPRE="$SB/failtee" run_wrap "$WRAP" --after; uninstlib
check "$(tail -n 3 <<< "$LOGT")" "$(printf '%s\n%s\n%s' "$WCL1" "$PUXI" "$AFTW1")" "S143: --after: the writer's line, then NOT held (the log may be incomplete), then the cleaning's line, last"
check "$(grep -cF -- "$PUANY" <<< "$LOGT")" 1 "S143: --after: NOT held said once"
check "$(grep -A1 -F -- "$WTERM" <<< "$OUT" | tail -n 1)" "$PUXI" "S143: --after: on the terminal, after the writer's line"
check "$RC" 3 "S143: --after: exit 3"

scen S144 "--after, a Ctrl-C to the whole group once == exit 0 == is in the log, tee lingering (a stand-in that passes the log through, then waits): the log's writing's error, said; NOT held once; exit 3; no NOTE" 8
instlib; W="$WRAP"; TRAPPRE="$SB/slowtee" TRAPMARKS="== exit 0 ==" TRAPMARKX=1 TRAPWAIT=900 TRAPDELAY=1 TRAPARGS=--after trap_run; uninstlib
has "$TRAPLOG" "== exit 0 ==" "S144: the readings' own end reached (the control: the signal came after it)"
check "$(OUT="$TRAPLOG"; lastowner)" "${PARTUP}${PARTUH}" "S144: held in the owner's block, which the lines after == exit 0 == overrule"
check "$(tail -n 3 <<< "$TRAPLOG")" "$(printf '%s\n%s\n%s' "$WCLINT" "$PUXI" "$AFTS0")" "S144: the writer's line (exit 130, INT), then NOT held (the log may be incomplete), then the cleaning's line, last"
check "$(grep -cF -- "$PUANY" <<< "$TRAPLOG")" 1 "S144: NOT held said once"
hasnt "$TRAPLOG" "  NOTE: a signal (" "S144: no NOTE (the log's writing did not end cleanly)"
check "$(grep -A1 -F -- "$WTERM" <<< "$TRAPOUT" | tail -n 1)" "$PUXI" "S144: on the terminal, after the writer's line"
check "$TRAPRC" 3 "S144: exit 3"
check "$(leftover)" 0 "S144: nothing left in the container's /tmp"
ctclean

scen S145 "--after, a Ctrl-C while the reader runs, the reader having printed its held line first: NOT held (the log may be incomplete), once" 4
instlib; trapin "$WRAP" "${PARTUP}${PARTUH}"; TRAPARGS=--after trap_run; uninstlib
has "$TRAPLOG" "${PARTUP}${PARTUH}" "S145: the reader's held line in the log (the control: a line holding \"Part U, this script's part\")"
check "$(grep -cF -- "$PUANY" <<< "$TRAPLOG")" 1 "S145: NOT held said once, the held line notwithstanding"
check "$(tail -n 3 <<< "$TRAPLOG")" "$(printf '%s\n%s\n%s' "$INTL" "$PUXI" "== after a signal: this run's reader in the container: not running (it had ended, or had not started) · copy of the book in its /tmp: 1 removed · private folder of ids in its /tmp: none there ==")" "S145: the interrupted line, then NOT held, then the cleaning's line, last"
check "$TRAPRC" 3 "S145: exit 3"
ctclean

scen S146 "before deployment, nothing written (no cancellation): the private file's question answered odd, or not answered — the not-kept line, just before == exit 3 ==" 8
build apps-none; : > "$SB/dockerodd-ask"; run_wrap "$WRAP"; rm -f "${SB:?}/dockerodd-ask"
has "$OUT" "$PFSL" "S146: answered odd, said"
hasnt "$OUT" "removed, unseen" "S146: answered odd: the after-sweep found nothing (the control: the not-kept line is the question's own)"
check "$(tail -n 3 <<< "$LOGT")" "$(printf '%s\n\n%s' "$N6NK" "== exit 3 ==")" "S146: answered odd: the not-kept line, just before == exit 3 =="
check "$RC" 3 "S146: answered odd: exit 3"
: > "$SB/dockerfail-ask"; run_wrap "$WRAP"; rm -f "${SB:?}/dockerfail-ask"; build
has "$OUT" "$NCASK" "S146: not answered, said"
hasnt "$OUT" "removed, unseen" "S146: not answered: the after-sweep found nothing (the control)"
check "$(tail -n 3 <<< "$LOGT")" "$(printf '%s\n\n%s' "$N6NK" "== exit 3 ==")" "S146: not answered: the not-kept line, just before == exit 3 =="
check "$RC" 3 "S146: not answered: exit 3"

scen S147 "N-SP6 counting unread and not reached, none still live (every request 500, past 500 cancellations): the instruction names the two, in that order" 2
build down apps-many; run_wrap "$WRAP"; build
check "$(grep -cxF -- "  N-SP6: unread: 500 · not reached: 106 of 606 cancellation(s)${N6HURNR} — PARTIAL" <<< "$OUT")" 1 "S147: N-SP6's instruction: \"unread\" or \"not reached\", the two it counts"
check "$RC" 3 "S147: exit 3"

# ── Round 9: the log's writing at mask and at exit 255, the not-kept line's two sources, N-SP6's words (root docs/83 §7.1) ──
scen S148 "the log's writing ending with an error at mask (a sed that passes the log through, then exits 1): the writer's line (exit 1); with --after, NOT held once; exit 3" 9
RWPRE="$SB/failsed" run_wrap "$WRAP"
check "$(tail -n 4 <<< "$LOGT")" "$(printf '%s\n\n%s\n%s' "== exit 0 ==" "$WCL1" "$AFTW1")" "S148: == exit 0 ==, then the writer's line (exit 1: mask's) and the cleaning's line, last"
has "$OUT" "$WTERM" "S148: said on the terminal"
hasnt "$LOGT$OUT" "$PUANY" "S148: no --after: no NOT held from the wrapper"
check "$(mode "$PRIVF")" 600 "S148: the private file kept (the log names it)"
check "$RC" 3 "S148: exit 3, whatever == exit N == the readings printed"
instlib; RWPRE="$SB/failsed" run_wrap "$WRAP" --after; uninstlib
check "$(tail -n 3 <<< "$LOGT")" "$(printf '%s\n%s\n%s' "$WCL1" "$PUXI" "$AFTW1")" "S148: --after: the writer's line, then NOT held (the log may be incomplete), then the cleaning's line, last"
check "$(grep -cF -- "$PUANY" <<< "$LOGT")" 1 "S148: --after: NOT held said once"
check "$(grep -A1 -F -- "$WTERM" <<< "$OUT" | tail -n 1)" "$PUXI" "S148: --after: on the terminal, after the writer's line"
check "$RC" 3 "S148: --after: exit 3"

scen S149 "the reader's exit 255 (a probe copy) under a tee that exits 1: the writer's line, the cleaning's line last, exit 3; with --after, the pipeline's NOT held (exit 255) once, never the second form" 10
mkcopy S149 php "exit(allMade() ? 0 : 3);" "exit(255);" && RWPRE="$SB/failtee" run_wrap "$W"
has "$LOGT" "== done: every reading made — send the log ==" "S149: every reading made (the control: the 255 is the probe's alone)"
check "$(tail -n 4 <<< "$LOGT")" "$(printf '%s\n\n%s\n%s' "== exit 255 ==" "$WCL1" "$AFTW1")" "S149: == exit 255 ==, then the writer's line (exit 1: tee's) and the cleaning's line, last"
has "$OUT" "$WTERM" "S149: said on the terminal"
hasnt "$LOGT$OUT" "$PUANY" "S149: no --after: no NOT held from the wrapper"
check "$RC" 3 "S149: exit 3, never 255: the log's writing ended with an error"
instlib; RWPRE="$SB/failtee" run_wrap "$W" --after; uninstlib
check "$(tail -n 6 <<< "$LOGT")" "$(printf '%s\n\n%s\n\n%s\n%s' "$PUX255" "== exit 255 ==" "$WCL1" "$AFTW1")" "S149: --after: the pipeline's NOT held (exit 255), == exit 255 ==, then the writer's line and the cleaning's line, last"
check "$(grep -cF -- "$PUANY" <<< "$LOGT")" 1 "S149: --after: NOT held said once, the pipeline's"
hasnt "$LOGT$OUT" "$PUXI" "S149: --after: never the second form (root docs/83 §7.1: not when the log already holds the first)"
has "$OUT" "$WTERM" "S149: --after: said on the terminal"
check "$RC" 3 "S149: --after: exit 3"

scen S150 "the private file's copy failing once its folder is gone (head removes it, then fails): the not-kept line from the question's yes alone, just before == exit 3 ==" 8
: > "$SB/dockerfail-headrm"; run_wrap "$WRAP"; rm -f "${SB:?}/dockerfail-headrm"
has "$OUT" "== NOT CLEAN: N-SP6's private file could not be copied out of the container: none was kept here — send the log ==" "S150: the copy failing, said"
hasnt "$OUT" "whose file was not kept here: removed, unseen" "S150: the after-sweep found no private folder (the control: the not-kept line is the question's yes alone)"
hasnt "$OUT" "a private folder of ids may remain" "S150: nor one that may remain"
check "$(tail -n 3 <<< "$LOGT")" "$(printf '%s\n\n%s' "$N6NK" "== exit 3 ==")" "S150: the ids not kept here, said just before == exit 3 =="
check "$(grep -cxF -- "$N6NK" <<< "$LOGT")" 1 "S150: said once"
check "$PRIVF" "" "S150: no private file kept"
check "$(leftover)" 0 "S150: nothing left in the container's /tmp"
check "$RC" 3 "S150: exit 3"

scen S151 "before deployment, nothing written (no cancellation) and a private folder that may remain (the book's owner cannot remove it): the not-kept line from the after-sweep alone, just before == exit 3 ==" 8
build apps-none; mkdir -m 755 "$SB/ctmp/sp-private-root00000001"; : > "$SB/ctmp/sp-private-root00000001/ids.txt"
run_wrap "$WRAP"; rm -rf "${SB:?}/ctmp/sp-private-root00000001"; build
has "$OUT" "  N-SP6: none to check (0 cancellations with End service or Suspend only; 10 application(s) read)" "S151: nothing written (the control: N-SP6's own line for 0 cancellations)"
check "$PRIVF" "" "S151: no private file"
hasnt "$OUT" "$NCASK" "S151: the question answered"
hasnt "$OUT" "$PFSL" "S151: the question answered, and not odd (it answered no)"
has "$OUT" "== NOT CLEAN: a private folder of ids may remain in the container's $SB/ctmp (1 folder(s) could not be removed) — send the log ==" "S151: the folder that may remain, said"
check "$(tail -n 3 <<< "$LOGT")" "$(printf '%s\n\n%s' "$N6NK" "== exit 3 ==")" "S151: the not-kept line, just before == exit 3 =="
check "$(grep -cxF -- "$N6NK" <<< "$LOGT")" 1 "S151: said once"
check "$RC" 3 "S151: exit 3"

scen S152 "N-SP6 none live beside an application row not read (its data not a JSON object): never \"nothing to check by hand\"" 3
build nolive six5 appsbad1; run_wrap "$WRAP"; build
check "$(grep -cxF -- "  N-SP6: none live: 6 of 6 cancellation(s) — INDETERMINATE (1 application row(s) whose data is not a JSON object, not read)" <<< "$OUT")" 1 "S152: none live, a row not read: no instruction, and no \"nothing to check by hand\""
hasnt "$OUT" "$N6NONE" "S152: nothing to check by hand, never said"
check "$RC" 3 "S152: exit 3"

# ── Round 10: N-SP6's fifth word (root docs/83 §7.1 N-SP6), the private file unwritten, N-SP7's other early returns ───
scen S153 "N-SP6's not ended against none live: an End service client at code 6 alone (not ended), one at 2 and 5 alone and one with no service (none live)" 6
build nolive endx6; run_wrap "$WRAP"; build
has "$OUT" "$(printf '  6 cancellation(s) with End service or Suspend only and a uCRM client; by month of deleted_at, the most recent first:\n    2026-12: none live: 2\n    2026-11: none live: 2\n    2026-10: not ended: 1\n    no date: none live: 1\n  in all: not ended: 1 · none live: 5')" "S153: by month and in all: the code-6 client not ended; the 2-and-5 client and those with no service none live"
check "$(cut -f1 "$PRIVF" 2>/dev/null)" "$(printf 'none live\nnone live\nnone live\nnone live\nnot ended\nnone live')" "S153: the private file's first fields, exactly"
check "$(cat "$PRIVF" 2>/dev/null)" "$(printf 'none live\tapplication 4101\tclient 6001\tcancelled 2026-12\tend_service\nnone live\tapplication 4102\tclient 6003\tcancelled 2026-12\tsuspend_only\nnone live\tapplication 4103\tclient 6004\tcancelled 2026-11\tend_service\nnone live\tapplication 4107\tclient 6099\tcancelled 2026-11\tend_service\nnot ended\tapplication 4108\tclient 6006\tcancelled 2026-10\tend_service\nnone live\tapplication 4109\tclient 6005\tcancelled no date\tend_service')" "S153: the private file, exactly"
check "$(grep -cxF -- "  N-SP6: not ended: 1 · none live: 5 of 6 cancellation(s)${N6HNE}" <<< "$OUT")" 1 "S153: N-SP6 for the owner: \"not ended\" alone named, the one word to check it counts"
hasnt "$OUT" "$N6NONE" "S153: \"not ended\" alone counted: never \"nothing to check by hand\""
check "$RC" 3 "S153: exit 3 (no live service anywhere: the controls do not hold)"

scen S154 "the private file cannot be made, every cancellation none live (a probe copy, S61's): INDETERMINATE, never \"nothing to check by hand\"" 3
build nolive six5; mkcopy S154 php "    \$pdir = \$tmp . '/sp-private-' . \$token;" "    \$pdir = '/proc/sp-private-' . \$token;" && run_wrap "$W"; build
check "$(grep -cxF -- "  N-SP6: none live: 6 of 6 cancellation(s) — INDETERMINATE (the private file)" <<< "$OUT")" 1 "S154: none live, the file not written: no instruction, INDETERMINATE, exactly"
hasnt "$OUT" "$N6NONE" "S154: nothing to check by hand, never said"
check "$RC" 3 "S154: exit 3"

scen S155 "--after, N-SP7's early returns on the client list and on a uCRM that stopped answering: each \"for comparison\", exactly" 4
build cl-fail; instlib; run_wrap "$WRAP" --after; uninstlib; build
check "$(grep -cxF -- "  N-SP7: NOT READ (the client list) — Q3: (1)${Q3C}" <<< "$OUT")" 1 "S155: the client list failing: N-SP7's early return, then \"for comparison\", exactly"
check "$RC" 3 "S155: exit 3 (the client list)"
build closed; instlib; run_wrap "$WRAP" --after; uninstlib; build
check "$(grep -cxF -- "  N-SP7: PARTIAL, not read (uCRM stopped answering (3 requests in a row found no connection)) — Q3: (1)${Q3C}" <<< "$OUT")" 1 "S155: uCRM stopped answering: N-SP7's early return, then \"for comparison\", exactly"
check "$RC" 3 "S155: exit 3 (uCRM stopped answering)"

scen S156 "N-SP6's not ended by a middle row: 6012's services at 5, 7 and 2, in that order (ne572), cancelled in a month beside a still live and a none live" 4
build ne572; run_wrap "$WRAP"; build
check "$(grep -cxF -- "$(printf 'not ended\tapplication 4111\tclient 6012\tcancelled 2026-11\tend_service')" "$PRIVF" 2>/dev/null)" 1 "S156: 6012's line in the private file, exactly: not ended (its code-7 service, between a 5 and a 2)"
check "$(grep -cxF -- "    2026-11: still live: 1 · not ended: 1 · none live: 1" <<< "$OUT")" 1 "S156: 2026-11's line, exactly: still live, not ended and none live, in that order"
check "$(grep -cxF -- "  in all: still live: 2 · not ended: 2 · none live: 3" <<< "$OUT")" 1 "S156: the in-all line, exactly"
check "$RC" 0 "S156: exit 0"

scen S157 "the private file cannot be made under an N-SP4 NOT CLEAN (S61's probe on S82's build): \"none live\" among the words to check, the sentence, INDETERMINATE" 4
build bomit6001 aomit6001; mkcopy S157 php "    \$pdir = \$tmp . '/sp-private-' . \$token;" "    \$pdir = '/proc/sp-private-' . \$token;" && run_wrap "$W"; build
has "$OUT" "  N-SP4: NOT CLEAN — missing 1: 1; cut 0;" "S157: N-SP4 NOT CLEAN (S82's build)"
check "$(grep -cxF -- "  N-SP6: still live: 1 · not ended: 1 · none live: 4 of 6 cancellation(s)${N6HNWNL}${N6NLS} — INDETERMINATE (the private file)" <<< "$OUT")" 1 "S157: N-SP6: the file not written, \"none live\" among the words to check, the sentence that says why, then INDETERMINATE, exactly"
check "$(ls "$SB/logs/"services-path-readings-*-ids.txt 2>/dev/null | wc -l)" 0 "S157: no private file"
check "$RC" 3 "S157: exit 3"

scen S158 "the private file written part-way (a probe copy: a cut line to ids.txt.part, the write failing): NOT WRITTEN, nothing named, kept or left" 6
mkcopy S158 php "@file_put_contents(\$pfp, \$body) === strlen(\$body)" "(@file_put_contents(\$pfp, \"still live\\tapplication 4101\\tclient 60\") && false)" && run_wrap "$W"
check "$(grep -cxF -- "  the application and uCRM client ids: NOT WRITTEN — the private file could not be made" <<< "$OUT")" 1 "S158: the reader: NOT WRITTEN, exactly"
check "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HANDNW} — INDETERMINATE (the private file)" <<< "$OUT")" 1 "S158: N-SP6 for the owner: the file could not be written, the readings run again for the ids, INDETERMINATE, exactly (S61's line)"
hasnt "$OUT" "N-SP6's private file (" "S158: no private file named"
check "$(ls "$SB/logs/"services-path-readings-*-ids.txt* 2>/dev/null | wc -l)" 0 "S158: nothing in the log folder (no -ids.txt, no -ids.txt.part)"
hasnt "$OUT" "private folder" "S158: no wrapper line about a private folder of ids: the reader removed what it made"
check "$RC" 3 "S158: exit 3"

scen S159 "the private file's rename failing (a probe copy): NOT WRITTEN, nothing named, kept or left" 6
mkcopy S159 php "@rename(\$pfp, \$pf)" "false" && run_wrap "$W"
check "$(grep -cxF -- "  the application and uCRM client ids: NOT WRITTEN — the private file could not be made" <<< "$OUT")" 1 "S159: the reader: NOT WRITTEN, exactly"
check "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HANDNW} — INDETERMINATE (the private file)" <<< "$OUT")" 1 "S159: N-SP6 for the owner: the file could not be written, the readings run again for the ids, INDETERMINATE, exactly (S61's line)"
hasnt "$OUT" "N-SP6's private file (" "S159: no private file named"
check "$(ls "$SB/logs/"services-path-readings-*-ids.txt* 2>/dev/null | wc -l)" 0 "S159: nothing in the log folder (no -ids.txt, no -ids.txt.part)"
hasnt "$OUT" "private folder" "S159: no wrapper line about a private folder of ids: the reader removed what it made"
check "$RC" 3 "S159: exit 3"

# ── Round 14: the reader stopped between its write and its rename (root docs/83 §7.1) ──
# exit(137) ends the reader at once (its shutdown function removes the book's copy, as on any exit): the fake docker
# execs php, so docker exec ends with 137, which the wrapper reads as its own (not 0, 2, 3 or 255): "did not finish"
scen S160 "the reader stopped between its write and its rename (a probe copy: a cut line to ids.txt.part, then exit 137): did not finish, NOT CLEAN, the ids not kept, nothing named, kept or left" 9
mkcopy S160 php "@file_put_contents(\$pfp, \$body) === strlen(\$body)" "(@file_put_contents(\$pfp, \"still live\\tapplication 4101\\tclient 60\") && exit(137))" && run_wrap "$W"
check "$(grep -cxF -- "  in all: still live: 2 · not ended: 1 · none live: 3" <<< "$OUT")" 1 "S160: the reader reached N-SP6's counts (the in-all line, exactly)"
hasnt "$OUT" "  the application and uCRM client ids: " "S160: the reader stopped at the private file: its ids line never printed"
check "$(grep -cxF -- "== the reader did not finish: docker exec ended with exit 137 (the container, its php or a signal stopped it) — its readings are not all made ==" <<< "$OUT")" 1 "S160: the wrapper: the reader did not finish (exit 137), exactly"
check "$(grep -cxF -- "== NOT CLEAN: the container held 1 private folder(s) of ids whose file was not kept here: removed, unseen — send the log ==" <<< "$OUT")" 1 "S160: the wrapper: NOT CLEAN, its private folder of ids removed unseen, exactly (the cut file was never named ids.txt)"
check "$(grep -cxF -- "$N6NK" <<< "$OUT")" 1 "S160: the wrapper: the not-kept line, exactly"
hasnt "$OUT" "N-SP6's private file (" "S160: no private file named"
check "$(ls "$SB/logs/"services-path-readings-*-ids.txt* 2>/dev/null | wc -l)" 0 "S160: nothing in the log folder (no -ids.txt, no -ids.txt.part)"
check "$(leftover)" 0 "S160: nothing left in the container's /tmp (no private folder, no copy of the book)"
check "$RC" 3 "S160: exit 3"

# ── Round 16: Q11, a code uCRM refuses; the probe form's control and (c)'s (root docs/83 §5; R20-R24) ──
cx() { grep -cxF -- "$1" <<< "$OUT"; }   # how many lines of the last run's output are exactly $1
# how many lines of the last run's output say a code is refused by uCRM (not the INDETERMINATE lines that say it is not)
refd() { grep -F 'refused by uCRM' <<< "$OUT" \
  | grep -vcF -e 'not "refused by uCRM"' -e 'no code is read "refused by uCRM"'; }
N4NONE08="  asked by code, none exists at: 0, 8"
N4HELD="  asked by code, HTTP 400 at: 9 — judged in N-SP4 below, by root docs/83 §5's rule for a code uCRM refuses"
N4CTL="  the probe form's control, at each code 0-9 the full list shows: a row at each (1, 2, 3, 4, 5, 6, 7)"
N4REFD="  refused by uCRM at: 9 (HTTP 400 to each of the 12 request(s) at it; every other code answered)"
N4REFC="  (c) by code: statuses[] honoured in every answer read; 11 refused by uCRM (at 9: HTTP 400 ×11), not counted as not read"
N4REFCL="${N4CLEAN}; code 9 refused by uCRM"
N4REFOWN="  N-SP4: CLEAN — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8; code 9 refused by uCRM; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE}"
N4OWNC="  N-SP4: CLEAN — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE}"
N4OWNI="  N-SP4: INDETERMINATE — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at "   # a head
N4NSA="  INDETERMINATE — code(s) not settled by asking"
N4P9="  PARTIAL — code(s) not settled by asking: 9 (HTTP 400)"
N4C11="  PARTIAL — 11 (c) or (d) answer(s) not had"
N4Q="  INDETERMINATE — HTTP 400 at code "
N4CLASH="  INDETERMINATE — REFUSABLE shares code(s) 3 with LIVE or ENDED: no code is read \"refused by uCRM\""
N4NC9="  N-SP4: NOT CLEAN — missing 2: 1; cut 1; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8; code 9 refused by uCRM; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE}"   # round 17: S170
# N4CTL0: defined before S32 since round 18, where first used
REQ400='  uCRM: 177 GET, 5 answered from memory, 23 failed (no connection or an HTTP error) (of them, HTTP 405 on clients/{id}/services, as N-SP2 expects: 11; HTTP 400 at code 9, read by N-SP4 as refused by uCRM: 12), 0 not asked (this run'"'"'s limits), 0 request(s) refused by this reader (must be 0) · the store: 0 call(s) refused by this reader (must be 0)'

scen S161 "Q11 (H1): the 2 Jan shape (the probe at 9 and every (c) at 9 answer HTTP 400, every other request answers): CLEAN, code 9 refused by uCRM, exit 0; with --after, Part U's held; beside it the default run (H12): CLEAN, exactly, with the probe form's control" 28
run_wrap "$WRAP"
check "$(cx "$N4CTL")" 1 "S161 (H12): the default run: the probe form's control, a row at each code the full list shows, exactly"
check "$(cx "$N4CLEAN")" 1 "S161 (H12): the default run: CLEAN, exactly (no refusal said)"
check "$(cx "$N4OWNC")" 1 "S161 (H12): the default run: N-SP4 for the owner, exactly"
check "$(cx "$REQ")" 1 "S161 (H12): the default run: 177 GETs (170, and one control at each of the 7 codes the full list shows), exactly"
check "$(refd)" 0 "S161 (H12): the default run: no refusal anywhere"
build r400k9; run_wrap "$WRAP"; build
check "$(cx "$N4NONE08")" 1 "S161 (H1): (b): none exists at 0 and 8 alone, exactly"
check "$(cx "$N4HELD")" 1 "S161 (H1): (b): the HTTP 400 at 9 held back for N-SP4, exactly"
check "$(cx "$N4CTL")" 1 "S161 (H1): the probe form's control holds, exactly"
check "$(cx "  none exists at: 0, 8")" 1 "S161 (H1): N-SP4: none exists at 0 and 8 alone (never at 9), exactly"
check "$(cx "$N4REFD")" 1 "S161 (H1): refused by uCRM at 9, exactly"
check "$(cx "$N4REFC")" 1 "S161 (H1): (c) at 9: refused by uCRM, by code and kind, not counted as not read, exactly"
check "$(cx "$N4REFCL")" 1 "S161 (H1): CLEAN, code 9 refused by uCRM, exactly"
check "$(cx "$N4REFOWN")" 1 "S161 (H1): N-SP4 for the owner, exactly"
check "$(refd)" 5 "S161 (H1): the refusal said five times — refused at, (c), CLEAN, the owner's line, the requests line (refd()'s control)"
check "$(cx "$REQ400")" 1 "S161 (H1): the requests: 23 failed (11 HTTP 405, 12 HTTP 400 read by N-SP4 as refused), exactly"
check "$(cx "  failed or not JSON, services by clients/services?clientId=: HTTP 400: 11"):$(cx "  failed or not JSON, services asked by code: HTTP 400: 1"):$(grep -c 'failed or not JSON, the services list' <<< "$OUT")" "1:1:0" "S161 (H1): the failures by path: 11 with clientId=, 1 asked by code (the probe: round 21, its own family, never the services list's)"
check "$(grep -cE '^  (PARTIAL|INDETERMINATE) — ' <<< "$OUT")" 0 "S161 (H1): no PARTIAL and no INDETERMINATE line anywhere"
check "$(grep -cE 'exists at:? 0, 8, 9' <<< "$OUT")" 0 "S161 (H1): never \"none exists\" at 9"
check "$(cx "$N7OWN")" 1 "S161 (H1): round 22: N-SP7 made, exactly (no (c) at a live code ignored its filter; the control's rows matched)"
has "$OUT" "== done: every reading made — send the log ==" "S161 (H1): every reading made"
check "$(lastowner)" "$PARTU0" "S161 (H1): Part U: not decided by this run (before deployment)"
check "$RC" 0 "S161 (H1): exit 0"
build r400k9; instlib; run_wrap "$WRAP" --after; uninstlib; build
check "$(cx "$N4REFOWN")" 1 "S161 (H1, --after): N-SP4 for the owner, exactly"
check "$(cx "  uCRM: 176 GET, 11 answered from memory, 23 failed (no connection or an HTTP error) (of them, HTTP 405 on clients/{id}/services, as N-SP2 expects: 11; HTTP 400 at code 9, read by N-SP4 as refused by uCRM: 12), 0 not asked (this run's limits), 0 request(s) refused by this reader (must be 0) · the store: 0 call(s) refused by this reader (must be 0)")" 1 "S161 (H1, --after): the requests, exactly"
check "$(lastowner)" "${PARTUP}${PARTUH}" "S161 (H1, --after): Part U, this script's part: held, if the log's == exit N == line below reads == exit 0 =="
hasnt "$OUT" "$PUANY" "S161 (H1, --after): exit 0: no NOT held from the wrapper"
check "$(cx "== exit 0 ==")" 1 "S161 (H1, --after): the log's == exit 0 == line"
check "$RC" 0 "S161 (H1, --after): exit 0"

scen S162 "Q11: an HTTP 400 from the probe at 9 alone (H2), from every (c) at 9 alone (H3), and at 9 with one (c) there answering 500 (H4): INDETERMINATE, each naming the condition that failed, never refused" 19
build p400k9; run_wrap "$WRAP"; build
check "$(cx "$N4HELD")" 1 "S162 (H2): (b): the HTTP 400 at 9 held back, exactly"
check "$(cx "  none exists at: INDETERMINATE")" 1 "S162 (H2): none exists at: INDETERMINATE"
check "$(cx "$N4NSA")" 1 "S162 (H2): INDETERMINATE: a code not settled by asking, exactly"
check "$(cx "${N4Q}9, not \"refused by uCRM\": not every (c) at 9 answered HTTP 400 (answered: 11)")" 1 "S162 (H2): INDETERMINATE: every (c) at 9 answered, exactly"
check "$(cx "$N4P9")" 1 "S162 (H2): PARTIAL: code 9 not settled by asking (HTTP 400), once, exactly"
check "$(cx "${N4OWNI}INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: code(s) not settled by asking; HTTP 400 at code 9, not \"refused by uCRM\": not every (c) at 9 answered HTTP 400 (answered: 11)")" 1 "S162 (H2): N-SP4 for the owner, exactly"
check "$(refd):$RC" "0:3" "S162 (H2): never refused; exit 3"
build c400k9; run_wrap "$WRAP"; build
check "$(cx "  asked by code, none exists at: 0, 8, 9")" 1 "S162 (H3): the probe at 9 answered []: none exists there, exactly"
check "$(cx "  (c) by code: statuses[] honoured in every answer read; 11 not read (at 9: HTTP 400 ×11)")" 1 "S162 (H3): (c)'s failures by code and kind, not the refusal, exactly"
check "$(cx "${N4Q}9, not \"refused by uCRM\": the probe at 9 did not answer HTTP 400 (answered)")" 1 "S162 (H3): INDETERMINATE: the probe at 9 answered, exactly"
check "$(cx "$N4C11")" 1 "S162 (H3): PARTIAL: the 11 (c) answers not had, exactly"
hasnt "$OUT" "asked by code, HTTP 400 at:" "S162 (H3): (b) holds nothing back"
check "$(refd):$RC" "0:3" "S162 (H3): never refused; exit 3"
build r400k9 c500; run_wrap "$WRAP"; build
check "$(cx "  (c) by code: statuses[] honoured in every answer read; 11 not read (at 9: HTTP 400 ×10, HTTP 500 ×1)")" 1 "S162 (H4): (c)'s failures by code and kind, exactly"
check "$(cx "${N4Q}9, not \"refused by uCRM\": not every (c) at 9 answered HTTP 400 (HTTP 500: 1)")" 1 "S162 (H4): INDETERMINATE: one (c) at 9 answered 500, exactly"
check "$(cx "$N4P9"):$(cx "$N4C11")" "1:1" "S162 (H4): PARTIAL twice: code 9 not settled by asking; the 11 (c) answers not had"
check "$(cx "$N4NSA")" 1 "S162 (H4): INDETERMINATE: a code not settled by asking"
check "$(refd)" 0 "S162 (H4): never refused"
check "$RC" 3 "S162 (H4): exit 3"

scen S163 "Q11: an HTTP 400 at a code not REFUSABLE — at 3 where the full list does not show it (H5), where it does, and at 7 (H6): INDETERMINATE, never refused" 15
build no3 r400k3; run_wrap "$WRAP"; build
check "$(cx "  PARTIAL — code(s) not settled by asking: 3 (HTTP 400)")" 1 "S163 (H5): (b): a 400 at 3 is PARTIAL there, once, exactly"
hasnt "$OUT" "asked by code, HTTP 400 at:" "S163 (H5): (b) holds nothing back at 3"
check "$(cx "${N4Q}3, not \"refused by uCRM\": code 3 is not one uCRM may refuse (REFUSABLE: 9)")" 1 "S163 (H5): INDETERMINATE: 3 is not REFUSABLE, exactly"
check "$(cx "  (c) by code: statuses[] honoured in every answer read; 11 not read (at 3: HTTP 400 ×11)")" 1 "S163 (H5): (c) at 3: not read, by code and kind, exactly"
check "$(cx "$N4NSA"):$(cx "$N4C11")" "1:1" "S163 (H5): INDETERMINATE (not settled by asking); PARTIAL (the 11 (c) answers not had)"
check "$(refd):$RC" "0:3" "S163 (H5): never refused; exit 3"
build r400k3; run_wrap "$WRAP"; build
check "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 3 (HTTP 400)")" 1 "S163 (3 shown): the probe form's control not had at 3, exactly"
check "$(cx "${N4Q}3, not \"refused by uCRM\": code 3 is not one uCRM may refuse (REFUSABLE: 9)")" 1 "S163 (3 shown): INDETERMINATE: 3 is not REFUSABLE, exactly"
check "$(cx "  INDETERMINATE — the probe form's control not had at code(s) 3 (HTTP 400)"):$(cx "  INDETERMINATE — (c)'s control not shown at code 3")" "1:1" "S163 (3 shown): both controls not had at 3"
check "$(refd):$RC" "0:3" "S163 (3 shown): never refused; exit 3"
build no7 r400k7; run_wrap "$WRAP"; build
check "$(cx "  PARTIAL — code(s) not settled by asking: 7 (HTTP 400)")" 1 "S163 (H6): (b): a 400 at 7 is PARTIAL there, exactly"
check "$(cx "${N4Q}7, not \"refused by uCRM\": code 7 is not one uCRM may refuse (REFUSABLE: 9)")" 1 "S163 (H6): INDETERMINATE: 7 is not REFUSABLE, exactly"
check "$(cx "  (c) by code: statuses[] honoured in every answer read; 11 not read (at 7: HTTP 400 ×11)")" 1 "S163 (H6): (c) at 7: not read, by code and kind, exactly"
check "$(refd)" 0 "S163 (H6): never refused"
check "$RC" 3 "S163 (H6): exit 3"

scen S164 "Q11 (H7): the 2 Jan shape beside another probe answering 500 (at 8), and beside a control probe answering 500 (at 3): INDETERMINATE, never refused" 11
build r400k9 probe500k8; run_wrap "$WRAP"; build
check "$(cx "  asked by code, none exists at: 0"):$(cx "  PARTIAL — code(s) not settled by asking: 8 (HTTP 500)"):$(cx "$N4HELD")" "1:1:1" "S164 (H7): (b): none exists at 0 alone; 8 not settled; 9 held back"
check "$(cx "${N4Q}9, not \"refused by uCRM\": not every other code answered: the probe at 8 (HTTP 500)")" 1 "S164 (H7): INDETERMINATE: the probe at 8 did not answer, exactly"
check "$(cx "$N4P9")" 1 "S164 (H7): PARTIAL: code 9 not settled by asking either"
check "$(refd)" 0 "S164 (H7): never refused"
check "$RC" 3 "S164 (H7): exit 3"
# round 18 (F6): pinned, not changed — (b)'s none exists (at 0, above) is unqualified; N-SP4's is INDETERMINATE
check "$(cx "  none exists at: INDETERMINATE")" 1 "S164 (H7): N-SP4: none exists INDETERMINATE, exactly"
check "$(cx "${N4OWNI}INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: code(s) not settled by asking; HTTP 400 at code 9, not \"refused by uCRM\": not every other code answered: the probe at 8 (HTTP 500) — PARTIAL")" 1 "S164 (H7): N-SP4 for the owner, none exists at INDETERMINATE, exactly"
build r400k9 probe500k3; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": not every other code answered: the probe at 3 (HTTP 500)")" 1 "S164 (H7, a control probe): INDETERMINATE: the control at 3 did not answer, exactly"
check "$(cx "  INDETERMINATE — the probe form's control not had at code(s) 3 (HTTP 500)")" 1 "S164 (H7, a control probe): the control not had, exactly"
check "$(refd)" 0 "S164 (H7, a control probe): never refused"
check "$RC" 3 "S164 (H7, a control probe): exit 3"

scen S165 "Q11 (H8): the 2 Jan shape with this run's request limit reached (probe copies): the last sampled client not asked (161), or its (c) at 9 not asked (163) — INDETERMINATE, never refused" 8
build r400k9; mkcopy Q161 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 161;' && run_wrap "$W"; build
has "$OUT" "  PARTIAL — 1 client(s) not asked: this run's limit of 161 uCRM requests was reached" "S165 (H8, 161): one client not asked, said"
check "$(cx "${N4Q}9, not \"refused by uCRM\": 1 sampled client(s) not reached or not judged: their (c) at 9 not had")" 1 "S165 (H8, 161): INDETERMINATE: a client not reached, exactly"
check "$(cx "  (c) by code: statuses[] honoured in every answer read; 10 not read (at 9: HTTP 400 ×10)")" 1 "S165 (H8, 161): (c) at 9: 10 not read, never refused, exactly"
check "$(cx "$N4P9")" 1 "S165 (H8, 161): PARTIAL: code 9 not settled by asking"
check "$(refd):$RC" "0:3" "S165 (H8, 161): never refused; exit 3"
build r400k9; mkcopy Q163 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 163;' && run_wrap "$W"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": not every (c) at 9 answered HTTP 400 (not asked: 1)")" 1 "S165 (H8, 163): INDETERMINATE: one (c) at 9 not asked, exactly"
check "$(refd)" 0 "S165 (H8, 163): never refused"
check "$RC" 3 "S165 (H8, 163): exit 3"

scen S166 "Q11 (H9): the 2 Jan shape beside a row at 9 in (a) or in the full list; the full list not to its end, not read, or holding a row with no integer code (its client not sampled: round 19's lacking-row check decides when it is, S184); an (a) not read; a (c) the rule refuses — INDETERMINATE, never refused" 14
build r400k9 a9; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": an (a) or (c) answer holds a row at 9")" 1 "S166 (H9, a9): INDETERMINATE: an (a) row at 9, exactly"
check "$(refd):$RC" "0:3" "S166 (H9, a9): never refused; exit 3"
build r400k9 b9; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": the full list holds a row at 9")" 1 "S166 (H9, b9): INDETERMINATE: a row at 9 in the full list, exactly"
check "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 9 (HTTP 400)")" 1 "S166 (H9, b9): the probe form's control at 9: not had, exactly"
check "$(refd):$RC" "0:3" "S166 (H9, b9): never refused; exit 3"
build r400k9 b-endless; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": the full list was not read to its end")" 1 "S166 (b-endless): INDETERMINATE: the full list not to its end, exactly"
check "$(refd):$RC" "0:3" "S166 (b-endless): never refused; exit 3"
build r400k9 b-fail; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": the probe at 9 did not answer HTTP 400 (not asked)")" 1 "S166 (b-fail): INDETERMINATE: no probe asked (the full list not read), exactly — never \"answered\""
check "$(refd):$RC" "0:3" "S166 (b-fail): never refused; exit 3"
build r400k9 leadlive bstrlead nochat405; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": the full list holds 1 row(s) with no integer clientId, id or status (not counted): a row at 9 is not ruled out")" 1 "S166 (a row with no integer clientId, its client not sampled): INDETERMINATE, exactly"
build r400k9 a500; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": an (a) or (c) answer not read: a row at 9 is not ruled out")" 1 "S166 (a500): INDETERMINATE: an (a) not read, exactly"
check "$(refd):$RC" "0:3" "S166 (a500): never refused; exit 3"
build r400k9 crefk1; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": an (a) or (c) answer not read: a row at 9 is not ruled out")" 1 "S166 (crefk1): INDETERMINATE: a (c) the rule refuses, exactly"
check "$(refd):$RC" "0:3" "S166 (crefk1): never refused; exit 3"

scen S167 "R21 (H10): the probe form's control — answering [] at a code the full list shows (3), and answering 500 there: INDETERMINATE; beside the 2 Jan shape, code 9 is then never refused" 11
build probe-empty3; run_wrap "$WRAP"; build
check "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 3 (no row)")" 1 "S167 (H10, []): the control not shown at 3, exactly"
check "$(cx "  INDETERMINATE — the probe form shows no row where the list shows one, at code(s) 3")" 1 "S167 (H10, []): INDETERMINATE, exactly"
check "$(cx "${N4OWNI}INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: the probe form shows no row where the list shows one, at code(s) 3")" 1 "S167 (H10, []): N-SP4 for the owner, exactly (none exists INDETERMINATE: the control does not hold)"
check "$(cx "  asked by code, none exists at: 0, 8, 9 (INDETERMINATE: the probe form's control does not hold)"):$(cx "  none exists at: INDETERMINATE")" "1:1" "S167 (H10, []): none exists INDETERMINATE in (b) and in N-SP4, exactly"
check "$RC" 3 "S167 (H10, []): exit 3"
build probe500k3; run_wrap "$WRAP"; build
check "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 3 (HTTP 500)")" 1 "S167 (H10, 500): the control not had at 3, exactly"
check "$(cx "  INDETERMINATE — the probe form's control not had at code(s) 3 (HTTP 500)")" 1 "S167 (H10, 500): INDETERMINATE, exactly"
check "$RC" 3 "S167 (H10, 500): exit 3"
build r400k9 probe-empty3; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": the probe form's control does not hold (no row at 3)")" 1 "S167 (H10, [], the 2 Jan shape): INDETERMINATE at 9, exactly"
check "$(cx "  INDETERMINATE — the probe form shows no row where the list shows one, at code(s) 3")" 1 "S167 (H10, [], the 2 Jan shape): the control's own line too"
check "$(refd):$RC" "0:3" "S167 (H10, [], the 2 Jan shape): never refused; exit 3"

scen S168 "R22 (H11): (c)'s control — a client's (c) at 1 answering [] though its (a) holds a row there; every (c) at 6 answering 500: INDETERMINATE (the failed (c) answers stay PARTIAL); beside the 2 Jan shape, code 9 is then never refused" 11
build cempty1; run_wrap "$WRAP"; build
check "$(cx "  INDETERMINATE — (c) at a code a client's (a) holds lacks one of those rows (clients, by code: 1: 1)")" 1 "S168 (H11, cempty1): INDETERMINATE, exactly"
check "$(cx "  (c) by code: statuses[] honoured in every answer read")" 1 "S168 (H11, cempty1): every (c) answer read; none failed"
check "$(cx "${N4OWNI}0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: (c) at a code a client's (a) holds lacks one of those rows (clients, by code: 1: 1)")" 1 "S168 (H11, cempty1): N-SP4 for the owner, exactly"
check "$RC" 3 "S168 (H11, cempty1): exit 3"
build c500k6; run_wrap "$WRAP"; build
check "$(cx "  (c) by code: statuses[] honoured in every answer read; 11 not read (at 6: HTTP 500 ×11)")" 1 "S168 (H11, c500k6): (c) at 6: not read, by code and kind, exactly"
check "$(cx "  INDETERMINATE — (c)'s control not shown at code 6"):$(cx "$N4C11")" "1:1" "S168 (H11, c500k6): INDETERMINATE (no (c) at 6 read); PARTIAL (the 11 not had)"
check "$(cx "${N4OWNI}0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: (c)'s control not shown at code 6 — PARTIAL")" 1 "S168 (H11, c500k6): N-SP4 for the owner, exactly"
check "$RC" 3 "S168 (H11, c500k6): exit 3"
build r400k9 cempty1; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": (c)'s control does not hold")" 1 "S168 (H11, cempty1, the 2 Jan shape): INDETERMINATE at 9, exactly"
check "$(cx "  INDETERMINATE — (c) at a code a client's (a) holds lacks one of those rows (clients, by code: 1: 1)")" 1 "S168 (H11, cempty1, the 2 Jan shape): the control's own line too"
check "$(refd):$RC" "0:3" "S168 (H11, cempty1, the 2 Jan shape): never refused; exit 3"

scen S169 "Q11's run-time check (R20): REFUSABLE sharing code 3 with LIVE (a probe copy: REFUSABLE = [9, 3]) — INDETERMINATE on every run; a 400 at 9 or at 3 never refused; with the check removed, the LIVE/ENDED test still refuses 3" 12
build r400k9; mkcopy Q169 php 'const REFUSABLE = [9];' 'const REFUSABLE = [9, 3];' && run_wrap "$W"; build
check "$(cx "$N4CLASH")" 1 "S169 (9): the clash, INDETERMINATE, exactly"
check "$(cx "${N4Q}9, not \"refused by uCRM\": REFUSABLE shares a code with LIVE or ENDED, so no code is refused")" 1 "S169 (9): INDETERMINATE at 9: no code is refused, exactly"
check "$(cx "$N4P9")" 1 "S169 (9): (b): 9 not settled by asking, PARTIAL there (nothing held back)"
check "$(grep -c 'asked by code, HTTP 400 at:' <<< "$OUT"):$(refd):$RC" "0:0:3" "S169 (9): nothing held back; never refused; exit 3"
build no3 r400k3; mkcopy Q169 php 'const REFUSABLE = [9];' 'const REFUSABLE = [9, 3];' && run_wrap "$W"; build
check "$(cx "$N4CLASH")" 1 "S169 (3): the clash, INDETERMINATE, exactly"
check "$(cx "${N4Q}3, not \"refused by uCRM\": REFUSABLE shares a code with LIVE or ENDED, so no code is refused")" 1 "S169 (3): INDETERMINATE at 3: no code is refused, exactly"
check "$(refd):$RC" "0:3" "S169 (3): never refused; exit 3"
# round 17 (F6): the run-time check removed as well (R236's shape; the LIVE/ENDED test kept), on the build holding 3
build no3 r400k3; mkcopy Q169b php 'const REFUSABLE = [9];' 'const REFUSABLE = [9, 3];' "\$refusable = \$refClash === [] ? REFUSABLE : [];" "\$refusable = REFUSABLE; \$refClash = [];" && run_wrap "$W"; build
check "$(cx "${N4Q}3, not \"refused by uCRM\": code 3 is one the plugin relies on (LIVE, ENDED: 1, 3, 2, 5)")" 1 "S169 (3, no run-time check): INDETERMINATE at 3 by the LIVE/ENDED test, exactly"
check "$(refd):$RC" "0:3" "S169 (3, no run-time check): never refused; exit 3"
mkcopy Q169 php 'const REFUSABLE = [9];' 'const REFUSABLE = [9, 3];' && run_wrap "$W"
check "$(cx "$N4CLASH")" 1 "S169 (no HTTP 400 at all): the clash is INDETERMINATE still, exactly"
check "$(cx "${N4OWNI}0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: REFUSABLE shares code(s) 3 with LIVE or ENDED: no code is read \"refused by uCRM\"")" 1 "S169 (no HTTP 400 at all): N-SP4 for the owner, exactly"
check "$RC" 3 "S169 (no HTTP 400 at all): exit 3"
scen_close

scen S170 "round 17 (F8): the 2 Jan shape with no client in the sample — the held PARTIAL once; beside a NOT CLEAN reading (exit 0; --after: Part U NOT held) and a PARTIAL one — the refusal on the owner line whatever its word" 12
build quiet nosvc r400k9; run_wrap "$WRAP"; build
check "$(cx "$N4HELD")" 1 "S170 (no sample): (b): the HTTP 400 at 9 held back for N-SP4, exactly"
check "$(cx "$N4P9")" 1 "S170 (no sample): PARTIAL: code 9 not settled by asking, once, exactly"
check "$(cx "  N-SP4: INDETERMINATE (no client in the sample)")" 1 "S170 (no sample): N-SP4 for the owner, exactly"
check "$(refd):$RC" "0:3" "S170 (no sample): never refused; exit 3"
build r400k9 omit; run_wrap "$WRAP"; build
check "$(cx "$N4NC9")" 1 "S170 (NOT CLEAN): N-SP4 for the owner, exactly, with code 9 refused by uCRM"
check "$(cx "$N4REFD")" 1 "S170 (NOT CLEAN): refused by uCRM at 9, exactly"
check "$RC" 0 "S170 (NOT CLEAN): exit 0 (a result)"
build r400k9 omit; instlib; run_wrap "$WRAP" --after; uninstlib; build
check "$(cx "$N4NC9")" 1 "S170 (NOT CLEAN, --after): N-SP4 for the owner, exactly, with code 9 refused by uCRM"
check "$(lastowner)" "${PARTUP}NOT held (N-SP4 not CLEAN)${PARTUE}" "S170 (NOT CLEAN, --after): Part U NOT held, N-SP4 named"
check "$RC" 0 "S170 (NOT CLEAN, --after): exit 0"
build r400k9 d500; run_wrap "$WRAP"; build
check "$(cx "  N-SP4: PARTIAL — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8; code 9 refused by uCRM; (d) ignored: 6 · not telling (no row at another code): 4 · not read: 1${N4NOTE} — PARTIAL")" 1 "S170 (PARTIAL): N-SP4 for the owner, exactly, with code 9 refused by uCRM"
check "$(cx "$N4REFD"):$RC" "1:3" "S170 (PARTIAL): refused by uCRM at 9; exit 3"

scen S171 "round 17 (F2): the controls shown at no code — a full list at code 10 alone (the probe form's control: none to ask): INDETERMINATE; beside the 2 Jan shape, with no service anywhere, with a code the full list leaves out, and with (a) empty for everyone: never refused; none exists INDETERMINATE (the control asked at no code)" 14
build only10; run_wrap "$WRAP"; build
check "$(cx "  the probe form's control, at each code 0-9 the full list shows: none to ask")" 1 "S171 (only10): the probe form's control: none to ask, exactly"
check "$(cx "$N4CTL0")" 1 "S171 (only10): INDETERMINATE: the control shown at no code, exactly"
check "$(cx "  N-SP4: INDETERMINATE — missing none; cut 0; codes that exist 10; none exists at INDETERMINATE; (d) ignored: 9 · not telling (no row at another code): 1${N4NOTE} — INDETERMINATE: the probe form's control was shown at no code (the full list shows no code 0-9 to ask it at)")" 1 "S171 (only10): N-SP4 for the owner, exactly"
check "$(cx "  asked by code, none exists at: 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 (INDETERMINATE: the probe form's control was shown at no code)")" 1 "S171 (only10): (b)'s none exists INDETERMINATE, exactly"
check "$(cx "  none exists at: INDETERMINATE")" 1 "S171 (only10): N-SP4's none exists INDETERMINATE, exactly"
check "$(cx "$N4CLEAN"):$RC" "0:3" "S171 (only10): never CLEAN; exit 3"
build only10 r400k9; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": the probe form's control was shown at no code")" 1 "S171 (only10, the 2 Jan shape): INDETERMINATE at 9, exactly"
check "$(refd):$RC" "0:3" "S171 (only10, the 2 Jan shape): never refused; exit 3"
build nosvc r400k9; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": the probe form's control was shown at no code")" 1 "S171 (no service anywhere, the 2 Jan shape): INDETERMINATE at 9, exactly"
check "$(refd):$RC" "0:3" "S171 (no service anywhere, the 2 Jan shape): never refused; exit 3"
build only10 keep1 bomit6001 r400k9; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": the probe form's control was shown at no code")" 1 "S171 (code 1 left out of a list at 10, the 2 Jan shape): INDETERMINATE at 9, exactly"
check "$(refd):$RC" "0:3" "S171 (code 1 left out of a list at 10, the 2 Jan shape): never refused; exit 3"
build empty-all r400k9; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": (c)'s control was shown at no code")" 1 "S171 ((a) empty for everyone, the 2 Jan shape): INDETERMINATE at 9, exactly"
check "$(refd):$RC" "0:3" "S171 ((a) empty for everyone, the 2 Jan shape): never refused; exit 3"

scen S172 "round 17 (F3): every (c) at 0 answering 500 — beside the 2 Jan shape, never refused (not every other code answered); beside every (c) at 6 answering 500 too, each said by code, and (c)'s control not shown at 6 alone" 9
build r400k9 c500k0; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": not every other code answered: (c) at 0 (11 not had)")" 1 "S172 (c500k0, the 2 Jan shape): INDETERMINATE at 9, exactly"
check "$(cx "  (c) by code: statuses[] honoured in every answer read; 22 not read (at 0: HTTP 500 ×11; at 9: HTTP 400 ×11)")" 1 "S172 (c500k0, the 2 Jan shape): (c)'s failures by code and kind, exactly"
check "$(refd):$RC" "0:3" "S172 (c500k0, the 2 Jan shape): never refused; exit 3"
# round 18 (F6): pinned, not changed — (b)'s none exists unqualified; N-SP4's INDETERMINATE (the rule failed at 9)
check "$(cx "$N4NONE08")" 1 "S172 (c500k0, the 2 Jan shape): (b): none exists at 0, 8, unqualified, exactly"
check "$(cx "  none exists at: INDETERMINATE")" 1 "S172 (c500k0, the 2 Jan shape): N-SP4: none exists INDETERMINATE, exactly"
check "$(cx "${N4OWNI}INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: code(s) not settled by asking; HTTP 400 at code 9, not \"refused by uCRM\": not every other code answered: (c) at 0 (11 not had) — PARTIAL")" 1 "S172 (c500k0, the 2 Jan shape): N-SP4 for the owner, none exists at INDETERMINATE, exactly"
build c500k0 c500k6; run_wrap "$WRAP"; build
check "$(cx "  (c) by code: statuses[] honoured in every answer read; 22 not read (at 0: HTTP 500 ×11; at 6: HTTP 500 ×11)")" 1 "S172 (c500k0 c500k6): (c)'s failures by code and kind, exactly"
check "$(cx "  INDETERMINATE — (c)'s control not shown at code 6")" 1 "S172 (c500k0 c500k6): (c)'s control not shown at 6 (0 is no code that exists), exactly"
check "$(grep -c "(c)'s control not shown at codes" <<< "$OUT"):$RC" "0:3" "S172 (c500k0 c500k6): never the plural line; exit 3"

scen S173 "round 17 (F5): the probe form's control answering a row of another code (at 3): INDETERMINATE, none exists too; beside the 2 Jan shape, code 9 is then never refused" 7
build probe-other3; run_wrap "$WRAP"; build
check "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 3 (a row of another code)")" 1 "S173 (probe-other3): the control not shown at 3, exactly"
check "$(cx "  INDETERMINATE — the probe form shows no row where the list shows one, at code(s) 3")" 1 "S173 (probe-other3): INDETERMINATE, exactly"
check "$(cx "  asked by code, none exists at: 0, 8, 9 (INDETERMINATE: the probe form's control does not hold)")" 1 "S173 (probe-other3): (b): none exists INDETERMINATE, exactly"
check "$(cx "$N4CLEAN"):$RC" "0:3" "S173 (probe-other3): never CLEAN; exit 3"
build r400k9 probe-other3; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": the probe form's control does not hold (no row at 3)")" 1 "S173 (probe-other3, the 2 Jan shape): INDETERMINATE at 9, exactly"
check "$(cx "  asked by code, none exists at: 0, 8 (INDETERMINATE: the probe form's control does not hold)")" 1 "S173 (probe-other3, the 2 Jan shape): (b): none exists INDETERMINATE, exactly"
check "$(refd):$RC" "0:3" "S173 (probe-other3, the 2 Jan shape): never refused; exit 3"

scen S174 "round 17 (F7): a (c) row at 9 that its client's (a) lacks (statuses[] ignored there): beside the 2 Jan shape, code 9 is never refused" 3
build r400k9 cign9; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": an (a) or (c) answer holds a row at 9")" 1 "S174 (cign9, the 2 Jan shape): INDETERMINATE at 9, exactly"
check "$(cx "  (c) by code: statuses[] IGNORED in 1 answer(s) (a row of another code); 11 not read (at 9: HTTP 400 ×11)")" 1 "S174 (cign9, the 2 Jan shape): (c): the ignored answer and the 11 at 9, exactly"
check "$(refd):$RC" "0:3" "S174 (cign9, the 2 Jan shape): never refused; exit 3"

scen S175 "round 17 (F9, F10): none exists under a probe form's control not had: INDETERMINATE in (b), in N-SP4 and for the owner; the requests line's HTTP 400 read as refused, with no HTTP 405 beside it" 5
build probe500k3; run_wrap "$WRAP"; build
check "$(cx "  asked by code, none exists at: 0, 8, 9 (INDETERMINATE: the probe form's control does not hold)")" 1 "S175 (probe500k3): (b): none exists INDETERMINATE, exactly"
check "$(cx "  none exists at: INDETERMINATE")" 1 "S175 (probe500k3): N-SP4: none exists INDETERMINATE, exactly"
check "$(cx "${N4OWNI}INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: the probe form's control not had at code(s) 3 (HTTP 500)")" 1 "S175 (probe500k3): N-SP4 for the owner, exactly"
build r400k9 percli; run_wrap "$WRAP"; build
check "$(cx "  uCRM: 177 GET, 5 answered from memory, 12 failed (no connection or an HTTP error) (of them, HTTP 400 at code 9, read by N-SP4 as refused by uCRM: 12), 0 not asked (this run's limits), 0 request(s) refused by this reader (must be 0) · the store: 0 call(s) refused by this reader (must be 0)")" 1 "S175 (percli, the 2 Jan shape): the requests: no HTTP 405, the 12 HTTP 400 read as refused, exactly"
check "$(cx "$N4REFD")" 1 "S175 (percli, the 2 Jan shape): refused by uCRM at 9, exactly"

scen S176 "round 17 (F5): the PHP notice check's control — phpnotes() on each form; a probe copy that provokes seven warnings (the control's not-a-list branch dropped, on probeobj) is recorded, then its record removed" 4
check "$(phpnotes "$(printf '%s\n' '  (a PHP notice or warning at line 9 of x.php — its text is not printed)' 'PHP Warning:  x in y on line 1' 'Warning: x in y on line 1' 'Deprecated: x in y on line 1' 'Fatal error: x in y on line 1' '  a line that says Warning only' '== done: 7 PHP notice(s) — send the log ==')")" 5 "S176: phpnotes() counts each of the five forms, and neither of the two other lines"
build probeobj; mkcopy Q176 php "        elseif (\$row === null || !is_int(\$row['status'] ?? null)) \$ctlNo[\$k] = 'an answer that is not a list of records';
" "" && run_wrap "$W"; build
check "$(phpnotes "$OUT"):$(phpnotes "$LOGT")" "7:7" "S176: the copy's seven warnings, in the terminal and in the log (the reader's own form)"
check "$(grep -cxF 'S176: terminal 7; log 7' "$SB/noterec" 2>/dev/null)" 1 "S176: recorded by noterec, exactly"
sed -i '/^S176: /d' "$SB/noterec"; check "$(grep -c '^S176: ' "$SB/noterec")" 0 "S176: its record removed (the check below judges every other run)"

# ── Round 18: Q11 beside a code the full list leaves out; (b)'s qualifiers; every error level (root docs/83 §5) ──
scen S177 "round 18 (F1): the 2 Jan shape beside a code the full list leaves out (hidden5): INDETERMINATE at 9, never refused" 7
build r400k9 hidden5; run_wrap "$WRAP"; build
check "$(cx "  the full list LEAVES OUT code(s) 5: asked by code, uCRM holds a service at each")" 1 "S177 (hidden5, the 2 Jan shape): the code left out, said (the control)"
check "$(cx "${N4Q}9, not \"refused by uCRM\": the full list leaves out code(s) 5 (asked by code): its lack of a row at 9 shows nothing")" 1 "S177 (hidden5, the 2 Jan shape): INDETERMINATE at 9, exactly"
check "$(grep -c 'refused by uCRM at:' <<< "$OUT")" 0 "S177 (hidden5, the 2 Jan shape): no refused by uCRM at: line"
check "$(cx "$N4P9")" 1 "S177 (hidden5, the 2 Jan shape): PARTIAL: code 9 not settled by asking, exactly"
check "$(cx "${N4OWNI}INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: code(s) not settled by asking; HTTP 400 at code 9, not \"refused by uCRM\": the full list leaves out code(s) 5 (asked by code): its lack of a row at 9 shows nothing — PARTIAL")" 1 "S177 (hidden5, the 2 Jan shape): N-SP4 for the owner, with no code 9 refused, exactly"
check "$(refd)" 0 "S177 (hidden5, the 2 Jan shape): never refused, on any line"
check "$RC" 3 "S177 (hidden5, the 2 Jan shape): exit 3"

scen S178 "round 18 (F2): the offset ignored beside the probe form's control not holding (at 3): (b)'s two qualifiers joined, exactly" 3
build bigb b-repeat probe-empty3; run_wrap "$WRAP"; build
check "$(cx "  asked by code, none exists at: 0, 8, 9 (INDETERMINATE: the full list is incomplete; the probe form's control does not hold)")" 1 "S178: (b)'s none exists with both qualifiers, exactly"
check "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 3 (no row)")" 1 "S178: the control not shown at 3, exactly"
check "$RC" 3 "S178: exit 3"

scen S179 "round 18 (F6): a probe answering 500 (at 8) alone — pinned, not changed: (b)'s none exists unqualified, N-SP4's INDETERMINATE, in N-SP4 and for the owner" 5
build probe500k8; run_wrap "$WRAP"; build
check "$(cx "  asked by code, none exists at: 0, 9")" 1 "S179 (probe500k8): (b): none exists at 0, 9, unqualified, exactly"
check "$(cx "  PARTIAL — code(s) not settled by asking: 8 (HTTP 500)")" 1 "S179 (probe500k8): 8 not settled, exactly"
check "$(cx "  none exists at: INDETERMINATE")" 1 "S179 (probe500k8): N-SP4: none exists INDETERMINATE, exactly"
check "$(cx "${N4OWNI}INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: code(s) not settled by asking")" 1 "S179 (probe500k8): N-SP4 for the owner, none exists at INDETERMINATE, exactly"
check "$(refd):$RC" "0:3" "S179 (probe500k8): never refused; exit 3"

scen S180 "round 18: R255's and R250's shapes, where no code LEAVES OUT, beside the 2 Jan shape: code 1 left out of a list at 10 and of the probe alike (the probe form's control shown at no code); the offset ignored (the full list not read to its end) — never refused" 8
build only10 keep1 bomit6001 r400k9 probe-empty1; run_wrap "$WRAP"; build
check "$(grep -c 'LEAVES OUT' <<< "$OUT")" 0 "S180: no code the full list leaves out (round 18's check cannot decide it)"
check "$(cx "  asked by code, none exists at: 0, 1, 2, 3, 4, 5, 6, 7, 8 (INDETERMINATE: the probe form's control was shown at no code)")" 1 "S180: (b): none exists INDETERMINATE, exactly"
check "$(cx "${N4Q}9, not \"refused by uCRM\": the probe form's control was shown at no code")" 1 "S180: INDETERMINATE at 9, exactly"
check "$(refd):$RC" "0:3" "S180: never refused; exit 3"
build bigb b-repeat r400k9; run_wrap "$WRAP"; build
check "$(grep -c 'LEAVES OUT' <<< "$OUT")" 0 "S180 (bigb b-repeat): no code the full list leaves out (its page read twice holds codes 1-7)"
check "$(cx "  asked by code, none exists at: 0, 8 (INDETERMINATE: the full list is incomplete)")" 1 "S180 (bigb b-repeat): (b): none exists INDETERMINATE, exactly"
check "$(cx "${N4Q}9, not \"refused by uCRM\": the full list was not read to its end")" 1 "S180 (bigb b-repeat): INDETERMINATE at 9, exactly"
check "$(refd):$RC" "0:3" "S180 (bigb b-repeat): never refused; exit 3"

scen S181 "round 18 (F5): the notice check's control for a deprecation — every error level reported in the reader's php (the fake docker adds error_reporting=-1; the wrapper's line as it is): a copy calling strlen(null) first is recorded, then its record removed" 6
mkcopy Q181 php "<?php
/**
 * services-path-readings.php — READ ONLY." "<?php
strlen(null);
/**
 * services-path-readings.php — READ ONLY." && run_wrap "$W"
check "$(grep -c '^Deprecated: strlen(): Passing null to parameter ' <<< "$OUT"):$(grep -c '^Deprecated: strlen(): Passing null to parameter ' <<< "$LOGT")" "1:1" "S181: PHP's own Deprecated, once in the terminal and once in the log"
check "$(phpnotes "$OUT"):$(phpnotes "$LOGT")" "1:1" "S181: counted by phpnotes()"
check "$(grep -cxF 'S181: terminal 1; log 1' "$SB/noterec" 2>/dev/null)" 1 "S181: recorded by noterec, exactly"
check "$(grep -c 'error_reporting' "$SB/docker.log"):$(grep -cF ' ucrm php -d display_errors=stderr -d log_errors=0 -d error_log= -d opcache.enable_cli=0 -- ' "$SB/docker.log")" "0:1" "S181: the wrapper's php line as it is (the flag is the fake docker's)"
check "$RC" 0 "S181: exit 0 (the copy otherwise ran through)"
sed -i '/^S181: /d' "$SB/noterec"; check "$(grep -c '^S181: ' "$SB/noterec")" 0 "S181: its record removed"

scen S182 "round 18 (F5): the notice check's control for trap_run — S176's probe copy (seven warnings, on probeobj), run by trap_run with a TERM taken once the readings had ended, is recorded, then its record removed" 4
build probeobj; mkcopy Q182 php "        elseif (\$row === null || !is_int(\$row['status'] ?? null)) \$ctlNo[\$k] = 'an answer that is not a list of records';
" "" && { TRAPMARKS="== services-path-readings — " TRAPSIG=TERM TRAPWHO=main trap_run; }; build
check "$(phpnotes "$TRAPOUT"):$(phpnotes "$TRAPLOG")" "7:7" "S182: the copy's seven warnings, on trap_run's terminal and in its log"
check "$(grep -cxF -- "$NOTETERM" <<< "$TRAPLOG")" 1 "S182: the TERM taken once the readings had ended (the log whole)"
check "$(grep -cxF 'S182: terminal 7; log 7' "$SB/noterec" 2>/dev/null)" 1 "S182: recorded by trap_run's noterec, exactly"
sed -i '/^S182: /d' "$SB/noterec"; check "$(grep -c '^S182: ' "$SB/noterec")" 0 "S182: its record removed (the check below judges every other run)"

# ── Round 19: Q11 beside a service row the full list lacks; "none exists" where asking contradicts (root docs/83 §5) ──
# round 19: defined where first used — S183-S186, R255 and R275-R281
N4LK="the full list lacks service row(s) a sampled client's own answer holds, at code(s) "
N4LK1="${N4Q}9, not \"refused by uCRM\": ${N4LK}1: its lack of a row at 9 shows nothing"
N4CRN="${N4Q}9, not \"refused by uCRM\": an (a) or (c) answer not read: a row at 9 is not ruled out"
scen S183 "round 19 (G1, G2): the 2 Jan shape beside a code the full list leaves out and the probe says none of (hidden5 probe-empty5): no code LEAVES OUT, yet 6003's own answers hold its code-5 row — INDETERMINATE at 9 naming code 5, never refused; N-SP4's none exists INDETERMINATE" 9
build r400k9 hidden5 probe-empty5; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": ${N4LK}5: its lack of a row at 9 shows nothing")" 1 "S183: INDETERMINATE at 9, naming code 5, exactly"
check "$(grep -c 'refused by uCRM at:' <<< "$OUT")" 0 "S183: no refused by uCRM at: line"
check "$(cx "  asked by code, none exists at: 0, 5, 8")" 1 "S183: (b)'s own line unchanged: what asking said, exactly"
check "$(cx "  none exists at: INDETERMINATE")" 1 "S183: N-SP4: none exists INDETERMINATE, exactly"
check "$(cx "  INDETERMINATE — asked by code, uCRM said none exists at 5, yet an answer holds a service there")" 1 "S183: the contradiction line unchanged, exactly"
check "$(cx "$N4P9")" 1 "S183: PARTIAL: code 9 not settled by asking, exactly"
check "$(cx "${N4OWNI}INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: code(s) not settled by asking; asked by code, uCRM said none exists at 5, yet an answer holds a service there; HTTP 400 at code 9, not \"refused by uCRM\": ${N4LK}5: its lack of a row at 9 shows nothing — PARTIAL")" 1 "S183: N-SP4 for the owner: INDETERMINATE, none exists at INDETERMINATE, no code 9 refused, exactly"
check "$(refd)" 0 "S183: never refused, on any line"
check "$RC" 3 "S183: exit 3"

scen S184 "round 19 (G1): the 2 Jan shape beside a row the full list lacks at a code it shows (bomit6001: 6001's code-1 row; code 1 still shown by 6008-6010), and beside a sampled client's rows the list gives a string clientId (6005, bstrlead) — INDETERMINATE at 9 naming code 1, never refused (the 2 Jan shape alone, refused at 9: S161 H1)" 8
build r400k9 bomit6001; run_wrap "$WRAP"; build
check "$(cx "$N4LK1")" 1 "S184 (bomit6001): INDETERMINATE at 9, naming code 1, exactly"
check "$(grep -c 'refused by uCRM at:' <<< "$OUT")" 0 "S184 (bomit6001): no refused by uCRM at: line"
check "$(grep -c 'LEAVES OUT' <<< "$OUT"):$(cx "$N4CTL")" "0:1" "S184 (bomit6001): no code the list leaves out, the probe form's control a row at each code it shows, 1 too (the control)"
check "$(cx "  none exists at: INDETERMINATE")" 1 "S184 (bomit6001): N-SP4: none exists INDETERMINATE, exactly"
check "$(cx "${N4OWNI}INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: code(s) not settled by asking; ${N4LK1#  INDETERMINATE — } — PARTIAL")" 1 "S184 (bomit6001): N-SP4 for the owner, no code 9 refused, exactly"
check "$(refd):$RC" "0:3" "S184 (bomit6001): never refused; exit 3"
build r400k9 leadlive bstrlead; run_wrap "$WRAP"; build
check "$(cx "$N4LK1"):$(grep -c 'the full list holds 1 row(s) with no integer clientId' <<< "$OUT")" "1:0" "S184 (bstrlead, 6005 sampled): INDETERMINATE at 9 naming code 1, exactly, before the reason on a row with no integer code (S166)"
check "$(refd):$RC" "0:3" "S184 (bstrlead, 6005 sampled): never refused; exit 3"

scen S185 "round 19 (G1): the row the list lacks held by one answer alone — the client's (a) (its (c) at 1 refused by the rule: crefk1), its (c) ((a) leaving it out: aomit6001), the installed read (--after, a copy of the rule planting a code-1 row for 6001) — INDETERMINATE at 9 naming code 1, never refused" 9
build r400k9 crefk1 bomit6001; run_wrap "$WRAP"; build
check "$(cx "$N4LK1")" 1 "S185 ((a) alone): INDETERMINATE at 9, naming code 1, exactly"
check "$(refd):$RC" "0:3" "S185 ((a) alone): never refused; exit 3"
build r400k9 aomit6001 bomit6001; run_wrap "$WRAP"; build
check "$(cx "$N4LK1")" 1 "S185 ((c) alone): INDETERMINATE at 9, naming code 1, exactly"
check "$(cx "  missing, by code (clients whose (a) lacks a row (b) or (c) holds): 1: 1")" 1 "S185 ((c) alone): 6001's (a) lacks the row its (c) holds (the control), exactly"
check "$(refd):$RC" "0:3" "S185 ((c) alone): never refused; exit 3"
cp "$BUILDLIB" "$SB/lib-aiplant.php"; edit "$SB/lib-aiplant.php" "        return UcrmServicesResult::read(\$answer);" "        if (\$clientId === 6001) \$answer[] = ['id' => 60011, 'clientId' => 6001, 'name' => 'PLANT_SVC_6001_AI', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1];
        return UcrmServicesResult::read(\$answer);" || bad "S185: the planting copy of the rule could not be made"
instlib "$SB/lib-aiplant.php"; build r400k9 crefk1; run_wrap "$WRAP" --after; build; uninstlib
check "$(cx "$N4LK1")" 1 "S185 (the installed read alone): INDETERMINATE at 9, naming code 1, exactly (S166's crefk1, with nothing planted: an (a) or (c) answer not read)"
check "$(cx "  N-SP3 --after: the copy and the installed read agree on 10, DIFFER on 1 — INDETERMINATE")" 1 "S185 (the installed read alone): the planted row is the installed read's alone (the control), exactly"
check "$(cx "  --after: this script's copy and the installed UcrmClientServices::read, on ok(), why() and (when both read) rows(): 10 agree; DIFFER on 1: copy \"read\", installed \"read\" (their rows differ): 1")" 1 "S185 (the installed read alone): round 21: both read, their rows differ, and the key says so, exactly"
check "$(refd):$RC" "0:3" "S185 (the installed read alone): never refused; exit 3"

scen S186 "round 19: the 2 Jan shape beside a code the full list leaves out whose probe row's client is never sampled (x0 hidden0str: a string clientId) — the leaves-out check decides, the lacking-row check has nothing to name" 4
build r400k9 x0 hidden0str; run_wrap "$WRAP"; build
check "$(cx "  the full list LEAVES OUT code(s) 0: asked by code, uCRM holds a service at each")" 1 "S186: the code left out, said (the control), exactly"
check "$(cx "${N4Q}9, not \"refused by uCRM\": the full list leaves out code(s) 0 (asked by code): its lack of a row at 9 shows nothing")" 1 "S186: INDETERMINATE at 9 by the leaves-out check, exactly"
check "$(grep -cF -- "$N4LK" <<< "$OUT")" 0 "S186: no sampled client's answer holds a row the list lacks"
check "$(refd):$RC" "0:3" "S186: never refused; exit 3"

# ── Round 21: the probe form's control's row the list lacks; "none exists" against any answer's row; --after's copy
# ── not reading; the lacking-row codes in order (root docs/83 §5, §7.1)
# round 21: defined where first used — S187, R35, R63, R153, R275, R279, R280, R282 and R283
N4CLK="the full list lacks the row the probe form's control returned at code(s) "
N4CLK1="${N4Q}9, not \"refused by uCRM\": ${N4CLK}1: its lack of a row at 9 shows nothing"
N4CLKB="  the full list LACKS the row the probe form's control returned at code(s) 1"
N7RL1="  INDETERMINATE — the full services list lacks live service row(s) a sampled client's own answer holds, at code(s) 1"
N7CLL1="  INDETERMINATE — the full services list lacks the live service row the probe form's control returned at code(s) 1"
N7CLLOWN="  N-SP7: INDETERMINATE (the full services list lacks the live service row the probe form's control returned at code(s) 1) — 0 uCRM lead(s) holding a live service; control holds; 1 lead(s), 7 client(s) with a live service, 1 with isLead absent — Q3: (1)"
scen S187 "round 21 (H1): the probe form's control returning, at code 1, a row of a client the full list holds none for (ctlout1: never sampled) — (b) says the list LACKS it; beside the 2 Jan shape INDETERMINATE at 9 naming code 1, never refused; alone N-SP4 CLEAN (its own CLEAN does not consult it) and N-SP7 INDETERMINATE" 9
build r400k9 ctlout1; run_wrap "$WRAP"; build
check "$(cx "$N4CLKB")" 1 "S187 (the 2 Jan shape): (b): the list LACKS the control's row at 1, exactly"
check "$(cx "$N4CLK1")" 1 "S187 (the 2 Jan shape): INDETERMINATE at 9, naming code 1, exactly"
check "$(grep -c 'refused by uCRM at:' <<< "$OUT")" 0 "S187 (the 2 Jan shape): no refused by uCRM at: line"
check "$(refd):$RC" "0:3" "S187 (the 2 Jan shape): never refused; exit 3"
build ctlout1; run_wrap "$WRAP"; build
check "$(cx "$N4CLKB")" 1 "S187 (alone): (b): the list LACKS the control's row at 1, exactly (the control)"
check "$(cx "$N4CLEAN")" 1 "S187 (alone): N-SP4 CLEAN, exactly: its own CLEAN does not consult the control's row"
check "$(cx "$N7CLL1"):$(cx "$N7RL1")" "1:0" "S187 (alone): N-SP7 INDETERMINATE for the control's live row at 1, exactly; no sampled client's row named"
check "$(cx "$N7CLLOWN")" 1 "S187 (alone): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$(cx "== done: 1 reading(s) NOT READ, PARTIAL or INDETERMINATE (N-SP7) — send the log =="):$RC" "1:3" "S187 (alone): N-SP7 alone not made; exit 3"

scen S188 "round 21 (H2): \"none exists\" at 5 against the row an answer that ignored the filter holds (cign5: 6001's (c) at 4 returns its own code-5 row; omit5both cempty5 probe-empty5: nothing else holds 5) — N-SP4's none exists INDETERMINATE, the contradiction naming 5; without cign5 none exists at 0, 5, 8" 7
build r400k9 omit5both cempty5 probe-empty5 cign5; run_wrap "$WRAP"; build
check "$(cx "  asked by code, none exists at: 0, 5, 8")" 1 "S188: (b)'s own line: what asking said, exactly"
check "$(cx "  none exists at: INDETERMINATE")" 1 "S188: N-SP4: none exists INDETERMINATE, exactly"
check "$(cx "  INDETERMINATE — asked by code, uCRM said none exists at 5, yet an answer holds a service there")" 1 "S188: the contradiction line naming 5, exactly"
check "$(grep -cF '; none exists at INDETERMINATE; ' <<< "$OUT"):$RC" "1:3" "S188: for the owner too; exit 3"
build r400k9 omit5both cempty5 probe-empty5; run_wrap "$WRAP"; build
check "$(cx "  none exists at: 0, 5, 8")" 1 "S188 (without cign5): none exists at 0, 5, 8, exactly (the control: the ignored answer's row is what contradicts)"
check "$(grep -c 'yet an answer holds a service there' <<< "$OUT")" 0 "S188 (without cign5): no contradiction line"
check "$RC" 0 "S188 (without cign5): exit 0"

scen S189 "round 21 (H3): --after, the 2 Jan shape, the copy refusing one client's (a) that the installed read reads (S7's lib-weak, strstatus): an (a) the copy did not read is an (a) not read — INDETERMINATE at 9, never refused" 4
instlib "$SB/lib-weak.php"; build r400k9 strstatus; run_wrap "$WRAP" --after; build; uninstlib
check "$(cx "  --after: this script's copy and the installed UcrmClientServices::read, on ok(), why() and (when both read) rows(): 10 agree; DIFFER on 1: copy \"a row with no integer status\", installed \"read\": 1")" 1 "S189: the copy did not read one (a), the installed read did (the control), exactly"
check "$(cx "$N4CRN")" 1 "S189: INDETERMINATE at 9: an (a) or (c) answer not read, exactly"
check "$(grep -c 'refused by uCRM at:' <<< "$OUT")" 0 "S189: no refused by uCRM at: line"
check "$(refd):$RC" "0:3" "S189: never refused; exit 3"

scen S190 "round 21 (H8): the lacking-row reason over two codes, in code order — 6003, sampled before 6004, lacks its code-5 row and 6004 its code-3 row (the 2 Jan shape, hidden3 hidden5 probe-empty3 probe-empty5)" 4
build r400k9 hidden3 hidden5 probe-empty3 probe-empty5; run_wrap "$WRAP"; build
check "$(cx "${N4Q}9, not \"refused by uCRM\": ${N4LK}3, 5: its lack of a row at 9 shows nothing")" 1 "S190: INDETERMINATE at 9, naming codes 3 and 5 in code order, exactly"
check "$(cx "  INDETERMINATE — asked by code, uCRM said none exists at 3, 5, yet an answer holds a service there")" 1 "S190: a sampled client's answer holds each code (the control), exactly"
check "$(grep -c 'refused by uCRM at:' <<< "$OUT")" 0 "S190: no refused by uCRM at: line"
check "$(refd):$RC" "0:3" "S190: never refused; exit 3"
# round 22: the probe form's control's row with no integer clientId or id, the id it must match, an ignored (c) at a
# live code (N-SP7), and the control's lacking row at a code not live
N4ODD1="  the probe form's control, at each code 0-9 the full list shows: not shown at 1 (a row with no integer clientId or id)"
N4NOROW1="  INDETERMINATE — the probe form shows no row where the list shows one, at code(s) 1"
N4CTLNO1="${N4Q}9, not \"refused by uCRM\": the probe form's control does not hold (no row at 1)"
N7ODD="the probe form's control returned a live service row with no integer clientId or id at code(s) 1"
N7ODDOWN="  N-SP7: INDETERMINATE (${N7ODD}) — 0 uCRM lead(s) holding a live service; control holds; 1 lead(s), 7 client(s) with a live service, 1 with isLead absent — Q3: (1)"
N7IGN="a sampled client's (c) ignored its filter, at code(s) 1"
N7IGNOWN="  N-SP7: INDETERMINATE (${N7IGN}) — 0 uCRM lead(s) holding a live service; control holds; 1 lead(s), 7 client(s) with a live service, 1 with isLead absent — Q3: (1)"
PUNH="${PARTUP}NOT held (a reading NOT READ, PARTIAL or INDETERMINATE; N-SP4 not CLEAN)${PARTUE}"

scen S191 "round 22 (J1): the probe form's control returning at code 1 a row with no id, of a client the full list holds no row for (ctlnoid1) — the control does not hold at 1: beside the 2 Jan shape INDETERMINATE at 9, never refused, N-SP7 INDETERMINATE; alone N-SP4 not CLEAN and N-SP7 INDETERMINATE; with --after Part U NOT held" 11
build r400k9 ctlnoid1; run_wrap "$WRAP"; build
check "$(cx "$N4ODD1")" 1 "S191 (the 2 Jan shape): (b): the control not shown at 1, a row with no integer clientId or id, exactly"
check "$(cx "$N4NOROW1")" 1 "S191 (the 2 Jan shape): N-SP4's INDETERMINATE control line naming 1, exactly"
check "$(cx "$N4CTLNO1")" 1 "S191 (the 2 Jan shape): Q11: INDETERMINATE at 9, the control not holding at 1, exactly"
check "$(grep -c 'refused by uCRM at:' <<< "$OUT")" 0 "S191 (the 2 Jan shape): no refused by uCRM at: line"
check "$(cx "$N7ODDOWN")" 1 "S191 (the 2 Jan shape): N-SP7 for the owner: INDETERMINATE, naming the control's row, Q3 (1), exactly"
check "$(refd):$RC" "0:3" "S191 (the 2 Jan shape): never refused; exit 3"
build ctlnoid1; run_wrap "$WRAP"; build
check "$(cx "$N4CLEAN"):$(cx "$N4NOROW1")" "0:1" "S191 (alone): N-SP4 not CLEAN: INDETERMINATE for the control at 1, exactly"
check "$(cx "$N7ODDOWN")" 1 "S191 (alone): N-SP7 for the owner: INDETERMINATE, naming the control's row, Q3 (1), exactly"
check "$RC" 3 "S191 (alone): exit 3"
build ctlnoid1; instlib; run_wrap "$WRAP" --after; uninstlib; build
check "$(lastowner)" "$PUNH" "S191 (--after): Part U NOT held (a reading INDETERMINATE; N-SP4 not CLEAN), exactly"
check "$RC" 3 "S191 (--after): exit 3"

scen S192 "round 22 (J1): the same with a string id (ctlstrid1) — beside the 2 Jan shape INDETERMINATE at 9, never refused, N-SP7 INDETERMINATE; alone N-SP4 not CLEAN and N-SP7 INDETERMINATE" 9
build r400k9 ctlstrid1; run_wrap "$WRAP"; build
check "$(cx "$N4ODD1")" 1 "S192 (the 2 Jan shape): (b): the control not shown at 1, a row with no integer clientId or id, exactly"
check "$(cx "$N4NOROW1")" 1 "S192 (the 2 Jan shape): N-SP4's INDETERMINATE control line naming 1, exactly"
check "$(cx "$N4CTLNO1")" 1 "S192 (the 2 Jan shape): Q11: INDETERMINATE at 9, the control not holding at 1, exactly"
check "$(grep -c 'refused by uCRM at:' <<< "$OUT")" 0 "S192 (the 2 Jan shape): no refused by uCRM at: line"
check "$(cx "$N7ODDOWN")" 1 "S192 (the 2 Jan shape): N-SP7 for the owner: INDETERMINATE, naming the control's row, Q3 (1), exactly"
check "$(refd):$RC" "0:3" "S192 (the 2 Jan shape): never refused; exit 3"
build ctlstrid1; run_wrap "$WRAP"; build
check "$(cx "$N4CLEAN"):$(cx "$N4NOROW1")" "0:1" "S192 (alone): N-SP4 not CLEAN: INDETERMINATE for the control at 1, exactly"
check "$(cx "$N7ODDOWN")" 1 "S192 (alone): N-SP7 for the owner: INDETERMINATE, naming the control's row, Q3 (1), exactly"
check "$RC" 3 "S192 (alone): exit 3"

scen S193 "round 22 (J2): the control's row matched by its id under its client — a fresh id under 6001, whose own code-1 row the list keeps (ctlfresh1), and 6009's code-1 id, which the list holds, under 6001 (ctlcross1): each beside the 2 Jan shape INDETERMINATE at 9 naming code 1, never refused" 8
build r400k9 ctlfresh1; run_wrap "$WRAP"; build
check "$(cx "$N4CLKB")" 1 "S193 (a fresh id): (b): the list LACKS the control's row at 1, exactly"
check "$(cx "$N4CLK1")" 1 "S193 (a fresh id): INDETERMINATE at 9, naming code 1, exactly"
check "$(grep -c 'refused by uCRM at:' <<< "$OUT")" 0 "S193 (a fresh id): no refused by uCRM at: line"
check "$(refd):$RC" "0:3" "S193 (a fresh id): never refused; exit 3"
build r400k9 ctlcross1; run_wrap "$WRAP"; build
check "$(cx "$N4CLKB")" 1 "S193 (another client's id): (b): the list LACKS the control's row at 1, exactly"
check "$(cx "$N4CLK1")" 1 "S193 (another client's id): INDETERMINATE at 9, naming code 1, exactly"
check "$(grep -c 'refused by uCRM at:' <<< "$OUT")" 0 "S193 (another client's id): no refused by uCRM at: line"
check "$(refd):$RC" "0:3" "S193 (another client's id): never refused; exit 3"

scen S194 "round 22 (J3): the lead's (c) at 1 ignoring its filter, its code-1 row one the full list and its (a) lack (cignlead) — N-SP7 INDETERMINATE, Q3 (1), beside the 2 Jan shape and alone" 6
build r400k9 cignlead; run_wrap "$WRAP"; build
check "$(cx "  INDETERMINATE — $N7IGN")" 1 "S194 (the 2 Jan shape): N-SP7's INDETERMINATE line naming code 1, exactly"
check "$(cx "$N7IGNOWN")" 1 "S194 (the 2 Jan shape): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$(cx "${Q31}${Q3M1}")" 1 "S194 (the 2 Jan shape): Q3 (1), exactly"
check "$RC" 3 "S194 (the 2 Jan shape): exit 3"
build cignlead; run_wrap "$WRAP"; build
check "$(cx "$N7IGNOWN")" 1 "S194 (alone): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$RC" 3 "S194 (alone): exit 3"

scen S195 "round 22 (J4): the control's row at code 2 (not live) one the full list lacks (ctlout2), no HTTP 400 anywhere — (b) says so; N-SP4 CLEAN, N-SP7 made, Q3 (2), exit 0" 6
build ctlout2; run_wrap "$WRAP"; build
check "$(grep -c 'HTTP 400' <<< "$OUT")" 0 "S195: no HTTP 400 anywhere (the shape)"
check "$(cx "  the full list LACKS the row the probe form's control returned at code(s) 2")" 1 "S195: (b): the list LACKS the control's row at 2, exactly"
check "$(cx "$N4CLEAN")" 1 "S195: N-SP4 CLEAN, exactly"
check "$(cx "$N7OWN")" 1 "S195: N-SP7 made, exactly: code 2 is not live"
check "$(cx "${Q32}${Q3M2}")" 1 "S195: Q3 (2), exactly"
check "$RC" 0 "S195: exit 0"
# round 23: N-SP7 against the probe form's control (K1), an ignored (c) at any code (K2), and the class (K3): each
# answer that may hold a live row the full list is not checked against
N7REST1="0 uCRM lead(s) holding a live service; control holds; 1 lead(s), 7 client(s) with a live service, 1 with isLead absent — Q3: (1)"
n7own() { printf '  N-SP7: INDETERMINATE (%s) — %s' "$1" "$N7REST1"; }   # N-SP7's owner line with that one item, Q3 (1)
N7LZ="asking by code said none at live code(s) 3, which the full services list does not show: the probe form's control does not hold"
N7LZOWN="  N-SP7: INDETERMINATE (${N7LZ}) — 0 uCRM lead(s) holding a live service; control holds; 1 lead(s), 6 client(s) with a live service, 1 with isLead absent — Q3: (1)"
N7LZMADE="  N-SP7: made — 0 uCRM lead(s) holding a live service; control holds; 1 lead(s), 6 client(s) with a live service, 1 with isLead absent — Q3: (2)"
N7LZNC="  INDETERMINATE — asking by code said none at live code(s) 1, 3, which the full services list does not show: the probe form's control was shown at no code"
N7IGN4="a sampled client's (c) ignored its filter, at code(s) 4"
N7PU="asking by code (the probe or its control) gave an answer not checked for a live row, at code(s) "
N7PU0="${N7PU}0 (statuses[] ignored (a row of another code))"
N7PU0O="${N7PU}0 (an answer that is not a list of records)"
N7PU2="${N7PU}2 (a row of another code)"
N7PU2O="${N7PU}2 (an answer that is not a list of records)"
N7CREF="a sampled client's (c) at a code not live was refused by the rule, at code(s) 4"
N7DREF="sampled client(s)' (d) not checked against the full services list: refused by the rule: 1"
N7DSI="sampled client(s)' (d) not checked against the full services list: statuses[]=1 itself ignored: 1"
N7GAP="9 sampled client(s) not read: the readings of each client stopped on an error (above)"
N7BST="N-SP4 (b) stopped on an error (above): the full services list is not known to hold every live code"
# the throws of S202 and S203 (and of R309 to R311): S98's, at the third client; and one in (b)'s control, at code 1
GAPA="        \$r = ['from' => \$from];"
GAPB="        if (count(\$per) === 2) throw new RuntimeException('probe'); \$r = ['from' => \$from];"
BSTA="        \$ctlAsked[] = \$k;
        \$r = \$crm->get(\$p);"
BSTB="        \$ctlAsked[] = \$k;
        if (\$k === 1) throw new RuntimeException('probe');
        \$r = \$crm->get(\$p);"

scen S196 "round 23 (K1): asking by code said none at code 3, a live code the full list does not show, while the probe form's control does not hold — no row at 1 (no3 probe-empty1), HTTP 500 at 2 (no3 ctl500k2): N-SP7 INDETERMINATE, Q3 (1), alone and beside the 2 Jan shape; where the control was shown at no code (only10), its own words" 10
build no3 probe-empty1; run_wrap "$WRAP"; build
check "$(cx "  INDETERMINATE — $N7LZ")" 1 "S196 (no row at 1): N-SP7's INDETERMINATE line naming code 3, the control not holding, exactly"
check "$(cx "$N7LZOWN")" 1 "S196 (no row at 1): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$(cx "${Q31}${Q3M1}")" 1 "S196 (no row at 1): Q3 (1), exactly"
check "$RC" 3 "S196 (no row at 1): exit 3"
build r400k9 no3 probe-empty1; run_wrap "$WRAP"; build
check "$(cx "$N7LZOWN")" 1 "S196 (no row at 1, the 2 Jan shape): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$RC" 3 "S196 (no row at 1, the 2 Jan shape): exit 3"
build no3 ctl500k2; run_wrap "$WRAP"; build
check "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 2 (HTTP 500)")" 1 "S196 (HTTP 500 at 2): the shape: (b): the control not shown at 2, exactly"
check "$(cx "$N7LZOWN")" 1 "S196 (HTTP 500 at 2): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$RC" 3 "S196 (HTTP 500 at 2): exit 3"
build only10; run_wrap "$WRAP"; build
check "$(cx "$N7LZNC")" 1 "S196 (only10): N-SP7's line naming codes 1 and 3, the control shown at no code, exactly"

scen S197 "round 23 (K2): the lead's (c) at 4, a code not live, ignoring its filter with its own code-1 row and a code-2 row the full list and its (a) lack (cignlead4) — N-SP7 INDETERMINATE, Q3 (1), beside the 2 Jan shape and alone" 6
build r400k9 cignlead4; run_wrap "$WRAP"; build
check "$(cx "  INDETERMINATE — $N7IGN4")" 1 "S197 (the 2 Jan shape): N-SP7's INDETERMINATE line naming code 4, exactly"
check "$(cx "$(n7own "$N7IGN4")")" 1 "S197 (the 2 Jan shape): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$(cx "${Q31}${Q3M1}")" 1 "S197 (the 2 Jan shape): Q3 (1), exactly"
check "$RC" 3 "S197 (the 2 Jan shape): exit 3"
build cignlead4; run_wrap "$WRAP"; build
check "$(cx "$(n7own "$N7IGN4")")" 1 "S197 (alone): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$RC" 3 "S197 (alone): exit 3"

scen S198 "round 23 (K3): the probe at code 0, not live and not shown, answering the lead's code-1 row (pf0lead) or a JSON object (probeobj0) — N-SP7 INDETERMINATE, Q3 (1), alone and beside the 2 Jan shape" 8
build pf0lead; run_wrap "$WRAP"; build
check "$(cx "  INDETERMINATE — $N7PU0")" 1 "S198 (a row of another code): N-SP7's INDETERMINATE line naming code 0, exactly"
check "$(cx "$(n7own "$N7PU0")")" 1 "S198 (a row of another code): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$(cx "${Q31}${Q3M1}")" 1 "S198 (a row of another code): Q3 (1), exactly"
check "$RC" 3 "S198 (a row of another code): exit 3"
build r400k9 pf0lead; run_wrap "$WRAP"; build
check "$(cx "$(n7own "$N7PU0")")" 1 "S198 (a row of another code, the 2 Jan shape): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$RC" 3 "S198 (a row of another code, the 2 Jan shape): exit 3"
build probeobj0; run_wrap "$WRAP"; build
check "$(cx "$(n7own "$N7PU0O")")" 1 "S198 (not a list of records): N-SP7 for the owner: INDETERMINATE naming code 0, Q3 (1), exactly"
check "$RC" 3 "S198 (not a list of records): exit 3"

scen S199 "round 23 (K3): the probe form's control at code 2, shown and not live, answering the lead's code-1 row (ctl2lead) or a JSON object (ctlobj2) — N-SP7 INDETERMINATE, Q3 (1), alone and beside the 2 Jan shape" 8
build ctl2lead; run_wrap "$WRAP"; build
check "$(cx "  INDETERMINATE — $N7PU2")" 1 "S199 (a row of another code): N-SP7's INDETERMINATE line naming code 2, exactly"
check "$(cx "$(n7own "$N7PU2")")" 1 "S199 (a row of another code): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$(cx "${Q31}${Q3M1}")" 1 "S199 (a row of another code): Q3 (1), exactly"
check "$RC" 3 "S199 (a row of another code): exit 3"
build r400k9 ctl2lead; run_wrap "$WRAP"; build
check "$(cx "$(n7own "$N7PU2")")" 1 "S199 (a row of another code, the 2 Jan shape): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$RC" 3 "S199 (a row of another code, the 2 Jan shape): exit 3"
build ctlobj2; run_wrap "$WRAP"; build
check "$(cx "$(n7own "$N7PU2O")")" 1 "S199 (not a list of records): N-SP7 for the owner: INDETERMINATE naming code 2, Q3 (1), exactly"
check "$RC" 3 "S199 (not a list of records): exit 3"

scen S200 "round 23 (K3): the lead's (c) at 4, a code not live, refused by the rule, its own code-1 row in it (cref4lead) — N-SP7 INDETERMINATE, Q3 (1), alone and beside the 2 Jan shape" 6
build cref4lead; run_wrap "$WRAP"; build
check "$(cx "  INDETERMINATE — $N7CREF")" 1 "S200 (alone): N-SP7's INDETERMINATE line naming code 4, exactly"
check "$(cx "$(n7own "$N7CREF")")" 1 "S200 (alone): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$(cx "${Q31}${Q3M1}")" 1 "S200 (alone): Q3 (1), exactly"
check "$RC" 3 "S200 (alone): exit 3"
build r400k9 cref4lead; run_wrap "$WRAP"; build
check "$(cx "$(n7own "$N7CREF")")" 1 "S200 (the 2 Jan shape): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$RC" 3 "S200 (the 2 Jan shape): exit 3"

scen S201 "round 23 (K3): the lead's (d), its own code-1 row in it, refused by the rule (dreflead) or with statuses[]=1 itself ignored (dsilead) — N-SP7 INDETERMINATE, Q3 (1), alone and beside the 2 Jan shape" 8
build dreflead; run_wrap "$WRAP"; build
check "$(cx "  INDETERMINATE — $N7DREF")" 1 "S201 (refused by the rule): N-SP7's INDETERMINATE line, exactly"
check "$(cx "$(n7own "$N7DREF")")" 1 "S201 (refused by the rule): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$(cx "${Q31}${Q3M1}")" 1 "S201 (refused by the rule): Q3 (1), exactly"
check "$RC" 3 "S201 (refused by the rule): exit 3"
build r400k9 dreflead; run_wrap "$WRAP"; build
check "$(cx "$(n7own "$N7DREF")")" 1 "S201 (refused by the rule, the 2 Jan shape): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$RC" 3 "S201 (refused by the rule, the 2 Jan shape): exit 3"
build dsilead; run_wrap "$WRAP"; build
check "$(cx "$(n7own "$N7DSI")")" 1 "S201 (statuses[]=1 itself ignored): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$RC" 3 "S201 (statuses[]=1 itself ignored): exit 3"

scen S202 "round 23 (K3): the readings of each client stopping on an error at the third client (S98's probe copy) — N-SP7 INDETERMINATE, Q3 (1), alone and beside the 2 Jan shape" 6
mkcopy S202 php "$GAPA" "$GAPB" && run_wrap "$W"
check "$(cx "  INDETERMINATE — $N7GAP")" 1 "S202 (alone): N-SP7's INDETERMINATE line counting the 9 not read, exactly"
check "$(cx "$(n7own "$N7GAP")")" 1 "S202 (alone): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$(cx "${Q31}${Q3M1}")" 1 "S202 (alone): Q3 (1), exactly"
check "$RC" 3 "S202 (alone): exit 3"
build r400k9; run_wrap "$W"; build
check "$(cx "$(n7own "$N7GAP")")" 1 "S202 (the 2 Jan shape): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$RC" 3 "S202 (the 2 Jan shape): exit 3"

scen S203 "round 23 (K3): N-SP4 (b) stopping on an error once the full list is read, in the probe form's control at code 1 (a probe copy) — N-SP7 INDETERMINATE, Q3 (1), alone and beside the 2 Jan shape" 7
mkcopy S203 php "$BSTA" "$BSTB" && run_wrap "$W"
check "$(cx "  N-SP4: STOPPED (RuntimeException, above)")" 1 "S203 (alone): the shape: N-SP4 (b) stopped, for the owner, exactly"
check "$(cx "  INDETERMINATE — $N7BST")" 1 "S203 (alone): N-SP7's INDETERMINATE line, exactly"
check "$(cx "$(n7own "$N7BST")")" 1 "S203 (alone): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$(cx "${Q31}${Q3M1}")" 1 "S203 (alone): Q3 (1), exactly"
check "$RC" 3 "S203 (alone): exit 3"
build r400k9; run_wrap "$W"; build
check "$(cx "$(n7own "$N7BST")")" 1 "S203 (the 2 Jan shape): N-SP7 for the owner: INDETERMINATE, Q3 (1), exactly"
check "$RC" 3 "S203 (the 2 Jan shape): exit 3"
ctclean
scen_close
check "$(cat "$SB/privrec" 2>/dev/null)" "" "privacy over every wrapper run inside a scenario ($PRIVRUNS runs; exempt: $(cut -d: -f1 "$SB/privexempt" 2>/dev/null | sort -u | paste -sd, -))"
check "$(cat "$SB/noterec" 2>/dev/null)" "" "no PHP notice, warning, deprecation or error over every run of the wrapper inside a scenario and of the reader alone there (rdalone), every error level reported — S58's and S59's own runs are judged in their blocks ($NOTERUNS runs; exempt: $(cut -d: -f1 "$SB/noteexempt" 2>/dev/null | sort -u | paste -sd, -))"

# ── weakened copies of the reader: each must be caught ─────────────────────────────────────────────────────────────
echo "-- the weakened copies of the reader (R1-R311) and of the wrapper (X1-X106), each with its control"
COPIES=0
r() { COPIES=$((COPIES + 1)); }
# C0, the control on caught() and ran(): a run that passes (the unchanged reader) is left in OUT and RC, then a copy is
# asked for whose anchor the reader does not hold. Neither may judge it on that run's output: mkcopy, caught() and
# ran() each fail, and nothing passes (their counts are withheld here, and asserted). The control on that control: a
# copy made and run is judged (one pass).
run_wrap "$WRAP"
P0=$PASS; F0=$FAIL
{ mkcopy C0 php "an anchor the reader does not hold" "x"; MK=$?; caught C0 yes "judged on the previous run's output"; ran C0; RN=$?; } > "$SB/c0.out" 2>&1
DP=$((PASS - P0)); DF=$((FAIL - F0)); PASS=$P0; FAIL=$F0
check "$MK:$RN:$DP:$DF" "1:1:0:3" "C0: a copy not made is judged by neither caught() nor ran() (0 passes; 3 failures, withheld here)"
check "$(grep -c 'C0 not judged (the copy was not made, or never run: no output of its own)' "$SB/c0.out")" 2 "C0: each of them said so"
P0=$PASS; F0=$FAIL
{ mkcopy C0b php "const SAMPLE = 100;" "const SAMPLE = 100;" && run_wrap "$W"; caught C0b yes "judged on its own output"; ran C0b; RN=$?; } > "$SB/c0b.out" 2>&1
DP=$((PASS - P0)); DF=$((FAIL - F0)); PASS=$P0; FAIL=$F0
check "$RN:$DP:$DF" "0:1:0" "C0: the control on the control — a copy made and run is judged (1 pass)"
# the controls: the unchanged reader and wrapper, through the same machinery, are NOT caught by the tests below
mkcopy R0 php "const SAMPLE = 100;" "const SAMPLE = 100;" && run_wrap "$W"
if ! ran R0; then :; elif ended && [ "$RC" = 0 ] && [ "$(yn "$N4CLEAN")" = yes ] && [ "$(leaks "$OUT")" = " none" ] && [ "$(twice)" = 0 ]; then ok "R0 control: the unchanged reader passes what the copies fail"; else bad "R0 control: the unchanged reader passes" "$(tail -5 <<< "$OUT")"; fi
build closed; mkcopy R1 php "                if (++\$this->streak >= BREAKER) \$this->tripped = true;" "                ++\$this->streak;" && run_wrap "$W"; build; r
caught R1 "$(ny "uCRM stopped answering (3 requests in a row found no connection)")" "no breaker: uCRM unreachable never stops the run"
mkcopy R2 php "        if (array_key_exists(\$path, \$this->cache)) {" "        if (false) {" && run_wrap "$W"; r
caught R2 "$([ "$(twice)" != 0 ] && echo yes || echo no)" "no memory: a path asked twice"
build a500; mkcopy R3 php "        \$this->cache[\$path] = \$r; \$this->err[\$path] = \$kept; \$this->last = \$kept;" "        \$this->cache[\$path] = \$r; \$this->err[\$path] = \$kept; \$this->last = [];" && run_wrap "$W"; build; r
caught R3 "$(ny "  11 of 11 client(s) read; read: 10 · HTTP 500: 1")" "a request's error not kept: why() 'failed' for HTTP 500"
build empty-all; mkcopy R4 php "    if (\$held === 0) indeterminate(" "    if (false) indeterminate(" && run_wrap "$W"; build; r
caught R4 "$(ny "  INDETERMINATE — no client's answer holds a service")" "N-SP3 without its control"
build omit; mkcopy R5 php "            foreach (array_unique(\$want) as \$sid) if (!isset(\$aIds[\$k][\$sid])) { bump(\$missing, \$k); break; }" "" && run_wrap "$W"; build; r
caught R5 "$(ny "  missing, by code (clients whose (a) lacks a row (b) or (c) holds): 2: 1")" "N-SP4's missing rows not counted"
build omit; mkcopy R6 php "        if (\$bOk && (\$bCount[\$id] ?? 0) > count(\$aRes->rows())) \$cut++;" "" && run_wrap "$W"; build; r
caught R6 "$(ny "  cut (clients whose (b) holds more rows than their (a)): 1")" "cut pages not counted"
build c-ignored; mkcopy R7 php "foreach (\$cr->rows() as \$row) { if (\$row['status'] !== \$k) \$other = true; \$ids[] = \$row['id']; }" "foreach (\$cr->rows() as \$row) { \$ids[] = \$row['id']; }" && run_wrap "$W"; build; r
caught R7 "$(ny "  INDETERMINATE — uCRM ignores statuses[] with clientId")" "(c)'s ignored filter not seen"
build hidden5; mkcopy R8 php "        if (isset(\$bCodes[\$k])) continue;
        \$p = 'clients/services?statuses[]='" "        continue;
        \$p = 'clients/services?statuses[]='" && run_wrap "$W"; build; r
caught R8 "$(ny "  the full list LEAVES OUT code(s) 5")" "the codes the full list leaves out not asked"
build hidden3; mkcopy R9 php "    if (\$hl !== []) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R9 "$(ny "  INDETERMINATE — the full services list leaves out live code(s) 3")" "N-SP7 blind to a hidden live code"
mkcopy R10 php "        \$f = CustomerStanding::leadFlag(['_raw' => \$c]);" "        \$f = !empty(\$c['isLead']);" && run_wrap "$W"; r
caught R10 "$(ny "$N7")" "isLead read another way than CustomerStanding::leadFlag"
mkcopy R11 php "                    foreach (\$res->rows() as \$s) if (in_array(\$s['status'], LIVE, true))" "                    foreach (\$res->rows() as \$s) if (in_array(\$s['status'], [1], true))" && run_wrap "$W"; r
caught R11 "$(ny "  in all: still live: 2 · not ended: 1 · none live: 3")" "N-SP6 counting code 1 alone as live"
build apps-many; mkcopy R12 php "        if (\$i >= APPS_MAX) \$o = 'not reached';" "        if (false) \$o = 'not reached';" && run_wrap "$W"; build; r
caught R12 "$(ny "  PARTIAL — 106 application(s) not reached (past 500)")" "N-SP6 without its 500"
mkcopy R13 php "    \$pdir = \$tmp . '/sp-private-' . \$token;" "    line('  ' . \$lines[0]); \$pdir = \$tmp . '/sp-private-' . \$token;" && run_wrap "$W"; r
caught R13 "$([ "$(leaks "$OUT")" != " none" ] && echo yes || echo no)" "an id printed to the log"
mkcopy R14 php "    if (\$copyDir !== null && is_dir(\$copyDir)) { foreach (glob(\$copyDir . '/*') ?: [] as \$f) @unlink(\$f); @rmdir(\$copyDir); }" "" && run_wrap "$W"; r
caught R14 "$(yn "$BOOKNOTE")" "the copy of the book not removed by the reader"
build s6-on; mkcopy R15 php "        else { \$s6 = spr_s6_built(\$bookKyc) ? 'yes' : 'no';" "        else { \$s6 = spr_s6_built(\$config) ? 'yes' : 'no';" && run_wrap "$W"; build; r
caught R15 "$(ny "  S6's client built: yes")" "S6 read over the settings file, not the book's settings"
build many; mkcopy R16 php "    foreach (array_slice(\$phones, 0, SAMPLE) as \$ph) {" "    foreach (\$phones as \$ph) {" && run_wrap "$W"; build; r
caught R16 "$(ny "  104 number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); 100 read")" "the sample not cut at 100"
mkcopy R17 php "\$sinceTs = \$now - \$days * 86400;" "\$sinceTs = \$now - 14 * 86400;" && run_wrap "$W" --days 1; r
caught R17 "$(ny "  8 number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); 8 read")" "--days ignored"
cp "$BUILDLIB" "$SB/lib-weak.php"; edit "$SB/lib-weak.php" "if (!is_int(\$row['status'] ?? null))" "if (!isset(\$row['status']))"
instlib "$SB/lib-weak.php"; build strstatus; mkcopy R18 php "                \$same = \$inst->ok() === \$res->ok() && \$inst->why() === \$res->why();" "                \$same = true;" && run_wrap "$W" --after; build; uninstlib; r
caught R18 "$(ny "DIFFER on 1")" "--after: every client said to agree"
mkcopy R19 php "    public function post(string \$path, array \$p = []): ?array { \$this->no(); return null; }
" "" && run_wrap "$W"; r
caught R19 "$([ "$RC" != 0 ] && [ "$(yn "the plugin's uCRM client has method(s) this reader does not hold to GET: SprCrm::post")" = yes ] && echo yes || echo no)" "a writing method of the plugin's client not held to GET: refused before any request"
mkcopy R20 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 10;' "        if (\$this->gets >= MAX_GETS) return" "        if (false) return" && run_wrap "$W"; r
caught R20 "$(ny "this run's limit of 10 uCRM requests was reached")" "the request limit not enforced"
build slow; mkcopy R21 php 'const MAX_SECONDS = 1200;' 'const MAX_SECONDS = 2;' 'const MAX_GETS = 3000;' 'const MAX_GETS = 6;' "        if (microtime(true) - \$this->t0 >= MAX_SECONDS) return" "        if (false) return" && run_wrap "$W"; build; r
caught R21 "$(ny "this run's time limit of 2 seconds was reached")" "the time limit not enforced"
build unfiltered; mkcopy R22 php "            if (\$row['clientId'] !== \$clientId) return SprServicesResult::refused('a row for another client');
" "" && run_wrap "$W"; build; r
caught R22 "$(ny "  11 of 11 client(s) read; a row for another client: 11")" "the rule's copy without its clientId equality, in a full run"
mkcopy R23 php "            \$url = trim(\$this->config['crm_base_url'] ?? \$this->config['ucrm_base_url'] ?? '');
            \$key" "            \$url = trim(\$this->config['crm_base_url'] ?? '');
            \$key" && run_wrap "$W"; r
caught R23 "$(yn "this reader's copy is NOT FOUND in the installed file")" "S6's copy with one ?? dropped: no longer the installed lines"
mkcopy R24 php 'eval("declare(strict_types=1);\nfinal class SprS6Probe' 'eval("final class SprS6Probe' && run_wrap "$W"; r
caught R24 "$(yn "a number as the URL (strict types: trim() throws, the catch swallows it) — YES")" "S6's copy run without strict types: its own control says so"
mkcopy R25 php "@chmod(\$pfp, 0600)" "@chmod(\$pfp, 0644)" "    umask(\$old);" "    umask(\$old); if (\$written) line('  PROBE ids ' . decoct(fileperms(\$pdir) & 0777) . ' ' . decoct(fileperms(\$pf) & 0777));" && run_wrap "$W"; r
caught R25 "$(ny "  PROBE ids 700 600")" "the private file left 644 in the container"
build south; mkcopy R26 php "        if (!\$c1 || \$c0) { \$ind[] = \$name;" "        if (false) { \$ind[] = \$name;" && run_wrap "$W"; build; r
caught R26 "$(ny "  INDETERMINATE — not read, or its controls do not hold: Part U, Part E, install authorisation")" "N-SP5's controls not checked"
build manual; mkcopy R27 php "        return \$h === 'x-auth-token' ? 'manual (crm_base_url and crm_auth_token)'" "        return false ? 'manual (crm_base_url and crm_auth_token)'" && run_wrap "$W"; build; r
caught R27 "$(ny "${N1PC}manual (crm_base_url and crm_auth_token)")" "N-SP1 not read off the client the installed code builds"
build a500; mkcopy R28 php "        if (!\$r['a']->ok()) { if (\$r['acut'] || in_array(\$r['a']->why(), ['no connection', 'failed', 'no uCRM client'], true) || strncmp(\$r['a']->why(), 'threw ', 6) === 0) \$lost++; else \$refused++; }" "        if (!\$r['a']->ok()) { \$refused++; }" "    \$n3Clean = !\$short && \$refused === 0 && \$held > 0;" "    \$n3Clean = !\$short && \$held > 0;" && run_wrap "$W"; build; r
caught R28 "$(ny "  NOT CLEAN — 1 client(s) refused by the rule")" "a refusal taken for CLEAN"
build a500; mkcopy R29 php "                else { \$o = 'unread'; bump(\$unreadWhy, safeWhy(\$res->why())); }" "                else { \$o = 'none live'; }" && run_wrap "$W"; build; r
caught R29 "$(ny "  in all: still live: 1 · not ended: 1 · none live: 3 · unread: 1 (unread: HTTP 500: 1)")" "N-SP6: a client whose services were not read counted none live"
build b-fail; mkcopy R30 php "    if (!\$bOk) \$ind[] = '(b) incomplete';" "" && run_wrap "$W"; build; r
caught R30 "$(ny "  INDETERMINATE — (b) incomplete")" "N-SP4 judged without the full list"
build noleads; mkcopy R31 php "    if (\$leads === 0) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R31 "$(ny "$Q31")" "N-SP7 without its lead control: Q3 (2) on a count of 0 that proves nothing"
build no-apps-table; mkcopy R32 php "    if (!\$hasTable('kyc_applications')) { indeterminate(" "    if (!\$hasTable('kyc_applications')) { line('  none to check'); forOwner('N-SP6: none to check'); return; indeterminate(" && run_wrap "$W"; build; r
caught R32 "$(ny "  INDETERMINATE — the book has no kyc_applications table")" "no table read as none to check"
# N-SP7 (F1): each of the three ways a live row can be missing from the full list, and all three reverted at once
build hidden3 probe500k3 nochat404; mkcopy R33 php "    if (\$lu !== []) \$ind[] = 'live code(s) ' . implode(', ', \$lu) . ' not settled by asking: the full services list does not show them';
" "" && run_wrap "$W"; build; r
caught R33 "$(ny "$Q31")" "N-SP7: a live code asking did not settle, read as none: Q3 (2)"
build hidden3 probe-empty3; mkcopy R34 php "    \$hl = array_values(array_unique(array_merge(array_intersect(\$hidden, LIVE), array_diff(array_keys(\$seen), array_keys(\$bCodes)))));" "    \$hl = array_values(array_intersect(\$hidden, LIVE));" && run_wrap "$W"; build; r
caught R34 "$(ny "$Q31")" "N-SP7: a live code a client's own answer holds, the full list not showing it, not seen: Q3 (2)"
build bomit6001; mkcopy R35 php "    if (\$rowsLacking !== []) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R35 "$([ "$(cx "$N7RL1")" = 0 ] && [ "$(cx "$N7CLL1")" = 1 ] && echo yes || echo no)" "N-SP7: a live row the full list lacks for its client, not seen: its line gone (round 21: the probe form's control's row, 6001's too, keeps Q3 at (1))"
build lead3 hidden3 probe500k3; mkcopy R36 php "    \$hl = array_values(array_unique(array_merge(array_intersect(\$hidden, LIVE), array_diff(array_keys(\$seen), array_keys(\$bCodes)))));" "    \$hl = array_values(array_intersect(\$hidden, LIVE));" "    if (\$rowsLacking !== []) \$ind[] =" "    if (false) \$ind[] =" "    if (\$lu !== []) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R36 "$(ny "$Q31")" "N-SP7 as the review found it (hidden codes only): the review's case reads Q3 (2)"
# N-SP4 (F3-F9)
build x0 hidden0str; mkcopy R37 php "    if (\$noControl !== []) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R37 "$(yn "  N-SP4: CLEAN")" "N-SP4: a code with no sampled holder read CLEAN"
build omit5both; mkcopy R38 php "\$want = array_merge(\$want, \$r['c'][\$k][1]);" "\$want = \$want;" && run_wrap "$W"; build; r
caught R38 "$(ny "  missing, by code (clients whose (a) lacks a row (b) or (c) holds): 5: 1")" "N-SP4: a row only (c) holds not counted missing"
build bigb b-repeat; mkcopy R39 php "    \$noneSays = \$bOk && \$probeBad === [] && \$ctlNo" "    \$noneSays = \$probeBad === [] && \$ctlNo" && run_wrap "$W"; build; r
caught R39 "$(ny "  none exists at: INDETERMINATE")" "N-SP4: none exists said over an incomplete full list"
build nolive; mkcopy R40 php "    if (count(\$live) === 0) \$ind[] = 'the control: no client with a live service';
" "" && run_wrap "$W"; build; r
caught R40 "$(ny "$Q31")" "N-SP7 without its live-client control: Q3 (2) with no live service anywhere"
build omit5both; mkcopy R41 php "    \$noControl = array_values(array_diff(array_keys(\$exist), array_keys(\$control), array_keys(\$missing)));" "    \$noControl = array_values(array_diff(array_keys(\$exist), array_keys(\$control)));" && run_wrap "$W"; build; r
caught R41 "$([ "$RC" = 3 ] && [ "$(yn "  INDETERMINATE — no control at code(s) 5")" = yes ] && echo yes || echo no)" "N-SP4: a code found missing everywhere read INDETERMINATE, not NOT CLEAN"
build bigb b-repeat; mkcopy R42 php "(\$missing === [] ? (\$bOk ? 'none' : 'not known') :" "(\$missing === [] ? 'none' :" && run_wrap "$W"; build; r
caught R42 "$(ny "  N-SP4: INDETERMINATE — missing not known; cut not known;")" "N-SP4 for the owner: missing none over an incomplete full list"
cp "$BUILDLIB" "$SB/lib-drop5.php"; edit "$SB/lib-drop5.php" "        return UcrmServicesResult::read(\$answer);" "        return UcrmServicesResult::read(array_values(array_filter(\$answer, fn(\$r) => \$r['status'] !== 5)));"
instlib "$SB/lib-drop5.php"; mkcopy R43 php "        \$aRes = \$after ? \$r['ai'] : \$r['a'];   // --after" "        \$aRes = \$r['a'];   // --after" && run_wrap "$W" --after; uninstlib; r
caught R43 "$(ny "  missing, by code (clients whose (a) lacks a row (b) or (c) holds): 5: 1")" "--after: N-SP4 judged on the copy, not on the installed read"
instlib "$SB/lib-weak.php"; build strstatus; mkcopy R44 php "    if (\$differ > 0) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W" --after; build; uninstlib; r
caught R44 "$(yn "  N-SP4: CLEAN")" "--after: N-SP4 CLEAN while the copy and the installed read differ"
build hidden3 probe-empty3; mkcopy R45 php "    if (\$contra !== []) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R45 "$(yn "  N-SP4: CLEAN")" "N-SP4: none said to exist at a code an answer holds, read CLEAN"
# N-SP1 (F2)
build manual; mkcopy R46 php "\$w3 = \$word(\$bookKyc === null ? null : (\$bookKyc + \$config));" "\$w3 = \$word(\$bookKyc);" && run_wrap "$W"; build; r
caught R46 "$(ny "${N1RM}manual (crm_base_url and crm_auth_token)")" "N-SP1: the reminders job's configuration read off the book's settings alone"
# the sample (F10): each line or number N-SU6 sets apart, and a record not read
build apart; mkcopy R47 php "        if (\$ug && StaffDirectory::activeStaffByPhone(" "        if (false && StaffDirectory::activeStaffByPhone(" && run_wrap "$W"; build; r
caught R47 "$(ny "$SETAPART")" "the sample: a staff member's number read"
build apart; mkcopy R48 php "        if (\$noAi !== null && \$noAi->listedId(\$ph) !== null)" "        if (false)" && run_wrap "$W"; build; r
caught R48 "$(ny "$SETAPART")" "the sample: a number on the assistant-off list read"
build apart; mkcopy R49 php "        if ((int)\$c['with_text'] === 0)" "        if (false)" && run_wrap "$W"; build; r
caught R49 "$(ny "$SETAPART")" "the sample: a chat of photos only read"
build apart; mkcopy R50 php "        if (!in_array(\$role, READ_ROLES, true)) { bump(" "        if (false) { bump(" && run_wrap "$W"; build; r
caught R50 "$(ny "$SETAPART")" "the sample: the accounts line read"
build apart; mkcopy R51 php "        if (isset(\$quiet[(string)\$c['channel']])) {" "        if (false) {" && run_wrap "$W"; build; r
caught R51 "$(ny "$SETAPART")" "the sample: a paused line read"
build rec404; mkcopy R52 php "elseif (\$crm->bad(\$rec) && (\$crm->errorOf(\$rec)['http_code'] ?? 0) !== 404)" "elseif (\$crm->bad(\$rec))" && run_wrap "$W"; build; r
caught R52 "$(ny "$WHO")" "the sample: a client uCRM no longer has (404) left out"
build rec500; mkcopy R53 php "            elseif (\$crm->bad(\$rec) && (\$crm->errorOf(\$rec)['http_code'] ?? 0) !== 404) \$k = 'one client, its record not read';
" "" && run_wrap "$W"; build; r
caught R53 "$(ny "$WHO500")" "the sample: a client whose record was not read sampled"
# F15: the reasons an installed rule gives are printed only as known words
instlib "$SB/lib-plant.php"; build strstatus; mkcopy R54 php "    return 'another reason (not printed)';" "    return \$w;" && run_wrap "$W" --after; build; uninstlib; r
caught R54 "$([ "$(leaks "$OUT")" != " none" ] && echo yes || echo no)" "an installed rule's own reason printed: planted text reaches the log"
# round 2 (F1): N-SP7 over rows it could not read — each line that makes it INDETERMINATE, reverted
CA="$(cat <<'EOS'
    if ($bOdd > 0) $ind[] = $bOdd . ' row(s) of the full services list could not be read (no integer clientId, id or status): a live service there is not counted';
EOS
)"
build leadlive bstrlead nochat405; mkcopy R55 php "$CA" "" && run_wrap "$W"; build; r
caught R55 "$(ny "$Q31")" "N-SP7: a full-list row it could not read dropped unseen: Q3 (2) over a lead's live service"
CA="$(cat <<'EOS'
    if ($clOdd > 0) $ind[] = $clOdd . ' row(s) of the client list could not be read (no integer id): not counted from the list (a client with a live service among them is read from its own record, above)';
EOS
)"
build leadlive clodd lead2; mkcopy R56 php "$CA" "" && run_wrap "$W"; build; r
# since round 4 the lead's own record is read as well (a live-service client the list does not show, S131), so Q3 stays
# (1) without the line: R56 is judged on the line itself, and S78 still asserts Q3 (1)
caught R56 "$(ny "  INDETERMINATE — 1 row(s) of the client list could not be read (no integer id)")" "N-SP7: a client-list row it could not read dropped unseen"
CA="$(cat <<'EOS'
    if ($unread > 0) $ind[] = $unread . ' sampled client(s) whose own answer could not be read ((a), or (c) at a live code): the full services list is not checked against them';
EOS
)"
build a500; mkcopy R57 php "$CA" "" && run_wrap "$W"; build; r
caught R57 "$(ny "$Q31")" "N-SP7: a sampled client whose (a) was not read, not counted: Q3 (2)"
CA="$(cat <<'EOS'
        if (!$aRes->ok() || $cBad) $unread++;
EOS
)"
CB="$(cat <<'EOS'
        if (!$aRes->ok()) $unread++;
EOS
)"
build c500k1; mkcopy R58 php "$CA" "$CB" && run_wrap "$W"; build; r
caught R58 "$(ny "$Q31")" "N-SP7: (c) failing at a live code not counted as unread: Q3 (2)"
# F2: a client found whose record gave no id, not PARTIAL (and not lost to N-SP3 and N-SP4): exit 0, as round 1 found it
CA="$(cat <<'EOS'
    if ($noId > 0) partly($noId . ' client(s) found whose record gave no id (a 2xx that is not JSON, or a record without an id): not in the sample, as N-SU6 leaves them out');
EOS
)"
CB="$(cat <<'EOS'
($kinds['one client, its record not read'] ?? 0) + $noId;
EOS
)"
CC="$(cat <<'EOS'
($kinds['one client, its record not read'] ?? 0);
EOS
)"
build recnojson; mkcopy R59 php "$CA" "" "$CB" "$CC" && run_wrap "$W"; build; r
caught R59 "$([ "$RC" = 0 ] && echo yes || echo no)" "a record that gave no id dropped from the sample silently: exit 0"
# F3: the sample's losses not carried into N-SP4, and into N-SP3
CA="$(cat <<'EOS'
    $lost = $notReached + $cFailed + ($dWords['not read'] ?? 0) + $sampleLost + $gap;
EOS
)"
CB="$(cat <<'EOS'
    $lost = $notReached + $cFailed + ($dWords['not read'] ?? 0) + $gap;
EOS
)"
build rec500; mkcopy R60 php "$CA" "$CB" && run_wrap "$W"; build; r
caught R60 "$(ny "  N-SP4: PARTIAL — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 4${N4NOTE} — PARTIAL (the sample lost 1 number(s))")" "N-SP4 judged over a sample with a hole, not PARTIAL"
CA="$(cat <<'EOS'
    $short = ($notReached + $lost + $sampleLost + $gap > 0) || !$sampleRead;
EOS
)"
CB="$(cat <<'EOS'
    $short = ($notReached + $lost + $gap > 0) || !$sampleRead;
EOS
)"
build rec500; mkcopy R61 php "$CA" "$CB" && run_wrap "$W"; build; r
caught R61 "$(ny "  N-SP3: PARTIAL — read: 10; control 9 client(s) holding a service (the sample lost 1 number(s))")" "N-SP3 CLEAN over a sample with a hole"
# F4, F5: the client list incomplete, and the (c) term, each reverted
CA="$(cat <<'EOS'
    if ($note !== '') $ind[] = 'the client list is incomplete: ' . $note;
EOS
)"
build bigcl cl2fail; mkcopy R62 php "$CA" "" && run_wrap "$W"; build; r
caught R62 "$(ny "$Q31")" "N-SP7: the client list's second page lost, not said: Q3 (2)"
CA="$(cat <<'EOS'
        foreach (LIVE as $k) if (isset($r['c'][$k]) && $r['c'][$k][0] === 'read') foreach ($r['c'][$k][1] as $sid) $held[$k][] = $sid;
EOS
)"
build bomit6001 aomit6001; mkcopy R63 php "$CA" "" && run_wrap "$W"; build; r
caught R63 "$([ "$(cx "$N7RL1")" = 0 ] && [ "$(cx "$N7CLL1")" = 1 ] && echo yes || echo no)" "N-SP7 blind to a live row only (c) holds: its line gone (round 21: the probe form's control's row, 6001's too, keeps Q3 at (1))"
# F6, F7: the lines set apart — the assistant off on an active line, and the registry's own gate
CA="$(cat <<'EOS'
            elseif ((int)$r['ai_enabled'] !== 1) $quiet[(string)$r['channel_id']] = 'the assistant is off there';
EOS
)"
build apart aioff; mkcopy R64 php "$CA" "" && run_wrap "$W"; build; r
caught R64 "$(ny "  set apart, as N-SU6 sets them apart: a staff member's number: 1 · line sales-7 (the assistant is off there): 1 · on the assistant-off list: 1 · only photos, videos, stickers, documents or voice notes: 1 · the accounts line (N-SU6 reads sales and support only): 1")" "a line with the assistant off not set apart"
CA="$(cat <<'EOS'
    if (ChannelRegistry::enabled($config, $data)) {
EOS
)"
CB="$(cat <<'EOS'
    if ($hasTable('wa_channels')) {
EOS
)"
build apart regoff salespaused; mkcopy R65 php "$CA" "$CB" && run_wrap "$W"; build; r
caught R65 "$(ny "  set apart, as N-SU6 sets them apart: a staff member's number: 1 · on the assistant-off list: 1 · only photos, videos, stickers, documents or voice notes: 1 · the accounts line (N-SU6 reads sales and support only): 1")" "the registry read by its table, not its switch: lines set apart with the registry off"
# round 3 (F1): the sample not read, or stopped, or the readings of each client stopped part-way — each fix undone
CA="$(cat <<'EOS'
$sampleRead = false; // true only once the sample is read to its end
EOS
)"
build nochattables; mkcopy R66 php "$CA" '$sampleRead = true; // true only once the sample is read to its end' && run_wrap "$W"; build; r
caught R66 "$(ny "  N-SP3: PARTIAL — read: 7; control 7 client(s) holding a service (the sample not read)")" "the sample NOT READ taken for read: N-SP3 CLEAN over the code-drawn clients alone"
CA="$(cat <<'EOS'
    $short = $lost > 0 || !$sampleRead;
EOS
)"
build nochattables; mkcopy R67 php "$CA" '    $short = $lost > 0;' && run_wrap "$W"; build; r
caught R67 "$(ny "$N4SAMPLENR")" "N-SP4 CLEAN with the sample not read"
CA="$(cat <<'EOS'
$GLOBALS['reading'] = 'the sample';
EOS
)"
mkcopy R68 php "$CA" "" "        \$id = \$tools->identifyCustomerByPhone((string)\$ph);" "        if (\$read >= 3) throw new RuntimeException('probe'); \$id = \$tools->identifyCustomerByPhone((string)\$ph);" && run_wrap "$W"; r
caught R68 "$(ny "  the sample: STOPPED (RuntimeException, above)")" "the sample's stop named for nobody (with a probe throw)" crash-ok
ALL=1 mkcopy R69 php '$gap = $nSampled - count($per) - $notReached;' '$gap = 0;' "        \$r = ['from' => \$from];" "        if (count(\$per) === 2) throw new RuntimeException('probe'); \$r = ['from' => \$from];" && run_wrap "$W"; r
caught R69 "$(ny "  N-SP3: PARTIAL — read: 2; control 2 client(s) holding a service (9 client(s) not read: stopped on an error)")" "the clients the readings never reached not counted: N-SP3 CLEAN over 2 of 11 (with a probe throw)" crash-ok
# round 3 (F2): a code only an (a) row holds, not counted as existing (round 21: the sum carries $rowAt too, which
# holds every (a) row that read, so the copy drops both; R284 drops $rowAt alone, on a (c) row no (a) holds)
CA="$(cat <<'EOS'
array_keys($exist + $control + $rowAt)
EOS
)"
build hidden5 probe-empty5 cempty5; mkcopy R70 php "$CA" 'array_keys($exist)' && run_wrap "$W"; build; r
caught R70 "$(ny "  INDETERMINATE — asked by code, uCRM said none exists at 5, yet an answer holds a service there")" "asked by code, none at a code only (a) holds: not seen"
# round 3 (F3): N-SP6 over rows that are not JSON
CA="$(cat <<'EOS'
    if ($bad > 0) indeterminate($bad . ' application row(s) whose data is not a JSON object: whether any is a cancellation to check is not known (never 0)');
EOS
)"
build appsbad1; mkcopy R71 php "$CA" "" && run_wrap "$W"; build; r
caught R71 "$([ "$RC" = 0 ] && echo yes || echo no)" "a row not read, not counted INDETERMINATE: exit 0"
CA="$(cat <<'EOS'
        $d = json_decode((string)$row['data'], true);
        if (!is_array($d)) { $bad++; continue; }
        $all++;
EOS
)"
CB="$(cat <<'EOS'
        $all++;
        $d = json_decode((string)$row['data'], true);
        if (!is_array($d)) continue;
EOS
)"
build appsbad; mkcopy R72 php "$CA" "$CB" && run_wrap "$W"; build; r
caught R72 "$(yn "  N-SP6: none to check (0 cancellations with End service or Suspend only; 10 application(s) read)")" "rows not JSON counted as read: none to check"
# round 3 (F4): (d) with no result
CA="$(cat <<'EOS'
    if (($dWords['refused by the rule'] ?? 0) > 0) $ind[] = '(d) answer(s) refused by the rule';
EOS
)"
build dref; mkcopy R73 php "$CA" "" && run_wrap "$W"; build; r
caught R73 "$(ny "  INDETERMINATE — (d) answer(s) refused by the rule")" "(d) refused by the rule: N-SP4 CLEAN"
CA="$(cat <<'EOS'
    if (($dWords['statuses[]=1 itself ignored'] ?? 0) > 0) $ind[] = '(d): uCRM ignores statuses[]=1 with clientId';
EOS
)"
build dsi; mkcopy R74 php "$CA" "" && run_wrap "$W"; build; r
caught R74 "$(ny "  INDETERMINATE — (d): uCRM ignores statuses[]=1 with clientId")" "(d) statuses[]=1 ignored: N-SP4 CLEAN"
# round 3 (F5): W1-W4 of the review, each caught by its fixture
CA="$(cat <<'EOS'
(string)$ph)) < 9) { bump($kinds, 'too short to look up'); continue; }
EOS
)"
build nine shortnum; mkcopy R75 php "$CA" "(string)\$ph)) < 12) { bump(\$kinds, 'too short to look up'); continue; }" && run_wrap "$W"; build; r
caught R75 "$(ny "$WHO9")" "a 9-digit number taken for too short (W1)"
build nine shortnum; mkcopy R76 php "$CA" "(string)\$ph)) < 7) { bump(\$kinds, 'too short to look up'); continue; }" && run_wrap "$W"; build; r
caught R76 "$(ny "$WHO9")" "a 7-digit number looked up"
CA="$(cat <<'EOS'
    $lost = $notReached + $cFailed + ($dWords['not read'] ?? 0) + $sampleLost + $gap;
EOS
)"
build d500; mkcopy R77 php "$CA" '    $lost = $notReached + $cFailed + $sampleLost + $gap;' && run_wrap "$W"; build; r
caught R77 "$(ny "  N-SP4: PARTIAL — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 4 · not read: 1${N4NOTE} — PARTIAL")" "a (d) answer not had, not lost (W2)"
CA="$(cat <<'EOS'
    if ($cRefused !== []) $ind[] = '(c) answer(s) refused by the rule';
EOS
)"
build crefk1; mkcopy R78 php "$CA" "" && run_wrap "$W"; build; r
caught R78 "$(ny "  INDETERMINATE — (c) answer(s) refused by the rule")" "a (c) answer refused, not INDETERMINATE (W3)"
CA="$(cat <<'EOS'
    if ($exist === []) $ind[] = 'no code exists anywhere';
EOS
)"
build nosvc; mkcopy R79 php "$CA" "" && run_wrap "$W"; build; r
caught R79 "$(ny "  INDETERMINATE — no code exists anywhere")" "no code anywhere, not INDETERMINATE (W4)"
# round 4 (the mutation sweep): the reviewer's own weakened copies, each against the scenario (S109-S131, S31) whose
# lines it would undo
# R80 = M023: S117 (data)
mkcopy R80 php '|| $data === '\'''\'' || !preg_match('\''/^([1-9]' '|| false || !preg_match('\''/^([1-9]' && RDR="$R" rdcase data; r
judged R80 "$([ "$RC" != 2 ] && echo yes || echo no)" "args: an empty data dir passes"
# R81 = M025: S117 (after)
mkcopy R81 php '!preg_match('\''/^[01]$/'\'', $afterArg)' 'false' && RDR="$R" rdcase after; r
judged R81 "$([ "$RC" != 2 ] && echo yes || echo no)" "args: any after passes"
# R82 = M026: S117 (token)
mkcopy R82 php '|| !preg_match('\''/^[0-9a-f]{12}$/'\'', $token) || count($argv) !== 6' '|| false || count($argv) !== 6' && RDR="$R" rdcase token; r
judged R82 "$([ "$RC" != 2 ] && echo yes || echo no)" "args: any token passes"
# R83 = M027: S117 (seven)
mkcopy R83 php '|| count($argv) !== 6
' '|| false
' && RDR="$R" rdcase seven; r
judged R83 "$([ "$RC" != 2 ] && echo yes || echo no)" "args: any argument count passes"
# R84 = M028: S117 (pc)
mkcopy R84 php '|| !is_file($root . '\''/lib/PluginConfig.php'\'') ||' '|| false ||' && RDR="$R" rdcase pc; r
judged R84 "$([ "$RC" != 2 ] && echo yes || echo no)" "args: no PluginConfig.php passes"
# R85 = M029: S117 (crm)
mkcopy R85 php '|| !is_file($root . '\''/lib/CrmApiClient.php'\'')) {' '|| false) {' && RDR="$R" rdcase crm; r
judged R85 "$([ "$RC" != 2 ] && echo yes || echo no)" "args: no CrmApiClient.php passes"
# R86 = M001: S118
libedit PluginConfig.php "$PCREAD" "$PCREAD        throw new \\RuntimeException('probe');
" && mkcopy R86 php '    exit(3);
});
function section' '    exit(0);
});
function section' && run_wrap "$W"; librestore; r
judged R86 "$([ "$RC" != 3 ] && echo yes || echo no)" "the reader stopped by an exception, exit 0"
# R87 = M015: S118
mv "$P/lib/NoAiList.php" "$SB/noai.keep"; mkcopy R87 php 'if ($missing !== []) { line('\''== done: the installed plugin is not the one this reader reads — send the log =='\''); exit(3); }' 'if ($missing !== []) { line('\''== done: the installed plugin is not the one this reader reads — send the log =='\''); exit(0); }' && run_wrap "$W"; mv "$SB/noai.keep" "$P/lib/NoAiList.php"; r
judged R87 "$({ [ "$RC" = 3 ] && grep -qF "== done: the installed plugin is not the one this reader reads — send the log ==" <<< "$OUT"; } && echo no || echo yes)" "top: a missing plugin class exits 0"
# R88 = M016: S118
mv "$P/lib/NoAiList.php" "$SB/noai.keep"; mkcopy R88 php 'if ($missing !== []) { line(' 'if (false) { line(' && run_wrap "$W"; mv "$SB/noai.keep" "$P/lib/NoAiList.php"; r
judged R88 "$({ [ "$RC" = 3 ] && grep -qF "== done: the installed plugin is not the one this reader reads — send the log ==" <<< "$OUT"; } && echo no || echo yes)" "top: a missing plugin class goes on"
# R89 = M017: S118
mkcopy R89 php '--after needs the installed lib/UcrmClientServices.php — send the log =='\''); exit(3); }' '--after needs the installed lib/UcrmClientServices.php — send the log =='\''); exit(0); }' && { RDR="$R" rdalone "$P" "$D" 14 1 abcdef012345; ctclean; }; r
judged R89 "$({ [ "$RC" = 3 ] && grep -qF "== done: --after needs the installed lib/UcrmClientServices.php — send the log ==" <<< "$OUT"; } && echo no || echo yes)" "top: --after with no installed rule exits 0"
# R90 = M018: S118
mkcopy R90 php 'if ($after && !$installedRule) {' 'if (false) {' && { RDR="$R" rdalone "$P" "$D" 14 1 abcdef012345; ctclean; }; r
judged R90 "$({ [ "$RC" = 3 ] && grep -qF "== done: --after needs the installed lib/UcrmClientServices.php — send the log ==" <<< "$OUT"; } && echo no || echo yes)" "top: --after with no installed rule goes on"
# R91 = M019: S118
instlib "$SB/lib-nr.php"; mkcopy R91 php '    if (!class_exists('\''UcrmClientServices'\'') || !method_exists('\''UcrmClientServices'\'', '\''read'\'')) {' '    if (false) {' && run_wrap "$W" --after; uninstlib; r
judged R91 "$(ny "== done: the installed lib/UcrmClientServices.php has no UcrmClientServices::read — send the log ==")" "top: an installed rule with no read() goes on"
# R92 = M020: S118
libedit CrmApiClient.php '    public function getLastError(): array' '    public function put(string $path, array $p = []): ?array { return null; }
    public function getLastError(): array' && mkcopy R92 php 'if ($crmBad !== []) {' 'if (false) {' && run_wrap "$W"; librestore; r
judged R92 "$({ [ "$RC" = 3 ] && [ "$(gets)" = 0 ] && grep -qF "== done: the reader does not know this uCRM client ==" <<< "$OUT"; } && echo no || echo yes)" "top: the uCRM client with an unheld method goes on"
# R93 = M021: S118
libedit CrmApiClient.php '    public function getLastError(): array' '    public function put(string $path, array $p = []): ?array { return null; }
    public function getLastError(): array' && mkcopy R93 php '    if ($m->getDeclaringClass()->getName() !== '\''SprCrm'\'') $crmBad[] = '\''SprCrm::'\'' . $m->getName();' '    if (false) $crmBad[] = '\''SprCrm::'\'' . $m->getName();' && run_wrap "$W"; librestore; r
judged R93 "$({ [ "$RC" = 3 ] && [ "$(gets)" = 0 ] && grep -qF "== done: the reader does not know this uCRM client ==" <<< "$OUT"; } && echo no || echo yes)" "top: the client-method census skips everything"
# R94 = A012: S119
libedit DishNetTools.php "$TOOLS_AT" "$TOOLS_WRITE" && mkcopy R94 php '    protected function no(): void { $this->refused++; throw new LogicException('\''this reader only reads'\''); }' '    protected function no(): void { ($this->refused += 0); throw new LogicException('\''this reader only reads'\''); }' && run_wrap "$W"; librestore; r
caught R94 "$(nall " 1 request(s) refused by this reader (must be 0) · the store: 0 call(s) refused by this reader (must be 0)")" "\$this->refused++ at :471 dropped" crash-ok
# R95 = M055: S119
libedit DishNetTools.php "$TOOLS_AT" "$TOOLS_WRITE" && mkcopy R95 php '    protected function no(): void { $this->refused++; throw new LogicException('\''this reader only reads'\''); }' '    protected function no(): void { $this->refused++; }' && run_wrap "$W"; librestore; r
caught R95 "$(nall "  the sample: STOPPED (LogicException, above)")" "crm: a write method allowed (no() does not throw)" crash-ok
# R96 = A013: S119
libedit DishNetTools.php "$TOOLS_AT" "$TOOLS_LOAD" && mkcopy R96 php '        if ($file !== '\''client_search_index.json'\'') { $this->refused++; throw new LogicException('\''this reader reads only the client index'\''); }' '        if ($file !== '\''client_search_index.json'\'') { ($this->refused += 0); throw new LogicException('\''this reader reads only the client index'\''); }' && run_wrap "$W"; librestore; r
caught R96 "$(nall " the store: 9 call(s) refused by this reader (must be 0)")" "\$this->refused++ at :561 dropped" crash-ok
# R97 = M059: S119
libedit DishNetTools.php "$TOOLS_AT" "$TOOLS_LOAD" && mkcopy R97 php '        if ($file !== '\''client_search_index.json'\'') { $this->refused++; throw' '        if (false) { $this->refused++; throw' && run_wrap "$W"; librestore; r
caught R97 "$(nall " the store: 9 call(s) refused by this reader (must be 0)")" "store: load of another file allowed" crash-ok
# R98 = M263: S119
libedit DishNetTools.php "$TOOLS_AT" "$TOOLS_LOAD" && mkcopy R98 php 'if ($crm->refused > 0 || $store->refused > 0) partly(' 'if ($crm->refused > 0 || false) partly(' && run_wrap "$W"; librestore; r
caught R98 "$(nall "== done: 1 reading(s) NOT READ, PARTIAL or INDETERMINATE (the requests) — send the log ==")" "requests: store refused not counted" crash-ok
# R99 = A014: S119
libedit DishNetTools.php "$TOOLS_AT" "$TOOLS_SAVE" && mkcopy R99 php '    public function __call($m, $a) { $this->refused++; throw new LogicException('\''this reader only reads'\''); }' '    public function __call($m, $a) { ($this->refused += 0); throw new LogicException('\''this reader only reads'\''); }' && run_wrap "$W"; librestore; r
caught R99 "$(nall " the store: 9 call(s) refused by this reader (must be 0)")" "\$this->refused++ at :568 dropped" crash-ok
# R100 = M038: S120 (anc)
build anc; mkcopy R100 php '                $kept = ['\''curl_error'\'' => self::kindOf($e)];' '                $kept = [];' && run_wrap "$W"; build; r
caught R100 "$(nall "  N-SP3: PARTIAL — read: 10 · no connection: 1; control 9 client(s) holding a service")" "crm: no connection kept as an HTTP error"
# R101 = M054: S120 (p2nc)
build p2nc; mkcopy R101 php '        if (isset($e['\''curl_error'\''])) {
            $t = strtolower' '        if (false) {
            $t = strtolower' && run_wrap "$W"; build; r
caught R101 "$(nall "  N-SP2: HTTP 405: 10 · no connection (another reason): 1 — PARTIAL")" "crm: kindOf never says no connection"
# R102 = M042: S120 (p2ncall)
build p2ncall; mkcopy R102 php '        } else {
            $this->streak = 0;
            if (count($r)' '        } else {
            ;
            if (count($r)' && run_wrap "$W"; build; r
caught R102 "$(nall "  N-SP3: CLEAN — read: 11; control 10 client(s) holding a service")" "crm: an answer does not reset the streak"
# R103 = M040: S120 (altpc)
build altpc; mkcopy R103 php '            } else {
                $this->streak = 0;
                $code' '            } else {
                ;
                $code' && run_wrap "$W"; build; r
caught R103 "$(nall "  N-SP3: INDETERMINATE — HTTP 500: 11; control 0 client(s) holding a service")" "crm: an HTTP error does not reset the streak"
# R104 = M043: S120 (phonenojson)
build phonenojson; mkcopy R104 php '            if (count($r) === 1 && array_key_exists('\''raw'\'', $r) && !is_array($r['\''raw'\''])) { $r = ['\''raw'\'' => '\'''\'']; $this->bad[$path] = true;' '            if (false) { $r = ['\''raw'\'' => '\'''\'']; $this->bad[$path] = true;' && run_wrap "$W"; build; r
caught R104 "$(nall "$SAMPLE2")" "crm: a 2xx not JSON passes (not blanked, not bad)"
# R105 = M044: S120 (phonenojson)
build phonenojson; mkcopy R105 php '{ $r = ['\''raw'\'' => '\'''\'']; $this->bad[$path] = true; $this->failedAs' '{ $r = ['\''raw'\'' => '\'''\'']; $this->failedAs' && run_wrap "$W"; build; r
caught R105 "$(nall "$SAMPLE2" "  failed or not JSON, number searches: a 2xx that is not JSON: 2")" "crm: a 2xx not JSON is not bad"
# R106 = a probe edit + M036: S121 (4)
mkcopy R106 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 4;' '$this->cut[$path] = true; $this->bad[$path] = true; $this->last = []; return null; }' '$this->cut[$path] = true; $this->last = []; return null; }' && run_wrap "$W"; r
caught R106 "$(nall "  the sample: 4 of 9 number(s) read, 3 client(s) from the chats — PARTIAL (this run's limit of 4 uCRM requests was reached) — PARTIAL (1 record(s) not read)")" "crm: a cut path is not bad (the limit at 4)"
# R107 = a probe edit + M036: S121 (8)
mkcopy R107 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 8;' '$this->cut[$path] = true; $this->bad[$path] = true; $this->last = []; return null; }' '$this->cut[$path] = true; $this->last = []; return null; }' && run_wrap "$W"; r
caught R107 "$(nall "  the sample: 8 of 9 number(s) read, 6 client(s) from the chats — PARTIAL (this run's limit of 8 uCRM requests was reached) — PARTIAL (1 look-up(s) failed)")" "crm: a cut path is not bad (the limit at 8)"
# R108 = M057: S122
booksql "${BADINDEX[@]}"; mkcopy R108 php '                if ($bk->query('\''PRAGMA integrity_check'\'')->fetchAll(PDO::FETCH_COLUMN) !== ['\''ok'\'']) {' '                if (false) {' && run_wrap "$W"; build; r
caught R108 "$(nall "  the book's copy: NOT MADE — the copy of the book fails its integrity check")" "book: the integrity check skipped"
# R109 = M058: S122
booksql "UPDATE kyc_config SET data = 'not json' WHERE id = 0"; mkcopy R109 php '        $bookKyc = is_array($dec) ? $dec : [];' '        $bookKyc = is_array($dec) ? $dec : null;' && run_wrap "$W"; build; r
caught R109 "$(nall "$N1BOOK")" "book: kyc_config not JSON read as null"
# R110 = M064: S122
build manual; bookkyc '$k["crm_base_url"] = "";'; mkcopy R110 php '$w3 = $word($bookKyc === null ? null : ($bookKyc + $config));' '$w3 = $word($bookKyc === null ? null : ($config + $bookKyc));' && run_wrap "$W"; build; r
caught R110 "$(nall "$N1MAN")" "N-SP1: the reminders job read PluginConfig over the book"
# R111 = M065: S122
build manual; bookkyc '$k["crm_base_url"] = "";'; mkcopy R111 php '$w3 = $word($bookKyc === null ? null : ($bookKyc + $config));' '$w3 = $word($bookKyc === null ? null : $config);' && run_wrap "$W"; build; r
caught R111 "$(nall "$N1MAN")" "N-SP1: the reminders job read PluginConfig alone"
# R112 = M069: S123
libedit CustomerStanding.php "$ZERO_A" "$ZERO_R" && mkcopy R112 php '        if (!$c1 || $c0) { $ind[] = $name;' '        if (!$c1) { $ind[] = $name;' && run_wrap "$W"; librestore; r
caught R112 "$(nall "  N-SP5: Part U off (its controls do not hold); Part E off; Part V off; the shadow off; install authorisation off; S6's client built: no; ai_tools_token absent — INDETERMINATE (Part U)")" "N-SP5: the \"0\" control not checked"
# R113 = M073: S123
bookkyc '$k["winback_ended_enabled"] = "no";'; setcfg '$k["winback_ended_enabled"] = "1";'; mkcopy R113 php '$bookKyc === null ? null : ($bookKyc + $config));
    // the shadow' '$bookKyc === null ? null : ($config + $bookKyc));
    // the shadow' && run_wrap "$W"; build; r
caught R113 "$(nall "  Part V (winback_ended_enabled): off — its controls: an in-memory \"1\" reads on, \"0\" reads off")" "N-SP5: Part V with PluginConfig over the book"
# R114 = M074: S123
bookkyc '$k["winback_ended_enabled"] = "no";'; setcfg '$k["winback_ended_enabled"] = "1";'; mkcopy R114 php 'fn($c) => $truthy->invoke(null, $c['\''winback_ended_enabled'\''] ?? null)' 'fn($c) => !empty($c['\''winback_ended_enabled'\''])' && run_wrap "$W"; build; r
caught R114 "$(nall "  Part V (winback_ended_enabled): off — its controls: an in-memory \"1\" reads on, \"0\" reads off")" "N-SP5: Part V tested as !empty"
# R115 = M079: S123
libedit CrmApiClient.php "$CTOR_A" "$CTOR_R" && mkcopy R115 php '        if ($at === false || !$ctlYes || $ctlNo || $ctlStrict) {' '        if ($at === false || $ctlNo || $ctlStrict) {' && run_wrap "$W"; librestore; r
caught R115 "$(nall "$N5S6")" "N-SP5: S6 control yes ignored"
# R116 = M083: S123
libedit WaAutoReplyService.php "$S6_A" "$S6_R" && mkcopy R116 php '$at = is_string($src) ? strpos($src, SPR_S6_LINES . "\n") : false;' '$at = is_string($src) ? strpos($src, trim(SPR_S6_LINES)) : false;' && run_wrap "$W"; librestore; r
caught R116 "$(nall "$N5S6")" "N-SP5: the copy searched loosely (no newline after)"
# R117 = M085: S123
setcfg '$k["ai_tools_token"] = null;'; mkcopy R117 php '$tok = in_array($tok, ['\''absent'\'', '\''null'\''], true) ? '\''absent'\''' '$tok = in_array($tok, ['\''absent'\''], true) ? '\''absent'\''' && run_wrap "$W"; build; r
caught R117 "$(nall "  ai_tools_token (PluginConfig): absent")" "N-SP5: token null read as set"
# R118 = A028: S124
build apart; booksql 'DROP TABLE wa_channels'; mkcopy R118 php '        if (!$hasTable('\''wa_channels'\'')) { notRead('\''the channel registry is on and the book has no wa_channels table: no line\'\''s role can be read'\''); forOwner('\''the sample: NOT READ (no wa_channels)'\''); return; }' '        if (!$hasTable('\''wa_channels'\'')) { (fn(...$a) => null)('\''the channel registry is on and the book has no wa_channels table: no line\'\''s role can be read'\''); forOwner('\''the sample: NOT READ (no wa_channels)'\''); return; }' && run_wrap "$W"; build; r
caught R118 "$(nall "  NOT READ — the channel registry is on and the book has no wa_channels table: no line's role can be read" "  the sample: NOT READ (no wa_channels)")" "notRead() at :676 dropped"
# R119 = A029: S124
build apart; booksql 'DROP TABLE wa_channels'; mkcopy R119 php '        if (!$hasTable('\''wa_channels'\'')) { notRead('\''the channel registry is on and the book has no wa_channels table: no line\'\''s role can be read'\''); forOwner('\''the sample: NOT READ (no wa_channels)'\''); return; }' '        if (!$hasTable('\''wa_channels'\'')) { notRead('\''the channel registry is on and the book has no wa_channels table: no line\'\''s role can be read'\''); (fn(...$a) => null)('\''the sample: NOT READ (no wa_channels)'\''); return; }' && run_wrap "$W"; build; r
caught R119 "$(nall "  NOT READ — the channel registry is on and the book has no wa_channels table: no line's role can be read" "  the sample: NOT READ (no wa_channels)")" "forOwner() at :676 dropped"
# R120 = A044: S124
build phone500; mkcopy R120 php '    if (($kinds['\''look-up failed'\''] ?? 0) > 0) partly($kinds['\''look-up failed'\''] . '\'' look-up(s) failed (uCRM gave no answer to the number search): those numbers are not in the sample'\'');' '    if (($kinds['\''look-up failed'\''] ?? 0) > 0) (fn(...$a) => null)($kinds['\''look-up failed'\''] . '\'' look-up(s) failed (uCRM gave no answer to the number search): those numbers are not in the sample'\'');' && run_wrap "$W"; build; r
caught R120 "$(nall "  PARTIAL — 2 look-up(s) failed (uCRM gave no answer to the number search): those numbers are not in the sample" "$SAMPLE2" "  N-SP3: PARTIAL — read: 11; control 10 client(s) holding a service (the sample lost 2 number(s))")" "partly() at :752 dropped"
# R121 = M105: S124
build phone500; mkcopy R121 php '        elseif ($crm->bad('\''clients?phone='\'' . $needle . '\''&limit=10'\'') || $crm->bad(' '        elseif (false || $crm->bad(' && run_wrap "$W"; build; r
caught R121 "$(nall "  PARTIAL — 2 look-up(s) failed (uCRM gave no answer to the number search): those numbers are not in the sample" "$SAMPLE2" "  N-SP3: PARTIAL — read: 11; control 10 client(s) holding a service (the sample lost 2 number(s))")" "sample: a failed phone search not a failed look-up"
# R122 = M112: S124
build phone500; mkcopy R122 php '    $sampleLost = $stopped + ($kinds['\''look-up failed'\''] ?? 0) + ' '    $sampleLost = $stopped + 0 + ' && run_wrap "$W"; build; r
caught R122 "$(nall "  PARTIAL — 2 look-up(s) failed (uCRM gave no answer to the number search): those numbers are not in the sample" "$SAMPLE2" "  N-SP3: PARTIAL — read: 11; control 10 client(s) holding a service (the sample lost 2 number(s))")" "sample: sampleLost without the failed look-ups"
# R123 = M106: S124
build search500; mkcopy R123 php '|| $crm->bad('\''clients?search='\'' . $needle . '\''&limit=10'\'')) $k = '\''look-up failed'\'';' ') $k = '\''look-up failed'\'';' && run_wrap "$W"; build; r
caught R123 "$(nall "  the sample: 9 of 9 number(s) read, 7 client(s) from the chats — PARTIAL (1 look-up(s) failed)")" "sample: a failed name search not a failed look-up"
# R124 = M103: S124
libedit CrmApiClient.php "$GET_A" "$PHONE_R" && mkcopy R124 php '        if (empty($id['\''ok'\''])) $k = '\''look-up failed'\'';' '        if (false) $k = '\''look-up failed'\'';' && run_wrap "$W"; librestore; r
caught R124 "$(nall "  who each number is (DishNetTools::identifyCustomerByPhone): one client: 6 · several clients: 1 · look-up failed: 2" "$SAMPLE2")" "sample: a look-up not ok counted as found"
# R125 = M120: S125
build bobject; mkcopy R125 php '        if ($rows !== [] && array_keys($rows) !== range(0, count($rows) - 1)) return [$i === 0 ? null : $all, '\''page '\'' . ($i + 1) . '\'' is not a list'\''];' '        if (false) return [$i === 0 ? null : $all, '\''page '\'' . ($i + 1) . '\'' is not a list'\''];' && run_wrap "$W"; build; r
caught R125 "$(nall "  NOT READ — the full services list could not be read: page 1 is not a list")" "pages: a page not a list passes"
# R126 = A056: S125
build probeobj; mkcopy R126 php '        if ($row === null || !is_int($row['\''status'\''] ?? null)) { $probeBad[$k] = '\''an answer that is not a list of records'\''; continue; }' '        if ($row === null || !is_int($row['\''status'\''] ?? null)) { $_m_probeBad[$k] = '\''an answer that is not a list of records'\''; continue; }' && run_wrap "$W"; build; r
caught R126 "$(nall "  N-SP4: INDETERMINATE — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: code(s) not settled by asking")" "\$probeBad[...] = at :816 dropped"
# R127 = M129: S125
build probeobj; mkcopy R127 php '        if ($row === null || !is_int($row['\''status'\''] ?? null)) { $probeBad[$k] = '\''an answer that is not a list of records'\''; continue; }' '        if ($row === null || !is_int($row['\''status'\''] ?? null)) { $none[] = $k; continue; }' && run_wrap "$W"; build; r
caught R127 "$(nall "  N-SP4: INDETERMINATE — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at INDETERMINATE; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: code(s) not settled by asking")" "b: a probe not a list of records read as none"
# R128 = A061: S125
build codes11; mkcopy R128 php '        $codesUsed++;' '        ($codesUsed += 0);' && run_wrap "$W"; build; r
caught R128 "$(nall "  added to the sample from the full list: 0: 1 · 1: 3 · 2: 1 · 3: 1 · 4: 2 · 5: 1 · 6: 1 · 7: 1 · 8: 1 · 9: 1 (by code: at most 3 a code it shows, and the first client asked by a code it leaves out)")" "\$codesUsed++ at :828 dropped"
# R129 = M132: S125
build codes11; mkcopy R129 php '        if ($codesUsed >= MAX_CODES) break;' '        if (false) break;' && run_wrap "$W"; build; r
caught R129 "$(nall "  added to the sample from the full list: 0: 1 · 1: 3 · 2: 1 · 3: 1 · 4: 2 · 5: 1 · 6: 1 · 7: 1 · 8: 1 · 9: 1 (by code: at most 3 a code it shows, and the first client asked by a code it leaves out)")" "b: MAX_CODES never stops"
# R130 = M197: S125
build dupb; mkcopy R130 php '    $clean = $ind === [] && !$short && $missing === [] && $cut === 0;' '    $clean = $ind === [] && !$short && $missing === [];' && run_wrap "$W"; build; r
caught R130 "$(nall "  N-SP4: NOT CLEAN — missing none; cut 1;")" "N-SP4: clean without cut"
# R131 = M202: S125
build code10; mkcopy R131 php '        $codes = array_unique(array_merge(CODES, array_keys($bBy[$id] ?? [])));' '        $codes = CODES;' && run_wrap "$W"; build; r
caught R131 "$(nall "  N-SP4: NOT CLEAN — missing 10: 1; cut 1;")" "N-SP4: the client's codes only 0-9"
# R132 = A071: S126
build p2nc; mkcopy R132 php '        if (in_array($r['\''p2'\''], ['\''not asked'\''], true) || strncmp($r['\''p2'\''], '\''no connection'\'', 13) === 0 || $r['\''p2'\''] === '\''no answer and no error recorded'\'') $lost++;' '        if (in_array($r['\''p2'\''], ['\''not asked'\''], true) || strncmp($r['\''p2'\''], '\''no connection'\'', 13) === 0 || $r['\''p2'\''] === '\''no answer and no error recorded'\'') ($lost += 0);' && run_wrap "$W"; build; r
caught R132 "$(nall "  PARTIAL — 1 answer(s) not had (no connection, or this run's limits)" "  N-SP2: HTTP 405: 10 · no connection (another reason): 1 — PARTIAL")" "\$lost++ at :915 dropped"
# R133 = A076: S126
build p2nc; mkcopy R133 php '    if ($lost > 0) partly($lost . '\'' answer(s) not had (no connection, or this run\'\''s limits)'\'');' '    if ($lost > 0) (fn(...$a) => null)($lost . '\'' answer(s) not had (no connection, or this run\'\''s limits)'\'');' && run_wrap "$W"; build; r
caught R133 "$(nall "  PARTIAL — 1 answer(s) not had (no connection, or this run's limits)" "  N-SP2: HTTP 405: 10 · no connection (another reason): 1 — PARTIAL")" "partly() at :933 dropped"
# R134 = M153: S126
build p2nc; mkcopy R134 php '|| strncmp($r['\''p2'\''], '\''no connection'\'', 13) === 0 || $r['\''p2'\'']' '|| false || $r['\''p2'\'']' && run_wrap "$W"; build; r
caught R134 "$(nall "  PARTIAL — 1 answer(s) not had (no connection, or this run's limits)" "  N-SP2: HTTP 405: 10 · no connection (another reason): 1 — PARTIAL")" "N-SP2: no connection not lost"
# R135 = M159: S126
build p2nc; mkcopy R135 php '($notReached + $lost + $gap > 0 ? '\'' — PARTIAL'\'' : '\'''\''));' '($notReached + $gap > 0 ? '\'' — PARTIAL'\'' : '\'''\''));' && run_wrap "$W"; build; r
caught R135 "$(nall "  PARTIAL — 1 answer(s) not had (no connection, or this run's limits)" "  N-SP2: HTTP 405: 10 · no connection (another reason): 1 — PARTIAL")" "N-SP2: owner PARTIAL without lost"
# R136 = A072: S126
build percli a500; mkcopy R136 php '            if (!$r['\''a'\'']->ok()) bump($cmp, '\''the filtered path not read'\'');' '            if (!$r['\''a'\'']->ok()) (fn(&$c, ...$a) => null)($cmp, '\''the filtered path not read'\'');' && run_wrap "$W"; build; r
caught R136 "$(nall "  where it answered a list, against the filtered path: the filtered path not read: 1 · the same ids and codes: 10")" "bump() at :917 dropped"
# R137 = M154: S126
build bbigid; mkcopy R137 php '|| $r['\''p2'\''] === '\''no answer and no error recorded'\'') $lost++;' '|| false) $lost++;' && run_wrap "$W"; build; r
caught R137 "$(nall "  N-SP2: HTTP 405: 11 · no answer and no error recorded: 1 — PARTIAL")" "N-SP2: no answer not lost"
# R138 = A084: S120
build anc; mkcopy R138 php '        if (!$r['\''a'\'']->ok()) { if ($r['\''acut'\''] || in_array($r['\''a'\'']->why(), ['\''no connection'\'', '\''failed'\'', '\''no uCRM client'\''], true) || strncmp($r['\''a'\'']->why(), '\''threw '\'', 6) === 0) $lost++; else $refused++; }' '        if (!$r['\''a'\'']->ok()) { if ($r['\''acut'\''] || in_array($r['\''a'\'']->why(), ['\''no connection'\'', '\''failed'\'', '\''no uCRM client'\''], true) || strncmp($r['\''a'\'']->why(), '\''threw '\'', 6) === 0) ($lost += 0); else $refused++; }' && run_wrap "$W"; build; r
caught R138 "$(nall "  N-SP3: PARTIAL — read: 10 · no connection: 1; control 9 client(s) holding a service" "  PARTIAL — 1 read(s) with no answer (no connection, this run's limits, or the client)")" "\$lost++ at :949 dropped"
# R139 = A087: S120
build anc; mkcopy R139 php '    if ($lost > 0) partly($lost . '\'' read(s) with no answer (no connection, this run\'\''s limits, or the client)'\'');' '    if ($lost > 0) (fn(...$a) => null)($lost . '\'' read(s) with no answer (no connection, this run\'\''s limits, or the client)'\'');' && run_wrap "$W"; build; r
caught R139 "$(nall "  N-SP3: PARTIAL — read: 10 · no connection: 1; control 9 client(s) holding a service" "  PARTIAL — 1 read(s) with no answer (no connection, this run's limits, or the client)")" "partly() at :954 dropped"
# R140 = M162: S120
build anc; mkcopy R140 php 'in_array($r['\''a'\'']->why(), ['\''no connection'\'', '\''failed'\'', '\''no uCRM client'\''], true) || strncmp($r['\''a'\'']->why(), '\''threw '\'', 6) === 0) $lost++;' 'false || strncmp($r['\''a'\'']->why(), '\''threw '\'', 6) === 0) $lost++;' && run_wrap "$W"; build; r
caught R140 "$(nall "  N-SP3: PARTIAL — read: 10 · no connection: 1; control 9 client(s) holding a service" "  PARTIAL — 1 read(s) with no answer (no connection, this run's limits, or the client)")" "N-SP3: no connection/failed/no client counted refused"
# R141 = M167: S120
build anc; mkcopy R141 php '    $short = ($notReached + $lost + $sampleLost + $gap > 0) || !$sampleRead;' '    $short = ($notReached + $sampleLost + $gap > 0) || !$sampleRead;' && run_wrap "$W"; build; r
caught R141 "$(nall "  N-SP3: PARTIAL — read: 10 · no connection: 1; control 9 client(s) holding a service" "  PARTIAL — 1 read(s) with no answer (no connection, this run's limits, or the client)")" "N-SP3: short without lost"
# R142 = M163: S127
libedit CrmApiClient.php "$GET_A" "$A6002_R" && mkcopy R142 php '|| strncmp($r['\''a'\'']->why(), '\''threw '\'', 6) === 0) $lost++;' '|| false) $lost++;' && run_wrap "$W"; librestore; r
caught R142 "$(nall "  PARTIAL — 1 read(s) with no answer (no connection, this run's limits, or the client)")" "N-SP3: a throw counted refused"
# R143 = a probe edit + M136: S121 (22; 15 before round 16)
mkcopy R143 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 22;' '$r['\''a'\''] = $res; $r['\''acut'\''] = $crm->cut($pa);' '$r['\''a'\''] = $res; $r['\''acut'\''] = false;' && run_wrap "$W"; r
caught R143 "$(nall "  N-SP3: PARTIAL — not asked (this run's limits): 1; control 0 client(s) holding a service" "  1 of 11 client(s) read; not asked (this run's limits): 1")" "per: acut never set (the limit at 22)"
# R144 = a probe edit + M164: S121 (22; 15 before round 16)
mkcopy R144 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 22;' '        if ($r['\''acut'\'']) $w = '\''not asked (this run\'\''s limits)'\'';' '        if (false) $w = '\''not asked (this run\'\''s limits)'\'';' && run_wrap "$W"; r
caught R144 "$(nall "  N-SP3: PARTIAL — not asked (this run's limits): 1; control 0 client(s) holding a service" "  1 of 11 client(s) read; not asked (this run's limits): 1")" "N-SP3: a cut read word not set (the limit at 22)"
# R145 = a probe edit + A086: S121 (35; 28 before round 16)
mkcopy R145 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 35;' '    if ($notReached > 0) partly($notReached . '\'' client(s) not read: '\'' . $stopAt);' '    if ($notReached > 0) (fn(...$a) => null)($notReached . '\'' client(s) not read: '\'' . $stopAt);' && run_wrap "$W"; r
caught R145 "$(nall "  PARTIAL — 10 client(s) not read: this run's limit of 35 uCRM requests was reached")" "partly() at :953 dropped (the limit at 35)"
# R146 = a probe edit + M249: S121 (35; 28 before round 16)
mkcopy R146 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 35;' '            if ($stop !== null) $o = '\''not reached'\'';
            else {' '            if (false) $o = '\''not reached'\'';
            else {' && run_wrap "$W"; r
caught R146 "$(nall "  N-SP6: not reached: 6 of 6 cancellation(s)${N6HNR} — PARTIAL")" "N-SP6: the stop ignored (the limit at 35)"
# R147 = a probe edit + A124: S121 (147; 140 before round 16)
build c4; mkcopy R147 php 'const MAX_GETS = 3000;' 'const MAX_GETS = 147;' '    $lost = $notReached + $cFailed + ($dWords['\''not read'\''] ?? 0) + $sampleLost + $gap;
    if ($notReached > 0) partly($notReached . '\'' client(s) not asked: '\'' . $stopAt);' '    $lost = $notReached + $cFailed + ($dWords['\''not read'\''] ?? 0) + $sampleLost + $gap;
    if ($notReached > 0) (fn(...$a) => null)($notReached . '\'' client(s) not asked: '\'' . $stopAt);' && run_wrap "$W"; build; r
caught R147 "$(nall "  N-SP4: PARTIAL — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 3${N4NOTE} — PARTIAL" "== done: 5 reading(s) NOT READ, PARTIAL or INDETERMINATE (N-SP2, N-SP3, N-SP4, N-SP7, N-SP6) — send the log ==")" "partly() at :1036 dropped (a code-4 row for 6001, the limit at 147)"
# R148 = M183: S128
build nochattables nosvc; mkcopy R148 php 'forOwner('\''N-SP3: INDETERMINATE (no client in the sample'\'' . ($sampleRead ? '\'''\'' : '\''; the sample not read'\'') . '\'')'\'');' 'forOwner('\''N-SP3: INDETERMINATE (no client in the sample'\'' . '\'''\'' . '\'')'\'');' && run_wrap "$W"; build; r
caught R148 "$(nall "  N-SP3: INDETERMINATE (no client in the sample; the sample not read)" "  N-SP4: INDETERMINATE (no client in the sample; the sample not read)")" "N-SP3: no-sample owner note dropped"
# R149 = M221: S128
build nochattables nosvc; mkcopy R149 php 'forOwner('\''N-SP4: INDETERMINATE (no client in the sample'\'' . ($sampleRead ? '\'''\'' : '\''; the sample not read'\'') . '\'')'\'');' 'forOwner('\''N-SP4: INDETERMINATE (no client in the sample'\'' . '\'''\'' . '\'')'\'');' && run_wrap "$W"; build; r
caught R149 "$(nall "  N-SP3: INDETERMINATE (no client in the sample; the sample not read)" "  N-SP4: INDETERMINATE (no client in the sample; the sample not read)")" "N-SP4: no-sample owner note dropped"
# R150 = A099: S128
build quiet nosvc; mkcopy R150 php '    if ($nSampled === 0) { $heldPartly($held); indeterminate('\''no client in the sample'\''); forOwner('\''N-SP4: INDETERMINATE (no client in the sample'\'' . ($sampleRead ? '\'''\'' : '\''; the sample not read'\'') . '\'')'\''); return; }' '    if ($nSampled === 0) { $heldPartly($held); (fn(...$a) => null)('\''no client in the sample'\''); forOwner('\''N-SP4: INDETERMINATE (no client in the sample'\'' . ($sampleRead ? '\'''\'' : '\''; the sample not read'\'') . '\'')'\''); return; }' && run_wrap "$W"; build; r
caught R150 "$(nall "== done: 4 reading(s) NOT READ, PARTIAL or INDETERMINATE (N-SP2, N-SP3, N-SP4, N-SP7) — send the log ==")" "indeterminate() at :982 dropped"
# R151 = M140: S129
instlib "$SB/lib-th.php"; mkcopy R151 php '            if ($inst === null) $r['\''cmp'\''] = ['\''differ'\'', $side($res), $instWhy === '\'''\'' ? '\''failed'\'' : $instWhy, false];' '            if ($inst === null) $r['\''cmp'\''] = ['\''agree'\'', $side($res), $instWhy === '\'''\'' ? '\''failed'\'' : $instWhy, false];' && run_wrap "$W" --after; uninstlib; r
caught R151 "$(nall "  N-SP3 --after: the copy and the installed read agree on 0, DIFFER on 11 — INDETERMINATE" "; 11 client(s) whose (a) was not read; --after: the copy and the install")" "per: --after a throw agrees"
# R152 = M141: S129
instlib "$SB/lib-th.php"; mkcopy R152 php '            $r['\''ai'\''] = $inst ?? SprServicesResult::refused($instWhy === '\'''\'' ? '\''failed'\'' : '\''threw'\'');' '            $r['\''ai'\''] = $inst ?? $res;' && run_wrap "$W" --after; uninstlib; r
caught R152 "$(nall "  N-SP3 --after: the copy and the installed read agree on 0, DIFFER on 11 — INDETERMINATE" "; 11 client(s) whose (a) was not read; --after: the copy and the install")" "per: --after a throw judged as the copy"
# R153 = M230: S130
build bomit6001 cempty1; mkcopy R153 php '        if ($aRes->ok()) foreach ($aRes->rows() as $row) $held[$row['\''status'\'']][] = $row['\''id'\''];' '        if (false) foreach ($aRes->rows() as $row) $held[$row['\''status'\'']][] = $row['\''id'\''];' && run_wrap "$W"; build; r
caught R153 "$([ "$(cx "$N7RL1")" = 0 ] && [ "$(cx "$N7CLL1")" = 1 ] && echo yes || echo no)" "N-SP7: held without (a): its line gone (round 21: the owner line names the probe form's control's row too)"
# R154 = M233: S130
build hidden3 nochat404 probestr3; mkcopy R154 php '    $hl = array_values(array_unique(array_merge(array_intersect($hidden, LIVE), array_diff(array_keys($seen), array_keys($bCodes)))));' '    $hl = array_values(array_unique(array_merge([], array_diff(array_keys($seen), array_keys($bCodes)))));' && run_wrap "$W"; build; r
caught R154 "$(nall "  N-SP7: INDETERMINATE (the full services list leaves out live code(s) 3)")" "N-SP7: hl without hidden"
# R155 = A059: S31
build b-endless; mkcopy R155 php '        if (is_int($row['\''clientId'\''] ?? null) && $row['\''clientId'\''] > 0 && !isset($sample[$row['\''clientId'\'']])) { $sample[$row['\''clientId'\'']] = '\''code '\'' . $k; bump($added, $k); }' '        if (is_int($row['\''clientId'\''] ?? null) && $row['\''clientId'\''] > 0 && !isset($sample[$row['\''clientId'\'']])) { $sample[$row['\''clientId'\'']] = '\''code '\'' . $k; (fn(&$c, ...$a) => null)($added, $k); }' && run_wrap "$W"; build; r
caught R155 "$(nall "  added to the sample from the full list: 1: 3 · 4: 1 · 7: 1 (by code: at most 3 a code it shows, and the first client asked by a code it leaves out)")" "bump() at :819 dropped"
# R156 = M119: S125
build bnojson; mkcopy R156 php '        if (count($rows) === 1 && array_key_exists('\''raw'\'', $rows) && !is_array($rows['\''raw'\''])) return' '        if (false) return' && run_wrap "$W"; build; r
caught R156 "$(nall "  NOT READ — the full services list could not be read: page 1 is not JSON")" "pages: a page not JSON passes"
# R157 = a probe edit: S131
build arclead; mkcopy R157 php '    $unlisted = array_values(array_diff(array_keys($live), array_keys($listed)));' '    $unlisted = [];' && run_wrap "$W"; build; r
caught R157 "$(nall "  uCRM leads holding a live service: 1" "$Q31")" "N-SP7: the clients the client list leaves out never read (an archived lead unseen)"
# R158 = a probe edit: S131
build arclead arc404; mkcopy R158 php '    if ($ul['\''not read'\''] > 0) $ind[] =' '    if (false) $ind[] =' && run_wrap "$W"; build; r
caught R158 "$(nall "$Q31")" "N-SP7: a record not read taken for no lead (Q3 (2))"
# ── round 5: the owner block (root docs/83 §7.3, §7.4; O2, O3, O17) — each copy run where only its change shows ──
# R159: Part U always held — S132 (N-SP4 NOT CLEAN)
build omit; mkcopy R159 php "(\$pu === [] ? 'held, if the log" "(true ? 'held, if the log" && { instlib; run_wrap "$W" --after; uninstlib; }; build; r
caught R159 "$(ny "${PARTUP}NOT held (N-SP4 not CLEAN)${PARTUE}")" "Part U always held (S132: N-SP4 NOT CLEAN)"
# R160: the Part U line dropped, before deployment — S1
mkcopy R160 php "if (!\$after) forOwner('Part U: not decided" "if (!\$after) (fn(...\$a) => null)('Part U: not decided" && run_wrap "$W"; r
caught R160 "$([ "$(lastowner)" != "$PARTU0" ] && echo yes || echo no)" "the Part U line dropped before deployment (S1)"
# R161: the Part U line dropped, with --after — S6
mkcopy R161 php "    forOwner('Part U, this script" "    (fn(...\$a) => null)('Part U, this script" && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R161 "$([ "$(lastowner)" != "${PARTUP}${PARTUH}" ] && echo yes || echo no)" "the Part U line dropped with --after (S6)"
# R162: held ignoring N-SP4's word — S132
build omit; mkcopy R162 php "    if (\$n4Word !== 'CLEAN') \$pu[] = 'N-SP4 not CLEAN';" "" && { instlib; run_wrap "$W" --after; uninstlib; }; build; r
caught R162 "$(ny "${PARTUP}NOT held (N-SP4 not CLEAN)${PARTUE}")" "Part U held ignoring N-SP4's word (S132)"
# R163: held ignoring the readings — S133 (N-SP7 INDETERMINATE)
build noleads; mkcopy R163 php "    if (!allMade()) \$pu[] = 'a reading NOT READ, PARTIAL or INDETERMINATE';" "" && { instlib; run_wrap "$W" --after; uninstlib; }; build; r
caught R163 "$(ny "${PARTUP}NOT held (a reading NOT READ, PARTIAL or INDETERMINATE)${PARTUE}")" "Part U held ignoring a reading INDETERMINATE (S133)"
# R164: Part U ignoring PHP notices (the last line's condition, notices included) — S134
mkcopy R164 php "    if (!allMade()) \$pu[] =" "    if (\$GLOBALS['missed'] + \$GLOBALS['partial'] + \$GLOBALS['inconclusive'] > 0) \$pu[] =" "head('N-SP1 — which configuration" "trigger_error('PLANT_WARNTEXT', E_USER_WARNING); head('N-SP1 — which configuration" && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R164 "$(ny "${PARTUP}NOT held (a reading NOT READ, PARTIAL or INDETERMINATE)${PARTUE}")" "Part U held over a PHP notice (S134)"
# R165: the N-SP3 --after difference not named — S7
instlib "$SB/lib-weak.php"; build strstatus; mkcopy R165 php "    elseif (\$n3After > 0) \$pu[] =" "    elseif (false) \$pu[] =" && run_wrap "$W" --after; build; uninstlib; r
caught R165 "$(ny "${PARTUP}NOT held (a reading NOT READ, PARTIAL or INDETERMINATE; N-SP4 not CLEAN; N-SP3 --after differs on 1 client(s))${PARTUE}")" "Part U: the difference not named (S7)"
# R166: N-SP3 --after not made, unnamed — S135
build no-ucrm; mkcopy R166 php "    if (\$n3After === null) \$pu[] = 'N-SP3 --after not made';" "    if (\$n3After === null) {}" && { instlib; run_wrap "$W" --after; uninstlib; }; build; r
caught R166 "$(ny "${PARTUP}NOT held (a reading NOT READ, PARTIAL or INDETERMINATE; N-SP4 not CLEAN; N-SP3 --after not made)${PARTUE}")" "Part U: N-SP3 --after not made, unnamed (S135)"
# R167: N-SP3 --after's count never kept for Part U — S6
mkcopy R167 php "        \$n3After = array_sum(\$differ);" "" && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R167 "$(ny "${PARTUP}${PARTUH}")" "N-SP3 --after's count not kept: Part U never held (S6)"
# R168: N-SP4's word never kept for Part U — S6
mkcopy R168 php "    \$n4Word = \$word;" "" && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R168 "$(ny "${PARTUP}${PARTUH}")" "N-SP4's word not kept: Part U never held (S6)"
# R169: N-SP6's instruction only for still live — S43 (unread, none still live)
build down; mkcopy R169 php "(\$tot['still live'] + \$tot['not ended'] + \$nl + \$tot['unread'] + \$tot['not reached'] > 0 ?" "(\$tot['still live'] > 0 ?" && run_wrap "$W"; build; r
caught R169 "$(ny "  N-SP6: unread: 6 of 6 cancellation(s)${N6HUR} — PARTIAL")" "N-SP6's instruction only for still live (S43)"
# R170: the instruction ignoring not reached — S42
build closed; mkcopy R170 php "\$tot['still live'] + \$tot['not ended'] + \$nl + \$tot['unread'] + \$tot['not reached'] > 0" "\$tot['still live'] + \$tot['not ended'] + \$nl + \$tot['unread'] > 0" && run_wrap "$W"; build; r
caught R170 "$(ny "  N-SP6: not reached: 6 of 6 cancellation(s)${N6HNR} — PARTIAL")" "N-SP6's instruction ignoring not reached (S42)"
# R171: the instruction ignoring unread — S43
build down; mkcopy R171 php "\$tot['still live'] + \$tot['not ended'] + \$nl + \$tot['unread'] + \$tot['not reached'] > 0" "\$tot['still live'] + \$tot['not ended'] + \$nl + \$tot['not reached'] > 0" && run_wrap "$W"; build; r
caught R171 "$(ny "  N-SP6: unread: 6 of 6 cancellation(s)${N6HUR} — PARTIAL")" "N-SP6's instruction ignoring unread (S43)"
# R172: the control line always holds — S35
build noleads; mkcopy R172 php "with a live service): ' . (\$ctl ? 'holds' : 'does not hold'));" "with a live service): ' . 'holds');" && run_wrap "$W"; build; r
caught R172 "$(ny "$CTLN")" "N-SP7's control line always holds (S35)"
# R173: the owner line's control always holds — S35
build noleads; mkcopy R173 php "; control ' . (\$ctl ? 'holds' : 'does not hold') . '; '" "; control holds; '" && run_wrap "$W"; build; r
caught R173 "$(ny "  N-SP7: INDETERMINATE (the control: no client with isLead true) — 0 uCRM lead(s) holding a live service; control does not hold; 0 lead(s)")" "N-SP7's owner line: the control always holds (S35)"
# R174: the control not the one the INDETERMINATE lines judge (no live service ignored) — S65
build nolive; mkcopy R174 php "    \$ctl = \$leads > 0 && count(\$live) > 0;" "    \$ctl = \$leads > 0;" && run_wrap "$W"; build; r
caught R174 "$(ny "$CTLN")" "N-SP7's control ignoring the clients with a live service (S65)"
# R175: the 405 note counting every failure — S43 (18 failures, none a 405)
build down; mkcopy R175 php "\$n405 = \$crm->why['services by clients/{id}/services']['HTTP 405'] ?? 0;" "\$n405 = \$crm->failed;" && run_wrap "$W"; build; r
caught R175 "$(yn "(of them, HTTP 405 on clients/{id}/services")" "the 405 note with no 405 on that path (S43)"
# R176: the 405 note dropped — S1
mkcopy R176 php "\$of = \$n405 > 0 ? [" "\$of = false ? [" && run_wrap "$W"; r
caught R176 "$(ny "$REQ")" "the 405 note dropped (S1)"
# R177: the sample's owner line without the clients from the full list — S1
mkcopy R177 php "if (\$nFull > 0) foreach" "if (false) foreach" && run_wrap "$W"; r
caught R177 "$(ny "  the sample: 9 of 9 number(s) read, 7 client(s) from the chats; with 4 from the full list, 11 client(s) in all")" "the sample's owner line: the full list's clients dropped (S1)"
# R178: the full list's clients counted as every sampled client — S1
mkcopy R178 php "\$nFull = count(array_filter(\$sample, fn(\$f) => \$f !== 'chat'));" "\$nFull = count(\$sample);" && run_wrap "$W"; r
caught R178 "$(ny "  the sample: 9 of 9 number(s) read, 7 client(s) from the chats; with 4 from the full list, 11 client(s) in all")" "the sample's owner line: every client counted from the full list (S1)"
# R179: N-SP3's word for a client read back to (read) — S1
mkcopy R179 php "        \$w = \$r['a']->ok() ? 'read' :" "        \$w = \$r['a']->ok() ? '(read)' :" && run_wrap "$W"; r
caught R179 "$(ny "$N3READ")" "N-SP3: a client read said (read) (S1)"
# R180: N-SP4's owner line without the note on (d) — S1
mkcopy R180 php " . '${N4NOTE}'" "" && run_wrap "$W"; r
caught R180 "$(ny "  N-SP4: CLEAN — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE}")" "N-SP4's owner line: (d) not said to be outside CLEAN (S1)"
# ── round 6: Part U's line against the run's exit, and three owner lines — each copy run where only its change shows ──
# R181: the held wording back to plain held — S6
mkcopy R181 php "'held, if the log\\'s == exit N == line below reads == exit 0 == — " "'held — " && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R181 "$([ "$(lastowner)" != "${PARTUP}${PARTUH}" ] && echo yes || echo no)" "Part U's held without 'if the log's == exit N == line below reads == exit 0 ==' (S6)"
# R182: the (d) note back to round 5's text — S1
mkcopy R182 php " . '${N4NOTE}'" " . ' (reported for the reminders, docs/83 §5; not part of CLEAN)'" && run_wrap "$W"; r
caught R182 "$(ny "  N-SP4: CLEAN — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE}")" "N-SP4's owner line: the (d) note back to 'not part of CLEAN' (S1)"
# R183: N-SP6's instruction ignoring that the private file was not written — S61's probe
mkcopy R183 php "    \$pdir = \$tmp . '/sp-private-' . \$token;" "    \$pdir = '/proc/sp-private-' . \$token;" "\$tot['not reached'] > 0 ? (\$written" "\$tot['not reached'] > 0 ? (true" && run_wrap "$W"; r
caught R183 "$(ny "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HANDNW} — INDETERMINATE (the private file)")" "N-SP6's instruction: from the private file, when none was written (S61)"
# R184: the --after DIFFER detail back to "another reason (not printed)" on both sides — S129
instlib "$SB/lib-th.php"; mkcopy R184 php "\$instWhy = 'threw ' . get_class(\$e);" "\$instWhy = 'the installed read threw ' . get_class(\$e);" "['differ', \$side(\$res), \$instWhy === '' ? 'failed' : \$instWhy, false]" "['differ', '(read)', \$instWhy, false]" && run_wrap "$W" --after; uninstlib; r
caught R184 "$(ny "$S129DIFF")" "the --after DIFFER detail: another reason (not printed) for a copy that read and an installed read that threw (S129)"
# R185: safeWhy's read back to (read) — S69 (both sides read, the rows differ)
instlib "$SB/lib-drop5.php"; mkcopy R185 php "return \$w === '' ? 'read' : \$w;" "return \$w === '' ? '(read)' : \$w;" && run_wrap "$W" --after; uninstlib; r
caught R185 "$([ "$(cx "  --after: this script's copy and the installed UcrmClientServices::read, on ok(), why() and (when both read) rows(): 10 agree; DIFFER on 1: copy \"read\", installed \"read\" (their rows differ): 1")" = 0 ] && [ "$(grep -cF 'DIFFER on 1: copy "(read)", installed "(read)" (their rows differ): 1' <<< "$OUT")" = 1 ] && echo yes || echo no)" "safeWhy: a read said (read) again, on both sides (S69)"
# ── round 7: the held wording, the owner's lines, the --after detail — each copy run where only its change shows ──
# R186: the held wording back to round 6's — S6
mkcopy R186 php "'held, if the log\\'s == exit N == line below reads == exit 0 == — this run switches nothing, and Part U stays off: root docs/83 §7.4 step 4 also needs, each once you are told, the revised Part U check (the 31 Dec one does not count), a day of the worker\\'s log and a look at Customer 360 for a client you know holds an Active service; send each log, say only whether Customer 360 showed that service, and whether its status word is the one uCRM shows for it (never a name, a phone number or an id), and switch nothing until you are told that all of it holds against root docs/83 §7.3 — then switching Part U on is yours, Part U alone: Part E and Part V stay off until you are told otherwise'" "'held, if this log ends == exit 0 == — the Part U check\\'s part is in its own log'" && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R186 "$([ "$(lastowner)" != "${PARTUP}${PARTUH}" ] && echo yes || echo no)" "Part U's held back to round 6's 'if this log ends == exit 0 ==' (S6)"
# R187: the (d) note back to round 6's — S1
mkcopy R187 php " . '${N4NOTE}'" " . ' (honoured, ignored, differs and not telling are for the reminders and decide nothing, docs/83 §5)'" && run_wrap "$W"; r
caught R187 "$(ny "  N-SP4: CLEAN — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE}")" "N-SP4's owner line: the (d) note back to round 6's, its words unquoted and no root (S1)"
# R188: N-SP6's instruction naming all four words, whatever it counts — S1 ("still live" and "not ended")
mkcopy R188 php "    \$handW = count(\$hand) > 1" "    \$hand = ['\"still live\"', '\"not ended\"', '\"unread\"', '\"not reached\"']; \$handW = count(\$hand) > 1" && run_wrap "$W"; r
caught R188 "$([ "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HSLNE}" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HALL}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6's instruction: every word named, counted or not (S1)"
# R189: N-SP2's note on uCRM's old per-client path dropped — S1
mkcopy R189 php ". (\$only405 ? ' — uCRM" ". (false ? ' — uCRM" && run_wrap "$W"; r
caught R189 "$(ny "  N-SP2: HTTP 405: 11${N2OLD}")" "N-SP2's owner line: the old per-client path not named (S1)"
# R190: Q3's line without what its answer means and what the other would — S1
mkcopy R190 php "): ' . \$q3 . \$q3Mean" "): ' . \$q3" && run_wrap "$W"; r
caught R190 "$(ny "${Q32}${Q3M2}")" "Q3's line: what (2) means and what (1) would mean dropped (S1)"
# R191: the --after detail back to each side's why() — S141 (an installed refusal with an empty reason said "read")
instlib "$SB/lib-empty.php"; build strstatus; mkcopy R191 php "\$side = fn(\$x): string => \$x->ok() ? '' : (\$x->why() === '' ? 'failed' : \$x->why());" "\$side = fn(\$x): string => \$x->why();" && run_wrap "$W" --after; build; uninstlib; r
caught R191 "$(ny "DIFFER on 1: copy \"a row with no integer status\", installed \"failed\": 1")" "the --after detail: a refusal with an empty reason said \"read\" (S141)"
# ── round 8: the Part U lines, Q3's meaning and its note, the numbers' counting — each copy run where its change shows ──
# R192: the before-deployment Part U line back to round 7's — S1
mkcopy R192 php "forOwner('Part U: not decided by this run, and it stays off — after deployment, root docs/83 §7.4 step 4 needs, each once you are told, this script with --after, the revised Part U check (the 31 Dec one does not count), a day of the worker\\'s log and a look at Customer 360; this run switches nothing');" "forOwner('Part U: not decided by this run — root docs/83 §7.3 needs, after deployment, the Part U check and this script with --after; this run switches nothing');" && run_wrap "$W"; r
caught R192 "$([ "$(lastowner)" != "$PARTU0" ] && echo yes || echo no)" "Part U's line before deployment back to round 7's: neither \"stays off\" nor the revised check (S1)"
# R193: the held back to round 7's — S6
mkcopy R193 php "'held, if the log\\'s == exit N == line below reads == exit 0 == — this run switches nothing, and Part U stays off: root docs/83 §7.4 step 4 also needs, each once you are told, the revised Part U check (the 31 Dec one does not count), a day of the worker\\'s log and a look at Customer 360 for a client you know holds an Active service; send each log, say only whether Customer 360 showed that service, and whether its status word is the one uCRM shows for it (never a name, a phone number or an id), and switch nothing until you are told that all of it holds against root docs/83 §7.3 — then switching Part U on is yours, Part U alone: Part E and Part V stay off until you are told otherwise'" "'held, if the log\\'s == exit N == line below reads == exit 0 == — this run switches nothing: Part U also needs the Part U check\\'s own log (root docs/83 §7.2), then the switch is the owner\\'s'" && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R193 "$([ "$(lastowner)" != "${PARTUP}${PARTUH}" ] && echo yes || echo no)" "Part U's held back to round 7's: the 31 Dec check not excluded, both logs not asked for (S6)"
# R194: Q3's (1) given the (2) form's sentences — S27
build hidden3; mkcopy R194 php "        : '. (1) means: service mode for every read that fails; (2) would mean: a uCRM lead whose services cannot be read keeps the sign-up posture. Nothing for you to do';" "        : '. (2) means: a uCRM lead whose services cannot be read keeps the sign-up posture; (1) would mean: service mode for every read that fails. Nothing for you to do';" && run_wrap "$W"; build; r
caught R194 "$(ny "${Q31}${Q3M1}")" "Q3's (1) saying what (2) means as its own (S27)"
# R195: Q3's note with --after dropped — S6
mkcopy R195 php "        . (\$after ? ' (the run before deployment settles Q3, root docs/83 §7.4 step 3: this line is for comparison)' : ''));" "        . '');" && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R195 "$(ny "${Q32}${Q3M2}${Q3AFT}")" "--after: Q3's line without the note that the run before deployment settles Q3 (S6)"
# R196: the numbers line without how a number is counted — S1
mkcopy R196 php " number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); " " number(s) wrote in on the sales and support lines; " && run_wrap "$W"; r
caught R196 "$(ny "  9 number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); 9 read (the most recent 100 at most)")" "the numbers line: a number counted once, unsaid (S1)"
# ── round 9: the words the owner acts on — each copy judged by what its change prints, as well as by what it loses ──
# R197: the before-deployment Part U line back to round 8's — S1
mkcopy R197 php "forOwner('Part U: not decided by this run, and it stays off — after deployment, root docs/83 §7.4 step 4 needs, each once you are told, this script with --after, the revised Part U check (the 31 Dec one does not count), a day of the worker\\'s log and a look at Customer 360; this run switches nothing');" "forOwner('Part U: not decided by this run, and it stays off — after deployment, root docs/83 §7.3 needs this script with --after and the revised Part U check (the 31 Dec one does not count); this run switches nothing');" && run_wrap "$W"; r
caught R197 "$([ "$(lastowner)" = "$PARTU08" ] && echo yes || echo no)" "Part U's line before deployment back to round 8's: §7.4 step 4's worker log and Customer 360 unnamed (S1)"
# R198: the held back to round 8's — S6
mkcopy R198 php "'held, if the log\\'s == exit N == line below reads == exit 0 == — this run switches nothing, and Part U stays off: root docs/83 §7.4 step 4 also needs, each once you are told, the revised Part U check (the 31 Dec one does not count), a day of the worker\\'s log and a look at Customer 360 for a client you know holds an Active service; send each log, say only whether Customer 360 showed that service, and whether its status word is the one uCRM shows for it (never a name, a phone number or an id), and switch nothing until you are told that all of it holds against root docs/83 §7.3 — then switching Part U on is yours, Part U alone: Part E and Part V stay off until you are told otherwise'" "'held, if the log\\'s == exit N == line below reads == exit 0 == — this run switches nothing, and Part U stays off: it also needs the revised Part U check, run after deployment once you are told it is ready (the 31 Dec one does not count); send both logs, and switch nothing until both are read against root docs/83 §7.3 — the switch is then yours (root docs/83 §7.4 step 4)'" && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R198 "$([ "$(lastowner)" = "${PARTUP}${PARTUH8}" ] && echo yes || echo no)" "Part U's held back to round 8's: \"both logs\", the worker's log and Customer 360 unnamed (S6)"
# R199: N-SP7's owner line "for comparison" without --after too — S1
mkcopy R199 php "\$q3c = \$after ? ' (for comparison: the run before deployment settles Q3)' : '';" "\$q3c = ' (for comparison: the run before deployment settles Q3)';" && run_wrap "$W"; r
caught R199 "$([ "$(grep -cxF -- "$N7OWN" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "${N7OWN}${Q3C}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP7's owner line \"for comparison\" before deployment, where this run settles Q3 (S1)"
# R200: an early return with --after without its "for comparison" — S135 (uCRM not configured)
build no-ucrm; mkcopy R200 php "forOwner('N-SP7: NOT READ — Q3: (1)' . \$q3c); return; }" "forOwner('N-SP7: NOT READ — Q3: (1)'); return; }" && { instlib; run_wrap "$W" --after; uninstlib; }; build; r
caught R200 "$([ "$(grep -cxF -- "  N-SP7: NOT READ — Q3: (1)${Q3C}" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "  N-SP7: NOT READ — Q3: (1)" <<< "$OUT")" = 1 ] && echo yes || echo no)" "--after: N-SP7's early return not marked for comparison (S135)"
# R201: "nothing to check by hand" beside a row not read — S152
build nolive six5 appsbad1; mkcopy R201 php ": (\$bad === 0 && \$written ? ' — nothing to check by hand' : ''))" ": (\$written ? ' — nothing to check by hand' : ''))" && run_wrap "$W"; build; r
caught R201 "$(yn "  N-SP6: none live: 6 of 6 cancellation(s)${N6NONE} — INDETERMINATE (1 application row(s) whose data is not a JSON object, not read)")" "nothing to check by hand, though a row was not read (S152)"
# R202: "nothing to check by hand" dropped — S65
build nolive six5; mkcopy R202 php ": (\$bad === 0 && \$written ? ' — nothing to check by hand' : ''))" ": '')" && run_wrap "$W"; build; r
caught R202 "$([ "$(grep -cxF "  N-SP6: none live: 6 of 6 cancellation(s)${N6NONE}" <<< "$OUT")" = 0 ] && [ "$(grep -cxF '  N-SP6: none live: 6 of 6 cancellation(s)' <<< "$OUT")" = 1 ] && echo yes || echo no)" "none live alone: nothing to check by hand, unsaid (S65)"
# R203: N-SP6's ids line back to round 8's — S1
mkcopy R203 php "(never printed: the wrapper copies it beside the log and names it below the == done: … == line, or says there that it could not)" "(the wrapper copies it beside the log; never printed)" && run_wrap "$W"; r
caught R203 "$([ "$(grep -cxF -- "$N6IDS" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "$N6IDS8" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6's ids line: where the private file is named, unsaid (S1)"
# R204: N-SP6's check without where the private file is named — S1
mkcopy R204 php "from the private file named below the == done: … == line (root docs/83 §7.4; Q2\\'s check)'" "from the private file (root docs/83 §7.4; Q2\\'s check)'" && run_wrap "$W"; r
caught R204 "$([ "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HSLNE}" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HT8}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6's check: the private file not said to be named below the == done: … == line (S1)"
# ── round 10: N-SP6's "not ended", the check without the file, N-SP7's early returns, the held — each judged by what
# its change prints ──
# R205: N-SP6's not-ended check dropped — S153 (a client at code 6 alone)
build nolive endx6; mkcopy R205 php "                    if (\$o === 'none live') foreach (\$res->rows() as \$s) if (!in_array(\$s['status'], ENDED, true)) { \$o = 'not ended'; break; }
" "" && run_wrap "$W"; build; r
caught R205 "$(grep -qxF -- "  in all: none live: 6" <<< "$OUT" && ! grep -qF -- "not ended" <<< "$OUT" && echo yes || echo no)" "N-SP6: a client at code 6 alone counted none live, \"not ended\" never said (S153)"
# R206: "not ended" left out of the words to check by hand — S1 ("still live" and "not ended" counted)
mkcopy R206 php "'not ended' => \$tot['not ended'], 'none live'" "'none live'" && run_wrap "$W"; r
caught R206 "$([ "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HSLNE}" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HSL}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6's check: \"not ended\" counted, but the words to check name \"still live\" alone (S1)"
# R207: "not ended" not counted toward the check — S153 (not ended the only word to check)
build nolive endx6; mkcopy R207 php "\$tot['still live'] + \$tot['not ended'] + \$nl + \$tot['unread'] + \$tot['not reached'] > 0" "\$tot['still live'] + \$nl + \$tot['unread'] + \$tot['not reached'] > 0" && run_wrap "$W"; build; r
caught R207 "$([ "$(grep -cxF -- "  N-SP6: not ended: 1 · none live: 5 of 6 cancellation(s)${N6NONE}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6: nothing to check by hand beside a not-ended count (S153)"
# R208: 5 dropped from ENDED — S1 (6003, at 2 and 5)
mkcopy R208 php "const ENDED = [2, 5];" "const ENDED = [2];" && run_wrap "$W"; r
caught R208 "$([ -n "$PRIVF" ] && grep -qxF -- "$(printf 'not ended\tapplication 4102\tclient 6003\tcancelled 2026-12\tsuspend_only')" "$PRIVF" && echo yes || echo no)" "N-SP6: code 5 not taken as ended, a client at 2 and 5 alone reading \"not ended\" (S1)"
# R209: S61's probe with "nothing to check by hand" no longer needing the file written — S154
build nolive six5; mkcopy R209 php "    \$pdir = \$tmp . '/sp-private-' . \$token;" "    \$pdir = '/proc/sp-private-' . \$token;" ": (\$bad === 0 && \$written ? ' — nothing to check by hand' : ''))" ": (\$bad === 0 ? ' — nothing to check by hand' : ''))" && run_wrap "$W"; build; r
caught R209 "$([ "$(grep -cxF -- "  N-SP6: none live: 6 of 6 cancellation(s)${N6NONE} — INDETERMINATE (the private file)" <<< "$OUT")" = 1 ] && echo yes || echo no)" "nothing to check by hand, though the private file could not be written (S154)"
# R210: N-SP7's early return on the client list, with --after, without its "for comparison" — S155
build cl-fail; mkcopy R210 php "forOwner('N-SP7: NOT READ (the client list) — Q3: (1)' . \$q3c); return; }" "forOwner('N-SP7: NOT READ (the client list) — Q3: (1)'); return; }" && { instlib; run_wrap "$W" --after; uninstlib; }; build; r
caught R210 "$([ "$(grep -cxF -- "  N-SP7: NOT READ (the client list) — Q3: (1)${Q3C}" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "  N-SP7: NOT READ (the client list) — Q3: (1)" <<< "$OUT")" = 1 ] && echo yes || echo no)" "--after: N-SP7's early return on the client list not marked for comparison (S155)"
# R211: N-SP7's early return on a uCRM that stopped answering, with --after, without its "for comparison" — S155
build closed; mkcopy R211 php "forOwner('N-SP7: PARTIAL, not read (' . \$stop . ') — Q3: (1)' . \$q3c); return; }" "forOwner('N-SP7: PARTIAL, not read (' . \$stop . ') — Q3: (1)'); return; }" && { instlib; run_wrap "$W" --after; uninstlib; }; build; r
caught R211 "$([ "$(grep -cxF -- "  N-SP7: PARTIAL, not read (uCRM stopped answering (3 requests in a row found no connection)) — Q3: (1)${Q3C}" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "  N-SP7: PARTIAL, not read (uCRM stopped answering (3 requests in a row found no connection)) — Q3: (1)" <<< "$OUT")" = 1 ] && echo yes || echo no)" "--after: N-SP7's early return on a stopped uCRM not marked for comparison (S155)"
# R212: the held back to round 9's — S6
mkcopy R212 php " for a client you know holds an Active service; send each log, say only whether Customer 360 showed that service, and whether its status word is the one uCRM shows for it (never a name, a phone number or an id), and switch nothing until you are told that all of it holds against root docs/83 §7.3 — then switching Part U on is yours, Part U alone: Part E and Part V stay off until you are told otherwise'" "; send each log, and switch nothing until you are told that all of it holds against root docs/83 §7.3 — the switch is then yours'" && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R212 "$([ "$(lastowner)" = "${PARTUP}${PARTUH9}" ] && echo yes || echo no)" "Part U's held back to round 9's: what Customer 360 showed unasked, Part E and Part V not said to stay off (S6)"
# ── round 11: N-SP6's not ended by a middle row, and "none live" when N-SP4 did not read CLEAN — each judged by what
# its change prints ──
PRL6012="$(printf 'none live\tapplication 4111\tclient 6012\tcancelled 2026-11\tend_service')"   # 6012's line, read none live
# R213: not ended only when every row is at a code not in ENDED — S156 (6012 at 5, 7 and 2)
build ne572; mkcopy R213 php "                    if (\$o === 'none live') foreach (\$res->rows() as \$s) if (!in_array(\$s['status'], ENDED, true)) { \$o = 'not ended'; break; }" "                    if (\$o === 'none live' && \$res->rows() !== [] && !array_filter(\$res->rows(), fn(\$s) => in_array(\$s['status'], ENDED, true))) \$o = 'not ended';" && run_wrap "$W"; build; r
caught R213 "$([ -n "$PRIVF" ] && grep -qxF -- "$PRL6012" "$PRIVF" && echo yes || echo no)" "N-SP6: not ended only when every row is neither live nor ended: 6012 (5, 7, 2) read none live (S156)"
# R214: not ended from the first row alone — S156
build ne572; mkcopy R214 php "                    if (\$o === 'none live') foreach (\$res->rows() as \$s) if (!in_array(\$s['status'], ENDED, true)) { \$o = 'not ended'; break; }" "                    if (\$o === 'none live' && \$res->rows() !== [] && !in_array(array_values(\$res->rows())[0]['status'], ENDED, true)) \$o = 'not ended';" && run_wrap "$W"; build; r
caught R214 "$([ -n "$PRIVF" ] && grep -qxF -- "$PRL6012" "$PRIVF" && echo yes || echo no)" "N-SP6: not ended from the first row alone: 6012 (5 first) read none live (S156)"
# R215: not ended from the last row alone — S156
build ne572; mkcopy R215 php "                    if (\$o === 'none live') foreach (\$res->rows() as \$s) if (!in_array(\$s['status'], ENDED, true)) { \$o = 'not ended'; break; }" "                    if (\$o === 'none live' && \$res->rows() !== [] && !in_array(array_slice(\$res->rows(), -1)[0]['status'], ENDED, true)) \$o = 'not ended';" && run_wrap "$W"; build; r
caught R215 "$([ -n "$PRIVF" ] && grep -qxF -- "$PRL6012" "$PRIVF" && echo yes || echo no)" "N-SP6: not ended from the last row alone: 6012 (2 last) read none live (S156)"
# R216: 7 taken as ended too — S156
build ne572; mkcopy R216 php "const ENDED = [2, 5];" "const ENDED = [2, 5, 7];" && run_wrap "$W"; build; r
caught R216 "$([ -n "$PRIVF" ] && grep -qxF -- "$PRL6012" "$PRIVF" && echo yes || echo no)" "N-SP6: code 7 taken as ended: 6012 (5, 7, 2) read none live (S156)"
# R217: "not ended" left out of the by-month order — S156 (2026-11 holds all three)
build ne572; mkcopy R217 php "counts(\$c, ['still live', 'not ended', 'none live', 'unread', 'not reached'])" "counts(\$c, ['still live', 'none live', 'unread', 'not reached'])" && run_wrap "$W"; build; r
caught R217 "$([ "$(grep -cxF -- "    2026-11: still live: 1 · none live: 1 · not ended: 1" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6's month line: \"not ended\" out of its order, after \"none live\" (S156)"
# R218: the gate dropped: "none live" never checked — S82 (N-SP4 NOT CLEAN, 6001 none live)
build bomit6001 aomit6001; mkcopy R218 php "    \$nl = \$n4Word === 'CLEAN' ? 0 : \$tot['none live'];" "    \$nl = 0;" && run_wrap "$W"; build; r
caught R218 "$([ "$(grep -cxF -- "  N-SP6: still live: 1 · not ended: 1 · none live: 4 of 6 cancellation(s)${N6HSLNE}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6: N-SP4 NOT CLEAN, yet \"none live\" not to check and the line silent on why (S82)"
# R219: the sentence dropped — S82
build bomit6001 aomit6001; mkcopy R219 php "    \$nlS = \$nl > 0 ? ' — \"none live\" is checked too: N-SP4 did not read CLEAN, and N-SP6 reads the same filtered answer' : '';" "    \$nlS = '';" && run_wrap "$W"; build; r
caught R219 "$([ "$(grep -cxF -- "  N-SP6: still live: 1 · not ended: 1 · none live: 4 of 6 cancellation(s)${N6HSLNENL}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6: \"none live\" to check, the line not saying why (S82)"
# R220: "none live" out of the words to check, still counted toward the check — S82
build bomit6001 aomit6001; mkcopy R220 php "'none live' => \$nl, 'unread'" "'unread'" && run_wrap "$W"; build; r
caught R220 "$([ "$(grep -cxF -- "  N-SP6: still live: 1 · not ended: 1 · none live: 4 of 6 cancellation(s)${N6HSLNE}${N6NLS}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6: the line says \"none live\" is checked too, but the words to check leave it out (S82)"
# R221: "none live" among the words to check, not counted toward the check — S21 (every cancellation none live)
build empty-all; mkcopy R221 php "\$tot['still live'] + \$tot['not ended'] + \$nl + \$tot['unread']" "\$tot['still live'] + \$tot['not ended'] + \$tot['unread']" && run_wrap "$W"; build; r
caught R221 "$([ "$(grep -cxF -- "  N-SP6: none live: 6 of 6 cancellation(s)${N6NONE}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6: N-SP4 NOT CLEAN and every cancellation none live, yet nothing to check by hand (S21)"
# R222: the gate inverted — S1 (N-SP4 CLEAN)
mkcopy R222 php "\$n4Word === 'CLEAN' ? 0 : \$tot['none live']" "\$n4Word !== 'CLEAN' ? 0 : \$tot['none live']" && run_wrap "$W"; r
caught R222 "$([ "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HSLNENL}${N6NLS}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6: N-SP4 CLEAN, yet \"none live\" to check and said not to read CLEAN (S1)"
# R223: the held back to round 10's — S6
mkcopy R223 php " for a client you know holds an Active service; send each log, say only whether Customer 360 showed that service, and whether its status word is the one uCRM shows for it (never a name, a phone number or an id), and switch nothing" "; send each log and say what Customer 360 showed, and switch nothing" && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R223 "$([ "$(lastowner)" = "${PARTUP}${PARTUH10}" ] && echo yes || echo no)" "Part U's held back to round 10's: Customer 360 for no client you know holds a service, what it showed unbounded (S6)"
# ── round 12: "none live" under N-SP4 PARTIAL or no word, the sentence where the file was not written, the held — each
# judged by what its change prints ──
# R224: N-SP4 PARTIAL taken as CLEAN — S62 (c500)
build c500; mkcopy R224 php "    \$nl = \$n4Word === 'CLEAN' ? 0 : \$tot['none live'];" "    \$nl = (\$n4Word === 'CLEAN' || \$n4Word === 'PARTIAL') ? 0 : \$tot['none live'];" && run_wrap "$W"; build; r
caught R224 "$([ "$(grep -cxF -- "  N-SP6: still live: 2 · not ended: 1 · none live: 3 of 6 cancellation(s)${N6HSLNE}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6: N-SP4 PARTIAL taken as CLEAN: \"none live\" not to check, the line silent on why (S62)"
# R225: N-SP4 with no word taken as CLEAN — S128 (quiet nosvc: every cancellation none live)
build quiet nosvc; mkcopy R225 php "    \$nl = \$n4Word === 'CLEAN' ? 0 : \$tot['none live'];" "    \$nl = (\$n4Word ?? 'CLEAN') === 'CLEAN' ? 0 : \$tot['none live'];" && run_wrap "$W"; build; r
caught R225 "$([ "$(grep -cxF -- "  N-SP6: none live: 6 of 6 cancellation(s)${N6NONE}" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6: N-SP4 with no word taken as CLEAN: every cancellation none live, yet nothing to check by hand (S128)"
# R226: the sentence only where the private file was written — S157 (S61's probe on bomit6001 aomit6001)
build bomit6001 aomit6001; mkcopy R226 php "    \$pdir = \$tmp . '/sp-private-' . \$token;" "    \$pdir = '/proc/sp-private-' . \$token;" "from the private file named below the == done: … == line (root docs/83 §7.4; Q2\\'s check)'" "from the private file named below the == done: … == line (root docs/83 §7.4; Q2\\'s check)' . \$nlS" "so run the readings again for their ids (root docs/83 §7.4; Q2\\'s check)') . \$nlS" "so run the readings again for their ids (root docs/83 §7.4; Q2\\'s check)')" && run_wrap "$W"; build; r
caught R226 "$([ "$(grep -cxF -- "  N-SP6: still live: 1 · not ended: 1 · none live: 4 of 6 cancellation(s)${N6HNWNL} — INDETERMINATE (the private file)" <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP6: the file not written, \"none live\" to check, the line silent on why (S157)"
# R227: the held back to round 11's — S6
mkcopy R227 php "for a client you know holds an Active service; send each log, say only whether Customer 360 showed that service, and whether its status word is the one uCRM shows for it (never" "for a client you know holds a service; send each log, say only whether Customer 360 showed that service with the status word uCRM shows for it (never" && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R227 "$([ "$(lastowner)" = "${PARTUP}${PARTUH11}" ] && echo yes || echo no)" "Part U's held back to round 11's: Customer 360 for a client you know holds a service, one yes or no for both facts (S6)"
# ── round 13: the private file written whole, then renamed, and removed on a failure — each judged by what its change
# prints ──
# R228: the old direct write to ids.txt, with no cleanup — S158's probe
mkcopy R228 php "        \$written = @file_put_contents(\$pfp, \$body) === strlen(\$body) && @chmod(\$pfp, 0600) && @rename(\$pfp, \$pf);" "        \$written = (@file_put_contents(\$pf, \"still live\\tapplication 4101\\tclient 60\") && false) !== false && @chmod(\$pf, 0600);" "    if (!\$written && \$made) { @unlink(\$pfp); @unlink(\$pf); @rmdir(\$pdir); }
" "" && run_wrap "$W"; r
caught R228 "$([ -n "$PRIVF" ] && [ "$(grep -cxF -- "$(pfl 0 "$PRIVF")" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the old direct write, no cleanup: a cut file the log calls NOT WRITTEN kept and named for the owner to open (S158)"
# R229: the cleanup dropped — S158's probe
mkcopy R229 php "@file_put_contents(\$pfp, \$body) === strlen(\$body)" "(@file_put_contents(\$pfp, \"still live\\tapplication 4101\\tclient 60\") && false)" "    if (!\$written && \$made) { @unlink(\$pfp); @unlink(\$pf); @rmdir(\$pdir); }
" "" && run_wrap "$W"; r
caught R229 "$([ "$(grep -cxF -- "== NOT CLEAN: the container held 1 private folder(s) of ids whose file was not kept here: removed, unseen — send the log ==" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the reader's cleanup dropped: its part-written folder left for the wrapper to find, NOT CLEAN (S158)"
# R230: the rename's failure not counted in $written — S159's probe (the rename false), then $written without it
mkcopy R230 php "@rename(\$pfp, \$pf)" "false" "@chmod(\$pfp, 0600) && false;" "@chmod(\$pfp, 0600); false;" && run_wrap "$W"; r
caught R230 "$([ "$(grep -cxF -- "$N6IDS" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the rename's failure not counted: the reader says the ids were written, and no file is there to copy (S159)"
# ── round 14: the private file written under another name — judged by what its change prints ──
# R231: the private file written straight to ids.txt, its cleanup kept — S160's probe (the reader stopped between its
# write and its rename); judged(), as the copy is meant to stop before the reader's last line
mkcopy R231 php "@file_put_contents(\$pfp, \$body) === strlen(\$body)" "(@file_put_contents(\$pfp, \"still live\\tapplication 4101\\tclient 60\") && exit(137))" "\$pfp = \$pf . '.part';" "\$pfp = \$pf;" && run_wrap "$W"; r
judged R231 "$([ "$(grep -cxF -- "== the reader did not finish: docker exec ended with exit 137 (the container, its php or a signal stopped it) — its readings are not all made ==" <<< "$OUT")" = 1 ] && [ -n "$PRIVF" ] && [ "$(grep -cxF -- "$(pfl 0 "$PRIVF")" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the direct write to ids.txt: the reader stopped mid-write, and its cut file kept and named for the owner to open (S160)"

# ── weakened copies of the wrapper ──────────────────────────────────────────────────────────────────────────────────
mkcopy X0 sh "PLUGIN=\"dishnet-hybrid-sudan\"" "PLUGIN=\"dishnet-hybrid-sudan\"" && run_wrap "$W"
if ! ran X0; then :; elif [ "$RC" = 0 ] && [ "$(mode "$PRIVF")" = 600 ] && [ "$(mode "$LOGF")" = 600 ] && [ "$(leaks "$OUT")" = " none" ] && [ "$(yn "$CLEANL")" = yes ]; then ok "X0 control: the unchanged wrapper passes what the copies fail"; else bad "X0 control: the unchanged wrapper passes" "$(tail -5 <<< "$OUT")"; fi
standin; edit "$W" "mask() { sed -u -E 's/[0-9]{9,}/<digits>/g' 2>/dev/null || sed -E 's/[0-9]{9,}/<digits>/g'; }" "mask() { cat; }" && run_wrap "$W"; r
caught X1 "$(yn "70000049")" "no mask"
mkcopy X2 sh "docker exec -u \"\$OWNER\" \"\$CONTAINER\" head -c 1048576 \"\$PF\" </dev/null > \"\$PRIV.part\" 2>/dev/null" "docker exec -u \"\$OWNER\" \"\$CONTAINER\" head -c 1048576 \"\$PF\" </dev/null | tee \"\$PRIV.part\"" && run_wrap "$W"; r
caught X2 "$([ "$(leaks "$OUT")" != " none" ] && echo yes || echo no)" "the private file through the terminal and the log"
mkcopy X3 sh "&& chmod 600 \"\$PRIV.part\"" "&& chmod 644 \"\$PRIV.part\"" && run_wrap "$W"; r
caught X3 "$([ "$(mode "$PRIVF")" != 600 ] && echo yes || echo no)" "the private file readable by others"
mkcopy X4 sh "  for kind in sp-book- sp-private-; do
    LEFT=\"\$(sweep \"\$kind\")\"
    what=" "  for kind in sp-book-; do
    LEFT=\"\$(sweep \"\$kind\")\"
    what=" && run_wrap "$W"; r
caught X4 "$(ny "$CLEANL")" "the container's private folder not removed, nor shown"
mkcopy X5 sh "  docker exec -i -u \"\$OWNER\"" "  docker exec -i -u 0:0" && run_wrap "$W"; r
caught X5 "$([ "$(grep -cE '^exec -i -u 1000:1000 .* php .*-- ' "$SB/docker.log")" = 0 ] && echo yes || echo no)" "the reader run as root"
ctclean; build   # a reader run as root leaves root's folders in the container's /tmp, and may leave root's -wal or -shm
chown 0:0 "$D/plugin.sqlite3"; mkcopy X6 sh "0:*) refuse \"the book is root's — this script never runs the reader as root\" ;;" "" && run_wrap "$W"; chown 1000:1000 "$D/plugin.sqlite3"; r
if ! ran X6; then :; elif [ "$RC" != 1 ]; then ok "X6 caught (a root-owned book not refused)"; else bad "X6 NOT caught (a root-owned book not refused)"; fi
ctclean; build
mkdir -m 755 "$SB/ctmp/sp-private-root00000001"; : > "$SB/ctmp/sp-private-root00000001/ids.txt"
mkcopy X7 sh "\"\${LEFT##* } folder(s) could not be removed\")\"
         notclean ;;" "\"\${LEFT##* } folder(s) could not be removed\")\"
         ;;" && run_wrap "$W"; rm -rf "${SB:?}/ctmp/sp-private-root00000001"; r
caught X7 "$([ "$RC" = 0 ] && echo yes || echo no)" "a folder left in the container's /tmp not made exit 3"
mkcopy X8 sh "    || refuse \"--after: the installed plugin has no lib/UcrmClientServices.php (the fix is not deployed)\"" "    || true" && run_wrap "$W" --after; r
if ! ran X8; then :; elif [ "$RC" != 1 ]; then ok "X8 caught (--after not refused without the installed rule)"; else bad "X8 NOT caught (--after not refused without the installed rule)"; fi
: > "$SB/dockerfail-cat"; mkcopy X9 sh "        printf '\\n== NOT CLEAN: N-SP6\\x27s private file could not be copied out of the container: none was kept here — send the log ==\\n'
        notclean" "        printf '\\n== NOT CLEAN: N-SP6\\x27s private file could not be copied out of the container: none was kept here — send the log ==\\n'" \
  "               printf '== NOT CLEAN: the container held %s private folder(s) of ids whose file was not kept here: removed, unseen — send the log ==\\n' \"\${LEFT%% *}\"
               notclean" "               printf '== NOT CLEAN: the container held %s private folder(s) of ids whose file was not kept here: removed, unseen — send the log ==\\n' \"\${LEFT%% *}\"" && run_wrap "$W"; rm -f "$SB/dockerfail-cat"; r
caught X9 "$([ "$RC" = 0 ] && echo yes || echo no)" "a private file not copied out, exit 0 (with the after-sweep's backstop removed too)"
mkcopy X10 sh "trap finish EXIT" "" && { trapin "$W"; trap_run; }; r
if ! ran X10; then :; elif [ "$(leftover)" != 0 ]; then ok "X10 caught (no EXIT trap: Ctrl-C leaves the copy)"; else bad "X10 NOT caught (no EXIT trap)"; fi
ctclean
mkcopy X11 sh "( umask 077; : > \"\$LOG\" ) && chmod 600 \"\$LOG\"" "( umask 022; : > \"\$LOG\" ) && chmod 644 \"\$LOG\"" && run_wrap "$W"; r
caught X11 "$([ "$(mode "$LOGF")" != 600 ] && echo yes || echo no)" "the log readable by others"
mkcopy X12 sh "  docker exec -i -u \"\$OWNER\" -e \"DN_DATA_DIR=\$PDD\" -e \"TMPDIR=\$CTMP\"" "  docker exec -i -u \"\$OWNER\" -e \"DN_DATA_DIR=\$PDD\" -e \"TMPDIR=\${CTMP%/*}/ctmp2\"" && run_wrap "$W"; r
caught X12 "$([ "$(find "$SB/ctmp2" -mindepth 1 -maxdepth 1 -name 'sp-private-*' | wc -l)" != 0 ] && [ "$(yn "$CLEANL")" = no ] && echo yes || echo no)" "the reader's folders put where the wrapper does not sweep: the private folder left"
find "$SB/ctmp2" -mindepth 1 -maxdepth 1 -name 'sp-*' -exec rm -rf {} +
# F12: the reader in the container not stopped as the wrapper ends (a Ctrl-C it never receives)
mkcopy X13 sh "  st=\"\$(stop_reader)\"
" "  st=\"0 0\"
" && { : > "$SB/dockerdetach"; detachin "$W"; trap_run; rm -f "$SB/dockerdetach"; }; r
X13A="$(standin_left)"
if ! ran X13; then :; elif [ "$X13A" = alive ] || [ "$(leftover)" != 0 ]; then ok "X13 caught (the reader left running: $X13A; it wrote its folder after the sweep: $(leftover))"; else bad "X13 NOT caught (the reader not stopped)"; fi
ctclean
# F12: the private file kept although the log never names it
mkcopy X14 sh "        printf '\\n  N-SP6\\x27s private file (the application and uCRM client ids, %s line(s)): %s — mode 600. It is not the log: never send it or show it. Once the log is sent, open it on the server with:  less %s  (q closes it). Open only the lines that begin with a word the N-SP6 line under \"== for the owner ==\" asks to check (\"none live\" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under \"== for the owner ==\" at all (the reader did not finish), open nothing and keep the file until you are told: send the log. For each such line, open its client by the number after the word client (never the application\\x27s): with uCRM open in the browser, keep only https://, the server\\x27s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client\\x27s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading \"cancelled no date\", as one you cannot tell; and leave any you cannot tell. A service already Ended needs nothing, and on a Suspend only line neither does one that is not Active: count neither. Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then delete the file with:  rm %s\\n' \"\$N\" \"\$PRIV\" \"\$PRIV\" \"\$PRIV\"" "        :" \
  "  if [ -e \"\$PRIV\" ] && ! grep -qF -- \"N-SP6's private file (the application and uCRM client ids\" \"\$LOG\" 2>/dev/null; then rm -f -- \"\$PRIV\" 2>/dev/null; fi
" "" && run_wrap "$W"; r
if ! ran X14; then :; elif [ "$(ls "$SB/logs/"services-path-readings-*-ids.txt 2>/dev/null | wc -l)" != 0 ]; then ok "X14 caught (a private file kept that the log does not name)"; else bad "X14 NOT caught (a private file kept that the log does not name)"; fi
# F13: the after-sweep's backstop (a private folder removed whose file was not kept)
mkcopy X15 sh "               printf '== NOT CLEAN: the container held %s private folder(s) of ids whose file was not kept here: removed, unseen — send the log ==\\n' \"\${LEFT%% *}\"
               notclean" "               printf '== NOT CLEAN: the container held %s private folder(s) of ids whose file was not kept here: removed, unseen — send the log ==\\n' \"\${LEFT%% *}\"" && { : > "$SB/dockerlie-ask"; run_wrap "$W"; rm -f "$SB/dockerlie-ask"; }; r
caught X15 "$([ "$RC" = 0 ] && echo yes || echo no)" "the question answered no while the ids existed: deleted unseen, exit 0"
# F13: an answer that is neither yes nor no taken as no
mkcopy X16 sh "    *) printf '\\n== NOT CLEAN: whether N-SP6 wrote a private file could not be checked in the container: none was kept here — send the log ==\\n'
       notclean ;;" "    *) printf '\\n== NOT CLEAN: whether N-SP6 wrote a private file could not be checked in the container: none was kept here — send the log ==\\n'
       ;;" && { : > "$SB/dockerfail-ask"; instlib; run_wrap "$W" --after; uninstlib; rm -f "$SB/dockerfail-ask"; }; r
caught X16 "$([ "$RC" = 0 ] && echo yes || echo no)" "the question failing: exit 0"
# F14: docker exec's own exit codes passed through
mkcopy X17 sh "    *) printf '\\n== the reader did not finish: docker exec ended with exit %d (the container, its php or a signal stopped it) — its readings are not all made ==\\n' \"\$rc\"; rc=3 ;;" "    *) ;;" && { echo 1 > "$SB/dockerexit"; run_wrap "$W"; rm -f "$SB/dockerexit"; }; r
if ! ran X17; then :; elif [ "$RC" != 3 ] && [ "$(ny "== the reader did not finish")" = yes ]; then ok "X17 caught (docker exec's exit 1 passed through as the wrapper's refusal: exit $RC)"; else bad "X17 NOT caught (docker exec's exit code passed through)"; fi
# round 2 (F8, F9): a TERM to the wrapper alone, with no trap: it dies at once and its cleaning stops the readings
CA="$(cat <<'EOS'
trap 'GOT="${GOT:-INT}"' INT; trap 'GOT="${GOT:-HUP}"' HUP; trap 'GOT="${GOT:-TERM}"' TERM; trap 'GOT="${GOT:-QUIT}"' QUIT
EOS
)"
mkcopy X18 sh "$CA" "" && { termin "$W"; TRAPSIG=TERM TRAPWHO=main trap_run; }; r
if ! ran X18; then :; elif [ "$TRAPRC" != 0 ] || ! grep -qF "== done: stand-in ==" <<< "$TRAPLOG"; then ok "X18 caught (no deferred traps: a TERM to the wrapper cut the readings short, exit $TRAPRC)"; else bad "X18 NOT caught (no deferred traps)"; fi
lockwait; ctclean   # the copy's pipeline outlives its shell, holding the lock, for a moment
# F8: the cleaning not shielded from a second Ctrl-C
CA="$(cat <<'EOS'
  trap '' INT QUIT HUP TERM   # a second Ctrl-C, or the hang-up of a dropped session, must not cut the cleaning short
EOS
)"
: > "$SB/dockerslow-stop"; mkcopy X19 sh "$CA" "  :" && { trapin "$W"; TRAPAGAIN=1 trap_run; }; rm -f "$SB/dockerslow-stop"; r
if ! ran X19; then :; elif [ -n "$TRAPLOG" ] && ! grep -qF "this run's reader in the container: not running (it had ended, or had not started)" <<< "$TRAPLOG"; then ok "X19 caught (a second Ctrl-C cut the stop short: the reader not shown stopped)"; else bad "X19 NOT caught (the cleaning not shielded)"; fi
ctclean
# F10: nothing recorded after an interruption
CA="$(cat <<'EOS'
  if [ -n "$ABNORMAL" ]; then
EOS
)"
mkcopy X20 sh "$CA" "  if false; then" && { trapin "$W"; trap_run; }; r
if ! ran X20; then :; elif [ -n "$TRAPLOG" ] && ! grep -qF "== after a signal:" <<< "$TRAPLOG"; then ok "X20 caught (the cleaning after a signal not recorded)"; else bad "X20 NOT caught (the cleaning not recorded)"; fi
ctclean
# F10: the stop reporting what it signalled, never what is still running
CA="$(cat <<'EOS'
    echo "$s $a"' _ spr-stop-self </dev/null 2>/dev/null)" || r=""
EOS
)"
CB="$(cat <<'EOS'
    echo "$s 0"' _ spr-stop-self </dev/null 2>/dev/null)" || r=""
EOS
)"
: > "$SB/dockerdetach"; : > "$SB/dockerstop-as"; mkcopy X21 sh "$CA" "$CB" && { detachin "$W"; trap_run; }; rm -f "$SB/dockerdetach" "$SB/dockerstop-as"; r
X21A="$(standin_left)"
if ! ran X21; then :; elif [ "$X21A" = alive ] && ! grep -qF "this run's reader in the container: NO (1 process(es)" <<< "$TRAPLOG"; then ok "X21 caught (a reader still running reported stopped)"; else bad "X21 NOT caught (the stop's re-count: $X21A)"; fi
ctclean
# F11: the private file asked about as before (exists, nothing more): a link to the book is copied out
CA="$(cat <<'EOS'
  PFS="$(timeout -k 5 20 docker exec -u "$OWNER" "$CONTAINER" sh -c 'f="$1"; d="${f%/*}"
    if [ ! -e "$f" ] && [ ! -L "$f" ]; then echo no
    elif [ -f "$f" ] && [ ! -L "$f" ] && [ -d "$d" ] && [ ! -L "$d" ] && [ "$(stat -c "%u %a" "$d")" = "$2 700" ] && [ "$(stat -c %u "$f")" = "$2" ] && [ "$(( $(wc -c < "$f") ))" -le 1048576 ]; then echo yes
    else echo odd; fi' _ "$PF" "${OWNER%%:*}" </dev/null 2>/dev/null)" || PFS=""
EOS
)"
CB="$(cat <<'EOS'
  PFS="$(timeout -k 5 20 docker exec -u "$OWNER" "$CONTAINER" sh -c 'if [ -e "$1" ]; then echo yes; else echo no; fi' _ "$PF" </dev/null 2>/dev/null)" || PFS=""
EOS
)"
: > "$SB/plantlink"; mkcopy X22 sh "$CA" "$CB" && run_wrap "$W"; rm -f "$SB/plantlink"; r
if ! ran X22; then :; elif [ "$(ny "is not a regular file of the book's owner")" = yes ]; then ok "X22 caught (a link planted as the private file not refused$( [ -n "$PRIVF" ] && echo ': the book copied out beside the log'))"; else bad "X22 NOT caught (the private file's shape not checked)"; fi
rm -f "$SB/logs/"services-path-readings-*-ids.txt*; ctclean
# F11: no bound on the private file's size (the check removed, and cat for head -c)
CA="$(cat <<'EOS'
 && [ "$(( $(wc -c < "$f") ))" -le 1048576 ]; then echo yes
EOS
)"
CB="$(cat <<'EOS'
head -c 1048576 "$PF"
EOS
)"
mkcopy X23 sh "$CA" "; then echo yes" "$CB" 'cat "$PF"' && edit "$R" '    $body = implode("\n", $lines) . "\n";' '    $body = str_repeat("x\n", 600000);' && run_wrap "$W"; r
if ! ran X23; then :; elif [ -n "$PRIVF" ] && [ "$(ny "is not a regular file of the book's owner")" = yes ]; then ok "X23 caught (a private file of 1.2 MB copied out whole)"; else bad "X23 NOT caught (the private file's size not bounded)"; fi
rm -f "$SB/logs/"services-path-readings-*-ids.txt*
# F12: no lock; no check for another run's reader; that check failing open
mkcopy X24 sh "flock -n 9 || refuse" "true || refuse" && { lockhold; run_wrap "$W"; lockfree; }; r
caught X24 "$([ "$RC" != 1 ] && echo yes || echo no)" "a second run beside one under way, not refused"
CA="$(cat <<'EOS'
  "readers "[1-9]*) refuse "a reader of another run
EOS
)"
CB="$(cat <<'EOS'
  "readers "[1-9]*) : "a reader of another run
EOS
)"
mkcopy X25 sh "$CA" "$CB" && { shapehold; run_wrap "$W"; shapefree; }; r
caught X25 "$([ "$RC" != 1 ] && echo yes || echo no)" "a run beside another run's reader in the container, not refused"
CA="$(cat <<'EOS'
  *) refuse "whether a reader of another run is still running
EOS
)"
CB="$(cat <<'EOS'
  *) : "whether a reader of another run is still running
EOS
)"
: > "$SB/dockerfail-pre"; mkcopy X26 sh "$CA" "$CB" && run_wrap "$W"; rm -f "$SB/dockerfail-pre"; r
caught X26 "$([ "$RC" != 1 ] && echo yes || echo no)" "the check for another run's reader failing open"
# F12: the after-sweep's count past this run's own folders — each half of the rule
CA="$(cat <<'EOS'
      sp-book-:[2-9]" "*|sp-book-:[1-9][0-9]*" "*|sp-private-:[2-9]" "*|sp-private-:[1-9][0-9]*" "*)
EOS
)"
CB="$(cat <<'EOS'
      sp-private-:[2-9]" "*|sp-private-:[1-9][0-9]*" "*)
EOS
)"
CC="$(cat <<'EOS'
      sp-book-:[2-9]" "*|sp-book-:[1-9][0-9]*" "*)
EOS
)"
: > "$SB/plantextra"; mkcopy X27 sh "$CA" "$CB" && run_wrap "$W"; r
caught X27 "$(ny "held 2 folder(s) of one kind (copy of the book)")" "another run's copies of the book removed unseen"
mkcopy X28 sh "$CA" "$CC" && run_wrap "$W"; rm -f "$SB/plantextra"; r
caught X28 "$(ny "held 2 folder(s) of one kind (private folder of ids)")" "another run's private folder of ids removed unseen"
# F13: an interrupted run passing its signal's exit code through
CA="$(cat <<'EOS'
if [ -n "$WRITER" ] || { [ "$rc" -ge 128 ] && [ "$rc" != 255 ]; }; then
EOS
)"
mkcopy X29 sh "$CA" "if false; then" && { trapin "$W"; trap_run; }; r
if ! ran X29; then :; elif [ "$TRAPRC" != 3 ]; then ok "X29 caught (an interrupted run exits $TRAPRC, an undocumented code)"; else bad "X29 NOT caught (the interrupted run's exit)"; fi
ctclean
# F8: the stop's container call unbounded: a hanging call holds the cleaning for as long as it hangs
CA="$(cat <<'EOS'
  r="$(timeout -k 5 20 docker exec -u "$OWNER" -e "SPR_TOKEN=$TOKEN"
EOS
)"
CB="$(cat <<'EOS'
  r="$(docker exec -u "$OWNER" -e "SPR_TOKEN=$TOKEN"
EOS
)"
: > "$SB/dockerhang-stop"; mkcopy X30 sh "$CA" "$CB" && { trapin "$W"; T0="$(date +%s)"; trap_run; T1="$(date +%s)"; }; rm -f "$SB/dockerhang-stop"; r
if ! ran X30; then :; elif [ $((T1 - T0)) -ge 28 ]; then ok "X30 caught (the hanging call held the cleaning $((T1 - T0)) s)"; else bad "X30 NOT caught (the stop's call bounded without timeout: $((T1 - T0)) s)"; fi
ctclean
# round 3 (F7): the check of the container's own tools failing open
mkcopy X31 sh '[ "$TOOLS" = "tools ok" ] || refuse' '[ "$TOOLS" = "tools ok" ] || :' && { : > "$SB/dockerfail-probe"; run_wrap "$W"; rm -f "$SB/dockerfail-probe"; }; r
caught X31 "$([ "$RC" != 1 ] && echo yes || echo no)" "the container's tools not known to answer: the run goes on"
# round 3 (F6): the check for another run's reader without its control, blind, beside such a reader
CA="$(cat <<'EOS'
  tr "\000" "\n" < "/proc/$me/cmdline" 2>/dev/null | { while IFS= read -r l; do [ "$l" = "$1" ] && exit 0; done; exit 1; } || { echo "readers ?"; exit 0; }
EOS
)"
mkcopy X32 sh "$CA" "" && { : > "$SB/dockerbrokentr-pre"; shapehold; run_wrap "$W"; shapefree; rm -f "$SB/dockerbrokentr-pre"; }; r
caught X32 "$([ "$RC" != 1 ] && echo yes || echo no)" "a blind check for another run's reader read as readers 0, beside such a reader"
# round 3 (F6): the stop without its control, blind, after a Ctrl-C with the reader detached
CA="$(cat <<'EOS'
    holds "/proc/$me" "$1" || { echo nocheck; exit 0; }
EOS
)"
: > "$SB/dockerdetach"; : > "$SB/dockerbrokentr-stop"; mkcopy X33 sh "$CA" "" && { detachin "$W"; trap_run; }; rm -f "$SB/dockerdetach" "$SB/dockerbrokentr-stop"; r
X33A="$(standin_left)"
if ! ran X33; then :; elif [ "$X33A" = alive ] && grep -qE "this run's reader in the container: (not running \(it had ended, or had not started\)|stopped now)" <<< "$TRAPLOG"; then ok "X33 caught (a stop that could see no process reported the reader stopped while it ran)"; else bad "X33 NOT caught (the stop's own control: the reader $X33A)"; fi
ctclean
# round 4 (the mutation sweep): the reviewer's own weakened copies of the wrapper, each against its scenario
# X34 = W68: S109 (plantfl)
: > "$SB/plantfl"; mkcopy X34 sh '    elif [ -f "$f" ] && [ ! -L "$f" ] && [ -d "$d" ] && [ ! -L "$d" ] && [ "$(stat -c "%u %a" "$d")" = "$2 700" ] && [ "$(stat -c %u "$f")" = "$2" ] && [ "$(( $(wc -c < "$f") ))" -le 1048576 ]; then echo yes' '    elif [ -f "$f" ] && [ -d "$d" ] && [ ! -L "$d" ] && [ "$(stat -c "%u %a" "$d")" = "$2 700" ] && [ "$(stat -c %u "$f")" = "$2" ] && [ "$(( $(wc -c < "$f") ))" -le 1048576 ]; then echo yes' && run_wrap "$W"; rm -f "${SB:?}/plantfl"; r
judged X34 "$({ [ -z "$PRIVF" ] && grep -qF "$PFSL" <<< "$OUT"; } && echo no || echo yes)" "a private file failing one condition (plantfl) copied out"
rm -f "${SB:?}"/logs/services-path-readings-*-ids.txt*; ctclean
# X35 = W70: S109 (plantdm)
: > "$SB/plantdm"; mkcopy X35 sh '    elif [ -f "$f" ] && [ ! -L "$f" ] && [ -d "$d" ] && [ ! -L "$d" ] && [ "$(stat -c "%u %a" "$d")" = "$2 700" ] && [ "$(stat -c %u "$f")" = "$2" ] && [ "$(( $(wc -c < "$f") ))" -le 1048576 ]; then echo yes' '    elif [ -f "$f" ] && [ ! -L "$f" ] && [ -d "$d" ] && [ ! -L "$d" ] && [ "$(stat -c %u "$f")" = "$2" ] && [ "$(( $(wc -c < "$f") ))" -le 1048576 ]; then echo yes' && run_wrap "$W"; rm -f "${SB:?}/plantdm"; r
judged X35 "$({ [ -z "$PRIVF" ] && grep -qF "$PFSL" <<< "$OUT"; } && echo no || echo yes)" "a private file failing one condition (plantdm) copied out"
rm -f "${SB:?}"/logs/services-path-readings-*-ids.txt*; ctclean
# X36 = W71: S109 (plantfo)
: > "$SB/plantfo"; mkcopy X36 sh '    elif [ -f "$f" ] && [ ! -L "$f" ] && [ -d "$d" ] && [ ! -L "$d" ] && [ "$(stat -c "%u %a" "$d")" = "$2 700" ] && [ "$(stat -c %u "$f")" = "$2" ] && [ "$(( $(wc -c < "$f") ))" -le 1048576 ]; then echo yes' '    elif [ -f "$f" ] && [ ! -L "$f" ] && [ -d "$d" ] && [ ! -L "$d" ] && [ "$(stat -c "%u %a" "$d")" = "$2 700" ] && [ "$(( $(wc -c < "$f") ))" -le 1048576 ]; then echo yes' && run_wrap "$W"; rm -f "${SB:?}/plantfo"; r
judged X36 "$({ [ -z "$PRIVF" ] && grep -qF "$PFSL" <<< "$OUT"; } && echo no || echo yes)" "a private file failing one condition (plantfo) copied out"
rm -f "${SB:?}"/logs/services-path-readings-*-ids.txt*; ctclean
# X37 = W34: S110
mkcopy X37 sh '( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"' '( umask 077; : > "$LOG" ) ; true || refuse "the log file $LOG could not be made"' && { rm -f "${SB:?}/logs/"services-path-readings-*; for i in $(seq 0 20); do mkdir -p "$SB/logs/services-path-readings-$(date -u -d "@$(( $(date +%s) + i ))" +%Y%m%dT%H%M%SZ).log"; done; run_wrap "$W" 2>/dev/null; find "$SB/logs" -mindepth 1 -maxdepth 1 -type d -name 'services-path-readings-*.log' -exec rm -rf {} +; }; r
judged X37 "$(ny "REFUSED — the log file $SB/logs/services-path-readings-")" "the log file not made: the run goes on"
ctclean
# X38 = W79: S111
: > "$SB/dockertrunc-head"; mkcopy X38 sh '         && [[ "$NB" =~ ^[0-9]+\ [0-9]+$ ]] && N="${NB%% *}" && [ "$NB" = "$(( $(wc -l < "$PRIV.part") )) $(( $(wc -c < "$PRIV.part") ))" ] && mv -f -- "$PRIV.part" "$PRIV"; then' '         && [[ "$NB" =~ ^[0-9]+\ [0-9]+$ ]] && N="${NB%% *}" && mv -f -- "$PRIV.part" "$PRIV"; then' && run_wrap "$W"; rm -f "${SB:?}/dockertrunc-head"; r
judged X38 "$({ [ -z "$PRIVF" ] && grep -qF "== NOT CLEAN: N-SP6's private file could not be copied out of the container: none was kept here — send the log ==" <<< "$OUT"; } && echo no || echo yes)" "a copy cut short kept"
rm -f "${SB:?}"/logs/services-path-readings-*-ids.txt*; ctclean
# X39 = W80: S111
mkcopy X39 sh '      if ( umask 077; timeout -k 5 60 docker exec -u "$OWNER" "$CONTAINER" head -c 1048576 "$PF" </dev/null > "$PRIV.part" 2>/dev/null ) && chmod 600 "$PRIV.part" \' '      if ( umask 077; timeout -k 5 60 docker exec -u "$OWNER" "$CONTAINER" cat "$PF" </dev/null > "$PRIV.part" 2>/dev/null ) && chmod 600 "$PRIV.part" \' && run_wrap "$W"; r
judged X39 "$([ "$(grep -cE '^exec -u 1000:1000 ucrm head -c 1048576 ' "$SB/docker.log")" = 1 ] && echo no || echo yes)" "the private file copied whole, not at most 1 MiB"
ctclean
# X40 = W06: S112
mkcopy X40 sh 'case "$CTMP" in /*) ;; *) refuse "DNB_SP_TMP must be an absolute path" ;; esac' 'case "$CTMP" in /*) ;; *) : ;; esac' && TMPD=rel run_wrap "$W"; r
judged X40 "$(ny "REFUSED — DNB_SP_TMP must be an absolute path")" "a relative DNB_SP_TMP taken"
ctclean
# X41 = W07: S112
mkcopy X41 sh '[ -f "$READER" ] || refuse "scripts/services-path-readings.php is missing beside this script"' 'true || refuse "scripts/services-path-readings.php is missing beside this script"' && { rm -f "${W%/*}/services-path-readings.php"; run_wrap "$W"; }; r
judged X41 "$(ny "REFUSED — scripts/services-path-readings.php is missing beside this script")" "the wrapper run alone"
ctclean
# X42 = W16: S112
setmeta "\$u['pluginDataDir'] = '$D';"; mv "$D/plugin.sqlite3" "$SB/book.keep"; mkcopy X42 sh 'docker exec "$CONTAINER" test -f "$PDD/plugin.sqlite3" </dev/null 2>/dev/null || refuse "no book at the data directory"' 'true || refuse "no book at the data directory"' && run_wrap "$W"; mv "$SB/book.keep" "$D/plugin.sqlite3"; build; r
judged X42 "$(ny "REFUSED — no book at the data directory")" "no book: the run goes on"
ctclean
# X43 = W17: S112
: > "$SB/dockerstat-odd"; mkcopy X43 sh 'case "$OWNER" in '\'''\''|*[!0-9:]*) refuse "the book'\''s owner could not be read" ;; 0:*) refuse "the book is root'\''s — this script never runs the reader as root" ;; esac' 'case "$OWNER" in '\'''\''|*[!0-9:]*) : ;; 0:*) refuse "the book is root'\''s — this script never runs the reader as root" ;; esac' && run_wrap "$W"; rm -f "${SB:?}/dockerstat-odd"; r
judged X43 "$(ny "REFUSED — the book's owner could not be read")" "an owner of unknown:unknown taken"
ctclean
# X44 = W26: S112
mv "$SB/logs" "$SB/logs.keep"; : > "$SB/logs"; mkcopy X44 sh 'mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"' 'mkdir -p "$LOG_DIR" ; true || refuse "the log folder $LOG_DIR could not be made"' && run_wrap "$W" 2>/dev/null; rm -f "${SB:?}/logs"; mv "$SB/logs.keep" "$SB/logs"; r
judged X44 "$(ny "REFUSED — the log folder $SB/logs could not be made")" "the log folder not made: the run goes on"
ctclean
# X45 = W28: S112
rm -f "${SB:?}/logs/.services-path-readings.lock"; mkdir "$SB/logs/.services-path-readings.lock"; mkcopy X45 sh 'exec 9>>"$LOG_DIR/.services-path-readings.lock" || refuse "the lock file in $LOG_DIR could not be opened"' 'exec 9>>"$LOG_DIR/.services-path-readings.lock" || true "the lock file in $LOG_DIR could not be opened"' && run_wrap "$W"; rmdir "$SB/logs/.services-path-readings.lock"; r
judged X45 "$(ny "REFUSED — the lock file in $SB/logs could not be opened")" "the lock file not opened: the run goes on"
ctclean
# X46 = W09: S113 (timeout)
mkcopy X46 sh 'command -v timeout >/dev/null 2>&1 || refuse "timeout is not available here (every call that cleans up is bounded by it)"' 'true || refuse "timeout is not available here (every call that cleans up is bounded by it)"' && PWO=timeout run_wrap "$W"; r
judged X46 "$(ny "REFUSED — timeout is not available here")" "no timeout: the run goes on"
ctclean
# X47 = W10: S113 (flock)
mkcopy X47 sh 'command -v flock >/dev/null 2>&1 || refuse "flock is not available here (it keeps a second run from starting beside this one)"' 'true || refuse "flock is not available here (it keeps a second run from starting beside this one)"' && PWO=flock run_wrap "$W"; r
judged X47 "$(ny "REFUSED — flock is not available here")" "no flock: the run goes on"
ctclean
# X48 = W25: S113 (od)
mkcopy X48 sh '[[ "$TOKEN" =~ ^[0-9a-f]{12}$ ]] || refuse "no token could be made for this run"' 'true || refuse "no token could be made for this run"' && PWO=od run_wrap "$W"; r
judged X48 "$(ny "REFUSED — no token could be made for this run")" "no od: the run goes on"
ctclean
# X49 = W21: S114 (head)
echo head > "$SB/dockerbroken-probe"; mkcopy X49 sh '  [ "$(( $(printf "a\000b\000" | tr "\000" "\n" | wc -l) ))" -eq 2 ] && [ "$(( $(head -c 2 "$f" | wc -c) ))" -eq 2 ] \' '  [ "$(( $(printf "a\000b\000" | tr "\000" "\n" | wc -l) ))" -eq 2 ] && true \' && run_wrap "$W"; rm -f "${SB:?}/dockerbroken-probe"; r
judged X49 "$(ny "$TOOLSL")" "a broken head taken"
ctclean
# X50 = W22: S114 (stat)
echo stat > "$SB/dockerbroken-probe"; mkcopy X50 sh '    && case "$(stat -c "%u %a" "/proc/$$")" in "$1 "[0-7][0-7][0-7]) true ;; *) false ;; esac \' '    && true \' && run_wrap "$W"; rm -f "${SB:?}/dockerbroken-probe"; r
judged X50 "$(ny "$TOOLSL")" "a broken stat taken"
ctclean
# X51 = W23: S114 (sed)
echo sed > "$SB/dockerbroken-probe"; mkcopy X51 sh '    && case "$(sed -n "s/.*) \(.\).*/\1/p" "/proc/$$/stat")" in [A-Za-z]) true ;; *) false ;; esac \' '    && true \' && run_wrap "$W"; rm -f "${SB:?}/dockerbroken-probe"; r
judged X51 "$(ny "$TOOLSL")" "a broken sed taken"
ctclean
# X52 = W24: S114 (kill)
echo kill > "$SB/dockerbroken-probe"; mkcopy X52 sh '    && kill -0 "$$" && echo "tools ok"'\'' _ "${OWNER%%:*}" </dev/null 2>/dev/null)" || TOOLS=""' '    && echo "tools ok"'\'' _ "${OWNER%%:*}" </dev/null 2>/dev/null)" || TOOLS=""' && run_wrap "$W"; rm -f "${SB:?}/dockerbroken-probe"; r
judged X52 "$(ny "$TOOLSL")" "a broken kill taken"
ctclean
# X53 = W41: S115 (TERM ignored)
: > "$SB/dockerdetach"; mkcopy X53 sh '    for n in $hit; do kill -KILL "$n" 2>/dev/null; done; [ -n "$hit" ] && sleep 1' '    :; [ -n "$hit" ] && sleep 1' && { termignin "$W"; trap_run; }; rm -f "${SB:?}/dockerdetach"; r
X53A="$(standin_left)"
if ! ran X53; then :; elif [ "$X53A" = alive ] || ! grep -qF "this run's reader in the container: stopped now" <<< "$TRAPLOG"; then ok "X53 caught (a reader ignoring TERM, never killed: $X53A)"; else bad "X53 NOT caught (a reader ignoring TERM: $X53A)"; fi
ctclean
# X54 = W46: S115 (not asked)
: > "$SB/dockerfail-sh"; mkcopy X54 sh 'leftword() { case "$1" in '\''?'\''|'\'''\'') echo '\''NOT KNOWN (the container could not be asked)'\'' ;; "0 0") echo '\''none there'\'' ;; *" 0") echo "${1%% *} removed" ;; *) echo "${1%% *} removed, ${1##* } could NOT be removed" ;; esac; }' 'leftword() { case "$1" in '\''?'\''|'\'''\'') echo '\''none there'\'' ;; "0 0") echo '\''none there'\'' ;; *" 0") echo "${1%% *} removed" ;; *) echo "${1%% *} removed, ${1##* } could NOT be removed" ;; esac; }' && { termin "$W"; TRAPSIG=TERM TRAPWHO=main trap_run; }; rm -f "${SB:?}/dockerfail-sh"; r
tjudge X54 "private folder of ids in its /tmp: NOT KNOWN (the container could not be asked) ==" "a container not asked read as none there"
ctclean
# X55 = W47: S115 (a folder left)
: > "$SB/plantlink"; mkcopy X55 sh 'leftword() { case "$1" in '\''?'\''|'\'''\'') echo '\''NOT KNOWN (the container could not be asked)'\'' ;; "0 0") echo '\''none there'\'' ;; *" 0") echo "${1%% *} removed" ;; *) echo "${1%% *} removed, ${1##* } could NOT be removed" ;; esac; }' 'leftword() { case "$1" in '\''?'\''|'\'''\'') echo '\''NOT KNOWN (the container could not be asked)'\'' ;; "0 0") echo '\''none there'\'' ;; *" 0") echo "${1%% *} removed" ;; *) echo "${1%% *} removed" ;; esac; }' && { termin "$W"; TRAPSIG=TERM TRAPWHO=main trap_run; }; rm -f "${SB:?}/plantlink"; r
tjudge X55 "private folder of ids in its /tmp: 0 removed, 1 could NOT be removed ==" "a folder not removed, unsaid"
ctclean
# X56 = W67: S116
: > "$SB/dockerfail-ask"; mkcopy X56 sh '"$IN_CONTAINER" "$PDD" "$DAYS" "$AFTER" "$TOKEN" < "$READER"' '"$IN_CONTAINER" "$PDD" "31" "$AFTER" "$TOKEN" < "$READER"' '  notclean() { case "$rc" in 2|255) ;; *) rc=3 ;; esac; }' '  notclean() { rc=3; }' && run_wrap "$W"; rm -f "${SB:?}/dockerfail-ask"; r
judged X56 "$([ "$RC" != 2 ] && echo yes || echo no)" "the reader's exit 2 replaced by 3"
ctclean
# X57 = round 5 (O18): S86 — a signal taken when the readings had ended leaves no line after a signal
mkcopy X57 sh '  ABNORMAL="a $GOT reached this script"' '  :' && { termin "$W"; TRAPSIG=TERM TRAPWHO=main trap_run; }; r
tjudge X57 "== after a signal: this run's reader in the container:" "a signal taken when the readings had ended: the cleaning not recorded"
ctclean
# ── round 6: the wrapper's Part U line (root docs/83 §7.1 Exit, §7.3) — each copy run where only its change shows ──
# X58: the pipeline's NOT held dropped — S73's --after run (exit 3 by a NOT CLEAN, after a held)
: > "$SB/dockerfail-ask"; mkcopy X58 sh 'if [ "$AFTER" = 1 ] && [ "$rc" != 0 ]; then' 'if false; then' && { instlib; run_wrap "$W" --after; uninstlib; }; rm -f "${SB:?}/dockerfail-ask"; r
caught X58 "$(ny "$PUX3")" "--after, exit 3: the wrapper's NOT held not said (S73)"
ctclean
# X59: the pipeline's NOT held without --after — S73's first run (exit 3, before deployment)
: > "$SB/dockerfail-ask"; mkcopy X59 sh 'if [ "$AFTER" = 1 ] && [ "$rc" != 0 ]; then' 'if [ "$rc" != 0 ]; then' && run_wrap "$W"; rm -f "${SB:?}/dockerfail-ask"; r
caught X59 "$(yn "$PUX3")" "the wrapper's NOT held in a run without --after (S73)"
ctclean
# X60: the pipeline's NOT held on exit 0 — S6 (--after, exit 0)
mkcopy X60 sh 'if [ "$AFTER" = 1 ] && [ "$rc" != 0 ]; then' 'if [ "$AFTER" = 1 ]; then' && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught X60 "$(yn "== Part U, this script's part: NOT held — this run ends with exit 0")" "the wrapper's NOT held on exit 0 (S6)"
ctclean
# X61: the interrupted variant dropped from the log and the terminal — S136
mkcopy X61 sh '  if [ -n "$PUW" ]; then printf '\''%s\n'\'' "$PUI" | mask >> "$LOG" 2>/dev/null; fi' '  :' '  if [ -n "$PUW" ]; then printf '\''%s\n'\'' "$PUI" 2>/dev/null; fi' '  :' && { instlib; trapin "$W"; TRAPARGS=--after trap_run; uninstlib; }; r
tjudge X61 "$PUXI" "--after, interrupted: no NOT held in the log (S136)"
ctclean
# X62: the interrupted variant dropped from the terminal alone — S136
mkcopy X62 sh '  if [ -n "$PUW" ]; then printf '\''%s\n'\'' "$PUI" 2>/dev/null; fi' '  :' && { instlib; trapin "$W"; TRAPARGS=--after trap_run; uninstlib; }; r
if ! ran X62; then :; elif grep -qF -- "$PUXI" <<< "$TRAPOUT"; then bad "X62 NOT caught (--after, interrupted: NOT held on the terminal)"; else ok "X62 caught (--after, interrupted: no NOT held on the terminal; the log alone says it)"; fi
ctclean
# ── round 7: the NOT held after the sweeps, its exit condition, the not-kept line, the private file's line, the skip ──
# X63: the pipeline's NOT held moved above the after-sweep — S138 (exit 3 from the sweep alone)
X63B="$(sed -n '/^  if \[ "\$AFTER" = 1 \] && \[ "\$rc" != 0 \]; then$/,/^  fi$/p' "$WRAP")"
mkdir -m 755 "$SB/ctmp/sp-private-root00000001"; : > "$SB/ctmp/sp-private-root00000001/ids.txt"
mkcopy X63 sh "$X63B
" "" "  for kind in sp-book- sp-private-; do
    LEFT=\"\$(sweep \"\$kind\")\"
    what=" "$X63B
  for kind in sp-book- sp-private-; do
    LEFT=\"\$(sweep \"\$kind\")\"
    what=" && { instlib; run_wrap "$W" --after; uninstlib; }; rm -rf "${SB:?}/ctmp/sp-private-root00000001"; r
caught X63 "$([ "$(tail -n 4 <<< "$LOGT")" != "$(printf '%s\n%s\n\n%s' "$S138NC" "$PUX3" "== exit 3 ==")" ] && echo yes || echo no)" "--after: the wrapper's NOT held before the after-sweep, so a sweep's exit 3 stands under a held (S138)"
ctclean
# X64: the pipeline's NOT held only on exit 3 — S8 (--after, exit 255)
mkcopy X64 sh 'if [ "$AFTER" = 1 ] && [ "$rc" != 0 ]; then' 'if [ "$AFTER" = 1 ] && [ "$rc" = 3 ]; then' && edit "$R" "final class SprServices
{" "final class UcrmClientServices
{" && ALL=1 edit "$R" "SprServices::" "UcrmClientServices::" && { instlib; run_wrap "$W" --after; uninstlib; }; r
judged X64 "$(ny "$PUX255")" "--after, exit 255: the wrapper's NOT held only on exit 3 (S8)"
ctclean
# X65: the not-kept line dropped — S47 (the copy failing)
: > "$SB/dockerfail-cat"; mkcopy X65 sh 'if [ "$AFTER" != 1 ] && [ -n "$NK" ]; then' 'if false; then' && run_wrap "$W"; rm -f "${SB:?}/dockerfail-cat"; r
caught X65 "$(ny "$N6NK")" "the ids not kept here, unsaid: the owner block's \"from the private file\" left standing (S47)"
ctclean
# X66: the not-kept line with --after — S73's --after run (the question not answered)
: > "$SB/dockerfail-ask"; mkcopy X66 sh 'if [ "$AFTER" != 1 ] && [ -n "$NK" ]; then' 'if [ -n "$NK" ]; then' && { instlib; run_wrap "$W" --after; uninstlib; }; rm -f "${SB:?}/dockerfail-ask"; r
caught X66 "$(yn "$N6NK")" "the not-kept line with --after, which writes no private file (S73)"
ctclean
# X67: the not-kept line when the file was kept — S1
mkcopy X67 sh 'if [ "$AFTER" != 1 ] && [ -n "$NK" ]; then' 'if [ "$AFTER" != 1 ]; then' && run_wrap "$W"; r
caught X67 "$(yn "$N6NK")" "the not-kept line although the file was kept (S1)"
# X68: the private file's line without its rm command — S1
mkcopy X68 sh " Then delete the file with:  rm %s\\n' \"\$N\" \"\$PRIV\" \"\$PRIV\" \"\$PRIV\"" "\\n' \"\$N\" \"\$PRIV\" \"\$PRIV\"" && run_wrap "$W"; r
caught X68 "$([ -n "$PRIVF" ] && [ "$(ny "$(pfl 6 "$PRIVF")")" = yes ] && echo yes || echo no)" "the private file's line without how to delete it (S1)"
# X69: the interrupted NOT held's skip inverted, so never said — S136
mkcopy X69 sh "&& ! grep -qF -- \"== Part U, this script's part: NOT held\" \"\$LOG\" 2>/dev/null && PUW=1" "&& grep -qF -- \"== Part U, this script's part: NOT held\" \"\$LOG\" 2>/dev/null && PUW=1" && { instlib; trapin "$W"; TRAPARGS=--after trap_run; uninstlib; }; r
tjudge X69 "$PUXI" "--after, interrupted: the skip inverted, the NOT held never said (S136)"
ctclean
# X70: the not-kept line not set where the after-sweep removes, unseen, a private folder this run kept no file from —
# S73's second run (answered no while the file exists: the after-sweep alone can say it)
CA="$(cat <<'EOS'
               NK=1
               printf '== NOT CLEAN: the container held %s private folder(s)
EOS
)"
CB="$(cat <<'EOS'
               printf '== NOT CLEAN: the container held %s private folder(s)
EOS
)"
: > "$SB/dockerlie-ask"; mkcopy X70 sh "$CA" "$CB" && run_wrap "$W"; rm -f "${SB:?}/dockerlie-ask"; r
caught X70 "$(ny "$N6NK")" "ids removed unseen by the after-sweep: the not-kept line unsaid (S73)"
# ── round 8: the NOT held's words, the log's writing, the cleaning's words, the NOTEs, the not-kept line, uCRM's page ──
# X71: the pipeline's NOT held back to round 7's words — S138 (exit 3 from the after-sweep alone)
mkdir -m 755 "$SB/ctmp/sp-private-root00000001"; : > "$SB/ctmp/sp-private-root00000001/ids.txt"
mkcopy X71 sh "printf '== Part U, this script\\x27s part: NOT held — this run ends with exit %d (the lines above say why), and root docs/83 §7.3 needs exit 0: Part U stays off, whatever the block above says — send the log, and run this with --after again only when told ==\\n' \"\$rc\"" "printf '== Part U, this script\\x27s part: NOT held — this run ends with exit %d, and root docs/83 §7.3 needs exit 0 ==\\n' \"\$rc\"" && { instlib; run_wrap "$W" --after; uninstlib; }; rm -rf "${SB:?}/ctmp/sp-private-root00000001"; r
caught X71 "$(ny "$PUX3")" "--after, exit 3: the NOT held back to round 7's words, Part U staying off unsaid (S138)"
ctclean
# X72: the incomplete log's NOT held back to "the readings were interrupted" — S136
mkcopy X72 sh "  PUI=\"== Part U, this script's part: NOT held — the log may be incomplete, and root docs/83 §7.3 needs exit 0: Part U stays off, whatever the block above says — send the log, and run this with --after again only when told ==\"" "  PUI=\"== Part U, this script's part: NOT held — the readings were interrupted, and root docs/83 §7.3 needs exit 0 ==\"" && { instlib; trapin "$W"; TRAPARGS=--after trap_run; uninstlib; }; r
tjudge X72 "$PUXI" "--after, interrupted: the NOT held back to round 7's words (S136)"
ctclean
# X73: the exit taken from PIPESTATUS[0] alone, the log's writer never looked at — S144
mkcopy X73 sh 'ps=("${PIPESTATUS[@]}"); rc="${ps[0]}"' 'rc="${PIPESTATUS[0]}"; ps=("$rc")' && { instlib; TRAPPRE="$SB/slowtee" TRAPMARKS="== exit 0 ==" TRAPMARKX=1 TRAPWAIT=900 TRAPDELAY=1 TRAPARGS=--after trap_run; uninstlib; }; r
judged X73 "$(! grep -qF -- "$WCLINT" <<< "$TRAPLOG" && grep -qxF -- "== exit 0 ==" <<< "$TRAPLOG" && grep -qF -- "  NOTE: a signal (INT)" <<< "$TRAPLOG" && [ "$TRAPRC" = 0 ] && echo yes || echo no)" "--after, tee ended by the Ctrl-C after == exit 0 ==: the log's writing's error unseen — the log read as whole, its NOTE said, exit 0 (S144)"
ctclean
# X74: the writer's line not written to the log — S143
mkcopy X74 sh "    printf '\\n== interrupted: the log\\x27s writing ended with an error (exit %s%s) — the log above may be incomplete; the last line says what was cleaned up — send the log ==\\n' \"\$WRITER\" \"\${GOT:+, \$GOT}\" | mask >> \"\$LOG\" 2>/dev/null" "    :" && RWPRE="$SB/failtee" run_wrap "$W"; r
caught X74 "$(grep -qF -- "$WCL1" <<< "$LOGT" && echo no || echo yes)" "the log's writing's error: unsaid in the log (S143)"
# X75: the stop's words back to "yes" — S86 (a TERM taken once the readings had ended)
mkcopy X75 sh "\"0 0\") echo 'not running (it had ended, or had not started)' ;; *\" 0\") echo 'stopped now' ;;" "*\" 0\") echo yes ;;" && { termin "$W"; TRAPSIG=TERM TRAPWHO=main trap_run; }; r
judged X75 "$(! grep -qF -- "this run's reader in the container: not running (it had ended, or had not started)" <<< "$TRAPLOG" && grep -qF -- "this run's reader in the container: yes · " <<< "$TRAPLOG" && echo yes || echo no)" "the stop's word back to \"yes\", a reader that had ended reported stopped (S86)"
ctclean
# X76: the cleaning's line always "after a signal" — S143 (no signal)
mkcopy X76 sh "\"\$([ -n \"\$WRITER\" ] && [ -z \"\$GOT\" ] && echo \"the log's writing ended with an error\" || echo 'a signal')\"" "'a signal'" && RWPRE="$SB/failtee" run_wrap "$W"; r
caught X76 "$(! grep -qF -- "== after the log's writing ended with an error: " <<< "$LOGT" && grep -qF -- "== after a signal: " <<< "$LOGT" && echo yes || echo no)" "the cleaning's line after a signal that never came (S143)"
# X77: the NOTE back to round 7's words — S86
mkcopy X77 sh "'\\n  NOTE: a signal (%s) reached this script while the readings ran: it was taken once they had ended, so the log above is whole and its == exit N == line stands\\n'" "'\\n  NOTE: a %s reached this script while the readings ran: it was taken when they had ended\\n'" && { termin "$W"; TRAPSIG=TERM TRAPWHO=main trap_run; }; r
judged X77 "$(! grep -qF -- "$NOTETERM" <<< "$TRAPLOG" && grep -qF -- "  NOTE: a TERM reached this script while the readings ran: it was taken when they had ended" <<< "$TRAPLOG" && echo yes || echo no)" "the NOTE back to round 7's words: the log's == exit N == not said to stand (S86)"
ctclean
# X78: the book's NOTE for two copies too — S94
mkcopy X78 sh "[ \"\$LEFT\" = \"1 0\" ] && printf '  NOTE: this run" "printf '  NOTE: this run" && { : > "$SB/plantextra"; run_wrap "$W"; rm -f "${SB:?}/plantextra"; }; r
caught X78 "$(yn "$BOOKNOTE")" "two copies of the book: a NOTE calling them this run's (S94)"
ctclean
# X79: the book's NOTE dropped — S142 (the reader leaving its copy)
mkcopy X79 sh "               [ \"\$LEFT\" = \"1 0\" ] && printf '  NOTE: this run\\x27s reader left its copy of the book in the container\\x27s /tmp: removed now\\n'" "               :" && edit "$R" "    if (\$copyDir !== null && is_dir(\$copyDir)) { foreach (glob(\$copyDir . '/*') ?: [] as \$f) @unlink(\$f); @rmdir(\$copyDir); }" "" && run_wrap "$W"; r
caught X79 "$(ny "$BOOKNOTE")" "the reader leaving its copy of the book: unsaid (S142)"
# X80: the not-kept line not set when the question was answered odd — S146
build apps-none; : > "$SB/dockerodd-ask"; mkcopy X80 sh '  case "$PFS" in no) ;; yes) [ "$KEPT" = 1 ] || NK=1 ;; *) NK=1 ;; esac' '  case "$PFS" in no|odd) ;; yes) [ "$KEPT" = 1 ] || NK=1 ;; *) NK=1 ;; esac' && run_wrap "$W"; rm -f "${SB:?}/dockerodd-ask"; build; r
caught X80 "$(ny "$N6NK")" "answered odd, nothing kept: the not-kept line unsaid (S146)"
# X81: the not-kept line not set when the question was not answered — S146
build apps-none; : > "$SB/dockerfail-ask"; mkcopy X81 sh '  case "$PFS" in no) ;; yes) [ "$KEPT" = 1 ] || NK=1 ;; *) NK=1 ;; esac' "  case \"\$PFS\" in no|'') ;; yes) [ \"\$KEPT\" = 1 ] || NK=1 ;; *) NK=1 ;; esac" && run_wrap "$W"; rm -f "${SB:?}/dockerfail-ask"; build; r
caught X81 "$(ny "$N6NK")" "the question not answered, nothing kept: the not-kept line unsaid (S146)"
# X82: the private file's line without uCRM's client page — S1
mkcopy X82 sh " For each such line, open its client by the number after the word client (never the application\\x27s): with uCRM open in the browser, keep only https://, the server\\x27s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it." "" && run_wrap "$W"; r
caught X82 "$([ -n "$PRIVF" ] && [ "$(ny "$(pfl 6 "$PRIVF")")" = yes ] && echo yes || echo no)" "the private file's line without how to open a client in uCRM (S1)"
# X83: the incomplete log's skip broadened to any Part U line of this script's — S145 (the reader's held line in the log)
mkcopy X83 sh "&& ! grep -qF -- \"== Part U, this script's part: NOT held\" \"\$LOG\" 2>/dev/null && PUW=1" "&& ! grep -qF -- \"Part U, this script's part\" \"\$LOG\" 2>/dev/null && PUW=1" && { instlib; trapin "$W" "${PARTUP}${PARTUH}"; TRAPARGS=--after trap_run; uninstlib; }; r
judged X83 "$(grep -qxF -- "$INTL" <<< "$TRAPLOG" && ! grep -qF -- "$PUXI" <<< "$TRAPLOG" && echo yes || echo no)" "--after, interrupted after the reader's held line: the skip taking it for a NOT held (S145)"
ctclean
# ── round 9: the log's writing at mask and at exit 255, the not-kept line's two sources, the words the owner acts on ──
# X84: the log's writing judged by tee alone, mask's exit never looked at — S148
mkcopy X84 sh '  if [ "${ps[1]:-0}" != 0 ]; then WRITER="${ps[1]}"; elif [ "${ps[2]:-0}" != 0 ]; then WRITER="${ps[2]}"; fi' '  if [ "${ps[2]:-0}" != 0 ]; then WRITER="${ps[2]}"; fi' && RWPRE="$SB/failsed" run_wrap "$W"; r
caught X84 "$(! grep -qF -- "$WCL1" <<< "$LOGT" && [ "$(tail -n 1 <<< "$LOGT")" = "== exit 0 ==" ] && [ "$RC" = 0 ] && echo yes || echo no)" "mask ending with an error: the log's writing taken as clean, exit 0 (S148)"
# X85: the log's writing not looked at after the reader's exit 255 — S149
mkcopy X85 sh 'if [ "$rc" -lt 128 ] || [ "$rc" = 255 ]; then' 'if [ "$rc" -lt 128 ]; then' && edit "$R" "exit(allMade() ? 0 : 3);" "exit(255);" && RWPRE="$SB/failtee" run_wrap "$W"; r
caught X85 "$(! grep -qF -- "$WCL1" <<< "$LOGT" && [ "$(tail -n 1 <<< "$LOGT")" = "== exit 255 ==" ] && [ "$RC" = 255 ] && echo yes || echo no)" "exit 255 under a tee that ended with an error: the log's writing unsaid, exit 255 (S149)"
# X86: the not-kept line not set when the copy of a file the question found failed — S150 (its folder then gone)
: > "$SB/dockerfail-headrm"; mkcopy X86 sh 'yes) [ "$KEPT" = 1 ] || NK=1 ;;' 'yes) ;;' && run_wrap "$W"; rm -f "${SB:?}/dockerfail-headrm"; r
caught X86 "$(grep -qF -- "could not be copied out of the container" <<< "$OUT" && ! grep -qF -- "$N6NK" <<< "$OUT" && echo yes || echo no)" "the copy failed, the folder gone: the not-kept line unsaid (S150)"
ctclean
# X87: the not-kept line not set for a private folder that may remain — S151 (nothing written)
build apps-none; mkdir -m 755 "$SB/ctmp/sp-private-root00000001"; : > "$SB/ctmp/sp-private-root00000001/ids.txt"
mkcopy X87 sh '*) [ "$kind" = sp-private- ] && [ "$KEPT" = 0 ] && NK=1   # a private folder of ids that may remain, no file kept' '*) :   # a private folder of ids that may remain, no file kept' && run_wrap "$W"; rm -rf "${SB:?}/ctmp/sp-private-root00000001"; build; r
caught X87 "$(grep -qF -- "a private folder of ids may remain" <<< "$OUT" && ! grep -qF -- "$N6NK" <<< "$OUT" && echo yes || echo no)" "a private folder that may remain, nothing kept: the not-kept line unsaid (S151)"
ctclean
# X88: the private file's line without its words on "none live" — S1 (round 12's line)
mkcopy X88 sh ' ("none live" needs nothing unless it is one of them)' '' && run_wrap "$W"; r
X88L="$(pfl 6 "$PRIVF")"; X88S=' ("none live" needs nothing unless it is one of them)'; X88L="${X88L/"$X88S"/}"
caught X88 "$([ -n "$PRIVF" ] && [ "$(ny "$(pfl 6 "$PRIVF")")" = yes ] && [ "$(grep -cxF -- "$X88L" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line: a \"none live\" line not said to need nothing unless it is one of the words to check (S1)"
# X89: the not-kept line back to round 8's — S47
: > "$SB/dockerfail-cat"; mkcopy X89 sh 'ids, if it wrote any, were not kept here. If the N-SP6 line under "== for the owner ==" says to check clients "from the private file", there is no file to open: send this log, then run the readings again, without --after, to get the ids (root docs/83 §7.4 step 2). If it asks for no check, the ids are not needed ==' 'ids were not kept here: if the N-SP6 line under "== for the owner ==" asks you to check clients from the private file, there is no file to open — send this log, then run the readings again, without --after, to get the ids (root docs/83 §7.4 step 2) ==' && run_wrap "$W"; rm -f "$SB/dockerfail-cat"; r
caught X89 "$(! grep -qF -- "$N6NK" <<< "$LOGT" && [ "$(grep -cxF -- "$N6NK8" <<< "$LOGT")" = 1 ] && echo yes || echo no)" "the not-kept line back to round 8's: \"if it wrote any\" and the ids not needed without a check unsaid (S47)"
# X90: the incomplete log's NOT held back to "the log is incomplete" — S136
mkcopy X90 sh "PUI=\"== Part U, this script's part: NOT held — the log may be incomplete," "PUI=\"== Part U, this script's part: NOT held — the log is incomplete," && { instlib; trapin "$W"; TRAPARGS=--after trap_run; uninstlib; }; r
judged X90 "$(! grep -qF -- "$PUXI" <<< "$TRAPLOG" && grep -qxF -- "$PUXI8" <<< "$TRAPLOG" && echo yes || echo no)" "--after, interrupted: the NOT held back to round 8's \"the log is incomplete\" (S136)"
ctclean
# X91: the writer's line back to round 8's — S143
mkcopy X91 sh "'\\n== interrupted: the log\\x27s writing ended with an error (exit %s%s) — the log above may be incomplete;" "'\\n== interrupted: the log\\x27s writing stopped before its end (exit %s%s) — the log above is incomplete;" && RWPRE="$SB/failtee" run_wrap "$W"; r
caught X91 "$(! grep -qF -- "$WCL1" <<< "$LOGT" && [ "$(grep -cxF -- "$WCL18" <<< "$LOGT")" = 1 ] && echo yes || echo no)" "the writer's line back to round 8's: \"stopped before its end\", the log \"is incomplete\" (S143)"
# X92: the stop's word back to round 8's — S86
mkcopy X92 sh "\"0 0\") echo 'not running (it had ended, or had not started)' ;;" "\"0 0\") echo 'not running (it had ended)' ;;" && { termin "$W"; TRAPSIG=TERM TRAPWHO=main trap_run; }; r
judged X92 "$(! grep -qF -- "not running (it had ended, or had not started)" <<< "$TRAPLOG" && grep -qF -- "this run's reader in the container: not running (it had ended) · " <<< "$TRAPLOG" && echo yes || echo no)" "the stop's word back to round 8's: a reader that never started not allowed for (S86)"
ctclean
# X93: the cleaning's line back to round 8's format — S86
mkcopy X93 sh "· private folder of ids in its /tmp: %s ==\\n'" "· private folder of ids: %s ==\\n'" && { termin "$W"; TRAPSIG=TERM TRAPWHO=main trap_run; }; r
judged X93 "$(! grep -qF -- "$AFTS0" <<< "$TRAPLOG" && grep -qF -- "· copy of the book in its /tmp: none there · private folder of ids: none there ==" <<< "$TRAPLOG" && echo yes || echo no)" "the cleaning's line back to round 8's: the private folder not said to be the container's (S86)"
ctclean
# ── round 10: the private file's line and the not-kept line, each judged by what its change prints ──
# X94: the private file's line back to round 9's — S1
mkcopy X94 sh " Open only the lines that begin with a word the N-SP6 line under \"== for the owner ==\" asks to check (\"none live\" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under \"== for the owner ==\" at all (the reader did not finish), open nothing and keep the file until you are told: send the log. For each such line, open its client by the number after the word client (never the application\\x27s): with uCRM open in the browser, keep only https://, the server\\x27s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client\\x27s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading \"cancelled no date\", as one you cannot tell; and leave any you cannot tell. A service already Ended needs nothing, and on a Suspend only line neither does one that is not Active: count neither. Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then" " A line that begins \"none live\" needs nothing. For each other line, open its client by its id: with uCRM open in the browser, keep the address up to the part before the first /crm and type /crm/client/<client id> after it; never search the Clients list for the number, and if that page shows no client, leave it and count it. When every such line is checked, report back the counts root docs/83 §7.4 step 2 asks for (never an id), then" && run_wrap "$W"; r
caught X94 "$([ -n "$PRIVF" ] && [ "$(grep -cxF -- "$(pfl 6 "$PRIVF")" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "$(pfl9 6 "$PRIVF")" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line back to round 9's: the client's number, the address and the services unsaid (S1)"
# X95: the private file's line without "if that line asks for none" — S1 (round 12's line)
mkcopy X95 sh "; if that line asks for none, there is nothing to open or report: just delete the file" "" && run_wrap "$W"; r
X95S="; if that line asks for none, there is nothing to open or report: just delete the file"; X95L="$(pfl 6 "$PRIVF")"; X95L="${X95L/"$X95S"/}"
caught X95 "$([ -n "$PRIVF" ] && [ "$(ny "$(pfl 6 "$PRIVF")")" = yes ] && [ "$(grep -cxF -- "$X95L" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line: a file with no line to check not said to be just deleted (S1)"
# X96: the private file's line without "Change a client's services" — S1 (round 12's line)
mkcopy X96 sh " Change a client\\x27s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else." "" && run_wrap "$W"; r
X96S=" Change a client's services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else."; X96L="$(pfl 6 "$PRIVF")"; X96L="${X96L/"$X96S"/}"
caught X96 "$([ -n "$PRIVF" ] && [ "$(ny "$(pfl 6 "$PRIVF")")" = yes ] && [ "$(grep -cxF -- "$X96L" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line: what the cancel asked, and nothing else changed, unsaid (S1)"
# X97: the not-kept line back to round 9's — S47
: > "$SB/dockerfail-cat"; mkcopy X97 sh " If it asks for no check, the ids are not needed ==\\n'" " If it asks for no check, nothing more is needed for N-SP6 ==\\n'" && run_wrap "$W"; rm -f "${SB:?}/dockerfail-cat"; r
caught X97 "$(! grep -qF -- "$N6NK" <<< "$LOGT" && [ "$(grep -cxF -- "$N6NK9" <<< "$LOGT")" = 1 ] && echo yes || echo no)" "the not-kept line back to round 9's: \"nothing more is needed for N-SP6\", the ids not said to be not needed (S47)"
ctclean
# ── round 11: the private file's line, each judged by what its change prints ──
# X98: the private file's line back to round 10's — S1
mkcopy X98 sh " Open only the lines that begin with a word the N-SP6 line under \"== for the owner ==\" asks to check (\"none live\" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under \"== for the owner ==\" at all (the reader did not finish), open nothing and keep the file until you are told: send the log. For each such line, open its client by the number after the word client (never the application\\x27s): with uCRM open in the browser, keep only https://, the server\\x27s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client\\x27s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading \"cancelled no date\", as one you cannot tell; and leave any you cannot tell. A service already Ended needs nothing, and on a Suspend only line neither does one that is not Active: count neither. Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then" " A line that begins \"none live\" needs nothing; if every line does, there is nothing to open or report: just delete the file. For each other line, open its client by the number after the word client (never the application\\x27s): with uCRM open in the browser, keep only https://, the server\\x27s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client\\x27s services only as root docs/83 §7.4 step 2 says: a service that started after the month on the line is a later sign-up (leave it), one already ended needs nothing, and if you cannot tell, or do not know its status word, leave it. When every such line is checked, report back the counts that step asks for (never an id), then" && run_wrap "$W"; r
caught X98 "$([ -n "$PRIVF" ] && [ "$(grep -cxF -- "$(pfl 6 "$PRIVF")" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "$(pfl10 6 "$PRIVF")" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line back to round 10's: every line but \"none live\" to open, step 2's rules not in uCRM's words, a name and a phone number not excluded (S1)"
# X99: the private file's line without "Open only the lines…" — S1
mkcopy X99 sh ' Open only the lines that begin with a word the N-SP6 line under "== for the owner ==" asks to check ("none live" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under "== for the owner ==" at all (the reader did not finish), open nothing and keep the file until you are told: send the log.' '' && run_wrap "$W"; r
X99S=' Open only the lines that begin with a word the N-SP6 line under "== for the owner ==" asks to check ("none live" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under "== for the owner ==" at all (the reader did not finish), open nothing and keep the file until you are told: send the log.'; X99L="$(pfl 6 "$PRIVF")"; X99L="${X99L/"$X99S"/}"
caught X99 "$([ -n "$PRIVF" ] && [ "$(ny "$(pfl 6 "$PRIVF")")" = yes ] && [ "$(grep -cxF -- "$X99L" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line: which lines to open, that none may need opening, and a log with no N-SP6 line, unsaid (S1)"
# X100: the private file's line without "Leave a service whose status word…" — S1
mkcopy X100 sh ' Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading "cancelled no date", as one you cannot tell; and leave any you cannot tell.' '' && run_wrap "$W"; r
X100S=' Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading "cancelled no date", as one you cannot tell; and leave any you cannot tell.'; X100L="$(pfl 6 "$PRIVF")"; X100L="${X100L/"$X100S"/}"
caught X100 "$([ -n "$PRIVF" ] && [ "$(ny "$(pfl 6 "$PRIVF")")" = yes ] && [ "$(grep -cxF -- "$X100L" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line: which services to leave (another status word, a later sign-up, one you cannot tell) unsaid (S1)"
# ── round 12: the private file's line, each judged by what its change prints ──
# X101: the private file's line back to round 11's — S1
mkcopy X101 sh " Open only the lines that begin with a word the N-SP6 line under \"== for the owner ==\" asks to check (\"none live\" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under \"== for the owner ==\" at all (the reader did not finish), open nothing and keep the file until you are told: send the log. For each such line, open its client by the number after the word client (never the application\\x27s): with uCRM open in the browser, keep only https://, the server\\x27s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client\\x27s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading \"cancelled no date\", as one you cannot tell; and leave any you cannot tell. A service already Ended needs nothing, and on a Suspend only line neither does one that is not Active: count neither. Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then" " Open only the lines that begin with a word the N-SP6 line under \"== for the owner ==\" asks to check (\"none live\" needs nothing unless that line names it too); if there are none, there is nothing to open or report: just delete the file. For each such line, open its client by the number after the word client (never the application\\x27s): with uCRM open in the browser, keep only https://, the server\\x27s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client\\x27s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading \"cancelled no date\", as one you cannot tell; and leave any you cannot tell. When every such line is checked, report back the counts that step asks for (never an id, a name or a phone number), then" && run_wrap "$W"; r
caught X101 "$([ -n "$PRIVF" ] && [ "$(grep -cxF -- "$(pfl 6 "$PRIVF")" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "$(pfl11 6 "$PRIVF")" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line back to round 11's: \"unless that line names it too\", a log with no N-SP6 line and the seven counts unsaid (S1)"
# X102: the private file's line without what to do when the log holds no N-SP6 line — S1
mkcopy X102 sh '; if the log holds no N-SP6 line under "== for the owner ==" at all (the reader did not finish), open nothing and keep the file until you are told: send the log.' '.' && run_wrap "$W"; r
X102S='; if the log holds no N-SP6 line under "== for the owner ==" at all (the reader did not finish), open nothing and keep the file until you are told: send the log.'; X102L="$(pfl 6 "$PRIVF")"; X102L="${X102L/"$X102S"/.}"
caught X102 "$([ -n "$PRIVF" ] && [ "$(ny "$(pfl 6 "$PRIVF")")" = yes ] && [ "$(grep -cxF -- "$X102L" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line: a log with no N-SP6 line (the reader did not finish) not said to leave the file kept and unopened (S1)"
# X103: the private file's line without the seven counts — S1 (back to "report back the counts that step asks for")
mkcopy X103 sh ' Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then delete the file with:' ' When every such line is checked, report back the counts that step asks for (never an id, a name or a phone number), then delete the file with:' && run_wrap "$W"; r
X103S=' Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then delete the file with:'; X103R=' When every such line is checked, report back the counts that step asks for (never an id, a name or a phone number), then delete the file with:'; X103L="$(pfl 6 "$PRIVF")"; X103L="${X103L/"$X103S"/"$X103R"}"
caught X103 "$([ -n "$PRIVF" ] && [ "$(ny "$(pfl 6 "$PRIVF")")" = yes ] && [ "$(grep -cxF -- "$X103L" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line: the seven counts not named, nor kept as you go (S1)"
# X104: "unless it is one of them" back to "unless that line names it too" — S1
mkcopy X104 sh '("none live" needs nothing unless it is one of them)' '("none live" needs nothing unless that line names it too)' && run_wrap "$W"; r
X104S='("none live" needs nothing unless it is one of them)'; X104R='("none live" needs nothing unless that line names it too)'; X104L="$(pfl 6 "$PRIVF")"; X104L="${X104L/"$X104S"/"$X104R"}"
caught X104 "$([ -n "$PRIVF" ] && [ "$(ny "$(pfl 6 "$PRIVF")")" = yes ] && [ "$(grep -cxF -- "$X104L" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line: \"none live\" needs nothing unless that line names it, which a CLEAN run's count part always does (S1)"
# ── round 13: the private file's line, each judged by what its change prints ──
# X105: the private file's line without the sentence on a service already Ended — S1
mkcopy X105 sh ' A service already Ended needs nothing, and on a Suspend only line neither does one that is not Active: count neither.' '' && run_wrap "$W"; r
X105S=' A service already Ended needs nothing, and on a Suspend only line neither does one that is not Active: count neither.'; X105L="$(pfl 6 "$PRIVF")"; X105L="${X105L/"$X105S"/}"
caught X105 "$([ -n "$PRIVF" ] && [ "$(ny "$(pfl 6 "$PRIVF")")" = yes ] && [ "$(grep -cxF -- "$X105L" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line: a service already Ended, or on a Suspend only line one not Active, not said to need nothing nor to go uncounted (S1)"
# X106: the whole private file's line back to round 12's — S1
mkcopy X106 sh "        printf '\\n  N-SP6\\x27s private file (the application and uCRM client ids, %s line(s)): %s — mode 600. It is not the log: never send it or show it. Once the log is sent, open it on the server with:  less %s  (q closes it). Open only the lines that begin with a word the N-SP6 line under \"== for the owner ==\" asks to check (\"none live\" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under \"== for the owner ==\" at all (the reader did not finish), open nothing and keep the file until you are told: send the log. For each such line, open its client by the number after the word client (never the application\\x27s): with uCRM open in the browser, keep only https://, the server\\x27s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client\\x27s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading \"cancelled no date\", as one you cannot tell; and leave any you cannot tell. A service already Ended needs nothing, and on a Suspend only line neither does one that is not Active: count neither. Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then delete the file with:  rm %s\\n' \"\$N\" \"\$PRIV\" \"\$PRIV\" \"\$PRIV\"" "        printf '\\n  N-SP6\\x27s private file (the application and uCRM client ids, %s line(s)): %s — mode 600. It is not the log: never send it or show it. Once the log is sent, open it on the server with:  less %s  (q closes it). Open only the lines that begin with a word the N-SP6 line under \"== for the owner ==\" asks to check (\"none live\" needs nothing unless it is one of them); if that line asks for none, there is nothing to open or report: just delete the file; if the log holds no N-SP6 line under \"== for the owner ==\" at all (the reader did not finish), open nothing and keep the file until you are told: send the log. For each such line, open its client by the number after the word client (never the application\\x27s): with uCRM open in the browser, keep only https://, the server\\x27s name and its port if it has one, type /crm/client/<that number> after it, and before changing anything check that the number in the address is the one on the line; never search the Clients list for the number, and if that page shows no client, leave it and count it. Change a client\\x27s services only as root docs/83 §7.4 step 2 says: the cancel asked, with End service, to end each service that is Active or Suspended, and with Suspend only, to suspend each one that is Active; do that or choose to leave it, and change nothing else. Leave a service whose status word is none of Active, Suspended and Ended, or that started after the month on the line (a later sign-up); if the client holds more than one service, leave one that started in that month, or any on a line reading \"cancelled no date\", as one you cannot tell; and leave any you cannot tell. Keep these counts as you go, and when every such line is checked, report back only them (never an id, a name or a phone number): clients looked at (the lines you opened); services ended; services suspended; services you chose to leave as they are; services left because they started after the month on the line; services left because you could not tell (on an End service line, one whose status word is none of Active, Suspended and Ended included); clients whose page showed no client. Then delete the file with:  rm %s\\n' \"\$N\" \"\$PRIV\" \"\$PRIV\" \"\$PRIV\"" && run_wrap "$W"; r
caught X106 "$([ -n "$PRIVF" ] && [ "$(grep -cxF -- "$(pfl 6 "$PRIVF")" <<< "$OUT")" = 0 ] && [ "$(grep -cxF -- "$(pfl12 6 "$PRIVF")" <<< "$OUT")" = 1 ] && echo yes || echo no)" "the private file's line back to round 12's: the seven counts with no rule for a service already Ended (S1)"
ctclean
# ── round 16: Q11's rule, the probe form's control and (c)'s (root docs/83 §5), each judged by what it prints ──
# R232: any failure kind read as uCRM's refusal — S162 (H4): the (c) at 9 that answered 500 counted among the refused
build r400k9 c500; mkcopy R232 php "\$is400 = fn(string \$w): bool => \$w === 'HTTP 400';" "\$is400 = fn(string \$w): bool => \$w !== 'answered';" && run_wrap "$W"; build; r
caught R232 "$([ "$(cx "  (c) by code: statuses[] honoured in every answer read; 11 refused by uCRM (at 9: HTTP 400 ×10, HTTP 500 ×1), not counted as not read")" = 1 ] && [ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "an HTTP 500 at 9 read as uCRM's refusal (S162, H4)"
# R233: "every (c) at 9 answered HTTP 400" dropped — S162 (H2): refused at 9 though every (c) there answered
build p400k9; mkcopy R233 php "        if (\$other !== []) return" "        if (false) return" && run_wrap "$W"; build; r
caught R233 "$([ "$(cx "$N4REFD")" = 1 ] && [ "$(cx "$N4REFCL")" = 1 ] && echo yes || echo no)" "refused with no (c) at 9 refused (S162, H2)"
# R234: "every other code answered" dropped — S164 (H7): refused at 9 though the probe at 8 answered 500
build r400k9 probe500k8; mkcopy R234 php "        if (\$ob !== []) return" "        if (false) return" && run_wrap "$W"; build; r
caught R234 "$([ "$(cx "$N4REFD")" = 1 ] && [ "$(cx "  PARTIAL — code(s) not settled by asking: 8 (HTTP 500)")" = 1 ] && echo yes || echo no)" "refused at 9 beside a probe that did not answer (S164, H7)"
# R235: a LIVE code refusable — REFUSABLE = [9, 3], the run-time check and the LIVE/ENDED test removed — S163 (H5)
build no3 r400k3; mkcopy R235 php 'const REFUSABLE = [9];' 'const REFUSABLE = [9, 3];' "\$refusable = \$refClash === [] ? REFUSABLE : [];" "\$refusable = REFUSABLE; \$refClash = [];" "        if (in_array(\$k, array_merge(LIVE, ENDED), true)) return" "        if (false) return" && run_wrap "$W"; build; r
caught R235 "$([ "$(cx "  refused by uCRM at: 3 (HTTP 400 to each of the 12 request(s) at it; every other code answered)")" = 1 ] && [ "$(cx "${N4CLEAN}; code 3 refused by uCRM")" = 1 ] && echo yes || echo no)" "code 3, a live code, read \"refused by uCRM\" (S163, H5)"
# R236: REFUSABLE = [9, 3], the run-time check removed (the LIVE/ENDED test kept) — S169's build: 9 refused, no clash
build r400k9; mkcopy R236 php 'const REFUSABLE = [9];' 'const REFUSABLE = [9, 3];' "\$refusable = \$refClash === [] ? REFUSABLE : [];" "\$refusable = REFUSABLE; \$refClash = [];" && run_wrap "$W"; build; r
caught R236 "$([ "$(cx "$N4REFOWN")" = 1 ] && [ "$(cx "$N4CLASH")" = 0 ] && echo yes || echo no)" "9 refused while REFUSABLE shares 3 with LIVE, the clash unsaid (S169)"
# R237: "none exists" said at the refused code — S161 (H1)
build r400k9; mkcopy R237 php "    foreach (\$refused as \$k) unset(\$probeBad[\$k]);" "    foreach (\$refused as \$k) { unset(\$probeBad[\$k]); \$none[] = \$k; }" && run_wrap "$W"; build; r
caught R237 "$([ "$(cx "  none exists at: 0, 8, 9")" = 1 ] && [ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "\"none exists\" at 9 beside \"refused by uCRM\" at 9 (S161, H1)"
# R238: R21 dropped — the probe form's control never asked — S167 (H10, [])
build probe-empty3; mkcopy R238 php "        if (!isset(\$bCodes[\$k])) continue;" "        if (true) continue;" && run_wrap "$W"; build; r
# round 17: judged on S167's line — the copy now reads INDETERMINATE (the control shown at no code), never CLEAN
caught R238 "$([ "$(cx "  the probe form's control, at each code 0-9 the full list shows: none to ask")" = 1 ] && [ "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 3 (no row)")" = 0 ] && echo yes || echo no)" "the probe form's control not asked: none to ask where the list shows 1-7 (S167)"
# R239: the probe form's [] at a code the list shows not INDETERMINATE — S167 (H10, [])
build probe-empty3; mkcopy R239 php "    if (\$ctlNo !== []) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R239 "$([ "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 3 (no row)")" = 1 ] && [ "$(cx "$N4CLEAN")" = 1 ] && echo yes || echo no)" "the control not shown at 3, yet CLEAN (S167, H10 [])"
# R240: the probe form's failed control not INDETERMINATE — S167 (H10, 500)
build probe500k3; mkcopy R240 php "    if (\$ctlBad !== []) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R240 "$([ "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 3 (HTTP 500)")" = 1 ] && [ "$(cx "$N4CLEAN")" = 1 ] && echo yes || echo no)" "the control not had at 3, yet CLEAN (S167, H10 500)"
# R241: R22 dropped — (c) credited with (a)'s rows untested — S168 (H11, cempty1)
build cempty1; mkcopy R241 php "if (array_diff(array_keys(\$set), \$r['c'][\$k][1]) !== []) bump(\$cLacks, \$k); else \$cShown[\$k] = true;" "\$cShown[\$k] = true;" && run_wrap "$W"; build; r
caught R241 "$([ "$(cx "$N4CLEAN")" = 1 ] && [ "$(grep -c 'lacks one of those rows' <<< "$OUT")" = 0 ] && echo yes || echo no)" "(c) at 1 answering [] beside (a)'s row there, yet CLEAN (S168, H11)"
# R242: R22's refusal dropped — a (c) lacking (a)'s rows not INDETERMINATE — S168 (H11, cempty1)
build cempty1; mkcopy R242 php "    if (\$cLacks !== []) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R242 "$([ "$(cx "$N4CLEAN")" = 1 ] && [ "$(cx "  (c) by code: statuses[] honoured in every answer read")" = 1 ] && echo yes || echo no)" "a (c) lacking its (a)'s row, yet CLEAN (S168, H11)"
# R243: R22's shown-at-each-code dropped — S168 (H11, c500k6): PARTIAL alone, never INDETERMINATE
build c500k6; mkcopy R243 php "    if (\$noShown !== []) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R243 "$([ "$(cx "  N-SP4: PARTIAL — missing none; cut 0; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — PARTIAL")" = 1 ] && echo yes || echo no)" "no (c) at 6 read, yet only PARTIAL (S168, H11)"
# R244: the refused (c) answers counted as not had — S161 (H1): PARTIAL beside "refused by uCRM"
build r400k9; mkcopy R244 php "    foreach (\$refused as \$k) \$cFailed -= " "    foreach ([] as \$k) \$cFailed -= " && run_wrap "$W"; build; r
caught R244 "$([ "$(cx "$N4C11")" = 1 ] && [ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "the 11 refused (c) answers PARTIAL (S161, H1)"
# R245 (R24): the probe's null read as none — S161 (H1): the 400 at 9 read as "none exists"
build r400k9; mkcopy R245 php "        if (\$r === null) { \$probeBad[\$k] = \$crm->cut(\$p) ? 'not asked' : SprCrm::kindOf(\$crm->errorOf(\$p)); continue; }" "        if (\$r === null) { \$none[] = \$k; continue; }" && run_wrap "$W"; build; r
caught R245 "$([ "$(cx "  asked by code, none exists at: 0, 8, 9")" = 1 ] && [ "$(cx "$N4HELD")" = 0 ] && echo yes || echo no)" "a failed probe read as none exists (S161, H1)"
# R246: the held PARTIAL dropped — S162 (H2): a 400 (b) held back, then never said to be unsettled
build p400k9; mkcopy R246 php "    \$heldPartly(array_values(array_diff(\$held, \$refused)));" "    (fn(...\$a) => null)(array_values(array_diff(\$held, \$refused)));" && run_wrap "$W"; build; r
caught R246 "$([ "$(cx "$N4HELD")" = 1 ] && [ "$(cx "$N4P9")" = 0 ] && [ "$(cx "${N4Q}9, not \"refused by uCRM\": not every (c) at 9 answered HTTP 400 (answered: 11)")" = 1 ] && echo yes || echo no)" "the 400 at 9 held back by (b), its PARTIAL never printed (S162, H2)"
# R247: the refusal decided in (b) — (b) drops the 400 it holds back — S162 (H2): CLEAN over a 400 nothing judged
build p400k9; mkcopy R247 php "if (\$w === 'HTTP 400' && in_array(\$k, \$refusable, true)) \$held[] = \$k; else" "if (\$w === 'HTTP 400' && in_array(\$k, \$refusable, true)) { \$held[] = \$k; unset(\$probeBad[\$k]); } else" && run_wrap "$W"; build; r
caught R247 "$([ "$(cx "$N4HELD")" = 1 ] && [ "$(cx "$N4CLEAN")" = 1 ] && echo yes || echo no)" "(b) held 9 back and settled it: CLEAN, no rule applied (S162, H2)"
# R248: Q11's "the probe form's control holds" dropped — S167 (the 2 Jan shape, the control's [] at 3): refused at 9
build r400k9 probe-empty3; mkcopy R248 php "        if (\$ctlNo !== []) return" "        if (false) return" && run_wrap "$W"; build; r
caught R248 "$([ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "refused at 9 beside a probe form that shows no row at 3 (S167)"
# R249: Q11's "(c)'s control holds" dropped — S168 (the 2 Jan shape, cempty1): refused at 9
build r400k9 cempty1; mkcopy R249 php "        if (\$cLacks !== [] || \$noShown !== []) return" "        if (false) return" && run_wrap "$W"; build; r
caught R249 "$([ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "refused at 9 beside a (c) lacking its (a)'s row (S168)"
# R250: Q11's "the full list read to its end" dropped — S180 (bigb b-repeat: 11 sampled clients, 12 requests at 9;
# round 18: S166's b-endless, a list of code 1 alone, leaves out codes 2-7, which the leaves-out check then decides)
build bigb b-repeat r400k9; mkcopy R250 php "        if (!\$bOk) return" "        if (false) return" && run_wrap "$W"; build; r
caught R250 "$([ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "refused at 9 with the full list not read to its end (S180)"
# R251: Q11's "the full list holds no row at 9" dropped — S166 (b9): refused at 9
build r400k9 b9; mkcopy R251 php "        if (isset(\$bCodes[\$k])) return" "        if (false) return" && run_wrap "$W"; build; r
caught R251 "$([ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "refused at 9 beside a row at 9 in the full list (S166)"
# R252: Q11's "no (a) or (c) answer holds a row at 9" dropped — S166 (a9): refused at 9
build r400k9 a9; mkcopy R252 php "        if (isset(\$rowAt[\$k])) return" "        if (false) return" && run_wrap "$W"; build; r
caught R252 "$([ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "refused at 9 beside an (a) row at 9 (S166)"
# ── round 17 ──
# R253: F1's reason back to round 16's words — S166 (bstrlead; round 19: nochat405, its client not sampled)
build r400k9 leadlive bstrlead nochat405; mkcopy R253 php "' row(s) with no integer clientId, id or status (not counted): a row at ' . \$k . ' is not ruled out';" "' row(s) whose code could not be read';" && run_wrap "$W"; build; r
caught R253 "$([ "$(cx "${N4Q}9, not \"refused by uCRM\": the full list holds 1 row(s) whose code could not be read")" = 1 ] && echo yes || echo no)" "the reason on a row with no integer code in round 16's words (S166)"
# R254: N-SP4's "the probe form's control was shown at no code" dropped — S171 (only10): CLEAN
build only10; mkcopy R254 php "    if (\$bRows !== null && \$ctlAsked === [] && \$exist !== []) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R254 "$([ "$(cx "  the probe form's control, at each code 0-9 the full list shows: none to ask")" = 1 ] && [ "$(cx "$N4CLEAN")" = 1 ] && echo yes || echo no)" "the probe form's control shown at no code, yet CLEAN (S171)"
# R255: Q11's "the probe form's control was shown at no code" dropped — S180 (code 1 left out of a list at 10 and of
# the probe alike; round 18: S171's shape, where the probe finds it, is decided by the leaves-out check). Round 19:
# never refused since (6001's own answers hold its code-1 row), judged by the reason that replaces its own
build only10 keep1 bomit6001 r400k9 probe-empty1; mkcopy R255 php "        if (\$ctlShown === []) return" "        if (false) return" && run_wrap "$W"; build; r
caught R255 "$([ "$(cx "$N4LK1")" = 1 ] && [ "$(cx "${N4Q}9, not \"refused by uCRM\": the probe form's control was shown at no code")" = 0 ] && echo yes || echo no)" "the probe form's control shown at no code, not named: the next condition's reason instead (S180)"
# R256: Q11's "(c)'s control was shown at no code" dropped — S171 ((a) empty for everyone): refused
build empty-all r400k9; mkcopy R256 php "        if (\$cShown === []) return" "        if (false) return" && run_wrap "$W"; build; r
caught R256 "$([ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "refused at 9 with (c)'s control shown at no code (S171)"
# R257: Q11's other codes' (c) not required — S172 (c500k0): refused beside 11 (c) at 0 not had
build r400k9 c500k0; mkcopy R257 php "        foreach (\$cFailBy as \$j => \$by) if (\$j !== \$k) \$ob[] =" "        foreach ([] as \$j => \$by) if (\$j !== \$k) \$ob[] =" && run_wrap "$W"; build; r
caught R257 "$([ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "refused at 9 beside every (c) at 0 not had (S172)"
# R258: the control's "a row of another code" dropped — S173 (probe-other3): CLEAN
build probe-other3; mkcopy R258 php "        elseif (\$row['status'] !== \$k) \$ctlNo[\$k] = 'a row of another code';
" "" && run_wrap "$W"; build; r
caught R258 "$([ "$(cx "$N4CTL")" = 1 ] && [ "$(cx "$N4CLEAN")" = 1 ] && echo yes || echo no)" "a code-1 row asked at 3 read as the control holding: CLEAN (S173)"
# R259: the control's "not a list of records" dropped — S125 (probeobj): each object read as a row of another code,
# with PHP's warnings (the reader's handler counts them: the copies are outside the notice check)
build probeobj; mkcopy R259 php "        elseif (\$row === null || !is_int(\$row['status'] ?? null)) \$ctlNo[\$k] = 'an answer that is not a list of records';
" "" && run_wrap "$W"; build; r
caught R259 "$([ "$(cx "$N4CTLOBJ")" = 0 ] && [ "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 1 (a row of another code), 2 (a row of another code), 3 (a row of another code), 4 (a row of another code), 5 (a row of another code), 6 (a row of another code), 7 (a row of another code)")" = 1 ] && echo yes || echo no)" "an object read as a row of another code (S125)"
# R260: (c)'s row codes not read for Q11 — S174 (cign9): refused beside a (c) row at 9
build r400k9 cign9; mkcopy R260 php "        foreach (\$r['c'] as \$cv) foreach (\$cv[2] ?? [] as \$s) \$rowAt[\$s] = true;
" "" && run_wrap "$W"; build; r
caught R260 "$([ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "refused at 9 beside a (c) row at 9 (S174)"
# R261: the held PARTIAL with no sample dropped — S170 (no sample): the 400 at 9 held back, then never said
build quiet nosvc r400k9; mkcopy R261 php "    if (\$nSampled === 0) { \$heldPartly(\$held); indeterminate(" "    if (\$nSampled === 0) { indeterminate(" && run_wrap "$W"; build; r
caught R261 "$([ "$(cx "$N4HELD")" = 1 ] && [ "$(cx "$N4P9")" = 0 ] && [ "$(cx "  N-SP4: INDETERMINATE (no client in the sample)")" = 1 ] && echo yes || echo no)" "the 400 at 9 held back with no sample, its PARTIAL never printed (S170)"
# R262: the refusal on the owner line only when CLEAN — S170 (NOT CLEAN)
build r400k9 omit; mkcopy R262 php "'; none exists at ' . \$noneSays . \$refSays" "'; none exists at ' . \$noneSays . (\$word === 'CLEAN' ? \$refSays : '')" && run_wrap "$W"; build; r
caught R262 "$([ "$(cx "  N-SP4: NOT CLEAN — missing 2: 1; cut 1; codes that exist 1, 2, 3, 4, 5, 6, 7; none exists at 0, 8; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE}")" = 1 ] && [ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "NOT CLEAN's owner line without the refusal (S170)"
# R263: N-SP4's none exists said under a probe form's control that does not hold — S167 (probe-empty3)
build probe-empty3; mkcopy R263 php "    \$noneSays = \$bOk && \$probeBad === [] && \$ctlNo === [] && \$ctlBad === [] ?" "    \$noneSays = \$bOk && \$probeBad === [] ?" && run_wrap "$W"; build; r
caught R263 "$([ "$(cx "${N4OWNI}0, 8, 9; (d) ignored: 6 · not telling (no row at another code): 5${N4NOTE} — INDETERMINATE: the probe form shows no row where the list shows one, at code(s) 3")" = 1 ] && echo yes || echo no)" "none exists at 0, 8, 9 for the owner beside the control not shown at 3 (S167)"
# R264: (b)'s none exists unqualified under a probe form's control that does not hold — S167 (probe-empty3)
build probe-empty3; mkcopy R264 php "    if (\$ctlNo !== [] || \$ctlBad !== []) \$nq[] =" "    if (false) \$nq[] =" && run_wrap "$W"; build; r
caught R264 "$([ "$(cx "  asked by code, none exists at: 0, 8, 9")" = 1 ] && [ "$(cx "  the probe form's control, at each code 0-9 the full list shows: not shown at 3 (no row)")" = 1 ] && echo yes || echo no)" "(b): none exists unqualified beside the control not shown at 3 (S167)"
# R265: the requests line's HTTP 400 said with nothing refused — S1's run
mkcopy R265 php "foreach (\$n4Ref as \$k => \$n) \$of[]" "foreach (\$n4Ref + [9 => 0] as \$k => \$n) \$of[]" && run_wrap "$W"; r
caught R265 "$([ "$(cx "$REQ")" = 0 ] && [ "$(grep -cF '; HTTP 400 at code 9, read by N-SP4 as refused by uCRM: 0)' <<< "$OUT")" = 1 ] && echo yes || echo no)" "a refusal counted on the requests line where none was read (S1)"
# R266: the requests line's count without the probe — S161 (the 2 Jan shape): 11, not 12
build r400k9; mkcopy R266 php "    foreach (\$refused as \$k) \$n4Ref[\$k] = count(\$per) + 1;" "    foreach (\$refused as \$k) \$n4Ref[\$k] = count(\$per);" && run_wrap "$W"; build; r
caught R266 "$([ "$(cx "$REQ400")" = 0 ] && [ "$(grep -cF '; HTTP 400 at code 9, read by N-SP4 as refused by uCRM: 11)' <<< "$OUT")" = 1 ] && echo yes || echo no)" "the probe's request at 9 not counted on the requests line (S161)"
# R267: (b)'s none exists unqualified with the probe form's control asked at no code — S171 (only10)
build only10; mkcopy R267 php "    if (\$ctlAsked === []) \$nq[] =" "    if (false) \$nq[] =" && run_wrap "$W"; build; r
caught R267 "$([ "$(cx "  asked by code, none exists at: 0, 1, 2, 3, 4, 5, 6, 7, 8, 9")" = 1 ] && [ "$(cx "  the probe form's control, at each code 0-9 the full list shows: none to ask")" = 1 ] && echo yes || echo no)" "(b): none exists unqualified with the control asked at no code (S171)"
# R268: N-SP4's none exists said with the probe form's control asked at no code — S171 (only10)
build only10; mkcopy R268 php "    if (\$ctlAsked === []) \$noneSays = 'INDETERMINATE';" "    if (false) \$noneSays = 'INDETERMINATE';" && run_wrap "$W"; build; r
caught R268 "$([ "$(cx "  none exists at: 0, 1, 2, 3, 4, 5, 6, 7, 8, 9")" = 1 ] && [ "$(grep -cF '; none exists at 0, 1, 2, 3, 4, 5, 6, 7, 8, 9; ' <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP4: none exists said with the control asked at no code, there and for the owner (S171)"
# R269: Q11's leaves-out check dropped — S186 (x0 hidden0str; round 19: on S177's hidden5 the lacking-row check
# decides, 6003's own answers holding its code-5 row): refused at 9 beside a code the full list leaves out
build r400k9 x0 hidden0str; mkcopy R269 php "        if (\$hidden !== []) return" "        if (false) return" && run_wrap "$W"; build; r
caught R269 "$([ "$(cx "$N4REFD")" = 1 ] && [ "$(cx "  the full list LEAVES OUT code(s) 0: asked by code, uCRM holds a service at each")" = 1 ] && echo yes || echo no)" "refused at 9 beside a code the full list leaves out (S186)"
# R270: (b)'s "the full list is incomplete" qualifier dropped — S30 (bigb b-repeat)
build bigb b-repeat; mkcopy R270 php "    if (\$bNote !== '') \$nq[] =" "    if (false) \$nq[] =" && run_wrap "$W"; build; r
caught R270 "$([ "$(cx "  asked by code, none exists at: 0, 8, 9 (INDETERMINATE: the full list is incomplete)")" = 0 ] && [ "$(cx "  asked by code, none exists at: 0, 8, 9")" = 1 ] && echo yes || echo no)" "(b): none exists unqualified over an incomplete list (S30)"
# R271: N-SP4's control-at-no-code line without its full-list test — S32 (b-fail)
build b-fail; mkcopy R271 php "    if (\$bRows !== null && \$ctlAsked === [] && \$exist !== []) \$ind[] =" "    if (\$ctlAsked === [] && \$exist !== []) \$ind[] =" && run_wrap "$W"; build; r
caught R271 "$([ "$(cx "$N4CTL0")" = 1 ] && [ "$(cx "  NOT READ — the full services list could not be read: page 1: HTTP 500")" = 1 ] && echo yes || echo no)" "the control said shown at no code where the full list was not read (S32)"
# R272: N-SP4's control-at-no-code line without its code-exists test — S105 (nosvc)
build nosvc; mkcopy R272 php "    if (\$bRows !== null && \$ctlAsked === [] && \$exist !== []) \$ind[] =" "    if (\$bRows !== null && \$ctlAsked === []) \$ind[] =" && run_wrap "$W"; build; r
caught R272 "$([ "$(cx "$N4CTL0")" = 1 ] && [ "$(cx "  INDETERMINATE — no code exists anywhere")" = 1 ] && echo yes || echo no)" "the control said shown at no code where no code exists anywhere (S105)"
# R273: N-SP4's none exists without the probes' test — S179 (probe500k8)
build probe500k8; mkcopy R273 php "    \$noneSays = \$bOk && \$probeBad === [] && \$ctlNo === [] && \$ctlBad === [] ?" "    \$noneSays = \$bOk && \$ctlNo === [] && \$ctlBad === [] ?" && run_wrap "$W"; build; r
caught R273 "$([ "$(cx "  none exists at: 0, 9")" = 1 ] && [ "$(grep -cF '; none exists at 0, 9; ' <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP4: none exists said beside a probe not answered, there and for the owner (S179)"
# R274: the requests line back to round 17's words — S1's run
mkcopy R274 php "%d request(s) refused by this reader (must be 0) · the store: %d call(s) refused by this reader (must be 0)'," "%d refused (refused must be 0) · the store: %d refused (must be 0)'," && run_wrap "$W"; r
caught R274 "$([ "$(cx "$REQ")" = 0 ] && [ "$(grep -cF ', 0 refused (refused must be 0) · the store: 0 refused (must be 0)' <<< "$OUT")" = 1 ] && echo yes || echo no)" "the requests line's old words, refused in uCRM's sense and this reader's alike (S1)"
# ── round 19 ──
# R275: Q11's lacking-row check dropped — S184 (bomit6001): the next condition's reason at 9 (round 21: the probe form's
# control returned that row, 6001's at 1), where it read refused
build r400k9 bomit6001; mkcopy R275 php "        if (\$lk !== []) return" "        if (false) return" && run_wrap "$W"; build; r
caught R275 "$([ "$(cx "$N4CLK1")" = 1 ] && [ "$(grep -cF -- "$N4LK" <<< "$OUT")" = 0 ] && echo yes || echo no)" "the row the full list lacks at a code it shows not seen: the next condition's reason instead (round 21: the control's row; S184)"
# R276: Q11's lacking-row check dropped — S183 (hidden5 probe-empty5): refused at 9 beside a code the list leaves out
build r400k9 hidden5 probe-empty5; mkcopy R276 php "        if (\$lk !== []) return" "        if (false) return" && run_wrap "$W"; build; r
caught R276 "$([ "$(cx "$N4REFD")" = 1 ] && [ "$(grep -cF -- "$N4LK" <<< "$OUT")" = 0 ] && echo yes || echo no)" "refused at 9 beside a code left out that no probe row shows (S183)"
# R277: N-SP4's none exists without its contradiction test — S99 (hidden5 probe-empty5 cempty5). On S183's shape the
# probe at 9, left unsettled by the lacking-row check, keeps none exists INDETERMINATE without it
build hidden5 probe-empty5 cempty5; mkcopy R277 php "    if (\$contra !== []) \$noneSays = 'INDETERMINATE';" "    if (false) \$noneSays = 'INDETERMINATE';" && run_wrap "$W"; build; r
caught R277 "$([ "$(cx "  none exists at: 0, 5, 8, 9")" = 1 ] && [ "$(grep -cF '; none exists at 0, 5, 8, 9; ' <<< "$OUT")" = 1 ] && echo yes || echo no)" "N-SP4: none exists said where asking said none at a code an answer holds, there and for the owner (S99)"
# R278: Q11's lacking-row check with the code asked kept in — S166 (a9): the row at 9 named as a row at another code
build r400k9 a9; mkcopy R278 php "        \$lk = array_values(array_diff(array_keys(\$listLacks), [\$k]));" "        \$lk = array_keys(\$listLacks);" && run_wrap "$W"; build; r
caught R278 "$([ "$(cx "${N4Q}9, not \"refused by uCRM\": ${N4LK}9: its lack of a row at 9 shows nothing")" = 1 ] && [ "$(cx "${N4Q}9, not \"refused by uCRM\": an (a) or (c) answer holds a row at 9")" = 0 ] && echo yes || echo no)" "a row at the code asked named by the lacking-row check, not as a row at 9 (S166)"
# R279: the lacking-row check without the client's (a) — S185 ((a) alone; its (c) at 1 refused by the rule)
build r400k9 crefk1 bomit6001; mkcopy R279 php "foreach ([\$lhR['a'], \$lhR['ai'] ?? null] as \$lhX)" "foreach ([\$lhR['ai'] ?? null] as \$lhX)" && run_wrap "$W"; build; r
caught R279 "$([ "$(cx "$N4CLK1")" = 1 ] && [ "$(grep -cF -- "$N4LK" <<< "$OUT")" = 0 ] && echo yes || echo no)" "the row the client's (a) alone holds not seen: the next condition's reason instead (round 21: the control's row; S185)"
# R280: the lacking-row check without the client's (c) — S185 ((c) alone; its (a) leaving the row out)
build r400k9 aomit6001 bomit6001; mkcopy R280 php "if (\$lhCv[0] === 'read') foreach" "if (false) foreach" && run_wrap "$W"; build; r
caught R280 "$([ "$(cx "$N4CLK1")" = 1 ] && [ "$(grep -cF -- "$N4LK" <<< "$OUT")" = 0 ] && echo yes || echo no)" "the row the client's (c) alone holds not seen: the next condition's reason instead (round 21: the control's row; S185)"
# R281: the lacking-row check without the installed read — S185 (--after, the planted row the installed read's alone)
instlib "$SB/lib-aiplant.php"; build r400k9 crefk1; mkcopy R281 php "foreach ([\$lhR['a'], \$lhR['ai'] ?? null] as \$lhX)" "foreach ([\$lhR['a']] as \$lhX)" && run_wrap "$W" --after; build; uninstlib; r
caught R281 "$([ "$(cx "$N4CRN")" = 1 ] && [ "$(grep -cF -- "$N4LK" <<< "$OUT")" = 0 ] && echo yes || echo no)" "the row the installed read alone holds not seen: the next condition's reason instead (S185)"
# ── round 21 ──
# R282: Q11's check on the probe form's control's row dropped — S187 (the 2 Jan shape, ctlout1): refused at 9
build r400k9 ctlout1; mkcopy R282 php "        if (\$ctlLacks !== []) return" "        if (false) return" && run_wrap "$W"; build; r
caught R282 "$([ "$(cx "$N4REFD")" = 1 ] && [ "$(grep -cF -- "$N4CLK" <<< "$OUT")" = 0 ] && echo yes || echo no)" "refused at 9 beside the control's row the full list lacks (S187)"
# R283: N-SP7's count of the control's live row dropped — S187 (ctlout1 alone): N-SP7 made, Q3 (2)
build ctlout1; mkcopy R283 php "    if (\$cll !== []) \$ind[] =" "    if (false) \$ind[] =" && run_wrap "$W"; build; r
caught R283 "$([ "$(cx "$N7OWN")" = 1 ] && [ "$(cx "$N7CLL1")" = 0 ] && [ "$(cx "$N4CLKB")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), beside the control's live row the full list lacks (S187)"
# R284: $contra without the rows of the (a) and (c) answers ($rowAt) — S188: none exists at 5, no contradiction
build r400k9 omit5both cempty5 probe-empty5 cign5; mkcopy R284 php "array_keys(\$exist + \$control + \$rowAt)" "array_keys(\$exist + \$control)" && run_wrap "$W"; build; r
caught R284 "$([ "$(cx "  none exists at: 0, 5, 8")" = 1 ] && [ "$(grep -c 'yet an answer holds a service there' <<< "$OUT")" = 0 ] && echo yes || echo no)" "none exists at 5 said beside an ignored answer's row there (S188)"
# R285: Q11's "an (a) not read" without the copy's own (a) under --after — S189: refused at 9
instlib "$SB/lib-weak.php"; build r400k9 strstatus; mkcopy R285 php " || \$cRefused !== [] || \$copyNot > 0)" " || \$cRefused !== [])" && run_wrap "$W" --after; build; uninstlib; r
caught R285 "$([ "$(cx "$N4REFD")" = 1 ] && [ "$(cx "$N4CRN")" = 0 ] && echo yes || echo no)" "refused at 9 beside an (a) the copy did not read (S189)"
# R286: N-SP3 --after's label back to round 20's — S6
mkcopy R286 php "on ok(), why() and (when both read) rows(): " "on ok() and why(): " && { instlib; run_wrap "$W" --after; uninstlib; }; r
caught R286 "$([ "$(cx "  --after: this script's copy and the installed UcrmClientServices::read, on ok() and why(): 11 agree")" = 1 ] && echo yes || echo no)" "the label naming ok() and why() alone, though the rows are compared too (S6)"
# R287: the DIFFER key without "(their rows differ)" — S69 (both sides read, the rows differ)
instlib "$SB/lib-drop5.php"; mkcopy R287 php "' (their rows differ)' : ''" "'' : ''" && run_wrap "$W" --after; uninstlib; r
caught R287 "$([ "$(cx "  --after: this script's copy and the installed UcrmClientServices::read, on ok(), why() and (when both read) rows(): 10 agree; DIFFER on 1: copy \"read\", installed \"read\": 1")" = 1 ] && echo yes || echo no)" "both sides read, their rows differ, and the key does not say so (S69)"
# R288: the probe by code back in the services list's family — S161 (H1)
build r400k9; mkcopy R288 php "return 'services asked by code';" "return 'the services list';" && run_wrap "$W"; build; r
caught R288 "$([ "$(cx "  failed or not JSON, the services list: HTTP 400: 1")" = 1 ] && [ "$(grep -c 'services asked by code' <<< "$OUT")" = 0 ] && echo yes || echo no)" "the probe's HTTP 400 counted as the services list's (S161)"
# R289: the requests line's nouns back to round 18's — S1's run
mkcopy R289 php "%d request(s) refused by this reader (must be 0) · the store: %d call(s) refused by this reader (must be 0)'," "%d refused by this reader (must be 0) · the store: %d refused by this reader (must be 0)'," && run_wrap "$W"; r
caught R289 "$([ "$(cx "$REQ")" = 0 ] && [ "$(grep -cF ', 0 refused by this reader (must be 0) · the store: 0 refused by this reader (must be 0)' <<< "$OUT")" = 1 ] && echo yes || echo no)" "the requests line's counts without their nouns (S1)"
# R290: the PARTIAL's words back to round 20's — S44 (bigid)
build bigid; mkcopy R290 php "partly('a request or a call to the store was refused by this reader:" "partly('a request was refused by this reader:" && run_wrap "$W"; build; r
caught R290 "$([ "$(cx "  PARTIAL — a request was refused by this reader: something asked for what this reader does not allow")" = 1 ] && [ "$(grep -c 'a call to the store was refused' <<< "$OUT")" = 0 ] && echo yes || echo no)" "the PARTIAL naming a request alone, though the store's calls count too (S44)"
# R291: the lacking-row codes not sorted — S190: in the order the sample met them
build r400k9 hidden3 hidden5 probe-empty3 probe-empty5; mkcopy R291 php "    ksort(\$listLacks);
" "" && run_wrap "$W"; build; r
caught R291 "$([ "$(cx "${N4Q}9, not \"refused by uCRM\": ${N4LK}5, 3: its lack of a row at 9 shows nothing")" = 1 ] && echo yes || echo no)" "the lacking-row codes in the sample's order, 5 before 3 (S190)"
# R292: a deprecation where the comparison and S6's cases load the rule — S58's and S59's notice checks (round 21):
# both still pass their own verdicts on it, so only the notice check sees it, with every error level reported
mkcopy R292 php "if (defined('SPR_RULE_ONLY')) return;" "strlen(null);
if (defined('SPR_RULE_ONLY')) return;" && {
  o1="$(php -d error_reporting=-1 -d display_errors=stderr "$HERE/compare.php" "$BUILDLIB" "$R" 2>&1)"
  o2="$(php -d error_reporting=-1 -d display_errors=stderr "$HERE/s6cases.php" "$R" "$P/lib/WaAutoReplyService.php" "$P/lib/CrmApiClient.php" 2>&1)"
  if grep -qxF "compare: 185 ok, 0 failed" <<< "$o1" && grep -qxF "s6: 21 ok, 0 failed" <<< "$o2" && [ "$(phpnotes "$o1")" -ge 1 ] \
     && [ "$(phpnotes "$o2")" -ge 1 ] && [ "$(printf '%s\n%s\n' "$o1" "$o2" | grep -c 'strlen(): Passing null')" -ge 2 ]; then
    ok "R292 caught (a deprecation in the rule the comparison and S6's cases load: their verdicts pass, the notice checks see it)"
  else bad "R292 NOT caught (a deprecation in the rule the comparison and S6's cases load)" "$(printf '%s\n%s\n' "$o1" "$o2" | tail -4)"; fi
}; r
ctclean
# R293: the control's row with no integer clientId or id read as held (round 21) — S191 (ctlnoid1): refused at 9
build r400k9 ctlnoid1; mkcopy R293 php "        elseif (!is_int(\$row['clientId'] ?? null) || !is_int(\$row['id'] ?? null)) { \$ctlNo[\$k] = 'a row with no integer clientId or id'; \$ctlOdd[] = \$k; }
" "" && run_wrap "$W"; build; r
caught R293 "$([ "$(cx "$N4ODD1")" = 0 ] && [ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "a control row with no id read as held: refused at 9 (S191)"
# R294: N-SP7's item on that row dropped — S191's owner line
build r400k9 ctlnoid1; mkcopy R294 php "    if (\$cod !== []) \$ind[] = 'the probe form\\'s control returned a live service row with no integer clientId or id at code(s) ' . implode(', ', \$cod);
" "" && run_wrap "$W"; build; r
caught R294 "$(ny "$N7ODDOWN")" "N-SP7 without its item on the control's row with no id (S191)"
# R295 (W1): the control's row matched by its client holding any row at that code — S193's fresh id: refused at 9
build r400k9 ctlfresh1; mkcopy R295 php "!in_array(\$row['id'], \$bBy[\$row['clientId']][\$k] ?? [], true)" "!isset(\$bBy[\$row['clientId']][\$k])" && run_wrap "$W"; build; r
caught R295 "$([ "$(cx "$N4CLK1")" = 0 ] && [ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "the control's row matched by its client's code alone: refused at 9 (S193, a fresh id)"
# R296 (W2): the control's row matched by its id anywhere in the list — S193's crossed id: refused at 9
build r400k9 ctlcross1; mkcopy R296 php "!in_array(\$row['id'], \$bBy[\$row['clientId']][\$k] ?? [], true)" "!in_array(\$row['id'], array_merge([], ...array_map(fn(\$c) => array_merge([], ...array_values(\$c)), array_values(\$bBy))), true)" && run_wrap "$W"; build; r
caught R296 "$([ "$(cx "$N4CLK1")" = 0 ] && [ "$(cx "$N4REFD")" = 1 ] && echo yes || echo no)" "the control's row matched by its id anywhere in the list: refused at 9 (S193, another client's id)"
# R297: N-SP7's item on an ignored (c) at a live code dropped — S194 (cignlead): N-SP7 made, Q3 (2)
build r400k9 cignlead; mkcopy R297 php "    if (\$cIgn !== []) \$ind[] = 'a sampled client\\'s (c) ignored its filter, at code(s) ' . implode(', ', array_keys(\$cIgn));
" "" && run_wrap "$W"; build; r
caught R297 "$(ny "$N7IGNOWN")" "N-SP7 without its item on an ignored (c) at a live code (S194)"
# round 23: R298-R311, N-SP7's new items (K1, K2, K3), each on its scenario's shape: made, Q3 (2), where it is dropped
# R298: N-SP7's item on "none" at a live code while the probe form's control does not hold dropped — S196 (no row at 1)
build no3 probe-empty1; mkcopy R298 php "    if (\$lz !== []) \$ind[] = 'asking by code said none at live code(s) ' . implode(', ', \$lz) . ', which the full services list does not show: the probe form\\'s control ' . (\$ctlAsked === [] ? 'was shown at no code' : 'does not hold');
" "" && run_wrap "$W"; build; r
caught R298 "$([ "$(cx "$N7LZOWN")" = 0 ] && [ "$(cx "$N7LZMADE")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), with none at live code 3 and no row at 1 from the probe form's control (S196)"
# R299: that item without the control's failure — S196 (HTTP 500 at 2)
build no3 ctl500k2; mkcopy R299 php "\$lz = \$ctlNo !== [] || \$ctlBad !== [] || \$ctlAsked === [] ?" "\$lz = \$ctlNo !== [] || \$ctlAsked === [] ?" && run_wrap "$W"; build; r
caught R299 "$([ "$(cx "$N7LZOWN")" = 0 ] && [ "$(cx "$N7LZMADE")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), with none at live code 3 and the probe form's control failing at 2 (S196)"
# R300: that item without the control shown at no code — S196 (only10): the live-client control still INDETERMINATE
build only10; mkcopy R300 php "\$lz = \$ctlNo !== [] || \$ctlBad !== [] || \$ctlAsked === [] ?" "\$lz = \$ctlNo !== [] || \$ctlBad !== [] ?" && run_wrap "$W"; build; r
caught R300 "$([ "$(cx "$N7LZNC")" = 0 ] && [ "$(cx "  INDETERMINATE — the control: no client with a live service")" = 1 ] && echo yes || echo no)" "N-SP7 without its item on none at live codes 1 and 3 with the control shown at no code (S196, only10)"
# R301: N-SP7's ignored (c) back to a live code alone — S197 (cignlead4, the 2 Jan shape)
build r400k9 cignlead4; mkcopy R301 php "        foreach (\$r['c'] as \$k => \$cv) if (\$cv[0] === 'ignored') \$cIgn[\$k] = true;" "        foreach (LIVE as \$k) if ((\$r['c'][\$k][0] ?? '') === 'ignored') \$cIgn[\$k] = true;" && run_wrap "$W"; build; r
caught R301 "$([ "$(cx "$(n7own "$N7IGN4")")" = 0 ] && [ "$(cx "$N7OWN")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), beside the lead's (c) ignoring its filter at 4, a code not live (S197)"
# R302: the probe's part of N-SP7's item on an answer not checked dropped — S198 (pf0lead)
build pf0lead; mkcopy R302 php "    foreach (\$probeBad as \$k => \$w) if (!in_array(\$k, LIVE, true) && in_array(\$w, ['statuses[] ignored (a row of another code)', 'an answer that is not a list of records'], true)) \$pu[\$k] = \$w;
" "" && run_wrap "$W"; build; r
caught R302 "$([ "$(cx "$(n7own "$N7PU0")")" = 0 ] && [ "$(cx "$N7OWN")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), beside the probe at 0 answering the lead's code-1 row (S198)"
# R303: that part without the answer that is not a list of records — S198 (probeobj0)
build probeobj0; mkcopy R303 php "in_array(\$w, ['statuses[] ignored (a row of another code)', 'an answer that is not a list of records'], true)) \$pu[\$k] = \$w;" "in_array(\$w, ['statuses[] ignored (a row of another code)'], true)) \$pu[\$k] = \$w;" && run_wrap "$W"; build; r
caught R303 "$([ "$(cx "$(n7own "$N7PU0O")")" = 0 ] && [ "$(cx "$N7OWN")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), beside the probe at 0 answering a JSON object (S198)"
# R304: the control's part of that item dropped — S199 (ctl2lead)
build ctl2lead; mkcopy R304 php "    foreach (\$ctlNo as \$k => \$w) if (in_array(\$w, ['a row of another code', 'an answer that is not a list of records'], true)) \$pu[\$k] = \$w;
" "" && run_wrap "$W"; build; r
caught R304 "$([ "$(cx "$(n7own "$N7PU2")")" = 0 ] && [ "$(cx "$N7OWN")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), beside the control at 2 answering the lead's code-1 row (S199)"
# R305: that part without the answer that is not a list of records — S199 (ctlobj2)
build ctlobj2; mkcopy R305 php "if (in_array(\$w, ['a row of another code', 'an answer that is not a list of records'], true)) \$pu[\$k] = \$w;" "if (in_array(\$w, ['a row of another code'], true)) \$pu[\$k] = \$w;" && run_wrap "$W"; build; r
caught R305 "$([ "$(cx "$(n7own "$N7PU2O")")" = 0 ] && [ "$(cx "$N7OWN")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), beside the control at 2 answering a JSON object (S199)"
# R306: N-SP7's item on a (c) the rule refused at a code not live dropped — S200 (cref4lead)
build cref4lead; mkcopy R306 php "    if (\$cRef !== []) \$ind[] = 'a sampled client\\'s (c) at a code not live was refused by the rule, at code(s) ' . implode(', ', array_keys(\$cRef));
" "" && run_wrap "$W"; build; r
caught R306 "$([ "$(cx "$(n7own "$N7CREF")")" = 0 ] && [ "$(cx "$N7OWN")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), beside the lead's (c) at 4 refused by the rule (S200)"
# R307: N-SP7's item on a (d) not checked dropped — S201 (dreflead)
build dreflead; mkcopy R307 php "    if (\$dNot !== []) \$ind[] = 'sampled client(s)\\' (d) not checked against the full services list: ' . counts(\$dNot, ['refused by the rule', 'statuses[]=1 itself ignored']);
" "" && run_wrap "$W"; build; r
caught R307 "$([ "$(cx "$(n7own "$N7DREF")")" = 0 ] && [ "$(cx "$N7OWN")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), beside the lead's (d) refused by the rule (S201)"
# R308: that item without the (d) that ignored statuses[]=1 — S201 (dsilead)
build dsilead; mkcopy R308 php "        if (in_array(\$r['d'], ['refused by the rule', 'statuses[]=1 itself ignored'], true)) bump(\$dNot, \$r['d']);" "        if (in_array(\$r['d'], ['refused by the rule'], true)) bump(\$dNot, \$r['d']);" && run_wrap "$W"; build; r
caught R308 "$([ "$(cx "$(n7own "$N7DSI")")" = 0 ] && [ "$(cx "$N7OWN")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), beside the lead's (d) with statuses[]=1 itself ignored (S201)"
# R309: N-SP7's item on the sampled clients not read dropped, with S98's throw — S202 (meant to stop on an error)
mkcopy R309 php "$GAPA" "$GAPB" "    if (\$gap > 0) \$ind[] = \$gap . ' sampled client(s) not read: the readings of each client stopped on an error (above)';
" "" && run_wrap "$W"; r
caught R309 "$([ "$(cx "$(n7own "$N7GAP")")" = 0 ] && [ "$(cx "$N7OWN")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), with 9 sampled clients not read (S202)" crash-ok
# R310: N-SP7's item on N-SP4 (b) stopped dropped, with (b)'s throw — S203 (meant to stop on an error)
mkcopy R310 php "$BSTA" "$BSTB" "    if (\$bRows !== null && !\$bDone) \$ind[] = 'N-SP4 (b) stopped on an error (above): the full services list is not known to hold every live code';
" "" && run_wrap "$W"; r
caught R310 "$([ "$(cx "$(n7own "$N7BST")")" = 0 ] && [ "$(cx "$N7OWN")" = 1 ] && echo yes || echo no)" "N-SP7 made, Q3 (2), with N-SP4 (b) stopped on an error (S203)" crash-ok
# R311: (b) never marked read to its end — the 2 Jan shape (S161): N-SP7 INDETERMINATE where (b) read to its end
build r400k9; mkcopy R311 php "    \$bDone = true;
" "" && run_wrap "$W"; build; r
caught R311 "$([ "$(cx "$N7OWN")" = 0 ] && [ "$(cx "  INDETERMINATE — $N7BST")" = 1 ] && echo yes || echo no)" "N-SP7 INDETERMINATE on the 2 Jan shape, (b) read to its end taken as stopped (S161)"
check "$COPIES" 417 "every weakened copy was run (311 of the reader, 106 of the wrapper)"

# ── the end ──────────────────────────────────────────────────────────────────────────────────────────────────────────
check "$(cat "$SB/cnf")" "" "no command the harness could not find"
check "$(leftover)" 0 "nothing left in the container's /tmp"
echo
echo "== harness: $PASS ok, $FAIL failed =="
[ "$FAIL" = 0 ] && echo "== ALL PASSED ==" || echo "== FAILURES =="
[ "$FAIL" = 0 ]
