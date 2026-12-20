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
import 'package:nucatch/models/turn_record_model.dart';
import 'package:nucatch/screens/menu_screens/player/nu_gameplay_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_pick_right_gameplay_screen_wired.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show AudioBloc, SettingBloc, SettingEvent, SettingState, VibrationBloc;

/// Best-Run Chase wired adapters (spec
/// `.agents/specs/best-run-chase-ui-spec.md` §6/§7/§9.10–11): the record
/// list is (re)loaded per run, the best is snapshotted once, NEW BEST fires
/// exactly once per run (strict `>`), never in the tutorial or without a
/// best, and on the crossing answer the word burst and level-up beat are
/// suppressed while the ring pulse still plays.

class _SilentAudio implements AudioBloc {
  final List<Invocation> calls = [];
  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation);
    return null;
  }
}

class _SilentVibration implements VibrationBloc {
  final List<Invocation> calls = [];
  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation);
    return null;
  }
}

class _StubSettingBloc extends Bloc<SettingEvent, SettingState>
    implements SettingBloc {
  _StubSettingBloc() : super(SettingState());

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Records every event; the test pushes list states itself.
class _StubRecordedListBloc
    extends Bloc<TurnRecordedListEvent, TurnRecordedListState>
    implements TurnRecordedListBloc {
  final List<TurnRecordedListEvent> events = [];

  _StubRecordedListBloc() : super(TurnRecordedListState(numberOfTopBoard: 20)) {
    on<TurnRecordedListEvent>((event, _) => events.add(event));
  }

  void push(TurnRecordedListState s) => emit(s);

  int get loads => events
      .whereType<LoadDataByPeriod>()
      .where((e) => e.period == RankingPeriod.all)
      .length;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

const _easy = DifficultyModel(
  difficulty: Difficulty.easy,
  pointEachTurn: 10,
  timeLimitPerTurn: 20,
  numberOfCharacters: 1,
);

const _pickRight = DifficultyModel(
  difficulty: Difficulty.pickRight,
  pointEachTurn: 10,
  timeLimitPerTurn: 20,
  numberOfCharacters: 1,
  isPickRightMode: true,
);

TurnRecordedListState _loaded(List<(int, Difficulty)> records) =>
    TurnRecordedListState(
      numberOfTopBoard: 20,
      isLoading: false,
      currentPeriod: RankingPeriod.all,
      listModel: [
        for (final (i, r) in records.indexed)
          TurnRecordedModel(
            turnId: 'r$i',
            point: r.$1,
            recordedTime: DateTime(2026),
            difficulty: r.$2,
          ),
      ],
    );

Widget _wrap(TurnBloc bloc, _StubRecordedListBloc list, Widget child) {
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
        BlocProvider<TurnRecordedListBloc>.value(value: list),
      ],
      child: child,
    ),
  );
}

