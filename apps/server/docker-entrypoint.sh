#!/bin/sh
set -eu

# Ensure the persisted data directory exists and is writable.
# mihomo's home (geo/fakeip caches), profiles/, and active.yaml all live here.
mkdir -p "${DATA_DIR:-/data}/profiles"

# Seed the persisted mihomo binary from the image on first boot (fresh
# volume). If $MIHOMO_BIN already exists — including one mihomo's own
# /upgrade endpoint has since overwritten in place — leave it alone, or a
# self-upgrade would be wiped out on every container recreation.
mihomo_bin="${MIHOMO_BIN:-/data/mihomo}"
if [ ! -e "$mihomo_bin" ]; then
  cp /usr/local/bin/mihomo.seed "$mihomo_bin"
  chmod +x "$mihomo_bin"
fi

# Nitro's node-server binds NITRO_PORT/PORT (default 3000). Map the documented
# CONTROL_PORT onto it so the dashboard/control server listens where the README,
# compose, EXPOSE and HEALTHCHECK all promise (default 8080) — see #2056.
export PORT="${CONTROL_PORT:-8080}"

# Hand off to the Nitro node server as PID-1's child (tini reaps the kernel
# subprocess this server spawns).
exec node /app/server/index.mjs
