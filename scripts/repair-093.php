<?php
declare(strict_types=1);
/**
 * repair-093.php — the in-container half of scripts/repair-093.sh (root docs/81 §R.6.5 RD35): migration 093 found
 * NOT WHOLE after a 5.18.109 copy, put whole again. The wrapper runs it as the book's owner, never as root, from
 * standard input:
 *
 *   docker exec -i -u <owner> -e DN_R093_MODE=<mode> ucrm php -- <installed plugin> <data dir> < scripts/repair-093.php
 *
 * Modes:
 *   status   read only: where 093 stands, one VERDICT line — WHOLE, NOT_RUN, REPAIRABLE or UNREPAIRABLE
 *   backup   a consistent copy of the book (VACUUM INTO), beside it in the data folder, before any repair; refused
 *            unless that folder has twice the book's size plus 64 MiB free; a copy it cannot verify is removed
 *   repair   093's own statements again, through the installed MigrationRunner's own splitter, in ONE transaction,
 *            then read back: the verdict must be WHOLE, else everything is rolled back; whether 093's self-check row
 *            is there is read under the write lock, so a run that committed while this one waited is seen (review 2, N2)
 *
 * What it compares with is never typed. The reference is the installed 017 and 093 applied to an empty in-memory
 * database, as the deploy's mg093 reading builds it, and WHOLE is the deploy's whole (review R1, 20 Dec): 093 in the
 * runner's ledger once, with the md5 of the installed file, as the ledger's last row, with no row after it; its five
 * objects (type, table, SQL text) and its column (PRAGMA table_info: name, type, notnull, default, pk) exactly as the
 * reference makes them; its self-check row 6 of 6. A ledger that records 093 otherwise is UNREPAIRABLE, because this
 * never touches _migrations (the runner's ledger). It never rewrites an object that exists, and refuses one that
 * exists in another shape — whether or not the runner recorded 093, since the runner would record an unrecorded 093
 * over it and never make it whole: NOT_RUN is only a book the runner can complete (review 2, N1). It prints words and
 * counts only.
 */

const MIG = '093_price_hi_lead_ask.sql';
const M017 = '017_wa_conversation_store.sql';
const OBJS = ['wa_price_hi', 'idx_wph_anchor', 'idx_wph_due', 'idx_wph_conv', 'wph_phone_erase_only'];

function out(string $s): void { echo $s, "\n"; }
function fail(string $s, int $rc = 1): void { out('  ' . $s); exit($rc); }

/** The book, opened as every mode reads it: errors thrown, a writer waited for up to 15 seconds. */
function open_book(string $data): PDO
{
    $p = new PDO('sqlite:' . $data . '/plugin.sqlite3');
    $p->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $p->exec('PRAGMA busy_timeout = 15000');
    return $p;
}

/** An object's type, table and SQL text, as the deploy's mg093 compares them; null where it is absent. */
function object_of(PDO $p, string $n): ?array
{
    $q = $p->prepare('SELECT type, tbl_name, sql FROM sqlite_master WHERE name = ?');
    $q->execute([$n]);
    $r = $q->fetch(PDO::FETCH_ASSOC);
    return $r ? [(string)$r['type'], (string)$r['tbl_name'], (string)$r['sql']] : null;
}

/** wa_conversations.lead_ask_at as PRAGMA table_info gives it: name, type, notnull, default and pk, never cid. */
function column_of(PDO $p): ?array
{
    $r = $p->query("SELECT name, type, \"notnull\", dflt_value, pk FROM pragma_table_info('wa_conversations')"
        . " WHERE name = 'lead_ask_at'")->fetch(PDO::FETCH_NUM);
    return $r ? [(string)$r[0], (string)$r[1], (int)$r[2], $r[3] === null ? null : (string)$r[3], (int)$r[4]] : null;
}

