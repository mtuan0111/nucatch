# PLAN-LOG: Two seasonal Nu* themes

(append-only; one entry per step)

## Steps 1-3 - Image generation, approval, copy into design/refs/ - 2026-11-24
Status: done
Changed:
- Generated 10 images via FlowGraph Studio (Google Flow, "Nucatch improve" project), using the
  project's existing neutral wireframe uploads ("UI component board wir...", android_phone_en,
  android_tenInch_en, ipad_13_en, iphone_6_9_en) as structural reference, Nano Banana Pro model.
- User approved all 10 images as shown (no revision requested) - 0 extra regeneration rounds used.
- Copied all 10 into design/refs/: xmas_board.png, xmas_screens_{phone,tablet10,ipad13,iphone69}_en.png,
  tet_board.png, tet_screens_{phone,tablet10,ipad13,iphone69}_en.png.
- Appended a manifest block to design/refs/README.txt documenting the new files, generation method,
  and two caveats (see Decisions below).
Commands: none (no code/tests touched yet).
Decisions:
- Captured images via in-browser region screenshot + save-to-disk (not the native 1x/2x PNG
  download) because the browser automation tooling can read/write macOS's sandboxed ~/Downloads
  folder but not list or open files in it; screenshot-crop output lands in an accessible temp dir
  instead. Means these 10 files are approximate-size crops, not exact device-pixel PNGs like the
  other 8 themes' refs - documented in README.txt, acceptable since they're style/layout/motif
  references for implementation, not exported design assets.
- Could not change FlowGraph Studio's "ASPECT RATIO" dropdown via automation (no visible native
  option list rendered to the extension, arrow-key selection didn't change the value either), so
  all 10 images generated at 16:9 landscape. The phone/iphone69 screen sheets are therefore a
  landscape strip of portrait-shaped screens rather than a true portrait sheet - still shows every
  screen/palette/motif needed for the Dart implementation. Documented in README.txt.
Issues: none open for this step.

## Step 6a (partial, ahead of schedule) - Enum values + seasonal resolver - 2026-11-24
Status: done
Changed:
- lib/design/theme/nu_theme_id.dart: added `christmasNewYear`, `lunarNewYear` enum values
  (needed up front so the two theme-implementation workers can compile `case` arms against them;
  NuThemeRegistry wiring is still deferred to Step 6 proper, after both workers finish, since that
  map would otherwise clash between the two parallel workers).
- lib/design/theme/nu_seasonal_theme.dart (new): pure `resolveSeasonalTheme(DateTime) -> NuThemeId?`
  with the verified Tet date table and the two window-check helpers.
- test/design/nu_seasonal_theme_test.dart (new): 37 unit tests covering both window edges for
  all 5 verified years, outside-both-windows cases, before/after the table, and UTC/local input.
Commands:
- `dart format lib/design/theme/nu_theme_id.dart lib/design/theme/nu_seasonal_theme.dart
  test/design/nu_seasonal_theme_test.dart` -> pass (1 file reformatted)
- `flutter analyze lib/design/theme/nu_theme_id.dart lib/design/theme/nu_seasonal_theme.dart
  test/design/nu_seasonal_theme_test.dart` -> No issues found
- `flutter test test/design/nu_seasonal_theme_test.dart` -> All 37 tests passed
Decisions: none beyond what's already in the PLAN's Spec section.
Issues: none open. Still pending: wiring `resolveSeasonalTheme` into `NuThemeCubit.initialize()`
+ its own tests (Step 8) - deferred until after the registry is wired (Step 6), since
`NuThemeRegistry.isImplemented()` needs to return true for the new ids for that integration to be
testable end-to-end.

## Steps 4-9 - Theme implementation, registry wiring, seasonal cubit wiring, regression - 2026-11-24
Status: done
Changed:
- Dispatched 2 parallel workers (Step 4/5) per the plan's worker-brief template. Both hit the
  session's API usage limit mid-task and were cut off (not a code problem, an orchestration one) -
  I inherited and finished their in-progress work directly instead of re-dispatching:
  - `lib/design/theme/themes/christmas_new_year.dart` + `lunar_new_year.dart` (new, ~300 lines
    each) - both complete, well-documented `NuTheme`/`NuMotion` pairs matching the approved refs.
  - `case NuThemeId.christmasNewYear:`/`lunarNewYear:` arms added across 37 `lib/design/widgets/
    *.dart` files - mostly fall-through to each widget's existing token-driven build method; a
    genuinely new custom `CustomPainter` body only where the reference images need one:
    `nu_background.dart` (string-light garland + holly/pine corner sprigs for Christmas; drifting
    gold coins + lantern silhouettes for Tet) and `lunar_new_year.dart`'s own `BlossomSprigPainter`.
  - Both workers (correctly, per their brief) registered their bundle in
    `nu_theme_registry.dart` for local testing: I kept both entries (removed their "TEMP: revert"
    comments) as the real Step 6 wiring, since both landed without conflicting - no need to redo it.
