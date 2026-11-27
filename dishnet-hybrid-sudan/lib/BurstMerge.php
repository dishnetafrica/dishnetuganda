<?php
declare(strict_types=1);

/**
 * BurstMerge — 5.18.107 (root docs/76 §W.1): one reply to a burst of typed messages, Uganda only.
 *
 * A customer who sends two messages a few seconds apart got two turns, each answering the newest message again. The
 * newest typed message of a conversation now owns the burst: it gathers the older ones still waiting, and the model is
 * asked once. AiReplyWorker runs the three steps; this class holds the mark, the settings and the queries.
 *
 *   The mark   `superseded by #<id>` in events.error, added after any note already there (` · `), so F20's note stays
 *              at the front. Read by parsing every `superseded by #(\d+)` as an integer — never LIKE, instr or a prefix
 *              test, which would let #1 match #12. Neither the end of the string nor ` · ` ends it: releaseStale can
 *              append ` [stale lock released]` after a mark.
 *   Step 1     the handler re-reads its own row; a mark naming another event means a newer handler has its text.
 *   Step 2     (switch on) an older message steps aside for a newer typed one of the same conversation that has not
 *              run yet (pending or processing, unmarked, within the window), and marks its own row.
 *   Step 3     (claim: switch on) the newest message marks every older typed one still waiting as done; (collect:
 *              whenever the Uganda gate holds) it gathers every typed event whose mark names one already in its set.
 *
 * The switch gates only the writes (the mark and the claim): a message marked while it was on is still gathered after it
 * is turned off. Each query runs through run(), the one method a test overrides to make a read or write fail — every
 * failure propagates to WorkerBase as a counted failure, never swallowed. Writes only events.error, status,
 * processed_at and the lock columns; logs nothing. PHP 7.4.
 */
class BurstMerge
{
    const MARK      = 'superseded by #';
    const SEPARATOR = ' · ';
    /** The older texts' shared budget, in characters; the handler's own message is never cut. */
    const BUDGET    = 1500;

    const SWITCH_KEY     = 'ai_burst_merge_enabled';
    const WINDOW_KEY     = 'ai_burst_merge_window_minutes';
    const WINDOW_DEFAULT = 15;
    const WINDOW_MIN     = 1;
    const WINDOW_MAX     = 60;

    /** @var \PDO */
    protected $pdo;

    public function __construct(\PDO $pdo)
    {
        $this->pdo = $pdo;
    }

    // ── the mark and the settings ──────────────────────────────────────────────────────────────────────────────

    /**
     * Every event id a row's error names in a mark, as integers, first seen first. The digits are taken up to the first
     * character that is not a digit, whatever follows (` · `, ` [stale lock released]`, the end).
     *
     * @return int[]
     */
    public static function marks(?string $error): array
    {
        if ($error === null || $error === '') return [];
        if (!preg_match_all('/superseded by #(\d+)/', $error, $m)) return [];
        $out = [];
        foreach ($m[1] as $d) {
            $id = (int)$d;
            if ($id > 0 && !in_array($id, $out, true)) $out[] = $id;
        }
        return $out;
    }

    /** ai_burst_merge_enabled: 1, true, on or yes. Off by default. */
    public static function on(array $config): bool
    {
        $v = $config[self::SWITCH_KEY] ?? null;
        if (is_bool($v)) return $v;
        if (is_int($v)) return $v === 1;
        return is_string($v) && in_array(strtolower(trim($v)), ['1', 'true', 'on', 'yes'], true);
    }

    /** ai_burst_merge_window_minutes: a whole number within 1–60, else 15. */
    public static function window(array $config): int
    {
        $v = $config[self::WINDOW_KEY] ?? null;
        if (is_int($v)) $n = $v;
        elseif (is_string($v) && preg_match('/^\s*\d{1,3}\s*$/', $v)) $n = (int)trim($v);
        else return self::WINDOW_DEFAULT;
        return ($n >= self::WINDOW_MIN && $n <= self::WINDOW_MAX) ? $n : self::WINDOW_DEFAULT;
    }

    /** A stored UTC stamp moved by $seconds, in the events table's form; '' when the stamp cannot be read. */
    public static function shift(string $stamp, int $seconds): string
    {
        if (!class_exists('UtcClock')) require_once __DIR__ . '/UtcClock.php';
        $t = \UtcClock::parse($stamp);
        return $t > 0 ? gmdate('Y-m-d H:i:s', $t + $seconds) : '';
    }

    // ── the queries, each through run() ─────────────────────────────────────────────────────────────────────────

