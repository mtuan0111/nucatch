import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C03 — the H1 title shown at the top of every sub-screen, with an optional
/// trailing accent word in `theme.primary` (component-spec §2/§3 C03, e.g.
/// "Choose your **arena**").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C03 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuScreenTitle extends StatelessWidget {
  final String text;
  final String? accentText;
  final TextAlign textAlign;

  const NuScreenTitle(
    this.text, {
    super.key,
    this.accentText,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuScreenTitle for ${theme.id} is not implemented yet.');
    }
  }

  /// C03 — "H1 Audiowide italic, white core + cyan outer glow (2 text
  /// shadows)" (component-spec §3 Theme B C03); HTML `.screen-title`:
  /// `text-shadow:0 0 4px rgba(244,236,255,.9), 0 0 16px rgba(34,240,255,.6)`
  /// — `rgba(244,236,255,*)` is `theme.onSurface` exactly.
  Widget _buildNeonArcade(NuTheme theme) {
    final style = theme.h1.copyWith(shadows: [
      Shadow(color: theme.onSurface.withValues(alpha: 0.9), blurRadius: 4),
      Shadow(color: theme.primary.withValues(alpha: 0.6), blurRadius: 16),
    ]);
    if (accentText == null) {
      return Text(text, style: style, textAlign: textAlign);
    }
    return RichText(
      textAlign: textAlign,
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: '$text '),
          TextSpan(
              text: accentText, style: style.copyWith(color: theme.primary)),
        ],
      ),
    );
  }

  /// C03 — "H1 Lexend 600, white; optional faint star sparkle at the title
  /// end" (`design/nucatch-component-spec.md` Theme D — Cosmic). `theme.h1`
  /// is already Lexend 600 white — the only Cosmic-specific addition is the
  /// trailing sparkle glyph.
  Widget _buildCosmic(NuTheme theme) {
    final sparkle = WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Icon(Icons.auto_awesome,
            size: (theme.h1.fontSize ?? 28) * 0.5,
            color: theme.gold.withValues(alpha: 0.6)),
      ),
    );
    if (accentText == null) {
      return RichText(
        textAlign: textAlign,
        text: TextSpan(
          style: theme.h1,
          children: [TextSpan(text: text), sparkle],
        ),
      );
    }
    return RichText(
      textAlign: textAlign,
      text: TextSpan(
        style: theme.h1,
        children: [
          TextSpan(text: '$text '),
          TextSpan(
              text: accentText, style: theme.h1.copyWith(color: theme.primary)),
          sparkle,
        ],
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    if (accentText == null) {
      return Text(text, style: theme.h1, textAlign: textAlign);
    }
    return RichText(
      textAlign: textAlign,
      text: TextSpan(
        style: theme.h1,
        children: [
          TextSpan(text: '$text '),
          TextSpan(
              text: accentText, style: theme.h1.copyWith(color: theme.primary)),
        ],
      ),
    );
  }
}
