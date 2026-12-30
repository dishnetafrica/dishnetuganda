<?php
// 5.18.109's rehearsal: its plants (wip/derive-5.18.109/rehearsal/MAP-seed.md §3; root docs/81 §R.6.3 RD25, §R.6.5, §R.6.6),
// each with its undo, over the live data folder — rh108-seed.php one release on, op by op. That helper cannot serve
// 5.18.109: it requires RH108_RANGE and refuses every key of Parts E, V, U and O15 (rh108-seed.php's rh108_bad and its
// range check). Written through the INSTALLED (or given) release's own classes where one exists — PluginConfig::saveOverrides
// for k and its store mirror s together (setk109, taxtext109: the generic writer, the only one for a state 5.18.108's
// set_config refuses — D81 RD8), the store's own load() and save() for a key in the store row alone (store_keys109),
// ConversationService::ensureConversation and ::storeMessage for conversation rows (cq_add, fu_add), NotificationService::
// dedupMark for win-back's claims (wb_add, nd_make: the guard 3767406's WinBack writes just before a send), WaSendBudget::
// recordNotify for the ledger's winback rows (wb_add: the hook NotificationService calls after an Evolution send, which
// files ops_win_back as kind winback), SqliteStore::appendWithId for the hardware list (kyc_add, as rows_add102 does) —
// and by a fixture where none does, said so in the output ("fixture": 1): 092's and 093's ledger rows, _schema_checks rows
// and objects (ledger092, ledger093), 093's planted PARTIALs (p093trg, stray093), webhook_log.json's records (whlog_add),
// migration.log's lines (mlog_add, mlog_pad), one _schema_checks row (sc_add), the reply rows' metadata (cq_add), a
// claim's age (wb_add's sent_at), notification_dedup renamed (wb_drop), a Knowledge Base row made hand-edited (kb_edit),
// the three tax texts (taxtext109, through saveOverrides but a state no tool of this release writes), and every put-back.
// Read for each, at the pin d8aa5ce (and at 3767406 where the class differs; git diff 3767406 d8aa5ce over PluginConfig,
// SqliteStore, ConversationService, NotificationService, WaSendBudget, MigrationRunner, UcrmCatalogue and EmailReplyPolicy
// is empty, so the code root may be either release's): lib/MigrationRunner.php (run(): the safe-error list, "Always mark
// as applied", the PARTIAL line's shape; log(): LOG_MAX_BYTES 262144, halved oldest first at a line boundary before the
// next write), lib/SqliteStore.php (create() runs the root's runner over $dataDir/migration.log; appendWithId), migrations/
// 093_price_hi_lead_ask.sql (five objects, one column, its _schema_checks row 6/6 counting names in sqlite_master),
// lib/NotificationService.php (dedupMark: INSERT OR IGNORE, true on an error too — read back here), lib/WaSendBudget.php
// (recordNotify: ledger on, Uganda, the handset evo_instance_<channel>, silent when it writes nothing — counted here),
// lib/FollowUpPolicy.php (threadText/ugandaText: the pin strips the fixed sentences from OUTBOUND rows only),
// lib/EmailReplyPolicy.php (scanForEscalation: "ucc" escalates), cron/followup_scan.php (a conversation opens a follow-up
// only while its customer's last message lies within followup_max_age_hours), tools/seed_knowledge.php and
// lib/KnowledgeSeeder.php (a row not updated_by 'seed' that differs from the seed is reported and left alone).
//
// NEVER A BOOT BY ACCIDENT. 5.18.109 adds 093, and the cases count every boot that applies it (MG-CA1, LK-CA2) or logs a
// WARNING for it (MG-CA2). So this helper makes its own store without the factory (the class's own constructor, reached by
// reflection: create() minus its boot), as rh108-seed did; and setk109 and taxtext109, the ops whose class boots by itself
// (saveOverrides → mirrorToStore → SqliteStore::create), are refused unless every .sql of the code root's migrations/ is
// in the ledger — so a 5.18.109 root over a book without 093 refuses, (bootsafe:apply:093_price_hi_lead_ask.sql) — and
// 092 and 093 each at their own md5, (bootsafe:warn:<file>) otherwise, so that boot applies nothing and logs no WARNING
// for either. Any other file whose md5 differs logs its WARNING as every boot of that root does (production's 071);
// counted (boot_warnings), never refused — and those lines STAY in migration.log: an accepted setk109 or taxtext109 appends
// them (its answer's mlog says how the log moved: same, added:<n>, halved, moved), and its undo puts k and s back, never the
// log (a case that reads the log after one wraps it in mlog_pad/mlog_back's keep, or reads it first). The refusal comes
// before anything is kept or written. Its control is a case of its own (FIXTURES.md F28): the same setk109 refused on a
// 5.18.109 root, accepted on 3767406's, over one book.
//
// KEEP FIRST, PUT BACK BYTE FOR BYTE (rh108-seed's rule, carried). Every op takes keep (an absolute folder of the
// caller's) and tag ([a-z0-9][a-z0-9-]{0,39}). A plant keeps what it is about to change under that tag, mode 0600, before
// it changes anything, and records what it left (<tag>.after). Its undo, given the same keep and tag, puts back what was
// kept, asserts it back, takes the keep away, and says how it found what it put back: "as-planted", "already" or "moved".
// Two plants change one object a boot must be free to change around them (p093trg, stray093): their undo takes away only
// what they planted, and asserts every other object and row of the book unchanged ACROSS the undo (a digest of the book
// with that one object left out, before and after the DROP) — never the book as it was kept, since the boot between the
// plant and its undo is the state under test. KEEP109 reads empty after every case's undo, whatever the case consumed:
// an undo after a run, a repair or a halving puts back all the same and says since=moved. A refusal before the keep
// keeps nothing; one after it leaves the keep, which the same op's undo clears (since=already) — except nd_make and fu_age,
// the two plants of S0, which on a refusal after their keep put the book back themselves and keep nothing (round 3: their
// refusal's message says so after its code). Only nd_make and fu_age, at 109-pre, are made part of S0 — by settle109,
// never by leaving a keep behind. Every keep records the real path of the data folder it was taken from, and every undo
// refuses another folder, (keep:otherdata), before it puts anything back. A book keep is exactly three files (.db — made
// rollback-journal, so no -wal or -shm ever stands beside it — .meta and .after), a file keep three (.meta, .orig where
// the file existed, .after); every answer says how many files its tag holds now (kept_files), so kept109 — which counts
// files — is the sum of kept_files over the tags still kept.
//
//   php rh109-seed.php <code root> <data dir> <ops as JSON: [{"op":…}, …]>
// Environment: DN_VAULT_FILE (into the sandbox, never the live vault), RH109_RANGE (exactly 2567001090) and, for the ops
// that read the pin's own sentences, catalogue or 093 (taxtext109, fu_add, kyc_add, ledger093 from whole, mlog_add where
// the code root carries no 093), the pin's plugin tree from Git (git archive <pin> dishnet-hybrid-sudan), readable by the
// book's owner: RH109_PIN_ROOT where set, else pin/dishnet-hybrid-sudan beside this file (rehearse.sh's $H109/pin/$P). The pin's sentences are read in a child PHP process of their own (the code root's classes and the pin's
// never share one process). Run as the book's owner (uid 1000) under the rehearsal's clock (LD_PRELOAD,
// RH104_CLOCK_FILE): every stamp is the clock's. It refuses where the server could be (the rehearsal's own guard).
//
// The ops (each takes exactly the fields shown, besides op, keep and tag; taxtext109 may add "key"):
//   store_keys109      {"keys":{key: value,…}}  a key in the store row alone (place s) through the store's own load() and
//                                               save(), the row's text kept first (EVU-G1/EVU-B1 in s; '0' present)
//   store_keys109_undo {}                       the row's text put back byte for byte
//   setk109            {"keys":{key: value,…}}  k and its mirror s together through PluginConfig::saveOverrides
//   setk109_undo       {}                       kyc_config.json (bytes and mode, or taken away) and the row put back
//   taxtext109         {"what":"legacy"|"fw"|"other"|"interim"|"fwamt"|"absent"|"mixed"|"mixedfw"[,"key":K]}
//                                               the three tax texts in k and s, through saveOverrides, from the pin's own
//                                               classes or the texts already there, never typed (F12): legacy
//                                               QuoteTaxLine::LEGACY[0]; fw KitTaxNote::DEFAULT_NOTE; other an RH109SECRET-
//                                               sentence with no amount; interim the interim sentence (an O-9 text less
//                                               its amount, or one already interim — sha256 prefix bd5a8cbf75be); fwamt
//                                               Part FW's sentence at the amount the texts carry; absent all three cleared
//                                               (saveOverrides' clear); mixed one key (K, default connection_quote_tax_line)
//                                               set to the interim sentence; mixedfw one key set to fwamt — the other two
//                                               keep theirs. Read back in rb_qw's classes; never a text or an amount printed
//   taxtext109_undo    {}                       as setk109_undo
//   ledger092          {"what":"absent"|"noledger"|"someobjects"}   carried unchanged (MG-G1 on 092)
//   ledger092_undo     {"what":…}               the book put back
//   ledger093          {"what":"absent"|"row094"|"rowafter"|"cks"|"partial"|"coltype"|"colonly"}
//                                               093's ledger, objects and column, the book kept first, one transaction:
//                                               from WHOLE — absent (everything of 093 taken off, the column dropped
//                                               with the views kept byte for byte), rowafter (094_a_later_file.sql after
//                                               093), cks (093's checksum rewritten: UNREPAIRABLE), partial (idx_wph_due
//                                               and the trigger dropped, the _schema_checks row deleted: REPAIRABLE,
//                                               mg093_fix), coltype (lead_ask_at INTEGER: UNREPAIRABLE); from ABSENT —
//                                               row094 (094 after 092), colonly (093's column alone, as 093 adds it)
//   ledger093_undo     {"what":…}               the book put back
//   p093trg            {}                       093 absent from the ledger: a BEFORE INSERT trigger on _schema_checks for
//                                               093 (rh109_p093) aborting with a message the runner does not swallow; the
//                                               next boot logs the runner's own PARTIAL, records 093 at the reviewed md5,
//                                               makes all five objects and the column and writes no _schema_checks row
//                                               (sc=missing objsql=same: mg093_fix, REPAIRABLE)
//   p093trg_undo       {}                       that trigger dropped and nothing else (asserted across the DROP)
//   stray093           {}                       093 absent from the ledger: a TABLE named as 093's last index
//                                               (idx_wph_conv); the next boot logs the runner's own PARTIAL ("there is
//                                               already a table named"), counts the name, writes 6/6 (H12, MAP-rehearse §3.3)
//   stray093_undo      {}                       that table dropped and nothing else (asserted across the DROP): 093 then
//                                               lacks its last index — objsql=part sc=6/6, REPAIRABLE
//   mlog_add           {"lines":[{"kind":"ok"|"partial"|"warning","file":"093"|"092","ago_s":n},…]}
//                                               migration.log kept first (bytes and mode, or its absence), then each line
//                                               appended in the runner's own shape, '[' . date('Y-m-d H:i:s') . '] ' . msg
//   mlog_pad           {"over":n}               migration.log kept first, then padded with lines that name no migration
//                                               to exactly 262144 + n bytes (n 1–4096), MEASURED against the log's real
//                                               size at padding time: refused (mlogpad:long:<size>) where it is that long
//                                               already. Over 262144 the runner's next write halves it first (substr from
//                                               131072, then past the next newline, then its own '--- earlier entries
//                                               trimmed ---' line in front); the answer says, from the padded bytes
//                                               themselves, where that cut falls (cut=), where 093's first PARTIAL line
//                                               starts (paroff093=), how many PARTIAL and OK lines for 093 the cut drops
//                                               and keeps, and where the first kept PARTIAL line will stand after it
//                                               (paroff093_after=, P′: logmig's paroff093 then; '-' where none is kept).
//                                               Only a runner WRITE halves: a boot that applies nothing and logs no
//                                               WARNING leaves the file as padded
//   mlog_back          {}                       migration.log put back byte for byte with its mode, or taken away — after
//                                               EVERY mlog_add or mlog_pad, before reset109 (since=moved after a halving)
//   cq_add, cq_back, whlog_add, whlog_back, sc_add, sc_back
//                                               carried unchanged from rh108-seed (sc_add's row rh109_sc109touch 1/1)
//   wb_add             {"claims":n,"ago_d":d,"ledger":n}   the book kept first: n claims WB<id> through NotificationService::
//                                               dedupMark (fictitious service ids from 109001), their sent_at rewritten
//                                               to d days ago (a fixture: the answer says fixture 1 whenever a claim was
//                                               written); n ledger rows through WaSendBudget::recordNotify(…, 'account',
//                                               'ops_win_back', …) — refused (wbadd:ledger:off) where wa_send_ledger is not
//                                               on, (wbadd:ledger:notable) without wa_auto_sends, (wbadd:ledger:recorded:
//                                               <n>:<m>) where recordNotify recorded fewer than asked (it is silent)
//   wb_drop            {}                       the book kept first: notification_dedup renamed (rh109_notification_dedup)
//   wb_back            {}                       the book put back (for wb_add or wb_drop)
//   nd_make            {}                       where notification_dedup is absent, the book kept first and the table made
//                                               by NotificationService::dedupMark('RH109-nd-0') — production's reading
//                                               (the table there, 0 claims); where present, nothing written, nothing kept.
//                                               A refusal after its keep, (nd:notmade) — the code also given to anything
//                                               else that threw there (round 4) — puts the book back itself
//   fu_age             {"beyond_h":h[,"phones":["NN",…]][,"jobs_root":R]}
//                                               F16 (decided): followup_enabled and followup_auto_send are turned on at
//                                               109-pre, so first every conversation the chain left inside
//                                               followup_scan's window — or that the clock would carry into it, its
//                                               customer's last message not yet beyond followup_max_age_hours — is aged
//                                               out: the book kept first, then in one transaction each such
//                                               wa_conversations.last_customer_at, and the copy of it every OPEN enquiry
//                                               follow-up holds, moved back by one common shift so that the newest lies a
//                                               minute before max_age + h hours ago (h 24–2000). Selected by the scan's
//                                               own text comparison; a stamp that is not a time is refused (fuage:
//                                               unparsed). On Uganda that leaves master's pass nothing to send: the scan
//                                               opens nothing, the run's due() skips a row whose copy is stale, the sender
//                                               closes an approved enquiry draft 'expired' when its conversation is stale;
//                                               off Uganda none of the last two holds, so open rows or approved drafts
//                                               there are refused (fuage:notug). Quote follow-ups are QuoteChase's and
//                                               untouched. Nothing to age: nothing written, nothing kept (fuage=none).
//                                               The answer records what moved, in full (round 3): ids_all and fuids_all
//                                               (every id; ids/fuids the first 40, ids_sha/fuids_sha the sha16 of all)
//                                               and shift_s, the exact seconds (old stamp = new + shift_s). The max age is
//                                               the jobs' own (jobs_root, R: the INSTALLED plugin root, whose
//                                               data/config.json PluginConfig reads first; without it the code root's):
//                                               max_age_h, max_from (p, d, k or default — the last file holding the key),
//                                               max_unread (files this process cannot read, ignored as PluginConfig ignores
//                                               them) and cfgroot (jobs|code). phones, a case's own conversations (F16's
//                                               per-case rule): the rows aged must be exactly theirs, refused before the
//                                               keep otherwise — (fuage:phone:<nn>:0) no conversation on that number,
//                                               (fuage:others:<n>) anything else inside the window, (fuage:notinwin:<n>)
//                                               numbers none of whose conversations lies in it. A refusal after the keep — (fuage:notmoved),
//                                               (fuage:notaged:…), or (fuage:failed) for anything else that threw
//                                               there (round 4) — puts the book back itself and keeps nothing
//   fu_age_back        {}                       the book put back
//   settle109          {"for":"nd_make"|"fu_age"[,"jobs_root":R]}   a 109-pre plant made part of S0, only where it kept the book: what it
//                                               planted asserted there (nd_make: the table and its one row; fu_age: no
//                                               conversation and no open enquiry follow-up inside the window, no approved
//                                               enquiry draft whose conversation is), its keep taken away — so KEEP109
//                                               reads empty at S0. fu_add is never settled: it plants on a copy alone.
//                                               For fu_age, jobs_root as fu_age's; the answer carries max_age_h and max_from
//   nd_back            {}                       the book put back
//   kyc_add            {"rows":[{"as":"withheld"|"kit","active":true|false|null},…]}   the book kept first: hardware-list
//                                               rows through SqliteStore::appendWithId('kyc_devices.json'), titled with
//                                               the pin's catalogue name (withheld: the withheld product's first match;
//                                               kit: the standard kit's), is_active as given (null: the key left out)
//   kyc_back           {}                       the book put back
//   fu_add             {"threads":n,"ago_h":h[,"jobs_root":R]}
//                                               ON A COPY ONLY — a data folder holding the marker .rh109-copy, which no
//                                               master pass reads (refused elsewhere: fuadd:notcopy), so that the live book
//                                               never holds these numbers and no range sweep meets them: the copy's book
//                                               kept first, n enquiry threads (phones 2567001090 60–69), each an inbound
//                                               row (no escalation word) and the assistant's reply carrying
//                                               QuoteTaxLine::LEGACY[0] (the pin's), h hours ago. Three ways (round 3):
//                                               window=out where h lies a day or more beyond followup_max_age_hours (F16's
//                                               revived follow-ups, read by rh109-read.php fu); window=in where it lies an
//                                               hour or more inside (the window reading's positive control: rh109q.py fuwin
//                                               finds it; past_quiet=1 where h >= FollowUpPolicy::SCHEDULE[1], quiet_h, so
//                                               the scan's own SQL counts it too); between, refused before anything is kept
//                                               (fuadd:edge:<h>:<max>). The max age as fu_age reads it (jobs_root)
//   fu_back            {}                       the copy's book put back — a copy only, as fu_add: refused (fuback:notcopy)
//                                               where the folder holds no .rh109-copy, and (keep:otherdata) where the keep
//                                               was taken from another folder
//   kb_edit            {"key":K}                the book kept first: knowledge_items' row K, still as seeded, made hand-
//                                               edited (updated_by an RH109SECRET- label; its text unchanged)
//   kb_back            {}                       the book put back
//
// Keys (store_keys109, setk109): Part QF's two switches, its three YES settings and K, Q and W.1 (carried); Parts E, V
// and U's three switches; Part E's four settings (existing_customer_scope a word of at most eight letters; the two hours a
// number of at most four digits or a word; existing_customer_reply_text an RH109SECRET- text of at most 300 bytes with no
// escalation word, judged by the code root's EmailReplyPolicy::scanForEscalation); ai_plan_exclude_ids
// (/^[0-9a-z,]{1,40}$/, so that "12,x" is plantable). The three tax keys are refused here: taxtext109 writes them. Every
// name, message and text carries RH109SECRET-, and a run of seven digits or more in any of them is a number of the
// rehearsal's own range in its canonical form (2567001090NN), as every phone is.
//
// Prints one line of JSON: the last op's fields at the top level — always op, fixture, places, kept, what and kept_files
// (how many files its tag holds in the keep after it) — then "ops", "at" (the clock's time), "uid" and "done" (every
// op's). Nothing of this helper's is ever written under /tmp (round 3: the euid fallback reads /proc/self/status; a file
// is replaced through a file beside it in its own folder). Counts, ids, key names, fixed words, UTC times and the
// first 16 hex of sha256s — never a name, a phone, a text, an amount or a value. Exit 2: refused before anything was
// opened; 3: refused after N ops.
//
// REFUSAL CODES. The refusal goes to stderr as 'refused after N: <Class> <message>', the message lowercased and stripped
// to [a-z0-9_ :.()-] (so no text of the book can ride out on it), and rehearse.sh's seed109 then keeps its first 160
// bytes with every other byte made '_'. A case therefore never matches the prose: every refusal a case relies on carries
// a code in parentheses straight after the op's name — (bootsafe:apply:<file>), (bootsafe:warn:<file>),
// (bootsafe:noledger), (bootsafe:nomigrations), (bootsafe:unread:<file>), (wbadd:ledger:off), (wbadd:ledger:notable),
// (wbadd:ledger:recorded:<n>:<m>), (fuadd:notcopy), (fuadd:edge:<h>:<max>), (fuback:notcopy), (fuage:unparsed),
// (fuage:notug), (fuage:maxage), (fuage:notable), (fuage:phone:<nn>:0), (fuage:others:<n>), (fuage:notinwin:<n>),
// (fuage:notmoved), (fuage:notaged:<w>:<ow>:<al>:<n>), (fuage:failed), (nd:notmade), (mlogpad:long:<size>),
// (mlog:notlines), (ledger093:notwhole), (ledger093:notabsent), (p093:inledger), (settle:for), (settle:nd),
// (settle:fuage:<w>:<ow>:<al>), (keep:kept), (keep:notone), (keep:otherdata) — which both strippings leave whole and which
// lies inside the first 160 bytes (the longest prefix, '…: RuntimeException back: (keep:otherdata)', is under 70).
// Round 4: no refusal of nd_make or fu_age after their keep, and none of the book keep itself, goes out without a code —
// whatever threw (a busy book, a class of the code root's, the SQLite3 extension): nd_make's carries (nd:notmade) and
// fu_age's (fuage:failed) before its message where the message holds no code of its own, and the book keep's (keep:notone),
// its own files taken away first (nothing kept). Before the keep: every bootsafe:, wbadd:ledger:off and :notable, fuadd:,
// fuback:, fuage: but notmoved, notaged and failed, mlogpad:, mlog:, ledger093:, p093:, keep:kept, keep:notone. After it:
// wbadd:ledger:recorded (its keep stands: wb_back), and fuage:notmoved, fuage:notaged, fuage:failed, nd:notmade (the book
// put back, nothing kept — or, where that put-back itself failed, said so: the op's undo clears it). By an undo or a settle,
// the plant's keep left as it stood: keep:otherdata, fuback:notcopy, settle:. HOURS (round 4): max_age_h is the jobs' own
// value, a JSON integer where whole, else the float written with serialize_precision -1 (the shortest form that reads back as
// the same double — what rh109q.py prints, through sd109, as repr), so the PHP and Python windows compare to the bit; the
// scan's default is read from the jobs' own cron/followup_scan.php, never typed. PHP 7.4 syntax.
declare(strict_types=1);
ini_set('display_errors', 'stderr');
ini_set('serialize_precision', '-1');   // round 4: json_encode writes a float as the shortest form that reads back the same

