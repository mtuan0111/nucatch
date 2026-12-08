import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Renders each built screen at every device size and saves a PNG to
/// `build/vr/app/{theme}_{device}_{lang}_p{n}.png`, matching
/// tool/vr/crop_refs.py's reference panel naming so tool/vr/compare.py can
/// pair them up. See design/nucatch-agent-prompt-template.md Part D, Step 1b.
///
/// Only the screens actually built so far are listed in [_renders] — most
/// of the 8 panels x 8 themes don't exist yet (see the session's "continue
/// next step" scope: Neon Arcade Home only). Extending coverage is just
/// adding another `_ScreenRender` entry; nothing else about the harness
/// changes.
const _deviceSizes = {
  'phone': Size(390, 844),
  'tablet10': Size(1280, 800),
  'ipad13': Size(1032, 1376),
  'iphone69': Size(440, 956),
};

class _ScreenRender {
  final String theme;
  final String lang;
  final int panel;
  final NuThemeId themeId;
  final Widget Function() build;

  const _ScreenRender({
    required this.theme,
    required this.lang,
    required this.panel,
    required this.themeId,
    required this.build,
  });
}

final _renders = [
  // No Neon Arcade entry for panel 1 (Home): `design/HANDOFF_teal_glow.md`
  // step 3 gave `NuHomeScreen` two sub-widgets that are Teal Glow-only
  // (`NuChip`, `NuIconButton` — the footer's "restart tour" button is
  // unconditional in portrait), so Home no longer renders under Neon
  // Arcade at all. It happened to work before only because every widget it
  // used until now had a Neon Arcade branch too.
  _ScreenRender(
    theme: 'teal',
    lang: 'en',
    panel: 1,
    themeId: NuThemeId.tealGlow,
    build: () => NuHomeScreen(
      onInstantStart: () {},
      onStart: () {},
      onTopScore: () {},
      onSettings: () {},
      onAbout: () {},
    ),
  ),
  _ScreenRender(
    theme: 'teal',
    lang: 'en',
    panel: 3,
    themeId: NuThemeId.tealGlow,
    build: () => NuSelectPlayModeScreen(
      onBack: () {},
      onSolo: () {},
      onCombat: () {},
    ),
  ),
  _ScreenRender(
    theme: 'teal',
    lang: 'en',
    panel: 6,
    themeId: NuThemeId.tealGlow,
    build: () => NuCombatModeScreen(
      onBack: () {},
      onCreateRoom: () {},
      onJoinRoom: () {},
    ),
  ),
  _ScreenRender(
    theme: 'teal',
    lang: 'en',
    panel: 4,
    themeId: NuThemeId.tealGlow,
    // `design/HANDOFF_teal_glow.md` step 4 replaced the memorize/recall
    // split with one unified `NuGameplayScreen` (`Gameplay.dc.html`) —
    // `NuGameplayMemorizeScreen` stays in the catalog
    // (`NuPreviewMenuScreen`) but no longer owns panel 4. Pick Right's own
    // recall phase is now `NuGameplayScreen(isPickRightMode: true)`, not a
    // separate screen.
    build: () => const NuGameplayScreen(
      level: '3-1',
      score: '60',
      hudProgress: 0.6,
      stars: 2,
      ringValue: '34',
      ringProgress: 0.75,
    ),
  ),
  _ScreenRender(
    theme: 'teal',
    lang: 'en',
    panel: 7,
    themeId: NuThemeId.tealGlow,
    build: () => const NuCombatDuelScreen(),
  ),
  _ScreenRender(
    theme: 'teal',
    lang: 'en',
    panel: 2,
    themeId: NuThemeId.tealGlow,
    build: () => NuTopScoreScreen(
      onBack: () {},
      onPeriodChanged: (_) {},
      onShowOnlyMineChanged: (_) {},
    ),
  ),
  _ScreenRender(
    theme: 'teal',
    lang: 'en',
    panel: 5,
    themeId: NuThemeId.tealGlow,
    build: () => NuGameOverScreen(
      playedAt: DateTime(2026, 10, 31, 8, 12),
      onPlayAgain: () {},
      onDifficultySetting: () {},
      onMainMenu: () {},
    ),
  ),
  _ScreenRender(
    theme: 'teal',
    lang: 'en',
    panel: 8,
    themeId: NuThemeId.tealGlow,
    build: () => NuYouWinScreen(
      onReadyPlayAgain: () {},
      onReturnToMenu: () {},
    ),
  ),
];

Future<void> _renderAndSave({
  required WidgetTester tester,
  required _ScreenRender render,
  required String device,
  required Size size,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final boundaryKey = GlobalKey();
  await tester.pumpWidget(
    BlocProvider(
      create: (_) => NuThemeCubit(render.themeId),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: Locale(render.lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(
          platform: TargetPlatform.android, // deterministic across CI/dev
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: NuThemeScope(
          child: RepaintBoundary(key: boundaryKey, child: render.build()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  // toImage() needs a real async zone — flutter_test runs in a fake-async
  // zone by default, where the engine's rasterization callback never
  // arrives, hanging the test indefinitely after this point.
  await tester.runAsync(() async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;

    final outDir = Directory('build/vr/app');
    outDir.createSync(recursive: true);
    final outFile = File(
        'build/vr/app/${render.theme}_${device}_${render.lang}_p${render.panel}.png');
    outFile.writeAsBytesSync(bytes.buffer.asUint8List());
    // ignore: avoid_print
    print('${outFile.path}  ${size.width.toInt()}x${size.height.toInt()}');
  });
}

void main() {
  for (final render in _renders) {
    for (final entry in _deviceSizes.entries) {
      testWidgets(
        '${render.theme} ${entry.key} ${render.lang} panel ${render.panel}',
        (tester) => _renderAndSave(
          tester: tester,
          render: render,
          device: entry.key,
          size: entry.value,
        ),
      );
    }
  }
}
