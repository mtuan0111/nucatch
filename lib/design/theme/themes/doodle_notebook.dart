/// Theme G — Doodle Notebook, "drawn live with a pen"
/// (`design/nucatch-design-consistency-rules.md` §3 Theme G + §3b Theme G;
/// fonts/look notes from `design/nucatch-component-spec.md` §3 Theme G;
/// discrete values transcribed from `design/refs/html/doodle_registry.html`'s
/// `:root` custom properties and `.ink`/`.wob-*`/`.btn-*`/`.key` rules).
///
/// FONT SUBSTITUTION (flagged deviation): the registry specifies Patrick
/// Hand (UI) + Gochi Hand (display/numbers), neither of which is bundled in
/// `pubspec.yaml`'s `fonts:` block, and the guardline for this task forbids
/// adding a new font/dependency (same constraint `cosmic.dart`'s Lexend
/// note / `.plans/cosmic-theme-implementation/PLAN.md` document for the
/// same situation). The closest already-bundled handwriting-style families
/// are used instead: `Charmonman` stands in for Patrick Hand (UI: body /
/// label / caption) and `Dancing Script` stands in for Gochi Hand (display /
/// h1 / h2) — both are already declared + asset-bundled (originally for
/// skeleton_core's now-unused "handwriting" text-style slot, see
/// `lib/main.dart`'s `SkeletonConfig.handwritingFontFamily` comment) so this
/// needs no pubspec/asset change. Both are connected cursive scripts rather
/// than Patrick/Gochi Hand's unconnected print-style handwriting, so the UI
/// reads a little more "fancy calligraphy" than the reference's plain
/// handwriting — closest available match, not a pixel-exact font swap.
library;

import 'package:flutter/material.dart';

import '../nu_motion.dart';
import '../nu_theme.dart';
import '../nu_theme_id.dart';

// ---------------------------------------------------------------------------
// Palette — `:root` custom properties in doodle_registry.html.
// ---------------------------------------------------------------------------
const _paper = Color(0xFFFBF8F0); // --paper
// --grid (#D6E4F5) and --margin (#F28B82) are painted directly by
// NuBackground's own grid/margin-line painter as private literals there, not
// stored as theme fields here — no widget other than the background itself
// needs them, same "one-off literal, scoped to one widget" convention
// `NuChip`/`NuPlayerPanel` etc. already use for their own background washes.
const _ink = Color(0xFF1F2A44); // --ink
const _pencil = Color(0xFF6B7690); // --pencil
const _ballpointBlue = Color(0xFF2F6BFF); // --blue
const _highlighterYellow = Color(0xFFFFD43B); // --yellow
const _redPen = Color(0xFFFF6B6B); // --red
const _greenCheck = Color(0xFF3CCB7F); // --green
const _paperCard = Color(0xFFFFFDF6); // --paper-card

// Derived pale tints sampled from the registry's own component cells (not
// `:root` vars): `.choice-card.c-solo`/`.diff-medium`, `.choice-card.c-combat`
// /`.player-panel.opp`, `.diff-easy`, `.key.k-submit`, `.diff-hard`.
const _paleBlue = Color(0xFFEAF1FF);
const _paleRed = Color(0xFFFFE9E9);
const _paleGreen = Color(0xFFE8FBF1);
const _paleGrey = Color(0xFFF1F1EC);

// Difficulty tile text colors (`.diff-medium`/`.diff-easy`/`.chip.tone-danger`).
const _mediumText = Color(0xFF2451C9);
const _easyText = Color(0xFF1F7A4D);
const _dangerText = Color(0xFFB23A3A);

// A lighter ballpoint tint for "bright" accent slots (e.g. value text on a
// muted container) — no registry sample needed one directly, kept close to
// `_ballpointBlue`.
const _ballpointBright = Color(0xFF5C8CFF);
const _emptyGrey = Color(0xFFDDD9CC);

// ---------------------------------------------------------------------------
// Flat "no gradient" fills — Theme Lock G: "no gradients" everywhere; every
// `Gradient`-typed `NuTheme` field below is a 2-stop *same-color* gradient so
// it renders perfectly flat while still satisfying the field's type.
// ---------------------------------------------------------------------------
const _gradPaper = LinearGradient(colors: [_paper, _paper]);
const _gradPaperCard = LinearGradient(colors: [_paperCard, _paperCard]);
const _gradHighlighter =
    LinearGradient(colors: [_highlighterYellow, _highlighterYellow]);
const _gradPaleGreen = LinearGradient(colors: [_paleGreen, _paleGreen]);
const _gradPaleBlue = LinearGradient(colors: [_paleBlue, _paleBlue]);
const _gradPaleGrey = LinearGradient(colors: [_paleGrey, _paleGrey]);
const _gradRed = LinearGradient(colors: [_redPen, _redPen]);

