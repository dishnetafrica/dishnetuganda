<?php
declare(strict_types=1);

/**
 * NoAiList — the numbers the assistant never answers (5.18.107, root docs/76 §X).
 *
 * The owner's choice (21 Nov): for a number on this list the assistant never answers, never follows it up, and never
 * sends it an offer or the win-back message. Invoices, receipts, payment reminders and anything staff send or trigger
 * still go, and the team sees the messages in the Inbox as usual. ContactOptOut's `all` scope would also stop invoices
 * and receipts (docs/76 §B.7a), so it is not reused.
 *
 * Uganda only: every caller decides Uganda with its own gate before asking. An empty, readable list changes nothing.
 * The table is wa_no_ai (migration 092). A row is never deleted, only lifted, so the history stays.
 *
 * ── THE PHONE FORM ────────────────────────────────────────────────────────
 *
 * International digits with no '+': PhoneNumber::international() with the '+' removed, the same form as
 * WaSendBudget::phone and OfferAudience::digits, and the form the webhook sees. On top of that, one check of the list's
 * own (not in PhoneNumber, which other callers share): withDialCode keeps an international entry as typed, so
 * "+, country code, 0, national number" would be stored with the trunk 0 inside and never match. So, on the result:
 *   - the tenant's dial code, then 0, then exactly nsnLength() digits → the 0 is dropped;
 *   - the tenant's dial code followed by anything other than exactly nsnLength() digits → refused, with a message;
 *   - another country's number → kept as typed.
 * An entry the converter cannot turn into a number is refused, never stored as raw digits.
 *
 * ── READ ERRORS ───────────────────────────────────────────────────────────
 *
 * listedId() and anyActive() throw when the list cannot be read (a missing table, a corrupt store). Callers fail towards
 * fewer messages and never towards a silent drop (docs/76 §X.5); this class never decides that for them.
 *
 * No phone is ever written to a log by this class. PHP 7.4 compatible.
 */
final class NoAiList
{
    public const REASON_MAX = 200;

    private \PDO $pdo;
    private array $config;
    private ?string $dataDir;

    public function __construct(\PDO $pdo, array $config = [], ?string $dataDir = null)
    {
        $this->pdo = $pdo;
        $this->config = $config;
        $this->dataDir = $dataDir;
    }

    /**
     * The list's converter. ['phone' => international digits or null, 'error' => a message for staff or null].
     */
    public static function convert(string $raw, \TenantProfile $tenant): array
    {
        if (trim($raw) === '') return ['phone' => null, 'error' => 'Type the phone number.'];
        if (!class_exists('PhoneNumber')) require_once __DIR__ . '/PhoneNumber.php';
        $intl = \PhoneNumber::international($raw, $tenant);
        if ($intl === null) {
            return ['phone' => null, 'error' => 'That is not a phone number the list can use. Type it with the country code, or as it is dialled locally.'];
        }
        $digits = ltrim($intl, '+');
        $dial = $tenant->dialCode();
        $nsn = $tenant->nsnLength();
        if ($dial !== '' && strpos($digits, $dial) === 0) {
            $rest = substr($digits, strlen($dial));
            if (strlen($rest) === $nsn + 1 && $rest[0] === '0') $rest = substr($rest, 1);   // the trunk 0 after the country code
            if (strlen($rest) !== $nsn || $rest[0] === '0') {
                return ['phone' => null, 'error' => "A number with the country code {$dial} has {$nsn} digits after it. Check the number and type it again."];
            }
            $digits = $dial . $rest;
        }
        return ['phone' => $digits, 'error' => null];
    }

    /** The converter with this install's tenant (TenantProfile::current with the data folder). */
    public function convertRaw(string $raw): array
    {
        if (!class_exists('TenantProfile')) require_once __DIR__ . '/TenantProfile.php';
        try {
            $tenant = \TenantProfile::current($this->config, $this->dataDir);
        } catch (\Throwable $e) {
            return ['phone' => null, 'error' => 'The country of this install could not be read, so no number can be added.'];
        }
        return self::convert($raw, $tenant);
    }

