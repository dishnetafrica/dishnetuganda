Part 7 (design §F steps 7–10), returned read-only: no file was written. Exactly two edits were made to the syntax-checked draft. A typed I4 line number in 8c's description was removed, and an output literal "5.18.107" in the 8j RH-NOTE became $BV108.
- Transcription check: sha256 of `content` with no final newline is d579b454c475a60422b14cacbb4c71a9a18d547ff213b19aeb7df88e58d38588 (558 lines). With one newline appended it is df670047dabe6c93ad9e8a00983e7bc66268deda7771cf9cc9d9c7feac60ca12. The sha256 of `texts` plus a final newline is 882cb923ef022eca66d98e1d33dc9fb1a9ea3910a314b664d55062916f141223 (70 lines). A mismatch means my copy differs from the checked draft.

Checks run, in memory only:
- `bash -n` passes on the final text.
- Every registered text was counted in I4 with python. All counts are 1, except saved0, saved1 and then (2 each), rbacross (10) and applied (0).
- The 70 keys were loaded beside the texts of parts 1–3: 107 keys before, 177 after, no collision, no repeated text. The part's code contains no qt108 line.
- rbcmd108 matches bash's own eval of I4's assignments for QF_FULL_OFF_CMD, QF_FEES_REPAIR_CMD, QF_RESTORE_CMD, PUTBACK_CMD and AFTER_CMD.
- This was pending, now done: the renderers were compared with the script's own lines, expanded by its own kv, rb_qf_at, rb_qw_say, ns_say and rb_qf_caps. All SAME:
  - rbcapsln108 pre, for on:k+s/on:k+s, on:p+k+s/on:k+s, off/on:k+s and unread/unread;
  - rbcapsln108 post, for on:k+s/on:k+s and off/on:p;
  - rbask108; qwint; qwcaps; yesn (with an unparsed clause); yesind.
- rbyes108 round-trips rbyesln108 and rbyesind108.
- There are no typed commits, hashes or file counts. The only hex string is the fake prefix "000000000000" in the rb8qwsha weakened copy.

Helpers defined (all new names, none redefined): rbpf108, rbunq108, rbcmd108, rbcmdx108, rbcaps108, rbcapsln108, rbask108, rbbefore108, rbafter108, rbln108, rbyes108, rbyesln108, rbyesind108, rbkmap108, rbkmoved108, rblb108.

Variables left for part 8:
- RBYP108, RBUP108, OWN108, CT108, MST108, PSRB108, SAV108.
- EXFULLOFF108, EXFEESOFF108, EXFEESON108, EXFULLON108, EXFULLREP108, EXFEESREP108, EXRST108, EXPB108.
- QWI108, QWX108, QWXL108, QWO108, QWV108, QWSAV108, QWPAT108.
- TWRST108, TWSW108, TWVER108, OWNT108, NYT108.
- F6B_108, U6B_108, F8F_108, E8F_108, SECD108, RBP108, YHK0_108.

Weakened copies (anchor key, then mutant name; each anchor a registered text of count 1):
- rb8pdpre / rb8.pdprew (c8d-pd)
- rb8unread / rb8.unread (c8e-unread)
- rb8qwsha / rb8.qwcall (c8f-sha)
- rb8sav / rb8.satxtcall (c8g-v10)
- rb8yesctl / rb8.yesctl (c8h-ctl; also c8h-base, only when 8a reads INDETERMINATE)
- rb8yescq / rb8.yescq (c8h-cq)
- rb8redep / rb8.redepw (c6b-redep)
- rb8pdpost / rb8.pdpostw (c8l-pd)

Texts the code uses literally, because they are not in DEPLOY108, each asserted in its own file instead:
- QWSAV108: counted in scripts/qf-wording-switch-on.sh.
- TWRST108, TWSW108 and TWVER108: counted in qf-wording-restore.sh.
- OWNT108 and NYT108: counted in Git at B108F and P108F.
- set_config's success lines ("  KEY = VALUE").

Exit asserted in 108-8zz: B108 ($BV108) serving, installed108 0, Part QF "0" in k and s, K/Q/W.1 "1", the texts QFS108 in k and s, ledger "mig092=1 wa_no_ai=table", nothing kept, nskept 0, LEFT108 none, no kept wording copy.

