<?php
declare(strict_types=1);
/**
 * part-e-readings.php — the production values 5.18.108 needs before it is built: Part E (root
 * wip/design-5.18.107/77-…-5-18-108-draft.md §Y.9: N-E1 to N-E4), Parts V and U (§Z.1.5, §Z.2.4: N-V1 to N-V3,
 * N-U1), and Parts H, S, N and L (§N, sections N-HL1 to N-HL12). READ ONLY. Run by scripts/part-e-readings.sh inside
 * the plugin's container, as the book's owner, with the plugin's root and data directory as its two arguments.
 *
 * What it reads, and nothing else:
 *   - uCRM, through the plugin's own client (GET only): every service's status code, and every client's clientType and
 *     isLead;
 *   - the plugin's book (plugin.sqlite3), opened read-only: the channel registry's roles and hand-over settings, the
 *     conversation states, inbound message counts, and win-back's own traces (its claims, ledger rows and stored
 *     messages), as counts by day;
 *   - the plugin's settings (PluginConfig::read, which writes nothing) and the book's own settings row, for named keys;
 *     a phone, URL or secret key is printed only as set/empty/absent, and the custom text only as its length and sha256;
 *   - ai_platform.log, for the worker's "identified customer, N live service(s)" lines;
 *   - for Parts H, S, N and L: uCRM's organizations, custom attributes and webhook endpoints (ids, keys, yes/no); the
 *     webhook log, heartbeat.log, uCRM's plugin log and master's lock, as counts, gaps and ages in seconds;
 *   - for Part QF (root wip/design-5.18.107/78-…-5-18-108-draft.md §QF.10.3, N-QF1 to N-QF12): uCRM's products, service
 *     plans, quotations of the last 60 days and invoices of the last 62 days (names, ids, prices, counts per amount — never
 *     a client, a contact or a service's own name); the uCRM catalogue's records in the book; the settings as set/absent
 *     or length and sha256 prefix; ai_platform.log's connection-quotation lines; and the customer messages after a placed
 *     quotation, run through the YES and payment grammars of §QF.6.4 and §QF.6.11 in memory, printed only as counts.
 *   - for N-QF13 (§QF.11 QF-O15, §QF.12): every service plan's isActive, archived, organizationId and public flags as uCRM
 *     returns them; the surcharges defined; and the surcharges on each billing Residential and Lite service, as counts
 *     per surcharge and amount (a service's own surcharge label is compared with the surcharge's name, never printed).
 * Every uCRM request goes through GetOnlyCrm, which allows GET on the paths it names and refuses anything else.
 *
 * What it prints: counts, status codes, setting values, dates, and per status code ONE example client id, service id and
 * service-plan name, so that the owner can open that client in uCRM and read the word shown beside that service. Never a
 * name, a phone number, an e-mail, an address, a service's own name (staff may type a customer's name there) or a key.
 *
 * Exit: 0 done; 3 uCRM could not be read, or only in part, or a section of the book could not be (the rest is still
 *       printed); 2 bad arguments.
 */

if (PHP_SAPI !== 'cli') exit(2);
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
if ($root === '' || $data === '' || !is_file($root . '/lib/CrmApiClient.php') || !is_file($root . '/lib/PluginConfig.php')) {
    fwrite(STDERR, "part-e-readings: give the plugin's root and its data directory\n");
    exit(2);
}

$rc = 0;
$partial = false;
$emptyLists = 0;   // uCRM lists that answered empty on page 1 (pages()): INCONCLUSIVE
$bookMissed = 0;
function line(string $s = ''): void { echo $s, "\n"; }
function head(string $s): void { line(); line('== ' . $s . ' =='); }

require_once $root . '/lib/PluginConfig.php';
require_once $root . '/lib/CrmApiClient.php';
$config = PluginConfig::read($root, $data);

/** The plugin's uCRM client, held to GET on the paths this reader names; anything else is refused and counted. */
final class GetOnlyCrm
{
    private const PATHS = '#^(clients/services/[0-9]+/service-surcharges|clients/services|clients|organizations|custom-attributes|webhooks/endpoints|products|service-plans|invoices|quotes|surcharges)(\?|$)#';
    public int $gets = 0;
    public int $refused = 0;
    private $c;
    public function __construct($c) { $this->c = $c; }
    public function isConfigured(): bool { return $this->c->isConfigured(); }
    public function withTimeouts(int $a, int $b): self { $this->c = $this->c->withTimeouts($a, $b); return $this; }
    public function get(string $path) { if (!preg_match(self::PATHS, $path)) { $this->refused++; return null; } $this->gets++; return $this->c->get($path); }
    public function getLastError(): array { return $this->c->getLastError(); }
    public function __call($m, $a) { $this->refused++; throw new LogicException('this reader only reads: ' . $m . ' refused'); }
}

// ── N-E1 and N-E4: uCRM ─────────────────────────────────────────────────────────────────────────────────────────────

/** Every row of a uCRM list, page by page. Returns [rows, note]; rows is null when uCRM answered nothing. */
function pages(GetOnlyCrm $crm, string $path, int $size = 500, int $maxPages = 400): array
{
    $all = []; $seen = [];
    for ($i = 0; $i < $maxPages; $i++) {
        $sep  = strpos($path, '?') === false ? '?' : '&';
        $rows = $crm->get($path . $sep . 'limit=' . $size . '&offset=' . ($i * $size));
        if ($rows === null) {
            $e = $crm->getLastError();
            $why = isset($e['http_code']) ? 'HTTP ' . (int)$e['http_code'] : (isset($e['curl_error']) ? 'no connection' : 'no answer');
            return [$i === 0 ? null : $all, 'uCRM stopped answering on page ' . ($i + 1) . ' (' . $why . ')'];
        }
        // An empty page ends the list. It was tested after the list check, where range(0, -1) is [0, -1], so an empty
        // list read as "not a list" (root docs/80 §FW.5). An empty page after a full one is the list's end. An empty
        // page 1 is a reading of no rows that settles nothing ([] and {} decode alike): INCONCLUSIVE, said here and
        // counted for the run's end — never PARTIAL, and never a clean 0. A body that is not JSON has its own reason.
        if ($rows === []) {
            if ($i === 0) { $GLOBALS['emptyLists'] = ($GLOBALS['emptyLists'] ?? 0) + 1; line('  INCONCLUSIVE — uCRM answered an empty list for ' . $path . ' ([] and {} decode alike): read as no rows'); }
            return [$all, ''];
        }
        if (array_key_exists('raw', $rows) && count($rows) === 1 && !is_array($rows['raw'])) return [$i === 0 ? null : $all, 'uCRM answered something that is not JSON on page ' . ($i + 1)];
        if (array_keys($rows) !== range(0, count($rows) - 1)) return [$i === 0 ? null : $all, 'uCRM answered a JSON object, not a list, on page ' . ($i + 1)];
        $first = (int)($rows[0]['id'] ?? 0);
        if ($first > 0 && isset($seen[$first])) return [$all, 'uCRM repeated page 1: the offset is not honoured, so only the first ' . count($all) . ' rows were counted'];
        foreach ($rows as $r) { if (is_array($r)) { $all[] = $r; $id = (int)($r['id'] ?? 0); if ($id > 0) $seen[$id] = true; } }
        if (count($rows) < $size) return [$all, ''];
    }
    return [$all, 'stopped after ' . $maxPages . ' pages; the counts are partial'];
}

head('N-E1 — uCRM service status codes');
$crm = new GetOnlyCrm(CrmApiClient::fromUcrm($root, $config));
$crmOk = $crm->isConfigured();
$services = null; $clients = null;
if (!$crmOk) {
    line('  uCRM is not configured for the plugin: NOT READ');
    $rc = 3;
} else {
    $crm = $crm->withTimeouts(5, 60);
    [$services, $note] = pages($crm, 'clients/services');
    if ($services === null) {
        line('  uCRM could not be read: ' . $note . ' — NOT READ');
        $rc = 3;
    } else {
        if ($note !== '') { line('  NOTE: ' . $note); $partial = true; }
        $by = [];
        foreach ($services as $s) {
            $code = array_key_exists('status', $s) && is_numeric($s['status']) ? (string)(int)$s['status'] : 'none';
            $b = &$by[$code];
            $b['n'] = ($b['n'] ?? 0) + 1;
            $cid = (int)($s['clientId'] ?? 0);
            if ($cid > 0) $b['clients'][$cid] = true;
            $sid = (int)($s['id'] ?? 0);
            // The example: the lowest service id with this code, so a re-run names the same one.
            if ($sid > 0 && (!isset($b['ex']) || $sid < $b['ex']['sid'])) {
                $plan = trim((string)($s['servicePlanName'] ?? ''));
                $b['ex'] = ['sid' => $sid, 'cid' => $cid, 'plan' => $plan !== '' ? preg_replace('/[\x00-\x1F\x7F]/', '', mb_substr($plan, 0, 60)) : '-'];
            }
            unset($b);
        }
        ksort($by, SORT_NATURAL);
        line('  ' . count($services) . ' services read.');
        line('  code | services | clients | example: open /crm/client/<client id> in uCRM and read the word beside that service');
        foreach ($by as $code => $b) {
            $ex = isset($b['ex']) ? sprintf('client %d, service %d, plan "%s"', $b['ex']['cid'], $b['ex']['sid'], $b['ex']['plan']) : '-';
            line(sprintf('  %4s | %8d | %7d | %s', $code, $b['n'], count($b['clients'] ?? []), $ex));
        }
        // uCRM's full list may leave some statuses out by default. Ask for each code 0-9 it did not show, one row each.
        $hidden = [];
        for ($code = 0; $code <= 9; $code++) {
            if (isset($by[(string)$code])) continue;
            $rows = $crm->get('clients/services?statuses[]=' . $code . '&limit=1');
            if (is_array($rows) && isset($rows[0]) && is_array($rows[0]) && (int)($rows[0]['status'] ?? -1) === $code) {
                $hidden[] = sprintf('code %d (for example client %d, service %d)', $code, (int)($rows[0]['clientId'] ?? 0), (int)($rows[0]['id'] ?? 0));
            }
        }
        if ($hidden === []) line('  Asked for each code 0-9 the list did not show: none exists.');
        else { line('  NOTE: the full list left out ' . implode('; ', $hidden) . ' — read these too'); $partial = true; }
    }
}

head('N-E4 — clients by status code, split by clientType and isLead');
if ($services === null) {
    line('  NOT READ (no service list)');
} else {
    [$clients, $note] = pages($crm, 'clients');
    if ($clients === null) {
        line('  uCRM could not be read: ' . $note . ' — NOT READ');
        $rc = 3;
    } else {
        if ($note !== '') { line('  NOTE: ' . $note); $partial = true; }
        $kind = [];
        foreach ($clients as $c) {
            $id = (int)($c['id'] ?? 0);
            if ($id <= 0) continue;
            $kind[$id] = 'clientType=' . (isset($c['clientType']) ? (string)(int)$c['clientType'] : '?')
                       . ' isLead=' . (array_key_exists('isLead', $c) ? (!empty($c['isLead']) ? 'yes' : 'no') : '?');
        }
        line('  ' . count($clients) . ' clients read.');
        foreach ($by as $code => $b) {
            $split = [];
            foreach (array_keys($b['clients'] ?? []) as $cid) { $k = $kind[$cid] ?? 'not in the client list'; $split[$k] = ($split[$k] ?? 0) + 1; }
            ksort($split);
            $parts = [];
            foreach ($split as $k => $n) $parts[] = $k . ': ' . $n;
            line(sprintf('  code %s: %s', $code, $parts === [] ? '-' : implode(' · ', $parts)));
        }
    }
}

// ── N-V1, N-V2 and N-U1 (§Z.1.5, §Z.2.4): win-back and the customer's standing ─────────────────────────────────────

$is2 = fn($s) => is_array($s) && is_numeric($s['status'] ?? null) && (int)$s['status'] === 2;
$asked = null; $askedNote = '';

head('N-V1 — ended services (code 2) by the date their service ended (activeTo), last 30 days');
// read here, under the first reading that uses it, so an empty answer's INCONCLUSIVE line (pages()) is printed in place
if ($services !== null) [$asked, $askedNote] = pages($crm, 'clients/services?statuses[]=2');
if ($services === null) {
    line('  NOT READ (no service list)');
} else {
    // Both lists, each row by its own status, once per service id: the default list may leave ended services out.
    $ended = [];
    foreach (array_merge($services, $asked ?? []) as $s) { if ($is2($s)) $ended[(int)($s['id'] ?? 0)] = $s; }
    $withTo = 0; $perDay = [];
    $from = gmdate('Y-m-d', time() - 30 * 86400);
    foreach ($ended as $s) {
        $to = substr(trim((string)($s['activeTo'] ?? '')), 0, 10);
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $to)) continue;
        $withTo++;
        if ($to >= $from) $perDay[$to] = ($perDay[$to] ?? 0) + 1;
    }
    ksort($perDay);
    line(sprintf('  %d ended services; %d with an end date (activeTo); %d of them in the last 30 days.', count($ended), $withTo, array_sum($perDay)));
    foreach ($perDay as $d => $n) line(sprintf('  %s | %d', $d, $n));
}

head('N-V2 — does uCRM apply the status filter? (clients/services?statuses[]=2)');
if ($services === null) {
    line('  NOT READ (no service list)');
} elseif ($asked === null) {
    line('  uCRM could not be read: ' . $askedNote . ' — NOT READ');
    $rc = 3;
} else {
    if ($askedNote !== '') { line('  NOTE: ' . $askedNote); $partial = true; }
    $not2  = count(array_filter($asked, fn($s) => !$is2($s)));
    $full2 = count(array_filter($services, $is2));
    line(sprintf('  asked for 2: %d rows, %d of them NOT at status 2; the full list holds %d at status 2.', count($asked), $not2, $full2));
    if (count($asked) === 0)          line('  INCONCLUSIVE — an empty answer ([] and {} decode alike): it shows nothing about the filter (counted at N-V1)');
    elseif ($not2 > 0)                line('  The filter is NOT applied: every row must be checked by its own status.');
    elseif (count($asked) === $full2) line('  The filter IS applied, and both lists agree.');
    else                              line('  The filter IS applied, but the full list holds a different number at status 2 (it leaves some out by default).');
}

head("N-U1 — clients by uCRM's own isLead and the services they hold");
if ($services === null || !isset($clients) || $clients === null) {
    line('  NOT READ (no service or client list)');
} else {
    $held = []; $seenSvc = [];
    foreach (array_merge($services, $asked ?? []) as $s) {
        $sid = (int)($s['id'] ?? 0);
        if ($sid > 0) { if (isset($seenSvc[$sid])) continue; $seenSvc[$sid] = true; }
        $cid = (int)($s['clientId'] ?? 0);
        if ($cid <= 0) continue;
        $st = is_numeric($s['status'] ?? null) ? (int)$s['status'] : -1;
        $held[$cid][] = $st;
    }
    $grid = [];
    foreach ($clients as $c) {
        $id = (int)($c['id'] ?? 0);
        if ($id <= 0) continue;
        $codes = $held[$id] ?? [];
        if ($codes === []) $k = 'no services';
        elseif (array_intersect($codes, [1, 3]) !== []) $k = 'a live service (1 or 3)';
        elseif (array_diff($codes, [2]) === []) $k = 'only ended services (2)';
        else $k = 'another status, none live';
        $lead = array_key_exists('isLead', $c) ? (!empty($c['isLead']) ? 'isLead yes' : 'isLead no') : 'isLead ?';
        $grid[$k][$lead] = ($grid[$k][$lead] ?? 0) + 1;
    }
    ksort($grid);
    foreach ($grid as $k => $row) {
        ksort($row);
        $parts = [];
        foreach ($row as $l => $n) $parts[] = $l . ': ' . $n;
        line(sprintf('  %-26s %s', $k, implode(' · ', $parts)));
    }
}

