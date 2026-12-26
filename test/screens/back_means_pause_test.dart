// Back Means Pause (idea 2026-12-26-02): the system back button, simulated
// with `tester.binding.handlePopRoute()`, reaches the game screen through the
// app-side root hook (`GameBackRoot` around skeleton_core's real `MenuNav`):
// Solo opens/resumes the Paused dialog, Combat opens/resumes the match menu,
// Game Over goes to the main menu, and the countdown / tutorial / menu
// screens are left alone.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/blocs/objects/player_badge/player_badge_cubit.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/screens/nu_local_duel_screen.dart';
import 'package:nucatch/helpers/game_back_handler.dart';
import 'package:nucatch/helpers/session_play_time.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_game_over_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_gameplay_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_local_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_pick_right_gameplay_screen_wired.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show
        About,
        AudioBloc,
        CoreLocalizations,
        Menu,
        MenuBloc,
        MenuState,
        Play,
        SettingBloc,
        SettingEvent,
        SettingState,
        UserBloc,
        UserModel,
        UserState,
        VibrationBloc;
import 'package:skeleton_core/src/navs/menu_nav.dart' as core_nav;

class _SilentAudio implements AudioBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SilentVibration implements VibrationBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubSettingBloc extends Bloc<SettingEvent, SettingState>
    implements SettingBloc {
  _StubSettingBloc() : super(SettingState());

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubRecordedListBloc
    extends Bloc<TurnRecordedListEvent, TurnRecordedListState>
    implements TurnRecordedListBloc {
  _StubRecordedListBloc()
      : super(TurnRecordedListState(numberOfTopBoard: 20, isLoading: false)) {
    on<TurnRecordedListEvent>((_, __) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Records every event; never changes state.
class _StubCombatBloc extends Bloc<CombatEvent, CombatState>
    implements CombatBloc {
  final List<CombatEvent> events = [];

  _StubCombatBloc(super.initial) {
    on<CombatEvent>((event, _) => events.add(event));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

DifficultyModel _model(Difficulty d) => DifficultyModel(
      difficulty: d,
      pointEachTurn: 10,
      timeLimitPerTurn: 20,
      numberOfCharacters: 1,
    );

TurnBloc _turnBloc(TurnState state) => TurnBloc(
      state,
      audioBloc: _SilentAudio(),
      vibrationBloc: _SilentVibration(),
    );

/// The real skeleton_core `MenuNav` under the app's `GameBackRoot`, with
/// [play] as the play page (reduce motion on, so no beat timers linger).
Future<MenuBloc> _pumpApp(
  WidgetTester tester, {
  required Widget play,
  MenuState? initial,
  Widget home = const Scaffold(body: Text('HOME')),
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final menu = MenuBloc(initial ?? Play());
  final user = UserBloc(UserState(model: UserModel(username: 'Ann')));
  addTearDown(menu.close);
  addTearDown(user.close);

  await tester.pumpWidget(MultiBlocProvider(
    providers: [
      BlocProvider<MenuBloc>.value(value: menu),
      BlocProvider<UserBloc>.value(value: user),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        CoreLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: GameBackRoot(
            child: core_nav.MenuNav(
              menuScreenBuilder: (_) => home,
              playScreenBuilder: (_, __) => play,
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return menu;
}

Widget _solo(TurnBloc turn, TutorialCubit tutorial, Widget screen) =>
    MultiBlocProvider(
      providers: [
        BlocProvider<TurnBloc>.value(value: turn),
        BlocProvider<SettingBloc>(create: (_) => _StubSettingBloc()),
        BlocProvider<TutorialCubit>.value(value: tutorial),
        BlocProvider<TurnRecordedListBloc>(
            create: (_) => _StubRecordedListBloc()),
        BlocProvider<PlayerNavCubit>(create: (_) => PlayerNavCubit()),
      ],
      child: screen,
    );

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pump();
  await tester.pump();
}

void main() {
  setUp(() {
    SessionPlayTime.reset();
    SharedPreferences.setMockInitialValues({});
  });

  for (final pickRight in [false, true]) {
    testWidgets(
        '${pickRight ? 'Pick Right' : 'Regular'}: back opens Paused with the '
        'timer held, back again resumes', (tester) async {
      final turn = _turnBloc(TurnState(
        level: 1,
        difficultyModel:
            _model(pickRight ? Difficulty.pickRight : Difficulty.easy),
        status: TurnStatus.playing,
        expect: '1234',
        requirementString: '1234',
        lifeRemaining: 3,
      ));
      final tutorial = TutorialCubit();
      addTearDown(turn.close);
      addTearDown(tutorial.close);
      await _pumpApp(tester,
          play: _solo(
              turn,
              tutorial,
              pickRight
                  ? const NuPickRightGameplayScreenWired()
                  : const NuGameplayScreenWired()));
      expect(find.text('Paused'), findsNothing);

      await _back(tester);
      expect(find.text('Paused'), findsOneWidget);
      expect(turn.state.isTimerPaused, isTrue);

      await _back(tester);
      expect(find.text('Paused'), findsNothing);
      expect(turn.state.isTimerPaused, isFalse);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Regular: back after the pause key resumes like Resume',
      (tester) async {
    final turn = _turnBloc(TurnState(
      level: 1,
      difficultyModel: _model(Difficulty.easy),
      status: TurnStatus.playing,
      expect: '1234',
      requirementString: '1234',
      lifeRemaining: 3,
    ));
    final tutorial = TutorialCubit();
    addTearDown(turn.close);
    addTearDown(tutorial.close);
    await _pumpApp(tester,
        play: _solo(turn, tutorial, const NuGameplayScreenWired()));

    await tester.tap(find.byIcon(Icons.pause).first);
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
    expect(turn.state.isTimerPaused, isTrue);

    await _back(tester);
    expect(find.text('Paused'), findsNothing);
    expect(turn.state.isTimerPaused, isFalse);
  });

  testWidgets('Solo intro 3-2-1: back is ignored', (tester) async {
    final turn = _turnBloc(TurnState(
      level: 1,
      difficultyModel: _model(Difficulty.easy),
      status: TurnStatus.intro,
      countDown: 3,
      expect: '1234',
      requirementString: '1234',
      lifeRemaining: 3,
    ));
    final tutorial = TutorialCubit();
    addTearDown(turn.close);
    addTearDown(tutorial.close);
    final menu = await _pumpApp(tester,
        play: _solo(turn, tutorial, const NuGameplayScreenWired()));

    await _back(tester);
    expect(find.text('Paused'), findsNothing);
    expect(turn.state.isTimerPaused, isFalse);
    expect(menu.state, isA<Play>());
  });

  testWidgets('Combat duel: back opens the match menu, back again resumes',
      (tester) async {
    final combat = _StubCombatBloc(CombatState(
      isMyTurn: true,
      combatStatus: CombatStatus.playing,
      lifeRemaining: 3,
      opponentLives: 3,
    ));
    final badge = PlayerBadgeCubit();
    final tutorial = TutorialCubit();
    addTearDown(combat.close);
    addTearDown(badge.close);
    addTearDown(tutorial.close);
    await _pumpApp(
      tester,
      play: MultiBlocProvider(
        providers: [
          BlocProvider<CombatBloc>.value(value: combat),
          BlocProvider<SettingBloc>(create: (_) => _StubSettingBloc()),
          BlocProvider<TutorialCubit>.value(value: tutorial),
          BlocProvider<CombatNavCubit>(create: (_) => CombatNavCubit()),
          BlocProvider<PlayerBadgeCubit>.value(value: badge),
        ],
        child: const NuCombatDuelScreenWired(),
      ),
    );
    NuCombatDuelScreen duel() =>
        tester.widget<NuCombatDuelScreen>(find.byType(NuCombatDuelScreen));
    expect(duel().menuOpen, isFalse);

    await _back(tester);
    expect(duel().menuOpen, isTrue);
    expect(combat.events.last, isA<CombatTapTimerPause>());

    await _back(tester);
    expect(duel().menuOpen, isFalse);
    expect(combat.events.last, isA<CombatTapTimerResume>());
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Pass & Play: back opens the Menu with both timers held, back again '
      'resumes', (tester) async {
    final tutorial = TutorialCubit();
    addTearDown(tutorial.close);
    await _pumpApp(
      tester,
      play: RepositoryProvider<AudioBloc>.value(
        value: _SilentAudio(),
        child: RepositoryProvider<VibrationBloc>.value(
          value: _SilentVibration(),
          child: MultiBlocProvider(
            providers: [
              BlocProvider<SettingBloc>(create: (_) => _StubSettingBloc()),
              BlocProvider<TutorialCubit>.value(value: tutorial),
              BlocProvider<CombatNavCubit>(create: (_) => CombatNavCubit()),
            ],
            child: const NuLocalDuelScreenWired(),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Easy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 3000));
    final blocs = tester
        .widgetList(find.byWidgetPredicate(
            (w) => w is BlocBuilder<CombatBloc, CombatState>))
        .map((w) => (w as BlocBuilder<CombatBloc, CombatState>).bloc!)
        .toList();
    expect(blocs, hasLength(2));
    NuLocalDuelScreen duel() =>
        tester.widget<NuLocalDuelScreen>(find.byType(NuLocalDuelScreen));
    expect(duel().menuOpen, isFalse);

    await _back(tester);
    expect(duel().menuOpen, isTrue);
    expect(find.text('Menu'), findsOneWidget);
    expect(blocs.every((b) => b.state.isTimerPaused), isTrue);

    await _back(tester);
    expect(duel().menuOpen, isFalse);
    expect(find.text('Menu'), findsNothing);
    expect(blocs.every((b) => !b.state.isTimerPaused), isTrue);
    expect(tester.takeException(), isNull);
  });

  Future<(MenuBloc, TutorialCubit)> pumpGameOver(WidgetTester tester,
      {bool tutorialActive = false}) async {
    final turn = _turnBloc(TurnState(
      status: TurnStatus.gameOver,
      point: 40,
      expect: '12',
      difficultyModel: DifficultyModel.getModel(Difficulty.easy),
    ));
    final tutorial = TutorialCubit();
    if (tutorialActive) tutorial.startArc(TutorialArc.regular);
    addTearDown(turn.close);
    addTearDown(tutorial.close);
    final menu = await _pumpApp(tester,
        play: _solo(turn, tutorial, const NuGameOverScreenWired()));
    return (menu, tutorial);
  }

  testWidgets('Game Over: back goes to the main menu', (tester) async {
    final (menu, _) = await pumpGameOver(tester);
    expect(find.byType(NuGameOverScreen), findsOneWidget);

    await _back(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(menu.state, isA<Menu>());
    expect(find.byType(NuGameOverScreen), findsNothing);
    expect(find.text('HOME'), findsOneWidget);
    // Past NuToast's auto-dismiss, if a Small Win showed.
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Game Over during a tutorial arc: back is ignored',
      (tester) async {
    final (menu, tutorial) = await pumpGameOver(tester, tutorialActive: true);
    expect(tutorial.state.isActive, isTrue);

    await _back(tester);
    expect(menu.state, isA<Play>());
    expect(find.byType(NuGameOverScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('menu screens: handlers are never offered back', (tester) async {
    var calls = 0;
    bool handler() {
      calls++;
      return true;
    }

    GameBackHandlers.push(handler);
    addTearDown(() => GameBackHandlers.remove(handler));
    final menu =
        await _pumpApp(tester, initial: About(), play: const SizedBox.shrink());

    await _back(tester);
    expect(calls, 0);
    // Core's own handling still runs: About -> ShowMenu.
    expect(menu.state, isA<Menu>());
  });
}
