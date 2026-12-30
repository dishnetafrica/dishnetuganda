#!/usr/bin/env python3
"""Weakened copies of scripts/mail-webui-diagnose.sh and scripts/mail-webui-fix.sh: each copy changes one guard,
asserted to occur exactly once, and the rehearsal (run.sh) must fail on it. Usage: python3 -I mutants.py [SCRIPTS_DIR]"""
import os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..")
FILES = ["mail-webui-diagnose.sh", "mail-webui-fix.sh"]
DG, FX = FILES
GET = 'code="$(cjmap \'{"using":["urn:ietf:params:jmap:core","urn:stalwart:jmap"],"methodCalls":[["x:Application/get",{"ids":null},"0"]]}\' "$TMPD/get.out")"'   # the fix's one signed-in read
M = [
    ("the diagnose tries the burned password against the server",
     [(DG, '  printf \'\\n== 5 — the server', '  printf \'%s\' "user = \\"admin:$BURNED\\"" | curl -s -o /dev/null -K - "$API/jmap/session"\n  printf \'\\n== 5 — the server')]),
    ("the diagnose prints the container's password",
     [(DG, "printf '  .env and the running container: %s\\n' \"$(same \"$ENV_PASS\" \"$CT_PASS\")\"",
           "printf '  .env and the running container: %s %s\\n' \"$(same \"$ENV_PASS\" \"$CT_PASS\")\" \"$CT_PASS\"")]),
    ("the diagnose runs stalwart --version inside the container",
     [(DG, "  printf '  the version its log announces", "  docker exec \"$CONTAINER\" stalwart --version </dev/null 2>/dev/null\n  printf '  the version its log announces")]),
    ("the diagnose prints whole Traefik files",
     [(DG, "grep -nE '^\\s*(rule|url|- url):|^\\s*- \"?http' \"$f\"", "grep -n . \"$f\"")]),
    ("the diagnose reads only the host address, never the public one",
     [(DG, 'for b in "$API" "$PUBLIC"; do', 'for b in "$API"; do')]),
    ("the diagnose claims the cause without the discovery check",
     [(DG, 'if [ "$WEBUI" = 2 ] && [ "$CIMD" = no ]; then', 'if [ "$WEBUI" = 2 ]; then')]),
    ("the fix puts the password on curl's command line (inside the container)",
     [(FX, '| curl -sS --max-time 120 -K - -H', '>/dev/null; curl -sS --max-time 120 -u "$STALWART_RECOVERY_ADMIN" -H')]),
    ("the fix does not escape the password for curl's config",
     [(FX, '| sed -e "s/[\\\\\\\\\\"]/\\\\\\\\&/g";', '| cat;')]),
    ("the fix signs in from the host instead of the container's loopback",
     [(FX, 'http://127.0.0.1:8080/jmap\'', 'http://172.17.0.1:8090/jmap\'')]),
    ("the fix changes without a typed YES",
     [(FX, 'if [ "$answer" != YES ]; then', 'if false; then')]),
    ("the fix also sets an oauthClientId",
     [(FX, '{\\"resourceUrl\\":\\"$PINNED\\"}', '{\\"resourceUrl\\":\\"$PINNED\\",\\"oauthClientId\\":\\"stalwart-webui\\"}')]),
    ("the fix skips UpdateApps",
     [(FX, '"create":{"u1":{"@type":"UpdateApps"}}', '"create":{}')]),
    ("the fix runs UpdateApps without pinning the address",
     [(FX, '{\\"resourceUrl\\":\\"$PINNED\\"}', '{\\"description\\":\\"$PINNED\\"}')]),
    ("the fix retries a refused sign-in",
     [(FX, GET, 'code="$(cjmap \'{"using":["urn:ietf:params:jmap:core","urn:stalwart:jmap"],"methodCalls":[["x:Application/get",{"ids":null},"0"]]}\' "$TMPD/get.out")"' + '; [ "$code" = 200 ] || ' + 'code="$(cjmap \'{"using":["urn:ietf:params:jmap:core","urn:stalwart:jmap"],"methodCalls":[["x:Application/get",{"ids":null},"0"]]}\' "$TMPD/get.out")"')]),
    ("the fix signs in before the checks that need no sign-in",
     [(FX, 'disc="$(curl -s -m 20 "$BASE/api/discover/admin"', 'code="$(cjmap \'{"using":["urn:ietf:params:jmap:core","urn:stalwart:jmap"],"methodCalls":[["x:Application/get",{"ids":null},"0"]]}\' "$TMPD/get.out")"' + '\ndisc="$(curl -s -m 20 "$BASE/api/discover/admin"')]),
    ("the fix runs on a server offering client metadata documents",
     [(FX, '[ "$disc" = no ] || refuse', '[ -n "$disc" ] || refuse')]),
    ("the fix skips the curl check",
     [(FX, 'case "$pre" in *curl=yes*) ;;', 'case "$pre" in *) ;;')]),
    ("the fix skips the recovery-admin check",
     [(FX, 'case "$pre" in *admin=set*) ;;', 'case "$pre" in *) ;;')]),
    ("the fix skips the GitHub check",
     [(FX, '[ "${gh%% *}" = 200 ] && [ "${gh#* }" -gt 50000 ] 2>/dev/null || refuse', 'true || refuse')]),
    ("the fix does not compare the signing keys",
     [(FX, '[ "$jpub" = "$jct" ] || refuse', 'true || refuse')]),
    ("the fix accepts any record",
     [(FX, 'if pre != ["account", "admin"]:', 'if False:')]),
    ("the fix claims FIXED without checking the screen",
     [(FX, 'if [ "$now" = 1 ] && [ "$iconok" = yes ] && [ "$disc2" = 200 ] && [ "$adm" = 200 ]; then', 'if true; then')]),
    ("the fix restarts the container",
     [(FX, '# ── 7. Verify', 'docker restart "$CONTAINER" >/dev/null\n# ── 7. Verify')]),
]
caught = 0
for label, edits in M:
    d = tempfile.mkdtemp()
    try:
        for f in FILES:
            shutil.copy(os.path.join(SRC, f), os.path.join(d, f))
        for f, old, new in edits:
            p = os.path.join(d, f); s = open(p, encoding="utf-8").read()
            n = s.count(old)
            if n != 1:
                print("ANCHOR %s: %r found %d times" % (label, old[:60], n)); sys.exit(2)
            open(p, "w", encoding="utf-8").write(s.replace(old, new))
        r = subprocess.run(["bash", os.path.join(HERE, "run.sh"), d], capture_output=True, text=True, timeout=900)
        fails = [l for l in r.stdout.splitlines() if l.startswith("  FAIL")]
        if r.returncode != 0 and fails:
            caught += 1
            print("  caught   %s (%d failed, first: %s)" % (label, len(fails), fails[0].strip()[5:][:80]))
        else:
            print("  MISSED   %s" % label)
    finally:
        shutil.rmtree(d, ignore_errors=True)
print("%d of %d weakened copies caught" % (caught, len(M)))
sys.exit(0 if caught == len(M) else 1)
