# nuCatch — Coding Agent Prompt Template

Paste **Part A** once, as the system or project instruction of your app's coding agent. Paste **Part B** for each task, filling in the `{{…}}` slots. **Part C** holds the theme blocks and the reference image table.

---

## Reference images: where the URLs come from

The images live in the Google Flow project "Nucatch improve". Flow image links only open when you're signed in to your Google account, so a coding agent can't fetch them from Flow directly. Use one of these:

1. **Recommended: in the repo.** Download the chosen images from Flow into `design/refs/` with the file names below, and commit them. The agent reads them by path.
2. **Public URL.** Upload the same files to a public bucket or CDN (e.g. a public GitHub repo raw URL, Firebase Storage public link, Cloudinary). Paste each URL into the `URL` column.

File naming convention: `<theme>_<kind>_<device>_<lang>.png`
- theme: `teal`, `neon`, `clay`, `cosmic`, `pixel`, `swiss`, `doodle`, `holo`
- kind: `board` (component board) or `screens` (screen sheet)
- device: `phone`, `tablet10`, `ipad13`, `iphone69`
- lang: `en`, `vi`

---

## Part A — Standing instructions (paste once)

```
You are implementing the redesigned UI of nuCatch, a Flutter number-memory game (iOS/Android, phone + tablet, EN + VI).

SOURCES OF TRUTH (read before coding, in this order):
1. design/nucatch-design-consistency-rules.md — theme tokens, Theme Locks, motion system (§3b), rules R1–R14.
2. design/nucatch-component-spec.md — component catalog C01–C29, per-theme looks, screen recipes, board cell map (§3b).
3. Reference images (table below). The COMPONENT BOARD shows each component in a fixed 6×4 grid; the SCREEN SHEET shows full screens in a 3×3 grid of 8 screens.

ARCHITECTURE RULES:
- One ThemeExtension `NuTheme` (colors, typography, radii, shadows, decorations) and one `NuMotion` (durations, curves, stepped flag, particle count) per theme. Switching theme restyles the whole app with zero screen-code changes.
- Build every UI piece as a `Nu*` widget from the catalog (C01–C29). Screens only compose catalog widgets. Never hard-code colors, fonts, radii or durations in widgets or screens.
- Layout differences by device only: phone < 600dp, tablet ≥ 600dp, landscape tablet uses NuKeypad.split. Style never changes by device.
- Motion: use the technique listed for the object in rules §3b (T1–T14). Respect MediaQuery.disableAnimationsOf, wrap looping painters in RepaintBoundary, stop tickers off-screen.
- Text must support Vietnamese diacritics. Use tabular figures for all changing numbers.
- Packages allowed: flutter_animate, animations, go_router, confetti, rive, lottie (optional), google_fonts.

HOW TO USE THE IMAGES:
- For a component, crop the board cell given in the task (R#C#). The row/column position wins over the printed ID tag.
- Match shape, color, radius, shadow, decoration and state looks (default/pressed/disabled/selected) exactly. Text in images may be misspelled. Always use the text from the spec, never from the image.
- Images are style targets, not pixel-perfect layouts. Spacing comes from the spec tokens.

DONE MEANS:
- all states implemented; tokens only; EN + VI strings fit;
- golden tests at 390×844 and 1280×800 for the active theme;
- a short note listing any place you deviated from the image and why.
```

---

## Part B — Task prompt (paste per task)

```
TASK: {{Implement | Update | Fix}} {{widget or screen, e.g. NuPrimaryButton / Gameplay screen}}
THEME(S): {{one theme, or "all 8 themes"}}
DEVICES: {{phone | tablet | both}}

VISUAL TARGETS:
- Component board: {{theme}}_board @ {{R#C#}} (cell tagged {{C##}})
  {{image path or URL}}
- Screen sheet (context): {{theme}}_screens_{{device}}_{{lang}}, panel {{1–8}}
  {{image path or URL}}

SPEC:
- component-spec §3 Theme {{letter}}, row {{C##}}
- rules §3b Theme {{letter}}, row(s) {{O#}} and the screen-change row if a route changes

THEME BLOCK:
{{paste the theme block from Part C}}

ACCEPTANCE:
- Matches the board cell for every state shown.
- Motion matches the §3b row: technique, duration, curve.
- No hard-coded style values. Golden tests added.
```

