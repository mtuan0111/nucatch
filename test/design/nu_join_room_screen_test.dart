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
    testWidgets('tapping a discovered host reports its index', (tester) async {
      int? tapped;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuJoinRoomScreen(
          hostNames: const ['Player-1234', 'Player-5678'],
          onHostTap: (i) => tapped = i,
        ),
      );
      await tester.tap(find.text('Player-5678'));
      await tester.pump();
      expect(tapped, 1);
    });

    testWidgets('empty-state message shows when no hosts are found',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuJoinRoomScreen(hostNames: []),
      );
      expect(find.text('No hosts found nearby'), findsOneWidget);
    });

    testWidgets('Ready button triggers its callback once joined',
        (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuJoinRoomScreen(joined: true, onReady: () => taps++),
      );
      await tester.tap(find.text('READY'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('shows a connecting status instead of the host list',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        NuJoinRoomScreen(
          hostNames: const ['Player-1234'],
          connectingTo: 'Player-1234',
        ),
      );
      expect(find.textContaining('Player-1234'), findsWidgets);
    });
  });

  group('landscape', () {
    testWidgets('no overflow at 844x390 with VI locale', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        const NuJoinRoomScreen(hostNames: ['Player-1234']),
        locale: const Locale('vi'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Tham gia phòng'), findsOneWidget);
    });

    testWidgets('no overflow at 1280x800 (tablet landscape)', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(1280, 800),
        const NuJoinRoomScreen(hostNames: ['Player-1234', 'Player-5678']),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Vietnamese locale renders the VI strings (portrait)',
      (tester) async {
    await _pumpAtSize(
      tester,
      const Size(390, 844),
      const NuJoinRoomScreen(hostNames: []),
      locale: const Locale('vi'),
    );
    expect(find.text('Tham gia phòng'), findsOneWidget);
  });
}
