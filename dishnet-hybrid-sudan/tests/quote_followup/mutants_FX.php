<?php
declare(strict_types=1);
/**
 * Weakened copies for section FX of tests/test_quote_followup.php (5.18.107, root docs/76 §J F-1, F-7, F-8, F-11; §L): each
 * fix removed, each carried onto South Sudan, and each named weakening §L lists (a suppressed reply that throws, skips the
 * hand-over or tries the holding line; Inbox images as CLASS_STAFF without the check; the Uganda gate dropped; `number`
 * preferred). One anchored edit per copy, each anchor found exactly once. Appended to $M by the runner. TEST ONLY.
 */
$M = array_merge($M, [
    // ── F-1 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
    ['label' => 'XM1 F-1 removed: the enquiry follow-up stored as \'DishNet\' on Uganda too',
     'edits' => [['cron/followup_send.php', "'agent_name' => \$fsUg ? QuoteChase::AGENT : 'DishNet', 'wa_message_id' => \$waId ?: null,", "'agent_name' => 'DishNet', 'wa_message_id' => \$waId ?: null,"]],
     'sections' => 'FX', 'cases' => 'X0[12]', 'pattern' => '/X01 |X02 /'],
    ['label' => 'XM2 F-1 carried onto South Sudan',
     'edits' => [['cron/followup_send.php', "'agent_name' => \$fsUg ? QuoteChase::AGENT : 'DishNet', 'wa_message_id' => \$waId ?: null,", "'agent_name' => QuoteChase::AGENT, 'wa_message_id' => \$waId ?: null,"]],
     'sections' => 'FX', 'cases' => 'X03', 'pattern' => '/X03 /'],
    // ── F-7 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
    ['label' => 'XM3 F-7 removed: a suppressed reply throws (EventBus retries, the model is asked again)',
     'edits' => [['workers/AiReplyWorker.php', "        if (!empty(\$send['suppressed']) && \$this->voiceUg()) {\n", "        if (false) {\n"]],
     'sections' => 'FX', 'cases' => 'X04', 'pattern' => '/X04 the model asked once/'],
    ['label' => 'XM4 F-7 skips the hand-over',
     'edits' => [['workers/AiReplyWorker.php', "            \$this->escalate(\$convId, \$channel, \$phone, 'no reply sent: this number has opted out of automatic messages', true);\n", '']],
     'sections' => 'FX', 'cases' => 'X04', 'pattern' => '/X04 one hand-over/'],
    ['label' => 'XM5 F-7 tries the holding line',
     'edits' => [['workers/AiReplyWorker.php', "'no reply sent: this number has opted out of automatic messages', true);", "'no reply sent: this number has opted out of automatic messages', false);"]],
     'sections' => 'FX', 'cases' => 'X04', 'pattern' => '/X04 one log line; no holding line tried/'],
    ['label' => 'XM6 F-7 carried onto South Sudan',
     'edits' => [['workers/AiReplyWorker.php', "        if (!empty(\$send['suppressed']) && \$this->voiceUg()) {\n", "        if (!empty(\$send['suppressed'])) {\n"]],
     'sections' => 'FX', 'cases' => 'X06', 'pattern' => '/X06 /'],
    ['label' => 'XM7 F-7\'s log line names the number',
     'edits' => [['workers/AiReplyWorker.php', "            \$this->log('info', \"conv {\$convId}: the reply was not sent — this number has opted out", "            \$this->log('info', \"conv {\$convId} ({\$phone}): the reply was not sent — this number has opted out"]],
     'sections' => 'FX', 'cases' => 'X04', 'pattern' => '/X04 one log line/'],
    // ── F-8 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
    ['label' => 'XM8 F-8 the worker\'s photo with no class (CLASS_PROACTIVE)',
     'edits' => [['workers/AiReplyWorker.php', "(string)\$photo['caption'], \$this->imageClass());", "(string)\$photo['caption']);"]],
     'sections' => 'FX', 'cases' => 'X07', 'pattern' => '/X07 /'],
    ['label' => 'XM9 F-8 the worker\'s flyer with no class (CLASS_PROACTIVE)',
     'edits' => [['workers/AiReplyWorker.php', "\$send = \$this->evo->sendImage(\$channel, \$phone, \$media, \$caption, \$this->imageClass());", "\$send = \$this->evo->sendImage(\$channel, \$phone, \$media, \$caption);"]],
     'sections' => 'FX', 'cases' => 'X07', 'pattern' => '/X07 /'],
    ['label' => 'XM10 F-8 the worker\'s images as CLASS_REPLY on South Sudan too',
     'edits' => [['workers/AiReplyWorker.php', "return \$this->voiceUg() ? ContactOptOut::CLASS_REPLY : ContactOptOut::CLASS_PROACTIVE;", "return ContactOptOut::CLASS_REPLY;"]],
     'sections' => 'FX', 'cases' => 'X10', 'pattern' => '/X10 /'],
    ['label' => 'XM11 F-8 sendImage() ignores its class',
     'edits' => [['lib/EvolutionApiService.php', "return \$this->sendMedia(\$channel, \$phone, 'image', \$media, \$caption, '', \$class);", "return \$this->sendMedia(\$channel, \$phone, 'image', \$media, \$caption);"]],
     'sections' => 'FX', 'cases' => 'X0[79]', 'pattern' => '/X07 |X09 /'],
    ['label' => 'XM12 F-8 sendImage()\'s default made CLASS_REPLY',
     'edits' => [['lib/EvolutionApiService.php', "string \$caption = '',\n                              string \$class = ContactOptOut::CLASS_PROACTIVE): array\n", "string \$caption = '',\n                              string \$class = ContactOptOut::CLASS_REPLY): array\n"]],
     'sections' => 'FX', 'cases' => 'X09', 'pattern' => '/X09 /'],
    ['label' => 'XM13 F-8 Inbox images as CLASS_STAFF without the transactional check',
     'edits' => [['lib/NotificationService.php', "        if (\$imgUg && \$this->optedOut(\$to, \$sender, ContactOptOut::CLASS_TRANSACTIONAL, \$event)) return;\n", '']],
     'sections' => 'FX', 'cases' => 'X11', 'pattern' => '/X11 /'],
    ['label' => 'XM14 F-8 the Inbox check made CLASS_PROACTIVE (a STOP refuses an image typed by a person)',
     'edits' => [['lib/NotificationService.php', "\$this->optedOut(\$to, \$sender, ContactOptOut::CLASS_TRANSACTIONAL, \$event)) return;", "\$this->optedOut(\$to, \$sender, ContactOptOut::CLASS_PROACTIVE, \$event)) return;"]],
     'sections' => 'FX', 'cases' => 'X11', 'pattern' => '/X11 /'],
    ['label' => 'XM15 F-8 Inbox images carried onto South Sudan',
     'edits' => [['lib/NotificationService.php', "        \$imgUg = \$this->imageCheckUg();\n", "        \$imgUg = true;\n"]],
     'sections' => 'FX', 'cases' => 'X12', 'pattern' => '/X12 /'],
    // ── F-11 ─────────────────────────────────────────────────────────────────────────────────────────────────────────
    ['label' => 'XM16 F-11 the Uganda gate dropped',
     'edits' => [['lib/DishNetTools.php', "            if (\$this->invoiceNumberUg) \$number = \$i['number'] ?? null;", "            \$number = \$i['number'] ?? null;"]],
     'sections' => 'FX', 'cases' => 'X14', 'pattern' => '/X14 /'],
    ['label' => 'XM17 F-11 `number` preferred over `invoiceNumber`',
     'edits' => [['lib/DishNetTools.php', "        \$number = \$i['invoiceNumber'] ?? null;\n", "        \$number = \$i['number'] ?? (\$i['invoiceNumber'] ?? null);\n"]],
     'sections' => 'FX', 'cases' => 'X13', 'pattern' => '/X13 a row with both keys/'],
    ['label' => 'XM18 F-11 removed: `number` never read',
     'edits' => [['lib/DishNetTools.php', "            if (\$this->invoiceNumberUg) \$number = \$i['number'] ?? null;", "            if (false) \$number = \$i['number'] ?? null;"]],
     'sections' => 'FX', 'cases' => 'X1[35]', 'pattern' => '/X13 the account summary|X15 /'],
    // ── F-8, the worker's class pinned (review finding 1) ─────────────────────────────────────────────────────────────
    ['label' => 'XM19 F-8 the worker\'s images as CLASS_STAFF on Uganda (passes a STOP, and an `all` opt-out too)',
     'edits' => [['workers/AiReplyWorker.php', "return \$this->voiceUg() ? ContactOptOut::CLASS_REPLY : ContactOptOut::CLASS_PROACTIVE;", "return \$this->voiceUg() ? ContactOptOut::CLASS_STAFF : ContactOptOut::CLASS_PROACTIVE;"]],
     'sections' => 'FX', 'cases' => 'X08b', 'pattern' => '/X08b /'],
    // ── the 5.18.107 boundary (section XB) broken ────────────────────────────────────────────────────────────────────
    // 5.18.109 (root docs/81 §R, A-20): lib/DishNetTools.php is a 5.18.109 changed file, so the plant is asserted outside its markers' windows
    ['label' => 'XBM1 an unmarked hunk in a declared changed file (lib/DishNetTools.php, at its head)', 'r109_outside' => 'lib/DishNetTools.php',
     'edits' => [['lib/DishNetTools.php', " * DishNetTools — the business capability layer the AI talks to.", " * DishNetTools — the business capability layer the AI talks to. (weakened copy, test)"]],
     'sections' => 'XB', 'pattern' => '/XB02 every|XB04 the judged/'],
    ['label' => 'XBM2 an undeclared runtime file changed (lib/MailService.php\'s header)',
     'edits' => [['lib/MailService.php', " * MailService — single source of truth for outbound email.", " * MailService — single source of truth for outbound email. (weakened copy, test)"]],
     'sections' => 'XB', 'pattern' => '/XB01 against|XB04 the judged/'],
    ['label' => 'XBM3 a held file changed (lib/ContactOptOut.php)',
     'edits' => [['lib/ContactOptOut.php', " * ContactOptOut — who has asked us to stop, and what that stops.", " * ContactOptOut — who has asked us to stop, and what that stops. (weakened copy, test)"]],
     'sections' => 'XB', 'pattern' => '/XB03 every held/'],
    // 5.18.109 (root docs/81 §R, A-20): lib/DishNetTools.php is a 5.18.109 changed file, so the plant is asserted outside its markers' windows
    ['label' => 'XBM4 a 5.18.107 hunk without its marker (F-11\'s memo property)', 'r109_outside' => 'lib/DishNetTools.php',
     'edits' => [['lib/DishNetTools.php', "    /** @var bool|null 5.18.107 (root docs/76 §J F-11): Uganda, by the tools' own configuration; asked once per instance */", "    /** @var bool|null 5.18.10x (root docs/76 §J F-11): Uganda, by the tools' own configuration; asked once per instance */"]],
     'sections' => 'XB', 'pattern' => '/XB02 every|XB04 the judged/'],
    ['label' => 'XBM5 a 5.18.107 hunk carrying 5.18.106\'s marker (F-1\'s comment)',
     'edits' => [['cron/followup_send.php', "            // that arrives while it is sent is still answered by the AI (humanRepliedSince counts 'DishNet' as a colleague)", "            // that arrives while it is sent is still answered by the AI (humanRepliedSince counts 'DishNet' as a colleague; 5.18.106 (root docs/75 §C F5))"]],
     'sections' => 'XB', 'pattern' => '/XB02 every/'],
    // 5.18.109 (root docs/81 §R, A-20): lib/DishNetTools.php is a 5.18.109 changed file, so the plant is asserted outside its markers' windows
    ['label' => 'XBM6 a PHP 8 function on an added line (str_contains in F-11)', 'r109_outside' => 'lib/DishNetTools.php',
     'edits' => [['lib/DishNetTools.php', "            if (\$this->invoiceNumberUg) \$number = \$i['number'] ?? null;", "            if (\$this->invoiceNumberUg && !str_contains((string)(\$i['number'] ?? ''), 'x')) \$number = \$i['number'] ?? null;"]],
     'sections' => 'XB', 'pattern' => '/XB05 php -l/'],
    // 5.18.108 (root docs/77 §QF.13.4): XBM7 moved to a 5.18.107 file 5.18.108 never touches — its line in the worker now
    // stands in the YES turn's window, so the 5.18.108 layer put it back before XB read it — and asserted outside that layer
    ['label' => 'XBM7 a new setting read on an added line, not in R107_SETTINGS',
     'edits' => [['lib/QuotedAlert.php', "        \$raw = \$config['wa_handover_copy_central'] ?? null;\n", "        \$raw = \$config['wa_handover_copy_central'] ?? (\$config['ai_suppressed_brand_new_key'] ?? null);\n"]],
     'r108_outside' => 'lib/QuotedAlert.php',   // 5.18.108 (root docs/77 §QF.13.4)
     'sections' => 'XB', 'pattern' => '/XB05 php -l/'],
]);
