---
name: new-nu-theme
description: End-to-end workflow for adding a new Nu* design-system theme to NuCatch — evergreen (debug-preview only, like the original 8) or seasonal (auto-activates on a date window, like Christmas & New Year / Lunar New Year). Grills the theme's details via /grill-me, generates reference images with /flowgraph-studio, gets explicit approval before writing anything, then implements the NuTheme/NuMotion pair, widget case-arms, registry wiring, and tests. Use when the user asks to add/create a new theme, a new seasonal skin, or a new holiday theme for NuCatch.
---

# New Nu* theme workflow

Distilled from building Christmas & New Year + Lunar New Year
(`.plans/seasonal-holiday-themes/PLAN.md` + `PLAN-LOG.md` — read that log for
the full blow-by-blow, including two sub-agents dying mid-task and the real
bugs their early cutoff left behind). Each stage builds on the last. **Stop
at Stage 3's review gate** — nothing gets written to `design/refs/` or any
`lib/` file before the user has seen and approved the generated images.

## Stage 0 — know the moving parts

- `CLAUDE.md` "Design system" + "Theme consistency conventions" (R13: every
  value comes from `NuTheme`/`NuMotion`, never hardcoded; R16: never replace
  the `NuLogo` asset, only layer effects on top of it).
- `lib/design/theme/nu_theme.dart` + `nu_motion.dart` — the field shapes
  every theme supplies.
- `lib/design/theme/themes/teal_glow.dart` — token-only baseline pattern,
  the structural base nearly every new theme (seasonal ones especially)
  should copy and recolor.
- `lib/design/theme/themes/cosmic.dart` and `nu_background.dart`'s
  `_ChristmasBackgroundPainter`/`_LunarNewYearBackgroundPainter` — examples
  of a theme needing a genuinely new `CustomPainter`, for when tokens alone
  can't express a reference image's motif (string lights, coins, etc.).
- `lib/design/theme/nu_theme_registry.dart`, `nu_theme_id.dart` — where a
  theme gets registered and its enum value lives.
- `lib/design/theme/nu_seasonal_theme.dart` — the seasonal auto-activation
  engine (only relevant if the new theme is seasonal — see Stage 1).
- `design/refs/README.txt` — the reference-image manifest and naming
  convention (`<slug>_board.png`, `<slug>_screens_{phone,tablet10,ipad13,
  iphone69}_en.png`).
- `.plans/nu-theme-8way-parity/PLAN.md` — the original 8-theme precedent
  (token-first, custom case-arms only where needed, one worker per theme).

## Stage 1 — grill the theme's details

Invoke `/grill-me` to interview the user rather than guessing any of this.
Settle, at minimum:

- **Identity**: display name, camelCase `NuThemeId` enum value, snake_case
  file name (`lib/design/theme/themes/<slug>.dart`), and a short image-slug
  for `design/refs/<slug>_*` (parallel to the existing `teal/neon/clay/
  cosmic/pixel/swiss/doodle/holo/xmas/tet`).
- **Evergreen vs. seasonal**:
  - *Evergreen* — reachable only via the debug-only `NuPreviewMenuScreen`
    catalog, like the original 8. No `nu_seasonal_theme.dart` change.
  - *Seasonal* — auto-activates for real users via `NuThemeCubit`. Needs an
    entry in `nu_seasonal_theme.dart`'s `_seasonalEvents` list: the
    `NuThemeId` plus a `DateTime Function(int year) dateForYear`. The
    activation **window length is shared/global** (currently 40 days before
    / 7 days after every event's anchor date, nearest-anchor-wins on
    overlap) — don't grill a per-theme window, that's not how the system
    works; only grill the **anchor date** itself (a fixed calendar day like
    Dec 25, or a moving one computed from a real calendar library like
    `Lunar.fromYmd(year, 1, 1).getSolar()` for lunar holidays). If the user
    wants the shared window length itself changed, flag that explicitly as
    a bigger change affecting every seasonal theme, not just the new one.
