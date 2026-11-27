<?php
declare(strict_types=1);
/**
 * Section XW of tests/test_quote_followup.php — 5.18.107's Part X through the real plugin under php -S (SjSandbox): the
 * webhook raising the alert (§X.4), the Inbox toggle with its session token, JSON check and evidence rule (§X.2, X-8),
 * and the AI setup screen's list (§X.2). South Sudan is shown unchanged. TEST ONLY.
 *
 * Every person and number is fictitious: the customers are 2567000109xx; XW05b's two foreign numbers, 6500000951 (+65)
 * and 376000951 (+376), have a 0 straight after the country code, which no subscriber number has (5.18.107, review R1).
 */

/** The page's session token for the list (NOAI_TK in the Inbox, no_ai_token in the setup screen's forms), or ''. */
function nxw_token(string $html): string
{
    if (preg_match('/var NOAI_TK="([0-9a-f]{64})"/', $html, $m)) return $m[1];
    if (preg_match('/name="no_ai_token" value="([0-9a-f]{64})"/', $html, $m)) return $m[1];
    return '';
}

/** A POST to the Inbox toggle as a browser with $who's cookie would send it: $ctype and the raw body. [code, decoded]. */
function nxw_toggle(SjSandbox $s, string $who, $body, string $ctype = 'application/json'): array
{
    $r = $s->http('POST', "{$s->base}?page=api&action=wa_no_ai_toggle", is_string($body) ? $body : json_encode($body),
                  ['Content-Type: ' . $ctype, 'Authorization: Bearer ', 'Accept: application/json'], $s->jars[$who]);
    return [$r[0], $r[2]];
}

/** The toggle's status for a conversation, as the Inbox reads it. [code, data]. */
function nxw_status(SjSandbox $s, string $who, int $conv): array
{
    $r = $s->http('GET', "{$s->base}?page=api&action=wa_no_ai_status&conversation_id={$conv}", null,
                  ['Content-Type: application/json', 'Authorization: Bearer ', 'Accept: application/json'], $s->jars[$who]);
    return [$r[0], $r[2]['data'] ?? $r[2]];
}

/** The AI setup screen's message after a form, 'ok: …' / 'no: …' / 'none: <code>'. */
function nxw_msg(array $r): string
{
    return preg_match('#<div class="wa-msg (wa-good|wa-bad)">(.*?)</div>#s', $r[1], $m)
        ? ($m[1] === 'wa-good' ? 'ok: ' : 'no: ') . html_entity_decode(trim($m[2]), ENT_QUOTES) : 'none: ' . $r[0];
}