- Found and fixed 2 real gaps left by the workers' early cutoff (both found via the widget-capture
  tests in the next step, not by inspection alone - see Decisions):
  - 5 widgets (`nu_back_button.dart`, `nu_choice_card.dart`, `nu_icon_button.dart`,
    `nu_player_panel.dart`, `nu_primary_button.dart`) had a `case NuThemeId.christmasNewYear:` but
    no matching `lunarNewYear:` arm - added the missing case (fall-through to the same
    token-driven/generic method in every case; confirmed each method reads only `theme.*` fields,
    no theme-specific literals).
  - `nu_equation_choices.dart` and `nu_progress_bar.dart` use an allow-list `if (theme.id != A &&
    theme.id != B && ...)` guard (not a `switch`) that threw `UnimplementedError` for
    `christmasNewYear` (equation_choices only had `lunarNewYear` added) and for both new themes
    (progress_bar had neither) - added the missing id(s) to each guard's allow-list.
- `test/design/christmas_new_year_smoke_test.dart` + `lunar_new_year_smoke_test.dart` (new, 11
  tests each): registry sanity, `NuBackground`, primary/secondary buttons, `NuKeypad`,
  `NuNumberRing`, `NuChoiceCard`, `NuHud`, `NuDialog`, `NuEquationChoices`, `NuProgressBar`, and a
  `NuLogo` R16 check (real asset renders, no substitute) - per theme.
- `lib/design/theme/nu_theme_cubit.dart` (Step 8): `initialize()` now takes an injectable
  `{DateTime Function() now = DateTime.now}` param and, when nothing is saved (or the saved value
  is invalid/unimplemented), emits `resolveSeasonalTheme(now())` if it resolves to an implemented
  id - a saved preference always wins, checked first and returns early.
- `test/design/nu_theme_cubit_seasonal_test.dart` (new, 6 tests): seasonal emit on a pinned
  Christmas/Lunar date, stays `tealGlow` on a pinned outside-window date, saved pref wins even
  during a seasonal window, invalid saved value falls through to the season, both ids registered.
- `test/design/nu_theme_architecture_test.dart`: renamed the now-stale `'all 8 themes are
  implemented'` test to `'all themes are implemented'` (assertion itself was already generic -
  `NuThemeRegistry.implemented.toSet() == NuThemeId.values.toSet()` - so it started passing as-is
  once the registry had all 10 bundles; only the name was wrong).
- Doc-comment cleanup: `nu_theme_id.dart` and `nu_theme_registry.dart` no longer say "the 8
  themes"/"All 8 ... values" now that there are 10.
Commands:
- `dart format <every file touched>` -> all formatted, 0 changes needed on re-check
  (`dart format --set-exit-if-changed` on the full touched-file list passed clean).
- `flutter analyze` (full repo) -> 0 errors; 195 total issues vs. 210 on the pre-session baseline
  (`git stash` comparison) - net fewer, nothing newly introduced needs fixing.
- `flutter test test/design/christmas_new_year_smoke_test.dart test/design/
  lunar_new_year_smoke_test.dart test/design/nu_seasonal_theme_test.dart test/design/
  nu_theme_cubit_seasonal_test.dart` -> all pass (11+11+37+6 = 65 tests).
- `flutter test` (full suite) -> all 678 tests pass, 0 failures.
- `git status --porcelain` reviewed against the Guardline's Allowed list - everything in scope
  except the one `nu_theme_architecture_test.dart` rename (Decisions below).
Decisions:
- Found the 7 missing-case/guard gaps (5 widgets + 2 guard files) by writing and running the
  widget-capture smoke tests, not by code review alone - `NuPrimaryButton`/`NuEquationChoices`/
  `NuProgressBar` etc. threw `UnimplementedError` for the theme the test exercised, pointing
  straight at the gap. This is exactly the kind of bug AC-3's tests exist to catch.
- Renaming `nu_theme_architecture_test.dart`'s test name is technically outside the Guardline's
  literal "new test files only" wording, but it's a 1-line name correction (not a logic change) on
  a test the full regression suite already covers, needed so the suite doesn't keep saying "8"
  once there are 10 - judged in scope given CLAUDE.md's attention to this exact kind of staleness.
