import 'dart:io';

import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';

import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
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
      case NuThemeId.tealGlow:
        return _buildTealGlow(context, theme);
      default:
        throw UnimplementedError(
            'NuLeaderRow for ${theme.id} is not implemented yet.');
    }
  }

  Widget _buildTealGlow(BuildContext context, NuTheme theme) {
    final sizes = NuSizes.resolve(context);
    final semanticsLabel = '$rank. $player, $mode, $date, $score';
    final content =
        rank <= 3 ? _podium(theme, sizes) : _plain(context, theme, sizes);

    return Semantics(
      label: semanticsLabel,
      child: LiquidGlassLens(
        opacity: 1,
        style: LiquidGlassStyle(
            color: Colors.black38,
            blur: 1,
            magnification: 1.2,
            shape: LiquidGlassShape(
              cornerRadius: rank <= 3 ? theme.radiusCard : 999,
            ),
            // if Android, use liteGlass
            liteGlass: Platform.isAndroid),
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

  Widget _podium(NuTheme theme, NuSizes sizes) {
    final (bg, border, kind) = switch (rank) {
      1 => (_r1Bg, _r1Border, NuRankBadgeKind.one),
      2 => (_r2Bg, _r2Border, NuRankBadgeKind.two),
      _ => (_r3Bg, _r3Border, NuRankBadgeKind.three),
    };
    return Container(
      height: sizes.podium,
      padding: const EdgeInsets.fromLTRB(2, 0, 14, 0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: bg.colors,
        ),
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(theme.radiusCard),
      ),
      child: Row(
        children: [
          NuRankBadge(kind: kind, width: badgeWidth),
          const SizedBox(width: 8), // --nu-space-2
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player,
                  style: theme.body.copyWith(
                      fontSize: sizes.titleSmall, fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '$mode · $date',
                  style: theme.caption.copyWith(fontSize: sizes.bodySmall),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star, size: 18, color: theme.gold),
              const SizedBox(width: 4), // --nu-space-1
              Text(
                score,
                style: theme.display.copyWith(
                  fontSize: 26,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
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
