// Rematch Series (idea 2026-12-26-01): NuYouWinScreenWired passes the
// series chip only from the second finished match on, you first, and
// pulses the number the match just raised.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_you_win_screen_wired.dart';

class _StubCombatBloc extends Bloc<CombatEvent, CombatState>
    implements CombatBloc {
  _StubCombatBloc(super.initial) {
    on<CombatEvent>((event, _) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<NuYouWinScreen> _pump(WidgetTester tester, CombatState state,
    {Locale locale = const Locale('en')}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final combat = _StubCombatBloc(state);
  addTearDown(combat.close);
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<CombatBloc>.value(value: combat),
            BlocProvider<CombatNavCubit>(create: (_) => CombatNavCubit()),
            BlocProvider<PlayerNavCubit>(create: (_) => PlayerNavCubit()),
            BlocProvider<TutorialCubit>(create: (_) => TutorialCubit()),
          ],
          child: const NuYouWinScreenWired(),
        ),
      ),
    ),
  ));
  await tester.pump();
  await tester.pump();
  expect(tester.takeException(), isNull);
  return tester.widget<NuYouWinScreen>(find.byType(NuYouWinScreen));
}

void main() {
  testWidgets('match 1: no series chip', (tester) async {
    final screen = await _pump(
        tester,
        const CombatState(
          combatStatus: CombatStatus.ended,
          isWinner: true,
          gameEndReason: GameEndReason.opponentLivesOut,
          seriesWins: 1,
        ));
    expect(screen.seriesLabel, isNull);
    expect(screen.seriesPulseSide, isNull);
    expect(find.byType(NuSeriesChip), findsNothing);
  });

  testWidgets('match 2 lost: "Series 1 – 1", opponent number pulses',
      (tester) async {
    final screen = await _pump(
        tester,
        const CombatState(
          combatStatus: CombatStatus.ended,
          isWinner: false,
          gameEndReason: GameEndReason.myLivesOut,
          seriesWins: 1,
          seriesLosses: 1,
        ));
    expect(screen.seriesLabel, 'Series 1 – 1');
    expect(screen.seriesPulseSide, NuSeriesChip.opponent);
    expect(find.byType(NuSeriesChip), findsOneWidget);
  });

  testWidgets('match 3 won, you first: "Series 2 – 1", your number pulses',
      (tester) async {
    final screen = await _pump(
        tester,
        const CombatState(
          combatStatus: CombatStatus.ended,
          isWinner: true,
          gameEndReason: GameEndReason.opponentLivesOut,
          seriesWins: 2,
          seriesLosses: 1,
        ));
    expect(screen.seriesLabel, 'Series 2 – 1');
    expect(screen.seriesPulseSide, NuSeriesChip.you);
  });

  testWidgets('an away-claim end shows the tally without a pulse',
      (tester) async {
    final screen = await _pump(
        tester,
        const CombatState(
          combatStatus: CombatStatus.ended,
          isWinner: true,
          gameEndReason: GameEndReason.opponentAway,
          seriesWins: 1,
          seriesLosses: 1,
        ));
    expect(screen.seriesLabel, 'Series 1 – 1');
    expect(screen.seriesPulseSide, isNull);
  });

  testWidgets('localized (de)', (tester) async {
    final screen = await _pump(
        tester,
        const CombatState(
          combatStatus: CombatStatus.ended,
          isWinner: true,
          gameEndReason: GameEndReason.opponentLivesOut,
          seriesWins: 2,
          seriesLosses: 1,
        ),
        locale: const Locale('de'));
    expect(screen.seriesLabel, 'Serie 2 – 1');
  });
}
