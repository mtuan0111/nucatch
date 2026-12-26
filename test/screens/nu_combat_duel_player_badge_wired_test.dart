// Player Badge (idea 2026-12-25-08) in the online Combat duel adapter: the
// local player's own panel label reads the local-only PlayerBadgeCubit; the
// opponent's label never changes.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/combat/combat_nav_cubit.dart';
import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/combat/combat_event.dart';
import 'package:nucatch/blocs/objects/combat/combat_state.dart';
import 'package:nucatch/blocs/objects/player_badge/player_badge_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_duel_screen_wired.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show SettingBloc, SettingEvent, SettingState;

class _StubSettingBloc extends Bloc<SettingEvent, SettingState>
    implements SettingBloc {
  _StubSettingBloc() : super(SettingState());

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubCombatBloc extends Bloc<CombatEvent, CombatState>
    implements CombatBloc {
  _StubCombatBloc(super.initial) {
    on<CombatEvent>((_, __) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<void> _pump(
  WidgetTester tester, {
  required bool myTurn,
  String? badge,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({});
  final badgeCubit = PlayerBadgeCubit();
  if (badge != null) {
    await tester.runAsync(() => badgeCubit.save(badge, 2));
  }
  final combat = _StubCombatBloc(CombatState(
    isMyTurn: myTurn,
    combatStatus: CombatStatus.playing,
    lifeRemaining: 3,
    opponentLives: 3,
  ));
  addTearDown(badgeCubit.close);
  addTearDown(combat.close);

  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<CombatBloc>.value(value: combat),
        BlocProvider<SettingBloc>(create: (_) => _StubSettingBloc()),
        BlocProvider<TutorialCubit>(create: (_) => TutorialCubit()),
        BlocProvider<CombatNavCubit>(create: (_) => CombatNavCubit()),
        BlocProvider<PlayerBadgeCubit>.value(value: badgeCubit),
      ],
      child: const NuCombatDuelScreenWired(),
    ),
  ));
  await tester.pump();
}

NuPlayerPanel _panel(WidgetTester tester) =>
    tester.widget<NuPlayerPanel>(find.byType(NuPlayerPanel));

void main() {
  testWidgets('your turn with a badge: your panel shows the nickname',
      (tester) async {
    await _pump(tester, myTurn: true, badge: 'Mia');
    expect(
      tester
          .widget<NuCombatDuelScreen>(find.byType(NuCombatDuelScreen))
          .youLabel,
      'Mia',
    );
    expect(_panel(tester).side, NuPlayerSide.you);
    expect(_panel(tester).label, 'Mia');
  });

  testWidgets('your turn without a badge: "You", as before', (tester) async {
    await _pump(tester, myTurn: true);
    expect(
      tester
          .widget<NuCombatDuelScreen>(find.byType(NuCombatDuelScreen))
          .youLabel,
      isNull,
    );
    expect(_panel(tester).label, 'You');
  });

  testWidgets('opponent turn with a badge: their label is unchanged',
      (tester) async {
    await _pump(tester, myTurn: false, badge: 'Mia');
    expect(_panel(tester).side, NuPlayerSide.opponent);
    expect(_panel(tester).label, 'Opponent');
    expect(find.text('Mia'), findsNothing);
  });
}
