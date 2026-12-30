<?php
// 5.18.108's rehearsal: its plants (design §B.7; map-cases.md "New writer rh108-seed.php"; M8 §2.8), each with its undo, over the
// live data folder — rh107-seed.php one release on. That helper cannot serve 5.18.108: it requires RH107_RANGE and refuses every
// key of Part QF (rh107-seed.php's rh107_bad and its range check; M8 §2.8). Written through the INSTALLED release's own classes
// where one exists — PluginConfig::saveOverrides for k and its store mirror s together (setk108: the generic writer NS-G1's
// NO-GO names, the only one for a state 5.18.108's set_config refuses), the store's own load() and save() for a key in the
// store row alone (store_keys108), ConversationService::ensureConversation and ::storeMessage for the assistant's reply rows
// (cq_add) — and by a fixture where none does, said so in the output ("fixture": 1): 092's ledger row, _schema_checks row and
// objects (ledger092), webhook_log.json's records in whLog's own shape (whLog is a function of webhook.php, which cannot be
// called alone), one _schema_checks row (sc_add), the reply rows' metadata and the one stamp that is not a time (cq_add), and
// every put-back. Read for each, at the pin ba8f787: lib/PluginConfig.php (saveOverrides; mirrorToStore merges the whole file
// into the row, and is silent when it fails), lib/SqliteStore.php (the flat row: kyc_config, id 0, data), lib/ConversationService.php
// (storeMessage takes sent_at and json_encodes metadata once), workers/AiReplyWorker.php (replyMeta: the cq record, an array
// encoded once; today's string, encoded twice; yesMeta decodes both), lib/VoiceAck.php (metaHas: both forms), webhook.php
// (whLog), migrations/092_wa_no_ai.sql (five objects, one _schema_checks row 5/5), and the script's own reader of the YES
// windows (I4's rbn, rb_pre108's count). Those four classes and whLog are byte-identical at 771a3c1 (git diff), so the code root
// may be either release's.
//
// NEVER A BOOT BY ACCIDENT. 5.18.108 adds no migration (QD5) and no case may see one applied by the way, yet ledger092 takes 092
// out of the ledger on purpose (2b, 2c, 2c'), and a boot from either code root — both carry 092, the same bytes — applies it
// again: SqliteStore::create() runs the root's MigrationRunner over the live book. So this helper makes its own store without the
// factory (the class's own constructor, reached by reflection: create() minus its boot), as rh107-seed did; and setk108, the one
// op whose class boots by itself (saveOverrides → mirrorToStore → SqliteStore::create), is refused unless every .sql of the code
// root's migrations/ is in the ledger, and 092 at its own md5 — so that boot applies nothing and logs no WARNING for 092, whose
// lines MG-CA1 counts (4c). Any other file whose md5 differs logs its WARNING as every boot of that root does (production's 071
// is such a file: R7 107-6d plants it as production's state); it is counted in the answer (boot_warnings), never refused.
//
// KEEP FIRST, PUT BACK BYTE FOR BYTE (design §B.7). Every op takes keep (an absolute folder of the caller's) and tag
// ([a-z0-9][a-z0-9-]{0,39}). A plant keeps what it is about to change under that tag, mode 0600, before it changes anything, and
// records what it left (<tag>.after). Its undo, given the same keep and tag, puts back what was kept — unconditionally, as
// rh107-seed's backs do — asserts it back byte for byte, takes the keep away, and says how it found what it put back: "as-planted"
// (as the plant left it), "already" (as kept: something put it back first — 8h's cq_back puts the whole book back, the store row
// with it, before setk108_undo runs) or "moved" (something else changed it since: put back all the same, and said). A plant that
// refuses after keeping leaves its keep for its undo; one inside a transaction is rolled back first.
//
//   php rh108-seed.php <code root> <data dir> <ops as JSON: [{"op":…}, …]>
// Environment: DN_VAULT_FILE (into the sandbox, never the live vault) and RH108_RANGE (exactly 2567001080). Run as the book's
// owner (uid 1000) under the rehearsal's clock (LD_PRELOAD, RH104_CLOCK_FILE): every stamp is the clock's. It refuses where the
// server could be (the rehearsal's own guard, 107-0's, here too).
//
// The ops (each takes exactly the fields shown, besides op, keep and tag):
//   store_keys108      {"keys":{key: value,…}}  a key put into the store row alone (place s) through the store's own load() and
//                                               save(), the row's text kept first; a key the row holds already is refused, and
//                                               kyc_config.json is asserted unchanged (3d)
//   store_keys108_undo {}                       the row's text put back byte for byte
//   setk108            {"keys":{key: value,…}}  k and its mirror s together through PluginConfig::saveOverrides, kyc_config.json
//                                               (bytes and mode) and the row's text kept first; every key asserted read as written
//                                               in k AND in s (3e, 3i, 6f, 8h's control)
//   setk108_undo       {}                       kyc_config.json (with its mode, or taken away) and the row's text put back byte for
//                                               byte
//   ledger092          {"what":"absent"|"noledger"|"someobjects"}
//                                               from a 092 applied whole (one ledger row, its _schema_checks row 5/5, its five
//                                               objects), the book kept first (SQLite's backup), in one transaction: absent — the
//                                               three triggers, the index and the table dropped, the _schema_checks row and the
//                                               ledger row deleted (2b: objects 0/5); noledger — the two rows deleted, the objects
//                                               kept (2c: 5/5); someobjects — the three triggers dropped and the two rows deleted,
//                                               the table and its index kept (2c': 2/5). Read back as the script's mg reading counts
//   ledger092_undo     {"what":…}               the book put back (SQLite's backup), its digest as kept
//   cq_add             {"rows":[{"phone","name","cq":0|1,"form":"plain"|"escaped","ago_s":n | "sent_at":"RH108 not a time"},…]}
//                                               up to twenty of the assistant's 'out' rows, each on its phone's sales conversation
//                                               (ensureConversation), through storeMessage, the book kept first: cq 1 carries the
//                                               quotation record as replyMeta writes it (v 1, yes, two options whose names are
//                                               RH108SECRET- texts), plain — an array, encoded once — or escaped — the old string
//                                               form, encoded twice; cq 0 carries none (plain: channel and own_len; escaped: today's
//                                               string, the channel alone). sent_at is the clock's time less ago_s (UTC, as
//                                               storeMessage stamps), or the one text that is not a time, written over the row's
//                                               own stamp once it is stored, so its conversation's counters stay on a time (8h).
//                                               Each row read back as metaHas, yesMeta and rbn read it
//   cq_back            {}                       the book put back (SQLite's backup), its digest as kept
//   whlog_add          {"records":[{"received_at","message"},…]}
//                                               webhook_log.json kept first (bytes and mode, or its absence), then each record put
//                                               in front in whLog's own shape — id the largest plus one, event rh108_plant, the
//                                               message, data [], received_at as given (zone-less, or naming its offset), ip '' —
//                                               and the list cut to its first 300, as whLog writes it (4b)
//   whlog_back         {}                       webhook_log.json put back byte for byte with its mode, or taken away
//   sc_add             {}                       _schema_checks kept first (every row with its rowid), then one row inserted —
//                                               rh108_sc108touch, 1 of 1, checked at the clock's time (UTC): the .sc108touch hook's
//                                               plant at stamp_copy's touch (4f). Its name carries no RH108SECRET- mark on purpose:
//                                               LK-CA2 prints every _schema_checks name in the run, and 108-10's sweep finds the
//                                               mark in any run
//   sc_back            {}                       _schema_checks put back row for row, rowids included
//
// Keys: Part QF's two switches (quote_fees_enabled, connection_quote_full_enabled), its three YES settings
// (connection_quote_yes_hours, connection_quote_yes_reply, connection_quote_yes_reply_unsure — ba8f787 tools/set_config.php's
// FLAGS) and K, Q and W.1 (quoted_no_prices_enabled, connection_quote_enabled, ai_burst_merge_enabled); any other key is
// refused. A switch's or the hours' value is a number of at most four digits or a word of at most eight letters (store_keys108
// also takes '', an empty value held; setk108 never, since '' is saveOverrides' clear); a YES reply is an RH108SECRET- text.
// Every name, message and text carries RH108SECRET-, and a run of seven digits or more in any of them is a number of the
// rehearsal's own range in its canonical form (2567001080NN), as every phone is.
//
// Prints one line of JSON: the last op's fields at the top level (as sd108 reads them) — always op, fixture (1: a fixture, said
// so; 0: the release's own writer with a real value), places (where every key given now reads as written: k, s, k,s or none;
// "-" for an op that writes no key), kept (what this op kept: s, k,s, book, webhook_log.json or _schema_checks; "none" for an
// undo, which says put_back and since — since_k and since_s for setk108_undo) and what — then "ops", "at" (the clock's time),
// "uid" and "done" (every op's). Counts, ids, key names, UTC times and the first 16 hex of sha256s — never a name, a phone, a
// text or a value. Exit 2: refused before anything was opened; 3: refused after N ops.
declare(strict_types=1);
ini_set('display_errors', 'stderr');

