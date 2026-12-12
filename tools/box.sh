#!/usr/bin/env bash
# Run this repo's Node tools on the host instead of on this machine.
#
#   tools/box.sh bake                   refresh public/ from the relays (deploy.sh runs this)
#   tools/box.sh smoke [url] [--e2e]    the page in headless Chromium: what has broken before
#   tools/box.sh dev                    the playground (tools/dev.sh): http://127.0.0.1:8788, relays on :7777 and :7778
#   tools/box.sh local                  the real page against the real relays (tools/local.sh): http://127.0.0.1:8789
#   tools/box.sh node tools/mirror.mjs wss://...    any other tool
#
# The working tree as it is right now, uncommitted edits included, is copied to
# ~/site-box on the host, and the command runs there inside box-run, the host's
# sandbox for build jobs (no sudo, nothing else of the home folder, no way into
# the home network), with Node, Python and Chromium from tools/shell.nix.
# Packages are installed there, inside the sandbox, whenever package-lock.json
# changes. What the bake writes comes back into public/ here, to be committed
# and deployed. dev and local reach this machine through the ssh connection
# (ssh -L) and stop with it. smoke --shots DIR: give a relative DIR, it is
# copied back.
#
#   SITE_HOST   ssh destination of the host (the one deploy.sh uses)
set -euo pipefail
cd "$(dirname "$0")/.."
host=${SITE_HOST:?set SITE_HOST=user@host}
if [ $# -eq 0 ]; then sed -n '4,8p' "$0" | cut -c3-; exit 2; fi
rsync -az --delete --exclude /.git/ --exclude /node_modules/ --exclude /.dev/ --exclude /.home/ --exclude .DS_Store \
    ./ "$host:site-box/"
remote="bash site-box/tools/box-server.sh$(printf ' %q' "$@")"
case "$1" in
    dev)   exec ssh -tt -o ExitOnForwardFailure=yes -L 8788:127.0.0.1:8788 -L 7777:127.0.0.1:7777 -L 7778:127.0.0.1:7778 "$host" "$remote" ;;
    local) exec ssh -tt -o ExitOnForwardFailure=yes -L 8789:127.0.0.1:8789 "$host" "$remote" ;;
esac
ssh "$host" "$remote"
case "$1" in
    bake)  rsync -az --delete --exclude .DS_Store "$host:site-box/public/" public/ ;;
    smoke) for ((i = 1; i < $#; i++)); do
               if [ "${!i}" = --shots ]; then j=$((i + 1)); rsync -az "$host:site-box/${!j}/" "${!j}/"; fi
           done ;;
esac
