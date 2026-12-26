import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_chip.dart';
import '../widgets/nu_icon_button.dart';
import '../widgets/nu_logo.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_secondary_button.dart';
import '../widgets/nu_text.dart';

/// Home — `design/HANDOFF_teal_glow.md` step 3 /
/// `design/canvas/Home.dc.html` for the exact layout, spacing and per-device
/// sizing (logo + top padding scale smoothly through [NuSizes.logo] /
/// [NuSizes.homePadTop], never a hard per-frame switch).
///
/// One widget, three [NuLayout] branches — `portrait` and `landWide` share
/// the same hero (logo, welcome, tagline, chips); `landCompact` builds its
/// own smaller hero inline on the left, menu on the right. Purely
/// presentational (no BLoC reads) — every value and action comes in through
/// a constructor param, same convention as every other `Nu*` screen; the
/// real app wires a separate adapter around this (not in `lib/design/`).
class NuHomeScreen extends StatelessWidget {
  /// The player's best score, already formatted (e.g. `'980'`); the "Best"
  /// chip is omitted entirely when null (no data yet), not shown as `0`.
  final String? bestScore;

  /// The player's current level, already formatted (e.g. `'3-1'`); the
  /// "Level" chip is omitted entirely when null.
  final String? level;

  /// Localized name of the mode Instant Start will play (the player's saved
  /// choice, e.g. `'Medium Mode'`). Non-null renders one muted
  /// `Continue · {mode}` caption directly under the Instant Start button in
  /// every layout; null (first launch, nothing saved) renders nothing.
  final String? continueMode;

  /// Player Badge (local only): the nickname + glyph shown as one small
  /// chip directly under the welcome line in every layout. Null/empty
  /// [badgeName] renders nothing, so Home looks exactly as without a badge.
  final String? badgeName;
  final IconData? badgeIcon;

  /// Just the version number (e.g. `'2.8.13'`) — [AppLocalizations.version]
  /// supplies the "Version: " wrapper text.
  final String version;

  final VoidCallback? onInstantStart;
  final VoidCallback? onStart;
  final VoidCallback? onTopScore;
  final VoidCallback? onSettings;
  final VoidCallback? onAbout;
  final VoidCallback? onExit;
  final VoidCallback? onRestartTour;

  /// `landWide`-only "Language" icon button (Home.dc.html has no language
  /// picker on the other two branches).
  final VoidCallback? onLanguage;

  /// Optional tour-spotlight [Key]s for the six menu actions — forwarded
  /// onto the equivalent button in whichever branch is active, so the same
  /// key resolves correctly regardless of layout. Left null by every
  /// current caller (the debug preview and the real-app adapter both avoid
  /// colliding with the production menu's own copies of these keys while
  /// both can be mounted at once); wire them once Home actually replaces
  /// the production menu screen.
  final Key? instantStartKey;
  final Key? startKey;
  final Key? topScoreKey;
  final Key? settingsKey;
  final Key? aboutKey;
  final Key? exitKey;

