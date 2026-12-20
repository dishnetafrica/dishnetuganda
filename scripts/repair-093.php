<?php
declare(strict_types=1);
/**
 * repair-093.php — the in-container half of scripts/repair-093.sh (root docs/81 §R.6.5 RD35): migration 093 found NOT
 * WHOLE after a 5.18.109 copy, put whole again. Run by the wrapper as the book's owner, never as root, from standard input:
 *
 *   docker exec -i -u <owner> -e DN_R093_MODE=<mode> ucrm php -- <installed plugin> <data dir> < scripts/repair-093.php
 *
 * Modes:
 *   status   read only: where 093 stands, one VERDICT line — WHOLE, NOT_RUN, REPAIRABLE or UNREPAIRABLE
 *   backup   a consistent copy of the book (VACUUM INTO), beside it in the data folder, before any repair
 *   repair   093's own statements again, through the installed MigrationRunner's own splitter, in ONE transaction, then
 *            read back: the verdict must be WHOLE, else everything is rolled back
 *
 * What it compares with is never typed: the reference is the installed 093 file applied to an in-memory database, so
 * "whole" means "exactly what the installed 093 makes". It never touches _migrations (the runner's ledger), never
 * rewrites an object that exists, and refuses an object that exists in another shape. It prints words and counts only.
 */

const MIG = '093_price_hi_lead_ask.sql';
const OBJS = ['wa_price_hi', 'idx_wph_anchor', 'idx_wph_due', 'idx_wph_conv', 'wph_phone_erase_only'];

$mode = (string)(getenv('DN_R093_MODE') ?: '');
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
function out(string $s): void { echo $s, "\n"; }
function fail(string $s, int $rc = 1): void { out('  ' . $s); exit($rc); }

if (!in_array($mode, ['status', 'backup', 'repair'], true)) fail('unknown mode', 2);
if ($root === '' || !is_file("$root/lib/MigrationRunner.php")) fail('no installed plugin at the given folder');
$file = "$root/migrations/" . MIG;
if (!is_file($file)) fail('the installed plugin has no ' . MIG);
if (!is_file("$data/plugin.sqlite3")) fail('no book in the data folder');
require_once "$root/lib/MigrationRunner.php";
$sql = (string)file_get_contents($file);
$stmts = MigrationRunner::splitStatements($sql);

/** The reference: the installed 093 on an empty in-memory database that has a wa_conversations table. */
function reference(array $stmts): array
{
    $m = new PDO('sqlite::memory:');
    $m->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $m->exec('CREATE TABLE wa_conversations (id INTEGER PRIMARY KEY)');
    foreach ($stmts as $s) $m->exec($s);
    $ref = [];
    foreach (OBJS as $n) {
        $q = $m->prepare('SELECT type, sql FROM sqlite_master WHERE name = ?'); $q->execute([$n]);
        $r = $q->fetch(PDO::FETCH_ASSOC);
        if (!$r) throw new RuntimeException("the reference build has no $n");
        $ref[$n] = [$r['type'], (string)$r['sql']];
    }
    $sc = $m->query("SELECT expected, found FROM _schema_checks WHERE migration = '" . MIG . "'")->fetch(PDO::FETCH_NUM);
    if ($sc !== [6, 6] && $sc !== ['6', '6']) throw new RuntimeException('the reference build does not verify itself 6/6');
    return $ref;
}

/** Where 093 stands in a database: [verdict, lines]. */
function standing(PDO $p, array $ref): array
{
    $lines = []; $missing = 0; $other = 0;
    $hasT = function (string $t) use ($p): bool {
        $q = $p->prepare("SELECT count(*) FROM sqlite_master WHERE type = 'table' AND name = ?"); $q->execute([$t]);
        return (int)$q->fetchColumn() === 1;
    };
    $recorded = $hasT('_migrations') ? (int)$p->query("SELECT count(*) FROM _migrations WHERE filename = '" . MIG . "'")->fetchColumn() : 0;
    $lines[] = '093 in the runner\'s ledger (_migrations): ' . ($recorded ? 'recorded' : 'not recorded');
    foreach (OBJS as $n) {
        $q = $p->prepare('SELECT type, sql FROM sqlite_master WHERE name = ?'); $q->execute([$n]);
        $r = $q->fetch(PDO::FETCH_ASSOC);
        if (!$r) { $missing++; $lines[] = "  $n: absent"; continue; }
        if ([$r['type'], (string)$r['sql']] === $ref[$n]) { $lines[] = "  $n: present, as the installed 093 makes it"; continue; }
        $other++; $lines[] = "  $n: present IN ANOTHER SHAPE";
    }
    $col = $hasT('wa_conversations') ? (int)$p->query("SELECT count(*) FROM pragma_table_info('wa_conversations') WHERE name = 'lead_ask_at'")->fetchColumn() : -1;
    if ($col < 0) { $other++; $lines[] = '  wa_conversations: ABSENT (the book is not the plugin\'s)'; }
    elseif ($col === 0) { $missing++; $lines[] = '  wa_conversations.lead_ask_at: absent'; }
    else $lines[] = '  wa_conversations.lead_ask_at: present';
    $sc = $hasT('_schema_checks') ? $p->query("SELECT expected, found FROM _schema_checks WHERE migration = '" . MIG . "'")->fetch(PDO::FETCH_NUM) : false;
    if ($sc === false) { $missing++; $lines[] = '  its _schema_checks row: absent'; }
    elseif ((int)$sc[0] === 6 && (int)$sc[1] === 6) $lines[] = '  its _schema_checks row: 6 of 6';
    else { $other++; $lines[] = '  its _schema_checks row: ' . (int)$sc[1] . ' of ' . (int)$sc[0] . ' (NOT 6 of 6)'; }
    if (!$recorded) return ['NOT_RUN', $lines];
    if ($other > 0) return ['UNREPAIRABLE', $lines];
    return [$missing === 0 ? 'WHOLE' : 'REPAIRABLE', $lines];
}

