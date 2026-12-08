import 'package:flutter/material.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

/// `design/refs/html/teal_registry.html` `.room-tile{background:#2A0E1C;
/// border:1.5px solid rgba(250,91,147,.5); box-shadow:0 5px 0 0 #4A0D22}`
/// — a dark plum fill with a pink (`theme.tertiary`) border, confirming
/// the pre-`nu.css` pink guess this comment used to override; `nu.css`'s
/// own `.nu-room-tile` is a neutral dark-teal gradient instead, but the
/// registry (this pass's authoritative reference) wins.
const _tileFill = Color(0xFF2A0E1C);
const _tileEdge = Color(0xFF4A0D22);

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
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(context, theme);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.tealGlow:
      case NuThemeId.christmasNewYear:
        return _buildTealGlow(context, theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(context, theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(context, theme);
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(context, theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(context, theme);
      default:
        throw UnimplementedError(
            'NuRoomCodeTile for ${theme.id} is not implemented yet.');
    }
  }

  /// C23 — "Pixel tile with blocky digit"
  /// (`design/nucatch-component-spec.md` Theme E C23).
  Widget _buildRetroPixel(BuildContext context, NuTheme theme) {
    final key = NuSizes.resolve(context).key;
    return PixelChrome(
      fill: Colors.black,
      outline: theme.primary,
      outlineWidth: theme.outlineWidth,
      notch: 0,
      shadowDepth: 0,
      bevel: false,
      width: key * 0.82,
      height: key,
      child: Text(
        digit ?? '',
        style: TextStyle(
          fontFamily: theme.h1.fontFamily,
          fontWeight: FontWeight.w900,
          fontSize: key * 0.55,
          color: theme.primary,
        ),
      ),
    );
  }

  /// C23 — "Black tile, white giant digit" (component-spec §3 Theme F) —
  /// a flat solid-black square, no gradient/border/shadow.
  Widget _buildBoldSwiss(BuildContext context, NuTheme theme) {
    final key = NuSizes.resolve(context).key;
    return Container(
      width: key * 0.82,
      height: key,
      alignment: Alignment.center,
      color: Colors.black,
      child: Text(
        digit ?? '',
        style: TextStyle(
          fontFamily: theme.h1.fontFamily,
          fontWeight: FontWeight.w800,
          fontSize: key * 0.55,
          color: theme.onSurface,
        ),
      ),
    );
  }

  /// C23 — "Hand-drawn square with a handwritten digit" (component-spec §3
  /// Theme G). Registry `.room-tile`: paper-card fill, 2px ink border,
  /// asymmetric per-corner radius, hard ink offset shadow, digit in the
  /// display (Gochi Hand stand-in) font.
  Widget _buildDoodleNotebook(BuildContext context, NuTheme theme) {
    final key = NuSizes.resolve(context).key;
    return Container(
      width: key * 0.82,
      height: key,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(12),
          bottomRight: Radius.circular(9),
          bottomLeft: Radius.circular(11),
        ),
        border: Border.all(color: theme.outline, width: theme.outlineWidth),
        boxShadow: [
          BoxShadow(
            offset: Offset(theme.edgeShadowDepth, theme.edgeShadowDepth),
            color: theme.outline,
          ),
        ],
      ),
      child: Text(
        digit ?? '',
        style: theme.display.copyWith(
          fontSize: key * 0.55,
          color: theme.onSurface,
        ),
      ),
    );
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
        color: _tileFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.tertiary.withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: const [BoxShadow(offset: Offset(0, 5), color: _tileEdge)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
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
            // `design/refs/html/teal_registry.html` `.room-tile{color:#fff}`
            // — literal white, same convention as the keypad digit/VS mark.
            Text(
              digit ?? '',
              style: TextStyle(
                fontFamily: theme.h1.fontFamily,
                fontWeight: FontWeight.w900,
                fontSize: key * 0.55,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// C23 — "Chamfered tile, Orbitron digit, decode effect"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.room-tile`:
  /// `#071628` fill, 1px cyan-dim border, cyan Orbitron digit, `.chamf-sm`
  /// (6px chamfer). No decode/scramble animation on the static board (R1).
  Widget _buildHoloHud(BuildContext context, NuTheme theme) {
    final key = NuSizes.resolve(context).key;
    return Container(
      width: key * 0.82,
      height: key,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: const Color(0xFF071628),
        shape: holoChamfer(theme.radiusKey,
            color: theme.outline, width: theme.outlineWidth),
      ),
      child: Text(
        digit ?? '',
        style:
            theme.display.copyWith(fontSize: key * 0.55, color: theme.primary),
      ),
    );
  }
}
