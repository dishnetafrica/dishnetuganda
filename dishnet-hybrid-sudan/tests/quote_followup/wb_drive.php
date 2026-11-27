<?php
declare(strict_types=1);
/**
 * Section WB's fresh process (5.18.107, root docs/76 §W.1): one run of the real AI reply worker in a PHP process of its own,
 * its classes loaded as run_worker.php loads them — every `require_once __DIR__ . '/…'` line of the judged tree's
 * run_worker.php, in its order, and nothing else of the plugin — so no test helper has loaded BurstMerge first. Only the
 * brain's provider call is replaced (a scripted answer through the real marker parser): the model endpoint is fixed and
 * a test never reaches it. TEST ONLY; every number and message in these tests is fictitious.
 *
 *   php wb_drive.php --tree=<judged tree> --data=<data dir> --cfg=<settings JSON file> --canned=<answer>
 *
 * Prints one JSON line: the files loaded, whether BurstMerge existed just before workers/AiReplyWorker.php was loaded and
 * just after, the run summary, the worker's log, and the brain's calls with each call's final user turn.
 */
$o = getopt('', ['tree:', 'data:', 'cfg:', 'canned:']);
$tree = (string)$o['tree'];
date_default_timezone_set('UTC');
putenv('DN_DATA_DIR=' . (string)$o['data']);

$rw = (string)file_get_contents($tree . '/run_worker.php');
preg_match_all("~^require_once __DIR__ \\. '/([^']+)';~m", $rw, $m);
$files = $m[1];
$pre = null;
foreach ($files as $f) {
    if ($f === 'workers/AiReplyWorker.php') $pre = class_exists('BurstMerge', false);
    require_once $tree . '/' . $f;
}
$after = class_exists('BurstMerge', false);

$cfg = json_decode((string)file_get_contents((string)$o['cfg']), true) ?: [];
$store = SqliteStore::create((string)$o['data']);
$w = new AiReplyWorker($store, $cfg, 30, 10);
$brain = new class($cfg) extends DishNetAiBrain {
    public $canned = '';
    public $finals = [];
    public function isConfigured(): bool { return true; }
    public function reply(array $context): array
    {
        if ($this->asksForHuman(trim((string)($context['message'] ?? '')))) return parent::reply($context);
        $raw = $this->canned;
        $go = \Closure::bind(function () use ($context, $raw) {
            return [$this->buildTurns($context), $this->parseMarkers($raw)];
        }, $this, DishNetAiBrain::class);
        [$turns, $r] = $go();
        $this->finals[] = (string)(end($turns)['content'] ?? '');
        return $r;
    }
    public function getLastUsage(): array { return []; }
};
$brain->canned = (string)$o['canned'];
$p = new ReflectionProperty(AiReplyWorker::class, 'brain');
$p->setAccessible(true);
$p->setValue($w, $brain);

ob_start();
try { $r = $w->run(); } finally { $log = (string)ob_get_clean(); }
echo json_encode(['files' => $files, 'pre' => $pre, 'after' => $after, 'run' => $r, 'log' => $log, 'finals' => $brain->finals],
                 JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE), "\n";
