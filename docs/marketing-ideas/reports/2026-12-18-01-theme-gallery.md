# Theme Gallery — see every look before you pick it

**Date:** 2026-12-18
**Idea ID:** 2026-12-18-01
**Category:** Improvement to an existing feature (Settings > Theme: replace the text-only
dropdown with a visual, live-preview theme gallery)
**Figma draft:** https://www.figma.com/design/KMVGpKuwsFnkq4VRZoDgsE?node-id=497-2029
(section "2026-12-18 — Theme Gallery" on the Drafts page. Frame A `497:2030`: Settings with the
upgraded Theme row, cloned from Settings `8:234`. Frame B `498:1263`: gallery grid with the
seasonal banner and "Seasonal" group. Frame C `498:1350`: large Neon Arcade preview with Apply.
Theme colours are approximated from `lib/design/theme/themes/*.dart`, and the Lunar New Year
palette is a guess. The cards are hand-built frames, not Nu* instances. Doodle Notebook and
Holo HUD aren't drawn, landscape isn't drawn, and the two seasonal chips slightly overlap their
rings in B. Pitch aid only, not a spec.)

## The problem / opportunity

NuCatch ships **ten fully built visual themes**. `NuThemeRegistry` registers a complete
`NuTheme` + `NuMotion` bundle for every `NuThemeId`: Teal Glow, Neon Arcade, Clay Toy, Cosmic,
Retro Pixel, Bold Swiss, Doodle Notebook, Holo HUD, plus the seasonal Christmas & New Year and
Lunar New Year themes. Every one restyles the whole app, including per-theme button presses,
rewards, equation cards and backgrounds. That is a large, finished asset.

Players can barely tell it exists:

- **It's a text dropdown.** Settings (`nu_settings_screen.dart`, wired in
  `nu_settings_screen_wired.dart`) shows Theme as a `NuDropdown` of names. "Bold Swiss", "Holo HUD"
  and "Clay Toy" mean nothing until you apply them, so the only way to browse is to apply each one
  and look around the app. Most players will never try.
- **Two labels aren't localized.** `"Christmas & New year"` and `"Lunar new year"` are hardcoded
  English strings in the wired adapter. Every other theme label comes from `AppLocalizations`.
- **The seasonal override is invisible.** `NuThemeCubit.initialize` force-applies the active
  seasonal theme at every cold start, from Nov 15 to Jan 1 for Christmas & New Year and around Tết
  for Lunar New Year. A player who picks something else during that window gets the seasonal theme
  back next launch, with no explanation. Today is inside the Christmas window, so this is
  happening to every player right now.

## Why it's valuable

- **Makes the app feel bigger and more polished at near-zero content cost.** Ten looks is a
  selling point most casual math games don't have, but only if players can see them. A grid of
  live mini-previews turns a hidden setting into a "wow, look at all these" moment. That is enough
  justification for a polish pitch on its own.
- **Personalisation drives attachment.** Players who pick their own look feel ownership of the
  app, and some will try a new theme on a day they'd otherwise skip playing.
- **Turns existing work into visible value.** The 8-way theme parity and seasonal themes took real
  effort. A gallery is the smallest change that lets that effort reach players.
- **Fixes two real issues on the way.** It localizes the two hardcoded seasonal labels, and it
  explains the seasonal override instead of silently reverting the player's choice.
- **Low risk.** It's presentational plus one small cubit tweak. There's no change to gameplay,
  scoring, BLoC game logic, backend or dependencies, and `NuThemeCubit.setTheme` and
  SharedPreferences persistence already exist.

## Implementation sketch (screens/modes touched)

1. **Settings Theme row** (`nu_settings_screen.dart`). Replace the theme `NuDropdown` with a
   tappable row showing the current theme name, a 3-4 dot swatch strip from that theme's tokens,
   and a chevron. Tapping opens the gallery. The language dropdown is unchanged.
2. **New `NuThemeGalleryScreen`** in `lib/design/screens/`. It's purely presentational, with a
   `nu_theme_gallery_screen_wired.dart` adapter under `lib/screens/menu_screens/` per the
   wired-adapter pattern. It uses the standard Nu screen header with a back button and the title
   "Themes", then a 2-column grid of preview cards (3 columns in landscape and on tablets via
   `NuSizes` / `resolveNuLayout`). Seasonal themes sit in their own "Seasonal" group with a status
   chip ("Now on" / "Until Jan 1").
