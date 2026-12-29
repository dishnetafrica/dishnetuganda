<?php
/**
 * account-answer-readings.php — READ ONLY. Run by scripts/account-answer-readings.sh inside the plugin's container, as
 * the book's owner:  php -- <plugin root> <data dir> <owes> <credit> <mode>
 * <owes> and <credit> are uCRM client ids the owner picked (a client with a known unpaid invoice; a client in credit),
 * or 0 for none. They are never printed. <mode> is "all", or "f-ac1" for N-AC18 alone (then both ids are 0).
 *
 * Part AC's blocking readings, root docs/82-uganda-account-answer-design.md §AC.14: N-AC18 (F-AC1's check, §AC.16,
 * first), then N-AC1 to N-AC8 and N-AC15. With "f-ac1" N-AC18 alone is run: only uCRM's client list (and single
 * clients), the settings, the book and wa_sync_state.json (cron_wa_sync's record, which the Inbox's Sync Now and its
 * reset also write: a date and counts) are read.
 *  - uCRM: the installed plugin's own client (CrmApiClient), by GET alone, through GetOnlyCrm, which allows the paths
 *    and query words it names and refuses anything else. [] and {} decode alike: an empty answer is said to be one.
 *    N-AC5 sends one number's last nine digits to clients?phone= and ?search=, as the plugin's identity fallback does.
 *  - The book (plugin.sqlite3): opened read-only (SQLITE_OPEN_READONLY, PRAGMA query_only), never through SqliteStore,
 *    which writes on open. Of sl_suspension_state only client_id and state: never the saved Wi-Fi names or passwords.
 *  - The settings: PluginConfig::read, which writes nothing. webhook_log.json: event names and times only. N-AC18 also
 *    reads the book's store row (kyc_config id 0, what the older WhatsApp path reads: its switches, and its provider key
 *    as set or not set) with a SELECT, and the channel
 *    registry through the installed ChannelRegistry on the read-only book — never tools/channels.php, which opens the
 *    book read-write and prints display and instance names.
 * It prints counts, signs (+, 0, −), status codes, uCRM key names and types, set or not set, and the plugin's own line
 * ids (sales, support, account, sales-NNN; any other is "other"). Never a name, a phone number, an e-mail, an amount, a
 * label, a message, a uCRM id, an instance name, a token or key's value, or uCRM's error body. A reading that read
 * nothing is INCONCLUSIVE, never 0.
 * Exit 0: every reading made. 3: a reading NOT READ, PARTIAL or INCONCLUSIVE, a PHP notice, a refused request, or the
 * reader stopped. 2: bad arguments.
 */

