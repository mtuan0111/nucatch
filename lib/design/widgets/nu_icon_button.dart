import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// A round "glass" icon button (`design/canvas/nu.css` `.nu-icon-button`,
/// e.g. Home's footer "Restart tour" / landscape-wide "Language" buttons).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  /// Required: this is an icon-only control, so its accessible name can't
  /// come from visible text.
  final String semanticLabel;

  /// `.nu-icon-button--small` (`NuSizes.iconButton`) vs the base class
  /// (`NuSizes.touch`, the default — matches every current `nu.css` usage).
  final bool small;

  /// Defaults to `theme.primary` — every `nu.css` usage (`compass`, `globe`)
  /// overrides the button's own base `inverse-surface` color to this.
  final Color? iconColor;

  const NuIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.small = false,
    this.iconColor,
  });

  @override
  State<NuIconButton> createState() => _NuIconButtonState();
}

class _NuIconButtonState extends State<NuIconButton>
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme);
      default:
        throw UnimplementedError(
            'NuIconButton for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final size = widget.small ? sizes.iconButton : sizes.touch;
    final iconSize = size * 0.5;
    final color = widget.iconColor ?? theme.primary;

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: _disabled
            ? null
            : (_) {
                HapticFeedback.lightImpact();
                _pressController.forward();
              },
        onTapUp: _disabled ? null : (_) => _pressController.reverse(),
        onTapCancel: _disabled ? null : () => _pressController.reverse(),
        onTap: _disabled ? null : widget.onPressed,
        child: Opacity(
          opacity: _disabled ? 0.4 : 1,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pressController,
              builder: (context, child) {
                final pressT = _pressController.value;
                final scale = 1 - pressT * 0.08;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      // nu.css literals — a one-off dark glass fill + border
                      // wash with no other consumer yet.
                      gradient: const RadialGradient(
                        center: Alignment(-0.2, -0.4),
                        colors: [Color(0xFF2A4A4B), Color(0xFF14302F)],
                      ),
                      border: Border.all(color: const Color(0x24FFFFFF)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x66000000),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(widget.icon, size: iconSize, color: color),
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
