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
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: c!,
    ),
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
  await tester.pump();
}

void main() {
  group('portrait (phone)', () {
    testWidgets('Create Room triggers its callback', (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuCombatModeScreen(onCreateRoom: () => taps++),
      );
      await tester.tap(find.text('Create Room'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('Join Room triggers its callback', (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuCombatModeScreen(onJoinRoom: () => taps++),
      );
      await tester.tap(find.text('Join Room'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('shows the toast when toastMessage is set', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuCombatModeScreen(toastMessage: 'Advertising room!'),
      );
      expect(find.text('Advertising room!'), findsOneWidget);
    });
  });

  group('landscape', () {
    testWidgets('renders Create and Join side by side', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        NuCombatModeScreen(onCreateRoom: () {}, onJoinRoom: () {}),
      );
      final createX = tester.getCenter(find.text('Create Room')).dx;
      final joinX = tester.getCenter(find.text('Join Room')).dx;
      expect(createX, lessThan(joinX - 50));
    });

    testWidgets('no overflow at 844x390 with VI locale', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        NuCombatModeScreen(onCreateRoom: () {}, onJoinRoom: () {}),
        locale: const Locale('vi'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Chế độ đối kháng'), findsOneWidget);
    });

    testWidgets('no overflow at 1280x800 (tablet landscape)', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(1280, 800),
        NuCombatModeScreen(onCreateRoom: () {}, onJoinRoom: () {}),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Vietnamese locale renders the VI strings (portrait)',
      (tester) async {
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      NuCombatModeScreen(onCreateRoom: () {}, onJoinRoom: () {}),
      locale: const Locale('vi'),
    );
    expect(find.text('Chế độ đối kháng'), findsOneWidget);
    expect(find.text('Tạo phòng'), findsOneWidget);
    expect(find.text('Tham gia phòng'), findsOneWidget);
  });
}
