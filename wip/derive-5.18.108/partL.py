# Part L — 5.18.105's masking still holds (root docs/77 §QF.15.3 QD21; root docs/76 §T.2 and root docs/75 §L.6 before it).
# Carried from wip/derive-5.18.107/partL.py, whose edits are spent (they turned 5.18.106's text into 5.18.107's); its Git
# assertions are reused, re-pointed (wip/derive-5.18.108/MAP.md, partL). LM_HUNKS is kept byte for byte, with
# LM_CONTROL_COMMIT 994d660: the derivation recomputes 5.18.105's hunks exactly as wip/derive-5.18.106/partL.py did
# (994d660 → 7835906, diff -U0, 5.18.105's runtime files, one entry per hunk whose text, its 5.18.105 marker lines aside,
# is not empty) and asserts the script's LM_HUNKS equal to it, with LM_N and LM_LN_N its counts.
# QD21 — the same-file rule re-pointed: of LM_HUNKS' 21 files exactly one is in 5.18.108's delta, webhook.php (its loader
# and LN-16–LN-23), and it holds every one of its entries' masked block once and its old block nowhere, at the pin as at
# 771a3c1, with no line of a masked block among the lines 5.18.108 removes from it; evo_webhook.php and
# cron/wa_watchdog.php (5.18.107's two) rejoin the kept list; the other 20, and lib/SalesFollowupChecks.php, are the same
# file at 771a3c1 and the pin, each kept by sha256; no runtime file of the delta holds an old block, and none but
# webhook.php a masked one; a delta test that holds a block holds it exactly as at 771a3c1 (none does at ba8f787). The
# on-chase precondition's two strings are re-read as lm_w2_strings reads them, at 771a3c1 and the pin (5.18.108 changes
# neither evo_webhook.php nor lib/SalesFollowupChecks.php: the check is carried, its 5.18.107 reason goes).
# QD21 — LM-CA2's reader (LM_PHP's "sinks" mode): a record's stamp is read from received_at too (webhook_log.json's only
# one); a stamp with no zone of its own is read in the plugin's zone — dn_tz() of the installed tree's lib/timezone.php,
# called with no config, as 5.18.106's and 5.18.107's ME_PHP read master's lines — and is undated where that zone cannot
# be read; a stamp that names its zone keeps it (PluginLog's " UTC" suffix included). The positive control: records of
# both sinks' shapes and a log line, planted in memory after the copy, must read late (and the same a second earlier must
# not), or LM-CA2's sinks note says NOT ESTABLISHED. The ground is asserted from Git: public.php applies the zone before
# it runs webhook.php, whose whLog() stamps received_at with date(); master applies it before it includes
# cron_quote_wa.php (its quote_wa entry), whose qwa_log() stamps time with date(); none of them, lib/timezone.php or
# lib/PluginLog.php is in the delta.
# QD21 — the new log lines carry no number (the build review, root docs/77 §QF.13.4): the runtime files that add a log
# call are exactly webhook.php and workers/AiReplyWorker.php, and webhook.php's four added whLog() calls are read off Git
# — their arguments name the event and at most a plan key or fee name ($k); the worker's rest on the review's word. The
# LM block's header says so (the script's own header, which names LM too, is partH's).
# Edits, the LM region only: the header's 5.18.107 paragraph becomes 5.18.108's; LM_LN_N's comment; the W2 comment's
# derivations; lm_count's, lm_expect's and lm_rb1's names of the baseline ($BASELINE_COMMIT or "the baseline", no
# literal); the sinks mode (its comment, $when, $stampOf's keys, $recs, $lines, the control, its echo); lm_after's sinks
# note. Not touched: lm_rb1's "(RB107)" (partR renames the rollback), lm_rb1's call in rb107 (partR), the stage-A call
# site's comment of lm_stage (partT).
import re, hashlib
from d108lib import git, sha_at, delta

LM_CONTROL_FULL = "994d660628cc5b1b42bee648b44b58e389f44bf2"   # 5.18.104's release commit
B105_FULL = "7835906a0e4af49557f7c0eb994cb9129637ca00"          # 5.18.105's release commit (its parent is 994d660)
N_LM_FILES = 21
LM_CHANGED = {"webhook.php": ["loader", "LN-16", "LN-17", "LN-18", "LN-19", "LN-20", "LN-21", "LN-22", "LN-23"]}   # QD21
KEPT_BACK = ["evo_webhook.php", "cron/wa_watchdog.php"]   # 5.18.107's two changed LM files: in the kept list again (QD21)
CHECKS = "lib/SalesFollowupChecks.php"
MARK = re.compile(r"5\.18\.105.{0,40}root docs/74 §")
KIND = {"lib/PluginLog.php": "tail", "tools/sales_followup_report.php": "report", "webhook.php": "loader"}
# QD21, the new log lines: a log call in an added line of a runtime file of the delta; the files that add one; webhook.php's
# whLog() calls and the only variables their arguments may name
LOG_ADD = re.compile(r"log\(|error_log|PluginLog", re.I)
LOG_FILES = ["webhook.php", "workers/AiReplyWorker.php"]
N_WHLOG = 4
WHLOG_VARS = {"$event", "$changeType", "$k"}
NUM = {1: "One", 2: "Two", 3: "Three", 4: "four", 5: "five", 6: "six"}
# QD21's ground at the pin: where each sink's writer runs, the zone applied before it, and the stamp it writes
ZONE_BASIS = [
    ("public.php", "require_once __DIR__ . '/lib/timezone.php'; dn_tz_apply();", "    require __DIR__ . '/webhook.php';"),
    ("cron/master.php", "require_once dirname(__DIR__) . '/lib/timezone.php'; dn_tz_apply();", "include $_m_scriptPath;"),
]
SINK_STAMPS = [("webhook.php", "        'received_at'=> date('Y-m-d H:i:s'),", "    $logFile = $dataDir . '/webhook_log.json';"),
               ("cron_quote_wa.php", "    array_unshift($log, ['time' => date('Y-m-d H:i:s'), 'msg' => $msg]);",
                "    $logFile = $dataDir . '/quote_wa_log.json';")]
