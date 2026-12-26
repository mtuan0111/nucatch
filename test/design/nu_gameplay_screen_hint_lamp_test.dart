import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Hint Lamp (idea 2026-12-25-03) on [NuGameplayScreen]: one small
/// lightbulb [NuIconButton] at the end of the Regular HUD row — hidden by
/// default and in Pick Right, disabled through the button's own styling,
/// never overlapping the keypad, in every theme and layout.

Widget _wrap(Widget child, {NuThemeId id = NuThemeId.tealGlow}) {
  final bundle = NuThemeRegistry.of(id);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child,
      ),
    ),
  );
}

Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child,
    {NuThemeId id = NuThemeId.tealGlow}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_wrap(child, id: id));
  await tester.pump();
  await tester.pump();
}

const _chase = NuBestChase(
  progress: 0.4,
  label: 'Best 1,240',
  semanticsLabel: 'Best 1,240',
);

NuGameplayScreen _screen({
  bool show = true,
  bool enabled = true,
  VoidCallback? onHintLamp,
  String? label,
  bool pickRight = false,
  NuBestChase? chase,
}) =>
    NuGameplayScreen(
      level: '3 - 2',
      score: '1,180',
      hudProgress: 0.6,
      stars: pickRight ? null : 4,
      ringValue: '',
      ringProgress: 0.75,
      bestChase: chase,
      onDigit: (_) {},
      onShuffle: () {},
      showHintLamp: show,
      hintLampEnabled: enabled,
      onHintLamp: onHintLamp ?? () {},
      hintLampSemanticLabel: label,
      isPickRightMode: pickRight,
      questionExpression: '12 + 7 = ?',
      equations: const ['19', '17', '21'],
    );

Finder get _lamp => find.byWidgetPredicate(
    (w) => w is NuIconButton && w.icon == Icons.lightbulb_outline);

void main() {
  const phone = Size(390, 844);

  testWidgets('hidden by default (no reserved slot)', (tester) async {
    await _pumpAtSize(
      tester,
      phone,
      const NuGameplayScreen(level: '1 - 1', score: '0', ringProgress: 1),
    );
    expect(_lamp, findsNothing);
  });

  testWidgets('hidden when showHintLamp is false', (tester) async {
    await _pumpAtSize(tester, phone, _screen(show: false));
    expect(_lamp, findsNothing);
  });

  testWidgets('never shown in Pick Right, even if asked', (tester) async {
    await _pumpAtSize(tester, phone, _screen(pickRight: true));
    expect(_lamp, findsNothing);
  });

  testWidgets('enabled: tap calls onHintLamp', (tester) async {
    var taps = 0;
    await _pumpAtSize(tester, phone, _screen(onHintLamp: () => taps++));
    expect(_lamp, findsOneWidget);
    expect(tester.widget<NuIconButton>(_lamp).onPressed, isNotNull);
    await tester.tap(_lamp);
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('disabled: shown, tap does nothing', (tester) async {
    var taps = 0;
    await _pumpAtSize(
        tester, phone, _screen(enabled: false, onHintLamp: () => taps++));
    expect(_lamp, findsOneWidget);
    expect(tester.widget<NuIconButton>(_lamp).onPressed, isNull);
    await tester.tap(_lamp, warnIfMissed: false);
    await tester.pump();
    expect(taps, 0);
  });

  testWidgets('semantics label: localized default, override when used',
      (tester) async {
    await _pumpAtSize(tester, phone, _screen());
    expect(tester.widget<NuIconButton>(_lamp).semanticLabel,
        'Show the first digit (half points)');
    await _pumpAtSize(
        tester, phone, _screen(label: 'Hint used for this number'));
    expect(tester.widget<NuIconButton>(_lamp).semanticLabel,
        'Hint used for this number');
  });

  group('placement', () {
    for (final (name, size) in [
      ('small phone portrait', const Size(360, 640)),
      ('phone portrait', phone),
      ('iPad portrait', const Size(820, 1180)),
      ('landCompact', const Size(844, 390)),
      ('landWide', const Size(1280, 800)),
    ]) {
      testWidgets('$name: on the HUD row, above the keypad, no overflow',
          (tester) async {
        await _pumpAtSize(tester, size, _screen(chase: _chase));
        expect(tester.takeException(), isNull);
        final lamp = tester.getRect(_lamp);
        final hud = tester.getRect(find.byType(NuHud));
        // Same row as the HUD: vertically inside its band, to its right.
        expect(lamp.center.dy, greaterThanOrEqualTo(hud.top));
        expect(lamp.center.dy, lessThanOrEqualTo(hud.bottom));
        expect(lamp.left, greaterThanOrEqualTo(hud.right));
        // Fully on screen.
        expect(lamp.right, lessThanOrEqualTo(size.width));
        // Never overlapping any key.
        for (final key in find.byType(NuKey).evaluate()) {
          final r = tester.getRect(find.byWidget(key.widget));
          expect(r.overlaps(lamp), isFalse, reason: '$name key $r');
        }
      });
    }

    testWidgets('a capped HUD keeps its width beside the lamp', (tester) async {
      const size = Size(1280, 800);
      await _pumpAtSize(tester, size, _screen(show: false));
      final plain = tester.getSize(find.byType(NuHud)).width;
      await _pumpAtSize(tester, size, _screen());
      expect(tester.getSize(find.byType(NuHud)).width, plain);
    });
  });

  group('every theme', () {
    for (final id in NuThemeId.values) {
      testWidgets('$id: renders enabled and disabled without overflow',
          (tester) async {
        await _pumpAtSize(tester, const Size(360, 640), _screen(chase: _chase),
            id: id);
        expect(tester.takeException(), isNull);
        expect(_lamp, findsOneWidget);
        await _pumpAtSize(tester, const Size(360, 640),
            _screen(enabled: false, chase: _chase),
            id: id);
        expect(tester.takeException(), isNull);
        expect(_lamp, findsOneWidget);
      });
    }
  });
}
