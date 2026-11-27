<?php
declare(strict_types=1);

/**
 * TopicRule — 5.18.107 (root docs/76 §W.2): does the assistant's absolute rule 8, STAY ON DISHNET TOPICS, apply here?
 *
 * Uganda only, and no stored setting reaches it: the brain reads no config key for rule 8 — it has a setter,
 * DishNetAiBrain::setTopicRule(), off until called — and this one method is what each caller asks before calling it.
 * Four callers: the AI reply worker, web_chat.php, tools/ai_eval.php and the root scripts/lib/ai_check.php (behind a
 * method_exists check). Email drafts, Test AI, system health and preflight never call it, so they never get the rule.
 *
 * True when StaffJobsGate::applies (the Uganda tenant), false on any doubt — StaffJobsGate is itself fail-closed, and
 * anything that throws here is false. Reads nothing else; writes nothing; logs nothing. PHP 7.4.
 */
final class TopicRule
{
    public static function applies(array $config, ?string $dataDir): bool
    {
        try {
            if (!class_exists('StaffJobsGate')) require_once __DIR__ . '/StaffJobsGate.php';
            return \StaffJobsGate::applies($config, ($dataDir !== null && $dataDir !== '') ? $dataDir : null) === true;
        } catch (\Throwable $e) {
            return false;
        }
    }
}
