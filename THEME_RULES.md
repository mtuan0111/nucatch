# Theme Architecture & Implementation Rules for Claude

This document defines the rules and conventions for designing, implementing, and extending themes in the `{Project}` application. Claude should strictly adhere to these rules when working on UI, widgets, and design tokens.

---

## 1. Core Architecture: Master & Derived Themes

The theme architecture is based on a **Master Theme (Single Source of Truth) + Derived Theme Overrides** pattern:

```text
               ┌──────────────────────────────┐
               │         Master Theme         │
               │  - Baseline Tokens (Palette) │
               │  - Baseline Motion & Curves  │
               │  - Fallback Widget Look      │
               └──────────────┬───────────────┘
                              │
             inherits & overrides deltas only
                              │
     ┌────────────────────────┼────────────────────────┐
     ▼                        ▼                        ▼
┌──────────────┐       ┌──────────────┐       ┌──────────────┐
│   Theme 1    │       │   Theme 2    │       │   Theme 3    │
│ (e.g. Glow)  │       │ (e.g. Pixel) │       │ (e.g. Clay)  │
└──────────────┘       └──────────────┘       └──────────────┘
```

1. **Master Theme Responsibility**:
   - Defines default tokens for color roles, type scale, geometric dimensions, shadows, and motion durations.
   - Serves as the fallback widget renderer (`_buildMaster(...)`) across all catalog components.

2. **Derived Theme Responsibility**:
   - Focuses **only on deltas**: never re-declares identical baseline values.
   - Overrides tokens via `.copyWith(...)` or theme derivation.
   - Overrides component styling only where specialized visual aesthetics (e.g., custom shaders, borders, shapes, or particle effects) are specified.

---

## 2. Token Inheritance & Delta Overrides

### 2.1 Theme Identifiers (`{project}_theme_id.dart`)
All themes must be declared in the central enum:

```dart
enum {Project}ThemeId {
  master,  // The default baseline theme
  theme1,  // e.g., Theme 1 (Visual Identity A)
  theme2,  // e.g., Theme 2 (Visual Identity B)
  theme3,  // e.g., Theme 3 (Visual Identity C)
}
```

### 2.2 Deriving Theme Tokens (`themes/theme_x.dart`)
When creating or modifying an implemented theme, base it on `masterTheme` and only specify the modified tokens:

```dart
import '../{project}_theme.dart';
import 'master_theme.dart';

/// Implemented Theme 1: Overrides only specific palette and surface styles.
final theme1Theme = masterTheme.copyWith(
  id: {Project}ThemeId.theme1,
  name: 'Theme 1',
  primary: const Color(0xFF00FFCC),
  gradPrimary: const LinearGradient(
    colors: [Color(0xFF00FFCC), Color(0xFF0077FF)],
  ),
  radiusButton: 24.0,
  outlineWidth: 1.5,
  glowBlurMax: 12.0,
  // Other tokens inherit seamlessly from masterTheme
);
```

### 2.3 Deriving Motion Tokens
Similarly, motion profiles inherit standard screen and transition speeds from `masterMotion`:

```dart
final theme1Motion = masterMotion.copyWith(
  enterCurve: Curves.easeOutBack,
  ctaPulse: const Duration(milliseconds: 1800),
  stepped: false,
);

final theme2Motion = masterMotion.copyWith(
  press: const Duration(milliseconds: 0),
  release: const Duration(milliseconds: 0),
  stepped: true, // e.g. for stepped retro animations
);
```

---

## 3. Component & Widget Architecture

All UI components are built as catalog widgets (`{Project}*`: `{Project}PrimaryButton`, `{Project}Keypad`, `{Project}Dialog`, `{Project}Card`, etc.).

### 3.1 Fallback to Master Pattern
Widgets must handle theme dispatching gracefully. If a theme does not define a custom layout, it **must fall back to the master implementation**:

