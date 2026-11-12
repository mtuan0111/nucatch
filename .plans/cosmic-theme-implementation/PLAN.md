# Cosmic Theme Implementation Plan

**Status:** Planning (awaiting approval)

---

## Factor 1: Plan Act

### Reason & Context

**Purpose:** Update the Cosmic theme colors to match the visual reference images exactly (`cosmic_board_v2.jpg`, `cosmic_screens_*.jpg`), delivering a space-themed aesthetic with vibrant cyan, pink, and gold accents.

**Current state:** 
- Cosmic theme exists in `lib/design/theme/themes/cosmic.dart` with placeholder colors
- Theme is already registered in `NuThemeRegistry` and theme picker (Settings screen)
- Reference images show saturated, neon-like colors (bright cyan turquoise, hot pink/magenta, golden yellow) on dark nebula backgrounds
- Current implementation uses more muted/pastel palette that doesn't match the references
- **⚠️ Font dependency issue:** Cosmic spec requires `Lexend` font, but only `Baloo 2` & `Nunito` are available in pubspec.yaml (will use fallback for now; may need to add Lexend later)

**Inputs:**
- 5 reference images: cosmic_board_v2.jpg (component board), cosmic_screens_*.jpg (device-specific screens)
- Existing cosmic.dart with incomplete color definitions
- Teal Glow theme as reference implementation pattern
- Existing design canvas files for other themes

**Outputs:**
- Updated `cosmic.dart` with colors extracted from references
- Design canvas files documenting Cosmic theme (component board + device-specific screens)
- Integration test(s) that verify Cosmic theme renders correctly across key screens
- Heatmap visual comparison (≥90% match) on all screens except keypad

**Constraints:**
- Sequential execution: design canvas → code implementation → testing
- Skip heatmap checks for keyboard/keypad layout (already layout-adjusted)
- Must not break Teal Glow or Neon Arcade themes
- Cosmic must be selectable in Settings (already wired)
- Follow existing naming conventions for design canvas files

**Out of scope:**
- Particle effects or custom background textures
- Creating new design canvas tools or automation
- Modifying theme infrastructure (NuThemeRegistry, NuThemeCubit)
- Changes to non-Cosmic themes
- Adding Lexend font to pubspec.yaml (will use current Baloo 2/Nunito as fallback)

**Known risks & notes:**
- ⚠️ **Font:** Cosmic spec calls for `Lexend`, but not in pubspec.yaml; will use Baloo 2/Nunito fallback (acceptable for color/style verification)
- ⚠️ **Test expectations:** `nu_theme_architecture_test.dart` may expect Cosmic as unimplemented—may need test update (out of scope for this plan, can be fixed separately)
- Design canvas files don't exist yet; will be created in Step 2
- Existing Cosmic code is registered and working; we're updating colors/styling only

---

### Plan & Execution Model

#### Step 1: Extract Cosmic Colors from Reference Images (Orchestrator)
**Goal:** Map visual reference images to RGB hex values for all colors (primary, secondary, accents, etc.)

**Owner:** Orchestrator (reads images directly)

**Inputs:** 
- cosmic_board_v2.jpg (component reference with labeled colors + palettes)
- cosmic_screens_*.jpg (device-specific screens showing color in context)

**Process:**
- Read cosmic_board_v2.jpg to identify all theme colors (background, primary accent, secondary, difficulty levels, etc.)
- Cross-reference with device screens to validate color consistency
- Extract exact RGB hex values from labels/palette shown in board image
- Document mapping: role → hex value

**Outputs:** Color palette CSV/list (internal working doc)

**Acceptance checks:** 1a, 2a

---

#### Step 2: Update Design Canvas Files (Worker Agent)
**Goal:** Create/update Cosmic design canvas files documenting the theme as visual design source

**Owner:** Worker agent (cosmic-design-canvas)

**Files it will create/touch:**
- `design/canvas/cosmic_board_v2.dc.html` — component board (copy reference image structure)
- `design/canvas/CosmicHome.dc.html` — home screen
- `design/canvas/CosmicGameplay.dc.html` — gameplay screen
- `design/canvas/CosmicCombat.dc.html` — combat screen (if separate from gameplay in reference)
- Any device-specific variants (Phone, iPad, landscape variants) matching reference images

**Guardline:**
- May create new .dc.html files in `design/canvas/`
- Must match reference image layouts exactly
- Should reference the new color palette from Step 1

**Acceptance checks:** 1b, 2b

---

#### Step 3: Update cosmic.dart Colors (Worker Agent)
**Goal:** Replace all color constants in cosmic.dart to match extracted values

**Owner:** Worker agent (cosmic-code)

**Files it will touch:**
- `lib/design/theme/themes/cosmic.dart` — update all `const _*` color definitions

