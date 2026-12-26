import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/helpers/helper.dart';
import 'package:nucatch/helpers/safe_random.dart';

/// Readable Long Numbers (idea 2026-12-26-03), crash fix: `Random.nextInt`
/// throws for bounds above 2^32, so a 10+ digit answer used to end the run
/// with a `RangeError`. Every generator now works for answers of 1-16
/// digits, keeps its output shape, and stays exact.

/// Evaluates a generator expression ("a + b - c", "a × b", "a / b") left to
/// right — the generators only ever chain one operator family — failing on
/// an inexact division.
int _evaluate(String expression) {
  final tokens = expression.split(' ');
  expect(tokens.length.isOdd, isTrue, reason: expression);
  var value = int.parse(tokens.first);
  for (var i = 1; i < tokens.length; i += 2) {
    final operand = int.parse(tokens[i + 1]);
    switch (tokens[i]) {
      case '+':
        value += operand;
      case '-':
        value -= operand;
      case '×':
        value *= operand;
      case '/':
        expect(value % operand, 0, reason: 'inexact division: $expression');
        value ~/= operand;
      default:
        fail('unexpected operator "${tokens[i]}" in $expression');
    }
  }
  return value;
}

List<int> _operands(String expression) => [
      for (final (i, t) in expression.split(' ').indexed)
        if (i.isEven) int.parse(t),
    ];

void main() {
  const lengths = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16];
  const iterations = 300;

  test('randomCalculatorWithPlusMinus: lengths 1-16 never throw, stay exact',
      () {
    for (final length in lengths) {
      for (var i = 0; i < iterations; i++) {
        final r = Helper().randomCalculatorWithPlusMinus(length);
        final answer = r['expect']!;
        final expression = r['expression']!;
        expect(answer.length, length, reason: '$length: $answer');
        expect(expression, matches(RegExp(r'^\d+( [+-] \d+)+$')));
        expect(_operands(expression), everyElement(greaterThan(0)),
            reason: expression);
        expect(_evaluate(expression), int.parse(answer), reason: expression);
      }
    }
  });

  test('randomCalculatorWithMulDiv: lengths 1-16 never throw, stay exact', () {
    for (final length in lengths) {
      for (var i = 0; i < iterations; i++) {
        final r = Helper().randomCalculatorWithMulDiv(length);
        final answer = r['expect']!;
        final expression = r['expression']!;
        expect(answer.length, length, reason: '$length: $answer');
        expect(expression, matches(RegExp(r'^\d+ (× \d+( × \d+)*|/ \d+)$')));
        // No 0/1 operands: every factor/divisor is at least 2.
        expect(_operands(expression), everyElement(greaterThan(1)),
            reason: expression);
        expect(_evaluate(expression), int.parse(answer), reason: expression);
      }
    }
  });

  test('generateRandomNumber: lengths 1-21 (Extreme level + 5)', () {
    for (var length = 1; length <= 21; length++) {
      for (var i = 0; i < 50; i++) {
        final n = Helper().generateRandomNumber(length);
        expect(n, matches(RegExp('^\\d{$length}\$')));
      }
    }
  });

  test('randomCalculatorWithResult: lengths 1-16 never throw, stay exact', () {
    for (final length in lengths) {
      for (var i = 0; i < 100; i++) {
        final expression = Helper().randomCalculatorWithResult(length);
        final value = _evaluate(expression);
        expect(value.toString().length, length, reason: expression);
        expect(value.toString().split('').toSet(), hasLength(1),
            reason: 'repeated-digit target: $expression');
      }
    }
  });

  test('requests past 16 digits are clamped instead of overflowing', () {
    for (final length in [17, 18, 20, 25]) {
      final pm = Helper().randomCalculatorWithPlusMinus(length);
      final md = Helper().randomCalculatorWithMulDiv(length);
      expect(pm['expect']!.length, Helper.kMaxExpectLength);
      expect(md['expect']!.length, Helper.kMaxExpectLength);
      expect(_evaluate(pm['expression']!), int.parse(pm['expect']!));
      expect(_evaluate(md['expression']!), int.parse(md['expect']!));
    }
  });

  group('largestDivisorAtMost', () {
    int? naive(int n, int from) {
      var f = from;
      while (n % f != 0 && f > 2) {
        f--;
      }
      return (n % f != 0 || f < 2) ? null : f;
    }

    test('matches the old one-by-one walk', () {
      for (var n = 2; n <= 600; n++) {
        for (var from = 2; from <= max(2, n ~/ 2); from++) {
          expect(Helper.largestDivisorAtMost(n, from), naive(n, from),
              reason: 'n=$n from=$from');
        }
      }
    });

    test('stays fast on 16-digit values and only returns real divisors', () {
      const n = 9999999999999998; // even
      expect(Helper.largestDivisorAtMost(n, n ~/ 2), n ~/ 2);
      // 3 × 3333333333333333: the cofactor walk finds it in a step or two.
      expect(Helper.largestDivisorAtMost(9999999999999999, 4000000000000000),
          3333333333333333);
      final random = Random(3);
      for (var i = 0; i < 200; i++) {
        final n = randomInRange(random, 1000000000000000, 9999999999999999);
        final from = randomInRange(random, 2, n ~/ 2);
        final d = Helper.largestDivisorAtMost(n, from);
        if (d != null) {
          expect(n % d, 0);
          expect(d, inInclusiveRange(2, from));
        }
      }
    });
  });

  group('randomBelow', () {
    test('small bounds behave like nextInt', () {
      final a = Random(7), b = Random(7);
      for (var i = 0; i < 100; i++) {
        expect(randomBelow(a, 1000), b.nextInt(1000));
      }
    });

    test('bounds past 2^32 stay in range and use the whole range', () {
      final random = Random(42);
      const bound = 9000000000000000; // 16-digit range width
      var sawHigh = false;
      for (var i = 0; i < 2000; i++) {
        final v = randomBelow(random, bound);
        expect(v, inInclusiveRange(0, bound - 1));
        if (v > bound ~/ 2) sawHigh = true;
      }
      expect(sawHigh, isTrue);
      for (var i = 0; i < 200; i++) {
        expect(randomInRange(random, 1000000000000000, 9999999999999999),
            inInclusiveRange(1000000000000000, 9999999999999999));
      }
    });

    test('rejects an empty or out-of-range bound', () {
      expect(() => randomBelow(Random(), 0), throwsRangeError);
      expect(() => randomBelow(Random(), (1 << 62) + 1), throwsRangeError);
    });
  });
}
