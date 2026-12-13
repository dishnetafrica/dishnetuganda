- 2d (deploy-5.18.96 rehearsal, v96 "a pin whose gate lost its tenant half"): the real script did not print "NO-GO (A22-T1)" on the weakened pin (got noyesnono, want yesyesnono). --answer NO: nothing changed. Passed in every earlier record run. Concurrent: the release suite was running test_cash_in_hand_p3b* at the time. To classify before the record run.
- quarantine "a run with no option while 5.18.93 is live" (yesnoyes): R18 locks=dropped on the South Sudan layout — this container's kernel shows POSIX locks in /proc/locks (earlier containers: n/a). Intermittent (the 20-min and day-later --after-only PASSED).
- 98-0, 99-0: the development branches cash-98 / quote-99 are absent (known limit 10, as in every record run since 5.18.105).
- 2d / 2d' (deploy-5.18.99 rehearsal, "a release whose library turns rule A on for every tenant"): NO-GO at A24 not found; nothing changed (2nd field yes).
Working hypothesis for every South Sudan case above (96 2d, 96 2f, 99 2d): a weakened pin that changes South Sudan's behaviour now also trips A13 first (live-store-lock-dropped on the South Sudan layout) because this container's kernel shows POSIX locks in /proc/locks (earlier containers: none, A13 read n/a) — the same refusal, nothing changed, at an earlier gate. To confirm with a run kept (REHEARSE_KEEP) before the record run.
- 100-0: tech-100 absent (known limit 10). All three known: 98-0, 99-0, 100-0.
- 5g' (deploy-5.18.99 rehearsal, a weakened copy expected to PASS --after-only): got 1 failure. Fits R18's intermittent locks=dropped (5.18.99 carries R18 after the copy). To confirm with the run kept.
- 6L-b (deploy-5.18.101 rehearsal, weakened copy MD7 "the local reading loading the link class from ICODE_A"): expected NO-GO at QL-G1 (?nolinks), got 'nono' — no refusal text found. A deploy-mode run whose gate comes after A13: fits the hypothesis above. To confirm with the run kept. (Found 13 Dec 10:5x UTC; the session's monitor had filtered on one leading space, not two, and missed it as it happened.)
- 103-c c1–c7 (deploy-5.18.103 rehearsal, a plain --check expected GO on 5.18.102): not GO, a stop before QL-G1 (no request reached the stand-in) — the same signature on a run with NO plant.

**Cause — known limit 6, not the kernel (13 Dec, from root docs/07, 26 Oct, 5.18.101's trial 1):** "a duplicated entry in a read of /proc/locks while other processes changed their locks" makes A13 (and R18) read `locks=dropped`; "From then on, a trial runs alone and the suite waits." chain1 was started at 07:00 beside the release suite's pass E3 (06:41–), against that rule. Every failure above is a deploy-mode run whose gate comes after A13, or R18 after a copy, on a run made while the suite ran. chain1 stays a DEVELOPMENT run only (its snapshot serves trials if its 107-9 hand-over checks hold); the record run, every trial and the suite's passes each run alone. The "earlier containers read n/a" clause above is withdrawn: 5.18.101's trial of 26 Oct read live locks too.
- 103 1h (a probe that makes no item hash, expected NO-GO at QC-G1): no refusal text found, nothing changed — the same signature; the suite's pass E3 still running beside it (known limit 6).

**chain1 ended by a container restart** (13 Dec, about 16:30 UTC; its last line 106-6a4), 19 FAIL lines in all, none
after the suite's pass E3 ended at 12:04 — every one of them under known limit 6. Its sandbox (/tmp/tmp.WADvnWWFCn) and
its 5.18.106 code copy were removed by name; no snapshot was taken.

**chain2** started 13 Dec 16:33 UTC, alone (no suite, no other rehearsal), into snap2, from wt-rh108 at 6cbd536.

**Confirmed by chain2 (alone, 13 Dec 16:33–):** 96 2d and 2f, 99 2d/2d′ and 5g′, 101 6L-b, 103-c's c1–c7 and 103 1h — every
chain1 failure from the overlap with the suite — PASS when the chain runs alone (by 20:35 UTC chain2 is in 103-7 with
exactly three FAIL lines: 98-0, 99-0, 100-0, known limit 10). Known limit 6 is their cause; none is a defect of a release.
