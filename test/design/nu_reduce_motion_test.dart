import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/theme/nu_reduce_motion.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<bool> _read(WidgetTester tester, {required bool os}) async {
  late bool result;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: os),
      child: Builder(builder: (context) {
        result = nuReduceMotion(context);
        return const SizedBox();
      }),
    ),
  );
  return result;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    NuReduceMotion.inApp.value = false;
  });

  testWidgets('off when neither the OS nor the in-app switch is on',
      (tester) async {
    expect(await _read(tester, os: false), isFalse);
  });

  testWidgets('the in-app switch alone reduces motion', (tester) async {
    NuReduceMotion.inApp.value = true;
    expect(await _read(tester, os: false), isTrue);
  });

  testWidgets('the OS setting alone reduces motion', (tester) async {
    expect(await _read(tester, os: true), isTrue);
  });

  test('set persists and load restores the switch', () async {
    await NuReduceMotion.set(true);
    NuReduceMotion.inApp.value = false;
    NuReduceMotion.load(await SharedPreferences.getInstance());
    expect(NuReduceMotion.inApp.value, isTrue);
  });
}
