import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C20 — the rank badge: a winged circular badge for ranks 1-3 (crown on
/// #1), a plain glossy square badge for 4+ (component-spec §2/§3 C20).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C20 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuRankBadge extends StatelessWidget {
  final int rank;

  const NuRankBadge({super.key, required this.rank});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuRankBadge for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    if (rank > 3) {
      return Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text('$rank', style: theme.label.copyWith(fontSize: 14)),
      );
    }
    final color = switch (rank) {
      1 => theme.gold,
      2 => const Color(0xFF6FA8FF),
      _ => theme.primary,
    };
    // Deviation from the original circle + Icons.star-as-crown placeholder:
    // the design artifact's own live-rendered Component Board shows ranks
    // 1-3 as genuine winged shield/ribbon badges, not plain circles — built
    // to match the board (more authoritative, a real rendered stylesheet
    // rather than AI-image interpretation) via a CustomPainter shield+wing
    // silhouette; the crown on #1 is implied by a drawn crown shape, not a
    // separate icon glyph.
    return RepaintBoundary(
      child: SizedBox(
        width: 56,
        height: 54,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            CustomPaint(
              size: const Size(56, 54),
              painter: _ShieldBadgePainter(color: color, crown: rank == 1),
            ),
            Padding(
              padding: EdgeInsets.only(top: rank == 1 ? 8 : 2),
              child: Text(
                '$rank',
                style: const TextStyle(
                  fontFamily: 'Baloo 2',
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: Color(0xFF04201F),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A shield silhouette with swept-back wing shapes on either side (rules §3
/// Theme A signature: "winged gold/blue/mint badges"), optionally topped
/// with a small crown for rank #1.
class _ShieldBadgePainter extends CustomPainter {
  final Color color;
  final bool crown;

  _ShieldBadgePainter({required this.color, required this.crown});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 2);
    const shieldWidth = 34.0;
    const shieldHeight = 40.0;
    final shieldRect = Rect.fromCenter(
        center: center, width: shieldWidth, height: shieldHeight);

    final wingPaint = Paint()..color = color.withValues(alpha: 0.55);
    final leftWing = Path()
      ..moveTo(shieldRect.left + 2, shieldRect.top + shieldRect.height * 0.22)
      ..quadraticBezierTo(
        shieldRect.left - 16,
        shieldRect.top + shieldRect.height * 0.05,
        shieldRect.left - 20,
        shieldRect.top + shieldRect.height * 0.4,
      )
      ..quadraticBezierTo(
        shieldRect.left - 9,
        shieldRect.top + shieldRect.height * 0.38,
        shieldRect.left + 2,
        shieldRect.top + shieldRect.height * 0.5,
      )
      ..close();
    final rightWing = Path()
      ..moveTo(shieldRect.right - 2, shieldRect.top + shieldRect.height * 0.22)
      ..quadraticBezierTo(
        shieldRect.right + 16,
        shieldRect.top + shieldRect.height * 0.05,
        shieldRect.right + 20,
        shieldRect.top + shieldRect.height * 0.4,
      )
      ..quadraticBezierTo(
        shieldRect.right + 9,
        shieldRect.top + shieldRect.height * 0.38,
        shieldRect.right - 2,
        shieldRect.top + shieldRect.height * 0.5,
      )
      ..close();
    canvas.drawPath(leftWing, wingPaint);
    canvas.drawPath(rightWing, wingPaint);

    final shieldPath = Path()
      ..moveTo(shieldRect.left, shieldRect.top + shieldRect.height * 0.16)
      ..lineTo(shieldRect.left, shieldRect.top)
      ..quadraticBezierTo(
          center.dx, shieldRect.top - 4, shieldRect.right, shieldRect.top)
      ..lineTo(shieldRect.right, shieldRect.top + shieldRect.height * 0.16)
      ..quadraticBezierTo(
          shieldRect.right,
          shieldRect.top + shieldRect.height * 0.62,
          center.dx,
          shieldRect.bottom)
      ..quadraticBezierTo(
          shieldRect.left,
          shieldRect.top + shieldRect.height * 0.62,
          shieldRect.left,
          shieldRect.top + shieldRect.height * 0.16)
      ..close();

    final shieldPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color, Color.lerp(color, Colors.black, 0.35)!],
      ).createShader(shieldRect);
    canvas.drawShadow(shieldPath, Colors.black, 3, false);
    canvas.drawPath(shieldPath, shieldPaint);

    if (crown) {
      final crownPaint = Paint()..color = const Color(0xFFFFD447);
      const crownW = 22.0;
      const crownH = 10.0;
      final crownTop = shieldRect.top - crownH - 1;
      final crownLeft = center.dx - crownW / 2;
      final crownPath = Path()
        ..moveTo(crownLeft, crownTop + crownH)
        ..lineTo(crownLeft, crownTop + crownH * 0.4)
        ..lineTo(crownLeft + crownW * 0.2, crownTop + crownH * 0.75)
        ..lineTo(crownLeft + crownW * 0.5, crownTop)
        ..lineTo(crownLeft + crownW * 0.8, crownTop + crownH * 0.75)
        ..lineTo(crownLeft + crownW, crownTop + crownH * 0.4)
        ..lineTo(crownLeft + crownW, crownTop + crownH)
        ..close();
      canvas.drawPath(crownPath, crownPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ShieldBadgePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.crown != crown;
}

/// C20 — one leaderboard row: rank badge, avatar initial, name, mode/date
/// subtext, score (component-spec §2 C20: "row: rank, name, mode chip,
/// date, score", "row h 58").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C20 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuRankRow extends StatelessWidget {
  final int rank;
  final String name;
  final String mode;
  final String score;
  final bool isYou;

  const NuRankRow({
    super.key,
    required this.rank,
    required this.name,
    required this.mode,
    required this.score,
    this.isYou = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuRankRow for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isYou
            ? theme.primary.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.05),
        border: isYou
            ? Border.all(
                color: theme.primary.withValues(alpha: 0.5), width: 1.5)
            : null,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          NuRankBadge(rank: rank),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.primary.withValues(alpha: 0.25),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: theme.label.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: theme.body.copyWith(fontWeight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(mode,
                    style: theme.caption, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score,
            style: theme.h2.copyWith(
              color: theme.energy,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
