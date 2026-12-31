<?php
declare(strict_types=1);
// Scratch: the getCrm() lines copied verbatim into a plain function. PHP 8.3.6 only.
class CrmApiClient { public function __construct(string $u, string $k) {} }
function builtPlain(array $config): string {
    $built = 'no';
    try {
            $url = trim($this->config['crm_base_url'] ?? $this->config['ucrm_base_url'] ?? '');
            $key = trim($this->config['crm_api_key'] ?? $this->config['ucrm_api_key'] ?? '');
            if ($url && $key) {
                $built = 'yes';
            }
    } catch (\Throwable $e) { return 'no (' . get_class($e) . ')'; }
    return $built;
}
final class Holder { public $config; public function __construct(array $c) { $this->config = $c; }
    public function built(): string { $built = 'no';
        try {
            $url = trim($this->config['crm_base_url'] ?? $this->config['ucrm_base_url'] ?? '');
            $key = trim($this->config['crm_api_key'] ?? $this->config['ucrm_api_key'] ?? '');
            if ($url && $key) {
                $built = 'yes';
            }
        } catch (\Throwable $e) {}
        return $built; } }
$set = ['crm_base_url' => 'https://x.invalid', 'crm_api_key' => 'k'];
echo 'plain function, both set: ', builtPlain($set), "\n";
echo 'class method, both set: ', (new Holder($set))->built(), "\n";
