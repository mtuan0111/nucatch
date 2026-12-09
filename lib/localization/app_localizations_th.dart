// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'new_flutter_template';

  @override
  String get instantStart => 'เริ่มทันที';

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
  String get bestCombo => 'คอมโบสูงสุด';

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
  String get noScoresYet => 'No scores yet';

  @override
  String get lastPlayedLabel => 'Last played';

  @override
  String get selectLevel => 'เลือกระดับ';

  @override
  String get selectLevelMessage =>
      'เลือกระดับที่คุณต้องการเล่น ยิ่งระดับสูง ยิ่งยากขึ้น';

  @override
  String get yourScoreIs => 'คะแนนปัจจุบันของคุณคือ';

  @override
  String get theCorrectIs => 'คำตอบที่ถูกต้องคือ';

  @override
  String get whichOneIsCorrect => 'ข้อไหนถูกต้อง?';

  @override
  String get numberOfTopScores => 'จำนวนคะแนนสูงสุดที่แสดง';

  @override
  String get onlyShowMyRecorded => 'แสดงเฉพาะบันทึกของฉัน';

  @override
  String get introductionContent =>
      'NuCatch เป็นเกมฝึกสมองที่สนุกและน่าสนใจ ออกแบบมาเพื่อเพิ่มความจำและสมาธิของคุณ ท้าทายตัวเองให้จับตัวเลขอย่างรวดเร็วในเวลาอันสั้น ช่วยให้คุณจำสิ่งต่างๆ เช่น OTP, เบอร์โทรศัพท์, วันเกิด และอื่นๆ ได้ดียิ่งขึ้น สนุกกับประสบการณ์และเพิ่มทักษะความจำของคุณ!';

  @override
  String messageShareIntroWIthUsername(String username, String profileUrl) {
    return 'เข้าร่วม #NuCatch กับ $username! สำรวจเลยที่ $profileUrl';
  }

  @override
  String messageShareIntro(String profileUrl) {
    return 'สำรวจ #NuCatch เลยที่ $profileUrl';
  }

  @override
  String get messageSharePlayedLeaderSubject => 'ประสบการณ์กับ #NuCatch';

  @override
  String messageSharePlayedLeaderSubjectWithUsername(String username) {
    return 'ประสบการณ์กับ $username บน #NuCatch';
  }

  @override
  String messageSharePlayedLeaderBody(
      String username, num point, String timeCreated) {
    return '$username ได้คะแนน $point ที่ $timeCreated เข้าร่วม #NuCatch กับ $username เลย!!';
  }

  @override
  String messageSharePlayedLeaderBodyAnonymousBody(
      num point, String timeCreated) {
    return 'ผู้เล่นคนหนึ่งได้คะแนน $point ที่ $timeCreated เข้าร่วม #NuCatch เลย!!';
  }

  @override
  String get restartGame => 'เริ่มเกมใหม่';

  @override
  String get confirmRestart => 'คุณแน่ใจหรือว่าต้องการเริ่มเกมใหม่?';

  @override
  String get insertedSuccess => 'บันทึกรอบของคุณสำเร็จ';

  @override
  String get insertedFailed => 'บันทึกรอบของคุณล้มเหลว';

  @override
  String get scanQrToViewDetails => 'สแกน QR Code เพื่อดูรายละเอียด';

  @override
  String get difficultyEasyDescription =>
      'สร้างตัวเลขสุ่มที่มีระดับเพิ่มขึ้นเล็กน้อยเพื่อความท้าทายง่ายๆ';

  @override
  String get difficultyMediumDescription =>
      'สร้างโจทย์การคำนวณบวก/ลบ สำหรับความยากปานกลาง';

  @override
  String get difficultyHardDescription =>
      'สร้างโจทย์การคำนวณคูณ/หาร สำหรับความยากระดับสูง';

  @override
  String get difficultyExtremeDescription =>
      'สุ่มเลือกระหว่างโจทย์บวก/ลบที่ซับซ้อน ตัวเลขสุ่มระดับสูง หรือโจทย์คูณ/หาร เพื่อประสบการณ์ที่ท้าทายที่สุด';

  @override
  String get pickRightDescription =>
      'เลือกสมการที่ถูกต้อง เกมเดาสุ่มภายในเวลา 5 วินาที';

  @override
  String get difficultyEasyTitle => 'โหมดง่าย';

  @override
  String get difficultyMediumTitle => 'โหมดปานกลาง';

  @override
  String get difficultyHardTitle => 'โหมดยาก';

  @override
  String get difficultyExtremeTitle => 'โหมดสุดโหด';

  @override
  String get pickRightTitle => 'เลือกคำตอบที่ถูก';

  @override
  String get confirmChangeDifficulty =>
      'รอบของคุณจะถูกรีเซ็ต คุณแน่ใจหรือไม่ว่าต้องการเปลี่ยนระดับความยาก?';

  @override
  String get no_turn_yet => 'ยังไม่มีรอบที่เล่น';

  @override
  String get daily => 'ในหนึ่งวัน';

  @override
  String get dailyDescription => 'อันดับตามรอบที่บันทึกในวันนี้';

  @override
  String get weekly => 'ในหนึ่งสัปดาห์';

  @override
  String get weeklyDescription => 'อันดับตามรอบที่บันทึกใน 7 วันที่ผ่านมา';

  @override
  String get allTime => 'ตลอดกาล';

  @override
  String get allTimeDescription => 'อันดับตามรอบที่บันทึกทั้งหมด';

  @override
  String tapTimerTooltip(
      int totalSeconds, int halfSeconds, int quarterSeconds) {
    return 'คุณมีเวลา $totalSeconds วินาทีในการแตะตัวเลข แถบจะเปลี่ยนสีเมื่อเวลาผ่านไป: สีเขียว (มากกว่า $halfSeconds วินาที), สีส้ม ($quarterSeconds-$halfSeconds วินาที), สีแดง (น้อยกว่า $quarterSeconds วินาที)';
  }

  @override
  String get selectPlayMode => 'เลือกโหมดการเล่น';

  @override
  String get soloMode => 'โหมดเล่นคนเดียว';

  @override
  String get soloModeDescription =>
      'เล่นคนเดียวและท้าทายตัวเองเพื่อทำลายสถิติคะแนนสูงสุด';

  @override
  String get combatMode => 'โหมดต่อสู้';

  @override
  String get combatModeDescription =>
      'เล่นกับผู้เล่นอื่นผ่านบลูทูธและผลัดกันเล่น';

  @override
  String get createRoom => 'สร้างห้อง';

  @override
  String get createRoomDescription =>
      'เป็นโฮสต์เกมใหม่และรอให้ผู้เล่นอื่นเข้าร่วม';

  @override
  String get joinRoom => 'เข้าร่วมห้อง';

  @override
  String get joinRoomDescription => 'ป้อนรหัสห้องเพื่อเข้าร่วมเกมที่มีอยู่';

  @override
  String get combatLocalDuel => 'Pass & Play';

  @override
  String get combatLocalDuelDescription =>
      'Two players, one device — split the screen and duel side by side';

  @override
  String get hostRoom => 'ห้องโฮสต์';

  @override
  String get roomCode => 'รหัสห้อง';

  @override
  String get shareCodeWithPlayer => 'แชร์รหัสนี้กับผู้เล่นอื่น';

  @override
  String get enterRoomCode => 'ป้อนรหัสห้อง';

  @override
  String get connect => 'เชื่อมต่อ';

  @override
  String get searchingForPlayers => 'กำลังค้นหาผู้เล่น...';

  @override
  String pairedWith(String playerName) {
    return 'จับคู่กับ $playerName แล้ว!';
  }

  @override
  String get bluetoothPermissionRequired => 'ต้องการสิทธิ์บลูทูธ';

  @override
  String get bluetoothPermissionMessage =>
      'โหมดต่อสู้ต้องการสิทธิ์บลูทูธเพื่อเชื่อมต่อกับผู้เล่นอื่น โปรดอนุญาตสิทธิ์บลูทูธในการตั้งค่าอุปกรณ์ของคุณ';

  @override
  String get bluetoothPermissionPermanentlyDeniedMessage =>
      'สิทธิ์บลูทูธถูกปฏิเสธอย่างถาวร หากต้องการใช้โหมดต่อสู้ คุณต้องเปิดใช้งานสิทธิ์บลูทูธในการตั้งค่าอุปกรณ์ของคุณ\n\nโปรดไปที่ การตั้งค่า > NuCatch > สิทธิ์ และเปิดใช้งานบลูทูธ';

  @override
  String get bluetoothDisabled => 'บลูทูธถูกปิดใช้งาน';

  @override
  String get bluetoothDisabledMessage =>
      'โหมดต่อสู้ต้องการให้เปิดบลูทูธ โปรดเปิดบลูทูธในการตั้งค่าอุปกรณ์ของคุณ';

  @override
  String get grantPermission => 'อนุญาตสิทธิ์';

  @override
  String get checkAgain => 'ตรวจสอบอีกครั้ง';

  @override
  String get openSettings => 'เปิดการตั้งค่า';

  @override
  String get yourTurn => 'ตาคุณ';

  @override
  String get opponentTurn => 'ตาคู่ต่อสู้';

  @override
  String get waitingForOpponent => 'รอคู่ต่อสู้...';

  @override
  String get watchingOpponent => 'ดูคู่ต่อสู้ของคุณ';

  @override
  String get youWin => 'คุณชนะ!';

  @override
  String get youLose => 'คุณแพ้!';

  @override
  String get opponentDisconnected => 'คู่ต่อสู้ตัดการเชื่อมต่อ';

  @override
  String get opponentRanOutOfLives => 'คู่ต่อสู้หมดชีวิต';

  @override
  String get opponentGaveUp => 'คู่ต่อสู้ของคุณยอมแพ้';

  @override
  String get confirmEndCombat =>
      'คุณแน่ใจหรือไม่ว่าต้องการจบเกมนี้? คู่ต่อสู้ของคุณจะชนะ';

  @override
  String get youRanOutOfLives => 'คุณหมดชีวิต';

  @override
  String get doYouReadyForRestart => 'คุณพร้อมที่จะเริ่มใหม่หรือไม่?';

  @override
  String get notReady => 'ไม่พร้อม';

  @override
  String get you => 'คุณ';

  @override
  String get opponent => 'คู่ต่อสู้';

  @override
  String get youWillTakeFirst => 'คุณจะได้เริ่มก่อน!';

  @override
  String get opponentWillTakeFirst => 'คู่ต่อสู้จะเริ่มก่อน';

  @override
  String get advertisingRoomWaiting => 'กำลังประกาศห้อง! รอคู่ต่อสู้...';

  @override
  String get opponentJoinedReady =>
      'คู่ต่อสู้เข้าร่วมแล้ว! กดพร้อมเมื่อคุณเตรียมตัวเสร็จ';

  @override
  String get opponentReady => 'คู่ต่อสู้พร้อม!';

  @override
  String get bothPlayersReady => 'ผู้เล่นทั้งสองพร้อม!';

  @override
  String get searchingForHosts => 'กำลังค้นหาโฮสต์...';

  @override
  String connectingToHost(String hostName) {
    return 'กำลังเชื่อมต่อไปยัง $hostName...';
  }

  @override
  String get hostReady => 'โฮสต์พร้อม!';

  @override
  String get theHostIsReady => '✅ โฮสต์พร้อมแล้ว!';

  @override
  String get pressReadyWhenPrepared => 'กดพร้อมเมื่อคุณเตรียมตัวเสร็จ';

  @override
  String get yourOpponentIsReady => '✅ คู่ต่อสู้ของคุณพร้อมแล้ว!';

  @override
  String get gameIsStarting => 'เกมกำลังจะเริ่ม...';

  @override
  String get waitingForHostToSelectDifficulty => 'รอโฮสต์เลือกระดับความยาก...';

  @override
  String get failedToInitializeNearby =>
      'ไม่สามารถเริ่มต้น Nearby Connections ได้ โปรดอนุญาตสิทธิ์ตำแหน่งที่ตั้ง';

  @override
  String get nearbyNotInitialized => 'Nearby Connections ไม่ได้เริ่มต้น';

  @override
  String failedToStartAdvertising(String error) {
    return 'ไม่สามารถเริ่มการประกาศได้: $error';
  }

  @override
  String failedToSetReady(String error) {
    return 'ไม่สามารถตั้งค่าความพร้อมได้: $error';
  }

  @override
  String failedToStartGame(String error) {
    return 'ไม่สามารถเริ่มเกมได้: $error';
  }

  @override
  String get advertisingRoomStatus =>
      'กำลังประกาศห้อง...\nรอให้คู่ต่อสู้ค้นพบและเชื่อมต่อ';

  @override
  String get opponentConnectedStatus =>
      'คู่ต่อสู้เชื่อมต่อแล้ว!\nกดพร้อมเมื่อผู้เล่นทั้งสองพร้อม';

  @override
  String get bothPlayersReadyStatus => 'ผู้เล่นทั้งสองพร้อม! เริ่มเกม...';

  @override
  String get settingUpDifficulty => 'กำลังตั้งค่าความยากของเกม...';

  @override
  String get advertisingAs => 'ประกาศในชื่อ:';

  @override
  String get connectedViaNearby => 'เชื่อมต่อผ่าน Nearby';

  @override
  String get advertising => 'กำลังประกาศ...';

  @override
  String get selectHostToConnect => 'เลือกโฮสต์เพื่อเชื่อมต่อ';

  @override
  String availableHosts(int count) {
    return 'โฮสต์ที่พร้อมใช้งาน ($count)';
  }

  @override
  String get tapToConnect => 'แตะเพื่อเชื่อมต่อ';

  @override
  String get noHostsFoundNearby => 'ไม่พบโฮสต์ในบริเวณใกล้เคียง';

  @override
  String get makeSureFriendHosting =>
      'ตรวจสอบให้แน่ใจว่าเพื่อนกำลังโฮสต์อยู่\nและอุปกรณ์ทั้งสองอยู่ใกล้กัน';

  @override
  String get discovering => 'กำลังค้นพบ...';

  @override
  String get notDiscovering => 'ไม่ได้ค้นพบ';

  @override
  String get distanceWarning =>
      'ตรวจสอบให้แน่ใจว่าอุปกรณ์อยู่ห่างกันไม่เกิน 10 เมตร';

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
  String get tourButtonLabel => 'เริ่มทัวร์แนะนำ';

  @override
  String get tourWelcomeTitle => 'ยินดีต้อนรับสู่ NuCatch!';

  @override
  String get tourWelcomeDesc =>
      'ทัวร์สั้นๆ: เริ่มจาก**เมนู** แล้วตามด้วย**เกมฝึกเล่น**สั้นๆ\nข้ามได้ทุกเมื่อ';

  @override
  String get tourStartTitle => 'เริ่ม';

  @override
  String get tourStartDesc => 'แตะ **เริ่ม** เพื่อเลือกวิธีเล่น';

  @override
  String get tourInstantStartTitle => 'เริ่มทันที';

  @override
  String get tourInstantStartDesc =>
      'เข้าเกม**เล่นคนเดียว**ทันทีด้วยระดับความยากที่คุณเล่นครั้งล่าสุด';

  @override
  String get tourSoloTitle => 'เล่นได้สองแบบ';

  @override
  String get tourSoloDesc =>
      '**โหมดเล่นคนเดียว**: เล่นคนเดียวและทำลายสถิติของคุณ\n**โหมดต่อสู้**: ท้าเพื่อนที่อยู่ใกล้ผ่าน **Bluetooth** — คนหนึ่งสร้างห้อง อีกคนเข้าร่วม';

  @override
  String get tourCombatTitle => 'โหมดแบทเทิล - มัลติเพลเยอร์ผ่านบลูทูธ';

  @override
  String get tourCombatDesc =>
      '**โหมดแบทเทิล** ให้คุณสู้กับเพื่อนผ่าน **บลูทูธ**! **ผู้เล่น 2 คน** สลับกันแก้โจทย์ **ไม่ต้องใช้ไวไฟ**, แค่อยู่ในระยะ **10 เมตร**';

  @override
  String get tourCreateRoomTitle => 'โหมดแบทเทิล → สร้างห้อง';

  @override
  String get tourCreateRoomDesc =>
      '**สร้างห้อง** ทำให้คุณเป็น **โฮสต์** หลังอนุญาตการใช้บลูทูธ, รอให้เพื่อนเข้ามา, หลังจากนั้นให้คุณเลือก **ระดับความยาก** โดยเจ้าของห้องได้เล่นก่อน';

  @override
  String get tourJoinRoomTitle => 'โหมดแบทเทิล → เข้าร่วมห้อง';

  @override
  String get tourJoinRoomDesc =>
      '**เข้าร่วมห้อง** ทำให้คุณเป็น **ผู้มาเยือน**. กดสแกนห้องรอบๆและกดเข้าร่วม, แตะ **พร้อมเล่น** แล้วโฮสต์จะเลือกระดับ และคุณได้เล่นเป็นคนถัดไป';

  @override
  String get tourLeaderboardTitle => 'ยังมีอีกมาก';

  @override
  String get tourLeaderboardDesc =>
      '**คะแนนสูงสุด** แสดงอันดับ\n**การตั้งค่า** ใช้เปลี่ยนชื่อ ธีม เสียง และภาษา\n**เกี่ยวกับ** อธิบายกติกา\nต่อไป: **เกมฝึกเล่น**สั้นๆ!';

  @override
  String get tourSettingsTitle => 'ตั้งค่า';

  @override
  String get tourSettingsDesc =>
      'จัดการทุกอย่างตรงนี้! ทั้ง **ชื่อผู้ใช้**, **ธีม**, **เสียง**, **ภาษา** สามารถกดดูทัวร์นี้ได้ทุกเวลาในนี้';

  @override
  String get tourAboutTitle => 'History & Rules';

  @override
  String get tourAboutDesc =>
      'Read the legend behind the tower and the full rules of the game any time from here. That covers the menu! Tap **Next** to start a short **hands-on practice** — you\'ll try **Regular**, **Pick Right** and **Combat** modes with a guide on screen.';

  @override
  String get tourNext => 'ถัดไป';

  @override
  String get tourPrevious => 'ย้อนกลับ';

  @override
  String get tourSkip => 'ข้าม';

  @override
  String get tourFinish => 'สิ้นสุด';

  @override
  String get tourRestartFromSettings => 'เริ่มต้นทัวร์ใหม่';

  @override
  String get tourResetMessage => 'รีเซ็ตทัวร์แล้ว กลับไปที่เมนูหลัก.';

  @override
  String get tourRuleRegularWelcomeTitle => 'โหมดแบบคลาสสิก';

  @override
  String get tourRuleRegularWelcomeDesc =>
      'จดจำตัวเลข แล้วพิมพ์กลับก่อนหมดเวลา\nคุณมี **3 ชีวิต** — หากสูญเสียทั้งหมดเกมจะจบลง';

  @override
  String get tourRuleRegularLivesTitle => 'ชีวิตของคุณ';

  @override
  String get tourRuleRegularLivesDesc =>
      'คุณเริ่มต้นด้วย **3 ชีวิต** หากสูญเสียทั้งหมดเกมจะจบ — เล่นอย่างระมัดระวัง!';

  @override
  String get tourRuleRegularMemorizeTitle => 'จดจำให้ดี';

  @override
  String get tourRuleRegularMemorizeDesc =>
      'จับตาดูให้ดี — ตัวเลขจะกะพริบบนหน้าจอชั่วครู่ก่อนจะซ่อนไป';

  @override
  String get tourRuleRegularTypeBackTitle => 'พิมพ์กลับ';

  @override
  String get tourRuleRegularTypeBackDesc =>
      'ตอนนี้แตะตัวเลขที่คุณเพิ่งเห็นบนแป้นพิมพ์';

  @override
  String get tourRuleRegularScoringTitle => 'เยี่ยม!';

  @override
  String get tourRuleRegularScoringDesc => 'ตอบถูกต่อไปเพื่อสะสมคะแนน';

  @override
  String get tourRuleRegularScoringResult =>
      'คุณได้คะแนนแล้ว! ทุกคำตอบที่ถูกจะเพิ่มคะแนนของคุณ';

  @override
  String get tourRuleRegularTimerTitle => 'แข่งกับเวลา';

  @override
  String get tourRuleRegularTimerDesc =>
      'ดูแถบเวลา — หากหมดเวลาก่อนที่คุณจะพิมพ์เสร็จ คุณจะเสียชีวิต';

  @override
  String get tourRuleRegularTimerResult =>
      'หมดเวลา! การหมดเวลาจะทำให้คุณเสียชีวิต เหมือนกับการแตะผิด';

  @override
  String get tourRuleRegularResetTitle => 'ต้องการเริ่มใหม่?';

  @override
  String get tourRuleRegularResetDesc =>
      'แตะ **เริ่มใหม่** เพื่อข้ามความท้าทายที่ยากเพื่อรับคำถามใหม่ — แต่จะเสียหนึ่งชีวิตเสมอ';

  @override
  String get tourRuleRegularLevelUpTitle => 'อัปเลเวล';

  @override
  String get tourRuleRegularLevelUpDesc => 'ตอบถูกหลายๆ ตาแล้วคุณจะอัปเลเวล';

  @override
  String get tourRuleRegularLevelUpResult =>
      'อัปเลเวล! ตัวเลขจะยากขึ้นเล็กน้อยจากตรงนี้\nเคลียร์ระดับโดยไม่เสียชีวิตเพื่อรับ **ชีวิตโบนัส**';

  @override
  String get tourRuleRegularGameOverTitle => 'จบเกม';

  @override
  String get tourRuleRegularGameOverDesc =>
      'เมื่อเหลือเพียง 1 ชีวิต พลาดอีกครั้งเกมจะจบลงจริงๆ ดูสิว่าจะเกิดอะไรขึ้น';

  @override
  String get tourRuleRegularWrapUpTitle => 'นั่นคือแบบคลาสสิก!';

  @override
  String get tourRuleRegularWrapUpDesc =>
      'ตอนนี้มาลองโหมดเลือกคำตอบที่ถูก — วิธีเล่นที่แตกต่างออกไป';

  @override
  String get tourRulePickRightWelcomeTitle => 'เลือกคำตอบที่ถูก';

  @override
  String get tourRulePickRightWelcomeDesc =>
      'ที่นี่คุณไม่ต้องพิมพ์ — แตะ **คำตอบที่ถูกต้อง**\nตัวเลือกอื่นเป็นเพียงตัวลวง';

  @override
  String get tourRulePickRightOptionsTitle => 'เลือกอย่างชาญฉลาด';

  @override
  String get tourRulePickRightOptionsDesc =>
      'ข้อหนึ่งถูกต้อง — ที่เหลือเป็นตัวลวง';

  @override
  String get tourRulePickRightCorrectTitle => 'แตะให้ถูก';

  @override
  String get tourRulePickRightCorrectDesc => 'แตะปุ่มที่คุณคิดว่าถูกต้อง';

  @override
  String get tourRulePickRightCorrectResult => 'ถูกต้อง! คุณได้รับคะแนน';

  @override
  String get tourRulePickRightWrongTitle => 'อุ๊ย!';

  @override
  String get tourRulePickRightWrongDesc => 'ครั้งนี้ ลองแตะปุ่มอื่นดู';

  @override
  String get tourRulePickRightWrongResult =>
      'เลือกผิด — คำตอบที่ถูกต้องจะถูกเน้น และคุณสูญเสียชีวิต';

  @override
  String get tourRulePickRightTimerTitle => 'เวลาเร็วกว่า';

  @override
  String get tourRulePickRightTimerDesc =>
      'เวลาในโหมดเลือกคำตอบที่ถูกจะหมดเร็วมาก ดูว่าจะเกิดอะไรขึ้นถ้าคุณช้าไป';

  @override
  String get tourRulePickRightTimerResult =>
      'หมดเวลาอีกแล้ว — เมื่อไม่เหลือชีวิต นั่นคือจบเกม';

  @override
  String get tourRulePickRightWrapUpTitle => 'นั่นคือเลือกคำตอบที่ถูก!';

  @override
  String get tourRulePickRightWrapUpDesc =>
      'ตอนนี้มาลองโหมดต่อสู้ — ซึ่งคุณจะได้เล่นแข่งกับคู่ต่อสู้จริงๆ';

  @override
  String get tourRuleCombatWelcomeTitle => 'ยินดีต้อนรับสู่โหมดต่อสู้';

  @override
  String get tourRuleCombatWelcomeDesc =>
      'คุณและคู่ต่อสู้สลับตากันเล่น\nป้ายนี้แสดงว่า **ตาใคร** — ในฐานะโฮสต์ คุณได้เริ่มก่อน';

  @override
  String get tourRuleCombatTurnOrderTitle => 'ตาใคร?';

  @override
  String get tourRuleCombatTurnOrderDesc =>
      'ป้ายนี้แสดงว่าถึงตาใคร ในฐานะโฮสต์ คุณเริ่มก่อน';

  @override
  String get tourRuleCombatYourTurnTitle => 'ตาคุณ';

  @override
  String get tourRuleCombatYourTurnDesc => 'แตะตัวเลขที่แสดงเพื่อให้จบตาของคุณ';

  @override
  String get tourRuleCombatOpponentTurnTitle => 'ตาคู่ต่อสู้';

  @override
  String get tourRuleCombatOpponentTurnDesc =>
      'คราวนี้ดูให้ดี — คู่ต่อสู้ของคุณกำลังเล่น';

  @override
  String get tourRuleCombatOpponentTurnResult =>
      'คู่ต่อสู้ของคุณตอบถูก! ตาจะกลับมาที่คุณทันที';

  @override
  String get tourRuleCombatOpponentLifeLostTitle => 'เสียชีวิตหนึ่งชีวิต';

  @override
  String get tourRuleCombatOpponentLifeLostDesc =>
      'ดูว่าเกิดอะไรขึ้นเมื่อคู่ต่อสู้แตะผิด';

  @override
  String get tourRuleCombatOpponentLifeLostResult =>
      'คู่ต่อสู้เสียชีวิต — คุณจะเห็นจำนวนชีวิตของพวกเขาลดลง เหมือนกับของคุณ';

  @override
  String get tourRuleCombatTimerTitle => 'ทุกคนมีตัวจับเวลา';

  @override
  String get tourRuleCombatTimerDesc =>
      'ตัวจับเวลาของคุณทำงานเหมือนกันที่นี่ — พลาดแล้วคุณก็เสียชีวิตเช่นกัน';

  @override
  String get tourRuleCombatTimerResult =>
      'หมดเวลา! การเสียชีวิตในโหมดต่อสู้ทำงานเหมือนโหมดเล่นคนเดียว';

  @override
  String get tourRuleCombatWinTitle => 'ชัยชนะ!';

  @override
  String get tourRuleCombatWinDesc =>
      'ดูว่าเกิดอะไรขึ้นเมื่อคู่ต่อสู้ของคุณชีวิตหมด';

  @override
  String get tourRuleCombatWinResult =>
      'คุณชนะ! การทำให้ชีวิตคู่ต่อสู้หมดจะเป็นการจบเกมโดยที่คุณเป็นฝ่ายชนะ';

  @override
  String get tourRuleCombatWrapUpTitle => 'สอนเล่นเสร็จสิ้น!';

  @override
  String get tourRuleCombatWrapUpDesc =>
      'นั่นคือทั้งหมด — โหมดเล่นคนเดียว, เลือกคำตอบที่ถูก, และ โหมดต่อสู้ ขอให้โชคดี!';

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
  String get tourRuleLocalDuelWrapUpTitle => 'Tutorial Complete!';

  @override
  String get tourRuleLocalDuelWrapUpDesc =>
      'That\'s Pass & Play — grab a friend and share the screen. Good luck out there!';

  @override
  String get menuGreeting => 'ทดสอบความจำและทักษะคณิตศาสตร์ของคุณวันนี้!';

  @override
  String get accountSectionTitle => 'บัญชี';

  @override
  String get signInTitle => 'เข้าสู่ระบบ';

  @override
  String get signInSubtitle =>
      'เก็บคะแนนและอันดับของคุณไว้ — เข้าสู่ระบบเพื่อใช้ต่อบนเครื่องใหม่';

  @override
  String get signInWithGoogle => 'ดำเนินการต่อด้วย Google';

  @override
  String get signInWithApple => 'ดำเนินการต่อด้วย Apple';

  @override
  String get signOut => 'ออกจากระบบ';

  @override
  String signedInAs(String account) {
    return 'เข้าสู่ระบบเป็น $account';
  }

  @override
  String get playingAsGuest => 'กำลังเล่นแบบผู้เยี่ยมชม';

  @override
  String get signInAction => 'เข้าสู่ระบบ';

  @override
  String get linkSuccessMessage =>
      'เข้าสู่ระบบแล้ว คะแนนของคุณถูกบันทึกในบัญชีแล้ว';

  @override
  String get linkConflictTitle => 'บัญชีนี้ถูกใช้งานแล้ว';

  @override
  String get linkConflictMessage =>
      'บัญชีนี้มีอยู่แล้ว การสลับไปใช้จะทิ้งคะแนนผู้เยี่ยมชมปัจจุบันไว้';

  @override
  String get linkConflictSwitch => 'สลับบัญชี';

  @override
  String get authError => 'เข้าสู่ระบบไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get authErrorCancelled => 'ยกเลิกการเข้าสู่ระบบแล้ว';

  @override
  String get authErrorNetwork =>
      'ไม่มีการเชื่อมต่อ โปรดตรวจสอบเครือข่ายแล้วลองใหม่';

  @override
  String get authErrorCredentialRejected =>
      'การเข้าสู่ระบบถูกปฏิเสธ โปรดลองอีกครั้ง';

  @override
  String get authErrorProviderDisabled => 'วิธีเข้าสู่ระบบนี้ยังไม่พร้อมใช้งาน';

  @override
  String get authErrorAppleUnavailable =>
      'ไม่รองรับการเข้าสู่ระบบด้วย Apple บนอุปกรณ์นี้';

  @override
  String get authErrorTooManyRequests =>
      'พยายามหลายครั้งเกินไป โปรดรอสักครู่แล้วลองใหม่';

  @override
  String get authErrorAlreadyLinked => 'บัญชีนี้เชื่อมโยงไว้แล้ว';

  @override
  String get authErrorAccountDisabled => 'บัญชีนี้ถูกปิดใช้งาน';

  @override
  String get authErrorAccountExistsDifferentCredential =>
      'อีเมลนี้ถูกใช้กับวิธีเข้าสู่ระบบอื่นแล้ว';

  @override
  String get authErrorLinkConflict => 'บัญชีนี้เป็นของผู้ใช้รายอื่นแล้ว';

  @override
  String get opponentPausedTitle => 'คู่แข่งหยุดชั่วคราว';

  @override
  String get opponentPausedBody =>
      'คู่แข่งพับหรือปิดโทรศัพท์ รอบจะเล่นต่อเมื่อกลับมา';

  @override
  String get opponentAwayTooLongBody =>
      'คู่แข่งไม่อยู่นานกว่าหนึ่งนาทีแล้ว รับชัยชนะ หรือรอต่อ';

  @override
  String get claimWin => 'รับชัยชนะ';

  @override
  String get opponentWasAway => 'คู่แข่งไม่อยู่นานเกินไป';

  @override
  String get youWereAway => 'คุณไม่อยู่นานเกินไป';

  @override
  String get tourChapterRegular => 'แบบคลาสสิก';

  @override
  String get tourRuleRegularTypeBackResult => 'ถูกต้อง — ได้ **คะแนน** แล้ว!';

  @override
  String get name => 'Name';

  @override
  String get fontSize => 'Font size';

  @override
  String get theme => 'ธีม';

  @override
  String get themeTealGlow => 'ทีลโกลว์';

  @override
  String get themeNeonArcade => 'นีออนอาเขต';

  @override
  String get themeClayToy => 'ของเล่นดินเหนียว';

  @override
  String get themeCosmic => 'จักรวาล';

  @override
  String get themeRetroPixel => 'พิกเซลเรโทร';

  @override
  String get themeBoldSwiss => 'สวิสหนา';

  @override
  String get themeDoodleNotebook => 'สมุดขีดเขียน';

  @override
  String get themeHoloHud => 'โฮโลฮัด';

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
}
