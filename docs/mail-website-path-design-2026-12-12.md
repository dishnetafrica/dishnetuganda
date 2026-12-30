# The mail website's path to Stalwart — durable design (12 Dec 2026)

**Status: DESIGN, nothing built that changes the server.** Asked for by the owner on 12 Dec ("yes design fix") after
`scripts/mail-socat-check.sh` found how https://mail.dishnetuganda.com really reaches the mail server. Every change
below is owner-run, one command at a time, read-only readings first, a typed YES per step, and a rollback that is its
own command — never in the same copyable block as a change.

Source facts were read on 12 Dec in Stalwart **v0.16.20** (the running version; v0.16.27 is identical in every file
that matters here) and Traefik **v3.6.7**, by read-only agents, then re-checked by a third. MEASURED = read in the
cited source; INFERRED = reasoned from it, not executed.

## 1. What is there now (measured on the server, 12 Dec)

- Stalwart v0.16.20 in container `stalwart` on network `dishnet-mail_default` (container `172.20.0.2`, gateway
  `172.20.0.1`). HTTP listener 8080 inside, published only as `172.17.0.1:8090`.
- Traefik's route for mail.dishnetuganda.com goes to `172.17.0.1:8092`, which is a host `socat`
  (`stalwart-relay-b.service`) forwarding to the container's address, port 8095, where a second `socat`
  (`stalwart-relay-a.service`, run inside the container's network with `nsenter`) forwards to Stalwart's loopback.
- Stalwart has blocked `172.20.0.1` since 9 Sep 03:48 UTC, reason `portScanning`, for ever. Every connection that
  comes through the 8090 publish arrives from that gateway, so it is dropped (curl exit 56).
- Consequences: (1) any restart or recreate of the container breaks the website until both relays are restarted
  (they read the container's PID and address only at start); (2) every website visitor is loopback to Stalwart, so
  web sign-in failures are never rate-limited or banned, and the 96 public addresses Stalwart has banned can still
  use the website.

## 2. Goal

Stalwart sees each website visitor's real address (so its bans and rate limits work on the website), the gateway is
no longer refused, Traefik goes straight to the 8090 publish, and the relays are retired — so a container restart no
longer breaks the website.

## 3. What the sources say — the facts the design rests on

1. **Stalwart's forwarded-address option is `Http.useXForwarded`** (singleton, default false). When on, Stalwart
   reads the RFC 7239 `Forwarded` header FIRST (its leftmost `for=`), then the leftmost `X-Forwarded-For`, else the
   TCP peer. **It never checks who sent the header** — no trusted-proxy list (`crates/http/src/request.rs:745-808`).
2. **Traefik deletes a visitor's own `X-Forwarded-For`** and sends `X-Forwarded-For: <visitor address>` alone — but
   only while the entrypoint's `forwardedHeaders.insecure` is off and `trustedIPs` does not cover visitors (the
   default; `forwarded_header.go:189-202`). **Traefik does NOT delete a visitor's own `Forwarded` header**
   (`forwarded_header.go:31-43`; Go deletes it only in a proxy mode Traefik does not use).
3. Therefore **turning on `useXForwarded` alone would let any visitor choose its address**: `Forwarded: for=127.0.0.1`
   makes it loopback (exempt from every block, ban and limit); `Forwarded: for=<anyone>` plus a request to `/x.php`
   bans that address permanently on every listener, SMTP and IMAP included; `for=172.20.0.1` re-creates today's
   outage. **Remedy: a Traefik headers middleware on the mail router that deletes `Forwarded`**
   (`customRequestHeaders: {Forwarded: ""}`; an empty value deletes, `headers/header.go:76-77`). Never blank
   `X-Forwarded-For` the same way — that would remove it.
4. **Where Stalwart checks what:** the block list is checked at accept on the **TCP peer** (so `useXForwarded` does
   not unblock the gateway) and again per request on the resolved address; an **AllowedIp overrides a BlockedIp**
   everywhere; the scan ban ("portScanning") is a request to a path like `*.php`, `*/wp-*`, `*xmlrpc*` (permanent,
   first hit) on the resolved address; header-less requests fall back to the TCP peer — so the gateway must be
   **allow-listed**, not just unblocked, or it is banned again.
5. **Nothing applies itself:** `x:Http/set` and `x:AllowedIp/set` need the `ReloadSettings` action; a BlockedIp
   change needs `ReloadBlockedIps`. `ReloadSettings` re-reads the whole configuration (any other unapplied edit goes
   live with it).
6. **Traefik's file provider reloads a route file in about 2 s** without a restart, in-flight requests finish on the
   old path; a YAML error keeps the old routes but freezes every later change in the folder (EasyPanel's own files
   included) and drops ALL file routes at Traefik's next start. Kept copies must live OUTSIDE the folder.
7. **The remaining exposure (accepted or mitigated, the owner's choice):** anything on this host that can reach
   `172.17.0.1:8090` directly (host processes, containers) can still name any address in a header, including
   loopback, and so can ban third parties. Today such a client lands as loopback (exempt, but cannot ban others).

## 4. The plan

**R — read-only readings first** (`scripts/mail-path-readings.sh`). Hard gate: **R3, Traefik's static
configuration** — on the `https` and `http` entrypoints no `forwardedHeaders.insecure`, no `trustedIPs` covering
visitors, no `proxyProtocol`, no entrypoint middleware touching these headers. If R3 fails, this design stops. The
readings also take: the relay units in full; the live route file and its hash; Docker's version and networking; who
else uses 8090/8092; Stalwart's HTTP, security, listener, allow and block settings (signed in inside the container
over loopback, as on 12 Dec); log counts; and three harmless baseline probes on `/healthz/live`.

**Phase 1 — the security goal; the relays stay.**
- **S1 Traefik:** add the middleware deleting `Forwarded` to the mail router; the URL stays 8092. Behaviour-neutral
  (Stalwart ignores `Forwarded` while the option is off).
- **S2 Stalwart:** `useXForwarded = true`, then `ReloadSettings`. The relays carry Traefik's headers unchanged, so
  visitors are attributed from now on. **Effect the owner must accept:** visitors from the 96 banned public addresses
  get 403 on the website; web sign-in failures count (100 a day per address and per login name, bans permanent).

**Phase 2 — durability.**
- **S3 Stalwart:** an AllowedIp for `172.20.0.1` (the gateway), then `ReloadSettings`. The 8090 publish answers again.
  It also re-opens the published mail ports to local clients that have been refused since 9 Sep (see O-3).
- **S4 Traefik:** the route's URL `172.17.0.1:8092` → `172.17.0.1:8090` (the middleware stays).
- **S5 soak** (read-only, the owner chooses; 72 h suggested): no new bans on private addresses, no traffic left on 8092.
- **S6** `systemctl disable --now` relay-b, then relay-a (unit files kept, so the rollback is `enable --now`).
- **S7 (optional)** destroy the gateway's BlockedIp record; redundant once allow-listed.

Every step refuses unless the previous one's log marker exists and the live state is exactly as expected (file hash,
flag, record ids); if its own check fails it undoes its own change and stops.

