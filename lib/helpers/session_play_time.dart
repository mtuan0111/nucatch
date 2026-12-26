import 'package:flutter/foundation.dart';

/// Breather Nudge (idea 2026-12-25-09): the active Solo play time of this app
/// process, banked by `TurnBloc` at the end of every non-tutorial Solo run
/// (paused time excluded).
///
/// Static, in-memory, process-lifetime only — never persisted
/// (no SharedPreferences, no Firestore). Once the total reaches
/// [kBreatherThresholdMs], one Solo Game Over shows a gentle "maybe stretch"
/// line; [consumeBreather] makes that happen exactly once per process.
class SessionPlayTime {
  SessionPlayTime._();

  /// Active play time after which the breather line is due (20 minutes).
  static const int kBreatherThresholdMs = 20 * 60 * 1000;

  static int _totalMs = 0;
  static bool _breatherConsumed = false;

  /// Accumulated active Solo play time, in milliseconds.
  static int get totalMs => _totalMs;

  /// Banks one run's active time. Non-positive values are ignored.
  static void addRun(int activeMs) {
    if (activeMs <= 0) return;
    _totalMs += activeMs;
  }

  /// Whether this process already showed its breather line.
  static bool get breatherConsumed => _breatherConsumed;

  /// Pure peek: the threshold is reached and the line was not shown yet.
  static bool get breatherDue =>
      _totalMs >= kBreatherThresholdMs && !_breatherConsumed;

  /// Atomic check-and-mark: returns true exactly once per process, the first
  /// time it is called while due; false forever after (and before the
  /// threshold, without marking anything).
  static bool consumeBreather() {
    if (!breatherDue) return false;
    _breatherConsumed = true;
    return true;
  }

  /// Zeroes the total and clears the consumed mark (tests only).
  @visibleForTesting
  static void reset() {
    _totalMs = 0;
    _breatherConsumed = false;
  }
}
