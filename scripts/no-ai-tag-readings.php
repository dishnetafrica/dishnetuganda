<?php
/**
 * no-ai-tag-readings.php — READ ONLY. Run by scripts/no-ai-tag-readings.sh inside the plugin's container, as the
 * book's owner: php -- <plugin root> <data dir> <client id> <untagged client id|0> <test client id|0> <since minutes|0>
 *
 * Part XT's readings (root docs/78-uganda-no-auto-reply-tag-5-18-109-design.md §XT.6.1): N-XT1, N-XT2, N-XT2b, N-XT4,
 * N-XT5 and N-XT5b. The facts this reader rests on were mapped from the installed release (771a3c1) and are recorded
 * in root wip/design-no-auto-reply-tag/map-readings.json:
 *  - uCRM is read with the installed plugin's own client (CrmApiClient: auto mode is ucrm.json's URL + /api/v2.1), by
 *    GET on client-tags and clients/<id> ALONE; a 404 and a lost connection both come back as null, told apart only by
 *    getLastError(), which a fresh clone per request keeps from describing an earlier one; [] and {} decode alike;
 *  - ucrm_clients_cache and kyc_applications are TABLES of the book (SqliteStore), not .json files; the cache is one
 *    row, id 0, holding a JSON list of raw uCRM client records, partial and never pruned. The book is opened with raw
 *    PDO, read-only and query_only — never SqliteStore, which writes on open;
 *  - webhook_log.json is a file in the data directory: the newest 300 entries, newest first, at least three a webhook,
 *    written with no lock, times in the install's zone (dn_tz). A missing entry is never proof that nothing came.
 *
 * It prints counts, ids, key names, value TYPES, phone FORMS, times and status codes. Never a name, a phone number,
 * an e-mail address, a message text, a record value or uCRM's error body. An empty answer is INCONCLUSIVE, never 0.
 * Exit 0: every reading made. 3: a reading could not be made, or only in part, or is INCONCLUSIVE. 2: bad arguments.
 */
if (PHP_SAPI !== 'cli') { exit(2); }
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$ids = [];
foreach ([3 => 'client', 4 => 'untagged', 5 => 'test', 6 => 'since'] as $i => $k) {
    $v = (string)($argv[$i] ?? '');
    if (!preg_match('/^(0|[1-9][0-9]{0,7})$/', $v)) { fwrite(STDERR, "no-ai-tag-readings: argument {$k} is not a number\n"); exit(2); }
    $ids[$k] = (int)$v;
}
if ($root === '' || $data === '' || $ids['client'] < 1 || $ids['since'] > 1440
    || !is_file($root . '/lib/CrmApiClient.php') || !is_file($root . '/lib/PluginConfig.php')) {
    fwrite(STDERR, "no-ai-tag-readings: give the plugin's root, its data directory and the tagged client's id\n");
    exit(2);
}
const TAG_ID = 19;                    // the owner's URL: …/crm/system/other/client-tags/19 (N-XT1 confirms it)
const TAG_NAME = 'No Auto Reply';
const PHONE_KEYS = ['phone', 'mobile', 'telephone'];   // top level; each contact: phone, mobile (CustomerIdentity::phonesOf)

$missed = 0;          // a reading that could not be made, or only in part
$inconclusive = 0;    // a reading made whose answer settles nothing
function line(string $s = ''): void { echo $s, "\n"; }
function head(string $s): void { line(); line('== ' . $s . ' =='); }
function notRead(string $why): void { $GLOBALS['missed']++; line('  NOT READ — ' . $why); }
function inconclusive(string $why): void { $GLOBALS['inconclusive']++; line('  INCONCLUSIVE — ' . $why); }
/** Text that may be printed: no control characters, at most $n characters. Only ever used on a key name or a tag name. */
function safe(string $s, int $n = 40): string { return mb_substr(preg_replace('/[\x00-\x1F\x7F]/u', ' ', $s) ?? '', 0, $n); }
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
    foreach ($list as $e) if (is_array($e)) foreach (array_keys($e) as $n) $k[safe((string)$n, 30)] = true;
    ksort($k);
    return $k === [] ? '(no object element)' : implode(', ', array_keys($k));
}
/** The tag ids a record's tag list holds: [ids => [id => name-matches], forms => counts]. String tags are the old cache form. */
function tagIds($tags): array
{
    $out = ['ids' => [], 'forms' => []];
    if (!is_array($tags)) return $out;
    foreach ($tags as $t) {
        if (is_array($t)) {
            $id = $t['id'] ?? null;
            $f = is_int($id) ? 'object, integer id' : (is_string($id) && ctype_digit($id) ? 'object, id as text' : 'object, no usable id');
            $out['forms'][$f] = ($out['forms'][$f] ?? 0) + 1;
            if (is_int($id) || (is_string($id) && ctype_digit($id))) $out['ids'][(int)$id] = strcasecmp(trim((string)($t['name'] ?? '')), TAG_NAME) === 0;
        } else {
            $f = is_string($t) ? 'text (the old cache form)' : 'other';
            $out['forms'][$f] = ($out['forms'][$f] ?? 0) + 1;
        }
    }
    return $out;
}

