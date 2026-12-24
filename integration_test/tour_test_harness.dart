import 'dart:developer' as dev;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show
        AudioBloc,
        BlocProvider,
        CoreLocalizations,
        MenuBloc,
        MenuOption,
        PreferencesKey,
        SelectOption,
        StopAllAudio,
        StopMusic,
        TourBloc,
        TourState,
        TourStep;

import 'package:nucatch/blocs/objects/combat/combat_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_bloc.dart';
import 'package:nucatch/blocs/objects/turn/turn_state.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_cubit.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/helpers/tour_keys.dart';
import 'package:nucatch/helpers/tour_progress.dart';
import 'package:nucatch/helpers/tutorial_localization.dart';
import 'package:nucatch/helpers/tutorial_script.dart';
import 'package:nucatch/localization/app_localizations.dart';
import 'package:nucatch/main.dart' as app;
import 'package:nucatch/screens/menu_screens/nu_home_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_combat_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_gameplay_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_local_duel_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_pick_right_gameplay_screen_wired.dart';
import 'package:nucatch/screens/menu_screens/player/nu_select_play_mode_screen_wired.dart';
import 'package:nucatch/services/ai_greeting_service.dart';
import 'package:nucatch/services/combat_ble_service.dart';
import 'package:nucatch/services/fcm_service.dart';
import 'package:nucatch/widgets/global_tour_wrapper.dart';
import 'package:nucatch/widgets/tour_card.dart';

/// Shared driver for the onboarding-tour / practice integration tests
/// (`tour_guide_test.dart`, `tour_jit_*_test.dart`,
/// `local_duel_tutorial_walkthrough_test.dart`). Not a test file itself —
/// each of those stays one `testWidgets` per file (`app.main()` sets up
/// process-wide singletons that don't tear down between calls).
///
/// [launch] boots the real app; [walkArc] then walks one practice arc
/// forwards AND back, checking layout and behaviour at every lesson:
///
/// - **Every card**: the right title and "Part · n / N" label, fully on
///   screen with its buttons tappable, and (where it points at something)
///   the spotlight target on screen and not covered by the card.
/// - **Every lesson after the arc's first**: Previous lands where it should
///   (`TutorialCubit.previousSeededIndex`, never outside the arc), that card
///   is checked the same way, then the walk plays forward again. On the
///   first lesson Previous goes back into the menu tour (Regular) or isn't
///   offered at all (an arc started just in time).
/// - **Every lesson that sets the game up**: the real `TurnBloc` /
///   `CombatBloc` holds that lesson's seeded data.
///
/// Lessons are completed the way a player would, driven by
/// `TutorialScript` itself, so adding or reordering lessons needs no change
/// here.
///
/// Device / orientation / font size / language come from the same
/// `--dart-define`s as before: `IPAD`, `LANDSCAPE`, `FOLD_COVER`,
/// `FONT_SIZE`, `NUCATCH_LOCALE`, and `SHOT_DIR` (save a PNG per card).
class TourHarness {
  TourHarness._(this.tester, this.appL10n, this.coreL10n);

  final WidgetTester tester;
  final AppLocalizations appL10n;
  final CoreLocalizations coreL10n;

  static const _localeCode =
      String.fromEnvironment('NUCATCH_LOCALE', defaultValue: 'en');
  static const _shotDir = String.fromEnvironment('SHOT_DIR', defaultValue: '');
  int _shotCount = 0;

  // NuPrimaryButton/NuSecondaryButton render their label UPPERCASE
  // (Teal Glow's `labelUppercase` rule).
  String get nextText => appL10n.tourNext.toUpperCase();
  String get previousText => appL10n.tourPrevious.toUpperCase();
  // Skip is a NuLinkButton, which renders its label as-is.
  String get skipText => appL10n.tourSkip;

  /// The last card's button: "Play" (a real round of that mode) for the
  /// Solo arcs, "Done" (back to Combat Mode) for the Combat ones.
  String endText(TutorialArc arc) => switch (arc) {
        TutorialArc.regular || TutorialArc.pickRight => appL10n.tourPlay,
        TutorialArc.combat || TutorialArc.localDuel => appL10n.tourDone,
      }
          .toUpperCase();

