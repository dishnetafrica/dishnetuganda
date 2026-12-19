<?php
declare(strict_types=1);
/**
 * fw-wording.php — Part FW's sentence, with the Regulatory Fee's amount, in the three tax settings the assistant repeats
 * (root docs/80 §FW.3.2; the owner, 19 Dec 2026, O-10: "FW words with the amount"). Run inside the plugin's container, as
 * the book's owner, by scripts/fw-wording.sh; never on its own. Arguments: the plugin's root and its data directory.
 *
 * The sentence (O-10), <amount> the price of uCRM's one product named exactly "Regulatory Fee", read by
 * scripts/fee-amount.php's price mode (never typed, never copied here):
 *   Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee of UGX <amount>, paid on top of the
 *   kit price.
 *
 * Mode, in DN_FW_MODE:
 *   defaults  whether the installed KitTaxNote::DEFAULT_NOTE and ConnectionQuote::DEFAULT_TAX_LINE are Part FW's sentence
 *             (without an amount): the content gate, never a version string. Last line: DEFAULTS fw | other.
 *   status    per key, its kind (below) in the file the assistant reads and in the store row the settings screens show;
 *             the two switches as they read. Last line: STATE <kind> | mixed | other. Changes nothing.
 *   keep      the three current values, base64 JSON on one line (KEEP …), for the kept copy; the wrapper never logs it.
 *   describe  the kinds of the values in DN_FW_KEPT (base64 JSON from keep), never their text.
 *   apply     saves the amount sentence for DN_FW_PRICE into the three keys in ONE PluginConfig::saveOverrides call, then
 *             reads each back from the file and the store row.
 *   restore   saves the values in DN_FW_KEPT back (an absent value clears the key), then reads each back.
 *
 * Kinds: fw:<n> (the amount sentence, by pattern and round trip), fw (Part FW's sentence without an amount, the code's
 * default), amount:<n> (O-9's sentence of 19 Dec, by pattern and round trip), interim (11 Dec, bd5a8cbf75be), legacy (one
 * of the five recorded UCC forms), absent, other (length and sha256 prefix only).
 *
 * It prints no setting text except its own sentence and the amount it recognises. Exit: 0 done; 1 refused or a check
 * failed; 2 bad arguments.
 */

if (PHP_SAPI !== 'cli') exit(2);
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$mode = (string)getenv('DN_FW_MODE');
if ($root === '' || $data === '' || !is_file($root . '/lib/PluginConfig.php')
    || !in_array($mode, ['defaults', 'status', 'keep', 'describe', 'apply', 'restore'], true)) {
    fwrite(STDERR, "fw-wording: give the plugin's root, its data directory and DN_FW_MODE\n");
    exit(2);
}
const FW_KEYS = ['ai_fact_kit_taxes', 'ai_fact_prices', 'connection_quote_tax_line'];
/** Part FW's sentence without an amount (FW-O7, 113 bytes, sha256 prefix f2c14af15851): the code's default since 5.18.109. */
const FW_PLAIN = 'Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit price.';
const FW_PLAIN_SHA = 'f2c14af15851';
const FW_RE = '/^Kit prices are inclusive of all taxes\. Each kit also has a one-time Regulatory Fee of UGX ([1-9][0-9]{0,2}(?:,[0-9]{3}){0,3}), paid on top of the kit price\.$/';
/** O-9's sentence of 19 Dec (scripts/fee-amount.php's FA_RE and fa_sentence; the harness asserts the two agree). */
const FW_O9_RE = "/^Kit prices include URA taxes\\. Every kit also carries the one-time Regulatory Fee of UGX ([1-9][0-9]{0,2}(?:,[0-9]{3}){0,3}), the kit's registration fee, charged on top of the kit price\\.$/";
/** The interim sentence of 11 Dec (scripts/tax-wording.php's TW_NEW). */
const FW_INTERIM = "Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price.";
const FW_INTERIM_SHA = 'bd5a8cbf75be';
/** The five recorded UCC forms (scripts/fee-wording-readings.php's LEGACY), by sha256 prefix. */
const FW_LEGACY_SHA = ['0c7bae58753c', '1f5ad044cdfc', '658ba94de4e8', 'f3843b1a9d4c', 'afa4b4c70f61'];

