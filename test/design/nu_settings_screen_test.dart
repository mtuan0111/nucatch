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
    // Sound & touch sits below the fold since the Tidy Settings regroup.
    await tester.scrollUntilVisible(find.text('Vibrate'), 120,
        scrollable: find.byType(Scrollable).first);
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

  // Tidy Settings (idea 2026-12-26-05): the rows are grouped under six
  // overline captions (rendered uppercase), in this order.
  group('Tidy Settings', () {
    const captions = [
      'PROFILE',
      'LOOK',
      'SOUND & TOUCH',
      'PLAY',
      'LEADERBOARD',
      'HELP',
    ];
    Widget helpRow() => const NuPanel(
          icon: Icons.explore_outlined,
          label: 'Help row',
          child: SizedBox(height: 20),
        );
    Widget profileRow() => const NuPanel(
          icon: Icons.shield_outlined,
          label: 'Profile row',
          child: SizedBox(height: 20),
        );

    testWidgets('the six captions render in order', (tester) async {
      // Tall enough that the lazy list builds every row at once.
      tester.view.physicalSize = const Size(390, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
        home: NuSettingsScreen(helpExtras: [helpRow()]),
      ));
      await tester.pump();

      final ys = [
        for (final c in captions) tester.getTopLeft(find.text(c)).dy,
      ];
      for (var i = 1; i < ys.length; i++) {
        expect(ys[i], greaterThan(ys[i - 1]), reason: captions[i]);
      }
      // Each caption is the overline NuText.
      for (final c in captions) {
        final text = tester.widget<NuText>(
          find.ancestor(of: find.text(c), matching: find.byType(NuText)),
        );
        expect(text.variant, NuTextVariant.overline);
      }
      // Sections read apart: a caption after the first sits further from
      // the row above it than two rows inside a section do.
      Finder panel(String label) =>
          find.ancestor(of: find.text(label), matching: find.byType(NuPanel));
      final rowGap = tester.getTopLeft(panel('Font size')).dy -
          tester.getBottomLeft(panel('Theme')).dy;
      final captionGap = tester.getTopLeft(find.text('LOOK')).dy -
          tester.getBottomLeft(panel('Name')).dy;
      expect(captionGap, greaterThan(rowGap));
    });

    testWidgets('every row is still there, each under its section',
        (tester) async {
      await _pump(
        tester,
        NuSettingsScreen(
          playerBadgeGlyphs: const [Icons.star, Icons.bolt],
          profileExtras: [profileRow()],
          helpExtras: [helpRow()],
        ),
      );
      final scrollable = find.byType(Scrollable).first;
      // Captions and rows in on-screen order; scrolling only goes down.
      const ordered = [
        'PROFILE',
        'Name',
        'Player badge',
        'Profile row',
        'LOOK',
        'Theme',
        'Font size',
        'Language',
        'SOUND & TOUCH',
        'Volume',
        'Music',
        'Vibrate',
        'PLAY',
        'Keypad',
        'Swap shuffle & pause',
        'Reduce motion',
        'Colour-blind friendly colours',
        'LEADERBOARD',
        'Leaderboard rows',
        'Show only my scores',
        'HELP',
        'Help row',
      ];
      for (final label in ordered) {
        final f = find.text(label);
        await tester.scrollUntilVisible(f, 120, scrollable: scrollable);
        expect(f, findsOneWidget, reason: label);
      }
      // The old "Top score" slider label is gone from Settings.
      expect(find.text('Top score'), findsNothing);
    });

    testWidgets('the leaderboard slider is labelled "Leaderboard rows"',
        (tester) async {
      await _pump(tester, const NuSettingsScreen());
      final label = find.text('Leaderboard rows');
      await tester.scrollUntilVisible(label, 120,
          scrollable: find.byType(Scrollable).first);
      expect(
        find.descendant(
          of: find.ancestor(of: label, matching: find.byType(NuPanel)),
          matching: find.byType(NuSlider),
        ),
        findsOneWidget,
      );
      expect(find.text('Top score'), findsNothing);
    });

    testWidgets('Help is absent with no extras', (tester) async {
      await _pump(tester, const NuSettingsScreen());
      await tester.scrollUntilVisible(find.text('Show only my scores'), 120,
          scrollable: find.byType(Scrollable).first);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pump();
      expect(find.text('Show only my scores'), findsOneWidget);
      expect(find.text('HELP'), findsNothing);
    });

    testWidgets('legacy extraFields land in Help', (tester) async {
      await _pump(tester, NuSettingsScreen(extraFields: [helpRow()]));
      final row = find.text('Help row');
      await tester.scrollUntilVisible(row, 120,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('HELP'), findsOneWidget);
      expect(
        tester.getTopLeft(row).dy,
        greaterThan(tester.getTopLeft(find.text('HELP')).dy),
      );
    });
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
