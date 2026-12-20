<?php
declare(strict_types=1);

/**
 * BalanceSign — which way round uCRM's accountBalance is. 5.18.109 (root docs/82 §AC.16, F-AC1, F-AC11).
 *
 * On this business's uCRM a NEGATIVE accountBalance is what the customer owes, and a POSITIVE one is a credit in their
 * favour. Read, not assumed: on 26 Sep 2026 a client with one unpaid invoice and no payment read accountBalance
 * negative and equal in size to that invoice, and accountOutstanding the same amount, positive (root docs/37 §B and
 * §I). The retailer wallets and the phantom-revenue warnings already read it this way.
 *
 * The one rule. The eight readers F-AC1 fixed, and ShadowCompare, ask here and never compare the signed balance
 * themselves (the readers root docs/82 §AC.16 lists as already right still compare it their own way, unchanged):
 * DishNetTools::getAccount()'s owes, in_credit and balance_state, the prompt's ACCOUNT block, CustomerDataTools'
 * get_my_balance state, the older WhatsApp path's fixed balance answer, the Inbox API's and the support app's
 * balance_state (wa_crm_client_info, wa_customer_360), the collect-payment screen's bal_state, and ShadowCompare's
 * buckets. Until now all of them read positive as owed. The threshold is the one six of them already used
 * (getAccount, the ACCOUNT block, get_my_balance, the WhatsApp answer, the Inbox header and ShadowCompare) — more than
 * a cent either way; a cent or less is clear. The support app's two panels and the collect-payment screen compared with
 * 0, so there a balance within a cent of zero now reads clear as well as the direction changing.
 *
 * UNKNOWN (F-AC11). A balance that was not read — the uCRM read failed, or its answer carried no balance — is UNKNOWN,
 * never CLEAR: a reader passes null to stateOf() and says so. CLEAR is only ever a balance that was read and is within a
 * cent of zero. Until now a failed read was shown as "clear", to staff and on the older auto-reply to customers.
 *
 * Pure: no I/O, no configuration. PHP 7.4 compatible. Tested by tests/test_balance_sign.php.
 */
final class BalanceSign
{
    /** A cent or less either side of zero is clear: the threshold most of the readers already used. */
    public const EPSILON = 0.01;

    public const OWES      = 'owes';
    public const IN_CREDIT = 'in_credit';
    public const CLEAR     = 'clear';
    /** The balance was not read: the read failed, or its answer carried none. Never shown as clear. */
    public const UNKNOWN   = 'unknown';

    /** The customer owes: uCRM's balance is below zero by more than a cent. */
    public static function owes(float $accountBalance): bool
    {
        return $accountBalance < -self::EPSILON;
    }

    /** The customer is in credit: uCRM's balance is above zero by more than a cent. */
    public static function inCredit(float $accountBalance): bool
    {
        return $accountBalance > self::EPSILON;
    }

    /** OWES, IN_CREDIT or CLEAR, for a balance that was read. */
    public static function state(float $accountBalance): string
    {
        if (self::owes($accountBalance)) return self::OWES;
        if (self::inCredit($accountBalance)) return self::IN_CREDIT;
        return self::CLEAR;
    }

    /**
     * UNKNOWN when $accountBalance is null — the read failed, or the field was missing — and state() otherwise. A reader
     * that may not have read the balance asks here, so that a missing value is never taken for zero, and zero for clear.
     */
    public static function stateOf(?float $accountBalance): string
    {
        return $accountBalance === null ? self::UNKNOWN : self::state($accountBalance);
    }

    /** What the customer owes, as a positive amount; 0.0 when they owe nothing. */
    public static function owedAmount(float $accountBalance): float
    {
        return self::owes($accountBalance) ? -$accountBalance : 0.0;
    }

    /** The credit in the customer's favour, as a positive amount; 0.0 when there is none. */
    public static function creditAmount(float $accountBalance): float
    {
        return self::inCredit($accountBalance) ? $accountBalance : 0.0;
    }
}
