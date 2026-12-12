# ronishbhatt.com

A personal website whose pages are signed Nostr events. The HTML shell is 22 lines; everything else (layout, stylesheet, every block of content) is a kind 30078 event signed by the site key, served from a self-hosted [strfry](https://github.com/hoytech/strfry) relay with public relays as backups, verified in the browser, and assembled on the fly. The content is veiled with NIP-44 using a key that is literally the favicon: the 8 × 8 mosaic encodes 32 bytes, one shade of green per hex digit.

Also in this repo: **NOSTR ORBIT**, a timechain view of any Nostr profile (`public/projects/`).

![the voxel chain](docs/orbit-voxel-chain.png)

## What is here

- `public/index.html`: the shell. Import map, integrity hashes, a snapshot of event ids, one module script.
- `public/js/`: `boot.js` (the only script a visitor runs until they interact), `store.js` (relay pool, verification, unveiling, the NIP-13 miner), `ui.js`, `chat.js` (NIP-17 gift-wrapped chat gated by proof of work), `presence.js` (other readers drawn orbiting the key through ephemeral events, and 99 achievements; nothing about a reader leaves their browser), `owner.js` (the editor; the owner signs in their own client, keys never touch the server), `wild.js` (the optional visual mode).
- `public/orbit/index.html` and `public/projects/js/orbit/`: NOSTR ORBIT. Timestamps become block heights through the real difficulty schedule (`epochs.js`, refreshed by `tools/epochs.mjs`, merged live from mempool.space, about five blocks either way). Every halving era is a ring. Every Bitcoin block is a voxel: 12 × 12 make a day, 14 days make an epoch, epochs coil upward 26 to a turn so one turn is a year. Epochs are also mempool-style blocks whose contents are your notes laid out as a treemap, coloured by the replies, reactions and zaps the relays report. There is a playhead you can scrub and replay. No graphics library; the 3D is a software projection on a 2D canvas that only draws on input.
- `tools/bake.mjs`: fetches and verifies the site events, pre-renders the HTML, hashes the modules, writes the import map and the content security policy.
- `tools/dev.sh`: two in-memory relays with the production write policy, a bake, and a static server, all against a throwaway key.
- `tools/smoke.mjs`: drives headless Chrome over the DevTools protocol, at desktop, narrow and phone sizes, and checks what has broken before: the chat subscribing for replies, retired sections, overflow, the achievements, presence across a reload, console errors and failed requests. `--e2e` also sends a real gift wrap to a throwaway visitor through the backups and waits for it in the chat.
- `tools/mirror.mjs`: copies everything the site key signed from the primary relay to another relay. Run it when a backup changes.
- `public/.well-known/nostr.json`: NIP-05.

![your blocks](docs/orbit-blocks.png)

## Run it

```
npm install
tools/dev.sh          # http://localhost:8788, relays on :7777 and :7778
./deploy.sh           # bake on the host (tools/box.sh), then rsync public/ to it
npm run smoke         # against https://ronishbhatt.com; add a URL for a local bake, --e2e for a reply round trip
```

`tools/box.sh dev`, `smoke`, `local`, `bake` or `node tools/<tool>.mjs` run the same tools on the host instead of this machine, inside the host's sandbox for build jobs, with the dev ports forwarded back over ssh.

The relay write policy (proof-of-work tiers per event kind, gift-wrap limits) lives with the host configuration; a standalone copy is being extracted into [doorway](https://github.com/sunmoonron/doorway).

## License

MIT. The vendored libraries in `public/vendor/` keep their own licenses (preact, htm, marked, DOMPurify, nostr-tools).
