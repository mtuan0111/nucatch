import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/helpers/pass_play_handicap.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('defaults to none and remembers each slot separately', () async {
    expect(await PassPlayHandicap.load(1), 0);
    await PassPlayHandicap.save(1, 10);
    await PassPlayHandicap.save(2, 5);
    expect(await PassPlayHandicap.load(1), 10);
    expect(await PassPlayHandicap.load(2), 5);
  });

  test('an unknown stored value reads as none', () async {
    SharedPreferences.setMockInitialValues({'pass_play_handicap_p1': 99});
    expect(await PassPlayHandicap.load(1), 0);
  });
}
