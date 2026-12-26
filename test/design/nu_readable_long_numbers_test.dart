import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/digit_grouping.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Readable Long Numbers (idea 2026-12-26-03): the wired adapters hand the
/// Nu widgets a thin-space-grouped value. It must fit the ring on phone and
/// tablet, and every screen-reader label must still speak the raw digits.

Widget _wrap(Widget child) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    // `copyWith` keeps the window-sized MediaQuery (see
    // `test/design/nu_gameplay_screen_test.dart`).
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child,
      ),
    ),
  );
}

Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_wrap(child));
  await tester.pump();
  await tester.pump();
}

const _raw = '123456789012';
final _grouped = groupDigits(_raw);

/// Any semantics label carrying the display-only separator.
final _anyThinSpace = find.bySemanticsLabel(RegExp(kDigitGroupSeparator));

void main() {
  test('the 12-digit sample is grouped', () {
    expect(_grouped, '123\u2009456\u2009789\u2009012');
  });

  const sizes = {
    'phone': Size(390, 844),
    'tablet': Size(1024, 1366),
    'phone landscape': Size(844, 390),
  };

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('a 12-digit grouped value fits the ring ($name)',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpAtSize(
        tester,
        size,
        NuGameplayScreen(
          level: '10-1',
          score: '900',
          hudProgress: 0.6,
          stars: 3,
          ringValue: _grouped,
          ringProgress: 0.75,
          onDigit: (_) {},
        ),
      );
      expect(tester.takeException(), isNull);

      final text = find.text(_grouped);
      expect(text, findsOneWidget);
      final ring = tester.getRect(find.byType(NuNumberRing));
      final digits = tester.getRect(text);
      expect(ring.contains(digits.topLeft), isTrue,
          reason: 'digits $digits vs ring $ring');
      expect(ring.contains(digits.bottomRight), isTrue,
          reason: 'digits $digits vs ring $ring');

      // The ring speaks the raw digits.
      expect(find.bySemanticsLabel('Number $_raw'), findsOneWidget);
      expect(_anyThinSpace, findsNothing);
      semantics.dispose();
    });
  }

  testWidgets('Pick Right: grouped question and choices speak raw digits',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      NuGameplayScreen(
        level: '9-1',
        score: '900',
        hudProgress: 0.6,
        ringProgress: 0.75,
        isPickRightMode: true,
        questionExpression: groupDigits('30000 × 40000 = ?'),
        equations: [
          for (final e in ['1200000000', '1200000010', '1199999999'])
            groupDigits(e),
        ],
        onSelectEquation: (_) {},
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('1\u2009200\u2009000\u2009000'), findsOneWidget);
    expect(find.bySemanticsLabel('Number 30000 × 40000 = ?'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^1200000000')), findsOneWidget);
    expect(_anyThinSpace, findsNothing);
    semantics.dispose();
  });

  testWidgets('Game Over: grouped answer, raw digits in the summary label',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      NuGameOverScreen(
        playedAt: DateTime(2026, 12, 26, 9),
        answer: _grouped,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text(_grouped), findsOneWidget);
    expect(
        find.bySemanticsLabel(RegExp('The answer was $_raw')), findsOneWidget);
    expect(_anyThinSpace, findsNothing);
    semantics.dispose();
  });
}
