import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_cubit.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/const.dart' show tapTimerDuration;
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_difficulty_screen_wired.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Plain-Words Difficulty Cards (idea 2026-12-25-05): every Easy/Medium/
/// Hard/Extreme card carries one short line built from the real per-turn
/// time limit the bloc counts down from.

Widget _wrap(PlayerNavCubit nav, TutorialCubit tutorial,
        [Locale locale = const Locale('en')]) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: nav),
              BlocProvider.value(value: tutorial),
            ],
            child: const NuDifficultyScreenWired(),
          ),
        ),
      ),
    );

String _expected(Difficulty d, int s) => switch (d) {
      Difficulty.easy => 'Type the number · ${s}s a turn',
      Difficulty.medium => 'Plus & minus · ${s}s',
      Difficulty.hard => 'Times & divide · ${s}s',
      Difficulty.extreme => 'A mix of everything · ${s}s',
      _ => throw ArgumentError(d),
    };

const _variants = {
  Difficulty.easy: NuChoiceCardVariant.easy,
  Difficulty.medium: NuChoiceCardVariant.medium,
  Difficulty.hard: NuChoiceCardVariant.hard,
  Difficulty.extreme: NuChoiceCardVariant.extreme,
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(WidgetTester tester, Size size, PlayerNavCubit nav,
      [Locale locale = const Locale('en')]) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final tutorial = TutorialCubit();
    addTearDown(tutorial.close);
    addTearDown(nav.close);
    await tester.pumpWidget(_wrap(nav, tutorial, locale));
    await tester.pump();
  }

  void expectCards(WidgetTester tester, int Function(Difficulty) seconds) {
    for (final MapEntry(key: difficulty, value: variant) in _variants.entries) {
      final card = tester.widget<NuChoiceCard>(find
          .byWidgetPredicate((w) => w is NuChoiceCard && w.variant == variant));
      expect(card.description, _expected(difficulty, seconds(difficulty)),
          reason: difficulty.name);
      expect(find.text(card.description!), findsOneWidget,
          reason: difficulty.name);
    }
  }

  int soloSeconds(Difficulty d) => DifficultyModel.getModel(d).timeLimitPerTurn;

  for (final (name, size) in [
    ('portrait', const Size(390, 844)),
    ('landscape', const Size(844, 390)),
  ]) {
    testWidgets('$name: each card shows its line, seconds from DifficultyModel',
        (tester) async {
      await pump(tester, size, PlayerNavCubit());
      expectCards(tester, soloSeconds);
    });
  }

  testWidgets('Combat host pick: seconds are Combat\'s fixed turn budget',
      (tester) async {
    final nav = PlayerNavCubit()..selectPlayMode(PlayMode.combat);
    await pump(tester, const Size(390, 844), nav);
    expectCards(tester, (_) => tapTimerDuration.round());
  });

  // Landscape tiles are a quarter of the row wide — the longest locales'
  // lines must wrap, never overflow.
  for (final code in ['vi', 'hi', 'de', 'es', 'fr', 'id']) {
    for (final size in const [Size(844, 390), Size(390, 844)]) {
      testWidgets(
          '$code ${size.width.toInt()}x${size.height.toInt()}: '
          'no overflow', (tester) async {
        await pump(tester, size, PlayerNavCubit(), Locale(code));
        expect(tester.takeException(), isNull);
        expect(
          tester
              .widgetList<NuChoiceCard>(find.byType(NuChoiceCard))
              .where((c) => c.description?.contains('20') ?? false)
              .length,
          4,
        );
      });
    }
  }

  test('turnSecondsFor follows the bloc config', () {
    for (final d in _variants.keys) {
      expect(turnSecondsFor(d, false), soloSeconds(d));
      expect(turnSecondsFor(d, true), tapTimerDuration.round());
    }
  });
}