**How each step is proved without reading secrets or raising log levels:** `/healthz/live` answers 200, but an
address that is neither loopback nor allow-listed gets Stalwart's own 429 ("Your request has been rate limited")
after `rateLimitAnonymous` requests a minute (never a ban). So: 110 quick requests through the website carrying BOTH
`Forwarded: for=127.0.0.1` and `X-Forwarded-For: 127.0.0.1` must hit Stalwart's 429 once S1+S2 are in place — proof
that the visitor is counted as itself and neither spoof works; 110 x 200 means a spoof was honoured and S2 is undone
at once. The same probe inside the container with a test address (192.0.2.10) is the control. After S3, header-less
requests from the host to 8090 must answer 200 (the gateway is allowed).

## 5. Rollback (separate scripts, typed ROLLBACK, reverse order)

RB-1 re-enable the relays (they target the current container) → RB-2 route back to 8092 (keeping the middleware) →
RB-3 remove the AllowedIp → RB-4 `useXForwarded = false` → RB-5 remove the middleware (only after RB-4: removing it
while the option is on opens the spoof). RB-1 + RB-2 alone restore today's path and keep the attribution.

## 6. Alternatives considered

- **Phase 1 only** — the security goal, no routing change; the restart brittleness stays.
- **Make the relays robust** (static container address, relays following container restarts) — keeps every visitor
  as loopback, so the security defect stays.
- **PROXY protocol** (Traefik TCP router → a new Stalwart listener trusting only the gateway) — strongest attribution,
  but loses HTTP-router features, needs a Stalwart restart and an untested certificate path.