  /// Boots the app with fresh prefs plus [prefs] (bool / String / int
  /// values), forcing the screen from the `--dart-define`s. Leave
  /// `has_completed_tour` out to have the onboarding tour auto-start.
  static Future<TourHarness> launch(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
  }) async {
    FcmService.disablePermissionRequestForTest = true;
    AiGreetingService.disableForTest = true;
    CombatBleService.disableForTest = true;
    TourKeys.reset();

    final appL10n =
        await AppLocalizations.delegate.load(const Locale(_localeCode));
    final coreL10n =
        await CoreLocalizations.delegate.load(const Locale(_localeCode));
    final harness = TourHarness._(tester, appL10n, coreL10n);

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetDisplayFeatures();
    });

    const ipad = bool.fromEnvironment('IPAD', defaultValue: false);
    const landscape = bool.fromEnvironment('LANDSCAPE', defaultValue: false);
    const injectedFontSize = int.fromEnvironment('FONT_SIZE', defaultValue: -1);
    // FOLD_COVER: a Galaxy Z Fold7 closed, on its 1080x2520 cover screen —
    // the one foldable posture the Android emulator can't show natively.
    const foldCover = bool.fromEnvironment('FOLD_COVER', defaultValue: false);

    final portraitSize = ipad
        ? const Size(1640, 2360)
        : foldCover
            ? const Size(1080, 2520)
            : const Size(1080, 2400);
    harness
        .step('forcing ${ipad ? 'ipad' : foldCover ? 'fold cover' : 'phone'} '
            '${landscape ? 'landscape' : 'portrait'} physical size');
    tester.view.physicalSize = landscape ? portraitSize.flipped : portraitSize;
    tester.view.devicePixelRatio = ipad
        ? 2.0
        : foldCover
            ? 2.8125
            : 2.625;
    // The forced size is a different screen from the device's own, so its
    // real hinge doesn't apply.
    tester.view.displayFeatures = const [];

    // Prefs must be written BEFORE app.main(): TourBloc, SettingBloc and
    // TutorialArcProgress all read them as the tree is first built.
    final sharedPrefs = await SharedPreferences.getInstance();
    await sharedPrefs.clear();
    await sharedPrefs.setBool(PreferencesKey.IS_MUTED, true);
    await sharedPrefs.setString(PreferencesKey.LOCALE, _localeCode);
    if (injectedFontSize >= 0) {
      await sharedPrefs.setInt(PreferencesKey.FONT_SIZE, injectedFontSize);
    }
    for (final entry in prefs.entries) {
      final value = entry.value;
      if (value is bool) {
        await sharedPrefs.setBool(entry.key, value);
      } else if (value is int) {
        await sharedPrefs.setInt(entry.key, value);
      } else {
        await sharedPrefs.setString(entry.key, '$value');
      }
    }

    harness.step('calling app.main()');
    app.main();
    return harness;
  }

  /// Prefs for a player who finished (or skipped) the tour on this version
  /// and has seen exactly [seen] — the arc-progress migration is marked
  /// done so it can't mark every arc seen.
  static Map<String, Object> returningPlayerPrefs(
          {Set<TutorialArc> seen = const {}}) =>
      {
        'has_completed_tour': true,
        'seen_arcs_migrated': true,
        for (final arc in seen) 'seen_${arc.name}': true,
      };

  void step(String name) => dev.log('TEST_STEP: $name');

  // ── Waiting ────────────────────────────────────────────────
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

  // ── App state ──────────────────────────────────────────────
  /// Null until the app has mounted.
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

  /// The real `TurnBloc` behind whichever Solo gameplay screen is mounted,
  /// or null.
  TurnState? turn() {
    final screen = find.byWidgetPredicate((w) =>
        w is NuGameplayScreenWired || w is NuPickRightGameplayScreenWired);
    if (screen.evaluate().isEmpty) return null;
    return BlocProvider.of<TurnBloc>(tester.element(screen.first)).state;
  }

  /// A real update-check dialog can land on top of the app; dismiss it
  /// whenever it's actually on top.
  Future<void> dismissUpdateDialog() async {
    final later = find.text(coreL10n.later).hitTestable();
    if (later.evaluate().isNotEmpty) {
      step('dismissing update-available dialog');
      await tester.tap(later.first, warnIfMissed: false);
      await doWait(1);
    }
  }

  // ── Navigation ─────────────────────────────────────────────
  /// Home -> Select Play Mode, dispatching the same `SelectOption` a real
  /// tap on "Start" does (synthetic taps on the menu buttons are flaky
  /// on-device — see `screen_walkthrough.dart`'s `tapMenuOptionAndWait`).
  Future<void> openPlayModePicker() async {
    expect(
        await waitFor(find.byType(NuHomeScreenWired), maxSeconds: 25), isTrue,
        reason: 'home screen never appeared');
    await dismissUpdateDialog();
    BlocProvider.of<MenuBloc>(tester.element(find.byType(NuHomeScreenWired)))
        .add(SelectOption(option: MenuOption.start));
    expect(await waitFor(find.byType(NuSelectPlayModeScreenWired)), isTrue,
        reason: 'Start should reach the play-mode picker');
  }

  /// Invokes the [NuChoiceCard] of [variant] inside [within]'s subtree.
  /// Scoped because Combat Mode reuses `NuChoiceCardVariant.combat` for its
  /// Pass & Play card, while Select Play Mode's Combat card is still
  /// mounted beneath it.
  Future<void> tapChoiceCard(NuChoiceCardVariant variant,
      {required Finder within}) async {
    final finder = find.descendant(
        of: within,
        matching: find.byWidgetPredicate(
            (w) => w is NuChoiceCard && w.variant == variant));
    expect(await waitFor(finder), isTrue,
        reason: 'expected a NuChoiceCard with variant $variant');
    await dismissUpdateDialog();
    step('tapping ${variant.name} card');
    tester.widget<NuChoiceCard>(finder.first).onPressed?.call();
    await tester.pump(const Duration(milliseconds: 500));
  }

  // ── The card on screen ─────────────────────────────────────
  /// The tour card on the screen that's actually showing — a lesson
  /// hosted on GameOverScreen also builds a card on the PlayScreen beneath
  /// it, which the player can't see.
  Finder currentCard() => find.byElementPredicate(
      (e) => e.widget is TourCard && (ModalRoute.of(e)?.isCurrent ?? true));

  Finder inCard(String text) => find
      .descendant(of: currentCard(), matching: find.text(text))
      .hitTestable();

  Rect screen() {
    final view = tester.view;
    return Offset.zero & (view.physicalSize / view.devicePixelRatio);
  }

  Future<void> saveShot(String label) async {
    if (_shotDir.isEmpty) return;
    final renderView = tester.binding.renderViews.first;
    final image = await (renderView.debugLayer! as OffsetLayer)
        .toImage(renderView.paintBounds, pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    _shotCount++;
    final name = '${_shotCount.toString().padLeft(3, '0')}_'
        '${label.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')}';
    File('$_shotDir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  }

  /// Waits until the card has stopped moving.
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

  /// Waits for the step's highlighted element to be on screen.
  Future<void> settleTarget() async {
    await waitUntil(() => currentTarget() != Rect.zero, maxSeconds: 5);
    await settleCard();
  }

  /// Layout of the card now showing: fully on screen, its buttons tappable,
  /// and — when [expectTarget] — the spotlight target on screen and not
  /// hidden behind the card.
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
    expect(target, isNot(Rect.zero), reason: '$label: nothing is highlighted');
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

  // ── Menu part ──────────────────────────────────────────────
  Future<void> checkMenuStep(TourStep expected) async {
    final label = 'menu ${expected.name}';
    expect(
        await waitUntil(() =>
            tour().isTourActive &&
            tour().currentTourStep == expected &&
            currentCard().evaluate().isNotEmpty),
        isTrue,
        reason: '$label: expected this menu card, '
            'tour is at ${tour().currentTourStep}');
    await settleCard();
    final card = tester.widget<TourCard>(currentCard());
    expect(card.progress,
        TourProgress.menuLabel(tester.element(currentCard()), expected),
        reason: '$label: progress label');
    expect(card.title, isNotEmpty, reason: '$label: title');
    if (expected != TourStep.welcome) await settleTarget();
    checkLayout(label, expectTarget: expected != TourStep.welcome);
    await saveShot(label);
    step('checked $label');
  }

  /// Walks the five main-menu steps forwards and back, ending with Next on
  /// the last one (which starts the Regular practice).
  Future<void> walkMenuTour() async {
    const menuSteps = TourProgress.menuSteps;
    for (int k = 0; k < menuSteps.length; k++) {
      await checkMenuStep(menuSteps[k]);
      if (k > 0) {
        step('menu ${menuSteps[k].name}: Previous');
        await tapInCard(previousText, menuSteps[k].name);
        await checkMenuStep(TourProgress.previousBefore(menuSteps[k])!);
        await tapInCard(nextText, menuSteps[k - 1].name);
        await checkMenuStep(menuSteps[k]);
      }
      step('menu ${menuSteps[k].name}: Next');
      await tapInCard(nextText, menuSteps[k].name);
    }
  }

  // ── Practice part ──────────────────────────────────────────
  String lessonKey(int i) => TutorialScript.lessons[i].key;

  bool atLesson(int index, TutorialPhase phase) {
    final t = tutorial();
    return t.isActive && t.lessonIndex == index && t.phase == phase;
  }

  /// At lesson [index] in [phase] or a later phase of it, or past it.
  bool reached(int index, TutorialPhase phase) {
    final t = tutorial();
    if (!t.isActive) return false;
    return t.lessonIndex > index ||
        (t.lessonIndex == index && t.phase.index >= phase.index);
  }

  /// The seeded data a lesson's real game must hold right after it's set
  /// up — checked whether it was reached with Next or Previous.
  Future<void> checkSeed(int index) async {
    final lesson = TutorialScript.lessons[index];
    final label = 'lesson ${lesson.key}';
    if (lesson.turnSeed case final seed?) {
      final ok = await waitUntil(() {
        final s = turn();
        return s != null &&
            s.isTutorial &&
            s.requirementString == seed.requirementString &&
            s.expect == seed.expect &&
            s.questionExpression == seed.questionExpression;
      }, maxSeconds: 10);
      expect(ok, isTrue,
          reason: '$label: game not set up with "${seed.requirementString}"');
    }
    if (lesson.combatSeed case final seed?) {
      if (lesson.hostScreen == TutorialHostScreen.localDuelScreen) {
        // Pass & Play seeds two `CombatBloc`s held as plain State fields —
        // nothing ambient to read. An already-ended seed shows both result
        // texts; a live one only proves itself downstream, by the real
        // tap-to-answer on `LocalDuelTap` registering as correct.
        final ok = await waitUntil(() {
          if (find.byType(NuLocalDuelScreenWired).evaluate().isEmpty) {
            return false;
          }
          if (seed.isWinner != null) {
            return find.text(appL10n.youWin).evaluate().isNotEmpty &&
                find.text(appL10n.youLose).evaluate().isNotEmpty;
          }
          return true;
        }, maxSeconds: 10);
        expect(ok, isTrue,
            reason: '$label: local duel screen not showing the expected '
                'seeded state');
        return;
      }
      final ok = await waitUntil(() {
        final screen = find.byType(NuCombatDuelScreenWired);
        if (screen.evaluate().isEmpty) return false;
        final s =
            BlocProvider.of<CombatBloc>(tester.element(screen.first)).state;
        return s.isTutorial &&
            s.requirementString == seed.requirementString &&
            s.expect == seed.expect &&
            s.opponentLives == seed.opponentLives;
      }, maxSeconds: 10);
      expect(ok, isTrue,
          reason: '$label: match not set up with "${seed.requirementString}"');
    }
  }

  /// Checks the card of lesson [index] in [phase] — skipped (and logged) if
  /// the lesson already moved on by itself.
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
    await saveShot(label);
    step('checked $label');
  }

  /// Does what the current lesson card asks — tap Next / Play / Done, tap
  /// the required key or answer, or wait for a real timer / scripted
  /// opponent — and waits for the tutorial to move on.
  Future<void> playOneStep() async {
    final before = tutorial();
    final lesson = before.lesson;
    final label = '${lesson.key} (${before.phase.name})';
    step('playing $label');
    if (before.phase == TutorialPhase.result ||
        (before.phase == TutorialPhase.explain &&
            lesson.interaction == TutorialInteraction.next)) {
      await tapInCard(
          before.isLastLesson ? endText(before.arc) : nextText, label);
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
      // LocalDuelRematch reuses `tapButton` with no `requiredButtonIndex`:
      // its one real target is the Ready button.
      final button = find.byKey(TourKeys.localDuelReadyButtonKey).hitTestable();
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
    // `watch` lessons / `acting`: the real game moves the tutorial on.
    final moved = await waitUntil(() {
      final t = tutorial();
      return !t.isActive ||
          t.lessonIndex != before.lessonIndex ||
          t.phase != before.phase ||
          t.seedToken != before.seedToken;
    }, maxSeconds: 25);
    expect(moved, isTrue, reason: '$label: tutorial never moved on');
  }

  /// Plays forward until lesson [index] is in [phase] (or a later phase of
  /// it — a lesson that only watches a short real timer can be past its
  /// explain card before there's a chance to see it).
  Future<void> playTo(int index, TutorialPhase phase) async {
    for (int guard = 0; guard < 40; guard++) {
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

  /// The card a lesson rests on long enough to press Previous on: its
  /// explain card, unless it only watches a real timer/opponent — then its
  /// result card, if it has one.
  TutorialPhase? restingPhase(TutorialLessonData lesson) {
    if (lesson.interaction != TutorialInteraction.watch) {
      return TutorialPhase.explain;
    }
    return lesson.hasResultBeat ? TutorialPhase.result : null;
  }

  /// Waits for [arc] to be running on its first lesson.
  Future<void> expectArcStarted(TutorialArc arc) async {
    expect(
        await waitUntil(() => tutorial().isActive && tutorial().arc == arc,
            maxSeconds: 20),
        isTrue,
        reason: '${arc.name} practice should have started, tutorial is '
            '${tutorial().isActive ? 'at ${lessonKey(tutorial().lessonIndex)}' : 'inactive'}');
    expect(tutorial().lessonIndex, TutorialScript.firstIndexOf(arc),
        reason: '${arc.name} practice should open on its first lesson');
  }

  /// No Previous on an arc started just in time: nothing comes before it.
  Future<void> expectNoPreviousOnFirstLesson(TutorialArc arc) async {
    final first = TutorialScript.firstIndexOf(arc);
    if (!(await waitUntil(() =>
        tutorial().lessonIndex == first &&
        currentCard().evaluate().isNotEmpty))) {
      step('skipped the no-Previous check — ${lessonKey(first)} moved on');
      return;
    }
    expect(tester.widget<TourCard>(currentCard()).onPrevious, isNull,
        reason: '${lessonKey(first)}: a just-in-time arc has no Previous');
    expect(inCard(previousText), findsNothing,
        reason: '${lessonKey(first)}: no Previous button');
  }

  /// Walks [arc] — already started — forwards and back to its last card,
  /// then taps that card's Play / Done. Returns once the practice ended.
  Future<void> walkArc(TutorialArc arc) async {
    await expectArcStarted(arc);
    final first = TutorialScript.firstIndexOf(arc);
    final last = TutorialScript.lastIndexOf(arc);

    for (int i = first; i <= last; i++) {
      final lesson = TutorialScript.lessons[i];
      await playTo(i, TutorialPhase.explain);
      await checkSeed(i);
      await checkLesson(i, TutorialPhase.explain);
      if (i == first && arc != TutorialArc.regular) {
        await expectNoPreviousOnFirstLesson(arc);
      }

      final resting = restingPhase(lesson);
      if (resting == TutorialPhase.result) {
        await playTo(i, TutorialPhase.result);
        await checkLesson(i, TutorialPhase.result);
      }

      final hasPrevious = i != first || arc == TutorialArc.regular;
      if (resting != null && hasPrevious) {
        step('lesson ${lesson.key}: Previous');
        await tapInCard(previousText, lesson.key);
        if (i == first) {
          // Regular: back out into the last menu step, then in again.
          await checkMenuStep(TourProgress.menuSteps.last);
          await tapInCard(nextText, 'menu ${TourProgress.menuSteps.last.name}');
        } else {
          final back = TutorialCubit.previousSeededIndex(i);
          expect(TutorialScript.lessons[back].arc, arc,
              reason: 'Previous from ${lesson.key} must stay in ${arc.name}');
          expect(
              await waitUntil(() =>
                  reached(back, TutorialPhase.explain) &&
                  tutorial().lessonIndex <= back),
              isTrue,
              reason: 'Previous from ${lesson.key} should land on '
                  '${lessonKey(back)}, is at '
                  '${lessonKey(tutorial().lessonIndex)}');
          await checkSeed(back);
          await checkLesson(back, TutorialPhase.explain);
        }
        await playTo(i, resting);
        await checkLesson(i, resting);
      }

      if (i == last) {
        await playTo(i, TutorialPhase.explain);
        // The wrap-up's only way forward: Play / Done.
        await tapInCard(endText(arc), lesson.key);
      } else {
        await playTo(i + 1, TutorialPhase.explain);
      }
    }

    expect(await waitUntil(() => !tutorial().isActive), isTrue,
        reason: '${endText(arc)} should end the ${arc.name} practice');
    expect(tutorial().arc, arc);
    expect(tutorial().hasSeen(arc), isTrue,
        reason: '${arc.name} should now be marked seen');
    step('${arc.name} practice finished');
  }

  /// A real (non-practice) Solo round of [pickRight] / Regular is running.
  Future<void> expectRealSoloRound({required bool pickRight}) async {
    final ok = await waitUntil(() {
      final s = turn();
      return s != null &&
          !s.isTutorial &&
          (s.difficultyModel?.isPickRightMode ?? false) == pickRight &&
          find
              .byType(pickRight
                  ? NuPickRightGameplayScreenWired
                  : NuGameplayScreenWired)
              .evaluate()
              .isNotEmpty;
    }, maxSeconds: 15);
    expect(ok, isTrue,
        reason: 'a real ${pickRight ? 'Pick Right' : 'Regular'} round '
            'should be running, turn is ${turn()?.difficultyModel}');
    expect(find.text(skipText), findsNothing,
        reason: 'no tour card should be left behind');
  }

  /// Persisted seen flag of [arc].
  Future<bool> persistedSeen(TutorialArc arc) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('seen_${arc.name}') ?? false;
  }

  /// [finder] is gone from the tree — given time for its page's pop
  /// transition, during which a route that's no longer current is still
  /// mounted.
  Future<void> expectGone(Finder finder, {required String reason}) async {
    await waitUntil(() => finder.evaluate().isEmpty, maxSeconds: 5);
    expect(finder, findsNothing, reason: reason);
  }

  /// Call as a test's last step. Home's looping background music
  /// (`NuHomeScreenWired`, on the root `AudioBloc` in `menu_nav.dart`) plays
  /// for the app's whole life — at volume 0 when muted, but still playing —
  /// and audioplayers tracks a playing player's position with a frame
  /// callback (`FramePositionUpdater`). Left running, that callback
  /// outlives the widget tree and fails the test at teardown ("An animation
  /// is still running even after the widget tree was disposed"); stopping
  /// on the way down is too late, since stopping awaits the platform before
  /// it cancels the callback. So stop every `AudioBloc` (the app's, the
  /// menu's, the game's) through its own events and let that land.
  Future<void> stopAudio() async {
    step('stopping audio before teardown');
    // `skipOffstage: false`: Home sits on the page beneath the game, which
    // is offstage while any other page covers it.
    final contexts = <BuildContext>[
      if (rootContext() case final context?) context,
      ...find.byType(NuHomeScreenWired, skipOffstage: false).evaluate(),
      ...find
          .byWidgetPredicate(
              (w) =>
                  w is NuGameplayScreenWired ||
                  w is NuPickRightGameplayScreenWired ||
                  w is NuCombatDuelScreenWired ||
                  w is NuLocalDuelScreenWired,
              skipOffstage: false)
          .evaluate(),
    ];
    expect(find.byType(NuHomeScreenWired, skipOffstage: false), findsOneWidget,
        reason: 'Home (owner of the menu music) should still be mounted');
    final blocs = <AudioBloc>{};
    for (final context in contexts) {
      try {
        blocs.add(BlocProvider.of<AudioBloc>(context));
      } catch (_) {
        // No AudioBloc above this one.
      }
    }
    for (final bloc in blocs) {
      if (bloc.isClosed) continue;
      bloc
        ..add(StopMusic())
        ..add(StopAllAudio());
    }
    await doWait(1.5);
  }
}
