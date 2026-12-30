#!/usr/bin/env python3
"""Weakened copies of scripts/mail-edge-limit-apply.sh and scripts/mail-edge-limit-rollback.sh: each changes one guard,
asserted to occur exactly once, and the rehearsal (run.sh) must fail on it. Usage: python3 -I mutants.py [SCRIPTS_DIR]"""
import os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..")
AP, RB = "mail-edge-limit-apply.sh", "mail-edge-limit-rollback.sh"
M = [
    ("the rule double-quoted (a YAML error with \\s)", AP,
     "\"      rule: 'Host(`%s`) && (PathPrefix(`/api/auth`) || HeaderRegexp(`Authorization`, `(?i)^\\\\s*basic\\\\s`))'\\n\"",
     "'      rule: \"Host(`%s`) && (PathPrefix(`/api/auth`) || HeaderRegexp(`Authorization`, `(?i)^\\\\s*basic\\\\s`))\"\\n'"),
    ("no check of the live file's hash", AP, '[ "${PRE:0:12}" = "$EXPECT_PRE" ] || refuse', 'true || refuse'),
    ("goes ahead without YES", AP, 'if [ "$answer" != YES ]; then', 'if false; then'),
    ("the forged-header check dropped", AP, 'if [ "$c2" -lt 8 ]; then', 'if false; then'),
    ("the nothing-limited check dropped", AP, '[ "$c1" -gt 0 ] || undo', 'true || undo'),
    ("the limit-shape check dropped", AP, '[ "$f1" != 429 ] && [ "$c1" -ge 5 ] || undo', 'true || undo'),
    ("Traefik's log not read", AP, '[ "$terr" = 0 ] || {', 'true || {'),
    ("undo does not put the file back", AP, '|| put "$KEEP"', '|| true'),
    ("the website check dropped", AP, '[ "$web" = 200 ] && [ "$acc" = 200 ] || undo', 'true || undo'),
    ("the rollback overwrites a changed file", RB, '[ "$(cat "$POSTF")" = "$LIVE" ] || refuse', 'true || refuse'),
    ("the rollback without ROLLBACK", RB, '[ "$answer" = ROLLBACK ] || {', 'true || {'),
    ("the .tmp left in Traefik's folder", AP, '&& mv -f -- "$F.tmp" "$F" && return 0', '&& cp -- "$F.tmp" "$F" && return 0'),
    ("other route files not checked", AP, '[ -z "$others" ] || refuse', 'true || refuse'),
    ("the host matched as a bare substring (webmail counts)", AP, 'HOST_RE="(^|[^A-Za-z0-9.-])$(', 'HOST_RE="(^|.*)$('),
    ("a failed search counted as nothing found", AP, '[ "$grc" -le 1 ] || refuse', 'true || refuse'),
    ("the ttl guard dropped", AP, '[ "$TTL" -lt 300 ]', '[ "$TTL" -gt 0 ]'),
    ("the Basic check dropped", AP, '[ "$basic" = 429 ] || undo', 'true || undo'),
    ("the period written as 1m whatever was asked", AP, ') % (host, int(avg), period, int(burst))', ') % (host, int(avg), "1m", int(burst))'),
    ("the no-password control dropped", AP, '[ "$bearer" != 429 ] && [ "$plain" != 429 ] || undo', 'true || undo'),
    ("put moves a failed copy live", AP, 'cp -- "$1" "$F.tmp" && chmod "$FMODE" "$F.tmp" && cmp -s -- "$1" "$F.tmp" && mv -f', 'cp -- "$1" "$F.tmp"; chmod "$FMODE" "$F.tmp"; mv -f'),
    ("undo says UNDONE without checking", AP, '  if [ "$now" = "$PRE" ]; then', '  if true; then'),
    ("no undo on interruption", AP, "trap 'undo \"interrupted before the checks finished\"' INT TERM HUP", ':'),
    ("already applied without a verified record", AP, 'if [ -n "$VER_KNOWN" ] && [ "$(cat "$VER_KNOWN")" = "$PRE" ]; then', 'if [ -n "$POST_KNOWN" ] && [ "$(cat "$POST_KNOWN")" = "$PRE" ]; then'),
    ("an unreadable Traefik log counted as clean", AP, '|| undo "Traefik\'s log could not be read (the checks need it)"', '|| true'),
    ("every log line naming the router counted", AP, "grep -E ' (ERR|WRN|FTL|ERROR|WARN|FATAL) |level=(error|warn|warning|fatal)|\"level\":\"(error|warn|warning|fatal)\"' \"$TMPD/tlog\"", 'cat "$TMPD/tlog"'),
    ("the host-mode check dropped", AP, 'case " $ports " in *" 443/tcp=host "*) ;;', 'case " $ports " in *) ;;'),
    ("the website-before check dropped", AP, '[ "$web0" = 200 ] && [ "$acc0" = 200 ] || refuse', 'true || refuse'),
    ("a mid-check refill reported as a header escape", AP, '[ "$again" = 429 ] || undo "the allowance was refilled', 'true || undo "the allowance was refilled'),
    ("symbolic links not followed", AP, 'others="$(grep -RlE', 'others="$(grep -rlE'),
    ("the rollback moves a failed copy live", RB, '&& cmp -s -- "$PREF" "$F.tmp" && mv -f -- "$F.tmp" "$F" || {', '; mv -f -- "$F.tmp" "$F" || {'),
    ("the rollback counts an unread log as clean", RB, 'terr="unread"', 'terr=0'),
]
caught = 0
for label, f, old, new in M:
    d = tempfile.mkdtemp()
    try:
        for x in (AP, RB):
            shutil.copy(os.path.join(SRC, x), os.path.join(d, x))
        p = os.path.join(d, f); s = open(p, encoding="utf-8").read()
        if s.count(old) != 1:
            print("ANCHOR %s: found %d times" % (label, s.count(old))); sys.exit(2)
        open(p, "w", encoding="utf-8").write(s.replace(old, new))
        r = subprocess.run(["bash", os.path.join(HERE, "run.sh"), d], capture_output=True, text=True, timeout=900)
        fails = [l for l in r.stdout.splitlines() if l.startswith("  FAIL")]
        if r.returncode != 0 and fails:
            caught += 1; print("  caught   %s (%d failed, first: %s)" % (label, len(fails), fails[0].strip()[5:][:80]))
        else:
            print("  MISSED   %s" % label)
    finally:
        shutil.rmtree(d, ignore_errors=True)
print("%d of %d weakened copies caught" % (caught, len(M)))
sys.exit(0 if caught == len(M) else 1)