- **Firewall the 8090 publish to Traefik's source** — narrows the local exposure; a firewall change between Docker's
  and EasyPanel's rules, to be designed.
- **Finite ban periods** (scan and auth bans currently permanent) — limits the damage of mistaken or injected bans.
- **Upgrading Stalwart** — 0.16.27 has the same logic; 1.x cannot open this database in place.
- **Pin the mail network's subnet** — keeps `172.20.0.1` the gateway across a network recreate (the allow entry would
  otherwise silently stop matching).

## 7. Questions only the owner (or the readings) can answer

- **O-3** Is uCRM's mailer (or n8n, dishnet-ai, anything on this host) sending through mail.dishnetuganda.com:465 or
  :587? Such clients have arrived as `172.20.0.1` and been refused since 9 Sep; S3 would re-open them, and a queue
  could flush. Check uCRM's email log before S3.
- **O-4** Are your or your staff's own addresses among the 96 banned? After S2 they would get 403 on the website.
- **O-5** Do any API keys or app passwords restrict their allowed addresses (especially to 127.0.0.1)?
- **O-7** Have Stalwart settings been changed in the admin pages without taking effect? `ReloadSettings` would apply
  them too.
- **O-8** Accept the local exposure (§3.7), or add the firewall and/or finite ban periods?
- **O-9** Soak length before S6; whether to prove durability with a planned `docker restart stalwart` (seconds of
  SMTP/IMAP outage).
- **O-10** Pin the mail network's subnet?
- **O-11** Who created the two relay services?
- Side finding (O-13): Roundcube reaches Stalwart as `ssl://stalwart:993/465`, so all webmail logins come from
  Roundcube's one address; 100 failed logins a day would ban it and take webmail down.

## 7a. The readings, 12 Dec 19:24 UTC — the gate STOPPED the design as written

`scripts/mail-path-readings.sh` (`82adb0e`, read only, exit 0) on the server:

- **R3 STOP.** EasyPanel's Traefik (`easypanel-traefik`, traefik:3.6.7) takes its whole static configuration from its
  environment, and sets `TRAEFIK_ENTRYPOINTS_HTTP_FORWARDEDHEADERS_INSECURE=true` and
  `TRAEFIK_ENTRYPOINTS_HTTPS_FORWARDEDHEADERS_INSECURE=true`. Under `insecure`, Traefik keeps a visitor's own
  `X-Forwarded-For` and appends the real address after it; Stalwart 0.16.20 takes the LEFTMOST entry, so the visitor
  would choose its address. **S2 (`useXForwarded = true`) is unsafe on this server and must not be done**; deleting
  `Forwarded` at Traefik (S1) is not enough. Side finding for every site behind this Traefik: any application that
  takes the leftmost `X-Forwarded-For`, or trusts `X-Forwarded-Proto`/`X-Real-Ip`, can be told anything by a visitor.
- R1: the relays point at the current container (PID 2659, `172.20.0.2`); both relays have been active since
  12 Dec 14:07:02 UTC (they had started on 9 Dec 06:40 — something restarted them in between; not established what).
- R2: the units in full — `Restart=always`, `RestartSec=5`; relay-a `Requires=docker.service`, relay-b
  `Requires=stalwart-relay-a.service`; nothing follows a container restart.
- R4: one router for mail.dishnetuganda.com (`traefik-mail.yml`, sha256 `de7586424217`, URL `:8092`); no `Forwarded`
  anywhere; 0 watcher errors in 24 h.
- R5: Docker 27.5.1, iptables nf_tables, userland proxy on (no daemon.json); the route to the container has source
  `172.20.0.1`; Traefik's task is on the `easypanel` overlay only (`10.11.0.3`); the mail host resolves only to this
  host (nothing in front of Traefik).
- R6: no connection to 8092 or 8090 in three samples; Roundcube names the mail host in two settings
  (`ROUNDCUBEMAIL_DEFAULT_HOST`, `ROUNDCUBEMAIL_SMTP_SERVER`; `roundcube-custom.php` points it at `stalwart` directly).