QUOTE_WA = r"^    'quote_wa' *=> \['interval' => \d+, *'script' => dirname\(__DIR__\) \. '/cron_quote_wa\.php'\],$"
PLUGINLOG_UTC = "            return gmdate('Y-m-d H:i:s') . ' UTC';"


def hunks(diff):
    out, cur = [], None
    for ln in diff.split("\n"):
        m = re.match(r"@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@", ln)
        if m:
            cur = {"o": [], "n": [], "nstart": int(m.group(3))}
            out.append(cur)
            continue
        if cur is None or ln.startswith("+++") or ln.startswith("---"):
            continue
        if ln.startswith("-"):
            cur["o"].append(ln[1:])
        elif ln.startswith("+"):
            cur["n"].append(ln[1:])
        elif ln.startswith("\\"):
            raise SystemExit("PART L: a hunk at a file's end without its final newline")
    return out


def runs(lines, block):
    if not block:
        return -1
    n, t = len(block), "\n".join(block)
    return sum(1 for i in range(len(lines) - n + 1) if "\n".join(lines[i:i + n]) == t)


def entries_105(repo, plugin, old, new, files):
    """5.18.105's partL computation, old → new (wip/derive-5.18.106/partL.py's, unchanged)."""
    show = lambda c, p: git(repo, "show", f"{c}:{plugin}/{p}").decode()
    entries, blocks, labels = [], [], set()
    for f in sorted(files):
        d = git(repo, "diff", "-U0", "--no-renames", old, new, "--", f"{plugin}/{f}").decode()
        bt, pt = show(old, f).split("\n"), show(new, f).split("\n")
        seen = {}
        for h in hunks(d):
            nb = [l for l in h["n"] if not MARK.search(l)]
            ob = h["o"]
            if any(MARK.search(l) for l in ob):
                raise SystemExit(f"PART L: {f}: a removed line carries 5.18.105's marker")
            if not nb and not ob:
                continue
            if not ob:
                label = KIND.get(f)
            else:
                ids = re.findall(r"LN-\d\d", " ".join(l for l in h["n"] if MARK.search(l)))
                if not ids:
                    top = h["nstart"] - 1
                    for l in reversed(pt[max(0, top - 30):top]):
                        if MARK.search(l):
                            ids = re.findall(r"LN-\d\d", l)
                            break
                label = "+".join(ids) if ids else KIND.get(f)
            if not label:
                raise SystemExit(f"PART L: {f}:{h['nstart']}: a hunk with no LN and no declared kind")
            seen[label] = seen.get(label, 0) + 1
            if seen[label] > 1:
                label = f"{label}#{seen[label]}"
            if label in labels:
                raise SystemExit(f"PART L: the label {label} is used twice")
            labels.add(label)
            c = (runs(bt, ob), runs(bt, nb), runs(pt, ob), runs(pt, nb))
            want = (1 if ob else -1, 0, 0 if ob else -1, 1)
            if c != want:
                raise SystemExit(f"PART L: {f} {label}: the blocks are not unique as LM-G1 counts them ({c}, want {want})")
            sha = lambda b: hashlib.sha256("\n".join(b).encode()).hexdigest() if b else "-"
            entries.append(f"{f}|{label}|{len(ob)}|{sha(ob)}|{len(nb)}|{sha(nb)}")
            blocks.append((f, label, ob, nb))
    return entries, blocks


def diff_lines(repo, plugin, base, pin, f):
    """the lines Git's base → pin diff of f removes and adds, each in order"""
    d = git(repo, "diff", "-U0", "--no-renames", base, pin, "--", f"{plugin}/{f}").decode().split("\n")
    rem = [l[1:] for l in d if l.startswith("-") and not l.startswith("---")]
    add = [l[1:] for l in d if l.startswith("+") and not l.startswith("+++")]
    return rem, add


