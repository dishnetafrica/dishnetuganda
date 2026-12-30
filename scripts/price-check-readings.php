<?php
/**
 * price-check-readings.php — READ ONLY. Run by scripts/price-check-readings.sh inside the plugin's container, as the
 * book's owner:
 *   php -- <plugin root> <data dir> <since: YYYY-MM-DD>
 *
 * How often the assistant's price check has refused a reply (F-109-P1, root docs/07, the 5.18.109 entry, known limit 4):
 * N-PC1 … N-PC6. Everything is read from the book (plugin.sqlite3); uCRM is not asked anything. The facts below were read
 * from the installed release (5.18.109, 3dceff8) and checked by a review on 30 Dec.
 *  - N-PC1 the guard's own record of each verdict: a row of the store's ai_security_events table (one JSON event per
 *    row, written by SqliteStore::append, never pruned) whose event is "reply_blocked" (ReplyPrivacyGuard::auditEvent:
 *    "at" = gmdate('c'), categories, channel, provider, modality). The price check's categories are foreign:amount,
 *    total:mismatch, total:missing and placeholder; every other one is counted beside them, never as the price check's.
 *    A verdict is not always a reply sent: a send that fails makes the worker run the turn again (backing off 10, 30,
 *    300, 1800 s), and the guard judges it again; a send that may not have gone through, a refusal by the sending
 *    policy and an opt-out are not judged again and hand over under their own reason. The older auto-reply's verdicts
 *    (provider openai or claude) are counted apart from the AI worker's (provider ai_reply_worker).
 *  - N-PC2 the hand-overs: events wa.escalation whose payload reason begins "reply blocked by guard: " (through
 *    Handover). The worker hands over only after the reply went (AiReplyWorker, its post-send step), so each of the
 *    price check's hand-overs is one refused reply the customer was sent: the honest count. The plugin deletes a done
 *    event 30 days after it was processed (EventBus::prune(30), daily), so hand-overs are read only from 30 days ago,
 *    and the days before are NOT READ, never 0.
 *  - N-PC3 the holding reply sent, and the assistant's rows by kind: wa_messages out, agent_name "DishNet AI". The
 *    replies the guard judged are the main path's (metadata {"channel": …}, no media, not the website chat); the others —
 *    the website chat (which runs no guard), photo, document and flyer captions, the hand-over line, voice-note
 *    acknowledgements, fixed replies (Part E), YES replies and a quotation block sent with no text of the model's own
 *    (Part Q: where the row records own_len, own_len 0; where it does not, a body that begins with the block's
 *    "*Option 1: ", or is the colleague line alone or followed by a blank line) — are counted by kind and never in
 *    the rate.
 *  - N-PC4 the rate, over the span N-PC2 reads: between the price check's hand-overs (the refused replies sent) and
 *    the AI worker's price-check verdicts (retries judged again included), over the replies the guard judged, by window.
 *  - N-PC5 the fee's amount (read from the three tax texts, never printed) in the replies the guard judged. Where the
 *    row records the model's own length (own_len, Part QF's full layout), the model's text is exactly that part. Where
 *    it does not, the plugin's fee sentence cannot be told from the model repeating it: the prompt's PRICES fact is the
 *    same sentence, which the model may repeat (and the kit note is then held back), while code appends it after the
 *    guard under a kit price and in the quotation's tail. So a reply is counted as naming the amount in the model's
 *    own words only where the amount is outside every fee sentence; a reply where it is only inside one is counted
 *    apart, as not attributable.
 *  - N-PC6 Part K's floor: events "quoted_floor" (a figure replaced by the pointer to a quotation already sent).
 * Three windows: A before O-9 (the fee's amount in the three tax texts, 19 Dec 15:39 UTC), B from O-9 to 5.18.109's
 * copy (30 Dec 14:56:13 UTC), C from the copy. Days are Kampala days.
 *
 * The book is read from a COPY: SQLite's VACUUM INTO, on a read-only connection, into a folder of mode 700 in the
 * container's temporary folder, after a check that the folder has room for it; the copy is checked (integrity_check),
 * read immutable, read-only and query_only, and removed with its folder when PHP ends the reader (the wrapper's sweep
 * removes one a signal left). Never through SqliteStore, which writes on open. Like any reader of a WAL book, the
 * read-only connection may leave its -wal and -shm beside the book, which the plugin uses as its own.
 *
 * It prints counts, dates, the guard's own category names, channel ids (sales, support, sales-001, ...) and sha256
 * prefixes (in groups of four, so the wrapper's mask of 9 or more digits can never eat one). Never a message, an
 * amount, a phone number, a conversation's or a customer's id, or a name. A reading that read nothing is INCONCLUSIVE
 * or NOT READ, never 0; in the table by day a column not read shows "-".
 * Exit 0: every reading made. 3: a reading not made, or only in part, or INCONCLUSIVE, or a PHP notice came, or the
 * reader stopped. 2: bad arguments.
 */

if (PHP_SAPI !== 'cli') { exit(2); }
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$sinceArg = (string)($argv[3] ?? '');
const KAMPALA = 'Africa/Kampala';
$now = time();
$sinceTs = null;
if (preg_match('/^(20[0-9]{2})-([0-9]{2})-([0-9]{2})$/', $sinceArg, $sm) && checkdate((int)$sm[2], (int)$sm[3], (int)$sm[1])) {
    $sinceTs = (new DateTime($sinceArg . ' 00:00:00', new DateTimeZone(KAMPALA)))->getTimestamp();
}
if ($root === '' || $data === '' || $sinceTs === null || $sinceTs > $now || $sinceTs < $now - 91 * 86400
    || !is_file($root . '/lib/PluginConfig.php') || !is_file($root . '/lib/ReplyPrivacyGuard.php')) {
    fwrite(STDERR, "price-check-readings: give the plugin's root, its data directory and a date (YYYY-MM-DD, at most 90 days ago)\n");
    exit(2);
}

