import 'package:flutter/material.dart';

import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';

/// `design/canvas/NuRankBadge.dc.html` `rank` prop — `medal` is the
/// generic "you finished" badge Game Over uses (not a leaderboard
/// position); [NuRankRow] handles its own rank-4+ fallback separately
/// (that badge isn't part of this component's spec).
enum NuRankBadgeKind { one, two, three, medal }

class _RankPalette {
  final Color shieldTop, shieldBottom, wingTop, wingBottom, stroke;
  const _RankPalette({
    required this.shieldTop,
    required this.shieldBottom,
    required this.wingTop,
    required this.wingBottom,
    required this.stroke,
  });
}

// Exact gradient stops transcribed from `NuRankBadge.dc.html`'s inline SVG
// `<linearGradient>`s — a bespoke per-rank palette, not derived from
// `NuTheme` roles. Shield fill (the badge's dominant area) corrected to
// `design/refs/html/teal_registry.html`'s `.rank-badge.r1/r2/r3` gradients
// (gold / blue / mint, matching `design/nucatch-component-spec.md` §3
// Theme A C20 "winged circular badges (gold/blue/mint)") — the previous
// values (pink r1, olive-green r3) were a different color family entirely.
// Wing/stroke accents are left as-is (no registry reference for them).
const _rank1Palette = _RankPalette(
  shieldTop: Color(0xFFFFE28A),
  shieldBottom: Color(0xFFFFC83D),
  wingTop: Color(0xFFFFB0CC),
  wingBottom: Color(0xFFE84784),
  stroke: Color(0xFFFFD3E2),
);
const _rank2Palette = _RankPalette(
  shieldTop: Color(0xFF9FD0F5),
  shieldBottom: Color(0xFF4A77CC),
  wingTop: Color(0xFFA9C6FF),
  wingBottom: Color(0xFF4A77CC),
  stroke: Color(0xFFDCE7FF),
);
const _rank3Palette = _RankPalette(
  shieldTop: Color(0xFF8BFFC9),
  shieldBottom: Color(0xFF4DF8A9),
  wingTop: Color(0xFF8CCB7A),
  wingBottom: Color(0xFF3F7A38),
  stroke: Color(0xFFE2F7DA),
);
const _medalPalette = _RankPalette(
  shieldTop: Color(0xFFFFE27A),
  shieldBottom: Color(0xFFD98A12),
  wingTop: Color(0xFFFFD98A),
  wingBottom: Color(0xFFC47A10),
  stroke: Color(0xFFFFF3C4),
);
const _crownStroke = Color(0xFFC88A12);
const _medalGlyphColor = Color(0xFF7A4A00);
// `design/refs/html/teal_registry.html` `.rank-badge{color:#1B2A20}` (r2
// overrides to `#0E1B33`, a nearly-identical dark shade) — the numeral is
// dark-on-light, not `theme.onSurface` (light-on-dark, correct everywhere
// else but wrong against this badge's bright shield fill).
const _rankNumeralColor = Color(0xFF1B2A20);

// `cosmic_registry.html` `.rank-badge.r1`'s radial-gradient inner stop —
// not an existing `NuTheme` role (ranks 2/3 reuse `primaryBright`/
// `onTertiaryContainer`, which already equal their HTML stops exactly).
const _rank1Highlight = Color(0xFFFFE98A);

