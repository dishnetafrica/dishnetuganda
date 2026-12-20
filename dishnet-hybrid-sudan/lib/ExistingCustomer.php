<?php
declare(strict_types=1);
/**
 * ExistingCustomer — 5.18.109 (root docs/81 §Y, Part E; §R.3 E-01…E-24), Uganda only: a WhatsApp turn from a number uCRM
 * holds for exactly one client with a live service (status 1, active, or 3, suspended) gets one fixed reply, and staff
 * are told; inside existing_customer_reply_hours nothing automatic follows (§Y.5).
 *
 * This file holds who counts (C1–C5), the settings readers, the claim and the three arming forms, and the Inbox mark.
 * The worker (AiReplyWorker::handle) holds the order, the send and the alert. Nothing here sends, calls uCRM, or logs a
 * phone number, a name or a client id.
 *
 * The claim (§Y.5): one row per conversation, key conv:<id>, in existing_customer_locks.json in the plugin's store,
 * holding {client_id, event_id, state, at, alert, tries}. state is claimed, sent or doubtful; a released claim is
 * removed. `at` is a Unix time. Read and written inside one SqliteStore::withLock callback; rows older than 8 days are
 * pruned on every write.
 */
require_once __DIR__ . '/UtcClock.php';
require_once __DIR__ . '/StaffJobsGate.php';

/** A Part E send that certainly did not go (§Y.3 A4): EventBus retries it, and onDead recognises it (A5). */
class ExistingCustomerSendFailed extends \RuntimeException {}

final class ExistingCustomer
{
    /** Pinned from the production read N-E1 (§Y.9): 1 active, 3 suspended. 2, ended, and every other code do not count (E2). */
    const LIVE_STATUSES  = [1, 3];
    /** The codes N-E1 found; a status outside them is logged once per turn, with no client data (§Y.3, the safeguard). */
    const KNOWN_STATUSES = [1, 2, 3];
    const LOCK_FILE  = 'existing_customer_locks.json';
    const EVENT_KEY  = 'wa_existing_customer';
    const SOURCE     = 'existing_customer';
    /** E5, chosen 3 Dec. It matches no escalation word (§Y.6; pinned by a test). */
    const DEFAULT_TEXT = 'Thank you for contacting DishNet. Our customer care team will get back to you shortly.';
    const MAX_TEXT = 300;
    const HOURS_DEFAULT    = 12;
    const COOLDOWN_DEFAULT = 3;
    const PRUNE_SECONDS = 691200;   // 8 days, longer than the longest window (168 h)
    const ALERT_TRIES   = 3;        // §Y.7: an alert whose own send did not certainly go is retried at most three times
    /** §Y.5 form 2: the HumanTakeover codes that mean a colleague replied; `escalated` does not count. */
    const PERSON_CODES = ['team_message', 'inbox_reply', 'handset_media'];

    /** @var mixed JsonStore|SqliteStore */
    private $store;
    private ?\PDO $pdo;
    private array $config;

    public function __construct($store, ?\PDO $pdo, array $config)
    {
        $this->store  = $store;
        $this->pdo    = $pdo;
        $this->config = $config;
    }

    // ── C1, C3 and the settings (§Y.6) ──────────────────────────────────────────────────────────────────────────────────

    /** C1: Uganda (StaffJobsGate, with the data directory) and existing_customer_enabled on; anything unclear is false. */
    public static function on(array $config, ?string $dataDir): bool
    {
        if (!self::truthy($config['existing_customer_enabled'] ?? null)) return false;
        try {
            return \StaffJobsGate::applies($config, ($dataDir !== null && $dataDir !== '') ? $dataDir : null);
        } catch (\Throwable $e) {
            return false;
        }
    }

    /** existing_customer_scope: 'sales' or 'all' (E6, the default); an unreadable stored value reads as 'all'. */
    public static function scope(array $config): string
    {
        $v = strtolower(trim(is_scalar($config['existing_customer_scope'] ?? null) ? (string)$config['existing_customer_scope'] : ''));
        return $v === 'sales' ? 'sales' : 'all';
    }

    /**
     * C3: the number is in scope. Every line whose role is sales (the sales number, each salesperson's line, partner
     * lines) is; with scope 'all' the support and accounts numbers are too. Any other role is not.
     */
    public static function inScope(string $role, array $config): bool
    {
        if ($role === 'sales') return true;
        return self::scope($config) === 'all' && in_array($role, ['support', 'account'], true);
    }

    /**
     * The fixed reply: existing_customer_reply_text, or the built-in text when it is blank, longer than 300 characters,
     * or carries an escalation word (EmailReplyPolicy::scanForEscalation). [text, whether a stored value was refused].
     */
    public static function replyText(array $config): array
    {
        $v = trim(is_scalar($config['existing_customer_reply_text'] ?? null) ? (string)$config['existing_customer_reply_text'] : '');
        if ($v === '') return [self::DEFAULT_TEXT, false];
        if (mb_strlen($v) > self::MAX_TEXT || self::escalates($v)) return [self::DEFAULT_TEXT, true];
        return [$v, false];
    }

