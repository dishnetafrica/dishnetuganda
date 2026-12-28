
# ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# Part 3's steps after 109.0 (MAP-rehearse §6 N1–N46, §7.2's table). Each is marked by its own top-level line and holds, for
# now, only its heading and unbuilt109: build step 3 (§7.3 item 3) writes each one, tried from its development snapshot.
# Reached — by a whole run, or by devres109 STEP=<id> — a placeholder FAILs and stops the run (exit 70): no step passes by
# being empty, and seq109.sh writes no .done for a step that stopped so.
# What the cases built here must keep (rounds 2 and 3; FIXTURES §1, §3, §5 — the seed half's interface binds):
#   - a refusal of rh109-seed.php is matched by its CODE — seedcode109 ANSWER reads it from seed109's none(…) — never by its
#     prose. The complete list (FIXTURES §1): (bootsafe:apply:<f>) (bootsafe:warn:<f>) (bootsafe:noledger)
#     (bootsafe:nomigrations) (bootsafe:unread:<f>) (wbadd:ledger:off) (wbadd:ledger:notable) (wbadd:ledger:recorded:<n>:<m>)
#     (fuadd:notcopy) (fuadd:edge:<h>:<max>) (fuback:notcopy) (fuage:unparsed) (fuage:notug) (fuage:maxage) (fuage:notable)
#     (fuage:phone:<nn>:0) (fuage:others:<n>) (fuage:notinwin:<n>) (fuage:notmoved) (fuage:notaged:<w>:<ow>:<al>:<n>)
#     (nd:notmade) (mlogpad:long:<size>) (mlog:notlines) (ledger093:notwhole) (ledger093:notabsent) (p093:inledger)
#     (settle:for) (settle:nd) (settle:fuage:<w>:<ow>:<al>) (keep:kept) (keep:otherdata). A refusal whose answer carries
#     no code reads refused:nocode (round 4) — itself a finding, since every refusal a case relies on carries one (a code
#     the seed half gives a code-less path joins this list and FIXTURES §1). After a keep:
#     (wbadd:ledger:recorded) leaves its keep (cleared by wb_back); (fuage:notmoved), (fuage:notaged) and (nd:notmade) put
#     the book back themselves and keep nothing; (keep:otherdata), (fuback:notcopy) and (settle:…) leave the plant's own keep
#     standing — its undo is then the case's next act;
#   - kept109 counts FILES: it reads 0 after every case's undo, a consumed plant included (since=moved). Where a case expects
#     a keep to stand it reads the SUM of its live tags' kept_files (sd109 ANSWER kept_files; a book keep is 3 files —
#     .db, .meta, .after), never a typed number: F28b's kept109 is sd109 "$L93C109" kept_files (3), and with the positive
#     control's setk109 standing beside it that sum plus the setk109 answer's own kept_files. Only nd_make and fu_age are
#     ever settled (109-pre5a, 109-pre6a);
#   - F16's per-case rule (decided, round 3; FIXTURES F16; the plumbing defined beside reset109, installed at 109-pre12″):
#     from S0 on both follow-up switches are ON. Every master pass is bracketed by construction (mwrap109: its window and
#     Evolution's calls into $MPL109) and asserted by mpcheck109 — at every reset109, by the case right after its pass where
#     it wants the reading there, and at 109-10: before the pass cand 0, opendue 0, approvedlive 0, and Evolution not called
#     by it — unless the case is option (c). A case that brings an INBOUND message (any direction 'in' row:
#     ConversationService::storeMessage moves last_customer_at, pin lib/ConversationService.php:831–833) and then moves the
#     clock past FollowUpPolicy::SCHEDULE[1] and runs master names ONE option in its heading, before it is built:
#       (a) within the schedule — every pass before its message's time + SCHEDULE[1]; mpcheck109 after each pass, its own
#           conversations the pass's later= (mplast109 later);
#       (b) aged out — fuage109 <tag> NN… (that is seedk109 "$BASE109" fu_age <tag> '"beyond_h":48,"phones":["NN",…],
#           "jobs_root":"'"$PD"'"'; refused (fuage:others|notinwin|phone) where anything else lies in the window — a finding,
#           never aged away), after the readings that need the conversation and before the pass that could act; then
#           fuageback109 <tag> as the case's LAST act before reset109, no master pass between them;
#       (c) asserted — evoexp109 <tag> <n> <NN>… (its n conversations by their numbers, one each) before the one pass that
#           sends: that pass finds exactly n candidates, sends n, the Evolution stand-in called n times by it, and leaves
#           each of those conversations' follow-up row SENT — read by mpost109 right after the pass (fusent109: n sends, n
#           follow-ups last sent in it) and asserted by mpcheck109 (round 4); "<tag> <n>" stands in
#           $R109/evo-expected.txt. REQUESTS PER SEND are NOT ESTABLISHED: one Evolution request a send is assumed until
#           the first (c) case is built and measures it — a different count FAILs there, loudly, and is then measured,
#           never typed. After its sending pass the follow-up stays open with its next stage's due_at: that pass is the
#           case's last before reset109, or the case ages the conversations out by (b) before another pass, or declares
#           the next stage as another (c) — any other later pass reads opendue >= 1 and FAILs (mpcheck109).
#     A case that posts to the stand-in's webhook to see Part E answer accounts the reply that causes through Evolution —
#     outside every run and every master pass — with evoout109 <tag> <n> ("<tag> <n> run" in $R109/evo-expected.txt: a
#     run-like call of the case's, never a follow-up send; round 4) and asserts its own delta (evo_calls before and after,
#     idle104 between); it names its option for any pass after it all the same. Any follow-up job run OUTSIDE master104 (a
#     cron file through dk104 exec, tools/sales_followup.php) is bracketed by mpre109 <label> before it and mpost109 <rc>
#     after it, as master104's wrapper does, so that mpcheck109 asserts it like a pass.
#     Each step below names its cases' option on its own "F16:" line. None of MAP-rehearse §6's cases brings an inbound
#     message (FIXTURES F16's table; FS-17), so every line reads "none", with the reason; a case build step 3 adds that does
#     bring one changes its step's line first. A helper that puts S1 back (build step 3) makes reset109's two readings too:
#     fuwin109's window empty, then mpcheck109;
#   - 109-10's Evolution reading (step Z) is evoz109: every master pass asserted first, then the calls OUTSIDE every run since
#     S0 (Evolution's count and the run counter recorded at 109-pre12″) equal the sum of $R109/evo-expected.txt's counts —
#     follow-up sends ("<tag> <n>", evoexp109) and webhook replies ("<tag> <n> run", evoout109), said apart — (0 while it
#     holds no line) — any other call FAILs, its pass named by mpcheck109's own line;
#   - /tmp (decided, round 4): a step's snapshot carries only $SB and its start snapshot's own entries; an entry a case's
#     tool makes in /tmp is removed at the step's EXIT where it is the step's own by devsnap109.sh's tmprule109 (owner,
#     made since the step began, a name devres109's DR109_TMPOWN lists, held by none) and is otherwise one FAIL naming it at
#     the boundary — a case that runs a tool giving a new kind of /tmp name extends DR109_TMPOWN with its source, once read;
#   - a case that needs H12 (.part093touch109, .part093keep109; N14, N15) runs only where H12OK109 is held, F17b and F17c
#     only where H12TRG109 is held — otherwise each records ONE explicit FAIL naming the proof that did not hold, never a
#     silent skip; F17c's trigger is a hold109 action (seedk109 "$PD" p093trg p093), undone by p093trg_undo p093;
#   - F17a (round 3): a boot after each pad — boot109 f17a-1, f17a-2, f17a-3 (boot109 takes a LABEL); its rounds follow each
#     pad's OWN answer (p093_dropped_by_halving / p093_kept_by_halving — never assumed from P, since the runner writes its
#     trim line in front of what it keeps); before the next pad logmig109's paroff093 equals that pad's paroff093_after
#     ("readers disagree" otherwise); the pads are tagged pad, pad2, pad3 — at most three: where pad3 still answers
#     p093_kept_by_halving=1, F17a is NOT ESTABLISHED (one explicit line, never a pass and never a FAIL of the script); a
#     (mlogpad:long:<size>) refusal makes that round a boot with no pad, read before and after. ALWAYS undone before
#     reset109, in REVERSE order: mlog_back pad3, then pad2 (each where used), then pad. F20 (d) boots with boot109 f20d;
#   - an accepted setk109 or taxtext109 boots the root's store, and the boot's WARNING lines STAY in migration.log (the
#     answer's mlog=same|added:<n>|halved|moved; its undo puts back k and s, never the log): a case reads logmig109 or the
#     log's size before its first accepted one, and its reset109 puts the log back (pre12's snapshot);
#   - H13 is MAP-seed's .o093touch[=comment|shape] (armo093; the 093 file kept in pk109's place "o093", put back by
#     pb109 o093), H14 MAP-seed's .noowner109 (armnoown109, spent when its run ends); F20 (b) and (c) take MAP-seed's means
#     (a lock-holder at MG-CA1's wait line; 017 at mode 000 kept by pk109) — MAP-rehearse's .mgread109/.mg093read109 are
#     withdrawn;
#   - every typed run asserts the answers it did not reach (unans109 TAG: none, or ahead/hold/key<n>=…) and a held run its
#     HOLDRC109 (ended where the run ended before the hold's key);
#   - F28 (never a boot by accident): seedk109 "$(pinroot109)" setk109 bs '"keys":{"quote_fees_enabled":"0"}' refused with
#     (bootsafe:apply:093_price_hi_lead_ask.sql) on S0, its positive control on "$BASE109" then setk109_undo bs; on S1 after
#     ledger093 l93c absent (L93C109, its answer: kept109 then reads sd109 "$L93C109" kept_files, 3), or l93k cks
#     (bootsafe:warn), each undone with its ledger093_undo;
#   - "never printed" sweeps match AMOUNTS109's amounts as whole numbers (a digit on neither side), so that a hash or an
#     epoch holding the same digits is never read as a price.
# ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══ STEP109 A1 ══
# F16: none — N1–N3 bring no inbound message: tree swaps, ledger092/ledger093 plants (the ledger and schema, never wa_messages), --checks and refused deploys
echo; echo "== 109-A1. stage A: BASE_DIFFERS and MG-G1 (S0 → S0; N1–N3) =="
unbuilt109 A1 "stage A: BASE_DIFFERS and MG-G1 (N1–N3)"
# ══ STEP109 A2 ══
# F16: none — N4, N5 bring no inbound message: the switches through setk109, store_keys109 and the printed tools; Part E's four settings planted (F8), never a reply
echo; echo "== 109-A2. the switches (S0 → S0; N4–N5) =="
unbuilt109 A2 "the switches (N4–N5)"
# ══ STEP109 A3 ══
# F16: none — N6–N10 bring no inbound message: SA's plans (the stand-in), the tax texts (taxtext109), wb_add (notification_dedup claims, wa_auto_sends rows), F13's switch variants, the attestation
echo; echo "== 109-A3. stage A readings and the attestation (S0 → S0; N6–N10) =="
unbuilt109 A3 "stage A readings and the attestation (N6–N10)"
# ══ STEP109 B1 ══
# F16: none — N11, N12 bring no inbound message: deploys with hooks; boots by master106 (each pass bracketed: mpcheck109 at reset109)
echo; echo "== 109-B1. variant first deploys (S0 → deploy → reset, each; N11, N12) =="
unbuilt109 B1 "variant first deploys (N11, N12)"
# ══ STEP109 B2 ══
# F16: none — N13, N15, N16 bring no inbound message: deploys with hooks, mlog_add/mlog_pad, stray093
echo; echo "== 109-B2. variant first deploys (S0 → deploy → reset, each; N13, N15, N16) =="
unbuilt109 B2 "variant first deploys (N13, N15, N16)"
# ══ STEP109 B3 ══
# F16: none — N14 brings no inbound message: a deploy with H12, stray093 and its undo
echo; echo "== 109-B3. variant first deploys (S0 → deploy → reset; N14) =="
unbuilt109 B3 "variant first deploys (N14)"
# ══ STEP109 B4 ══
# F16: none — N17, N17a, N17b bring no inbound message: deploys with .noboot109/.redirect109/.rbfail109, p093trg
echo; echo "== 109-B4. variant first deploys (S0 → deploy → reset; N17, N17a, N17b — boot-first, measured at 109-infra h) =="
unbuilt109 B4 "variant first deploys (N17)"
# ══ STEP109 C ══
# F16: none — N18–N20 bring no inbound message: D1 with 4b's late webhook records (whlog_add writes webhook_log.json alone, never a conversation), 108-7's planted master log lines
echo; echo "== 109-C. D1 and S1 (S0 → S1; N18–N20) =="
unbuilt109 C "D1 and S1 (N18–N20)"
# ══ STEP109 D ══
# F16: none — N21–N23 bring no inbound message: the wording, Knowledge Base and O15 tools
echo; echo "== 109-D. the same-day steps, as printed (S1 → S1; N21–N23) =="
unbuilt109 D "the same-day steps, as printed (N21–N23)"
# ══ STEP109 E ══
# F16: none — N24–N27 bring no inbound message: EVU-ON reads LIVE_STATUSES and the tool's show; no customer writes
echo; echo "== 109-E. H0, H0b, the switch-on (S1 → S1; N24–N27) =="
unbuilt109 E "H0, H0b, the switch-on (N24–N27)"
# ══ STEP109 F ══
# F16: none — N28–N33 bring no inbound message: wb_add, the owner_cmds copy, taxtext109, the stand-in's plans, the store row, fw-wording.sh
echo; echo "== 109-F. the summary's classes (S1 with fixtures, each undone; N28–N33) =="
unbuilt109 F "the summary's classes (N28–N33)"
# ══ STEP109 G ══
# F16: none — N34 and its (h), 8h's YES windows (F27), bring no inbound message: cq_add stores the ASSISTANT's rows (direction out), so last_customer_at stays NULL and the scan's SQL never counts them
echo; echo "== 109-G. declined rollbacks (S1, each answered no; N34) =="
unbuilt109 G "declined rollbacks (N34)"
# ══ STEP109 H1 ══
# F16: none — N35–N38 bring no inbound message: rollbacks, redeploys, the printed switch commands
echo; echo "== 109-H1. typed rollbacks and redeploys (S1 → S1′; N35–N38) =="
unbuilt109 H1 "typed rollbacks and redeploys (N35–N38)"
# ══ STEP109 H2 ══
# F16: none — N39–N43 bring no inbound message: rollbacks, redeploys, the printed switch commands
echo; echo "== 109-H2. typed rollbacks and redeploys (N39–N43) =="
unbuilt109 H2 "typed rollbacks and redeploys (N39–N43)"
# ══ STEP109 I ══
# F16: none — N44, N45 bring no inbound message: the final redeploy and the one-block rule
echo; echo "== 109-I. the final redeploy and the one-block rule (N44–N45) =="
unbuilt109 I "the final redeploy and the one-block rule (N44–N45)"
# ══ STEP109 Z ══
# F16: none — N46 reads only; its Evolution reading is evoz109 (109-10a: outside every run since S0, exactly the sum of $R109/evo-expected.txt)
echo; echo "== 109-10. what the rehearsal left behind, over 104's to 109's records alike (N46) =="
unbuilt109 Z "109-10: run alone, A13's and R18's lines, the sweeps, the end state, the static readings, RESULT (N46)"
