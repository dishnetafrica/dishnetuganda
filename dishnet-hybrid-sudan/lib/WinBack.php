<?php
/**
 * WinBack — "We miss you", 7 to 10 days after a service ended (5.18.54, docs/46 rows 6 and 20; Uganda only).
 *
 * The maintenance job's win-back task, moved to the daytime reminder run, with two changes of substance:
 *   - it is a promotional message, so it goes as CLASS_PROACTIVE and a customer who wrote STOP no longer receives it
 *     (C9). Before, it went as a transactional message, which a proactive opt-out does not block;
 *   - it is sent once per ended service. The old task's guard was a keyed file, winback_log.json, which the store does
 *     not read back (docs/46, N-6): every run found nothing, so the message went on each of the four days of its
 *     window. The guard is now WB<service id> in notification_dedup, the atomic table the other senders use, claimed
 *     after every check, just before the send. The old file is still read — flattened, whatever its nesting — so a
 *     service it names is not written to again.
 *
 * 5.18.109 (root docs/81 §Z.1, Part V): behind winback_ended_enabled (off: no uCRM request at all), ended means uCRM's
 * status 2 checked on each row, the client's other services are read strictly, an archived client is skipped, and one
 * message goes per client.
 */
final class WinBack
{
    /** 5.18.109 (root docs/81 §Z.1.2): the ended list is read in pages of this size, at most this many pages */
    const PAGE = 500;
    const MAX_PAGES = 40;

    /** @var object CrmApiClient */ private $crm;
    /** @var object NotificationService */ private $notify;
    /** @var object SqliteStore */ private $store;
    /** @var callable(string):void */ private $log;
    /** @var array 5.18.107 (root docs/76 §X.3, O13): the install's configuration, for the tenant the contact phone is read by */
    private $config;
    /** @var string|null 5.18.107 (root docs/76 §X.3, O13): the data folder, so TenantProfile::current() reads Uganda's selector */
    private $dataDir;

    // 5.18.107 (root docs/76 §X.3, O13): $config and $dataDir are trailing and optional. A caller that passes neither still
    // runs: the assistant-off list is read through the store's PDO, and with the list empty nothing changes.
    public function __construct($crm, $notify, $store, callable $log, array $config = [], ?string $dataDir = null)
    {
        $this->crm = $crm; $this->notify = $notify; $this->store = $store; $this->log = $log;
        $this->config = $config; $this->dataDir = $dataDir;
    }

