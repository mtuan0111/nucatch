// Small Wins (idea 2026-12-25-11): the Solo Game Over's one-time "first"
// toast — after the enter animation and the record load, at most once, and
// never alongside NEW BEST, the Breather line or in the tutorial.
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
import 'package:nucatch/helpers/small_wins.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/models/turn_record_model.dart';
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

const _firstRun = 'Your first run is done. Nice start!';
const _firstMedium = 'First Medium run. Stepping up!';

Widget _app(Widget child, {bool reduceMotion = true}) {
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

class _SilentAudio implements AudioBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SilentVibration implements VibrationBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Ignores events; the test sets (and pushes) the list states itself.
class _StubRecordedListBloc
    extends Bloc<TurnRecordedListEvent, TurnRecordedListState>
    implements TurnRecordedListBloc {
  _StubRecordedListBloc(super.initial) {
    on<TurnRecordedListEvent>((event, _) {});
  }

  void push(TurnRecordedListState s) => emit(s);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

TurnRecordedListState _loaded([List<(int, Difficulty)> records = const []]) =>
    TurnRecordedListState(
      numberOfTopBoard: 20,
      isLoading: false,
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

class _StubUserBloc extends Bloc<UserEvent, UserState> implements UserBloc {
  _StubUserBloc() : super(UserState(model: UserModel(username: 'Ann')));

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MenuState implements MenuState {}

class _StubMenuBloc extends Bloc<MenuEvent, MenuState> implements MenuBloc {
  _StubMenuBloc() : super(_MenuState()) {
    on<MenuEvent>((event, _) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

TurnBloc _overBloc({
  Difficulty difficulty = Difficulty.easy,
  int point = 40,
  bool tutorial = false,
}) =>
    TurnBloc(
      TurnState(
        status: TurnStatus.gameOver,
        point: point,
        expect: '12',
        isTutorial: tutorial,
        difficultyModel: DifficultyModel.getModel(difficulty),
      ),
      audioBloc: _SilentAudio(),
      vibrationBloc: _SilentVibration(),
    );

Widget _wired(TurnBloc turn, _StubRecordedListBloc list, {Key? screenKey}) =>
    MultiBlocProvider(
      providers: [
        BlocProvider<TurnBloc>.value(value: turn),
        BlocProvider<TurnRecordedListBloc>.value(value: list),
        BlocProvider<UserBloc>(create: (_) => _StubUserBloc()),
        BlocProvider<MenuBloc>(create: (_) => _StubMenuBloc()),
        BlocProvider<PlayerNavCubit>(create: (_) => PlayerNavCubit()),
        BlocProvider<TutorialCubit>(create: (_) => TutorialCubit()),
      ],
      child: NuGameOverScreenWired(key: screenKey),
    );

Future<({TurnBloc turn, _StubRecordedListBloc list})> _mount(
  WidgetTester tester, {
  Difficulty difficulty = Difficulty.easy,
  int point = 40,
  bool tutorial = false,
  TurnRecordedListState? listState,
  bool reduceMotion = true,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final turn =
      _overBloc(difficulty: difficulty, point: point, tutorial: tutorial);
  final list = _StubRecordedListBloc(listState ?? _loaded());
  addTearDown(turn.close);
  addTearDown(list.close);
  await tester.pumpWidget(_app(_wired(turn, list), reduceMotion: reduceMotion));
  return (turn: turn, list: list);
}

/// A few frames: the post-frame enter timer, the prefs futures, the toast.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Past NuToast's 3 s auto-dismiss so no timer is left pending.
Future<void> _drainToast(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 4));

Future<bool?> _flag(SmallWin w) async =>
    (await SharedPreferences.getInstance()).getBool(SmallWins.keyFor(w));

void main() {
  setUp(() {
    SessionPlayTime.reset();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('fresh first run: one toast, the flag gets set', (tester) async {
    final m = await _mount(tester);
    await _settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text(_firstRun), findsOneWidget);
    expect(await _flag(SmallWin.firstRun), isTrue);

    // A later list emission (and rebuild) never fires a second toast.
    m.list.push(_loaded());
    await _settle(tester);
    expect(find.text(_firstRun), findsOneWidget);

    await _drainToast(tester);
    expect(find.text(_firstRun), findsNothing);
  });

  testWidgets('waits for the enter animation (NuMotion.enter)', (tester) async {
    await _mount(tester, reduceMotion: false);
    await tester.pump();
    expect(find.text(_firstRun), findsNothing);
    final context = tester.element(find.byType(NuGameOverScreen));
    final enter = Theme.of(context).extension<NuMotion>()!.enter;
    await tester.pump(enter);
    await _settle(tester);
    expect(find.text(_firstRun), findsOneWidget);
    await _drainToast(tester);
  });

  testWidgets('waits for the record list to finish loading', (tester) async {
    final m = await _mount(
      tester,
      listState: TurnRecordedListState(numberOfTopBoard: 20),
    );
    await _settle(tester);
    expect(find.text(_firstRun), findsNothing);
    expect(await _flag(SmallWin.firstRun), isNull);

    m.list.push(_loaded());
    await _settle(tester);
    expect(find.text(_firstRun), findsOneWidget);
    await _drainToast(tester);
  });

  testWidgets('breather shows: no toast, the flag stays unset', (tester) async {
    SessionPlayTime.addRun(SessionPlayTime.kBreatherThresholdMs);
    await _mount(tester);
    await _settle(tester);
    expect(
        find.text('Nice session! Maybe stretch for a minute?'), findsOneWidget);
    expect(find.text(_firstRun), findsNothing);
    expect(await _flag(SmallWin.firstRun), isNull);
    await _drainToast(tester);
  });

  testWidgets('NEW BEST shows: no toast, nothing marked', (tester) async {
    await _mount(
      tester,
      difficulty: Difficulty.medium,
      point: 40,
      listState: _loaded([(10, Difficulty.medium)]),
    );
    await _settle(tester);
    expect(find.text(_firstRun), findsNothing);
    expect(find.text(_firstMedium), findsNothing);
    // Even the disproved firstRun stays pending: a skipped screen marks
    // nothing.
    expect(await SmallWins.loadEarned(), isEmpty);
    await _drainToast(tester);
  });

  testWidgets('tutorial run: no toast, nothing marked', (tester) async {
    await _mount(tester, tutorial: true);
    await _settle(tester);
    expect(find.text(_firstRun), findsNothing);
    expect(await SmallWins.loadEarned(), isEmpty);
    await _drainToast(tester);
  });

  testWidgets('a later Game Over with the flag set shows no toast for it',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      SmallWins.keyFor(SmallWin.firstRun): true,
    });
    await _mount(tester);
    await _settle(tester);
    expect(find.text(_firstRun), findsNothing);
    await _drainToast(tester);
  });

  testWidgets('disproved by records: silently earned, next first shown',
      (tester) async {
    // A previous Easy run on the board: a prior run (disproves firstRun),
    // at another difficulty (so no NEW BEST, and firstMedium still shows).
    await _mount(
      tester,
      difficulty: Difficulty.medium,
      point: 40,
      listState: _loaded([(90, Difficulty.easy)]),
    );
    await _settle(tester);
    expect(find.text(_firstRun), findsNothing);
    expect(find.text(_firstMedium), findsOneWidget);
    expect(await SmallWins.loadEarned(),
        {SmallWin.firstRun, SmallWin.firstMedium});
    await _drainToast(tester);
  });
}
