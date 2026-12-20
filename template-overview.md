# Deploy and Host

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/cap?utm_campaign=cap)

![Cap dashboard (upstream screenshot)](https://raw.githubusercontent.com/INAPP-Mobile/cap/main/assets/capd-overview.webp)

Cap is a self-hosted, privacy-friendly CAPTCHA (8.7k+ GitHub stars, Apache-2.0) — proof-of-work and instrumentation challenges instead of visual puzzles or third-party tracking. One click deploys the capd server and dashboard with a Valkey companion and embedded DuckDB analytics, a generated admin key, and nothing to type on the deploy form.

## About Hosting

This template wraps the official upstream images, pinned by digest: `tiago2/cap` v4.1.4 and `valkey/valkey` 9-alpine. It follows upstream's DuckDB compose shape — analytics in an embedded DuckDB file, no ClickHouse companion — and wires Valkey over Railway private networking.

What gets deployed:

- **cap** — capd server + dashboard, volume at `/data` (DuckDB analytics + IP databases), public domain, healthcheck `GET /health`
- **valkey** — site keys, challenges, settings, and rules with AOF persistence on its own volume; private networking only, no public domain
- **Zero-field deploy form** — `ADMIN_KEY` is a generated 48-character secret; read it from the cap service Variables tab to log in

After deploying, log in with `ADMIN_KEY`, create a site key, and set **Instance settings → Visitor location → Your proxy or CDN** to the **Nginx** preset so per-visitor rate limiting sees real client IPs behind Railway's edge. Your widget endpoint is `https://<your-domain>/<siteKey>/` and your backend verifies tokens at `/<siteKey>/siteverify`, the same shape reCAPTCHA uses.

## Why Deploy

- **No visual puzzles, no tracking** — proof-of-work challenges visitors barely notice; no Google/hCaptcha scripts or cookies.
- **You own the data** — keys, rules, and analytics stay in your own volumes, not a SaaS account.
- **Dashboard included** — site keys, difficulty rules, events, country/network breakdowns, webhooks, REST API and MCP server.
- **Lightweight** — capd idles around 30 MB; DuckDB analytics up to 256 MB. Hobby plan or above.
- **Pinned and verified** — digest-pinned images, e2e-tested on the real one-click path (log in, create a site key, solve + verify a challenge).

## Common Use Cases

- **Contact forms** — stop spam bots without a puzzle.
- **Signups** — block automated account creation.
- **API endpoints** — guard expensive or abuse-prone routes with a token check.
- **reCAPTCHA/hCaptcha exit** — same siteverify shape, self-hosted.

## Dependencies for

| Setting | Value |
| --- | --- |
| Runtime | Bun (official `tiago2/cap` image) + Valkey 9 Alpine |
| Plan | Hobby or above; two small services, two volumes |
| Port | Railway's injected `$PORT`, honored natively by capd |
| Persistence | cap `/data` (DuckDB analytics); valkey `/data` (AOF: site keys, settings, rules) |
| Healthcheck | `GET /health` (unauthenticated; 200 only when Valkey answers) |
| Upstream | `tiagozip/cap` v4.1.4, Apache-2.0 |

| Variable | Value | Notes |
| --- | --- | --- |
| `ADMIN_KEY` | `${{secret(48)}}` | Dashboard password, generated once — read it from the cap service Variables tab. Also encrypts stored site-key secrets. |
| `VALKEY_HOST` | `${{valkey.RAILWAY_PRIVATE_DOMAIN}}` | Valkey companion host, auto-wired over private networking. |
| `ADMIN_KEY_PREVIOUS` | optional | Old admin key for one restart when rotating `ADMIN_KEY`. |
| `CLICKHOUSE_URL` / `ANALYTICS` | optional | Shared ClickHouse analytics, or `redis` totals / `off`. Unset = embedded DuckDB. |
| `VALKEY_URL` / `REDIS_PREFIX` / `VALKEY_SENTINELS` | optional | Bring your own Valkey/Redis or use Sentinels. |
| `CAP_SETTINGS_FILE` / `CAP_UPDATE_CHECK` | optional | Settings file per start; `0` disables update checks. |

Baked into the image: `DATA_DIR=/data`. Derived at boot: `VALKEY_URL` composed from `VALKEY_HOST`.

### Deployment Dependencies

- Two Railway services (cap + valkey), each with a `/data` volume.
- A public domain for cap (Railway provides one) — the widget calls it from visitors' browsers over HTTPS.
- The valkey service must stay private-only: never attach a public domain or TCP proxy to it.
