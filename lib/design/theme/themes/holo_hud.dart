import 'package:flutter/material.dart';

import '../nu_motion.dart';
import '../nu_theme.dart';
import '../nu_theme_id.dart';

/// Theme H — Holo HUD, "system boot, lock-on"
/// (`design/nucatch-design-consistency-rules.md` §3 Theme H + §3b Theme H;
/// build notes from `design/nucatch-component-spec.md` §3 Theme H).
///
/// Palette, chamfer radii (10 big / 6 small — CSS `--chamfer:10px` /
/// `.chamf-sm{--chamfer:6px}`) and the outline/glow recipe (8-16px breathing
/// blur, matching rules §3 Theme H "shadow" row) are transcribed verbatim
/// from `design/refs/html/holo_registry.html`'s resolved `<style>` — no
/// tolerance on hex/px per the implementation brief.
///
/// Font substitution: the spec calls for Orbitron (display) + Rajdhani
/// (UI), but neither ships in `pubspec.yaml` and adding a font asset is out
/// of scope for a single-theme pass (guardline: no new dependency/asset).
/// 'Audiowide' + 'Exo 2' are already bundled (used by Neon Arcade, the
/// closest sibling sci-fi theme) and are the nearest available substitutes:
/// Audiowide is a blocky geometric display face like Orbitron; Exo 2 is a
/// geometric sans in the same family as Rajdhani's condensed technical
/// look. This is a known, flagged typography deviation — not a literal
/// Orbitron/Rajdhani match.
const _bg0 = Color(0xFF020814); // bg deep
const _bg1 = Color(0xFF061A2E); // bg bright
const _cyan = Color(0xFF29E6FF); // holo cyan — primary
const _white = Color(0xFFFFFFFF);
const _amber = Color(0xFFFFB020); // warning / combat accent
const _red = Color(0xFFFF3B5C); // alert
const _successGreen = Color(0xFF39FF8C);
const _text = Color(0xFFDFF9FF);
const _muted = Color(0xFF6FA6B8);
const _gold = Color(0xFFFFE9A8); // white-gold #1 rank
const _diffMedium = Color(0xFFDFE8EC); // .diff-medium text/dot color

// Material 3 roles this theme's widgets don't read directly today (Holo HUD
// has no separate "secondary" hue in rules §3 — everything is cyan/amber/
// red/success/gold) — derived from the theme's own palette in the same
// spirit as Neon Arcade's `_info`/`_successGreen` placeholders, not copied
// from another theme's token sheet.
final _secondary = _cyan.withValues(alpha: 0.55);
final _secondaryContainer = _cyan.withValues(alpha: 0.14);
final _primaryContainer = _cyan.withValues(alpha: 0.35); // --cyan-dim
final _onPrimaryContainer = _text;
final _tertiaryContainer = _amber.withValues(alpha: 0.14);
final _onTertiaryContainer = _amber;
final _error = _red;
final _surfaceDim = _bg0;
final _surface = Color.lerp(_bg0, _bg1, 0.4)!;
final _surfaceBright = _bg1;
final _containerLow = _cyan.withValues(alpha: 0.05); // choice-card bg
final _container = _cyan.withValues(alpha: 0.08); // cyan-hair
final _containerHigh = _cyan.withValues(alpha: 0.14); // cyan-faint
final _empty = Colors.white.withValues(alpha: 0.08); // meter/seg track
final _track = Colors.white.withValues(alpha: 0.08);
final _info = _cyan;
final _infoContainer = _cyan.withValues(alpha: 0.1);

final _gradGlass = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [_cyan.withValues(alpha: 0.13), _cyan.withValues(alpha: 0.05)],
);

// `grad*`/`edge*` fields feed `NuTheme`'s "glossy 3D edge" raised-component
// recipe (rules §3 Teal Glow-style shadow row). Holo HUD uses the other
// documented recipe instead — flat translucent fill + outline + breathing
// glow (`outlineWidth`/`glowBlurMin`/`glowBlurMax`) — so none of the
// `case NuThemeId.holoHud:` branches below read these. They're still
// required (non-nullable) fields; filled with derived placeholders in the
// same spirit as Neon Arcade's own unused-role comments, never copied from
// another theme's sheet.
final _gradPrimary =
    LinearGradient(colors: [_cyan.withValues(alpha: 0.5), _cyan]);
