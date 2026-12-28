<?php
// 5.18.109's rehearsal: its read-only PHP readers (wip/derive-5.18.109/rehearsal/MAP-seed.md §4) — what only a code root's
// own classes can read, kept apart from rh109-seed.php so that every seed op still keeps first, and apart from rh109q.py,
// which reads without running PHP. Each mode reads through a GIVEN code root, on a COPY in the rehearsal's own folder —
// never the live book, never the live data folder: the folder must hold the rehearsal's marker file .rh109-copy, which
// the harness writes when it makes the copy (a SQLite backup of the book, kyc_config.json and config.json beside it).
// h12proof writes, and only in an empty folder of its own (the marker alone in it), which it builds and leaves for the
// harness to remove — TMPDIR set to it, for itself and the repair it runs, so nothing of it stands under /tmp (round 3);
// sentences writes nothing. One line of key=value words: counts, ids, fixed codes and sha256 prefixes —
// never a name, a phone, a text, an amount or a value. Exit 2: refused before anything was read; 3: unread:<why>.
//
//   php rh109-read.php fu ROOT COPY [MAXAGE]
//       F16 (RD14; root docs/80 §FW.5.2 N-FW5): the threads fu_add planted (sales, 2567001090NN, a row carrying the
//       RH109SECRET- mark) as ROOT's follow-up run judges their text — cron/followup_run.php's own call, read from Git:
//       FollowUpPolicy::threadText($thread, FeeProducts::fullOn($config, $dir), $config, StaffJobsGate::applies($config,
//       $dir)) (3767406's takes three arguments: its fourth is passed where ROOT's takes four), the thread the last 60 rows
//       as ConversationService::getMessages reads them, then EmailReplyPolicy::scanForEscalation — the gate that closes a
//       follow-up "escalated". fu=read threads= esc= due= outwin=<threads whose customer's last message lies beyond
//       followup_max_age_hours, which followup_scan never opens> ug= own= arity=. fu_add plants on a copy alone (the
//       seed refuses elsewhere, fuadd:notcopy), so this reader and the plant meet only there. Expected on S0's copy
//       with fu_add's three threads beyond the window: through the pin, threads=3 esc=0 due=3 outwin=3 ug=1 own=0
//       arity=4; through 3767406, threads=3 esc=3 due=0 outwin=3 ug=1 own=0 arity=3 (due counts the threads the text
//       rule lets through, whatever the window — outwin says the scan would never open them). MAXAGE (round 3): the
//       hours outwin judges by — rehearse.sh's FUMAX109, rh109q.py fumax's reading of followup_max_age_hours as the four jobs
//       read it (the INSTALLED root's data/config.json first, which ROOT's — a Git tree's — is not); '-' or absent: ROOT's
//       own read through PluginConfig on COPY, the scan's default from ROOT's text (round 4). Printed last as max_h= in
//       this layer's one form for hours (below), so the two can be compared; fu=unread(hours), exit 3, where it has none
//   php rh109-read.php wbshow ROOT COPY
//       ROOT's tools/sales_followup.php show on COPY (DN_DATA_DIR, DN_VAULT_FILE and TMPDIR the copy's, as the script's
//       qf_tool runs it), its Part E, V and U lines classed: show=read rc= ec= wb= cs= (on, off, other, or - where the
//       tool prints no such line: 5.18.108's) lines=
//   php rh109-read.php sentences PIN
//       the pin's own sentences, from its classes (KitTaxNote::DEFAULT_NOTE, ConnectionQuote::DEFAULT_TAX_LINE,
//       QuoteTaxLine::TEXT and ::LEGACY, KitTaxNote::LEGACY, ConnectionQuote::LEGACY_TAX_LINE), by sha256 prefix only:
//       sentences=read fw= text= legacy0= old=<n>:<sha> — the line rh109q.py sentences109 prints from their text
//   php rh109-read.php h12proof PIN REPAIRPHP DIR stray|trigger
//       H12's proof, before H12 is built (MAP-rehearse §3.3; the engineering decision: "accepted only after its in-memory
//       proof"), the repair harness's way (a book made by the pin's own runner): PIN's MigrationRunner over every pin
//       migration but 093, on a database IN MEMORY, each OK; then the plant — stray: a TABLE named as 093's last index
//       (idx_wph_conv); trigger: rh109-seed's p093trg — then 093 alone through the same runner. Asserted, each its own word:
//       the runner's own PARTIAL for 093 (one result, partial, 7 ok, 1 skipped), its error the expected one and NOT one the
//       runner's safe list swallows (the list ported from run(), asserted against the pin's own text), 093 recorded at its
//       file's md5 as the ledger's last row, its _schema_checks row (stray: 6 of 6, the stray table counted by name;
//       trigger: missing), migration.log's one PARTIAL line; then the book copied to DIR (VACUUM INTO) and read by the
//       repair's own standing() (REPAIRPHP — scripts/repair-093.php — run as its wrapper runs it: php -- PIN BOOK <
//       repair-093.php, DN_R093_MODE=status): stray with the table kept UNREPAIRABLE (H12's .part093keep109), the plant
//       taken away REPAIRABLE; trigger with the trigger kept a repair that rolls back, the book unchanged (F17b), the
//       trigger taken away REPAIRABLE; and the repair run on the taken-away copy reads WHOLE. h12=ok … or h12=bad(<step>).
//       Never run against the live book: everything is in memory or in DIR.
// HOURS (round 4, one form in every reader of this layer — rh109q.py's hours_word, the seed's max_age_h through sd109): a
// whole number as an integer; any other as the shortest decimal that reads back as the same double (json_encode under
// serialize_precision -1, the form Python's repr gives); 1e9 hours or more, or a fraction with no plain decimal form, is
// refused (exit 3), never printed another way. The scan's default, where neither MAXAGE nor the files give one, is read from
// ROOT's cron/followup_scan.php by rh109q.py fumax's own pattern — never typed here.
// PHP 7.4 syntax.
declare(strict_types=1);
ini_set('display_errors', 'stderr');
ini_set('serialize_precision', '-1');

