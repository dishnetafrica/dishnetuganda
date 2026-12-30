<?php
/**
 * fee-wording-readings.php — READ ONLY. Run by scripts/fee-wording-readings.sh inside the plugin's container, as the
 * book's owner:
 *   php -- <plugin root> <data dir> <since: YYYY-MM-DD> <kept: the wrapper's summary of the kept file>
 *
 * Part FW's readings (root docs/80-uganda-fee-wording-5-18-109-design.md §FW.5): N-FW1 … N-FW7. The facts this reader
 * rests on were read from the installed release (5.18.108, 3767406) and are recorded in root
 * wip/design-fee-wording/research-readings-19dec.md.
 *  - uCRM is read with the installed plugin's own client (CrmApiClient: ucrm.json's URL + /api/v2.1), by GET alone, on
 *    products, surcharges, clients/services, clients/services/<id>/service-surcharges, invoices and quotes, with no
 *    query but limit, offset and createdDateFrom. A fresh clone per request, so its last error is that request's.
 *    [] and {} decode alike: an empty answer is said to be one, never counted as a reading of something. A body that is
 *    not JSON, or a JSON object where a list belongs, has its own reason. uCRM's error body is never printed.
 *  - The book (plugin.sqlite3) is read from a COPY: SQLite's VACUUM INTO, on a read-only connection, into a folder of
 *    mode 700 in the container's temporary folder, as the deploy and the sales report copy it (the copy is one
 *    consistent snapshot, the plugin's unsaved rows included). The copy is checked (integrity_check), read immutable and
 *    read-only, and removed with its folder when PHP ends the reader (its end, an uncaught exception, a fatal error) —
 *    not when the reader is killed by a signal: the wrapper's sweep, as it ends and at its next run, removes any copy
 *    left. The live book is never written; like any reader on a WAL book, the read-only connection can leave its -wal
 *    and -shm beside it, which the plugin uses as its own (the deploy and the sales report copy on a read-write
 *    connection, which would checkpoint the WAL into the book as it closes). Never through SqliteStore, which writes on
 *    open.
 *  - The kept pre-11 Dec settings (/root/dnb-sales/tax-wording-kept.json) live on the host, where this reader cannot
 *    open them: the wrapper passes only each value's length and sha256, never a text.
 *
 * It prints counts, ids of products and surcharges, status codes, dates, byte lengths and sha256 prefixes (in groups of
 * four, so the wrapper's mask of 9 or more digits can never eat one), and the escalation words, which are the plugin's
 * own fixed list. Never a name, a phone number, a label a person typed, a message, an amount, a client's or a service's
 * id, or uCRM's error body. A reading that read nothing is INCONCLUSIVE, never 0.
 * Exit 0: every reading made (their results, for the owner, are at the end). 3: a reading could not be made, or only in
 * part, or is INCONCLUSIVE, or a PHP notice came, or the reader stopped. 2: bad arguments.
 */

if (PHP_SAPI !== 'cli') { exit(2); }
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$sinceArg = (string)($argv[3] ?? '');
$keptArg = (string)($argv[4] ?? '');
const KAMPALA = 'Africa/Kampala';
$now = time();
$sinceTs = null;
if (preg_match('/^(20[0-9]{2})-([0-9]{2})-([0-9]{2})$/', $sinceArg, $sm) && checkdate((int)$sm[2], (int)$sm[3], (int)$sm[1])) {
    $sinceTs = (new DateTime($sinceArg . ' 00:00:00', new DateTimeZone(KAMPALA)))->getTimestamp();
}
const KEPT_RE = '/^(ok (unknown|[0-9T:+-]{10,30})( (null|bad|[0-9]{1,6}:[0-9a-f]{64})){3}|nofile:[0-9]{1,4}|unreadable|bad)$/';
if ($root === '' || $data === '' || $sinceTs === null || $sinceTs > $now || $sinceTs < $now - 91 * 86400
    || !preg_match(KEPT_RE, $keptArg) || !is_file($root . '/lib/CrmApiClient.php') || !is_file($root . '/lib/PluginConfig.php')) {
    fwrite(STDERR, "fee-wording-readings: give the plugin's root, its data directory, a date (YYYY-MM-DD, at most 90 days ago) and the kept-file summary\n");
    exit(2);
}

// ── the plugin's own fixed sentences: the legacy list of §FW.3.5, the new sentences, the interim one ────────────────
// Copied from Git (the commits named); each is checked against its recorded sha256 prefix before anything is read.
const LEGACY = [
    'QuoteTaxLine::TEXT at 5.18.108'                => 'All prices include all taxes — URA taxes and UCC charges are already in them.',
    'QuoteTaxLine::TEXT, its 27 Sep form (5.18.49)' => 'All prices include all taxes — URA taxes and UCC charges are already in them. Nothing is added on top.',
    'KitTaxNote::DEFAULT_NOTE at 5.18.108'          => 'The kit price includes all taxes — URA taxes and the UCC registration fee are already in it.',
    'KitTaxNote::DEFAULT_NOTE, its 5.18.48 form'    => 'The kit price includes all taxes — URA taxes and the UCC registration fee are already in it. Nothing is added on top.',
    'ConnectionQuote::DEFAULT_TAX_LINE at 5.18.108' => 'Kit prices include all taxes — URA taxes and the UCC registration fee are already in them.',
];
const NEWTEXT = [
    'the new quotation line (FW-D3)' => 'All prices are inclusive of all taxes.',
    'the new sentence (FW-O7)'       => 'Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit price.',
];
const INTERIM = ['the interim sentence (live since 11 Dec)' => "Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price."];
const RECORDED = [   // label => [bytes, sha256 prefix]: 3767406, e076632, 65b1ace; docs/80; scripts/tax-wording.php
    'QuoteTaxLine::TEXT at 5.18.108' => [79, '0c7bae58753c'], 'QuoteTaxLine::TEXT, its 27 Sep form (5.18.49)' => [104, '1f5ad044cdfc'],
    'KitTaxNote::DEFAULT_NOTE at 5.18.108' => [94, '658ba94de4e8'], 'KitTaxNote::DEFAULT_NOTE, its 5.18.48 form' => [119, 'f3843b1a9d4c'],
    'ConnectionQuote::DEFAULT_TAX_LINE at 5.18.108' => [92, 'afa4b4c70f61'], 'the new quotation line (FW-D3)' => [38, '2811e092abdf'],
    'the new sentence (FW-O7)' => [113, 'f2c14af15851'], 'the interim sentence (live since 11 Dec)' => [142, 'bd5a8cbf75be'],
];
// 5.18.109 (root docs/80 §FW.3.7, PE-3; A-19, O-9, O-10): the two sentences that carry the fee's amount. A changed amount must still
// be recognised, so they are known by their pattern and a round trip through the amount, never by a hash. The patterns are
// scripts/fee-amount.php's FA_RE and scripts/fw-wording.php's FW_RE (scripts/harness/fw-wording checks that they agree); each is
// also tied to its recorded sentence above: the sentence with the amount, less " of UGX <amount>", is that sentence exactly.
const AMOUNT_RE = [
    "O-9's sentence with the fee's amount" => "/^Kit prices include URA taxes\\. Every kit also carries the one-time Regulatory Fee of UGX ([1-9][0-9]{0,2}(?:,[0-9]{3}){0,3}), the kit's registration fee, charged on top of the kit price\\.$/",
    "the new sentence with the fee's amount (O-10)" => '/^Kit prices are inclusive of all taxes\. Each kit also has a one-time Regulatory Fee of UGX ([1-9][0-9]{0,2}(?:,[0-9]{3}){0,3}), paid on top of the kit price\.$/',
];
const AMOUNT_BASE = ["O-9's sentence with the fee's amount" => 'the interim sentence (live since 11 Dec)', "the new sentence with the fee's amount (O-10)" => 'the new sentence (FW-O7)'];
const TAX_KEYS = ['ai_fact_kit_taxes', 'ai_fact_prices', 'connection_quote_tax_line'];
const KB_KEYS = ['TBC_REGULATORY', 'TOTAL_TO_GET_CONNECTED', 'RULE_NEVER_CALCULATE_TAX', 'FEE_REGULATORY'];

