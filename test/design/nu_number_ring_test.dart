import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

class _Harness extends StatelessWidget {
  final Widget child;
  final NuThemeId themeId;
  const _Harness({required this.child, this.themeId = NuThemeId.tealGlow});

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(themeId);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: bundle.toThemeData(),
      // See `test/design/nu_home_screen_test.dart` for why `copyWith` (not a
      // fresh `MediaQueryData(disableAnimations: true)`) is required here —
      // the latter resets `size` to zero and silently breaks layout.
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(gradient: bundle.theme.background),
            child: child,
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('renders the value', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(value: '34', progress: 0.75, size: 200),
    ));
    await tester.pump();
    expect(find.text('34'), findsOneWidget);
    expect(find.bySemanticsLabel('Number 34'), findsOneWidget);
  });

  testWidgets('progress change tweens without throwing', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(value: '5', progress: 1.0, size: 200),
    ));
    await tester.pump();

    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(value: '5', progress: 0.2, size: 200),
    ));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.takeException(), isNull);
  });

  testWidgets('correct/wrong feedback plays without throwing', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(value: '5', progress: 0.5, size: 200),
    ));
    await tester.pump();

    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(
        value: '5',
        progress: 0.5,
        size: 200,
        feedback: NuRingFeedback.correct,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(value: '5', progress: 0.5, size: 200),
    ));
    await tester.pumpWidget(const _Harness(
      child: NuNumberRing(
        value: '5',
        progress: 0.5,
        size: 200,
        feedback: NuRingFeedback.wrong,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  });

  group('Kind Miss missNote', () {
    // Every theme with its own C17 builder (Christmas / Lunar bridge to Teal
    // Glow's) — the note is one shared helper, so it must show everywhere.
    for (final id in NuThemeId.values) {
      testWidgets('${id.name}: shows the note instead of the digits',
          (tester) async {
        await tester.pumpWidget(_Harness(
          themeId: id,
          child: const Center(
            child: NuNumberRing(
              value: '34',
              progress: 0.5,
              size: 180,
              missNote: 'So close! It was 1234',
            ),
          ),
        ));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('So close! It was 1234'), findsOneWidget);
        expect(find.text('34'), findsNothing);
        expect(find.bySemanticsLabel('So close! It was 1234'), findsOneWidget);
      });
    }

    testWidgets('null keeps the digits and the number label', (tester) async {
      await tester.pumpWidget(const _Harness(
        child: NuNumberRing(value: '34', progress: 0.5, size: 200),
      ));
      await tester.pump();
      expect(find.text('34'), findsOneWidget);
      expect(find.bySemanticsLabel('Number 34'), findsOneWidget);
    });

    testWidgets('a long localized note fits inside the ring', (tester) async {
      const note = 'Nicht diese Ziffer – mach weiter, Nicht diese Ziffer';
      await tester.pumpWidget(const _Harness(
        child: Center(
          child: NuNumberRing(
            value: '',
            progress: 0.5,
            size: 180,
            missNote: note,
          ),
        ),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final ring = tester.getRect(find.byType(NuNumberRing));
      final text = tester.getRect(find.text(note));
      expect(text.width, lessThanOrEqualTo(ring.width * 0.7 + 0.5));
      expect(ring.contains(text.topLeft), isTrue);
      expect(ring.contains(text.bottomRight), isTrue);
    });

    testWidgets('note swaps back to the digits without throwing',
        (tester) async {
      await tester.pumpWidget(const _Harness(
        child: NuNumberRing(
          value: '12',
          progress: 0.5,
          size: 200,
          missNote: 'Not that one — keep going',
          feedback: NuRingFeedback.wrong,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const _Harness(
        child: NuNumberRing(value: '12', progress: 0.5, size: 200),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('Not that one — keep going'), findsNothing);
    });
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 260)),
      (name: 'tablet', size: Size(1280, 260)),
    ]) {
      testWidgets('${size.name} — static ring', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Center(
            child: NuNumberRing(value: '34', progress: 0.75, size: 230),
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_number_ring_teal_${size.name}.png'),
        );
      });
    }
  });
}
