<?php
declare(strict_types=1);
/**
 * qf-wording.php — 5.18.108's switch-on wording (root docs/77 §QF.8.2, §QF.15.3 QD25, §QF.16 step 6). Run inside the
 * plugin's container, as the book's owner, by scripts/qf-wording-switch-on.sh and scripts/qf-wording-restore.sh; never
 * on its own. Arguments: the plugin's root and its data directory.
 *
 * The switch-on saves §QF.8.2's two texts — ai_fact_kit_taxes and ai_fact_prices — once both Part QF switches are on,
 * and keeps, just before, the three texts in force (those two and connection_quote_tax_line: QF-O12's interim sentence
 * since 11 Dec) and the two Knowledge Base rows the owner then rewords on their screen. connection_quote_tax_line is not
 * changed: the full layout does not read it (§QF.8.2). The restore puts the three kept texts back. Both work on the
 * 5.18.108 tree and on 5.18.107's (771a3c1): they use only PluginConfig::read and ::saveOverrides, the same in both.
 *
 * Mode, in DN_QW_MODE:
 *   status   per key: set/absent, its length, a sha256 prefix, and what it is (the switch-on text, the interim sentence,
 *            other) — in the file the assistant reads and in the store row; the two switches in both; the two
 *            Knowledge Base rows as lengths and sha256 prefixes; whether the installed release's KitTaxNote::FEE_NOTE is
 *            this script's text. Changes nothing. Its last lines are STATE <state>, SWITCHES <on|off|mixed|unread>,
 *            FEE_NOTE <same|different|absent>.
 *   keep     prints the three values in force and the two rows as JSON on one line (for the kept file; never logged).
 *   apply    refuses unless both switches read on in both places; saves the two texts (PluginConfig::saveOverrides:
 *            kyc_config.json, mirrored into the store row) and reads each back from both; connection_quote_tax_line must
 *            read as before.
 *   describe prints, per key and per row, what the copy in DN_QW_KEPT holds, as status describes a value (never its text).
 *   restore  saves the three values in DN_QW_KEPT (base64 JSON from keep) back; an absent value clears the key. Reads
 *            back. The Knowledge Base rows are the owner's to put back on their screen, from the kept file.
 *
 * It prints no setting text but the two switch-on texts, which are this file's own constants (no digit, no "UCC", clean
 * under the follow-up scan). Never a value of any other key, a phone number or a name.
 * Exit: 0 done; 1 refused or a check failed; 2 bad arguments.
 */

if (PHP_SAPI !== 'cli') exit(2);
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$mode = (string)getenv('DN_QW_MODE');
if ($root === '' || $data === '' || !is_file($root . '/lib/PluginConfig.php') || !in_array($mode, ['status', 'keep', 'describe', 'apply', 'restore'], true)) {
    fwrite(STDERR, "qf-wording: give the plugin's root, its data directory and DN_QW_MODE\n");
    exit(2);
}
const QW_KEYS = ['ai_fact_kit_taxes', 'ai_fact_prices', 'connection_quote_tax_line'];
const QW_SAVE = [
    'ai_fact_kit_taxes' => "The kit price includes URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price; its amount is in our price list.",
    'ai_fact_prices'    => "All our prices include all taxes. Every kit we sell carries a one-time Regulatory Fee, the kit's registration fee, and its plan carries monthly Support Charges; their amounts are in the price list.",
];
// QF-O12's interim sentence, saved into all three keys on 11 Dec (scripts/tax-wording.php's TW_NEW; sha256 bd5a8cbf75be…)
const QW_INTERIM = "Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price.";
const QW_SWITCHES = ['quote_fees_enabled', 'connection_quote_full_enabled'];
const QW_ROWS = ['TBC_REGULATORY', 'TOTAL_TO_GET_CONNECTED'];

require_once $root . '/lib/PluginConfig.php';
require_once $root . '/lib/EmailReplyPolicy.php';

