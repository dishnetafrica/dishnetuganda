# Part L — 5.18.105's masking still holds (root docs/81 §R.6.3 RD18; root docs/77 §QF.15.3 QD21, root docs/76 §T.2 and
# root docs/75 §L.6 before it). Carried from wip/derive-5.18.108/partL.py, whose edits are spent (they turned 5.18.107's
# text into 5.18.108's: the header, LM-CA2's sinks reader with its zone and positive control — now asserted as text);
# its Git assertions are reused, re-pointed (wip/derive-5.18.109/MAP.md, partL). LM_HUNKS is kept byte for byte, with
# LM_CONTROL_COMMIT 994d660: the derivation recomputes 5.18.105's hunks exactly as wip/derive-5.18.106/partL.py did
# (994d660 → 7835906, diff -U0, 5.18.105's runtime files) and asserts the script's LM_HUNKS equal to it.
# RD18 — the same-file rule re-pointed: none of LM_HUNKS' 21 files is in 5.18.109's delta but lib/WaAutoReplyService.php
# (cut 2, F-AC1: changed outside its masked block LN-04, which reads masked at 3767406 and the pin, asserted); webhook.php (changed by
# 5.18.108) rejoins the kept list; all 21, and lib/SalesFollowupChecks.php, are the same file at 3767406 and the pin, each
# kept by sha256; no runtime file of the delta holds an old block or a masked one; a delta test that holds a block holds it
# exactly as at 3767406 (none does at cut 1). The on-chase precondition's two strings are re-read at 3767406 and the pin.
# The new log lines (MAP partL "Added"): the runtime files of the delta that add a log call — the pattern widened to
# WinBack's closure calls, ($this->log)( — are exactly lib/WinBack.php and workers/AiReplyWorker.php, and every
# variable their added log lines name is read off Git against an allowed set: the worker's name the conversation id, two
# counts and a fixed code ($convId, $odd, $live, $why), $e only as catch (\Throwable $e) and get_class($e), never a
# message; WinBack's name counts ($c[…]) and, on its new skip line, a uCRM client id ($clientId), as its held and sent
# lines already did at 3767406 — $page, $first and $sig only as conditions. An unexpected variable, or a message read on
# such a line, refuses. The LM block's header says so (the script's own header, which names LM too, is partH's).
# LM-CA2's sinks reader (5.18.108's QD21) is carried: its ground — the zone applied before each sink's writer, the two
# date() stamps, dn_tz(), PluginLog's " UTC" — is re-asserted at 3767406 and the pin.
# Edits, the LM region only: the header's 5.18.108 paragraph becomes 5.18.109's; LM_LN_N's comment; the W2 comment;
# lm_rb1's history (its "(RB108)" is partR's to rename).
import re, hashlib
from d109lib import git, sha_at, delta

LM_CONTROL_FULL = "994d660628cc5b1b42bee648b44b58e389f44bf2"   # 5.18.104's release commit
B105_FULL = "7835906a0e4af49557f7c0eb994cb9129637ca00"          # 5.18.105's release commit (its parent is 994d660)
N_LM_FILES = 21
KEPT_BACK = ["webhook.php"]   # 5.18.108's one changed LM file: in the kept list again (RD18)
CHECKS = "lib/SalesFollowupChecks.php"
LM_IN_DELTA = ["lib/WaAutoReplyService.php"]   # cut 2: F-AC1 changes it outside its masked block (LN-04), asserted below
MARK = re.compile(r"5\.18\.105.{0,40}root docs/74 §")
KIND = {"lib/PluginLog.php": "tail", "tools/sales_followup_report.php": "report", "webhook.php": "loader"}
# the new log lines: a log call in an added line of a runtime file of the delta — log( and WinBack's ($this->log)( —
# the files that add one, and the variables each file's added log lines may name
LOG_ADD = re.compile(r"log\)?\(|error_log|PluginLog", re.I)
LOG_VARS = {"lib/WinBack.php": {"$this", "$c", "$clientId", "$page", "$first", "$sig"},
            "workers/AiReplyWorker.php": {"$this", "$convId", "$e", "$odd", "$live", "$why", "$refused"}}
