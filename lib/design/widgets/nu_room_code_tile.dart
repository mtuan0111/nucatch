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
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme);
      default:
        throw UnimplementedError(
            'NuRoomCodeTile for ${theme.id} is not implemented yet.');
    }
  }

  /// C23 — "Butter clay tile with brown digit"
  /// (`design/nucatch-component-spec.md` Theme C — Clay Toy); registry CSS
  /// `.room-tile` — flat butter fill, radius 18, soft blurred drop shadow,
  /// no border, plus the generic radial corner highlight every raised Clay
  /// surface gets.
  Widget _buildClayToy(BuildContext context, NuTheme theme) {
    final key = NuSizes.resolve(context).key;
    final radius = key * 0.3;
    return Container(
      width: key * 0.82,
      height: key,
      decoration: BoxDecoration(
        color: theme.energy,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 6),
            blurRadius: 10,
            spreadRadius: -3,
            color: theme.onSurface.withValues(alpha: 0.3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 3,
              left: 3,
              right: 3,
              height: key * 0.36,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.4, -0.8),
                    radius: 1.3,
                    colors: [
                      Colors.white.withValues(alpha: 0.45),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Text(
              digit ?? '',
              style: TextStyle(
                fontFamily: theme.h1.fontFamily,
                fontWeight: FontWeight.bold,
                fontSize: key * 0.55,
                color: theme.onSurface,
              ),
            ),
          ],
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
