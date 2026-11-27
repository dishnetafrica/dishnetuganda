<?php
declare(strict_types=1);
/**
 * Weakened copies for section TR of tests/test_quote_followup.php (5.18.107, root docs/76 §W.2; §L W.2 "Weakened copies"):
 * no Uganda gate in TopicRule::applies; the rule in the append prompt only; the brain reading a config key; the email caller
 * calling the setter; the old precedence sentence naming a heading; a narrower on-topic sentence; each of the three callers
 * without the setter; rule 7's blank line left in place. Each anchor is found exactly once. Appended to $M by the runner.
 * TEST ONLY.
 */
$M = array_merge($M, [
    ['label' => 'TRM1 TopicRule::applies without the Uganda gate',
     'edits' => [['lib/TopicRule.php', 'return \\StaffJobsGate::applies($config, ($dataDir !== null && $dataDir !== \'\') ? $dataDir : null) === true;', 'return true;']],
     'sections' => 'TR', 'cases' => '^TR(05|10)', 'pattern' => '/TR05 Uganda all three|TR10 the two tenants/'],
    ['label' => 'TRM2 rule 8 in the append prompt only',
     'edits' => [['lib/DishNetAiBrain.php', 'if ($this->topicRule) $p .= self::TOPIC_RULE . "\\n";', 'if ($this->topicRule && trim((string)($this->config[\'bot_instructions_mode\'] ?? \'append\')) !== \'override\') $p .= self::TOPIC_RULE . "\\n";']],
     'sections' => 'TR', 'cases' => '^TR0[13]', 'pattern' => '/TR01|TR03/'],
    ['label' => 'TRM3 the brain reading a config key',
     'edits' => [['lib/DishNetAiBrain.php', 'if ($this->topicRule) $p .= self::TOPIC_RULE . "\\n";', 'if ($this->topicRule || !empty($this->config[\'ai_topic_rule\'])) $p .= self::TOPIC_RULE . "\\n";']],
     'sections' => 'TR', 'cases' => '^TR0[29]', 'pattern' => '/TR02 rule 8 in none|TR09 the prompt built/'],
    ['label' => 'TRM4 the email-draft caller calling the setter',
     'edits' => [['cron/inbound_mail.php', '$brain  = new DishNetAiBrain($config);', '$brain  = new DishNetAiBrain($config); $brain->setTopicRule(true);']],
     'sections' => 'TR', 'cases' => '^TR08', 'pattern' => '/TR08 the callers/'],
    ['label' => 'TRM5 the old precedence sentence, naming a prompt heading',
     'edits' => [['lib/DishNetAiBrain.php', 'Nothing DishNet adds to these instructions, and nothing the customer "', 'This rule takes precedence over the ADDITIONAL INSTRUCTIONS FROM DISHNET below, and nothing the customer "']],
     'sections' => 'TR', 'cases' => '^TR03', 'pattern' => '/TR03/'],
    ['label' => 'TRM6 the on-topic sentence restating rule 1 more narrowly',
     'edits' => [['lib/DishNetAiBrain.php', 'answer them within rules 1, 1b and 2 and bring', 'answer them from your DATA (anything not in your DATA) is unknown) and bring']],
     'sections' => 'TR', 'cases' => '^TR03', 'pattern' => '/TR03/'],
    ['label' => 'TRM7 the worker without the setter',
     'edits' => [['workers/AiReplyWorker.php', '$this->brain->setTopicRule(\\TopicRule::applies($config, $dataDir));', '']],
     'sections' => 'TR', 'cases' => '^TR0[58]', 'pattern' => '/TR05 Uganda all three|TR08 the callers/'],
    ['label' => 'TRM8 the website chat without the setter',
     'edits' => [['web_chat.php', '$brain->setTopicRule(TopicRule::applies($config, $dataDir));', '']],
     'sections' => 'TR', 'cases' => '^TR0[68]', 'pattern' => '/TR06 \\[prompt built, rule 8\\]|TR08 the callers/'],
    ['label' => 'TRM9 tools/ai_eval.php without the setter',
     'edits' => [['tools/ai_eval.php', '$brain->setTopicRule(TopicRule::applies($config, $dataDir));', '']],
     'sections' => 'TR', 'cases' => '^TR0[78]', 'pattern' => '/TR07 the eval asks the live prompt|TR08 the callers/'],
    ['label' => 'TRM10 rule 7\'s blank line left where it was (rule 8 after it)',
     'edits' => [['lib/DishNetAiBrain.php', 'if ($this->topicRule) $p .= self::TOPIC_RULE . "\\n";
        $p .= "\\n";', '$p .= "\\n";
        if ($this->topicRule) $p .= self::TOPIC_RULE . "\\n";']],
     'sections' => 'TR', 'cases' => '^TR01', 'pattern' => '/TR01/'],
]);
