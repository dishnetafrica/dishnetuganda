#!/usr/bin/env python3
"""A fake Stalwart HTTP listener for the mail-webui rehearsal. Fictitious data only; nothing of a server is touched.

  python3 -I fake_stalwart.py PORT STATE_FILE

STATE_FILE (JSON) is re-read on every request, so a scenario changes the server between steps. Keys:
  webui        "1" | "2" | "none"   the web screen bundle being served (2.x has stalwart-app.json and the CIMD text)
  cimd         true | false         /api/discover/<user> advertises client_id_metadata_document_supported
  passwords    {user: password}     accepted Basic credentials for /jmap/session and /jmap
  app          {resourceUrl, ...}   the one Application record (x:Application)
  version      "0.16.21" etc        echoed nowhere over HTTP (the fake docker answers --version)
Every request is appended to STATE_FILE + ".requests" as one JSON line (method, path, body), so the rehearsal can
prove what the scripts did and did not ask for.
"""
import base64, json, sys
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT, STATE = int(sys.argv[1]), sys.argv[2]

INDEX = {
    "1": '<!doctype html><html lang="en"><head><meta charset="UTF-8" /><base href="/account/" />'
         '<meta name="oauth-client-id" content="" /><title>Portal</title>'
         '<script type="module" crossorigin src="./assets/index-111.js"></script></head><body><div id="root"></div></body></html>',
    "2": '<!doctype html><html lang="en" translate="no"><head><meta charset="UTF-8" /><base href="/account/" />'
         '<meta name="oauth-client-id" content="" /><meta name="oauth-scopes" content="" /><title>Portal</title>'
         '<script type="module" crossorigin src="./assets/index-220.js"></script></head><body><div id="root"></div></body></html>',
}
JS = {
    # as in the real 1.0.11 zip: the main script does NOT carry the client name (it is in a card-*.js chunk)
    "/account/assets/index-111.js": "import('./card-111.js');",
    "/account/assets/card-111.js": "const DEFAULT_CLIENT_ID='stalwart-webui';",
    "/account/assets/index-220.js": "throw new Error('Sign-in is not configured: the identity provider does not support client metadata documents and no OAuth client id is configured for this application.')",
}


def state():
    with open(STATE) as f:
        return json.load(f)


