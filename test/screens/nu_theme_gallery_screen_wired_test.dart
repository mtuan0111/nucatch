import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/screens/menu_screens/nu_theme_gallery_screen_wired.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart' show BlocProvider;

/// [NuThemeGalleryScreenWired] against a real [NuThemeCubit]: the season
/// banner comes from the injected clock, Apply goes through
/// `NuThemeCubit.setTheme` (which records the per-season opt-out) and the
/// gallery re-renders with the new current theme.
void main() {
  testWidgets('Apply switches the real cubit and records the season opt-out',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    DateTime clock() => DateTime(2026, 12, 24);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = NuThemeCubit();
    await cubit.initialize(prefs, now: clock);
    addTearDown(cubit.close);
    expect(cubit.state, NuThemeId.christmasNewYear);

    await tester.pumpWidget(BlocProvider<NuThemeCubit>.value(
      value: cubit,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
        home: NuThemeGalleryScreenWired(now: clock),
      ),
    ));
    await tester.pump();

    expect(find.byType(NuThemePreviewCard),
        findsNWidgets(NuThemeRegistry.implemented.length));
    expect(find.textContaining('is on until Jan 1'), findsOneWidget);
    expect(
      tester
          .widget<NuThemePreviewCard>(
              find.byKey(const ValueKey(NuThemeId.christmasNewYear)))
          .selected,
      isTrue,
    );

    await tester.tap(find.byKey(const ValueKey(NuThemeId.neonArcade)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('nu-theme-gallery-apply')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(cubit.state, NuThemeId.neonArcade);
    expect(prefs.getString(NuThemeCubit.seasonalOptOutKey),
        'christmasNewYear-2026-12-25');
    expect(
      tester
          .widget<NuThemePreviewCard>(
              find.byKey(const ValueKey(NuThemeId.neonArcade)))
          .selected,
      isTrue,
    );
  });

  testWidgets('no banner outside every seasonal window', (tester) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = NuThemeCubit();
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<NuThemeCubit>.value(
      value: cubit,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
        home: NuThemeGalleryScreenWired(now: () => DateTime(2027, 6, 15)),
      ),
    ));
    await tester.pump();
    expect(find.byIcon(Icons.celebration_outlined), findsNothing);
  });

  test('every NuThemeId has a localized label in every locale', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final t = await AppLocalizations.delegate.load(locale);
      for (final id in NuThemeId.values) {
        expect(nuThemeLabel(t, id), isNotEmpty, reason: '$locale $id');
      }
    }
  });
}
