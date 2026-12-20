import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_gameplay_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_pick_right_gameplay_screen_wired.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show AudioBloc, SettingBloc, SettingEvent, SettingState, VibrationBloc;

/// Level-Up Moment wired adapters (spec §9.9): the token bumps exactly once
/// per `isAbleToLevelUp` rising edge, carries the NEW level, and never
/// bumps while the in-game tutorial runs.

class _SilentAudio implements AudioBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SilentVibration implements VibrationBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// A `SettingBloc` stand-in with no SharedPreferences/audio plugin access —
/// the adapters only `BlocBuilder` it for the pause dialog's toggles.
class _StubSettingBloc extends Bloc<SettingEvent, SettingState>
    implements SettingBloc {
  _StubSettingBloc() : super(SettingState());

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// A `TurnRecordedListBloc` stand-in: the adapters dispatch
/// `LoadDataByPeriod` on entry (Best-Run Chase); this one ignores it and
/// never emits, so the chase stays off and this file's level-up assertions
/// are unaffected.
class _StubRecordedListBloc
    extends Bloc<TurnRecordedListEvent, TurnRecordedListState>
    implements TurnRecordedListBloc {
  _StubRecordedListBloc() : super(TurnRecordedListState(numberOfTopBoard: 20)) {
    on<TurnRecordedListEvent>((_, __) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

const _easy = DifficultyModel(
  difficulty: Difficulty.easy,
  pointEachTurn: 10,
  timeLimitPerTurn: 20,
  numberOfCharacters: 1,
); // numberTurnEachLevel = 3

const _pickRight = DifficultyModel(
  difficulty: Difficulty.pickRight,
  pointEachTurn: 10,
  timeLimitPerTurn: 20,
  numberOfCharacters: 1,
);

Widget _wrap(TurnBloc bloc, Widget child) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<TurnBloc>.value(value: bloc),
        BlocProvider<SettingBloc>(create: (_) => _StubSettingBloc()),
        BlocProvider<TutorialCubit>(create: (_) => TutorialCubit()),
        BlocProvider<TurnRecordedListBloc>(
            create: (_) => _StubRecordedListBloc()),
      ],
      child: child,
    ),
  );
}

void main() {
  for (final pickRight in [false, true]) {
    final mode = pickRight ? 'Pick Right' : 'Regular';

    testWidgets('$mode: one bump per level rise, never in the tutorial',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bloc = TurnBloc(
        TurnState(
          level: 1,
          difficultyModel: pickRight ? _pickRight : _easy,
          status: TurnStatus.rest,
          lifeRemaining: 3,
        ),
        audioBloc: _SilentAudio(),
        vibrationBloc: _SilentVibration(),
      );
      addTearDown(bloc.close);

      await tester.pumpWidget(_wrap(
        bloc,
        pickRight
            ? const NuPickRightGameplayScreenWired()
            : const NuGameplayScreenWired(),
      ));
      await tester.pump();

      NuGameplayScreen screen() =>
          tester.widget<NuGameplayScreen>(find.byType(NuGameplayScreen));
      Future<void> emit(TurnState s) async {
        bloc.emit(s);
        await tester.pump();
      }

      expect(screen().levelUpToken, 0);

      // Two ordinary correct answers: no beat.
      await emit(bloc.state.copyWith(timesCorrect: 1, comboCount: 1));
      await emit(bloc.state.copyWith(timesCorrect: 2, comboCount: 2));
      expect(screen().levelUpToken, 0);

      // The level-completing answer: combo first (timesCorrect not yet
      // bumped), then timesCorrect + the +1 life in one emit — the edge.
      await emit(bloc.state.copyWith(comboCount: 3));
      expect(screen().levelUpToken, 0);
      await emit(bloc.state.copyWith(timesCorrect: 3, lifeRemaining: 4));
      expect(screen().levelUpToken, 1);
      expect(screen().levelUpLevel, 2);

      // Further emits of the same answer (point, held state): no re-bump.
      await emit(bloc.state.copyWith(point: 30));
      await emit(bloc.state.copyWith(status: TurnStatus.playing));
      expect(screen().levelUpToken, 1);

      // SetLevel(level + 1) resets timesCorrect: still one bump.
      await emit(bloc.state.copyWith(level: 2, timesCorrect: 0));
      expect(screen().levelUpToken, 1);
      expect(screen().levelUpLevel, 2);

      // The next level's completion bumps again with the next level.
      await emit(bloc.state.copyWith(timesCorrect: 1));
      await emit(bloc.state.copyWith(timesCorrect: 2));
      await emit(bloc.state.copyWith(timesCorrect: 3, lifeRemaining: 5));
      expect(screen().levelUpToken, 2);
      expect(screen().levelUpLevel, 3);
      await emit(bloc.state.copyWith(level: 3, timesCorrect: 0));

      // Tutorial: a level rise never bumps.
      await emit(bloc.state.copyWith(isTutorial: true));
      await emit(bloc.state.copyWith(timesCorrect: 3));
      await emit(bloc.state.copyWith(level: 4, timesCorrect: 0));
      expect(screen().levelUpToken, 2);

      // Let the beat's lead-in/run timers finish before teardown.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    });
  }
}