### Example (filled)

```
TASK: Implement NuPrimaryButton
THEME(S): Neon Arcade
DEVICES: both
VISUAL TARGETS:
- Component board: neon_board @ R1C5 (cell tagged C05): top = default, bottom = pressed
  design/refs/neon_board.png
- Screen sheet: neon_screens_phone_en, panel 1 (Home, "INSTANT START")
  design/refs/neon_screens_phone_en.png
SPEC: component-spec §3 Theme B row C05; rules §3b Theme B row O3
THEME BLOCK: (Theme B block below)
ACCEPTANCE: as above
```

---

## Part C — Theme blocks + reference images

Board cell map (same for every theme; 6 columns × 4 rows):

| | C1 | C2 | C3 | C4 | C5 | C6 |
|---|---|---|---|---|---|---|
| **R1** | C01 background + palette | C02·C03 back + title | C04 type scale | C28 icons | C05 primary btn | C06 secondary btns |
| **R2** | C07·C10 link + chips | C11 tabs | C08 mode cards | C08 difficulty cards | C09 panel | C12–C15 controls |
| **R3** | C16 key states | C16 keypad | C17 number display | C18 answer input | C19 HUD | C20 ranks |
| **R4** | C21·C22 players + VS | C23·C24 room code + scan | C25 win | C25 level-up | C26 dialog | C27·C29 toast + divider |

Screen sheet panel order (3×3, 8 screens): 1 Home · 2 Top score · 3 Select Play Mode · 4 Gameplay · 5 Game Over · 6 Combat Mode · 7 Combat duel · 8 You Win.

---

### Theme A — Teal Glow (`teal`) · "glossy candy energy"

```
THEME A – TEAL GLOW
Palette: bg #031B1C→#0C4A42 radial · primary mint #3DF5A8 · energy lime #C6FF3D · gold #FFC83D · combat pink #FF4D8D · text #EFFFF8 / muted #9CC7BC
Fonts: Baloo 2 800 (display/numbers) + Nunito 700/800 (UI); labels UPPERCASE
Shape: radius buttons 24, cards 28, keys 22; solid 8–10px darker bottom edge + inner top highlight; shine streak on CTAs
Signature: lightning-N logo in an orbiting digit ring · floating digits background · glossy mint candy CTA · chunky teal 3D keys · white Baloo number with mint glow in a mint countdown ring · winged gold/blue/mint rank badges with crown · hot-pink combat cards + pink radar · pink winged trophy + gold rays + confetti
Motion feel: glossy candy energy — pulse + shine CTAs, squash keys, pop numbers; screen change SharedAxis (scaled)
```

| Image | File | URL |
|---|---|---|
| Component board | `teal_board.png` | {{URL}} |
| Screens phone EN (master) | `teal_screens_phone_en.png` | {{URL}} |
| Screens tablet 10" EN | `teal_screens_tablet10_en.png` | {{URL}} |
| Screens iPad 13" EN | `teal_screens_ipad13_en.png` | {{URL}} |
| Screens iPhone 6.9" EN | `teal_screens_iphone69_en.png` | {{URL}} |

### Theme B — Neon Arcade (`neon`) · "synthwave power-on"

```
THEME B – NEON ARCADE
Palette: bg #0B0420→#1A0638 · primary cyan #22F0FF · accent magenta #FF2BD6 · gold #FFD447 · text #F4ECFF / muted #B9A6E0
Fonts: Audiowide (display, skew −8°) + Exo 2 600/700 (UI); labels UPPERCASE, letterSpacing 1.5
Shape: radius 14; dark fills with 2px neon tube outline + bloom 12–24; no drop shadows
Signature: chrome wordmark with neon edge · perspective grid floor + retro sunset + scanlines · cyan neon outline CTA (magenta when pressed) · dark keys with cyan outline · chrome digits with cyan glow, segmented neon ring · neon outline trophies (magenta #1) · magenta combat frames · neon trophy over sunset burst
Motion feel: CRT power-on, flicker, glitch; screen change scanline wipe / CRT on-off
```