// ── the reader's own constants, checked against their recorded sha256 prefixes before anything is read ─────────────
/** ReplyPrivacyGuard::SAFE_FALLBACK, copied from 3dceff8 (lib/ReplyPrivacyGuard.php:50-52; the same at 3767406). */
const HOLDING = "I'm not able to complete that one automatically. I've passed it to our team and someone will get back to you shortly.";
const HOLDING_REC = [117, '54f8325339a6'];
/** The plugin's two fee sentences that carry the amount, without it (scripts/fee-wording-readings.php, 3dceff8). */
const FEE_BASE = [
    "O-9's sentence"  => "Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price.",
    "Part FW's sentence" => 'Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit price.',
];
const FEE_REC = ["O-9's sentence" => [142, 'bd5a8cbf75be'], "Part FW's sentence" => [113, 'f2c14af15851']];
/** Their forms with the amount: scripts/fee-wording-readings.php AMOUNT_RE (the same as fee-amount.php's and fw-wording.php's). */
const FEE_RE = [
    "O-9's sentence"  => "/^Kit prices include URA taxes\\. Every kit also carries the one-time Regulatory Fee of UGX ([1-9][0-9]{0,2}(?:,[0-9]{3}){0,3}), the kit's registration fee, charged on top of the kit price\\.$/",
    "Part FW's sentence" => '/^Kit prices are inclusive of all taxes\. Each kit also has a one-time Regulatory Fee of UGX ([1-9][0-9]{0,2}(?:,[0-9]{3}){0,3}), paid on top of the kit price\.$/',
];
/** The price check's categories (ReplyPrivacyGuard::check: :254 foreign:amount, :259 placeholder, :267 total:*). */
const PRICE_CATS = ['foreign:amount', 'total:mismatch', 'total:missing', 'placeholder'];
const ESC_PREFIX = 'reply blocked by guard: ';
const AI_AGENT = 'DishNet AI';
const AI_WORKER = 'ai_reply_worker';
const KEEP_DAYS = 30;     // EventBus::prune(30), from cron_maintenance.php
/** Part Q's block alone, as AiReplyWorker sends it when the model's own text is empty (ConnectionQuote::render, :245). */
const BLOCK_HEAD = '*Option 1: ';
const COLLEAGUE = 'A colleague will send you the full quotation shortly.';   // ConnectionQuote::COLLEAGUE_LINE, 3dceff8 :51
const COLLEAGUE_REC = [53, '8ba6a270f2ae'];
/** The windows' bounds, UTC: O-9 done on the server (root docs/07, 19 Dec); 5.18.109's copy (root docs/07, 30 Dec). */
const O9_AT = '2026-12-19T15:39:00Z';
const COPY_AT = '2026-12-30T14:56:13Z';
const WINDOWS = ['A' => 'before O-9 (19 Dec 15:39 UTC)', 'B' => 'O-9 to 5.18.109\'s copy (30 Dec 14:56:13 UTC)', 'C' => 'since 5.18.109\'s copy'];
const TAX_KEYS = ['ai_fact_kit_taxes', 'ai_fact_prices', 'connection_quote_tax_line'];

