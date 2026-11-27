<?php
declare(strict_types=1);

/**
 * followup_scan.php — find conversations that have gone quiet. SQL only.
 *
 * No model call, no network, no send. That is what lets it run every cycle
 * inside master.php's budget: the expensive question is only ever asked of a
 * row this job has already decided is worth asking about.
 *
 * It opens a followups row with a due_at. It never sends anything, and it
 * cannot: nothing in this file can reach Evolution.
 */
if (PHP_SAPI !== 'cli') return;

$pluginRoot = dirname(__DIR__);
require_once $pluginRoot . '/lib/error_handler.php';
require_once $pluginRoot . '/lib/bootstrap_data.php';
require_once $pluginRoot . '/lib/StoreInterface.php';
require_once $pluginRoot . '/lib/JsonStore.php';
require_once $pluginRoot . '/lib/SqliteStore.php';
require_once $pluginRoot . '/lib/PluginConfig.php';
require_once $pluginRoot . '/lib/ContactOptOut.php';
require_once $pluginRoot . '/lib/FollowUpPolicy.php';
require_once $pluginRoot . '/lib/FollowUpService.php';

$dataDir = getDataDir($pluginRoot);
$store   = SqliteStore::create($dataDir);
$config  = PluginConfig::load($pluginRoot, $dataDir);

if (empty($config['followup_enabled'])) return;   // quiet: the default

$pdo = $store->getPdo();
$svc = new FollowUpService($pdo);
$oo  = ContactOptOut::fromStore($store);
$now = gmdate('Y-m-d H:i:s');

// 5.18.50 (docs/44 J8, M1): on Uganda a colleague's conversation — filed 'staff', or from an active staff account's
// whole number — is never opened. Every other install: $colleagues is null and nothing here changes.
require_once $pluginRoot . '/lib/ColleagueNumbers.php';
$colleagues = ColleagueNumbers::forInstall($config, $dataDir, $store);

// 5.18.89 (docs/65 §AA item 6): with the channel registry on, a conversation on a salesperson's own number is never
// opened — they follow up personally. It is left out of the query below, so it takes none of this scan's places.
// wa_followups_on_owned_numbers lifts the hold. Registry off: nothing is held and the query is unchanged.
require_once $pluginRoot . '/lib/OwnedNumberHold.php';
$ownedHold = OwnedNumberHold::forInstall($config, $dataDir, $pdo);
[$holdSql, $holdArgs] = $ownedHold->sqlExclusion('c.channel');

// 5.18.90 (docs/65 §AD): with the channel registry on, a conversation on a number that may send nothing automated — its
// assistant off, the number paused or switched off, a salesperson's number not verified or the department numbers not
// all recorded — is never opened, and takes none of this scan's places; nor is a conversation filed 'staff'. Per row, a
// conversation with one of DishNet's own numbers is never opened either. Registry off: nothing is added.
require_once $pluginRoot . '/lib/AutomationPolicy.php';
$autoPolicy = AutomationPolicy::forInstall($config, $dataDir, $pdo, $store);
[$autoSql, $autoArgs] = $autoPolicy->sqlExclusion('c.channel');
if ($autoPolicy->active()) $autoSql .= " AND COALESCE(c.category, '') <> 'staff'";
$holdSql .= $autoSql;
$holdArgs = array_merge($holdArgs, $autoArgs);

$maxAge  = (float)($config['followup_max_age_hours'] ?? 336);   // two weeks

// 5.18.104 (root docs/73 §H.2.10.7, R-06): a phone whose quotation is being chased, or whose chase closed after the
// customer's last message, gets no enquiry follow-up beside it, on any conversation. Added only where the column is
// there (hasKind(), S2-19), so a book whose 089 ALTER failed runs 5.18.103's SQL.
$quoteSql = $svc->hasKind()
    ? " AND NOT EXISTS (SELECT 1 FROM followups q WHERE q.kind='quote' AND q.phone=c.phone AND (q.closed_at IS NULL OR q.closed_at > c.last_customer_at))"
    : '';