    /**
     * The active row id for a phone already in the list's form (the digits of what the webhook sees), or null.
     * Anything that is not a digit is removed first. Throws when the list cannot be read.
     */
    public function listedId(string $phone): ?int
    {
        $digits = (string)preg_replace('/\D+/', '', $phone);
        if ($digits === '') return null;
        $st = $this->pdo->prepare('SELECT id FROM wa_no_ai WHERE phone = ? AND active = 1');
        if ($st === false) throw new \RuntimeException('the assistant-off list could not be read');
        $st->execute([$digits]);
        $id = $st->fetchColumn();
        return $id === false || $id === null ? null : (int)$id;
    }

    /** True when the list holds any active row. Throws when the list cannot be read. */
    public function anyActive(): bool
    {
        $st = $this->pdo->query('SELECT 1 FROM wa_no_ai WHERE active = 1 LIMIT 1');
        if ($st === false) throw new \RuntimeException('the assistant-off list could not be read');
        return $st->fetchColumn() !== false;
    }

    /** Every active phone, as a set (phone => true). Throws when the list cannot be read. */
    public function activePhones(): array
    {
        $st = $this->pdo->query('SELECT phone FROM wa_no_ai WHERE active = 1');
        if ($st === false) throw new \RuntimeException('the assistant-off list could not be read');
        $out = [];
        foreach ($st->fetchAll(\PDO::FETCH_COLUMN) as $p) $out[(string)$p] = true;
        return $out;
    }

    /**
     * Add a number. ['ok' => bool, 'id' => int, 'phone' => digits, 'already' => bool, 'error' => message].
     * A number already on the list is not added twice: its row is returned with 'already' => true.
     */
    public function add(string $raw, string $reason, string $by): array
    {
        $by = trim($by);
        if ($by === '') return ['ok' => false, 'error' => 'Who is adding the number is not known.'];
        $reason = trim($reason);
        if ($this->length($reason) > self::REASON_MAX) {
            return ['ok' => false, 'error' => 'The reason is longer than ' . self::REASON_MAX . ' characters.'];
        }
        $conv = $this->convertRaw($raw);
        if ($conv['phone'] === null) return ['ok' => false, 'error' => (string)$conv['error']];
        $phone = (string)$conv['phone'];
        $have = $this->listedId($phone);
        if ($have !== null) return ['ok' => true, 'id' => $have, 'phone' => $phone, 'already' => true, 'error' => null];
        try {
            $st = $this->pdo->prepare('INSERT INTO wa_no_ai (phone, reason, added_by) VALUES (?, ?, ?)');
            $st->execute([$phone, $reason === '' ? null : $reason, $by]);
            return ['ok' => true, 'id' => (int)$this->pdo->lastInsertId(), 'phone' => $phone, 'already' => false, 'error' => null];
        } catch (\PDOException $e) {
            $have = $this->listedId($phone);     // another request added it first
            if ($have !== null) return ['ok' => true, 'id' => $have, 'phone' => $phone, 'already' => true, 'error' => null];
            throw $e;
        }
    }

    /** Lift an active row by id. True when this call lifted it; false when it was not active. */
    public function lift(int $id, string $by): bool
    {
        $by = trim($by);
        if ($id <= 0 || $by === '') return false;
        $st = $this->pdo->prepare("UPDATE wa_no_ai SET active = 0, lifted_by = ?, lifted_at = datetime('now') WHERE id = ? AND active = 1");
        $st->execute([$by, $id]);
        return $st->rowCount() === 1;
    }

    /** One row by id, or null. */
    public function row(int $id): ?array
    {
        $st = $this->pdo->prepare('SELECT * FROM wa_no_ai WHERE id = ?');
        $st->execute([$id]);
        $r = $st->fetch(\PDO::FETCH_ASSOC);
        return is_array($r) ? $r : null;
    }

    /** The rows for the screen: active first, then the history, newest first. */
    public function rows(int $limit = 300): array
    {
        $limit = max(1, min(1000, $limit));
        $st = $this->pdo->query("SELECT * FROM wa_no_ai ORDER BY active DESC, id DESC LIMIT {$limit}");
        return $st === false ? [] : $st->fetchAll(\PDO::FETCH_ASSOC);
    }

    private function length(string $s): int
    {
        return function_exists('mb_strlen') ? (int)mb_strlen($s, 'UTF-8') : strlen($s);
    }
}