    /** Whether a text carries an escalation word (the follow-up gate's own list, §Y.6). */
    public static function escalates(string $text): bool
    {
        require_once __DIR__ . '/EmailReplyPolicy.php';
        $r = \EmailReplyPolicy::scanForEscalation($text);
        return !empty($r['escalate']);
    }

    /** existing_customer_reply_hours: a whole number 1–168, else 12. */
    public static function hours(array $config): int
    {
        return self::whole($config['existing_customer_reply_hours'] ?? null, self::HOURS_DEFAULT);
    }

    /** existing_customer_alert_cooldown_hours: a whole number 1–168, else 3. */
    public static function cooldownHours(array $config): int
    {
        return self::whole($config['existing_customer_alert_cooldown_hours'] ?? null, self::COOLDOWN_DEFAULT);
    }

    /** A whole number 1–168 given as an integer or digits, else $default. */
    public static function whole($v, int $default): int
    {
        if (is_int($v)) return ($v >= 1 && $v <= 168) ? $v : $default;
        if (is_string($v) && preg_match('/^\s*[0-9]{1,3}\s*$/', $v)) {
            $n = (int)trim($v);
            return ($n >= 1 && $n <= 168) ? $n : $default;
        }
        return $default;
    }

    // ── C5: the services (§Y.3) ─────────────────────────────────────────────────────────────────────────────────────────

    /**
     * A well-formed non-empty list: every row an array with an integer id and an integer status, as only a real uCRM answer
     * can give (DishNetTools::getCustomerServices keeps those two; §Y.2). It decides, either way.
     */
    public static function wellFormed($rows): bool
    {
        if (!is_array($rows) || $rows === []) return false;
        foreach ($rows as $r) {
            if (!is_array($r) || !is_int($r['id'] ?? null) || !is_int($r['status'] ?? null)) return false;
        }
        return true;
    }

    /** How many of the rows carry a live status. */
    public static function liveCount(array $rows): int
    {
        $n = 0;
        foreach ($rows as $r) {
            if (is_array($r) && in_array($r['status'] ?? null, self::LIVE_STATUSES, true)) $n++;
        }
        return $n;
    }

    /** How many rows carry a status outside KNOWN_STATUSES (logged as a count, with no client data). */
    public static function unexpected(array $rows): int
    {
        $n = 0;
        foreach ($rows as $r) {
            if (is_array($r) && !in_array($r['status'] ?? null, self::KNOWN_STATUSES, true)) $n++;
        }
        return $n;
    }

    // ── the claim (§Y.5) ────────────────────────────────────────────────────────────────────────────────────────────────

    /** The conversation's claim row, or null. Throws when the store cannot be read. */
    public function row(int $convId): ?array
    {
        foreach ((array)$this->store->load(self::LOCK_FILE) as $r) {
            if (is_array($r) && ($r['key'] ?? '') === 'conv:' . $convId) return $r;
        }
        return null;
    }

    /**
     * Form 1: the claim names this client and its time is inside the window. A claim for another client (a reassigned
     * number) is not armed.
     */
    public static function claimArms(?array $row, int $clientId, int $windowSeconds, int $now): bool
    {
        return is_array($row) && (int)($row['client_id'] ?? 0) === $clientId && $clientId > 0
            && (int)($row['at'] ?? 0) > $now - $windowSeconds;
    }

    /**
     * A2: claim the window before the send, inside one lock. 'armed' when form 1 already holds (nothing written), else the
     * claim is written as this event's, state claimed, and 'claimed' is returned. Throws when the store cannot be written;
     * the worker then lets the assistant answer (Part E fails open).
     */
    public function claim(int $convId, int $clientId, int $eventId, int $windowSeconds, int $now): string
    {
        $key = 'conv:' . $convId;
        return (string)$this->store->withLock(self::LOCK_FILE, function (array $rows) use ($key, $clientId, $eventId, $windowSeconds, $now) {
            $kept = [];
            $current = null;
            foreach ($rows as $r) {
                if (!is_array($r)) continue;
                if (($r['key'] ?? '') === $key) { $current = $r; continue; }
                if ((int)($r['at'] ?? 0) > $now - self::PRUNE_SECONDS) $kept[] = $r;
            }
            if (self::claimArms($current, $clientId, $windowSeconds, $now)) {
                $kept[] = $current;
                return ['records' => $kept, 'result' => 'armed'];
            }
            $kept[] = ['key' => $key, 'client_id' => $clientId, 'event_id' => $eventId, 'state' => 'claimed', 'at' => $now,
                       'alert' => false, 'tries' => 0];
            return ['records' => $kept, 'result' => 'claimed'];
        });
    }

