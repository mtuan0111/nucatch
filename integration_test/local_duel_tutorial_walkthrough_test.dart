import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show
        BlocProvider,
        CoreLocalizations,
        PreferencesKey,
        TourBloc,
        TourJumpToStep,
        TourState,
        TourStep;

import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/main.dart' as app;
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/helpers/tour_keys.dart';
import 'package:nucatch/helpers/tour_progress.dart';
import 'package:nucatch/helpers/tutorial_localization.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/screens/menu_screens/player/nu_local_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_select_play_mode_screen_wired.dart';
import 'package:nucatch/services/ai_greeting_service.dart';
import 'package:nucatch/services/combat_ble_service.dart';
import 'package:nucatch/services/fcm_service.dart';
import 'package:nucatch/widgets/global_tour_wrapper.dart';
import 'package:nucatch/widgets/tour_card.dart';

/// Walks the Local Duel ("Pass & Play") practice arc end to end on real
/// hardware: the real tap-to-answer on `LocalDuelTap`, the real "Ready" tap
/// on `LocalDuelRematch`, and Previous/Next at the arc's own boundaries —
/// the behaviours `tour_guide_test.dart`'s full walkthrough cannot currently
/// reach (it fails earlier, in the pre-existing `CombatOpponentTurn` lesson,
/// confirmed to fail identically with none of this arc's code in the tree).
///
/// Jumps straight past the main-menu tour and the Regular/Pick Right/Combat
/// practice via `TourJumpToStep` + fast-forwarding through `playOneStep()`
/// with no layout assertions, exactly like a player who already knows the
/// rest of the game would — only the Local Duel arc itself gets the full
/// title/progress-label/spotlight/interaction scrutiny.
///
/// Deliberately its own single-test file, same `app.main()` singleton
/// reasoning as `tour_guide_test.dart`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  FcmService.disablePermissionRequestForTest = true;

  testWidgets(
      'local duel practice: real tap-to-answer, real Ready tap, Previous/Next at the arc boundary',
      (tester) async {
    void step(String name) => dev.log('TEST_STEP: $name');

    final appL10n = await AppLocalizations.delegate.load(const Locale('en'));
    final coreL10n = await CoreLocalizations.delegate.load(const Locale('en'));
    final nextText = appL10n.tourNext.toUpperCase();
    final previousText = appL10n.tourPrevious.toUpperCase();
    final finishText = appL10n.tourFinish.toUpperCase();

    Future<void> doWait(double seconds) async {
      final ticks = (seconds * 10).ceil();
      for (int i = 0; i < ticks; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<bool> waitUntil(bool Function() condition,
        {double maxSeconds = 20}) async {
      for (int i = 0; i < maxSeconds * 10; i++) {
        if (condition()) return true;
        await tester.pump(const Duration(milliseconds: 100));
      }
      return condition();
    }

    Future<bool> waitFor(Finder finder, {double maxSeconds = 20}) =>
        waitUntil(() => finder.evaluate().isNotEmpty, maxSeconds: maxSeconds);

    BuildContext? rootContext() {
      final wrapper = find.byType(GlobalTourWrapper);
      return wrapper.evaluate().isEmpty ? null : tester.element(wrapper);
    }

    TourState tour() {
      final context = rootContext();
      return context == null
          ? const TourState()
          : BlocProvider.of<TourBloc>(context).state;
    }

    TutorialState tutorial() {
      final context = rootContext();
      return context == null
          ? const TutorialState()
          : BlocProvider.of<TutorialCubit>(context).state;
    }

    Future<void> dismissUpdateDialog() async {
      final later = find.text(coreL10n.later).hitTestable();
      if (later.evaluate().isNotEmpty) {
        step('dismissing update-available dialog');
        await tester.tap(later.first, warnIfMissed: false);
        await doWait(1);
      }
    }

    Finder currentCard() => find.byElementPredicate(
        (e) => e.widget is TourCard && (ModalRoute.of(e)?.isCurrent ?? true));

    Finder inCard(String text) => find
        .descendant(of: currentCard(), matching: find.text(text))
        .hitTestable();

    Rect screen() {
      final view = tester.view;
      return Offset.zero & (view.physicalSize / view.devicePixelRatio);
    }

    Future<void> settleCard() async {
      Rect? last;
      var still = 0;
      for (int i = 0; i < 50 && still < 3; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (currentCard().evaluate().isEmpty) return;
        final rect = tester.getRect(currentCard());
        still = rect == last ? still + 1 : 0;
        last = rect;
      }
    }

    Rect currentTarget() {
      if (currentCard().evaluate().isEmpty) return Rect.zero;
      final layer = find.ancestor(
          of: currentCard(), matching: find.byType(TourSpotlightLayer));
      if (layer.evaluate().isEmpty) return Rect.zero;
      return tester.widget<TourSpotlightLayer>(layer.first).measureTarget();
    }

    Future<void> settleTarget() async {
      await waitUntil(() => currentTarget() != Rect.zero, maxSeconds: 5);
      await settleCard();
    }

    void checkLayout(String label, {required bool expectTarget}) {
      expect(currentCard(), findsOneWidget,
          reason: '$label: exactly one visible card');
      final card = tester.getRect(currentCard());
      expect(screen().inflate(1).contains(card.topLeft), isTrue,
          reason: '$label: card $card starts off screen ${screen()}');
      expect(screen().inflate(1).contains(card.bottomRight), isTrue,
          reason: '$label: card $card ends off screen ${screen()}');

      final cardWidget = tester.widget<TourCard>(currentCard());
      if (cardWidget.onPrevious != null) {
        expect(inCard(previousText), findsOneWidget,
            reason: '$label: Previous button not tappable');
      }
      if (cardWidget.onNext != null) {
        expect(inCard(cardWidget.nextLabel?.toUpperCase() ?? nextText),
            findsOneWidget,
            reason: '$label: Next button not tappable');
      }

      if (!expectTarget) return;
      final target = currentTarget();
      expect(target, isNot(Rect.zero),
          reason: '$label: nothing is highlighted');
      expect(screen().overlaps(target), isTrue,
          reason: '$label: highlighted element $target is off screen');
      final overlap = card.intersect(target);
      final covered = overlap.width <= 0 || overlap.height <= 0
          ? 0.0
          : overlap.width * overlap.height / (target.width * target.height);
      expect(covered, lessThan(0.5),
          reason: '$label: card $card covers ${(covered * 100).round()}% '
              'of the highlighted element $target');
    }

    Future<void> tapInCard(String text, String label) async {
      await dismissUpdateDialog();
      expect(await waitFor(inCard(text), maxSeconds: 10), isTrue,
          reason: '$label: "$text" not tappable');
      await tester.tap(inCard(text).first);
      await tester.pump(const Duration(milliseconds: 300));
    }

    String lessonKey(int i) => TutorialScript.lessons[i].key;

    bool atLesson(int index, TutorialPhase phase) {
      final t = tutorial();
      return t.isActive && t.lessonIndex == index && t.phase == phase;
    }

    bool reached(int index, TutorialPhase phase) {
      final t = tutorial();
      if (!t.isActive) return false;
      return t.lessonIndex > index ||
          (t.lessonIndex == index && t.phase.index >= phase.index);
    }

    /// Same seed check `tour_guide_test.dart` uses for Local Duel lessons —
    /// no ambient `CombatBloc` to read (Local Duel holds two independent
    /// instances as plain State fields). For an already-ended seed
    /// (`isWinner != null`) this reads the real rendered result text, which
    /// is unconditional on `state.hasGameEnded`. For a live seed there is no
    /// externally-observable rendering of the raw requirement to assert on:
    /// `SeedTutorialCombat` sets `status: TurnStatus.playing` (not
    /// `initial`), so `TurnState.isShowExpect` is always false and the ring
    /// shows `state.typing` (empty), never `requirementString` — by design,
    /// same as every other seeded Combat/Local Duel lesson, not something
    /// this test can or should assert past "the screen loaded". The seed's
    /// actual numeric correctness is instead proven downstream, by the real
    /// tap-to-answer on `LocalDuelTap` only being able to advance the lesson
    /// because tapping key "4" against the seeded `expect` registers as
    /// correct (`state.point > previous.point` in `_handleTutorialProgress`).
    Future<void> checkSeed(int index) async {
      final lesson = TutorialScript.lessons[index];
      final label = 'lesson ${lesson.key}';
      final seed = lesson.combatSeed;
      if (seed == null) return;
      final ok = await waitUntil(() {
        final screen = find.byType(NuLocalDuelScreenWired);
        if (screen.evaluate().isEmpty) return false;
        if (seed.isWinner != null) {
          return find.text(appL10n.youWin).evaluate().isNotEmpty &&
              find.text(appL10n.youLose).evaluate().isNotEmpty;
        }
        return true;
      }, maxSeconds: 10);
      expect(ok, isTrue,
          reason:
              '$label: local duel screen not showing the expected seeded state');
    }

    Future<void> checkLesson(int index, TutorialPhase phase) async {
      final lesson = TutorialScript.lessons[index];
      final label = 'lesson ${lesson.key} (${phase.name})';
      final arrived = await waitUntil(
          () => atLesson(index, phase) && currentCard().evaluate().isNotEmpty);
      if (!arrived) {
        final t = tutorial();
        expect(reached(index, phase) || !t.isActive, isTrue,
            reason: '$label: expected this card, tutorial is at '
                '${lessonKey(t.lessonIndex)} (${t.phase.name})');
        step('skipped $label — it already moved on by itself');
        return;
      }
      await settleCard();
      if (!atLesson(index, phase) || currentCard().evaluate().isEmpty) {
        step('skipped $label — it moved on while settling');
        return;
      }
      final context = tester.element(currentCard());
      final card = tester.widget<TourCard>(currentCard());
      expect(card.title, tutorialLessonTitle(context, lesson),
          reason: '$label: title');
      expect(card.progress, TourProgress.lessonLabel(context, index),
          reason: '$label: progress label');
      final spotlight = phase == TutorialPhase.result
          ? lesson.resultSpotlight ?? lesson.spotlight
          : lesson.spotlight;
      final expectTarget = spotlight != TutorialSpotlight.wholeScreen;
      if (expectTarget) await settleTarget();
      if (!atLesson(index, phase)) {
        step('skipped $label — it moved on while settling');
        return;
      }
      checkLayout(label, expectTarget: expectTarget);
      step('checked $label');
    }

    /// Does what the current lesson card asks. Same as `tour_guide_test
    /// .dart`'s driver, including its `localDuelReadyButton` branch for
    /// `LocalDuelRematch` (reuses `tapButton` but has no
    /// `requiredButtonIndex` — that field is Pick Right's own).
    Future<void> playOneStep() async {
      final before = tutorial();
      final lesson = before.lesson;
      final label = '${lesson.key} (${before.phase.name})';
      step('playing $label');
      if (before.phase == TutorialPhase.result ||
          (before.phase == TutorialPhase.explain &&
              lesson.interaction == TutorialInteraction.next)) {
        await tapInCard(before.isLastLesson ? finishText : nextText, label);
      } else if (before.phase == TutorialPhase.explain &&
          lesson.interaction == TutorialInteraction.tapKey) {
        final key =
            find.byKey(TourKeys.keypadKeys[lesson.requiredKey]!).hitTestable();
        expect(await waitFor(key, maxSeconds: 10), isTrue,
            reason: '$label: highlighted key not tappable');
        await tester.tap(key.first);
      } else if (before.phase == TutorialPhase.explain &&
          lesson.interaction == TutorialInteraction.tapButton &&
          lesson.spotlight == TutorialSpotlight.localDuelReadyButton) {
        final button =
            find.byKey(TourKeys.localDuelReadyButtonKey).hitTestable();
        expect(await waitFor(button, maxSeconds: 10), isTrue,
            reason: '$label: highlighted Ready button not tappable');
        await tester.tap(button.first);
      } else if (before.phase == TutorialPhase.explain &&
          lesson.interaction == TutorialInteraction.tapButton) {
        final button = find
            .byKey(TourKeys.pickRightButtonKeys[lesson.requiredButtonIndex!])
            .hitTestable();
        expect(await waitFor(button, maxSeconds: 10), isTrue,
            reason: '$label: highlighted answer not tappable');
        await tester.tap(button.first);
      }
      final moved = await waitUntil(() {
        final t = tutorial();
        return !t.isActive ||
            t.lessonIndex != before.lessonIndex ||
            t.phase != before.phase ||
            t.seedToken != before.seedToken;
      }, maxSeconds: 25);
      expect(moved, isTrue, reason: '$label: tutorial never moved on');
    }

    Future<void> playTo(int index, TutorialPhase phase) async {
      for (int guard = 0; guard < 60; guard++) {
        final t = tutorial();
        if (t.isActive &&
            t.lessonIndex == index &&
            t.phase.index >= phase.index) {
          return;
        }
        expect(t.isActive, isTrue,
            reason: 'practice ended before reaching ${lessonKey(index)}');
        expect(t.lessonIndex <= index, isTrue,
            reason: 'went past ${lessonKey(index)} (${phase.name}) to '
                '${lessonKey(t.lessonIndex)}');
        await playOneStep();
      }
      fail('never reached ${lessonKey(index)} (${phase.name})');
    }

    TutorialPhase? restingPhase(TutorialLessonData lesson) {
      if (lesson.interaction != TutorialInteraction.watch) {
        return TutorialPhase.explain;
      }
      return lesson.hasResultBeat ? TutorialPhase.result : null;
    }

    // ── Setup ──────────────────────────────────────────────
    FcmService.disablePermissionRequestForTest = true;
    AiGreetingService.disableForTest = true;
    CombatBleService.disableForTest = true;
    TourKeys.reset();

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // Tablet-landscape physical size — Local Duel's split-screen layout is
    // meant to be seen this way (same family as `local_duel_full_match_test
    // .dart`'s tablet-landscape case).
    tester.view.physicalSize = const Size(2360, 1640);
    tester.view.devicePixelRatio = 2.0;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setBool(PreferencesKey.IS_MUTED, true);
    await prefs.setString(PreferencesKey.LOCALE, 'en');
    // Deliberately NOT marking has_completed_tour — the tour must auto-start
    // so `TutorialCubit.start()` (gated behind `gameTutorialStep1`, see
    // `global_tour_wrapper.dart`) is reachable at all.

    step('calling app.main()');
    app.main();

    // ── Skip straight past the menu tour into the practice ─
    expect(await waitUntil(() => tour().isTourActive, maxSeconds: 15), isTrue,
        reason: 'tour should auto-start');
    await dismissUpdateDialog();
    step('jumping straight to gameTutorialStep1');
    BlocProvider.of<TourBloc>(rootContext()!)
        .add(TourJumpToStep(TourStep.gameTutorialStep1.index));
    await doWait(1);
    expect(await waitUntil(() => tutorial().isActive, maxSeconds: 15), isTrue,
        reason: 'jumping to gameTutorialStep1 should start the practice');
    expect(atLesson(0, TutorialPhase.explain), isTrue,
        reason: 'the practice always opens on lesson 0 (Regular arc)');

    // ── Fast-forward through Regular/Pick Right/Combat, no checks ─
    // `tour_guide_test.dart` already covers these arcs' own layout/behaviour
    // in full; skipping assertions here also sidesteps its one known
    // pre-existing failure (`CombatOpponentTurn`'s result-beat spotlight,
    // confirmed to fail identically with none of this session's code in the
    // tree) — this test only cares about reaching the Local Duel arc intact.
    final firstLocalDuelIndex = TutorialScript.lessons
        .indexWhere((l) => l.arc == TutorialArc.localDuel);
    expect(firstLocalDuelIndex, greaterThan(0),
        reason: 'the script should contain a localDuel lesson');
    step('fast-forwarding to lesson ${lessonKey(firstLocalDuelIndex)}');
    for (int guard = 0;
        guard < TutorialScript.length + 5 &&
            tutorial().lessonIndex != firstLocalDuelIndex;
        guard++) {
      expect(tutorial().isActive, isTrue,
          reason: 'practice ended before reaching the localDuel arc');
      await playOneStep();
    }
    expect(tutorial().lessonIndex, firstLocalDuelIndex,
        reason: 'should have fast-forwarded exactly to the localDuel arc');
    expect(await waitFor(find.byType(NuLocalDuelScreenWired), maxSeconds: 20),
        isTrue,
        reason:
            'entering the localDuel arc should land on NuLocalDuelScreenWired');

    // ── The Local Duel arc itself: full scrutiny ───────────
    for (int i = firstLocalDuelIndex; i < TutorialScript.length; i++) {
      final lesson = TutorialScript.lessons[i];
      await playTo(i, TutorialPhase.explain);
      await checkSeed(i);
      await checkLesson(i, TutorialPhase.explain);

      final resting = restingPhase(lesson);
      if (resting == TutorialPhase.result) {
        await playTo(i, TutorialPhase.result);
        await checkLesson(i, TutorialPhase.result);
      }

      if (resting != null) {
        step('lesson ${lesson.key}: Previous');
        await tapInCard(previousText, lesson.key);
        final back = i == firstLocalDuelIndex
            ? TutorialCubit.previousSeededIndex(i)
            : TutorialCubit.previousSeededIndex(i);
        expect(
            await waitUntil(() =>
                reached(back, TutorialPhase.explain) &&
                tutorial().lessonIndex <= back),
            isTrue,
            reason: 'Previous from ${lesson.key} should land on '
                '${lessonKey(back)}, is at '
                '${lessonKey(tutorial().lessonIndex)}');
        if (i == firstLocalDuelIndex) {
          // Previous from the arc's own first lesson crosses back into the
          // Combat arc — confirms the entry-gate listeners in
          // `combat_nav.dart`/`player_nav.dart` handle that boundary in
          // both directions, not just forward into localDuel.
          expect(TutorialScript.lessons[back].arc, TutorialArc.combat,
              reason: 'Previous from the arc\'s first lesson should land '
                  'back in the combat arc');
        } else {
          await checkSeed(back);
          await checkLesson(back, TutorialPhase.explain);
        }
        // Play forward again to where Previous was pressed.
        await playTo(i, resting);
        await checkLesson(i, resting);
      }

      if (i == TutorialScript.length - 1) {
        await playTo(i, TutorialPhase.explain);
        await tapInCard(finishText, lesson.key);
      } else {
        await playTo(i + 1, TutorialPhase.explain);
      }
    }

    // ── Teardown ───────────────────────────────────────────
    step('asserting a clean return to NuSelectPlayModeScreenWired');
    expect(await waitUntil(() => !tutorial().isActive), isTrue,
        reason: 'Finish should end the practice');
    expect(
        await waitFor(find.byType(NuSelectPlayModeScreenWired), maxSeconds: 15),
        isTrue,
        reason: 'Finish should return to the play-mode picker');
    expect(await waitUntil(() => !tour().isTourActive), isTrue,
        reason: 'Finish should complete the tour');
    expect(find.text(appL10n.tourSkip), findsNothing,
        reason: 'no tour card should be left behind');
    step('done');
  });
}
