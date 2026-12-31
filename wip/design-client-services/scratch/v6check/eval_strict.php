<?php
$code = 'declare(strict_types=1); final class C2 { public $config; public function t(): string { try { $u = trim($this->config["a"] ?? ""); return "noerr:" . $u; } catch (\Throwable $e) { return "threw"; } } }';
eval($code);
$c = new C2; $c->config = ['a' => 5]; echo "eval strict: ", $c->t(), "\n";
