// Pass & Play Pause Menu (idea 2026-12-26-08): the Pass & Play pause key
// opens the same Menu dialog the remote Combat duel uses, holding both
// players' timers; Resume releases them and Main menu (tapped twice, see
// forfeit_on_purpose_test.dart) leaves the match. The
// Combat duel's menu gains a Vibrate toggle (`ChangedIsVibrate`), and the
// Pass & Play practice arc keeps its silent pause toggle.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/combat/combat_nav_state.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/blocs/objects/player_badge/player_badge_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/screens/nu_local_duel_screen.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_local_duel_screen_wired.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show
        AudioBloc,
        ChangedIsVibrate,
        SettingBloc,
        SettingEvent,
        SettingState,
        VibrationBloc;

class _SilentAudio implements AudioBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SilentVibration implements VibrationBloc {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Records every event; never changes state.
class _RecordingSettingBloc extends Bloc<SettingEvent, SettingState>
    implements SettingBloc {
  final List<SettingEvent> events = [];

  _RecordingSettingBloc() : super(SettingState()) {
    on<SettingEvent>((event, _) => events.add(event));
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

Widget _app(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: c!,
      ),
      home: child,
    );

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Both live Pass & Play blocs (the screen holds them privately, but binds
/// each through a `BlocBuilder`'s explicit `bloc:`).
List<CombatBloc> _duelBlocs(WidgetTester tester) => tester
    .widgetList(find
        .byWidgetPredicate((w) => w is BlocBuilder<CombatBloc, CombatState>))
    .map((w) => (w as BlocBuilder<CombatBloc, CombatState>).bloc!)
    .toList();

NuLocalDuelScreen _duel(WidgetTester tester) =>
    tester.widget<NuLocalDuelScreen>(find.byType(NuLocalDuelScreen));

Finder get _activePauseKey => find.descendant(
      of: find.byWidgetPredicate((w) => w is NuKeypad && w.onAction != null),
      matching: find.byIcon(Icons.pause),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Pass & Play', () {
    late CombatNavCubit nav;
    late TutorialCubit tutorial;
    late _RecordingSettingBloc settings;

    Future<void> pumpMatch(WidgetTester tester) async {
      _size(tester, const Size(1024, 768));
      nav = CombatNavCubit()..showLocalDuel();
      tutorial = TutorialCubit();
      settings = _RecordingSettingBloc();
      addTearDown(nav.close);
      addTearDown(tutorial.close);
      addTearDown(settings.close);
      await tester.pumpWidget(_app(RepositoryProvider<AudioBloc>.value(
        value: _SilentAudio(),
        child: RepositoryProvider<VibrationBloc>.value(
          value: _SilentVibration(),
          child: MultiBlocProvider(
            providers: [
              BlocProvider<CombatNavCubit>.value(value: nav),
              BlocProvider<TutorialCubit>.value(value: tutorial),
              BlocProvider<SettingBloc>.value(value: settings),
            ],
            child: const NuLocalDuelScreenWired(),
          ),
        ),
      )));
      await tester.pump();
      await tester.tap(find.text('Easy'));
      await tester.pump();
      // Host's first turn settles (challenge + level-1 show delay).
      await tester.pump(const Duration(milliseconds: 3000));
      expect(tester.takeException(), isNull);
    }

    testWidgets('pause opens the Menu with both timers held; Resume releases',
        (tester) async {
      await pumpMatch(tester);
      final blocs = _duelBlocs(tester);
      expect(blocs, hasLength(2));
      expect(_duel(tester).menuOpen, isFalse);
      expect(find.text('Menu'), findsNothing);

      await tester.tap(_activePauseKey);
      await tester.pump();
      expect(_duel(tester).menuOpen, isTrue);
      expect(find.text('Menu'), findsOneWidget);
      expect(find.text('Sound on'), findsOneWidget);
      expect(find.text('Vibrate'), findsOneWidget);
      expect(blocs.every((b) => b.state.isTimerPaused), isTrue);

      // NuPrimaryButton caps its label by default.
      await tester.tap(find.text('RESUME'));
      await tester.pump();
      expect(_duel(tester).menuOpen, isFalse);
      expect(find.text('Menu'), findsNothing);
      expect(blocs.every((b) => !b.state.isTimerPaused), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Main menu, tapped twice, leaves the match (showSetup)',
        (tester) async {
      await pumpMatch(tester);
      await tester.tap(_activePauseKey);
      await tester.pump();

      // Forfeit on Purpose (idea 2026-12-26-09): the first tap only arms it.
      await tester.tap(find.text('MAIN MENU'));
      await tester.pump();
      expect(nav.state, isNot(isA<CombatSetupState>()));
      await tester.tap(find.text('TAP AGAIN TO LEAVE'));
      await tester.pump();
      expect(nav.state, isA<CombatSetupState>());
      expect(tester.takeException(), isNull);
    });

    testWidgets('the menu Vibrate toggle dispatches ChangedIsVibrate',
        (tester) async {
      await pumpMatch(tester);
      await tester.tap(_activePauseKey);
      await tester.pump();

      await tester.tap(
          find.byWidgetPredicate((w) => w is NuToggle && w.label == 'Vibrate'));
      await tester.pump();
      final vibrate = settings.events.whereType<ChangedIsVibrate>();
      expect(vibrate, hasLength(1));
      expect(vibrate.single.isVibrate, isFalse);
    });
  });

  testWidgets('Pass & Play practice arc: pause stays a silent toggle (no Menu)',
      (tester) async {
    _size(tester, const Size(1024, 768));
    final nav = CombatNavCubit()..showLocalDuel();
    final tutorial = TutorialCubit()..startArc(TutorialArc.localDuel);
    final settings = _RecordingSettingBloc();
    addTearDown(nav.close);
    addTearDown(tutorial.close);
    addTearDown(settings.close);
    await tester.pumpWidget(_app(RepositoryProvider<AudioBloc>.value(
      value: _SilentAudio(),
      child: RepositoryProvider<VibrationBloc>.value(
        value: _SilentVibration(),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<CombatNavCubit>.value(value: nav),
            BlocProvider<TutorialCubit>.value(value: tutorial),
            BlocProvider<SettingBloc>.value(value: settings),
          ],
          child: const NuLocalDuelScreenWired(),
        ),
      ),
    )));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tutorial.state.isActive, isTrue);
    final blocs = _duelBlocs(tester);
    expect(blocs, hasLength(2));

    // The practice card may cover the keypad; drive the key's callback.
    _duel(tester).player1.onMenuOpen!();
    await tester.pump();
    expect(_duel(tester).menuOpen, isFalse);
    expect(find.text('Menu'), findsNothing);
    expect(blocs.every((b) => b.state.isTimerPaused), isTrue);

    _duel(tester).player1.onMenuOpen!();
    await tester.pump();
    expect(blocs.every((b) => !b.state.isTimerPaused), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Combat duel menu: the Vibrate toggle dispatches ChangedIsVibrate',
      (tester) async {
    _size(tester, const Size(390, 844));
    final combat = _StubCombatBloc(CombatState(
      isMyTurn: true,
      combatStatus: CombatStatus.playing,
      lifeRemaining: 3,
      opponentLives: 3,
    ));
    final settings = _RecordingSettingBloc();
    final badge = PlayerBadgeCubit();
    final tutorial = TutorialCubit();
    addTearDown(combat.close);
    addTearDown(settings.close);
    addTearDown(badge.close);
    addTearDown(tutorial.close);
    await tester.pumpWidget(_app(MultiBlocProvider(
      providers: [
        BlocProvider<CombatBloc>.value(value: combat),
        BlocProvider<SettingBloc>.value(value: settings),
        BlocProvider<TutorialCubit>.value(value: tutorial),
        BlocProvider<CombatNavCubit>(create: (_) => CombatNavCubit()),
        BlocProvider<PlayerBadgeCubit>.value(value: badge),
      ],
      child: const NuCombatDuelScreenWired(),
    )));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.pause));
    await tester.pump();
    expect(find.text('Menu'), findsOneWidget);
    expect(find.text('Vibrate'), findsOneWidget);

    await tester.tap(
        find.byWidgetPredicate((w) => w is NuToggle && w.label == 'Vibrate'));
    await tester.pump();
    final vibrate = settings.events.whereType<ChangedIsVibrate>();
    expect(vibrate, hasLength(1));
    expect(vibrate.single.isVibrate, isFalse);
    expect(tester.takeException(), isNull);
  });
}
