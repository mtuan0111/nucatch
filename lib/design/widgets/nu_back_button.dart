import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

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
      case NuThemeId.neonArcade:
        return _buildNeonArcade(context, theme);
      default:
        throw UnimplementedError(
            'NuBackButton for ${theme.id} is not implemented yet.');
    }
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
    // Deviation from component-spec §3 Theme A text ("44 square, radius
    // 14"): every Teal Glow reference (component board R1C2, every
    // sub-screen panel) draws this control as a circle, not a square — built
    // circular per rule R1 (the reference screens are the style source of
    // truth over the recipe prose).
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
                shape: BoxShape.circle,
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