$QF_SECTIONS['XW'] = ['title' => 'Part X through the plugin: the webhook\'s alert, the Inbox toggle, the AI setup screen (5.18.107, root docs/76 §X.2, §X.4)', 'run' => function (QfCtx $ctx) {
    require_once dirname(__DIR__) . '/fixtures/staff_jobs_sandbox.php';
    $tree = $ctx->tree();
    foreach (['StoreInterface', 'SqliteStore', 'ConversationService', 'WhatsAppAccess'] as $l) require_once $tree . '/lib/' . $l . '.php';
    $s = SjSandbox::start($ctx->root, ['tenant_profile' => 'uganda', 'timezone' => QF_TZ], 'nxw');
    try {
        $pw = 'sj-password-1';
        foreach (['admin', 'admin2', 'admin3', 'admin4'] as $who) {
            $s->staff($who, ['name' => 'Sandbox ' . ucfirst($who), 'email' => $who . '@example.test', 'role' => 'admin', 'is_admin' => true]);
        }
        $s->staff('seller', ['name' => 'Sandbox Seller', 'email' => 'seller@example.test', 'role' => 'sales', 'phone' => '0700000301']);
        foreach (['admin', 'admin2', 'admin3', 'admin4', 'seller'] as $who) $s->login($who, $who . '@example.test', $pw);
        $pdo = $s->store()->getPdo();
        $cs = new ConversationService($s->data, $pdo);
        $rows = function () use ($pdo): array { return $pdo->query('SELECT id, phone, active FROM wa_no_ai ORDER BY id')->fetchAll(\PDO::FETCH_ASSOC); };

        // the conversations: one whose number the webhook has seen; a website chat; an @lid chat the sync keyed by its
        // digits (evo_jid empty) and one the manual load wrote evo_jid for; one never seen writing in
        $seen = '256700010951';
        $s->evoInbound($seen, 'Hello, is the kit in stock? (test)', 'sj-sales');
        $cSeen = (int)($pdo->query("SELECT id FROM wa_conversations WHERE phone = '{$seen}'")->fetchColumn() ?: 0);
        $cWeb = (int)$cs->ensureConversation('web:nx' . bin2hex(random_bytes(4)), 'web')['id'];
        $cLid = (int)$cs->ensureConversation('1234567890123', 'sales')['id'];
        $cLidJ = (int)$cs->ensureConversation('1234567890124', 'support')['id'];
        $pdo->prepare('UPDATE wa_conversations SET evo_jid = ? WHERE id = ?')->execute(['1234567890124@lid', $cLidJ]);
        $cNew = (int)$cs->ensureConversation('256700010953', 'sales')['id'];
        $ev = (int)$pdo->query("SELECT COUNT(*) FROM events WHERE event_type = 'ai.reply' AND json_extract(payload, '$.customer_phone') = '{$seen}'")->fetchColumn();
        $ctx->eq([$cSeen > 0, $ev], [true, 1], 'XW00 control: the real webhook stored the conversation and queued an ai.reply naming its number');

        // ------------------------------------------------------------ the Inbox
        $inbox = $s->page('admin', 'page=dashboard&tab=wa_inbox');
        $tok = nxw_token($inbox);
        $ctx->t(strlen($tok) === 64 && strpos($inbox, 'id="waiNoAi"') !== false, 'XW01 the Inbox prints the session\'s own token and draws the toggle (Uganda)');
        $st = [nxw_status($s, 'admin', $cSeen), nxw_status($s, 'admin', $cWeb), nxw_status($s, 'admin', $cLid), nxw_status($s, 'admin', $cLidJ), nxw_status($s, 'admin', $cNew)];
        $ctx->eq(array_map(function ($x) { return [$x[0], $x[1]['off'] ?? null, $x[1]['can_turn_off'] ?? null]; }, $st),
                 [[200, false, true], [200, false, false], [200, false, false], [200, false, false], [200, false, false]],
                 'XW02 the status: the webhook-seen chat may be turned off; the website chat, both @lid chats and the never-seen chat may not');

        // forged requests: none changes anything
        preg_match('/name="_csrf" value="([^"]+)"/', $s->page('admin', 'page=dashboard&tab=retailers'), $cm);
        $csrf = html_entity_decode($cm[1] ?? '', ENT_QUOTES);
        $tok2 = nxw_token($s->page('admin2', 'page=dashboard&tab=wa_inbox'));
        $forged = [
            'today\'s csrfToken() and no session token' => nxw_toggle($s, 'admin', ['conversation_id' => $cSeen, 'off' => true, '_csrf' => $csrf]),
            'today\'s csrfToken() as the token'         => nxw_toggle($s, 'admin', ['conversation_id' => $cSeen, 'off' => true, 'no_ai_token' => $csrf]),
            'a wrong token'                              => nxw_toggle($s, 'admin', ['conversation_id' => $cSeen, 'off' => true, 'no_ai_token' => str_repeat('a', 64)]),
            'another session\'s token'                   => nxw_toggle($s, 'admin', ['conversation_id' => $cSeen, 'off' => true, 'no_ai_token' => $tok2]),
            'an empty token'                             => nxw_toggle($s, 'admin', ['conversation_id' => $cSeen, 'off' => true, 'no_ai_token' => '']),
        ];
        $ctx->eq(array_map(function ($r) { return $r[0]; }, $forged), array_fill_keys(array_keys($forged), 403),
                 'XW03 an application/json request with the signed-in cookie is refused without the session\'s own token (csrfToken() is no substitute)');
        $plain = nxw_toggle($s, 'admin', json_encode(['conversation_id' => $cSeen, 'off' => true, 'no_ai_token' => $tok, '_csrf' => $csrf]), 'text/plain');
        $form = nxw_toggle($s, 'admin', json_encode(['conversation_id' => $cSeen, 'off' => true, 'no_ai_token' => $tok]), 'application/x-www-form-urlencoded');
        $ctx->eq([$plain[0], $form[0], $rows()], [415, 415, []],
                 'XW03 another site\'s text/plain or form post carrying the JSON, even with the right token, is refused by the Content-Type check; nothing stored');
        $tok3 = nxw_token($s->page('admin3', 'page=dashboard&tab=retailers'));
        $none = [nxw_toggle($s, 'admin3', ['conversation_id' => $cSeen, 'off' => true, 'no_ai_token' => ''])[0],
                 nxw_toggle($s, 'admin3', ['conversation_id' => $cSeen, 'off' => true])[0]];
        $ctx->eq([$tok3, $none, $rows()], ['', [403, 403], []], 'XW03 a session that holds no token: an empty or missing field is refused, never matched');
        $seller = $s->http('POST', "{$s->base}?page=api&action=wa_no_ai_toggle", json_encode(['conversation_id' => $cSeen, 'off' => true, 'no_ai_token' => $tok]),
                           ['Content-Type: application/json', 'Authorization: Bearer '], $s->jars['seller']);
        $ctx->eq([$seller[0], (string)($seller[2]['message'] ?? ''), $rows()], [403, WhatsAppAccess::denial(), []],
                 'XW03 a user without the sending role is refused by the role rule');

        // the evidence rule, refused on the server too
        $ev3 = [];
        foreach ([$cWeb, $cLid, $cLidJ, $cNew] as $c) $ev3[] = nxw_toggle($s, 'admin', ['conversation_id' => $c, 'off' => true, 'no_ai_token' => $tok])[0];
        $ctx->eq([$ev3, $rows()], [[422, 422, 422, 422], []], 'XW04 the website chat, both @lid chats and the never-seen chat are refused on the server; no row');

        // the real toggle
        $on = nxw_toggle($s, 'admin', ['conversation_id' => $cSeen, 'off' => true, 'no_ai_token' => $tok]);
        $r1 = $rows();
        $ctx->eq([$on[0], $on[1]['data']['phone'] ?? null, count($r1), $r1[0]['phone'] ?? null, (int)($r1[0]['active'] ?? 0), nxw_status($s, 'admin', $cSeen)[1]['off'] ?? null],
                 [200, '+' . $seen, 1, $seen, 1, true], 'XW05 the toggle with the session\'s token: one row in the webhook\'s form, shown back; the status reads off');
        $again = nxw_toggle($s, 'admin', ['conversation_id' => $cSeen, 'off' => true, 'no_ai_token' => $tok]);
        $back = nxw_toggle($s, 'admin', ['conversation_id' => $cSeen, 'off' => false, 'no_ai_token' => $tok]);
        $r2 = $rows();
        $ctx->eq([$again[0], $back[0], count($r2), (int)$r2[0]['active'], nxw_status($s, 'admin', $cSeen)[1]['off'] ?? null],
                 [200, 200, 1, 0, false], 'XW05 a second "off" adds nothing; "Assistant on" lifts the row, which stays in the history');

        // 5.18.107 (root docs/76 §X.1, §X.2; review R1): a foreign chat the webhook has seen. The toggle hands the converter the
        // conversation's digits as an international number: a 10-digit one is stored in the webhook's own digits and reads back
        // off; a 9-digit one, shorter than the converter's international minimum, is refused and nothing is stored — never an
        // unrelated Uganda number. Both fictitious: a 0 straight after the country code, which no subscriber number has.
        $f10 = '6500000951'; $f9 = '376000951';
        $s->evoInbound($f10, 'Hello from abroad (test)', 'sj-sales');
        $s->evoInbound($f9, 'Hello again from abroad (test)', 'sj-sales');
        $c10 = (int)($pdo->query("SELECT id FROM wa_conversations WHERE phone = '{$f10}'")->fetchColumn() ?: 0);
        $c9 = (int)($pdo->query("SELECT id FROM wa_conversations WHERE phone = '{$f9}'")->fetchColumn() ?: 0);
        $st9 = nxw_status($s, 'admin', $c9)[1];
        $ctx->eq([$c10 > 0, $c9 > 0, nxw_status($s, 'admin', $c10)[1]['can_turn_off'] ?? null, $st9['can_turn_off'] ?? null, $st9['why_not'] ?? null],
                 [true, true, true, false, 'The assistant-off list cannot hold this number.'],
                 'XW05b the webhook stored both foreign chats; the status offers the 10-digit one, and not the 9-digit one, saying why');
        $t10 = nxw_toggle($s, 'admin', ['conversation_id' => $c10, 'off' => true, 'no_ai_token' => $tok]);
        $t9 = nxw_toggle($s, 'admin', ['conversation_id' => $c9, 'off' => true, 'no_ai_token' => $tok]);
        $act = array_values(array_filter($rows(), function ($r) { return (int)$r['active'] === 1; }));
        $ctx->eq([$t10[0], $t10[1]['data']['phone'] ?? null, $t9[0], array_column($act, 'phone'), nxw_status($s, 'admin', $c10)[1]['off'] ?? null, nxw_status($s, 'admin', $c9)[1]['off'] ?? null],
                 [200, '+' . $f10, 422, [$f10], true, false],
                 'XW05b the 10-digit number stored in the webhook\'s digits and read back off; the 9-digit one refused, and no Uganda number stored for it');
        nxw_toggle($s, 'admin', ['conversation_id' => $c10, 'off' => false, 'no_ai_token' => $tok]);   // lifted, so XW07's count of active rows holds

        // ------------------------------------------------------------ the AI setup screen
        $qs = 'page=dashboard&tab=wa_ai_setup';
        $page = $s->page('admin3', $qs);   // a session that never rendered the Inbox
        $t3 = nxw_token($page);
        $ctx->t(strlen($t3) === 64 && strpos($page, 'Numbers the assistant never answers') !== false, 'XW06 the AI setup screen draws the list and prints the session\'s token (Uganda)');
        $add = $s->form('admin3', ['wa_action' => 'no_ai_add', 'no_ai_token' => $t3, 'no_ai_phone' => '+256 0700 010 954', 'no_ai_reason' => 'asked (test)'], $qs, $qs);
        $row = $pdo->query("SELECT id, phone, reason, added_by, active FROM wa_no_ai WHERE phone = '256700010954'")->fetch(\PDO::FETCH_ASSOC) ?: [];
        $ctx->eq([nxw_msg($add), $row['reason'] ?? null, $row['added_by'] ?? null, (int)($row['active'] ?? 0)],
                 ['ok: Saved as +256700010954. The assistant will not answer, follow up or send offers to this number.', 'asked (test)', 'Sandbox Admin3', 1],
                 'XW06 added in a session that never opened the Inbox: stored without the trunk 0, and the stored form shown back');
        $before = count($rows());
        $bad = $s->form('admin3', ['wa_action' => 'no_ai_add', 'no_ai_token' => $t3, 'no_ai_phone' => '+256 70001095'], $qs, $qs);
        $ctx->eq([strpos(nxw_msg($bad), 'no: Not added.') === 0, count($rows()) - $before, $before > 0],
                 [true, 0, true], 'XW06 a number the converter refuses is not stored, and the screen says why');
        $lift = $s->form('admin3', ['wa_action' => 'no_ai_lift', 'no_ai_token' => $t3, 'no_ai_id' => (string)($row['id'] ?? 0)], $qs, $qs);
        $ctx->eq([nxw_msg($lift), (int)$pdo->query("SELECT active FROM wa_no_ai WHERE id = " . (int)($row['id'] ?? 0))->fetchColumn()],
                 ['ok: Removed from the list. The assistant answers this number again.', 0], 'XW06 lifted; the row stays');
        $forgedAdd = $s->form('admin3', ['wa_action' => 'no_ai_add', 'no_ai_phone' => '0700010955'], $qs, $qs);
        $forgedWrong = $s->form('admin3', ['wa_action' => 'no_ai_add', 'no_ai_token' => $tok2, 'no_ai_phone' => '0700010955'], $qs, $qs);
        $forgedLift = $s->form('admin3', ['wa_action' => 'no_ai_lift', 'no_ai_token' => '', 'no_ai_id' => '1'], $qs, $qs);
        $fresh = $s->form('admin4', ['wa_action' => 'no_ai_add', 'no_ai_token' => '', 'no_ai_phone' => '0700010955'], 'page=dashboard&tab=retailers', $qs);
        $ctx->eq([nxw_msg($forgedAdd), nxw_msg($forgedWrong), nxw_msg($forgedLift), nxw_msg($fresh),
                  (int)$pdo->query("SELECT COUNT(*) FROM wa_no_ai WHERE phone = '256700010955'")->fetchColumn(),
                  (int)$pdo->query('SELECT COUNT(*) FROM wa_no_ai WHERE active = 1')->fetchColumn()],
                 ['no: Refused: reload this page and try again.', 'no: Refused: reload this page and try again.', 'no: Refused: reload this page and try again.',
                  'no: Refused: reload this page and try again.', 0, 0],
                 'XW07 with today\'s csrfToken() but no token, another session\'s token, an empty one, or in a session that holds none: refused, nothing changed');

        // ------------------------------------------------------------ the webhook raises the alert (X-3)
        $listed = '256700010956';
        $pdo->exec("INSERT INTO wa_no_ai (phone, added_by) VALUES ('{$listed}', 'Test Admin')");
        $lid = (int)$pdo->query("SELECT id FROM wa_no_ai WHERE phone = '{$listed}' AND active = 1")->fetchColumn();
        $post = function (string $number, array $message) use ($s): int {
            $r = $s->http('POST', "{$s->base}?page=evo_webhook", ['event' => 'messages.upsert', 'instance' => 'sj-sales', 'data' => [
                'key' => ['id' => 'NXW-' . bin2hex(random_bytes(5)), 'fromMe' => false, 'remoteJid' => $number . '@s.whatsapp.net'],
                'message' => $message, 'messageTimestamp' => time(), 'pushName' => 'Sandbox Person']],
                ['Content-Type: application/json', 'X-DishNet-Token: ' . $s->evoKey]);
            return $r[0];
        };
        $codes = [$post($listed, ['conversation' => 'Hello (test)']), $post($listed, ['imageMessage' => ['mimetype' => 'image/jpeg']]),
                  $post($listed, ['documentMessage' => ['fileName' => 'x.pdf', 'mimetype' => 'application/pdf']]), $post('256700010957', ['conversation' => 'Hi (test)'])];
        $alerts = $pdo->query("SELECT payload FROM events WHERE event_type = 'wa.no_ai_alert' ORDER BY id")->fetchAll(\PDO::FETCH_COLUMN);
        $pl = array_map(function ($j) { $d = json_decode((string)$j, true) ?: []; ksort($d); return $d; }, $alerts);
        $cL = (int)($pdo->query("SELECT id FROM wa_conversations WHERE phone = '{$listed}'")->fetchColumn() ?: 0);
        $want = ['channel' => 'sales', 'conversation_id' => $cL, 'customer_phone' => $listed, 'no_ai_id' => $lid];
        ksort($want);
        $ctx->eq([$codes, count($pl), $pl[0] ?? null, (int)$pdo->query("SELECT COUNT(*) FROM events WHERE event_type = 'ai.reply' AND json_extract(payload, '$.customer_phone') = '{$listed}'")->fetchColumn()],
                 [[200, 200, 200, 200], 3, $want, 1],
                 'XW08 a text, a captionless photo and a document from the listed number each raise one alert event (its row id in it); the text is still queued for the worker, which holds it; the unlisted number raises none');

        // ------------------------------------------------------------ the log lines (§X.2)
        $bad = [];
        foreach (['includes/api/api_whatsapp.php', 'tabs/engage/wa_ai_setup.php'] as $rel) {
            foreach (preg_grep('/error_log\(\'\[wa_no_ai\]/', explode("\n", (string)file_get_contents($tree . '/' . $rel))) ?: [] as $l) {
                if (preg_match('/phone|_POST|\$_naConv\[/', $l)) $bad[] = $rel . ': ' . trim($l);
            }
        }
        $n = 0;
        foreach (['includes/api/api_whatsapp.php', 'tabs/engage/wa_ai_setup.php'] as $rel) $n += count(preg_grep('/error_log\(\'\[wa_no_ai\]/', explode("\n", (string)file_get_contents($tree . '/' . $rel))) ?: []);
        $ctx->eq([$bad, $n >= 4], [[], true], 'XW09 every list log line names the row and the staff id, never the phone (' . $n . ' lines read)');
    } finally {
        $s->stop();
    }

    // ------------------------------------------------------------ South Sudan unchanged
    $ss = SjSandbox::start($ctx->root, ['tenant_profile' => 'south-sudan', 'timezone' => QF_TZ], 'nxws');
    try {
        $ss->staff('admin', ['name' => 'Sandbox Admin', 'email' => 'admin@example.test', 'role' => 'admin', 'is_admin' => true]);
        $ss->login('admin', 'admin@example.test', 'sj-password-1');
        $inbox = $ss->page('admin', 'page=dashboard&tab=wa_inbox');
        $setup = $ss->page('admin', 'page=dashboard&tab=wa_ai_setup');
        $pdo = $ss->store()->getPdo();
        $pdo->exec("INSERT INTO wa_no_ai (phone, added_by) VALUES ('211912345678', 'Test Admin')");
        $ss->evoInbound('211912345678', 'Hello (test)', 'sj-sales');
        $st = $ss->http('GET', "{$ss->base}?page=api&action=wa_no_ai_status&conversation_id=1", null, ['Content-Type: application/json', 'Authorization: Bearer '], $ss->jars['admin']);
        $ctx->eq([strpos($inbox, 'NOAI_TK') === false && strpos($inbox, 'waiNoAi') === false, strpos($setup, 'Numbers the assistant never answers') === false,
                  $st[0], (int)$pdo->query("SELECT COUNT(*) FROM events WHERE event_type = 'wa.no_ai_alert'")->fetchColumn()],
                 [true, true, 404, 0], 'XW10 South Sudan: no toggle and no token in the Inbox, no list on the setup screen, the API not available, the webhook raises nothing');
    } finally {
        $ss->stop();
    }
}];
