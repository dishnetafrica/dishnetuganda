<?php
declare(strict_types=1);

/**
 * followup_run.php — for each due follow-up, run the gates and ask the AI.
 *
 * Writes a draft. Sends nothing — there is still no send in this file, and
 * nothing here can reach Evolution.
 *
 * What changed in 5.18.24: where followup_auto_send is on AND the assistant
 * said SEND AND the content level is enquiry, the draft is APPROVED here, by
 * 'auto', instead of waiting for a person. followup_send.php then sends it
 * exactly as it sends a human-approved one, which is the point — every
 * re-check it performs between approval and delivery applies to the automatic
 * path too. An operator who has not set followup_auto_send sees no change at
 * all: absent means off, and every draft still waits.
 *
 * Email is deliberately NOT part of this. EmailReplyPolicy keeps its own
 * split, holds thirteen categories back unconditionally, and stays as it is.
 */
if (PHP_SAPI !== 'cli') return;

$pluginRoot = dirname(__DIR__);
require_once $pluginRoot . '/lib/error_handler.php';
require_once $pluginRoot . '/lib/bootstrap_data.php';
require_once $pluginRoot . '/lib/StoreInterface.php';
require_once $pluginRoot . '/lib/JsonStore.php';
require_once $pluginRoot . '/lib/SqliteStore.php';
require_once $pluginRoot . '/lib/PluginConfig.php';
require_once $pluginRoot . '/lib/ConversationService.php';
require_once $pluginRoot . '/lib/ContactOptOut.php';
require_once $pluginRoot . '/lib/FollowUpPolicy.php';
require_once $pluginRoot . '/lib/FollowUpService.php';
require_once $pluginRoot . '/lib/FollowUpEvaluator.php';
require_once $pluginRoot . '/lib/ClaudeWaClient.php';

$dataDir = getDataDir($pluginRoot);
$store   = SqliteStore::create($dataDir);
$config  = PluginConfig::load($pluginRoot, $dataDir);
// 5.18.108 (root docs/77 §QF.7.3): the follow-up's scan reads the model's own words only under the full layout, on Uganda
require_once $pluginRoot . '/lib/FeeProducts.php';
$qfOwnOnly = FeeProducts::fullOn($config, $dataDir);

if (empty($config['followup_enabled'])) return;

$pdo     = $store->getPdo();
$svc     = new FollowUpService($pdo);
$convSvc = new ConversationService($dataDir, $pdo);
$oo      = ContactOptOut::fromStore($store);
$now     = gmdate('Y-m-d H:i:s');

// Which brain, and whose key — decided by ai_provider, exactly as every other
// AI path in this plugin decides it. This file used to read claude_api_key and
// only that, so an OpenAI install returned here on every run for five days
// while the queue filled up behind it. The selection now lives in a function a
// test can call; the error names the provider, so the log says which key is
// missing instead of leaving somebody to guess.
$sel = FollowUpEvaluator::clientFor($config, $pdo);
if ($sel['client'] === null) {
    error_log('[followup_run] ' . $sel['error']);
    return;
}
$evaluator = new FollowUpEvaluator($sel['client'], $config);

// 5.18.50 (docs/44 J8, M1): on Uganda a follow-up opened for a colleague's conversation — before the deploy, or
// before the number was a staff account's — is closed here, never drafted. Elsewhere $colleagues is null.
require_once $pluginRoot . '/lib/ColleagueNumbers.php';
$colleagues = ColleagueNumbers::forInstall($config, $dataDir, $store);

// 5.18.89 (docs/65 §AA item 6): a follow-up open on a salesperson's own number (opened while
// wa_followups_on_owned_numbers was on) is closed here, before any model call. Registry off: nothing is held.
require_once $pluginRoot . '/lib/OwnedNumberHold.php';
$ownedHold = OwnedNumberHold::forInstall($config, $dataDir, $pdo);

