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
  testWidgets('row layout renders one tile per digit in a single row',
      (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuRoomCode(code: '4729', layout: NuRoomCodeLayout.row),
    ));
    expect(find.byType(NuRoomCodeTile), findsNWidgets(4));
    final tiles =
        tester.widgetList<NuRoomCodeTile>(find.byType(NuRoomCodeTile));
    expect(tiles.map((t) => t.digit).join(), '4729');
  });

  testWidgets('grid layout wraps at 2 columns', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuRoomCode(code: '4729'), // default layout: grid
    ));
    final tops = tester
        .renderObjectList<RenderBox>(find.byType(NuRoomCodeTile))
        .map((r) => r.localToGlobal(Offset.zero).dy)
        .toSet();
    // 4 digits at 2 columns => 2 distinct row Y offsets.
    expect(tops.length, 2);
  });

  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 300)),
      (name: 'tablet', size: Size(1280, 300)),
    ]) {
      testWidgets('${size.name} — row / grid', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NuRoomCode(code: '4729', layout: NuRoomCodeLayout.row),
              SizedBox(height: 16),
              NuRoomCode(code: '4729', layout: NuRoomCodeLayout.grid),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_room_code_teal_${size.name}.png'),
        );
      });
    }
  });
}
