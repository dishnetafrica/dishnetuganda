<?php
declare(strict_types=1);
/**
 * fee-amount.php — the Regulatory Fee's amount in the three tax sentences the assistant repeats (owner, 19 Dec 2026, O-9
 * in root wip/build-5.18.109/owner-decisions.md). Run inside the plugin's container, as the book's owner, by
 * scripts/fee-amount-now.sh and scripts/fee-amount-restore.sh; never on its own. Arguments: the plugin's root and its
 * data directory.
 *
 * Why: the assistant's quotations name the one-time Regulatory Fee with no amount, and their totals leave it out. Part FW
 * (root docs/80, 5.18.109) puts it on its own priced line; until then, this puts its amount into the sentence. The three
 * settings keep ONE text, as on 11 Dec, because KitTaxNote::apply skips the kit note only when that exact text is already
 * in the reply (R/lib/KitTaxNote.php:82): a closing sentence that differed from the kit note would print both.
 *
 * Mode, in DN_FA_MODE:
 *   status   per key: the interim sentence of 11 Dec, the amount sentence (with its amount), absent, or other (length
 *            and sha256 prefix only); whether it reads the same in the store row. Last line: STATE interim | amount:<n>
 *            | mixed | other. Changes nothing.
 *   price    reads uCRM's products (GET only, the plugin's own client) and prints the one product named exactly
 *            "Regulatory Fee": its id and price. Last line: PRICE <n>, or PRICE none and why. Changes nothing.
 *   apply    saves the amount sentence for DN_FA_PRICE into the three keys and reads each back.
 *   restore  saves the interim sentence of 11 Dec back into the three keys and reads each back.
 *
 * It prints no setting text except its own two sentences. Exit: 0 done; 1 refused or a check failed; 2 bad arguments.
 */

if (PHP_SAPI !== 'cli') exit(2);
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$mode = (string)getenv('DN_FA_MODE');
if ($root === '' || $data === '' || !is_file($root . '/lib/PluginConfig.php') || !in_array($mode, ['status', 'price', 'apply', 'restore'], true)) {
    fwrite(STDERR, "fee-amount: give the plugin's root, its data directory and DN_FA_MODE\n");
    exit(2);
}
const FA_KEYS    = ['ai_fact_kit_taxes', 'ai_fact_prices', 'connection_quote_tax_line'];
/** QF-O12's interim sentence of 11 Dec (scripts/tax-wording.php's TW_NEW; sha256 prefix bd5a8cbf75be). */
const FA_INTERIM = "Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price.";
const FA_INTERIM_SHA = 'bd5a8cbf75be';
const FA_RE = "/^Kit prices include URA taxes\\. Every kit also carries the one-time Regulatory Fee of UGX ([1-9][0-9]{0,2}(?:,[0-9]{3}){0,3}), the kit's registration fee, charged on top of the kit price\\.$/";

/** The amount sentence for a whole price in UGX. */
function fa_sentence(int $price): string
{
    return 'Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee of UGX ' . number_format($price)
        . ", the kit's registration fee, charged on top of the kit price.";
}
/** A value's kind: interim, amount:<n>, absent, or other. */
function fa_kind($v): string
{
    if ($v === null || (is_string($v) && trim($v) === '')) return 'absent';
    if (!is_string($v)) return 'other';
    if ($v === FA_INTERIM) return 'interim';
    if (preg_match(FA_RE, $v, $m)) {
        $n = (int)str_replace(',', '', $m[1]);
        return fa_sentence($n) === $v ? 'amount:' . $n : 'other';
    }
    return 'other';
}
function fa_desc($v): string
{
    $k = fa_kind($v);
    if ($k === 'interim') return "the interim sentence of 11 Dec (no amount)";
    if (strncmp($k, 'amount:', 7) === 0) return 'the sentence with the amount UGX ' . number_format((int)substr($k, 7));
    if ($k === 'absent') return 'absent';
    return sprintf('another text (%d bytes, sha256 %s)', strlen((string)$v), substr(hash('sha256', (string)$v), 0, 12));
}
/** The store row the settings screens read (the book's kyc_config, id 0), read-only; null when it cannot be read. */
function fa_store(string $data): ?array
{
    $book = $data . '/plugin.sqlite3';
    if (!is_file($book)) return null;
    try {
        $o = [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION];
        if (defined('PDO::SQLITE_ATTR_OPEN_FLAGS')) $o[PDO::SQLITE_ATTR_OPEN_FLAGS] = PDO::SQLITE_OPEN_READONLY;
        $p = new PDO('sqlite:' . $book, null, null, $o);
        $p->exec('PRAGMA query_only = 1'); $p->exec('PRAGMA busy_timeout = 5000');
        $t = $p->query("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'kyc_config'")->fetchColumn();
        if ($t === false) return [];
        $j = $p->query('SELECT data FROM kyc_config WHERE id = 0 LIMIT 1')->fetchColumn();
        $d = $j === false ? [] : json_decode((string)$j, true);
        return is_array($d) ? $d : null;
    } catch (Throwable $e) { return null; }
}

if (substr(hash('sha256', FA_INTERIM), 0, 12) !== FA_INTERIM_SHA) {
    echo "  this script's copy of the interim sentence does not match its recorded sha256: nothing was read or changed\n";
    exit(1);
}
require_once $root . '/lib/PluginConfig.php';