/** The reference: the installed 017, then the installed 093, on an empty in-memory database (mg093's own build). */
function reference(string $root, array $stmts, string $md5): array
{
    $m = new PDO('sqlite::memory:');
    $m->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    foreach (MigrationRunner::splitStatements((string)file_get_contents("$root/migrations/" . M017)) as $s) $m->exec($s);
    foreach ($stmts as $s) $m->exec($s);
    $ref = ['md5' => $md5, 'objs' => [], 'col' => column_of($m)];
    foreach (OBJS as $n) {
        $ref['objs'][$n] = object_of($m, $n);
        if ($ref['objs'][$n] === null) throw new RuntimeException("the reference build has no $n");
    }
    if ($ref['col'] === null) throw new RuntimeException('the reference build has no lead_ask_at');
    $sc = $m->query("SELECT expected, found FROM _schema_checks WHERE migration = '" . MIG . "'")->fetch(PDO::FETCH_NUM);
    if (!$sc || (int)$sc[0] !== 6 || (int)$sc[1] !== 6) throw new RuntimeException('the reference does not verify itself 6/6');
    return $ref;
}

/**
 * Where 093 stands in a database: [verdict, lines]. The ledger first, as mg093 reads it: 093's rows, the checksum of
 * its last one against the installed file's md5, the ledger's last row, and the rows after 093 (filename > 093's, as
 * mg093's after= counts them). A ledger other than the installed 093 leaves is UNREPAIRABLE whatever else holds, since
 * this script never changes the ledger. Then the five objects, the column and the self-check row. Something of 093 in
 * another shape is UNREPAIRABLE before NOT_RUN is weighed (review 2, N1): the runner, applying an unrecorded 093 over
 * it, records 093 and leaves that shape, so NOT_RUN is only a book in which all that stands of 093 is as 093 makes it.
 */
function standing(PDO $p, array $ref): array
{
    $lines = []; $missing = 0; $other = 0; $ledger = 0;
    $one = function (string $q, array $a = []) use ($p) {
        $s = $p->prepare($q);
        $s->execute($a);
        return $s->fetchColumn();
    };
    $hasT = function (string $t) use ($one): bool {
        return (int)$one("SELECT count(*) FROM sqlite_master WHERE type = 'table' AND name = ?", [$t]) === 1;
    };
    $led = $hasT('_migrations');
    $rows = $led ? (int)$one('SELECT count(*) FROM _migrations WHERE filename = ?', [MIG]) : 0;
    $after = $led ? (int)$one('SELECT count(*) FROM _migrations WHERE filename > ?', [MIG]) : 0;
    if ($rows < 2) $lines[] = '093 in the runner\'s ledger (_migrations): ' . ($rows ? 'recorded' : 'not recorded');
    else { $ledger++; $lines[] = "093 in the runner's ledger (_migrations): recorded $rows times (the runner records a file once)"; }
    if ($rows > 0) {
        $ck = (string)$one('SELECT checksum FROM _migrations WHERE filename = ? ORDER BY id DESC LIMIT 1', [MIG]);
        if ($ck === $ref['md5']) $lines[] = '  its checksum in the ledger: the installed file\'s';
        else {
            $ledger++;
            $lines[] = '  its checksum in the ledger: NOT the installed file\'s — the runner recorded 093 from other bytes'
                . ' (a read during the copy, root docs/76 §T.6)';
        }
        $last = (string)$one('SELECT filename FROM _migrations ORDER BY id DESC LIMIT 1');
        if ($last === MIG) $lines[] = '  the ledger\'s last row: 093';
        else { $ledger++; $lines[] = '  the ledger\'s last row: NOT 093 (another file was recorded after it)'; }
    }
    if ($after === 0) $lines[] = '  rows after 093 in the ledger: none';
    else {
        $ledger++;
        $lines[] = "  rows after 093 in the ledger: $after — a later migration exists, which neither 5.18.109 nor 5.18.108"
            . ' carries';
    }
    foreach (OBJS as $n) {
        $r = object_of($p, $n);
        if ($r === null) { $missing++; $lines[] = "  $n: absent"; continue; }
        if ($r === $ref['objs'][$n]) { $lines[] = "  $n: present, as the installed 093 makes it"; continue; }
        $other++; $lines[] = "  $n: present IN ANOTHER SHAPE";
    }
    if (!$hasT('wa_conversations')) { $other++; $lines[] = '  wa_conversations: ABSENT (the book is not the plugin\'s)'; }
    else {
        $c = column_of($p);
        if ($c === null) { $missing++; $lines[] = '  wa_conversations.lead_ask_at: absent'; }
        elseif ($c === $ref['col']) $lines[] = '  wa_conversations.lead_ask_at: present, as the installed 093 makes it';
        else { $other++; $lines[] = '  wa_conversations.lead_ask_at: present IN ANOTHER SHAPE (its type, flags or default)'; }
    }
    $sc = $hasT('_schema_checks')
        ? $p->query("SELECT expected, found FROM _schema_checks WHERE migration = '" . MIG . "'")->fetch(PDO::FETCH_NUM) : false;
    if ($sc === false) { $missing++; $lines[] = '  its _schema_checks row: absent'; }
    elseif ((int)$sc[0] === 6 && (int)$sc[1] === 6) $lines[] = '  its _schema_checks row: 6 of 6';
    else { $other++; $lines[] = '  its _schema_checks row: ' . (int)$sc[1] . ' of ' . (int)$sc[0] . ' (NOT 6 of 6)'; }
    if ($ledger > 0) {
        $lines[] = '  the ledger records 093 otherwise than the installed file would be recorded: this script never changes'
            . ' the ledger (send the log; do not roll back for this)';
        return ['UNREPAIRABLE', $lines];
    }
    // another shape before NOT_RUN, recorded or not (review 2, N1): the runner records an unrecorded 093 over it and
    // never makes it whole
    if ($other > 0) return ['UNREPAIRABLE', $lines];
    if ($rows === 0) return ['NOT_RUN', $lines];
    return [$missing === 0 ? 'WHOLE' : 'REPAIRABLE', $lines];
}