/** The hours as this layer prints them, or null where they have no such form (round 4; rh109q.py hours_word's rule). */
function rh109_hword(float $h): ?string
{
    if (!($h > 0) || !($h < 1e9)) return null;
    if ($h == floor($h)) return (string)(int)$h;
    $j = (string)json_encode($h);
    return preg_match('/^[0-9]+\.[0-9]+$/', $j) === 1 ? $j : null;
}

const RH109_RANGE = '2567001090';
const RH109_MARK = 'RH109SECRET-';
const RH109_F093 = '093_price_hi_lead_ask.sql';
const RH109_TRG_SQL = "CREATE TRIGGER rh109_p093 BEFORE INSERT ON _schema_checks WHEN NEW.migration = '093_price_hi_lead_ask.sql' BEGIN SELECT RAISE(ABORT, 'rh109 planted partial'); END";
const RH109_STRAY_SQL = 'CREATE TABLE idx_wph_conv (rh109 INTEGER)';
const RH109_GETMSG = 'SELECT * FROM (
                SELECT * FROM wa_messages WHERE conversation_id = ?
                ORDER BY sent_at DESC, id DESC LIMIT ? OFFSET ?
             ) sub ORDER BY sent_at ASC, id ASC';   // ConversationService::getMessages' statement, its text as the pin has it

function rh109_out(string $s, int $rc = 0): void { echo $s, "\n"; exit($rc); }
function rh109_no(string $why): void { fwrite(STDERR, 'refusing: ' . $why . "\n"); exit(2); }
function rh109_dir(string $v): bool { return $v !== '' && $v[0] === '/' && strpos($v . '/', '/../') === false && is_dir($v); }
function rh109_s16(string $t): string { return substr(hash('sha256', $t), 0, 16); }

