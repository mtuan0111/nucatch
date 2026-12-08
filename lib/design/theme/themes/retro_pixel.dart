import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../nu_motion.dart';
import '../nu_theme.dart';
import '../nu_theme_id.dart';

/// Theme E — Retro Pixel, "8-bit, stepped, no easing"
/// (`design/nucatch-design-consistency-rules.md` §3 Theme E + §3b Theme E;
/// fonts/build notes from `design/nucatch-component-spec.md` §3 Theme E).
///
/// FONT DEVIATION (flagged, not resolvable inside this worktree's guardline):
/// the written spec calls for 'Press Start 2P' (display/h1/h2) + 'Silkscreen'
/// (UI). Neither ttf is bundled in `pubspec.yaml`/`assets/fonts/` (unlike
/// Teal Glow/Neon Arcade/Cosmic's Baloo 2+Nunito / Audiowide+Exo 2 / Lexend,
/// which were pre-added) and this worktree's guardline forbids touching
/// `pubspec.yaml` or `assets/`. 'JetBrains Mono' (already registered, already
/// used by `Nu*` elsewhere) is used as the closest available monospace/
/// blocky stand-in for both roles until real pixel-bitmap fonts are added
/// centrally — orchestrator action needed, not fixable from this worktree.
const _displayFontFamily = 'JetBrains Mono';
const _uiFontFamily = 'JetBrains Mono';

// Palette — `design/refs/html/pixel_registry.html` `:root` custom properties,
// identical to the written Theme Lock E block (no HTML/spec conflict here).
const _bg = Color(0xFF0A140F);
const _panel = Color(0xFF132619);
const _panelDigit = Color(0xFF1F3A26);
const _ditherDark = Color(0xFF0F2016); // dithered band's dark checker tile
const _lime = Color(0xFF8BE04E);
const _orange = Color(0xFFFF9A2E);
const _sky = Color(0xFF4CC3FF);
const _red = Color(0xFFFF4D4D);
const _text = Color(0xFFF2FFE9);
const _muted = Color(0xFF8FB38A);
const _black = Color(0xFF000000);

// `onX` text colors used on filled lime/orange/sky/red surfaces — sampled
// from the registry's own per-surface `color:` overrides (`.pbtn`,
// `.d-easy`/`.d-medium`/`.d-hard`/`.d-extreme`, `.c-solo`/`.c-combat`), not a
// single derived role: Retro Pixel picks dark-on-light vs white-on-red by
// surface, same as the HTML.
const _onLime = Color(0xFF0A1A0E);
const _onOrange = Color(0xFF1A0D00);
const _onSky = Color(0xFF001A2A);
const _onRed = Color(0xFFFFFFFF);

Gradient _flat(Color c) => LinearGradient(colors: [c, c]);

/// The surface → text-color pairing above, exposed for widgets that cycle a
/// button/tile through lime/orange/sky/red fills (component-spec §3 Theme E
/// C06/C08: "colors cycle lime / orange / sky / red") and need the matching
/// on-color per fill, same as the HTML registry's own per-surface overrides.
Color retroPixelOnColor(NuTheme theme, Color fill) {
  if (fill == theme.secondary) return _onOrange; // orange
  if (fill == theme.tertiary || fill == theme.info) return _onSky; // sky
  if (fill == theme.error || fill == theme.extreme) return _onRed; // red
  return _onLime; // lime / primary / success / easy — dark-on-light default
}

