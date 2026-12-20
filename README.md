# Cap

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/cap?utm_campaign=cap)

Cap is a self-hosted, privacy-friendly CAPTCHA (8.7k+ GitHub stars, Apache-2.0) — proof-of-work and instrumentation challenges instead of visual puzzles, image picking, or third-party tracking. This template deploys the capd server and dashboard with a Valkey companion and embedded DuckDB analytics: no ClickHouse, no manual setup, and a generated admin key, so the deploy form asks for nothing.

![Cap dashboard (upstream screenshot)](assets/capd-overview.webp)

*Dashboard screenshot from the upstream Cap project (tiagozip/cap).*

## Deploy and Host

One click deploys two services:

- **cap** — the capd server + dashboard, official upstream image `tiago2/cap` v4.1.4 pinned by digest, volume at `/data` (DuckDB analytics + IP databases). Public domain attached; healthcheck `GET /health` (200 only when Valkey answers).
- **valkey** — Valkey 9 (Alpine, pinned by digest) holding site keys, challenges, settings, and rules, with AOF persistence on its own `/data` volume. Private networking only — never attach a public domain or TCP proxy to it.

After deploying, open the cap service's **Variables** tab and copy `ADMIN_KEY` — that is your dashboard password. Log in at your Railway domain and create your first site key. Each site key gives you a widget endpoint (`https://<your-domain>/<siteKey>/`) and a secret for server-side verification at `/<siteKey>/siteverify`, the same shape reCAPTCHA uses.

Two settings worth doing in the dashboard under **Instance settings**:

- **Visitor location → Your proxy or CDN**: pick the **Nginx** preset (Railway's edge forwards `X-Real-IP` / `X-Forwarded-For`). Without it, capd sees the proxy's IP for every visitor and everyone shares one rate limit.
- Keep `ADMIN_KEY` somewhere safe. It also encrypts stored site-key secrets; to rotate it, set the new value plus `ADMIN_KEY_PREVIOUS` (the old value) for one restart, then remove `ADMIN_KEY_PREVIOUS`.

## Why Deploy

- **No visual puzzles, no tracking** — proof-of-work challenges visitors barely notice, and no Google/hCaptcha scripts or cookies on your pages.
- **You own the data** — site keys, rules, and analytics live in your Valkey and DuckDB volumes, not a SaaS account.
- **Dashboard included** — site keys, difficulty rules, events, country/network breakdowns, webhooks, and a REST API / MCP server for automation.
- **Lightweight** — capd idles around 30 MB; DuckDB analytics queries use up to 256 MB. Hobby plan or above is plenty.
- **Pinned and verified** — digest-pinned upstream images, e2e-tested on the real one-click install path (log in, create a site key, solve + verify a challenge).

## Common Use Cases

- **Contact forms** — stop spam bots flooding your inbox without a puzzle.
- **Signups** — block automated account creation on your app.
- **API endpoints** — guard expensive or abuse-prone routes with a token check.
- **reCAPTCHA/hCaptcha exit** — same siteverify shape, self-hosted.

## Configuration

The deploy form is zero-field: both variables below are set for you. Everything else is configured in the dashboard (**Instance settings** / **Key settings**).

| Variable | Value | Notes |
| --- | --- | --- |
| `ADMIN_KEY` | `${{secret(48)}}` | Dashboard password. Generated once — read it from the cap service Variables tab. Min 12 chars; also encrypts stored site-key secrets. |
| `VALKEY_HOST` | `${{valkey.RAILWAY_PRIVATE_DOMAIN}}` | Valkey companion host, auto-wired over private networking. The entrypoint composes `VALKEY_URL` from it. |
| `ADMIN_KEY_PREVIOUS` | optional | Old admin key for one restart when rotating `ADMIN_KEY`, then remove. |
| `CLICKHOUSE_URL` / `ANALYTICS` | optional | Shared ClickHouse analytics across replicas, or `ANALYTICS=redis` (hourly totals) / `off`. Unset = embedded DuckDB on `/data`. |
| `VALKEY_URL` / `REDIS_PREFIX` / `VALKEY_SENTINELS` | optional | Bring your own Valkey/Redis, share a database with a key prefix, or use Sentinels. |
| `CAP_SETTINGS_FILE` / `CAP_UPDATE_CHECK` | optional | Settings file applied on every start; set `CAP_UPDATE_CHECK=0` to disable update checks. |
| `DATA_DIR` / `PORT` / `SERVER_HOSTNAME` | baked / injected | `DATA_DIR=/data` is baked into the image; Railway injects `PORT` and capd honors it. |

### Deployment Dependencies

| Setting | Value |
| --- | --- |
| Runtime | Bun (official `tiago2/cap` image) + Valkey 9 Alpine |
| Plan | Hobby or above; two small services, two volumes |
| Port | Railway's injected `$PORT`, honored natively by capd |
| Persistence | cap volume `/data` (DuckDB analytics); valkey volume `/data` (AOF: site keys, settings, rules) |
| Healthcheck | `GET /health` (unauthenticated; 200 only when Valkey answers) |
| Upstream | `tiagozip/cap` v4.1.4, Apache-2.0 |

- A public domain for cap (Railway provides one; a custom domain works too) — the widget calls it from your visitors' browsers over HTTPS.
- The valkey service must stay private-only.
