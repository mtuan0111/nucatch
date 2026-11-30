import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

Widget _wrap(Widget child,
    {Locale locale = const Locale('en'),
    EdgeInsets padding = EdgeInsets.zero}) {
  final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: bundle.toThemeData(),
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(disableAnimations: true, padding: padding),
      child: c!,
    ),
    home: child,
  );
}

/// [padding] defaults to zero for every caller except the "Pass & Play
/// gating" group below, which passes real safe-area insets on purpose —
/// `tester.view.physicalSize` never sets `MediaQuery.padding` itself, so a
/// bare zero-padding pump silently skips `fitsLocalDuel`'s own real-inset
/// term (`.plans/local-duel-orientation-split/PLAN-LOG.md` Step 6: this gap
/// is exactly what let a real-device failure ship undetected).
Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child,
    {Locale locale = const Locale('en'),
    EdgeInsets padding = EdgeInsets.zero}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_wrap(child, locale: locale, padding: padding));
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

  group('Pass & Play gating (fitsLocalDuel)', () {
    Future<void> expectLocalDuelCard(
      WidgetTester tester,
      Size size, {
      required bool shown,
      EdgeInsets padding = EdgeInsets.zero,
    }) async {
      await _pumpAtSize(
        tester,
        size,
        NuCombatModeScreen(
          onCreateRoom: () {},
          onJoinRoom: () {},
          onLocalDuel: () {},
        ),
        padding: padding,
      );
      expect(tester.takeException(), isNull, reason: 'no overflow at $size');
      expect(
        find.text('Pass & Play'),
        shown ? findsOneWidget : findsNothing,
        reason: '"Pass & Play" card shown=$shown expected at $size '
            'padding=$padding',
      );
    }

    testWidgets('hidden below the floor: small phone portrait (390x844)',
        (tester) async {
      await expectLocalDuelCard(tester, const Size(390, 844), shown: false);
    });

    testWidgets(
        'shown regardless of the floor on phone landscape (844x390), via '
        'horizontal scroll', (tester) async {
      // `fitsLocalDuel` fails right at the edge for this size (~1px of key
      // size under the floor) — phone landscape always shows the card now,
      // relying on horizontal scroll instead of the floor gate.
      await expectLocalDuelCard(tester, const Size(844, 390), shown: true);
    });

    testWidgets('shown above the floor: larger phone portrait (428x926)',
        (tester) async {
      await expectLocalDuelCard(tester, const Size(428, 926), shown: true);
    });

    testWidgets('shown above the floor: larger phone landscape (926x428)',
        (tester) async {
      await expectLocalDuelCard(tester, const Size(926, 428), shown: true);
    });

    // Real safe-area insets, not the zero-padding `tester.view.physicalSize`
    // default — iPhone-style Dynamic Island + home indicator (portrait) and
    // home indicator alone (landscape). These are the cases that actually
    // caught the real-device failure in
    // `.plans/local-duel-orientation-split/PLAN-LOG.md` Step 6: both passed
    // at zero padding before `localDuelPanelHeight`/`localDuelRingSize`
    // existed, while the real on-device build failed.
    testWidgets(
        'shown above the floor with REAL insets: larger phone portrait '
        '(428x926, iPhone-style top 88.5 / bottom 51)', (tester) async {
      await expectLocalDuelCard(
        tester,
        const Size(428, 926),
        shown: true,
        padding: const EdgeInsets.only(top: 88.5, bottom: 51),
      );
    });

    testWidgets(
        'shown above the floor with REAL insets: larger phone landscape '
        '(926x428, home indicator bottom 21)', (tester) async {
      await expectLocalDuelCard(
        tester,
        const Size(926, 428),
        shown: true,
        padding: const EdgeInsets.only(bottom: 21),
      );
    });

    testWidgets('shown: tablet portrait (834x1194), newly enabled',
        (tester) async {
      await expectLocalDuelCard(tester, const Size(834, 1194), shown: true);
    });

    testWidgets(
        'shown with REAL insets: tablet portrait (834x1194, iPad-style '
        'top 24 / bottom 20)', (tester) async {
      await expectLocalDuelCard(
        tester,
        const Size(834, 1194),
        shown: true,
        padding: const EdgeInsets.only(top: 24, bottom: 20),
      );
    });

    testWidgets('shown: tablet landscape (1280x800), unchanged from today',
        (tester) async {
      await expectLocalDuelCard(tester, const Size(1280, 800), shown: true);
    });

    testWidgets('not rendered at all when onLocalDuel is null, any size',
        (tester) async {
      await _pumpAtSize(
        tester,
        const Size(1280, 800),
        NuCombatModeScreen(onCreateRoom: () {}, onJoinRoom: () {}),
      );
      expect(find.text('Pass & Play'), findsNothing);
    });

    testWidgets('tapping the shown card triggers onLocalDuel', (tester) async {
      var taps = 0;
      await _pumpAtSize(
        tester,
        const Size(1280, 800),
        NuCombatModeScreen(
          onCreateRoom: () {},
          onJoinRoom: () {},
          onLocalDuel: () => taps++,
        ),
      );
      await tester.tap(find.text('Pass & Play'));
      await tester.pump();
      expect(taps, 1);
    });
  });

  group('phone landscape horizontal scroll', () {
    testWidgets(
        'all three cards exist and Pass & Play is reachable by '
        'scrolling', (tester) async {
      var localDuelTaps = 0;
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        NuCombatModeScreen(
          onCreateRoom: () {},
          onJoinRoom: () {},
          onLocalDuel: () => localDuelTaps++,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Create Room'), findsOneWidget);
      expect(find.text('Join Room'), findsOneWidget);
      expect(find.text('Pass & Play'), findsOneWidget);

      await tester.dragUntilVisible(
        find.text('Pass & Play'),
        find.byType(SingleChildScrollView).first,
        const Offset(-50, 0),
      );
      await tester.pump();
      await tester.tap(find.text('Pass & Play'));
      await tester.pump();
      expect(localDuelTaps, 1);
    });

    testWidgets(
        'no overflow with onLocalDuel null (only two cards, no '
        'scroll wrapper)', (tester) async {
      await _pumpAtSize(
        tester,
        const Size(844, 390),
        NuCombatModeScreen(onCreateRoom: () {}, onJoinRoom: () {}),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Pass & Play'), findsNothing);
    });
  });
}