```dart
@override
Widget build(BuildContext context) {
  final theme = Theme.of(context).extension<{Project}Theme>()!;
  final motion = Theme.of(context).extension<{Project}Motion>()!;

  switch (theme.id) {
    case {Project}ThemeId.theme1:
      return _buildTheme1(context, theme, motion);
    case {Project}ThemeId.theme2:
      return _buildTheme2(context, theme, motion);
    case {Project}ThemeId.theme3:
      return _buildTheme3(context, theme, motion);
    case {Project}ThemeId.master:
    default:
      // Fallback: renders using the master theme's default style
      return _buildMaster(context, theme, motion);
  }
}
```

### 3.2 Component Specialization Guidelines
- **`_buildMaster(...)`**: Renders standard clean geometry using standard token fields (`theme.primary`, `theme.radiusButton`, etc.).
- **`_buildTheme1(...)`**: Adds theme-specific visual layers (e.g., dual-stop gradient outlines, outer glow shadows, glassmorphism backdrops).
- **`_buildTheme2(...)`**: Adds alternative tactile feedback (e.g., pixel borders, non-eased coordinate translation on tap down, hard drop shadows).
- **`_buildTheme3(...)`**: Adds soft neumorphic double-shadows, pill contours, or bouncy spring curves.

---

## 4. Theme State & Registry Workflow

### 4.1 Registry (`{project}_theme_registry.dart`)
Every theme bundle (theme + motion) is registered in `{Project}ThemeRegistry`:

```dart
class {Project}ThemeRegistry {
  static final Map<{Project}ThemeId, {Project}ThemeBundle> _bundles = {
    {Project}ThemeId.master: {Project}ThemeBundle(masterTheme, masterMotion),
    {Project}ThemeId.theme1: {Project}ThemeBundle(theme1Theme, theme1Motion),
    {Project}ThemeId.theme2: {Project}ThemeBundle(theme2Theme, theme2Motion),
    {Project}ThemeId.theme3: {Project}ThemeBundle(theme3Theme, theme3Motion),
  };

  static {Project}ThemeBundle of({Project}ThemeId id) =>
      _bundles[id] ?? _bundles[{Project}ThemeId.master]!;
}
```

### 4.2 State Management (`{project}_theme_cubit.dart`)
- `{Project}ThemeCubit` holds the active `{Project}ThemeId` and persists it to `SharedPreferences`.
- Zero UI logic, context lookups, or styling code is permitted inside the Cubit.
- When the cubit emits a new `{Project}ThemeId`, the root theme builder rebuilds the `ThemeData`, restyling the entire app instantly.

---

## 5. Golden Rules for Coding Agents (Claude)

1. **Zero Hardcoded Styles**:
   - Never write literal hex colors (`Color(0xFF...)`), font names, radii, or durations in screen files or widgets.
   - Always consume tokens via `Theme.of(context).extension<{Project}Theme>()!` and `extension<{Project}Motion>()!`.

2. **Strict Isolation**:
   - When updating or refining `Theme 1`, **do not touch** `_buildTheme2`, `_buildTheme3`, or `_buildMaster`.
   - Never alter the master baseline unless intentionally updating global defaults across all themes.

3. **Responsive vs. Theme Rules**:
   - Layout variations (e.g., keypad layouts, grid columns, drawer vs. bottom sheet) depend strictly on device breakpoints (`width < 600dp` vs. `width >= 600dp`).
   - Theme styling (radii, colors, gradients, font styles) must remain consistent regardless of device size.

4. **Accessibility & Motion Guards**:
   - Always check `MediaQuery.disableAnimationsOf(context)` or `motion.stepped` before running continuous looping animations or particle emitters.
   - Wrap intensive animated painters in `RepaintBoundary` to prevent unnecessary repainting of ancestor widgets.

5. **Tabular Numerics & Text**:
   - Dynamic numerical counters (scores, timers, countdowns) must include `FontFeature.tabularFigures()` to prevent layout shift.
   - All text styles must render target localization diacritics without clipping.

6. **Verification on Every Change**:
   - Run static analysis: `flutter analyze`.
   - Run widget and golden tests for the modified theme as well as baseline regression tests.
   - Format only touched files: `dart format <touched_files>`.

