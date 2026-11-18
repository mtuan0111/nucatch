import 'package:flutter/material.dart';

import '../nu_motion.dart';
import '../nu_theme.dart';
import '../nu_theme_id.dart';

/// Theme F — Bold Swiss, "kinetic typography, hard cuts"
/// (`design/nucatch-design-consistency-rules.md` §3 Theme F + §3b Theme F;
/// fonts/look-notes from `design/nucatch-component-spec.md` §3 Theme F;
/// discrete values cross-checked against `design/refs/html/swiss_registry.html`
/// — its `:root` custom properties, transcribed verbatim below).
///
/// KNOWN, REPORTED DEVIATION — background/ink alternation: the Theme Lock
/// and component-spec (`C01`) call for the background (and therefore the
/// ink/text color that must read against it) to **alternate per screen**:
/// Home/Mode/Combat/Gameplay/Duel run on off-black `#111111` with light ink
/// `#F4F1EA`; Top Score/Game Over/Win run on warm off-white `#F4F1EA` with
/// dark ink `#111111`. `NuTheme` is a single static bundle shared by the
/// whole app session (one `ThemeData` from `NuThemeRegistry`), with no
/// per-screen variant mechanism — only screen-level code (`lib/screens/`,
/// out of this task's guardline) could swap backgrounds/ink per route, and
/// `NuThemeRegistry`/`NuThemeCubit` themselves are explicitly off-limits
/// here. This file therefore fixes the **dark zone** (off-black bg, light
/// ink) as the one token set — it matches 5 of 8 screens, including Home,
/// the most representative screen for a theme preview. The 3 light-zone
/// screens are an accepted, surfaced deviation: `flutter analyze`/tests
/// pass and every component still renders correctly (same flat chrome,
/// just always on the dark zone's palette), but Top Score/Game Over/Win
/// will not literally flip to the light paper background described in the
/// spec until an orchestrator-level change wires per-screen theme
/// overrides. Not silently worked around.
const _inkDark = Color(0xFFF4F1EA); // --ink-dark (text on the dark zone)
const _paperDark = Color(0xFF111111); // --paper-dark (dark zone bg)
const _signal = Color(0xFFFFE14D); // --signal (primary yellow)
const _electric = Color(0xFFFF5A1F); // --electric (orange accent/combat)
const _go = Color(0xFF2FB35C); // --go (success/easy)
const _stop = Color(0xFFE5352B); // --stop (danger/extreme)
const _infoBlue = Color(0xFF3E6FD9); // --info-blue (info tone / rank #2)

// `.btn-primary{background:var(--signal); color:#15130A}` — the dark text
// color every signal-yellow fill uses (buttons, difficulty medium tile,
// rank-3 score pill, level-up combo chip). The sibling `.diff-*`/
// `.choice-card.combat` "on" colors (`#1A0800`/`#06230F`/`#200302`) aren't
// declared here — `NuTheme` has no `onEasy`/`onHard`/`onExtreme` role to
// put them in, so `nu_choice_card.dart` (the only caller) keeps its own
// copies of those three literals directly (`_swissOnElectric`/`_swissOnGo`/
// `_swissOnStop`) — a top-level `_`-prefixed const here would be unused
// dead code (Dart privacy keeps it from being shared across files anyway).
const _onSignal = Color(0xFF15130A);

// Bold Swiss is flat: "no gradients, no glows" (Theme Lock F). `NuTheme`'s
// `grad*` fields are typed `Gradient` (not `Color`), so every one of them
// below is a same-color 2-stop gradient — a solid fill in disguise, not an
// actual gradient — purely to satisfy the shared field type without
// introducing a blend this theme's spec explicitly forbids. Spelled out as
// `const` top-level gradients (rather than a `_flat(Color)` helper function
// call) because `BoldSwissTheme`'s constructor is itself `const`, and a
// regular function call isn't a valid const-expression argument.
const _gradGo = LinearGradient(colors: [_go, _go]);
const _gradSignal = LinearGradient(colors: [_signal, _signal]);
const _gradElectric = LinearGradient(colors: [_electric, _electric]);
const _gradStop = LinearGradient(colors: [_stop, _stop]);
const _gradPaperDark = LinearGradient(colors: [_paperDark, _paperDark]);