function qw_ro(string $data): ?PDO
{
    $book = $data . '/plugin.sqlite3';
    if (!is_file($book)) return null;
    try {
        $o = [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION];
        if (defined('PDO::SQLITE_ATTR_OPEN_FLAGS')) $o[PDO::SQLITE_ATTR_OPEN_FLAGS] = PDO::SQLITE_OPEN_READONLY;
        $p = new PDO('sqlite:' . $book, null, null, $o);
        $p->exec('PRAGMA query_only = 1'); $p->exec('PRAGMA busy_timeout = 5000');
        return $p;
    } catch (Throwable $e) { return null; }
}
/** The store row the settings screens read (the book's kyc_config, id 0); null when it cannot be read. */
function qw_store(string $data): ?array
{
    $p = qw_ro($data);
    if ($p === null) return null;
    try {
        if ($p->query("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'kyc_config'")->fetchColumn() === false) return [];
        $j = $p->query('SELECT data FROM kyc_config WHERE id = 0 LIMIT 1')->fetchColumn();
        $d = $j === false ? [] : json_decode((string)$j, true);
        return is_array($d) ? $d : null;
    } catch (Throwable $e) { return null; }
}
/** The two Knowledge Base rows by item_key: [key => [title, answer, wa_answer] | null when absent]; null when unread. */
function qw_rows(string $data): ?array
{
    $p = qw_ro($data);
    if ($p === null) return null;
    try {
        $out = array_fill_keys(QW_ROWS, null);
        if ($p->query("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'knowledge_items'")->fetchColumn() === false) return $out;
        $st = $p->prepare('SELECT title, answer, wa_answer FROM knowledge_items WHERE item_key = ? LIMIT 1');
        foreach (QW_ROWS as $k) {
            $st->execute([$k]);
            $r = $st->fetch(PDO::FETCH_ASSOC);
            $out[$k] = is_array($r) ? ['title' => (string)$r['title'], 'answer' => (string)$r['answer'], 'wa_answer' => (string)$r['wa_answer']] : null;
        }
        return $out;
    } catch (Throwable $e) { return null; }
}
function qw_desc($v, ?string $key = null): string
{
    if ($v === null) return 'absent';
    $s = is_scalar($v) ? (string)$v : '';
    if (trim($s) === '') return 'empty';
    $what = ($key !== null && isset(QW_SAVE[$key]) && $s === QW_SAVE[$key]) ? 'IS THE SWITCH-ON TEXT'
        : ($s === QW_INTERIM ? 'is the interim sentence (11 Dec)' : (preg_match('/\bucc\b/i', $s) ? 'other, says "UCC"' : 'other'));
    return sprintf('%d bytes, sha256 %s, %s', strlen($s), substr(hash('sha256', $s), 0, 12), $what);
}
function qw_on($v): ?bool
{
    if ($v === null) return false;
    if (is_bool($v)) return $v;
    if (is_int($v)) return $v === 1 ? true : ($v === 0 ? false : null);
    $s = strtolower(trim((string)$v));
    if (in_array($s, ['1', 'true', 'on', 'yes'], true)) return true;
    if (in_array($s, ['0', 'false', 'off', 'no', ''], true)) return false;
    return null;
}
/** SWITCHES: on (both on in both places), off (both off in both), mixed, or unread (the store row could not be read). */
function qw_switches(array $file, ?array $store): string
{
    if ($store === null) return 'unread';
    $vals = [];
    foreach (QW_SWITCHES as $k) { $vals[] = qw_on($file[$k] ?? null); $vals[] = qw_on($store[$k] ?? null); }
    if (in_array(null, $vals, true)) return 'mixed';
    if (!in_array(false, $vals, true)) return 'on';
    if (!in_array(true, $vals, true)) return 'off';
    return 'mixed';
}

if ($mode === 'status') {
    $file = PluginConfig::read($root, $data);
    $store = qw_store($data);
    $saved = 0; $interim = 0;
    foreach (QW_KEYS as $k) {
        $f = $file[$k] ?? null;
        if (isset(QW_SAVE[$k]) && $f === QW_SAVE[$k]) $saved++;
        if ($f === QW_INTERIM) $interim++;
        printf("  %-26s assistant reads: %s\n  %-26s store row:       %s\n", $k, qw_desc($f, $k), '', $store === null ? 'NOT READ' : qw_desc($store[$k] ?? null, $k));
    }
    foreach (QW_SWITCHES as $k) {
        $a = qw_on($file[$k] ?? null); $b = $store === null ? 'NOT READ' : qw_on($store[$k] ?? null);
        printf("  %-26s assistant reads: %s · store row: %s\n", $k, $a === null ? 'not a switch value' : ($a ? 'on' : 'off'),
            is_string($b) ? $b : ($b === null ? 'not a switch value' : ($b ? 'on' : 'off')));
    }
    $rows = qw_rows($data);
    foreach (QW_ROWS as $k) {
        $r = $rows === null ? false : ($rows[$k] ?? null);
        printf("  Knowledge Base row %-24s %s\n", $k, $r === false ? 'NOT READ' : ($r === null ? 'absent' : sprintf('title %s · answer %s · WhatsApp answer %s', qw_desc($r['title']), qw_desc($r['answer']), qw_desc($r['wa_answer']))));
    }
    foreach (QW_SAVE as $k => $t) {
        $esc = EmailReplyPolicy::scanForEscalation($t);
        printf("  the switch-on text for %-18s %d bytes, %s, %s\n", $k, strlen($t), preg_match('/\d/', $t) ? 'HAS A DIGIT' : 'no digit',
            !empty($esc['escalate']) ? 'TRIPS THE SCAN ON "' . $esc['matched'] . '"' : 'clean under the follow-up scan');
    }
    $fee = 'absent';
    if (is_file($root . '/lib/KitTaxNote.php')) {
        require_once $root . '/lib/KitTaxNote.php';
        if (defined('KitTaxNote::FEE_NOTE')) $fee = constant('KitTaxNote::FEE_NOTE') === QW_SAVE['ai_fact_kit_taxes'] ? 'same' : 'different';
    }
    $tl = $file['connection_quote_tax_line'] ?? null;
    $state = ($saved === 2) ? 'saved' : (($saved === 0 && $interim >= 2 && isset($file['ai_fact_kit_taxes'], $file['ai_fact_prices'])
        && $file['ai_fact_kit_taxes'] === QW_INTERIM && $file['ai_fact_prices'] === QW_INTERIM) ? 'interim' : ($saved === 1 ? 'mixed' : 'other'));
    echo 'STATE ', $state, "\nSWITCHES ", qw_switches($file, $store), "\nFEE_NOTE ", $fee, "\n";
    exit(0);
}

