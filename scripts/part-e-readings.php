<?php
declare(strict_types=1);
/**
 * part-e-readings.php — the production values 5.18.108 needs before it is built: Part E (root
 * wip/design-5.18.107/77-…-5-18-108-draft.md §Y.9: N-E1 to N-E4) and Parts V and U (§Z.1.5, §Z.2.4: N-V1 to N-V3,
 * N-U1). READ ONLY. Run by scripts/part-e-readings.sh inside
 * the plugin's container, as the book's owner, with the plugin's root and data directory as its two arguments.
 *
 * What it reads, and nothing else:
 *   - uCRM, through the plugin's own client (GET only): every service's status code, and every client's clientType and
 *     isLead;
 *   - the plugin's book (plugin.sqlite3), opened read-only: the channel registry's roles and hand-over settings, the
 *     conversation states, inbound message counts, and win-back's own traces (its claims, ledger rows and stored
 *     messages), as counts by day;
 *   - the plugin's settings (PluginConfig::read, which writes nothing) for eleven named keys;
 *   - ai_platform.log, for the worker's "identified customer, N live service(s)" lines.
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
$bookMissed = 0;
function line(string $s = ''): void { echo $s, "\n"; }
function head(string $s): void { line(); line('== ' . $s . ' =='); }

require_once $root . '/lib/PluginConfig.php';
require_once $root . '/lib/CrmApiClient.php';
$config = PluginConfig::read($root, $data);

// ── N-E1 and N-E4: uCRM ─────────────────────────────────────────────────────────────────────────────────────────────

/** Every row of a uCRM list, page by page. Returns [rows, note]; rows is null when uCRM answered nothing. */
function pages(CrmApiClient $crm, string $path, int $size = 500, int $maxPages = 400): array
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
        if (array_keys($rows) !== range(0, count($rows) - 1)) return [$i === 0 ? null : $all, 'uCRM answered something that is not a list on page ' . ($i + 1)];
        if ($rows === []) return [$all, ''];
        $first = (int)($rows[0]['id'] ?? 0);
        if ($first > 0 && isset($seen[$first])) return [$all, 'uCRM repeated page 1: the offset is not honoured, so only the first ' . count($all) . ' rows were counted'];
        foreach ($rows as $r) { if (is_array($r)) { $all[] = $r; $id = (int)($r['id'] ?? 0); if ($id > 0) $seen[$id] = true; } }
        if (count($rows) < $size) return [$all, ''];
    }
    return [$all, 'stopped after ' . $maxPages . ' pages; the counts are partial'];
}

head('N-E1 — uCRM service status codes');
$crm = CrmApiClient::fromUcrm($root, $config);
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
if ($services !== null) [$asked, $askedNote] = pages($crm, 'clients/services?statuses[]=2');

head('N-V1 — ended services (code 2) by the date their service ended (activeTo), last 30 days');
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
    if ($not2 > 0)                    line('  The filter is NOT applied: every row must be checked by its own status.');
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

line();
if ($rc === 0 && ($partial || $bookMissed > 0)) $rc = 3;
if ($services === null)   line('== done: uCRM was NOT READ — send the log anyway ==');
elseif ($partial)         line('== done: the uCRM counts are PARTIAL (see NOTE) — send the log anyway ==');
if ($bookMissed > 0)      line('== done: ' . $bookMissed . ' section(s) of the book were NOT READ — send the log anyway ==');
if ($rc === 0)            line('== done: every section read ==');
exit($rc);
