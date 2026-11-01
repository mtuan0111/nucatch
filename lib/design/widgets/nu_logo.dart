import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// The nuCatch wordmark + mark — signature motif 1 in rules §3 (e.g. Neon
/// Arcade: "chrome nuCatch wordmark with neon edge"). Appears once per theme
/// on Home, so it isn't numbered C01-C29 in the catalog, but is still a
/// themed `Nu*` widget per the architecture rules, not inline screen code.
class NuLogo extends StatelessWidget {
  const NuLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuLogo for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildNeonArcade(NuTheme theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF0B0420).withValues(alpha: 0.6),
            border: Border.all(color: theme.primary, width: 2.5),
            boxShadow: [
              BoxShadow(
                  color: theme.primary.withValues(alpha: 0.6), blurRadius: 20),
            ],
          ),
          child: Icon(Icons.bolt, color: theme.primary, size: 48),
        ),
        const SizedBox(height: 4),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFC9D6FF), Colors.white],
          ).createShader(bounds),
          child: Text(
            'nuCatch',
            style: theme.h1.copyWith(
              fontSize: 44,
              color: Colors.white,
              shadows: [
                Shadow(
                    color: theme.primary.withValues(alpha: 0.9),
                    blurRadius: 18),
              ],
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'CATCH THE NUMBERS',
          style: theme.caption.copyWith(fontSize: 13, letterSpacing: 3),
        ),
      ],
    );
  }
}
