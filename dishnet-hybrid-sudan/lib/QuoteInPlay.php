<?php
declare(strict_types=1);

require_once __DIR__ . '/StaffJobsGate.php';
require_once __DIR__ . '/UtcClock.php';
require_once __DIR__ . '/QuoteSendEvidence.php';
require_once __DIR__ . '/QuoteTracker.php';
require_once __DIR__ . '/QuoteChaseText.php';

/**
 * QuoteInPlay — a customer who already holds a live quotation (5.18.107 (root docs/76 §E.1, §E.2.5, §E.3, §E.4), Part K,
 * Uganda; it fixes F-2 under the same switch).
 *
 *   on()             Uganda (StaffJobsGate, with the data directory) and quoted_no_prices_enabled (1, true, on, yes). Off,
 *                    forPhone() answers null and scanExclusion() adds nothing: South Sudan and the switch off are today.
 *   forPhone()       the phone's live quotation at $now, {ref, valid_until, owner_staff_id, owner_source} with
 *                    owner_first_name only when there is one; null; or UNKNOWN when a read failed (one log line, no phone).
 *                    The reply path reads it once per turn (§E.2); Part Q offers its quotation only when it is null (§D.4),
 *                    and so do 5.18.108's gates (docs/77 §C.4, §G.2).
 *   recipient()      the ONE resolver the Part K alert and quoted_reply_text's {salesperson} share (§E.2.5, §E.4).
 *   replyText()      quoted_reply_text, rendered once for every path that puts it in place of the reply (§E.4).
 *   scanExclusion()  cron/followup_scan.php's clause (§E.3).
 *   cooldownMinutes(), alertKey(), centralDigits(), dateText(), firstName()
 *
 * A live quotation (§E.1). The phone's quotations are its quote_tracker rows, by exact phone (idx_qt_phone), and the
 * quotations stored on any of its conversations in the last 48 hours that the tracker has not derived yet (QuoteChase::
 * holdSets' quote_text_48h, through QuoteSendEvidence::read), each judged with the facts derive() reads for it
 * (QuoteTracker::lagFacts). Only the newest can be live: every older one is superseded. It is live when its status is
 * open, answered or taken (an answered row is judged by valid_until: qt_status_once keeps it from ever becoming expired),
 * valid_until has not passed (20:00 Kampala that day), and QuoteTracker::stop() with $only paid, registered and accepted
 * finds no conversion. The owner is the tracker's, by rules 1-7 (docs/72 F4); a row the tracker has not derived is
 * pending. owner_first_name is code's, for {salesperson} and the alert: never a prompt's. What a prompt may carry is
 * BrainContext::quotationOf()'s: the number and its date.
 *
 * Reads only: nothing here writes, sends or alerts, and no phone reaches a log line or a prompt. Every Kampala date is
 * computed in a literal Africa/Kampala zone. PHP 7.4.
 */
final class QuoteInPlay
{
    /** The literal zone every Kampala date here is computed in. */
    public const TZ = 'Africa/Kampala';
    /** forPhone()'s answer when a read failed (§E.1 item 3): the reply path behaves as today; the follow-ups hold. */
    public const UNKNOWN = 'unknown';
    /** The statuses a live quotation may carry (§E.1 item 1). */
    const LIVE = ['open', 'answered', 'taken'];
    /** The conversions QuoteTracker::stop() re-checks: a status leaves open once, so an answered row never records them. */
    const CONVERTED = ['paid', 'registered', 'accepted'];
    /** The stored-text lag (§E.1 item 2), QuoteChase::HOLD_S's 48 hours. */
    const LAG_S = 48 * 3600;
    /** No owner yet, or none: no first name, and the alert goes to the central number (§E.1, §E.2.5). */
    const NO_OWNER = ['pending', 'none'];
    /** quoted_reply_text's default (§E.4). */
    const DEFAULT_REPLY = 'Your quotation {ref} has all the prices, valid until {valid_until}. {salesperson} will help you with any change — I have let them know.';
    /** {salesperson} when no name may be shown (§E.4); capitalised where it starts a sentence. */
    const TEAM = 'our sales team';
    /** quoted_alert_cooldown_hours' default (§E.4), also used for a value that is unreadable or not above 0. */
    const COOLDOWN_HOURS = 6;
    /** The longest first name shown (§E.1). */
    const FIRST_NAME_MAX = 30;

