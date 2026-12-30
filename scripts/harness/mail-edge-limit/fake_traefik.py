#!/usr/bin/env python3
"""A fake Traefik for the mail-edge-limit rehearsal: it re-reads the mail route file on every request and, when the
stalwart-auth router and its stalwart-auth-limit middleware are there, limits the matching requests per CLIENT SOCKET
ADDRESS with a token bucket (average per period, capacity burst). Otherwise it answers like Stalwart behind the relays.
Fictitious only.   python3 -I fake_traefik.py PORT ROUTE_FILE MODE_FILE
MODE_FILE holds words: nolimit (fail open), xffkey (key on X-Forwarded-For — a broken limiter), brokenaccount
(/account/ answers 502 while the new router is present), nobasic (only the path branch is limited),
limitall (every request is limited — a rule that matches too much), down (/account/ answers 502 whatever the
file says), midreset (every bucket is emptied once, after the 21st limited request — another reload mid-check), prespent
(a visitor's first bucket starts empty).
Like Traefik 3.6: the period is a Go duration or bare seconds; a bucket idle for its ttl (1+int(1/r) s when r < 1)
is dropped and comes back full."""
import re, sys, time, yaml
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT, ROUTE, MODE = int(sys.argv[1]), sys.argv[2], sys.argv[3]
buckets = {}
limited = [0]
last_good = {}


def conf():
    global last_good
    try:
        d = yaml.safe_load(open(ROUTE)) or {}
        last_good = d
    except Exception:
        d = last_good                      # Traefik keeps the last good configuration on a YAML error
    return d


def seconds(v):
    v = str(v).strip()
    m = re.fullmatch(r"(\d+)(ms|s|m|h)?", v)
    if not m:
        return 1.0
    n, u = int(m.group(1)), m.group(2) or "s"
    return n * {"ms": 0.001, "s": 1, "m": 60, "h": 3600}[u] or 1.0


def modes():
    try:
        return open(MODE).read().split()
    except OSError:
        return []


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def send(self, code, body="", ctype="text/plain"):
        b = body.encode()
        self.send_response(code); self.send_header("Content-Type", ctype); self.send_header("Content-Length", str(len(b)))
        if code == 429:
            self.send_header("Retry-After", "6")
        self.end_headers(); self.wfile.write(b)

    def do_GET(self):
        d, m = conf(), modes()
        http = (d or {}).get("http") or {}
        r = (http.get("routers") or {}).get("stalwart-auth")
        mw = ((http.get("middlewares") or {}).get("stalwart-auth-limit") or {}).get("rateLimit")
        p = self.path.split("?")[0]
        if r and mw and "nolimit" not in m:
            rx = re.search(r"HeaderRegexp\(`Authorization`, `([^`]*)`\)", r.get("rule", ""))
            auth = self.headers.get("Authorization", "")
            match = "limitall" in m or p.startswith("/api/auth") or ("nobasic" not in m and rx and re.search(rx.group(1).replace("(?i)", ""), auth, re.I))
            if match:
                limited[0] += 1
                if "midreset" in m and limited[0] == 22:
                    buckets.clear()
                key = self.headers.get("X-Forwarded-For") if "xffkey" in m and self.headers.get("X-Forwarded-For") else self.client_address[0]
                avg, burst = float(mw.get("average", 0)), float(mw.get("burst", 1))
                per = seconds(mw.get("period", 1))
                r = avg / per; ttl = 2 if r >= 1 else 1 + int(1 / r)
                now = time.time(); tok, t = buckets.get(key, (0.0 if "prespent" in m else burst, now))
                if now - t >= ttl:
                    tok, t = burst, now
                tok = min(burst, tok + (now - t) * avg / per)
                if tok < 1:
                    buckets[key] = (tok, now); return self.send(429, "Too Many Requests")
                buckets[key] = (tok - 1, now)
        if p == "/healthz/live":
            return self.send(200)
        if p in ("/account/", "/admin/"):
            if ("brokenaccount" in m and r) or "down" in m:
                return self.send(502, "Bad Gateway")
            return self.send(200, "<html></html>", "text/html")
        if p.startswith("/api/auth"):
            return self.send(404, "not found")
        if p == "/.well-known/jmap":
            return self.send(307, "")
        if p == "/jmap/session":
            return self.send(401, "unauthorized")
        return self.send(404, "not found")


ThreadingHTTPServer(("127.0.0.1", PORT), H).serve_forever()
