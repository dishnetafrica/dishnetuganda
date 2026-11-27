<?php
declare(strict_types=1);
/**
 * Section WB's test subclasses (5.18.107, root docs/76 §W.1; §L W.1 "Failures, through a test subclass that overrides
 * the one method running each query"). Named classes, loaded once the judged tree's AiReplyWorker and BurstMerge are:
 * WorkerBase names its lock file after the class, and an anonymous class's name holds a NUL byte. TEST ONLY.
 */

/** The real AI reply worker, its burst queries through WbBurst: each one listed, and one of them made to throw. */
class WbWorker extends AiReplyWorker
{
    /** @var string the query to fail on its first call ('' for none) */
    public $failOn = '';
    /** @var string[] every burst query run, in order */
    public $q = [];

    protected function burst(): \BurstMerge
    {
        return new WbBurst($this->pdo, $this);
    }
}

/** BurstMerge with run() — the one method every query goes through — recording, and throwing once where asked. */
class WbBurst extends BurstMerge
{
    /** @var WbWorker */
    private $owner;

    public function __construct(\PDO $pdo, WbWorker $owner)
    {
        parent::__construct($pdo);
        $this->owner = $owner;
    }

    protected function run(string $what, string $sql, array $args): \PDOStatement
    {
        $this->owner->q[] = $what;
        if ($this->owner->failOn === $what) {
            $this->owner->failOn = '';
            throw new \RuntimeException('test: the ' . $what . ' query failed');
        }
        return parent::run($what, $sql, $args);
    }
}
