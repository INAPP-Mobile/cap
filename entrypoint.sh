#!/bin/sh
# Railway entrypoint for Cap (capd).
#
# Composes VALKEY_URL from the single-ref VALKEY_HOST template
# variable (${{valkey.RAILWAY_PRIVATE_DOMAIN}}), then execs the
# upstream server exactly as the stock image does
# (ENTRYPOINT ["bun", "run", "./src/index.js"], workdir /usr/src/app).
# capd reads PORT itself, so Railway's injected port just works.
set -e

: "${ADMIN_KEY:?ADMIN_KEY must be set (generated deploy-form field)}"
: "${VALKEY_HOST:?VALKEY_HOST (Valkey companion) is not set}"

export VALKEY_URL="redis://${VALKEY_HOST}:6379"
export DATA_DIR="${DATA_DIR:-/data}"
mkdir -p "$DATA_DIR"

cd /usr/src/app
exec bun run ./src/index.js
