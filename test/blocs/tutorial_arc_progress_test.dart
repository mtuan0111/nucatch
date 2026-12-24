import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_arc_progress.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart' show TourState;

/// A cubit whose arc progress has finished loading.
Future<TutorialCubit> _loadedCubit(TutorialArcProgress progress) async {
  final cubit = TutorialCubit(progress: progress);
  if (!cubit.state.arcProgressLoaded) {
    await cubit.stream.firstWhere((s) => s.arcProgressLoaded);
  }
  return cubit;
}

/// Lets fire-and-forget prefs writes land.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TutorialArcProgress', () {
    test('a fresh install has no arc seen and migrates once', () async {
      SharedPreferences.setMockInitialValues({});
      final progress = TutorialArcProgress();
      expect(await progress.load(), isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(TutorialArcProgress.migratedKey), isTrue);
    });

    test('markSeen persists one flag per arc', () async {
      SharedPreferences.setMockInitialValues({});
      final progress = TutorialArcProgress();
      await progress.markSeen(TutorialArc.pickRight);
      await progress.markSeen(TutorialArc.localDuel);
      expect(await TutorialArcProgress().load(),
          {TutorialArc.pickRight, TutorialArc.localDuel});
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('seen_pickRight'), isTrue);
      expect(prefs.getBool('seen_localDuel'), isTrue);
      expect(prefs.getBool('seen_combat'), isNull);
    });

    test('migration: tour already completed or skipped -> every arc seen',
        () async {
      SharedPreferences.setMockInitialValues({
        TutorialArcProgress.tourCompletedKey: true,
      });
      expect(await TutorialArcProgress().load(), TutorialArc.values.toSet());
    });

    test('migration: tour not done yet -> no arc seen', () async {
      SharedPreferences.setMockInitialValues({
        TutorialArcProgress.tourCompletedKey: false,
      });
      expect(await TutorialArcProgress().load(), isEmpty);
    });

    test('migration runs only once per install', () async {
      // Migrated as a brand-new player...
      SharedPreferences.setMockInitialValues({});
      await TutorialArcProgress().load();
      // ...who then completes the tour (TourBloc writes its flag): the next
      // launch must not mark the remaining arcs seen.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(TutorialArcProgress.tourCompletedKey, true);
      await prefs.setBool(
          TutorialArcProgress.seenKey(TutorialArc.regular), true);
      expect(await TutorialArcProgress().load(), {TutorialArc.regular});
    });

    test('clear() forgets every arc and the migration never re-applies',
        () async {
      SharedPreferences.setMockInitialValues({
        TutorialArcProgress.tourCompletedKey: true,
      });
      final progress = TutorialArcProgress();
      expect(await progress.load(), TutorialArc.values.toSet());
      await progress.clear();
      expect(await progress.load(), isEmpty);
      // Next launch: still migrated, still cleared.
      expect(await TutorialArcProgress().load(), isEmpty);
    });

    test('migratedSeenArcs is the pure migration rule', () {
      expect(TutorialArcProgress.migratedSeenArcs(tourAlreadyDone: true),
          TutorialArc.values.toSet());
      expect(TutorialArcProgress.migratedSeenArcs(tourAlreadyDone: false),
          isEmpty);
    });
  });

  group('TutorialCubit + TutorialArcProgress', () {
    test('loads the seen arcs into state', () async {
      SharedPreferences.setMockInitialValues({
        TutorialArcProgress.migratedKey: true,
        'seen_combat': true,
      });
      final cubit = await _loadedCubit(TutorialArcProgress());
      expect(cubit.state.arcProgressLoaded, isTrue);
      expect(cubit.state.seenArcs, {TutorialArc.combat});
      await cubit.close();
    });

    test('finish and skip both persist the arc as seen', () async {
      SharedPreferences.setMockInitialValues({});
      final cubit = await _loadedCubit(TutorialArcProgress());
      cubit.startArc(TutorialArc.pickRight);
      cubit.finish();
      cubit.startArc(TutorialArc.combat);
      cubit.skip();
      await _settle();
      expect(await TutorialArcProgress().load(),
          {TutorialArc.pickRight, TutorialArc.combat});
      await cubit.close();
    });

    test('backing out of Regular into the menu tour does not persist it',
        () async {
      SharedPreferences.setMockInitialValues({});
      final cubit = await _loadedCubit(TutorialArcProgress());
      cubit.start();
      cubit.backToMenuTour();
      await _settle();
      expect(await TutorialArcProgress().load(), isEmpty);
      await cubit.close();
    });

    test('resetArcProgress clears storage and state', () async {
      SharedPreferences.setMockInitialValues({
        TutorialArcProgress.tourCompletedKey: true,
      });
      final cubit = await _loadedCubit(TutorialArcProgress());
      expect(cubit.state.seenArcs, TutorialArc.values.toSet());
      cubit.resetArcProgress();
      expect(cubit.state.seenArcs, isEmpty);
      await _settle();
      expect(await TutorialArcProgress().load(), isEmpty);
      await cubit.close();
    });
  });

  group('shouldStartJustInTimeArc', () {
    // Tour already done, not running.
    const idleTour = TourState(
      isFirstLaunch: false,
      hasCompletedTour: true,
      isTourActive: false,
    );
    const loaded = TutorialState(arcProgressLoaded: true);

    bool due(TutorialArc arc,
            {TutorialState tutorial = loaded, TourState tour = idleTour}) =>
        shouldStartJustInTimeArc(arc: arc, tutorial: tutorial, tour: tour);

    test('starts an unseen just-in-time arc once progress has loaded', () {
      expect(due(TutorialArc.pickRight), isTrue);
      expect(due(TutorialArc.combat), isTrue);
      expect(due(TutorialArc.localDuel), isTrue);
    });

    test('never for Regular (the onboarding tour owns it)', () {
      expect(due(TutorialArc.regular), isFalse);
    });

    test('never for an arc already seen', () {
      expect(
          due(TutorialArc.pickRight,
              tutorial: loaded.copyWith(seenArcs: {TutorialArc.pickRight})),
          isFalse);
    });

    test('never before progress has loaded', () {
      expect(
          due(TutorialArc.pickRight, tutorial: const TutorialState()), isFalse);
    });

    test('never while another arc runs (tutorial-driven navigation)', () {
      expect(
          due(TutorialArc.combat,
              tutorial:
                  loaded.copyWith(isActive: true, arc: TutorialArc.localDuel)),
          isFalse);
    });

    test('never while the menu tour runs or is about to auto-start', () {
      expect(
          due(TutorialArc.pickRight,
              tour: const TourState(
                isFirstLaunch: false,
                hasCompletedTour: true,
                isTourActive: true,
              )),
          isFalse);
      expect(
          due(TutorialArc.pickRight,
              tour: const TourState(
                isFirstLaunch: true,
                hasCompletedTour: false,
                isTourActive: false,
              )),
          isFalse);
    });
  });
}