    private function __construct() {}

    // ── the switch ─────────────────────────────────────────────────────────────────────────────────────────────

    /** Uganda and quoted_no_prices_enabled (1, true, on, yes). */
    public static function on(array $config, ?string $dataDir): bool
    {
        return self::truthy($config['quoted_no_prices_enabled'] ?? null) && StaffJobsGate::applies($config, $dataDir);
    }

    // ── the lookup (§E.1) ──────────────────────────────────────────────────────────────────────────────────────

    /**
     * The live quotation of $phone (exactly as quote_tracker and wa_conversations store it) at $now (unix time).
     *
     * @return array|string|null  {ref, valid_until (Y-m-d, Kampala), owner_staff_id (?int), owner_source, and
     *                            owner_first_name only when set}; null (none, or on() false); self::UNKNOWN when a read failed
     */
    public static function forPhone(\PDO $pdo, array $config, ?string $dataDir, string $phone, int $now)
    {
        if (!self::on($config, $dataDir)) return null;
        $p = trim($phone);
        if ($p === '' || $p === 'erased' || strpos($p, 'web:') === 0) return null;
        $live = null;
        try {
            foreach (self::newest($pdo, $p, $now) as $row) {
                if (!in_array((string)$row['status'], self::LIVE, true)) continue;
                if (!self::validAt((string)$row['valid_until'], $now)) continue;
                if (QuoteTracker::stop($pdo, $config, $dataDir, $row, $now, self::CONVERTED) !== null) continue;
                $live = self::shape($row);
                break;
            }
        } catch (\Throwable $e) {
            if (!class_exists('PluginLog')) require_once __DIR__ . '/PluginLog.php';
            \PluginLog::write('quote_in_play', 'the live-quotation read failed (' . get_class($e) . ': ' . $e->getMessage()
                . '); answered unknown, so the reply path behaves as without Part K');
            return self::UNKNOWN;
        }
        if ($live === null) return null;
        // read apart: a staff file that cannot be read costs the name, never the quotation
        $first = self::ownerFirstName($pdo, $live);
        if ($first !== '') $live['owner_first_name'] = $first;
        return $live;
    }

    /**
     * 5.18.108 (root docs/77 §QF.6.3 condition 3b): was a uCRM quotation sent on WhatsApp to $phone after $sinceUtc, in any
     * status — a quote_tracker row sent after it and at or before $now, or a 48-hour lag row (stored, not yet derived)? true,
     * false, or null on a read error. Independent of quoted_no_prices_enabled. The assistant's own quotation row carries no
     * QuoteSendEvidence event and no number, so it is never read as one.
     */
    public static function sentAfter(\PDO $pdo, string $phone, string $sinceUtc, int $now): ?bool
    {
        try {
            $p = trim($phone);
            $since = UtcClock::parse($sinceUtc);
            if ($since === 0) return null;
            if ($p === '' || $p === 'erased' || strpos($p, 'web:') === 0) return false;
            $tracked = self::hasTable($pdo, 'quote_tracker');
            if ($tracked) {
                $st = $pdo->prepare('SELECT sent_at FROM quote_tracker WHERE phone = ? AND sent_at <= ?');
                $st->execute([$p, UtcClock::stamp($now)]);
                foreach ($st->fetchAll(\PDO::FETCH_COLUMN) as $s) if (UtcClock::parse((string)$s) > $since) return true;
            }
            foreach (self::lagRows($pdo, $p, $now, $tracked) as $r) if (UtcClock::parse((string)$r['sent_at']) > $since) return true;
            return false;
        } catch (\Throwable $e) {
            return null;
        }
    }