final _gradPrimaryPressed =
    LinearGradient(colors: [_cyan, _cyan.withValues(alpha: 0.7)]);
final _edgePrimary = Color.lerp(_cyan, Colors.black, 0.5)!;
final _gradSecondary = LinearGradient(
    colors: [_cyan.withValues(alpha: 0.2), _cyan.withValues(alpha: 0.4)]);
final _edgeSecondary = _cyan.withValues(alpha: 0.4);
final _gradLink = LinearGradient(colors: [_cyan, _cyan.withValues(alpha: 0.7)]);
final _edgeLink = Color.lerp(_cyan, Colors.black, 0.5)!;
final _gradKey =
    LinearGradient(colors: [const Color(0xFF071628), const Color(0xFF0A1F38)]);
final _gradKeyPressed = LinearGradient(
    colors: [_cyan.withValues(alpha: 0.35), _cyan.withValues(alpha: 0.2)]);
final _gradKeyFn =
    LinearGradient(colors: [const Color(0xFF071628), const Color(0xFF0A1F38)]);
final _edgeKey = Color.lerp(_cyan, Colors.black, 0.6)!;
final _gradSuccess = LinearGradient(
    colors: [_successGreen.withValues(alpha: 0.5), _successGreen]);
final _edgeSuccess = Color.lerp(_successGreen, Colors.black, 0.5)!;
final _gradCombat =
    LinearGradient(colors: [_amber.withValues(alpha: 0.5), _amber]);
final _edgeCombat = Color.lerp(_amber, Colors.black, 0.5)!;

