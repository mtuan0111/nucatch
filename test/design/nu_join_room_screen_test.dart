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

final _tryAgain = RegExp(r'^try again$', caseSensitive: false);
final _openSettings = RegExp(r'^open settings$', caseSensitive: false);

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

  group('Friendly Connection Help', () {
    testWidgets('permission denied: card replaces the discovery list',
        (tester) async {
      var primary = 0;
      var alternative = 0;
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        Builder(
          builder: (context) => NuJoinRoomScreen(
            discovering: false,
            hostNames: const ['Player-1234'],
            warningText: 'Stay close together',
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
      // The list is gone; the status block above it stays put.
      expect(find.text('Player-1234'), findsNothing);
      expect(find.text('Stay close together'), findsOneWidget);
      expect(find.textContaining(_tryAgain), findsOneWidget);
      expect(find.textContaining(_openSettings), findsNothing);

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
          builder: (context) => NuJoinRoomScreen(
            discovering: false,
            helpCard: _helpCard(context, permanentlyDenied: true),
          ),
        ),
      );
      expect(find.textContaining(_openSettings), findsOneWidget);
      expect(find.textContaining(_tryAgain), findsNothing);
      // Empty-state copy is replaced too.
      expect(find.text('No hosts found nearby'), findsNothing);
      expect(find.text('Play Pass & Play instead'), findsOneWidget);
    });

    testWidgets('could not connect: Try again, replaces the ready section',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(390, 844),
        Builder(
          builder: (context) => NuJoinRoomScreen(
            joined: true,
            onReady: () {},
            helpCard: _helpCard(context, couldNotConnect: true),
          ),
        ),
      );
      expect(
          find.text(
              "We couldn't connect. Check that Bluetooth is on, then try again."),
          findsOneWidget);
      expect(find.textContaining(_tryAgain), findsOneWidget);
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
            builder: (context) => NuJoinRoomScreen(
              discovering: false,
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
