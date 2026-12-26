import 'dart:math' as math;
import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';

import '../theme/nu_reduce_motion.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';
import 'nu_holly_scallop_border.dart';
import 'nu_pressable.dart';

/// C06 — a secondary action (Start, Top Score, Settings, About, Exit).
/// `design/nucatch-component-spec.md` §2/§3 C06;
/// `design/HANDOFF_teal_glow.md` step 2 / `design/canvas/NuSecondaryButton.dc.html`
/// for the exact Teal Glow look.
///
/// Same construction as [NuPrimaryButton] (per the spec: "Same as C05 but..."),
/// just smaller and without the idle pulse loop.
class NuSecondaryButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  /// `design/canvas/NuSecondaryButton.dc.html` `caps` prop — per-instance
  /// uppercase override (default true), not theme-wide.
  final bool caps;

  /// `design/canvas/NuSecondaryButton.dc.html` `iconSize` prop.
  final double iconSize;

  /// Error tone for a destructive/confirming state (e.g. the match menu's
  /// "Tap again to forfeit"): the label + icon read [NuTheme.error] — or,
  /// on the themes whose label sits on a solid colour tile (Retro Pixel,
  /// Clay Toy), the tile itself does. Same shape, size and press motion.
  final bool danger;

  const NuSecondaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.caps = true,
    this.iconSize = 18,
    this.danger = false,
  });

  @override
  State<NuSecondaryButton> createState() => _NuSecondaryButtonState();
}

