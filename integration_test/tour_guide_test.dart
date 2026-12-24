import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/screens/menu_screens/player/nu_gameplay_screen_wired.dart';

import 'tour_test_harness.dart';

/// Walks the first-launch onboarding tour — the main-menu part
/// (`GlobalTourWrapper`) and the Regular practice it starts
/// (`TutorialCubit` + `TutorialOverlay`) — forwards AND backwards, checking
/// layout and behaviour at every step (see `TourHarness`).
///
/// The tour ends after Regular: its last card's **Play** starts a real
/// Regular round and completes the tour. Pick Right, Combat and Pass & Play
/// are taught just in time, the first time each mode is opened — walked by
/// `tour_jit_pick_right_test.dart`, `tour_jit_combat_test.dart` and
/// `local_duel_tutorial_walkthrough_test.dart`.
///
/// Deliberately in its own single-test file: `app.main()` sets up
/// process-wide singletons that don't fully tear down between calls.
/// `has_completed_tour` is left unset so the tour auto-starts.
///
/// Device / orientation / font / language via `--dart-define`: `IPAD`,
/// `LANDSCAPE`, `FOLD_COVER`, `FONT_SIZE`, `NUCATCH_LOCALE`, `SHOT_DIR`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first-launch tour: menu + Regular practice, forwards and back',
      (tester) async {
    final h = await TourHarness.launch(tester);

    // ── Part 1: main menu, forwards and back ───────────────
    await h.walkMenuTour();

    // ── Part 2: the Regular practice, every lesson forwards and back ─
    expect(await h.waitFor(find.byType(NuGameplayScreenWired), maxSeconds: 20),
        isTrue,
        reason: 'entering the practice should land on NuGameplayScreenWired');
    await h.walkArc(TutorialArc.regular);

    // ── Play: a real Regular round, tour complete ──────────
    h.step('asserting a real Regular round after Play');
    await h.expectRealSoloRound(pickRight: false);
    expect(await h.waitUntil(() => !h.tour().isTourActive), isTrue,
        reason: 'Play should complete the tour');
    expect(h.tutorial().hasSeen(TutorialArc.pickRight), isFalse,
        reason: 'Pick Right is still taught just in time');
    expect(h.tutorial().hasSeen(TutorialArc.combat), isFalse);
    expect(h.tutorial().hasSeen(TutorialArc.localDuel), isFalse);
    expect(await h.persistedSeen(TutorialArc.regular), isTrue);
    await h.stopAudio();
    h.step('done');
  });
}