class RetroPixelTheme extends NuTheme {
  RetroPixelTheme()
      : super(
          id: NuThemeId.retroPixel,
          name: 'Retro Pixel',
          background: _flat(_bg),
          gradGlass: _flat(_panel),
          primary: _lime,
          onPrimary: _onLime,
          primaryContainer: Color.lerp(_lime, _black, 0.75)!,
          onPrimaryContainer: _lime,
          secondary: _orange,
          secondaryContainer: Color.lerp(_orange, _black, 0.75)!,
          tertiary: _sky,
          tertiaryContainer: Color.lerp(_sky, _black, 0.75)!,
          onTertiaryContainer: _sky,
          error: _red,
          surfaceDim: Color.lerp(_bg, _black, 0.3)!,
          surface: _panel,
          surfaceBright: _panelDigit,
          containerLow: _ditherDark,
          container: _panel,
          containerHigh: _panelDigit,
          onSurface: _text,
          onSurfaceVariant: _muted,
          energy: _orange,
          gold: _orange,
          success: _lime,
          primaryBright: Color.lerp(_lime, Colors.white, 0.3)!,
          muted: _muted,
          empty: _panelDigit,
          track: _panelDigit,
          vsHot: _red,
          info: _sky,
          infoContainer: Color.lerp(_sky, _black, 0.7)!,
          easy: _lime,
          medium: _sky,
          hard: _orange,
          extreme: _red,
          gradEasy: _flat(_lime),
          gradMedium: _flat(_sky),
          gradHard: _flat(_orange),
          gradExtreme: _flat(_red),
          gradPrimary: _flat(_lime),
          gradPrimaryPressed: _flat(Color.lerp(_lime, _black, 0.25)!),
          edgePrimary: _black,
          gradSecondary: _flat(_orange),
          edgeSecondary: _black,
          gradLink: _flat(_text),
          edgeLink: _black,
          gradKey: _flat(_panelDigit),
          gradKeyPressed: _flat(Color.lerp(_panelDigit, _black, 0.3)!),
          gradKeyFn: _flat(_lime),
          edgeKey: _black,
          gradSuccess: _flat(_lime),
          edgeSuccess: _black,
          gradCombat: _flat(_sky),
          edgeCombat: _black,
          glowPrimary: _lime,
          glowTertiary: _sky,
          glowGold: _orange,
          outline: _black,
          outlineVariant: _black,
          shadowElevation: _black,
          radarFillPrimary: _panelDigit,
          radarRingPrimary: _lime,
          radarGlowPrimary: _lime,
          radarSweepPrimary: _lime,
          radarFillTertiary: _panelDigit,
          radarRingTertiary: _sky,
          radarGlowTertiary: _sky,
          radarSweepTertiary: _sky,
          display: const TextStyle(
            fontFamily: _displayFontFamily,
            fontSize: 56,
            height: 64 / 56,
            fontWeight: FontWeight.w700,
            color: _lime,
            fontFeatures: [FontFeature.tabularFigures()],
            shadows: [Shadow(color: _black, offset: Offset(2, 2))],
          ),
          h1: const TextStyle(
            fontFamily: _displayFontFamily,
            fontSize: 18,
            height: 1.6,
            fontWeight: FontWeight.w700,
            color: _lime,
            shadows: [Shadow(color: _black, offset: Offset(2, 2))],
          ),
          h2: const TextStyle(
            fontFamily: _displayFontFamily,
            fontSize: 13,
            height: 1.5,
            fontWeight: FontWeight.w700,
            color: _text,
          ),
          body: const TextStyle(
            fontFamily: _uiFontFamily,
            fontSize: 15,
            height: 22 / 15,
            fontWeight: FontWeight.w500,
            color: _text,
          ),
          label: const TextStyle(
            fontFamily: _uiFontFamily,
            fontSize: 13,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: _text,
            letterSpacing: 1,
          ),
          caption: const TextStyle(
            fontFamily: _uiFontFamily,
            fontSize: 12,
            height: 1.4,
            fontWeight: FontWeight.w500,
            color: _muted,
          ),
          labelUppercase: true,
          radiusButton: 0,
          radiusCard: 0,
          radiusKey: 0,
          edgeShadowDepth: 4,
          innerHighlightOpacity: 0.4,
          outlineWidth: 2,
          glowBlurMin: 0,
          glowBlurMax: 0,
        );
}

final NuTheme retroPixelTheme = RetroPixelTheme();

/// Hard, un-eased step function (rules §3b Theme E: "8-bit, stepped, no
/// easing" — every object row cites `StepCurve`). Quantizes `t` into
/// [steps] flat plateaus so animations jump frame-to-frame instead of
/// easing, matching the CSS reference's `steps(1)` blink keyframe and the
/// motion table's `12 fps`/`30 fps`/stepped-wipe rows.
class StepCurve extends Curve {
  final int steps;
  const StepCurve([this.steps = 8]);

  @override
  double transformInternal(double t) => (t * steps).floor() / steps;
}