/**
 * 093's own statements again, in ONE transaction: what exists is left as it is (a CREATE … IF NOT EXISTS of an object
 * already there changes nothing; "duplicate column" is the runner's own safe error for the column), what is missing is
 * made, and the self-check row is written unless it is there. Read back inside the transaction: anything but WHOLE
 * rolls everything back. BEGIN is inside the try, and ROLLBACK runs only once BEGIN has taken the write lock (review
 * R5). Whether the self-check row is there is read only once BEGIN holds that lock (review 2, N2): a run that committed
 * while this one waited — another wrapper's PHP left running by a dropped session — is then seen, and its row is not
 * written again. Returns [exit code, lines]; prints COMMITTED the moment COMMIT returns, for the wrapper's last line.
 */
function repair(PDO $p, array $stmts, array $ref): array
{
    $ran = 0; $kept = 0; $began = false;
    try {
        $p->exec('BEGIN IMMEDIATE'); $began = true;
        // read under the write lock, never before it (review 2, N2): a row another run committed while this one waited
        // at BEGIN is seen here, and writing it again would fail and roll back a repair of a book that is whole
        $hasSc = (int)$p->query("SELECT count(*) FROM sqlite_master WHERE type = 'table' AND name = '_schema_checks'")
                ->fetchColumn() === 1
            && (int)$p->query("SELECT count(*) FROM _schema_checks WHERE migration = '" . MIG . "'")->fetchColumn() === 1;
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
        [$v2] = standing($p, $ref);
        if ($v2 !== 'WHOLE') throw new RuntimeException('read back inside the transaction: ' . $v2);
        $p->exec('COMMIT');
        out('COMMITTED');
    } catch (Throwable $e) {
        if (!$began) {
            return [1, ['  it could not take the book\'s write lock (another process held it for more than 15 seconds):'
                . ' nothing was changed']];
        }
        // a failed statement may have ended the transaction already; then there is nothing left to roll back
        try { $p->exec('ROLLBACK'); } catch (Throwable $r) { }
        return [1, ['  ' . $e->getMessage() . ' — everything was rolled back: the book is as it was']];
    }
    return [0, ["  093's statements: $ran run without error (a CREATE … IF NOT EXISTS of an object already there changes"
        . " nothing), $kept refused or skipped as already in place (the column, or the self-check row), left as they were;"
        . ' committed']];
}

