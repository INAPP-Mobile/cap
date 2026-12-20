# Cap — Railway wrapper
#
# Upstream: tiagozip/cap (Apache-2.0), 8.7k+ GitHub stars. Cap is a
# self-hosted, privacy-friendly CAPTCHA: proof-of-work and
# instrumentation challenges instead of visual puzzles, with a
# dashboard for site keys, rules, and analytics (capd).
#
# Pin: digest of upstream's official `tiago2/cap:4.1.4` image
# (pushed 2026-12-19). Digest-only FROM (no tag): Railpack fails to
# detect a Dockerfile whose FROM carries both a tag and a digest, so
# the digest-only form is required for redeploys to keep building
# (proven 2026-11-05, TimeTagger).
#
# Why this wrapper exists:
# - capd needs a Valkey/Redis companion for site keys, challenges,
#   and settings. This template ships one (valkey/ subdirectory,
#   private networking only, AOF persistence on its own volume) and
#   the entrypoint composes VALKEY_URL in shell from the single-ref
#   VALKEY_HOST template variable — composing several ${{...}} refs
#   inside one variable value is unreliable, single refs are not.
# - Analytics use capd's embedded DuckDB (the upstream DuckDB
#   compose shape), so no ClickHouse companion is needed; the
#   DuckDB file lives on the /data volume via DATA_DIR.
# - ADMIN_KEY (the dashboard password, min 12 chars, warns under
#   32) is a generated 48-character template secret, so the deploy
#   form asks for nothing. Read it back from this service's
#   Variables tab to log in. It also encrypts stored site-key
#   secrets — changing it needs ADMIN_KEY_PREVIOUS for one restart
#   (see README).
# - capd honors Railway's injected $PORT natively (src/index.js:
#   PORT || SERVER_PORT || 3000), so no port rewriting is needed.
#
# Healthcheck is "/health" — unauthenticated, returns 200 only when
# Valkey answers a PING within 2s, so a green healthcheck proves
# both services. No Docker HEALTHCHECK: Railway's external
# healthcheckPath is the probe.
#
# Memory: capd idles at ~30 MB (upstream figure); DuckDB analytics
# queries use up to 256 MB. Valkey is small. Hobby plan or above.

# tiago2/cap:4.1.4 (2026-12-19)
FROM tiago2/cap@sha256:5ed57a7a30e15c863dd3dcee478cf3de094a9791d6577a9c0a4c6760a18d5f4e

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/cap"

# Railway mounts persistent volumes root-owned; the stock image runs
# as the `bun` user, which cannot write the DuckDB file on /data.
# Run as root so the volume is writable.
USER root

ENV NODE_ENV=production \
    DATA_DIR=/data

COPY entrypoint.sh /railway-entrypoint.sh
RUN chmod +x /railway-entrypoint.sh

EXPOSE 3000

ENTRYPOINT ["/railway-entrypoint.sh"]
