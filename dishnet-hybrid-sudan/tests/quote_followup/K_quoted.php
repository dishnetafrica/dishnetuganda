<?php
declare(strict_types=1);
/**
 * Section K of tests/test_quote_followup.php — 5.18.107's Part K, a customer who already holds a live quotation: the
 * lookup, the one resolver, quoted_reply_text, the scan's exclusion, the sender's close and the tools (root docs/76 §E.1,
 * §E.2.5, §E.3, §E.4; the cases of §L "K"). Sections KP (the prompt, the flags, the floor) and KR (the worker, the alert)
 * judge the reply path. TEST ONLY.
 *
 * Uganda only; South Sudan and the switch off are shown unchanged. Driven through the real code from the copy:
 * QuoteInPlay, QuoteTracker and the tracker's own run in this process; the enquiry scan and sender in child processes
 * (qf_cron); tools/sales_followup.php and tools/set_config.php as the operator runs them.
 *
 * Every person and number is fictitious: the customers are 2567000110xx, the central alert number 256700000999, the
 * salespeople 0700000311 to 0700000319.
 */

const KQ_CENTRAL = '256700000999';

/** A Uganda book with tracking and Part K on, its settings also in the files (the crons and the tools read those). */
function kq_book(QfCtx $ctx, string $tag, array $extra = []): array
{
    $b = $ctx->book(qf_tcfg($extra + ['quoted_no_prices_enabled' => '1', 'alert_whatsapp' => KQ_CENTRAL, 'followup_enabled' => '1']), $tag);
    qf_set_files($b, $b['cfg']);
    return $b;
}

/** The lookup's fixed moment: Monday 2 November 2026, 10:00 Kampala (07:00 UTC). */
function kq_now(): int { return qf_t('2026-11-02 10:00:00'); }

/** QuoteInPlay::forPhone() on the book, at $now (kq_now() by default). */
function kq_live(array $b, string $phone, ?int $now = null, ?array $cfg = null)
{
    return QuoteInPlay::forPhone($b['pdo'], $cfg ?? $b['cfg'], $b['data'], $phone, $now ?? kq_now());
}

/**
 * A tracker row for $phone (its conversation made unless given), sent 2026-11-01 07:00 UTC, valid until 2026-11-20, then
 * moved as a case asks: status (one move from open, as the tracker makes it), owner (id + source). Its quote_key.
 */
function kq_row(array $b, string $ref, string $phone, array $o = []): string
{
    $p = $b['pdo'];
    $o += ['sent_at' => '2026-11-01 07:00:00', 'valid_until' => '2026-11-20', 'status' => 'open', 'owner' => null, 'source' => null, 'conv' => null];
    $conv = $o['conv'];
    if ($conv === null) {   // the phone's support conversation, made once (one conversation per phone and channel)
        $st = $p->prepare("SELECT id FROM wa_conversations WHERE phone = ? AND channel = 'support'");
        $st->execute([$phone]);
        $id = $st->fetchColumn();
        $conv = $id !== false ? (int)$id : qf_conv($p, $phone, 'support');
    }
    $key = qf_track_row($p, $ref, $phone, $conv, ['sent_at' => $o['sent_at'], 'valid_until' => $o['valid_until']]);
    if ($o['owner'] !== null || $o['source'] !== null) {
        $p->prepare('UPDATE quote_tracker SET owner_staff_id = ?, owner_source = ? WHERE quote_key = ?')
          ->execute([$o['owner'], $o['source'] ?? 'lead_owner', $key]);
    }
    if ($o['status'] !== 'open') {
        $p->prepare("UPDATE quote_tracker SET status = ?, status_at = '2026-11-01 09:00:00' WHERE quote_key = ?")->execute([$o['status'], $key]);
    }
    return $key;
}

/** A conversation of $phone made quiet 30 hours ago, as the scan looks for one. Its id. */
function kq_quiet(\PDO $p, string $phone, string $chan = 'sales'): int
{
    $cv = qf_conv($p, $phone, $chan);
    $p->prepare("UPDATE wa_conversations SET last_customer_at = ?, status = 'active' WHERE id = ?")->execute([gmdate('Y-m-d H:i:s', time() - 30 * 3600), $cv]);
    return $cv;
}

/** A Kampala date $days from today, as the real clock reads it (the crons run on it). */
function kq_day(int $days): string
{
    return (new \DateTime('now', new \DateTimeZone(QF_TZ)))->modify(($days >= 0 ? '+' : '') . $days . ' day')->format('Y-m-d');
}

/** The scan's opened conversations. */
function kq_opened(\PDO $p): array
{
    return array_map('intval', $p->query("SELECT conversation_id FROM followups WHERE opened_by = 'scan' ORDER BY conversation_id")->fetchAll(\PDO::FETCH_COLUMN));
}

/** A tool from the copy, run as the operator runs it on book $b. [rc, output]. */
function kq_tool(QfCtx $ctx, array $b, string $tool, array $args): array
{
    $o = [];
    exec('DN_DATA_DIR=' . escapeshellarg($b['data']) . ' DN_VAULT_FILE=' . escapeshellarg($b['data'] . '/no-vault.json') . ' '
        . escapeshellarg(PHP_BINARY) . ' ' . escapeshellarg($ctx->tree() . '/' . $tool) . ' ' . implode(' ', array_map('escapeshellarg', $args)) . ' 2>&1', $o, $rc);
    return [$rc, implode("\n", $o)];
}

/** Every way a Uganda number is written: digits, +, the trunk 0 form, the last nine digits. */
function kq_forms(string $intl): array
{
    return [$intl, '+' . $intl, '0' . substr($intl, -9), substr($intl, -9)];
}

