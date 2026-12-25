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
import 'package:nucatch/screens/menu_screens/player/nu_gameplay_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_pick_right_gameplay_screen_wired.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show AudioBloc, SettingBloc, SettingEvent, SettingState, VibrationBloc;

/// Hint Lamp (idea 2026-12-25-03) wired adapter: shown on Easy/Medium
/// Regular only, enabled while `canUseHint`, dispatches `HintLampUsed`, and
/// never shown on Hard, in the tutorial or on Pick Right.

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
  _StubRecordedListBloc() : super(TurnRecordedListState(numberOfTopBoard: 20)) {
    on<TurnRecordedListEvent>((_, __) {});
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

Widget _wrap(TurnBloc bloc, Widget child) {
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
        BlocProvider<TurnRecordedListBloc>(
            create: (_) => _StubRecordedListBloc()),
      ],
      child: child,
    ),
  );
}

Future<TurnBloc> _pump(
  WidgetTester tester, {
  Difficulty difficulty = Difficulty.easy,
  bool isTutorial = false,
  bool pickRight = false,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final bloc = TurnBloc(
    TurnState(
      level: 1,
      difficultyModel: _model(difficulty),
      status: TurnStatus.playing,
      expect: '1234',
      requirementString: '1234',
      lifeRemaining: 3,
      isTutorial: isTutorial,
    ),
    audioBloc: _SilentAudio(),
    vibrationBloc: _SilentVibration(),
  );
  addTearDown(bloc.close);
  await tester.pumpWidget(_wrap(
    bloc,
    pickRight
        ? const NuPickRightGameplayScreenWired()
        : const NuGameplayScreenWired(),
  ));
  await tester.pump();
  return bloc;
}

NuGameplayScreen _screen(WidgetTester tester) =>
    tester.widget<NuGameplayScreen>(find.byType(NuGameplayScreen));

void main() {
  for (final d in [Difficulty.easy, Difficulty.medium]) {
    testWidgets(
        '$d: shown + enabled, a tap fills the first digit, then '
        'dims with the used label', (tester) async {
      final bloc = await _pump(tester, difficulty: d);
      expect(_screen(tester).showHintLamp, isTrue);
      expect(_screen(tester).hintLampEnabled, isTrue);
      expect(_screen(tester).hintLampSemanticLabel,
          'Show the first digit (half points)');

      await tester.tap(find.byIcon(Icons.lightbulb_outline));
      await tester.pump();
      expect(bloc.state.typing, '1');
      expect(bloc.state.hintUsed, isTrue);
      expect(_screen(tester).showHintLamp, isTrue);
      expect(_screen(tester).hintLampEnabled, isFalse);
      expect(
          _screen(tester).hintLampSemanticLabel, 'Hint used for this number');
    });
  }

  testWidgets('Hard: hidden', (tester) async {
    await _pump(tester, difficulty: Difficulty.hard);
    expect(_screen(tester).showHintLamp, isFalse);
    expect(find.byIcon(Icons.lightbulb_outline), findsNothing);
  });

  testWidgets('Sprint: hidden', (tester) async {
    await _pump(tester, difficulty: Difficulty.sprint);
    expect(find.byIcon(Icons.lightbulb_outline), findsNothing);
  });

  testWidgets('tutorial practice: hidden', (tester) async {
    await _pump(tester, isTutorial: true);
    expect(find.byIcon(Icons.lightbulb_outline), findsNothing);
  });

  testWidgets('Pick Right: never shown', (tester) async {
    await _pump(tester, difficulty: Difficulty.pickRight, pickRight: true);
    expect(_screen(tester).showHintLamp, isFalse);
    expect(find.byIcon(Icons.lightbulb_outline), findsNothing);
  });
}