function fw_sentence(int $price): string
{
    return 'Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee of UGX ' . number_format($price)
        . ', paid on top of the kit price.';
}
function fw_o9(int $price): string
{
    return 'Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee of UGX ' . number_format($price)
        . ", the kit's registration fee, charged on top of the kit price.";
}
function fw_kind($v): string
{
    if ($v === null || (is_string($v) && trim($v) === '')) return 'absent';
    if (!is_string($v)) return 'other';
    if ($v === FW_PLAIN) return 'fw';
    if ($v === FW_INTERIM) return 'interim';
    if (preg_match(FW_RE, $v, $m)) { $n = (int)str_replace(',', '', $m[1]); return fw_sentence($n) === $v ? 'fw:' . $n : 'other'; }
    if (preg_match(FW_O9_RE, $v, $m)) { $n = (int)str_replace(',', '', $m[1]); return fw_o9($n) === $v ? 'amount:' . $n : 'other'; }
    if (in_array(substr(hash('sha256', $v), 0, 12), FW_LEGACY_SHA, true)) return 'legacy';
    return 'other';
}
function fw_desc($v): string
{
    $k = fw_kind($v);
    if ($k === 'fw') return "Part FW's sentence, no amount";
    if (strncmp($k, 'fw:', 3) === 0) return "Part FW's sentence with the amount UGX " . number_format((int)substr($k, 3));
    if (strncmp($k, 'amount:', 7) === 0) return "the sentence of 19 Dec with the amount UGX " . number_format((int)substr($k, 7));
    if ($k === 'interim') return 'the interim sentence of 11 Dec (no amount)';
    if ($k === 'legacy') return 'an earlier wording that names UCC';
    if ($k === 'absent') return 'absent';
    return sprintf('another text (%d bytes, sha256 %s)', strlen((string)$v), substr(hash('sha256', (string)$v), 0, 12));
}
/** One state for the three: their kind when they share it (legacy: any of the recorded forms), mixed, or other. */
function fw_state(array $kinds): string
{
    $known = function (string $k): bool { return in_array($k, ['fw', 'interim', 'legacy', 'absent'], true) || preg_match('/^(fw|amount):[1-9][0-9]*$/', $k) === 1; };
    if (array_filter($kinds, $known) !== $kinds) return 'other';
    $u = array_values(array_unique($kinds));
    return count($u) === 1 ? $u[0] : 'mixed';
}
/** The store row the settings screens read (the book's kyc_config, id 0), read-only; null when it cannot be read. */
function fw_store(string $data): ?array
{
    $book = $data . '/plugin.sqlite3';
    if (!is_file($book)) return null;
    try {
        $o = [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION];
        if (defined('PDO::SQLITE_ATTR_OPEN_FLAGS')) $o[PDO::SQLITE_ATTR_OPEN_FLAGS] = PDO::SQLITE_OPEN_READONLY;
        $p = new PDO('sqlite:' . $book, null, null, $o);
        $p->exec('PRAGMA query_only = 1'); $p->exec('PRAGMA busy_timeout = 5000');
        if ($p->query("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'kyc_config'")->fetchColumn() === false) return [];
        $j = $p->query('SELECT data FROM kyc_config WHERE id = 0 LIMIT 1')->fetchColumn();
        $d = $j === false ? [] : json_decode((string)$j, true);
        return is_array($d) ? $d : null;
    } catch (Throwable $e) { return null; }
}
function fw_kept(): ?array
{
    $raw = base64_decode((string)getenv('DN_FW_KEPT'), true);
    $k = $raw === false ? null : json_decode($raw, true);
    if (!is_array($k) || array_keys($k) !== FW_KEYS) return null;
    foreach ($k as $v) if ($v !== null && !is_string($v)) return null;
    return $k;
}
function fw_readback(string $root, string $data, array $want): int
{
    $file = PluginConfig::read($root, $data);
    $store = fw_store($data);
    $bad = 0;
    foreach (FW_KEYS as $key) {
        $w = $want[$key] === '' ? null : $want[$key];
        $f = $file[$key] ?? null; if ($f === '') $f = null;
        $fOk = $f === $w;
        $s = $store === null ? null : ($store[$key] ?? null); if ($s === '') $s = null;
        $sOk = $store === null ? null : $s === $w;
        if (!$fOk) $bad++;
        printf("  %-26s the assistant reads it back: %s · store row: %s\n", $key, $fOk ? 'matches' : 'DOES NOT MATCH',
            $sOk === null ? 'NOT READ (the assistant reads the file; the settings screens may show the old text)' : ($sOk ? 'matches' : 'DOES NOT MATCH (the settings screens may show the old text)'));
    }
    return $bad;
}

