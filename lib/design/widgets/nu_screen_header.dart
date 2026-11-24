import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import 'nu_back_button.dart';
import 'nu_screen_title.dart';

/// C02/C03 — the shared sub-screen header: a back button on the left, a
/// centered title, and an optional trailing slot
/// (`design/canvas/NuScreenHeader.dc.html`). Height = `touch + 4`.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuScreenHeader extends StatelessWidget {
  final String title;

  /// Defaults to `Navigator.of(context).maybePop()` when null — every
  /// caller wants back-navigation, so this is the common case rather than
  /// boilerplate every screen has to repeat.
  final VoidCallback? onBack;
  final Widget? trailing;

  const NuScreenHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      // Composed entirely from NuBackButton (has its own per-theme C02
      // build) + a plain theme.h1 Text — nothing theme-specific in this
      // method body, so every theme with a NuBackButton branch shares it
      // (Clay Toy's C03 is also just plain `theme.h1` text, per
      // `nu_screen_title.dart`'s clay branch).
      case NuThemeId.cosmic:
      case NuThemeId.lunarNewYear: // composed from NuBackButton + plain Text
      case NuThemeId.christmasNewYear:
      case NuThemeId.tealGlow:
      case NuThemeId.retroPixel:
      case NuThemeId.boldSwiss:
      case NuThemeId.clayToy:
      case NuThemeId.holoHud:
      case NuThemeId.neonArcade:
        return _buildShared(context, theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(context, theme);
      default:
        throw UnimplementedError(
            'NuScreenHeader for ${theme.id} is not implemented yet.');
    }
  }

  /// Unlike [_buildShared] (a plain `theme.h1` [Text]), Doodle's title needs
  /// [NuScreenTitle]'s own blue + scribbled-underline treatment (C03) to
  /// match the registry's "Back & Title" cell — so this builds its own
  /// layout instead of falling into the generic shared path.
  Widget _buildDoodleNotebook(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return SizedBox(
      height: sizes.touch + 4,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: NuBackButton(
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sizes.touch + 12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: NuScreenTitle(title, textAlign: TextAlign.center),
            ),
          ),
          if (trailing != null)
            Align(alignment: Alignment.centerRight, child: trailing!),
        ],
      ),
    );
  }

  Widget _buildShared(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    return SizedBox(
      height: sizes.touch + 4,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: NuBackButton(
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sizes.touch + 12),
            child: Text(
              title,
              style: theme.h1
                  .copyWith(fontSize: sizes.headlineSmall, height: 1.25),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null)
            Align(alignment: Alignment.centerRight, child: trailing!),
        ],
      ),
    );
  }
}
