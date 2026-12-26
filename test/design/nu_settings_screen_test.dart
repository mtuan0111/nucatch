import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// The Settings Theme row that replaced the theme dropdown
/// (`.agents/specs/theme-gallery-ui-spec.md` §2).
Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
    home: child,
  ));
  await tester.pump();
}

void main() {
  testWidgets('the Theme row shows name + swatch and opens the gallery',
      (tester) async {
    final handle = tester.ensureSemantics();
    var opened = 0;
    await _pump(
      tester,
      NuSettingsScreen(
        currentThemeId: NuThemeId.neonArcade,
        currentThemeLabel: 'Neon Arcade',
        onOpenThemeGallery: () => opened++,
      ),
    );

    expect(find.text('Neon Arcade'), findsOneWidget);
    expect(find.byType(NuThemeSwatchDots), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    // The theme is no longer a dropdown.
    expect(
      find.ancestor(
          of: find.text('Neon Arcade'), matching: find.byType(NuDropdown)),
      findsNothing,
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Theme: Neon Arcade')),
      isSemantics(isButton: true),
    );

    await tester.tap(find.text('Neon Arcade'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(opened, 1);
    handle.dispose();
  });

  testWidgets('the Theme row is at least one touch target tall',
      (tester) async {
    await _pump(tester, const NuSettingsScreen());
    final row = find.ancestor(
      of: find.byType(NuThemeSwatchDots),
      matching: find.byType(GestureDetector),
    );
    expect(tester.getSize(row.first).height, greaterThanOrEqualTo(44));
  });

  // Music Switch (idea 2026-12-26-04).
  Finder musicToggle() => find.descendant(
        of: find.ancestor(
          of: find.text('Music'),
          matching: find.byType(NuPanel),
        ),
        matching: find.byType(NuToggle),
      );

  testWidgets('the Music row sits under Volume and defaults on',
      (tester) async {
    await _pump(tester, const NuSettingsScreen());
    expect(find.text('Music'), findsOneWidget);
    expect(find.byIcon(Icons.music_note), findsOneWidget);
    expect(musicToggle(), findsOneWidget);
    expect(tester.widget<NuToggle>(musicToggle()).value, isTrue);
    // Directly under Volume, above Vibrate.
    final volumeY = tester.getTopLeft(find.text('Volume')).dy;
    final musicY = tester.getTopLeft(find.text('Music')).dy;
    final vibrateY = tester.getTopLeft(find.text('Vibrate')).dy;
    expect(musicY, greaterThan(volumeY));
    expect(vibrateY, greaterThan(musicY));
  });

  testWidgets('toggling Music calls onMusicChanged', (tester) async {
    final changes = <bool>[];
    await _pump(
      tester,
      NuSettingsScreen(musicOn: true, onMusicChanged: changes.add),
    );
    await tester.ensureVisible(musicToggle());
    await tester.pump();
    await tester.tap(musicToggle());
    await tester.pump(const Duration(milliseconds: 300));
    expect(changes, [false]);
  });

  testWidgets('the Music row shows off when musicOn is false', (tester) async {
    await _pump(tester, const NuSettingsScreen(musicOn: false));
    expect(tester.widget<NuToggle>(musicToggle()).value, isFalse);
  });

  testWidgets('NuThemeSwatchDots draws the themed dots', (tester) async {
    await _pump(
      tester,
      const Center(child: NuThemeSwatchDots(themeId: NuThemeId.cosmic)),
    );
    final dots = find.descendant(
      of: find.byType(NuThemeSwatchDots),
      matching: find.byType(Container),
    );
    expect(dots, findsNWidgets(4));
    final first = tester.widget<Container>(dots.first);
    expect((first.decoration! as BoxDecoration).color,
        NuThemeRegistry.of(NuThemeId.cosmic).theme.primary);
  });
}