if (substr(hash('sha256', FW_PLAIN), 0, 12) !== FW_PLAIN_SHA || substr(hash('sha256', FW_INTERIM), 0, 12) !== FW_INTERIM_SHA) {
    echo "  this script's copy of a recorded sentence does not match its sha256: nothing was read or changed\n";
    exit(1);
}
require_once $root . '/lib/PluginConfig.php';

if ($mode === 'defaults') {
    $ok = false;
    try {
        foreach (['KitTaxNote', 'ConnectionQuote'] as $c) if (is_file($root . '/lib/' . $c . '.php')) require_once $root . '/lib/' . $c . '.php';
        $ok = class_exists('KitTaxNote') && class_exists('ConnectionQuote')
            && KitTaxNote::DEFAULT_NOTE === FW_PLAIN && ConnectionQuote::DEFAULT_TAX_LINE === FW_PLAIN;
    } catch (Throwable $e) { $ok = false; }
    echo $ok ? "  the installed plugin's built-in kit note and quotation tax line are Part FW's sentence\nDEFAULTS fw\n"
             : "  the installed plugin's built-in kit note or quotation tax line is not Part FW's sentence (not 5.18.109)\nDEFAULTS other\n";
    exit(0);
}

if ($mode === 'status') {
    $file = PluginConfig::read($root, $data);
    $store = fw_store($data);
    $kinds = [];
    foreach (FW_KEYS as $k) {
        $f = $file[$k] ?? null;
        $kinds[] = fw_kind($f);
        $s = $store === null ? 'NOT READ' : (fw_kind($store[$k] ?? null) === fw_kind($f) ? 'the same' : 'DIFFERENT: ' . fw_desc($store[$k] ?? null));
        printf("  %-26s %s · store row: %s\n", $k, fw_desc($f), $s);
    }
    foreach (['quote_fees_enabled', 'connection_quote_full_enabled'] as $sw) {
        $v = $file[$sw] ?? null;
        printf("  %-26s %s\n", $sw, filter_var(is_scalar($v) ? (string)$v : '', FILTER_VALIDATE_BOOLEAN) ? 'on' : 'off');
    }
    echo 'STATE ' . fw_state($kinds) . "\n";
    exit(0);
}

if ($mode === 'keep') {
    $file = PluginConfig::read($root, $data);
    $k = [];
    foreach (FW_KEYS as $key) { $v = $file[$key] ?? null; $k[$key] = is_string($v) && trim($v) !== '' ? $v : null; }
    echo 'KEEP ' . base64_encode((string)json_encode($k, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES)) . "\n";
    exit(0);
}

if ($mode === 'describe') {
    $k = fw_kept();
    if ($k === null) { echo "  the kept copy could not be read\n"; exit(1); }
    foreach (FW_KEYS as $key) printf("  %-26s %s\n", $key, fw_desc($k[$key]));
    echo 'KEPT ' . fw_state(array_map('fw_kind', array_values($k))) . "\n";
    exit(0);
}

if ($mode === 'apply') {
    $pr = (string)getenv('DN_FW_PRICE');
    if (!preg_match('/^[1-9][0-9]{0,7}$/', $pr)) { echo "  no usable price was given: nothing was changed\n"; exit(1); }
    $text = fw_sentence((int)$pr);
    if (fw_kind($text) !== 'fw:' . (int)$pr) { echo "  the sentence could not be built: nothing was changed\n"; exit(1); }
    require_once $root . '/lib/EmailReplyPolicy.php';
    if (!empty(EmailReplyPolicy::scanForEscalation($text)['escalate'])) { echo "  the sentence trips the follow-up scan: nothing was changed\n"; exit(1); }
    $want = array_fill_keys(FW_KEYS, $text);
} else {
    $k = fw_kept();
    if ($k === null) { echo "  the kept copy could not be read: nothing was changed\n"; exit(1); }
    if (fw_state(array_map('fw_kind', array_values($k))) === 'other') { echo "  the kept copy holds a text this script does not know: nothing was changed\n"; exit(1); }
    $want = array_map(function ($v) { return $v === null ? '' : $v; }, $k);
}
[$ok, $err] = PluginConfig::saveOverrides($data, $want);
if (!$ok) { echo '  NOT SAVED: ' . preg_replace('/[\x00-\x1F]/', ' ', (string)$err) . "\n"; exit(1); }
exit(fw_readback($root, $data, $want) === 0 ? 0 : 1);
