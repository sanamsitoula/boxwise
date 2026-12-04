# BoxWise — System Architecture (save-state)

Knowledge save-state for future work on the BoxWise app (`app/`). Read this
before planning any Mode C change to avoid re-tracing the codebase.

## Stack & key choices

- **Flutter 3.44 / Dart 3.12**, single codebase, iOS + Android (web scaffolded).
- **Persistence:** Hive (boxes `moves`, `rooms`, `boxes`, `checklists`) storing
  JSON-like `Map`s — chosen for offline-first + zero codegen. No `sqflite`/FTS
  because a single move is small enough for in-memory search.
- **State:** one `AppState extends ChangeNotifier`, provided at root via
  `ChangeNotifierProvider`. Screens read via `context.read`/`Consumer`.
- **Routing:** `go_router` (`lib/core/routes.dart`). `/move/*` redirects to `/`
  when no move is selected.
- **Recognition:** `google_mlkit_object_detection` on-device, wrapped in
  `ObjectDetectionService` — **always best-effort**, returns `[]` on failure;
  user edits are authoritative.

## Data model (always keep `toMap`/`fromMap` in sync)

- `Move { id, title, createdAt }`
- `Room { id, moveId, name, iconIndex, sortOrder }` — icons are an **index into
  the const `RoomIcons.all` list** in `lib/core/constants.dart`. Do NOT store
  `IconData` code points (triggers `non_const_argument_for_const_parameter`).
- `BoxItem { id, moveId, roomId, number, photoPaths[], contents[], status, notes[], createdAt }`
- `BoxStatus { packed, inTransit, unpacked }` (enum with `stage`, colors, labels).

Cascade deletes are handled in the repositories (`MoveRepository.delete` removes
its rooms + boxes; `RoomRepository.delete` removes its boxes).

## Rules of the codebase (follow when extending)

1. **The core loop stays the fastest path:** one tap to camera, one search bar.
   Do not bury box capture behind menus.
2. **Recognition is always editable + optional.** Never make ML a hard gate.
3. **Search is local & fuzzy.** New searchable fields must feed
   `SearchService.search` (build tokens there).
4. **Adding a new persistent field:** update model `toMap`/`fromMap`, then the
   repository/`AppState` methods. No adapters needed.
5. **Brand consistency:** reuse `NumberedBoxMotif`, `BoxCard`, `EmptyState`,
   `SectionHeader`. Palette = `BrandColors` in `core/constants.dart`. Numbers
   use heavy weights.
6. **Windows host build:** keep `kotlin.incremental=false` in
   `app/android/gradle.properties` (cross-drive Pub Cache fix).

## Button design system (premium UI)

All interactive surfaces share one tactile system (`lib/widgets/buttons.dart`):

- **Use `PrimaryButton` / `SecondaryButton` / `TertiaryButton` / `DestructiveButton`** for any
  action. They extend `BoxWiseButton` (same props: `label`, `icon`/`trailingIcon`,
  `isLoading`, `isExpanded`, `size`, `onPressed`). One primary action per screen.
- States are baked in: pressed = 0.98 scale + tonal shift + ripple (110ms); hover
  (desktop); focus ring (a11y); disabled = readable muted bg (not just opacity);
  loading = spinner with **no layout jump** (label kept in tree via invisible
  `Visibility`) + tap guard. Do not re-implement these — reuse the widgets.
- For custom tappable surfaces (cards, pills, rows) wrap with **`PressScale`**
  (uses raw `Listener`, so it never competes with the child `InkWell`'s tap).
- Shape/size tokens live in `core/constants.dart` (`ButtonShapes` 14/11/pill,
  `ButtonHeights` 52/44/44-min) and are wired into the theme for the Material
  buttons (`filledButtonTheme`, `outlinedButtonTheme`, `textButtonTheme`,
  `iconButtonTheme`, `floatingActionButtonTheme`, `chipTheme`). Prefer the custom
  button family over raw `FilledButton`/`TextButton` so loading/states are uniform.
- Destructive style is **restrained** (`BrandColors.danger`/`dangerTint`, soft
  tint + hairline) and always sits behind a confirmation dialog — do not make
  destructive actions bright red.
- Async actions (create move, rename, save box, delete move/room/box) toggle
  `isLoading` via `StatefulBuilder` in dialogs / state fields on screens.

## Known limitations / future work (strategy roadmap §10)

- Photos stored as absolute paths → no cross-device sync yet (Phase 2/3 cloud
  sync). For multi-user shared moves, introduce a sync layer behind the existing
  repository interfaces so screens don't change.
- Fuzzy search is in-memory; fine for one move, revisit (`drift` + FTS5) if
  long-term storage mode (Phase 3) grows the dataset.
- `web` target compiles but photo capture/display is mobile-only.
- ML Kit default model has limited labels; consider a custom/auto-ML model or a
  cloud vision fallback later if recognition quality is insufficient.

## Verification commands

```bash
cd app
flutter analyze   # must be clean
flutter test
flutter build apk --debug
```
