<?php
declare(strict_types=1);

/**
 * BalanceSign — which way round uCRM's accountBalance is. 5.18.110 (root docs/82 §AC.16, F-AC1).
 *
 * On this business's uCRM a NEGATIVE accountBalance is what the customer owes, and a POSITIVE one is a credit in their
 * favour. Read, not assumed: on 26 Sep 2026 a client with one unpaid invoice and no payment read accountBalance
 * negative and equal in size to that invoice, and accountOutstanding the same amount, positive (root docs/37 §B and
 * §I). The retailer wallets and the phantom-revenue warnings already read it this way.
 *
 * The one rule. A reader that turns the signed balance into words or flags asks here and never compares it itself:
 * DishNetTools::getAccount()'s owes and in_credit, the prompt's ACCOUNT block, CustomerDataTools' get_my_balance state,
 * the older WhatsApp path's fixed balance answer and the staff Inbox header. Until now all five read positive as owed.
 * The thresholds are the ones they already used — more than a cent either way; a cent or less is clear — so only the
 * direction changed.
 *
 * Pure: no I/O, no configuration. PHP 7.4 compatible. Tested by tests/test_balance_sign.php.
 */
final class BalanceSign
{
    /** A cent or less either side of zero is clear: the readers' own threshold, kept. */
    public const EPSILON = 0.01;

    public const OWES      = 'owes';
    public const IN_CREDIT = 'in_credit';
    public const CLEAR     = 'clear';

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

    /** OWES, IN_CREDIT or CLEAR. */
    public static function state(float $accountBalance): string
    {
        if (self::owes($accountBalance)) return self::OWES;
        if (self::inCredit($accountBalance)) return self::IN_CREDIT;
        return self::CLEAR;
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
