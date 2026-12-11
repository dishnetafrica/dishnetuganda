<?php
declare(strict_types=1);
/**
 * tax-wording.php — the three tax sentences the assistant repeats, without the word "UCC" (owner, 11 Dec 2026).
 * Run inside the plugin's container, as the book's owner, by scripts/tax-wording-now.sh and
 * scripts/tax-wording-restore.sh; never on its own. Arguments: the plugin's root and its data directory.
 *
 * Why: the enquiry follow-up scan closes a chat as "escalated — a person must handle this" when the chat contains a word
 * from EmailReplyPolicy::ESCALATION_WORDS, "ucc" among them, and the assistant's own tax sentence says "UCC". The part-e
 * readings of 11 Dec counted 321 follow-ups closed "escalated" in 30 days, 314 of them for "ucc". The sentence is also
 * no longer true: the Regulatory Fee is the UCC registration fee (owner, 10 Dec) and is charged on top of the kit price
 * (root wip/design-5.18.107/78-…-5-18-108-draft.md, D1, QF-O1).
 *
 * Mode, in DN_TW_MODE:
 *   status   prints, per key, set/absent, its length, a sha256 prefix, whether it carries "UCC" or another escalation
 *            word, and whether it is already the new sentence; and, as counts only, "UCC" in the assistant's settings
 *            text and in the approved Knowledge Base rows. Changes nothing. Its last line is STATE <state>.
 *   keep     prints the three current values as JSON on one line (for the kept file; the wrapper never logs it).
 *   apply    saves the new sentence into the three keys (PluginConfig::saveOverrides: kyc_config.json, mirrored into the
 *            store row), then reads each back from both and prints whether it matches.
 *   describe prints, per key, the value in DN_TW_KEPT as status describes a value (never its text).
 *   restore  saves the values in DN_TW_KEPT (base64 JSON from keep) back; an absent value clears the key. Reads back.
 *
 * It prints no setting text except the new sentence, which is this file's own constant.
 * Exit: 0 done; 1 refused or a check failed; 2 bad arguments.
 */

if (PHP_SAPI !== 'cli') exit(2);
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
$mode = (string)getenv('DN_TW_MODE');
if ($root === '' || $data === '' || !is_file($root . '/lib/PluginConfig.php') || !in_array($mode, ['status', 'keep', 'describe', 'apply', 'restore'], true)) {
    fwrite(STDERR, "tax-wording: give the plugin's root, its data directory and DN_TW_MODE\n");
    exit(2);
}
const TW_KEYS = ['ai_fact_kit_taxes', 'ai_fact_prices', 'connection_quote_tax_line'];
const TW_NEW  = "Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price.";

require_once $root . '/lib/PluginConfig.php';
require_once $root . '/lib/EmailReplyPolicy.php';

/** The store row the settings screens read (the book's kyc_config, id 0), read-only; null when it cannot be read. */
function tw_store(string $data): ?array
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
function tw_desc($v): string
{
    if ($v === null) return 'absent';
    $s = is_scalar($v) ? (string)$v : '';
    if (trim($s) === '') return 'empty';
    $esc = EmailReplyPolicy::scanForEscalation($s);
    return sprintf('%d bytes, sha256 %s, %s%s', strlen($s), substr(hash('sha256', $s), 0, 12),
        $s === TW_NEW ? 'IS THE NEW SENTENCE' : (preg_match('/\bucc\b/i', $s) ? 'says "UCC"' : 'no "UCC"'),
        !empty($esc['escalate']) && $s !== TW_NEW ? ' (closes follow-ups on "' . $esc['matched'] . '")' : '');
}