LOG_E_FORMS = ("catch (\\Throwable $e)", "get_class($e)")
# the variables a log line may only test, never print (as WinBack's paging guards and the worker's refusal flag read them)
COND_ONLY = {"lib/WinBack.php": {"$page", "$first", "$sig"}, "workers/AiReplyWorker.php": {"$refused"}}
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
HEAD_FIRST = "# 5.18.108 (root docs/77 §QF.15.3 QD21; root docs/76 §T.2 and root docs/75 §L.6 before it) — 5.18.105's masking still"
HEAD_LAST = "# installed (LM-G1), after the copy (LM-CA1, LM-ON) and after a rollback to $BASELINE_COMMIT (LM-RB1)."
HEAD_109 = ("5.18.109 (root docs/81 §R.6.3 RD18; root docs/77 §QF.15.3 QD21, root docs/76 §T.2 and root docs/75 §L.6 before it) — "
            "5.18.105's masking still holds: the list is 5.18.105's, kept byte for byte, and derive109.py asserts it equal to "
            "Git's 994d660 → 7835906 diff, recomputed as above (7835906 was 5.18.105's pin). Of its {nf} files only "
            "lib/WaAutoReplyService.php is in 5.18.109's delta — its balance answer changes (root docs/82 §AC.16), and its "
            "masked block stands once at the pin and its old block nowhere, as at {b7} (derive109.py asserts it); the other "
            "{nf1}, and lib/SalesFollowupChecks.php, are the same file at {b7} and at the pin (PREV_KEPT holds them by sha256) — "
            "webhook.php, which 5.18.108 changed, among them. No other runtime file of the delta holds an old block or a masked "
            "one. 5.18.109 adds log lines LM cannot see — it counts 5.18.105's blocks, never a new line — in "
            "{lf}: they name no phone number, no name and no price. The worker's name the conversation id, counts, a fixed code "
            "and an exception's class, never its message; WinBack's name counts and, on its new skip line, a uCRM client id, as "
            "its held and sent lines already did (derive109.py reads every variable of those lines off Git). LM-G1's control is "
            "fixed: 994d660 (LM_CONTROL_COMMIT, below), where each old block reads once and each new block nowhere — since "
            "5.18.105 the masked lines stand in every release, so a control on $BASELINE_COMMIT would refuse. The masked form is "
            "required at the pin, at $BASELINE_COMMIT and as installed (LM-G1), after the copy (LM-CA1, LM-ON) and after a "
            "rollback to $BASELINE_COMMIT (LM-RB1).")
LNN_108 = "     # of them, the masked log lines (an LN, with an old block): masked since 5.18.105, kept so by 5.18.106, 5.18.107 and 5.18.108\n"
LNN_109 = "     # of them, the masked log lines (an LN, with an old block): masked since 5.18.105, kept so by 5.18.106 through 5.18.109\n"
W2_108 = ("# derive107.py, derive108.py — at 771a3c1 and the pin; 5.18.108 changes neither evo_webhook.php nor\n"
          "# lib/SalesFollowupChecks.php, so the reading is carried as it stands).\n")
W2_109 = ("# derive107.py, derive108.py, derive109.py — at {b7} and the pin; 5.18.109 changes neither evo_webhook.php nor\n"
          "# lib/SalesFollowupChecks.php, so the reading is carried as it stands).\n")
RB1_NAME = "# lm_rb1 — LM-RB1, after the put-back (RB108): "    # its "(RB108)" is partR's to rename
RB1_108 = ("inverted since 5.18.106 (root docs/75 §L.6), as in 5.18.106 and 5.18.107\n"
           "# (root docs/76 §T.2; root docs/77 §QF.15.3 QD21) — 5.18.105's masking still holds: the installed text holds each\n")
RB1_109 = ("inverted since 5.18.106 (root docs/75 §L.6), as in 5.18.106 to 5.18.108\n"
           "# (root docs/76 §T.2; root docs/77 §QF.15.3 QD21; root docs/81 RD18) — 5.18.105's masking still holds: the installed\n"
           "# text holds each\n")


