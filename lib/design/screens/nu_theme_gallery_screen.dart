import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nu_reduce_motion.dart';
import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_motion.dart';
import '../theme/nu_theme.dart';
import '../theme/nu_theme_id.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_link_button.dart';
import '../widgets/nu_panel.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_theme_preview_card.dart';
import '../widgets/nu_theme_preview_pane.dart';

const List<NuThemeId> _defaultRegular = [
  NuThemeId.tealGlow,
  NuThemeId.neonArcade,
  NuThemeId.clayToy,
  NuThemeId.cosmic,
  NuThemeId.retroPixel,
  NuThemeId.boldSwiss,
  NuThemeId.doodleNotebook,
  NuThemeId.holoHud,
];

const List<NuThemeId> _defaultSeasonal = [
  NuThemeId.christmasNewYear,
  NuThemeId.lunarNewYear,
];

/// Theme Gallery (`.agents/specs/theme-gallery-ui-spec.md` §3): a grid of
/// static [NuThemePreviewCard]s (regular themes, then a "Seasonal" group),
/// and — swapped in place, not pushed — a large live [NuThemePreviewPane]
/// with Apply / Back for the tapped theme.
///
/// Purely presentational (no BLoC reads): the only state held here is the
/// UI-local "which theme is being previewed" ([NuThemeId]? `_previewId`).
/// [onApply] is called with the previewed id; this screen never persists or
/// switches the theme itself — [currentThemeId] arrives updated from the
/// caller afterwards. All chrome renders in the ambient (current) theme.
///
/// The grid <-> preview swap fades + scales (0.97 -> 1) in place
/// (minimalism: no hero / shared-element travel, no slide); instant under
/// reduced motion.
class NuThemeGalleryScreen extends StatefulWidget {
  final NuThemeId currentThemeId;

  /// Localized display name for every id in [regularThemeIds] and
  /// [seasonalThemeIds].
  final Map<NuThemeId, String> themeLabels;
  final List<NuThemeId> regularThemeIds;
  final List<NuThemeId> seasonalThemeIds;

  /// The seasonal theme whose event window is open today, or null. Must be
  /// null exactly when [activeSeasonEnd] is.
  final NuThemeId? activeSeasonThemeId;

  /// The last day (inclusive) of [activeSeasonThemeId]'s window.
  final DateTime? activeSeasonEnd;

  /// Header back in grid state (pops the gallery route).
  final VoidCallback? onBack;

  /// Apply tapped in the preview.
  final ValueChanged<NuThemeId>? onApply;

  /// Opens straight into the preview of this id (tests / design previews).
  final NuThemeId? initialPreviewId;

  const NuThemeGalleryScreen({
    super.key,
    required this.currentThemeId,
    required this.themeLabels,
    this.regularThemeIds = _defaultRegular,
    this.seasonalThemeIds = _defaultSeasonal,
    this.activeSeasonThemeId,
    this.activeSeasonEnd,
    this.onBack,
    this.onApply,
    this.initialPreviewId,
  }) : assert((activeSeasonThemeId == null) == (activeSeasonEnd == null),
            'activeSeasonThemeId and activeSeasonEnd go together');

  @override
  State<NuThemeGalleryScreen> createState() => _NuThemeGalleryScreenState();
}

class _NuThemeGalleryScreenState extends State<NuThemeGalleryScreen> {
  NuThemeId? _previewId;

  @override
  void initState() {
    super.initState();
    _previewId = widget.initialPreviewId;
  }

  String _labelOf(NuThemeId id) => widget.themeLabels[id] ?? id.name;

  void _openPreview(NuThemeId id) => setState(() => _previewId = id);

  void _backToGrid() => setState(() => _previewId = null);

  void _apply(NuThemeId id) {
    widget.onApply?.call(id);
    _backToGrid();
  }