/// C20 — the podium rank badge: winged shield for ranks 1-3 (crown on #1,
/// white numeral) and a winged medal (bell + ribbon glyph, no numeral) for
/// a plain "you finished" result (`design/canvas/NuRankBadge.dc.html`).
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C20 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuRankBadge extends StatelessWidget {
  final NuRankBadgeKind kind;

  /// `design/canvas/NuRankBadge.dc.html` `width` prop — height follows the
  /// SVG's own aspect ratio (rank 1's viewBox is taller, for its crown).
  final double width;

  const NuRankBadge({super.key, required this.kind, this.width = 80});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.christmasNewYear:
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuRankBadge for ${theme.id} is not implemented yet.');
    }
  }

  /// C20 — "pixel medals for 1-3" (`design/nucatch-component-spec.md`
  /// Theme E C20) — a flat square medal (gold/sky/orange per rank) with a
  /// hard black outline and a blocky ribbon tail, instead of the winged
  /// shield's curved gradient paths.
  Widget _buildRetroPixel(NuTheme theme) {
    final label = switch (kind) {
      NuRankBadgeKind.one => 'Rank 1',
      NuRankBadgeKind.two => 'Rank 2',
      NuRankBadgeKind.three => 'Rank 3',
      NuRankBadgeKind.medal => 'Medal',
    };
    final fill = switch (kind) {
      NuRankBadgeKind.one => theme.gold,
      NuRankBadgeKind.two => theme.tertiary,
      NuRankBadgeKind.three => theme.secondary,
      NuRankBadgeKind.medal => theme.gold,
    };
    final onFill = retroPixelOnColor(theme, fill);
    final text = switch (kind) {
      NuRankBadgeKind.one => '1',
      NuRankBadgeKind.two => '2',
      NuRankBadgeKind.three => '3',
      NuRankBadgeKind.medal => '',
    };

    return Semantics(
      image: true,
      label: label,
      child: SizedBox(
        width: width,
        height: width * 1.2,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PixelChrome(
              fill: fill,
              outline: theme.outline,
              outlineWidth: theme.outlineWidth,
              notch: 0,
              shadowDepth: 0,
              bevel: false,
              width: width,
              height: width,
              child: kind == NuRankBadgeKind.medal
                  ? Icon(Icons.star, color: onFill, size: width * 0.5)
                  : Text(
                      text,
                      style: TextStyle(
                        fontFamily: theme.h1.fontFamily,
                        fontWeight: FontWeight.w800,
                        fontSize: width * 0.5,
                        color: onFill,
                      ),
                    ),
            ),
            Container(width: width * 0.5, height: width * 0.2, color: fill),
          ],
        ),
      ),
    );
  }

  /// C20 — "Doodled medals 1-3 (gold/silver/bronze crayon fill) with star
  /// scribbles" (component-spec §3 Theme G). Registry `.rank-badge`: a
  /// dome-topped, flat-bottomed "bullet" badge (`border-radius:50% 50%
  /// 14% 14% / 60% 60% 10% 10%`) in the rank's crayon fill, "1st"/"2nd"/
  /// "3rd" text, and a small star glyph on #1 only — not the winged-
  /// shield/crown silhouette the glossy themes use, and not a circular
  /// medal+ribbon (an earlier, un-sourced guess at "star scribbles" this
  /// corrects to match the registry's actual markup).
  Widget _buildDoodleNotebook(NuTheme theme) {
    final (label, text, fill) = switch (kind) {
      NuRankBadgeKind.one => ('Rank 1', '1st', const Color(0xFFFFD43B)),
      NuRankBadgeKind.two => ('Rank 2', '2nd', _r2Fill),
      NuRankBadgeKind.three => ('Rank 3', '3rd', _r3Fill),
      NuRankBadgeKind.medal => ('Medal', '', const Color(0xFFEAF1FF)),
    };
    final height = width * 56 / 48;
    return Semantics(
      image: true,
      label: label,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                border:
                    Border.all(color: theme.outline, width: theme.outlineWidth),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.elliptical(width * 0.5, height * 0.6),
                  topRight: Radius.elliptical(width * 0.5, height * 0.6),
                  bottomLeft: Radius.elliptical(width * 0.14, height * 0.1),
                  bottomRight: Radius.elliptical(width * 0.14, height * 0.1),
                ),
              ),
              child: Text(
                text,
                style: theme.display.copyWith(
                  fontSize: width * 0.3,
                  color: theme.onSurface,
                ),
              ),
            ),
            if (kind == NuRankBadgeKind.one)
              Positioned(
                top: -width * 0.08,
                right: -width * 0.06,
                child: Icon(Icons.star, color: theme.gold, size: width * 0.28),
              ),
          ],
        ),
      ),
    );
  }

  /// C20 — "Clay podium blocks (gold `#FFD66B`, silver lilac, bronze peach)
  /// with numerals; gold clay crown on #1" (`design/nucatch-component-spec.md`
  /// Theme C — Clay Toy); registry CSS `.rank-badge`/`.rank-badge.r1/.r2/.r3`
  /// — a flat colored rounded-rect tile (top corners rounded more than the
  /// bottom), not a winged shield/medal. `medal` (the generic "you
  /// finished" kind — no registry row of its own) reuses rank 1's butter
  /// tile with a trophy glyph instead of a numeral.
  Widget _buildClayToy(NuTheme theme) {
    final label = switch (kind) {
      NuRankBadgeKind.one => 'Rank 1',
      NuRankBadgeKind.two => 'Rank 2',
      NuRankBadgeKind.three => 'Rank 3',
      NuRankBadgeKind.medal => 'Medal',
    };
    final fill = switch (kind) {
      NuRankBadgeKind.one || NuRankBadgeKind.medal => theme.medium, // butter
      NuRankBadgeKind.two => theme.extreme, // lilac
      NuRankBadgeKind.three => theme.secondaryContainer, // peach
    };
    final num = switch (kind) {
      NuRankBadgeKind.one => '1',
      NuRankBadgeKind.two => '2',
      NuRankBadgeKind.three => '3',
      NuRankBadgeKind.medal => '',
    };
    final hasCrown =
        kind == NuRankBadgeKind.one || kind == NuRankBadgeKind.medal;
    return Semantics(
      image: true,
      label: label,
      child: SizedBox(
        width: width,
        height: width * 1.0,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: width,
              height: width,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(width * 0.28),
                  topRight: Radius.circular(width * 0.28),
                  bottomLeft: Radius.circular(width * 0.16),
                  bottomRight: Radius.circular(width * 0.16),
                ),
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, 6),
                    blurRadius: 12,
                    spreadRadius: -3,
                    color: theme.onSurface.withValues(alpha: 0.3),
                  ),
                ],
              ),
              child: kind == NuRankBadgeKind.medal
                  ? Icon(Icons.emoji_events,
                      size: width * 0.5, color: theme.onSurface)
                  : Text(
                      num,
                      style: TextStyle(
                        fontFamily: theme.h1.fontFamily,
                        fontWeight: FontWeight.bold,
                        fontSize: width * 0.4,
                        color: theme.onSurface,
                      ),
                    ),
            ),
            if (hasCrown)
              Positioned(
                top: -width * 0.22,
                child: Icon(Icons.workspace_premium,
                    size: width * 0.3, color: theme.gold),
              ),
          ],
        ),
      ),
    );
  }

  /// No dedicated board cell for this exact badge in Bold Swiss (the
  /// podium rank list itself goes through [NuLeaderRow]'s own flat
  /// typographic C20 build, per its header doc — giant numerals, no
  /// badge/ribbon/glow); this is the smaller "you finished" medal
  /// [NuGameOverScreen] still composes beside the player-info text, built
  /// flat and geometric to match: a solid rounded square, no gradient,
  /// shadow or wings, using the same rank-color convention [NuLeaderRow]
  /// already uses (1 = error, 2 = info, 3 = success) and a solid medal
  /// glyph (C28 "solid geometric icons") for the plain `medal` kind.
  Widget _buildBoldSwiss(NuTheme theme) {
    final label = switch (kind) {
      NuRankBadgeKind.one => 'Rank 1',
      NuRankBadgeKind.two => 'Rank 2',
      NuRankBadgeKind.three => 'Rank 3',
      NuRankBadgeKind.medal => 'Medal',
    };
    final fill = switch (kind) {
      NuRankBadgeKind.one => theme.error,
      NuRankBadgeKind.two => theme.info,
      NuRankBadgeKind.three => theme.success,
      NuRankBadgeKind.medal => theme.primary,
    };
    final content = kind == NuRankBadgeKind.medal
        ? Icon(Icons.military_tech, color: theme.onSurface, size: width * 0.5)
        : Text(
            switch (kind) {
              NuRankBadgeKind.one => '1',
              NuRankBadgeKind.two => '2',
              NuRankBadgeKind.three => '3',
              NuRankBadgeKind.medal => '',
            },
            style: TextStyle(
              fontFamily: theme.h1.fontFamily,
              fontWeight: FontWeight.w800,
              fontSize: width * 0.44,
              color: Colors.white,
            ),
          );
    return Semantics(
      image: true,
      label: label,
      child: Container(
        width: width,
        height: width,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(theme.radiusKey),
        ),
        child: content,
      ),
    );
  }

  /// C20 — "Neon outline trophies (1 magenta, 2 cyan, 3 green)"
  /// (component-spec §3 Theme B C20); HTML `.rank-badge`: 50×58, radius
  /// 12/12/20/20 (tapered shield silhouette), dark fill, 2px neon outline +
  /// bloom, plain ordinal text ("1st"/"2nd"/"3rd") — not a winged-shield/
  /// medal illustration like Teal Glow/Cosmic.
  Widget _buildNeonArcade(NuTheme theme) {
    final (Color accent, String label) = switch (kind) {
      NuRankBadgeKind.one => (theme.energy, '1st'),
      NuRankBadgeKind.two => (theme.primary, '2nd'),
      NuRankBadgeKind.three => (theme.success, '3rd'),
      NuRankBadgeKind.medal => (theme.gold, '•'),
    };
    final glowAlpha = switch (kind) {
      NuRankBadgeKind.one => 0.7,
      NuRankBadgeKind.two => 0.5,
      NuRankBadgeKind.three => 0.4,
      NuRankBadgeKind.medal => 0.5,
    };
    final blur = switch (kind) {
      NuRankBadgeKind.one => 16.0,
      NuRankBadgeKind.two => 12.0,
      NuRankBadgeKind.three => 10.0,
      NuRankBadgeKind.medal => 12.0,
    };
    return Semantics(
      image: true,
      label: label,
      child: Container(
        width: width,
        height: width * (58 / 50),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.surfaceDim.withValues(alpha: 0.6),
          border: Border.all(color: accent, width: theme.outlineWidth),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
                color: accent.withValues(alpha: glowAlpha), blurRadius: blur),
          ],
        ),
        child: Text(
          label,
          style: theme.h2.copyWith(fontSize: width * 0.24, color: accent),
        ),
      ),
    );
  }

  /// `design/refs/html/cosmic_registry.html` `.rank-badge`/`::after` (C20):
  /// a radial-gradient "planet" disc — gold for #1, aurora teal for #2,
  /// violet for #3 — with a white 40%-alpha ring tilted -20deg and
  /// flattened to 30% height behind it (the Saturn-ring read of signature
  /// motif 6, "Ranking: three planets on orbit lines", and
  /// `nucatch-component-spec.md` §3 C20, "Ranks 1-3 = planets ... gold,
  /// teal, violet"). Supersedes the earlier pink/blue/green winged-ribbon
  /// medal, which matched `cosmic_board_v2.jpg` but not this HTML reference
  /// (the registry's `.rank-badge` is reused verbatim, just scaled down,
  /// for the Top Score sheet's mini leaderboard rows). `medal` (Game Over's
  /// standalone "you finished" badge) has no dedicated reference anywhere
  /// in the screens — it reuses rank 1's gold planet with no numeral rather
  /// than inventing new iconography.
  Widget _buildCosmic(NuTheme theme) {
    const viewBoxHeight = 100.0;
    final label = switch (kind) {
      NuRankBadgeKind.one => 'Rank 1',
      NuRankBadgeKind.two => 'Rank 2',
      NuRankBadgeKind.three => 'Rank 3',
      NuRankBadgeKind.medal => 'Medal',
    };
    final (light, dark, text) = switch (kind) {
      NuRankBadgeKind.one || NuRankBadgeKind.medal => (
          _rank1Highlight,
          theme.gold,
          theme.onPrimary
        ),
      NuRankBadgeKind.two => (
          theme.primaryBright,
          theme.primary,
          theme.onPrimary
        ),
      NuRankBadgeKind.three => (
          theme.onTertiaryContainer,
          theme.tertiary,
          theme.onSurface
        ),
    };
    return Semantics(
      image: true,
      label: label,
      child: RepaintBoundary(
        child: SizedBox(
          width: width,
          height: width * (viewBoxHeight / 100),
          child: CustomPaint(
            painter: _CosmicPlanetBadgePainter(
              kind: kind,
              light: light,
              dark: dark,
              textColor: text,
              fontFamily: theme.h1.fontFamily,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    final viewBoxHeight = kind == NuRankBadgeKind.one ? 92.0 : 84.0;
    final label = switch (kind) {
      NuRankBadgeKind.one => 'Rank 1',
      NuRankBadgeKind.two => 'Rank 2',
      NuRankBadgeKind.three => 'Rank 3',
      NuRankBadgeKind.medal => 'Medal',
    };
    return Semantics(
      image: true,
      label: label,
      child: RepaintBoundary(
        child: SizedBox(
          width: width,
          height: width * (viewBoxHeight / 100),
          child: CustomPaint(
              painter: _RankBadgePainter(
            kind: kind,
            onSurface: _rankNumeralColor,
            fontFamily: theme.h1.fontFamily,
            gold: theme.gold,
            glowTertiary: theme.glowTertiary,
          )),
        ),
      ),
    );
  }

  /// C20 — "Radar chevrons for ranks; #1 white-gold"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.rank-badge`
  /// is a tall hexagon ([HoloTallHexClipper]) with a plain numeral, not a
  /// chevron shape — matched to the rendered board (R1) instead of the
  /// prose. `.rank-badge.r1` swaps cyan for the white-gold palette.
  Widget _buildHoloHud(NuTheme theme) {
    final isGold = kind == NuRankBadgeKind.one;
    final fill = isGold
        ? theme.gold.withValues(alpha: 0.16)
        : theme.primary.withValues(alpha: 0.1);
    // `theme.outline` is already a translucent (35%-alpha) cyan wash — the
    // "border" padding-trick layer below has to paint under the inner
    // [fill] layer, which only lightens it by `fill`'s own alpha, so an
    // opaque `theme.gold` here would otherwise read as a near-solid pale
    // hex (the numeral drowns out against its own fill color) instead of a
    // thin 1px stroke; matched to `theme.outline`'s own alpha weight.
    final border = isGold ? theme.gold.withValues(alpha: 0.35) : theme.outline;
    final textColor = isGold ? theme.gold : theme.onSurface;
    final text = switch (kind) {
      NuRankBadgeKind.one => '1',
      NuRankBadgeKind.two => '2',
      NuRankBadgeKind.three => '3',
      NuRankBadgeKind.medal => '',
    };
    final label = switch (kind) {
      NuRankBadgeKind.one => 'Rank 1',
      NuRankBadgeKind.two => 'Rank 2',
      NuRankBadgeKind.three => 'Rank 3',
      NuRankBadgeKind.medal => 'Medal',
    };
    final height = width * (54 / 48);

    // `Border.all` can't trace a hexagonal clip — same padding trick other
    // Nu widgets use for non-rectangular borders: an outer hex filled with
    // [border], inset by `outlineWidth` around an inner hex holding [fill].
    return Semantics(
      image: true,
      label: label,
      child: ClipPath(
        clipper: const HoloTallHexClipper(),
        child: Container(
          width: width,
          height: height,
          padding: EdgeInsets.all(theme.outlineWidth),
          color: border,
          child: ClipPath(
            clipper: const HoloTallHexClipper(),
            child: Container(
              alignment: Alignment.center,
              color: fill,
              child: kind == NuRankBadgeKind.medal
                  ? Icon(Icons.military_tech,
                      color: textColor, size: width * 0.5)
                  : Text(
                      text,
                      style: theme.display
                          .copyWith(fontSize: width * 0.33, color: textColor),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RankBadgePainter extends CustomPainter {
  final NuRankBadgeKind kind;
  final Color onSurface;
  final String? fontFamily;
  final Color gold;
  final Color glowTertiary;
  _RankBadgePainter({
    required this.kind,
    required this.onSurface,
    this.fontFamily,
    required this.gold,
    required this.glowTertiary,
  });

  _RankPalette get _palette => switch (kind) {
        NuRankBadgeKind.one => _rank1Palette,
        NuRankBadgeKind.two => _rank2Palette,
        NuRankBadgeKind.three => _rank3Palette,
        NuRankBadgeKind.medal => _medalPalette,
      };

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s, s);

    // Rank 2/3/medal's wings/shield share one shape, positioned with their
    // first point at y=34; rank 1's identical shape sits 8 units lower
    // (y=42) to leave room for the crown above it.
    final dy = kind == NuRankBadgeKind.one ? 8.0 : 0.0;
    final palette = _palette;

    if (kind == NuRankBadgeKind.one) {
      final glowPaint = Paint()
        ..color = glowTertiary
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawPath(_leftWing(dy), glowPaint);
      canvas.drawPath(_rightWing(dy), glowPaint);
      canvas.drawPath(_shieldRank1(), glowPaint);
    }

    _paintWing(canvas, _leftWing(dy), palette);
    _paintWing(canvas, _rightWing(dy), palette);

    final shieldPath =
        kind == NuRankBadgeKind.one ? _shieldRank1() : _shieldSmall();
    final shieldPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.shieldTop, palette.shieldBottom],
      ).createShader(shieldPath.getBounds());
    canvas.drawShadow(shieldPath, Colors.black, 3, false);
    canvas.drawPath(shieldPath, shieldPaint);
    canvas.drawPath(
      shieldPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = palette.stroke,
    );

    if (kind == NuRankBadgeKind.one) {
      canvas.drawPath(_crown(), Paint()..color = gold);
      canvas.drawPath(
        _crown(),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeJoin = StrokeJoin.round
          ..color = _crownStroke,
      );
    }

    if (kind == NuRankBadgeKind.medal) {
      final glyphPaint = Paint()..color = _medalGlyphColor;
      canvas.drawPath(_medalCup(), glyphPaint);
      canvas.drawPath(_medalRibbon(), glyphPaint);
    } else {
      final text = switch (kind) {
        NuRankBadgeKind.one => '1',
        NuRankBadgeKind.two => '2',
        NuRankBadgeKind.three => '3',
        NuRankBadgeKind.medal => '',
      };
      final fontSize = kind == NuRankBadgeKind.one ? 24.0 : 22.0;
      final baselineY = kind == NuRankBadgeKind.one ? 60.0 : 52.0;
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w800,
            fontSize: fontSize,
            color: onSurface,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(50 - tp.width / 2, baselineY - tp.height * 0.72));
    }

    canvas.restore();
  }

  void _paintWing(Canvas canvas, Path wing, _RankPalette palette) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.wingTop, palette.wingBottom],
      ).createShader(wing.getBounds());
    canvas.drawPath(wing, paint);
  }

  // `NuRankBadge.dc.html` rank 2/3/medal left/right wing `d` paths — rank
  // 1 reuses the exact same shape shifted down by [dy] (8 units) to clear
  // the crown.
  Path _leftWing(double dy) => Path()
    ..moveTo(34, 34 + dy)
    ..cubicTo(22, 26 + dy, 10, 26 + dy, 2, 20 + dy)
    ..cubicTo(4, 32 + dy, 12, 40 + dy, 24, 44 + dy)
    ..cubicTo(16, 45 + dy, 10, 44 + dy, 6, 42 + dy)
    ..cubicTo(11, 51 + dy, 21, 54 + dy, 32, 50 + dy)
    ..close();

  Path _rightWing(double dy) => Path()
    ..moveTo(66, 34 + dy)
    ..cubicTo(78, 26 + dy, 90, 26 + dy, 98, 20 + dy)
    ..cubicTo(96, 32 + dy, 88, 40 + dy, 76, 44 + dy)
    ..cubicTo(84, 45 + dy, 90, 44 + dy, 94, 42 + dy)
    ..cubicTo(89, 51 + dy, 79, 54 + dy, 68, 50 + dy)
    ..close();

  // Rank 2/3/medal shield: `M34 20h32v28c0 10-8 16-16 20-8-4-16-10-16-20z`.
  Path _shieldSmall() => Path()
    ..moveTo(34, 20)
    ..lineTo(66, 20)
    ..lineTo(66, 48)
    ..cubicTo(66, 58, 58, 64, 50, 68)
    ..cubicTo(42, 64, 34, 58, 34, 48)
    ..close();

  // Rank 1's own larger shield: `M33 24h34v30c0 11-9 17-17 22-8-5-17-11-17-22z`.
  Path _shieldRank1() => Path()
    ..moveTo(33, 24)
    ..lineTo(67, 24)
    ..lineTo(67, 54)
    ..cubicTo(67, 65, 58, 71, 50, 76)
    ..cubicTo(42, 71, 33, 65, 33, 54)
    ..close();

  // `M38 8l6 8 6-11 6 11 6-8 1 13H37z`.
  Path _crown() => Path()
    ..moveTo(38, 8)
    ..lineTo(44, 16)
    ..lineTo(50, 5)
    ..lineTo(56, 16)
    ..lineTo(62, 8)
    ..lineTo(63, 21)
    ..lineTo(37, 21)
    ..close();

  // Medal glyph cup: `M43 30h14v4.5a7 7 0 0 1-14 0z`.
  Path _medalCup() => Path()
    ..moveTo(43, 30)
    ..lineTo(57, 30)
    ..lineTo(57, 34.5)
    ..arcToPoint(const Offset(43, 34.5),
        radius: const Radius.circular(7), clockwise: true)
    ..close();

  // Medal glyph ribbon tail: `M48 41h4v5h3v3H45v-3h3z`.
  Path _medalRibbon() => Path()
    ..moveTo(48, 41)
    ..lineTo(52, 41)
    ..lineTo(52, 46)
    ..lineTo(55, 46)
    ..lineTo(55, 49)
    ..lineTo(45, 49)
    ..lineTo(45, 46)
    ..lineTo(48, 46)
    ..close();

  @override
  bool shouldRepaint(covariant _RankBadgePainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.onSurface != onSurface ||
      oldDelegate.fontFamily != fontFamily ||
      oldDelegate.gold != gold ||
      oldDelegate.glowTertiary != glowTertiary;
}

/// `cosmic_registry.html` `.rank-badge`/`::after`: a radial-gradient planet
/// disc (specular highlight near the top-left over a light-to-dark base)
/// with a white 40%-alpha ring — a circle flattened to 30% height and
/// tilted -20deg about the disc's own center, exactly like the CSS
/// `transform:rotate(-20deg) scaleY(.3)` — sitting behind it as the
/// "orbit line". See [NuRankBadge._buildCosmic] for the per-rank palette.
class _CosmicPlanetBadgePainter extends CustomPainter {
  final NuRankBadgeKind kind;
  final Color light;
  final Color dark;
  final Color textColor;
  final String? fontFamily;

  _CosmicPlanetBadgePainter({
    required this.kind,
    required this.light,
    required this.dark,
    required this.textColor,
    this.fontFamily,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.save();
    canvas.scale(s, s);
    const center = Offset(50, 50);
    const discR = 44.0;
    // CSS `::after{inset:-5px}` on a 28px-radius / 56px-wide reference
    // disc: ring radius = disc radius * (28 + 5) / 28.
    const ringR = discR * 33 / 28;
    // CSS `border:1px solid` on that same 56px-wide reference box.
    const ringStrokeWidth = 100 / 56;

    // Ambient glow — same recipe as the CSS `box-shadow:0 0 20px -2px`.
    canvas.drawCircle(
      center,
      discR * 1.25,
      Paint()
        ..color = dark.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Saturn-style ring, drawn in a rotated+flattened coordinate frame so
    // it reads as a tilted ellipse behind the disc (painted first).
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-20 * 3.14159265358979 / 180);
    canvas.scale(1, 0.3);
    canvas.drawCircle(
      Offset.zero,
      ringR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringStrokeWidth
        ..color = Colors.white.withValues(alpha: 0.4),
    );
    canvas.restore();

    // Base radial gradient disc: light core fading to the rank's dark tone.
    canvas.drawCircle(
      center,
      discR,
      Paint()
        ..shader = RadialGradient(colors: [light, dark])
            .createShader(Rect.fromCircle(center: center, radius: discR)),
    );
    // Specular highlight layered on top (CSS `at 35% 30%` on the box).
    canvas.drawCircle(
      center,
      discR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          radius: 0.75,
          colors: [
            Colors.white.withValues(alpha: 0.53),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: discR)),
    );

    if (kind != NuRankBadgeKind.medal) {
      final text = switch (kind) {
        NuRankBadgeKind.one => '1',
        NuRankBadgeKind.two => '2',
        NuRankBadgeKind.three => '3',
        NuRankBadgeKind.medal => '',
      };
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 23.2,
            color: textColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
          canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CosmicPlanetBadgePainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.light != light ||
      oldDelegate.dark != dark ||
      oldDelegate.textColor != textColor ||
      oldDelegate.fontFamily != fontFamily;
}

/// Registry `.rank-badge`'s own per-rank crayon fills (`r1` highlighter
/// yellow is inlined at the call site via `theme.gold`'s literal hex;
/// `r2`/`r3` have no theme slot — one-off literals, same convention as the
/// Teal Glow/Cosmic SVG palettes above).
const _r2Fill = Color(0xFFDCE2EC);
const _r3Fill = Color(0xFFF3CBA1);

class _RankBadgePainterSvg extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // TODO: implement paint
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    // TODO: implement shouldRepaint
    throw UnimplementedError();
  }
}

/// C20 — one leaderboard row: rank badge, avatar initial, name, mode/date
/// subtext, score (component-spec §2 C20: "row: rank, name, mode chip,
/// date, score", "row h 58").
///
/// Ranks 1-3 use [NuRankBadge]; rank 4+ falls back to a plain numbered
/// square — that generic badge isn't part of `NuRankBadge.dc.html`'s own
/// spec (ranks 1/2/3/medal only), so it lives here instead.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their C20 row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuRankRow extends StatelessWidget {
  final int rank;
  final String name;
  final String mode;
  final String score;
  final bool isYou;

  const NuRankRow({
    super.key,
    required this.rank,
    required this.name,
    required this.mode,
    required this.score,
    this.isYou = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      case NuThemeId.cosmic:
        return _buildCosmic(theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(theme);
      case NuThemeId.lunarNewYear: // bridges to Teal Glow's token-driven build
      case NuThemeId.christmasNewYear:
      case NuThemeId.tealGlow:
        return _buildTealGlow(theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuRankRow for ${theme.id} is not implemented yet.');
    }
  }

  /// Flat square row chrome — same C09-family dark-panel-with-outline
  /// convention [NuPanel]/[NuLeaderRow] use, square avatar instead of
  /// [CircleAvatar].
  Widget _buildRetroPixel(NuTheme theme) {
    return PixelChrome(
      fill: theme.container,
      outline: isYou ? theme.primary : theme.outline,
      outlineWidth: isYou ? theme.outlineWidth + 1 : theme.outlineWidth,
      notch: 0,
      shadowDepth: 0,
      bevel: false,
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _buildBadge(theme),
          const SizedBox(width: 10),
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            color: theme.primary,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: theme.label.copyWith(
                  fontSize: 13, color: retroPixelOnColor(theme, theme.primary)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: theme.body.copyWith(
                      color: theme.primary, fontWeight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(mode,
                    style: theme.caption, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score,
            style: theme.h2.copyWith(
              color: theme.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  /// [NuRankRow] has no production caller ([NuLeaderRow] is what
  /// `nu_top_score_screen.dart`/`nu_top_score_detail_screen.dart` actually
  /// use) — implemented here for catalog completeness with the same flat,
  /// no-glow language as every other Bold Swiss row: a thin top rule, no
  /// card fill, [NuRankBadge]'s own flat badge.
  Widget _buildBoldSwiss(NuTheme theme) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
            top: BorderSide(color: theme.onSurface.withValues(alpha: 0.15))),
        color: isYou ? theme.primary.withValues(alpha: 0.08) : null,
      ),
      child: Row(
        children: [
          _buildBadge(theme),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: theme.body.copyWith(fontWeight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(mode,
                    style: theme.caption, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score,
            style: theme.display.copyWith(
              fontSize: 18,
              decoration: TextDecoration.none,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  /// C20 — flat cream clay row (registry `.ts-row`/`.leader-row` — no
  /// bespoke per-theme row for this unused-today widget, so it follows
  /// [NuLeaderRow]'s clay recipe for consistency). Dead code today (no
  /// caller in `lib/`), kept functional rather than left throwing so a
  /// future caller isn't greeted by an `UnimplementedError`.
  Widget _buildClayToy(NuTheme theme) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isYou ? theme.primaryContainer : theme.container,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _buildBadge(theme),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.primary.withValues(alpha: 0.35),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: theme.label.copyWith(fontSize: 13, color: theme.onSurface),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: theme.body.copyWith(
                      fontWeight: FontWeight.bold, color: theme.onSurface),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(mode,
                    style: theme.caption, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score,
            style: theme.h2.copyWith(
              color: theme.gold,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  /// C20 row — flat paper row with a dashed-ink bottom rule and a pale
  /// yellow wash when [isYou] (component-spec §3 Theme G), instead of
  /// [_buildTealGlow]/[_buildCosmic]'s glass/tint fills.
  Widget _buildDoodleNotebook(NuTheme theme) {
    final kind = switch (rank) {
      1 => NuRankBadgeKind.one,
      2 => NuRankBadgeKind.two,
      3 => NuRankBadgeKind.three,
      _ => null,
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isYou ? theme.gold.withValues(alpha: 0.3) : null,
        border: Border(bottom: BorderSide(color: theme.outline, width: 2)),
      ),
      child: Row(
        children: [
          if (kind != null)
            NuRankBadge(kind: kind, width: 32)
          else
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.surface,
                border: Border.all(color: theme.outline, width: 1.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('$rank',
                  style: theme.display
                      .copyWith(fontSize: 16, color: theme.onSurface)),
            ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.primaryContainer,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: theme.label.copyWith(fontSize: 13, color: theme.onSurface),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: theme.body.copyWith(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(mode,
                    style: theme.caption, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score,
            style: theme.display.copyWith(
              fontSize: 20,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  /// HTML `.leader-row`: `rk` width22 Audiowide13 muted center; `nm` weight
  /// 700 13; `sc` Audiowide13 gold with a 13px star icon; border-left 2px
  /// cyan; `bg rgba(11,4,32,.5)`; radius 12.
  Widget _buildNeonArcade(NuTheme theme) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.surfaceDim.withValues(alpha: isYou ? 0.65 : 0.5),
        border: Border(
            left: BorderSide(
                color: isYou ? theme.energy : theme.primary, width: 2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildBadge(theme),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.surfaceDim,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: theme.label.copyWith(fontSize: 13, color: theme.primary),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: theme.body.copyWith(
                      fontWeight: FontWeight.w700, color: theme.onSurface),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(mode,
                    style: theme.caption.copyWith(color: theme.muted),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star, size: 13, color: theme.gold),
              const SizedBox(width: 5),
              Text(
                score,
                style: theme.h2.copyWith(
                  fontSize: 13,
                  color: theme.gold,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(NuTheme theme) {
    final kind = switch (rank) {
      1 => NuRankBadgeKind.one,
      2 => NuRankBadgeKind.two,
      3 => NuRankBadgeKind.three,
      _ => null,
    };
    if (kind != null) return NuRankBadge(kind: kind, width: 40);
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('$rank',
          style: TextStyle(
              fontFamily: theme.h1.fontFamily,
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: theme.onSurface)),
    );
  }

  /// Frosted-glass row (same dark-glass + accent-edge family as the Fix
  /// 1-3 glass conversions earlier this session) instead of Teal Glow's
  /// flat tinted fill — kept simple since the row's content (badge/avatar/
  /// text) is otherwise theme-agnostic layout.
  Widget _buildCosmic(NuTheme theme) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.surfaceBright.withValues(alpha: isYou ? 0.6 : 0.45),
            theme.surfaceDim.withValues(alpha: isYou ? 0.65 : 0.5),
          ],
        ),
        border: Border.all(
          color: isYou
              ? theme.primary.withValues(alpha: 0.7)
              : theme.outlineVariant,
          width: isYou ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _buildBadge(theme),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.primary.withValues(alpha: 0.25),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: theme.label.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: theme.body.copyWith(fontWeight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(mode,
                    style: theme.caption, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score,
            style: theme.h2.copyWith(
              color: theme.primaryBright,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTealGlow(NuTheme theme) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isYou
            ? theme.primary.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.05),
        border: isYou
            ? Border.all(
                color: theme.primary.withValues(alpha: 0.5), width: 1.5)
            : null,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _buildBadge(theme),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.primary.withValues(alpha: 0.25),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: theme.label.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: theme.body.copyWith(fontWeight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(mode,
                    style: theme.caption, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score,
            style: theme.h2.copyWith(
              color: theme.energy,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  /// C20 — "rows = chamfered strips with data columns"
  /// (`design/nucatch-component-spec.md` Theme H). Registry `.leader-row`
  /// has no `.chamf` class (plain rectangle, R1 wins) and rank 4+ renders
  /// as bare text (`.rk`), not a square badge — so this bypasses the
  /// shared [_buildBadge] fallback for ranks below the podium.
  Widget _buildHoloHud(NuTheme theme) {
    final podiumKind = switch (rank) {
      1 => NuRankBadgeKind.one,
      2 => NuRankBadgeKind.two,
      3 => NuRankBadgeKind.three,
      _ => null,
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        border: Border.all(color: theme.outlineVariant),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: podiumKind != null
                ? NuRankBadge(kind: podiumKind, width: 20)
                : Text(
                    '$rank',
                    textAlign: TextAlign.center,
                    style: theme.display
                        .copyWith(fontSize: 13, color: theme.muted),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: theme.body.copyWith(fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            score,
            style: theme.display.copyWith(fontSize: 13, color: theme.primary),
          ),
        ],
      ),
    );
  }
}
