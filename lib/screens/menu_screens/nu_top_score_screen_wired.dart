import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart';

import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/extension.dart';
import 'package:nucatch/helpers/helper.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/models/turn_record_model.dart';

/// Wires the Teal Glow redesign's [NuTopScoreScreen] to this app's real
/// `TurnRecordedListBloc` / `SettingBloc` state — the same period/
/// only-mine filtering the production `TopScoreScreen`
/// (`lib/screens/menu_screens/top_score_screen.dart`) already dispatches,
/// just rendered through the new design.
///
/// Reachable only from the `kDebugMode` design preview
/// (`NuPreviewMenuScreen`'s "Top Score (live)" entry) — `lib/navs/
/// menu_nav.dart` still points production traffic at the real
/// `TopScoreScreen`. Same "wire but don't switch" boundary as
/// `NuHomeScreenWired`/`NuGameOverScreenWired`.
///
/// Row tap has no real destination here: the production detail screen is
/// only reachable through the real, scoped `TopScoreNavCubit`
/// (`lib/navs/menu_nav.dart`), not ambient app-wide — so rows render
/// read-only, same "no destination, leave unwired" call as Game Over's
/// "Difficulty Setting" button.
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

  String? get _currentUserId =>
      AuthServices().currentUser?.uid ?? AuthServices().offlineUserId;

  @override
  void initState() {
    super.initState();
    final onlyMine = context.read<SettingBloc>().state.onlyShowMyRecorded;
    context.read<TurnRecordedListBloc>().add(LoadDataByPeriod(
          period: _periods[_periodIndex],
          userId: onlyMine ? _currentUserId : null,
        ));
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
              entries: [
                for (final model in models ?? const <TurnRecordedModel>[])
                  NuTopScoreEntry(
                    name: (model.playedUsername?.isNotEmpty ?? false)
                        ? model.playedUsername!
                        : t.anonymous,
                    mode: Helper.getTitleFromDifficulty(
                        context, model.difficulty),
                    date: model.recordedTime.formatClient(),
                    score: '${model.point}',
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