try {
    $ref = reference($stmts);
} catch (Throwable $e) {
    fail('the installed 093 does not build on an empty database: the repair cannot judge anything');
}
$p = new PDO('sqlite:' . $data . '/plugin.sqlite3');
$p->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$p->exec('PRAGMA busy_timeout = 15000');

if ($mode === 'status') {
    [$v, $lines] = standing($p, $ref);
    foreach ($lines as $l) out('  ' . $l);
    out('VERDICT ' . $v);
    exit(0);
}

if ($mode === 'backup') {
    $stamp = gmdate('Ymd\THis\Z');
    $copy = "$data/repair-093-before-$stamp.sqlite3";
    if (file_exists($copy)) fail('a backup of this second already exists');
    $p->exec('VACUUM INTO ' . $p->quote($copy));
    $c = new PDO('sqlite:' . $copy);
    $ok = (string)$c->query('PRAGMA integrity_check')->fetchColumn();
    if ($ok !== 'ok') fail('the backup does not read ok: nothing was changed');
    @chmod($copy, 0600);
    out('  the backup: ' . basename($copy) . ' in the plugin\'s data folder, ' . filesize($copy) . ' bytes, integrity ok');
    out('BACKUP ' . basename($copy));
    exit(0);
}

// repair
[$v, $lines] = standing($p, $ref);
foreach ($lines as $l) out('  ' . $l);
if ($v !== 'REPAIRABLE') { out('VERDICT ' . $v); fail('nothing was changed: the repair runs only on REPAIRABLE'); }
$hasSc = (function () use ($p): bool {
    $t = (int)$p->query("SELECT count(*) FROM sqlite_master WHERE type = 'table' AND name = '_schema_checks'")->fetchColumn();
    return $t === 1 && (int)$p->query("SELECT count(*) FROM _schema_checks WHERE migration = '" . MIG . "'")->fetchColumn() === 1;
})();
$ran = 0; $kept = 0;
$p->exec('BEGIN IMMEDIATE');
try {
    foreach ($stmts as $s) {
        $isInsert = stripos(ltrim($s), 'INSERT INTO _schema_checks') === 0;
        if ($isInsert && $hasSc) { $kept++; continue; }
        try { $p->exec($s); $ran++; }
        catch (Throwable $e) {
            $err = $e->getMessage();
            // the runner's own safe errors for 093's statements: an object that exists, a column that exists
            $safe = !$isInsert && (stripos($err, 'already exists') !== false || stripos($err, 'duplicate column') !== false);
            if (!$safe) throw new RuntimeException('a statement of 093 failed again (' . (stripos($err, 'CHECK constraint') !== false ? 'its self-check' : 'another error') . ')');
            $kept++;
        }
    }
    [$v2, $lines2] = standing($p, $ref);
    if ($v2 !== 'WHOLE') throw new RuntimeException('read back inside the transaction: ' . $v2);
    $p->exec('COMMIT');
} catch (Throwable $e) {
    $p->exec('ROLLBACK');
    out('  ' . $e->getMessage() . ' — everything was rolled back: the book is as it was');
    out('VERDICT ' . $v);
    exit(1);
}
out("  093's statements: $ran run without error (a CREATE … IF NOT EXISTS of an object already there changes nothing), "
    . "$kept refused or skipped as already in place (the column, or the self-check row), left as they were");
[$v3, $lines3] = standing(new PDO('sqlite:' . $data . '/plugin.sqlite3'), $ref);
foreach ($lines3 as $l) out('  read back: ' . $l);
out('VERDICT ' . $v3);
exit($v3 === 'WHOLE' ? 0 : 1);