if (PHP_SAPI !== 'cli') { exit(2); }
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$owesArg = (string)($argv[3] ?? '');
$creditArg = (string)($argv[4] ?? '');
$modeArg = (string)($argv[5] ?? '');
$idRe = '/^(0|[1-9][0-9]{0,8})$/';
if ($root === '' || $data === '' || !preg_match($idRe, $owesArg) || !preg_match($idRe, $creditArg) || ($owesArg !== '0' && $owesArg === $creditArg)
    || !in_array($modeArg, ['all', 'f-ac1'], true) || ($modeArg === 'f-ac1' && ($owesArg !== '0' || $creditArg !== '0'))
    || !is_file($root . '/lib/CrmApiClient.php') || !is_file($root . '/lib/PluginConfig.php') || !is_file($root . '/lib/CustomerIdentity.php')) {
    fwrite(STDERR, "account-answer-readings: give the plugin's root, its data directory, two different client ids (0 for none) and the mode (all, or f-ac1 with no client)\n");
    exit(2);
}
$owesId = (int)$owesArg;
$creditId = (int)$creditArg;
$fac1Only = $modeArg === 'f-ac1';   // --f-ac1: N-AC18 alone (root docs/82 §AC.14)
const LIVE = [1, 3];          // Part E's LIVE_STATUSES (R/lib/ExistingCustomer.php): "a live service" in every reading
const UNPAID_A = [1, 2];      // the 0-4 numbering's unpaid and partly paid: what the plugin's unpaid readers ask for
const UNPAID_B = [2, 3, 6];   // the 1-6 numbering's unpaid, partly paid and overdue (R/lib/CustomerAccountService.php)
const EPS = 0.005;
const MINUS = '−';
// N-AC8: matched on a product's name and an invoice line's label; neither is ever printed
const FEES = ['late' => '/\blate\b/i', 'penalty' => '/penalt/i', 'reactivate' => '/re-?activat/i', 'reconnect' => '/re-?connect/i', 'restore' => '/\brestor/i'];
// N-AC7: the uCRM events counted in the webhook log; any other is "other"
const EVENTS = ['invoice.near_due', 'invoice.overdue', 'payment.add', 'service.activate', 'service.end', 'service.postpone', 'service.suspend', 'service.suspend_cancel'];
// N-AC18: BalanceSign's threshold, carried here (3dceff8 R/lib/BalanceSign.php:31, EPSILON 0.01): the live 3767406 has no
// BalanceSign, and this reader runs on both. Not EPS above (0.005), which N-AC1 keeps.
const FAC1_EPS = 0.01;
// N-AC18: "since 5 Dec", the last reading of the accounts line (root docs/81:3896). UTC, the book's own clock
// (wa_messages.created_at and events.created_at are datetime('now')).
const FAC1_SINCE = '2026-12-05 00:00:00';
// N-AC18, round 2 (V6): a message must also have been SENT from 4 Dec on. created_at is when the row was stored, and a
// late or imported message is stored now with its own time in sent_at; a day early, because sent_at's clock is mixed
const FAC1_SENT = '2026-12-04 00:00:00';
const FAC1_UG = "balance = credit − outstanding (Uganda's way)";
const FAC1_OT = 'balance = outstanding − credit (the other way)';
$now = time();
$missed = 0; $partial = 0; $inconclusive = 0; $notices = 0; $owner = [];
$part = ['clients' => true, 'services' => true, 'invoices' => true, 'unpaid' => true];   // true until read whole
function line(string $s = ''): void { echo $s, "\n"; }
function head(string $s): void { line(); line('== ' . $s . ' =='); $GLOBALS['reading'] = preg_match('/^(N-AC[0-9]+)/', $s, $m) ? $m[1] : ''; }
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
/** One reading: an error is counted and printed (never its text), and the run goes on to the next. */
function section(callable $f): void
{
    try { $f(); }
    catch (Throwable $e) {
        notRead(get_class($e) . ' at line ' . $e->getLine() . ' (its text is not printed)');
        if (($GLOBALS['reading'] ?? '') !== '') forOwner($GLOBALS['reading'] . ': STOPPED (' . get_class($e) . ', above)');
    }
}
function counts(array $c): string { if ($c === []) return 'none'; ksort($c, SORT_NATURAL); return implode(' · ', array_map(fn($k, $n) => "$k: $n", array_keys($c), $c)); }
function bump(array &$c, $k, int $n = 1): void { $c[$k] = ($c[$k] ?? 0) + $n; }
function isList($v): bool { return is_array($v) && ($v === [] || array_keys($v) === range(0, count($v) - 1)); }
function num($v): ?float { if (is_int($v) || is_float($v)) return (float)$v; if (is_string($v) && is_numeric(trim($v))) return (float)trim($v); return null; }
/** A value's sign, never the value: +, 0 or −; null; or "not a number". */
function sgn($v): string { $n = num($v); if ($n === null) return $v === null ? 'null' : 'not a number'; return $n > EPS ? '+' : ($n < -EPS ? MINUS : '0'); }
function fieldSign(array $r, string $k): string { return array_key_exists($k, $r) ? sgn($r[$k]) : 'absent'; }
function idOf($r): int { return is_array($r) && is_numeric($r['id'] ?? null) ? (int)$r['id'] : 0; }
function codeOf($r): ?int { $v = is_array($r) ? ($r['status'] ?? null) : null; return is_int($v) || (is_string($v) && ctype_digit($v)) ? (int)$v : null; }
function ts($v): ?int { if (!is_string($v) || trim($v) === '') return null; $t = strtotime($v); return $t === false ? null : $t; }
function typeOf($v): string { if (is_bool($v)) return 'bool'; if (is_int($v)) return 'int'; if (is_float($v)) return 'float'; if (is_string($v)) return 'string'; if ($v === null) return 'null'; return isList($v) ? 'list' : 'object'; }
/** A key uCRM gave that the reader may print: its own shape only. */
function keyOk($k): bool { return is_string($k) && preg_match('/^[A-Za-z][A-Za-z0-9_]{0,39}$/', $k) === 1; }
/** A stored word the reader may print (a state, a link method): its own shape, or "other". */
function word(string $s): string { return preg_match('/^[a-z][a-z0-9_-]{0,23}$/', $s) === 1 ? $s : 'other'; }
/** A JSON file of the data directory: [decoded|null, why]. */
function readJsonFile(string $path): array
{
    if (!is_file($path)) return [null, 'no file'];
    if (!is_readable($path)) return [null, 'not readable by the book\'s owner'];
    $d = json_decode((string)@file_get_contents($path), true);
    return is_array($d) ? [$d, ''] : [null, 'not JSON'];
}
/** N-AC18: a balance's class by BalanceSign's threshold, never the value. */
function fac1Class($v): string { $n = num($v); if ($n === null) return 'absent or not a number'; return $n < -FAC1_EPS ? 'negative' : ($n > FAC1_EPS ? 'positive' : 'zero'); }
/** N-AC18: a setting as the plugin's readers test it (trim((string)…) !== ''), never its value: set, empty or not set. */
function fac1Set(array $c, string $k): string
{
    if (!array_key_exists($k, $c) || $c[$k] === null) return 'not set';
    if (is_array($c[$k])) return 'set (not text)';
    return trim((string)$c[$k]) === '' ? 'empty' : 'set';
}
function fac1On(array $c, string $k): bool { return strpos(fac1Set($c, $k), 'set') === 0; }
/** N-AC18: a switch as the older WhatsApp path tests it, with empty() (R/lib/WaMessageProcessor.php:123-128): its type and the verdict, never its value. */
function fac1Empty(array $c, string $k): string { return !array_key_exists($k, $c) ? 'absent → off' : typeOf($c[$k]) . ' → ' . (empty($c[$k]) ? 'off' : 'ON'); }
/** N-AC18: a line id as printed: the plugin's own words only (R/lib/ChannelRegistry.php:39-47, SalesNumbersAdmin's sales-NNN); any other is "other". */
function fac1Id(string $id): string { return preg_match('/^(sales|support|account|accounts|sales-[0-9]{3})$/', $id) === 1 ? $id : 'other'; }
/** N-AC18: a UTC day the book gave, or "no date". */
function fac1Day($d): string { return is_string($d) && preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/', $d) === 1 ? $d : 'no date'; }
/** N-AC18: a count a state file gave, or "not a count" (never an arbitrary value). */
function fac1Count($v): string { return is_int($v) && $v >= 0 && $v < 100000000 ? (string)$v : 'not a count'; }
/** N-AC18, round 3 (R3-3): a client's balance as the three fixed readers take it, accountBalance else balance (3dceff8
 * R/lib/DishNetTools.php:306, R/lib/UcrmCustomerDataGateway.php:45, R/lib/WaAutoReplyService.php:591); never printed. */
function fac1Bal(array $c) { return $c['accountBalance'] ?? $c['balance'] ?? null; }
/** N-AC18, round 3 (R3-4): the open PHP's error_log() makes at each write (append, create), not access(2): true if it opens. */
function fac1Opens(string $f): bool { $h = @fopen($f, 'ab'); if ($h === false) return false; fclose($h); return true; }
/**
 * N-AC18, round 3 (R3-4): routing() error_logs a line it cannot route, by its id, only while that id is not yet in
 * ChannelRegistry::$saidConflict (R/lib/ChannelRegistry.php:58-59, :164-167; there since the file came, b1865ea). Each
 * row's id marked there first, routing() logs nothing at all. False when this build has no such list to mark: then
 * routing() is not called.
 */
function fac1Quiet(array $ids): bool
{
    if (!property_exists('ChannelRegistry', 'saidConflict')) return false;
    $p = new ReflectionProperty('ChannelRegistry', 'saidConflict');
    if (!$p->isStatic()) return false;
    if (PHP_VERSION_ID < 80100) $p->setAccessible(true);   // from PHP 8.1 on every property is accessible to reflection
    $said = $p->getValue();
    if (!is_array($said)) return false;
    foreach ($ids as $id) $said[(string)$id] = true;
    $p->setValue(null, $said);
    return true;
}
/** The book, opened read-only: [PDO|null, why]. Never through SqliteStore, which writes on open. */
function openBook(string $data): array
{
    $book = $data . '/plugin.sqlite3';
    if (!is_file($book)) return [null, 'no book at the data directory'];
    try {
        $opts = [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_TIMEOUT => 30];
        if (defined('PDO::SQLITE_ATTR_OPEN_FLAGS') && defined('PDO::SQLITE_OPEN_READONLY')) $opts[PDO::SQLITE_ATTR_OPEN_FLAGS] = PDO::SQLITE_OPEN_READONLY;
        $pdo = new PDO('sqlite:' . $book, null, null, $opts);
        $pdo->exec('PRAGMA temp_store = MEMORY');
        $pdo->exec('PRAGMA query_only = 1');
        $pdo->exec('PRAGMA busy_timeout = 5000');
        return [$pdo, ''];
    } catch (Throwable $e) {
        return [null, 'the book could not be opened read-only (' . get_class($e) . ', its text not printed)'];
    }
}
/** Every phone a client record carries, with where it sits: CustomerIdentity::phonesOf's keys, and contacts[].phones[]. */
function phoneEntries(array $c): array
{
    $out = [];
    foreach (['phone', 'mobile', 'telephone'] as $k) { $v = is_scalar($c[$k] ?? null) ? trim((string)$c[$k]) : ''; if ($v !== '') $out[] = [$v, 'client ' . $k]; }
    foreach ((is_array($c['contacts'] ?? null) ? $c['contacts'] : []) as $ct) {
        if (!is_array($ct)) continue;
        foreach (['phone', 'mobile'] as $k) { $v = is_scalar($ct[$k] ?? null) ? trim((string)$ct[$k]) : ''; if ($v !== '') $out[] = [$v, 'contact ' . $k]; }
        foreach ((is_array($ct['phones'] ?? null) ? $ct['phones'] : []) as $p) {
            $v = is_array($p) && is_scalar($p['number'] ?? null) ? trim((string)$p['number']) : '';
            if ($v !== '') $out[] = [$v, 'contact phones[]'];
        }
    }
    return $out;
}
/** The contact uCRM's reminders send invoices to: the first with a phone, or a phones[0] (R/lib/InvoiceReminders.php:133-136). */
function billingContact(array $c): ?array
{
    foreach ((is_array($c['contacts'] ?? null) ? $c['contacts'] : []) as $ct) {
        if (!is_array($ct)) continue;
        if (!empty($ct['phone']) || !empty($ct['phones'][0]['number'])) return $ct;
    }
    return null;
}
/** The billing number: that contact's phone, else its phones[0] — the number the reminders use. */
function billingNumber(array $c): string
{
    $ct = billingContact($c);
    if ($ct === null) return '';
    return !empty($ct['phone']) ? (string)$ct['phone'] : (string)$ct['phones'][0]['number'];
}
/** The number the pause message goes to: the first contact's phone, never a phones[] (R/webhook.php, service.suspend). */
function pauseNumber(array $c): string
{
    foreach ((is_array($c['contacts'] ?? null) ? $c['contacts'] : []) as $ct) if (is_array($ct) && !empty($ct['phone'])) return (string)$ct['phone'];
    return '';
}
/** The number the search index takes (R/lib/ClientSearchIndex.php rowFor): the billing number, else the client's phone or mobile. */
function indexNumber(array $c): string
{
    $p = billingNumber($c);
    return $p !== '' ? $p : trim((string)($c['phone'] ?? $c['mobile'] ?? ''));
}
/** A client's invoices still to pay under a status set (null: any status): [count, sum, partly paid, unreadable]. */
function unpaidOf(array $invs, ?array $statuses): array
{
    $n = 0; $sum = 0.0; $partly = 0; $bad = 0;
    foreach ($invs as $iv) {
        $st = codeOf($iv);
        if ($statuses !== null && ($st === null || !in_array($st, $statuses, true))) continue;
        $a = num($iv['amountToPay'] ?? null);
        if ($a === null || $a < -EPS) { $bad++; continue; }
        if ($a <= EPS) continue;
        $n++; $sum += $a;
        $t = num($iv['total'] ?? null);
        if ($t !== null && $a < $t - EPS) $partly++;
    }
    return [$n, $sum, $partly, $bad];
}

require_once $root . '/lib/PluginConfig.php';
require_once $root . '/lib/CrmApiClient.php';
require_once $root . '/lib/CustomerIdentity.php';
$config = PluginConfig::read($root, $data);
// PluginConfig::read treats a file it cannot read as missing: a value would then read "absent" when it was never read.
$unreadSettings = [];
foreach ([$root . '/data/config.json', $data . '/config.json', $data . '/kyc_config.json'] as $f) if (is_file($f) && !is_readable($f)) $unreadSettings[] = basename(dirname($f)) . '/' . basename($f);
$have = [];
// N-AC18's two: the registry and the instance map (5.18.86 and later); --f-ac1 needs neither NotifyGate nor InvoiceReminders
foreach ($fac1Only ? ['TenantProfile', 'ChannelRegistry', 'EvolutionApiService'] : ['TenantProfile', 'NotifyGate', 'InvoiceReminders', 'ChannelRegistry', 'EvolutionApiService'] as $cl) {
    $have[$cl] = false;
    if (!is_file($root . '/lib/' . $cl . '.php')) continue;
    // a file each of N-AC18's two requires at its top: missing, that require_once would stop PHP, so the class is "missing"
    if (isset(['ChannelRegistry' => 1, 'EvolutionApiService' => 1][$cl]) && !is_file($root . '/lib/' . ($cl === 'ChannelRegistry' ? 'ChannelContext' : 'ContactOptOut') . '.php')) continue;
    try { require_once $root . '/lib/' . $cl . '.php'; $have[$cl] = class_exists($cl); } catch (Throwable $e) { $have[$cl] = false; }
}

/** The plugin's uCRM client, held to GET on the paths and query words this reader names; anything else is refused and counted. */
final class GetOnlyCrm
{
    private const Q = '(limit|offset|clientId)=[0-9]{1,10}|statuses\[\]=[0-9]|order=createdDate|direction=(ASC|DESC)|(phone|search)=[0-9]{9}';
    private const PATHS = '#^(clients|clients/[1-9][0-9]{0,9}|clients/services|invoices|payments|products|billing|suspend|options)(\?(' . self::Q . ')(&(' . self::Q . ')){0,5})?$#';
    public int $gets = 0;
    public int $refused = 0;
    public string $why = '';
    private $c;
    public function __construct($c) { $this->c = $c; }
    public function isConfigured(): bool { return $this->c->isConfigured(); }
    /** One GET: the decoded answer, or null with $why set (never uCRM's body, never the address). */
    public function get(string $path): ?array
    {
        $this->why = '';
        if (!preg_match(self::PATHS, $path)) { $this->refused++; $this->why = 'refused by this reader'; return null; }
        $this->gets++;
        $c = $this->c->withTimeouts(5, 30);   // a fresh clone: its last error can only be this request's
        $r = $c->get($path);
        if ($r === null) {
            $e = $c->getLastError();
            $this->why = isset($e['http_code']) ? 'HTTP ' . (int)$e['http_code'] : (isset($e['curl_error']) ? 'no connection' : 'no answer');
            return null;
        }
        if (array_key_exists('raw', $r) && count($r) === 1 && !is_array($r['raw'])) {
            $this->why = trim((string)$r['raw']) === '' ? 'an empty body' : 'an answer that is not JSON';
            return null;
        }
        return $r;
    }
    public function __call($m, $a) { $this->refused++; throw new LogicException('this reader only reads'); }
}
/** Every row of a uCRM list, page by page: [rows|null, note, partial]. rows is null only when page 1 could not be read. */
function pages(GetOnlyCrm $crm, string $path, int $size, int $maxPages): array
{
    $all = []; $seen = [];
    for ($i = 0; $i < $maxPages; $i++) {
        $sep = strpos($path, '?') === false ? '?' : '&';
        $rows = $crm->get($path . $sep . 'limit=' . $size . '&offset=' . ($i * $size));
        if ($rows === null) return [$i === 0 ? null : $all, 'uCRM gave no usable answer on page ' . ($i + 1) . ' (' . $crm->why . ')', true];
        if ($rows === []) return [$all, '', false];
        if (!isList($rows)) return [$i === 0 ? null : $all, 'uCRM answered a JSON object, not a list, on page ' . ($i + 1), true];
        $first = idOf($rows[0]);
        if ($first > 0 && isset($seen[$first])) return [$all, 'uCRM repeated a page: the offset is not honoured, so only the first ' . count($all) . ' rows were counted', true];
        $odd = 0;
        foreach ($rows as $r) { if (is_array($r)) { $all[] = $r; $id = idOf($r); if ($id > 0) $seen[$id] = true; } else $odd++; }
        if ($odd > 0) return [$all, $odd . ' element(s) on page ' . ($i + 1) . ' are not records', true];
        if (count($rows) < $size) return [$all, '', false];
    }
    return [$all, 'stopped after ' . $maxPages . ' pages', true];
}
/** A list's outcome, printed: true when it may be used (whole or in part), false when not read. */
function listRead(string $key, string $what, array $res): bool
{
    [$rows, $note, $p] = $res;
    $GLOBALS['part'][$key] = $rows === null || $p;
    if ($rows === null) { notRead($what . ': ' . $note); return false; }
    if ($p) partly($what . ': ' . $note);
    if ($rows === []) line('  ' . $what . ': an empty answer ([] and {} decode alike)');
    return true;
}

// ── the run ──
head('account-answer-readings — the run' . ($fac1Only ? ' (--f-ac1: N-AC18 alone)' : ''));
$missing = array_keys(array_filter($have, fn($x) => !$x));
line('  the installed plugin\'s classes this reader calls: ' . ($missing === [] ? 'all present' : 'MISSING ' . implode(', ', $missing)));
$tenantId = '?';
if ($have['TenantProfile']) { try { $tenantId = TenantProfile::current($config, $data)->id(); } catch (Throwable $e) { $tenantId = 'unreadable'; } }
line('  the tenant profile: ' . preg_replace('/[^a-z0-9_-]/', '?', (string)$tenantId) . ($fac1Only ? ' (N-AC18 is read on both servers)' : ($tenantId === 'uganda' ? '' : ' — NOTE: Part AC is for Uganda')));
if ($unreadSettings !== []) line('  NOTE: settings file(s) the book\'s owner cannot read: ' . implode(', ', $unreadSettings) . ' — ' . ($fac1Only ? 'N-AC18\'s switches' : 'N-AC7 and N-AC18\'s switches') . ' cannot be read');
if (!$fac1Only) {
line('  the owner\'s clients: --owes ' . ($owesId > 0 ? 'given' : 'not given') . ' · --credit ' . ($creditId > 0 ? 'given' : 'not given') . ' (their ids are never printed)');
line('  now ' . (new DateTime('@' . $now))->setTimezone(new DateTimeZone('Africa/Kampala'))->format('Y-m-d H:i') . ' Kampala · a live service is one at code '
    . implode(' or ', LIVE) . ' (Part E\'s rule) · windows: N-AC5 90 days of chats, N-AC8 90 days of invoices');
} else line('  now ' . gmdate('Y-m-d H:i', $now) . ' UTC');
line('  N-AC18 counts messages since ' . substr(FAC1_SINCE, 0, 10) . ' 00:00 UTC (the book\'s clock), sent from ' . substr(FAC1_SENT, 0, 10) . ' on, and classes a balance by BalanceSign\'s ' . FAC1_EPS);

$crm = new GetOnlyCrm(CrmApiClient::fromUcrm($root, $config));
$crmOk = $crm->isConfigured();
line('  uCRM: ' . ($crmOk ? 'configured' : 'NOT configured'));
$clients = null; $services = null; $invoices = null; $unpaidListed = null; $hidden = []; $probeFail = 0;
if ($crmOk) {
    $res = pages($crm, 'clients', 500, 40);            if (listRead('clients', 'uCRM clients', $res)) $clients = $res[0];
}
if ($crmOk && !$fac1Only) {   // --f-ac1 reads uCRM's client list alone (N-AC18's sign)
    $res = pages($crm, 'clients/services', 500, 40);   if (listRead('services', 'uCRM services', $res)) $services = $res[0];
    if ($services !== null) {
        // uCRM's full list may leave a code out by default: ask for each code 0-9 it did not show, and read those too
        $seen = []; $ids = [];
        foreach ($services as $s) { $k = codeOf($s); if ($k !== null) $seen[$k] = true; $ids[idOf($s)] = true; }
        for ($k = 0; $k <= 9; $k++) {
            if (isset($seen[$k])) continue;
            $one = $crm->get('clients/services?statuses[]=' . $k . '&limit=1');
            if ($one === null) { $probeFail++; continue; }
            if (!isList($one) || $one === [] || codeOf($one[0]) !== $k) continue;
            [$rows] = pages($crm, 'clients/services?statuses[]=' . $k, 500, 10);
            $n = 0;
            foreach ($rows ?? [] as $s) if (codeOf($s) === $k && !isset($ids[idOf($s)])) { $services[] = $s; $ids[idOf($s)] = true; $n++; }
            if ($n > 0) $hidden[$k] = $n;
        }
    }
    $res = pages($crm, 'invoices', 500, 100);          if (listRead('invoices', 'uCRM invoices', $res)) $invoices = $res[0];
    $res = pages($crm, 'invoices?statuses[]=1&statuses[]=2', 500, 40);
    if (listRead('unpaid', 'uCRM invoices asked for with statuses[]=1&statuses[]=2', $res)) $unpaidListed = $res[0];
}
$byClient = [];
foreach ($clients ?? [] as $c) { $id = idOf($c); if ($id > 0) $byClient[$id] = $c; }
$svcByClient = [];
foreach ($services ?? [] as $s) { $cid = is_numeric($s['clientId'] ?? null) ? (int)$s['clientId'] : 0; if ($cid > 0) $svcByClient[$cid][] = $s; }
$live = [];   // client id => true: a service at code 1 or 3
foreach ($svcByClient as $cid => $L) foreach ($L as $s) if (in_array(codeOf($s), LIVE, true)) { $live[$cid] = true; break; }
ksort($live);
$invByClient = [];
foreach ($invoices ?? [] as $iv) { $cid = is_numeric($iv['clientId'] ?? null) ? (int)$iv['clientId'] : 0; if ($cid > 0) $invByClient[$cid][] = $iv; }
// Each live-service client read alone (clients/<id>), as an account answer would read it; the list's row if that fails.
$acct = []; $acctFrom = ['alone' => 0, 'list' => 0, 'failed' => 0]; $acctSame = ['the same' => 0, 'different' => 0];
if ($crmOk && $clients !== null && !$fac1Only) {
    $n = 0;
    foreach (array_keys($live) as $id) {
        if (!isset($byClient[$id])) continue;
        if (++$n > 150) { $acct[$id] = $byClient[$id]; $acctFrom['list']++; continue; }
        $r = $crm->get('clients/' . $id);
        if ($r === null || isList($r) || idOf($r) !== $id) { $acct[$id] = $byClient[$id]; $acctFrom['failed']++; continue; }
        $acct[$id] = $r; $acctFrom['alone']++;
        $same = true;
        foreach (['accountBalance', 'accountOutstanding', 'accountCredit'] as $k) if (fieldSign($r, $k) !== fieldSign($byClient[$id], $k)) $same = false;
        $acctSame[$same ? 'the same' : 'different']++;
    }
}
[$bk, $bookNote] = openBook($data);
line('  the book: ' . ($bk === null ? 'NOT opened — ' . $bookNote : 'opened read-only'));
$has = function (string $t) use ($bk): bool {
    if ($bk === null) return false;
    $st = $bk->prepare("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?"); $st->execute([$t]);
    return $st->fetchColumn() !== false;
};
$cols = function (string $t) use ($bk): array {
    $o = [];
    if ($bk !== null) foreach ($bk->query('PRAGMA table_info(' . $t . ')')->fetchAll(PDO::FETCH_ASSOC) as $c) $o[] = (string)$c['name'];
    return $o;
};

// ── N-AC18 ── F-AC1's check (root docs/82 §AC.14, §AC.16): first, on both servers; alone with --f-ac1. Read only: the
// registry through the installed ChannelRegistry on the read-only book (never tools/channels.php, which opens the book
// read-write and prints display and instance names), the book's messages, events and store row by SELECT, the settings
// with PluginConfig::read, and uCRM's client list. It prints switch verdicts, set or not set, counts per UTC day and
// sign classes; never a display name, an instance name, a number, a message, a token or a key's value.
$fac1 = ['enabled' => null, 'inEffect' => null, 'acct' => null, 'inbound' => null];
$fac1T = preg_replace('/[^a-z0-9_-]/', '?', (string)$tenantId);

head('N-AC18 (1) — F-AC1\'s check: the channel registry, as tools/channels.php reads it (never a display name, an instance name, an owner or a number)');
section(function () use ($have, $config, $data, $bk, $bookNote, $unreadSettings, $fac1T, &$fac1) {
    // round 1, D10: a settings file that was not read leaves every switch below unread, and the owner's line says so
    $unread = $unreadSettings === [] ? '' : ' — the settings were NOT read';
    if (!$have['ChannelRegistry'] || !$have['EvolutionApiService'] || !method_exists('EvolutionApiService', 'configInstanceMap')) {
        notRead('this build has no channel registry (ChannelRegistry and EvolutionApiService::configInstanceMap came with 5.18.86)');
        forOwner('N-AC18 (1) registry on ' . $fac1T . ': NOT read (the installed build predates it)' . $unread); return;
    }
    if ($unreadSettings !== []) notRead('the settings: ' . implode(', ', $unreadSettings) . ' cannot be read by the book\'s owner, so the switch and the instances below may be wrong');
    $flag = filter_var($config[ChannelRegistry::FLAG] ?? false, FILTER_VALIDATE_BOOLEAN);
    $enabled = ChannelRegistry::enabled($config, $data);
    $cmap = EvolutionApiService::configInstanceMap($config);
    line('  ' . ChannelRegistry::FLAG . ': ' . ($flag ? 'ON' : 'OFF (absent means off)') . ' · the registry enabled (the flag, on a Uganda install): ' . ($enabled ? 'yes' : 'no'));
    // the accounts number: its instance (EvolutionApiService::configInstanceMap), and whether an earlier department takes it
    $low = function (string $ch) use ($cmap): string { return mb_strtolower(trim((string)($cmap[$ch] ?? ''))); };
    $acc = $low('account'); $shared = '';
    foreach (['sales', 'support'] as $d) if ($acc !== '' && $shared === '' && $low($d) === $acc) $shared = $d;
    $src = trim((string)($config['evo_instance_account'] ?? '')) !== '' ? 'evo_instance_account' : 'evo_accounts_instance_name, the legacy key';
    // round 1, D7: a shared instance's messages go where the earlier department's go — to it, or, with the registry in
    // effect and that row not active, refused (R/lib/ChannelRegistry.php:139-143). $sharedRow: '' routed to it; that
    // row's status when the registry refuses them; null when the registry decides and was not read
    $acctLine = function (?string $sharedRow) use ($acc, $src, $shared): void {
        $t = $acc === '' ? 'NO instance configured (evo_instance_account, evo_accounts_instance_name) — a message to it is unknown_instance, not stored' : 'an instance is set, from ' . $src;
        if ($acc !== '' && $shared !== '') $t .= ' — SHARED with the ' . $shared . ' number, ' . ($sharedRow === '' ? 'so its messages are routed to ' . $shared . ' (the first department wins)'
            : ($sharedRow === null ? 'so its messages are routed to ' . $shared . ' (the first department wins), unless the registry, NOT read here, refuses them'
            : 'whose registry row is ' . $sharedRow . ': its messages are refused (channel_disabled), never routed to account (the first department wins)'));
        line('  the accounts number (channel account): ' . $t);
    };
    $fac1['enabled'] = $enabled;
    $fac1['inEffect'] = $enabled ? null : false;   // enabled: in effect only once the book's registry is read below
    $fac1['acct'] = ['inst' => $acc === '' ? 'none' : ($shared === '' ? 'own' : 'shared'), 'shared' => $shared, 'sharedRow' => $enabled ? null : '', 'status' => null, 'ai' => null];
    if ($bk === null) {
        $acctLine($enabled ? null : '');
        notRead('the book: ' . $bookNote);
        forOwner('N-AC18 (1) registry on ' . $fac1T . ': the book NOT read (the registry enabled: ' . ($enabled ? 'yes' : 'no') . ')' . $unread); return;
    }
    $reg = new ChannelRegistry($bk);
    $installed = $reg->available();
    $rows = []; $routing = null; $redirected = true; $quiet = true;
    if ($installed) {
        // routing() logs a line it cannot route by its id (R/lib/ChannelRegistry.php:164-167), and an id is anything
        // ID_PATTERN allows (:55); this reader prints that line its own way, so the log goes nowhere. Round 1, D3: if PHP's
        // error log cannot be pointed at /dev/null (an open_basedir, say), routing() is not called at all. Round 2, V2: the
        // setting is not the open — PHP opens it at each write and, if that fails, writes to stderr (the log, through the
        // wrapper's 2>&1) — so /dev/null must also be writable here (is_writable, which open_basedir binds too). Round 3,
        // R3-4: and it must open, as PHP opens it (fac1Opens: access(2) does not see an LSM, a seccomp filter or a nodev
        // mount). routing() is also kept from logging at all (fac1Quiet, below), so this redirect is the second guard
        $prev = ini_set('error_log', '/dev/null');
        if ($prev === false || ini_get('error_log') !== '/dev/null' || !is_writable('/dev/null') || !fac1Opens('/dev/null')) {
            if ($prev !== false) ini_set('error_log', (string)$prev);
            $redirected = false;
        } else {
            // round 1, D6: forStore reads the verified instances in the same try (R/lib/EvolutionApiService.php:194-197)
            // round 3, R3-4: each row's id marked as already said first, so routing() never calls error_log
            // round 4, N4-5: and both reads of the table (this rows() and routing()'s own, R/lib/ChannelRegistry.php:128)
            // from one snapshot, so a line created between them cannot reach routing() unmarked: a deferred BEGIN, which
            // writes nothing and which query_only and a read-only open allow, rolled back once read
            try { $bk->beginTransaction(); $rows = $reg->rows(); $quiet = fac1Quiet(array_keys($rows)); if ($quiet) { $routing = $reg->routing($cmap); $reg->verifiedInstances(); } }
            finally { ini_set('error_log', (string)$prev); if ($bk->inTransaction()) $bk->rollBack(); }
        }
    }
    $inEffect = !$enabled || !$installed ? false : (is_array($routing) ? true : null);
    $fac1['inEffect'] = $inEffect;
    if (!$redirected) notRead('the registry\'s rows and routing: PHP\'s error log could not be pointed at /dev/null, and routing() logs a line it cannot route by its id — so neither is read');
    if (!$quiet) notRead('the registry\'s routing: routing() was not called — the installed ChannelRegistry has no saidConflict list to mark, and routing() logs a line it cannot route by its id');
    // the instance the accounts number shares: who takes its messages, as routing reads it
    $sharedRow = $inEffect === null ? null : '';
    if ($inEffect === true && $shared !== '' && !isset($routing['instance_to_channel'][$acc]) && isset($routing['refused'][$acc])) {
        $by = (string)$routing['refused'][$acc];
        $sharedRow = isset($routing['contexts'][$by]) ? word($routing['contexts'][$by]->status()) : 'not active';
    }
    $fac1['acct']['sharedRow'] = $sharedRow;
    $acctLine($sharedRow);
    line('  installed (migration 087): ' . ($installed ? 'yes' : 'no') . ' · in effect: ' . ($inEffect === null ? 'NOT READ'
        : ($inEffect ? 'YES — each line\'s status and ai decide (as forStore reads the registry; the send policy it builds next is not built here)' : 'no — every number routes as configured; no line\'s ai decides anything')));
    $ctx = is_array($routing) ? ($routing['contexts']['account'] ?? null) : null;
    if ($installed && is_array($routing)) {
        // round 2, V3: routing() is read whether or not the registry is in effect. With it off, the column is what the
        // registry WOULD do: the constructor's map routes the three departments as configured and no other line (its
        // instance is unknown_instance, not stored, R/lib/EvolutionApiService.php:118-133, :179-184)
        line('  line | role | status | ai | owner | instance | routed' . ($inEffect === true ? '' : ' (the registry NOT in effect: what it would do)'));
        $other = 0; $acctRole = 0;
        foreach ($rows as $id => $r) {
            $id = (string)$id; $dept = in_array($id, ChannelRegistry::DEPARTMENT, true);
            $inst = $dept ? trim((string)($cmap[$id] ?? '')) : trim((string)($r['evo_instance'] ?? ''));
            // round 1, D7: the line that takes the instance's inbound, as routing reads it (R/lib/ChannelRegistry.php:139-143, :171-172)
            $key = mb_strtolower($inst); $i2c = $routing['instance_to_channel'][$key] ?? null; $ref = $routing['refused'][$key] ?? null;
            if (in_array($id, $routing['conflicts'] ?? [], true)) $routed = 'NOT ROUTED (its instance is a department number\'s)';
            elseif ($inst === '') $routed = 'no instance';
            elseif ($i2c === $id) $routed = 'routed';
            elseif ($i2c !== null) $routed = 'its inbound goes to ' . fac1Id((string)$i2c) . ' (the first department wins)';
            elseif ($ref !== null && (string)$ref !== $id) $routed = 'refused (the ' . fac1Id((string)$ref) . ' row takes its instance first, and is '
                . (isset($routing['contexts'][(string)$ref]) ? word($routing['contexts'][(string)$ref]->status()) : 'not active') . ')';
            else $routed = 'refused (' . word((string)$r['status']) . ')';
            if ($inEffect !== true) $routed = 'not in effect (if it were: ' . $routed . ')';
            $label = fac1Id($id);
            if ($label === 'other') $other++;
            if (!$dept && (string)$r['role'] === 'account') $acctRole++;
            line(sprintf('    %s | %s | %s | ai %s | %s | %s | %s', $label, word((string)$r['role']), word((string)$r['status']),
                (int)$r['ai_enabled'] === 1 ? 'on' : 'off', word((string)$r['owner_type']), $inst === '' ? 'none' : ($dept ? 'from the settings' : 'its own'), $routed));
        }
        if ($rows === []) line('    no row: the three departments keep their old behaviour (active, ai on)');
        if ($other > 0) line('  lines whose id is not one of the plugin\'s own words, printed "other": ' . $other);
        if ($acctRole > 0) line('  other lines with the account role (the worker answers there as on account): ' . $acctRole);
    }
    if ($ctx !== null) $fac1['acct'] = ['status' => word($ctx->status()), 'ai' => $ctx->aiEnabled()] + $fac1['acct'];
    line('  lever (a1), a one-off registry write for the account row, would take effect here: ' . ($inEffect === true ? 'yes' : ($inEffect === null ? 'NOT READ (the registry was not read)' : 'no — the registry is not in effect')));
    $acctTxt = $ctx === null ? ($installed ? 'not read' : 'not read (no registry here)') : word($ctx->status()) . ', ai ' . ($ctx->aiEnabled() ? 'on' : 'off') . ($inEffect ? '' : ', binding nothing');
    forOwner('N-AC18 (1) registry on ' . $fac1T . ': in effect ' . ($inEffect === null ? 'NOT READ' : ($inEffect ? 'YES' : 'no')) . ' (flag ' . ($flag ? 'ON' : 'OFF') . ', installed ' . ($installed ? 'yes' : 'no')
        . '); the account row ' . $acctTxt . '; the accounts number\'s instance ' . ($acc === '' ? 'NOT set' : ($shared === '' ? 'set' : 'SHARED with ' . $shared . ($sharedRow !== null && $sharedRow !== '' ? ', whose row is ' . $sharedRow . ': refused' : '')))
        . '; lever (a1) ' . ($inEffect === true ? 'available' : ($inEffect === null ? 'NOT read' : 'NOT available')) . $unread);
});

head('N-AC18 (2) — messages on the accounts line since 5 Dec, by UTC day (the book\'s clock; counts only, never a message or a number)');
section(function () use ($bk, $bookNote, $has, &$fac1) {
    if ($bk === null) { notRead('the book: ' . $bookNote); forOwner('N-AC18 (2) messages: NOT read'); return; }
    if (!$has('wa_conversations') || !$has('wa_messages')) { notRead('the book has no wa_conversations or wa_messages table'); forOwner('N-AC18 (2) messages: NOT read'); return; }
    // the accounts line: channel account (the Evolution number), accounts (the older WhatsML path, where the plugin's own
    // notices are kept too), and any registry line whose role is account; their ids are compared, never printed
    $ids = ['account', 'accounts'];
    if ($has('wa_channels')) foreach ($bk->query("SELECT channel_id FROM wa_channels WHERE role = 'account'")->fetchAll(PDO::FETCH_COLUMN) as $x) $ids[] = (string)$x;
    $ids = array_values(array_unique($ids));
    $in = implode(', ', array_fill(0, count($ids), '?'));
    $lineOf = "CASE WHEN c.channel = 'account' THEN 'account' WHEN c.channel = 'accounts' THEN 'accounts' ELSE 'another account-role line' END";
    // round 2, V6: created_at is when the row was stored (datetime('now'), R/lib/ConversationService.php:784-785), and
    // a message can be stored long after it was sent, with its own time in sent_at: the older feed catching up
    // (cron_wa_sync → WaMessageProcessor.php:115, the message's own time from WaInbound.php:93), and importEvoMessage
    // (ConversationService.php:1124, :1205) for the Inbox's fetch of a chat's history (R/tabs/engage/whatsapp.php:153,
    // :1717) and cron_evo_sync.php:180. So a message counts only if its sent_at is from 4 Dec on as well: a day early,
    // because sent_at's clock is mixed — UTC from the feeds, the install's local time from a staff media send
    // (R/includes/api/api_whatsapp.php:1087, :1123) and from rows stored before the UTC rule (ConversationService.php:811-816)
    $win = 'm.created_at >= ? AND m.sent_at >= ?'; $wp = [FAC1_SINCE, FAC1_SENT];
    // the control: every customer message since 5 Dec on any WhatsApp line, so a zero on the accounts line is told from a
    // book that receives no WhatsApp. Round 1, D2: the website chat is stored in the same tables as channel web
    // (R/web_chat.php:286, :300, :323-327), and web, email and marketing are ids with a meaning of their own, never one of
    // the plugin's numbers (R/lib/ChannelRegistry.php:41-46): left out, or a live website chat would hide a WhatsApp outage
    $q = $bk->prepare("SELECT CASE WHEN c.channel IN ('sales', 'support', 'account', 'accounts') THEN c.channel ELSE 'another line' END l, COUNT(*) n
                         FROM wa_messages m JOIN wa_conversations c ON c.id = m.conversation_id
                        WHERE m.direction = 'in' AND {$win} AND c.channel NOT IN ('web', 'email', 'marketing') GROUP BY l");
    $q->execute($wp);
    $every = [];
    foreach ($q->fetchAll(PDO::FETCH_ASSOC) as $r) $every[(string)$r['l']] = (int)$r['n'];
    $all = array_sum($every);
    line('  the control counts the WhatsApp lines only: the website chat (web), email and the old chat import (marketing) are left out');
    line('  customer messages since 5 Dec on every line (the control): ' . $all . ($all > 0 ? ' (' . counts($every) . ')' : ''));
    if ($all === 0) {   // no traffic at all: the accounts line's counts below would read as zero, and they are not printed
        inconclusive('no customer message on any line since 5 Dec: the book shows no traffic, so a zero on the accounts line would say nothing');
        forOwner('N-AC18 (2) messages: INCONCLUSIVE (no customer message on any line since 5 Dec)'); return;
    }
    $q = $bk->prepare("SELECT {$lineOf} l, COUNT(*) n, COUNT(DISTINCT m.conversation_id) ch,
                              SUM(CASE WHEN COALESCE(c.crm_client_id, 0) > 0 THEN 1 ELSE 0 END) lk,
                              SUM(CASE WHEN COALESCE(c.category, '') = 'staff' THEN 1 ELSE 0 END) st
                         FROM wa_messages m JOIN wa_conversations c ON c.id = m.conversation_id
                        WHERE m.direction = 'in' AND {$win} AND c.channel IN ({$in}) GROUP BY l ORDER BY l");
    $q->execute(array_merge($wp, $ids));
    $tot = ['account' => 0, 'accounts' => 0, 'another account-role line' => 0]; $tr = [];
    foreach ($q->fetchAll(PDO::FETCH_ASSOC) as $r) { $tot[(string)$r['l']] = (int)$r['n']; $tr[] = $r; }
    $n = array_sum($tot);
    line('  the accounts line since 5 Dec — line | customer messages | chats | in a chat linked to a uCRM client | in a colleague\'s chat');
    foreach ($tr as $r) line(sprintf('    %s | %d | %d | %d | %d', $r['l'], (int)$r['n'], (int)$r['ch'], (int)$r['lk'], (int)$r['st']));
    if ($tr === []) line('    none');
    $q = $bk->prepare("SELECT COUNT(*) FROM wa_messages m JOIN wa_conversations c ON c.id = m.conversation_id
                        WHERE m.direction = 'in' AND m.created_at >= ? AND m.sent_at < ? AND c.channel IN ({$in})");
    $q->execute(array_merge([FAC1_SINCE, FAC1_SENT], $ids));
    line('  left out of these: customer messages stored since 5 Dec whose sent_at is before 4 Dec (older history stored late: an import, or a feed catching up): ' . (int)$q->fetchColumn());
    $q = $bk->prepare("SELECT date(m.created_at) d, {$lineOf} l, COUNT(*) n FROM wa_messages m JOIN wa_conversations c ON c.id = m.conversation_id
                        WHERE m.direction = 'in' AND {$win} AND c.channel IN ({$in}) GROUP BY d, l ORDER BY d, l");
    $q->execute(array_merge($wp, $ids));
    $days = $q->fetchAll(PDO::FETCH_ASSOC);
    if ($days !== []) { line('  by UTC day — date | line | customer messages'); foreach ($days as $r) line(sprintf('    %s | %s | %d', fac1Day($r['d']), $r['l'], (int)$r['n'])); }
    // who answered there, by the role stored. Round 1, D9: role assistant is the in-process worker's — its answers
    // (R/workers/AiReplyWorker.php), and also its hand-over holding line (R/lib/Handover.php:69) and its voice-note
    // acknowledgements (R/lib/VoiceAck.php:265), fixed texts with no ACCOUNT block; role bot is the older path's auto-reply
    // (R/lib/WaAutoReplyService.php:1109-1115); any other role is a person in the Inbox, the plugin's notices (role agent,
    // R/lib/NotificationService.php:2477-2484) or the older path's media acknowledgements (role agent, R/lib/WaMessageProcessor.php:219)
    $q = $bk->prepare("SELECT date(m.created_at) d, {$lineOf} l, SUM(CASE WHEN m.role = 'assistant' THEN 1 ELSE 0 END) a,
                              SUM(CASE WHEN m.role = 'bot' THEN 1 ELSE 0 END) b, SUM(CASE WHEN m.role NOT IN ('assistant', 'bot') THEN 1 ELSE 0 END) o
                         FROM wa_messages m JOIN wa_conversations c ON c.id = m.conversation_id
                        WHERE m.direction = 'out' AND {$win} AND c.channel IN ({$in}) GROUP BY d, l ORDER BY d, l");
    $q->execute(array_merge($wp, $ids));
    $asst = []; $bot = [];
    line('  our messages there since 5 Dec, by UTC day — date | line | role assistant (the in-process worker: its answers, hand-over lines, voice acknowledgements) | role bot (the older path\'s auto-reply) | any other role (a person in the Inbox, the plugin\'s notices, the older path\'s media acknowledgements)');
    $rep = $q->fetchAll(PDO::FETCH_ASSOC);
    foreach ($rep as $r) { line(sprintf('    %s | %s | %d | %d | %d', fac1Day($r['d']), $r['l'], (int)$r['a'], (int)$r['b'], (int)$r['o'])); bump($asst, (string)$r['l'], (int)$r['a']); bump($bot, (string)$r['l'], (int)$r['b']); }
    if ($rep === []) line('    none');
    if (!$has('events')) notRead('ai.reply events: the book has no events table');   // round 3, R3-2: never read as no event
    else {
        $ev = []; $odd = 0;
        $q = $bk->prepare("SELECT status, payload FROM events WHERE event_type = 'ai.reply' AND created_at >= ?");
        $q->execute([FAC1_SINCE]);
        while (($r = $q->fetch(PDO::FETCH_ASSOC)) !== false) {
            $p = json_decode((string)$r['payload'], true);
            if (!is_array($p)) { $odd++; continue; }
            if (is_string($p['channel'] ?? null) && in_array($p['channel'], $ids, true)) bump($ev, word((string)$r['status']));
        }
        line('  ai.reply events queued for the accounts line since 5 Dec, by status: ' . counts($ev) . ($odd > 0 ? ' · events whose payload is not JSON: ' . $odd : '') . ' (done ones are pruned after 30 days)');
    }
    $fac1['inbound'] = ['account' => $tot['account'], 'accounts' => $tot['accounts'], 'asst' => (int)($asst['account'] ?? 0), 'bot' => (int)($bot['accounts'] ?? 0)];
    if ($n === 0) line('  none on the accounts line since 5 Dec, against ' . $all . ' on every line (the control)');
    forOwner('N-AC18 (2) since 5 Dec: customer messages on the accounts line ' . $n . ' (account ' . $tot['account'] . ', accounts ' . $tot['accounts'] . ', another account-role line '
        . $tot['another account-role line'] . ') of ' . $all . ' on every line; role-assistant messages on account ' . (int)($asst['account'] ?? 0)
        . ' (the worker\'s answers, hand-over lines, voice acknowledgements), the older path\'s auto-replies on accounts ' . (int)($bot['accounts'] ?? 0));
});

head('N-AC18 (3) — the older WhatsApp path (WhatsML, WASender): its switches as it reads them, from the store row (kyc_config id 0), judged with empty()');
section(function () use ($bk, $bookNote, $has, $config, $data, $unreadSettings, &$fac1) {
    if ($bk === null) { notRead('the book: ' . $bookNote); forOwner('N-AC18 (3) the older path: NOT read'); return; }
    // wa_webhook.php and cron_wa_sync.php load this row (SqliteStore::load('kyc_config.json')), not the settings files
    $store = null; $how = '';
    if (!$has('kyc_config')) { $store = []; $how = 'no kyc_config table — the older path reads every switch as absent'; }
    else {
        $j = $bk->query('SELECT data FROM kyc_config WHERE id = 0 LIMIT 1')->fetchColumn();
        if ($j === false) { $store = []; $how = 'no row id 0 — the older path reads every switch as absent'; }
        else { $d = json_decode((string)$j, true); if (is_array($d)) { $store = $d; $how = 'read'; } }
    }
    if ($store === null) {
        notRead('the store row (kyc_config id 0) is not JSON — the plugin would take it as empty, every switch off; it is not read as off here');
        forOwner('N-AC18 (3) the older path: NOT read (the store row is not JSON)'); return;
    }
    line('  the store row: ' . $how);
    foreach (['wa_bot_enabled', 'wa_auto_reply_enabled', 'wa_accounts_autoreply_enabled'] as $k)
        line('  ' . $k . ': store row ' . fac1Empty($store, $k) . ' · the settings files ' . ($unreadSettings !== [] ? 'NOT read' : fac1Empty($config, $k)) . ' (this path does not read them)');
    // round 1, D1: a model answer — and so get_my_balance — takes its provider and key from this same row, as getAiReply
    // reads them (R/lib/WaAutoReplyService.php:1146-1153): no key, no model; the openai client has no tools (:1178-1192)
    $pv = $store['ai_provider'] ?? 'claude';
    $prov = !is_string($pv) ? 'not text' : (trim($pv) === 'openai' ? 'openai' : 'claude');
    $kk = $prov === 'openai' ? 'openai_api_key' : 'claude_api_key';
    $keySet = is_string($store[$kk] ?? null) && trim($store[$kk]) !== '';
    line('  ai_provider: store row ' . ($prov === 'not text' ? 'not text (getAiReply would stop on it)' : $prov . ' (as getAiReply reads it) · ' . $kk . ': store row ' . ($keySet ? 'set' : 'NOT set')));
    $answers = !empty($store['wa_bot_enabled']) || !empty($store['wa_auto_reply_enabled']);
    $acctOn = $answers && !empty($store['wa_accounts_autoreply_enabled']);
    $sync = (bool)($store['wa_sync_enabled'] ?? true);   // as cron_wa_sync.php casts it
    $ss = fac1Set($store, 'wa_session_accounts');
    line('  so it answers at all: ' . ($answers ? 'YES' : 'no') . ' · on its accounts channel (accounts): ' . ($acctOn ? 'YES' : 'no'));
    // round 1, D8: master.php schedules it every 60 s (R/cron/master.php:166) but itself runs on a ~300 s heartbeat
    // (:140-141, :299-300), and cron_wa_sync answers nothing 300 s old or more (R/cron_wa_sync.php:190). Its support
    // channel is also fed by wa_webhook.php, which no switch here turns off (R/wa_webhook.php:211); its accounts channel
    // by cron_wa_sync alone (R/cron_wa_sync.php:51-54) among the feeds that answer. Round 5, V5-2: the Inbox's admin
    // Sync Now (its button, R/tabs/engage/wa_inbox.php:181-184, :492-494) runs wa_run_sync
    // (R/includes/api/api_whatsapp.php:526-652), which reads the same feed, set from the same store row (R/public.php:512,
    // R/includes/api_handlers.php:110), into this channel without testing wa_sync_enabled, and never replies: it calls
    // ensureConversation, storeMessage and linkToCrm only (api_whatsapp.php:617, :620, :635). It writes wa_sync_state.json
    // too (api_whatsapp.php:568, :649), and so does the Inbox's reset (api_whatsapp.php:840-843)
    line('  that channel\'s feed, cron_wa_sync (scheduled every 60 s by master.php, which itself runs on a ~300 s heartbeat; it answers only a message under 300 s old; the Inbox\'s admin Sync Now also stores its messages, whatever wa_sync_enabled says, and never replies): wa_sync_enabled ' . (array_key_exists('wa_sync_enabled', $store) ? typeOf($store['wa_sync_enabled']) : 'absent') . ' → ' . ($sync ? 'on' : 'off')
        . ' · wa_session_accounts ' . ($ss === 'not set' ? 'not set (the built-in session)' : $ss));
    [$st, $why] = readJsonFile($data . '/wa_sync_state.json');
    // round 3, R3-2: no file is the record never having been written (round 5, V5-2: not the feed never having run,
    // since cron_wa_sync, switched on, writes none on a curl error, an HTTP error or an invalid answer,
    // R/cron_wa_sync.php:89-105); a file the book's owner cannot read, or not JSON, is unread
    if ($st === null && $why === 'no file') line('  wa_sync_state.json (cron_wa_sync\'s record, also written by the Inbox\'s Sync Now and reset): no file');
    elseif ($st === null) notRead('wa_sync_state.json: ' . $why);
    else {
        // round 1, D8: a run that fetched nothing writes last_batch_size 0 and leaves last_stored as an earlier run left it
        // (R/cron_wa_sync.php:108-116), so a stored count is printed only beside a run that read something
        // round 6, V6-1 and V6-3: the Inbox's Sync Now, finding nothing new, writes last_sync_at alone and leaves the batch
        // counts as an earlier run left them (R/includes/api/api_whatsapp.php:565-569), and its reset writes no batch at all
        // (:840-843) — so the counts are the record's last batch, never tied to the dated run, and the local-date note
        // stands beside a date only
        $bs = $st['last_batch_size'] ?? null;
        $dt = is_string($st['last_sync_at'] ?? null) && preg_match('/^([0-9]{4}-[0-9]{2}-[0-9]{2})/', $st['last_sync_at'], $mm) === 1
            ? $mm[1] . ' (the install\'s local date)' : 'not recorded';
        line('  wa_sync_state.json (cron_wa_sync\'s record, also written by the Inbox\'s Sync Now and reset): last run ' . $dt
            . (array_key_exists('last_batch_size', $st)
                ? ' · the last batch the record holds (a Sync Now that finds nothing new writes the date alone, so it may be an earlier run\'s): read '
                  . fac1Count($bs) . (is_int($bs) && $bs > 0 ? ', stored ' . fac1Count($st['last_stored'] ?? null)
                  : ($bs === 0 ? ' (nothing new: the stored count is an earlier run\'s, not printed)' : ''))
                : ' · no batch recorded'));
    }
    $ev = $fac1['inbound'];
    // round 1, D1: two readers, two verdicts. accountsBalance (F-AC1's fourth): the accounts channel's balance keyword,
    // answered with no model (R/lib/WaAutoReplyService.php:466-467, :532-567) — the accounts switch and its one feed.
    // get_my_balance (F-AC1's third): the model's tool for an identified customer (R/lib/ClaudeWaClient.php:161-162,
    // R/lib/CustomerDataTools.php:180-183), on support (no accounts switch, :77; R/lib/WaMessageProcessor.php:126) and on
    // accounts (with it) — and only with the claude key in the store row
    $abWhy = !$answers ? 'neither wa_bot_enabled nor wa_auto_reply_enabled is on in the store row' : (!$acctOn ? 'wa_accounts_autoreply_enabled is off in the store row' : (!$sync ? 'its feed is off (wa_sync_enabled)' : ''));
    $keyWhy = $prov === 'not text' ? 'the store row\'s ai_provider is not text' : ($prov === 'openai' ? 'the store row\'s ai_provider is openai, whose client offers no tools' : (!$keySet ? 'no claude_api_key in the store row' : ''));
    $gSup = !$answers ? $abWhy : $keyWhy;
    $gAcc = $abWhy !== '' ? $abWhy : $keyWhy;
    line('  RESULT: accountsBalance (F-AC1\'s fourth reader: the balance keyword, answered with no model) can run on its accounts channel: ' . ($abWhy === '' ? 'YES' : 'no — ' . $abWhy)
        . ($ev === null ? '' : ' · since 5 Dec on accounts: customer messages ' . $ev['accounts'] . ', its replies ' . $ev['bot']));
    line('  RESULT: get_my_balance (F-AC1\'s third reader: the model\'s tool, for an identified customer) can run on its support channel: ' . ($gSup === '' ? 'YES' : 'no — ' . $gSup)
        . ' · on its accounts channel: ' . ($gAcc === '' ? 'YES' : 'no — ' . $gAcc));
    forOwner('N-AC18 (3) the older path: answers ' . ($answers ? 'YES' : 'no') . ', on its accounts channel ' . ($acctOn ? 'YES' : 'no') . ', its feed ' . ($sync ? 'on' : 'off')
        . ' — accountsBalance can run on its accounts channel: ' . ($abWhy === '' ? 'YES' : 'no') . '; get_my_balance (provider ' . $prov . ', its key ' . ($keySet ? 'set' : 'NOT set')
        . ') can run on support: ' . ($gSup === '' ? 'YES' : 'no') . ', on accounts: ' . ($gAcc === '' ? 'YES' : 'no'));
});

head('N-AC18 (4) — the in-process assistant: its switches as the worker reads them (PluginConfig), and whether it answers on the accounts number');
section(function () use ($config, $unreadSettings, &$fac1) {
    if ($unreadSettings !== []) {
        notRead('the settings: ' . implode(', ', $unreadSettings) . ' cannot be read by the book\'s owner, so a switch would read off without having been read');
        forOwner('N-AC18 (4) the assistant: NOT read (a settings file cannot be read)'); return;
    }
    $ai = PluginConfig::toBool($config['ai_enabled'] ?? false);           // run_worker.php:33
    $shadow = !empty($config['ai_shadow_compare']);                       // AiReplyWorker::shadowCompare: logs only
    $shop = fac1On($config, 'shopbot_ai_url');                            // AiReplyWorker::askBrain: the external brain
    $prov = strtolower(trim((string)($config['ai_provider'] ?? 'claude'))) === 'openai' ? 'openai' : 'claude';   // DishNetAiBrain
    $key = fac1On($config, $prov === 'openai' ? 'openai_api_key' : 'claude_api_key');
    line('  ai_enabled (run_worker.php: toBool): ' . ($ai ? 'ON' : 'off') . ' · ai_shadow_compare: ' . ($shadow ? 'on (it only logs)' : 'off'));
    line('  ai_tools_token: ' . fac1Set($config, 'ai_tools_token') . ' (ai_tools.php\'s account tool, for an outside caller) · shopbot_ai_url: ' . fac1Set($config, 'shopbot_ai_url') . ' (set: the external brain answers every turn)');
    line('  the in-process brain: provider ' . $prov . ' · its key ' . ($key ? 'set' : 'NOT set'));
    $a = $fac1['acct'];
    if (!$ai) $why = 'ai_enabled is off: the worker answers on no number';
    elseif ($a === null) $why = null;
    elseif ($a['inst'] === 'none') $why = 'the accounts number has no instance configured: its messages are not stored';
    elseif ($a['inst'] === 'shared') $why = $a['sharedRow'] === null ? null : 'its instance is the ' . $a['shared'] . ' number\'s too: '
        . ($a['sharedRow'] === '' ? 'its messages are routed to ' . $a['shared'] : 'the registry refuses them (the ' . $a['shared'] . ' row is ' . $a['sharedRow'] . ', channel_disabled)');
    elseif ($fac1['inEffect'] === null) $why = null;
    elseif ($fac1['inEffect'] && $a['status'] !== 'active') $why = 'the registry\'s account row is ' . $a['status'] . ': its messages are refused (channel_disabled)';
    elseif ($fac1['inEffect'] && $a['ai'] === false) $why = 'the registry\'s account row has ai off: its messages are kept for the team, nothing is queued';
    elseif (!$shop && !$key) $why = 'no shopbot_ai_url and no ' . $prov . ' key: no answer is made';
    else $why = '';
    if ($why === null) { notRead('the accounts number\'s routing could not be read (N-AC18 (1) above)'); forOwner('N-AC18 (4) the assistant on the accounts number: NOT read'); return; }
    $brain = $shop ? 'the EXTERNAL brain (shopbot_ai_url) — F-AC1\'s fix does not reach its account answer (FAC1-CODE-02)' : 'the in-process brain (its ACCOUNT block, F-AC1\'s second reader)';
    line('  RESULT: the assistant answers on the accounts number: ' . ($why === '' ? 'YES, through ' . $brain : 'no — ' . $why));
    $ev = $fac1['inbound'];
    if ($ev !== null) line('  beside it, from (2): customer messages on channel account since 5 Dec ' . $ev['account'] . ' · role-assistant messages there ' . $ev['asst'] . ' (the worker\'s answers, hand-over lines, voice acknowledgements)');
    line('  the two levers (AC-O15), for use only if it answers with traffic: (a1) a one-off registry write ' . ($fac1['inEffect'] === true ? 'would take effect here' : 'would NOT take effect here')
        . ' · (a2) the global ai_enabled, now ' . ($ai ? 'ON' : 'off') . ', which stops the assistant on every number');
    forOwner('N-AC18 (4) the assistant on the accounts number: ' . ($why === '' ? 'YES (' . ($shop ? 'the external brain' : 'the in-process brain') . ')' : 'no (' . $why . ')')
        . ($ev === null ? '' : '; customer messages there since 5 Dec ' . $ev['account'] . ', role-assistant messages ' . $ev['asst'])
        . '; ai_tools_token ' . fac1Set($config, 'ai_tools_token') . ', ai_shadow_compare ' . ($shadow ? 'on' : 'off') . ', shopbot_ai_url ' . fac1Set($config, 'shopbot_ai_url'));
});

head('N-AC18 (5) — the sign, by counts: every uCRM client whose accountOutstanding is above 0.01, and the class of its accountBalance');
section(function () use ($crmOk, $crm, $clients, $part, $fac1T) {
    if (!$crmOk) { notRead('uCRM is not configured for the plugin'); forOwner('N-AC18 (5) sign: NOT read'); return; }
    if ($clients === null) { notRead('uCRM clients'); forOwner('N-AC18 (5) sign: NOT read (uCRM clients)'); return; }
    if ($part['clients']) partly('uCRM\'s client list was read only in part: an owing client may be missed');
    $present = ['accountBalance' => 0, 'accountOutstanding' => 0, 'accountCredit' => 0]; $kind = ['isLead true' => 0, 'isArchived true' => 0];
    $owing = []; $fromList = []; $badOut = 0; $alone = ['read' => 0, 'could not be read' => 0, 'not read (over 150)' => 0];
    foreach ($clients as $c) {
        foreach (array_keys($present) as $k) if (array_key_exists($k, $c)) $present[$k]++;
        $id = idOf($c); $listRow = true;
        if (!array_key_exists('accountOutstanding', $c)) {   // the list row lacks it: the client read alone, as getAccount reads it
            if ($alone['read'] + $alone['could not be read'] >= 150) { $alone['not read (over 150)']++; continue; }
            $r = $id > 0 ? $crm->get('clients/' . $id) : null;
            if ($r === null || isList($r) || idOf($r) !== $id || !array_key_exists('accountOutstanding', $r)) { $alone['could not be read']++; continue; }
            $alone['read']++; $c = $r; $listRow = false;
        }
        $o = num($c['accountOutstanding']);
        if ($o === null) { $badOut++; continue; }
        if ($o <= FAC1_EPS) continue;
        $owing[] = $c;
        if ($listRow && $id > 0) $fromList[$id] = $c;
        if (($c['isLead'] ?? null) === true) $kind['isLead true']++;
        if (($c['isArchived'] ?? null) === true) $kind['isArchived true']++;
    }
    // round 1, D4: an owing client whose list row carries no balance (absent or not a number) is read alone too, as getAccount
    // reads it (3dceff8 R/lib/DishNetTools.php:299-306), and the single record is classed — never the list row's missing field
    $noBal = ['read' => 0, 'could not be read' => 0, 'not read (over 150)' => 0];
    foreach ($owing as $i => $c) {
        $id = idOf($c);
        if (!isset($fromList[$id]) || num(fac1Bal($c)) !== null) continue;
        if ($alone['read'] + $alone['could not be read'] + $noBal['read'] + $noBal['could not be read'] >= 150) { $noBal['not read (over 150)']++; continue; }
        $r = $crm->get('clients/' . $id);
        if ($r === null || isList($r) || idOf($r) !== $id || num($r['accountOutstanding'] ?? null) === null) { $noBal['could not be read']++; continue; }
        $noBal['read']++; $owing[$i] = $r; unset($fromList[$id]);
    }
    // round 3, R3-3: the balance as the three fixed readers take it (fac1Bal); $fromBal counts those it took from balance
    $cls = ['negative' => 0, 'zero' => 0, 'positive' => 0, 'absent or not a number' => 0]; $rel = []; $crAbsent = 0; $fromBal = 0;
    foreach ($owing as $c) {
        $cls[fac1Class(fac1Bal($c))]++;
        if (($c['accountBalance'] ?? null) === null && ($c['balance'] ?? null) !== null) $fromBal++;
        $b = num(fac1Bal($c));
        if ($b === null) { bump($rel, 'the balance absent or not a number'); continue; }
        $o = (float)num($c['accountOutstanding']); $cr = num($c['accountCredit'] ?? null);
        if ($cr === null) { $crAbsent++; $cr = 0.0; }
        $ug = abs($b - ($cr - $o)) <= FAC1_EPS; $ot = abs($b - ($o - $cr)) <= FAC1_EPS;
        bump($rel, $ug && $ot ? 'credit equals outstanding (either way)' : ($ug ? FAC1_UG : ($ot ? FAC1_OT : 'neither')));
    }
    // up to 25 owing clients read alone (clients/<id>, as getAccount reads them): does the single record class the balance as the list does?
    $cmp = ['the same' => 0, 'different' => 0, 'could not be read' => 0]; $k = 0;
    ksort($fromList);
    foreach ($fromList as $id => $c) {
        if (++$k > 25) break;
        // round 1, D4: a list row with no balance is not a disagreement. Round 2, V5: it is tested before the GET, so a
        // client whose own read already failed above is not asked for again; and a single record with no balance is not
        // a disagreement either: it is counted apart, and is PARTIAL below
        $lc = fac1Class(fac1Bal($c));
        if ($lc === 'absent or not a number') { bump($cmp, 'the list row had no balance'); continue; }
        $r = $crm->get('clients/' . $id);
        if ($r === null || isList($r) || idOf($r) !== $id) { $cmp['could not be read']++; continue; }
        $rc = fac1Class(fac1Bal($r));
        if ($rc === 'absent or not a number') { bump($cmp, 'the single record had no balance'); continue; }
        $cmp[$rc === $lc ? 'the same' : 'different']++;
    }
    $n = count($owing);
    if ($clients !== []) line('  clients read: ' . count($clients) . ' · in the list rows, present: accountBalance ' . $present['accountBalance'] . ' · accountOutstanding ' . $present['accountOutstanding'] . ' · accountCredit ' . $present['accountCredit']);
    if (array_sum($alone) > 0) line('  read alone (clients/<id>) because the list row carried no accountOutstanding: ' . counts($alone));
    if ($alone['could not be read'] + $alone['not read (over 150)'] > 0) partly(($alone['could not be read'] + $alone['not read (over 150)']) . ' client(s) whose list row carried no accountOutstanding were not read');
    if (array_sum($noBal) > 0) line('  owing clients read alone (clients/<id>) because the list row carried no balance (absent or not a number): ' . counts($noBal));
    if ($noBal['could not be read'] + $noBal['not read (over 150)'] > 0) partly(($noBal['could not be read'] + $noBal['not read (over 150)']) . ' owing client(s) whose list row carried no balance were not read alone: their balance counts as absent');
    if ($badOut > 0) line('  accountOutstanding not a number: ' . $badOut);
    if ($n === 0) {   // nobody owes in what was read: no class is printed, so nothing reads as a zero
        inconclusive(count($clients) === 0 ? 'uCRM lists no client ([] and {} decode alike)' : 'no client\'s accountOutstanding is above 0.01: nothing here shows the sign');
        forOwner('N-AC18 (5) sign on ' . $fac1T . ': INCONCLUSIVE (no owing client in what was read)'); return;
    }
    line('  where accountOutstanding is above 0.01 (' . $n . '): accountBalance negative ' . $cls['negative'] . ' · zero ' . $cls['zero'] . ' · positive ' . $cls['positive']
        . ' · absent or not a number ' . $cls['absent or not a number'] . ' — of them leads ' . $kind['isLead true'] . ', archived ' . $kind['isArchived true']);
    if ($fromBal > 0) line('  of them, the balance taken from uCRM\'s key balance (accountBalance null or absent), as the three fixed readers fall back to it: ' . $fromBal);
    line('  the same clients, the balance against the other two: ' . counts($rel) . ($crAbsent > 0 ? ' (accountCredit absent on ' . $crAbsent . ', taken as 0)' : ''));
    line('  as BalanceSign (5.18.109, one rule for both tenants) would show them: owes ' . $cls['negative'] . ' · clear ' . $cls['zero'] . ' · in credit ' . $cls['positive'] . ' · unknown ' . $cls['absent or not a number']);
    if (array_sum($cmp) > 0) line('  of them read alone (clients/<id>, up to 25, as getAccount reads them), the balance\'s class against the list\'s: ' . counts($cmp));
    if ($cmp['could not be read'] > 0) partly($cmp['could not be read'] . ' owing client(s) could not be read alone');
    // round 4, N4-4: "no balance" is fac1Bal's, accountBalance else balance, as getAccount takes it (3dceff8 R/lib/DishNetTools.php:306-307)
    if (($cmp['the single record had no balance'] ?? 0) > 0) partly($cmp['the single record had no balance'] . ' owing client(s) read alone carry no balance (accountBalance, else balance: absent or not a number) in the single record, which getAccount reads: BalanceSign would show them unknown there; the list\'s class is the one counted above');
    $u = $rel[FAC1_UG] ?? 0; $w = $rel[FAC1_OT] ?? 0; $nx = $rel['neither'] ?? 0;
    if ($cmp['different'] > 0) { $vw = 'NOT SETTLED'; $v = 'the list and the single record disagree on ' . $cmp['different'] . ' owing client(s)'; }
    elseif ($u > 0 && $w === 0) { $vw = 'AGREES'; $v = 'with Uganda\'s reading of 26 Sep: an owing client\'s balance is credit − outstanding, so negative means owes; BalanceSign\'s one rule holds here'; }
    elseif ($w > 0 && $u === 0) { $vw = 'DISAGREES'; $v = 'here the balance is outstanding − credit, so positive means owes; BalanceSign would read this uCRM backwards — a rule per tenant is needed (§AC.16)'; }
    elseif ($u > 0 && $w > 0) { $vw = 'MIXED'; $v = $u . ' owing client(s) one way, ' . $w . ' the other — not settled'; }
    else { $vw = 'INCONCLUSIVE'; $v = 'no owing client\'s balance shows a direction (see the rows above)'; }   // round 1, D4: an empty answer (root docs/82:1189)
    if ($nx > 0 && ($u > 0) !== ($w > 0)) $v .= ' (' . $nx . ' fit neither: see above)';
    // round 2, V4: owing clients whose balance is absent even read alone add to no relation, so the verdict rests on the
    // others; it says how many it does not rest on
    if ($cls['absent or not a number'] > 0) $v .= ' (' . $cls['absent or not a number'] . ' with no balance: BalanceSign shows them unknown)';
    if ($vw === 'INCONCLUSIVE') inconclusive($v); else line('  RESULT: ' . $vw . ' — ' . $v);
    // round 5, V5-3: the owner's line carries the fit-neither count as well, whenever there is one
    forOwner('N-AC18 (5) sign on ' . $fac1T . ': ' . $vw . ' — owing ' . $n . ': negative ' . $cls['negative'] . ', zero ' . $cls['zero'] . ', positive ' . $cls['positive']
        . ($cls['zero'] > 0 ? '; BalanceSign would show ' . $cls['zero'] . ' owing client(s) as clear' : '')
        . ($cls['absent or not a number'] > 0 ? '; ' . $cls['absent or not a number'] . ' with no balance, which BalanceSign would show as unknown' : '')
        . ($nx > 0 ? '; ' . $nx . ' fit neither relation' : ''));
});

// ── N-AC1 to N-AC15: the full run only (--f-ac1 runs N-AC18 alone) ──
if (!$fac1Only) {

// ── N-AC1 ──
head('N-AC1 — the sign of accountBalance: --owes confirms the owing case, --credit reads the credit case; then every client with a live service');
section(function () use ($crmOk, $crm, $clients, $acct, $acctFrom, $acctSame, $live, $invByClient, $owesId, $creditId) {
    if (!$crmOk) { notRead('uCRM is not configured for the plugin'); forOwner('N-AC1: NOT read'); return; }
    $ctl = [];
    foreach (['owes' => $owesId, 'credit' => $creditId] as $what => $id) {
        if ($id <= 0) { line('  the --' . $what . ' client: not given'); continue; }
        $r = $crm->get('clients/' . $id);
        if ($r === null || isList($r) || idOf($r) !== $id) { notRead('the --' . $what . ' client: ' . ($r === null ? $crm->why : 'uCRM answered something that is not that client')); continue; }
        $inv = $invByClient[$id] ?? [];
        [$na] = unpaidOf($inv, UNPAID_A); [$nb] = unpaidOf($inv, UNPAID_B); [$nc] = unpaidOf($inv, null);
        $c = ['bal' => fieldSign($r, 'accountBalance'), 'out' => fieldSign($r, 'accountOutstanding'), 'cr' => fieldSign($r, 'accountCredit'), 'any' => $nc > 0];
        line('  the --' . $what . ' client: accountBalance ' . $c['bal'] . ' · accountOutstanding ' . $c['out'] . ' · accountCredit ' . $c['cr']
            . ' · invoices still to pay at statuses 1-2 ' . ($na ? 'yes' : 'no') . ', at 2/3/6 ' . ($nb ? 'yes' : 'no') . ', at any status ' . ($nc ? 'yes' : 'no')
            . ' · a live service: ' . (isset($live[$id]) ? 'yes' : 'no'));
        if ($what === 'owes' && $c['out'] !== '+' && !$c['any']) { inconclusive('the --owes client shows nothing owed in uCRM (no outstanding figure, no invoice still to pay): name a client with a known unpaid invoice'); continue; }
        if ($what === 'credit' && $c['cr'] !== '+' && $c['bal'] === '0') { inconclusive('the --credit client shows no credit in uCRM: name a client in credit, or leave --credit out'); continue; }
        $ctl[$what] = $c;
    }
    if ($clients === null) { notRead('uCRM clients'); forOwner('N-AC1: NOT read (uCRM clients)'); return; }
    $m = count($acct);
    line('  clients with a live service: ' . count($live) . ' · read: ' . $m . ' (alone, as an account answer would read them: ' . $acctFrom['alone']
        . ' · from the list: ' . $acctFrom['list'] . ' · from the list after their own read failed: ' . $acctFrom['failed'] . ')');
    if ($acctFrom['failed'] > 0) partly($acctFrom['failed'] . ' client(s) could not be read alone');
    if ($acctFrom['alone'] > 0) line('  the three signs read alone, against the list\'s: ' . counts($acctSame));
    if ($m === 0) { inconclusive('no client with a live service'); forOwner('N-AC1: INCONCLUSIVE (no client with a live service)'); return; }
    $present = ['accountBalance' => 0, 'accountOutstanding' => 0, 'accountCredit' => 0];
    $combo = []; $a1 = []; $a2 = []; $a3 = []; $idn = [];
    foreach ($acct as $id => $c) {
        foreach (array_keys($present) as $k) if (array_key_exists($k, $c)) $present[$k]++;
        $b = fieldSign($c, 'accountBalance'); $o = fieldSign($c, 'accountOutstanding'); $cr = fieldSign($c, 'accountCredit');
        [$nc] = unpaidOf($invByClient[$id] ?? [], null);
        bump($combo, 'balance ' . $b . ' · outstanding ' . $o . ' · credit ' . $cr . ' · an invoice still to pay ' . ($nc > 0 ? 'yes' : 'no'));
        if ($o === '+') bump($a1, $b);
        if ($cr === '+' && $o !== '+') bump($a2, $b);
        if ($nc > 0) bump($a3, $b);
        $bn = num($c['accountBalance'] ?? null); $on = num($c['accountOutstanding'] ?? null); $cn = num($c['accountCredit'] ?? null);
        if ($bn === null || $on === null || $cn === null) bump($idn, 'a field missing or not a number');
        elseif (abs($on) <= EPS && abs($cn) <= EPS) bump($idn, 'outstanding and credit both 0');
        elseif (abs($bn - ($cn - $on)) <= 0.01) bump($idn, 'balance = credit − outstanding');
        elseif (abs($bn - ($on - $cn)) <= 0.01) bump($idn, 'balance = outstanding − credit');
        else bump($idn, 'neither');
    }
    line('  present: accountBalance ' . $present['accountBalance'] . ' · accountOutstanding ' . $present['accountOutstanding'] . ' · accountCredit ' . $present['accountCredit'] . ' (of ' . $m . ')');
    line('  balance · outstanding · credit · an invoice of any status still to pay | clients');
    ksort($combo);
    foreach ($combo as $k => $n) line('    ' . $k . ' | ' . $n);
    line('  the balance against the other two: ' . counts($idn));
    line('  where accountOutstanding is + (' . array_sum($a1) . '): accountBalance ' . counts($a1));
    line('  where accountCredit is + and nothing is outstanding (' . array_sum($a2) . '): accountBalance ' . counts($a2));
    line('  where an invoice of any status is still to pay (' . array_sum($a3) . '): accountBalance ' . counts($a3));
    $neg = ($a1[MINUS] ?? 0) + ($a2['+'] ?? 0); $pos = ($a1['+'] ?? 0) + ($a2[MINUS] ?? 0);
    foreach ($ctl as $what => $c) {
        if ($c['bal'] === ($what === 'owes' ? MINUS : '+')) $neg++;
        elseif ($c['bal'] === ($what === 'owes' ? '+' : MINUS)) $pos++;
    }
    line('  the evidence (each client above once, each owner\'s client once more): negative means owes ' . $neg . ' · positive means owes ' . $pos);
    if ($neg === 0 && $pos === 0) {
        inconclusive('nobody owes and nobody is in credit here, and no owner\'s client settles it: run again with --owes <a client with a known unpaid invoice>');
        forOwner('N-AC1: INCONCLUSIVE — run again with --owes'); return;
    }
    if ($neg > 0 && $pos > 0) { line('  RESULT: the evidence DISAGREES — not settled (see the rows above)'); forOwner('N-AC1: NOT settled — the evidence disagrees (negative ' . $neg . ', positive ' . $pos . ')'); return; }
    $v = $neg > 0 ? 'NEGATIVE' : 'POSITIVE';
    $r = 'a ' . $v . ' accountBalance means the client owes; ' . ($v === 'NEGATIVE' ? 'positive' : 'negative') . ' is credit';
    $f = $v === 'NEGATIVE' ? 'the assistant\'s ACCOUNT block, getAccount and CustomerDataTools (positive read as owed) state it BACKWARDS (F-AC1)'
                           : 'webhook.php:449, cron_wallet_sync.php and api_retailer.php (positive read as credit) read it backwards; the assistant\'s path reads it as uCRM does';
    // round 1, D11 (root docs/82:1177): the owing case's direction is already known, so --owes confirms it; --credit reads the credit case.
    // Round 2, V1: the --owes client is taken whenever uCRM shows it owing, whatever its balance; a balance of 0, absent, null or
    // not a number adds to neither count above, so it confirms only when its own balance carries the sign found
    $oc = isset($ctl['owes']) && $ctl['owes']['bal'] === ($v === 'NEGATIVE' ? MINUS : '+');
    $ob = isset($ctl['owes']) ? 'its balance reads ' . $ctl['owes']['bal'] : '';
    line('  RESULT: ' . $r . ' — ' . ($oc ? 'the --owes client confirms the owing case' : ($ob !== '' ? 'the --owes client\'s balance reads ' . $ctl['owes']['bal'] . ': it confirms nothing' : 'no --owes client confirms the owing case')) . '; '
        . (isset($ctl['credit']) ? 'the --credit client reads the credit case' : 'no --credit client reads the credit case'));
    line('  so ' . $f);
    forOwner('N-AC1: ' . $r . ' (' . max($neg, $pos) . ' piece(s) of evidence, none against, ' . ($oc ? 'the --owes client among them' : 'WITHOUT the --owes client' . ($ob !== '' ? ': ' . $ob : ''))
        . '); ' . $f . '; accountCredit present on ' . $present['accountCredit'] . ' of ' . $m);
});

// ── N-AC2 ──
head('N-AC2 — the invoice status numbers in use (every invoice uCRM lists)');
section(function () use ($crmOk, $invoices, $unpaidListed, $part, $invByClient, $owesId, $now) {
    if (!$crmOk) { notRead('uCRM is not configured for the plugin'); forOwner('N-AC2: NOT read'); return; }
    if ($invoices === null) { notRead('uCRM invoices'); forOwner('N-AC2: NOT read'); return; }
    if (count($invoices) === 0) { inconclusive('uCRM lists no invoice at all ([] and {} decode alike)'); forOwner('N-AC2: INCONCLUSIVE (no invoice)'); return; }
    $shape = function (array $iv): string {
        $a = num($iv['amountToPay'] ?? null); $t = num($iv['total'] ?? null); $p = num($iv['amountPaid'] ?? null);
        if ($a === null || $t === null) return 'other';
        if ($t <= EPS) return 'no total';
        if ($a <= EPS) return 'paid';
        if (abs($a - $t) <= EPS && ($p === null || $p <= EPS)) return 'nothing paid';
        if ($a < $t - EPS) return 'partly';
        return 'other';
    };
    $by = [];
    foreach ($invoices as $iv) {
        $st = codeOf($iv); $k = $st === null ? 'none' : (string)$st; $s = $shape($iv);
        if (!isset($by[$k])) $by[$k] = [];
        bump($by[$k], 'n'); bump($by[$k], $s);
        $due = ts($iv['dueDate'] ?? null);
        if (($s === 'nothing paid' || $s === 'partly') && $due !== null && $due < $now) bump($by[$k], 'past');
    }
    ksort($by, SORT_NATURAL);
    line('  ' . count($invoices) . ' invoices read' . ($part['invoices'] ? ' (only in part: see above)' : ''));
    line('  status | invoices | nothing paid | partly paid | paid in full | no total | other | still to pay and past due');
    foreach ($by as $k => $c) line(sprintf('  %s | %d | %d | %d | %d | %d | %d | %d', $k, $c['n'] ?? 0, $c['nothing paid'] ?? 0, $c['partly'] ?? 0, $c['paid'] ?? 0, $c['no total'] ?? 0, $c['other'] ?? 0, $c['past'] ?? 0));
    $fit = function (array $pred) use ($by): array {
        $x = 0; $y = 0;
        foreach ($pred as $st => $want) { $c = $by[(string)$st] ?? []; $y += $c['n'] ?? 0; foreach ((array)$want as $w) $x += $c[$w] ?? 0; }
        return [$x, $y];
    };
    [$xa, $ya] = $fit([1 => 'nothing paid', 2 => 'partly', 3 => 'paid']);
    [$xb, $yb] = $fit([2 => 'nothing paid', 3 => 'partly', 4 => 'paid', 6 => ['nothing paid', 'partly']]);
    line('  the 0-4 numbering (1 unpaid, 2 partly paid, 3 paid) fits ' . $xa . ' of the ' . $ya . ' invoices at those statuses');
    line('  the 1-6 numbering (2 unpaid, 3 partly paid, 4 paid, 6 overdue) fits ' . $xb . ' of the ' . $yb . ' invoices at those statuses');
    $filter = 'NOT read';
    if ($unpaidListed === null) notRead('the list asked for with statuses[]=1&statuses[]=2');
    else {
        $fb = []; foreach ($unpaidListed as $iv) bump($fb, ($k = codeOf($iv)) === null ? 'none' : (string)$k);
        $only = array_diff(array_map('strval', array_keys($fb)), ['1', '2']) === [];
        $want = ($by['1']['n'] ?? 0) + ($by['2']['n'] ?? 0);
        $filter = $only && count($unpaidListed) === $want ? 'honoured' : ($only ? 'statuses 1 and 2 only, but ' . count($unpaidListed) . ' of the ' . $want . ' the full list holds' : 'NOT honoured: other statuses came back');
        line('  uCRM\'s filter statuses[]=1&statuses[]=2 (the reminders\' and the pause message\'s read) returned ' . count($unpaidListed) . ' · by status: ' . counts($fb) . ' — ' . $filter);
    }
    if ($owesId > 0) {
        $oc = []; foreach ($invByClient[$owesId] ?? [] as $iv) { $s = $shape($iv); if ($s === 'nothing paid' || $s === 'partly') bump($oc, ($k = codeOf($iv)) === null ? 'none' : (string)$k); }
        line('  the --owes client\'s invoices still to pay, by status: ' . counts($oc));
    }
    if ($ya === 0 && $yb === 0) { inconclusive('no invoice at a status either numbering predicts'); forOwner('N-AC2: INCONCLUSIVE (no invoice at 1-4 or 6)'); return; }
    $aAll = $ya > 0 && $xa === $ya; $bAll = $yb > 0 && $xb === $yb;
    if ($aAll && !$bAll) $r = 'the 0-4 numbering holds (1 unpaid, 2 partly paid, 3 paid); CustomerAccountService\'s 1-6 map is wrong (F-AC2)';
    elseif ($bAll && !$aAll) $r = 'the 1-6 numbering holds; every reader that asks for statuses 1 and 2 as unpaid is wrong';
    elseif ($aAll && $bAll) $r = 'both numberings fit what is here: NOT settled';
    else $r = 'neither numbering fits every invoice: NOT settled (see the table)';
    line('  RESULT: ' . $r);
    forOwner('N-AC2: ' . $r . '; uCRM\'s statuses[] filter ' . $filter);
});

// ── N-AC3 ──
head('N-AC3 — what a limit=1 read returns first: invoices?clientId= and payments?clientId= (the newest, the oldest, or neither)');
section(function () use ($crmOk, $crm, $live, $owesId) {
    if (!$crmOk) { notRead('uCRM is not configured for the plugin'); forOwner('N-AC3: NOT read'); return; }
    $variants = ['no order' => '', 'direction=DESC' => '&direction=DESC', 'order=createdDate&direction=DESC' => '&order=createdDate&direction=DESC'];
    $out = [];
    foreach (['invoices', 'payments'] as $kind) {
        $cands = array_keys($live);
        if ($owesId > 0) array_unshift($cands, $owesId);
        $cands = array_values(array_unique($cands));
        $sampled = 0; $looked = 0; $failed = 0; $tally = array_fill_keys(array_keys($variants), []);
        foreach ($cands as $cid) {
            if ($sampled >= 5 || $looked >= 40) break;
            $looked++;
            [$rows] = pages($crm, $kind . '?clientId=' . $cid, 500, 4);
            if ($rows === null) { $failed++; continue; }
            $t = [];
            foreach ($rows as $r) { $x = ts($r['createdDate'] ?? null); if (idOf($r) > 0 && $x !== null && (int)($r['clientId'] ?? 0) === $cid) $t[idOf($r)] = $x; }
            if (count($t) < 2 || max($t) === min($t)) continue;
            $sampled++;
            foreach ($variants as $label => $q) {
                $one = $crm->get($kind . '?clientId=' . $cid . '&limit=1' . $q);
                if ($one === null || !isList($one)) { bump($tally[$label], 'failed'); continue; }
                if ($one === []) { bump($tally[$label], 'none'); continue; }
                if (!is_array($one[0]) || (int)($one[0]['clientId'] ?? 0) !== $cid) { bump($tally[$label], 'not this client\'s'); continue; }
                $x = $t[idOf($one[0])] ?? null;
                bump($tally[$label], $x === null ? 'neither' : ($x === max($t) ? 'newest' : ($x === min($t) ? 'oldest' : 'neither')));
            }
        }
        line('  ' . $kind . ': ' . $sampled . ' client(s) sampled (two or more ' . $kind . ' on different days; the --owes client first when given)' . ($failed ? ' · lists that could not be read: ' . $failed : ''));
        if ($sampled === 0 && $failed > 0 && $failed === $looked) { notRead('uCRM ' . $kind . ': no client\'s list could be read'); $out[$kind] = 'NOT read'; continue; }
        foreach ($variants as $label => $q) line('    ' . $label . ' | ' . counts($tally[$label]));
        if ($failed > 0) partly($failed . ' client(s)\' ' . $kind . ' could not be read');
        if ($sampled === 0) { inconclusive('no client with two or more ' . $kind . ' on different days'); $out[$kind] = 'INCONCLUSIVE'; continue; }
        $say = function (array $c) use ($sampled): string { foreach (['newest', 'oldest'] as $w) if (($c[$w] ?? 0) === $sampled) return 'the ' . strtoupper($w) . ' first'; return 'no single order'; };
        $out[$kind] = 'with no order ' . $say($tally['no order']) . '; with direction=DESC ' . $say($tally['direction=DESC']) . '; with order=createdDate&direction=DESC ' . $say($tally['order=createdDate&direction=DESC']);
        line('  RESULT: ' . $kind . ' — ' . $out[$kind]);
    }
    forOwner('N-AC3: invoices — ' . ($out['invoices'] ?? 'NOT read') . ' · payments — ' . ($out['payments'] ?? 'NOT read'));
});

// ── N-AC4 ──
head('N-AC4 — the service status codes, and what a live service carries (key names and types, never a value)');
section(function () use ($crmOk, $services, $hidden, $probeFail, $now) {
    if (!$crmOk) { notRead('uCRM is not configured for the plugin'); forOwner('N-AC4: NOT read'); return; }
    if ($services === null) { notRead('uCRM services'); forOwner('N-AC4: NOT read'); return; }
    if (count($services) === 0) { inconclusive('uCRM lists no service ([] and {} decode alike)'); forOwner('N-AC4: INCONCLUSIVE (no service)'); return; }
    $by = []; $byN = [];
    foreach ($services as $s) { $k = codeOf($s); $k = $k === null ? 'none' : (string)$k; if (!isset($by[$k])) $by[$k] = []; $by[$k][(int)($s['clientId'] ?? 0)] = true; bump($byN, $k); }
    ksort($by, SORT_NATURAL);
    line('  ' . count($services) . ' services read · code | services | clients');
    foreach ($by as $k => $c) line(sprintf('  %s | %d | %d', $k, $byN[$k], count($c)));
    if ($hidden !== []) { $h = []; foreach ($hidden as $k => $n) $h[] = 'code ' . $k . ' (' . $n . ')'; line('  NOTE: the full list left out ' . implode(', ', $h) . ' — read with statuses[] and counted above'); }
    else line('  asked for each code 0-9 the full list did not show: none exists' . ($probeFail ? ' (' . $probeFail . ' code(s) could not be asked)' : ''));
    if ($probeFail > 0) partly($probeFail . ' code(s) could not be asked for');
    $c3 = isset($byN[3]) ? 'PRESENT (' . $byN[3] . ')' : 'ABSENT';
    $liveSvc = array_values(array_filter($services, fn($s) => in_array(codeOf($s), LIVE, true)));
    if ($liveSvc === []) { inconclusive('no service at code 1 or 3: no live service to read'); forOwner('N-AC4: services by code ' . counts($byN) . '; code 3 ' . $c3 . '; no live service'); return; }
    usort($liveSvc, fn($a, $b) => idOf($a) <=> idOf($b));
    $one = $liveSvc[0]; $types = []; $odd = 0;
    foreach ($one as $k => $v) { if (!keyOk($k)) { $odd++; continue; } $types[] = $k . ' ' . typeOf($v); }
    line('  the keys of one live service (the lowest id, at code ' . codeOf($one) . '), each with its type: ' . implode(' · ', $types) . ($odd ? ' · and ' . $odd . ' key(s) with other names' : ''));
    $kc = [];
    foreach ($liveSvc as $s) foreach ($s as $k => $v) {
        if (!keyOk($k) || !preg_match('/price|date|from$|to$|suspen|stop|prepaid|postpon|period|invoic/i', $k)) continue;
        if (!isset($kc[$k])) $kc[$k] = [0, 0, 0];
        $kc[$k][0]++; if ($v !== null && $v !== '' && $v !== []) $kc[$k][1]++; if ($v === true) $kc[$k][2]++;
    }
    ksort($kc);
    line('  over the ' . count($liveSvc) . ' live service(s), the price, date, period, invoicing, suspension and prepaid keys — key | present | set | true:');
    foreach ($kc as $k => [$p, $st, $t]) line('    ' . $k . ' | ' . $p . ' | ' . $st . ' | ' . $t);
    $eq = [0, 0]; $ind = 0; $to = [];
    foreach ($liveSvc as $s) {
        $p = num($s['price'] ?? null); $tp = num($s['totalPrice'] ?? null);
        if ($p !== null && $tp !== null) $eq[abs($p - $tp) <= 0.01 ? 0 : 1]++;
        if (($s['hasIndividualPrice'] ?? null) === true) $ind++;
        $t = ts($s['activeTo'] ?? null);
        bump($to, $t === null ? 'empty' : ($t < $now - 86400 ? 'past' : 'today or later'));
    }
    line('  totalPrice equals price: ' . $eq[0] . ' · differs: ' . $eq[1] . ' · hasIndividualPrice true: ' . $ind . ' · activeTo ' . counts($to));
    forOwner('N-AC4: services by code ' . counts($byN) . '; code 3 ' . $c3 . '; on live services totalPrice differs from price on ' . $eq[1] . ' of ' . array_sum($eq)
        . ', hasIndividualPrice true on ' . $ind . ', activeTo ' . counts($to));
});

// ── N-AC5 ──
head('N-AC5 — numbers on more than one client, and customers who write from a number that is not their billing number');
section(function () use ($crmOk, $crm, $clients, $byClient, $live, $part, $bk, $bookNote, $has, $cols) {
    if (!$crmOk || $clients === null) { notRead($crmOk ? 'uCRM clients' : 'uCRM is not configured for the plugin'); forOwner('N-AC5: NOT read'); return; }
    if (count($byClient) === 0) { inconclusive('uCRM lists no client ([] and {} decode alike)'); forOwner('N-AC5: INCONCLUSIVE (no client)'); return; }
    if ($part['clients']) partly('uCRM\'s client list was read only in part: a number another client holds may be missed');
    $bySig = []; $perClient = []; $pa = ['contacts' => 0, 'clients' => [], 'only' => 0, 'billing' => 0];
    foreach ($byClient as $cid => $c) {
        $E = phoneEntries($c); $sigs = [];
        foreach ($E as [$raw, $where]) { $s = CustomerIdentity::significant($raw); if ($s === null) continue; $bySig[$s][] = [$cid, $raw, $where]; $sigs[$s] = true; }
        $perClient[$cid] = count($sigs);
        foreach ((is_array($c['contacts'] ?? null) ? $c['contacts'] : []) as $ct) {
            if (!is_array($ct) || !is_array($ct['phones'] ?? null) || $ct['phones'] === []) continue;
            $pa['contacts']++; $pa['clients'][$cid] = true;
            foreach ($ct['phones'] as $p) {
                $v = is_array($p) && is_scalar($p['number'] ?? null) ? trim((string)$p['number']) : '';
                if ($v === '') continue;
                $elsewhere = false;
                foreach ($E as [$raw, $where]) if ($where !== 'contact phones[]' && CustomerIdentity::same($raw, $v)) $elsewhere = true;
                if (!$elsewhere) $pa['only']++;
            }
        }
        $bc = billingContact($c);
        if ($bc !== null && empty($bc['phone'])) $pa['billing']++;
    }
    // every client that holds a number, under any key: client id => [where => true]
    $holders = function (string $phone) use (&$bySig): array {
        $out = []; $s = CustomerIdentity::significant($phone);
        if ($s === null) return $out;
        foreach ($bySig[$s] ?? [] as [$cid, $raw, $where]) if (CustomerIdentity::same($raw, $phone)) $out[$cid][$where] = true;
        return $out;
    };
    $shared = 0; $involved = [];
    foreach ($bySig as $L) {
        $cl = [];
        foreach ($L as $i => [$ci, $ri]) foreach ($L as $j => [$cj, $rj]) if ($j > $i && $ci !== $cj && CustomerIdentity::same($ri, $rj)) { $cl[$ci] = true; $cl[$cj] = true; }
        if ($cl !== []) { $shared++; $involved += $cl; }
    }
    $liveIds = array_values(array_filter(array_keys($live), fn($id) => isset($byClient[$id])));
    $dist = function (array $ids) use ($perClient): string { $d = []; foreach ($ids as $id) { $n = $perClient[$id] ?? 0; bump($d, $n >= 3 ? '3 or more' : (string)$n); } return counts($d); };
    $liveInv = count(array_intersect_key($involved, array_flip($liveIds)));
    line('  clients read: ' . count($byClient) . ' · with a live service: ' . count($liveIds));
    line('  distinct numbers per client (9 digits or more, every key) — every client: ' . $dist(array_keys($byClient)) . ' · with a live service: ' . $dist($liveIds));
    line('  contacts[].phones[] in use: ' . $pa['contacts'] . ' contact(s) of ' . count($pa['clients']) . ' client(s) · numbers found only there: ' . $pa['only'] . ' · billing numbers taken from it: ' . $pa['billing']);
    line('  numbers on two or more clients (CustomerIdentity::same, any key): ' . $shared . ' — clients involved: ' . count($involved) . ', of them with a live service: ' . $liveInv);
    $bShared = ['as their billing number' => 0, 'on another key' => 0]; $noBill = 0; $diff = ['differ' => 0, 'the pause message has none' => 0]; $flag = [];
    $eligible = [];   // live client => true: its billing number no other client holds
    foreach ($liveIds as $cid) {
        $c = $byClient[$cid]; $b = billingNumber($c);
        if (CustomerIdentity::significant($b) === null) { $noBill++; continue; }
        $others = $holders($b); unset($others[$cid]);
        if ($others === []) $eligible[$cid] = true;
        else {
            $asBill = false;
            foreach (array_keys($others) as $o) if (CustomerIdentity::same(billingNumber($byClient[$o]), $b)) $asBill = true;
            $bShared[$asBill ? 'as their billing number' : 'on another key']++;
        }
        $p = pauseNumber($c);
        if ($p === '') $diff['the pause message has none']++;
        elseif (!CustomerIdentity::same($p, $b)) $diff['differ']++;
        $bc = billingContact($c);
        bump($flag, is_array($bc) && array_key_exists('isBilling', $bc) ? ($bc['isBilling'] === true ? 'true' : 'not true') : 'no such key');
    }
    line('  live-service clients with no billing number (no contact with a phone): ' . $noBill);
    line('  live-service clients whose billing number another client also holds: ' . array_sum($bShared) . ' (' . counts($bShared) . ')');
    line('  the reminders\' number and the pause message\'s: ' . counts($diff) . ' — of ' . (count($liveIds) - $noBill));
    line('  the billing number\'s contact, uCRM\'s isBilling flag: ' . counts($flag));
    $res = [];
    $sample = array_key_first($eligible);
    if ($sample === null) line('  uCRM\'s search: not asked (no live-service client whose billing number no other client holds)');
    else foreach (['phone', 'search'] as $w) {
        $sig = (string)CustomerIdentity::significant(billingNumber($byClient[$sample]));
        $rows = $crm->get('clients?' . $w . '=' . $sig . '&limit=25');
        if ($rows === null || !isList($rows)) { notRead('uCRM\'s clients?' . $w . '=: ' . ($rows === null ? $crm->why : 'a JSON object, not a list')); $res[$w] = 'NOT read'; continue; }
        $hold = 0; $self = false;
        foreach ($rows as $r) {
            if (!is_array($r)) continue;
            $h = false; foreach (phoneEntries($r) as [$raw]) if (CustomerIdentity::same($raw, $sig)) $h = true;
            if ($h) $hold++;
            if (idOf($r) === $sample) $self = true;
        }
        $n = count($rows);
        $res[$w] = $n === 0 ? 'finds nothing' : ($hold === $n ? 'filters on the number' : 'does NOT filter on the number (' . ($n - $hold) . ' of ' . $n . ' rows do not hold it)');
        line('  uCRM\'s clients?' . $w . '= on one live-service client\'s billing number: ' . $n . ' row(s), the client among them: ' . ($self ? 'yes' : 'no') . ' — ' . $res[$w]);
    }
    $wrote = null;
    if ($bk === null) notRead('the book: ' . $bookNote);
    elseif (!$has('wa_conversations') || !$has('wa_messages')) notRead('the book has no wa_conversations or wa_messages table');
    else {
        $link = in_array('crm_link_method', $cols('wa_conversations'), true) ? 'c.crm_link_method' : 'NULL';
        $rows = $bk->query("SELECT c.id, c.phone, c.crm_client_id, {$link} AS how FROM wa_conversations c
                             WHERE EXISTS (SELECT 1 FROM wa_messages m WHERE m.conversation_id = c.id AND m.direction = 'in' AND m.created_at >= datetime('now', '-90 days'))")->fetchAll(PDO::FETCH_ASSOC);
        $cls = ['billing' => 0, 'billing, live' => 0, 'other key' => 0, 'other key, live' => 0, 'several' => 0, 'none' => 0]; $off = []; $w = [];
        foreach ($rows as $r) {
            $ph = (string)($r['phone'] ?? '');
            $h = $holders($ph);
            if ($h === []) $cls['none']++;
            elseif (count($h) > 1) $cls['several']++;
            else {
                $cid = (int)array_key_first($h); $isLive = isset($live[$cid]);
                $isBill = CustomerIdentity::same(billingNumber($byClient[$cid]), $ph);
                $cls[$isBill ? 'billing' : 'other key']++;
                if ($isLive) { $cls[($isBill ? 'billing' : 'other key') . ', live']++; $w[$cid][$isBill ? 'billing' : 'other'] = true; }
            }
            $lc = (int)($r['crm_client_id'] ?? 0);
            if ($lc > 0 && isset($live[$lc]) && !isset($h[$lc])) { bump($off, $r['how'] === null ? 'none' : word((string)$r['how'])); $w[$lc]['other'] = true; }
        }
        line('  WhatsApp chats with a customer message in the last 90 days (the book): ' . count($rows));
        line('    from the billing number of exactly one client, held by no other client: ' . $cls['billing'] . ' (a live service: ' . $cls['billing, live'] . ')');
        line('    from a number exactly one client holds, but not as its billing number: ' . $cls['other key'] . ' (a live service: ' . $cls['other key, live'] . ')');
        line('    from a number two or more clients hold: ' . $cls['several'] . ' · from a number no client holds: ' . $cls['none']);
        line('    linked to a live-service client, from a number that client does not hold: ' . array_sum($off) . ($off ? ' (by how they were linked: ' . counts($off) . ')' : ''));
        $other = count(array_filter($w, fn($x) => !empty($x['other'])));
        line('  live-service clients who wrote in 90 days: ' . count($w) . ' — only from their billing number ' . (count($w) - $other) . ' · also or only from another number ' . $other);
        if (count($rows) === 0) inconclusive('no chat with a customer message in 90 days');
        $wrote = [count($w), $other];
    }
    forOwner('N-AC5: numbers on two or more clients ' . $shared . ' (live-service clients involved ' . $liveInv . '); live-service clients whose billing number another client holds '
        . array_sum($bShared) . ', with no billing number ' . $noBill . ($wrote === null ? '; the chats NOT read' : '; of ' . $wrote[0] . ' live-service client(s) who wrote in 90 days, '
        . $wrote[1] . ' wrote from a number that is not their billing number') . '; clients?phone= ' . ($res['phone'] ?? 'not asked') . '; clients?search= ' . ($res['search'] ?? 'not asked'));
});

// ── N-AC6 ──
head('N-AC6 — the search index (client_search_index) against uCRM\'s client list');
section(function () use ($clients, $byClient, $live, $part, $bk, $bookNote, $has, $cols) {
    if ($bk === null) { notRead('the book: ' . $bookNote); forOwner('N-AC6: NOT read'); return; }
    if (!$has('client_search_index')) { notRead('the book has no client_search_index table'); forOwner('N-AC6: NOT read'); return; }
    $arch = in_array('is_archived', $cols('client_search_index'), true) ? 'is_archived' : 'NULL';
    $idx = []; $flag = [];
    foreach ($bk->query("SELECT id, phone, {$arch} AS a FROM client_search_index")->fetchAll(PDO::FETCH_ASSOC) as $r) {
        $idx[(int)$r['id']] = (string)$r['phone'];
        bump($flag, $r['a'] === null ? 'not yet synced' : ((int)$r['a'] === 1 ? 'archived' : 'not archived'));
    }
    line('  index rows: ' . count($idx) . ' · is_archived: ' . counts($flag));
    if ($clients === null) { notRead('uCRM clients: nothing to compare the index with'); forOwner('N-AC6: index rows ' . count($idx) . '; uCRM NOT read'); return; }
    $archived = 0; $archIn = 0;
    foreach ($byClient as $id => $c) if (($c['isArchived'] ?? null) === true) { $archived++; if (isset($idx[$id])) $archIn++; }
    $notU = count(array_diff_key($idx, $byClient)); $notI = array_diff_key($byClient, $idx); $notILive = count(array_intersect_key($notI, $live));
    $stale = 0; $emptyIdx = 0;
    foreach (array_intersect_key($byClient, $live) as $id => $c) {
        if (!isset($idx[$id])) continue;
        $want = indexNumber($c);
        if ($want === '') continue;
        if (trim($idx[$id]) === '') $emptyIdx++;
        elseif (!CustomerIdentity::same($want, $idx[$id])) $stale++;
    }
    line('  uCRM clients: ' . count($byClient) . ' (archived: ' . $archived . ', of them in the index: ' . $archIn . ')' . ($part['clients'] ? ' — the list was read only in part' : ''));
    line('  in the index, not in uCRM\'s list: ' . $notU . ' · in uCRM\'s list, not in the index: ' . count($notI) . ' (a live service: ' . $notILive . ')');
    line('  live-service clients whose index phone is not the number the index would take today: ' . $stale . ' · whose index phone is empty though they have one: ' . $emptyIdx);
    if (count($idx) === 0) inconclusive('the index is empty');
    forOwner('N-AC6: index rows ' . count($idx) . ', uCRM clients ' . count($byClient) . '; missing from the index ' . count($notI) . ' (a live service ' . $notILive
        . '); live-service rows out of date ' . ($stale + $emptyIdx) . '; archived clients in the index ' . $archIn);
});

// ── N-AC7 ──
head('N-AC7 — the billing model, and uCRM\'s own suspension, reactivation and late-fee settings');
section(function () use ($crmOk, $crm, $config, $data, $have, $unreadSettings, $services) {
    if ($unreadSettings !== []) notRead('the settings: ' . implode(', ', $unreadSettings) . ' cannot be read by the book\'s owner, so the billing model below may be wrong');
    $bm = $config['billing_model'] ?? null;
    $bmShown = $bm === null ? 'absent' : (!is_string($bm) ? 'not text' : (trim($bm) === '' ? 'empty' : (in_array(strtolower(trim($bm)), ['prepaid', 'postpaid'], true) ? strtolower(trim($bm)) : 'another value')));
    $eff = 'not read'; $wording = 'not read';
    if ($have['InvoiceReminders']) {
        try { $GLOBALS['dataDir'] = $data; $eff = InvoiceReminders::prepaid($config) ? 'prepaid' : 'postpaid'; } catch (Throwable $e) { $eff = 'unreadable'; }
        if ($have['NotifyGate']) { try { $wording = NotifyGate::applies(NotifyGate::REMINDERS, $config, $data) && $eff === 'prepaid' ? 'yes' : 'no'; } catch (Throwable $e) { $wording = 'unreadable'; } }
    }
    line('  billing_model: ' . $bmShown . ' · as the plugin reads it (OverdueDunningHelpers): ' . $eff . ' · the prepaid pause wording ("no reconnection fee") applies: ' . $wording);
    $set = [];
    if (!$crmOk) notRead('uCRM is not configured for the plugin');
    else foreach (['billing', 'suspend', 'options'] as $ep) {
        $r = $crm->get($ep);
        if ($r === null) { line('  uCRM ' . $ep . ': no such reading (' . $crm->why . ')'); $set[$ep] = 'none (' . $crm->why . ')'; continue; }
        $pairs = [];
        if (isList($r)) { foreach ($r as $x) if (is_array($x)) { $k = $x['code'] ?? ($x['key'] ?? ($x['name'] ?? null)); if (is_string($k) && array_key_exists('value', $x)) $pairs[] = [$k, $x['value']]; } }
        else foreach ($r as $k => $v) $pairs[] = [$k, $v];
        $hits = [];
        foreach ($pairs as [$k, $v]) {
            if (!keyOk($k) || !preg_match('/suspen|late|fee|reactiv|stop|overdue|postpon|grace|delay|block|reconnect/i', $k)) continue;
            $hits[] = $k . ' ' . (is_bool($v) ? ($v ? 'true' : 'false') : (is_int($v) && $v >= 0 && $v <= 3650 ? (string)$v : (is_string($v) && preg_match('/^(0|[1-9][0-9]{0,3})$/', $v) ? $v : typeOf($v))));
        }
        line('  uCRM ' . $ep . ': ' . ($r === [] ? 'an empty answer ([] and {} decode alike)' : (isList($r) ? 'a list of ' . count($r) : 'an object of ' . count($r) . ' key(s)'))
            . ' · keys about suspension, reactivation or fees: ' . ($hits === [] ? 'none' : implode(' · ', $hits)));
        $set[$ep] = $hits === [] ? 'nothing about suspension or fees' : implode(' · ', $hits);
    }
    $pp = [0, 0, 0];
    foreach ($services ?? [] as $s) if (in_array(codeOf($s), LIVE, true)) { $pp[0]++; if (array_key_exists('prepaid', $s)) { $pp[1]++; if ($s['prepaid'] === true) $pp[2]++; } }
    if ($services !== null) line('  live services with a prepaid flag of their own: ' . $pp[1] . ' of ' . $pp[0] . ($pp[1] ? ', true on ' . $pp[2] : ''));
    [$L, $why] = readJsonFile($data . '/webhook_log.json');
    $ev = null;
    if ($L === null) line('  the webhook log: ' . $why);
    else {
        $ev = []; $old = null; $new = null;
        foreach ($L as $e) {
            if (!is_array($e)) continue;
            $t = ts($e['received_at'] ?? null);
            if ($t !== null) { $old = $old === null ? $t : min($old, $t); $new = $new === null ? $t : max($new, $t); }
            if (!preg_match('/^Received UCRM webhook: ([A-Za-z._]{1,40})$/', (string)($e['message'] ?? ''), $m)) continue;
            $n = in_array($m[1], EVENTS, true) ? $m[1] : (string)preg_replace('/^([a-z]+)_/', '$1.', strtolower($m[1]));
            bump($ev, in_array($n, EVENTS, true) ? $n : 'other');
        }
        $days = $old === null ? 0 : (int)ceil(($new - $old) / 86400);
        line('  the webhook log (it keeps the newest 300 entries): ' . count($L) . ' entries over ' . $days . ' day(s) · uCRM events received: ' . counts($ev));
    }
    forOwner('N-AC7: billing_model ' . $bmShown . ' (the plugin reads ' . $eff . '); uCRM billing: ' . ($set['billing'] ?? 'NOT read') . '; suspend: ' . ($set['suspend'] ?? 'NOT read')
        . '; options: ' . ($set['options'] ?? 'NOT read') . ($ev === null ? '; the webhook log NOT read' : '; in the webhook log service.suspend ' . ($ev['service.suspend'] ?? 0)
        . ', service.suspend_cancel ' . ($ev['service.suspend_cancel'] ?? 0) . ', service.activate ' . ($ev['service.activate'] ?? 0) . ', payment.add ' . ($ev['payment.add'] ?? 0)));
});

// ── N-AC8 ──
head('N-AC8 — any reconnection or late fee: uCRM products, and invoice lines of the last 90 days (counts by pattern, never a label)');
section(function () use ($crmOk, $crm, $invoices, $now) {
    if (!$crmOk) { notRead('uCRM is not configured for the plugin'); forOwner('N-AC8: NOT read'); return; }
    [$prods, $note, $p] = pages($crm, 'products', 200, 50);
    $pc = [];
    if ($prods === null) notRead('uCRM products: ' . $note);
    else {
        if ($p) partly('uCRM products: ' . $note);
        foreach ($prods as $x) foreach (FEES as $w => $re) if (preg_match($re, is_scalar($x['name'] ?? null) ? (string)$x['name'] : '')) bump($pc, $w);
        line('  products: ' . count($prods) . ' read · named like a fee: ' . counts($pc));
    }
    if ($invoices === null) { notRead('uCRM invoices'); forOwner('N-AC8: invoices NOT read' . ($prods === null ? '' : '; products named like a fee ' . counts($pc))); return; }
    $in = 0; $lines = 0; $lc = []; $ic = []; $nodate = 0;
    foreach ($invoices as $iv) {
        $t = ts($iv['createdDate'] ?? null);
        if ($t === null) { $nodate++; continue; }
        if ($t < $now - 90 * 86400) continue;
        $in++; $hit = [];
        foreach ((isList($iv['items'] ?? null) ? $iv['items'] : []) as $it) {
            if (!is_array($it)) continue;
            $lines++;
            foreach (FEES as $w => $re) if (preg_match($re, is_scalar($it['label'] ?? null) ? (string)$it['label'] : '')) { bump($lc, $w); $hit[$w] = true; }
        }
        foreach (array_keys($hit) as $w) bump($ic, $w);
    }
    line('  invoices of the last 90 days: ' . $in . ' · their lines: ' . $lines . ($nodate ? ' · invoices with no readable date, skipped: ' . $nodate : ''));
    line('  lines named like a fee: ' . counts($lc) . ' · invoices carrying one: ' . counts($ic));
    if ($nodate > 0) partly($nodate . ' invoice(s) had no readable date');
    if ($in === 0) inconclusive('no invoice in the last 90 days');
    elseif ($lines === 0) inconclusive('the invoices listed carry no lines');
    forOwner('N-AC8: ' . ($pc === [] && $lc === [] ? 'no product' . ($prods === null ? ' (products NOT read)' : '') . ' and no invoice line of 90 days is named like a reconnection, late, penalty or restore fee'
        : 'named like a fee — products ' . counts($pc) . '; lines of 90 days ' . counts($lc)));
});

// ── N-AC15 ──
head('N-AC15 — what a paused customer looks like: the kit blocks (sl_suspension_state), and the clients with an invoice past due');
section(function () use ($crmOk, $bk, $bookNote, $has, $services, $svcByClient, $invoices, $invByClient, $now) {
    $codes = function (int $cid) use ($svcByClient): array { $s = []; foreach ($svcByClient[$cid] ?? [] as $x) { $k = codeOf($x); $s[$k === null ? '?' : (string)$k] = true; } ksort($s); return array_map('strval', array_keys($s)); };
    $label = fn(array $set) => $set === [] ? 'no service' : 'codes ' . implode('+', $set);
    $kb = 'NOT read';
    if ($bk === null) notRead('the book: ' . $bookNote);
    elseif (!$has('sl_suspension_state')) { line('  the book has no sl_suspension_state table (no kit was ever blocked here)'); $kb = 'no table'; }
    else {
        $st = []; $cl = [];
        foreach ($bk->query('SELECT client_id, state FROM sl_suspension_state') as $r) { bump($st, word((string)$r['state'])); $cl[(int)$r['client_id']] = true; }
        $kb = array_sum($st) . ' row(s)' . ($st ? ' (' . counts($st) . ')' : '');
        line('  kit-block rows: ' . $kb . ' · clients: ' . count($cl));
        if ($services === null) notRead('uCRM services: the blocked clients\' services cannot be read');
        elseif ($cl !== []) { $mix = []; foreach (array_keys($cl) as $cid) bump($mix, $label($codes($cid))); line('  the blocked clients\' uCRM services: ' . counts($mix)); $kb .= ', their services ' . counts($mix); }
    }
    if (!$crmOk || $invoices === null || $services === null) { notRead('uCRM invoices or services'); forOwner('N-AC15: kit blocks ' . $kb . '; uCRM NOT read'); return; }
    $tab = []; $n = 0; $stillOn = 0;
    foreach ($invByClient as $cid => $inv) {
        $worst = null;
        foreach ($inv as $iv) { $a = num($iv['amountToPay'] ?? null); $d = ts($iv['dueDate'] ?? null); if ($a !== null && $a > EPS && $d !== null && $d < $now) $worst = $worst === null ? $d : min($worst, $d); }
        if ($worst === null) continue;
        $days = (int)floor(($now - $worst) / 86400); $set = $codes((int)$cid);
        $b = $days <= 7 ? 'past due 0-7 days' : ($days <= 30 ? 'past due 8-30 days' : 'past due more than 30 days');
        if (!isset($tab[$b])) $tab[$b] = [];
        bump($tab[$b], $label($set)); $n++;
        if ($days > 30 && in_array('1', $set, true) && !in_array('3', $set, true)) $stillOn++;
    }
    $c3 = 0; foreach ($services as $s) if (codeOf($s) === 3) $c3++;
    line('  clients with an invoice still to pay and past its due date (any status): ' . $n);
    foreach (['past due 0-7 days', 'past due 8-30 days', 'past due more than 30 days'] as $b) line('    ' . $b . ': ' . counts($tab[$b] ?? []));
    line('  services at code 3 now: ' . $c3 . ' · clients more than 30 days past due who still hold a service at code 1 and none at code 3: ' . $stillOn);
    forOwner('N-AC15: kit blocks ' . $kb . '; clients past due ' . $n . ' (more than 30 days ' . array_sum($tab['past due more than 30 days'] ?? []) . ', of them still at code 1 with nothing at code 3: '
        . $stillOn . '); services at code 3 now: ' . $c3);
});

}   // the full run's readings end here

head('for the owner');
foreach ($owner as $o) line('  ' . $o);
if ($owner === []) line('  nothing — every reading stopped before a result');
line('  uCRM requests this run: ' . $crm->gets . ' GET, ' . $crm->refused . ' refused ' . ($fac1Only ? '(--f-ac1: N-AC18 alone; no other reading was run)' : '(N-AC9 to N-AC14 and N-AC16 are not read by this reader)'));
line();
if ($notices > 0)      line('== done: ' . $notices . ' PHP notice(s) or warning(s), placed above — send the log anyway ==');
if ($missed > 0)       line('== done: ' . $missed . ' reading(s) NOT READ — send the log anyway ==');
if ($partial > 0)      line('== done: ' . $partial . ' reading(s) PARTIAL — send the log anyway ==');
if ($inconclusive > 0) line('== done: ' . $inconclusive . ' answer(s) INCONCLUSIVE — send the log anyway ==');
if ($crm->refused > 0) line('== done: ' . $crm->refused . ' request(s) refused by this reader — send the log anyway ==');
if ($missed === 0 && $partial === 0 && $inconclusive === 0 && $notices === 0 && $crm->refused === 0) line('== done: every reading made — send the log ==');
exit($missed > 0 || $partial > 0 || $inconclusive > 0 || $notices > 0 || $crm->refused > 0 ? 3 : 0);
