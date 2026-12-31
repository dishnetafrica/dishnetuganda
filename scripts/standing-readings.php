<?php
/**
 * standing-readings.php — READ ONLY. Run by scripts/standing-readings.sh inside the plugin's container, as the book's
 * owner:
 *   php -- <plugin root> <data dir> <days: 1-30> <numbers: 1-1000>
 *
 * Part U (customer_standing_enabled, root docs/81 §Z.2), read before and after it is switched on. The owner chose Part U
 * alone, with Part E left off (AC-O2 (a), 31 Dec), and a read-only check in place of the live test client of §K H0b.
 * Everything below runs the INSTALLED plugin's own code (5.18.109, 3dceff8), the way AiReplyWorker::buildContext runs
 * it for a WhatsApp turn, on the numbers that wrote in during the last <days> days:
 *  - N-SU1 the switches as the installed code reads them: Part U (CustomerStanding::on, with its controls — an in-memory
 *    "1" must read on and "0" off, or a reading of off proves nothing), Part E (ExistingCustomer::on, which AC-O2 (a)
 *    keeps off), the prompt's mode (override with custom text leaves every posture out), an outside assistant
 *    (shopbot_ai_url, which is sent no standing), and the channel registry (how a line's role is found).
 *  - N-SU2 the chats: conversations with a message IN from the customer since then, the most recent <numbers> numbers
 *    (the rest named, never silently dropped); each number identified by DishNetTools::identifyCustomerByPhone, as the
 *    worker does (the client index first, from the copy of the book; uCRM when it has no match): one client, several,
 *    none, or a failed look-up. Set apart, as the worker never answers them: lines that are not one of the three roles,
 *    lines paused or with the assistant off, a number on the assistant-off list (NoAiList, Uganda), an active staff
 *    member's number (StaffDirectory, Uganda), and a chat whose messages in the period are all photos, videos, stickers,
 *    documents or voice notes without text (the webhook queues none of them; a voice note answered in reply mode is
 *    rewritten to its transcript, VoiceTranscription::LABEL, so one still reading "[AUDIO]" was not answered). NOT set
 *    apart (not read here, and said so in the log): one of DishNet's own numbers writing to another line, and
 *    salesperson lines refused while the department numbers are not all verified.
 *    A uCRM request that fails (no connection, or an error other than 404) is never taken for an answer: a number whose
 *    search failed is a failed look-up, a client whose record or services could not be read is not judged, and each
 *    makes the reading PARTIAL. A 404 is an answer (a client uCRM no longer has), judged as the worker would.
 *  - N-SU3 the standing each identified client gets on each line, by CustomerStanding::of over DishNetTools::
 *    liveServices (the strict read the worker makes with Part U on) and CustomerStanding::leadFlag; on the accounts
 *    number the worker reads no services and the standing is "unknown" (with Part E off nothing recomputes it).
 *  - N-SU4 what the assistant is told, without Part U and with it: the worker's two contexts (sales through
 *    BrainContext::build, support and accounts as the legacy context), each rendered by the installed
 *    DishNetAiBrain::promptPreview — the exact system prompt, with no provider call — and three things read from it:
 *    the sales posture, the CUSTOMER Status line and the sales Service line. Its controls render every standing, and
 *    both legacy forms, for a made-up customer first: a control that fails makes the reading INCONCLUSIVE.
 *  - N-SU5 support's service lines: status words (active, ended, suspended) or "status N".
 *  - N-SU6 the same clients' services read as the rest of the plugin reads them (clients/services?clientId=N: the
 *    account service, invoice reminders, cron), and what Part U would then tell the assistant. NOT what the installed
 *    code reads: the installed DishNetTools asks clients/{id}/services. A row naming another client, or none, is never
 *    used: uCRM is then taken not to filter by client, and the reading is INCONCLUSIVE.
 * uCRM is asked by GET only, through a subclass of the plugin's own CrmApiClient that refuses every other method and
 * every path but the five these reads use, and that answers a path it has already asked from memory. A failed request
 * is counted by its kind (an HTTP code, no connection and why, or a 2xx that is not JSON), never its text. The book is
 * read from a COPY (VACUUM INTO, as scripts/price-check-readings.php does), never through SqliteStore, which writes on
 * open; the tools are given a store that answers only the client index from the copy. Each number is looked up and its
 * chats judged at once, so a run stopped early has judged every number it reached. It stops starting new numbers,
 * names the rest and is PARTIAL, at whichever comes first: MAX_SECONDS, MAX_GETS uCRM requests, or BREAKER requests in
 * a row that found no connection. N-SU4 and N-SU5 say PARTIAL whenever any chat they count over was not judged.
 *
 * It prints counts, the line roles, the standings' names, and the fixed texts of the installed code (the postures'
 * first lines, the Status and Service lines). Never a name, a phone number, a client's, a service's or a conversation's
 * id, a service's name or anything a customer wrote. A reading that read nothing is NOT READ or INCONCLUSIVE, never 0.
 * Exit 0: every reading made. 3: a reading not made, or only in part, or INCONCLUSIVE, or a request refused, or a PHP
 * notice, or the reader stopped. 2: bad arguments.
 */

if (PHP_SAPI !== 'cli') { exit(2); }
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$daysArg = (string)($argv[3] ?? '');
$capArg = (string)($argv[4] ?? '');
$now = time();
if ($root === '' || $data === '' || !preg_match('/^([1-9]|[12][0-9]|30)$/', $daysArg) || !preg_match('/^[1-9][0-9]{0,3}$/', $capArg)
    || (int)$capArg > 1000 || !is_file($root . '/lib/PluginConfig.php') || !is_file($root . '/lib/DishNetTools.php')) {
    fwrite(STDERR, "standing-readings: give the plugin's root, its data directory, a number of days (1-30) and of numbers (1-1000)\n");
    exit(2);
}
$days = (int)$daysArg; $cap = (int)$capArg;
$sinceTs = $now - $days * 86400;
const KAMPALA = 'Africa/Kampala';
/** At most this many uCRM GETs in one run; then the numbers not reached are named, and the reading is PARTIAL. */
const MAX_GETS = 3000;
/** At most this many seconds of reading uCRM; then the numbers and chats not reached are named, and it is PARTIAL. */
const MAX_SECONDS = 1200;
/** This many uCRM requests in a row with no connection, and the run stops asking (each may take up to 30 s). */
const BREAKER = 3;
/** The bodies stored for a message that is only a photo, a video, a sticker, a document or an unanswered voice note. */
const MEDIA_ONLY = ['[IMAGE]', '[VIDEO]', '[STICKER]', '[DOCUMENT]', '[AUDIO]'];
/** The three sales postures' first lines (DishNetAiBrain::buildSystemPrompt, 3dceff8 lib/DishNetAiBrain.php:239-264). */
const POSTURES = [
    'welcome back (former customer)' => 'THIS PERSON WAS A DISHNET CUSTOMER; THEIR SERVICE HAS ENDED. They may be coming back.',
    'sign-up in progress'            => 'THIS PERSON IS IN OUR BILLING SYSTEM BUT HAS NO ACTIVE SERVICE YET — a sign-up in progress.',
    'service mode'                   => 'THIS IS AN EXISTING DISHNET CUSTOMER (matched in our billing system).',
];
const POSTURES_REC = ['welcome back (former customer)' => [85, 'd922a384065e'], 'sign-up in progress' => [93, '0172f1a63cc1'],
                      'service mode' => [69, '32cd8cec0476']];
/** The legacy CUSTOMER lines, without a standing (DishNetAiBrain::dataBlock, 3dceff8 :1725-1729). */
const LEGACY_STATUS = ['Prospect, not yet a customer', 'Existing customer'];
const LEGACY_SERVICE = ['has a live service with us', 'none active yet — sign-up in progress'];
const LEGACY_REC = ['ea8fc33b744f', 'b941d2696ce7', '3767b3c8d749', '8109f5647989'];
/** The paths the worker's reads use (DishNetTools::identifyCustomerByPhone, getCustomerServices, liveServices), and N-SU6's. */
const CRM_PATHS = '#^(clients/[1-9][0-9]{0,9}(/services)?|clients\?(phone|search)=[0-9]{9}&limit=10|clients/services\?clientId=[1-9][0-9]{0,9}&limit=100)$#';
/** N-SU6's page: the one the plugin's account service asks (lib/CustomerAccountService.php:321). A full page may be cut. */
const SVC_LIMIT = 100;
/** The fewest services reads, all failing alike with one 4xx code, before N-SU3 says the installed path reads nothing. */
const EVERY_MIN = 5;
const ROLES = ['sales', 'support', 'account'];
const STANDINGS = ['existing', 'former', 'lead', 'registered', 'other', 'unknown'];

$missed = 0; $partial = 0; $inconclusive = 0; $notices = 0; $owner = []; $affected = [];
function line(string $s = ''): void { echo $s, "\n"; }
function head(string $s): void { line(); line('== ' . $s . ' =='); $GLOBALS['reading'] = preg_match('/^(N-SU[0-9])/', $s, $m) ? $m[1] : ''; }
function affected(): void { $GLOBALS['affected'][($GLOBALS['reading'] ?? '') !== '' ? $GLOBALS['reading'] : 'the run'] = true; }
function notRead(string $why): void { $GLOBALS['missed']++; affected(); line('  NOT READ — ' . $why); }
function partly(string $why): void { $GLOBALS['partial']++; affected(); line('  PARTIAL — ' . $why); }
function inconclusive(string $why): void { $GLOBALS['inconclusive']++; affected(); line('  INCONCLUSIVE — ' . $why); }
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
        notRead(get_class($e) . ' at line ' . $e->getLine() . ' of ' . basename($e->getFile()) . ' (its text is not printed)');
        if (($GLOBALS['reading'] ?? '') !== '') forOwner($GLOBALS['reading'] . ': STOPPED (' . get_class($e) . ', above)');
    }
}
function h4(string $hex): string { return trim(chunk_split(substr($hex, 0, 12), 4, ' ')); }
function counts(array $c, ?array $order = null): string
{
    if ($c === []) return 'none';
    if ($order !== null) { $o = []; foreach ($order as $k) if (isset($c[$k])) $o[$k] = $c[$k]; foreach ($c as $k => $n) if (!isset($o[$k])) $o[$k] = $n; $c = $o; }
    else ksort($c);
    return implode(' · ', array_map(fn($k, $n) => "$k: $n", array_keys($c), $c));
}
function bump(&$c, $k, int $n = 1): void { if (!is_array($c)) $c = []; $c[$k] = ($c[$k] ?? 0) + $n; }
/** A line id as the registry writes it, printed only in its own shape; anything else is "other". */
function safeChannel($c): string { return is_string($c) && strlen($c) <= 20 && preg_match('/^[a-z]+(-[0-9]{1,4})?$/', $c) ? $c : (($c === '' || $c === null) ? '(none)' : 'other'); }

