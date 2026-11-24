# nuCatch — Design Consistency Rules (project rule)

Status: ACTIVE RULE for every nuCatch redesign in this project. Every generation, review and Flutter implementation must follow it.

Goal: each theme looks like ONE product on every device (Android phone, Android 10" tablet, iPad 13", iPhone 6.9") and in both languages (EN, VI), so screens can be implemented 1:1 from a single set of tokens and components.

---

## 1. Global rules (all themes)

**R1 — One master per theme.** The *Android phone EN* sheet is the theme's master. It is generated first and approved before any other device is made. Its approved image is the style source of truth.

**R2 — Two references, always.** Every non-master sheet is generated with exactly two references:
1. the device's original screenshot sheet → controls layout and content
2. the theme master image → controls style

The prompt must say: "Use image 1 for layout and content, image 2 for style only."

**R3 — Theme Lock block is pasted verbatim.** Each theme has a Theme Lock block (section 3). Paste it word-for-word into every prompt of that theme. Never paraphrase, shorten or add style adjectives outside it.

**R4 — Signature motifs are mandatory and fixed per screen.** Each theme defines 8 signature motifs (logo, background, primary button, key, number display, ranking, combat accent, win reward). Each motif must appear on the same screen, with the same shape, color and decoration, on every device.

**R5 — What may change between devices:**
- ALLOWED: layout reflow (e.g. keypad split left/right on landscape tablet), number of visible rows, element scale, spacing.
- NOT ALLOWED: colors, fonts, corner radius, button shape, icon style, background motif, decoration elements, glow or shadow style.

**R15 — Stacked buttons/chips must have consistent width.** When two or more buttons/chips (`NuPrimaryButton`, `NuSecondaryButton`, `NuLinkButton`, `NuChoiceCard`, `NuChip`) are stacked directly in the same `Column` (one above another, not side-by-side in a `Row`/`Wrap`):
- ALLOWED: let them self-stretch with no width wrapper at all (default, and already-correct for most stacks because these widgets internally self-expand); or apply one shared width constraint to the *whole* group (e.g. one outer `SizedBox`/`ConstrainedBox` wrapping all stacked items, or the same design-token width applied to each).
- NOT ALLOWED: apply a width cap to only one sibling (e.g. pin it to a design token or a card width) while leaving the next sibling unconstrained, causing them to render at different widths.
- EXEMPT: `NuIconButton`/`NuBackButton` (fixed-size circular icon controls with no width expressiveness).

**R16 — Never replace the logo artwork.** The app logo (`assets/images/nucatch-logo.png` full lockup, `nucatch-mark.png` emblem) is the one piece of artwork every theme shares — it is never swapped for a different icon, procedurally-drawn wordmark, or new artwork, even when a theme's signature motif describes a different *look* for the logo (e.g. Theme E "blocky pixel nuCatch", Theme G "nuCatch hand-lettered in blue ink"). That described look must be achieved as a visual effect applied on top of the same original asset — color filter/tint, glow halo, outline overlay, orbiting ring, reticle, masking, etc. — never as a replacement graphic. Adding a *new* asset file for a theme-specific lockup is also not the fix; style the shared asset instead. If a theme's existing implementation substitutes different artwork for the logo, that is a parity bug to fix, not an accepted deviation — current known violations: Theme B Neon Arcade (`_buildNeonArcade` draws a chrome bolt icon + plain `Text('nuCatch')`), Theme E Retro Pixel (`_buildRetroPixel` draws a `PixelOutlinedText` wordmark + pixel-mascot painter), Theme G Doodle Notebook (`_buildDoodleNotebook` draws a hand-lettered `Text`/`Icon` lockup) — all in `lib/design/widgets/nu_logo.dart`.

**R17 — Press-state mechanism is shared; decoration is not.** Every `Nu*Button`-family widget (`NuPrimaryButton`, `NuSecondaryButton`, `NuLinkButton`, `NuIconButton`, `NuBackButton`) tracks pressed state through the shared `NuPressable` mixin (`lib/design/widgets/nu_pressable.dart`) — one `AnimationController`-backed `pressT` (0..1) plus `handlePressDown()`/`handlePressEnd()` tap handlers. A new button-family widget mixes in `NuPressable` rather than rolling its own `AnimationController` or `bool _pressed` field. This only standardizes *how* press is tracked, never *what* it looks like: each theme's own `_buildXxx` method keeps full freedom to render `pressT` however that theme's Theme Lock specifies — scale, color swap, translate, glow, a 1-frame bevel invert, or no visible change at all — consistent with R11 ("motion is part of the theme lock"). R11 locks the per-theme recipe; R17 only locks the plumbing that feeds it.

**R18 — Guaranteed-legible content gets a solid backing + a computed color, never a guessed one.** Any `Nu*` widget that must stay reliably legible/scannable regardless of theme (a QR code today; any future badge/tile rendering content on a background color the widget itself controls) paints its own solid, theme-token backing color — not the ambient translucent/animated screen background — and picks its foreground/module color via `ThemeData.estimateBrightnessForColor(backing)` (black if the backing is light, white if dark) rather than hardcoding a color or guessing. Current example: `NuTopScoreDetailScreen`'s QR code paints a `theme.surfaceBright` backing and computes its module/eye color against that exact backing (`lib/design/screens/nu_top_score_detail_screen.dart`).

**R19 — Illustrated seasonal decorations are asset images, kept in native color, loaded defensively.** A one-off illustrated motif (a holly sprig, a wreath, a garland swag — anything with actual hand-drawn detail, as opposed to a parametric/animated effect like falling snow or a twinkling garland wire) ships as a real `Image.asset`/`SvgPicture.asset`, not a `CustomPainter` redraw — `CustomPaint` stays for the procedural/animated layer only. Three things follow:
- **Native color, not theme tint.** Unlike R13's rule for painted shapes/durations, a multi-color illustration is shown in its own exported colors; forcing it through a single theme token (a `ColorFilter`/`ColorMapper` tint) flattens separate illustrated elements (leaves vs. berries vs. ribbon) into one silhouette and destroys the detail the asset exists to show.
- **Session-stable random variants live above the widget, not inside its `State`.** When a decoration picks one of several variants "once per app session" rather than every rebuild, the random index must be a module-level `final` (resolved once per process), never a field initialized in `State.initState()` — any host widget instantiated fresh per screen (e.g. `NuBackground`, built separately at every one of its 18+ call sites under `lib/design/screens/`) would otherwise silently re-roll the variant on every screen navigation instead of holding it for the session.
- **Verify the asset loads before building the image widget.** Probe with `rootBundle.load(path)` inside a real `try`/`catch` (an `async` helper, since a missing asset throws *synchronously* out of `rootBundle.load`, not via a rejected `Future` — a bare `.catchError` never sees it) and render nothing (`SizedBox.shrink()`) if it fails. `Image.asset`'s/`SvgPicture.asset`'s own `errorBuilder` is not a substitute — it does not reliably catch a missing-asset failure, which otherwise surfaces as an unhandled exception that can take down the whole screen. Current example: `_ChristmasCornerSprig` and `NuChristmasLogoBackdrop` in `lib/design/widgets/nu_background.dart`.

**R6 — EN vs VI.** Only the text changes. Same font family; it must support Vietnamese diacritics. If generated VI text is broken, regenerate without text and set the text in Flutter. Never change style to fix text.

**R7 — Same screen order everywhere.** 1 Home · 2 Top score · 3 Select Play Mode · 4 Gameplay · 5 Game Over · 6 Combat Mode · 7 Combat duel · 8 You Win!. Same demo data everywhere: scores 980/915/870, Level 3-1, Score 60, number 34, final 145, answer 478, duel 6–4.

**R8 — Generation settings.** Nano Banana 2.1, ×2 outputs, then pick one.
Aspect ratios:
- 9:16 — Android phone, iPhone 6.9"
- 16:9 — Android 10"
- 3:4 — iPad 13"

**R9 — QA gate before accepting a sheet.** Compare it side by side with the master:
- [ ] same background motif
- [ ] same primary button shape and color
- [ ] same key style
- [ ] same number treatment
- [ ] same ranking badge style
- [ ] same combat accent
- [ ] same win reward
- [ ] same font look
- [ ] no new decorations
- [ ] text correct

Any miss → regenerate. Don't accept "close enough".

**R14 — Component spec is mandatory for coding.** Every object, button and label is defined per theme in `nucatch-component-spec.md` (catalog C01–C29 + per-theme look tables + screen recipes). Agents build only from that catalog. A new component needs an entry for all themes before it's used.

**R10 — Implementation hand-off.**
- Every theme ships as one Flutter `ThemeExtension` (`NuTheme`) built from its token table. No per-device colors or fonts.
- Device differences are handled only by layout widgets (`LayoutBuilder` breakpoints: phone < 600dp, tablet ≥ 600dp; landscape tablet uses the split keypad).
- Motion tokens are shared per theme.

---

## 2. Shared motion tokens (baseline; each theme overrides them in section 3b)

| Token | Value |
|---|---|
| enter | rise 24px + fade, 450ms, easeOutBack, 60ms stagger |
| ctaPulse | glow/scale pulse 2000ms loop |
| ctaShine | shine sweep every 3000ms |
| numberFlash | scale 0.4→1.08→1, 400ms, then hold, then blur-out |
| keyPress | scale 0.92 + 6px drop, 80ms + haptic light |
| correct | accent burst ring 700ms |
| wrong | 6px shake ×4, 450ms + danger flash |
| reward | stars pop 150ms apart, confetti 2.5s |
| ambient | background digits drift up, 10–18s loops |

---

## 3. Themes

### Theme A — Teal Glow (current production direction)

| Token | Value |
|---|---|
| bg | #031B1C → #0C4A42 radial |
| surface | white 6% glass, border mint 18% |
| primary | #3DF5A8 (mint) |
| energy | #C6FF3D |
| gold | #FFC83D |
| combat / danger | #FF4D8D |
| text | #EFFFF8 / muted #9CC7BC |
| font | Baloo 2 (display/numbers) + Nunito (UI) |
| radius | buttons 24, cards 28, keys 22 |
| shadow | solid 8px darker bottom edge + inner top highlight |

Signature motifs:
1. Logo: mint lightning-N tile inside an orbiting ring of glowing digits
2. Background: night-teal radial glow + faint floating digits
3. Primary button: glossy mint candy pill with thick bottom edge + shine streak
4. Key: chunky glossy teal 3D square
5. Number: big white Baloo digits with mint glow inside a mint countdown ring
6. Ranking: winged badges, gold/blue/mint, crown on #1
7. Combat accent: hot-pink cards + pink radar glow
8. Win reward: pink winged trophy + gold rays + confetti

THEME LOCK A (paste verbatim):
```
THEME LOCK – TEAL GLOW: deep night-teal radial background #031B1C to #0C4A42 with faint floating glowing digits; glossy 3D candy buttons with thick darker bottom edge, inner top highlight and a shine streak; primary neon mint #3DF5A8, energy lime #C6FF3D, gold #FFC83D, combat hot pink #FF4D8D; keys are chunky glossy teal 3D squares; numbers in rounded bold Baloo-style font, white with mint glow inside a mint countdown ring; logo is a mint lightning-N tile inside an orbiting ring of digits; rankings use winged gold/blue/mint badges with a crown on #1; combat screens use hot-pink cards with a pink radar glow; win screen uses a pink winged trophy with gold rays and confetti. Do not add any other colors, fonts or decorations.
```

### Theme B — Neon Arcade

| Token | Value |
|---|---|
| bg | #0B0420 → #1A0638 + magenta/cyan perspective grid horizon |
| surface | transparent with 2px neon outline |
| primary | #22F0FF (cyan) |
| accent | #FF2BD6 (magenta) |
| gold | #FFD447 |
| text | #F4ECFF / muted #B9A6E0 |
| font | Audiowide (display, italic feel) + Exo 2 (UI) |
| radius | 14 |
| shadow | outer neon bloom 12–24px, no drop shadow |

Signature motifs:
1. Logo: chrome nuCatch wordmark with neon edge
2. Background: retro sunset + glowing grid floor + light scanlines
3. Primary button: neon tube outline pill, cyan, with bloom
4. Key: dark key with cyan neon outline (magenta when pressed)
5. Number: chrome digits with heavy cyan glow
6. Ranking: neon outline trophies, magenta #1
7. Combat accent: magenta neon frames
8. Win reward: neon outline trophy + sunset burst

THEME LOCK B (paste verbatim):
```
THEME LOCK – NEON ARCADE: midnight purple-to-black background #0B0420 to #1A0638 with a glowing magenta-cyan perspective grid floor, a retro sunset and subtle scanlines; all buttons and cards are dark with 2px neon tube outlines and light bloom, primary electric cyan #22F0FF, accent hot magenta #FF2BD6, gold #FFD447; keys are dark squares with cyan neon outlines; numbers are chrome digits with heavy cyan glow in an italic retro display font (Audiowide-style); logo is a chrome nuCatch wordmark with neon edge; rankings are neon-outline trophies with magenta for #1; combat screens use magenta neon frames; win screen is a neon outline trophy over a sunset burst. Do not add any other colors, fonts or decorations.
```

### Theme C — Clay Toy

| Token | Value |
|---|---|
| bg | #FFF6E6 (cream) with soft mint #CFF5E1 blobs |
| surface | matte clay, soft shadow |
| primary | #6ED7A4 (mint clay) |
| accent | #FF8A73 (coral), #FFD66B (butter), #B9A3FF (lilac), #FFC1A1 (peach) |
| text | #3B2F2A / muted #8A7A70 |
| font | Fredoka (display + UI) |
| radius | 28–36 (puffy) |
| shadow | soft blurred 12px below + inner light top-left (clay) |

Signature motifs:
1. Logo: puffy clay nuCatch letters
2. Background: cream with soft pastel blobs + tiny clay stars/hearts
3. Primary button: puffy mint clay pill
4. Key: rounded clay tile, pastel mint
5. Number: squishy clay digits
6. Ranking: clay podium with a gold clay crown
7. Combat accent: coral clay cards
8. Win reward: clay trophy + clay confetti + tiny digit characters with eyes

THEME LOCK C (paste verbatim):
```
THEME LOCK – CLAY TOY: warm cream background #FFF6E6 with soft pastel mint blobs and tiny clay stars and hearts; every button, card, key and number is a chunky, puffy, matte 3D clay object with soft shadows and rounded edges; pastel palette mint #6ED7A4 primary, coral #FF8A73, butter #FFD66B, lilac #B9A3FF, peach #FFC1A1, dark brown text #3B2F2A; keys are rounded pastel-mint clay tiles; numbers are squishy clay digits; cute rounded Fredoka-style font; logo is puffy clay nuCatch letters; rankings are a clay podium with a gold clay crown; combat screens use coral clay cards; win screen is a clay trophy with clay confetti and tiny digit characters with eyes. Do not add any other colors, fonts or decorations.
```

### Theme D — Cosmic

| Token | Value |
|---|---|
| bg | #070B24 → #1B1150 galaxy + violet/teal nebula |
| surface | frosted glass 10% + aurora edge |
| primary | #4FE3D2 (aurora teal) |
| accent | #9B7BFF (violet), #F5D27A (soft gold) |
| text | #EEF0FF / muted #A9AED6 |
| font | Lexend (display + UI) |
| radius | full capsule for buttons, 24 cards |
| shadow | soft outer glow, aurora gradient border teal→violet→gold |

Signature motifs:
1. Logo: nuCatch wordmark orbited by a ring of star-digits
2. Background: deep galaxy, nebula, twinkling stars
3. Primary button: frosted glass capsule with aurora gradient edge
4. Key: frosted glass tile with thin aurora edge
5. Number: star-bright digits inside a planetary ring, constellation lines
6. Ranking: three planets on orbit lines
7. Combat accent: violet glass cards + pulsing star signal
8. Win reward: golden comet trophy

THEME LOCK D (paste verbatim):
```
THEME LOCK – COSMIC: deep navy-indigo galaxy background #070B24 to #1B1150 with violet and teal nebula clouds and tiny twinkling stars; buttons are frosted glass capsules with an aurora gradient edge (teal #4FE3D2 to violet #9B7BFF to soft gold #F5D27A); keys are frosted glass tiles with a thin aurora edge; numbers glow like starlight inside a planetary ring with faint constellation lines; elegant rounded geometric Lexend-style font; logo is the nuCatch wordmark orbited by a ring of star-digits; rankings are three planets on orbit lines; combat screens use violet glass cards with a pulsing star signal; win screen is a golden comet trophy. Do not add any other colors, fonts or decorations.
```

### Theme E — Retro Pixel

| Token | Value |
|---|---|
| bg | #0A140F + pixel starfield, dithered gradient |
| surface | pixel panel, 2px hard outline #000 + 2px bevel |
| primary | #8BE04E (lime) |
| accent | #FF9A2E (orange), #4CC3FF (sky), #FF4D4D (red) |
| text | #F2FFE9 / muted #8FB38A |
| font | Press Start 2P (headings/numbers) + Silkscreen (UI) |
| radius | 0 (stepped pixel corners) |
| shadow | hard 4px offset pixel shadow |

Signature motifs:
1. Logo: blocky pixel nuCatch with a pixel mascot catching a digit
2. Background: dark pixel starfield, dithered
3. Primary button: lime pixel button with bevel, blinking-arrow cue
4. Key: beveled pixel key
5. Number: big blocky pixel digits
6. Ranking: high-score table with pixel medals
7. Combat accent: 1P/2P orange vs sky pixel panels
8. Win reward: pixel trophy with sparkle pixels

THEME LOCK E (paste verbatim):
```
THEME LOCK – RETRO PIXEL: crisp 16-bit pixel-art UI on a dark green-black background #0A140F with a subtle pixel starfield and dithered gradients; chunky pixel buttons with hard 2px black outlines, 2px bevels and stepped pixel corners, primary lime #8BE04E, orange #FF9A2E, sky #4CC3FF, red #FF4D4D; keys are beveled pixel keys; all text in a pixel bitmap font and numbers as big blocky pixel digits; pixel hearts and stars; logo is blocky pixel nuCatch with a small pixel mascot catching a digit; rankings are a pixel high-score table with pixel medals; combat screens use 1P orange vs 2P sky pixel panels; win screen is a pixel trophy with sparkle pixels. Perfectly aligned pixels, no smooth gradients or glows. Do not add any other colors, fonts or decorations.
```

### Theme F — Bold Swiss

| Token | Value |
|---|---|
| bg | alternating #111111 and #F4F1EA per screen (fixed: Home/Gameplay/Duel dark; Top score/Game Over/Win light; Mode/Combat dark) |
| surface | flat, no gradient |
| primary | #FFE14D (signal yellow) |
| accent | #FF5A1F (electric orange) |
| text | #111 on light / #F4F1EA on dark |
| font | Inter Tight 800 (display, tight kerning) + Inter (UI) |
| radius | 16 |
| shadow | none; thin 1px rules |

Signature motifs:
1. Logo: nuCatch wordmark, huge, tight-kerned
2. Background: flat black/off-white with thin grid rules
3. Primary button: flat yellow full-width bar
4. Key: flat rounded rectangle, outline on dark / solid on light
5. Number: giant grotesk numerals with offset duplicate (misregistration)
6. Ranking: huge typographic 1/2/3 list
7. Combat accent: orange blocks
8. Win reward: big flat trophy icon + giant score

THEME LOCK F (paste verbatim):
```
THEME LOCK – BOLD SWISS: flat modern editorial design, no gradients, no glows; backgrounds alternate off-black #111111 and warm off-white #F4F1EA per screen with thin 1px grid rules; one loud accent signal yellow #FFE14D plus electric orange #FF5A1F for combat; enormous tight-kerned grotesk numerals (Inter Tight-style, heavy) with an offset duplicated copy like print misregistration; buttons are flat rounded-rectangle bars with crisp edges, primary is a full-width yellow bar; keys are flat rounded rectangles; logo is a huge tight-kerned nuCatch wordmark; rankings are a huge typographic 1 / 2 / 3 list; combat screens use orange blocks; win screen is a big flat trophy icon with a giant score. Do not add any other colors, fonts or decorations.
```

### Theme G — Doodle Notebook

| Token | Value |
|---|---|
| bg | #FBF8F0 (paper) + light-blue 8px grid #D6E4F5, red margin line #F28B82 on left |
| surface | paper card with hand-drawn ink outline, slight wobble |
| primary | #2F6BFF (ballpoint blue) |
| accent | #FFD43B (highlighter yellow), #FF6B6B (red pen), #3CCB7F (green check) |
| text | #1F2A44 ink / muted #6B7690 pencil grey |
| font | Patrick Hand (UI) + Gochi Hand (display numbers) |
| radius | hand-drawn, irregular ~16 |
| shadow | none; offset 3px ink "shadow" line |

Signature motifs:
1. Logo: nuCatch hand-lettered in blue ink, lightning N doodle, underline scribble
2. Background: grid notebook paper with red margin line and spiral holes on the left edge
3. Primary button: highlighter-yellow filled rounded box with ink outline and a scribble arrow
4. Key: hand-drawn square key with ink outline, light paper fill
5. Number: big handwritten blue-ink digits, circled with a pencil loop as the countdown
6. Ranking: doodled medals 1/2/3 with star scribbles
7. Combat accent: red-pen boxes + "VS" doodle lightning
8. Win reward: doodled trophy with confetti scribbles and a gold sticker star

THEME LOCK G (paste verbatim):
```
THEME LOCK – DOODLE NOTEBOOK: hand-drawn sketchbook UI on cream notebook paper #FBF8F0 with a light-blue grid, a red margin line and spiral holes on the left edge; every button, card and key is drawn with a slightly wobbly ballpoint ink outline #1F2A44 on paper, no gradients; primary ballpoint blue #2F6BFF, highlighter yellow #FFD43B for the main button fill, red pen #FF6B6B for combat and errors, green check #3CCB7F; keys are hand-drawn ink squares; numbers are big handwritten blue-ink digits circled with a pencil loop as the countdown; handwritten Patrick Hand / Gochi Hand style font; logo is hand-lettered nuCatch with a lightning doodle and underline scribble; rankings are doodled medals with star scribbles; combat screens use red-pen boxes and a doodled lightning VS; win screen is a doodled trophy with confetti scribbles and a gold sticker star. Do not add any other colors, fonts or decorations.
```

### Theme H — Holo HUD

| Token | Value |
|---|---|
| bg | #020814 → #061A2E radial, faint hex grid + scan line |
| surface | transparent hologram panel, 1px cyan border, cut corners (8px chamfer) |
| primary | #29E6FF (holo cyan) |
| accent | #FFFFFF glow, #FFB020 (warning amber), #FF3B5C (alert red) |
| text | #DFF9FF / muted #6FA6B8 |
| font | Orbitron (display numbers) + Rajdhani (UI) |
| radius | 0 with chamfered corners |
| shadow | cyan outer glow 8–16px, subtle chromatic edge |

Signature motifs:
1. Logo: nuCatch wordmark inside a rotating targeting reticle
2. Background: deep blue-black with faint hex grid, horizontal scan line, floating data ticks
3. Primary button: chamfered cyan hologram bar with bracket corners
4. Key: chamfered dark panel with cyan bracket corners
5. Number: large Orbitron digits inside a segmented circular HUD gauge
6. Ranking: rank list with radar-style rank chevrons, #1 white-gold
7. Combat accent: amber/red alert panels + "VS" lock-on reticles
8. Win reward: holographic trophy projected from a base with light beams

THEME LOCK H (paste verbatim):
```
THEME LOCK – HOLO HUD: futuristic sci-fi hologram interface on a deep blue-black background #020814 to #061A2E with a faint hex grid, a horizontal scan line and tiny floating data ticks; all panels, buttons and keys are transparent hologram panels with 1px holo-cyan #29E6FF borders, chamfered cut corners and bracket corner marks, with soft cyan glow; white #FFFFFF highlights, warning amber #FFB020, alert red #FF3B5C; keys are chamfered dark panels with cyan bracket corners; numbers are large Orbitron-style digits inside a segmented circular HUD gauge; UI text in Rajdhani-style condensed font; logo is the nuCatch wordmark inside a targeting reticle; rankings are a rank list with radar chevrons and a white-gold #1; combat screens use amber and red alert panels with lock-on reticles around VS; win screen is a holographic trophy projected from a base with light beams. Do not add any other colors, fonts or decorations.
```

---

## 3b. Motion system (per theme, per object, Flutter technique)

### Motion rules

**R11 — Motion is part of the theme lock.** Each object's animation, duration and curve are fixed per theme. They must be identical on phone, tablet, iPad and iPhone; only travel distances scale with layout size.

**R12 — Accessibility and performance.**
- If `MediaQuery.disableAnimationsOf(context)` is true: ambient loops stop, transitions become 150ms fades, and feedback keeps color only (no shake).
- Wrap every looping painter in `RepaintBoundary`.
- Particle counts: ≤ 40 on phone, ≤ 60 on tablet.
- Stop tickers when the screen is not visible (`TickerMode`, or pause in `didChangeAppLifecycleState`).

**R13 — One motion token class.** All durations and curves live in a `NuMotion` `ThemeExtension` next to `NuTheme`. Widgets never hard-code durations.

### Flutter toolkit (allowed techniques)

| ID | Technique | Use for |
|---|---|---|
| T1 | Implicit widgets: `AnimatedContainer`, `AnimatedScale`, `AnimatedOpacity`, `AnimatedSwitcher`, `TweenAnimationBuilder` | simple state changes, number swap, count-up |
| T2 | Explicit: `AnimationController` + `Tween` + `CurvedAnimation` / `Interval` (staggers) | button loops, ring drain, choreographed sequences |
| T3 | `flutter_animate` package (`.animate().fadeIn().slideY().shimmer().shake()`, `onPlay: (c) => c.repeat()`) | enter staggers, shine, shake, quick effects |
| T4 | `CustomPainter` + controller/`Ticker` | particles, countdown rings, radar, grids, starfields, gauges |
| T5 | `PathMetric.extractPath` draw-on | hand-drawn strokes, neon outline draw, constellation lines |
| T6 | Fragment shaders (`FragmentProgram.fromAsset`, `ShaderMask`) | scanlines, glitch/RGB split, holo flicker, warp |
| T7 | Physics: `SpringSimulation` via `controller.animateWith` | squash and stretch, jelly press, bouncy drops |
| T8 | `Rive` (state machines) or `Lottie` | mascots, characters, complex trophy idle |
| T9 | `confetti` package (`ConfettiWidget`) or the T4 particle painter | win and level-up celebrations |
| T10 | Routes: `animations` package (`SharedAxisTransition`, `FadeThroughTransition`, `OpenContainer`), `Hero`, `go_router` `CustomTransitionPage` / `PageRouteBuilder` | screen changes |
| T11 | `HapticFeedback.lightImpact / mediumImpact / heavyImpact` + sound | every press, correct, wrong, win |
| T12 | `AnimatedList` / `SliverAnimatedList` | leaderboard rows, room list |
| T13 | `Transform` + `Matrix4` (rotateX/Y with `setEntry(3,2,0.001)` perspective) | flip cards, page flip, 3D tilt |
| T14 | Custom `Curve` subclasses (e.g. `StepCurve(steps)`, `WobbleCurve`) | pixel stepping, wobble, flicker |

### Object catalog (IDs used in the theme tables)

| ID | Object | Appears on |
|---|---|---|
| O1 | Ambient background | all screens |
| O2 | Logo | Home |
| O3 | Primary CTA (Instant Start, Play Again, Next Level) | Home, Game Over, Level up |
| O4 | Secondary buttons and mode/difficulty cards | Home, Mode, Difficulty |
| O5 | Keypad key (press) | Gameplay, Duel |
| O6 | Number flash (in, hold, out) and countdown | Gameplay (memorize) |
| O7 | Answer input and feedback (correct / wrong) | Gameplay (recall) |
| O8 | HUD: progress / timer bar, stars, hearts | Gameplay, Duel |
| O9 | Score count-up | Level up, Game Over, Win |
| O10 | Ranking list / podium | Top score |
| O11 | Combat lobby (searching / advertising, room code) | Host / Join room |
| O12 | Duel turn switch and VS | Combat duel |
| O13 | Win / level reward (trophy, stars, confetti) | Level up, You Win |

### Screen-change map (same structure for every theme; the theme sets the flavor)

| From → To | Transition role | Duration |
|---|---|---|
| Home → Select Mode / Top score / Settings / About | Forward navigation | 350ms |
| Select Mode → Difficulty | Forward, from the tapped card (container transform) | 400ms |
| Difficulty → Gameplay | Enter game (dramatic) | 500ms |
| Memorize → Recall (same route) | In-place state swap (`AnimatedSwitcher`) | 250ms |
| Gameplay → Level up overlay | Overlay pop | 400ms |
| Gameplay → Game Over | Fail exit | 450ms |
| Mode → Combat lobby → Duel | Forward, then "match found" | 350ms / 500ms |
| Duel → You Win | Victory reveal | 600ms |
| Any → Back | Reverse of the forward transition | 300ms |

Implement every transition as one `CustomTransitionPage` builder per theme: `NuTransitions.forward(theme)`, `.enterGame(theme)`, `.fail(theme)`, `.victory(theme)`, `.back(theme)`.

---

### Theme A — Teal Glow: "glossy candy energy"

| Obj | Animation | Technique | Timing / curve |
|---|---|---|---|
| O1 | Translucent digits drift upward and fade, slight rotation | T4 particle painter | 10–18s loops, linear |
| O2 | Digit ring orbits the N tile; tile breathes its glow | `RotationTransition` + T2 glow `BoxShadow` tween | 18s/rev; glow 3s easeInOut |
| O3 | Glow pulse ring + white shine sweep; press = 6px drop | T3 `.shimmer()` + T2 shadow spread; T1 `AnimatedSlide` | pulse 2s, shine every 3s; press 80ms |
| O4 | Cards rise 24px + fade, 60ms stagger; icon tile bobs | T3 `fadeIn().slideY(begin: .2)` | 450ms easeOutBack |
| O5 | Squash to 0.92 + bottom edge collapses; mint glow flash | T1 `AnimatedScale` + `AnimatedContainer` shadow; T11 light | 80ms down / 120ms up |
| O6 | Number pops 0.4→1.08→1 with blur clearing; mint ring drains; rays rotate | T2 `TweenSequence` + `ImageFiltered` blur; T4 arc painter | pop 400ms elasticOut; ring = level time |
| O7 | Correct: mint ring burst + digits turn lime. Wrong: 6px shake ×4 + pink flash | T4 burst; T3 `.shake(hz: 8)`; T1 color | 700ms / 450ms |
| O8 | Progress fills with glow tip; stars pop in; heart breaks on loss | T1 `TweenAnimationBuilder`; T3 `.scale()`; T8 heart Lottie | 300ms each |
| O9 | Count-up 0→score with tick sound | T1 `TweenAnimationBuilder<int>` | 900ms easeOut |
| O10 | Podium columns grow; winged badges flap once; rows slide in | T2 `Interval` stagger; T13 scaleX wing flap; T12 | 600ms, 80ms stagger |
| O11 | Pink radar sweep + expanding rings; code digits flip in | T4 `SweepGradient` rotating; T13 rotateX flip | 2.4s/rev; flip 300ms each |
| O12 | Active panel glow moves across; lightning VS flickers; timer bar drains | `AnimatedAlign` glow; T14 flicker curve | 400ms; flicker 1.2s loop |
| O13 | Trophy rises with shine; gold rays rotate; confetti | T2 slide + T3 shimmer; `RotationTransition`; T9 | 600ms; rays 10s/rev; confetti 2.5s |
| Screen | Forward: `SharedAxisTransition` (scaled, Z axis). Enter game: background zooms in + fade. Fail: desaturate + fade. Victory: `FadeScaleTransition` + glow bloom | T10 | per map |

### Theme B — Neon Arcade: "synthwave power-on"

| Obj | Animation | Technique | Timing / curve |
|---|---|---|---|
| O1 | Perspective grid floor scrolls toward the viewer; sun bands slide; scanlines crawl | T4 grid painter (offset loop); T6 scanline shader | grid 2s loop linear; scanline 6s |
| O2 | Neon tube flicker-on at launch, then a steady hum shimmer | T14 flicker curve on opacity; T3 shimmer | 700ms flicker, then 4s loop |
| O3 | Outline bloom breathes; press = outline swaps cyan→magenta with a bloom burst | T2 `BoxShadow` blur 12↔24; T1 color | 1.6s loop; press 90ms |
| O4 | Cards "draw" their outline, then fill fades in | T5 outline draw-on + fade | 500ms, 70ms stagger |
| O5 | Key outline lights magenta; inner glow flash; no scale | T1 `AnimatedContainer` border + shadow; T11 | 70ms on / 200ms off |
| O6 | Number glitches in (RGB split jitter), settles chrome; ring = neon segmented arc | T6 RGB-split shader or 3 offset `Text` layers; T4 arc | glitch 250ms, then hold |
| O7 | Correct: cyan flash + grid pulse. Wrong: horizontal glitch tear + magenta flash | T6 glitch shader; T3 shake (hz 20, 3px) | 300ms |
| O8 | Bars as neon tubes filling; stars blink-on | T1; T14 flicker | 300ms |
| O9 | Digits roll like an arcade counter | T1 + `AnimatedSwitcher` slide-up per digit | 40ms per step |
| O10 | Rows slide in from the right with a light trail; #1 trophy pulses magenta | T12 + T3 `slideX` + blur trail | 400ms, 60ms stagger |
| O11 | Neon radar arcs; room code types in with a cursor | T4; T3 per-char fade | 2s loop; 60ms/char |
| O12 | VS lightning strobe; active side's frame brightens | T14 strobe; T1 | 150ms strobes |
| O13 | Trophy outline draws on, sunset burst rays, neon confetti lines | T5; T4 rays; T9 (rect particles) | 800ms; confetti 2s |
| Screen | Forward: horizontal scanline wipe (`ClipRect` sweeping + shader). Enter game: CRT power-on (scaleY 0.01→1 + white flash). Fail: CRT power-off. Victory: flash + grid speeds up | T10 + T6 | per map |

### Theme C — Clay Toy: "squishy and bouncy"

| Obj | Animation | Technique | Timing / curve |
|---|---|---|---|
| O1 | Pastel blobs slowly morph; tiny stars bob | T4 bezier blob painter (noise offsets) | 8s loop easeInOut |
| O2 | Clay letters drop in one by one with squash on landing | T7 spring per letter + scaleY squash | 70ms stagger, spring k=300 |
| O3 | Idle jelly wobble; press = squash (scaleX 1.08, scaleY 0.9), release overshoot | T7 `SpringSimulation` | press 90ms; release spring |
| O4 | Cards pop in with bounce | T3 `scale(curve: Curves.elasticOut)` | 500ms, 80ms stagger |
| O5 | Key squishes down and springs back; slight color darken | T7; T11 light | spring ~250ms |
| O6 | Number drops from above with a bounce; countdown = pastel ring deflating | T2 `Curves.bounceOut`; T4 arc | drop 500ms |
| O7 | Correct: number puffs up + tiny digit characters jump. Wrong: rotational wobble ±6° | T7 scale; T8 Rive characters; T14 `WobbleCurve` | 400ms |
| O8 | Stars plop into slots; hearts deflate on loss | T7; T1 scale | 300ms |
| O9 | Count-up with each digit bouncing | T1 + per-digit spring | 1s |
| O10 | Podium blocks rise with overshoot; crown drops onto #1 | T7; T2 | 600ms |
| O11 | Clay radar = bouncing dots; code tiles pop | T3 `scale` loop; T7 | 1.2s loop |
| O12 | Active card bumps up; VS bounces | T7 | 300ms |
| O13 | Clay trophy bounces in; characters cheer; clay confetti | T7; T8 Rive state machine; T9 (circle/star shapes) | 700ms; confetti 2.5s |
| Screen | Forward: `OpenContainer` from the tapped card (container grows into the page). Enter game: page pops up with spring. Fail: page sags down + fade. Victory: bounce zoom | T10 + T7 | per map |

### Theme D — Cosmic: "calm gravity"

| Obj | Animation | Technique | Timing / curve |
|---|---|---|---|
| O1 | 3-layer parallax starfield (optional gyro tilt); nebula drifts; stars twinkle | T4 starfield; optional `sensors_plus` tilt; T6 nebula noise (optional) | far 60s, near 20s; twinkle random |
| O2 | Star-digits orbit the wordmark on an elliptical path | T4 or `Stack` + `AnimatedBuilder` (cos/sin) | 20s/rev |
| O3 | Aurora gradient edge rotates around the capsule; press = inner glow | T4 rotating `SweepGradient` border; T1 | 6s/rev; press 100ms |
| O4 | Cards float in with slight Y drift and a frosted blur clearing | T3 `fadeIn` + `BackdropFilter` sigma tween | 600ms easeOutCubic |
| O5 | Key brightens like a star + small ripple | T1; `InkRipple`-style T4 circle | 120ms |
| O6 | Constellation lines draw between dots, then the number glows in; planetary ring rotates while draining | T5; T4 arc + rotation | lines 400ms; ring = level time |
| O7 | Correct: supernova burst. Wrong: number dims and drifts away | T4 burst; T1 opacity + offset | 600ms |
| O8 | Progress = comet moving along the bar; stars twinkle on earn | T4; T3 scale + glow | 300ms |
| O9 | Count-up with soft glow | T1 | 1s easeOutCubic |
| O10 | Planets slide along orbit paths to their rank positions | T4 / `AnimatedBuilder` on path | 900ms easeInOutCubic |
| O11 | Star signal pulses outward; code digits fade in as stars | T4 rings; T3 | 2s loop |
| O12 | Turn passes as a shooting star between panels | T4 particle along `Path` | 500ms |
| O13 | Golden comet flies in, settles as a trophy; star dust | T4 trail; T9 | 900ms; dust 2s |
| Screen | Forward: `FadeThroughTransition`. Enter game: warp zoom (stars streak, T6 or radial-scale painter). Fail: slow fade to deep space. Victory: comet streak + fade-scale | T10 + T6 | per map |

### Theme E — Retro Pixel: "8-bit, stepped, no easing"

| Obj | Animation | Technique | Timing / curve |
|---|---|---|---|
| O1 | Pixel stars blink; slow 1px-step parallax | T4; T14 `StepCurve` | 12 fps stepping |
| O2 | Mascot sprite idle loop (catches a digit every 4s) | T8 or sprite-sheet animation (custom `CustomPainter` frames / Flame `SpriteAnimationWidget`) | 8 fps |
| O3 | Blinking ▶ arrow; press = 4px down-right offset, shadow disappears | T1 `AnimatedSlide` with `StepCurve`; T11 | blink 500ms; press 1 frame |
| O4 | Cards appear by stepped wipe (row by row) | `ClipRect` heightFactor + `StepCurve(8)` | 250ms |
| O5 | Key press = bevel inverts (no scale) + "blip" sound | T1 swap decoration | 1 frame |
| O6 | Number types in digit by digit; countdown = pixel bar of segments | T2 per char; segmented painter | 80ms/char |
| O7 | Correct: coin sparkle sprite + "+20" floats up. Wrong: screen shake in whole pixels + 2 red flash frames | T8 sprite; T3 shake with stepped offsets | 400ms |
| O8 | Hearts drop out pixel by pixel; stars flash | sprite frames | 8 fps |
| O9 | Score counts like an arcade (fixed step per frame) | T2 + `StepCurve` | 30 fps |
| O10 | High-score rows type in like a terminal; medals spin (sprite) | T12 + per-char; sprite | 40ms/char |
| O11 | "SEARCHING..." dots blink; code digits flip as tiles | T14 stepped | 400ms |
| O12 | 1P / 2P panels flash on turn change; VS shakes | T14; T3 stepped shake | 300ms |
| O13 | Pixel trophy drops + sparkle sprites + pixel confetti | T8 sprite; T9 with square particles snapped to grid | 600ms |
| Screen | Forward: pixel dissolve (shader or a grid of tiles fading at random). Enter game: iris wipe circle (`ClipPath`). Fail: iris close + "GAME OVER" typed. Victory: palette flash 3 frames | T10 + T6 / `ClipPath` + `StepCurve` | 12 fps feel |

### Theme F — Bold Swiss: "kinetic typography, hard cuts"

| Obj | Animation | Technique | Timing / curve |
|---|---|---|---|
| O1 | Static; thin grid rules draw in once on enter | T5 lines | 400ms easeOutCubic |
| O2 | Wordmark slides in from the left, its misregistration copy follows 60ms later | 2 `Text` layers + T3 `slideX` delayed | 450ms easeOutExpo |
| O3 | Press = fill wipes left→right (yellow→black text invert); no scale | `ClipRect` widthFactor tween; T1 color | 180ms easeInOut |
| O4 | Blocks slide up hard with an offset duplicate trailing | T3 `slideY` + duplicate layer delay | 300ms easeOutExpo, 50ms stagger |
| O5 | Key inverts colors (flat), returns | T1 `AnimatedContainer` | 60ms / 150ms |
| O6 | Giant number slams in from below and overshoots 4px; misregistration copy offsets then aligns; countdown = thick bar shrinking | T2; 2 layers; T1 width | 350ms easeOutBack |
| O7 | Correct: background flips to yellow for 1 beat. Wrong: duplicate layer jitters ±6px, orange flash | T1 color; T3 shake on duplicate only | 300ms |
| O8 | Bars as solid blocks resizing | T1 | 250ms |
| O9 | Big numerals roll vertically (odometer) | `AnimatedSwitcher` with `SlideTransition` per digit | 60ms/digit |
| O10 | Huge 1/2/3 numerals slide in, scores count up next to them | T3; T1 | 400ms, 100ms stagger |
| O11 | Thick progress bar loops; code numerals slide in | T2 | 1s loop |
| O12 | Orange block slams across to the active player | T1 `AnimatedAlign` easeInOutExpo | 350ms |
| O13 | Giant score scales from 3× down to 1×; flat trophy stamps | T2; T3 `scale` | 500ms easeOutExpo |
| Screen | Forward: solid color panel slides across, then the next page is revealed under it. Enter game: black panel wipe. Fail: orange wipe. Victory: yellow wipe + giant score | T10 `CustomTransitionPage` + `SlideTransition` of a color block | 350ms easeInOutCubic |

### Theme G — Doodle Notebook: "drawn live with a pen"

| Obj | Animation | Technique | Timing / curve |
|---|---|---|---|
| O1 | Paper is static; ink outlines "boil" (redrawn with tiny jitter) | T4 outlines with seeded jitter, repainted at 8–10 fps | continuous, stepped |
| O2 | Logo hand-letters itself, then the underline scribbles in | T5 path draw-on per stroke | 900ms |
| O3 | Highlighter swipes across to fill the button; press = ink squiggle + slight press | `ClipRect` widthFactor; T5 squiggle; T11 | swipe 300ms; press 100ms |
| O4 | Box outlines draw on, then contents fade in | T5 + T3 | 450ms, 80ms stagger |
| O5 | Key press = quick scribble shading inside the box | T5 hatch strokes | 120ms |
| O6 | Number is "written" stroke by stroke; the pencil loop draws around it as the countdown, then erases | T5 (digit stroke paths) + T4 loop arc | write 400ms; loop = level time |
| O7 | Correct: green check drawn. Wrong: red cross scribbled + eraser smudge | T5; T6 or blur for smudge | 350ms |
| O8 | Stars doodle in; hearts get crossed out | T5 | 250ms |
| O9 | Score handwritten digit by digit | T5 | 120ms/digit |
| O10 | Medals stamp down (scale 1.3→1 + rotate 6°); rows underline themselves | T3 `scale` + `rotate`; T5 | 300ms, 100ms stagger |
| O11 | Pencil spinner (scribble loop) circles; code written in | T5 loop | 1.2s loop |
| O12 | Lightning VS doodle redraws; red/blue pen boxes swap emphasis | T5; T1 | 400ms |
| O13 | Sticker star slaps on (scale + rotate), confetti scribbles draw outward | T7 spring; T5 radial strokes | 600ms |
| Screen | Forward: page flip / curl (rotateY with perspective, page shadow). Back: flip reverse. Enter game: page tear-off slide. Fail: page crumple-fade (scale + rotate + blur). Victory: sticker slap overlay | T13 + T10 | 450ms easeInOutCubic |

### Theme H — Holo HUD: "system boot, lock-on"

| Obj | Animation | Technique | Timing / curve |
|---|---|---|---|
| O1 | Hex grid faint pulse; horizontal scan line sweeps down; data ticks scroll | T4 grid; T6 scanline; T4 text ticker | scan 4s loop; ticks 30px/s |
| O2 | Reticle rotates and periodically "locks" (snaps + brackets tighten) | `RotationTransition` + T2 bracket scale | 6s loop |
| O3 | Corner brackets breathe in/out; press = flash fill + bracket snap | T2; T1; T11 medium | 1.6s loop; press 100ms |
| O4 | Panels boot: a line expands horizontally, then opens vertically with flicker | T2 `Interval`s on scaleX → scaleY + T14 flicker | 350ms, 60ms stagger |
| O5 | Key press = cyan fill flash + bracket corners pulse outward | T1 | 80ms / 200ms |
| O6 | Number decodes (random digits cycle, then settle); gauge segments fill / drain one by one | T2 scramble ticker; T4 segmented arc | decode 300ms; gauge = level time |
| O7 | Correct: lock-on, reticle snaps around the answer + cyan flash. Wrong: red alert pulse + glitch tear | T4 reticle; T6 glitch; T3 shake | 350ms |
| O8 | Bars as segmented meters stepping; stars as HUD pips | T14 `StepCurve` | 250ms |
| O9 | Decode-style count-up (digits scramble toward the final value) | T2 | 800ms |
| O10 | Radar sweep reveals rank rows; chevrons slide in | T4 sweep; T12 | 2s sweep; 60ms stagger |
| O11 | Concentric scan rings + "SCANNING" ticker; code digits decode | T4; T2 scramble | 2s loop |
| O12 | Lock-on reticles converge on VS; active panel border brightens, other dims | T2; T1 | 500ms |
| O13 | Projector beam grows from the base, trophy fades in with scanlines, then rotates slowly | T2 beam scaleY; T6 scanline mask; T13 rotateY | 900ms; rotate 8s loop |
| Screen | Forward: panel boot transition (new page opens from a horizontal line). Enter game: full "SYSTEM ENGAGE" wipe with scan line. Fail: power-down to a line + red flash. Victory: lock-on flash + beam reveal | T10 + T2 + T6 | 400ms easeOutCubic |

### `NuMotion` token sketch (implementation reference)

```dart
@immutable
class NuMotion extends ThemeExtension<NuMotion> {
  final Duration enter, press, release, numberIn, feedback, reward, screen;
  final Curve enterCurve, pressCurve, numberCurve, screenCurve;
  final bool stepped;          // true for Retro Pixel (StepCurve) and Doodle boil
  final int ambientParticles;  // phone value; tablet = x1.5 capped at 60
  // + copyWith / lerp
}
// Usage: final m = Theme.of(context).extension<NuMotion>()!;
// Every animation reads m.*; never hard-code durations (R13).
```

Recommended packages: `flutter_animate`, `animations`, `go_router`, `confetti`, `rive` (Clay characters, Pixel mascot), `lottie` (optional), `sensors_plus` (optional Cosmic tilt). Shaders go under `shaders:` in `pubspec.yaml`.

---

## 4. Prompt template (all non-master sheets)

```
Image 1 is the layout and content reference: <device> screenshot sheet of the brain game "nuCatch – Catch the numbers" (<EN | Vietnamese> version). Image 2 is the STYLE MASTER for this theme: copy its colors, fonts, button shapes, key style, number treatment, background motif and decorations exactly.
Keep image 1's exact grid, number of screens, screen positions, grey gaps, empty cells and all <English | Vietnamese, with correct diacritics> text.
<THEME LOCK block, verbatim>
Only adapt layout to the <device> screen size; never change the style. Store-ready, no device frames, no extra text.
```

Master prompt (Android phone EN): same template without image 2, plus the panel list for the 8 screens (R7).

---

## 5. Change control

- To change a theme, edit its token table and Theme Lock in this doc first.
- Then regenerate the master, then all devices.
- Never fix one device in isolation.
- Log approved masters (Flow project + image) below.

Approved masters (Flow project "Nucatch improve", generated 2026-10-31 from android_phone_en):
- Theme A Teal Glow — phone master with winged badges, crown on #1, pink radar combat
- Theme B Neon Arcade — version with sunset + grid floor, chrome "34", neon trophies
- Theme C Clay Toy — version with coral combat cards, clay podium, little digit characters
- Theme D Cosmic — version with planet podium on orbits, ringed "34", comet trophy
- Theme E Retro Pixel — version with lime pixel keys, orange vs sky combat panels
- Theme G Doodle Notebook — version with yellow highlighter primary, red margin line, white hand-drawn keys
- Theme H Holo HUD — version with reticle logo, amber combat panels, projected trophy
- Theme F Bold Swiss — version with yellow INSTANT START bar, giant 1 980 / 2 915 / 3 870 ranking (known issue: ranking numbers merge rank+score; fix in Flutter, not by restyling)

Status log:
- 2026-10-31 — EN rollout done for all 6 themes on Android 10", iPad 13", iPhone 6.9" using two-reference rule (R2).
- 2026-10-31 — Added Theme G Doodle Notebook (master + tablet/iPad/iPhone EN) and Theme H Holo HUD (master + tablet EN; iPad and iPhone pending).
- 2026-10-31 — Added section 3b: motion system (rules R11–R13, Flutter toolkit, object catalog, screen-change map, per-theme motion tables, NuMotion tokens).
- 2026-10-31 — Holo HUD iPad + iPhone EN done (one iPad output failed, one OK). All 8 themes have EN on 4 devices.
- 2026-10-31 — Added R14 + `nucatch-component-spec.md` (component catalog and per-theme looks for coding agents).
- NEXT — VI rollout: the same 18 runs with the *_vi.png references; then QA gate (R9) for each sheet against its master.
- 2026-11-24 — Added R19 (illustrated seasonal decoration assets: native color, session-stable random index at module level, defensive `rootBundle.load` guard), after the Christmas & New Year corner-sprig/logo-backdrop rollout in `lib/design/widgets/nu_background.dart`.
