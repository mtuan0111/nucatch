import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C14 — a single-line text input (component-spec §2/§3 C14: "white 8%
/// fill, radius 16, 1px mint 20% border, placeholder `#7FA79D`").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C14 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? placeholder;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  const NuTextField({
    super.key,
    this.controller,
    this.placeholder,
    this.onChanged,
    this.enabled = true,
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
            'NuTextField for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.primary.withValues(alpha: 0.2)),
        ),
        alignment: Alignment.centerLeft,
        // `TextField` requires a `Material` ancestor to find one; use
        // `transparency` so it doesn't paint an opinion of its own over the
        // fill/border already drawn above (same pattern `NuBackground` uses
        // for the same reason — a bare `Text` gets a stray underline
        // without a `Material` ancestor in this Flutter build).
        child: Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: controller,
            enabled: enabled,
            onChanged: onChanged,
            style: theme.body.copyWith(color: theme.onSurfaceVariant),
            cursorColor: theme.primary,
            decoration: InputDecoration(
              isDense: true,
              isCollapsed: true,
              border: InputBorder.none,
              hintText: placeholder,
              hintStyle: theme.body.copyWith(color: theme.muted),
            ),
          ),
        ),
      ),
    );
  }
}