- R7: `useXForwarded` false; anonymous limit 100/min; `allowedEndpoints` `{match: {}, else: 200}` (the same as the
  default); every ban period permanent (auth 100/day, scan 30/day, abuse 35/day, loiter 150/day); no proxy-trusted
  networks; no AllowedIp. R8: 97 blocked, 96 public, the gateway's record `jdyz1uusabaa` (9 Sep 03:48:17); 94 created
  after it; the owner's SSH address not blocked.
- R9: Stalwart wrote nothing to the container log in 7 days (its log goes elsewhere) — no counts.
- R10: 110 × 200 through the website (visitors are loopback); the 8090 publish answers empty (curl exit 52); 110 × 200
  inside the container with a test address (the option is off).

**So the choice is the owner's** (asked 12 Dec): edge protection at Traefik with relays that follow container restarts;
the PROXY protocol path (§6), which does not depend on headers; or changing EasyPanel's Traefik to stop trusting
forwarded headers for every site, after which §4 applies as written.

## 7b. The owner's choice, 12 Dec: edge protection

1. **C1 — the relay watcher** (`dishnet-mail/stalwart-relay-watch.sh` + `.service`, installed by
   `scripts/mail-relay-watch-install.sh`, removed by `scripts/mail-relay-watch-remove.sh`): every 10 s it checks that
   relay-a listens on 8095 inside the container's CURRENT network and that relay-b targets the container's current
   address; when the container runs and either is stale it restarts both relays, at most once every 30 s; while the
   container is down it does nothing. The website then comes back by itself within about 15 s of a container restart
   or recreate — including the first `docker compose up -d` with the pinned image. Additive: the relays' own units are
   not changed.
   **INSTALLED 12 Dec 19:33:25 UTC** (`a5b0be1`): active, enabled, relays current (root `docs/07`).
   Found afterwards by the source check, **not acted on** (a change to it is its own approval): the address is read
   with `{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}`, which joins the addresses of all networks with
   nothing between them — if the container ever joined a second network, the relay-b check could never match and
   the watcher would restart both relays every 30 s for ever (today it has one network, so this is latent). It also
   has no timeout on `docker`/`systemctl` and no back-off when a restart does not help. Proposed hardening: read the
   address on the named network only, add timeouts, double the gap (30 s → 15 min) while restarts do not help.
