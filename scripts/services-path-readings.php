<?php
/**
 * services-path-readings.php — READ ONLY. Run by scripts/services-path-readings.sh inside the plugin's container, as
 * the book's owner:
 *   php -- <plugin root> <data dir> <days: 1-30> <after: 0|1> <run token: 12 hex digits>
 *
 * F-109-S1's readings, before deployment and again after it (root docs/83 §7.1, §7.2; the owner's Q1 (a), Q2, Q3, Q7,
 * 31 Dec 2026), N-SP1 to N-SP7:
 *  - N-SP1 which configuration CrmApiClient::fromUcrm uses, manual or ucrm.json, as a word, for each of the three
 *    configurations its callers give it: PluginConfig (the worker, run_worker.php:31, and ai_tools.php:56); the
 *    book's own kyc_config (the screens and the webhooks, the KYC cancel S4, cron_maintenance.php:65 with S5, and
 *    cron_sync.php:38); and the book's kyc_config with PluginConfig under it (the reminders job, S3,
 *    cron/customer_reminders.php:31). Read off the client the installed code builds (its auth header), never rebuilt
 *    by hand.
 *  - N-SP2 the per-client path clients/{id}/services for the sample: the kind of answer (on Uganda, 31 Dec: HTTP 405).
 *    Where it answers a list (South Sudan), its rows are compared with the filtered path's: the same ids and codes, or not.
 *  - N-SP3 the filtered path clients/services?clientId=N&limit=100 for the same sample, judged by this script's own
 *    copy of the rule (below): read, or refused and why. Control: at least one client whose answer holds a service.
 *    N-SP3 and N-SP4 are PARTIAL, never CLEAN, when the sample is not read to its end (NOT READ, or a stop in it),
 *    when it lost a chat number, or when the readings of each client stopped part-way.
 *  - N-SP4 status coverage (root docs/83 §5): (a) the filtered answer; (b) the full list, paged by limit=500&offset=,
 *    stopped on a repeated first page, and asked statuses[]=k&limit=1 for each code 0-9 it does not show, and at each
 *    code 0-9 it shows as the probe form's control: a row at that code (round 22: with an integer clientId and id, else
 *    the control does not hold there), or INDETERMINATE, and "none exists" with it ("none exists" is INDETERMINATE too
 *    where the list shows no code 0-9 to ask the control at; so is N-SP4 where a code exists); (c)
 *    clientId=N&statuses[]=k&limit=100 for each code 0-9; (d) clientId=N&status[]=1 against clientId=N&statuses[]=1.
 *    Per code: the clients whose (a) lacks a row (b) or (c) holds; "cut": the clients whose (b) holds more rows than
 *    their (a); (d) honoured, ignored or differs. CLEAN: none missing, none cut, a control at each code that exists.
 *    A code exists where (b), the asking by code, (a) or (c) shows one: "none" asked by code at a code that (a) or (c)
 *    holds is INDETERMINATE, and N-SP4's "none exists" with it (round 19; round 21: a row of any (a) or (c) answer,
 *    one ignoring the filter and with --after the copy's too; (b)'s own line says what asking said, before the sample
 *    is read), and so is a (d) with no result (an answer the rule refuses, or statuses[]=1 ignored).
 *    (c) at each code a client's (a) holds must hold every row (a) holds there, and at each code that exists (with a
 *    control, none missing) one client's (c) must show it so: else INDETERMINATE. (c)'s failures are printed by code.
 *    Q11: a code in REFUSABLE (9 alone) reads "refused by uCRM", never "none exists" and never PARTIAL, only when every
 *    request at it answered HTTP 400 and the rest of root docs/83 §5's rule holds in the same run, each control shown
 *    at one code at least, and (round 18) the full list leaves out no code that asking by code finds, and (round 19)
 *    lacks no service row a sampled client's own answer holds at another code ((a), with --after the installed read's
 *    too, or (c) where it honoured the filter; a row at 9 is its own condition), and (round 21) holds the row the
 *    probe form's control returned at each code it shows; with --after an (a) the copy does not read is an (a) not
 *    read, as the installed read's is. Any other HTTP 400 asked by code is INDETERMINATE, with the code and the first
 *    condition that failed. The requests line counts the requests so read among its failures; its "request(s) refused
 *    by this reader" and the store's "call(s) refused by this reader" count this reader's refusals, not uCRM's.
 *  - N-SP5 the switches N-SU1 did not read, as the installed code reads them, each with an in-memory "1" as its
 *    control: Part V (winback_ended_enabled, WinBack's own test), the shadow (ai_shadow_compare), install authorisation
 *    (InstallAuth::enabled), and Parts U and E again; S6's client (WaAutoReplyService::getCrm), from a VERBATIM copy of
 *    its lines run over the book's kyc_config; and ai_tools_token. Words only, never a value.
 *  - N-SP6 the past KYC cancellations (kyc_applications in the copy of the book: status cancelled, crm_action
 *    end_service or suspend_only, crm_client_id > 0), counted by month of deleted_at, each client's services read by
 *    the rule: still holding a live service (1 or 3); not ended (none live, but one at a code other than 2, which is
 *    ended, or 5, where End service leaves a service: ENDED); none live (every service at 2 or 5, or none at all);
 *    unread; not reached. Its owner line names the words to check by hand: still live, not ended, unread and not
 *    reached; and none live too when N-SP4 did not read CLEAN, since N-SP6 reads the same filtered answer, which may
 *    then have left a live service out (the line says so, and is then never "nothing to check by hand"). Counts only
 *    in the log; the application ids and uCRM client ids go to a private file in a mode-700 folder of this run in the
 *    container's /tmp, which the wrapper copies out beside the log (mode 0600), names below this reader's == done: …
 *    == line, and removes. Not run with --after. A row whose data is not a JSON object is not read: it is counted,
 *    and N-SP6 is INDETERMINATE (never "none to check", nor "nothing to check by hand").
 *  - N-SP7 uCRM's own leads (isLead, as CustomerStanding::leadFlag reads it) holding a live service, from the full
 *    client list and the full services list. Control: at least one lead and one client with a live service. Q3; with
 *    --after, its owner line is for comparison (the run before deployment settles Q3).
 *    A client with a live service that the client list leaves out (archived, say) has its own record read
 *    (clients/{id}, at most UNLISTED_MAX of them); one not read leaves N-SP7 INDETERMINATE.
 *    INDETERMINATE when the full services list is not known to hold every live code: a live code it leaves out (asked
 *    by code, or seen in a sampled client's own answer), or a live code it does not show that asking did not settle
 *    (round 23: nor one where asking said none while the probe form's control does not hold or was shown at no code,
 *    as N-SP4 (b)'s "none exists"); and so it is where the list lacks a live row a sampled client's own answer holds,
 *    or (round 21) the live row the probe form's control returned (asked at a live code the list shows), or (round 22)
 *    where that row has no integer clientId or id; and (round 23) wherever an answer that may hold a live row is not
 *    checked against the list: a sampled client's (c) that ignored its filter, at any code 0-9 (round 22: at a live
 *    code), or that the rule refused at a code not live (at a live code it is an answer not read), its (d) refused by
 *    the rule or ignoring statuses[]=1, an answer by code (the probe at a code not live, its control at any code) that
 *    gave a row of another code or is not a list of records, and the sampled clients the readings of each client never
 *    read, having stopped on an error; and where N-SP4 (b) itself stopped on an error once the full list was read.
 * The sample, drawn as N-SU2 and N-SU6 draw theirs (scripts/standing-readings.php:548-640): the chats with a message
 * IN from the customer during the last <days> days on the sales and support lines (a line's role read through the
 * channel registry when it is on); set apart, as the worker never answers them, a line paused or with the assistant
 * off, an active staff member's number and a number on the assistant-off list (Uganda: StaffJobsGate), and a chat
 * whose messages in the period are all photos, videos, stickers, documents or voice notes; and the accounts line,
 * which N-SU6 does not read. Of those numbers the SAMPLE most recent, each identified as the worker does
 * (DishNetTools::identifyCustomerByPhone); a client is sampled when one is found and its record read (a 404 kept, as
 * the worker keeps the index row). Plus at most PER_CODE clients for each status code the full list shows. With
 * --after (after: 1), the installed lib/UcrmClientServices.php also reads every sampled client through the same
 * client; the two are compared on ok(), why() and (when both read) rows() (N-SP3), both judging one memoised answer,
 * and N-SP4 judges (a) from the installed read.
 *
 * uCRM is asked by GET only, through a subclass of the plugin's own CrmApiClient that refuses every other method and
 * every path but the ones these readings use, answers a path it has already asked from memory, and keeps with each
 * answer the error its request left (a fresh clone per request: withTimeouts(5, 30)). The book is read from a COPY
 * (VACUUM INTO on a read-only connection, into a mode-700 folder in TMPDIR, removed at the end), never through
 * SqliteStore, which writes on open. It stops starting new work, names what it did not read and is PARTIAL, at
 * whichever comes first: MAX_SECONDS, MAX_GETS uCRM requests, or BREAKER requests in a row that found no connection.
 *
 * It prints counts, codes, months and fixed words. Never a name, a phone number, a client's, a service's or an
 * application's id, a service's name, a setting's value or uCRM's text. A reading that read nothing is NOT READ or
 * INDETERMINATE, never 0. Exit 0: every reading made (one that is not CLEAN is still made). 3: a reading NOT READ,
 * PARTIAL or INDETERMINATE, a request refused, a PHP notice, or the reader stopped. 2: bad arguments.
 */

// ═══ The rule: this script's own copy (root docs/83 §7.1), copied from the build branch's lib/UcrmClientServices.php
// (305fd51), under this script's own class names: after deployment the installed file is loaded beside it, and two
// classes of one name are a fatal error. check() and read()'s reasons only; nothing else of that file. ═══════════════

final class SprServices
{
    /** One page, asked for and refused when full: a page of exactly LIMIT rows may be cut. */
    const LIMIT = 100;

    /** The one GET: the services list, filtered by client; no status filter. */
    public static function path(int $clientId): string
    {
        return 'clients/services?clientId=' . $clientId . '&limit=' . self::LIMIT;
    }

    /** One GET, then check(). Never throws: every failure is a refusal with a fixed reason. */
    public static function read($crm, int $clientId): SprServicesResult
    {
        if ($clientId <= 0) return SprServicesResult::refused('no client');
        if (!is_object($crm) || !method_exists($crm, 'get')) return SprServicesResult::refused('no uCRM client');
        try {
            if (method_exists($crm, 'isConfigured') && $crm->isConfigured() !== true) {
                return SprServicesResult::refused('no uCRM client');
            }
            $answer = $crm->get(self::path($clientId));
            if ($answer === null) return SprServicesResult::refused(self::failure($crm));
        } catch (\Throwable $e) {
            return SprServicesResult::refused('threw ' . self::className($e));
        }
        return self::check($answer, $clientId);
    }

    /** The rule alone, in this order; the first fault found is the reason. Without a client id nothing passes. */
    public static function check($answer, int $clientId): SprServicesResult
    {
        if ($clientId <= 0) return SprServicesResult::refused('no client');
        if (!is_array($answer)) return SprServicesResult::refused('not a list');
        if (count($answer) === 1 && array_key_exists('raw', $answer) && !is_array($answer['raw'])) {
            return SprServicesResult::refused('not JSON');
        }
        if ($answer !== [] && array_keys($answer) !== range(0, count($answer) - 1)) {
            return SprServicesResult::refused('not a list');
        }
        if (count($answer) >= self::LIMIT) return SprServicesResult::refused('full page');
        foreach ($answer as $row) {
            if (!is_array($row)) return SprServicesResult::refused('a row that is not a record');
            if (!is_int($row['clientId'] ?? null)) return SprServicesResult::refused('a row with no integer clientId');
            if ($row['clientId'] !== $clientId) return SprServicesResult::refused('a row for another client');
            if (!is_int($row['id'] ?? null)) return SprServicesResult::refused('a row with no integer id');
            if (!is_int($row['status'] ?? null)) return SprServicesResult::refused('a row with no integer status');
        }
        return SprServicesResult::read($answer);
    }

    /** Why a GET answered null, from the client's last error: a fixed reason, never its response or cURL message. */
    private static function failure($crm): string
    {
        $last = method_exists($crm, 'getLastError') ? $crm->getLastError() : [];
        if (!is_array($last)) $last = [];
        if (isset($last['curl_error']) && $last['curl_error'] !== '') return 'no connection';
        if (is_int($last['http_code'] ?? null) && $last['http_code'] > 0) return 'HTTP ' . $last['http_code'];
        return 'failed';
    }

    /** A throwable's class. An anonymous class's name carries its file after a NUL byte: that part is left out. */
    private static function className(\Throwable $e): string
    {
        $name = get_class($e);
        $nul  = strpos($name, "\0");
        return $nul === false ? $name : substr($name, 0, $nul);
    }
}

/** What SprServices::read() and ::check() give: ok() and why() always; rows() only after ok() answered true. */
final class SprServicesResult implements \IteratorAggregate, \Countable, \JsonSerializable
{
    /** @var bool */
    private $ok;
    /** @var string */
    private $why;
    /** @var array|null */
    private $rows;

    private function __construct(bool $ok, string $why, ?array $rows)
    {
        $this->ok   = $ok;
        $this->why  = $why;
        $this->rows = $rows;
    }

    public static function read(array $rows): self
    {
        return new self(true, '', $rows);
    }

    public static function refused(string $why): self
    {
        return new self(false, $why, null);
    }

    public function ok(): bool
    {
        return $this->ok;
    }

    public function why(): string
    {
        return $this->why;
    }

    public function rows(): array
    {
        if (!$this->ok || $this->rows === null) throw new SprServicesNotRead('services not read: ' . $this->why);
        return $this->rows;
    }

    public function getIterator(): \Traversable
    {
        throw new \LogicException('a services result is not iterated: iterate rows(), after testing ok()');
    }

    public function count(): int
    {
        throw new \LogicException('a services result is not counted: count rows(), after testing ok()');
    }

    #[\ReturnTypeWillChange]
    public function jsonSerialize()
    {
        throw new \LogicException('a services result is not sent: send rows() or null');
    }

    public function __isset($name): bool
    {
        throw new \LogicException('a services result has no field to test: test ok(), then read rows() or why()');
    }

    public function __get($name)
    {
        throw new \LogicException('a services result has no field to read: read ok(), why() and rows() after ok()');
    }
}

final class SprServicesNotRead extends \RuntimeException
{
}

/**
 * N-SP5: WaAutoReplyService::getCrm()'s lines, VERBATIM (3dceff8 lib/WaAutoReplyService.php:696-700, indentation
 * included): the test, the client built, the closing brace. They read $this->config, so they run as a method of a
 * class of this script's own, with a public $config and $crm, inside the same try … catch (\Throwable $e) {} (:694,
 * :701). That class alone is strict: it is evaluated with its own declare(strict_types=1) at its head, as the file it
 * comes from declares (:2), so trim() of a number or an array throws and the catch swallows it — no client. The reader
 * itself is one file on stdin and declares nothing: a declare at its top would bind every call it makes.
 */
const SPR_S6_LINES = <<<'SPR_S6'
            $url = trim($this->config['crm_base_url'] ?? $this->config['ucrm_base_url'] ?? '');
            $key = trim($this->config['crm_api_key'] ?? $this->config['ucrm_api_key'] ?? '');
            if ($url && $key) {
                $this->crm = new \CrmApiClient($url, $key);
            }