const RH109_MARK = 'RH109SECRET-';
const RH109_RANGE = '2567001090';
const RH109_SW = ['quote_fees_enabled', 'connection_quote_full_enabled', 'quoted_no_prices_enabled', 'connection_quote_enabled', 'ai_burst_merge_enabled'];
const RH109_YES = ['connection_quote_yes_hours', 'connection_quote_yes_reply', 'connection_quote_yes_reply_unsure'];
const RH109_EVU = ['existing_customer_enabled', 'winback_ended_enabled', 'customer_standing_enabled'];
const RH109_E4 = ['existing_customer_scope', 'existing_customer_reply_hours', 'existing_customer_alert_cooldown_hours', 'existing_customer_reply_text'];
const RH109_O15 = 'ai_plan_exclude_ids';
const RH109_PROSE = ['connection_quote_yes_reply', 'connection_quote_yes_reply_unsure', 'existing_customer_reply_text'];
const RH109_TAX = ['ai_fact_kit_taxes', 'ai_fact_prices', 'connection_quote_tax_line'];
const RH109_OPS = ['store_keys109', 'store_keys109_undo', 'setk109', 'setk109_undo', 'taxtext109', 'taxtext109_undo',
                   'ledger092', 'ledger092_undo', 'ledger093', 'ledger093_undo', 'p093trg', 'p093trg_undo', 'stray093', 'stray093_undo',
                   'mlog_add', 'mlog_pad', 'mlog_back', 'cq_add', 'cq_back', 'whlog_add', 'whlog_back', 'sc_add', 'sc_back',
                   'wb_add', 'wb_drop', 'wb_back', 'nd_make', 'nd_back', 'kyc_add', 'kyc_back', 'fu_add', 'fu_back',
                   'fu_age', 'fu_age_back', 'kb_edit', 'kb_back', 'settle109'];
const RH109_FIELDS = ['store_keys109' => ['keys'], 'setk109' => ['keys'], 'taxtext109' => ['what'],
                      'ledger092' => ['what'], 'ledger092_undo' => ['what'], 'ledger093' => ['what'], 'ledger093_undo' => ['what'],
                      'mlog_add' => ['lines'], 'mlog_pad' => ['over'], 'cq_add' => ['rows'], 'whlog_add' => ['records'],
                      'wb_add' => ['claims', 'ago_d', 'ledger'], 'kyc_add' => ['rows'], 'fu_add' => ['threads', 'ago_h'], 'kb_edit' => ['key'],
                      'fu_age' => ['beyond_h'], 'settle109' => ['for']];
const RH109_SETTLE = ['nd_make', 'fu_age'];   // the two 109-pre plants that become S0 (fu_add plants on a copy alone)
const RH109_OPTIONAL = ['taxtext109' => ['key'], 'fu_age' => ['phones', 'jobs_root'], 'fu_add' => ['jobs_root'], 'settle109' => ['jobs_root']];
const RH109_TAXWHAT = ['legacy', 'fw', 'other', 'interim', 'fwamt', 'absent', 'mixed', 'mixedfw'];
const RH109_L093 = ['absent', 'row094', 'rowafter', 'cks', 'partial', 'coltype', 'colonly'];
const RH109_F092 = '092_wa_no_ai.sql';
const RH109_O092 = ['wa_no_ai', 'idx_wna_active', 'wna_never_deleted', 'wna_identity_fixed', 'wna_lift_once'];
const RH109_T092 = ['wna_never_deleted', 'wna_identity_fixed', 'wna_lift_once'];
const RH109_F093 = '093_price_hi_lead_ask.sql';
const RH109_F017 = '017_wa_conversation_store.sql';
const RH109_O093 = ['wa_price_hi' => 'table', 'idx_wph_anchor' => 'index', 'idx_wph_due' => 'index', 'idx_wph_conv' => 'index', 'wph_phone_erase_only' => 'trigger'];
const RH109_F094 = '094_a_later_file.sql';   // the repair harness's own name for a later file (scripts/harness/repair-093/run.sh)
const RH109_X32 = '0123456789abcdef0123456789abcdef';   // a checksum no file has (the repair harness's X32)
const RH109_TRG = 'rh109_p093';
const RH109_TRG_SQL = "CREATE TRIGGER rh109_p093 BEFORE INSERT ON _schema_checks WHEN NEW.migration = '093_price_hi_lead_ask.sql' BEGIN SELECT RAISE(ABORT, 'rh109 planted partial'); END";
const RH109_STRAY = 'idx_wph_conv';   // 093's last index (its CREATE INDEX is the file's fourth object)
const RH109_STRAY_SQL = 'CREATE TABLE idx_wph_conv (rh109 INTEGER)';
const RH109_INTERIM_SHA = 'bd5a8cbf75be';   // the interim sentence's sha256 prefix (the script's QF_INTERIM_SHA), never the text
const RH109_BADTIME = 'RH109 not a time';
const RH109_SC = 'rh109_sc109touch';   // no RH109SECRET- mark: LK-CA2 prints every _schema_checks name in the run
const RH109_WHMAX = 300;
const RH109_LOGMAX = 262144;           // MigrationRunner::LOG_MAX_BYTES
const RH109_ND = 'RH109-nd-0';         // nd_make's one non-WB key (no mark: never printed, never a claim)
const RH109_WBFROM = 109001;           // wb_add's fictitious service ids
const RH109_KBLABEL = 'RH109SECRET- edited by hand (kb_edit)';

// ── the ops' shape: judged, never echoed ──
function rh109_dir($v): bool { return is_string($v) && $v !== '' && $v[0] === '/' && strpos($v . '/', '/../') === false && is_dir($v); }
function rh109_list($v): bool { return is_array($v) && $v !== [] && array_keys($v) === range(0, count($v) - 1); }
function rh109_object($v): bool { return is_array($v) && $v !== [] && array_keys($v) !== range(0, count($v) - 1); }
function rh109_tag(array $o): bool { return rh109_dir($o['keep'] ?? null) && is_string($o['tag'] ?? null) && preg_match('/^[a-z0-9][a-z0-9-]{0,39}$/', $o['tag']) === 1; }
function rh109_phone($v): bool { return is_string($v) && preg_match('/^\+?' . RH109_RANGE . '[0-9]{2}$/', $v) === 1; }

/** A text of the rehearsal's: the mark, valid UTF-8, no control character, at most MAX bytes, a run of seven digits or more only a number of the range. */
function rh109_text($v, int $max): bool
{
    if (!is_string($v) || strpos($v, RH109_MARK) === false || strlen($v) > $max || preg_match('/[\x00-\x1f\x7f]/', $v) === 1 || preg_match('//u', $v) !== 1) return false;
    if (preg_match_all('/[0-9]{7,}/', $v, $m)) {
        foreach ($m[0] as $d) if (preg_match('/^' . RH109_RANGE . '[0-9]{2}$/', $d) !== 1) return false;
    }
    return true;
}

/** A switch's or an hours' value: a number of at most four digits, or a word of at most eight letters ('' where EMPTY). */
function rh109_token($v, bool $empty): bool
{
    if (is_int($v)) return $v > -10000 && $v < 10000;
    return is_string($v) && preg_match($empty ? '/^(?:[0-9]{1,4}|[A-Za-z]{1,8}|)$/' : '/^(?:[0-9]{1,4}|[A-Za-z]{1,8})$/', $v) === 1;
}

/** '' when KEY=VALUE is a plant this helper writes in store_keys109 (EMPTY) or setk109, else why not. */
function rh109_keybad(string $k, $v, bool $empty): string
{
    if (in_array($k, RH109_TAX, true)) return 'the three tax keys are written by taxtext109 alone';
    if (!in_array($k, array_merge(RH109_SW, RH109_YES, RH109_EVU, RH109_E4, [RH109_O15]), true)) {
        return "a key that is not one of Part QF's switches or YES settings, K, Q, W.1, Parts E, V and U's switches, Part E's four settings or ai_plan_exclude_ids";
    }
    if (in_array($k, RH109_PROSE, true)) return rh109_text($v, 300) ? '' : 'a reply text is an ' . RH109_MARK . ' text of at most 300 bytes with no number outside the range';
    if ($k === RH109_O15) return (is_string($v) && preg_match('/^[0-9a-z,]{1,40}$/', $v) === 1) ? '' : 'ai_plan_exclude_ids takes digits, small letters and commas, 1 to 40 of them';
    if ($k === 'existing_customer_scope') {
        return (is_string($v) && preg_match($empty ? '/^(?:[A-Za-z]{1,8}|)$/' : '/^[A-Za-z]{1,8}$/', $v) === 1) ? '' : 'the scope is a word of at most eight letters' . ($empty ? " or ''" : '');
    }
    return rh109_token($v, $empty) ? '' : 'a switch or the hours take a number of at most four digits or a word of at most eight letters' . ($empty ? '' : ', never empty (saveOverrides clears on empty)');
}

/** '' when the op is the rehearsal's own and well formed, else why not. */
function rh109_bad(array $o): string
{
    $op = (string)($o['op'] ?? '');
    if (!in_array($op, RH109_OPS, true)) return 'an op this helper does not know';
    $fields = RH109_FIELDS;   // a constant's element is read through a variable: isset() on a constant is PHP 8's alone
    $optional = RH109_OPTIONAL;
    $opt = array_key_exists($op, $optional) ? $optional[$op] : [];
    $want = array_merge(['op', 'keep', 'tag'], array_key_exists($op, $fields) ? $fields[$op] : []);
    $have = array_map('strval', array_keys($o));
    $have = array_values(array_diff($have, $opt));
    sort($want);
    sort($have);
    if ($have !== $want) return $op . ' takes exactly: ' . implode(', ', $want) . ($opt !== [] ? ' (and may take ' . implode(', ', $opt) . ')' : '');
    if (!rh109_tag($o)) return 'a keep folder and a tag are needed';
    switch ($op) {
        case 'store_keys109':
        case 'setk109':
            if (!rh109_object($o['keys'])) return $op . ' needs keys, an object';
            foreach ($o['keys'] as $k => $v) {
                $w = rh109_keybad((string)$k, $v, $op === 'store_keys109');
                if ($w !== '') return $w;
            }
            return '';
        case 'taxtext109':
            if (!in_array($o['what'], RH109_TAXWHAT, true)) return 'what is one of ' . implode(', ', RH109_TAXWHAT);
            if (array_key_exists('key', $o)) {
                if (!in_array($o['what'], ['mixed', 'mixedfw'], true)) return 'key goes with mixed or mixedfw only';
                if (!in_array($o['key'], RH109_TAX, true)) return 'key is one of the three tax keys';
            }
            return '';
        case 'ledger092':
        case 'ledger092_undo':
            return in_array($o['what'], ['absent', 'noledger', 'someobjects'], true) ? '' : 'what is absent, noledger or someobjects';
        case 'ledger093':
        case 'ledger093_undo':
            return in_array($o['what'], RH109_L093, true) ? '' : 'what is one of ' . implode(', ', RH109_L093);
        case 'mlog_add':
            if (!rh109_list($o['lines']) || count($o['lines']) > 10) return 'lines is a list of one to ten';
            foreach ($o['lines'] as $l) {
                if (!rh109_object($l)) return 'a line is an object';
                $f = array_map('strval', array_keys($l));
                sort($f);
                if ($f !== ['ago_s', 'file', 'kind']) return 'a line takes kind, file and ago_s';
                if (!in_array($l['kind'], ['ok', 'partial', 'warning'], true)) return 'kind is ok, partial or warning';
                if (!in_array($l['file'], ['092', '093'], true)) return 'file is 092 or 093';
                if (!is_int($l['ago_s']) || $l['ago_s'] < 0 || $l['ago_s'] > 2592000) return 'ago_s is whole seconds, up to 30 days';
            }
            return '';
        case 'mlog_pad':
            return (is_int($o['over']) && $o['over'] >= 1 && $o['over'] <= 4096) ? '' : 'over is a whole number from 1 to 4096: the bytes beyond 262144 the log is padded to';
        case 'cq_add':
            if (!rh109_list($o['rows']) || count($o['rows']) > 20) return 'rows is a list of one to twenty';
            foreach ($o['rows'] as $r) {
                if (!rh109_object($r)) return 'a row is an object';
                if (array_diff(array_map('strval', array_keys($r)), ['phone', 'name', 'cq', 'form', 'ago_s', 'sent_at']) !== []) return 'a row takes phone, name, cq, form, and ago_s or sent_at';
                foreach (['phone', 'name', 'cq', 'form'] as $k) if (!array_key_exists($k, $r)) return 'a row needs ' . $k;
                if (!rh109_phone($r['phone'])) return "a phone outside the rehearsal's own range";
                if (!rh109_text($r['name'], 80)) return 'a name is an ' . RH109_MARK . ' text with no number outside the range';
                if ($r['cq'] !== 0 && $r['cq'] !== 1) return 'cq is 0 or 1';
                if (!in_array($r['form'], ['plain', 'escaped'], true)) return 'form is plain or escaped';
                if (array_key_exists('ago_s', $r) === array_key_exists('sent_at', $r)) return 'a row takes exactly one of ago_s and sent_at';
                if (array_key_exists('ago_s', $r) && !(is_int($r['ago_s']) && $r['ago_s'] >= 0 && $r['ago_s'] <= 2592000)) return 'ago_s is whole seconds, up to 30 days';
                if (array_key_exists('sent_at', $r) && $r['sent_at'] !== RH109_BADTIME) return 'sent_at is only ever the one text that is not a time';
            }
            return '';
        case 'whlog_add':
            if (!rh109_list($o['records']) || count($o['records']) > 20) return 'records is a list of one to twenty';
            foreach ($o['records'] as $r) {
                if (!rh109_object($r)) return 'a record is an object';
                $f = array_map('strval', array_keys($r));
                sort($f);
                if ($f !== ['message', 'received_at']) return 'a record takes received_at and message';
                if (!is_string($r['received_at']) || preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}(?:[+-][0-9]{2}:[0-9]{2})?$/', $r['received_at']) !== 1) {
                    return 'received_at is Y-m-d H:i:s, zone-less or naming its offset';
                }
                if (!rh109_text($r['message'], 200)) return 'a message is an ' . RH109_MARK . ' text with no number outside the range';
            }
            return '';
        case 'wb_add':
            foreach (['claims' => 20, 'ago_d' => 400, 'ledger' => 20] as $k => $max) {
                if (!is_int($o[$k]) || $o[$k] < 0 || $o[$k] > $max) return $k . ' is a whole number from 0 to ' . $max;
            }
            return ($o['claims'] + $o['ledger'] > 0) ? '' : 'wb_add plants at least one claim or one ledger row';
        case 'kyc_add':
            if (!rh109_list($o['rows']) || count($o['rows']) > 10) return 'rows is a list of one to ten';
            foreach ($o['rows'] as $r) {
                if (!is_array($r)) return 'a row is an object';
                $f = array_map('strval', array_keys($r));
                sort($f);
                if ($f !== ['active', 'as']) return 'a row takes as and active';
                if (!in_array($r['as'], ['withheld', 'kit'], true)) return 'as is withheld or kit';
                if (!($r['active'] === null || is_bool($r['active']))) return 'active is true, false or null (the key left out)';
            }
            return '';
        case 'fu_add':
            if (!is_int($o['threads']) || $o['threads'] < 1 || $o['threads'] > 10) return 'threads is a whole number from 1 to 10';
            if (!is_int($o['ago_h']) || $o['ago_h'] < 1 || $o['ago_h'] > 8760) return 'ago_h is whole hours, up to a year';
            return rh109_jobsroot($o);
        case 'kb_edit':
            return (is_string($o['key']) && preg_match('/^[A-Z][A-Z0-9_]{2,60}$/', $o['key']) === 1) ? '' : 'key is an item_key in capitals';
        case 'fu_age':
            if (!(is_int($o['beyond_h']) && $o['beyond_h'] >= 24 && $o['beyond_h'] <= 2000)) return 'beyond_h is whole hours from 24 to 2000: how far beyond followup_max_age_hours the newest aged stamp lies';
            if (array_key_exists('phones', $o)) {   // a case's own conversation(s): F16's per-case rule (round 3)
                if (!rh109_list($o['phones']) || count($o['phones']) > 10) return 'phones is a list of one to ten';
                foreach ($o['phones'] as $nn) {
                    if (!is_string($nn) || preg_match('/^[0-9]{2}$/', $nn) !== 1) return "a phone is the two digits NN of the rehearsal's own number +" . RH109_RANGE . 'NN, as a string';
                }
                if (count(array_unique($o['phones'])) !== count($o['phones'])) return 'a phone is named twice';
            }
            return rh109_jobsroot($o);
        case 'settle109':
            if (!in_array($o['for'], RH109_SETTLE, true)) return 'for is nd_make or fu_age: the two plants 109-pre makes part of S0 (fu_add plants on a copy alone and is never settled)';
            if (array_key_exists('jobs_root', $o) && $o['for'] !== 'fu_age') return 'jobs_root goes with for fu_age alone';
            return rh109_jobsroot($o);
    }
    return '';   // the undos, the backs, p093trg, stray093, sc_add, wb_drop and nd_make take keep and tag alone
}

