<?php
declare(strict_types=1);
/**
 * reply-diagnose.php — why the assistant is not replying (5.18.107). READ ONLY. Run by scripts/reply-diagnose.sh inside
 * the plugin's container, as the book's owner, with the plugin's root and data directory as its two arguments.
 *
 * It answers one question: where does a customer's message stop between arriving and the assistant's reply going out?
 * Each section is one link in that chain: the switches, the lines, what arrived and what was answered per hour, the
 * reply queue, new chats, hand-overs, WhatsApp (Evolution) itself and the webhook guard's log, the worker's own log and its lock.
 *
 * What it reads, and nothing else: the plugin's settings (PluginConfig::read, which writes nothing); the book
 * (plugin.sqlite3) opened read-only with PRAGMA query_only — reading it can make SQLite create its two working files,
 * plugin.sqlite3-wal (empty) and plugin.sqlite3-shm, owned like the book, which the plugin removes at its next clean
 * close; nothing in the book changes; ai_platform.log; wa_guard.log; the webhook secret file (read, never
 * created); the worker's lock file and /proc; and
 * Evolution's own answers to two GET requests (the instance list and each instance's webhook), never a send.
 *
 * What it prints: counts, codes, ages, hours and yes/no. Never a customer's number, name or message, never a key, a
 * token or a URL. Of DishNet's own WhatsApp lines it prints the last three digits only, so you can tell which is which.
 * An error's text is never printed, only its class.
 *
 * Exit: 0 every section read; 3 something could not be read (the rest is still printed); 2 bad arguments.
 */

if (PHP_SAPI !== 'cli') exit(2);
$root = rtrim((string)($argv[1] ?? ''), '/');
$data = rtrim((string)($argv[2] ?? ''), '/');
if ($root === '' || $data === '' || !is_file($root . '/lib/PluginConfig.php')) {
    fwrite(STDERR, "reply-diagnose: give the plugin's root and its data directory\n");
    exit(2);
}
$missed = 0;
function line(string $s = ''): void { echo $s, "\n"; }
function head(string $s): void { line(); line('== ' . $s . ' =='); }
function section(callable $f): void
{
    try { $f(); }
    catch (Throwable $e) { $GLOBALS['missed']++; line('  NOT READ — ' . get_class($e)); }
}
/** The last three digits of one of DishNet's own numbers, or '-'. */
function ends(string $n): string { $d = preg_replace('/\D+/', '', $n) ?? ''; return strlen($d) >= 3 ? '…' . substr($d, -3) : '-'; }
/**
 * An Evolution instance name as a 4-character tag: sha256 of a salt and the lower-cased name. The wrapper draws the salt
 * afresh for each run and gives the same one to every part (this reader, parts 12 and 14 on the host, part 13 inside
 * Evolution's database), so the tags agree within one log. The salt is never printed: a tag confirms no guessed name,
 * and the same line has a different tag in the next run.
 */
function tag(string $i): string { return $i === '' ? '-' : substr(hash('sha256', (string)getenv('DN_TAG_SALT') . strtolower($i)), 0, 4); }
function mins(?string $utc): string
{
    if ($utc === null || $utc === '') return 'never';
    $t = strtotime($utc . ' UTC');
    return $t === false ? '?' : (string)max(0, intdiv(time() - $t, 60)) . ' min ago';
}

require_once $root . '/lib/PluginConfig.php';
$config = PluginConfig::read($root, $data);
$on = function (string $k) use ($config): string { return PluginConfig::toBool($config[$k] ?? false) ? 'on' : 'OFF'; };
$set = function (string $k) use ($config): string { return trim((string)($config[$k] ?? '')) !== '' ? 'set' : 'NOT SET'; };

line('== reply-diagnose — ' . gmdate('Y-m-d H:i') . ' UTC (' . gmdate('H:i', time() + 3 * 3600) . ' Kampala) — read only ==');

head('1 — the switches the assistant needs');
$prov = strtolower(trim((string)($config['ai_provider'] ?? 'claude'))) === 'openai' ? 'openai' : 'claude';
$model = trim((string)($config['ai_model'] ?? ''));
line('  ai_enabled (answer customers at all)          ' . $on('ai_enabled'));
line('  ai_provider                                   ' . $prov);
line('  ai_model                                      ' . ($model === '' ? '(default)' : (preg_match('/^(gpt|o[0-9]|chatgpt|claude)[A-Za-z0-9._:-]{0,50}$/i', $model) ? $model : 'other (not shaped like a model name)')));
line('  the key for that provider                     ' . $set($prov === 'openai' ? 'openai_api_key' : 'claude_api_key'));
line('  shopbot_ai_url (an external brain instead)    ' . (trim((string)($config['shopbot_ai_url'] ?? '')) !== '' ? 'set — every reply goes to it' : 'not set'));
line('  ai_handover_message (the holding line)        ' . $set('ai_handover_message'));
line('  multi_number_channels_enabled                 ' . $on('multi_number_channels_enabled'));
line('  wa_human_cooldown_minutes                     ' . (preg_match('/^\d{1,5}$/', trim((string)($config['wa_human_cooldown_minutes'] ?? ''))) ? trim((string)$config['wa_human_cooldown_minutes']) : '(default)'));
line('  Evolution API address and key                 ' . $set('evo_api_url') . ' / ' . $set('evo_api_key'));
$tp = strtolower(trim((string)($config['ai_transcription_provider'] ?? '')));
line('  ai_transcription_provider (voice notes)       ' . ($tp === '' ? '(default)' : (preg_match('/^[a-z0-9_-]{1,20}$/', $tp) ? $tp : 'other')));
line('  wa_send_ledger (records messages not stored)   ' . (trim((string)($config['wa_send_ledger'] ?? '')) === 'on' ? 'on' : 'off'));

