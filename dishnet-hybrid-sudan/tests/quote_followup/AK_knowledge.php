<?php
declare(strict_types=1);
/**
 * Section AK — 5.18.107 (root docs/76 §W.5; §L W.5): the AI Knowledge Base screen can be reached again, through the real
 * plugin under php -S: public.php's $_tabFiles without a duplicate key; ai_knowledge (Uganda only) opening
 * tabs/admin/knowledge_base.php for an admin and refused to everyone else; knowledge_base still the Help Guide; the screen's
 * own links; a save and a toggle that succeed redirect (302) and the page's flash box draws the confirmation once; a toggle
 * key that fails the pattern is refused and nothing unescaped reaches the flash box; the menu link for an admin on Uganda
 * only. The design names test_ai_knowledge_tab.php; a section of tests/test_quote_followup.php, as Parts K, Q and W.1 are
 * (recorded). Every name and message is fictitious. TEST ONLY.
 */

const AK_HEAD = 'Knowledge Base — one brain, every channel';
const AK_SELF = '?page=dashboard&tab=ai_knowledge';

/** The keys of the $_tabFiles array literal in $tree's public.php, in order (duplicates kept). */
function ak_tab_keys(string $tree): array
{
    $src = (string)file_get_contents($tree . '/public.php');
    $a = strpos($src, '$_tabFiles = [');
    $b = $a === false ? false : strpos($src, "\n];", $a);
    if ($a === false || $b === false) return [];
    preg_match_all("/^\\s*'([a-z0-9_]+)'\\s*=>/m", substr($src, $a, $b - $a), $m);
    return $m[1];
}

/** The page's flash box (the class and its text), '' when there is none. */
function ak_flash(string $html): string
{
    return preg_match('#<div class="kyc-alert ([a-z]+)">(.*?)</div>#s', $html, $m)
        ? $m[1] . ': ' . trim((string)preg_replace('/\s+/', ' ', html_entity_decode(strip_tags($m[2]), ENT_QUOTES))) : '';
}

/** A knowledge item row, as the book holds it. */
function ak_row(\PDO $pdo, string $key): array
{
    $st = $pdo->prepare('SELECT item_key, status, title, wa_answer, updated_at FROM knowledge_items WHERE item_key = ?');
    $st->execute([$key]);
    return $st->fetch(\PDO::FETCH_ASSOC) ?: [];
}

