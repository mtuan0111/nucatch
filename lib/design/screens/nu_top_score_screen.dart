import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../layout/nu_breakpoints.dart';
import '../theme/nu_theme.dart';
import '../widgets/nu_background.dart';
import '../widgets/nu_glass_panel.dart';
import '../widgets/nu_leader_row.dart';
import '../widgets/nu_primary_button.dart';
import '../widgets/nu_screen_header.dart';
import '../widgets/nu_tabs.dart';
import '../widgets/nu_text.dart';
import '../widgets/nu_toggle.dart';

/// One leaderboard entry for [NuTopScoreScreen] — already-formatted display
/// values, no model/BLoC types leaking into `lib/design/` (the real app
/// wires a separate adapter around this, not in here).
class NuTopScoreEntry {
  final String name;
  final String mode;
  final String date;
  final String score;
  final bool isYou;

  const NuTopScoreEntry({
    required this.name,
    required this.mode,
    this.date = '',
    required this.score,
    this.isYou = false,
  });
}

const _demoEntries = [
  NuTopScoreEntry(
      name: 'NumNinja', mode: 'Extreme Mode', date: '31/10/2026', score: '980'),
  NuTopScoreEntry(
      name: 'QuickAdd', mode: 'Hard Mode', date: '30/10/2026', score: '915'),
  NuTopScoreEntry(
      name: 'MathMaven', mode: 'Medium Mode', date: '30/10/2026', score: '870'),
  NuTopScoreEntry(name: 'SumSprinter', mode: 'Medium Mode', score: '806'),
  NuTopScoreEntry(name: 'DigitDynamo', mode: 'Medium Mode', score: '742'),
  NuTopScoreEntry(
      name: 'CarryOne', mode: 'Medium Mode', score: '689', isYou: true),
  NuTopScoreEntry(name: 'CountOn', mode: 'Hard Mode', score: '604'),
  NuTopScoreEntry(name: 'TenFrame', mode: 'Easy Mode', score: '551'),
];

/// Top score — `design/HANDOFF_teal_glow.md` step 6 /
/// `design/canvas/TopScore.dc.html` for the exact layout, spacing and
/// per-device badge width ([NuSizes.topScoreBadgeWidth]).
///
/// One widget, two branches — `portrait` stacks everything in one
/// `.nu-content`-capped column; `landWide`/`landCompact` keep the header/
/// tabs/toggle on top and flow the rows into 2 columns (`landCompact` also
/// hides the caption — there's no room for it). Purely presentational (no
/// BLoC reads) — every value and action comes in through a constructor
/// param, same convention as every other `Nu*` screen; the real app wires a
/// separate adapter around this (not in `lib/design/`).
class NuTopScoreScreen extends StatelessWidget {
  final VoidCallback? onBack;
  final int periodIndex;
  final ValueChanged<int>? onPeriodChanged;
  final bool showOnlyMine;
  final ValueChanged<bool>? onShowOnlyMineChanged;
  final List<NuTopScoreEntry> entries;
  final bool isLoading;

  /// Non-null shows an error state instead of [entries] (already a
  /// user-facing, localized string — no exception types in `lib/design/`).
  final String? errorMessage;
  final void Function(int index)? onRowTap;

  /// "Your Progress" card, shown under the controls (portrait and wide
  /// landscape; hidden on compact landscape where there's no room). Null
  /// shows nothing.
  final Widget? progress;

  /// "Play a round" on the empty-list state (no error, not loading, zero
  /// [entries]) — the host wires it to the same path as Home's Instant
  /// Start. Null keeps the text-only empty state.
  final VoidCallback? onPlayRound;