def calls(line, name):
    """each name( … ) call on one line, its parentheses matched outside PHP strings; a call that does not close refuses"""
    out, i = [], 0
    while True:
        j = line.find(name + "(", i)
        if j < 0:
            return out
        k, dep, q = j + len(name) + 1, 1, None
        while dep:
            if k >= len(line):
                raise SystemExit(f"PART L: a {name}() call does not close on its line: {line.strip()[:80]!r}")
            c = line[k]
            if q:
                if c == "\\":
                    k += 1
                elif c == q:
                    q = None
            elif c in "'\"":
                q = c
            elif c == "(":
                dep += 1
            elif c == ")":
                dep -= 1
            k += 1
        out.append(line[j:k])
        i = k


# ── the texts ──
HEAD_107 = ("# 5.18.107 (root docs/76 §T.2; 5.18.106's root docs/75 §L.6 before it) — 5.18.105's masking still holds: the list is\n"
            "# 5.18.105's, kept byte for byte, and derive107.py asserts it equal to Git's 994d660 → 7835906 diff, recomputed as\n"
            "# above (7835906 was 5.18.105's pin). Two of its 21 files are in 5.18.107's delta — evo_webhook.php (LN-01) and\n"
            "# cron/wa_watchdog.php (LN-08) — each with every one of its entries' masked block once and its old block nowhere, at\n"
            "# the pin as at bf29cbd; the other 19, lib/SalesFollowupChecks.php too, are the same file at bf29cbd and at the\n"
            "# pin (PREV_KEPT holds them by sha256); no runtime file of the delta holds an old block. LM-G1's control is fixed:\n"
            "# 994d660 (LM_CONTROL_COMMIT, below), where each old block reads once and each new block nowhere — since 5.18.105 the\n"
            "# masked lines stand in every release, so a control on $BASELINE_COMMIT would refuse. The masked form is required at\n"
            "# the pin, at $BASELINE_COMMIT and as installed (LM-G1), after the copy (LM-CA1, LM-ON) and after a rollback to\n"
            "# $BASELINE_COMMIT (LM-RB1).\n")
HEAD_108 = ("# 5.18.108 (root docs/77 §QF.15.3 QD21; root docs/76 §T.2 and root docs/75 §L.6 before it) — 5.18.105's masking still\n"
            "# holds: the list is 5.18.105's, kept byte for byte, and derive108.py asserts it equal to Git's 994d660 → 7835906\n"
            "# diff, recomputed as above (7835906 was 5.18.105's pin). {one} of its {nf} files is in 5.18.108's delta — {wf}, its\n"
            "# {labels} — with every one of its {ne} entries' masked block once and its old block nowhere, at the pin\n"
            "# as at {b7}, and no line of a masked block among the lines 5.18.108 removes from it. The other {nk}, and\n"
            "# lib/SalesFollowupChecks.php, are the same file at {b7} and at the pin (PREV_KEPT holds them by sha256) —\n"
            "# {kb}, which 5.18.107 changed, among them. No runtime file of the\n"
            "# delta holds an old block, and none but {wf} a masked one. 5.18.108 adds log lines LM cannot see — it\n"
            "# counts 5.18.105's blocks, never a new line — in {lf}: by the build\n"
            "# review (root docs/77 §QF.13.4) they carry no number, neither a person's nor a price. {wf}'s {nw} new\n"
            "# whLog() lines name the event and at most a plan key or a fee name (derive108.py reads their arguments off\n"
            "# Git); the worker's rest on that review's word. LM-G1's control is fixed: 994d660 (LM_CONTROL_COMMIT, below), where\n"
            "# each old block reads once and each new block nowhere — since 5.18.105 the masked lines stand in every release, so a\n"
            "# control on $BASELINE_COMMIT would refuse. The masked form is required at the pin, at $BASELINE_COMMIT and as\n"
            "# installed (LM-G1), after the copy (LM-CA1, LM-ON) and after a rollback to $BASELINE_COMMIT (LM-RB1).\n")
LNN_107 = "     # of them, the masked log lines (an LN, with an old block): masked since 5.18.105, kept so by 5.18.106 and 5.18.107\n"
LNN_108 = "     # of them, the masked log lines (an LN, with an old block): masked since 5.18.105, kept so by 5.18.106, 5.18.107 and 5.18.108\n"
W2_107 = ("# exactly once. Each derivation asserted that this reading gives the strings it read (derive105.py, derive106.py,\n"
          "# derive107.py — at bf29cbd and the pin: 5.18.107 changes evo_webhook.php).\n")
W2_108 = ("# exactly once. Each derivation asserted that this reading gives the strings it read (derive105.py, derive106.py,\n"
          "# derive107.py, derive108.py — at {b7} and the pin; 5.18.108 changes neither evo_webhook.php nor\n"
          "# lib/SalesFollowupChecks.php, so the reading is carried as it stands).\n")