const RH108_MARK = 'RH108SECRET-';
const RH108_RANGE = '2567001080';
const RH108_SW = ['quote_fees_enabled', 'connection_quote_full_enabled', 'quoted_no_prices_enabled', 'connection_quote_enabled', 'ai_burst_merge_enabled'];
const RH108_YES = ['connection_quote_yes_hours', 'connection_quote_yes_reply', 'connection_quote_yes_reply_unsure'];
const RH108_PROSE = ['connection_quote_yes_reply', 'connection_quote_yes_reply_unsure'];
const RH108_OPS = ['store_keys108', 'store_keys108_undo', 'setk108', 'setk108_undo', 'ledger092', 'ledger092_undo', 'cq_add', 'cq_back',
                   'whlog_add', 'whlog_back', 'sc_add', 'sc_back'];
const RH108_FIELDS = ['store_keys108' => ['keys'], 'setk108' => ['keys'], 'ledger092' => ['what'], 'ledger092_undo' => ['what'],
                      'cq_add' => ['rows'], 'whlog_add' => ['records']];
const RH108_F092 = '092_wa_no_ai.sql';
const RH108_O092 = ['wa_no_ai', 'idx_wna_active', 'wna_never_deleted', 'wna_identity_fixed', 'wna_lift_once'];
const RH108_T092 = ['wna_never_deleted', 'wna_identity_fixed', 'wna_lift_once'];
const RH108_BADTIME = 'RH108 not a time';
const RH108_SC = 'rh108_sc108touch';
const RH108_WHMAX = 300;

// ── the ops' shape: judged, never echoed ──
function rh108_dir($v): bool { return is_string($v) && $v !== '' && $v[0] === '/' && strpos($v . '/', '/../') === false && is_dir($v); }
function rh108_list($v): bool { return is_array($v) && $v !== [] && array_keys($v) === range(0, count($v) - 1); }
function rh108_object($v): bool { return is_array($v) && $v !== [] && array_keys($v) !== range(0, count($v) - 1); }
function rh108_tag(array $o): bool { return rh108_dir($o['keep'] ?? null) && is_string($o['tag'] ?? null) && preg_match('/^[a-z0-9][a-z0-9-]{0,39}$/', $o['tag']) === 1; }
function rh108_phone($v): bool { return is_string($v) && preg_match('/^\+?' . RH108_RANGE . '[0-9]{2}$/', $v) === 1; }

/** A text of the rehearsal's: the mark, valid UTF-8, no control character, at most MAX bytes, a run of seven digits or more only a number of the range. */
function rh108_text($v, int $max): bool
{
    if (!is_string($v) || strpos($v, RH108_MARK) === false || strlen($v) > $max || preg_match('/[\x00-\x1f\x7f]/', $v) === 1 || preg_match('//u', $v) !== 1) return false;
    if (preg_match_all('/[0-9]{7,}/', $v, $m)) {
        foreach ($m[0] as $d) if (preg_match('/^' . RH108_RANGE . '[0-9]{2}$/', $d) !== 1) return false;
    }
    return true;
}