$missed = 0; $partial = 0; $inconclusive = 0; $notices = 0; $owner = [];
function line(string $s = ''): void { echo $s, "\n"; }
function head(string $s): void { line(); line('== ' . $s . ' =='); $GLOBALS['reading'] = preg_match('/^(N-PC[0-9])/', $s, $m) ? $m[1] : ''; }
function notRead(string $why): void { $GLOBALS['missed']++; line('  NOT READ — ' . $why); }
function partly(string $why): void { $GLOBALS['partial']++; line('  PARTIAL — ' . $why); }
function inconclusive(string $why): void { $GLOBALS['inconclusive']++; line('  INCONCLUSIVE — ' . $why); }
function forOwner(string $s): void { $GLOBALS['owner'][] = $s; }
set_error_handler(static function (int $no, string $s, string $f, int $l): bool {
    if (!(error_reporting() & $no)) return false;
    $GLOBALS['notices']++;
    line('  (a PHP notice or warning at line ' . $l . ' of ' . basename($f) . ' — its text is not printed)');
    return true;
});
set_exception_handler(static function (Throwable $e): void {
    line(); line('== the reader STOPPED: ' . get_class($e) . ' at line ' . $e->getLine() . ' of ' . basename($e->getFile()) . ' (its text is not printed); nothing was changed — send the log ==');
    exit(3);
});
function section(callable $f): void
{
    try { $f(); }
    catch (Throwable $e) {
        notRead(get_class($e) . ' at line ' . $e->getLine() . ' (its text is not printed)');
        if (($GLOBALS['reading'] ?? '') !== '') forOwner($GLOBALS['reading'] . ': STOPPED (' . get_class($e) . ', above)');
    }
}
function h4(string $hex): string { return trim(chunk_split(substr($hex, 0, 12), 4, ' ')); }
function counts(array $c): string { if ($c === []) return 'none'; ksort($c); return implode(' · ', array_map(fn($k, $n) => "$k: $n", array_keys($c), $c)); }
function bump(array &$c, $k, int $n = 1): void { $c[$k] = ($c[$k] ?? 0) + $n; }
function isList($v): bool { return is_array($v) && ($v === [] || array_keys($v) === range(0, count($v) - 1)); }
/** A name the guard or the registry gave, printed only in its own shape; anything else is "other". */
function safeCat($c): string { return is_string($c) && strlen($c) <= 40 && preg_match('/^[a-z_]+(:[a-z_]+)?$/', $c) ? $c : 'other'; }
function safeChannel($c): string { return is_string($c) && strlen($c) <= 20 && preg_match('/^[a-z]+(-[0-9]{1,4})?$/', $c) ? $c : (($c === '' || $c === null) ? '(none)' : 'other'); }
function safeWord($c, array $known): string { return is_string($c) && in_array($c, $known, true) ? $c : (($c === '' || $c === null) ? '(none)' : 'other'); }
/** A stored time as a UTC timestamp, or null: ISO 8601 with a zone (the guard's "at"), or "Y-m-d H:i:s" in UTC. */
function utcTs($v): ?int
{
    if (!is_string($v) || $v === '') return null;
    if (preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(\.[0-9]+)?(Z|[+-][0-9]{2}:?[0-9]{2})$/', $v)) {
        $d = DateTime::createFromFormat(DateTime::ATOM, preg_replace('/\.[0-9]+/', '', str_replace('Z', '+00:00', $v)));
        return $d ? $d->getTimestamp() : null;
    }
    if (preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$/', $v)) {
        $d = DateTime::createFromFormat('!Y-m-d H:i:s', $v, new DateTimeZone('UTC'));
        return $d ? $d->getTimestamp() : null;
    }
    return null;
}
/** A fee sentence with the amount put in, as scripts/fee-amount.php and scripts/fw-wording.php write it. */
function withAmount(string $label, int $price): string { return str_replace('Regulatory Fee,', 'Regulatory Fee of UGX ' . number_format($price) . ',', FEE_BASE[$label]); }
/** The amount a text carries as one of the two fee sentences (its pattern, then the round trip), or null. */
function amountOf(string $v): ?int
{
    foreach (FEE_RE as $l => $re) if (preg_match($re, $v, $m)) { $p = (int)str_replace(',', '', $m[1]); if ($v === withAmount($l, $p)) return $p; }
    return null;
}
/** Whether a text names the amount in one of its forms, never inside a bigger number. */
function names(string $text, array $forms): bool
{
    foreach ($forms as $f) if (preg_match('/(?<![0-9,])' . preg_quote($f, '/') . '(?![0-9]|,[0-9])/', $text)) return true;
    return false;
}
/** The kind of one of the assistant's rows: only "reply" is the main path's, which the guard judges. */
function kindOf(array $r, ?string $convChannel): string
{
    $m = json_decode((string)($r['metadata'] ?? ''), true);
    if (is_string($m)) $m = json_decode($m, true);   // the main path's metadata is a JSON text stored JSON-encoded again
    $ch = is_array($m) && isset($m['channel']) && is_string($m['channel']) ? $m['channel'] : $convChannel;
    if ($ch === 'web') return 'website chat';
    if ((string)($r['media_type'] ?? '') !== '') return 'caption';
    if (!is_array($m)) return 'unclassified';
    if (!empty($m['handover'])) return 'hand-over line';
    if (array_key_exists('voice_ack', $m) || ($m['source'] ?? null) === 'voice_ack') return 'voice-note acknowledgement';
    if (array_key_exists('source', $m)) return 'fixed reply';
    if (array_key_exists('cq_yes', $m)) return 'YES reply';
    if (!array_key_exists('channel', $m)) return 'unclassified';
    // where the row records the model's own length it decides alone: a model reply may begin with either text
    if (is_int($m['own_len'] ?? null)) return $m['own_len'] === 0 ? 'quotation block' : 'reply';
    $b = (string)($r['body'] ?? '');
    if (strpos($b, BLOCK_HEAD) === 0 || $b === COLLEAGUE || strpos($b, COLLEAGUE . "\n\n") === 0) return 'quotation block';
    return 'reply';
}

head('price-check-readings — the run');
$selfBad = [];
if (strlen(HOLDING) !== HOLDING_REC[0] || substr(hash('sha256', HOLDING), 0, 12) !== HOLDING_REC[1]) $selfBad[] = 'the holding reply';
if (strlen(COLLEAGUE) !== COLLEAGUE_REC[0] || substr(hash('sha256', COLLEAGUE), 0, 12) !== COLLEAGUE_REC[1]) $selfBad[] = 'the colleague line';
foreach (FEE_BASE as $l => $t) {
    if (strlen($t) !== FEE_REC[$l][0] || substr(hash('sha256', $t), 0, 12) !== FEE_REC[$l][1]) $selfBad[] = $l;
    $w = withAmount($l, 123456);
    if ($w === $t || amountOf($w) !== 123456 || amountOf($t) !== null || amountOf(str_replace('123,456', '0123,456', $w)) !== null) $selfBad[] = $l . ' (its pattern)';
}
if ($selfBad !== []) {
    line('  the reader\'s copy of ' . implode('; ', $selfBad) . ' does not match its recorded sha256: the reader stops, nothing was read');
    line('== done: the reader\'s own constants are wrong ==');
    exit(3);
}
$o9 = utcTs(O9_AT); $copyAt = utcTs(COPY_AT);
if ($o9 === null || $copyAt === null || $o9 >= $copyAt) { line('  the reader\'s window bounds do not read: the reader stops, nothing was read'); line('== done: the reader\'s own constants are wrong =='); exit(3); }
$win = fn(int $ts): string => $ts < $o9 ? 'A' : ($ts < $copyAt ? 'B' : 'C');
line('  the reader\'s holding reply, colleague line and two fee sentences match their recorded lengths and sha256 prefixes, the sentences\' patterns take their amounts, and its window bounds read');

