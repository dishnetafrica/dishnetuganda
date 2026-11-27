<?php
declare(strict_types=1);
/**
 * Section WD of tests/test_quote_followup.php — 5.18.107's W.1 drain check, `tools/sales_followup.php --check burst-drain`
 * (root docs/76 §W.1 "The drain check", §K "Before a rollback"; §L W.1 "The drain check"). TEST ONLY.
 *
 * The states are planted through the real writers — the real webhook (section WB's sandbox helpers, on a sandbox of its
 * own), the real worker, EventBus's consume() and the release cron/event_processor.php runs — and the check is the real
 * tool, run as the owner runs it. It is read-only (the tool's total_changes() assertion), judged whatever the switch reads,
 * and prints counts and conversation and event ids, never a phone or a text. Every number is fictitious.
 */

/** The tool's reading: counts, the listed lines, INDETERMINATE, and the raw output. */
function wd_read(QfCtx $ctx, SjSandbox $s): array
{
    [$rc, $out] = kq_tool($ctx, ['data' => $s->data], 'tools/sales_followup.php', ['--check', 'burst-drain']);
    $n = function (string $re) use ($out): ?int { return preg_match($re, $out, $m) ? (int)$m[1] : null; };
    return ['rc' => $rc, 'a' => $n('/^burst-drain: \(a\) (\d+) mark/m'), 'apart' => $n('/^burst-drain: \(a\) counted apart: (\d+)/m'),
            'b' => $n('/^burst-drain: \(b\) (\d+) marked/m'), 'control' => $n('/^burst-drain: control: (\d+)/m'),
            'indeterminate' => strpos($out, 'INDETERMINATE') !== false, 'out' => $out];
}

/** The tool's `set`, as the owner runs it. */
function wd_set(QfCtx $ctx, SjSandbox $s, string $key, string $value): array
{
    return kq_tool($ctx, ['data' => $s->data], 'tools/sales_followup.php', ['set', $key, $value]);
}