class RetroPixelMotion extends NuMotion {
  const RetroPixelMotion()
      : super(
          enter: const Duration(milliseconds: 250), // O4 stepped row wipe
          press: const Duration(milliseconds: 50), // O5 "1 frame", no easing
          release: const Duration(milliseconds: 80),
          numberIn: const Duration(milliseconds: 80), // O6 "80ms/char"
          feedback: const Duration(milliseconds: 400), // O7
          reward: const Duration(milliseconds: 600), // O13
          ctaPulse: const Duration(milliseconds: 500), // O3 blink
          ambient: const Duration(seconds: 12), // O1 "12 fps stepping"
          enterCurve: const StepCurve(8),
          pressCurve: const StepCurve(1),
          numberCurve: const StepCurve(1),
          screenCurve: const StepCurve(6),
          ctaPulseCurve: const StepCurve(2),
          stepped: true,
          ambientParticles: 24,
        );
}

final NuMotion retroPixelMotion = RetroPixelMotion();

// ---------------------------------------------------------------------------
// Shared Retro Pixel rendering primitives.
//
// Every `case NuThemeId.retroPixel:` arm across `lib/design/widgets/*.dart`
// composes its look from these instead of re-deriving the notch/bevel/hard-
// shadow recipe per widget (component-spec §3 Theme E: "stepped-corner
// rectangle…2px black outline, 2px top/left light bevel, 2px bottom/right
// dark bevel, hard shadow"). Kept in the theme file (not a widget file) so
// the guardline's "new case arms only" boundary stays about *using* these,
// not re-implementing them per widget.
// ---------------------------------------------------------------------------

/// Hard-edged rectangle with a square notch cut from each corner — the
/// "stepped pixel corners" silhouette component-spec §3 Theme E calls for on
/// C02/C05/C06/C08 instead of a rounded [BorderRadius]. Strokes with [side]
/// only (no antialiasing feel: callers pick integer-ish notch/width values).
class PixelNotchedBorder extends OutlinedBorder {
  final double notch;

  const PixelNotchedBorder({this.notch = 4, super.side = BorderSide.none});

  @override
  PixelNotchedBorder copyWith({BorderSide? side, double? notch}) =>
      PixelNotchedBorder(notch: notch ?? this.notch, side: side ?? this.side);

  Path _notchedPath(Rect rect, double notch) {
    if (rect.isEmpty) return Path();
    final n = notch.clamp(0, rect.shortestSide / 2);
    return Path()
      ..moveTo(rect.left + n, rect.top)
      ..lineTo(rect.right - n, rect.top)
      ..lineTo(rect.right, rect.top + n)
      ..lineTo(rect.right, rect.bottom - n)
      ..lineTo(rect.right - n, rect.bottom)
      ..lineTo(rect.left + n, rect.bottom)
      ..lineTo(rect.left, rect.bottom - n)
      ..lineTo(rect.left, rect.top + n)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _notchedPath(rect.deflate(side.width), notch - side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _notchedPath(rect, notch);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width <= 0) return;
    canvas.drawPath(
      _notchedPath(rect.deflate(side.width / 2), notch),
      side.toPaint()..style = PaintingStyle.stroke,
    );
  }

  @override
  ShapeBorder scale(double t) =>
      PixelNotchedBorder(notch: notch * t, side: side.scale(t));
}

/// The "2px top/left light bevel, 2px bottom/right dark bevel" inset lines
/// every raised Retro Pixel surface draws inside its outline
/// (component-spec §3 Theme E C05/C16). A flat overlay, not a gradient —
/// "no smooth gradients or glows" (Theme Lock E).
class PixelBevelPainter extends CustomPainter {
  final Color light;
  final Color dark;
  final double width;
  final double inset;