/**
 * '' where the op names no jobs_root, or names the INSTALLED plugin's root as the four follow-up jobs run from it (round 3):
 * an absolute folder of the sandbox holding lib/PluginConfig.php and cron/followup_scan.php — the jobs' own pluginRoot,
 * whose data/config.json PluginConfig reads first (place p), so that followup_max_age_hours is read here as the jobs read it.
 */
function rh109_jobsroot(array $o): string
{
    if (!array_key_exists('jobs_root', $o)) return '';
    $j = is_string($o['jobs_root']) ? rtrim($o['jobs_root'], '/') : '';
    if (!rh109_dir($j) || preg_match('#/data/ucrm/|/opt/dishnet/|/root/dnb-#', $j . '/') === 1) return 'jobs_root is an absolute folder of the sandbox';
    foreach (['lib/PluginConfig.php', 'cron/followup_scan.php'] as $f) {
        if (!is_file($j . '/' . $f)) return 'jobs_root holds no ' . $f . ': not a plugin root the follow-up jobs run from';
    }
    return '';
}

/** The root whose data/config.json the max age is read through: the op's jobs_root where given, else the code root. */
function rh109_cfgroot(array $o, string $root): string { return array_key_exists('jobs_root', $o) ? rtrim((string)$o['jobs_root'], '/') : $root; }

/**
 * Hours as the answer gives them (round 4): a whole number as a JSON integer, else the float itself, which json_encode writes
 * under serialize_precision -1 as the shortest form that reads back as the same double — so sd109's Python reading of it is
 * the same repr rh109q.py fuwin and fumax print (hours_word). $fuMax has refused 1e9 hours or more, and a fraction with no
 * plain decimal form, before any answer carries them.
 */
function rh109_hours(float $h) { return $h == floor($h) ? (int)$h : $h; }

/** FollowUpPolicy::SCHEDULE[1], read from the code root's text exactly as rh109q.py fuwin reads it (never loaded). */
function rh109_quiet(string $root): int
{
    $t = @file_get_contents($root . '/lib/FollowUpPolicy.php');
    if (!is_string($t) || preg_match_all('/const SCHEDULE = \[1 => ([0-9]+)/', $t, $m) !== 1) throw new RuntimeException("the code root's FollowUpPolicy::SCHEDULE could not be read");
    return (int)$m[1][0];
}

/** The real path of the data folder this run works on: every keep records it, and no undo puts anything back elsewhere. */
function rh109_here(): string { return (string)($GLOBALS['RH109_DATA'] ?? ''); }

/** A message already carrying a refusal code of this helper's — the families rehearse.sh's seedcode109 reads (round 4). */
function rh109_coded(string $m): bool { return preg_match('/\((bootsafe|wbadd|fuadd|fuback|fuage|nd|mlogpad|mlog|ledger093|p093|settle|keep):[a-z]/', $m) === 1; }

/** How many files TAG holds in the keep folder (a book keep: .db, .meta and .after; a file keep: .meta, .orig and .after). */
function rh109_keptfiles(string $keep, string $tag): int
{
    $n = 0;
    foreach (scandir($keep) ?: [] as $f) if (strpos($f, $tag . '.') === 0) $n++;
    return $n;
}

function rh109_euid(): int
{
    if (function_exists('posix_geteuid')) return (int)posix_geteuid();
    // never a file of this helper's under /tmp (round 3: a step's /tmp files must not reach its snapshot): the kernel's own
    // record of this process, its effective uid the second field of Uid:
    $st = @file_get_contents('/proc/self/status');
    if (is_string($st) && preg_match('/^Uid:\s+[0-9]+\s+([0-9]+)/m', $st, $m) === 1) return (int)$m[1];
    return -1;
}

function rh109_sha(string $f): string
{
    clearstatcache();
    if (is_file($f)) { $h = @hash_file('sha256', $f); return is_string($h) ? $h : 'unread'; }
    return file_exists($f) ? 'other' : 'absent';
}

function rh109_shaof(?string $c): string { return $c === null ? 'absent' : hash('sha256', $c); }
function rh109_s16(string $h): string { return strlen($h) === 64 ? substr($h, 0, 16) : $h; }

/** How an undo found what it put back: as kept (already), as its plant left it (as-planted), or neither (moved). */
function rh109_since(string $now, string $kept, string $after): string
{
    if ($now === $kept) return 'already';
    return ($after !== '' && $now === $after) ? 'as-planted' : 'moved';
}

/** A kept file of the caller's folder: made new (never over one that is there), mode 0600, written whole. */
function rh109_put0600(string $f, string $c): void
{
    $h = @fopen($f, 'x');
    if ($h === false) throw new RuntimeException('keep: (keep:kept) that tag is kept already, or the keep folder cannot be written');
    @chmod($f, 0600);
    $ok = fwrite($h, $c) === strlen($c);
    fclose($h);
    if (!$ok) throw new RuntimeException('keep: a kept file was not written whole');
}

/** The kept meta under KEEP/TAG for KIND, or an exception: an undo needs exactly what its plant kept. */
function rh109_meta(string $keep, string $tag, string $kind): array
{
    $raw = @file_get_contents($keep . '/' . $tag . '.meta');
    $m = is_string($raw) ? json_decode($raw, true) : null;
    if (!is_array($m) || ($m['kind'] ?? '') !== $kind) throw new RuntimeException('back: nothing is kept under that tag for this kind');
    if ((string)($m['data'] ?? '') !== rh109_here() || rh109_here() === '') throw new RuntimeException('back: (keep:otherdata) that tag was kept from another data folder — nothing put back here');
    return $m;
}

/** What the plant recorded it left (sha256s or a digest), or nothing where it refused before it could say. */
function rh109_after(string $keep, string $tag): array
{
    $raw = @file_get_contents($keep . '/' . $tag . '.after');
    $a = is_string($raw) ? json_decode($raw, true) : null;
    return is_array($a) ? $a : [];
}

function rh109_unkeep(string $keep, string $tag): void
{
    foreach (['meta', 'after', 'orig', 'k', 's', 'db', 'db-journal', 'db-wal', 'db-shm'] as $x) @unlink($keep . '/' . $tag . '.' . $x);
}

/** PATH replaced by CONTENT through a file beside it and a rename, its mode MODE (the owner is this process's: uid 1000's). */
function rh109_replace(string $path, string $content, int $mode): void
{
    $tmp = dirname($path) . '/.rh109-' . getmypid() . '-' . bin2hex(random_bytes(4));
    if (@file_put_contents($tmp, $content) !== strlen($content)) { @unlink($tmp); throw new RuntimeException('write: not written whole'); }
    if (!@chmod($tmp, $mode) || !@rename($tmp, $path)) { @unlink($tmp); throw new RuntimeException('write: not put in place'); }
    clearstatcache();
}

/** The store, made by the class's own constructor — create() minus its boot (no migration runs, nothing is imported). */
function rh109_store(string $data): SqliteStore
{
    $pdo = new PDO('sqlite:' . $data . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]);
    $pdo->exec('PRAGMA busy_timeout = 5000');
    $r = new ReflectionClass('SqliteStore');
    $s = $r->newInstanceWithoutConstructor();
    $c = $r->getConstructor();
    $c->setAccessible(true);
    $c->invoke($s, $pdo, $data);
    return $s;
}

/**
 * The book's logical digest: every schema object's SQL text, then every table's rows in rowid order — 16 hex (rh108-seed's),
 * with the objects named in SKIP ("type:name") left out, schema and rows, for the undos that take away one object alone.
 */
function rh109_bookdig(PDO $p, array $skip = []): string
{
    $h = hash_init('sha256');
    $objs = [];
    foreach ($p->query("SELECT type, name, tbl_name, sql FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name")->fetchAll(PDO::FETCH_NUM) as $o) {
        if (!in_array((string)$o[0] . ':' . (string)$o[1], $skip, true)) $objs[] = $o;
    }
    foreach ($objs as $o) hash_update($h, json_encode($o) . "\n");
    foreach ($objs as $o) {
        if ($o[0] !== 'table') continue;
        $st = $p->query('SELECT * FROM "' . str_replace('"', '""', (string)$o[1]) . '"');
        while (($r = $st->fetch(PDO::FETCH_NUM)) !== false) hash_update($h, json_encode($r, JSON_PARTIAL_OUTPUT_ON_ERROR) . "\n");
    }
    return substr(hash_final($h), 0, 16);
}

function rh109_has(PDO $p, string $t): bool
{
    $s = $p->prepare("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?");
    $s->execute([$t]);
    return $s->fetchColumn() !== false;
}

/** The object named N: [type, sql] or null. */
function rh109_obj(PDO $p, string $n): ?array
{
    $s = $p->prepare('SELECT type, sql FROM sqlite_master WHERE name = ?');
    $s->execute([$n]);
    $r = $s->fetch(PDO::FETCH_NUM);
    return is_array($r) ? [(string)$r[0], (string)$r[1]] : null;
}

/** The views, name => SQL text, and a DROP COLUMN between them made again byte for byte (repair harness's dropcol, run.sh). */
function rh109_dropcol(PDO $p): void
{
    $q = "SELECT name, sql FROM sqlite_master WHERE type = 'view' ORDER BY name";
    $v = $p->query($q)->fetchAll(PDO::FETCH_KEY_PAIR);
    foreach ($v as $n => $s) $p->exec('DROP VIEW "' . str_replace('"', '""', (string)$n) . '"');
    $p->exec('ALTER TABLE wa_conversations DROP COLUMN lead_ask_at');
    foreach ($v as $s) $p->exec((string)$s);
    if ($p->query($q)->fetchAll(PDO::FETCH_KEY_PAIR) !== $v) throw new RuntimeException('the views did not come back byte for byte around the dropped column');
}

/**
 * The pin's plugin tree from Git, checked to be the rehearsal's and to hold what the ops read: RH109_PIN_ROOT where it is
 * set, else the tree the harness unpacks beside this file (its folder's pin/dishnet-hybrid-sudan — rehearse.sh's
 * pinroot109, $H109/pin/$P, with this file copied into $H109).
 */
function rh109_pin(): string
{
    $p = rtrim((string)getenv('RH109_PIN_ROOT'), '/');
    if ($p === '') $p = __DIR__ . '/pin/dishnet-hybrid-sudan';
    if (!rh109_dir($p) || preg_match('#/data/ucrm/|/opt/dishnet/|/root/dnb-#', $p . '/') === 1) throw new RuntimeException('RH109_PIN_ROOT must name the pin tree in the sandbox');
    foreach (['lib/QuoteTaxLine.php', 'lib/KitTaxNote.php', 'lib/ConnectionQuote.php', 'assets/shop/catalogue.json', 'migrations/' . RH109_F093, 'migrations/' . RH109_F017] as $f) {
        if (!is_file($p . '/' . $f)) throw new RuntimeException('RH109_PIN_ROOT holds no ' . $f);
    }
    return $p;
}

/** The pin's own sentences, read in a child process of their own (never typed; the code root's classes never meet them). */
function rh109_pintext(): array
{
    static $memo = null;
    if ($memo !== null) return $memo;
    $pin = rh109_pin();
    $code = 'foreach (["QuoteTaxLine", "KitTaxNote", "ConnectionQuote"] as $c) require_once $argv[1] . "/lib/" . $c . ".php";'
          . ' echo json_encode(["fw" => KitTaxNote::DEFAULT_NOTE, "cq" => ConnectionQuote::DEFAULT_TAX_LINE, "text" => QuoteTaxLine::TEXT,'
          . ' "legacy0" => QuoteTaxLine::LEGACY[0], "old" => array_values(array_merge(KitTaxNote::LEGACY, QuoteTaxLine::LEGACY, [ConnectionQuote::LEGACY_TAX_LINE]))]);';
    $pr = proc_open([PHP_BINARY, '-d', 'display_errors=stderr', '-d', 'log_errors=0', '-r', $code, $pin], [0 => ['file', '/dev/null', 'r'], 1 => ['pipe', 'w'], 2 => ['pipe', 'w']], $pipes);
    if (!is_resource($pr)) throw new RuntimeException("the pin's sentences: no child process");
    $out = (string)stream_get_contents($pipes[1]);
    stream_get_contents($pipes[2]);
    fclose($pipes[1]);
    fclose($pipes[2]);
    $rc = proc_close($pr);
    $d = json_decode($out, true);
    if ($rc !== 0 || !is_array($d) || !is_string($d['fw'] ?? null) || !is_string($d['legacy0'] ?? null) || !is_array($d['old'] ?? null) || $d['old'] === []) {
        throw new RuntimeException("the pin's sentences could not be read from its classes");
    }
    if ($d['fw'] !== $d['cq']) throw new RuntimeException("the pin's KitTaxNote::DEFAULT_NOTE and ConnectionQuote::DEFAULT_TAX_LINE differ");
    return $memo = $d;
}

/** A tax text's class, rb_qw's (the script's RBQW_PHP) — absent, fw, interim, legacy, fwamt, o9, other — and its amount. */
function rh109_qwclass($v, array $t): array
{
    if ($v === null || (is_string($v) && trim($v) === '')) return ['absent', null];
    if (!is_string($v)) return ['other', null];
    if ($v === $t['fw']) return ['fw', null];
    if (substr(hash('sha256', $v), 0, 12) === RH109_INTERIM_SHA) return ['interim', null];
    if (in_array($v, $t['old'], true)) return ['legacy', null];
    if (preg_match('/^([^,]*) of UGX ([1-9][0-9]{0,2}(?:,[0-9]{3}){0,3})(,.*)\z/s', $v, $m)) {
        $a = (int)str_replace(',', '', $m[2]);
        if (number_format($a) === $m[2]) {
            if ($m[1] . $m[3] === $t['fw']) return ['fwamt', $a];
            if (substr(hash('sha256', $m[1] . $m[3]), 0, 12) === RH109_INTERIM_SHA) return ['o9', $a];
        }
    }
    return ['other', null];
}

/** Part FW's sentence at AMOUNT, as scripts/fw-wording.php writes it: " of UGX <n>" before its first comma. */
function rh109_fwamt(string $fw, int $a): string
{
    if (preg_match('/^([^,]*)(,.*)\z/s', $fw, $m) !== 1) throw new RuntimeException("Part FW's sentence has no comma to put an amount before");
    return $m[1] . ' of UGX ' . number_format($a) . $m[2];
}

/** The pin catalogue's names this helper writes: the withheld product's first match, and the standard kit's. */
function rh109_catnames(): array
{
    $d = json_decode((string)@file_get_contents(rh109_pin() . '/assets/shop/catalogue.json'), true);
    $w = []; $k = [];
    foreach ((array)($d['items'] ?? []) as $it) {
        if (!is_array($it)) continue;
        $name = trim((string)($it['name'] ?? ''));
        $match = array_values(array_filter(array_map(function ($x): string { return trim((string)$x); }, (array)($it['match'] ?? [$name])), 'strlen'));
        if ($match === []) $match = [$name];
        if ((string)($it['kind'] ?? '') === 'withheld') $w[] = $match[0];
        if ((string)($it['kind'] ?? '') === 'kit' && (string)($it['option'] ?? '') === 'standard') $k[] = $match[0];
    }
    if (count($w) !== 1 || count($k) !== 1 || $w[0] === '' || $k[0] === '') throw new RuntimeException("the pin's catalogue does not hold one withheld product and one standard kit");
    return ['withheld' => $w[0], 'kit' => $k[0]];
}

[$_, $root, $data, $ops] = $argv + [null, '', '', ''];
$root = rtrim((string)$root, '/');
$data = rtrim((string)$data, '/');
$no = function (string $why): void { fwrite(STDERR, 'refusing: ' . $why . "\n"); exit(2); };
// ── never where the server could be: the rehearsal's own guard (107-0's), here too ──
foreach (['/data/ucrm', '/opt/dishnet', '/var/run/docker.sock', '/run/docker.sock'] as $f) {
    if (file_exists($f) || is_link($f)) $no($f . ' exists — this looks like the server, and this helper never runs there');
}
foreach ([$root, $data] as $d) if (preg_match('#/data/ucrm/|/opt/dishnet/|/root/dnb-#', $d . '/') === 1) $no('a server path');
if ((string)getenv('DN_VAULT_FILE') === '') $no('DN_VAULT_FILE must point into the sandbox');
if ((string)getenv('RH109_RANGE') !== RH109_RANGE) $no("RH109_RANGE must be the rehearsal's own ten digits, exactly " . RH109_RANGE);
$libs = ['StoreInterface', 'JsonStore', 'SqliteStore', 'PluginConfig', 'ConversationService', 'MigrationRunner', 'EmailReplyPolicy'];
if (!rh109_dir($root)) $no('the code root is not an absolute folder');
foreach ($libs as $l) if (!is_file($root . '/lib/' . $l . '.php')) $no('the code root holds no lib/' . $l . '.php');
if (!rh109_dir($data) || !is_file($data . '/plugin.sqlite3') || is_link($data . '/plugin.sqlite3')) $no('no store in the data folder');
$list = json_decode((string)$ops, true);
if (!rh109_list($list)) $no('no ops given');
foreach ($list as $o) {
    if (!is_array($o)) $no('an op is not an object');
    $w = rh109_bad($o);
    if ($w !== '') $no($w);
}
$me = rh109_euid();
clearstatcache();
$owner = @fileowner($data . '/plugin.sqlite3');
if ($me < 0 || $owner === false || (int)$owner !== $me) $no("this helper runs as the book's owner only");
date_default_timezone_set('UTC');
if (is_file($root . '/lib/bootstrap_data.php')) require_once $root . '/lib/bootstrap_data.php';
foreach ($libs as $l) require_once $root . '/lib/' . $l . '.php';
$GLOBALS['dataDir'] = $data;
$GLOBALS['RH109_DATA'] = (string)realpath($data);   // every keep records it; every undo refuses another folder (keep:otherdata)
if (rh109_here() === '') $no('the data folder has no real path');
$s = rh109_store($data);
$pdo = $s->getPdo();
$kf = $data . '/kyc_config.json';
$wf = $data . '/webhook_log.json';
$lf = $data . '/migration.log';