def apply(doc, ctx):
    import textwrap
    repo, plugin, base, pin = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"]
    show = lambda c, p: git(repo, "show", f"{c}:{plugin}/{p}").decode()
    added, changed, kept = ctx["added"], ctx["changed"], ctx["kept"]
    d109 = sorted(set(added) | set(changed))
    if (ctx["v_old"], ctx["v_new"]) != ("5.18.108", "5.18.109"):
        raise SystemExit("PART L: the releases are not 5.18.108 → 5.18.109 — the texts below name them")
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

    # ── RD18: none of LM's files changes but LM_IN_DELTA's (cut 2: F-AC1 changes lib/WaAutoReplyService.php, outside its
    #    masked block); every other one kept by sha256, webhook.php back among them ──
    in_delta = sorted(set(lmf) & set(d109))
    if in_delta != sorted(LM_IN_DELTA):
        raise SystemExit(f"PART L: 5.18.109 changes LM files {in_delta} — RD18 says only {LM_IN_DELTA} (cut 2, F-AC1)")
    for f in KEPT_BACK:
        if f in d109 or f not in kept or f not in lmf:
            raise SystemExit(f"PART L: {f} is not an LM file back in the kept list (RD18)")
    for f in LM_IN_DELTA:                        # changed, so not kept: each of its entries masked at the pin as at 3767406
        mine = [(g, label, ob, nb) for g, label, ob, nb in blocks if g == f]
        if not mine:
            raise SystemExit(f"PART L: {f} has no LM entry")
        for c in (base, pin):
            t = show(c, f).split("\n")
            for g, label, ob, nb in mine:
                if (runs(t, ob) if ob else 0, runs(t, nb)) != (0, 1):
                    raise SystemExit(f"PART L: {f} {label} at {c[:7]} does not read the masked form (RD18, cut 2)")
    for f in [x for x in lmf if x not in LM_IN_DELTA] + [CHECKS]:
        if f not in kept or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART L: {f} is not kept by sha256, or differs between {b7} and the pin")
    for f, label, ob, nb in blocks:              # at 3767406 (and so at the pin) each entry reads its masked form
        t = show(base, f).split("\n")
        if (runs(t, ob) if ob else 0, runs(t, nb)) != (0, 1):
            raise SystemExit(f"PART L: {f} {label} at {b7} does not read the masked form")
    held_in_tests = []
    for f in d109:
        pt = show(pin, f).split("\n")
        bt = show(base, f).split("\n") if f in changed else []
        for g, label, ob, nb in blocks:
            got = (runs(pt, ob) if ob else 0, runs(pt, nb))
            if got == (0, 0):
                continue
            if not f.startswith("tests/"):
                if f in LM_IN_DELTA and g == f and got == (0, 1):
                    continue                     # its own masked block, asserted above at 3767406 and the pin (cut 2)
                raise SystemExit(f"PART L: 5.18.109's runtime file {f} holds LM's {g} {label} block {got} — none may")
            was = (runs(bt, ob) if ob else 0, runs(bt, nb)) if bt else (0, 0)
            if got != was:
                raise SystemExit(f"PART L: 5.18.109's test {f} holds LM's {g} {label} block {got}, not as at {b7} {was}")
            held_in_tests.append(f"{f}:{g}:{label}")
    ctx.update(lm_n=len(entries), lm_ln_n=ln_n, lm_files=lmf, lm_held_in_tests=held_in_tests,
               lm_in_delta_masked=list(LM_IN_DELTA))   # each entry of these read masked at 3767406 and the pin, above

    # ── the new log lines: which runtime files add a log call, and every variable those lines name ──
    rt = [f for f in d109 if not f.startswith("tests/") and f not in ("SAFETY.md", "manifest.json")]
    adds = {}
    for f in rt:
        a = show(pin, f).split("\n") if f in added else diff_lines(repo, plugin, base, pin, f)[1]
        a = [l for l in a if not l.lstrip().startswith(("//", "*", "/*", "#"))]
        hits = [l for l in a if LOG_ADD.search(l)]
        if hits:
            adds[f] = hits
    if sorted(adds) != sorted(LOG_VARS):
        raise SystemExit(f"PART L: the runtime files of the delta that add a log call are {sorted(adds)}, not {sorted(LOG_VARS)}")
    nlog = {}
    for f, hits in adds.items():
        nlog[f] = len(hits)
        for l in hits:
            if re.search(r"getMessage|getTraceAsString|->message\b|var_export|print_r|json_encode\(\$", l):
                raise SystemExit(f"PART L: an added log line of {f} prints a message or a dump: {l.strip()[:90]!r}")
            v = set(re.findall(r"\$[A-Za-z_]\w*", l))
            if not v <= LOG_VARS[f]:
                raise SystemExit(f"PART L: an added log line of {f} names {sorted(v - LOG_VARS[f])}: {l.strip()[:90]!r}")
            if "$e" in v:
                rest = l
                for form in LOG_E_FORMS:
                    rest = rest.replace(form, "")
                if re.search(r"\$e\b", rest):
                    raise SystemExit(f"PART L: an added log line of {f} uses $e other than its catch and get_class(): {l.strip()[:90]!r}")
            for cv in COND_ONLY.get(f, ()):
                if cv in v and (re.search(r"\{" + re.escape(cv) + r"\b", l) or re.search(r"\.\s*" + re.escape(cv) + r"\b", l)):
                    raise SystemExit(f"PART L: an added log line of {f} prints {cv}, which may only be tested: {l.strip()[:90]!r}")
    ctx.update(lm_log_lines=nlog)

    # ── LM-CA2's ground, carried: both sinks stamp with date() in the plugin's zone; PluginLog says UTC ──
    for f, zl, after in ZONE_BASIS:
        t = show(pin, f)
        if f in d109 or t.count(zl) != 1 or t.count(after) != 1 or not t.index(zl) < t.index(after):
            raise SystemExit(f"PART L: {f} does not apply the plugin's zone once before {after.strip()!r}, or is in the delta")
    if not re.search(QUOTE_WA, show(pin, "cron/master.php"), re.M):
        raise SystemExit("PART L: master's table does not run cron_quote_wa.php as quote_wa")
    for f, stamp, sink in SINK_STAMPS:
        for c in (base, pin):
            t = show(c, f)
            if t.count(stamp) != 1 or t.count(sink) != 1:
                raise SystemExit(f"PART L: {f} at {c[:7]} does not stamp its sink with date() once as LM-CA2 reads it")
    for f in ("lib/timezone.php", "cron_quote_wa.php", "public.php", "cron/master.php", "lib/PluginLog.php"):
        if f in d109:
            raise SystemExit(f"PART L: {f} is in 5.18.109's delta — LM-CA2's zone reading would need re-reading")
    tzp = show(pin, "lib/timezone.php")
    if tzp.count("    function dn_tz(?array $config = null): string\n") != 1 or tzp.count("if (!function_exists('dn_tz')) {") != 1:
        raise SystemExit("PART L: lib/timezone.php's dn_tz(), as the sinks reader calls it, is not there once")
    if show(pin, "lib/PluginLog.php").count(PLUGINLOG_UTC) != 1:
        raise SystemExit("PART L: lib/PluginLog.php no longer writes ' UTC' after a stamp it cannot zone")

    # ── the on-chase precondition's two strings, at 3767406 and the pin ──
    for f in ("evo_webhook.php", CHECKS):
        if f in d109:
            raise SystemExit(f"PART L: 5.18.109 changes {f} — the W2 comment says it does not")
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
    lf = " and ".join(sorted(adds))
    head109 = "\n".join(textwrap.wrap(HEAD_109.format(nf=len(lmf), nf1=len(lmf) - len(LM_IN_DELTA), b7=b7, lf=lf), width=120, initial_indent="# ",
                                      subsequent_indent="# ", break_long_words=False, break_on_hyphens=False))
    doc.lines_between(HEAD_FIRST, HEAD_LAST, head109, why="LM header (RD18)")
    doc.must(head109 + "\nLM_HUNKS=\"$(cat <<'HUNKS'\n", 1, why="the header ends on LM_HUNKS")
    doc.sub(f"LM_LN_N={ln_n}" + LNN_108, f"LM_LN_N={ln_n}" + LNN_109, why="LM_LN_N's comment")
    doc.sub(W2_108, W2_109.format(b7=b7), why="W2 comment: derive109.py, neither file changes")
    doc.sub(RB1_NAME + RB1_108, RB1_NAME + RB1_109, why="LM-RB1's history ((RB108) left for partR)")

    # ── the result: 5.18.108's sinks reader carried as text ──
    doc.must(head + "\n".join(entries) + "\nHUNKS\n)\"\n", 1, why="LM_HUNKS kept byte for byte")
    doc.must(f"LM_CONTROL_COMMIT=\"{LM_CONTROL_FULL}\"", 1)
    doc.must("$(lm_expect pin)", 5, why="the masked form: LM-G1 three times, LM-CA1/LM-ON, LM-RB1")
    doc.must("'when', 'received_at'] as $k) {", 1, why="$stampOf reads received_at")
    doc.must("$recs(", 3, why="the records loop and the control's two")
    doc.must("$lines(", 3, why="the log lines loop and the control's two")
    doc.must("' tz=', $tz, ' control=', $ctl, ' sinks='", 1)
    doc.must('  if [ "$(qf_kv "$o" control)" = "held" ]; then\n', 1)
    doc.must("lm_after   # LM-CA1", 1, why="stage R's call, unchanged")
    a = doc.t.index("# ── 5.18.105: the masked lines (LM; root docs/74 §H.4.5)")
    b = doc.t.index("\n}\n", doc.t.index("lm_rb1() {\n")) + 3
    reg = doc.t[a:b]
    for s in ("derive108.py asserts it equal", "5.18.108's delta", "One of its 21 files", "771a3c1", "whLog()",
              "kept so by 5.18.106, 5.18.107 and 5.18.108\n", "5.18.108 changes neither", "5.18.108 adds log lines"):
        if s in reg:
            raise SystemExit(f"PART L: {s!r} is left in the LM region")