$missed = 0;          // a reading that could not be made
$partial = 0;         // a reading made only in part
$inconclusive = 0;    // a reading made that read nothing, so it settles nothing
$notices = 0;         // PHP notices and warnings: counted and placed, never their text
$owner = [];          // the results for the owner, printed at the end
function line(string $s = ''): void { echo $s, "\n"; }
function head(string $s): void { line(); line('== ' . $s . ' =='); $GLOBALS['reading'] = preg_match('/^(N-FW[0-9])/', $s, $m) ? $m[1] : ''; }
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
/** A sha256 prefix in groups of four, so the wrapper's mask (9 or more digits) can never eat it. */
function h4(string $hex): string { return trim(chunk_split(substr($hex, 0, 12), 4, ' ')); }
function counts(array $c): string { if ($c === []) return 'none'; ksort($c); return implode(' · ', array_map(fn($k, $n) => "$k: $n", array_keys($c), $c)); }
function bump(array &$c, $k, int $n = 1): void { $c[$k] = ($c[$k] ?? 0) + $n; }
function isList($v): bool { return is_array($v) && ($v === [] || array_keys($v) === range(0, count($v) - 1)); }
/** The plugin's own fixed texts, by label: the legacy list, the new sentences, the interim one. */
function known(): array { return LEGACY + NEWTEXT + INTERIM; }
/** A recorded sentence with the fee's amount put in, as fee-amount.php and fw-wording.php write it. */
function withAmount(string $label, int $price): string { return str_replace('Regulatory Fee,', 'Regulatory Fee of UGX ' . number_format($price) . ',', known()[AMOUNT_BASE[$label]]); }
/** Which sentence with the fee's amount a value is (its pattern, then the round trip), or null. */
function amountLabel(string $v): ?string
{
    foreach (AMOUNT_RE as $l => $re) if (preg_match($re, $v, $m) && $v === withAmount($l, (int)str_replace(',', '', $m[1]))) return $l;
    return null;
}
/** Which known text a value is, by its full sha256; or 'another text'. */
function labelOfHash(string $sha): string
{
    foreach (known() as $l => $t) if (hash_equals(hash('sha256', $t), $sha)) return $l;
    return 'ANOTHER TEXT';
}
/** A setting's value as printed: absent, empty, or its length and sha256 prefix, and which known text it is. */
function describe(array $a, string $k): string
{
    if (!array_key_exists($k, $a)) return 'absent';
    $v = $a[$k];
    if ($v === null) return 'null';
    if (!is_scalar($v)) return 'not text';
    $v = (string)$v;
    if (trim($v) === '') return 'empty';
    if (trim($v) === 'omit') return '"omit"';
    $sha = hash('sha256', $v);
    $l = labelOfHash($sha);
    if ($l === 'ANOTHER TEXT' && amountLabel($v) !== null) $l = amountLabel($v);
    elseif ($l === 'ANOTHER TEXT' && trim($v) !== $v && amountLabel(trim($v)) !== null) $l = amountLabel(trim($v)) . ', with spaces around it';
    if ($l === 'ANOTHER TEXT' && trim($v) !== $v && labelOfHash(hash('sha256', trim($v))) !== 'ANOTHER TEXT') $l = labelOfHash(hash('sha256', trim($v))) . ', with spaces around it';
    return strlen($v) . ' bytes, sha256 ' . h4($sha) . ' — ' . $l;
}

// ── the reader's own constants, before anything is read: a wrong copy would make every count below wrong ───────────
head('fee-wording-readings — the run');
$selfBad = [];
foreach (known() as $l => $t) {
    [$len, $pre] = RECORDED[$l];
    if (strlen($t) !== $len || substr(hash('sha256', $t), 0, 12) !== $pre) $selfBad[] = $l;
}
foreach (AMOUNT_RE as $l => $re) {   // each pattern takes its sentence with a test amount, and nothing else that is known
    $t = withAmount($l, 123456);
    if (!preg_match($re, $t) || amountLabel($t) !== $l || $t === known()[AMOUNT_BASE[$l]] || str_replace(' of UGX 123,456', '', $t) !== known()[AMOUNT_BASE[$l]]
        || amountLabel(str_replace('123,456', '0123,456', $t)) !== null || array_filter(known(), fn($k) => amountLabel($k) !== null) !== []) $selfBad[] = $l . ' (its pattern)';
}
if ($selfBad !== []) { line('  the reader\'s copy of ' . implode('; ', $selfBad) . ' does not match its recorded sha256: the reader stops, nothing was read'); line('== done: the reader\'s own constants are wrong =='); exit(3); }
line('  the reader\'s eight fixed sentences match their recorded lengths and sha256 prefixes, and its two patterns with the fee\'s amount take their sentences');

require_once $root . '/lib/PluginConfig.php';
require_once $root . '/lib/CrmApiClient.php';
$config = PluginConfig::read($root, $data);
// PluginConfig::read treats a file it cannot read as missing (it says so only through error_log): a value would then
// read "absent" when it was never read. The book's owner runs this reader, so a root-owned settings file is this case.
$unreadSettings = [];
foreach ([$root . '/data/config.json', $data . '/config.json', $data . '/kyc_config.json'] as $f) if (is_file($f) && !is_readable($f)) $unreadSettings[] = basename(dirname($f)) . '/' . basename($f);
$libs = ['ShopCatalogue', 'EmailReplyPolicy', 'UcrmCatalogue', 'QuoteOrganization', 'TenantProfile'];
$have = [];
foreach ($libs as $c) {
    $have[$c] = false;
    if (!is_file($root . '/lib/' . $c . '.php')) continue;
    try { require_once $root . '/lib/' . $c . '.php'; $have[$c] = class_exists($c); } catch (Throwable $e) { $have[$c] = false; }
}
$missing = array_keys(array_filter($have, fn($x) => !$x));
line('  the installed plugin\'s classes this reader calls: ' . ($missing === [] ? 'all present' : 'MISSING ' . implode(', ', $missing)));
$tenantId = '?';
if ($have['TenantProfile']) { try { $tenantId = TenantProfile::current($config, $data)->id(); } catch (Throwable $e) { $tenantId = 'unreadable'; } }
if ($unreadSettings !== []) line('  NOTE: settings file(s) the book\'s owner cannot read: ' . implode(', ', $unreadSettings) . ' — every setting below is read without them');
line('  the tenant profile: ' . preg_replace('/[^a-z0-9_-]/', '?', (string)$tenantId) . ($tenantId === 'uganda' ? '' : ' — NOTE: these readings are for Uganda'));
$tz = new DateTimeZone(KAMPALA);
$fmt = fn(int $ts) => (new DateTime('@' . $ts))->setTimezone($tz)->format('Y-m-d H:i');
line('  now ' . $fmt($now) . ' Kampala · N-FW1 reads 90 days of invoices, N-FW2 60 days, N-FW5 30 days of closings, N-FW6 the quotations since ' . $sinceArg . ' 00:00 Kampala');

// The escalation scan, with the installed plugin's own function; its controls: every legacy sentence escalates on
// "ucc", and no new or interim sentence escalates. Without them N-FW5 would count nothing real.
$scanOk = false;
if ($have['EmailReplyPolicy']) {
    $bad = [];
    foreach (LEGACY as $l => $t) { $r = EmailReplyPolicy::scanForEscalation($t); if (($r['matched'] ?? '') !== 'ucc') $bad[] = $l . ' does not escalate on "ucc"'; }
    foreach (NEWTEXT + INTERIM as $l => $t) { $r = EmailReplyPolicy::scanForEscalation($t); if (!empty($r['escalate'])) $bad[] = $l . ' escalates'; }
    foreach (array_keys(AMOUNT_RE) as $l) { $r = EmailReplyPolicy::scanForEscalation(withAmount($l, 123456)); if (!empty($r['escalate'])) $bad[] = $l . ' escalates'; }   // PE-3
    $scanOk = $bad === [];
    line('  the installed escalation scan: ' . ($scanOk ? 'each of the five legacy sentences escalates on "ucc"; the new and the interim sentences do not, nor the two with the fee\'s amount' : 'its controls FAIL: ' . implode('; ', $bad)));
}