require_once $root . '/lib/PluginConfig.php';
require_once $root . '/lib/CrmApiClient.php';
$config = PluginConfig::read($root, $data);
require_once $root . '/lib/timezone.php';
$zone = dn_tz($config);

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
    public function source(): string { return method_exists($this->c, 'getSource') ? (string)$this->c->getSource() : 'not told'; }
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
            $e = $c->getLastError();   // never printed whole: 'response' carries uCRM's body
            $this->why = isset($e['http_code']) ? 'HTTP ' . (int)$e['http_code'] : (isset($e['curl_error']) ? 'no connection' : 'no answer');
            return null;
        }
        if (array_key_exists('raw', $r) && count($r) === 1 && !is_array($r['raw'])) {
            $this->why = trim((string)$r['raw']) === '' ? 'an empty body' : 'an answer that is not JSON';
            return null;
        }
        return $r;
    }
    public function __call($m, $a) { $this->refused++; throw new LogicException('this reader only reads: ' . $m . ' refused'); }
}
$crm = new GetOnlyCrm(CrmApiClient::fromUcrm($root, $config));
$crmOk = $crm->isConfigured();

head('no-ai-tag-readings — the run');
line(sprintf('  the tagged client %d · untagged client %s · test client %s · window %s', $ids['client'],
    $ids['untagged'] ?: '-', $ids['test'] ?: '-', $ids['since'] ? $ids['since'] . ' minutes' : '-'));
line(sprintf('  the tag looked for: id %d, named "%s" · uCRM %s (source: %s) · the install\'s zone %s', TAG_ID, TAG_NAME,
    $crmOk ? 'configured' : 'NOT configured', $crm->source(), $zone));

