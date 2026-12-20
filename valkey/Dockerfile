# Valkey companion for the Cap Railway template.
#
# capd stores site keys, challenges, settings, and rules in
# Valkey/Redis — this is state, not a cache, so AOF persistence is
# on (upstream's DuckDB compose shape: appendonly everysec,
# snapshot 60 1, noeviction) and /data is a Railway volume.
#
# No password and protected-mode off, matching upstream compose:
# this service gets no public domain and is reachable only over
# the project's private network. Never attach a public domain or
# TCP proxy to it.
#
# Pin: digest of `valkey/valkey:9-alpine` (2026-12-09), digest-only
# FROM for the Railpack reason in the root Dockerfile. The stock
# entrypoint starts as root, chowns the data dir, and drops to the
# valkey user via gosu, so Railway's root-owned volume works.

# valkey/valkey:9-alpine (2026-12-09)
FROM valkey/valkey@sha256:ae04a5023e8dcdcf6aee74542ca38e1e55769bad888e7b2fb99c232b6a63b21a

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/cap"

EXPOSE 6379

CMD ["valkey-server", "--appendonly", "yes", "--appendfsync", "everysec", "--save", "60", "1", "--maxmemory-policy", "noeviction", "--protected-mode", "no", "--loglevel", "warning"]