  @override
  Widget build(BuildContext context) {
    final motion = Theme.of(context).extension<NuMotion>()!;
    final sizes = NuSizes.resolve(context);
    final reduceMotion = nuReduceMotion(context);
    final previewId = _previewId;

    return PopScope(
      canPop: previewId == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _previewId != null) _backToGrid();
      },
      child: NuBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(sizes.gutter),
            child: AnimatedSwitcher(
              duration: reduceMotion ? Duration.zero : motion.screen,
              switchInCurve: motion.screenCurve,
              switchOutCurve: motion.screenCurve,
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [...previous, if (current != null) current],
              ),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.97, end: 1).animate(animation),
                  child: child,
                ),
              ),
              child: previewId == null
                  ? KeyedSubtree(
                      key: const ValueKey<String>('nu-theme-gallery-grid'),
                      child: _buildGrid(context),
                    )
                  : KeyedSubtree(
                      key: ValueKey<NuThemeId>(previewId),
                      child: _buildPreview(context, previewId),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context).extension<NuTheme>()!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);
    final isPortrait = layout == NuLayout.portrait;
    final columns = (isPortrait && !nuIsTablet(context)) ? 2 : 3;

    SliverGridDelegate delegate() => SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 12, // --nu-space-3
          crossAxisSpacing: 12,
          childAspectRatio: 0.82,
        );

    Widget card(NuThemeId id) {
      final label = _labelOf(id);
      final selected = id == widget.currentThemeId;
      return NuThemePreviewCard(
        key: ValueKey<NuThemeId>(id),
        themeId: id,
        label: label,
        selected: selected,
        semanticsLabel: selected
            ? t.themeCardSelected(label)
            : t.themeCardNotSelected(label),
        seasonChipLabel:
            id == widget.activeSeasonThemeId ? t.themeStatusInSeason : null,
        onTap: () => _openPreview(id),
      );
    }

    final groupLabel = t.themeGallerySeasonal;
    final seasonId = widget.activeSeasonThemeId;
    final seasonEnd = widget.activeSeasonEnd;

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (seasonId != null && seasonEnd != null) ...[
          NuPanel(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.celebration_outlined,
                    size: 18, color: theme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.themeSeasonBanner(_labelOf(seasonId), seasonEnd),
                    style: theme.body.copyWith(color: theme.onSurface),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverGrid(
                gridDelegate: delegate(),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => card(widget.regularThemeIds[i]),
                  childCount: widget.regularThemeIds.length,
                ),
              ),
              if (widget.seasonalThemeIds.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 12),
                    child: Text(
                      theme.labelUppercase
                          ? groupLabel.toUpperCase()
                          : groupLabel,
                      style:
                          theme.label.copyWith(color: theme.onSurfaceVariant),
                    ),
                  ),
                ),
                SliverGrid(
                  gridDelegate: delegate(),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => card(widget.seasonalThemeIds[i]),
                    childCount: widget.seasonalThemeIds.length,
                  ),
                ),
              ],
              SliverToBoxAdapter(child: SizedBox(height: sizes.gutter)),
            ],
          ),
        ),
      ],
    );

    if (isPortrait) {
      content = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: nuContentMaxWidth),
          child: content,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NuScreenHeader(title: t.themeGalleryTitle, onBack: widget.onBack),
        const SizedBox(height: 12), // --nu-space-3
        Expanded(child: content),
      ],
    );
  }

  Widget _buildPreview(BuildContext context, NuThemeId id) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);
    final isCurrent = id == widget.currentThemeId;
    final compact = resolveNuLayout(context) == NuLayout.landCompact;

    Widget buttons(double width) => SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuPrimaryButton(
                key: const ValueKey<String>('nu-theme-gallery-apply'),
                label: t.themeApply,
                icon: Icons.check,
                onPressed: isCurrent ? null : () => _apply(id),
              ),
              const SizedBox(height: 8),
              NuLinkButton(
                key: const ValueKey<String>('nu-theme-gallery-back'),
                label: t.themeGalleryBack,
                onPressed: _backToGrid,
              ),
            ],
          ),
        );

    final pane = NuThemePreviewPane(themeId: id, isCurrent: isCurrent);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NuScreenHeader(title: _labelOf(id), onBack: _backToGrid),
        const SizedBox(height: 12),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // R15: Apply and Back share this one width.
              final buttonWidth =
                  math.min(sizes.gameOverCtaWidth + 40, constraints.maxWidth);
              if (compact) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: Center(child: pane)),
                    const SizedBox(width: 12),
                    Center(child: buttons(buttonWidth)),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: Center(child: pane)),
                  const SizedBox(height: 12),
                  Center(child: buttons(buttonWidth)),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
