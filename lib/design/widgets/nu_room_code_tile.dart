import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';

/// `.nu-room-tile`'s own dark-teal gradient and bottom-edge shade — not
/// `theme.tertiary`/pink (the old, pre-`nu.css` implementation's guess);
/// `.nu-room-tile` is a neutral gradient with no tertiary role at all. No
/// reusable `NuTheme` slot — scoped to this one component, same "one-off
/// literal" convention as `NuGlassPanel`/`NuChip`.
const _tileGrad = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF2C4644), Color(0xFF18302E)],
);
const _tileEdge = Color(0xFF0A1C1D);
const _tileOutline = Color(0x47FFFFFF); // --md-sys-color-outline

/// C23 — a single room-code digit tile (`design/canvas/NuRoomCode.dc.html`
/// / `.nu-room-tile`): size scales with the device's key size (width =
/// `key * 0.82`, height = `key`, font = `key * 0.55`), solid bottom edge +
/// inner top highlight, no separate empty/filled state in the exact spec
/// (every tile always shows a digit — caller composes the row).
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
        return _buildTealGlow(context, theme);
      default:
        throw UnimplementedError(
            'NuRoomCodeTile for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    final key = NuSizes.resolve(context).key;
    return Container(
      width: key * 0.82,
      height: key,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: _tileGrad,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _tileOutline),
        boxShadow: const [BoxShadow(offset: Offset(0, 4), color: _tileEdge)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 1,
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            Text(
              digit ?? '',
              style: TextStyle(
                fontFamily: theme.h1.fontFamily,
                fontWeight: FontWeight.w900,
                fontSize: key * 0.55,
                color: theme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
