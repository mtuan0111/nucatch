import 'dart:io';

import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_glass_styles.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../theme/themes/retro_pixel.dart';
import '../theme/themes/holo_hud.dart';
import 'nu_rank_badge.dart';

/// Base `.nu-rank-row` outline — `rgba(255,255,255,.18)`, overridden per
/// podium rank by [_podiumBorder]; no dedicated [NuTheme] slot (same
/// one-off-outline convention as [NuChip]/[NuGlassPanel]).
const _baseBorder = Color(0x2EFFFFFF);

const _r1Bg = LinearGradient(
  colors: [Color(0x2EFF4D8D), Color(0x0DFFFFFF)],
);
const _r1Border = Color(0x59FF4D8D);
const _r2Bg = LinearGradient(
  colors: [Color(0x384A77CC), Color(0x0DFFFFFF)],
);
const _r2Border = Color(0x5978A0E6);
const _r3Bg = LinearGradient(
  colors: [Color(0x2978BE64), Color(0x0DFFFFFF)],
);
const _r3Border = Color(0x4DA0DA8A);

/// C20 — one leaderboard row (`design/canvas/NuLeaderRow.dc.html`): a
/// "podium" look with [NuRankBadge] for ranks 1-3 (tinted per rank, star +
/// score), a plain numbered-chip row for rank 4+.
///
/// Builds its look per [NuTheme.id] — only Teal Glow is implemented so far;
/// other themes throw [UnimplementedError] until their row is built,
/// matching [NuThemeRegistry]'s "not implemented yet" convention.
class NuLeaderRow extends StatelessWidget {
  final int rank;
  final String player;
  final String mode;
  final String date;
  final String score;
  final double badgeWidth;

  /// Highlights this as the current user's own row.
  final bool isYou;

