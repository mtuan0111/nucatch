import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C22 — the "VS" mark between the two Duel player panels
/// (component-spec §2/§3 C22: "56").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C22 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuVsMark extends StatelessWidget {
  const NuVsMark({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuVsMark for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    return RepaintBoundary(
      child: SizedBox(
        width: 56,
        height: 56,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(56, 56),
              painter: _BoltPainter(color: theme.gold),
            ),
            Text('VS',
                style: theme.h1.copyWith(fontSize: 22, color: theme.tertiary)),
          ],
        ),
      ),
    );
  }
}

/// A jagged lightning bolt behind "VS" (rules §3 Theme A signature: "gold
/// rays" family motif, component-spec §3 C22 "jagged lightning bolt in
/// gold/pink").
class _BoltPainter extends CustomPainter {
  final Color color;

  _BoltPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.55, 0)
      ..lineTo(size.width * 0.2, size.height * 0.55)
      ..lineTo(size.width * 0.45, size.height * 0.55)
      ..lineTo(size.width * 0.35, size.height)
      ..lineTo(size.width * 0.85, size.height * 0.4)
      ..lineTo(size.width * 0.55, size.height * 0.4)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.5));
  }

  @override
  bool shouldRepaint(covariant _BoltPainter oldDelegate) =>
      oldDelegate.color != color;
}