require_once $root . '/lib/PluginConfig.php';
$config = PluginConfig::read($root, $data);
$unreadSettings = [];
foreach ([$root . '/data/config.json', $data . '/config.json', $data . '/kyc_config.json'] as $f) if (is_file($f) && !is_readable($f)) $unreadSettings[] = basename(dirname($f)) . '/' . basename($f);
if ($unreadSettings !== []) line('  NOTE: settings file(s) the book\'s owner cannot read: ' . implode(', ', $unreadSettings) . ' — the fee\'s amount below is read without them');
$tenantId = '?';
if (is_file($root . '/lib/TenantProfile.php')) {
    try { require_once $root . '/lib/TenantProfile.php'; $tenantId = TenantProfile::current($config, $data)->id(); } catch (Throwable $e) { $tenantId = 'unreadable'; }
}
line('  the tenant profile: ' . preg_replace('/[^a-z0-9_-]/', '?', (string)$tenantId) . ($tenantId === 'uganda' ? '' : ' — NOTE: these readings are for Uganda'));
// The installed holding reply, by the installed class's own constant: the reader counts by the installed text.
$holding = HOLDING;
try {
    require_once $root . '/lib/ReplyPrivacyGuard.php';
    $inst = defined('ReplyPrivacyGuard::SAFE_FALLBACK') ? (string)ReplyPrivacyGuard::SAFE_FALLBACK : null;
    if ($inst === null) line('  NOTE: the installed ReplyPrivacyGuard has no SAFE_FALLBACK: N-PC3 counts the reader\'s copy of 3dceff8\'s text');
    elseif ($inst !== HOLDING) { $holding = $inst; line('  NOTE: the installed holding reply differs from the reader\'s copy (installed ' . strlen($inst) . ' bytes, sha256 ' . h4(hash('sha256', $inst)) . '): N-PC3 counts the installed text'); }
    else line('  the installed holding reply is the reader\'s copy');
} catch (Throwable $e) { line('  NOTE: the installed ReplyPrivacyGuard could not be loaded (' . get_class($e) . '): N-PC3 counts the reader\'s copy of 3dceff8\'s text'); }
$tz = new DateTimeZone(KAMPALA);
$day = fn(int $ts): string => (new DateTime('@' . $ts))->setTimezone($tz)->format('Y-m-d');
$fmt = fn(int $ts): string => (new DateTime('@' . $ts))->setTimezone($tz)->format('Y-m-d H:i');
line('  now ' . $fmt($now) . ' Kampala · the period from ' . $sinceArg . ' 00:00 Kampala · the windows: A ' . WINDOWS['A'] . ', B ' . WINDOWS['B'] . ', C ' . WINDOWS['C']);
$bounds = ['A' => [PHP_INT_MIN, $o9], 'B' => [$o9, $copyAt], 'C' => [$copyAt, PHP_INT_MAX]];
$inPeriod = [];
foreach ($bounds as $w => [$lo, $hi]) $inPeriod[$w] = $hi > $sinceTs && $lo <= $now;
$outWin = array_keys(array_filter($inPeriod, fn($x) => !$x));
if ($outWin !== []) line('  window(s) outside the period: ' . implode(', ', $outWin) . ' — not read, and never counted as 0');
// The hand-overs are kept 30 days: N-PC2 reads from here, never earlier.
$escFrom = max($sinceTs, $now - KEEP_DAYS * 86400);

// The fee's amount, from the three tax texts, in memory only; and the texts the plugin appends after the guard.
$amount = null; $amountNote = ''; $byPattern = 0; $loose = []; $appended = [];
foreach (TAX_KEYS as $k) {
    $v = $config[$k] ?? null;
    if (!is_string($v) || trim($v) === '' || trim($v) === 'omit') continue;
    $v = trim($v);
    $appended[$v] = true;
    $a = amountOf($v);
    if ($a !== null) { $byPattern++; $loose[] = $a; continue; }
    if (preg_match_all('/UGX ([1-9][0-9]{0,2}(?:,[0-9]{3})+)/', $v, $mm)) foreach ($mm[1] as $x) $loose[] = (int)str_replace(',', '', $x);
}
$loose = array_values(array_unique($loose));
if (count($loose) === 1) {
    $amount = $loose[0];
    $amountNote = 'one amount, read from the three tax texts (never printed)' . ($byPattern > 0 ? ' — ' . $byPattern . ' of them one of the plugin\'s two fee sentences' : ' — none of them one of the plugin\'s two fee sentences');
    foreach (array_keys(FEE_BASE) as $l) $appended[withAmount($l, $amount)] = true;
} elseif ($loose === []) $amountNote = 'no amount in the three tax texts';
else $amountNote = count($loose) . ' different amounts in the three tax texts';
line('  the fee\'s amount: ' . $amountNote);
$appended = array_keys($appended);
usort($appended, fn($a, $b) => strlen($b) <=> strlen($a));   // the longest first, so no sentence is cut by a shorter one inside it

// ── the copy of the book ─────────────────────────────────────────────────────────────────────────────────────────
$book = $data . '/plugin.sqlite3';
$copyDir = null; $bk = null; $bookNote = '';
register_shutdown_function(static function () use (&$copyDir, &$bk): void {
    $bk = null;
    if ($copyDir !== null && is_dir($copyDir)) { foreach (glob($copyDir . '/*') ?: [] as $f) @unlink($f); @rmdir($copyDir); }
});
if (!is_file($book)) $bookNote = 'there is no book in the data directory';
else {
    try {
        $tmp = rtrim((string)(getenv('TMPDIR') ?: '/tmp'), '/');   // the wrapper sets it, and removes any copy left by an interrupted run
        $size = (int)@filesize($book); $free = (int)@disk_free_space($tmp);
        if ($free < $size * 3 + 67108864) $bookNote = 'the container\'s temporary folder has too little space for a copy of the book';
        else {
            $copyDir = $tmp . '/pc-readings-' . bin2hex(random_bytes(6));
            if (!@mkdir($copyDir, 0700)) { $copyDir = null; $bookNote = 'no folder could be made for the copy'; }
            else {
                $copy = $copyDir . '/book.sqlite3';
                $src = new PDO('sqlite:' . $book, null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::SQLITE_ATTR_OPEN_FLAGS => PDO::SQLITE_OPEN_READONLY, PDO::ATTR_TIMEOUT => 30]);
                $src->exec('VACUUM INTO ' . $src->quote($copy));
                $src = null;
                @chmod($copy, 0600);
                $bk = new PDO('sqlite:file:' . $copy . '?immutable=1', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::SQLITE_ATTR_OPEN_FLAGS => PDO::SQLITE_OPEN_READONLY]);
                $bk->exec('PRAGMA query_only = ON');
                if ($bk->query('PRAGMA integrity_check')->fetchAll(PDO::FETCH_COLUMN) !== ['ok']) { $bk = null; $bookNote = 'the copy of the book fails its integrity check'; }
            }
        }
    } catch (Throwable $e) { $bk = null; $bookNote = 'the book could not be copied (' . get_class($e) . ' at line ' . $e->getLine() . ', its text not printed)'; }
}
line('  the book\'s copy: ' . ($bk !== null ? 'made and read, integrity ok' : 'NOT MADE — ' . $bookNote));
$hasTable = function (string $t) use (&$bk): bool {
    if ($bk === null) return false;
    $q = $bk->prepare("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?"); $q->execute([$t]); return $q->fetchColumn() !== false;
};
$sinceSql = gmdate('Y-m-d H:i:s', $sinceTs);
$days = [];
for ($t = $sinceTs; $t <= $now; $t += 86400) $days[$day($t)] = true;
$days[$day($now)] = true;
$perDay = [];   // day => [col => n]
$col = function (string $d, string $c, int $n = 1) use (&$perDay): void { if (!isset($perDay[$d][$c])) $perDay[$d][$c] = 0; $perDay[$d][$c] += $n; };
$read = ['blocked' => false, 'esc' => false, 'replies' => false, 'fee' => false, 'floor' => false];
$pc = []; $esc = []; $rep = []; $floorWin = [];

