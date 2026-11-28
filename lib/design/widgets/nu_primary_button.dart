import 'dart:math' as math;
import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';
import 'nu_holly_scallop_border.dart';
import 'nu_pressable.dart';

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
    with TickerProviderStateMixin, NuPressable<NuPrimaryButton> {
  late final AnimationController _pulseController;

  /// O3 — "Aurora gradient edge rotates around the capsule" (Cosmic only;
  /// `design/nucatch-design-consistency-rules.md` Theme D animation table).
  late final AnimationController _rotateController;
  bool _focused = false;

  bool get _disabled => widget.onPressed == null;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, value: 0.5);
    _rotateController =
        AnimationController(vsync: this, duration: const Duration(seconds: 6));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    _pulseController.duration = motion.ctaPulse;
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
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

  void _syncRotate(bool reduceMotion) {
    if (!reduceMotion && !_rotateController.isAnimating) {
      _rotateController.repeat();
    } else if (reduceMotion && _rotateController.isAnimating) {
      _rotateController
        ..stop()
        ..value = 0;
    }
  }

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
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(context, theme, motion);
      case NuThemeId.tealGlow:
      case NuThemeId.lunarNewYear:
        return _buildTealGlow(context, theme, motion);
      case NuThemeId.christmasNewYear:
        return _buildChristmasNewYear(context, theme, motion);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(context, theme, motion);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(context, theme, motion);
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme, motion);
      case NuThemeId.holoHud:
        return _buildHoloHud(context, theme, motion);
      default:
        throw UnimplementedError(
            'NuPrimaryButton for ${theme.id} is not implemented yet.');
    }
  }

  /// C05 — "Stepped-corner rectangle, lime fill, 2px black outline, 2px
  /// top/left light bevel, 2px bottom/right dark bevel, hard shadow(4,4)
  /// black. Label Press Start 2P 14 black + blinking ▶. Pressed = translate
  /// (4,4), shadow 0" (`design/nucatch-component-spec.md` Theme E C05).
  /// Press is a 1-frame decoration swap, not an eased animation (rules §3b
  /// Theme E O5) — [PixelChrome] just reads a boolean off [pressController].
  Widget _buildRetroPixel(
      BuildContext context, NuTheme theme, NuMotion motion) {
    final sizes = NuSizes.resolve(context);
    final height = _heightFor(sizes);
    final label =
        theme.labelUppercase ? widget.label.toUpperCase() : widget.label;
    final onFill = retroPixelOnColor(theme, theme.primary);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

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
          onTapDown: _disabled ? null : (_) => handlePressDown(),
          onTapUp: _disabled ? null : (_) => handlePressEnd(),
          onTapCancel: _disabled ? null : handlePressEnd,
          onTap: _disabled ? null : widget.onPressed,
          child: Opacity(
            opacity: _disabled ? 0.4 : 1,
            child: Container(
              decoration: BoxDecoration(
                border: _focused
                    ? Border.all(color: theme.primary, width: 2)
                    : null,
              ),
              padding: const EdgeInsets.all(2),
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: pressController,
                  builder: (context, child) {
                    final pressed = pressT > 0.5;
                    return PixelChrome(
                      fill: theme.primary,
                      outline: theme.outline,
                      outlineWidth: theme.outlineWidth,
                      shadowDepth: theme.edgeShadowDepth,
                      pressed: pressed,
                      height: height,
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.icon != null) ...[
                              Icon(widget.icon, size: 22, color: onFill),
                              const SizedBox(width: 8),
                            ],
                            Text(label,
                                style: theme.label.copyWith(color: onFill)),
                            if (widget.pulse && !_disabled) ...[
                              const SizedBox(width: 8),
                              PixelBlink(
                                period: motion.ctaPulse,
                                enabled: !reduceMotion,
                                child: Icon(Icons.play_arrow,
                                    size: 16, color: onFill),
                              ),
                            ],
                          ],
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

  /// C05 — "Flat full-width bar radius 16, yellow, black Inter 700 text, no
  /// shadow. Pressed = black fill, yellow text (wipe)" + O3 "Press = fill
  /// wipes left->right (yellow->black text invert); no scale, 180ms
  /// easeInOut" (component-spec / rules §3 + §3b Theme F). No idle pulse
  /// loop — `widget.pulse` is intentionally ignored (Theme Lock F: "no
  /// gradients, no glows", and O3 describes no idle motif for this button).
  Widget _buildBoldSwiss(BuildContext context, NuTheme theme, NuMotion motion) {
    final sizes = NuSizes.resolve(context);
    final height = _heightFor(sizes);
    final iconSize = _iconSizeFor(height);
    final fontSize = height * 0.37;
    // component-spec §3 Theme F Fonts row: "Label sentence case" — a fixed
    // theme-level rule, not a per-call-site opt-in, so this reads
    // `theme.labelUppercase` directly instead of `widget.caps` (same
    // precedent `_buildNeonArcade` below already established for its own
    // fixed-uppercase rule) — callers that don't pass `caps: false` (most
    // of them; only Game Over/You Win do) still get sentence case here.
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
          onTapDown: _disabled ? null : (_) => handlePressDown(),
          onTapUp: _disabled ? null : (_) => handlePressEnd(),
          onTapCancel: _disabled ? null : handlePressEnd,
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
                  animation: pressController,
                  builder: (context, child) {
                    final fillColor =
                        Color.lerp(theme.primary, theme.surface, pressT)!;
                    final textColor =
                        Color.lerp(theme.onPrimary, theme.primary, pressT)!;
                    return Container(
                      height: height,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(theme.radiusButton),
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
                                    size: iconSize, color: textColor),
                                const SizedBox(width: 8),
                              ],
                              Text(
                                label,
                                style: theme.label.copyWith(
                                  fontSize: fontSize,
                                  color: textColor,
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

  /// C05 — "Wobbly rounded-rect ink outline + highlighter fill (slightly
  /// offset, rough edges); text ink. Offset ink 'shadow' line (3,3)"
  /// (component-spec §3 Theme G). Registry `.btn-primary`'s own wobble is
  /// an elliptical/asymmetric `border-radius` per corner, not a jittered
  /// path — ported the same way here (same convention
  /// `doodle_notebook.dart`'s `radiusButton` doc comment documents for
  /// every other wobble shape in this theme). Press = ink squiggle hatch +
  /// slight settle, no gradient/glow pulse (Theme Lock: "no gradients").
  Widget _buildDoodleNotebook(
      BuildContext context, NuTheme theme, NuMotion motion) {
    final sizes = NuSizes.resolve(context);
    final height = _heightFor(sizes);
    final iconSize = _iconSizeFor(height);
    final fontSize = height * 0.37;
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
          onTapDown: _disabled ? null : (_) => handlePressDown(),
          onTapUp: _disabled ? null : (_) => handlePressEnd(),
          onTapCancel: _disabled ? null : handlePressEnd,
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
                  animation: pressController,
                  builder: (context, child) {
                    final pressT =
                        motion.pressCurve.transform(pressController.value);
                    final translate = lerpDouble(0, 2, pressT)!;
                    final shadowOffset =
                        lerpDouble(theme.edgeShadowDepth, 1, pressT)!;
                    return Transform.translate(
                      offset: Offset(translate, translate),
                      child: Container(
                        height: height,
                        width: double.infinity,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: theme.gradPrimary,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(26),
                            topRight: Radius.elliptical(225, 20),
                            bottomRight: const Radius.circular(20),
                            bottomLeft: Radius.elliptical(255, 24),
                          ),
                          border: Border.all(
                              color: theme.edgePrimary,
                              width: theme.outlineWidth),
                          boxShadow: _disabled
                              ? const []
                              : [
                                  BoxShadow(
                                    offset: Offset(shadowOffset, shadowOffset),
                                    color: theme.edgePrimary,
                                  ),
                                ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (pressT > 0)
                              Positioned.fill(
                                child: ClipRect(
                                  child: CustomPaint(
                                    painter: _DoodleHatchPainter(
                                      color: theme.outline
                                          .withValues(alpha: 0.18 * pressT),
                                    ),
                                  ),
                                ),
                              ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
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
                          ],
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

  /// Component-spec §3 Theme C C05: "Puffy mint clay pill radius 32: fill
  /// `#6ED7A4`, darker rim `#4FB487` via `Border` 2px, soft drop shadow
  /// (0,8) blur 16 `#4FB487` 35%, inner top-left highlight (radial white
  /// 45%), text white Fredoka 700 with dark-brown 1px shadow. Pressed =
  /// squash (rules O3)" — registry `.btn-primary.is-pressed{transform:
  /// scale(1.05,.92)}`. Entirely the generic glossy-edge recipe
  /// (`edgeShadowDepth`/`innerHighlightOpacity`/`outlineWidth`), just a flat
  /// fill + soft blurred shadow + rim border instead of Teal Glow's 3-stop
  /// gradient + hard offset edge.
  Widget _buildClayToy(BuildContext context, NuTheme theme, NuMotion motion) {
    final sizes = NuSizes.resolve(context);
    final height = _heightFor(sizes);
    final iconSize = _iconSizeFor(height);
    final fontSize = height * 0.37;
    final label = widget.caps ? widget.label.toUpperCase() : widget.label;
    const darkBrownTextShadow = Color(0x803B2212);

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
          onTapDown: _disabled ? null : (_) => handlePressDown(),
          onTapUp: _disabled ? null : (_) => handlePressEnd(),
          onTapCancel: _disabled ? null : handlePressEnd,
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
                      Listenable.merge([_pulseController, pressController]),
                  builder: (context, child) {
                    final pressT =
                        motion.pressCurve.transform(pressController.value);
                    // O3 "idle jelly wobble" — a light breathe, not a full
                    // spring simulation.
                    final wobble = widget.pulse && !_disabled
                        ? 1 +
                            0.015 *
                                motion.ctaPulseCurve
                                    .transform(_pulseController.value)
                        : 1.0;
                    final scaleX = lerpDouble(wobble, 1.05, pressT)!;
                    final scaleY = lerpDouble(wobble, 0.92, pressT)!;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
                      child: Container(
                        height: height,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: theme.primary,
                          borderRadius: BorderRadius.circular(height / 2),
                          border: Border.all(
                            color: theme.edgePrimary,
                            width: theme.outlineWidth,
                          ),
                          boxShadow: _disabled
                              ? const []
                              : [
                                  BoxShadow(
                                    offset: Offset(0, theme.edgeShadowDepth),
                                    blurRadius: 16,
                                    spreadRadius: -3,
                                    color: theme.edgePrimary
                                        .withValues(alpha: 0.45),
                                  ),
                                ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(height / 2),
                          child: Stack(
                            children: [
                              Positioned(
                                top: 3,
                                left: 3,
                                right: 3,
                                height: height * 0.42,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(height / 2 - 3),
                                      bottom: Radius.circular(height),
                                    ),
                                    gradient: RadialGradient(
                                      center: const Alignment(-0.5, -0.9),
                                      radius: 1.3,
                                      colors: [
                                        Colors.white.withValues(
                                            alpha: theme.innerHighlightOpacity),
                                        Colors.white.withValues(alpha: 0),
                                      ],
                                    ),
                                  ),
                                ),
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
                                            shadows: const [
                                              Shadow(
                                                color: darkBrownTextShadow,
                                                offset: Offset(0, 1),
                                              ),
                                            ],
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

  Widget _buildNeonArcade(
      BuildContext context, NuTheme theme, NuMotion motion) {
    // C05 — "Transparent dark #0B0420 60% fill, 2px cyan outline radius 14,
    // bloom 16-24; label cyan Exo 2 700 UPPER with glow. Pressed: outline ->
    // magenta" (component-spec §3 Theme B C05); HTML `.btn-primary` (the
    // registry + screen sheets, this audit's authoritative reference):
    // `background:rgba(11,4,32,.55)` constant — the fill never turns solid
    // cyan or shifts to magenta on press, only the border/text/glow do, and
    // the shape is a full pill (`border-radius:999px`), not `radiusCard`/14.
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
          onTapDown: _disabled ? null : (_) => handlePressDown(),
          onTapUp: _disabled ? null : (_) => handlePressEnd(),
          onTapCancel: _disabled ? null : handlePressEnd,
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
                      Listenable.merge([_pulseController, pressController]),
                  builder: (context, child) {
                    final pressT =
                        motion.pressCurve.transform(pressController.value);
                    final glowColor =
                        Color.lerp(theme.primary, theme.energy, pressT)!;
                    final idleBlur = lerpDouble(
                      theme.glowBlurMin,
                      theme.glowBlurMax,
                      motion.ctaPulseCurve.transform(_pulseController.value),
                    )!;
                    final blur =
                        lerpDouble(idleBlur, theme.glowBlurMax, pressT)!;
                    return Container(
                      height: height,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.surfaceDim.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(height / 2),
                        border: Border.all(
                          color: glowColor,
                          width: theme.outlineWidth,
                        ),
                        boxShadow: _disabled
                            ? const []
                            : [
                                BoxShadow(
                                  color: glowColor.withValues(
                                      alpha: lerpDouble(0.7, 0.85, pressT)!),
                                  blurRadius: blur,
                                ),
                                BoxShadow(
                                  color: glowColor.withValues(
                                      alpha: lerpDouble(0.15, 0.25, pressT)!),
                                  blurRadius: lerpDouble(10, 12, pressT)!,
                                  blurStyle: BlurStyle.inner,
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
                                Icon(widget.icon, size: 24, color: glowColor),
                                const SizedBox(width: 8),
                              ],
                              Text(
                                label,
                                style: theme.label.copyWith(color: glowColor),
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

  /// C05 — "`BeveledRectangleBorder` radius 8 [10 per the registry's own
  /// `--chamfer`], transparent cyan 12% fill, 1px cyan border, outer glow
  /// cyan 35%, corner bracket marks drawn outside; label Orbitron 16 white
  /// UPPER. Pressed = fill cyan 35% + flash"
  /// (`design/nucatch-component-spec.md` Theme H, row C05). Glow breathes
  /// `theme.glowBlurMin`-`theme.glowBlurMax` on the idle pulse (O3, 1.6s
  /// loop) and jumps past `glowBlurMax` on press, matching the registry's
  /// `.is-pressed` rule (`0 0 26px 4px` vs the default `0 0 16px 1px`).
  Widget _buildHoloHud(BuildContext context, NuTheme theme, NuMotion motion) {
    final sizes = NuSizes.resolve(context);
    final height = _heightFor(sizes);
    final iconSize = _iconSizeFor(height);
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
          onTapDown: _disabled ? null : (_) => handlePressDown(),
          onTapUp: _disabled ? null : (_) => handlePressEnd(),
          onTapCancel: _disabled ? null : handlePressEnd,
          onTap: _disabled ? null : widget.onPressed,
          child: Opacity(
            opacity: _disabled ? 0.4 : 1,
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation:
                    Listenable.merge([_pulseController, pressController]),
                builder: (context, child) {
                  final pressT =
                      motion.pressCurve.transform(pressController.value);
                  final idleBlur = lerpDouble(
                    theme.glowBlurMin,
                    theme.glowBlurMax,
                    motion.ctaPulseCurve.transform(_pulseController.value),
                  )!;
                  final blur =
                      lerpDouble(idleBlur, theme.glowBlurMax * 1.6, pressT)!;
                  final fillAlpha = lerpDouble(0.12, 0.35, pressT)!;
                  final borderColor =
                      _focused ? theme.onPrimary : theme.primary;

                  return HoloBrackets(
                    color: theme.primary,
                    opacity: _disabled ? 0.3 : 1,
                    child: Container(
                      height: height,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        color: theme.primary.withValues(alpha: fillAlpha),
                        shape: holoChamfer(theme.radiusButton,
                            color: borderColor, width: theme.outlineWidth),
                        shadows: _disabled
                            ? const []
                            : [
                                BoxShadow(
                                  color: theme.primary.withValues(alpha: 0.5),
                                  blurRadius: blur,
                                  spreadRadius: lerpDouble(1, 4, pressT)!,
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
                                    size: iconSize, color: theme.onPrimary),
                                const SizedBox(width: 8),
                              ],
                              Text(
                                label,
                                style: theme.label.copyWith(
                                  color: theme.onPrimary,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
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

  /// Idle glow blur that breathes between [idleMin] and [idleMax] while the
  /// CTA pulse is active (holding at [idleMin] otherwise), easing down to
  /// [pressed] as the button is pressed — the glow recipe `_buildTealGlow`
  /// and `_buildChristmasNewYear` both use for their primary glow
  /// `BoxShadow` (`--nu-elev-primary`'s resting 22px breathing to 34px at
  /// the pulse's peak, settling to `--nu-elev-primary-pressed`'s 12px on
  /// press). Shared so any other theme variant wanting the same breathe-
  /// then-settle curve doesn't have to re-derive it.
  double _glowBlur({
    required bool pulseActive,
    required double pressT,
    double idleMin = 22,
    double idleMax = 34,
    double pressed = 12,
  }) {
    final idle = pulseActive
        ? lerpDouble(idleMin, idleMax, _pulseController.value)!
        : idleMin;
    return lerpDouble(idle, pressed, pressT)!;
  }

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
          onTapDown: _disabled ? null : (_) => handlePressDown(),
          onTapUp: _disabled ? null : (_) => handlePressEnd(),
          onTapCancel: _disabled ? null : handlePressEnd,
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
                      Listenable.merge([_pulseController, pressController]),
                  builder: (context, child) {
                    final pressT =
                        motion.pressCurve.transform(pressController.value);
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
                    final glowBlur =
                        _glowBlur(pulseActive: pulseActive, pressT: pressT);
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

  /// Holly-leaf scalloped pill (`.plans/christmas-button-shape/PLAN.md`) —
  /// top edge gets 3 convex scallop bumps + 2 flat valleys (via
  /// [HollyScallop]/[HollyScallopClipper]) instead of Teal Glow's plain
  /// straight edge; bottom/sides stay the ordinary stadium cap. The old
  /// straight-line twinkling lights strip now dips into each valley
  /// ([_ChristmasLightsPainter] samples [HollyScallop.topEdgePointAt]), and
  /// a small red berry ([HollyBerryPainter]) nestles in each valley. Reuses
  /// [_pulseController] for the twinkle (already wired to `motion.ctaPulse`
  /// timing and reduce-motion by [_syncPulse]) so the lights animate
  /// exactly when the CTA pulse itself is active, and sit as
  /// static-but-colorful dots otherwise — no extra animation controller.
  /// The glossy edge-shadow/glow, previously a `BoxDecoration.boxShadow`
  /// riding `BorderRadius`, is hand-painted by [HollyScallopEdgePainter]
  /// since a custom path can't ride that shortcut.
  Widget _buildChristmasNewYear(
      BuildContext context, NuTheme theme, NuMotion motion) {
    final sizes = NuSizes.resolve(context);
    final height = _heightFor(sizes);
    final iconSize = _iconSizeFor(height);
    final fontSize = height * 0.37; // renderVals(): round(px * 0.37)
    final label = widget.caps ? widget.label.toUpperCase() : widget.label;
    final radius = height / 2;
    // Bumps rise *above* a plain pill's top edge, so the paint box (and
    // everything clipped against it) must be taller than `height` by this
    // much, or the bump portion of the fill falls outside its own render
    // bounds and the clip has nothing there to reveal.
    final bumpH = HollyScallop.bumpHeight(radius);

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
          onTapDown: _disabled ? null : (_) => handlePressDown(),
          onTapUp: _disabled ? null : (_) => handlePressEnd(),
          onTapCancel: _disabled ? null : handlePressEnd,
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
                      Listenable.merge([_pulseController, pressController]),
                  builder: (context, child) {
                    final pressT =
                        motion.pressCurve.transform(pressController.value);
                    final edgeDepth = lerpDouble(5.0, 2.0, pressT)!;
                    final translateY = lerpDouble(0, 3, pressT)!;
                    final pulseActive = widget.pulse &&
                        !_disabled &&
                        _pulseController.isAnimating;
                    final glowBlur =
                        _glowBlur(pulseActive: pulseActive, pressT: pressT);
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
                      child: SizedBox(
                        height: height + bumpH,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: HollyScallopEdgePainter(
                            radius: radius,
                            edgeDepth: edgeDepth,
                            edgeColor: theme.edgePrimary,
                            glowColor: theme.glowPrimary,
                            glowAlpha: glowAlpha,
                            glowBlur: glowBlur,
                            disabled: _disabled,
                          ),
                          child: ClipPath(
                            clipper: HollyScallopClipper(radius: radius),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: Gradient.lerp(theme.gradPrimary,
                                    theme.gradPrimaryPressed, pressT),
                              ),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: IgnorePointer(
                                      child: CustomPaint(
                                        painter: _ChristmasLightsPainter(
                                          t: _pulseController.value,
                                          radius: radius,
                                          gold: theme.gold,
                                          green: theme.easy,
                                          red: theme.extreme,
                                          blue: theme.info,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: IgnorePointer(
                                      child: CustomPaint(
                                        painter: HollyBerryPainter(
                                          radius: radius,
                                          color: theme.tertiary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: bumpH,
                                    left: 0,
                                    right: 0,
                                    height: height,
                                    child: IgnorePointer(
                                        child: _ShineStreak(t: shineT)),
                                  ),
                                  Positioned(
                                    top: bumpH,
                                    left: 0,
                                    right: 0,
                                    height: height,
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
                                ],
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
    _syncRotate(MediaQuery.disableAnimationsOf(context));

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
          onTapDown: _disabled ? null : (_) => handlePressDown(),
          onTapUp: _disabled ? null : (_) => handlePressEnd(),
          onTapCancel: _disabled ? null : handlePressEnd,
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
                  animation: Listenable.merge(
                      [_pulseController, pressController, _rotateController]),
                  builder: (context, child) {
                    final pressT =
                        motion.pressCurve.transform(pressController.value);
                    final idleGlow = theme.glowBlurMin +
                        (theme.glowBlurMax - theme.glowBlurMin) *
                            motion.ctaPulseCurve
                                .transform(_pulseController.value);
                    final glowBlur =
                        lerpDouble(idleGlow, theme.glowBlurMax * 2.2, pressT)!;
                    final glowAlpha = lerpDouble(0.3, 0.75, pressT)!;

                    // Both the board (`cosmic_board_v2.jpg` C05) and the
                    // screens montage (`cosmic_screens_phone_en_v2.jpg`
                    // panel 1, "Instant Start") show this as a vivid,
                    // saturated teal-to-mint glowing pill, not a muted
                    // blue-grey frosted one — the earlier "muted FROSTED
                    // pill" deviation (sampled rgb(101,132,166)→rgb(69,77,108))
                    // was a misread, corrected here (Phase 2, same failure
                    // mode already found twice elsewhere this cycle:
                    // NuRankBadge's crown, NuScanIndicator's shape).
                    final heroGlass = LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.lerp(theme.primary, theme.tertiary, pressT * 0.6)!
                            .withValues(alpha: lerpDouble(0.88, 0.95, pressT)!),
                        Color.lerp(
                                theme.success, theme.tertiary, pressT * 0.35)!
                            .withValues(alpha: lerpDouble(0.85, 0.95, pressT)!),
                      ],
                    );
                    // O3 — "press = inner glow": a soft aurora-tinted radial
                    // wash inside the glass, separate from the outer
                    // BoxShadow glow and the press-dust sparkles, brightening
                    // with press.
                    final innerGlow = RadialGradient(
                      colors: [
                        theme.gold
                            .withValues(alpha: lerpDouble(0, 0.35, pressT)!),
                        theme.gold.withValues(alpha: 0),
                      ],
                    );

                    // C05: "Frosted glass capsule ... with 1.5px aurora
                    // border (SweepGradient teal → violet → gold)"
                    // (`design/nucatch-component-spec.md`). Border via the
                    // padding trick (`Border.all` can't carry a gradient):
                    // an outer SweepGradient-filled pill inset by
                    // `theme.outlineWidth` around the inner glass content.
                    // The sweep's stops lerp toward `theme.tertiary` on
                    // press, preserving the board's "pressed state glows
                    // violet" deviation noted above instead of discarding it.
                    final auroraEdge =
                        Color.lerp(theme.primary, theme.tertiary, pressT)!;
                    final auroraMid =
                        Color.lerp(theme.gold, theme.tertiary, pressT)!;
                    return Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Transform.translate(
                          offset: Offset(0, lerpDouble(0, 2, pressT)!),
                          child: Container(
                            height: height,
                            width: double.infinity,
                            padding: EdgeInsets.all(theme.outlineWidth),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(height / 2),
                              gradient: SweepGradient(
                                transform: GradientRotation(
                                    _rotateController.value * 2 * math.pi),
                                colors: [
                                  auroraEdge,
                                  theme.tertiary,
                                  auroraMid,
                                  auroraEdge,
                                ],
                              ),
                              boxShadow: _disabled
                                  ? const []
                                  : [
                                      BoxShadow(
                                        color: auroraEdge.withValues(
                                            alpha: glowAlpha),
                                        blurRadius: glowBlur,
                                        spreadRadius: lerpDouble(2, 6, pressT)!,
                                      ),
                                    ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                  height / 2 - theme.outlineWidth),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                          sigmaX: 14, sigmaY: 14),
                                      child: Container(
                                          decoration: BoxDecoration(
                                              gradient: heroGlass)),
                                    ),
                                  ),
                                  if (pressT > 0)
                                    Positioned.fill(
                                      child: IgnorePointer(
                                        child: Container(
                                          decoration: BoxDecoration(
                                              gradient: innerGlow),
                                        ),
                                      ),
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

/// A 45°-diagonal scribble-hatch overlay — Doodle's press feedback inside a
/// button/key (registry `.btn-primary`/`.key.is-pressed`'s own
/// `repeating-linear-gradient(45deg, …)` texture), drawn as a
/// `CustomPainter` instead of a CSS repeating gradient.
class _DoodleHatchPainter extends CustomPainter {
  final Color color;
  const _DoodleHatchPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    const period = 6.0;
    final diag = size.width + size.height;
    for (double d = -size.height; d < diag; d += period) {
      canvas.drawLine(
        Offset(d, 0),
        Offset(d - size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DoodleHatchPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// A small strand of colored, twinkling light bulbs along the inside top
/// edge of the Christmas & New Year primary button — same twinkle recipe
/// `_ChristmasBackgroundPainter`'s garland bulbs use in `nu_background.dart`
/// (fixed-seed per-bulb phase offset, sine-eased brightness, soft blur glow
/// + solid core), cycling through the classic four-color incandescent set
/// (gold/green/red/blue) instead of one warm tone. A small fixed bulb count,
/// not `motion.ambientParticles` — that knob is tuned for full-screen
/// density and would be far too dense packed onto a button.
///
/// [t] is the button's own `_pulseController` value, passed straight
/// through: it loops while the CTA pulse is active and sits pinned at 0.5
/// (a static, non-animated frame — still colorful, just not twinkling)
/// otherwise, so no extra animation controller is needed.
class _ChristmasLightsPainter extends CustomPainter {
  static const _bulbCount = 6;

  final double t;
  final double radius;
  final Color gold;
  final Color green;
  final Color red;
  final Color blue;

  _ChristmasLightsPainter({
    required this.t,
    required this.radius,
    required this.gold,
    required this.green,
    required this.red,
    required this.blue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [gold, green, red, blue];
    final rnd = math.Random(41); // fixed seed: deterministic for goldens
    for (var i = 0; i < _bulbCount; i++) {
      final fx = (i + 0.5) / _bulbCount;
      // Dips into each scallop valley instead of a straight line — same
      // path the shape itself is cut from (`HollyScallop.topEdgePointAt`).
      final p = HollyScallop.topEdgePointAt(size, radius, fx);
      final phaseSeed = rnd.nextDouble();
      final twinkle =
          0.5 + 0.5 * math.sin((phaseSeed + t) * 2 * math.pi + i * 0.9);
      final opacity = twinkle.clamp(0.0, 1.0);
      final color = colors[i % colors.length];
      canvas.drawCircle(
        p,
        5,
        Paint()
          ..color = color.withValues(alpha: opacity * 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(
        p,
        2.2,
        Paint()..color = color.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChristmasLightsPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.radius != radius ||
      oldDelegate.gold != gold ||
      oldDelegate.green != green ||
      oldDelegate.red != red ||
      oldDelegate.blue != blue;
}
