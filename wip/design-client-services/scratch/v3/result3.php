<?php
// Scratch prototype of design-v3 §2.3 result class, not plugin code. PHP 7.4 syntax only. Fictitious data only.
final class UcrmServicesNotRead extends \RuntimeException {}
final class UcrmServicesResult implements \IteratorAggregate, \Countable, \JsonSerializable
{
    /** @var bool */ public $ok;
    /** @var string */ public $why;
    /** @var array|null */ private $rows;
    private function __construct(bool $ok, string $why, ?array $rows) { $this->ok = $ok; $this->why = $why; $this->rows = $rows; }
    public static function read(array $rows): self { return new self(true, '', $rows); }
    public static function refused(string $why): self { return new self(false, $why, null); }
    public function rows(): array { if (!$this->ok || $this->rows === null) throw new UcrmServicesNotRead('services not read: ' . $this->why); return $this->rows; }
    public function getIterator(): \Traversable { throw new \LogicException('iterate rows(), after testing ok'); }
    public function count(): int { throw new \LogicException('count rows(), after testing ok'); }
    #[\ReturnTypeWillChange]
    public function jsonSerialize() { throw new \LogicException('send rows() or null, never the result'); }
}
final class Plain implements \IteratorAggregate { public $ok = false; public $why = 'HTTP 405'; private $rows = null;
    public function getIterator(): \Traversable { throw new \LogicException('x'); } }
$out = [];
set_error_handler(function ($no, $s) use (&$out) { $out[] = "  (error handler: $no $s)"; return true; });
foreach (['refused' => UcrmServicesResult::refused('HTTP 405'), 'ok' => UcrmServicesResult::read([['id' => 1, 'status' => 1, 'clientId' => 7]])] as $k => $r) {
    try { $j = json_encode(['services' => $r]); $out[] = "$k json_encode in a response: $j"; } catch (\Throwable $e) { $out[] = "$k json_encode in a response: throws " . get_class($e); }
    try { $n = count($r); $out[] = "$k count(): $n"; } catch (\Throwable $e) { $out[] = "$k count(): throws " . get_class($e); }
    $out[] = "$k empty(): " . var_export(empty($r), true);
}
$p = new Plain();
try { $out[] = 'without JsonSerializable, json_encode: ' . json_encode(['services' => $p]); } catch (\Throwable $e) { $out[] = 'without: throws'; }
try { $out[] = 'without Countable, count(): ' . count($p); } catch (\Throwable $e) { $out[] = 'without Countable, count(): ' . get_class($e); }
try { new class { public function __construct() { $x = UcrmServicesResult::class; } }; $rf = new \ReflectionMethod(UcrmServicesResult::class, '__construct'); $out[] = 'constructor private: ' . var_export($rf->isPrivate(), true); } catch (\Throwable $e) { $out[] = 'reflection: ' . get_class($e); }
restore_error_handler();
echo implode("\n", $out), "\n";