// ── N-PC1 ────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-PC1 — the guard\'s refusals (the book\'s ai_security_events, event "reply_blocked")');
section(function () use (&$bk, $hasTable, $sinceTs, $escFrom, $win, $day, $col, &$pc, &$read, &$floorWin) {
    if ($bk === null) { notRead('the book was not read'); forOwner('N-PC1: NOT READ (the book)'); return; }
    if (!$hasTable('ai_security_events')) { inconclusive('the book has no ai_security_events table: no guard event was ever stored there, or they are stored elsewhere — never read as none'); forOwner('N-PC1: INCONCLUSIVE (no ai_security_events table)'); return; }
    $rows = 0; $bad = 0; $recs = 0; $kinds = []; $noTime = 0; $blocked = 0; $floor = 0;
    $byCat = []; $byProv = []; $byChan = []; $byMod = []; $pcByChan = []; $pcWin = []; $pcSpan = []; $pcOther = []; $allWin = []; $pcConv = []; $combo = [];
    foreach ($bk->query('SELECT data FROM ai_security_events ORDER BY id') as $r) {
        $rows++;
        $d = json_decode((string)$r['data'], true);
        if (!is_array($d)) { $bad++; continue; }
        foreach (isList($d) ? $d : [$d] as $e) {
            if (!is_array($e)) { $bad++; continue; }
            $recs++;
            $ev = safeWord($e['event'] ?? null, ['reply_blocked', 'quoted_floor']);
            bump($kinds, $ev);
            if ($ev !== 'reply_blocked' && $ev !== 'quoted_floor') continue;
            $ts = utcTs($e['at'] ?? null);
            if ($ts === null) { $noTime++; continue; }
            if ($ts < $sinceTs) continue;
            $w = $win($ts); $dd = $day($ts);
            if ($ev === 'quoted_floor') { $floor++; bump($floorWin, $w); $col($dd, 'floor'); continue; }
            $blocked++; bump($allWin, $w); $col($dd, 'blocked');
            $cats = array_values(array_unique(array_map('safeCat', array_filter((array)($e['categories'] ?? []), 'is_scalar'))));
            foreach ($cats as $c) bump($byCat, $c);
            $prov = safeWord($e['provider'] ?? null, [AI_WORKER, 'openai', 'claude']);
            bump($byProv, $prov);
            bump($byChan, safeChannel($e['channel'] ?? null));
            bump($byMod, safeWord($e['modality'] ?? null, ['text', 'voice']));
            $isPc = array_intersect($cats, PRICE_CATS) !== [];
            if ($cats === []) bump($combo, '(no category)');
            else bump($combo, $isPc ? (array_diff($cats, PRICE_CATS) === [] ? 'the price check only' : 'the price check and another') : 'another only');
            if (!$isPc) continue;
            if ($prov !== AI_WORKER) { bump($pcOther, $w); continue; }
            bump($pcWin, $w); $col($dd, 'pc'); bump($pcByChan, safeChannel($e['channel'] ?? null));
            if ($ts >= $escFrom) bump($pcSpan, $w);
            $cid = (int)($e['conversation_id'] ?? 0); if ($cid > 0) $pcConv[$cid] = true;
        }
    }
    line('  the table: ' . $rows . ' row(s), ' . $recs . ' record(s)' . ($bad > 0 ? ', ' . $bad . ' that do not decode' : '') . ' · by event: ' . counts($kinds));
    if ($noTime > 0) line('  records with no readable time (not counted below): ' . $noTime);
    line('  refusals in the period: ' . $blocked . ' · by window: ' . counts($allWin));
    line('    by category (a refusal may carry several): ' . counts($byCat));
    line('    by kind: ' . counts($combo));
    line('    by provider: ' . counts($byProv) . ' · by modality: ' . counts($byMod));
    line('    by channel: ' . counts($byChan));
    $n = array_sum($pcWin);
    line('  the price check\'s verdicts (foreign:amount, total:mismatch, total:missing or placeholder) by the AI worker — each try it judged, a send that failed judged again: ' . $n . ' · by window: ' . counts($pcWin) . ' · in ' . count($pcConv) . ' conversation(s)');
    line('    by channel: ' . counts($pcByChan));
    line('  the price check\'s refusals by the older auto-reply (provider openai or claude, never in the rate): ' . array_sum($pcOther) . ($pcOther !== [] ? ' · by window: ' . counts($pcOther) : ''));
    if ($rows === 0) { inconclusive('the table holds no row at all: nothing says the guard ever stored a refusal here'); forOwner('N-PC1: INCONCLUSIVE (an empty ai_security_events table)'); return; }
    line('  Part K\'s floor in the period (N-PC6, below): ' . $floor);
    $read['floor'] = true; $read['blocked'] = true;
    if ($noTime > 0 || $bad > 0) partly(($noTime + $bad) . ' record(s) could not be dated or decoded');
    $pc = ['win' => $pcWin, 'span' => $pcSpan];
    forOwner('N-PC1: the price check judged ' . $n . ' of the AI worker\'s tries a refusal in the period (' . counts($pcWin) . '), in ' . count($pcConv) . ' conversation(s); every refusal of the guard: ' . $blocked);
});

