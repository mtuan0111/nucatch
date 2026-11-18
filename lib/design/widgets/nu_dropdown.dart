import 'dart:ui' show ImageFilter;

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
        return _buildCosmic(theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuDropdown for ${theme.id} is not implemented yet.');
    }
  }

  /// C14/C15 — "Dark fill, cyan 1px bottom border only (arcade input), Exo 2"
  /// (component-spec §3 Theme B C14/C15); HTML `.dropdown`: no radius, no
  /// full border — just a bottom rule, unlike Teal/Cosmic's full outlined
  /// rounded field.
  Widget _buildNeonArcade(NuTheme theme) {
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: theme.surfaceDim.withValues(alpha: 0.4),
          border: Border(bottom: BorderSide(color: theme.primary, width: 1.5)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              dropdownColor: theme.surfaceDim,
              iconEnabledColor: theme.muted,
              style: theme.body.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.onSurface),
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

  /// C15 — "same chrome as C14" (glass field) + a chevron/popup — the
  /// aurora accent here is a static 1px edge via the padding trick, since a
  /// dropdown's "focus" (opening the popup) isn't a persistent state the
  /// way a text field's typing-focus is.
  Widget _buildCosmic(NuTheme theme) {
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: Container(
        height: 48,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: SweepGradient(colors: [
            theme.primary.withValues(alpha: 0.5),
            theme.tertiary.withValues(alpha: 0.5),
            theme.gold.withValues(alpha: 0.5),
            theme.primary.withValues(alpha: 0.5),
          ]),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration:
                  BoxDecoration(color: Colors.white.withValues(alpha: 0.08)),
              child: Material(
                type: MaterialType.transparency,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    isDense: true,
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
          ),
        ),
      ),
    );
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
