// Forfeit on Purpose (idea 2026-12-26-09): in the Combat duel menu and the
// Pass & Play menu, the first tap on Main menu only arms the same button
// ("Tap again to forfeit" / "Tap again to leave", error tone) for 3 s; a
// second tap inside that window forfeits / leaves exactly as before. The
// window lapsing, Resume and system back all disarm it, and a tap after a
// revert arms it again.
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
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/screens/nu_local_duel_screen.dart';
import 'package:nucatch/helpers/game_back_handler.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_local_duel_screen_wired.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show AudioBloc, SettingBloc, SettingEvent, SettingState, VibrationBloc;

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
  _StubSettingBloc() : super(SettingState()) {
    on<SettingEvent>((_, __) {});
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

// NuSecondaryButton caps its label by default.
const _mainMenu = 'MAIN MENU';
const _forfeitAgain = 'TAP AGAIN TO FORFEIT';
const _leaveAgain = 'TAP AGAIN TO LEAVE';

/// The arm window both wired screens use (`forfeitConfirmWindow` /
/// `leaveConfirmWindow`).
const _window = Duration(seconds: 3);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Combat duel menu', () {
    late _StubCombatBloc combat;

    Future<void> pumpDuel(WidgetTester tester) async {
      _size(tester, const Size(390, 844));
      combat = _StubCombatBloc(CombatState(
        isMyTurn: true,
        combatStatus: CombatStatus.playing,
        lifeRemaining: 3,
        opponentLives: 3,
      ));
      final settings = _StubSettingBloc();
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
    }

    NuCombatDuelScreen duel(WidgetTester tester) =>
        tester.widget<NuCombatDuelScreen>(find.byType(NuCombatDuelScreen));

    Iterable<CombatGameEnded> ended() => combat.events.whereType();

    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();
      expect(duel(tester).menuOpen, isTrue);
    }

    testWidgets(
        'one tap arms "Tap again to forfeit" and keeps the match; a second '
        'tap within 3 s forfeits', (tester) async {
      await pumpDuel(tester);
      await openMenu(tester);

      await tester.tap(find.text(_mainMenu));
      await tester.pump();
      expect(ended(), isEmpty);
      expect(duel(tester).menuOpen, isTrue);
      expect(duel(tester).mainMenuArmed, isTrue);
      expect(find.text(_mainMenu), findsNothing);
      final label = tester.widget<Text>(find.text(_forfeitAgain));
      expect(label.style?.color,
          NuThemeRegistry.of(NuThemeId.tealGlow).theme.error);

      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.text(_forfeitAgain));
      await tester.pump();
      expect(ended(), hasLength(1));
      expect(ended().single.isWinner, isFalse);
      expect(ended().single.reason, GameEndReason.myLivesOut);
      expect(ended().single.sendMessage, isTrue);
      expect(duel(tester).menuOpen, isFalse);
      expect(duel(tester).mainMenuArmed, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('after 3 s the label reverts, and a tap re-arms (no forfeit)',
        (tester) async {
      await pumpDuel(tester);
      await openMenu(tester);

      await tester.tap(find.text(_mainMenu));
      await tester.pump();
      expect(find.text(_forfeitAgain), findsOneWidget);

      await tester.pump(_window + const Duration(milliseconds: 100));
      expect(find.text(_forfeitAgain), findsNothing);
      expect(find.text(_mainMenu), findsOneWidget);
      expect(duel(tester).mainMenuArmed, isFalse);

      await tester.tap(find.text(_mainMenu));
      await tester.pump();
      expect(ended(), isEmpty);
      expect(find.text(_forfeitAgain), findsOneWidget);
      expect(duel(tester).menuOpen, isTrue);
      await tester.pump(_window);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Resume disarms it', (tester) async {
      await pumpDuel(tester);
      await openMenu(tester);
      await tester.tap(find.text(_mainMenu));
      await tester.pump();
      expect(duel(tester).mainMenuArmed, isTrue);

      await tester.tap(find.text('RESUME'));
      await tester.pump();
      expect(duel(tester).menuOpen, isFalse);
      expect(duel(tester).mainMenuArmed, isFalse);

      await openMenu(tester);
      expect(find.text(_mainMenu), findsOneWidget);
      await tester.tap(find.text(_mainMenu));
      await tester.pump();
      expect(ended(), isEmpty);
      await tester.pump(_window);
      expect(tester.takeException(), isNull);
    });

    testWidgets('system back (resume) disarms it', (tester) async {
      await pumpDuel(tester);
      await openMenu(tester);
      await tester.tap(find.text(_mainMenu));
      await tester.pump();
      expect(duel(tester).mainMenuArmed, isTrue);

      expect(GameBackHandlers.handle(), isTrue);
      await tester.pump();
      expect(duel(tester).menuOpen, isFalse);
      expect(duel(tester).mainMenuArmed, isFalse);

      await openMenu(tester);
      expect(find.text(_mainMenu), findsOneWidget);
      expect(ended(), isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('disposing while armed cancels the timer', (tester) async {
      await pumpDuel(tester);
      await openMenu(tester);
      await tester.tap(find.text(_mainMenu));
      await tester.pump();

      await tester.pumpWidget(const SizedBox());
      await tester.pump(_window + const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });
  });

  group('Pass & Play menu', () {
    late CombatNavCubit nav;

    Future<void> pumpMatch(WidgetTester tester) async {
      _size(tester, const Size(1024, 768));
      nav = CombatNavCubit()..showLocalDuel();
      final tutorial = TutorialCubit();
      final settings = _StubSettingBloc();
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

    NuLocalDuelScreen duel(WidgetTester tester) =>
        tester.widget<NuLocalDuelScreen>(find.byType(NuLocalDuelScreen));

    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.descendant(
        of: find.byWidgetPredicate((w) => w is NuKeypad && w.onAction != null),
        matching: find.byIcon(Icons.pause),
      ));
      await tester.pump();
      expect(duel(tester).menuOpen, isTrue);
    }

    testWidgets(
        'one tap arms "Tap again to leave" and stays; a second tap within '
        '3 s leaves (CombatSetupState)', (tester) async {
      await pumpMatch(tester);
      await openMenu(tester);

      await tester.tap(find.text(_mainMenu));
      await tester.pump();
      expect(nav.state, isNot(isA<CombatSetupState>()));
      expect(duel(tester).menuOpen, isTrue);
      expect(duel(tester).mainMenuArmed, isTrue);
      expect(find.text(_leaveAgain), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.text(_leaveAgain));
      await tester.pump();
      expect(nav.state, isA<CombatSetupState>());
      expect(tester.takeException(), isNull);
    });

    testWidgets('after 3 s the label reverts, and a tap re-arms (stays)',
        (tester) async {
      await pumpMatch(tester);
      await openMenu(tester);

      await tester.tap(find.text(_mainMenu));
      await tester.pump();
      await tester.pump(_window + const Duration(milliseconds: 100));
      expect(find.text(_leaveAgain), findsNothing);
      expect(duel(tester).mainMenuArmed, isFalse);

      await tester.tap(find.text(_mainMenu));
      await tester.pump();
      expect(nav.state, isNot(isA<CombatSetupState>()));
      expect(find.text(_leaveAgain), findsOneWidget);
      await tester.pump(_window);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Resume and system back disarm it', (tester) async {
      await pumpMatch(tester);
      await openMenu(tester);
      await tester.tap(find.text(_mainMenu));
      await tester.pump();
      expect(duel(tester).mainMenuArmed, isTrue);

      await tester.tap(find.text('RESUME'));
      await tester.pump();
      expect(duel(tester).menuOpen, isFalse);
      expect(duel(tester).mainMenuArmed, isFalse);

      await openMenu(tester);
      await tester.tap(find.text(_mainMenu));
      await tester.pump();
      expect(duel(tester).mainMenuArmed, isTrue);

      expect(GameBackHandlers.handle(), isTrue);
      await tester.pump();
      expect(duel(tester).menuOpen, isFalse);
      expect(duel(tester).mainMenuArmed, isFalse);
      expect(nav.state, isNot(isA<CombatSetupState>()));
      expect(tester.takeException(), isNull);
    });
  });
}