// ── the run: the arguments, the reference, then the one mode asked for
$mode = (string)(getenv('DN_R093_MODE') ?: '');
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
if (!in_array($mode, ['status', 'backup', 'repair'], true)) fail('unknown mode', 2);
if ($root === '' || !is_file("$root/lib/MigrationRunner.php")) fail('no installed plugin at the given folder');
$file = "$root/migrations/" . MIG;
if (!is_file($file)) fail('the installed plugin has no ' . MIG);
if (!is_file("$root/migrations/" . M017)) fail('the installed plugin has no ' . M017);
if (!is_file("$data/plugin.sqlite3")) fail('no book in the data folder');
require_once "$root/lib/MigrationRunner.php";
$md5 = md5_file($file);
if (!is_string($md5) || strlen($md5) !== 32) fail('the installed ' . MIG . ' could not be read');
$stmts = MigrationRunner::splitStatements((string)file_get_contents($file));
try {
    $ref = reference($root, $stmts, $md5);
} catch (Throwable $e) {
    fail('the installed 017 and 093 do not build on an empty database: the repair cannot judge anything');
}
$p = open_book($data);

if ($mode === 'status') {
    [$v, $lines] = standing($p, $ref);
    foreach ($lines as $l) out('  ' . $l);
    out('VERDICT ' . $v);
    exit(0);
}

if ($mode === 'backup') {
    // the room first (review R6): the copy lands on the filesystem the live book writes to
    $book = "$data/plugin.sqlite3";
    clearstatcache();
    $size = (int)filesize($book) + (is_file("$book-wal") ? (int)filesize("$book-wal") : 0);
    $need = 2 * $size + 64 * 1024 * 1024;
    $free = @disk_free_space($data);
    if ($free === false) fail('the free space in the data folder could not be read: no backup was made');
    if ($free < $need) {
        fail('the data folder has ' . sprintf('%.0f', $free) . " bytes free, and a backup needs $need: twice the book's size"
            . " ($size bytes, with its write-ahead log) plus 64 MiB, so the book can still grow beside its copy. No backup"
            . ' was made');
    }
    $copy = "$data/repair-093-before-" . gmdate('Ymd\THis\Z') . '.sqlite3';
    if (file_exists($copy)) fail('a backup of this second already exists: no backup was made');
    $why = '';
    try { $p->exec('VACUUM INTO ' . $p->quote($copy)); } catch (Throwable $e) { $why = 'the copy (VACUUM INTO) failed'; }
    if ($why === '') {
        try {
            $c = new PDO('sqlite:' . $copy);
            $c->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
            if ((string)$c->query('PRAGMA integrity_check')->fetchColumn() !== 'ok') $why = 'the copy does not read ok';
        } catch (Throwable $e) { $why = 'the copy could not be read back'; }
        $c = null;
    }
    if ($why !== '') {   // a copy it could not verify is removed, with anything it left beside it (review R5)
        $left = [];
        foreach ([$copy, "$copy-wal", "$copy-shm", "$copy-journal"] as $f) {
            if (file_exists($f) && !@unlink($f)) $left[] = basename($f);
        }
        if ($left === []) fail("$why: what it left was removed, so no backup was made");
        out('LEFT ' . implode(' ', $left));
        fail("$why, and what it left could not be removed: " . implode(', ', $left) . ', in the plugin\'s data folder');
    }
    @chmod($copy, 0600);
    out('  the backup: ' . basename($copy) . ' in the plugin\'s data folder, ' . filesize($copy) . ' bytes, integrity ok');
    out('BACKUP ' . basename($copy));
    exit(0);
}

// repair: read again here, and only REPAIRABLE is repaired
[$v, $lines] = standing($p, $ref);
foreach ($lines as $l) out('  ' . $l);
if ($v !== 'REPAIRABLE') { out('VERDICT ' . $v); fail('nothing was changed: the repair runs only on REPAIRABLE'); }
[$rc, $said] = repair($p, $stmts, $ref);
foreach ($said as $l) out($l);
if ($rc !== 0) { out('VERDICT ' . $v); exit($rc); }
[$v3, $lines3] = standing(open_book($data), $ref);
foreach ($lines3 as $l) out('  read back: ' . $l);
out('VERDICT ' . $v3);
exit($v3 === 'WHOLE' ? 0 : 1);