LMC_107 = "# lm_count pin|base|control|inst — every entry counted in its file: the pin's, $BASELINE_COMMIT's (bf29cbd) or the\n"
LMC_108 = "# lm_count pin|base|control|inst — every entry counted in its file: the pin's, $BASELINE_COMMIT's or the\n"
LME_107 = "# lm_expect pin|control — what each entry must read: \"pin\", the masked form — in the pin, in bf29cbd and installed,\n"
LME_108 = "# lm_expect pin|control — what each entry must read: \"pin\", the masked form — in the pin, at the baseline and installed,\n"
RB1_NAME = "# lm_rb1 — LM-RB1, after the put-back (RB107): "    # its "(RB107)" is partR's to rename
RB1_107 = ("inverted since 5.18.106 (root docs/75 §L.6), as in 5.18.106 (root docs/76\n"
           "# §T.2) — 5.18.105's masking still holds: the installed text holds each entry's new block once and its old block\n"
           "# nowhere, counted as blocks, since bf29cbd carries the masked lines too; a rollback to it brings no number back\n"
           "# into a log line.\n")
RB1_108 = ("inverted since 5.18.106 (root docs/75 §L.6), as in 5.18.106 and 5.18.107\n"
           "# (root docs/76 §T.2; root docs/77 §QF.15.3 QD21) — 5.18.105's masking still holds: the installed text holds each\n"
           "# entry's new block once and its old block nowhere, counted as blocks, since $BASELINE_COMMIT carries the masked lines\n"
           "# too; a rollback to it brings no number back into a log line.\n")

# the sinks mode (QD21): its head and its echo bound it; every anchor below is asserted once inside that slice
SINKS_HEAD = "    case 'sinks':  // sinks COPYUNIX PHPLOG PDD PLUGINROOT — LM-CA2:"
SINKS_END = "        echo implode(' ', $out), ' sinks=', implode(',', $s);\n        break;\n"
SINKS_COMMENT_END = "                   // its output field. Counts only.\n"
SINKS_COMMENT_ADD = (
    "                   // 5.18.108 (root docs/77 §QF.15.3 QD21): a record's stamp is read from received_at too —\n"
    "                   // webhook_log.json's only one; a stamp that names no zone is read in the plugin's zone — dn_tz() of\n"
    "                   // PLUGINROOT's lib/timezone.php, called with no config: the zone public.php applies before it runs\n"
    "                   // webhook.php, and master before cron_quote_wa.php — and is undated where that zone cannot be read,\n"
    "                   // never read in this process's own zone; a stamp that names its zone keeps it (a log line's \" UTC\"\n"
    "                   // too, as PluginLog writes it when it cannot read the zone). The positive control (\"control=held\"):\n"
    "                   // records of both sinks' shapes and a log line, planted in memory and never written, stamped with no\n"
    "                   // zone in that zone at the first second counted, read late, and the same stamped a second earlier do\n"
    "                   // not; otherwise \"control=not\", and the sinks' counts judge nothing.\n")
WHEN_107 = ("        $when = function ($v) {\n"
            "            if (is_int($v) || (is_string($v) && ctype_digit($v))) { $v = (int)$v; return $v > 100000000000 ? intdiv($v, 1000) : $v; }\n"
            "            if (!is_string($v) || trim($v) === '') return null;\n"
            "            $t = strtotime($v); return $t === false ? null : $t;\n"
            "        };\n")
WHEN_108 = ("        $z = null; $tz = '?absent';\n"
            "        if (is_file($proot . '/lib/timezone.php')) {\n"
            "            try { require_once $proot . '/lib/timezone.php'; $tz = dn_tz(); $z = new DateTimeZone($tz); }\n"
            "            catch (Throwable $e) { $z = null; $tz = '?' . get_class($e); }\n"
            "        }\n"
            "        $when = function ($v) use ($z) {\n"
            "            if (is_int($v) || (is_string($v) && ctype_digit($v))) { $v = (int)$v; return $v > 100000000000 ? intdiv($v, 1000) : $v; }\n"
            "            if (!is_string($v) || trim($v) === '') return null;\n"
            "            $q = date_parse($v);\n"
            "            if (!is_array($q) || (int)($q['error_count'] ?? 1) > 0) return null;\n"
            "            try {\n"
            "                if (!empty($q['is_localtime'])) return (new DateTime($v))->getTimestamp();   // the stamp names its zone\n"
            "                return $z === null ? null : (new DateTime($v, $z))->getTimestamp();          // no zone: the plugin's, or undated\n"
            "            } catch (Throwable $e) { return null; }\n"
            "        };\n")
KEYS_107 = "            foreach (['time', 'timestamp', 'ts', 'created_at', 'at', 'date', 'logged_at', 'when'] as $k) {\n"
KEYS_108 = "            foreach (['time', 'timestamp', 'ts', 'created_at', 'at', 'date', 'logged_at', 'when', 'received_at'] as $k) {\n"
JSON_LOOP_107 = ("            $k = 0; $h = 0; $u = 0;\n"
                 "            foreach ($d as $r) {\n"
                 "                if (!is_array($r)) continue;\n"
                 "                [$ts, $key] = $stampOf($r);\n"
                 "                if ($ts === null) { $u++; continue; }\n"
                 "                if ($ts < $from) continue;\n"
                 "                $k++; unset($r[$key]);\n"
                 "                if (preg_match($long, (string)json_encode($r, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE))) $h++;\n"
                 "            }\n"
                 "            $s[] = $n . ':' . $k . '/' . $h . ($u ? '/undated' . $u : '');\n")