OPEN QUESTIONS
- The script and the map disagree on 8e, and the script is right, so 8e is run on the off pair. I4's rb_kq answers "on" for a switch some place reads on (case ",$(kv "$1" ns)," in *",$2:"*) printf 'on') BEFORE it tests the unread place. With both switches '1' in k and s, an undecodable <data>/config.json changes nothing rb_pre108 prints, and the weakened copy would not be caught. So 8e runs after 8a, on the off pair, not beside 8b and 8d as design §F step 7 orders. Confirm the design should follow.
- A refusal's exit status cannot be observed (the map says exit 1 for 8k1, 8k2 and 6d'). Every printed set_config, repair or restore line ends in '| ( umask 077; exec tee … )', so its status is tee's, 0, whatever the tool did. The cases read refusals from the tool's own words and from k, s, p and d unchanged (rbkmap108), and assert rc 0. Confirm that is the reading wanted.
- Step 7's order differs from design §F in two more places. First, 8f's reader control (the rb8qwsha copy comparing with a prefix no text has) and 8g both run on 8a's state, before the wording is saved; the 'other' reading there is the copy's, not a live save's. Second, 8i is asserted once at the end, over every rb_pre108 read in steps 7–10 (RBP108), not after 8h. Confirm.
- 8b checks its two printed commands against the script's own assignments rendered with the sandbox's values (rbcmd108), not against 6d's own variables, whose names in part 6 I do not know. If part 6 exports its printed lines, a direct equality could be added.
- 8j's no-wait check compares the typed rollback's duration with the declined rollback that ended step 7, and requires the difference to be under 125 s. It does not require an absolute 125 s, because stage A's own time would otherwise count. Map-mechanics only says no RB 125 s wait since QD15. Confirm the relative form.
- 8g's anchor is the call site (rb8.satxtcall), so no SA_TXT_V10 value is typed. The weakened copy compares with ${TX107:0:12}, and the expected note names the script's recorded prefix (SAV108, read with sv108 SA_TXT_V10), because the note prints $SA_TXT_V10, not the copy's argument. This assumes the settings text at 8a is still the RH107SECRET- text whose sha is TX107, which 8a's 'not v10 (other)' note supports. The same call-site choice applies to 8f's control (rb8.qwcall).
- 8h's put-back order, and one assertion beyond build-notes. cq_back runs first and is asserted since=moved, because setk108 wrote the store row after the plant and bookdig covers the store row. setk108_undo then asserts since_k=as-planted and since_s=already. Build-notes name only setk108_undo's since_s=already as the exception; cq_back's 'moved' is my addition. Confirm with rh108-seed's semantics.
- If 8a reads INDETERMINATE, a measuring weakened copy (c8h-base, the rb8yesctl anchor) is run on the same state to read the base count of replies whose time does not parse, which the INDETERMINATE line does not print. It is a measuring copy, not a production reading, and it is one extra mutant run. Confirm that is allowed under §B.10 (no case re-run).
- 8h's control moves the rehearsal clock forward by 3700 s (clkfwd107), never back, for the rest of the run. Parts after this one start from that offset. Confirm no later part assumes the earlier clock.
- 6e's --after-only is expected PASSED with quote_fees_enabled on and connection_quote_full_enabled off, as map-cases says. No run has shown that R16 and AC-CA2 pass in that half-on state.
- 8o expects the stop text to read 'live=$B108'. That rests on the .rbfail108 hook's one-shot 0000000 being used up by the verify read, so that the stop's own $(live_commit) reads the real commit (map-mechanics H7). If the hook answers the stop's read instead, the text would say live=0000000.
- These texts are not in DEPLOY108, so they cannot be registered with an I4 count: qf-wording-switch-on.sh's '== saved …', qf-wording-restore.sh's three, set_config's refusal at B108F and its order rule at P108F, and the '  KEY = VALUE' success lines. Each is asserted in its own file instead (grep -c in the tool, or git show at B108F and P108F). Should the registry gain a second, per-file kind?
- 8k1-0 reads '$P/tools/set_config.php' from Git, assuming $P is the plugin folder's path relative to the repository. The 108-8-0 check asserts that the script's PLUGIN equals $P.
- 8e's FAIL lines before the question are recorded in an RH-NOTE, not foretold (design §B.14). If a FAIL line should be ruled out, that needs a reading I could not make without running.
- Carried over from part 3, not this part's to fix: part 3 notes $RECS/dnb-5.18.107 but does not link it, although build-notes said it would be linked.
