<?php
/**
 * no-ai-tag-readings.php — READ ONLY. Run by scripts/no-ai-tag-readings.sh inside the plugin's container, as the
 * book's owner:
 *   php -- <plugin root> <data dir> <client id> <untagged client id|0> <test client id|0> <since minutes|0> <wait s>
 *
 * Part XT's readings (root docs/78-uganda-no-auto-reply-tag-5-18-109-design.md §XT.6.1, §XT.6.3): N-XT1, N-XT2,
 * N-XT2b, N-XT4, N-XT5 and N-XT5b. The facts this reader rests on were mapped from the installed release (771a3c1) and
 * are recorded in root wip/design-no-auto-reply-tag/map-readings.json; its review is review-readings1.json there.
 *  - uCRM is read with the installed plugin's own client (CrmApiClient: auto mode is ucrm.json's URL + /api/v2.1), by
 *    GET on client-tags and clients/<id> ALONE. A 404 and a lost connection both come back as null, told apart only by
 *    getLastError(); a fresh clone per request keeps that from describing an earlier request. [] and {} decode alike.
 *    uCRM's error body and the connection's error text are never printed.
 *  - ucrm_clients_cache and kyc_applications are TABLES of the book (SqliteStore), not .json files; the cache is one
 *    row, id 0, holding a JSON list of raw uCRM client records, partial and never pruned. The book is in WAL mode, so
 *    even a read-only connection would create its -wal and -shm. It is read as scripts/bank-recon-r0.php reads it:
 *    only while the plugin has it closed (no -wal, -shm or -journal), waiting up to <wait s>, immutable and read-only
 *    with query_only, TWICE on two connections; it counts only if the two readings agree, the file did not move and
 *    no side file appeared, and everything after is worked out from the first reading in memory. Never through
 *    SqliteStore, which writes on open.
 *  - webhook_log.json is a file in the data directory: the newest 300 entries, newest first, at least three a webhook,
 *    written with no lock, stamped in the zone the webhook itself uses (dn_tz() with no settings: kyc_config.json,
 *    then the tenant profile). A missing entry is never proof that nothing came.
 *
 * It prints counts, ids, key names, value TYPES, phone FORMS, times and status codes. Never a name, a phone number,
 * an e-mail address, a message text, a record value, an error text or uCRM's error body. An empty answer is
 * INCONCLUSIVE, never 0. Exit 0: every reading made. 3: a reading could not be made, or only in part, or is
 * INCONCLUSIVE, or the reader stopped. 2: bad arguments.
 */

if (PHP_SAPI !== 'cli') { exit(2); }
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$ids = [];
foreach ([3 => 'client', 4 => 'untagged', 5 => 'test', 6 => 'since', 7 => 'wait'] as $i => $k) {
    $v = (string)($argv[$i] ?? '');
    if (!preg_match('/^(0|[1-9][0-9]{0,7})$/', $v)) { fwrite(STDERR, "no-ai-tag-readings: argument {$k} is not a number\n"); exit(2); }
    $ids[$k] = (int)$v;
}
if ($root === '' || $data === '' || $ids['client'] < 1 || $ids['since'] > 1440 || $ids['wait'] > 600
    || !is_file($root . '/lib/CrmApiClient.php') || !is_file($root . '/lib/PluginConfig.php')) {
    fwrite(STDERR, "no-ai-tag-readings: give the plugin's root, its data directory and the tagged client's id\n");
    exit(2);
}
const TAG_ID = 19;                    // the owner's URL: …/crm/system/other/client-tags/19 (N-XT1 confirms it)
const TAG_NAME = 'No Auto Reply';
const PHONE_KEYS = ['phone', 'mobile', 'telephone'];   // top level; each contact: phone, mobile (CustomerIdentity::phonesOf)

$missed = 0;          // a reading that could not be made, or only in part
$inconclusive = 0;    // a reading made whose answer settles nothing
$notices = 0;         // PHP notices and warnings: counted and placed, never their text
function line(string $s = ''): void { echo $s, "\n"; }
function head(string $s): void { line(); line('== ' . $s . ' =='); }
function notRead(string $why): void { $GLOBALS['missed']++; line('  NOT READ — ' . $why); }
function inconclusive(string $why): void { $GLOBALS['inconclusive']++; line('  INCONCLUSIVE — ' . $why); }
// A notice's text can carry a value (an array key, a path): it is counted and placed, never printed.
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
/** The tag's name, only when it is the one looked for; any other name is withheld (a tag can be named after anyone). */
function tagName(string $s): string
{
    $s = trim($s);
    return strcasecmp($s, TAG_NAME) === 0 ? '"' . $s . '"' . ($s === TAG_NAME ? '' : ' (the same name in another case)')
        : 'ANOTHER NAME (not printed, ' . mb_strlen($s) . ' characters)';
}
/** A key name as printed: no control characters, at most 30 characters. */
function keyName($k): string { return mb_substr(preg_replace('/[\x00-\x1F\x7F]/u', ' ', (string)$k) ?? '', 0, 30); }
/** A JSON value's type, never the value: absent, null, bool, number, string (empty), empty ([] or {}), list(n), object(n). */
function jtype(array $a, string $k): string
{
    if (!array_key_exists($k, $a)) return 'absent';
    $v = $a[$k];
    if ($v === null) return 'null';
    if (is_bool($v)) return 'bool';
    if (is_int($v) || is_float($v)) return 'number';
    if (is_string($v)) return trim($v) === '' ? 'string (empty)' : 'string';
    if (is_array($v)) {
        if ($v === []) return 'empty ([] or {} — the two decode alike)';
        return array_keys($v) === range(0, count($v) - 1) ? 'list(' . count($v) . ')' : 'object(' . count($v) . ' keys)';
    }
    return 'other';
}
function isList($v): bool { return is_array($v) && ($v === [] || array_keys($v) === range(0, count($v) - 1)); }
/** The key names of a list's object elements, as a sorted union. */
function elementKeys(array $list): string
{
    $k = [];
    foreach ($list as $e) if (is_array($e)) foreach (array_keys($e) as $n) $k[keyName($n)] = true;
    ksort($k);
    return $k === [] ? '(no object element)' : implode(', ', array_keys($k));
}
/** The tag ids a record's tag list holds: [ids => [id => true], forms => counts]. Text tags are the old cache form. */
function tagIds($tags): array
{
    $out = ['ids' => [], 'forms' => []];
    if (!is_array($tags)) return $out;
    foreach ($tags as $t) {
        if (is_array($t)) {
            $id = $t['id'] ?? null;
            $f = is_int($id) ? 'object, integer id' : (is_string($id) && ctype_digit($id) ? 'object, id as text' : 'object, no usable id');
            $out['forms'][$f] = ($out['forms'][$f] ?? 0) + 1;
            if (is_int($id) || (is_string($id) && ctype_digit($id))) $out['ids'][(int)$id] = true;
        } else {
            $f = is_string($t) ? 'text (the old cache form)' : 'other';
            $out['forms'][$f] = ($out['forms'][$f] ?? 0) + 1;
        }
    }
    return $out;
}
function counts(array $c): string { return implode(' · ', array_map(fn($k, $n) => "$k $n", array_keys($c), $c)); }