/** A copy of the rehearsal's: an absolute folder, not a server path, holding the marker the harness writes when it copies. */
function rh109_copy(string $d): string
{
    $d = rtrim($d, '/');
    if (!rh109_dir($d) || preg_match('#/data/ucrm/|/opt/dishnet/|/root/dnb-#', $d . '/') === 1) rh109_no('the copy is not a folder of the rehearsal\'s');
    if (!is_file($d . '/.rh109-copy')) rh109_no('the folder holds no .rh109-copy marker: this reader reads a copy only, never the live data folder');
    return $d;
}

/** A code root: an absolute folder with the plugin's lib/, not a server path. */
function rh109_root(string $r, array $libs): string
{
    $r = rtrim($r, '/');
    if (!rh109_dir($r) || preg_match('#/data/ucrm/|/opt/dishnet/|/root/dnb-#', $r . '/') === 1) rh109_no('the code root is not a folder of the rehearsal\'s');
    foreach ($libs as $l) if (!is_file($r . '/lib/' . $l . '.php')) rh109_no('the code root holds no lib/' . $l . '.php');
    return $r;
}

foreach (['/data/ucrm', '/opt/dishnet', '/var/run/docker.sock', '/run/docker.sock'] as $f) {
    if (file_exists($f) || is_link($f)) rh109_no($f . ' exists — this looks like the server, and this reader never runs there');
}
$mode = (string)($argv[1] ?? '');
$a = array_slice($argv, 2);
date_default_timezone_set('UTC');
@ini_set('error_log', '/dev/null');

