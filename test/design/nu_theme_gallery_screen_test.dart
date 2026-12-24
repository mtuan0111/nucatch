import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// `.agents/specs/theme-gallery-ui-spec.md` §9 — the purely presentational
/// [NuThemeGalleryScreen] (grid + in-place preview) and its building blocks.
const _labels = <NuThemeId, String>{
  NuThemeId.tealGlow: 'Teal Glow',
  NuThemeId.neonArcade: 'Neon Arcade',
  NuThemeId.clayToy: 'Clay Toy',
  NuThemeId.cosmic: 'Cosmic',
  NuThemeId.retroPixel: 'Retro Pixel',
  NuThemeId.boldSwiss: 'Bold Swiss',
  NuThemeId.doodleNotebook: 'Doodle Notebook',
  NuThemeId.holoHud: 'Holo HUD',
  NuThemeId.christmasNewYear: 'Christmas & New Year',
  NuThemeId.lunarNewYear: 'Lunar New Year',
};

final _seasonal = nuSeasonalThemeIds;
final _regular = [
  for (final id in NuThemeId.values)
    if (NuThemeRegistry.isImplemented(id) && !_seasonal.contains(id)) id,
];

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 1800),
  NuThemeId host = NuThemeId.tealGlow,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: NuThemeRegistry.of(host).toThemeData(),
    home: child,
  ));
  await tester.pump();
}