/** A switch's or the YES window's value: a number of at most four digits, or a word of at most eight letters ('' where EMPTY). */
function rh108_token($v, bool $empty): bool
{
    if (is_int($v)) return $v > -10000 && $v < 10000;
    return is_string($v) && preg_match($empty ? '/^(?:[0-9]{1,4}|[A-Za-z]{1,8}|)$/' : '/^(?:[0-9]{1,4}|[A-Za-z]{1,8})$/', $v) === 1;
}

/** '' when the op is the rehearsal's own and well formed, else why not. */
function rh108_bad(array $o): string
{
    $op = (string)($o['op'] ?? '');
    if (!in_array($op, RH108_OPS, true)) return 'an op this helper does not know';
    $want = array_merge(['op', 'keep', 'tag'], RH108_FIELDS[$op] ?? []);
    $have = array_map('strval', array_keys($o));
    sort($want);
    sort($have);
    if ($have !== $want) return $op . ' takes exactly: ' . implode(', ', $want);
    if (!rh108_tag($o)) return 'a keep folder and a tag are needed';
    switch ($op) {
        case 'store_keys108':
        case 'setk108':
            if (!rh108_object($o['keys'])) return $op . ' needs keys, an object';
            foreach ($o['keys'] as $k => $v) {
                $k = (string)$k;
                if (!in_array($k, array_merge(RH108_SW, RH108_YES), true)) return "a key that is not one of Part QF's two switches, its three YES settings, or K, Q and W.1";
                if (in_array($k, RH108_PROSE, true)) {
                    if (!rh108_text($v, 300)) return 'a YES reply is an ' . RH108_MARK . ' text with no number outside the range';
                } elseif (!rh108_token($v, $op === 'store_keys108')) {
                    return 'a switch or the hours take a number of at most four digits or a word of at most eight letters' . ($op === 'setk108' ? ', never empty (saveOverrides clears on empty)' : '');
                }
            }
            return '';
        case 'ledger092':
        case 'ledger092_undo':
            return in_array($o['what'], ['absent', 'noledger', 'someobjects'], true) ? '' : 'what is absent, noledger or someobjects';
        case 'cq_add':
            if (!rh108_list($o['rows']) || count($o['rows']) > 20) return 'rows is a list of one to twenty';
            foreach ($o['rows'] as $r) {
                if (!rh108_object($r)) return 'a row is an object';
                if (array_diff(array_map('strval', array_keys($r)), ['phone', 'name', 'cq', 'form', 'ago_s', 'sent_at']) !== []) return 'a row takes phone, name, cq, form, and ago_s or sent_at';
                foreach (['phone', 'name', 'cq', 'form'] as $k) if (!array_key_exists($k, $r)) return 'a row needs ' . $k;
                if (!rh108_phone($r['phone'])) return "a phone outside the rehearsal's own range";
                if (!rh108_text($r['name'], 80)) return 'a name is an ' . RH108_MARK . ' text with no number outside the range';
                if ($r['cq'] !== 0 && $r['cq'] !== 1) return 'cq is 0 or 1';
                if (!in_array($r['form'], ['plain', 'escaped'], true)) return 'form is plain or escaped';
                if (array_key_exists('ago_s', $r) === array_key_exists('sent_at', $r)) return 'a row takes exactly one of ago_s and sent_at';
                if (array_key_exists('ago_s', $r) && !(is_int($r['ago_s']) && $r['ago_s'] >= 0 && $r['ago_s'] <= 2592000)) return 'ago_s is whole seconds, up to 30 days';
                if (array_key_exists('sent_at', $r) && $r['sent_at'] !== RH108_BADTIME) return 'sent_at is only ever the one text that is not a time';
            }
            return '';
        case 'whlog_add':
            if (!rh108_list($o['records']) || count($o['records']) > 20) return 'records is a list of one to twenty';
            foreach ($o['records'] as $r) {
                if (!rh108_object($r)) return 'a record is an object';
                $f = array_map('strval', array_keys($r));
                sort($f);
                if ($f !== ['message', 'received_at']) return 'a record takes received_at and message';
                if (!is_string($r['received_at']) || preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}(?:[+-][0-9]{2}:[0-9]{2})?$/', $r['received_at']) !== 1) {
                    return 'received_at is Y-m-d H:i:s, zone-less or naming its offset';
                }
                if (!rh108_text($r['message'], 200)) return 'a message is an ' . RH108_MARK . ' text with no number outside the range';
            }
            return '';
    }
    return '';   // the undos and sc_add take keep and tag alone
}

function rh108_euid(): int
{
    if (function_exists('posix_geteuid')) return (int)posix_geteuid();
    $t = @tempnam(sys_get_temp_dir(), 'rh108');
    if ($t === false) return -1;
    clearstatcache();
    $u = @fileowner($t);
    @unlink($t);
    return $u === false ? -1 : (int)$u;
}

function rh108_sha(string $f): string
{
    clearstatcache();
    if (is_file($f)) { $h = @hash_file('sha256', $f); return is_string($h) ? $h : 'unread'; }
    return file_exists($f) ? 'other' : 'absent';
}

function rh108_shaof(?string $c): string { return $c === null ? 'absent' : hash('sha256', $c); }
function rh108_s16(string $h): string { return strlen($h) === 64 ? substr($h, 0, 16) : $h; }

/** How an undo found what it put back: as kept (already), as its plant left it (as-planted), or neither (moved). */
function rh108_since(string $now, string $kept, string $after): string
{
    if ($now === $kept) return 'already';
    return ($after !== '' && $now === $after) ? 'as-planted' : 'moved';
}

/** A kept file of the caller's folder: made new (never over one that is there), mode 0600, written whole. */
function rh108_put0600(string $f, string $c): void
{
    $h = @fopen($f, 'x');
    if ($h === false) throw new RuntimeException('keep: that tag is kept already, or the keep folder cannot be written');
    @chmod($f, 0600);
    $ok = fwrite($h, $c) === strlen($c);
    fclose($h);
    if (!$ok) throw new RuntimeException('keep: a kept file was not written whole');
}

/** The kept meta under KEEP/TAG for KIND, or an exception: an undo needs exactly what its plant kept. */
function rh108_meta(string $keep, string $tag, string $kind): array
{
    $raw = @file_get_contents($keep . '/' . $tag . '.meta');
    $m = is_string($raw) ? json_decode($raw, true) : null;
    if (!is_array($m) || ($m['kind'] ?? '') !== $kind) throw new RuntimeException('back: nothing is kept under that tag for this kind');
    return $m;
}

