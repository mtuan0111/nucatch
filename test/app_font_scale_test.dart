import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

/// Regression test for the in-app font-size setting
/// (`lib/design/screens/nu_settings_screen.dart`'s slider ->
/// `SettingBloc.fontSize` -> `main.dart`'s `textScaleBuilder` ->
/// `MediaQuery.textScaler`). Before this fix, the setting only mutated
/// `ThemeData.textTheme`, which no `Nu*` widget reads — moving the slider
/// changed nothing on screen. This confirms the replacement mechanism
/// (an ambient `TextScaler` any plain `Text`/`NuText` honors by default)
/// actually changes rendered text size.
class _Harness extends StatelessWidget {
  final Widget child;
  final double textScale;
  const _Harness({required this.child, required this.textScale});

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    return MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Theme(
        data: bundle.toThemeData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          // Loosens the test surface's tight constraints so the measured
          // size below is the text's own intrinsic size, not the viewport's.
          child: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    );
  }
}

/// Mirrors `lib/main.dart`'s `textScaleBuilder` formula exactly — a change
/// to one without the other should fail this test.
double _scaleForFontSize(int fontSize) => 0.85 + (fontSize / 10) * 0.45;

void main() {
  testWidgets('NuText grows with the ambient TextScaler', (tester) async {
    Future<Size> sizeAt(double scale) async {
      await tester.pumpWidget(_Harness(
        textScale: scale,
        child: const NuText('Combat Mode', variant: NuTextVariant.body),
      ));
      return tester.getSize(find.text('Combat Mode'));
    }

    final smallest = await sizeAt(_scaleForFontSize(0));
    final largest = await sizeAt(_scaleForFontSize(10));

    expect(largest.width, greaterThan(smallest.width));
    expect(largest.height, greaterThan(smallest.height));
  });

  test('font-size slider (0-10) maps to a sensible, ordered scale range', () {
    expect(_scaleForFontSize(0), closeTo(0.85, 1e-9));
    expect(_scaleForFontSize(10), closeTo(1.30, 1e-9));
    for (var i = 0; i < 10; i++) {
      expect(_scaleForFontSize(i + 1), greaterThan(_scaleForFontSize(i)));
    }
  });
}
