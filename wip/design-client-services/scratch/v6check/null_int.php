<?php
final class R { public static function read($crm, int $clientId): string { try { return "in"; } catch (\Throwable $e) { return "caught"; } } }
foreach ([null, '12', 'abc', 12.0] as $v) {
  try { echo var_export($v, true), ' -> ', R::read(null, $v), "\n"; } catch (\TypeError $e) { echo var_export($v, true), " -> TypeError outside read()\n"; }
}