  const PixelBevelPainter({
    required this.light,
    required this.dark,
    this.width = 2,
    this.inset = 2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(
      inset,
      inset,
      math.max(size.width - inset * 2, 0),
      math.max(size.height - inset * 2, 0),
    );
    final lightPaint = Paint()
      ..color = light
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    final darkPaint = Paint()
      ..color = dark
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    canvas.drawLine(r.topLeft, r.topRight, lightPaint);
    canvas.drawLine(r.topLeft, r.bottomLeft, lightPaint);
    canvas.drawLine(r.bottomLeft, r.bottomRight, darkPaint);
    canvas.drawLine(r.topRight, r.bottomRight, darkPaint);
  }

  @override
  bool shouldRepaint(covariant PixelBevelPainter oldDelegate) =>
      oldDelegate.light != light ||
      oldDelegate.dark != dark ||
      oldDelegate.width != width ||
      oldDelegate.inset != inset;
}

/// Shared chrome for every beveled pixel panel/button/card/dialog — notched
/// (or plain, when [notch] is 0) hard outline + flat fill + inset bevel +
/// hard offset shadow that collapses and translates the whole chrome by
/// [shadowDepth] when [pressed] ("O5: bevel inverts (no scale) … shadow
/// disappears", rules §3b Theme E O3/O5). No animation lives here — callers
/// drive [pressed] from their own state/controller so the 1-frame, un-eased
/// press timing (`NuMotion.press`) stays theirs to own.
class PixelChrome extends StatelessWidget {
  final Widget? child;
  final Color fill;
  final Color outline;
  final double outlineWidth;
  final double notch;
  final double shadowDepth;
  final Color shadowColor;
  final bool pressed;
  final bool bevel;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final AlignmentGeometry alignment;

  const PixelChrome({
    super.key,
    this.child,
    required this.fill,
    required this.outline,
    this.outlineWidth = 2,
    this.notch = 4,
    this.shadowDepth = 4,
    this.shadowColor = const Color(0xFF000000),
    this.pressed = false,
    this.bevel = true,
    this.padding = EdgeInsets.zero,
    this.width,
    this.height,
    this.constraints,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final offset = pressed ? shadowDepth : 0.0;
    return Transform.translate(
      offset: Offset(offset, offset),
      child: Container(
        width: width,
        height: height,
        constraints: constraints,
        decoration: ShapeDecoration(
          color: fill,
          shape: PixelNotchedBorder(
            notch: notch,
            side: BorderSide(color: outline, width: outlineWidth),
          ),
          shadows: (pressed || shadowDepth <= 0)
              ? const []
              : [
                  BoxShadow(
                    offset: Offset(shadowDepth, shadowDepth),
                    color: shadowColor,
                  ),
                ],
        ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            if (bevel)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: PixelBevelPainter(
                      light: Colors.white.withValues(alpha: 0.35),
                      dark: Colors.black.withValues(alpha: 0.45),
                      inset: outlineWidth,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: padding,
              child: Align(alignment: alignment, child: child),
            ),
          ],
        ),
      ),
    );
  }
}

/// A plain on/off blink loop (period = [period], 50% duty) for the primary
/// CTA's "▶" cue (O3), a terminal cursor, or "SEARCHING…" dots (O11) — all
/// specified as hard on/off blinking, never a fade. Stops entirely (holds
/// visible) when [enabled] is false, per rule R12.
class PixelBlink extends StatefulWidget {
  final Widget child;
  final Duration period;
  final bool enabled;

  const PixelBlink({
    super.key,
    required this.child,
    required this.period,
    this.enabled = true,
  });

  @override
  State<PixelBlink> createState() => _PixelBlinkState();
}

class _PixelBlinkState extends State<PixelBlink>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.period);
    _sync();
  }

  @override
  void didUpdateWidget(covariant PixelBlink oldWidget) {
    super.didUpdateWidget(oldWidget);
    _c.duration = widget.period;
    _sync();
  }

  void _sync() {
    if (widget.enabled && !_c.isAnimating) {
      _c.repeat();
    } else if (!widget.enabled && _c.isAnimating) {
      _c
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) =>
          Opacity(opacity: _c.value < 0.5 ? 1 : 0, child: widget.child),
    );
  }
}

/// C13/C17/C19 "segmented pixel bar" — [segments] flat blocks with hairline
/// gaps, the first `value * segments` lit [onColor], the rest [offColor]
/// (rules §3b Theme E O6/O8/O9: block countdown/progress, no smooth fill).
class PixelSegmentedBar extends StatelessWidget {
  final double value;
  final Color onColor;
  final Color offColor;
  final int segments;
  final double height;
  final double gap;

  const PixelSegmentedBar({
    super.key,
    required this.value,
    required this.onColor,
    required this.offColor,
    this.segments = 10,
    this.height = 12,
    this.gap = 2,
  });

