import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

/// C02 — the 44x44 icon-only "back" control shown on every sub-screen.
/// `design/nucatch-component-spec.md` §2/§3 C02.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C02 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuBackButton extends StatefulWidget {
  final VoidCallback? onPressed;

  const NuBackButton({super.key, this.onPressed});

  @override
  State<NuBackButton> createState() => _NuBackButtonState();
}

class _NuBackButtonState extends State<NuBackButton> {
  bool _pressed = false;
  bool get _disabled => widget.onPressed == null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
      case NuThemeId.christmasNewYear:
      case NuThemeId.lunarNewYear:
        return _buildTealGlow(context, theme);
      case NuThemeId.cosmic:
        return _buildCosmic(context, theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(context, theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(context, theme);
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(context, theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(context, theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(context, theme);
      default:
        throw UnimplementedError(
            'NuBackButton for ${theme.id} is not implemented yet.');
    }
  }

  /// C02 — "44 square, stepped corners (4px notches), 2px black outline,
  /// lime fill, black arrow pixel icon" (`design/nucatch-component-spec.md`
  /// Theme E C02). Press = bevel invert + shadow off (O5), not a scale.
  Widget _buildRetroPixel(BuildContext context, NuTheme theme) {
    final onFill = retroPixelOnColor(theme, theme.primary);

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: 'Back',
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                setState(() => _pressed = true);
              },
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: PixelChrome(
            fill: theme.primary,
            outline: theme.outline,
            outlineWidth: theme.outlineWidth,
            shadowDepth: theme.edgeShadowDepth,
            pressed: _pressed,
            width: 44,
            height: 44,
            child: Icon(Icons.chevron_left, color: onFill, size: 26),
          ),
        ),
      ),
    );
  }

  /// C02 — "44 square, radius 12, 1.5px outline in text color, arrow icon"
  /// (component-spec §3 Theme F).
  Widget _buildBoldSwiss(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: 'Back',
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                setState(() => _pressed = true);
              },
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedContainer(
            duration: duration,
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: _pressed ? theme.onSurface : Colors.transparent,
              border:
                  Border.all(color: theme.onSurface, width: theme.outlineWidth),
            ),
            child: Icon(Icons.arrow_back,
                color: _pressed ? theme.surface : theme.onSurface, size: 22),
          ),
        ),
      ),
    );
  }

  /// C02 — "48 circle, cream clay: fill `#FFEFD6`, outer shadow (0,6) blur
  /// 12 brown 15%, inner highlight top-left (white 60% radial)"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy). Registry CSS
  /// `.back-btn` wins on the discrete shadow alpha (`rgba(59,47,42,.25)`,
  /// not the prose's 15%) and the squash-on-press look follows rules §3b
  /// Theme C O3 ("press = squash") rather than Teal Glow's uniform scale.
  Widget _buildClayToy(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;
    final scaleX = _pressed ? 1.06 : 1.0;
    final scaleY = _pressed ? 0.92 : 1.0;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: 'Back',
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                setState(() => _pressed = true);
              },
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedScale(
            scale: 1,
            duration: Duration.zero,
            child: AnimatedContainer(
              duration: duration,
              curve: motion.pressCurve,
              transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
              transformAlignment: Alignment.center,
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.container,
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, 6),
                    blurRadius: 12,
                    spreadRadius: -3,
                    color: theme.onSurface.withValues(alpha: 0.25),
                  ),
                ],
              ),
              child: ClipOval(
                child: Stack(
                  children: [
                    Positioned(
                      top: 3,
                      left: 3,
                      right: 3,
                      height: 48 * 0.42,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(-0.4, -0.8),
                            radius: 1.3,
                            colors: [
                              Colors.white.withValues(alpha: 0.6),
                              Colors.white.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Icon(Icons.chevron_left,
                          color: theme.onSurface, size: 26),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// C02 — "Hand-drawn circle (wobbly path) with a doodled <- arrow"
  /// (component-spec §3 Theme G). Registry `.back-btn`: paper-card fill,
  /// 2px ink border, slightly irregular circle (mixed per-corner radii
  /// stand in for the registry's `50% 46% 50% 48%` wobble — same
  /// "asymmetric radius, not jittered path" convention `doodle_notebook.dart`
  /// documents for `radiusButton`), hard ink offset shadow. Icon shape is a
  /// plain Material chevron, not the registry's own hand-drawn SVG stroke
  /// (same accepted simplification `NuKey`/`NuChip` icons use elsewhere).
  Widget _buildDoodleNotebook(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: 'Back',
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                setState(() => _pressed = true);
              },
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedScale(
            scale: _pressed ? 0.9 : 1,
            duration: duration,
            curve: motion.pressCurve,
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(17),
                  bottomRight: Radius.circular(20),
                  bottomLeft: Radius.circular(18),
                ),
                color: theme.surface,
                border:
                    Border.all(color: theme.outline, width: theme.outlineWidth),
                boxShadow: [
                  BoxShadow(
                    offset:
                        Offset(theme.edgeShadowDepth, theme.edgeShadowDepth),
                    color: theme.outline,
                  ),
                ],
              ),
              child: Icon(Icons.arrow_back, color: theme.onSurface, size: 20),
            ),
          ),
        ),
      ),
    );
  }

  /// C02 — "44, radius 12, transparent, 2px cyan outline + cyan bloom"
  /// (component-spec §3 Theme B C02); HTML `.back-btn`: a square rounded
  /// tile, not Teal/Cosmic's circle.
  Widget _buildNeonArcade(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: 'Back',
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                setState(() => _pressed = true);
              },
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedContainer(
            duration: duration,
            curve: motion.pressCurve,
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.surfaceDim.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(theme.radiusKey),
              border: Border.all(
                color: _pressed ? theme.energy : theme.primary,
                width: theme.outlineWidth,
              ),
              boxShadow: [
                BoxShadow(
                  color: (_pressed ? theme.energy : theme.primary)
                      .withValues(alpha: 0.6),
                  blurRadius: theme.glowBlurMin,
                ),
              ],
            ),
            child: Icon(Icons.chevron_left,
                color: _pressed ? theme.energy : theme.primary, size: 26),
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    // component-spec §3 Theme A C02 ("44 square, radius 14") — confirmed by
    // `design/refs/html/teal_registry.html` `.back-btn{border-radius:14px}`
    // and every `teal_screens_*.html` sheet's scaled-down back control
    // (`border-radius:8px` on a 24px box, the same ~1:3.1 ratio): a rounded
    // square, not a circle.
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: 'Back',
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                setState(() => _pressed = true);
              },
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedScale(
            scale: _pressed ? 0.9 : 1,
            duration: duration,
            curve: motion.pressCurve,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: Colors.white.withValues(alpha: 0.08),
                border: Border.all(
                  color: theme.primary.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Icon(Icons.chevron_left, color: theme.onSurface, size: 26),
            ),
          ),
        ),
      ),
    );
  }

  /// C02 — "44 circle, frosted glass (BackdropFilter blur 12, white 10%),
  /// 1px aurora gradient border" (`design/nucatch-component-spec.md`
  /// Theme D — Cosmic, row C02). Aurora border via the padding trick (an
  /// outer gradient-filled circle inset by 1px around an inner circle
  /// holding the blurred glass) since `Border.all` can't carry a gradient.
  Widget _buildCosmic(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: 'Back',
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                setState(() => _pressed = true);
              },
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedScale(
            scale: _pressed ? 0.9 : 1,
            duration: duration,
            curve: motion.pressCurve,
            child: Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    theme.primary,
                    theme.tertiary,
                    theme.gold,
                    theme.primary
                  ],
                ),
              ),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    alignment: Alignment.center,
                    color: Colors.white.withValues(alpha: 0.10),
                    child: Icon(Icons.chevron_left,
                        color: theme.onSurface, size: 26),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// C02 — "44 chamfered square (8px cut corners via
  /// `BeveledRectangleBorder`), 1px cyan border, bracket marks"
  /// (`design/nucatch-component-spec.md` Theme H, row C02). Registry board
  /// markup (`.back-btn.chamf-sm.chamf`, no `.brk` wrapper) overrides the
  /// prose's "bracket marks" — R1, the rendered board is the source of
  /// truth over recipe prose, and brackets only ever wrap `NuPrimaryButton`
  /// on this board.
  Widget _buildHoloHud(BuildContext context, NuTheme theme) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : motion.press;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: 'Back',
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                setState(() => _pressed = true);
              },
        onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: AnimatedScale(
            scale: _pressed ? 0.92 : 1,
            duration: duration,
            curve: motion.pressCurve,
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: theme.container, // --cyan-hair
                shape: holoChamfer(theme.radiusKey,
                    color: theme.outline, width: theme.outlineWidth),
              ),
              child: Icon(Icons.chevron_left, color: theme.primary, size: 18),
            ),
          ),
        ),
      ),
    );
  }
}