  const NuTopScoreScreen({
    super.key,
    this.onBack,
    this.periodIndex = 1,
    this.onPeriodChanged,
    this.showOnlyMine = false,
    this.onShowOnlyMineChanged,
    this.entries = _demoEntries,
    this.isLoading = false,
    this.errorMessage,
    this.onRowTap,
    this.progress,
    this.onPlayRound,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final sizes = NuSizes.resolve(context);
    final layout = resolveNuLayout(context);

    return NuBackground(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sizes.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NuScreenHeader(title: t.topScore, onBack: onBack),
              const SizedBox(height: 12), // --nu-space-3
              Expanded(
                child: layout == NuLayout.portrait
                    ? _buildPortrait(context, t, sizes, layout)
                    : _buildLandscape(context, t, sizes, layout),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _controls(BuildContext context, AppLocalizations t, bool showCaption) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NuTabs(
          items: [t.daily, t.weekly, t.allTime],
          selected: periodIndex,
          onChanged: onPeriodChanged,
          ariaLabel: t.topScore,
        ),
        const SizedBox(height: 12), // --nu-space-3
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            NuToggle(value: showOnlyMine, onChanged: onShowOnlyMineChanged),
            const SizedBox(width: 12), // --nu-space-3
            Flexible(
              child: Text(t.onlyShowMyRecorded,
                  style: Theme.of(context).extension<NuTheme>()!.body),
            ),
          ],
        ),
        if (showCaption) ...[
          const SizedBox(height: 8), // --nu-space-2
          NuText(
            t.weeklyDescription,
            variant: NuTextVariant.caption,
            muted: true,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildPortrait(BuildContext context, AppLocalizations t, NuSizes sizes,
      NuLayout layout) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: nuContentMaxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _controls(context, t, true),
            const SizedBox(height: 16), // --nu-space-4
            if (progress != null) ...[
              progress!,
              const SizedBox(height: 16), // --nu-space-4
            ],
            Expanded(child: _list(context, t, sizes, twoColumn: false)),
          ],
        ),
      ),
    );
  }

  Widget _buildLandscape(BuildContext context, AppLocalizations t,
      NuSizes sizes, NuLayout layout) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _controls(context, t, layout != NuLayout.landCompact),
        const SizedBox(height: 16), // --nu-space-4
        if (progress != null && layout != NuLayout.landCompact) ...[
          progress!,
          const SizedBox(height: 16), // --nu-space-4
        ],
        Expanded(child: _list(context, t, sizes, twoColumn: true)),
      ],
    );
  }

  Widget _list(BuildContext context, AppLocalizations t, NuSizes sizes,
      {required bool twoColumn}) {
    if (errorMessage != null) {
      return _StateMessage(message: errorMessage!);
    }
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (entries.isEmpty) {
      return _StateMessage(
        message: t.noScoresYet,
        actionLabel: onPlayRound == null ? null : t.playARound,
        onAction: onPlayRound,
      );
    }

    final rows = <Widget>[
      for (var i = 0; i < entries.length; i++) _entryRow(sizes, i),
    ];

    if (!twoColumn) {
      return ListView.separated(
        itemCount: rows.length,
        separatorBuilder: (_, i) => SizedBox(height: i == 2 ? 14 : 8),
        itemBuilder: (_, i) => rows[i],
      );
    }

    return SingleChildScrollView(
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 24.0; // --nu-space-6
          final itemWidth = (constraints.maxWidth - gap) / 2;
          return Wrap(
            spacing: gap,
            runSpacing: 8, // --nu-space-2
            children: [
              for (final row in rows) SizedBox(width: itemWidth, child: row),
            ],
          );
        },
      ),
    );
  }

  Widget _entryRow(NuSizes sizes, int i) {
    final e = entries[i];
    final row = NuLeaderRow(
      rank: i + 1,
      player: e.name,
      mode: e.mode,
      date: e.date,
      score: e.score,
      badgeWidth: sizes.topScoreBadgeWidth,
      isYou: e.isYou,
    );
    if (onRowTap == null) return row;
    return GestureDetector(onTap: () => onRowTap!(i), child: row);
  }
}

/// Same cap as [NuDialog]'s card — keeps the message and its button one
/// shared width (rule R15) instead of the button stretching across a wide
/// landscape list area.
const double _stateMessageMaxWidth = 420;

class _StateMessage extends StatelessWidget {
  final String message;

  /// Optional single action under [message]; both null shows text only.
  final String? actionLabel;
  final VoidCallback? onAction;

  const _StateMessage({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    if (label == null) {
      return Center(
        child: NuGlassPanel(
          child: NuText(message, variant: NuTextVariant.caption, muted: true),
        ),
      );
    }
    // Scrollable so the text + button never overflow a short list area
    // (compact landscape), while still centred when there is room.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: _stateMessageMaxWidth),
              child: NuGlassPanel(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    NuText(
                      message,
                      variant: NuTextVariant.caption,
                      muted: true,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12), // --nu-space-3
                    NuPrimaryButton(
                      label: label,
                      icon: Icons.play_arrow,
                      size: NuButtonSize.compact,
                      onPressed: onAction,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
