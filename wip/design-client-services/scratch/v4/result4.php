<?php
declare(strict_types=1);
// v4: the result object with private ok/why, read through ok()/why(). PHP 8.3.6 scratch only.
final class UcrmServicesNotRead extends \RuntimeException {}
final class R implements \IteratorAggregate, \Countable, \JsonSerializable {
    private $ok; private $why; private $rows;
    private function __construct(bool $ok, string $why, ?array $rows) { $this->ok = $ok; $this->why = $why; $this->rows = $rows; }
    public static function read(array $rows): self { return new self(true, '', $rows); }
    public static function refused(string $why): self { return new self(false, $why, null); }
    public function ok(): bool { return $this->ok; }
    public function why(): string { return $this->why; }
    public function rows(): array { if (!$this->ok) throw new UcrmServicesNotRead($this->why); return $this->rows; }
    public function getIterator(): \Traversable { throw new \LogicException('iterate rows()'); }
    public function count(): int { throw new \LogicException('count rows()'); }
    #[\ReturnTypeWillChange]
    public function jsonSerialize() { throw new \LogicException('send rows() or null'); }
}
// the same with private props and NO interfaces, to show what each interface guards
final class Bare { private $ok = false; private $why = 'HTTP 405'; private $rows = null; }
function t(string $label, callable $f): void {
    set_error_handler(function ($n, $s) { throw new \ErrorException($s, 0, $n); });
    try { $v = $f(); echo $label, ': no throw, ', var_export($v, true), "\n"; }
    catch (\Throwable $e) { echo $label, ': ', get_class($e), "\n"; }
    restore_error_handler();
}
$ref = R::refused('HTTP 405'); $ok = R::read([['clientId' => 7, 'id' => 1, 'status' => 1]]);
t('refused ok()', fn() => $ref->ok());
t('refused why()', fn() => $ref->why());
t('refused rows()', fn() => $ref->rows());
t('read rows() count', fn() => count($ok->rows()));
t('write ->ok from outside', function () use ($ref) { $ref->ok = true; return 'written'; });
t('read ->ok from outside', fn() => $ref->ok);
t('foreach refused', function () use ($ref) { $n = 0; foreach ($ref as $x) $n++; return $n; });
t('json_encode refused', fn() => json_encode(['services' => $ref]));
t('json_encode read', fn() => json_encode(['services' => $ok]));
t('count refused', fn() => count($ref));
t('empty refused', fn() => empty($ref));
t('array cast keys', fn() => array_map('strlen', array_keys((array)$ref)));
$b = new Bare();
t('Bare: foreach from outside', function () use ($b) { $n = 0; foreach ($b as $x) $n++; return $n; });
t('Bare: json_encode', fn() => json_encode(['services' => $b]));
