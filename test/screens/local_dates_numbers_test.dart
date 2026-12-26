// Local Dates & Numbers (idea 2026-12-26-06): Top Score rows, the Game Over
// big score (every count-up frame) + Best chip and the You Win columns show
// scores with the locale's digit grouping — "12,450" in English, "12.450"
// in German — and leaderboard dates in the locale's own `yMd` + `jm`.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_bloc.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_event.dart';
import 'package:nucatch/blocs/objects/turnRecordedList/turn_recorded_list_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/locale_format.dart';
import 'package:nucatch/helpers/session_play_time.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/models/turn_record_model.dart';
import 'package:nucatch/screens/menu_screens/player/nu_game_over_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_you_win_screen_wired.dart';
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

const _en = Locale('en');
const _de = Locale('de');

Widget _app(Widget child, Locale locale, {bool reduceMotion = false}) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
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

void _setSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Every `Text` under [scope] that reads like a grouped score ("1,234" /
/// "1.234" / "12,450").
List<String> _groupedNumbers(WidgetTester tester, Finder scope) => tester
    .widgetList<Text>(find.descendant(of: scope, matching: find.byType(Text)))
    .map((t) => t.data ?? '')
    .where((s) => RegExp(r'^\d{1,3}([.,]\d{3})+$').hasMatch(s))
    .toList();

// ---------------------------------------------------------------------------
// Stubs.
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
  _StubRecordedListBloc(super.initial) {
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

class _StubMenuBloc extends Bloc<MenuEvent, MenuState> implements MenuBloc {
  _StubMenuBloc() : super(_MenuState()) {
    on<MenuEvent>((event, _) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubCombatBloc extends Bloc<CombatEvent, CombatState>
    implements CombatBloc {
  _StubCombatBloc(super.initial) {
    on<CombatEvent>((event, _) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

// ---------------------------------------------------------------------------

TurnRecordedListState _records(int previousBest) => TurnRecordedListState(
      numberOfTopBoard: 20,
      isLoading: false,
      currentPeriod: RankingPeriod.all,
      listModel: [
        TurnRecordedModel(
          turnId: 'prior',
          point: previousBest,
          recordedTime: DateTime(2026),
          difficulty: Difficulty.easy,
        ),
      ],
    );

Future<void> _pumpGameOver(WidgetTester tester, Locale locale,
    {required int point, required int previousBest}) async {
  _setSize(tester);
  final turn = TurnBloc(
    TurnState(
      status: TurnStatus.gameOver,
      point: point,
      level: 5,
      expect: '7',
      difficultyModel: DifficultyModel.getModel(Difficulty.easy),
    ),
    audioBloc: _SilentAudio(),
    vibrationBloc: _SilentVibration(),
  );
  final list = _StubRecordedListBloc(_records(previousBest));
  final menu = _StubMenuBloc();
  addTearDown(turn.close);
  addTearDown(list.close);
  addTearDown(menu.close);
  await tester.pumpWidget(_app(
    MultiBlocProvider(
      providers: [
        BlocProvider<TurnBloc>.value(value: turn),
        BlocProvider<TurnRecordedListBloc>.value(value: list),
        BlocProvider<UserBloc>(create: (_) => _StubUserBloc()),
        BlocProvider<MenuBloc>.value(value: menu),
        BlocProvider<PlayerNavCubit>(create: (_) => PlayerNavCubit()),
        BlocProvider<TutorialCubit>(create: (_) => TutorialCubit()),
      ],
      child: const NuGameOverScreenWired(),
    ),
    locale,
  ));
}

/// Lets the Game Over's enter timer + any Small Wins toast run out.
Future<void> _drain(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() {
    SessionPlayTime.reset();
    SharedPreferences.setMockInitialValues({});
  });

  group('Top Score row', () {
    final playedAt = DateTime(2026, 12, 24, 15, 5);

    Future<void> pump(WidgetTester tester, Locale locale) async {
      _setSize(tester);
      await tester.pumpWidget(_app(
        Builder(
          // Same calls NuTopScoreScreenWired makes per record.
          builder: (context) => NuTopScoreScreen(entries: [
            NuTopScoreEntry(
              name: 'Ann',
              mode: 'Easy',
              date: formatPlayedAt(context, playedAt),
              score: formatScore(context, 12450),
            ),
          ]),
        ),
        locale,
        reduceMotion: true,
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    testWidgets('en: "12,450" and a US date', (tester) async {
      await pump(tester, _en);
      expect(find.text('12,450'), findsOneWidget);
      expect(find.text('Easy · 12/24/2026 3:05\u202fPM'), findsOneWidget);
    });

    testWidgets('de: "12.450" and a German date', (tester) async {
      await pump(tester, _de);
      expect(find.text('12.450'), findsOneWidget);
      expect(find.text('Easy · 24.12.2026 15:05'), findsOneWidget);
    });
  });

  group('NuGameOverScreen formatScore', () {
    testWidgets('formats every count-up frame; null keeps plain digits',
        (tester) async {
      _setSize(tester);
      await tester.pumpWidget(_app(
        NuGameOverScreen(
          playedAt: DateTime(2026, 12, 24),
          score: '12,450',
          scoreValue: 12450,
          bestScore: null,
          formatScore: (v) => formatScoreFor('en', v),
        ),
        _en,
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final mid = _groupedNumbers(tester, find.byType(NuGameOverScreen));
      expect(mid, hasLength(1));
      final midValue = int.parse(mid.single.replaceAll(',', ''));
      expect(midValue, inExclusiveRange(999, 12450));
      expect(mid.single, formatScoreFor('en', midValue));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('12,450'), findsOneWidget);
    });
  });

  group('Game Over (wired)', () {
    for (final (locale, sep) in [(_en, ','), (_de, '.')]) {
      final code = locale.languageCode;
      final big = formatScoreFor(code, 12450);

      testWidgets('$code: first, mid and final count-up frames + new best',
          (tester) async {
        await _pumpGameOver(tester, locale, point: 12450, previousBest: 9000);
        await tester.pump();
        final scope = find.byType(NuGameOverScreen);
        // First frame: the count starts at 0; the Best chip already reads
        // the best including this run, formatted.
        expect(find.text('0'), findsOneWidget);
        expect(find.text(big), findsOneWidget);
        final chip = tester.widget<NuChip>(find.byType(NuChip).first);
        expect(chip.value, big);
        // Mid count-up: a grouped, locale-formatted number below the score.
        await tester.pump(const Duration(milliseconds: 300));
        final mid =
            _groupedNumbers(tester, scope).where((s) => s != big).toList();
        expect(mid, hasLength(1));
        final midValue = int.parse(mid.single.replaceAll(sep, ''));
        expect(midValue, inExclusiveRange(999, 12450));
        expect(mid.single, formatScoreFor(code, midValue));
        // Final frame: score + gold Best chip, both formatted.
        await tester.pump(const Duration(seconds: 2));
        expect(find.text(big), findsNWidgets(2));
        expect(tester.widget<NuChip>(find.byType(NuChip).first).tone,
            NuChipTone.gold);
        // The score panel's semantics label carries the formatted score
        // (and idea 10's level).
        final labels = tester
            .widgetList<Semantics>(
                find.descendant(of: scope, matching: find.byType(Semantics)))
            .map((s) => s.properties.label ?? '');
        expect(labels.where((l) => l.contains(big) && l.contains('5')),
            isNotEmpty);
        await _drain(tester);
        expect(tester.takeException(), isNull);
      });

      testWidgets('$code: not a new best — Best chip shows the old best',
          (tester) async {
        await _pumpGameOver(tester, locale, point: 12450, previousBest: 13000);
        await tester.pump(const Duration(seconds: 2));
        expect(find.text(big), findsOneWidget);
        final chip = tester.widget<NuChip>(find.byType(NuChip).first);
        expect(chip.value, formatScoreFor(code, 13000));
        expect(chip.tone, isNot(NuChipTone.gold));
        await _drain(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('You Win (wired)', () {
    for (final locale in [_en, _de]) {
      final code = locale.languageCode;
      testWidgets('$code: both score columns are formatted', (tester) async {
        _setSize(tester);
        final combat = _StubCombatBloc(const CombatState(
          point: 12450,
          opponentScore: 9870,
          isWinner: true,
        ));
        addTearDown(combat.close);
        await tester.pumpWidget(_app(
          MultiBlocProvider(
            providers: [
              BlocProvider<CombatBloc>.value(value: combat),
              BlocProvider<CombatNavCubit>(create: (_) => CombatNavCubit()),
              BlocProvider<PlayerNavCubit>(create: (_) => PlayerNavCubit()),
              BlocProvider<TutorialCubit>(create: (_) => TutorialCubit()),
            ],
            child: const NuYouWinScreenWired(),
          ),
          locale,
          reduceMotion: true,
        ));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
        final screen =
            tester.widget<NuYouWinScreen>(find.byType(NuYouWinScreen));
        expect(screen.youScore, formatScoreFor(code, 12450));
        expect(screen.opponentScore, formatScoreFor(code, 9870));
        expect(find.text(formatScoreFor(code, 12450)), findsOneWidget);
        expect(find.text(formatScoreFor(code, 9870)), findsOneWidget);
      });
    }
  });
}
