<?php
declare(strict_types=1);
/**
 * compare.php — the comparison case of root docs/83 §7.1: the build branch's lib/UcrmClientServices.php (F-109-S1 step
 * 1, 305fd51), loaded by the path given, BESIDE scripts/services-path-readings.php's own copy of the rule (loaded with
 * SPR_RULE_ONLY defined, so it returns right after its class definitions), over step 1's case table
 * (tests/test_ucrm_client_services.php: R01-R31 but R20, which is about why() texts, and C01-C05). Each case runs on a
 * fresh fake for each copy; it fails on any difference in ok() or why(), in the paths asked, in rows(), in check() alone
 * over the same answer, and on any value other than the table's. Its fakes and rows are step 1's, fictitious.
 *
 *   php compare.php <the build's lib/UcrmClientServices.php> <scripts/services-path-readings.php>
 * Prints one line per assertion and "compare: N ok, M failed"; exits 0 only when none failed.
 */
[$BUILD, $READER] = [(string)($argv[1] ?? ''), (string)($argv[2] ?? '')];
if (!is_file($BUILD) || !is_file($READER)) { fwrite(STDERR, "give the build's lib/UcrmClientServices.php and the readings script\n"); exit(2); }

$pass = 0; $fail = 0;
function cmp_is(bool $c, string $m, string $d = ''): void
{
    global $pass, $fail;
    if ($c) { $pass++; echo "  ok   {$m}\n"; }
    else    { $fail++; echo "  FAIL {$m}" . ($d !== '' ? "\n       " . substr($d, 0, 600) : '') . "\n"; }
}
function cmp_show($v): string { return str_replace("\0", '\\0', (string)json_encode($v, JSON_UNESCAPED_SLASHES | JSON_PARTIAL_OUTPUT_ON_ERROR)); }
/** The class of what $f throws, or '' when it returns. */
function cmp_throws(callable $f): string { try { $f(); return ''; } catch (\Throwable $e) { return get_class($e); } }

// the script's own copy must name its own classes: two classes of one name in one process are a fatal error
$src = (string)file_get_contents($READER);
$cut = strpos($src, "if (defined('SPR_RULE_ONLY')) return;");
cmp_is($cut !== false, "the script returns right after its rule when SPR_RULE_ONLY is defined");
$head = $cut === false ? $src : substr($src, 0, $cut);
cmp_is(!preg_match('/\b(class|interface|trait)\s+Ucrm(ClientServices|ServicesResult|ServicesNotRead)\b/', $src),
    "the script declares none of the build's class names (UcrmClientServices, UcrmServicesResult, UcrmServicesNotRead)");

require $BUILD;
define('SPR_RULE_ONLY', true);
ob_start();
require $READER;
$printed = (string)ob_get_clean();
cmp_is($printed === '', 'the script, loaded for its rule, prints nothing', cmp_show($printed));
cmp_is(class_exists('UcrmClientServices', false) && class_exists('SprServices', false) && class_exists('SprServicesResult', false)
    && class_exists('SprServicesNotRead', false) && !class_exists('SprCrm', false),
    "both rules loaded side by side, and nothing of the reader past its rule (no SprCrm)");
cmp_is(is_subclass_of('SprServicesNotRead', 'RuntimeException') && is_subclass_of('UcrmServicesNotRead', 'RuntimeException'),
    'both NotRead classes are RuntimeExceptions');

const UCS_PATH = 'clients/services?clientId=7&limit=100';
const UCS_MARKER = 'UCS-MARKER-WORD';