void main() {
  for (final pickRight in [false, true]) {
    final mode = pickRight ? 'Pick Right' : 'Regular';
    final model = pickRight ? _pickRight : _easy;
    final difficulty = model.difficulty;

    Future<
        ({
          TurnBloc bloc,
          _StubRecordedListBloc list,
          _SilentAudio audio,
          _SilentVibration vibration,
        })> mount(WidgetTester tester, {bool tutorial = false}) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final audio = _SilentAudio();
      final vibration = _SilentVibration();
      final bloc = TurnBloc(
        TurnState(
          level: 1,
          difficultyModel: model,
          status: TurnStatus.playing,
          lifeRemaining: 3,
          isTutorial: tutorial,
        ),
        audioBloc: audio,
        vibrationBloc: vibration,
      );
      addTearDown(bloc.close);
      final list = _StubRecordedListBloc();
      addTearDown(list.close);
      await tester.pumpWidget(_wrap(
        bloc,
        list,
        pickRight
            ? const NuPickRightGameplayScreenWired()
            : const NuGameplayScreenWired(),
      ));
      await tester.pump();
      return (bloc: bloc, list: list, audio: audio, vibration: vibration);
    }

    NuGameplayScreen screen(WidgetTester tester) =>
        tester.widget<NuGameplayScreen>(find.byType(NuGameplayScreen));

    Future<void> drain(WidgetTester tester) async {
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    /// One correct answer in the bloc's real emit order. Regular: combo,
    /// point, timesCorrect(+life). Pick Right: combo, timesCorrect(+life)
    /// (the level-up edge), then AddPoint's point emit.
    Future<void> answer(WidgetTester tester, TurnBloc bloc,
        {required int award}) async {
      Future<void> emit(TurnState s) async {
        bloc.emit(s);
        await tester.pump();
      }

      final s = bloc.state;
      final levelUp = s.timesCorrect + 1 >= model.numberTurnEachLevel;
      await emit(s.copyWith(comboCount: s.comboCount + 1));
      final times = bloc.state.copyWith(
        timesCorrect: s.timesCorrect + 1,
        lifeRemaining: levelUp ? s.lifeRemaining + 1 : s.lifeRemaining,
      );
      if (pickRight) {
        await emit(times);
        await emit(bloc.state.copyWith(point: s.point + award));
      } else {
        await emit(bloc.state.copyWith(point: s.point + award));
        await emit(bloc.state.copyWith(
          timesCorrect: s.timesCorrect + 1,
          lifeRemaining: levelUp ? s.lifeRemaining + 1 : s.lifeRemaining,
        ));
      }
      if (levelUp) {
        await emit(bloc.state.copyWith(level: s.level + 1, timesCorrect: 0));
      }
    }

    testWidgets(
        '$mode: loads on entry, snapshots once, NEW BEST once per run with '
        'burst + level-up suppressed on the crossing answer', (tester) async {
      final m = await mount(tester);
      expect(m.list.loads, 1, reason: 'LoadDataByPeriod(all) on entry');
      expect(screen(tester).bestChase, isNull);
      expect(find.byType(NuBestTrack), findsNothing);

      m.list.push(_loaded([(25, difficulty), (900, Difficulty.extreme)]));
      await tester.pump();
      expect(screen(tester).bestChase?.label, 'Best 25');
      expect(find.byType(NuBestTrack), findsOneWidget);

      // A later reload with another best never overwrites the snapshot.
      m.list.push(_loaded([(5, difficulty)]));
      await tester.pump();
      expect(screen(tester).bestChase?.label, 'Best 25');

      // Answer 1: combo 1 (x1) -> 10. Answer 2: combo 2 (x1.25) -> 13, a
      // word milestone: the burst plays as usual.
      await answer(tester, m.bloc, award: 10);
      await answer(tester, m.bloc, award: 13);
      expect(screen(tester).comboBurstToken, 1);
      expect(screen(tester).newBestToken, 0);
      expect(screen(tester).bestChase!.isAhead, isFalse);
      final pulseBefore = screen(tester).comboPulseToken;
      final audioBefore = m.audio.calls.length;
      final vibrationBefore = m.vibration.calls.length;

      // Answer 3: combo 3 (x1.5) -> 15, 23 -> 38 > 25: crosses, is also a
      // word milestone AND completes the level.
      await answer(tester, m.bloc, award: 15);
      expect(screen(tester).newBestToken, 1);
      expect(screen(tester).comboBurstToken, 1,
          reason: 'word burst suppressed on the crossing answer');
      expect(screen(tester).levelUpToken, 0,
          reason: 'level-up beat suppressed on the crossing answer');
      expect(screen(tester).comboPulseToken, pulseBefore + 1,
          reason: 'the ring pulse still plays');
      expect(m.audio.calls.length, audioBefore,
          reason: 'no extra AudioBloc event from the adapter');
      expect(m.vibration.calls.length, vibrationBefore,
          reason: 'no extra VibrationBloc event from the adapter');
      expect(screen(tester).bestChase!.isAhead, isTrue);
      expect(screen(tester).bestChase!.label, '+13');

      // Answer 4 (combo 4, milestone): burst plays again, no second NEW BEST.
      await answer(tester, m.bloc, award: 20);
      expect(screen(tester).comboBurstToken, 2);
      expect(screen(tester).newBestToken, 1);
      // Answers 5-6 complete the next level: the level-up beat plays again.
      await answer(tester, m.bloc, award: 20);
      await answer(tester, m.bloc, award: 20);
      expect(screen(tester).levelUpToken, 1);
      expect(screen(tester).newBestToken, 1);

      // Restart from the pause dialog: SetDifficulty + Start emit a fresh
      // intro state (point 0) — a new run resets and reloads. (Intro and the
      // first playing emit are delivered to the listener in order; one pump
      // keeps the intro countdown overlay, which needs skeleton_core's
      // localizations, out of this harness.)
      m.bloc.emit(TurnState(
        status: TurnStatus.intro,
        difficultyModel: model,
        lifeRemaining: 3,
      ));
      m.bloc.emit(m.bloc.state.copyWith(status: TurnStatus.playing));
      await tester.pump();
      expect(m.list.loads, 2, reason: 'reload for the new run');
      expect(screen(tester).bestChase, isNull);
      m.list.push(_loaded([(15, difficulty)]));
      await tester.pump();
      expect(screen(tester).bestChase?.label, 'Best 15');
      // 0 -> 10 (below), then 10 -> 23 crosses again in the new run.
      await answer(tester, m.bloc, award: 10);
      expect(screen(tester).newBestToken, 1);
      await answer(tester, m.bloc, award: 13);
      expect(screen(tester).newBestToken, 2);

      await drain(tester);
    });

    testWidgets('$mode: a tie never crosses', (tester) async {
      final m = await mount(tester);
      m.list.push(_loaded([(23, difficulty)]));
      await tester.pump();
      await answer(tester, m.bloc, award: 10);
      await answer(tester, m.bloc, award: 13); // 23 == best
      expect(screen(tester).newBestToken, 0);
      expect(screen(tester).bestChase!.isAhead, isFalse);
      expect(screen(tester).bestChase!.progress, 1.0);
      expect(screen(tester).bestChase!.label, 'Best 23');
      await drain(tester);
    });

    testWidgets('$mode: no best at this difficulty -> hidden, never fires',
        (tester) async {
      final m = await mount(tester);
      m.list.push(_loaded([(5, Difficulty.hard)]));
      await tester.pump();
      expect(screen(tester).bestChase, isNull);
      await answer(tester, m.bloc, award: 10);
      expect(screen(tester).newBestToken, 0);
      await drain(tester);
    });

    testWidgets('$mode: list arriving after the first answer -> off for run',
        (tester) async {
      final m = await mount(tester);
      await answer(tester, m.bloc, award: 10);
      m.list.push(_loaded([(5, difficulty)]));
      await tester.pump();
      expect(screen(tester).bestChase, isNull);
      await answer(tester, m.bloc, award: 13);
      expect(screen(tester).newBestToken, 0);
      await drain(tester);
    });

    testWidgets('$mode: tutorial -> no load, hidden, never fires',
        (tester) async {
      final m = await mount(tester, tutorial: true);
      expect(m.list.loads, 0);
      m.list.push(_loaded([(5, difficulty)]));
      await tester.pump();
      expect(screen(tester).bestChase, isNull);
      await answer(tester, m.bloc, award: 10);
      expect(screen(tester).newBestToken, 0);
      await drain(tester);
    });
  }
}
