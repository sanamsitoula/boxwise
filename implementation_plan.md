# BoxWise — Implementation Plan

Executing `boxwise-strategy.md` in full:
- **Part A** → Flutter app (Strategy §6)
- **Part B** → Marketing assets (Strategy §7 social posts, §8 ad scripts, §9 demo script)

Environment confirmed: Flutter 3.44.4 / Dart 3.12.2 / Windows. Project dir currently empty (only the strategy md).

---

## PART A — Flutter App (Strategy §6)

### Key technical decisions (mapping to §6 "Technical notes")
| Concern | Decision | Why |
|---|---|---|
| Persistence | **Hive** (`hive` + `hive_flutter`) | Offline-first (strategy explicitly lists hive). A single move = tens to low-hundreds of boxes, so search over loaded objects is instant without native FTS complexity. |
| Search | **In-memory fuzzy search** (Dart) over loaded boxes | Works fully offline, no network dep (strategy: "search works instantly without network"). Substring + token-set fuzzy matching. |
| Content recognition | **`google_mlkit_object_detection`** (on-device) | Strategy's first-choice recommendation. Auto-suggest contents list, always user-editable. Graceful degradation: if ML unavailable/fails, user types contents manually — core loop never blocked. |
| Photo capture | **`image_picker`** | One-tap capture, multiple photos per box. Strategy lists both `camera` and `image_picker`; image_picker is the lighter cross-platform choice for a camera-first add flow. |
| Photo review | **`photo_view`** | Pinch-to-zoom on box photos (strategy requirement). |
| Photo storage | **`path_provider`** + manual save | Persist photos in app docs dir; store relative path in Hive. |
| State mgmt | **Provider + ChangeNotifier** with a repository layer | Honors "prioritize Flutter-native packages first / single maintainable codebase." Light, official, testable. |
| Routing | **`go_router`** | Official Flutter team package; clean named navigation. |
| Platforms | **iOS + Android** single codebase | Strategy target. |

**State:** Material 3, deep teal/navy anchor + warm amber accent, off-white bg, sturdy sans-serif (default M3 type, bold weights for box numbers), numbered-box-with-magnifier motif widget reused in empty states / loading / branding.

### Data model (§6 "Core data model")
- `Move`: id, title (e.g. "Apartment → New House, July 2026"), createdAt, rooms[].
- `Room`: id, moveId, name, icon, sortOrder.
- `Box`: id, roomId, moveId, number (auto per room, e.g. "Box 7 — Kitchen"), photos[] (rel paths), contents[] (strings), status (packed/inTransit/unpacked), notes[] (fragile, openFirst...), createdAt.
- `BoxStatus`: enum + helper labels/colors.

### Core flows (§6) → screen mapping
1. Start a move + rooms → `features/moves/`
2. Add a box (camera-first) → `features/boxes/add_box_screen.dart` (one tap → camera → capture → ML suggest → edit/confirm)
3. Content recognition → `services/object_detection_service.dart`
4. Search → `features/search/search_screen.dart` + `services/search_service.dart`
5. Room & box browser (photo-album grid) → `features/rooms/`
6. Move-day mode (load/unload checklist + per-room progress) → `features/move_day/`
7. Packing checklist (secondary) → `features/checklist/`

### File manifest
```
[NEW] pubspec.yaml
[NEW] analysis_options.yaml
[NEW] .gitignore
[NEW] README.md
[NEW] lib/main.dart
[NEW] lib/app.dart
[NEW] lib/core/theme.dart
[NEW] lib/core/routes.dart
[NEW] lib/core/constants.dart
[NEW] lib/data/models/box_status.dart
[NEW] lib/data/models/move.dart
[NEW] lib/data/models/room.dart
[NEW] lib/data/models/box.dart
[NEW] lib/data/storage/hive_setup.dart
[NEW] lib/data/storage/photo_store.dart
[NEW] lib/data/repositories/move_repository.dart
[NEW] lib/data/repositories/box_repository.dart
[NEW] lib/services/object_detection_service.dart
[NEW] lib/services/search_service.dart
[NEW] lib/providers/app_state.dart
[NEW] lib/widgets/numbered_box_icon.dart
[NEW] lib/widgets/box_card.dart
[NEW] lib/widgets/empty_state.dart
[NEW] lib/widgets/section_header.dart
[NEW] lib/features/moves/move_list_screen.dart
[NEW] lib/features/moves/move_detail_screen.dart
[NEW] lib/features/rooms/room_browser_screen.dart
[NEW] lib/features/boxes/add_box_screen.dart
[NEW] lib/features/boxes/box_detail_screen.dart
[NEW] lib/features/search/search_screen.dart
[NEW] lib/features/move_day/move_day_screen.dart
[NEW] lib/features/checklist/checklist_screen.dart
```

### Verification
- `flutter pub get`
- `flutter analyze` (must be clean)
- `flutter build apk --debug` (compile check on Windows host)

---

## PART B — Marketing Assets (Strategy §7–9)

```
[NEW] marketing/social_posts.md        (§7 — 10 posts, concepts + captions)
[NEW] marketing/ad_scripts.md          (§8 — 5× 10s ad scripts)
[NEW] marketing/product_demo_script.md (§9 — 60–75s demo, shot-by-shot)
```
These reproduce the strategy content formatted as ready-to-use production files (no code).

---

## Execution order
1. Part B (marketing md files) — fast, independent.
2. Part A scaffolding: pubspec + core + models + storage + services.
3. Part A providers + widgets + features/screens.
4. Wire routes + main + app.
5. Verification: pub get → analyze → build apk --debug.
6. Update README + `system_architecture.md` (knowledge save-state).

**Awaiting approval of this plan before writing any code.**
