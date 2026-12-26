// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'new_flutter_template';

  @override
  String get instantStart => 'Instant Start';

  @override
  String get welcome => 'Welcome!';

  @override
  String get tagline => 'Test your memory and math skills today!';

  @override
  String get start => 'Start';

  @override
  String get topScore => 'Top score';

  @override
  String get settings => 'Settings';

  @override
  String get about => 'About';

  @override
  String get exit => 'Exit';

  @override
  String version(String version) {
    return 'Version: $version';
  }

  @override
  String get best => 'Best';

  @override
  String get bestCombo => 'Best combo';

  @override
  String get level => 'Level';

  @override
  String get catchIt => 'Catch it!';

  @override
  String get score => 'Score';

  @override
  String get gameOver => 'Game Over';

  @override
  String get answerWas => 'The answer was';

  @override
  String get anonymous => 'Anonymous';

  @override
  String get playAgain => 'Play Again';

  @override
  String get difficultySetting => 'Difficulty Setting';

  @override
  String get paused => 'Paused';

  @override
  String get resume => 'Resume';

  @override
  String get sound => 'Sound';

  @override
  String get settingsMusic => 'Music';

  @override
  String get settingsSectionProfile => 'Profile';

  @override
  String get settingsSectionLook => 'Look';

  @override
  String get settingsSectionSound => 'Sound & touch';

  @override
  String get settingsSectionPlay => 'Play';

  @override
  String get settingsSectionLeaderboard => 'Leaderboard';

  @override
  String get settingsSectionHelp => 'Help';

  @override
  String get settingsLeaderboardRows => 'Leaderboard rows';

  @override
  String get vibrate => 'Vibrate';

  @override
  String get restart => 'Restart';

  @override
  String get mainMenu => 'Main menu';

  @override
  String get difficultySub => 'Choose how hard the numbers get';

  @override
  String get easy => 'Easy';

  @override
  String get medium => 'Medium';

  @override
  String get hard => 'Hard';

  @override
  String get extreme => 'Extreme';

  @override
  String get pickRightDesc => 'Choose the correct answer';

  @override
  String get noScoresYet =>
      'No scores yet — your first round will show up here.';

  @override
  String get lastPlayedLabel => 'Last played';

  @override
  String get selectLevel => 'Select level';

  @override
  String get selectLevelMessage =>
      'Choose the level you want to play. The higher the level, the more difficult it becomes.';

  @override
  String get yourScoreIs => 'Your score currently is';

  @override
  String get theCorrectIs => 'The answer was';

  @override
  String get whichOneIsCorrect => 'Which one is correct?';

  @override
  String get numberOfTopScores => 'Number of top scores';

  @override
  String get onlyShowMyRecorded => 'Show only my scores';

  @override
  String get introductionContent =>
      'NuCatch is a fun and engaging brain game designed to sharpen your memory and improve focus. Challenge yourself to quickly catch numbers in a short time, helping you remember things like OTPs, phone numbers, birthdays, and more. Enjoy the experience and boost your memory skills!';

  @override
  String messageShareIntroWIthUsername(String username, String profileUrl) {
    return 'Join #NuCatch with $username! Explore it now at $profileUrl';
  }

  @override
  String messageShareIntro(String profileUrl) {
    return 'Explore #NuCatch now at $profileUrl';
  }

  @override
  String get messageSharePlayedLeaderSubject => 'Experience with #NuCatch';

  @override
  String messageSharePlayedLeaderSubjectWithUsername(String username) {
    return 'Experience with $username at #NuCatch';
  }

  @override
  String messageSharePlayedLeaderBody(
      String username, num point, String timeCreated) {
    return '$username was got the $point points at $timeCreated. Let\'\'s join #NuCatch with $username!!';
  }

  @override
  String messageSharePlayedLeaderBodyAnonymousBody(
      num point, String timeCreated) {
    return 'A player got $point points at $timeCreated. Join #NuCatch now!!';
  }

  @override
  String get restartGame => 'Restart Game';

  @override
  String get confirmRestart => 'Are you sure you want to restart the game?';

  @override
  String get insertedSuccess => 'Recorded your turn successfully';

  @override
  String get insertedFailed => 'Recorded your turn failed';

  @override
  String get scanQrToViewDetails => 'Scan the QR code to view details';

  @override
  String get difficultyEasyDescription =>
      'Generates a random number with a slightly increased level for simple challenges.';

  @override
  String get difficultyMediumDescription =>
      'Produces a plus/minus calculation expression for moderate difficulty.';

  @override
  String get difficultyHardDescription =>
      'Creates a multiplication/division calculation expression for advanced difficulty.';

  @override
  String get difficultyExtremeDescription =>
      'Randomly selects between generating a complex plus/minus calculation, a higher-level random number, or a multiplication/division calculation for the most challenging experience.';

  @override
  String get pickRightDescription =>
      'Choose the correct equation! Fast-paced selection game with 5-second timer.';

  @override
  String get difficultyEasyTitle => 'Easy Mode';

  @override
  String get difficultyMediumTitle => 'Medium Mode';

  @override
  String get difficultyHardTitle => 'Hard Mode';

  @override
  String get difficultyExtremeTitle => 'Extreme Mode';

  @override
  String get pickRightTitle => 'Pick Right';

  @override
  String get confirmChangeDifficulty =>
      'Your turn will be reset. Are you sure you want to change the difficulty?';

  @override
  String get no_turn_yet => 'No turns yet';

  @override
  String get daily => 'In a day';

  @override
  String get dailyDescription => 'Rankings based on turns recorded today.';

  @override
  String get weekly => 'In a week';

  @override
  String get weeklyDescription =>
      'Rankings based on turns recorded in the past 7 days.';

  @override
  String get allTime => 'All time';

  @override
  String get allTimeDescription => 'Rankings based on all recorded turns.';

  @override
  String tapTimerTooltip(
      int totalSeconds, int halfSeconds, int quarterSeconds) {
    return 'You have $totalSeconds seconds to tap a number. The bar changes color as time runs out: green (more than ${halfSeconds}s), orange ($quarterSeconds-${halfSeconds}s), red (less than ${quarterSeconds}s).';
  }

  @override
  String get selectPlayMode => 'Select Play Mode';

  @override
  String get soloMode => 'Solo Mode';

  @override
  String get soloModeDescription =>
      'Play alone and challenge yourself to beat your high score';

  @override
  String get combatMode => 'Combat Mode';

  @override
  String get combatModeDescription =>
      'Play with another player via Bluetooth connection and take turns';

  @override
  String get createRoom => 'Create Room';

  @override
  String get createRoomDescription =>
      'Host a new game and wait for another player to join';

  @override
  String get joinRoom => 'Join Room';

  @override
  String get joinRoomDescription =>
      'Enter a room code to join an existing game';

  @override
  String get combatLocalDuel => 'Pass & Play';

  @override
  String get combatLocalDuelDescription =>
      'Two players, one device — split the screen and duel side by side';

  @override
  String get localDuelPlayer1 => 'Player 1';

  @override
  String get localDuelPlayer2 => 'Player 2';

  @override
  String get hostRoom => 'Host Room';

  @override
  String get roomCode => 'Room Code';

  @override
  String get shareCodeWithPlayer => 'Share this code with another player';

  @override
  String get enterRoomCode => 'Enter Room Code';

  @override
  String get connect => 'Connect';

  @override
  String get searchingForPlayers => 'Searching for players...';

  @override
  String pairedWith(String playerName) {
    return 'Paired with $playerName!';
  }

  @override
  String get bluetoothPermissionRequired => 'Bluetooth Permission Required';

  @override
  String get bluetoothPermissionMessage =>
      'Combat Mode requires Bluetooth permissions to connect with other players. Please grant Bluetooth permissions in your device settings.';

  @override
  String get bluetoothPermissionPermanentlyDeniedMessage =>
      'Bluetooth permissions were previously denied. To use Combat Mode, you need to enable Bluetooth permissions in your device settings.\n\nPlease go to Settings > NuCatch > Permissions and enable Bluetooth.';

  @override
  String get bluetoothDisabled => 'Bluetooth Disabled';

  @override
  String get bluetoothDisabledMessage =>
      'Combat Mode requires Bluetooth to be enabled. Please enable Bluetooth in your device settings.';

  @override
  String get grantPermission => 'Grant Permission';

  @override
  String get checkAgain => 'Check Again';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get yourTurn => 'Your Turn';

  @override
  String get opponentTurn => 'Opponent\'s Turn';

  @override
  String get waitingForOpponent => 'Waiting for opponent...';

  @override
  String get watchingOpponent => 'Watch your opponent';

  @override
  String get youWin => 'You Win!';

  @override
  String get youLose => 'You Lose!';

  @override
  String get opponentDisconnected => 'Opponent Disconnected';

  @override
  String get opponentRanOutOfLives => 'Opponent ran out of lives';

  @override
  String get opponentGaveUp => 'Your opponent gave up';

  @override
  String get confirmEndCombat =>
      'Are you sure you want to end this game? Your opponent will win.';

  @override
  String get youRanOutOfLives => 'You ran out of lives';

  @override
  String get doYouReadyForRestart => 'Do you ready for restart?';

  @override
  String get notReady => 'Not Ready';

  @override
  String get you => 'You';

  @override
  String get opponent => 'Opponent';

  @override
  String get youWillTakeFirst => 'You will take first turn!';

  @override
  String get opponentWillTakeFirst => 'Opponent will take first turn';

  @override
  String get advertisingRoomWaiting =>
      'Advertising room! Waiting for opponent...';

  @override
  String get opponentJoinedReady =>
      'Opponent joined! Press Ready when you\'re prepared.';

  @override
  String get opponentReady => 'Opponent Ready!';

  @override
  String get bothPlayersReady => 'Both Players Ready!';

  @override
  String get searchingForHosts => 'Searching for hosts...';

  @override
  String connectingToHost(String hostName) {
    return 'Connecting to $hostName...';
  }

  @override
  String get hostReady => 'Host Ready!';

  @override
  String get theHostIsReady => '✅ The host is ready!';

  @override
  String get pressReadyWhenPrepared =>
      'Press Ready when you\'re prepared to start.';

  @override
  String get yourOpponentIsReady => '✅ Your opponent is ready!';

  @override
  String get gameIsStarting => 'Game is starting...';

  @override
  String get waitingForHostToSelectDifficulty =>
      'Waiting for host to select difficulty...';

  @override
  String get failedToInitializeNearby =>
      'Failed to initialize Nearby Connections. Please grant location permissions.';

  @override
  String get nearbyNotInitialized => 'Nearby Connections is not initialized';

  @override
  String failedToStartAdvertising(String error) {
    return 'Failed to start advertising: $error';
  }

  @override
  String failedToSetReady(String error) {
    return 'Failed to set ready: $error';
  }

  @override
  String failedToStartGame(String error) {
    return 'Failed to start game: $error';
  }

  @override
  String get advertisingRoomStatus =>
      'Advertising room...\nWaiting for opponent to discover and connect.';

  @override
  String get opponentConnectedStatus =>
      'Opponent connected!\nPress Ready when both players are ready.';

  @override
  String get bothPlayersReadyStatus => 'Both players ready! Starting game...';

  @override
  String get settingUpDifficulty => 'Setting up game difficulty...';

  @override
  String get advertisingAs => 'Advertising as:';

  @override
  String get connectedViaNearby => 'Connected via Nearby';

  @override
  String get advertising => 'Advertising...';

  @override
  String get selectHostToConnect => 'Select a host to connect';

  @override
  String availableHosts(int count) {
    return 'Available Hosts ($count)';
  }

  @override
  String get tapToConnect => 'Tap to connect';

  @override
  String get noHostsFoundNearby => 'No hosts found nearby';

  @override
  String get makeSureFriendHosting =>
      'Make sure a friend is hosting\nand both devices are close together';

  @override
  String get discovering => 'Discovering...';

  @override
  String get notDiscovering => 'Not discovering';

  @override
  String get distanceWarning =>
      'Make sure devices are within 10 meters distance';

  @override
  String get soundOn => 'Sound on';

  @override
  String get menuTitle => 'Menu';

  @override
  String get returnToMenu => 'Return to Menu';

  @override
  String get readyPlayAgain => 'Ready – Play Again';

  @override
  String get readyLabel => 'Ready';

  @override
  String get waitingLabel => 'Waiting';

  @override
  String get connectedViaBluetooth => 'Connected via Bluetooth';

  @override
  String connectingTo(String name) {
    return 'Connecting to $name...';
  }

  @override
  String get tourButtonLabel => 'Start Tour';

  @override
  String get tourWelcomeTitle => 'Welcome to NuCatch!';

  @override
  String get tourWelcomeDesc =>
      'A quick tour: first the **menu**, then a short **practice game**.\nYou can skip it anytime.';

  @override
  String get tourStartTitle => 'Start';

  @override
  String get tourStartDesc => 'Tap **Start** to choose how you want to play.';

  @override
  String get tourInstantStartTitle => 'Instant Start';

  @override
  String get tourInstantStartDesc =>
      'Jump straight into a **Solo** game at the difficulty you played last.';

  @override
  String get tourSoloTitle => 'Two Ways to Play';

  @override
  String get tourSoloDesc =>
      '**Solo Mode**: play alone and beat your best score.\n**Combat Mode**: challenge a friend nearby over **Bluetooth** — one creates a room, the other joins.';

  @override
  String get tourCombatTitle => 'Combat Mode - Bluetooth Multiplayer';

  @override
  String get tourCombatDesc =>
      '**Combat Mode** lets you battle a friend via **Bluetooth**! **Two players** take turns solving equations - **no WiFi needed**, just stay within **10 meters**. The host plays first initially, but in rematches the loser goes first. You have two ways to start a match:';

  @override
  String get tourCreateRoomTitle => 'Combat Mode → Create Room';

  @override
  String get tourCreateRoomDesc =>
      'First option: **Create Room** makes you the **host**! After granting **Bluetooth permissions**, you\'ll wait for a guest to join your room, then choose the **difficulty level**. As host, you **play first** in the initial match. Or you can join someone else\'s game:';

  @override
  String get tourJoinRoomTitle => 'Combat Mode → Join Room';

  @override
  String get tourJoinRoomDesc =>
      'Second option: **Join Room** makes you the **guest**! After granting permissions, you\'ll **scan** for nearby rooms, select one, and tap **ready**. The host chooses difficulty, and you\'ll **play second** in the initial match. Now let\'s check the other menu features.';

  @override
  String get tourLeaderboardTitle => 'More to Explore';

  @override
  String get tourLeaderboardDesc =>
      '**Top score** shows the rankings.\n**Setting** changes your name, theme, sound and language.\n**About** explains the rules.\nNext up: a short **practice game**!';

  @override
  String get tourSettingsTitle => 'Settings - Customize';

  @override
  String get tourSettingsDesc =>
      'Customize everything here! Change your **username**, select a **theme**, adjust **sound/music**, choose your **language**, and manage **privacy settings**. You can restart this tour anytime from here. One last menu stop: **History & Rules**.';

  @override
  String get tourAboutTitle => 'History & Rules';

  @override
  String get tourAboutDesc =>
      'Read the legend behind the tower and the full rules of the game any time from here. That covers the menu! Tap **Next** to start a short **hands-on practice** — you\'ll try **Regular**, **Pick Right** and **Combat** modes with a guide on screen.';

  @override
  String get tourNext => 'Next';

  @override
  String get tourPrevious => 'Previous';

  @override
  String get tourSkip => 'Skip Tour';

  @override
  String get tourFinish => 'Finish';

  @override
  String get tourPlay => 'Play';

  @override
  String get tourDone => 'Done';

  @override
  String get tourRestartFromSettings => 'Restart Tour';

  @override
  String get tourResetMessage =>
      'Tour has been reset. Return to the main menu to start.';

  @override
  String get tourRuleRegularWelcomeTitle => 'Regular Mode';

  @override
  String get tourRuleRegularWelcomeDesc =>
      'Memorize the number, then type it back before time runs out.\nYou have **3 lives** — lose them all and the game ends.';

  @override
  String get tourRuleRegularLivesTitle => 'Your Lives';

  @override
  String get tourRuleRegularLivesDesc =>
      'You start with **3 lives**. Losing all of them ends the game — so play carefully!';

  @override
  String get tourRuleRegularMemorizeTitle => 'Memorize It';

  @override
  String get tourRuleRegularMemorizeDesc =>
      'Watch closely — the number flashes on screen for just a moment before it hides.';

  @override
  String get tourRuleRegularTypeBackTitle => 'Type It Back';

  @override
  String get tourRuleRegularTypeBackDesc =>
      'Now tap the digit you just saw on the keypad.';

  @override
  String get tourRuleRegularScoringTitle => 'Nice!';

  @override
  String get tourRuleRegularScoringDesc =>
      'Keep answering correctly to earn points.';

  @override
  String get tourRuleRegularScoringResult =>
      'You just earned a point! Every correct answer adds to your score.';

  @override
  String get tourRuleRegularTimerTitle => 'Beat the Clock';

  @override
  String get tourRuleRegularTimerDesc =>
      'Watch the timer bar — if it runs out before you finish typing, you\'ll lose a life.';

  @override
  String get tourRuleRegularTimerResult =>
      'Time\'s up! Running out of time costs you a life, just like a wrong tap.';

  @override
  String get tourRuleRegularResetTitle => 'Need a New One?';

  @override
  String get tourRuleRegularResetDesc =>
      'Tap **Reset** to skip a tricky challenge for a fresh one — but it always costs a life.';

  @override
  String get tourRuleRegularLevelUpTitle => 'Leveling Up';

  @override
  String get tourRuleRegularLevelUpDesc =>
      'Answer enough turns correctly and you\'ll level up.';

  @override
  String get tourRuleRegularLevelUpResult =>
      'Level up! Numbers get a little harder from here.\nFinish a level without losing a life to earn a **bonus life**.';

  @override
  String get tourRuleRegularGameOverTitle => 'Game Over';

  @override
  String get tourRuleRegularGameOverDesc =>
      'With only 1 life left, one more miss ends the game for real. Watch what happens.';

  @override
  String get tourRuleRegularWrapUpTitle => 'That\'s Regular Mode!';

  @override
  String get tourRuleRegularWrapUpDesc =>
      'You\'ve got the basics.\nTap **Play** for a real round — good luck!';

  @override
  String get tourRulePickRightWelcomeTitle => 'Pick Right Mode';

  @override
  String get tourRulePickRightWelcomeDesc =>
      'Here you don\'t type — tap the **right answer**.\nThe other choices are decoys.';

  @override
  String get tourRulePickRightOptionsTitle => 'Choose Wisely';

  @override
  String get tourRulePickRightOptionsDesc =>
      'One of these is correct — the others are decoys.';

  @override
  String get tourRulePickRightCorrectTitle => 'Tap the Right One';

  @override
  String get tourRulePickRightCorrectDesc =>
      'Tap the button you think is correct.';

  @override
  String get tourRulePickRightCorrectResult => 'Correct! You earned a point.';

  @override
  String get tourRulePickRightWrongTitle => 'Oops!';

  @override
  String get tourRulePickRightWrongDesc =>
      'This time, try tapping a different button.';

  @override
  String get tourRulePickRightWrongResult =>
      'Wrong pick — the correct answer is highlighted, and you lose a life.';

  @override
  String get tourRulePickRightTimerTitle => 'This Timer\'s Faster';

  @override
  String get tourRulePickRightTimerDesc =>
      'Pick Right mode\'s timer runs out quickly. Watch what happens if you\'re too slow.';

  @override
  String get tourRulePickRightTimerResult =>
      'Time\'s up again — with no lives left, that\'s Game Over.';

  @override
  String get tourRulePickRightWrapUpTitle => 'That\'s Pick Right!';

  @override
  String get tourRulePickRightWrapUpDesc =>
      'Tap **Play** for a real Pick Right round — good luck!';

  @override
  String get tourRuleCombatWelcomeTitle => 'Welcome to Combat';

  @override
  String get tourRuleCombatWelcomeDesc =>
      'You and an opponent take turns.\nThis badge shows **whose turn** it is — as host, you go first.';

  @override
  String get tourRuleCombatTurnOrderTitle => 'Whose Turn Is It?';

  @override
  String get tourRuleCombatTurnOrderDesc =>
      'This badge shows whose turn it is. As host, you go first.';

  @override
  String get tourRuleCombatYourTurnTitle => 'Your Turn';

  @override
  String get tourRuleCombatYourTurnDesc =>
      'Tap the digit shown to complete your turn.';

  @override
  String get tourRuleCombatOpponentTurnTitle => 'Opponent\'s Turn';

  @override
  String get tourRuleCombatOpponentTurnDesc =>
      'Now watch — your opponent takes their turn.';

  @override
  String get tourRuleCombatOpponentTurnResult =>
      'Your opponent answered correctly! The turn comes right back to you.';

  @override
  String get tourRuleCombatOpponentLifeLostTitle => 'A Life Lost';

  @override
  String get tourRuleCombatOpponentLifeLostDesc =>
      'Watch what happens when your opponent misses a tap.';

  @override
  String get tourRuleCombatOpponentLifeLostResult =>
      'Your opponent lost a life — you\'ll see their life count drop, just like yours would.';

  @override
  String get tourRuleCombatTimerTitle => 'Everyone Has a Timer';

  @override
  String get tourRuleCombatTimerDesc =>
      'Your timer works the same way here — miss it and you lose a life too.';

  @override
  String get tourRuleCombatTimerResult =>
      'Time\'s up! Losing a life in Combat works just like Solo mode.';

  @override
  String get tourRuleCombatWinTitle => 'Victory!';

  @override
  String get tourRuleCombatWinDesc =>
      'Watch what happens when your opponent runs out of lives.';

  @override
  String get tourRuleCombatWinResult =>
      'You win! Running your opponent out of lives ends the match in your favor.';

  @override
  String get tourRuleCombatWrapUpTitle => 'That\'s Combat!';

  @override
  String get tourRuleCombatWrapUpDesc =>
      'To duel for real, one of you taps **Create Room** and the other **Join Room**. Good luck out there!';

  @override
  String get tourRuleLocalDuelWelcomeTitle => 'Pass & Play, Same Device';

  @override
  String get tourRuleLocalDuelWelcomeDesc =>
      'No second phone needed — you and a friend share this one screen, each with your own keypad and scoreboard.';

  @override
  String get tourRuleLocalDuelTapTitle => 'Your Turn, Your Side';

  @override
  String get tourRuleLocalDuelTapDesc =>
      'Tap your target on your own keypad, just like Combat — your opponent\'s half stays untouched.';

  @override
  String get tourRuleLocalDuelTapResult =>
      'Correct! Your score ticks up on your own half of the screen.';

  @override
  String get tourRuleLocalDuelRematchTitle => 'Ready for Round Two?';

  @override
  String get tourRuleLocalDuelRematchDesc =>
      'When a match ends, each player sees their own result. Tap \"Ready\" when you want a rematch — the next match starts once you\'re both ready.';

  @override
  String get tourRuleLocalDuelWrapUpTitle => 'That\'s Pass & Play!';

  @override
  String get tourRuleLocalDuelWrapUpDesc =>
      'Grab a friend and share the screen. Good luck out there!';

  @override
  String get menuGreeting => 'Test your memory and math skills today!';

  @override
  String get accountSectionTitle => 'Account';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle =>
      'Keep your scores and rank safe — sign in to carry them to a new device.';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get signInWithApple => 'Continue with Apple';

  @override
  String get signOut => 'Sign out';

  @override
  String signedInAs(String account) {
    return 'Signed in as $account';
  }

  @override
  String get playingAsGuest => 'Playing as guest';

  @override
  String get signInAction => 'Sign in';

  @override
  String get linkSuccessMessage =>
      'Signed in. Your scores are now saved to your account.';

  @override
  String get linkConflictTitle => 'Account already in use';

  @override
  String get linkConflictMessage =>
      'This account already exists. Switching to it will leave your current guest scores behind.';

  @override
  String get linkConflictSwitch => 'Switch account';

  @override
  String get authError => 'Sign-in failed. Please try again.';

  @override
  String get authErrorCancelled => 'Sign-in cancelled.';

  @override
  String get authErrorNetwork =>
      'No connection. Check your network and try again.';

  @override
  String get authErrorCredentialRejected =>
      'Sign-in was rejected. Please try again.';

  @override
  String get authErrorProviderDisabled =>
      'This sign-in method is not available right now.';

  @override
  String get authErrorAppleUnavailable =>
      'Sign in with Apple is not available on this device.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get authErrorAlreadyLinked => 'This account is already linked.';

  @override
  String get authErrorAccountDisabled => 'This account has been disabled.';

  @override
  String get authErrorAccountExistsDifferentCredential =>
      'That email is already used by another sign-in method.';

  @override
  String get authErrorLinkConflict =>
      'This account already belongs to someone else.';

  @override
  String get opponentPausedTitle => 'Opponent paused';

  @override
  String get opponentPausedBody =>
      'They folded or closed their phone. The round resumes when they\'re back.';

  @override
  String get opponentAwayTooLongBody =>
      'They\'ve been away for over a minute. Claim the win, or keep waiting.';

  @override
  String get claimWin => 'Claim win';

  @override
  String get opponentWasAway => 'Opponent was away too long';

  @override
  String get youWereAway => 'You were away too long';

  @override
  String get tourChapterRegular => 'Regular';

  @override
  String get tourRuleRegularTypeBackResult => 'Correct — that\'s a **point**!';

  @override
  String get name => 'Name';

  @override
  String get fontSize => 'Font size';

  @override
  String get theme => 'Theme';

  @override
  String get themeTealGlow => 'Teal Glow';

  @override
  String get themeNeonArcade => 'Neon Arcade';

  @override
  String get themeClayToy => 'Clay Toy';

  @override
  String get themeCosmic => 'Cosmic';

  @override
  String get themeRetroPixel => 'Retro Pixel';

  @override
  String get themeBoldSwiss => 'Bold Swiss';

  @override
  String get themeDoodleNotebook => 'Doodle Notebook';

  @override
  String get themeHoloHud => 'Holo HUD';

  @override
  String get volume => 'Volume';

  @override
  String get language => 'Language';

  @override
  String get thankYou => 'Thank you for playing';

  @override
  String get authorName => 'Author';

  @override
  String get appUpdates => 'App Updates';

  @override
  String get checkForUpdates => 'Check for Updates';

  @override
  String get tapToCheckUpdates =>
      'Tap the button below to check for app updates.';

  @override
  String get checkingForUpdates => 'Checking for updates...';

  @override
  String get usingLatestVersion => 'You\'re using the latest version!';

  @override
  String newVersionAvailable(String version, String forceMessage) {
    return 'New version $version is available! $forceMessage';
  }

  @override
  String get thisUpdateRequired => 'This update is required.';

  @override
  String unableToCheckUpdates(String error) {
    return 'Unable to check for updates. $error';
  }

  @override
  String get tryAgainLater => 'Please try again later.';

  @override
  String get updatePostponed => 'Update available but postponed.';

  @override
  String get connectWithUs => 'Connect with us';

  @override
  String get share => 'Share';

  @override
  String get comboWordNotBad => 'Not Bad';

  @override
  String get comboWordGood => 'Good';

  @override
  String get comboWordGreat => 'Great';

  @override
  String get comboWordPerfect => 'Perfect';

  @override
  String get comboWordUnreal => 'Unreal';

  @override
  String levelUpLabel(int level) {
    return 'Level $level';
  }

  @override
  String get levelUpDigitHint => '+1 digit';

  @override
  String bestRunLabel(int score) {
    final intl.NumberFormat scoreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String scoreString = scoreNumberFormat.format(score);

    return 'Best $scoreString';
  }

  @override
  String bestRunAhead(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '+$pointsString';
  }

  @override
  String get newBestLabel => 'New best';

  @override
  String bestRunSemantics(int score, int percent) {
    final intl.NumberFormat scoreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String scoreString = scoreNumberFormat.format(score);

    return 'Best $scoreString, $percent percent';
  }

  @override
  String bestRunAheadSemantics(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'Ahead of your best by $pointsString';
  }

  @override
  String get themeChristmasNewYear => 'Christmas & New Year';

  @override
  String get themeLunarNewYear => 'Lunar New Year';

  @override
  String get themeGalleryTitle => 'Themes';

  @override
  String get themeGallerySeasonal => 'Seasonal';

  @override
  String get themeStatusInSeason => 'In season';

  @override
  String get themeApply => 'Apply';

  @override
  String get themeGalleryBack => 'Back';

  @override
  String themeSeasonBanner(String season, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$season is on until $dateString. Pick any look you like; your choice stays until the next season.';
  }

  @override
  String themeCardSelected(String theme) {
    return '$theme theme, selected';
  }

  @override
  String themeCardNotSelected(String theme) {
    return '$theme theme, not selected';
  }

  @override
  String get reduceMotion => 'Reduce motion';

  @override
  String get reduceMotionHint => 'Calmer bursts, backgrounds and transitions';

  @override
  String get keypadLayout => 'Keypad';

  @override
  String get keypadLayoutPhone => 'Phone (1-2-3)';

  @override
  String get keypadLayoutCalculator => 'Calculator (7-8-9)';

  @override
  String get keypadSwapKeys => 'Swap shuffle & pause';

  @override
  String get stepNudgeReady => 'Ready for this';

  @override
  String get stepNudgeWarmUp => 'Warm up here';

  @override
  String get progressTitle => 'Your progress';

  @override
  String progressNeedRuns(String count, String mode) {
    return 'Play $count rounds at $mode and your trend will show up here.';
  }

  @override
  String progressAverage(String avg) {
    return 'Average of your last 5: $avg';
  }

  @override
  String progressAverageUp(String avg, String delta) {
    return 'Average of your last 5: $avg (up $delta from the 5 before)';
  }

  @override
  String progressAverageDown(String avg, String delta) {
    return 'Average of your last 5: $avg (down $delta from the 5 before)';
  }

  @override
  String get handicapTitle => 'Handicap';

  @override
  String get handicapNone => 'None';

  @override
  String handicapSeconds(String seconds) {
    return '+$seconds s';
  }

  @override
  String get sprintTitle => 'Sprint · 60 s';

  @override
  String get sprintDescription => 'How many can you solve in one minute?';

  @override
  String sprintBestLine(String n) {
    return 'Best: $n';
  }

  @override
  String get sprintTimeLabel => 'Time';

  @override
  String get reactNice => 'Nice!';

  @override
  String get reactWow => 'Wow';

  @override
  String get reactClose => 'Close one';

  @override
  String get reactGg => 'GG';

  @override
  String get reactOpen => 'React';

  @override
  String get reactMute => 'Mute reactions';

  @override
  String get reactUnmute => 'Show reactions';

  @override
  String get missKeepGoing => 'Not that one — keep going';

  @override
  String missSoCloseAnswer(String answer) {
    return 'So close! It was $answer';
  }

  @override
  String missAnswerWas(String answer) {
    return 'The answer was $answer';
  }

  @override
  String get colourSafe => 'Colour-blind friendly colours';

  @override
  String get colourSafeHint => 'Blue for correct, orange for wrong';

  @override
  String get feedbackCorrect => 'Correct';

  @override
  String get feedbackWrong => 'Wrong';

  @override
  String get pacePaceLabel => 'Pace';

  @override
  String pacePerAnswer(String s) {
    return '$s s / answer';
  }

  @override
  String pacePerPick(String s) {
    return '$s s / pick';
  }

  @override
  String paceFaster(String s) {
    return '$s s faster than your usual';
  }

  @override
  String paceSlower(String s) {
    return '$s s slower than your usual';
  }

  @override
  String get paceAboutUsual => 'About your usual';

  @override
  String paceNeedMore(int n, String difficulty) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Play $n more rounds of $difficulty to see your usual',
      one: 'Play 1 more round of $difficulty to see your usual',
    );
    return '$_temp0';
  }

  @override
  String difficultyCardEasy(int seconds) {
    return 'Type the number · ${seconds}s a turn';
  }

  @override
  String difficultyCardMedium(int seconds) {
    return 'Plus & minus · ${seconds}s';
  }

  @override
  String difficultyCardHard(int seconds) {
    return 'Times & divide · ${seconds}s';
  }

  @override
  String difficultyCardExtreme(int seconds) {
    return 'A mix of everything · ${seconds}s';
  }

  @override
  String get playARound => 'Play a round';

  @override
  String continueWith(String mode) {
    return 'Continue · $mode';
  }

  @override
  String get connectionHelpPermissionMessage =>
      'NuCatch needs Bluetooth permission to find nearby players.';

  @override
  String get connectionHelpCouldNotConnectMessage =>
      'We couldn\'t connect. Check that Bluetooth is on, then try again.';

  @override
  String get connectionHelpOpenSettings => 'Open Settings';

  @override
  String get connectionHelpTryAgain => 'Try again';

  @override
  String get connectionHelpPlayPassAndPlay => 'Play Pass & Play instead';

  @override
  String get combatHostWaitingHint =>
      'Ask a friend to open Combat > Join on a phone nearby.';

  @override
  String get breatherNudgeLine => 'Nice session! Maybe stretch for a minute?';

  @override
  String get breatherTakeBreak => 'Take a break';

  @override
  String get smallWinFirstRun => 'Your first run is done. Nice start!';

  @override
  String get smallWinFirstMedium => 'First Medium run. Stepping up!';

  @override
  String get smallWinFirstHard => 'First Hard run. Bold move!';

  @override
  String get smallWinFirstExtreme => 'First Extreme run. Impressive!';

  @override
  String get smallWinFirstSprint => 'First Sprint finished. Quick hands!';

  @override
  String get smallWinFirstCombo => 'First 5 in a row. Great rhythm!';

  @override
  String get hintLampLabel => 'Show the first digit (half points)';

  @override
  String get hintLampUsedLabel => 'Hint used for this number';

  @override
  String get playerBadgeRowTitle => 'Player badge';

  @override
  String get playerBadgeRowNotSet => 'Not set';

  @override
  String get playerBadgeEditorTitle =>
      'Pick a nickname and a symbol. They stay on this device.';

  @override
  String get playerBadgeNameHint => 'Nickname';

  @override
  String get playerBadgeSave => 'Save';

  @override
  String get playerBadgeClear => 'Clear';

  @override
  String playerBadgeGlyphLabel(int number) {
    return 'Symbol $number';
  }

  @override
  String get forfeitTapAgain => 'Tap again to forfeit';

  @override
  String get leaveTapAgain => 'Tap again to leave';

  @override
  String gameOverScoreWithLevel(int level) {
    return 'Score · Level $level';
  }

  @override
  String numberRingSemantics(String value) {
    return 'Number $value';
  }

  @override
  String get keyShuffleSemantics => 'Shuffle';

  @override
  String get keyBackToMenuSemantics => 'Back to menu';

  @override
  String get keyPauseSemantics => 'Pause';

  @override
  String get keySubmitSemantics => 'Submit';

  @override
  String get keypadSemantics => 'Keypad';

  @override
  String get keypadLeftSemantics => 'Keypad left';

  @override
  String get keypadRightSemantics => 'Keypad right';

  @override
  String get levelProgressSemantics => 'Level progress';

  @override
  String livesCountSemantics(int current, int total) {
    return '$current of $total lives';
  }

  @override
  String starsCountSemantics(int current, int total) {
    return '$current of $total stars';
  }

  @override
  String seriesScore(int wins, int losses) {
    return 'Series $wins – $losses';
  }
}
