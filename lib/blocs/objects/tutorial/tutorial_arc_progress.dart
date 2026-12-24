import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart' show TourState;

import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/helpers/tutorial_script.dart' show TutorialArc;

/// Which of the four practice arcs (Regular, Pick Right, Combat, Pass &
/// Play) the player has already been taught, persisted in
/// `SharedPreferences` as one boolean per arc (`seen_<arc>`).
///
/// An arc counts as seen once it's finished **or** skipped. Only Regular is
/// started by the onboarding tour; the other three start "just in time" —
/// the first time the player opens that mode — until they're seen.
///
/// Not a bloc: `TutorialCubit` owns one and mirrors the flags into
/// `TutorialState.seenArcs`, so screens read them synchronously from state.
class TutorialArcProgress {
  /// [prefs] is injectable for tests; defaults to the app-wide instance.
  TutorialArcProgress({Future<SharedPreferences> Function()? prefs})
      : _prefs = prefs ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _prefs;

  /// Set once the one-off migration below has run on this install.
  static const String migratedKey = 'seen_arcs_migrated';

  /// skeleton_core `TourBloc`'s own persisted "tour completed or skipped"
  /// flag (its private `_tourCompletedKey`).
  static const String tourCompletedKey = 'has_completed_tour';

  static String seenKey(TutorialArc arc) => 'seen_${arc.name}';

  late final Future<void> _migration = _migrate();

  /// One-off, on the first launch after the update that split the practice
  /// into arcs: a player who already completed or skipped the tour was
  /// already shown (or turned down) every arc back to back, so they're all
  /// marked seen — nobody gets surprise lessons. A player still in their
  /// first tour (or a brand-new install) keeps every arc unseen.
  Future<void> _migrate() async {
    final prefs = await _prefs();
    if (prefs.getBool(migratedKey) ?? false) return;
    if (migratedSeenArcs(
      tourAlreadyDone: prefs.getBool(tourCompletedKey) ?? false,
    ).isNotEmpty) {
      for (final arc in TutorialArc.values) {
        await prefs.setBool(seenKey(arc), true);
      }
    }
    await prefs.setBool(migratedKey, true);
  }

  /// Pure migration rule: every arc when the tour was already done before
  /// the update, none otherwise.
  static Set<TutorialArc> migratedSeenArcs({required bool tourAlreadyDone}) =>
      tourAlreadyDone ? TutorialArc.values.toSet() : <TutorialArc>{};

  /// The arcs already seen (after running the migration if it hasn't yet).
  Future<Set<TutorialArc>> load() async {
    await _migration;
    final prefs = await _prefs();
    return {
      for (final arc in TutorialArc.values)
        if (prefs.getBool(seenKey(arc)) ?? false) arc,
    };
  }

  Future<void> markSeen(TutorialArc arc) async {
    await _migration;
    final prefs = await _prefs();
    await prefs.setBool(seenKey(arc), true);
  }

  /// Settings > Restart tour: every arc is taught again — Regular with the
  /// tour, the others the next time their mode is opened. The migration
  /// stays done, so this is never undone by it.
  Future<void> clear() async {
    await _migration;
    final prefs = await _prefs();
    for (final arc in TutorialArc.values) {
      await prefs.remove(seenKey(arc));
    }
  }
}

/// Whether opening [arc]'s mode right now should start its practice: never
/// for Regular (the onboarding tour starts that one), never before the seen
/// flags have loaded, never once the arc is seen, never while the menu tour
/// is running or about to auto-start, and never while another arc is
/// already running (which also covers every tutorial-driven navigation).
bool shouldStartJustInTimeArc({
  required TutorialArc arc,
  required TutorialState tutorial,
  required TourState tour,
}) {
  if (arc == TutorialArc.regular) return false;
  if (tour.isTourActive || tour.shouldShowTour) return false;
  return tutorial.arcProgressLoaded &&
      !tutorial.isActive &&
      !tutorial.hasSeen(arc);
}
