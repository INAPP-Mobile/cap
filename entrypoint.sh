#!/bin/sh
# Railway entrypoint for Cap (capd).
#
# Composes VALKEY_URL from the single-ref VALKEY_HOST template
# variable (${{valkey.RAILWAY_PRIVATE_DOMAIN}}), waits for the
# Valkey companion to accept TCP connections, then execs the
# upstream server exactly as the stock image does
# (ENTRYPOINT ["bun", "run", "./src/index.js"], workdir /usr/src/app).
# capd reads PORT itself, so Railway's injected port just works.
#
# The wait matters on first install: both services start together,
# private DNS for the companion can lag, and capd exits hard when
# Valkey is unreachable — without the wait it crash-loops, burns
# its restart retries, and fails the /health healthcheck even
# though nothing is actually broken (proven in template-source e2e).
set -e

: "${ADMIN_KEY:?ADMIN_KEY must be set (generated deploy-form field)}"
: "${VALKEY_HOST:?VALKEY_HOST (Valkey companion) is not set}"

export VALKEY_URL="redis://${VALKEY_HOST}:6379"
export DATA_DIR="${DATA_DIR:-/data}"
mkdir -p "$DATA_DIR"

bun -e '
const net = require("net");
const host = process.env.VALKEY_HOST;
const deadline = Date.now() + 280_000;
const attempt = () => {
  const sock = net.connect(6379, host);
  sock.setTimeout(3000);
  sock.on("connect", () => { sock.end(); process.exit(0); });
  const retry = () => {
    sock.destroy();
    if (Date.now() > deadline) {
      console.error(`[cap] Valkey at ${host}:6379 unreachable after 280s, starting anyway`);
      process.exit(0);
    }
    setTimeout(attempt, 2000);
  };
  sock.on("error", retry);
  sock.on("timeout", retry);
};
attempt();
'

cd /usr/src/app
exec bun run ./src/index.js