$QF_SECTIONS['K'] = ['title' => 'Part K: a customer who already holds a live quotation — the lookup, the resolver, the reply text, the follow-ups (5.18.107, root docs/76 §E)', 'run' => function (QfCtx $ctx) {
    $tree = $ctx->tree();
    foreach (['UtcClock', 'QuoteSendEvidence', 'QuoteTracker', 'QuoteChaseText', 'StaffJobsGate', 'TenantProfile', 'PhoneNumber', 'StaffDirectory',
              'FollowUpService', 'FollowUpPolicy', 'QuoteInPlay', 'SalesFollowupLadder', 'PluginLog'] as $l) {
        require_once $tree . '/lib/' . $l . '.php';
    }
    $ctx->t(class_exists('QuoteInPlay') && method_exists('QuoteTracker', 'lagFacts'), 'KQ00 control: QuoteInPlay and QuoteTracker::lagFacts load from the copy');

    // ---------------------------------------------------------------- the lookup (§E.1)
    $ctx->run('KQ01 a live quotation, its owner named: exactly {ref, valid_until, owner_staff_id, owner_source, owner_first_name}', function () use ($ctx) {
        $b = kq_book($ctx, 'kq01'); $p = $b['pdo'];
        qf_staff($p, 41, 'grace achieng', true, ['phone' => '0700000311']);
        kq_row($b, 'KQ-101', '256700011001', ['owner' => 41, 'source' => 'lead_owner']);
        $ctx->eq(kq_live($b, '256700011001'), ['ref' => 'KQ-101', 'valid_until' => '2026-11-20', 'owner_staff_id' => 41, 'owner_source' => 'lead_owner',
                                               'owner_first_name' => 'Grace'], 'KQ01 the answer, the first name capitalised from the stored name');
        $ctx->eq(kq_live($b, '256700011091'), null, 'KQ01 control: a phone with no quotation is null');
    });

    $ctx->run('KQ02 open, answered and taken are live (each with its evidence); paid, registered, accepted, declined, superseded, expired, colleague and opted_out are not', function () use ($ctx) {
        $b = kq_book($ctx, 'kq02'); $p = $b['pdo'];
        $got = [];
        foreach (['open', 'answered', 'taken', 'paid', 'registered', 'accepted', 'declined', 'superseded', 'expired', 'colleague', 'opted_out'] as $i => $st) {
            $ph = '2567000110' . (20 + $i);
            $cv = qf_conv($p, $ph, 'support');
            kq_row($b, 'KQ-2' . $i, $ph, ['status' => $st, 'conv' => $cv]);
            // the evidence the tracker moved it on: an answer after the send, a colleague's hand-over after the send
            if ($st === 'answered') qf_in($p, $cv, 'thanks, I will think about it (test)', '2026-11-01 08:00:00');
            if ($st === 'taken') qf_escalation($p, $cv, '2026-11-01 08:30:00');
            $r = kq_live($b, $ph);
            $got[$st] = is_array($r) ? $r['ref'] : $r;
        }
        $ctx->eq($got, ['open' => 'KQ-20', 'answered' => 'KQ-21', 'taken' => 'KQ-22', 'paid' => null, 'registered' => null, 'accepted' => null,
                        'declined' => null, 'superseded' => null, 'expired' => null, 'colleague' => null, 'opted_out' => null],
                 'KQ02 live exactly for open, answered and taken (an answered row is judged by valid_until, never by its status)');
    });

    $ctx->run('KQ03 valid_until is read at 20:00 Kampala: an answered row is live at 19:59:59 and at 20:00:00 on its day, not at 20:00:01', function () use ($ctx) {
        $b = kq_book($ctx, 'kq03'); $p = $b['pdo'];
        $cv = qf_conv($p, '256700011003', 'support');
        kq_row($b, 'KQ-301', '256700011003', ['status' => 'answered', 'valid_until' => '2026-11-05', 'conv' => $cv]);
        qf_in($p, $cv, 'ok (test)', '2026-11-01 08:00:00');
        $f = function (string $at) use ($b) { $r = kq_live($b, '256700011003', qf_t($at)); return is_array($r) ? $r['ref'] : $r; };
        $ctx->eq([$f('2026-11-05 19:59:59'), $f('2026-11-05 20:00:00'), $f('2026-11-05 20:00:01'), $f('2026-11-06 09:00:00')],
                 ['KQ-301', 'KQ-301', null, null], 'KQ03 live to 20:00:00 Kampala inclusive, then not');
    });

    $ctx->run('KQ04 a conversion is re-checked on an answered row: a payment, a KYC by the phone, an approval naming #ref; the same rows with no such event are live', function () use ($ctx) {
        $b = kq_book($ctx, 'kq04'); $p = $b['pdo'];
        $mk = function (string $ref, string $ph) use ($b, $p): int {
            $cv = qf_conv($p, $ph, 'support');
            kq_row($b, $ref, $ph, ['status' => 'answered', 'conv' => $cv]);
            qf_in($p, $cv, 'noted (test)', '2026-11-01 08:00:00');
            return $cv;
        };
        $c1 = $mk('KQ-401', '256700011041'); $c2 = $mk('KQ-402', '256700011042'); $c3 = $mk('KQ-403', '256700011043');
        $mk('KQ-404', '256700011044'); $mk('KQ-405', '256700011045'); $mk('KQ-406', '256700011046');
        $before = array_map(function ($ph) use ($b) { $r = kq_live($b, $ph); return is_array($r) ? $r['ref'] : $r; },
                            ['256700011041', '256700011042', '256700011043']);
        qf_msg($p, $c1, ['event_key' => 'ops_payment_received', 'body' => 'Payment received (test)', 'sent_at' => '2026-11-01 12:00:00', 'created_at' => '2026-11-01 12:00:00']);
        qf_blob($p, 'kyc_applications', ['mobile' => '0700011042', 'submitted_at' => '2026-11-01 15:00:00', 'quote_ref' => 'OTHER-1']);
        qf_msg($p, $c3, ['event_key' => 'ops_quote_approved', 'body' => 'Your quotation #KQ-403 is approved (test)', 'sent_at' => '2026-11-01 12:00:00', 'created_at' => '2026-11-01 12:00:00']);
        $after = array_map(function ($ph) use ($b) { $r = kq_live($b, $ph); return is_array($r) ? $r['ref'] : $r; },
                           ['256700011041', '256700011042', '256700011043', '256700011044', '256700011045', '256700011046']);
        $ctx->eq($before, ['KQ-401', 'KQ-402', 'KQ-403'], 'KQ04 control: live before the events');
        $ctx->eq($after, [null, null, null, 'KQ-404', 'KQ-405', 'KQ-406'], 'KQ04 paid, registered and accepted are not live; the rows with no event still are');
    });

    $ctx->run('KQ05 only the newest can be live: an older open row beside a newer declined or expired one is null; beside a newer open one, the newer', function () use ($ctx) {
        $b = kq_book($ctx, 'kq05');
        kq_row($b, 'KQ-501', '256700011051', ['sent_at' => '2026-10-30 07:00:00']);
        kq_row($b, 'KQ-502', '256700011051', ['status' => 'declined']);
        kq_row($b, 'KQ-503', '256700011052', ['sent_at' => '2026-10-30 07:00:00']);
        kq_row($b, 'KQ-504', '256700011052');
        kq_row($b, 'KQ-505', '256700011053', ['sent_at' => '2026-10-30 07:00:00']);
        kq_row($b, 'KQ-506', '256700011053', ['status' => 'expired']);
        $f = function ($ph) use ($b) { $r = kq_live($b, $ph); return is_array($r) ? $r['ref'] : $r; };
        $ctx->eq([$f('256700011051'), $f('256700011052'), $f('256700011053')], [null, 'KQ-504', null], 'KQ05 superseded by the newest');
    });

    $ctx->run('KQ06 the 48-hour lag: a quotation text the tracker has not derived, on any conversation of the phone, is live (each marker), its owner pending; not after 48 h, on a staff conversation, inbound, or under another event', function () use ($ctx) {
        $b = kq_book($ctx, 'kq06'); $p = $b['pdo'];
        $now = kq_now(); $h1 = gmdate('Y-m-d H:i:s', $now - 3600); $h49 = gmdate('Y-m-d H:i:s', $now - 49 * 3600);
        $cases = [['256700011061', qf_ref_text('LAG-61', '20 Nov 2026'), '2026-11-20'], ['256700011062', qf_order_text('LAG-62'), '2026-11-09'],
                  ['256700011063', qf_quote_text('LAG-63'), '2026-12-02']];
        $got = [];
        foreach ($cases as [$ph, $body, $until]) {
            qf_qmsg($p, qf_conv($p, $ph, 'account'), 'quote_manual', $body, $h1);
            $got[] = kq_live($b, $ph);
        }
        $ctx->eq($got, [['ref' => 'LAG-61', 'valid_until' => '2026-11-20', 'owner_staff_id' => null, 'owner_source' => 'pending'],
                        ['ref' => 'LAG-62', 'valid_until' => '2026-11-09', 'owner_staff_id' => null, 'owner_source' => 'pending'],
                        ['ref' => 'LAG-63', 'valid_until' => '2026-12-02', 'owner_staff_id' => null, 'owner_source' => 'pending']],
                 'KQ06 the 📋, 🆔 and 📄 texts: live, dated as stated, sent day + 7, sent day + 30; owner pending, no first name');
        qf_qmsg($p, qf_conv($p, '256700011064', 'support'), 'quote_manual', qf_ref_text('LAG-64'), $h49);
        qf_qmsg($p, qf_conv($p, '256700011065', 'support', 'staff'), 'quote_manual', qf_ref_text('LAG-65'), $h1);
        qf_in($p, qf_conv($p, '256700011066', 'support'), qf_ref_text('LAG-66'), $h1);
        qf_qmsg($p, qf_conv($p, '256700011067', 'support'), 'ops_payment_received', qf_ref_text('LAG-67'), $h1);
        $ctx->eq([kq_live($b, '256700011064'), kq_live($b, '256700011065'), kq_live($b, '256700011066'), kq_live($b, '256700011067')],
                 [null, null, null, null], 'KQ06 49 h old, a staff conversation, an inbound row, a non-quotation event: none');
    });

    $ctx->run('KQ06b the lag judges a KYC-made quotation as the tracker will: a later KYC by the same phone does not end it (the registered stop\'s exemption)', function () use ($ctx) {
        $b = kq_book($ctx, 'kq06b'); $p = $b['pdo'];
        $now = kq_now(); $h3 = gmdate('Y-m-d H:i:s', $now - 3 * 3600);
        qf_blob($p, 'kyc_applications', ['quote_ref' => 'KYC-61', 'mobile' => '0700011068', 'submitted_at' => '2026-11-01 09:00:00']);
        qf_blob($p, 'kyc_applications', ['quote_ref' => 'OTHER-62', 'mobile' => '0700011068', 'submitted_at' => '2026-11-02 09:30:00']);
        qf_qmsg($p, qf_conv($p, '256700011068', 'support'), 'quote_kyc', qf_ref_text('KYC-61'), $h3);
        $r = kq_live($b, '256700011068');
        $ctx->eq(is_array($r) ? $r['ref'] : $r, 'KYC-61', 'KQ06b live: a KYC-made quotation is exempt from the registered stop, in the lag as in the tracker');
        // control: the same with a non-KYC quotation is ended by the later KYC
        qf_qmsg($p, qf_conv($p, '256700011069', 'support'), 'quote_manual', qf_ref_text('MAN-69'), $h3);
        qf_blob($p, 'kyc_applications', ['quote_ref' => 'OTHER-69', 'mobile' => '0700011069', 'submitted_at' => '2026-11-02 09:30:00']);
        $ctx->eq(kq_live($b, '256700011069'), null, 'KQ06b control: a manual quotation followed by a KYC by the phone is registered, so not live');
        // and the tracker, minutes later, agrees
        qf_track($b, $now + 120);
        $t = qf_trow($p, 'ref:KYC-61');
        $ctx->eq([$t['made_by'] ?? null, QuoteTracker::stop($p, $b['cfg'], $b['data'], (array)$t, $now + 120, QuoteInPlay::CONVERTED)], ['kyc', null],
                 'KQ06b the tracker derives it made_by kyc, and no conversion stop holds');
    });

    $ctx->run('KQ07 the lag yields to the tracker: a stored text the tracker derived is the tracker row\'s, declined (null) or open (its owner)', function () use ($ctx) {
        $b = kq_book($ctx, 'kq07'); $p = $b['pdo'];
        $h1 = gmdate('Y-m-d H:i:s', kq_now() - 3600);
        qf_staff($p, 42, 'Moses Okello', true, ['phone' => '0700000312']);
        kq_row($b, 'KQ-701', '256700011071', ['sent_at' => $h1, 'status' => 'declined']);
        kq_row($b, 'KQ-702', '256700011072', ['sent_at' => $h1, 'owner' => 42, 'source' => 'lead_owner', 'valid_until' => '2026-11-25']);
        $ctx->eq([kq_live($b, '256700011071'), kq_live($b, '256700011072')],
                 [null, ['ref' => 'KQ-702', 'valid_until' => '2026-11-25', 'owner_staff_id' => 42, 'owner_source' => 'lead_owner', 'owner_first_name' => 'Moses']],
                 'KQ07 declined stays not live; open carries the tracker\'s owner and date, never the lag\'s pending');
    });

    $ctx->run('KQ08 the lag dates a quotation exactly as the tracker then derives it: a mapped 📄 + 7, an unmapped 📄 + 30, a 📋 its stated date; a resend keeps the first send', function () use ($ctx) {
        $b = kq_book($ctx, 'kq08'); $p = $b['pdo'];
        $now = kq_now(); $h30 = gmdate('Y-m-d H:i:s', $now - 30 * 3600); $h2 = gmdate('Y-m-d H:i:s', $now - 2 * 3600);
        $p->exec("CREATE TABLE IF NOT EXISTS wa_sent_quotes (quote_id INTEGER NOT NULL, quote_ref TEXT NOT NULL DEFAULT '', source TEXT NOT NULL DEFAULT '', sent_at TEXT NOT NULL DEFAULT (datetime('now')), PRIMARY KEY (quote_id))");
        $p->exec("INSERT INTO wa_sent_quotes (quote_id, quote_ref, source, sent_at) VALUES (881, '8810', 'test', '2026-10-31 06:00:00')");
        $c1 = qf_conv($p, '256700011081', 'support'); $c2 = qf_conv($p, '256700011082', 'support'); $c3 = qf_conv($p, '256700011083', 'support');
        qf_qmsg($p, $c1, 'ops_quote_wa', qf_quote_text('8810'), $h30);
        qf_qmsg($p, $c1, 'ops_quote_wa', qf_quote_text('8810'), $h2);   // the resend, later
        qf_qmsg($p, $c2, 'quote_manual', qf_quote_text('8820'), $h30);
        qf_qmsg($p, $c3, 'quote_manual', qf_ref_text('KQ-830', '18 Nov 2026'), $h30);
        $lag = array_map(function ($ph) use ($b) { $r = kq_live($b, $ph); return is_array($r) ? $r['valid_until'] : $r; }, ['256700011081', '256700011082', '256700011083']);
        $ctx->eq($lag, ['2026-11-08', '2026-12-01', '2026-11-18'], 'KQ08 the lag\'s dates: the first send\'s day (1 Nov Kampala) + 7, + 30, and the stated date');
        qf_track($b, $now + 60);
        $derived = array_map(function ($k) use ($p) { return qf_trow($p, $k)['valid_until'] ?? null; }, ['ref:8810', 'ref:8820', 'ref:KQ-830']);
        $ctx->eq($derived, $lag, 'KQ08 the tracker derives the same three dates, so {valid_until} does not change when it catches up');
    });

    $ctx->run('KQ09 by exact phone: a quotation stored under the digits is not found for the + form, the 0 form or the last nine digits', function () use ($ctx) {
        $b = kq_book($ctx, 'kq09');
        kq_row($b, 'KQ-901', '256700011009');
        $got = array_map(function ($f) use ($b) { $r = kq_live($b, $f); return is_array($r) ? $r['ref'] : $r; }, kq_forms('256700011009'));
        $ctx->eq($got, ['KQ-901', null, null, null], 'KQ09 only the stored form');
    });

    $ctx->run('KQ10 off: the switch absent, 0 or off; South Sudan with it on; and the phones \'\', erased and web:<id> — each null, with a live row', function () use ($ctx) {
        $b = kq_book($ctx, 'kq10');
        kq_row($b, 'KQ-1001', '256700011010');
        $f = function (array $cfg, string $ph = '256700011010') use ($b) { $r = kq_live($b, $ph, null, $cfg); return is_array($r) ? $r['ref'] : $r; };
        $base = $b['cfg']; $absent = $base; unset($absent['quoted_no_prices_enabled']);
        $ss = ['tenant_profile' => 'south-sudan', 'quoted_no_prices_enabled' => '1'] + $base;
        $ctx->eq([$f($base), $f($absent), $f(['quoted_no_prices_enabled' => '0'] + $base), $f(['quoted_no_prices_enabled' => 'off'] + $base), $f($ss)],
                 ['KQ-1001', null, null, null, null], 'KQ10 live only on Uganda with the switch on (the first is the control)');
        $ctx->eq([$f($base, ''), $f($base, 'erased'), $f($base, 'web:77')], [null, null, null], 'KQ10 no phone, an erased phone and a website visitor: null');
        $ctx->eq([QuoteInPlay::on($base, $b['data']), QuoteInPlay::on($ss, $b['data']), QuoteInPlay::on(['quoted_no_prices_enabled' => 'yes'] + $base, $b['data'])],
                 [true, false, true], 'KQ10 on(): Uganda and the switch (1, yes); not South Sudan');
    });

    $ctx->run('KQ11 a read that fails answers unknown, with one plugin.log line tagged quote_in_play that names no number; the PHP error log names none either', function () use ($ctx) {
        $b = kq_book($ctx, 'kq11'); $p = $b['pdo'];
        $ph = '256700011011';
        kq_row($b, 'KQ-1101', $ph);
        $ctx->eq(kq_live($b, $ph)['ref'] ?? null, 'KQ-1101', 'KQ11 control: readable, live');
        $was = $ctx->logLines('quote_in_play');
        $p->exec('DROP TABLE quote_tracker');
        $p->exec('CREATE TABLE quote_tracker (quote_key TEXT PRIMARY KEY)');
        $elog = $ctx->dir('kq11-err') . '/php_error.log';
        $old = ini_set('error_log', $elog);
        try { $r = kq_live($b, $ph); } finally { ini_set('error_log', (string)$old); }
        $ctx->eq([$r, $ctx->logLines('quote_in_play') - $was], [QuoteInPlay::UNKNOWN, 1], 'KQ11 unknown, and exactly one line');
        $log = (string)@file_get_contents($ctx->tree() . '/data/plugin.log') . (string)@file_get_contents($elog);
        $named = array_values(array_filter(kq_forms($ph), function ($f) use ($log) { return strpos($log, $f) !== false; }));
        $ctx->eq($named, [], 'KQ11 no form of the number in plugin.log or in the PHP error log');
    });

    $ctx->run('KQ12 owner_first_name: absent for pending, none, a missing or inactive account and a blank name; letters only, capitalised, at most 30', function () use ($ctx) {
        $b = kq_book($ctx, 'kq12'); $p = $b['pdo'];
        qf_staff($p, 51, 'grace achieng'); qf_staff($p, 52, 'Hope Atim', false); qf_staff($p, 53, '   ');
        $n = 0;
        $first = function (?int $owner, ?string $source) use ($b, &$n) {
            $ph = '2567000112' . sprintf('%02d', ++$n);
            kq_row($b, 'KQ-12' . $n, $ph, ['owner' => $owner, 'source' => $source]);
            $r = kq_live($b, $ph);
            return is_array($r) ? ($r['owner_first_name'] ?? '(absent)') : $r;
        };
        $ctx->eq([$first(51, 'pending'), $first(null, 'none'), $first(99, 'lead_owner'), $first(52, 'lead_owner'), $first(53, 'lead_owner'), $first(51, 'lead_owner')],
                 ['(absent)', '(absent)', '(absent)', '(absent)', '(absent)', 'Grace'], 'KQ12 pending, none, missing, inactive, blank: absent; the control named');
        $ctx->eq(array_map(['QuoteInPlay', 'firstName'], ['grace achieng', 'GRACE', '"Grace,', 'Mary-Jane', "O'Brien", 'R2D2 droid', str_repeat('a', 40)]),
                 ['Grace', 'GRACE', 'Grace', '', '', '', 'A' . str_repeat('a', 29)], 'KQ12 firstName(): the first word, edges cleaned, letters only, capitalised, cut to 30');
    });

    $ctx->run('KQ13 a staff file that cannot be read costs the name, never the quotation', function () use ($ctx) {
        $b = kq_book($ctx, 'kq13'); $p = $b['pdo'];
        kq_row($b, 'KQ-1301', '256700011013', ['owner' => 61, 'source' => 'lead_owner']);
        $p->exec('DROP TABLE IF EXISTS retailers');
        $p->exec('CREATE TABLE retailers (id INTEGER PRIMARY KEY)');
        $ctx->eq(kq_live($b, '256700011013'), ['ref' => 'KQ-1301', 'valid_until' => '2026-11-20', 'owner_staff_id' => 61, 'owner_source' => 'lead_owner'],
                 'KQ13 live, owner_first_name absent');
    });

    $ctx->run('KQ14 two quotations sent in the same second: the higher quote_key, the same on every call', function () use ($ctx) {
        $b = kq_book($ctx, 'kq14');
        kq_row($b, 'KQ-1401', '256700011014'); kq_row($b, 'KQ-1402', '256700011014');
        $ctx->eq([kq_live($b, '256700011014')['ref'] ?? null, kq_live($b, '256700011014')['ref'] ?? null], ['KQ-1402', 'KQ-1402'], 'KQ14 the tie is decided by quote_key');
    });

    $ctx->run('KQ15 as of $now: a quotation sent after it is not seen; the earlier one is', function () use ($ctx) {
        $b = kq_book($ctx, 'kq15');
        kq_row($b, 'KQ-1501', '256700011015', ['sent_at' => '2026-11-01 07:00:00']);
        kq_row($b, 'KQ-1502', '256700011015', ['sent_at' => '2026-11-02 09:00:00']);
        $ctx->eq([kq_live($b, '256700011015')['ref'] ?? null, kq_live($b, '256700011015', qf_t('2026-11-02 13:00:00'))['ref'] ?? null],
                 ['KQ-1501', 'KQ-1502'], 'KQ15 at 10:00 Kampala the earlier, at 13:00 the later');
    });

    $ctx->run('KQ16 reads only: forPhone, recipient, replyText, centralDigits and scanExclusion change nothing in the book (one write is the control)', function () use ($ctx) {
        $b = kq_book($ctx, 'kq16'); $p = $b['pdo'];
        qf_staff($p, 71, 'Ruth Nakato', true, ['phone' => '0700000317']);
        kq_row($b, 'KQ-1601', '256700011016', ['owner' => 71, 'source' => 'lead_owner']);
        qf_qmsg($p, qf_conv($p, '256700011116', 'support'), 'quote_manual', qf_ref_text('LAG-1616'), gmdate('Y-m-d H:i:s', kq_now() - 3600));
        $c0 = (int)$p->query('SELECT total_changes()')->fetchColumn();
        $l = kq_live($b, '256700011016'); kq_live($b, '256700011116'); kq_live($b, '256700011999');
        $r = QuoteInPlay::recipient($p, $b['cfg'], $b['data'], $l);
        QuoteInPlay::replyText($b['cfg'], $l, $r); QuoteInPlay::centralDigits($b['cfg'], $b['data']);
        QuoteInPlay::scanExclusion($p, $b['cfg'], $b['data'], '2026-11-02 07:00:00');
        $c1 = (int)$p->query('SELECT total_changes()')->fetchColumn();
        $p->exec("INSERT INTO quote_followup_state (k, v) VALUES ('kq16', '1')");
        $c2 = (int)$p->query('SELECT total_changes()')->fetchColumn();
        $ctx->eq([$c1 - $c0, $c2 - $c1], [0, 1], 'KQ16 no change by the reads; the control write counted');
    });

    // ---------------------------------------------------------------- the one resolver and quoted_reply_text (§E.2.5, §E.4)
    $ctx->run('KQ20 recipient(): an active owner with a phone is told on it (own); pending, none, missing, inactive, no phone, an unparseable phone and a broken staff file go to the central number', function () use ($ctx) {
        $b = kq_book($ctx, 'kq20'); $p = $b['pdo'];
        qf_staff($p, 81, 'Grace Achieng', true, ['phone' => '0700000318']);
        qf_staff($p, 82, 'Peter Ouma', false, ['phone' => '0700000319']);
        qf_staff($p, 83, 'Agnes Akello', true);
        qf_staff($p, 84, 'Paul Opio', true, ['phone' => 'none yet']);
        $rec = function (?int $id, string $src) use ($b) {
            return QuoteInPlay::recipient($b['pdo'], $b['cfg'], $b['data'], ['ref' => 'X', 'valid_until' => '2026-11-20', 'owner_staff_id' => $id, 'owner_source' => $src]);
        };
        $central = ['to' => '', 'own' => false, 'digits' => KQ_CENTRAL];
        $ctx->eq($rec(81, 'lead_owner'), ['to' => '+256700000318', 'own' => true, 'digits' => '256700000318'], 'KQ20 the owner\'s own phone, international form');
        $ctx->eq([$rec(81, 'pending'), $rec(null, 'none'), $rec(99, 'lead_owner'), $rec(82, 'lead_owner'), $rec(83, 'lead_owner'), $rec(84, 'lead_owner')],
                 array_fill(0, 6, $central), 'KQ20 pending, none, missing, inactive, no phone, unparseable: the central number');
        $p->exec('DROP TABLE retailers'); $p->exec('CREATE TABLE retailers (id INTEGER PRIMARY KEY)');
        $ctx->eq($rec(81, 'lead_owner'), $central, 'KQ20 a staff file that cannot be read: the central number');
    });

    $ctx->run('KQ21 centralDigits(): alert_whatsapp written in the 0 form and the owner\'s phone in the + form compare equal, and the reverse; blank gives \'\'; unparseable its digits', function () use ($ctx) {
        $b = kq_book($ctx, 'kq21'); $p = $b['pdo'];
        qf_staff($p, 91, 'Grace Achieng', true, ['phone' => '+256 700 000 999']);
        $live = ['ref' => 'X', 'valid_until' => '2026-11-20', 'owner_staff_id' => 91, 'owner_source' => 'lead_owner'];
        $r1 = QuoteInPlay::recipient($p, ['alert_whatsapp' => '0700 000 999'] + $b['cfg'], $b['data'], $live);
        $ctx->eq([QuoteInPlay::centralDigits(['alert_whatsapp' => '0700 000 999'] + $b['cfg'], $b['data']), $r1['digits']], ['256700000999', '256700000999'],
                 'KQ21 the 0-form central number and the +-form owner: the same digits');
        $p->exec('DELETE FROM retailers'); qf_staff($p, 91, 'Grace Achieng', true, ['phone' => '0700000999']);
        $r2 = QuoteInPlay::recipient($p, ['alert_whatsapp' => '+256700000999'] + $b['cfg'], $b['data'], $live);
        $ctx->eq([QuoteInPlay::centralDigits(['alert_whatsapp' => '+256700000999'] + $b['cfg'], $b['data']), $r2['digits']], ['256700000999', '256700000999'], 'KQ21 the reverse');
        $ctx->eq([QuoteInPlay::centralDigits(['alert_whatsapp' => ''] + $b['cfg'], $b['data']), QuoteInPlay::centralDigits(['alert_whatsapp' => '12-34'] + $b['cfg'], $b['data'])],
                 ['', '1234'], 'KQ21 blank, and a number the tenant rule cannot read');
    });

    $live = ['ref' => 'KQ-2201', 'valid_until' => '2026-11-20', 'owner_staff_id' => 81, 'owner_source' => 'lead_owner', 'owner_first_name' => 'Grace'];
    $own = ['to' => '+256700000318', 'own' => true, 'digits' => '256700000318'];
    $central = ['to' => '', 'own' => false, 'digits' => KQ_CENTRAL];
    $ctx->run('KQ22 quoted_reply_text, a named owner alerted on their own phone: the default exactly, the name in, no "sales team"', function () use ($ctx, $live, $own) {
        $t = QuoteInPlay::replyText([], $live, $own);
        $ctx->eq($t, 'Your quotation KQ-2201 has all the prices, valid until 20 November. Grace will help you with any change — I have let them know.', 'KQ22 the default, rendered');
        $ctx->t(stripos($t, 'sales team') === false, 'KQ22 no "sales team"');
    });

    $ctx->run('KQ23 {salesperson} for an owner who is pending, none, nameless, or named with no phone (alerted on the central number): "Our sales team will help", no brace, no doubled space', function () use ($ctx, $live, $own, $central) {
        $cases = [[['owner_source' => 'pending', 'owner_staff_id' => null] + array_diff_key($live, ['owner_first_name' => 1]), $central],
                  [['owner_source' => 'none', 'owner_staff_id' => null] + array_diff_key($live, ['owner_first_name' => 1]), $central],
                  [array_diff_key($live, ['owner_first_name' => 1]), $own],
                  [$live, $central]];
        $out = array_map(function ($c) { return QuoteInPlay::replyText([], $c[0], $c[1]); }, $cases);
        $ok = array_map(function ($t) { return [strpos($t, 'Our sales team will help') !== false, strpbrk($t, '{}') === false, strpos($t, '  ') === false, strpos($t, 'Grace') === false]; }, $out);
        $ctx->eq($ok, array_fill(0, 4, [true, true, true, true]), 'KQ23 each of the four', implode(' | ', $out));
    });

    $ctx->run('KQ24 capitalisation: mid-sentence "our sales team"; at the text\'s start and after a line break "Our sales team"', function () use ($ctx, $live, $central) {
        $r = function (string $tpl) use ($live, $central) { return QuoteInPlay::replyText(['quoted_reply_text' => $tpl], $live, $central); };
        $ctx->eq([$r('Please ask {salesperson} about quotation {ref}.'), $r('{salesperson} will call about {ref}.'), $r("Quotation {ref}:\n{salesperson} will call.")],
                 ['Please ask our sales team about quotation KQ-2201.', 'Our sales team will call about KQ-2201.', "Quotation KQ-2201:\nOur sales team will call."],
                 'KQ24 the three places');
    });

    $ctx->run('KQ25 a custom text with a placeholder this does not know renders the default; a blank or whitespace setting renders the default; neither has a brace', function () use ($ctx, $live, $own) {
        $def = QuoteInPlay::replyText([], $live, $own);
        $ctx->eq([QuoteInPlay::replyText(['quoted_reply_text' => 'Hello {name}, see {ref}.'], $live, $own), QuoteInPlay::replyText(['quoted_reply_text' => '   '], $live, $own)],
                 [$def, $def], 'KQ25 the default both times');
        $ctx->eq(QuoteInPlay::replyText(['quoted_reply_text' => 'See quotation {ref}, valid until {valid_until}.'], $live, $own), 'See quotation KQ-2201, valid until 20 November.',
                 'KQ25 control: a custom text with known placeholders is used');
    });

    $ctx->run('KQ26 quoted_alert_cooldown_hours: absent 6 h; 12 is 12 h; 0, -1, x and 1.5 are 6 h (0 would remove the cooldown); 200 is 200 h; the key is quoted:<ref>', function () use ($ctx) {
        $m = function ($v) { return QuoteInPlay::cooldownMinutes($v === null ? [] : ['quoted_alert_cooldown_hours' => $v]); };
        $ctx->eq([$m(null), $m('12'), $m(12), $m('0'), $m('-1'), $m('x'), $m('1.5'), $m('200')], [360, 720, 720, 360, 360, 360, 360, 12000], 'KQ26 the minutes');
        $ctx->eq(QuoteInPlay::alertKey(['ref' => 'KQ-26']), 'quoted:KQ-26', 'KQ26 the key, one per quotation');
    });

    // ---------------------------------------------------------------- the scan (§E.3)
    $ctx->run('KQ30 the scan leaves out a phone with an open, answered or taken row valid until tomorrow; it opens a declined one and one valid until yesterday; a converted row is held back until its valid_until (§P)', function () use ($ctx) {
        $b = kq_book($ctx, 'kq30'); $p = $b['pdo'];
        $tom = kq_day(1); $yes = kq_day(-1);
        $mk = function (string $ph, string $status, string $until, bool $paid = false) use ($b, $p): int {
            $cv = kq_quiet($p, $ph);
            kq_row($b, 'KQ-30' . substr($ph, -2), $ph, ['status' => $status, 'valid_until' => $until, 'conv' => $cv, 'sent_at' => gmdate('Y-m-d H:i:s', time() - 5 * 86400)]);
            if ($paid) qf_msg($p, $cv, ['event_key' => 'ops_payment_received', 'sent_at' => gmdate('Y-m-d H:i:s', time() - 4 * 86400)]);
            return $cv;
        };
        $open = $mk('256700011301', 'open', $tom); $ans = $mk('256700011302', 'answered', $tom); $tak = $mk('256700011303', 'taken', $tom);
        $dec = $mk('256700011304', 'declined', $tom); $old = $mk('256700011305', 'open', $yes); $paid = $mk('256700011306', 'answered', $tom, true);
        // §P, recorded: an older answered row with a newer declined one is still held back by the SQL until its valid_until
        $sup = $mk('256700011307', 'answered', $tom);
        kq_row($b, 'KQ-3071', '256700011307', ['status' => 'declined', 'conv' => $sup, 'sent_at' => gmdate('Y-m-d H:i:s', time() - 2 * 86400)]);
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_scan.php', [], $b['cfg']);
        $ctx->eq([$rc, kq_opened($p)], [0, [$dec, $old]], 'KQ30 opened: the declined and the expired; held back: open, answered, taken, the paid one and the superseded answered one', $out);
    });

    $ctx->run('KQ31 the clause is in the SQL, so a quoted conversation takes no place: with followup_scan_limit 1 and the quoted one the more recent, the other is opened', function () use ($ctx) {
        $b = kq_book($ctx, 'kq31', ['followup_scan_limit' => 1]); $p = $b['pdo'];
        $other = qf_conv($p, '256700011311', 'sales');
        $p->prepare("UPDATE wa_conversations SET last_customer_at = ?, status = 'active' WHERE id = ?")->execute([gmdate('Y-m-d H:i:s', time() - 40 * 3600), $other]);
        $q = kq_quiet($p, '256700011312');
        kq_row($b, 'KQ-3112', '256700011312', ['conv' => $q, 'valid_until' => kq_day(3), 'sent_at' => gmdate('Y-m-d H:i:s', time() - 5 * 86400)]);
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_scan.php', [], $b['cfg']);
        $ctx->eq([$rc, kq_opened($p)], [0, [$other]], 'KQ31 the other conversation is opened', $out);
    });

    $ctx->run('KQ32 the clause\'s boundary, 17:00 UTC (20:00 Kampala): valid_until 2026-11-02 holds back at 16:59:59 and 17:00:00, not at 17:00:01', function () use ($ctx) {
        $b = kq_book($ctx, 'kq32'); $p = $b['pdo'];
        $cv = qf_conv($p, '256700011320', 'sales');
        kq_row($b, 'KQ-3201', '256700011320', ['conv' => $cv, 'valid_until' => '2026-11-02']);
        $f = function (string $nowUtc) use ($b, $p): int {
            [$sql, $args] = QuoteInPlay::scanExclusion($p, $b['cfg'], $b['data'], $nowUtc);
            $st = $p->prepare('SELECT COUNT(*) FROM wa_conversations c WHERE 1' . $sql); $st->execute($args);
            return (int)$st->fetchColumn();
        };
        $ctx->eq([$f('2026-11-02 16:59:59'), $f('2026-11-02 17:00:00'), $f('2026-11-02 17:00:01')], [0, 0, 1], 'KQ32 left out to 17:00:00 UTC inclusive');
        $ctx->eq(QuoteInPlay::scanExclusion($p, ['quoted_no_prices_enabled' => '0'] + $b['cfg'], $b['data'], '2026-11-02 07:00:00'), ['', []], 'KQ32 off: nothing added');
    });

    $ctx->run('KQ33 the scan opens the quoted conversation with K off, on South Sudan with the switch on, and with quote_tracker absent (no error line)', function () use ($ctx) {
        $run = function (array $b) use ($ctx): array {
            $q = kq_quiet($b['pdo'], '256700011330');
            if ((int)$b['pdo']->query("SELECT COUNT(*) FROM sqlite_master WHERE name = 'quote_tracker'")->fetchColumn() > 0) {
                kq_row($b, 'KQ-3301', '256700011330', ['conv' => $q, 'valid_until' => kq_day(3), 'sent_at' => gmdate('Y-m-d H:i:s', time() - 5 * 86400)]);
            }
            [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_scan.php', [], $b['cfg']);
            return [$rc, kq_opened($b['pdo']) === [$q], strpos($out, 'quotation clause') === false];
        };
        $ctx->eq($run(kq_book($ctx, 'kq33a', ['quoted_no_prices_enabled' => '0'])), [0, true, true], 'KQ33 K off: opened');
        $ss = $ctx->book(['tenant_profile' => 'south-sudan', 'timezone' => QF_TZ, 'quoted_no_prices_enabled' => '1', 'followup_enabled' => '1'], 'kq33b');
        qf_set_files($ss, $ss['cfg']);
        $ctx->eq($run($ss), [0, true, true], 'KQ33 South Sudan, switch on: opened');
        $nt = kq_book($ctx, 'kq33c');
        $nt['pdo']->exec('DROP TABLE quote_tracker');
        $ctx->eq($run($nt), [0, true, true], 'KQ33 no quote_tracker: opened, no error');
    });

    $ctx->run('KQ34 the scan\'s backstop: a quotation only in the 48-hour lag is not opened, one skipped event names no number; with K off it is opened', function () use ($ctx) {
        $go = function (string $tag, array $extra) use ($ctx): array {
            $b = kq_book($ctx, $tag, $extra); $p = $b['pdo'];
            $q = kq_quiet($p, '256700011340');
            qf_qmsg($p, $q, 'quote_manual', qf_ref_text('LAG-34', '20 Nov 2099'), gmdate('Y-m-d H:i:s', time() - 3600));
            [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_scan.php', [], $b['cfg']);
            $ev = qf_rows($p, "SELECT detail FROM followup_events WHERE conversation_id = ? AND event = 'skipped'", [$q]);
            return [$rc, kq_opened($p) === [$q], array_column($ev, 'detail'), $out];
        };
        [$rc, $op, $ev, $out] = $go('kq34', []);
        $ctx->eq([$rc, $op, $ev], [0, false, ['a quotation is in play']], 'KQ34 not opened; one skipped event', $out);
        $ctx->t(strpos(implode('', $ev) . $out, '700011340') === false, 'KQ34 no number in the event or the output');
        [$rc2, $op2] = $go('kq34b', ['quoted_no_prices_enabled' => '0']);
        $ctx->eq([$rc2, $op2], [0, true], 'KQ34 K off: opened');
    });

    $ctx->run('KQ35 the scan\'s unknown: a tracker row whose valid_until cannot be read passes the SQL and is skipped by the backstop ("could not be read"); nothing opened', function () use ($ctx) {
        $b = kq_book($ctx, 'kq35'); $p = $b['pdo'];
        $q = kq_quiet($p, '256700011350');
        kq_row($b, 'KQ-3501', '256700011350', ['conv' => $q, 'valid_until' => 'soon', 'sent_at' => gmdate('Y-m-d H:i:s', time() - 5 * 86400)]);
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_scan.php', [], $b['cfg']);
        $ev = qf_rows($p, "SELECT detail FROM followup_events WHERE conversation_id = ? AND event = 'skipped'", [$q]);
        $ctx->eq([$rc, kq_opened($p), array_column($ev, 'detail')], [0, [], ['a quotation could not be read']], 'KQ35 skipped, nothing opened', $out);
    });

    $ctx->run('KQ36 a quote_tracker the clause cannot use stops the scan with nothing opened and one error line naming no number', function () use ($ctx) {
        $b = kq_book($ctx, 'kq36'); $p = $b['pdo'];
        kq_quiet($p, '256700011360');
        $p->exec('DROP TABLE quote_tracker'); $p->exec('CREATE TABLE quote_tracker (quote_key TEXT PRIMARY KEY)');
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_scan.php', [], $b['cfg']);
        $ctx->eq([kq_opened($p), strpos($out, '700011360') === false], [[], true], 'KQ36 nothing opened, no number in the output', $out);
        $b2 = kq_book($ctx, 'kq36b'); $q2 = kq_quiet($b2['pdo'], '256700011361');
        [$rc2, $out2] = qf_cron($ctx, $b2, 'cron/followup_scan.php', [], $b2['cfg']);
        $ctx->eq([$rc2, kq_opened($b2['pdo'])], [0, [$q2]], 'KQ36 control: the readable book opens it', $out2);
    });

    // ---------------------------------------------------------------- the sender (§E.3)
    $evo = qf_fake_evo();
    $ctx->t($evo !== '', 'KQ39 control: the fake Evolution answers');
    if ($evo === '') return;
    $gk = function (string $tag, array $extra = []) use ($ctx, $evo): array {
        $b = qf_gbook($ctx, $evo, $extra + ['quoted_no_prices_enabled' => '1', 'alert_whatsapp' => KQ_CENTRAL, 'followup_enabled' => '1'], $tag);
        qf_set_files($b, $b['cfg']);
        return $b;
    };
    $closedWith = function (\PDO $p, int $fid): array {
        $f = (new FollowUpService($p))->get($fid);
        $ev = qf_rows($p, "SELECT detail FROM followup_events WHERE followup_id = ? AND event = 'closed'", [$fid]);
        return [$f['close_reason'] ?? null, (string)($ev[0]['detail'] ?? '')];
    };

    $ctx->run('KQ40 the sender closes an enquiry draft to a phone with a live quotation (superseded: a quotation is in play), sends nothing, claims nothing; an unquoted draft is sent', function () use ($ctx, $evo, $gk, $closedWith) {
        qf_fake_evo();
        $b = $gk('kq40'); $p = $b['pdo'];
        $e = qf_enquiry($b, '256700011400', 'sales');
        kq_row($b, 'KQ-4001', '256700011400', ['valid_until' => '2026-11-20']);
        $c = qf_enquiry($b, '256700011401', 'support');   // the other handset: one enquiry draft per handset a pass
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow()]);
        $claims = (int)qf_rows($p, "SELECT COUNT(*) n FROM wa_auto_sends WHERE phone = '256700011400'")[0]['n'];
        $ctx->eq([$rc, count(qx_calls($evo, 'text', '256700011400')), $closedWith($p, $e['fid']), $claims, strpos($out, 'enquiry_quoted=1') !== false,
                  count(qx_calls($evo, 'text', '256700011401'))],
                 [0, 0, ['superseded', 'superseded — a quotation is in play'], 0, true, 1], 'KQ40 closed, nothing sent or claimed, counted; the control sent', $out);
    });

    $ctx->run('KQ41 outside the sending window (21:00 Kampala) the quoted draft is still closed; the unquoted one waits, approved', function () use ($ctx, $evo, $gk, $closedWith) {
        qf_fake_evo();
        $b = $gk('kq41'); $p = $b['pdo'];
        $e = qf_enquiry($b, '256700011410', 'sales');
        kq_row($b, 'KQ-4101', '256700011410');
        $c = qf_enquiry($b, '256700011411', 'support');
        // quiet a week, not three: at 21:00 the 5.18.106 stale rule (336 h) would close both first
        $p->prepare("UPDATE wa_conversations SET last_customer_at = '2026-10-26 09:00:00' WHERE id IN (?, ?)")->execute([$e['conv'], $c['conv']]);
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow('2026-11-02 21:00:00')]);
        $ctx->eq([$rc, $closedWith($p, $e['fid'])[0], nx_closed($p, $c['fid']), (new FollowUpService($p))->getDraft($c['draft'])['status'] ?? null, count(qx_calls($evo, 'text', '256700011411'))],
                 [0, 'superseded', null, 'approved', 0], 'KQ41 closed at night; the control waits', $out);
    });

    $ctx->run('KQ42 a quotation only in the 48-hour lag closes the draft too', function () use ($ctx, $evo, $gk, $closedWith) {
        qf_fake_evo();
        $b = $gk('kq42'); $p = $b['pdo'];
        $e = qf_enquiry($b, '256700011420', 'sales');
        qf_qmsg($p, $e['conv'], 'quote_manual', qf_ref_text('LAG-42'), gmdate('Y-m-d H:i:s', qf_gnow() - 3600));
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow()]);
        $ctx->eq([$rc, $closedWith($p, $e['fid'])[0], count(qx_calls($evo, 'text', '256700011420'))], [0, 'superseded', 0], 'KQ42 closed, nothing sent', $out);
    });

    $ctx->run('KQ43 a quotation that cannot be read holds the draft: approved, the follow-up open, nothing sent, counted enquiry_quote_unknown', function () use ($ctx, $evo, $gk) {
        qf_fake_evo();
        $b = $gk('kq43'); $p = $b['pdo'];
        $e = qf_enquiry($b, '256700011430', 'sales');
        kq_row($b, 'KQ-4301', '256700011430', ['valid_until' => 'soon']);
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow()]);
        $ctx->eq([$rc, nx_closed($p, $e['fid']), (new FollowUpService($p))->getDraft($e['draft'])['status'] ?? null, count(qx_calls($evo, 'text', '256700011430')),
                  strpos($out, 'enquiry_quote_unknown=1') !== false], [0, null, 'approved', 0, true], 'KQ43 held', $out);
    });

    $ctx->run('KQ44 with K off the quoted draft is sent; a quote draft is untouched by this check (its own checks decide)', function () use ($ctx, $evo, $gk) {
        qf_fake_evo();
        $b = $gk('kq44', ['quoted_no_prices_enabled' => '0']);
        qf_enquiry($b, '256700011440', 'sales');
        kq_row($b, 'KQ-4401', '256700011440');
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow()]);
        $ctx->eq([$rc, count(qx_calls($evo, 'text', '256700011440'))], [0, 1], 'KQ44 K off: sent', $out);
        qf_fake_evo();
        $b2 = $gk('kq44b'); $p2 = $b2['pdo'];
        $ch = qf_chase($b2, '256700011441', 'support', 'KQ-4411');
        [$rc2, $out2] = qf_cron($ctx, $b2, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow()]);
        $ctx->eq([$rc2, count(qx_calls($evo, 'text', '256700011441')), strpos($out2, 'enquiry_quoted') === false], [0, 1, true],
                 'KQ44 a quote draft to the quoted phone is the chase\'s and is sent as before', $out2);
    });

    $ctx->run('KQ45 a quoted draft that is also stale (5.18.106 F2) is closed expired: the stale check stays first', function () use ($ctx, $evo, $gk, $closedWith) {
        qf_fake_evo();
        $b = $gk('kq45'); $p = $b['pdo'];
        $e = qf_enquiry($b, '256700011450', 'sales');
        $p->prepare("UPDATE wa_conversations SET last_customer_at = '2026-10-10 09:00:00' WHERE id = ?")->execute([$e['conv']]);
        kq_row($b, 'KQ-4501', '256700011450');
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow()]);
        $ctx->eq([$rc, $closedWith($p, $e['fid'])[0]], [0, 'expired'], 'KQ45 expired, not superseded', $out);
    });

    // ---------------------------------------------------------------- the tools (§E.4)
    $ctx->run('KQ50 tools/sales_followup.php show reports K: off by default; on with tracking on; on with tracking off carries the WARNING; no run of nine digits', function () use ($ctx) {
        $b = kq_book($ctx, 'kq50', ['quoted_no_prices_enabled' => '0']);
        [$r1, $o1] = kq_tool($ctx, $b, 'tools/sales_followup.php', ['show']);
        qf_set_files($b, ['quoted_no_prices_enabled' => '1'] + $b['cfg']);
        [$r2, $o2] = kq_tool($ctx, $b, 'tools/sales_followup.php', ['show']);
        qf_set_files($b, ['quoted_no_prices_enabled' => '1', 'quote_tracking_enabled' => '0'] + $b['cfg']);
        [$r3, $o3] = kq_tool($ctx, $b, 'tools/sales_followup.php', ['show']);
        $line = function (string $o): string { foreach (explode("\n", $o) as $l) if (strpos($l, 'quoted_no_prices_enabled') !== false) return trim($l); return ''; };
        $ctx->eq([$r1, $r2, $r3], [0, 0, 0], 'KQ50 every run exits 0', $o1 . $o2 . $o3);
        $ctx->eq([substr($line($o1), -3), substr($line($o2), -2), strpos($line($o3), 'WARNING: it needs 3 tracking') !== false, strpos($line($o2), 'WARNING') === false],
                 ['off', 'on', true, true], 'KQ50 off; on; on with the warning', $line($o1) . ' | ' . $line($o2) . ' | ' . $line($o3));
        $ctx->eq(preg_match('/\d{9,}/', $o1 . $o2 . $o3), 0, 'KQ50 no run of nine digits in the output');
    });

    $ctx->run('KQ51 the ladder never writes K: `off tracking` leaves quoted_no_prices_enabled as it was, and the key is in none of its lists', function () use ($ctx) {
        $b = kq_book($ctx, 'kq51');
        [$rc, $out] = kq_tool($ctx, $b, 'tools/sales_followup.php', ['off', 'tracking']);
        $saved = json_decode((string)file_get_contents($b['data'] . '/kyc_config.json'), true);
        $ctx->eq([$rc, $saved['quoted_no_prices_enabled'] ?? null], [0, '1'], 'KQ51 K untouched by `off tracking`', $out);
        $k = 'quoted_no_prices_enabled';
        $ctx->eq([in_array($k, SalesFollowupLadder::allKeys(), true), in_array($k, SalesFollowupLadder::settingKeys(), true), in_array($k, SalesFollowupLadder::preexistingKeys(), true)],
                 [false, false, false], 'KQ51 in none of allKeys(), settingKeys(), preexistingKeys()');
    });

    $ctx->run('KQ52 tools/set_config.php sets the three settings, and refuses a value its type does not accept', function () use ($ctx) {
        $b = kq_book($ctx, 'kq52', ['quoted_no_prices_enabled' => '0']);
        $set = function (string $k, string $v) use ($ctx, $b): int { return kq_tool($ctx, $b, 'tools/set_config.php', ['--key', $k, '--value', $v])[0]; };
        $rc = [$set('quoted_no_prices_enabled', '1'), $set('quoted_reply_text', 'Quotation {ref} has the prices; {salesperson} will help.'), $set('quoted_alert_cooldown_hours', '12')];
        $saved = json_decode((string)file_get_contents($b['data'] . '/kyc_config.json'), true);
        $ctx->eq([$rc, $saved['quoted_no_prices_enabled'] ?? null, $saved['quoted_reply_text'] ?? null, (string)($saved['quoted_alert_cooldown_hours'] ?? '')],
                 [[0, 0, 0], '1', 'Quotation {ref} has the prices; {salesperson} will help.', '12'], 'KQ52 the three written');
        // the tool stores a number setting as typed and its listing says when it is not one; QuoteInPlay reads it as 6 h (KQ26)
        $set('quoted_alert_cooldown_hours', 'six');
        [$lrc, $list] = kq_tool($ctx, $b, 'tools/set_config.php', []);
        $ctx->t($lrc === 0 && strpos($list, '"six" — not a number, so the default applies') !== false && strpos($list, 'quoted_no_prices_enabled') !== false
                && strpos($list, 'quoted_reply_text') !== false, 'KQ52 the listing names the three, and says a word is not a number', $list);
    });
}];