    /** Step 1: the handler's own row, read again now — the batch's copy may be stale. */
    public function ownError(int $eventId): ?string
    {
        $row = $this->run('reread', 'SELECT error FROM events WHERE id = ?', [$eventId])->fetch(\PDO::FETCH_ASSOC);
        return ($row && $row['error'] !== null) ? (string)$row['error'] : null;
    }

    /**
     * Step 2: the newer typed ai.reply events of the conversation that have not run yet, created no later than $until —
     * each with its own status and error, read in the same query. The caller keeps the unmarked, non-voice ones.
     *
     * @return array<int,array<string,mixed>>
     */
    public function newer(int $convId, int $eventId, string $until): array
    {
        return $this->run('search', "SELECT id, status, error, payload, created_at FROM events
                                      WHERE event_type = 'ai.reply' AND entity_type = 'conversation' AND entity_id = ?
                                        AND id > ? AND created_by = 'evo_webhook' AND status IN ('pending', 'processing')
                                        AND created_at <= ?
                                      ORDER BY id", [$convId, $eventId, $until])->fetchAll(\PDO::FETCH_ASSOC);
    }

    /** Step 2: the handler's own row steps aside for $newerId — the mark added after any note already there. */
    public function markAside(int $eventId, int $newerId): void
    {
        $mk = self::MARK . $newerId;
        $this->run('mark', "UPDATE events SET error = CASE WHEN error IS NULL OR error = '' THEN ? ELSE error || ? || ? END
                             WHERE id = ?", [$mk, self::SEPARATOR, $mk, $eventId]);
    }

    /**
     * Step 3, the claim's candidates: the older typed ai.reply events of the conversation still waiting — pending,
     * processing, or failed with attempts left — created no earlier than $since. The caller keeps the claimable ones.
     *
     * @return array<int,array<string,mixed>>
     */
    public function older(int $convId, int $eventId, string $since): array
    {
        return $this->run('candidates', "SELECT id, status, error, payload, created_at FROM events
                                          WHERE event_type = 'ai.reply' AND entity_type = 'conversation' AND entity_id = ?
                                            AND id < ? AND created_by = 'evo_webhook' AND created_at >= ?
                                            AND (status IN ('pending', 'processing') OR (status = 'failed' AND attempts < max_attempts))
                                          ORDER BY id", [$convId, $eventId, $since])->fetchAll(\PDO::FETCH_ASSOC);
    }

    /**
     * Step 3, the claim: one conditional UPDATE marks each of $ids done with the mark naming $ownerId, where it is still
     * waiting and still unmarked. The number of rows it took.
     *
     * @param int[] $ids
     */
    public function claim(array $ids, int $ownerId): int
    {
        $ids = array_values(array_unique(array_map('intval', $ids)));
        if ($ids === []) return 0;
        $mk = self::MARK . $ownerId;
        $in = implode(',', array_fill(0, count($ids), '?'));
        return $this->run('claim', "UPDATE events
                                       SET status = 'done',
                                           error = CASE WHEN error IS NULL OR error = '' THEN ? ELSE error || ? || ? END,
                                           processed_at = datetime('now'), locked_by = NULL, locked_at = NULL
                                     WHERE id IN ({$in}) AND event_type = 'ai.reply'
                                       AND (status IN ('pending', 'processing') OR (status = 'failed' AND attempts < max_attempts))
                                       AND (error IS NULL OR instr(error, ?) = 0)",
                          array_merge([$mk, self::SEPARATOR, $mk], $ids, [self::MARK]))->rowCount();
    }

    /**
     * Step 3, the collection: every typed ai.reply event of the conversation, other than the seed, whose error carries a
     * mark — whatever its status. The caller follows the marks from the seed.
     *
     * @return array<int,array<string,mixed>>
     */
    public function marked(int $convId, int $eventId): array
    {
        return $this->run('collect', "SELECT id, status, error, payload, created_at FROM events
                                       WHERE event_type = 'ai.reply' AND entity_type = 'conversation' AND entity_id = ?
                                         AND id <> ? AND created_by = 'evo_webhook' AND instr(error, ?) > 0
                                       ORDER BY id", [$convId, $eventId, self::MARK])->fetchAll(\PDO::FETCH_ASSOC);
    }

    /** The one place a query runs: PDO throws on any error, and nothing here catches it. */
    protected function run(string $what, string $sql, array $args): \PDOStatement
    {
        $st = $this->pdo->prepare($sql);
        $st->execute($args);
        return $st;
    }
}
