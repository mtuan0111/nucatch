import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_glass_panel.dart';
import '../widgets/nu_leader_row.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_secondary_button.dart';
import '../widgets/nu_text.dart';
import 'nu_top_score_screen.dart' show NuTopScoreEntry;

const _demoEntry = NuTopScoreEntry(
  name: 'CarryOne',
  mode: 'Medium Mode',
  date: '30/10/2026',
  score: '689',
  isYou: true,
);

/// Top Score detail — one tapped leaderboard record (`design/
/// TEAL_GLOW_CUTOVER_PLAN.md` Phase 2 gap screen; no `design/canvas/
/// TopScoreDetail.dc.html` exists, so this is built from the catalog
/// instead). Mirrors the production `top_score_details_screen.dart`
/// content-for-content: the tapped row re-rendered with [NuLeaderRow], a QR
/// code linking to the record (`secureLink`), and a Share action shown only
/// for the viewer's own record.
///
/// [captureKey] wraps just the row+QR card in a [RepaintBoundary] for
/// sharing — unlike the old screen (which screenshots the whole scaffold
/// body and hides its app bar/share button via `isCapturing` opacity so
/// they don't leak into the image), there's no chrome inside this card to
/// hide, so the real adapter can capture it directly.
///
/// Purely presentational (no BLoC reads) — every value and action comes in
/// through a constructor param, same convention as every other `Nu*`
/// screen; the real app wires a separate adapter around this (not in
/// `lib/design/`).
class NuTopScoreDetailScreen extends StatelessWidget {
  final VoidCallback? onBack;

  /// Already-formatted header title, e.g. "Weekly - Rank 3" — the old
  /// screen's title *is* the period+rank, not a separate subtitle under
  /// "Top Score".
  final String headerTitle;
  final int rank;
  final NuTopScoreEntry entry;
  final String secureLink;
  final GlobalKey? captureKey;
  final bool canShare;
  final VoidCallback? onShare;

  const NuTopScoreDetailScreen({
    super.key,
    this.onBack,
    this.headerTitle = '',
    this.rank = 6,
    this.entry = _demoEntry,
    this.secureLink = '',
    this.captureKey,
    this.canShare = false,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);

    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizes.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuScreenHeader(title: headerTitle, onBack: onBack),
              const SizedBox(height: 12), // --nu-space-3
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: nuContentMaxWidth),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _card(context, t, sizes),
                          if (canShare) ...[
                            const SizedBox(height: 24), // --nu-space-6
                            NuSecondaryButton(
                              label: t.share,
                              icon: Icons.share,
                              onPressed: onShare,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, AppLocalizations t, NuSizes sizes) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    // Smart QR contrast — the backing uses the theme's own raised-surface
    // token (so the card
    // still reads as that theme, not a universal white square), then the
    // module/eye color is whichever of black/white
    // `ThemeData.estimateBrightnessForColor` says reads clearly against that
    // exact backing — the same SDK heuristic Flutter itself uses for
    // choosing legible text/icon color on an arbitrary background, rather
    // than a hand-rolled WCAG ratio. One single color for both eyes and data
    // modules, so there's only ever one contrast check to get right.
    final qrBacking = theme.surfaceBright;
    final qrModuleColor =
        ThemeData.estimateBrightnessForColor(qrBacking) == Brightness.light
            ? Colors.black
            : Colors.white;
    final card = NuGlassPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuLeaderRow(
            rank: rank,
            player: entry.name,
            mode: entry.mode,
            date: entry.date,
            score: entry.score,
            badgeWidth: sizes.topScoreBadgeWidth,
            isYou: entry.isYou,
          ),
          const SizedBox(height: 24), // --nu-space-6
          NuText(t.scanQrToViewDetails,
              variant: NuTextVariant.body, textAlign: TextAlign.center),
          const SizedBox(height: 12), // --nu-space-3
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 180,
              width: 180,
              color: qrBacking,
              padding: const EdgeInsets.all(12),
              child: QrImageView(
                data: secureLink,
                version: QrVersions.auto,
                backgroundColor: Colors.transparent,
                eyeStyle: QrEyeStyle(color: qrModuleColor),
                dataModuleStyle: QrDataModuleStyle(color: qrModuleColor),
                embeddedImage:
                    const AssetImage('assets/images/nuCatch-launcher-512.png'),
                embeddedImageStyle: const QrEmbeddedImageStyle(
                  size: Size(36, 36),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return captureKey == null
        ? card
        : RepaintBoundary(key: captureKey, child: card);
  }
}
