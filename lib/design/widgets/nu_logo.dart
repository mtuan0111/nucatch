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
    // The Home screen sheet shows a big soft magenta glow behind the whole
    // logo+wordmark+tagline lockup — a distinct backdrop from the lower
    // "retro sunset" background motif (NuBackground), found on the same
    // visual-match pass that corrected the secondary button colors.
    return Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -40,
          child: Container(
            width: 340,
            height: 340,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                theme.accent.withValues(alpha: 0.4),
                theme.accent.withValues(alpha: 0),
              ]),
            ),
          ),
        ),
        _NeonArcadeLogoContent(theme: theme),
      ],
    );
  }
}

class _NeonArcadeLogoContent extends StatelessWidget {
  final NuTheme theme;
  const _NeonArcadeLogoContent({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // No circular frame — the reference's mark is a standalone chrome
        // glyph sitting directly on the background, not badged in a circle.
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFC9D6FF), Colors.white],
          ).createShader(bounds),
          child: Icon(
            Icons.bolt,
            color: Colors.white,
            size: 72,
            shadows: [
              Shadow(
                  color: theme.primary.withValues(alpha: 0.85), blurRadius: 22),
            ],
          ),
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
                    color: theme.primary.withValues(alpha: 0.45),
                    blurRadius: 14),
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