// ── NEVER A BOOT BY ACCIDENT: before setk109/taxtext109 boot (saveOverrides → mirrorToStore → SqliteStore::create), the boot applies nothing ──
$bootSafe = function (string $op) use (&$pdo, $root): int {
    $files = glob($root . '/migrations/*.sql') ?: [];
    if ($files === []) throw new RuntimeException($op . ": (bootsafe:nomigrations) the code root carries no migrations — not the plugin's code");
    if (!rh109_has($pdo, '_migrations')) throw new RuntimeException($op . ': (bootsafe:noledger) the book has no migration ledger — a boot would apply every migration');
    $led = [];
    foreach ($pdo->query('SELECT filename, checksum FROM _migrations')->fetchAll(PDO::FETCH_NUM) as $x) $led[(string)$x[0]] = (string)$x[1];
    $warn = 0;
    foreach ($files as $f) {
        $b = basename($f);
        $sql = @file_get_contents($f);
        if (!isset($led[$b])) {   // the code is the refusal's first word after the op, inside the 160 bytes seed109 keeps
            throw new RuntimeException($op . ': (bootsafe:apply:' . $b . ') a boot from this code root would apply it, and the ledger lacks it' . ($b === RH109_F093 ? ' — MG-CA1 and LK-CA2 count it' : ''));
        }
        if (!is_string($sql)) throw new RuntimeException($op . ': (bootsafe:unread:' . $b . ") the code root's file cannot be read");
        if ($led[$b] === md5($sql)) continue;
        if ($b === RH109_F092 || $b === RH109_F093) throw new RuntimeException($op . ': (bootsafe:warn:' . $b . ') a boot from this code root would log a checksum warning for it, whose lines MG-CA1 and MG-CA2 count');
        $warn++;
    }
    return $warn;
};
// ── a file of the data folder (kyc_config.json, webhook_log.json, migration.log): [content or null where absent, mode] — the owner's only ──
$fRead = function (string $path, string $label) use ($me): array {
    clearstatcache();
    if (!file_exists($path) && !is_link($path)) return [null, 0];
    if (is_link($path) || !is_file($path)) throw new RuntimeException($label . ' is not a plain file');
    if ((int)@fileowner($path) !== $me) throw new RuntimeException($label . " is not the book owner's — it could not be put back with its owner");
    $c = @file_get_contents($path);
    if (!is_string($c)) throw new RuntimeException($label . ' cannot be read');
    return [$c, ((int)@fileperms($path)) & 0777];
};
$fPut = function (string $path, ?string $c, int $mode): void {
    clearstatcache();
    if ($c === null) {
        if ((file_exists($path) || is_link($path)) && !@unlink($path)) throw new RuntimeException('back: not taken away');
        clearstatcache();
        return;
    }
    rh109_replace($path, $c, $mode);
};
// ── a data-folder file kept (kind KIND) and put back, its bytes and mode or its absence (whlog, mlog) ──
$fileKeep = function (string $kt, string $kind, string $path, string $label) use ($fRead): array {
    [$c0, $m0] = $fRead($path, $label);
    $mode = $c0 !== null ? $m0 : (0666 & ~umask());
    rh109_put0600($kt . '.meta', (string)json_encode(['kind' => $kind, 'path' => $path, 'had' => $c0 !== null, 'sha256' => rh109_shaof($c0), 'mode' => $mode, 'data' => rh109_here()]));
    if ($c0 !== null) rh109_put0600($kt . '.orig', $c0);
    return [$c0, $mode];
};
$fileBack = function (string $keep, string $tag, string $kind, string $path, string $label) use ($fRead, $fPut): array {
    $kt = $keep . '/' . $tag;
    $m = rh109_meta($keep, $tag, $kind);
    if (($m['path'] ?? '') !== $path) throw new RuntimeException('back: kept for another file');
    $orig = !empty($m['had']) ? @file_get_contents($kt . '.orig') : null;
    if ($orig === false || rh109_shaof($orig) !== (string)$m['sha256']) throw new RuntimeException('back: the kept file is not what was kept');
    [$c1] = $fRead($path, $label);
    $since = rh109_since(rh109_shaof($c1), (string)$m['sha256'], (string)(rh109_after($keep, $tag)['sha256'] ?? ''));
    $fPut($path, $orig, (int)$m['mode']);
    [$c2, $m2] = $fRead($path, $label);
    if (rh109_shaof($c2) !== (string)$m['sha256'] || ($orig !== null && $m2 !== (int)$m['mode'])) throw new RuntimeException('back: not put back byte for byte with its mode');
    rh109_unkeep($keep, $tag);
    return [$since, $orig === null ? 'taken away: there was none' : 'put back byte for byte with its mode', rh109_s16((string)$m['sha256'])];
};
// ── the store row s: kyc_config's flat row (id 0), its text as stored ──
$sRaw = function () use (&$pdo): ?string {
    if (!rh109_has($pdo, 'kyc_config')) throw new RuntimeException('the book has no kyc_config table — no store row');
    if ((int)$pdo->query('SELECT COUNT(*) FROM kyc_config WHERE id <> 0')->fetchColumn() !== 0) throw new RuntimeException('kyc_config holds rows besides its flat row');
    $v = $pdo->query('SELECT data FROM kyc_config WHERE id = 0')->fetchColumn();
    return is_string($v) ? $v : null;
};
$sPut = function (?string $raw) use (&$pdo): void {
    $pdo->beginTransaction();
    $pdo->exec('DELETE FROM kyc_config WHERE id = 0');
    if ($raw !== null) { $i = $pdo->prepare('INSERT INTO kyc_config (id, data) VALUES (0, ?)'); $i->execute([$raw]); }
    $pdo->commit();
};
// where KEY reads as WANT: k (kyc_config.json, decoded) and s (the store row, through the store's own load())
$places = function (string $key, $want) use ($kf, &$s): array {
    $p = [];
    clearstatcache();
    $f = @file_get_contents($kf);
    $fd = is_string($f) ? json_decode($f, true) : null;
    if (is_array($fd) && array_key_exists($key, $fd) && $fd[$key] === $want) $p[] = 'k';
    $row = $s->load('kyc_config.json');
    if (array_key_exists($key, $row) && $row[$key] === $want) $p[] = 's';
    return $p;
};
$common = function (array $keys) use ($places): string {
    $all = ['k', 's'];
    foreach ($keys as $k => $v) $all = array_values(array_intersect($all, $places((string)$k, $v)));
    return $all === [] ? 'none' : implode(',', $all);
};
// a key's value in k and in s, as stored (null where absent) — for the tax texts' own reading-back
$kv2 = function (string $key) use ($kf, &$s): array {
    clearstatcache();
    $f = @file_get_contents($kf);
    $fd = is_string($f) ? json_decode($f, true) : null;
    $row = $s->load('kyc_config.json');
    return [is_array($fd) && array_key_exists($key, $fd) ? $fd[$key] : null, array_key_exists($key, $row) ? $row[$key] : null];
};
// 092 as the script's mg reading counts it (carried)
$m092 = function () use (&$pdo): array {
    $n = rh109_has($pdo, '_migrations') ? (int)$pdo->query("SELECT COUNT(*) FROM _migrations WHERE filename = '" . RH109_F092 . "'")->fetchColumn() : -1;
    $sc = rh109_has($pdo, '_schema_checks') ? $pdo->query("SELECT expected, found FROM _schema_checks WHERE migration = '" . RH109_F092 . "'")->fetch(PDO::FETCH_NUM) : false;
    $objs = (int)$pdo->query("SELECT COUNT(*) FROM sqlite_master WHERE name IN ('" . implode("','", RH109_O092) . "')")->fetchColumn();
    $trg = (int)$pdo->query("SELECT COUNT(*) FROM sqlite_master WHERE type = 'trigger' AND name IN ('" . implode("','", RH109_T092) . "')")->fetchColumn();
    return ['mig092' => $n, 'sc' => is_array($sc) ? (int)$sc[1] . '/' . (int)$sc[0] : 'missing', 'objects' => $objs, 'triggers' => $trg, 'table' => rh109_has($pdo, 'wa_no_ai') ? 1 : 0];
};
// 093 as the script's mg093 reading counts it (B109 mg093's fields): ledger rows, checksum (first 16), _schema_checks row,
// objects by name and those of 093's own type, the column and its type, the ledger's last row, the rows after 093, and the
// two plants of this helper's that stand in its way (the trigger rh109_p093, a table named idx_wph_conv). The shape of the
// objects' SQL (objsql) is the readers' (rh109q.py mg093r and the script's own), never this helper's.
$m093 = function () use (&$pdo): array {
    $led = rh109_has($pdo, '_migrations');
    $one = function (string $q, array $a = []) use (&$pdo) { $st = $pdo->prepare($q); $st->execute($a); return $st->fetchColumn(); };
    $n = $led ? (int)$one('SELECT COUNT(*) FROM _migrations WHERE filename = ?', [RH109_F093]) : -1;
    $ck = $n > 0 ? substr((string)$one('SELECT checksum FROM _migrations WHERE filename = ? ORDER BY id DESC LIMIT 1', [RH109_F093]), 0, 16) : '-';
    $last = $led ? (string)$one('SELECT filename FROM _migrations ORDER BY id DESC LIMIT 1') : '';
    $after = $led ? (int)$one('SELECT COUNT(*) FROM _migrations WHERE filename > ?', [RH109_F093]) : 0;
    $sc = rh109_has($pdo, '_schema_checks') ? $pdo->query("SELECT expected, found FROM _schema_checks WHERE migration = '" . RH109_F093 . "'")->fetch(PDO::FETCH_NUM) : false;
    $objs = 0; $typed = 0; $types = RH109_O093;
    foreach ($pdo->query("SELECT type, name FROM sqlite_master WHERE name IN ('" . implode("','", array_keys($types)) . "')")->fetchAll(PDO::FETCH_NUM) as $x) {
        $objs++;
        if (array_key_exists((string)$x[1], $types) && $types[(string)$x[1]] === (string)$x[0]) $typed++;
    }
    $col = 0; $ct = '-';
    if (rh109_has($pdo, 'wa_conversations')) {
        foreach ($pdo->query("SELECT name, type FROM pragma_table_info('wa_conversations') WHERE name = 'lead_ask_at'")->fetchAll(PDO::FETCH_NUM) as $x) { $col = 1; $ct = (string)$x[1]; }
    }
    $trg = rh109_obj($pdo, RH109_TRG);
    $str = rh109_obj($pdo, RH109_STRAY);
    return ['mig093' => $n, 'cks' => $ck, 'sc' => is_array($sc) ? (int)$sc[1] . '/' . (int)$sc[0] : 'missing', 'objects' => $objs, 'typed' => $typed,
            'col' => $col, 'coltype' => $ct, 'last' => $last === '' ? '-' : $last, 'after' => $after,
            'trg' => ($trg !== null && $trg[0] === 'trigger') ? 1 : 0, 'stray' => ($str !== null && $str[0] === 'table') ? 1 : 0];
};
// 093's reviewed checksum: the md5 of the pin's file, and of the code root's where it carries one — the two the same
$md5093 = function () use ($root): string {
    $p = md5((string)file_get_contents(rh109_pin() . '/migrations/' . RH109_F093));
    $r = $root . '/migrations/' . RH109_F093;
    if (is_file($r) && md5((string)file_get_contents($r)) !== $p) throw new RuntimeException("the code root's 093 is not the pin's bytes");
    return $p;
};
// 093 WHOLE as the deploy's mg093 judges it, short of the SQL text (the readers': rh109q.py mg093r): one ledger row at the
// reviewed md5, the ledger's last, nothing after it, its _schema_checks row 6/6, its five objects each of its own type, its
// column TEXT, and neither plant of this helper's in its way
$whole093 = function (array $m) use ($md5093): bool {
    return $m['mig093'] === 1 && $m['cks'] === substr($md5093(), 0, 16) && $m['sc'] === '6/6' && $m['objects'] === 5 && $m['typed'] === 5
        && $m['col'] === 1 && $m['coltype'] === 'TEXT' && $m['last'] === RH109_F093 && $m['after'] === 0 && $m['trg'] === 0 && $m['stray'] === 0;
};
// 093 ABSENT, production's state at S0: no ledger row, nothing of it, its column absent, 092 the ledger's last
$absent093 = function (array $m): bool {
    return $m['mig093'] === 0 && $m['sc'] === 'missing' && $m['objects'] === 0 && $m['col'] === 0 && $m['last'] === RH109_F092 && $m['after'] === 0;
};
$scRows = function () use (&$pdo): array {
    if (!rh109_has($pdo, '_schema_checks')) throw new RuntimeException('the book has no _schema_checks table');
    return $pdo->query('SELECT rowid, migration, expected, found, checked_at FROM _schema_checks ORDER BY rowid')->fetchAll(PDO::FETCH_NUM);
};
// ── F16 (decided): what the four follow-up jobs could act on once followup_enabled is on, at the clock's now — each by its
// own predicate (pin and 3767406 alike: cron/followup_scan.php, FollowUpService::due() and ::approvedDrafts(),
// cron/followup_send.php): win — conversations whose customer's last message is not yet beyond followup_max_age_hours
// (the scan's lower bound, by its own text comparison: inside the window now, or carried into it as the clock moves);
// openwin — open enquiry follow-ups whose own copy of it is not (due() on Uganda skips the rest); approved — approved
// enquiry drafts on open rows (the sender's list); approvedlive — of those, the ones whose conversation is not stale (the
// sender closes the others 'expired' on Uganda, unsent). Quote follow-ups are QuoteChase's, behind switches of their own ──
$fuKind = function () use (&$pdo): string {
    foreach ($pdo->query("SELECT name FROM pragma_table_info('followups')")->fetchAll(PDO::FETCH_COLUMN) as $c) {
        if ((string)$c === 'kind') return " AND COALESCE(f.kind,'enquiry')='enquiry'";
    }
    return '';
};
$fuCounts = function (float $maxAge) use (&$pdo, $fuKind): array {
    $stale = gmdate('Y-m-d H:i:s', time() - (int)($maxAge * 3600));
    $one = function (string $q, array $a = []) use (&$pdo): int { $st = $pdo->prepare($q); $st->execute($a); return (int)$st->fetchColumn(); };
    $r = ['stale_before' => $stale, 'convs' => 0, 'win' => 0, 'open' => 0, 'openwin' => 0, 'approved' => 0, 'approvedlive' => 0];
    if (rh109_has($pdo, 'wa_conversations')) {
        $r['convs'] = $one('SELECT COUNT(*) FROM wa_conversations WHERE last_customer_at IS NOT NULL');
        $r['win'] = $one('SELECT COUNT(*) FROM wa_conversations WHERE last_customer_at IS NOT NULL AND last_customer_at >= ?', [$stale]);
    }
    if (rh109_has($pdo, 'followups')) {
        $k = $fuKind();
        $r['open'] = $one('SELECT COUNT(*) FROM followups f WHERE f.closed_at IS NULL' . $k);
        $r['openwin'] = $one('SELECT COUNT(*) FROM followups f WHERE f.closed_at IS NULL AND f.last_customer_at >= ?' . $k, [$stale]);
        if (rh109_has($pdo, 'followup_drafts')) {
            $r['approved'] = $one("SELECT COUNT(*) FROM followup_drafts d JOIN followups f ON f.id = d.followup_id WHERE d.status = 'approved' AND f.closed_at IS NULL" . $k);
            $r['approvedlive'] = $one("SELECT COUNT(*) FROM followup_drafts d JOIN followups f ON f.id = d.followup_id JOIN wa_conversations c ON c.id = f.conversation_id"
                                      . " WHERE d.status = 'approved' AND f.closed_at IS NULL AND c.last_customer_at IS NOT NULL AND c.last_customer_at >= ?" . $k, [$stale]);
        }
    }
    return $r;
};
// followup_max_age_hours as the four follow-up jobs read it (round 3): PluginConfig's own merge of CFGROOT/data/config.json
// (place p), the data folder's config.json (d) and kyc_config.json (k), a later file winning a key (the vault holds no such
// key: ConfigVault::VAULT_KEYS at 3767406 and the pin), then the scan's own (float)($config['followup_max_age_hours'] ??
// <default>) — the default read from CFGROOT's cron/followup_scan.php by rh109q.py fumax's own pattern (round 4: never typed
// here; one value, else refused). CFGROOT is the INSTALLED plugin's root where the op names one (jobs_root: the jobs' own
// pluginRoot, so that p is the file they read and the scan the one they run), else the code root. Answered: [the hours, the
// place that decided them — p, d or k, the last file holding the key — or default, the places that exist but this process
// (the book's owner, as the jobs run) cannot read and PluginConfig therefore ignores as absent, or '-', and which root: jobs
// or code]. rh109q.py fumax reads the same three files the same way, a second reading. Refused where the value is not a scalar
// (PHP would read an array as 1 hour), the hours not positive, 1e9 or more, or a fraction whose shortest form needs an
// exponent — the forms rh109q.py refuses too (round 4), so neither reader prints the hours another way than the other.
$fuMax = function (string $cfgRoot, string $op) use ($data, $root): array {
    $from = 'default'; $unread = [];
    foreach (['p' => $cfgRoot . '/data/config.json', 'd' => $data . '/config.json', 'k' => $data . '/kyc_config.json'] as $w => $f) {
        clearstatcache();
        if (!is_file($f)) continue;
        if (!is_readable($f)) { $unread[] = $w; continue; }
        $d = json_decode((string)@file_get_contents($f), true);
        if (is_array($d) && array_key_exists('followup_max_age_hours', $d)) $from = $w;
    }
    $sc = @file_get_contents($cfgRoot . '/cron/followup_scan.php');
    if (!is_string($sc) || preg_match_all('/\$config\[\'followup_max_age_hours\'\] \?\? ([0-9]+(?:\.[0-9]+)?)\)/', $sc, $dm) < 1 || count(array_unique($dm[1])) !== 1) {
        throw new RuntimeException($op . ": (fuage:maxage) the scan's own default could not be read as one value from cron/followup_scan.php — no window to read");
    }
    $cfg = PluginConfig::read($cfgRoot, $data);
    $v = $cfg['followup_max_age_hours'] ?? null;
    if ($v !== null && !is_scalar($v)) throw new RuntimeException($op . ': (fuage:maxage) followup_max_age_hours is not a number — the scan has no window to read');
    $h = (float)($v ?? (float)$dm[1][0]);
    if (!($h > 0)) throw new RuntimeException($op . ': (fuage:maxage) followup_max_age_hours is not a positive number — the scan has no window to read');
    if (!($h < 1e9) || ($h != floor($h) && preg_match('/^[0-9]+\.[0-9]+$/', (string)json_encode($h)) !== 1)) {
        throw new RuntimeException($op . ': (fuage:maxage) followup_max_age_hours is 1e9 hours or more, or a fraction with no plain decimal form — beyond what this rehearsal reads');
    }
    return [$h, $from, $unread === [] ? '-' : implode(',', $unread), $cfgRoot === $root ? 'code' : 'jobs'];
};
// ── the book whole: kept through SQLite's backup (its digest read on the kept copy), put back the same way ──
$bookKeep = function (string $keep, string $tag, array $meta) use ($data): string {
    $kdb = $keep . '/' . $tag . '.db';
    $kmeta = $keep . '/' . $tag . '.meta';
    if (file_exists($kdb) || file_exists($kmeta)) throw new RuntimeException('keep: (keep:kept) that tag is kept already');
    // round 4: whatever fails from here — the SQLite3 extension, a busy book, the copy's own read — takes this keep's own files
    // away (the .db and its journals, which the check above proved were not there; the .meta only where this call began it)
    // and refuses with a code, (keep:notone) unless the message carries one: nothing kept, and never a refusal a case cannot
    // match. A .meta that appeared under our feet is someone else's (keep:kept) and is left
    $metaOurs = false;
    try {
        $dst = new SQLite3($kdb);
        $src = new SQLite3($data . '/plugin.sqlite3', SQLITE3_OPEN_READONLY);
        $src->busyTimeout(5000);
        $ok = $src->backup($dst);
        $src->close();
        $dst->close();
        @chmod($kdb, 0600);
        // the kept copy made rollback-journal (round 3): SQLite's backup copies the live book's header, WAL's (file format bytes 18
        // and 19 = 2), and every later open of a WAL copy would leave -wal and -shm files beside it in the keep. The backup's own
        // connection never opened that WAL, so a journal_mode pragma there would change nothing: a FRESH connection reads the copy
        // first (its pager opens the WAL), then journal_mode = DELETE checkpoints it, deletes -wal and -shm and writes 1 into both
        // bytes — read back from the file itself. So a book keep is exactly three files: .db, .meta and .after
        $jm = '';
        if ($ok) {
            $cv = new SQLite3($kdb);
            $cv->busyTimeout(5000);
            $cv->querySingle('SELECT COUNT(*) FROM sqlite_master');
            $jm = strtolower((string)$cv->querySingle('PRAGMA journal_mode = DELETE'));
            $cv->close();
        }
        clearstatcache();
        $hd = $ok ? (string)@file_get_contents($kdb, false, null, 0, 20) : '';
        if (!$ok || $jm !== 'delete' || strlen($hd) !== 20 || ord($hd[18]) !== 1 || ord($hd[19]) !== 1 || file_exists($kdb . '-wal') || file_exists($kdb . '-shm')) {
            throw new RuntimeException('keep: (keep:notone) the backup did not complete as one rollback-journal file');
        }
        $kp = new PDO('sqlite:' . $kdb, null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::SQLITE_ATTR_OPEN_FLAGS => PDO::SQLITE_OPEN_READONLY]);
        $dig = rh109_bookdig($kp);
        $kp = null;
        $metaOurs = true;   // rh109_put0600 makes it new ('x'): a part-written .meta is this call's own
        rh109_put0600($kmeta, (string)json_encode($meta + ['kind' => 'book', 'dig' => $dig, 'data' => rh109_here()]));
        return $dig;
    } catch (Throwable $e) {
        $kp = null;
        foreach (['', '-wal', '-shm', '-journal'] as $x) @unlink($kdb . $x);
        $m = $e->getMessage();
        if ($metaOurs && strpos($m, '(keep:kept)') === false) @unlink($kmeta);
        throw new RuntimeException(rh109_coded($m) ? $m : 'keep: (keep:notone) the book could not be kept whole, nothing kept: ' . $m);
    }
};
$bookBack = function (string $keep, string $tag, array $fors) use (&$pdo, &$s, $data): array {
    $m = rh109_meta($keep, $tag, 'book');
    if (!in_array((string)($m['for'] ?? ''), $fors, true)) throw new RuntimeException('back: that tag keeps the book for another plant');
    $kdb = $keep . '/' . $tag . '.db';
    if (!is_file($kdb)) throw new RuntimeException('back: no kept book under that tag');
    $since = rh109_since(rh109_bookdig($pdo), (string)$m['dig'], (string)(rh109_after($keep, $tag)['dig'] ?? ''));
    $pdo = null;   // this helper's own connection closed before the book is replaced
    $s = null;
    $src = new SQLite3($kdb, SQLITE3_OPEN_READONLY);
    $dst = new SQLite3($data . '/plugin.sqlite3');
    $dst->busyTimeout(5000);
    $ok = $src->backup($dst);
    $src->close();
    $dst->close();
    $s = rh109_store($data);
    $pdo = $s->getPdo();
    if (!$ok) throw new RuntimeException('back: the backup did not complete');
    $dig = rh109_bookdig($pdo);
    if ($dig !== (string)$m['dig']) throw new RuntimeException('back: the book is not what was kept');
    rh109_unkeep($keep, $tag);
    return [$dig, $since, (string)$m['for']];
};
$afterBook = function (string $kt) use (&$pdo): void { rh109_put0600($kt . '.after', (string)json_encode(['dig' => rh109_bookdig($pdo)])); };
$bookBackOp = function (string $keep, string $tag, array $fors, string $what) use ($bookBack): array {
    [$dig, $since, $for] = $bookBack($keep, $tag, $fors);
    return ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => 'book', 'since' => $since, 'for' => $for, 'what' => $what, 'dig' => $dig];
};
// ── a 109-pre plant (nd_make, fu_age) that refuses AFTER its keep puts the book back itself and keeps nothing (round 3): its
// refusal must never leave a keep that reaches S0. Says what it did, for the refusal's message (after the code) ──
$selfBack = function (string $keep, string $tag, string $for, string $undo, string $dig) use (&$pdo, $bookBack): string {
    try {
        if ($pdo !== null && $pdo->inTransaction()) $pdo->rollBack();
        if ($pdo !== null && rh109_bookdig($pdo) === $dig) { rh109_unkeep($keep, $tag); return 'the book unchanged, nothing kept'; }
        $bookBack($keep, $tag, [$for]);
        return 'the book put back as kept, nothing kept';
    } catch (Throwable $e) {
        return 'the book could NOT be put back: ' . $undo . ' ' . $tag . ' clears it';
    }
};
// ── migration.log as a boot leaves it (setk109, taxtext109 boot through saveOverrides): same, added:<lines>, halved, moved ──
$logNow = function () use ($lf): ?string { clearstatcache(); $c = @file_get_contents($lf); return is_string($c) ? $c : null; };
$logMoved = function (?string $a, ?string $b): string {
    $mk = function (?string $c): string {   // the runner's own first line after a halving, or ''
        return ($c !== null && preg_match('/^(\[[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}\] --- earlier entries trimmed ---)\n/', $c, $m) === 1) ? $m[1] : '';
    };
    if ($a === $b) return $b === null ? 'absent' : 'same';
    if ($b === null) return 'moved';
    if ($mk($b) !== '' && $mk($b) !== $mk($a)) return 'halved';
    if ($a === null) return 'added:' . substr_count($b, "\n");
    return strpos($b, $a) === 0 ? 'added:' . substr_count(substr($b, strlen($a)), "\n") : 'moved';
};
// ── the k/s pair kept for setk109 and taxtext109 (kind KIND), and put back ──
$ksKeep = function (string $kt, string $kind, array $keys) use ($fRead, $kf, $sRaw): void {
    [$kc, $km] = $fRead($kf, 'kyc_config.json');
    $raw0 = $sRaw();
    rh109_put0600($kt . '.meta', (string)json_encode(['kind' => $kind, 'data' => rh109_here(), 'k_had' => $kc !== null, 'k_sha256' => rh109_shaof($kc), 'k_mode' => $km,
                                                      's_had' => $raw0 !== null, 's_sha256' => rh109_shaof($raw0), 'keys' => $keys]));
    if ($kc !== null) rh109_put0600($kt . '.k', $kc);
    if ($raw0 !== null) rh109_put0600($kt . '.s', $raw0);
};
$ksAfter = function (string $kt) use ($fRead, $kf, $sRaw): void {
    [$kc1] = $fRead($kf, 'kyc_config.json');
    rh109_put0600($kt . '.after', (string)json_encode(['k' => rh109_shaof($kc1), 's' => rh109_shaof($sRaw())]));
};
$ksBack = function (string $keep, string $tag, string $kind) use ($fRead, $fPut, $kf, $sRaw, $sPut): array {
    $kt = $keep . '/' . $tag;
    $m = rh109_meta($keep, $tag, $kind);
    $ko = !empty($m['k_had']) ? @file_get_contents($kt . '.k') : null;
    $so = !empty($m['s_had']) ? @file_get_contents($kt . '.s') : null;
    if ($ko === false || $so === false || rh109_shaof($ko) !== (string)$m['k_sha256'] || rh109_shaof($so) !== (string)$m['s_sha256']) {
        throw new RuntimeException('back: what is kept is not what was kept');
    }
    $after = rh109_after($keep, $tag);
    [$kc] = $fRead($kf, 'kyc_config.json');
    $sinceK = rh109_since(rh109_shaof($kc), (string)$m['k_sha256'], (string)($after['k'] ?? ''));
    $sinceS = rh109_since(rh109_shaof($sRaw()), (string)$m['s_sha256'], (string)($after['s'] ?? ''));
    $fPut($kf, $ko, (int)$m['k_mode']);
    $sPut($so);
    [$kc2, $km2] = $fRead($kf, 'kyc_config.json');
    if (rh109_shaof($kc2) !== (string)$m['k_sha256'] || ($ko !== null && $km2 !== (int)$m['k_mode']) || rh109_shaof($sRaw()) !== (string)$m['s_sha256']) {
        throw new RuntimeException('back: not put back byte for byte');
    }
    rh109_unkeep($keep, $tag);
    return ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => 'k,s', 'since_k' => $sinceK, 'since_s' => $sinceS,
            'what' => "kyc_config.json (its bytes and mode, or its absence) and the store row's text put back byte for byte",
            'keys' => implode(',', array_map('strval', (array)($m['keys'] ?? [])))];
};
// ── migration.log lines in the runner's own shape (MigrationRunner::log): '[' . date('Y-m-d H:i:s') . '] ' . message ──
$stmtsOf = function (string $file) use ($root): int {
    $f = $root . '/migrations/' . $file;
    if (!is_file($f)) $f = rh109_pin() . '/migrations/' . $file;
    return count(MigrationRunner::splitStatements((string)file_get_contents($f)));
};
$mlogLine = function (array $l) use ($stmtsOf): string {
    $file = $l['file'] === '093' ? RH109_F093 : RH109_F092;
    $n = $stmtsOf($file);
    $at = date('Y-m-d H:i:s', time() - (int)$l['ago_s']);
    if ($l['kind'] === 'ok') $msg = 'OK: ' . $file . ' (' . $n . ' stmts, 3ms)';
    elseif ($l['kind'] === 'warning') $msg = 'WARNING: ' . $file . ' has been modified after being applied (checksum mismatch). Skipping.';
    else $msg = 'PARTIAL: ' . $file . ' — ' . ($n - 1) . ' ok, 1 skipped: CREATE INDEX IF NOT EXISTS rh109_planted_line… — a line planted by the rehearsal, not a run';
    return '[' . $at . '] ' . $msg . PHP_EOL;
};
// where the runner's next write would cut a log of these bytes (MigrationRunner::log, only while the file is OVER
// LOG_MAX_BYTES: substr from LOG_MAX_BYTES/2, then past the first newline after it) and which of 093's PARTIAL and OK lines
// that drops and keeps — measured on the bytes themselves, never assumed from the size asked. Not over the limit: no cut,
// and every count is '-' (nothing will be halved).
$halving = function (string $c): array {
    $over = strlen($c) > RH109_LOGMAX ? 1 : 0;
    $p0 = strpos($c, 'PARTIAL: ' . RH109_F093);
    $r = ['over_max' => $over, 'cut' => '-', 'paroff093' => $p0 === false ? '-' : $p0,
          'p093_dropped_by_halving' => '-', 'p093_kept_by_halving' => '-', 'ok093_dropped_by_halving' => '-', 'ok093_kept_by_halving' => '-', 'paroff093_after' => '-'];
    if ($over === 0) return $r;
    $cut = strpos($c, "\n", (int)(RH109_LOGMAX / 2));
    $from = $cut === false ? strlen($c) : $cut + 1;
    // the runner writes its own first line in front of what it keeps: '[' . date('Y-m-d H:i:s') . "] --- earlier entries
    // trimmed ---\n" — its length measured from that same text, never typed
    $mark = strlen('[' . date('Y-m-d H:i:s') . "] --- earlier entries trimmed ---\n");
    $pd = 0; $pk = 0; $od = 0; $ok = 0; $off = 0; $after = '-';
    foreach (explode("\n", $c) as $line) {
        $at = strpos($line, 'PARTIAL: ' . RH109_F093);
        if ($at !== false) {
            if ($off < $from) $pd++;
            else { $pk++; if ($after === '-') $after = $off + $at - $from + $mark; }   // where logmig's paroff093 will read it (P′)
        }
        if (strpos($line, 'OK: ' . RH109_F093 . ' (') !== false) { if ($off < $from) $od++; else $ok++; }
        $off += strlen($line) + 1;
    }
    return ['cut' => $from, 'p093_dropped_by_halving' => $pd, 'p093_kept_by_halving' => $pk, 'ok093_dropped_by_halving' => $od, 'ok093_kept_by_halving' => $ok,
            'paroff093_after' => $after] + $r;
};

