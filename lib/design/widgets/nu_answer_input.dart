import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';

/// `design/nucatch-component-spec.md` §2 C18: "typed digits + cursor;
/// status: idle, correct, wrong".
enum NuAnswerStatus { idle, correct, wrong }

/// C18 — the recall-phase typed-answer box (component-spec §2/§3 C18:
/// "h 110").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C18 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuAnswerInput extends StatefulWidget {
  final String value;
  final NuAnswerStatus status;

  const NuAnswerInput({
    super.key,
    required this.value,
    this.status = NuAnswerStatus.idle,
  });

  @override
  State<NuAnswerInput> createState() => _NuAnswerInputState();
}

class _NuAnswerInputState extends State<NuAnswerInput>
    with TickerProviderStateMixin {
  late final AnimationController _cursorController;

  /// O7 — "Correct: supernova burst" (Cosmic only; one-shot, not looping).
  late final AnimationController _burstController;

  @override
  void initState() {
    super.initState();
    _cursorController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _burstController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    if (widget.status == NuAnswerStatus.correct) {
      _burstController.forward();
    }
  }

  @override
  void didUpdateWidget(NuAnswerInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == NuAnswerStatus.correct &&
        oldWidget.status != NuAnswerStatus.correct &&
        !MediaQuery.disableAnimationsOf(context)) {
      _burstController.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      if (_cursorController.isAnimating) {
        _cursorController
          ..stop()
          ..value = 1;
      }
    } else if (!_cursorController.isAnimating) {
      _cursorController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _cursorController.dispose();
    _burstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme);
      default:
        throw UnimplementedError(
            'NuAnswerInput for ${theme.id} is not implemented yet.');
    }
  }

  /// C18 — "Black box, lime border. Correct: coin sparkle sprite. Wrong:
  /// red flash frames" (`design/nucatch-component-spec.md` Theme E C18).
  /// Reuses [_burstController] (driven the same way as Cosmic's supernova)
  /// for the correct sparkle burst via [PixelSquareParticlesPainter].
  Widget _buildRetroPixel(NuTheme theme) {
    final (Color border, Color textColor, bool strike) =
        switch (widget.status) {
      NuAnswerStatus.idle => (theme.primary, theme.primary, false),
      NuAnswerStatus.correct => (theme.primary, theme.primary, false),
      NuAnswerStatus.wrong => (theme.error, theme.error, true),
    };
    final burst = widget.status == NuAnswerStatus.correct;

    return RepaintBoundary(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          PixelChrome(
            fill: Colors.black,
            outline: border,
            outlineWidth: theme.outlineWidth,
            notch: 0,
            shadowDepth: 0,
            bevel: false,
            height: 110,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PixelOutlinedText(
                  text: widget.value,
                  style: theme.display.copyWith(
                    fontSize: 48,
                    color: textColor,
                    decoration: strike ? TextDecoration.lineThrough : null,
                    decorationColor: textColor,
                    decorationThickness: 3,
                  ),
                  outlineColor: Colors.black,
                ),
                if (widget.status == NuAnswerStatus.correct) ...[
                  const SizedBox(width: 10),
                  Icon(Icons.check_circle, color: textColor, size: 28),
                ] else if (widget.status == NuAnswerStatus.wrong) ...[
                  const SizedBox(width: 10),
                  Icon(Icons.cancel, color: textColor, size: 28),
                ],
                if (widget.status == NuAnswerStatus.idle)
                  AnimatedBuilder(
                    animation: _cursorController,
                    builder: (context, _) => Opacity(
                      opacity: _cursorController.value < 0.5 ? 0 : 1,
                      child: Container(
                        width: 6,
                        height: 44,
                        margin: const EdgeInsets.only(left: 4),
                        color: theme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (burst)
            // Unlike Cosmic's expanding supernova rings, this burst never
            // needs to paint past the box's own bounds — a plain
            // `Positioned.fill` + `CustomPaint` sized to whatever the Stack
            // gives it, no `OverflowBox` override. (`OverflowBox` with a
            // literal `maxWidth` smaller than the ambient tight width — as
            // this answer box reliably is on a real gameplay screen — would
            // build an invalid `BoxConstraints(minWidth > maxWidth)`.)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _burstController,
                  builder: (context, _) => CustomPaint(
                    painter: PixelSquareParticlesPainter(
                      colors: [theme.primary, theme.secondary],
                      progress: _burstController.value,
                      count: 16,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Rules §3b object O7 ("correct: supernova burst. wrong: number dims
  /// and drifts away") on top of a frosted-glass box (same family as the
  /// other Cosmic glass conversions this session) instead of Teal Glow's
  /// flat tinted fill.
  Widget _buildCosmic(NuTheme theme) {
    final (Color glowColor, Color accent, Color textColor, bool strike) =
        switch (widget.status) {
      NuAnswerStatus.idle => (
          Colors.transparent,
          theme.primary.withValues(alpha: 0.4),
          theme.onSurface,
          false,
        ),
      NuAnswerStatus.correct => (
          theme.success,
          theme.success,
          theme.success,
          false,
        ),
      NuAnswerStatus.wrong => (
          theme.error,
          theme.error,
          theme.error,
          true,
        ),
    };
    final burst = widget.status == NuAnswerStatus.correct;
    final wrong = widget.status == NuAnswerStatus.wrong;

    return RepaintBoundary(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // O7 — "Wrong: number dims and drifts away" — a real lateral
          // drift (not just a small downward nudge) + a deeper fade.
          AnimatedSlide(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeIn,
            offset: wrong ? const Offset(-0.22, 0.1) : Offset.zero,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 700),
              opacity: wrong ? 0.35 : 1,
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 450),
                curve: Curves.elasticOut,
                tween: Tween(begin: burst ? 0.7 : 1.0, end: 1.0),
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  height: 110,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        theme.surfaceBright.withValues(alpha: 0.55),
                        theme.surfaceDim.withValues(alpha: 0.65),
                      ],
                    ),
                    border: Border.all(color: accent, width: 2),
                    borderRadius: BorderRadius.circular(theme.radiusCard),
                    boxShadow: glowColor == Colors.transparent
                        ? null
                        : [
                            BoxShadow(
                                color: glowColor.withValues(alpha: 0.6),
                                blurRadius: 24,
                                spreadRadius: 2),
                          ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.value,
                        style: theme.display.copyWith(
                          fontSize: 48,
                          color: textColor,
                          decoration:
                              strike ? TextDecoration.lineThrough : null,
                          decorationColor: textColor,
                          decorationThickness: 3,
                        ),
                      ),
                      if (widget.status == NuAnswerStatus.correct) ...[
                        const SizedBox(width: 10),
                        Icon(Icons.check_circle, color: textColor, size: 28),
                      ] else if (widget.status == NuAnswerStatus.wrong) ...[
                        const SizedBox(width: 10),
                        Icon(Icons.cancel, color: textColor, size: 28),
                      ],
                      if (widget.status == NuAnswerStatus.idle)
                        AnimatedBuilder(
                          animation: _cursorController,
                          builder: (context, _) => Opacity(
                            opacity: _cursorController.value,
                            child: Container(
                              width: 4,
                              height: 44,
                              margin: const EdgeInsets.only(left: 4),
                              color: theme.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // O7 — "Correct: supernova burst" — expanding rings + scattered
          // sparks, one-shot (not a looping ambient effect). Positioned.fill
          // + OverflowBox so the painter's own size never grows this
          // widget's own layout footprint (same pattern as NuPrimaryButton's
          // press-dust particles).
          if (burst)
            Positioned.fill(
              child: IgnorePointer(
                child: OverflowBox(
                  maxWidth: 260,
                  maxHeight: 160,
                  child: AnimatedBuilder(
                    animation: _burstController,
                    builder: (context, _) => CustomPaint(
                      size: const Size(260, 140),
                      painter: _SupernovaPainter(
                        t: _burstController.value,
                        color1: theme.success,
                        color2: theme.gold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    // `design/refs/html/teal_registry.html` `.answer-box{background:
    // rgba(1,17,17,.7); border:1.5px solid var(--outline-soft)}`,
    // `.answer-box.correct{background:rgba(77,248,169,.14)}`,
    // `.answer-box.wrong{background:rgba(250,91,147,.12)}` — `surfaceDim`
    // (not plain black) for the idle fill, and lower fill alphas than this
    // used to render.
    final (Color fill, Color border, Color textColor, bool strike) =
        switch (widget.status) {
      NuAnswerStatus.idle => (
          theme.surfaceDim.withValues(alpha: 0.7),
          const Color(0x33FFFFFF),
          theme.onSurface,
          false,
        ),
      NuAnswerStatus.correct => (
          theme.primary.withValues(alpha: 0.14),
          theme.primary,
          theme.energy,
          false,
        ),
      NuAnswerStatus.wrong => (
          theme.tertiary.withValues(alpha: 0.12),
          theme.tertiary,
          theme.tertiary,
          true,
        ),
    };

    return RepaintBoundary(
      child: Container(
        height: 110,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: border, width: 1.5),
          borderRadius: BorderRadius.circular(theme.radiusCard),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.value,
              style: theme.display.copyWith(
                fontSize: 48,
                color: textColor,
                decoration: strike ? TextDecoration.lineThrough : null,
                decorationColor: textColor,
                decorationThickness: 3,
              ),
            ),
            // component-spec §3 Theme A C18 text is silent on icons, but the
            // design artifact's own live-rendered Component Board shows an
            // explicit check/X mark alongside the digits for correct/wrong —
            // additive to the fill/border/strikethrough already built from
            // the spec text (both sources agree independently, so keep all).
            if (widget.status == NuAnswerStatus.correct) ...[
              const SizedBox(width: 10),
              Icon(Icons.check_circle, color: textColor, size: 28),
            ] else if (widget.status == NuAnswerStatus.wrong) ...[
              const SizedBox(width: 10),
              Icon(Icons.cancel, color: textColor, size: 28),
            ],
            if (widget.status == NuAnswerStatus.idle)
              AnimatedBuilder(
                animation: _cursorController,
                builder: (context, _) => Opacity(
                  opacity: _cursorController.value,
                  child: Container(
                    width: 4,
                    height: 44,
                    margin: const EdgeInsets.only(left: 4),
                    color: theme.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// O7 — a one-shot "supernova burst": 3 expanding, fading rings + 8
/// scattered sparks radiating outward, fixed-seed (deterministic for
/// goldens), driven by [t] (0..1, not looping).
class _SupernovaPainter extends CustomPainter {
  final double t;
  final Color color1;
  final Color color2;

  _SupernovaPainter(
      {required this.t, required this.color1, required this.color2});

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final center = size.center(Offset.zero);
    final maxRadius = size.shortestSide * 0.52;
    final fade = (1 - t).clamp(0.0, 1.0);

    for (var i = 0; i < 3; i++) {
      final ringT = (t - i * 0.12).clamp(0.0, 1.0);
      if (ringT <= 0) continue;
      final radius = maxRadius * (0.25 + ringT * 0.75);
      final ringFade = (1 - ringT) * fade;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color =
              (i.isEven ? color1 : color2).withValues(alpha: ringFade * 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 - ringT * 2,
      );
    }

    final rnd = math.Random(11);
    const sparkCount = 8;
    for (var i = 0; i < sparkCount; i++) {
      final angle = (i / sparkCount) * 2 * math.pi + rnd.nextDouble() * 0.4;
      final dist = maxRadius * (0.3 + t * (0.7 + rnd.nextDouble() * 0.3));
      final pos =
          center + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
      final sparkLen = 10.0 * fade;
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        pos - dir * sparkLen,
        pos + dir * sparkLen,
        Paint()
          ..color = (i.isEven ? color2 : color1).withValues(alpha: fade * 0.85)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SupernovaPainter oldDelegate) =>
      oldDelegate.t != t;
}
