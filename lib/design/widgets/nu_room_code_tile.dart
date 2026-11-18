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
      case NuThemeId.cosmic:
        return _buildCosmic(context, theme);
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(context, theme);
      default:
        throw UnimplementedError(
            'NuRoomCodeTile for ${theme.id} is not implemented yet.');
    }
  }

  /// C23 — HTML `.room-tile`: `#140A2E` fill, 2px cyan border, 12px cyan
  /// bloom, radius 10; the digit itself is a chrome `ShaderMask` gradient
  /// (white -> #C9D6FF -> #7A86B8), same recipe as [NuNumberRing]'s digits.
  Widget _buildNeonArcade(BuildContext context, NuTheme theme) {
    final key = NuSizes.resolve(context).key;
    return Container(
      width: key * 0.82,
      height: key,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF140A2E),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.primary, width: theme.outlineWidth),
        boxShadow: [
          BoxShadow(
              color: theme.primary.withValues(alpha: 0.5), blurRadius: 12),
        ],
      ),
      child: ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFC9D6FF), Color(0xFF7A86B8)],
          stops: [0, 0.5, 1],
        ).createShader(bounds),
        child: Text(
          digit ?? '',
          style: TextStyle(
            fontFamily: theme.h1.fontFamily,
            fontWeight: FontWeight.w400,
            fontSize: key * 0.55,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  /// Rules §3b object O11 ("code digits fade in as stars") — a frosted
  /// glass tile (same family as [NuKey]'s cosmic tile) with the digit
  /// fading+scaling in like a star catching light, instead of Teal Glow's
  /// dark-teal gradient tile with a plain static digit.
  Widget _buildCosmic(BuildContext context, NuTheme theme) {
    final key = NuSizes.resolve(context).key;
    return Container(
      width: key * 0.82,
      height: key,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.surfaceBright.withValues(alpha: 0.55),
            theme.surfaceDim.withValues(alpha: 0.65),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: theme.primary.withValues(alpha: 0.55),
            width: theme.outlineWidth),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
                scale: Tween(begin: 0.4, end: 1.0).animate(animation),
                child: child),
          ),
          child: Text(
            digit ?? '',
            key: ValueKey(digit),
            style: TextStyle(
              fontFamily: theme.h1.fontFamily,
              fontWeight: FontWeight.w900,
              fontSize: key * 0.55,
              color: Colors.white,
              shadows: [
                Shadow(
                    color: theme.primaryBright.withValues(alpha: 0.8),
                    blurRadius: 10),
              ],
            ),
          ),
        ),
      ),
    );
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
        border: Border.all(color: theme.outline),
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
