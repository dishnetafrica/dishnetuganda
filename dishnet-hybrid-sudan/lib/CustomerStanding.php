<?php
declare(strict_types=1);
/**
 * CustomerStanding — 5.18.109 (root docs/81 §Z.2, Part U), Uganda only: one standing per turn for an identified customer,
 * read from their uCRM services, never from clientType.
 *
 *   existing    a service at a live status (ExistingCustomer::LIVE_STATUSES: 1 active, 3 suspended)
 *   former      services read, none live, every one at 2 (ended) or 5 (obsolete, a superseded service)
 *   lead        services read and none; uCRM's own lead flag true
 *   registered  services read and none; that flag false or unreadable
 *   other       services read, none live, at least one at another code (prepared, quoted, deferred …)
 *   unknown     the services were not read: a failed or malformed answer, or the accounts number
 *
 * The worker computes it (AiReplyWorker::buildContext, and its recompute after Part E's check); BrainContext carries it
 * as customer.standing; the brain reads it for the posture, the one DATA line and the support number's status words.
 * Nothing here calls uCRM, logs, or reads clientType.
 */
require_once __DIR__ . '/StaffJobsGate.php';
require_once __DIR__ . '/ExistingCustomer.php';

final class CustomerStanding
{
    /** The six values (root docs/81 §Z.2.2's table); BrainContext::STANDINGS is the contract's copy, asserted equal. */
    const VALUES = ['existing', 'former', 'lead', 'registered', 'other', 'unknown'];
    /** The codes a former customer's services may carry: 2 ended, 5 obsolete. */
    const ENDED = [2, 5];

    /** customer_standing_enabled, on Uganda (StaffJobsGate); absent, unreadable or another tenant: off. */
    public static function on(array $config, ?string $dataDir): bool
    {
        if (!filter_var(is_scalar($config['customer_standing_enabled'] ?? null) ? (string)$config['customer_standing_enabled'] : '', FILTER_VALIDATE_BOOLEAN)) {
            return false;
        }
        try {
            return \StaffJobsGate::applies($config, ($dataDir !== null && $dataDir !== '') ? $dataDir : null);
        } catch (\Throwable $e) {
            return false;
        }
    }

    /**
     * uCRM's own lead flag for an identified customer (root docs/81 §G.2 item 2, NL-Y2): `_raw.isLead` from the client
     * record, or `_raw.is_lead` on the index-row fallback. null when neither can be read. Never `is_lead`, which folds in
     * clientType.
     */
    public static function leadFlag($customer): ?bool
    {
        $raw = (is_array($customer) && is_array($customer['_raw'] ?? null)) ? $customer['_raw'] : [];
        if (array_key_exists('isLead', $raw) && $raw['isLead'] !== null) return !empty($raw['isLead']);
        if (array_key_exists('is_lead', $raw) && $raw['is_lead'] !== null && $raw['is_lead'] !== '') return (int)$raw['is_lead'] === 1;
        return null;
    }

    /** The standing for $rows (null: not read) and the lead flag. */
    public static function of(?array $rows, ?bool $lead): string
    {
        if ($rows === null) return 'unknown';
        $other = false;
        foreach ($rows as $r) {
            $s = is_array($r) ? ($r['status'] ?? null) : null;
            if (in_array($s, \ExistingCustomer::LIVE_STATUSES, true)) return 'existing';
            if (!in_array($s, self::ENDED, true)) $other = true;
        }
        if ($rows === []) return $lead === true ? 'lead' : 'registered';
        return $other ? 'other' : 'former';
    }
}