// ── N-E2 and N-E3: the plugin's own settings, book and log ──────────────────────────────────────────────────────────

head('N-E2 — settings');
foreach (['wa_send_ledger', 'wa_send_gap_min_s', 'wa_handover_copy_central', 'wa_human_cooldown_minutes',
          'wa_parked_max_minutes', 'alert_hours_from', 'alert_hours_to', 'alert_patience_minutes',
          'ai_burst_merge_enabled', 'quoted_no_prices_enabled', 'wa_voice_ack_enabled'] as $k) {
    $v = $config[$k] ?? null;
    $shown = $v === null ? 'absent' : (is_bool($v) ? ($v ? 'true' : 'false') : (is_scalar($v) ? (string)$v : 'not a single value'));
    line(sprintf('  %-28s %s', $k, mb_substr(preg_replace('/[\x00-\x1F\x7F]/', '', $shown), 0, 40)));
}
// The voice-note mode as the worker computes it for the sales number (MediaPolicy only reads settings and dates).
try {
    require_once $root . '/lib/MediaPolicy.php';
    line(sprintf('  %-28s %s', 'voice mode (sales number)', MediaPolicy::voiceMode($config, $data, 'sales')));
} catch (Throwable $e) {
    line(sprintf('  %-28s %s', 'voice mode (sales number)', 'not read (' . get_class($e) . ')'));
}

$pdo = null;
$book = $data . '/plugin.sqlite3';
try {
    if (!is_file($book)) throw new RuntimeException('no book at the data directory');
    $opts = [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION];
    if (defined('PDO::SQLITE_ATTR_OPEN_FLAGS') && defined('PDO::SQLITE_OPEN_READONLY')) $opts[PDO::SQLITE_ATTR_OPEN_FLAGS] = PDO::SQLITE_OPEN_READONLY;
    $pdo = new PDO('sqlite:' . $book, null, null, $opts);
    $pdo->exec('PRAGMA query_only = 1');
    $pdo->exec('PRAGMA busy_timeout = 5000');
} catch (Throwable $e) {
    line('  the book could not be opened read-only: ' . get_class($e) . ' — the book sections are NOT READ');
    $pdo = null;
}
$has = function (string $t) use ($pdo): bool {
    if ($pdo === null) return false;
    $st = $pdo->prepare("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?");
    $st->execute([$t]);
    return $st->fetchColumn() !== false;
};

/** One section of the book: an error is printed and the run goes on to the next section. */
function section(callable $f): void
{
    try { $f(); }
    catch (Throwable $e) { $GLOBALS['bookMissed']++; line('  NOT READ — ' . get_class($e) . ': ' . mb_substr(preg_replace('/[\x00-\x1F\x7F]/', ' ', $e->getMessage()), 0, 160)); }
}

