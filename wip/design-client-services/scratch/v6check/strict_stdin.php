<?php
declare(strict_types=1);
final class Cfg { public $config; public $crm = null;
  public function built(): string {
    try {
            $url = trim($this->config['crm_base_url'] ?? $this->config['ucrm_base_url'] ?? '');
            $key = trim($this->config['crm_api_key'] ?? $this->config['ucrm_api_key'] ?? '');
            if ($url && $key) {
                $this->crm = true;
            }
    } catch (\Throwable $e) {}
    return $this->crm ? 'yes' : 'no';
  } }
$c = new Cfg; $c->config = ['crm_base_url' => 5, 'crm_api_key' => 'k']; echo "int url: ", $c->built(), "\n";
$c = new Cfg; $c->config = ['crm_base_url' => 'u', 'crm_api_key' => 'k']; echo "both: ", $c->built(), "\n";
// a reader-wide effect: a plugin-style function with an int param, called with a numeric string
function takesInt(int $n): int { return $n; }
try { echo "takesInt('5'): ", takesInt('5'), "\n"; } catch (\TypeError $e) { echo "takesInt('5'): TypeError\n"; }
