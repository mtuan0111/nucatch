import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart'
    hide
        TopScoreNavCubit,
        TopScoreNavState,
        TopScoreRootState,
        TopScoreDetailState;

import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/helpers/helper.dart';
import 'package:nucatch/helpers/locale_format.dart';
import 'package:nucatch/helpers/progress_trend.dart';
import 'package:nucatch/helpers/run_history.dart';
import 'package:nucatch/helpers/top_score_nav_types.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/models/turn_record_model.dart';

/// Wires the Teal Glow redesign's [NuTopScoreScreen] to this app's real
/// `TurnRecordedListBloc` / `SettingBloc` state — the same period/
/// only-mine filtering the production `TopScoreScreen`
/// (`lib/screens/menu_screens/top_score_screen.dart`) already dispatches,
/// just rendered through the new design.
///
/// `lib/navs/top_score_nav.dart` points real `rootScreenBuilder` traffic
/// here (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 2) — row tap drives the
/// real, scoped `TopScoreNavCubit` to push the detail state, same call old
/// `TopScoreScreen` makes.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuTopScoreScreenWired extends StatefulWidget {
  final VoidCallback? onBack;

  const NuTopScoreScreenWired({super.key, this.onBack});

  @override
  State<NuTopScoreScreenWired> createState() => _NuTopScoreScreenWiredState();
}

const _periods = [RankingPeriod.daily, RankingPeriod.weekly, RankingPeriod.all];

class _NuTopScoreScreenWiredState extends State<NuTopScoreScreenWired> {
  int _periodIndex = 1;
  List<RunEntry> _runs = const [];
  Difficulty _trendDifficulty = Difficulty.easy;

  String? get _currentUserId =>
      AuthServices().currentUser?.uid ?? AuthServices().offlineUserId;

  @override
  void initState() {
    super.initState();
    _loadRuns();
    final onlyMine = context.read<SettingBloc>().state.onlyShowMyRecorded;
    context.read<TurnRecordedListBloc>().add(LoadDataByPeriod(
          period: _periods[_periodIndex],
          userId: onlyMine ? _currentUserId : null,
        ));
  }

  Future<void> _loadRuns() async {
    final runs = await RunHistory.load();
    if (!mounted) return;
    setState(() {
      _runs = runs;
      _trendDifficulty = mostPlayedDifficulty(runs);
    });
  }

  static const _trendDifficulties = [
    Difficulty.easy,
    Difficulty.medium,
    Difficulty.hard,
    Difficulty.extreme,
  ];

  /// "Your progress" — only in the "only my records" view, and only once at
  /// least one run is stored on this device.
  Widget? _progressCard(BuildContext context, AppLocalizations t) {
    if (_runs.isEmpty) return null;
    final trend = computeProgressTrend(_runs, _trendDifficulty);
    final mode = Helper.getTitleFromDifficulty(context, _trendDifficulty);
    String? summary;
    if (trend.hasTrend) {
      final avg = trend.lastAverage!.round().toString();
      final delta = trend.delta;
      summary = delta == null || delta == 0
          ? t.progressAverage(avg)
          : delta > 0
              ? t.progressAverageUp(avg, '$delta')
              : t.progressAverageDown(avg, '${-delta}');
    }
    return NuProgressCard(
      title: t.progressTitle,
      labels: [
        for (final d in _trendDifficulties)
          Helper.getTitleFromDifficulty(context, d),
      ],
      selected: _trendDifficulties.indexOf(_trendDifficulty).clamp(0, 3),
      onSelected: (i) =>
          setState(() => _trendDifficulty = _trendDifficulties[i]),
      scores: trend.scores,
      average: trend.average,
      emptyText: trend.hasTrend
          ? null
          : t.progressNeedRuns('${ProgressTrend.minRuns}', mode),
      summary: summary,
    );
  }

  void _reload({int? periodIndex, bool? onlyMine}) {
    final resolvedIndex = periodIndex ?? _periodIndex;
    final resolvedOnlyMine =
        onlyMine ?? context.read<SettingBloc>().state.onlyShowMyRecorded;
    context.read<TurnRecordedListBloc>().add(LoadDataByPeriod(
          period: _periods[resolvedIndex],
          userId: resolvedOnlyMine ? _currentUserId : null,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocBuilder<SettingBloc, SettingState>(
      builder: (context, settingState) {
        return BlocBuilder<TurnRecordedListBloc, TurnRecordedListState>(
          builder: (context, recordedState) {
            final models = recordedState.listModel;
            return NuTopScoreScreen(
              onBack: widget.onBack,
              periodIndex: _periodIndex,
              onPeriodChanged: (index) {
                setState(() => _periodIndex = index);
                _reload(periodIndex: index);
              },
              showOnlyMine: settingState.onlyShowMyRecorded,
              onShowOnlyMineChanged: (value) {
                context
                    .read<SettingBloc>()
                    .add(ChangedOnlyShowMyRecorded(onlyShowMyRecorded: value));
                _reload(onlyMine: value);
              },
              isLoading: recordedState.isLoading,
              // Empty list -> "Play a round": the same path as Home's
              // Instant Start (`MenuNav` swaps this TopScore page for the
              // play page declaratively; saved difficulty, or Easy first).
              onPlayRound: () => context
                  .read<MenuBloc>()
                  .add(SelectOption(option: MenuOption.instantStart)),
              progress: settingState.onlyShowMyRecorded
                  ? _progressCard(context, t)
                  : null,
              onRowTap: (models == null || models.isEmpty)
                  ? null
                  : (index) =>
                      context.read<TopScoreNavCubit>().showTopScoreDetail(
                            models[index],
                            index + 1,
                            _periods[_periodIndex],
                            settingState.onlyShowMyRecorded,
                          ),
              entries: [
                for (final model in models ?? const <TurnRecordedModel>[])
                  NuTopScoreEntry(
                    name: (model.playedUsername?.isNotEmpty ?? false)
                        ? model.playedUsername!
                        : t.anonymous,
                    mode: Helper.getTitleFromDifficulty(
                        context, model.difficulty),
                    date: formatPlayedAt(context, model.recordedTime),
                    score: formatScore(context, model.point),
                    isYou: _currentUserId != null &&
                        model.firebaseUserId == _currentUserId,
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
