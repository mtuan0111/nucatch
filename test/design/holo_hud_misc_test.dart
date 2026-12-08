import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/themes/holo_hud.dart';

/// Holo HUD system/chrome evidence: C01 (background), C09 (panel), C11
/// (tabs), C12-15 (toggle/slider/field/dropdown), C26 (dialog), C27/29
/// (toast/divider), logo. See `holo_hud_buttons_test.dart` for why the
/// harness bypasses `NuThemeRegistry`.
const _outDir = String.fromEnvironment('SHOT_DIR', defaultValue: '');

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (_outDir.isEmpty) return;
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2.0));
  final bytes = await tester
      .runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
  Directory(_outDir).createSync(recursive: true);
  File('$_outDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

class _Harness extends StatelessWidget {
  final Widget child;
  final GlobalKey boundaryKey;
  final double width;
  final double height;
  final bool noPadding;

  const _Harness({
    required this.child,
    required this.boundaryKey,
    required this.width,
    required this.height,
    this.noPadding = false,
  });

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeBundle(holoHudTheme, holoHudMotion);
    return Localizations(
      locale: const Locale('en'),
      delegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: boundaryKey,
          child: Theme(
            data: bundle.toThemeData(),
            child: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Container(
                width: width,
                height: height,
                padding: noPadding ? EdgeInsets.zero : const EdgeInsets.all(16),
                decoration: BoxDecoration(gradient: bundle.theme.background),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _sizeSurface(WidgetTester tester, double w, double h) async {
  await tester.binding.setSurfaceSize(Size(w, h));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

void main() {
  testWidgets('C01 — background renders hex grid + scan line', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 240, 320);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 240,
      height: 320,
      noPadding: true,
      child: const NuBackground(child: SizedBox.shrink()),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C01_background');
  });

  testWidgets('logo renders wordmark + rotating reticle', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 220, 220);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 220,
      height: 220,
      child: const Center(child: NuLogo(size: 100)),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'logo');
  });

  testWidgets('C09/glass panel render flat chamfered panel', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 300, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 300,
      height: 160,
      child: NuPanel(
        icon: Icons.info_outline,
        label: 'About',
        child: Builder(
          builder: (context) => Text(
            'nuCatch v2.8.15',
            style: Theme.of(context).extension<NuTheme>()!.body,
          ),
        ),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C09_panel');
  });

  testWidgets('C11 — tabs render flat track, selected = cyan fill+border',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 280, 80);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 280,
      height: 80,
      child: NuTabs(
        items: const ['In a day', 'In a week', 'All time'],
        selected: 1,
        onChanged: (_) {},
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C11_tabs');
  });

  testWidgets('C12-15 — toggle/slider/field/dropdown render', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 300, 260);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 300,
      height: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NuToggle(value: true, onChanged: (_) {}, label: 'Vibrate'),
          const SizedBox(height: 16),
          NuSlider(value: 8, min: 0, max: 10, onChanged: (_) {}),
          const SizedBox(height: 16),
          const NuTextField(placeholder: 'Anonymous'),
          const SizedBox(height: 16),
          NuDropdown(
              value: 'English',
              options: const ['English', 'Vietnamese'],
              onChanged: (_) {}),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C12_15_controls');
  });

  testWidgets('C26 — dialog renders SYSTEM header + chamfered panel',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 360, 420);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 360,
      height: 420,
      noPadding: true,
      child: NuDialog(
        title: 'Paused',
        primaryLabel: 'Resume',
        onPrimary: () {},
        secondaryLabel: 'Quit',
        onSecondary: () {},
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('SYSTEM'), findsOneWidget);
    await _capture(tester, key, 'C26_dialog');
  });

  testWidgets('C27/29 — toast + divider render', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 120);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 120,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          NuToast(message: 'Advertising room! Waiting for opponent…'),
          NuDivider(),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('› STATUS:'), findsOneWidget);
    await _capture(tester, key, 'C27_29_toast_divider');
  });
}