/** A uCRM client as the plugin's CrmApiClient answers: get() and getLastError() (step 1's UcsFake). */
class UcsFake
{
    public $paths = [];
    protected $answer;
    protected $last;
    protected $throw;
    protected $lastError = [];
    public function __construct($answer, array $last = [], ?\Throwable $throw = null) { $this->answer = $answer; $this->last = $last; $this->throw = $throw; }
    public function get(string $path)
    {
        $this->paths[] = $path;
        if ($this->throw !== null) throw $this->throw;
        if ($path === UCS_PATH) {
            if ($this->answer === null) $this->lastError = $this->last;
            return $this->answer;
        }
        if (preg_match('#^/?clients/\d+/services#', $path)) {
            $this->lastError = ['http_code' => 405, 'response' => ['code' => 405, 'message' => 'Method Not Allowed']];
            return null;
        }
        $this->lastError = ['http_code' => 404, 'response' => 'not modelled by this fake'];
        return null;
    }
    public function getLastError(): array { return $this->lastError; }
}
/** The same, with isConfigured(). Unconfigured, get() fails as the plugin's empty client does: a cURL error. */
class UcsFakeConfigurable extends UcsFake
{
    private $configured;
    public function __construct($answer, bool $configured) { parent::__construct($answer); $this->configured = $configured; }
    public function isConfigured(): bool { return $this->configured; }
    public function get(string $path)
    {
        if ($this->configured) return parent::get($path);
        $this->paths[] = $path;
        $this->lastError = ['curl_error' => 'URL rejected: No host part in the URL'];
        return null;
    }
}
/** A duck-typed client with get() alone. */
class UcsGetOnly
{
    public $paths = [];
    private $answer;
    public function __construct($answer) { $this->answer = $answer; }
    public function get(string $path) { $this->paths[] = $path; return $path === UCS_PATH ? $this->answer : null; }
}
/** An object that is no uCRM client: no get(). */
class UcsNoGet
{
    public $paths = [];
    public function fetch(string $path) { $this->paths[] = $path; return []; }
}
function ucs_rows(int $n, int $client = 7, int $from = 1): array
{
    $o = [];
    for ($i = $from; $i < $from + $n; $i++) $o[] = ['id' => $i, 'clientId' => $client, 'status' => 1, 'servicePlanName' => "Test Plan {$i}"];
    return $o;
}
$own2 = ucs_rows(2); $own99 = ucs_rows(99); $own100 = ucs_rows(100);
$numKey = json_decode('{"0":{"id":1,"clientId":7,"status":1},"1":{"id":2,"clientId":7,"status":2}}', true);
$mixed = array_merge(ucs_rows(1), ucs_rows(1, 8, 9));
$anon = new class (UCS_MARKER) extends \RuntimeException {
};
$anonName = explode("\0", get_class($anon))[0];
$NO = null;
// [id, what, a fresh client, client id, ok, why, the GET (true: exactly the list path; false: none; null: no record),
// the answer check() alone judges the same way (or null)]
$CASES = [
    ['R01', 'own rows', function () use ($own2) { return new UcsFake($own2); }, 7, true, '', true, $own2],
    ['R02', 'an empty list', function () { return new UcsFake([]); }, 7, true, '', true, []],
    ['R03', '99 own rows', function () use ($own99) { return new UcsFake($own99); }, 7, true, '', true, $own99],
    ['R04', 'keys "0" and "1"', function () use ($numKey) { return new UcsFake($numKey); }, 7, true, '', true, $numKey],
    ['R05', 'own rows plus one of client 8', function () use ($mixed) { return new UcsFake($mixed); }, 7, false, 'a row for another client', true, $mixed],
    ['R06', 'clientId "7"', function () { return new UcsFake([['id' => 1, 'clientId' => '7', 'status' => 1]]); }, 7, false, 'a row with no integer clientId', true, [['id' => 1, 'clientId' => '7', 'status' => 1]]],
    ['R07', 'no clientId', function () { return new UcsFake([['id' => 1, 'status' => 1]]); }, 7, false, 'a row with no integer clientId', true, [['id' => 1, 'status' => 1]]],
    ['R08', 'id "5"', function () { return new UcsFake([['id' => '5', 'clientId' => 7, 'status' => 1]]); }, 7, false, 'a row with no integer id', true, [['id' => '5', 'clientId' => 7, 'status' => 1]]],
    ['R09', 'no status', function () { return new UcsFake([['id' => 5, 'clientId' => 7]]); }, 7, false, 'a row with no integer status', true, [['id' => 5, 'clientId' => 7]]],
    ['R10', 'a row that is a string', function () { return new UcsFake(['x']); }, 7, false, 'a row that is not a record', true, ['x']],
    ['R11', 'null, http_code 405', function () { return new UcsFake(null, ['http_code' => 405, 'response' => ['code' => 405, 'message' => UCS_MARKER]]); }, 7, false, 'HTTP 405', true, $NO],
    ['R12', 'null, a curl_error', function () { return new UcsFake(null, ['curl_error' => 'Could not resolve host: ' . UCS_MARKER]); }, 7, false, 'no connection', true, $NO],
    ['R13', 'null, no last error', function () { return new UcsFake(null, []); }, 7, false, 'failed', true, $NO],
    ['R14', "['raw' => '']", function () { return new UcsFake(['raw' => '']); }, 7, false, 'not JSON', true, ['raw' => '']],
    ['R15', '{items, totalCount}', function () { return new UcsFake(['items' => [], 'totalCount' => 0]); }, 7, false, 'not a list', true, ['items' => [], 'totalCount' => 0]],
    ['R16', '100 own rows', function () use ($own100) { return new UcsFake($own100); }, 7, false, 'full page', true, $own100],
    ['R17', 'throws DomainException', function () { return new UcsFake([], [], new \DomainException(UCS_MARKER)); }, 7, false, 'threw DomainException', true, $NO],
    ['R18', 'client id 0', function () use ($own2) { return new UcsFake($own2); }, 0, false, 'no client', false, $NO],
    ['R19', 'isConfigured() false', function () { return new UcsFakeConfigurable([], false); }, 7, false, 'no uCRM client', false, $NO],
    ['R21', 'no client (null)', function () { return null; }, 7, false, 'no uCRM client', null, $NO],
    ['R22', 'no get()', function () { return new UcsNoGet(); }, 7, false, 'no uCRM client', false, $NO],
    ['R23', 'get() alone: own rows', function () use ($own2) { return new UcsGetOnly($own2); }, 7, true, '', true, $NO],
    ['R24', 'get() alone: null', function () { return new UcsGetOnly(null); }, 7, false, 'failed', true, $NO],
    ['R25', 'isConfigured() true: own rows', function () use ($own2) { return new UcsFakeConfigurable($own2, true); }, 7, true, '', true, $NO],
    ['R26', 'a scalar answer', function () { return new UcsFake('services'); }, 7, false, 'not a list', true, 'services'],
    ['R27', "['raw' => a page]", function () { return new UcsFake(['raw' => '<html>' . UCS_MARKER . '</html>']); }, 7, false, 'not JSON', true, ['raw' => '<html>' . UCS_MARKER . '</html>']],
    ['R28', 'client id -3', function () use ($own2) { return new UcsFake($own2); }, -3, false, 'no client', false, $NO],
    ['R29', 'an anonymous throwable', function () use ($anon) { return new UcsFake([], [], $anon); }, 7, false, 'threw ' . $anonName, true, $NO],
    ['R30', 'throws TypeError', function () { return new UcsFake([], [], new \TypeError(UCS_MARKER)); }, 7, false, 'threw TypeError', true, $NO],
    ['R31', 'status "1"', function () { return new UcsFake([['id' => 5, 'clientId' => 7, 'status' => '1']]); }, 7, false, 'a row with no integer status', true, [['id' => 5, 'clientId' => 7, 'status' => '1']]],
];
/** read() by one copy, on a fresh client: [ok, why, rows or the class rows() throws, the paths asked]; or the throwable's class. */
$run = function (string $cls, callable $make, int $cid) use ($own2) {
    $crm = $make();
    try { $r = $cls::read($crm, $cid); } catch (\Throwable $e) { return 'read() threw ' . get_class($e); }
    $rows = cmp_throws(function () use ($r) { $r->rows(); });
    return [$r->ok(), $r->why(), $rows === '' ? $r->rows() : $rows, is_object($crm) && property_exists($crm, 'paths') ? $crm->paths : null];
};
foreach ($CASES as [$id, $what, $make, $cid, $wantOk, $wantWhy, $asks, $answer]) {
    $b = $run('UcrmClientServices', $make, $cid);
    $s = $run('SprServices', $make, $cid);
    $bOk = is_array($b) ? $b[0] : null; $sOk = is_array($s) ? $s[0] : null;
    cmp_is(is_array($b) && is_array($s) && $b[0] === $s[0] && $b[1] === $s[1],
        "{$id} the build and the script's copy agree on ok() and why() — {$what}", 'build ' . cmp_show($b) . ' · copy ' . cmp_show($s));
    cmp_is(is_array($s) && $s[0] === $wantOk && $s[1] === $wantWhy, sprintf("%s the copy: ok() %s, why() '%s'", $id, $wantOk ? 'true' : 'false', $wantWhy), cmp_show($s));
    cmp_is(is_array($b) && $b[0] === $wantOk && $b[1] === $wantWhy, sprintf("%s the build: ok() %s, why() '%s'", $id, $wantOk ? 'true' : 'false', $wantWhy), cmp_show($b));
    $wantRows = $wantOk ? ($answer !== null ? $answer : $own2) : null;
    cmp_is(is_array($b) && is_array($s) && ($wantOk ? $b[2] === $s[2] && $s[2] === $wantRows : ($s[2] === 'SprServicesNotRead' && $b[2] === 'UcrmServicesNotRead')),
        "{$id} rows(): " . ($wantOk ? 'the answer\'s rows, from both' : 'each copy throws its own NotRead'), 'build ' . cmp_show(is_array($b) ? $b[2] : $b) . ' · copy ' . cmp_show(is_array($s) ? $s[2] : $s));
    if ($asks !== null) {
        $want = $asks ? [UCS_PATH] : [];
        cmp_is(is_array($b) && is_array($s) && $b[3] === $want && $s[3] === $want, "{$id} both ask " . ($asks ? 'the one list path, once' : 'nothing'), 'build ' . cmp_show(is_array($b) ? $b[3] : $b) . ' · copy ' . cmp_show(is_array($s) ? $s[3] : $s));
    }
    if ($answer !== null) {
        $cb = UcrmClientServices::check($answer, 7); $cs = SprServices::check($answer, 7);
        cmp_is($cb->ok() === $cs->ok() && $cb->why() === $cs->why() && $cs->ok() === $wantOk && $cs->why() === $wantWhy,
            "{$id} check() alone: the same from both, and the table's", cmp_show([$cb->ok(), $cb->why(), $cs->ok(), $cs->why()]));
    }
}
foreach ([
    ['C01', 'null', null, 7, 'not a list'],
    ['C02', 'own rows, client id 0', $own2, 0, 'no client'],
    ['C03', 'an empty list, client id 0', [], 0, 'no client'],
    ['C04', 'own rows, client id -1', $own2, -1, 'no client'],
    ['C05', "['raw' => an array]", ['raw' => ['x']], 7, 'not a list'],
] as [$id, $what, $a, $cid, $why]) {
    $cb = UcrmClientServices::check($a, $cid); $cs = SprServices::check($a, $cid);
    cmp_is($cb->ok() === $cs->ok() && $cb->why() === $cs->why(), "{$id} check(): the build and the copy agree — {$what}", cmp_show([$cb->ok(), $cb->why(), $cs->ok(), $cs->why()]));
    cmp_is(!$cs->ok() && $cs->why() === $why && !$cb->ok() && $cb->why() === $why, "{$id} check(): refused, '{$why}', by both", cmp_show([$cb->ok(), $cb->why(), $cs->ok(), $cs->why()]));
}
// the result's shape: what the build's result refuses, the copy's refuses
$r = SprServices::check($own2, 7); $rb = UcrmClientServices::check($own2, 7);
foreach (['foreach' => function ($x) { foreach ($x as $y) { } }, 'count' => function ($x) { count($x); }, 'json_encode' => function ($x) { json_encode($x); },
          'isset' => function ($x) { return isset($x->rows); }, 'a field' => function ($x) { return $x->rows; }] as $what => $f) {
    $ts = cmp_throws(function () use ($f, $r) { $f($r); }); $tb = cmp_throws(function () use ($f, $rb) { $f($rb); });
    cmp_is($ts === $tb && $ts === 'LogicException', "the result: {$what} throws LogicException from both", cmp_show([$tb, $ts]));
}
printf("compare: %d ok, %d failed\n", $pass, $fail);
exit($fail === 0 ? 0 : 1);
