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
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuScreenTitle for ${theme.id} is not implemented yet.');
    }
  }

  /// C03 — "H1 Gochi Hand 30 ink blue #2F6BFF + scribbled underline"
  /// (component-spec §3 Theme G). The registry's whole title runs in
  /// `theme.primary` (not the generic ink `theme.h1` color every other
  /// screen heading uses) with a short rotated highlighter-yellow bar
  /// underneath (`.screen-title::after`) — both overrides are local to this
  /// one widget, same scoping as Cosmic's sparkle glyph below.
  Widget _buildDoodleNotebook(NuTheme theme) {
    final style = theme.h1.copyWith(color: theme.primary);
    final textSpan = accentText == null
        ? TextSpan(text: text, style: style)
        : TextSpan(style: style, children: [
            TextSpan(text: '$text '),
            TextSpan(text: accentText),
          ]);
    return IntrinsicWidth(
      child: Stack(
        children: [
          RichText(textAlign: textAlign, text: textSpan),
          Positioned(
            left: 0,
            right: 0,
            bottom: -5,
            child: Transform.rotate(
              angle: -1 * 3.14159265 / 180,
              child: Container(height: 4, color: theme.gold),
            ),
          ),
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
