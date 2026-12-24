# Sognare Sales
- One file per screen in `js/`. Shared pieces go in `js/ui.js`, sums in `js/logic.js`.
- Only `js/store.js` (and the sync session in `js/sync.js`) touches storage.
- Money is whole centavos. Sales and stock entries are never edited: void a sale, or add a new entry.
- Text goes on the page through `el()`, never `innerHTML`.
- Scripts are plain (no modules), so `index.html` also opens from a folder.
- The Log Book shares this web address: keep cache names starting with `sales-` and the sync session key separate.
- Bump `CACHE_VERSION` in `service-worker.js` on every change.