  @override
  Widget build(BuildContext context) {
    final lit = (value.clamp(0, 1) * segments).round();
    return Row(
      children: List.generate(segments, (i) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i == segments - 1 ? 0 : gap),
            height: height,
            color: i < lit ? onColor : offColor,
          ),
        );
      }),
    );
  }
}

/// C01 ambient layer — whole-pixel starfield (2×2 blinking squares) over a
/// dithered checkerboard band along the bottom, matching the registry's
/// `pixel starfield, dithered gradients` background motif. [scrollSteps] is
/// a whole-pixel-stepped offset (O1: "slow 1px-step parallax"), not a smooth
/// scroll — callers drive it from a stepped ticker or pass 0 for a static
/// frame (e.g. golden tests).
class PixelStarfieldPainter extends CustomPainter {
  final Color starColor;
  final Color ditherColor;
  final int seed;
  final double scrollSteps;

  const PixelStarfieldPainter({
    required this.starColor,
    required this.ditherColor,
    this.seed = 7,
    this.scrollSteps = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final starPaint = Paint()..color = starColor;
    const count = 70;
    for (var i = 0; i < count; i++) {
      final x = (rnd.nextDouble() * size.width).floorToDouble();
      final baseY = rnd.nextDouble() * size.height;
      final y = ((baseY + scrollSteps) % size.height).floorToDouble();
      final s = rnd.nextBool() ? 2.0 : 1.0;
      canvas.drawRect(Rect.fromLTWH(x, y, s, s), starPaint);
    }

    const cell = 4.0;
    final ditherPaint = Paint()..color = ditherColor;
    final bandTop = (size.height * 0.86 / cell).floorToDouble() * cell;
    for (double y = bandTop; y < size.height; y += cell) {
      for (double x = 0; x < size.width; x += cell) {
        final on = (((x / cell).floor() + (y / cell).floor()) % 2) == 0;
        if (on) canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), ditherPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant PixelStarfieldPainter oldDelegate) =>
      oldDelegate.scrollSteps != scrollSteps ||
      oldDelegate.starColor != starColor ||
      oldDelegate.ditherColor != ditherColor;
}

/// C29 — a dashed (not solid) 2px rule, the only divider style Theme E's
/// spec lists.
class PixelDashPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final double dash;
  final double gap;

  const PixelDashPainter({
    required this.color,
    this.thickness = 2,
    this.dash = 4,
    this.gap = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(math.min(x + dash, size.width), size.height / 2),
        paint,
      );
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant PixelDashPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.thickness != thickness;
}

/// Square, grid-snapped particles for C25's "sparkle pixels"/"pixel
/// confetti" and O7's correct-answer coin sparkle — the pixel-art equivalent
/// of [NuReward]'s round confetti, fixed-seed so goldens stay deterministic.
class PixelSquareParticlesPainter extends CustomPainter {
  final List<Color> colors;
  final double progress;
  final int count;
  final int seed;

  const PixelSquareParticlesPainter({
    required this.colors,
    this.progress = 1,
    this.count = 18,
    this.seed = 3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final center = size.center(Offset.zero);
    for (var i = 0; i < count; i++) {
      final angle = rnd.nextDouble() * 2 * math.pi;
      final dist = rnd.nextDouble() * size.shortestSide / 2 * progress;
      final cell = rnd.nextBool() ? 4.0 : 6.0;
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * dist;
      final snapped = Offset(
        (pos.dx / cell).floorToDouble() * cell,
        (pos.dy / cell).floorToDouble() * cell,
      );
      final paint = Paint()..color = colors[i % colors.length];
      canvas.drawRect(Rect.fromLTWH(snapped.dx, snapped.dy, cell, cell), paint);
    }
  }

  @override
  bool shouldRepaint(covariant PixelSquareParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Big blocky digits with a hard 2px black outline (C17: "lime with black
/// outline") — a stroked copy of the same text painted behind the filled
/// copy, since `Shadow` can't produce a crisp outline.
class PixelOutlinedText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color outlineColor;
  final double outlineWidth;

  const PixelOutlinedText({
    super.key,
    required this.text,
    required this.style,
    required this.outlineColor,
    this.outlineWidth = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = outlineWidth
              ..color = outlineColor,
          ),
        ),
        Text(text, style: style),
      ],
    );
  }
}
