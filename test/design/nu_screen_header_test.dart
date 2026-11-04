import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

class _Harness extends StatelessWidget {
  final Widget child;
  const _Harness({required this.child});

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    return Theme(
      data: bundle.toThemeData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          width: 390,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(gradient: bundle.theme.background),
          child: child,
        ),
      ),
    );
  }
}

void main() {
  testWidgets('throws for a theme without a C02 look yet', (tester) async {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    final data = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      extensions: [bundle.theme.copyWith(id: NuThemeId.clayToy), bundle.motion],
    );
    await tester.pumpWidget(
      Theme(
        data: data,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: NuScreenHeader(title: 'Top score'),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('tap fires onBack', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_Harness(
      child: NuScreenHeader(title: 'Top score', onBack: () => taps++),
    ));
    await tester.tap(find.byType(NuBackButton));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('defaults to Navigator.maybePop when onBack is null',
      (tester) async {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    await tester.pumpWidget(MaterialApp(
      theme: bundle.toThemeData(),
      navigatorKey: GlobalKey<NavigatorState>(),
      home: const NuScreenHeader(title: 'Top score'),
    ));
    await tester.tap(find.byType(NuBackButton));
    await tester.pump();
    // No crash / no pending Navigator.maybePop exception — the only root
    // route, so maybePop is a no-op.
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders the trailing slot', (tester) async {
    await tester.pumpWidget(_Harness(
      child: const NuScreenHeader(
        title: 'Top score',
        trailing: Icon(Icons.settings),
      ),
    ));
    expect(find.byIcon(Icons.settings), findsOneWidget);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 320)),
      (name: 'tablet', size: Size(1280, 320)),
    ]) {
      testWidgets('${size.name} — title / trailing / long VI title',
          (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Column(
            children: [
              NuScreenHeader(title: 'Top score'),
              SizedBox(height: 12),
              NuScreenHeader(
                title: 'Difficulty Setting',
                trailing: Icon(Icons.info_outline, color: Colors.white),
              ),
              SizedBox(height: 12),
              NuScreenHeader(
                title: 'Xếp hạng điểm cao nhất trong tuần này của bạn',
              ),
            ],
          ),
        ));
        await tester.pump();

        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_screen_header_teal_${size.name}.png'),
        );
      });
    }
  });
}