| Image | File | URL |
|---|---|---|
| Component board | `neon_board.png` | {{URL}} |
| Screens phone EN (master) | `neon_screens_phone_en.png` | {{URL}} |
| Screens tablet 10" EN | `neon_screens_tablet10_en.png` | {{URL}} |
| Screens iPad 13" EN | `neon_screens_ipad13_en.png` | {{URL}} |
| Screens iPhone 6.9" EN | `neon_screens_iphone69_en.png` | {{URL}} |

### Theme C — Clay Toy (`clay`) · "squishy and bouncy"

```
THEME C – CLAY TOY
Palette: bg cream #FFF6E6 + mint blobs #CFF5E1 · primary mint #6ED7A4 · coral #FF8A73 · butter #FFD66B · lilac #B9A3FF · peach #FFC1A1 · text #3B2F2A / muted #8A7A70
Fonts: Fredoka 700 (display) + Fredoka 500/600 (UI); sentence case
Shape: radius 28–36 puffy; soft blurred shadow below + inner light top-left (clay); no hard borders
Signature: puffy clay letters logo · cream background with pastel blobs and tiny clay stars/hearts · mint clay pill CTA · pastel-mint clay keys · squishy clay digits in a pastel donut ring · clay podium + gold clay crown · coral clay combat cards · clay trophy + clay confetti + tiny digit characters with eyes
Motion feel: springs, squash and stretch, elastic pops; screen change OpenContainer from the tapped card
```

| Image | File | URL |
|---|---|---|
| Component board | `clay_board.png` | {{URL}} |
| Screens phone EN (master) | `clay_screens_phone_en.png` | {{URL}} |
| Screens tablet 10" EN | `clay_screens_tablet10_en.png` | {{URL}} |
| Screens iPad 13" EN | `clay_screens_ipad13_en.png` | {{URL}} |
| Screens iPhone 6.9" EN | `clay_screens_iphone69_en.png` | {{URL}} |

### Theme D — Cosmic (`cosmic`) · "calm gravity"

```
THEME D – COSMIC
Palette: bg #070B24→#1B1150 galaxy + violet/teal nebula · primary aurora teal #4FE3D2 · violet #9B7BFF · soft gold #F5D27A · text #EEF0FF / muted #A9AED6
Fonts: Lexend 600 (display) + Lexend 400/500 (UI)
Shape: capsule buttons (radius 999), cards 24; frosted glass (blur 12–14, white 10%) + aurora gradient border teal→violet→gold
Signature: wordmark orbited by star-digits · parallax starfield + nebula · frosted aurora capsule CTA · glass keys with aurora edge · starlight digits inside a planetary ring + constellation lines · planets on orbit lines for ranks · violet glass combat cards + pulsing star signal · golden comet trophy
Motion feel: slow, floaty, orbital; screen change FadeThrough, warp zoom into gameplay
```

| Image | File | URL |
|---|---|---|
| Component board | `cosmic_board.png` | {{URL}} |
| Screens phone EN (master) | `cosmic_screens_phone_en.png` | {{URL}} |
| Screens tablet 10" EN | `cosmic_screens_tablet10_en.png` | {{URL}} |
| Screens iPad 13" EN | `cosmic_screens_ipad13_en.png` | {{URL}} |
| Screens iPhone 6.9" EN | `cosmic_screens_iphone69_en.png` | {{URL}} |

### Theme E — Retro Pixel (`pixel`) · "8-bit, stepped"