def save(st):
    with open(STATE, "w") as f:
        json.dump(st, f)


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def send(self, code, body, ctype="application/json"):
        b = body.encode() if isinstance(body, str) else body
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def record(self, body=b""):
        with open(STATE + ".requests", "a") as f:
            f.write(json.dumps({"m": self.command, "p": self.path, "b": body.decode("utf-8", "replace")}) + "\n")

    def user(self, st):
        h = self.headers.get("Authorization", "")
        if not h.startswith("Basic "):
            return None
        try:
            u, _, p = base64.b64decode(h[6:]).decode().partition(":")
        except Exception:
            return None
        return u if st.get("passwords", {}).get(u) == p else None

    def do_GET(self):
        self.record()
        st, p = state(), self.path.split("?")[0]
        w = st.get("webui", "2")
        if p in ("/account/", "/admin/", "/account/login", "/admin/login"):
            return self.send(200, INDEX[w], "text/html") if w in INDEX else self.send(404, "not found", "text/plain")
        if p in ("/account/icons.svg", "/admin/icons.svg") and w == "1":
            return self.send(200, "<svg xmlns='http://www.w3.org/2000/svg'/>", "image/svg+xml")
        if p in ("/account/stalwart-app.json", "/admin/stalwart-app.json") and w == "2":
            return self.send(200, json.dumps({"id": "webui", "version": "2.2.0", "minServerVersion": "1.2.4"}))
        if p in JS and w in ("1", "2") and p.endswith(("111.js",) if w == "1" else ("220.js",)):
            return self.send(200, JS[p], "application/javascript")
        if p.startswith(("/account/", "/admin/")) and w in INDEX:
            # the real server answers any unknown path under a prefix with the index page (200, text/html)
            return self.send(200, INDEX[w], "text/html")
        if p.startswith("/api/discover/"):
            d = {"authorization_endpoint": "https://mail.example.invalid/authorize/code",
                 "token_endpoint": "https://mail.example.invalid/auth/token", "issuer": "https://mail.example.invalid",
                 "jwks_uri": "https://mail.example.invalid/auth/jwks.json"}
            if st.get("cimd"):
                d["client_id_metadata_document_supported"] = True
            return self.send(200, json.dumps(d))
        if p == "/healthz/live":
            return self.send(200, "", "text/plain")
        if p == "/auth/jwks.json":
            return self.send(200, json.dumps({"keys": [{"kty": "OKP", "crv": "Ed25519", "x": st.get("jwks", "FICTITIOUS-PUBLIC-KEY-A-0123456789")}]}))
        if p == "/jmap/session":
            if not self.user(st):
                return self.send(401, json.dumps({"type": "about:blank", "status": 401}))
            return self.send(200, json.dumps({"primaryAccounts": {"urn:stalwart:jmap": "b"}, "apiUrl": "/jmap/"}))
        return self.send(404, "not found", "text/plain")

    def do_POST(self):
        n = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(n)
        self.record(body)
        st, p = state(), self.path.split("?")[0]
        if p not in ("/jmap", "/jmap/"):
            return self.send(404, "not found", "text/plain")
        if not self.user(st):
            return self.send(401, json.dumps({"status": 401}))
        req = json.loads(body)
        out = []
        for name, args, cid in req.get("methodCalls", []):
            app = st.get("app")
            if name == "x:Application/get":
                out.append([name, {"accountId": args.get("accountId"), "state": "s1",
                                   "list": [dict(app, id="a")] if app else [], "notFound": []}, cid])
            elif name == "x:Application/set":
                upd = (args.get("update") or {}).get("a")
                if app is None or upd is None:
                    out.append([name, {"notUpdated": {"a": {"type": "notFound"}}}, cid])
                else:
                    app.update(upd)
                    st["app"] = app
                    st.setdefault("log", []).append("set " + json.dumps(sorted(upd)))
                    save(st)
                    out.append([name, {"updated": {"a": None}}, cid])
            elif name in ("x:Http/get", "x:Security/get", "x:SystemSettings/get", "x:NetworkListener/get", "x:AllowedIp/get"):
                key = {"x:Http/get": "http", "x:Security/get": "security", "x:SystemSettings/get": "system",
                       "x:NetworkListener/get": "listeners", "x:AllowedIp/get": "allowed"}[name]
                val = st.get(key)
                lst = val if isinstance(val, list) else ([dict(val, id="singleton")] if isinstance(val, dict) else [])
                out.append([name, {"accountId": args.get("accountId"), "state": "s1", "list": lst, "notFound": []}, cid])
            elif name == "x:BlockedIp/get":
                out.append([name, {"accountId": args.get("accountId"), "state": "s1", "list": st.get("blocked", []), "notFound": []}, cid])
            elif name == "x:Action/set":
                created = {}
                for k, obj in (args.get("create") or {}).items():
                    if obj.get("@type") != "UpdateApps":
                        out.append([name, {"notCreated": {k: {"type": "invalidProperties"}}}, cid]); break
                    # UpdateApps: the cached bundle is deleted and downloaded again from the record's URL
                    if st.get("action_fails"):
                        out.append([name, {"notCreated": {k: {"type": "forbidden"}}}, cid]); break
                    url = (st.get("app") or {}).get("resourceUrl", "")
                    st["webui"] = "1" if "/download/v1.0.11/" in url else "2"
                    st.setdefault("log", []).append("UpdateApps")
                    save(st)
                    created[k] = {"id": "z"}
                else:
                    out.append([name, {"created": created}, cid])
            else:
                out.append(["error", {"type": "unknownMethod"}, cid])
        return self.send(200, json.dumps({"methodResponses": out, "sessionState": "x"}))


HTTPServer(("127.0.0.1", PORT), H).serve_forever()
