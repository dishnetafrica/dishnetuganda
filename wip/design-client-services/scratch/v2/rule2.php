<?php
// Scratch copy of design-v2 §2 (UcrmClientServices + UcrmServicesResult), not plugin code. PHP 7.4 syntax only.
declare(strict_types=1);
final class UcrmServicesNotRead extends \RuntimeException {}
final class UcrmServicesResult implements \IteratorAggregate
{
    /** @var bool */ public $ok;
    /** @var string */ public $why;
    /** @var array|null */ private $rows;
    private function __construct(bool $ok, string $why, ?array $rows) { $this->ok = $ok; $this->why = $why; $this->rows = $rows; }
    public static function read(array $rows): self { return new self(true, '', $rows); }
    public static function refused(string $why): self { return new self(false, $why, null); }
    public function rows(): array { if (!$this->ok || $this->rows === null) { if ($GLOBALS['MODE'] === 'W11') return []; throw new UcrmServicesNotRead('services not read: ' . $this->why); } return $this->rows; }
    public function getIterator(): \Traversable { throw new \LogicException('iterate rows(), after testing ok'); }
}
final class UcrmClientServices
{
    const LIMIT = 100;
    public static function path(int $id): string { return $GLOBALS['MODE'] === 'W8' ? "clients/{$id}/services" : "clients/services?clientId={$id}&limit=" . self::LIMIT; }
    public static function read($crm, int $clientId): UcrmServicesResult
    {
        if ($clientId <= 0) return UcrmServicesResult::refused('no client');
        if (!is_object($crm) || !method_exists($crm, 'get')) return UcrmServicesResult::refused('no uCRM client');
        try { $a = $crm->get(self::path($clientId)); }
        catch (\Throwable $e) { return UcrmServicesResult::refused('threw ' . get_class($e)); }
        if ($a === null) {
            if ($GLOBALS['MODE'] === 'W7') return UcrmServicesResult::read([]);
            $e = method_exists($crm, 'getLastError') ? (array)$crm->getLastError() : [];
            if ($GLOBALS['MODE'] === 'W10') return UcrmServicesResult::refused('HTTP ' . json_encode($e['response'] ?? ''));
            if (isset($e['curl_error'])) return UcrmServicesResult::refused('no connection');
            if ((int)($e['http_code'] ?? 0) > 0) return UcrmServicesResult::refused('HTTP ' . (int)$e['http_code']);
            return UcrmServicesResult::refused('failed');
        }
        return self::check($a, $clientId);
    }
    public static function check($a, int $c): UcrmServicesResult
    {
        $no = function (string $w) { return UcrmServicesResult::refused($w); };
        if (!is_array($a)) return $no('not a list');
        if (count($a) === 1 && array_key_exists('raw', $a) && !is_array($a['raw'])) return $no('not JSON');
        if ($a !== [] && array_keys($a) !== range(0, count($a) - 1)) return $no('not a list');
        if (count($a) >= self::LIMIT) return $no('full page');
        foreach ($a as $r) {
            if (!is_array($r)) return $no('a row that is not a record');
            if (!is_int($r['clientId'] ?? null)) return $no('a row with no integer clientId');
            if ($r['clientId'] !== $c) return $no('a row for another client');
            if (!is_int($r['id'] ?? null)) return $no('a row with no integer id');
            if (!is_int($r['status'] ?? null)) return $no('a row with no integer status');
        }
        return UcrmServicesResult::read($a);
    }
}
function fake($answer, array $err = [], bool $throw = false) {
    return new class($answer, $err, $throw) {
        public $paths = []; private $a; private $e; private $t;
        public function __construct($a, $e, $t) { $this->a = $a; $this->e = $e; $this->t = $t; }
        public function get(string $p) { $this->paths[] = $p; if ($this->t) throw new \DomainException('x'); return $this->a; }
        public function getLastError(): array { return $this->e; }
    };
}
$own = function ($n) { $o = []; for ($i = 1; $i <= $n; $i++) $o[] = ['id' => $i, 'status' => 1, 'clientId' => 7]; return $o; };
$cases = [ // name => [fake, want ok, want why or null, client]
  'own'      => [fake($own(2)), true, '', 7],
  'empty'    => [fake([]), true, '', 7],
  'h405'     => [fake(null, ['http_code' => 405, 'response' => ['message' => 'MARKER-7']]), false, 'HTTP 405', 7],
  'curl'     => [fake(null, ['curl_error' => 'Could not resolve host']), false, 'no connection', 7],
  'nolasterr'=> [fake(null, []), false, 'failed', 7],
  'raw'      => [fake(['raw' => '<html>']), false, 'not JSON', 7],
  'full'     => [fake($own(100)), false, 'full page', 7],
  'other'    => [fake(array_merge($own(1), [['id' => 9, 'status' => 1, 'clientId' => 8]])), false, 'a row for another client', 7],
  'threw'    => [fake(null, [], true), false, 'threw DomainException', 7],
  'zero'     => [fake($own(1)), false, 'no client', 0],
];
$run = function () use ($cases) {
    $fails = [];
    foreach ($cases as $k => [$f, $ok, $why, $cid]) {
        $f->paths = [];
        $r = UcrmClientServices::read($f, $cid);
        if ($r->ok !== $ok || ($why !== null && $r->why !== $why)) $fails[] = $k;
        if (strpos($r->why, 'MARKER') !== false) $fails[] = "$k:marker";
        if ($cid > 0 && $k !== 'threw' && $f->paths !== ['clients/services?clientId=7&limit=100']) $fails[] = "$k:path";
        if ($cid === 0 && $f->paths !== []) $fails[] = "$k:asked";
        if (!$r->ok) { try { $r->rows(); $fails[] = "$k:rows-no-throw"; } catch (UcrmServicesNotRead $e) {} }
        try { foreach ($r as $x) {} $fails[] = "$k:iterable"; } catch (\LogicException $e) {}
    }
    return array_values(array_unique($fails));
};
$GLOBALS['MODE'] = 'ok';
$base = $run();
echo 'correct copy: ' . ($base === [] ? 'all ' . count($cases) . ' cases hold' : 'FAIL ' . implode(',', $base)) . "\n";
$bad = $base === [] ? 0 : 1;
foreach (['W7', 'W8', 'W10', 'W11'] as $w) {
    $GLOBALS['MODE'] = $w; $f = $run();
    echo "$w caught by: " . ($f ? implode(',', $f) : 'NOTHING') . "\n";
    if (!$f) $bad++;
}
exit($bad);
