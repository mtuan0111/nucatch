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

/// The card the wired screen builds for [permanentlyDenied] / [couldNotConnect],
/// read from the real ARB strings.
Widget _helpCard(
  BuildContext context, {
  bool couldNotConnect = false,
  bool permanentlyDenied = false,
  VoidCallback? onPrimary,
  VoidCallback? onAlternative,
}) {
  final t = AppLocalizations.of(context)!;
  return NuConnectionHelpCard(
    message: couldNotConnect
        ? t.connectionHelpCouldNotConnectMessage
        : t.connectionHelpPermissionMessage,
    primaryLabel: permanentlyDenied && !couldNotConnect
        ? t.connectionHelpOpenSettings
        : t.connectionHelpTryAgain,
    onPrimary: onPrimary ?? () {},
    alternativeLabel: t.connectionHelpPlayPassAndPlay,
    onAlternative: onAlternative ?? () {},
  );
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

  group('Friendly Connection Help', () {
    const waitingHint = 'Ask a friend to open Combat > Join on a phone nearby.';

    testWidgets('waiting hint shows under the room code while waiting',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        const NuHostRoomScreen(
          roomCode: '4729',
          statusText: 'Waiting for a guest',
          waitingHint: waitingHint,
        ),
      );
      expect(find.text(waitingHint), findsOneWidget);
      expect(find.text('Waiting for a guest'), findsOneWidget);
      expect(find.byType(NuConnectionHelpCard), findsNothing);
      final codeBottom = tester.getBottomLeft(find.byType(NuRoomCode)).dy;
      expect(tester.getTopLeft(find.text(waitingHint)).dy,
          greaterThan(codeBottom));
    });

    testWidgets('permission denied: card replaces the waiting area, Try again',
        (tester) async {
      var primary = 0;
      var alternative = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        Builder(
          builder: (context) => NuHostRoomScreen(
            roomCode: '4729',
            statusText: 'Waiting for a guest',
            connectionStatusText: 'Advertising',
            warningText: 'Stay close together',
            waitingHint: waitingHint,
            helpCard: _helpCard(
              context,
              onPrimary: () => primary++,
              onAlternative: () => alternative++,
            ),
          ),
        ),
      );
      expect(find.byType(NuConnectionHelpCard), findsOneWidget);
      expect(
          find.text(
              'NuCatch needs Bluetooth permission to find nearby players.'),
          findsOneWidget);
      // The status line, the Bluetooth row and the hint are replaced;
      // room code and warning stay where they are.
      expect(find.text('Waiting for a guest'), findsNothing);
      expect(find.text('Advertising'), findsNothing);
      expect(find.text(waitingHint), findsNothing);
      expect(find.byType(NuRoomCode), findsOneWidget);
      expect(find.text('Stay close together'), findsOneWidget);

      expect(
          find.textContaining(RegExp(r'^open settings$', caseSensitive: false)),
          findsNothing);
      expect(find.textContaining(RegExp(r'^try again$', caseSensitive: false)),
          findsOneWidget);
      await tester.tap(find.byType(NuPrimaryButton));
      await tester.pump();
      expect(primary, 1);
      await tester.tap(find.text('Play Pass & Play instead'));
      await tester.pump();
      expect(alternative, 1);
    });

    testWidgets('permanently denied: primary action is Open Settings',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        Builder(
          builder: (context) => NuHostRoomScreen(
            helpCard: _helpCard(context, permanentlyDenied: true),
          ),
        ),
      );
      expect(
          find.textContaining(RegExp(r'^open settings$', caseSensitive: false)),
          findsOneWidget);
      expect(find.textContaining(RegExp(r'^try again$', caseSensitive: false)),
          findsNothing);
      expect(find.text('Play Pass & Play instead'), findsOneWidget);
    });

    testWidgets('could not connect: Try again, ready section hidden',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        Builder(
          builder: (context) => NuHostRoomScreen(
            roomCode: '4729',
            guestJoined: true,
            onReady: () {},
            helpCard: _helpCard(context, couldNotConnect: true),
          ),
        ),
      );
      expect(
          find.text(
              "We couldn't connect. Check that Bluetooth is on, then try again."),
          findsOneWidget);
      expect(find.textContaining(RegExp(r'^try again$', caseSensitive: false)),
          findsOneWidget);
      expect(find.text('READY'), findsNothing);
      expect(find.text('Play Pass & Play instead'), findsOneWidget);
    });

    for (final size in const [Size(844, 390), Size(1280, 800)]) {
      testWidgets('help card fits without overflow at $size (TH locale)',
          (tester) async {
        await _pumpAtSize(
          tester,
          size,
          Builder(
            builder: (context) => NuHostRoomScreen(
              roomCode: '4729',
              warningText: 'Stay close',
              helpCard: _helpCard(context, couldNotConnect: true),
            ),
          ),
          locale: const Locale('th'),
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(NuConnectionHelpCard), findsOneWidget);
      });
    }
  });
}