// ── the reader's own constants, checked against their recorded sha256 prefixes before anything is read ─────────────
head('standing-readings — the run');
$selfBad = [];
foreach (POSTURES as $k => $t) if (strlen($t) !== POSTURES_REC[$k][0] || substr(hash('sha256', $t), 0, 12) !== POSTURES_REC[$k][1]) $selfBad[] = 'the posture "' . $k . '"';
foreach (array_merge(LEGACY_STATUS, LEGACY_SERVICE) as $i => $t) if (substr(hash('sha256', $t), 0, 12) !== LEGACY_REC[$i]) $selfBad[] = 'a legacy line';
if ($selfBad !== []) {
    line('  the reader\'s copy of ' . implode('; ', array_unique($selfBad)) . ' does not match its recorded sha256: the reader stops, nothing was read');
    line('== done: the reader\'s own constants are wrong ==');
    exit(3);
}
line('  the reader\'s three posture lines and four legacy lines match their recorded lengths and sha256 prefixes');

$libs = ['PluginConfig', 'TenantProfile', 'CrmApiClient', 'DishNetTools', 'CustomerStanding', 'ExistingCustomer', 'BrainContext',
         'ConversationService', 'DishNetAiBrain', 'ChannelRegistry', 'StaffJobsGate', 'NoAiList', 'StaffDirectory'];
$have = [];
foreach ($libs as $c) {
    $have[$c] = false;
    if (!is_file($root . '/lib/' . $c . '.php')) continue;
    try { require_once $root . '/lib/' . $c . '.php'; $have[$c] = class_exists($c); } catch (Throwable $e) { $have[$c] = false; }
}
$missing = array_keys(array_filter($have, fn($x) => !$x));
line('  the installed plugin\'s classes this reader calls: ' . ($missing === [] ? 'all present' : 'MISSING ' . implode(', ', $missing)));
$partU = $have['CustomerStanding'] && defined('CustomerStanding::VALUES') && CustomerStanding::VALUES === STANDINGS
      && $have['DishNetAiBrain'] && defined('DishNetAiBrain::STANDING_LINES') && array_keys(DishNetAiBrain::STANDING_LINES) === STANDINGS
      && $have['BrainContext'] && defined('BrainContext::STANDINGS') && BrainContext::STANDINGS === STANDINGS;
line('  Part U in the installed code: ' . ($partU ? 'present — CustomerStanding::VALUES, BrainContext::STANDINGS and DishNetAiBrain::STANDING_LINES name the six standings' : 'NOT FOUND as 5.18.109 has it: the readings below cannot be made'));
if ($missing !== [] || !$partU) { line('== done: the installed plugin is not the one this reader reads — send the log =='); exit(3); }

$config = PluginConfig::read($root, $data);
$unreadSettings = [];
foreach ([$root . '/data/config.json', $data . '/config.json', $data . '/kyc_config.json'] as $f) if (is_file($f) && !is_readable($f)) $unreadSettings[] = basename(dirname($f)) . '/' . basename($f);
if ($unreadSettings !== []) line('  NOTE: settings file(s) the book\'s owner cannot read: ' . implode(', ', $unreadSettings) . ' — every setting below is read without them');
$tenantId = '?';
try { $tenantId = TenantProfile::current($config, $data)->id(); } catch (Throwable $e) { $tenantId = 'unreadable'; }
line('  the tenant profile: ' . preg_replace('/[^a-z0-9_-]/', '?', (string)$tenantId) . ($tenantId === 'uganda' ? '' : ' — NOTE: Part U acts on Uganda only'));
$tz = new DateTimeZone(KAMPALA);
$fmt = fn(int $ts): string => (new DateTime('@' . $ts))->setTimezone($tz)->format('Y-m-d H:i');
line('  now ' . $fmt($now) . ' Kampala · the chats with a message from the customer since ' . $fmt($sinceTs) . ' Kampala (' . $days . ' day' . ($days === 1 ? '' : 's') . '), the most recent ' . $cap . ' number' . ($cap === 1 ? '' : 's'));

// ── uCRM, by GET only, through the plugin's own client ──────────────────────────────────────────────────────────────
/** Every method of the plugin's client that could write, or reach anything but a GET: refused, and counted. */
trait OnlyReads
{
    abstract protected function no(): void;
    public function post(string $path, array $p = []): ?array { $this->no(); return null; }
    public function patch(string $path, array $p = []): ?array { $this->no(); return null; }
    public function delete(string $path): ?array { $this->no(); return null; }
    public function getRawContent(string $path): ?string { $this->no(); return null; }
    public function createPaymentSafe(array $payload, string $uniqueRef = ''): array { $this->no(); return []; }
    public function findExistingPayment(int $clientId, float $amount, string $uniqueRef = ''): ?array { $this->no(); return null; }
    public function testConnection(string $pluginRoot = '', array $config = []): array { $this->no(); return []; }
    public function upload(string $filePath, array $fields = [], string $clientId = ''): ?array { $this->no(); return null; }
    public function getWebhooks(): array { $this->no(); return []; }
    public function createWebhook(string $url, array $events = [], bool $verifySsl = true): ?array { $this->no(); return null; }
    public function updateWebhook(int $id, array $data): ?array { $this->no(); return null; }
    public function deleteWebhook(int $id): bool { $this->no(); return false; }
    public function findWebhookByUrl(string $urlPattern): ?array { $this->no(); return null; }
    public function getSource(string $pluginRoot, array $config): string { $this->no(); return ''; }
    public function getLastError(): array { return []; }
}
/** The plugin's uCRM client, held to GET on the five paths, each asked once; anything else refused and counted. */
final class ReadOnlyCrm extends CrmApiClient
{
    use OnlyReads;
    /** Failed requests by the kind of path, then by the kind of failure: never a response's text. */
    public array $why = [];
    public int $gets = 0, $refused = 0, $failed = 0, $notFound = 0, $memo = 0, $limited = 0, $streak = 0;
    /** The time uCRM's answers took, in all and the slowest one, in seconds. */
    public float $secs = 0.0, $slowest = 0.0;
    public bool $tripped = false;
    /** The failed paths met since it was last emptied: the caller empties it before each look-up. */
    public array $touched = [];
    private array $cache = [], $bad = [], $nf = [], $raw = [], $cut = [];
    private CrmApiClient $inner;
    public function __construct(CrmApiClient $inner) { parent::__construct('', ''); $this->inner = $inner; }
    public function isConfigured(): bool { return $this->inner->isConfigured(); }
    public function withTimeouts(int $connectSeconds, int $totalSeconds): CrmApiClient { return $this; }
    public function get(string $path): ?array
    {
        if (!preg_match(CRM_PATHS, $path)) { $this->refused++; $this->bad[$path] = true; $this->touched[$path] = true; return null; }
        if (array_key_exists($path, $this->cache)) { $this->memo++; if (isset($this->bad[$path])) $this->touched[$path] = true; return $this->cache[$path]; }
        if ($this->gets >= MAX_GETS) { if (!isset($this->cut[$path])) $this->limited++; $this->bad[$path] = true; $this->cut[$path] = true; $this->touched[$path] = true; return null; }
        $this->gets++;
        $c = $this->inner->withTimeouts(5, 30);   // a fresh clone: its last error is this request's alone
        $t = microtime(true);
        $r = $c->get($path);
        $t = microtime(true) - $t; $this->secs += $t; if ($t > $this->slowest) $this->slowest = $t;
        if (is_array($r) && array_key_exists('raw', $r) && count($r) === 1 && !is_array($r['raw'])) {   // a 2xx that is not JSON: no answer
            $this->failed++; $this->bad[$path] = true; $this->raw[$path] = true; $this->touched[$path] = true; $this->streak = 0; $this->failedAs($path, 'a 2xx that is not JSON');
            return $this->cache[$path] = null;
        }
        if ($r === null) {
            $e = $c->getLastError();
            if ((int)($e['http_code'] ?? 0) === 404) { $this->notFound++; $this->nf[$path] = true; $this->streak = 0; }   // an answer: uCRM has no such record
            else {
                $this->failed++; $this->bad[$path] = true; $this->touched[$path] = true;
                $this->failedAs($path, self::kindOf($e));
                if (isset($e['curl_error'])) { if (++$this->streak >= BREAKER) $this->tripped = true; } else $this->streak = 0;
            }
        } else $this->streak = 0;
        return $this->cache[$path] = $r;
    }
    /** Did this path's request fail (no connection, an error other than 404, refused, or past the limit)? */
    public function bad(string $path): bool { return isset($this->bad[$path]); }
    /** Did uCRM answer this path with 404 (no such record)? */
    public function isNotFound(string $path): bool { return isset($this->nf[$path]); }
    /** Did uCRM answer this path with a 2xx that is not JSON (the plugin's own client returns ['raw' => body] for it)? */
    public function wasRaw(string $path): bool { return isset($this->raw[$path]); }
    protected function no(): void { $this->refused++; /* ReadOnlyCrm's own */ throw new LogicException('this reader only reads'); }
    /** The kind of path, as the failures are printed. */
    public static function family(string $p): string
    {
        if (strncmp($p, 'clients?', 8) === 0) return 'number searches';
        if (preg_match('#^clients/[0-9]+$#', $p)) return 'client records';
        if (preg_match('#^clients/[0-9]+/services$#', $p)) return 'services by clients/{id}/services';
        if (strncmp($p, 'clients/services?', 17) === 0) return 'services by clients/services?clientId=';
        return 'other';
    }
    /** A failure's kind, from the plugin client's last error: an HTTP code, or no connection and a word for why. */
    public static function kindOf(array $e): string
    {
        if (isset($e['curl_error'])) {
            $t = strtolower((string)$e['curl_error']);
            foreach (['timed out' => 'timed out', 'resolve' => 'name not resolved', 'refused' => 'connection refused', 'couldn\'t connect' => 'could not connect', 'ssl' => 'TLS'] as $k => $w)
                if (strpos($t, $k) !== false) return 'no connection (' . $w . ')';
            return 'no connection (another reason)';
        }
        $c = (int)($e['http_code'] ?? 0);
        return $c > 0 ? 'HTTP ' . $c : 'no answer and no error recorded';
    }
    private function failedAs(string $path, string $kind): void { $f = self::family($path); $this->why[$f][$kind] = ($this->why[$f][$kind] ?? 0) + 1; }
}
/**
 * N-SU6's client: the installed DishNetTools asks clients/{id}/services; this one answers that path from
 * clients/services?clientId=N (through ReadOnlyCrm: the same memory, limits and counts), and refuses every other path. A
 * row with no integer clientId, or another client's, is never passed on: that client is not read, and counted.
 */
