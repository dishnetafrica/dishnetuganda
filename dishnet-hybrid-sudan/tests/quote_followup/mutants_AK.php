<?php
declare(strict_types=1);
/**
 * Weakened copies for section AK of tests/test_quote_followup.php (5.18.107, root docs/76 §W.5; §L W.5 "Weakened copies"):
 * the *admin line removed; the duplicate key back; the menu link without its gate; the tab key without its gate; the
 * confirmation left in the local variable; and three more of the screen's own — the toggle key unchecked, a toggle
 * confirmed when it changed nothing, the edit link left on ?page=knowledge_base. Each anchor is found exactly once.
 * Appended to $M by the runner. TEST ONLY.
 */
$M = array_merge($M, [
    ['label' => 'AKM1 the *admin line removed',
     'edits' => [['public.php', '    \'ai_knowledge\'         => \'*admin\',   // 5.18.107 (root docs/76 §W.5): required — a tab with no entry is open to every signed-in user
', '']],
     'sections' => 'AK', 'cases' => '^AK02', 'pattern' => '/AK02/'],
    ['label' => 'AKM2 the duplicate key back',
     'edits' => [['public.php', '    // 5.18.107 (root docs/76 §W.5): the AI Knowledge Base screen\'s key was knowledge_base here, and the Help Guide\'s later
    // entry of the same key won, so the screen could not be opened. It is ai_knowledge now, added below on Uganda only.
', '    \'knowledge_base\'     => \'tabs/admin/knowledge_base.php\',
']],
     'sections' => 'AK', 'cases' => '^AK01', 'pattern' => '/AK01 no duplicate/'],
    ['label' => 'AKM3 the menu link without its gate',
     'edits' => [['includes/navigation.php', 'if (StaffJobsGate::applies(is_array($config ?? null) ? $config : [], $dataDir ?? null)): ?>
<a href="?page=dashboard&tab=ai_knowledge"', 'if (true): ?>
<a href="?page=dashboard&tab=ai_knowledge"']],
     'sections' => 'AK', 'cases' => '^AK07', 'pattern' => '/AK07/'],
    ['label' => 'AKM4 the tab key without its gate',
     'edits' => [['public.php', 'if ($_staffJobsUganda) $_tabFiles[\'ai_knowledge\']', 'if (true) $_tabFiles[\'ai_knowledge\']']],
     'sections' => 'AK', 'cases' => '^AK07', 'pattern' => '/AK07/'],
    ['label' => 'AKM5 the confirmation left in the local variable (no redirect)',
     'edits' => [['tabs/admin/knowledge_base.php', '        flash($_kbDone, \'success\');
        redirect($_kbSelf);', '        $flash = [\'ok\', $_kbDone];']],
     'sections' => 'AK', 'cases' => '^AK0[45]', 'pattern' => '/AK04|AK05/'],
    ['label' => 'AKM6 the toggle key used unchecked',
     'edits' => [['tabs/admin/knowledge_base.php', 'if ($act === \'toggle\' && $key !== \'\' && !preg_match(\'/^[A-Z0-9_]{3,60}$/\', $key)) {', 'if (false) {']],
     'sections' => 'AK', 'cases' => '^AK06', 'pattern' => '/AK06/'],
    ['label' => 'AKM7 a toggle confirmed when it changed nothing',
     'edits' => [['tabs/admin/knowledge_base.php', 'if ($_kbT->rowCount() > 0) $_kbDone = "Toggled {$key}.";', '$_kbDone = "Toggled {$key}.";']],
     'sections' => 'AK', 'cases' => '^AK05', 'pattern' => '/AK05 an unknown key/'],
    ['label' => 'AKM8 the edit link left on ?page=knowledge_base',
     'edits' => [['tabs/admin/knowledge_base.php', '<?= $_kbSelf /* 5.18.107 (root docs/76 §W.5) */ ?>&edit=', '?page=knowledge_base&edit=']],
     'sections' => 'AK', 'cases' => '^AK03', 'pattern' => '/AK03/'],
]);