- **Style direction**: palette, decorative motifs, and — just as
  important — what should visually stay the same (component shapes, type
  scale, layout) vs. what should change (colors, background motif).
- **Structural base theme** for image generation — default Teal Glow,
  confirm if something else fits better.
- **Image scope** — default: full set (board + 4 device screens). Offer a
  board-only first pass if the user wants to nail the palette before
  spending on the full set.

## Stage 2 — generate reference images (`/flowgraph-studio`)

Open the "Nucatch improve" Google Flow project's FlowGraph Studio tool (the
same project every existing theme's refs came from).

- **Reuse the project's existing neutral wireframes** — search the asset
  picker's Uploads tab for `UI component board wir...`, `android_phone_en`,
  `android_tenInch_en`, `ipad_13_en`, `iphone_6_9_en`. These are the
  structural references every theme (including the two seasonal ones) was
  generated against; don't re-upload anything from this repo.
- Build a minimal graph: **Prompt Seed → Banana Pro Image Lab** only — delete
  Reference Parameter / Prompt Director AI / Motion Synthesizer / Storyboard
  Composite, they're not needed. Wire Prompt Seed's output into Banana Pro
  Lab's **"Prompt Input"** port specifically (hover to confirm the tooltip
  says that, not "Ref Sources" — the two input ports sit close together).
- One generation per target image (board, then each device screen set),
  with a precise prompt describing exact screen content (Welcome/Home, Top
  Score, Select Play Mode, Gameplay/keypad with countdown ring, Game Over,
  Combat lobby, VS battle, You Win) plus the theme's palette/motif from
  Stage 1, keeping the component **layout identical** to the reference
  wireframe/base theme — only color and decoration should change.

**Known UI automation gotchas — budget time for these, they are not
optional reading:**

1. Clicking a thumbnail in the asset picker's search results sometimes adds
   it to Ref Sources immediately, *and* the follow-up "Confirm" click adds
   it a second time → a duplicate ref. Screenshot after every add and
   remove the extra entry before generating.
2. The aspect-ratio dropdown does not respond to click or arrow-key
   automation in this environment — every image ends up 16:9 landscape
   regardless of the target device. Accept this (it's still a valid
   style/layout/motif reference), note it in `design/refs/README.txt`, and
   don't burn time retrying it.
3. **Never click or drag near the three suggestion chips** below the Prompt
   Seed textarea (`+A cinematic shot of {subject}...` etc.) — clicking one
   silently replaces the entire textarea with that canned snippet. Always
   re-check the "Prompt sau khi gộp" (merged-prompt) preview shows your
   actual text immediately before clicking generate.
4. If focus has drifted off the textarea, `cmd+a` selects **every node on
   the canvas**, and a `Delete` right after wipes the whole graph. Always
   click directly into the textarea first and confirm a cursor/selection
   is visible there before select-all.
5. The native "Tải 1x" PNG download lands in macOS's sandboxed
   `~/Downloads`, which the Bash tool cannot list or read (`ls` fails with
   "Operation not permitted" even with `dangerouslyDisableSandbox`). Instead
   use the `computer` tool's `zoom` action with `save_to_disk: true` over
   the image's on-screen bounding box in the lightbox — it writes to an
   accessible temp path; copy it into the scratchpad from there, then into
   `design/refs/` once approved.

## Stage 3 — review gate (STOP)

Send every generated image to the user (`SendUserFile`) before writing
anything to disk under `design/refs/` or `lib/`. Wait for explicit approval.
If changes are requested, iterate — but cap it around 2 extra regeneration
rounds before pausing to ask for fresh direction rather than guessing again.

## Stage 4 — land the approved images

- Copy into `design/refs/<slug>_board.png` and
  `design/refs/<slug>_screens_{phone,tablet10,ipad13,iphone69}_en.png`.
- Append a manifest entry to `design/refs/README.txt`, including the
  screenshot-crop/16:9-only caveat from Stage 2's gotcha #2 if it applies.

