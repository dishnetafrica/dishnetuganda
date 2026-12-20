<?php
declare(strict_types=1);
/*
 * Weakened copies for section PH of tests/test_quote_followup.php — 5.18.109's Part H (root docs/81 §C, §R). M1: migration
 * 093. One anchored edit per copy, each anchor found exactly once. Appended to $M by the runner. TEST ONLY.
 */
$M = array_merge($M, [
    ['label' => 'MPH1 093 without the phone\'s erase-only trigger',
     'edits' => [['migrations/093_price_hi_lead_ask.sql', "CREATE TRIGGER IF NOT EXISTS wph_phone_erase_only BEFORE UPDATE OF phone ON wa_price_hi WHEN NEW.phone IS NOT NULL\nBEGIN SELECT RAISE(ABORT, 'wa_price_hi: a phone may only be erased'); END;\n", '']],
     'sections' => 'PH', 'cases' => 'PH0[12]'],
    ['label' => 'MPH2 093 with the anchor not unique (one reply could get two rows)',
     'edits' => [['migrations/093_price_hi_lead_ask.sql', 'CREATE UNIQUE INDEX IF NOT EXISTS idx_wph_anchor', 'CREATE INDEX IF NOT EXISTS idx_wph_anchor']],
     'sections' => 'PH', 'cases' => 'PH01', 'pattern' => '/PH01 a second row/'],
    ['label' => 'MPH3 093 with any outcome accepted',
     'edits' => [['migrations/093_price_hi_lead_ask.sql', "    CHECK (outcome IS NULL OR outcome IN ('claimed', 'sent', 'skipped', 'failed', 'uncertain')),\n", '']],
     'sections' => 'PH', 'cases' => 'PH01', 'pattern' => '/PH01 an outcome outside/'],
    ['label' => 'MPH4 093 with a reason of any text',
     'edits' => [['migrations/093_price_hi_lead_ask.sql', " AND reason NOT GLOB '*[^a-z0-9_:]*'", '']],
     'sections' => 'PH', 'cases' => 'PH01', 'pattern' => '/PH01 an outcome outside/'],
    ['label' => 'MPH5 093 with a due time allowed before the anchor',
     'edits' => [['migrations/093_price_hi_lead_ask.sql', "    CHECK (due_at >= anchor_at),\n", '']],
     'sections' => 'PH', 'cases' => 'PH01', 'pattern' => '/PH01 a due time before/'],
    ['label' => 'MPH6 093 without Part N\'s column',
     'edits' => [['migrations/093_price_hi_lead_ask.sql', "ALTER TABLE wa_conversations ADD COLUMN lead_ask_at TEXT;\n", '']],
     'sections' => 'PH', 'cases' => 'PH0[23]'],
    ['label' => 'MPH7 093\'s self-check expecting one object fewer (a short count still recorded)',
     'edits' => [['migrations/093_price_hi_lead_ask.sql', "SELECT '093_price_hi_lead_ask.sql', 6,", "SELECT '093_price_hi_lead_ask.sql', 5,"],
                 ['migrations/093_price_hi_lead_ask.sql', "     WHERE name IN ('wa_price_hi', 'idx_wph_anchor', 'idx_wph_due', 'idx_wph_conv', 'wph_phone_erase_only'))", "     WHERE name IN ('wa_price_hi', 'idx_wph_anchor', 'idx_wph_due', 'idx_wph_conv'))"]],
     'sections' => 'PH', 'cases' => 'PH02', 'pattern' => '/PH02 the self-check/'],
]);
