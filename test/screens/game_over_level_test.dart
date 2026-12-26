// Level Reached (idea 2026-12-26-10): the wired Game Over names the level
// the run ended on in its "Score" overline for Regular and Pick Right, and
// keeps plain "Score" for Sprint and any tutorial Game Over.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/session_play_time.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_game_over_screen_wired.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show
        AudioBloc,
        MenuBloc,
        MenuEvent,
        MenuState,
        UserBloc,
        UserEvent,
        UserModel,
        UserState,
        VibrationBloc;

Widget _app(Widget child, {bool reduceMotion = false}) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child,
      ),
    ),
  );
}

void _setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

// ---------------------------------------------------------------------------
// Wired-screen stubs.
// ---------------------------------------------------------------------------

class _SilentAudio implements AudioBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SilentVibration implements VibrationBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubRecordedListBloc
    extends Bloc<TurnRecordedListEvent, TurnRecordedListState>
    implements TurnRecordedListBloc {
  _StubRecordedListBloc() : super(TurnRecordedListState(numberOfTopBoard: 20)) {
    on<TurnRecordedListEvent>((event, _) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubUserBloc extends Bloc<UserEvent, UserState> implements UserBloc {
  _StubUserBloc() : super(UserState(model: UserModel(username: 'Ann')));

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MenuState implements MenuState {}

class _RecordingMenuBloc extends Bloc<MenuEvent, MenuState>
    implements MenuBloc {
  final List<MenuEvent> events = [];
  _RecordingMenuBloc() : super(_MenuState()) {
    on<MenuEvent>((event, _) => events.add(event));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

TurnState _over(Difficulty difficulty,
        {int level = 7, bool tutorial = false}) =>
    TurnState(
      status: TurnStatus.gameOver,
      point: 40,
      level: level,
      expect: '12',
      isTutorial: tutorial,
      difficultyModel: DifficultyModel.getModel(difficulty),
    );

TurnBloc _bloc(TurnState state) => TurnBloc(
      state,
      audioBloc: _SilentAudio(),
      vibrationBloc: _SilentVibration(),
    );

Widget _wired(TurnBloc turn, _RecordingMenuBloc menu) => MultiBlocProvider(
      providers: [
        BlocProvider<TurnBloc>.value(value: turn),
        BlocProvider<TurnRecordedListBloc>(
            create: (_) => _StubRecordedListBloc()),
        BlocProvider<UserBloc>(create: (_) => _StubUserBloc()),
        BlocProvider<MenuBloc>.value(value: menu),
        BlocProvider<PlayerNavCubit>(create: (_) => PlayerNavCubit()),
        BlocProvider<TutorialCubit>(create: (_) => TutorialCubit()),
      ],
      child: const NuGameOverScreenWired(),
    );

void main() {
  setUp(() {
    SessionPlayTime.reset();
    SharedPreferences.setMockInitialValues({});
  });

  group('gameOverLevel', () {
    test('Regular and Pick Right name the level', () {
      for (final d in [
        Difficulty.easy,
        Difficulty.medium,
        Difficulty.hard,
        Difficulty.extreme,
        Difficulty.pickRight,
      ]) {
        expect(gameOverLevel(_over(d), tutorialActive: false), 7, reason: '$d');
      }
    });

    test('Sprint has no level', () {
      expect(
          gameOverLevel(_over(Difficulty.sprint), tutorialActive: false), null);
    });

    test('tutorial Game Over (either flag) has no level', () {
      expect(
          gameOverLevel(_over(Difficulty.easy, tutorial: true),
              tutorialActive: false),
          null);
      expect(gameOverLevel(_over(Difficulty.easy), tutorialActive: true), null);
    });

    test('a level that never started (<= 0) has no level', () {
      expect(
          gameOverLevel(_over(Difficulty.easy, level: 0),
              tutorialActive: false),
          null);
    });
  });

  group('NuGameOverScreenWired level overline', () {
    Future<void> pump(WidgetTester tester, TurnState state) async {
      _setSize(tester, const Size(390, 844));
      final turn = _bloc(state);
      final menu = _RecordingMenuBloc();
      addTearDown(turn.close);
      addTearDown(menu.close);
      await tester.pumpWidget(_app(_wired(turn, menu), reduceMotion: true));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    testWidgets('Regular shows "Score · Level N"', (tester) async {
      await pump(tester, _over(Difficulty.medium, level: 4));
      expect(find.text('SCORE · LEVEL 4'), findsOneWidget);
    });

    testWidgets('Pick Right shows "Score · Level N"', (tester) async {
      await pump(tester, _over(Difficulty.pickRight, level: 3));
      expect(find.text('SCORE · LEVEL 3'), findsOneWidget);
    });

    testWidgets('Sprint shows plain "Score"', (tester) async {
      await pump(tester, _over(Difficulty.sprint));
      expect(find.text('SCORE'), findsOneWidget);
      expect(find.textContaining('LEVEL'), findsNothing);
    });

    testWidgets('tutorial Game Over shows plain "Score"', (tester) async {
      await pump(tester, _over(Difficulty.easy, tutorial: true));
      expect(find.text('SCORE'), findsOneWidget);
      expect(find.textContaining('LEVEL'), findsNothing);
    });
  });
}
