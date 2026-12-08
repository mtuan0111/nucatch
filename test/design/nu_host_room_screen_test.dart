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
    testWidgets('shows the room code once generated', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuHostRoomScreen(roomCode: '4729'),
      );
      expect(find.byType(NuRoomCode), findsOneWidget);
      expect(find.byType(NuRoomCodeTile), findsNWidgets(4));
    });

    testWidgets('omits the room code section before one is generated',
        (tester) async {
      await _pumpAtSize(tester, const Size(390, 844), const NuHostRoomScreen());
      expect(find.byType(NuRoomCode), findsNothing);
    });

    testWidgets('Ready button triggers its callback once the guest joins',
        (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuHostRoomScreen(guestJoined: true, onReady: () => taps++),
      );
      await tester.tap(find.text('READY'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('hides the Ready button once you are already ready',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuHostRoomScreen(guestJoined: true, youReady: true),
      );
      expect(find.text('READY'), findsNothing);
    });

    testWidgets('shows the warning banner text when set', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuHostRoomScreen(warningText: 'Stay close together'),
      );
      expect(find.text('Stay close together'), findsOneWidget);
    });
  });

  group('landscape', () {
    testWidgets('no overflow at 844x390 with VI locale', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        const NuHostRoomScreen(
          roomCode: '4729',
          guestJoined: true,
          warningText: 'Stay close',
        ),
        locale: const Locale('vi'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Phòng Chủ'), findsOneWidget);
    });

    testWidgets('no overflow at 1280x800 (tablet landscape)', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(1280, 800),
        const NuHostRoomScreen(roomCode: '4729', guestJoined: true),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Vietnamese locale renders the VI strings (portrait)',
      (tester) async {
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      const NuHostRoomScreen(),
      locale: const Locale('vi'),
    );
    expect(find.text('Phòng Chủ'), findsOneWidget);
  });
}
