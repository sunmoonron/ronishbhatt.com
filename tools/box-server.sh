#!/usr/bin/env bash
# The host half of tools/box.sh. It runs in ~/site-box there.
set -euo pipefail
cd "$(dirname "$0")/.."
if [ "${1:-}" != --inside ]; then
    # Node, Python and Chromium from tools/shell.nix; the job itself inside box-run
    exec nix-shell tools/shell.nix --run \
        "box-run --name site -e CHROME -e FONTCONFIG_FILE . -- bash tools/box-server.sh --inside$(printf ' %q' "$@")"
fi
shift
if [ ! -d node_modules ] || [ package-lock.json -nt node_modules/.package-lock.json ]; then
    npm ci --no-audit --no-fund --silent
fi
case "$1" in
    bake)  shift; exec node tools/bake.mjs "$@" ;;
    smoke) shift; exec node tools/smoke.mjs "$@" ;;
    dev)   exec bash tools/dev.sh ;;
    local) exec bash tools/local.sh ;;
    *)     exec "$@" ;;
esac