    /**
     * Change this event's claim: $fields among state, alert and tries. Nothing happens when the row is gone or names
     * another event. Returns whether a row was changed; throws when the store cannot be written.
     */
    public function update(int $convId, int $eventId, array $fields): bool
    {
        $key = 'conv:' . $convId;
        $fields = array_intersect_key($fields, ['state' => 1, 'alert' => 1, 'tries' => 1]);
        return (bool)$this->store->withLock(self::LOCK_FILE, function (array $rows) use ($key, $eventId, $fields) {
            $hit = false;
            foreach ($rows as &$r) {
                if (is_array($r) && ($r['key'] ?? '') === $key && (int)($r['event_id'] ?? 0) === $eventId) {
                    $r = array_merge($r, $fields);
                    $hit = true;
                }
            }
            unset($r);
            return ['records' => array_values(array_filter($rows, 'is_array')), 'result' => $hit];
        });
    }

    /** Remove this event's claim (A4: nothing was sent). Returns whether one was removed; throws when the store cannot be written. */
    public function release(int $convId, int $eventId): bool
    {
        $key = 'conv:' . $convId;
        return (bool)$this->store->withLock(self::LOCK_FILE, function (array $rows) use ($key, $eventId) {
            $kept = []; $hit = false;
            foreach ($rows as $r) {
                if (!is_array($r)) continue;
                if (($r['key'] ?? '') === $key && (int)($r['event_id'] ?? 0) === $eventId) { $hit = true; continue; }
                $kept[] = $r;
            }
            return ['records' => $kept, 'result' => $hit];
        });
    }

    // ── forms 2 and 3 (§Y.5) ────────────────────────────────────────────────────────────────────────────────────────────

    /**
     * Form 2: a colleague replied inside the window — HumanTakeover::since answering team_message, inbox_reply or
     * handset_media (`escalated` does not count). since() reads the Inbox's Kampala rows against a Kampala bound and
     * leaves out the sends the ledger knows are ours. False with no database.
     */
    public function colleagueReplied(string $phone, int $convId, int $sinceT): bool
    {
        if ($this->pdo === null) return false;
        require_once __DIR__ . '/HumanTakeover.php';
        $code = \HumanTakeover::since($this->pdo, $phone, [$convId], \UtcClock::stamp($sinceT));
        return in_array($code, self::PERSON_CODES, true);
    }

    /**
     * Form 3: another automated "a person will reply" message went inside the window — a hand-over holding line
     * (metadata handover:true), the YES or payment fixed reply (metadata cq_yes; root docs/81 §R.3 E-02), or a voice
     * acknowledgement that was sent or may have been. Each compares created_at with UtcClock::stamp of a Unix time.
     */
    public function promised(int $convId, int $sinceT): bool
    {
        if ($this->pdo === null) return false;
        require_once __DIR__ . '/VoiceAck.php';
        $stamp = \UtcClock::stamp($sinceT);
        $st = $this->pdo->prepare("SELECT 1 FROM wa_messages WHERE conversation_id = ? AND direction = 'out'
                                     AND (" . \VoiceAck::metaHas('metadata', '"handover":true') . ' OR '
                                     . \VoiceAck::metaHas('metadata', '"cq_yes":') . ") AND created_at > ? LIMIT 1");
        $st->execute([$convId, $stamp]);
        if ($st->fetchColumn() !== false) return true;
        $va = $this->pdo->prepare("SELECT 1 FROM wa_voice_acks WHERE conversation_id = ? AND outcome IN ('sent','uncertain')
                                     AND created_at > ? LIMIT 1");
        $va->execute([$convId, $stamp]);
        return $va->fetchColumn() !== false;
    }

    /**
     * The Inbox mark (§Y.3): needs_human, never over a colleague's human_active. Returns whether a row changed; a write
     * that fails is the caller's to swallow.
     */
    public function mark(int $convId): bool
    {
        if ($this->pdo === null || $convId <= 0) return false;
        $st = $this->pdo->prepare("UPDATE wa_conversations SET state = 'needs_human' WHERE id = ? AND state NOT IN ('needs_human', 'human_active')");
        $st->execute([$convId]);
        return $st->rowCount() > 0;
    }

    /** Whether the conversation is human_active (the alert then says the Inbox may show it as Active, §Y.7). */
    public function humanActive(int $convId): bool
    {
        if ($this->pdo === null || $convId <= 0) return false;
        $st = $this->pdo->prepare('SELECT state FROM wa_conversations WHERE id = ?');
        $st->execute([$convId]);
        return (string)$st->fetchColumn() === 'human_active';
    }

    private static function truthy($v): bool
    {
        return filter_var(is_scalar($v) ? (string)$v : '', FILTER_VALIDATE_BOOLEAN);
    }
}
