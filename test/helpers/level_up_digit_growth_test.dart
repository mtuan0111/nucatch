import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/helpers/helper.dart';

/// Level-Up Moment (spec `.agents/specs/level-up-moment-ui-spec.md` §4 /
/// §9.11): Regular's "+1 digit" cue is only honest while every level step
/// grows the typed target by exactly one digit. These mirror the generator
/// arguments `TurnBloc._onGeneratedRequiredString` passes per difficulty —
/// if a generator or that mapping changes, this fails loudly instead of the
/// cue silently lying.
void main() {
  const samples = 20;
  const levels = [1, 2, 3, 4, 5];

  Set<int> lengths(String Function(int level) gen, int level) =>
      {for (var i = 0; i < samples; i++) gen(level).length};

  void expectPlusOnePerLevel(String name, String Function(int level) gen) {
    for (final level in levels) {
      final here = lengths(gen, level);
      final next = lengths(gen, level + 1);
      expect(here, hasLength(1), reason: '$name L$level is not fixed-length');
      expect(next.single, here.single + 1,
          reason: '$name L$level -> L${level + 1}');
    }
  }

  test('Easy: generateRandomNumber(level + 2)', () {
    expectPlusOnePerLevel('Easy', (l) => Helper().generateRandomNumber(l + 2));
  });

  test('Medium: randomCalculatorWithPlusMinus(level) expect', () {
    expectPlusOnePerLevel(
        'Medium', (l) => Helper().randomCalculatorWithPlusMinus(l)['expect']!);
  });

  test('Hard: randomCalculatorWithMulDiv(level) expect', () {
    expectPlusOnePerLevel(
        'Hard', (l) => Helper().randomCalculatorWithMulDiv(l)['expect']!);
  });

  test('Extreme: each branch grows by one digit per level', () {
    expectPlusOnePerLevel('Extreme plus/minus',
        (l) => Helper().randomCalculatorWithPlusMinus(l + 2)['expect']!);
    expectPlusOnePerLevel(
        'Extreme number', (l) => Helper().generateRandomNumber(l + 5));
    expectPlusOnePerLevel('Extreme mul/div',
        (l) => Helper().randomCalculatorWithMulDiv(l + 2)['expect']!);
  });
}