```
THEME E – RETRO PIXEL
Palette: bg #0A140F + pixel starfield + dithering · primary lime #8BE04E · orange #FF9A2E · sky #4CC3FF · red #FF4D4D · text #F2FFE9 / muted #8FB38A
Fonts: Press Start 2P (headings/numbers) + Silkscreen (UI); all UPPERCASE; sprites FilterQuality.none
Shape: radius 0 with stepped 4px pixel corners; 2px black outline + 2px bevels; hard 4px offset shadow; no gradients/glows
Signature: blocky pixel logo + pixel mascot catching a digit · pixel starfield · lime pixel CTA with blinking ▶ · beveled pixel keys · blocky pixel digits + segmented block countdown · pixel high-score table + pixel medals · 1P orange vs 2P sky panels · pixel trophy + sparkle sprites
Motion feel: stepped (StepCurve, ~12 fps), no easing; screen change pixel dissolve / iris wipe
```

| Image | File | URL |
|---|---|---|
| Component board | `pixel_board.png` | {{URL}} |
| Screens phone EN (master) | `pixel_screens_phone_en.png` | {{URL}} |
| Screens tablet 10" EN | `pixel_screens_tablet10_en.png` | {{URL}} |
| Screens iPad 13" EN | `pixel_screens_ipad13_en.png` | {{URL}} |
| Screens iPhone 6.9" EN | `pixel_screens_iphone69_en.png` | {{URL}} |

### Theme F — Bold Swiss (`swiss`) · "kinetic typography"

```
THEME F – BOLD SWISS
Palette: bg alternates #111111 (Home, Mode, Combat, Gameplay, Duel) and #F4F1EA (Top score, Game Over, Win) · primary signal yellow #FFE14D · combat orange #FF5A1F · text #111 on light / #F4F1EA on dark
Fonts: Inter Tight 800 (display, letterSpacing −2) + Inter 500/700 (UI)
Shape: radius 16 (keys 14); flat, no gradients, no shadows; 1px rules
Signature: huge tight-kerned wordmark · thin grid rules · flat yellow full-width CTA · flat keys (outline on dark, solid on light) · giant numerals with orange offset duplicate (misregistration) + thick shrinking bar · giant 1/2/3 ranking with separate score column (never merge rank and score) · orange combat blocks · flat trophy + giant score
Motion feel: hard slides, easeOutExpo, color-panel wipes
```

| Image | File | URL |
|---|---|---|
| Component board | `swiss_board.png` | {{URL}} |
| Screens phone EN (master) | `swiss_screens_phone_en.png` | {{URL}} |
| Screens tablet 10" EN | `swiss_screens_tablet10_en.png` | {{URL}} |
| Screens iPad 13" EN | `swiss_screens_ipad13_en.png` | {{URL}} |
| Screens iPhone 6.9" EN | `swiss_screens_iphone69_en.png` | {{URL}} |

### Theme G — Doodle Notebook (`doodle`) · "drawn live with a pen"

```
THEME G – DOODLE NOTEBOOK
Palette: paper #FBF8F0 + blue grid #D6E4F5 + red margin #F28B82 · ink #1F2A44 · primary ballpoint blue #2F6BFF · highlighter #FFD43B · red pen #FF6B6B · green check #3CCB7F · pencil grey #6B7690
Fonts: Gochi Hand (display/numbers) + Patrick Hand (UI); sentence case
Shape: hand-drawn wobbly 2px ink outlines (seeded jitter CustomPainter), ~16 radius; offset 3px ink shadow line; no gradients
Signature: hand-lettered logo + lightning doodle + underline scribble · notebook paper with spiral holes · highlighter-yellow CTA · hand-drawn square keys · handwritten blue digits in a pencil loop countdown · doodled medals with star scribbles · red-pen combat boxes + doodled lightning VS · doodled trophy + gold sticker star + confetti scribbles
Motion feel: path draw-on, line boil, stamps; screen change page flip, crumple on fail
```

| Image | File | URL |
|---|---|---|
| Component board | `doodle_board.png` | {{URL}} |
| Screens phone EN (master) | `doodle_screens_phone_en.png` | {{URL}} |
| Screens tablet 10" EN | `doodle_screens_tablet10_en.png` | {{URL}} |
| Screens iPad 13" EN | `doodle_screens_ipad13_en.png` | {{URL}} |
| Screens iPhone 6.9" EN | `doodle_screens_iphone69_en.png` | {{URL}} |

