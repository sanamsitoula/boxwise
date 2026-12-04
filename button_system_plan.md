# BoxWise — Premium Button Design System (implementation plan)

Goal: rebuild every button in `app/` into one cohesive, native-feeling, premium
system per the 12-section spec. Apply it across all screens.

## Approach

Flutter's Material buttons already give ripple + tonal-press + hover + focus +
disabled. What they **don't** give (and the spec demands): **press-scale
(0.97–0.99)**, a true **loading state with no layout jump + tap-guard**, optical
focus rings, and a single shared design language across custom tappable surfaces.
So I'll add a small custom button family on top of Material + a press wrapper,
then drive the theme so everything else (chips, FABs, icon buttons, dialogs)
inherits the same shape/height/type tokens.

## Design tokens (new in `core/constants.dart`)

- `BrandColors.danger = 0xFFB23A2E`, `dangerTint = 0xFFFBE7E3`, `dangerDark = 0xFF8C2A20`, `success = 0xFF3E7C5B`, `focus`.
- `ButtonShapes`: standard = 14, compact = 11, pill (stadium) = reserved for chips/tags/FAB.
- `ButtonHeights`: standard = 52, compact = 44; min touch = 44.

## New widget family — `lib/widgets/buttons.dart`

| Widget | Use | Style |
|---|---|---|
| `PrimaryButton` | main action | filled teal, white text, strongest |
| `SecondaryButton` | supporting | soft teal tint + teal text + hairline |
| `TertiaryButton` | low priority | no container, teal text, subtle wash on press |
| `DestructiveButton` | delete/remove (restrained) | soft danger tint + danger text + danger hairline — **not** aggressive red |

Shared props: `label`, leading `icon`, `trailingIcon`, `onPressed`, `isLoading`,
`isExpanded`, `size` (standard/compact), `enabled`.

**States implemented (spec §6):**
- default → clean
- pressed → 0.98 scale (AnimatedScale, 110ms) + tonal bg shift + ripple
- hover (web/desktop) → subtle tonal lift
- focused → 2px focus ring (accessibility) via `Focus`
- disabled → muted bg + readable text (not just opacity)
- loading → 18px spinner, **width preserved** via Stack + invisible content, taps blocked

Each `Semantics(button, enabled)` + correct min touch target.
Also exports `PressScale` — a tiny wrapper to give existing custom tappable
surfaces (cards, pills, rows) the same tactile press-scale + ripple.

## Theme upgrades — `core/theme.dart`

- `filledButtonTheme` / `outlinedButtonTheme` / `textButtonTheme`: radius 14, height 52, medium/semibold weight, **no all-caps**, consistent padding, proper disabled (readable), focus outlines.
- `iconButtonTheme`: 44 min target, splash.
- `floatingActionButtonTheme`: teal, radius 16, restrained elevation, pressed tonal.
- `chipTheme`: radius 10 (pills for tags/filters only — per spec).
- Splash/highlight colors tuned to brand.

## Screen-by-screen application

- **empty_state, section_header** → `PrimaryButton` / `TertiaryButton`.
- **move_list**: FAB themed; Create-move dialog = `PrimaryButton` w/ **loading**; Cancel = `TertiaryButton`; delete dialog = `DestructiveButton`; tappable move rows = `PressScale`.
- **move_detail**: FAB themed; rename Save = `PrimaryButton` w/ loading; delete = `DestructiveButton`; "Add room" = tertiary; quick-action & room cards = `PressScale`; bottom-sheet preset chips + custom Add = consistent.
- **room_browser**: FAB themed; empty CTA = `PrimaryButton`.
- **add_box**: "Save box" = `PrimaryButton` w/ **loading** + double-tap guard; "Re-scan" = `TertiaryButton`; capture tile = `PressScale`; icon/text alignment 8–12px gaps.
- **box_detail**: status pills + cycle buttons = `PressScale`; "Edit" = tertiary; delete dialog = `DestructiveButton`; icon/label spacing.
- **move_day**: box rows + cycle buttons = `PressScale` for tactile feel.
- **search / checklist**: icon buttons themed (44 target), spacing.

## Scrolling & interaction (spec §11)

Audit confirms no nested uncontrolled scroll views (each screen is one
ListView/GridView/CustomScrollView). Keep natural physics, keep `SafeArea` on
bottom action bars. No new churn expected — just verify after.

## Consistency checklist applied (spec §12)

Shared shape/height/type tokens, 18–22px icons, 8–12px icon↔text gaps, full-width
margins = 16px, primary action stands out per screen (no competing primaries),
loading states preserve width, destructive actions restrained + behind confirms.

## Verification

`flutter analyze` (clean) · `flutter test` · `flutter build apk --debug`.

## File manifest

```
[NEW]   app/lib/widgets/buttons.dart
[MODIFY] app/lib/core/constants.dart        (danger/success colors + shape/height tokens)
[MODIFY] app/lib/core/theme.dart            (full button theming)
[MODIFY] app/lib/widgets/empty_state.dart   (PrimaryButton)
[MODIFY] app/lib/widgets/section_header.dart (TertiaryButton)
[MODIFY] app/lib/features/moves/move_list_screen.dart
[MODIFY] app/lib/features/moves/move_detail_screen.dart
[MODIFY] app/lib/features/rooms/room_browser_screen.dart
[MODIFY] app/lib/features/boxes/add_box_screen.dart
[MODIFY] app/lib/features/boxes/box_detail_screen.dart
[MODIFY] app/lib/features/move_day/move_day_screen.dart
[MODIFY] app/lib/features/checklist/checklist_screen.dart
[MODIFY] app/lib/features/search/search_screen.dart  (icon button spacing only, minor)
```

**Awaiting approval before writing code.**
