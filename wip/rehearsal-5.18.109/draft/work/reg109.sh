# ┄┄ (1) carried from S108H by key, its count the same on 5.18.109's script (274; MAP-rehearse §1 fact 3) ┄┄
qt109 vtail109 'main "$@"; exit $?' 1
qt109 inf109.okp '  ok    ' 1
qt109 inf109.notep '  note  ' 1
qt109 inf109.stopp '  STOP: ' 1
qt109 inf109.goev '  GO — evidence recorded, backup in ' 1
qt109 inf109.typedeploy '  Type DEPLOY to deploy ' 1
qt109 inf109.typerb '  Type ROLLBACK to put ' 1
qt109 inf109.mewait '  ME-CA1 waiting up to ' 1
qt109 inf109.nochg '  Nothing was changed. Send the log file.' 1
qt109 inf109.checkgo ' (check): GO — stage A holds. Send this LOG FILE back (not a copy of the terminal, and never the cash sheet).' 1
qt109 inf109.passed '): PASSED. Send this LOG FILE back (not a copy of the terminal, and never the cash sheet).' 2
qt109 inf109.notyet ' (after-only): NOT YET — ' 1
qt109 inf109.modeafter '--after-only) MODE="after";' 1
qt109 inf109.moderb '--rollback) MODE="rollback";' 1
qt109 inf109.modedeploy 'MODE="deploy";' 1
qt109 inf109.notconfw 'not confirmed' 2
qt109 inf109.unkopt 'unknown option: ' 1
qt109 inf109.mgg1ok 'MG-G1 the copy'\''s migration ledger holds 092 whole — its checksum ' 1
qt109 inf109.mgca1ok 'MG-CA1 092 on a fresh copy after the copy, still whole: in the migration ledger with its checksum ' 1
qt109 inf109.nsok ' quote_fees_enabled and connection_quote_full_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row — each place'\''s own value against the off values, the rule'\''s controls holding (an in-memory '\''1'\'' reads on in each place, off values read off)' 1
qt109 inf109.nsfnote ' K'\''s, Q'\''s and W.1'\''s switches as found — reported, never judged (root docs/77 §QF.15.3 QD10; LK-B1 and LK-CA1 keep them as found): ' 1
qt109 inf109.r7when 'since this run'\''s stage A' 1
qt109 inf109.r7call 'db_judge R7 "${DBS_A:-}" "$DBS_R" "since this run'\''s stage A" strict' 1
qt109 inf109.lkca2call 'lk_rows_judge LK-CA2 "$LK_ROWS_B" "$o" "across the copy"' 1
qt109 inf109.v1fail 'V1 the sign-in page on the public address → ' 1
qt109 inf109.rollhd '  ROLLING BACK — the public address must never redirect. Every switch kept — K, Q and W.1 as found, ' 1
qt109 inf109.v1stop 'rolled back (serves ' 1
qt109 inf109.lkrb1ok 'LK-RB1 every ladder key, in every place, reads after the rollback exactly as before it' 1
qt109 inf109.lkrb1v1 ' (V1'\''s automatic rollback: against the deploy'\''s LK-B1)' 1
qt109 inf109.saplans 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own): ' 2
qt109 inf109.satrue ' archived exactly true (ids ' 1
qt109 inf109.sag1none 'SA-G1 none of the ' 1
qt109 inf109.sag1zero 'SA-G1 no uCRM service plan reads archived exactly true' 1
qt109 inf109.a13line '  retry job       live ' 1
qt109 inf109.a13ok 'A13 the pin'\''s retry job — the live ' 1
qt109 inf109.a13no 'NO-GO: the pin'\''s retry job does not stop on Uganda, does not keep South Sudan exactly as it is, or costs master its lock on the live database — or the check could not be made:' 1
qt109 inf109.locksdrop 'locks=dropped' 2
qt109 inf109.r18sp 'R18 ' 6
qt109 inf109.r18ok 'R18 the installed retry job, on throwaway layouts: on Uganda it leaves ' 1
qt109 inf109.logw 'LOGW() { printf '\''2>&1 | ( umask 077; exec tee %s/%s-$(date -u +%%Y%%m%%dT%%H%%M%%SZ).log )'\'' "$OUT" "$1"; }' 1
qt109 inf109.aftercmd 'AFTER_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --after-only $(LOGW after)"' 1
qt109 inf109.rbcmd 'ROLLBACK_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --rollback $(LOGW rollback)"' 1
qt109 inf109.rdcmd 'REDEPLOY_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --redeploy $(LOGW redeploy)"' 1
qt109 inf109.acon1 'note "AC-ON1 OFF — not judged (agent-cc is off)"' 1
qt109 inf109.xlist '        $X = [' 1
qt109 inf109.nslist '        $NS = ['\''quote_fees_enabled'\'', '\''connection_quote_full_enabled'\''];' 1
qt109 inf109.nsflist '        $NSF = ['\''quoted_no_prices_enabled'\'', '\''connection_quote_enabled'\'', '\''ai_burst_merge_enabled'\''];' 1
qt109 inf109.dhcall 'bash "$REPO/scripts/deploy-hybrid.sh" 2>&1 | sed '\''s/^/     /'\''; RC=${PIPESTATUS[0]}' 1
qt109 inf109.dhcheck 'bash "$REPO/scripts/deploy-hybrid.sh" --check' 1
qt109 inf109.livecommit 'live_commit() { docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit"' 1
qt109 inf109.v1get 'http GET "$PLUGIN_BASE?page=customer_login" -L' 1
qt109 inf109.stamptouch '[ -f "$DEST/$rel" ] && touch -c "$DEST/$rel"' 1
qt109 inf109.redeploystate 'REDEPLOY=%s' 1
qt109 inf109.mig107sha 'MIG107_SHA="' 1
qt109 inf109.mig107md5 'MIG107_LAST_MD5="' 1
qt109 inf109.mig107sc 'MIG107_SC="' 1
qt109 pphpo109 'PERSONA_PHP="$(cat <<'\''PHP'\''' 1
qt109 pinst109 'persona_state "$BASE_ROOT" "$IN_CONTAINER"' 2
qt109 chkparts109 'CHK_PARTS="$PLUGIN/lib $PLUGIN/cron $PLUGIN/migrations $PLUGIN/profiles $PLUGIN/cron_starlink_block_retry.php $PLUGIN/tools/starlink_hardware.json $PLUGIN/cron_*.php $PLUGIN/run_worker.php $PLUGIN/$LOCK_TEST $PLUGIN/$MAIN"' 1
qt109 chkread109 'read -r -a CHK_PARTS_A <<< "$CHK_PARTS"' 1
qt109 chkbase109 '   && git -C "$REPO" archive "$BASELINE_COMMIT" "${CHK_PARTS_A[@]}" | tar --no-same-owner -xf - -C "$CHK_HOST/base" \' 1
qt109 chkmode109 '   && chmod -R a+rX "$CHK_HOST" \' 1
qt109 mg1a109 'MG-G1 the copy'\''s migration ledger holds 092 whole — its checksum ${MIG107_LAST_MD5:0:16}…, its _schema_checks row 5 of 5, its five objects as the pin'\''s 092 makes them — applied at ' 1
qt109 a14prev109 '; it began after $BASELINE_VERSION'\''s copy ($(utc_of "$PREV_COPY"))' 1
qt109 a14none109 'A14 no copy time of $BASELINE_VERSION'\''s deploy is recorded in ' 1
qt109 nsok109 ' quote_fees_enabled and connection_quote_full_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row — each place'\''s own value against the off values, the rule'\''s controls holding (an in-memory '\''1'\'' reads on in each place, off values read off)' 1
qt109 nsfnote109 '$c K'\''s, Q'\''s and W.1'\''s switches as found — reported, never judged (root docs/77 §QF.15.3 QD10; LK-B1 and LK-CA1 keep them as found): ' 1
qt109 nsfon109 '$(ns_say "$f") read on' 1
qt109 nsfkeys109 '$NSF = ['\''quoted_no_prices_enabled'\'', '\''connection_quote_enabled'\'', '\''ai_burst_merge_enabled'\''];' 1
qt109 nsread109 '$c the pin'\''s own readers over PluginConfig::read, as the jobs read them: FeeProducts::on (fees), FeeProducts::fullOn (full), FeeProducts::on over the store row first as the staff summary reads it (feesrow); K'\''s, Q'\''s and W.1'\''s QuoteInPlay::on, ConnectionQuote::on, BurstMerge::on — $(qf_kv "$o" nsread) (1 on, 0 off; a note)' 1
qt109 nsyes109 'NS-G1 the three YES settings, set per place, by key name (none acts while connection_quote_full_enabled is off): $( [ "$t" = "-" ] && echo "none set" || ns_say "$t")' 1
qt109 satxt109 'SA the settings text (bot_custom_instructions, trimmed; never the text, never a hash): ' 1
qt109 satxto109 'other) echo "not v10 as the workers read it — its sha256 prefix is not the recorded $SA_TXT_V10" ;;' 1
qt109 sarow109 '; the store row: ' 1
qt109 sarowo109 'other) echo "not v10" ;;' 1
qt109 satail109 '. v10 is $BASELINE_VERSION'\''s own, and $EXPECTED_VERSION'\''s full layout relies on its deferral to the code-built QUOTATION block — a note (root docs/77 §QF.15.3 QD17)' 1
qt109 saplans109 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own)' 2
qt109 sanoflag109 '; $nf with no archived flag at all' 2
qt109 saother109 'SA $ot uCRM SERVICE PLAN(S) CARRY archived IN A FORM OTHER THAN true OR false (IDS $(kv "$o" otherids)): ' 1
qt109 p4.bdl1 'NO-GO: the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. Nothing was changed. $PUTBACK_HAZARD' 1
qt109 p4.bdmv 'NO-GO (Q-G1): the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. Nothing was read and nothing was changed. $PUTBACK_HAZARD' 1
qt109 p4.bdrb 'the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. This command rolls back only a deploy the record shows, so it changes nothing here. $PUTBACK_HAZARD' 1
qt109 p4.mfl1 'NO-GO: the container'\''s record says $BASELINE_COMMIT, but the installed manifest says $EXPECTED_VERSION: a copy of $EXPECTED_VERSION that did not complete (a deploy that stopped part-way). Nothing was changed. $PUTBACK_HAZARD' 1
qt109 p4.putdep ' Put $BASELINE_VERSION back by hand first, with its own command, below — then run this script again, and send both logs:$PUTBACK_SHOW' 2
qt109 p4.putmv ' Put $BASELINE_VERSION back by hand first, with its own command, below — then run this again, and send both logs:$PUTBACK_SHOW' 1
qt109 p4.putrb ' Put $BASELINE_VERSION back by hand, with its own command, below — then run this command again, and send both logs:$PUTBACK_SHOW' 1
qt109 p4.rbnote 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt109 p4.pbword 'pb_word() { case "$1" in pin) printf "the pin'\''s" ;; base) printf "%s'\''s" "${BASELINE_COMMIT:0:7}" ;; neither) printf '\''neither (an edit by hand)'\'' ;; *) printf '\''not read'\'' ;; esac; }' 1
qt109 p4.pbkq 'kq="$( [ "$q" = "on" ] && echo "reads on" || echo "cannot be read")"' 1
qt109 p4.pbsaved '  It prints the line "  %s = 0" once it has saved; without that line take nothing as saved.' 1
qt109 p4.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt109 p4.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt109 p4.putcmd 'PUTBACK_CMD="( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) $(LOGW putback)"' 1
qt109 p4.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt109 p4.stopfmt 'printf '\''\n  STOP: %s\n'\'' "$*"' 1
qt109 p4.putshow 'PUTBACK_SHOW="$(printf '\''\n      %s'\'' "$PUTBACK_CMD")"' 1
qt109 p4.mgabs 'NO-GO (MG-G1): the book'\''s migration ledger has no 092 and the book none of its objects ($o), although $BASELINE_VERSION is live by its record, its manifest and its files (BR1): its code has not opened this book yet, and its runner applies 092 the first time it does. Open the plugin in uCRM once, then run this again. Nothing was changed. Send the log file' 1
qt109 p4.mgnot 'NO-GO (MG-G1): the book holds a 092 that is not whole ($o) — present with other bytes, or without its _schema_checks row 5 of 5, or with objects other than the pin'\''s 092 makes. The runner never re-runs a file it has recorded, so a deploy over it repairs nothing: where its table was not made, no Uganda customer gets an AI reply. Its repair is a separate step the owner authorises (root docs/76 §T.10, known limits), never this script. Nothing was changed. Send the log file' 1
qt109 p4.mgabslab '"mig092=0 cks=- sc=missing objects=0/5 objsql=none table=0 at=-")' 1
qt109 p4.mgabsa 'cih_drop "$sub"; stop "NO-GO (MG-G1): the book'\''s migration ledger has no 092' 1
qt109 p4.qfg2pair '(MG-G1:${MG_G1:-not-read})' 1
qt109 p4.qfg2trial '092-on-the-trial-copy(${QF_G2_MG:-unread})' 1
qt109 p4.nscasep '$(case ",$n," in *:p*|*:d*|*+p*|*+d*) printf '\''%s'\'' "WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). " ;; esac)' 1
qt109 p4.nscaps 'WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). ' 1
qt109 p4.nspdanc '$(case ",$n," in *:p*|*:d*|*+p*|*+d*) printf' 1
qt109 p4.nsb1p '$( [ "$c" = "NS-B1" ] && echo "; it was turned on during this run, after stage A")' 1
qt109 p4.nsdone 'done="$( [ "$c" = "NS-B1" ] && echo "Nothing was copied" || echo "Nothing was changed")"' 1
qt109 p4.nsctlno 'NO-GO ($c): NOT ESTABLISHED — THE SWITCH RULE'\''S CONTROLS DID NOT HOLD (nsctl=$(qf_kv "$o" nsctl))' 1
qt109 p4.nsctlanc '$v === '\''false'\'' || $v === '\''off'\'' || $v === '\''no'\''; };' 1
qt109 p4.lkheld '; a setting held by a config.json is a note, compared after the copy (LK-CA1)' 1
qt109 p4.lkdis 'file and store disagree on: %s; held by a config.json: ' 1
qt109 p4.lkb1line 'NO-GO (LK-B1): a ladder key changed during this run — the switch tool was run meanwhile; nothing was copied (${d:-the readings differ}; the hashes on the sheet). Send the log file' 1
qt109 p4.lkb1ok 'LK-B1 after DEPLOY, before the copy: every ladder key in the four places reads exactly as at LK-G1' 1
qt109 p4.wait6 'waiting 6 s (busy_timeout plus 1 s) after LK-B1 before the baselines' 1
qt109 p4.nsb1call 'ns_check NS-B1 "$o"' 1
qt109 p4.further '  Nothing further was done. Send the log file.' 1
qt109 p4.sanone 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own): $rows, none archived exactly true' 1
qt109 p4.sag1kp '$(printf '\''%s'\'' "$k" | sed '\''s/,/, #/g'\'')' 1
qt109 p4.sanr1 'SA THE uCRM SERVICE PLANS'\'' archived FLAGS WERE NOT READ AT STAGE A (' 1
qt109 p4.sanr2 'QL-G1'\''s raw read of service-plans?limit=500 through the plugin'\''s own client kept no rows: no quoting organization in force, or that client read nothing' 1
qt109 p4.satrue 'if ($r['\''archived'\''] === true) {' 1
qt109 p4.satv10a 'SA_TXT_V10="' 1
qt109 p4.sakitsa 'SA_KITS=' 1
qt109 p4.satxtv10 'v10) echo "v10 as the workers read it — its sha256 prefix is the recorded $SA_TXT_V10" ;;' 1
qt109 p4.sarowv10 'v10) echo "v10" ;;' 1
qt109 p4.saotherw 'uCRM SERVICE PLAN(S) CARRY archived IN A FORM OTHER THAN true OR false' 1
qt109 p4.n5tail ' — against reminder_hour (QF-N1); slow_jobs and max_cycle_s only where a [master] line is read, their positive control, else NOT-ESTABLISHED (root docs/77 §QF.15.3 QD19)' 1
qt109 p4.n5cont 'if (strpos($l, '\''] [master] '\'') === false) continue;' 1
qt109 p4.n5echo 'echo '\''durations='\'', $d === [] ? '\''-'\'' : implode('\'','\'', $d), '\'' reminders_last_run='\'', $rem, '\'' log='\'', $lr, '\'' master_lines='\'', $lr === '\''read'\'' ? $ml : '\''NOT-ESTABLISHED'\'',' 1
qt109 p4.n5echo2 ''\'' max_cycle_s='\'', (!$est || $max < 0) ? '\''NOT-ESTABLISHED'\'' : $max, '\'' slow_jobs='\'', $est ? $slow : '\''NOT-ESTABLISHED'\'';' 1
qt109 p4.katal 'if (($it['\''kind'\''] ?? '\'''\'') === '\''kit'\'' && in_array((string)($it['\''option'\''] ?? '\'''\''), ['\''standard'\'', '\''mini'\''], true) && $pn !== '\'''\'') $kits[ShopCatalogue::nameKey($pn)] = true;' 1
qt109 p5.serves 'the container serves ${LIVE_BEFORE:-?}, not $EXPECTED_PLUGIN_COMMIT' 1
qt109 p5.rbnothing 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt109 p5.lkrb1nj 'LK-RB1 not judged: this run rolled nothing back — the container already served $BASELINE_COMMIT ($BASELINE_VERSION) when it began' 1
qt109 p5.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt109 p5.lmrb1 ' entries'\'' new block once and its old block nowhere after the rollback — 5.18.105'\''s masked lines still in place under $BASELINE_VERSION, counted as blocks' 1
qt109 p5.rbps 'the assistant'\''s prompt is $BASELINE_VERSION'\''s, byte for byte, on this server'\''s own configuration — every conversation and the control ($PS_RB)' 1
qt109 p5.guard '  …     waiting %ss for the first requests on the code now installed' 1
qt109 p5.dhstop 'deploy-hybrid.sh stopped before it wrote the container'\''s record (' 1
qt109 p5.dhnoverify 'deploy did not verify (rc=$RC): the container'\''s record still names $BASELINE_COMMIT ($BASELINE_VERSION), so the copy itself did not complete — some installed files may already be $EXPECTED_VERSION'\''s, and the --rollback command, which rolls back only a deploy the record shows, refuses over them.' 1
qt109 p5.pbcmd '( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) ' 1
qt109 p5.further '  Nothing further was done. Send the log file.' 1
qt109 p5.mgwarn 'MG-CA1 migration.log holds $wl checksum WARNING line(s) for 092 — the copy'\''s own rewrite of the same bytes, which a boot read mid-write and passed over' 1
qt109 p5.mgwarnt ' checksum WARNING line(s) for 092 — the copy'\''s own rewrite of the same bytes, which a boot read mid-write and passed over' 1
qt109 p5.r1anchor '  if [ -n "$ok1" ] && [ -n "$ok2" ] && [ "$r1" = "ok" ]; then' 1
qt109 p5.naok 'NA-CA1 wa_no_ai reads the way the worker reads it, through the installed NoAiList on a fresh copy: ' 1
qt109 p5.sa1on '        $in[-1] = ['\''id'\'' => -1, '\''name'\'' => '\''p-1'\'', '\''price'\'' => 1, '\''archived'\'' => true];' 1
qt109 p5.sa2on '        $in[-2] = ['\''id'\'' => -2, '\''name'\'' => '\''p-2'\'', '\''price'\'' => 1, '\''archived'\'' => 1];' 1
qt109 p5.saw '  w="-1"; [ "$SA_ARCH" = "-" ] || w="-1,$SA_ARCH"' 1
qt109 p5.sactl1 'SA-CA1 the control did not hold: the planted row read archived true was not left out (' 1
qt109 p5.sactl2 'SA-CA1 the control did not hold: the planted row read archived 1 was left out (' 1
qt109 p5.sanot 'SA-CA1 the installed code does not leave out exactly the plans stage A read archived exactly true ($SA_ARCH, beside the planted control -1): ' 1
qt109 p5.saok 'SA-CA1 on stage A'\''s own rows of the uCRM service plans (' 1
qt109 p5.saokn 'each leave out exactly the ${SA_ARCH_N:-?} plan(s) stage A read archived exactly true' 1
qt109 p5.saokids ' (ids $SA_ARCH)' 1
qt109 p5.saokkeep ' and keep every other; the planted archived true row left out by both and the planted archived 1 kept by both (the controls)' 1
qt109 p5.sanone ': $rows, none archived exactly true' 1
qt109 p5.mgnotwhole 'MG-CA1 092 on a fresh copy after the copy is not whole (' 1
qt109 p5.nathrew 'NA-CA1 wa_no_ai does not read the way the worker reads it, through the installed NoAiList (' 1
qt109 p5.nathrewt '): probe 1 threw' 1
qt109 p5.lead '  NO UGANDA CUSTOMER GETS AN AI REPLY: THE ASSISTANT-OFF LIST (wa_no_ai, 5.18.107'\''S MIGRATION 092) CANNOT BE READ THE' 1
qt109 p5.failplain ' — send the log file (never the cash sheet); do not roll back on your own unless staff or customers are affected.' 1
qt109 p5.mgsay '  case "$NA_CA1_R|$NA_P1" in "bad|?"*) MG_SAY=na ;; esac' 1
qt109 p5.scchg ' a _schema_checks row changed ' 1
qt109 p5.qcrb2 'QC-RB2 counted after it, on a copy of the book, for the record only: ' 1
qt109 p5.v1notdone 'the automatic rollback did not complete — it did not verify (live=' 1
qt109 p5.v1nd2 '): $EXPECTED_VERSION may still serve, or some installed files may already be $BASELINE_VERSION'\''s, and the public address may still redirect.' 1
qt109 p5.lkb1 'LK-B1 after DEPLOY, before the copy: every ladder key in the four places reads exactly as at LK-G1, key by key and place by place (' 1
qt109 p5.wait6 '  …     waiting 6 s (busy_timeout plus 1 s) after LK-B1 before the baselines (root docs/74 §H.4.4)' 1
qt109 p5.qfg1b 'QF-G1 the baseline, read-only from the live book just before the copy: ' 1
qt109 p5.gave '  gave the $n installed file(s) this release changes or adds the time of this copy, ' 1
qt109 p5.copyat '  copy            at ' 1
qt109 p5.r19 ' — R19 judges from it' 1
qt109 p5.servesok 'container serves $LIVE_AFTER' 1
qt109 p5.lkca1 'LK-CA1 after the copy every ladder key, switch, record key and setting alike, reads in the four places exactly as at LK-B1 — the deploy kept every switch as found (' 1
qt109 p5.menopoll '; the deploy run makes no poll, and no full cycle may have begun yet: --after-only judges it; ' 1
qt109 p5.me2ai 'run_worker.php, which loads workers/AiReplyWorker.php and through it lib/DishNetAiBrain.php, both changed by $EXPECTED_VERSION' 1
qt109 p5.me2im 'cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by $EXPECTED_VERSION' 1
qt109 p5.lmca1 ' entries'\'' new block once and its old block nowhere — 5.18.105'\''s masked lines, which $EXPECTED_VERSION keeps byte for byte, in place, counted as blocks' 1
qt109 p5.lmsinks 'the sinks the masked lines write, records stamped 60 s or more after the copy and of them those holding a run of 9 or more digits (records/with-digits; a stamp that names no zone read in the plugin'\''s zone, $tz, and the reader'\''s control held: ' 1
qt109 p5.lmsinksno 'the sinks the masked lines write: NOT ESTABLISHED — the plugin'\''s zone could not be read or the reader'\''s control did not hold (zone ${tz:-not reported}): ' 1
qt109 p5.whlog 'webhook_log.json' 4
qt109 p5.zone 'return $z === null ? null : (new DateTime($v, $z))->getTimestamp();' 1
qt109 p5.rkey ''\''logged_at'\'', '\''when'\'', '\''received_at'\''] as $k) {' 1
qt109 p5.acca1 'AC-CA1 through the installed QuoteAgentCopy on a copy, its own vault read: on() reads ' 1
qt109 p5.acca2 'AC-CA2 on a copy of the book, through the installed code and $BASELINE_VERSION' 1
qt109 p5.r16 'R16 D3 the installed assistant builds exactly $BASELINE_VERSION' 1
qt109 p5.saafter 'SA-CA1 judges the archived plans'\'' skip in the deploy run, on stage A'\''s own rows of the uCRM service plans — no uCRM request of its own; --after-only reads none.' 1
qt109 p5.vnca4a 'VN-CA4 judges what the deploy wrote in the deploy run, against VN-G6'\''s baseline at the copy'\''s start, which only that run reads (root docs/77 §QF.15.3 QD8)' 1
qt109 p5.vnca4d 'VN-CA4 Part V after the copy, against VN-G6'\''s baseline at the copy'\''s start (' 1
qt109 p5.waitupto 'waiting up to' 1
qt109 p6.skip 'the container already serves $EXPECTED_PLUGIN_COMMIT — skipping the deploy, running the checks' 1
qt109 p6.chk '--check is stage A before a deploy, and the container already serves $EXPECTED_PLUGIN_COMMIT ($EXPECTED_VERSION) — run --after-only instead, its own command, alone:' 1
qt109 p6.then2 '                    Then, only once that line has printed, the second — Part Q'\''s switch, connection_quote_enabled,' 1
qt109 p6.full2no '                    The second, connection_quote_full_enabled, is not printed: Part Q'\''s switch does not read on.' 1
qt109 p6.feespromise '                    It prints the line \"  quote_fees_enabled = 1\" once it has saved; without that line take' 1
qt109 p6.fullpromise '                    It prints the line \"  connection_quote_full_enabled = 1\" once it has saved.' 1
qt109 p6.cmd.feeson 'QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt109 p6.cmd.fullon 'QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt109 p6.cmd.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt109 p6.cmd.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt109 p6.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt109 p6.dnr '                    both commands while both of Part QF'\''s switches read off. DO NOT RUN THE LINE BELOW FROM THIS LOG:' 1
qt109 p6.lkunr ''\'' unread='\'', $unread === [] ? '\''-'\'' : implode('\'','\'', $unread),' 1
qt109 p6.kqoff '[ "$(kv "$1" unread)" = "-" ] && printf '\''off'\'' || printf '\''unread'\''' 1
qt109 p6.offon '                    connection_quote_full_enabled on with quote_fees_enabled off is not a state set_config makes (it' 1
qt109 p6.lkao 'LK-AO the ladder'\''s keys changed since the deploy (${at:-?}): $(lk_diff "$m" "$(lk_map "$o")") — the operator'\''s steps; now: ' 1
qt109 p6.pbkq 'echo "reads on" || echo "cannot be read"' 1
qt109 p6.ac2 'AC-CA2 on a copy of the book, through the installed code and $BASELINE_VERSION'\''s, uCRM the pin'\''s recording fake and the pin'\''s fake relay on 127.0.0.1 — the copy first made unable to reach a live system (' 1
qt109 p7.me1 'ME-CA1' 37
qt109 p7.pass 'ME-CA1 PASS — each follow-up job started in a cycle that began after the copy and returned to master: ' 1
qt109 p7.clause 'errors master caught are not judged — master records duration_ms 0 or more for a job that threw, so a caught throw reads PASS here; no log of master'\''s is read (root docs/77 §QF.15.3 QD20)' 1
qt109 p7.fail1 'ME-CA1 FAIL —${v#fail} started after the copy and never returned to master (duration_ms -1), and a later cycle has begun (an entry at ' 1
qt109 p7.missed ' ran again between two reads of the poll (a newer last_run): the poll missed the window' 1
qt109 p7.ny 'ME-CA1 NOT YET — ' 2
qt109 p7.waitp '  wait  ' 1
qt109 p7.nocyc 'master did not start a new cycle within the poll'\''s bound:${v#nocycle} still read duration_ms -1' 1
qt109 p7.again '; run it again after ' 2
qt109 p7.nythen 'Then --after-only again, its own command, alone, with its own log:' 1
qt109 p7.unread 'ME-CA1 NOT ESTABLISHED — MASTER'\''S OWN RECORD COULD NOT BE READ FROM THE LIVE STORE (' 1
qt109 p7.me2unread 'ME-CA2 $j NOT ESTABLISHED — master'\''s own record could not be read (ME-CA1'\''s read: ' 1
qt109 p7.nocopy 'ME-CA1 NOT ESTABLISHED — THE COPY'\''S TIME IS NOT KNOWN (${cu:-unset}), SO MASTER'\''S OWN RECORD IS NOT READ AGAINST IT; ME-CA2 likewise; a note, which holds back nothing' 1
qt109 p7.lmnocopy '$c the copy'\''s time is not known (${cu:-unset}) — the logs since the copy are not counted' 1
qt109 p7.lmon 'c="$( [ "$MODE" = "after" ] && echo LM-ON || echo LM-CA2)"' 1
qt109 p7.me2fail 'ME-CA2 FAIL — $j ($why) started after the copy and never returned to master (duration_ms -1), and a later cycle has begun (an entry at ' 1
qt109 p7.whyai 'run_worker.php, which loads workers/AiReplyWorker.php and through it lib/DishNetAiBrain.php, both changed by $EXPECTED_VERSION' 1
qt109 p7.whyim 'cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by $EXPECTED_VERSION' 1
qt109 p7.me2run 'ME-CA2 $j ($why): running since ' 1
qt109 p7.me2runt ', no later cycle yet — FAIL-only, a note' 1
qt109 p7.me2ret 'ME-CA2 $j ($why): started after the copy and returned to master — ' 1
qt109 p7.me2before 'ME-CA2 $j ($why): not started since the copy — ' 1
qt109 p7.me2noent 'ME-CA2 $j ($why): no entry in master'\''s own record — not judged; a note' 1
qt109 p7.me2elif 'elif [ "$n" -gt "$l" ]; then bad "ME-CA2 FAIL' 1
qt109 rb8.capsun '$k COULD NOT BE READ' 1
qt109 rb8.prompt '  Type ROLLBACK to put %s (%s) back over live %s — %s; nothing written, every switch of the sales follow-up kept as it is — anything else to stop: ' 1
qt109 rb8.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt109 rb8.yesctl 'nyes=*" ctl=0 "*)' 1
qt109 rb8.yescq 'if ((int)$r['\''cq'\''] === 1) { $n++; $cv[(int)$r['\''conversation_id'\'']] = 1; }' 1
qt109 rb8.unread '[ "$(kv "$1" unread)" = "-" ] && printf '\''off'\'' || printf '\''unread'\''' 1
qt109 rb8.satxtcall 'RB_PRE_TXT="$(kv "$(qf_php sa "$sub/code" "$sub" "$SA_TXT_V10")" txt)"' 1
qt109 rb8.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt109 rb8.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt109 rb8.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt109 rb8.feeson 'QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt109 rb8.fullon 'QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt109 rb8.putback 'PUTBACK_CMD="( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) $(LOGW putback)"' 1
qt109 rb8.lmrb1 'LM-RB1 the installed files hold each of the ' 1
qt109 rb8.rbps 'RB the assistant'\''s prompt is $BASELINE_VERSION'\''s, byte for byte, on this server'\''s own configuration — every conversation and the control ($PS_RB)' 1
qt109 rb8.rbacross 'across the rollback' 10
qt109 rb8.rbcall 'db_judge RB "${DBS_A:-}" "$DBS_RB" "across the rollback" strict' 1
qt109 rb8.rbnoth 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt109 rb8.lkrb1nj 'LK-RB1 not judged: this run rolled nothing back — the container already served $BASELINE_COMMIT ($BASELINE_VERSION) when it began' 1
qt109 rb8.notver 'the rollback did not verify (live=$(live_commit)). ' 1
qt109 rb8.notverstop 'stop "the rollback did not verify (live=$(live_commit)). $PUTBACK_HAZARD$(pb_para rb) Put $BASELINE_VERSION back by hand, with its own command:$PUTBACK_SHOW"' 1
qt109 rb8.nfd '  Nothing further was done. Send the log file.' 1
qt109 rb8.pbtoolline 'tools/set_config.php installed now, by sha256 on the host against the pin'\''"'\''"'\''s and %s'\''"'\''"'\''s: %s.' 1
qt109 rb8.nspd 'WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). ' 1
qt109 rb8.bhdr 'B. The rollback: the documented deploy of ' 1
qt109 p8.thenq 'Then, only once that line has printed, the second — Part Q'\''s switch, connection_quote_enabled,' 1
qt109 p8.feeson '--key quote_fees_enabled --value 1' 1
qt109 p8.fullon '--key connection_quote_full_enabled --value 1' 1
qt109 p8.fulloff '--key connection_quote_full_enabled --value 0' 1
qt109 p8.feesoff '--key quote_fees_enabled --value 0' 1
qt109 p8.feeson1 '  quote_fees_enabled = 1' 1
qt109 p8.fullon1 '  connection_quote_full_enabled = 1' 1
qt109 p8.acca2 'AC-CA2 on a copy of the book, through the installed code and ' 1
qt109 p8.r16 'R16 D3 the installed assistant builds exactly ' 1
qt109 p8.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt109 p8.ctr 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt109 p8.inc 'IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"' 1
qt109 p8.asgfeeson '  QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt109 p8.asgfullon '  QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt109 p8.asgfulloff '  QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt109 p8.asgfeesoff '  QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
# ┄┄ (2) re-counted on 5.18.109's script (20): the registered count S108H gave is kept in the comment, the new one measured ┄┄
qt109 inf109.failp '  FAIL  ' 3   # S108H 2
qt109 inf109.failedw ' FAILED' 18   # S108H 17
qt109 inf109.nsg1 'NS-G1' 52   # S108H 50
qt109 inf109.nsb1 'NS-B1' 28   # S108H 25
qt109 inf109.nsb1tail ', read again after DEPLOY, before the copy' 2   # S108H 1
qt109 inf109.r7id 'R7' 59   # S108H 41
qt109 inf109.dbthe ' the database ' 20   # S108H 19
qt109 inf109.lkca2 'LK-CA2' 25   # S108H 21
qt109 inf109.scunch ' every _schema_checks row unchanged ' 2   # S108H 1
qt109 inf109.acrosscopy 'across the copy' 5   # S108H 4
qt109 noneset109 'echo "none set"' 2   # S108H 1
qt109 p4.nsb1t '; it was turned on during this run, after stage A' 2   # S108H 1
qt109 p5.scsep ' → ' 109   # S108H 105
qt109 p5.nottaken 'not taken' 7   # S108H 3
qt109 p5.mgca2 'MG-CA2' 39   # S108H 3
qt109 p5.kmg 'MG_G1=' 6   # S108H 2
qt109 p7.me2 'ME-CA2' 25   # S108H 24
qt109 rb8.nsnogo 'NO-GO ($c): $(ns_say "$n") reads on (p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s the store row; no value is read out). ' 2   # S108H 1
qt109 p8.pereads 'scripts/part-e-readings.sh' 14   # S108H 10
qt109 p8.aicheck 'scripts/dnb-ai-check.sh' 7   # S108H 6
# ┄┄ (3) registered at 0 by S108H and present now (6): 5.18.109 revives 5.18.107's machinery (MG_G1=, MG_CA2_SEEN= are written again) — inverted ┄┄
qt109 p4.mgg1w 'printf '\''MG_G1=%s' 1   # S108H 0: inverted
qt109 p4.mgca2w 'printf '\''MG_CA2_SEEN=' 4   # S108H 0: inverted
qt109 p5.afterwait 'after a wait of' 1   # S108H 0: inverted
qt109 p5.kmc 'MG_CA2_SEEN=' 11   # S108H 0: inverted
qt109 p8.wmg1 'printf '\''MG_G1=%s' 1   # S108H 0: inverted
qt109 p8.wmgca2 'MG_CA2_SEEN' 14   # S108H 0: inverted
# ┄┄ (4) registered at 0 by S108H and still 0 (7): absences kept ┄┄
qt109 inf109.rb125 'RB107 waiting 125 s' 0
qt109 neg092109 'negative control (092)' 0
qt109 p4.notv9 'NOT v9' 0
qt109 p5.kbd 'BD_A=' 0
qt109 p7.cj107 'caught errors judged from plugin.log' 0
qt109 rb8.applied '092 already in the copy'\''s ledger, applied by an earlier deploy' 0
qt109 p8.wbda 'printf '\''BD_A=%s' 0
# ┄┄ (5) 5.18.109's own texts read by the guards, the runners, the hooks, 109-pre and reset109 (build step 1); each counted on the script ┄┄
qt109 tag109.prompt '  Type NOTAGGED or LISTED (anything else stops here, with nothing changed): ' 1
qt109 tag109.q 'Type NOTAGGED if no client in uCRM carries the "No Auto Reply" tag.' 1
qt109 tag109.ok 'FW-G1 (e) attested ' 1
qt109 tag109.decl 'FW-G1 (e) declined at ' 1
qt109 tag109.nogo 'NO-GO (FW-G1 e): the ' 1
qt109 tag109.drain 'while [ "$n" -lt 999 ] && IFS= read -r -s -n 1 -t 0.2 x 2>/dev/null </dev/tty; do n=$((n + 1)); done' 1
qt109 tag109.state 'printf '\''FW_TAG=%s\nFW_B=%s\nFW_WHP=%s\nFW_KITP=%s\nFW_FEEP=%s\nFW_KITPL=%s\n'\''' 1
qt109 inf109.will '  The deploy itself, when you choose to run it — its own command, alone; it runs stage A again, then asks the \"No Auto Reply\" question (FW-G1 e: type NOTAGGED, or LISTED), then asks you to type DEPLOY:' 1
qt109 v109.p093a '): PASSED — 093 NOT WHOLE: every other check passed, and ' 1
qt109 v109.p093b ' of migration 093'\''s failed (the lead above).' 1
qt109 v109.dnrb '  DO NOT ROLL BACK FOR THIS — nothing reads 093; ' 1
qt109 v109.dnrbt '; send the log file (not a copy of the terminal, and never the cash sheet).' 1
qt109 v109.ny093 ' of its checks failed (the lead above). DO NOT ROLL BACK FOR THIS — nothing reads 093; ' 1
qt109 mg9.whyb 'a rollback cannot repair it and would block every redeploy until its repair' 1
qt109 mg9.whyu 'whether a boot has applied 093 is not established — not yet applied, the runner applies it at the next boot under either release; applied and not whole, a rollback cannot repair it and every redeploy refuses until its repair; --after-only reads it again' 1
qt109 mg9.whyr 'whether it is whole is not established — if it is not, a rollback cannot repair it and every redeploy refuses until its repair; --after-only reads it again' 1
qt109 mg9.whyw 'MG093_WHY="the runner applies it at the next boot under either release; --after-only reads it again"' 1
qt109 mg9.state 'printf '\''MG_G1=%s\nQF_COPY_UNIX=%s\n'\''' 1
qt109 inf109.nocopy 'Nothing was copied' 6
qt109 inf109.rbhdr 'B. Before ROLLBACK: the ladder, the switches of Parts QF, E, V and U and the tax texts as they stand (LK-RB0, RB109; read-only — the rollback writes nothing and keeps every switch; root docs/81 §R.6 RD19)' 1
qt109 inf109.rolltail ''\''s own; quote_fees_enabled and connection_quote_full_enabled read off from stage A to the copy (NS-G1, NS-B1), and Parts E, V and U'\''s three switches (EVU-G1, EVU-B1): this run placed no Part QF quotation and put none of Parts E, V and U in force' 1
qt109 inf109.v1stop2 '); RB109 above reads the put-back — every switch of the sales follow-up kept as it was, nothing written, 5.18.105'\''s masked lines still masked under ' 1
qt109 inf109.dbjcolon ': the migration ledger $( [ "$mg" = "applied" ] && echo "' 1
qt109 inf109.dbjsame 'its last row the same (' 1
qt109 inf109.dbjapp 'moved by exactly 093, applied at a boot (' 1
qt109 inf109.mg1abs 'MG-G1 the copy'\''s migration ledger has no 093, and the book none of its objects and no column (' 1
qt109 inf109.mg1pre 'MG-G1 the copy'\''s migration ledger holds 093 whole — its checksum ${MIG109_LAST_MD5:0:16}…, its _schema_checks row ${MIG109_SC##*:} of ${MIG109_SC##*:}, its five objects and its column as the pin'\''s 093 makes them, no row after it — a redeploy after a rollback: no boot applies it again' 1
qt109 inf109.qfg2a 'QF-G2 on a copy, 089 → 090 → 091 → 092 → 093 through the pin'\''s MigrationRunner: 093 ' 1
qt109 inf109.neg093 '  negative control (093) ' 1
qt109 inf109.evuok 'existing_customer_enabled, winback_ended_enabled and customer_standing_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row' 1
qt109 inf109.evun1 'EVU-N1 the other five new keys — Part E'\''s four settings and O15'\''s ai_plan_exclude_ids — reported, never judged (root docs/81 §R.6 RD8; LK-B1 and LK-CA1 keep them as found): ' 1
qt109 inf109.wbnone 'WB-N1 win-back today, on QF-G1'\''s copy (read-only; counts only): ' 1
qt109 inf109.fwa 'FW-G1 (a) the three tax texts as the workers read them: ' 2
qt109 inf109.fwn1on 'FW-N1 FOLLOWUP_ENABLED AND FOLLOWUP_AUTO_SEND READ ON AS THE WORKERS READ THEM: ' 1
qt109 inf109.fwoff 'FW-G1 THE SUPPORT PRODUCT PART FW WITHHOLDS IS NOT KEPT OFF THE FORMS (above)' 1
qt109 inf109.a10 'A10 D3 the pin'\''s assistant builds exactly $BASELINE_VERSION'\''s prompt with Part FW'\''s two declared Uganda wordings put in' 1
qt109 pstate109 'persona_state() {   # persona_state BASE_ROOT OTHER_ROOT [FIXTURE] — the comparison (PERSONA_SIGNATURE'\''s form)' 1
qt109 pexa109 '  a="$(docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$1" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "" "${3:-}" "$FW_PROMPT_SHA" 2>/dev/null </dev/null)"' 1
qt109 pexb109 '  docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$2" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "$a" "" "" 2>/dev/null </dev/null || echo "?"' 1
qt109 pa10109 '  PS_A="$(persona_state "$BASE_ROOT" "$PIN_ROOT" "$PIN_ROOT/$FW_PROMPT")"' 1
qt109 pr16109 'PS_R="$(persona_state "$BASE_ROOT" "$IN_CONTAINER" "$PIN_ROOT/$FW_PROMPT")"' 1
qt109 prb109 'PS_RB="$(persona_state "$BASE_ROOT" "$IN_CONTAINER")"' 1
qt109 chkpin109 '   && git -C "$REPO" archive "$EXPECTED_PLUGIN_COMMIT" "${CHK_PARTS_A[@]}" "$PLUGIN/$AP_TEST" "$PLUGIN/$LEGAL_TEST" "$PLUGIN/$FW_PROMPT" | tar --no-same-owner -xf - -C "$CHK_HOST/pin" \' 1
qt109 fwprompt109 'FW_PROMPT="tests/fixtures/fw_prompt.php"; FW_PROMPT_SHA="' 1
qt109 phpheredoc109 $'\nPHP\n)"' 41
qt109 inf109.evulist '        $EVU = ['\''existing_customer_enabled'\'', '\''winback_ended_enabled'\'', '\''customer_standing_enabled'\''];' 1
qt109 inf109.evug1 'EVU-G1' 48
qt109 inf109.qfg2b 'applied, ok, its own migration.log OK with its $MIG109_STMTS statements' 1
qt109 inf109.fwbw '$n product(s) in uCRM bear the name of the support product Part FW withholds, $a of them archived exactly true' 1
qt109 inf109.fwkw 'kept off the forms: $kh of $kt hidden on the uCRM catalogue screen' 1
qt109 inf109.fwcw 'the standard quotation records in force: $s0 — $s1 carrying a kit, $s2 the kit'\''s one-time fee, $s3 the withheld support product' 1
qt109 inf109.fwyw 'the hardware list (kyc_devices, $y3 row(s)): $y0 named like the withheld support product — $y1 active as includes/api/api_retailer.php reads them, $y2 as api/index.php reads them (a missing is_active counts)' 1
qt109 inf109.fwn1off 'FW-N1 followup_enabled reads off as the workers read it (PluginConfig::read, cron/followup_run.php'\''s rule): no enquiry follow-up is drafted or sent while it stays off — ' 1
qt109 inf109.fwn1draft 'FW-N1 followup_enabled on and followup_auto_send off as the workers read them: ' 1
qt109 inf109.fwt 'about 300 enquiry follow-ups a month that the old wording closed as escalated become due again from the copy' 1
qt109 inf109.wbcw '$c claim(s) (WB<service id>) in the last 45 days, the most the maintenance job keeps ($ca in all)' 1
qt109 sacall109 '  sa_stage "$sub"   # ' 1
qt109 fwcall109 '  fw_stage "$sub"   # ' 1