2. **C2 — a Traefik rate limit on the requests that carry a password**, keyed to the visitor's real connection (the
   TCP peer Traefik sees, not a header), on its own router for mail.dishnetuganda.com. Designed after the source
   check of Traefik's rate limiter and of Stalwart's password-accepting paths.
   **Built 12 Dec** — `scripts/mail-edge-limit-apply.sh` (typed YES) and `scripts/mail-edge-limit-rollback.sh`
   (typed ROLLBACK, its own command). It adds to ONE file, `/etc/easypanel/traefik/config/traefik-mail.yml`, and
   changes nothing else in it:
   - a router `stalwart-auth`, priority 100, same host, entrypoint, certificate resolver and backend as
     `stalwart-http`, for exactly the requests that carry a password in Stalwart 0.16.20: its sign-in
     (`PathPrefix(/api/auth)`, which also carries the two-step code) and any `Authorization: Basic` request
     (`HeaderRegexp`, case-insensitive, leading spaces allowed). The rule is single-quoted in YAML: a double-quoted
     `\s` is a YAML error, and one YAML error makes Traefik reject the whole folder;
   - a middleware `stalwart-auth-limit`: `rateLimit` average 1, period 2m, burst 10, keyed by Traefik's default
     source (the TCP peer, `RemoteAddr`) with IPv6 grouped per /64. **No `depth`, `excludedIPs` or
     `requestHeaderName`**: each of those would let the client's own headers choose the key, and the entrypoints
     trust every forwarded header (`insecure`, §7a R3).
   - Not limited, deliberately: the web screen, its token refresh (`/auth/token` takes no password in 0.16.20, and
     a refused refresh signs the person out), and Bearer requests.
   - The real ceiling, from Traefik 3.6's source: a bucket idle for its ttl (1 + 120/1 = 121 s) is dropped and comes
     back FULL, so at most about 10 password requests per 121 s per address — about 5 a minute, about 7,100 a day,
     instead of unlimited. A person needs 2 to 6 to sign in (password, two-step code, retries). The plugin's mailbox
     readers make 5 (at most 8) per 300 s tick; because the ttl (121 s) is below the tick, every tick finds a full
     bucket. The script refuses any period whose ttl would reach 300 s.
   - Over the limit Traefik answers 429 itself; Stalwart's sign-in page then shows "Temporary server failure" (it
     ignores Retry-After). The two-step-code step survives the error, so the person waits two minutes and retries.
   - Every applied Traefik configuration change (any file in the folder, a certificate renewal, a restart) empties
     every bucket — a known limit of Traefik's in-memory limiter.
   - Per address only: an office behind one address shares one allowance; a guesser with many addresses is not
     slowed (Stalwart's own per-account counter never moves for website visitors, who all arrive as loopback).
   Safety: refuses unless the live file is the one read at 19:24 UTC (sha256 `de7586424217…`), and if any other file
   Traefik reads (subfolders included) names mail.dishnetuganda.com or the new names — another route would bypass or
   pre-empt the limit; a failed search refuses rather than counting as "none"; keeps the old file
   outside Traefik's folder (`/root/dnb-mail/kept/`, mode 600); writes `.tmp` and moves it into place; then checks
   the website still answers, Traefik logs nothing about the file, 20 password-path probes meet 429 after the burst,
   10 more carrying a forged `X-Forwarded-For` still meet it, a Basic request is limited and a Bearer one and one with
   no credential are not — and puts the old file back on any failed check (UNDONE). The probes carry no usable
   password: `GET /api/auth/…` is not Stalwart's sign-in (that is POST); the Basic value is `test` with no colon, sent
   to `/.well-known/jmap`, which answers 307 without reading it.
   Source-checked by a three-agent workflow against Traefik v3.6.7 and Stalwart v0.16.20 (every claim re-read by a
   checker: CONFIRMED); its proposal (period 2m, the other-files pre-check, the harmless probes) is folded in.
   Then reviewed by two independent read-only reviewers, who ran the real Traefik v3.6.7 file provider, router and
   rate limiter in Go tests against the exact file the script writes (it loads; it routes as intended; 10 pass, then
   429 with Retry-After 120; forged X-Forwarded-For 10×429). Their findings, all folded in:
   - **should-fix:** a failed copy could put an EMPTY route file live (both mail sites would vanish) and the undo would
     still say UNDONE. Now nothing moves unless the copy is byte-exact, and UNDONE is printed only when the live file
     IS the kept copy; otherwise UNDO FAILED with the command to put it back (exit 3).
   - **should-fix:** an interrupted run (Ctrl-C, a dropped connection) left the new file live, unverified, and a
     re-run said "already applied". Now an interruption after the change puts the kept copy back, a separate
     `.verified` record is written only after every check, and a re-run without it says IN PLACE BUT NEVER VERIFIED.
   - minor: the Traefik log is read with a timeout, an unreadable log undoes (never "clean"), and only Traefik's own
     errors and warnings count (an access-log line naming the router is not a problem); other route files are
     searched through symbolic links and in any extension case; the website is checked BEFORE the change too; a
     mid-check refill (another reload) is told apart from a forged-header escape; Traefik must publish 443 in host
     mode (read the way the staging scripts already did on this server); the owner is told before the YES that
     calendar/contacts sync apps are limited too.
   Rehearsed (`scripts/harness/mail-edge-limit/`, a fake Traefik re-reading the file on every request, buckets per
   client socket, the period and the idle reset modelled; a fake `docker`, `getent` and a failing `cp`; 30 scenarios
   including an interruption, a full disk, a failed undo, a mid-check reload and a symlinked route file): 114 passed,
   0 failed; 31 of 31 weakened copies caught (`mutants.py`).
   **APPLIED 13 Dec 06:33:23 UTC** (`3fa35be`): every check passed on the first run — 10×404 then 10×429, forged
   `X-Forwarded-For` 10×429, Basic 429, Bearer and no credential 307, the website 200; live file `3681d1dc36de`,
   which the repository's `dishnet-mail/traefik-mail.yml` now mirrors (root `docs/07`).

## 8. What is built

- `scripts/mail-path-readings.sh` (R, read only): built. Rehearsed on a fake host and a fake Stalwart
  (`scripts/harness/mail-path/`): 41 passed, 0 failed; 9 of 9 weakened copies caught. The rehearsal found a real
  defect before it reached the server (a misplaced input redirection left the peer-to-container map empty).
- Nothing of S1–S7 or RB-1–RB-5 is written until the readings are back and the owner has answered §7.
