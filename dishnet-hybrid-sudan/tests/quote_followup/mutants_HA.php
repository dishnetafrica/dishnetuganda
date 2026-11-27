<?php
declare(strict_types=1);
/**
 * Weakened copies for section HA of tests/test_quote_followup.php (5.18.107, root docs/76 §W.3; §L W.3 "Weakened copies"):
 * no Uganda gate; the answer field used; a fallback to ai_fact_office; the line appended before the check; no cap; the line
 * left out of the floor's excused facts (fails both Part K cases); the Part K alert sent on the human_ask turn; the
 * short-circuit without its key. Each anchor is found exactly once. Appended to $M by the runner. TEST ONLY.
 */
$M = array_merge($M, [
    ['label' => 'HAM1 the office line without the Uganda gate',
     'edits' => [['workers/AiReplyWorker.php', 'if (!empty($ai[\'human_ask\']) && $this->voiceUg()) {', 'if (!empty($ai[\'human_ask\'])) {']],
     'sections' => 'HA', 'cases' => '^HA05', 'pattern' => '/HA05/'],
    ['label' => 'HAM2 the row\'s answer field used',
     'edits' => [['workers/AiReplyWorker.php', '$w = trim((string)($r[\'wa_answer\'] ?? \'\'));', '$w = trim((string)($r[\'answer\'] ?? \'\'));']],
     'sections' => 'HA', 'cases' => '^HA0[14]', 'pattern' => '/HA01|HA04/'],
    ['label' => 'HAM3 a fallback to ai_fact_office',
     'edits' => [['workers/AiReplyWorker.php', 'return $w === \'\' ? \'\' : mb_substr($w, 0, 400);', 'return $w === \'\' ? trim((string)($this->config[\'ai_fact_office\'] ?? \'\')) : mb_substr($w, 0, 400);']],
     'sections' => 'HA', 'cases' => '^HA02', 'pattern' => '/HA02/'],
    ['label' => 'HAM4 the office line appended before the check',
     'edits' => [['workers/AiReplyWorker.php', 'if (!empty($ai[\'human_ask\']) && $this->voiceUg()) {', 'if (false) {'], ['workers/AiReplyWorker.php', '[$ai, $quoteBlock, $ownEmpty] = $this->connectionQuoteMarker($ai, $ctx);', '[$ai, $quoteBlock, $ownEmpty] = $this->connectionQuoteMarker($ai, $ctx);
        if (!empty($ai[\'human_ask\']) && $this->voiceUg() && ($o = $this->officeLine()) !== \'\') { $ai[\'reply\'] = rtrim((string)$ai[\'reply\']) . "\\n\\n" . $o; $ai[\'office_line\'] = $o; }']],
     'sections' => 'HA', 'cases' => '^HA0[13]', 'pattern' => '/HA01|HA03/'],
    ['label' => 'HAM5 no 400-character cap',
     'edits' => [['workers/AiReplyWorker.php', 'return $w === \'\' ? \'\' : mb_substr($w, 0, 400);', 'return $w;']],
     'sections' => 'HA', 'cases' => '^HA04', 'pattern' => '/HA04/'],
    // 5.18.107 (root docs/76 §L W.3 "fails both Part K cases"; review R5): one copy per run, so each run must fail by itself
    ['label' => 'HAM6 the office line left out of the floor\'s excused facts (the other format)',
     'edits' => [['workers/AiReplyWorker.php', 'if ($office !== \'\') $facts[] = $office;', 'if (false) $facts[] = $office;']],
     'sections' => 'HA', 'cases' => '^HA03', 'pattern' => '/HA03 \\(other format\\)/'],
    ['label' => 'HAM6b the office line left out of the floor\'s excused facts (ai_fact_office omit)',
     'edits' => [['workers/AiReplyWorker.php', 'if ($office !== \'\') $facts[] = $office;', 'if (false) $facts[] = $office;']],
     'sections' => 'HA', 'cases' => '^HA03', 'pattern' => '/HA03 \\(omit\\)/'],
    ['label' => 'HAM7 the Part K alert sent on the human_ask turn',
     'edits' => [['workers/AiReplyWorker.php', '\'silent\' => $holding || !empty($ai[\'human_ask\'])];', '\'silent\' => $holding];']],
     'sections' => 'HA', 'cases' => '^HA03', 'pattern' => '/HA03/'],
    ['label' => 'HAM8 the short-circuit without human_ask',
     'edits' => [['lib/DishNetAiBrain.php', '                \'human_ask\'       => true,
', '']],
     'sections' => 'HA', 'cases' => '^HA0[17]', 'pattern' => '/HA01|HA07/'],
]);