JSON_LOOP_108 = ("            [$k, $h, $u] = $recs($d);\n"
                 "            $s[] = $n . ':' . $k . '/' . $h . ($u ? '/undated' . $u : '');\n")
LINE_LOOP_107 = ("            $k = 0; $h = 0;\n"
                 "            foreach (explode(\"\\n\", $x) as $ln) {\n"
                 "                if (!preg_match('/^\\[?(\\d{4}-\\d{2}-\\d{2}[ T]\\d{2}:\\d{2}:\\d{2}[^\\]\\s]*)\\]?\\s?(.*)$/', $ln, $mm)) continue;\n"
                 "                $ts = $when($mm[1]);\n"
                 "                if ($ts === null || $ts < $from) continue;\n"
                 "                $k++; if (preg_match($long, $mm[2])) $h++;\n"
                 "            }\n"
                 "            $s[] = $n . ':' . $k . '/' . $h;\n")
LINE_LOOP_108 = ("            [$k, $h] = $lines($x);\n"
                 "            $s[] = $n . ':' . $k . '/' . $h;\n")
OUT_107 = "            return [null, null];\n        };\n        $out = [];\n"
OUT_108 = ("            return [null, null];\n        };\n"
           "        $recs = function (array $d) use ($stampOf, $from, $long) {   // records: [late, of them with a long run, undated]\n"
           + JSON_LOOP_107.rsplit("            $s[] = ", 1)[0] +
           "            return [$k, $h, $u];\n"
           "        };\n"
           "        $lines = function (string $x) use ($when, $from, $long) {   // log lines: [late, of them with a long run]\n"
           "            $k = 0; $h = 0;\n"
           "            foreach (explode(\"\\n\", $x) as $ln) {\n"
           "                if (!preg_match('/^\\[?(\\d{4}-\\d{2}-\\d{2}[ T]\\d{2}:\\d{2}:\\d{2}[^\\]\\s]*(?: UTC)?)\\]?\\s?(.*)$/', $ln, $mm)) continue;\n"
           "                $ts = $when($mm[1]);\n"
           "                if ($ts === null || $ts < $from) continue;\n"
           "                $k++; if (preg_match($long, $mm[2])) $h++;\n"
           "            }\n"
           "            return [$k, $h];\n"
           "        };\n"
           "        $ctl = 'not';   // the positive control (QD21): planted in memory, never written\n"
           "        if ($z !== null) {\n"
           "            $at = function (int $t) use ($z): string { return (new DateTime('@' . $t))->setTimezone($z)->format('Y-m-d H:i:s'); };\n"
           "            $in = $at($from); $early = $at($from - 1);\n"
           "            if ($recs([['received_at' => $in], ['time' => $in]]) === [2, 0, 0] && $recs([['received_at' => $early], ['time' => $early]]) === [0, 0, 0]\n"
           "                && $lines('[' . $in . '] control') === [1, 0] && $lines('[' . $early . '] control') === [0, 0]) $ctl = 'held';\n"
           "        }\n"
           "        $out = [];\n")
ECHO_107 = "        echo implode(' ', $out), ' sinks=', implode(',', $s);\n"
ECHO_108 = "        echo implode(' ', $out), ' tz=', $tz, ' control=', $ctl, ' sinks=', implode(',', $s);\n"

# lm_after's sinks note (QD21)
LOCAL_107 = "  local c g d w cu pl o s\n"
LOCAL_108 = "  local c g d w cu pl o s tz\n"
NOTE_107 = ("  s=\"$(qf_kv \"$o\" sinks)\"\n"
            "  note \"$c the sinks the masked lines write, records stamped 60 s or more after the copy and of them those holding a run of 9 or more digits (records/with-digits; a note — other values there may be long numbers that are not a person's; the suite and the rehearsal are the strict checks): $(printf '%s' \"$s\" | tr ',' ' ')\"\n")
NOTE_108 = ("  s=\"$(qf_kv \"$o\" sinks)\"; tz=\"$(qf_kv \"$o\" tz)\"\n"
            "  # 5.18.108 (root docs/77 §QF.15.3 QD21): the sinks' counts stand only where the reader's positive control held —\n"
            "  # records of both sinks' shapes and a log line, planted in memory and never written, stamped with no zone in the\n"
            "  # plugin's zone at the first second counted, read late, and the same a second earlier do not; otherwise NOT\n"
            "  # ESTABLISHED, the counts printed and judging nothing\n"
            "  if [ \"$(qf_kv \"$o\" control)\" = \"held\" ]; then\n"
            "    note \"$c the sinks the masked lines write, records stamped 60 s or more after the copy and of them those holding a run of 9 or more digits (records/with-digits; a stamp that names no zone read in the plugin's zone, $tz, and the reader's control held: a record of each sink's shape and a log line, planted in memory, read late stamped at the first second counted and not a second earlier; a note — other values there may be long numbers that are not a person's; the suite and the rehearsal are the strict checks): $(printf '%s' \"$s\" | tr ',' ' ')\"\n"
            "  else note \"$c the sinks the masked lines write: NOT ESTABLISHED — the plugin's zone could not be read or the reader's control did not hold (zone ${tz:-not reported}): a record planted in memory, stamped with no zone at the first second counted, must read late and one a second earlier must not, so these counts judge nothing: $(printf '%s' \"$s\" | tr ',' ' ')\"; fi\n")


