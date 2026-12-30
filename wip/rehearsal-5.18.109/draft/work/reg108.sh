qt108 vtail108 'main "$@"; exit $?' 1
qt108 inf108.okp '  ok    ' 1
qt108 inf108.notep '  note  ' 1
qt108 inf108.failp '  FAIL  ' 2
qt108 inf108.stopp '  STOP: ' 1
qt108 inf108.goev '  GO — evidence recorded, backup in ' 1
qt108 inf108.typedeploy '  Type DEPLOY to deploy ' 1
qt108 inf108.typerb '  Type ROLLBACK to put ' 1
qt108 inf108.mewait '  ME-CA1 waiting up to ' 1
qt108 inf108.nochg '  Nothing was changed. Send the log file.' 1
qt108 inf108.checkgo ' (check): GO — stage A holds. Send this LOG FILE back (not a copy of the terminal, and never the cash sheet).' 1
qt108 inf108.passed '): PASSED. Send this LOG FILE back (not a copy of the terminal, and never the cash sheet).' 2
qt108 inf108.notyet ' (after-only): NOT YET — ' 1
qt108 inf108.failedw ' FAILED' 17
qt108 inf108.modeafter '--after-only) MODE="after";' 1
qt108 inf108.moderb '--rollback) MODE="rollback";' 1
qt108 inf108.modedeploy 'MODE="deploy";' 1
qt108 inf108.notconfw 'not confirmed' 2
qt108 inf108.unkopt 'unknown option: ' 1
qt108 inf108.mgg1ok 'MG-G1 the copy'\''s migration ledger holds 092 whole — its checksum ' 1
qt108 inf108.mgca1ok 'MG-CA1 092 on a fresh copy after the copy, still whole: in the migration ledger with its checksum ' 1
qt108 inf108.nsg1 'NS-G1' 50
qt108 inf108.nsb1 'NS-B1' 25
qt108 inf108.nsok ' quote_fees_enabled and connection_quote_full_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row — each place'\''s own value against the off values, the rule'\''s controls holding (an in-memory '\''1'\'' reads on in each place, off values read off)' 1
qt108 inf108.nsb1tail ', read again after DEPLOY, before the copy' 1
qt108 inf108.nsfnote ' K'\''s, Q'\''s and W.1'\''s switches as found — reported, never judged (root docs/77 §QF.15.3 QD10; LK-B1 and LK-CA1 keep them as found): ' 1
qt108 inf108.r7id 'R7' 41
qt108 inf108.dbthe ' the database ' 19
qt108 inf108.r7when 'since this run'\''s stage A' 1
qt108 inf108.dbjok ': the migration ledger its last row the same (' 1
qt108 inf108.r7call 'db_judge R7 "${DBS_A:-}" "$DBS_R" "since this run'\''s stage A" strict' 1
qt108 inf108.lkca2 'LK-CA2' 21
qt108 inf108.scunch ' every _schema_checks row unchanged ' 1
qt108 inf108.acrosscopy 'across the copy' 4
qt108 inf108.lkca2call 'lk_rows_judge LK-CA2 "$LK_ROWS_B" "$o" "across the copy"' 1
qt108 inf108.v1fail 'V1 the sign-in page on the public address → ' 1
qt108 inf108.rollhd '  ROLLING BACK — the public address must never redirect. Every switch kept — K, Q and W.1 as found, ' 1
qt108 inf108.rolltail ''\''s own; quote_fees_enabled and connection_quote_full_enabled read off from stage A to the copy (NS-G1, NS-B1): this run placed no Part QF quotation' 1
qt108 inf108.v1stop 'rolled back (serves ' 1
qt108 inf108.v1stop2 '); RB108 above reads the put-back — every switch of the sales follow-up kept as it was, nothing written, 5.18.105'\''s masked lines still masked under ' 1
qt108 inf108.rbhdr 'B. Before ROLLBACK: the ladder, Part QF'\''s switches and texts as they stand (LK-RB0, RB108; read-only — the rollback writes nothing and keeps every switch; root docs/77 §QF.15.3 QD14)' 1
qt108 inf108.lkrb1ok 'LK-RB1 every ladder key, in every place, reads after the rollback exactly as before it' 1
qt108 inf108.lkrb1v1 ' (V1'\''s automatic rollback: against the deploy'\''s LK-B1)' 1
qt108 inf108.rb125 'RB107 waiting 125 s' 0
qt108 inf108.saplans 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own): ' 2
qt108 inf108.satrue ' archived exactly true (ids ' 1
qt108 inf108.sag1none 'SA-G1 none of the ' 1
qt108 inf108.sag1zero 'SA-G1 no uCRM service plan reads archived exactly true' 1
qt108 inf108.a13line '  retry job       live ' 1
qt108 inf108.a13ok 'A13 the pin'\''s retry job — the live ' 1
qt108 inf108.a13no 'NO-GO: the pin'\''s retry job does not stop on Uganda, does not keep South Sudan exactly as it is, or costs master its lock on the live database — or the check could not be made:' 1
qt108 inf108.locksdrop 'locks=dropped' 2
qt108 inf108.r18sp 'R18 ' 6
qt108 inf108.r18ok 'R18 the installed retry job, on throwaway layouts: on Uganda it leaves ' 1
qt108 inf108.logw 'LOGW() { printf '\''2>&1 | ( umask 077; exec tee %s/%s-$(date -u +%%Y%%m%%dT%%H%%M%%SZ).log )'\'' "$OUT" "$1"; }' 1
qt108 inf108.aftercmd 'AFTER_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --after-only $(LOGW after)"' 1
qt108 inf108.rbcmd 'ROLLBACK_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --rollback $(LOGW rollback)"' 1
qt108 inf108.rdcmd 'REDEPLOY_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --redeploy $(LOGW redeploy)"' 1
qt108 inf108.acon1 'note "AC-ON1 OFF — not judged (agent-cc is off)"' 1
qt108 inf108.xlist '        $X = [' 1
qt108 inf108.nslist '        $NS = ['\''quote_fees_enabled'\'', '\''connection_quote_full_enabled'\''];' 1
qt108 inf108.nsflist '        $NSF = ['\''quoted_no_prices_enabled'\'', '\''connection_quote_enabled'\'', '\''ai_burst_merge_enabled'\''];' 1
qt108 inf108.dhcall 'bash "$REPO/scripts/deploy-hybrid.sh" 2>&1 | sed '\''s/^/     /'\''; RC=${PIPESTATUS[0]}' 1
qt108 inf108.dhcheck 'bash "$REPO/scripts/deploy-hybrid.sh" --check' 1
qt108 inf108.livecommit 'live_commit() { docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit"' 1
qt108 inf108.v1get 'http GET "$PLUGIN_BASE?page=customer_login" -L' 1
qt108 inf108.stamptouch '[ -f "$DEST/$rel" ] && touch -c "$DEST/$rel"' 1
qt108 inf108.redeploystate 'REDEPLOY=%s' 1
qt108 inf108.mig107sha 'MIG107_SHA="' 1
qt108 inf108.mig107md5 'MIG107_LAST_MD5="' 1
qt108 inf108.mig107sc 'MIG107_SC="' 1
qt108 pphpo108 'PERSONA_PHP="$(cat <<'\''PHP'\''' 1
qt108 phpend108 $'\nPHP\n)"\npersona_state() {' 1
qt108 pstate108 'persona_state() {   # persona_state BASE_ROOT OTHER_ROOT — the comparison (PERSONA_SIGNATURE'\''s form)' 1
qt108 pexa108 '  a="$(docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$1" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "" 2>/dev/null </dev/null)"' 1
qt108 pexb108 '  docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$2" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "$a" 2>/dev/null </dev/null || echo "?"' 1
qt108 pa10108 '  PS_A="$(persona_state "$BASE_ROOT" "$PIN_ROOT")"' 1
qt108 pinst108 'persona_state "$BASE_ROOT" "$IN_CONTAINER"' 2
qt108 chkparts108 'CHK_PARTS="$PLUGIN/lib $PLUGIN/cron $PLUGIN/migrations $PLUGIN/profiles $PLUGIN/cron_starlink_block_retry.php $PLUGIN/tools/starlink_hardware.json $PLUGIN/cron_*.php $PLUGIN/run_worker.php $PLUGIN/$LOCK_TEST $PLUGIN/$MAIN"' 1
qt108 chkread108 'read -r -a CHK_PARTS_A <<< "$CHK_PARTS"' 1
qt108 chkpin108 '   && git -C "$REPO" archive "$EXPECTED_PLUGIN_COMMIT" "${CHK_PARTS_A[@]}" "$PLUGIN/$AP_TEST" "$PLUGIN/$LEGAL_TEST" | tar --no-same-owner -xf - -C "$CHK_HOST/pin" \' 1
qt108 chkbase108 '   && git -C "$REPO" archive "$BASELINE_COMMIT" "${CHK_PARTS_A[@]}" | tar --no-same-owner -xf - -C "$CHK_HOST/base" \' 1
qt108 chkmode108 '   && chmod -R a+rX "$CHK_HOST" \' 1
qt108 mg1a108 'MG-G1 the copy'\''s migration ledger holds 092 whole — its checksum ${MIG107_LAST_MD5:0:16}…, its _schema_checks row 5 of 5, its five objects as the pin'\''s 092 makes them — applied at ' 1
qt108 mg1b108 ' UTC by the ledger'\''s own record: $EXPECTED_VERSION adds no migration, and no boot applies 092 again' 1
qt108 qfg2108 '092 already in the copy'\''s ledger since $BASELINE_VERSION'\''s first boot (MG-G1), passed over, no line logged, and whole on the copy (' 1
qt108 neg092108 'negative control (092)' 0
qt108 a14prev108 '; it began after $BASELINE_VERSION'\''s copy ($(utc_of "$PREV_COPY"))' 1
qt108 a14none108 'A14 no copy time of $BASELINE_VERSION'\''s deploy is recorded in ' 1
qt108 nsok108 ' quote_fees_enabled and connection_quote_full_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row — each place'\''s own value against the off values, the rule'\''s controls holding (an in-memory '\''1'\'' reads on in each place, off values read off)' 1
qt108 nsfnote108 '$c K'\''s, Q'\''s and W.1'\''s switches as found — reported, never judged (root docs/77 §QF.15.3 QD10; LK-B1 and LK-CA1 keep them as found): ' 1
qt108 nsfon108 '$(ns_say "$f") read on' 1
qt108 nsfkeys108 '$NSF = ['\''quoted_no_prices_enabled'\'', '\''connection_quote_enabled'\'', '\''ai_burst_merge_enabled'\''];' 1
qt108 nsread108 '$c the pin'\''s own readers over PluginConfig::read, as the jobs read them: FeeProducts::on (fees), FeeProducts::fullOn (full), FeeProducts::on over the store row first as the staff summary reads it (feesrow); K'\''s, Q'\''s and W.1'\''s QuoteInPlay::on, ConnectionQuote::on, BurstMerge::on — $(qf_kv "$o" nsread) (1 on, 0 off; a note)' 1
qt108 nsyes108 'NS-G1 the three YES settings, set per place, by key name (none acts while connection_quote_full_enabled is off): $( [ "$t" = "-" ] && echo "none set" || ns_say "$t")' 1
qt108 noneset108 'echo "none set"' 1
qt108 satxt108 'SA the settings text (bot_custom_instructions, trimmed; never the text, never a hash): ' 1
qt108 satxto108 'other) echo "not v10 as the workers read it — its sha256 prefix is not the recorded $SA_TXT_V10" ;;' 1
qt108 sarow108 '; the store row: ' 1
qt108 sarowo108 'other) echo "not v10" ;;' 1
qt108 satail108 '. v10 is $BASELINE_VERSION'\''s own, and $EXPECTED_VERSION'\''s full layout relies on its deferral to the code-built QUOTATION block — a note (root docs/77 §QF.15.3 QD17)' 1
qt108 sajg108 'SA StaffJobsGate::applies reads Uganda as the workers read it (PluginConfig::read) — the gate every $EXPECTED_VERSION part needs, the archived plans'\'' skip among them' 1
qt108 saplans108 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own)' 2
qt108 saplanst108 ': $rows, $t archived exactly true (ids $ids), $li of them in the assistant'\''s plan list today ($BASELINE_VERSION leaves out only isActive false)' 1
qt108 sanoflag108 '; $nf with no archived flag at all' 2
qt108 saother108 'SA $ot uCRM SERVICE PLAN(S) CARRY archived IN A FORM OTHER THAN true OR false (IDS $(kv "$o" otherids)): ' 1
qt108 sag1108 'SA-G1 none of the $t plan(s) read archived exactly true is a plan Part Q'\''s catalogue gives a kit (its $SA_KITS kits'\'' plans, from the pin'\''s catalogue, matched as ConnectionQuote matches them) — Part Q'\''s quotation keeps its plans after the copy' 1
qt108 a10108 'A10 D3 the pin'\''s assistant builds exactly $BASELINE_VERSION'\''s prompt on this server'\''s own configuration for all twelve conversations — the three numbers, a known and an unknown customer, the website chat, e-mail, and every kind of owner — and for the control, an owner named, which the comparison sees differ from a department'\''s conversation (prompts hashed and compared, never printed or sent)' 1
qt108 sacall108 '  sa_stage "$sub"   # SA, SA-G1 — 5.18.108 (root docs/77 §QF.15.3 QD17, QD18): stage A'\''s notes on this copy, through the pin'\''s code, and the archived plans; SA-G1 refuses where one is a kit'\''s plan (nothing changed)' 1
qt108 p4.bdl1 'NO-GO: the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. Nothing was changed. $PUTBACK_HAZARD' 1
qt108 p4.bdmv 'NO-GO (Q-G1): the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. Nothing was read and nothing was changed. $PUTBACK_HAZARD' 1
qt108 p4.bdrb 'the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. This command rolls back only a deploy the record shows, so it changes nothing here. $PUTBACK_HAZARD' 1
qt108 p4.mfl1 'NO-GO: the container'\''s record says $BASELINE_COMMIT, but the installed manifest says $EXPECTED_VERSION: a copy of $EXPECTED_VERSION that did not complete (a deploy that stopped part-way). Nothing was changed. $PUTBACK_HAZARD' 1
qt108 p4.putdep ' Put $BASELINE_VERSION back by hand first, with its own command, below — then run this script again, and send both logs:$PUTBACK_SHOW' 2
qt108 p4.putmv ' Put $BASELINE_VERSION back by hand first, with its own command, below — then run this again, and send both logs:$PUTBACK_SHOW' 1
qt108 p4.putrb ' Put $BASELINE_VERSION back by hand, with its own command, below — then run this command again, and send both logs:$PUTBACK_SHOW' 1
qt108 p4.rbnote 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt108 p4.hazard 'The put-back below copies 5.18.107'\''s files and counts nothing. It changes nothing of the uCRM catalogue (its files are the same in both releases; its settings and its switch stay as an admin left them) and nothing of the web-direct applications: 5.18.107 quotes each itself, by its stored uCRM ids, and one it refuses says why on its Orders card. Quote none of them in uCRM by hand because of this put-back. It runs no switch tool and writes no setting: every step of the sales follow-up keeps running as its switch says.' 1
qt108 p4.pbhead '  BEFORE ANY PUT-BACK BY HAND (IT WRITES NOTHING): Part QF'\''"'\''"'\''s two switches off, connection_quote_full_enabled first, each its own command, alone, each with its own log in %s (root docs/77 §QF.15.3 QD14). tools/set_config.php installed now, by sha256 on the host against the pin'\''"'\''"'\''s and %s'\''"'\''"'\''s: %s.' 1
qt108 p4.pbws 'case "$s" in pin) ws="runs" ;; base) ws="is refused (unmanaged)" ;; *) ws="may be refused" ;; esac' 1
qt108 p4.pbword 'pb_word() { case "$1" in pin) printf "the pin'\''s" ;; base) printf "%s'\''s" "${BASELINE_COMMIT:0:7}" ;; neither) printf '\''neither (an edit by hand)'\'' ;; *) printf '\''not read'\'' ;; esac; }' 1
qt108 p4.pbkq 'kq="$( [ "$q" = "on" ] && echo "reads on" || echo "cannot be read")"' 1
qt108 p4.pbkey '  %s %s (the run'\''"'\''"'\''s latest reading of the keys): once %s'\''"'\''"'\''s tools are installed none can turn it off. Its own command, alone, with its own log — it %s:' 1
qt108 p4.pbsaved '  It prints the line "  %s = 0" once it has saved; without that line take nothing as saved.' 1
qt108 p4.pbfeesref ' It is refused, with nothing saved, until connection_quote_full_enabled = 0 has saved.' 1
qt108 p4.pbrep ' A refusal changes nothing and saves nothing; the repair is %s'\''"'\''"'\''s own set_config from the release commit, against the data folder — it writes the KYC file and the store row together; never a hand edit of one file — its own command, alone:' 1
qt108 p4.pbrepsaved '  It prints the line "  %s = 0" once it has saved.' 1
qt108 p4.pbrest '  Then, only if root docs/77 §QF.16 step 6'\''"'\''"'\''s wording was saved, QD25'\''"'\''"'\''s restore of the kept tax texts, its own command, alone — it asks you to type RESTORE, refuses (changing nothing) while a deploy script runs or where there is no kept copy, and runs on %s'\''"'\''"'\''s tree and on %s'\''"'\''"'\''s alike:' 1
qt108 p4.pbkb '  Then the two Knowledge Base rows back on the AI Knowledge Base screen, from the kept file it names.' 1
qt108 p4.pbpre ' (Stage A refused before the pin was staged: the keys were not read, so both switches'\''"'\''"'\'' lines print.)' 1
qt108 p4.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt108 p4.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt108 p4.fullrep 'QF_FULL_REPAIR_CMD="git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c '\''d=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r'\'' _ $PDD_IN $PLUGIN connection_quote_full_enabled 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW repair-connection_quote_full_enabled)"' 1
qt108 p4.feesrep 'QF_FEES_REPAIR_CMD="git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c '\''d=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r'\'' _ $PDD_IN $PLUGIN quote_fees_enabled 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW repair-quote_fees_enabled)"' 1
qt108 p4.restcmd 'QF_RESTORE_CMD="cd $REPO && bash scripts/qf-wording-restore.sh $(LOGW qf-wording-restore)"' 1
qt108 p4.putcmd 'PUTBACK_CMD="( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) $(LOGW putback)"' 1
qt108 p4.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt108 p4.stopfmt 'printf '\''\n  STOP: %s\n'\'' "$*"' 1
qt108 p4.putshow 'PUTBACK_SHOW="$(printf '\''\n      %s'\'' "$PUTBACK_CMD")"' 1
qt108 p4.pbqw 'if rb_qw_interim "${RB_PRE_QW:-}"; then printf' 1
qt108 p4.mgabs 'NO-GO (MG-G1): the book'\''s migration ledger has no 092 and the book none of its objects ($o), although $BASELINE_VERSION is live by its record, its manifest and its files (BR1): its code has not opened this book yet, and its runner applies 092 the first time it does. Open the plugin in uCRM once, then run this again. Nothing was changed. Send the log file' 1
qt108 p4.mgnot 'NO-GO (MG-G1): the book holds a 092 that is not whole ($o) — present with other bytes, or without its _schema_checks row 5 of 5, or with objects other than the pin'\''s 092 makes. The runner never re-runs a file it has recorded, so a deploy over it repairs nothing: where its table was not made, no Uganda customer gets an AI reply. Its repair is a separate step the owner authorises (root docs/76 §T.10, known limits), never this script. Nothing was changed. Send the log file' 1
qt108 p4.mgabslab '"mig092=0 cks=- sc=missing objects=0/5 objsql=none table=0 at=-")' 1
qt108 p4.mgabsa 'cih_drop "$sub"; stop "NO-GO (MG-G1): the book'\''s migration ledger has no 092' 1
qt108 p4.mgprlab '"mig092=1 cks=${MIG107_LAST_MD5:0:16} sc=5/5 objects=5/5 objsql=same table=1 at="*) MG_G1=present' 1
qt108 p4.qfg2no 'NO-GO (QF-G2): the one migration trial (089 → 090 → 091 → 092 through the pin'\''s runner, on a copy), its list readings or Part V'\''s negative control did not read as reviewed:' 1
qt108 p4.qfg2pair '(MG-G1:${MG_G1:-not-read})' 1
qt108 p4.qfg2trial '092-on-the-trial-copy(${QF_G2_MG:-unread})' 1
qt108 p4.mgg1w 'printf '\''MG_G1=%s' 0
qt108 p4.mgca2w 'printf '\''MG_CA2_SEEN=' 0
qt108 p4.nsline 'NO-GO ($c): $(ns_say "$n") reads on (p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s the store row; no value is read out). $EXPECTED_VERSION'\''s two switches stay off at the deploy and are turned on after it — quote_fees_enabled, then connection_quote_full_enabled, after the uCRM surcharge and plans and a PASSED --after-only (root docs/77 §QF.16). No $BASELINE_VERSION file names either key: its set_config refuses both as unmanaged and the switch tool'\''s set as undeclared; only a generic writer can carry one. $(case ",$n," in *:p*|*:d*|*+p*|*+d*) printf '\''%s'\'' "WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). " ;; esac)The repair is $EXPECTED_VERSION'\''s own set_config, run from the release checkout against the data folder — it writes the KYC file and the store row together — connection_quote_full_enabled off first, then quote_fees_enabled, each its own command (root docs/77 §QF.15.3 QD14); never a hand edit of one file, which would leave the store row on; never this script$( [ "$c" = "NS-B1" ] && echo "; it was turned on during this run, after stage A"). $done. Send the log file' 1
qt108 p4.nscasep '$(case ",$n," in *:p*|*:d*|*+p*|*+d*) printf '\''%s'\'' "WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). " ;; esac)' 1
qt108 p4.nscaps 'WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). ' 1
qt108 p4.nspdanc '$(case ",$n," in *:p*|*:d*|*+p*|*+d*) printf' 1
qt108 p4.nsb1p '$( [ "$c" = "NS-B1" ] && echo "; it was turned on during this run, after stage A")' 1
qt108 p4.nsb1t '; it was turned on during this run, after stage A' 1
qt108 p4.nsdone 'done="$( [ "$c" = "NS-B1" ] && echo "Nothing was copied" || echo "Nothing was changed")"' 1
qt108 p4.nsctlno 'NO-GO ($c): NOT ESTABLISHED — THE SWITCH RULE'\''S CONTROLS DID NOT HOLD (nsctl=$(qf_kv "$o" nsctl))' 1
qt108 p4.nsctlanc '$v === '\''false'\'' || $v === '\''off'\'' || $v === '\''no'\''; };' 1
qt108 p4.lkheld '; a setting held by a config.json is a note, compared after the copy (LK-CA1)' 1
qt108 p4.lkdis 'file and store disagree on: %s; held by a config.json: ' 1
qt108 p4.lkb1line 'NO-GO (LK-B1): a ladder key changed during this run — the switch tool was run meanwhile; nothing was copied (${d:-the readings differ}; the hashes on the sheet). Send the log file' 1
qt108 p4.lkb1ok 'LK-B1 after DEPLOY, before the copy: every ladder key in the four places reads exactly as at LK-G1' 1
qt108 p4.wait6 'waiting 6 s (busy_timeout plus 1 s) after LK-B1 before the baselines' 1
qt108 p4.nsb1call 'ns_check NS-B1 "$o"' 1
qt108 p4.further '  Nothing further was done. Send the log file.' 1
qt108 p4.sanone 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own): $rows, none archived exactly true' 1
qt108 p4.sakitno 'NO-GO (SA-G1): NOT ESTABLISHED — $t uCRM SERVICE PLAN(S) READ archived EXACTLY true (IDS $ids), AND PART Q'\''S CATALOGUE COULD NOT BE READ TO SAY WHETHER ONE OF THEM IS A KIT'\''S PLAN (its kits'\'' plans read: ${kn:-none}, $SA_KITS expected — the pin'\''s assets/shop/catalogue.json, from Git). FROM THE COPY AN ARCHIVED KIT PLAN WOULD MAKE PART Q REFUSE ON EVERY TURN. Nothing was changed. Send the log file' 1
qt108 p4.sag1kit 'NO-GO (SA-G1): THE uCRM SERVICE PLAN(S) #$(printf '\''%s'\'' "$k" | sed '\''s/,/, #/g'\'') READ archived EXACTLY true AND CARRY THE NAME OF A PLAN PART Q'\''S CATALOGUE GIVES A KIT — FROM THE COPY, ON UGANDA, $EXPECTED_VERSION LEAVES THEM OUT OF THE ASSISTANT'\''S PLAN LIST, SO PART Q'\''S QUOTATION WOULD REFUSE ON EVERY TURN. THE DEPLOY WAITS FOR THE OWNER'\''S DECISION (root docs/77 §QF.15.3 QD18; §QF.16, before the deploy, step 1). By id, never the name. Nothing was changed. Send the log file' 1
qt108 p4.sag1kp '$(printf '\''%s'\'' "$k" | sed '\''s/,/, #/g'\'')' 1
qt108 p4.sanr1 'SA THE uCRM SERVICE PLANS'\'' archived FLAGS WERE NOT READ AT STAGE A (' 1
qt108 p4.sanr2 'QL-G1'\''s raw read of service-plans?limit=500 through the plugin'\''s own client kept no rows: no quoting organization in force, or that client read nothing' 1
qt108 p4.sanr3 ') — NOT ESTABLISHED, SA-G1 TOO: N-QF13 (scripts/part-e-readings.sh, read-only) SAYS WHICH PLANS READ archived EXACTLY true, BEFORE THE DEPLOY (root docs/77 §QF.16, before the deploy, step 1); SA-CA1 judges nothing after the copy' 1
qt108 p4.satrue 'if ($r['\''archived'\''] === true) {' 1
qt108 p4.satv10a 'SA_TXT_V10="' 1
qt108 p4.sakitsa 'SA_KITS=' 1
qt108 p4.satxtv10 'v10) echo "v10 as the workers read it — its sha256 prefix is the recorded $SA_TXT_V10" ;;' 1
qt108 p4.sarowv10 'v10) echo "v10" ;;' 1
qt108 p4.notv9 'NOT v9' 0
qt108 p4.saotherw 'uCRM SERVICE PLAN(S) CARRY archived IN A FORM OTHER THAN true OR false' 1
qt108 p4.n5tail ' — against reminder_hour (QF-N1); slow_jobs and max_cycle_s only where a [master] line is read, their positive control, else NOT-ESTABLISHED (root docs/77 §QF.15.3 QD19)' 1
qt108 p4.n5cont 'if (strpos($l, '\''] [master] '\'') === false) continue;' 1
qt108 p4.n5echo 'echo '\''durations='\'', $d === [] ? '\''-'\'' : implode('\'','\'', $d), '\'' reminders_last_run='\'', $rem, '\'' log='\'', $lr, '\'' master_lines='\'', $lr === '\''read'\'' ? $ml : '\''NOT-ESTABLISHED'\'',' 1
qt108 p4.n5echo2 ''\'' max_cycle_s='\'', (!$est || $max < 0) ? '\''NOT-ESTABLISHED'\'' : $max, '\'' slow_jobs='\'', $est ? $slow : '\''NOT-ESTABLISHED'\'';' 1
qt108 p4.katal 'if (($it['\''kind'\''] ?? '\'''\'') === '\''kit'\'' && in_array((string)($it['\''option'\''] ?? '\'''\''), ['\''standard'\'', '\''mini'\''], true) && $pn !== '\'''\'') $kits[ShopCatalogue::nameKey($pn)] = true;' 1
qt108 p5.serves 'the container serves ${LIVE_BEFORE:-?}, not $EXPECTED_PLUGIN_COMMIT' 1
qt108 p5.rbnothing 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt108 p5.lkrb1nj 'LK-RB1 not judged: this run rolled nothing back — the container already served $BASELINE_COMMIT ($BASELINE_VERSION) when it began' 1
qt108 p5.rbmaster 'RB108 the installed $MASTER is $BASELINE_VERSION'\''s byte for byte (sha256 ' 1
qt108 p5.rbqfoff 'RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place after the rollback (NS-G1'\''s rule, its control held): Part QF leaves nothing on, and a later --redeploy is not refused for them' 1
qt108 p5.rbqwa 'RB108 the three tax texts read QF-O12'\''s interim sentence after the rollback (' 1
qt108 p5.rbqwn '): nothing to restore' 3
qt108 p5.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt108 p5.lmrb1 ' entries'\'' new block once and its old block nowhere after the rollback — 5.18.105'\''s masked lines still in place under $BASELINE_VERSION, counted as blocks' 1
qt108 p5.rbps 'the assistant'\''s prompt is $BASELINE_VERSION'\''s, byte for byte, on this server'\''s own configuration — every conversation and the control ($PS_RB)' 1
qt108 p5.guard '  …     waiting %ss for the first requests on the code now installed' 1
qt108 p5.dhstop 'deploy-hybrid.sh stopped before it wrote the container'\''s record (' 1
qt108 p5.dhnoverify 'deploy did not verify (rc=$RC): the container'\''s record still names $BASELINE_COMMIT ($BASELINE_VERSION), so the copy itself did not complete — some installed files may already be $EXPECTED_VERSION'\''s, and the --rollback command, which rolls back only a deploy the record shows, refuses over them.' 1
qt108 p5.hazard 'The put-back below copies 5.18.107'\''s files and counts nothing. It changes nothing of the uCRM catalogue (its files are the same in both releases; its settings and its switch stay as an admin left them) and nothing of the web-direct applications: 5.18.107 quotes each itself, by its stored uCRM ids, and one it refuses says why on its Orders card. Quote none of them in uCRM by hand because of this put-back. It runs no switch tool and writes no setting: every step of the sales follow-up keeps running as its switch says.' 1
qt108 p5.pbhead 'BEFORE ANY PUT-BACK BY HAND (IT WRITES NOTHING): Part QF' 1
qt108 p5.pbkeys 'latest reading of the keys): once ' 1
qt108 p5.pbrestore 'Then, only if root docs/77 §QF.16 step 6' 2
qt108 p5.pbns ' NS-G1 and NS-B1 read quote_fees_enabled and connection_quote_full_enabled off before the copy (K, Q and W.1 are kept as found), so nothing here needs repair unless a switch was changed during the run, which the header forbids.' 1
qt108 p5.pbcmd '( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) ' 1
qt108 p5.further '  Nothing further was done. Send the log file.' 1
qt108 p5.mgwarn 'MG-CA1 migration.log holds $wl checksum WARNING line(s) for 092 — the copy'\''s own rewrite of the same bytes, which a boot read mid-write and passed over' 1
qt108 p5.mgwarnt ' checksum WARNING line(s) for 092 — the copy'\''s own rewrite of the same bytes, which a boot read mid-write and passed over' 1
qt108 p5.r1anchor '  if [ -n "$ok1" ] && [ -n "$ok2" ] && [ "$r1" = "ok" ]; then' 1
qt108 p5.naok 'NA-CA1 wa_no_ai reads the way the worker reads it, through the installed NoAiList on a fresh copy: ' 1
qt108 p5.sa1on '        $in[-1] = ['\''id'\'' => -1, '\''name'\'' => '\''p-1'\'', '\''price'\'' => 1, '\''archived'\'' => true];' 1
qt108 p5.sa2on '        $in[-2] = ['\''id'\'' => -2, '\''name'\'' => '\''p-2'\'', '\''price'\'' => 1, '\''archived'\'' => 1];' 1
qt108 p5.saw '  w="-1"; [ "$SA_ARCH" = "-" ] || w="-1,$SA_ARCH"' 1
qt108 p5.sactl1 'SA-CA1 the control did not hold: the planted row read archived true was not left out (' 1
qt108 p5.sactl2 'SA-CA1 the control did not hold: the planted row read archived 1 was left out (' 1
qt108 p5.sanot 'SA-CA1 the installed code does not leave out exactly the plans stage A read archived exactly true ($SA_ARCH, beside the planted control -1): ' 1
qt108 p5.saok 'SA-CA1 on stage A'\''s own rows of the uCRM service plans (' 1
qt108 p5.saokn 'each leave out exactly the ${SA_ARCH_N:-?} plan(s) stage A read archived exactly true' 1
qt108 p5.saokids ' (ids $SA_ARCH)' 1
qt108 p5.saokkeep ' and keep every other; the planted archived true row left out by both and the planted archived 1 kept by both (the controls)' 1
qt108 p5.sacache '. The assistant'\''s list follows after its 60-second catalogue cache; the website up to 10 minutes after the copy (public_prices_cache.json; browsers max-age=300; root docs/77 §QF.15.3 QD18, QD34)' 1
qt108 p5.saaftc ' The website reads the change up to 10 minutes after the copy (public_prices_cache.json; browsers max-age=300; root docs/77 §QF.15.3 QD34)' 1
qt108 p5.sanone ': $rows, none archived exactly true' 1
qt108 p5.mgnotwhole 'MG-CA1 092 on a fresh copy after the copy is not whole (' 1
qt108 p5.nathrew 'NA-CA1 wa_no_ai does not read the way the worker reads it, through the installed NoAiList (' 1
qt108 p5.nathrewt '): probe 1 threw' 1
qt108 p5.lead '  NO UGANDA CUSTOMER GETS AN AI REPLY: THE ASSISTANT-OFF LIST (wa_no_ai, 5.18.107'\''S MIGRATION 092) CANNOT BE READ THE' 1
qt108 p5.failna ' — a failure after the copy means the rollback (root docs/76 §M, carried; root docs/77 §QF.15.3 QD7), never an automatic one: Part QF'\''s two switches off first where either reads on (QD14), then the rollback command, each alone, at the end of this summary. Send this LOG FILE back (never the cash sheet).' 1
qt108 p5.failplain ' — send the log file (never the cash sheet); do not roll back on your own unless staff or customers are affected.' 1
qt108 p5.mgsay '  case "$NA_CA1_R|$NA_P1" in "bad|?"*) MG_SAY=na ;; esac' 1
qt108 p5.ledchg ' the migration ledger CHANGED ' 1
qt108 p5.r7none '$EXPECTED_VERSION adds no migration, and this run applies none' 1
qt108 p5.scchg ' a _schema_checks row changed ' 1
qt108 p5.scnone ') — none may be added or changed: neither $EXPECTED_VERSION'\''s first boot nor a rollback to $BASELINE_VERSION applies a migration' 1
qt108 p5.scsep ' → ' 105
qt108 p5.qcrb2 'QC-RB2 counted after it, on a copy of the book, for the record only: ' 1
qt108 p5.v1notdone 'the automatic rollback did not complete — it did not verify (live=' 1
qt108 p5.v1nd2 '): $EXPECTED_VERSION may still serve, or some installed files may already be $BASELINE_VERSION'\''s, and the public address may still redirect.' 1
qt108 p5.lkb1 'LK-B1 after DEPLOY, before the copy: every ladder key in the four places reads exactly as at LK-G1, key by key and place by place (' 1
qt108 p5.wait6 '  …     waiting 6 s (busy_timeout plus 1 s) after LK-B1 before the baselines (root docs/74 §H.4.4)' 1
qt108 p5.qfg1b 'QF-G1 the baseline, read-only from the live book just before the copy: ' 1
qt108 p5.gave '  gave the $n installed file(s) this release changes or adds the time of this copy, ' 1
qt108 p5.copyat '  copy            at ' 1
qt108 p5.r19 ' — R19 judges from it' 1
qt108 p5.servesok 'container serves $LIVE_AFTER' 1
qt108 p5.lkca1 'LK-CA1 after the copy every ladder key, switch, record key and setting alike, reads in the four places exactly as at LK-B1 — the deploy kept every switch as found (' 1
qt108 p5.menopoll '; the deploy run makes no poll, and no full cycle may have begun yet: --after-only judges it; ' 1
qt108 p5.me2ai 'run_worker.php, which loads workers/AiReplyWorker.php and through it lib/DishNetAiBrain.php, both changed by $EXPECTED_VERSION' 1
qt108 p5.me2im 'cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by $EXPECTED_VERSION' 1
qt108 p5.lmca1 ' entries'\'' new block once and its old block nowhere — 5.18.105'\''s masked lines, which $EXPECTED_VERSION keeps byte for byte, in place, counted as blocks' 1
qt108 p5.lmsinks 'the sinks the masked lines write, records stamped 60 s or more after the copy and of them those holding a run of 9 or more digits (records/with-digits; a stamp that names no zone read in the plugin'\''s zone, $tz, and the reader'\''s control held: ' 1
qt108 p5.lmsinksno 'the sinks the masked lines write: NOT ESTABLISHED — the plugin'\''s zone could not be read or the reader'\''s control did not hold (zone ${tz:-not reported}): ' 1
qt108 p5.whlog 'webhook_log.json' 4
qt108 p5.zone 'return $z === null ? null : (new DateTime($v, $z))->getTimestamp();' 1
qt108 p5.rkey ''\''logged_at'\'', '\''when'\'', '\''received_at'\''] as $k) {' 1
qt108 p5.acca1 'AC-CA1 through the installed QuoteAgentCopy on a copy, its own vault read: on() reads ' 1
qt108 p5.acca2 'AC-CA2 on a copy of the book, through the installed code and $BASELINE_VERSION' 1
qt108 p5.r16 'R16 D3 the installed assistant builds exactly $BASELINE_VERSION' 1
qt108 p5.saafter 'SA-CA1 judges the archived plans'\'' skip in the deploy run, on stage A'\''s own rows of the uCRM service plans — no uCRM request of its own; --after-only reads none.' 1
qt108 p5.vnca4a 'VN-CA4 judges what the deploy wrote in the deploy run, against VN-G6'\''s baseline at the copy'\''s start, which only that run reads (root docs/77 §QF.15.3 QD8)' 1
qt108 p5.vnca4d 'VN-CA4 Part V after the copy, against VN-G6'\''s baseline at the copy'\''s start (' 1
qt108 p5.nottaken 'not taken' 3
qt108 p5.mgca2 'MG-CA2' 3
qt108 p5.waitupto 'waiting up to' 1
qt108 p5.afterwait 'after a wait of' 0
qt108 p5.kmg 'MG_G1=' 2
qt108 p5.kmc 'MG_CA2_SEEN=' 0
qt108 p5.kbd 'BD_A=' 0
qt108 p6.skip 'the container already serves $EXPECTED_PLUGIN_COMMIT — skipping the deploy, running the checks' 1
qt108 p6.chk '--check is stage A before a deploy, and the container already serves $EXPECTED_PLUGIN_COMMIT ($EXPECTED_VERSION) — run --after-only instead, its own command, alone:' 1
qt108 p6.ownhd '  the owner'\''s steps root docs/77 §QF.16 — $EXPECTED_VERSION serves, this --after-only PASSED and LK-AO reads both of' 1
qt108 p6.ownp '  the owner'\''s steps root docs/77 §QF.16 — ' 3
qt108 p6.step0 '                    0. First N-QF13 (scripts/part-e-readings.sh, read-only, its own command, its log in' 1
qt108 p6.step0w '  echo "                    0. First N-QF13 (scripts/part-e-readings.sh, read-only, its own command, its log in"' 1
qt108 p6.s1 '                    1. The surcharge: the one uCRM surcharge §QF.16 step 1 gives, created on uCRM'\''s screen.' 1
qt108 p6.s2 '                    2. The plans (QF-O15): a. rename the two plans step 2a names; b. at once, create the two new' 1
qt108 p6.s2c '                    public_prices_cache.json, and max-age=300 in browsers (QD34) — each showing what step 2'\''s' 1
qt108 p6.s3 '                    3. The monthly billing check (QF-O3): N-QF13 says the surcharge'\''s price is ' 1
qt108 p6.s4 '                    4. The standard quotation records (QF-CK3): every one in force that carries a kit names both fee' 1
qt108 p6.s5 '                    5. Switch on (root docs/77 §QF.8.1): quote_fees_enabled, then connection_quote_full_enabled —' 1
qt108 p6.s6 '                    6. The wording, once both switches read on: QD25'\''s save, scripts/qf-wording-switch-on.sh, its own' 1
qt108 p6.s7 '                    7. The checks: --after-only again (check it, above) — LK-AO then names the switch-on and the' 1
qt108 p6.s7c '                    10 minutes after step 2c, lists no inactive or archived plan (its cache; QD34); the first chat,' 1
qt108 p6.dnbai '                    scripts/dnb-ai-check.sh (read-only, its log in /root/dnb-ai), after the 60-second catalogue' 1
qt108 p6.then2 '                    Then, only once that line has printed, the second — Part Q'\''s switch, connection_quote_enabled,' 1
qt108 p6.qon 'if [ "$QF_AO_Q" = "on" ]; then' 1
qt108 p6.full2no '                    The second, connection_quote_full_enabled, is not printed: Part Q'\''s switch does not read on.' 1
qt108 p6.bothoff '  both read off in every place by the run'\''s latest reading of the keys — nothing to switch off now.' 1
qt108 p6.redepcap 'THIS INSTALL WAS ROLLED BACK AND REDEPLOYED: IF THE SWITCH-ON SESSION RAN BEFORE THE ROLLBACK,' 1
qt108 p6.onlyif '  Only if it is ever needed. A fault in Part QF after the switch-on — the quotation block, the fees or the YES' 1
qt108 p6.feespromise '                    It prints the line \"  quote_fees_enabled = 1\" once it has saved; without that line take' 1
qt108 p6.fullpromise '                    It prints the line \"  connection_quote_full_enabled = 1\" once it has saved.' 1
qt108 p6.cmd.feeson 'QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt108 p6.cmd.fullon 'QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt108 p6.cmd.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt108 p6.cmd.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt108 p6.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt108 p6.qnot '                    PART Q'\''S SWITCH, connection_quote_enabled, DOES NOT READ ON (LK-AO: $QF_AO_Q), AND Q MUST BE ON' 1
qt108 p6.dnr '                    both commands while both of Part QF'\''s switches read off. DO NOT RUN THE LINE BELOW FROM THIS LOG:' 1
qt108 p6.nonepr '  the owner'\''s steps root docs/77 §QF.16 — none printed: LK-AO reads quote_fees_enabled $QF_AO_FEES and' 1
qt108 p6.nonepr2 '                    connection_quote_full_enabled $QF_AO_FULL.' 1
qt108 p6.notread '                    Not read (LK-AO'\''s reading: unread=$(kv "${LK_AO_LINE:-}" unread) nsctl=$(kv "${LK_AO_LINE:-}" nsctl)): no uCRM step and no' 1
qt108 p6.notread2 '                    command is printed. Run --after-only again' 1
qt108 p6.lkunr ''\'' unread='\'', $unread === [] ? '\''-'\'' : implode('\'','\'', $unread),' 1
qt108 p6.kqoff '[ "$(kv "$1" unread)" = "-" ] && printf '\''off'\'' || printf '\''unread'\''' 1
qt108 p6.offon '                    connection_quote_full_enabled on with quote_fees_enabled off is not a state set_config makes (it' 1
qt108 p6.lkao 'LK-AO the ladder'\''s keys changed since the deploy (${at:-?}): $(lk_diff "$m" "$(lk_map "$o")") — the operator'\''s steps; now: ' 1
qt108 p6.done '  the owner'\''s steps root docs/77 §QF.16 — the switch-on is done (LK-AO): quote_fees_enabled and' 1
qt108 p6.rbq '  connection_quote_full_enabled $rbq1, quote_fees_enabled $rbq2 by the run'\''s latest reading of the keys (a switch' 1
qt108 p6.then '  then quote_fees_enabled, refused, with nothing saved, until that line has been printed:' 1
qt108 p6.pbtail 's tools are installed none can turn it off. Its own command, alone, with its own log — it ' 1
qt108 p6.pbruns 'pin) ws="runs" ;;' 1
qt108 p6.pbkq 'echo "reads on" || echo "cannot be read"' 1
qt108 p6.ac2 'AC-CA2 on a copy of the book, through the installed code and $BASELINE_VERSION'\''s, uCRM the pin'\''s recording fake and the pin'\''s fake relay on 127.0.0.1 — the copy first made unable to reach a live system (' 1
qt108 p6.r16 'R16 D3 the installed assistant builds exactly $BASELINE_VERSION'\''s prompt on this server'\''s own configuration for all twelve conversations and for the control, an owner named — which the comparison sees differ from a department'\''s conversation — prompts hashed and compared, never printed or sent' 1
qt108 p6.wchg '; Part QF'\''s two switches as LK-AO reads them: quote_fees_enabled $(rb_kq "${LK_AO_LINE:-}" quote_fees_enabled), connection_quote_full_enabled $(rb_kq "${LK_AO_LINE:-}" connection_quote_full_enabled)' 1
qt108 p7.me1 'ME-CA1' 37
qt108 p7.me2 'ME-CA2' 24
qt108 p7.pass 'ME-CA1 PASS — each follow-up job started in a cycle that began after the copy and returned to master: ' 1
qt108 p7.clause 'errors master caught are not judged — master records duration_ms 0 or more for a job that threw, so a caught throw reads PASS here; no log of master'\''s is read (root docs/77 §QF.15.3 QD20)' 1
qt108 p7.cj107 'caught errors judged from plugin.log' 0
qt108 p7.fail1 'ME-CA1 FAIL —${v#fail} started after the copy and never returned to master (duration_ms -1), and a later cycle has begun (an entry at ' 1
qt108 p7.missed ' ran again between two reads of the poll (a newer last_run): the poll missed the window' 1
qt108 p7.ny 'ME-CA1 NOT YET — ' 2
qt108 p7.waitp '  wait  ' 1
qt108 p7.nocyc 'master did not start a new cycle within the poll'\''s bound:${v#nocycle} still read duration_ms -1' 1
qt108 p7.again '; run it again after ' 2
qt108 p7.nyowner 'The owner'\''s steps (root docs/77 §QF.16) wait for a PASSED --after-only.' 1
qt108 p7.nythen 'Then --after-only again, its own command, alone, with its own log:' 1
qt108 p7.unread 'ME-CA1 NOT ESTABLISHED — MASTER'\''S OWN RECORD COULD NOT BE READ FROM THE LIVE STORE (' 1
qt108 p7.me2unread 'ME-CA2 $j NOT ESTABLISHED — master'\''s own record could not be read (ME-CA1'\''s read: ' 1
qt108 p7.nocopy 'ME-CA1 NOT ESTABLISHED — THE COPY'\''S TIME IS NOT KNOWN (${cu:-unset}), SO MASTER'\''S OWN RECORD IS NOT READ AGAINST IT; ME-CA2 likewise; a note, which holds back nothing' 1
qt108 p7.lmnocopy '$c the copy'\''s time is not known (${cu:-unset}) — the logs since the copy are not counted' 1
qt108 p7.lmon 'c="$( [ "$MODE" = "after" ] && echo LM-ON || echo LM-CA2)"' 1
qt108 p7.me2fail 'ME-CA2 FAIL — $j ($why) started after the copy and never returned to master (duration_ms -1), and a later cycle has begun (an entry at ' 1
qt108 p7.whyai 'run_worker.php, which loads workers/AiReplyWorker.php and through it lib/DishNetAiBrain.php, both changed by $EXPECTED_VERSION' 1
qt108 p7.whyim 'cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by $EXPECTED_VERSION' 1
qt108 p7.me2run 'ME-CA2 $j ($why): running since ' 1
qt108 p7.me2runt ', no later cycle yet — FAIL-only, a note' 1
qt108 p7.me2ret 'ME-CA2 $j ($why): started after the copy and returned to master — ' 1
qt108 p7.me2before 'ME-CA2 $j ($why): not started since the copy — ' 1
qt108 p7.me2noent 'ME-CA2 $j ($why): no entry in master'\''s own record — not judged; a note' 1
qt108 p7.me2jobs 'ME2_JOBS="ai_reply inbound_mail"' 1
qt108 p7.me2elif 'elif [ "$n" -gt "$l" ]; then bad "ME-CA2 FAIL' 1
qt108 rb8.offpre 'RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place (NS-G1'\''s rule, on LK-RB0; its control held): nothing of Part QF'\''s to turn off before the rollback' 1
qt108 rb8.capson '$k READS ON IN $(rb_qf_at "$1" "$k")' 1
qt108 rb8.capsun '$k COULD NOT BE READ' 1
qt108 rb8.capstail ' (NS-G1'\''S RULE, ON LK-RB0): ONCE $BASELINE_VERSION'\''S TOOLS ARE INSTALLED NONE CAN TURN IT OFF, AND A REDEPLOY REFUSES WHILE IT READS ON. ANSWER ANYTHING BUT ROLLBACK BELOW — NOTHING HAS BEEN CHANGED — TURN PART QF OFF NOW WITH $EXPECTED_VERSION'\''S OWN set_config, connection_quote_full_enabled FIRST, EACH ITS OWN COMMAND, ALONE, EACH WITH ITS OWN LOG IN $OUT, THEN RUN THE ROLLBACK AGAIN (root docs/77 §QF.15.3 QD14):' 1
qt108 rb8.pdpre 'RB108 THE COMMANDS BELOW WRITE k AND s ONLY: WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE — RUNNING THE ROLLBACK AGAIN WILL READ IT ON AGAIN (root docs/77 §QF.15.3 QD14)' 1
qt108 rb8.pdprew '*[+]p[+]*|*[+]d[+]*) note "RB108 THE COMMANDS BELOW WRITE k AND s ONLY' 1
qt108 rb8.saved0 'RB108 it prints the line \"  connection_quote_full_enabled = 0\" once it has saved; without that line take nothing as saved' 2
qt108 rb8.saved1 'RB108 it prints the line \"  quote_fees_enabled = 0\" once it has saved; without that line take nothing as saved' 2
qt108 rb8.then '  then quote_fees_enabled, its own command, alone — refused, with nothing saved, until the line above has been printed:' 2
qt108 rb8.say 'Part QF as LK-RB0 read it: connection_quote_full_enabled $q1, quote_fees_enabled $q2; K, Q and W.1 kept as they are' 1
qt108 rb8.prompt '  Type ROLLBACK to put %s (%s) back over live %s — %s; nothing written, every switch of the sales follow-up kept as it is — anything else to stop: ' 1
qt108 rb8.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt108 rb8.qwint 'RB108 the three tax texts read QF-O12'\''s interim sentence as the workers read them ($(rb_qw_say "$w"); its sha256 prefix $QF_INTERIM_SHA): nothing to restore' 1
qt108 rb8.qwcaps 'THE THREE TAX TEXTS ARE NOT ALL QF-O12'\''S INTERIM SENTENCE AS THE WORKERS READ THEM ($(rb_qw_say "$w")): UNDER $BASELINE_VERSION THE SWITCH-ON WORDING NAMES FEES ITS QUOTATION LEAVES OUT (root docs/77 §QF.8.2). ANSWER ANYTHING BUT ROLLBACK BELOW — NOTHING HAS BEEN CHANGED — THEN, ONCE PART QF'\''S TWO SWITCHES READ OFF, PUT THE KEPT TEXTS BACK WITH root docs/77 §QF.15.3 QD25'\''S RESTORE, ITS OWN COMMAND, ALONE, THEN RUN THE ROLLBACK AGAIN:' 1
qt108 rb8.rstnote 'RB108 it shows the texts now and the kept copy, lengths and sha256 only, and asks you to type RESTORE; it refuses, changing nothing, while a deploy script runs — so answer this question first — and where there is no kept copy (the switch-on wording was never saved). It logs in $OUT and in its own /root/dnb-sales/qf-wording-restore-<UTC>.log. Then put the two Knowledge Base rows back on the AI Knowledge Base screen, from the kept file it names (root docs/77 §QF.16)' 1
qt108 rb8.txtother 'RB108 the settings text does not read v10 as the workers read it (${RB_PRE_TXT:-not read}): a note — v10 is $BASELINE_VERSION'\''s own, and the rollback changes nothing of it; this script prints no command that writes bot_custom_instructions' 1
qt108 rb8.txtv10 'RB108 the settings text reads v10 as the workers read it (its sha256 prefix the recorded $SA_TXT_V10): v10 is $BASELINE_VERSION'\''s own — nothing to restore' 1
qt108 rb8.yesn 'RB108 the open YES windows: $(kv "$o" nyes) of the assistant'\''s $(kv "$o" ctl) replies in the last $yh hours (connection_quote_yes_hours: $yhs) carry a quotation record (cq), in $(kv "$o" convs) conversation(s)$( [ "$(kv "$o" unparsed)" = "0" ] || echo "; $(kv "$o" unparsed) whose time does not parse, not counted") — under $BASELINE_VERSION, as under $EXPECTED_VERSION with connection_quote_full_enabled off, a YES or a payment claim to these is answered by the model and handed to no one. A note: counts only' 1
qt108 rb8.yesind 'RB108 the open YES windows are INDETERMINATE: no reply of the assistant'\''s at all in the last $yh hours (connection_quote_yes_hours: $yhs), so a count of $(kv "$o" nyes) says nothing' 1
qt108 rb8.yesctl 'nyes=*" ctl=0 "*)' 1
qt108 rb8.yescq 'if ((int)$r['\''cq'\''] === 1) { $n++; $cv[(int)$r['\''conversation_id'\'']] = 1; }' 1
qt108 rb8.plans 'RB108 if root docs/77 §QF.16 step 2 was done: $BASELINE_VERSION reads a plan'\''s isActive only, never archived, so after the rollback the renamed, archived old plans are listed again beside the new ones — in the assistant'\''s plan list and, up to 10 minutes later (public_prices_cache.json), the public price feed. The remedy is step 2'\''s undo, in uCRM, by the owner, in its order: first take the exact names off the new plans — deleted where no service uses them, otherwise renamed and archived — and only then rename the old ones back and un-archive them; never archiving alone, which $BASELINE_VERSION and the staff summary ignore (QD30). This script reads and changes nothing in uCRM; a note, never a refusal' 1
qt108 rb8.unread '[ "$(kv "$1" unread)" = "-" ] && printf '\''off'\'' || printf '\''unread'\''' 1
qt108 rb8.qwcall '"$PDD_IN" "$QF_INTERIM_SHA" 2>/dev/null </dev/null)"' 1
qt108 rb8.satxtcall 'RB_PRE_TXT="$(kv "$(qf_php sa "$sub/code" "$sub" "$SA_TXT_V10")" txt)"' 1
qt108 rb8.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt108 rb8.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt108 rb8.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt108 rb8.feeson 'QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt108 rb8.fullon 'QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt108 rb8.fullrep 'QF_FULL_REPAIR_CMD="git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c '\''d=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r'\'' _ $PDD_IN $PLUGIN connection_quote_full_enabled 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW repair-connection_quote_full_enabled)"' 1
qt108 rb8.feesrep 'QF_FEES_REPAIR_CMD="git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c '\''d=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r'\'' _ $PDD_IN $PLUGIN quote_fees_enabled 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW repair-quote_fees_enabled)"' 1
qt108 rb8.restore 'QF_RESTORE_CMD="cd $REPO && bash scripts/qf-wording-restore.sh $(LOGW qf-wording-restore)"' 1
qt108 rb8.putback 'PUTBACK_CMD="( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) $(LOGW putback)"' 1
qt108 rb8.nonepr 'echo "  the owner'\''s steps root docs/77 §QF.16 — none printed: LK-AO reads quote_fees_enabled $QF_AO_FEES and"' 1
qt108 rb8.nonepr2 'echo "                    connection_quote_full_enabled $QF_AO_FULL."' 1
qt108 rb8.half0 'echo "                    The switch-on is half done (root docs/77 §QF.16 step 5), or a fault was remedied by switching"' 1
qt108 rb8.half1 'echo "                    connection_quote_full_enabled off alone (QD32): no uCRM step and no command is printed here."' 1
qt108 rb8.rbblk 'echo "  connection_quote_full_enabled $rbq1, quote_fees_enabled $rbq2 by the run'\''s latest reading of the keys (a switch"' 1
qt108 rb8.redep1 'echo "                    THIS INSTALL WAS ROLLED BACK AND REDEPLOYED: IF THE SWITCH-ON SESSION RAN BEFORE THE ROLLBACK,"' 1
qt108 rb8.redep2 'echo "                    STEPS 1–4 MAY ALREADY BE DONE — READ N-QF13 FIRST (STEP 0)."' 1
qt108 rb8.redepw '"$(sed -n '\''s/^REDEPLOY=//p'\'' "$STATE" 2>/dev/null | tail -n1)" = "1"' 1
qt108 rb8.ownhdr 'echo "  the owner'\''s steps root docs/77 §QF.16 — $EXPECTED_VERSION serves, this --after-only PASSED and LK-AO reads both of"' 1
qt108 rb8.deployagain 'echo "  deploy again      only once the cause of the rollback is understood, with Part QF'\''s two switches off —"' 1
qt108 rb8.offpost 'RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place after the rollback (NS-G1'\''s rule, its control held): Part QF leaves nothing on, and a later --redeploy is not refused for them' 1
qt108 rb8.capspost ' AFTER THE ROLLBACK (NS-G1'\''S RULE; p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s THE STORE ROW): $BASELINE_VERSION'\''S set_config CANNOT TURN IT OFF — IT IS NOT ONE OF THE SETTINGS THAT TOOL MANAGES — AND A REDEPLOY OF $EXPECTED_VERSION REFUSES WHILE IT READS ON. THE REPAIR IS $EXPECTED_VERSION'\''S OWN set_config, FROM THE RELEASE COMMIT, AGAINST THE DATA FOLDER: IT WRITES THE KYC FILE AND THE STORE ROW TOGETHER. NEVER A HAND EDIT OF ONE FILE — THE STORE ROW WOULD STAY ON. connection_quote_full_enabled FIRST, EACH ITS OWN COMMAND, ALONE, EACH WITH ITS OWN LOG IN $OUT (root docs/77 §QF.15.3 QD14):' 1
qt108 rb8.pdpost 'RB108 THE REPAIR WRITES k AND s ONLY: WHERE A SWITCH READS ON IN p OR d AS WELL, SEND THE LOG FILE BEFORE ANYTHING ELSE — THIS SCRIPT NEVER WRITES EITHER' 1
qt108 rb8.pdpostw '*[+]p[+]*|*[+]d[+]*) note "RB108 THE REPAIR WRITES k AND s ONLY' 1
qt108 rb8.rbthen 'RB108 then ' 1
qt108 rb8.thenrb 'after the quarantine'\''s own --check (next, at the end of this log), the --redeploy printed there reads NS-G1 at its stage A before it asks you to type DEPLOY — answer anything but DEPLOY there if you only want that reading (by then it has taken its backup and begun its state file) —' 1
qt108 rb8.qwintpost 'RB108 the three tax texts read QF-O12'\''s interim sentence after the rollback ($(rb_qw_say "$w")): nothing to restore' 1
qt108 rb8.qwcapspost 'THE THREE TAX TEXTS ARE NOT ALL QF-O12'\''S INTERIM SENTENCE AFTER THE ROLLBACK ($(rb_qw_say "$w")): UNDER $BASELINE_VERSION THE SWITCH-ON WORDING NAMES FEES ITS QUOTATION LEAVES OUT (root docs/77 §QF.8.2) — ONCE THIS RUN HAS ENDED AND BEFORE ANY --redeploy, PUT THE KEPT TEXTS BACK WITH QD25'\''S RESTORE, ITS OWN COMMAND, ALONE:' 1
qt108 rb8.master 'RB108 the installed $MASTER is $BASELINE_VERSION'\''s byte for byte (sha256 ' 1
qt108 rb8.lmrb1 'LM-RB1 the installed files hold each of the ' 1
qt108 rb8.rbps 'RB the assistant'\''s prompt is $BASELINE_VERSION'\''s, byte for byte, on this server'\''s own configuration — every conversation and the control ($PS_RB)' 1
qt108 rb8.rbacross 'across the rollback' 10
qt108 rb8.rbcall 'db_judge RB "${DBS_A:-}" "$DBS_RB" "across the rollback" strict' 1
qt108 rb8.rbnoth 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt108 rb8.lkrb1nj 'LK-RB1 not judged: this run rolled nothing back — the container already served $BASELINE_COMMIT ($BASELINE_VERSION) when it began' 1
qt108 rb8.notver 'the rollback did not verify (live=$(live_commit)). ' 1
qt108 rb8.notverstop 'stop "the rollback did not verify (live=$(live_commit)). $PUTBACK_HAZARD$(pb_para rb) Put $BASELINE_VERSION back by hand, with its own command:$PUTBACK_SHOW"' 1
qt108 rb8.hazard 'The put-back below copies 5.18.107'\''s files and counts nothing.' 1
qt108 rb8.nfd '  Nothing further was done. Send the log file.' 1
qt108 rb8.pbhead '  BEFORE ANY PUT-BACK BY HAND (IT WRITES NOTHING): Part QF' 1
qt108 rb8.pbtoolline 'tools/set_config.php installed now, by sha256 on the host against the pin'\''"'\''"'\''s and %s'\''"'\''"'\''s: %s.' 1
qt108 rb8.pbint '  The three tax texts read QF-O12'\''"'\''"'\''s interim sentence (rb_pre108): nothing to restore.' 1
qt108 rb8.pbrb ' rb_pre108 printed the off commands and the wording before ROLLBACK; if a switch was left on and %s'\''"'\''"'\''s tools are now installed, the repair — %s'\''"'\''"'\''s own set_config from the release commit, printed above beside a command that does not run — is the route that remains.' 1
qt108 rb8.nsnogo 'NO-GO ($c): $(ns_say "$n") reads on (p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s the store row; no value is read out). ' 1
qt108 rb8.nspd 'WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). ' 1
qt108 rb8.applied '092 already in the copy'\''s ledger, applied by an earlier deploy' 0
qt108 rb8.bhdr 'B. The rollback: the documented deploy of ' 1
qt108 p8.osh 'the owner'\''s steps root docs/77 §QF.16 — ' 3
qt108 p8.offoff ' serves, this --after-only PASSED and LK-AO reads both of' 1
qt108 p8.rdcap1 'THIS INSTALL WAS ROLLED BACK AND REDEPLOYED: IF THE SWITCH-ON SESSION RAN BEFORE THE ROLLBACK,' 1
qt108 p8.rdcap2 'STEPS 1–4 MAY ALREADY BE DONE — READ N-QF13 FIRST (STEP 0).' 1
qt108 p8.step0 '0. First N-QF13 (scripts/part-e-readings.sh, read-only, its own command, its log in' 1
qt108 p8.step5 '5. Switch on (root docs/77 §QF.8.1): quote_fees_enabled, then connection_quote_full_enabled —' 1
qt108 p8.qwson 'QD25'\''s save, scripts/qf-wording-switch-on.sh, its own' 1
qt108 p8.thenq 'Then, only once that line has printed, the second — Part Q'\''s switch, connection_quote_enabled,' 1
qt108 p8.bothoff '  both read off in every place by the run'\''s latest reading of the keys — nothing to switch off now.' 1
qt108 p8.ondone 'the switch-on is done (LK-AO): quote_fees_enabled and' 1
qt108 p8.noagain 'connection_quote_full_enabled both read on; no step is printed again. A fault after the' 1
qt108 p8.rbon '  connection_quote_full_enabled $rbq1, quote_fees_enabled $rbq2 by the run'\''s latest reading of the keys (a switch' 1
qt108 p8.thenfees 'echo "  then quote_fees_enabled, refused, with nothing saved, until that line has been printed:"' 1
qt108 p8.feeson '--key quote_fees_enabled --value 1' 1
qt108 p8.fullon '--key connection_quote_full_enabled --value 1' 1
qt108 p8.fulloff '--key connection_quote_full_enabled --value 0' 1
qt108 p8.feesoff '--key quote_fees_enabled --value 0' 1
qt108 p8.rstfrag 'bash scripts/qf-wording-restore.sh' 1
qt108 p8.feeson1 '  quote_fees_enabled = 1' 1
qt108 p8.fullon1 '  connection_quote_full_enabled = 1' 1
qt108 p8.fulloff0 '  connection_quote_full_enabled = 0' 3
qt108 p8.feesoff0 '  quote_fees_enabled = 0' 2
qt108 p8.acca2 'AC-CA2 on a copy of the book, through the installed code and ' 1
qt108 p8.r16 'R16 D3 the installed assistant builds exactly ' 1
qt108 p8.rboff 'RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place (NS-G1'\''s rule, on LK-RB0; its control held): nothing of Part QF'\''s to turn off before the rollback' 1
qt108 p8.rbqw 'THE THREE TAX TEXTS ARE NOT ALL QF-O12'\''S INTERIM SENTENCE AS THE WORKERS READ THEM (' 1
qt108 p8.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt108 p8.rbint 'RB108 the three tax texts read QF-O12'\''s interim sentence as the workers read them (' 1
qt108 p8.rbint2 '; its sha256 prefix $QF_INTERIM_SHA): nothing to restore' 1
qt108 p8.hdrsent 'The new log lines carry no phone number, price or amount' 1
qt108 p8.wmg1 'printf '\''MG_G1=%s' 0
qt108 p8.wbda 'printf '\''BD_A=%s' 0
qt108 p8.wmgca2 'MG_CA2_SEEN' 0
qt108 p8.ctr 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt108 p8.inc 'IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"' 1
qt108 p8.pereads 'scripts/part-e-readings.sh' 10
qt108 p8.aicheck 'scripts/dnb-ai-check.sh' 6
qt108 p8.asgfeeson '  QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt108 p8.asgfullon '  QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt108 p8.asgfulloff '  QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt108 p8.asgfeesoff '  QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt108 p8.asgrst 'QF_RESTORE_CMD="cd $REPO && bash scripts/qf-wording-restore.sh $(LOGW qf-wording-restore)"' 1