### Theme H — Holo HUD (`holo`) · "system boot, lock-on"

```
THEME H – HOLO HUD
Palette: bg #020814→#061A2E + hex grid + scan line · primary holo cyan #29E6FF · white #FFFFFF · amber #FFB020 · alert red #FF3B5C · white-gold #FFE9A8 · text #DFF9FF / muted #6FA6B8
Fonts: Orbitron 700 (display/numbers) + Rajdhani 600 (UI); labels UPPERCASE, letterSpacing 2
Shape: BeveledRectangleBorder (8px chamfer); transparent panels with 1px cyan border + bracket corner marks + cyan glow 8–16
Signature: wordmark inside a targeting reticle · hex grid + scan line + data ticks · chamfered cyan holo CTA · chamfered dark keys with bracket corners · Orbitron digits in a 36-segment circular gauge · radar chevron ranks, white-gold #1 · amber/red combat panels + lock-on reticles around VS · projected hologram trophy with light beams
Motion feel: boot-up line expand, decode/scramble numbers, lock-on snaps; screen change panel boot / power-down
```

| Image | File | URL |
|---|---|---|
| Component board | `holo_board.png` | {{URL}} |
| Screens phone EN (master) | `holo_screens_phone_en.png` | {{URL}} |
| Screens tablet 10" EN | `holo_screens_tablet10_en.png` | {{URL}} |
| Screens iPad 13" EN | `holo_screens_ipad13_en.png` | {{URL}} |
| Screens iPhone 6.9" EN | `holo_screens_iphone69_en.png` | {{URL}} |

---

## Part D — Visual match loop (test until ≥ 95% match)

Paste this as one task when the screens for a theme are built. The agent renders every screen of the app, compares it with the matching panel of the reference screen sheet (`<theme>_screens_<device>_<lang>.png`, the 3×3 "merged" image of 8 screens), fixes the code, and repeats until each screen scores ≥ 95% or a stop rule triggers.

