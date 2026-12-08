import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

/// Cosmic spec-compliance (`.plans/cosmic-spec-compliance/PLAN.md` step 7):
/// C12/C13/C14/C15 — toggle, slider, text field, dropdown must render real
/// Cosmic surfaces (BackdropFilter where the spec calls for glass; a
/// star/dot treatment for the slider, which the spec doesn't ask for glass
/// on). Pass `--dart-define=BOARD_SHOT_DIR=<path>` to capture PNGs.
const _outDir = String.fromEnvironment('BOARD_SHOT_DIR', defaultValue: '');

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (_outDir.isEmpty) return;
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2.0));
  final bytes = await tester
      .runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
  File('$_outDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

class _Harness extends StatelessWidget {
  final Widget child;
  final GlobalKey boundaryKey;
  final double width;
  final double height;

  const _Harness({
    required this.child,
    required this.boundaryKey,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.cosmic);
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
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (context) => Theme(
                  data: bundle.toThemeData(),
                  child: MediaQuery(
                    data: const MediaQueryData(disableAnimations: true),
                    child: Container(
                      width: width,
                      height: height,
                      padding: const EdgeInsets.all(20),
                      decoration:
                          BoxDecoration(gradient: bundle.theme.background),
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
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
  testWidgets('C12 — toggle renders real Cosmic glass track', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 200, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 200,
      height: 100,
      child: Center(
        child: NuToggle(value: true, onChanged: (_) {}),
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C12_toggle');
  });

  testWidgets('C13 — slider renders star thumb + dots', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 300, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 300,
      height: 100,
      child: Center(
        child: NuSlider(value: 0.6, onChanged: (_) {}),
      ),
    ));
    await tester.pump();

    expect(find.byIcon(Icons.star), findsOneWidget);
    await _capture(tester, key, 'C13_slider');
  });

  testWidgets('C14 — text field renders real Cosmic glass + focus underline',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 300, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 300,
      height: 100,
      child: Center(
        child: NuTextField(placeholder: 'Room code', onChanged: (_) {}),
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await tester.tap(find.byType(TextField));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C14_text_field_focused');
  });

  testWidgets('C15 — dropdown renders real Cosmic glass', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 300, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 300,
      height: 100,
      child: Center(
        child: NuDropdown(
          value: 'Teal Glow',
          options: const ['Teal Glow', 'Cosmic'],
          onChanged: (_) {},
        ),
      ),
    ));
    await tester.pump();

    expect(find.byType(BackdropFilter), findsWidgets);
    await _capture(tester, key, 'C15_dropdown');
  });
}