/// The grid <-> preview swap is a `motion.screen` fade; the ambient
/// background loops forever, so never `pumpAndSettle`.
Future<void> _settleSwap(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Finder _card(NuThemeId id) => find.byKey(ValueKey<NuThemeId>(id));

NuThemeGalleryScreen _gallery({
  NuThemeId current = NuThemeId.tealGlow,
  NuThemeId? season,
  DateTime? seasonEnd,
  ValueChanged<NuThemeId>? onApply,
  NuThemeId? initialPreviewId,
}) =>
    NuThemeGalleryScreen(
      currentThemeId: current,
      themeLabels: _labels,
      regularThemeIds: _regular,
      seasonalThemeIds: _seasonal,
      activeSeasonThemeId: season,
      activeSeasonEnd: seasonEnd,
      onApply: onApply,
      initialPreviewId: initialPreviewId,
    );

void main() {
  testWidgets(
      'lists every implemented theme exactly once, regular before Seasonal',
      (tester) async {
    await _pump(tester, _gallery());

    expect(find.byType(NuThemePreviewCard),
        findsNWidgets(NuThemeRegistry.implemented.length));
    for (final id in NuThemeRegistry.implemented) {
      expect(_card(id), findsOneWidget, reason: '$id');
    }

    final seasonalLabelY = tester.getTopLeft(find.text('SEASONAL')).dy;
    for (final id in _regular) {
      expect(tester.getTopLeft(_card(id)).dy, lessThan(seasonalLabelY),
          reason: '$id must sit above the Seasonal label');
    }
    for (final id in _seasonal) {
      expect(tester.getTopLeft(_card(id)).dy, greaterThan(seasonalLabelY),
          reason: '$id must sit below the Seasonal label');
    }
  });

  testWidgets('the current theme is marked selected (semantics + check chip)',
      (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _gallery(current: NuThemeId.neonArcade));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Neon Arcade theme, selected')),
      isSemantics(isButton: true, isSelected: true),
    );
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Teal Glow theme, not selected')),
      isSemantics(isButton: true, isSelected: false),
    );

    expect(
      find.descendant(
          of: _card(NuThemeId.neonArcade), matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: _card(NuThemeId.tealGlow), matching: find.byIcon(Icons.check)),
      findsNothing,
    );
    handle.dispose();
  });

  testWidgets('tapping a card opens its preview in place; back returns',
      (tester) async {
    await _pump(tester, _gallery());
    expect(find.byType(NuThemePreviewPane), findsNothing);

    await tester.tap(_card(NuThemeId.cosmic));
    await _settleSwap(tester);

    expect(find.byType(NuThemePreviewPane), findsOneWidget);
    expect(find.byType(NuThemePreviewCard), findsNothing,
        reason: 'the grid leaves the tree while previewing');
    expect(find.text('Cosmic'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('nu-theme-gallery-back')));
    await _settleSwap(tester);
    expect(find.byType(NuThemePreviewPane), findsNothing);
    expect(find.byType(NuThemePreviewCard), findsWidgets);
  });

  testWidgets('system back while previewing returns to the grid',
      (tester) async {
    await _pump(tester, _gallery(initialPreviewId: NuThemeId.clayToy));
    expect(find.byType(NuThemePreviewPane), findsOneWidget);

    await tester.binding.handlePopRoute();
    await _settleSwap(tester);
    expect(find.byType(NuThemePreviewPane), findsNothing);
    expect(find.byType(NuThemePreviewCard), findsWidgets);
  });

  testWidgets('Apply calls onApply once with the previewed id, then the grid',
      (tester) async {
    final applied = <NuThemeId>[];
    await _pump(tester, _gallery(onApply: applied.add));

    await tester.tap(_card(NuThemeId.retroPixel));
    await _settleSwap(tester);
    await tester.tap(find.byKey(const ValueKey('nu-theme-gallery-apply')));
    await _settleSwap(tester);

    expect(applied, [NuThemeId.retroPixel]);
    expect(find.byType(NuThemePreviewPane), findsNothing);
  });

  testWidgets('Apply is disabled when previewing the current theme',
      (tester) async {
    await _pump(
      tester,
      _gallery(
        current: NuThemeId.holoHud,
        initialPreviewId: NuThemeId.holoHud,
        onApply: (_) {},
      ),
    );
    final apply = tester.widget<NuPrimaryButton>(
        find.byKey(const ValueKey('nu-theme-gallery-apply')));
    expect(apply.onPressed, isNull);
  });

  testWidgets('Apply and Back share one rendered width (R15)', (tester) async {
    await _pump(
      tester,
      _gallery(initialPreviewId: NuThemeId.cosmic, onApply: (_) {}),
      size: const Size(390, 844),
    );
    final apply =
        tester.getSize(find.byKey(const ValueKey('nu-theme-gallery-apply')));
    final back =
        tester.getSize(find.byKey(const ValueKey('nu-theme-gallery-back')));
    expect(apply.width, back.width);
  });

  testWidgets('the season banner + chip appear only with season data',
      (tester) async {
    await _pump(tester, _gallery());
    expect(find.byIcon(Icons.celebration_outlined), findsNothing);
    expect(find.textContaining(RegExp('in season', caseSensitive: false)),
        findsNothing);

    await _pump(
      tester,
      _gallery(
        season: NuThemeId.christmasNewYear,
        seasonEnd: DateTime(2027, 1, 1),
      ),
    );
    expect(find.byIcon(Icons.celebration_outlined), findsOneWidget);
    expect(
      find.text('Christmas & New Year is on until Jan 1. Pick any look you '
          'like; your choice stays until the next season.'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: _card(NuThemeId.christmasNewYear),
        matching:
            find.textContaining(RegExp('in season', caseSensitive: false)),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: _card(NuThemeId.lunarNewYear),
        matching:
            find.textContaining(RegExp('in season', caseSensitive: false)),
      ),
      findsNothing,
    );
  });

  testWidgets('the banner date is locale-formatted', (tester) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
      home: _gallery(
        season: NuThemeId.christmasNewYear,
        seasonEnd: DateTime(2027, 1, 1),
      ),
    ));
    await tester.pump();
    expect(find.textContaining("jusqu'au 1 janv."), findsOneWidget);
  });

  group('grid columns', () {
    Future<int> columnsAt(WidgetTester tester, Size size) async {
      await _pump(tester, _gallery(), size: size);
      final y0 = tester.getTopLeft(_card(_regular[0])).dy;
      return _regular
          .where((id) =>
              _card(id).evaluate().isNotEmpty &&
              tester.getTopLeft(_card(id)).dy == y0)
          .length;
    }

    testWidgets('2 on a phone in portrait (390x844)', (tester) async {
      expect(await columnsAt(tester, const Size(390, 844)), 2);
    });
    testWidgets('3 on a phone in landscape (844x390)', (tester) async {
      expect(await columnsAt(tester, const Size(844, 390)), 3);
    });
    testWidgets('3 on an iPad in portrait (1032x1376)', (tester) async {
      expect(await columnsAt(tester, const Size(1032, 1376)), 3);
    });
    testWidgets('3 on a tablet in landscape (1280x800)', (tester) async {
      expect(await columnsAt(tester, const Size(1280, 800)), 3);
    });
  });

  testWidgets('cards are static (TickerMode off); the preview pane is live',
      (tester) async {
    await _pump(tester, _gallery());
    bool mutedTicker(Widget w) => w is TickerMode && !w.enabled;
    expect(
      find.descendant(
        of: _card(NuThemeId.tealGlow),
        matching: find.byWidgetPredicate(mutedTicker),
      ),
      findsOneWidget,
    );

    await _pump(tester, _gallery(initialPreviewId: NuThemeId.cosmic));
    expect(
      find.descendant(
        of: find.byType(NuThemePreviewPane),
        matching: find.byWidgetPredicate(mutedTicker),
      ),
      findsNothing,
    );
  });

  testWidgets('renders every theme card + preview without exceptions',
      (tester) async {
    for (final id in NuThemeRegistry.implemented) {
      await _pump(tester, _gallery(initialPreviewId: id, onApply: (_) {}),
          size: const Size(844, 390));
      expect(tester.takeException(), isNull, reason: '$id (landCompact)');
      await _pump(tester, _gallery(initialPreviewId: id, onApply: (_) {}),
          size: const Size(390, 844));
      expect(tester.takeException(), isNull, reason: '$id (portrait)');
    }
  });

  testWidgets('grid + preview render under every host theme', (tester) async {
    for (final host in NuThemeRegistry.implemented) {
      for (final size in const [Size(390, 844), Size(844, 390)]) {
        await _pump(
          tester,
          _gallery(
            current: host,
            season: NuThemeId.christmasNewYear,
            seasonEnd: DateTime(2027, 1, 1),
          ),
          size: size,
          host: host,
        );
        expect(tester.takeException(), isNull, reason: '$host grid $size');
        await _pump(
          tester,
          _gallery(current: host, initialPreviewId: NuThemeId.neonArcade),
          size: size,
          host: host,
        );
        expect(tester.takeException(), isNull, reason: '$host preview $size');
      }
    }
  });

  test('the new widget files carry no hardcoded colors/durations/fonts', () {
    const files = [
      'lib/design/screens/nu_theme_gallery_screen.dart',
      'lib/design/widgets/nu_theme_preview_card.dart',
      'lib/design/widgets/nu_theme_preview_pane.dart',
      'lib/design/widgets/nu_theme_swatch_dots.dart',
    ];
    final forbidden = [
      RegExp(r'Color\(0x'),
      RegExp(r'\bColors\.'),
      RegExp(r'\bDuration\('),
      RegExp(r'fontFamily:'),
      RegExp(r'\bCurves\.'),
    ];
    for (final path in files) {
      final source = File(path).readAsStringSync();
      for (final pattern in forbidden) {
        expect(pattern.hasMatch(source), isFalse,
            reason: '$path contains ${pattern.pattern}');
      }
    }
  });
}
