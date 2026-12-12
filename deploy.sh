#!/usr/bin/env bash
# Deploy ronishbhatt.com: refresh the signed snapshot from the relay (baked on
# the host, in its sandbox for build jobs: tools/box.sh), then one rsync to the
# box. No rebuild — nginx serves the directory as is.
set -euo pipefail
cd "$(dirname "$0")"
tools/box.sh bake || echo "bake failed — deploying with the previous snapshot"
rsync -az --delete --exclude .DS_Store public/ "${SITE_HOST:?set SITE_HOST=user@host}":/var/www/ronishbhatt.com/
echo "deployed → https://ronishbhatt.com"
