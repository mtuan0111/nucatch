import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    home: child,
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
}

void main() {
  group('portrait (phone)', () {
    testWidgets('Solo Mode triggers its callback', (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuSelectPlayModeScreen(onSolo: () => taps++),
      );
      await tester.tap(find.text('Solo Mode'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('Combat Mode triggers its callback', (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuSelectPlayModeScreen(onCombat: () => taps++),
      );
      await tester.tap(find.text('Combat Mode'));
      await tester.pump();
      expect(taps, 1);
    });
  });

  group('landscape', () {
    testWidgets('renders Solo and Combat side by side', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        NuSelectPlayModeScreen(onSolo: () {}, onCombat: () {}),
      );
      final soloX = tester.getCenter(find.text('Solo Mode')).dx;
      final combatX = tester.getCenter(find.text('Combat Mode')).dx;
      expect(soloX, lessThan(combatX - 50));
    });

    testWidgets('no overflow at 844x390 with VI locale', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        NuSelectPlayModeScreen(onSolo: () {}, onCombat: () {}),
        locale: const Locale('vi'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Chọn chế độ chơi'), findsOneWidget);
    });

    testWidgets('no overflow at 1280x800 (tablet landscape)', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(1280, 800),
        NuSelectPlayModeScreen(onSolo: () {}, onCombat: () {}),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Vietnamese locale renders the VI strings (portrait)',
      (tester) async {
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      NuSelectPlayModeScreen(onSolo: () {}, onCombat: () {}),
      locale: const Locale('vi'),
    );
    expect(find.text('Chọn chế độ chơi'), findsOneWidget);
    expect(find.text('Chơi đơn'), findsOneWidget);
    expect(find.text('Chế độ đối kháng'), findsOneWidget);
  });
}
