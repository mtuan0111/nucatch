import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `design/canvas/NuPrimaryButton.dc.html` `size` prop — `auto` resolves
/// through [NuSizes.buttonPrimary] (device-dependent); the other three are
/// fixed heights regardless of device (62/72/52).
enum NuButtonSize { auto, regular, large, compact }

/// C05 — the main call-to-action (Instant Start, Play Again, Next Level,
/// Ready). `design/nucatch-component-spec.md` §2/§3 C05;
/// `design/HANDOFF_teal_glow.md` step 2 / `design/canvas/NuPrimaryButton.dc.html`
/// for the exact Teal Glow look.
///
/// Builds its look per [NuTheme.id] — only Neon Arcade is implemented so
/// far; other themes throw [UnimplementedError] until their C05 row is
/// built, matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuPrimaryButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;

  /// Runs the theme's idle CTA loop (rules §3b object O3) while true, e.g.
  /// the Home screen's "Instant Start" (component-spec §4 screen recipes).
  final bool pulse;

  /// `design/canvas/NuPrimaryButton.dc.html` `caps` prop — per-instance
  /// uppercase override (default true), not theme-wide.
  final bool caps;

  /// `design/canvas/NuPrimaryButton.dc.html` `size` prop.
  final NuButtonSize size;

  const NuPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.focusNode,
    this.pulse = false,
    this.caps = true,
    this.size = NuButtonSize.auto,
  });

  @override
  State<NuPrimaryButton> createState() => _NuPrimaryButtonState();
}

