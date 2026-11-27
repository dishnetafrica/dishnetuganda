<?php
declare(strict_types=1);

/**
 * NoAiAlert — "a number the assistant does not answer has written in" (5.18.107, root docs/76 §X.4, §X.5).
 *
 * The owner's choice (21 Nov, "Yes, alert"): when a number on the assistant-off list writes in, its salesperson is told.
 * Never Handover::escalate — a hand-over would set needs_human and close the chase.
 *
 * Who is told, the first of (§X.4):
 *   - the line owner, when the customer wrote to a salesperson's own number (LineOwner::of, the registry on);
 *   - the lead's assigned salesperson: the conversation's own lead, else the open lead for the phone (LeadMatcher);
 *   - otherwise the central alert_whatsapp.
 * The key is no_ai:<row id> and the cooldown no_ai_alert_cooldown_hours (default 3), so the webhook's event, the worker's
 * backstop and a dead event never double up. While the list cannot be read, the alert goes to the central number keyed
 * per conversation (no_ai_unreadable:conv:<id>) or per voice note (no_ai_unreadable:media:<id>), so every waiting customer
 * is reported.
 *
 * Staff alerts carry the customer's number, as the hand-over alert does; no log line written here or by a caller names it.
 * PHP 7.4 compatible.
 */
final class NoAiAlert
{
    public const SETTING = 'no_ai_alert_cooldown_hours';
    public const DEFAULT_HOURS = 3;

    /** The cooldown in minutes: no_ai_alert_cooldown_hours, a whole number of hours from 1 to 168; anything else 3. */
    public static function cooldownMinutes(array $config): int
    {
        $raw = $config[self::SETTING] ?? null;
        $h = (is_int($raw) || (is_string($raw) && ctype_digit(trim($raw)))) ? (int)$raw : self::DEFAULT_HOURS;
        if ($h < 1 || $h > 168) $h = self::DEFAULT_HOURS;
        return $h * 60;
    }

    /** The key a listed number's alert is held under. */
    public static function key(int $rowId): string
    {
        return 'no_ai:' . $rowId;
    }

    /**
     * Tell the right person that a listed number wrote in. ['sent' => bool, 'reason' => string, 'to' => line_owner |
     * lead_owner | central]. $central: the central number whoever owns the chat (the worker's onDead, §X.5).
     *
     * @param mixed $store the plugin store; @param mixed $evo the registry-aware EvolutionApiService
     */
    public static function listed($store, array $config, ?string $dataDir, $evo, \PDO $pdo, int $rowId,
                                  string $channel, string $phone, int $convId, bool $central = false): array
    {
        if (!class_exists('AlertService')) require_once __DIR__ . '/AlertService.php';
        $alerts = new \AlertService($store, $config, $evo);
        $text = '🔕 DishNet: ' . self::who($pdo, $convId, $phone) . ' wrote on ' . self::where($channel)
              . '. The assistant is off for this number, so nobody has answered yet. Open Engage → WhatsApp → Inbox.';
        $min = self::cooldownMinutes($config);
        [$to, $kind] = $central ? ['', 'central'] : self::recipient($store, $config, $dataDir, $evo, $pdo, $channel, $phone, $convId);
        $r = $to !== '' ? $alerts->notifyTo($to, self::key($rowId), $text, $min) : $alerts->notify(self::key($rowId), $text, $min);
        return ['sent' => !empty($r['sent']), 'reason' => (string)($r['reason'] ?? ''), 'to' => $kind];
    }

    /**
     * The central alert while the list cannot be read (§X.5): $scope is 'conv:<id>' or 'media:<id>'.
     * ['sent' => bool, 'reason' => string, 'to' => 'central'].
     */
    public static function unreadable($store, array $config, $evo, \PDO $pdo, string $scope, string $channel, string $phone,
                                      int $convId): array
    {
        if (!class_exists('AlertService')) require_once __DIR__ . '/AlertService.php';
        $alerts = new \AlertService($store, $config, $evo);
        $text = '⚠️ DishNet: the assistant-off list could not be read, so nothing automatic was sent to '
              . self::who($pdo, $convId, $phone) . ' on ' . self::where($channel)
              . ' and the chat was not handed to anyone. Open Engage → WhatsApp → Inbox.';
        $r = $alerts->notify('no_ai_unreadable:' . $scope, $text, self::cooldownMinutes($config));
        return ['sent' => !empty($r['sent']), 'reason' => (string)($r['reason'] ?? ''), 'to' => 'central'];
    }

    /** [the recipient's number or '' for the central one, its kind]. Any error: the central number. */
    private static function recipient($store, array $config, ?string $dataDir, $evo, \PDO $pdo, string $channel,
                                      string $phone, int $convId): array
    {
        try {
            if ($evo !== null && method_exists($evo, 'registryOn') && $evo->registryOn()) {
                if (!class_exists('LineOwner')) require_once __DIR__ . '/LineOwner.php';
                $owner = \LineOwner::of($evo->channelContext($channel), $store, $config, $dataDir);
                if ($owner !== null && (string)$owner->phone() !== '') return [(string)$owner->phone(), 'line_owner'];
            }
        } catch (\Throwable $e) { /* the next rule */ }
        try {
            $leads = $store->load('leads.json') ?? [];
            $lead = null;
            if ($convId > 0) {
                $q = $pdo->prepare('SELECT lead_id FROM wa_conversations WHERE id = ?');
                $q->execute([$convId]);
                $lid = (int)($q->fetchColumn() ?: 0);
                if ($lid > 0) foreach ((array)$leads as $l) { if (is_array($l) && (int)($l['id'] ?? 0) === $lid) { $lead = $l; break; } }
            }
            if ($lead === null) {
                if (!class_exists('LeadMatcher')) require_once __DIR__ . '/LeadMatcher.php';
                $lead = \LeadMatcher::find((array)$leads, $phone);
            }
            $sid = (int)(is_array($lead) ? ($lead['assigned_to'] ?? 0) : 0);
            if ($sid > 0) {
                if (!class_exists('StaffDirectory')) require_once __DIR__ . '/StaffDirectory.php';
                if (!class_exists('TenantProfile')) require_once __DIR__ . '/TenantProfile.php';
                $row = $store->findOne('retailers.json', 'id', $sid);
                if (is_array($row) && (int)($row['id'] ?? 0) === $sid && \StaffDirectory::isActive($row)) {
                    $p = \StaffDirectory::phoneOf($row, \TenantProfile::current($config, $dataDir));
                    if ($p !== null && $p !== '') return [$p, 'lead_owner'];
                }
            }
        } catch (\Throwable $e) { /* the central number */ }
        return ['', 'central'];
    }

    /** The customer as the alert names them: the chat's display name and number, or the number. */
    private static function who(\PDO $pdo, int $convId, string $phone): string
    {
        $name = '';
        try {
            if ($convId > 0) {
                $q = $pdo->prepare('SELECT display_name FROM wa_conversations WHERE id = ?');
                $q->execute([$convId]);
                $name = trim((string)($q->fetchColumn() ?: ''));
            }
        } catch (\Throwable $e) { $name = ''; }
        $num = (string)preg_replace('/\D+/', '', $phone);
        $num = $num !== '' ? '+' . $num : 'a customer';
        return $name !== '' ? $name . ' (' . $num . ')' : $num;
    }

    private static function where(string $channel): string
    {
        return $channel === 'web' ? 'the website chat' : 'WhatsApp (' . $channel . ')';
    }
}
