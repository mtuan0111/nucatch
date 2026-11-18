import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';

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
        return _buildTealGlow(context, theme);
      case NuThemeId.cosmic:
        return _buildCosmic(context, theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(context, theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(context, theme);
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
}
