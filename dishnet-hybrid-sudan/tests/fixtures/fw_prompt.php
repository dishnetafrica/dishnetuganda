<?php
declare(strict_types=1);
/**
 * TEST ONLY — 5.18.109 (root docs/80 §FW.3.6): Part FW's two declared replacements in the prompt. On Uganda (the profile the
 * configuration selects) channelRules('sales') names the Regulatory Fee in place of "a regulatory or UCC charge", and its TAX
 * rule defers to a stated fact; South Sudan keeps every byte. A test that compares a Uganda sales-channel prompt with an older
 * brain's applies exactly these two to the older prompt, and requires each to occur exactly once there and nowhere else
 * (QP04, QF31b, test_sales_numbers G; the deploy script's persona check declares the same two).
 */

const FW_PROMPT_REPLACEMENTS = [
    ['a regulatory or UCC charge, a delivery fee', 'the Regulatory Fee, a delivery fee'],
    ['Never assume the prices you hold are tax-inclusive, and never assume they are tax-exclusive — those two wrong guesses '
        . 'cost the customer and DishNet the same amount in opposite directions. ',
     'Where the PRICES fact or your approved knowledge says the listed prices are inclusive of all taxes, say so when asked, '
        . 'and never add a tax on top of them. Where neither says so, do not guess either way — a wrong guess costs the '
        . 'customer or DishNet the same amount in opposite directions. '],
];

/** $p with both replacements applied; $counts receives each one's occurrences in $p, in order. */
function fw_prompt_apply(string $p, ?array &$counts = null): string
{
    $counts = [];
    foreach (FW_PROMPT_REPLACEMENTS as [$old, $new]) {
        $counts[] = substr_count($p, $old);
        $p = str_replace($old, $new, $p);
    }
    return $p;
}
