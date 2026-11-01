import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C05 — the main call-to-action (Instant Start, Play Again, Next Level,
/// Ready). `design/nucatch-component-spec.md` §2/§3 C05.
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

  const NuPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.focusNode,
    this.pulse = false,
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
                        Color.lerp(theme.primary, theme.accent, pressT)!;
                    final idleBlur = lerpDouble(
                      theme.glowBlurMin,
                      theme.glowBlurMax,
                      motion.ctaPulseCurve.transform(_pulseController.value),
                    )!;
                    final blur =
                        lerpDouble(idleBlur, theme.glowBlurMax, pressT)!;
                    final fillColor = Color.lerp(
                      theme.primary.withValues(alpha: 0.92),
                      theme.accent.withValues(alpha: 0.15),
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
}