SPR_S6;

/** The copied lines as getCrm() runs them: a class with $config and $crm, the try and its catch, strict. */
function spr_s6_class(): string
{
    static $made = null;
    if ($made === null) {
        eval("declare(strict_types=1);\nfinal class SprS6Probe\n{\n    public \$config = [];\n    public \$crm = null;\n"
            . "    public function build(): void\n    {\n        try {\n" . SPR_S6_LINES . "\n        } catch (\\Throwable \$e) {}\n    }\n}\n");
        $made = 'SprS6Probe';
    }
    return $made;
}

/** Whether the copied lines build S6's client over $config. \CrmApiClient must be loaded; its constructor asks nothing. */
function spr_s6_built(array $config): bool
{
    $c = spr_s6_class();
    $p = new $c();
    $p->config = $config;
    $p->build();
    return $p->crm instanceof \CrmApiClient;
}

// The comparison case loads the rule without running the reader (root docs/83 §7.1).
if (defined('SPR_RULE_ONLY')) return;

if (PHP_SAPI !== 'cli') { exit(2); }
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$daysArg = (string)($argv[3] ?? '');
$afterArg = (string)($argv[4] ?? '');
$token = (string)($argv[5] ?? '');
$now = time();
if ($root === '' || $data === '' || !preg_match('/^([1-9]|[12][0-9]|30)$/', $daysArg) || !preg_match('/^[01]$/', $afterArg)
    || !preg_match('/^[0-9a-f]{12}$/', $token) || count($argv) !== 6
    || !is_file($root . '/lib/PluginConfig.php') || !is_file($root . '/lib/CrmApiClient.php')) {
    fwrite(STDERR, "services-path-readings: give the plugin's root, its data directory, a number of days (1-30), 0 or 1 for --after, and the run's token\n");
    exit(2);
}
$days = (int)$daysArg; $after = $afterArg === '1';
$sinceTs = $now - $days * 86400;
const KAMPALA = 'Africa/Kampala';
/** At most this many uCRM GETs in one run; then what was not read is named, and the reading is PARTIAL. */
const MAX_GETS = 3000;
/** At most this many seconds of reading; then what was not read is named, and it is PARTIAL. */
const MAX_SECONDS = 1200;
/** This many uCRM requests in a row with no connection, and the run stops asking (each may take up to 30 s). */
const BREAKER = 3;
/** The sample: the most recent numbers that wrote in, each identified as the worker does. */
const SAMPLE = 100;
/** The WhatsApp roles' lines (N-SU2), the two of them N-SU6 reads, and a message that is a placeholder, not text. */
const ROLES = ['sales', 'support', 'account'];
const READ_ROLES = ['sales', 'support'];
const MEDIA_ONLY = ['[IMAGE]', '[VIDEO]', '[STICKER]', '[DOCUMENT]', '[AUDIO]'];
/** And at most this many clients for each status code the full list shows, for at most MAX_CODES codes. */
const PER_CODE = 3;
const MAX_CODES = 10;
/** The full lists: this many rows a page, at most this many pages (a longer list is PARTIAL). */
const LIST_PAGE = 500;
const LIST_PAGES = 20;
/** N-SP6: at most this many applications read; past it, the rest are counted not reached, and it is PARTIAL. */
const APPS_MAX = 500;
/** N-SP7: at most this many records read of the clients with a live service the client list leaves out; past it, not read. */
const UNLISTED_MAX = 50;
/** The codes (c) asks for and (b) probes; and the live ones (ExistingCustomer::LIVE_STATUSES). */
const CODES = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
const LIVE = [1, 3];
/** N-SP6: 2 is ended; 5 is where End service leaves a service (root docs/83 §7.1 N-SP6). A client with no row at a
 *  LIVE code is "not ended" when a row is at any code but these, and "none live" when every row is at one of them. */
const ENDED = [2, 5];
/** Q11 (root docs/83 §5, decided 2 Jan 2027): the one code that may read "refused by uCRM", never "none exists", and
 *  only under N-SP4's rule. It may share no code with LIVE or ENDED, the plugin's codes: checked at run time. */
const REFUSABLE = [9];
/** The paths these readings use, and nothing else. */
const CRM_PATHS = '#^(clients\?(phone|search)=[0-9]{9}&limit=10'
    . '|clients/[1-9][0-9]{0,9}(/services)?'
    . '|clients/services\?clientId=[1-9][0-9]{0,9}(&limit=100|&statuses\[\]=[0-9]&limit=100|&status\[\]=1|&statuses\[\]=1)'
    . '|clients/services\?limit=500&offset=[0-9]{1,5}'
    . '|clients/services\?statuses\[\]=[0-9]&limit=1'
    . '|clients\?limit=500&offset=[0-9]{1,5})$#';
/** The four keys S6's lines read. */
const S6_KEYS = ['crm_base_url', 'ucrm_base_url', 'crm_api_key', 'ucrm_api_key'];

$missed = 0; $partial = 0; $inconclusive = 0; $notices = 0; $owner = []; $affected = [];
function line(string $s = ''): void { echo $s, "\n"; }
function head(string $s): void { line(); line('== ' . $s . ' =='); $GLOBALS['reading'] = preg_match('/^(N-SP[0-9])/', $s, $m) ? $m[1] : ''; }
function affected(): void { $GLOBALS['affected'][($GLOBALS['reading'] ?? '') !== '' ? $GLOBALS['reading'] : 'the run'] = true; }
function notRead(string $why): void { $GLOBALS['missed']++; affected(); line('  NOT READ — ' . $why); }
function partly(string $why): void { $GLOBALS['partial']++; affected(); line('  PARTIAL — ' . $why); }
function indeterminate(string $why): void { $GLOBALS['inconclusive']++; affected(); line('  INDETERMINATE — ' . $why); }
function forOwner(string $s): void { $GLOBALS['owner'][] = $s; }
/** Every reading made: no reading NOT READ, PARTIAL or INDETERMINATE, and no PHP notice — the last line's and exit 0's
 *  condition, and the first of Part U's three (root docs/83 §7.3). */
function allMade(): bool { return $GLOBALS['missed'] === 0 && $GLOBALS['partial'] === 0 && $GLOBALS['inconclusive'] === 0 && $GLOBALS['notices'] === 0; }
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
function counts(array $c, ?array $order = null): string
{
    if ($c === []) return 'none';
    if ($order !== null) { $o = []; foreach ($order as $k) if (isset($c[$k])) $o[$k] = $c[$k]; foreach ($c as $k => $n) if (!isset($o[$k])) $o[$k] = $n; $c = $o; }
    else ksort($c);
    return implode(' · ', array_map(fn($k, $n) => "$k: $n", array_keys($c), $c));
}
function bump(&$c, $k, int $n = 1): void { if (!is_array($c)) $c = []; $c[$k] = ($c[$k] ?? 0) + $n; }
/** A line's id as the log may print it (scripts/standing-readings.php:136): a word with at most four digits, or "other". */
function safeChannel($c): string { return is_string($c) && strlen($c) <= 20 && preg_match('/^[a-z]+(-[0-9]{1,4})?$/', $c) ? $c : (($c === '' || $c === null) ? '(none)' : 'other'); }
/** A why() as the log may print it: "read" for none (the read was had), the rule's own words, "HTTP <code>" or
 *  "threw <class>"; anything else "another reason (not printed)". */
function safeWhy(string $w): string
{
    static $words = ['', 'no client', 'no uCRM client', 'no connection', 'failed', 'not a list', 'not JSON', 'full page',
        'a row that is not a record', 'a row with no integer clientId', 'a row for another client', 'a row with no integer id',
        'a row with no integer status'];
    if (in_array($w, $words, true)) return $w === '' ? 'read' : $w;
    if (preg_match('/^HTTP [0-9]{1,3}$/', $w)) return $w;
    if (preg_match('/^threw [A-Za-z_\\\\][A-Za-z0-9_\\\\]{0,80}$/', $w)) return $w;
    return 'another reason (not printed)';
}

// ── the installed plugin ─────────────────────────────────────────────────────────────────────────────────────────────
head('services-path-readings — the run');
$libs = ['PluginConfig', 'TenantProfile', 'CrmApiClient', 'DishNetTools', 'StaffJobsGate', 'CustomerStanding', 'ExistingCustomer',
         'WinBack', 'InstallAuth', 'NotifyGate', 'ChannelRegistry', 'NoAiList', 'StaffDirectory'];
$have = [];
foreach ($libs as $c) {
    $have[$c] = false;
    if (!is_file($root . '/lib/' . $c . '.php')) continue;
    try { require_once $root . '/lib/' . $c . '.php'; $have[$c] = class_exists($c); } catch (Throwable $e) { $have[$c] = false; }
}
$missing = array_keys(array_filter($have, fn($x) => !$x));
line('  the installed plugin\'s classes this reader calls: ' . ($missing === [] ? 'all present' : 'MISSING ' . implode(', ', $missing)));
if ($missing !== []) { line('== done: the installed plugin is not the one this reader reads — send the log =='); exit(3); }
$installedRule = is_file($root . '/lib/UcrmClientServices.php');
line('  the installed lib/UcrmClientServices.php (F-109-S1): ' . ($installedRule ? 'present' : 'absent (before deployment, as expected)')
    . ($after ? ' — --after: it reads every sampled client beside this script\'s copy' : ($installedRule ? ' — run again with --after to compare it with this script\'s copy' : '')));
if ($after && !$installedRule) { line('== done: --after needs the installed lib/UcrmClientServices.php — send the log =='); exit(3); }
if ($after) {
    try { require_once $root . '/lib/UcrmClientServices.php'; } catch (Throwable $e) { }
    if (!class_exists('UcrmClientServices') || !method_exists('UcrmClientServices', 'read')) { line('== done: the installed lib/UcrmClientServices.php has no UcrmClientServices::read — send the log =='); exit(3); }
}
$config = PluginConfig::read($root, $data);
$unreadSettings = [];
foreach ([$root . '/data/config.json', $data . '/config.json', $data . '/kyc_config.json'] as $f) if (is_file($f) && !is_readable($f)) $unreadSettings[] = basename(dirname($f)) . '/' . basename($f);
if ($unreadSettings !== []) line('  NOTE: settings file(s) the book\'s owner cannot read: ' . implode(', ', $unreadSettings) . ' — every setting below is read without them');
$tenantId = '?';
try { $tenantId = TenantProfile::current($config, $data)->id(); } catch (Throwable $e) { $tenantId = 'unreadable'; }
line('  the tenant profile: ' . preg_replace('/[^a-z0-9_-]/', '?', (string)$tenantId));
$tz = new DateTimeZone(KAMPALA);
$fmt = fn(int $ts): string => (new DateTime('@' . $ts))->setTimezone($tz)->format('Y-m-d H:i');
line('  now ' . $fmt($now) . ' Kampala · the numbers that wrote in since ' . $fmt($sinceTs) . ' Kampala (' . $days . ' day' . ($days === 1 ? '' : 's') . '), the most recent ' . SAMPLE);
line('  limits: ' . (MAX_SECONDS % 60 === 0 ? (MAX_SECONDS / 60) . ' minutes' : MAX_SECONDS . ' seconds') . ', ' . MAX_GETS . ' uCRM GETs, ' . BREAKER . ' requests in a row with no connection; '
    . 'full lists ' . LIST_PAGES . ' pages of ' . LIST_PAGE . '; N-SP6 ' . APPS_MAX . ' applications');

// ── uCRM, by GET only, through the plugin's own client ──────────────────────────────────────────────────────────────
/** Every method of the plugin's client that could write, or reach anything but a GET: refused, and counted. */
trait SprOnlyReads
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
}
/**
 * The plugin's uCRM client, held to GET on these readings' paths, each asked once. A fresh clone per request, so its
 * last error is that request's own; kept with the answer, as a kind only (an HTTP code, or a word for no connection),
 * never uCRM's body or cURL's message. A 2xx that is not JSON is passed on as the plugin's client gives it, its body
 * blanked. Past a limit it asks nothing more: the path is "cut", answered null with no error, and never remembered.
 */
