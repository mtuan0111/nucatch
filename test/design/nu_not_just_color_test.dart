import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Not Just Color (idea 2026-12-25-06): right and wrong differ by shape
/// (check / cross) as well as colour, the glyphs read the (optionally
/// colour-safe) `success`/`error` tokens, and Settings has the switch.
///
/// Teal Glow plus Holo HUD — a second theme whose feedback reads `success`.

const _themes = [NuThemeId.tealGlow, NuThemeId.holoHud];

// One ThemeData per (theme, switch): a fresh instance on every pump would
// make MaterialApp's AnimatedTheme lerp between two equal themes, nudging
// colours by float noise.
final _cache = <(NuThemeId, bool), ThemeData>{};
ThemeData _data(NuThemeId id, bool safe) => _cache.putIfAbsent(
    (id, safe), () => NuThemeRegistry.of(id).toThemeData(colourSafe: safe));

NuTheme _nu(NuThemeId id, bool safe) => _data(id, safe).extension<NuTheme>()!;

Widget _harness(
  Widget child, {
  required NuThemeId id,
  bool safe = false,
  bool reduceMotion = false,
}) {
  final data = _data(id, safe);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: data,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration:
              BoxDecoration(gradient: data.extension<NuTheme>()!.background),
          child: Center(child: child),
        ),
      ),
    ),
  );
}

NuNumberRing _ring({
  NuRingFeedback feedback = NuRingFeedback.none,
  String? missNote,
}) =>
    NuNumberRing(
      value: '5',
      progress: 0.5,
      size: 220,
      feedback: feedback,
      missNote: missNote,
      correctLabel: 'Correct',
      wrongLabel: 'Wrong',
    );

Widget _choices({
  int? selectedOption,
  int? correctIndex,
  bool isCorrectAnimating = false,
  bool showCorrectAnswer = false,
}) =>
    SizedBox(
      width: 340,
      height: 360,
      child: NuEquationChoices(
        equations: const ['19', '17', '21'],
        selectedOption: selectedOption,
        correctIndex: correctIndex,
        isCorrectAnimating: isCorrectAnimating,
        showCorrectAnswer: showCorrectAnswer,
        onSelect: (_) {},
        correctLabel: 'Correct',
        wrongLabel: 'Wrong',
      ),
    );

/// Every [AnimatedOpacity] above [text]'s card, nearest first or not —
/// only their target opacities matter.
List<double> _opacitiesAbove(WidgetTester tester, String text) => tester
    .widgetList<AnimatedOpacity>(
      find.ancestor(
          of: find.text(text), matching: find.byType(AnimatedOpacity)),
    )
    .map((w) => w.opacity)
    .toList();

