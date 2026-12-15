import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

Widget _wrap(Widget child) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    home: child,
  );
}

NuGameplayScreen _regular(int token, NuComboBurstTier tier) => NuGameplayScreen(
      level: '3-1',
      score: '60',
      hudProgress: 0.6,
      stars: 2,
      ringValue: '34',
      ringProgress: 0.75,
      comboBurstToken: token,
      comboBurstTier: tier,
      onDigit: (_) {},
      onShuffle: () {},
      onPause: () {},
    );

NuGameplayScreen _pickRight(int token, NuComboBurstTier tier) =>
    NuGameplayScreen(
      level: '3-1',
      score: '60',
      hudProgress: 0.6,
      ringProgress: 0.75,
      isPickRightMode: true,
      questionExpression: '12 + 7 = ?',
      equations: const ['19', '17', '21'],
      comboBurstToken: token,
      comboBurstTier: tier,
      onSelectEquation: (_) {},
      onShuffle: () {},
      onPause: () {},
    );

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Lets the in-flight burst finish without `pumpAndSettle` (the screen has
/// other long-running animations).
Future<void> _drain(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  const phone = Size(390, 844);
  const phoneLand = Size(844, 390);

  testWidgets('Regular: a token bump plays the localized word in the ring slot',
      (tester) async {
    await _setSize(tester, phone);
    await tester.pumpWidget(_wrap(_regular(0, NuComboBurstTier.great)));
    await tester.pump();
    expect(find.text('GREAT'), findsNothing);

    await tester.pumpWidget(_wrap(_regular(1, NuComboBurstTier.great)));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('GREAT'), findsOneWidget);

    expect(find.byType(NuEmotionBurst), findsOneWidget);
    expect(find.byType(NuComboBurst), findsNothing);

    // PM override: the Regular burst is clipped to the ring's slot so it can
    // never paint over the keypad.
    final clip = find.ancestor(
        of: find.byType(NuEmotionBurst), matching: find.byType(ClipRect));
    expect(clip, findsWidgets);
    final clipRect = tester.getRect(clip.first);
    final keypadRect = tester.getRect(find.byType(NuKeypad).first);
    expect(clipRect.bottom, lessThanOrEqualTo(keypadRect.top + 0.5));
    await _drain(tester);
    expect(find.text('GREAT'), findsNothing);
  });

  testWidgets('Regular landscape: burst clip never overlaps either keypad',
      (tester) async {
    await _setSize(tester, phoneLand);
    await tester.pumpWidget(_wrap(_regular(0, NuComboBurstTier.unreal)));
    await tester.pumpWidget(_wrap(_regular(1, NuComboBurstTier.unreal)));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('UNREAL'), findsWidgets); // gold stroke + fill
    final clipRect = tester.getRect(find
        .ancestor(
            of: find.byType(NuEmotionBurst), matching: find.byType(ClipRect))
        .first);
    for (final e in find.byType(NuKeypad).evaluate()) {
      final r = tester.getRect(find.byWidget(e.widget));
      expect(clipRect.overlaps(r), isFalse, reason: 'keypad at $r');
    }
    expect(tester.takeException(), isNull);
    await _drain(tester);
  });

  testWidgets('Pick Right uses the compact burst', (tester) async {
    await _setSize(tester, phone);
    await tester.pumpWidget(_wrap(_pickRight(0, NuComboBurstTier.perfect)));
    await tester.pumpWidget(_wrap(_pickRight(1, NuComboBurstTier.perfect)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('PERFECT'), findsWidgets);
    expect(
        tester.widget<NuComboBurst>(find.byType(NuComboBurst)).compact, isTrue);
    await _drain(tester);
  });

  testWidgets(
      'Unreal: one burst on a 2.7 × ringSize canvas, with a gold edge vignette',
      (tester) async {
    await _setSize(tester, phone);
    await tester.pumpWidget(_wrap(_regular(0, NuComboBurstTier.unreal)));
    await tester.pumpWidget(_wrap(_regular(1, NuComboBurstTier.unreal)));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.byType(NuEmotionBurst), findsOneWidget);
    final burst = tester.widget<NuEmotionBurst>(find.byType(NuEmotionBurst));
    expect(burst.preset.vignette, isNotNull);
    final overflow = tester.widget<OverflowBox>(find
        .ancestor(
            of: find.byType(NuEmotionBurst), matching: find.byType(OverflowBox))
        .first);
    expect(overflow.maxWidth,
        closeTo(burst.ringSize * NuComboBurst.regularCanvasFraction, 1e-9));
    expect(overflow.maxHeight,
        closeTo(burst.ringSize * NuComboBurst.regularCanvasFraction, 1e-9));
    await _drain(tester);
  });

  testWidgets('announces the word to assistive tech on a bump', (tester) async {
    await _setSize(tester, phone);
    final messages = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
        SystemChannels.accessibility, (message) async {
      messages.add(message);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility, null));

    await tester.pumpWidget(_wrap(_regular(0, NuComboBurstTier.good)));
    await tester.pump();
    expect(messages.toString(), isNot(contains('Good')));
    await tester.pumpWidget(_wrap(_regular(1, NuComboBurstTier.good)));
    await tester.pump();
    expect(messages.toString(), contains('Good'));
    await _drain(tester);
  });
}
