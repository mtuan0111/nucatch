import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C29 — a thin full-width rule (component-spec §2/§3 C29: "white 8% 1px").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C29 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuDivider extends StatelessWidget {
  const NuDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow();
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      default:
        throw UnimplementedError(
            'NuDivider for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow() {
    return Container(height: 1, color: Colors.white.withValues(alpha: 0.08));
  }

  /// C29 — "White 10% with faint star dots"
  /// (`design/nucatch-component-spec.md` Theme D — Cosmic).
  Widget _buildCosmic(NuTheme theme) {
    const dotFractions = [0.15, 0.4, 0.65, 0.88];
    return SizedBox(
      height: 3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(height: 1, color: Colors.white.withValues(alpha: 0.10)),
          LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                for (final f in dotFractions)
                  Positioned(
                    left: f * constraints.maxWidth - 1,
                    top: 0,
                    child: Container(
                      width: 2,
                      height: 2,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.gold.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// C29 — "Cyan 15% line with tick marks every 24px"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.divider`:
  /// `linear-gradient(90deg, cyan-faint 60%, transparent 0)` tiled at
  /// `background-size:24px 1px` — a dashed cyan-faint line, 24px period.
  Widget _buildHoloHud(NuTheme theme) {
    return SizedBox(
      height: 1,
      child: LayoutBuilder(
        builder: (context, constraints) => CustomPaint(
          size: Size(constraints.maxWidth, 1),
          painter: _HoloDashPainter(color: theme.outlineVariant),
        ),
      ),
    );
  }
}

class _HoloDashPainter extends CustomPainter {
  final Color color;
  const _HoloDashPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const period = 24.0;
    const dash = period * 0.6;
    final paint = Paint()..color = color;
    for (double x = 0; x < size.width; x += period) {
      canvas.drawRect(Rect.fromLTWH(x, 0, dash, 1), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HoloDashPainter oldDelegate) =>
      oldDelegate.color != color;
}