class HoloHudTheme extends NuTheme {
  HoloHudTheme()
      : super(
          id: NuThemeId.holoHud,
          name: 'Holo HUD',
          // CSS: radial-gradient(130% 100% at 50% -10%, bg-1 0%, bg-0 70%).
          background: const RadialGradient(
            center: Alignment.topCenter,
            radius: 1.3,
            colors: [_bg1, _bg0],
            stops: [0, 0.7],
          ),
          gradGlass: _gradGlass,
          primary: _cyan,
          onPrimary: _white,
          primaryContainer: _primaryContainer,
          onPrimaryContainer: _onPrimaryContainer,
          secondary: _secondary,
          secondaryContainer: _secondaryContainer,
          tertiary: _amber,
          tertiaryContainer: _tertiaryContainer,
          onTertiaryContainer: _onTertiaryContainer,
          error: _error,
          surfaceDim: _surfaceDim,
          surface: _surface,
          surfaceBright: _surfaceBright,
          containerLow: _containerLow,
          container: _container,
          containerHigh: _containerHigh,
          onSurface: _text,
          onSurfaceVariant: _muted,
          energy: _amber,
          gold: _gold,
          success: _successGreen,
          primaryBright: _white,
          muted: _muted,
          empty: _empty,
          track: _track,
          vsHot: _amber,
          info: _info,
          infoContainer: _infoContainer,
          // Difficulty tiles — `.diff-easy/medium/hard/extreme` text/dot
          // colors; tiles themselves are flat (`rgba(255,255,255,.03)`), not
          // gradient-filled, so `grad*` below are unused derived placeholders
          // (see note above `_gradPrimary`).
          easy: _cyan,
          medium: _diffMedium,
          hard: _amber,
          extreme: _red,
          gradEasy:
              LinearGradient(colors: [_cyan.withValues(alpha: 0.5), _cyan]),
          gradMedium: LinearGradient(
              colors: [_diffMedium.withValues(alpha: 0.5), _diffMedium]),
          gradHard:
              LinearGradient(colors: [_amber.withValues(alpha: 0.5), _amber]),
          gradExtreme:
              LinearGradient(colors: [_red.withValues(alpha: 0.5), _red]),
          gradPrimary: _gradPrimary,
          gradPrimaryPressed: _gradPrimaryPressed,
          edgePrimary: _edgePrimary,
          gradSecondary: _gradSecondary,
          edgeSecondary: _edgeSecondary,
          gradLink: _gradLink,
          edgeLink: _edgeLink,
          gradKey: _gradKey,
          gradKeyPressed: _gradKeyPressed,
          gradKeyFn: _gradKeyFn,
          edgeKey: _edgeKey,
          gradSuccess: _gradSuccess,
          edgeSuccess: _edgeSuccess,
          gradCombat: _gradCombat,
          edgeCombat: _edgeCombat,
          glowPrimary: _cyan,
          glowTertiary: _amber.withValues(alpha: 0.5),
          glowGold: _gold.withValues(alpha: 0.5),
          outline: _cyan.withValues(alpha: 0.35), // --cyan-dim
          outlineVariant: _cyan.withValues(alpha: 0.14), // --cyan-faint
          shadowElevation: Colors.black.withValues(alpha: 0.45),
          // NuRadar tones: Holo's only rendered scan motif (C24) is cyan;
          // the tertiary (combat) tone is an amber variant for parity with
          // the rules "combat accent" convention, not sampled from a board
          // cell (none shows a second radar tone).
          radarFillPrimary: _cyan.withValues(alpha: 0.08),
          radarRingPrimary: _cyan.withValues(alpha: 0.35),
          radarGlowPrimary: _cyan.withValues(alpha: 0.45),
          radarSweepPrimary: _cyan.withValues(alpha: 0.65),
          radarFillTertiary: _amber.withValues(alpha: 0.08),
          radarRingTertiary: _amber.withValues(alpha: 0.4),
          radarGlowTertiary: _amber.withValues(alpha: 0.45),
          radarSweepTertiary: _amber.withValues(alpha: 0.65),
          // Type scale: sizes match the shared cross-theme baseline every
          // other `Nu*Theme` uses (display 72/h1 28/h2 20/body 15/label
          // 16/caption 14) — only family/weight/color/letterSpacing are
          // Holo HUD's own (CSS `.t-*` rules + component-spec "Fonts" row).
          display: const TextStyle(
            fontFamily: 'Audiowide',
            fontSize: 72,
            height: 80 / 72,
            fontWeight: FontWeight.w400,
            color: _text,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          h1: const TextStyle(
            fontFamily: 'Audiowide',
            fontSize: 28,
            height: 34 / 28,
            fontWeight: FontWeight.w400,
            color: _text,
            letterSpacing: 1,
          ),
          h2: const TextStyle(
            fontFamily: 'Exo 2',
            fontSize: 20,
            height: 26 / 20,
            fontWeight: FontWeight.w700,
            color: _text,
          ),
          body: const TextStyle(
            fontFamily: 'Exo 2',
            fontSize: 15,
            height: 22 / 15,
            fontWeight: FontWeight.w600,
            color: _text,
          ),
          // CSS `.t-label` is cyan, not the generic text color — a Holo HUD
          // deviation from every other theme's label color, matched as-is.
          label: const TextStyle(
            fontFamily: 'Exo 2',
            fontSize: 16,
            height: 20 / 16,
            fontWeight: FontWeight.w700,
            color: _cyan,
            letterSpacing: 2,
          ),
          caption: const TextStyle(
            fontFamily: 'Exo 2',
            fontSize: 14,
            height: 18 / 14,
            fontWeight: FontWeight.w600,
            color: _muted,
          ),
          labelUppercase: true,
          // Chamfer radii — CSS `--chamfer:10px` (buttons/cards/panels/
          // dialog) vs `.chamf-sm{--chamfer:6px}` (keys/secondary
          // button/back button/answer box/room tile). `radiusButton`/
          // `radiusCard` carry the big chamfer, `radiusKey` the small one —
          // consumed via `BeveledRectangleBorder(borderRadius: circular(_))`
          // per `case NuThemeId.holoHud:` branches below.
          radiusButton: 10,
          radiusCard: 10,
          radiusKey: 6,
          edgeShadowDepth: 0,
          innerHighlightOpacity: 0,
          // Rules §3 Theme H "shadow" row: "cyan outer glow 8-16px".
          outlineWidth: 1,
          glowBlurMin: 8,
          glowBlurMax: 16,
        );
}

final NuTheme holoHudTheme = HoloHudTheme();

class HoloHudMotion extends NuMotion {
  const HoloHudMotion()
      : super(
          // O4: panels boot via scaleX->scaleY intervals, 350ms/60ms stagger.
          enter: const Duration(milliseconds: 350),
          // O5: key press = cyan fill flash + bracket pulse, 80ms/200ms.
          press: const Duration(milliseconds: 80),
          release: const Duration(milliseconds: 200),
          // O6: number decode (scramble ticker) settles in ~300ms.
          numberIn: const Duration(milliseconds: 300),
          // O7: lock-on/alert feedback, 350ms.
          feedback: const Duration(milliseconds: 350),
          // O13: projector beam grows + trophy fades in, 900ms.
          reward: const Duration(milliseconds: 900),
          // O3: corner brackets breathe in/out, 1.6s loop.
          ctaPulse: const Duration(milliseconds: 1600),
          // O1: horizontal scan line sweep, 4s loop (CSS `@keyframes scan`).
          ambient: const Duration(seconds: 4),
          enterCurve: Curves.easeOut,
          numberCurve: Curves.easeOut,
          ctaPulseCurve: Curves.easeInOut,
          stepped: false,
          // R12: phone ambient-particle budget for the floating data ticks.
          ambientParticles: 16,
        );
}

const NuMotion holoHudMotion = HoloHudMotion();

// ---------------------------------------------------------------------------
// Shared geometry/painters for `case NuThemeId.holoHud:` branches below.
// Centralized here (rather than duplicated per widget) since the same
// chamfer/hex/bracket motifs repeat across most of the catalog —
// `design/refs/html/holo_registry.html`'s `.chamf`/`.hex`/`.brk` utilities.
// ---------------------------------------------------------------------------

/// CSS `.chamf`/`.chamf-sm` — an octagonal cut-corner panel. Built on
/// Flutter's own [BeveledRectangleBorder] (an exact match for a CSS
/// `clip-path` octagon chamfer), wrapped here only so call sites read like
/// the design token name instead of a raw shape constructor.
BeveledRectangleBorder holoChamfer(double chamfer,
        {Color color = Colors.transparent, double width = 1}) =>
    BeveledRectangleBorder(
      borderRadius: BorderRadius.circular(chamfer),
      side: BorderSide(color: color, width: width),
    );

/// CSS `.brk`/`.bk2`/`.bk3` — four 12x12 corner brackets (2px, two sides
/// each) floating 5px outside the element's bounds. Used only by
/// `NuPrimaryButton` (R1 — the registry board is the only place `.brk`
/// actually wraps a component; `.chamf` panels elsewhere have no bracket
/// marks despite the component-spec prose mentioning them generically).
class HoloBracketPainter extends CustomPainter {
  final Color color;
  final double opacity;