    /** @return array{sent:int,skipped:int} */
    public function run(\DateTimeImmutable $today): array
    {
        require_once __DIR__ . '/ContactOptOut.php';
        $out = ['sent' => 0, 'skipped' => 0];
        // 5.18.109 (root docs/81 §Z.1.2, Part V): the switch, winback_ended_enabled, read from the configuration this run was
        // given. Off (absent, or a caller that passes none) → no uCRM request and nothing sent; the result keeps its shape.
        if (!self::truthy($this->config['winback_ended_enabled'] ?? null)) {
            ($this->log)('  Win-back off (winback_ended_enabled is not on)');
            return $out;
        }
        require_once __DIR__ . '/DishNetTools.php';
        $old = self::oldKeys((array)($this->store->load('winback_log.json') ?: []));
        $from  = $today->modify('-10 days')->format('Y-m-d');
        $to    = $today->modify('-7 days')->format('Y-m-d');
        $c = ['read' => 0, 'kept' => 0, 'window' => 0, 'customer' => 0, 'unread' => 0, 'archived' => 0, 'other' => 0];

        // 1. ended means status 2, read in pages and checked on each row, so the result is right whether or not uCRM applies
        //    the filter; codes 3 and 5 are never asked for
        $ended = []; $first = null;
        for ($page = 0; $page < self::MAX_PAGES; $page++) {
            $rows = $this->crm->get('clients/services?statuses[]=2&limit=' . self::PAGE . '&offset=' . ($page * self::PAGE));
            if (!is_array($rows) || $rows === []) break;
            $sig = md5((string)json_encode($rows[0]));
            if ($page > 0 && $sig === $first) { ($this->log)('  Win-back: uCRM gave the first page again; paging stopped'); break; }
            if ($page === 0) $first = $sig;
            foreach ($rows as $r) {
                $c['read']++;
                if (is_array($r) && ($r['status'] ?? null) === 2) { $ended[] = $r; $c['kept']++; } else { $c['other']++; }
            }
            if (count($rows) < self::PAGE) break;
            if ($page === self::MAX_PAGES - 1) ($this->log)('  Win-back: ' . self::MAX_PAGES . ' pages read; paging stopped');
        }

        // 5.18.109 (root docs/81 §Z.1.2) 4. one message per client: its ended services in the window, the latest named
        $byClient = [];
        foreach ($ended as $svc) {
            $clientId = (int)($svc['clientId'] ?? 0);
            $activeTo = substr((string)($svc['activeTo'] ?? ''), 0, 10);
            if ((int)($svc['id'] ?? 0) <= 0 || $clientId <= 0 || $activeTo === '') continue;
            $byClient[$clientId][] = $svc;
        }
        foreach ($byClient as $clientId => $rows) {
            $inWindow = array_values(array_filter($rows, function ($s) use ($from, $to) {
                $a = substr((string)($s['activeTo'] ?? ''), 0, 10);
                return $a >= $from && $a <= $to;
            }));
            if ($inWindow === []) continue;
            usort($inWindow, function ($a, $b) { return strcmp(substr((string)($b['activeTo'] ?? ''), 0, 10), substr((string)($a['activeTo'] ?? ''), 0, 10)) ?: ((int)$b['id'] <=> (int)$a['id']); });
            $c['window']++;
            $svc      = $inWindow[0];
            $svcId    = (int)$svc['id'];
            $svcName  = (string)($svc['name'] ?? $svc['servicePlanName'] ?? 'Internet Service');
            $activeTo = substr((string)$svc['activeTo'], 0, 10);
            $key = "WB{$svcId}";
            if (isset($old[$key]) || $this->notify->dedupCheck($key)) continue;     // sent before, by this run or the old task

            // 5.18.109 (root docs/81 §Z.1.2) 2. the client's other services, read strictly with this run's own client: a
            // failed read skips, unclaimed
            $own = \DishNetTools::strictServiceRows($this->crm->get("clients/{$clientId}/services"));
            if ($own === null) {
                $out['skipped']++; $c['unread']++;
                ($this->log)("  Win-back skipped: client #{$clientId} — its services could not be read; a later run tries again");
                continue;
            }
            // 5.18.109 (root docs/81 §Z.1.2) 3. still a customer: any other service whose status is not 2 (ended) or 5 (obsolete)
            $still = false;
            foreach ($own as $os) {
                if ((int)$os['id'] !== $svcId && !in_array((int)$os['status'], [2, 5], true)) { $still = true; break; }
            }
            if ($still) { $out['skipped']++; $c['customer']++; continue; }

            $client = $this->crm->get("clients/{$clientId}");
            if (!is_array($client)) continue;
            // 5.18.109 (root docs/81 §Z.1.2) 3b. an archived client is skipped and not claimed (V3); unarchiving it lets a
            // later run inside the window send
            if (($client['isArchived'] ?? null) === true) { $out['skipped']++; $c['archived']++; continue; }
            $phone = '';
            foreach ((array)($client['contacts'] ?? []) as $ct) { if (!empty($ct['phone'])) { $phone = (string)$ct['phone']; break; } }
            if ($phone === '') continue;
            $name = trim(($client['firstName'] ?? '') . ' ' . ($client['lastName'] ?? '')) ?: ((string)($client['companyName'] ?? '') ?: 'Customer');
            // 5.18.107 (root docs/76 §X.3, §X.5, O13): no win-back to a number on the assistant-off list — counted as skipped,
            // WB<id> left unmarked. While the list holds any row a contact phone the converter refuses is held the same way,
            // and a list that cannot be read holds every number. With the list empty nothing changes. No phone is logged.
            $noAi = $this->noAiHold($phone);
            if ($noAi !== '') {
                $out['skipped']++;
                ($this->log)("  Win-back held: client #{$clientId} — " . ($noAi === 'unreadable'
                    ? 'the assistant-off list could not be read' : 'the assistant is off for this number'));
                continue;
            }

            if (!$this->notify->dedupMark($key)) continue;                          // claimed just before the send
            // 5.18.109 (root docs/81 §Z.1.2) the client's other status-2 services that ended within the last 10 days are claimed
            // too, so one that enters the window on a later run finds its claim taken and sends nothing
            $tenAgo = $today->modify('-10 days')->format('Y-m-d');
            foreach (array_merge($rows, $own) as $o) {
                $oid = (int)($o['id'] ?? 0);
                $oto = substr((string)($o['activeTo'] ?? ''), 0, 10);
                if ($oid > 0 && $oid !== $svcId && (int)($o['status'] ?? 0) === 2 && $oto !== '' && $oto >= $tenAgo) $this->notify->dedupMark("WB{$oid}");
            }
            $this->notify->winBackFollowup($phone, $name, $svcName, $activeTo, \ContactOptOut::CLASS_PROACTIVE);
            ($this->log)("  Win-back sent: client #{$clientId} — service ended {$activeTo}");
            $out['sent']++;
            usleep(500000);
        }
        // 5.18.109 (root docs/81 §Z.1.2) 7. one line of counts, with no phone and no name
        ($this->log)(sprintf('  Win-back counts: %d read, %d at status 2, %d client(s) in the window, %d still customers, %d could not be read, %d archived, %d sent',
            $c['read'], $c['kept'], $c['window'], $c['customer'], $c['unread'], $c['archived'], $out['sent']));
        if ($c['other'] > 0) ($this->log)("  Win-back: {$c['other']} row(s) asked for at status 2 carried another status — uCRM ignores the filter");
        return $out;
    }

    /**
     * The WB<id> keys of the old task's log, whatever shape the store has given it: a keyed file comes back as a list
     * holding the object, and each save by the old task nested the previous one a level deeper.
     */
    public static function oldKeys(array $log): array
    {
        $out = [];
        foreach ($log as $k => $v) {
            if (is_array($v)) { $out += self::oldKeys($v); continue; }
            if (is_string($k) && strncmp($k, 'WB', 2) === 0) $out[$k] = (string)$v;
        }
        return $out;
    }

    /** 5.18.109 (root docs/81 §Z.1.2): 1, true, on, yes; anything else, absent included, is off */
    private static function truthy($v): bool
    {
        return filter_var(is_scalar($v) ? (string)$v : '', FILTER_VALIDATE_BOOLEAN);
    }

    /**
     * 5.18.107 (root docs/76 §X.3, §X.5, O13): why the assistant-off list holds this uCRM contact phone — 'listed',
     * 'unconvertible' (the list's converter refuses it while the list holds any row), 'unreadable' — or '' when it does not.
     */
    private function noAiHold(string $phone): string
    {
        try {
            if (!class_exists('NoAiList')) require_once __DIR__ . '/NoAiList.php';
            $list = new \NoAiList($this->store->getPdo(), (array)$this->config, $this->dataDir);
            $conv = $list->convertRaw($phone);
            if ($conv['phone'] === null) return $list->anyActive() ? 'unconvertible' : '';
            return $list->listedId((string)$conv['phone']) !== null ? 'listed' : '';
        } catch (\Throwable $e) {
            return 'unreadable';
        }
    }
}
