import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// nu.css `--md-sys-color-outline` (`rgba(255,255,255,.28)`) — a generic
/// white-wash outline with no dedicated [NuTheme] slot, same convention as
/// [NuChip]'s own `outlineVariant` literal.
const _outline = Color(0x47FFFFFF);

/// nu.css `--nu-elev-glass: 0 10px 24px rgba(0,0,0,.35)` — a one-off shadow
/// recipe with a single consumer class (`.nu-glass`), not worth a [NuTheme]
/// field of its own.
const _glassShadowColor = Color(0x59000000);

/// `.nu-glass` — the translucent surface every glass card sits on (Game
/// Over's score/player panels, toasts, rank rows): [NuTheme.gradGlass] fill,
/// a soft white outline, the theme's large corner radius, and a simple drop
/// shadow (`design/canvas/nu.css` `.nu-glass`).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their own row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuGlassPanel extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final Widget child;

  const NuGlassPanel({
    super.key,
    this.padding = const EdgeInsets.all(16),
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuGlassPanel for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: theme.gradGlass,
        border: Border.all(color: _outline),
        borderRadius: BorderRadius.circular(theme.radiusCard),
        boxShadow: const [
          BoxShadow(
            color: _glassShadowColor,
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}
