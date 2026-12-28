
# ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# Part 3's steps after 109.0 (MAP-rehearse §6 N1–N46, §7.2's table). Each is marked by its own top-level line and holds, for
# now, only its heading and unbuilt109: build step 3 (§7.3 item 3) writes each one, tried from its development snapshot.
# Reached — by a whole run, or by devres109 STEP=<id> — a placeholder FAILs and stops the run (exit 70): no step passes by
# being empty, and seq109.sh writes no .done for a step that stopped so.
# What the cases built here must keep (round 2; FIXTURES §1, §3, §5 — the seed half's interface binds):
#   - a refusal of rh109-seed.php is matched by its CODE in seed109's none(…) or $H109/v/seed.err — (bootsafe:apply:<file>),
#     (wbadd:ledger:off), (fuadd:notcopy), (mlogpad:long:<size>), (ledger093:notwhole) … — never by its prose;
#   - kept109 reads 0 after every case's undo, a consumed plant included (since=moved); only nd_make and fu_age are ever
#     settled (109-pre5a, 109-pre6a); F17a always runs mlog_back pad2 (where used), then mlog_back pad, before reset109;
#   - a case that needs H12 (.part093touch109, .part093keep109; N14, N15) runs only where H12OK109 is held, F17b and F17c
#     only where H12TRG109 is held — otherwise each records ONE explicit FAIL naming the proof that did not hold, never a
#     silent skip; F17c's trigger is a hold109 action (seedk109 "$PD" p093trg p093), undone by p093trg_undo p093;
#   - H13 is MAP-seed's .o093touch[=comment|shape] (armo093; the 093 file kept in pk109's place "o093", put back by
#     pb109 o093), H14 MAP-seed's .noowner109 (armnoown109, spent when its run ends); F20 (b) and (c) take MAP-seed's means
#     (a lock-holder at MG-CA1's wait line; 017 at mode 000 kept by pk109) — MAP-rehearse's .mgread109/.mg093read109 are
#     withdrawn;
#   - every typed run asserts the answers it did not reach (unans109 TAG: none, or ahead/hold/key<n>=…) and a held run its
#     HOLDRC109 (ended where the run ended before the hold's key);
#   - F28 (never a boot by accident): seedk109 "$(pinroot109)" setk109 bs '"keys":{"quote_fees_enabled":"0"}' refused with
#     (bootsafe:apply:093_price_hi_lead_ask.sql) on S0, its positive control on "$BASE109" then setk109_undo bs; on S1 after
#     ledger093 l93c absent, or l93k cks (bootsafe:warn), each undone with its ledger093_undo;
#   - "never printed" sweeps match AMOUNTS109's amounts as whole numbers (a digit on neither side), so that a hash or an
#     epoch holding the same digits is never read as a price.
# ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══ STEP109 A1 ══
echo; echo "== 109-A1. stage A: BASE_DIFFERS and MG-G1 (S0 → S0; N1–N3) =="
unbuilt109 A1 "stage A: BASE_DIFFERS and MG-G1 (N1–N3)"
# ══ STEP109 A2 ══
echo; echo "== 109-A2. the switches (S0 → S0; N4–N5) =="
unbuilt109 A2 "the switches (N4–N5)"
# ══ STEP109 A3 ══
echo; echo "== 109-A3. stage A readings and the attestation (S0 → S0; N6–N10) =="
unbuilt109 A3 "stage A readings and the attestation (N6–N10)"
# ══ STEP109 B1 ══
echo; echo "== 109-B1. variant first deploys (S0 → deploy → reset, each; N11, N12) =="
unbuilt109 B1 "variant first deploys (N11, N12)"
# ══ STEP109 B2 ══
echo; echo "== 109-B2. variant first deploys (S0 → deploy → reset, each; N13, N15, N16) =="
unbuilt109 B2 "variant first deploys (N13, N15, N16)"
# ══ STEP109 B3 ══
echo; echo "== 109-B3. variant first deploys (S0 → deploy → reset; N14) =="
unbuilt109 B3 "variant first deploys (N14)"
# ══ STEP109 B4 ══
echo; echo "== 109-B4. variant first deploys (S0 → deploy → reset; N17, N17a, N17b — boot-first, measured at 109-infra h) =="
unbuilt109 B4 "variant first deploys (N17)"
# ══ STEP109 C ══
echo; echo "== 109-C. D1 and S1 (S0 → S1; N18–N20) =="
unbuilt109 C "D1 and S1 (N18–N20)"
# ══ STEP109 D ══
echo; echo "== 109-D. the same-day steps, as printed (S1 → S1; N21–N23) =="
unbuilt109 D "the same-day steps, as printed (N21–N23)"
# ══ STEP109 E ══
echo; echo "== 109-E. H0, H0b, the switch-on (S1 → S1; N24–N27) =="
unbuilt109 E "H0, H0b, the switch-on (N24–N27)"
# ══ STEP109 F ══
echo; echo "== 109-F. the summary's classes (S1 with fixtures, each undone; N28–N33) =="
unbuilt109 F "the summary's classes (N28–N33)"
# ══ STEP109 G ══
echo; echo "== 109-G. declined rollbacks (S1, each answered no; N34) =="
unbuilt109 G "declined rollbacks (N34)"
# ══ STEP109 H1 ══
echo; echo "== 109-H1. typed rollbacks and redeploys (S1 → S1′; N35–N38) =="
unbuilt109 H1 "typed rollbacks and redeploys (N35–N38)"
# ══ STEP109 H2 ══
echo; echo "== 109-H2. typed rollbacks and redeploys (N39–N43) =="
unbuilt109 H2 "typed rollbacks and redeploys (N39–N43)"
# ══ STEP109 I ══
echo; echo "== 109-I. the final redeploy and the one-block rule (N44–N45) =="
unbuilt109 I "the final redeploy and the one-block rule (N44–N45)"
# ══ STEP109 Z ══
echo; echo "== 109-10. what the rehearsal left behind, over 104's to 109's records alike (N46) =="
unbuilt109 Z "109-10: run alone, A13's and R18's lines, the sweeps, the end state, the static readings, RESULT (N46)"