class DoodleNotebookTheme extends NuTheme {
  const DoodleNotebookTheme()
      : super(
          id: NuThemeId.doodleNotebook,
          name: 'Doodle Notebook',
          // C01 — flat cream paper; the grid lines, red margin rule and
          // spiral holes are painted structurally by NuBackground's own
          // CustomPainter (a flat gradient can't draw repeating hairlines),
          // not expressed as a gradient here.
          background: _gradPaper,
          // No glass/frosted surfaces in this theme (Theme Lock: "no
          // gradients" + no blur anywhere) — `gradGlass` stands in as a flat
          // paper-card fill for any shared code path that still asks for it.
          gradGlass: _gradPaperCard,
          primary: _ballpointBlue,
          onPrimary: _ink,
          primaryContainer: _paleBlue,
          onPrimaryContainer: _mediumText,
          secondary: _pencil,
          secondaryContainer: _paperCard,
          tertiary: _redPen,
          tertiaryContainer: _paleRed,
          onTertiaryContainer: _dangerText,
          error: _redPen,
          surfaceDim: _paper,
          surface: _paperCard,
          surfaceBright: Colors.white,
          containerLow: _paleGrey,
          container: _paperCard,
          containerHigh: _paleBlue,
          onSurface: _ink,
          onSurfaceVariant: _pencil,
          energy: _greenCheck,
          gold: _highlighterYellow,
          success: _greenCheck,
          primaryBright: _ballpointBright,
          muted: _pencil,
          empty: _emptyGrey,
          track: Colors.white,
          vsHot: _redPen,
          info: _ballpointBlue,
          infoContainer: _paleBlue,
          easy: _easyText,
          medium: _mediumText,
          hard: _ink,
          // `.diff-extreme`: solid red fill with white text (not a "candy
          // accent" hue like the other three difficulty tiers) — white is
          // the correct value for this field here, not a placeholder.
          extreme: Colors.white,
          gradEasy: _gradPaleGreen,
          gradMedium: _gradPaleBlue,
          gradHard: _gradPaleGrey,
          gradExtreme: _gradRed,
          // `.btn-primary` fill — highlighter yellow. `.btn-primary.is-
          // pressed` only changes transform/box-shadow in the registry, not
          // the fill color, so the pressed gradient is identical.
          gradPrimary: _gradHighlighter,
          gradPrimaryPressed: _gradHighlighter,
          edgePrimary: _ink,
          gradSecondary: _gradPaperCard,
          edgeSecondary: _ink,
          // No filled pill for the link button in the registry (plain
          // underlined text) — this flat paper fill is a non-visible
          // fallback for any shared pill-chrome code path.
          gradLink: _gradPaperCard,
          edgeLink: _ink,
          gradKey: _gradPaperCard,
          // `.key.is-pressed` only adds a hatch-scribble overlay in the
          // registry, not a fill-color change — pressed/idle/fn keys all
          // share the same paper-card fill.
          gradKeyPressed: _gradPaperCard,
          gradKeyFn: _gradPaperCard,
          edgeKey: _ink,
          // `.key.k-submit` — pale green fill, green border (border color is
          // per-widget via `theme.success`, not this gradient).
          gradSuccess: _gradPaleGreen,
          edgeSuccess: _ink,
          gradCombat: _gradPaleRed,
          edgeCombat: _ink,
          // No glow anywhere in this theme (Theme Lock: "no gradients", and
          // no glow/blur row exists for Doodle in rules §3 the way Neon/Holo
          // have one) — these three exist only because the field is
          // required; `glowBlurMax` stays 0 so nothing actually blurs.
          glowPrimary: _ballpointBlue,
          glowTertiary: _redPen,
          glowGold: _highlighterYellow,
          // Solid ink, not a translucent wash — every border in this theme
          // is a flat, fully-opaque "ballpoint ink" line (Theme Lock: "ink
          // outline #1F2A44 on paper"), unlike the glass themes' faint
          // white-alpha outlines.
          outline: _ink,
          outlineVariant: _pencil,
          shadowElevation: _ink,
          display: const TextStyle(
            fontFamily: 'Dancing Script',
            fontSize: 72,
            height: 80 / 72,
            fontWeight: FontWeight.w700,
            // Signature motif 5: "big handwritten blue-ink digits" — the
            // base display color is the ballpoint blue itself, not ink;
            // callers that need a different shade (e.g. NuChoiceCard's faded
            // index number) already override `color` explicitly.
            color: _ballpointBlue,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          h1: const TextStyle(
            fontFamily: 'Dancing Script',
            fontSize: 28,
            height: 34 / 28,
            fontWeight: FontWeight.w700,
            color: _ink,
          ),
          h2: const TextStyle(
            fontFamily: 'Dancing Script',
            fontSize: 20,
            height: 26 / 20,
            fontWeight: FontWeight.w700,
            color: _ink,
          ),
          body: const TextStyle(
            fontFamily: 'Charmonman',
            fontSize: 15,
            height: 22 / 15,
            fontWeight: FontWeight.w400,
            color: _ink,
          ),
          label: const TextStyle(
            fontFamily: 'Charmonman',
            fontSize: 16,
            height: 20 / 16,
            fontWeight: FontWeight.w400,
            color: _ink,
          ),
          caption: const TextStyle(
            fontFamily: 'Charmonman',
            fontSize: 14,
            height: 18 / 14,
            fontWeight: FontWeight.w400,
            color: _pencil,
          ),
          // "sentence case" (component-spec §3 Theme G "Fonts" row) — never
          // UPPERCASE, unlike Teal Glow/Neon/Pixel/Holo.
          labelUppercase: false,
          // rules §3 "radius: hand-drawn, irregular ~16" — the representative
          // uniform value; individual widgets build their own asymmetric
          // "wobble" `BorderRadius.only(...)` around this base (the registry
          // itself achieves its wobble via asymmetric per-corner radii, e.g.
          // `.wob-a{border-radius:255px 18px 225px 18px/18px 225px 18px
          // 255px}`, not jittered paths), so this field stays the plain
          // fallback other themes also keep for `BorderRadius.circular`.
          radiusButton: 16,
          radiusCard: 15,
          radiusKey: 16,
          // rules §3 "shadow: none; offset 3px ink 'shadow' line" — a hard,
          // unblurred offset shadow (`BoxShadow(blurRadius: 0)`), the
          // opposite of every glow-based theme's `edgeShadowDepth`/`glow*`
          // combo. No inner highlight/gloss at all (flat ink-on-paper, no
          // 3D bevel), and no glow blur range.
          edgeShadowDepth: 3,
          innerHighlightOpacity: 0,
          outlineWidth: 2.2,
          glowBlurMin: 0,
          glowBlurMax: 0,
        );
}

// `gradCombat`'s pale-red fill needs its own name (not reused from
// `gradExtreme`, which is the *solid* `_redPen`) — declared after the class
// so the doc comment ordering above reads top-to-bottom; referenced from the
// constructor via forward reference (fields are `const`, so order doesn't
// matter at runtime).
const _gradPaleRed = LinearGradient(colors: [_paleRed, _paleRed]);

final NuTheme doodleNotebookTheme = const DoodleNotebookTheme();

/// Theme G motion — rules §3b Theme G ("drawn live with a pen") table.
class DoodleNotebookMotion extends NuMotion {
  const DoodleNotebookMotion()
      : super(
          // O4: "Box outlines draw on, then contents fade in | 450ms, 80ms
          // stagger" — matches the shared baseline `enter` exactly.
          enter: const Duration(milliseconds: 450),
          // O5: "Key press = quick scribble shading inside the box | 120ms".
          press: const Duration(milliseconds: 120),
          release: const Duration(milliseconds: 150),
          // O6: "Number is 'written' stroke by stroke... | write 400ms".
          numberIn: const Duration(milliseconds: 400),
          // O7: "Correct: green check drawn. Wrong: red cross scribbled +
          // eraser smudge | 350ms".
          feedback: const Duration(milliseconds: 350),
          // O13: "Sticker star slaps on (scale + rotate)... | 600ms".
          reward: const Duration(milliseconds: 600),
          // Screen-change row: "450ms easeInOutCubic".
          screen: const Duration(milliseconds: 450),
          // O3's CTA fill is a one-shot highlighter swipe on enter (300ms),
          // not an idle breathing/glow loop like Teal Glow's `ctaPulse` — the
          // Theme Lock has no pulsing-glow motif for Doodle at all,
          // consistent with "no gradients"/no glow. `pulse: true` callers
          // stay inert here (same convention as `glowBlurMax: 0` in
          // `DoodleNotebookTheme` — the slot exists because the field is
          // required, not because this theme uses it).
          ctaPulse: const Duration(milliseconds: 3000),
          // O1: "ink outlines 'boil' (redrawn with tiny jitter), repainted at
          // 8-10fps | continuous, stepped" — no single "loop length" the way
          // other themes' directional ambient motion has; kept as a
          // representative 1s value, `stepped: true` is the load-bearing bit.
          ambient: const Duration(seconds: 1),
          enterCurve: Curves.easeOutBack,
          numberCurve: Curves.easeOut,
          screenCurve: Curves.easeInOutCubic,
          ctaPulseCurve: Curves.easeInOut,
          stepped: true,
          ambientParticles: 0,
        );
}

final NuMotion doodleNotebookMotion = const DoodleNotebookMotion();