$QF_SECTIONS['WD'] = ['title' => 'W.1: the drain check, --check burst-drain — (a), (b), the control, judged whatever the switch reads (5.18.107, root docs/76 §W.1, §K)', 'run' => function (QfCtx $ctx) {
    $s = wb_sb($ctx, 'wd');
    $cfg = wb_cfg($s);
    $pdo = $s->store()->getPdo();

    $ctx->run('WD00 typed events and no marks: 0 and 0 with a non-zero control (the control counts typed events, marked or not); always exit 0, read-only', function () use ($ctx, $s, $cfg) {
        $p = wb_phone();
        $a = wb_in($s, $p, 'Hello (test)');
        $b = wb_in($s, $p, 'Price list please (test)');
        wb_set($s, $b, ['created_at' => gmdate('Y-m-d H:i:s', UtcClock::parse((string)wb_ev($s, $a)['created_at']) + 2)]);
        wb_work($ctx, $s, ['ai_burst_merge_enabled' => '0'] + $cfg);
        $r = wd_read($ctx, $s);
        $ctx->eq([$r['rc'], $r['a'], $r['apart'], $r['b'], $r['control'], $r['indeterminate'], strpos($r['out'], 'ro_changed') === false], [0, 0, 0, 0, 2, false, true],
                 'WD00 0 and 0, the control 2', $r['out']);
    });

    $ctx->run('WD01 both states planted through the real writers read 1 and 1 with a non-zero control; again with the switch turned off; 0 and 0 after one worker run and the named event answered', function () use ($ctx, $s, $cfg, $pdo) {
        // (a): a step-aside whose newer event is still pending
        $p1 = wb_phone();
        $a = wb_in($s, $p1, 'What does it cost? (test)');
        $b = wb_in($s, $p1, 'For a shop (test)');
        wb_set($s, $b, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        wb_work($ctx, $s, $cfg);
        // (b): a claimed row put back to pending by event_processor's release while the event it names is done
        $p2 = wb_phone();
        $c = wb_in($s, $p2, 'Hello (test)');
        $d = wb_in($s, $p2, 'Are you open today? (test)');
        (new EventBus($pdo))->consume(20, 'event_processor-test');
        $release = $pdo->prepare("UPDATE events SET status='pending', locked_by=NULL, locked_at=NULL WHERE id=?");   // event_processor.php's release, verbatim
        $release->execute([$d]);
        wb_set($s, $b, ['status' => 'pending', 'locked_by' => null, 'locked_at' => null]);   // B too was claimed by the consume above; back as it was
        wb_work($ctx, $s, $cfg);
        $release->execute([$c]);
        $ctx->eq([BurstMerge::marks(wb_ev($s, $a)['error']), wb_ev($s, $b)['status'], BurstMerge::marks(wb_ev($s, $c)['error']), wb_ev($s, $c)['status'], wb_ev($s, $d)['status']],
                 [[$b], 'pending', [$d], 'pending', 'done'], 'WD01 control: the two states, planted');
        $c1 = wb_conv($s, $p1); $c2 = wb_conv($s, $p2);
        // review finding 5: the switch stored on through the tool first, so the read below with it turned off is a real
        // on → off change (the sandbox stores no value)
        [$rc1, $o1] = wd_set($ctx, $s, 'ai_burst_merge_enabled', '1');
        $r = wd_read($ctx, $s);
        $ctx->eq([$rc1, $r['rc'], $r['a'], $r['apart'], $r['b'], $r['control'] > 0, $r['indeterminate']], [0, 0, 1, 0, 1, true, false], 'WD01 (a) 1, (b) 1, the control non-zero (the switch stored on)', $o1 . $r['out']);
        $ctx->t(strpos($r['out'], "conv {$c1}: #{$a} waits for #{$b}") !== false && strpos($r['out'], "conv {$c2}: #{$c}") !== false, 'WD01 the ids behind them', $r['out']);
        $ctx->t(strpos($r['out'], substr($p1, -9)) === false && strpos($r['out'], substr($p2, -9)) === false && strpos($r['out'], 'test)') === false, 'WD01 no phone, no text');
        // the switch turned off: still judged, still 1 and 1
        [$rcs, $os] = wd_set($ctx, $s, 'ai_burst_merge_enabled', '0');
        $r2 = wd_read($ctx, $s);
        $ctx->eq([$rcs, $r2['a'], $r2['b'], strpos($r2['out'], 'not judged') === false, strpos($r2['out'], "#{$a} waits for #{$b}") !== false], [0, 1, 1, true, true],
                 'WD01 with the switch off: the same reading, the ids listed', $os . $r2['out']);
        // one worker run, the named event answered: 0 and 0
        wb_due($s, $b);
        wb_work($ctx, $s, ['ai_burst_merge_enabled' => '0'] + $cfg);
        $r3 = wd_read($ctx, $s);
        $ctx->eq([$r3['a'], $r3['b'], $r3['control'] > 0, wb_ev($s, $c)['status']], [0, 0, true, 'done'], 'WD01 after one run: 0 and 0', $r3['out']);
    });

    $ctx->run('WD02 two texts parked by one pause, the newer due after the older: after the pause ends the older steps aside, and the named event counts in (a), not apart, until it has gathered the older text; a colleague message after the newer arrived counts it apart (the control)', function () use ($ctx, $s, $cfg, $pdo) {
        foreach (['in' => false, 'apart' => true] as $how => $colleagueAfter) {
            wb_quiet($s);
            $p = wb_phone();
            $conv0 = 0;
            $a = wb_in($s, $p, 'When can you install? (test)');
            $conv = wb_conv($s, $p);
            qf_msg($pdo, $conv, ['direction' => 'out', 'role' => 'agent', 'body' => 'Hi, one moment (test)', 'agent_name' => 'Grace',
                                 'sent_at' => gmdate('Y-m-d H:i:s', time() - 300), 'created_at' => gmdate('Y-m-d H:i:s', time() - 300)]);
            wb_age($s, $a, 200);
            (new ConversationService($s->data, $pdo))->markHumanHandling($conv);
            $b = wb_in($s, $p, 'This week? (test)');
            wb_age($s, $b, 100);
            wb_work($ctx, $s, $cfg);
            $ea = wb_ev($s, $a); $eb = wb_ev($s, $b);
            $ctx->eq([$ea['status'], $eb['status'], strpos((string)$ea['error'], 'parked') === 0, strpos((string)$eb['error'], 'parked') === 0], ['pending', 'pending', true, true],
                     "WD02 {$how}: both parked by the pause");
            // the pause ends; the older is due, the newer after it
            $pdo->prepare('UPDATE wa_conversations SET last_human_reply_at = ? WHERE id = ?')->execute([gmdate('Y-m-d H:i:s', time() - 600), $conv]);
            wb_due($s, $a);
            wb_set($s, $b, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
            wb_work($ctx, $s, $cfg);
            $ctx->eq(BurstMerge::marks(wb_ev($s, $a)['error']), [$b], "WD02 {$how}: the older stepped aside for the newer");
            if ($colleagueAfter) {
                qf_msg($pdo, $conv, ['direction' => 'out', 'role' => 'agent', 'body' => 'Yes (test)', 'agent_name' => 'Grace',
                                     'sent_at' => gmdate('Y-m-d H:i:s', time() - 10), 'created_at' => gmdate('Y-m-d H:i:s', time() - 10)]);
            }
            $r = wd_read($ctx, $s);
            $ctx->eq([$r['a'], $r['apart']], $colleagueAfter ? [0, 1] : [1, 0], "WD02 {$how}: the named event " . ($colleagueAfter ? 'counted apart' : 'counted in (a)'), $r['out']);
            if (!$colleagueAfter) {
                wb_due($s, $b);
                [, , $br] = wb_work($ctx, $s, $cfg);
                $r2 = wd_read($ctx, $s);
                $ctx->eq([$br->finals, $r2['a']], [["When can you install? (test)\nThis week? (test)"], 0], 'WD02 in: it gathered the older text; (a) reads 0');
            }
        }
    });

    $ctx->run('WD03 the long-cooldown variant: the pause ends after the newer text is older than wa_parked_max_minutes — the older steps aside, (a) counts the named event in until it gathers the older text, and the reply holds both', function () use ($ctx, $s, $cfg, $pdo) {
        wb_quiet($s);
        $small = ['wa_human_cooldown_minutes' => 3, 'wa_parked_max_minutes' => 1] + $cfg;
        // stored too, so the tool reads them (PluginConfig::saveOverrides, the writer set_config uses)
        $ctx->t((bool)(PluginConfig::saveOverrides($s->data, ['wa_human_cooldown_minutes' => '3', 'wa_parked_max_minutes' => '1'])[0] ?? false), 'WD03 control: the two settings stored');
        $p = wb_phone();
        $a = wb_in($s, $p, 'Is the price fixed? (test)');
        $conv = wb_conv($s, $p);
        $b = wb_in($s, $p, 'Or negotiable? (test)');
        qf_msg($pdo, $conv, ['direction' => 'out', 'role' => 'agent', 'body' => 'Checking (test)', 'agent_name' => 'Grace',
                             'sent_at' => gmdate('Y-m-d H:i:s', time() - 400), 'created_at' => gmdate('Y-m-d H:i:s', time() - 400)]);
        $pdo->prepare("UPDATE wa_conversations SET state = 'human_active', last_human_reply_at = ? WHERE id = ?")->execute([gmdate('Y-m-d H:i:s', time() - 400), $conv]);
        wb_age($s, $a, 300);
        wb_age($s, $b, 240);
        // each parked before it passed the limit, as the pause held then (EventBus::defer, the writer WorkerDefer reaches)
        $bus = new EventBus($pdo);
        $bus->defer($a, 30, 'parked: a colleague is active on this conversation');
        $bus->defer($b, 600, 'parked: a colleague is active on this conversation');
        wb_due($s, $a);
        wb_work($ctx, $s, $small);
        $ctx->eq(BurstMerge::marks(wb_ev($s, $a)['error']), [$b], 'WD03 the pause over: the older stepped aside although both are older than wa_parked_max_minutes');
        $r = wd_read($ctx, $s);
        $ctx->eq([$r['a'], $r['apart']], [1, 0], 'WD03 (a) counts the named event in, never apart for its age', $r['out']);
        wb_due($s, $b);
        [, , $br] = wb_work($ctx, $s, $small);
        $r2 = wd_read($ctx, $s);
        $ctx->eq([$br->finals, $r2['a']], [["Is the price fixed? (test)\nOr negotiable? (test)"], 0], 'WD03 the reply holds both; (a) reads 0');
        PluginConfig::saveOverrides($s->data, ['wa_human_cooldown_minutes' => '', 'wa_parked_max_minutes' => '']);
    });

    $ctx->run('WD04 a worker built with the switch on, the switch turned off before its next batch: the step-2 mark it writes after the switch-off is seen by a reading taken after its run', function () use ($ctx, $s, $cfg, $pdo) {
        wb_quiet($s);
        wd_set($ctx, $s, 'ai_burst_merge_enabled', '1');
        $p = wb_phone();
        $a = wb_in($s, $p, 'Do you deliver? (test)');
        $b = wb_in($s, $p, 'To Jinja (test)');
        wb_set($s, $b, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        putenv('DN_DATA_DIR=' . $s->data);
        $w = new WbWorker($s->store(), $cfg, 30, 10);   // its settings read now, with the switch on
        $rp = new \ReflectionProperty(AiReplyWorker::class, 'brain');
        $rp->setAccessible(true);
        $rp->setValue($w, wb_brain($cfg));
        [$rcs] = wd_set($ctx, $s, 'ai_burst_merge_enabled', '0');
        ob_start(); try { $w->run(); } finally { ob_end_clean(); }
        $r = wd_read($ctx, $s);
        $ctx->eq([$rcs, BurstMerge::marks(wb_ev($s, $a)['error']), $r['a'], strpos($r['out'], "#{$a} waits for #{$b}") !== false], [0, [$b], 1, true],
                 'WD04 the mark written after the switch-off is read', $r['out']);
        wb_due($s, $b);
        wb_work($ctx, $s, ['ai_burst_merge_enabled' => '0'] + $cfg);
    });

    $ctx->run('WD06 exact marks: a mark naming m = 10n+k (answered) beside a waiting event n of another conversation — (a) reads 0, the digits are never matched as a prefix', function () use ($ctx, $s, $cfg, $pdo) {
        wb_quiet($s);
        $n = wb_in($s, wb_phone(), 'Waiting (test)');
        wb_set($s, $n, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 1800)]);
        $pdo->prepare("UPDATE sqlite_sequence SET seq = ? WHERE name = 'events'")->execute([10 * $n]);
        $p = wb_phone();
        $e = wb_in($s, $p, 'First (test)');
        $m = wb_in($s, $p, 'Second (test)');
        wb_set($s, $m, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        wb_work($ctx, $s, $cfg);
        wb_due($s, $m);
        wb_work($ctx, $s, $cfg);
        $ctx->eq([$m, strpos((string)$m, (string)$n) === 0, BurstMerge::marks(wb_ev($s, $e)['error']), wb_ev($s, $m)['status'], wb_ev($s, $n)['status']],
                 [10 * $n + 2, true, [$m], 'done', 'pending'], 'WD06 control: E marked for m (answered), m\'s digits begin with n\'s, n waiting');
        $r = wd_read($ctx, $s);
        $ctx->eq([$r['a'], $r['b']], [0, 0], 'WD06 (a) 0 and (b) 0', $r['out']);
        wb_quiet($s);
    });

    $ctx->run('WD05 no typed event in the day: INDETERMINATE; still exit 0', function () use ($ctx, $s, $cfg, $pdo) {
        wb_quiet($s);
        $pdo->exec("UPDATE events SET created_at = datetime(created_at, '-2 days') WHERE event_type = 'ai.reply'");
        $r2 = wd_read($ctx, $s);
        $ctx->eq([$r2['rc'], $r2['control'], $r2['indeterminate']], [0, 0, true], 'WD05 no typed event in the day: INDETERMINATE', $r2['out']);
    });
}];
