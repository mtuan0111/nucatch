import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_reduce_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

/// One-shot visual feedback [NuNumberRing] plays when it changes from
/// [none] to [correct]/[wrong] (`design/HANDOFF_teal_glow.md` step 4: "a
/// short scale/glow pulse on the ring for correct and an error-tint shake
/// for wrong"). The caller flips back to [none] once the feedback has been
/// shown (e.g. on the next turn) — [NuNumberRing] itself doesn't time that
/// out, so the same feedback never silently repeats on an unrelated rebuild.
enum NuRingFeedback { none, correct, wrong }

/// nu.css `--nu-color-track`'s sibling for `NuNumberRing.dc.html`'s own SVG
/// track stroke (`#0C3E3B`) — a one-off literal distinct from
/// `NuTheme.track` (`#123537`, `NuHud`'s progress-bar track), no shared slot.
const _trackColor = Color(0xFF0C3E3B);

/// C17 — the big gameplay number with a countdown-arc ring
/// (`design/canvas/NuNumberRing.dc.html`, `design/canvas/nu.css` `.nu-anim-
/// orbit`): a dark disc, a track ring, a glowing primary arc that sweeps
/// from 12 o'clock as [progress] drains, a slow rotating tick ring, and the
/// number itself in big tabular digits.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C17 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
///
/// Animates itself: changing [progress] tweens the arc smoothly between the
/// old and new value (so a caller can just rebuild on every `TurnBloc` tick
/// without hand-rolling its own animation controller), and the whole widget
/// is wrapped in its own [RepaintBoundary] so that repainting the ring never
/// repaints the rest of the screen.
class NuNumberRing extends StatefulWidget {
  final String value;

  /// Countdown ring fill, 0..1 (1 = full time remaining, 0 = time's up).
  final double progress;
  final double size;
  final NuRingFeedback feedback;

  /// Length of the correct-answer explode (grow + fade). Read once when the
  /// ring is created.
  final Duration explodeDuration;

  /// Kind Miss (idea 2026-12-25-02) — when non-null, the centre shows this
  /// one calm, muted line (e.g. "So close! It was 42") in place of [value];
  /// the arc, the wrong shake and everything else are unchanged. No motion
  /// of its own: the swap is the beat. The single place a miss is shown in
  /// the ring; Not Just Color (2026-12-25-06) puts a small cross at the
  /// start of that same line.
  final String? missNote;

  /// Not Just Color (idea 2026-12-25-06) — screen-reader labels for the
  /// shape cues: the check shown in the centre while [feedback] is
  /// [NuRingFeedback.correct] ([correctLabel]) and the cross at the start
  /// of the [missNote] line ([wrongLabel]). Localized by the caller; when
  /// null the glyph still shows but is hidden from screen readers.
  final String? correctLabel;
  final String? wrongLabel;

  const NuNumberRing({
    super.key,
    required this.value,
    required this.progress,
    required this.size,
    this.feedback = NuRingFeedback.none,
    this.explodeDuration = const Duration(milliseconds: 600),
    this.missNote,
    this.correctLabel,
    this.wrongLabel,
  });

  @override
  State<NuNumberRing> createState() => _NuNumberRingState();
}