  const HoloBracketPainter({required this.color, this.opacity = 1});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: color.a * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.butt;
    const len = 12.0;
    const off = 5.0;
    final rect =
        Rect.fromLTWH(-off, -off, size.width + off * 2, size.height + off * 2);

    // Top-left
    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(len, 0), paint);
    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(0, len), paint);
    // Top-right
    canvas.drawLine(
        rect.topRight, rect.topRight + const Offset(-len, 0), paint);
    canvas.drawLine(rect.topRight, rect.topRight + const Offset(0, len), paint);
    // Bottom-right
    canvas.drawLine(
        rect.bottomRight, rect.bottomRight + const Offset(-len, 0), paint);
    canvas.drawLine(
        rect.bottomRight, rect.bottomRight + const Offset(0, -len), paint);
    // Bottom-left
    canvas.drawLine(
        rect.bottomLeft, rect.bottomLeft + const Offset(len, 0), paint);
    canvas.drawLine(
        rect.bottomLeft, rect.bottomLeft + const Offset(0, -len), paint);
  }

  @override
  bool shouldRepaint(covariant HoloBracketPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.opacity != opacity;
}

/// A widget wrapper applying [HoloBracketPainter] outside its [child]'s
/// bounds. `CustomPaint`'s `foregroundPainter` canvas is unclipped by
/// default — a painter free to draw past `[0, size]` (the brackets sit 5px
/// outside) paints there without affecting layout, exactly like the CSS
/// `::before`/`::after` corner marks it matches, which are absolutely
/// positioned and take up no layout space either. (An earlier `OverflowBox`
/// version forced infinite constraints onto a `width: double.infinity`
/// child — fixed by dropping it entirely: `CustomPaint` alone sizes itself
/// to `child` and needs no unconstrained box to paint outside that size.)
class HoloBrackets extends StatelessWidget {
  final Widget child;
  final Color color;
  final double opacity;

