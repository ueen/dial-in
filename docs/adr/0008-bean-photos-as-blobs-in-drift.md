# 8. Bean photos are square JPEGs stored as blobs in Drift

Date: 2026-11-28 · Status: accepted

## Context
A bean is its bag's photo plus an optional title (owner decision, CLAUDE.md §11.3). The app is a full PWA
(§11.5), so there is no file system on web, and offline-first means the photo has to live on the device.
Phone photos are several MB, and the crop step has to stay quick on web, where decoding runs in a worker.

## Decision
- `image_picker` delivers the photo, capped at 1800 px. `crop_your_image` provides only the gestures
  (a fixed square that the user moves and zooms the photo under). It reports the chosen rect, and
  `squareJpeg` (package `image`, run via `compute`) decodes once, applies EXIF orientation, crops, scales
  to at most **720 px** and encodes a **JPEG at quality 85** (about 60–120 KB).
- The bytes go in their own Drift table, `bean_photos(bean_id PK → beans ON DELETE CASCADE, bytes BLOB)`.
  `beans.photo_at` records when the photo last changed, so lists know whether a photo exists without
  loading it. `beanPhotoProvider(id)` streams the bytes on demand.
- The same code path runs on Android, iOS and web (Drift WASM keeps the blob in OPFS/IndexedDB).

## Consequences
One storage path on every platform, and photos move with the database (backup and a later sync).
The database grows by about 100 KB per bean, which is fine for a personal coffee shelf. A later
gallery-sized feature would want files plus thumbnails instead. Pick and crop sit behind
`photoPickerProvider` and `cropPhotoProvider`, so widget tests run without a camera or isolates.