// ── N-XT1 — the tags uCRM knows ─────────────────────────────────────────────────────────────────────────────────────
head('N-XT1 — GET client-tags: every tag\'s id; the name only of the tag looked for (the path is UNVERIFIED)');
if (!$crmOk) notRead('uCRM is not configured for the plugin');
else {
    $tags = $crm->get('client-tags');
    if ($tags === null) {
        if ($crm->why === 'HTTP 404') inconclusive('uCRM answered 404: this path does not list tags here. Read the tag\'s name on its uCRM page (…/crm/system/other/client-tags/' . TAG_ID . ')');
        else notRead('uCRM: ' . $crm->why);
    } elseif (!isList($tags)) {
        inconclusive('the answer is not a list: ' . jtype(['x' => $tags], 'x') . ', keys ' . safe(implode(', ', array_keys($tags)), 120));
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
        if ($found === null) line('  id ' . TAG_ID . ': NOT in the list');
        else line(sprintf('  id %d: named "%s" — %s', TAG_ID, safe($found), $found === TAG_NAME ? 'exactly as expected' : (strcasecmp($found, TAG_NAME) === 0 ? 'the same name in another case' : 'ANOTHER NAME')));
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

head('N-XT2 — GET clients/' . $ids['client'] . ': the tagged client\'s field names and types (never a value)');
$cl = readClient($crm, $crmOk, $ids['client']);
if ($cl !== null) {
    line(sprintf('  read in %.2f s', $crm->seconds));
    $keys = array_map(fn($k) => safe((string)$k, 30), array_keys($cl)); sort($keys);
    line('  top-level keys (' . count($keys) . '): ' . implode(', ', $keys));
    foreach (['tags', 'clientTags', 'attributes'] as $k) {
        line(sprintf('  %-10s %s', $k, jtype($cl, $k)));
        if (isset($cl[$k]) && is_array($cl[$k]) && $cl[$k] !== []) line('             element keys: ' . (isList($cl[$k]) ? elementKeys($cl[$k]) : '(not a list)'));
    }
    $tg = tagIds(isList($cl['tags'] ?? null) ? $cl['tags'] : []);
    line('  tag element forms: ' . ($tg['forms'] === [] ? 'none' : implode('; ', array_map(fn($f, $n) => "$f $n", array_keys($tg['forms']), $tg['forms']))));
    if (isset($tg['ids'][TAG_ID])) {
        $nm = '';
        foreach ($cl['tags'] as $t) if (is_array($t) && (int)($t['id'] ?? 0) === TAG_ID) $nm = trim((string)($t['name'] ?? ''));
        line(sprintf('  tag id %d: PRESENT, named "%s"%s', TAG_ID, safe($nm), $tg['ids'][TAG_ID] ? '' : ' — NOT "' . TAG_NAME . '"'));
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
        $tagged = false;
        foreach (['tags', 'clientTags', 'attributes'] as $k) {
            line(sprintf('  %-10s %s', $k, jtype($u, $k)));
            if ($k === 'tags' && is_array($u[$k] ?? null) && $u[$k] !== []) $tagged = true;
        }
        if ($tagged) inconclusive('this client carries a tag, so it cannot show how an EMPTY tag field is sent: name another');
        else line('  the tag field: ' . (array_key_exists('tags', $u) ? 'SENT, empty' : 'LEFT OUT when empty'));
        line('  contacts   ' . jtype($u, 'contacts'));
        if (is_array($u['contacts'] ?? null) && $u['contacts'] !== []) inconclusive('this client has contacts, so it cannot show how an EMPTY contacts list is sent');
        else line('  contacts: ' . (array_key_exists('contacts', $u) ? 'SENT, empty' : 'LEFT OUT when empty'));
        foreach (PHONE_KEYS as $k) line(sprintf('  %-10s %s', $k, jtype($u, $k)));
    }
}

// ── the book, read-only ─────────────────────────────────────────────────────────────────────────────────────────────
$pdo = null;
try {
    $book = $data . '/plugin.sqlite3';
    if (!is_file($book)) throw new RuntimeException('no book at the data directory');
    $opts = [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION];
    if (defined('PDO::SQLITE_ATTR_OPEN_FLAGS') && defined('PDO::SQLITE_OPEN_READONLY')) $opts[PDO::SQLITE_ATTR_OPEN_FLAGS] = PDO::SQLITE_OPEN_READONLY;
    $pdo = new PDO('sqlite:' . $book, null, null, $opts);
    $pdo->exec('PRAGMA query_only = 1');
    $pdo->exec('PRAGMA busy_timeout = 5000');
} catch (Throwable $e) {
    line(); line('  the book could not be opened read-only: ' . get_class($e) . ' — N-XT4 and N-XT5b are NOT READ');
    $pdo = null;
}
function hasTable(?PDO $pdo, string $t): bool
{
    if ($pdo === null) return false;
    $st = $pdo->prepare("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?");
    $st->execute([$t]);
    return $st->fetchColumn() !== false;
}
function section(callable $f): void
{
    try { $f(); }
    catch (Throwable $e) { notRead(get_class($e) . ': ' . mb_substr(preg_replace('/[\x00-\x1F\x7F]/', ' ', $e->getMessage()), 0, 160)); }
}

// ── the phone forms ─────────────────────────────────────────────────────────────────────────────────────────────────
$tenant = null; $dial = ''; $tenantNote = '';
try {
    require_once $root . '/lib/TenantProfile.php';
    require_once $root . '/lib/PhoneNumber.php';
    require_once $root . '/lib/NoAiList.php';
    $tenant = TenantProfile::current($config, $data);
    $dial = $tenant->dialCode();
    $tenantNote = sprintf('profile %s, dial code %s (%s), %d digits after it', safe($tenant->id(), 20), $dial !== '' ? $dial : 'NONE',
        trim((string)($config['portal_dial_code'] ?? '')) !== '' ? 'portal_dial_code' : (trim((string)($config['contact_country_code'] ?? '')) !== '' ? 'contact_country_code' : 'the profile'),
        $tenant->nsnLength());
} catch (Throwable $e) { $tenant = null; $tenantNote = 'the install\'s country could not be read (' . get_class($e) . ')'; }

/**
 * One raw phone value's form (never the value): [form, converter verdict, trunk note]. The forms are §XT.6.1's:
 * + or 00 with this install's code; + or 00 with another; 11 or more digits with neither; national; not text.
 */
function phoneForm($raw, ?TenantProfile $tenant, string $dial): array
{
    if (!is_string($raw) && !is_int($raw)) return ['not text', '-', null];
    $s = trim((string)$raw);
    if ($s === '') return ['empty', '-', null];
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
    $trunk = null;   // a 0 as the 2nd, 3rd or 4th digit: the 1 to 3 digits before it (a country code's own 0 looks the same)
    if ($form !== 'national') {
        if ($own) { if (($intl[strlen($dial)] ?? '') === '0') $trunk = 'this install\'s code, then 0'; }
        else for ($p = 1; $p <= 3; $p++) if (($intl[$p] ?? '') === '0') { $trunk = substr($intl, 0, $p) . ', then 0 as digit ' . ($p + 1); break; }
    }
    return [$form, $verdict, $trunk];
}

head('N-XT4 — phone forms over the plugin\'s client cache (the book\'s ucrm_clients_cache: local and PARTIAL)');
section(function () use ($pdo, $tenant, $dial, $tenantNote) {
    if ($pdo === null) { notRead('the book is not open'); return; }
    if (!hasTable($pdo, 'ucrm_clients_cache')) { inconclusive('the book has no ucrm_clients_cache table'); return; }
    line('  the converter: ' . $tenantNote);
    $odd = (int)$pdo->query('SELECT COUNT(*) FROM [ucrm_clients_cache] WHERE id <> 0')->fetchColumn();
    $raw = $pdo->query('SELECT data FROM [ucrm_clients_cache] WHERE id = 0 LIMIT 1')->fetchColumn();
    if ($odd > 0) line('  NOTE: ' . $odd . ' row(s) other than row 0 (a first-boot import not yet saved): not counted');
    if ($raw === false) { inconclusive('no cache row 0: the cache has not been saved since the first boot'); return; }
    $recs = json_decode((string)$raw, true);
    if (!isList($recs)) { inconclusive('the cache is not a list (' . jtype(['x' => $recs], 'x') . ')'); return; }
    if ($recs === []) { inconclusive('the cache is an empty list'); return; }
    if (hasTable($pdo, 'client_delta_sync_meta')) {
        $m = json_decode((string)$pdo->query('SELECT data FROM [client_delta_sync_meta] WHERE id = 0 LIMIT 1')->fetchColumn(), true);
        $ts = is_array($m) ? (int)($m['last_run_ts'] ?? 0) : 0;
        line('  the last delta sync (client_delta_sync_meta): ' . ($ts > 0 ? sprintf('%.1f hours ago', (time() - $ts) / 3600) : 'no time recorded'));
    }
    $groups = ['all records' => fn($r) => true, 'records whose "tags" hold id ' . TAG_ID => fn($r) => array_key_exists(TAG_ID, tagIds($r['tags'] ?? null)['ids'])];
    foreach ($groups as $label => $in) {
        $n = 0; $notObj = 0; $fill = []; $forms = []; $trunks = []; $num = []; $rec = [];
        $noContacts = 0; $emptyContacts = 0; $contacts = 0; $noPhone = 0; $phonesList = 0; $phonesOnly = [];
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
            $vals = [];   // phonesOf: top level phone, mobile, telephone; then each contact's phone and mobile
            foreach (PHONE_KEYS as $k) if (isset($r[$k]) && (is_string($r[$k]) || is_int($r[$k])) && trim((string)$r[$k]) !== '') { $fill['top-level ' . $k] = ($fill['top-level ' . $k] ?? 0) + 1; $vals[] = $r[$k]; }
            if (!array_key_exists('contacts', $r)) $noContacts++;
            elseif (!is_array($r['contacts']) || $r['contacts'] === []) $emptyContacts++;
            else foreach ($r['contacts'] as $ct) {
                if (!is_array($ct)) continue;
                $contacts++;
                if (!isset($ct['phone']) || trim((string)(is_scalar($ct['phone']) ? $ct['phone'] : '')) === '') $noPhone++;
                foreach (['phone', 'mobile'] as $k) if (isset($ct[$k]) && (is_string($ct[$k]) || is_int($ct[$k])) && trim((string)$ct[$k]) !== '') { $fill['contact ' . $k] = ($fill['contact ' . $k] ?? 0) + 1; $vals[] = $ct[$k]; }
                if (isList($ct['phones'] ?? null) && $ct['phones'] !== []) {
                    $phonesList++;
                    foreach ($ct['phones'] as $p) if (is_array($p) && isset($p['number']) && is_string($p['number']) && trim($p['number']) !== '') $phonesOnly[] = trim($p['number']);
                }
            }
            $seen = [];
            foreach ($vals as $v) {
                $t = trim((string)$v); if (isset($seen[$t])) continue; $seen[$t] = true;   // array_unique, as phonesOf
                [$f, $ver, $tr] = phoneForm($v, $tenant, $dial);
                $forms[$f][$ver] = ($forms[$f][$ver] ?? 0) + 1;
                if ($tr !== null) $trunks[$f][$tr] = ($trunks[$f][$tr] ?? 0) + 1;
                if ($ver === 'accepted' && $cid > 0) { $c = NoAiList::convert($t, $tenant)['phone']; $num[$c][$cid] = true; }
            }
            foreach ($phonesOnly as $p) if (!isset($seen[$p])) { [$f, $ver] = phoneForm($p, $tenant, $dial); $rec[$f . ' · ' . $ver] = ($rec[$f . ' · ' . $ver] ?? 0) + 1; }
            $phonesOnly = [];
        }
        line(); line('  -- ' . $label . ': ' . $n . ($notObj > 0 && $label === 'all records' ? ' (and ' . $notObj . ' elements that are not records)' : ''));
        if ($n === 0) { inconclusive('no record in this group'); continue; }
        line('  the tag field "tags": absent ' . $tagF['absent'] . ' · empty ' . $tagF['empty'] . ' · filled ' . $tagF['filled'] . ' · not a list ' . $tagF['not a list']
            . ' | records with "clientTags" ' . $other['clientTags'] . ' · with "attributes" ' . $other['attributes']);
        if ($tagForms !== []) line('  tag elements: ' . implode('; ', array_map(fn($f, $c) => "$f $c", array_keys($tagForms), $tagForms)));
        line('  contacts: records without the key ' . $noContacts . ' · with it empty or not a list ' . $emptyContacts . ' · contacts ' . $contacts
            . ' · contacts without a phone ' . $noPhone . ' · contacts with a phones[] list ' . $phonesList);
        ksort($fill);
        line('  values filled, per key: ' . ($fill === [] ? 'none' : implode(' · ', array_map(fn($k, $c) => "$k $c", array_keys($fill), $fill))));
        line('  forms of the distinct values under those keys (per record) | the converter (NoAiList::convert):');
        if ($forms === []) line('    none');
        foreach ($forms as $f => $vs) { ksort($vs); line('    ' . $f . ' | ' . implode(' · ', array_map(fn($k, $c) => "$k $c", array_keys($vs), $vs))); }
        foreach ($trunks as $f => $ts) { ksort($ts); line('    a 0 early, ' . $f . ': ' . implode(' · ', array_map(fn($k, $c) => "$k: $c", array_keys($ts), $ts))); }
        if ($rec !== []) { ksort($rec); line('  phones[] numbers the five keys do not hold: ' . implode(' · ', array_map(fn($k, $c) => "$k $c", array_keys($rec), $rec))); }
        $shared = 0; $sharedClients = [];
        foreach ($num as $c => $cl) if (count($cl) >= 2) { $shared++; foreach ($cl as $id => $_) $sharedClients[$id] = true; }
        line('  converted numbers held by two or more records: ' . $shared . ' (records involved ' . count($sharedClients) . ')');
        if ($label === 'all records') {
            ksort($with19);
            line('  client ids whose cached record holds tag id ' . TAG_ID . ' (the cache is partial): ' . ($with19 === [] ? 'none' : implode(', ', array_keys($with19))));
        }
    }
});

// ── N-XT5 — did a client.edit notice come? ─────────────────────────────────────────────────────────────────────────
head('N-XT5 — client.edit entries in the plugin\'s webhook log (webhook_log.json), for the clients named');
(function () use ($data, $ids, $zone) {
    $p = $data . '/webhook_log.json';
    if (!is_file($p)) { inconclusive('no webhook log file'); return; }
    if (!is_readable($p)) { notRead('the webhook log is not readable'); return; }
    $L = json_decode((string)@file_get_contents($p), true);
    if (!isList($L)) { notRead('the webhook log is not a JSON list'); return; }
    if ($L === []) { inconclusive('the webhook log is empty'); return; }
    $now = new DateTime('now', new DateTimeZone($zone));
    $since = $ids['since'] > 0 ? (clone $now)->modify('-' . $ids['since'] . ' minutes')->format('Y-m-d H:i:s') : null;
    $old = null; $new = null; $byId = []; $all = 0; $allWin = 0;
    foreach ($L as $e) {
        if (!is_array($e)) continue;
        $at = (string)($e['received_at'] ?? '');
        if (!preg_match('/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/', $at)) continue;
        $old = $old === null || $at < $old ? $at : $old; $new = $new === null || $at > $new ? $at : $new;
        $byId[(int)($e['id'] ?? 0)] = $e;
    }
    line(sprintf('  %d entries (the log keeps the newest 300, about three a webhook), from %s to %s, the install\'s time (%s); now %s',
        count($L), $old ?? '-', $new ?? '-', $zone, $now->format('Y-m-d H:i:s')));
    if ($since !== null) line('  the window: since ' . $since . ($old !== null && $old > $since ? ' — the log does not reach back that far: the window is PARTIAL' : ''));
    $targets = array_filter(['the tagged client' => $ids['client'], 'the test client' => $ids['test']]);
    $hits = [];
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
        line('  ' . $who . ' (' . $cid . '): ' . count($hs) . ' client.edit notice(s)');
        foreach ($hs as $id) {
            $e = $byId[$id]; $at = (string)$e['received_at'];
            $form = 'form not logged';   // the entries a webhook writes before its dispatch line
            for ($k = $id - 1; $k >= $id - 3; $k--) {
                $ev = (string)($byId[$k]['event'] ?? '');
                if ($ev === 'normalize') { $form = 'sent as "edit" on entity "client"'; break; }
                if ($ev === 'passthrough') { $form = 'sent as "client.edit"'; break; }
            }
            $then = [];   // the handler's next lines, matched by fixed text, never printed
            for ($k = $id + 1; $k <= $id + 4 && isset($byId[$k]); $k++) {
                $m = (string)($byId[$k]['message'] ?? ''); $ev = (string)($byId[$k]['event'] ?? '');
                if ($ev === 'entity_unverified' && strpos($m, 'client #' . $cid . ' could not be read from uCRM') === 0) { $then[] = 'uCRM could not be re-read: skipped'; break; }
                if ($m === 'ucrm_clients_cache refreshed for CRM #' . $cid) $then[] = 'the cache was refreshed';
                if (strpos($m, 'No local application for CRM #' . $cid . ' ') === 0) { $then[] = 'no KYC application'; break; }
                if (strpos($m, 'CRM #' . $cid . ' synced to plugin: ') === 0) { $then[] = 'a KYC APPLICATION WAS REWRITTEN'; break; }
            }
            line(sprintf('    %s%s · %s · %s', $at, $since !== null && $at >= $since ? ' (in the window)' : '', $form, $then === [] ? 'no outcome line found' : implode('; ', $then)));
        }
        if ($hs === []) {
            inconclusive('none for ' . $who . '. If the tag was added before ' . ($old ?? '-') . ', this log cannot tell; if after, it suggests no notice came — but the log can lose an entry (no lock), so read uCRM\'s System → Webhooks → Request log for that minute too');
        }
    }
})();