/** The plugin's uCRM client, held to GET on the paths this reader names; anything else is refused and counted. */
final class GetOnlyCrm
{
    private const PATHS = '#^(products|surcharges|clients/services|clients/services/[1-9][0-9]{0,9}/service-surcharges|invoices|quotes)(\?(limit|offset|createdDateFrom)=[0-9-]{1,10}(&(limit|offset|createdDateFrom)=[0-9-]{1,10}){0,2})?$#';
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

/**
 * Every row of a uCRM list, page by page: [rows|null, note, partial]. An empty page ends the list — on page 1 that is
 * an empty list ([] and {} decode alike, so the caller says so). rows is null only when page 1 could not be read.
 * A JSON object where a list belongs, a body that is not JSON and a failure are each their own reason.
 */
function pages(GetOnlyCrm $crm, string $path, int $size, int $maxPages): array
{
    $all = []; $seen = [];
    for ($i = 0; $i < $maxPages; $i++) {
        $sep = strpos($path, '?') === false ? '?' : '&';
        $rows = $crm->get($path . $sep . 'limit=' . $size . '&offset=' . ($i * $size));
        if ($rows === null) return [$i === 0 ? null : $all, 'uCRM gave no usable answer on page ' . ($i + 1) . ' (' . $crm->why . ')', true];
        if ($rows === []) return [$all, '', false];
        if (!isList($rows)) return [$i === 0 ? null : $all, 'uCRM answered a JSON object, not a list, on page ' . ($i + 1), true];
        $first = is_array($rows[0]) ? (int)($rows[0]['id'] ?? 0) : 0;
        if ($first > 0 && isset($seen[$first])) return [$all, 'uCRM repeated a page: the offset is not honoured, so only the first ' . count($all) . ' rows were counted', true];
        $odd = 0;
        foreach ($rows as $r) { if (is_array($r)) { $all[] = $r; $id = (int)($r['id'] ?? 0); if ($id > 0) $seen[$id] = true; } else $odd++; }
        if ($odd > 0) return [$all, $odd . ' element(s) on page ' . ($i + 1) . ' are not records', true];
        if (count($rows) < $size) return [$all, '', false];
    }
    return [$all, 'stopped after ' . $maxPages . ' pages', true];
}
/** A read list's outcome, printed: true when it may be used (complete or partial), false when not read. */
function listRead(string $key, string $what, $res): bool
{
    [$rows, $note, $part] = $res;
    $GLOBALS['part'][$key] = $rows === null || $part;
    if ($rows === null) { notRead($what . ': ' . $note); return false; }
    if ($part) partly($what . ': ' . $note);
    return true;
}
$part = ['products' => true, 'surcharges' => true, 'services' => true, 'invoices' => true, 'quotes' => true];   // true until read whole
$crm = new GetOnlyCrm(CrmApiClient::fromUcrm($root, $config));
$crmOk = $crm->isConfigured();
line('  uCRM: ' . ($crmOk ? 'configured' : 'NOT configured'));
$nk = fn($s) => $GLOBALS['have']['ShopCatalogue'] ? ShopCatalogue::nameKey((string)$s) : mb_strtolower(trim((string)preg_replace('/\s+/u', ' ', (string)$s)));
$isSc = fn($s) => $nk($s) === 'support charges';
$isRf = fn($s) => $nk($s) === 'regulatory fee';
$likeSc = fn($s) => !$isSc($s) && preg_match('/support/i', (string)$s) === 1;
$likeRf = fn($s) => !$isRf($s) && preg_match('/regulat|\bucc\b/i', (string)$s) === 1;

// ── the catalogue: the kits' and the fees' names (the installed assets/shop/catalogue.json) ─────────────────────────
$match = ['mini-kit' => [], 'standard-kit' => [], 'regulatory-fee' => [], 'support-charges' => []];
if ($have['ShopCatalogue']) {
    $cat = ShopCatalogue::load($root);
    foreach (array_keys($match) as $slug) { $it = ShopCatalogue::bySlug($cat, $slug); if ($it !== null) $match[$slug] = array_map([ShopCatalogue::class, 'nameKey'], (array)$it['match']); }
}
$kitKeys = array_merge($match['mini-kit'], $match['standard-kit']);
line('  the catalogue\'s names: Mini kit ' . count($match['mini-kit']) . ', Standard kit ' . count($match['standard-kit']) . ', Regulatory Fee ' . count($match['regulatory-fee']) . ', Support Charges ' . count($match['support-charges'])
    . ($kitKeys === [] ? ' — NOTE: no kit name, so a kit is found by product id alone' : ''));

// ── uCRM, read once: products, surcharges, services and their surcharges, invoices (90 days), quotations ─────────
$products = null; $ids = ['mini' => [], 'standard' => [], 'rf' => [], 'sc' => []];
$surcharges = null; $services = null; $invoices = null; $quotes = null;
if ($crmOk) {
    $res = pages($crm, 'products', 200, 50);
    if (listRead('products', 'uCRM products', $res)) {
        $products = $res[0];
        foreach ($products as $p) {
            $id = $p['id'] ?? null; if (!is_int($id) || $id < 1) continue;
            $k = $nk($p['name'] ?? '');
            if (in_array($k, $match['mini-kit'], true)) $ids['mini'][] = $id;
            if (in_array($k, $match['standard-kit'], true)) $ids['standard'][] = $id;
            if ($k === 'regulatory fee' || in_array($k, $match['regulatory-fee'], true)) $ids['rf'][] = $id;
            if ($k === 'support charges' || in_array($k, $match['support-charges'], true)) $ids['sc'][] = $id;
        }
        foreach ($ids as &$l) { $l = array_values(array_unique($l)); sort($l); } unset($l);
    }
    $res = pages($crm, 'surcharges', 200, 20);           if (listRead('surcharges', 'uCRM surcharges', $res)) $surcharges = $res[0];
    $res = pages($crm, 'clients/services', 500, 40);     if (listRead('services', 'uCRM services', $res)) $services = $res[0];
    $res = pages($crm, 'invoices?createdDateFrom=' . gmdate('Y-m-d', $now - 91 * 86400), 100, 100); if (listRead('invoices', 'uCRM invoices', $res)) $invoices = $res[0];
    $res = pages($crm, 'quotes?createdDateFrom=' . gmdate('Y-m-d', $sinceTs - 86400), 100, 100);    if (listRead('quotes', 'uCRM quotations', $res)) $quotes = $res[0];
}
$idList = fn(array $l) => $l === [] ? 'none' : (count($l) . ' (id ' . implode(', ', $l) . ')');
if ($products !== null) {
    line('  uCRM products: ' . count($products) . ' read · Mini kit ' . $idList($ids['mini']) . ' · Standard kit ' . $idList($ids['standard'])
        . ' · Regulatory Fee ' . $idList($ids['rf']) . ' · Support Charges ' . $idList($ids['sc']));
    if (count($products) === 0) inconclusive('uCRM lists no product at all ([] and {} decode alike): no kit or fee can be found by id');
}

/** An item's label and product id, and whether it is a kit, the Regulatory Fee or Support Charges (by id or by exact name). */
$lineIs = function (array $it) use ($ids, $kitKeys, $nk, $isRf, $isSc): array {
    $pid = (int)($it['productId'] ?? 0);
    $k = $nk($it['label'] ?? '');
    $kitById = $pid > 0 && (in_array($pid, $ids['mini'], true) || in_array($pid, $ids['standard'], true));
    $kitByName = in_array($k, $kitKeys, true);
    return [
        'kit' => $kitById || $kitByName, 'kitById' => $kitById, 'kitByNameOnly' => $kitByName && !$kitById,
        'mini' => ($pid > 0 && in_array($pid, $ids['mini'], true)) || in_array($k, $GLOBALS['match']['mini-kit'], true),
        'rf' => ($pid > 0 && in_array($pid, $ids['rf'], true)) || $isRf($it['label'] ?? ''),
        'sc' => ($pid > 0 && in_array($pid, $ids['sc'], true)) || $isSc($it['label'] ?? ''),
        'q' => is_numeric($it['quantity'] ?? null) ? (float)$it['quantity'] : 1.0,
    ];
};
/** The rows of a uCRM list whose createdDate falls in [from, now]: [rows, outside, no readable date]. */
$window = function (array $rows, int $from) use ($now): array {
    $in = []; $out = 0; $bad = 0;
    foreach ($rows as $r) {
        $t = strtotime((string)($r['createdDate'] ?? ''));
        if ($t === false) { $bad++; continue; }
        if ($t < $from || $t > $now + 86400) { $out++; continue; }
        $in[] = $r;
    }
    return [$in, $out, $bad];
};
$statusOf = fn(array $r) => is_int($r['status'] ?? null) || (is_string($r['status'] ?? null) && ctype_digit($r['status'])) ? (string)(int)$r['status'] : 'other';

// ── N-FW1 ─────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-FW1 — is Support Charges billed to anyone? (every service\'s surcharges; invoice lines over 90 days)');
$fw1 = ['svc' => null, 'inv' => null];
section(function () use ($crmOk, $products, $ids, $surcharges, $services, $invoices, $crm, $window, $statusOf, $lineIs, $isSc, $likeSc, $nk, $now, $part, &$fw1) {
    if (!$crmOk) { notRead('uCRM is not configured for the plugin'); return; }
    if ($products === null) notRead('uCRM products: Support Charges lines are matched by their exact name only');
    // the surcharges uCRM defines
    $scSur = []; $allSur = [];   // the Support Charges surcharges' ids; every surcharge id uCRM lists
    if ($surcharges !== null) {
        $like = 0;
        foreach ($surcharges as $s) {
            $id = (int)($s['id'] ?? 0);
            if ($id > 0) $allSur[] = $id;
            if ($isSc($s['name'] ?? '') || $isSc($s['invoiceLabel'] ?? '')) { if ($id > 0) $scSur[] = $id; }
            elseif ($likeSc($s['name'] ?? '') || $likeSc($s['invoiceLabel'] ?? '')) $like++;
        }
        sort($scSur);
        line('  surcharges uCRM defines: ' . (count($surcharges) === 0 ? '0 — an empty answer ([] and {} decode alike), consistent with none ever created'
            : count($surcharges) . ' read · named Support Charges ' . (count($scSur) ? count($scSur) . ' (id ' . implode(', ', $scSur) . ')' : 'none') . ' · named like "support" otherwise ' . $like));
    }
    // every service that is not ended, and its own surcharges
    if ($services === null) { notRead('uCRM services: no service\'s surcharges could be read'); }
    else {
        $by = []; $todo = [];
        foreach ($services as $s) { $st = $statusOf($s); bump($by, $st); $id = (int)($s['id'] ?? 0); if ($st !== '2' && $id > 0) $todo[] = [$id, $st]; }
        line('  services: ' . count($services) . ' read · by status code: ' . counts($by) . ' (2 is ended; every other code is read below)');
        $read = 0; $failed = 0; $why = []; $streak = 0; $stopped = 0; $withAny = 0; $withSc = 0; $withLike = 0; $scBy = []; $unjudged = 0;
        foreach ($todo as $n => [$sid, $st]) {
            if ($streak >= 3) { $stopped = count($todo) - $n; break; }
            $rows = $crm->get('clients/services/' . $sid . '/service-surcharges');
            if ($rows === null || !isList($rows)) { $failed++; $streak++; bump($why, $rows === null ? $crm->why : 'a JSON object, not a list'); continue; }
            $streak = 0; $read++;
            if ($rows === []) continue;
            $withAny++; $hit = false; $lk = false;
            foreach ($rows as $r) {
                if (!is_array($r)) continue;
                $lab = $r['invoiceLabel'] ?? ($r['name'] ?? '');
                if (in_array((int)($r['surchargeId'] ?? 0), $scSur, true) || $isSc($lab) || $isSc($r['name'] ?? '')) $hit = true;
                else {
                    if ($likeSc($lab) || $likeSc($r['name'] ?? '')) $lk = true;
                    // not Support Charges by its id or its name — but only a surcharge uCRM's list names is known not to be
                    if (!in_array((int)($r['surchargeId'] ?? 0), $allSur, true)) $unjudged++;
                }
            }
            if ($hit) { $withSc++; bump($scBy, $st); }
            if ($lk) $withLike++;
        }
        $m = count($todo);
        line('  services not ended: ' . $m . ' · their surcharges read: ' . $read . ' of ' . $m . ($failed ? ' · failed ' . $failed . ' (' . counts($why) . ')' : '') . ($stopped ? ' · not asked, after three failures in a row: ' . $stopped : ''));
        if ($m === 0) inconclusive('no service that is not ended: nothing to read');
        elseif ($read === 0) notRead('no service\'s surcharges could be read');
        elseif ($read < $m) partly('the surcharges of ' . ($m - $read) . ' service(s) could not be read');
        if ($read > 0) {
            line('    with any surcharge: ' . $withAny . ' (an empty answer counts as none: [] and {} decode alike)');
            line('    with a Support Charges surcharge (by surcharge id, or its exact name): ' . $withSc . ($withSc ? ' — by service status code: ' . counts($scBy) : ''));
            line('    with a surcharge named like "support" otherwise: ' . $withLike);
            if ($surcharges !== null && count($surcharges) === 0 && $withAny > 0) line('    NOTE: uCRM\'s surcharge list was empty, yet ' . $withAny . ' service(s) carry a surcharge — the list is not what it seems');
            line('    surcharges on services that cannot be identified (not Support Charges by name, and their surcharge not in uCRM\'s list' . ($surcharges === null ? ', which was NOT read' : '') . '): ' . $unjudged);
            if ($unjudged > 0) partly($unjudged . ' surcharge(s) on services could not be identified: whether they are Support Charges is not known');
            $fw1['svc'] = ['sc' => $withSc, 'like' => $withLike, 'unjudged' => $unjudged, 'complete' => $read === $m && $m > 0 && !$part['services']];
        }
    }
    // invoice lines, 90 days
    if ($invoices === null) { notRead('uCRM invoices'); return; }
    [$in, $out, $bad] = $window($invoices, $now - 90 * 86400);
    $by = []; $pro = 0; $withLine = 0; $sidLines = 0; $pidLines = 0; $types = []; $scInv = 0; $scLines = 0; $scBy = []; $likeInv = 0; $surInv = 0; $surSc = 0;
    foreach ($in as $iv) {
        bump($by, $statusOf($iv)); if (!empty($iv['proforma'])) $pro++;
        $items = isList($iv['items'] ?? null) ? $iv['items'] : [];
        if ($items !== []) $withLine++;
        $hasSc = false; $hasLike = false; $hasSur = false; $surIsSc = false;
        foreach ($items as $it) {
            if (!is_array($it)) continue;
            if ((int)($it['serviceId'] ?? 0) > 0) $sidLines++;
            if ((int)($it['productId'] ?? 0) > 0) $pidLines++;
            $ty = (string)($it['type'] ?? ''); bump($types, preg_match('/^[A-Za-z_]{1,20}$/', $ty) ? $ty : ($ty === '' ? '(none)' : 'other'));
            $li = $lineIs($it);
            if ($li['sc']) { $hasSc = true; $scLines++; }
            elseif ($likeSc($it['label'] ?? '')) $hasLike = true;
            if (!empty($it['serviceSurchargeId'])) { $hasSur = true; if ($li['sc'] || $likeSc($it['label'] ?? '')) $surIsSc = true; }
        }
        if ($hasSc) { $scInv++; bump($scBy, $statusOf($iv)); }
        if ($hasLike) $likeInv++;
        if ($hasSur) { $surInv++; if ($surIsSc) $surSc++; }
    }
    line('  invoices of the last 90 days: ' . count($in) . ' read' . ($out ? ' (' . $out . ' outside the window, skipped)' : '') . ($bad ? ' · ' . $bad . ' with no readable date, NOT counted' : '')
        . ' · by status code: ' . counts($by) . ' · proforma: ' . $pro);
    if ($bad > 0) partly($bad . ' invoice(s) carry no readable date');
    if (count($in) === 0) { inconclusive('no invoice in the window: nothing to read'); return; }
    line('    positive control: invoices with a line ' . $withLine . ' · lines with a serviceId ' . $sidLines . ' · lines with a productId ' . $pidLines . ' · line types: ' . counts($types));
    if ($withLine === 0) { inconclusive('no invoice carries a line: the lines could not be read'); return; }
    line('    with a Support Charges line (by product id or its exact name): ' . $scInv . ' invoice(s), ' . $scLines . ' line(s)' . ($scInv ? ' — by invoice status code: ' . counts($scBy) : ''));
    line('    with a line named like "support" otherwise: ' . $likeInv);
    line('    with a surcharge line (serviceSurchargeId set): ' . $surInv . ($surInv ? ' — of them named like Support Charges: ' . $surSc : ''));
    $fw1['inv'] = ['sc' => $scInv, 'like' => $likeInv, 'n' => count($in), 'complete' => !$part['invoices'] && $bad === 0];
});
if ($fw1['svc'] !== null && $fw1['inv'] !== null) {
    $billed = $fw1['svc']['sc'] + $fw1['inv']['sc'];
    $why = [];   // what keeps a "none" from settling the question
    if (!$fw1['svc']['complete']) $why[] = 'the services were read only in part';
    if ($fw1['svc']['unjudged'] > 0) $why[] = $fw1['svc']['unjudged'] . ' surcharge(s) on services could not be identified';
    if (!$fw1['inv']['complete']) $why[] = 'the invoices were read only in part';
    if ($products === null || $products === [] || $part['products']) $why[] = 'uCRM products were not read whole: a Support Charges line is found by its exact name only';
    $look = ($fw1['svc']['like'] || $fw1['inv']['like']) ? 'named like "support" to look at: ' . $fw1['svc']['like'] . ' service(s), ' . $fw1['inv']['like'] . ' invoice(s)' : '';
    $res = $billed ? 'Support Charges IS billed: ' . $fw1['svc']['sc'] . ' service(s), ' . $fw1['inv']['sc'] . ' invoice(s) of 90 days'
        : ($why === [] ? 'Support Charges is billed to no service and on no invoice of 90 days' : 'NOT settled — none found in what was read, but ' . implode('; ', $why));
    line('  RESULT: ' . $res . ($look ? ' · ' . $look : '') . ($billed && $why !== [] ? ' — and ' . implode('; ', $why) : ''));
    forOwner('N-FW1: ' . $res . ($billed ? ': FW-D1 and FW-D2 do NOT hold as written' . ($why !== [] ? ' (and ' . implode('; ', $why) . ')' : '') : '') . ($look ? '; ' . $look : ''));
} elseif (!in_array('N-FW1: STOPPED', array_map(fn($o) => substr($o, 0, 14), $owner), true)) forOwner('N-FW1: NOT settled — a part could not be read (above)');

// ── N-FW2 and N-FW6: kit lines without the Regulatory Fee ──────────────────────────────────────────────────────────
/** Kit documents (invoices or quotations) and those without the fee: printed, and returned for the owner's line. */
$kitCount = function (array $docs, string $what) use ($lineIs, $likeRf, $statusOf, $ids): ?array {
    $kit = 0; $byId = 0; $byNameOnly = 0; $mini = 0; $std = 0; $withRf = 0; $without = 0; $fewer = 0; $looksRf = 0; $byStatus = []; $withoutBy = [];
    foreach ($docs as $d) {
        $items = isList($d['items'] ?? null) ? $d['items'] : [];
        $k = false; $id = false; $nm = false; $mi = false; $kq = 0.0; $rq = 0.0; $rf = false; $lr = false;
        foreach ($items as $it) {
            if (!is_array($it)) continue;
            $li = $lineIs($it);
            if ($li['kit']) { $k = true; $kq += $li['q']; if ($li['kitById']) $id = true; elseif ($li['kitByNameOnly']) $nm = true; if ($li['mini']) $mi = true; }
            if ($li['rf']) { $rf = true; $rq += $li['q']; }
            elseif ($likeRf($it['label'] ?? '')) $lr = true;
        }
        if (!$k) continue;
        $kit++; bump($byStatus, $statusOf($d));
        if ($id) $byId++; elseif ($nm) $byNameOnly++;
        if ($mi) $mini++; else $std++;   // a document with both counts as Mini
        if ($rf) { $withRf++; if ($rq < $kq) $fewer++; }
        else { $without++; bump($withoutBy, $statusOf($d)); if ($lr) $looksRf++; }
    }
    line('  ' . $what . ' with a Starlink kit line: ' . $kit . ' — found by the kit\'s product id ' . $byId . ', by its exact name only ' . $byNameOnly
        . ($ids['mini'] === [] && $ids['standard'] === [] ? ' (no kit product id is known: by name alone)' : '') . ' · with a Mini kit ' . $mini . ', a Standard kit only ' . $std . ' · by status code: ' . counts($byStatus));
    if ($kit === 0) { inconclusive('no ' . $what . ' with a kit line: nothing to compare'); return null; }
    line('    with the Regulatory Fee (by product id or its exact name): ' . $withRf . ($fewer ? ' — of them with fewer fees than kits: ' . $fewer : ''));
    line('    WITHOUT the Regulatory Fee: ' . $without . ($without ? ' — by status code: ' . counts($withoutBy) . ($looksRf ? ' · of them with a line named like "regulatory" or "UCC": ' . $looksRf : '') : ''));
    return ['kit' => $kit, 'without' => $without, 'fewer' => $fewer];
};

head('N-FW2 — is the Regulatory Fee charged on kit sales? (invoices of the last 60 days)');
section(function () use ($crmOk, $invoices, $window, $kitCount, $now, $products, $part) {
    if (!$crmOk) { notRead('uCRM is not configured for the plugin'); forOwner('N-FW2: NOT read'); return; }
    if ($invoices === null) { notRead('uCRM invoices'); forOwner('N-FW2: NOT read'); return; }
    if ($products === null) line('  NOTE: uCRM\'s products were not read: kits and the fee are found by their exact names only');
    [$in, $out, $bad] = $window($invoices, $now - 60 * 86400);
    line('  invoices of the last 60 days: ' . count($in) . ' (from the 90-day reading' . ($bad ? '; ' . $bad . ' with no readable date' : '') . ')');
    if (count($in) === 0) { inconclusive('no invoice in the window'); forOwner('N-FW2: INCONCLUSIVE (no invoice of 60 days)'); return; }
    $r = $kitCount($in, 'invoices');
    if ($r === null) { forOwner('N-FW2: INCONCLUSIVE (no kit invoice of 60 days)'); return; }
    forOwner('N-FW2: ' . ($part['invoices'] || $bad > 0 ? '(the invoices read only in part) ' : '') . ($products === null || $products === [] || $part['products'] ? '(uCRM products not read whole: kits and the fee found by name only) ' : '') . 'kit invoices of 60 days without the Regulatory Fee: ' . $r['without'] . ' of ' . $r['kit'] . ($r['fewer'] ? '; with fewer fees than kits: ' . $r['fewer'] : '')
        . ($r['without'] ? ' — the interim sentence already says the fee is charged on top: for the owner AT ONCE' : ''));
});

// ── the book, copied ─────────────────────────────────────────────────────────────────────────────────────────────
$book = $data . '/plugin.sqlite3';
$copyDir = null; $bk = null; $bookNote = '';
register_shutdown_function(static function () use (&$copyDir, &$bk): void {
    $bk = null;
    if ($copyDir !== null && is_dir($copyDir)) { foreach (glob($copyDir . '/*') ?: [] as $f) @unlink($f); @rmdir($copyDir); }
});
if (!is_file($book)) $bookNote = 'no book at the data directory';
else {
    try {
        $tmp = rtrim((string)(getenv('TMPDIR') ?: '/tmp'), '/');   // the wrapper sets it, and removes any copy left by an interrupted run
        $size = (int)@filesize($book); $free = (int)@disk_free_space($tmp);
        if ($free < $size * 3 + 67108864) $bookNote = 'the container\'s temporary folder has too little space for a copy of the book';
        else {
            $copyDir = $tmp . '/fw-readings-' . bin2hex(random_bytes(6));
            if (!@mkdir($copyDir, 0700)) { $copyDir = null; $bookNote = 'no folder could be made for the copy'; }
            else {
                $copy = $copyDir . '/copy.sqlite3';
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
$has = function (string $t) use (&$bk): bool {
    if ($bk === null) return false;
    $st = $bk->prepare("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?"); $st->execute([$t]);
    return $st->fetchColumn() !== false;
};
$store = null;   // the settings' store row (kyc_config, id 0): what the settings screens show
if ($bk !== null && $has('kyc_config')) {
    $raw = $bk->query('SELECT data FROM [kyc_config] WHERE id = 0')->fetchColumn();
    $store = $raw === false ? false : json_decode((string)$raw, true);
}

// ── N-FW3 ─────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-FW3 — the live Knowledge Base rows (flags only, never a text)');
section(function () use (&$bk, $has, $bookNote, $root) {
    if ($bk === null) { notRead($bookNote); forOwner('N-FW3: NOT read'); return; }
    if (!$has('knowledge_items')) { notRead('the book has no knowledge_items table'); forOwner('N-FW3: NOT read'); return; }
    $tot = (int)$bk->query('SELECT COUNT(*) FROM knowledge_items')->fetchColumn();
    $app = (int)$bk->query("SELECT COUNT(*) FROM knowledge_items WHERE status = 'approved'")->fetchColumn();
    line('  knowledge_items: ' . $tot . ' rows, ' . $app . ' approved (only approved rows reach the prompt; of a "tbc" row only its title does)');
    if ($tot === 0) { inconclusive('the Knowledge Base is empty'); forOwner('N-FW3: INCONCLUSIVE (the Knowledge Base is empty)'); return; }
    $seedFile = $root . '/tools/knowledge_seed.json';
    $seed = is_file($seedFile) ? json_decode((string)@file_get_contents($seedFile), true) : null;
    $seedBy = [];
    if (is_array($seed) && isList($seed['items'] ?? null)) {
        foreach ($seed['items'] as $it) if (is_array($it) && isset($it['item_key'])) $seedBy[(string)$it['item_key']] = $it;
    } else partly('the installed seed (tools/knowledge_seed.json) could not be read: "equal to the seed" is not judged');
    $st = $bk->prepare('SELECT kind, title, answer, wa_answer, status, updated_by FROM knowledge_items WHERE item_key = ?');
    line('  key | present | kind | status | seeded or edited | equal to the installed seed | names UCC | URA | Support Charges');
    $sum = [];
    foreach (KB_KEYS as $key) {
        $st->execute([$key]); $r = $st->fetch(PDO::FETCH_ASSOC); $st->closeCursor();
        if ($r === false) { line('  ' . $key . ' | ABSENT' . (isset($seedBy[$key]) ? ' (the installed seed has it)' : ' (the installed seed has none)')); $sum[] = $key . ' absent'; continue; }
        $where = function (string $re) use ($r): string {
            $w = [];
            foreach (['title', 'answer', 'wa_answer'] as $c) if (preg_match($re, (string)($r[$c] ?? ''))) $w[] = $c;
            return $w === [] ? 'no' : 'YES (' . implode(', ', $w) . ')';
        };
        $eq = '-';
        if ($seedBy !== []) {
            $s = $seedBy[$key] ?? null;
            $eq = $s === null ? 'no seed entry' : (((string)($r['kind'] ?? '') === (string)($s['kind'] ?? 'fact') && (string)($r['title'] ?? '') === (string)($s['title'] ?? $key)
                && (string)($r['answer'] ?? '') === (string)($s['answer'] ?? '') && (string)($r['wa_answer'] ?? '') === (string)($s['wa_answer'] ?? '')) ? 'yes' : 'NO');
        }
        $kind = preg_match('/^[a-z]{1,10}$/', (string)$r['kind']) ? (string)$r['kind'] : 'other';
        $status = preg_match('/^[a-z]{1,10}$/', (string)$r['status']) ? (string)$r['status'] : 'other';
        $who = (string)$r['updated_by'] === 'seed' ? 'seeded' : 'edited by a person';
        line(sprintf('  %s | present | %s | %s | %s | %s | %s | %s | %s', $key, $kind, $status, $who,
            $eq, $where('/\bucc\b/i'), $where('/\bura\b/i'), $where('/support\s+charges/i')));
        $names = array_keys(array_filter(['UCC' => $where('/\bucc\b/i'), 'URA' => $where('/\bura\b/i'), 'Support Charges' => $where('/support\s+charges/i')], fn($w) => $w !== 'no'));
        $sum[] = $key . ' ' . $who . ', ' . $status . ($names === [] ? '' : ', names ' . implode(' and ', $names));
    }
    forOwner('N-FW3: ' . implode('; ', $sum));
});

// ── N-FW4 ─────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-FW4 — the three tax settings: the files the assistant reads, and the store row the settings screens show');
section(function () use ($config, $store, &$bk, $bookNote, $unreadSettings) {
    if ($unreadSettings !== []) { notRead('the settings: ' . implode(', ', $unreadSettings) . ' cannot be read by the book\'s owner, so "absent" below would mean "not read"'); forOwner('N-FW4: NOT read (' . implode(', ', $unreadSettings) . ' unreadable)'); return; }
    $vals = []; $short = function (string $d): string { $p = strpos($d, ' — '); return $p === false ? $d : substr($d, $p + strlen(' — ')); }; $fl = []; $diff = [];
    foreach (TAX_KEYS as $k) {
        $f = describe($config, $k);
        $s = $bk === null ? 'NOT READ' : (!is_array($store) ? ($store === false ? 'no store row' : 'no settings table') : describe($store, $k));
        line(sprintf('  %-26s file: %s', $k, $f));
        line(sprintf('  %-26s store row: %s', '', $s === $f ? 'the same' : $s));
        $fl[] = $short($f); if ($bk !== null && $s !== $f) $diff[] = $k . ' (' . $short($s) . ')';
        $vals[] = array_key_exists($k, $config) && is_scalar($config[$k]) ? (string)$config[$k] : null;
    }
    if ($bk === null) notRead('the store row: ' . $bookNote);
    $one = count(array_unique(array_map('serialize', $vals))) === 1 && $vals[0] !== null;
    line('  the three files\' values are one text: ' . ($one ? 'yes' : 'NO'));
    forOwner('N-FW4: the files hold ' . ($one ? 'one text, ' . $fl[0] : implode('; ', array_map(fn($k, $l) => $k . ': ' . $l, TAX_KEYS, $fl)))
        . ' · the store row ' . ($bk === null ? 'NOT read' : ($diff === [] ? 'the same' : 'differs: ' . implode('; ', $diff))));
});

// ── N-FW5 ─────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-FW5 — the follow-up scan: the kept pre-11 Dec settings, and 30 days of closings re-scanned with the strip');
section(function () use ($keptArg) {
    $p = explode(' ', $keptArg);
    if ($p[0] !== 'ok') {
        $why = $keptArg === 'unreadable' ? 'the kept file could not be read' : ($keptArg === 'bad' ? 'the kept file is not what tax-wording-now.sh writes'
            : 'there is no kept file' . ((int)substr($keptArg, 7) > 0 ? ' (' . (int)substr($keptArg, 7) . ' restored cop' . ((int)substr($keptArg, 7) === 1 ? 'y' : 'ies') . ' beside it: a restore ran)' : ''));
        notRead('the kept values: ' . $why);
        forOwner('N-FW5: the kept values NOT read (' . $why . ')');
        return;
    }
    line('  the kept values (tax-wording-kept.json, kept ' . $p[1] . '):');
    $nomatch = []; $compared = 0; $nulls = 0;
    foreach (TAX_KEYS as $i => $k) {
        $v = $p[2 + $i];
        if ($v === 'null') { $nulls++; line(sprintf('    %-26s null (the setting was absent then: the plugin\'s default, on the legacy list, was in effect)', $k)); continue; }
        if ($v === 'bad') { line(sprintf('    %-26s not text', $k)); $nomatch[] = $k; continue; }
        [$len, $sha] = explode(':', $v);
        $compared++;
        $l = labelOfHash($sha);
        if (!isset(LEGACY[$l])) $nomatch[] = $k;
        line(sprintf('    %-26s %d bytes, sha256 %s — %s', $k, (int)$len, h4($sha), isset(LEGACY[$l]) ? 'MATCHES ' . $l : ($l === 'ANOTHER TEXT' ? 'NO MATCH: its text must be added to the legacy list before the build' : 'NO MATCH with the legacy list (it is ' . $l . ')')));
    }
    line('  compared: ' . $compared . ' of 3 · null: ' . $nulls);
    if ($compared === 0 && $nomatch === []) { inconclusive('no kept value to compare'); forOwner('N-FW5: the kept values INCONCLUSIVE (none to compare)'); return; }
    forOwner('N-FW5: the kept values ' . ($nomatch === [] ? 'match the legacy list (' . $compared . ' compared, ' . $nulls . ' null)' : 'do NOT all match the legacy list (' . implode(', ', $nomatch) . '): their texts go in the list before the build'));
});
section(function () use (&$bk, $has, $bookNote, $scanOk, $now, $fmt) {
    if ($bk === null) { notRead($bookNote); forOwner('N-FW5: the closings NOT read'); return; }
    if (!$scanOk) { notRead('the installed escalation scan (EmailReplyPolicy) is missing or failed its controls'); forOwner('N-FW5: the closings NOT read'); return; }
    if (!$has('followups') || !$has('followup_events') || !$has('wa_messages')) { notRead('the book lacks followups, followup_events or wa_messages'); forOwner('N-FW5: the closings NOT read'); return; }
    $cut = gmdate('Y-m-d H:i:s', $now - 30 * 86400);
    $fs = $bk->prepare("SELECT id, conversation_id, closed_at FROM followups WHERE close_reason = 'escalated' AND closed_at >= ? ORDER BY id");
    $fs->execute([$cut]); $rows = $fs->fetchAll(PDO::FETCH_ASSOC);
    $ev = $bk->prepare("SELECT actor, detail FROM followup_events WHERE followup_id = ? AND event = 'closed' ORDER BY id DESC LIMIT 1");
    $by = ['the gate (actor system, its word readable)' => 0, 'the assistant\'s verdict (actor ai)' => 0, 'staff or another actor' => 0, 'actor system, its detail not recognised' => 0, 'no closing event' => 0];
    $gate = [];
    foreach ($rows as $f) {
        $ev->execute([(int)$f['id']]); $e = $ev->fetch(PDO::FETCH_ASSOC); $ev->closeCursor();
        if ($e === false) { $by['no closing event']++; continue; }
        $a = (string)$e['actor'];
        if ($a === 'system') {
            if (preg_match('/^escalated — the thread mentions "([a-z ]{2,30})" — a person must handle this$/u', (string)$e['detail'], $m) && in_array($m[1], EmailReplyPolicy::ESCALATION_WORDS, true)) {
                $by['the gate (actor system, its word readable)']++; $gate[] = [(int)$f['conversation_id'], (string)$f['closed_at'], $m[1]];
            } else $by['actor system, its detail not recognised']++;
        } elseif ($a === 'ai') $by['the assistant\'s verdict (actor ai)']++;
        else $by['staff or another actor']++;
    }
    line('  follow-ups closed "escalated" since ' . $fmt($now - 30 * 86400) . ' Kampala: ' . count($rows) . ' — ' . implode(' · ', array_map(fn($k, $n) => "$k $n", array_keys($by), $by)));
    $words = []; foreach ($gate as $g) bump($words, $g[2]);
    line('  the gate\'s closings by the word it recorded: ' . counts($words));
    if ($gate === []) { inconclusive('no closing by the gate in 30 days: nothing to re-scan'); forOwner('N-FW5: INCONCLUSIVE (no closing by the gate in 30 days)'); return; }
    // The thread as the gate read it: of the rows stored by the closing (created_at, UTC like closed_at — sent_at can be
    // a local clock, or a synced message's own time), the newest 60 in getMessages' order (sent_at DESC, id DESC), every
    // body whole (5.18.107, and 5.18.108 with the full layout off). Then the same thread with §FW.3.5's strip.
    $ms = $bk->prepare('SELECT direction, body FROM (SELECT id, sent_at, direction, body FROM wa_messages WHERE conversation_id = ? AND created_at <= ? ORDER BY sent_at DESC, id DESC LIMIT 60) sub ORDER BY sent_at ASC, id ASC');
    $norm = fn(string $s) => mb_strtolower(trim((string)preg_replace('/\s+/u', ' ', $s)));
    $strip = array_values(array_unique(array_filter(array_map($norm, array_values(LEGACY + NEWTEXT)), 'strlen')));
    usort($strip, fn($a, $b) => mb_strlen($b) <=> mb_strlen($a));   // the longest first
    $same = 0; $other = 0; $none = 0; $empty = 0; $after = []; $gone = 0; $uccIn = 0; $uccOwn = 0; $change = [];
    foreach ($gate as [$cid, $at, $w]) {
        $ms->execute([$cid, $at]); $msgs = $ms->fetchAll(PDO::FETCH_ASSOC); $ms->closeCursor();
        if ($msgs === []) { $empty++; continue; }
        $whole = implode("\n", array_map(fn($m) => (string)($m['body'] ?? ''), $msgs));
        $r0 = EmailReplyPolicy::scanForEscalation($whole);
        if (empty($r0['escalate'])) { $none++; continue; }
        if ($r0['matched'] !== $w) { $other++; continue; }
        $same++;
        $parts = []; $inText = [];
        foreach ($msgs as $m) {
            $b = (string)($m['body'] ?? '');
            if (($m['direction'] ?? '') === 'out') { $t = $norm($b); foreach ($strip as $s) $t = str_replace($s, ' ', $t); $parts[] = $t; }
            else { $parts[] = $b; $inText[] = $b; }
        }
        $r1 = EmailReplyPolicy::scanForEscalation(implode("\n", $parts));
        if (empty($r1['escalate'])) { $gone++; bump($change, $w . ' → none'); continue; }
        bump($after, $r1['matched']);
        if ($r1['matched'] !== $w) bump($change, $w . ' → ' . $r1['matched']);
        if ($r1['matched'] === 'ucc') {
            if (preg_match('/\bucc\b/', ' ' . strtolower((string)preg_replace('/\s+/', ' ', implode("\n", $inText))) . ' ')) $uccIn++; else $uccOwn++;
        }
    }
    $g = count($gate);
    line('  threads rebuilt (the newest 60 of the messages stored by the closing, every body whole): ' . $same . ' of ' . $g . ' found the recorded word first'
        . ($other ? ' · found another word first: ' . $other : '') . ($none ? ' · found none: ' . $none : '') . ($empty ? ' · no message left: ' . $empty : ''));
    if ($same === 0) { inconclusive('no thread could be rebuilt as the gate read it'); forOwner('N-FW5: INCONCLUSIVE (no thread could be rebuilt)'); return; }
    if ($same < $g) partly(($g - $same) . ' closing(s) could not be rebuilt as the gate read them: the counts below cover ' . $same);
    line('  with the strip (§FW.3.5: our own fixed sentences, the five legacy and the two new, removed from our own messages):');
    line('    would no longer escalate: ' . $gone . ' of ' . $same);
    line('    would still escalate, by the first word left: ' . counts($after));
    line('    the word changed: ' . counts($change));
    if (($after['ucc'] ?? 0) > 0) line('    of those still on "ucc": in a customer\'s message ' . $uccIn . ' · only in our own messages ' . $uccOwn . ($uccOwn ? ' (a form of our sentence the list does not hold, or a paraphrase)' : ''));
    forOwner('N-FW5: of ' . $same . ' closing(s) by the gate in 30 days (rebuilt), ' . $gone . ' would no longer escalate with the strip (FW-O2)' . ($same < $g ? '; ' . ($g - $same) . ' not rebuilt' : ''));
});

// ── N-FW6 ─────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-FW6 — kit quotations without the Regulatory Fee line (uCRM quotations since ' . $sinceArg . ')');
section(function () use ($crmOk, $quotes, $window, $kitCount, $sinceTs, $sinceArg, $products, $part) {
    if (!$crmOk) { notRead('uCRM is not configured for the plugin'); forOwner('N-FW6: NOT read'); return; }
    if ($quotes === null) { notRead('uCRM quotations'); forOwner('N-FW6: NOT read'); return; }
    if ($products === null) line('  NOTE: uCRM\'s products were not read: kits and the fee are found by their exact names only');
    [$in, $out, $bad] = $window($quotes, $sinceTs);
    line('  quotations since ' . $sinceArg . ': ' . count($in) . ' read' . ($out ? ' (' . $out . ' outside the window, skipped)' : '') . ($bad ? ' · ' . $bad . ' with no readable date, NOT counted' : ''));
    if ($bad > 0) partly($bad . ' quotation(s) carry no readable date');
    if (count($in) === 0) { inconclusive('no quotation in the window'); forOwner('N-FW6: INCONCLUSIVE (no quotation since ' . $sinceArg . ')'); return; }
    $r = $kitCount($in, 'quotations');
    if ($r === null) { forOwner('N-FW6: INCONCLUSIVE (no kit quotation since ' . $sinceArg . ')'); return; }
    forOwner('N-FW6: ' . ($part['quotes'] || $bad > 0 ? '(the quotations read only in part) ' : '') . ($products === null || $products === [] || $part['products'] ? '(uCRM products not read whole: kits and the fee found by name only) ' : '') . 'kit quotations since ' . $sinceArg . ' without the Regulatory Fee line: ' . $r['without'] . ' of ' . $r['kit']);
});

// ── N-FW7 ─────────────────────────────────────────────────────────────────────────────────────────────────────────
head('N-FW7 — the plugin\'s hardware list, and the uCRM catalogue\'s direct mode (the book)');
section(function () use (&$bk, $has, $bookNote, $isSc, $isRf, $likeSc, $config, $data, $ids, $products, $unreadSettings) {
    if ($bk === null) { notRead($bookNote); forOwner('N-FW7: NOT read'); return; }
    if (!$GLOBALS['have']['UcrmCatalogue'] || !$GLOBALS['have']['QuoteOrganization']) { notRead('the installed plugin lacks UcrmCatalogue or QuoteOrganization'); forOwner('N-FW7: NOT read'); return; }
    $res = [];
    if (!$has('kyc_devices')) { inconclusive('the book has no kyc_devices table (the hardware list)'); $res[] = 'no hardware list'; }
    else {
        $n = 0; $dec = 0; $c = ['sc' => [0, 0, 0], 'rf' => [0, 0, 0], 'like' => [0, 0, 0]];   // rows, active (KYC form), active (retailer app)
        foreach ($bk->query('SELECT data FROM [kyc_devices]') as $row) {
            $n++; $d = json_decode((string)$row['data'], true); if (!is_array($d)) continue; $dec++;
            $nm = $d['title'] ?? ($d['name'] ?? '');
            $which = $isSc($nm) ? 'sc' : ($isRf($nm) ? 'rf' : ($likeSc($nm) ? 'like' : null));
            if ($which === null) continue;
            $c[$which][0]++;
            if (!empty($d['is_active'])) $c[$which][1]++;
            if (!isset($d['is_active']) || !empty($d['is_active'])) $c[$which][2]++;   // api/index.php: isset(is_active) ? is_active : true
        }
        line('  the hardware list (the book\'s kyc_devices table): ' . $n . ' rows, ' . $dec . ' readable');
        foreach (['sc' => 'named Support Charges', 'rf' => 'named Regulatory Fee', 'like' => 'named like "support" otherwise'] as $k => $l)
            line(sprintf('    %s: %d — active as the KYC form reads it (is_active true) %d · as the retailer app reads it (a missing or null is_active counts) %d', $l, $c[$k][0], $c[$k][1], $c[$k][2]));
        if ($dec === 0) inconclusive($n === 0 ? 'the hardware list is empty' : 'no row of the hardware list could be read');
        $res[] = 'an active Support Charges row in the hardware list: ' . ($dec === 0 ? 'not judged' : ($c['sc'][2] > 0 ? 'YES (' . $c['sc'][1] . ' by the KYC form\'s reading, ' . $c['sc'][2] . ' by the retailer app\'s)' : 'no'));
    }
    $gate = QuoteOrganization::setting($config, $data);
    if ($unreadSettings !== []) partly('the quoting-organization gate is read without ' . implode(', ', $unreadSettings));
    $open = !empty($gate['on']) && is_int($gate['id'] ?? null) && (string)($gate['error'] ?? '') === '';
    if (!$has('ucrm_catalogue')) { line('  the uCRM catalogue: no ucrm_catalogue table — never set, so direct mode is off'); $res[] = 'direct mode: off (never set)'; }
    else {
        $recs = [];
        foreach ($bk->query('SELECT data FROM [ucrm_catalogue] ORDER BY id ASC')->fetchAll(PDO::FETCH_COLUMN) as $d) { $x = json_decode((string)$d, true); if (is_array($x)) $recs[] = $x; }
        $cat = UcrmCatalogue::fromRecords($recs, true);
        $src = preg_replace('/[^a-z-]/', '?', (string)($gate['source'] ?? ''));
        line('  the uCRM catalogue: ' . count($recs) . ' record(s) · direct mode recorded: ' . ($cat->direct() ? 'on' : 'off') . ' · the quoting-organization gate: ' . ($open ? 'open' : 'closed') . ' (' . $src . ')'
            . ' · so the KYC form lists ' . ($open && $cat->direct() ? 'uCRM\'s own items (direct mode in effect)' : 'the hardware list'));
        $hid = $cat->hiddenIds();
        $std = $cat->standards(); $rfN = 0; $scN = 0;
        foreach ($std as $s) foreach ((array)($s['hw'] ?? []) as $h) { $p = (int)($h['p'] ?? 0); if ($p > 0 && in_array($p, $ids['rf'], true)) $rfN++; if ($p > 0 && in_array($p, $ids['sc'], true)) $scN++; }
        line('    kept off the forms (hidden): ' . count($hid) . ' product(s) · Support Charges among them: ' . ($products === null ? 'not judged (uCRM products not read)' : ($ids['sc'] === [] ? 'no Support Charges product' : (array_intersect($ids['sc'], $hid) ? 'yes' : 'no'))));
        line('    standard quotations in force: ' . count($std) . ' · carrying the Regulatory Fee: ' . ($products === null ? 'not judged' : $rfN) . ' · carrying Support Charges: ' . ($products === null ? 'not judged' : $scN));
        $res[] = 'direct mode in effect: ' . ($open && $cat->direct() ? 'yes' : 'no');
    }
    forOwner('N-FW7: ' . implode('; ', $res));
});

line();
line(sprintf('  uCRM requests this run: %d GET, %d refused (refused must be 0)', $crm->gets, $crm->refused));
line('  the book\'s copy: ' . ($copyDir === null ? 'none was made' : 'made and read; the reader removes it with its folder as it ends, and the wrapper checks'));
head('for the owner');
foreach ($owner as $o) line('  ' . $o);
if ($owner === []) line('  nothing — every reading stopped before a result');
line();
if ($notices > 0)      line('== done: ' . $notices . ' PHP notice(s) or warning(s), placed above — send the log anyway ==');
if ($missed > 0)       line('== done: ' . $missed . ' reading(s) NOT READ — send the log anyway ==');
if ($partial > 0)      line('== done: ' . $partial . ' reading(s) PARTIAL — send the log anyway ==');
if ($inconclusive > 0) line('== done: ' . $inconclusive . ' answer(s) INCONCLUSIVE — send the log anyway ==');
if ($crm->refused > 0) line('== done: ' . $crm->refused . ' request(s) refused by this reader — send the log anyway ==');
if ($missed === 0 && $partial === 0 && $inconclusive === 0 && $notices === 0 && $crm->refused === 0) line('== done: every reading made — send the log ==');
exit($missed > 0 || $partial > 0 || $inconclusive > 0 || $notices > 0 || $crm->refused > 0 ? 3 : 0);
