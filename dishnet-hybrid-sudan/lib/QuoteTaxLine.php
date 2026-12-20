<?php
/**
 * QuoteTaxLine — what every Uganda quotation says about tax (5.18.49, docs/42 §9).
 *
 * The operator, 27 Sep 2026, asked which was right for plans and accessories — the quotation's "No VAT is charged on
 * this quotation" or the assistant's "prices include VAT" — and answered: "we are giving quote including all the
 * taxes", and, for the WhatsApp quotation summary, "we are providing quote including UCC and URA charges". Then chose
 * the sentence below for every quotation, with or without a kit:
 *
 *   - the WhatsApp quotation summary, under the Total, from both builders: the quote.add webhook (a quote made in
 *     uCRM) and QuotationService::buildProformaMessage (the app and KYC quotes);
 *   - clause 2 of the Uganda quotation PDF (ucrm_pdf_templates/quotation_uganda), which staff load in uCRM;
 *   - the assistant's price fact (ai_fact_prices), which the operator sets with tools/set_config.php.
 *
 * 5.18.109 (root docs/80 §FW.3.1, FW-O7): the owner, 18 Dec: "if possible lets remove ucc and ura charnges are included
 * design some better wording", then "make is simple wording try to not metioned clearly"; the sentence below was approved
 * as written on 19 Dec. It names no tax office. The assistant's price fact is now Part FW's own sentence (KitTaxNote::
 * DEFAULT_NOTE, written into ai_fact_prices by scripts/fw-wording.sh), not this one; LEGACY keeps every earlier form, which
 * FollowUpPolicy::threadText strips from our own outbound rows.
 *
 * A reply that quotes a kit price keeps its own line (KitTaxNote, 5.18.48). The sentence names no amount and no rate:
 * prices come from uCRM only.
 *
 * Uganda only (TenantProfile). South Sudan's quotation messages are unchanged, byte for byte.
 */
final class QuoteTaxLine
{
    /**
     * The operator's wording, 27 Sep 2026 (docs/42 §9).
     * 5.18.107 (root docs/76 §O, O7, 25 Nov): without its closing sentence, "Nothing is added on top." — transport is
     * charged extra. The repository's uCRM template keeps its clause 2: the owner edits that one in uCRM.
     * 5.18.109 (root docs/80 §FW.3.1, FW-O7): the sentence approved on 19 Dec (38 bytes, sha256 prefix 2811e092abdf).
     */
    public const TEXT = 'All prices are inclusive of all taxes.';

    /**
     * 5.18.109 (root docs/80 §FW.3.1): every earlier form of TEXT, as sent to customers — 3767406's (79 bytes, 0c7bae58753c)
     * and the 27 Sep form (104 bytes, 1f5ad044cdfc). Never printed; read only by FollowUpPolicy::threadText's strip.
     */
    public const LEGACY = [
        'All prices include all taxes — URA taxes and UCC charges are already in them.',
        'All prices include all taxes — URA taxes and UCC charges are already in them. Nothing is added on top.',
    ];

    /** Whether this install's quotations carry the line: Uganda's. Never throws; anything unclear is "no". */
    public static function applies(array $config, ?string $dataDir = null): bool
    {
        try {
            if (!class_exists('TenantProfile')) require_once __DIR__ . '/TenantProfile.php';
            return TenantProfile::current($config, ($dataDir !== null && $dataDir !== '') ? $dataDir : null)->id() === 'uganda';
        } catch (\Throwable $e) {
            return false;
        }
    }
}