if ($mode === 'status') {
    $file = PluginConfig::read($root, $data);
    $store = tw_store($data);
    $new = 0;
    foreach (TW_KEYS as $k) {
        $f = $file[$k] ?? null;
        if ($f === TW_NEW) $new++;
        printf("  %-26s assistant reads: %s\n  %-26s store row:       %s\n", $k, tw_desc($f), '', $store === null ? 'NOT READ' : tw_desc($store[$k] ?? null));
    }
    $esc = EmailReplyPolicy::scanForEscalation(TW_NEW);
    printf("  the new sentence: %d bytes, %s, %s\n", strlen(TW_NEW), preg_match('/\d/', TW_NEW) ? 'HAS A DIGIT' : 'no digit',
        !empty($esc['escalate']) ? 'TRIPS THE SCAN ON "' . $esc['matched'] . '"' : 'clean under the follow-up scan');
    $bci = (string)($file['bot_custom_instructions'] ?? '');
    printf("  elsewhere, counts only: \"UCC\" %d time(s) in the assistant's settings text", preg_match_all('/\bucc\b/i', $bci));
    try {
        $o = [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION];
        if (defined('PDO::SQLITE_ATTR_OPEN_FLAGS')) $o[PDO::SQLITE_ATTR_OPEN_FLAGS] = PDO::SQLITE_OPEN_READONLY;
        $p = new PDO('sqlite:' . $data . '/plugin.sqlite3', null, null, $o); $p->exec('PRAGMA query_only = 1');
        $n = 0; $rows = 0;
        if ($p->query("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'knowledge_items'")->fetchColumn() !== false) {
            foreach ($p->query("SELECT title, answer, wa_answer FROM knowledge_items WHERE status = 'approved'") as $r) {
                $rows++; if (preg_match('/\bucc\b/i', $r['title'] . ' ' . $r['answer'] . ' ' . $r['wa_answer'])) $n++;
            }
        }
        printf("; in %d of %d approved Knowledge Base rows\n", $n, $rows);
    } catch (Throwable $e) { echo "; the Knowledge Base rows: NOT READ\n"; }
    echo 'STATE ' . ($new === count(TW_KEYS) ? 'done' : ($new === 0 ? 'old' : 'mixed')) . "\n";
    exit(0);
}

if ($mode === 'keep') {
    $file = PluginConfig::read($root, $data);
    $out = [];
    foreach (TW_KEYS as $k) $out[$k] = array_key_exists($k, $file) && is_scalar($file[$k]) ? (string)$file[$k] : null;
    echo json_encode(['kept_at' => gmdate('c'), 'values' => $out], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES), "\n";
    exit(0);
}

if ($mode !== 'apply') {
    $k = json_decode((string)base64_decode((string)getenv('DN_TW_KEPT'), true), true);
    if (!is_array($k) || !is_array($k['values'] ?? null) || array_diff(TW_KEYS, array_keys($k['values'])) !== []) {
        echo "  the kept copy could not be read: nothing was changed\n"; exit(1);
    }
    if ($mode === 'describe') {
        foreach (TW_KEYS as $key) printf("  %-26s kept: %s\n", $key, tw_desc($k['values'][$key]));
        exit(0);
    }
}
if ($mode === 'apply') {
    $want = array_fill_keys(TW_KEYS, TW_NEW);
} else {
    $want = [];
    foreach (TW_KEYS as $key) $want[$key] = $k['values'][$key] === null ? '' : (string)$k['values'][$key];
}
[$ok, $err] = PluginConfig::saveOverrides($data, $want);
if (!$ok) { echo '  NOT SAVED: ' . preg_replace('/[\x00-\x1F]/', ' ', (string)$err) . "\n"; exit(1); }
$file = PluginConfig::read($root, $data);
$store = tw_store($data);
$bad = 0;
foreach (TW_KEYS as $key) {
    $w = $want[$key] === '' ? null : $want[$key];
    $f = $file[$key] ?? null; $s = $store === null ? false : ($store[$key] ?? null);
    $fOk = ($w === null) ? ($f === null || $f === '') : $f === $w;
    $sOk = $store === null ? null : (($w === null) ? ($s === null || $s === '') : $s === $w);
    if (!$fOk) $bad++;
    printf("  %-26s assistant reads it back: %s · store row: %s\n", $key, $fOk ? 'matches' : 'DOES NOT MATCH',
        $sOk === null ? 'NOT READ (the assistant reads the file; the settings screens may show the old text)' : ($sOk ? 'matches' : 'DOES NOT MATCH (the settings screens may show the old text)'));
}
exit($bad === 0 ? 0 : 1);