class _NuNumberRingState extends State<NuNumberRing>
    with TickerProviderStateMixin {
  late final AnimationController _progressController;
  late Animation<double> _progressAnimation;
  late final AnimationController _orbitController;
  late final AnimationController _feedbackController;
  late final AnimationController _explodeController;

  @override
  void initState() {
    super.initState();
    _progressAnimation = AlwaysStoppedAnimation(widget.progress);
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    // nu.css `--nu-motion-orbit: 18s` — no shared `NuMotion` slot (every
    // other theme's idle loop is a different duration; this one is specific
    // to this single component), transcribed as a literal.
    _orbitController =
        AnimationController(vsync: this, duration: const Duration(seconds: 18));
    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    // Matches Teal Glow's NuMotion.reward (600ms) — a win/reward-reveal-style
    // flourish, longer than the plain correct/wrong feedback window.
    _explodeController = AnimationController(
      vsync: this,
      duration: widget.explodeDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = nuReduceMotion(context);
    if (reduceMotion) {
      if (_orbitController.isAnimating) _orbitController.stop();
    } else if (!_orbitController.isAnimating) {
      _orbitController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant NuNumberRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduceMotion = nuReduceMotion(context);
    if (oldWidget.progress != widget.progress) {
      final from = _progressAnimation.value;
      if (reduceMotion) {
        _progressAnimation = AlwaysStoppedAnimation(widget.progress);
      } else {
        _progressAnimation =
            Tween<double>(begin: from, end: widget.progress).animate(
          CurvedAnimation(parent: _progressController, curve: Curves.easeOut),
        );
        _progressController.forward(from: 0);
      }
    }
    // A newly-arrived value (the next number) always starts fully visible at
    // normal scale, regardless of where the previous number's explode/fade
    // left off — keyed off `value` rather than `feedback` so it doesn't
    // depend on the caller resetting `feedback` back to `none` at any
    // particular time.
    if (oldWidget.value != widget.value) {
      _explodeController.value = 0;
    }
    if (oldWidget.feedback == NuRingFeedback.none &&
        widget.feedback == NuRingFeedback.wrong &&
        !reduceMotion) {
      _feedbackController.forward(from: 0);
    }
    if (oldWidget.feedback == NuRingFeedback.none &&
        widget.feedback == NuRingFeedback.correct &&
        !reduceMotion) {
      _explodeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _orbitController.dispose();
    _feedbackController.dispose();
    _explodeController.dispose();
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
            'NuNumberRing for ${theme.id} is not implemented yet.');
    }
  }

  /// C17 — "Big blocky digits (Press Start 2P 56), lime with black outline;
  /// countdown = segmented block bar" (`design/nucatch-component-spec.md`
  /// Theme E C17) — a square pixel panel instead of Teal Glow/Cosmic's
  /// circular ring, with [PixelSegmentedBar] standing in for the arc.
  /// Reuses the same progress/feedback/explode controllers the shared
  /// state already drives; only the painted shape differs.
  Widget _buildRetroPixel(NuTheme theme) {
    return Semantics(
      container: true,
      label: _semanticsLabel,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _progressController,
              _feedbackController,
              _explodeController,
            ]),
            builder: (context, _) {
              final feedbackT = _feedbackController.value;
              final isWrong = widget.feedback == NuRingFeedback.wrong &&
                  _feedbackController.isAnimating;
              final shakeX = isWrong ? _shakeOffset(feedbackT) : 0.0;
              final explodeT = _explodeController.value;
              final explodeScale = _explodeScale(explodeT);
              final explodeOpacity = _explodeOpacity(explodeT);
              final barColor =
                  Color.lerp(theme.primary, theme.error, isWrong ? 1 : 0)!;
              return Transform.translate(
                offset: Offset(shakeX, 0),
                child: PixelChrome(
                  fill: theme.container,
                  outline: theme.outline,
                  outlineWidth: theme.outlineWidth,
                  notch: 0,
                  shadowDepth: 0,
                  bevel: false,
                  width: widget.size,
                  height: widget.size,
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _centreOr(
                          theme,
                          child: ExcludeSemantics(
                            child: Opacity(
                              opacity: explodeOpacity,
                              child: Transform.scale(
                                scale: explodeScale,
                                child: SizedBox(
                                  width: widget.size * 0.78,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: PixelOutlinedText(
                                      text: widget.value,
                                      style: theme.display.copyWith(
                                        fontSize: widget.size * 0.365,
                                        decoration: TextDecoration.none,
                                      ),
                                      outlineColor: Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      PixelSegmentedBar(
                        value: _progressAnimation.value,
                        onColor: barColor,
                        offColor: theme.containerHigh,
                        height: 8,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// C17 — "Squishy clay digits (Fredoka 700 + inner shading via gradient
  /// ShaderMask mint→darker), countdown = pastel donut ring deflating"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry
  /// `<svg>` markup — a flat clay disc, a plain (no blur/glow) mint arc
  /// over a `theme.outline` track, and a vertical mint→mint-rim gradient
  /// clipped to the digit text. No rotating tick ring (Clay Toy's O6 row
  /// only calls for the drain arc, not Cosmic's separate orbit motif), so
  /// [_orbitController] runs but isn't painted here.
  Widget _buildClayToy(NuTheme theme) {
    return Semantics(
      container: true,
      label: _semanticsLabel,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _progressController,
              _feedbackController,
              _explodeController,
            ]),
            builder: (context, _) {
              final feedbackT = _feedbackController.value;
              final isWrong = widget.feedback == NuRingFeedback.wrong &&
                  _feedbackController.isAnimating;
              final shakeX = isWrong ? _shakeOffset(feedbackT) : 0.0;
              final explodeT = _explodeController.value;
              final explodeScale = _explodeScale(explodeT);
              final explodeOpacity = _explodeOpacity(explodeT);
              return Transform.translate(
                offset: Offset(shakeX, 0),
                child: CustomPaint(
                  painter: _ClayRingPainter(
                    progress: _progressAnimation.value,
                    wrongTint: isWrong ? (1 - feedbackT).clamp(0.0, 1.0) : 0.0,
                    discColor: theme.container,
                    trackColor: theme.outline,
                    arcColor: theme.primary,
                    errorColor: theme.error,
                  ),
                  child: _centreOr(
                    theme,
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: explodeOpacity,
                        child: Transform.scale(
                          scale: explodeScale,
                          child: SizedBox(
                            width: widget.size * 0.78,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: ShaderMask(
                                blendMode: BlendMode.srcIn,
                                shaderCallback: (bounds) => LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    theme.primaryBright,
                                    theme.edgePrimary,
                                  ],
                                ).createShader(bounds),
                                child: Text(
                                  widget.value,
                                  style: theme.display.copyWith(
                                    fontSize: widget.size * 0.365,
                                    decoration: TextDecoration.none,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// C17 — "Handwritten blue-ink digits... circled by a pencil loop (the
  /// countdown erases it)" (component-spec §3 Theme G). Registry
  /// `.countdown`: a tilted, slightly elliptical hand-drawn ring (no
  /// disc/track fill, no glow) with the number in the display font —
  /// deliberately NOT Teal Glow's dark disc + glossy glow arc. The ring's
  /// "wobble" is the registry's own tilt + elliptical radii (same
  /// asymmetric-shape convention documented in `doodle_notebook.dart`),
  /// not a per-frame jittered path.
  Widget _buildDoodleNotebook(NuTheme theme) {
    return Semantics(
      container: true,
      label: _semanticsLabel,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge(
                [_progressController, _feedbackController, _explodeController]),
            builder: (context, _) {
              final feedbackT = _feedbackController.value;
              final isWrong = widget.feedback == NuRingFeedback.wrong &&
                  _feedbackController.isAnimating;
              final shakeX = isWrong ? _shakeOffset(feedbackT) : 0.0;
              final explodeT = _explodeController.value;
              final explodeScale = _explodeScale(explodeT);
              final explodeOpacity = _explodeOpacity(explodeT);
              final ringColor = switch (widget.feedback) {
                NuRingFeedback.correct => theme.success,
                NuRingFeedback.wrong =>
                  Color.lerp(theme.error, theme.outline, 1 - feedbackT)!,
                NuRingFeedback.none => theme.outline,
              };
              return Transform.translate(
                offset: Offset(shakeX, 0),
                child: CustomPaint(
                  painter: _DoodlePencilLoopPainter(
                    progress: _progressAnimation.value,
                    track: theme.outline.withValues(alpha: 0.25),
                    arc: ringColor,
                  ),
                  child: _centreOr(
                    theme,
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: explodeOpacity,
                        child: Transform.scale(
                          scale: explodeScale,
                          child: SizedBox(
                            width: widget.size * 0.78,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.value,
                                style: theme.display.copyWith(
                                  fontSize: widget.size * 0.365,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// C17 — "Giant Inter Tight 800 (120 phone) with an offset duplicate
  /// layer (+4,+4) in orange at 70% (misregistration); countdown = thick
  /// shrinking bar under it" (component-spec §3 Theme F;
  /// `swiss_registry.html` `.mis`/`.countdown .bar`) — a structurally
  /// different look from every other theme's circular ring: no disc, no
  /// arc, no orbit motif at all (`NuMotion.ambientParticles` is 0 for this
  /// theme). Reuses the shared progress/feedback/explode controllers
  /// (theme-agnostic timers already driven in [build]/[didUpdateWidget])
  /// for O6/O7's "slams in"/"flips yellow"/"jitters" one-beat effects —
  /// only the paint differs.
  Widget _buildBoldSwiss(NuTheme theme) {
    return Semantics(
      container: true,
      label: _semanticsLabel,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _progressController,
                  _feedbackController,
                  _explodeController,
                ]),
                builder: (context, _) {
                  final feedbackT = _feedbackController.value;
                  final isWrong = widget.feedback == NuRingFeedback.wrong &&
                      _feedbackController.isAnimating;
                  final jitterX = isWrong ? _shakeOffset(feedbackT) : 0.0;
                  // O7 "correct: background flips to yellow for 1 beat" —
                  // reuses the explode timeline's own fade-out curve.
                  final explodeT = _explodeController.value;
                  final isCorrect = widget.feedback == NuRingFeedback.correct;
                  const flashPeak = 0.85;
                  final flashOpacity = isCorrect
                      ? (1 -
                              Curves.easeIn
                                  .transform(explodeT.clamp(0.0, 1.0))) *
                          flashPeak
                      : 0.0;
                  final fontSize = widget.size * 0.56;
                  return Container(
                    width: widget.size * 0.92,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    color: flashOpacity > 0
                        ? theme.primary.withValues(alpha: flashOpacity)
                        : Colors.transparent,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.missNote != null)
                          _missNoteLine(theme)
                        else
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              // Not Just Color: while correct the digits
                              // give way (layout kept, nothing moves) to the
                              // check, inked against the yellow flash behind
                              // it and settling to `success` as it fades.
                              Visibility(
                                visible: !isCorrect,
                                maintainSize: true,
                                maintainAnimation: true,
                                maintainState: true,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // `.mis .ghost`: offset (+4,+4),
                                    // electric @ 70%, behind the real
                                    // layer — jitters on `wrong`.
                                    Transform.translate(
                                      offset: Offset(4 + jitterX, 4),
                                      child: Text(
                                        widget.value,
                                        style: theme.display.copyWith(
                                          fontSize: fontSize,
                                          decoration: TextDecoration.none,
                                          color: Color.lerp(
                                                  theme.secondary,
                                                  theme.error,
                                                  isWrong ? feedbackT : 0)!
                                              .withValues(alpha: 0.7),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      widget.value,
                                      style: theme.display.copyWith(
                                        fontSize: fontSize,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isCorrect)
                                _correctGlyph(
                                  theme,
                                  color: Color.lerp(
                                    theme.success,
                                    theme.onPrimary,
                                    (flashOpacity / flashPeak).clamp(0.0, 1.0),
                                  )!,
                                ),
                            ],
                          ),
                        const SizedBox(height: 10),
                        // `.countdown .bar .fill` — a thick flat bar, no
                        // radius/glow, shrinking as `progress` drains.
                        SizedBox(
                          width: widget.size * 0.78,
                          height: 8,
                          child: Stack(
                            children: [
                              ColoredBox(color: theme.track),
                              FractionallySizedBox(
                                widthFactor:
                                    _progressAnimation.value.clamp(0.0, 1.0),
                                child: ColoredBox(color: theme.primary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// C17 — "Chrome digits: ShaderMask LinearGradient(white->#C9D6FF->
  /// #7A86B8->white) + cyan glow; countdown = segmented neon arc"
  /// (component-spec §3 Theme B C17); HTML's `stroke-dasharray:"10 6"` is a
  /// dashed sweep, not Teal Glow's solid round-cap arc — see
  /// [_NeonRingPainter].
  Widget _buildNeonArcade(NuTheme theme) {
    return Semantics(
      container: true,
      label: _semanticsLabel,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge(
                [_progressController, _feedbackController, _explodeController]),
            builder: (context, _) {
              final feedbackT = _feedbackController.value;
              final isWrong = widget.feedback == NuRingFeedback.wrong &&
                  _feedbackController.isAnimating;
              final shakeX = isWrong ? _shakeOffset(feedbackT) : 0.0;
              final explodeT = _explodeController.value;
              final explodeScale = _explodeScale(explodeT);
              final explodeOpacity = _explodeOpacity(explodeT);
              return Transform.translate(
                offset: Offset(shakeX, 0),
                child: CustomPaint(
                  painter: _NeonRingPainter(
                    progress: _progressAnimation.value,
                    wrongTint: isWrong ? (1 - feedbackT).clamp(0.0, 1.0) : 0.0,
                    arcColor: theme.primary,
                    errorColor: theme.energy,
                  ),
                  child: _centreOr(
                    theme,
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: explodeOpacity,
                        child: Transform.scale(
                          scale: explodeScale,
                          child: SizedBox(
                            width: widget.size * 0.78,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: ShaderMask(
                                blendMode: BlendMode.srcIn,
                                shaderCallback: (bounds) =>
                                    const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white,
                                    Color(0xFFC9D6FF),
                                    Color(0xFF7A86B8),
                                    Colors.white,
                                  ],
                                  stops: [0, 0.4, 0.6, 1],
                                ).createShader(bounds),
                                child: Text(
                                  widget.value,
                                  style: theme.display.copyWith(
                                    fontSize: widget.size * 0.365,
                                    decoration: TextDecoration.none,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                          color: theme.primary
                                              .withValues(alpha: 0.8),
                                          blurRadius: 10),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Signature motif 5 ("numbers glow like starlight inside a planetary
  /// ring with faint constellation lines") + rules §3b object O6
  /// ("constellation lines draw between dots... planetary ring rotates
  /// while draining") — deliberately NOT Teal Glow's plain circular ring:
  /// a tilted Saturn-style ring plane around a smaller planet disc, with a
  /// handful of constellation dots+lines in the gap between them. Reuses
  /// the same progress/orbit/feedback/explode controllers (theme-agnostic
  /// state already driven in [build]) — only the painted shape differs.
  Widget _buildCosmic(NuTheme theme) {
    return Semantics(
      container: true,
      label: _semanticsLabel,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _progressController,
              _orbitController,
              _feedbackController,
              _explodeController,
            ]),
            builder: (context, _) {
              final feedbackT = _feedbackController.value;
              final isWrong = widget.feedback == NuRingFeedback.wrong &&
                  _feedbackController.isAnimating;
              final shakeX = isWrong ? _shakeOffset(feedbackT) : 0.0;
              final explodeT = _explodeController.value;
              final explodeScale = _explodeScale(explodeT);
              final explodeOpacity = _explodeOpacity(explodeT);
              return Transform.translate(
                offset: Offset(shakeX, 0),
                child: CustomPaint(
                  painter: _CosmicRingPainter(
                    progress: _progressAnimation.value,
                    orbitT: _orbitController.value,
                    wrongTint: isWrong ? (1 - feedbackT).clamp(0.0, 1.0) : 0.0,
                    trackColor: theme.track,
                    discColor: theme.surfaceDim,
                    arcColor: theme.primary,
                    glowColor: theme.glowPrimary,
                    starColor: theme.primaryBright,
                    errorColor: theme.error,
                  ),
                  child: _centreOr(
                    theme,
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: explodeOpacity,
                        child: Transform.scale(
                          scale: explodeScale,
                          child: SizedBox(
                            width: widget.size * 0.78,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.value,
                                style: theme.display.copyWith(
                                  fontSize: widget.size * 0.365,
                                  decoration: TextDecoration.none,
                                  shadows: [
                                    Shadow(
                                      color: theme.primaryBright
                                          .withValues(alpha: 0.8),
                                      blurRadius: 24,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Semantics(
      container: true,
      label: _semanticsLabel,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _progressController,
              _orbitController,
              _feedbackController,
              _explodeController,
            ]),
            builder: (context, _) {
              final feedbackT = _feedbackController.value;
              final isWrong = widget.feedback == NuRingFeedback.wrong &&
                  _feedbackController.isAnimating;
              final shakeX = isWrong ? _shakeOffset(feedbackT) : 0.0;
              // Driven by the controller's own value rather than
              // `feedback`/`isAnimating` — once a correct match plays out,
              // the number should stay faded until `value` itself changes
              // (the next number arrives), not snap back to visible just
              // because the feedback flag or the controller settles first.
              final explodeT = _explodeController.value;
              final explodeScale = _explodeScale(explodeT);
              final explodeOpacity = _explodeOpacity(explodeT);
              return Transform.translate(
                offset: Offset(shakeX, 0),
                child: CustomPaint(
                  painter: _RingPainter(
                    progress: _progressAnimation.value,
                    orbitT: _orbitController.value,
                    wrongTint: isWrong ? (1 - feedbackT).clamp(0.0, 1.0) : 0.0,
                    trackColor: _trackColor,
                    discColor: theme.surface,
                    arcColor: theme.primary,
                    glowColor: theme.glowPrimary,
                    errorColor: theme.error,
                  ),
                  child: _centreOr(
                    theme,
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: explodeOpacity,
                        child: Transform.scale(
                          scale: explodeScale,
                          // Capped to the ring's own inscribe ratio so longer
                          // values `NuNumberDisplay` reuses this core for
                          // (Pick Right's question expressions, localized
                          // "READY!!"/"GO" countdown text) shrink to fit
                          // instead of overflowing the disc — a no-op for
                          // every short digit value already within this width.
                          child: SizedBox(
                            width: widget.size * 0.78,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.value,
                                style: theme.display.copyWith(
                                  // NuNumberRing.dc.html: `fontSize:
                                  // round(size * 0.365)`.
                                  fontSize: widget.size * 0.365,
                                  decoration: TextDecoration.none,
                                  // `design/refs/html/teal_registry.html`
                                  // `.countdown .num{text-shadow:0 0 18px
                                  // rgba(61,245,168,.55)}`.
                                  shadows: [
                                    Shadow(
                                      color: theme.glowPrimary
                                          .withValues(alpha: 0.55),
                                      blurRadius: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// C17 — "Orbitron 64 white with cyan glow inside a segmented circular
  /// gauge (36 segments, painter) + tick marks"
  /// (`design/nucatch-component-spec.md` Theme H). Reuses [HoloGaugePainter]
  /// (`lib/design/theme/themes/holo_hud.dart`) instead of a dedicated
  /// private painter — the segmented-arc recipe is shared with
  /// [NuScanIndicator]/other Holo gauges.
  Widget _buildHoloHud(NuTheme theme) {
    return Semantics(
      container: true,
      label: _semanticsLabel,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _progressController,
              _feedbackController,
              _explodeController,
            ]),
            builder: (context, _) {
              final feedbackT = _feedbackController.value;
              final isWrong = widget.feedback == NuRingFeedback.wrong &&
                  _feedbackController.isAnimating;
              final shakeX = isWrong ? _shakeOffset(feedbackT) : 0.0;
              final explodeT = _explodeController.value;
              final explodeScale = _explodeScale(explodeT);
              final explodeOpacity = _explodeOpacity(explodeT);
              final onColor = Color.lerp(
                  theme.primary, theme.error, isWrong ? (1 - feedbackT) : 0)!;
              return Transform.translate(
                offset: Offset(shakeX, 0),
                child: CustomPaint(
                  painter: HoloGaugePainter(
                    progress: _progressAnimation.value,
                    onColor: onColor,
                    offColor: Colors.white.withValues(alpha: 0.08),
                  ),
                  child: _centreOr(
                    theme,
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: explodeOpacity,
                        child: Transform.scale(
                          scale: explodeScale,
                          child: SizedBox(
                            width: widget.size * 0.78,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.value,
                                style: theme.display.copyWith(
                                  fontSize: widget.size * 0.365,
                                  color: theme.onSurface,
                                  decoration: TextDecoration.none,
                                  shadows: [
                                    Shadow(
                                      color:
                                          theme.primary.withValues(alpha: 0.7),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Screen-reader label: the miss note when one is showing, else the number
  /// — spoken as raw digits, without the display-only thin-space (U+2009)
  /// grouping a caller may add (Readable Long Numbers).
  String get _semanticsLabel =>
      widget.missNote ??
      AppLocalizations.of(context)!
          .numberRingSemantics(widget.value.replaceAll('\u2009', ''));

  /// The centre slot every ring builder shares: its own [child] (the
  /// digits) centred as before, or the Kind Miss line when [NuNumberRing.
  /// missNote] is set — one implementation for every theme.
  ///
  /// Not Just Color: while [NuNumberRing.feedback] is correct the check
  /// sits in the same slot, outside the digits' explode transform (it never
  /// grows or travels with them) — the digits keep their own grow-and-fade
  /// underneath. With reduced motion the digits don't explode, so they step
  /// aside and the check shows alone, at once.
  Widget _centreOr(NuTheme theme, {required Widget child}) {
    if (widget.missNote != null) return Center(child: _missNoteLine(theme));
    if (widget.feedback != NuRingFeedback.correct) {
      return Center(child: child);
    }
    final reduceMotion = nuReduceMotion(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        if (!reduceMotion) Center(child: child),
        Center(child: _correctGlyph(theme)),
      ],
    );
  }

  /// The correct-answer check: [NuTheme.success] (follows the colour-safe
  /// swap), ~0.3 x the ring, faded in over [NuMotion.press] — or shown at
  /// full opacity at once under reduced motion. Fade only: no scale, no
  /// travel.
  Widget _correctGlyph(NuTheme theme, {Color? color}) {
    final glyph = _labelledGlyph(
      Icon(
        Icons.check_rounded,
        size: widget.size * 0.3,
        color: color ?? theme.success,
      ),
      widget.correctLabel,
    );
    if (nuReduceMotion(context)) return glyph;
    final motion = Theme.of(context).extension<NuMotion>()!;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motion.press,
      curve: motion.settleCurve,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: glyph,
    );
  }

  /// One screen-reader node per shape cue ("Correct"/"Wrong"), or none when
  /// the caller passed no label.
  Widget _labelledGlyph(Widget icon, String? label) {
    if (label == null) return ExcludeSemantics(child: icon);
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: icon,
    );
  }

  /// Kind Miss line: one muted, centred text (at most 2 lines) that always
  /// fits inside the ring — wrapped at ~0.68 x the ring and scaled down (never
  /// clipped by the disc) when a long locale or a large font setting needs
  /// it. Theme tokens only: [NuTheme.body] in [NuTheme.onSurface] at 70%, no
  /// error tint. Grows with the ring the way the digits do, never below the
  /// body size.
  ///
  /// Not Just Color: a small cross in [NuTheme.error] (follows the
  /// colour-safe swap) leads the line — the shape tells a miss apart even
  /// when the colours don't. Part of the same line, so still one beat.
  Widget _missNoteLine(NuTheme theme) {
    final maxWidth = widget.size * 0.68;
    final bodySize = theme.body.fontSize ?? 15;
    final fontSize = math.max(bodySize, widget.size * 0.08);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        maxHeight: widget.size * 0.36,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _labelledGlyph(
                Icon(
                  Icons.close_rounded,
                  size: fontSize * 1.1,
                  color: theme.error,
                ),
                widget.wrongLabel,
              ),
              SizedBox(width: fontSize * 0.3),
              Flexible(
                child: ExcludeSemantics(
                  child: Text(
                    widget.missNote!,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.body.copyWith(
                      fontSize: fontSize,
                      color: theme.onSurface.withValues(alpha: 0.7),
                      decoration: TextDecoration.none,
                      shadows: const [],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Damped sine shake, dying out over the feedback window.
  double _shakeOffset(double t) =>
      math.sin(t * math.pi * 6) * 8 * (1 - t).clamp(0.0, 1.0);

  /// Ease-out growth from 1.0 toward ~1.6x over the explode window.
  double _explodeScale(double t) =>
      1.0 + 0.6 * Curves.easeOut.transform(t.clamp(0.0, 1.0));

  /// Stays near-opaque early, fades to fully transparent by the end.
  double _explodeOpacity(double t) =>
      (1.0 - Curves.easeIn.transform(t.clamp(0.0, 1.0))).clamp(0.0, 1.0);
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double orbitT;
  final double wrongTint;
  final Color trackColor;
  final Color discColor;
  final Color arcColor;
  final Color glowColor;
  final Color errorColor;

  _RingPainter({
    required this.progress,
    required this.orbitT,
    required this.wrongTint,
    required this.trackColor,
    required this.discColor,
    required this.arcColor,
    required this.glowColor,
    required this.errorColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    // NuNumberRing.dc.html: viewBox 230, `cx/cy 115`, `r 96`, `stroke-width
    // 15` — kept as exact ratios of the box so the ring scales with [size].
    final radius = size.width * (96 / 230);
    final strokeWidth = size.width * (15 / 230);
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      // transparent
      Paint()..color = Color(0x00000000),
    );
    _paintOrbitTicks(canvas, size * 1.1, center);

    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = trackColor,
    );

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweep <= 0) return;
    final effectiveArcColor = Color.lerp(arcColor, errorColor, wrongTint)!;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = glowColor.withValues(alpha: 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = effectiveArcColor,
    );
  }

  /// Approximates NuNumberRing.dc.html's CSS `repeating-conic-gradient` tick
  /// ring (`6deg` tick / `14deg` gap, masked to a thin annulus inset from
  /// the main ring) as a rotating dashed stroke — not a pixel-exact port of
  /// the CSS mask geometry, just the same "slow rotating tick ring" motif.
  void _paintOrbitTicks(Canvas canvas, Size size, Offset center) {
    final innerR = size.width * 1.2 * 0.30;
    final outerR = size.width * 1.2 * 0.40;
    final midR = (innerR + outerR) / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerR - innerR
      ..color = glowColor.withValues(alpha: 0.09);
    const tickDeg = 6.0, gapDeg = 14.0, periodDeg = tickDeg + gapDeg;
    final tickCount = (360 / periodDeg).floor();
    final rotation = orbitT * 2 * math.pi;
    for (var i = 0; i < tickCount; i++) {
      final startAngle = rotation + (i * periodDeg) * math.pi / 180;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: midR),
        startAngle,
        tickDeg * math.pi / 180,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.orbitT != orbitT ||
      oldDelegate.wrongTint != wrongTint ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.discColor != discColor ||
      oldDelegate.arcColor != arcColor ||
      oldDelegate.glowColor != glowColor ||
      oldDelegate.errorColor != errorColor;
}

/// A tilted Saturn-style ring plane around a smaller planet disc, with a
/// handful of constellation dots+lines in the gap between them (rules §3b
/// Theme D O6 + signature motif 5). The ring plane slowly rotates via
/// [orbitT] while the drain arc sweeps from 12 o'clock, same as
/// [_RingPainter]'s plain circle — only the shape is Cosmic-specific.
class _CosmicRingPainter extends CustomPainter {
  final double progress;
  final double orbitT;
  final double wrongTint;
  final Color trackColor;
  final Color discColor;
  final Color arcColor;
  final Color glowColor;
  final Color starColor;
  final Color errorColor;

  _CosmicRingPainter({
    required this.progress,
    required this.orbitT,
    required this.wrongTint,
    required this.trackColor,
    required this.discColor,
    required this.arcColor,
    required this.glowColor,
    required this.starColor,
    required this.errorColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final discRadius = size.width * 0.27;
    final ringRx = size.width * 0.47;
    final ringRy = size.width * 0.335;
    final strokeWidth = size.width * 0.055;
    const tilt = -0.33; // ~-19°, Saturn's ring tilt

    // Component board C17: the planet disc reads as a lit sphere — sampled
    // mid-tones run ~rgb(60-130,90-190,110-220), far brighter than
    // [discColor] (a near-black surface token) alone can reach even at the
    // highlight; blending both gradient stops much further toward
    // [arcColor] gets the disc into that same bright teal-blue range while
    // [discColor] still darkens the shadow side relative to the highlight.
    final discRect = Rect.fromCircle(center: center, radius: discRadius);
    final discPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.45),
        radius: 1.1,
        colors: [
          Color.lerp(discColor, arcColor, 0.85)!,
          Color.lerp(discColor, arcColor, 0.45)!,
        ],
      ).createShader(discRect);
    canvas.drawCircle(center, discRadius, discPaint);
    _paintConstellation(canvas, center, discRadius, ringRx * 0.92);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);
    final ringRect = Rect.fromCenter(
        center: Offset.zero, width: ringRx * 2, height: ringRy * 2);

    canvas.save();
    canvas.rotate(orbitT * 2 * math.pi);
    canvas.drawArc(
      ringRect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = trackColor,
    );
    canvas.restore();

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweep > 0) {
      final effectiveArcColor = Color.lerp(arcColor, errorColor, wrongTint)!;
      canvas.drawArc(
        ringRect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..color = glowColor.withValues(alpha: 0.8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawArc(
        ringRect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth * 0.8
          ..strokeCap = StrokeCap.round
          ..color = effectiveArcColor,
      );
    }
    canvas.restore();
  }

  /// A handful of fixed-position "stars" in the gap between the disc and
  /// the ring, joined by faint lines (rules §3b O6 "constellation lines
  /// draw between dots").
  void _paintConstellation(
      Canvas canvas, Offset center, double innerR, double outerR) {
    final rnd = math.Random(4); // fixed seed: deterministic for goldens
    const dotCount = 5;
    final points = <Offset>[];
    for (var i = 0; i < dotCount; i++) {
      final angle = rnd.nextDouble() * 2 * math.pi;
      final r = innerR + rnd.nextDouble() * (outerR - innerR);
      points.add(center + Offset(math.cos(angle), math.sin(angle)) * r);
    }
    final linePaint = Paint()
      ..color = glowColor.withValues(alpha: 0.22)
      ..strokeWidth = 1;
    for (var i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], linePaint);
    }
    final dotPaint = Paint()..color = starColor.withValues(alpha: 0.75);
    for (final p in points) {
      canvas.drawCircle(p, 1.6, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CosmicRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.orbitT != orbitT ||
      oldDelegate.wrongTint != wrongTint ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.discColor != discColor ||
      oldDelegate.arcColor != arcColor ||
      oldDelegate.glowColor != glowColor ||
      oldDelegate.starColor != starColor ||
      oldDelegate.errorColor != errorColor;
}

/// C17 — a flat clay disc with a plain draining mint arc (registry `<svg>`
/// markup: track `rgba(59,47,42,.1)`, fill `#6ED7A4`, stroke-width 11/150,
/// no blur/glow) — much simpler than Teal Glow/Cosmic's glowing arc.
class _ClayRingPainter extends CustomPainter {
  final double progress;
  final double wrongTint;
  final Color discColor;
  final Color trackColor;
  final Color arcColor;
  final Color errorColor;

  _ClayRingPainter({
    required this.progress,
    required this.wrongTint,
    required this.discColor,
    required this.trackColor,
    required this.arcColor,
    required this.errorColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final discRadius = size.width * 0.5;
    final ringRadius = size.width * (64 / 150);
    final strokeWidth = size.width * (11 / 150);
    final rect = Rect.fromCircle(center: center, radius: ringRadius);

    // Registry `.countdown{box-shadow:0 8px 16px -4px rgba(59,47,42,.25)}`
    // — a blurred shadow circle behind the flat disc fill, since
    // `CustomPainter` has no CSS box-shadow equivalent to reach for.
    canvas.drawCircle(
      center + const Offset(0, 4),
      discRadius * 0.97,
      Paint()
        ..color = const Color(0xFF3B2F2A).withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(
      center,
      discRadius,
      Paint()
        ..color = discColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = trackColor,
    );

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweep <= 0) return;
    final effectiveArcColor = Color.lerp(arcColor, errorColor, wrongTint)!;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = effectiveArcColor,
    );
  }

  @override
  bool shouldRepaint(covariant _ClayRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.wrongTint != wrongTint ||
      oldDelegate.discColor != discColor ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.arcColor != arcColor ||
      oldDelegate.errorColor != errorColor;
}

/// A tilted, slightly elliptical hand-drawn ring — registry `.countdown`'s
/// `<ellipse rx="58" ry="52" transform="rotate(-4)">`, drawn as a drain arc
/// (full at [progress] 1, erased down to nothing at 0) rather than a static
/// outline, so the countdown reads as "the loop erases itself" (component
/// spec C17). No disc/track fill and no glow — flat ink/color stroke only.
class _DoodlePencilLoopPainter extends CustomPainter {
  final double progress;
  final Color track;
  final Color arc;

  _DoodlePencilLoopPainter({
    required this.progress,
    required this.track,
    required this.arc,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rx = size.width * 0.42;
    final ry = size.height * 0.37;
    final rect = Rect.fromCenter(center: center, width: rx * 2, height: ry * 2);
    final strokeWidth = size.width * 0.035;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-4 * math.pi / 180);
    canvas.translate(-center.dx, -center.dy);

    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = track,
    );

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweep > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..color = arc,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DoodlePencilLoopPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.track != track ||
      oldDelegate.arc != arc;
}

/// A dashed/segmented sweep (HTML `stroke-dasharray:"10 6"`) on a faint
/// white track (HTML `stroke="rgba(255,255,255,.08)"`, not a themed track
/// color) — rules §3 Theme B signature motif 5 / component-spec C17
/// "segmented neon arc", deliberately NOT [_RingPainter]'s solid round-cap
/// sweep.
class _NeonRingPainter extends CustomPainter {
  final double progress;
  final double wrongTint;
  final Color arcColor;
  final Color errorColor;

  _NeonRingPainter({
    required this.progress,
    required this.wrongTint,
    required this.arcColor,
    required this.errorColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * (96 / 230);
    final strokeWidth = size.width * (15 / 230);
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = Colors.white.withValues(alpha: 0.08),
    );

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweep <= 0) return;
    final effectiveArcColor = Color.lerp(arcColor, errorColor, wrongTint)!;

    const dashDeg = 10.0, gapDeg = 6.0, periodDeg = dashDeg + gapDeg;
    var angle = -math.pi / 2;
    final sweepDeg = sweep * 180 / math.pi;
    var drawnDeg = 0.0;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = effectiveArcColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    while (drawnDeg < sweepDeg) {
      final dash = math.min(dashDeg, sweepDeg - drawnDeg);
      canvas.drawArc(rect, angle, dash * math.pi / 180, false, paint);
      angle += periodDeg * math.pi / 180;
      drawnDeg += periodDeg;
    }
  }

  @override
  bool shouldRepaint(covariant _NeonRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.wrongTint != wrongTint ||
      oldDelegate.arcColor != arcColor ||
      oldDelegate.errorColor != errorColor;
}