    /**
     * The phone's newest quotations (more than one only when they share the newest sent_at): its quote_tracker rows, any
     * status, sent at or before $now, and the lag's rows. Every older one is superseded by these (QuoteTracker::superseded).
     */
    private static function newest(\PDO $pdo, string $p, int $now): array
    {
        $rows = [];
        $tracked = self::hasTable($pdo, 'quote_tracker');
        if ($tracked) {
            $st = $pdo->prepare('SELECT * FROM quote_tracker WHERE phone = ? AND sent_at <= ? ORDER BY sent_at DESC, quote_key DESC');
            $st->execute([$p, UtcClock::stamp($now)]);
            foreach ($st->fetchAll(\PDO::FETCH_ASSOC) as $r) $rows[] = $r;
        }
        foreach (self::lagRows($pdo, $p, $now, $tracked) as $r) $rows[] = $r;
        if ($rows === []) return [];
        usort($rows, function (array $a, array $b): int {
            $c = UtcClock::parse((string)$b['sent_at']) <=> UtcClock::parse((string)$a['sent_at']);
            return $c !== 0 ? $c : strcmp((string)$b['quote_key'], (string)$a['quote_key']);
        });
        $top = UtcClock::parse((string)$rows[0]['sent_at']);
        return array_values(array_filter($rows, function (array $r) use ($top): bool {
            return UtcClock::parse((string)$r['sent_at']) === $top;
        }));
    }