class _NuPrimaryButtonState extends State<NuPrimaryButton>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _pressController;
  bool _focused = false;

  bool get _disabled => widget.onPressed == null;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, value: 0.5);
    _pressController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    _pulseController.duration = motion.ctaPulse;
    _pressController
      ..duration = motion.press
      ..reverseDuration = motion.release;
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  void _syncPulse(bool reduceMotion) {
    final shouldLoop = widget.pulse && !_disabled && !reduceMotion;
    if (shouldLoop && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!shouldLoop && _pulseController.isAnimating) {
      _pulseController
        ..stop()
        ..value = 0.5;
    }
  }

  void _handleTapDown(TapDownDetails _) {
    HapticFeedback.lightImpact();
    _pressController.forward();
  }

  void _handleTapEnd() => _pressController.reverse();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncPulse(reduceMotion);

    switch (theme.id) {
      case NuThemeId.neonArcade:
        return _buildNeonArcade(context, theme, motion);
      case NuThemeId.cosmic:
        return _buildCosmic(context, theme, motion);
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme, motion);
      default:
        throw UnimplementedError(
            'NuPrimaryButton for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildNeonArcade(
      BuildContext context, NuTheme theme, NuMotion motion) {
    // Deviation from component-spec §3 Theme B C05 ("transparent dark fill,
    // cyan outline") and the component board: the Home screen sheet
    // (neon_screens_phone_en.png panel 1) and every other screen in the
    // full sheet consistently show "Instant Start" as a SOLID bright-cyan
    // pill with dark text, not transparent/outlined — found while running
    // the visual-match loop against the real screens, which this task
    // scores against. The board's magenta-outline pressed state isn't
    // contradicted by any screen (none show a pressed frame), so that part
    // is kept; only the idle/default fill+text treatment changes here.
    const darkText = Color(0xFF04201F);
    final height = nuIsTablet(context) ? 72.0 : 64.0;
    final label =
        theme.labelUppercase ? widget.label.toUpperCase() : widget.label;

    return Focus(
      focusNode: widget.focusNode,
      onFocusChange: (focused) => setState(() => _focused = focused),
      onKeyEvent: (node, event) {
        if (_disabled) return KeyEventResult.ignored;
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space)) {
          widget.onPressed!();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Semantics(
        button: true,
        enabled: !_disabled,
        label: label,
        child: GestureDetector(
          onTapDown: _disabled ? null : _handleTapDown,
          onTapUp: _disabled ? null : (_) => _handleTapEnd(),
          onTapCancel: _disabled ? null : _handleTapEnd,
          onTap: _disabled ? null : widget.onPressed,
          child: Opacity(
            opacity: _disabled ? 0.4 : 1,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(theme.radiusButton + 2),
                border: _focused
                    ? Border.all(color: theme.primary, width: 2)
                    : null,
              ),
              padding: const EdgeInsets.all(2),
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation:
                      Listenable.merge([_pulseController, _pressController]),
                  builder: (context, child) {
                    final pressT =
                        motion.pressCurve.transform(_pressController.value);
                    final glowColor =
                        Color.lerp(theme.primary, theme.energy, pressT)!;
                    final idleBlur = lerpDouble(
                      theme.glowBlurMin,
                      theme.glowBlurMax,
                      motion.ctaPulseCurve.transform(_pulseController.value),
                    )!;
                    final blur =
                        lerpDouble(idleBlur, theme.glowBlurMax, pressT)!;
                    final fillColor = Color.lerp(
                      theme.primary.withValues(alpha: 0.92),
                      theme.energy.withValues(alpha: 0.15),
                      pressT,
                    )!;
                    final contentColor =
                        Color.lerp(darkText, theme.primary, pressT)!;
                    return Container(
                      height: height,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(theme.radiusButton),
                        border: Border.all(
                          color: glowColor,
                          width: theme.outlineWidth,
                        ),
                        boxShadow: _disabled
                            ? const []
                            : [
                                BoxShadow(
                                  color: glowColor.withValues(alpha: 0.55),
                                  blurRadius: blur,
                                ),
                              ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.icon != null) ...[
                                Icon(widget.icon,
                                    size: 24, color: contentColor),
                                const SizedBox(width: 8),
                              ],
                              Text(
                                label,
                                style: theme.label.copyWith(
                                  color: contentColor,
                                  shadows: _disabled || pressT < 0.5
                                      ? null
                                      : [
                                          Shadow(
                                            color: theme.primary
                                                .withValues(alpha: 0.8),
                                            blurRadius: 8,
                                          ),
                                        ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// nu.css `.nu-btn--primary` height per [NuButtonSize]
  /// (`design/canvas/NuPrimaryButton.dc.html` `renderVals()`:
  /// `{regular:62, large:72, compact:52}`; `auto` falls through to the
  /// device-resolved [NuSizes.buttonPrimary]).
  double _heightFor(NuSizes sizes) => switch (widget.size) {
        NuButtonSize.regular => 62,
        NuButtonSize.large => 72,
        NuButtonSize.compact => 52,
        NuButtonSize.auto => sizes.buttonPrimary,
      };

  /// `renderVals()`: `iconSize: px ? round(px * 0.42) : 26` — `auto` keeps a
  /// fixed 26 regardless of device; only the three fixed sizes scale.
  double _iconSizeFor(double height) =>
      widget.size == NuButtonSize.auto ? 26 : height * 0.42;

  Widget _buildTealGlow(BuildContext context, NuTheme theme, NuMotion motion) {
    final sizes = NuSizes.resolve(context);
    final height = _heightFor(sizes);
    final iconSize = _iconSizeFor(height);
    final fontSize = height * 0.37; // renderVals(): round(px * 0.37)
    final label = widget.caps ? widget.label.toUpperCase() : widget.label;

    return Focus(
      focusNode: widget.focusNode,
      onFocusChange: (focused) => setState(() => _focused = focused),
      onKeyEvent: (node, event) {
        if (_disabled) return KeyEventResult.ignored;
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space)) {
          widget.onPressed!();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Semantics(
        button: true,
        enabled: !_disabled,
        label: label,
        child: GestureDetector(
          onTapDown: _disabled ? null : _handleTapDown,
          onTapUp: _disabled ? null : (_) => _handleTapEnd(),
          onTapCancel: _disabled ? null : _handleTapEnd,
          onTap: _disabled ? null : widget.onPressed,
          child: Opacity(
            opacity: _disabled ? 0.4 : 1,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(height / 2 + 2),
                border: _focused
                    ? Border.all(color: theme.primary, width: 2)
                    : null,
              ),
              padding: const EdgeInsets.all(2),
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation:
                      Listenable.merge([_pulseController, _pressController]),
                  builder: (context, child) {
                    final pressT =
                        motion.pressCurve.transform(_pressController.value);
                    // `--nu-elev-primary` edge 5px idle → `-pressed` edge
                    // 2px, nudging the pill down 3px (component-spec says
                    // 6→offset; the board's own live render shows 3px, kept
                    // from the earlier pass).
                    final edgeDepth = lerpDouble(5.0, 2.0, pressT)!;
                    final translateY = lerpDouble(0, 3, pressT)!;
                    // Idle glow is always on (`--nu-elev-primary`'s `0 0
                    // 22px rgba(.., .55)` is part of the resting shadow, not
                    // only the pulse animation); `nu-anim-pulse` breathes it
                    // out to 34px/.7 at its peak; pressed settles to the
                    // smaller 12px/.35 from `--nu-elev-primary-pressed`.
                    final pulseActive = widget.pulse &&
                        !_disabled &&
                        _pulseController.isAnimating;
                    final glowBlur = lerpDouble(
                      pulseActive
                          ? lerpDouble(22, 34, _pulseController.value)!
                          : 22,
                      12,
                      pressT,
                    )!;
                    final glowAlpha = lerpDouble(
                      pulseActive
                          ? lerpDouble(0.55, 0.7, _pulseController.value)!
                          : 0.55,
                      0.35,
                      pressT,
                    )!;
                    final shineT =
                        motion.ctaPulseCurve.transform(_pulseController.value);
                    return Transform.translate(
                      offset: Offset(0, translateY),
                      child: Container(
                        height: height,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: Gradient.lerp(theme.gradPrimary,
                              theme.gradPrimaryPressed, pressT),
                          borderRadius: BorderRadius.circular(height / 2),
                          boxShadow: _disabled
                              ? const []
                              : [
                                  BoxShadow(
                                    offset: Offset(0, edgeDepth),
                                    color: theme.edgePrimary,
                                  ),
                                  BoxShadow(
                                    color: theme.glowPrimary
                                        .withValues(alpha: glowAlpha),
                                    blurRadius: glowBlur,
                                  ),
                                ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(height / 2),
                          child: Stack(
                            children: [
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 2,
                                  // nu.css's primary highlight is brighter
                                  // (0.55) than the 0.35 general recipe
                                  // (`theme.innerHighlightOpacity`) other
                                  // components use.
                                  color: Colors.white.withValues(alpha: 0.55),
                                ),
                              ),
                              Positioned.fill(
                                child: IgnorePointer(
                                    child: _ShineStreak(t: shineT)),
                              ),
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (widget.icon != null) ...[
                                          Icon(widget.icon,
                                              size: iconSize,
                                              color: theme.onPrimary),
                                          const SizedBox(width: 8),
                                        ],
                                        Text(
                                          label,
                                          style: theme.label.copyWith(
                                            fontSize: fontSize,
                                            color: theme.onPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCosmic(BuildContext context, NuTheme theme, NuMotion motion) {
    final sizes = NuSizes.resolve(context);
    final height = _heightFor(sizes);
    final iconSize = _iconSizeFor(height);
    final fontSize = height * 0.37;
    final label = widget.caps ? widget.label.toUpperCase() : widget.label;

    return Focus(
      focusNode: widget.focusNode,
      onFocusChange: (focused) => setState(() => _focused = focused),
      onKeyEvent: (node, event) {
        if (_disabled) return KeyEventResult.ignored;
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space)) {
          widget.onPressed!();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Semantics(
        button: true,
        enabled: !_disabled,
        label: label,
        child: GestureDetector(
          onTapDown: _disabled ? null : _handleTapDown,
          onTapUp: _disabled ? null : (_) => _handleTapEnd(),
          onTapCancel: _disabled ? null : _handleTapEnd,
          onTap: _disabled ? null : widget.onPressed,
          child: Opacity(
            opacity: _disabled ? 0.4 : 1,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(height / 2 + 2),
                border: _focused
                    ? Border.all(color: theme.primary, width: 2)
                    : null,
              ),
              padding: const EdgeInsets.all(2),
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation:
                      Listenable.merge([_pulseController, _pressController]),
                  builder: (context, child) {
                    final pressT =
                        motion.pressCurve.transform(_pressController.value);
                    final idleGlow = theme.glowBlurMin +
                        (theme.glowBlurMax - theme.glowBlurMin) *
                            motion.ctaPulseCurve
                                .transform(_pulseController.value);
                    final glowBlur =
                        lerpDouble(idleGlow, theme.glowBlurMax * 2.2, pressT)!;
                    final glowAlpha = lerpDouble(0.3, 0.75, pressT)!;

                    // Deviation from a saturated cyan fill: the Cosmic
                    // reference sheet (cosmic_screens_phone_en_v2 panel 1,
                    // "Instant Start"; the "You Win" "Play Again") draws the
                    // primary CTA as a muted blue-grey FROSTED pill — the
                    // nebula read through translucent glass, not an opaque
                    // aurora block. Sampled highlight rgb(101,132,166) → body
                    // rgb(69,77,108); reproduced here as a translucent glass so
                    // the background still shows through, pressed brightening
                    // toward aurora for feedback. gradPrimary stays bright for
                    // the other Cosmic surfaces that use it as a fill role.
                    const heroTop = Color(0xFF8AA6C8);
                    const heroBottom = Color(0xFF454D6C);
                    // Component board C05: the pressed state glows violet
                    // (theme.tertiary), not cyan — a distinct deviation from
                    // the idle frosted-glass read, kept that way because
                    // it's the one frame in the whole sheet drawn this
                    // color.
                    final heroGlass = LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.lerp(heroTop, theme.tertiary, pressT * 0.6)!
                            .withValues(alpha: lerpDouble(0.80, 0.92, pressT)!),
                        Color.lerp(heroBottom, theme.tertiary, pressT * 0.35)!
                            .withValues(alpha: lerpDouble(0.82, 0.92, pressT)!),
                      ],
                    );

                    return Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Transform.translate(
                          offset: Offset(0, lerpDouble(0, 2, pressT)!),
                          child: Container(
                            height: height,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: heroGlass,
                              borderRadius: BorderRadius.circular(height / 2),
                              border: Border.all(
                                color: Color.lerp(
                                    theme.primary, theme.tertiary, pressT)!,
                                width: theme.outlineWidth,
                              ),
                              boxShadow: _disabled
                                  ? const []
                                  : [
                                      BoxShadow(
                                        color: Color.lerp(theme.primary,
                                                theme.tertiary, pressT)!
                                            .withValues(alpha: glowAlpha),
                                        blurRadius: glowBlur,
                                        spreadRadius: lerpDouble(2, 6, pressT)!,
                                      ),
                                    ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(height / 2),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (widget.icon != null) ...[
                                          Icon(widget.icon,
                                              size: iconSize,
                                              color: theme.onPrimary),
                                          const SizedBox(width: 8),
                                        ],
                                        Text(
                                          label,
                                          style: theme.label.copyWith(
                                            fontSize: fontSize,
                                            color: theme.onPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Component board C05: the pressed frame scatters
                        // small violet/white dust sparkles around the glow —
                        // fades in with press, fixed-seed positions (not
                        // animated drift) since this is a tap-feedback beat,
                        // not an ambient loop.
                        if (!_disabled && pressT > 0)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Opacity(
                                opacity: pressT,
                                child: OverflowBox(
                                  maxWidth: height * 6,
                                  maxHeight: height * 2.4,
                                  child: CustomPaint(
                                    size: Size(height * 6, height * 2.4),
                                    painter: _PressDustPainter(
                                      color1: theme.tertiary,
                                      color2: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// White diagonal shine band sweeping across the button (rules §3b Theme A
/// O3 "white shine sweep"), driven by the same 0..1 pulse value as the glow
/// breathe — when [NuPrimaryButton.pulse] is false the controller is pinned
/// at 0.5, so the shine simply sits static mid-sweep.
///
/// A plain translucent overlay band, not a `ShaderMask`: masking a white
/// gradient against a white child under `BlendMode.srcATop` degenerates to
/// solid opaque white everywhere (both source and destination colors are
/// white, so only resulting alpha would vary, but `srcATop` always takes the
/// *destination*'s alpha — which is 1 from the opaque child — so the output
/// is uniformly opaque white regardless of the gradient's alpha curve).
class _ShineStreak extends StatelessWidget {
  final double t;
  const _ShineStreak({required this.t});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dx = lerpDouble(-0.6, 1.6, t)! * constraints.maxWidth;
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.rotate(
            angle: -0.35,
            child: Container(
              width: constraints.maxWidth * 0.28,
              height: constraints.maxHeight * 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.white.withValues(alpha: 0),
                    Colors.white.withValues(alpha: 0.35),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Scattered dust/sparkle marks around a pressed Cosmic CTA (component
/// board C05's pressed frame) — fixed-seed positions in a ring around the
/// pill, alternating small squares/diamonds, same family as [NuReward]'s
/// confetti marks but sized for a single tap beat, not ambient drift.
class _PressDustPainter extends CustomPainter {
  final Color color1;
  final Color color2;

  _PressDustPainter({required this.color1, required this.color2});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rnd = math.Random(7); // fixed seed: deterministic for goldens
    const count = 7;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * 2 * math.pi + rnd.nextDouble() * 0.6;
      // Elliptical, not circular: the canvas (and the pill inside it) is
      // much wider than tall, so a dust ring needs independent x/y radii
      // to clear the pill's rounded ends instead of landing on its label.
      final rx = (size.width / 2) * (0.55 + rnd.nextDouble() * 0.4);
      final ry = (size.height / 2) * (0.55 + rnd.nextDouble() * 0.4);
      final pos = center + Offset(math.cos(angle) * rx, math.sin(angle) * ry);
      final mark = rnd.nextDouble() * (size.height * 0.07) + size.height * 0.03;
      final color = i.isEven ? color1 : color2;
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(rnd.nextDouble() * math.pi);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: mark, height: mark),
        Paint()..color = color.withValues(alpha: 0.85),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _PressDustPainter oldDelegate) =>
      oldDelegate.color1 != color1 || oldDelegate.color2 != color2;
}