$pdo = null;
try {
    $opts = [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION];
    if (defined('PDO::SQLITE_ATTR_OPEN_FLAGS') && defined('PDO::SQLITE_OPEN_READONLY')) $opts[PDO::SQLITE_ATTR_OPEN_FLAGS] = PDO::SQLITE_OPEN_READONLY;
    if (!is_file($data . '/plugin.sqlite3')) throw new RuntimeException('no book');
    $pdo = new PDO('sqlite:' . $data . '/plugin.sqlite3', null, null, $opts);
    $pdo->exec('PRAGMA query_only = 1');
    $pdo->exec('PRAGMA busy_timeout = 5000');
} catch (Throwable $e) {
    $missed++; line('  the book could not be opened read-only (' . get_class($e) . '): the book sections are NOT READ');
    $pdo = null;
}
$has = function (string $t) use ($pdo): bool {
    if ($pdo === null) return false;
    $st = $pdo->prepare("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?");
    $st->execute([$t]);
    return $st->fetchColumn() !== false;
};
$lineOf = function (string $ch): string { return preg_match('/^[A-Za-z][A-Za-z0-9_-]{0,31}$/', $ch) ? $ch : 'other'; };

head('2 — the WhatsApp lines (the registry): which line is which');
$instances = [];
section(function () use ($pdo, $has, &$instances) {
    if (!$has('wa_channels')) { line('  no registry table'); return; }
    line('  line | role | owner | status | assistant | hand-over to | number ends | own Evolution instance (tag)');
    foreach ($pdo->query('SELECT channel_id, role, owner_type, status, ai_enabled, handover_to, COALESCE(business_number, \'\') bn, COALESCE(evo_instance, \'\') ei FROM wa_channels ORDER BY channel_id') as $r) {
        line(sprintf('  %s | %s | %s | %s | %s | %s | %s | %s', preg_match('/^[A-Za-z][A-Za-z0-9_-]{0,31}$/', (string)$r['channel_id']) ? $r['channel_id'] : 'other',
                     $r['role'], $r['owner_type'], $r['status'], (int)$r['ai_enabled'] ? 'on' : 'OFF', $r['handover_to'], ends((string)$r['bn']), $r['ei'] !== '' ? 'yes (' . tag((string)$r['ei']) . ')' : 'no (from settings)'));
        if ($r['ei'] !== '') $instances[(string)$r['channel_id']] = (string)$r['ei'];
    }
});

