import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/helpers/digit_grouping.dart';

/// Readable Long Numbers (idea 2026-12-26-03): `groupDigits` puts a thin
/// space (U+2009) every three digits from the right in any run of 5+ digits
/// and leaves everything else alone.
void main() {
  const s = kDigitGroupSeparator;

  test('the separator is a thin space', () {
    expect(s, '\u2009');
  });

  test('every length 1-16 of a plain digit run', () {
    const expected = {
      1: '1',
      2: '12',
      3: '123',
      4: '1234',
      5: '12${s}345',
      6: '123${s}456',
      7: '1${s}234${s}567',
      8: '12${s}345${s}678',
      9: '123${s}456${s}789',
      10: '1${s}234${s}567${s}890',
      11: '12${s}345${s}678${s}901',
      12: '123${s}456${s}789${s}012',
      13: '1${s}234${s}567${s}890${s}123',
      14: '12${s}345${s}678${s}901${s}234',
      15: '123${s}456${s}789${s}012${s}345',
      16: '1${s}234${s}567${s}890${s}123${s}456',
    };
    const digits = '1234567890123456';
    for (final MapEntry(key: length, value: grouped) in expected.entries) {
      final raw = digits.substring(0, length);
      expect(groupDigits(raw), grouped, reason: 'length $length');
      // Stripping the separator always gives the raw digits back.
      expect(groupDigits(raw).replaceAll(s, ''), raw);
    }
  });

  test('short values (4 digits and under) are unchanged', () {
    for (final v in ['0', '7', '42', '100', '1000', '9999', '0123']) {
      expect(groupDigits(v), v);
    }
  });

  test('expressions: only the 5+ digit runs are grouped', () {
    expect(groupDigits('12345 + 6789'), '12${s}345 + 6789');
    expect(groupDigits('6789 - 12345'), '6789 - 12${s}345');
    expect(groupDigits('123456 × 78'), '123${s}456 × 78');
    expect(groupDigits('1234567890 / 5'), '1${s}234${s}567${s}890 / 5');
    expect(groupDigits('12 + 7 = ?'), '12 + 7 = ?');
    expect(groupDigits('30000 × 40000 = 1200000000'),
        '30${s}000 × 40${s}000 = 1${s}200${s}000${s}000');
    expect(groupDigits('1234 + 5678'), '1234 + 5678');
  });

  test('minus signs and other characters are kept as they are', () {
    expect(groupDigits('-1234567'), '-1${s}234${s}567');
    expect(groupDigits('-12345 | 12355 | 12344'),
        '-12${s}345 | 12${s}355 | 12${s}344');
    expect(groupDigits('Level 12345!'), 'Level 12${s}345!');
  });

  test('empty and digit-free strings are unchanged', () {
    expect(groupDigits(''), '');
    expect(groupDigits('?'), '?');
    expect(groupDigits('Which one is correct?'), 'Which one is correct?');
  });

  test('already-grouped input is not grouped again', () {
    final once = groupDigits('123456789012');
    expect(groupDigits(once), once);
  });
}