// ── N-XT5b — the test client: would a tag change on it send anything? ───────────────────────────────────────────────
head('N-XT5b — the test client of §XT.6.2: a KYC application, and its phones\' forms');
if ($ids['test'] === 0) line('  not asked (--test-client <id>)');
else {
    $tc = $ids['test'];
    section(function () use ($pdo, $tc) {
        if ($pdo === null) { notRead('the book is not open'); return; }
        if (!hasTable($pdo, 'kyc_applications')) { line('  the book has no kyc_applications table: no application'); return; }
        $n = 0; $match = null;
        foreach ($pdo->query('SELECT id, data FROM [kyc_applications] ORDER BY id ASC') as $row) {   // as the webhook: the first by id, compared as text
            $n++;
            $a = json_decode((string)$row['data'], true);
            if (!is_array($a) || !array_key_exists('crm_client_id', $a) || $a['crm_client_id'] === null) continue;
            if ((string)$a['crm_client_id'] === (string)$tc) { $match = ['id' => (int)$row['id'], 'a' => $a]; break; }
        }
        line('  applications read: ' . $n);
        if ($match === null) { line('  a KYC application for client ' . $tc . ': NONE — a client.edit stops after refreshing the cache'); $GLOBALS['xt5bApp'] = false; return; }
        $a = $match['a'];
        line(sprintf('  a KYC application for client %d: YES, application %d · crm_client_id stored as %s · is_lead %s',
            $tc, $match['id'], jtype($a, 'crm_client_id'), !empty($a['is_lead']) ? 'yes' : 'no'));
        line('  a client.edit on this client REWRITES the application (and appends to its history): not a test client');
        $GLOBALS['xt5bApp'] = ['lead' => !empty($a['is_lead'])];
    });
    $t = readClient($crm, $crmOk, $tc);
    if ($t !== null) {
        $isLead = array_key_exists('isLead', $t) ? (bool)$t['isLead'] : true;   // the webhook: isLead ?? true
        line('  uCRM: isLead ' . jtype($t, 'isLead') . (array_key_exists('isLead', $t) ? ' = ' . ($t['isLead'] ? 'true' : 'false') : ' (counts as a lead)')
            . ' · clientType ' . (is_int($t['clientType'] ?? null) ? $t['clientType'] : jtype($t, 'clientType')));
        $app = $GLOBALS['xt5bApp'] ?? null;
        if (is_array($app)) line('  the application\'s is_lead and uCRM\'s isLead ' . ($app['lead'] === $isLead ? 'agree' : 'DISAGREE'));
        if (is_array($app) && $app['lead'] && !$isLead) line('  WARNING: a client.edit now would send "Lead Converted!" to the agent and "Welcome to DishNet!" to the customer');
        $vals = [];
        foreach (PHONE_KEYS as $k) if (isset($t[$k]) && (is_string($t[$k]) || is_int($t[$k])) && trim((string)$t[$k]) !== '') $vals[] = $t[$k];
        $nc = 0;
        if (isList($t['contacts'] ?? null)) foreach ($t['contacts'] as $ct) if (is_array($ct)) { $nc++; foreach (['phone', 'mobile'] as $k) if (isset($ct[$k]) && (is_string($ct[$k]) || is_int($ct[$k])) && trim((string)$ct[$k]) !== '') $vals[] = $ct[$k]; }
        $fs = [];
        foreach (array_unique(array_map(fn($v) => trim((string)$v), $vals)) as $v) { [$f, $ver] = phoneForm($v, $tenant, $dial); $fs[$f . ' · ' . $ver] = ($fs[$f . ' · ' . $ver] ?? 0) + 1; }
        ksort($fs);
        line('  contacts ' . $nc . ' · phone forms: ' . ($fs === [] ? 'none' : implode(' · ', array_map(fn($k, $c) => "$k $c", array_keys($fs), $fs))));
        line('  (whether those numbers are staff\'s own is for the owner to check: this reader cannot know)');
    }
}

head('N-XT6 and N-XT7 — not read here');
line('  N-XT6: the webhook endpoint\'s event types are read on uCRM\'s System → Webhooks page ("Any event")');
line('  N-XT7: how often master runs is section N-HL12 of scripts/part-e-readings.sh');

line();
line(sprintf('  uCRM requests this run: %d GET, %d refused (refused must be 0)', $crm->gets, $crm->refused));
if ($missed > 0)       line('== done: ' . $missed . ' reading(s) NOT READ — send the log anyway ==');
if ($inconclusive > 0) line('== done: ' . $inconclusive . ' answer(s) INCONCLUSIVE — send the log anyway ==');
if ($missed === 0 && $inconclusive === 0) line('== done: every reading made ==');
exit($missed > 0 || $inconclusive > 0 || $crm->refused > 0 ? 3 : 0);