def apply(doc, ctx):
    repo, plugin, base, pin = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"]
    show = lambda c, p: git(repo, "show", f"{c}:{plugin}/{p}").decode()
    added, changed, kept = ctx["added"], ctx["changed"], ctx["kept"]
    d108 = sorted(set(added) | set(changed))
    if (ctx["v_old"], ctx["v_new"]) != ("5.18.107", "5.18.108"):
        raise SystemExit("PART L: the releases are not 5.18.107 → 5.18.108 — the texts below name them")
    b7 = base[:7]
    if git(repo, "rev-parse", B105_FULL + "^").decode().strip() != LM_CONTROL_FULL:
        raise SystemExit("PART L: 7835906's parent is not 994d660 — LM-G1's control would be wrong")

    # ── LM_HUNKS: 5.18.105's list, byte for byte, as Git's 994d660 → 7835906 diff gives it ──
    a105, c105 = delta(repo, LM_CONTROL_FULL, B105_FULL, plugin)
    rt105 = [f for f in c105 if not f.startswith("tests/") and f not in ("SAFETY.md", "manifest.json")]
    entries, blocks = entries_105(repo, plugin, LM_CONTROL_FULL, B105_FULL, rt105)
    head = "LM_HUNKS=\"$(cat <<'HUNKS'\n"
    if doc.t.count(head) != 1:
        raise SystemExit("PART L: LM_HUNKS' heredoc is not found once")
    i = doc.t.index(head) + len(head)
    j = doc.t.index("\nHUNKS\n)\"\n", i)
    if doc.t[i:j] != "\n".join(entries):
        raise SystemExit("PART L: the script's LM_HUNKS is not Git's 994d660 → 7835906 diff, entry for entry")
    ln_n = sum(1 for e in entries if e.split("|")[1].startswith("LN-") and e.split("|")[2] != "0")
    doc.must(f"\nHUNKS\n)\"\nLM_N={len(entries)}        # the entries above\n", 1, why="LM_N is the list's count")
    lmf = sorted({e.split("|")[0] for e in entries})
    if len(lmf) != N_LM_FILES or any(f not in rt105 for f in lmf):
        raise SystemExit(f"PART L: LM_HUNKS names {len(lmf)} files, not {N_LM_FILES} of 5.18.105's runtime files")

    # ── QD21: exactly webhook.php changes — masked at the pin as at 771a3c1, no masked line removed; the other 20 kept ──
    in_delta = sorted(set(lmf) & set(d108))
    if in_delta != sorted(LM_CHANGED) or any(f not in changed for f in in_delta):
        raise SystemExit(f"PART L: 5.18.108 changes LM files {in_delta}, not exactly {sorted(LM_CHANGED)} (changed)")
    for f, lns in LM_CHANGED.items():
        mine = [(g, label, ob, nb) for g, label, ob, nb in blocks if g == f]
        if sorted(x[1] for x in mine) != sorted(lns):
            raise SystemExit(f"PART L: {f}'s LM entries are {[x[1] for x in mine]}, not {lns}")
        for c in (base, pin):
            t = show(c, f).split("\n")
            for g, label, ob, nb in mine:
                got = (runs(t, ob), runs(t, nb))
                if got != ((0 if ob else -1), 1):
                    raise SystemExit(f"PART L: {f} {label} at {c[:7]}: old/new runs {got}, not the masked form")
        rem, _ = diff_lines(repo, plugin, base, pin, f)
        hit = sorted({l for _, _, _, nb in mine for l in nb} & set(rem))
        if hit:
            raise SystemExit(f"PART L: 5.18.108 removes from {f} a line of a masked block: {hit[0][:80]!r}")
    for f in KEPT_BACK:
        if f in d108 or f not in kept or f not in lmf:
            raise SystemExit(f"PART L: {f} is not an LM file back in the kept list (QD21)")
    for f in [x for x in lmf if x not in LM_CHANGED] + [CHECKS]:
        if f not in kept or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART L: {f} is not kept by sha256, or differs between {b7} and the pin")
    held_in_tests = []
    for f in d108:
        pt = show(pin, f).split("\n")
        bt = show(base, f).split("\n") if f in changed else []
        for g, label, ob, nb in blocks:
            got = (runs(pt, ob) if ob else 0, runs(pt, nb))
            if got == (0, 0):
                continue
            if not f.startswith("tests/"):
                if got[0] != 0:
                    raise SystemExit(f"PART L: 5.18.108's {f} holds LM's old {g} {label} block at the pin")
                if f != g:
                    raise SystemExit(f"PART L: 5.18.108's {f} holds LM's masked {g} {label} block, outside its own file")
                continue
            was = (runs(bt, ob) if ob else 0, runs(bt, nb)) if bt else (0, 0)
            if got != was:
                raise SystemExit(f"PART L: 5.18.108's test {f} holds LM's {g} {label} block {got}, not as at {b7} {was}")
            held_in_tests.append(f"{f}:{g}:{label}")
    ctx.update(lm_n=len(entries), lm_ln_n=ln_n, lm_files=lmf, lm_held_in_tests=held_in_tests)

    # ── QD21: the new log lines — which runtime files add a log call, and what webhook.php's whLog() calls name ──
    rt = [f for f in d108 if not f.startswith("tests/") and f not in ("SAFETY.md", "manifest.json")]
    adds = {}
    for f in rt:
        a = show(pin, f).split("\n") if f in added else diff_lines(repo, plugin, base, pin, f)[1]
        a = [l for l in a if not l.lstrip().startswith(("//", "*", "/*", "#"))]
        if any(LOG_ADD.search(l) for l in a):
            adds[f] = a
    if sorted(adds) != sorted(LOG_FILES):
        raise SystemExit(f"PART L: the runtime files of the delta that add a log call are {sorted(adds)}, not {LOG_FILES}")
    wh = [c for l in adds["webhook.php"] for c in calls(l, "whLog")]
    if len(wh) != N_WHLOG:
        raise SystemExit(f"PART L: webhook.php adds {len(wh)} whLog() calls, not {N_WHLOG}")
    for c in wh:
        v = set(re.findall(r"\$[A-Za-z_]\w*", c))
        if not v <= WHLOG_VARS or not ({"$event", "$changeType"} & v):
            raise SystemExit(f"PART L: a whLog() call 5.18.108 adds names {sorted(v)}, beyond the event and a key: {c[:90]!r}")

    # ── QD21's ground: both sinks stamp with date() in the plugin's zone; a PluginLog stamp it cannot zone says UTC ──
    for f, zl, after in ZONE_BASIS:
        t = show(pin, f)
        if f in d108 or t.count(zl) != 1 or t.count(after) != 1 or not t.index(zl) < t.index(after):
            raise SystemExit(f"PART L: {f} does not apply the plugin's zone once before {after.strip()!r}, or is in the delta")
    if not re.search(QUOTE_WA, show(pin, "cron/master.php"), re.M):
        raise SystemExit("PART L: master's table does not run cron_quote_wa.php as quote_wa")
    for f, stamp, sink in SINK_STAMPS:
        for c in (base, pin):
            t = show(c, f)
            if t.count(stamp) != 1 or t.count(sink) != 1:
                raise SystemExit(f"PART L: {f} at {c[:7]} does not stamp its sink with date() once as LM-CA2 reads it")
    for f in ("lib/timezone.php", "cron_quote_wa.php", "public.php", "cron/master.php", "lib/PluginLog.php"):
        if f in d108:
            raise SystemExit(f"PART L: {f} is in 5.18.108's delta — QD21's zone reading would need re-reading")
    tzp = show(pin, "lib/timezone.php")
    if tzp.count("    function dn_tz(?array $config = null): string\n") != 1 or tzp.count("if (!function_exists('dn_tz')) {") != 1:
        raise SystemExit("PART L: lib/timezone.php's dn_tz(), as the sinks reader calls it, is not there once")
    if show(pin, "lib/PluginLog.php").count(PLUGINLOG_UTC) != 1:
        raise SystemExit("PART L: lib/PluginLog.php no longer writes ' UTC' after a stamp it cannot zone — the line reader's "
                         "UTC suffix would read nothing")

    # ── the on-chase precondition's two strings, at 771a3c1 and the pin ──
    for f in ("evo_webhook.php", CHECKS):
        if f in d108:
            raise SystemExit(f"PART L: 5.18.108 changes {f} — the W2 comment says it does not")
    chk = show(pin, CHECKS)
    w2_line = r' *if \(strpos\(\$src, "([^"]+)"\) === false \|\| strpos\(\$src, "([^"]+)"\) === false\) \{'
    rng, on = [], False
    for ln in chk.split("\n"):
        if not on:
            if re.fullmatch(r" *case 'chase':", ln):
                on = True
                rng.append(ln)
        else:
            rng.append(ln)
            if re.match(r" *case '", ln):
                on = False
    hits = [ln for ln in rng if re.fullmatch(w2_line, ln)]
    if len(hits) != 1:
        raise SystemExit("PART L: the on-chase precondition's line is not found once in lib/SalesFollowupChecks.php")
    w2 = [s.replace("\\$", "$") for s in re.fullmatch(w2_line, hits[0]).groups()]
    for c in (base, pin):
        ev = show(c, "evo_webhook.php").split("\n")
        for s in w2:
            if sum(1 for l in ev if s in l) != 1:
                raise SystemExit(f"PART L: a W2 string is not on exactly one line of evo_webhook.php at {c[:7]}")
    doc.must("lm_w2_strings() {\n", 1)

    # ── the texts ──
    wf = sorted(LM_CHANGED)[0]
    lns = [x for x in LM_CHANGED[wf] if x.startswith("LN-")]
    if lns != [f"LN-{n}" for n in range(int(lns[0][3:]), int(lns[-1][3:]) + 1)]:
        raise SystemExit("PART L: webhook.php's LNs are not one run, as the header names them")
    labels = ("loader and " if "loader" in LM_CHANGED[wf] else "") + f"{lns[0]}–{lns[-1]}"
    doc.sub(HEAD_107, HEAD_108.format(one=NUM[len(LM_CHANGED)], nf=len(lmf), wf=wf, labels=labels, ne=len(LM_CHANGED[wf]),
                                      b7=b7, nk=len(lmf) - len(LM_CHANGED), kb=" and ".join(KEPT_BACK),
                                      lf=" and ".join(LOG_FILES), nw=NUM[len(wh)]), why="LM header (QD21)")
    doc.sub(f"LM_LN_N={ln_n}" + LNN_107, f"LM_LN_N={ln_n}" + LNN_108, why="LM_LN_N's comment")
    doc.sub(W2_107, W2_108.format(b7=b7), why="W2 comment: derive108.py, neither file changes")
    doc.sub(LMC_107, LMC_108, why="lm_count's baseline: $BASELINE_COMMIT, no literal")
    doc.sub(LME_107, LME_108, why="lm_expect's baseline, no literal")
    doc.sub(RB1_NAME + RB1_107, RB1_NAME + RB1_108, why="LM-RB1's comment ((RB107) left for partR)")

    # ── LM-CA2's reader: received_at, the plugin's zone, the positive control (QD21) ──
    if doc.t.count(SINKS_HEAD) != 1 or doc.t.count(SINKS_END) != 1:
        raise SystemExit("PART L: the sinks mode's head or its echo is not found once")
    i = doc.t.index(SINKS_HEAD)
    sl = doc.t[i:doc.t.index(SINKS_END, i) + len(SINKS_END)]
    if sl.count("    case '") != 1:
        raise SystemExit("PART L: the sinks mode is not one case between its head and its echo")
    for old in (SINKS_COMMENT_END, WHEN_107, KEYS_107, JSON_LOOP_107, LINE_LOOP_107, OUT_107, ECHO_107):
        if sl.count(old) != 1:
            raise SystemExit(f"PART L: the sinks mode does not hold, once: {old[:80]!r}")
    doc.sub(SINKS_COMMENT_END, SINKS_COMMENT_END + SINKS_COMMENT_ADD, why="the sinks mode's comment (QD21)")
    doc.sub(WHEN_107, WHEN_108, why="LM-CA2: a zone-less stamp in the plugin's zone, else undated (QD21)")
    doc.sub(KEYS_107, KEYS_108, why="LM-CA2: received_at (QD21)")
    # the two loops become calls before the closures that hold their text are inserted (each anchor counted once)
    doc.sub(JSON_LOOP_107, JSON_LOOP_108, why="LM-CA2: the records read by $recs, the control's reader (QD21)")
    doc.sub(LINE_LOOP_107, LINE_LOOP_108, why="LM-CA2: the log lines read by $lines, the control's reader (QD21)")
    doc.sub(OUT_107, OUT_108, why="LM-CA2: $recs, $lines and the positive control (QD21)")
    doc.sub(ECHO_107, ECHO_108, why="LM-CA2: the zone and the control reported (QD21)")
    doc.sub(LOCAL_107, LOCAL_108, why="lm_after: tz")
    doc.sub(NOTE_107, NOTE_108, why="LM-CA2's sinks note: NOT ESTABLISHED unless the control held (QD21)")

    # ── the result ──
    doc.must(head + "\n".join(entries) + "\nHUNKS\n)\"\n", 1, why="LM_HUNKS kept byte for byte")
    doc.must(f"LM_CONTROL_COMMIT=\"{LM_CONTROL_FULL}\"", 1)
    doc.must("$(lm_expect pin)", 5, why="the masked form: LM-G1 three times, LM-CA1/LM-ON, LM-RB1")
    doc.must(RB1_NAME + RB1_108, 1, why="lm_rb1's name left for partR")
    doc.must("'when', 'received_at'] as $k) {", 1, why="$stampOf reads received_at")
    doc.must("$recs(", 3, why="the records loop and the control's two")
    doc.must("$lines(", 3, why="the log lines loop and the control's two")
    doc.must("' tz=', $tz, ' control=', $ctl, ' sinks='", 1)
    doc.must('  if [ "$(qf_kv "$o" control)" = "held" ]; then\n', 1)
    doc.must("lm_after   # LM-CA1", 1, why="stage R's call, unchanged")
    a = doc.t.index("# ── 5.18.105: the masked lines (LM; root docs/74 §H.4.5)")
    b = doc.t.index("\n}\n", doc.t.index("lm_rb1() {\n")) + 3
    reg = doc.t[a:b]
    for s in ("derive107.py asserts it equal", "5.18.107's delta", "evo_webhook.php (LN-01)", "bf29cbd", "(LN-08) — each with",
              "5.18.107 changes evo_webhook.php", "kept so by 5.18.106 and 5.18.107\n", "strtotime(", "ME_PHP"):
        if s in reg:
            raise SystemExit(f"PART L: {s!r} is left in the LM region")
