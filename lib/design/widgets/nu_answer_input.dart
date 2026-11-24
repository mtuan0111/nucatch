import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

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

  /// Clay Toy's O7 "Wrong: rotational wobble ±6°" (rules §3b Theme C) —
  /// one-shot, triggered the same way [_burstController] is for Cosmic's
  /// correct burst, just on the wrong transition instead.
  late final AnimationController _wobbleController;

  @override
  void initState() {
    super.initState();
    _cursorController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _burstController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _wobbleController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    if (widget.status == NuAnswerStatus.correct) {
      _burstController.forward();
    } else if (widget.status == NuAnswerStatus.wrong) {
      _wobbleController.forward();
    }
  }

  @override
  void didUpdateWidget(NuAnswerInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (MediaQuery.disableAnimationsOf(context)) return;
    final isBoldSwiss =
        Theme.of(context).extension<NuTheme>()!.id == NuThemeId.boldSwiss;
    // Bold Swiss (O7) plays this same one-shot burst timeline on *both*
    // transitions — "correct: background flips yellow for one beat" and
    // "wrong: duplicate layer jitters" — where every other theme only
    // triggers it entering `correct` (Cosmic's supernova; Teal Glow never
    // reads it at all).
    final triggers = widget.status == NuAnswerStatus.correct ||
        (isBoldSwiss && widget.status == NuAnswerStatus.wrong);
    final wasIdle = oldWidget.status != widget.status;
    if (triggers && wasIdle) {
      _burstController.forward(from: 0);
    }
    if (widget.status == NuAnswerStatus.wrong &&
        oldWidget.status != NuAnswerStatus.wrong &&
        !MediaQuery.disableAnimationsOf(context)) {
      _wobbleController.forward(from: 0);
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
    _wobbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.tealGlow:
      case NuThemeId.christmasNewYear:
        return _buildTealGlow(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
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

  /// C18 — "Giant digits, no box. Correct: background flips yellow for one
  /// beat. Wrong: duplicate layer jitters" (component-spec §3 Theme F;
  /// `swiss_registry.html` `.answer`: bracket-wrapped giant digits + a
  /// small uppercase status caption underneath, no card chrome at rest) —
  /// deliberately NOT Teal Glow/Cosmic's tinted/glass box: no fill, no
  /// border at idle. [_burstController] (0..1, one-shot per
  /// [didUpdateWidget]) drives both one-beat effects here.
  Widget _buildBoldSwiss(NuTheme theme) {
    final (Color digitColor, String suffix, String statusLabel) =
        switch (widget.status) {
      NuAnswerStatus.idle => (theme.onSurface, '', 'Idle'),
      NuAnswerStatus.correct => (theme.success, '', 'Correct'),
      NuAnswerStatus.wrong => (theme.error, '×', 'Wrong'),
    };

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_cursorController, _burstController]),
        builder: (context, _) {
          final burstT = _burstController.value;
          final fading = (1 - burstT).clamp(0.0, 1.0);
          final isWrong = widget.status == NuAnswerStatus.wrong;
          final isCorrect = widget.status == NuAnswerStatus.correct;
          // O7 "wrong: duplicate layer jitters ±6px" — a damped sine shake
          // on a ghost copy of the digits, same misregistration language
          // `NuNumberRing`'s countdown uses elsewhere in this theme.
          final jitterX =
              isWrong ? math.sin(fading * math.pi * 6) * 6 * fading : 0.0;
          return Container(
            height: 110,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            // O7 "correct: background flips to yellow for 1 beat".
            color: isCorrect
                ? theme.primary.withValues(alpha: fading * 0.85)
                : Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    if (isWrong && fading > 0.01)
                      Transform.translate(
                        offset: Offset(jitterX, 0),
                        child: Text(
                          '[${widget.value}$suffix]',
                          style: theme.display.copyWith(
                            fontSize: 48,
                            decoration: TextDecoration.none,
                            color:
                                theme.secondary.withValues(alpha: fading * 0.7),
                          ),
                        ),
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '[',
                          style: theme.display.copyWith(
                            fontSize: 48,
                            decoration: TextDecoration.none,
                            color: theme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                        Text(
                          '${widget.value}$suffix',
                          style: theme.display.copyWith(
                            fontSize: 48,
                            decoration: TextDecoration.none,
                            color: digitColor,
                          ),
                        ),
                        Text(
                          ']',
                          style: theme.display.copyWith(
                            fontSize: 48,
                            decoration: TextDecoration.none,
                            color: theme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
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
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  statusLabel.toUpperCase(),
                  style: theme.caption.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: theme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// C18 — "Inset clay box. Correct: mint glow + characters cheer. Wrong:
  /// coral tint + wobble" (`design/nucatch-component-spec.md` Theme C —
  /// Clay Toy); registry CSS `.answer-box` — height 76 (not the shared
  /// anatomy table's generic 110), radius 28, digits 28px. "Characters
  /// cheer" is a flagged deviation (no Rive asset exists for this pass, see
  /// [NuLogo]'s clay branch for the same limitation) — approximated with a
  /// puff-up scale (rules §3b Theme C O7, T7). Wrong = coral tint + the
  /// ±6° rotational wobble the rules call for, via [_wobbleController].
  Widget _buildClayToy(NuTheme theme) {
    final correct = widget.status == NuAnswerStatus.correct;
    final wrong = widget.status == NuAnswerStatus.wrong;
    final fill = wrong ? const Color(0xFFFFE4DC) : theme.surface;
    final textColor =
        correct ? theme.edgePrimary : (wrong ? theme.error : theme.onSurface);

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _wobbleController,
        builder: (context, child) {
          final wobbleT = _wobbleController.value;
          final angle = wrong
              ? math.sin(wobbleT * math.pi * 3) * (1 - wobbleT) * 0.10
              : 0.0;
          return Transform.rotate(angle: angle, child: child);
        },
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 450),
          curve: Curves.elasticOut,
          tween: Tween(begin: correct ? 0.75 : 1.0, end: 1.0),
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Container(
            height: 76,
            constraints: const BoxConstraints(minWidth: 150),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: theme.onSurface.withValues(alpha: 0.14),
                  blurRadius: 7,
                  offset: const Offset(3, 3),
                ),
                const BoxShadow(
                  color: Color(0xB3FFFFFF),
                  blurRadius: 7,
                  offset: Offset(-3, -3),
                ),
                if (correct)
                  BoxShadow(
                    color: theme.primary.withValues(alpha: 0.45),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.value,
                  style: theme.display.copyWith(
                    fontSize: 28,
                    color: textColor,
                    decoration: wrong ? TextDecoration.lineThrough : null,
                    decorationColor: textColor,
                    decorationThickness: 3,
                  ),
                ),
                if (correct) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.check_circle, color: textColor, size: 22),
                ] else if (wrong) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.cancel, color: textColor, size: 22),
                ],
                if (widget.status == NuAnswerStatus.idle)
                  AnimatedBuilder(
                    animation: _cursorController,
                    builder: (context, _) => Opacity(
                      opacity: _cursorController.value,
                      child: Container(
                        width: 4,
                        height: 32,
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
    );
  }

  /// C18 — "Ruled line with handwriting. Correct: green check drawn.
  /// Wrong: red cross scribble" (component-spec §3 Theme G). Registry
  /// `.answer-box`: no box/fill at all — just a 3px ink bottom rule, the
  /// digits in the display font, and a small caption-size status line
  /// below (not built here — the caller renders its own status text
  /// elsewhere; this widget only ever showed the digits + cursor/icon).
  Widget _buildDoodleNotebook(NuTheme theme) {
    final (Color textColor, bool strike) = switch (widget.status) {
      NuAnswerStatus.idle => (theme.onSurface, false),
      NuAnswerStatus.correct => (theme.success, false),
      NuAnswerStatus.wrong => (theme.error, true),
    };

    return RepaintBoundary(
      child: Container(
        height: 110,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.outline, width: 3)),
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
                decorationStyle: TextDecorationStyle.wavy,
                decorationColor: textColor,
                decorationThickness: 3,
              ),
            ),
            if (widget.status == NuAnswerStatus.correct) ...[
              const SizedBox(width: 10),
              Icon(Icons.check, color: textColor, size: 28),
            ] else if (widget.status == NuAnswerStatus.wrong) ...[
              const SizedBox(width: 10),
              Icon(Icons.close, color: textColor, size: 28),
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

  /// C18 — "Dark box, cyan outline. Correct: cyan fill flash. Wrong: magenta
  /// outline + RGB-split jitter" (component-spec §3 Theme B C18); HTML
  /// `.answer-box`: `background:rgba(11,4,32,.75)`, 2px cyan border;
  /// correct = cyan border/fill/digits + glow; wrong = magenta border/fill/
  /// digits with a static cyan/magenta offset-shadow standing in for the
  /// RGB-split jitter (motion O7's shader/3-layer-text version is a bigger
  /// lift than this resting-frame audit covers).
  Widget _buildNeonArcade(NuTheme theme) {
    final (Color borderColor, Color fill, Color textColor, bool strike) =
        switch (widget.status) {
      NuAnswerStatus.idle => (
          theme.primary,
          theme.surfaceDim.withValues(alpha: 0.75),
          theme.onSurface,
          false,
        ),
      NuAnswerStatus.correct => (
          theme.primary,
          theme.primary.withValues(alpha: 0.08),
          theme.primary,
          false,
        ),
      NuAnswerStatus.wrong => (
          theme.energy,
          theme.energy.withValues(alpha: 0.06),
          theme.energy,
          true,
        ),
    };
    final wrong = widget.status == NuAnswerStatus.wrong;

    return RepaintBoundary(
      child: Container(
        height: 110,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: borderColor, width: theme.outlineWidth),
          borderRadius: BorderRadius.circular(theme.radiusCard),
          boxShadow: widget.status == NuAnswerStatus.correct
              ? [
                  BoxShadow(
                      color: theme.primary.withValues(alpha: 0.6),
                      blurRadius: theme.glowBlurMax * 0.75),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.value,
              style: theme.display.copyWith(
                fontSize: 48,
                color: textColor,
                shadows: wrong
                    ? [
                        Shadow(
                            color: theme.primary.withValues(alpha: 0.7),
                            offset: const Offset(-2, 0)),
                        Shadow(
                            color: theme.energy.withValues(alpha: 0.7),
                            offset: const Offset(2, 0)),
                      ]
                    : null,
                decoration: strike ? TextDecoration.lineThrough : null,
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

  /// C18 — "Chamfered readout" (`design/nucatch-component-spec.md` Theme
  /// H). Registry `.answer-box`/`.correct`/`.wrong` resolve to a flat
  /// success-green / alert-red border+text+fill, not the prose's "lock-on
  /// reticle"/"glitch" extras (R1: no board cell actually draws those) —
  /// matched to the rendered swatches instead.
  Widget _buildHoloHud(NuTheme theme) {
    final (Color fill, Color border, Color textColor, bool strike) =
        switch (widget.status) {
      NuAnswerStatus.idle => (
          Colors.white.withValues(alpha: 0.02),
          theme.outline,
          theme.onSurface,
          false,
        ),
      NuAnswerStatus.correct => (
          theme.success.withValues(alpha: 0.08),
          theme.success,
          theme.success,
          false,
        ),
      NuAnswerStatus.wrong => (
          theme.error.withValues(alpha: 0.08),
          theme.error,
          theme.error,
          true,
        ),
    };

    return RepaintBoundary(
      child: Container(
        height: 110,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: fill,
          shape: holoChamfer(theme.radiusKey, color: border, width: 1.5),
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
