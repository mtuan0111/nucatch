// Personal Pace (idea 2026-12-25-01): the Game Over "Pace" chip + note, and
// the wired screen's formatting of them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/navs/player/player_nav_state.dart'
    show Difficulty;
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/pace_history.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/player/nu_game_over_screen_wired.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    // Same harness as `nu_game_over_screen_test.dart`.
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child,
      ),
    ),
  );
}

Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child,
    {Locale locale = const Locale('en')}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_wrap(child, locale: locale));
  await tester.pump();
  await tester.pump();
}

final _playedAt = DateTime(2026, 12, 25, 8, 12);

Finder _chipLabelled(String label) =>
    find.byWidgetPredicate((w) => w is NuChip && w.label == label);

/// Runs [gameOverPaceTexts] inside a localized tree and returns its result.
Future<(String?, String?)> _format(
  WidgetTester tester,
  TurnState state, {
  bool isPickRight = false,
  Difficulty difficulty = Difficulty.medium,
  Locale locale = const Locale('en'),
}) async {
  late (String?, String?) result;
  await tester.pumpWidget(_wrap(
    Builder(builder: (context) {
      result = gameOverPaceTexts(
        context,
        AppLocalizations.of(context)!,
        state,
        isPickRight: isPickRight,
        difficulty: difficulty,
      );
      return const SizedBox.shrink();
    }),
    locale: locale,
  ));
  return result;
}

TurnState _run({
  int totalMs = 4200,
  int answers = 3,
  int digits = 9,
  PaceComparison? comparison = const PaceComparison(
    verdict: PaceVerdict.faster,
    previousRuns: 4,
    deltaSeconds: 0.2,
  ),
  bool isTutorial = false,
}) =>
    TurnState(
      paceTotalMs: totalMs,
      paceAnswers: answers,
      paceDigits: digits,
      paceComparison: comparison,
      isTutorial: isTutorial,
    );

void main() {
  group('NuGameOverScreen Pace chip', () {
    testWidgets('absent when paceValue/paceNote are null (today\'s UI)',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(playedAt: _playedAt, bestCombo: 4),
      );
      expect(_chipLabelled('Pace'), findsNothing);
      expect(find.textContaining('usual'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders chip + note directly below Best combo',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(
          playedAt: _playedAt,
          bestCombo: 4,
          paceValue: '1.4 s / answer',
          paceNote: '0.2 s faster than your usual',
        ),
      );
      expect(tester.takeException(), isNull);

      final pace = _chipLabelled('Pace');
      final combo = _chipLabelled('Best combo');
      expect(pace, findsOneWidget);
      expect(combo, findsOneWidget);
      expect(tester.widget<NuChip>(pace).value, '1.4 s / answer');
      expect(tester.widget<NuChip>(pace).tone, NuChipTone.tertiary);
      expect(find.text('0.2 s faster than your usual'), findsOneWidget);

      // Stacked under Best combo, with the 8 px sibling gap and centred on
      // the same column.
      final comboRect = tester.getRect(combo);
      final paceRect = tester.getRect(pace);
      expect(
          paceRect.top - comboRect.bottom, moreOrLessEquals(8, epsilon: 0.5));
      expect(paceRect.center.dx, moreOrLessEquals(comboRect.center.dx));
      // The note sits under the chip.
      expect(
        tester.getRect(find.text('0.2 s faster than your usual')).top,
        greaterThanOrEqualTo(paceRect.bottom),
      );
    });

    testWidgets('chip without a note renders just the chip', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(playedAt: _playedAt, paceValue: '0.9 s / pick'),
      );
      expect(_chipLabelled('Pace'), findsOneWidget);
      expect(find.textContaining('usual'), findsNothing);
    });

    testWidgets('semantics label of the summary includes the pace',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuGameOverScreen(
          playedAt: _playedAt,
          paceValue: '1.4 s / answer',
          paceNote: '0.2 s faster than your usual',
        ),
      );
      expect(
        find.bySemanticsLabel(
            RegExp(r'Pace 1\.4 s / answer, 0\.2 s faster than your usual')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('no overflow in landscape with pace + VI copy', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        NuGameOverScreen(
          playedAt: _playedAt,
          bestCombo: 4,
          paceValue: '1,4 giây / câu',
          paceNote:
              'Chơi thêm 2 ván Trung bình để xem tốc độ thường lệ của bạn',
        ),
        locale: const Locale('vi'),
      );
      expect(tester.takeException(), isNull);
      expect(_chipLabelled('Tốc độ'), findsOneWidget);
    });
  });

  group('gameOverPaceTexts (wired formatting)', () {
    testWidgets('Regular: "/ answer", one decimal, faster note',
        (tester) async {
      final (value, note) = await _format(tester, _run());
      expect(value, '1.4 s / answer');
      expect(note, '0.2 s faster than your usual');
    });

    testWidgets('Pick Right: "/ pick" wording', (tester) async {
      final (value, _) = await _format(
        tester,
        _run(totalMs: 2700, digits: 3),
        isPickRight: true,
        difficulty: Difficulty.pickRight,
      );
      expect(value, '0.9 s / pick');
    });

    testWidgets('slower and about-usual notes', (tester) async {
      final (_, slower) = await _format(
        tester,
        _run(
          comparison: const PaceComparison(
              verdict: PaceVerdict.slower, previousRuns: 3, deltaSeconds: 0.36),
        ),
      );
      expect(slower, '0.4 s slower than your usual');
      final (_, same) = await _format(
        tester,
        _run(
          comparison:
              const PaceComparison(verdict: PaceVerdict.same, previousRuns: 5),
        ),
      );
      expect(same, 'About your usual');
    });

    testWidgets('needMore: pluralised, localized difficulty name',
        (tester) async {
      final (_, two) = await _format(
        tester,
        _run(
          comparison: const PaceComparison(
              verdict: PaceVerdict.needMoreRuns, previousRuns: 1),
        ),
      );
      expect(two, 'Play 2 more rounds of Medium Mode to see your usual');
      final (_, one) = await _format(
        tester,
        _run(
          comparison: const PaceComparison(
              verdict: PaceVerdict.needMoreRuns, previousRuns: 2),
        ),
        difficulty: Difficulty.hard,
      );
      expect(one, 'Play 1 more round of Hard Mode to see your usual');
      // Never the raw enum name.
      expect(one, isNot(contains('hard ')));
    });

    testWidgets('locale decimal separator (de)', (tester) async {
      final (value, note) =
          await _format(tester, _run(), locale: const Locale('de'));
      expect(value, '1,4 s / Antwort');
      expect(note, '0,2 s schneller als sonst');
    });

    testWidgets('hidden: no comparison, < 3 answers, or tutorial',
        (tester) async {
      expect(await _format(tester, _run(comparison: null)), (null, null));
      expect(await _format(tester, _run(answers: 2)), (null, null));
      expect(await _format(tester, _run(isTutorial: true)), (null, null));
    });
  });
}