  const HoloBrackets({
    super.key,
    required this.child,
    required this.color,
    this.opacity = 1,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: HoloBracketPainter(color: color, opacity: opacity),
      child: child,
    );
  }
}

/// CSS `.choice-card .hex` — a "wide" hexagon (flat top/bottom 25%-75%,
/// pointed left/right): `clip-path:polygon(25% 2%,75% 2%,100% 50%,75%
/// 98%,25% 98%,0% 50%)`. Used by the mode/difficulty card's icon tile.
class HoloWideHexClipper extends CustomClipper<Path> {
  const HoloWideHexClipper();

  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height;
    return Path()
      ..moveTo(w * 0.25, h * 0.02)
      ..lineTo(w * 0.75, h * 0.02)
      ..lineTo(w, h * 0.50)
      ..lineTo(w * 0.75, h * 0.98)
      ..lineTo(w * 0.25, h * 0.98)
      ..lineTo(0, h * 0.50)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// CSS `.rank-badge`/`.vs-mark` — a "tall" hexagon (pointed top/bottom):
/// `clip-path:polygon(50% 0,100% 20%,100% 80%,50% 100%,0 80%,0 20%)`. Used
/// by rank badges (podium) and the duel VS mark.
class HoloTallHexClipper extends CustomClipper<Path> {
  const HoloTallHexClipper();

  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height;
    return Path()
      ..moveTo(w * 0.50, 0)
      ..lineTo(w, h * 0.20)
      ..lineTo(w, h * 0.80)
      ..lineTo(w * 0.50, h)
      ..lineTo(0, h * 0.80)
      ..lineTo(0, h * 0.20)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// CSS ambient layer (O1): a faint hex grid tiled full-bleed, plus one
/// horizontal scan line (`.scanline`, animated by the caller via
/// [scanProgress]) and small floating data ticks. `design/refs/
/// html/holo_registry.html`'s `#hex` SVG pattern element is a 28x48.5 brick of
/// pointed-top hexagon outlines — redrawn here as a `CustomPainter` since
/// Flutter has no SVG-pattern-fill primitive.
class HoloBackgroundPainter extends CustomPainter {
  final Color hexColor;
  final Color scanColor;
  final double scanProgress; // 0..1, top to bottom
  final List<String> ticks;
  final Color tickColor;
  final TextStyle tickStyle;

  HoloBackgroundPainter({
    required this.hexColor,
    required this.scanColor,
    required this.scanProgress,
    this.ticks = const [],
    required this.tickColor,
    required this.tickStyle,
  });

  static const _hexW = 28.0;
  static const _hexH = 48.5;

