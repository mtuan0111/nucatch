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
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow();
      default:
        throw UnimplementedError(
            'NuDivider for ${theme.id} is not implemented yet.');
    }
  }

  /// C29 — "Wobbly pencil line" (component-spec §3 Theme G). The registry's
  /// own `<svg>` divider is a single `Q`-curve wave repeated via `T`
  /// (period 40, amplitude 4) stroked in pencil grey — ported directly as a
  /// `Path` instead of the straight 1px rule every other theme uses here.
  Widget _buildDoodleNotebook(NuTheme theme) {
    return SizedBox(
      height: 10,
      child: CustomPaint(
        size: const Size(double.infinity, 10),
        painter: _DoodleWavyLinePainter(color: theme.muted),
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

/// `M0 5 Q20 1 40 5 T80 5 T120 5…` — a repeating quadratic-bezier wave,
/// period 40 logical px, amplitude 4, scaled horizontally to fill [size].
class _DoodleWavyLinePainter extends CustomPainter {
  final Color color;
  const _DoodleWavyLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const period = 40.0;
    const amplitude = 4.0;
    final midY = size.height / 2;
    final path = Path()..moveTo(0, midY);
    var x = 0.0;
    var up = true;
    while (x < size.width) {
      final controlX = x + period / 2;
      final controlY = up ? midY - amplitude : midY + amplitude;
      final endX = x + period;
      path.quadraticBezierTo(controlX, controlY, endX, midY);
      x = endX;
      up = !up;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _DoodleWavyLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
