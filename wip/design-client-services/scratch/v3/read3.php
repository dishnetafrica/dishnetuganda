<?php
// Scratch copy of design-v3 §2.3 read() and the result class, not plugin code. PHP 7.4 syntax. Fictitious data only.
// MODE picks a weakened copy: W12 no JsonSerializable throw, W13 no Countable throw, W14 isConfigured() not asked.
$MODE = $argv[1] ?? 'ok';
final class UcrmServicesNotRead extends \RuntimeException {}
final class UcrmServicesResult implements \IteratorAggregate, \Countable, \JsonSerializable
{
    public $ok; public $why; private $rows;
    private function __construct(bool $ok, string $why, ?array $rows) { $this->ok = $ok; $this->why = $why; $this->rows = $rows; }
    public static function read(array $rows): self { return new self(true, '', $rows); }
    public static function refused(string $why): self { return new self(false, $why, null); }
    public function rows(): array { if (!$this->ok) throw new UcrmServicesNotRead('services not read: ' . $this->why); return $this->rows; }
    public function getIterator(): \Traversable { throw new \LogicException('iterate rows(), after testing ok'); }
    public function count(): int { if ($GLOBALS['MODE'] === 'W13') return $this->ok ? count($this->rows) : 0; throw new \LogicException('count rows()'); }
    #[\ReturnTypeWillChange]
    public function jsonSerialize() { if ($GLOBALS['MODE'] === 'W12') return ['ok' => $this->ok, 'why' => $this->why]; throw new \LogicException('send rows() or null'); }
}
function svc_read($crm, int $id): UcrmServicesResult {
    if ($id <= 0) return UcrmServicesResult::refused('no client');
    if (!is_object($crm) || !method_exists($crm, 'get')) return UcrmServicesResult::refused('no uCRM client');
    if ($GLOBALS['MODE'] !== 'W14' && method_exists($crm, 'isConfigured') && !$crm->isConfigured()) return UcrmServicesResult::refused('no uCRM client');
    try { $a = $crm->get("clients/services?clientId={$id}&limit=100"); } catch (\Throwable $e) { return UcrmServicesResult::refused('threw ' . get_class($e)); }
    if ($a === null) { $e = method_exists($crm, 'getLastError') ? (array)$crm->getLastError() : [];
        if (isset($e['curl_error'])) return UcrmServicesResult::refused('no connection');
        if ((int)($e['http_code'] ?? 0) > 0) return UcrmServicesResult::refused('HTTP ' . (int)$e['http_code']);
        return UcrmServicesResult::refused('failed'); }
    return is_array($a) ? UcrmServicesResult::read($a) : UcrmServicesResult::refused('not a list');   // check() is rule3.php's
}
function fake($answer, bool $configured = true, array $err = []) {
    return new class($answer, $configured, $err) { public $paths = []; private $a; private $c; private $e;
        public function __construct($a, $c, $e) { $this->a = $a; $this->c = $c; $this->e = $e; }
        public function isConfigured(): bool { return $this->c; }
        public function get(string $p) { $this->paths[] = $p; return $this->c ? $this->a : null; }
        public function getLastError(): array { return $this->c ? $this->e : ['curl_error' => 'URL rejected']; } };
}
$fails = [];
$f = fake([], false); $r = svc_read($f, 7);
if ($r->ok || $r->why !== 'no uCRM client' || $f->paths !== []) $fails[] = 'unconfigured';
foreach (['refused' => svc_read(fake(null, true, ['http_code' => 405]), 7), 'read' => svc_read(fake([['id' => 1, 'status' => 1, 'clientId' => 7]]), 7)] as $k => $r) {
    try { json_encode(['services' => $r]); $fails[] = "$k:json"; } catch (\LogicException $e) {}
    try { count($r); $fails[] = "$k:count"; } catch (\LogicException $e) {}
}
echo "$MODE: ", $fails ? 'caught by ' . implode(',', $fails) : 'all cases hold', "\n";
exit($MODE === 'ok' ? ($fails ? 1 : 0) : ($fails ? 0 : 1));