if ($mode === 'keep') {
    $file = PluginConfig::read($root, $data);
    $rows = qw_rows($data);
    if ($rows === null) { echo "  the Knowledge Base rows could not be read for the copy\n"; exit(1); }
    $out = [];
    foreach (QW_KEYS as $k) $out[$k] = array_key_exists($k, $file) && is_scalar($file[$k]) ? (string)$file[$k] : null;
    echo json_encode(['kept_at' => gmdate('c'), 'values' => $out, 'rows' => $rows], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES), "\n";
    exit(0);
}

if ($mode === 'describe' || $mode === 'restore') {
    $k = json_decode((string)base64_decode((string)getenv('DN_QW_KEPT'), true), true);
    if (!is_array($k) || !is_array($k['values'] ?? null) || array_diff(QW_KEYS, array_keys($k['values'])) !== []) {
        echo "  the kept copy could not be read: nothing was changed\n"; exit(1);
    }
    if ($mode === 'describe') {
        foreach (QW_KEYS as $key) printf("  %-26s kept: %s\n", $key, qw_desc($k['values'][$key], $key));
        foreach (QW_ROWS as $rk) {
            $r = $k['rows'][$rk] ?? null;
            printf("  Knowledge Base row %-24s kept: %s\n", $rk, !is_array($r) ? 'absent' : sprintf('title %s · answer %s · WhatsApp answer %s', qw_desc($r['title'] ?? null), qw_desc($r['answer'] ?? null), qw_desc($r['wa_answer'] ?? null)));
        }
        exit(0);
    }
    $want = [];
    foreach (QW_KEYS as $key) $want[$key] = $k['values'][$key] === null ? '' : (string)$k['values'][$key];
} else {   // apply
    $file = PluginConfig::read($root, $data);
    $store = qw_store($data);
    if (qw_switches($file, $store) !== 'on') { echo "  the two switches do not both read on, in the file and the store row: nothing was changed\n"; exit(1); }
    $before = $file['connection_quote_tax_line'] ?? null;
    $want = QW_SAVE;
}
[$ok, $err] = PluginConfig::saveOverrides($data, $want);
if (!$ok) { echo '  NOT SAVED: ' . preg_replace('/[\x00-\x1F]/', ' ', (string)$err) . "\n"; exit(1); }
$file = PluginConfig::read($root, $data);
$store = qw_store($data);
$bad = 0;
foreach ($want as $key => $wv) {
    $w = $wv === '' ? null : $wv;
    $f = $file[$key] ?? null; $s = $store === null ? false : ($store[$key] ?? null);
    $fOk = ($w === null) ? ($f === null || $f === '') : $f === $w;
    $sOk = $store === null ? null : (($w === null) ? ($s === null || $s === '') : $s === $w);
    if (!$fOk || $sOk !== true) $bad++;
    printf("  %-26s assistant reads it back: %s · store row: %s\n", $key, $fOk ? 'matches' : 'DOES NOT MATCH',
        $sOk === null ? 'NOT READ (the settings screens may show the old text)' : ($sOk ? 'matches' : 'DOES NOT MATCH (the settings screens may show the old text)'));
}
if ($mode === 'apply') {
    $after = $file['connection_quote_tax_line'] ?? null;
    if ($after !== $before) { $bad++; echo "  connection_quote_tax_line CHANGED — it must not\n"; }
    else echo "  connection_quote_tax_line as before (not changed: the full layout does not read it)\n";
}
exit($bad === 0 ? 0 : 1);
