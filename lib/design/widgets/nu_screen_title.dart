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
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.tealGlow:
      case NuThemeId.christmasNewYear:
        return _buildTealGlow(theme);
      case NuThemeId.retroPixel:
        // C03 — "H1 Press Start 2P 18-20, lime, 2px black drop shadow
        // (offset 2,2, no blur)" (`design/nucatch-component-spec.md` Theme E
        // C03). `theme.h1` already carries that hard shadow + color, so
        // this is the same plain-text build as Teal Glow.
        return _buildTealGlow(theme);
      case NuThemeId.boldSwiss:
        return _buildTealGlow(theme); // tokens suffice: plain theme.h1 text.
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuScreenTitle for ${theme.id} is not implemented yet.');
    }
  }

  /// C03 — "H1 Fredoka 700 `#3B2F2A`" (`design/nucatch-component-spec.md`
  /// Theme C — Clay Toy). `theme.h1` already carries Fredoka 700 in the
  /// text color; registry CSS `.screen-title .accent{color:var(--coral-
  /// rim)}` is the one addition — the accent word uses [NuTheme.error]
  /// (Clay Toy's `error` token is bound to `--coral-rim`, see
  /// `clay_toy.dart`), not [NuTheme.primary] like Teal Glow's mint accent.
  Widget _buildClayToy(NuTheme theme) {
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
              text: accentText, style: theme.h1.copyWith(color: theme.error)),
        ],
      ),
    );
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

  /// C03 — "H1 Orbitron 22 UPPER, white with cyan glow; small '//' prefix
  /// tick allowed" (`design/nucatch-component-spec.md` Theme H). Registry
  /// board (`.screen-title .tick{color:cyan}` + text-shadow glow) literally
  /// shows the "//" tick on every sub-screen title, so it's rendered
  /// unconditionally here, not an optional prop.
  Widget _buildHoloHud(NuTheme theme) {
    final glow = theme.h1.copyWith(
      color: theme.onSurface,
      shadows: [Shadow(color: theme.outline, blurRadius: 10)],
    );
    final tick = TextSpan(
      text: '// ',
      style: glow.copyWith(color: theme.primary, shadows: const []),
    );
    if (accentText == null) {
      return RichText(
        textAlign: textAlign,
        text: TextSpan(
          style: glow,
          children: [tick, TextSpan(text: text.toUpperCase())],
        ),
      );
    }
    return RichText(
      textAlign: textAlign,
      text: TextSpan(
        style: glow,
        children: [
          tick,
          TextSpan(text: '${text.toUpperCase()} '),
          TextSpan(
              text: accentText!.toUpperCase(),
              style: glow.copyWith(color: theme.primary)),
        ],
      ),
    );
  }
}
