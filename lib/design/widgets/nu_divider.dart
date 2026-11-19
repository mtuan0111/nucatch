import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';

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
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      default:
        throw UnimplementedError(
            'NuDivider for ${theme.id} is not implemented yet.');
    }
  }

  /// C29 — "Dashed pixel line 2px" (`design/nucatch-component-spec.md`
  /// Theme E C29).
  Widget _buildRetroPixel(NuTheme theme) {
    return SizedBox(
      height: 2,
      width: double.infinity,
      child: CustomPaint(
        painter: PixelDashPainter(color: theme.muted.withValues(alpha: 0.5)),
      ),
    );
  }

  /// C29 — "1px rule in text color 15%" (component-spec §3 Theme F).
  Widget _buildBoldSwiss(NuTheme theme) {
    return Container(height: 1, color: theme.onSurface.withValues(alpha: 0.15));
  }

  /// C29 — "Dotted brown 15%" (`design/nucatch-component-spec.md` Theme C
  /// — Clay Toy); registry CSS `.divider{border-top:2px dotted
  /// rgba(59,47,42,.15)}` — a 2px dotted rule, not Teal Glow's solid 1px.
  Widget _buildClayToy(NuTheme theme) {
    return SizedBox(
      height: 2,
      child: LayoutBuilder(
        builder: (context, constraints) => CustomPaint(
          size: Size(constraints.maxWidth, 2),
          painter: _DottedLinePainter(
              color: theme.onSurface.withValues(alpha: 0.15)),
        ),
      ),
    );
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
}

class _DottedLinePainter extends CustomPainter {
  final Color color;

  _DottedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const dash = 4.0;
    const gap = 5.0;
    var x = 0.0;
    final y = size.height / 2;
    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset(x + dash, y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DottedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