    /**
     * §E.1 item 2: the quotations stored in the 48 hours before $now on any conversation of p not filed staff (outbound, a
     * QuoteSendEvidence event, a marker with a number) that the tracker has not derived; each in the tracker's shape at its
     * earliest send in the window, its owner pending, and with what derive() reads for it (QuoteTracker::lagFacts): its
     * valid_until, made_by (the 'registered' stop's KYC exemption), crm_client_id (the client-keyed stops) and, for a Cash
     * KYC already paid, the status 'paid' derive() gives it at creation.
     */
    private static function lagRows(\PDO $pdo, string $p, int $now, bool $tracked): array
    {
        $m = UtcClock::stamp($now);
        $ev = implode(',', array_fill(0, count(QuoteSendEvidence::EVENTS), '?'));
        $st = $pdo->prepare("SELECT m.conversation_id, m.direction, m.event_key, m.body, m.sent_at FROM wa_messages m
                               JOIN wa_conversations c ON c.id = m.conversation_id
                              WHERE c.phone = ? AND COALESCE(c.category, '') <> 'staff' AND m.direction = 'out'
                                AND m.event_key IN ({$ev}) AND m.created_at <= ? AND m.sent_at <= ? AND m.sent_at > ?
                              ORDER BY m.sent_at, m.id");
        $st->execute(array_merge([$p], QuoteSendEvidence::EVENTS, [$m, $m, UtcClock::stamp($now - self::LAG_S)]));
        $known = $tracked ? $pdo->prepare('SELECT 1 FROM quote_tracker WHERE quote_key = ?') : null;
        $conv  = $pdo->prepare('SELECT * FROM wa_conversations WHERE id = ?');
        $out = [];
        foreach ($st->fetchAll(\PDO::FETCH_ASSOC) as $r) {
            $hit = QuoteSendEvidence::read($r);
            if ($hit === null) continue;
            [$marker, $number] = $hit;
            $key = QuoteSendEvidence::key($number);
            if (isset($out[$key])) continue;   // its earliest send in the window, as derive() keeps the earliest
            if ($known !== null) {
                $known->execute([$key]);
                if ($known->fetchColumn() !== false) continue;   // derived: the tracker's row decides
            }
            $t = UtcClock::parse((string)$r['sent_at']);
            if ($t === 0) continue;
            $sent = UtcClock::stamp($t);
            $conv->execute([(int)$r['conversation_id']]);
            $c = $conv->fetch(\PDO::FETCH_ASSOC);
            $facts = QuoteTracker::lagFacts($pdo, $number, (string)$r['event_key'], is_array($c) ? $c : []);
            $out[$key] = [
                'quote_key' => $key, 'quote_ref' => $number, 'phone' => $p, 'sent_at' => $sent,
                'sent_conv_id' => (int)$r['conversation_id'], 'crm_client_id' => $facts['crm_client_id'],
                'made_by' => $facts['made_by'],
                'valid_until' => QuoteSendEvidence::validUntil($marker, (string)$r['body'], $sent, $facts['quote_id_known']),
                'owner_staff_id' => null, 'owner_source' => 'pending', 'status' => $facts['cash_paid'] ? 'paid' : 'open',
            ];
        }
        return array_values($out);
    }

    /** Four of the result's keys from a tracker-shaped row (forPhone() adds owner_first_name). */
    private static function shape(array $row): array
    {
        $id = (int)($row['owner_staff_id'] ?? 0);
        return ['ref' => (string)$row['quote_ref'], 'valid_until' => trim((string)$row['valid_until']),
                'owner_staff_id' => $id > 0 ? $id : null, 'owner_source' => (string)($row['owner_source'] ?? 'none')];
    }

    /**
     * valid_until not passed at $now: 20:00 Kampala on that date (QuoteTracker::EXPIRY_HOUR), as the tracker's own expiry
     * reads it. An unreadable value throws: forPhone() answers UNKNOWN.
     */
    private static function validAt(string $validUntil, int $now): bool
    {
        $vu = trim($validUntil);
        $d = \DateTime::createFromFormat('!Y-m-d', $vu, new \DateTimeZone(QuoteTracker::TZ));
        if ($vu === '' || $d === false || $d->format('Y-m-d') !== $vu) throw new \RuntimeException('valid_until unreadable');
        $d->setTime(QuoteTracker::EXPIRY_HOUR, 0, 0);
        return $now <= $d->getTimestamp();
    }

    /**
     * owner_first_name (§E.1): the first name of the owner's active account; '' when the owner is pending or none, the
     * account is missing or not active, the name gives none, or the staff file cannot be read.
     */
    private static function ownerFirstName(\PDO $pdo, array $live): string
    {
        if ($live['owner_staff_id'] === null || in_array($live['owner_source'], self::NO_OWNER, true)) return '';
        try {
            $acct = self::account($pdo, (int)$live['owner_staff_id']);
        } catch (\Throwable $e) {
            return '';
        }
        return $acct === null ? '' : self::firstName((string)($acct['name'] ?? ''));
    }

    /**
     * A first name as Part K may show it (§E.1): the name's first word with punctuation before or after it dropped,
     * letters only — a word that still holds an apostrophe, a hyphen or a digit gives none, so a reply says "our sales
     * team", never a mangled name — its first letter capitalised, the rest as stored, at most 30 characters.
     */
    public static function firstName(string $name): string
    {
        $parts = preg_split('/\s+/u', trim($name));
        $w = is_array($parts) ? (string)($parts[0] ?? '') : '';
        $w = (string)preg_replace('/^[^\p{L}]+|[^\p{L}]+$/u', '', $w);
        if ($w === '' || preg_match('/^\p{L}+$/u', $w) !== 1) return '';
        return mb_substr(mb_strtoupper(mb_substr($w, 0, 1)) . mb_substr($w, 1), 0, self::FIRST_NAME_MAX);
    }

    /** The retailers row of $id when its account is active (StaffDirectory::isActive); null otherwise, or with no table. */
    private static function account(\PDO $pdo, int $id): ?array
    {
        if ($id <= 0 || !self::hasTable($pdo, 'retailers')) return null;
        $st = $pdo->prepare('SELECT id, data FROM retailers WHERE id = ?');
        $st->execute([$id]);
        $r = $st->fetch(\PDO::FETCH_ASSOC);
        if (!is_array($r)) return null;
        $d = json_decode((string)$r['data'], true);
        if (!is_array($d)) return null;
        $d['id'] = (int)$r['id'];
        if (!class_exists('StaffDirectory')) require_once __DIR__ . '/StaffDirectory.php';
        return \StaffDirectory::isActive($d) ? $d : null;
    }

    // ── the one resolver (§E.2.5, §E.4) ────────────────────────────────────────────────────────────────────────

    /**
     * Where the Part K alert about $live goes, and whether that is the quotation owner's own phone: for the alert, for
     * {salesperson}, and for the comparison with the hand-over alert's routing. ['to' => the owner's phone in international
     * form, or '' for the central alert_whatsapp (AlertService::notify), 'own' => true only for the owner's phone, 'digits'
     * => the recipient's international digits ('' when the central number is blank)]. The owner's phone is owner_staff_id
     * → retailers → an active account → StaffDirectory::phoneOf, as QuoteDailyList::scope reads it. Pending, none, an
     * account missing or not active, no phone on record, or any read error: the central number. SERVER SIDE ONLY: never in
     * a prompt, a log line or forPhone()'s answer.
     */
    public static function recipient(\PDO $pdo, array $config, ?string $dataDir, array $live): array
    {
        $central = ['to' => '', 'own' => false, 'digits' => self::centralDigits($config, $dataDir)];
        $id = (int)($live['owner_staff_id'] ?? 0);
        if ($id <= 0 || in_array((string)($live['owner_source'] ?? ''), self::NO_OWNER, true)) return $central;
        try {
            $acct = self::account($pdo, $id);
            if ($acct === null) return $central;
            if (!class_exists('TenantProfile')) require_once __DIR__ . '/TenantProfile.php';
            $intl = (string)\StaffDirectory::phoneOf($acct, \TenantProfile::current($config, $dataDir));
        } catch (\Throwable $e) {
            return $central;
        }
        $d = (string)preg_replace('/\D+/', '', $intl);
        return $d === '' ? $central : ['to' => $intl, 'own' => true, 'digits' => $d];
    }

    /**
     * The central alert_whatsapp as international digits, for comparing phones only (§E.2.5): PhoneNumber::international
     * on the tenant, as InternalNumbers::configured reads a configured number; the digits of what AlertService::target()
     * keeps when that gives nothing; '' when it is blank. The alerts themselves are sent exactly as today.
     */
    public static function centralDigits(array $config, ?string $dataDir): string
    {
        $raw = trim((string)($config['alert_whatsapp'] ?? ''));
        if ($raw === '') return '';
        try {
            if (!class_exists('PhoneNumber')) require_once __DIR__ . '/PhoneNumber.php';
            if (!class_exists('TenantProfile')) require_once __DIR__ . '/TenantProfile.php';
            $n = \PhoneNumber::international($raw, \TenantProfile::current($config, $dataDir));
            if ($n !== null) return (string)preg_replace('/\D+/', '', $n);
        } catch (\Throwable $e) { /* the target's digits below */ }
        return (string)preg_replace('/\D+/', '', $raw);
    }

    // ── quoted_reply_text (§E.4) ───────────────────────────────────────────────────────────────────────────────

    /**
     * quoted_reply_text for $live, the one helper every path uses that puts it in place of the reply: the floor (§E.2.3),
     * the filled holding line (§E.2.4) and Part Q's marker-only branch (§D.4). {ref} is the number; {valid_until} its date
     * as dateText() writes it; {salesperson} the owner's first name only when owner_first_name is set AND $route
     * (recipient()) is the owner's own phone, otherwise "our sales team" — "Our sales team" where it starts a sentence
     * (the text's start, or after . ! ? … or a line break), as in the default. A blank setting is the default; a setting
     * that still holds a brace once rendered (a placeholder this does not know) gives the default instead.
     */
    public static function replyText(array $config, array $live, array $route): string
    {
        $set = trim((string)($config['quoted_reply_text'] ?? ''));
        $out = $set !== '' ? self::render($set, $live, $route) : '';
        if ($out === '' || strpbrk($out, '{}') !== false) $out = self::render(self::DEFAULT_REPLY, $live, $route);
        return str_replace(['{', '}'], '', $out);
    }

    private static function render(string $tpl, array $live, array $route): string
    {
        $name = (!empty($route['own']) && isset($live['owner_first_name'])) ? trim((string)$live['owner_first_name']) : '';
        $text = strtr($tpl, ['{ref}' => (string)($live['ref'] ?? ''), '{valid_until}' => self::dateText((string)($live['valid_until'] ?? ''))]);
        $parts = explode('{salesperson}', $text);
        $out = (string)array_shift($parts);
        foreach ($parts as $rest) {
            $out .= ($name !== '' ? $name : (self::sentenceStart($out) ? ucfirst(self::TEAM) : self::TEAM)) . $rest;
        }
        return $out;
    }

    /** Does a placeholder after $before start a sentence? Nothing before it, or . ! ? … or a line break (spaces skipped). */
    private static function sentenceStart(string $before): bool
    {
        $t = rtrim($before, " \t");
        if ($t === '') return true;
        return in_array(mb_substr($t, -1), ['.', '!', '?', '…', "\n", "\r"], true);
    }

    /**
     * A Kampala date (Y-m-d) as a customer reads it, the way the quotation chase writes it (QuoteChaseText::date(), "20
     * November"); the value itself when it is not such a date. The one form for {valid_until}, the prompt's block
     * (DishNetAiBrain::quotedRules()) and the alert, so all three agree and the floor skips it as a date.
     */
    public static function dateText(string $ymd): string
    {
        $s = trim($ymd);
        $d = QuoteChaseText::date($s);
        return $d !== '' ? $d : $s;
    }

    // ── the alert's settings (§E.2.5, §E.4) ────────────────────────────────────────────────────────────────────

    /**
     * quoted_alert_cooldown_hours in minutes: a whole number of hours above 0; anything else — unreadable, 0 or less —
     * is the default 6, because AlertService applies no cooldown at all at 0 and the alert would then go every turn.
     */
    public static function cooldownMinutes(array $config): int
    {
        $raw = $config['quoted_alert_cooldown_hours'] ?? null;
        $h = (is_int($raw) || (is_string($raw) && ctype_digit(trim($raw)))) ? (int)$raw : self::COOLDOWN_HOURS;
        if ($h < 1) $h = self::COOLDOWN_HOURS;
        return $h * 60;
    }

    /** The Part K alert's key: one per quotation, so its cooldown is per quotation. */
    public static function alertKey(array $live): string
    {
        return 'quoted:' . (string)($live['ref'] ?? '');
    }

    // ── the follow-ups (§E.3) ──────────────────────────────────────────────────────────────────────────────────

    /**
     * cron/followup_scan.php's clause, [sql, args]: a phone with a tracker row open, answered or taken whose valid_until
     * has not passed — 17:00 UTC is 20:00 Kampala, which keeps no summer time — is left out, in the SQL, so it takes none
     * of the LIMIT's places. Stricter than forPhone(), as §E.3 accepts: a converted quotation is held back until its
     * valid_until, and so is an older answered or taken one a newer quotation superseded (the tracker's stops judge only
     * open rows, and a status moves once); the stored-text lag is forPhone()'s, the scan's backstop. ['', []] when on() is
     * false or quote_tracker is absent. $nowUtc: the scan's moment, 'Y-m-d H:i:s' UTC. $col: the conversation's phone column.
     */
    public static function scanExclusion(\PDO $pdo, array $config, ?string $dataDir, string $nowUtc, string $col = 'c.phone'): array
    {
        if (preg_match('/^[a-z_][a-z0-9_]*(?:\.[a-z_][a-z0-9_]*)?$/', $col) !== 1) throw new \InvalidArgumentException('not a column');
        if (!self::on($config, $dataDir) || !self::hasTable($pdo, 'quote_tracker')) return ['', []];
        $live = "'" . implode("','", self::LIVE) . "'";
        return [" AND NOT EXISTS (SELECT 1 FROM quote_tracker t WHERE t.phone = {$col} AND t.status IN ({$live})"
              . " AND datetime(t.valid_until || ' 17:00:00') >= ?)", [$nowUtc]];
    }

    // ── small things ───────────────────────────────────────────────────────────────────────────────────────────

    private static function hasTable(\PDO $pdo, string $name): bool
    {
        $st = $pdo->prepare("SELECT COUNT(*) FROM sqlite_master WHERE type = 'table' AND name = ?");
        $st->execute([$name]);
        return (int)$st->fetchColumn() > 0;
    }

    /** The master flag rule (QuoteTracker's): true, 1, on, yes. */
    private static function truthy($v): bool
    {
        if ($v === true) return true;
        return in_array(strtolower(trim((string)($v ?? ''))), ['1', 'true', 'on', 'yes'], true);
    }
}