/** What the plant recorded it left (sha256s or a digest), or nothing where it refused before it could say. */
function rh108_after(string $keep, string $tag): array
{
    $raw = @file_get_contents($keep . '/' . $tag . '.after');
    $a = is_string($raw) ? json_decode($raw, true) : null;
    return is_array($a) ? $a : [];
}

function rh108_unkeep(string $keep, string $tag): void
{
    foreach (['meta', 'after', 'orig', 'k', 's', 'db', 'db-journal', 'db-wal', 'db-shm'] as $x) @unlink($keep . '/' . $tag . '.' . $x);
}

/** PATH replaced by CONTENT through a file beside it and a rename, its mode MODE (the owner is this process's: uid 1000's). */
function rh108_replace(string $path, string $content, int $mode): void
{
    $tmp = dirname($path) . '/.rh108-' . getmypid() . '-' . bin2hex(random_bytes(4));
    if (@file_put_contents($tmp, $content) !== strlen($content)) { @unlink($tmp); throw new RuntimeException('write: not written whole'); }
    if (!@chmod($tmp, $mode) || !@rename($tmp, $path)) { @unlink($tmp); throw new RuntimeException('write: not put in place'); }
    clearstatcache();
}

/** The store, made by the class's own constructor — create() minus its boot (no migration runs, nothing is imported). */
function rh108_store(string $data): SqliteStore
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

/** The book's logical digest: every schema object's SQL text, then every table's rows in rowid order — 16 hex (rh107-seed's). */
function rh108_bookdig(PDO $p): string
{
    $h = hash_init('sha256');
    $objs = $p->query("SELECT type, name, tbl_name, sql FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name")->fetchAll(PDO::FETCH_NUM);
    foreach ($objs as $o) hash_update($h, json_encode($o) . "\n");
    foreach ($objs as $o) {
        if ($o[0] !== 'table') continue;
        $st = $p->query('SELECT * FROM "' . str_replace('"', '""', (string)$o[1]) . '"');
        while (($r = $st->fetch(PDO::FETCH_NUM)) !== false) hash_update($h, json_encode($r, JSON_PARTIAL_OUTPUT_ON_ERROR) . "\n");
    }
    return substr(hash_final($h), 0, 16);
}

