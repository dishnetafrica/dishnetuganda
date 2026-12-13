WHAT IT IS: scripts/harness/deploy-5.18.108/rh108-seed.php, the 5.18.108 rehearsal's fixture writer. It is R7's rh107-seed.php one release on: same argv (code root, data dir, ops JSON), the same one-line JSON answer (the last op's fields at the top, then ops/at/uid/done), and the same exit codes (2: refused before opening anything; 3: refused after N ops). It keeps R7's store-by-reflection (no boot), keep-first with 0600 files made with fopen 'x', the logical book digest, and the SQLite backup keep/put-back. Nothing was written to disk to make it.

VERIFIED, WITHOUT WRITING FILES:
- `php -l` passes on the whole text (from stdin).
- The early refusals answer exit 2: no DN_VAULT_FILE, a wrong RH108_RANGE, no code root.
- The op validators gave the intended verdict on 32 good and bad ops.
- **cq_add forms, in memory.** The pin's own ConversationService (from git show) wrote rows through storeMessage with the plain and escaped forms. I4's rbn counting, run verbatim over them, gave nyes=2 convs=2 unparsed=1 for 8h's rows Y1–Y5. Plain rows match metaHas's first LIKE only, escaped rows its second only, and yesMeta decodes both. The bad-time row leaves its conversation's last_message_at on a time.
- **ledger092, in memory.** I applied the pin's real 092 through its MigrationRunner splitter, then read each plant with I4's mg logic:
  - absent: `mig092=0 sc=missing objects=0/5 objsql=none table=0` (the 2b text)
  - noledger: `objects=5/5 objsql=same table=1` (2c)
  - someobjects: `objects=2/5 objsql=differs` (2c')
  - With a wa_no_ai row present, the drops worked once the triggers went first.
- sc_add then sc_back puts _schema_checks back row for row, rowids included.

OPS AND FIELDS. Every op takes op, keep and tag, plus exactly the fields shown; any other field is refused.
- store_keys108 {keys}
- store_keys108_undo
- setk108 {keys}
- setk108_undo
- ledger092 {what: absent|noledger|someobjects}
- ledger092_undo {what}
- cq_add {rows:[{phone, name, cq 0|1, form plain|escaped, ago_s | sent_at "RH108 not a time"}]}
- cq_back
- whlog_add {records:[{received_at, message}]}
- whlog_back
- sc_add
- sc_back

THE ANSWER always carries op, fixture (0|1), places (k / s / k,s / none / -), kept (s / k,s / book / webhook_log.json / _schema_checks / none) and what. Per op:
- every undo adds put_back and since (as-planted | already | moved); setk108_undo gives since_k and since_s instead;
- ledger092 and ledger092_undo: plant, mig092, sc, objects ("N/5"), table, dig;
- cq_add: rows, ids, convs, cq_rows, escaped, unparsed, dig;
- whlog_add: records, ids, total, cut, sha;
- setk108: keys, boot_warnings;
- store_keys108: keys, file, row_keys;
- sc_add: rows, row.

WHAT OTHER PARTS MUST DEFINE (in rehearse.sh, R7's seed107/seedk107/sd107 one release on):
- seed108 CODE-ROOT OPS-JSON. As R7: setpriv uid 1000, DN_VAULT_FILE as a copy of the vault in $H108/v, RH108_RANGE=2567001080, LD_PRELOAD=$CLKPRE104, RH104_CLOCK_FILE=$CLKF104, proxies empty, `$PHPBIN -d log_errors=0 $H108_DIR/rh108-seed.php`. Answer "{…}" or none(<why>).
- seedk108 ROOT OP TAG [FIELDS], with KEEP108 (owned 1000:1000, mode 700) and kept108 (a count, 0 at 108-10f).
- sd108 JSON KEY.
- The 108-0 guard: php -l on rh108-seed.php, and no __pycache__ beside the helpers.
- The .sc108touch hook calls seed108 with [{"op":"sc_add","keep":KEEP108,"tag":…}]. 4f should expect `rh108_sc108touch:1/1` in LK-CA2's after-list, then sc_back (or reset108).

INTERFACE CHOICES THE CASE PARTS RELY ON:
- **Undos need keep/tag.** store_keys108_undo takes keep/tag, not R7's keys list. setk108_undo and sc_back are added, so every plant has a byte-for-byte put-back.
- **8h order.** cq_back puts the whole book back. setk108_undo then reports since_s=already when setk108 ran after cq_add.
- **setk108 is refused** where a boot from the code root would apply an unledgered migration, or would log a checksum WARNING for 092. Other mismatches, such as production's 071, are only counted in boot_warnings.

OPEN QUESTIONS
- sc_add's row is named rh108_sc108touch, which carries no RH108SECRET- mark. Without the mark it breaks the rule "every text an RH108SECRET- value". With it, the mark lands in a run file: LK-CA2 prints every _schema_checks name, and 108-10c's sweep counts RH108SECRET- in every run file. Is a mark-less name, fixed by the helper, the right resolution? If so, 4f must expect `rh108_sc108touch:1/1` in LK-CA2's after-list.
- The task lists no undo for setk108 or sc_add, and lists store_keys108_undo without saying how it takes its keys. To keep design §B.7's put-back byte for byte I added setk108_undo and sc_back, and made every undo take keep/tag rather than R7's keys list. Confirm that the case parts use these names and shapes.
- Put-backs are unconditional, as R7's backs are, and report since = as-planted | already | moved instead of refusing when something moved in between. Should a case that expects nothing else to move assert since=as-planted? 8h's setk108_undo after cq_back will legitimately read since_s=already.
- setk108's boot guard refuses when a code-root migration is missing from the ledger, or when 092's checksum differs (MG-CA1 counts 092's WARNING lines). Any other mismatch is only counted in boot_warnings. Production's 071 mismatch is such a case (R7 107-6d). Does 108-pre model production's 071 checksum? If it does, every setk108 boot appends one 071 WARNING line to migration.log, and any case counting that log's lines across a setk108 must allow for it.
- ledger092 someobjects also deletes 092's _schema_checks row, so it reads sc=missing, as noledger does; the map row says only "no ledger row". I followed the runner's pairing of the ledger row with its sc row, which reads `mig092=0 cks=- sc=missing objects=2/5 objsql=differs table=1 at=-`. Confirm that 2c' expects exactly this.
- The fixture flag is 0 only for setk108 writing switch or hours values: the release's own PluginConfig::saveOverrides writing a real value. It is 1 for a YES-reply text, as for R7's settext, and 1 for every other op. Is that the reading the case parts want?
- The mark RH108SECRET- itself contains digits. A connection_quote_yes_reply planted through setk108 therefore holds a digit, so the worker logs a warning and sends its built-in reply instead (AiReplyWorker::yesReplyText). No mapped case needs a planted YES reply to be used. If one ever does, the text rule must change.
- If a call runs setk108 and then a book put-back (cq_back or ledger092_undo), saveOverrides' own SqliteStore::create connection stays open (its shutdown checkpoint) while SQLite's backup replaces the book. It is idle, R7 had the same exposure, and nothing refuses it. Should the harness run setk108 and book put-backs in separate calls, as 8h's map order already implies?
- whLog's event field is the helper's fixed rh108_plant, unmarked; the mark is in the message, which is required. The 300 cut is applied as whLog applies it, and 'cut' says how many records it dropped. When the file is absent, a new one is created with mode 0666 & ~umask, the helper's own umask; whLog's real umask under the web stand-in was not measured.
