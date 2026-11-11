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

      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuScreenTitle for ${theme.id} is not implemented yet.');
    }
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