// 5.18.90 (docs/65 §AD): with the channel registry on, nothing automated is drafted for a number that may send nothing
// automated, or for one of DishNet's own numbers — decided before any model call, and again before an automatic
// approval. A reason that may clear by itself (a paused number, a verification still to be done) puts the follow-up off
// for an hour; a final one (the assistant off, the number switched off, a DishNet number) closes it, with the reason.
// The policy reads the registry only: this file still has no way to send anything. Registry off: nothing is refused.
require_once $pluginRoot . '/lib/AutomationPolicy.php';
$autoPolicy = AutomationPolicy::forInstall($config, $dataDir, $pdo, $store);

$cap      = (int)($config['followup_daily_cap'] ?? 30);
$perRun   = (int)($config['followup_run_limit'] ?? 5);   // model calls cost money
$drafted  = 0; $closed = 0; $deferred = 0; $skipped = 0; $autoSent = 0;

// 5.18.106 (root docs/75 §C F3, F5; G1, G4, G5): on Uganda the run's places go only to follow-ups worth judging — not one
// whose customer has been quiet longer than followup_max_age_hours (followup_close expires those), and not one holding
// a draft that waits for a person or for the sender, or that may already have reached the customer for this attempt.
// Elsewhere due() is exactly as it was.
require_once $pluginRoot . '/lib/StaffJobsGate.php';
$ugRun = StaffJobsGate::applies($config, $dataDir);

