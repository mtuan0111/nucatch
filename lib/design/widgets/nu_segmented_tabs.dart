import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C11 — a 2-3 segment tab track, one segment selected (component-spec
/// §2/§3 C11: "h 44", e.g. "In a day / In a week / All time", "Host /
/// Join").
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C11 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuSegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int>? onChanged;

  const NuSegmentedTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuSegmentedTabs for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(child: _segment(theme, i)),
        ],
      ),
    );
  }

  Widget _segment(NuTheme theme, int i) {
    final selected = i == selectedIndex;
    return Semantics(
      button: true,
      selected: selected,
      label: labels[i],
      child: GestureDetector(
        onTap: onChanged == null ? null : () => onChanged!(i),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? theme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: selected
                ? const [
                    BoxShadow(offset: Offset(0, 4), color: Color(0xFF0E7A52))
                  ]
                : null,
          ),
          child: Text(
            labels[i],
            style: theme.label.copyWith(
              fontSize: 13,
              color: selected ? const Color(0xFF04201F) : theme.muted,
            ),
          ),
        ),
      ),
    );
  }
}
