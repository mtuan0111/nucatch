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
  group('goldens', () {
    for (final size in [
      (name: 'phone', size: Size(390, 150)),
      (name: 'tablet', size: Size(1280, 150)),
    ]) {
      testWidgets('${size.name} — filled x4 / empty', (tester) async {
        tester.view.physicalSize = size.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const _Harness(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NuRoomCodeTile(digit: '4'),
              SizedBox(width: 10),
              NuRoomCodeTile(digit: '7'),
              SizedBox(width: 10),
              NuRoomCodeTile(digit: '2'),
              SizedBox(width: 10),
              NuRoomCodeTile(),
            ],
          ),
        ));
        await tester.pump();

        await expectLater(
          find.byType(_Harness),
          matchesGoldenFile('goldens/nu_room_code_tile_teal_${size.name}.png'),
        );
      });
    }
  });
}