head('3 — per line, per hour (Kampala, last 36 h): customer messages in | assistant text replies | colleague (Team) messages | holding lines');
section(function () use ($pdo, $has, $lineOf) {
    if (!$has('wa_messages')) { line('  no message table'); return; }
    $q = $pdo->query("SELECT strftime('%m-%d %H', m.created_at, '+3 hours') h, c.channel ch,
                             SUM(m.direction = 'in') i,
                             SUM(m.direction = 'out' AND m.role = 'assistant' AND m.media_type IS NULL AND COALESCE(m.metadata,'') NOT LIKE '%handover%' AND COALESCE(m.metadata,'') NOT LIKE '%voice_ack%') a,
                             SUM(m.direction = 'out' AND COALESCE(m.agent_name,'') = 'Team') t,
                             SUM(m.direction = 'out' AND m.role = 'assistant' AND COALESCE(m.metadata,'') LIKE '%handover%') ho
                        FROM wa_messages m JOIN wa_conversations c ON c.id = m.conversation_id
                       WHERE m.created_at >= datetime('now', '-36 hours') AND c.channel <> 'web'
                       GROUP BY h, ch ORDER BY h, ch");
    $n = 0;
    foreach ($q as $r) { $n++; line(sprintf('  %s | %s | in %d | assistant %d | Team %d | holding %d', $r['h'], $lineOf((string)$r['ch']), (int)$r['i'], (int)$r['a'], (int)$r['t'], (int)$r['ho'])); }
    if ($n === 0) line('  none');
    line('  newest per line (last 14 days): customer message | assistant text reply');
    foreach ($pdo->query("SELECT c.channel ch, MAX(CASE WHEN m.direction = 'in' THEN m.created_at END) ni,
                                 MAX(CASE WHEN m.direction = 'out' AND m.role = 'assistant' AND m.media_type IS NULL AND COALESCE(m.metadata,'') NOT LIKE '%handover%' AND COALESCE(m.metadata,'') NOT LIKE '%voice_ack%' THEN m.created_at END) na
                            FROM wa_messages m JOIN wa_conversations c ON c.id = m.conversation_id
                           WHERE m.created_at >= datetime('now', '-14 days') AND c.channel <> 'web' GROUP BY ch ORDER BY ch") as $r) {
        line(sprintf('    %s | %s | %s', $lineOf((string)$r['ch']), mins($r['ni']), mins($r['na'])));
    }
});

/** A failed or dead reply's error, as a fixed class; never its text. */
function errClass(?string $e): string
{
    $e = (string)$e;
    if ($e === '') return '-';
    if (strpos($e, 'AI brain did not return a reply') === 0) return 'the AI gave no reply';
    if (strpos($e, 'Evolution send failed:') === 0) {
        if (preg_match('/\[HTTP (\d{3})/', $e, $m)) return 'WhatsApp send failed, HTTP ' . $m[1];
        if (strpos($e, 'Connection failed') !== false || strpos($e, 'no connection to Evolution') !== false) return 'WhatsApp send failed, no connection';
        if (strpos($e, 'not configured') !== false) return 'WhatsApp send failed, Evolution not configured';
        if (strpos($e, 'No Evolution instance') !== false) return 'WhatsApp send failed, no instance for the line';
        return 'WhatsApp send failed, other';
    }
    if (strpos($e, 'parked:') === 0) return 'parked: a colleague is active';
    if (strpos($e, 'the assistant-off list could not be read') === 0) return 'the assistant-off list unreadable';
    if (strpos($e, 'the channel registry could not be read') === 0) return 'the registry unreadable';
    if (strpos($e, 'SQLSTATE') === 0) return 'database error';
    if (strpos($e, 'stale lock released') !== false) return 'a worker died while holding it (stale lock)';
    if (strpos($e, 'superseded by #') !== false) return 'merged into a later message (burst)';
    return 'other';
}

head('3b — what the webhook let through, per WhatsApp instance (evo_webhook_seen, last 36 h, Kampala hour): instance tag | hour | messages in time | of them never stored');
section(function () use ($pdo, $has) {
    // A message is recorded here only when it passed the 15-minute replay window and the duplicate check — customers' and our
    // own. A message that arrived too late is not here (part 12 counts those). The table keeps 72 hours.
    if (!$has('evo_webhook_seen')) { line('  no evo_webhook_seen table'); return; }
    // 'Never stored': let through, but no message row carries its id — a customer with no number (@lid), a wrapped message
    // (disappearing, view-once, document with caption), a store failure. Our own replies are stored under the same id.
    $ns = $has('wa_messages') ? "SUM(NOT EXISTS(SELECT 1 FROM wa_messages m WHERE m.wa_message_id = s.message_id))" : "NULL";
    $rows = [];
    foreach ($pdo->query("SELECT COALESCE(s.instance, '') i, strftime('%m-%d %H', s.received_at, '+3 hours') h, COUNT(*) n, {$ns} ns FROM evo_webhook_seen s
                           WHERE s.received_at >= datetime('now', '-36 hours') AND COALESCE(s.event, 'messages.upsert') = 'messages.upsert' GROUP BY i, h") as $r) {
        $k = tag((string)$r['i']) . ' | ' . $r['h'];
        $rows[$k]['n'] = ($rows[$k]['n'] ?? 0) + (int)$r['n'];
        $rows[$k]['s'] = $r['ns'] === null ? null : ($rows[$k]['s'] ?? 0) + (int)$r['ns'];
    }
    ksort($rows);
    foreach ($rows as $k => $v) line(sprintf('  %s | %d | %s', $k, $v['n'], $v['s'] === null ? '?' : (string)$v['s']));
    if ($rows === []) line('  none in 36 h');
    line('  newest per instance tag:');
    $nw = [];
    foreach ($pdo->query("SELECT COALESCE(instance, '') i, MAX(received_at) l FROM evo_webhook_seen GROUP BY i") as $r) {
        $t = tag((string)$r['i']);
        if (!isset($nw[$t]) || (string)$r['l'] > $nw[$t]) $nw[$t] = (string)$r['l'];
    }
    ksort($nw);
    foreach ($nw as $t => $l) line(sprintf('    %s | %s', $t, mins($l)));
    if ($nw === []) line('    none');
    // The webhook's own record of customers' messages it could not store (wa_send_ledger on): kind only, never the phone.
    if ($has('wa_seen_marks')) {
        require_once $GLOBALS['root'] . '/lib/WaSeenMarks.php';
        $wr = class_exists('WaSeenMarks') && defined('WaSeenMarks::WRAPPERS') ? WaSeenMarks::WRAPPERS : [];
        line('  customers\' messages the webhook could not store (wa_seen_marks, 36 h): instance tag | kind | messages');
        $m = [];
        foreach ($pdo->query("SELECT COALESCE(instance, '') i, kind, COUNT(*) n FROM wa_seen_marks WHERE direction = 'in' AND seen_at >= datetime('now', '-36 hours') GROUP BY i, kind") as $r) {
            $kd = (string)$r['kind'] === 'lid_no_number' ? 'no phone number (@lid)' : (in_array((string)$r['kind'], $wr, true) ? (string)$r['kind'] : 'other');
            $k = tag((string)$r['i']) . ' | ' . $kd;
            $m[$k] = ($m[$k] ?? 0) + (int)$r['n'];
        }
        ksort($m);
        foreach ($m as $k => $n) line(sprintf('    %s | %d', $k, $n));
        if ($m === []) line('    none (with wa_send_ledger off nothing is recorded here, see 1)');
    }
});

head('4 — the reply queue (ai.reply events)');
section(function () use ($pdo, $has) {
    if (!$has('events')) { line('  no events table'); return; }
    line('  last 72 h, by status: count | most attempts | oldest | newest');
    foreach ($pdo->query("SELECT status, COUNT(*) n, MAX(attempts) a, MIN(created_at) f, MAX(created_at) l FROM events
                           WHERE event_type = 'ai.reply' AND created_at >= datetime('now', '-72 hours') GROUP BY status ORDER BY status") as $r) {
        line(sprintf('    %s | %d | %d | %s | %s', $r['status'], (int)$r['n'], (int)$r['a'], mins($r['f']), mins($r['l'])));
    }
    // Exactly EventBus::claim's rule in 5.18.107 (lib/EventBus.php:181-185). A reply can be due for a few minutes in a healthy
    // install (a retry, a parked question whose pause ended, a text behind a voice note), so the verdict is on how long the
    // oldest has been due, not on a short wait.
    $r = $pdo->query("SELECT COUNT(*) n, MIN(next_retry_at) o FROM events WHERE event_type = 'ai.reply' AND status IN ('pending','failed')
                      AND attempts < max_attempts AND next_retry_at <= datetime('now') AND (locked_by IS NULL OR locked_by = '')")->fetch(PDO::FETCH_ASSOC);
    $a = (int)$r['n'];
    $due = $a > 0 && $r['o'] ? max(0, intdiv(time() - (int)strtotime($r['o'] . ' UTC'), 60)) : 0;
    line('  due to be answered right now: ' . $a . ($a > 0 ? ', the oldest due for ' . $due . ' min' : ''));
    if ($a > 0 && $due > 7) line('  — NOBODY HAS TAKEN THEM FOR ' . $due . ' MIN: the worker is not running or is stuck (see 8 and 9)');
    $pr = (int)$pdo->query("SELECT COUNT(*) FROM events WHERE event_type = 'ai.reply' AND status = 'processing'")->fetchColumn();
    line('  being answered right now (processing): ' . $pr);
    if ($has('master_schedule')) {
        $j = json_decode((string)$pdo->query('SELECT data FROM master_schedule ORDER BY id LIMIT 1')->fetchColumn(), true);
        $ar = is_array($j) && is_array($j['ai_reply'] ?? null) ? $j['ai_reply'] : null;
        if ($ar === null) line('  the scheduler has no record of the reply job (ai_reply)');
        else {
            $lr = (int)($ar['last_run'] ?? 0); $ms = (int)($ar['duration_ms'] ?? -2);
            line('  the scheduler last started the reply job ' . ($lr > 0 ? max(0, intdiv(time() - $lr, 60)) . ' min ago' : '(never)')
                . ($ms === -1 ? '; it has not finished (still running, or it died)' : ($ms >= 0 ? '; it took ' . $ms . ' ms' : '')));
        }
    }
    $old = $pdo->query("SELECT MIN(created_at) FROM events WHERE event_type = 'ai.reply' AND status = 'pending'")->fetchColumn();
    line('  the oldest still pending: ' . ($old ? mins((string)$old) : 'none'));
    line('  why replies failed (last 72 h, failed and dead): class | count | newest');
    $cls = [];
    foreach ($pdo->query("SELECT status, error, created_at FROM events WHERE event_type = 'ai.reply' AND status IN ('failed','dead') AND created_at >= datetime('now', '-72 hours')") as $r) {
        $k = $r['status'] . ' | ' . errClass($r['error']);
        $cls[$k]['n'] = ($cls[$k]['n'] ?? 0) + 1;
        $cls[$k]['l'] = max($cls[$k]['l'] ?? '', (string)$r['created_at']);
    }
    ksort($cls);
    foreach ($cls as $k => $c) line(sprintf('    %s | %d | %s', $k, $c['n'], mins($c['l'])));
    if ($cls === []) line('    none');
    $st = (int)$pdo->query("SELECT COUNT(*) FROM events WHERE event_type = 'ai.reply' AND error LIKE '%stale lock released%' AND created_at >= datetime('now', '-72 hours')")->fetchColumn();
    line('  replies a dying worker left behind (stale lock, 72 h): ' . $st);
});

head('5 — what became of each answered-or-settled reply today (done events since 00:00 Kampala)');
section(function () use ($pdo, $has, $lineOf) {
    if (!$has('events') || !$has('wa_messages')) { line('  not readable: no events or message table'); return; }
    $q = $pdo->query("SELECT e.id, e.entity_id cid, e.payload, e.error, e.created_at,
            EXISTS(SELECT 1 FROM wa_messages m WHERE m.conversation_id = e.entity_id AND m.direction = 'out' AND m.role = 'assistant' AND m.created_at >= e.created_at
                   AND COALESCE(m.metadata,'') NOT LIKE '%handover%' AND COALESCE(m.metadata,'') NOT LIKE '%voice_ack%') ai,
            EXISTS(SELECT 1 FROM wa_messages m WHERE m.conversation_id = e.entity_id AND m.direction = 'out' AND m.role = 'assistant' AND m.created_at >= e.created_at) anyai,
            EXISTS(SELECT 1 FROM wa_messages m WHERE m.conversation_id = e.entity_id AND m.direction = 'out' AND COALESCE(m.agent_name,'') = 'Team' AND m.created_at >= datetime(e.created_at, '-10 minutes')) team
          FROM events e WHERE e.event_type = 'ai.reply' AND e.status = 'done' AND e.entity_id > 0
           AND e.created_at >= datetime(date('now', '+3 hours'), '-3 hours')");
    $o = [];
    while ($r = $q->fetch(PDO::FETCH_ASSOC)) {
        $p = json_decode((string)$r['payload'], true);
        $ch = $lineOf(is_array($p) ? (string)($p['channel'] ?? '') : '');
        $k = $r['ai'] ? 'the assistant replied' : ($r['anyai'] ? 'only a holding line or a voice acknowledgement'
           : ($r['team'] ? 'no reply: a colleague (Team) message was there' : (errClass($r['error']) === 'merged into a later message (burst)' ? 'merged into a later message' : 'no reply, no hand-over (see 7)')));
        $o[$ch][$k] = ($o[$ch][$k] ?? 0) + 1;
    }
    ksort($o);
    foreach ($o as $ch => $ks) { ksort($ks); foreach ($ks as $k => $n) line(sprintf('  %s | %s | %d', $ch, $k, $n)); }
    if ($o === []) line('  none today');
});

head('6 — NEW chats per line per day (last 72 h): chats | colleague-active | needs a reply | queued | assistant replied | Team message within 2 min of the first | first message a photo/voice | no 256 phone');
section(function () use ($pdo, $has, $lineOf) {
    if (!$has('wa_conversations') || !$has('wa_messages')) { line('  no conversation tables'); return; }
    $ev = $has('events') ? "SUM(EXISTS(SELECT 1 FROM events e WHERE e.entity_type = 'conversation' AND e.entity_id = c.id AND e.event_type = 'ai.reply'))" : '0';
    $q = $pdo->query("SELECT date(c.created_at, '+3 hours') d, c.channel ch, COUNT(*) n, SUM(c.state = 'human_active') ha, SUM(c.state = 'needs_human') nh, {$ev} qd,
            SUM(EXISTS(SELECT 1 FROM wa_messages o WHERE o.conversation_id = c.id AND o.direction = 'out' AND o.role = 'assistant' AND COALESCE(o.metadata,'') NOT LIKE '%handover%' AND COALESCE(o.metadata,'') NOT LIKE '%voice_ack%')) ai,
            SUM(EXISTS(SELECT 1 FROM wa_messages o WHERE o.conversation_id = c.id AND o.direction = 'out' AND COALESCE(o.agent_name,'') = 'Team'
                       AND o.created_at <= datetime((SELECT MIN(i.created_at) FROM wa_messages i WHERE i.conversation_id = c.id AND i.direction = 'in'), '+120 seconds'))) tm,
            SUM((SELECT i.media_type FROM wa_messages i WHERE i.conversation_id = c.id AND i.direction = 'in' ORDER BY i.id LIMIT 1) IS NOT NULL) md,
            SUM(NOT (c.phone GLOB '256[0-9]*' AND length(c.phone) = 12)) np
          FROM wa_conversations c WHERE c.created_at >= datetime('now', '-72 hours') AND c.channel <> 'web' AND COALESCE(c.category,'') <> 'staff'
          GROUP BY d, ch ORDER BY d, ch");
    $n = 0;
    foreach ($q as $r) { $n++; line(sprintf('  %s | %s | %d | %d | %d | %d | %d | %d | %d | %d', $r['d'], $lineOf((string)$r['ch']), (int)$r['n'], (int)$r['ha'], (int)$r['nh'], (int)$r['qd'], (int)$r['ai'], (int)$r['tm'], (int)$r['md'], (int)$r['np'])); }
    if ($n === 0) line('  none');
    line('  one identical colleague-side text sent to 3 or more chats (last 7 days): who | characters | chats | newest');
    line('  (a WhatsApp Business greeting or away message shows up here; under 40 characters, or new, it is filed as "Team" and stops the assistant)');
    $k = 0;
    foreach ($pdo->query("SELECT o.agent_name an, length(TRIM(o.body)) len, COUNT(DISTINCT o.conversation_id) n, MAX(o.created_at) l
                            FROM wa_messages o WHERE o.direction = 'out' AND o.agent_name IN ('Team', 'WhatsApp auto-reply') AND o.created_at >= datetime('now', '-7 days')
                           GROUP BY o.agent_name, TRIM(o.body) HAVING COUNT(DISTINCT o.conversation_id) >= 3 ORDER BY n DESC LIMIT 10") as $r) {
        $k++; line(sprintf('    %s | %d | %d | %s', $r['an'], (int)$r['len'], (int)$r['n'], mins($r['l'])));
    }
    if ($k === 0) line('    none');
});

head('7 — hand-overs to staff (last 48 h), by reason');
section(function () use ($pdo, $has) {
    if (!$has('events')) { line('  no events table'); return; }
    $c = [];
    foreach ($pdo->query("SELECT payload, created_at FROM events WHERE event_type = 'wa.escalation' AND created_at >= datetime('now', '-48 hours')") as $r) {
        $p = json_decode((string)$r['payload'], true);
        $why = is_array($p) ? (string)($p['reason'] ?? '') : '';
        $k = $why === 'AI produced no reply' ? 'the AI gave an empty reply (provider failing?)'
           : (preg_match('/^no reply after \d+ attempts/', $why) ? 'no reply after retries'
           : (strpos($why, 'reply blocked by guard:') === 0 ? 'the reply was blocked by the guard'
           : (strpos($why, 'reply withheld:') === 0 ? 'the reply was withheld'
           : (strpos($why, 'no reply sent: the number for this chat could not be confirmed') === 0 ? 'the line could not be confirmed'
           : (strpos($why, 'no reply sent: this chat') === 0 ? 'this line may not send automatically'
           : (strpos($why, 'no reply sent: this number has opted out') === 0 ? 'opted out'
           : (strpos($why, 'the reply may not have reached the customer') === 0 ? 'the reply may not have reached the customer'
           : ($why === 'Customer asked for a human agent' ? 'the customer asked for a person'
           : (stripos($why, 'voice note') !== false ? 'a voice note' : 'other')))))))));
        $c[$k]['n'] = ($c[$k]['n'] ?? 0) + 1;
        $c[$k]['l'] = max($c[$k]['l'] ?? '', (string)$r['created_at']);
    }
    arsort($c);
    foreach ($c as $k => $v) line(sprintf('  %s | %d | newest %s', $k, $v['n'], mins($v['l'])));
    if ($c === []) line('  none');
});

head("8 — the worker's own log (ai_platform.log), per hour as written: model calls ok | empty AI replies | hand-overs | parked | a colleague replied | errors | runs");
(function () use ($data) {
    $p = $data . '/ai_platform.log';
    if (!is_file($p)) { line('  no ai_platform.log'); return; }
    if (!is_readable($p)) { line('  ai_platform.log not readable'); $GLOBALS['missed']++; return; }
    $fh = @fopen($p, 'rb');
    if ($fh === false) { line('  ai_platform.log could not be opened'); $GLOBALS['missed']++; return; }
    $size = (int)@filesize($p);
    if ($size > 16 * 1048576) { fseek($fh, $size - 16 * 1048576); fgets($fh); }
    $pat = ['ok' => 'ai tokens in=', 'empty' => 'AI returned an empty reply', 'handoff' => 'HANDOFF to human', 'parked' => 'parked for',
            'colleague' => 'a colleague replied after this message arrived', 'nokey' => 'No AI provider key configured', 'maybe' => 'the reply may have been sent',
            'crash' => 'spawned worker crashed'];
    $h = []; $lastOk = '';
    while (($l = fgets($fh)) !== false) {
        if (!preg_match('/^\[(\d{4}-\d{2}-\d{2} \d{2}):\d{2}:\d{2}\]/', $l, $m)) continue;
        $k = $m[1];
        foreach ($pat as $name => $needle) if (strpos($l, $needle) !== false) { $h[$k][$name] = ($h[$k][$name] ?? 0) + 1; if ($name === 'ok') $lastOk = substr($l, 1, 16); }
        if (strpos($l, '[ERROR]') !== false || strpos($l, '[error]') !== false) $h[$k]['err'] = ($h[$k]['err'] ?? 0) + 1;
        if (strpos($l, 'spawned worker') !== false) $h[$k]['run'] = ($h[$k]['run'] ?? 0) + 1;
    }
    fclose($fh);
    ksort($h);
    foreach (array_slice($h, -36, null, true) as $k => $c) {
        line(sprintf('  %s | %d | %d | %d | %d | %d | %d | %d%s%s', $k, $c['ok'] ?? 0, $c['empty'] ?? 0, $c['handoff'] ?? 0, $c['parked'] ?? 0, $c['colleague'] ?? 0,
                     $c['err'] ?? 0, $c['run'] ?? 0, !empty($c['nokey']) ? ' | NO AI KEY ' . $c['nokey'] : '', !empty($c['maybe']) ? ' | send unsure ' . $c['maybe'] : '')
                     . (!empty($c['crash']) ? ' | WORKER CRASHED ' . $c['crash'] : ''));
    }
    if ($h === []) line('  no dated lines');
    line('  the last successful AI model call: ' . ($lastOk !== '' ? $lastOk . ' (as written in the log)' : 'none in the part read'));
    line('  (times are as the log wrote them: UTC from a spawned worker, Kampala from master)');
})();

head("8b — the plugin's own log (data/plugin.log beside the code, last 48 h, Kampala hour): hour | messages not saved | echo claim failed | seen-mark lines | master: reply job error | send budget exceeded");
(function () use ($root) {
    $p = $root . '/data/plugin.log';
    if (!is_file($p)) { line('  no plugin.log'); return; }
    $fh = is_readable($p) ? @fopen($p, 'rb') : false;
    if ($fh === false) { line('  plugin.log not readable: NOT READ'); $GLOBALS['missed']++; return; }
    $size = (int)@filesize($p);
    if ($size > 4 * 1048576) { fseek($fh, $size - 4 * 1048576); fgets($fh); }
    $since = gmdate('Y-m-d H', time() + 3 * 3600 - 48 * 3600);
    $c = [];
    while (($l = fgets($fh)) !== false) {   // counts only: PluginLog masks its text already, and none of it is printed
        if (!preg_match('/^\[(\d{4}-\d{2}-\d{2} \d{2}):\d{2}:\d{2}( UTC)?\] /', $l, $m) || $m[1] < $since) continue;
        $h = $m[1] . ($m[2] ?? '');
        foreach (['ns' => 'not saved:', 'ec' => 'not saved: the echo claim', 'sm' => '[wa_seen_marks]', 'mr' => 'ERROR ai_reply', 'bx' => 'BUDGET EXCEEDED'] as $k => $needle) {
            if (strpos($l, $needle) !== false) $c[$h][$k] = ($c[$h][$k] ?? 0) + 1;
        }
    }
    fclose($fh);
    ksort($c);
    foreach ($c as $h => $v) line(sprintf('  %s | %d | %d | %d | %d | %d', $h, $v['ns'] ?? 0, $v['ec'] ?? 0, $v['sm'] ?? 0, $v['mr'] ?? 0, $v['bx'] ?? 0));
    if ($c === []) line('  none of these in 48 h');
})();

head('9 — the worker lock and the running workers');
/** Seconds since a process started: /proc/<pid>/stat field 22 (clock ticks, 100 a second on Linux) against /proc/uptime; -1 if unreadable. */
function procAge(int $pid): int
{
    $s = (string)@file_get_contents("/proc/$pid/stat"); $u = (string)@file_get_contents('/proc/uptime');
    $p = strrpos($s, ')');
    if ($s === '' || $u === '' || $p === false) return -1;
    $f = preg_split('/\s+/', trim(substr($s, $p + 1)));
    return isset($f[19]) && ctype_digit($f[19]) ? max(0, (int)((float)$u - (int)$f[19] / 100)) : -1;
}
(function () use ($data) {
    $lk = $data . '/AiReplyWorker.lock';
    if (!is_file($lk)) { line('  AiReplyWorker.lock: absent'); }
    else {
        $st = @stat($lk);
        line(sprintf('  AiReplyWorker.lock: owner %s, %d bytes, last touched %d s ago', $st ? $st['uid'] . ':' . $st['gid'] : '?', $st ? $st['size'] : -1, $st ? max(0, time() - $st['mtime']) : -1));
        $ino = $st ? (int)$st['ino'] : 0;
        $holders = [];
        foreach ((array)@file('/proc/locks') as $l) {
            if (preg_match('/^\d+:\s+\S+\s+\S+\s+\S+\s+(\d+)\s+[0-9a-f]+:[0-9a-f]+:(\d+)\s/', (string)$l, $m) && (int)$m[2] === $ino) $holders[] = (int)$m[1];
        }
        if ($holders === []) line('  nobody holds it now (a worker would hold it while running)');
        foreach ($holders as $pid) {
            $age = procAge($pid);
            line(sprintf('  held by a process running for about %d s%s', $age, $age > 300 ? ' — STUCK: a worker should finish within a minute' : ''));
        }
    }
    $n = 0;
    foreach (glob('/proc/[0-9]*', GLOB_ONLYDIR) ?: [] as $d) {
        $cmd = (string)@file_get_contents($d . '/cmdline');
        if ($cmd === '' || (strpos($cmd, 'run_worker.php') === false && strpos($cmd, 'cron/master.php') === false && strpos($cmd, 'main.php') === false)) continue;
        $n++;
        $what = strpos($cmd, 'run_worker.php') !== false ? 'run_worker.php' : (strpos($cmd, 'cron/master.php') !== false ? 'cron/master.php' : 'main.php');
        line(sprintf('  running: %s, for about %d s', $what, procAge((int)basename($d))));
    }
    if ($n === 0) line('  no worker or scheduler process running at this moment');
    $ml = $data . '/cron_master.lock';
    line('  master last ran: ' . (is_file($ml) ? max(0, time() - (int)filemtime($ml)) . ' s ago' : 'no cron_master.lock'));
})();

head('10 — WhatsApp (Evolution): is each line connected, and is its webhook pointing at the plugin? (two GETs per line)');
(function () use ($root, $data, $config, $instances) {
    if (trim((string)($config['evo_api_url'] ?? '')) === '' || trim((string)($config['evo_api_key'] ?? '')) === '') { line('  Evolution is not configured: NOT READ'); $GLOBALS['missed']++; return; }
    try {
        require_once $root . '/lib/EvolutionApiService.php';
        $e = new EvolutionApiService($config, 20);   // the guard's timeout
        $map = EvolutionApiService::configInstanceMap($config);
        foreach ($instances as $ch => $i) $map[$ch] = $i;
        $live = [];
        foreach ($e->listInstances() as $i) $live[strtolower((string)$i['name'])] = $i;
        line(sprintf('  instances Evolution reports: %d', count($live)));
        if ($live === []) {
            $h = (int)($e->getLastError()['http'] ?? 0);
            line('  Evolution answered nothing: ' . ($h === 401 || $h === 403 ? 'the key is refused (HTTP ' . $h . ')' : ($h === 0 ? 'no answer (down, unreachable or too slow)' : 'HTTP ' . $h)));
            $GLOBALS['missed']++;
        }
        $sec = trim((string)($config['evo_webhook_secret'] ?? ''));
        if ($sec === '' && is_readable($data . '/webhook_secret')) {   // EvoWebhookGuard::autoSecret's file — read here, never created
            $sec = trim((string)@file_get_contents($data . '/webhook_secret'));
            if (strlen($sec) < 32) $sec = '';                              // autoSecret would replace a short one: not checked
        }
        $want = '';
        if ($sec !== '' && is_file($root . '/lib/wa_webhook_url.php')) {
            require_once $root . '/lib/wa_webhook_url.php';
            if (function_exists('wa_ai_webhook_url')) $want = (string)wa_ai_webhook_url($config, $sec);
        }
        line('  line | instance tag | number ends | connected | webhook found | enabled | points at this plugin | message events | by events (must be no)');
        foreach ($map as $ch => $inst) {
            $label = preg_match('/^[A-Za-z][A-Za-z0-9_-]{0,31}$/', (string)$ch) ? $ch : 'other';
            if ($inst === '') { line("  $label | - | - | no instance configured"); continue; }
            $st = $live[strtolower($inst)] ?? null;
            $w = $e->getWebhook($inst);
            $d = is_array($w['data'] ?? null) ? $w['data'] : [];
            $hk = isset($d['webhook']) && is_array($d['webhook']) ? $d['webhook'] : $d;
            $url = (string)($hk['url'] ?? '');
            $evs = is_array($hk['events'] ?? null) ? array_map('strval', $hk['events']) : [];
            $none = !empty($w['ok']) && (isset($d['raw']) || !array_key_exists('url', $hk) || $url === '');   // 200 with no webhook in it
            $be = $hk['byEvents'] ?? ($hk['webhookByEvents'] ?? ($hk['webhook_by_events'] ?? null));
            line(sprintf('  %s | %s | %s | %s | %s | %s | %s | %s | %s', $label, tag((string)$inst), $st ? ends((string)($st['jid_phone'] ?: $st['phone'])) : '-',
                $st ? ($st['connected'] ? 'yes' : 'NO (' . preg_replace('/[^a-z]/', '', strtolower((string)$st['state'])) . ')') : 'NOT ON EVOLUTION',
                $none ? 'NO WEBHOOK REGISTERED' : (!empty($w['ok']) ? 'yes' : 'NO (HTTP ' . (int)($w['http'] ?? 0) . ')'),
                array_key_exists('enabled', $hk) ? ($hk['enabled'] ? 'yes' : 'NO') : '?',
                $want === '' ? 'not checked' : ($url === $want ? 'yes' : 'NO'),
                $evs === [] ? 'all' : (in_array('MESSAGES_UPSERT', $evs, true) ? 'yes' : 'NO MESSAGES_UPSERT'),
                $be === null ? '?' : ($be ? 'YES — WRONG' : 'no')));
        }
    } catch (Throwable $ex) { line('  NOT READ — ' . get_class($ex)); $GLOBALS['missed']++; }
})();

head("10a — Evolution's own record of each instance (from the same instance list): instance tag | state | last disconnection: code, how long ago | stored messages, chats, contacts | ignores groups | reads status | full history sync");
(function () use ($root, $config) {
    if (trim((string)($config['evo_api_url'] ?? '')) === '' || trim((string)($config['evo_api_key'] ?? '')) === '') { line('  Evolution is not configured: NOT READ'); $GLOBALS['missed']++; return; }
    try {
        require_once $root . '/lib/EvolutionApiService.php';
        $r = (new EvolutionApiService($config, 20))->fetchInstances();
        if (empty($r['ok']) || !is_array($r['data'] ?? null)) { line('  Evolution answered nothing: NOT READ'); $GLOBALS['missed']++; return; }
        // Only integers, booleans, a state word and ages leave this function: never a name, a number, a token or a text.
        $int = function ($v): string { return is_int($v) || (is_string($v) && preg_match('/^\d{1,12}$/', $v)) ? (string)(int)$v : '-'; };
        $yn = function ($v): string { return $v === true ? 'yes' : ($v === false ? 'no' : '-'); };
        $out = [];
        foreach ($r['data'] as $row) {
            if (!is_array($row)) continue;
            $i = isset($row['instance']) && is_array($row['instance']) ? $row['instance'] : $row;
            $name = (string)($i['name'] ?? ($i['instanceName'] ?? ''));
            if ($name === '') continue;
            $st = strtolower(preg_replace('/[^A-Za-z]/', '', (string)($i['connectionStatus'] ?? ($i['state'] ?? ($i['status'] ?? '')))) ?? '');
            $at = (string)($i['disconnectionAt'] ?? '');
            $ago = '-';
            if ($at !== '' && ($t = strtotime($at)) !== false) $ago = (string)max(0, intdiv(time() - $t, 60)) . ' min ago';
            $c = is_array($i['_count'] ?? null) ? $i['_count'] : [];
            $s = is_array($i['Setting'] ?? null) ? $i['Setting'] : (is_array($i['setting'] ?? null) ? $i['setting'] : []);
            $out[tag($name)] = sprintf('  %s | %s | %s, %s | %s, %s, %s | %s | %s | %s', tag($name), $st !== '' ? substr($st, 0, 12) : '-',
                $int($i['disconnectionReasonCode'] ?? null), $ago, $int($c['Message'] ?? null), $int($c['Chat'] ?? null), $int($c['Contact'] ?? null),
                $yn($s['groupsIgnore'] ?? null), $yn($s['readStatus'] ?? null), $yn($s['syncFullHistory'] ?? null));
        }
        ksort($out);
        foreach ($out as $l) line($l);
        if ($out === []) line('  none');
    } catch (Throwable $ex) { line('  NOT READ — ' . get_class($ex)); $GLOBALS['missed']++; }
})();

head("10b — the webhook guard's own log (wa_guard.log, last 48 h): line | what it found | times | newest (as written, UTC)");
(function () use ($data) {
    $p = $data . '/wa_guard.log';
    if (!is_file($p)) { line('  no wa_guard.log (the guard has never logged, or does not run)'); return; }
    if (!is_readable($p)) { line('  wa_guard.log not readable'); $GLOBALS['missed']++; return; }
    $fh = @fopen($p, 'rb');
    if ($fh === false) { line('  wa_guard.log could not be opened'); $GLOBALS['missed']++; return; }
    $size = (int)@filesize($p);
    if ($size > 4 * 1048576) { fseek($fh, $size - 4 * 1048576); fgets($fh); }
    $since = gmdate('Y-m-d H:i:s', time() - 48 * 3600);
    $cls = ['does not exist on Evolution' => 'the line\'s instance is NOT on Evolution', 'is not connected' => 'the line is NOT CONNECTED',
            'is missing/stale' => 'the webhook was missing or stale', 'restored and verified' => 'the webhook was restored',
            're-registration FAILED' => 'restoring the webhook FAILED', 'Evolution returned no instances' => 'Evolution answered nothing',
            'cannot compute the public webhook URL' => 'no public address to register', 'no webhook secret available' => 'no webhook secret',
            'channel registry could not be read' => 'the registry unreadable', 'could not be recorded' => 'the numbers could not be recorded',
            'guard crashed' => 'the guard crashed'];
    $c = []; $last = '';
    while (($l = fgets($fh)) !== false) {
        if (!preg_match('/^\[(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})\] (.*)$/', rtrim($l), $m)) continue;
        if ($m[1] > $last) $last = $m[1];
        if ($m[1] < $since) continue;
        $ch = preg_match('/^([A-Za-z][A-Za-z0-9_-]{0,31})(?: \([^)]*\))?: /', $m[2], $q) ? $q[1] : '-';   // a salesperson line is 'id (name): ' — the name is never printed
        $k = 'other';
        foreach ($cls as $needle => $label) if (strpos($m[2], $needle) !== false) { $k = $label; break; }
        $c[$ch . ' | ' . $k]['n'] = ($c[$ch . ' | ' . $k]['n'] ?? 0) + 1;
        $c[$ch . ' | ' . $k]['l'] = $m[1];
    }
    fclose($fh);
    ksort($c);
    foreach ($c as $k => $v) line(sprintf('  %s | %d | %s', $k, $v['n'], $v['l']));
    if ($c === []) line('  nothing in 48 h');
    line('  the newest line of any age: ' . ($last !== '' ? $last : 'none'));
})();

head('11 — voice-note transcription failures (last 48 h), by class — the transcription key, not necessarily the one that writes replies');
section(function () use ($pdo, $has) {
    if (!$has('wa_media')) { line('  no media table'); return; }
    $n = 0;
    foreach ($pdo->query("SELECT status, COALESCE(failure_reason,'') fr, COUNT(*) n FROM wa_media WHERE created_at >= datetime('now', '-48 hours') GROUP BY status, fr") as $r) {
        $cls = preg_match('/^(provider_[a-z_]{1,20}|[a-z_]{1,30})\b/', (string)$r['fr'], $m) ? $m[1] : ((string)$r['fr'] === '' ? '-' : 'other');
        $n++; line(sprintf('  %s | %s | %d', $r['status'], $cls, (int)$r['n']));
    }
    if ($n === 0) line('  none');
    line('  (provider_auth or provider_quota here mean the transcription key is refused; that is the reply key too only when both providers are openai, see 1)');
});

line();
if ($missed > 0) { line('== parts 1 to 11: ' . $missed . ' part(s) could NOT be read — send the log anyway =='); exit(3); }
line('== parts 1 to 11: every part read ==');
exit(0);