**Inputs:** Color palette from Step 1

**Changes:**
- Update `_auroraTealth`, `_violet`, `_softGold`, `_textPrimary`, `_textMuted`
- Update all `_grad*` gradients (primary, secondary, key, success, combat, difficulty, etc.)
- Update edge colors, radar colors, and all other color roles
- Keep motion timings and radius/border values (those are design-correct already)
- Verify `background` gradient matches reference nebula effect

**Acceptance checks:** 2c, 3a

---

#### Step 4: Create/Update Integration Tests (Worker Agent)
**Goal:** Add integration tests that verify Cosmic theme renders correctly

**Owner:** Worker agent (cosmic-testing)

**Files it will create/touch:**
- Create new `integration_test/cosmic_theme_test.dart` that:
  - Runs a subset of key screens (home, difficulty, gameplay, game over, etc.) with Cosmic theme selected
  - Follows the pattern of existing `screen_walkthrough.dart` tests
  - Captures screenshots for heatmap comparison
  - Optionally: creates a new `cosmic_walkthrough.dart` shared function (similar to `screen_walkthrough.dart`) if needed for reuse

**Pattern to follow:** 
- Use `runScreenWalkthrough()` or similar shared logic
- Add theme selection before screen navigation: `context.read<NuThemeCubit>().setTheme(NuThemeId.cosmic)`
- Verify each screen mounts and renders

**Acceptance checks:** 3b, 3c

---

#### Step 5: Verify 90% Heatmap Match (Orchestrator)
**Goal:** Compare captured screenshots with reference images to confirm visual match

**Owner:** Orchestrator (manual visual comparison)

**Process:**
- Run integration tests and capture screenshots in Cosmic theme
- Open reference images and captured screenshots side-by-side
- Use heatmap/diff tool (e.g., ImageMagick, visual comparison tool) to verify ≥90% color/pixel match
- Document any discrepancies for color refinement

**Acceptance checks:** 3d

---

### Execution Order & Dependencies

**Sequential:**
1. Step 1 (extract colors) → feeds Step 2 & 3
2. Steps 2 & 3 can run in parallel (design canvas vs code)
3. Step 4 (tests) depends on Step 3 (code colors)
4. Step 5 (verify) depends on Step 4 (screenshots)

**Parallel opportunities:**
- Step 2 (design canvas) & Step 3 (cosmic.dart code) are independent

---

## Factor 2: Guardline (Permissions & Constraints)

**Testing device:** MM's iPhone 15 Plus (iOS)  
**Device ID:** `00008120-001245282131A01E`

**Full autonomy granted:**
- ✅ May edit all files in `lib/design/theme/themes/cosmic.dart`
- ✅ May create/edit files in `design/canvas/` (component boards, screen references)
- ✅ May create new integration test files in `integration_test/`
- ✅ May run `flutter test`, `flutter pub get`, `dart format`
- ✅ May run integration tests on iPhone 15 Plus (device ID: `00008120-001245282131A01E`)
- ✅ May commit changes with sensible granularity (design → code → tests, or one bundle if preferred)
- ✅ May push to current branch (`upgrade_layout`)

**Must NOT:**
- ❌ Modify theme infrastructure (`nu_theme_registry.dart`, `nu_theme_id.dart`, `nu_theme_cubit.dart`)
- ❌ Break Teal Glow or Neon Arcade themes
- ❌ Change Settings screen wiring or other non-theme code

---

## Factor 3: When to Stop (Acceptance Checklist)

- ☐ **1a:** Color palette extracted from reference images (all roles mapped to RGB hex)
- ☐ **1b:** Design canvas files created/updated with Cosmic colors (component board + device screens)
- ☐ **2a:** Reference images successfully read and color values documented
- ☐ **2b:** Design canvas files exist and match reference image layouts
- ☐ **2c:** cosmic.dart updated with new color constants; code compiles without errors
- ☐ **3a:** All gradient definitions (`_grad*`) updated to match reference visual appearance
- ☐ **3b:** Integration test(s) created and pass; Cosmic theme selectable in Settings during test
- ☐ **3c:** At least 3 key screens tested (home, difficulty/gameplay, game over)
- ☐ **3d:** **Heatmap comparison: ≥90% visual match on all tested screens (except keypad)**
- ☐ **3e:** No regressions: Teal Glow and Neon Arcade themes still render correctly
- ☐ **3f:** All existing integration tests still pass (`flutter test`)

**Definition of done:** All 11 items above marked complete with evidence.

---

## Next Steps

1. **User approval:** Confirm the plan above is acceptable
2. **Execute Steps 1–5** in order, with workers reporting progress
3. **Orchestrator evaluates** each acceptance check
4. **Report final results** with heatmap evidence