final class CollectionPathCrm extends CrmApiClient
{
    use OnlyReads;
    /** Client ids: no usable answer by this path; an answer that is not a list; a row with no integer clientId; a row
     *  naming another client; a full page; an answer holding a row for the client asked, every row its own (the control). */
    public array $notRead = [], $notList = [], $noClient = [], $otherClient = [], $full = [], $held = [];
    private ReadOnlyCrm $ro;
    public function __construct(ReadOnlyCrm $ro) { parent::__construct('', ''); $this->ro = $ro; }
    public function isConfigured(): bool { return $this->ro->isConfigured(); }
    public function withTimeouts(int $connectSeconds, int $totalSeconds): CrmApiClient { return $this; }
    protected function no(): void { $this->ro->refused++; throw new LogicException('this reader only reads'); }
    public function get(string $path): ?array
    {
        if (!preg_match('#^clients/([1-9][0-9]{0,9})/services$#', $path, $m)) { $this->ro->refused++; return null; }
        $id = (int)$m[1];
        $p = 'clients/services?clientId=' . $id . '&limit=' . SVC_LIMIT;
        $r = $this->ro->get($p);
        if ($this->ro->bad($p) || $this->ro->isNotFound($p)) { $this->notRead[$id] = true; return null; }
        if (!is_array($r) || ($r !== [] && array_keys($r) !== range(0, count($r) - 1))) { $this->notList[$id] = true; $this->notRead[$id] = true; return null; }
        foreach ($r as $row) {
            if (!is_array($row) || !is_int($row['clientId'] ?? null)) { $this->noClient[$id] = true; $this->notRead[$id] = true; return null; }
            if ($row['clientId'] !== $id) { $this->otherClient[$id] = true; $this->notRead[$id] = true; return null; }
        }
        if ($r !== []) $this->held[$id] = true;
        if (count($r) >= SVC_LIMIT) $this->full[$id] = true;
        return $r;
    }
}
/**
 * N-SU6's "today": the installed path as the worker's own client returns it. ReadOnlyCrm makes a 2xx that is not JSON
 * a failure; the plugin's client returns ['raw' => body], which getCustomerServices turns into one row of nulls. The
 * body is never kept: an empty string stands in for it.
 */
final class WorkerShapeCrm extends CrmApiClient
{
    use OnlyReads;
    private ReadOnlyCrm $ro;
    public function __construct(ReadOnlyCrm $ro) { parent::__construct('', ''); $this->ro = $ro; }
    public function isConfigured(): bool { return $this->ro->isConfigured(); }
    public function withTimeouts(int $connectSeconds, int $totalSeconds): CrmApiClient { return $this; }
    protected function no(): void { $this->ro->refused++; throw new LogicException('this reader only reads'); }
    public function get(string $path): ?array { $r = $this->ro->get($path); return $this->ro->wasRaw($path) ? ['raw' => ''] : $r; }
}
// Every public method of the plugin's client that could make a request must be the subclass's own: checked, not assumed.
$crmBad = [];
foreach (['ReadOnlyCrm', 'CollectionPathCrm', 'WorkerShapeCrm'] as $cls) foreach ((new ReflectionClass($cls))->getMethods(ReflectionMethod::IS_PUBLIC) as $m) {
    if ($m->isStatic() || in_array($m->getName(), ['__construct', 'getBaseUrl', 'getAppKey', 'getAuthHeader'], true)) continue;
    if ($m->getDeclaringClass()->getName() !== $cls) $crmBad[] = $cls . '::' . $m->getName();
}
if ($crmBad !== []) { line('  the plugin\'s uCRM client has method(s) this reader does not hold to GET: ' . implode(', ', $crmBad) . ' — the reader stops, nothing was read'); line('== done: the reader does not know this uCRM client =='); exit(3); }
$crm = new ReadOnlyCrm(CrmApiClient::fromUcrm($root, $config));
line('  uCRM: ' . ($crm->isConfigured() ? 'configured — asked by GET only, on the four paths the worker\'s reads use and N-SU6\'s one' : 'NOT configured'));