$out = [];
$n = 0;
try {
    foreach ($list as $o) {
        $op = (string)$o['op'];
        $keep = rtrim((string)$o['keep'], '/');
        $tag = (string)$o['tag'];
        $kt = $keep . '/' . $tag;
        $r = ['op' => $op];
        if ($op === 'store_keys109') {
            // ── a key in the store row alone (place s), through the store's own load() and save(); the row's text kept first ──
            $k0 = rh109_sha($kf);
            $raw0 = $sRaw();
            $keys = array_map('strval', array_keys($o['keys']));
            foreach ($keys as $k) {
                if ($k === 'existing_customer_reply_text' && EmailReplyPolicy::scanForEscalation((string)$o['keys'][$k])['escalate']) throw new RuntimeException('store_keys109: the reply text holds an escalation word');
            }
            $row = $s->load('kyc_config.json');
            foreach ($keys as $k) if (array_key_exists($k, $row)) throw new RuntimeException('store_keys109: the store row holds that key already');
            rh109_put0600($kt . '.meta', (string)json_encode(['kind' => 'storekeys', 'data' => rh109_here(), 'had' => $raw0 !== null, 'sha256' => rh109_shaof($raw0), 'keys' => $keys]));
            if ($raw0 !== null) rh109_put0600($kt . '.s', $raw0);
            $next = $row;
            foreach ($keys as $k) $next[$k] = $o['keys'][$k];
            $s->save('kyc_config.json', $next);
            $back = $s->load('kyc_config.json');
            foreach ($row as $k => $v) if (!array_key_exists($k, $back) || $back[$k] !== $v) throw new RuntimeException('store_keys109: another key of the store row moved');
            foreach ($keys as $k) if (!array_key_exists($k, $back) || $back[$k] !== $o['keys'][$k]) throw new RuntimeException('store_keys109: not read back');
            if (count($back) !== count($row) + count($keys)) throw new RuntimeException('store_keys109: the row holds a key it was not given');
            if (rh109_sha($kf) !== $k0) throw new RuntimeException('store_keys109: kyc_config.json changed');
            rh109_put0600($kt . '.after', (string)json_encode(['s' => rh109_shaof($sRaw())]));
            $r += ['fixture' => 1, 'places' => $common($o['keys']), 'kept' => 's',
                   'what' => "a key in the store row alone, through the store's own save(): the row's text kept first, kyc_config.json unchanged",
                   'keys' => implode(',', $keys), 'file' => 'unchanged', 'row_keys' => count($back)];
        } elseif ($op === 'store_keys109_undo') {
            $m = rh109_meta($keep, $tag, 'storekeys');
            $orig = !empty($m['had']) ? @file_get_contents($kt . '.s') : null;
            if ($orig === false || rh109_shaof($orig) !== (string)$m['sha256']) throw new RuntimeException('store_keys109_undo: the kept row is not what was kept');
            $k0 = rh109_sha($kf);
            $since = rh109_since(rh109_shaof($sRaw()), (string)$m['sha256'], (string)(rh109_after($keep, $tag)['s'] ?? ''));
            $sPut($orig);
            if (rh109_shaof($sRaw()) !== (string)$m['sha256']) throw new RuntimeException('store_keys109_undo: not put back byte for byte');
            if (rh109_sha($kf) !== $k0) throw new RuntimeException('store_keys109_undo: kyc_config.json changed');
            rh109_unkeep($keep, $tag);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => 's', 'since' => $since,
                   'what' => "the store row's text put back byte for byte", 'keys' => implode(',', array_map('strval', (array)($m['keys'] ?? [])))];
        } elseif ($op === 'setk109') {
            // ── k and its mirror s together, through the release's own PluginConfig::saveOverrides (the generic writer, RD8) ──
            $keys = array_map('strval', array_keys($o['keys']));
            foreach ($keys as $k) {
                if ($k === 'existing_customer_reply_text' && EmailReplyPolicy::scanForEscalation((string)$o['keys'][$k])['escalate']) throw new RuntimeException('setk109: the reply text holds an escalation word');
            }
            $warn = $bootSafe('setk109');
            $ksKeep($kt, 'setk', $keys);
            $lg0 = $logNow();
            [$ok] = PluginConfig::saveOverrides($data, $o['keys']);
            $lgw = $logMoved($lg0, $logNow());   // the boot's own WARNING lines (boot_warnings), which setk109_undo leaves
            if (!$ok) throw new RuntimeException('setk109: saveOverrides refused');
            foreach ($o['keys'] as $k => $v) {
                if ($places((string)$k, $v) !== ['k', 's']) throw new RuntimeException('setk109: a key does not read as written in both kyc_config.json and the store row (mirrorToStore is silent)');
            }
            $ksAfter($kt);
            $prose = array_intersect($keys, RH109_PROSE) !== [];
            $r += ['fixture' => $prose ? 1 : 0, 'places' => 'k,s', 'kept' => 'k,s',
                   'what' => 'k and its mirror s together through PluginConfig::saveOverrides, the generic writer: kyc_config.json and the row\'s text kept first'
                             . ($prose ? '; a reply text is the rehearsal\'s own' : '')
                             . "; its mirror booted the code root's store, which appended its WARNING lines (boot_warnings) to migration.log (mlog) — setk109_undo does not take them away",
                   'keys' => implode(',', $keys), 'boot_warnings' => $warn, 'mlog' => $lgw];
        } elseif ($op === 'setk109_undo') {
            $r += $ksBack($keep, $tag, 'setk');
        } elseif ($op === 'taxtext109') {
            // ── the three tax texts in k and s together (F12), through saveOverrides; from the pin's classes or the texts there ──
            $what = (string)$o['what'];
            $t = rh109_pintext();
            $cur = [];
            foreach (RH109_TAX as $k) {
                [$vk, $vs] = $kv2($k);
                if ($vk !== $vs) throw new RuntimeException('taxtext109: ' . $k . ' differs between kyc_config.json and the store row — not a state this op starts from');
                $cur[$k] = $vk;
            }
            $cls = [];
            foreach ($cur as $k => $v) $cls[$k] = rh109_qwclass($v, $t);
            $interim = function () use ($cur, $t): string {
                foreach ($cur as $v) {
                    if (is_string($v) && substr(hash('sha256', $v), 0, 12) === RH109_INTERIM_SHA) return $v;
                    if (is_string($v) && preg_match('/^([^,]*) of UGX ([1-9][0-9]{0,2}(?:,[0-9]{3}){0,3})(,.*)\z/s', $v, $m)
                        && substr(hash('sha256', $m[1] . $m[3]), 0, 12) === RH109_INTERIM_SHA) return $m[1] . $m[3];
                }
                throw new RuntimeException('taxtext109: no text there is the interim sentence or an O-9 text, to take the interim sentence from');
            };
            $amount = function () use ($cls): int {
                $a = [];
                foreach ($cls as $c) if ($c[1] !== null) $a[] = $c[1];
                $a = array_values(array_unique($a));
                if (count($a) !== 1) throw new RuntimeException('taxtext109: the texts there carry no single amount to write Part FW\'s sentence at');
                return $a[0];
            };
            $key = (string)($o['key'] ?? 'connection_quote_tax_line');
            $set = [];
            if ($what === 'legacy') { foreach (RH109_TAX as $k) $set[$k] = (string)$t['legacy0']; }
            elseif ($what === 'fw') { foreach (RH109_TAX as $k) $set[$k] = (string)$t['fw']; }
            elseif ($what === 'other') { foreach (RH109_TAX as $k) $set[$k] = RH109_MARK . ' a tax sentence of the rehearsal, with no amount'; }
            elseif ($what === 'interim') { $v = $interim(); foreach (RH109_TAX as $k) $set[$k] = $v; }
            elseif ($what === 'fwamt') { $v = rh109_fwamt((string)$t['fw'], $amount()); foreach (RH109_TAX as $k) $set[$k] = $v; }
            elseif ($what === 'absent') { foreach (RH109_TAX as $k) $set[$k] = ''; }
            else {
                $one = array_values(array_unique(array_map('serialize', $cur)));
                if (count($one) !== 1) throw new RuntimeException('taxtext109: the three texts are not one text — nothing for ' . $what . ' to mix');
                $set[$key] = $what === 'mixed' ? $interim() : rh109_fwamt((string)$t['fw'], $amount());
                if ($set[$key] === $cur[$key]) throw new RuntimeException('taxtext109: the key holds that text already — the set would not be mixed');
            }
            $want = ['legacy' => 'legacy', 'fw' => 'fw', 'other' => 'other', 'interim' => 'interim', 'fwamt' => 'fwamt', 'absent' => 'absent'];
            $warn = $bootSafe('taxtext109');
            $ksKeep($kt, 'taxtext', array_keys($set));
            $lg0 = $logNow();
            [$ok] = PluginConfig::saveOverrides($data, $set);
            $lgw = $logMoved($lg0, $logNow());   // the boot's own WARNING lines (boot_warnings), which taxtext109_undo leaves
            if (!$ok) throw new RuntimeException('taxtext109: saveOverrides refused');
            $now = []; $amt = [];
            foreach (RH109_TAX as $k) {
                [$vk, $vs] = $kv2($k);
                if ($vk !== $vs) throw new RuntimeException('taxtext109: ' . $k . ' does not read the same in kyc_config.json and the store row (mirrorToStore is silent)');
                $c = rh109_qwclass($vk, $t);
                $now[$k] = $c[0];
                if ($c[1] !== null) $amt[] = $c[1];
                if (array_key_exists($k, $set)) {
                    if ($set[$k] === '' ? $vk !== null : $vk !== $set[$k]) throw new RuntimeException('taxtext109: ' . $k . ' is not read back as written');
                } elseif ($vk !== $cur[$k]) throw new RuntimeException('taxtext109: ' . $k . ' moved, though it was not given');
            }
            if (isset($want[$what]) && array_values(array_unique($now)) !== [$want[$what]]) throw new RuntimeException('taxtext109: the texts do not read in the class planted');
            $u = array_values(array_unique($now));
            $st = in_array('other', $now, true) ? 'other' : (count($u) === 1 ? $u[0] : 'mixed');
            if (in_array($what, ['mixed', 'mixedfw'], true) && $st !== 'mixed') throw new RuntimeException('taxtext109: the set does not read as mixed');
            $ksAfter($kt);
            $r += ['fixture' => 1, 'places' => 'k,s', 'kept' => 'k,s',
                   'what' => "the three tax texts through PluginConfig::saveOverrides, k and s together, from the pin's own classes or the texts already there (never typed): kyc_config.json and the row's text kept first; its mirror booted the code root's store, which appended its WARNING lines (boot_warnings) to migration.log (mlog) — taxtext109_undo does not take them away",
                   'plant' => $what, 'keys' => implode(',', array_keys($set)), 'kt' => $now['ai_fact_kit_taxes'], 'fp' => $now['ai_fact_prices'],
                   'tl' => $now['connection_quote_tax_line'], 'st' => $st, 'amt' => $amt === [] ? '-' : (count(array_unique($amt)) === 1 ? 'same' : 'differ'),
                   'boot_warnings' => $warn, 'mlog' => $lgw];
        } elseif ($op === 'taxtext109_undo') {
            $r += $ksBack($keep, $tag, 'taxtext');
        } elseif ($op === 'ledger092') {
            // ── 092 not whole, from whole (carried unchanged): the book kept first, the change in one transaction ──
            $what = (string)$o['what'];
            if ($m092() !== ['mig092' => 1, 'sc' => '5/5', 'objects' => 5, 'triggers' => 3, 'table' => 1]) {
                throw new RuntimeException('ledger092: 092 is not applied whole here (one ledger row, its _schema_checks row 5/5, its five objects)');
            }
            $dig = $bookKeep($keep, $tag, ['for' => 'ledger092', 'plant' => $what]);
            $pdo->beginTransaction();
            if ($what !== 'noledger') foreach (RH109_T092 as $tg) $pdo->exec('DROP TRIGGER ' . $tg);
            if ($what === 'absent') { $pdo->exec('DROP INDEX idx_wna_active'); $pdo->exec('DROP TABLE wa_no_ai'); }
            $d1 = $pdo->prepare('DELETE FROM _schema_checks WHERE migration = ?');
            $d1->execute([RH109_F092]);
            $d2 = $pdo->prepare('DELETE FROM _migrations WHERE filename = ?');
            $d2->execute([RH109_F092]);
            if ($d1->rowCount() !== 1 || $d2->rowCount() !== 1) throw new RuntimeException('ledger092: not exactly one _schema_checks row and one ledger row for 092');
            $pdo->commit();
            $want = ['absent' => [0, 'missing', 0, 0, 0], 'noledger' => [0, 'missing', 5, 3, 1], 'someobjects' => [0, 'missing', 2, 0, 1]][$what];
            $st1 = $m092();
            if (array_values($st1) !== $want) throw new RuntimeException('ledger092: the book does not read as planted');
            $afterBook($kt);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'book',
                   'what' => ['absent' => "092's five objects dropped, its _schema_checks row and ledger row deleted (the book kept first)",
                              'noledger' => "092's _schema_checks row and ledger row deleted, its five objects kept (the book kept first)",
                              'someobjects' => "092's three triggers dropped, its _schema_checks row and ledger row deleted, its table and index kept (the book kept first)"][$what],
                   'plant' => $what, 'mig092' => $st1['mig092'], 'sc' => $st1['sc'], 'objects' => $st1['objects'] . '/5', 'table' => $st1['table'], 'dig' => $dig];
        } elseif ($op === 'ledger092_undo') {
            if ((rh109_meta($keep, $tag, 'book')['plant'] ?? '') !== (string)$o['what']) throw new RuntimeException('ledger092_undo: that tag keeps the book for another plant');
            $r += $bookBackOp($keep, $tag, ['ledger092'], "the book put back (SQLite's backup), its digest as kept");
            $st1 = $m092();
            $r += ['plant' => (string)$o['what'], 'mig092' => $st1['mig092'], 'sc' => $st1['sc'], 'objects' => $st1['objects'] . '/5', 'table' => $st1['table']];
        } elseif ($op === 'ledger093') {
            // ── 093 not whole, or 094 beside it (MG-G1, RD5; RD27): the book kept first, the change in one transaction ──
            $what = (string)$o['what'];
            $m0 = $m093();
            $from = in_array($what, ['row094', 'colonly'], true) ? 'absent' : 'whole';
            if ($from === 'whole' && !$whole093($m0)) throw new RuntimeException('ledger093: (ledger093:notwhole) 093 is not applied whole here (one ledger row at the reviewed md5, the last, its _schema_checks row 6/6, its five objects, its column)');
            if ($from === 'absent' && !$absent093($m0)) throw new RuntimeException('ledger093: (ledger093:notabsent) 093 is not absent here (no ledger row, none of its objects, no column, 092 the ledger\'s last)');
            $dig = $bookKeep($keep, $tag, ['for' => 'ledger093', 'plant' => $what]);
            $pdo->beginTransaction();
            $ex = function (string $q, array $a, int $want) use (&$pdo): void { $st = $pdo->prepare($q); $st->execute($a); if ($want >= 0 && $st->rowCount() !== $want) throw new RuntimeException('ledger093: not exactly ' . $want . ' row(s) changed'); };
            if ($what === 'absent') {
                $pdo->exec('DROP TRIGGER wph_phone_erase_only');
                foreach (['idx_wph_anchor', 'idx_wph_due', 'idx_wph_conv'] as $ix) $pdo->exec('DROP INDEX ' . $ix);
                $pdo->exec('DROP TABLE wa_price_hi');
                rh109_dropcol($pdo);
                $ex('DELETE FROM _schema_checks WHERE migration = ?', [RH109_F093], 1);
                $ex('DELETE FROM _migrations WHERE filename = ?', [RH109_F093], 1);
            } elseif ($what === 'row094' || $what === 'rowafter') {
                $ex('INSERT INTO _migrations (filename, checksum) VALUES (?, ?)', [RH109_F094, RH109_X32], 1);
            } elseif ($what === 'cks') {
                $ex('UPDATE _migrations SET checksum = ? WHERE filename = ?', [RH109_X32, RH109_F093], 1);
            } elseif ($what === 'partial') {
                $pdo->exec('DROP INDEX idx_wph_due');
                $pdo->exec('DROP TRIGGER wph_phone_erase_only');
                $ex('DELETE FROM _schema_checks WHERE migration = ?', [RH109_F093], 1);
            } elseif ($what === 'coltype') {
                rh109_dropcol($pdo);
                $pdo->exec('ALTER TABLE wa_conversations ADD COLUMN lead_ask_at INTEGER');
            } else {   // colonly: 093's own ALTER, alone
                $pdo->exec('ALTER TABLE wa_conversations ADD COLUMN lead_ask_at TEXT');
            }
            $pdo->commit();
            $m1 = $m093();
            $c16 = substr(RH109_X32, 0, 16);
            $ok1 = [
                'absent' => $absent093($m1),
                'row094' => $m1['mig093'] === 0 && $m1['last'] === RH109_F094 && $m1['after'] === 1 && $m1['objects'] === 0 && $m1['col'] === 0,
                'rowafter' => $m1['mig093'] === 1 && $m1['last'] === RH109_F094 && $m1['after'] === 1 && $m1['sc'] === '6/6' && $m1['objects'] === 5 && $m1['col'] === 1,
                'cks' => $m1['mig093'] === 1 && $m1['cks'] === $c16 && $m1['sc'] === '6/6' && $m1['objects'] === 5 && $m1['col'] === 1 && $m1['after'] === 0,
                'partial' => $m1['mig093'] === 1 && $m1['sc'] === 'missing' && $m1['objects'] === 3 && $m1['typed'] === 3 && $m1['col'] === 1 && $m1['coltype'] === 'TEXT' && $m1['after'] === 0,
                'coltype' => $m1['mig093'] === 1 && $m1['sc'] === '6/6' && $m1['objects'] === 5 && $m1['col'] === 1 && $m1['coltype'] === 'INTEGER',
                'colonly' => $m1['mig093'] === 0 && $m1['objects'] === 0 && $m1['col'] === 1 && $m1['coltype'] === 'TEXT' && $m1['last'] === RH109_F092,
            ][$what];
            if (!$ok1) throw new RuntimeException('ledger093: the book does not read as planted');
            $afterBook($kt);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'book',
                   'what' => ['absent' => "093 taken off whole: its trigger, three indexes and table dropped, its column dropped with every view made again byte for byte, its _schema_checks and ledger rows deleted (the book kept first)",
                              'row094' => "a ledger row for 094_a_later_file.sql after 092, 093 absent (the book kept first)",
                              'rowafter' => "a ledger row for 094_a_later_file.sql after a whole 093 (the book kept first)",
                              'cks' => "093's ledger checksum rewritten to one no file has: recorded once, not at the reviewed md5 (the book kept first)",
                              'partial' => "093's idx_wph_due and trigger dropped and its _schema_checks row deleted: the repair's one shape (the book kept first)",
                              'coltype' => "093's column made INTEGER, the views made again byte for byte: another shape (the book kept first)",
                              'colonly' => "093's column alone, as 093's own ALTER adds it, with no ledger row and none of its objects (the book kept first)"][$what],
                   'plant' => $what, 'mig093' => $m1['mig093'], 'sc' => $m1['sc'], 'objects' => $m1['objects'] . '/5', 'col' => $m1['col'],
                   'coltype' => $m1['coltype'], 'last' => substr($m1['last'], 0, 3), 'after' => $m1['after'], 'dig' => $dig];
        } elseif ($op === 'ledger093_undo') {
            if ((rh109_meta($keep, $tag, 'book')['plant'] ?? '') !== (string)$o['what']) throw new RuntimeException('ledger093_undo: that tag keeps the book for another plant');
            $r += $bookBackOp($keep, $tag, ['ledger093'], "the book put back (SQLite's backup), its digest as kept");
            $m1 = $m093();
            $r += ['plant' => (string)$o['what'], 'mig093' => $m1['mig093'], 'sc' => $m1['sc'], 'objects' => $m1['objects'] . '/5', 'col' => $m1['col'], 'last' => substr($m1['last'], 0, 3)];
        } elseif ($op === 'p093trg' || $op === 'stray093') {
            // ── the runner's own PARTIAL for 093, planted in its way (F17; H12): one object, 093 absent from the ledger ──
            $trg = $op === 'p093trg';
            $nm = $trg ? RH109_TRG : RH109_STRAY;
            $m0 = $m093();
            if ($m0['mig093'] !== 0) throw new RuntimeException($op . ': (p093:inledger) 093 is in the ledger already — the runner would not run it again');
            if (rh109_obj($pdo, $nm) !== null) throw new RuntimeException($op . ': an object of that name is there already');
            if ($trg && !rh109_has($pdo, '_schema_checks')) throw new RuntimeException('p093trg: the book has no _schema_checks table to plant on');
            $dig = rh109_bookdig($pdo);
            rh109_put0600($kt . '.meta', (string)json_encode(['kind' => $op, 'data' => rh109_here(), 'dig' => $dig]));
            $pdo->exec($trg ? RH109_TRG_SQL : RH109_STRAY_SQL);
            $ob = rh109_obj($pdo, $nm);
            if ($ob === null || $ob[0] !== ($trg ? 'trigger' : 'table')) throw new RuntimeException($op . ': not read back');
            if (rh109_bookdig($pdo, [$ob[0] . ':' . $nm]) !== $dig) throw new RuntimeException($op . ': something besides the planted object changed');
            rh109_put0600($kt . '.after', (string)json_encode(['sql' => hash('sha256', $ob[1])]));
            $r += ['fixture' => 1, 'places' => '-', 'kept' => $op,
                   'what' => $trg ? "a BEFORE INSERT trigger on _schema_checks for 093 (rh109_p093), whose abort the runner does not swallow: the next boot's PARTIAL, 093 recorded, no _schema_checks row"
                                  : "a table named as 093's last index (idx_wph_conv): the next boot's PARTIAL (there is already a table named), 093 recorded, its self-check 6/6 counting the name",
                   'object' => $ob[0], 'mig093' => 0, 'dig' => $dig];
        } elseif ($op === 'p093trg_undo' || $op === 'stray093_undo') {
            // ── that one object taken away, and nothing else: every other object and row the same across the DROP ──
            $trg = $op === 'p093trg_undo';
            $kind = $trg ? 'p093trg' : 'stray093';
            $nm = $trg ? RH109_TRG : RH109_STRAY;
            $type = $trg ? 'trigger' : 'table';
            rh109_meta($keep, $tag, $kind);
            $ob = rh109_obj($pdo, $nm);
            $want = hash('sha256', $trg ? RH109_TRG_SQL : RH109_STRAY_SQL);
            $planted = (string)(rh109_after($keep, $tag)['sql'] ?? $want);
            if ($ob === null) $since = 'already';
            elseif ($ob[0] !== $type) throw new RuntimeException($op . ': the object of that name is a ' . $ob[0] . ', not the planted ' . $type . ' — 093\'s own, which this undo never drops');
            elseif (hash('sha256', $ob[1]) !== $planted) throw new RuntimeException($op . ': the ' . $type . ' of that name is not the one planted');
            else $since = 'as-planted';
            $d0 = rh109_bookdig($pdo, [$type . ':' . $nm]);
            if ($ob !== null) $pdo->exec('DROP ' . strtoupper($type) . ' ' . $nm);
            if (rh109_obj($pdo, $nm) !== null) throw new RuntimeException($op . ': not taken away');
            $d1 = rh109_bookdig($pdo);
            if ($d1 !== $d0) throw new RuntimeException($op . ': something besides the planted object changed across the undo');
            rh109_unkeep($keep, $tag);
            $m1 = $m093();
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => $type, 'since' => $since,
                   'what' => 'the planted ' . $type . ' dropped and nothing else (every other object and row read the same across the DROP)',
                   'mig093' => $m1['mig093'], 'sc' => $m1['sc'], 'objects' => $m1['objects'] . '/5', 'typed' => $m1['typed'], 'col' => $m1['col'], 'dig' => $d1];
        } elseif ($op === 'mlog_add' || $op === 'mlog_pad') {
            // ── migration.log in the runner's own shape (F17a, N12e/N12f): judged first, then the file kept, its bytes and mode ──
            [$cr] = $fRead($lf, 'migration.log');
            $size0 = strlen((string)$cr);
            if ($cr !== null && $cr !== '' && substr($cr, -1) !== "\n") throw new RuntimeException($op . ': (mlog:notlines) migration.log does not end with a line — not the runner\'s; nothing kept');
            $want = RH109_LOGMAX + ($op === 'mlog_pad' ? (int)$o['over'] : 0);
            // mlog_pad is measured against the log's REAL size now, never a size guessed before the run: 262144 + over, or refused
            if ($op === 'mlog_pad' && $size0 >= $want) {
                throw new RuntimeException('mlog_pad: (mlogpad:long:' . $size0 . ') migration.log is that long already — the runner\'s next write halves it as it stands; nothing padded, nothing kept');
            }
            [$c0, $mode] = $fileKeep($kt, 'mlog', $lf, 'migration.log');
            if (rh109_shaof($c0) !== rh109_shaof($cr)) throw new RuntimeException($op . ': migration.log moved while it was read — kept as it now is; undo it with mlog_back');
            $txt = (string)$c0;
            $kinds = [];
            if ($op === 'mlog_add') {
                foreach ($o['lines'] as $l) { $txt .= $mlogLine($l); $kinds[] = $l['kind'] . ':' . $l['file']; }
            } else {
                $i = 0;
                while (strlen($txt) < $want) {
                    $head = '[' . date('Y-m-d H:i:s') . '] rh109 padding line ' . sprintf('%06d', ++$i) . ', no migration ';
                    $room = $want - strlen($txt) - 1;
                    if ($room < strlen($head)) $line = str_repeat('.', max(0, $room)) . "\n";
                    else $line = $head . str_repeat('.', max(0, min(120, $room) - strlen($head))) . "\n";
                    $txt .= $line;
                }
                if (strlen($txt) !== $want) throw new RuntimeException('mlog_pad: not padded to the bytes asked — kept; undo it with mlog_back');
            }
            rh109_replace($lf, $txt, $mode);
            if (rh109_sha($lf) !== hash('sha256', $txt)) throw new RuntimeException($op . ': not written whole — kept; undo it with mlog_back');
            rh109_put0600($kt . '.after', (string)json_encode(['sha256' => hash('sha256', $txt)]));
            $hv = $halving($txt);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'migration.log',
                   'what' => $op === 'mlog_add' ? "lines appended to migration.log in the runner's own shape (the file kept first)"
                                                : "migration.log padded with lines that name no migration to 262144 + over bytes, measured on its real size now (the file kept first): over the limit, the runner's next WRITE halves it before it appends — paroff093_after says where 093's first PARTIAL line will then stand (P′), or '-' where the halving drops it",
                   'lines' => $op === 'mlog_add' ? implode(',', $kinds) : '-', 'size0' => $size0, 'size' => strlen($txt)]
                + $hv + ['zone' => 'UTC', 'sha' => rh109_s16(hash('sha256', $txt))];
        } elseif ($op === 'mlog_back') {
            [$since, $how, $sha] = $fileBack($keep, $tag, 'mlog', $lf, 'migration.log');
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => 'migration.log', 'since' => $since, 'what' => 'migration.log ' . $how, 'sha' => $sha];
        } elseif ($op === 'cq_add') {
            // ── the assistant's reply rows (carried): through storeMessage, their metadata as replyMeta writes it; the book kept first ──
            foreach (['wa_conversations', 'wa_messages'] as $tb) if (!rh109_has($pdo, $tb)) throw new RuntimeException('cq_add: the book has no ' . $tb);
            $dig = $bookKeep($keep, $tag, ['for' => 'cq_add']);
            $body = RH109_MARK . ' a reply of the assistant, planted by cq_add';
            $opts = [['n' => 1, 'option' => 'standard', 'kit' => RH109_MARK . ' kit one', 'plan' => RH109_MARK . ' plan one'],
                     ['n' => 2, 'option' => 'mini', 'kit' => RH109_MARK . ' kit two', 'plan' => RH109_MARK . ' plan two']];
            $conv = new ConversationService($data, $pdo);
            $ids = []; $cids = []; $nq = 0; $nesc = 0; $nbad = 0;
            $pdo->beginTransaction();
            foreach ($o['rows'] as $row) {
                $c = $conv->ensureConversation(ltrim((string)$row['phone'], '+'), 'sales', (string)$row['name'], 'webhook');
                $cid = (int)($c['id'] ?? 0);
                if ($cid <= 0) throw new RuntimeException('cq_add: no conversation');
                $mm = ['channel' => 'sales', 'own_len' => strlen($body)];
                if ($row['cq'] === 1) $mm['cq'] = ['v' => 1, 'yes' => true, 'opts' => $opts];
                $meta = $row['form'] === 'plain' ? $mm : (string)json_encode($row['cq'] === 1 ? $mm : ['channel' => 'sales']);
                $bad = array_key_exists('sent_at', $row);
                $at = gmdate('Y-m-d H:i:s', time() - ($bad ? 0 : (int)$row['ago_s']));
                $id = $conv->storeMessage($cid, ['direction' => 'out', 'role' => 'assistant', 'body' => $body, 'agent_name' => 'DishNet AI',
                                                 'wa_message_id' => null, 'metadata' => $meta, 'sent_at' => $at]);
                if (!is_int($id) || $id <= 0) throw new RuntimeException('cq_add: storeMessage stored nothing');
                if ($bad) {
                    $u = $pdo->prepare('UPDATE wa_messages SET sent_at = ? WHERE id = ?');
                    $u->execute([RH109_BADTIME, $id]);
                    if ($u->rowCount() !== 1) throw new RuntimeException('cq_add: the stamp was not rewritten');
                    $nbad++;
                }
                $q = $pdo->prepare('SELECT conversation_id, direction, role, sent_at, metadata FROM wa_messages WHERE id = ?');
                $q->execute([$id]);
                $got = $q->fetch(PDO::FETCH_ASSOC);
                $md = is_array($got) ? (string)$got['metadata'] : '';
                $once = json_decode($md, true);
                $dec = is_string($once) ? json_decode($once, true) : $once;
                $hasP = strpos($md, '"cq":') !== false;
                $hasE = strpos($md, '\"cq\":') !== false;
                $form = $row['form'] === 'plain' ? is_array($once) : is_string($once);
                $cqOk = $row['cq'] === 1
                    ? (($row['form'] === 'plain' ? ($hasP && !$hasE) : ($hasE && !$hasP)) && is_array($dec) && ($dec['cq']['v'] ?? null) === 1 && ($dec['cq']['yes'] ?? null) === true)
                    : (!$hasP && !$hasE && is_array($dec) && !array_key_exists('cq', $dec));
                if (!is_array($got) || (int)$got['conversation_id'] !== $cid || $got['direction'] !== 'out' || $got['role'] !== 'assistant'
                    || (string)$got['sent_at'] !== ($bad ? RH109_BADTIME : $at) || !$form || !$cqOk) {
                    throw new RuntimeException('cq_add: a row does not read back as written');
                }
                $ids[] = $id;
                $cids[$cid] = 1;
                if ($row['cq'] === 1) $nq++;
                if ($row['form'] === 'escaped') $nesc++;
            }
            $pdo->commit();
            unset($conv, $c, $q, $u);
            $afterBook($kt);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'book',
                   'what' => "the assistant's reply rows through ConversationService::storeMessage, their metadata as replyMeta writes it and the one stamp that is not a time rewritten after it (fixtures); the book kept first",
                   'rows' => count($ids), 'ids' => implode(',', $ids), 'convs' => count($cids), 'cq_rows' => $nq, 'escaped' => $nesc, 'unparsed' => $nbad, 'dig' => $dig];
        } elseif ($op === 'cq_back') {
            $r += $bookBackOp($keep, $tag, ['cq_add'], "the book put back (SQLite's backup), its digest as kept");
        } elseif ($op === 'whlog_add') {
            // ── webhook_log.json's records in whLog's own shape (carried): the file kept first ──
            [$c0, $mode] = $fileKeep($kt, 'whlog', $wf, 'webhook_log.json');
            $log = [];
            if ($c0 !== null) {
                $d = json_decode($c0, true);
                if (!is_array($d)) throw new RuntimeException('whlog_add: webhook_log.json does not decode');
                $log = $d;
            }
            $new = [];
            foreach ($o['records'] as $rec) {
                $maxId = empty($log) ? 0 : max(array_map(function ($x): int { return is_array($x) ? (int)($x['id'] ?? 0) : 0; }, $log));
                array_unshift($log, ['id' => $maxId + 1, 'event' => 'rh109_plant', 'message' => (string)$rec['message'], 'data' => [],
                                     'received_at' => (string)$rec['received_at'], 'ip' => '']);
                $new[] = $maxId + 1;
            }
            $all = count($log);
            $log = array_slice($log, 0, RH109_WHMAX);
            $txt = json_encode($log, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
            if (!is_string($txt)) throw new RuntimeException('whlog_add: not encoded');
            rh109_replace($wf, $txt, $mode);
            if (rh109_sha($wf) !== hash('sha256', $txt)) throw new RuntimeException('whlog_add: not written whole');
            rh109_put0600($kt . '.after', (string)json_encode(['sha256' => hash('sha256', $txt)]));
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'webhook_log.json',
                   'what' => "records put in front of webhook_log.json in whLog's own shape, the list cut to its first " . RH109_WHMAX . ' (the file kept first)',
                   'records' => count($new), 'ids' => implode(',', $new), 'total' => count($log), 'cut' => $all - count($log), 'sha' => rh109_s16(hash('sha256', $txt))];
        } elseif ($op === 'whlog_back') {
            [$since, $how, $sha] = $fileBack($keep, $tag, 'whlog', $wf, 'webhook_log.json');
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => 'webhook_log.json', 'since' => $since, 'what' => 'webhook_log.json ' . $how, 'sha' => $sha];
        } elseif ($op === 'sc_add') {
            // ── one _schema_checks row (the .sc109touch hook, carried): the table's rows kept first, with their rowids ──
            $rows0 = $scRows();
            foreach ($rows0 as $x) if ((string)$x[1] === RH109_SC) throw new RuntimeException('sc_add: the row is there already');
            $j0 = (string)json_encode($rows0);
            rh109_put0600($kt . '.meta', (string)json_encode(['kind' => 'sc', 'data' => rh109_here(), 'sha256' => hash('sha256', $j0), 'rows' => count($rows0)]));
            rh109_put0600($kt . '.orig', $j0);
            $i = $pdo->prepare('INSERT INTO _schema_checks (migration, expected, found, checked_at) VALUES (?, 1, 1, ?)');
            $i->execute([RH109_SC, gmdate('Y-m-d H:i:s')]);
            $rows1 = $scRows();
            if (count($rows1) !== count($rows0) + 1 || array_slice($rows1, 0, count($rows0)) !== $rows0) throw new RuntimeException('sc_add: not exactly one row added');
            rh109_put0600($kt . '.after', (string)json_encode(['sha256' => hash('sha256', (string)json_encode($rows1))]));
            $r += ['fixture' => 1, 'places' => '-', 'kept' => '_schema_checks',
                   'what' => 'one _schema_checks row inserted (the table\'s rows kept first, with their rowids)', 'rows' => count($rows1), 'row' => RH109_SC . ':1/1'];
        } elseif ($op === 'sc_back') {
            $m = rh109_meta($keep, $tag, 'sc');
            $j0 = @file_get_contents($kt . '.orig');
            $rows0 = is_string($j0) && hash('sha256', $j0) === (string)$m['sha256'] ? json_decode($j0, true) : null;
            if (!is_array($rows0)) throw new RuntimeException('sc_back: the kept rows are not what was kept');
            $since = rh109_since(hash('sha256', (string)json_encode($scRows())), (string)$m['sha256'], (string)(rh109_after($keep, $tag)['sha256'] ?? ''));
            $pdo->beginTransaction();
            $pdo->exec('DELETE FROM _schema_checks');
            $i = $pdo->prepare('INSERT INTO _schema_checks (rowid, migration, expected, found, checked_at) VALUES (?, ?, ?, ?, ?)');
            foreach ($rows0 as $x) $i->execute(array_values((array)$x));
            $pdo->commit();
            if (hash('sha256', (string)json_encode($scRows())) !== (string)$m['sha256']) throw new RuntimeException('sc_back: not put back row for row');
            rh109_unkeep($keep, $tag);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => '_schema_checks', 'since' => $since,
                   'what' => '_schema_checks put back row for row, rowids included', 'rows' => count($rows0)];
        } elseif ($op === 'wb_add') {
            // ── win-back today (WB-N1; F14): claims through dedupMark, ledger rows through recordNotify; the book kept first ──
            [$nc, $agoD, $nl] = [(int)$o['claims'], (int)$o['ago_d'], (int)$o['ledger']];
            $cfg = PluginConfig::read($root, $data);
            if ($nl > 0 && (string)($cfg['wa_send_ledger'] ?? '') !== 'on') throw new RuntimeException('wb_add: (wbadd:ledger:off) wa_send_ledger is not on, so the release records no win-back row; nothing was written');
            if ($nl > 0 && !rh109_has($pdo, 'wa_auto_sends')) throw new RuntimeException('wb_add: (wbadd:ledger:notable) the book has no wa_auto_sends table; nothing was written');
            $dig = $bookKeep($keep, $tag, ['for' => 'wb_add']);
            $hadT = rh109_has($pdo, 'notification_dedup');
            $keys = [];
            if ($nc > 0) {
                require_once $root . '/lib/NotificationService.php';
                $ns = new NotificationService($s, $cfg);
                $id = RH109_WBFROM;
                $q = function (string $k) use (&$pdo): int {
                    if (!rh109_has($pdo, 'notification_dedup')) return 0;
                    $st = $pdo->prepare('SELECT COUNT(*) FROM notification_dedup WHERE dedup_key = ?');
                    $st->execute([$k]);
                    return (int)$st->fetchColumn();
                };
                while (count($keys) < $nc) {
                    if ($id > RH109_WBFROM + 999) throw new RuntimeException('wb_add: no free fictitious service id');
                    $k = 'WB' . $id++;
                    if ($q($k) > 0) continue;
                    if (!$ns->dedupMark($k)) throw new RuntimeException('wb_add: dedupMark did not claim a free key');
                    if ($q($k) !== 1) throw new RuntimeException('wb_add: dedupMark wrote nothing (it answers true on an error too)');
                    $keys[] = $k;
                }
                unset($ns);
                $at = gmdate('Y-m-d H:i:s', time() - $agoD * 86400);
                $u = $pdo->prepare('UPDATE notification_dedup SET sent_at = ? WHERE dedup_key = ?');
                foreach ($keys as $k) { $u->execute([$at, $k]); if ($u->rowCount() !== 1) throw new RuntimeException('wb_add: a claim\'s age was not written'); }
            }
            $nrec = 0;
            if ($nl > 0) {
                require_once $root . '/lib/WaSendBudget.php';
                $cnt = function () use (&$pdo): int { return (int)$pdo->query("SELECT COUNT(*) FROM wa_auto_sends WHERE kind = 'winback'")->fetchColumn(); };
                $b0 = $cnt();
                for ($i = 0; $i < $nl; $i++) {
                    WaSendBudget::recordNotify($s, $cfg, 'account', 'ops_win_back', RH109_RANGE . sprintf('%02d', 80 + $i), true, '',
                                               (string)json_encode(['key' => ['id' => 'RH109WB-' . bin2hex(random_bytes(6))]]));
                }
                $nrec = $cnt() - $b0;
                if ($nrec !== $nl) throw new RuntimeException('wb_add: (wbadd:ledger:recorded:' . $nrec . ':' . $nl . ') recordNotify writes nothing, silently, without evo_instance_account or off Uganda; the book is kept — undo it with wb_back');
            }
            $afterBook($kt);
            $r += ['fixture' => count($keys) > 0 ? 1 : 0, 'places' => '-', 'kept' => 'book',
                   'what' => "win-back's claims through NotificationService::dedupMark (their sent_at then rewritten by a direct UPDATE: a fixture) and its ledger rows through WaSendBudget::recordNotify(…, 'ops_win_back', …); the book kept first",
                   'claims' => count($keys), 'ago_d' => $agoD, 'ledger' => $nl > 0 ? $nrec : 'none', 'table' => $hadT ? 'present' : 'made', 'dig' => $dig];
        } elseif ($op === 'wb_drop') {
            // ── win-back unread (WB_A unread): notification_dedup renamed, the book kept first ──
            if (!rh109_has($pdo, 'notification_dedup')) throw new RuntimeException('wb_drop: notification_dedup is not there');
            if (rh109_obj($pdo, 'rh109_notification_dedup') !== null) throw new RuntimeException('wb_drop: the renamed table is there already');
            $dig = $bookKeep($keep, $tag, ['for' => 'wb_drop']);
            // legacy_alter_table (A3's first trial, 28 Dec): a modern RENAME re-checks every view, and 027's v_lte_pending_jobs
            // orders by j.run_after, a column 002's job_queue does not have — so SQLite refuses ("error in view
            // v_lte_pending_jobs: no such column: j.run_after") on every book the release meets. The legacy form renames the
            // table and its index alone; the book was kept first and wb_back puts it back whole
            $pdo->exec('PRAGMA legacy_alter_table = ON');
            $pdo->exec('ALTER TABLE notification_dedup RENAME TO rh109_notification_dedup');
            $pdo->exec('PRAGMA legacy_alter_table = OFF');
            if (rh109_has($pdo, 'notification_dedup')) throw new RuntimeException('wb_drop: not renamed');
            $afterBook($kt);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'book', 'what' => 'notification_dedup renamed rh109_notification_dedup (the book kept first)', 'dig' => $dig];
        } elseif ($op === 'wb_back') {
            $r += $bookBackOp($keep, $tag, ['wb_add', 'wb_drop'], "the book put back (SQLite's backup), its digest as kept");
        } elseif ($op === 'nd_make') {
            // ── production's reading at S0 (FX-10): notification_dedup there, no claim; made by the release's own writer ──
            $cnt = function () use (&$pdo): int { return (int)$pdo->query("SELECT COUNT(*) FROM notification_dedup WHERE dedup_key GLOB 'WB[0-9]*'")->fetchColumn(); };
            if (rh109_has($pdo, 'notification_dedup')) {
                $r += ['fixture' => 0, 'places' => '-', 'kept' => 'none', 'what' => 'notification_dedup is there already: nothing written, nothing kept', 'nd' => 'already', 'claims' => $cnt()];
            } else {
                $dig = $bookKeep($keep, $tag, ['for' => 'nd_make']);
                try {   // a refusal from here on puts the book back itself and keeps nothing (round 3): it must never reach S0
                    require_once $root . '/lib/NotificationService.php';
                    $ns = new NotificationService($s, PluginConfig::read($root, $data));
                    $ns->dedupMark(RH109_ND);
                    unset($ns);
                    if (!rh109_has($pdo, 'notification_dedup') || (int)$pdo->query("SELECT COUNT(*) FROM notification_dedup WHERE dedup_key = '" . RH109_ND . "'")->fetchColumn() !== 1) {
                        throw new RuntimeException('nd_make: (nd:notmade) dedupMark made no table or no row (it answers true on an error too)');
                    }
                    $afterBook($kt);
                } catch (Throwable $e) {
                    // round 4: a message with no code of its own (a busy book, the class's own exception) gets nd_make's, so
                    // the refusal is never one a case cannot match; the put-back's own words follow it
                    $em = $e->getMessage();
                    throw new RuntimeException((rh109_coded($em) ? $em : 'nd_make: (nd:notmade) ' . $em) . ' — ' . $selfBack($keep, $tag, 'nd_make', 'nd_back', $dig));
                }
                $r += ['fixture' => 0, 'places' => '-', 'kept' => 'book', 'what' => "notification_dedup made by NotificationService::dedupMark with one key that is not a claim (the book kept first)",
                       'nd' => 'made', 'claims' => $cnt(), 'dig' => $dig];
            }
        } elseif ($op === 'settle109') {
            // ── a 109-pre plant made part of S0 (nd_make, fu_age), only where it kept the book: what it planted asserted there,
            // its keep taken away — so KEEP109 reads empty at S0. fu_add is never settled: it plants on a copy alone ──
            $for = (string)$o['for'];
            $m = rh109_meta($keep, $tag, 'book');
            if (($m['for'] ?? '') !== $for) throw new RuntimeException('settle109: (settle:for) that tag keeps the book for another plant');
            $extra = [];
            if ($for === 'nd_make') {
                if (!rh109_has($pdo, 'notification_dedup') || (int)$pdo->query("SELECT COUNT(*) FROM notification_dedup WHERE dedup_key = '" . RH109_ND . "'")->fetchColumn() !== 1) {
                    throw new RuntimeException('settle109: (settle:nd) notification_dedup or its one row is not there');
                }
                $extra = ['claims' => (int)$pdo->query("SELECT COUNT(*) FROM notification_dedup WHERE dedup_key GLOB 'WB[0-9]*'")->fetchColumn()];
            } else {
                [$sMax, $sFrom, $sUnread, $sWhich] = $fuMax(rh109_cfgroot($o, $root), 'settle109');
                $cf = $fuCounts($sMax);
                if ($cf['win'] !== 0 || $cf['openwin'] !== 0 || $cf['approvedlive'] !== 0) {
                    throw new RuntimeException('settle109: (settle:fuage:' . $cf['win'] . ':' . $cf['openwin'] . ':' . $cf['approvedlive'] . ') a conversation, an open enquiry follow-up or an approved draft is inside the window again — not settled');
                }
                $extra = ['win' => 0, 'openwin' => 0, 'approvedlive' => 0, 'open' => $cf['open'], 'approved' => $cf['approved'], 'stale_before' => $cf['stale_before'],
                          'max_age_h' => rh109_hours($sMax), 'max_from' => $sFrom, 'max_unread' => $sUnread, 'cfgroot' => $sWhich];
            }
            $since = rh109_since(rh109_bookdig($pdo), (string)$m['dig'], (string)(rh109_after($keep, $tag)['dig'] ?? ''));
            rh109_unkeep($keep, $tag);
            $r += ['fixture' => 0, 'places' => '-', 'kept' => 'none', 'since' => $since, 'for' => $for,
                   'what' => 'the plant accepted as the state from here (S0): what it planted is there, its keep taken away'] + $extra;
        } elseif ($op === 'nd_back') {
            $r += $bookBackOp($keep, $tag, ['nd_make'], "the book put back (SQLite's backup), its digest as kept");
        } elseif ($op === 'fu_age_back') {
            $r += $bookBackOp($keep, $tag, ['fu_age'], "the book put back (SQLite's backup), its digest as kept: every aged stamp as it was");
        } elseif ($op === 'kyc_add') {
            // ── the hardware list (FW-G1 d; F7): rows through SqliteStore::appendWithId, titled from the pin's catalogue ──
            $names = rh109_catnames();
            $dig = $bookKeep($keep, $tag, ['for' => 'kyc_add']);
            $had = rh109_has($pdo, 'kyc_devices');
            $ids = []; $a1 = 0; $a2 = 0;
            foreach ($o['rows'] as $row) {
                $rec = ['title' => $names[$row['as']]];
                if ($row['active'] !== null) $rec['is_active'] = $row['active'];
                $got = $s->appendWithId('kyc_devices.json', $rec);
                $id = (int)($got['id'] ?? 0);
                if ($id <= 0) throw new RuntimeException('kyc_add: appendWithId gave no id');
                $q = $pdo->prepare('SELECT data FROM [kyc_devices] WHERE id = ?');
                $q->execute([$id]);
                $x = json_decode((string)$q->fetchColumn(), true);
                if (!is_array($x) || ($x['title'] ?? null) !== $rec['title'] || array_key_exists('is_active', $x) !== array_key_exists('is_active', $rec)
                    || ($row['active'] !== null && $x['is_active'] !== $row['active'])) {
                    throw new RuntimeException('kyc_add: a row does not read back as written');
                }
                $ids[] = $id;
                if ($row['as'] === 'withheld') { if (!empty($x['is_active'])) $a1++; if (!isset($x['is_active']) || !empty($x['is_active'])) $a2++; }
            }
            $afterBook($kt);
            $r += ['fixture' => 0, 'places' => '-', 'kept' => 'book',
                   'what' => "hardware-list rows through SqliteStore::appendWithId('kyc_devices.json'), titled with the pin's catalogue names (never typed); the book kept first",
                   'rows' => count($ids), 'ids' => implode(',', $ids), 'withheld_rows' => count(array_filter($o['rows'], function ($x): bool { return $x['as'] === 'withheld'; })),
                   'active_api_retailer' => $a1, 'active_api_index' => $a2, 'table' => $had ? 'present' : 'made', 'dig' => $dig];
        } elseif ($op === 'kyc_back') {
            $r += $bookBackOp($keep, $tag, ['kyc_add'], "the book put back (SQLite's backup), its digest as kept");
        } elseif ($op === 'fu_add') {
            // ── the follow-ups FW's strip revives (F16): enquiry threads whose reply carries a recorded UCC form — ON A COPY ONLY
            // (the marker .rh109-copy the harness writes when it copies; no master pass reads a copy), so that the live book never
            // holds these numbers: S0's range-free reading and every later range sweep stay clean, and no follow-up job of the
            // live install can ever act on them. window=out (a day or more beyond followup_max_age_hours): F16's reading;
            // window=in: the positive control of rh109q.py fuwin, the reading that must find nothing in the live book ──
            if (!is_file($data . '/.rh109-copy') || is_link($data . '/.rh109-copy')) {
                throw new RuntimeException('fu_add: (fuadd:notcopy) fu_add plants on a copy alone (a data folder holding .rh109-copy) — the live book never holds these numbers; nothing written');
            }
            foreach (['wa_conversations', 'wa_messages'] as $tb) if (!rh109_has($pdo, $tb)) throw new RuntimeException('fu_add: the book has no ' . $tb);
            [$nt, $agoH] = [(int)$o['threads'], (int)$o['ago_h']];
            [$maxAge, $maxFrom, $maxUnread, $cfgWhich] = $fuMax(rh109_cfgroot($o, $root), 'fu_add');
            // three ways (round 3): out where ago_h lies a day or more beyond the max age (followup_scan never opens it, and the
            // clock only carries it further out); in where it lies an hour or more inside (the clock moving minutes during the
            // step cannot carry it out); between, neither the reading nor its control — refused before anything is kept
            if ($agoH >= $maxAge + 24) $window = 'out';
            elseif ($agoH + 1 <= $maxAge) $window = 'in';
            else throw new RuntimeException('fu_add: (fuadd:edge:' . $agoH . ':' . rh109_hours($maxAge) . ') ago_h lies less than a day beyond followup_max_age_hours, or less than an hour inside it: neither the reading nor its control; nothing written');
            $quiet = rh109_quiet($root);
            $t = rh109_pintext();
            $in = RH109_MARK . ' a question about a kit, planted by fu_add';
            $outb = RH109_MARK . ' a reply of the assistant, planted by fu_add. ' . (string)$t['legacy0'];
            if (EmailReplyPolicy::scanForEscalation($in)['escalate']) throw new RuntimeException('fu_add: the question would escalate by itself');
            $esc = EmailReplyPolicy::scanForEscalation($outb);
            if (!$esc['escalate']) throw new RuntimeException('fu_add: the reply does not escalate under the whole-text scan — the control of these threads does not hold');
            if (!rh109_text($in, 200) || !rh109_text($outb, 600)) throw new RuntimeException('fu_add: a text is not the rehearsal\'s');
            $phones = [];
            for ($i = 0; $i < $nt; $i++) $phones[] = RH109_RANGE . sprintf('%02d', 60 + $i);
            $chk = $pdo->prepare('SELECT COUNT(*) FROM wa_conversations WHERE phone = ?');
            foreach ($phones as $ph) { $chk->execute([$ph]); if ((int)$chk->fetchColumn() !== 0) throw new RuntimeException('fu_add: a conversation on that number is there already'); }
            $dig = $bookKeep($keep, $tag, ['for' => 'fu_add']);
            $conv = new ConversationService($data, $pdo);
            $t0 = time() - $agoH * 3600;
            $cids = []; $mids = [];
            $pdo->beginTransaction();
            foreach ($phones as $i => $ph) {
                $c = $conv->ensureConversation($ph, 'sales', RH109_MARK . ' fu thread ' . ($i + 1), 'webhook');
                $cid = (int)($c['id'] ?? 0);
                if ($cid <= 0) throw new RuntimeException('fu_add: no conversation');
                $a = $conv->storeMessage($cid, ['direction' => 'in', 'role' => 'customer', 'body' => $in, 'sent_at' => gmdate('Y-m-d H:i:s', $t0)]);
                $b = $conv->storeMessage($cid, ['direction' => 'out', 'role' => 'assistant', 'body' => $outb, 'agent_name' => 'DishNet AI',
                                                'wa_message_id' => null, 'metadata' => ['channel' => 'sales'], 'sent_at' => gmdate('Y-m-d H:i:s', $t0 + 60)]);
                if (!is_int($a) || !is_int($b) || $a <= 0 || $b <= 0) throw new RuntimeException('fu_add: storeMessage stored nothing');
                $q = $pdo->prepare('SELECT id, direction, role, body FROM wa_messages WHERE conversation_id = ? ORDER BY sent_at ASC, id ASC');
                $q->execute([$cid]);
                $got = $q->fetchAll(PDO::FETCH_ASSOC);
                $lc = $pdo->prepare('SELECT last_customer_at FROM wa_conversations WHERE id = ?');
                $lc->execute([$cid]);
                if (count($got) !== 2 || $got[0]['direction'] !== 'in' || $got[0]['body'] !== $in || $got[1]['role'] !== 'assistant' || $got[1]['body'] !== $outb
                    || (string)$lc->fetchColumn() !== gmdate('Y-m-d H:i:s', $t0)) {
                    throw new RuntimeException('fu_add: a thread does not read back as written');
                }
                $cids[] = $cid;
                $mids[] = $a;
                $mids[] = $b;
            }
            $pdo->commit();
            unset($conv, $c, $q, $lc);
            $afterBook($kt);
            $r += ['fixture' => 0, 'places' => '-', 'kept' => 'book',
                   'what' => "enquiry threads on a copy through ConversationService::ensureConversation and ::storeMessage — the customer's question, then the assistant's reply carrying the pin's QuoteTaxLine::LEGACY[0] — " . ($window === 'out' ? "beyond followup_scan's window" : "inside followup_scan's window (the window reading's control)") . " (the copy's book kept first)",
                   'threads' => count($cids), 'convs' => implode(',', $cids), 'rows' => count($mids), 'esc_reply' => $esc['matched'], 'esc_question' => 0,
                   'max_age_h' => rh109_hours($maxAge), 'max_from' => $maxFrom, 'max_unread' => $maxUnread, 'cfgroot' => $cfgWhich, 'ago_h' => $agoH, 'window' => $window,
                   'quiet_h' => $quiet, 'past_quiet' => ($window === 'in' && $agoH >= $quiet) ? 1 : 0, 'copy' => 1, 'dig' => $dig];
        } elseif ($op === 'fu_age') {
            // ── F16 (decided): S0 runs followup_enabled and followup_auto_send on, as production does (RD14). Before 109-pre turns
            // them on, every conversation the chain left inside followup_scan's window — or that the clock would carry into it —
            // is aged out, recorded and asserted: its last_customer_at, and the copy every OPEN enquiry follow-up holds, moved
            // back by one common shift so that the newest lies a minute before followup_max_age_hours + beyond_h hours ago. The
            // rows are chosen by the scan's own text comparison; the book is kept first; the change is one transaction; the
            // counts the four jobs would act on are read before and after (fuCounts). Nothing to age: nothing kept ──
            foreach (['wa_conversations', 'followups'] as $tb) if (!rh109_has($pdo, $tb)) throw new RuntimeException('fu_age: (fuage:notable) the book has no ' . $tb);
            [$maxAge, $maxFrom, $maxUnread, $cfgWhich] = $fuMax(rh109_cfgroot($o, $root), 'fu_age');
            $cfg = PluginConfig::read(rh109_cfgroot($o, $root), $data);
            require_once $root . '/lib/StaffJobsGate.php';
            $ug = StaffJobsGate::applies($cfg, $data);
            $beyond = (int)$o['beyond_h'];
            $c0 = $fuCounts($maxAge);
            if (!$ug && ($c0['open'] > 0 || $c0['approved'] > 0)) {
                throw new RuntimeException('fu_age: (fuage:notug) off Uganda neither due() nor the sender reads a follow-up\'s age, so ageing cannot make an open follow-up or an approved draft ineligible; nothing written');
            }
            $edgeTs = time() - (int)(($maxAge + $beyond) * 3600);
            $edge = gmdate('Y-m-d H:i:s', $edgeTs);
            $fk = $fuKind();
            $sq = $pdo->prepare('SELECT id, last_customer_at FROM wa_conversations WHERE last_customer_at IS NOT NULL AND last_customer_at >= ? ORDER BY id');
            $sq->execute([$edge]);
            $convs = $sq->fetchAll(PDO::FETCH_NUM);
            $sq = $pdo->prepare('SELECT f.id, f.last_customer_at, f.conversation_id FROM followups f WHERE f.closed_at IS NULL AND f.last_customer_at >= ?' . $fk . ' ORDER BY f.id');
            $sq->execute([$edge]);
            $fus = $sq->fetchAll(PDO::FETCH_NUM);
            $own = '-';
            if (array_key_exists('phones', $o)) {
                // a case's own conversation(s) (F16's per-case rule, round 3): the rows chosen must be exactly these and their
                // open follow-ups — anything else inside the window means S0's emptiness no longer holds, which is a finding to
                // read, never one to age away. Refused before anything is kept
                $pq = $pdo->prepare('SELECT id FROM wa_conversations WHERE phone = ? OR phone = ?');
                $chosen = array_map(function ($x): int { return (int)$x[0]; }, $convs);
                $mine = []; $missing = 0;
                foreach ($o['phones'] as $nn) {   // every conversation on the number (one a channel), as stored with or without '+'
                    $pq->execute([RH109_RANGE . $nn, '+' . RH109_RANGE . $nn]);
                    $hit = array_map('intval', $pq->fetchAll(PDO::FETCH_COLUMN));
                    if ($hit === []) throw new RuntimeException('fu_age: (fuage:phone:' . $nn . ":0) no conversation on that number of the rehearsal's; nothing aged, nothing kept");
                    foreach ($hit as $h) $mine[$h] = 1;
                    if (array_intersect($hit, $chosen) === []) $missing++;   // none of the number's conversations inside the window
                }
                $others = count(array_diff($chosen, array_keys($mine))) + count(array_filter($fus, function ($x) use ($mine): bool { return !isset($mine[(int)$x[2]]); }));
                if ($others > 0) throw new RuntimeException('fu_age: (fuage:others:' . $others . ") a conversation or open follow-up besides the case's own lies inside the window or newer; nothing aged, nothing kept");
                if ($missing > 0) throw new RuntimeException('fu_age: (fuage:notinwin:' . $missing . ") a case's own number has no conversation inside the window or newer: nothing of it to age, nothing kept");
                $own = implode(',', $o['phones']);
            }
            $before = ['win0' => $c0['win'], 'openwin0' => $c0['openwin'], 'open' => $c0['open'], 'approved' => $c0['approved'], 'approvedlive0' => $c0['approvedlive'],
                       'max_age_h' => rh109_hours($maxAge), 'max_from' => $maxFrom, 'max_unread' => $maxUnread, 'cfgroot' => $cfgWhich,
                       'beyond_h' => $beyond, 'edge' => $edge, 'ug' => $ug ? 1 : 0, 'phones' => $own];
            if ($convs === [] && $fus === []) {
                $r += ['fixture' => 0, 'places' => '-', 'kept' => 'none', 'fuage' => 'none',
                       'what' => "no conversation and no open enquiry follow-up inside followup_scan's window or newer: nothing written, nothing kept",
                       'aged' => 0, 'aged_fu' => 0, 'shift_s' => 0, 'shift_h' => 0, 'ids' => '-', 'ids_sha' => '-', 'ids_all' => '-', 'fuids' => '-', 'fuids_sha' => '-', 'fuids_all' => '-']
                    + $before + ['win' => $c0['win'], 'openwin' => $c0['openwin'], 'approvedlive' => $c0['approvedlive']];
            } else {
                $ts = function (string $v): int {   // a stamp the release writes (gmdate 'Y-m-d H:i:s'), else -1
                    if (preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$/', $v) !== 1) return -1;
                    $t = strtotime($v . ' UTC');
                    return ($t === false || gmdate('Y-m-d H:i:s', $t) !== $v) ? -1 : (int)$t;
                };
                $max = 0;
                foreach (array_merge($convs, $fus) as $x) {
                    $t = $ts((string)$x[1]);
                    if ($t < 0) throw new RuntimeException('fu_age: (fuage:unparsed) a last_customer_at that is not a UTC time of the release\'s form — nothing aged, nothing written, nothing kept');
                    if ($t > $max) $max = $t;
                }
                $shift = $max - ($edgeTs - 60);   // >= 60: every chosen stamp is at or after the edge, by the scan's own comparison
                $dig = $bookKeep($keep, $tag, ['for' => 'fu_age']);
                try {   // a refusal from here on puts the book back itself and keeps nothing (round 3): it must never reach S0
                    $pdo->beginTransaction();
                    $u = $pdo->prepare('UPDATE wa_conversations SET last_customer_at = ? WHERE id = ? AND last_customer_at = ?');
                    foreach ($convs as $x) {
                        $u->execute([gmdate('Y-m-d H:i:s', $ts((string)$x[1]) - $shift), (int)$x[0], (string)$x[1]]);
                        if ($u->rowCount() !== 1) throw new RuntimeException('fu_age: (fuage:notmoved) a conversation\'s stamp was not moved: rolled back');
                    }
                    $u = $pdo->prepare('UPDATE followups SET last_customer_at = ? WHERE id = ? AND closed_at IS NULL AND last_customer_at = ?');
                    foreach ($fus as $x) {
                        $u->execute([gmdate('Y-m-d H:i:s', $ts((string)$x[1]) - $shift), (int)$x[0], (string)$x[1]]);
                        if ($u->rowCount() !== 1) throw new RuntimeException('fu_age: (fuage:notmoved) an open follow-up\'s copy was not moved: rolled back');
                    }
                    $pdo->commit();
                    $c1 = $fuCounts($maxAge);
                    $left = function (string $q) use (&$pdo, $edge): int { $st = $pdo->prepare($q); $st->execute([$edge]); return (int)$st->fetchColumn(); };
                    $nl = $left('SELECT COUNT(*) FROM wa_conversations WHERE last_customer_at IS NOT NULL AND last_customer_at >= ?')
                        + $left('SELECT COUNT(*) FROM followups f WHERE f.closed_at IS NULL AND f.last_customer_at >= ?' . $fk);
                    if ($c1['win'] !== 0 || $c1['openwin'] !== 0 || $c1['approvedlive'] !== 0 || $nl !== 0) {
                        throw new RuntimeException('fu_age: (fuage:notaged:' . $c1['win'] . ':' . $c1['openwin'] . ':' . $c1['approvedlive'] . ':' . $nl . ') something is inside the window after the change');
                    }
                    $afterBook($kt);
                } catch (Throwable $e) {
                    // round 4: a message with no code of its own (SQLITE_BUSY at beginTransaction or an UPDATE, a counting
                    // query's error) gets (fuage:failed), so the refusal is never one a case cannot match
                    $em = $e->getMessage();
                    throw new RuntimeException((rh109_coded($em) ? $em : 'fu_age: (fuage:failed) ' . $em) . ' — ' . $selfBack($keep, $tag, 'fu_age', 'fu_age_back', $dig));
                }
                $ids = array_map(function ($x): int { return (int)$x[0]; }, $convs);
                $fids = array_map(function ($x): int { return (int)$x[0]; }, $fus);
                // the record of what moved (round 3): every id, both lists, and the exact shift — old stamp = new + shift_s, so the
                // step's record can say which rows moved and by how much after settle109 has taken the kept book away
                $r += ['fixture' => 1, 'places' => '-', 'kept' => 'book', 'fuage' => 'aged',
                       'what' => "the conversations inside followup_scan's window or newer, and the copies their open enquiry follow-ups hold, aged out by one common shift (a fixture: no release writer moves a stamp back); the book kept first",
                       'aged' => count($ids), 'aged_fu' => count($fids), 'shift_s' => $shift, 'shift_h' => (int)ceil($shift / 3600),
                       'ids' => $ids === [] ? '-' : implode(',', array_slice($ids, 0, 40)), 'ids_sha' => $ids === [] ? '-' : rh109_s16(hash('sha256', implode(',', $ids))),
                       'ids_all' => $ids === [] ? '-' : implode(',', $ids),
                       'fuids' => $fids === [] ? '-' : implode(',', array_slice($fids, 0, 40)), 'fuids_sha' => $fids === [] ? '-' : rh109_s16(hash('sha256', implode(',', $fids))),
                       'fuids_all' => $fids === [] ? '-' : implode(',', $fids)]
                    + $before + ['win' => $c1['win'], 'openwin' => $c1['openwin'], 'approvedlive' => $c1['approvedlive'], 'dig' => $dig];
            }
        } elseif ($op === 'fu_back') {
            // a copy's book only, like fu_add (round 3): the marker first, then the keep's own data folder (keep:otherdata)
            if (!is_file($data . '/.rh109-copy') || is_link($data . '/.rh109-copy')) {
                throw new RuntimeException('fu_back: (fuback:notcopy) fu_back puts back a copy\'s book alone — this data folder holds no .rh109-copy; nothing put back');
            }
            $r += $bookBackOp($keep, $tag, ['fu_add'], "the copy's book put back (SQLite's backup), its digest as kept");
        } elseif ($op === 'kb_edit') {
            // ── a Knowledge Base row made hand-edited (F15): KB part 1's dry run reports it and leaves it ──
            $key = (string)$o['key'];
            if (!rh109_has($pdo, 'knowledge_items')) throw new RuntimeException('kb_edit: the book has no knowledge_items');
            $q = $pdo->prepare('SELECT updated_by FROM knowledge_items WHERE item_key = ?');
            $q->execute([$key]);
            $by = $q->fetchColumn();
            if ($by === false) throw new RuntimeException('kb_edit: no row of that key');
            if ((string)$by !== 'seed') throw new RuntimeException('kb_edit: that row is not as seeded');
            $dig = $bookKeep($keep, $tag, ['for' => 'kb_edit', 'key' => $key]);
            $u = $pdo->prepare('UPDATE knowledge_items SET updated_by = ? WHERE item_key = ? AND updated_by = ?');
            $u->execute([RH109_KBLABEL, $key, 'seed']);
            if ($u->rowCount() !== 1) throw new RuntimeException('kb_edit: not exactly one row changed');
            $afterBook($kt);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'book', 'what' => "one knowledge_items row's updated_by set to the rehearsal's label, its text unchanged (the book kept first)",
                   'key' => $key, 'dig' => $dig];
        } elseif ($op === 'kb_back') {
            $r += $bookBackOp($keep, $tag, ['kb_edit'], "the book put back (SQLite's backup), its digest as kept");
        }
        unset($st, $d1, $d2, $i, $u, $q, $sq, $chk, $lc, $uc, $pq);   // no statement of this op outlives it (bookBack closes the connection)
        $r['kept_files'] = rh109_keptfiles($keep, $tag);   // the files this tag holds in the keep now: kept109 is their sum over the live tags
        $out[] = $r;
        $n++;
    }
} catch (Throwable $e) {
    if ($pdo !== null && $pdo->inTransaction()) $pdo->rollBack();
    fwrite(STDERR, 'refused after ' . $n . ': ' . get_class($e) . ' ' . preg_replace('/[^a-z0-9_ :.()-]/', '', strtolower($e->getMessage())) . "\n");
    exit(3);
}
echo json_encode(end($out) + ['ops' => $n, 'at' => time(), 'uid' => $me, 'done' => $out], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE), "\n";