3. **Preview card = real widgets, real tokens.** Each card wraps a tiny subtree in
   `Theme(data: NuThemeRegistry.of(id).toThemeData())`, holding a `NuBackground`, a small
   `NuNumberRing` sample and a mini `NuPrimaryButton`. It's the real per-theme rendering, not
   screenshots, so it stays correct when any theme changes and needs no new image assets. Cards are
   non-interactive inside (`IgnorePointer`). The whole card is the tap target. If a theme's
   animated background is too heavy across 10 tiles, the card uses a static or reduced-motion
   variant.
4. **Large preview + Apply.** Tapping a card opens a larger preview of that theme with a sample
   ring, HUD chips and keypad strip, plus "Apply" (`NuPrimaryButton`) and "Back" (`NuLinkButton`).
   Apply calls `NuThemeCubit.setTheme(id)`, and the whole app restyles instantly (`NuThemeScope`
   already handles this). The current theme's card shows a selected outline and check chip.
5. **Seasonal behaviour (one small cubit change).** If the player applies a non-seasonal theme
   while a seasonal window is active, persist a per-season opt-out (e.g. `nu_theme_seasonal_optout
   = christmasNewYear-2026`) so `initialize` respects their choice until the next season starts.
   Show a one-line banner in the gallery while a season is active: "Christmas & New Year is on
   until Jan 1. Pick another look any time." This is a behaviour change (see Open questions).
6. **Localization.** Add ARB keys for the two seasonal theme names, the gallery title, the
   "Seasonal" group label, the status chips, the banner and "Apply" if no existing key fits. All
   10 locales, then `flutter gen-l10n`.
7. **Design rules.** All colours, fonts and durations come from `NuTheme`/`NuMotion` (R13).
   Stacked buttons on the preview share one width (R15). The logo, if shown in a preview, is the
   real `NuLogo` asset (R16). The gallery itself renders in the *current* theme, and only the cards
   and preview render in their own.
8. **Accessibility.** Each card has a semantic label ("Neon Arcade theme, not selected"). Reduced
   motion uses static previews.
9. **Tests.** Widget tests: the gallery lists every `NuThemeRegistry.implemented` id; the current
   theme is marked selected; Apply calls `setTheme`; the seasonal banner shows only inside a
   window (inject `now`). Cubit tests: the seasonal opt-out is respected within the same season
   and cleared for the next one. Update any Settings goldens that change.
10. **Spec.** If approved, `ui-ux-agent` writes `.agents/specs/theme-gallery-ui-spec.md`; the
    Figma draft is a pitch aid, not the contract.

No Combat, gameplay, scoring, backend or tour change. The onboarding tour doesn't spotlight the
Settings theme row (verify `TourKeys` before release).

## Expected impact

- **Discovery:** most players will see the other nine looks for the first time, and some will
  switch. It's the cheapest "the app got bigger" update possible.
- **Feel:** the gallery itself is an impressive screen (ten living mini-apps side by side), well
  suited to store screenshots.
- **Trust:** the seasonal theme stops silently overriding the player's choice and says what it's
  doing.
- **Quality:** it removes the two hardcoded user-facing theme labels in Settings.

## Open questions for review

- **Seasonal opt-out:** should a manual pick during a season stick until the next season (proposed),
  or keep today's "seasonal always wins at launch" behaviour and just explain it in the banner?
- **Full screen or sheet?** The draft shows a full screen. A tall bottom sheet is an alternative.
- **Live animated previews or static ones?** Live is more impressive. Static is cheaper on
  low-end devices. The proposal is live with a static fallback under reduced motion.

## Also considered

- **Theme unlocks as progression** (earn themes via levels or medals). It's a natural follow-up
  to the gallery, but every theme is freely selectable today, so locking them would take something
  away from existing players. It's also a bigger product call, and it needs the gallery first.
- **Typed-answer digit polish in Regular** (each typed digit pops into its slot). It touches the
  most-repeated action, but it overlaps the still-pending Keypad Press Feedback Polish
  (2026-12-09-03) on the same "typing feel" surface. Better decided together with that one.
- **Mental-math technique tips** (e.g. "to add 9, add 10 and take 1", shown contextually). It's
  on purpose for training, but it overlaps Miss Replay's (2026-12-13-01) rule-based hint line. It
  would also need authored content in 10 locales.
- **60-second Sprint mode.** Fourth time as runner-up. Still a whole new mode with its own
  leaderboard semantics and Game Over variant, which is far bigger than today's pick.
- **New Year 2027 event.** The `christmasNewYear` theme already covers the season, and a release
  plus App Review inside two weeks is risky for a seasonal payoff. The gallery's seasonal group
  gives the existing seasonal work more visibility instead.