$holdSql .= $quoteSql;   // it takes no argument, so $holdArgs is unchanged

// 5.18.106 (root docs/75 §C F4; G1, G7): on Uganda, one follow-up per quiet spell — a conversation that already had one
// for its customer's last message (the row's copy of it is not earlier), open or closed, is not opened again; a new
// message starts a new spell. One second chance when the spell's only follow-up closed send_failed (claim mode counts an
// outage as a try). It takes no argument either. Elsewhere nothing is added.
require_once $pluginRoot . '/lib/StaffJobsGate.php';
if (StaffJobsGate::applies($config, $dataDir)) {
    $scPk  = $svc->hasKind() ? " AND COALESCE(p.kind,'enquiry')='enquiry'" : '';
    $scPk2 = $svc->hasKind() ? " AND COALESCE(p2.kind,'enquiry')='enquiry'" : '';
    $holdSql .= " AND NOT EXISTS (SELECT 1 FROM followups p WHERE p.conversation_id = c.id AND p.last_customer_at >= c.last_customer_at"
              . " AND COALESCE(p.close_reason, '') <> 'send_failed'" . $scPk . ")"
              . " AND (SELECT COUNT(*) FROM followups p2 WHERE p2.conversation_id = c.id AND p2.last_customer_at >= c.last_customer_at" . $scPk2 . ") < 2";
    // 5.18.107 (root docs/76 §X.3, §X.5): a number on the assistant-off list is never followed up. In the SQL, so a
    // listed conversation takes none of the LIMIT's places; a list that cannot be read fails the whole statement, and
    // the catch below ends the scan with nothing opened.
    $holdSql .= " AND NOT EXISTS (SELECT 1 FROM wa_no_ai n WHERE n.active = 1 AND n.phone = c.phone)";
    // 5.18.107 (root docs/76 §E.3; F-2): with quoted_no_prices_enabled on, a phone with a live tracked quotation gets no
    // AI-written enquiry follow-up: it is left out in the SQL (QuoteInPlay::scanExclusion, only where quote_tracker
    // exists), so it takes none of the LIMIT's places. Its one argument, this run's moment, goes last in $holdArgs, as the
    // clause goes last in $holdSql. A quotation the tracker has not derived yet is the loop's backstop ($scQip, below). A
    // clause that cannot be built ends the scan with nothing opened, as a list that cannot be read does.
    require_once $pluginRoot . '/lib/QuoteInPlay.php';
    try {
        $scQip = QuoteInPlay::on($config, $dataDir);
        [$scQipSql, $scQipArgs] = QuoteInPlay::scanExclusion($pdo, $config, $dataDir, $now);
    } catch (\Throwable $e) {
        error_log('[followup_scan] the quotation clause could not be built: ' . $e->getMessage());
        return;
    }
    $holdSql .= $scQipSql;
    $holdArgs = array_merge($holdArgs, $scQipArgs);
}
$perScan = (int)($config['followup_scan_limit'] ?? 25);

// Candidates: the customer spoke last, long enough ago, and no follow-up is
// open. LEFT JOIN rather than NOT IN — the partial index makes it cheap and a
// NULL in a NOT IN subquery would quietly return nothing at all.
$sql = "SELECT c.* FROM wa_conversations c
          LEFT JOIN followups f
                 ON f.conversation_id = c.id AND f.closed_at IS NULL
         WHERE f.id IS NULL
           AND c.status = 'active'
           AND c.state != 'human_active'
           AND c.last_customer_at IS NOT NULL
           AND c.last_customer_at <= ?
           AND c.last_customer_at >= ?" . $holdSql . "
         ORDER BY c.last_customer_at DESC
         LIMIT ?";

$quietSince = gmdate('Y-m-d H:i:s', strtotime($now . ' UTC') - (int)(FollowUpPolicy::SCHEDULE[1] * 3600));
$notBefore  = gmdate('Y-m-d H:i:s', strtotime($now . ' UTC') - (int)($maxAge * 3600));

