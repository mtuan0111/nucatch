import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/helpers/session_play_time.dart';

/// Breather Nudge (idea 2026-12-25-09): the in-memory, process-lifetime
/// accumulator of active Solo play time and its once-per-process breather.
void main() {
  const minute = 60 * 1000;

  setUp(SessionPlayTime.reset);

  test('threshold is 20 minutes', () {
    expect(SessionPlayTime.kBreatherThresholdMs, 20 * minute);
  });

  test('below threshold: not due, consume returns false and marks nothing', () {
    SessionPlayTime.addRun(19 * minute);
    expect(SessionPlayTime.totalMs, 19 * minute);
    expect(SessionPlayTime.breatherDue, isFalse);
    expect(SessionPlayTime.consumeBreather(), isFalse);
    expect(SessionPlayTime.breatherConsumed, isFalse);

    // Still available once the threshold is reached later.
    SessionPlayTime.addRun(minute);
    expect(SessionPlayTime.breatherDue, isTrue);
    expect(SessionPlayTime.consumeBreather(), isTrue);
  });

  test('several runs summing to the threshold: due, consumed exactly once', () {
    SessionPlayTime.addRun(8 * minute);
    SessionPlayTime.addRun(7 * minute);
    expect(SessionPlayTime.breatherDue, isFalse);
    SessionPlayTime.addRun(5 * minute);
    expect(SessionPlayTime.totalMs, 20 * minute);
    expect(SessionPlayTime.breatherDue, isTrue);
    // Peeking does not consume.
    expect(SessionPlayTime.breatherDue, isTrue);
    expect(SessionPlayTime.breatherConsumed, isFalse);

    expect(SessionPlayTime.consumeBreather(), isTrue);
    expect(SessionPlayTime.breatherConsumed, isTrue);
    expect(SessionPlayTime.consumeBreather(), isFalse);
    expect(SessionPlayTime.breatherDue, isFalse);

    // More play never re-arms it.
    SessionPlayTime.addRun(30 * minute);
    expect(SessionPlayTime.breatherDue, isFalse);
    expect(SessionPlayTime.consumeBreather(), isFalse);
  });

  test('over the threshold in one run is due', () {
    SessionPlayTime.addRun(25 * minute);
    expect(SessionPlayTime.breatherDue, isTrue);
  });

  test('zero and negative runs are ignored', () {
    SessionPlayTime.addRun(0);
    SessionPlayTime.addRun(-5 * minute);
    expect(SessionPlayTime.totalMs, 0);
    SessionPlayTime.addRun(3 * minute);
    SessionPlayTime.addRun(-1);
    expect(SessionPlayTime.totalMs, 3 * minute);
  });

  test('reset clears the total and the consumed mark', () {
    SessionPlayTime.addRun(20 * minute);
    expect(SessionPlayTime.consumeBreather(), isTrue);
    SessionPlayTime.reset();
    expect(SessionPlayTime.totalMs, 0);
    expect(SessionPlayTime.breatherConsumed, isFalse);
    expect(SessionPlayTime.breatherDue, isFalse);
  });
}