```
TASK: Visual match loop — make the app's screens match the reference sheets.
THEME(S): {{teal | neon | clay | cosmic | pixel | swiss | doodle | holo | all}}
DEVICES: {{phone, tablet10, ipad13, iphone69}}   LANG: {{en | vi | both}}
TARGET: every screen scores ≥ 0.95 on the composite score below.

REFERENCES
- Sheets: design/refs/<theme>_screens_<device>_<lang>.png
  (3×3 grid with light-grey gaps; panels 1–8, panel 9 is empty)
- Panel order: 1 Home · 2 Top score · 3 Select Play Mode · 4 Gameplay ·
  5 Game Over · 6 Combat Mode · 7 Combat duel · 8 You Win
- Component board for fixes: design/refs/<theme>_board.png (cell map in Part C)
- Spec + rules: design/nucatch-component-spec.md, design/nucatch-design-consistency-rules.md

STEP 1 — Build the tooling once (commit it)
a) tool/vr/crop_refs.py
   - Load each sheet.
   - Find the grid automatically: rows/columns whose pixels are mostly the
     light-grey gap colour (±12 RGB of the most common border colour) are
     separators; the 3×3 boxes between them are the panels.
   - Save panels 1–8 to build/vr/ref/<theme>_<device>_<lang>_p<n>.png.
   - Print each panel size; fail loudly if the grid is not exactly 3×3.
b) test/vr/render_screens_test.dart (flutter test, no device needed)
   - For each theme/device/lang/panel, pump the real screen widget inside
     MaterialApp(theme: NuTheme for <theme>, locale: <lang>) at the logical
     size below, with DemoData from rules R7 (scores 980/915/870,
     Level 3-1, Score 60, number 34, final 145, answer 478, duel 6–4).
   - Logical sizes:
     · phone 390×844
     · tablet10 1280×800
     · ipad13 1032×1376
     · iphone69 440×956
   - Freeze motion: MediaQuery(disableAnimations: true), fixed particle
     seed, settle with tester.pumpAndSettle() then capture the final frame.
   - Load real fonts (bundle the .ttf files; load them with FontLoader in
     flutter_test_config.dart) so text does not render as boxes.
   - Wrap in RepaintBoundary, toImage(pixelRatio: 2), save PNG to
     build/vr/app/<theme>_<device>_<lang>_p<n>.png.
c) tool/vr/compare.py (python: pillow, numpy, scikit-image, opencv-python)
   - Resize the app render to the reference panel size.
   - Normalise both: downscale to 360 px on the long side, Gaussian blur σ=1.5
     (we judge the look, not anti-aliasing or exact glyphs).
   - Mask: mask out text boxes (detect with OCR, e.g. easyocr or pytesseract,
     on the reference). AI references often misspell text, so text is
     checked by spec, not by pixels.
   - Scores (each 0–1):
     · S_struct = SSIM on luminance (skimage structural_similarity, masked)
     · S_color  = 1 − mean ΔE2000 / 25 between the two images in Lab,
                  clamped 0–1 (palette / fill / glow match)
     · S_layout = IoU of Canny edge maps dilated 5 px (shapes and positions)
   - Composite = 0.5·S_struct + 0.3·S_color + 0.2·S_layout
   - Write build/vr/report.md (table: theme, device, lang, panel, the 3
     scores, composite, PASS/FAIL) and a diff heat-map per panel at
     build/vr/diff/<…>_p<n>.png (red = largest difference).

STEP 2 — Loop
repeat:
  1. python tool/vr/crop_refs.py   (only first time / when refs change)
  2. flutter test test/vr/render_screens_test.dart
  3. python tool/vr/compare.py
  4. For every FAIL panel, open its diff heat-map and the reference panel,
     list the top 3 differences, and fix them in this order:
     a) colours/tokens    b) layout/sizes/spacing
     c) shapes/radii/borders/shadows    d) decorations/background motif
     e) icons/illustrations
     Fix by changing NuTheme tokens or the Nu* widget (never by hacking a
     single screen), so the fix carries to every device.
  5. Log one line per fix in build/vr/changelog.md: panel, change, score
     before→after.
until all panels ≥ 0.95 OR a stop rule triggers.

STOP RULES (do not loop forever)
- Max 10 iterations per panel.
- Plateau: if a panel improves < 0.005 over 3 iterations, stop that panel.
- Never break the rules to score higher:
  · no hard-coded colours/sizes in screens
  · no copying the reference image into the app as a background
  · keep spec text, not the image's misspelled text
  · keep accessibility and touch targets
- Never edit the reference images or the scoring weights to pass.

ALSO REQUIRED (pass/fail, not scored)
- Text on every panel matches the spec strings (EN or VI) exactly.
- Same component looks identical across devices (rule R5): compare the
  same component's crop between phone and tablet renders.
- Existing golden tests still pass.

OUTPUT WHEN DONE
- build/vr/report.md with final scores, plus the diff images.
- A short summary:
  · panels passed / total
  · panels stopped below 0.95, each with its score, the remaining
    differences and why they can't be closed (e.g. AI artwork, an
    illustration that needs a real asset, a font not available)
  · assets needed from the designer
```

**Notes for you (not part of the prompt):**
- The references are AI images, so some panels can't reach a literal 95% pixel match: misspelled text, illustration details, glow noise. The score therefore blurs the images, masks out text and measures structure, colour and layout. 95% on that composite means it matches by eye. The stop rules make the agent report what's left instead of looping forever.
- Run one theme first, the one you'll ship, before running `all`, because each iteration re-renders 8 panels × 4 devices.
- For Teal Glow, use the root `teal_*` files. The `alternates/` folder holds other versions.

---

## Picking which Flow version to export (2 versions per run)

- **Board:** the version whose 24 cells follow the R/C map above with no merged or missing cells.
- **Screens:** the version closest to the master's signature motifs (rules R9 checklist).
- **Teal Glow phone master:** the English version (one Teal sheet is Vietnamese).
- **Bold Swiss phone master:** its ranking merges rank and score; rely on the board's R3C6 instead.