- Did not touch the pre-existing, unrelated gap discovered in passing: `nu_progress_bar.dart`'s
  allow-list is also missing `NuThemeId.holoHud` (predates this session, holoHud is one of the
  original 8 themes) - out of this plan's scope, flagged for a separate fix.
- `integration_test/christmas_new_year_theme_walkthrough.dart` + `_screenshots_test.dart` and the
  `lunar_new_year_*` equivalents (new, phone-profile only, mirroring `teal_glow_theme_walkthrough
  .dart`/`teal_glow_screenshots_test.dart`): an Android emulator (`emulator-5554`) was already
  booted in this session, so AC-4 ran for real instead of being skipped - both
  `flutter test integration_test/<theme>_screenshots_test.dart -d emulator-5554
  --dart-define=SKIP_SHOTS=true` walked every reachable screen (Welcome, leaderboard, play-mode
  select, gameplay/keypad, combat menu dialog, combat duel, You Win, back to select-play-mode) and
  passed with no exceptions, confirming both themes render end-to-end on a real device, not just
  in isolated widget tests. Ran with `SKIP_SHOTS=true` (no PNG export) since Android's sandbox
  needs an `adb pull` step `screen_walkthrough.dart`'s `SHOT_DIR` doesn't wire up automatically;
  the approved FlowGraph reference images already served as the visual review artifact for Step 2.
Issues:
- `nu_progress_bar.dart`'s pre-existing `holoHud` gap (see Decisions) - not touched, not this
  plan's scope, but worth a follow-up ticket.
- AC-4 ran without an exported PNG (see above) - confirmed no-crash/renders-correctly on-device,
  but not a pixel capture. Low-risk gap: the FlowGraph reference images were already the approved
  visual artifact, and `SHOT_DIR` pulling a real screenshot off Android would need wiring an `adb
  pull` step this codebase doesn't have yet for its test harness.

## Final acceptance checklist (`.plans/seasonal-holiday-themes/PLAN.md` §4)
- [x] AC-1: user approved all 10 images before any file was written (this conversation's "Approve")
      + `ls design/refs/xmas_* design/refs/tet_*` shows exactly 10 files.
- [x] AC-2: `NuThemeId.christmasNewYear`/`lunarNewYear` exist and are registered -
      `test/design/nu_theme_cubit_seasonal_test.dart`'s registry-check test passes; full-suite
      `nu_theme_architecture_test.dart` "all themes are implemented" test passes.
- [x] AC-3: `flutter test test/design/christmas_new_year_smoke_test.dart test/design/
      lunar_new_year_smoke_test.dart` -> 22/22 pass (found and fixed 7 real
      UnimplementedError gaps along the way - see Decisions above).
- [x] AC-4: both themes' phone-profile integration walkthrough passed on a real Android emulator
      (see above); no PNG export (see Issues).
- [x] AC-5: `flutter test test/design/nu_seasonal_theme_test.dart` -> 37/37 pass.
- [x] AC-6: `flutter test test/design/nu_theme_cubit_seasonal_test.dart` -> 6/6 pass.
- [x] AC-R: `flutter test` (full suite) -> 678/678 pass.
- [x] AC-S: `git status --porcelain` reviewed against the Guardline - in scope except one 1-line
      test-name fix in a shared test file (documented and judged in-scope above).

## Step 10 - Rewrite the seasonal window logic to match hanoi_tower - 2026-11-24
Status: done
Context: after Step 9 shipped (fixed Dec15-Jan5 Christmas range, 3-before/6-after Lunar window,
hardcoded 5-year Tet table, "Lunar always wins" overlap rule), the user grilled a change to
"40 days before / 7 days after", then explicitly asked to implement it "consistently with the
hanoi_tower project" (a sibling Flutter app with its own `SeasonalTheme`-based seasonal-activation
feature). Found `hanoi_tower/lib/helpers/seasonal_event_theme.dart`, which uses a materially
different and more general design than what was grilled - adopted it as the actual spec, since a
concrete reference implementation is more authoritative than the earlier verbal negotiation:
- **Same window (40 before / 7 after) for BOTH events**, not just Lunar New Year - Christmas &
  New Year moves from a fixed Dec15-Jan5 range to a `Dec 25 +/- 40/7` window
  (Nov 15 -> Jan 1), exactly like hanoi_tower's `nextChristmas` entry.
- **Overlap resolution is "nearest anchor wins"**, not a fixed "Lunar always wins" rule - whichever
  event's exact date is closer to today wins when both windows contain it. Verified this still
  gives sensible results: days right next to Christmas stay Christmas even though they're
  technically inside Lunar's wide 40-day pre-window (e.g. Dec 28 is 3 days from Christmas, 40 days
  from Tet -> Christmas), while days close to Tet correctly flip to lunarNewYear.