// THE BACKLOG GUARD.
//
// On the day this is switched on, every conversation that has ever gone quiet
// qualifies at once. On the live box that was 50 people — including a thread
// that turned out to be two colleagues testing the assistant, and numbers in
// three other countries. Fifty strangers receiving a follow-up in one morning
// is not a soft launch, it is the thing everybody fears about letting an AI
// talk to customers.
//
// followup_not_before is a floor on the customer's last message. Set it to
// the moment you switch on and the system only ever considers enquiries that
// have gone quiet SINCE — the backlog is left alone, and the first follow-ups
// are conversations you can still remember.
$floor = trim((string)($config['followup_not_before'] ?? ''));
if ($floor !== '' && $floor > $notBefore) $notBefore = $floor;

$opened = 0; $skipped = 0;
try {
    $st = $pdo->prepare($sql);
    $st->execute(array_merge([$quietSince, $notBefore], $holdArgs, [$perScan]));
    $rows = $st->fetchAll(\PDO::FETCH_ASSOC) ?: [];
} catch (\Throwable $e) {
    error_log('[followup_scan] ' . $e->getMessage());
    return;
}

foreach ($rows as $conv) {
    $f = FollowUpPolicy::isFollowable($conv, $now, $maxAge, $colleagues !== null);
    if (!$f['ok']) { $skipped++; continue; }
    if ($ownedHold->holds((string)$conv['channel'])) { $skipped++; continue; }   // the query already left these out
    if ($colleagues !== null && $colleagues->isColleague((string)$conv['phone'])) {
        $svc->log(null, (int)$conv['id'], 'skipped', "a colleague's number", 'scan');
        $skipped++;
        continue;
    }
    $own = $autoPolicy->senderClass((string)$conv['channel'], (string)$conv['phone']);   // 5.18.90 (docs/65 §AD)
    if ($own !== '') {
        $svc->log(null, (int)$conv['id'], 'skipped', 'a DishNet number (' . $own . ')', 'scan');
        $skipped++;
        continue;
    }

    // Opted out before we even open a row, so an opted-out customer never
    // acquires follow-up state at all.
    $v = $oo->blocks((string)$conv['phone'], (string)$conv['channel'],
                     ContactOptOut::CLASS_PROACTIVE);
    if ($v['blocked']) {
        $svc->log(null, (int)$conv['id'], 'skipped', $v['reason'], 'scan');
        $skipped++;
        continue;
    }

    // Identity we would be guessing at is not worth opening a row for.
    if (FollowUpPolicy::contentLevel($conv) === FollowUpPolicy::CONTENT_NONE) {
        $svc->log(null, (int)$conv['id'], 'skipped',
            'several customers share this number', 'scan');
        $skipped++;
        continue;
    }

    // 5.18.107 (root docs/76 §E.3, §E.1 item 2): the backstop for a quotation stored in the last 48 hours that the tracker
    // has not derived yet, which the SQL above cannot see. A live quotation, or one that cannot be read, is not opened:
    // no AI-written follow-up to a quoted customer. Only where $scQip was set — Uganda, quoted_no_prices_enabled on.
    if (!empty($scQip)) {
        $qip = QuoteInPlay::forPhone($pdo, $config, $dataDir, (string)$conv['phone'], (int)strtotime($now . ' UTC'));
        if ($qip !== null) {
            $svc->log(null, (int)$conv['id'], 'skipped',
                $qip === QuoteInPlay::UNKNOWN ? 'a quotation could not be read' : 'a quotation is in play', 'scan');
            $skipped++;
            continue;
        }
    }

    $r = $svc->open($conv);
    if ($r['ok'] && $r['created']) $opened++;
}

if ($opened || $skipped) {
    echo date('Y-m-d H:i:s') . " [followup_scan] opened={$opened} skipped={$skipped}\n";
}
