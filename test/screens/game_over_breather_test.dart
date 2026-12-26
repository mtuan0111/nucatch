// Breather Nudge (idea 2026-12-25-09): the Game Over's one muted "maybe
// stretch" line + quiet "Take a break" link (design widget), and the wired
// screen's once-per-process consumption of it.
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
        ShowMenu,
        UserBloc,
        UserEvent,
        UserModel,
        UserState,
        VibrationBloc;

const _line = 'Nice session! Maybe stretch for a minute?';
const _take = 'Take a break';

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

final _playedAt = DateTime(2026, 12, 25, 8, 12);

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

TurnBloc _overBloc({bool tutorial = false}) => TurnBloc(
      TurnState(
        status: TurnStatus.gameOver,
        point: 40,
        expect: '12',
        isTutorial: tutorial,
        difficultyModel: DifficultyModel.getModel(Difficulty.easy),
      ),
      audioBloc: _SilentAudio(),
      vibrationBloc: _SilentVibration(),
    );

Widget _wired(
  TurnBloc turn,
  _RecordingMenuBloc menu, {
  Key? screenKey,
}) =>
    MultiBlocProvider(
      providers: [
        BlocProvider<TurnBloc>.value(value: turn),
        BlocProvider<TurnRecordedListBloc>(
            create: (_) => _StubRecordedListBloc()),
        BlocProvider<UserBloc>(create: (_) => _StubUserBloc()),
        BlocProvider<MenuBloc>.value(value: menu),
        BlocProvider<PlayerNavCubit>(create: (_) => PlayerNavCubit()),
        BlocProvider<TutorialCubit>(create: (_) => TutorialCubit()),
      ],
      child: NuGameOverScreenWired(key: screenKey),
    );

