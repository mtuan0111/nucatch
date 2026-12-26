// Readable Long Numbers (idea 2026-12-26-03) — display-only digit grouping
// for long targets and typed answers.

/// The separator [groupDigits] inserts: a thin space (U+2009). Display only —
/// never part of a bloc string, an answer check or a recorded score. Strip it
/// (`value.replaceAll(kDigitGroupSeparator, '')`) wherever the raw digits are
/// needed again, e.g. a screen-reader label.
const String kDigitGroupSeparator = '\u2009';

/// Runs of fewer digits than this stay as they are ("6789", "1000").
const int kDigitGroupMinRun = 5;

final RegExp _longDigitRun = RegExp('[0-9]{$kDigitGroupMinRun,}');

/// Inserts [kDigitGroupSeparator] every three digits, counted from the right,
/// inside every run of [kDigitGroupMinRun] or more consecutive digits.
/// Everything else — shorter runs, operators, minus signs, spaces, letters —
/// is left untouched:
///
/// - `'12345'` → `'12 345'` (thin space)
/// - `'12345 + 6789'` → `'12 345 + 6789'`
/// - `'-1234567'` → `'-1 234 567'`
/// - `'4321'`, `''`, `'?'` → unchanged
String groupDigits(String value) {
  if (value.length < kDigitGroupMinRun) return value;
  return value.replaceAllMapped(_longDigitRun, (match) {
    final run = match[0]!;
    final buffer = StringBuffer();
    final head = run.length % 3;
    if (head > 0) buffer.write(run.substring(0, head));
    for (var i = head; i < run.length; i += 3) {
      if (i > 0) buffer.write(kDigitGroupSeparator);
      buffer.write(run.substring(i, i + 3));
    }
    return buffer.toString();
  });
}
