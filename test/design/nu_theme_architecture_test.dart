import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `flutter test` doesn't load pubspec `fonts:` assets by default, so
/// without this every glyph renders as a tofu box in goldens — load the
/// two families Teal Glow uses so the golden reflects the real look.
Future<void> _loadThemeFonts() async {
  final baloo2 = FontLoader('Baloo 2')
    ..addFont(
        rootBundle.load('assets/fonts/Baloo_2/Baloo2-VariableFont_wght.ttf'));
  final nunito = FontLoader('Nunito')
    ..addFont(
        rootBundle.load('assets/fonts/Nunito/Nunito-VariableFont_wght.ttf'));
  await Future.wait([baloo2.load(), nunito.load()]);
}

/// Minimal harness proving the architecture's plumbing — not a catalog
/// (`Nu*`) widget. It reads every token through `Theme.of(context)` the way
/// real catalog widgets will, so the golden below exercises the same path:
/// NuThemeCubit -> NuThemeScope -> ThemeData.extensions -> NuTheme/NuMotion.
class _ArchitectureHarness extends StatelessWidget {
  const _ArchitectureHarness();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NuThemeCubit(),
      child: const NuThemeScope(
        child: _HarnessBody(),
      ),
    );
  }
}

class _HarnessBody extends StatelessWidget {
  const _HarnessBody();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<NuTheme>()!;
    final motion = Theme.of(context).extension<NuMotion>()!;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        decoration: BoxDecoration(gradient: theme.background),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('nuCatch', style: theme.display.copyWith(fontSize: 48)),
                Text('Chế độ đối kháng', style: theme.h1),
                Text('Điểm số', style: theme.h2),
                Text('Bắt đầu nhanh', style: theme.body),
                Text(
                  theme.labelUppercase ? 'INSTANT START' : 'Instant start',
                  style: theme.label,
                ),
                Text('${motion.enter.inMilliseconds}ms enter',
                    style: theme.caption),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _Swatch(theme.primary),
                    _Swatch(theme.energy),
                    _Swatch(theme.gold),
                    _Swatch(theme.tertiary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final Color color;
  const _Swatch(this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

Future<void> _pumpAtSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const _ArchitectureHarness());
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadThemeFonts);

  group('NuThemeRegistry', () {
    test('tealGlow is implemented and resolves a theme + motion bundle', () {
      expect(NuThemeRegistry.isImplemented(NuThemeId.tealGlow), isTrue);
      final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
      expect(bundle.theme.id, NuThemeId.tealGlow);
      expect(bundle.theme.primary, const Color(0xFF4DF8A9));
      expect(bundle.motion.stepped, isFalse);
    });

    test('neonArcade is implemented and resolves a theme + motion bundle', () {
      expect(NuThemeRegistry.isImplemented(NuThemeId.neonArcade), isTrue);
      final bundle = NuThemeRegistry.of(NuThemeId.neonArcade);
      expect(bundle.theme.id, NuThemeId.neonArcade);
      expect(bundle.theme.primary, const Color(0xFF22F0FF));
    });

    test('all 8 themes are implemented', () {
      expect(NuThemeRegistry.implemented.toSet(), NuThemeId.values.toSet());
      for (final id in NuThemeId.values) {
        expect(NuThemeRegistry.isImplemented(id), isTrue, reason: '$id');
      }
    });

    test('of() does not throw for any theme', () {
      for (final id in NuThemeId.values) {
        final bundle = NuThemeRegistry.of(id);
        expect(bundle.theme.id, id, reason: '$id');
      }
    });

    test('toThemeData() carries both extensions', () {
      final data = NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData();
      expect(data.extension<NuTheme>(), isNotNull);
      expect(data.extension<NuMotion>(), isNotNull);
    });
  });

  group('NuThemeCubit', () {
    test('starts on Teal Glow by default', () {
      final cubit = NuThemeCubit();
      expect(cubit.state, NuThemeId.tealGlow);
      cubit.close();
    });

    test('setTheme is a no-op when re-selecting the current theme', () {
      final cubit = NuThemeCubit();
      final emitted = <NuThemeId>[];
      final sub = cubit.stream.listen(emitted.add);
      cubit.setTheme(NuThemeId.tealGlow);
      expect(emitted, isEmpty);
      sub.cancel();
      cubit.close();
    });

    test('setTheme does not throw for any theme in the registry', () async {
      SharedPreferences.setMockInitialValues({});
      final cubit = NuThemeCubit();
      await cubit.initialize(await SharedPreferences.getInstance());
      for (final id in NuThemeId.values) {
        expect(() => cubit.setTheme(id), returnsNormally, reason: '$id');
      }
      cubit.close();
    });
  });

  group('NuTheme / NuMotion lerp', () {
    test('NuTheme.lerp(other, 0) == this, lerp(other, 1) == other', () {
      final a = NuThemeRegistry.of(NuThemeId.tealGlow).theme;
      final b = a.copyWith(primary: const Color(0xFFFF0000), radiusButton: 99);
      final atZero = a.lerp(b, 0);
      final atOne = a.lerp(b, 1);
      expect(atZero.primary, a.primary);
      expect(atZero.radiusButton, a.radiusButton);
      expect(atOne.primary, b.primary);
      expect(atOne.radiusButton, b.radiusButton);
    });

    test('NuMotion.lerp(other, 0) == this, lerp(other, 1) == other', () {
      final a = NuThemeRegistry.of(NuThemeId.tealGlow).motion;
      final b = a.copyWith(
        enter: const Duration(seconds: 2),
        stepped: true,
      );
      final atZero = a.lerp(b, 0);
      final atOne = a.lerp(b, 1);
      expect(atZero.enter, a.enter);
      expect(atZero.stepped, a.stepped);
      expect(atOne.enter, b.enter);
      expect(atOne.stepped, b.stepped);
    });
  });

  group('Architecture golden (plumbing smoke test, not a catalog widget)', () {
    testWidgets('phone 390x844', (tester) async {
      await _pumpAtSize(tester, const Size(390, 844));
      await expectLater(
        find.byType(_ArchitectureHarness),
        matchesGoldenFile('goldens/nu_theme_architecture_phone.png'),
      );
    });

    testWidgets('tablet 1280x800', (tester) async {
      await _pumpAtSize(tester, const Size(1280, 800));
      await expectLater(
        find.byType(_ArchitectureHarness),
        matchesGoldenFile('goldens/nu_theme_architecture_tablet.png'),
      );
    });
  });
}
