import 'package:flutter/material.dart';
import 'package:skeleton_core/skeleton_core.dart'
    hide
        TopScoreNavCubit,
        TopScoreNavState,
        TopScoreRootState,
        TopScoreDetailState;

import 'package:nucatch/blocs/objects/turnRecorded/turn_recorded_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecorded/turn_recorded_event.dart';
import 'package:nucatch/blocs/objects/turnRecorded/turn_recorded_state.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/extension.dart';
import 'package:nucatch/helpers/helper.dart';
import 'package:nucatch/helpers/locale_format.dart';
import 'package:nucatch/helpers/top_score_nav_types.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Wires the Teal Glow redesign's [NuTopScoreDetailScreen] to this app's
/// real `TurnRecordedBloc` / `UserBloc` / `TopScoreNavCubit` state and
/// sharing action — the same state and actions the production
/// `TopScoreDetailScreen`
/// (`lib/screens/menu_screens/top_score_details_screen.dart`) already
/// reads/dispatches, just rendered through the new design.
///
/// `lib/navs/top_score_nav.dart` points real `detailScreenBuilder` traffic
/// here (`design/TEAL_GLOW_CUTOVER_PLAN.md` Phase 2) — Top Score detail had
/// no redesign before this, so there is no "old screen" left to compare
/// against. Keeps the scoped `TurnRecordedBloc` the nav already provides
/// per tapped record.
///
/// Lives under `lib/screens/` rather than `lib/design/` because it reads
/// real BLoCs — `lib/design/` stays a parallel system with no real app
/// state, same boundary `NuHomeScreenWired` already draws.
class NuTopScoreDetailScreenWired extends StatefulWidget {
  final NucatchTopScoreDetailState detailState;

  const NuTopScoreDetailScreenWired({super.key, required this.detailState});

  @override
  State<NuTopScoreDetailScreenWired> createState() =>
      _NuTopScoreDetailScreenWiredState();
}

class _NuTopScoreDetailScreenWiredState
    extends State<NuTopScoreDetailScreenWired> {
  final GlobalKey _captureKey = GlobalKey();
  final AuthServices _authServices = AuthServices();

  String? get _currentUserId =>
      _authServices.currentUser?.uid ?? _authServices.offlineUserId;

  bool get _isCurrentUser =>
      _currentUserId != null &&
      widget.detailState.record.firebaseUserId == _currentUserId;

  String _periodText(AppLocalizations t) {
    switch (widget.detailState.period) {
      case RankingPeriod.daily:
        return t.daily;
      case RankingPeriod.weekly:
        return t.weekly;
      case RankingPeriod.all:
        return t.allTime;
    }
  }

  void _share(AppLocalizations t, UserState userState) {
    final model = widget.detailState.record;
    final shareMessage = userState.username == null
        ? t.messageSharePlayedLeaderBodyAnonymousBody(
            model.point, model.recordedTime.formatClient())
        : t.messageSharePlayedLeaderBody(userState.username!, model.point,
            model.recordedTime.formatClient());
    final shareSubject = userState.username == null
        ? t.messageSharePlayedLeaderSubject
        : t.messageSharePlayedLeaderSubjectWithUsername(userState.username!);
    context.read<TurnRecordedBloc>().add(ShareEvent(
          message: shareMessage,
          subject: shareSubject,
          objectKey: _captureKey,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final model = widget.detailState.record;
    final rank = widget.detailState.ranking;
    final userState = context.watch<UserBloc>().state;

    return BlocBuilder<TurnRecordedBloc, TurnRecordedState>(
      builder: (context, state) {
        return NuTopScoreDetailScreen(
          onBack: () => context.read<TopScoreNavCubit>().showTopScore(),
          headerTitle:
              '${_periodText(t)} - ${coreLang(context).rank} ${rank ?? ''}',
          rank: rank ?? 0,
          entry: NuTopScoreEntry(
            name: (model.playedUsername?.isNotEmpty ?? false)
                ? model.playedUsername!
                : t.anonymous,
            mode: Helper.getTitleFromDifficulty(context, model.difficulty),
            date: formatPlayedAt(context, model.recordedTime),
            score: formatScore(context, model.point),
            isYou: _isCurrentUser,
          ),
          secureLink: state.secureLink,
          captureKey: _captureKey,
          canShare: _isCurrentUser,
          onShare: _isCurrentUser ? () => _share(t, userState) : null,
        );
      },
    );
  }
}
