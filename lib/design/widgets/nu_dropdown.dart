import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C15 — a single-select dropdown (component-spec §2/§3 C15: same chrome
/// as C14 "white 8% fill, radius 16, 1px mint 20% border" plus a chevron +
/// popup list).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C15 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuDropdown extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String>? onChanged;

  const NuDropdown({
    super.key,
    required this.value,
    required this.options,
    this.onChanged,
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
            'NuDropdown for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.primary.withValues(alpha: 0.2)),
        ),
        // `DropdownButton` requires a `Material` ancestor to find one; use
        // `transparency` so it doesn't paint an opinion of its own over the
        // fill/border already drawn above (same pattern `NuBackground` uses
        // for the same reason — a bare `Text` gets a stray underline
        // without a `Material` ancestor in this Flutter build).
        child: Material(
          type: MaterialType.transparency,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              // first consumer of the new `container` MD3-role token.
              dropdownColor: theme.container,
              iconEnabledColor: theme.onSurfaceVariant,
              style: theme.body.copyWith(color: theme.onSurfaceVariant),
              onChanged: onChanged == null
                  ? null
                  : (v) {
                      if (v != null) onChanged!(v);
                    },
              items: [
                for (final o in options)
                  DropdownMenuItem(value: o, child: Text(o)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