// ── N-PC2 ────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-PC2 — the hand-overs those refusals made (events wa.escalation, reason "reply blocked by guard: …")');
section(function () use (&$bk, $hasTable, $sinceTs, $escFrom, $fmt, $win, $day, $col, &$pc, &$esc, &$read, $bounds, $inPeriod) {
    if ($bk === null) { notRead('the book was not read'); forOwner('N-PC2: NOT READ (the book)'); return; }
    if (!$hasTable('events')) { notRead('the book has no events table'); forOwner('N-PC2: NOT READ (no events table)'); return; }
    line('  read from ' . $fmt($escFrom) . ' Kampala' . ($escFrom > $sinceTs ? ' — the plugin deletes a done event 30 days after it was processed, so the hand-overs before then are NOT READ, never 0' : ''));
    $all = 0; $guard = 0; $pcN = 0; $noTime = 0; $badPayload = 0; $byWin = []; $pcWin = []; $bySrc = []; $byCat = []; $other = [];
    $q = $bk->prepare("SELECT payload, created_at, created_by FROM events WHERE event_type = 'wa.escalation' AND created_at >= ? ORDER BY id");
    $q->execute([gmdate('Y-m-d H:i:s', $escFrom)]);
    foreach ($q as $r) {
        $ts = utcTs((string)$r['created_at']);
        if ($ts === null) { $noTime++; continue; }
        if ($ts < $escFrom) continue;
        $all++;
        $p = json_decode((string)$r['payload'], true);
        if (!is_array($p)) { $badPayload++; continue; }
        $why = (string)($p['reason'] ?? '');
        // a send that may have failed, been refused by the sending policy or met an opt-out: a verdict may sit behind it
        if (strpos($why, 'no reply after ') === 0 || strpos($why, 'the reply may not have reached the customer') === 0 || strpos($why, 'no reply sent: ') === 0) { bump($other, $win($ts)); continue; }
        if (strpos($why, ESC_PREFIX) !== 0) continue;
        $guard++; $w = $win($ts); bump($byWin, $w);
        bump($bySrc, safeWord($r['created_by'] ?? null, [AI_WORKER, 'media_worker', 'voice_ack', 'system']));
        $cats = array_values(array_unique(array_map('safeCat', array_map('trim', explode(',', substr($why, strlen(ESC_PREFIX)))))));
        foreach ($cats as $c) bump($byCat, $c);
        if (array_intersect($cats, PRICE_CATS) !== []) { $pcN++; bump($pcWin, $w); $col($day($ts), 'escpc'); }
    }
    if ($escFrom > $sinceTs) foreach ($bounds as $w => [$lo, $hi]) if ($inPeriod[$w] && $lo < $escFrom && $hi > $escFrom) line('  window ' . $w . ' is read only from ' . $fmt($escFrom) . ' Kampala');
    elseif ($inPeriod[$w] && $hi <= $escFrom) line('  window ' . $w . ': NOT READ here (all of it more than 30 days ago)');
    line('  hand-overs, every reason: ' . $all . ($noTime > 0 ? ' (and ' . $noTime . ' with no readable time, not counted)' : '') . ($badPayload > 0 ? ' · ' . $badPayload . ' whose payload does not decode' : ''));
    line('  of them "reply blocked by guard": ' . $guard . ' · by window: ' . counts($byWin) . ' · by who queued it: ' . counts($bySrc));
    line('    by category named in the reason: ' . counts($byCat));
    line('  of them naming one of the price check\'s categories: ' . $pcN . ' · by window: ' . counts($pcWin));
    line('  hand-overs for a send that failed every try, may not have gone through, was refused by the sending policy or met an opt-out (each under its own reason, never naming a category — a verdict may sit behind each): ' . array_sum($other) . ' · by window: ' . counts($other));
    if ($all === 0) { inconclusive('no hand-over of any reason in what was read: nothing shows this table is the one the hand-overs are written to'); forOwner('N-PC2: INCONCLUSIVE (no hand-over of any reason)'); return; }
    $read['esc'] = true;
    if ($noTime > 0 || $badPayload > 0) partly(($noTime + $badPayload) . ' hand-over(s) could not be dated or decoded');
    $esc = ['win' => $pcWin];
    $agree = '';
    if ($read['blocked']) {
        $v = array_sum($pc['span']);
        $diff = $v - $pcN;
        line('  against N-PC1 over the same span (the AI worker\'s price-check verdicts: ' . $v . '): ' . $pcN . ' hand-over(s) — '
            . ($diff === 0 ? 'one for each verdict' : ($diff > 0 ? $diff . ' verdict(s) with no price-check hand-over: a send that failed and was judged again, one that failed every try, may not have gone through, was refused by the sending policy or met an opt-out (those hand over under their own reason, counted above), or a hand-over not stored'
            : 'they DIFFER: ' . (-$diff) . ' hand-over(s) more than verdicts — a verdict not stored, a hand-over another path wrote, or a verdict and its hand-over either side of the span\'s start')));
        $agree = '; N-PC1\'s verdicts over the same span: ' . $v . ($diff < 0 ? ' — they DIFFER' : '');
    }
    forOwner('N-PC2: ' . $pcN . ' refused repl' . ($pcN === 1 ? 'y' : 'ies') . ' sent, each handed over, since ' . $fmt($escFrom) . ' Kampala (' . counts($pcWin) . ')' . $agree);
});

