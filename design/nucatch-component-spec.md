# nuCatch — Component Spec for Coding Agents

Companion to `nucatch-design-consistency-rules.md`:
- Colors, fonts and Theme Locks → rules doc §3
- Motion → rules doc §3b
- This doc → *what every object looks like and how to build it*, per theme

**How to use (agents):**
1. Build each component **once** as a themed widget (`Nu*`) in the catalog below. Read every value from `NuTheme` / `NuMotion` (`Theme.of(context).extension<…>()`). No colors, fonts, radii or durations in screen code.
2. Each theme = one `NuTheme` + `NuMotion` instance filled from §3 of this doc. Switching theme must restyle the whole app with zero screen-code changes.
3. Screens are composed only from catalog components. If a screen needs something not listed, add it to the catalog first (with all 8 themes), then use it.
4. Device differences are layout only (rules R5, R11). Breakpoints:
   - phone < 600dp
   - tablet ≥ 600dp
   - landscape tablet → split keypad (`NuKeypad.split`)

---

## 1. Shared foundations (all themes)

| Token | Value |
|---|---|
| Spacing scale | 4 · 8 · 12 · 16 · 24 · 32 · 48 |
| Screen gutter | 16 (phone) · 24 (tablet) · 32 (iPad 13") |
| Max content width | 560 portrait tablet, centered; landscape uses 2 columns |
| Min touch target | 44×44 (keys 64×64 phone, 76×76 tablet) |
| Icon size | 20 (inline) · 24 (buttons) · 32 (card icon tiles) |
| Type scale (size / line-height) | Display 72/80 (tablet 96/104) · H1 28/34 · H2 20/26 · Body 15/22 · Label 16/20 · Caption 12/16 |
| Number font features | `FontFeature.tabularFigures()` everywhere numbers change |
| Text | must support Vietnamese diacritics. Test strings: "Chế độ đối kháng", "Điểm số", "Bắt đầu nhanh" |

**Universal component states:**

| State | Definition |
|---|---|
| default | resting look |
| pressed | the "press" look in the theme table |
| disabled | 40% opacity, no glow, no haptic |
| selected | the "selected" look in the theme table |
| focus | 2px focus ring in theme `primary` with 2px offset (keyboard / TV) |

---

## 2. Component catalog (shared anatomy; theme tables fill in the look)

| ID | Widget | Anatomy and props | Sizes | Used on |
|---|---|---|---|---|
| C01 | `NuBackground` | gradient/fill layer + motif layer (painter) + ambient layer (motion O1) | full screen | all |
| C02 | `NuBackButton` | icon-only button, `aria` label "Back" | 44×44 | all sub-screens |
| C03 | `NuScreenTitle` | H1 text, optional decoration | — | all sub-screens |
| C04 | `NuText` styles | display / h1 / h2 / body / label / caption / muted | §1 scale | all |
| C05 | `NuPrimaryButton` | optional leading icon + Label text; `onPressed`; `pulse: bool` | h 64 phone / 72 tablet, full width | Instant Start, Play Again, Next Level, Ready |
| C06 | `NuSecondaryButton` | icon + label | h 52 | Start / Top score / Settings / About / Exit |
| C07 | `NuLinkButton` | small icon + caption-size label | h 36 | "Difficulty Setting", "Main Menu", "Check for Updates" |
| C08 | `NuChoiceCard` | icon tile (56) + H2 title + Body description + chevron; `variant`: solo, combat, easy, medium, hard, extreme, pickRight, createRoom, joinRoom | min h 96 | Select Mode, Difficulty, Combat Mode |
| C09 | `NuPanel` | section container: header row (icon + Label) + child | radius per theme | Settings, About, Game Over card |
| C10 | `NuChip` | optional icon + Caption text; `tone`: neutral, primary, gold, danger | h 28 | Best score, streak, LAST PLAYED, "5s", "Your turn" |
| C11 | `NuSegmentedTabs` | 2–3 segments, one selected | h 44 | In a day / In a week / All time; Host / Join |
| C12 | `NuToggle` | switch | 52×32 | Vibrate, Show only my scores |
| C13 | `NuSlider` | track + thumb + value badge | h 44 | Font size, Volume, Top score count |
| C14 | `NuTextField` | single line + placeholder | h 48 | Player name |
| C15 | `NuDropdown` | field + menu | h 48 | Language |
| C16 | `NuKey` / `NuKeypad` | key: digit or icon (shuffle, pause, delete, submit). Keypad: 3×4 grid, or `split` = two 2-column clusters at the edges | key 64 phone / 76 tablet, gap 12 | Gameplay, Duel |
| C17 | `NuNumberDisplay` | big Display number + countdown indicator; `phase`: flash, hold, hide | ~240 box phone | Gameplay (memorize) |
| C18 | `NuAnswerInput` | typed digits + cursor; `status`: idle, correct, wrong | h 110 | Gameplay (recall), Duel |
| C19 | `NuHud` | level label, score label, `NuProgressBar`, `NuStars(n of 3)`, `NuHearts(n of 3)` | top bar | Gameplay, Duel |
| C20 | `NuRankBadge` / `NuRankRow` / `NuPodium` | badge(rank 1–3 special, 4+ plain); row: rank, name, mode chip, date, score | row h 58 | Top score |
| C21 | `NuPlayerPanel` | name, level, score, stars, "Your turn" chip; `active: bool`; side: you / opponent | half width | Duel |
| C22 | `NuVsMark` | "VS" mark between panels | 56 | Duel |
| C23 | `NuRoomCodeTile` | one digit tile | 58×72 | Host / Join room |
| C24 | `NuScanIndicator` | searching / advertising animation + status Caption | 240 | Host / Join room |
| C25 | `NuReward` | hero visual (trophy / stars) + confetti layer; `kind`: levelUp, win | 200–260 | Level up, You Win, Game Over (small) |
| C26 | `NuDialog` | scrim + panel + title + body + actions | max w 420 | Pause, Exit confirm, Level-up overlay |
| C27 | `NuToast` | one-line status message | h 44, bottom | "Advertising room! Waiting for opponent…" |
| C28 | Icon set | one style per theme (see table) | 20/24/32 | all |
| C29 | `NuDivider` | separator | 1px | lists, settings |

**Width behavior note** (rule R15): `NuPrimaryButton`, `NuSecondaryButton`, `NuLinkButton`, `NuChoiceCard`, and `NuChip` are designed to self-expand to fill the full bounded width of their parent `Column`. When two or more of these widgets are stacked vertically in the same column, they must share one consistent width (either let them all self-expand unconstrained, or apply the same width cap to all of them together). Never cap only one sibling to a narrower width while leaving others unconstrained.

---

## 3. Per-theme component looks

Notation: colors refer to theme tokens in rules §3 (e.g. `primary`, `danger`). "BD" = `BoxDecoration`. Fonts: D = display font, U = UI font.

### Theme A — Teal Glow

| ID | Look and build notes |
|---|---|
| Fonts | D Baloo 2 800 · U Nunito 700/800 · Label UPPERCASE letterSpacing 1 |
| C01 | `RadialGradient` (center top, `#0C4A42`→`#062A2A`→`#031B1C`); motif = faint mint digits 15–30% opacity |
| C02 | 44 square, radius 14, white 8% fill, 1px mint 20% border, chevron icon |
| C03 | H1 Baloo 800, white; a mint accent word allowed ("Choose your **arena**") |
| C05 | Mint vertical gradient `#5CFFBA`→`#22D18A`, radius 24, text `#04201F` Baloo 800 22 UPPER. Thick bottom edge: `BoxShadow(offset (0,10), color #0E7A52, blur 0)`. Inner top highlight: white 35% 2px line. Shine streak overlay (`ShaderMask`). Pressed: offset 6, edge shrinks to 4 |
| C06 | White 6% glass, 1px mint 20% border, radius 20, bottom edge `BoxShadow(0,6) black 35%`, colored icon + Nunito 800 16 |
| C07 | Pill, radius 999, white 7% fill, mint 22% border, Caption italic |
| C08 | Radius 24–30, glossy gradient per variant: solo mint, combat pink `#FF7AA8→#C81E5B`, easy green, medium orange, hard red, extreme violet, pickRight sky. Bottom edge shadow 8–12px darker shade. Icon tile 56, radius 18, white 25%. Dark text on light variants. Large faded index number ("01") allowed |
| C09 | White 6% fill, mint 18% border, radius 28, padding 16 |
| C10 | Pill, tone color at 14% fill + 40% border + tone text (gold `#FFC83D`, pink `#FF8FB4`) |
| C11 | Track white 7% radius 18; selected = mint fill, dark text, bottom edge 4px `#0E7A52` |
| C12 | Track mint when on, white 15% when off; thumb white with soft shadow |
| C13 | Track white 10% 6px; active mint→lime gradient; thumb white 20 with mint glow; value badge = dark pill |
| C14/C15 | White 8% fill, radius 16, 1px mint 20% border, placeholder `#7FA79D` |
| C16 | 64 square, radius 22, gradient `#2C9C7A→#1A7A5D`, bottom edge `BoxShadow(0,7) #0C4A38`, inner top highlight, Baloo 800 30 white. Submit key lime `#C6FF3D→#7FD61A`. Delete/shuffle/pause darker teal |
| C17 | Number Baloo 800 72 white, `shadows: [mint 24 blur, #0B5E43 offset 6]`; countdown = 14px mint ring (`CustomPainter` arc, round caps) on a dark disc + rotating faint rays |
| C18 | Box radius 28, dark 70% fill, mint 25% border, blinking mint 4px cursor. Correct: mint 20% fill + mint border + lime digits. Wrong: pink 18% fill + pink border + struck-through digits |
| C19 | Level/Score in glass pills (Label + lime/mint value); progress 10px pill mint→lime with glow; stars gold filled / white 18% empty; hearts pink `#FF4D8D` |
| C20 | Ranks 1–3: winged circular badges (gold / blue / mint) with numeral, crown on #1; 4+: glossy rounded square badge. Row: white 5% radius 18; "You" row mint 12% + mint border glow |
| C21 | You = mint glass panel, opponent = pink glass panel, radius 16; active = 2px light border + glow; "Your turn" lime chip with bolt icon |
| C22 | Jagged lightning bolt in gold/pink behind "VS" Baloo 800 |
| C23 | 58×72, radius 18, dark plum fill, pink 50% border, bottom edge `#4A0D22`, white Baloo 40 |
| C24 | Pink radar: concentric rings + `SweepGradient` sweep + gold/mint blips around a pink Bluetooth tile |
| C25 | Pink winged trophy badge, gold rays, confetti (mint/gold/pink/sky); level-up = 3 gold stars, middle larger |
| C26 | Scrim black 60%; panel = C09 at radius 28; actions use C05/C06 |
| C27 | Mint 90% bar, dark text, top radius 12 |
| C28 | Rounded filled icons (Material Symbols Rounded, filled), 2.2 stroke equivalent |
| C29 | White 8% 1px |

### Theme B — Neon Arcade

| ID | Look and build notes |
|---|---|
| Fonts | D Audiowide (italic feel via `Transform` skew −8°) · U Exo 2 600/700 · Label UPPERCASE letterSpacing 1.5 |
| C01 | Linear `#1A0638`→`#0B0420`; lower 40% = perspective grid (`CustomPainter`, magenta and cyan lines 1px with glow); retro sunset semicircle with horizontal band cut-outs; scanline shader 6% |
| C02 | 44, radius 12, transparent, 2px cyan outline + cyan bloom (`BoxShadow` blur 12 cyan 60%) |
| C03 | H1 Audiowide italic, white core + cyan outer glow (2 text shadows) |
| C05 | Transparent dark `#0B0420` 60% fill, 2px cyan outline radius 14, bloom 16–24; label cyan Exo 2 700 UPPER with glow. Pressed: outline → magenta, fill magenta 15% |
| C06 | Same as C05 but h 52, outline 1.5px, bloom 10 |
| C07 | Text-only cyan Caption with underline glow |
| C08 | Dark fill, 2px neon outline (solo cyan, combat magenta, easy green `#39FF88`, medium orange `#FFA22B`, hard red `#FF3355`, extreme violet `#B04BFF`, pickRight cyan). Icon inside a neon circle outline. Title glows in the variant color |
| C09 | Dark 70% fill, 1px violet `#B9A6E0` 40% border, radius 14 |
| C10 | Outline pill 1px in tone color + tone glow; text same color |
| C11 | Outline track; selected = filled magenta with glow, white text |
| C12 | Outline pill; on = cyan fill glow thumb |
| C13 | Thin cyan line + glowing dot thumb + magenta value |
| C14/C15 | Dark fill, cyan 1px bottom border only (arcade input), Exo 2 |
| C16 | 64, radius 12, `#140A2E` fill, 2px cyan outline + soft bloom, Audiowide 28 white. Pressed: magenta outline. Submit = magenta key |
| C17 | Chrome digits: `ShaderMask` `LinearGradient(white→#C9D6FF→#7A86B8→white)` + cyan glow; countdown = segmented neon arc |
| C18 | Dark box, cyan outline. Correct: cyan fill flash. Wrong: magenta outline + RGB-split jitter |
| C19 | Level/Score small caps cyan; progress = neon tube (cyan→magenta); stars as neon outline stars; hearts neon pink outline-filled |
| C20 | Neon outline trophies (1 magenta, 2 cyan, 3 green); rows dark with 1px neon left accent |
| C21 | You = cyan frame, opponent = magenta frame; active = brighter + double outline |
| C22 | "VS" chrome italic with magenta lightning strobe |
| C23 | Dark tile, cyan outline, chrome digit |
| C24 | Neon radar arcs (cyan) on the grid floor |
| C25 | Neon outline trophy over a sunset burst; line-shaped confetti |
| C26 | Dark panel with double neon outline |
| C27 | Black bar, cyan text, blinking cursor |
| C28 | Outline (stroke) icons 2px, colored with glow (Material Symbols Outlined) |
| C29 | Magenta 30% 1px with glow |

### Theme C — Clay Toy

| ID | Look and build notes |
|---|---|
| Fonts | D Fredoka 700 · U Fredoka 500/600 · Label sentence case |
| C01 | `#FFF6E6` cream + 3–4 soft blobs (mint `#CFF5E1`, peach, lilac) blurred 40; tiny clay stars/hearts |
| C02 | 48 circle, cream clay: fill `#FFEFD6`, outer shadow (0,6) blur 12 brown 15%, inner highlight top-left (white 60% radial) |
| C03 | H1 Fredoka 700 `#3B2F2A` |
| C05 | Puffy mint clay pill radius 32: fill `#6ED7A4`, darker rim `#4FB487` via `Border` 2px, soft drop shadow (0,8) blur 16 `#4FB487` 35%, inner top-left highlight (radial white 45%), text white Fredoka 700 with dark-brown 1px shadow. Pressed = squash (rules O3) |
| C06 | Pastel clay pills: coral, butter, lilac, peach, same construction, h 52 |
| C07 | Small cream clay pill with brown text |
| C08 | Big puffy clay card radius 32 in variant pastel (solo mint, combat coral `#FF8A73`, easy mint, medium butter `#FFD66B`, hard coral, extreme lilac `#B9A3FF`, pickRight sky `#9AD7FF`); icon tile = round clay bubble; text `#3B2F2A` |
| C09 | Cream clay slab radius 28, soft shadow, no border |
| C10 | Tiny clay pill in tone pastel |
| C11 | Clay track; selected = raised mint clay segment |
| C12 | Clay pill track; thumb = round clay ball |
| C13 | Clay groove track + clay ball thumb + clay value bubble |
| C14/C15 | Inset clay field (inner shadow: dark bottom-right, light top-left) |
| C16 | 64 rounded clay tile radius 22, pastel mint `#BFEFD8`, soft shadow, Fredoka 700 30 `#3B2F2A`. Submit = coral clay |
| C17 | Squishy clay digits (Fredoka 700 + inner shading via gradient `ShaderMask` mint→darker), countdown = pastel donut ring deflating |
| C18 | Inset clay box. Correct: mint glow + characters cheer. Wrong: coral tint + wobble |
| C19 | Clay pills for Level/Score; progress = clay groove with mint fill; stars = clay stars; hearts = coral clay hearts |
| C20 | Clay podium blocks (gold `#FFD66B`, silver lilac, bronze peach) with numerals; gold clay crown on #1; rows = cream clay strips; "You" row mint |
| C21 | You = mint clay panel, opponent = coral clay panel; active = raised + brighter |
| C22 | "VS" chunky clay letters with a small clay lightning |
| C23 | Butter clay tile with brown digit |
| C24 | Bouncing clay dots + clay signal arcs |
| C25 | Clay trophy, clay confetti, tiny digit characters with eyes (Rive) |
| C26 | Cream clay slab, radius 32, soft big shadow, scrim cream 50% |
| C27 | Mint clay bubble at the bottom |
| C28 | Rounded filled icons, chubby, brown or white on clay |
| C29 | Dotted brown 15% |

### Theme D — Cosmic

| ID | Look and build notes |
|---|---|
| Fonts | D Lexend 600 · U Lexend 400/500 · Label sentence case, letterSpacing 0.3 |
| C01 | Linear `#070B24`→`#1B1150` + nebula clouds (violet/teal blurred ellipses 30%) + 3-layer starfield painter |
| C02 | 44 circle, frosted glass (`BackdropFilter` blur 12, white 10%), 1px aurora gradient border |
| C03 | H1 Lexend 600, white; optional faint star sparkle at the title end |
| C05 | Frosted glass capsule (radius 999, white 10% + blur 14) with 1.5px aurora border (`SweepGradient` teal `#4FE3D2` → violet `#9B7BFF` → gold `#F5D27A`), outer glow teal 30%; label white Lexend 600 |
| C06 | Same glass capsule, thinner border, h 52 |
| C07 | Text link teal with a small sparkle icon |
| C08 | Frosted glass card radius 24 + aurora border; icon = small planet / orb illustration per variant (solo teal planet, combat violet ringed planet, difficulty = moons of growing size) |
| C09 | Frosted glass panel radius 24, 1px white 12% border |
| C10 | Glass pill + tiny star icon; tone tints: gold, teal, violet |
| C11 | Glass track; selected = aurora gradient fill, dark text |
| C12 | Glass track; thumb = glowing star orb |
| C13 | Thin line with constellation dots; thumb = star |
| C14/C15 | Glass field with aurora underline on focus |
| C16 | 64 frosted glass tile radius 18, thin aurora edge, Lexend 600 28 white. Pressed = star brighten |
| C17 | Star-bright white digits (Lexend 600) with teal glow, inside a planetary ring (tilted ellipse painter); constellation dots and lines around |
| C18 | Glass box. Correct: supernova glow. Wrong: dim + drift |
| C19 | Level/Score as glass pills; progress = thin line with a comet head; stars = 4-point sparkles; hearts = violet glowing orbs |
| C20 | Ranks 1–3 = planets on orbit lines (gold, teal, violet); rows = glass strips with tiny planet icon |
| C21 | Glass panels, you = teal edge, opponent = violet edge; active = glow + shooting-star accent |
| C22 | "VS" with a small star burst |
| C23 | Glass tile, star-white digit |
| C24 | Pulsing star signal rings |
| C25 | Golden comet trophy + star dust |
| C26 | Glass panel with aurora border over blurred background |
| C27 | Glass bar, teal text |
| C28 | Thin outline icons 1.5px, white 85% (Lucide-like) |
| C29 | White 10% with faint star dots |

### Theme E — Retro Pixel

| ID | Look and build notes |
|---|---|
| Fonts | D Press Start 2P · U Silkscreen · all UPPERCASE · **disable text antialias look**: render at integer scale, `FilterQuality.none` for sprites |
| C01 | `#0A140F` + pixel starfield (2×2 squares) + dithered band at the bottom (checkerboard painter) |
| C02 | 44 square, stepped corners (4px notches), 2px black outline, lime fill, black arrow pixel icon |
| C03 | H1 Press Start 2P 18–20, lime `#8BE04E`, 2px black drop shadow (offset 2,2, no blur) |
| C05 | Stepped-corner rectangle (custom `ShapeBorder` with 4px notches), lime fill, 2px black outline, 2px top/left light bevel, 2px bottom/right dark bevel, hard shadow (4,4) black. Label Press Start 2P 14 black + blinking ▶. Pressed = translate (4,4), shadow 0 |
| C06 | Same shape; colors cycle lime / orange `#FF9A2E` / sky `#4CC3FF` / red `#FF4D4D` |
| C07 | Text only, pixel underline |
| C08 | Pixel panel (stepped corners, bevel) in variant color; pixel-art icon 32×32; solo "1P", combat "2P" badge |
| C09 | Dark pixel panel `#132619`, 2px lime outline |
| C10 | Small pixel tag, 1px outline |
| C11 | Pixel buttons row; selected = lime fill, others dark |
| C12 | 2-state pixel switch (ON/OFF text) |
| C13 | Segmented pixel bar (10 blocks) |
| C14/C15 | Black field, lime pixel border, blinking block cursor |
| C16 | 64 pixel key with bevel, lime fill (submit), dark `#1F3A26` fill for digits with lime digit text |
| C17 | Big blocky digits (Press Start 2P 56), lime with black outline; countdown = segmented block bar |
| C18 | Black box, lime border. Correct: coin sparkle sprite. Wrong: red flash frames |
| C19 | Pixel text Level/Score; progress = block bar; stars = pixel stars; hearts = pixel hearts (8×8 scaled ×4) |
| C20 | Terminal-style high-score table; pixel medals for 1–3 |
| C21 | 1P orange panel vs 2P sky panel, pixel borders; active = blinking border |
| C22 | "VS" pixel text with pixel lightning |
| C23 | Pixel tile with blocky digit |
| C24 | "SEARCHING" + blinking dots, pixel radar rings |
| C25 | Pixel trophy + sparkle sprites + square confetti |
| C26 | Pixel window with title bar (classic RPG dialog box) |
| C27 | Black bar, lime pixel text |
| C28 | Pixel-art icons 16×16 scaled ×2 (`FilterQuality.none`) |
| C29 | Dashed pixel line 2px |

### Theme F — Bold Swiss

| ID | Look and build notes |
|---|---|
| Fonts | D Inter Tight 800 (letterSpacing −2 on Display) · U Inter 500/700 · Label sentence case |
| C01 | Flat fill alternating per screen (dark `#111111`: Home, Mode, Combat, Gameplay, Duel; light `#F4F1EA`: Top score, Game Over, Win) + 1px grid rules 8% |
| C02 | 44 square, radius 12, 1.5px outline in text color, arrow icon |
| C03 | H1 Inter Tight 800 32 (bigger than other themes), tight kerning |
| C05 | Flat full-width bar radius 16, yellow `#FFE14D`, black Inter 700 text, no shadow. Pressed = black fill, yellow text (wipe) |
| C06 | Flat outline bar 1.5px in text color, radius 16 |
| C07 | Underlined Inter 500 |
| C08 | Flat block, radius 16; solo = yellow, combat = orange `#FF5A1F`; difficulty = numbered blocks "01–05" with a giant faded number; no gradients |
| C09 | Flat block with 1px rule top and bottom, no fill change |
| C10 | Flat rectangle tag radius 6, yellow or black |
| C11 | Text tabs with a thick 3px yellow underline on the selected one |
| C12 | Flat track, square-ish thumb |
| C13 | Thick 6px bar, yellow fill, numeric value at the end in Inter Tight |
| C14/C15 | Bottom border only 1.5px |
| C16 | 64 flat rounded rect radius 14: dark theme = outline white 1.5px, white digit; light theme = black fill, white digit. Submit = yellow |
| C17 | Giant Inter Tight 800 (120 phone) with an offset duplicate layer (+4,+4) in orange at 70% (misregistration); countdown = thick shrinking bar under it |
| C18 | Giant digits, no box. Correct: background flips yellow for one beat. Wrong: duplicate layer jitters |
| C19 | Level/Score as small caps labels + big numerals; progress = 6px solid bar; stars = filled squares ■■□; hearts = solid circles |
| C20 | Giant 1 / 2 / 3 numerals (rank) with separate score column, thin rules between rows. **Rank and score must never merge** (fixes the master's "2 915" issue) |
| C21 | Flat blocks: you = yellow, opponent = black; active = orange left bar 8px |
| C22 | "VS" Inter Tight 800 italic, orange |
| C23 | Black tile, white giant digit |
| C24 | Thick looping progress bar + "Searching" label |
| C25 | Big flat trophy glyph + giant score; no confetti (use 3 flat yellow bars sliding in) |
| C26 | Flat panel, hard edges, scrim 80% |
| C27 | Full-width black bar with yellow text |
| C28 | Solid geometric icons (Phosphor Bold style) |
| C29 | 1px rule in text color 15% |

### Theme G — Doodle Notebook

| ID | Look and build notes |
|---|---|
| Fonts | D Gochi Hand · U Patrick Hand · sentence case · ink color `#1F2A44` |
| C01 | `#FBF8F0` paper + light-blue grid (`#D6E4F5`, 8px) + red margin line `#F28B82` at x=28 + spiral holes on the left edge (painter); paper texture noise 3% |
| C02 | Hand-drawn circle (wobbly path) with a doodled ← arrow |
| C03 | H1 Gochi Hand 30 ink blue `#2F6BFF` + scribbled underline |
| C05 | Wobbly rounded-rect ink outline 2px `#1F2A44` (`CustomPainter` with seeded jitter) + highlighter fill `#FFD43B` (slightly offset, rough edges); text Patrick Hand 20 ink. Offset ink "shadow" line (3,3) |
| C06 | Same outline, paper fill, small doodle icon left; text ink |
| C07 | Underlined handwriting link, blue |
| C08 | Hand-drawn box with tape strip at the top corner; variant via pen color fill tint 15% (solo blue, combat red `#FF6B6B`, easy green `#3CCB7F`, medium yellow, hard red, extreme purple ink, pickRight blue); doodle icon in a circle |
| C09 | Hand-drawn box, paper fill, header with highlighter underline |
| C10 | Small hand-drawn oval tag |
| C11 | Hand-drawn tabs; selected = highlighter fill |
| C12 | Doodled pill switch; on = green check fill |
| C13 | Hand-drawn line with a scribbled knob |
| C14/C15 | Dashed handwriting baseline, placeholder in pencil grey `#6B7690` |
| C16 | 64 hand-drawn square (wobble), paper fill, Gochi Hand 30 ink. Submit = green check box. Pressed = hatch scribble inside |
| C17 | Handwritten blue-ink digits (Gochi Hand 72 `#2F6BFF`) circled by a pencil loop (countdown erases it) |
| C18 | Ruled line with handwriting. Correct: green check drawn. Wrong: red cross scribble |
| C19 | Level/Score handwritten; progress = hand-drawn bar with hatch fill; stars = doodled stars filled yellow; hearts = doodled red hearts (crossed out when lost) |
| C20 | Doodled medals 1–3 (gold/silver/bronze crayon fill) with star scribbles; rows on ruled lines; "You" row highlighted yellow |
| C21 | You = blue-pen box, opponent = red-pen box; active = double outline + "your turn!" handwritten arrow |
| C22 | Doodled lightning "VS" |
| C23 | Hand-drawn square with a handwritten digit |
| C24 | Pencil scribble loop spinner + "searching…" handwriting |
| C25 | Doodled trophy + gold sticker star (real sticker look with white border and shadow) + confetti scribbles |
| C26 | Torn-paper card with tape on top |
| C27 | Sticky-note yellow strip with handwriting |
| C28 | Hand-drawn line icons (doodle set), 2px ink |
| C29 | Wobbly pencil line |

### Theme H — Holo HUD

| ID | Look and build notes |
|---|---|
| Fonts | D Orbitron 700 · U Rajdhani 600 · Label UPPERCASE letterSpacing 2 |
| C01 | Radial `#061A2E`→`#020814` + faint hex grid (cyan 6%) + horizontal scan line + scrolling data ticks at the edges |
| C02 | 44 chamfered square (8px cut corners via `BeveledRectangleBorder`), 1px cyan border, bracket marks |
| C03 | H1 Orbitron 22 UPPER, white with cyan glow; small "//" prefix tick allowed |
| C05 | `BeveledRectangleBorder` radius 8, transparent cyan 12% fill, 1px cyan `#29E6FF` border, outer glow cyan 35%, corner bracket marks drawn outside; label Orbitron 16 white UPPER. Pressed = fill cyan 35% + flash |
| C06 | Same, fill 6%, h 52 |
| C07 | Rajdhani caps text with a "›" chevron, cyan |
| C08 | Chamfered hologram panel; variant via border color (solo cyan, combat amber `#FFB020`, hard/danger red `#FF3B5C`); icon inside a hexagon frame; small "MODE 01" micro-label |
| C09 | Chamfered panel, 1px cyan 30% border, header strip with micro-labels |
| C10 | Small chamfered tag, tone border + tone text |
| C11 | Bracketed segments; selected = cyan fill 25% + bright border |
| C12 | Chamfered track; thumb = small glowing block |
| C13 | Segmented meter (ticks), value readout in Orbitron |
| C14/C15 | Chamfered field, cyan underline, monospace caret |
| C16 | 64 chamfered dark panel `#071628`, 1px cyan border, bracket corners, Orbitron 26 white. Submit = cyan filled. Pressed = flash + bracket pulse |
| C17 | Orbitron 64 white with cyan glow inside a segmented circular gauge (36 segments, painter) + tick marks |
| C18 | Chamfered readout. Correct: lock-on reticle + cyan. Wrong: red alert border + glitch |
| C19 | Level/Score as HUD readouts (micro-label + Orbitron value); progress = segmented meter; stars = HUD pips; hearts = shield pips (cyan, red when lost) |
| C20 | Radar chevrons for ranks; #1 white-gold `#FFE9A8`; rows = chamfered strips with data columns |
| C21 | You = cyan frame, opponent = amber frame; active = brighter + "ACTIVE" micro-tag |
| C22 | "VS" Orbitron inside two converging lock-on reticles |
| C23 | Chamfered tile, Orbitron digit, decode effect |
| C24 | Concentric scan rings + rotating sweep + "SCANNING" ticker |
| C25 | Holographic trophy on a projector base with light beams + scanlines; no confetti, use data particles |
| C26 | Chamfered panel with header bar "SYSTEM" micro-label, scrim navy 70% |
| C27 | Thin bar with "› STATUS:" prefix, cyan text |
| C28 | Thin line icons 1.5px cyan (tech/outline set) |
| C29 | Cyan 15% line with tick marks every 24px |

---

## 3b. Component boards (visual reference, fixed areas)

Each theme has one **Component Board** image (16:9 landscape), generated in Flow ("Nucatch improve" project) from the theme master and a fixed cell-by-cell prompt. Each board is titled "nuCatch · Component Board · <THEME>".
- Every board uses the **same 6 columns × 4 rows grid in the same order**, and each cell carries its ID tag (e.g. `[C05]`).
- Agents reference a component as `board_<theme> @ R#C#`, then crop that cell as the visual target. Locate cells by the printed ID tag. Generated cell edges vary by a few pixels, so use the R/C position rather than fixed pixels.
- Approximate cell box on a W×H board: x = W·(0.01 + (c−1)·0.165), y = H·(0.12 + (r−1)·0.22), w = W·0.16, h = H·0.21.

| Cell | ID | Content |
|---|---|---|
| R1C1 | C01 | Background motif + palette swatches |
| R1C2 | C02·C03 | Back button + screen title "Select Play Mode" |
| R1C3 | C04 | Type scale (34, Heading, Body, LABEL, Caption) |
| R1C4 | C28 | Icon set (play, star, settings, info, trophy, shuffle, pause, delete) |
| R1C5 | C05 | Primary button: default + pressed |
| R1C6 | C06 | Secondary buttons START / TOP SCORE / SETTINGS |
| R2C1 | C07·C10 | Link button + chips (Best 980, LAST PLAYED, 5s, Your turn) |
| R2C2 | C11 | Segmented tabs (middle selected) |
| R2C3 | C08 | Mode cards: Solo, Combat |
| R2C4 | C08 | Difficulty cards: Easy, Medium, Hard, Extreme |
| R2C5 | C09 | Info panel (Author BOM, v2.8.13, Check for Updates) |
| R2C6 | C12–C15 | Toggle, slider (8), text field, dropdown |
| R3C1 | C16 | Key states default / pressed / disabled + function keys |
| R3C2 | C16 | Keypad 3×3 |
| R3C3 | C17 | Number display "34" + countdown |
| R3C4 | C18 | Answer input idle 5 / correct 53 / wrong 48 |
| R3C5 | C19 | HUD: level, score, progress, stars, hearts |
| R3C6 | C20 | Rank badges 1–3 + rank row |
| R4C1 | C21·C22 | Player panels You / Opponent + VS |
| R4C2 | C23·C24 | Room code 4729 + scan indicator |
| R4C3 | C25 | Win reward "You Win! 6 – 4" |
| R4C4 | C25 | Level-up reward (stars, +20, COMBO ×3) |
| R4C5 | C26 | Dialog "Paused" Resume / Quit |
| R4C6 | C27·C29 | Toast + divider |

**Agent prompt snippet:**
> "Implement `NuPrimaryButton` for theme Neon Arcade. Visual target: Component Board · NEON ARCADE @ R1C5 (cell tagged C05): top = default, bottom = pressed. Spec: component-spec §3 Theme B, row C05. Motion: rules §3b Theme B, row O3."

**Status (2026-10-31):**
- Boards generated in Flow for all 8 themes: Teal Glow, Neon Arcade, Clay Toy, Cosmic, Retro Pixel, Bold Swiss, Doodle Notebook, Holo HUD. Two versions each.
- Pick per theme: the version whose cells best follow the order and tags. Known deviations to check:
  - Some Retro Pixel and Doodle versions renumbered tags (e.g. C13 for key states).
  - Cosmic v1 split C07 and C10 differently.
- Fix rule: **R/C position wins over the printed tag number.**
- Bold Swiss ranking now shows rank and score as separate columns (1 · NumNinja · 980).

## 4. Screen recipes (which components, in order)

| Screen | Composition |
|---|---|
| Home | C01 · C02 hidden · logo (theme motif 1) · C04 h2 "Welcome!" · C04 muted tagline · C10 chips (best, streak) · C05 "Instant Start" (pulse) · C06 ×4–5 (Start, Top score, Settings, About, Exit) · C04 caption version |
| Select Play Mode | C01 · C02 · C03 · C08 solo · C08 combat |
| Difficulty | C01 · C02 · C03 · C08 ×5 (easy, medium, hard, extreme, pickRight) with C10 "LAST PLAYED" |
| Gameplay – memorize | C01 · C19 · C17 · C04 h2 cue ("Catch it!") · C16 keypad dimmed |
| Gameplay – recall | C01 · C19 · C04 caption "What was the answer?" · C18 · C16 keypad · shuffle / pause keys |
| Level up | C01 · C25 levelUp · C04 display "+20" · C10 combo · C19 progress · C05 "Next level" |
| Game Over | C01 · C09 (C04 caption "SCORE", display 145, C10 best) · comparison panels ("You typed" / "Answer") · C05 "Play Again" · C07 ×2 |
| Top score | C01 · C02 · C03 · C11 · C12 "Show only my scores" · C20 podium + rows |
| Settings | C01 · C02 · C03 · C09 sections with C14, C13 ×3, C12, C15, C07 "Restart tutorial" |
| About | C01 · C02 · C03 · C09 ×4 (thanks, author / version, updates + C07, connect + C06 ×4) |
| Combat Mode | C01 · C02 · C03 · C04 body · C08 createRoom · C08 joinRoom |
| Host / Join room | C01 · C02 · C03 · C11 (host / join) · C24 · C23 ×4 · C04 caption tip · C27 |
| Duel | C01 · C21 you · C22 · C21 opponent · C19 progress · C18 · C16 keypad |
| You Win | C01 · C03 "You Win!" · C25 win · score "6 – 4" · C04 captions · C09 ready card (C21 mini ×2 + C05 "Ready – Play Again") · C07 "Return to Menu" |

## 5. Definition of done (per component, per theme)

- [ ] Renders all states (default, pressed, disabled, selected, focus)
- [ ] Uses only `NuTheme` / `NuMotion` tokens
- [ ] Vietnamese test strings fit without clipping
- [ ] Golden test at phone 390×844 and tablet 1280×800
- [ ] Side-by-side check against the theme master image (rules R9)
