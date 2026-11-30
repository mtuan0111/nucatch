import 'package:flutter/widgets.dart';
import 'package:nucatch/blocs/objects/tutorial/tutorial_state.dart';
import 'package:nucatch/helpers/const.dart' show lang;
import 'package:nucatch/helpers/tutorial_script.dart';

/// Maps a [TutorialLessonData.key] to its localized title/description.
/// Dart has no reflection, so this is an explicit switch rather than a
/// dynamic `tourRule${lesson.key}Title` lookup — every lesson added to
/// `tutorial_script.dart` needs a matching case here (and matching
/// `tourRule*` keys in every `lib/localization/app_*.arb`).
String tutorialLessonTitle(BuildContext context, TutorialLessonData lesson) {
  switch (lesson.key) {
    case 'RegularWelcome':
      return lang(context).tourRuleRegularWelcomeTitle;
    case 'RegularMemorize':
      return lang(context).tourRuleRegularMemorizeTitle;
    case 'RegularTypeBack':
      return lang(context).tourRuleRegularTypeBackTitle;
    case 'RegularTimer':
      return lang(context).tourRuleRegularTimerTitle;
    case 'RegularReset':
      return lang(context).tourRuleRegularResetTitle;
    case 'RegularLevelUp':
      return lang(context).tourRuleRegularLevelUpTitle;
    case 'RegularGameOver':
      return lang(context).tourRuleRegularGameOverTitle;
    case 'RegularWrapUp':
      return lang(context).tourRuleRegularWrapUpTitle;
    case 'PickRightWelcome':
      return lang(context).tourRulePickRightWelcomeTitle;
    case 'PickRightCorrect':
      return lang(context).tourRulePickRightCorrectTitle;
    case 'PickRightWrong':
      return lang(context).tourRulePickRightWrongTitle;
    case 'PickRightTimer':
      return lang(context).tourRulePickRightTimerTitle;
    case 'PickRightWrapUp':
      return lang(context).tourRulePickRightWrapUpTitle;
    case 'CombatWelcome':
      return lang(context).tourRuleCombatWelcomeTitle;
    case 'CombatYourTurn':
      return lang(context).tourRuleCombatYourTurnTitle;
    case 'CombatOpponentTurn':
      return lang(context).tourRuleCombatOpponentTurnTitle;
    case 'CombatWin':
      return lang(context).tourRuleCombatWinTitle;
    case 'CombatWrapUp':
      return lang(context).tourRuleCombatWrapUpTitle;
    case 'LocalDuelWelcome':
      return lang(context).tourRuleLocalDuelWelcomeTitle;
    case 'LocalDuelTap':
      return lang(context).tourRuleLocalDuelTapTitle;
    case 'LocalDuelRematch':
      return lang(context).tourRuleLocalDuelRematchTitle;
    case 'LocalDuelWrapUp':
      return lang(context).tourRuleLocalDuelWrapUpTitle;
  }
  return lesson.key;
}

/// Returns the "what just happened" result-beat copy when [phase] is
/// [TutorialPhase.result] and the lesson has one, otherwise the normal
/// explain-phase description.
String tutorialLessonDescription(
  BuildContext context,
  TutorialLessonData lesson,
  TutorialPhase phase,
) {
  final useResult = phase == TutorialPhase.result && lesson.hasResultBeat;

  switch (lesson.key) {
    case 'RegularWelcome':
      return lang(context).tourRuleRegularWelcomeDesc;
    case 'RegularMemorize':
      return lang(context).tourRuleRegularMemorizeDesc;
    case 'RegularTypeBack':
      return useResult
          ? lang(context).tourRuleRegularTypeBackResult
          : lang(context).tourRuleRegularTypeBackDesc;
    case 'RegularTimer':
      return useResult
          ? lang(context).tourRuleRegularTimerResult
          : lang(context).tourRuleRegularTimerDesc;
    case 'RegularReset':
      return lang(context).tourRuleRegularResetDesc;
    case 'RegularLevelUp':
      return useResult
          ? lang(context).tourRuleRegularLevelUpResult
          : lang(context).tourRuleRegularLevelUpDesc;
    case 'RegularGameOver':
      return lang(context).tourRuleRegularGameOverDesc;
    case 'RegularWrapUp':
      return lang(context).tourRuleRegularWrapUpDesc;
    case 'PickRightWelcome':
      return lang(context).tourRulePickRightWelcomeDesc;
    case 'PickRightCorrect':
      return useResult
          ? lang(context).tourRulePickRightCorrectResult
          : lang(context).tourRulePickRightCorrectDesc;
    case 'PickRightWrong':
      return useResult
          ? lang(context).tourRulePickRightWrongResult
          : lang(context).tourRulePickRightWrongDesc;
    case 'PickRightTimer':
      return useResult
          ? lang(context).tourRulePickRightTimerResult
          : lang(context).tourRulePickRightTimerDesc;
    case 'PickRightWrapUp':
      return lang(context).tourRulePickRightWrapUpDesc;
    case 'CombatWelcome':
      return lang(context).tourRuleCombatWelcomeDesc;
    case 'CombatYourTurn':
      return lang(context).tourRuleCombatYourTurnDesc;
    case 'CombatOpponentTurn':
      return useResult
          ? lang(context).tourRuleCombatOpponentTurnResult
          : lang(context).tourRuleCombatOpponentTurnDesc;
    case 'CombatWin':
      return useResult
          ? lang(context).tourRuleCombatWinResult
          : lang(context).tourRuleCombatWinDesc;
    case 'CombatWrapUp':
      return lang(context).tourRuleCombatWrapUpDesc;
    case 'LocalDuelWelcome':
      return lang(context).tourRuleLocalDuelWelcomeDesc;
    case 'LocalDuelTap':
      return useResult
          ? lang(context).tourRuleLocalDuelTapResult
          : lang(context).tourRuleLocalDuelTapDesc;
    case 'LocalDuelRematch':
      return lang(context).tourRuleLocalDuelRematchDesc;
    case 'LocalDuelWrapUp':
      return lang(context).tourRuleLocalDuelWrapUpDesc;
  }
  return '';
}
