# 3. Drift (SQLite) for local storage, including web

Date: 2026-11-27 · Status: accepted (implemented from Phase 2)

## Context
v1 is offline-first, with no backend, and ships as a full PWA. The data is relational (bean × grinder ×
method → setting history, sessions → brews → taste notes).

## Decision
Use **Drift**: SQLite on Android/iOS and the WASM build on the web. Repositories expose domain types,
never Drift rows.

## Consequences
One schema with migrations for all platforms. Web needs the `sqlite3.wasm` + worker assets in `web/`.
Images are stored outside the database (documents dir / IndexedDB).