if ($mode === 'status') {
    $file = PluginConfig::read($root, $data);
    $store = fa_store($data);
    $kinds = [];
    foreach (FA_KEYS as $k) {
        $f = $file[$k] ?? null;
        $kinds[] = fa_kind($f);
        $s = $store === null ? 'NOT READ' : (fa_kind($store[$k] ?? null) === fa_kind($f) ? 'the same' : 'DIFFERENT: ' . fa_desc($store[$k] ?? null));
        printf("  %-26s %s · store row: %s\n", $k, fa_desc($f), $s);
    }
    $u = array_values(array_unique($kinds));
    $state = count($u) === 1 && ($u[0] === 'interim' || strncmp($u[0], 'amount:', 7) === 0) ? $u[0]
        : (count(array_filter($kinds, fn($x) => $x === 'interim' || strncmp($x, 'amount:', 7) === 0)) === count($kinds) ? 'mixed' : 'other');
    echo 'STATE ' . $state . "\n";
    exit(0);
}

if ($mode === 'price') {
    require_once $root . '/lib/CrmApiClient.php';
    $config = PluginConfig::read($root, $data);
    $crm = CrmApiClient::fromUcrm($root, $config);
    if (!$crm->isConfigured()) { echo "  uCRM is not configured for the plugin\nPRICE none\n"; exit(1); }
    $all = []; $seen = [];
    for ($i = 0; $i < 20; $i++) {
        $c = $crm->withTimeouts(5, 30);
        $rows = $c->get('products?limit=200&offset=' . ($i * 200));
        if ($rows === null) {
            $e = $c->getLastError();
            printf("  uCRM's products could not be read (%s)\nPRICE none\n", isset($e['http_code']) ? 'HTTP ' . (int)$e['http_code'] : 'no answer');
            exit(1);
        }
        if ($rows === []) break;
        if (array_keys($rows) !== range(0, count($rows) - 1)) { echo "  uCRM answered something that is not a list of products\nPRICE none\n"; exit(1); }
        $first = (int)($rows[0]['id'] ?? 0);
        if ($first > 0 && isset($seen[$first])) { echo "  uCRM repeated a page of products: the list cannot be read whole\nPRICE none\n"; exit(1); }
        foreach ($rows as $r) { if (is_array($r)) { $all[] = $r; $seen[(int)($r['id'] ?? 0)] = true; } }
        if (count($rows) < 200) break;
        if ($i === 19) { echo "  uCRM's products did not end within 20 pages\nPRICE none\n"; exit(1); }
    }
    $rf = array_values(array_filter($all, function ($p) {
        return is_string($p['name'] ?? null) && mb_strtolower(trim((string)preg_replace('/\s+/u', ' ', $p['name']))) === 'regulatory fee';
    }));
    printf("  uCRM products read: %d · named \"Regulatory Fee\": %d\n", count($all), count($rf));
    if (count($rf) !== 1) { echo '  ' . (count($rf) === 0 ? 'no product is named "Regulatory Fee"' : 'more than one product is named "Regulatory Fee": which one is sold cannot be told') . "\nPRICE none\n"; exit(1); }
    $p = $rf[0]['price'] ?? null;
    if (!is_int($p) && !is_float($p)) { echo "  the Regulatory Fee product has no numeric price\nPRICE none\n"; exit(1); }
    if ($p <= 0 || $p >= 100000000 || abs($p - round($p)) > 0.0001) { echo "  the Regulatory Fee product's price is not a whole amount above zero\nPRICE none\n"; exit(1); }
    printf("  the Regulatory Fee: product id %d, UGX %s\n", (int)($rf[0]['id'] ?? 0), number_format((int)round($p)));
    echo 'PRICE ' . (int)round($p) . "\n";
    exit(0);
}

if ($mode === 'apply') {
    $pr = (string)getenv('DN_FA_PRICE');
    if (!preg_match('/^[1-9][0-9]{0,7}$/', $pr)) { echo "  no usable price was given: nothing was changed\n"; exit(1); }
    $text = fa_sentence((int)$pr);
    if (fa_kind($text) !== 'amount:' . (int)$pr) { echo "  the sentence could not be built: nothing was changed\n"; exit(1); }
    require_once $root . '/lib/EmailReplyPolicy.php';
    $esc = EmailReplyPolicy::scanForEscalation($text);
    if (!empty($esc['escalate'])) { echo "  the sentence trips the follow-up scan: nothing was changed\n"; exit(1); }
    $want = array_fill_keys(FA_KEYS, $text);
} else {
    $want = array_fill_keys(FA_KEYS, FA_INTERIM);
}
[$ok, $err] = PluginConfig::saveOverrides($data, $want);
if (!$ok) { echo '  NOT SAVED: ' . preg_replace('/[\x00-\x1F]/', ' ', (string)$err) . "\n"; exit(1); }
$file = PluginConfig::read($root, $data);
$store = fa_store($data);
$bad = 0;
foreach (FA_KEYS as $key) {
    $fOk = ($file[$key] ?? null) === $want[$key];
    $sOk = $store === null ? null : (($store[$key] ?? null) === $want[$key]);
    if (!$fOk) $bad++;
    printf("  %-26s assistant reads it back: %s · store row: %s\n", $key, $fOk ? 'matches' : 'DOES NOT MATCH',
        $sOk === null ? 'NOT READ (the assistant reads the file; the settings screens may show the old text)' : ($sOk ? 'matches' : 'DOES NOT MATCH (the settings screens may show the old text)'));
}
exit($bad === 0 ? 0 : 1);