void main() {
  setUp(() {
    SessionPlayTime.reset();
    SharedPreferences.setMockInitialValues({});
  });

  group('NuGameOverScreen breather', () {
    for (final (name, size) in [
      ('portrait', const Size(390, 844)),
      ('landscape compact', const Size(844, 390)),
      ('landscape wide', const Size(1280, 800)),
    ]) {
      testWidgets('$name: line + quiet link render, tap calls onTakeBreak',
          (tester) async {
        _setSize(tester, size);
        var taps = 0;
        await tester.pumpWidget(_app(
          NuGameOverScreen(
            playedAt: _playedAt,
            breatherText: _line,
            breatherActionLabel: _take,
            onTakeBreak: () => taps++,
          ),
          reduceMotion: true,
        ));
        await tester.pump();
        expect(tester.takeException(), isNull);

        expect(find.text(_line), findsOneWidget);
        final link = find.widgetWithText(NuLinkButton, _take);
        expect(link, findsOneWidget);
        // Quiet: the default text variant, no icon — never a second primary.
        final button = tester.widget<NuLinkButton>(link);
        expect(button.variant, NuLinkButtonVariant.text);
        expect(button.icon, isNull);
        expect(find.byType(NuPrimaryButton), findsOneWidget);

        // In place, under the existing actions.
        final mainMenuY =
            tester.getCenter(find.widgetWithText(NuLinkButton, 'Main menu')).dy;
        expect(tester.getTopLeft(find.text(_line)).dy, greaterThan(mainMenuY));

        await tester.ensureVisible(link);
        await tester.pump();
        await tester.tap(link);
        await tester.pump();
        expect(taps, 1);
      });
    }

    testWidgets('landscape: the breather block spans the action column (R15)',
        (tester) async {
      _setSize(tester, const Size(1280, 800));
      await tester.pumpWidget(_app(
        NuGameOverScreen(
          playedAt: _playedAt,
          breatherText: _line,
          breatherActionLabel: _take,
          onTakeBreak: () {},
        ),
        reduceMotion: true,
      ));
      await tester.pump();
      final mainMenu =
          tester.getRect(find.widgetWithText(NuLinkButton, 'Main menu'));
      final line = tester.getRect(find.text(_line));
      // Centred under the same column as its siblings.
      expect(line.center.dx, moreOrLessEquals(mainMenu.center.dx, epsilon: 1));
      expect(line.width, lessThanOrEqualTo(mainMenu.width + 0.5));
    });

    testWidgets('without the params neither the line nor the link renders',
        (tester) async {
      _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(
          _app(NuGameOverScreen(playedAt: _playedAt), reduceMotion: true));
      await tester.pump();
      expect(find.text(_line), findsNothing);
      expect(find.widgetWithText(NuLinkButton, _take), findsNothing);
      // Only the two existing links.
      expect(find.byType(NuLinkButton), findsNWidgets(2));
      expect(find.byType(NuPrimaryButton), findsOneWidget);
    });

    testWidgets('line without an action label omits the link', (tester) async {
      _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_app(
        NuGameOverScreen(playedAt: _playedAt, breatherText: _line),
        reduceMotion: true,
      ));
      await tester.pump();
      expect(find.text(_line), findsOneWidget);
      expect(find.byType(NuLinkButton), findsNWidgets(2));
    });

    testWidgets('reduced motion: visible on the first frame', (tester) async {
      _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_app(
        NuGameOverScreen(
          playedAt: _playedAt,
          breatherText: _line,
          breatherActionLabel: _take,
          onTakeBreak: () {},
        ),
        reduceMotion: true,
      ));
      final opacity = tester.widget<Opacity>(find
          .ancestor(of: find.text(_line), matching: find.byType(Opacity))
          .last);
      expect(opacity.opacity, 1.0);
    });

    testWidgets('with motion: rides the panel enter animation', (tester) async {
      _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_app(NuGameOverScreen(
        playedAt: _playedAt,
        breatherText: _line,
        breatherActionLabel: _take,
        onTakeBreak: () {},
      )));
      double lineOpacity() => tester
          .widget<Opacity>(find
              .ancestor(of: find.text(_line), matching: find.byType(Opacity))
              .last)
          .opacity;
      expect(lineOpacity(), lessThan(1.0));
      // NuBackground animates forever, so no pumpAndSettle.
      await tester.pump(const Duration(seconds: 2));
      expect(lineOpacity(), 1.0);
    });
  });

  group('NuGameOverScreenWired breather', () {
    testWidgets(
        'due: first Game Over shows it, rebuilds keep it, a fresh one does not',
        (tester) async {
      _setSize(tester, const Size(390, 844));
      SessionPlayTime.addRun(SessionPlayTime.kBreatherThresholdMs);
      final turn = _overBloc();
      final menu = _RecordingMenuBloc();
      addTearDown(turn.close);
      addTearDown(menu.close);

      await tester.pumpWidget(_app(
          _wired(turn, menu, screenKey: const ValueKey(1)),
          reduceMotion: true));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text(_line), findsOneWidget);
      expect(SessionPlayTime.breatherConsumed, isTrue);

      // Same instance, rebuilt: still shown.
      await tester.pumpWidget(_app(
          _wired(turn, menu, screenKey: const ValueKey(1)),
          reduceMotion: true));
      await tester.pump();
      expect(find.text(_line), findsOneWidget);

      // "Take a break" goes Home through the same path as Main Menu.
      final link = find.widgetWithText(NuLinkButton, _take);
      await tester.ensureVisible(link);
      await tester.pump();
      await tester.tap(link);
      await tester.pump();
      expect(menu.events.whereType<ShowMenu>(), hasLength(1));

      // A brand-new Game Over (Play Again -> next run): never again.
      await tester.pumpWidget(_app(
          _wired(turn, menu, screenKey: const ValueKey(2)),
          reduceMotion: true));
      await tester.pump();
      expect(find.text(_line), findsNothing);
      expect(find.widgetWithText(NuLinkButton, _take), findsNothing);
    });

    testWidgets('below the threshold: not shown, not consumed', (tester) async {
      _setSize(tester, const Size(390, 844));
      SessionPlayTime.addRun(SessionPlayTime.kBreatherThresholdMs - 1);
      final turn = _overBloc();
      final menu = _RecordingMenuBloc();
      addTearDown(turn.close);
      addTearDown(menu.close);
      await tester.pumpWidget(_app(_wired(turn, menu), reduceMotion: true));
      await tester.pump();
      expect(find.text(_line), findsNothing);
      expect(SessionPlayTime.breatherConsumed, isFalse);
    });

    testWidgets('tutorial Game Over never shows or burns it', (tester) async {
      _setSize(tester, const Size(390, 844));
      SessionPlayTime.addRun(SessionPlayTime.kBreatherThresholdMs);
      final turn = _overBloc(tutorial: true);
      final menu = _RecordingMenuBloc();
      addTearDown(turn.close);
      addTearDown(menu.close);
      await tester.pumpWidget(_app(_wired(turn, menu), reduceMotion: true));
      await tester.pump();
      expect(find.text(_line), findsNothing);
      expect(SessionPlayTime.breatherConsumed, isFalse);
      expect(SessionPlayTime.breatherDue, isTrue);
    });
  });
}
