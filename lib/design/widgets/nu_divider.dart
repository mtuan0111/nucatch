import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/lunar_new_year.dart';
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
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.tealGlow:
      case NuThemeId.christmasNewYear:
        return _buildTealGlow();
      case NuThemeId.lunarNewYear:
        return _buildLunarNewYear(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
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

  /// C29 — HTML `.divider`: magenta, 1px, 30% opacity, 6px glow.
  Widget _buildNeonArcade(NuTheme theme) {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        color: theme.energy.withValues(alpha: 0.3),
        boxShadow: [
          BoxShadow(color: theme.energy.withValues(alpha: 0.5), blurRadius: 6),
        ],
      ),
    );
  }

  Widget _buildTealGlow() {
    return Container(height: 1, color: Colors.white.withValues(alpha: 0.08));
  }

  /// C29 — a thin gold rule with a tiny 5-petal apricot-blossom sprig
  /// centered on it (`design/refs/tet_board.png`'s small blossom accents on
  /// dividers/card corners — the "peach/apricot-blossom sprig" motif from
  /// the seasonal brief).
  Widget _buildLunarNewYear(NuTheme theme) {
    return SizedBox(
      height: 10,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(height: 1, color: theme.gold.withValues(alpha: 0.25)),
          CustomPaint(
            size: const Size(10, 10),
            painter: BlossomSprigPainter(
              petalColor: theme.primaryBright,
              centerColor: theme.gold,
            ),
          ),
        ],
      ),
    );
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