try {
    if ($mode === 'fu' && (count($a) === 2 || count($a) === 3)) {
        // ── F16: the planted threads as ROOT's follow-up run reads their text ──
        $root = rh109_root((string)$a[0], ['PluginConfig', 'FollowUpPolicy', 'EmailReplyPolicy', 'StaffJobsGate', 'FeeProducts']);
        $copy = rh109_copy((string)$a[1]);
        if (!is_file($copy . '/plugin.sqlite3')) rh109_no('no book in the copy');
        foreach (['bootstrap_data', 'timezone', 'PluginConfig', 'EmailReplyPolicy', 'StaffJobsGate', 'FeeProducts', 'FollowUpPolicy'] as $l) {
            if (is_file($root . '/lib/' . $l . '.php')) require_once $root . '/lib/' . $l . '.php';
        }
        date_default_timezone_set('UTC');
        $cfg = PluginConfig::read($root, $copy);
        $ug = StaffJobsGate::applies($cfg, $copy);
        $own = FeeProducts::fullOn($cfg, $copy);
        $arity = (new ReflectionMethod('FollowUpPolicy', 'threadText'))->getNumberOfParameters();
        $given = count($a) === 3 ? (string)$a[2] : '-';
        if ($given !== '-') {   // the jobs' own max age, read by rh109q.py fumax (FUMAX109)
            if (preg_match('/^[0-9]+(?:\.[0-9]+)?$/', $given) !== 1 || !((float)$given > 0)) rh109_no('MAXAGE is a positive number of hours, or -');
            $maxAge = (float)$given;
        } else {   // ROOT's own read on COPY; the scan's default from ROOT's text (round 4: never typed here)
            $sc = @file_get_contents($root . '/cron/followup_scan.php');
            if (!is_string($sc) || preg_match_all('/\$config\[\'followup_max_age_hours\'\] \?\? ([0-9]+(?:\.[0-9]+)?)\)/', $sc, $dm) < 1 || count(array_unique($dm[1])) !== 1) {
                rh109_no("ROOT's cron/followup_scan.php gives no one default for followup_max_age_hours");
            }
            $maxAge = (float)($cfg['followup_max_age_hours'] ?? (float)$dm[1][0]);   // as the scan: (float)(… ?? <default>)
        }
        $hword = rh109_hword($maxAge);
        if ($hword === null) rh109_out('fu=unread(hours)', 3);
        $p = new PDO('sqlite:' . $copy . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                                                                        PDO::SQLITE_ATTR_OPEN_FLAGS => PDO::SQLITE_OPEN_READONLY]);
        $p->exec('PRAGMA query_only = ON');
        $convs = $p->query("SELECT id, last_customer_at FROM wa_conversations WHERE channel = 'sales' AND phone GLOB '" . RH109_RANGE . "[0-9][0-9]' ORDER BY id")->fetchAll();
        $q = $p->prepare(RH109_GETMSG);
        $n = 0; $esc = 0; $due = 0; $out = 0;
        $floor = time() - (int)($maxAge * 3600);
        foreach ($convs as $c) {
            $q->execute([(int)$c['id'], 60, 0]);
            $msgs = $q->fetchAll();
            $marked = false; $in = false; $as = false;
            foreach ($msgs as $m) {
                if (strpos((string)($m['body'] ?? ''), RH109_MARK) !== false) $marked = true;
                if (($m['direction'] ?? '') === 'in') $in = true;
                if (($m['direction'] ?? '') === 'out' && ($m['role'] ?? '') === 'assistant') $as = true;
            }
            if (!$marked || !$in || !$as) continue;
            $n++;
            $text = $arity >= 4 ? FollowUpPolicy::threadText($msgs, $own, $cfg, $ug) : FollowUpPolicy::threadText($msgs, $own, $cfg);
            if (EmailReplyPolicy::scanForEscalation($text)['escalate']) $esc++; else $due++;
            $lc = (string)($c['last_customer_at'] ?? '');
            if ($lc !== '' && strtotime($lc . ' UTC') < $floor) $out++;
        }
        rh109_out('fu=read threads=' . $n . ' esc=' . $esc . ' due=' . $due . ' outwin=' . $out . ' ug=' . ($ug ? 1 : 0) . ' own=' . ($own ? 1 : 0) . ' arity=' . $arity
                  . ' max_h=' . $hword);
    }

    if ($mode === 'wbshow' && count($a) === 2) {
        // ── ROOT's switch tool's show on the copy: Part E, V and U's lines, classed ──
        $root = rh109_root((string)$a[0], ['PluginConfig']);
        $copy = rh109_copy((string)$a[1]);
        if (!is_file($root . '/tools/sales_followup.php')) rh109_no('the code root holds no tools/sales_followup.php');
        $env = ['DN_DATA_DIR' => $copy, 'DN_VAULT_FILE' => $copy . '/vault.json', 'TMPDIR' => $copy];
        foreach (['PATH', 'LD_PRELOAD', 'RH104_CLOCK_FILE', 'HOME'] as $e) { $v = getenv($e); if (is_string($v) && $v !== '') $env[$e] = $v; }
        $pr = proc_open([PHP_BINARY, '-d', 'log_errors=0', '-d', 'opcache.enable_cli=0', $root . '/tools/sales_followup.php', 'show'],
                        [0 => ['file', '/dev/null', 'r'], 1 => ['pipe', 'w'], 2 => ['pipe', 'w']], $pipes, $copy, $env);
        if (!is_resource($pr)) rh109_out('show=unread(no-process)', 3);
        $o = (string)stream_get_contents($pipes[1]);
        stream_get_contents($pipes[2]);
        fclose($pipes[1]);
        fclose($pipes[2]);
        $rc = proc_close($pr);
        $w = ['existing_customer_enabled' => '-', 'winback_ended_enabled' => '-', 'customer_standing_enabled' => '-'];
        $lines = 0;
        foreach (explode("\n", $o) as $l) {
            if (preg_match('/^  [^:]* \((existing_customer_enabled|winback_ended_enabled|customer_standing_enabled)\): (.*)$/', $l, $m) !== 1) continue;
            $lines++;
            $word = trim(explode(';', $m[2], 2)[0]);
            $w[$m[1]] = in_array($word, ['on', 'off'], true) ? $word : 'other';
        }
        rh109_out('show=read rc=' . $rc . ' ec=' . $w['existing_customer_enabled'] . ' wb=' . $w['winback_ended_enabled'] . ' cs=' . $w['customer_standing_enabled'] . ' lines=' . $lines);
    }

    if ($mode === 'sentences' && count($a) === 1) {
        // ── the pin's sentences from its own classes, by sha256 prefix (rh109q.py sentences109 reads their text) ──
        $pin = rh109_root((string)$a[0], ['QuoteTaxLine', 'KitTaxNote', 'ConnectionQuote']);
        foreach (['QuoteTaxLine', 'KitTaxNote', 'ConnectionQuote'] as $c) require_once $pin . '/lib/' . $c . '.php';
        if (KitTaxNote::DEFAULT_NOTE !== ConnectionQuote::DEFAULT_TAX_LINE) rh109_out('sentences=unread(defaults-differ)', 3);
        $old = array_values(array_merge(KitTaxNote::LEGACY, QuoteTaxLine::LEGACY, [ConnectionQuote::LEGACY_TAX_LINE]));
        rh109_out('sentences=read fw=' . rh109_s16(KitTaxNote::DEFAULT_NOTE) . ' text=' . rh109_s16(QuoteTaxLine::TEXT) . ' legacy0=' . rh109_s16(QuoteTaxLine::LEGACY[0])
                  . ' old=' . count($old) . ':' . rh109_s16(implode("\n", $old)));
    }

    if ($mode === 'h12proof' && count($a) === 4) {
        // ── H12's proof, in memory, the repair harness's way (a book made by the pin's own runner) ──
        $pin = rh109_root((string)$a[0], ['MigrationRunner']);
        $rphp = (string)$a[1];
        $dir = rtrim((string)$a[2], '/');
        $shape = (string)$a[3];
        if (!in_array($shape, ['stray', 'trigger'], true)) rh109_no('the shape is stray or trigger');
        if (!is_file($rphp) || basename($rphp) !== 'repair-093.php') rh109_no('REPAIRPHP is scripts/repair-093.php');
        if (!rh109_dir($dir) || preg_match('#/data/ucrm/|/opt/dishnet/|/root/dnb-#', $dir . '/') === 1) rh109_no('DIR is not a folder of the rehearsal\'s');
        $there = array_values(array_diff(scandir($dir) ?: [], ['.', '..']));
        if ($there !== ['.rh109-copy']) rh109_no('DIR must hold the .rh109-copy marker and nothing else');
        putenv('TMPDIR=' . $dir);   // round 3: not even SQLite's own temporary files (VACUUM INTO, sorts) under /tmp — DIR is the harness's to remove
        $f093 = $pin . '/migrations/' . RH109_F093;
        if (!is_file($f093)) rh109_no('the pin holds no ' . RH109_F093);
        require_once $pin . '/lib/MigrationRunner.php';
        $bad = function (string $step): void { rh109_out('h12=bad(' . $step . ')', 1); };

        // the runner's safe list, ported from run() — and asserted to stand in the pin's own text, so that the port is its copy
        $src = (string)file_get_contents($pin . '/lib/MigrationRunner.php');
        foreach (["stripos(\$err, 'already exists')     !== false", "stripos(\$err, 'duplicate column')   !== false",
                  "stripos(\$err, 'UNIQUE constraint')   !== false", "stripos(\$err, 'NOT NULL constraint')  !== false",
                  "(stripos(\$err, 'no such column') !== false && stripos(\$single, 'CREATE') !== false)",
                  "(stripos(\$err, 'no such table')  !== false && stripos(\$single, 'INDEX')  !== false)"] as $needle) {
            if (substr_count($src, $needle) !== 1) $bad('safelist-not-the-pins');
        }
        $safe = function (string $err, string $single): bool {
            return stripos($err, 'already exists') !== false || stripos($err, 'duplicate column') !== false || stripos($err, 'UNIQUE constraint') !== false
                || stripos($err, 'NOT NULL constraint') !== false || (stripos($err, 'no such column') !== false && stripos($single, 'CREATE') !== false)
                || (stripos($err, 'no such table') !== false && stripos($single, 'INDEX') !== false);
        };

        // 1. every pin migration but 093, through the pin's runner, on a database in memory: each OK
        $mdir = $dir . '/m';
        if (!@mkdir($mdir, 0700)) $bad('mkdir');
        $files = glob($pin . '/migrations/*.sql') ?: [];
        foreach ($files as $f) if (basename($f) !== RH109_F093 && !@copy($f, $mdir . '/' . basename($f))) $bad('copy');
        $log = $dir . '/migration.log';
        $p = new PDO('sqlite::memory:', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
        $r1 = (new MigrationRunner($p, $mdir, $log))->run();
        if (count($r1) !== count($files) - 1) $bad('pass1-count');
        foreach ($r1 as $x) if (($x['status'] ?? '') !== 'ok') $bad('pass1-' . (string)($x['status'] ?? '?'));

        // 2. the plant, then 093 alone through the same runner
        $p->exec($shape === 'stray' ? RH109_STRAY_SQL : RH109_TRG_SQL);
        if (!@copy($f093, $mdir . '/' . RH109_F093)) $bad('copy093');
        $stmts = MigrationRunner::splitStatements((string)file_get_contents($f093));
        $r2 = (new MigrationRunner($p, $mdir, $log))->run();
        if (count($r2) !== 1 || ($r2[0]['file'] ?? '') !== RH109_F093) $bad('pass2-count');
        if (($r2[0]['status'] ?? '') !== 'partial') $bad('pass2-' . (string)($r2[0]['status'] ?? '?'));
        $errs = (array)($r2[0]['errors'] ?? []);
        if ((int)($r2[0]['ok'] ?? -1) !== count($stmts) - 1 || count($errs) !== 1) $bad('pass2-ok');
        $want = $shape === 'stray' ? 'there is already a table named idx_wph_conv' : 'rh109 planted partial';
        $e0 = (string)$errs[0];
        if (stripos($e0, $want) === false) $bad('cause');
        $single = '';
        foreach ($stmts as $st) if (strpos($e0, substr($st, 0, 80)) === 0) $single = $st;
        if ($single === '' || $safe($e0, $single)) $bad('safe');

        // 3. the ledger, the self-check row and the log line, as the runner left them
        $one = function (string $q, array $b = []) use ($p) { $st = $p->prepare($q); $st->execute($b); return $st->fetchColumn(); };
        if ((int)$one('SELECT COUNT(*) FROM _migrations WHERE filename = ?', [RH109_F093]) !== 1) $bad('ledger');
        if ((string)$one('SELECT checksum FROM _migrations WHERE filename = ?', [RH109_F093]) !== md5((string)file_get_contents($f093))) $bad('md5');
        if ((string)$one('SELECT filename FROM _migrations ORDER BY id DESC LIMIT 1') !== RH109_F093) $bad('last');
        $sc = $p->query("SELECT expected, found FROM _schema_checks WHERE migration = '" . RH109_F093 . "'")->fetch(PDO::FETCH_NUM);
        $scw = is_array($sc) ? (int)$sc[1] . '/' . (int)$sc[0] : 'missing';
        if ($scw !== ($shape === 'stray' ? '6/6' : 'missing')) $bad('sc-' . $scw);
        $lt = (string)@file_get_contents($log);
        if (substr_count($lt, 'PARTIAL: ' . RH109_F093 . ' — ' . (count($stmts) - 1) . ' ok, 1 skipped: ') !== 1 || substr_count($lt, 'OK: ' . RH109_F093) !== 0) $bad('logline');

        // 4. the repair's own standing(), as its wrapper runs it, on copies in DIR (VACUUM INTO)
        $copyTo = function (string $name) use ($p, $dir, $bad): string {
            $d = $dir . '/' . $name;
            if (!@mkdir($d, 0700)) $bad('mkdir-' . $name);
            $p->exec('VACUUM INTO ' . $p->quote($d . '/plugin.sqlite3'));
            return $d;
        };
        $repair = function (string $mode, string $book) use ($pin, $rphp): array {
            $env = ['DN_R093_MODE' => $mode, 'TMPDIR' => $book];   // round 3: the repair's own temporary files beside its book, never under /tmp
            foreach (['PATH', 'LD_PRELOAD', 'RH104_CLOCK_FILE'] as $e) { $v = getenv($e); if (is_string($v) && $v !== '') $env[$e] = $v; }
            $pr = proc_open([PHP_BINARY, '-d', 'display_errors=stderr', '-d', 'log_errors=0', '--', $pin, $book],
                            [0 => ['file', $rphp, 'r'], 1 => ['pipe', 'w'], 2 => ['pipe', 'w']], $pipes, $book, $env);
            if (!is_resource($pr)) return [-1, '?'];
            $o = (string)stream_get_contents($pipes[1]);
            stream_get_contents($pipes[2]);
            fclose($pipes[1]);
            fclose($pipes[2]);
            $rc = proc_close($pr);
            $v = preg_match_all('/^VERDICT ([A-Z_]+)$/m', $o, $m) ? end($m[1]) : '?';
            return [$rc, (string)$v];
        };
        $dig = function (string $book): string {
            $q = new PDO('sqlite:' . $book . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
            $h = hash_init('sha256');
            foreach ($q->query("SELECT type, name, tbl_name, sql FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name")->fetchAll(PDO::FETCH_NUM) as $o) {
                hash_update($h, json_encode($o) . "\n");
                if ($o[0] === 'table') foreach ($q->query('SELECT * FROM "' . str_replace('"', '""', (string)$o[1]) . '"')->fetchAll(PDO::FETCH_NUM) as $r) hash_update($h, json_encode($r) . "\n");
            }
            return substr(hash_final($h), 0, 16);
        };
        $keepWord = '-'; $keptRepair = '-';
        if ($shape === 'stray') {
            [$rc, $v] = $repair('status', $copyTo('keep'));
            if ($rc !== 0 || $v !== 'UNREPAIRABLE') $bad('keep-' . $v);   // H12's .part093keep109: the stray table stays, another shape
            $keepWord = $v;
            $p->exec('DROP TABLE idx_wph_conv');
        } else {
            $k = $copyTo('trgkept');
            [$rc, $v] = $repair('status', $k);
            if ($rc !== 0 || $v !== 'REPAIRABLE') $bad('trgkept-status-' . $v);   // standing() reads no trigger of another name
            $d0 = $dig($k);
            [$rc, $v] = $repair('repair', $k);
            if ($rc === 0 || $dig($k) !== $d0) $bad('trgkept-repair');   // F17b: the INSERT aborts, the repair rolls back, the book unchanged
            $keptRepair = 'rolledback';
            $p->exec('DROP TRIGGER rh109_p093');
        }
        $objs = (int)$p->query("SELECT COUNT(*) FROM sqlite_master WHERE name IN ('wa_price_hi','idx_wph_anchor','idx_wph_due','idx_wph_conv','wph_phone_erase_only')")->fetchColumn();
        if ($objs !== ($shape === 'stray' ? 4 : 5)) $bad('objects-' . $objs);
        $b = $copyTo('book');
        [$rc, $v] = $repair('status', $b);
        if ($rc !== 0 || $v !== 'REPAIRABLE') $bad('standing-' . $v);
        [$rc2, $v2] = $repair('repair', $b);
        if ($rc2 !== 0 || $v2 !== 'WHOLE') $bad('repair-' . $v2);
        rh109_out('h12=ok shape=' . $shape . ' pass1=' . count($r1) . ' partial=1 ok=' . (count($stmts) - 1) . ' skipped=1 safe=no sc=' . $scw . ' objects=' . $objs . '/5'
                  . ' keep=' . $keepWord . ' kept_repair=' . $keptRepair . ' standing=REPAIRABLE repair=WHOLE');
    }
} catch (Throwable $e) {
    rh109_out($mode . '=unread(' . get_class($e) . ')', 3);
}
fwrite(STDERR, "unknown: a mode this reader does not know, or its arguments\n");
exit(2);