  void _drawHexOutline(Canvas canvas, Offset center, Paint paint) {
    final w = _hexW * 0.9, h = _hexH * 0.55;
    final path = Path()
      ..moveTo(center.dx, center.dy - h / 2)
      ..lineTo(center.dx + w / 2, center.dy - h / 4)
      ..lineTo(center.dx + w / 2, center.dy + h / 4)
      ..lineTo(center.dx, center.dy + h / 2)
      ..lineTo(center.dx - w / 2, center.dy + h / 4)
      ..lineTo(center.dx - w / 2, center.dy - h / 4)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final hexPaint = Paint()
      ..color = hexColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (double y = -_hexH; y < size.height + _hexH; y += _hexH * 0.75) {
      final rowOffset = ((y / (_hexH * 0.75)).round().isOdd) ? _hexW / 2 : 0.0;
      for (double x = -_hexW; x < size.width + _hexW; x += _hexW) {
        _drawHexOutline(canvas, Offset(x + rowOffset, y), hexPaint);
      }
    }

    final scanY = size.height * scanProgress;
    final scanPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          scanColor.withValues(alpha: 0),
          scanColor,
          scanColor.withValues(alpha: 0)
        ],
      ).createShader(Rect.fromLTWH(0, scanY - 1, size.width, 2));
    canvas.drawRect(Rect.fromLTWH(0, scanY - 1, size.width, 2), scanPaint);

    if (ticks.isNotEmpty) {
      for (var i = 0; i < ticks.length; i++) {
        final tp = TextPainter(
          text: TextSpan(
              text: ticks[i], style: tickStyle.copyWith(color: tickColor)),
          textDirection: TextDirection.ltr,
        )..layout();
        final dy = (size.height * 0.08) + i * (size.height * 0.1);
        tp.paint(canvas, Offset(size.width - tp.width - 8, dy % size.height));
      }
    }
  }

  @override
  bool shouldRepaint(covariant HoloBackgroundPainter oldDelegate) =>
      oldDelegate.scanProgress != scanProgress ||
      oldDelegate.hexColor != hexColor ||
      oldDelegate.scanColor != scanColor;
}

/// CSS `.gauge` (C17): a segmented circular arc ring (36 ticks per
/// component-spec C17) drawn behind the big Orbitron number, draining as
/// [progress] falls from 1 to 0.
class HoloGaugePainter extends CustomPainter {
  final double progress; // 1 = full, 0 = empty
  final Color onColor;
  final Color offColor;
  final int segments;

  const HoloGaugePainter({
    required this.progress,
    required this.onColor,
    required this.offColor,
    this.segments = 36,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 4;
    final onCount = (segments * progress).round();
    final gapAngle = (2 * 3.14159265359) / segments;
    final segLen = gapAngle * 0.7;
    for (var i = 0; i < segments; i++) {
      final start = -3.14159265359 / 2 + i * gapAngle;
      final paint = Paint()
        ..color = i < onCount ? onColor : offColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        segLen,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant HoloGaugePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.onColor != onColor ||
      oldDelegate.offColor != offColor;
}

/// CSS `.scan` (C24): two static concentric rings + a rotating conic-
/// gradient sweep (`conic-gradient(from 0deg, cyan-dim, transparent 35%)`).
class HoloScanRingsPainter extends CustomPainter {
  final double sweepAngle; // radians, animates 0..2pi
  final Color ringColor;
  final Color sweepColor;

  const HoloScanRingsPainter({
    required this.sweepAngle,
    required this.ringColor,
    required this.sweepColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.shortestSide / 2;
    final ringPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, maxR, ringPaint);
    canvas.drawCircle(center, maxR - 16, ringPaint);
    canvas.drawCircle(center, maxR - 32, ringPaint);

    final sweepPaint = Paint()
      ..shader = SweepGradient(
        colors: [sweepColor, sweepColor.withValues(alpha: 0)],
        stops: const [0, 0.35],
        transform: GradientRotation(sweepAngle),
      ).createShader(Rect.fromCircle(center: center, radius: maxR));
    canvas.drawCircle(center, maxR, sweepPaint);
  }

  @override
  bool shouldRepaint(covariant HoloScanRingsPainter oldDelegate) =>
      oldDelegate.sweepAngle != sweepAngle;
}