  const NuHomeScreen({
    super.key,
    this.bestScore,
    this.level,
    this.continueMode,
    this.badgeName,
    this.badgeIcon,
    this.version = '',
    this.onInstantStart,
    this.onStart,
    this.onTopScore,
    this.onSettings,
    this.onAbout,
    this.onExit,
    this.onRestartTour,
    this.onLanguage,
    this.instantStartKey,
    this.startKey,
    this.topScoreKey,
    this.settingsKey,
    this.aboutKey,
    this.exitKey,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);

    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            sizes.gutter,
            layout == NuLayout.landCompact ? sizes.gutter : sizes.homePadTop,
            sizes.gutter,
            sizes.gutter,
          ),
          child: switch (layout) {
            NuLayout.portrait => _buildPortrait(context, t, sizes),
            NuLayout.landWide => _buildLandWide(context, t, sizes),
            NuLayout.landCompact => _buildLandCompact(context, t, sizes),
          },
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Shared hero (portrait + landWide): logo, welcome, tagline, chips.
  // ---------------------------------------------------------------------
  Widget _buildHero(BuildContext context, AppLocalizations t, NuSizes sizes) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            if (theme.id == NuThemeId.christmasNewYear)
              NuChristmasLogoBackdrop(logoSize: sizes.logo),
            NuLogo(size: sizes.logo),
          ],
        ),
        const SizedBox(height: 16), // --nu-space-4
        NuText(t.welcome, variant: NuTextVariant.h2),
        ..._badgeChip(),
        const SizedBox(height: 2),
        NuText(
          t.tagline,
          variant: NuTextVariant.body,
          muted: true,
          textAlign: TextAlign.center,
        ),
        // if (bestScore != null || level != null) ...[
        //   const SizedBox(height: 12), // --nu-space-3
        //   Row(
        //     mainAxisSize: MainAxisSize.min,
        //     children: [
        //       if (bestScore != null)
        //         NuChip(
        //           label: t.best,
        //           value: bestScore,
        //           tone: NuChipTone.tertiary,
        //           icon: Icons.star,
        //           iconColor: theme.gold,
        //         ),
        //       if (bestScore != null && level != null) const SizedBox(width: 8),
        //       if (level != null)
        //         NuChip(
        //           label: t.level,
        //           value: level,
        //           tone: NuChipTone.primary,
        //           icon: Icons.access_time,
        //           iconColor: theme.primaryBright,
        //         ),
        //     ],
        //   ),
        // ],
      ],
    );
  }

  /// The player-badge chip under the welcome line — empty when no badge is
  /// set. Appears in place with the rest of the hero (no entrance motion)
  /// and carries no tour key, so no spotlight target moves into it.
  List<Widget> _badgeChip() {
    final name = badgeName;
    if (name == null || name.isEmpty) return const [];
    return [
      const SizedBox(height: 6),
      NuChip(
        key: const ValueKey('home-player-badge'),
        label: name,
        icon: badgeIcon,
        tone: NuChipTone.primary,
      ),
      const SizedBox(height: 4),
    ];
  }

  Widget _buildFooter(
    BuildContext context,
    AppLocalizations t, {
    required bool showCompass,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showCompass) ...[
          NuIconButton(
            icon: Icons.explore,
            semanticLabel: t.tourRestartFromSettings,
            onPressed: onRestartTour,
          ),
          const SizedBox(height: 8),
        ],
        NuText(t.version(version), variant: NuTextVariant.caption, muted: true),
      ],
    );
  }

  /// The `Continue · {mode}` caption under Instant Start — empty when there
  /// is no saved choice. Sits outside the Instant Start widget so the tour
  /// spotlight key keeps wrapping the button alone.
  List<Widget> _continueCaption(AppLocalizations t) {
    final mode = continueMode;
    if (mode == null) return const [];
    return [
      const SizedBox(height: 8), // --nu-space-2
      NuText(
        t.continueWith(mode),
        variant: NuTextVariant.caption,
        muted: true,
        textAlign: TextAlign.center,
      ),
    ];
  }

  // ---------------------------------------------------------------------
  // Portrait (phone, iPhone 6.9, iPad).
  // ---------------------------------------------------------------------
  Widget _buildPortrait(
      BuildContext context, AppLocalizations t, NuSizes sizes) {
    final tablet = nuIsTablet(context);

    return SingleChildScrollView(
      // not overflow

      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          // not overflow
          mainAxisSize: MainAxisSize.min,

          children: [
            _buildHero(context, t, sizes),
            const SizedBox(height: 24), // --nu-space-6
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: nuContentMaxWidth),
              child: Column(
                // not overflow
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  NuPrimaryButton(
                    key: instantStartKey,
                    label: t.instantStart,
                    icon: Icons.sentiment_satisfied_alt,
                    pulse: true,
                    onPressed: onInstantStart,
                  ),
                  ..._continueCaption(t),
                  const SizedBox(
                      height: 20), // --nu-space-4 gap + a --nu-space-1 spacer
                  if (tablet)
                    ..._buildPortraitMenuGrid(t)
                  else
                    ..._buildPortraitMenuStack(t),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildFooter(context, t, showCompass: true),
          ],
        ),
      ),
    );
  }

  /// Phone portrait: every menu action stacked full-width (unchanged from
  /// before tablet portrait got its own grid below).
  List<Widget> _buildPortraitMenuStack(AppLocalizations t) => [
        NuSecondaryButton(
          key: startKey,
          label: t.start,
          icon: Icons.play_arrow,
          onPressed: onStart,
        ),
        const SizedBox(height: 16),
        NuSecondaryButton(
          key: topScoreKey,
          label: t.topScore,
          icon: Icons.emoji_events,
          onPressed: onTopScore,
        ),
        const SizedBox(height: 16),
        NuSecondaryButton(
          key: settingsKey,
          label: t.settings,
          icon: Icons.settings,
          onPressed: onSettings,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: NuSecondaryButton(
                key: aboutKey,
                label: t.about,
                icon: Icons.info_outline,
                onPressed: onAbout,
              ),
            ),
            const SizedBox(width: 12), // --nu-space-3
            Expanded(
              child: NuSecondaryButton(
                key: exitKey,
                label: t.exit,
                icon: Icons.logout,
                onPressed: onExit,
              ),
            ),
          ],
        ),
      ];

  /// Tablet portrait (ipad13): Start/Top Score/Settings in one 3-wide row and
  /// About/Exit in a second row, same row treatment [_buildLandWide] already
  /// uses — `design/refs/alternates/cosmic_screens_ipad13_en_v2.jpg`'s Home
  /// panel shows this grid, not phone's full-width stack. The trailing empty
  /// `Expanded` under About/Exit keeps both rows' columns aligned instead of
  /// stretching the two buttons to fill the full row width.
  List<Widget> _buildPortraitMenuGrid(AppLocalizations t) => [
        Row(
          children: [
            Expanded(
              child: NuSecondaryButton(
                key: startKey,
                label: t.start,
                icon: Icons.play_arrow,
                onPressed: onStart,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: NuSecondaryButton(
                key: topScoreKey,
                label: t.topScore,
                icon: Icons.emoji_events,
                onPressed: onTopScore,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: NuSecondaryButton(
                key: settingsKey,
                label: t.settings,
                icon: Icons.settings,
                onPressed: onSettings,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: NuSecondaryButton(
                key: aboutKey,
                label: t.about,
                icon: Icons.info_outline,
                onPressed: onAbout,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: NuSecondaryButton(
                key: exitKey,
                label: t.exit,
                icon: Icons.logout,
                onPressed: onExit,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(child: SizedBox.shrink()),
          ],
        ),
      ];

  // ---------------------------------------------------------------------
  // Landscape wide (Android 10" landscape, iPad landscape).
  // ---------------------------------------------------------------------
  Widget _buildLandWide(
      BuildContext context, AppLocalizations t, NuSizes sizes) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHero(context, t, sizes),
          const SizedBox(height: 24), // --nu-space-6
          SizedBox(
            width: sizes.buttonPrimary * 7.5,
            child: NuPrimaryButton(
              key: instantStartKey,
              label: t.instantStart,
              icon: Icons.sentiment_satisfied_alt,
              pulse: true,
              onPressed: onInstantStart,
            ),
          ),
          ..._continueCaption(t),
          const SizedBox(height: 20), // --nu-space-5
          SizedBox(
            width: sizes.buttonSecondary * 13,
            child: Row(
              children: [
                Expanded(
                  child: NuSecondaryButton(
                    key: startKey,
                    label: t.start,
                    icon: Icons.play_arrow,
                    onPressed: onStart,
                  ),
                ),
                const SizedBox(width: 16), // --nu-space-4
                Expanded(
                  child: NuSecondaryButton(
                    key: topScoreKey,
                    label: t.topScore,
                    icon: Icons.emoji_events,
                    onPressed: onTopScore,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: NuSecondaryButton(
                    key: settingsKey,
                    label: t.settings,
                    icon: Icons.settings,
                    onPressed: onSettings,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16), // --nu-space-4
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: sizes.buttonSecondary * 4.2,
                child: NuSecondaryButton(
                  key: aboutKey,
                  label: t.about,
                  icon: Icons.info_outline,
                  onPressed: onAbout,
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: sizes.buttonSecondary * 4.2,
                child: NuSecondaryButton(
                  key: exitKey,
                  label: t.exit,
                  icon: Icons.logout,
                  onPressed: onExit,
                ),
              ),
              const SizedBox(width: 16),
              NuIconButton(
                icon: Icons.language,
                semanticLabel: 'Language',
                onPressed: onLanguage,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildFooter(context, t, showCompass: false),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Landscape compact (phone landscape): hero left, menu right.
  // ---------------------------------------------------------------------
  Widget _buildLandCompact(
      BuildContext context, AppLocalizations t, NuSizes sizes) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    if (theme.id == NuThemeId.christmasNewYear)
                      NuChristmasLogoBackdrop(logoSize: sizes.logo),
                    NuLogo(size: sizes.logo),
                  ],
                ),
                const SizedBox(height: 8), // --nu-space-2
                NuText(t.welcome, variant: NuTextVariant.h2),
                ..._badgeChip(),
                const SizedBox(height: 2),
                NuText(
                  t.tagline,
                  variant: NuTextVariant.body,
                  muted: true,
                  textAlign: TextAlign.center,
                ),
                // if (bestScore != null || level != null) ...[
                //   const SizedBox(height: 8),
                //   Row(
                //     mainAxisSize: MainAxisSize.min,
                //     children: [
                //       if (bestScore != null)
                //         NuChip(
                //           label: t.best,
                //           value: bestScore,
                //           tone: NuChipTone.tertiary,
                //           icon: Icons.star,
                //           iconColor: theme.gold,
                //         ),
                //       if (bestScore != null && level != null)
                //         const SizedBox(width: 8),
                //       if (level != null)
                //         NuChip(
                //           label: t.level,
                //           value: level,
                //           tone: NuChipTone.primary,
                //           icon: Icons.access_time,
                //           iconColor: theme.primaryBright,
                //         ),
                //     ],
                //   ),
                // ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 24), // --nu-space-6
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NuPrimaryButton(
                  key: instantStartKey,
                  label: t.instantStart,
                  icon: Icons.sentiment_satisfied_alt,
                  pulse: true,
                  onPressed: onInstantStart,
                ),
                ..._continueCaption(t),
                const SizedBox(height: 14), // --nu-space-3 gap + 2px spacer
                Row(
                  children: [
                    Expanded(
                      child: NuSecondaryButton(
                        key: startKey,
                        label: t.start,
                        icon: Icons.play_arrow,
                        iconSize: 15,
                        onPressed: onStart,
                      ),
                    ),
                    const SizedBox(width: 12), // --nu-space-3
                    Expanded(
                      child: NuSecondaryButton(
                        key: topScoreKey,
                        label: t.topScore,
                        icon: Icons.emoji_events,
                        iconSize: 15,
                        onPressed: onTopScore,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: NuSecondaryButton(
                        key: settingsKey,
                        label: t.settings,
                        icon: Icons.settings,
                        iconSize: 15,
                        onPressed: onSettings,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NuSecondaryButton(
                        key: aboutKey,
                        label: t.about,
                        icon: Icons.info_outline,
                        iconSize: 15,
                        onPressed: onAbout,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                NuSecondaryButton(
                  key: exitKey,
                  label: t.exit,
                  icon: Icons.logout,
                  iconSize: 15,
                  onPressed: onExit,
                ),
                const SizedBox(height: 12),
                NuText(
                  t.version(version),
                  variant: NuTextVariant.caption,
                  muted: true,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