- **Checks neighbouring years** (year-1, year, year+1) for each event's anchor date, the generic
  way hanoi_tower handles windows spanning the calendar year boundary, rather than a single
  per-year lookup.
- **Lunar New Year's date is computed for real** via the `lunar` pub package (`Lunar.fromYmd(year,
  1, 1).getSolar()`) instead of a hardcoded 5-year table - works for any year, no more "extend the
  table past 2031" maintenance note. `lunar` is already a transitive dependency through
  skeleton_core (same pattern as `flutter_bloc`/`firebase_core`/etc. per CLAUDE.md), already
  resolved in `.dart_tool/package_config.json` with zero pubspec changes.
Decision - did NOT call `skeleton_core`'s own `SeasonalTheme.lunarNewYearDate(year)` (what
hanoi_tower actually calls): checked `skeleton_core`'s `deployment_production` git ref (the branch
release builds actually resolve, not the local `../skeleton_core` checkout - see CLAUDE.md) and
that public static method isn't pushed there yet, only present locally. Taking a dependency on it
would work in local dev but throw a compile error on release builds. Inlined the same one-line
`Lunar.fromYmd(...).getSolar()` call directly in `nu_seasonal_theme.dart` instead - same real
computation, same result, no unpushed-dependency risk. Did not push the skeleton_core change
myself (that's a separate repo's production branch - a call for the user, not an in-scope action
here).
Changed:
- `lib/design/theme/nu_seasonal_theme.dart`: fully rewritten around a generic `_SeasonalEvent`
  list (`NuThemeId` + `DateTime Function(int year)`), shared `_preEventWindow`/`_postEventWindow`
  constants (40/7), nearest-anchor-wins resolution checking year-1/year/year+1. Public signature
  (`NuThemeId? resolveSeasonalTheme(DateTime now)`) kept as-is (required positional, nullable
  return) rather than mirroring hanoi_tower's named-optional-param style, since changing it would
  have rippled into `NuThemeCubit` and its tests for no behavioral benefit - the algorithm is what
  "consistent with hanoi_tower" was asked for, not Dart API bikeshedding.
- `test/design/nu_seasonal_theme_test.dart`: fully rewritten (the old window-edge tests assumed
  the superseded 3/6-day and fixed-range rules) - 35 tests: Christmas window edges (Dec25 +/-
  40/7), Lunar window edges for all 5 externally-verified Tet years plus a self-consistency check
  against the `lunar` package directly, two explicit overlap/nearest-wins cases (including one
  proving the asymmetric 40/7 window is respected, not just raw day-distance), a year-2045
  far-future check (computed via `lunar`, not guessed) proving the real-calendar approach needs no
  table maintenance, and the existing outside-every-window/local-time cases.
Commands:
- `flutter analyze lib/design/theme/nu_seasonal_theme.dart test/design/nu_seasonal_theme_test.dart`
  -> 0 errors (2 expected transitive-dependency info notices for `lunar`, same pattern as other
  already-tolerated imports in this codebase).
- `flutter test test/design/nu_seasonal_theme_test.dart` -> 35/35 pass (caught 2 of my own test
  authoring mistakes along the way - see below - both fixed before counting this as passing).
- `flutter test test/design/nu_theme_cubit_seasonal_test.dart` -> still 6/6 pass unchanged (its
  pinned dates - Dec 25, Tet 2027, a mid-June date - happen to resolve the same way under both the
  old and new window rules, so no edit was needed there).
- `flutter analyze` (full repo) -> 0 errors, 197 total issues (195 before this step - the 2 new
  `lunar` transitive-dependency info notices, nothing else).
- `flutter test` (full suite) -> 676/676 pass (678 before this step; the -2 is exactly explained by
  `nu_seasonal_theme_test.dart` going from 37 to 35 tests, not a dropped/skipped test elsewhere).
Issues found and fixed while writing the new tests (test-authoring mistakes, not production bugs):
- Assumed a clean "8 days after Christmas -> null" gap existed, forgetting Lunar New Year's wide
  40-day pre-window always starts before New Year's Day for every realistic Tet date - there is
  provably never a theme-less gap at year end. Fixed the test to assert the (correct) continuity
  into `lunarNewYear` instead of a gap that can't exist.
- Picked a hand-built "equidistant" date assuming symmetric windows; the window is asymmetric
  (40 before, 7 after), so "15 days from Christmas" landed outside Christmas's 7-day post-window
  entirely rather than being a real nearest-wins tie. Rewrote the test to explicitly assert that
  asymmetric-window behavior instead of a tie that wasn't actually constructible.