// ── the copy of the book ─────────────────────────────────────────────────────────────────────────────────────────
$book = $data . '/plugin.sqlite3';
$copyDir = null; $bk = null; $bookNote = '';
register_shutdown_function(static function () use (&$copyDir, &$bk): void {
    $bk = null; $GLOBALS['bk'] = null; $GLOBALS['store'] = null;
    if ($copyDir !== null && is_dir($copyDir)) { foreach (glob($copyDir . '/*') ?: [] as $f) @unlink($f); @rmdir($copyDir); }
});
if (!is_file($book)) $bookNote = 'there is no book in the data directory';
else {
    try {
        $tmp = rtrim((string)(getenv('TMPDIR') ?: '/tmp'), '/');   // the wrapper sets it, and removes any copy left by an interrupted run
        $size = (int)@filesize($book); $free = (int)@disk_free_space($tmp);
        if ($free < $size * 3 + 67108864) $bookNote = 'the container\'s temporary folder has too little space for a copy of the book';
        else {
            $copyDir = $tmp . '/su-readings-' . bin2hex(random_bytes(6));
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

/** What the tools are given for a store: the client index from the copy, and nothing else. */
final class IndexOnlyStore
{
    public int $refused = 0;
    public ?int $rows = null;
    private $bk; private bool $has; private ?array $cache = null;
    public function __construct($bk, bool $has) { $this->bk = $bk; $this->has = $has; }
    public function load(string $file): array
    {
        if ($file !== 'client_search_index.json') { $this->refused++; throw new LogicException('this reader reads only the client index'); }
        if ($this->cache !== null) return $this->cache;
        if ($this->bk === null || !$this->has) { $this->rows = 0; return $this->cache = []; }   // as SqliteStore::load on an absent table
        $this->cache = $this->bk->query('SELECT * FROM client_search_index ORDER BY id ASC')->fetchAll(PDO::FETCH_ASSOC) ?: [];
        $this->rows = count($this->cache);
        return $this->cache;
    }
    public function __call($m, $a) { $this->refused++; throw new LogicException('this reader only reads'); }
}
$store = new IndexOnlyStore($bk, $hasTable('client_search_index'));
$tools = new DishNetTools($store, $config, $root);
$rp = new ReflectionProperty('DishNetTools', 'crm');
$rp->setAccessible(true);
$rp->setValue($tools, $crm);
// The brain renders the prompt only: its provider keys are blanked, so not even a mistaken reply() could reach one.
$brainCfg = $config; $brainCfg['claude_api_key'] = ''; $brainCfg['openai_api_key'] = '';
$brain = new DishNetAiBrain($brainCfg);
if ($brain->isConfigured()) { line('  the brain still reads a provider key after both were blanked: the reader stops, nothing was read'); line('== done: the reader could not make the brain prompt-only =='); exit(3); }

// ── the prompt, read: the posture, the CUSTOMER Status and Service lines, the support number's service lines ────────
$statusTexts = array_values(array_unique(array_merge(array_values(DishNetAiBrain::STANDING_LINES), LEGACY_STATUS)));
function readPrompt(string $p, array $statusTexts): array
{
    $found = [];
    foreach (POSTURES as $k => $t) if (strpos($p, $t) !== false) $found[] = $k;
    $posture = $found === [] ? 'no posture' : (count($found) === 1 ? $found[0] : 'several postures');
    $status = '(no CUSTOMER block)'; $service = '(no Service line)';
    if (strpos($p, "\nCUSTOMER: Not identified.") !== false) $status = '(not identified)';
    $at = strpos($p, "\nCUSTOMER:\n");
    if ($at !== false) {
        $status = '(no Status line)';
        foreach (array_slice(explode("\n", substr($p, $at + 11)), 0, 6) as $l) {
            if (strncmp($l, '- ', 2) !== 0) break;
            if (strncmp($l, '- Status: ', 10) === 0) { $v = substr($l, 10); $status = in_array($v, $statusTexts, true) ? $v : 'another line (not printed)'; }
            if (strncmp($l, '- Service: ', 11) === 0) { $v = substr($l, 11); $service = in_array($v, LEGACY_SERVICE, true) ? $v : 'another line (not printed)'; }
        }
    }
    $words = 0; $codes = 0; $other = 0;
    $at = strpos($p, "\nTHEIR SERVICES:\n");
    if ($at !== false) {
        foreach (explode("\n", substr($p, $at + 17)) as $l) {
            if (strncmp($l, '- ', 2) !== 0) break;
            if (preg_match('/ — (active|ended|suspended)(, active until [0-9-]{10})?$/', $l)) $words++;
            elseif (preg_match('/ — status -?[0-9]+(, active until [0-9-]{10})?$/', $l)) $codes++;
            else $other++;
        }
    }
    return ['posture' => $posture, 'status' => $status, 'service' => $service, 'words' => $words, 'codes' => $codes, 'other' => $other];
}
/** The worker's context for one turn on one role (AiReplyWorker::buildContext, 3dceff8 :624-695 and :770-797). */
function contextFor(string $role, int $clientId, array $customer, ?array $svc, bool $withU, ?string $standing): array
{
    if ($withU) $customer['standing'] = $standing;
    if ($role === 'sales') {
        if ($svc !== null && !empty($svc['ok'])) {
            $live = 0;
            foreach ((array)$svc['data'] as $s) if (in_array((int)($s['status'] ?? -1), [1, 3], true)) $live++;
            $customer['has_service'] = $live > 0;
        }
        return BrainContext::build(ConversationService::identityState(ConversationService::identityKey($clientId, false)),
            ['customer' => $customer, 'channel' => 'sales', 'transport' => 'whatsapp', 'medium' => '', 'products' => [],
             'message' => '', 'history' => []]);
    }
    $ctx = ['channel' => $role, 'transport' => 'whatsapp', 'message' => '', 'history' => [], 'customer' => $customer, 'conversation_id' => 0];
    if ($role === 'support' && $svc !== null && !empty($svc['ok'])) $ctx['services'] = $svc['data'];
    return $ctx;
}

// ── N-SU1 ────────────────────────────────────────────────────────────────────────────────────────────────────────
$uOn = null; $eOn = null; $shop = false; $override = false; $controlsOk = false; $aiOn = true;
head('N-SU1 — the switches, as the installed code reads them');
section(function () use ($config, $data, &$uOn, &$eOn, &$shop, &$override, &$aiOn) {
    $aiOn = PluginConfig::toBool($config['ai_enabled'] ?? false);
    line('  the assistant (ai_enabled): ' . ($aiOn ? 'on' : 'OFF — the reply worker answers no chat (run_worker.php), so nothing below is sent to anyone'));
    if (!$aiOn) { inconclusive('the assistant is off on this install: no prompt shown below is sent'); forOwner('N-SU1: INCONCLUSIVE — the assistant is off (ai_enabled)'); }
    $uOn = CustomerStanding::on($config, $data);
    $c1 = CustomerStanding::on(['customer_standing_enabled' => '1'] + $config, $data);
    $c0 = CustomerStanding::on(['customer_standing_enabled' => '0'] + $config, $data);
    line('  Part U (customer_standing_enabled): ' . ($uOn ? 'ON' : 'off') . ' — its controls: an in-memory "1" reads ' . ($c1 ? 'on' : 'OFF') . ', "0" reads ' . ($c0 ? 'ON' : 'off'));
    if (!$c1 || $c0) { inconclusive('Part U\'s controls do not hold: switched on, it would not act on this install (the tenant gate), so a reading of off or on proves nothing'); forOwner('N-SU1: INCONCLUSIVE — Part U\'s controls do not hold'); }
    $eOn = ExistingCustomer::on($config, $data);
    $e1 = ExistingCustomer::on(['existing_customer_enabled' => '1'] + $config, $data);
    line('  Part E (existing_customer_enabled): ' . ($eOn ? 'ON — AC-O2 (a), 31 Dec, keeps it OFF: send the log before anything else' : 'off, as AC-O2 (a) keeps it') . ' — its control: an in-memory "1" reads ' . ($e1 ? 'on' : 'OFF'));
    if (!$e1) inconclusive('Part E\'s control does not hold: its reading of off proves nothing');
    $custom = trim((string)($config['bot_custom_instructions'] ?? '')) !== '';
    $mode = trim((string)($config['bot_instructions_mode'] ?? 'append'));
    $override = $custom && $mode === 'override';
    line('  the prompt\'s mode: ' . preg_replace('/[^a-z_]/', '?', $mode === '' ? 'append' : $mode) . ', custom text ' . ($custom ? 'set (not printed)' : 'not set')
        . ($override ? ' — OVERRIDE WITH CUSTOM TEXT: no posture is sent on sales, so Part U changes the Status line, removes the sales Service line and gives support status words (N-SU4, N-SU5 show them)' : ''));
    $shop = trim((string)($config['shopbot_ai_url'] ?? '')) !== '';
    line('  an outside assistant (shopbot_ai_url): ' . ($shop ? 'SET — replies come from it, and it is sent no standing (lib/ShopBotPayload.php)' : 'not set'));
    line('  the channel registry (' . ChannelRegistry::FLAG . '): ' . (ChannelRegistry::enabled($config, $data) ? 'on — a line\'s role is its wa_channels row' : 'off — a line\'s id is its role'));
    line('  the number match (tools_legacy_phone_match): ' . (!empty($config['tools_legacy_phone_match']) ? 'LEGACY' : 'strict, the last 9 digits'));
    forOwner('N-SU1: Part U reads ' . ($uOn ? 'ON' : 'off') . '; Part E reads ' . ($eOn ? 'ON (AC-O2 (a) keeps it off)' : 'off')
        . ($shop ? '; an outside assistant answers (shopbot_ai_url)' : '') . ($override ? '; the prompt is in override mode with custom text: no posture is sent' : ''));
});

// ── the controls of N-SU4 and N-SU5: every standing, and both legacy forms, for a made-up customer ────────────────────
section(function () use ($brain, $statusTexts, $override, &$controlsOk) {
    $c = ['id' => 7, 'name' => 'Control', 'is_lead' => false, 'is_active' => true, 'balance' => null, '_raw' => []];
    $bad = [];
    $expectPosture = ['existing' => 'service mode', 'unknown' => 'service mode', 'former' => 'welcome back (former customer)',
                      'lead' => 'sign-up in progress', 'registered' => 'sign-up in progress', 'other' => 'sign-up in progress'];
    foreach (STANDINGS as $s) {
        $r = readPrompt($brain->promptPreview(contextFor('sales', 7, $c, ['ok' => true, 'data' => []], true, $s)), $statusTexts);
        if ($r['posture'] !== ($override ? 'no posture' : $expectPosture[$s])) $bad[] = 'sales ' . $s . ': the posture';
        if ($r['status'] !== DishNetAiBrain::STANDING_LINES[$s] || $r['service'] !== '(no Service line)') $bad[] = 'sales ' . $s . ': the CUSTOMER lines';
        $r = readPrompt($brain->promptPreview(contextFor('account', 7, $c, null, true, $s)), $statusTexts);
        if ($r['status'] !== DishNetAiBrain::STANDING_LINES[$s] || $r['posture'] !== 'no posture') $bad[] = 'accounts ' . $s;
    }
    foreach ([[false, [1], 'service mode', 'Existing customer', 'has a live service with us'],
              [true, [], 'sign-up in progress', 'Prospect, not yet a customer', 'none active yet — sign-up in progress'],
              [true, [3], 'service mode', 'Prospect, not yet a customer', 'has a live service with us']] as [$lead, $codes, $pos, $st, $sv]) {
        $rows = array_map(fn($k) => ['id' => 1, 'status' => $k], $codes);
        $r = readPrompt($brain->promptPreview(contextFor('sales', 7, ['is_lead' => $lead] + $c, ['ok' => true, 'data' => $rows], false, null)), $statusTexts);
        if ($r['posture'] !== ($override ? 'no posture' : $pos) || $r['status'] !== $st || $r['service'] !== $sv) $bad[] = 'sales without Part U (' . ($lead ? 'lead' : 'client') . ')';
    }
    $svc = ['ok' => true, 'data' => [['id' => 1, 'name' => 'Plan', 'status' => 1], ['id' => 2, 'name' => 'Plan', 'status' => 2], ['id' => 3, 'name' => 'Plan', 'status' => 3], ['id' => 4, 'name' => 'Plan', 'status' => 6]]];
    $r = readPrompt($brain->promptPreview(contextFor('support', 7, $c, $svc, true, 'existing')), $statusTexts);
    if ($r['words'] !== 3 || $r['codes'] !== 1 || $r['other'] !== 0) $bad[] = 'support with Part U: the service lines';
    $r = readPrompt($brain->promptPreview(contextFor('support', 7, $c, $svc, false, null)), $statusTexts);
    if ($r['words'] !== 0 || $r['codes'] !== 4 || $r['status'] !== 'Existing customer') $bad[] = 'support without Part U';
    // the reader's own filter: a CUSTOMER line it does not know is never printed
    $r = readPrompt("x\nCUSTOMER:\n- Name: Control\n- Status: Control status\n- Service: Control service\n", $statusTexts);
    if ($r['status'] !== 'another line (not printed)' || $r['service'] !== 'another line (not printed)') $bad[] = 'an unknown CUSTOMER line';
    $controlsOk = $bad === [];
    line();
    line('  the controls (a made-up customer, every standing on sales and accounts, both legacy forms, support\'s service lines, an unknown line): '
        . ($controlsOk ? 'all hold' . ($override ? ' (no posture is expected: override mode)' : '') : 'FAIL — ' . implode('; ', $bad)));
});

// ── the run's limits: checked before each number, never in the middle of one ─────────────────────────────────────────
$t0 = time();
$limitSays = MAX_SECONDS % 60 === 0 ? (MAX_SECONDS / 60) . ' minutes' : MAX_SECONDS . ' seconds';
$stopWhy = function () use ($crm, &$t0, $limitSays): ?string {
    if ($crm->tripped) return 'uCRM stopped answering (' . BREAKER . ' requests in a row found no connection)';
    if ($crm->gets >= MAX_GETS) return 'this run\'s limit of ' . MAX_GETS . ' uCRM requests was reached';
    if (time() - $t0 >= MAX_SECONDS) return 'this run\'s time limit of ' . $limitSays . ' was reached';
    return null;
};

// ── N-SU2 and N-SU3: each number looked up, then its chats judged at once, so a run stopped early still judges every ─
// number it reached. N-SU2 prints who each number is; N-SU3 the standings; both from the one loop.
$numbersAll = 0; $numbersRead = 0; $capped = [0, 0]; $stopped = [0, 0]; $unmapped = []; $apart = []; $stop2 = null;
$standByRole = []; $trans = []; $words = ['with' => [0, 0, 0], 'without' => [0, 0, 0]]; $judged = 0; $svcOdd = 0; $svcNotRead = 0;
$fd = []; $back = []; $supportJudged = 0; $supportRead = 0; $skipped = 0; $lost = []; $broken = false; $identified = 0; $codeErr = []; $loopErr = '';
$strictBy = [];   // sales or support chats judged whose services answer the strict read took
$seen = []; $miss6 = 0;   // N-SU6: each sales or support chat with one identified client, as reached; those lost before
$judge = function (string $role, array $cust) use ($tools, $brain, $crm, $statusTexts, &$standByRole, &$trans, &$words, &$judged, &$svcOdd, &$svcNotRead, &$fd, &$back, &$supportJudged, &$supportRead, &$skipped, &$lost, &$seen, &$miss6, &$strictBy): void {
    $cid = (int)($cust['id'] ?? 0);
    if ($cid <= 0) { $skipped++; bump($lost, $role); if ($role !== 'account') $miss6++; return; }   // never silently: counted in N-SU3
    if ($role !== 'account') $seen[] = [$role, $cust];
    if ($role === 'account') { $strict = null; $legacy = null; $standing = 'unknown'; }
    else {
        $strict = $tools->liveServices($cid, false);
        $legacy = $tools->getCustomerServices($cid);
        if ($crm->bad('clients/' . $cid . '/services')) { $svcNotRead++; bump($lost, $role); return; }   // never taken for an answer
        $standing = CustomerStanding::of(!empty($strict['ok']) && is_array($strict['data'] ?? null) ? $strict['data'] : null, CustomerStanding::leadFlag($cust));
    }
    $b = readPrompt($brain->promptPreview(contextFor($role, $cid, $cust, $legacy, false, null)), $statusTexts);
    $a = readPrompt($brain->promptPreview(contextFor($role, $cid, $cust, $strict, true, $standing)), $statusTexts);
    // counted only once the plugin's code has run on the chat: one it stops on is in no count (N-SU3's PARTIAL names it)
    $judged++;
    bump($standByRole[$role], $standing);
    if ($role !== 'account') { if (empty($strict['ok'])) $svcOdd++; else { bump($strictBy, $role); if ($role === 'support') $supportRead++; } }
    if ($role === 'sales') bump($trans['sales']['posture'], $b['posture'] . ' → ' . $a['posture']);
    bump($trans[$role]['status'], '"' . $b['status'] . '" → "' . $a['status'] . '"');
    if ($role === 'sales') bump($trans['sales']['service'], '"' . $b['service'] . '" → "' . $a['service'] . '"');
    if ($role !== 'account' && $standing === 'existing' && $b['status'] === LEGACY_STATUS[0]) $fd[$cid] = true;
    if ($role === 'sales' && $b['posture'] === 'sign-up in progress' && $a['posture'] === 'welcome back (former customer)') $back[$cid] = true;
    if ($role === 'support') {
        $supportJudged++;
        $words['without'][0] += $b['words']; $words['without'][1] += $b['codes']; $words['without'][2] += $b['other'];
        $words['with'][0] += $a['words']; $words['with'][1] += $a['codes']; $words['with'][2] += $a['other'];
    }
};
head('N-SU2 — the chats with a message from the customer in the last ' . $days . ' day' . ($days === 1 ? '' : 's') . ', and who each number is');
section(function () use (&$bk, $hasTable, $config, $data, $sinceTs, $cap, $tools, $crm, $store, $stopWhy, $judge, &$numbersAll, &$numbersRead, &$capped, &$stopped, &$unmapped, &$apart, &$stop2, &$lost, &$broken, &$identified, &$codeErr, &$loopErr, &$miss6) {
    if ($bk === null) { notRead('the book was not read'); forOwner('N-SU2: NOT READ (the book)'); return; }
    if (!$crm->isConfigured()) { notRead('uCRM is not configured for the plugin: no number can be looked up as the worker would'); forOwner('N-SU2: NOT READ (uCRM not configured)'); return; }
    if (!$hasTable('wa_conversations') || !$hasTable('wa_messages')) { notRead('the book has no wa_conversations or wa_messages table'); forOwner('N-SU2: NOT READ (no chat tables)'); return; }
    $roleOf = []; $quiet = [];
    foreach (ROLES as $r) $roleOf[$r] = $r;
    if (ChannelRegistry::enabled($config, $data)) {
        if (!$hasTable('wa_channels')) { notRead('the channel registry is on and the book has no wa_channels table: no line\'s role can be read'); forOwner('N-SU2: NOT READ (no wa_channels)'); return; }
        foreach ($bk->query('SELECT channel_id, role, status, ai_enabled FROM wa_channels') as $r) {
            $roleOf[(string)$r['channel_id']] = (string)$r['role'];
            $st = (string)$r['status'];
            if ($st !== 'active') $quiet[(string)$r['channel_id']] = in_array($st, ['paused', 'disabled', 'retired'], true) ? $st : 'not active';
            elseif ((int)$r['ai_enabled'] !== 1) $quiet[(string)$r['channel_id']] = 'the assistant is off there';
        }
    }
    // The worker's own gates before a turn, on Uganda (StaffJobsGate): an active staff member's number, and the
    // assistant-off list. Each read from the copy, by the installed class's own rule.
    $ug = StaffJobsGate::applies($config, $data);
    $tenant = TenantProfile::current($config, $data);
    $noAi = null; $staffRows = [];
    if ($ug) {
        if ($hasTable('wa_no_ai')) $noAi = new NoAiList($bk, $config, $data);
        else line('  NOTE: the book has no assistant-off list (wa_no_ai): no number is set apart for it');
        if ($hasTable('retailers')) {
            $cols = array_column($bk->query('PRAGMA table_info(retailers)')->fetchAll(PDO::FETCH_ASSOC), 'name');
            if (in_array('data', $cols, true)) { foreach ($bk->query('SELECT data FROM retailers ORDER BY id') as $r) { $d = json_decode((string)$r['data'], true); if (is_array($d)) $staffRows[] = $d; } }
            else $staffRows = $bk->query('SELECT * FROM retailers ORDER BY id')->fetchAll(PDO::FETCH_ASSOC);
        } else line('  NOTE: the book has no staff table (retailers): no number is set apart as a staff member\'s');
    }
    $media = "'" . implode("', '", MEDIA_ONLY) . "'";
    $q = $bk->prepare("SELECT c.id, c.phone, c.channel, MAX(m.sent_at) AS last_in, SUM(CASE WHEN m.body IN ($media) THEN 0 ELSE 1 END) AS with_text
                         FROM wa_conversations c JOIN wa_messages m ON m.conversation_id = c.id
                        WHERE m.direction = 'in' AND m.sent_at >= ? GROUP BY c.id ORDER BY last_in DESC, c.id DESC");
    $q->execute([gmdate('Y-m-d H:i:s', $sinceTs)]);
    $chats = $q->fetchAll(PDO::FETCH_ASSOC);
    $order = []; $byPhone = [];
    foreach ($chats as $c) {
        $role = $roleOf[(string)$c['channel']] ?? null;
        if ($role === null || !in_array($role, ROLES, true)) { bump($unmapped, safeChannel($c['channel'])); continue; }
        if (isset($quiet[(string)$c['channel']])) { bump($apart, 'line ' . safeChannel($c['channel']) . ' (' . $quiet[(string)$c['channel']] . ')'); continue; }
        $ph = (string)$c['phone'];
        if ($ug && StaffDirectory::activeStaffByPhone($staffRows, $ph, $tenant) !== null) { bump($apart, 'a staff member\'s number'); continue; }
        if ($noAi !== null && $noAi->listedId($ph) !== null) { bump($apart, 'on the assistant-off list'); continue; }
        if ((int)$c['with_text'] === 0) { bump($apart, 'only photos, videos, stickers, documents or voice notes not answered'); continue; }
        if (!isset($byPhone[$ph])) { $byPhone[$ph] = []; $order[] = $ph; }
        $byPhone[$ph][] = ['role' => $role];
    }
    $numbersAll = count($order);
    line('  ' . count($chats) . ' chat(s) with a message from the customer; ' . $numbersAll . ' number(s) on the three roles\' lines'
        . ($unmapped !== [] ? '; on other lines, not a WhatsApp role and not read (' . counts($unmapped) . ')' : ''));
    if ($apart !== []) line('  set apart, as the worker never answers them: ' . counts($apart));
    line('  NOT set apart (not read here): one of DishNet\'s own numbers writing to another line, and salesperson lines refused while the department numbers are not all verified');
    $kinds = []; $byRole = []; $gone = 0; $toRead = min($numbersAll, $cap);
    $K = ['one client', 'one client, its record not read', 'several clients', 'no client', 'look-up failed'];
    $broken = true;   // until the loop ends: a Throwable inside it leaves this set, and N-SU3 to N-SU5 say so
    $i = -1;
    try {
    foreach ($order as $i => $ph) {
        if ($i >= $cap) { $capped[0]++; $capped[1] += count($byPhone[$ph]); continue; }
        if ($stop2 === null) $stop2 = $stopWhy();
        if ($stop2 !== null) { $stopped[0]++; $stopped[1] += count($byPhone[$ph]); foreach ($byPhone[$ph] as $c) { bump($lost, $c['role']); if ($c['role'] !== 'account') $miss6++; } continue; }
        $numbersRead++;
        if ($numbersRead % 25 === 0 && $numbersRead < $toRead) line('  … ' . $numbersRead . ' of ' . $toRead . ' numbers looked up and judged');
        $crm->touched = [];   // the failed paths THIS look-up met, a remembered failure included
        $id = $tools->identifyCustomerByPhone($ph);
        $needle = substr((string)preg_replace('/[^0-9]/', '', $ph), -9);
        if (!$id['ok']) $k = 'look-up failed';
        elseif (isset($crm->touched['clients?phone=' . $needle . '&limit=10']) || isset($crm->touched['clients?search=' . $needle . '&limit=10'])) $k = 'look-up failed';
        elseif (!empty($id['data']['found'])) {
            $cid = (int)($id['data']['customer']['id'] ?? 0);
            $k = isset($crm->touched['clients/' . $cid]) ? 'one client, its record not read' : 'one client';
            if ($k === 'one client' && $crm->isNotFound('clients/' . $cid)) $gone++;   // the index row kept: uCRM said 404
        }
        elseif (($id['data']['reason'] ?? '') === 'ambiguous') $k = 'several clients';
        else $k = 'no client';
        bump($kinds, $k);
        foreach ($byPhone[$ph] as $c) {
            bump($byRole[$c['role']], $k);
            if ($k === 'one client') {
                $identified++;
                try { $judge($c['role'], (array)$id['data']['customer']); }
                catch (Throwable $e) { bump($codeErr, get_class($e) . ' at line ' . $e->getLine() . ' of ' . basename($e->getFile())); bump($lost, $c['role']); }   // its text is never printed
            }
            elseif ($k === 'look-up failed' || $k === 'one client, its record not read') { bump($lost, $c['role']); if ($c['role'] !== 'account') $miss6++; }
        }
    }
    $broken = false;
    } catch (Throwable $e) {   // the look-ups stopped: what was read is still summed up below, and the rest named
        $loopErr = get_class($e) . ' at line ' . $e->getLine() . ' of ' . basename($e->getFile());
        foreach ($order as $j => $ph2) {
            if ($j < $i) continue;
            if ($j >= $cap) { $capped[0]++; $capped[1] += count($byPhone[$ph2]); continue; }
            $stopped[0]++; $stopped[1] += count($byPhone[$ph2]); foreach ($byPhone[$ph2] as $c2) { bump($lost, $c2['role']); if ($c2['role'] !== 'account') $miss6++; }
        }
        if ($i >= 0 && $i < $cap) $numbersRead--;   // the number it stopped on is counted among those not read
    }
    line('  the client index: ' . ($store->rows === null ? 'not asked' : ($store->rows === 0 ? 'EMPTY OR ABSENT in the copy — every number was looked up in uCRM' : $store->rows . ' row(s)')));
    line('  numbers read: ' . $numbersRead . ' of ' . $numbersAll . ' (the most recent first)'
        . ($capped[0] > 0 ? ' — left out, as --numbers asks: ' . $capped[0] . ' number(s), ' . $capped[1] . ' chat(s)' : '')
        . ($stopped[0] > 0 ? ' — not read: ' . $stopped[0] . ' number(s), ' . $stopped[1] . ' chat(s)' : ''));
    if ($stop2 !== null) partly('stopped before every number was read: ' . $stop2);
    if ($loopErr !== '') partly('the look-ups stopped on an error in the code (' . $loopErr . ', its text is not printed): the numbers after it are not read');
    line('  who each number is (DishNetTools::identifyCustomerByPhone): ' . counts($kinds, $K));
    foreach (ROLES as $r) if (isset($byRole[$r])) line(sprintf('    %-8s %s', $r . ':', counts($byRole[$r], $K)));
    if ($gone > 0) line('  of the clients: ' . $gone . ' that uCRM no longer has (404): judged from the client index row, as the worker does');
    if (($kinds['look-up failed'] ?? 0) > 0) partly($kinds['look-up failed'] . ' look-up(s) failed (uCRM gave no answer to the number search, or the number is too short to look up): those chats are not judged');
    if (($kinds['one client, its record not read'] ?? 0) > 0) partly($kinds['one client, its record not read'] . ' client(s) whose uCRM record could not be read: those chats are not judged');
    if ($numbersAll === 0) inconclusive('no number on the three roles\' lines wrote in during the period: nothing below can be judged');
    forOwner('N-SU2: ' . $numbersRead . ' of ' . $numbersAll . ' number(s) read; ' . counts($kinds, $K) . ($stop2 !== null ? ' — STOPPED: ' . $stop2 : '') . ($loopErr !== '' ? ' — STOPPED on an error' : ''));
});

$n3State = 'complete';
$everyHeld = false;   // N-SU3: every services read failed alike (one 4xx code, EVERY_MIN or more): only then may N-SU6 take a failed read for "today"
head('N-SU3 — the standing each identified client gets on each line (CustomerStanding::of over the strict services read)');
section(function () use (&$standByRole, $svcOdd, $svcNotRead, $judged, $eOn, $uOn, $skipped, $identified, $broken, &$n3State, $codeErr, $crm, &$everyHeld, $override, $lost) {
    if ($broken) { $n3State = 'partial'; partly('the reading above stopped part-way: only the chats judged before it stopped are counted'); }
    $errN = array_sum($codeErr);
    if ($errN > 0) { $n3State = 'partial'; partly($errN . ' chat(s) could not be judged: the plugin\'s code stopped on them (' . implode('; ', array_keys($codeErr)) . ', its text is not printed)'); }
    $lostN = array_sum($lost);   // every chat not judged: lost in N-SU2 (a look-up, a record, this run's limits) or here
    $n2lost = $lostN - $svcNotRead - $skipped - $errN;
    if ($n2lost > 0) { $n3State = 'partial'; partly($n2lost . ' chat(s) N-SU2 did not reach (a look-up that failed, a record not read, or this run\'s limits): not judged'); }
    if ($identified === 0) { $n3State = 'inconclusive'; inconclusive('no chat with one identified client was read: no standing can be shown'); forOwner('N-SU3: INCONCLUSIVE (no identified client)'); return; }
    foreach (ROLES as $r) if (isset($standByRole[$r])) line(sprintf('  %-8s %s', $r . ':', counts($standByRole[$r], STANDINGS)));
    if (isset($standByRole['account'])) line('  (on the accounts number the worker reads no services: "unknown", always' . ($eOn ? ', unless Part E\'s own read recomputes it — Part E reads ON' : ', while Part E is off') . ')');
    if ($svcOdd > 0) line('  services answers uCRM gave in a form the strict read refuses, or "not found": ' . $svcOdd . ' — "unknown", as the worker would make them');
    if ($svcNotRead > 0) { $n3State = 'partial'; partly($svcNotRead . ' chat(s) whose services uCRM did not give (no connection, an error, or this run\'s limits): not judged'); }
    $svcWhy = $crm->why['services by clients/{id}/services'] ?? [];
    $made = array_sum($svcWhy); $kind = (string)array_key_first($svcWhy);
    $salesSupport = array_sum($standByRole['sales'] ?? []) + array_sum($standByRole['support'] ?? []);
    if ($salesSupport === 0 && count($svcWhy) === 1 && $made >= EVERY_MIN && preg_match('#^HTTP 4[0-9]{2}$#', $kind)) {
        $everyHeld = true;
        // "unknown" chooses service mode (DishNetAiBrain: "existing and unknown, service mode"); override mode sends no posture
        $svcMode = $override ? '' : ', which the plugin answers in service mode: leads, registered clients and former customers told they are existing customers';
        line('  EVERY services read the installed code made (' . $made . ', each a different client) was answered the same way, ' . $kind . ', and none answered: it reads no client\'s services on this uCRM. '
            . ($uOn ? 'Part U reads ON: every identified client on sales and support is "unknown" today' . $svcMode
                    : 'With Part U on, every identified client on sales and support would be "unknown"' . $svcMode . '. Today, every identified client on sales is told their service is "none active yet — sign-up in progress", paying or not (getCustomerServices turns a failure into an empty list)'));
        forOwner('N-SU3: every services read made (' . $made . ') answered ' . $kind . ': the installed code reads no client\'s services here; '
            . ($uOn ? 'Part U reads ON: every client on sales and support is "unknown" today' . ($override ? '' : ' — service mode, leads and former customers included')
                    : 'today every identified client on sales is told their service is a sign-up in progress, paying or not; with Part U on, every client on sales and support would be "unknown"' . ($override ? '' : ' — service mode, leads and former customers included')));
    }
    if ($skipped > 0) { $n3State = 'partial'; partly($skipped . ' chat(s) whose client carried no id: not judged'); }
    $readable = array_sum($standByRole['sales'] ?? []) + array_sum($standByRole['support'] ?? []);
    $n3Why = '';
    if ($judged > 0 && $readable === 0) { $n3State = 'inconclusive'; $n3Why = 'no chat on sales or support judged'; inconclusive('no chat on sales or support was judged: no standing there can be shown, and the counts that rest on one are not counted (not 0)'); }
    elseif ($readable > 0 && $svcOdd === $readable) { $n3State = 'inconclusive'; $n3Why = 'every standing unknown'; inconclusive('no client\'s services could be read on sales or support: every standing there is "unknown", which says nothing about Part U'); }
    if ($judged === 0) { $n3State = 'inconclusive'; inconclusive('no chat was judged'); forOwner('N-SU3: INCONCLUSIVE (no chat judged)'); return; }
    $all = [];
    foreach (['sales', 'support'] as $r) foreach ($standByRole[$r] ?? [] as $k => $n) bump($all, $k, $n);
    forOwner('N-SU3: by chat, on sales and support ' . counts($all, STANDINGS) . (isset($standByRole['account']) ? '; accounts ' . array_sum($standByRole['account']) . ' (unknown, always)' : '')
        . ($n3State === 'inconclusive' ? ' — INCONCLUSIVE (' . $n3Why . ')' : '')
        . ($broken || $lostN > 0 ? ' — PARTIAL (' . ($broken ? 'the reading stopped part-way' : $lostN . ' chat(s) not judged') . ')' : ''));
});

head('N-SU4 — what the assistant is told, without Part U → with it (DishNetAiBrain::promptPreview, no provider call)');
section(function () use ($controlsOk, &$trans, $judged, $uOn, $eOn, $shop, $aiOn, $override, &$fd, &$back, &$n3State, &$lost, $broken, &$strictBy, &$standByRole, $svcOdd) {
    if (!$controlsOk) { inconclusive('the controls above did not hold: what is read from the prompt cannot be trusted'); forOwner('N-SU4: INCONCLUSIVE (the controls)'); return; }
    if ($judged === 0) { inconclusive('no chat with one identified client was judged'); forOwner('N-SU4: INCONCLUSIVE (no chat judged)'); return; }
    line('  "with Part U" is what the assistant is told ' . ($uOn ? 'now (Part U reads ON); "without", what it was told before' : 'once Part U is switched on; "without", what it is told now'));
    $show = function (string $title, array $c): void {
        arsort($c); line('  ' . $title . ':');
        foreach ($c as $k => $n) line('    ' . $k . ': ' . $n);
    };
    foreach (['sales', 'support', 'account'] as $r) {
        if (!isset($trans[$r])) continue;
        line(); line('  ' . $r . ' (' . array_sum($trans[$r]['status']) . ' chat(s) with one identified client):');
        if ($r === 'sales') $show('the posture', $trans['sales']['posture']);
        $show('the CUSTOMER Status line', $trans[$r]['status']);
        if ($r === 'sales') $show('the CUSTOMER Service line', $trans['sales']['service']);
    }
    line();
    if ($n3State === 'inconclusive') {
        inconclusive('N-SU3 read no usable standing: the F-D and welcome-back counts are not counted, never 0');
        forOwner('N-SU4: INCONCLUSIVE (N-SU3 read no usable standing)');
        return;
    }
    $out = array_sum($lost);
    $mark = ($out > 0 || $broken) ? ' — PARTIAL: ' . ($broken ? 'the reading stopped part-way' : $out . ' chat(s) not judged (N-SU2, N-SU3)') . ', so these are the least it can be' : '';
    // the welcome-back count rests on a sales chat whose services the strict read took, and on a posture being sent
    $salesS = (int)($strictBy['sales'] ?? 0);
    $noBack = array_sum($standByRole['sales'] ?? []) === 0 ? 'no sales chat was judged' : 'no sales chat\'s services answer was taken by the strict read';
    $backSays = $override ? 'former customers on sales welcomed back: not counted (no posture is sent: override mode)'
        : ($salesS === 0 ? 'former customers on sales welcomed back: not counted (not 0), ' . $noBack
        : count($back) . ' former customer(s) on sales told to welcome them back instead of "a sign-up in progress"');
    line('  of them: ' . count($fd) . ' paying client(s) (a live service) no longer called "Prospect, not yet a customer" on sales or support (F-D)'
        . ($svcOdd > 0 ? ' (not among them: ' . $svcOdd . ' chat(s) whose services answer the strict read refused, "unknown" with Part U)' : '') . '; ' . $backSays . $mark);
    if ($mark !== '') partly('the counts above cover the chats judged only' . ($broken ? '' : ': ' . $out . ' chat(s) were not judged') . ' (N-SU2, N-SU3)');
    if (!$override && $salesS === 0) inconclusive($noBack . ': the welcome-back count is not counted (not 0)');
    if (!$aiOn) inconclusive('the assistant is off (ai_enabled): nothing above is sent to anyone');
    if ($eOn) inconclusive('Part E reads ON: it answers existing customers itself with its fixed reply, and recomputes the accounts standing, so the prompts above are not what they are sent');
    if ($shop) inconclusive('an outside assistant answers (shopbot_ai_url): it is sent no standing, no Status line and no posture, so the prompts above are not what it is sent');
    $why4 = array_filter([!$aiOn ? 'the assistant is off' : '', $eOn ? 'Part E reads ON' : '', $shop ? 'an outside assistant answers' : '',
        !$override && $salesS === 0 ? $noBack : '']);
    forOwner('N-SU4: ' . $judged . ' chat(s) judged; ' . count($fd) . ' paying client(s) no longer called a prospect' . ($svcOdd > 0 ? ' (not among them: ' . $svcOdd . ' chat(s) the strict read refused)' : '') . '; '
        . ($override ? 'former customers welcomed back not counted (override mode)' : ($salesS === 0 ? 'former customers welcomed back not counted' : count($back) . ' former customer(s) welcomed back instead of a sign-up in progress'))
        . ($why4 !== [] ? ' — INCONCLUSIVE: ' . implode(', ', $why4) : '') . $mark);
});

head('N-SU5 — the support number\'s service lines: status words, or "status N"');
section(function () use ($controlsOk, $words, $supportJudged, $supportRead, &$lost, $broken, $aiOn, $eOn, $shop) {
    $outS = (int)($lost['support'] ?? 0);
    $mark = ($outS > 0 || $broken) ? ' — PARTIAL: ' . ($broken ? 'the reading stopped part-way' : $outS . ' support chat(s) not judged') : '';
    if ($mark !== '') partly('support\'s service lines cover the chats judged only' . ($broken ? '' : ': ' . $outS . ' support chat(s) were not judged') . ' (N-SU2, N-SU3)');
    if ($supportJudged === 0) { inconclusive('no support chat with one identified client was judged: nothing to show (not 0)'); forOwner('N-SU5: no support chat judged — not counted (not 0) — INCONCLUSIVE' . $mark); return; }
    if (!$controlsOk) { inconclusive('the controls did not hold'); forOwner('N-SU5: INCONCLUSIVE (the controls)'); return; }
    if (!$aiOn) inconclusive('the assistant is off (ai_enabled): none of these lines is sent');
    if ($eOn) inconclusive('Part E reads ON: it answers existing customers itself with its fixed reply, so these lines are not what they are sent');
    if ($shop) inconclusive('an outside assistant answers (shopbot_ai_url): it is sent the services with no status words and no standing, so these lines are not what it is sent');
    $whyS = array_filter([!$aiOn ? 'the assistant is off' : '', $eOn ? 'Part E reads ON' : '', $shop ? 'an outside assistant answers' : '']);
    $incS = $whyS !== [] ? ' — INCONCLUSIVE: ' . implode(', ', $whyS) : '';
    // The column read with Part U: never 0 over nothing read. (The column without it cannot be empty while this one is
    // not: both come from the same GET, and the lenient read keeps every row the strict one keeps.)
    if (array_sum($words['with']) === 0) {
        if ($supportRead === 0) { inconclusive($supportJudged . ' support chat(s) judged, and with Part U not one service line was read: nothing to show for it (not 0)'); forOwner('N-SU5: INCONCLUSIVE (no service line read with Part U)'); return; }
        if (array_sum($words['without']) === 0) {
            line('  no service line either way: the ' . $supportRead . ' support chat(s) whose services were read hold no service in uCRM (' . $supportJudged . ' support chat(s) judged)' . $mark);
            forOwner('N-SU5: no service line on support: the clients read hold no service in uCRM' . $mark . $incS);
            return;
        }
    }
    $unk = $supportJudged - $supportRead;
    $mark = ($unk > 0 ? ' (' . $unk . ' support chat(s) whose services answer the strict read refused: unknown)' : '') . $mark;
    line(sprintf('  without Part U: %d as words, %d as "status N", %d another way · with it: %d as words, %d as "status N", %d another way (%d support chat(s))',
        $words['without'][0], $words['without'][1], $words['without'][2], $words['with'][0], $words['with'][1], $words['with'][2], $supportJudged) . $mark);
    forOwner(sprintf('N-SU5: support\'s service lines with Part U: %d as words, %d as "status N" (%d chat(s))', $words['with'][0], $words['with'][1], $supportJudged) . $mark . $incS);
});

head('N-SU6 — the same clients\' services read as the rest of the plugin reads them (clients/services?clientId=), and what Part U would then tell the assistant');
section(function () use ($controlsOk, $seen, $miss6, $broken, $tools, $crm, $store, $config, $root, $rp, $brain, $statusTexts, $stopWhy, $eOn, $shop, $aiOn, $uOn, $override, $everyHeld) {
    line('  NOT what the installed code reads: it asks clients/{id}/services. This is the path the account service, invoice reminders and cron read.');
    $why = array_filter([!$aiOn ? 'the assistant is off (ai_enabled): nothing is sent' : '', $eOn ? 'Part E reads ON: it answers existing customers itself' : '',
        $shop ? 'an outside assistant answers (shopbot_ai_url): it is sent no standing and no posture' : '']);
    $inc = $why !== [] ? ' — INCONCLUSIVE: ' . implode('; ', $why) : '';
    if ($seen === []) { inconclusive('no chat with one identified client on sales or support was reached: nothing to read'); forOwner('N-SU6: INCONCLUSIVE (no client to read)'); return; }
    if (!$controlsOk) { inconclusive('the controls did not hold'); forOwner('N-SU6: INCONCLUSIVE (the controls)'); return; }
    $c6 = new CollectionPathCrm($crm);
    $t6 = new DishNetTools($store, $config, $root);
    $rp->setValue($t6, $c6);
    $tw = new DishNetTools($store, $config, $root);   // today's read, as the worker's own client returns it
    $rp->setValue($tw, new WorkerShapeCrm($crm));
    $today = $uOn ? 'today (Part U reads ON)' : 'today';
    $st = []; $fd6 = []; $back6 = []; $w = ['today' => [0, 0, 0], 'fixed' => [0, 0, 0], 'with' => [0, 0, 0]]; $sup = 0; $supRead = 0; $odd = 0;
    $tr6 = ['posture' => [], 'service' => []]; $signup6 = []; $fixMode = []; $uMode = []; $salesRead = 0; $salesStrict = 0;
    $failedN = 0; $out = 0; $stop6 = null; $asked = []; $err = []; $same = []; $differ = []; $judged6 = 0;
    $todayLost = 0; $todayN = 0; $salesToday = 0; $salesTodayStrict = 0; $falseEx = [];   // "today", where it is known
    foreach ($seen as [$role, $cust]) {
        $cid = (int)$cust['id'];
        if (!isset($asked[$cid])) {   // a new client: the run's limits first; one already asked is answered from memory
            if ($stop6 === null) $stop6 = $stopWhy();
            if ($stop6 !== null) { $out++; continue; }
            $asked[$cid] = true;
        }
        try {
            $s6 = $t6->liveServices($cid, false);
            if (isset($c6->notRead[$cid])) {   // a shape this reader refuses stops N-SU6 below; a request that failed is counted here
                if (!isset($c6->notList[$cid]) && !isset($c6->noClient[$cid]) && !isset($c6->otherClient[$cid])) $failedN++;
                continue;
            }
            $standing = CustomerStanding::of(!empty($s6['ok']) && is_array($s6['data'] ?? null) ? $s6['data'] : null, CustomerStanding::leadFlag($cust));
            $p1 = 'clients/' . $cid . '/services';
            // "today" rests on this run's read of the installed path. A failed one stands for what the assistant meets only
            // when N-SU3 found every such read failing alike (one 4xx code); otherwise it may be this run's own failure.
            $todayBad = $crm->bad($p1) && !$everyHeld;
            if ($uOn) {   // today, with Part U on: the worker's strict read of the installed path, and the standing it gives
                $now = $tw->liveServices($cid, false);
                $b = readPrompt($brain->promptPreview(contextFor($role, $cid, $cust, $now, true,
                    CustomerStanding::of(!empty($now['ok']) && is_array($now['data'] ?? null) ? $now['data'] : null, CustomerStanding::leadFlag($cust)))), $statusTexts);
            } else $b = readPrompt($brain->promptPreview(contextFor($role, $cid, $cust, $tw->getCustomerServices($cid), false, null)), $statusTexts);
            // sales: Part U on with the read as it is (today, when Part U reads ON): the worker's strict read of the installed path
            $u0 = $role !== 'sales' ? null : ($uOn ? $b : readPrompt($brain->promptPreview(contextFor($role, $cid, $cust, $nowU = $tw->liveServices($cid, false), true,
                CustomerStanding::of(!empty($nowU['ok']) && is_array($nowU['data'] ?? null) ? $nowU['data'] : null, CustomerStanding::leadFlag($cust)))), $statusTexts));
            $fixed = $t6->getCustomerServices($cid);    // the lenient read, through the services list: Part U off
            $f = readPrompt($brain->promptPreview(contextFor($role, $cid, $cust, $fixed, false, null)), $statusTexts);
            $a = readPrompt($brain->promptPreview(contextFor($role, $cid, $cust, $s6, true, $standing)), $statusTexts);
            // counted only once the plugin's code has run on the chat: one it stops on is in no count (PARTIAL names it)
            $judged6++;
            $strictOk = !empty($s6['ok']);
            if (!$strictOk) $odd++; elseif ($role === 'support') $supRead++;
            bump($st[$role], $standing);
            if ($role === 'sales') { $salesRead++; if ($strictOk) $salesStrict++; }
            if ($todayBad) $todayLost++;   // what it is told today is not known: in no count that rests on today (PARTIAL names it)
            else { $todayN++;
            if ($role === 'sales') {
                $salesToday++; if ($strictOk) $salesTodayStrict++;
                if ($u0['posture'] === 'service mode' && in_array($standing, ['former', 'lead', 'registered', 'other'], true)) bump($falseEx, $standing);
                bump($tr6['posture'], $b['posture'] . ' → ' . $f['posture'] . ' → ' . $a['posture']);
                bump($tr6['service'], '"' . $b['service'] . '" → "' . $f['service'] . '" → "' . $a['service'] . '"');
                // paying, as the worker decides it (contextFor's rule: a service at code 1 or 3), read by the services list
                $payFixed = false;
                foreach ((array)($fixed['data'] ?? []) as $sv) if (in_array((int)($sv['status'] ?? -1), [1, 3], true)) $payFixed = true;
                if (!empty($fixed['ok']) && $payFixed && $b['posture'] === 'sign-up in progress') {
                    $signup6[$cid] = true;
                    if ($f['posture'] === 'service mode') $fixMode[$cid] = true;
                    if ($a['posture'] === 'service mode') $uMode[$cid] = true;
                }
            }
            if ($standing === 'existing' && $b['status'] === LEGACY_STATUS[0]) $fd6[$cid] = true;
            if ($role === 'sales' && $b['posture'] !== 'welcome back (former customer)' && $a['posture'] === 'welcome back (former customer)') $back6[$cid] = true;
            if ($role === 'support') {
                $sup++;
                $w['today'][0] += $b['words']; $w['today'][1] += $b['codes']; $w['today'][2] += $b['other'];
                $w['fixed'][0] += $f['words']; $w['fixed'][1] += $f['codes']; $w['fixed'][2] += $f['other'];
                $w['with'][0] += $a['words']; $w['with'][1] += $a['codes']; $w['with'][2] += $a['other'];
            }
            }
            // where the installed path answered too: do the two name the same services, with the same codes? Only a
            // non-empty set is a control.
            if ($strictOk && !$crm->bad($p1) && !$crm->isNotFound($p1)) {
                $s1 = $tools->liveServices($cid, false);
                if (!empty($s1['ok'])) {
                    $ids = fn(array $s): array => (function (array $x): array { sort($x); return $x; })(array_map(fn($r) => (int)$r['id'] . ':' . (int)$r['status'], (array)$s['data']));
                    if ($ids($s1) !== $ids($s6)) $differ[$cid] = true; elseif ($ids($s6) !== []) $same[$cid] = true;
                }
            }
        } catch (Throwable $e) {
            bump($err, get_class($e) . ' at line ' . $e->getLine() . ' of ' . basename($e->getFile()));   // its text is never printed
        }
    }
    $nAsk = count($asked); $nFull = count($c6->full);
    line(sprintf('  clients asked: %d — no usable answer: %d (of them: not a list %d · a row with no integer clientId %d · a row naming another client %d) · held a service for the client asked: %d · a full page of %d rows (perhaps cut): %d',
        $nAsk, count($c6->notRead), count($c6->notList), count($c6->noClient), count($c6->otherClient), count($c6->held), SVC_LIMIT, $nFull));
    // what was not read, said before anything is shown or refused: every early return below carries it too
    $parts = array_values(array_filter([
        $broken ? 'the reading stopped part-way' : '',
        $miss6 > 0 ? $miss6 . ' chat(s) not reached (N-SU2)' : '',
        $out > 0 ? $out . ' chat(s) not read: ' . $stop6 : '',
        $failedN > 0 ? $failedN . ' chat(s) whose services list uCRM did not give' : '',
        $nFull > 0 ? $nFull . ' client(s) whose page of ' . SVC_LIMIT . ' rows may be cut' : '',
        $differ !== [] ? count($differ) . ' client(s) whose two reads named different services or codes' : '',
        $todayLost > 0 ? $todayLost . ' chat(s) whose installed read failed in this run, not every such read alike (N-SU3): left out of what they are told today' : '',
        array_sum($err) > 0 ? array_sum($err) . ' chat(s) the plugin\'s code stopped on (' . implode('; ', array_keys($err)) . ', its text is not printed)' : '',
    ]));
    if ($parts !== []) partly('N-SU6 covers the chats read only: ' . implode('; ', $parts));
    $markE = $parts !== [] ? ' — PARTIAL: ' . implode('; ', $parts) : '';
    // a page that may be cut, or two reads that disagree, can be wrong either way; chats not read only lower a count
    $mark = $parts !== [] ? $markE . ($nFull > 0 || $differ !== [] ? ', so these may be off either way' : ', so these are the least it can be') : '';
    $stop = function (string $says, string $owner) use ($markE, $inc): void { inconclusive($says); forOwner('N-SU6: INCONCLUSIVE (' . $owner . ')' . $markE . $inc); };
    if ($c6->otherClient !== []) { $stop(count($c6->otherClient) . ' answer(s) held a row naming another client: uCRM is taken not to filter by client here, and no standing is shown', 'uCRM did not filter the services list by client'); return; }
    if ($c6->notList !== [] || $c6->noClient !== []) {
        $stop((count($c6->notList) + count($c6->noClient)) . ' answer(s) were not a list of rows each carrying an integer clientId: whether uCRM filters by client cannot be checked, and no standing is shown',
            'the services list answered in a shape this reader cannot check');
        return;
    }
    if ($judged6 === 0) { $stop('no chat was judged by this path: nothing to show (not 0)', 'nothing judged by this path'); return; }
    if ($c6->held === []) {   // the positive control: an empty list from every client proves no filter and no service
        $stop('no answer by this path held a service for the client asked: that the list is filtered by client is unproven, and nothing is shown (not 0)', 'the services list gave no client a service: unproven');
        return;
    }
    foreach (['sales', 'support'] as $r) if (isset($st[$r])) line(sprintf('  by this path, %-8s %s', $r . ':', counts($st[$r], STANDINGS)));
    if ($odd > 0) line('  answers the strict read refused (not a list of rows with an integer id and status): ' . $odd . ' — "unknown", as the worker would make them');
    if ($same !== [] || $differ !== []) line('  where the installed path answered too, the services named and their codes: the same for ' . count($same) . ' client(s), different for ' . count($differ));
    line('  NOTE: on 5 Dec uCRM\'s full services list held every ended (code 2) service (N-V2); whether it holds every other code is not measured');
    $allOdd = $odd === $judged6;   // every standing unknown: the counts that rest on a standing are read from nothing
    if ($allOdd) inconclusive('every answer by this path was refused by the strict read: every standing is unknown, so the F-D and welcome-back counts are not counted (not 0)');
    if (!$override && $salesRead === 0) inconclusive('no sales chat was read by this path: the paying and welcome-back counts are not counted (not 0)');
    $noSalesStrict = !$allOdd && !$override && $salesRead > 0 && $salesStrict === 0;
    if ($noSalesStrict) inconclusive('no sales chat\'s answer by this path was read by the strict read: the welcome-back count is not counted (not 0)');
    $noToday = $todayN === 0;   // every chat's installed read failed in this run, and N-SU3 did not find them failing alike
    if ($noToday) $mark = $markE;   // nothing below is counted, so nothing is "the least it can be"
    if ($noToday) inconclusive('what the assistant is told today is not known for any chat read: each installed read failed in this run, and N-SU3 did not find every such read failing alike (one 4xx code, ' . EVERY_MIN . ' reads or more), so the counts that rest on it are not counted (not 0)');
    $noSalesToday = !$noToday && !$override && $salesRead > 0 && $salesToday === 0;
    if ($noSalesToday) inconclusive('what a sales chat is told today is not known for any of them (each installed read failed in this run, and N-SU3 did not find every such read failing alike): the sales counts are not counted (not 0)');
    $noBackToday = !$noToday && !$noSalesToday && !$allOdd && !$noSalesStrict && !$override && $salesTodayStrict === 0 && $salesRead > 0;
    if ($noBackToday) inconclusive('no sales chat whose answer the strict read took has a known "today": the welcome-back count is not counted (not 0)');
    if ($tr6['posture'] !== []) {
        line('  sales, what the assistant is told: ' . $today . ' → the read fixed, ' . ($uOn ? 'were Part U off' : 'Part U still off') . ' → the read fixed, Part U on');
        foreach (['posture' => 'the posture', 'service' => 'the CUSTOMER Service line'] as $k => $title) {
            $c = $tr6[$k]; arsort($c); line('    ' . $title . ':');
            foreach ($c as $t => $n) line('      ' . $t . ': ' . $n);
        }
    }
    $ns = 'not counted (not 0)'; $n = count($signup6);
    $then = $n === 0 ? '' : (count($fixMode) === $n && count($uMode) === $n
        ? '; with the read fixed, all ' . $n . ' given service mode instead, with Part U off and on alike'
        : '; with the read fixed, ' . count($fixMode) . ' of them given service mode with Part U off, ' . count($uMode) . ' with Part U on');
    $pay = $override ? 'paying clients on sales told "a sign-up in progress": not counted (no posture is sent: override mode)'
        : ($salesRead === 0 ? 'no sales chat was read by this path: ' . $ns
        : ($noToday || $noSalesToday ? 'paying clients on sales told "a sign-up in progress" today: ' . $ns . ', what they are told today is not known'
        : $n . ' paying client(s) (a service at code 1 or 3, as the worker decides it) on sales told ' . $today . ' they are "a sign-up in progress"' . $then));
    $fdSays = $allOdd || $noToday ? 'paying clients called "Prospect, not yet a customer": ' . $ns
        : count($fd6) . ' paying client(s) (a live service, by the strict read) called "Prospect, not yet a customer" ' . $today . ', no longer with the read fixed and Part U on (F-D)';
    $backSays = $override ? 'former customers on sales welcomed back: not counted (no posture is sent: override mode)'
        : ($salesRead === 0 || $allOdd || $noSalesStrict || $noToday || $noSalesToday || $noBackToday ? 'former customers on sales welcomed back: ' . $ns
        : count($back6) . ' former customer(s) on sales welcomed back instead of what they are told ' . $today);
    // what Part U on does with the read as it is: service mode for a client the services list shows holding no live service
    $exSays = $override ? 'not counted (no posture is sent: override mode)'
        : ($salesRead === 0 || $noToday || $noSalesToday ? $ns
        : array_sum($falseEx) . ' sales chat(s) told they are an existing customer though by the services list they hold no live service' . ($falseEx !== [] ? ' (' . counts($falseEx, STANDINGS) . ')' : ''));
    $refused = !$allOdd && !$noToday && $odd > 0 ? ' (not among them: ' . $odd . ' chat(s) whose answer the strict read refused, "unknown" with Part U)' : '';
    $markS = $noSalesToday ? $markE : $mark;   // the sales-only counts: none counted when no sales chat's "today" is known
    line('  of them: ' . $pay . $markS);
    line('  sales, ' . ($uOn ? 'today (Part U reads ON)' : 'were Part U switched on with the read as it is') . ': ' . $exSays . $markS);
    line('  and: ' . $fdSays . $refused . '; ' . $backSays . $mark);
    if ($sup > 0) {
        $withCol = $supRead === 0 ? 'with Part U: ' . $ns . ', not one support answer was read by the strict read'
            : sprintf('with Part U %d as words, %d as "status N", %d another way', $w['with'][0], $w['with'][1], $w['with'][2]);
        line(sprintf('  support\'s service lines: %s %d as words, %d as "status N", %d another way · the read fixed, %s: %d, %d, %d · %s (%d support chat(s)%s)',
            $today, $w['today'][0], $w['today'][1], $w['today'][2], $uOn ? 'were Part U off' : 'Part U off', $w['fixed'][0], $w['fixed'][1], $w['fixed'][2], $withCol, $sup,
            $supRead > 0 && $supRead < $sup ? '; ' . ($sup - $supRead) . ' of them whose answer the strict read refused: unknown' : '') . $mark . $inc);
        if ($supRead === 0) inconclusive('support\'s service lines with Part U: not one support chat\'s answer was read by the strict read: nothing to show for it (not 0)');
    }
    if ($why !== []) inconclusive(implode('; ', $why) . ', so the prompts above are not what is sent');
    $all = [];
    foreach ($st as $r => $c) foreach ($c as $k => $m) bump($all, $k, $m);
    $ownerPay = $override ? 'paying clients on sales not counted (override mode: no posture is sent)'
        : ($salesRead === 0 ? 'no sales chat read by this path (not counted) — INCONCLUSIVE'
        : ($noToday || $noSalesToday ? 'paying clients on sales not counted — INCONCLUSIVE (what they are told today is not known)'
        : $n . ' paying client(s) on sales told ' . $today . ' they are a sign-up in progress'
          . ($then === '' ? '' : '; with the services read as the rest of the plugin reads them' . substr($then, strlen('; with the read fixed')))));
    forOwner('N-SU6: ' . $ownerPay . $markS . $inc);
    forOwner('N-SU6: ' . ($uOn ? 'today (Part U reads ON), ' : 'were Part U switched on with the read as it is, ')
        . ($override ? 'clients told they are an existing customer not counted (override mode)'
        : ($salesRead === 0 ? 'no sales chat read by this path (not counted) — INCONCLUSIVE'
        : ($noToday || $noSalesToday ? 'sales chats told they are an existing customer not counted — INCONCLUSIVE (what they are told today is not known)'
        : array_sum($falseEx) . ' sales chat(s) told they are an existing customer though by the services list they hold no live service' . ($falseEx !== [] ? ' (' . counts($falseEx, STANDINGS) . ')' : ''))))
        . $markS . $inc);
    forOwner('N-SU6: and ' . ($uOn ? 'with Part U on, as it reads now' : 'were Part U on') . ', reading that way: by chat ' . counts($all, STANDINGS) . '; '
        . ($allOdd || $noToday ? 'the counts not counted — INCONCLUSIVE (' . ($allOdd ? 'every standing unknown' : 'what they are told today is not known') . ')'
        : count($fd6) . ' paying client(s) (a live service, by the strict read) no longer called a prospect'
          . ($odd > 0 ? ' (not among them: ' . $odd . ' chat(s) the strict read refused)' : '') . '; '
          . ($override ? 'former customers not counted (override mode)'
          : ($salesRead === 0 ? 'former customers on sales not counted — INCONCLUSIVE (no sales chat read by this path)'
          : ($noSalesStrict ? 'former customers on sales not counted — INCONCLUSIVE (no sales answer read by the strict read)'
          : ($noSalesToday || $noBackToday ? 'former customers on sales not counted — INCONCLUSIVE (what they are told today is not known)'
          : count($back6) . ' former customer(s) welcomed back instead of what they are told ' . $today)))))
        . $mark . $inc);
});

head('the requests'); $GLOBALS['reading'] = 'the requests';
line(sprintf('  uCRM: %d GET, %d answered from memory, %d failed (no connection, an error other than 404, or a 2xx that is not JSON), %d not found (404), %d refused (refused must be 0) · the store: %d refused (must be 0)',
    $crm->gets, $crm->memo, $crm->failed, $crm->notFound, $crm->refused, $store->refused));
$whyAll = [];   // in a fixed order: the kinds of path, then anything else
foreach (['number searches', 'client records', 'services by clients/{id}/services', 'services by clients/services?clientId=', 'other'] as $fam) if (isset($crm->why[$fam])) $whyAll[$fam] = $crm->why[$fam];
foreach ($whyAll as $fam => $kinds) line('  failed, ' . $fam . ': ' . counts($kinds));
if ($whyAll !== []) forOwner('uCRM failures: ' . implode('; ', array_map(fn($f, $k) => $f . ' — ' . counts($k), array_keys($whyAll), $whyAll)));
if ($crm->gets > 0) { $s = (int)round($crm->secs); line(sprintf('  uCRM\'s answers took %d min %02d s in all; the slowest, %.1f s (a request is given up after 30 s)', intdiv($s, 60), $s % 60, $crm->slowest)); }
else line('  uCRM was not asked');
if ($crm->refused > 0 || $store->refused > 0) partly('a request was refused by this reader: the plugin asked for something this reader does not allow');
if ($crm->limited > 0) partly($crm->limited . ' request(s) not made: this run\'s limit of ' . MAX_GETS . ' uCRM requests was reached');
if ($crm->failed > 0 && $partial === 0) partly($crm->failed . ' uCRM request(s) failed that no reading above accounts for');

head('for the owner');
foreach ($owner as $s) line('  ' . $s);
line();
if ($missed === 0 && $partial === 0 && $inconclusive === 0 && $notices === 0) line('== done: every reading made — send the log ==');
else line('== done: ' . count($affected) . ' reading(s) NOT READ, PARTIAL or INCONCLUSIVE' . ($affected !== [] ? ' (' . implode(', ', array_keys($affected)) . ')' : '') . ($notices > 0 ? ', ' . $notices . ' PHP notice(s)' : '') . ' — send the log ==');
exit($missed > 0 || $partial > 0 || $inconclusive > 0 || $notices > 0 ? 3 : 0);