void main() {
  for (final id in _themes) {
    for (final safe in [false, true]) {
      final tag = '${id.name}${safe ? ' (colour-safe)' : ''}';

      group('$tag NuNumberRing', () {
        testWidgets('correct shows a labelled check in success',
            (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_harness(_ring(), id: id, safe: safe));
          await tester.pumpWidget(_harness(
            _ring(feedback: NuRingFeedback.correct),
            id: id,
            safe: safe,
          ));
          await tester.pump(const Duration(milliseconds: 300));

          final check = find.byIcon(Icons.check_rounded);
          expect(check, findsOneWidget);
          expect(find.byIcon(Icons.close_rounded), findsNothing);
          final colour = tester.widget<Icon>(check).color;
          expect(colour, _nu(id, safe).success);
          if (safe) {
            expect(colour, NuThemeRegistry.of(id).theme.colourSafeSuccess);
          }
          expect(find.bySemanticsLabel('Correct'), findsOneWidget);
          handle.dispose();
        });

        testWidgets('the check fades in (motion on), then goes with feedback',
            (tester) async {
          await tester.pumpWidget(_harness(_ring(), id: id, safe: safe));
          await tester.pumpWidget(_harness(
            _ring(feedback: NuRingFeedback.correct),
            id: id,
            safe: safe,
          ));
          double opacity() => tester
              .widget<Opacity>(find
                  .ancestor(
                    of: find.byIcon(Icons.check_rounded),
                    matching: find.byType(Opacity),
                  )
                  .first)
              .opacity;
          expect(opacity(), lessThan(1));
          await tester.pump(const Duration(milliseconds: 400));
          expect(opacity(), 1);

          await tester.pumpWidget(_harness(_ring(), id: id, safe: safe));
          await tester.pump();
          expect(find.byIcon(Icons.check_rounded), findsNothing);
          expect(find.text('5'), findsOneWidget);
        });

        testWidgets('a miss line leads with a labelled cross in error',
            (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_harness(
            _ring(feedback: NuRingFeedback.wrong, missNote: 'So close! 42'),
            id: id,
            safe: safe,
          ));
          await tester.pump(const Duration(milliseconds: 100));

          final cross = find.byIcon(Icons.close_rounded);
          expect(cross, findsOneWidget);
          expect(find.byIcon(Icons.check_rounded), findsNothing);
          expect(find.text('So close! 42'), findsOneWidget);
          final colour = tester.widget<Icon>(cross).color;
          expect(colour, _nu(id, safe).error);
          if (safe) {
            expect(colour, NuThemeRegistry.of(id).theme.colourSafeError);
          }
          // The cross sits at the start of the same line (one beat).
          expect(
            tester.getCenter(cross).dx,
            lessThan(tester.getCenter(find.text('So close! 42')).dx),
          );
          expect(find.bySemanticsLabel('Wrong'), findsOneWidget);
          expect(find.bySemanticsLabel('So close! 42'), findsOneWidget);
          handle.dispose();
        });
      });

      group('$tag NuEquationChoices', () {
        testWidgets('a correct pick gets a check in success', (tester) async {
          final handle = tester.ensureSemantics();
          // Idle first: the group's exit fade starts from full opacity (a
          // first frame already at the exit target would drop semantics).
          await tester.pumpWidget(_harness(
            _choices(correctIndex: 1),
            id: id,
            safe: safe,
          ));
          await tester.pumpWidget(_harness(
            _choices(
                selectedOption: 1, correctIndex: 1, isCorrectAnimating: true),
            id: id,
            safe: safe,
          ));
          await tester.pump(const Duration(milliseconds: 16));

          final check = find.byIcon(Icons.check_rounded);
          expect(check, findsOneWidget);
          expect(find.byIcon(Icons.close_rounded), findsNothing);
          expect(tester.widget<Icon>(check).color, _nu(id, safe).success);
          // Inside the picked card, beside its label.
          expect(
            (tester.getCenter(check).dy - tester.getCenter(find.text('17')).dy)
                .abs(),
            lessThan(2),
          );
          expect(find.bySemanticsLabel('Correct'), findsOneWidget);
          handle.dispose();
        });

        testWidgets(
            'a wrong pick gets a cross and stays opaque; the revealed card a '
            'check', (tester) async {
          final handle = tester.ensureSemantics();
          final nu = _nu(id, safe);
          await tester.pumpWidget(_harness(
            _choices(
                selectedOption: 0, correctIndex: 1, showCorrectAnswer: true),
            id: id,
            safe: safe,
          ));
          await tester.pump(const Duration(milliseconds: 400));

          final cross = find.byIcon(Icons.close_rounded);
          final check = find.byIcon(Icons.check_rounded);
          expect(cross, findsOneWidget);
          expect(check, findsOneWidget);
          expect(tester.widget<Icon>(cross).color, nu.error);
          // Cross on the picked card (19), check on the answer (17).
          expect(
              (tester.getCenter(cross).dy -
                      tester.getCenter(find.text('19')).dy)
                  .abs(),
              lessThan(2));
          expect(
              (tester.getCenter(check).dy -
                      tester.getCenter(find.text('17')).dy)
                  .abs(),
              lessThan(2));

          // The picked wrong card is exempt from the reveal fade; the other
          // wrong card still fades.
          expect(_opacitiesAbove(tester, '19'), everyElement(1.0));
          expect(_opacitiesAbove(tester, '21'), contains(0.12));

          // The revealed card reads the (swapped) success tokens.
          if (id == NuThemeId.tealGlow) {
            // Solid success-gradient fill: the check takes the label ink.
            expect(tester.widget<Icon>(check).color, nu.onSurface);
            final fill = tester
                .widgetList<Container>(find.ancestor(
                    of: find.text('17'), matching: find.byType(Container)))
                .map((c) => c.decoration)
                .whereType<BoxDecoration>()
                .firstWhere((d) => d.gradient != null);
            // Lerped against the pressed gradient at t = 0, so compare
            // colours rather than identity.
            final got = fill.gradient!.colors;
            final want = nu.gradSuccess.colors;
            expect(got.length, want.length);
            for (var i = 0; i < want.length; i++) {
              expect(got[i].r, closeTo(want[i].r, 0.01));
              expect(got[i].g, closeTo(want[i].g, 0.01));
              expect(got[i].b, closeTo(want[i].b, 0.01));
            }
          } else {
            expect(tester.widget<Icon>(check).color, nu.success);
            final fill = tester
                .widgetList<Container>(find.ancestor(
                    of: find.text('17'), matching: find.byType(Container)))
                .map((c) => c.decoration)
                .whereType<ShapeDecoration>()
                .first;
            expect(fill.color, nu.success.withValues(alpha: 0.12));
          }
          if (safe) {
            final base = NuThemeRegistry.of(id).theme;
            expect(nu.success, base.colourSafeSuccess);
            expect(tester.widget<Icon>(cross).color, base.colourSafeError);
          }
          expect(find.bySemanticsLabel('Wrong'), findsOneWidget);
          expect(find.bySemanticsLabel('Correct'), findsOneWidget);
          handle.dispose();
        });

        testWidgets('a stale selection on a fresh question shows no glyph',
            (tester) async {
          // `selectedOption` survives into the next question in the blocs;
          // the check must never give the answer away.
          await tester.pumpWidget(_harness(
            _choices(selectedOption: 1, correctIndex: 1),
            id: id,
            safe: safe,
          ));
          await tester.pump();
          expect(find.byIcon(Icons.check_rounded), findsNothing);
          expect(find.byIcon(Icons.close_rounded), findsNothing);
        });

        testWidgets('the label does not move when a glyph appears',
            (tester) async {
          await tester.pumpWidget(_harness(
            _choices(correctIndex: 1),
            id: id,
            safe: safe,
          ));
          await tester.pump();
          final before = tester.getCenter(find.text('17'));
          await tester.pumpWidget(_harness(
            _choices(
                selectedOption: 1, correctIndex: 1, isCorrectAnimating: true),
            id: id,
            safe: safe,
            reduceMotion: true,
          ));
          await tester.pump(const Duration(milliseconds: 500));
          // The group's own exit scale is centred on the group; compare the
          // label against its card instead of the screen.
          final card = find
              .ancestor(of: find.text('17'), matching: find.byType(Padding))
              .first;
          expect(
            (tester.getCenter(find.text('17')).dx - tester.getCenter(card).dx)
                .abs(),
            lessThan(1),
          );
          expect(before.dx, closeTo(tester.getCenter(card).dx, 40));
        });
      });
    }
  }

  testWidgets('reduced motion: the check is fully visible at once',
      (tester) async {
    await tester.pumpWidget(
        _harness(_ring(), id: NuThemeId.tealGlow, reduceMotion: true));
    await tester.pumpWidget(_harness(
      _ring(feedback: NuRingFeedback.correct),
      id: NuThemeId.tealGlow,
      reduceMotion: true,
    ));
    // No time passes: no fade in progress.
    final check = find.byIcon(Icons.check_rounded);
    expect(check, findsOneWidget);
    final fades = tester.widgetList<Opacity>(
        find.ancestor(of: check, matching: find.byType(Opacity)));
    expect(fades.every((o) => o.opacity == 1), isTrue);
    expect(
      find.ancestor(
          of: check, matching: find.byType(TweenAnimationBuilder<double>)),
      findsNothing,
    );
    // The digits (which don't explode under reduced motion) step aside.
    expect(find.text('5'), findsNothing);
  });

  testWidgets('every theme renders both ring glyphs without throwing',
      (tester) async {
    for (final id in NuThemeId.values) {
      await tester.pumpWidget(_harness(_ring(), id: id, safe: true));
      await tester.pumpWidget(_harness(
        _ring(feedback: NuRingFeedback.correct),
        id: id,
        safe: true,
      ));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: id.name);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget, reason: id.name);

      await tester.pumpWidget(_harness(
        _ring(feedback: NuRingFeedback.wrong, missNote: 'Keep going'),
        id: id,
        safe: true,
      ));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: id.name);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget, reason: id.name);
      // Let every one-shot controller finish before the next theme.
      await tester.pump(const Duration(seconds: 1));
    }
  });

  testWidgets('every theme renders the choice glyphs without throwing',
      (tester) async {
    for (final id in NuThemeId.values) {
      await tester.pumpWidget(_harness(
        _choices(selectedOption: 0, correctIndex: 1, showCorrectAnswer: true),
        id: id,
        safe: true,
      ));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: id.name);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget, reason: id.name);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget, reason: id.name);
    }
  });

  group('Settings', () {
    Future<void> pumpSettings(WidgetTester tester, Widget child) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
        home: child,
      ));
      await tester.pump();
    }

    testWidgets('the colour-safe toggle shows and reports changes',
        (tester) async {
      final changes = <bool>[];
      await pumpSettings(
        tester,
        NuSettingsScreen(onColourSafeChanged: changes.add),
      );
      final label = find.text('Colour-blind friendly colours');
      await tester.scrollUntilVisible(label, 200,
          scrollable: find.byType(Scrollable).first);
      expect(label, findsOneWidget);
      expect(find.text('Blue for correct, orange for wrong'), findsOneWidget);

      final toggle = find.descendant(
        of: find.ancestor(of: label, matching: find.byType(NuPanel)),
        matching: find.byType(NuToggle),
      );
      expect(toggle, findsOneWidget);
      expect(tester.widget<NuToggle>(toggle).value, isFalse);
      // The label can land at the very bottom edge with its toggle just
      // off-screen (e.g. after the Music row was added above it).
      await tester.ensureVisible(toggle);
      await tester.pump();
      await tester.tap(toggle);
      await tester.pump();
      expect(changes, [true]);
    });

    testWidgets('the toggle reflects colourSafe: true', (tester) async {
      final changes = <bool>[];
      await pumpSettings(
        tester,
        NuSettingsScreen(colourSafe: true, onColourSafeChanged: changes.add),
      );
      final label = find.text('Colour-blind friendly colours');
      await tester.scrollUntilVisible(label, 200,
          scrollable: find.byType(Scrollable).first);
      final toggle = find.descendant(
        of: find.ancestor(of: label, matching: find.byType(NuPanel)),
        matching: find.byType(NuToggle),
      );
      expect(tester.widget<NuToggle>(toggle).value, isTrue);
      await tester.ensureVisible(toggle);
      await tester.pump();
      await tester.tap(toggle);
      await tester.pump();
      expect(changes, [false]);
    });
  });
}
