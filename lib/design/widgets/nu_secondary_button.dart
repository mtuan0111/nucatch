import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C06 — a secondary action (Start, Top Score, Settings, About, Exit).
/// `design/nucatch-component-spec.md` §2/§3 C06.
///
/// Same construction as [NuPrimaryButton] (per the spec: "Same as C05 but..."),
/// just smaller and without the idle pulse loop. Only Neon Arcade is built.
class NuSecondaryButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  const NuSecondaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
  });

  @override
  State<NuSecondaryButton> createState() => _NuSecondaryButtonState();
}

class _NuSecondaryButtonState extends State<NuSecondaryButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  bool get _disabled => widget.onPressed == null;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = Theme.of(context).extension<NuMotion>()!;
    _pressController
      ..duration = motion.press
      ..reverseDuration = motion.release;
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _handleTapEnd() => _pressController.reverse();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    switch (theme.id) {
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme, motion);
      default:
        throw UnimplementedError(
            'NuSecondaryButton for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildNeonArcade(NuTheme theme, NuMotion motion) {
    const bgDark = Color(0xFF0B0420); // C06: dark transparent fill, as C05
    const outlineWidth = 1.5; // C06: "outline 1.5px" (C05 uses 2px)
    const glowBlur = 10.0; // C06: "bloom 10" (static, no idle breathe)
    final label =
        theme.labelUppercase ? widget.label.toUpperCase() : widget.label;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: label,
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                _pressController.forward();
              },
        onTapUp: _disabled ? null : (_) => _handleTapEnd(),
        onTapCancel: _disabled ? null : _handleTapEnd,
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pressController,
              builder: (context, child) {
                final pressT =
                    motion.pressCurve.transform(_pressController.value);
                final glowColor =
                    Color.lerp(theme.primary, theme.accent, pressT)!;
                final fillColor = Color.lerp(
                  bgDark.withValues(alpha: 0.6),
                  theme.accent.withValues(alpha: 0.15),
                  pressT,
                )!;
                return Container(
                  height: 52,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: BorderRadius.circular(theme.radiusButton),
                    border: Border.all(color: glowColor, width: outlineWidth),
                    boxShadow: _disabled
                        ? const []
                        : [
                            BoxShadow(
                              color: glowColor.withValues(alpha: 0.5),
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
                            Icon(widget.icon, size: 20, color: theme.primary),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            label,
                            style: theme.label.copyWith(
                              fontSize: 15,
                              color: theme.primary,
                              shadows: _disabled
                                  ? null
                                  : [
                                      Shadow(
                                        color: theme.primary
                                            .withValues(alpha: 0.7),
                                        blurRadius: 6,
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
    );
  }
}