// ── N-PC3 (one pass over the assistant's rows, for N-PC3, N-PC4 and N-PC5) ─────────────────────────────────────────
head('N-PC3 — the holding reply sent, and the assistant\'s rows by kind (only "reply" is judged by the guard)');
section(function () use (&$bk, $hasTable, $sinceTs, $sinceSql, $escFrom, $win, $day, $col, &$rep, &$read, $holding, $amount, $appended) {
    if ($bk === null) { notRead('the book was not read'); forOwner('N-PC3: NOT READ (the book)'); return; }
    if (!$hasTable('wa_messages')) { notRead('the book has no wa_messages table'); forOwner('N-PC3: NOT READ (no wa_messages table)'); return; }
    $join = $hasTable('wa_conversations');
    $sql = 'SELECT m.body, m.sent_at, m.media_type, m.metadata' . ($join ? ', c.channel' : ', NULL AS channel') . ' FROM wa_messages m'
         . ($join ? ' LEFT JOIN wa_conversations c ON c.id = m.conversation_id' : '')
         . " WHERE m.direction = 'out' AND m.agent_name = ? AND m.sent_at >= ? ORDER BY m.id";
    $q = $bk->prepare($sql); $q->execute([AI_AGENT, $sinceSql]);
    $n = 0; $noTime = 0; $byKind = []; $replyWin = []; $replySpan = []; $hold = []; $holdKind = []; $holdChan = []; $named = []; $sent = []; $code = []; $own = []; $ownChan = [];
    $forms = $amount !== null ? [number_format($amount), (string)$amount] : [];
    foreach ($q as $r) {
        $ts = utcTs((string)$r['sent_at']);
        if ($ts === null) { $noTime++; continue; }
        if ($ts < $sinceTs) continue;
        $n++; $w = $win($ts); $dd = $day($ts);
        $kind = kindOf($r, is_string($r['channel'] ?? null) ? $r['channel'] : null);
        bump($byKind, $kind);
        $body = (string)$r['body'];
        if (trim($body) === $holding) { bump($hold, $w); bump($holdKind, $kind); $col($dd, 'hold'); bump($holdChan, safeChannel($r['channel'] ?? null)); }
        if ($kind !== 'reply') continue;
        bump($replyWin, $w); $col($dd, 'replies');
        if ($ts >= $escFrom) bump($replySpan, $w);
        if ($forms === [] || !names($body, $forms)) continue;
        bump($named, $w);
        $m = json_decode((string)($r['metadata'] ?? ''), true);
        if (is_string($m)) $m = json_decode($m, true);
        if (is_array($m) && is_int($m['own_len'] ?? null) && $m['own_len'] >= 0) {
            // the model's text is exactly its recorded length (Part QF's full layout): the rest was added by code
            $class = names(substr($body, 0, $m['own_len']), $forms) ? 'own' : 'code';
        } else {
            $stripped = $body;
            foreach ($appended as $s) $stripped = str_replace($s, '', $stripped);
            $class = names($stripped, $forms) ? 'own' : 'sentence';
        }
        if ($class === 'own') { bump($own, $w); $col($dd, 'own'); bump($ownChan, safeChannel($r['channel'] ?? null)); }
        elseif ($class === 'code') bump($code, $w);
        else bump($sent, $w);
    }
    line('  the assistant\'s rows in the period: ' . $n . ($noTime > 0 ? ' (and ' . $noTime . ' with no readable time, not counted)' : '') . ' · by kind: ' . counts($byKind));
    line('  of them replies the guard judged (the positive control, and the rate\'s denominator): ' . array_sum($replyWin) . ' · by window: ' . counts($replyWin));
    line('  the holding reply, every cause: ' . array_sum($hold) . ' · by window: ' . counts($hold) . ' · by kind: ' . counts($holdKind) . ' · by channel: ' . counts($holdChan));
    if (!$join) line('  NOTE: the book has no wa_conversations table: a row\'s channel is known only from its own record');
    if (array_sum($replyWin) === 0) { inconclusive('no reply the guard judged in the period: nothing shows this is where the assistant\'s replies are stored'); forOwner('N-PC3: INCONCLUSIVE (no reply the guard judged)'); return; }
    $read['replies'] = true; $read['fee'] = $amount !== null;
    if ($noTime > 0) partly($noTime . ' row(s) could not be dated');
    $rep = ['win' => $replyWin, 'span' => $replySpan, 'named' => $named, 'sent' => $sent, 'code' => $code, 'own' => $own, 'ownChan' => $ownChan];
    forOwner('N-PC3: the holding reply was sent ' . array_sum($hold) . ' time(s) in the period (' . counts($hold) . '), every cause; replies the guard judged: ' . array_sum($replyWin));
});