require_once $root . '/lib/PluginConfig.php';
require_once $root . '/lib/CrmApiClient.php';
$config = PluginConfig::read($root, $data);
require_once $root . '/lib/timezone.php';
$cfgZone = dn_tz($config);   // what the settings read here say
$logZone = dn_tz();          // what the webhook itself stamps its log in (public.php's dn_tz_apply(): no settings passed)

/** The plugin's uCRM client, held to GET on client-tags and clients/<id>; anything else is refused and counted. */
final class GetOnlyCrm
{
    private const PATHS = '#^(client-tags|clients/[1-9][0-9]{0,7})$#';
    public int $gets = 0;
    public int $refused = 0;
    public float $seconds = 0.0;
    public string $why = '';
    private $c;
    public function __construct($c) { $this->c = $c; }
    public function isConfigured(): bool { return $this->c->isConfigured(); }
    /** 'auto', 'manual' or 'none': where the client's address came from, never the address. */
    public function source(string $root, array $config): string { return (string)$this->c->getSource($root, $config); }
    /** One GET. null with $why set when nothing usable came back; the seconds it took in $seconds. */
    public function get(string $path): ?array
    {
        $this->why = ''; $this->seconds = 0.0;
        if (!preg_match(self::PATHS, $path)) { $this->refused++; $this->why = 'refused by this reader'; return null; }
        $this->gets++;
        $c = $this->c->withTimeouts(5, 30);   // a fresh clone: its last error can only be this request's
        $t = microtime(true);
        $r = $c->get($path);
        $this->seconds = microtime(true) - $t;
        if ($r === null) {
            $e = $c->getLastError();   // never printed: 'response' is uCRM's body, 'curl_error' names the address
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
$crm = new GetOnlyCrm(CrmApiClient::fromUcrm($root, $config));
$crmOk = $crm->isConfigured();

head('no-ai-tag-readings — the run');
line(sprintf('  the tagged client %d · untagged client %s · test client %s · window %s', $ids['client'],
    $ids['untagged'] ?: '-', $ids['test'] ?: '-', $ids['since'] ? $ids['since'] . ' minutes' : '-'));
line(sprintf('  the tag looked for: id %d, named "%s" · uCRM %s (source: %s)', TAG_ID, TAG_NAME,
    $crmOk ? 'configured' : 'NOT configured', $crm->source($root, $config)));
line('  the webhook log\'s zone: ' . $logZone . ($cfgZone !== $logZone ? ' — NOTE: the settings read here say ' . $cfgZone . '; the log is read in the webhook\'s own zone' : ''));

// ── N-XT1 — the tags uCRM knows ─────────────────────────────────────────────────────────────────────────────────────
head('N-XT1 — GET client-tags: every tag\'s id; the name only of the tag looked for (the path is UNVERIFIED)');
if (!$crmOk) notRead('uCRM is not configured for the plugin');
else {
    $tags = $crm->get('client-tags');
    if ($tags === null) {
        if ($crm->why === 'HTTP 404') inconclusive('uCRM answered 404: this path does not list tags here. Read the tag\'s name on its uCRM page (…/crm/system/other/client-tags/' . TAG_ID . ')');
        else notRead('uCRM: ' . $crm->why);
    } elseif (!isList($tags)) {
        inconclusive('the answer is not a list (' . jtype(['x' => $tags], 'x') . ')');
    } elseif ($tags === []) {
        inconclusive('the answer is an empty list');
    } else {
        line(sprintf('  %d tags, in %.2f s · element keys: %s', count($tags), $crm->seconds, elementKeys($tags)));
        $found = null; $same = [];
        foreach ($tags as $t) {
            if (!is_array($t)) continue;
            $id = (int)($t['id'] ?? 0); $nm = trim((string)($t['name'] ?? ''));
            if ($id === TAG_ID) $found = $nm;
            elseif (strcasecmp($nm, TAG_NAME) === 0) $same[] = $id;
        }
        $all = array_values(array_filter(array_map(fn($t) => is_array($t) ? (int)($t['id'] ?? 0) : 0, $tags)));
        sort($all);
        line('  ids: ' . implode(', ', $all));
        line('  id ' . TAG_ID . ': ' . ($found === null ? 'NOT in the list' : 'named ' . tagName($found)));
        line('  other tags with that name (any case): ' . ($same === [] ? 'none' : implode(', ', $same)));
        line('  (the other tags\' names are not printed)');
    }
}

// ── N-XT2 and N-XT2b — one client as GET clients/<id> returns it ───────────────────────────────────────────────────
/** GET clients/<id>, checked: the record, or null with the reason printed and counted. */
function readClient(GetOnlyCrm $crm, bool $crmOk, int $id): ?array
{
    if (!$crmOk) { notRead('uCRM is not configured for the plugin'); return null; }
    $c = $crm->get('clients/' . $id);
    if ($c === null) {
        if ($crm->why === 'HTTP 404') notRead('uCRM answered 404: no client ' . $id . ' — check the number in the client\'s page address');
        else notRead('uCRM: ' . $crm->why);
        return null;
    }
    if (isList($c) || (int)($c['id'] ?? 0) !== $id) { inconclusive('the answer is not client ' . $id . '\'s record (' . jtype(['x' => $c], 'x') . ')'); return null; }
    return $c;
}
/** §XT.4.2 step 2: a field sent as an empty list, left out, or sent as something else (which step 2 reads as UNKNOWN). */
function emptyField(array $c, string $k, string $what): void
{
    if (!array_key_exists($k, $c)) line('  ' . $what . ': LEFT OUT when empty');
    elseif ($c[$k] === []) line('  ' . $what . ': SENT, empty');
    else inconclusive($what . ' SENT as ' . jtype($c, $k) . ' — §XT.4.2 step 2 would read such a client as UNKNOWN');
}

head('N-XT2 — GET clients/' . $ids['client'] . ': the tagged client\'s field names and types (never a value)');
$cl = readClient($crm, $crmOk, $ids['client']);
if ($cl !== null) {
    line(sprintf('  read in %.2f s', $crm->seconds));
    $keys = array_map('keyName', array_keys($cl)); sort($keys);
    line('  top-level keys (' . count($keys) . '): ' . implode(', ', $keys));
    foreach (['tags', 'clientTags', 'attributes'] as $k) {
        line(sprintf('  %-10s %s', $k, jtype($cl, $k)));
        if (isset($cl[$k]) && is_array($cl[$k]) && $cl[$k] !== []) line('             element keys: ' . (isList($cl[$k]) ? elementKeys($cl[$k]) : '(not a list)'));
    }
    $tg = tagIds(isList($cl['tags'] ?? null) ? $cl['tags'] : []);
    line('  tag element forms: ' . ($tg['forms'] === [] ? 'none' : implode('; ', array_map(fn($f, $n) => "$f $n", array_keys($tg['forms']), $tg['forms']))));
    if (isset($tg['ids'][TAG_ID])) {
        $nm = '';
        foreach ($cl['tags'] as $t) if (is_array($t) && (int)($t['id'] ?? 0) === TAG_ID) $nm = (string)($t['name'] ?? '');
        line('  tag id ' . TAG_ID . ': PRESENT, named ' . tagName($nm));
    } else {
        line('  tag id ' . TAG_ID . ': ABSENT from "tags" — is this the tagged client?');
        $inconclusive++;
    }
    if (isset($cl['attributes']) && is_array($cl['attributes']) && $cl['attributes'] !== []) {
        $hit = false; foreach ($cl['attributes'] as $a) if (is_array($a) && (int)($a['id'] ?? 0) === TAG_ID) $hit = true;
        line('  an "attributes" element whose id is ' . TAG_ID . ': ' . ($hit ? 'YES (a custom attribute can carry the tag\'s id)' : 'no'));
    }
    foreach (PHONE_KEYS as $k) line(sprintf('  %-10s %s', $k, jtype($cl, $k)));
    line('  contacts   ' . jtype($cl, 'contacts'));
    if (isList($cl['contacts'] ?? null) && $cl['contacts'] !== []) {
        line('             element keys: ' . elementKeys($cl['contacts']));
        foreach ($cl['contacts'] as $i => $ct) {
            if (!is_array($ct)) { line(sprintf('    contact %d: not an object (%s)', $i + 1, jtype(['x' => $ct], 'x'))); continue; }
            $ph = isList($ct['phones'] ?? null) && $ct['phones'] !== [] ? ' · phones[] keys: ' . elementKeys($ct['phones']) : '';
            line(sprintf('    contact %d: phone %s · mobile %s · phones %s%s', $i + 1, jtype($ct, 'phone'), jtype($ct, 'mobile'), jtype($ct, 'phones'), $ph));
        }
    }
    line('  isLead ' . jtype($cl, 'isLead') . ' · clientType ' . jtype($cl, 'clientType'));
}

head('N-XT2b — GET clients/<untagged client>: is an empty tag field and an empty contacts list sent, or left out?');
if ($ids['untagged'] === 0) line('  not asked (--untagged-client <id> names a client with no tag and no contact)');
else {
    $u = readClient($crm, $crmOk, $ids['untagged']);
    if ($u !== null) {
        line(sprintf('  read in %.2f s', $crm->seconds));
        foreach (['tags', 'clientTags', 'attributes'] as $k) line(sprintf('  %-10s %s', $k, jtype($u, $k)));
        if (is_array($u['tags'] ?? null) && $u['tags'] !== []) inconclusive('this client carries a tag, so it cannot show how an EMPTY tag field is sent: name another');
        else emptyField($u, 'tags', 'the tag field');
        line('  contacts   ' . jtype($u, 'contacts'));
        if (is_array($u['contacts'] ?? null) && $u['contacts'] !== []) inconclusive('this client has contacts, so it cannot show how an EMPTY contacts list is sent');
        else emptyField($u, 'contacts', 'contacts');
        foreach (PHONE_KEYS as $k) line(sprintf('  %-10s %s', $k, jtype($u, $k)));
    }
}

// ── the phone forms ─────────────────────────────────────────────────────────────────────────────────────────────────
$tenant = null; $dial = ''; $tenantNote = '';
try {
    require_once $root . '/lib/TenantProfile.php';
    require_once $root . '/lib/PhoneNumber.php';
    require_once $root . '/lib/NoAiList.php';
    $tenant = TenantProfile::current($config, $data);
    $dial = $tenant->dialCode();
    $tenantNote = sprintf('profile %s, dial code %s (%s), %d digits after it', keyName($tenant->id()), $dial !== '' ? $dial : 'NONE',
        trim((string)($config['portal_dial_code'] ?? '')) !== '' ? 'portal_dial_code' : (trim((string)($config['contact_country_code'] ?? '')) !== '' ? 'contact_country_code' : 'the profile'),
        $tenant->nsnLength());
} catch (Throwable $e) {   // counted once, and no verdict or shared number is printed without it (review 3, R-1)
    $tenant = null; $missed++;
    $tenantNote = 'NOT READ — the install\'s country could not be read (' . get_class($e) . '), so the converter cannot run: no verdict and no shared number below';
}

/**
 * One raw phone value's form (never the value): [form, converter verdict, early zeros]. The forms are §XT.6.1's:
 * + or 00 with this install's code; + or 00 with another; 11 or more digits with neither; national; not text.
 * Early zeros: for the 2nd and 3rd forms, EVERY 0 among the 2nd, 3rd and 4th digits, each beside the 1 to 3 digits
 * before it (a code such as 250 or 20 has a 0 of its own, so the prefix is what tells it from a trunk 0); for the 1st,
 * a 0 right after this install's code.
 */
function phoneForm($raw, ?TenantProfile $tenant, string $dial): array
{
    if (!is_string($raw) && !is_int($raw)) return ['not text', '-', []];
    $s = trim((string)$raw);
    if ($s === '') return ['empty', '-', []];
    $digits = preg_replace('/\D/', '', $s) ?? '';
    if ($s[0] === '+' || strncmp($digits, '00', 2) === 0) {
        $intl = $s[0] === '+' ? $digits : substr($digits, 2);
        $own = $dial !== '' && strncmp($intl, $dial, strlen($dial)) === 0;
        $form = $own ? '+ or 00, this install\'s code' : '+ or 00, another code';
    } elseif (strlen($digits) >= 11) {
        $intl = $digits; $own = false; $form = '11 or more digits, no + or 00';
    } else {
        $intl = ''; $own = false; $form = 'national';
    }
    $verdict = '-';
    if ($tenant !== null) { $v = NoAiList::convert($s, $tenant); $verdict = $v['phone'] !== null ? 'accepted' : 'refused'; }
    $zeros = [];
    if ($form !== 'national') {
        if ($own) { if (($intl[strlen($dial)] ?? '') === '0') $zeros[] = 'this install\'s code, then 0'; }
        else for ($p = 1; $p <= 3; $p++) if (($intl[$p] ?? '') === '0') $zeros[] = substr($intl, 0, $p) . ', then 0 as digit ' . ($p + 1);
    }
    return [$form, $verdict, $zeros];
}

// ── the book: read twice, only while the plugin has it closed, immutable and read-only ─────────────────────────────
// As scripts/bank-recon-r0.php reads it: the counts count only if both readings agree, the file did not move and no
// side file appeared. Everything after is worked out from the first reading, in memory.
$book = $data . '/plugin.sqlite3';
function sides(string $db): bool { clearstatcache(); return is_file($db . '-wal') || is_file($db . '-shm') || is_file($db . '-journal'); }
function fileId(string $f): string { clearstatcache(); $s = @stat($f); return $s ? "{$s['ino']}|{$s['size']}|{$s['mtime']}|{$s['ctime']}" : '-'; }
/** One reading, on its own immutable read-only connection: the rows the readings need, and a digest over them. Throws on any error. */
function readBookOnce(string $book, bool $withKyc): array
{
    $pdo = new PDO('sqlite:file:' . $book . '?immutable=1', null, null, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::SQLITE_ATTR_OPEN_FLAGS => PDO::SQLITE_OPEN_READONLY]);
    $pdo->exec('PRAGMA query_only = ON');
    $pdo->exec('PRAGMA temp_store = MEMORY');
    $pdo->exec('BEGIN');
    $h = hash_init('sha256');
    $has = function (string $t) use ($pdo, $h): bool {
        $st = $pdo->prepare("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?");
        $st->execute([$t]);
        $r = $st->fetchColumn() !== false;
        hash_update($h, '|' . $t . ($r ? ':1' : ':0'));
        return $r;
    };
    $out = ['cache' => null, 'odd' => 0, 'meta' => null, 'kyc' => null];   // null: no such table; false: no row 0
    if ($has('ucrm_clients_cache')) {
        $out['odd'] = (int)$pdo->query('SELECT COUNT(*) FROM [ucrm_clients_cache] WHERE id <> 0')->fetchColumn();
        $out['cache'] = $pdo->query('SELECT data FROM [ucrm_clients_cache] WHERE id = 0 LIMIT 1')->fetchColumn();
        hash_update($h, '|' . $out['odd'] . '|' . ($out['cache'] === false ? "\0none" : (string)$out['cache']));
    }
    if ($has('client_delta_sync_meta')) {
        $out['meta'] = $pdo->query('SELECT data FROM [client_delta_sync_meta] WHERE id = 0 LIMIT 1')->fetchColumn();
        hash_update($h, '|' . ($out['meta'] === false ? "\0none" : (string)$out['meta']));
    }
    if ($withKyc && $has('kyc_applications')) {
        $out['kyc'] = [];
        foreach ($pdo->query('SELECT id, data FROM [kyc_applications] ORDER BY id ASC') as $row) {
            $out['kyc'][] = [(int)$row['id'], (string)$row['data']];
            hash_update($h, '|' . $row['id'] . ':' . $row['data']);
        }
    }
    $pdo->exec('ROLLBACK');
    unset($has);   // the closure holds the connection too: both go, so it closes here
    $pdo = null;
    $out['digest'] = hash_final($h);
    return $out;
}
$bookRead = null; $bookNote = ''; $bookOpen = '';
if (!is_file($book)) $bookNote = 'no book at the data directory';
elseif (strpbrk($book, '?#%') !== false) $bookNote = 'the book\'s path holds ? # or %, which an SQLite URI cannot carry';
else {
    $t0 = microtime(true);
    while (sides($book) && microtime(true) - $t0 < $ids['wait']) usleep(250000);
    $waited = microtime(true) - $t0;
    if (sides($book)) $bookNote = 'the plugin kept the book open for ' . $ids['wait'] . ' s (its -wal or -shm stayed beside it); run again in a few minutes';
    else {
        try {
            $before = fileId($book);
            $r1 = readBookOnce($book, $ids['test'] > 0);
            $r2 = readBookOnce($book, $ids['test'] > 0);
            $moved = sides($book) ? 'a -wal or -shm appeared' : (fileId($book) !== $before ? 'the file moved' : ($r1['digest'] !== $r2['digest'] ? 'the two readings differ' : ''));
            unset($r2);
            if ($moved !== '') $bookNote = 'the plugin opened or rewrote the book during the reading (' . $moved . '); run again in a few minutes. This reader made no file';
            else {
                $bookRead = $r1;
                $bookOpen = sprintf('  the book: read twice, immutable and read-only, while the plugin had it closed; the two readings agree%s', $waited >= 0.5 ? sprintf(' (after waiting %.0f s)', $waited) : '');
            }
            unset($r1);
        } catch (Throwable $e) { $bookRead = null; $bookNote = 'the book could not be read (' . get_class($e) . ' at line ' . $e->getLine() . ', its text not printed); run again in a few minutes'; }
    }
}
function section(callable $f): void
{
    try { $f(); }
    catch (Throwable $e) { notRead(get_class($e) . ' at line ' . $e->getLine() . ' (its text is not printed)'); }
}

head('N-XT4 — phone forms over the plugin\'s client cache (the book\'s ucrm_clients_cache: local and PARTIAL)');
section(function () use ($bookRead, $bookNote, $bookOpen, $tenant, $dial, $tenantNote) {
    line('  the converter: ' . $tenantNote);   // first, so that a converter NOT READ is placed even when the book is not read
    if ($bookRead === null) { notRead($bookNote); return; }
    line($bookOpen);
    if ($bookRead['cache'] === null) { inconclusive('the book has no ucrm_clients_cache table'); return; }
    $odd = $bookRead['odd'];
    $raw = $bookRead['cache'];
    if ($odd > 0) line('  NOTE: ' . $odd . ' row(s) other than row 0 (a first-boot import not yet saved): not counted');
    if ($raw === false) { inconclusive('no cache row 0: the cache has not been saved since the first boot'); return; }
    $recs = json_decode((string)$raw, true);
    if (!isList($recs)) { inconclusive('the cache is not a list (' . jtype(['x' => $recs], 'x') . ')'); return; }
    if ($recs === []) { inconclusive('the cache is an empty list'); return; }
    if ($bookRead['meta'] !== null) {
        $m = json_decode((string)$bookRead['meta'], true);
        $ts = is_array($m) ? (int)($m['last_run_ts'] ?? 0) : 0;
        line('  the last delta sync (client_delta_sync_meta): ' . ($ts > 0 ? sprintf('%.1f hours ago', (time() - $ts) / 3600) : 'no time recorded'));
    }
    $groups = ['all records' => fn($r) => true, 'records whose "tags" hold id ' . TAG_ID => fn($r) => array_key_exists(TAG_ID, tagIds($r['tags'] ?? null)['ids'])];
    foreach ($groups as $label => $in) {
        $n = 0; $notObj = 0; $fill = []; $forms = []; $zeros = []; $num = []; $rec = [];
        $noContacts = 0; $emptyContacts = 0; $contacts = 0; $noPhone = 0; $phonesList = 0;
        $tagF = ['absent' => 0, 'empty' => 0, 'filled' => 0, 'not a list' => 0]; $tagForms = []; $other = ['clientTags' => 0, 'attributes' => 0];
        $with19 = [];
        foreach ($recs as $r) {
            if (!is_array($r)) { $notObj++; continue; }
            if (!$in($r)) continue;
            $n++; $cid = (int)($r['id'] ?? 0);
            foreach ($other as $k => $_) if (array_key_exists($k, $r)) $other[$k]++;
            if (!array_key_exists('tags', $r)) $tagF['absent']++;
            elseif (!is_array($r['tags'])) $tagF['not a list']++;
            elseif ($r['tags'] === []) $tagF['empty']++;
            else { $tagF['filled']++; $t = tagIds($r['tags']); foreach ($t['forms'] as $f => $c) $tagForms[$f] = ($tagForms[$f] ?? 0) + $c; if (isset($t['ids'][TAG_ID]) && $cid > 0) $with19[$cid] = true; }
            $vals = []; $extra = [];   // phonesOf: top level phone, mobile, telephone; then each contact's phone and mobile
            foreach (PHONE_KEYS as $k) if (isset($r[$k]) && (is_string($r[$k]) || is_int($r[$k])) && trim((string)$r[$k]) !== '') { $fill['top-level ' . $k] = ($fill['top-level ' . $k] ?? 0) + 1; $vals[] = $r[$k]; }
            if (!array_key_exists('contacts', $r)) $noContacts++;
            elseif (!is_array($r['contacts']) || $r['contacts'] === []) $emptyContacts++;
            else foreach ($r['contacts'] as $ct) {
                if (!is_array($ct)) continue;
                $contacts++;
                if (!isset($ct['phone']) || !is_scalar($ct['phone']) || trim((string)$ct['phone']) === '') $noPhone++;
                foreach (['phone', 'mobile'] as $k) if (isset($ct[$k]) && (is_string($ct[$k]) || is_int($ct[$k])) && trim((string)$ct[$k]) !== '') { $fill['contact ' . $k] = ($fill['contact ' . $k] ?? 0) + 1; $vals[] = $ct[$k]; }
                if (isList($ct['phones'] ?? null) && $ct['phones'] !== []) {
                    $phonesList++;
                    foreach ($ct['phones'] as $p) if (is_array($p) && isset($p['number']) && is_string($p['number']) && trim($p['number']) !== '') $extra[] = trim($p['number']);
                }
            }
            $seen = [];
            foreach ($vals as $v) {
                $t = trim((string)$v); if (isset($seen[$t])) continue; $seen[$t] = true;   // array_unique, as phonesOf
                [$f, $ver, $zs] = phoneForm($v, $tenant, $dial);
                $forms[$f][$ver] = ($forms[$f][$ver] ?? 0) + 1;
                foreach ($zs as $z) $zeros[$f][$z] = ($zeros[$f][$z] ?? 0) + 1;
                if ($ver === 'accepted' && $cid > 0) { $c = NoAiList::convert($t, $tenant)['phone']; $num[$c][$cid] = true; }
            }
            foreach ($extra as $p) if (!isset($seen[$p])) { [$f, $ver] = phoneForm($p, $tenant, $dial); $rec[$f . ' · ' . $ver] = ($rec[$f . ' · ' . $ver] ?? 0) + 1; }
        }
        line(); line('  -- ' . $label . ': ' . $n . ($notObj > 0 && $label === 'all records' ? ' (and ' . $notObj . ' elements that are not records)' : ''));
        if ($n === 0) { inconclusive('no record in this group'); continue; }
        line('  the tag field "tags": absent ' . $tagF['absent'] . ' · empty ' . $tagF['empty'] . ' · filled ' . $tagF['filled'] . ' · not a list ' . $tagF['not a list']
            . ' | records with "clientTags" ' . $other['clientTags'] . ' · with "attributes" ' . $other['attributes']);
        if ($tagForms !== []) line('  tag elements: ' . implode('; ', array_map(fn($f, $c) => "$f $c", array_keys($tagForms), $tagForms)));
        line('  contacts: records without the key ' . $noContacts . ' · with it empty or not a list ' . $emptyContacts . ' · contacts ' . $contacts
            . ' · contacts without a phone ' . $noPhone . ' · contacts with a phones[] list ' . $phonesList);
        ksort($fill);
        line('  values filled, per key: ' . ($fill === [] ? 'none' : counts($fill)));
        line('  forms of the distinct values under those keys (per record) | the converter (NoAiList::convert)' . ($tenant === null ? ' — NOT READ, shown as -' : '') . ':');
        if ($forms === []) line('    none');
        foreach ($forms as $f => $vs) { ksort($vs); line('    ' . $f . ' | ' . counts($vs)); }
        foreach ($zeros as $f => $zs) { ksort($zs); line('    early zeros, ' . $f . ': ' . implode(' · ', array_map(fn($k, $c) => "$k: $c", array_keys($zs), $zs))); }
        if ($zeros !== []) line('    (one number can count on more than one early-zero line)');
        if ($rec !== []) { ksort($rec); line('  phones[] numbers the five keys do not hold: ' . counts($rec)); }
        $shared = 0; $sharedClients = [];
        foreach ($num as $c => $cl) if (count($cl) >= 2) { $shared++; foreach ($cl as $id => $_) $sharedClients[$id] = true; }
        line('  converted numbers held by two or more records: ' . ($tenant === null ? 'NOT READ (the converter could not run)' : $shared . ' (records involved ' . count($sharedClients) . ')'));
        if ($label === 'all records') {
            ksort($with19);
            line('  client ids whose cached record holds tag id ' . TAG_ID . ' (the cache is partial): ' . ($with19 === [] ? 'none' : implode(', ', array_keys($with19))));
        }
    }
});

// ── N-XT5 — did a client.edit notice come? ─────────────────────────────────────────────────────────────────────────
head('N-XT5 — client.edit entries in the plugin\'s webhook log (webhook_log.json), for the clients named');
(function () use ($data, $ids, $logZone) {
    $p = $data . '/webhook_log.json';
    if (!is_file($p)) { inconclusive('no webhook log file'); return; }
    if (!is_readable($p)) { notRead('the webhook log is not readable'); return; }
    $L = json_decode((string)@file_get_contents($p), true);
    if (!isList($L)) { notRead('the webhook log is not a JSON list'); return; }
    if ($L === []) { inconclusive('the webhook log is empty'); return; }
    $now = new DateTime('now', new DateTimeZone($logZone));
    $since = $ids['since'] > 0 ? (clone $now)->modify('-' . $ids['since'] . ' minutes')->format('Y-m-d H:i:s') : null;
    $old = null; $new = null; $byId = []; $all = 0; $allWin = 0;
    foreach ($L as $e) {
        if (!is_array($e)) continue;
        $at = (string)($e['received_at'] ?? '');
        if (!preg_match('/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/', $at)) continue;
        $old = $old === null || $at < $old ? $at : $old; $new = $new === null || $at > $new ? $at : $new;
        $byId[(int)($e['id'] ?? 0)] = $e;
    }
    line(sprintf('  %d entries (the log keeps the newest 300, about three a webhook), from %s to %s, in %s; now %s',
        count($L), $old ?? '-', $new ?? '-', $logZone, $now->format('Y-m-d H:i:s')));
    if ($since !== null) line('  the window: since ' . $since . ($old !== null && $old > $since ? ' — the log does not reach back that far: the window is PARTIAL' : ''));
    $targets = array_filter(['the tagged client' => $ids['client'], 'the test client' => $ids['test']]);
    $hits = [];
    $isDispatch = fn(array $e) => preg_match('/^Received UCRM webhook: /', (string)($e['message'] ?? '')) === 1;
    foreach ($byId as $id => $e) {
        $ev = (string)($e['event'] ?? ''); $msg = (string)($e['message'] ?? '');
        if (!in_array($ev, ['client.edit', 'CLIENT_EDIT'], true) || !preg_match('/^Received UCRM webhook: (client\.edit|CLIENT_EDIT)$/', $msg)) continue;
        $all++; if ($since !== null && (string)$e['received_at'] >= $since) $allWin++;
        $eid = (int)($e['data']['entity_id'] ?? 0);
        foreach ($targets as $who => $cid) if ($eid === $cid) $hits[$who][] = $id;
    }
    line('  client.edit notices in the log, any client: ' . $all . ($since !== null ? ' (in the window ' . $allWin . ')' : ''));
    foreach ($targets as $who => $cid) {
        $hs = $hits[$who] ?? [];
        sort($hs);
        // with --since, the window's own count beside the total: XT-S1 asks whether a notice came IN the window (review 3, XT3-5)
        $win = $since === null ? null : count(array_filter($hs, fn($id) => (string)$byId[$id]['received_at'] >= $since));
        line('  ' . $who . ' (' . $cid . '): ' . count($hs) . ' client.edit notice(s)' . ($win === null ? '' : ' (in the window ' . $win . ')'));
        foreach ($hs as $id) {
            $at = (string)$byId[$id]['received_at'];
            $form = 'form not logged';   // the entries a webhook writes before its dispatch line
            for ($k = $id - 1; $k >= $id - 3; $k--) {
                $ev = (string)($byId[$k]['event'] ?? '');
                if ($ev === 'normalize') { $form = 'sent as "edit" on entity "client"'; break; }
                if ($ev === 'passthrough') { $form = 'sent as "client.edit"'; break; }
            }
            // the handler's next lines, up to the next webhook's first line, matched by fixed text and never printed
            $then = []; $conv = false;
            for ($k = $id + 1; $k <= $id + 10 && isset($byId[$k]); $k++) {
                $x = $byId[$k]; $m = (string)($x['message'] ?? ''); $ev = (string)($x['event'] ?? '');
                if (in_array($ev, ['passthrough', 'normalize', '_debug'], true) || $isDispatch($x)) break;
                if ($ev === 'entity_unverified' && strpos($m, 'client #' . $cid . ' could not be read from uCRM') === 0) { $then[] = 'uCRM could not be re-read: skipped'; break; }
                if ($m === 'ucrm_clients_cache refreshed for CRM #' . $cid) $then[] = 'the cache was refreshed';
                if (strpos($m, 'cache refresh failed: ') === 0) $then[] = in_array('the cache was refreshed', $then, true) ? 'the customer index refresh FAILED (the cache was saved)' : 'the cache refresh FAILED';
                if (strpos($m, '🔄 LEAD CONVERTED: CRM #' . $cid . ' ') === 0) { $then[] = 'LEAD CONVERTED'; $conv = true; }
                if ($conv && preg_match('/ notified of lead conversion for CRM #' . $cid . '$/', $m)) $then[] = 'the agent was messaged';
                if ($conv && substr($m, -strlen(' notified of activation')) === ' notified of activation') $then[] = 'the customer was messaged';
                if (strpos($m, 'No local application for CRM #' . $cid . ' ') === 0) { $then[] = 'no KYC application'; break; }
                if (strpos($m, 'CRM #' . $cid . ' synced to plugin: ') === 0) { $then[] = 'a KYC APPLICATION WAS REWRITTEN'; break; }
            }
            line(sprintf('    %s%s · %s · %s', $at, $since !== null && $at >= $since ? ' (in the window)' : '', $form, $then === [] ? 'no outcome line found' : implode('; ', $then)));
        }
        if ($hs === []) {
            inconclusive('none for ' . $who . '. If the tag was added before ' . ($old ?? '-') . ', this log cannot tell; if after, it suggests no notice came — but the log can lose an entry (no lock), so read uCRM\'s System → Webhooks → Request log for that minute too');
        } elseif ($win === 0) {
            inconclusive('none for ' . $who . ' in the window (' . count($hs) . ' older). If the change was made in the window, it suggests no notice came — but the log can lose an entry (no lock), so read uCRM\'s System → Webhooks → Request log for that minute too');
        }
    }
})();

// ── N-XT5b — the test client: would a tag change on it send anything? ───────────────────────────────────────────────
head('N-XT5b — the test client of §XT.6.2: a KYC application, and its phones\' forms');
if ($ids['test'] === 0) line('  not asked (--test-client <id>)');
else {
    $tc = $ids['test'];
    $app = null;   // the first application for this client by id, compared as text, as the webhook finds it
    if ($bookRead === null) notRead($bookNote);
    elseif ($bookRead['kyc'] === null) line('  the book has no kyc_applications table: no application');
    else {
        $n = 0;
        foreach ($bookRead['kyc'] as [$aid, $json]) {
            $n++;
            $a = json_decode($json, true);
            if (!is_array($a) || !array_key_exists('crm_client_id', $a) || $a['crm_client_id'] === null || is_array($a['crm_client_id'])) continue;
            if ((string)$a['crm_client_id'] === (string)$tc) { $app = ['id' => $aid, 'type' => jtype($a, 'crm_client_id'), 'lead' => !empty($a['is_lead']), 'n' => $n]; break; }
        }
        if ($app === null) line('  applications read: ' . $n . ' · a KYC application for client ' . $tc . ': NONE — a client.edit stops after refreshing the cache');
    }
    if ($app !== null) {
        line('  applications read: ' . $app['n'] . ' (in id order, up to the first for this client)');
        line(sprintf('  a KYC application for client %d: YES, application %d · crm_client_id stored as %s · is_lead %s', $tc, $app['id'], $app['type'], $app['lead'] ? 'yes' : 'no'));
        line('  a client.edit on this client REWRITES the application (and appends to its history): not a test client');
    }
    $t = readClient($crm, $crmOk, $tc);
    if ($t !== null) {
        $isLead = (bool)($t['isLead'] ?? true);   // the webhook's own rule: $client['isLead'] ?? true
        line('  uCRM: isLead ' . jtype($t, 'isLead') . (isset($t['isLead']) ? ' = ' . ($isLead ? 'true' : 'false') : ' (null or absent: counts as a lead)')
            . ' · clientType ' . (is_int($t['clientType'] ?? null) ? $t['clientType'] : jtype($t, 'clientType')));
        if ($app !== null) {
            line('  the application\'s is_lead and uCRM\'s isLead ' . ($app['lead'] === $isLead ? 'agree' : 'DISAGREE'));
            if ($app['lead'] && !$isLead) line('  WARNING: a client.edit now would send "Lead Converted!" to the agent and "Welcome to DishNet!" to the customer');
        }
        $vals = [];
        foreach (PHONE_KEYS as $k) if (isset($t[$k]) && (is_string($t[$k]) || is_int($t[$k])) && trim((string)$t[$k]) !== '') $vals[] = $t[$k];
        $nc = 0;
        if (isList($t['contacts'] ?? null)) foreach ($t['contacts'] as $ct) if (is_array($ct)) { $nc++; foreach (['phone', 'mobile'] as $k) if (isset($ct[$k]) && (is_string($ct[$k]) || is_int($ct[$k])) && trim((string)$ct[$k]) !== '') $vals[] = $ct[$k]; }
        $fs = [];
        foreach (array_unique(array_map(fn($v) => trim((string)$v), $vals)) as $v) { [$f, $ver] = phoneForm($v, $tenant, $dial); $fs[$f . ' · ' . $ver] = ($fs[$f . ' · ' . $ver] ?? 0) + 1; }
        ksort($fs);
        line('  contacts ' . $nc . ' · phone forms: ' . ($fs === [] ? 'none' : counts($fs)) . ($tenant === null && $fs !== [] ? ' (the converter could not run: shown as -)' : ''));
        line('  (whether those numbers are staff\'s own is for the owner to check: this reader cannot know)');
    }
}

head('N-XT6 and N-XT7 — not read here');
line('  N-XT6: the webhook endpoint\'s event types are read on uCRM\'s System → Webhooks page ("Any event")');
line('  N-XT7: how often master runs is section N-HL12 of scripts/part-e-readings.sh');

line();
line(sprintf('  uCRM requests this run: %d GET, %d refused (refused must be 0)', $crm->gets, $crm->refused));
if ($notices > 0)      line('== done: ' . $notices . ' PHP notice(s) or warning(s), placed above — send the log anyway ==');
if ($missed > 0)       line('== done: ' . $missed . ' reading(s) NOT READ — send the log anyway ==');
if ($inconclusive > 0) line('== done: ' . $inconclusive . ' answer(s) INCONCLUSIVE — send the log anyway ==');
if ($missed === 0 && $inconclusive === 0 && $notices === 0) line('== done: every reading made ==');
exit($missed > 0 || $inconclusive > 0 || $notices > 0 || $crm->refused > 0 ? 3 : 0);
