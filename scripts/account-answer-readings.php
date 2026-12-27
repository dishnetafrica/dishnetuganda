<?php
/**
 * account-answer-readings.php — READ ONLY. Run by scripts/account-answer-readings.sh inside the plugin's container, as
 * the book's owner:  php -- <plugin root> <data dir> <owes> <credit>
 * <owes> and <credit> are uCRM client ids the owner picked (a client with a known unpaid invoice; a client in credit),
 * or 0 for none. They are never printed.
 *
 * Part AC's blocking readings, root docs/82-uganda-account-answer-design.md §AC.14: N-AC1 to N-AC8 and N-AC15.
 *  - uCRM: the installed plugin's own client (CrmApiClient), by GET alone, through GetOnlyCrm, which allows the paths
 *    and query words it names and refuses anything else. [] and {} decode alike: an empty answer is said to be one.
 *    N-AC5 sends one number's last nine digits to clients?phone= and ?search=, as the plugin's identity fallback does.
 *  - The book (plugin.sqlite3): opened read-only (SQLITE_OPEN_READONLY, PRAGMA query_only), never through SqliteStore,
 *    which writes on open. Of sl_suspension_state only client_id and state: never the saved Wi-Fi names or passwords.
 *  - The settings: PluginConfig::read, which writes nothing. webhook_log.json: event names and times only.
 * It prints counts, signs (+, 0, −), status codes, uCRM key names and types. Never a name, a phone number, an e-mail, an
 * amount, a label, a message, an id or uCRM's error body. A reading that read nothing is INCONCLUSIVE, never 0.
 * Exit 0: every reading made. 3: a reading NOT READ, PARTIAL or INCONCLUSIVE, a PHP notice, a refused request, or the
 * reader stopped. 2: bad arguments.
 */

if (PHP_SAPI !== 'cli') { exit(2); }
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$owesArg = (string)($argv[3] ?? '');
$creditArg = (string)($argv[4] ?? '');
$idRe = '/^(0|[1-9][0-9]{0,8})$/';
if ($root === '' || $data === '' || !preg_match($idRe, $owesArg) || !preg_match($idRe, $creditArg) || ($owesArg !== '0' && $owesArg === $creditArg)
    || !is_file($root . '/lib/CrmApiClient.php') || !is_file($root . '/lib/PluginConfig.php') || !is_file($root . '/lib/CustomerIdentity.php')) {
    fwrite(STDERR, "account-answer-readings: give the plugin's root, its data directory and two different client ids (0 for none)\n");
    exit(2);
}
$owesId = (int)$owesArg;
$creditId = (int)$creditArg;
const LIVE = [1, 3];          // Part E's LIVE_STATUSES (R/lib/ExistingCustomer.php): "a live service" in every reading
const UNPAID_A = [1, 2];      // the 0-4 numbering's unpaid and partly paid: what the plugin's unpaid readers ask for
const UNPAID_B = [2, 3, 6];   // the 1-6 numbering's unpaid, partly paid and overdue (R/lib/CustomerAccountService.php)
const EPS = 0.005;
const MINUS = '−';
// N-AC8: matched on a product's name and an invoice line's label; neither is ever printed
const FEES = ['late' => '/\blate\b/i', 'penalty' => '/penalt/i', 'reactivate' => '/re-?activat/i', 'reconnect' => '/re-?connect/i', 'restore' => '/\brestor/i'];
// N-AC7: the uCRM events counted in the webhook log; any other is "other"
const EVENTS = ['invoice.near_due', 'invoice.overdue', 'payment.add', 'service.activate', 'service.end', 'service.postpone', 'service.suspend', 'service.suspend_cancel'];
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
foreach (['TenantProfile', 'NotifyGate', 'InvoiceReminders'] as $cl) {
    $have[$cl] = false;
    if (!is_file($root . '/lib/' . $cl . '.php')) continue;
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
head('account-answer-readings — the run');
$missing = array_keys(array_filter($have, fn($x) => !$x));
line('  the installed plugin\'s classes this reader calls: ' . ($missing === [] ? 'all present' : 'MISSING ' . implode(', ', $missing)));
$tenantId = '?';
if ($have['TenantProfile']) { try { $tenantId = TenantProfile::current($config, $data)->id(); } catch (Throwable $e) { $tenantId = 'unreadable'; } }
line('  the tenant profile: ' . preg_replace('/[^a-z0-9_-]/', '?', (string)$tenantId) . ($tenantId === 'uganda' ? '' : ' — NOTE: Part AC is for Uganda'));
if ($unreadSettings !== []) line('  NOTE: settings file(s) the book\'s owner cannot read: ' . implode(', ', $unreadSettings) . ' — N-AC7 cannot be read');
line('  the owner\'s clients: --owes ' . ($owesId > 0 ? 'given' : 'not given') . ' · --credit ' . ($creditId > 0 ? 'given' : 'not given') . ' (their ids are never printed)');
line('  now ' . (new DateTime('@' . $now))->setTimezone(new DateTimeZone('Africa/Kampala'))->format('Y-m-d H:i') . ' Kampala · a live service is one at code '
    . implode(' or ', LIVE) . ' (Part E\'s rule) · windows: N-AC5 90 days of chats, N-AC8 90 days of invoices');

$crm = new GetOnlyCrm(CrmApiClient::fromUcrm($root, $config));
$crmOk = $crm->isConfigured();
line('  uCRM: ' . ($crmOk ? 'configured' : 'NOT configured'));
$clients = null; $services = null; $invoices = null; $unpaidListed = null; $hidden = []; $probeFail = 0;
if ($crmOk) {
    $res = pages($crm, 'clients', 500, 40);            if (listRead('clients', 'uCRM clients', $res)) $clients = $res[0];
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
if ($crmOk && $clients !== null) {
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

// ── N-AC1 ──
head('N-AC1 — which sign of accountBalance means "owes": the owner\'s two clients, then every client with a live service');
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
    line('  RESULT: ' . $r);
    line('  so ' . $f);
    forOwner('N-AC1: ' . $r . ' (' . max($neg, $pos) . ' piece(s) of evidence, none against, ' . (isset($ctl['owes']) ? 'the --owes client among them' : 'WITHOUT the --owes client')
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

head('for the owner');
foreach ($owner as $o) line('  ' . $o);
if ($owner === []) line('  nothing — every reading stopped before a result');
line('  uCRM requests this run: ' . $crm->gets . ' GET, ' . $crm->refused . ' refused (N-AC9 to N-AC14 and N-AC16 are not read by this reader)');
line();
if ($notices > 0)      line('== done: ' . $notices . ' PHP notice(s) or warning(s), placed above — send the log anyway ==');
if ($missed > 0)       line('== done: ' . $missed . ' reading(s) NOT READ — send the log anyway ==');
if ($partial > 0)      line('== done: ' . $partial . ' reading(s) PARTIAL — send the log anyway ==');
if ($inconclusive > 0) line('== done: ' . $inconclusive . ' answer(s) INCONCLUSIVE — send the log anyway ==');
if ($crm->refused > 0) line('== done: ' . $crm->refused . ' request(s) refused by this reader — send the log anyway ==');
if ($missed === 0 && $partial === 0 && $inconclusive === 0 && $notices === 0 && $crm->refused === 0) line('== done: every reading made — send the log ==');
exit($missed > 0 || $partial > 0 || $inconclusive > 0 || $notices > 0 || $crm->refused > 0 ? 3 : 0);