// ── N-PC4 ────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-PC4 — the rate over the replies the guard judged, by window, from ' . $fmt($escFrom) . ' Kampala: between the refused replies sent (hand-overs) and every verdict');
section(function () use (&$pc, &$esc, &$rep, &$read, $inPeriod, $bounds, $escFrom, $sinceTs, $fmt) {
    if (!$read['blocked'] || !$read['replies']) { notRead('needs N-PC1 and N-PC3, and ' . (!$read['blocked'] ? 'N-PC1' : 'N-PC3') . ' was not made'); forOwner('N-PC4: NOT READ (above)'); return; }
    if (!$read['esc']) line('  the hand-overs were not read (N-PC2): only the upper bound, every verdict, is given');
    $parts = [];
    foreach (WINDOWS as $w => $label) {
        if (!$inPeriod[$w]) { line('  ' . $w . ' ' . $label . ': outside the period'); continue; }
        if ($bounds[$w][1] <= $escFrom) { line('  ' . $w . ' ' . $label . ': more than 30 days ago — no rate (the hand-overs are gone)'); $parts[] = $w . ' not read'; continue; }
        $from = ($escFrom > $sinceTs && $bounds[$w][0] < $escFrom) ? ' (from ' . $fmt($escFrom) . ' Kampala)' : '';
        $r = (int)($rep['span'][$w] ?? 0); $v = (int)($pc['span'][$w] ?? 0); $h = $read['esc'] ? (int)($esc['win'][$w] ?? 0) : null;
        if ($r === 0) { line('  ' . $w . ' ' . $label . $from . ': no reply the guard judged in it — no rate (' . ($h === null ? '' : $h . ' refused repl(ies) sent, ') . $v . ' verdict(s))'); $parts[] = $w . ' no replies'; continue; }
        $hi = sprintf('%.1f', 100 * $v / $r);
        if ($h === null) {
            line('  ' . $w . ' ' . $label . $from . ': at most ' . $hi . ' % (' . $v . ' verdict(s), retries included) of ' . $r . ' repl' . ($r === 1 ? 'y' : 'ies') . ' judged');
            $parts[] = $w . ' at most ' . $hi . ' % of ' . $r;
            continue;
        }
        if ($h > $v) {
            line('  ' . $w . ' ' . $label . $from . ': ' . $h . ' refused repl(ies) sent (the hand-overs) and ' . $v . ' verdict(s) of ' . $r . ' repl' . ($r === 1 ? 'y' : 'ies') . ' judged — more hand-overs than verdicts here: a verdict and its hand-over fall either side of the window\'s edge, so no range is given');
            $parts[] = $w . ' no range (an edge)';
            continue;
        }
        $lo = sprintf('%.1f', 100 * $h / $r);
        line('  ' . $w . ' ' . $label . $from . ': between ' . $lo . ' % (' . $h . ' refused repl(ies) sent: the hand-overs) and ' . $hi . ' % (' . $v . ' verdict(s), retries included) of ' . $r . ' repl' . ($r === 1 ? 'y' : 'ies') . ' judged');
        $parts[] = $w . ' ' . $lo . '–' . $hi . ' % of ' . $r;
    }
    forOwner('N-PC4: ' . implode(' · ', $parts));
});

// ── N-PC5 ────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-PC5 — the fee\'s amount in the replies the guard judged: in the model\'s own words, and where it cannot be attributed');
section(function () use (&$rep, &$read, $amount, $amountNote) {
    if ($amount === null) { notRead('the fee\'s amount could not be read from the three tax texts (' . $amountNote . ')'); forOwner('N-PC5: NOT READ (the fee\'s amount)'); return; }
    if (!$read['replies']) { notRead('needs N-PC3\'s pass over the replies, which was not made'); forOwner('N-PC5: NOT READ (above)'); return; }
    $t = array_sum($rep['named']); $b = array_sum($rep['own']); $s = array_sum($rep['sent']); $c = array_sum($rep['code']);
    line('  replies naming the fee\'s amount: ' . $t . ' · by window: ' . counts($rep['named']));
    line('    in the model\'s own words (outside every fee sentence, or inside its recorded length; the price check saw these and let them through): ' . $b . ' · by window: ' . counts($rep['own']) . ' · by channel: ' . counts($rep['ownChan']));
    line('    only inside a fee sentence — the plugin\'s (the kit note or the quotation\'s tax line, added after the guard) or the model repeating its PRICES fact, which cannot be told apart: ' . $s . ' · by window: ' . counts($rep['sent']));
    line('    only in what code added after the model\'s recorded length: ' . $c . ' · by window: ' . counts($rep['code']));
    line('  (an amount written another way is missed, and one equal to another price is counted: a hint, not a proof)');
    forOwner('N-PC5: the fee\'s amount in the model\'s own words of ' . $b . ' sent repl' . ($b === 1 ? 'y' : 'ies') . ' (' . counts($rep['own']) . '); only inside a fee sentence (not attributable): ' . $s . '; only in what code added: ' . $c);
});

// ── N-PC6 ────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-PC6 — Part K\'s floor (events "quoted_floor": a figure replaced by the pointer to a quotation already sent)');
section(function () use (&$read, &$floorWin) {
    if (!$read['floor']) { notRead('read with N-PC1, which did not read the table'); forOwner('N-PC6: NOT READ (above)'); return; }
    line('  in the period: ' . array_sum($floorWin) . ' · by window: ' . counts($floorWin));
    forOwner('N-PC6: Part K replaced a figure ' . array_sum($floorWin) . ' time(s) (' . counts($floorWin) . ')');
});

// ── by day ───────────────────────────────────────────────────────────────────────────────────────────────────────
head('by Kampala day (replies judged · the holding reply · the guard\'s refusals · the price check\'s verdicts (AI worker) · its hand-overs · the fee in the model\'s own words · Part K\'s floor; "-" = not read)');
$cell = function (string $d, string $c, bool $ok) use (&$perDay): string { return $ok ? (string)($perDay[$d][$c] ?? 0) : '-'; };
foreach (array_keys($days) as $d) {
    $dayStart = (new DateTime($d . ' 00:00:00', $tz))->getTimestamp();
    line(sprintf('  %s  %5s  %4s  %4s  %4s  %4s  %4s  %4s', $d, $cell($d, 'replies', $read['replies']), $cell($d, 'hold', $read['replies']),
        $cell($d, 'blocked', $read['blocked']), $cell($d, 'pc', $read['blocked']), $cell($d, 'escpc', $read['esc'] && $dayStart >= $escFrom),
        $cell($d, 'own', $read['fee']), $cell($d, 'floor', $read['floor'])));
}

head('for the owner');
foreach ($owner as $o) line('  ' . $o);
line();
$fail = $missed + $partial + $inconclusive + $notices;
line($fail === 0 ? '== done: every reading made — send the log ==' : '== done: ' . $missed . ' not read, ' . $partial . ' partial, ' . $inconclusive . ' inconclusive, ' . $notices . ' PHP notice(s) — send the log ==');
exit($fail > 0 ? 3 : 0);