$QF_SECTIONS['AK'] = ['title' => 'W.5: the AI Knowledge Base screen can be reached again — ai_knowledge on Uganda, admins only, the links, a redirect after a save or a toggle, the menu link (5.18.107, root docs/76 §W.5)', 'run' => function (QfCtx $ctx) {
    require_once dirname(__DIR__) . '/fixtures/staff_jobs_sandbox.php';
    $pw = 'sj-password-1';
    $s = SjSandbox::start($ctx->root, ['tenant_profile' => 'uganda', 'timezone' => QF_TZ, 'currency_code' => 'UGX'], 'ak');
    $ss = SjSandbox::start($ctx->root, ['tenant_profile' => 'south-sudan', 'timezone' => implode('/', ['Africa', 'Juba'])], 'akss');
    try {
        $s->staff('admin', ['name' => 'Sandbox Admin', 'email' => 'admin@example.test', 'role' => 'admin', 'is_admin' => true]);
        $s->staff('seller', ['name' => 'Sandbox Seller', 'email' => 'seller@example.test', 'role' => 'sales', 'phone' => '0700000302']);
        foreach (['admin', 'seller'] as $who) $s->login($who, $who . '@example.test', $pw);
        $ss->staff('admin', ['name' => 'Sandbox Admin', 'email' => 'admin@example.test', 'role' => 'admin', 'is_admin' => true]);
        $ss->login('admin', 'admin@example.test', $pw);
        $pdo = $s->store()->getPdo();
        $qs = substr(AK_SELF, 1);

        $ctx->run('AK01 public.php\'s $_tabFiles has no duplicate key; knowledge_base is the Help Guide\'s alone', function () use ($ctx) {
            $keys = ak_tab_keys($ctx->tree());
            $dup = array_keys(array_filter(array_count_values($keys), function ($n) { return $n > 1; }));
            $ctx->t(count($keys) > 50, 'AK01 control: the array was read (' . count($keys) . ' keys)');
            $ctx->eq([$dup, array_count_values($keys)['knowledge_base'] ?? 0, in_array('ai_knowledge', $keys, true)], [[], 1, false],
                     'AK01 no duplicate; knowledge_base once; ai_knowledge added outside the literal (behind the gate)');
        });

        $ctx->run('AK02 ai_knowledge opens the screen for an admin and is refused to a salesperson; knowledge_base still opens the Help Guide', function () use ($ctx, $s, $qs) {
            $a = $s->page('admin', $qs);
            $sel = $s->page('seller', $qs);
            $help = $s->page('admin', 'page=dashboard&tab=knowledge_base');
            $ctx->eq([strpos($a, AK_HEAD) !== false, strpos($sel, AK_HEAD) !== false, strpos($sel, 'kyc-content') !== false,
                      strpos($help, 'Help Guide') !== false, strpos($help, AK_HEAD) !== false],
                     [true, false, true, true, false], 'AK02 [admin sees it, seller sees it, seller\'s page drawn, the Help Guide, the Help Guide is not the screen]');
        });

        $ctx->run('AK03 the screen\'s links reach the screen: edit and cancel', function () use ($ctx, $s, $pdo, $qs) {
            $pdo->exec("INSERT OR REPLACE INTO knowledge_items (item_key, kind, title, answer, wa_answer, status, updated_by) VALUES ('AK_LINK_ONE', 'fact', 'A link test (test)', 'An answer (test).', '', 'approved', 'test')");
            $page = $s->page('admin', $qs);
            $edit = AK_SELF . '&amp;edit=AK_LINK_ONE';
            $ctx->t(strpos($page, 'href="' . AK_SELF . '&edit=AK_LINK_ONE"') !== false || strpos($page, 'href="' . $edit . '"') !== false, 'AK03 the edit link names the screen');
            $form = $s->page('admin', $qs . '&edit=AK_LINK_ONE');
            $ctx->eq([strpos($form, 'Edit item') !== false, strpos($form, 'value="AK_LINK_ONE" readonly') !== false, strpos($form, 'href="' . AK_SELF . '"') !== false,
                      strpos($page . $form, '?page=knowledge_base') === false],
                     [true, true, true, true], 'AK03 the edit form opens; its cancel link is the screen; no ?page=knowledge_base link is left');
        });

        $ctx->run('AK04 a save redirects (302) to the screen; the next GET shows the confirmation once, the one after none; the row saved once', function () use ($ctx, $s, $pdo, $qs) {
            $r = $s->form('admin', ['kb_action' => 'save', 'item_key' => 'ak_save_one', 'kind' => 'fact', 'title' => 'Saved (test)',
                                    'answer' => 'An answer (test).', 'wa_answer' => 'Short (test).'], $qs, $qs);
            $row = ak_row($pdo, 'AK_SAVE_ONE');
            $g1 = $s->page('admin', $qs);
            $g2 = $s->page('admin', $qs);
            $ctx->eq([$r[0], $r[3], $row['status'] ?? null, $row['wa_answer'] ?? null], [302, AK_SELF, 'approved', 'Short (test).'], 'AK04 the save and its redirect');
            $ctx->eq([ak_flash($g1), substr_count($g1, 'Saved AK_SAVE_ONE'), ak_flash($g2), ak_row($pdo, 'AK_SAVE_ONE')['updated_at'] ?? null],
                     ['success: ' . html_entity_decode('&#9989;', ENT_QUOTES) . ' Saved AK_SAVE_ONE — both AI channels use it from their next message.', 1, '', $row['updated_at'] ?? 'x'],
                     'AK04 the confirmation once, then none; the GETs changed nothing');
        });

        $ctx->run('AK05 a toggle that changes a row redirects and is confirmed once; one that changes nothing stays on the page, unconfirmed', function () use ($ctx, $s, $pdo, $qs) {
            $before = ak_row($pdo, 'AK_SAVE_ONE')['status'] ?? null;
            $r = $s->form('admin', ['kb_action' => 'toggle', 'item_key' => 'AK_SAVE_ONE'], $qs, $qs);
            $after = ak_row($pdo, 'AK_SAVE_ONE')['status'] ?? null;
            $g1 = $s->page('admin', $qs);
            $g2 = $s->page('admin', $qs);
            $ctx->eq([$before, $r[0], $r[3], $after, substr_count($g1, 'Toggled AK_SAVE_ONE.'), ak_flash($g2)], ['approved', 302, AK_SELF, 'disabled', 1, ''],
                     'AK05 the toggle, its redirect, the confirmation once');
            $n = $s->form('admin', ['kb_action' => 'toggle', 'item_key' => 'AK_NO_SUCH_KEY'], $qs, $qs);
            $ctx->eq([$n[0], strpos($n[1], 'Toggled') === false, (int)$pdo->query("SELECT COUNT(*) FROM knowledge_items WHERE item_key = 'AK_NO_SUCH_KEY'")->fetchColumn()],
                     [200, true, 0], 'AK05 an unknown key: no redirect, no confirmation, no row');
        });

        $ctx->run('AK06 a toggle key that fails the pattern is refused — even for a row that holds it — and nothing unescaped reaches the page', function () use ($ctx, $s, $pdo, $qs) {
            $bad = 'AK<B>X';   // a stored key the save path would refuse; strtoupper keeps it as it is
            $pdo->prepare("INSERT OR REPLACE INTO knowledge_items (item_key, kind, title, answer, wa_answer, status, updated_by) VALUES (?, 'fact', 'Bad key (test)', '', '', 'approved', 'test')")->execute([$bad]);
            $r = $s->form('admin', ['kb_action' => 'toggle', 'item_key' => $bad], $qs, $qs);
            $g = $s->page('admin', $qs);
            $ctx->eq([$r[0], ak_row($pdo, $bad)['status'] ?? null, strpos($r[1], 'Not a knowledge item key.') !== false, strpos($r[1] . $g, 'AK<B>X') === false],
                     [200, 'approved', true, true], 'AK06 refused, the row untouched, the refusal shown, the key never printed raw');
            $pdo->prepare('DELETE FROM knowledge_items WHERE item_key = ?')->execute([$bad]);
        });

        $ctx->run('AK07 the menu link: an admin on Uganda only; on South Sudan an admin opening ?tab=ai_knowledge gets the empty content area', function () use ($ctx, $s, $ss, $qs) {
            $link = 'href="?page=dashboard&tab=ai_knowledge"';
            $ug = $s->page('admin', 'page=dashboard&tab=retailers');
            $sel = $s->page('seller', 'page=dashboard&tab=retailers');
            $ssDash = $ss->page('admin', 'page=dashboard&tab=retailers');
            $ssTab = $ss->page('admin', $qs);
            $ctx->eq([strpos($ug, $link) !== false, strpos($sel, $link) !== false, strpos($ssDash, $link) !== false, strpos($ssDash, 'tab=wa_ai_setup') !== false,
                      strpos($ssTab, AK_HEAD) !== false, strpos($ssTab, 'kyc-content') !== false],
                     [true, false, false, true, false, true], 'AK07 [Uganda admin, seller, South Sudan admin, control: SS admin block drawn, SS screen, SS page drawn]');
        });
    } finally {
        $s->stop();
        $ss->stop();
    }
}];
