# 13. Own camera, JSON backup, planned grinds and a filtered history

Date: 2026-12-10 · Status: accepted

## Context
Owner rounds 12–13 asked for a bean camera that frames the square label directly, a settings sheet with a
backup, a Taste & Fix "Save" that actually moves the grinder's suggestion, only James Hoffmann's filter
recipes for now, and a brew history whose filters can be let go without reloading the sheet.

## Decision
- **Bean camera.** A full-screen `camera` preview with a square frame replaces the separate crop step. The
  gallery still goes through `image_picker`; both end in the same square JPEG (ADR 0008). On web the browser's
  camera is used through the same plugin.
- **Backup.** One JSON file: every Drift table dumped generically over `db.allTables` (blobs as base64) plus a
  format and schema version. Import asks "Sure?", then replaces everything in one transaction with foreign keys
  deferred, so table order doesn't matter. Files go through a small `BackupFiles` interface (share sheet /
  `file_selector`), faked in tests. No account, no server: the file is the sync.
- **Planned grinds (schema 12).** `grind_settings.planned` marks where Taste & Fix says to go next time. The
  suggestion for a bean × grinder × method is the newest good *or planned* setting, so a fix beats an older
  good one; brewing there and finishing marks it good as usual.
- **Hoffmann only.** The seed library keeps Hoffmann's recipes. The v12 migration deletes the other
  Timer.Coffee seeds by name (`retired_seeds.dart`); recipes the user made or renamed stay.
- **History filter.** Two chips, the picked bean and the brew's method, both on by default and remembered
  (`HistoryScope`). The sheet watches every chip combination at once and shows the union, with entries not in
  the current filter collapsed (fade, then the gap closes). A chip therefore never reloads the list, and
  switching is instant. Each brew is its own card (press and hover state); Taste & Fix opens the same sheet
  to pick which brew to fix.

## Consequences
- Four combinations of two small, limited queries stay live while the sheet is open; cheap at these sizes.
- The backup records its schema version. A newer backup is refused; an older one imports the tables and
  columns this version knows, newer columns keep their defaults. A renamed or reshaped column would need a
  step in the importer.
- Retiring seeds by name keeps a user's edits only if they renamed the recipe; an edited but same-named seed
  is removed. Acceptable for an alpha.
