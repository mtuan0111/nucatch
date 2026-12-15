/// Combo Word Bursts (idea 2026-12-14-02,
/// `docs/marketing-ideas/reports/2026-12-14-02-combo-word-bursts.md` §1/§5) —
/// the purely cosmetic word ladder that sits on top of the Momentum Combo
/// streak. Pure Dart, no Flutter/BLoC imports: shared by `TurnState`,
/// `TurnBloc` (milestone haptics) and the Solo wired adapters (burst token).
///
/// Scoring is NOT derived from this file — `TurnState.comboMultiplier` /
/// `comboTier` (x1.25 / x1.5 / x2, capped at a streak of 4) stay the only
/// score inputs. This ladder deliberately keeps climbing past that cap.
library;

/// The five emotional word tiers, W1..W5 in ladder order.
enum ComboWordTier {
  /// W1 — streak 2 — "Not Bad".
  notBad,

  /// W2 — streak 3 — "Good".
  good,

  /// W3 — streak 4 — "Great".
  great,

  /// W4 — streak 6 — "Perfect".
  perfect,

  /// W5 — streak 10, then every +5 (15, 20, …) — "Unreal".
  unreal,
}

/// The fixed milestone streaks below the repeating top tier. Tune here
/// only — no widget or bloc hardcodes a threshold.
const Map<int, ComboWordTier> kComboWordMilestones = {
  2: ComboWordTier.notBad,
  3: ComboWordTier.good,
  4: ComboWordTier.great,
  6: ComboWordTier.perfect,
};

/// First streak that fires [ComboWordTier.unreal].
const int kComboWordTopTierStart = 10;

/// After [kComboWordTopTierStart], [ComboWordTier.unreal] repeats every this
/// many correct answers (15, 20, 25, …).
const int kComboWordTopTierEvery = 5;

/// The word tier for [streak] when (and only when) [streak] *is* a milestone;
/// `null` for every non-milestone streak (0, 1, 5, 7, 8, 9, 11, …), which get
/// only the existing ring pulse.
ComboWordTier? comboWordTierFor(int streak) {
  final fixed = kComboWordMilestones[streak];
  if (fixed != null) return fixed;
  if (streak >= kComboWordTopTierStart &&
      (streak - kComboWordTopTierStart) % kComboWordTopTierEvery == 0) {
    return ComboWordTier.unreal;
  }
  return null;
}

/// Wired-adapter decision (report §9 / spec §12): the burst token is bumped
/// only when the streak *rises* onto a milestone, and never while the
/// in-game tutorial is running. Returns the tier to play, or `null` for "do
/// not bump". [previousCount] is `null` before the adapter has seen its
/// first state, which never fires.
ComboWordTier? comboBurstTierForTransition({
  required int? previousCount,
  required int currentCount,
  required bool isTutorial,
}) {
  if (isTutorial) return null;
  if (previousCount == null || currentCount <= previousCount) return null;
  return comboWordTierFor(currentCount);
}

/// One tap of a milestone haptic pattern: vibrate for [durationMs], started
/// [delayBeforeMs] after the previous pulse *started* (0 for the first).
class ComboHapticPulse {
  final int durationMs;
  final int delayBeforeMs;

  const ComboHapticPulse(this.durationMs, {this.delayBeforeMs = 0});

  @override
  bool operator ==(Object other) =>
      other is ComboHapticPulse &&
      other.durationMs == durationMs &&
      other.delayBeforeMs == delayBeforeMs;

  @override
  int get hashCode => Object.hash(durationMs, delayBeforeMs);

  @override
  String toString() => 'ComboHapticPulse($durationMs, +$delayBeforeMs)';
}

/// Report §5's tier-scaled haptic pattern, replacing the default correct-
/// answer `VibrateShort()` on a milestone only. Multi-tap tiers leave a
/// perceptible gap *between* taps (W4: ~90 ms, W5: ~80 ms) so a platform
/// that cancels a running vibration on the next call still reads distinct
/// taps — hence `delayBeforeMs` = previous duration + gap.
List<ComboHapticPulse> comboMilestoneHaptics(ComboWordTier tier) {
  switch (tier) {
    case ComboWordTier.notBad:
      return const [ComboHapticPulse(100)];
    case ComboWordTier.good:
      return const [ComboHapticPulse(140)];
    case ComboWordTier.great:
      return const [ComboHapticPulse(160)];
    case ComboWordTier.perfect:
      return const [
        ComboHapticPulse(80),
        ComboHapticPulse(80, delayBeforeMs: 80 + 90),
      ];
    case ComboWordTier.unreal:
      return const [
        ComboHapticPulse(70),
        ComboHapticPulse(70, delayBeforeMs: 70 + 80),
        ComboHapticPulse(70, delayBeforeMs: 70 + 80),
      ];
  }
}
