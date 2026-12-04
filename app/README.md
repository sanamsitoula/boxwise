# BoxWise — Smart Moving & Box Tracker

> **Know what's in every box, instantly.**

BoxWise turns a photo into a searchable memory of what's inside a sealed box.
The whole product is one core loop: **photograph → auto-remember → search later.**
One tap to snap a box, one search bar to find anything.

Cross-platform mobile app built with **Flutter** (iOS + Android from a single
codebase). Implements the full spec from `../boxwise-strategy.md` §6.

---

## Core features (strategy §6)

| Flow | Where |
|---|---|
| 1. Start a move + add rooms | `lib/features/moves/` |
| 2. Add a box — **camera-first** (one tap → snap → auto-numbered per room) | `lib/features/boxes/add_box_screen.dart` |
| 3. Content recognition — on-device ML Kit object detection, **always editable** | `lib/services/object_detection_service.dart` |
| 4. Search — single prominent bar, **offline fuzzy/partial** matching | `lib/features/search/search_screen.dart`, `lib/services/search_service.dart` |
| 5. Room & box browser — photo-album grid, not a spreadsheet | `lib/features/rooms/`, `lib/widgets/box_card.dart` |
| 6. Move-day mode — load/unload tracking with per-room progress | `lib/features/move_day/move_day_screen.dart` |
| 7. Packing checklist — secondary pre-move tasks | `lib/features/checklist/checklist_screen.dart` |

Plus: multiple photos per box, pinch-to-zoom review (`photo_view`), and a
consistent numbered-box + magnifier brand motif (`lib/widgets/numbered_box_icon.dart`).

---

## Architecture

Clean layered architecture, offline-first:

```
lib/
  main.dart                 # inits Hive storage, provides AppState
  app.dart                  # MaterialApp.router + brand theme
  core/                     # theme, routes (go_router), constants, utils
  data/
    models/                 # Move, Room, BoxItem, BoxStatus (toMap/fromMap)
    storage/                # HiveStore (offline boxes), PhotoStore (app-dir photos)
    repositories/           # Move/Room/Box repositories (cascade deletes)
  services/                 # ObjectDetectionService (ML Kit), SearchService (fuzzy)
  providers/app_state.dart  # ChangeNotifier — single source of truth
  widgets/                  # numbered box motif, box card, empty state, headers
  features/                 # moves, rooms, boxes, search, move_day, checklist
```

- **Persistence:** Hive (`moves`, `rooms`, `boxes`, `checklists` boxes storing
  plain JSON-like maps — no codegen). A single move has tens–hundreds of boxes,
  so search runs in-memory and is instant without native FTS.
- **State:** `Provider` + `ChangeNotifier` via a single `AppState`.
- **Routing:** `go_router`; the `/move` area redirects to `/` if no move is
  selected.
- **Photos:** saved to the app documents directory; absolute paths stored in
  Hive (offline-first; cloud sync is a future phase).

See `../system_architecture.md` for the design rationale and extension points.

---

## Getting started

```bash
cd app
flutter pub get
flutter run                 # run on a connected device/emulator
```

### Build

```bash
flutter build apk --debug   # Android
flutter build ios           # iOS (on macOS with Xcode)
```

### Quality gates

```bash
flutter analyze             # static analysis (must be clean)
flutter test                # widget tests
```

---

## Platform / environment notes

- **ML Kit object detection** runs on-device. Suggestions are best-effort: if the
  model is unavailable or recognition fails, the user simply types the contents —
  the core pack loop is never blocked.
- **Photos** are stored as files and displayed via `Image.file`; this is a
  mobile-first feature. (The `web` platform target is scaffolded but photo
  capture/display is mobile-only for now.)
- **Windows build host:** if your Pub Cache (`%LOCALAPPDATA%\Pub\Cache`, usually
  on `C:\`) and the project live on **different drives**, the Kotlin incremental
  compiler throws *"this and base files have different roots"*. The included
  `android/gradle.properties` sets `kotlin.incremental=false` to work around this.

---

## Strategy mapping

This app delivers Section 6 of `../boxwise-strategy.md`. Marketing launch assets
(Sections 7–9: social posts, ad scripts, product demo script) live in
`../marketing/`. Brand voice, palette and the numbered-box motif follow §5.