class BoldSwissTheme extends NuTheme {
  const BoldSwissTheme()
      : super(
          id: NuThemeId.boldSwiss,
          name: 'Bold Swiss',
          background: const LinearGradient(colors: [_paperDark, _paperDark]),
          // No glass surfaces in Bold Swiss (flat panels only) — fully
          // transparent, unused by any `case NuThemeId.boldSwiss:` branch.
          gradGlass: const LinearGradient(
              colors: [Color(0x00000000), Color(0x00000000)]),
          primary: _signal,
          onPrimary: _onSignal,
          primaryContainer: const Color(0xFF3A2F00),
          onPrimaryContainer: const Color(0xFFFFF0B8),
          secondary: _electric,
          secondaryContainer: const Color(0xFF3A1600),
          tertiary: _electric,
          tertiaryContainer: const Color(0xFF2A1000),
          onTertiaryContainer: const Color(0xFFFFD9C2),
          error: _stop,
          surfaceDim: const Color(0xFF0A0A0A),
          surface: _paperDark,
          surfaceBright: const Color(0xFF1C1C1C),
          containerLow: const Color(0xFF161616),
          container: const Color(0xFF1C1C1C),
          containerHigh: const Color(0xFF242424),
          onSurface: _inkDark,
          onSurfaceVariant: const Color(0xFFB9B6AC),
          energy: _electric,
          gold: _signal,
          success: _go,
          primaryBright: const Color(0xFFFFEB80),
          muted: const Color(0xFFADA99E),
          empty: const Color(0x66F4F1EA),
          track: const Color(0x26F4F1EA),
          vsHot: _electric,
          info: _infoBlue,
          infoContainer: const Color(0xFF16233D),
          // Difficulty tiles — exact `swiss_registry.html` `.diff-*` fills:
          // easy = go, medium = signal, hard = electric, extreme = stop.
          easy: _go,
          medium: _signal,
          hard: _electric,
          extreme: _stop,
          gradEasy: _gradGo,
          gradMedium: _gradSignal,
          gradHard: _gradElectric,
          gradExtreme: _gradStop,
          gradPrimary: _gradSignal,
          gradPrimaryPressed: _gradPaperDark,
          // No raised-edge shadow recipe (`edgeShadowDepth` is 0 below) —
          // every `edge*` field is fully transparent, unused by any
          // `case NuThemeId.boldSwiss:` branch, which paints flat fills
          // with no drop shadow at all ("shadow: none" — Theme Lock F).
          edgePrimary: const Color(0x00000000),
          gradSecondary: _gradPaperDark,
          edgeSecondary: const Color(0x00000000),
          gradLink: _gradPaperDark,
          edgeLink: const Color(0x00000000),
          gradKey: _gradPaperDark,
          gradKeyPressed: _gradSignal,
          gradKeyFn: _gradPaperDark,
          edgeKey: const Color(0x00000000),
          gradSuccess: _gradGo,
          edgeSuccess: const Color(0x00000000),
          gradCombat: _gradElectric,
          edgeCombat: const Color(0x00000000),
          // No glow anywhere in Bold Swiss (`glowBlurMin`/`glowBlurMax` are
          // both 0 below) — kept fully transparent rather than inheriting
          // another theme's literal glow color.
          glowPrimary: const Color(0x00000000),
          glowTertiary: const Color(0x00000000),
          glowGold: const Color(0x00000000),
          // Thin 1px hairline rules (grid lines, dividers, panel top/bottom
          // rules, outline buttons) — ink at low alpha, same convention as
          // the base `NuTheme` defaults' own alpha levels.
          outline: const Color(0x47F4F1EA),
          outlineVariant: const Color(0x24F4F1EA),
          shadowElevation: const Color(0x00000000),
          display: const TextStyle(
            fontFamily: 'Inter Tight',
            fontSize: 72,
            height: 80 / 72,
            fontWeight: FontWeight.w800,
            letterSpacing: -2,
            color: _inkDark,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          // component-spec §3 Theme F C03: "H1 Inter Tight 800 32 (bigger
          // than other themes), tight kerning" — a deliberately larger H1
          // than every other theme's 28.
          h1: const TextStyle(
            fontFamily: 'Inter Tight',
            fontSize: 32,
            height: 38 / 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            color: _inkDark,
          ),
          h2: const TextStyle(
            fontFamily: 'Inter Tight',
            fontSize: 20,
            height: 26 / 20,
            fontWeight: FontWeight.w700,
            color: _inkDark,
          ),
          body: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            height: 22 / 15,
            fontWeight: FontWeight.w500,
            color: _inkDark,
          ),
          // "Label sentence case" (component-spec §3 Theme F Fonts row) —
          // see `labelUppercase: false` below; no extra letter-spacing
          // tracking the way the UPPERCASE themes' labels get.
          label: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            height: 20 / 16,
            fontWeight: FontWeight.w700,
            color: _inkDark,
          ),
          caption: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            height: 17 / 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFFADA99E),
          ),
          labelUppercase: false,
          radiusButton: 16,
          radiusCard: 16,
          radiusKey: 14,
          edgeShadowDepth: 0,
          innerHighlightOpacity: 0,
          outlineWidth: 1.5,
          glowBlurMin: 0,
          glowBlurMax: 0,
        );
}

final NuTheme boldSwissTheme = BoldSwissTheme();

class BoldSwissMotion extends NuMotion {
  const BoldSwissMotion()
      : super(
          // O4 — "Blocks slide up hard with an offset duplicate trailing,
          // 300ms easeOutExpo, 50ms stagger".
          enter: const Duration(milliseconds: 300),
          // O5 — "Key inverts colors (flat), returns, 60ms / 150ms".
          press: const Duration(milliseconds: 60),
          release: const Duration(milliseconds: 150),
          // O6 — "Giant number slams in from below and overshoots 4px...
          // 350ms easeOutBack".
          numberIn: const Duration(milliseconds: 350),
          // O7 — "Correct/wrong, 300ms".
          feedback: const Duration(milliseconds: 300),
          // O13 — "Giant score scales from 3x down to 1x... 500ms easeOutExpo".
          reward: const Duration(milliseconds: 500),
          // Screen-change row — "350ms easeInOutCubic".
          screen: const Duration(milliseconds: 350),
          // O3 has no idle loop for the primary CTA ("Press = fill wipes
          // left->right; no scale" — nothing idle is described) — kept as a
          // harmless placeholder; no `case NuThemeId.boldSwiss:` branch
          // drives a `pulse: true` idle loop.
          ctaPulse: const Duration(milliseconds: 2000),
          // O1 — "Static; thin grid rules draw in once on enter" — the
          // background has no ambient loop (`ambientParticles: 0` below);
          // this value is unused by the boldSwiss background branch.
          ambient: const Duration(seconds: 20),
          enterCurve: Curves.easeOutExpo,
          pressCurve: Curves.easeOut,
          numberCurve: Curves.easeOutBack,
          screenCurve: Curves.easeInOutCubic,
          ambientParticles: 0,
        );
}

final NuMotion boldSwissMotion = BoldSwissMotion();