foreach ($svc->due($now, $perRun, $ugRun ? FollowUpService::staleBefore($config, strtotime($now . ' UTC')) : null, $ugRun) as $fu) {
    $conv = $convSvc->getConversation((int)$fu['conversation_id']);
    if ($conv === null) {
        $svc->close((int)$fu['id'], 'cancelled', 'the conversation no longer exists');
        $closed++;
        continue;
    }
    if ($colleagues !== null
        && ($colleagues->isColleague((string)$fu['phone']) || $colleagues->isColleagueConversation($conv))) {
        $svc->close((int)$fu['id'], 'staff', "a colleague's number");
        $closed++;
        continue;
    }
    if ($ownedHold->holds((string)$fu['channel'])) {
        $svc->close((int)$fu['id'], 'cancelled', OwnedNumberHold::REASON);
        $closed++;
        continue;
    }

    // One pending draft at a time: a person has not read the last one yet.
    if ($svc->pendingDraft((int)$fu['id']) !== null) { $skipped++; continue; }

    $why = $autoPolicy->refusal((string)$fu['channel'], (string)$fu['phone']);
    if ($why !== '') {
        if (AutomationPolicy::transient($why)) {
            $svc->defer((int)$fu['id'], gmdate('Y-m-d H:i:s', strtotime($now . ' UTC') + 3600),
                        'nothing automated on channel ' . (string)$fu['channel'] . ' now (' . $why . ')', 'policy');
            $deferred++;
        } else {
            $svc->close((int)$fu['id'], $why, 'nothing automated may go to this chat on channel ' . (string)$fu['channel'], 'policy');
            $closed++;
        }
        continue;
    }

    $thread = $convSvc->getMessages((int)$fu['conversation_id'], 60);
    // 5.18.108 (root docs/77 §QF.7.3): on Uganda with the full layout, only the model's own words of the assistant's rows
    // 5.18.109 (root docs/80 §FW.3.5): and on Uganda, in both modes, our own fixed sentences leave every outbound row
    $text   = FollowUpPolicy::threadText($thread, $qfOwnOnly, $config, $ugRun);

    $verdictGate = FollowUpPolicy::gate([
        'enabled'     => true,
        'now'         => $now,
        'conv'        => $conv,
        'followup'    => $fu,
        'opt_out'     => $oo->blocks((string)$fu['phone'], (string)$fu['channel'],
                                     ContactOptOut::CLASS_PROACTIVE),
        'sent_today'  => $svc->sentTodayOn((string)$fu['channel'], $now),
        'daily_cap'   => $cap,
        'thread_text' => $text,
    ]);

    $svc->log((int)$fu['id'], (int)$fu['conversation_id'], 'evaluated',
        $verdictGate['action'] . ($verdictGate['gate'] ? ' at ' . $verdictGate['gate'] : '')
        . ' — ' . $verdictGate['reason']);

    if ($verdictGate['action'] === 'close') {
        $reason = [
            'opt_out'      => 'opted_out',
            'human_active' => 'human_closed',
            'exhausted'    => 'exhausted',
            'escalation'   => 'escalated',
        ][$verdictGate['gate']] ?? 'vetoed';
        $svc->close((int)$fu['id'], $reason, $verdictGate['reason']);
        $closed++;
        continue;
    }
    if ($verdictGate['action'] === 'defer') {
        $svc->defer((int)$fu['id'], $verdictGate['defer_until'] ?: $now, $verdictGate['reason']);
        $deferred++;
        continue;
    }
    if ($verdictGate['action'] !== 'proceed') { $skipped++; continue; }

    // Only now does anything cost money.
    $level   = FollowUpPolicy::contentLevel($conv);
    $account = [];
    if ($level === FollowUpPolicy::CONTENT_ACCOUNT) {
        // Assembled only for a confirmed identity. A prompt that never carries
        // account facts cannot leak them.
        $account = [
            'name' => (string)($conv['crm_client_name'] ?? ''),
            'uCRM client id' => (int)($conv['crm_client_id'] ?? 0),
        ];
    }

    $verdict = $evaluator->evaluate($fu, $thread, $level, $account);

    $svc->setContext((int)$fu['id'], [
        'sales_stage' => $verdict['sales_stage'],
        'product'     => $verdict['product'],
        'objection'   => $verdict['objection'],
    ]);

    if ($verdict['verdict'] === 'DO_NOT_SEND') {
        $svc->draft((int)$fu['id'], $verdict, 'gates passed; the assistant declined');
        $svc->close((int)$fu['id'], 'not_interested', $verdict['reason'], 'ai');
        $closed++;
        continue;
    }
    if ($verdict['verdict'] === 'WAIT') {
        $until = gmdate('Y-m-d H:i:s',
            strtotime($now . ' UTC') + ($verdict['next_due_hours'] * 3600));
        $svc->defer((int)$fu['id'], $until, 'the assistant asked to wait: ' . $verdict['reason'], 'ai');
        $deferred++;
        continue;
    }
    if ($verdict['verdict'] === 'ESCALATE_TO_HUMAN') {
        $svc->draft((int)$fu['id'], $verdict, 'the assistant asked for a person');
        $svc->close((int)$fu['id'], 'escalated', $verdict['reason'], 'ai');
        $closed++;
        continue;
    }

    // SEND — a proposal. A person decides, unless the operator has said that
    // an enquiry follow-up on this channel may decide for itself.
    $r = $svc->draft((int)$fu['id'], $verdict,
        'quiet since ' . (string)$fu['last_customer_at'] . '; attempt '
        . ((int)$fu['attempts'] + 1) . '; identity ' . $level);
    if (!$r['ok']) continue;
    $drafted++;

    // Auto-send approves the draft; it does not send it. followup_send.php
    // still does that, and still re-checks everything that can change between
    // now and then — opted out since, colleague took over, customer replied,
    // outside the window. Routing through approve() rather than around it is
    // what keeps those checks on the automatic path too, and leaves
    // decided_by = 'auto' in the trail so the two are told apart afterwards.
    $auto = FollowUpPolicy::mayAutoSend($verdict, $level, $config, $conv);
    // 5.18.90 (docs/65 §AD): the model took a while; the channel is asked again before approving on nobody's say-so.
    if ($auto['auto'] && $autoPolicy->refusal((string)$fu['channel'], (string)$fu['phone']) !== '') {
        $auto = ['auto' => false, 'reason' => 'the channel may not send automated messages now'];
    }
    if ($auto['auto']) {
        $ok = $svc->approve((int)$r['id'], 'auto', '', $auto['reason']);
        if (empty($ok['ok'])) {
            error_log('[followup_run] auto-approve refused: ' . (string)($ok['error'] ?? ''));
        } else {
            $autoSent++;
        }
    }
}

if ($drafted || $closed || $deferred || $skipped) {
    echo date('Y-m-d H:i:s')
       . " [followup_run] drafted={$drafted} auto_approved={$autoSent}"
       . " closed={$closed} deferred={$deferred} skipped={$skipped}\n";
}