class _NuSecondaryButtonState extends State<NuSecondaryButton>
    with TickerProviderStateMixin, NuPressable<NuSecondaryButton> {
  /// O3 — "Aurora gradient edge rotates around the capsule" (Cosmic only).
  late final AnimationController _rotateController;
  bool get _disabled => widget.onPressed == null;

  /// [normal], or [NuTheme.error] while [NuSecondaryButton.danger] is set.
  Color _tone(NuTheme theme, Color normal) =>
      widget.danger ? theme.error : normal;

  @override
  void initState() {
    super.initState();
    _rotateController =
        AnimationController(vsync: this, duration: const Duration(seconds: 6));
  }

  @override
  void dispose() {
    _rotateController.dispose();
    super.dispose();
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
    switch (theme.id) {
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme, motion);
      case NuThemeId.cosmic:
        return _buildCosmic(context, theme, motion);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(context, theme, motion);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.tealGlow:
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
            'NuSecondaryButton for ${theme.id} is not implemented yet.');
    }
  }

  /// C06 — "Same shape [as C05]; colors cycle lime / orange / sky / red"
  /// (`design/nucatch-component-spec.md` Theme E C06). No per-instance color
  /// prop exists on [NuSecondaryButton] (unlike [NuChoiceCard]'s `variant`),
  /// so this always renders the orange tile — the registry's secondary rows
  /// (Start / Top Score / Settings / About / Exit) are consistently orange,
  /// reserving lime for the primary CTA and sky/red for difficulty/combat.
  Widget _buildRetroPixel(
      BuildContext context, NuTheme theme, NuMotion motion) {
    final height = NuSizes.resolve(context).buttonSecondary;
    final label = widget.caps ? widget.label.toUpperCase() : widget.label;
    final fill = widget.danger ? theme.error : theme.secondary;
    final onFill = retroPixelOnColor(theme, fill);

    return Semantics(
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
              animation: pressController,
              builder: (context, child) {
                final pressed = pressT > 0.5;
                return PixelChrome(
                  fill: fill,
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
                          Icon(widget.icon,
                              size: widget.iconSize, color: onFill),
                          const SizedBox(width: 8),
                        ],
                        Text(label, style: theme.label.copyWith(color: onFill)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// C06 — "Flat outline bar 1.5px in text color, radius 16" (component-spec
  /// §3 Theme F). Same flat wipe-on-press language as C05 (O3), just
  /// outlined instead of filled at rest.
  Widget _buildBoldSwiss(BuildContext context, NuTheme theme, NuMotion motion) {
    final height = NuSizes.resolve(context).buttonSecondary;
    final fontSize = height * 0.34;
    // See `nu_primary_button.dart`'s identical comment — "Label sentence
    // case" is a fixed theme rule, so this keys off `theme.labelUppercase`
    // rather than `widget.caps` (the `_buildNeonArcade` precedent below).
    final label =
        theme.labelUppercase ? widget.label.toUpperCase() : widget.label;

    return Semantics(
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
              animation: pressController,
              builder: (context, child) {
                final fillColor =
                    Color.lerp(Colors.transparent, theme.onSurface, pressT)!;
                final textColor = Color.lerp(
                    _tone(theme, theme.onSurface), theme.surface, pressT)!;
                return Container(
                  height: height,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: BorderRadius.circular(height / 2),
                    border: Border.all(
                        color: theme.onSurface, width: theme.outlineWidth),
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
                                size: widget.iconSize, color: textColor),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            label,
                            style: theme.label
                                .copyWith(fontSize: fontSize, color: textColor),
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
    );
  }

  /// C06 — "Same outline, paper fill, small doodle icon left; text ink"
  /// (component-spec §3 Theme G). Registry `.btn-secondary`: paper-card
  /// fill, 2px ink border, wobbly asymmetric (elliptical) corner radii,
  /// hard ink offset shadow; press = squash toward the shadow (same "ink
  /// squiggle + slight press" family as the primary button, without the
  /// highlighter fill). `theme.labelUppercase` (false) wins over
  /// `widget.caps`'s per-instance default so Doodle never uppercases.
  Widget _buildDoodleNotebook(
      BuildContext context, NuTheme theme, NuMotion motion) {
    final height = NuSizes.resolve(context).buttonSecondary;
    final fontSize = height * 0.34;
    final label =
        theme.labelUppercase ? widget.label.toUpperCase() : widget.label;

    return Semantics(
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
                      color: theme.surface,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: Radius.elliptical(220, 16),
                        bottomRight: const Radius.circular(18),
                        bottomLeft: Radius.elliptical(220, 18),
                      ),
                      border: Border.all(
                          color: theme.outline, width: theme.outlineWidth),
                      boxShadow: _disabled
                          ? const []
                          : [
                              BoxShadow(
                                offset: Offset(shadowOffset, shadowOffset),
                                color: theme.outline,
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
                                  size: widget.iconSize,
                                  color: _tone(theme, theme.onSurface)),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              label,
                              style: theme.label.copyWith(
                                fontSize: fontSize,
                                color: _tone(theme, theme.onSurface),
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
    );
  }

  /// Component-spec §3 Theme C C06: "Pastel clay pills: coral, butter,
  /// lilac, peach, same construction, h 52" — [NuSecondaryButton] has no
  /// per-instance color variant param (Teal Glow and Cosmic both render
  /// every secondary button in one fixed color too), so this uses the
  /// registry's first-listed/most common instance (`Start` = coral,
  /// `theme.secondary`/`edgeSecondary`) for all of them — a flagged,
  /// accepted deviation from the registry's 3-color variety, not a missing
  /// feature (adding a color-variant param is a widget-API change outside
  /// this pass's guardline).
  Widget _buildClayToy(BuildContext context, NuTheme theme, NuMotion motion) {
    final height = NuSizes.resolve(context).buttonSecondary;
    final fontSize = height * 0.34;
    final label = widget.caps ? widget.label.toUpperCase() : widget.label;
    const darkBrownTextShadow = Color(0x803B2212);

    return Semantics(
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
              animation: pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(pressController.value);
                final scaleX = lerpDouble(1.0, 1.05, pressT)!;
                final scaleY = lerpDouble(1.0, 0.92, pressT)!;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
                  child: Container(
                    height: height,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: widget.danger ? theme.error : theme.secondary,
                      borderRadius: BorderRadius.circular(height / 2),
                      border: Border.all(
                        color: theme.edgeSecondary,
                        width: theme.outlineWidth,
                      ),
                      boxShadow: _disabled
                          ? const []
                          : [
                              BoxShadow(
                                offset: Offset(0, theme.edgeShadowDepth * 0.5),
                                blurRadius: 12,
                                spreadRadius: -2,
                                color:
                                    theme.edgeSecondary.withValues(alpha: 0.4),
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
                                    Colors.white.withValues(alpha: 0.4),
                                    Colors.white.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (widget.icon != null) ...[
                                      Icon(widget.icon,
                                          size: widget.iconSize,
                                          color: Colors.white),
                                      const SizedBox(width: 8),
                                    ],
                                    Text(
                                      label,
                                      style: theme.label.copyWith(
                                        fontSize: fontSize,
                                        color: Colors.white,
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
    );
  }

  Widget _buildNeonArcade(NuTheme theme, NuMotion motion) {
    // C06 — "Same as C05 but h 52, outline 1.5px, bloom 10" (component-spec
    // §3 Theme B C06); HTML `.btn-secondary`: `background:rgba(11,4,32,.55)`
    // constant, `border:1.5px solid cyan`, `color:cyan`, single
    // `box-shadow:0 0 10px rgba(cyan,.45)` (no idle breathe, no separate
    // pressed rule anywhere in the registry) — "Same as C05" read as the
    // cyan->magenta press swap, scaled down to this one static glow level.
    const outlineWidth = 1.5; // C06: "outline 1.5px" (C05 uses 2px)
    const glowBlur = 10.0; // C06: "bloom 10" (static, no idle breathe)
    final label =
        theme.labelUppercase ? widget.label.toUpperCase() : widget.label;

    return Semantics(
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
              animation: pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(pressController.value);
                final borderColor = Color.lerp(
                    _tone(theme, theme.primary), theme.energy, pressT)!;
                return Container(
                  height: 52,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.surfaceDim.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: borderColor, width: outlineWidth),
                    boxShadow: _disabled
                        ? const []
                        : [
                            BoxShadow(
                              color: borderColor.withValues(
                                  alpha: lerpDouble(0.45, 0.65, pressT)!),
                              blurRadius: glowBlur,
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
                            Icon(widget.icon, size: 20, color: borderColor),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            label,
                            style: theme.label
                                .copyWith(fontSize: 14, color: borderColor),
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
    );
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme, NuMotion motion) {
    final height = NuSizes.resolve(context).buttonSecondary;
    final fontSize = height * 0.34; // nu.css: calc(button-secondary * 0.34)
    final label = widget.caps ? widget.label.toUpperCase() : widget.label;
    // `--md-sys-color-on-secondary` is `#FFFFFF` — identical to `onSurface`
    // post step-1 correction, so no dedicated theme field is needed.
    final onSecondary = _tone(theme, theme.onSurface);

    return Semantics(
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
              animation: pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(pressController.value);
                // nu.css doesn't override `.nu-btn--secondary`'s box-shadow
                // on `:active` — only the generic `.nu-btn:active {
                // transform: translateY(3px) }` applies, so the 4px edge
                // itself stays constant and the whole pill (edge included)
                // just shifts down.
                final translateY = lerpDouble(0, 3, pressT)!;
                return Transform.translate(
                  offset: Offset(0, translateY),
                  child: Container(
                    height: height,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: theme.gradSecondary,
                      borderRadius: BorderRadius.circular(height / 2),
                      boxShadow: _disabled
                          ? const []
                          : [
                              BoxShadow(
                                offset: const Offset(0, 4),
                                color: theme.edgeSecondary,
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
                              height: 1,
                              color: Colors.white.withValues(
                                  alpha: theme.innerHighlightOpacity),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (widget.icon != null) ...[
                                      Icon(widget.icon,
                                          size: widget.iconSize,
                                          color: onSecondary),
                                      const SizedBox(width: 8),
                                    ],
                                    Text(
                                      label,
                                      style: theme.label.copyWith(
                                        fontSize: fontSize,
                                        color: onSecondary,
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
    );
  }

  /// Holly-leaf scalloped pill (`.plans/christmas-button-shape/PLAN.md`) —
  /// same `gradSecondary` fill / `edgeSecondary` offset-shadow / press-
  /// translate recipe as [_buildTealGlow] (which this theme bridged to
  /// before this shape), just clipped to [HollyScallopClipper]'s 3-bump/
  /// 2-valley top edge with a [HollyBerryPainter] berry in each valley. No
  /// string lights here — those stay a primary-only accessory.
  Widget _buildChristmasNewYear(
      BuildContext context, NuTheme theme, NuMotion motion) {
    final height = NuSizes.resolve(context).buttonSecondary;
    final fontSize = height * 0.34;
    final label = widget.caps ? widget.label.toUpperCase() : widget.label;
    final onSecondary = _tone(theme, theme.onSurface);
    final radius = height / 2;
    // Bumps rise *above* a plain pill's top edge, so the paint box (and
    // everything clipped against it) must be taller than `height` by this
    // much — see `HollyScallop` class doc.
    final bumpH = HollyScallop.bumpHeight(radius);

    return Semantics(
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
              animation: pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(pressController.value);
                final translateY = lerpDouble(0, 3, pressT)!;
                return Transform.translate(
                  offset: Offset(0, translateY),
                  child: SizedBox(
                    height: height + bumpH,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: HollyScallopEdgePainter(
                        radius: radius,
                        edgeDepth: 4,
                        edgeColor: theme.edgeSecondary,
                        disabled: _disabled,
                      ),
                      child: ClipPath(
                        clipper: HollyScallopClipper(radius: radius),
                        child: Container(
                          alignment: Alignment.center,
                          decoration:
                              BoxDecoration(gradient: theme.gradSecondary),
                          child: Stack(
                            children: [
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
                                                size: widget.iconSize,
                                                color: onSecondary),
                                            const SizedBox(width: 8),
                                          ],
                                          Text(
                                            label,
                                            style: theme.label.copyWith(
                                              fontSize: fontSize,
                                              color: onSecondary,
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
    );
  }

  Widget _buildCosmic(BuildContext context, NuTheme theme, NuMotion motion) {
    final height = NuSizes.resolve(context).buttonSecondary;
    final fontSize = height * 0.34;
    final label = widget.caps ? widget.label.toUpperCase() : widget.label;
    _syncRotate(nuReduceMotion(context));

    return Semantics(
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
              animation: Listenable.merge([pressController, _rotateController]),
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(pressController.value);
                final borderColor =
                    Color.lerp(theme.primary, theme.energy, pressT * 0.5)!;
                final glowAlpha = lerpDouble(0.2, 0.4, pressT)!;
                final glowBlur = lerpDouble(6, 12, pressT)!;
                // Cosmic secondary buttons are dark translucent "glass" (the
                // nebula shows through), not the opaque violet fill — per the
                // reference screens + component board C06. A subtle top→bottom
                // sheen over a semi-opaque dark body, with the aurora outline
                // and glow doing the colour work. Press brightens the body
                // slightly toward the primary.
                final glassGradient = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(
                            theme.surfaceBright, theme.primary, pressT * 0.2)!
                        .withValues(alpha: lerpDouble(0.55, 0.7, pressT)!),
                    theme.surfaceDim.withValues(alpha: 0.6),
                  ],
                );

                // C06: "Same glass capsule, thinner border" — 1px aurora
                // SweepGradient via the padding trick, same recipe as C05,
                // plus a real BackdropFilter blur so the capsule is actual
                // frosted glass, not just a translucent gradient fill.
                const borderWidth = 1.0;
                return Transform.translate(
                  offset: Offset(0, lerpDouble(0, 2, pressT)!),
                  child: Container(
                    height: height,
                    width: double.infinity,
                    padding: const EdgeInsets.all(borderWidth),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(height / 2),
                      gradient: SweepGradient(
                        transform: GradientRotation(
                            _rotateController.value * 2 * math.pi),
                        colors: [
                          borderColor,
                          theme.tertiary,
                          theme.gold,
                          borderColor,
                        ],
                      ),
                      boxShadow: _disabled
                          ? const []
                          : [
                              BoxShadow(
                                color:
                                    theme.primary.withValues(alpha: glowAlpha),
                                blurRadius: glowBlur,
                                spreadRadius: lerpDouble(1, 3, pressT)!,
                              ),
                            ],
                    ),
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(height / 2 - borderWidth),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                  decoration:
                                      BoxDecoration(gradient: glassGradient)),
                            ),
                          ),
                          // O3 — "press = inner glow".
                          if (pressT > 0)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(colors: [
                                      theme.gold.withValues(
                                          alpha: lerpDouble(0, 0.25, pressT)!),
                                      theme.gold.withValues(alpha: 0),
                                    ]),
                                  ),
                                ),
                              ),
                            ),
                          Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (widget.icon != null) ...[
                                      Icon(widget.icon,
                                          size: widget.iconSize,
                                          color: _tone(theme, theme.onSurface)),
                                      const SizedBox(width: 8),
                                    ],
                                    Text(
                                      label,
                                      style: theme.label.copyWith(
                                        fontSize: fontSize,
                                        color: _tone(theme, theme.onSurface),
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
    );
  }

  /// C06 — "Same [as C05], fill 6%, h 52" (`design/nucatch-component-spec.md`
  /// Theme H). Registry: `.btn-secondary{height:48;background:rgba(cyan,
  /// .06);border:1px solid cyan-dim}` + `.chamf-sm` (6px chamfer, the small
  /// variant — distinct from C05's 10px). No bracket marks, no idle pulse.
  Widget _buildHoloHud(BuildContext context, NuTheme theme, NuMotion motion) {
    final height = NuSizes.resolve(context).buttonSecondary;
    final label = widget.caps ? widget.label.toUpperCase() : widget.label;

    return Semantics(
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
              animation: pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(pressController.value);
                final fillAlpha = lerpDouble(0.06, 0.2, pressT)!;
                return Container(
                  height: height,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: theme.primary.withValues(alpha: fillAlpha),
                    shape: holoChamfer(theme.radiusKey,
                        color: theme.outline, width: theme.outlineWidth),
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
                                size: widget.iconSize,
                                color: _tone(theme, theme.onSurface)),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            label,
                            style: theme.label.copyWith(
                              fontSize: 14,
                              color: _tone(theme, theme.onSurface),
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
    );
  }
}