  const NuLeaderRow({
    super.key,
    required this.rank,
    required this.player,
    required this.mode,
    required this.date,
    required this.score,
    this.badgeWidth = 76,
    this.isYou = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    switch (theme.id) {
      // C20 — "rows = glass strips with tiny planet icon": the row's glass
      // (LiquidGlassLens + theme.gradGlass, both already theme-parameterized)
      // reuses NuRankBadge for ranks 1-3 — already given a real Cosmic
      // medal build in a prior session. The row's OWN pink/blue/green
      // ribbon/background tint is this file's own literal palette, checked
      // against the Cosmic board's C20 cell below (not assumed) before
      // deciding to share rather than fork this method.
      case NuThemeId.cosmic:
      case NuThemeId.lunarNewYear: // bridges to the shared token-driven build
      case NuThemeId.christmasNewYear:
      case NuThemeId.tealGlow:
        return _buildShared(context, theme);
      case NuThemeId.retroPixel:
        return _buildRetroPixel(context, theme);
      case NuThemeId.boldSwiss:
        return _buildBoldSwiss(theme);
      case NuThemeId.clayToy:
        return _buildClayToy(context, theme);
      case NuThemeId.doodleNotebook:
        return _buildDoodleNotebook(context, theme);
      case NuThemeId.holoHud:
        return _buildHoloHud(context, theme);
      case NuThemeId.neonArcade:
        return _buildNeonArcade(theme);
      default:
        throw UnimplementedError(
            'NuLeaderRow for ${theme.id} is not implemented yet.');
    }
  }

  /// C20 — "Terminal-style high-score table; pixel medals for 1-3"
  /// (`design/nucatch-component-spec.md` Theme E C20). Flat square panel
  /// instead of the glass podium card — [NuRankBadge] supplies its own
  /// retroPixel medal look for ranks 1-3.
  Widget _buildRetroPixel(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final semanticsLabel = '$rank. $player, $mode, $date, $score';
    final isPodium = rank <= 3;
    final kind = switch (rank) {
      1 => NuRankBadgeKind.one,
      2 => NuRankBadgeKind.two,
      _ => NuRankBadgeKind.three,
    };

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: PixelChrome(
          fill: theme.container,
          outline: isYou ? theme.primary : theme.outline,
          outlineWidth: isYou ? theme.outlineWidth + 1 : theme.outlineWidth,
          notch: 0,
          shadowDepth: 0,
          bevel: false,
          height: isPodium ? sizes.podium : sizes.row,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              if (isPodium)
                // NuRankBadge's own height (width * 1.2, including its
                // ribbon tail) can exceed this row's fixed height on
                // compact device sizes — FittedBox scales it down to fit
                // instead of overflowing the Row vertically.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: NuRankBadge(kind: kind, width: badgeWidth),
                )
              else
                Container(
                  width: sizes.row * 0.66,
                  height: sizes.row * 0.66,
                  alignment: Alignment.center,
                  color: theme.primary,
                  child: Text('$rank',
                      style: theme.label.copyWith(
                          fontSize: 14,
                          color: retroPixelOnColor(theme, theme.primary))),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      player,
                      style:
                          theme.label.copyWith(fontWeight: FontWeight.normal),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (mode.isNotEmpty || date.isNotEmpty)
                      Text(
                        date.isEmpty ? mode : '$mode · $date',
                        style:
                            theme.caption.copyWith(fontSize: sizes.bodySmall),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Text(
                score,
                style: theme.label.copyWith(
                  color: theme.primary,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// C20 — "Giant 1/2/3 numerals with separate score column, thin rules
  /// between rows. Rank and score must never merge" (component-spec §3
  /// Theme F — the explicit fix for the master's "2 915" merged-digits
  /// issue). A completely different structure from the other themes' winged
  /// podium card: plain typographic row, no badge/ribbon/glow.
  Widget _buildBoldSwiss(NuTheme theme) {
    final semanticsLabel = '$rank. $player, $mode, $date, $score';
    final rankColor = switch (rank) {
      1 => theme.error,
      2 => theme.info,
      3 => theme.success,
      _ => theme.onSurface,
    };
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
                top:
                    BorderSide(color: theme.onSurface.withValues(alpha: 0.15))),
            color: isYou ? theme.primary.withValues(alpha: 0.08) : null,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  '$rank',
                  style: theme.display.copyWith(
                    fontSize: 30,
                    decoration: TextDecoration.none,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(player,
                        style: theme.body.copyWith(fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    if (mode.isNotEmpty || date.isNotEmpty)
                      Text(date.isEmpty ? mode : '$mode · $date',
                          style: theme.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Rank and score are always two distinct widgets in the same
              // Row — never string-concatenated — so they can never merge.
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: rank <= 3 ? rankColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  score,
                  style: theme.h2.copyWith(
                    fontSize: 16,
                    color: rank <= 3
                        ? (rank == 3 ? theme.surfaceDim : Colors.white)
                        : theme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// C20 — the actual Top Score screen sheet renders every rank (1-3 and
  /// 4+ alike) as one flat cream clay row with a small inline rank badge
  /// (registry `.ts-row`/`.ts-info`/`.ts-score` — not Teal Glow/Cosmic's
  /// "big podium card for top 3, plain chip row for 4+" split); the
  /// standalone big `.rank-badge` block the component board shows in
  /// isolation never appears composed into any Clay Toy screen, so this
  /// builds the one flat-row recipe for every rank instead of forking
  /// [_podium]/[_plain].
  Widget _buildClayToy(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final semanticsLabel = '$rank. $player, $mode, $date, $score';
    final kind = switch (rank) {
      1 => NuRankBadgeKind.one,
      2 => NuRankBadgeKind.two,
      3 => NuRankBadgeKind.three,
      _ => null,
    };
    final badge = kind != null
        ? NuRankBadge(kind: kind, width: badgeWidth * 0.5)
        : Container(
            width: badgeWidth * 0.45,
            height: badgeWidth * 0.45,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.container,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('$rank',
                style: theme.label.copyWith(fontSize: 14, color: theme.muted)),
          );

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Container(
          constraints: BoxConstraints(minHeight: sizes.row),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isYou ? theme.primaryContainer : theme.container,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              badge,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, size: 14, color: theme.gold),
                        const SizedBox(width: 4),
                        Text(
                          score,
                          style: theme.label.copyWith(
                            fontSize: 14,
                            color: theme.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      player,
                      style: theme.body
                          .copyWith(fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      date.isEmpty ? mode : '$mode · $date',
                      style: theme.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// C20 — "rows on ruled lines; 'You' row highlighted yellow"
  /// (component-spec §3 Theme G). Deliberately not [_buildShared] (its
  /// pink/blue/green glass gradients + [_Ribbon] bookmark are specific to
  /// the other two themes' glass language) — a flat dashed-bottom-rule row
  /// with [NuRankBadge] for ranks 1-3, matching the registry's
  /// `.leader-row` exactly.
  Widget _buildDoodleNotebook(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final semanticsLabel = '$rank. $player, $mode, $date, $score';
    final kind = switch (rank) {
      1 => NuRankBadgeKind.one,
      2 => NuRankBadgeKind.two,
      3 => NuRankBadgeKind.three,
      _ => null,
    };

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Container(
          constraints: BoxConstraints(minHeight: sizes.row),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: isYou ? theme.gold.withValues(alpha: 0.3) : null,
            border: Border(bottom: BorderSide(color: theme.outline, width: 2)),
          ),
          child: Row(
            children: [
              if (kind != null)
                NuRankBadge(kind: kind, width: badgeWidth * 0.6)
              else
                SizedBox(
                  width: badgeWidth * 0.6 * 0.5,
                  child: Text('$rank',
                      textAlign: TextAlign.center,
                      style: theme.display.copyWith(fontSize: 18)),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(player,
                    style: theme.body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              Text(score,
                  style: theme.display.copyWith(
                    fontSize: 16,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
            ],
          ),
        ),
      ),
    );
  }

  /// Audit (theme-parity/neon-arcade): the Top Score screen sheet shows
  /// EVERY rank (1-5) using the exact same plain `.leader-row` chrome — no
  /// bigger "podium card" treatment for ranks 1-3 like Teal Glow/Cosmic's
  /// winged-badge/ribbon look, which has no Neon Arcade HTML counterpart.
  Widget _buildNeonArcade(NuTheme theme) {
    final semanticsLabel = '$rank. $player, $mode, $date, $score';
    final accent = isYou ? theme.energy : theme.primary;

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: theme.surfaceDim.withValues(alpha: isYou ? 0.65 : 0.5),
            border: Border(left: BorderSide(color: accent, width: 2)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 22,
                child: Text('$rank',
                    textAlign: TextAlign.center,
                    style: theme.h2.copyWith(fontSize: 13, color: theme.muted)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      player,
                      style: theme.body.copyWith(
                          fontWeight: FontWeight.w700, color: theme.onSurface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (mode.isNotEmpty || date.isNotEmpty)
                      Text(
                        date.isEmpty ? mode : '$mode · $date',
                        style: theme.caption.copyWith(color: theme.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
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
        ),
      ),
    );
  }

  Widget _buildShared(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final semanticsLabel = '$rank. $player, $mode, $date, $score';
    final content =
        rank <= 3 ? _podium(theme, sizes) : _plain(context, theme, sizes);

    return Semantics(
      label: semanticsLabel,
      child: LiquidGlassLens(
        opacity: 1,
        style: NuGlassStyles.leaderRow(rank: rank, theme: theme),
        child: ExcludeSemantics(
          child: isYou
              ? Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                        rank <= 3 ? theme.radiusCard : 999),
                    border: Border.all(
                        color: theme.primary.withValues(alpha: 0.6), width: 2),
                  ),
                  child: content,
                )
              : content,
        ),
      ),
    );
  }

  /// C20 — "Radar chevrons for ranks; #1 white-gold; rows = chamfered
  /// strips with data columns" (`design/nucatch-component-spec.md` Theme
  /// H). Registry's "Rank Badges & Row" group shows a plain `.rank-row` of
  /// 3 hex badges (no podium-card background) plus one `.leader-row` for
  /// rank 4+ — this keeps the same podium/plain two-layout composition as
  /// Teal Glow (component-spec C20's shared anatomy) but with Holo's
  /// flat chamfered-panel + accent-border look instead of a glass/gradient
  /// card, since no board cell shows a tinted podium background.
  Widget _buildHoloHud(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final semanticsLabel = '$rank. $player, $mode, $date, $score';
    final content =
        rank <= 3 ? _holoPodium(theme, sizes) : _holoPlain(theme, sizes);

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: isYou
            ? Container(
                decoration: BoxDecoration(
                  border: Border.all(color: theme.primary, width: 1.5),
                ),
                child: content,
              )
            : content,
      ),
    );
  }

  Widget _holoPodium(NuTheme theme, NuSizes sizes) {
    final kind = switch (rank) {
      1 => NuRankBadgeKind.one,
      2 => NuRankBadgeKind.two,
      _ => NuRankBadgeKind.three,
    };
    final accent = rank == 1 ? theme.gold : theme.primary;
    final showMode = sizes.podium >= 76 && mode.isNotEmpty;
    final scoreSize = sizes.podium >= 76 ? 22.0 : 18.0;
    return Container(
      height: sizes.podium,
      padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
      decoration: ShapeDecoration(
        color: accent.withValues(alpha: 0.06),
        shape: holoChamfer(theme.radiusCard,
            color: accent, width: theme.outlineWidth),
      ),
      child: Row(
        children: [
          NuRankBadge(kind: kind, width: badgeWidth * 0.6),
          const SizedBox(width: 12),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    score,
                    style: theme.display
                        .copyWith(fontSize: scoreSize, color: accent),
                  ),
                  Text(
                    player,
                    style: theme.body.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 1,
                  ),
                  if (showMode)
                    Text(
                      date.isEmpty ? mode : '$mode · $date',
                      style: theme.caption,
                      maxLines: 1,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _holoPlain(NuTheme theme, NuSizes sizes) {
    return Container(
      height: sizes.row,
      padding: const EdgeInsets.fromLTRB(14, 0, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        border: Border.all(color: theme.outlineVariant),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: theme.display.copyWith(fontSize: 13, color: theme.muted),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              player,
              style: theme.body.copyWith(fontWeight: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            score,
            style: theme.display.copyWith(fontSize: 13, color: theme.primary),
          ),
        ],
      ),
    );
  }

  /// Podium card per `design/refs/teal_screens_phone_en.png` panel 2: big
  /// winged badge on the left, then "★ score" (display numerals) over
  /// "👤 player", the mode as a muted caption when the card is tall enough,
  /// and a small star bookmark ribbon pinned to the top-right corner.
  Widget _podium(NuTheme theme, NuSizes sizes) {
    final (bg, border, kind) = switch (rank) {
      1 => (_r1Bg, _r1Border, NuRankBadgeKind.one),
      2 => (_r2Bg, _r2Border, NuRankBadgeKind.two),
      _ => (_r3Bg, _r3Border, NuRankBadgeKind.three),
    };
    final showMode = sizes.podium >= 76 && mode.isNotEmpty;
    final scoreSize = sizes.podium >= 76 ? 28.0 : 22.0;
    return Container(
      height: sizes.podium,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: bg.colors,
        ),
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(theme.radiusCard),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 0, 34, 0),
            child: Row(
              children: [
                NuRankBadge(kind: kind, width: badgeWidth),
                const SizedBox(width: 12), // --nu-space-3
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star,
                                size: scoreSize * 0.85, color: theme.gold),
                            const SizedBox(width: 6),
                            Text(
                              score,
                              style: theme.display.copyWith(
                                fontSize: scoreSize,
                                height: 1.1,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person,
                                size: 18, color: theme.onSurface),
                            const SizedBox(width: 6),
                            Text(
                              player,
                              style: theme.body.copyWith(
                                  fontSize: sizes.titleSmall,
                                  fontWeight: FontWeight.w600),
                              maxLines: 1,
                            ),
                          ],
                        ),
                        if (showMode)
                          Padding(
                            padding: const EdgeInsets.only(left: 24),
                            child: Text(
                              date.isEmpty ? mode : '$mode · $date',
                              style: theme.caption
                                  .copyWith(fontSize: sizes.bodySmall),
                              maxLines: 1,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            right: 14,
            child: _Ribbon(
              color: rank == 2 ? _r2Border.withValues(alpha: 1) : theme.gold,
              starColor: rank == 2 ? theme.gold : theme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _plain(BuildContext context, NuTheme theme, NuSizes sizes) {
    return Container(
      height: sizes.row,
      padding: const EdgeInsets.fromLTRB(10, 0, 16, 0),
      decoration: BoxDecoration(
        gradient: theme.gradGlass,
        border: Border.all(color: _baseBorder),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Container(
            width: sizes.row * 0.66,
            height: sizes.row * 0.66,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: theme.gradKey,
              borderRadius: BorderRadius.circular(9),
              boxShadow: [
                BoxShadow(offset: const Offset(0, 3), color: theme.edgeKey),
              ],
            ),
            child: Text('$rank',
                style:
                    theme.label.copyWith(fontSize: 14, color: theme.onSurface)),
          ),
          const SizedBox(width: 12), // --nu-space-3
          Expanded(
            child: Text(
              player,
              style: theme.label.copyWith(fontWeight: FontWeight.normal),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            mode,
            style: theme.caption.copyWith(fontSize: sizes.bodySmall),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(
            width: 44,
            child: Text(
              score,
              textAlign: TextAlign.right,
              style: theme.label.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The small bookmark ribbon (with a star) on a podium card's top-right
/// corner — `design/refs/teal_screens_phone_en.png` panel 2.
class _Ribbon extends StatelessWidget {
  final Color color;
  final Color starColor;
  const _Ribbon({required this.color, required this.starColor});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _RibbonClipper(),
      child: Container(
        width: 22,
        height: 28,
        padding: const EdgeInsets.only(top: 4),
        alignment: Alignment.topCenter,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, Color.lerp(color, Colors.black, 0.25)!],
          ),
        ),
        child: Icon(Icons.star, size: 14, color: starColor),
      ),
    );
  }
}

class _RibbonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(size.width / 2, size.height * 0.78)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
