import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// C23 — a single room-code digit tile (component-spec §2/§3 C23: "58x72,
/// radius 18, dark plum fill, pink 50% border, bottom edge `#4A0D22`,
/// white Baloo 40"). A 4-tile row is the caller's composition, not this
/// widget's job.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C23 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuRoomCodeTile extends StatelessWidget {
  /// The digit to show, or null for the empty/not-yet-entered state.
  final String? digit;

  const NuRoomCodeTile({super.key, this.digit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      default:
        throw UnimplementedError(
            'NuRoomCodeTile for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(NuTheme theme) {
    final filled = digit != null;
    // Bottom-edge shade derived from tertiaryContainer (not a second
    // literal) — close to the spec's own #4A0D22, same "derive, don't
    // duplicate" pattern already used by NuChoiceCard's joinRoom variant.
    final edgeColor = Color.lerp(theme.tertiaryContainer, Colors.black, 0.35)!;
    return Container(
      width: 58,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? theme.tertiaryContainer : theme.empty,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.tertiary.withValues(alpha: filled ? 0.5 : 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(offset: const Offset(0, 4), color: edgeColor),
        ],
      ),
      child: Text(
        digit ?? '',
        style: const TextStyle(
          fontFamily: 'Baloo 2',
          fontWeight: FontWeight.w800,
          fontSize: 32,
          color: Colors.white,
        ),
      ),
    );
  }
}