head('N-E2 — the WhatsApp lines (the channel registry)');
section(function () use ($pdo, $has) {
if ($has('wa_channels')) {
    line('  role | owner type | hand-over to | status | assistant | lines');
    foreach ($pdo->query("SELECT role, owner_type, handover_to, status, ai_enabled, COUNT(*) n FROM wa_channels
                           GROUP BY role, owner_type, handover_to, status, ai_enabled ORDER BY role, owner_type, handover_to, status")
             as $r) {
        line(sprintf('  %s | %s | %s | %s | %s | %d', $r['role'], $r['owner_type'], $r['handover_to'], $r['status'],
                     (int)$r['ai_enabled'] ? 'on' : 'off', (int)$r['n']));
    }
} else {
    line($pdo === null ? '  NOT READ' : '  no registry table');
}
});

head('N-E2 — conversation states');
section(function () use ($pdo, $has) {
if ($has('wa_conversations')) {
    foreach ($pdo->query("SELECT COALESCE(state, '(none)') s, COUNT(*) n FROM wa_conversations GROUP BY s ORDER BY s") as $r) {
        line(sprintf('  %-14s %d', $r['s'], (int)$r['n']));
    }
} else {
    line($pdo === null ? '  NOT READ' : '  no conversation table');
}
});

head('N-E3 — inbound messages a day, last 14 days, by the role of the line (UTC dates)');
section(function () use ($pdo, $has) {
if ($has('wa_messages') && $has('wa_conversations')) {
    $roleOf = "CASE WHEN c.channel IN ('sales','support','account') THEN c.channel ELSE 'other' END";
    if ($has('wa_channels')) $roleOf = "COALESCE(ch.role, " . $roleOf . ")";
    $join = $has('wa_channels') ? 'LEFT JOIN wa_channels ch ON ch.channel_id = c.channel' : '';
    $sql = "SELECT date(m.created_at) msg_day, {$roleOf} line_role,
                   COUNT(*) total, SUM(CASE WHEN COALESCE(c.crm_client_id, 0) > 0 THEN 1 ELSE 0 END) linked
              FROM wa_messages m JOIN wa_conversations c ON c.id = m.conversation_id {$join}
             WHERE m.direction = 'in' AND m.created_at >= datetime('now', '-14 days')
             GROUP BY msg_day, line_role ORDER BY msg_day, line_role";
    line('  date | role | inbound | of which in a chat linked to a uCRM client');
    foreach ($pdo->query($sql) as $r) line(sprintf('  %s | %s | %d | %d', $r['msg_day'], $r['line_role'], (int)$r['total'], (int)$r['linked']));
} else {
    line($pdo === null ? '  NOT READ' : '  no message tables');
}
});

head('N-V3 — has win-back sent anything? Last 60 days (UTC dates)');
section(function () use ($pdo, $has) {
if ($pdo === null) { line('  NOT READ'); return; }
$any = false;
if ($has('notification_dedup')) {
    $rows = $pdo->query("SELECT date(sent_at) d, COUNT(*) n FROM notification_dedup
                          WHERE dedup_key GLOB 'WB[0-9]*' AND sent_at >= datetime('now', '-60 days') GROUP BY d ORDER BY d")->fetchAll(PDO::FETCH_ASSOC);
    $total = (int)$pdo->query("SELECT COUNT(*) FROM notification_dedup WHERE dedup_key GLOB 'WB[0-9]*'")->fetchColumn();
    line(sprintf('  claims (notification_dedup WB<service>): %d in all, %d in the last 60 days', $total, array_sum(array_column($rows, 'n'))));
    foreach ($rows as $r) line(sprintf('    %s | %d', $r['d'], (int)$r['n']));
    $any = true;
} else line('  no notification_dedup table');
if ($has('wa_auto_sends')) {
    foreach ($pdo->query("SELECT local_day d, COALESCE(outcome, '(none)') o, COUNT(*) n FROM wa_auto_sends
                           WHERE kind = 'winback' AND claimed_at >= datetime('now', '-60 days') GROUP BY d, o ORDER BY d, o") as $r) {
        line(sprintf('  ledger (wa_auto_sends winback): %s | %s | %d', $r['d'], $r['o'], (int)$r['n'])); $any = true;
    }
}
if ($has('wa_messages')) {
    foreach ($pdo->query("SELECT date(created_at) d, COUNT(*) n FROM wa_messages
                           WHERE event_key = 'ops_win_back' AND created_at >= datetime('now', '-60 days') GROUP BY d ORDER BY d") as $r) {
        line(sprintf('  stored messages (ops_win_back): %s | %d', $r['d'], (int)$r['n']));
    }
}
if ($any) line('  (no line under the ledger or the stored messages means none in 60 days)');
});

head("N-E2 — the worker's identified sales turns a day (ai_platform.log, the worker's own clock)");
$log = $data . '/ai_platform.log';
if (!is_file($log)) {
    line('  no ai_platform.log');
} else {
    $days = []; $fh = @fopen($log, 'rb');
    if ($fh === false) {
        line('  ai_platform.log could not be opened');
    } else {
        while (($l = fgets($fh)) !== false) {
            if (preg_match('/^\[(\d{4}-\d{2}-\d{2}) [^\]]*\].*identified customer, (\d+) live service\(s\)/', $l, $m)) {
                $k = ((int)$m[2] > 0) ? 'live' : 'none';
                $days[$m[1]][$k] = ($days[$m[1]][$k] ?? 0) + 1;
            }
        }
        fclose($fh);
        ksort($days);
        $days = array_slice($days, -14, null, true);
        if ($days === []) line('  no such lines');
        else {
            line('  date | with a live service (status 1 or 3) | with none');
            foreach ($days as $d => $c) line(sprintf('  %s | %d | %d', $d, $c['live'] ?? 0, $c['none'] ?? 0));
        }
    }
}

// ════ Parts H, S, N and L — the draft's §N (5 Dec). Counts, codes, dates and setting values only. ════════════════════

/** A Kampala date for an epoch, never the epoch itself (the wrapper masks any run of 9+ digits). */
function kdate(int $t): string { return gmdate('Y-m-d H:i', $t + 3 * 3600) . ' Kampala'; }
/** min / median / max of a list of gaps in seconds. */
function gapsLine(array $g): string
{
    if ($g === []) return 'no gaps (fewer than two runs)';
    sort($g); $n = count($g);
    return sprintf('min %d s, median %d s, max %d s (%d gaps)', $g[0], $g[intdiv($n, 2)], $g[$n - 1], $n);
}
/** A line id as printed: a short registry id, never anything that could be a number or a name. */
function lineLabel(string $id): string { return preg_match('/^[A-Za-z][A-Za-z0-9_-]{0,31}$/', $id) ? $id : 'unregistered line'; }

$storeCfg = null;   // the book's kyc_config row (id 0): what the settings screens and the lead crons read
$extraMissed = 0;   // a reading for Parts H to L that could not be made (rc 3, named in the done line)
head('N-HL1 — settings for Parts H, S, N and L (file = what PluginConfig::read gives; store = the book row the screens and the lead crons read)');
section(function () use ($pdo, $has, &$storeCfg) {
    if ($pdo === null) { line('  the book is NOT READ: every store value reads NOT READ'); return; }
    if (!$has('kyc_config')) { $storeCfg = []; line('  no kyc_config table: every store value reads absent'); return; }
    $j = $pdo->query('SELECT data FROM kyc_config WHERE id = 0 LIMIT 1')->fetchColumn();
    $d = $j === false ? [] : json_decode((string)$j, true);
    $storeCfg = is_array($d) ? $d : null;
    if ($storeCfg === null) line('  the store row is not JSON: every store value reads NOT READ');
});
$typed = function ($v): string {
    if ($v === null) return 'absent';
    if (is_bool($v)) return $v ? 'true(bool)' : 'false(bool)';
    if (is_int($v) || is_float($v)) return $v . '(num)';
    if (is_string($v)) {
        $t = trim($v);
        if ($t === '') return '""(empty)';
        return preg_match('/^[A-Za-z0-9 ._:,-]{1,24}$/', $t) ? '"' . $t . '"' : 'text(' . strlen($t) . ' bytes)';
    }
    return 'not a single value';
};
$fv = function ($v): bool { return filter_var($v ?? false, FILTER_VALIDATE_BOOLEAN); };
$t1 = function ($v): bool { return is_bool($v) ? $v : (is_int($v) ? $v === 1 : (is_string($v) && in_array(strtolower(trim($v)), ['1', 'true', 'on', 'yes'], true))); };
$sa = function ($v): string { return $v === null ? 'absent' : ((is_scalar($v) && trim((string)$v) === '') ? 'empty' : 'set'); };
$st = function (string $k) use (&$storeCfg) { return $storeCfg === null ? null : ($storeCfg[$k] ?? null); };
$row = function (string $k, string $eff) use ($config, &$storeCfg, $typed) {
    line(sprintf('  %-30s file %-16s store %-16s → %s', $k, $typed($config[$k] ?? null),
                 $storeCfg === null ? 'NOT READ' : $typed($storeCfg[$k] ?? null), $eff));
};
$cap = function ($raw, int $def): string {
    if ($raw === null || (is_string($raw) && trim($raw) === '')) return $def . ' (default)';
    if (is_int($raw)) return (string)$raw;
    if (is_string($raw) && preg_match('/^\s*\d{1,6}\s*$/', $raw)) return (string)(int)trim($raw);
    return '0 (unreadable: fails closed)';
};
$storeOr = function () use (&$storeCfg): ?string { return $storeCfg === null ? 'NOT READ' : null; };

line('  -- leads (the lead crons read the store row) --');
$row('ai_lead_capture', $fv($config['ai_lead_capture'] ?? null) ? 'on' : 'off');
$row('ai_qualification', $fv($config['ai_qualification'] ?? null) ? 'on' : 'off');
$lo = (int)($config['ucrm_lead_organization_id'] ?? 0);
$row('ucrm_lead_organization_id', $lo > 0 ? 'organization ' . $lo : 'unset (the quoting organization is used)');
$row('lead_alert_enabled', $storeOr() ?? ((($st('lead_alert_enabled') ?? true) !== false) ? 'on' : 'off'));
$v = $st('lead_auto_assign_enabled');
$row('lead_auto_assign_enabled', $storeOr() ?? sprintf('4-hourly drip %s, instant drip %s', ($v ?? true) ? 'on' : 'off', ($v ?? false) ? 'on' : 'off'));
$row('lead_drip_size', $storeOr() ?? (string)(int)($st('lead_drip_size') ?? 5));
$ids = [];
$rawIds = $st('lead_assignee_ids');
if (is_scalar($rawIds)) { $ids = array_values(array_unique(array_filter(array_map('intval', explode(',', (string)$rawIds))))); sort($ids); }
line(sprintf('  %-30s %s', 'lead_assignee_ids', $storeCfg === null ? 'NOT READ' : (count($ids) . ' id(s)' . ($ids === [] ? ' (empty = every active agent)' : ': ' . implode(',', $ids)))));
$row('lead_call_deadline_minutes', $storeOr() ?? (string)max(15, (int)($st('lead_call_deadline_minutes') ?? 60)));
line(sprintf('  %-30s file %s, store %s', 'lead_supervisor_phone', $sa($config['lead_supervisor_phone'] ?? null), $storeCfg === null ? 'NOT READ' : $sa($st('lead_supervisor_phone'))));
$row('ai_crm_lead_sync', $fv($config['ai_crm_lead_sync'] ?? null) ? 'on' : 'off');
line('  -- follow-ups and the sending ledger --');
$row('followup_enabled', !empty($config['followup_enabled']) ? 'on' : 'off');
$row('followup_daily_cap', (string)(int)($config['followup_daily_cap'] ?? 30) . ' per channel per UTC day');
$row('followup_run_limit', (string)(int)($config['followup_run_limit'] ?? 5) . ' per run');
$row('followup_auto_send', $fv($config['followup_auto_send'] ?? null) ? 'on' : 'off');
$row('wa_send_daily_cap', $cap($config['wa_send_daily_cap'] ?? null, 60));
$row('wa_send_hourly_cap', $cap($config['wa_send_hourly_cap'] ?? null, 15));
$row('quote_chase_enabled', $t1($config['quote_chase_enabled'] ?? null) ? 'on' : 'off');
$row('quote_tracking_enabled', $t1($config['quote_tracking_enabled'] ?? null) ? 'on' : 'off');
$row('offers_test_enabled', $t1($config['offers_test_enabled'] ?? null) ? 'on' : 'off');
$row('offers_live_enabled', $t1($config['offers_live_enabled'] ?? null) ? 'on' : 'off');
$claims = false;
foreach (['quote_chase_enabled', 'offers_test_enabled', 'offers_live_enabled'] as $k) {
    if (in_array(strtolower(trim(is_bool($config[$k] ?? null) ? ($config[$k] ? '1' : '') : (string)(is_scalar($config[$k] ?? null) ? $config[$k] : ''))), ['1', 'true', 'on', 'yes'], true)) $claims = true;
}
line(sprintf('  %-30s %s', 'enquiry follow-ups', $claims ? 'CLAIM in the ledger' : 'RECORD only in the ledger'));
$row('wa_followups_on_owned_numbers', $fv($config['wa_followups_on_owned_numbers'] ?? null) ? 'on (owned lines followed up)' : 'off (owned lines held)');
line('  -- the reply ("priced" and the prompt) --');
$cq = $config['connection_quote_enabled'] ?? null;
$row('connection_quote_enabled', filter_var(is_bool($cq) ? ($cq ? '1' : '') : (is_scalar($cq) ? (string)$cq : ''), FILTER_VALIDATE_BOOLEAN) ? 'on' : 'off');
$row('ai_hardware_expert', $fv($config['ai_hardware_expert'] ?? null) ? 'on' : 'off');
$v = $config['wa_flyer_cooldown_hours'] ?? null;
$row('wa_flyer_cooldown_hours', ($v === null || $v === '' || !is_numeric($v)) ? '24 (default)' : (max(0, (int)$v) === 0 ? '0 (no cooldown)' : max(0, (int)$v) . ' h'));
$row('ai_sales_on_all_numbers', $fv($config['ai_sales_on_all_numbers'] ?? null) ? 'on' : 'off');
line(sprintf('  %-30s effective %s, store %s', 'shopbot_ai_url', $sa($config['shopbot_ai_url'] ?? null), $storeCfg === null ? 'NOT READ' : $sa($st('shopbot_ai_url'))));
$mode = function ($v): string { if ($v === null) return 'absent (= append)'; $t = trim(is_scalar($v) ? (string)$v : ''); return in_array($t, ['append', 'override'], true) ? $t : 'other value'; };
line(sprintf('  %-30s the assistant reads %s; the settings screen shows %s', 'bot_instructions_mode', $mode($config['bot_instructions_mode'] ?? null), $storeCfg === null ? 'NOT READ' : $mode($st('bot_instructions_mode'))));
line('  -- uCRM welcome, mailbox and the old auto-close cron --');
$sv = $st('identity_enabled');
$row('identity_enabled', sprintf('worker %s, client.add webhook %s', !empty($config['identity_enabled']) ? 'on' : 'off',
     ($storeCfg !== null && array_key_exists('identity_enabled', $storeCfg)) ? (!empty($sv) ? 'on' : 'off') : (!empty($config['identity_enabled']) ? 'on' : 'off')));
// The client.add handler reads the store row first, then fills from the files (webhook.php:120).
$welcomeCfg = function (string $k) use ($config, &$storeCfg) { return ($storeCfg !== null && array_key_exists($k, $storeCfg)) ? $storeCfg[$k] : ($config[$k] ?? null); };
$row('kyc_messages_like_crm', $fv($welcomeCfg('kyc_messages_like_crm')) ? 'on (as the welcome reads it)' : 'off (as the welcome reads it)');
$row('dry_run_mode', ((bool)$welcomeCfg('dry_run_mode')) ? 'on (as the welcome reads it)' : 'off (as the welcome reads it)');
foreach (['crm_webhook_key', 'webhook_secret'] as $k) line(sprintf('  %-30s file %s, store %s', $k, $sa($config[$k] ?? null), $storeCfg === null ? 'NOT READ' : $sa($st($k))));
$row('wa_bot_enabled', $storeOr() ?? (!empty($st('wa_bot_enabled')) ? 'on' : 'off'));
$row('wa_auto_reply_enabled', $storeOr() ?? (!empty($st('wa_auto_reply_enabled')) ? 'on' : 'off'));
line('  (the old auto-close cron, cron_wa_bot.php, acts only when one of these two store values is on)');

head('N-HL2 — the assistant\'s custom text (bot_custom_instructions): length and sha256 only, per layer');
$V9  = 'fca936af7760d69e6ac2698e67e753f27fbe4864fc1693c04f5c3157667ec583';
$V10 = 'fb5bf654fb7f97305ac433dc2380e66ecf858a3ef37f2736f322c6c800d0bc2f';
$desc = function ($v) use ($V9, $V10): string {
    if ($v === null) return 'absent';
    if (!is_string($v)) return 'not text';
    $t = trim($v);
    if ($t === '') return 'empty';
    $h = hash('sha256', $t);
    // In groups of four, so the wrapper's mask (any 9+ digits) can never hide part of it.
    return strlen($t) . ' bytes, sha256 ' . implode('-', str_split(substr($h, 0, 12), 4)) . ($h === $V10 ? ' = v10' : ($h === $V9 ? ' = v9' : ' (neither v9 nor v10)'));
};
line('  what the assistant reads (PluginConfig::read): ' . $desc($config['bot_custom_instructions'] ?? null));
foreach (['uCRM form (plugin data/config.json)' => $root . '/data/config.json', 'data config.json' => $data . '/config.json', 'kyc_config.json file' => $data . '/kyc_config.json'] as $lbl => $p) {
    if (!is_file($p)) { line('    ' . $lbl . ': no file'); continue; }
    if (!is_readable($p)) { line('    ' . $lbl . ': not readable'); $extraMissed++; continue; }
    $j = json_decode((string)@file_get_contents($p), true);
    if (!is_array($j)) $extraMissed++;
    line('    ' . $lbl . ': ' . (is_array($j) ? $desc($j['bot_custom_instructions'] ?? null) : 'not JSON'));
}
line('    store row (settings screens): ' . ($storeCfg === null ? 'NOT READ' : $desc($st('bot_custom_instructions'))));

head('N-HL3 — sales agents and leads (the book)');
require_once $root . '/lib/LeadMatcher.php';
section(function () use ($pdo, $has, $ids) {
    if ($pdo === null) { line('  NOT READ'); return; }
    if (!$has('retailers')) { line('  no retailers table'); return; }
    $c = ['rows' => 0, 'bad' => 0, 'drip_no_list' => 0, 'drip' => 0, 'drip_phone' => 0, 'rota' => 0, 'sup' => 0, 'listed' => 0];
    foreach ($pdo->query('SELECT data FROM retailers ORDER BY id') as $r0) {
        $r = json_decode((string)$r0['data'], true);
        if (!is_array($r)) { $c['bad']++; continue; }
        $c['rows']++;
        $drip = ($r['is_active'] ?? true) && empty($r['on_leave']) && !($r['is_admin'] ?? false)
             && in_array($r['role'] ?? 'sales', ['sales', 'field_agent', 'support_leader'], true);
        if ($drip) {
            $c['drip_no_list']++;
            if ($ids === [] || in_array((int)($r['id'] ?? 0), $ids, true)) { $c['drip']++; if (!empty($r['phone'])) $c['drip_phone']++; }
        }
        if ($ids !== [] && in_array((int)($r['id'] ?? 0), $ids, true)) $c['listed']++;
        if (!empty($r['is_active']) && in_array($r['role'] ?? '', ['sales', 'field_agent', 'sales_staff'], true)) $c['rota']++;
        if (!empty($r['is_admin']) && !empty($r['phone'])) $c['sup']++;
    }
    line(sprintf('  staff records %d (unreadable %d)', $c['rows'], $c['bad']));
    line(sprintf('  4-hourly drip agents %d (%d before lead_assignee_ids; %d with a phone)', $c['drip'], $c['drip_no_list'], $c['drip_phone']));
    line(sprintf('  daily-rota callers (Sales → Leads) %d; listed ids found %d of %d; possible fallback supervisors (admin with a phone) %d',
                 $c['rota'], $c['listed'], count($ids), $c['sup']));
});
section(function () use ($pdo, $has) {
    if ($pdo === null || !$has('leads')) { line('  leads: ' . ($pdo === null ? 'NOT READ' : 'no leads table')); return; }
    $n = ['open' => 0, 'nokey' => 0, 'empty' => 0, 'eq' => 0, 'eq_assigned' => 0, 'eq_ai' => 0, 'eq_crm' => 0, 'bad' => 0];
    foreach ($pdo->query('SELECT data FROM leads ORDER BY id') as $r0) {
        $l = json_decode((string)$r0['data'], true);
        if (!is_array($l)) { $n['bad']++; continue; }
        if (in_array((string)($l['status'] ?? ''), LeadMatcher::CLOSED, true)) continue;
        $n['open']++;
        $pk = LeadMatcher::key((string)($l['phone'] ?? ''));
        if ($pk === '') { $n['nokey']++; continue; }
        $name = trim((string)($l['customer_name'] ?? ''));
        if ($name === '') { $n['empty']++; continue; }
        if (LeadMatcher::key($name) !== $pk) continue;
        $n['eq']++;
        if (!empty($l['assigned_to'])) $n['eq_assigned']++;
        if (($l['source'] ?? '') === 'whatsapp_ai' || !empty($l['ai_qualified'])) $n['eq_ai']++;
        if ((int)($l['crm_client_id'] ?? 0) > 0) $n['eq_crm']++;
    }
    line(sprintf('  open leads %d (unreadable rows %d): no usable phone %d; empty name %d; named by their phone %d — of which assigned %d, made by the assistant %d, linked to a uCRM client %d',
                 $n['open'], $n['bad'], $n['nokey'], $n['empty'], $n['eq'], $n['eq_assigned'], $n['eq_ai'], $n['eq_crm']));
});

head('N-HL4 — has the uCRM lead sync ever run? (its own audit rows and stamps; the setting keeps no history)');
section(function () use ($pdo, $has) {
    if ($pdo === null) { line('  NOT READ'); return; }
    if ($has('ai_crm_actions')) {
        $n = 0; $oldest = null; $by = [];
        foreach ($pdo->query('SELECT data FROM ai_crm_actions') as $r0) {
            $a = json_decode((string)$r0['data'], true);
            if (!is_array($a)) continue;
            $n++;
            $at = (string)($a['at'] ?? '');
            if ($at !== '' && ($oldest === null || $at < $oldest)) $oldest = $at;
            $act = (string)($a['action'] ?? '');
            if (strpos($act, 'crm_sync_') !== 0) continue;
            $k = substr($at, 0, 7) . ' | ' . (preg_match('/^crm_sync_[a-z_]{1,20}$/', $act) ? $act : 'other');
            $by[$k] = ($by[$k] ?? 0) + 1;
        }
        line(sprintf('  audit rows kept %d (2000 = older rows were dropped); oldest kept %s', $n, $oldest === null ? '-' : substr($oldest, 0, 10)));
        ksort($by);
        foreach ($by as $k => $c) line(sprintf('  %s | %d', $k, $c));
        if ($by === []) line('  no crm_sync_* audit rows');
    } else line('  no ai_crm_actions table (nothing was ever audited)');
    if ($has('leads')) {
        $n = 0; $first = null;
        foreach ($pdo->query('SELECT data FROM leads') as $r0) {
            $l = json_decode((string)$r0['data'], true);
            $s = is_array($l) ? trim((string)($l['crm_synced_at'] ?? '')) : '';
            if ($s === '') continue;
            $n++;
            if ($first === null || $s < $first) $first = $s;
        }
        line(sprintf('  leads stamped by the sync (crm_synced_at) %d; earliest %s (UTC date)', $n, $first === null ? '-' : substr($first, 0, 10)));
    }
});
// uCRM clients the plugin's sync created (their note's first words), and how many are named by their phone.
if (isset($clients) && is_array($clients)) {
    $mk = $mkLead = $mkPhone = 0; $noteSeen = false;
    foreach ($clients as $cl) {
        if (!is_array($cl)) continue;
        if (array_key_exists('note', $cl)) $noteSeen = true;
        if (strpos((string)($cl['note'] ?? ''), 'Created by the WhatsApp assistant.') !== 0) continue;
        $mk++;
        if (!empty($cl['isLead'])) $mkLead++;
        $nk = LeadMatcher::key(trim((string)($cl['firstName'] ?? '') . ' ' . (string)($cl['lastName'] ?? '')));
        $hit = trim((string)($cl['firstName'] ?? '')) === 'WhatsApp lead';
        foreach ((array)($cl['contacts'] ?? []) as $ct) if (is_array($ct) && $nk !== '' && $nk === LeadMatcher::key((string)($ct['phone'] ?? ''))) $hit = true;
        if ($hit) $mkPhone++;
    }
    line($noteSeen ? sprintf('  uCRM clients carrying the assistant\'s note %d (still leads %d), of which named by their phone %d', $mk, $mkLead, $mkPhone)
                   : '  uCRM client rows carry no note field: the exact count is NOT READ');
} else line('  uCRM clients: NOT READ (the client list was not read)');

head('N-HL5 — conversations that are not "active", by the role of the line (gate 6c); the old auto-close cron\'s traces');
section(function () use ($pdo, $has, $data) {
    if ($pdo === null || !$has('wa_conversations')) { line('  ' . ($pdo === null ? 'NOT READ' : 'no conversation table')); return; }
    $roleOf = "CASE WHEN c.channel IN ('sales','support','account') THEN c.channel ELSE 'other' END";
    $join = '';
    if ($has('wa_channels')) { $roleOf = "COALESCE(ch.role, {$roleOf})"; $join = 'LEFT JOIN wa_channels ch ON ch.channel_id = c.channel'; }
    line('  role | status | conversations | of which state "closed" (the old cron\'s mark) | of which the customer wrote in the last 30 days');
    foreach ($pdo->query("SELECT {$roleOf} line_role, CASE WHEN c.status IN ('active','closed','archived') THEN c.status ELSE 'other' END s,
                                 COUNT(*) n, SUM(CASE WHEN COALESCE(c.state,'') = 'closed' THEN 1 ELSE 0 END) sc,
                                 SUM(CASE WHEN c.last_customer_at >= datetime('now','-30 days') THEN 1 ELSE 0 END) w
                            FROM wa_conversations c {$join} GROUP BY line_role, s ORDER BY line_role, s") as $r) {
        line(sprintf('  %s | %s | %d | %d | %d', $r['line_role'], $r['s'], (int)$r['n'], (int)$r['sc'], (int)$r['w']));
    }
    $t = $pdo->query("SELECT COUNT(*) n, MAX(updated_at) m FROM wa_conversations WHERE state = 'closed' AND status = 'closed'")->fetch(PDO::FETCH_ASSOC);
    line(sprintf('  closed in both state and status (the old auto-close cron and the old auto-reply\'s closing reply write both; the Inbox writes status only): %d, the latest change to such a row %s (an upper bound on the last close: every stored message moves it)', (int)$t['n'], substr((string)$t['m'], 0, 10) ?: '-'));
    $lock = $data . '/wa_bot_cron.lock';
    line('  its lock file (it exists only while a run is in progress): ' . (is_file($lock) ? 'present, ' . max(0, time() - (int)filemtime($lock)) . ' s old' : 'absent'));
});

$roleSql = function () use ($has): array {
    $roleOf = "CASE WHEN c.channel IN ('sales','support','account') THEN c.channel ELSE 'other' END";
    if ($has('wa_channels')) return ["COALESCE(ch.role, {$roleOf})", 'LEFT JOIN wa_channels ch ON ch.channel_id = c.channel'];
    return [$roleOf, ''];
};

head('N-HL6 — Part N\'s count: conversations whose 3rd / 4th / 5th / 6th counted inbound message arrived each Kampala day (last 14 days)');
section(function () use ($pdo, $has, $root, $roleSql) {
    if ($pdo === null || !$has('wa_messages') || !$has('wa_conversations')) { line('  ' . ($pdo === null ? 'NOT READ' : 'no message tables')); return; }
    require_once $root . '/lib/ContactOptOut.php';
    [$roleOf, $join] = $roleSql();
    $bare = ['[IMAGE]', '[DOCUMENT]', '[VIDEO]', '[STICKER]', '[CONTACT]', '[OTHER]', '[LOCATION]'];
    $from = (string)$pdo->query("SELECT date('now','+3 hours','-13 days')")->fetchColumn();
    $q = $pdo->query("SELECT m.conversation_id cid, m.body, date(m.created_at,'+3 hours') kday, {$roleOf} line_role
                        FROM wa_messages m JOIN wa_conversations c ON c.id = m.conversation_id {$join}
                       WHERE m.direction = 'in' AND c.phone NOT LIKE 'web:%' AND COALESCE(c.category,'') <> 'staff'
                         AND m.conversation_id IN (SELECT conversation_id FROM wa_messages WHERE direction = 'in' AND created_at >= datetime('now','-15 days'))
                       ORDER BY m.conversation_id, m.id");
    $n = []; $hit = [];
    while ($r = $q->fetch(PDO::FETCH_ASSOC)) {
        $b = trim((string)$r['body']);
        if (in_array($b, $bare, true) || !empty(ContactOptOut::detect($b)['stop'])) continue;
        $k = (int)$r['cid'];
        $n[$k] = ($n[$k] ?? 0) + 1;
        if ($n[$k] >= 3 && $n[$k] <= 6 && $r['kday'] >= $from) $hit[$r['kday']][$r['line_role']][$n[$k]] = ($hit[$r['kday']][$r['line_role']][$n[$k]] ?? 0) + 1;
    }
    ksort($hit);
    line('  Kampala day | role | 3rd / 4th / 5th / 6th');
    foreach ($hit as $d => $roles) { ksort($roles); foreach ($roles as $ro => $c) line(sprintf('  %s | %s | %d / %d / %d / %d', $d, $ro, $c[3] ?? 0, $c[4] ?? 0, $c[5] ?? 0, $c[6] ?? 0)); }
    if ($hit === []) line('  none');
    line('  (the count leaves out bare photo, document, video, sticker, contact and location placeholders, and STOP messages)');
});

head('N-HL7 — Part H\'s volume: assistant text replies a Kampala day that carry an amount (last 14 days; an over-count of "priced")');
section(function () use ($pdo, $has, $root, $roleSql) {
    if ($pdo === null || !$has('wa_messages') || !$has('wa_conversations')) { line('  ' . ($pdo === null ? 'NOT READ' : 'no message tables')); return; }
    require_once $root . '/lib/ReplyPrivacyGuard.php';
    [$roleOf, $join] = $roleSql();
    $amt = function (string $b, bool $plain): bool {
        $ph = ReplyPrivacyGuard::phoneSpans($b);
        foreach (ReplyPrivacyGuard::amountSpans($b, $plain) as [$s, $o]) {
            $e = $o + strlen($s); $in = false;
            foreach ($ph as [$ps, $po]) if ($o >= $po && $e <= $po + strlen($ps)) { $in = true; break; }
            if (!$in) return true;
        }
        return false;
    };
    $from = (string)$pdo->query("SELECT date('now','+3 hours','-13 days')")->fetchColumn();
    $q = $pdo->prepare("SELECT date(m.created_at,'+3 hours') kday, {$roleOf} line_role, m.body, m.media_type, m.media_url, COALESCE(m.metadata,'') md
                          FROM wa_messages m JOIN wa_conversations c ON c.id = m.conversation_id {$join}
                         WHERE m.direction = 'out' AND m.role = 'assistant' AND c.channel <> 'web' AND c.phone NOT LIKE 'web:%'
                           AND date(m.created_at,'+3 hours') >= ? ORDER BY m.id");
    $q->execute([$from]);
    $o = [];
    while ($r = $q->fetch(PDO::FETCH_ASSOC)) {
        $k = $r['kday'] . ' | ' . $r['line_role'];
        if ((string)$r['media_url'] === 'flyer:plans') { $o[$k]['flyer'] = ($o[$k]['flyer'] ?? 0) + 1; continue; }
        if ($r['media_type'] !== null) continue;
        if (strpos($r['md'], 'handover') !== false || strpos($r['md'], 'voice_ack') !== false) continue;
        $b = (string)$r['body'];
        if (trim($b) === trim(ReplyPrivacyGuard::SAFE_FALLBACK)) { $o[$k]['fb'] = ($o[$k]['fb'] ?? 0) + 1; continue; }
        $o[$k]['text'] = ($o[$k]['text'] ?? 0) + 1;
        if ($amt($b, false)) $o[$k]['sep'] = ($o[$k]['sep'] ?? 0) + 1;
        if ($amt($b, true))  $o[$k]['any'] = ($o[$k]['any'] ?? 0) + 1;
    }
    ksort($o);
    line('  Kampala day | role | text replies | with an amount (separated, e.g. 1,250,000) | with an amount (also 5+ plain digits) | flyers | safe fallbacks');
    foreach ($o as $k => $c) line(sprintf('  %s | %d | %d | %d | %d | %d', $k, $c['text'] ?? 0, $c['sep'] ?? 0, $c['any'] ?? 0, $c['flyer'] ?? 0, $c['fb'] ?? 0));
    if ($o === []) line('  none');
    line('  (an over-count: any amount counts, balances and figures the customer typed included; the "Hi" needs a price list)');
});

head('N-HL8 — for the same-day reminder\'s daily limit: quiet spells of 3 hours a Kampala day, per line (last 30 days)');
section(function () use ($pdo, $has) {
    if ($pdo === null || !$has('wa_messages') || !$has('wa_conversations')) { line('  ' . ($pdo === null ? 'NOT READ' : 'no message tables')); return; }
    $noAi = $has('wa_no_ai') ? 'AND NOT EXISTS (SELECT 1 FROM wa_no_ai x WHERE x.active = 1 AND x.phone = c.phone)' : '';
    $sql = "WITH m AS (
              SELECT m.id, m.conversation_id, c.channel, c.phone, m.sent_at,
                     (SELECT MIN(n.sent_at) FROM wa_messages n
                       WHERE n.conversation_id = m.conversation_id AND n.direction = 'in' AND n.sent_at > m.sent_at) AS next_in
                FROM wa_messages m JOIN wa_conversations c ON c.id = m.conversation_id
               WHERE m.direction = 'in' AND m.sent_at >= datetime('now','-33 days')
                 AND c.status = 'active' AND COALESCE(c.state,'') <> 'human_active'
                 AND COALESCE(c.category,'') <> 'staff' AND c.phone NOT LIKE 'web:%' AND c.channel <> 'web' {$noAi}
            ), q AS (
              SELECT *, (COALESCE(julianday(next_in), julianday('now')) - julianday(sent_at) >= 3.0/24) AS q3,
                        (COALESCE(julianday(next_in), julianday('now')) - julianday(sent_at) >= 1.0) AS q24,
                        datetime(sent_at, '+6 hours') AS reached_local
                FROM m
            )
            SELECT date(reached_local) kday, channel, SUM(q3) s3, COUNT(DISTINCT CASE WHEN q3 THEN conversation_id END) c3,
                   COUNT(DISTINCT CASE WHEN q3 THEN phone END) p3,
                   SUM(CASE WHEN q3 AND strftime('%w', reached_local) <> '0' AND time(reached_local) >= '08:00:00' AND time(reached_local) < '20:00:00' THEN 1 ELSE 0 END) inwin,
                   SUM(q24) s24
              FROM q WHERE date(reached_local) >= date('now','+3 hours','-29 days')
             GROUP BY kday, channel ORDER BY kday, channel";
    $rows = $pdo->query($sql)->fetchAll(PDO::FETCH_ASSOC);
    line('  Kampala day | line | quiet spells (3 h) | conversations | people | of which reached Mon–Sat 08:00–20:00 | spells under today\'s 24 h rule');
    $max = [];
    foreach ($rows as $r) {
        $ln = lineLabel((string)$r['channel']);
        line(sprintf('  %s | %s | %d | %d | %d | %d | %d', $r['kday'], $ln, (int)$r['s3'], (int)$r['c3'], (int)$r['p3'], (int)$r['inwin'], (int)$r['s24']));
        $max[$ln] = max($max[$ln] ?? 0, (int)$r['p3']);
    }
    if ($rows === []) line('  none');
    foreach ($max as $ln => $m) line(sprintf('  the most people in one day on %s: %d', $ln, $m));
    line('  (an over-count of what the scan would open: state, status and lists are read as they are now; opt-outs, quotations and open follow-ups are not applied)');
});

head('N-HL9 — enquiry follow-ups opened and sent a Kampala day, per line (last 30 days), and the daily limit\'s own view');
section(function () use ($pdo, $has, $config) {
    if ($pdo === null || !$has('followups')) { line('  ' . ($pdo === null ? 'NOT READ' : 'no followups table')); return; }
    $hasKind = false;
    foreach ($pdo->query('PRAGMA table_info(followups)') as $c) if ($c['name'] === 'kind') $hasKind = true;
    $k = $hasKind ? "COALESCE(f.kind,'enquiry')" : "'enquiry'";
    line('  opened: Kampala day | line | kind | n');
    foreach ($pdo->query("SELECT date(f.opened_at,'+3 hours') d, f.channel ch, {$k} k, COUNT(*) n FROM followups f
                           WHERE date(f.opened_at,'+3 hours') >= date('now','+3 hours','-29 days') GROUP BY d, ch, k ORDER BY d, ch, k") as $r) {
        line(sprintf('    %s | %s | %s | %d', $r['d'], lineLabel((string)$r['ch']), $r['k'] === 'quote' ? 'quote' : 'enquiry', (int)$r['n']));
    }
    if (!$has('followup_sends')) { line('  no followup_sends table'); return; }
    line('  sent: Kampala day | line | kind | n | of which approved automatically');
    foreach ($pdo->query("SELECT date(s.sent_at,'+3 hours') d, s.channel ch, {$k} k, COUNT(*) n,
                                 SUM(CASE WHEN s.decided_by = 'auto' OR s.decided_by LIKE 'auto:%' THEN 1 ELSE 0 END) a
                            FROM followup_sends s JOIN followups f ON f.id = s.followup_id
                           WHERE date(s.sent_at,'+3 hours') >= date('now','+3 hours','-29 days') GROUP BY d, ch, k ORDER BY d, ch, k") as $r) {
        line(sprintf('    %s | %s | %s | %d | %d', $r['d'], lineLabel((string)$r['ch']), $r['k'] === 'quote' ? 'quote' : 'enquiry', (int)$r['n'], (int)$r['a']));
    }
    $capN = (int)($config['followup_daily_cap'] ?? 30);
    // The cap goes into the SQL as an integer: a bound value arrives as TEXT, and SQLite then never finds n >= it.
    $q = $pdo->prepare("SELECT ch, COUNT(*) days, MAX(n) mx, SUM(CASE WHEN {$capN} > 0 AND n >= {$capN} THEN 1 ELSE 0 END) atcap FROM (
                          SELECT s.channel ch, date(s.sent_at) d, COUNT(*) n FROM followup_sends s JOIN followups f ON f.id = s.followup_id
                           WHERE {$k} = 'enquiry' AND s.sent_at >= datetime('now','-30 days') GROUP BY ch, d) GROUP BY ch ORDER BY ch");
    $q->execute();
    line(sprintf('  the limit\'s view (enquiry sends per line per UTC day; followup_daily_cap %d):', $capN));
    foreach ($q as $r) line(sprintf('    %s | days with sends %d | the most in a day %d | days at the limit %d', lineLabel((string)$r['ch']), (int)$r['days'], (int)$r['mx'], (int)$r['atcap']));
    if ($has('followup_events')) {
        $r = $pdo->query("SELECT COUNT(*) n, COUNT(DISTINCT followup_id) f FROM followup_events WHERE event = 'evaluated' AND detail LIKE 'defer at daily_cap%' AND created_at >= datetime('now','-30 days')")->fetch(PDO::FETCH_ASSOC);
        line(sprintf('  held back by the daily limit in 30 days: %d follow-ups (%d evaluations: one per follow-up per run that found the limit reached)', (int)$r['f'], (int)$r['n']));
    }
    foreach ($pdo->query("SELECT f.channel ch, {$k} k, COUNT(*) n FROM followups f WHERE f.closed_at IS NULL GROUP BY ch, k ORDER BY ch, k") as $r) {
        line(sprintf('  open now: %s | %s | %d', lineLabel((string)$r['ch']), $r['k'] === 'quote' ? 'quote' : 'enquiry', (int)$r['n']));
    }
});

head('N-HL10 — uCRM: organizations, custom attributes, and the webhook endpoints (ids, keys and yes/no only)');
if (!$crmOk) {
    line('  uCRM is not configured: NOT READ'); $extraMissed++;
} else {
    require_once $root . '/lib/QuoteOrganization.php';
    $qo = QuoteOrganization::setting($config, $data);
    line(sprintf('  the quoting organization rule: %s, organization %s, from %s%s', $qo['on'] ? 'on' : 'off', $qo['id'] === null ? '-' : (string)(int)$qo['id'],
                 preg_match('/^[a-z_:.-]{1,40}$/', (string)$qo['source']) ? $qo['source'] : 'other', $qo['error'] !== '' ? ', error ' . (preg_match('/^[a-z_]{1,30}$/', (string)$qo['error']) ? $qo['error'] : 'other') : ''));
    $orgs = $crm->get('organizations');
    if (!is_array($orgs) || ($orgs !== [] && array_keys($orgs) !== range(0, count($orgs) - 1))) {
        $e = $crm->getLastError();
        line('  organizations: NOT READ (' . (isset($e['http_code']) ? 'HTTP ' . (int)$e['http_code'] : 'no answer') . ')'); $extraMissed++;
    } else {
        $byOrg = [];
        foreach ((array)$clients as $cl) if (is_array($cl)) { $o = (int)($cl['organizationId'] ?? 0); $byOrg[$o][!empty($cl['isLead']) ? 'lead' : 'client'] = ($byOrg[$o][!empty($cl['isLead']) ? 'lead' : 'client'] ?? 0) + 1; }
        $lo = (int)($config['ucrm_lead_organization_id'] ?? 0);
        line(sprintf('  %d organization(s); ucrm_lead_organization_id %s', count($orgs), $lo > 0 ? $lo . ' (listed ' . (in_array($lo, array_map(fn($o) => is_array($o) ? (int)($o['id'] ?? 0) : 0, $orgs), true) ? 'yes' : 'NO') . ')' : 'unset'));
        $cRead = is_array($clients);
        if (!$cRead) $extraMissed++;
        line('  id | selected | quoting pick | clients filed there (leads · others)' . ($cRead ? '' : ' — NOT READ: the client list was not read'));
        foreach ($orgs as $o) {
            if (!is_array($o)) continue;
            $id = (int)($o['id'] ?? 0);
            line(sprintf('  %d | %s | %s | %s · %s', $id, array_key_exists('selected', $o) ? (!empty($o['selected']) ? 'yes' : 'no') : 'absent',
                         ($qo['on'] && $qo['error'] === '' && (int)$qo['id'] === $id) ? 'yes' : 'no', $cRead ? (string)($byOrg[$id]['lead'] ?? 0) : '?', $cRead ? (string)($byOrg[$id]['client'] ?? 0) : '?'));
        }
        if (isset($byOrg[0])) line(sprintf('  clients with no organization: %d · %d', $byOrg[0]['lead'] ?? 0, $byOrg[0]['client'] ?? 0));
    }
    $attrs = $crm->get('custom-attributes');
    if (!is_array($attrs) || ($attrs !== [] && array_keys($attrs) !== range(0, count($attrs) - 1))) {
        $e = $crm->getLastError();
        line('  custom attributes: NOT READ (' . (isset($e['http_code']) ? 'HTTP ' . (int)$e['http_code'] : 'no answer') . ')'); $extraMissed++;
    } else {
        line(sprintf('  %d custom attribute(s): id | key | type | name set', count($attrs)));
        $ls = []; $near = 0;
        foreach ($attrs as $a) {
            if (!is_array($a)) continue;
            $key = (string)($a['key'] ?? '');
            line(sprintf('    %d | %s | %s | %s', (int)($a['id'] ?? 0), preg_match('/^[A-Za-z][A-Za-z0-9_]{0,39}$/', $key) ? $key : '(unprintable key)',
                         preg_match('/^[a-z]{1,20}$/', (string)($a['attributeType'] ?? '')) ? $a['attributeType'] : '(other)', trim((string)($a['name'] ?? '')) !== '' ? 'yes' : 'no'));
            if ($key === 'leadSource') $ls[] = $a;
            elseif (strtolower($key) === 'leadsource' || strtolower((string)preg_replace('/[^A-Za-z0-9]/', '', (string)($a['name'] ?? ''))) === 'leadsource') $near++;
        }
        $lsLine = count($ls) . ' with key leadSource';
        if (count($ls) === 1) {
            $a = $ls[0];
            $lsLine .= sprintf(': id %d (8 expected: %s), type %s, shown in the client zone %s', (int)($a['id'] ?? 0), (int)($a['id'] ?? 0) === 8 ? 'yes' : 'NO',
                               ($a['attributeType'] ?? '') === 'client' ? 'client' : 'NOT client', array_key_exists('clientZoneVisible', $a) ? (!empty($a['clientZoneVisible']) ? 'yes' : 'no') : 'not in the answer');
        } elseif (count($ls) > 1) $lsLine .= ' — AMBIGUOUS: the design never picks one';
        line('  ' . $lsLine . '; near misses (another spelling) ' . $near);
        if (is_array($clients)) {
            $withVal = ['lead' => 0, 'client' => 0]; $noAttrs = 0;
            foreach ($clients as $cl) {
                if (!is_array($cl)) continue;
                if (!array_key_exists('attributes', $cl)) { $noAttrs++; continue; }
                foreach ((array)$cl['attributes'] as $a) if (is_array($a) && (string)($a['key'] ?? '') === 'leadSource' && trim((string)($a['value'] ?? '')) !== '') { $withVal[!empty($cl['isLead']) ? 'lead' : 'client']++; break; }
            }
            line(sprintf('  clients with a leadSource value: %d leads · %d others; client rows carrying no attributes: %d', $withVal['lead'], $withVal['client'], $noAttrs));
        }
    }
    require_once $root . '/lib/WebhookRegistrar.php';
    $eps = $crm->get('webhooks/endpoints');
    if (!is_array($eps) || ($eps !== [] && array_keys($eps) !== range(0, count($eps) - 1))) {
        $e = $crm->getLastError();
        line('  webhook endpoints: NOT READ (' . (isset($e['http_code']) ? 'HTTP ' . (int)$e['http_code'] : 'no answer') . ') — this uCRM may not list them through the API; not counted as a failure');
    } else {
        line(sprintf('  %d webhook endpoint(s): id | active | routes to this plugin | events | client.add | required events missing', count($eps)));
        $dir = basename($root);
        foreach ($eps as $ep) {
            if (!is_array($ep)) continue;
            $types = array_map('strval', (array)($ep['eventTypes'] ?? []));
            $any = !empty($ep['anyEvent']) || $types === [];
            line(sprintf('    %d | %s | %s | %s | %s | %d', (int)($ep['id'] ?? 0), !empty($ep['isActive']) ? 'yes' : 'no',
                         WebhookRegistrar::routesToPlugin((string)($ep['url'] ?? ''), $dir) ? 'yes' : 'no', $any ? 'any' : count($types) . ' listed',
                         ($any || in_array('client.add', $types, true)) ? 'yes' : 'no', count(WebhookRegistrar::missingEvents($ep))));
        }
    }
}

head('N-HL11 — does uCRM post client.add to the plugin, and what did the welcome do? (last 30 days)');
$recvIds = [];
$logOld = null;
(function () use ($data, $config, $root, &$recvIds, &$logOld) {
    $p = $data . '/webhook_log.json';
    if (!is_file($p)) { line('  the webhook log: no file'); return; }
    if (!is_readable($p)) { line('  the webhook log: not readable'); $GLOBALS['extraMissed']++; return; }
    $L = json_decode((string)@file_get_contents($p), true);
    if (!is_array($L)) { line('  the webhook log: not JSON'); $GLOBALS['extraMissed']++; return; }
    require_once $root . '/lib/timezone.php';
    $zone = dn_tz($config);
    $since = (new DateTime('now', new DateTimeZone($zone)))->modify('-30 days')->format('Y-m-d H:i:s');
    $old = null; $new = null; $by = []; $uuids = [];
    foreach ($L as $e) {
        if (!is_array($e)) continue;
        $at = (string)($e['received_at'] ?? '');
        if (!preg_match('/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/', $at)) continue;
        $old = $old === null || $at < $old ? $at : $old; $new = $new === null || $at > $new ? $at : $new;
        if ($at < $since) continue;
        $d = substr($at, 0, 10); $ev = (string)($e['event'] ?? ''); $msg = (string)($e['message'] ?? '');
        $add = in_array($ev, ['client.add', 'CLIENT_ADD'], true);
        if ($add && preg_match('/^Received UCRM webhook: (client\.add|CLIENT_ADD)$/', $msg)) {
            $by[$d]['recv'] = ($by[$d]['recv'] ?? 0) + 1;
            $u = (string)($e['data']['uuid'] ?? ''); if ($u !== '') $uuids[$d][$u] = true;
            $eid = (int)($e['data']['entity_id'] ?? 0); if ($eid > 0) $recvIds[$eid] = true;
        }
        if ($add && strpos($msg, 'Welcome sent to ') === 0) $by[$d]['sent'] = ($by[$d]['sent'] ?? 0) + 1;
        if ($add && preg_match('/^Welcome for #\d+: this uCRM event was delivered again/', $msg)) $by[$d]['again'] = ($by[$d]['again'] ?? 0) + 1;
        if ($add && strpos($msg, 'KYC-registered client — welcome already sent by plugin') === 0) $by[$d]['kyc'] = ($by[$d]['kyc'] ?? 0) + 1;
        if ($ev === 'auth_failed') $by[$d]['auth'] = ($by[$d]['auth'] ?? 0) + 1;
    }
    $logOld = $old;
    line(sprintf('  the webhook log holds %d entries (it keeps the newest 300), from %s to %s (%s)', count($L), substr((string)$old, 0, 16) ?: '-', substr((string)$new, 0, 16) ?: '-', $zone));
    if ($old !== null && $old > $since) line('  it reaches back only to ' . substr($old, 0, 16) . ': that day is PARTIAL and the days before it are UNKNOWN, not zero');
    ksort($by);
    line('  day | client.add received | distinct events | welcome logged as sent | delivered again, not sent | KYC, not sent | refused at authentication (any event)');
    foreach ($by as $d => $c) line(sprintf('  %s | %d | %d | %d | %d | %d | %d', $d, $c['recv'] ?? 0, count($uuids[$d] ?? []), $c['sent'] ?? 0, $c['again'] ?? 0, $c['kyc'] ?? 0, $c['auth'] ?? 0));
    if ($by === []) line('  none in the window');
})();
section(function () use ($pdo, $has, $config, $root) {
    if ($pdo === null) { line('  the book: NOT READ'); return; }
    require_once $root . '/lib/timezone.php';
    $since = (new DateTime('now', new DateTimeZone(dn_tz($config))))->modify('-30 days')->format('Y-m-d H:i:s');
    if ($has('notification_audit_log')) {
        $q = $pdo->prepare("SELECT substr(sent_at,1,10) d, SUM(success = 1) ok, SUM(success = 0) bad FROM notification_audit_log
                             WHERE event = 'event_client_add' AND sent_at >= ? GROUP BY d ORDER BY d");
        $q->execute([$since]); $rows = $q->fetchAll(PDO::FETCH_ASSOC);
        line('  welcomes handed to WhatsApp (notification_audit_log, the plugin\'s day): ' . ($rows === [] ? 'none' : ''));
        foreach ($rows as $r) line(sprintf('    %s | accepted %d | failed %d', $r['d'], (int)$r['ok'], (int)$r['bad']));
        $q = $pdo->prepare("SELECT COUNT(*) FROM notification_audit_log WHERE event = 'event_client_add_suppressed_optout' AND sent_at >= ?");
        $q->execute([$since]);
        line('  welcomes held by an opt-out: ' . (int)$q->fetchColumn());
    } else line('  no notification_audit_log table');
    if ($has('wa_messages')) {
        $n = (int)$pdo->query("SELECT COUNT(*) FROM wa_messages WHERE event_key = 'event_client_add' AND direction = 'out' AND sent_at >= datetime('now','-30 days')")->fetchColumn();
        line('  welcome copies stored in conversations (UTC, 30 days): ' . $n);
    }
    if ($has('notification_dedup')) {
        $q = $pdo->prepare("SELECT COUNT(*) FROM notification_dedup WHERE dedup_key GLOB 'EVT:*:welcome' AND sent_at >= ?");
        $q->execute([$since]);
        line('  one-welcome-per-event claims (30 days): ' . (int)$q->fetchColumn());
    }
});
if (isset($clients) && is_array($clients)) {
    $cut = gmdate('Y-m-d', time() - 30 * 86400); $reg = [];
    foreach ($clients as $cl) {
        if (!is_array($cl)) continue;
        $d = substr(trim((string)($cl['registrationDate'] ?? '')), 0, 10);
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $d) || $d < $cut) continue;
        $reg[$d][!empty($cl['isLead']) ? 'lead' : 'client'] = ($reg[$d][!empty($cl['isLead']) ? 'lead' : 'client'] ?? 0) + 1;
        if (isset($recvIds[(int)($cl['id'] ?? 0)])) $reg[$d]['seen'] = ($reg[$d]['seen'] ?? 0) + 1;
    }
    ksort($reg);
    $tl = 0; $tc = 0;
    foreach ($reg as $c) { $tl += $c['lead'] ?? 0; $tc += $c['client'] ?? 0; }
    line(sprintf('  uCRM clients registered in 30 days (registrationDate): %d leads · %d others', $tl, $tc));
    if ($logOld === null) line('  the webhook log holds nothing to compare them with');
    else {
        // The log's oldest day is partial (it keeps 300 entries), so only the days after it are compared.
        line('  on the days the webhook log fully covers (after ' . substr($logOld, 0, 10) . '): registered (leads · others) | of which a client.add reached the plugin\'s log');
        $any = false;
        foreach ($reg as $d => $c) if ($d > substr($logOld, 0, 10)) { $any = true; line(sprintf('    %s | %d · %d | %d', $d, $c['lead'] ?? 0, $c['client'] ?? 0, $c['seen'] ?? 0)); }
        if (!$any) line('    none: the log does not fully cover any day with a registration');
    }
}

head('N-HL12 — how often master runs (the plugin\'s own records; the server\'s crontab is read separately)');
section(function () use ($pdo, $has) {
    if ($pdo === null || !$has('master_schedule')) { line('  ' . ($pdo === null ? 'NOT READ' : 'no master_schedule table')); return; }
    $s = json_decode((string)$pdo->query('SELECT data FROM master_schedule WHERE id = 0')->fetchColumn(), true);
    if (!is_array($s)) { line('  master_schedule is empty or not JSON'); return; }
    $now = time(); $starts = []; $running = 0;
    foreach ($s as $job => $r) {
        if (!is_array($r)) continue;
        $t = (int)($r['last_run'] ?? 0);
        if ($t > $now - 3600 && $t <= $now + 60) $starts[$t] = true;
        if ((int)($r['duration_ms'] ?? 0) === -1) $running++;
    }
    ksort($starts); $ts = array_keys($starts); $g = [];
    for ($i = 1; $i < count($ts); $i++) $g[] = $ts[$i] - $ts[$i - 1];
    $ep = (int)($s['event_processor']['last_run'] ?? 0); $ws = (int)($s['wa_sync']['last_run'] ?? 0);
    line(sprintf('  last cycle started %s s ago (event_processor); last wa_sync %s s ago; jobs marked running %d',
                 $ep > 0 ? (string)max(0, $now - $ep) : '-', $ws > 0 ? (string)max(0, $now - $ws) : '-', $running));
    line(sprintf('  distinct latest-run times across jobs in the last hour %d (one per job at most: a lower bound, not a cycle count); gaps between them: %s', count($ts), gapsLine($g)));
});
(function () use ($root, $data, $config) {
    $p = $root . '/data/plugin.log';
    if (!is_file($p)) { line('  uCRM\'s plugin log: no file'); return; }
    if (!is_readable($p)) { line('  uCRM\'s plugin log: not readable by the book\'s owner'); $GLOBALS['extraMissed']++; return; }
    $fh = @fopen($p, 'rb'); if ($fh === false) { line('  uCRM\'s plugin log: could not be opened'); $GLOBALS['extraMissed']++; return; }
    $size = (int)@filesize($p); if ($size > 32 * 1048576) { fseek($fh, $size - 32 * 1048576); fgets($fh); }
    require_once $root . '/lib/timezone.php';
    $z = new DateTimeZone(dn_tz());
    $now = time(); $ts = []; $wa = 0; $crmN = 0; $longest = 0; $budget = 0; $first = null;
    while (($l = fgets($fh)) !== false) {
        if (preg_match('/^\[(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})\] \[master\] Cycle complete in (\d+)s\. Jobs run: (.*)$/', rtrim($l), $m)) {
            $dt = DateTime::createFromFormat('!Y-m-d H:i:s', $m[1], $z);
            if ($dt !== false && $first === null) $first = $dt->getTimestamp();
            if ($dt === false || $dt->getTimestamp() < $now - 86400) continue;
            $ts[] = $dt->getTimestamp(); $jobs = explode(', ', trim($m[3]));
            if (in_array('wa_sync', $jobs, true)) $wa++;
            if (in_array('crm_sync', $jobs, true)) $crmN++;
            $longest = max($longest, (int)$m[2]);
        } elseif (strpos($l, '] [master] BUDGET EXCEEDED') !== false) $budget++;
    }
    fclose($fh);
    sort($ts); $g = [];
    for ($i = 1; $i < count($ts); $i++) $g[] = $ts[$i] - $ts[$i - 1];
    line(sprintf('  uCRM\'s plugin log, last 24 h: %d cycles logged; gaps %s', count($ts), gapsLine($g)));
    line('  (it holds only cycles uCRM itself started; a crontab\'s cycles do not reach it, so look at the gaps above and N-HL13 for those)');
    if ($first === null) line('  no master line in the part read');
    elseif ($first > $now - 86400) line('  the oldest master line read is from ' . kdate($first) . ': the 24 hours before it are UNKNOWN, not zero');
    line(sprintf('  cycles that ran wa_sync %d of %d, crm_sync %d of %d; the longest %d s; budget exceeded %d; the newest %s',
                 $wa, count($ts), $crmN, count($ts), $longest, $budget, $ts === [] ? '-' : kdate(end($ts))));
})();
(function () use ($data) {
    $hb = $data . '/heartbeat.log'; $t = [];
    if (is_file($hb) && is_readable($hb)) {
        foreach ((array)@file($hb) as $l) if (preg_match('/^\[(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})\] Heartbeat OK\.$/', rtrim((string)$l), $m)) {
            $dt = DateTime::createFromFormat('!Y-m-d H:i:s', $m[1], new DateTimeZone('UTC')); if ($dt !== false) $t[] = $dt->getTimestamp();
        }
        sort($t); $g = []; for ($i = 1; $i < count($t); $i++) $g[] = $t[$i] - $t[$i - 1];
        line(sprintf('  uCRM\'s tick (heartbeat.log): %d runs held; gaps %s', count($t), gapsLine($g)));
    } else { line('  uCRM\'s tick (heartbeat.log): ' . (is_file($hb) ? 'not readable' : 'no file')); if (is_file($hb)) $GLOBALS['extraMissed']++; }
    $lk = $data . '/cron_master.lock';
    line('  master\'s lock last touched: ' . (is_file($lk) ? max(0, time() - (int)filemtime($lk)) . ' s ago (any driver)' : 'no lock file'));
    $pb = $data . '/piggyback_last_run.txt';
    line('  the admin-page piggyback last ran: ' . (is_file($pb) ? max(0, time() - (int)trim((string)@file_get_contents($pb))) . ' s ago' : 'never (no file)'));
})();
// ── N-QF1 to N-QF12 (root wip/design-5.18.107/78-…-5-18-108-draft.md §QF.10.3): Part QF, the quotation's fields ───────
// Read only, like everything above. Prints counts, codes, product and plan names, prices, ids, and setting texts as their
// length and a sha256 prefix: never a name, a phone number, an e-mail, the merchant id, a message or a settings text.
$qfMissed = 0;
$qfNot = function (string $why) use (&$qfMissed): void { line('  NOT READ — ' . $why); $qfMissed++; };
$qfOk = true;
foreach (['ShopCatalogue', 'PublicPriceFeed', 'UcrmCatalogue'] as $lib) {
    if (!is_file($root . '/lib/' . $lib . '.php')) { $qfOk = false; continue; }
    require_once $root . '/lib/' . $lib . '.php';
}
/** A product or plan name as uCRM spells it: control characters out, at most 80 characters, quoted. */
$qfName = function ($s): string { return '"' . mb_substr(preg_replace('/[\x00-\x1F\x7F]/', '', (string)$s), 0, 80) . '"'; };
$qfMoney = function ($v): string {
    if ($v === null || $v === '' || !is_numeric($v)) return 'no price';
    $f = (float)$v;
    return 'UGX ' . (floor($f) == $f ? number_format($f, 0, '.', ',') : number_format($f, 2, '.', ','));
};
$qfWhole = function ($v): bool { return is_numeric($v) && (float)$v > 0 && floor((float)$v) == (float)$v; };
$qfYn = function ($v): string { return $v === null ? 'absent' : (is_bool($v) ? ($v ? 'yes' : 'no') : (is_scalar($v) ? (string)$v : 'not a single value')); };
$qfMonth = function (array $plan): ?float {   // the 1-month period's price, as ConnectionQuote and DishNetTools read it
    foreach ((array)($plan['periods'] ?? []) as $per) {
        if (is_array($per) && (!isset($per['enabled']) || $per['enabled']) && (int)($per['period'] ?? 0) === 1 && isset($per['price']) && is_numeric($per['price'])) return (float)$per['price'];
    }
    return null;
};
$qfFees = ['regulatory fee' => 'Regulatory Fee', 'support charges' => 'Support Charges'];
$qfFeeRows = ['regulatory fee' => [], 'support charges' => []];
$qfProducts = null; $qfPlans = null; $qfResPlans = [];

head('N-QF1 — the two fee products in uCRM (Regulatory Fee, Support Charges), and products that look like them');
if (!$qfOk) $qfNot('the installed plugin lacks ShopCatalogue, PublicPriceFeed or UcrmCatalogue');
elseif (!$crmOk) $qfNot('uCRM is not configured');
else {
    [$qfProducts, $note] = pages($crm, 'products', 200);
    if ($qfProducts === null) $qfNot('uCRM products: ' . $note);
    else {
        if ($note !== '') { line('  NOTE: ' . $note); $partial = true; }
        $like = [];
        foreach ($qfProducts as $p) {
            $k = ShopCatalogue::nameKey((string)($p['name'] ?? ''));
            if (isset($qfFeeRows[$k])) $qfFeeRows[$k][] = $p;
            elseif (preg_match('/regulatory|support|\bucc\b/', $k)) $like[] = $p;
        }
        $setup = function (string $k, array $rows) use ($qfWhole): string {
            if (count($rows) !== 1) return count($rows) === 0 ? 'MISSING' : 'NOT ONE ROW (' . count($rows) . ' rows)';
            $p = $rows[0]; $why = [];
            if (!$qfWhole($p['price'] ?? null)) $why[] = 'the price is not a whole positive number';
            if (!empty($p['taxable']) || !empty($p['taxId'])) $why[] = 'taxable';
            $lab = trim((string)($p['invoiceLabel'] ?? ''));
            if ($lab !== '' && ShopCatalogue::nameKey($lab) !== $k) $why[] = 'the invoice label differs from the name';
            return $why === [] ? 'one row, passes' : 'one row, FAILS: ' . implode(', ', $why);
        };
        $r1 = $setup('regulatory fee', $qfFeeRows['regulatory fee']); $r2 = $setup('support charges', $qfFeeRows['support charges']);
        line('  both fee products exist and pass the set-up conditions (§QF.9 step 5): ' . (($r1 === 'one row, passes' && $r2 === 'one row, passes') ? 'YES' : 'NO')
            . ' — Regulatory Fee: ' . $r1 . '; Support Charges: ' . $r2);
        line('  ' . count($qfProducts) . ' products read. id | exact name | price | whole | unit | taxable | taxId set | invoice label');
        foreach (array_merge($qfFeeRows['regulatory fee'], $qfFeeRows['support charges'], $like) as $p) {
            $lab = trim((string)($p['invoiceLabel'] ?? ''));
            line(sprintf('  %s | %s | %s | %s | %s | %s | %s | %s', (int)($p['id'] ?? 0), $qfName($p['name'] ?? ''), $qfMoney($p['price'] ?? null),
                $qfWhole($p['price'] ?? null) ? 'yes' : 'NO', array_key_exists('unit', $p) ? $qfName($p['unit']) : 'absent',
                $qfYn($p['taxable'] ?? null), empty($p['taxId']) ? 'no' : 'yes',
                $lab === '' ? 'empty' : (ShopCatalogue::nameKey($lab) === ShopCatalogue::nameKey((string)($p['name'] ?? '')) ? 'equal to the name' : 'DIFFERENT')));
        }
        if ($qfFeeRows['regulatory fee'] === [] && $qfFeeRows['support charges'] === [] && $like === []) line('  no product is named like either fee');
    }
}

head('N-QF2 — every Residential service plan, active and inactive: id | name | active | 1-month price | taxable | every key naming "tax"');
if (!$qfOk || !$crmOk) $qfNot('see N-QF1');
else {
    [$qfPlans, $note] = pages($crm, 'service-plans', 200);
    if ($qfPlans === null) $qfNot('uCRM service plans: ' . $note);
    else {
        if ($note !== '') { line('  NOTE: ' . $note); $partial = true; }
        $want = [PublicPriceFeed::planKey('Residential (up to 350 Mbps)') => 'Residential', PublicPriceFeed::planKey('Starlink Residential Lite ( up to 100 Mbps)') => 'Residential Lite'];
        $per = [];
        foreach ($qfPlans as $p) {
            $k = PublicPriceFeed::planKey((string)($p['name'] ?? ''));
            if (!isset($want[$k])) continue;
            $qfResPlans[(int)($p['id'] ?? 0)] = ['name' => (string)($p['name'] ?? ''), 'month' => $qfMonth($p), 'which' => $want[$k]];
            $per[$want[$k]] = ($per[$want[$k]] ?? 0) + 1;
            $tax = [];
            foreach ($p as $key => $v) if (is_string($key) && stripos($key, 'tax') !== false) $tax[] = $key . '=' . (is_scalar($v) || $v === null ? $qfYn($v) : 'a list');
            foreach (['taxable', 'taxId'] as $key) if (!array_key_exists($key, $p)) $tax[] = $key . '=absent';
            line(sprintf('  %d | %s | %s | %s | %s', (int)($p['id'] ?? 0), $qfName($p['name'] ?? ''),
                array_key_exists('isActive', $p) ? ($p['isActive'] ? 'yes' : 'NO') : 'yes (no flag)', $qfMoney($qfMonth($p)), implode(', ', $tax)));
        }
        line('  ' . count($qfPlans) . ' service plans read; Residential: ' . ($per['Residential'] ?? 0) . ', Residential Lite: ' . ($per['Residential Lite'] ?? 0)
            . ' (two or more under one name is a twin: "then …" on the staff summary reads the last one, active or not)');
        line('  owner\'s prices (D3, 23 Nov): Residential UGX 285,185; Residential Lite UGX 203,704');
    }
}

head('N-QF3 — the kits, the mounts and the installation in uCRM: slug | id | exact name | price | taxable | taxId set');
if ($qfProducts === null) $qfNot('no product list (N-QF1)');
else {
    $cat = ShopCatalogue::load($root);
    foreach (['standard-kit', 'mini-kit', 'pivot-mount-standard', 'pivot-mount-mini'] as $slug) {
        $it = ShopCatalogue::bySlug($cat, $slug);
        if ($it === null) { line('  ' . $slug . ': not in catalogue.json'); continue; }
        $keys = array_map([ShopCatalogue::class, 'nameKey'], (array)$it['match']); $hits = 0;
        foreach ($qfProducts as $p) if (in_array(ShopCatalogue::nameKey((string)($p['name'] ?? '')), $keys, true)) {
            $hits++;
            line(sprintf('  %s | %d | %s | %s | %s | %s', $slug, (int)($p['id'] ?? 0), $qfName($p['name'] ?? ''), $qfMoney($p['price'] ?? null), $qfYn($p['taxable'] ?? null), empty($p['taxId']) ? 'no' : 'yes'));
        }
        if ($hits !== 1) line('  ' . $slug . ': ' . $hits . ' matching rows (exactly one is required)');
    }
    line('  for comparison: the 10 Dec staff quotation had the Standard kit at UGX 1,744,000, the installation at UGX 200,000 and the Standard mount at UGX 377,000;');
    line('  the 26 Nov reading (docs/76) had the Standard kit at UGX 3,200,000, the Mini kit at UGX 2,549,000, both mounts at UGX 377,000 and the installation at UGX 150,000');
}

$qfCat = null;
head('N-QF4 — the uCRM catalogue\'s installation record in force (the book), and its product in uCRM');
section(function () use ($pdo, $has, &$qfCat, $qfProducts, $qfName, $qfMoney, $qfOk) {
    if (!$qfOk) { line('  NOT READ — see N-QF1'); $GLOBALS['qfMissed']++; return; }
    if (!$has('ucrm_catalogue')) { line($pdo === null ? '  NOT READ' : '  no ucrm_catalogue table: the uCRM catalogue has never been set'); return; }
    $recs = [];
    foreach ($pdo->query('SELECT data FROM [ucrm_catalogue] ORDER BY id ASC')->fetchAll(PDO::FETCH_COLUMN) as $d) { $x = json_decode((string)$d, true); if (is_array($x)) $recs[] = $x; }
    $qfCat = UcrmCatalogue::fromRecords($recs, true);
    line('  records: ' . count($recs) . '; direct mode: ' . ($qfCat->direct() ? 'on' : 'off'));
    $pid = $qfCat->installProductId();
    if ($pid === null) { line('  no installation record in force (or two, which reads as none)'); return; }
    $rows = $qfProducts === null ? null : array_values(array_filter($qfProducts, function ($p) use ($pid) { return (int)($p['id'] ?? 0) === $pid; }));
    line('  the installation record names product ' . $pid . '; in uCRM: ' . ($rows === null ? 'not read' : (count($rows) === 1
        ? 'one row, ' . $qfName($rows[0]['name'] ?? '') . ', ' . $qfMoney($rows[0]['price'] ?? null) : count($rows) . ' rows (exactly one is required)')));
});

head('N-QF5 — the standard quotations in force (the book): record | plan (service plan, product) | items (product × quantity) | installation | carries the fees');
section(function () use (&$qfCat, $qfFeeRows, $qfProducts) {
    if ($qfCat === null) { line('  not read: no catalogue (N-QF4)'); return; }
    $feeIds = [];
    foreach ($qfFeeRows as $k => $rows) if (count($rows) === 1) $feeIds[$k] = (int)($rows[0]['id'] ?? 0);
    $n = 0;
    foreach ($qfCat->standards() as $s) {
        $n++;
        $hw = [];
        $has = ['regulatory fee' => 0, 'support charges' => 0];
        foreach ((array)($s['hw'] ?? []) as $h) {
            $p = (int)($h['p'] ?? 0); $q = (int)($h['q'] ?? 0); $hw[] = $p . '×' . $q;
            foreach ($feeIds as $k => $id) if ($id > 0 && $p === $id) $has[$k] = $q;
        }
        line(sprintf('  %d | %d, %d | %s | %s | Regulatory Fee %s; Support Charges %s', (int)($s['id'] ?? 0), (int)($s['plan']['sp'] ?? 0), (int)($s['plan']['p'] ?? 0),
            $hw === [] ? 'none' : implode(', ', $hw), !empty($s['install']) ? 'yes' : 'no',
            $feeIds === [] ? ($qfProducts === null ? 'not checked (uCRM products not read)' : 'not checked (no single fee product)') : ($has['regulatory fee'] ? '×' . $has['regulatory fee'] : 'NO'),
            $feeIds === [] ? 'not checked' : ($has['support charges'] ? '×' . $has['support charges'] . ($has['support charges'] === 1 ? ' (the plan line\'s quantity)' : ' (NOT the plan line\'s quantity, 1)') : 'NO')));
    }
    if ($n === 0) line('  none in force');
});

head('N-QF6 — settings (a text as its length and sha256 prefix; a number or link only as set or absent)');
(function () use ($config) {
    $txt = function (string $k) use ($config): string {
        if (!array_key_exists($k, $config)) return 'absent';
        $v = (string)(is_scalar($config[$k]) ? $config[$k] : '');
        return $v === '' ? 'empty' : strlen($v) . ' bytes, sha256 ' . substr(hash('sha256', $v), 0, 12) . (trim($v) === 'omit' ? ' ("omit")' : '');
    };
    $flag = function (string $k) use ($config): string { if (!array_key_exists($k, $config)) return 'absent'; $v = $config[$k]; return is_bool($v) ? ($v ? 'true' : 'false') : (is_scalar($v) && preg_match('/^[A-Za-z0-9_.:-]{0,20}$/', (string)$v) ? (string)$v : 'set'); };
    $set = function (string $k) use ($config): string { return !array_key_exists($k, $config) ? 'absent' : (trim((string)(is_scalar($config[$k]) ? $config[$k] : 'x')) === '' ? 'empty' : 'set'); };
    foreach (['connection_quote_enabled', 'ai_hardware_expert', 'ai_sales_on_all_numbers', 'quoted_no_prices_enabled', 'quote_tracking_enabled',
              'ai_burst_merge_enabled', 'followup_enabled'] as $k) line(sprintf('  %-28s %s', $k, $flag($k)));
    foreach (['connection_quote_transport', 'connection_quote_tax_line', 'connection_quote_closing', 'ai_fact_prices', 'ai_fact_kit_taxes', 'ai_fact_payment'] as $k)
        line(sprintf('  %-28s %s', $k, $txt($k)));
    foreach (['pay_airtel_merchant', 'shopbot_ai_url'] as $k) line(sprintf('  %-28s %s', $k, $set($k)));
    $ex = $config['public_price_exclude'] ?? null;
    $names = is_array($ex) ? $ex : (is_string($ex) && trim($ex) !== '' ? preg_split('/[\n,;]+/', $ex) : []);
    $names = array_values(array_filter(array_map(function ($s) { return mb_substr(preg_replace('/[\x00-\x1F\x7F]/', '', trim((string)$s)), 0, 60); }, (array)$names), 'strlen'));
    line(sprintf('  %-28s %s', 'public_price_exclude', $ex === null ? 'absent' : ($names === [] ? 'empty' : count($names) . ' name(s): "' . implode('", "', $names) . '"')));
})();

head('N-QF7 — uCRM quotations of the last 60 days that carry a fee line: fee | unit text | quantity | lines');
if (!$qfOk || !$crmOk) $qfNot('see N-QF1');
else {
    [$quotes, $note] = pages($crm, 'quotes?createdDateFrom=' . gmdate('Y-m-d', time() - 60 * 86400), 100, 50);
    if ($quotes === null) $qfNot('uCRM quotations: ' . $note);
    else {
        if ($note !== '') { line('  NOTE: ' . $note); $partial = true; }
        $feeIds = [];
        foreach ($qfFeeRows as $k => $rows) foreach ($rows as $r) $feeIds[(int)($r['id'] ?? 0)] = $k;
        $resKeys = array_map(function ($p) { return PublicPriceFeed::planKey($p['name']); }, $qfResPlans);
        $c = []; $withFee = 0; $planQty = 0; $old = 0;
        foreach ($quotes as $qt) {
            $cd = strtotime((string)($qt['createdDate'] ?? '')); if ($cd !== false && $cd < time() - 60 * 86400) { $old++; continue; }
            $any = false; $big = false;
            foreach ((array)($qt['items'] ?? []) as $it) {
                if (!is_array($it)) continue;
                $k = ShopCatalogue::nameKey((string)($it['label'] ?? ''));
                $fee = isset($qfFeeRows[$k]) ? $k : ($feeIds[(int)($it['productId'] ?? 0)] ?? null);
                if ($fee !== null) {
                    $any = true;
                    $u = array_key_exists('unit', $it) ? mb_substr(preg_replace('/[\x00-\x1F\x7F]/', '', (string)$it['unit']), 0, 20) : 'absent';
                    $q = is_numeric($it['quantity'] ?? null) ? (string)(0 + $it['quantity']) : '?';
                    $c[$qfFees[$fee] . ' | ' . $u . ' | ' . $q] = ($c[$qfFees[$fee] . ' | ' . $u . ' | ' . $q] ?? 0) + 1;
                }
                if (in_array(PublicPriceFeed::planKey((string)($it['label'] ?? '')), $resKeys, true) && (float)($it['quantity'] ?? 1) > 1) $big = true;
            }
            if ($any) $withFee++;
            if ($big) $planQty++;
        }
        ksort($c);
        foreach ($c as $k => $n) line('  ' . $k . ' | ' . $n);
        line('  ' . (count($quotes) - $old) . ' quotation(s) of the last 60 days read (' . $old . ' older one(s) the filter let through, skipped); with a fee line: ' . $withFee
            . '; with a Residential plan line of quantity above 1: ' . $planQty);
    }
}

head('N-QF8 — the connection quotation in the assistant\'s log (ai_platform.log, last 14 days, times as written): what | reason | times');
(function () use ($data) {
    $p = $data . '/ai_platform.log';
    if (!is_file($p)) { line('  no ai_platform.log'); return; }
    $fh = is_readable($p) ? @fopen($p, 'rb') : false;
    if ($fh === false) { line('  ai_platform.log not readable: NOT READ'); $GLOBALS['qfMissed']++; return; }
    $size = (int)@filesize($p);
    if ($size > 32 * 1048576) { fseek($fh, $size - 32 * 1048576); fgets($fh); }
    $since = gmdate('Y-m-d H:i:s', time() - 14 * 86400 + 3 * 3600);   // the later of the two zones the log mixes
    $c = [];
    $reason = function (string $r): string {   // ConnectionQuote's reasons name catalogue items, never a person; digits are dropped all the same
        $r = trim(preg_replace('/\d+/', '#', preg_replace('/[\x00-\x1F\x7F]/', '', $r)));
        return $r === '' ? '-' : mb_substr($r, 0, 100);
    };
    while (($l = fgets($fh)) !== false) {
        if (!preg_match('/^\[(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})\]/', $l, $m) || $m[1] < $since) continue;
        if (strpos($l, 'connection quotation placed') !== false) $k = 'placed | ' . (strpos($l, 'placed as the reply') !== false ? 'as the reply' : 'after the reply');
        elseif (preg_match('/connection quotation not offered — (.*)$/u', rtrim($l), $q)) $k = 'not offered | ' . $reason($q[1]);
        elseif (preg_match('/connection quotation refused at reply time — (.*)$/u', rtrim($l), $q)) $k = 'REFUSED at reply time | ' . $reason($q[1]);
        else continue;
        $c[$k] = ($c[$k] ?? 0) + 1;
    }
    fclose($fh);
    ksort($c);
    foreach ($c as $k => $n) line('  ' . $k . ' | ' . $n);
    if ($c === []) line('  no connection-quotation line in 14 days');
})();

/** §QF.6.4: the YES grammar, as designed. Returns null (not a YES), or the option: '1', '2', 'standard', 'mini' or 'not stated'. */
function qfYes(string $raw): ?string
{
    if (strpos($raw, '?') !== false) return null;
    $t = str_replace(["1\u{FE0F}\u{20E3}", "2\u{FE0F}\u{20E3}", "1\u{20E3}", "2\u{20E3}"], ['1', '2', '1', '2'], $raw);
    $t = mb_strtolower($t);
    $t = preg_replace('/[\p{P}\p{S}]+/u', ' ', $t);               // punctuation (and symbols, emoji) to a space, never removed
    $lines = []; $seen = [];
    foreach (preg_split('/\R/u', $t) as $ln) {
        $ln = trim(preg_replace('/[^\p{L}\p{N} ]+/u', '', preg_replace('/\s+/u', ' ', $ln)));
        if ($ln === '' || isset($seen[$ln])) continue;
        $seen[$ln] = true; $lines[] = $ln;
    }
    $t = implode(' ', $lines);
    if (mb_strlen($t) > 80) return null;
    $yesW = '(?:yes please|yes ok|yes okay|ok yes|okay yes|go ahead|proceed|yeah|yep|yea|sure|yes)';
    $t = preg_replace('/(?:' . $yesW . ' )+(?=' . $yesW . '\b)/u', '', $t);   // a run of yes words becomes one
    $t = preg_replace('/^(?:hi|hello|dear|good morning|good afternoon|good evening) /u', '', $t);
    $t = preg_replace('/(?: (?:please|thanks|thank you|sir|madam))+$/u', '', $t);
    $t = trim($t);
    if (mb_strlen($t) > 40) return null;
    $optW = '(?:option 1|option 2|opt 1|opt 2|no 1|no 2|standard kit|standard|mini kit|mini|one|two|1|2)';
    if (preg_match('/^' . $yesW . '$/u', $t)) return 'not stated';
    if (preg_match('/^' . $yesW . ' ?(1|2)$/u', $t, $m)) return $m[1];
    if (preg_match('/^(?:' . $yesW . ' (' . $optW . ')|(' . $optW . ') ' . $yesW . ')$/u', $t, $m)) {
        $o = $m[1] !== '' ? $m[1] : $m[2];
        if (preg_match('/1|one/', $o)) return '1';
        if (preg_match('/2|two/', $o)) return '2';
        return strpos($o, 'mini') !== false ? 'mini' : 'standard';
    }
    return null;
}

/** §QF.6.11: the payment claim, as designed. Returns 'phrase', 'txn_id', 'amount' (an amount-shaped token, refused) or null. */
function qfPaid(string $raw): ?string
{
    if (strpos($raw, '?') !== false) return null;
    $t = mb_strtolower(str_replace(["\u{2019}", "\u{2018}"], "'", $raw));
    $t = preg_replace('/[^\p{L}\p{N}\s.\'-]+/u', ' ', $t);                       // other punctuation and emoji
    $t = preg_replace('/(?<![\p{L}\p{N}])[.-]|[.-](?![\p{L}\p{N}])/u', ' ', $t);  // "." and "-" kept only between letters or digits
    $t = preg_replace("/(?<!\\p{L})'|'(?!\\p{L})/u", ' ', $t);                    // "'" kept only between letters
    $t = trim(preg_replace('/\s+/u', ' ', $t));
    if (mb_strlen($t) > 80) return null;
    $tok = '[a-z0-9.-]{8,30}';
    if (preg_match('/^' . $tok . '$/', $t)) {
        $core = preg_replace('/^(?:ugx|ush|shs|sh|ug)|(?:ugx|ush|shs|sh|ug)$/', '', $t);
        $core = preg_replace('/(?<=\d)x(?=\d)/', '', $core);
        $digits = preg_match_all('/\d/', $t); $letters = preg_match_all('/[a-z]/', $core);
        if ($digits >= 4 && $letters >= 2) return 'txn_id';
        if ($digits >= 4 && $core !== $t && $letters < 2) return 'amount';   // a currency word or an "x" multiplier was all the letters
        return null;                                                          // digits only, or a single letter: the model's
    }
    $stop = '(?:what|when|where|how|why|which|who|whose|can|could|should|shall|will|would|may|might|do|does|did|is|are|am|if|once|before|after|until|tomorrow|later|soon|going|not|no|never|yet|haven\'t|havent|hasn\'t|hasnt|didn\'t|didnt|can\'t|cant|won\'t|wont)';
    if (preg_match('/(?:^| )' . $stop . '(?: |$)/u', $t)) return null;
    $t = preg_replace('/^(?:hi|hello|dear|good morning|good afternoon|good evening) /u', '', $t);
    $t = preg_replace('/(?: (?:thanks|thank you|sir|madam))+$/u', '', $t);
    $verb = '(?:paid|sent the money|sent the payment|transferred the money|deposited the money|made the payment)';
    $form = '(?:paid|paid already|already paid|(?:i|we|i have|we have|i\'ve|we\'ve)(?: already)? ' . $verb . '|payment done|payment made|payment sent|payment completed|money sent)';
    $chan = '(?: (?:via airtel money|via airtel|on airtel|by airtel|through airtel|via mobile money|by bank|to your account))?';
    $ref  = '(?: (?:transaction id|id|ref|reference|txn) ' . $tok . ')?';
    return preg_match('/^' . $form . $chan . $ref . '$/u', $t) ? 'phrase' : null;
}

head('N-QF9 and N-QF12 — customer messages within 72 h after a placed connection quotation (the book, last 30 days): counts only');
section(function () use ($pdo, $has) {
    if (!$has('wa_messages')) { line($pdo === null ? '  NOT READ' : '  no message table'); return; }
    // A placed block is an assistant reply that carries the block's own last line (ConnectionQuote::render, 5.18.107).
    $placed = $pdo->query("SELECT conversation_id c, created_at t FROM wa_messages WHERE direction = 'out' AND role = 'assistant'
                             AND body LIKE '%*TOTAL WITH THE FIRST MONTH: %' AND created_at >= datetime('now', '-30 days') ORDER BY id")->fetchAll(PDO::FETCH_ASSOC);
    $st = $pdo->prepare("SELECT body FROM wa_messages WHERE conversation_id = ? AND direction = 'in' AND created_at > ? AND created_at <= datetime(?, '+72 hours')
                           AND (? IS NULL OR created_at <= ?) ORDER BY id");
    $yes = []; $paid = ['phrase' => 0, 'txn_id' => 0, 'amount' => 0]; $email = ['with "?" or a question word' => 0, 'without' => 0]; $tokens = 0; $all = 0;
    $byConv = [];
    foreach ($placed as $i => $p) $byConv[(int)$p['c']][] = (string)$p['t'];
    $emailPhrases = null;   // the e-mail classifier's own payment phrases, from the installed plugin (§QF.6.11)
    if (is_file($GLOBALS['root'] . '/lib/EmailIntentClassifier.php')) {
        require_once $GLOBALS['root'] . '/lib/EmailIntentClassifier.php';
        if (defined('EmailIntentClassifier::HARD_SIGNALS')) $emailPhrases = (array)(EmailIntentClassifier::HARD_SIGNALS['payment_claim'] ?? []);
    }
    foreach ($byConv as $cid => $times) {
        foreach ($times as $j => $t) {
            $next = $times[$j + 1] ?? null;   // a message after the next quotation belongs to that one
            $st->execute([$cid, $t, $t, $next, $next]);
            foreach ($st->fetchAll(PDO::FETCH_COLUMN) as $body) {
                $all++; $body = (string)$body;
                $y = qfYes($body); if ($y !== null) $yes[$y] = ($yes[$y] ?? 0) + 1;
                $pc = qfPaid($body); if ($pc !== null) $paid[$pc]++;
                $low = mb_strtolower($body);
                $hit = false; foreach ((array)$emailPhrases as $ph) if (strpos($low, (string)$ph) !== false) { $hit = true; break; }
                if ($hit && $pc === null) $email[(strpos($body, '?') !== false || preg_match('/\b(what|when|where|how|why|which|who|can|could|should|will|would|do|does|did|is|are)\b/', $low)) ? 'with "?" or a question word' : 'without']++;
                if ($pc === null && preg_match('/^\s*[A-Za-z0-9.-]{4,40}\s*$/', $body) && preg_match('/\d/', $body) && preg_match('/[A-Za-z]/', $body)) $tokens++;
            }
        }
    }
    line('  placed quotations: ' . count($placed) . ' in ' . count($byConv) . ' conversation(s); customer messages within 72 h after one: ' . $all);
    ksort($yes);
    line('  N-QF9 — taken as YES by the §QF.6.4 grammar: ' . ($yes === [] ? '0' : implode('; ', array_map(function ($k, $n) { return 'option ' . $k . ': ' . $n; }, array_keys($yes), $yes))));
    line('  N-QF12 — payment claims: as a phrase ' . $paid['phrase'] . '; as an ID-shaped token ' . $paid['txn_id'] . '; amount-shaped tokens refused ' . $paid['amount']
        . '; e-mail payment phrases the new test refuses: ' . ($emailPhrases === null ? 'not read (no classifier in the installed plugin)' : $email['with "?" or a question word'] . ' with "?" or a question word, ' . $email['without'] . ' without')
        . '; other single tokens of letters and digits: ' . $tokens);
});

head('N-QF10 — the services on each Residential plan (uCRM; counts and amounts only)');
if (!$crmOk || $services === null || $qfPlans === null) $qfNot('needs the service list (N-E1) and the plans (N-QF2)');
elseif ($qfResPlans === []) line('  no Residential plan found in N-QF2');
else {
    $d3 = strtotime('2026-11-23T00:00:00+03:00');
    $mine = []; $startField = null; $statusCount = [];
    foreach ($services as $s) {
        $pid = (int)($s['servicePlanId'] ?? 0);
        if (!isset($qfResPlans[$pid])) continue;
        $code = is_numeric($s['status'] ?? null) ? (int)$s['status'] : -1;
        $statusCount[$pid][$code] = ($statusCount[$pid][$code] ?? 0) + 1;
        if ($code === 2) continue;   // ended
        foreach (['activeFrom', 'invoicingStart'] as $f) if ($startField === null && !empty($s[$f])) $startField = $f;
        $mine[(int)($s['id'] ?? 0)] = $s;
    }
    line('  start field used for the 23 Nov split: ' . ($startField ?? 'NOT READABLE (no activeFrom or invoicingStart on these services)'));
    $grp = function (array $s) use ($startField, $d3): string {
        $code = (int)($s['status'] ?? -1);
        $g = in_array($code, [1, 3], true) ? 'billing' : 'not yet billing (status ' . $code . ')';
        if ($startField === null) return $g;
        $t = strtotime((string)($s[$startField] ?? ''));
        return $g . ', ' . ($t === false ? 'start unknown' : ($t < $d3 ? 'started before 23 Nov' : 'started on or after 23 Nov'));
    };
    // The invoices of the last 62 days, once; each service's latest invoice line for it.
    [$inv, $note] = pages($crm, 'invoices?createdDateFrom=' . gmdate('Y-m-d', time() - 62 * 86400), 100, 100);
    if ($inv === null) { $qfNot('uCRM invoices: ' . $note); $inv = []; }
    elseif ($note !== '') { line('  NOTE: ' . $note); $partial = true; }
    $last = [];
    $feeIds = [];
    foreach ($qfFeeRows as $k => $rows) foreach ($rows as $r) $feeIds[(int)($r['id'] ?? 0)] = $k;
    $itemSid = false;
    foreach ($inv as $iv) {
        $cd = (string)($iv['createdDate'] ?? '');
        $sc = null; $disc = (is_numeric($iv['discount'] ?? null) && (float)$iv['discount'] > 0); $tax = !empty($iv['taxes']) || (is_numeric($iv['totalTaxAmount'] ?? null) && (float)$iv['totalTaxAmount'] > 0);
        $sids = [];
        foreach ((array)($iv['items'] ?? []) as $it) {
            if (!is_array($it)) continue;
            if (array_key_exists('serviceId', $it)) $itemSid = true;
            $tot = is_numeric($it['total'] ?? null) ? (float)$it['total'] : (is_numeric($it['price'] ?? null) ? (float)$it['price'] * (float)($it['quantity'] ?? 1) : null);
            if ($tot !== null && $tot < 0) $disc = true;
            if (stripos((string)($it['type'] ?? ''), 'discount') !== false) $disc = true;
            $k = ShopCatalogue::nameKey((string)($it['label'] ?? ''));
            if ($k === 'support charges' || ($feeIds[(int)($it['productId'] ?? 0)] ?? '') === 'support charges') $sc = ($sc ?? 0) + ($tot ?? 0);
            $sid = (int)($it['serviceId'] ?? 0);
            if ($sid > 0 && isset($mine[$sid]) && empty($it['serviceSurchargeId'])) $sids[$sid] = ($sids[$sid] ?? 0) + ($tot ?? 0);
        }
        foreach ($sids as $sid => $amt) if (!isset($last[$sid]) || strcmp($cd, $last[$sid]['cd']) > 0) $last[$sid] = ['cd' => $cd, 'amt' => $amt, 'sc' => $sc, 'disc' => $disc, 'tax' => $tax];
    }
    if (!$itemSid) line('  the invoice lines carry no serviceId: the amount per service is NOT READABLE');
    // The own-price field, only with a control (§QF.10.3): one service with it true at exactly the plan's price, one with it false.
    $own = null;
    $t1 = null; $f1 = null;
    foreach ($mine as $s) {
        if (!array_key_exists('hasIndividualPrice', $s)) continue;
        $pm = $qfResPlans[(int)$s['servicePlanId']]['month'];
        if ($s['hasIndividualPrice'] === true && $t1 === null && $pm !== null && is_numeric($s['individualPrice'] ?? null) && (float)$s['individualPrice'] == $pm) $t1 = $s;
        if ($s['hasIndividualPrice'] === false && $f1 === null) $f1 = $s;
    }
    if ($t1 !== null && $f1 !== null) {
        $own = 'hasIndividualPrice';
        line(sprintf('  own price field: hasIndividualPrice — control: service %d reads true (its own price equals the plan\'s), service %d reads false', (int)$t1['id'], (int)$f1['id']));
    } else line('  own price field: NOT READABLE (no pair of services that reads hasIndividualPrice true at the plan\'s price and false) — nothing is counted');
    foreach ($qfResPlans as $pid => $pl) {
        $sc = $statusCount[$pid] ?? []; ksort($sc);
        line(sprintf('  plan %d %s (1-month price %s) — services by status code: %s', $pid, $qfName($pl['name']), $qfMoney($pl['month']),
            $sc === [] ? 'none' : implode(', ', array_map(function ($c, $n) { return $c . ': ' . $n; }, array_keys($sc), $sc))));
        $groups = [];
        foreach ($mine as $sid => $s) if ((int)$s['servicePlanId'] === $pid) $groups[$grp($s)][] = $sid;
        ksort($groups);
        foreach ($groups as $g => $sids) {
            $amt = []; $mon = []; $none = 0; $disc = 0; $tax = 0; $scAmt = []; $ownN = ['true' => 0, 'false' => 0];
            foreach ($sids as $sid) {
                if ($own !== null) $ownN[($mine[$sid]['hasIndividualPrice'] ?? null) === true ? 'true' : 'false']++;
                $l = $last[$sid] ?? null;
                if ($l === null) { $none++; continue; }
                $k = $qfMoney($l['amt']); $amt[$k] = ($amt[$k] ?? 0) + 1;
                $m = substr($l['cd'], 0, 7); $mon[$m] = ($mon[$m] ?? 0) + 1;
                if ($l['disc']) $disc++;
                if ($l['tax']) $tax++;
                $sk = $l['sc'] === null ? 'none' : $qfMoney($l['sc']); $scAmt[$sk] = ($scAmt[$sk] ?? 0) + 1;
            }
            ksort($amt); ksort($mon); ksort($scAmt);
            line(sprintf('    %s: %d service(s)%s', $g, count($sids), $own !== null ? sprintf(' — own price: %d yes, %d no', $ownN['true'], $ownN['false']) : ''));
            line('      last recurring invoice, this plan\'s line: ' . ($amt === [] ? 'none' : implode('; ', array_map(function ($k, $n) { return $k . ' × ' . $n; }, array_keys($amt), $amt)))
                . ($none ? '; no invoice in 62 days: ' . $none : '') . ($mon === [] ? '' : ' — by month: ' . implode(', ', array_map(function ($k, $n) { return $k . ' ' . $n; }, array_keys($mon), $mon))));
            line('      on those invoices: with a discount ' . $disc . '; with a tax row ' . $tax . '; Support Charges line: '
                . ($scAmt === [] ? '-' : implode('; ', array_map(function ($k, $n) { return $k . ' × ' . $n; }, array_keys($scAmt), $scAmt))));
        }
    }
    line('  the next (upcoming) invoice: NOT READ — this reading knows no read-only uCRM path that shows it before it is issued');
}

head('N-QF11 — enquiry follow-ups closed "escalated" in the last 30 days (the book)');
section(function () use ($pdo, $has) {
    if (!$has('followups')) { line($pdo === null ? '  NOT READ' : '  no followups table'); return; }
    $n = (int)$pdo->query("SELECT COUNT(*) FROM followups WHERE close_reason = 'escalated' AND closed_at >= datetime('now', '-30 days')")->fetchColumn();
    $u = $has('followup_events') ? (int)$pdo->query("SELECT COUNT(DISTINCT f.id) FROM followups f JOIN followup_events e ON e.followup_id = f.id
            WHERE f.close_reason = 'escalated' AND f.closed_at >= datetime('now', '-30 days') AND lower(COALESCE(e.detail, '')) LIKE '%ucc%'")->fetchColumn() : null;
    line('  closed "escalated": ' . $n . '; of them with "ucc" in the recorded reason: ' . ($u === null ? 'not read (no followup_events table)' : $u));
});

// ── N-QF13 (root wip/design-5.18.107/78-…-5-18-108-draft.md §QF.11 QF-O15, §QF.12): the plan operation's readings ─────
// Read before the switch-on's plan operation and again after it. Ids, plan and surcharge names, prices, flags and counts
// only: a service's own surcharge label is typed by staff and may carry a customer's name, so it is compared, never printed.
$qfFlag = function (array $row, string $k): string {
    if (!array_key_exists($k, $row)) return 'absent';
    $v = $row[$k];
    return (is_scalar($v) || $v === null) ? (string)json_encode($v) : 'a list';
};
head('N-QF13 — every service plan\'s flags as uCRM returns them: id | name | isActive | archived | organizationId | public | 1-month price');
if (!$qfOk || !$crmOk || $qfPlans === null) $qfNot('needs the plans (N-QF2)');
else {
    $arch = []; $noFlag = 0; $orgs = [];
    foreach ($qfPlans as $p) {
        line(sprintf('  %d | %s | %s | %s | %s | %s | %s', (int)($p['id'] ?? 0), $qfName($p['name'] ?? ''), $qfFlag($p, 'isActive'), $qfFlag($p, 'archived'),
            $qfFlag($p, 'organizationId'), $qfFlag($p, 'public'), $qfMoney($qfMonth($p))));
        if (array_key_exists('archived', $p) && $p['archived'] === true) $arch[] = (int)($p['id'] ?? 0);
        if (!array_key_exists('archived', $p)) $noFlag++;
        $o = $qfFlag($p, 'organizationId'); $orgs[$o] = ($orgs[$o] ?? 0) + 1;
    }
    ksort($orgs);
    line('  ' . count($qfPlans) . ' plans; archived exactly true (5.18.108 leaves these out of the assistant\'s plan list and the price feed on Uganda): '
        . ($arch === [] ? '0' : count($arch) . ' (ids ' . implode(', ', $arch) . ')') . '; with no archived flag: ' . $noFlag
        . '; by organizationId: ' . implode(', ', array_map(function ($k, $n) { return $k . ' × ' . $n; }, array_keys($orgs), $orgs)));
    if ($arch === []) line('  no plan reads archived true: whether uCRM still lists a plan once it is archived is seen only after one is');
}

head('N-QF13 — the surcharges defined in uCRM: id | name | price | taxable | taxId set | invoice label');
$qfSur = null;
if (!$qfOk || !$crmOk) $qfNot('see N-QF1');
else {
    [$qfSur, $note] = pages($crm, 'surcharges', 200);
    if ($qfSur === null) $qfNot('uCRM surcharges: ' . $note);
    else {
        if ($note !== '') { line('  NOTE: ' . $note); $partial = true; }
        foreach ($qfSur as $s) {
            $lab = trim((string)($s['invoiceLabel'] ?? ''));
            line(sprintf('  %d | %s | %s | %s | %s | %s', (int)($s['id'] ?? 0), $qfName($s['name'] ?? ''), $qfMoney($s['price'] ?? null), $qfYn($s['taxable'] ?? null),
                empty($s['taxId']) ? 'no' : 'yes', $lab === '' ? 'empty' : (ShopCatalogue::nameKey($lab) === ShopCatalogue::nameKey((string)($s['name'] ?? '')) ? 'equal to the name' : 'DIFFERENT')));
        }
        $scs = array_values(array_filter($qfSur, function ($s) { return ShopCatalogue::nameKey((string)($s['name'] ?? '')) === 'support charges'; }));
        $prod = count($qfFeeRows['support charges']) === 1 ? ($qfFeeRows['support charges'][0]['price'] ?? null) : null;
        $cmp = function ($s) use ($qfMoney, $prod): string {
            $v = $s['price'] ?? null;
            return $qfMoney($v) . (($prod === null || !is_numeric($v) || !is_numeric($prod)) ? '' : ((float)$v == (float)$prod ? ' (equal to the product)' : ' (DIFFERENT from the product)'));
        };
        line('  ' . count($qfSur) . ' surcharge(s); named Support Charges: ' . count($scs)
            . ($scs === [] ? '' : ' at ' . implode(', ', array_map($cmp, $scs)))
            . '; the Support Charges product (N-QF1): ' . ($prod === null ? 'not one priced row' : $qfMoney($prod)));
    }
}

head('N-QF13 — the surcharges on the billing Residential and Residential Lite services (status 1 or 3), per plan: counts and amounts only');
if (!$qfOk || !$crmOk || $services === null || $qfPlans === null) $qfNot('needs the service list (N-E1) and the plans (N-QF2)');
elseif ($qfResPlans === []) line('  no Residential plan found in N-QF2');
else {
    $names = [];
    foreach ((array)$qfSur as $s) $names[(int)($s['id'] ?? 0)] = (string)($s['name'] ?? '');
    $per = []; $asked = 0; $read = 0; $failed = 0; $over = 0; $cap = 400; $why = '';
    foreach ($services as $s) {
        $pid = (int)($s['servicePlanId'] ?? 0);
        $code = is_numeric($s['status'] ?? null) ? (int)$s['status'] : -1;
        $sid = (int)($s['id'] ?? 0);
        if (!isset($qfResPlans[$pid]) || !in_array($code, [1, 3], true) || $sid <= 0) continue;
        $per[$pid]['n'] = ($per[$pid]['n'] ?? 0) + 1;
        if ($read === 0 && $failed >= 3) continue;   // uCRM refused the first three: this path is not answered here
        if ($asked >= $cap) { $over++; continue; }
        $asked++;
        $rows = $crm->get('clients/services/' . $sid . '/service-surcharges');
        if (!is_array($rows) || ($rows !== [] && array_keys($rows) !== range(0, count($rows) - 1))) {
            $failed++;
            if ($why === '') { $e = $crm->getLastError(); $why = isset($e['http_code']) ? 'HTTP ' . (int)$e['http_code'] : (isset($e['curl_error']) ? 'no connection' : 'no list'); }
            continue;
        }
        $read++;
        $per[$pid]['read'] = ($per[$pid]['read'] ?? 0) + 1;
        if ($rows === []) { $per[$pid]['none'] = ($per[$pid]['none'] ?? 0) + 1; continue; }
        if (count($rows) > 1) $per[$pid]['multi'] = ($per[$pid]['multi'] ?? 0) + 1;
        foreach ($rows as $r) {
            if (!is_array($r)) continue;
            $id = (int)($r['surchargeId'] ?? 0);
            $nm = isset($names[$id]) ? $qfName($names[$id]) : ($qfSur === null ? '(name not read)' : '(NOT in the surcharge list)');
            $k = 'surcharge ' . $id . ' ' . $nm . ' at ' . $qfMoney($r['price'] ?? null);
            $per[$pid]['with'][$k] = ($per[$pid]['with'][$k] ?? 0) + 1;
            $lab = trim((string)($r['invoiceLabel'] ?? ''));
            $lk = $lab === '' ? 'empty' : (!isset($names[$id]) ? 'not compared' : (ShopCatalogue::nameKey($lab) === ShopCatalogue::nameKey($names[$id]) ? 'equal' : 'different'));
            $per[$pid]['label'][$lk] = ($per[$pid]['label'][$lk] ?? 0) + 1;
        }
    }
    if ($read === 0 && $failed > 0) $qfNot('uCRM did not answer a service\'s surcharges (' . $why . ', ' . $failed . ' tried)');
    else {
        if ($failed > 0) { line('  NOTE: ' . $failed . ' service(s) whose surcharges uCRM did not answer (' . $why . '); the counts below leave them out'); $partial = true; }
        if ($over > 0)   { line('  NOTE: stopped after ' . $cap . ' services; ' . $over . ' not read, so the counts are partial'); $partial = true; }
        foreach ($qfResPlans as $pid => $pl) {
            $c = $per[$pid] ?? [];
            line(sprintf('  plan %d %s: %d billing service(s), %d read', $pid, $qfName($pl['name']), $c['n'] ?? 0, $c['read'] ?? 0));
            if (($c['read'] ?? 0) === 0) continue;
            line('    with no surcharge: ' . ($c['none'] ?? 0) . '; with two or more surcharge rows: ' . ($c['multi'] ?? 0));
            $w = $c['with'] ?? []; ksort($w);
            foreach ($w as $k => $n) line('    ' . $k . ': ' . $n . ' service row(s)');
            $l = $c['label'] ?? []; ksort($l);
            if ($l !== []) line('    each row\'s label against its surcharge\'s name: ' . implode(', ', array_map(function ($k, $n) { return $k . ' ' . $n; }, array_keys($l), $l)));
        }
    }
}

line(sprintf('  uCRM requests this run: %d GET, %d refused (refused must be 0)', $crm->gets, $crm->refused));

line();
if ($rc === 0 && ($partial || $emptyLists > 0 || $bookMissed > 0 || $extraMissed > 0 || $qfMissed > 0)) $rc = 3;
if ($services === null)   line('== done: uCRM was NOT READ — send the log anyway ==');
elseif ($partial)         line('== done: the uCRM counts are PARTIAL (see NOTE) — send the log anyway ==');
if ($emptyLists > 0)      line('== done: ' . $emptyLists . ' uCRM list(s) answered empty — INCONCLUSIVE ([] and {} decode alike) — send the log anyway ==');
if ($bookMissed > 0)      line('== done: ' . $bookMissed . ' section(s) of the book were NOT READ — send the log anyway ==');
if ($extraMissed > 0)     line('== done: ' . $extraMissed . ' reading(s) for Parts H to L were NOT READ — send the log anyway ==');
if ($qfMissed > 0)        line('== done: ' . $qfMissed . ' reading(s) for Part QF were NOT READ — send the log anyway ==');
if ($rc === 0)            line('== done: every section read ==');
exit($rc);
