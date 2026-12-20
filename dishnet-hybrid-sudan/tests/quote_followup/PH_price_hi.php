<?php
declare(strict_types=1);
/**
 * Section PH of tests/test_quote_followup.php — 5.18.109's Part H, one "Hi" after a reply that gave prices (root docs/81
 * §C, §R). M1 holds the record, migration 093: wa_price_hi and wa_conversations.lead_ask_at (Part N's mark, in the same
 * migration). Later milestones add the worker, the pass and the settings. TEST ONLY.
 *
 * Every person and number is fictitious: the customers are 2567000119xx.
 */

$QF_SECTIONS['PH'] = ['title' => 'Part H: one "Hi" after a reply that gave prices (root docs/81 §C)', 'run' => function (QfCtx $ctx) {
    $row = function (int $conv, array $o = []): array {
        return $o + ['conversation_id' => $conv, 'channel' => 'sales', 'phone' => '256700011901', 'inbound_message_id' => 11,
                     'anchor_message_id' => 12, 'anchor_at' => '2026-12-19 08:00:00', 'due_at' => '2026-12-19 08:04:00'];
    };
    $ins = function (\PDO $p, array $r): string {
        $cols = array_keys($r);
        try {
            $st = $p->prepare('INSERT INTO wa_price_hi (' . implode(', ', $cols) . ') VALUES (' . implode(', ', array_fill(0, count($cols), '?')) . ')');
            $st->execute(array_values($r));
            return 'ok';
        } catch (\PDOException $e) { return 'refused'; }
    };
    $exec = function (\PDO $p, string $sql): string { try { $p->exec($sql); return 'ok'; } catch (\PDOException $e) { return 'refused'; } };

    $ctx->run('PH01 the record: one row per priced reply; a phone may only be erased; an outcome, a reason and the times are checked', function () use ($ctx, $row, $ins, $exec) {
        $b = $ctx->book(QF_UG, 'ph01'); $p = $b['pdo'];
        $conv = qf_conv($p, '256700011901', 'sales');
        $ctx->eq($ins($p, $row($conv)), 'ok', 'PH01 control: a priced reply\'s row is written');
        $ctx->eq([$ins($p, $row($conv)), $ins($p, $row($conv, ['anchor_message_id' => 13]))], ['refused', 'ok'],
                 'PH01 a second row for the same reply is refused; another reply gets its own');
        $ctx->eq([$exec($p, "UPDATE wa_price_hi SET phone = '256700011999' WHERE anchor_message_id = 12"),
                  $exec($p, "UPDATE wa_price_hi SET phone = NULL WHERE anchor_message_id = 12"),
                  (int)$p->query('SELECT COUNT(*) FROM wa_price_hi WHERE phone IS NULL')->fetchColumn()],
                 ['refused', 'ok', 1], 'PH01 a phone is never changed; it may only be erased (blanked to NULL), as the ledger\'s are');
        $ctx->eq([$exec($p, "UPDATE wa_price_hi SET outcome = 'done' WHERE anchor_message_id = 13"),
                  $exec($p, "UPDATE wa_price_hi SET outcome = 'skipped', reason = 'the customer wrote back' WHERE anchor_message_id = 13"),
                  $exec($p, "UPDATE wa_price_hi SET outcome = 'skipped', reason = 'superseded' WHERE anchor_message_id = 13")],
                 ['refused', 'refused', 'ok'], 'PH01 an outcome outside the five is refused; a reason is a fixed code, never text');
        $okO = [];
        foreach (['claimed', 'sent', 'failed', 'uncertain'] as $i => $o) {
            $ins($p, $row($conv, ['anchor_message_id' => 20 + $i]));
            $okO[] = $exec($p, "UPDATE wa_price_hi SET outcome = '{$o}' WHERE anchor_message_id = " . (20 + $i));
        }
        $ctx->eq($okO, ['ok', 'ok', 'ok', 'ok'], 'PH01 control: claimed, sent, failed and uncertain are each accepted');
        $ctx->eq([$ins($p, $row($conv, ['anchor_message_id' => 30, 'due_at' => '2026-12-19 07:59:00'])),
                  $ins($p, $row($conv, ['anchor_message_id' => 31, 'phone' => '0700011901'])),
                  $ins($p, $row($conv, ['anchor_message_id' => 32, 'channel' => ' '])),
                  $ins($p, $row($conv, ['anchor_message_id' => 33, 'inbound_message_id' => 0])),
                  $ins($p, $row($conv, ['anchor_message_id' => 34, 'phone' => null]))],
                 ['refused', 'refused', 'refused', 'refused', 'ok'],
                 'PH01 a due time before the anchor, a national-form phone, a blank channel and a missing inbound row are refused; an erased phone is accepted');
    });

    $ctx->run('PH02 migration 093 verifies itself: its _schema_checks row reads 6 of 6, and the runner recorded it', function () use ($ctx) {
        $b = $ctx->book(QF_UG, 'ph02'); $p = $b['pdo'];
        $ctx->eq([qf_rows($p, "SELECT migration, expected, found FROM _schema_checks WHERE migration = '093_price_hi_lead_ask.sql'"),
                  (int)$p->query("SELECT COUNT(*) FROM _migrations WHERE filename = '093_price_hi_lead_ask.sql'")->fetchColumn()],
                 [[['migration' => '093_price_hi_lead_ask.sql', 'expected' => 6, 'found' => 6]], 1], 'PH02 the self-check and the runner\'s record');
        $names = array_column(qf_rows($p, "SELECT name FROM sqlite_master WHERE tbl_name = 'wa_price_hi' AND name NOT LIKE 'sqlite_%' ORDER BY name"), 'name');
        $ctx->eq($names, ['idx_wph_anchor', 'idx_wph_conv', 'idx_wph_due', 'wa_price_hi', 'wph_phone_erase_only'], 'PH02 the table, its three indexes and its trigger, and nothing else');
    });

    $ctx->run('PH03 wa_conversations.lead_ask_at: added empty on Uganda and South Sudan alike; nothing in 5.18.108\'s code writes it', function () use ($ctx) {
        $ug = $ctx->book(QF_UG, 'ph03u');
        $ss = $ctx->book(['tenant_profile' => 'south-sudan', 'timezone' => QF_TZ], 'ph03s');
        $col = function (\PDO $p): array { return array_values(array_filter(qf_rows($p, "SELECT name, type, \"notnull\", dflt_value FROM pragma_table_info('wa_conversations')"), function ($r) { return $r['name'] === 'lead_ask_at'; })); };
        $want = [['name' => 'lead_ask_at', 'type' => 'TEXT', 'notnull' => 0, 'dflt_value' => null]];
        $ctx->eq([$col($ug['pdo']), $col($ss['pdo'])], [$want, $want], 'PH03 the column is TEXT, nullable, with no default, on both tenants');
        $conv = qf_conv($ug['pdo'], '256700011903', 'sales');
        $ctx->eq((int)$ug['pdo']->query("SELECT COUNT(*) FROM wa_conversations WHERE lead_ask_at IS NOT NULL")->fetchColumn(), 0,
                 'PH03 a new conversation starts with no mark (conversation ' . $conv . ')');
    });
}];
