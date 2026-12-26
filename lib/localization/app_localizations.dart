import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_th.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('ja'),
    Locale('th'),
    Locale('vi'),
    Locale('zh')
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'new_flutter_template'**
  String get appTitle;

  /// Instant start button label for quick game start
  ///
  /// In en, this message translates to:
  /// **'Instant Start'**
  String get instantStart;

  /// Home screen hero greeting
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcome;

  /// Home screen hero subtitle, under the welcome greeting
  ///
  /// In en, this message translates to:
  /// **'Test your memory and math skills today!'**
  String get tagline;

  /// Home screen menu button: go choose a play mode
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// Home screen menu button: open the leaderboard
  ///
  /// In en, this message translates to:
  /// **'Top score'**
  String get topScore;

  /// Home screen menu button: open app settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Home screen menu button: open the about screen
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// Home screen menu button: quit the app
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// Home screen footer version caption
  ///
  /// In en, this message translates to:
  /// **'Version: {version}'**
  String version(String version);

  /// Home screen chip label: the player's best score
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get best;

  /// Game Over screen label for the player's longest combo streak this game, paired with a 'xN' value chip (e.g. 'Best combo  x7').
  ///
  /// In en, this message translates to:
  /// **'Best combo'**
  String get bestCombo;

  /// Home screen chip label: the player's current level
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// Gameplay screen cue text, shown below the number ring
  ///
  /// In en, this message translates to:
  /// **'Catch it!'**
  String get catchIt;

  /// Gameplay screen HUD label for the player's current score
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// Game Over screen hero title
  ///
  /// In en, this message translates to:
  /// **'Game Over'**
  String get gameOver;

  /// Game Over screen: label before the correct answer
  ///
  /// In en, this message translates to:
  /// **'The answer was'**
  String get answerWas;

  /// Game Over screen: fallback player name when none is set
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get anonymous;

  /// Game Over screen: primary button that restarts the same mode/difficulty
  ///
  /// In en, this message translates to:
  /// **'Play Again'**
  String get playAgain;

  /// Game Over screen: link button that opens difficulty selection
  ///
  /// In en, this message translates to:
  /// **'Difficulty Setting'**
  String get difficultySetting;

  /// Title of the Gameplay screen's pause dialog
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// Pause dialog: primary button that resumes the game
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// Pause dialog: sound toggle label
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// Settings: background music on/off toggle label (sound effects are not affected)
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get settingsMusic;

  /// Settings: section caption above Name / Player badge / Account
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsSectionProfile;

  /// Settings: section caption above Theme / Font size / Language
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get settingsSectionLook;

  /// Settings: section caption above Volume / Music / Vibrate
  ///
  /// In en, this message translates to:
  /// **'Sound & touch'**
  String get settingsSectionSound;

  /// Settings: section caption above the keypad, reduce-motion and colour-safe rows
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get settingsSectionPlay;

  /// Settings: section caption above the leaderboard rows slider and Only show my records
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get settingsSectionLeaderboard;

  /// Settings: section caption above Restart tour
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsSectionHelp;

  /// Settings: label of the slider that sets how many leaderboard rows are loaded (20-100)
  ///
  /// In en, this message translates to:
  /// **'Leaderboard rows'**
  String get settingsLeaderboardRows;

  /// Pause dialog: vibration toggle label
  ///
  /// In en, this message translates to:
  /// **'Vibrate'**
  String get vibrate;

  /// Pause dialog: button that restarts the current game
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// Pause dialog: button that returns to the main menu
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get mainMenu;

  /// Difficulty screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose how hard the numbers get'**
  String get difficultySub;

  /// Difficulty screen: short Easy card title (distinct from difficultyEasyTitle's "Easy Mode")
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// Difficulty screen: short Medium card title (distinct from difficultyMediumTitle's "Medium Mode")
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// Difficulty screen: short Hard card title (distinct from difficultyHardTitle's "Hard Mode")
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// Difficulty screen: short Extreme card title (distinct from difficultyExtremeTitle's "Extreme Mode")
  ///
  /// In en, this message translates to:
  /// **'Extreme'**
  String get extreme;

  /// Difficulty screen: short description on the Pick Right card
  ///
  /// In en, this message translates to:
  /// **'Choose the correct answer'**
  String get pickRightDesc;

  /// Top score screen: empty state when there are no recorded turns
  ///
  /// In en, this message translates to:
  /// **'No scores yet — your first round will show up here.'**
  String get noScoresYet;

  /// Badge shown on the difficulty the player used most recently (smart default)
  ///
  /// In en, this message translates to:
  /// **'Last played'**
  String get lastPlayedLabel;

  /// Prompt for user to select the game level
  ///
  /// In en, this message translates to:
  /// **'Select level'**
  String get selectLevel;

  /// Message guiding the user to select a level
  ///
  /// In en, this message translates to:
  /// **'Choose the level you want to play. The higher the level, the more difficult it becomes.'**
  String get selectLevelMessage;

  /// Thông báo điểm số của người chơi
  ///
  /// In en, this message translates to:
  /// **'Your score currently is'**
  String get yourScoreIs;

  /// Message indicating the correct answer
  ///
  /// In en, this message translates to:
  /// **'The answer was'**
  String get theCorrectIs;

  /// Prompt in Pick Right mode asking user to choose correct equation
  ///
  /// In en, this message translates to:
  /// **'Which one is correct?'**
  String get whichOneIsCorrect;

  /// Label for number of top scores setting
  ///
  /// In en, this message translates to:
  /// **'Number of top scores'**
  String get numberOfTopScores;

  /// Label for filter to show only user's own recorded scores
  ///
  /// In en, this message translates to:
  /// **'Show only my scores'**
  String get onlyShowMyRecorded;

  /// Introduction content for the application
  ///
  /// In en, this message translates to:
  /// **'NuCatch is a fun and engaging brain game designed to sharpen your memory and improve focus. Challenge yourself to quickly catch numbers in a short time, helping you remember things like OTPs, phone numbers, birthdays, and more. Enjoy the experience and boost your memory skills!'**
  String get introductionContent;

  /// Message for sharing the app with username and profile URL
  ///
  /// In en, this message translates to:
  /// **'Join #NuCatch with {username}! Explore it now at {profileUrl}'**
  String messageShareIntroWIthUsername(String username, String profileUrl);

  /// Message for sharing the app with profile URL
  ///
  /// In en, this message translates to:
  /// **'Explore #NuCatch now at {profileUrl}'**
  String messageShareIntro(String profileUrl);

  /// Subject of the message for sharing the score
  ///
  /// In en, this message translates to:
  /// **'Experience with #NuCatch'**
  String get messageSharePlayedLeaderSubject;

  /// Subject of the message for sharing the score with username
  ///
  /// In en, this message translates to:
  /// **'Experience with {username} at #NuCatch'**
  String messageSharePlayedLeaderSubjectWithUsername(String username);

  /// Message for sharing the score of a player
  ///
  /// In en, this message translates to:
  /// **'{username} was got the {point} points at {timeCreated}. Let\'\'s join #NuCatch with {username}!!'**
  String messageSharePlayedLeaderBody(
      String username, num point, String timeCreated);

  /// Message for sharing the score when username is not available
  ///
  /// In en, this message translates to:
  /// **'A player got {point} points at {timeCreated}. Join #NuCatch now!!'**
  String messageSharePlayedLeaderBodyAnonymousBody(
      num point, String timeCreated);

  /// Title for restart game dialog
  ///
  /// In en, this message translates to:
  /// **'Restart Game'**
  String get restartGame;

  /// Confirmation message when restarting the game
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to restart the game?'**
  String get confirmRestart;

  /// Notification when data is added successfully
  ///
  /// In en, this message translates to:
  /// **'Recorded your turn successfully'**
  String get insertedSuccess;

  /// Notification when data addition fails
  ///
  /// In en, this message translates to:
  /// **'Recorded your turn failed'**
  String get insertedFailed;

  /// Instruction to scan QR code for details
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code to view details'**
  String get scanQrToViewDetails;

  /// Description for easy difficulty level logic
  ///
  /// In en, this message translates to:
  /// **'Generates a random number with a slightly increased level for simple challenges.'**
  String get difficultyEasyDescription;

  /// Description for medium difficulty level logic
  ///
  /// In en, this message translates to:
  /// **'Produces a plus/minus calculation expression for moderate difficulty.'**
  String get difficultyMediumDescription;

  /// Description for hard difficulty level logic
  ///
  /// In en, this message translates to:
  /// **'Creates a multiplication/division calculation expression for advanced difficulty.'**
  String get difficultyHardDescription;

  /// Description for extreme difficulty level logic
  ///
  /// In en, this message translates to:
  /// **'Randomly selects between generating a complex plus/minus calculation, a higher-level random number, or a multiplication/division calculation for the most challenging experience.'**
  String get difficultyExtremeDescription;

  /// Description for pick right difficulty mode
  ///
  /// In en, this message translates to:
  /// **'Choose the correct equation! Fast-paced selection game with 5-second timer.'**
  String get pickRightDescription;

  /// Title for easy difficulty mode
  ///
  /// In en, this message translates to:
  /// **'Easy Mode'**
  String get difficultyEasyTitle;

  /// Title for medium difficulty mode
  ///
  /// In en, this message translates to:
  /// **'Medium Mode'**
  String get difficultyMediumTitle;

  /// Title for hard difficulty mode
  ///
  /// In en, this message translates to:
  /// **'Hard Mode'**
  String get difficultyHardTitle;

  /// Title for extreme difficulty mode
  ///
  /// In en, this message translates to:
  /// **'Extreme Mode'**
  String get difficultyExtremeTitle;

  /// Title for pick right difficulty mode
  ///
  /// In en, this message translates to:
  /// **'Pick Right'**
  String get pickRightTitle;

  /// Warning when the user changes the difficulty
  ///
  /// In en, this message translates to:
  /// **'Your turn will be reset. Are you sure you want to change the difficulty?'**
  String get confirmChangeDifficulty;

  /// Notification when there are no turns yet
  ///
  /// In en, this message translates to:
  /// **'No turns yet'**
  String get no_turn_yet;

  /// Daily leaderboard
  ///
  /// In en, this message translates to:
  /// **'In a day'**
  String get daily;

  /// Description for daily leaderboard
  ///
  /// In en, this message translates to:
  /// **'Rankings based on turns recorded today.'**
  String get dailyDescription;

  /// Weekly leaderboard
  ///
  /// In en, this message translates to:
  /// **'In a week'**
  String get weekly;

  /// Description for weekly leaderboard
  ///
  /// In en, this message translates to:
  /// **'Rankings based on turns recorded in the past 7 days.'**
  String get weeklyDescription;

  /// All-time leaderboard
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get allTime;

  /// Description for all-time leaderboard
  ///
  /// In en, this message translates to:
  /// **'Rankings based on all recorded turns.'**
  String get allTimeDescription;

  /// Tooltip explaining the tap timer progress bar
  ///
  /// In en, this message translates to:
  /// **'You have {totalSeconds} seconds to tap a number. The bar changes color as time runs out: green (more than {halfSeconds}s), orange ({quarterSeconds}-{halfSeconds}s), red (less than {quarterSeconds}s).'**
  String tapTimerTooltip(int totalSeconds, int halfSeconds, int quarterSeconds);

  /// Title for play mode selection screen
  ///
  /// In en, this message translates to:
  /// **'Select Play Mode'**
  String get selectPlayMode;

  /// Title for solo play mode
  ///
  /// In en, this message translates to:
  /// **'Solo Mode'**
  String get soloMode;

  /// Description for solo play mode
  ///
  /// In en, this message translates to:
  /// **'Play alone and challenge yourself to beat your high score'**
  String get soloModeDescription;

  /// Title for combat/multiplayer play mode
  ///
  /// In en, this message translates to:
  /// **'Combat Mode'**
  String get combatMode;

  /// Description for combat play mode
  ///
  /// In en, this message translates to:
  /// **'Play with another player via Bluetooth connection and take turns'**
  String get combatModeDescription;

  /// Button to create a new game room
  ///
  /// In en, this message translates to:
  /// **'Create Room'**
  String get createRoom;

  /// Description for create room option
  ///
  /// In en, this message translates to:
  /// **'Host a new game and wait for another player to join'**
  String get createRoomDescription;

  /// Button to join an existing game room
  ///
  /// In en, this message translates to:
  /// **'Join Room'**
  String get joinRoom;

  /// Description for join room option
  ///
  /// In en, this message translates to:
  /// **'Enter a room code to join an existing game'**
  String get joinRoomDescription;

  /// Button for same-device split-screen Combat duel (tablet landscape only)
  ///
  /// In en, this message translates to:
  /// **'Pass & Play'**
  String get combatLocalDuel;

  /// Description for the same-device split-screen Combat duel option
  ///
  /// In en, this message translates to:
  /// **'Two players, one device — split the screen and duel side by side'**
  String get combatLocalDuelDescription;

  /// Label for the first player's panel in same-device Pass & Play Combat duel
  ///
  /// In en, this message translates to:
  /// **'Player 1'**
  String get localDuelPlayer1;

  /// Label for the second player's panel in same-device Pass & Play Combat duel
  ///
  /// In en, this message translates to:
  /// **'Player 2'**
  String get localDuelPlayer2;

  /// Title for host room screen
  ///
  /// In en, this message translates to:
  /// **'Host Room'**
  String get hostRoom;

  /// Label for room code
  ///
  /// In en, this message translates to:
  /// **'Room Code'**
  String get roomCode;

  /// Instruction to share room code
  ///
  /// In en, this message translates to:
  /// **'Share this code with another player'**
  String get shareCodeWithPlayer;

  /// Label for entering room code
  ///
  /// In en, this message translates to:
  /// **'Enter Room Code'**
  String get enterRoomCode;

  /// Button to connect to a room
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// Status message while searching for players
  ///
  /// In en, this message translates to:
  /// **'Searching for players...'**
  String get searchingForPlayers;

  /// Message when successfully paired with another player
  ///
  /// In en, this message translates to:
  /// **'Paired with {playerName}!'**
  String pairedWith(String playerName);

  /// Title for Bluetooth permission dialog
  ///
  /// In en, this message translates to:
  /// **'Bluetooth Permission Required'**
  String get bluetoothPermissionRequired;

  /// Message explaining why Bluetooth permission is needed
  ///
  /// In en, this message translates to:
  /// **'Combat Mode requires Bluetooth permissions to connect with other players. Please grant Bluetooth permissions in your device settings.'**
  String get bluetoothPermissionMessage;

  /// Message when Bluetooth permission is permanently denied
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permissions were previously denied. To use Combat Mode, you need to enable Bluetooth permissions in your device settings.\n\nPlease go to Settings > NuCatch > Permissions and enable Bluetooth.'**
  String get bluetoothPermissionPermanentlyDeniedMessage;

  /// Title for Bluetooth disabled dialog
  ///
  /// In en, this message translates to:
  /// **'Bluetooth Disabled'**
  String get bluetoothDisabled;

  /// Message when Bluetooth is disabled
  ///
  /// In en, this message translates to:
  /// **'Combat Mode requires Bluetooth to be enabled. Please enable Bluetooth in your device settings.'**
  String get bluetoothDisabledMessage;

  /// Button to grant permission
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get grantPermission;

  /// Button to check again
  ///
  /// In en, this message translates to:
  /// **'Check Again'**
  String get checkAgain;

  /// Button to open app settings
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// Indicates it's the player's turn in combat mode
  ///
  /// In en, this message translates to:
  /// **'Your Turn'**
  String get yourTurn;

  /// Indicates it's the opponent's turn in combat mode
  ///
  /// In en, this message translates to:
  /// **'Opponent\'s Turn'**
  String get opponentTurn;

  /// Status message while waiting for opponent's move
  ///
  /// In en, this message translates to:
  /// **'Waiting for opponent...'**
  String get waitingForOpponent;

  /// Instruction to watch opponent's moves
  ///
  /// In en, this message translates to:
  /// **'Watch your opponent'**
  String get watchingOpponent;

  /// Victory message in combat mode
  ///
  /// In en, this message translates to:
  /// **'You Win!'**
  String get youWin;

  /// Defeat message in combat mode
  ///
  /// In en, this message translates to:
  /// **'You Lose!'**
  String get youLose;

  /// Message when opponent disconnects
  ///
  /// In en, this message translates to:
  /// **'Opponent Disconnected'**
  String get opponentDisconnected;

  /// Reason for winning when opponent loses all lives
  ///
  /// In en, this message translates to:
  /// **'Opponent ran out of lives'**
  String get opponentRanOutOfLives;

  /// Reason for winning when opponent gives up
  ///
  /// In en, this message translates to:
  /// **'Your opponent gave up'**
  String get opponentGaveUp;

  /// Confirmation message for ending combat game
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to end this game? Your opponent will win.'**
  String get confirmEndCombat;

  /// Reason for losing when player loses all lives
  ///
  /// In en, this message translates to:
  /// **'You ran out of lives'**
  String get youRanOutOfLives;

  /// Question asking if player is ready to restart the match
  ///
  /// In en, this message translates to:
  /// **'Do you ready for restart?'**
  String get doYouReadyForRestart;

  /// Button label when player is ready and wants to cancel
  ///
  /// In en, this message translates to:
  /// **'Not Ready'**
  String get notReady;

  /// Label for current player
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// Label for opponent player
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get opponent;

  /// Notice shown during countdown when player will go first
  ///
  /// In en, this message translates to:
  /// **'You will take first turn!'**
  String get youWillTakeFirst;

  /// Notice shown during countdown when opponent will go first
  ///
  /// In en, this message translates to:
  /// **'Opponent will take first turn'**
  String get opponentWillTakeFirst;

  /// Snackbar message when host starts advertising the room
  ///
  /// In en, this message translates to:
  /// **'Advertising room! Waiting for opponent...'**
  String get advertisingRoomWaiting;

  /// Snackbar message when opponent joins the room
  ///
  /// In en, this message translates to:
  /// **'Opponent joined! Press Ready when you\'re prepared.'**
  String get opponentJoinedReady;

  /// Dialog title when opponent is ready
  ///
  /// In en, this message translates to:
  /// **'Opponent Ready!'**
  String get opponentReady;

  /// Dialog title when both players are ready
  ///
  /// In en, this message translates to:
  /// **'Both Players Ready!'**
  String get bothPlayersReady;

  /// Snackbar message when searching for hosts
  ///
  /// In en, this message translates to:
  /// **'Searching for hosts...'**
  String get searchingForHosts;

  /// Snackbar message when connecting to a host
  ///
  /// In en, this message translates to:
  /// **'Connecting to {hostName}...'**
  String connectingToHost(String hostName);

  /// Dialog title when host is ready
  ///
  /// In en, this message translates to:
  /// **'Host Ready!'**
  String get hostReady;

  /// Message in dialog when host is ready
  ///
  /// In en, this message translates to:
  /// **'✅ The host is ready!'**
  String get theHostIsReady;

  /// Instruction to press ready button
  ///
  /// In en, this message translates to:
  /// **'Press Ready when you\'re prepared to start.'**
  String get pressReadyWhenPrepared;

  /// Message in dialog when opponent is ready
  ///
  /// In en, this message translates to:
  /// **'✅ Your opponent is ready!'**
  String get yourOpponentIsReady;

  /// Message when game is about to start
  ///
  /// In en, this message translates to:
  /// **'Game is starting...'**
  String get gameIsStarting;

  /// Message when waiting for host to choose difficulty
  ///
  /// In en, this message translates to:
  /// **'Waiting for host to select difficulty...'**
  String get waitingForHostToSelectDifficulty;

  /// Error message when Nearby Connections fails to initialize
  ///
  /// In en, this message translates to:
  /// **'Failed to initialize Nearby Connections. Please grant location permissions.'**
  String get failedToInitializeNearby;

  /// Error message when trying to use Nearby before initialization
  ///
  /// In en, this message translates to:
  /// **'Nearby Connections is not initialized'**
  String get nearbyNotInitialized;

  /// Error message when advertising fails to start
  ///
  /// In en, this message translates to:
  /// **'Failed to start advertising: {error}'**
  String failedToStartAdvertising(String error);

  /// Error message when setting ready status fails
  ///
  /// In en, this message translates to:
  /// **'Failed to set ready: {error}'**
  String failedToSetReady(String error);

  /// Error message when game fails to start
  ///
  /// In en, this message translates to:
  /// **'Failed to start game: {error}'**
  String failedToStartGame(String error);

  /// Status message while waiting for opponent
  ///
  /// In en, this message translates to:
  /// **'Advertising room...\nWaiting for opponent to discover and connect.'**
  String get advertisingRoomStatus;

  /// Status message when opponent connects
  ///
  /// In en, this message translates to:
  /// **'Opponent connected!\nPress Ready when both players are ready.'**
  String get opponentConnectedStatus;

  /// Status message when both players are ready
  ///
  /// In en, this message translates to:
  /// **'Both players ready! Starting game...'**
  String get bothPlayersReadyStatus;

  /// Status message while setting up game
  ///
  /// In en, this message translates to:
  /// **'Setting up game difficulty...'**
  String get settingUpDifficulty;

  /// Label showing host name
  ///
  /// In en, this message translates to:
  /// **'Advertising as:'**
  String get advertisingAs;

  /// Status message when connected via Nearby Connections
  ///
  /// In en, this message translates to:
  /// **'Connected via Nearby'**
  String get connectedViaNearby;

  /// Status message when advertising for connections
  ///
  /// In en, this message translates to:
  /// **'Advertising...'**
  String get advertising;

  /// Message when hosts are discovered
  ///
  /// In en, this message translates to:
  /// **'Select a host to connect'**
  String get selectHostToConnect;

  /// Title showing number of discovered hosts
  ///
  /// In en, this message translates to:
  /// **'Available Hosts ({count})'**
  String availableHosts(int count);

  /// Subtitle hint for host list items
  ///
  /// In en, this message translates to:
  /// **'Tap to connect'**
  String get tapToConnect;

  /// Empty state message when no hosts discovered
  ///
  /// In en, this message translates to:
  /// **'No hosts found nearby'**
  String get noHostsFoundNearby;

  /// Helper text for no hosts found
  ///
  /// In en, this message translates to:
  /// **'Make sure a friend is hosting\nand both devices are close together'**
  String get makeSureFriendHosting;

  /// Status when discovering nearby devices
  ///
  /// In en, this message translates to:
  /// **'Discovering...'**
  String get discovering;

  /// Status when not discovering
  ///
  /// In en, this message translates to:
  /// **'Not discovering'**
  String get notDiscovering;

  /// Warning about device proximity for Nearby Connections
  ///
  /// In en, this message translates to:
  /// **'Make sure devices are within 10 meters distance'**
  String get distanceWarning;

  /// Duel menu dialog: sound toggle label
  ///
  /// In en, this message translates to:
  /// **'Sound on'**
  String get soundOn;

  /// Duel menu dialog title
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuTitle;

  /// You Win screen: link button back to the main menu
  ///
  /// In en, this message translates to:
  /// **'Return to Menu'**
  String get returnToMenu;

  /// You Win screen: rematch button, combined "ready" + "play again"
  ///
  /// In en, this message translates to:
  /// **'Ready – Play Again'**
  String get readyPlayAgain;

  /// Standalone ready-state label (ready-indicator circles, rematch avatars)
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get readyLabel;

  /// Standalone waiting-state label (ready-indicator circles, rematch avatars)
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waitingLabel;

  /// Host Room screen: connection status once a guest is connected
  ///
  /// In en, this message translates to:
  /// **'Connected via Bluetooth'**
  String get connectedViaBluetooth;

  /// Join Room screen: status while connecting to a selected host
  ///
  /// In en, this message translates to:
  /// **'Connecting to {name}...'**
  String connectingTo(String name);

  /// Label for the tour button
  ///
  /// In en, this message translates to:
  /// **'Start Tour'**
  String get tourButtonLabel;

  /// Title for the welcome tour step
  ///
  /// In en, this message translates to:
  /// **'Welcome to NuCatch!'**
  String get tourWelcomeTitle;

  /// Description for the welcome tour step
  ///
  /// In en, this message translates to:
  /// **'A quick tour: first the **menu**, then a short **practice game**.\nYou can skip it anytime.'**
  String get tourWelcomeDesc;

  /// Title for the start button tour step
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get tourStartTitle;

  /// Description for the start button tour step
  ///
  /// In en, this message translates to:
  /// **'Tap **Start** to choose how you want to play.'**
  String get tourStartDesc;

  /// Title for the instant start button tour step
  ///
  /// In en, this message translates to:
  /// **'Instant Start'**
  String get tourInstantStartTitle;

  /// Description for the instant start button tour step
  ///
  /// In en, this message translates to:
  /// **'Jump straight into a **Solo** game at the difficulty you played last.'**
  String get tourInstantStartDesc;

  /// Title for solo mode tour step
  ///
  /// In en, this message translates to:
  /// **'Two Ways to Play'**
  String get tourSoloTitle;

  /// Description for solo mode tour step
  ///
  /// In en, this message translates to:
  /// **'**Solo Mode**: play alone and beat your best score.\n**Combat Mode**: challenge a friend nearby over **Bluetooth** — one creates a room, the other joins.'**
  String get tourSoloDesc;

  /// Title for combat mode tour step
  ///
  /// In en, this message translates to:
  /// **'Combat Mode - Bluetooth Multiplayer'**
  String get tourCombatTitle;

  /// Description for combat mode tour step
  ///
  /// In en, this message translates to:
  /// **'**Combat Mode** lets you battle a friend via **Bluetooth**! **Two players** take turns solving equations - **no WiFi needed**, just stay within **10 meters**. The host plays first initially, but in rematches the loser goes first. You have two ways to start a match:'**
  String get tourCombatDesc;

  /// Title for create room tour step
  ///
  /// In en, this message translates to:
  /// **'Combat Mode → Create Room'**
  String get tourCreateRoomTitle;

  /// Description for create room tour step
  ///
  /// In en, this message translates to:
  /// **'First option: **Create Room** makes you the **host**! After granting **Bluetooth permissions**, you\'ll wait for a guest to join your room, then choose the **difficulty level**. As host, you **play first** in the initial match. Or you can join someone else\'s game:'**
  String get tourCreateRoomDesc;

  /// Title for join room tour step
  ///
  /// In en, this message translates to:
  /// **'Combat Mode → Join Room'**
  String get tourJoinRoomTitle;

  /// Description for join room tour step
  ///
  /// In en, this message translates to:
  /// **'Second option: **Join Room** makes you the **guest**! After granting permissions, you\'ll **scan** for nearby rooms, select one, and tap **ready**. The host chooses difficulty, and you\'ll **play second** in the initial match. Now let\'s check the other menu features.'**
  String get tourJoinRoomDesc;

  /// Title for leaderboard tour step
  ///
  /// In en, this message translates to:
  /// **'More to Explore'**
  String get tourLeaderboardTitle;

  /// Description for leaderboard tour step
  ///
  /// In en, this message translates to:
  /// **'**Top score** shows the rankings.\n**Setting** changes your name, theme, sound and language.\n**About** explains the rules.\nNext up: a short **practice game**!'**
  String get tourLeaderboardDesc;

  /// Title for settings step
  ///
  /// In en, this message translates to:
  /// **'Settings - Customize'**
  String get tourSettingsTitle;

  /// Description for settings tour step
  ///
  /// In en, this message translates to:
  /// **'Customize everything here! Change your **username**, select a **theme**, adjust **sound/music**, choose your **language**, and manage **privacy settings**. You can restart this tour anytime from here. One last menu stop: **History & Rules**.'**
  String get tourSettingsDesc;

  /// Title for about tour step
  ///
  /// In en, this message translates to:
  /// **'History & Rules'**
  String get tourAboutTitle;

  /// Description for about tour step
  ///
  /// In en, this message translates to:
  /// **'Read the legend behind the tower and the full rules of the game any time from here. That covers the menu! Tap **Next** to start a short **hands-on practice** — you\'ll try **Regular**, **Pick Right** and **Combat** modes with a guide on screen.'**
  String get tourAboutDesc;

  /// Next button in tour
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// Previous button in tour
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get tourPrevious;

  /// Skip tour button
  ///
  /// In en, this message translates to:
  /// **'Skip Tour'**
  String get tourSkip;

  /// Finish tour button
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get tourFinish;

  /// Last card of the Regular / Pick Right practice: starts a real round of that mode
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get tourPlay;

  /// Last card of the Combat / Pass & Play practice: returns to the Combat Mode screen
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tourDone;

  /// Restart tour option in settings
  ///
  /// In en, this message translates to:
  /// **'Restart Tour'**
  String get tourRestartFromSettings;

  /// Message shown when tour is reset
  ///
  /// In en, this message translates to:
  /// **'Tour has been reset. Return to the main menu to start.'**
  String get tourResetMessage;

  /// In-game tutorial: regular mode welcome title
  ///
  /// In en, this message translates to:
  /// **'Regular Mode'**
  String get tourRuleRegularWelcomeTitle;

  /// In-game tutorial: regular mode welcome description
  ///
  /// In en, this message translates to:
  /// **'Memorize the number, then type it back before time runs out.\nYou have **3 lives** — lose them all and the game ends.'**
  String get tourRuleRegularWelcomeDesc;

  /// In-game tutorial: lives title
  ///
  /// In en, this message translates to:
  /// **'Your Lives'**
  String get tourRuleRegularLivesTitle;

  /// In-game tutorial: lives description
  ///
  /// In en, this message translates to:
  /// **'You start with **3 lives**. Losing all of them ends the game — so play carefully!'**
  String get tourRuleRegularLivesDesc;

  /// In-game tutorial: memorize step title
  ///
  /// In en, this message translates to:
  /// **'Memorize It'**
  String get tourRuleRegularMemorizeTitle;

  /// In-game tutorial: memorize step description
  ///
  /// In en, this message translates to:
  /// **'Watch closely — the number flashes on screen for just a moment before it hides.'**
  String get tourRuleRegularMemorizeDesc;

  /// In-game tutorial: type back step title
  ///
  /// In en, this message translates to:
  /// **'Type It Back'**
  String get tourRuleRegularTypeBackTitle;

  /// In-game tutorial: type back step description
  ///
  /// In en, this message translates to:
  /// **'Now tap the digit you just saw on the keypad.'**
  String get tourRuleRegularTypeBackDesc;

  /// In-game tutorial: scoring step title
  ///
  /// In en, this message translates to:
  /// **'Nice!'**
  String get tourRuleRegularScoringTitle;

  /// In-game tutorial: scoring step description
  ///
  /// In en, this message translates to:
  /// **'Keep answering correctly to earn points.'**
  String get tourRuleRegularScoringDesc;

  /// In-game tutorial: scoring result beat
  ///
  /// In en, this message translates to:
  /// **'You just earned a point! Every correct answer adds to your score.'**
  String get tourRuleRegularScoringResult;

  /// In-game tutorial: timer step title
  ///
  /// In en, this message translates to:
  /// **'Beat the Clock'**
  String get tourRuleRegularTimerTitle;

  /// In-game tutorial: timer step description
  ///
  /// In en, this message translates to:
  /// **'Watch the timer bar — if it runs out before you finish typing, you\'ll lose a life.'**
  String get tourRuleRegularTimerDesc;

  /// In-game tutorial: timer result beat
  ///
  /// In en, this message translates to:
  /// **'Time\'s up! Running out of time costs you a life, just like a wrong tap.'**
  String get tourRuleRegularTimerResult;

  /// In-game tutorial: reset step title
  ///
  /// In en, this message translates to:
  /// **'Need a New One?'**
  String get tourRuleRegularResetTitle;

  /// In-game tutorial: reset step description
  ///
  /// In en, this message translates to:
  /// **'Tap **Reset** to skip a tricky challenge for a fresh one — but it always costs a life.'**
  String get tourRuleRegularResetDesc;

  /// In-game tutorial: level up step title
  ///
  /// In en, this message translates to:
  /// **'Leveling Up'**
  String get tourRuleRegularLevelUpTitle;

  /// In-game tutorial: level up step description
  ///
  /// In en, this message translates to:
  /// **'Answer enough turns correctly and you\'ll level up.'**
  String get tourRuleRegularLevelUpDesc;

  /// In-game tutorial: level up result beat
  ///
  /// In en, this message translates to:
  /// **'Level up! Numbers get a little harder from here.\nFinish a level without losing a life to earn a **bonus life**.'**
  String get tourRuleRegularLevelUpResult;

  /// In-game tutorial: game over step title
  ///
  /// In en, this message translates to:
  /// **'Game Over'**
  String get tourRuleRegularGameOverTitle;

  /// In-game tutorial: game over step description
  ///
  /// In en, this message translates to:
  /// **'With only 1 life left, one more miss ends the game for real. Watch what happens.'**
  String get tourRuleRegularGameOverDesc;

  /// In-game tutorial: regular mode wrap-up title
  ///
  /// In en, this message translates to:
  /// **'That\'s Regular Mode!'**
  String get tourRuleRegularWrapUpTitle;

  /// In-game tutorial: regular mode wrap-up description
  ///
  /// In en, this message translates to:
  /// **'You\'ve got the basics.\nTap **Play** for a real round — good luck!'**
  String get tourRuleRegularWrapUpDesc;

  /// In-game tutorial: pick right welcome title
  ///
  /// In en, this message translates to:
  /// **'Pick Right Mode'**
  String get tourRulePickRightWelcomeTitle;

  /// In-game tutorial: pick right welcome description
  ///
  /// In en, this message translates to:
  /// **'Here you don\'t type — tap the **right answer**.\nThe other choices are decoys.'**
  String get tourRulePickRightWelcomeDesc;

  /// In-game tutorial: pick right options title
  ///
  /// In en, this message translates to:
  /// **'Choose Wisely'**
  String get tourRulePickRightOptionsTitle;

  /// In-game tutorial: pick right options description
  ///
  /// In en, this message translates to:
  /// **'One of these is correct — the others are decoys.'**
  String get tourRulePickRightOptionsDesc;

  /// In-game tutorial: pick right correct step title
  ///
  /// In en, this message translates to:
  /// **'Tap the Right One'**
  String get tourRulePickRightCorrectTitle;

  /// In-game tutorial: pick right correct step description
  ///
  /// In en, this message translates to:
  /// **'Tap the button you think is correct.'**
  String get tourRulePickRightCorrectDesc;

  /// In-game tutorial: pick right correct result beat
  ///
  /// In en, this message translates to:
  /// **'Correct! You earned a point.'**
  String get tourRulePickRightCorrectResult;

  /// In-game tutorial: pick right wrong step title
  ///
  /// In en, this message translates to:
  /// **'Oops!'**
  String get tourRulePickRightWrongTitle;

  /// In-game tutorial: pick right wrong step description
  ///
  /// In en, this message translates to:
  /// **'This time, try tapping a different button.'**
  String get tourRulePickRightWrongDesc;

  /// In-game tutorial: pick right wrong result beat
  ///
  /// In en, this message translates to:
  /// **'Wrong pick — the correct answer is highlighted, and you lose a life.'**
  String get tourRulePickRightWrongResult;

  /// In-game tutorial: pick right timer step title
  ///
  /// In en, this message translates to:
  /// **'This Timer\'s Faster'**
  String get tourRulePickRightTimerTitle;

  /// In-game tutorial: pick right timer step description
  ///
  /// In en, this message translates to:
  /// **'Pick Right mode\'s timer runs out quickly. Watch what happens if you\'re too slow.'**
  String get tourRulePickRightTimerDesc;

  /// In-game tutorial: pick right timer result beat
  ///
  /// In en, this message translates to:
  /// **'Time\'s up again — with no lives left, that\'s Game Over.'**
  String get tourRulePickRightTimerResult;

  /// In-game tutorial: pick right wrap-up title
  ///
  /// In en, this message translates to:
  /// **'That\'s Pick Right!'**
  String get tourRulePickRightWrapUpTitle;

  /// In-game tutorial: pick right wrap-up description
  ///
  /// In en, this message translates to:
  /// **'Tap **Play** for a real Pick Right round — good luck!'**
  String get tourRulePickRightWrapUpDesc;

  /// In-game tutorial: combat welcome title
  ///
  /// In en, this message translates to:
  /// **'Welcome to Combat'**
  String get tourRuleCombatWelcomeTitle;

  /// In-game tutorial: combat welcome description
  ///
  /// In en, this message translates to:
  /// **'You and an opponent take turns.\nThis badge shows **whose turn** it is — as host, you go first.'**
  String get tourRuleCombatWelcomeDesc;

  /// In-game tutorial: combat turn order title
  ///
  /// In en, this message translates to:
  /// **'Whose Turn Is It?'**
  String get tourRuleCombatTurnOrderTitle;

  /// In-game tutorial: combat turn order description
  ///
  /// In en, this message translates to:
  /// **'This badge shows whose turn it is. As host, you go first.'**
  String get tourRuleCombatTurnOrderDesc;

  /// In-game tutorial: combat your turn title
  ///
  /// In en, this message translates to:
  /// **'Your Turn'**
  String get tourRuleCombatYourTurnTitle;

  /// In-game tutorial: combat your turn description
  ///
  /// In en, this message translates to:
  /// **'Tap the digit shown to complete your turn.'**
  String get tourRuleCombatYourTurnDesc;

  /// In-game tutorial: combat opponent turn title
  ///
  /// In en, this message translates to:
  /// **'Opponent\'s Turn'**
  String get tourRuleCombatOpponentTurnTitle;

  /// In-game tutorial: combat opponent turn description
  ///
  /// In en, this message translates to:
  /// **'Now watch — your opponent takes their turn.'**
  String get tourRuleCombatOpponentTurnDesc;

  /// In-game tutorial: combat opponent turn result beat
  ///
  /// In en, this message translates to:
  /// **'Your opponent answered correctly! The turn comes right back to you.'**
  String get tourRuleCombatOpponentTurnResult;

  /// In-game tutorial: combat opponent life lost title
  ///
  /// In en, this message translates to:
  /// **'A Life Lost'**
  String get tourRuleCombatOpponentLifeLostTitle;

  /// In-game tutorial: combat opponent life lost description
  ///
  /// In en, this message translates to:
  /// **'Watch what happens when your opponent misses a tap.'**
  String get tourRuleCombatOpponentLifeLostDesc;

  /// In-game tutorial: combat opponent life lost result beat
  ///
  /// In en, this message translates to:
  /// **'Your opponent lost a life — you\'ll see their life count drop, just like yours would.'**
  String get tourRuleCombatOpponentLifeLostResult;

  /// In-game tutorial: combat timer title
  ///
  /// In en, this message translates to:
  /// **'Everyone Has a Timer'**
  String get tourRuleCombatTimerTitle;

  /// In-game tutorial: combat timer description
  ///
  /// In en, this message translates to:
  /// **'Your timer works the same way here — miss it and you lose a life too.'**
  String get tourRuleCombatTimerDesc;

  /// In-game tutorial: combat timer result beat
  ///
  /// In en, this message translates to:
  /// **'Time\'s up! Losing a life in Combat works just like Solo mode.'**
  String get tourRuleCombatTimerResult;

  /// In-game tutorial: combat win title
  ///
  /// In en, this message translates to:
  /// **'Victory!'**
  String get tourRuleCombatWinTitle;

  /// In-game tutorial: combat win description
  ///
  /// In en, this message translates to:
  /// **'Watch what happens when your opponent runs out of lives.'**
  String get tourRuleCombatWinDesc;

  /// In-game tutorial: combat win result beat
  ///
  /// In en, this message translates to:
  /// **'You win! Running your opponent out of lives ends the match in your favor.'**
  String get tourRuleCombatWinResult;

  /// In-game tutorial: combat wrap-up title
  ///
  /// In en, this message translates to:
  /// **'That\'s Combat!'**
  String get tourRuleCombatWrapUpTitle;

  /// In-game tutorial: combat wrap-up description
  ///
  /// In en, this message translates to:
  /// **'To duel for real, one of you taps **Create Room** and the other **Join Room**. Good luck out there!'**
  String get tourRuleCombatWrapUpDesc;

  /// In-game tutorial: local duel welcome title
  ///
  /// In en, this message translates to:
  /// **'Pass & Play, Same Device'**
  String get tourRuleLocalDuelWelcomeTitle;

  /// In-game tutorial: local duel welcome description
  ///
  /// In en, this message translates to:
  /// **'No second phone needed — you and a friend share this one screen, each with your own keypad and scoreboard.'**
  String get tourRuleLocalDuelWelcomeDesc;

  /// In-game tutorial: local duel tap title
  ///
  /// In en, this message translates to:
  /// **'Your Turn, Your Side'**
  String get tourRuleLocalDuelTapTitle;

  /// In-game tutorial: local duel tap description
  ///
  /// In en, this message translates to:
  /// **'Tap your target on your own keypad, just like Combat — your opponent\'s half stays untouched.'**
  String get tourRuleLocalDuelTapDesc;

  /// In-game tutorial: local duel tap result beat
  ///
  /// In en, this message translates to:
  /// **'Correct! Your score ticks up on your own half of the screen.'**
  String get tourRuleLocalDuelTapResult;

  /// In-game tutorial: local duel rematch title
  ///
  /// In en, this message translates to:
  /// **'Ready for Round Two?'**
  String get tourRuleLocalDuelRematchTitle;

  /// In-game tutorial: local duel rematch description
  ///
  /// In en, this message translates to:
  /// **'When a match ends, each player sees their own result. Tap \"Ready\" when you want a rematch — the next match starts once you\'re both ready.'**
  String get tourRuleLocalDuelRematchDesc;

  /// In-game tutorial: local duel wrap-up title
  ///
  /// In en, this message translates to:
  /// **'That\'s Pass & Play!'**
  String get tourRuleLocalDuelWrapUpTitle;

  /// In-game tutorial: local duel wrap-up description
  ///
  /// In en, this message translates to:
  /// **'Grab a friend and share the screen. Good luck out there!'**
  String get tourRuleLocalDuelWrapUpDesc;

  /// Greeting message on the main menu
  ///
  /// In en, this message translates to:
  /// **'Test your memory and math skills today!'**
  String get menuGreeting;

  /// Settings section header for the signed-in account
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSectionTitle;

  /// Title of the sign-in sheet
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// Explains why signing in is worth it
  ///
  /// In en, this message translates to:
  /// **'Keep your scores and rank safe — sign in to carry them to a new device.'**
  String get signInSubtitle;

  /// Google sign-in button label
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInWithGoogle;

  /// Apple sign-in button label
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get signInWithApple;

  /// Sign out button label
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// Shows which account is signed in
  ///
  /// In en, this message translates to:
  /// **'Signed in as {account}'**
  String signedInAs(String account);

  /// Shown when the session is still anonymous
  ///
  /// In en, this message translates to:
  /// **'Playing as guest'**
  String get playingAsGuest;

  /// Button that opens the sign-in sheet
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInAction;

  /// Toast after a guest session is upgraded in place
  ///
  /// In en, this message translates to:
  /// **'Signed in. Your scores are now saved to your account.'**
  String get linkSuccessMessage;

  /// Title of the account-conflict dialog
  ///
  /// In en, this message translates to:
  /// **'Account already in use'**
  String get linkConflictTitle;

  /// Explains that switching abandons guest progress
  ///
  /// In en, this message translates to:
  /// **'This account already exists. Switching to it will leave your current guest scores behind.'**
  String get linkConflictMessage;

  /// Confirm switching to the existing account
  ///
  /// In en, this message translates to:
  /// **'Switch account'**
  String get linkConflictSwitch;

  /// Generic auth failure
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get authError;

  /// User dismissed the provider sheet
  ///
  /// In en, this message translates to:
  /// **'Sign-in cancelled.'**
  String get authErrorCancelled;

  /// No usable network connection
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your network and try again.'**
  String get authErrorNetwork;

  /// Firebase rejected the provider token
  ///
  /// In en, this message translates to:
  /// **'Sign-in was rejected. Please try again.'**
  String get authErrorCredentialRejected;

  /// Provider not configured/enabled
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is not available right now.'**
  String get authErrorProviderDisabled;

  /// Apple sign-in unavailable on this device
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple is not available on this device.'**
  String get authErrorAppleUnavailable;

  /// Rate limited
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get authErrorTooManyRequests;

  /// Provider already linked to this account
  ///
  /// In en, this message translates to:
  /// **'This account is already linked.'**
  String get authErrorAlreadyLinked;

  /// Account disabled by an administrator
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authErrorAccountDisabled;

  /// Identity belongs to an account with another provider
  ///
  /// In en, this message translates to:
  /// **'That email is already used by another sign-in method.'**
  String get authErrorAccountExistsDifferentCredential;

  /// Identity already belongs to another account
  ///
  /// In en, this message translates to:
  /// **'This account already belongs to someone else.'**
  String get authErrorLinkConflict;

  /// Overlay title in combat when the opponent paused mid-round
  ///
  /// In en, this message translates to:
  /// **'Opponent paused'**
  String get opponentPausedTitle;

  /// Overlay body in combat while the opponent is away
  ///
  /// In en, this message translates to:
  /// **'They folded or closed their phone. The round resumes when they\'re back.'**
  String get opponentPausedBody;

  /// Overlay body once the opponent has been away over a minute
  ///
  /// In en, this message translates to:
  /// **'They\'ve been away for over a minute. Claim the win, or keep waiting.'**
  String get opponentAwayTooLongBody;

  /// Button to claim the combat win after the opponent stayed away too long
  ///
  /// In en, this message translates to:
  /// **'Claim win'**
  String get claimWin;

  /// Combat end reason: opponent stayed paused too long
  ///
  /// In en, this message translates to:
  /// **'Opponent was away too long'**
  String get opponentWasAway;

  /// Combat end reason: this player stayed paused too long
  ///
  /// In en, this message translates to:
  /// **'You were away too long'**
  String get youWereAway;

  /// Tour progress label for the Regular-mode practice part
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get tourChapterRegular;

  /// Result beat after the player taps the digit correctly
  ///
  /// In en, this message translates to:
  /// **'Correct — that\'s a **point**!'**
  String get tourRuleRegularTypeBackResult;

  /// Settings screen: username field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// Settings screen: font size slider label
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get fontSize;

  /// Settings screen: theme dropdown label
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Settings screen: theme option label — Teal Glow
  ///
  /// In en, this message translates to:
  /// **'Teal Glow'**
  String get themeTealGlow;

  /// Settings screen: theme option label — Neon Arcade
  ///
  /// In en, this message translates to:
  /// **'Neon Arcade'**
  String get themeNeonArcade;

  /// Settings screen: theme option label — Clay Toy
  ///
  /// In en, this message translates to:
  /// **'Clay Toy'**
  String get themeClayToy;

  /// Settings screen: theme option label — Cosmic
  ///
  /// In en, this message translates to:
  /// **'Cosmic'**
  String get themeCosmic;

  /// Settings screen: theme option label — Retro Pixel
  ///
  /// In en, this message translates to:
  /// **'Retro Pixel'**
  String get themeRetroPixel;

  /// Settings screen: theme option label — Bold Swiss
  ///
  /// In en, this message translates to:
  /// **'Bold Swiss'**
  String get themeBoldSwiss;

  /// Settings screen: theme option label — Doodle Notebook
  ///
  /// In en, this message translates to:
  /// **'Doodle Notebook'**
  String get themeDoodleNotebook;

  /// Settings screen: theme option label — Holo HUD
  ///
  /// In en, this message translates to:
  /// **'Holo HUD'**
  String get themeHoloHud;

  /// Settings screen: volume slider label
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// Settings screen: language dropdown label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// About screen: thank-you section title
  ///
  /// In en, this message translates to:
  /// **'Thank you for playing'**
  String get thankYou;

  /// About screen: author section title and label
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get authorName;

  /// About screen: updates section title
  ///
  /// In en, this message translates to:
  /// **'App Updates'**
  String get appUpdates;

  /// About screen: button that checks for a new app version
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get checkForUpdates;

  /// About screen: update status text before any check has run
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to check for app updates.'**
  String get tapToCheckUpdates;

  /// About screen: update status text while a check is in progress
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get checkingForUpdates;

  /// About screen: update status text when no update is available
  ///
  /// In en, this message translates to:
  /// **'You\'re using the latest version!'**
  String get usingLatestVersion;

  /// About screen: update status text when an update is available
  ///
  /// In en, this message translates to:
  /// **'New version {version} is available! {forceMessage}'**
  String newVersionAvailable(String version, String forceMessage);

  /// About screen: appended to newVersionAvailable when the update is forced
  ///
  /// In en, this message translates to:
  /// **'This update is required.'**
  String get thisUpdateRequired;

  /// About screen: update status text when the check fails
  ///
  /// In en, this message translates to:
  /// **'Unable to check for updates. {error}'**
  String unableToCheckUpdates(String error);

  /// About screen: default error message fallback
  ///
  /// In en, this message translates to:
  /// **'Please try again later.'**
  String get tryAgainLater;

  /// About screen: update status text when the player dismissed an update
  ///
  /// In en, this message translates to:
  /// **'Update available but postponed.'**
  String get updatePostponed;

  /// About screen: social/share section title
  ///
  /// In en, this message translates to:
  /// **'Connect with us'**
  String get connectWithUs;

  /// About screen: share button label
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// Solo gameplay combo word burst: short exclamation shown in an explosion over the number ring when the consecutive-correct streak reaches 2 (tier W1). Displayed uppercase, about 10 characters or fewer, gone in under 0.6 seconds; no numbers.
  ///
  /// In en, this message translates to:
  /// **'Not Bad'**
  String get comboWordNotBad;

  /// Solo gameplay combo word burst: short exclamation shown in an explosion over the number ring when the consecutive-correct streak reaches 3 (tier W2). Displayed uppercase, about 10 characters or fewer, gone in under 0.6 seconds; no numbers.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get comboWordGood;

  /// Solo gameplay combo word burst: short exclamation shown in an explosion over the number ring when the consecutive-correct streak reaches 4 (tier W3). Displayed uppercase, about 10 characters or fewer, gone in under 0.6 seconds; no numbers.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get comboWordGreat;

  /// Solo gameplay combo word burst: short exclamation shown in an explosion over the number ring when the consecutive-correct streak reaches 6 (tier W4). Displayed uppercase, about 10 characters or fewer, gone in under 0.6 seconds; no numbers.
  ///
  /// In en, this message translates to:
  /// **'Perfect'**
  String get comboWordPerfect;

  /// Solo gameplay combo word burst: short exclamation shown in an explosion over the number ring when the consecutive-correct streak reaches 10 and every +5 after (tier W5). Displayed uppercase, about 10 characters or fewer, gone in under 0.6 seconds; no numbers.
  ///
  /// In en, this message translates to:
  /// **'Unreal'**
  String get comboWordUnreal;

  /// Solo gameplay Level-Up Moment: short label shown over the number ring (displayed uppercase) and announced to screen readers when a correct answer raises the level. {level} is the new level number. Keep it short (about 12 characters or fewer).
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelUpLabel(int level);

  /// Solo gameplay Level-Up Moment, Regular mode only: tiny hint under the level-up label telling the player the next target has one more digit. Keep it very short (about 10 characters or fewer).
  ///
  /// In en, this message translates to:
  /// **'+1 digit'**
  String get levelUpDigitHint;

  /// Solo gameplay HUD: small label next to the best-run track showing the score to beat, e.g. 'Best 1,240'. Reuses the 'best' word. Keep it short (about 14 characters or fewer).
  ///
  /// In en, this message translates to:
  /// **'Best {score}'**
  String bestRunLabel(int score);

  /// Solo gameplay HUD: replaces the best label once the player is ahead of their best; the points ahead, e.g. '+120'.
  ///
  /// In en, this message translates to:
  /// **'+{points}'**
  String bestRunAhead(int points);

  /// Solo gameplay NEW BEST beat shown (uppercase) over the number ring the moment the run passes the player's best score for this difficulty; also announced to screen readers. About 14 characters or fewer.
  ///
  /// In en, this message translates to:
  /// **'New best'**
  String get newBestLabel;

  /// Screen-reader label of the best-run track while the player is not ahead of their best: the score to beat and how far along they are, in percent.
  ///
  /// In en, this message translates to:
  /// **'Best {score}, {percent} percent'**
  String bestRunSemantics(int score, int percent);

  /// Screen-reader label of the best-run track once the player is ahead of their best: the points ahead.
  ///
  /// In en, this message translates to:
  /// **'Ahead of your best by {points}'**
  String bestRunAheadSemantics(int points);

  /// Theme name: Christmas & New Year seasonal theme
  ///
  /// In en, this message translates to:
  /// **'Christmas & New Year'**
  String get themeChristmasNewYear;

  /// Theme name: Lunar New Year seasonal theme
  ///
  /// In en, this message translates to:
  /// **'Lunar New Year'**
  String get themeLunarNewYear;

  /// Theme gallery screen title
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get themeGalleryTitle;

  /// Theme gallery: label of the seasonal themes group
  ///
  /// In en, this message translates to:
  /// **'Seasonal'**
  String get themeGallerySeasonal;

  /// Theme gallery: chip on a seasonal theme whose event window is open today
  ///
  /// In en, this message translates to:
  /// **'In season'**
  String get themeStatusInSeason;

  /// Theme gallery preview: button that switches the app to the previewed theme
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get themeApply;

  /// Theme gallery preview: link that returns to the grid
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get themeGalleryBack;

  /// Theme gallery banner while a seasonal event window is open
  ///
  /// In en, this message translates to:
  /// **'{season} is on until {date}. Pick any look you like; your choice stays until the next season.'**
  String themeSeasonBanner(String season, DateTime date);

  /// Accessibility label of a theme card that is the current theme
  ///
  /// In en, this message translates to:
  /// **'{theme} theme, selected'**
  String themeCardSelected(String theme);

  /// Accessibility label of a theme card that is not the current theme
  ///
  /// In en, this message translates to:
  /// **'{theme} theme, not selected'**
  String themeCardNotSelected(String theme);

  /// No description provided for @reduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reduceMotion;

  /// No description provided for @reduceMotionHint.
  ///
  /// In en, this message translates to:
  /// **'Calmer bursts, backgrounds and transitions'**
  String get reduceMotionHint;

  /// No description provided for @keypadLayout.
  ///
  /// In en, this message translates to:
  /// **'Keypad'**
  String get keypadLayout;

  /// No description provided for @keypadLayoutPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone (1-2-3)'**
  String get keypadLayoutPhone;

  /// No description provided for @keypadLayoutCalculator.
  ///
  /// In en, this message translates to:
  /// **'Calculator (7-8-9)'**
  String get keypadLayoutCalculator;

  /// No description provided for @keypadSwapKeys.
  ///
  /// In en, this message translates to:
  /// **'Swap shuffle & pause'**
  String get keypadSwapKeys;

  /// No description provided for @stepNudgeReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for this'**
  String get stepNudgeReady;

  /// No description provided for @stepNudgeWarmUp.
  ///
  /// In en, this message translates to:
  /// **'Warm up here'**
  String get stepNudgeWarmUp;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get progressTitle;

  /// No description provided for @progressNeedRuns.
  ///
  /// In en, this message translates to:
  /// **'Play {count} rounds at {mode} and your trend will show up here.'**
  String progressNeedRuns(String count, String mode);

  /// No description provided for @progressAverage.
  ///
  /// In en, this message translates to:
  /// **'Average of your last 5: {avg}'**
  String progressAverage(String avg);

  /// No description provided for @progressAverageUp.
  ///
  /// In en, this message translates to:
  /// **'Average of your last 5: {avg} (up {delta} from the 5 before)'**
  String progressAverageUp(String avg, String delta);

  /// No description provided for @progressAverageDown.
  ///
  /// In en, this message translates to:
  /// **'Average of your last 5: {avg} (down {delta} from the 5 before)'**
  String progressAverageDown(String avg, String delta);

  /// No description provided for @handicapTitle.
  ///
  /// In en, this message translates to:
  /// **'Handicap'**
  String get handicapTitle;

  /// No description provided for @handicapNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get handicapNone;

  /// No description provided for @handicapSeconds.
  ///
  /// In en, this message translates to:
  /// **'+{seconds} s'**
  String handicapSeconds(String seconds);

  /// No description provided for @sprintTitle.
  ///
  /// In en, this message translates to:
  /// **'Sprint · 60 s'**
  String get sprintTitle;

  /// No description provided for @sprintDescription.
  ///
  /// In en, this message translates to:
  /// **'How many can you solve in one minute?'**
  String get sprintDescription;

  /// No description provided for @sprintBestLine.
  ///
  /// In en, this message translates to:
  /// **'Best: {n}'**
  String sprintBestLine(String n);

  /// No description provided for @sprintTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get sprintTimeLabel;

  /// No description provided for @reactNice.
  ///
  /// In en, this message translates to:
  /// **'Nice!'**
  String get reactNice;

  /// No description provided for @reactWow.
  ///
  /// In en, this message translates to:
  /// **'Wow'**
  String get reactWow;

  /// No description provided for @reactClose.
  ///
  /// In en, this message translates to:
  /// **'Close one'**
  String get reactClose;

  /// No description provided for @reactGg.
  ///
  /// In en, this message translates to:
  /// **'GG'**
  String get reactGg;

  /// No description provided for @reactOpen.
  ///
  /// In en, this message translates to:
  /// **'React'**
  String get reactOpen;

  /// No description provided for @reactMute.
  ///
  /// In en, this message translates to:
  /// **'Mute reactions'**
  String get reactMute;

  /// No description provided for @reactUnmute.
  ///
  /// In en, this message translates to:
  /// **'Show reactions'**
  String get reactUnmute;

  /// Kind Miss: calm one-beat line in the number ring after a wrong digit (the same expression stays live, so never the answer)
  ///
  /// In en, this message translates to:
  /// **'Not that one — keep going'**
  String get missKeepGoing;

  /// Kind Miss: shown in the number ring when a turn is lost after at least half the digits were typed
  ///
  /// In en, this message translates to:
  /// **'So close! It was {answer}'**
  String missSoCloseAnswer(String answer);

  /// Kind Miss: shown in the number ring when a turn is lost (timeout or Sprint miss)
  ///
  /// In en, this message translates to:
  /// **'The answer was {answer}'**
  String missAnswerWas(String answer);

  /// Settings toggle label (Not Just Color): swaps the correct/wrong colours for a colour-blind-safe blue/orange pair
  ///
  /// In en, this message translates to:
  /// **'Colour-blind friendly colours'**
  String get colourSafe;

  /// Settings caption under the colour-blind friendly colours toggle
  ///
  /// In en, this message translates to:
  /// **'Blue for correct, orange for wrong'**
  String get colourSafeHint;

  /// Screen-reader label of the check icon shown on a correct answer
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get feedbackCorrect;

  /// Screen-reader label of the cross icon shown on a wrong answer
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get feedbackWrong;

  /// Personal Pace: Game Over chip label for the player's average answer speed this run
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get pacePaceLabel;

  /// Personal Pace: Game Over chip value, average seconds per correct answer (s is already formatted with one decimal)
  ///
  /// In en, this message translates to:
  /// **'{s} s / answer'**
  String pacePerAnswer(String s);

  /// Personal Pace: Game Over chip value in Pick Right, average seconds per correct pick
  ///
  /// In en, this message translates to:
  /// **'{s} s / pick'**
  String pacePerPick(String s);

  /// Personal Pace: muted note under the Pace chip when this run was faster than the player's usual at this difficulty
  ///
  /// In en, this message translates to:
  /// **'{s} s faster than your usual'**
  String paceFaster(String s);

  /// Personal Pace: muted note under the Pace chip when this run was slower than the player's usual at this difficulty
  ///
  /// In en, this message translates to:
  /// **'{s} s slower than your usual'**
  String paceSlower(String s);

  /// Personal Pace: muted note under the Pace chip when this run was within about 5% of the player's usual
  ///
  /// In en, this message translates to:
  /// **'About your usual'**
  String get paceAboutUsual;

  /// Personal Pace: muted note under the Pace chip until 3 earlier runs exist at this difficulty; difficulty is the localized difficulty name
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Play 1 more round of {difficulty} to see your usual} other{Play {n} more rounds of {difficulty} to see your usual}}'**
  String paceNeedMore(int n, String difficulty);

  /// Difficulty screen: one short plain-words line on the Easy card - what you do and the per-turn time limit in seconds
  ///
  /// In en, this message translates to:
  /// **'Type the number · {seconds}s a turn'**
  String difficultyCardEasy(int seconds);

  /// Difficulty screen: one short plain-words line on the Medium card - addition/subtraction sums and the per-turn time limit
  ///
  /// In en, this message translates to:
  /// **'Plus & minus · {seconds}s'**
  String difficultyCardMedium(int seconds);

  /// Difficulty screen: one short plain-words line on the Hard card - multiplication/division sums and the per-turn time limit
  ///
  /// In en, this message translates to:
  /// **'Times & divide · {seconds}s'**
  String difficultyCardHard(int seconds);

  /// Difficulty screen: one short plain-words line on the Extreme card - a random mix of plain numbers, plus/minus and times/divide, and the per-turn time limit
  ///
  /// In en, this message translates to:
  /// **'A mix of everything · {seconds}s'**
  String difficultyCardExtreme(int seconds);

  /// Top score screen: button on the empty leaderboard state - starts a round the same way as Home's Instant Start (saved difficulty, or Easy on first launch)
  ///
  /// In en, this message translates to:
  /// **'Play a round'**
  String get playARound;

  /// Home: muted caption under the Instant Start button naming the mode Instant Start will play (the player's saved choice). Hidden on first launch.
  ///
  /// In en, this message translates to:
  /// **'Continue · {mode}'**
  String continueWith(String mode);

  /// Combat Host/Join Room: calm help card shown in place of the waiting/discovery area when the Bluetooth permission was not granted
  ///
  /// In en, this message translates to:
  /// **'NuCatch needs Bluetooth permission to find nearby players.'**
  String get connectionHelpPermissionMessage;

  /// Combat Host/Join Room: calm help card shown when Bluetooth setup, discovery, connecting or getting ready failed (also covers Bluetooth being off)
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t connect. Check that Bluetooth is on, then try again.'**
  String get connectionHelpCouldNotConnectMessage;

  /// Combat Host/Join Room help card: primary button when the Bluetooth permission was permanently denied - opens the app system settings
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get connectionHelpOpenSettings;

  /// Combat Host/Join Room help card: primary button - runs the Bluetooth setup again
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get connectionHelpTryAgain;

  /// Combat Host/Join Room help card: quiet link that opens same-device Pass & Play instead of a Bluetooth match
  ///
  /// In en, this message translates to:
  /// **'Play Pass & Play instead'**
  String get connectionHelpPlayPassAndPlay;

  /// Combat Host Room: muted line under the room code while waiting for a guest - tells the player how a friend joins (Combat Mode screen, then Join Room)
  ///
  /// In en, this message translates to:
  /// **'Ask a friend to open Combat > Join on a phone nearby.'**
  String get combatHostWaitingHint;

  /// Breather Nudge: one muted line on Solo Game Over, shown once per app session after about 20 minutes of active play - a gentle, optional suggestion to stretch
  ///
  /// In en, this message translates to:
  /// **'Nice session! Maybe stretch for a minute?'**
  String get breatherNudgeLine;

  /// Breather Nudge: quiet text link under the breather line on Solo Game Over - returns to the Home screen
  ///
  /// In en, this message translates to:
  /// **'Take a break'**
  String get breatherTakeBreak;

  /// Small Wins: one-time toast on Solo Game Over after the player's first finished Solo run (any mode, any score)
  ///
  /// In en, this message translates to:
  /// **'Your first run is done. Nice start!'**
  String get smallWinFirstRun;

  /// Small Wins: one-time toast on Solo Game Over after the player's first Medium run; 'Medium' matches difficultyMediumTitle
  ///
  /// In en, this message translates to:
  /// **'First Medium run. Stepping up!'**
  String get smallWinFirstMedium;

  /// Small Wins: one-time toast on Solo Game Over after the player's first Hard run; 'Hard' matches difficultyHardTitle
  ///
  /// In en, this message translates to:
  /// **'First Hard run. Bold move!'**
  String get smallWinFirstHard;

  /// Small Wins: one-time toast on Solo Game Over after the player's first Extreme run; 'Extreme' matches difficultyExtremeTitle
  ///
  /// In en, this message translates to:
  /// **'First Extreme run. Impressive!'**
  String get smallWinFirstExtreme;

  /// Small Wins: one-time toast on Solo Game Over after the player's first finished 60-second Sprint run; 'Sprint' matches sprintTitle
  ///
  /// In en, this message translates to:
  /// **'First Sprint finished. Quick hands!'**
  String get smallWinFirstSprint;

  /// Small Wins: one-time toast on Solo Game Over after the player's first run with 5 correct answers in a row
  ///
  /// In en, this message translates to:
  /// **'First 5 in a row. Great rhythm!'**
  String get smallWinFirstCombo;

  /// Hint Lamp: screen-reader label of the lightbulb button on the Easy/Medium Regular gameplay HUD; one tap fills in the first digit and the answer scores half its points
  ///
  /// In en, this message translates to:
  /// **'Show the first digit (half points)'**
  String get hintLampLabel;

  /// Hint Lamp: screen-reader label of the dimmed lightbulb button after the hint was used on the current number (re-enables on the next number)
  ///
  /// In en, this message translates to:
  /// **'Hint used for this number'**
  String get hintLampUsedLabel;

  /// Player Badge: Settings row title for the local-only nickname + symbol badge
  ///
  /// In en, this message translates to:
  /// **'Player badge'**
  String get playerBadgeRowTitle;

  /// Player Badge: Settings row value when no badge is set
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get playerBadgeRowNotSet;

  /// Player Badge: one-line explanation at the top of the in-place badge editor in Settings; stresses the badge never leaves the device
  ///
  /// In en, this message translates to:
  /// **'Pick a nickname and a symbol. They stay on this device.'**
  String get playerBadgeEditorTitle;

  /// Player Badge: placeholder of the nickname text field (max 12 characters)
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get playerBadgeNameHint;

  /// Player Badge: button that saves the nickname + symbol
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get playerBadgeSave;

  /// Player Badge: button that removes the badge
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get playerBadgeClear;

  /// Player Badge: screen-reader label of one of the 12 symbol tiles, numbered 1-12
  ///
  /// In en, this message translates to:
  /// **'Symbol {number}'**
  String playerBadgeGlyphLabel(int number);

  /// Combat match menu: the Main menu button's label for 3 seconds after its first tap; a second tap forfeits the match
  ///
  /// In en, this message translates to:
  /// **'Tap again to forfeit'**
  String get forfeitTapAgain;

  /// Pass & Play match menu: the Main menu button's label for 3 seconds after its first tap; a second tap leaves the match
  ///
  /// In en, this message translates to:
  /// **'Tap again to leave'**
  String get leaveTapAgain;

  /// Solo Game Over (Regular and Pick Right): the small overline above the big final score, naming the level the run ended on. Displayed uppercase with letter-spacing on one line inside the score panel, so keep it short (about 22 characters or fewer). Reuses the 'score' and 'level' words; the middle dot separates them. {level} is the level number.
  ///
  /// In en, this message translates to:
  /// **'Score · Level {level}'**
  String gameOverScoreWithLevel(int level);

  /// Screen-reader label only (never shown): the big number in the gameplay countdown ring. {value} is the number the player must match, read as-is.
  ///
  /// In en, this message translates to:
  /// **'Number {value}'**
  String numberRingSemantics(String value);

  /// Screen-reader label only (never shown): the keypad's shuffle key (re-rolls the expression in Solo, passes the turn in Combat).
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get keyShuffleSemantics;

  /// Screen-reader label only (never shown): the keypad's back-arrow key that opens the in-game menu.
  ///
  /// In en, this message translates to:
  /// **'Back to menu'**
  String get keyBackToMenuSemantics;

  /// Screen-reader label only (never shown): the keypad's pause key; an action, so use the verb form.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get keyPauseSemantics;

  /// Screen-reader label only (never shown): the keypad's check-mark key that submits the typed answer; an action, so use the verb form.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get keySubmitSemantics;

  /// Screen-reader label only (never shown): the whole number keypad on the gameplay screen.
  ///
  /// In en, this message translates to:
  /// **'Keypad'**
  String get keypadSemantics;

  /// Screen-reader label only (never shown): the left half of the number keypad when it is split across both sides of a landscape screen.
  ///
  /// In en, this message translates to:
  /// **'Keypad left'**
  String get keypadLeftSemantics;

  /// Screen-reader label only (never shown): the right half of the number keypad when it is split across both sides of a landscape screen.
  ///
  /// In en, this message translates to:
  /// **'Keypad right'**
  String get keypadRightSemantics;

  /// Screen-reader label only (never shown): the gameplay HUD's bar showing progress through the current level.
  ///
  /// In en, this message translates to:
  /// **'Level progress'**
  String get levelProgressSemantics;

  /// Screen-reader label only (never shown): the row of hearts showing the player's remaining lives. {current} is the lives left, {total} the number of hearts in the row.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total} lives'**
  String livesCountSemantics(int current, int total);

  /// Screen-reader label only (never shown): a row of stars (e.g. stars earned). {current} is the filled stars, {total} the number of stars in the row.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total} stars'**
  String starsCountSemantics(int current, int total);

  /// Combat result screens (Rematch Series): a small chip with the running tally of matches won against the same opponent since entering the room, shown from the second finished match on. {wins} is this player's match wins, {losses} the opponent's; keep {wins} before {losses} and keep it short (a chip).
  ///
  /// In en, this message translates to:
  /// **'Series {wins} – {losses}'**
  String seriesScore(int wins, int losses);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'hi',
        'id',
        'ja',
        'th',
        'vi',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'ja':
      return AppLocalizationsJa();
    case 'th':
      return AppLocalizationsTh();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