final class SprCrm extends CrmApiClient
{
    use SprOnlyReads;
    /** Failed requests by the kind of path, then by the kind of failure. */
    public array $why = [];
    public int $gets = 0, $refused = 0, $failed = 0, $memo = 0, $limited = 0, $streak = 0;
    public float $secs = 0.0, $slowest = 0.0;
    public bool $tripped = false;
    private array $cache = [], $err = [], $cut = [], $bad = [], $last = [];
    private CrmApiClient $inner;
    private float $t0;
    public function __construct(CrmApiClient $inner, float $t0) { parent::__construct('', ''); $this->inner = $inner; $this->t0 = $t0; }
    public function isConfigured(): bool { return $this->inner->isConfigured(); }
    public function withTimeouts(int $connectSeconds, int $totalSeconds): CrmApiClient { return $this; }
    public function getLastError(): array { return $this->last; }
    /** Why this run stops asking, or null. */
    public function stopWhy(): ?string
    {
        if ($this->tripped) return 'uCRM stopped answering (' . BREAKER . ' requests in a row found no connection)';
        if ($this->gets >= MAX_GETS) return 'this run\'s limit of ' . MAX_GETS . ' uCRM requests was reached';
        if (microtime(true) - $this->t0 >= MAX_SECONDS) return 'this run\'s time limit of ' . (MAX_SECONDS % 60 === 0 ? (MAX_SECONDS / 60) . ' minutes' : MAX_SECONDS . ' seconds') . ' was reached';
        return null;
    }
    public function get(string $path): ?array
    {
        if (!preg_match(CRM_PATHS, $path)) { $this->refused++; $this->bad[$path] = true; $this->last = []; return null; }
        if (array_key_exists($path, $this->cache)) { $this->memo++; $this->last = $this->err[$path]; return $this->cache[$path]; }
        if ($this->stopWhy() !== null) { if (!isset($this->cut[$path])) $this->limited++; $this->cut[$path] = true; $this->bad[$path] = true; $this->last = []; return null; }
        $this->gets++;
        $c = $this->inner->withTimeouts(5, 30);   // a fresh clone: its last error is this request's alone
        $t = microtime(true);
        $r = $c->get($path);
        $t = microtime(true) - $t; $this->secs += $t; if ($t > $this->slowest) $this->slowest = $t;
        $e = $c->getLastError();
        $kept = [];
        if ($r === null) {
            $this->failed++; $this->bad[$path] = true;
            if (isset($e['curl_error'])) {
                $kept = ['curl_error' => self::kindOf($e)];
                if (++$this->streak >= BREAKER) $this->tripped = true;
            } else {
                $this->streak = 0;
                $code = (int)($e['http_code'] ?? 0);
                if ($code > 0) $kept = ['http_code' => $code];
            }
            $this->failedAs($path, self::kindOf($e));
        } else {
            $this->streak = 0;
            if (count($r) === 1 && array_key_exists('raw', $r) && !is_array($r['raw'])) { $r = ['raw' => '']; $this->bad[$path] = true; $this->failedAs($path, 'a 2xx that is not JSON'); }
        }
        $this->cache[$path] = $r; $this->err[$path] = $kept; $this->last = $kept;
        return $r;
    }
    /** Was this path not asked, because a limit was reached first? */
    public function cut(string $path): bool { return isset($this->cut[$path]); }
    /** Did this path's request fail: refused, cut, no connection, an HTTP error, or a 2xx that is not JSON? */
    public function bad(string $path): bool { return isset($this->bad[$path]); }
    /** The error this path's request left (a kind only), or [] for an answer. */
    public function errorOf(string $path): array { return $this->err[$path] ?? []; }
    protected function no(): void { $this->refused++; throw new LogicException('this reader only reads'); }
    public static function family(string $p): string
    {
        if (strncmp($p, 'clients?phone', 13) === 0 || strncmp($p, 'clients?search', 14) === 0) return 'number searches';
        if (strncmp($p, 'clients?limit', 13) === 0) return 'the client list';
        if (preg_match('#^clients/[0-9]+$#', $p)) return 'client records';
        if (preg_match('#^clients/[0-9]+/services$#', $p)) return 'services by clients/{id}/services';
        if (strncmp($p, 'clients/services?clientId=', 26) === 0) return 'services by clients/services?clientId=';
        // the probe by code (N-SP4 (b), and its control): CRM_PATHS's form, statuses[]=k&limit=1 and nothing else
        if (preg_match('#^clients/services\?statuses\[\]=[0-9]&limit=1$#', $p)) return 'services asked by code';
        if (strncmp($p, 'clients/services?', 17) === 0) return 'the services list';
        return 'other';
    }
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
$crmBad = [];
foreach ((new ReflectionClass('SprCrm'))->getMethods(ReflectionMethod::IS_PUBLIC) as $m) {
    if ($m->isStatic() || in_array($m->getName(), ['__construct', 'getBaseUrl', 'getAppKey', 'getAuthHeader'], true)) continue;
    if ($m->getDeclaringClass()->getName() !== 'SprCrm') $crmBad[] = 'SprCrm::' . $m->getName();
}
if ($crmBad !== []) { line('  the plugin\'s uCRM client has method(s) this reader does not hold to GET: ' . implode(', ', $crmBad) . ' — the reader stops, nothing was read'); line('== done: the reader does not know this uCRM client =='); exit(3); }
$t0 = microtime(true);
$crm = new SprCrm(CrmApiClient::fromUcrm($root, $config), $t0);
line('  uCRM: ' . ($crm->isConfigured() ? 'configured — asked by GET only, on these readings\' paths' : 'NOT configured'));

// ── the copy of the book ─────────────────────────────────────────────────────────────────────────────────────────
$book = $data . '/plugin.sqlite3';
$copyDir = null; $bk = null; $bookNote = '';
register_shutdown_function(static function () use (&$copyDir, &$bk): void {
    $bk = null; $GLOBALS['bk'] = null; $GLOBALS['store'] = null; $GLOBALS['tools'] = null;
    if ($copyDir !== null && is_dir($copyDir)) { foreach (glob($copyDir . '/*') ?: [] as $f) @unlink($f); @rmdir($copyDir); }
});
$tmp = rtrim((string)(getenv('TMPDIR') ?: '/tmp'), '/');   // the wrapper sets it, and removes any copy left by an interrupted run
if (!is_file($book)) $bookNote = 'there is no book in the data directory';
else {
    try {
        $size = (int)@filesize($book); $free = (int)@disk_free_space($tmp);
        if ($free < $size * 3 + 67108864) $bookNote = 'the container\'s temporary folder has too little space for a copy of the book';
        else {
            $copyDir = $tmp . '/sp-book-' . bin2hex(random_bytes(6));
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
/** The book's kyc_config as SqliteStore::load('kyc_config.json') serves it (a flat table: row 0's JSON), or null unread. */
$bookKyc = null; $bookKycWord = 'not read (no copy of the book)';
if ($bk !== null) {
    if (!$hasTable('kyc_config')) { $bookKyc = []; $bookKycWord = 'absent (no kyc_config table): read as no settings'; }
    else {
        $raw = $bk->query('SELECT data FROM [kyc_config] WHERE id = 0 LIMIT 1')->fetchColumn();
        $dec = $raw === false ? null : json_decode((string)$raw, true);
        $bookKyc = is_array($dec) ? $dec : [];
        $bookKycWord = $raw === false ? 'no row: read as no settings' : (is_array($dec) ? 'read' : 'not JSON: read as no settings');
    }
}
line('  the book\'s kyc_config (the screens, the webhooks, the KYC cancel, cron_maintenance and cron_sync read it): ' . $bookKycWord);

/** What the tools are given for a store: the client index from the copy, and nothing else. */
final class SprIndexStore
{
    public int $refused = 0;
    public ?int $rows = null;
    private $bk; private bool $has; private ?array $cache = null;
    public function __construct($bk, bool $has) { $this->bk = $bk; $this->has = $has; }
    public function load(string $file): array
    {
        if ($file !== 'client_search_index.json') { $this->refused++; throw new LogicException('this reader reads only the client index'); }
        if ($this->cache !== null) return $this->cache;
        if ($this->bk === null || !$this->has) { $this->rows = 0; return $this->cache = []; }
        $this->cache = $this->bk->query('SELECT * FROM client_search_index ORDER BY id ASC')->fetchAll(PDO::FETCH_ASSOC) ?: [];
        $this->rows = count($this->cache);
        return $this->cache;
    }
    public function __call($m, $a) { $this->refused++; throw new LogicException('this reader only reads'); }
}
$store = new SprIndexStore($bk, $hasTable('client_search_index'));
$tools = new DishNetTools($store, $config, $root);
$rp = new ReflectionProperty('DishNetTools', 'crm');
$rp->setAccessible(true);
$rp->setValue($tools, $crm);

/** A word for a setting's value, never the value. */
function valueWord(array $cfg, string $k): string
{
    if (!array_key_exists($k, $cfg)) return 'absent';
    $v = $cfg[$k];
    if ($v === null) return 'null';
    if (!is_string($v)) return 'not a string';
    $t = trim($v);
    if ($t === '') return 'empty after trim';
    if ($t === '0') return '"0" after trim';
    return 'set';
}

// ── N-SP1 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-SP1 — which configuration CrmApiClient::fromUcrm uses (manual, or ucrm.json), as a word');
section(function () use ($root, $config, $bookKyc) {
    $word = function (?array $cfg) use ($root): string {
        if ($cfg === null) return 'not read';
        try { $c = CrmApiClient::fromUcrm($root, $cfg); }
        catch (Throwable $e) { return 'the installed code threw ' . get_class($e) . ' (its text is not printed)'; }
        if (!$c->isConfigured()) return 'none (neither manual settings nor ucrm.json)';
        $h = $c->getAuthHeader();
        return $h === 'x-auth-token' ? 'manual (crm_base_url and crm_auth_token)' : ($h === 'X-Auth-App-Key' ? 'ucrm.json (the plugin\'s app key)' : 'another form');
    };
    // Each configuration as its callers build it (READ, 3dceff8): PluginConfig::load (run_worker.php:31, ai_tools.php:56);
    // the book's kyc_config alone (public.php:512 for the screens and S4, the webhooks, cron_maintenance.php:65 for S5,
    // cron_sync.php:38); and the book's kyc_config with PluginConfig under it (cron/customer_reminders.php:31, S3).
    $w1 = $word($config); $w2 = $word($bookKyc); $w3 = $word($bookKyc === null ? null : ($bookKyc + $config));
    line('  PluginConfig — the worker (run_worker.php:31) and ai_tools: ' . $w1);
    line('  the book\'s kyc_config — the screens, the webhooks, the KYC cancel (S4), cron_maintenance (S5) and cron_sync: ' . $w2);
    line('  the book\'s kyc_config with PluginConfig under it — the reminders job (S3): ' . $w3);
    line('  this reader asks uCRM with the first (as the worker does)');
    forOwner('N-SP1: PluginConfig (the worker, ai_tools) — ' . $w1 . '; the book\'s kyc_config (the screens, the webhooks, S4, S5, cron_sync) — ' . $w2
        . '; the book\'s over PluginConfig (the reminders job, S3) — ' . $w3);
});

// ── N-SP5 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-SP5 — the switches N-SU1 did not read; S6\'s client; ai_tools_token (words only)');
section(function () use ($root, $data, $config, $bookKyc) {
    $sw = []; $ind = [];
    $one = function (string $name, string $key, callable $read, ?array $cfg) use (&$sw, &$ind): void {
        if ($cfg === null) { line('  ' . $name . ' (' . $key . '): NOT READ (no copy of the book)'); $ind[] = $name; $sw[] = $name . ' not read'; return; }
        $on = $read($cfg); $c1 = $read([$key => '1'] + $cfg); $c0 = $read([$key => '0'] + $cfg);
        line('  ' . $name . ' (' . $key . '): ' . ($on ? 'ON' : 'off') . ' — its controls: an in-memory "1" reads ' . ($c1 ? 'on' : 'OFF') . ', "0" reads ' . ($c0 ? 'ON' : 'off'));
        if (!$c1 || $c0) { $ind[] = $name; $sw[] = $name . ' ' . ($on ? 'ON' : 'off') . ' (its controls do not hold)'; }
        else $sw[] = $name . ' ' . ($on ? 'ON' : 'off');
    };
    $one('Part U', 'customer_standing_enabled', fn($c) => CustomerStanding::on($c, $data), $config);
    $one('Part E', 'existing_customer_enabled', fn($c) => ExistingCustomer::on($c, $data), $config);
    // Part V: the reminders job reads the book's kyc_config, then PluginConfig under it (cron/customer_reminders.php:31),
    // and WinBack tests it with its own private truthy() (lib/WinBack.php:48, :169-172)
    $truthy = new ReflectionMethod('WinBack', 'truthy'); $truthy->setAccessible(true);
    $one('Part V', 'winback_ended_enabled', fn($c) => $truthy->invoke(null, $c['winback_ended_enabled'] ?? null), $bookKyc === null ? null : ($bookKyc + $config));
    // the shadow: the worker's settings (run_worker.php:31) and its own test (workers/AiReplyWorker.php:849)
    $one('the shadow', 'ai_shadow_compare', fn($c) => !empty($c['ai_shadow_compare']), $config);
    // install authorisation: the API handlers' $config, the book's kyc_config (public.php:512), and InstallAuth::enabled
    $one('install authorisation', 'install_auth_enabled', fn($c) => InstallAuth::enabled($c, $data), $bookKyc);
    if ($bookKyc !== null) line('  the reminders job (win-back) runs on this install: ' . (NotifyGate::applies(NotifyGate::REMINDERS, $bookKyc + $config, $data) ? 'yes' : 'no (NotifyGate: not this tenant)'));

    // S6: WaAutoReplyService::getCrm(), from the copied lines, over the book's kyc_config (wa_webhook.php:44, :221;
    // cron_wa_sync.php:28, :198; api_whatsapp.php:202)
    $src = @file_get_contents($root . '/lib/WaAutoReplyService.php');
    $at = is_string($src) ? strpos($src, SPR_S6_LINES . "\n") : false;
    $lineNo = $at === false ? 0 : substr_count(substr($src, 0, $at), "\n") + 1;
    line('  S6\'s lines (WaAutoReplyService::getCrm): this reader\'s copy ' . ($at === false ? 'is NOT FOUND in the installed file' : 'matches the installed file, byte for byte, at :' . $lineNo . '-' . ($lineNo + 4)));
    $ctlYes = spr_s6_built(['crm_base_url' => 'http://control.invalid', 'crm_api_key' => 'control']);
    $ctlNo = spr_s6_built([]);
    $ctlStrict = spr_s6_built(['crm_base_url' => 12, 'crm_api_key' => 'control']);
    line('  its controls: both keys set builds a client — ' . ($ctlYes ? 'yes' : 'NO') . '; none set — ' . ($ctlNo ? 'YES' : 'no') . '; a number as the URL (strict types: trim() throws, the catch swallows it) — ' . ($ctlStrict ? 'YES' : 'no'));
    $s6 = 'not read';
    if ($bookKyc === null) { $ind[] = 'S6'; line('  S6\'s client: NOT READ (no copy of the book)'); }
    else {
        $words = [];
        foreach (S6_KEYS as $k) $words[] = $k . ' ' . valueWord($bookKyc, $k);
        line('  the book\'s kyc_config: ' . implode(' · ', $words));
        if ($at === false || !$ctlYes || $ctlNo || $ctlStrict) { $ind[] = 'S6'; $s6 = 'not known'; line('  S6\'s client built: not known (the copy or its controls do not hold)'); }
        else { $s6 = spr_s6_built($bookKyc) ? 'yes' : 'no'; line('  S6\'s client built: ' . $s6 . ($s6 === 'yes' ? ' — S6 is reached: getCrm() gives a client, so its services reads run' : ' — S6 is not reached: getCrm() gives none')); }
    }
    $tok = valueWord($config, 'ai_tools_token');
    $tok = in_array($tok, ['absent', 'null'], true) ? 'absent' : ($tok === 'empty after trim' ? 'empty' : 'set');
    line('  ai_tools_token (PluginConfig): ' . $tok);
    if ($ind !== []) indeterminate('not read, or its controls do not hold: ' . implode(', ', $ind));
    forOwner('N-SP5: ' . implode('; ', $sw) . '; S6\'s client built: ' . $s6 . '; ai_tools_token ' . $tok . ($ind !== [] ? ' — INDETERMINATE (' . implode(', ', $ind) . ')' : ''));
});

// ── the sample ─────────────────────────────────────────────────────────────────────────────────────────────────────
$sample = [];        // client id => where it came from: 'chat' or 'code <k>'
$fromChats = 0;
$sampleLost = 0;     // the chat numbers whose client was not identified or not read (as N-SU2 counts them lost): N-SP3, N-SP4
$sampleRead = false; // true only once the sample is read to its end: NOT READ, or a stop in it, leaves N-SP3 and N-SP4 PARTIAL
head('the sample — the clients identified for the most recent numbers that wrote in, as N-SU6 draws them');
$GLOBALS['reading'] = 'the sample';   // what it cannot read, and a stop in it, are named "the sample": the owner's lines, the last line
section(function () use (&$bk, $hasTable, $config, $data, $sinceTs, $tools, $crm, $store, &$sample, &$fromChats, &$sampleLost, &$sampleRead) {
    if ($bk === null) { notRead('the book was not read: no number to identify'); forOwner('the sample: NOT READ (the book)'); return; }
    if (!$crm->isConfigured()) { notRead('uCRM is not configured for the plugin'); forOwner('the sample: NOT READ (uCRM not configured)'); return; }
    if (!$hasTable('wa_conversations') || !$hasTable('wa_messages')) { notRead('the book has no wa_conversations or wa_messages table'); forOwner('the sample: NOT READ (no chat tables)'); return; }
    // A line's role, and the lines set apart, as N-SU2 reads them (scripts/standing-readings.php:553-563)
    $roleOf = []; $quiet = [];
    foreach (ROLES as $r) $roleOf[$r] = $r;
    if (ChannelRegistry::enabled($config, $data)) {
        if (!$hasTable('wa_channels')) { notRead('the channel registry is on and the book has no wa_channels table: no line\'s role can be read'); forOwner('the sample: NOT READ (no wa_channels)'); return; }
        foreach ($bk->query('SELECT channel_id, role, status, ai_enabled FROM wa_channels') as $r) {
            $roleOf[(string)$r['channel_id']] = (string)$r['role'];
            $st = (string)$r['status'];
            if ($st !== 'active') $quiet[(string)$r['channel_id']] = in_array($st, ['paused', 'disabled', 'retired'], true) ? $st : 'not active';
            elseif ((int)$r['ai_enabled'] !== 1) $quiet[(string)$r['channel_id']] = 'the assistant is off there';
        }
    }
    // The worker's own gates before a turn, on Uganda (StaffJobsGate): an active staff member's number, and the
    // assistant-off list, each read from the copy by the installed class's own rule (scripts/standing-readings.php:564-577)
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
    $phones = []; $unmapped = []; $apart = [];
    foreach ($chats as $c) {
        $role = $roleOf[(string)$c['channel']] ?? null;
        if ($role === null || !in_array($role, ROLES, true)) { bump($unmapped, safeChannel($c['channel'])); continue; }
        if (isset($quiet[(string)$c['channel']])) { bump($apart, 'line ' . safeChannel($c['channel']) . ' (' . $quiet[(string)$c['channel']] . ')'); continue; }
        $ph = (string)$c['phone'];
        if ($ug && StaffDirectory::activeStaffByPhone($staffRows, $ph, $tenant) !== null) { bump($apart, 'a staff member\'s number'); continue; }
        if ($noAi !== null && $noAi->listedId($ph) !== null) { bump($apart, 'on the assistant-off list'); continue; }
        if ((int)$c['with_text'] === 0) { bump($apart, 'only photos, videos, stickers, documents or voice notes'); continue; }
        if (!in_array($role, READ_ROLES, true)) { bump($apart, 'the accounts line (N-SU6 reads sales and support only)'); continue; }
        if (!in_array($ph, $phones, true)) $phones[] = $ph;
    }
    $all = count($phones);
    $kinds = []; $read = 0; $stopped = 0; $stop = null; $gone = 0;
    foreach (array_slice($phones, 0, SAMPLE) as $ph) {
        if ($stop === null) $stop = $crm->stopWhy();
        if ($stop !== null) { $stopped++; continue; }
        $read++;
        $needle = substr((string)preg_replace('/[^0-9]/', '', (string)$ph), -9);
        if (strlen((string)preg_replace('/[^0-9]/', '', (string)$ph)) < 9) { bump($kinds, 'too short to look up'); continue; }
        $id = $tools->identifyCustomerByPhone((string)$ph);
        if (empty($id['ok'])) $k = 'look-up failed';
        elseif ($crm->bad('clients?phone=' . $needle . '&limit=10') || $crm->bad('clients?search=' . $needle . '&limit=10')) $k = 'look-up failed';
        elseif (!empty($id['data']['found'])) {
            $cid = (int)($id['data']['customer']['id'] ?? 0);
            $rec = 'clients/' . $cid;
            // no id: the record GET answered a 2xx that is not JSON, or one without an id, and replaced the index row
            // (DishNetTools::identifyCustomerByPhone); N-SU2 counts it lost (scripts/standing-readings.php:522)
            if ($cid <= 0) $k = 'one client, no id';
            // the record not read (a failure, or this run's limits), as N-SU2 leaves it out; a 404 is an answer: kept
            elseif ($crm->bad($rec) && ($crm->errorOf($rec)['http_code'] ?? 0) !== 404) $k = 'one client, its record not read';
            else { $k = 'one client'; if ($crm->bad($rec)) $gone++; if (!isset($sample[$cid])) { $sample[$cid] = 'chat'; } }
        }
        elseif (($id['data']['reason'] ?? '') === 'ambiguous') $k = 'several clients';
        else $k = 'no client';
        bump($kinds, $k);
    }
    $fromChats = count($sample);
    line('  ' . count($chats) . ' chat(s) with a message from the customer'
        . ($unmapped !== [] ? '; on other lines, not a WhatsApp role and not read (' . counts($unmapped) . ')' : ''));
    if ($apart !== []) line('  set apart, as N-SU6 sets them apart: ' . counts($apart));
    line('  ' . $all . ' number(s) wrote in on the sales and support lines (a number counts once, however many chats it has); ' . $read . ' read (the most recent ' . SAMPLE . ' at most)'
        . ($all > SAMPLE ? ' — ' . ($all - SAMPLE) . ' older number(s) left out, as the sample\'s size asks' : ''));
    line('  the client index: ' . ($store->rows === null ? 'not asked' : ($store->rows === 0 ? 'EMPTY OR ABSENT in the copy — every number was looked up in uCRM' : $store->rows . ' row(s)')));
    line('  who each number is (DishNetTools::identifyCustomerByPhone): ' . counts($kinds, ['one client', 'one client, its record not read', 'several clients', 'no client', 'one client, no id', 'too short to look up', 'look-up failed']));
    if ($gone > 0) line('  of the clients: ' . $gone . ' that uCRM no longer has (404): sampled from the client index row, as the worker keeps it');
    line('  ' . $fromChats . ' distinct client(s) from the chats');
    if ($stopped > 0) partly($stopped . ' number(s) not looked up: ' . $stop);
    if (($kinds['look-up failed'] ?? 0) > 0) partly($kinds['look-up failed'] . ' look-up(s) failed (uCRM gave no answer to the number search): those numbers are not in the sample');
    if (($kinds['one client, its record not read'] ?? 0) > 0) partly($kinds['one client, its record not read'] . ' client(s) found whose record could not be read: not in the sample, as N-SU6 leaves them out');
    $noId = $kinds['one client, no id'] ?? 0;
    if ($noId > 0) partly($noId . ' client(s) found whose record gave no id (a 2xx that is not JSON, or a record without an id): not in the sample, as N-SU6 leaves them out');
    $sampleLost = $stopped + ($kinds['look-up failed'] ?? 0) + ($kinds['one client, its record not read'] ?? 0) + $noId;
    $sampleRead = true;
    forOwner('the sample: ' . $read . ' of ' . min($all, SAMPLE) . ' number(s) read, ' . $fromChats . ' client(s) from the chats' . ($stopped > 0 ? ' — PARTIAL (' . $stop . ')' : '')
        . (($kinds['look-up failed'] ?? 0) > 0 ? ' — PARTIAL (' . $kinds['look-up failed'] . ' look-up(s) failed)' : '')
        . (($kinds['one client, its record not read'] ?? 0) > 0 ? ' — PARTIAL (' . $kinds['one client, its record not read'] . ' record(s) not read)' : '')
        . ($noId > 0 ? ' — PARTIAL (' . $noId . ' record(s) without an id)' : ''));
});

/**
 * Every row of a uCRM list, page by page: [rows, note]; rows is null when page 1 gave nothing usable. The note is '' for
 * a list read to its end, else why it is incomplete: a page that failed, was not a list or was cut by this run's
 * limits, the first page again (the offset not honoured), or LIST_PAGES full pages read.
 */
function pages(SprCrm $crm, string $base): array
{
    $all = []; $first = null;
    for ($i = 0; $i < LIST_PAGES; $i++) {
        $path = $base . '?limit=' . LIST_PAGE . '&offset=' . ($i * LIST_PAGE);
        $rows = $crm->get($path);
        if ($rows === null) {
            $why = $crm->cut($path) ? 'not asked (' . ($crm->stopWhy() ?? 'this run\'s limits') . ')' : SprCrm::kindOf($crm->errorOf($path));
            return [$i === 0 ? null : $all, 'page ' . ($i + 1) . ': ' . $why];
        }
        if (count($rows) === 1 && array_key_exists('raw', $rows) && !is_array($rows['raw'])) return [$i === 0 ? null : $all, 'page ' . ($i + 1) . ' is not JSON'];
        if ($rows !== [] && array_keys($rows) !== range(0, count($rows) - 1)) return [$i === 0 ? null : $all, 'page ' . ($i + 1) . ' is not a list'];
        if ($rows === []) return [$all, ''];
        $sig = md5((string)json_encode($rows[0]));
        if ($i > 0 && $sig === $first) return [$all, 'uCRM gave the first page again on page ' . ($i + 1) . ' (the offset is not honoured)'];
        if ($i === 0) $first = $sig;
        foreach ($rows as $r) $all[] = $r;
        if (count($rows) < LIST_PAGE) return [$all, ''];
    }
    return [$all, LIST_PAGES . ' pages of ' . LIST_PAGE . ' read and the list goes on'];
}

// ── N-SP4 (b): the full services list, the codes it does not show, the probe form's control at those it shows ────────
// Q11's run-time check (root docs/83 §5): a code REFUSABLE shares with LIVE or ENDED is never refused, nor is any other
// while one does; N-SP4 is then INDETERMINATE and says so
$refClash = array_values(array_intersect(REFUSABLE, array_merge(LIVE, ENDED)));
$refusable = $refClash === [] ? REFUSABLE : [];
$bRows = null; $bNote = 'not read'; $bBy = []; $bCount = []; $bCodes = []; $bOdd = 0; $hidden = []; $none = []; $probeBad = [];
$ctlAsked = []; $ctlBad = []; $ctlNo = [];   // the probe form's control: codes asked; a request not had; no row at k
// (round 22: $ctlNo also takes a row at k with no integer clientId or id, which cannot be matched against the list)
$ctlLacks = [];   // round 21: the codes at which the control's row (at its code) is one the full list lacks
$ctlOdd = [];     // round 22: the codes at which the control's row (at its code) has no integer clientId or id
$bDone = false;   // round 23: (b) read to its last line: with the list read, not stopped on an error (N-SP7 below)
head('N-SP4 (b) — the full services list; each code 0-9 it does not show, and the probe form\'s control at each it shows');
section(function () use ($crm, $refusable, &$bRows, &$bNote, &$bBy, &$bCount, &$bCodes, &$bOdd, &$hidden, &$none, &$probeBad, &$ctlAsked, &$ctlBad, &$ctlNo, &$ctlLacks, &$ctlOdd, &$sample, &$bDone) {
    if (!$crm->isConfigured()) { notRead('uCRM is not configured for the plugin'); return; }
    [$bRows, $bNote] = pages($crm, 'clients/services');
    if ($bRows === null) { notRead('the full services list could not be read: ' . $bNote); return; }
    foreach ($bRows as $r) {
        if (!is_array($r) || !is_int($r['clientId'] ?? null) || !is_int($r['id'] ?? null) || !is_int($r['status'] ?? null)) { $bOdd++; continue; }
        $bBy[$r['clientId']][$r['status']][] = $r['id'];
        bump($bCount, $r['clientId']);
        bump($bCodes, $r['status']);
    }
    ksort($bCodes);
    line('  ' . count($bRows) . ' service row(s) read' . ($bNote === '' ? ', to the list\'s end' : '') . '; by code: ' . counts($bCodes) . ($bOdd > 0 ? '; ' . $bOdd . ' row(s) with no integer clientId, id or status, not counted' : ''));
    if ($bNote !== '') partly('the full list is incomplete: ' . $bNote . ' — "missing", "cut" and "none exists" below are INDETERMINATE');
    $added = [];
    foreach (CODES as $k) {
        if (isset($bCodes[$k])) continue;
        $p = 'clients/services?statuses[]=' . $k . '&limit=1';
        $r = $crm->get($p);
        if ($r === null) { $probeBad[$k] = $crm->cut($p) ? 'not asked' : SprCrm::kindOf($crm->errorOf($p)); continue; }
        $res = null;
        if ($r === []) { $none[] = $k; continue; }
        $row = (array_keys($r) === range(0, count($r) - 1) && is_array($r[0] ?? null)) ? $r[0] : null;
        if ($row === null || !is_int($row['status'] ?? null)) { $probeBad[$k] = 'an answer that is not a list of records'; continue; }
        if ($row['status'] !== $k) { $probeBad[$k] = 'statuses[] ignored (a row of another code)'; continue; }
        $hidden[] = $k;
        if (is_int($row['clientId'] ?? null) && $row['clientId'] > 0 && !isset($sample[$row['clientId']])) { $sample[$row['clientId']] = 'code ' . $k; bump($added, $k); }
    }
    // the probe form's control (root docs/83 §5): at each code 0-9 the full list shows, the same request must return a
    // row at that code (a code past 9 cannot be asked: the path takes one digit). Its clients are not sampled. Round
    // 21: that row, with an integer clientId and id, is one the full list must hold for that client at that code; where
    // it does not, the code is in $ctlLacks (Q11 and N-SP7 below: the list then lacks a row uCRM holds). Round 22: a
    // row with no integer clientId or id cannot be matched against the list, so it is not known to be held: the control
    // does not hold there ($ctlNo, as a row the rule refuses in (a) or (c)), and its code is in $ctlOdd (N-SP7 below);
    // the next branch keeps its own tests, so that each branch reads alone
    foreach (CODES as $k) {
        if (!isset($bCodes[$k])) continue;
        $p = 'clients/services?statuses[]=' . $k . '&limit=1';
        $ctlAsked[] = $k;
        $r = $crm->get($p);
        if ($r === null) { $ctlBad[$k] = $crm->cut($p) ? 'not asked' : SprCrm::kindOf($crm->errorOf($p)); continue; }
        $row = ($r !== [] && array_keys($r) === range(0, count($r) - 1) && is_array($r[0] ?? null)) ? $r[0] : null;
        if ($r === []) $ctlNo[$k] = 'no row';
        elseif ($row === null || !is_int($row['status'] ?? null)) $ctlNo[$k] = 'an answer that is not a list of records';
        elseif ($row['status'] !== $k) $ctlNo[$k] = 'a row of another code';
        elseif (!is_int($row['clientId'] ?? null) || !is_int($row['id'] ?? null)) { $ctlNo[$k] = 'a row with no integer clientId or id'; $ctlOdd[] = $k; }
        elseif (is_int($row['clientId'] ?? null) && is_int($row['id'] ?? null) && !in_array($row['id'], $bBy[$row['clientId']][$k] ?? [], true)) $ctlLacks[] = $k;
    }
    if ($hidden !== []) line('  the full list LEAVES OUT code(s) ' . implode(', ', $hidden) . ': asked by code, uCRM holds a service at each');
    // "none exists" asked by code is INDETERMINATE while the full list is incomplete, or while the probe form's control
    // (asked above) does not hold or was asked at no code: the form's empty answer then proves nothing
    $nq = [];
    if ($bNote !== '') $nq[] = 'the full list is incomplete';
    if ($ctlNo !== [] || $ctlBad !== []) $nq[] = 'the probe form\'s control does not hold';
    if ($ctlAsked === []) $nq[] = 'the probe form\'s control was shown at no code';
    if ($none !== []) line('  asked by code, none exists at: ' . implode(', ', $none) . ($nq !== [] ? ' (INDETERMINATE: ' . implode('; ', $nq) . ')' : ''));
    // an HTTP 400 at a code in REFUSABLE is held back: N-SP4 below judges it by Q11's rule, and prints this PARTIAL
    // there when the rule does not hold (root docs/83 §5); every other code asking did not settle is PARTIAL here
    $o = []; $held = [];
    foreach ($probeBad as $k => $w) { if ($w === 'HTTP 400' && in_array($k, $refusable, true)) $held[] = $k; else $o[] = $k . ' (' . $w . ')'; }
    if ($held !== []) line('  asked by code, HTTP 400 at: ' . implode(', ', $held) . ' — judged in N-SP4 below, by root docs/83 §5\'s rule for a code uCRM refuses');
    if ($o !== []) partly('code(s) not settled by asking: ' . implode(', ', $o));
    $c = [];
    foreach ($ctlNo + $ctlBad as $k => $w) $c[$k] = $k . ' (' . $w . ')';
    ksort($c);
    line('  the probe form\'s control, at each code 0-9 the full list shows: ' . ($ctlAsked === [] ? 'none to ask' : ($c === [] ? 'a row at each (' . implode(', ', $ctlAsked) . ')' : 'not shown at ' . implode(', ', $c))));
    if ($ctlLacks !== []) line('  the full list LACKS the row the probe form\'s control returned at code(s) ' . implode(', ', $ctlLacks));
    // the sample's second part: at most PER_CODE clients for each code the full list shows, the lowest ids first
    $codesUsed = 0;
    foreach (array_keys($bCodes) as $k) {
        if ($codesUsed >= MAX_CODES) break;
        $codesUsed++;
        $ids = [];
        foreach ($bBy as $cid => $byCode) if (isset($byCode[$k])) $ids[] = $cid;
        sort($ids);
        $n = 0;
        foreach ($ids as $cid) { if ($n >= PER_CODE) break; if (isset($sample[$cid])) continue; $sample[$cid] = 'code ' . $k; $n++; }
        if ($n > 0) bump($added, $k, $n);
    }
    line('  added to the sample from the full list: ' . ($added === [] ? 'none' : counts($added)) . ' (by code: at most ' . PER_CODE . ' a code it shows, and the first client asked by a code it leaves out)');
    $bDone = true;
});

// ── N-SP2, N-SP3, N-SP4 (a) (c) (d), and --after: each sampled client ────────────────────────────────────────────────
$per = []; $notReached = 0; $stopAt = null;
section(function () use ($crm, $sample, $after, &$per, &$notReached, &$stopAt) {
    foreach ($sample as $id => $from) {
        if ($stopAt === null) $stopAt = $crm->stopWhy();
        if ($stopAt !== null) { $notReached++; continue; }
        $r = ['from' => $from];
        // N-SP2: the per-client path
        $p2 = 'clients/' . $id . '/services';
        $a2 = $crm->get($p2);
        if ($a2 === null) $r['p2'] = $crm->cut($p2) ? 'not asked' : SprCrm::kindOf($crm->errorOf($p2));
        elseif (count($a2) === 1 && array_key_exists('raw', $a2) && !is_array($a2['raw'])) $r['p2'] = 'a 2xx that is not JSON';
        elseif ($a2 !== [] && array_keys($a2) !== range(0, count($a2) - 1)) $r['p2'] = 'answered: not a list';
        else { $r['p2'] = 'answered: a list'; $r['p2rows'] = $a2; }
        // N-SP3 and N-SP4 (a): the filtered path, by this script's copy of the rule
        $pa = SprServices::path($id);
        $res = SprServices::read($crm, $id);
        $r['a'] = $res; $r['acut'] = $crm->cut($pa);
        if ($after) {
            $inst = null; $instWhy = '';
            try { $inst = UcrmClientServices::read($crm, $id); } catch (Throwable $e) { $instWhy = 'threw ' . get_class($e); }
            // N-SP4 (a) is judged on the installed read with --after (root docs/83 §7.2 step 2); a throw is "not read"
            $r['ai'] = $inst ?? SprServicesResult::refused($instWhy === '' ? 'failed' : 'threw');
            // each side as it happened: "read" when its ok() is true (kept as '', which safeWhy prints "read"), else its
            // own why(), or "failed" when that why() is empty; the installed read's throw is "threw <class>". The
            // fourth field (round 21): both read, and their rows differ (N-SP3's key says so)
            $side = fn($x): string => $x->ok() ? '' : ($x->why() === '' ? 'failed' : $x->why());
            // a null installed result always comes with a throw: under a typed read() (the build's: UcrmServicesResult)
            // a null return is itself a TypeError, caught above; "failed" is only the fallback, a word safeWhy allows
            if ($inst === null) $r['cmp'] = ['differ', $side($res), $instWhy === '' ? 'failed' : $instWhy, false];
            else {
                $same = $inst->ok() === $res->ok() && $inst->why() === $res->why();
                if ($same && $res->ok()) $same = $inst->rows() === $res->rows();
                $r['cmp'] = [$same ? 'agree' : 'differ', $side($res), $side($inst), $inst->ok() && $res->ok() && $inst->rows() !== $res->rows()];
            }
        }
        // (c): each code 0-9
        $r['c'] = [];
        foreach (CODES as $k) {
            $pc = 'clients/services?clientId=' . $id . '&statuses[]=' . $k . '&limit=100';
            $ac = $crm->get($pc);
            if ($ac === null) { $r['c'][$k] = ['failed', $crm->cut($pc) ? 'not asked' : SprCrm::kindOf($crm->errorOf($pc))]; continue; }
            $cr = SprServices::check($ac, $id);
            if (!$cr->ok()) { $r['c'][$k] = ['refused', $cr->why()]; continue; }
            $ids = []; $other = false;
            foreach ($cr->rows() as $row) { if ($row['status'] !== $k) $other = true; $ids[] = $row['id']; }
            $r['c'][$k] = [$other ? 'ignored' : 'read', $ids, array_values(array_unique(array_column($cr->rows(), 'status')))];
        }
        // (d): status[]=1 against statuses[]=1
        $d = [];
        foreach (['status[]=1', 'statuses[]=1'] as $q) {
            $pd = 'clients/services?clientId=' . $id . '&' . $q;
            $ad = $crm->get($pd);
            if ($ad === null) { $d[$q] = $crm->cut($pd) ? 'not asked' : 'failed'; continue; }
            $dr = SprServices::check($ad, $id);
            $d[$q] = $dr->ok() ? $dr->rows() : 'refused';
        }
        if (!is_array($d['status[]=1']) || !is_array($d['statuses[]=1'])) {
            $r['d'] = (in_array('not asked', $d, true) || in_array('failed', $d, true)) ? 'not read' : 'refused by the rule';
        } else {
            $key = function (array $rows): array { $o = []; foreach ($rows as $row) $o[$row['id']] = $row['status']; ksort($o); return $o; };
            $one = $key($d['status[]=1']); $many = $key($d['statuses[]=1']);
            // the client's own codes, from (a): with no row at another code than 1, honoured and ignored look the same
            $telling = $res->ok() && array_diff(array_column($res->rows(), 'status'), [1]) !== [];
            if (array_diff(array_values($many), [1]) !== []) $r['d'] = 'statuses[]=1 itself ignored';
            elseif ($one === $many) $r['d'] = $telling ? 'honoured' : 'not telling (no row at another code)';
            elseif (array_diff(array_values($one), [1]) !== []) $r['d'] = 'ignored';
            else $r['d'] = 'differs';
        }
        $per[$id] = $r;
    }
});

$nSampled = count($sample);
// the sample's line for the owner: the clients the full list added (N-SP4 (b)), and the sample every later reading counts
$nFull = count(array_filter($sample, fn($f) => $f !== 'chat'));
if ($nFull > 0) foreach ($owner as $oi => $os) if (strncmp($os, 'the sample: ', 12) === 0) $owner[$oi] .= '; with ' . $nFull . ' from the full list, ' . $nSampled . ' client(s) in all';
// ── N-SP2 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-SP2 — the per-client path clients/{id}/services, for the sample');
section(function () use ($per, $nSampled, $notReached, $stopAt, $crm) {
    if (!$crm->isConfigured()) { notRead('uCRM is not configured for the plugin'); forOwner('N-SP2: NOT READ'); return; }
    if ($nSampled === 0) { indeterminate('no client in the sample'); forOwner('N-SP2: INDETERMINATE (no client in the sample)'); return; }
    $k = []; $cmp = []; $lost = 0;
    foreach ($per as $id => $r) {
        bump($k, $r['p2']);
        if (in_array($r['p2'], ['not asked'], true) || strncmp($r['p2'], 'no connection', 13) === 0 || $r['p2'] === 'no answer and no error recorded') $lost++;
        if (isset($r['p2rows'])) {
            if (!$r['a']->ok()) bump($cmp, 'the filtered path not read');
            else {
                $f = function (array $rows): ?array { $o = []; foreach ($rows as $row) { if (!is_array($row) || !is_int($row['id'] ?? null)) return null; $o[$row['id']] = $row['status'] ?? null; } ksort($o); return $o; };
                $x = $f($r['p2rows']); $y = $f($r['a']->rows());
                bump($cmp, $x !== null && $x === $y ? 'the same ids and codes' : 'they differ');
            }
        }
    }
    line('  ' . count($per) . ' of ' . $nSampled . ' client(s) asked; by the kind of answer: ' . counts($k));
    if ($cmp !== []) line('  where it answered a list, against the filtered path: ' . counts($cmp));
    $only405 = count($k) === 1 && isset($k['HTTP 405']);
    if ($only405) line('  every one HTTP 405, as on 31 Dec: this path reads no client\'s services here');
    if ($notReached > 0) partly($notReached . ' client(s) not asked: ' . $stopAt);
    // the clients the readings of each client never reached: they stopped on an error (above, "N-SP4: STOPPED")
    $gap = $nSampled - count($per) - $notReached;
    if ($gap > 0) partly($gap . ' client(s) not asked: the readings of each client stopped on an error (above)');
    if ($lost > 0) partly($lost . ' answer(s) not had (no connection, or this run\'s limits)');
    forOwner('N-SP2: ' . counts($k) . ($cmp !== [] ? '; against the filtered path: ' . counts($cmp) : '')
        . ($only405 ? ' — uCRM\'s old per-client path, as on 31 Dec; the fix does not use it' : '') . ($notReached + $lost + $gap > 0 ? ' — PARTIAL' : ''));
});

// ── N-SP3 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
$n3Clean = false;
$n3After = null;   // N-SP3 --after: the clients on which the copy and the installed read differ; null: not made (Part U)
head('N-SP3 — the filtered path clients/services?clientId=N&limit=100, by the rule (this script\'s copy)');
section(function () use ($per, $nSampled, $notReached, $stopAt, $crm, $after, &$n3Clean, &$n3After, $sampleLost, $sampleRead) {
    if (!$crm->isConfigured()) { notRead('uCRM is not configured for the plugin'); forOwner('N-SP3: NOT READ'); return; }
    if ($nSampled === 0) { indeterminate('no client in the sample'); forOwner('N-SP3: INDETERMINATE (no client in the sample' . ($sampleRead ? '' : '; the sample not read') . ')'); return; }
    $why = []; $held = 0; $lost = 0; $refused = 0;
    foreach ($per as $r) {
        $w = $r['a']->ok() ? 'read' : safeWhy($r['a']->why());
        if ($r['acut']) $w = 'not asked (this run\'s limits)';
        bump($why, $w);
        if ($r['a']->ok() && $r['a']->rows() !== []) $held++;
        if (!$r['a']->ok()) { if ($r['acut'] || in_array($r['a']->why(), ['no connection', 'failed', 'no uCRM client'], true) || strncmp($r['a']->why(), 'threw ', 6) === 0) $lost++; else $refused++; }
    }
    line('  ' . count($per) . ' of ' . $nSampled . ' client(s) read; ' . counts($why, ['read']));
    line('  the control, a client whose answer holds a service: ' . $held . ' client(s)');
    if ($notReached > 0) partly($notReached . ' client(s) not read: ' . $stopAt);
    if ($lost > 0) partly($lost . ' read(s) with no answer (no connection, this run\'s limits, or the client)');
    // the sample's own losses (the sample above): those chats' clients are not read here, as N-SU6 marks itself PARTIAL
    if ($sampleLost > 0) partly($sampleLost . ' chat number(s) whose client could not be identified or read: not in the sample (above), so not read here');
    // the sample not read to its end (NOT READ, or stopped on an error): the chats' clients are missing from the reading
    if (!$sampleRead) partly('the sample was not read to its end (above): the clients of the chats it did not reach are not read here');
    $gap = $nSampled - count($per) - $notReached;   // the readings of each client stopped on an error part-way (above)
    if ($gap > 0) partly($gap . ' client(s) not read: the readings of each client stopped on an error (above)');
    if ($held === 0) indeterminate('no client\'s answer holds a service: an empty answer for everyone proves neither the filter nor a service');
    $short = ($notReached + $lost + $sampleLost + $gap > 0) || !$sampleRead;
    $n3Clean = !$short && $refused === 0 && $held > 0;
    $word = $short ? 'PARTIAL' : ($held === 0 ? 'INDETERMINATE' : ($n3Clean ? 'CLEAN' : 'NOT CLEAN'));
    if ($word === 'NOT CLEAN') line('  NOT CLEAN — ' . $refused . ' client(s) refused by the rule (a result: the reasons above)');
    if ($word === 'CLEAN') line('  CLEAN — every sampled client read under the rule, and the control holds');
    forOwner('N-SP3: ' . $word . ' — ' . counts($why, ['read']) . '; control ' . $held . ' client(s) holding a service' . ($sampleLost > 0 ? ' (the sample lost ' . $sampleLost . ' number(s))' : '')
        . ($sampleRead ? '' : ' (the sample not read)') . ($gap > 0 ? ' (' . $gap . ' client(s) not read: stopped on an error)' : ''));
    if ($after) {
        $agree = 0; $differ = [];
        foreach ($per as $r) { if (!isset($r['cmp'])) continue; if ($r['cmp'][0] === 'agree') $agree++; else bump($differ, 'copy "' . safeWhy($r['cmp'][1]) . '", installed "' . safeWhy($r['cmp'][2]) . '"' . (($r['cmp'][3] ?? false) ? ' (their rows differ)' : '')); }
        line('  --after: this script\'s copy and the installed UcrmClientServices::read, on ok(), why() and (when both read) rows(): ' . $agree . ' agree' . ($differ !== [] ? '; DIFFER on ' . array_sum($differ) . ': ' . counts($differ) : ''));
        if ($differ !== []) indeterminate('the copy and the installed read differ: one of them is not the rule');
        $n3After = array_sum($differ);
        forOwner('N-SP3 --after: the copy and the installed read agree on ' . $agree . ($differ !== [] ? ', DIFFER on ' . array_sum($differ) . ' — INDETERMINATE' : ', differ on none'));
    }
});

// ── N-SP4 (a) (c) (d) ──────────────────────────────────────────────────────────────────────────────────────────────
$n4Word = null;   // N-SP4's word (CLEAN, NOT CLEAN, PARTIAL, INDETERMINATE); null: no word (Part U; N-SP6's none live)
$n4Ref = [];      // each code N-SP4 read "refused by uCRM" => the requests at it, for the requests line (below)
head('N-SP4 — status coverage: (a) against (b) and (c); cut pages; (d) status[] against statuses[]');
section(function () use ($per, $nSampled, $notReached, $stopAt, $crm, $after, $bRows, $bNote, $bBy, $bCount, $bCodes, $bOdd, $hidden, $none, $probeBad, $ctlAsked, $ctlBad, $ctlNo, $ctlLacks, $refusable, $refClash, $sampleLost, $sampleRead, &$n4Word, &$n4Ref) {
    if (!$crm->isConfigured()) { notRead('uCRM is not configured for the plugin'); forOwner('N-SP4: NOT READ'); return; }
    // the probe answers N-SP4 (b) held back (HTTP 400 at a code in REFUSABLE): their PARTIAL is printed here, unless
    // Q11's rule holds for that code (below)
    $held = [];
    foreach ($probeBad as $k => $w) if ($w === 'HTTP 400' && in_array($k, $refusable, true)) $held[] = $k;
    $heldPartly = function (array $codes): void { if ($codes !== []) partly('code(s) not settled by asking: ' . implode(', ', array_map(fn($k) => $k . ' (HTTP 400)', $codes))); };
    if ($nSampled === 0) { $heldPartly($held); indeterminate('no client in the sample'); forOwner('N-SP4: INDETERMINATE (no client in the sample' . ($sampleRead ? '' : '; the sample not read') . ')'); return; }
    $bOk = $bRows !== null && $bNote === '';
    $missing = []; $notJudged = 0; $cIgnored = 0; $cRefused = []; $cFailed = 0; $cut = 0; $control = []; $exist = []; $dWords = []; $differ = 0;
    $copyNot = 0;   // round 21: with --after, the clients whose (a) the copy did not read (Q11: an (a) not read)
    // (c) not had, by code and kind; (c)'s control (lacking a row, shown); the codes an (a) or (c) row is at (Q11, and
    // round 21 $contra below)
    $cFailBy = []; $cLacks = []; $cShown = []; $rowAt = [];
    foreach (array_keys($bCodes) as $k) $exist[$k] = true;
    foreach ($hidden as $k) $exist[$k] = true;
    foreach ($per as $id => $r) {
        foreach ($r['c'] as $k => [$st, $v]) {
            if ($st === 'read' && $v !== []) $exist[$k] = true;
            if ($st === 'ignored') $cIgnored++;
            if ($st === 'refused') bump($cRefused, safeWhy($v));
            if ($st === 'failed') { $cFailBy[$k][$v] = ($cFailBy[$k][$v] ?? 0) + 1; $cFailed++; }
        }
        foreach ($r['c'] as $cv) foreach ($cv[2] ?? [] as $s) $rowAt[$s] = true;
        foreach ([$r['a'], $r['ai'] ?? null] as $x) if ($x !== null && $x->ok()) foreach ($x->rows() as $row) $rowAt[$row['status']] = true;
        bump($dWords, $r['d']);
        if ($after && ($r['cmp'][0] ?? 'differ') !== 'agree') $differ++;
        if ($after && !$r['a']->ok()) $copyNot++;
        $aRes = $after ? $r['ai'] : $r['a'];   // --after: (a) is the installed read's answer, the copy's beside it (N-SP3)
        if (!$aRes->ok()) { $notJudged++; continue; }
        $aIds = [];
        foreach ($aRes->rows() as $row) { $aIds[$row['status']][$row['id']] = true; $control[$row['status']] = true; }
        // (c)'s control (root docs/83 §5): at each code this client's (a) holds, (c) there, when read, holds every row
        foreach ($aIds as $k => $set) {
            if (!in_array($k, CODES, true) || !in_array($r['c'][$k][0] ?? '', ['read', 'ignored'], true)) continue;
            if (array_diff(array_keys($set), $r['c'][$k][1]) !== []) bump($cLacks, $k); else $cShown[$k] = true;
        }
        $codes = array_unique(array_merge(CODES, array_keys($bBy[$id] ?? [])));
        foreach ($codes as $k) {
            $want = $bBy[$id][$k] ?? [];
            if (isset($r['c'][$k]) && $r['c'][$k][0] === 'read') $want = array_merge($want, $r['c'][$k][1]);
            foreach (array_unique($want) as $sid) if (!isset($aIds[$k][$sid])) { bump($missing, $k); break; }
        }
        if ($bOk && ($bCount[$id] ?? 0) > count($aRes->rows())) $cut++;
    }
    ksort($missing); ksort($exist); ksort($control);
    // a code found missing has its evidence (another answer holds the row (a) lacks): it needs no control to be NOT CLEAN
    $noControl = array_values(array_diff(array_keys($exist), array_keys($control), array_keys($missing)));
    // (c)'s control, at each code 0-9 that exists (with a control, none found missing): one client's (c) shows it
    $noShown = array_values(array_diff(array_intersect(array_keys($exist), CODES, array_keys($control)), array_keys($cShown), array_keys($missing)));
    $gap = $nSampled - count($per) - $notReached;   // the readings of each client stopped on an error part-way (above)
    // the codes at which the probe form's control returned a row at its code (Q11 needs one at least, as with $cShown),
    // round 22: with an integer clientId and id
    $ctlShown = array_values(array_diff($ctlAsked, array_keys($ctlNo), array_keys($ctlBad)));
    // the codes at which the full list lacks a service row a sampled client's own answer holds (round 19, as N-SP7's
    // $rowsLacking, over every code): a row of its (a), and with --after of the installed read's, or an id of its (c)
    // where (c) honoured the filter, that the full list does not hold for that client at that code — a code the list
    // does not show at all, or a row it lacks at a code it shows. Its names are its own ($lh…): $held above is the
    // probe answers held back, used below
    $listLacks = [];
    foreach ($per as $lhId => $lhR) {
        $lhHeld = [];
        foreach ([$lhR['a'], $lhR['ai'] ?? null] as $lhX) if ($lhX !== null && $lhX->ok()) foreach ($lhX->rows() as $lhRow) $lhHeld[$lhRow['status']][] = $lhRow['id'];
        foreach ($lhR['c'] as $lhK => $lhCv) if ($lhCv[0] === 'read') foreach ($lhCv[1] as $lhSid) $lhHeld[$lhK][] = $lhSid;
        foreach ($lhHeld as $lhK => $lhIds) if (array_diff(array_unique($lhIds), $bBy[$lhId][$lhK] ?? []) !== []) $listLacks[$lhK] = true;
    }
    ksort($listLacks);
    // Q11 (root docs/83 §5): a code at which a request by code answered HTTP 400 reads "refused by uCRM" only when all
    // of these hold in this run; otherwise the first that does not is named, and N-SP4 is INDETERMINATE
    $is400 = fn(string $w): bool => $w === 'HTTP 400';
    $q11 = function (int $k) use ($is400, $refusable, $probeBad, $ctlBad, $ctlNo, $ctlShown, $none, $hidden, $listLacks, $ctlLacks, $per, $notReached, $gap, $cFailBy, $cLacks, $noShown, $cShown, $bOk, $bOdd, $bCodes, $rowAt, $notJudged, $copyNot, $cRefused): string {
        if (!in_array($k, REFUSABLE, true)) return 'code ' . $k . ' is not one uCRM may refuse (REFUSABLE: ' . implode(', ', REFUSABLE) . ')';
        if (!in_array($k, $refusable, true)) return 'REFUSABLE shares a code with LIVE or ENDED, so no code is refused';
        if (in_array($k, array_merge(LIVE, ENDED), true)) return 'code ' . $k . ' is one the plugin relies on (LIVE, ENDED: ' . implode(', ', array_merge(LIVE, ENDED)) . ')';
        // a probe answered with no failure left its code in $none, $hidden, $ctlNo or (b)'s own codes; with (b) not
        // read no probe was asked
        $pw = $probeBad[$k] ?? $ctlBad[$k] ?? (in_array($k, array_merge($none, $hidden), true) || isset($ctlNo[$k]) || isset($bCodes[$k]) ? 'answered' : 'not asked');
        if (!$is400($pw)) return 'the probe at ' . $k . ' did not answer HTTP 400 (' . $pw . ')';
        if ($notReached + $gap > 0) return ($notReached + $gap) . ' sampled client(s) not reached or not judged: their (c) at ' . $k . ' not had';
        $other = [];
        foreach ($per as $r) { $cv = $r['c'][$k] ?? ['failed', 'not asked']; $w = $cv[0] === 'failed' ? $cv[1] : 'answered'; if (!$is400($w)) bump($other, $w); }
        if ($other !== []) return 'not every (c) at ' . $k . ' answered HTTP 400 (' . counts($other) . ')';
        $ob = [];
        foreach ($probeBad + $ctlBad as $j => $w) if ($j !== $k) $ob[] = 'the probe at ' . $j . ' (' . $w . ')';
        foreach ($cFailBy as $j => $by) if ($j !== $k) $ob[] = '(c) at ' . $j . ' (' . array_sum($by) . ' not had)';
        if ($ob !== []) return 'not every other code answered: ' . implode(', ', $ob);
        if ($ctlNo !== []) return 'the probe form\'s control does not hold (no row at ' . implode(', ', array_keys($ctlNo)) . ')';
        if ($ctlShown === []) return 'the probe form\'s control was shown at no code';
        if ($cLacks !== [] || $noShown !== []) return '(c)\'s control does not hold';
        if ($cShown === []) return '(c)\'s control was shown at no code';
        if (!$bOk) return 'the full list was not read to its end';
        // a full list that asking by code shows to leave out a code is no evidence by lacking a row at $k (round 18)
        if ($hidden !== []) return 'the full list leaves out code(s) ' . implode(', ', $hidden) . ' (asked by code): its lack of a row at ' . $k . ' shows nothing';
        // nor is one shown to lack a row a sampled client's own answer holds (round 19): a row at $k itself is the
        // (a) or (c) condition below. Where a sampled client's answer holds the row the probe found at a code left out,
        // this names that code too; the check above is kept for the rest (a probe row whose client is not sampled)
        $lk = array_values(array_diff(array_keys($listLacks), [$k]));
        if ($lk !== []) return 'the full list lacks service row(s) a sampled client\'s own answer holds, at code(s) ' . implode(', ', $lk) . ': its lack of a row at ' . $k . ' shows nothing';
        // nor one that lacks the row the probe form's control returned at a code it shows (round 21: its client
        // need not be sampled)
        if ($ctlLacks !== []) return 'the full list lacks the row the probe form\'s control returned at code(s) ' . implode(', ', $ctlLacks) . ': its lack of a row at ' . $k . ' shows nothing';
        if ($bOdd > 0) return 'the full list holds ' . $bOdd . ' row(s) with no integer clientId, id or status (not counted): a row at ' . $k . ' is not ruled out';
        if (isset($bCodes[$k])) return 'the full list holds a row at ' . $k;
        if (isset($rowAt[$k])) return 'an (a) or (c) answer holds a row at ' . $k;
        // round 21: with --after, the copy's (a) too, though (a) is judged on the installed read: the rows the copy
        // did not read are not known
        if ($notJudged > 0 || $cRefused !== [] || $copyNot > 0) return 'an (a) or (c) answer not read: a row at ' . $k . ' is not ruled out';
        return '';
    };
    $at400 = [];
    foreach ($probeBad + $ctlBad as $k => $w) if ($is400($w)) $at400[$k] = true;
    foreach ($cFailBy as $k => $by) if (isset($by['HTTP 400'])) $at400[$k] = true;
    ksort($at400);
    $refused = []; $refWhy = [];
    foreach (array_keys($at400) as $k) { $w = $q11($k); if ($w === '') $refused[] = $k; else $refWhy[$k] = $w; }
    foreach ($refused as $k) unset($probeBad[$k]);   // settled: never "not settled by asking", nor "none exists at"
    foreach ($refused as $k) $cFailed -= array_sum($cFailBy[$k] ?? []);   // uCRM's refusal: not a (c) answer "not had"
    foreach ($refused as $k) $n4Ref[$k] = count($per) + 1;   // the probe and each sampled client's (c): all asked
    $refSays = $refused === [] ? '' : '; code ' . implode(', ', $refused) . ' refused by uCRM';
    line('  ' . count($per) . ' of ' . $nSampled . ' client(s) asked; judged (their (a) read): ' . (count($per) - $notJudged));
    if ($after) line('  --after: (a) is judged on the installed UcrmClientServices::read');
    line('  missing, by code (clients whose (a) lacks a row (b) or (c) holds): ' . ($missing === [] ? 'none' : counts($missing)) . ($bOk ? '' : ' — (b) incomplete: INDETERMINATE'));
    line('  cut (clients whose (b) holds more rows than their (a)): ' . ($bOk ? $cut : 'INDETERMINATE ((b) incomplete)'));
    line('  codes that exist (b, the codes asked one by one, or c): ' . ($exist === [] ? 'none' : implode(', ', array_keys($exist))) . '; a control (a sampled client whose (a) holds that code) at: ' . ($control === [] ? 'none' : implode(', ', array_keys($control))));
    // asking by code said none exists at a code an answer holds a service at ((a) too: a code an (a) row holds exists;
    // round 21: any row of an (a) or (c) answer, as Q11's $rowAt reads them, so a (c) ignoring the filter and with
    // --after the copy's (a) too; (d)'s rows are not kept, so not counted)
    $contra = array_values(array_intersect($none, array_keys($exist + $control + $rowAt)));
    // "none exists" only with (b) to its end, every probe settled, and the probe form's control holding at each code,
    // asked at one code at least (with none asked, the form's empty answers prove nothing), and never while asking by
    // code said none where an answer holds a service (round 19: its empty answers then prove nothing either; (b)'s own
    // line says what asking said, before the sample is read)
    $noneSays = $bOk && $probeBad === [] && $ctlNo === [] && $ctlBad === [] ? ($none === [] ? 'none' : implode(', ', $none)) : 'INDETERMINATE';
    if ($ctlAsked === []) $noneSays = 'INDETERMINATE';
    if ($contra !== []) $noneSays = 'INDETERMINATE';
    line('  none exists at: ' . $noneSays);
    if ($refused !== []) line('  refused by uCRM at: ' . implode(', ', $refused) . ' (HTTP 400 to each of the ' . (count($per) + 1) . ' request(s) at it; every other code answered)');
    // (c)'s failures by code and kind (root docs/83 §5's controls); uCRM's refusal apart, never counted as not read
    $cf = []; $cu = []; $cuN = 0;
    ksort($cFailBy);
    foreach ($cFailBy as $k => $by) {
        ksort($by); $o = [];
        foreach ($by as $w => $n) $o[] = $w . ' ×' . $n;
        if (in_array($k, $refused, true)) { $cu[] = 'at ' . $k . ': ' . implode(', ', $o); $cuN += array_sum($by); } else $cf[] = 'at ' . $k . ': ' . implode(', ', $o);
    }
    line('  (c) by code: ' . ($cIgnored > 0 ? 'statuses[] IGNORED in ' . $cIgnored . ' answer(s) (a row of another code)' : 'statuses[] honoured in every answer read') . ($cRefused !== [] ? '; refused by the rule: ' . counts($cRefused) : '') . ($cFailed > 0 ? '; ' . $cFailed . ' not read (' . implode('; ', $cf) . ')' : '')
        . ($cu !== [] ? '; ' . $cuN . ' refused by uCRM (' . implode('; ', $cu) . '), not counted as not read' : ''));
    line('  (d) status[]=1 against statuses[]=1: ' . counts($dWords, ['honoured', 'ignored', 'differs', 'not telling (no row at another code)']));
    $ind = [];
    if (!$bOk) $ind[] = '(b) incomplete';
    if ($probeBad !== []) $ind[] = 'code(s) not settled by asking';
    if ($cIgnored > 0) $ind[] = 'uCRM ignores statuses[] with clientId';
    if ($cRefused !== []) $ind[] = '(c) answer(s) refused by the rule';
    if (($dWords['refused by the rule'] ?? 0) > 0) $ind[] = '(d) answer(s) refused by the rule';
    if (($dWords['statuses[]=1 itself ignored'] ?? 0) > 0) $ind[] = '(d): uCRM ignores statuses[]=1 with clientId';
    if ($noControl !== []) $ind[] = 'no control at code(s) ' . implode(', ', $noControl);
    if ($notJudged > 0) $ind[] = $notJudged . ' client(s) whose (a) was not read';
    if ($exist === []) $ind[] = 'no code exists anywhere';
    if ($differ > 0) $ind[] = '--after: the copy and the installed read differ on ' . $differ . ' client(s)';
    if ($contra !== []) $ind[] = 'asked by code, uCRM said none exists at ' . implode(', ', $contra) . ', yet an answer holds a service there';
    if ($refClash !== []) $ind[] = 'REFUSABLE shares code(s) ' . implode(', ', $refClash) . ' with LIVE or ENDED: no code is read "refused by uCRM"';
    foreach ($refWhy as $k => $w) $ind[] = 'HTTP 400 at code ' . $k . ', not "refused by uCRM": ' . $w;
    if ($ctlNo !== []) $ind[] = 'the probe form shows no row where the list shows one, at code(s) ' . implode(', ', array_keys($ctlNo));
    if ($ctlBad !== []) $ind[] = 'the probe form\'s control not had at code(s) ' . implode(', ', array_map(fn($k, $w) => $k . ' (' . $w . ')', array_keys($ctlBad), $ctlBad));
    if ($bRows !== null && $ctlAsked === [] && $exist !== []) $ind[] = 'the probe form\'s control was shown at no code (the full list shows no code 0-9 to ask it at)';
    if ($cLacks !== []) $ind[] = '(c) at a code a client\'s (a) holds lacks one of those rows (clients, by code: ' . counts($cLacks) . ')';
    if ($noShown !== []) $ind[] = '(c)\'s control not shown at code' . (count($noShown) > 1 ? 's ' : ' ') . implode(', ', $noShown);
    foreach ($ind as $w) indeterminate($w);
    $heldPartly(array_values(array_diff($held, $refused)));
    $lost = $notReached + $cFailed + ($dWords['not read'] ?? 0) + $sampleLost + $gap;
    if ($notReached > 0) partly($notReached . ' client(s) not asked: ' . $stopAt);
    if ($cFailed > 0 || ($dWords['not read'] ?? 0) > 0) partly(($cFailed + ($dWords['not read'] ?? 0)) . ' (c) or (d) answer(s) not had');
    if ($sampleLost > 0) partly($sampleLost . ' chat number(s) whose client could not be identified or read: not in the sample (above), so not judged here');
    if (!$sampleRead) partly('the sample was not read to its end (above): the clients of the chats it did not reach are not judged here');
    if ($gap > 0) partly($gap . ' client(s) not judged: the readings of each client stopped on an error (above)');
    $short = $lost > 0 || !$sampleRead;
    $clean = $ind === [] && !$short && $missing === [] && $cut === 0;
    $word = $ind !== [] ? 'INDETERMINATE' : ($short ? 'PARTIAL' : ($clean ? 'CLEAN' : 'NOT CLEAN'));
    $n4Word = $word;
    if ($word === 'CLEAN') line('  CLEAN — no code missing, no cut page, a control at each code that exists' . $refSays);
    if ($word === 'NOT CLEAN') line('  NOT CLEAN — ' . ($missing !== [] ? 'code(s) missing: ' . counts($missing) : 'no code missing') . '; cut: ' . $cut . ' (a result)');
    // (b) incomplete: no row missing is not known, and rows found missing are a floor
    forOwner('N-SP4: ' . $word . ' — missing ' . ($missing === [] ? ($bOk ? 'none' : 'not known') : counts($missing) . ($bOk ? '' : ', at least')) . '; cut ' . ($bOk ? $cut : 'not known')
        . '; codes that exist ' . ($exist === [] ? 'none' : implode(', ', array_keys($exist))) . '; none exists at ' . $noneSays . $refSays
        . '; (d) ' . counts($dWords, ['honoured', 'ignored', 'differs', 'not telling (no row at another code)']) . ' ("honoured", "ignored", "differs" and "not telling" are for the reminders and decide nothing, root docs/83 §5)' . ($ind !== [] ? ' — INDETERMINATE: ' . implode('; ', $ind) : '') . ($short ? ' — PARTIAL' : '')
        . ($sampleLost > 0 ? ' (the sample lost ' . $sampleLost . ' number(s))' : '') . ($sampleRead ? '' : ' (the sample not read)')
        . ($gap > 0 ? ' (' . $gap . ' client(s) not judged: stopped on an error)' : ''));
});

// ── N-SP7 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-SP7 — uCRM\'s own leads (isLead) holding a live service (1 or 3)');
section(function () use ($crm, $bRows, $bNote, $bBy, $bCodes, $bOdd, $bDone, $hidden, $none, $probeBad, $ctlAsked, $ctlBad, $ctlNo, $ctlLacks, $ctlOdd, $per, $nSampled, $notReached, $after) {
    // with --after, the owner line's Q3 is for comparison: the run before deployment settles Q3 (root docs/83 §7.1)
    $q3c = $after ? ' (for comparison: the run before deployment settles Q3)' : '';
    if (!$crm->isConfigured()) { notRead('uCRM is not configured for the plugin'); forOwner('N-SP7: NOT READ — Q3: (1)' . $q3c); return; }
    $stop = $crm->stopWhy();
    if ($stop !== null) { partly('not read: ' . $stop); forOwner('N-SP7: PARTIAL, not read (' . $stop . ') — Q3: (1)' . $q3c); return; }
    [$cl, $note] = pages($crm, 'clients');
    if ($cl === null) { notRead('the client list could not be read: ' . $note); forOwner('N-SP7: NOT READ (the client list) — Q3: (1)' . $q3c); return; }
    $live = [];
    foreach ($bBy as $cid => $byCode) foreach (LIVE as $k) if (isset($byCode[$k])) $live[$cid] = true;
    $leads = 0; $absent = 0; $leadLive = 0; $n = 0; $clOdd = 0;
    foreach ($cl as $c) {
        if (!is_array($c) || !is_int($c['id'] ?? null)) { $clOdd++; continue; }
        $n++;
        $f = CustomerStanding::leadFlag(['_raw' => $c]);
        if ($f === null) { $absent++; continue; }
        if ($f === true) { $leads++; if (isset($live[$c['id']])) $leadLive++; }
    }
    line('  ' . $n . ' client(s) read' . ($note === '' ? ', to the list\'s end' : '') . ($clOdd > 0 ? '; ' . $clOdd . ' row(s) with no integer id, not counted' : '') . '; isLead true: ' . $leads . '; isLead absent: ' . $absent . '; clients with a live service (the full services list): ' . count($live));
    // A client with a live service that the client list leaves out (archived, say: root docs/81 N-E4) is never counted
    // above: its own record is read (clients/{id}, memoised, at most UNLISTED_MAX), its isLead as leadFlag reads it; a
    // record not read (a failure, a 404, this run's limits, past UNLISTED_MAX, an id no path of this reader takes)
    // leaves whether it is a lead not known.
    $listed = [];
    foreach ($cl as $c) if (is_array($c) && is_int($c['id'] ?? null)) $listed[$c['id']] = true;
    $unlisted = array_values(array_diff(array_keys($live), array_keys($listed)));
    sort($unlisted);
    $ul = ['isLead true' => 0, 'isLead false' => 0, 'isLead absent' => 0, 'not read' => 0];
    foreach ($unlisted as $i => $cid) {
        $rec = ($i < UNLISTED_MAX && $cid > 0 && $cid <= 9999999999) ? $crm->get('clients/' . $cid) : null;
        if (!is_array($rec) || ($rec['id'] ?? null) !== $cid) { $ul['not read']++; continue; }
        $f = CustomerStanding::leadFlag(['_raw' => $rec]);
        if ($f === null) { $ul['isLead absent']++; $absent++; }
        elseif ($f === true) { $ul['isLead true']++; $leads++; $leadLive++; }
        else $ul['isLead false']++;
    }
    line('  of the clients with a live service, in the client list: ' . (count($live) - count($unlisted)) . ' of ' . count($live)
        . ($unlisted === [] ? '' : '; not in it: ' . count($unlisted) . ' — their own records' . (count($unlisted) > UNLISTED_MAX ? ' (the first ' . UNLISTED_MAX . ' asked)' : '') . ': ' . counts(array_filter($ul), array_keys($ul))));
    line('  uCRM leads holding a live service: ' . $leadLive);
    $ctl = $leads > 0 && count($live) > 0;   // the control, as the two INDETERMINATE lines below judge it
    line('  the control (at least one lead, at least one client with a live service): ' . ($ctl ? 'holds' : 'does not hold'));
    $ind = [];
    if ($ul['not read'] > 0) $ind[] = $ul['not read'] . ' client(s) with a live service are not in the client list and their record was not read: whether any is a lead is not known';
    if ($note !== '') $ind[] = 'the client list is incomplete: ' . $note;
    if ($clOdd > 0) $ind[] = $clOdd . ' row(s) of the client list could not be read (no integer id): not counted from the list (a client with a live service among them is read from its own record, above)';
    if ($bRows === null || $bNote !== '') $ind[] = 'the full services list is incomplete';
    // round 23: (b) read, then stopped on an error: its rows, the codes asked one by one and the control part-read
    if ($bRows !== null && !$bDone) $ind[] = 'N-SP4 (b) stopped on an error (above): the full services list is not known to hold every live code';
    if ($bOdd > 0) $ind[] = $bOdd . ' row(s) of the full services list could not be read (no integer clientId, id or status): a live service there is not counted';
    // Is every live row in the full services list? A live code asked by code and found (hidden), or one a sampled
    // client's own answer holds ((a), or (c) at that code) that the full list does not show, is left out of it; a live
    // service row such an answer holds and the full list lacks for that client is too; a live code the full list does
    // not show that asking did not settle is not known. A sampled client whose own answer was not read ((a), or (c)
    // at a live code refused or failed) cannot be checked against the full list: its live rows are not known. Round
    // 22: nor can a (c) at a live code that ignored its filter, whose rows are not taken below ($cIgn: its codes).
    // Round 23: at any code 0-9, since an answer that ignored its filter may hold a row at a live code; and so a (c)
    // the rule refused at a code not live ($cRef), and a (d) the rule refused or that ignored statuses[]=1 ($dNot:
    // (d)'s rows are not taken either). A (c) that failed at a code not live holds no row
    $seen = []; $rowsLacking = []; $unread = 0; $cIgn = []; $cRef = []; $dNot = [];
    foreach ($per as $cid => $r) {
        $aRes = $after && isset($r['ai']) ? $r['ai'] : $r['a'];
        $cBad = false;
        foreach (LIVE as $k) if (isset($r['c'][$k]) && in_array($r['c'][$k][0], ['refused', 'failed'], true)) $cBad = true;
        foreach ($r['c'] as $k => $cv) if ($cv[0] === 'ignored') $cIgn[$k] = true;
        foreach ($r['c'] as $k => $cv) if ($cv[0] === 'refused' && !in_array($k, LIVE, true)) $cRef[$k] = true;
        if (in_array($r['d'], ['refused by the rule', 'statuses[]=1 itself ignored'], true)) bump($dNot, $r['d']);
        if (!$aRes->ok() || $cBad) $unread++;
        $held = [];
        if ($aRes->ok()) foreach ($aRes->rows() as $row) $held[$row['status']][] = $row['id'];
        foreach (LIVE as $k) if (isset($r['c'][$k]) && $r['c'][$k][0] === 'read') foreach ($r['c'][$k][1] as $sid) $held[$k][] = $sid;
        foreach (LIVE as $k) {
            if (empty($held[$k])) continue;
            $seen[$k] = true;
            if (isset($bCodes[$k]) && array_diff(array_unique($held[$k]), $bBy[$cid][$k] ?? []) !== []) $rowsLacking[$k] = true;
        }
    }
    $hl = array_values(array_unique(array_merge(array_intersect($hidden, LIVE), array_diff(array_keys($seen), array_keys($bCodes)))));
    sort($hl); ksort($rowsLacking);
    $lu = array_values(array_intersect(array_keys($probeBad), LIVE));
    // round 23: a live code the full list does not show is settled by asking's "none" only while the probe form's
    // control holds, asked at one code at least (as N-SP4 (b)'s "none exists": else its empty answer proves nothing)
    $lz = $ctlNo !== [] || $ctlBad !== [] || $ctlAsked === [] ? array_values(array_intersect($none, LIVE)) : [];
    // round 23: an answer by code whose rows are not taken, that may hold a live row: the probe at a code not live (a
    // live one is $lu), its control at any code the full list shows, where it gave a row of another code or is not a
    // list of records; a failure, or the control's "no row", holds none
    $pu = [];
    foreach ($probeBad as $k => $w) if (!in_array($k, LIVE, true) && in_array($w, ['statuses[] ignored (a row of another code)', 'an answer that is not a list of records'], true)) $pu[$k] = $w;
    foreach ($ctlNo as $k => $w) if (in_array($w, ['a row of another code', 'an answer that is not a list of records'], true)) $pu[$k] = $w;
    ksort($pu); ksort($cRef);
    $gap = $nSampled - count($per) - $notReached;   // the readings of each client stopped on an error part-way (above)
    if ($hl !== []) $ind[] = 'the full services list leaves out live code(s) ' . implode(', ', $hl);
    if ($rowsLacking !== []) $ind[] = 'the full services list lacks live service row(s) a sampled client\'s own answer holds, at code(s) ' . implode(', ', array_keys($rowsLacking));
    // round 21: so does the live row the probe form's control returned (N-SP4 (b)), its client sampled or not
    $cll = array_values(array_intersect($ctlLacks, LIVE));
    if ($cll !== []) $ind[] = 'the full services list lacks the live service row the probe form\'s control returned at code(s) ' . implode(', ', $cll);
    // round 22: nor is a live row the control returned with no integer clientId or id known to be held (N-SP4 (b))
    $cod = array_values(array_intersect($ctlOdd, LIVE));
    if ($cod !== []) $ind[] = 'the probe form\'s control returned a live service row with no integer clientId or id at code(s) ' . implode(', ', $cod);
    if ($lu !== []) $ind[] = 'live code(s) ' . implode(', ', $lu) . ' not settled by asking: the full services list does not show them';
    if ($unread > 0) $ind[] = $unread . ' sampled client(s) whose own answer could not be read ((a), or (c) at a live code): the full services list is not checked against them';
    ksort($cIgn);
    if ($cIgn !== []) $ind[] = 'a sampled client\'s (c) ignored its filter, at code(s) ' . implode(', ', array_keys($cIgn));
    if ($lz !== []) $ind[] = 'asking by code said none at live code(s) ' . implode(', ', $lz) . ', which the full services list does not show: the probe form\'s control ' . ($ctlAsked === [] ? 'was shown at no code' : 'does not hold');
    if ($pu !== []) $ind[] = 'asking by code (the probe or its control) gave an answer not checked for a live row, at code(s) ' . implode(', ', array_map(fn($k, $w) => $k . ' (' . $w . ')', array_keys($pu), $pu));
    if ($cRef !== []) $ind[] = 'a sampled client\'s (c) at a code not live was refused by the rule, at code(s) ' . implode(', ', array_keys($cRef));
    if ($dNot !== []) $ind[] = 'sampled client(s)\' (d) not checked against the full services list: ' . counts($dNot, ['refused by the rule', 'statuses[]=1 itself ignored']);
    if ($gap > 0) $ind[] = $gap . ' sampled client(s) not read: the readings of each client stopped on an error (above)';
    if ($leads === 0) $ind[] = 'the control: no client with isLead true';
    if (count($live) === 0) $ind[] = 'the control: no client with a live service';
    foreach ($ind as $w) indeterminate($w);
    $q3 = $ind === [] && $leadLive === 0 ? '(2)' : '(1)';
    // what this run's answer means, then the other's; with --after, the run before deployment settles Q3 and this line,
    // like the owner line's Q3, is for comparison (root docs/83 §7.1 N-SP7, §7.4 step 3)
    $q3Mean = $q3 === '(2)'
        ? '. (2) means: a uCRM lead whose services cannot be read keeps the sign-up posture; (1) would mean: service mode for every read that fails. Nothing for you to do'
        : '. (1) means: service mode for every read that fails; (2) would mean: a uCRM lead whose services cannot be read keeps the sign-up posture. Nothing for you to do';
    line('  Q3 (decided 31 Dec: (2) only if this counts 0 with its control holding; otherwise (1)): ' . $q3 . $q3Mean
        . ($after ? ' (the run before deployment settles Q3, root docs/83 §7.4 step 3: this line is for comparison)' : ''));
    forOwner('N-SP7: ' . ($ind !== [] ? 'INDETERMINATE (' . implode('; ', $ind) . ')' : 'made') . ' — ' . $leadLive . ' uCRM lead(s) holding a live service; control ' . ($ctl ? 'holds' : 'does not hold') . '; '
        . $leads . ' lead(s), ' . count($live) . ' client(s) with a live service' . ($unlisted !== [] ? ' (' . count($unlisted) . ' not in the client list)' : '') . ', ' . $absent . ' with isLead absent — Q3: ' . $q3 . $q3c);
});

// ── N-SP6 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-SP6 — past KYC cancellations (End service, Suspend only) and whether each client still holds a live service');
// $n4Word by value: N-SP4's section ran, and set it, before this closure is made; nothing sets it after
section(function () use ($after, &$bk, $hasTable, $crm, $tmp, $token, $n4Word) {
    if ($after) { line('  not run with --after: its question is answered before the release (root docs/83 §7.2, §7.4)'); forOwner('N-SP6: not run (--after)'); return; }
    if ($bk === null) { indeterminate('the copy of the book was not made: no application read (never 0)'); forOwner('N-SP6: INDETERMINATE (no copy of the book)'); return; }
    if (!$hasTable('kyc_applications')) { indeterminate('the book has no kyc_applications table: no application read (never 0)'); forOwner('N-SP6: INDETERMINATE (no kyc_applications table)'); return; }
    $all = 0; $bad = 0; $set = [];   // $all: the applications read; $bad: the rows whose data is not a JSON object, never read
    foreach ($bk->query('SELECT id, data FROM [kyc_applications] ORDER BY id ASC') as $row) {
        $d = json_decode((string)$row['data'], true);
        if (!is_array($d)) { $bad++; continue; }
        $all++;
        $cid = $d['crm_client_id'] ?? null;
        $cid = (is_int($cid) || (is_string($cid) && preg_match('/^[0-9]{1,10}$/', $cid))) ? (int)$cid : 0;
        if (($d['status'] ?? null) !== 'cancelled' || !in_array($d['crm_action'] ?? null, ['end_service', 'suspend_only'], true) || $cid <= 0) continue;
        $at = (string)($d['deleted_at'] ?? '');
        $month = preg_match('/^([0-9]{4}-[0-9]{2})-/', $at, $m) ? $m[1] : 'no date';
        $set[] = ['app' => (int)$row['id'], 'cid' => $cid, 'month' => $month, 'at' => $at, 'action' => $d['crm_action']];
    }
    line('  the copy: integrity ok; kyc_applications holds ' . ($bad === 0 ? $all . ' application(s) of any status (the control)'
        : ($all + $bad) . ' row(s): ' . $all . ' application(s) of any status read (the control), ' . $bad . ' whose data is not a JSON object, not read'));
    // a row not read may be a cancellation: N-SP6 is then never "none to check", and its count is a floor
    if ($bad > 0) indeterminate($bad . ' application row(s) whose data is not a JSON object: whether any is a cancellation to check is not known (never 0)');
    if ($all === 0) {
        if ($bad === 0) indeterminate('no application of any status in the copy: the control does not hold (never 0)');
        forOwner('N-SP6: INDETERMINATE (' . ($bad === 0 ? 'no application in the copy' : 'no application read: ' . $bad . ' row(s) whose data is not a JSON object') . ')'); return;
    }
    if ($set === []) {
        line('  cancelled with End service or Suspend only, with a uCRM client: ' . ($bad === 0 ? 'none to check' : 'none among the ' . $all . ' read; ' . $bad . ' row(s) not read'));
        forOwner('N-SP6: ' . ($bad === 0 ? 'none to check (0 cancellations with End service or Suspend only; ' . $all . ' application(s) read)'
            : 'INDETERMINATE (' . $bad . ' application row(s) whose data is not a JSON object; no cancellation among the ' . $all . ' read)')); return;
    }
    usort($set, fn($a, $b) => strcmp($b['at'], $a['at']) ?: ($b['app'] <=> $a['app']));   // the most recent first
    $by = []; $tot = ['still live' => 0, 'not ended' => 0, 'none live' => 0, 'unread' => 0, 'not reached' => 0]; $unreadWhy = []; $lines = []; $stop = null;
    foreach ($set as $i => $a) {
        if ($i >= APPS_MAX) $o = 'not reached';
        else {
            if ($stop === null) $stop = $crm->stopWhy();
            if ($stop !== null) $o = 'not reached';
            else {
                $res = SprServices::read($crm, $a['cid']);
                if ($res->ok()) {
                    $o = 'none live';
                    foreach ($res->rows() as $s) if (in_array($s['status'], LIVE, true)) { $o = 'still live'; break; }
                    // no live row: a row at a code not in ENDED (2 or 5) is not ended (root docs/83 §7.1 N-SP6)
                    if ($o === 'none live') foreach ($res->rows() as $s) if (!in_array($s['status'], ENDED, true)) { $o = 'not ended'; break; }
                } elseif ($crm->cut(SprServices::path($a['cid']))) $o = 'not reached';
                else { $o = 'unread'; bump($unreadWhy, safeWhy($res->why())); }
            }
        }
        $by[$a['month']][$o] = ($by[$a['month']][$o] ?? 0) + 1;
        $tot[$o]++;
        $lines[] = $o . "\tapplication " . $a['app'] . "\tclient " . $a['cid'] . "\tcancelled " . $a['month'] . "\t" . $a['action'];
    }
    uksort($by, fn($a, $b) => ($a === 'no date') <=> ($b === 'no date') ?: strcmp($b, $a));   // the most recent first, no date last
    line('  ' . count($set) . ' cancellation(s) with End service or Suspend only and a uCRM client; by month of deleted_at, the most recent first:');
    foreach ($by as $mo => $c) line('    ' . $mo . ': ' . counts($c, ['still live', 'not ended', 'none live', 'unread', 'not reached']));
    line('  in all: ' . counts(array_filter($tot), ['still live', 'not ended', 'none live', 'unread', 'not reached']) . ($unreadWhy !== [] ? ' (unread: ' . counts($unreadWhy) . ')' : ''));
    // the ids, for the owner alone: a private file in a mode-700 folder of this run, which the wrapper copies out and removes
    $pdir = $tmp . '/sp-private-' . $token; $pf = $pdir . '/ids.txt'; $pfp = $pf . '.part'; $written = false;
    $body = implode("\n", $lines) . "\n";
    // written whole as ids.txt.part with its mode, then renamed; on any failure what this reader made is removed: a
    // file the log calls NOT WRITTEN is never copied out or named (a folder it cannot remove: the wrapper's NOT CLEAN)
    $old = umask(077);
    $made = @mkdir($pdir, 0700);
    if ($made && @chmod($pdir, 0700)) {
        $written = @file_put_contents($pfp, $body) === strlen($body) && @chmod($pfp, 0600) && @rename($pfp, $pf);
    }
    if (!$written && $made) { @unlink($pfp); @unlink($pf); @rmdir($pdir); }
    umask($old);
    line('  the application and uCRM client ids: ' . ($written ? count($lines) . ' line(s) written to this run\'s private file (never printed: the wrapper copies it beside the log and names it below the == done: … == line, or says there that it could not)' : 'NOT WRITTEN — the private file could not be made'));
    if (!$written) indeterminate('the private file of ids could not be written: the owner cannot check the clients by hand');
    if ($tot['not reached'] > 0) partly($tot['not reached'] . ' application(s) not reached' . (count($set) > APPS_MAX ? ' (past ' . APPS_MAX . ')' : '') . ($stop !== null ? ' (' . $stop . ')' : ''));
    if ($tot['unread'] > 0) partly($tot['unread'] . ' application(s) whose client\'s services could not be read under the rule');
    // the words to check by hand: those of "still live", "not ended", "none live", "unread" and "not reached" this
    // run counts, in that order, each quoted, joined "a" / "a" or "b" / "a", "b" or "c" (root docs/83 §7.1, N-SP6) —
    // "none live" only when N-SP4 did not read CLEAN (NOT CLEAN, PARTIAL, INDETERMINATE, or no word: it returned early
    // or stopped), since N-SP6 reads the same filtered answer, which may then have left a live service out; the check
    // then says so. When it counts none of them, read every application row and wrote the file: nothing to check
    // by hand
    $nl = $n4Word === 'CLEAN' ? 0 : $tot['none live'];   // the "none live" cancellations to check by hand
    $hand = array_map(fn($w) => '"' . $w . '"', array_keys(array_filter(['still live' => $tot['still live'], 'not ended' => $tot['not ended'], 'none live' => $nl, 'unread' => $tot['unread'], 'not reached' => $tot['not reached']])));
    $handW = count($hand) > 1 ? implode(', ', array_slice($hand, 0, -1)) . ' or ' . $hand[count($hand) - 1] : implode('', $hand);
    $nlS = $nl > 0 ? ' — "none live" is checked too: N-SP4 did not read CLEAN, and N-SP6 reads the same filtered answer' : '';
    forOwner('N-SP6: ' . counts(array_filter($tot), ['still live', 'not ended', 'none live', 'unread', 'not reached']) . ' of ' . count($set) . ' cancellation(s)'
        . ($tot['still live'] + $tot['not ended'] + $nl + $tot['unread'] + $tot['not reached'] > 0 ? ($written
            ? ' — check each ' . $handW . ' client by hand in uCRM, from the private file named below the == done: … == line (root docs/83 §7.4; Q2\'s check)'
            : ' — check each ' . $handW . ' client by hand in uCRM: the private file could not be written, so run the readings again for their ids (root docs/83 §7.4; Q2\'s check)') . $nlS
            : ($bad === 0 && $written ? ' — nothing to check by hand' : ''))
        . ($tot['not reached'] + $tot['unread'] > 0 ? ' — PARTIAL' : '') . (!$written ? ' — INDETERMINATE (the private file)' : '')
        . ($bad > 0 ? ' — INDETERMINATE (' . $bad . ' application row(s) whose data is not a JSON object, not read)' : ''));
});

head('the requests'); $GLOBALS['reading'] = 'the requests';
$n405 = $crm->why['services by clients/{id}/services']['HTTP 405'] ?? 0;   // among the failures: N-SP2's expected 405s
// and the HTTP 400s at a code N-SP4 read "refused by uCRM" (Q11), each said only where N-SP4 read one so
$of = $n405 > 0 ? ['HTTP 405 on clients/{id}/services, as N-SP2 expects: ' . $n405] : [];
foreach ($n4Ref as $k => $n) $of[] = 'HTTP 400 at code ' . $k . ', read by N-SP4 as refused by uCRM: ' . $n;
line(sprintf('  uCRM: %d GET, %d answered from memory, %d failed (no connection or an HTTP error)%s, %d not asked (this run\'s limits), %d request(s) refused by this reader (must be 0) · the store: %d call(s) refused by this reader (must be 0)',
    $crm->gets, $crm->memo, $crm->failed, $of !== [] ? ' (of them, ' . implode('; ', $of) . ')' : '', $crm->limited, $crm->refused, $store->refused));
$fams = ['number searches', 'client records', 'services by clients/{id}/services', 'services by clients/services?clientId=', 'the services list', 'services asked by code', 'the client list', 'other'];
foreach ($fams as $fam) if (isset($crm->why[$fam])) line('  failed or not JSON, ' . $fam . ': ' . counts($crm->why[$fam]));
if ($crm->gets > 0) { $s = (int)round($crm->secs); line(sprintf('  uCRM\'s answers took %d min %02d s in all; the slowest, %.1f s (a request is given up after 30 s)', intdiv($s, 60), $s % 60, $crm->slowest)); }
else line('  uCRM was not asked');
if ($crm->refused > 0 || $store->refused > 0) partly('a request or a call to the store was refused by this reader: something asked for what this reader does not allow');
if ($crm->limited > 0) partly($crm->limited . ' request(s) not made: ' . ($crm->stopWhy() ?? 'this run\'s limits'));

// Part U (root docs/83 §7.3): this run's part of the evidence, judged after every section, as the owner block's last
// line; either form names what else root docs/83 §7.4 step 4 needs, and neither switches anything
if (!$after) forOwner('Part U: not decided by this run, and it stays off — after deployment, root docs/83 §7.4 step 4 needs, each once you are told, this script with --after, the revised Part U check (the 31 Dec one does not count), a day of the worker\'s log and a look at Customer 360; this run switches nothing');
else {
    $pu = [];
    if (!allMade()) $pu[] = 'a reading NOT READ, PARTIAL or INDETERMINATE';
    if ($n4Word !== 'CLEAN') $pu[] = 'N-SP4 not CLEAN';
    if ($n3After === null) $pu[] = 'N-SP3 --after not made';
    elseif ($n3After > 0) $pu[] = 'N-SP3 --after differs on ' . $n3After . ' client(s)';
    // held only as far as this log's own exit goes: the wrapper's == exit N == line below it decides, and a NOTE and the
    // cleaning's line may follow that line after a signal taken once the readings had ended (root docs/83 §7.3)
    forOwner('Part U, this script\'s part (root docs/83 §7.3: every reading made, N-SP4 CLEAN, N-SP3 --after differing on none): '
        . ($pu === [] ? 'held, if the log\'s == exit N == line below reads == exit 0 == — this run switches nothing, and Part U stays off: root docs/83 §7.4 step 4 also needs, each once you are told, the revised Part U check (the 31 Dec one does not count), a day of the worker\'s log and a look at Customer 360 for a client you know holds an Active service; send each log, say only whether Customer 360 showed that service, and whether its status word is the one uCRM shows for it (never a name, a phone number or an id), and switch nothing until you are told that all of it holds against root docs/83 §7.3 — then switching Part U on is yours, Part U alone: Part E and Part V stay off until you are told otherwise'
            : 'NOT held (' . implode('; ', $pu) . ') — this run switches nothing, and Part U stays off'));
}
head('for the owner');
foreach ($owner as $s) line('  ' . $s);
line();
if (allMade()) line('== done: every reading made — send the log ==');
else line('== done: ' . count($affected) . ' reading(s) NOT READ, PARTIAL or INDETERMINATE' . ($affected !== [] ? ' (' . implode(', ', array_keys($affected)) . ')' : '') . ($notices > 0 ? ', ' . $notices . ' PHP notice(s)' : '') . ' — send the log ==');
exit(allMade() ? 0 : 3);