## Stage 5 — implement the theme

1. Add the enum value to `lib/design/theme/nu_theme_id.dart` (and fix its
   doc comment's theme count if it names a specific number).
2. Create `lib/design/theme/themes/<slug>.dart`: a `<Name>Theme extends
   NuTheme` + `<Name>Motion extends NuMotion` pair. Copy `teal_glow.dart`'s
   field list as the template and recolor to match the approved images —
   don't invent new fields.
3. Register the bundle in `nu_theme_registry.dart`'s `_bundles` map (import
   + map entry).
4. Inventory every `lib/design/widgets/*.dart` component against the
   approved images. Most should fall through to an existing generic build
   method via a new `case NuThemeId.<new>:` label stacked above it (e.g.
   `case NuThemeId.tealGlow: case NuThemeId.<new>: return
   _buildTealGlow(...)`) — only write a genuinely new `_build<Name>` method
   (with its own `CustomPainter` if needed) where the images show a motif
   tokens alone can't express. Use `nu_background.dart`'s seasonal painters
   as the template for that case.
5. **Known trap**: some widgets guard with an if/else allow-list
   (`theme.id != A && theme.id != B && ...`) instead of a `switch` —
   confirmed in `nu_equation_choices.dart` and `nu_progress_bar.dart`. Grep
   for `theme.id !=\|theme.id ==` across `lib/design/widgets/` and
   `lib/design/screens/` in addition to `case NuThemeId.` when inventorying,
   or the new theme will throw `UnimplementedError` the first time one of
   these widgets actually renders. This has happened on both themes built
   so far — assume it will happen again and plan to search for it, not just
   hope the switch-based widgets are the only ones that branch by theme.
6. If seasonal (Stage 1): add the `_SeasonalEvent` entry to
   `nu_seasonal_theme.dart`'s `_seasonalEvents` list. Do not add a
   per-theme window — the shared `_preEventWindow`/`_postEventWindow`
   constants apply to every entry.

## Stage 6 — tests + regression

1. Write `test/design/<slug>_smoke_test.dart`, modeled on
   `christmas_new_year_smoke_test.dart` / `lunar_new_year_smoke_test.dart`:
   registry sanity, `NuBackground`, primary/secondary buttons, `NuKeypad`,
   `NuNumberRing`, `NuChoiceCard`, `NuHud`, `NuDialog`, `NuEquationChoices`,
   `NuProgressBar`, and a `NuLogo` check (R16 — the real asset renders, not
   a substitute). **Running this is what actually surfaces the allow-list
   trap from Stage 5** — expect to find and fix at least one real
   `UnimplementedError` gap this way.
2. If seasonal, extend `test/design/nu_seasonal_theme_test.dart` (window
   edges for the new event, an overlap/nearest-wins case against each
   existing event) and `test/design/nu_theme_cubit_seasonal_test.dart` (one
   pinned-date case emitting the new theme).
3. `dart format` + `flutter analyze` on every touched file individually —
   never whole folders (CLAUDE.md: several pre-existing files aren't
   formatted, a folder-wide run buries the real diff).
4. `flutter test` (full suite) for regression. If a simulator/emulator is
   already available, also add a phone-profile integration walkthrough
   (`integration_test/<slug>_theme_walkthrough.dart` +
   `<slug>_screenshots_test.dart`, modeled on
   `teal_glow_theme_walkthrough.dart`) and run it — don't boot a new
   device just for this, but use one that's already up.

## Stage 7 — report

State plainly, as a checklist: images approved (yes/no, how many rounds),
enum + registry wired, smoke-test pass count and any gaps they caught
(name them — this is usually where the real bugs are), seasonal wiring +
its tests if applicable, full-suite regression result (pass count, delta
from before), and confirmation the diff is scoped to this theme only
(`git status --porcelain` reviewed, nothing in another theme's file
touched). Nothing committed without being asked.