function rh108_has(PDO $p, string $t): bool
{
    $s = $p->prepare("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?");
    $s->execute([$t]);
    return $s->fetchColumn() !== false;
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
if ((string)getenv('RH108_RANGE') !== RH108_RANGE) $no("RH108_RANGE must be the rehearsal's own ten digits, exactly " . RH108_RANGE);
$libs = ['StoreInterface', 'JsonStore', 'SqliteStore', 'PluginConfig', 'ConversationService', 'MigrationRunner'];
if (!rh108_dir($root)) $no('the code root is not an absolute folder');
foreach ($libs as $l) if (!is_file($root . '/lib/' . $l . '.php')) $no('the code root holds no lib/' . $l . '.php');
if (!rh108_dir($data) || !is_file($data . '/plugin.sqlite3') || is_link($data . '/plugin.sqlite3')) $no('no store in the data folder');
$list = json_decode((string)$ops, true);
if (!rh108_list($list)) $no('no ops given');
foreach ($list as $o) {
    if (!is_array($o)) $no('an op is not an object');
    $w = rh108_bad($o);
    if ($w !== '') $no($w);
}
$me = rh108_euid();
clearstatcache();
$owner = @fileowner($data . '/plugin.sqlite3');
if ($me < 0 || $owner === false || (int)$owner !== $me) $no("this helper runs as the book's owner only");
date_default_timezone_set('UTC');
if (is_file($root . '/lib/bootstrap_data.php')) require_once $root . '/lib/bootstrap_data.php';
foreach ($libs as $l) require_once $root . '/lib/' . $l . '.php';
$GLOBALS['dataDir'] = $data;
$s = rh108_store($data);
$pdo = $s->getPdo();
$kf = $data . '/kyc_config.json';
$wf = $data . '/webhook_log.json';

// ── NEVER A BOOT BY ACCIDENT: before setk108 boots (saveOverrides → mirrorToStore → SqliteStore::create), the boot applies nothing ──
$bootSafe = function () use (&$pdo, $root): int {
    $files = glob($root . '/migrations/*.sql') ?: [];
    if ($files === []) throw new RuntimeException("setk108: the code root carries no migrations — not the plugin's code");
    if (!rh108_has($pdo, '_migrations')) throw new RuntimeException('setk108: the book has no migration ledger — a boot would apply every migration');
    $led = [];
    foreach ($pdo->query('SELECT filename, checksum FROM _migrations')->fetchAll(PDO::FETCH_NUM) as $x) $led[(string)$x[0]] = (string)$x[1];
    $warn = 0;
    foreach ($files as $f) {
        $b = basename($f);
        $sql = @file_get_contents($f);
        if (!isset($led[$b])) throw new RuntimeException('setk108: a boot from this code root would apply ' . $b . ', which the ledger lacks');
        if (!is_string($sql)) throw new RuntimeException("setk108: the code root's " . $b . ' cannot be read');
        if ($led[$b] === md5($sql)) continue;
        if ($b === RH108_F092) throw new RuntimeException('setk108: a boot from this code root would log a checksum warning for 092, whose lines MG-CA1 counts');
        $warn++;
    }
    return $warn;
};
// ── a file of the data folder (kyc_config.json, webhook_log.json): [content or null where absent, mode] — the owner's only ──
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
    rh108_replace($path, $c, $mode);
};
// ── the store row s: kyc_config's flat row (id 0), its text as stored ──
$sRaw = function () use (&$pdo): ?string {
    if (!rh108_has($pdo, 'kyc_config')) throw new RuntimeException('the book has no kyc_config table — no store row');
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
// 092 as the script's mg reading counts it: ledger rows, its _schema_checks row (found/expected), its objects, triggers, table
$m092 = function () use (&$pdo): array {
    $n = rh108_has($pdo, '_migrations') ? (int)$pdo->query("SELECT COUNT(*) FROM _migrations WHERE filename = '" . RH108_F092 . "'")->fetchColumn() : -1;
    $sc = rh108_has($pdo, '_schema_checks') ? $pdo->query("SELECT expected, found FROM _schema_checks WHERE migration = '" . RH108_F092 . "'")->fetch(PDO::FETCH_NUM) : false;
    $objs = (int)$pdo->query("SELECT COUNT(*) FROM sqlite_master WHERE name IN ('" . implode("','", RH108_O092) . "')")->fetchColumn();
    $trg = (int)$pdo->query("SELECT COUNT(*) FROM sqlite_master WHERE type = 'trigger' AND name IN ('" . implode("','", RH108_T092) . "')")->fetchColumn();
    return ['mig092' => $n, 'sc' => is_array($sc) ? (int)$sc[1] . '/' . (int)$sc[0] : 'missing', 'objects' => $objs, 'triggers' => $trg, 'table' => rh108_has($pdo, 'wa_no_ai') ? 1 : 0];
};
$scRows = function () use (&$pdo): array {
    if (!rh108_has($pdo, '_schema_checks')) throw new RuntimeException('the book has no _schema_checks table');
    return $pdo->query('SELECT rowid, migration, expected, found, checked_at FROM _schema_checks ORDER BY rowid')->fetchAll(PDO::FETCH_NUM);
};
// ── the book whole: kept through SQLite's backup (its digest read on the kept copy), put back the same way ──
$bookKeep = function (string $keep, string $tag, array $meta) use ($data): string {
    $kdb = $keep . '/' . $tag . '.db';
    if (file_exists($kdb) || file_exists($keep . '/' . $tag . '.meta')) throw new RuntimeException('keep: that tag is kept already');
    $dst = new SQLite3($kdb);
    $src = new SQLite3($data . '/plugin.sqlite3', SQLITE3_OPEN_READONLY);
    $src->busyTimeout(5000);
    $ok = $src->backup($dst);
    $src->close();
    $dst->close();
    @chmod($kdb, 0600);
    if (!$ok) { @unlink($kdb); throw new RuntimeException('keep: the backup did not complete'); }
    $kp = new PDO('sqlite:' . $kdb, null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::SQLITE_ATTR_OPEN_FLAGS => PDO::SQLITE_OPEN_READONLY]);
    $dig = rh108_bookdig($kp);
    $kp = null;
    rh108_put0600($keep . '/' . $tag . '.meta', (string)json_encode($meta + ['kind' => 'book', 'dig' => $dig]));
    return $dig;
};
$bookBack = function (string $keep, string $tag, string $for) use (&$pdo, &$s, $data): array {
    $m = rh108_meta($keep, $tag, 'book');
    if (($m['for'] ?? '') !== $for) throw new RuntimeException('back: that tag keeps the book for another plant');
    $kdb = $keep . '/' . $tag . '.db';
    if (!is_file($kdb)) throw new RuntimeException('back: no kept book under that tag');
    $since = rh108_since(rh108_bookdig($pdo), (string)$m['dig'], (string)(rh108_after($keep, $tag)['dig'] ?? ''));
    $pdo = null;   // this helper's own connection closed before the book is replaced
    $s = null;
    $src = new SQLite3($kdb, SQLITE3_OPEN_READONLY);
    $dst = new SQLite3($data . '/plugin.sqlite3');
    $dst->busyTimeout(5000);
    $ok = $src->backup($dst);
    $src->close();
    $dst->close();
    $s = rh108_store($data);
    $pdo = $s->getPdo();
    if (!$ok) throw new RuntimeException('back: the backup did not complete');
    $dig = rh108_bookdig($pdo);
    if ($dig !== (string)$m['dig']) throw new RuntimeException('back: the book is not what was kept');
    rh108_unkeep($keep, $tag);
    return [$dig, $since];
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
        if ($op === 'store_keys108') {
            // ── a key in the store row alone (place s, 3d), through the store's own load() and save(); the row's text kept first ──
            $k0 = rh108_sha($kf);
            $raw0 = $sRaw();
            $keys = array_map('strval', array_keys($o['keys']));
            $row = $s->load('kyc_config.json');
            foreach ($keys as $k) if (array_key_exists($k, $row)) throw new RuntimeException('store_keys108: the store row holds that key already');
            rh108_put0600($kt . '.meta', (string)json_encode(['kind' => 'storekeys', 'had' => $raw0 !== null, 'sha256' => rh108_shaof($raw0), 'keys' => $keys]));
            if ($raw0 !== null) rh108_put0600($kt . '.s', $raw0);
            $next = $row;
            foreach ($keys as $k) $next[$k] = $o['keys'][$k];
            $s->save('kyc_config.json', $next);
            $back = $s->load('kyc_config.json');
            foreach ($row as $k => $v) if (!array_key_exists($k, $back) || $back[$k] !== $v) throw new RuntimeException('store_keys108: another key of the store row moved');
            foreach ($keys as $k) if (!array_key_exists($k, $back) || $back[$k] !== $o['keys'][$k]) throw new RuntimeException('store_keys108: not read back');
            if (count($back) !== count($row) + count($keys)) throw new RuntimeException('store_keys108: the row holds a key it was not given');
            if (rh108_sha($kf) !== $k0) throw new RuntimeException('store_keys108: kyc_config.json changed');
            rh108_put0600($kt . '.after', (string)json_encode(['s' => rh108_shaof($sRaw())]));
            $r += ['fixture' => 1, 'places' => $common($o['keys']), 'kept' => 's',
                   'what' => "a key in the store row alone, through the store's own save(): the row's text kept first, kyc_config.json unchanged",
                   'keys' => implode(',', $keys), 'file' => 'unchanged', 'row_keys' => count($back)];
        } elseif ($op === 'store_keys108_undo') {
            $m = rh108_meta($keep, $tag, 'storekeys');
            $orig = !empty($m['had']) ? @file_get_contents($kt . '.s') : null;
            if ($orig === false || rh108_shaof($orig) !== (string)$m['sha256']) throw new RuntimeException('store_keys108_undo: the kept row is not what was kept');
            $k0 = rh108_sha($kf);
            $since = rh108_since(rh108_shaof($sRaw()), (string)$m['sha256'], (string)(rh108_after($keep, $tag)['s'] ?? ''));
            $sPut($orig);
            if (rh108_shaof($sRaw()) !== (string)$m['sha256']) throw new RuntimeException('store_keys108_undo: not put back byte for byte');
            if (rh108_sha($kf) !== $k0) throw new RuntimeException('store_keys108_undo: kyc_config.json changed');
            rh108_unkeep($keep, $tag);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => 's', 'since' => $since,
                   'what' => "the store row's text put back byte for byte", 'keys' => implode(',', array_map('strval', (array)($m['keys'] ?? [])))];
        } elseif ($op === 'setk108') {
            // ── k and its mirror s together, through the release's own PluginConfig::saveOverrides (the generic writer) ──
            $warn = $bootSafe();
            [$kc, $km] = $fRead($kf, 'kyc_config.json');
            $raw0 = $sRaw();
            $keys = array_map('strval', array_keys($o['keys']));
            rh108_put0600($kt . '.meta', (string)json_encode(['kind' => 'setk', 'k_had' => $kc !== null, 'k_sha256' => rh108_shaof($kc), 'k_mode' => $km,
                                                              's_had' => $raw0 !== null, 's_sha256' => rh108_shaof($raw0), 'keys' => $keys]));
            if ($kc !== null) rh108_put0600($kt . '.k', $kc);
            if ($raw0 !== null) rh108_put0600($kt . '.s', $raw0);
            [$ok] = PluginConfig::saveOverrides($data, $o['keys']);
            if (!$ok) throw new RuntimeException('setk108: saveOverrides refused');
            foreach ($o['keys'] as $k => $v) {
                if ($places((string)$k, $v) !== ['k', 's']) throw new RuntimeException('setk108: a key does not read as written in both kyc_config.json and the store row (mirrorToStore is silent)');
            }
            [$kc1] = $fRead($kf, 'kyc_config.json');
            rh108_put0600($kt . '.after', (string)json_encode(['k' => rh108_shaof($kc1), 's' => rh108_shaof($sRaw())]));
            $prose = array_intersect($keys, RH108_PROSE) !== [];
            $r += ['fixture' => $prose ? 1 : 0, 'places' => 'k,s', 'kept' => 'k,s',
                   'what' => 'k and its mirror s together through PluginConfig::saveOverrides, the generic writer: kyc_config.json and the row\'s text kept first'
                             . ($prose ? '; a YES reply is the rehearsal\'s own text' : ''),
                   'keys' => implode(',', $keys), 'boot_warnings' => $warn];
        } elseif ($op === 'setk108_undo') {
            $m = rh108_meta($keep, $tag, 'setk');
            $ko = !empty($m['k_had']) ? @file_get_contents($kt . '.k') : null;
            $so = !empty($m['s_had']) ? @file_get_contents($kt . '.s') : null;
            if ($ko === false || $so === false || rh108_shaof($ko) !== (string)$m['k_sha256'] || rh108_shaof($so) !== (string)$m['s_sha256']) {
                throw new RuntimeException('setk108_undo: what is kept is not what was kept');
            }
            $after = rh108_after($keep, $tag);
            [$kc] = $fRead($kf, 'kyc_config.json');
            $sinceK = rh108_since(rh108_shaof($kc), (string)$m['k_sha256'], (string)($after['k'] ?? ''));
            $sinceS = rh108_since(rh108_shaof($sRaw()), (string)$m['s_sha256'], (string)($after['s'] ?? ''));
            $fPut($kf, $ko, (int)$m['k_mode']);
            $sPut($so);
            [$kc2, $km2] = $fRead($kf, 'kyc_config.json');
            if (rh108_shaof($kc2) !== (string)$m['k_sha256'] || ($ko !== null && $km2 !== (int)$m['k_mode']) || rh108_shaof($sRaw()) !== (string)$m['s_sha256']) {
                throw new RuntimeException('setk108_undo: not put back byte for byte');
            }
            rh108_unkeep($keep, $tag);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => 'k,s', 'since_k' => $sinceK, 'since_s' => $sinceS,
                   'what' => "kyc_config.json (its bytes and mode, or its absence) and the store row's text put back byte for byte",
                   'keys' => implode(',', array_map('strval', (array)($m['keys'] ?? [])))];
        } elseif ($op === 'ledger092') {
            // ── 092 not whole, from whole (2b, 2c, 2c'): the book kept first, the change in one transaction, read back as mg counts ──
            $what = (string)$o['what'];
            if ($m092() !== ['mig092' => 1, 'sc' => '5/5', 'objects' => 5, 'triggers' => 3, 'table' => 1]) {
                throw new RuntimeException('ledger092: 092 is not applied whole here (one ledger row, its _schema_checks row 5/5, its five objects)');
            }
            $dig = $bookKeep($keep, $tag, ['for' => 'ledger092', 'plant' => $what]);
            $pdo->beginTransaction();
            if ($what !== 'noledger') foreach (RH108_T092 as $t) $pdo->exec('DROP TRIGGER ' . $t);
            if ($what === 'absent') { $pdo->exec('DROP INDEX idx_wna_active'); $pdo->exec('DROP TABLE wa_no_ai'); }
            $d1 = $pdo->prepare('DELETE FROM _schema_checks WHERE migration = ?');
            $d1->execute([RH108_F092]);
            $d2 = $pdo->prepare('DELETE FROM _migrations WHERE filename = ?');
            $d2->execute([RH108_F092]);
            if ($d1->rowCount() !== 1 || $d2->rowCount() !== 1) throw new RuntimeException('ledger092: not exactly one _schema_checks row and one ledger row for 092');
            $pdo->commit();
            $want = ['absent' => [0, 'missing', 0, 0, 0], 'noledger' => [0, 'missing', 5, 3, 1], 'someobjects' => [0, 'missing', 2, 0, 1]][$what];
            $st1 = $m092();
            if (array_values($st1) !== $want) throw new RuntimeException('ledger092: the book does not read as planted');
            rh108_put0600($kt . '.after', (string)json_encode(['dig' => rh108_bookdig($pdo)]));
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'book',
                   'what' => ['absent' => "092's five objects dropped, its _schema_checks row and ledger row deleted (the book kept first)",
                              'noledger' => "092's _schema_checks row and ledger row deleted, its five objects kept (the book kept first)",
                              'someobjects' => "092's three triggers dropped, its _schema_checks row and ledger row deleted, its table and index kept (the book kept first)"][$what],
                   'plant' => $what, 'mig092' => $st1['mig092'], 'sc' => $st1['sc'], 'objects' => $st1['objects'] . '/5', 'table' => $st1['table'], 'dig' => $dig];
        } elseif ($op === 'ledger092_undo') {
            if ((rh108_meta($keep, $tag, 'book')['plant'] ?? '') !== (string)$o['what']) throw new RuntimeException('ledger092_undo: that tag keeps the book for another plant');
            [$dig, $since] = $bookBack($keep, $tag, 'ledger092');
            $st1 = $m092();
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => 'book', 'since' => $since,
                   'what' => "the book put back (SQLite's backup), its digest as kept", 'plant' => (string)$o['what'],
                   'mig092' => $st1['mig092'], 'sc' => $st1['sc'], 'objects' => $st1['objects'] . '/5', 'table' => $st1['table'], 'dig' => $dig];
        } elseif ($op === 'cq_add') {
            // ── the assistant's reply rows (8h): through storeMessage, their metadata as replyMeta writes it; the book kept first ──
            foreach (['wa_conversations', 'wa_messages'] as $t) if (!rh108_has($pdo, $t)) throw new RuntimeException('cq_add: the book has no ' . $t);
            $dig = $bookKeep($keep, $tag, ['for' => 'cq_add']);
            $body = RH108_MARK . ' a reply of the assistant, planted by cq_add';
            $opts = [['n' => 1, 'option' => 'standard', 'kit' => RH108_MARK . ' kit one', 'plan' => RH108_MARK . ' plan one'],
                     ['n' => 2, 'option' => 'mini', 'kit' => RH108_MARK . ' kit two', 'plan' => RH108_MARK . ' plan two']];
            $conv = new ConversationService($data, $pdo);
            $ids = []; $cids = []; $nq = 0; $nesc = 0; $nbad = 0;
            $pdo->beginTransaction();
            foreach ($o['rows'] as $row) {
                $c = $conv->ensureConversation(ltrim((string)$row['phone'], '+'), 'sales', (string)$row['name'], 'webhook');
                $cid = (int)($c['id'] ?? 0);
                if ($cid <= 0) throw new RuntimeException('cq_add: no conversation');
                $mm = ['channel' => 'sales', 'own_len' => strlen($body)];
                if ($row['cq'] === 1) $mm['cq'] = ['v' => 1, 'yes' => true, 'opts' => $opts];
                // plain: an array, which storeMessage encodes once; escaped: a string already encoded, which it encodes again
                $meta = $row['form'] === 'plain' ? $mm : (string)json_encode($row['cq'] === 1 ? $mm : ['channel' => 'sales']);
                $bad = array_key_exists('sent_at', $row);
                $at = gmdate('Y-m-d H:i:s', time() - ($bad ? 0 : (int)$row['ago_s']));
                $id = $conv->storeMessage($cid, ['direction' => 'out', 'role' => 'assistant', 'body' => $body, 'agent_name' => 'DishNet AI',
                                                 'wa_message_id' => null, 'metadata' => $meta, 'sent_at' => $at]);
                if (!is_int($id) || $id <= 0) throw new RuntimeException('cq_add: storeMessage stored nothing');
                if ($bad) {
                    // the one stamp that is not a time, over the row's own: storeMessage put the conversation's counters on a time
                    $u = $pdo->prepare('UPDATE wa_messages SET sent_at = ? WHERE id = ?');
                    $u->execute([RH108_BADTIME, $id]);
                    if ($u->rowCount() !== 1) throw new RuntimeException('cq_add: the stamp was not rewritten');
                    $nbad++;
                }
                // read back as the worker's metaHas (both LIKE forms) and yesMeta (decoded once, or twice) read it, and rbn counts it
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
                    || (string)$got['sent_at'] !== ($bad ? RH108_BADTIME : $at) || !$form || !$cqOk) {
                    throw new RuntimeException('cq_add: a row does not read back as written');
                }
                $ids[] = $id;
                $cids[$cid] = 1;
                if ($row['cq'] === 1) $nq++;
                if ($row['form'] === 'escaped') $nesc++;
            }
            $pdo->commit();
            unset($conv, $c, $q, $u);   // nothing of this op holds the connection a later put-back closes
            rh108_put0600($kt . '.after', (string)json_encode(['dig' => rh108_bookdig($pdo)]));
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'book',
                   'what' => "the assistant's reply rows through ConversationService::storeMessage, their metadata as replyMeta writes it and the one stamp that is not a time rewritten after it (fixtures); the book kept first",
                   'rows' => count($ids), 'ids' => implode(',', $ids), 'convs' => count($cids), 'cq_rows' => $nq, 'escaped' => $nesc, 'unparsed' => $nbad, 'dig' => $dig];
        } elseif ($op === 'cq_back') {
            [$dig, $since] = $bookBack($keep, $tag, 'cq_add');
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => 'book', 'since' => $since,
                   'what' => "the book put back (SQLite's backup), its digest as kept", 'dig' => $dig];
        } elseif ($op === 'whlog_add') {
            // ── webhook_log.json's records in whLog's own shape (4b): the file kept first ──
            [$c0, $m0] = $fRead($wf, 'webhook_log.json');
            $log = [];
            if ($c0 !== null) {
                $d = json_decode($c0, true);
                if (!is_array($d)) throw new RuntimeException('whlog_add: webhook_log.json does not decode');
                $log = $d;
            }
            $mode = $c0 !== null ? $m0 : (0666 & ~umask());
            rh108_put0600($kt . '.meta', (string)json_encode(['kind' => 'whlog', 'path' => $wf, 'had' => $c0 !== null, 'sha256' => rh108_shaof($c0), 'mode' => $mode]));
            if ($c0 !== null) rh108_put0600($kt . '.orig', $c0);
            $new = [];
            foreach ($o['records'] as $rec) {
                $maxId = empty($log) ? 0 : max(array_map(function ($x): int { return is_array($x) ? (int)($x['id'] ?? 0) : 0; }, $log));
                array_unshift($log, ['id' => $maxId + 1, 'event' => 'rh108_plant', 'message' => (string)$rec['message'], 'data' => [],
                                     'received_at' => (string)$rec['received_at'], 'ip' => '']);
                $new[] = $maxId + 1;
            }
            $all = count($log);
            $log = array_slice($log, 0, RH108_WHMAX);
            $txt = json_encode($log, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
            if (!is_string($txt)) throw new RuntimeException('whlog_add: not encoded');
            rh108_replace($wf, $txt, $mode);
            if (rh108_sha($wf) !== hash('sha256', $txt)) throw new RuntimeException('whlog_add: not written whole');
            rh108_put0600($kt . '.after', (string)json_encode(['sha256' => hash('sha256', $txt)]));
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'webhook_log.json',
                   'what' => "records put in front of webhook_log.json in whLog's own shape, the list cut to its first " . RH108_WHMAX . ' (the file kept first)',
                   'records' => count($new), 'ids' => implode(',', $new), 'total' => count($log), 'cut' => $all - count($log), 'sha' => rh108_s16(hash('sha256', $txt))];
        } elseif ($op === 'whlog_back') {
            $m = rh108_meta($keep, $tag, 'whlog');
            if (($m['path'] ?? '') !== $wf) throw new RuntimeException('whlog_back: kept for another log');
            $orig = !empty($m['had']) ? @file_get_contents($kt . '.orig') : null;
            if ($orig === false || rh108_shaof($orig) !== (string)$m['sha256']) throw new RuntimeException('whlog_back: the kept log is not what was kept');
            [$c1] = $fRead($wf, 'webhook_log.json');
            $since = rh108_since(rh108_shaof($c1), (string)$m['sha256'], (string)(rh108_after($keep, $tag)['sha256'] ?? ''));
            $fPut($wf, $orig, (int)$m['mode']);
            [$c2, $m2] = $fRead($wf, 'webhook_log.json');
            if (rh108_shaof($c2) !== (string)$m['sha256'] || ($orig !== null && $m2 !== (int)$m['mode'])) throw new RuntimeException('whlog_back: not put back byte for byte with its mode');
            rh108_unkeep($keep, $tag);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => 'webhook_log.json', 'since' => $since,
                   'what' => $orig === null ? 'webhook_log.json taken away: there was none' : 'webhook_log.json put back byte for byte with its mode',
                   'sha' => rh108_s16((string)$m['sha256'])];
        } elseif ($op === 'sc_add') {
            // ── one _schema_checks row (4f, the .sc108touch hook): the table's rows kept first, with their rowids ──
            $rows0 = $scRows();
            foreach ($rows0 as $x) if ((string)$x[1] === RH108_SC) throw new RuntimeException('sc_add: the row is there already');
            $j0 = (string)json_encode($rows0);
            rh108_put0600($kt . '.meta', (string)json_encode(['kind' => 'sc', 'sha256' => hash('sha256', $j0), 'rows' => count($rows0)]));
            rh108_put0600($kt . '.orig', $j0);
            $i = $pdo->prepare('INSERT INTO _schema_checks (migration, expected, found, checked_at) VALUES (?, 1, 1, ?)');
            $i->execute([RH108_SC, gmdate('Y-m-d H:i:s')]);
            $rows1 = $scRows();
            if (count($rows1) !== count($rows0) + 1 || array_slice($rows1, 0, count($rows0)) !== $rows0) throw new RuntimeException('sc_add: not exactly one row added');
            rh108_put0600($kt . '.after', (string)json_encode(['sha256' => hash('sha256', (string)json_encode($rows1))]));
            $r += ['fixture' => 1, 'places' => '-', 'kept' => '_schema_checks',
                   'what' => 'one _schema_checks row inserted (the table\'s rows kept first, with their rowids)', 'rows' => count($rows1), 'row' => RH108_SC . ':1/1'];
        } elseif ($op === 'sc_back') {
            $m = rh108_meta($keep, $tag, 'sc');
            $j0 = @file_get_contents($kt . '.orig');
            $rows0 = is_string($j0) && hash('sha256', $j0) === (string)$m['sha256'] ? json_decode($j0, true) : null;
            if (!is_array($rows0)) throw new RuntimeException('sc_back: the kept rows are not what was kept');
            $since = rh108_since(hash('sha256', (string)json_encode($scRows())), (string)$m['sha256'], (string)(rh108_after($keep, $tag)['sha256'] ?? ''));
            $pdo->beginTransaction();
            $pdo->exec('DELETE FROM _schema_checks');
            $i = $pdo->prepare('INSERT INTO _schema_checks (rowid, migration, expected, found, checked_at) VALUES (?, ?, ?, ?, ?)');
            foreach ($rows0 as $x) $i->execute(array_values((array)$x));
            $pdo->commit();
            if (hash('sha256', (string)json_encode($scRows())) !== (string)$m['sha256']) throw new RuntimeException('sc_back: not put back row for row');
            rh108_unkeep($keep, $tag);
            $r += ['fixture' => 1, 'places' => '-', 'kept' => 'none', 'put_back' => '_schema_checks', 'since' => $since,
                   'what' => '_schema_checks put back row for row, rowids included', 'rows' => count($rows0)];
        }
        unset($st, $d1, $d2, $i);   // no statement of this op outlives it
        $out[] = $r;
        $n++;
    }
} catch (Throwable $e) {
    if ($pdo !== null && $pdo->inTransaction()) $pdo->rollBack();
    fwrite(STDERR, 'refused after ' . $n . ': ' . get_class($e) . ' ' . preg_replace('/[^a-z0-9_ :.()-]/', '', strtolower($e->getMessage())) . "\n");
    exit(3);
}
echo json_encode(end($out) + ['ops' => $n, 'at' => time(), 'uid' => $me, 'done' => $out], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE), "\n";
