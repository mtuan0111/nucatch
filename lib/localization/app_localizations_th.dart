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
  String get welcome => 'ยินดีต้อนรับ!';

  @override
  String get tagline => 'ทดสอบความจำและทักษะคณิตศาสตร์ของคุณวันนี้!';

  @override
  String get start => 'เริ่ม';

  @override
  String get topScore => 'คะแนนสูงสุด';

  @override
  String get settings => 'ตั้งค่า';

  @override
  String get about => 'เกี่ยวกับ';

  @override
  String get exit => 'ออก';

  @override
  String version(String version) {
    return 'เวอร์ชัน: $version';
  }

  @override
  String get best => 'ดีที่สุด';

  @override
  String get bestCombo => 'คอมโบสูงสุด';

  @override
  String get level => 'เลเวล';

  @override
  String get catchIt => 'จับมัน!';

  @override
  String get score => 'คะแนน';

  @override
  String get gameOver => 'เกมจบ';

  @override
  String get answerWas => 'คำตอบที่ถูกคือ';

  @override
  String get anonymous => 'ไม่ระบุชื่อ';

  @override
  String get playAgain => 'เล่นอีกครั้ง';

  @override
  String get difficultySetting => 'ตั้งค่าความยาก';

  @override
  String get paused => 'หยุดชั่วคราว';

  @override
  String get resume => 'เล่นต่อ';

  @override
  String get sound => 'เสียง';

  @override
  String get settingsMusic => 'เพลง';

  @override
  String get settingsSectionProfile => 'โปรไฟล์';

  @override
  String get settingsSectionLook => 'รูปลักษณ์';

  @override
  String get settingsSectionSound => 'เสียงและการสัมผัส';

  @override
  String get settingsSectionPlay => 'การเล่น';

  @override
  String get settingsSectionLeaderboard => 'กระดานผู้นำ';

  @override
  String get settingsSectionHelp => 'ความช่วยเหลือ';

  @override
  String get settingsLeaderboardRows => 'จำนวนแถวกระดานผู้นำ';

  @override
  String get vibrate => 'การสั่น';

  @override
  String get restart => 'เริ่มใหม่';

  @override
  String get mainMenu => 'เมนูหลัก';

  @override
  String get difficultySub => 'เลือกระดับความยากของตัวเลข';

  @override
  String get easy => 'ง่าย';

  @override
  String get medium => 'ปานกลาง';

  @override
  String get hard => 'ยาก';

  @override
  String get extreme => 'โหดสุด';

  @override
  String get pickRightDesc => 'เลือกคำตอบที่ถูกต้อง';

  @override
  String get noScoresYet => 'ยังไม่มีคะแนน — รอบแรกของคุณจะแสดงที่นี่';

  @override
  String get lastPlayedLabel => 'เล่นล่าสุด';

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
  String get combatLocalDuel => 'ผ่านเครื่องแล้วเล่น';

  @override
  String get combatLocalDuelDescription =>
      'สองผู้เล่น เครื่องเดียว — แบ่งหน้าจอแล้วประชันกันแบบเคียงข้าง';

  @override
  String get localDuelPlayer1 => 'ผู้เล่น 1';

  @override
  String get localDuelPlayer2 => 'ผู้เล่น 2';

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
  String get soundOn => 'เปิดเสียง';

  @override
  String get menuTitle => 'เมนู';

  @override
  String get returnToMenu => 'กลับไปที่เมนู';

  @override
  String get readyPlayAgain => 'พร้อม – เล่นอีกครั้ง';

  @override
  String get readyLabel => 'พร้อม';

  @override
  String get waitingLabel => 'กำลังรอ';

  @override
  String get connectedViaBluetooth => 'เชื่อมต่อผ่านบลูทูธ';

  @override
  String connectingTo(String name) {
    return 'กำลังเชื่อมต่อกับ $name...';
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
  String get tourAboutTitle => 'ประวัติและกฎ';

  @override
  String get tourAboutDesc =>
      'อ่านตำนานเบื้องหลังหอคอยและกฎทั้งหมดของเกมได้ทุกเมื่อจากที่นี่ เท่านี้ก็ครบสำหรับเมนูแล้ว! แตะ **ถัดไป** เพื่อเริ่ม**ฝึกปฏิบัติ**สั้น ๆ — คุณจะได้ลองโหมด **ปกติ**, **เลือกให้ถูก** และ **ต่อสู้** พร้อมคำแนะนำบนหน้าจอ';

  @override
  String get tourNext => 'ถัดไป';

  @override
  String get tourPrevious => 'ย้อนกลับ';

  @override
  String get tourSkip => 'ข้าม';

  @override
  String get tourFinish => 'สิ้นสุด';

  @override
  String get tourPlay => 'เล่น';

  @override
  String get tourDone => 'เสร็จแล้ว';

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
      'คุณเข้าใจพื้นฐานแล้ว\nแตะ **เล่น** เพื่อเริ่มรอบจริง — ขอให้โชคดี!';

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
      'แตะ **เล่น** เพื่อเริ่มรอบเลือกคำตอบที่ถูกจริง — ขอให้โชคดี!';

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
  String get tourRuleCombatWrapUpTitle => 'นั่นคือโหมดต่อสู้!';

  @override
  String get tourRuleCombatWrapUpDesc =>
      'หากจะดวลจริง ให้คนหนึ่งแตะ **สร้างห้อง** และอีกคนแตะ **เข้าร่วมห้อง** ขอให้โชคดี!';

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
  String get tourRuleLocalDuelWrapUpTitle => 'นั่นคือผ่านเครื่องแล้วเล่น!';

  @override
  String get tourRuleLocalDuelWrapUpDesc =>
      'ชวนเพื่อนมาแล้วแชร์หน้าจอกัน ขอให้โชคดี!';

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
  String get name => 'ชื่อ';

  @override
  String get fontSize => 'ขนาดตัวอักษร';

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
  String get volume => 'ระดับเสียง';

  @override
  String get language => 'ภาษา';

  @override
  String get thankYou => 'ขอบคุณที่เล่น';

  @override
  String get authorName => 'ผู้สร้าง';

  @override
  String get appUpdates => 'การอัปเดตแอป';

  @override
  String get checkForUpdates => 'ตรวจสอบการอัปเดต';

  @override
  String get tapToCheckUpdates => 'แตะปุ่มด้านล่างเพื่อตรวจสอบการอัปเดตแอป';

  @override
  String get checkingForUpdates => 'กำลังตรวจสอบการอัปเดต...';

  @override
  String get usingLatestVersion => 'คุณใช้เวอร์ชันล่าสุดอยู่แล้ว!';

  @override
  String newVersionAvailable(String version, String forceMessage) {
    return 'มีเวอร์ชันใหม่ $version พร้อมใช้งาน! $forceMessage';
  }

  @override
  String get thisUpdateRequired => 'จำเป็นต้องอัปเดตนี้';

  @override
  String unableToCheckUpdates(String error) {
    return 'ไม่สามารถตรวจสอบการอัปเดตได้ $error';
  }

  @override
  String get tryAgainLater => 'กรุณาลองใหม่อีกครั้งในภายหลัง';

  @override
  String get updatePostponed => 'มีการอัปเดตแต่ถูกเลื่อนไว้';

  @override
  String get connectWithUs => 'ติดต่อเรา';

  @override
  String get share => 'แชร์';

  @override
  String get comboWordNotBad => 'ไม่เลว';

  @override
  String get comboWordGood => 'ดี';

  @override
  String get comboWordGreat => 'เยี่ยม';

  @override
  String get comboWordPerfect => 'เพอร์เฟกต์';

  @override
  String get comboWordUnreal => 'เหลือเชื่อ';

  @override
  String levelUpLabel(int level) {
    return 'เลเวล $level';
  }

  @override
  String get levelUpDigitHint => '+1 หลัก';

  @override
  String bestRunLabel(int score) {
    final intl.NumberFormat scoreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String scoreString = scoreNumberFormat.format(score);

    return 'ดีที่สุด $scoreString';
  }

  @override
  String bestRunAhead(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '+$pointsString';
  }

  @override
  String get newBestLabel => 'สถิติใหม่';

  @override
  String bestRunSemantics(int score, int percent) {
    final intl.NumberFormat scoreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String scoreString = scoreNumberFormat.format(score);

    return 'ดีที่สุด $scoreString $percent เปอร์เซ็นต์';
  }

  @override
  String bestRunAheadSemantics(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'นำสถิติของคุณอยู่ $pointsString';
  }

  @override
  String get themeChristmasNewYear => 'คริสต์มาสและปีใหม่';

  @override
  String get themeLunarNewYear => 'ตรุษจีน';

  @override
  String get themeGalleryTitle => 'ธีม';

  @override
  String get themeGallerySeasonal => 'ตามฤดูกาล';

  @override
  String get themeStatusInSeason => 'ช่วงนี้';

  @override
  String get themeApply => 'ใช้ธีมนี้';

  @override
  String get themeGalleryBack => 'กลับ';

  @override
  String themeSeasonBanner(String season, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$season มีถึงวันที่ $dateString เลือกธีมที่ชอบได้เลย ธีมที่คุณเลือกจะอยู่จนถึงฤดูกาลถัดไป';
  }

  @override
  String themeCardSelected(String theme) {
    return 'ธีม $theme เลือกอยู่';
  }

  @override
  String themeCardNotSelected(String theme) {
    return 'ธีม $theme ไม่ได้เลือก';
  }

  @override
  String get reduceMotion => 'ลดการเคลื่อนไหว';

  @override
  String get reduceMotionHint =>
      'เอฟเฟกต์ พื้นหลัง และการเปลี่ยนฉากที่นิ่งขึ้น';

  @override
  String get keypadLayout => 'แป้นตัวเลข';

  @override
  String get keypadLayoutPhone => 'โทรศัพท์ (1-2-3)';

  @override
  String get keypadLayoutCalculator => 'เครื่องคิดเลข (7-8-9)';

  @override
  String get keypadSwapKeys => 'สลับปุ่มสุ่มกับหยุดชั่วคราว';

  @override
  String get stepNudgeReady => 'พร้อมสำหรับระดับนี้';

  @override
  String get stepNudgeWarmUp => 'วอร์มอัพที่นี่';

  @override
  String get progressTitle => 'ความก้าวหน้าของคุณ';

  @override
  String progressNeedRuns(String count, String mode) {
    return 'เล่น $mode ให้ครบ $count รอบ แล้วแนวโน้มของคุณจะแสดงที่นี่';
  }

  @override
  String progressAverage(String avg) {
    return 'ค่าเฉลี่ย 5 เกมล่าสุด: $avg';
  }

  @override
  String progressAverageUp(String avg, String delta) {
    return 'ค่าเฉลี่ย 5 เกมล่าสุด: $avg (เพิ่มขึ้น $delta จาก 5 เกมก่อนหน้า)';
  }

  @override
  String progressAverageDown(String avg, String delta) {
    return 'ค่าเฉลี่ย 5 เกมล่าสุด: $avg (ลดลง $delta จาก 5 เกมก่อนหน้า)';
  }

  @override
  String get handicapTitle => 'แต้มต่อ';

  @override
  String get handicapNone => 'ไม่มี';

  @override
  String handicapSeconds(String seconds) {
    return '+$seconds วิ';
  }

  @override
  String get sprintTitle => 'สปรินต์ · 60 วิ';

  @override
  String get sprintDescription => 'คุณแก้ได้กี่ข้อภายในหนึ่งนาที?';

  @override
  String sprintBestLine(String n) {
    return 'ดีที่สุด: $n';
  }

  @override
  String get sprintTimeLabel => 'เวลา';

  @override
  String get reactNice => 'เยี่ยม!';

  @override
  String get reactWow => 'ว้าว';

  @override
  String get reactClose => 'เฉียดมาก';

  @override
  String get reactGg => 'GG';

  @override
  String get reactOpen => 'ตอบสนอง';

  @override
  String get reactMute => 'ปิดเสียงการตอบสนอง';

  @override
  String get reactUnmute => 'แสดงการตอบสนอง';

  @override
  String get missKeepGoing => 'ไม่ใช่ตัวนั้น — ไปต่อเลย';

  @override
  String missSoCloseAnswer(String answer) {
    return 'เกือบแล้ว! คำตอบคือ $answer';
  }

  @override
  String missAnswerWas(String answer) {
    return 'คำตอบคือ $answer';
  }

  @override
  String get colourSafe => 'สีที่เหมาะกับผู้ที่ตาบอดสี';

  @override
  String get colourSafeHint => 'สีน้ำเงินคือถูก สีส้มคือผิด';

  @override
  String get feedbackCorrect => 'ถูกต้อง';

  @override
  String get feedbackWrong => 'ผิด';

  @override
  String get pacePaceLabel => 'ความเร็ว';

  @override
  String pacePerAnswer(String s) {
    return '$s วิ / คำตอบ';
  }

  @override
  String pacePerPick(String s) {
    return '$s วิ / ตัวเลือก';
  }

  @override
  String paceFaster(String s) {
    return 'เร็วกว่าปกติ $s วิ';
  }

  @override
  String paceSlower(String s) {
    return 'ช้ากว่าปกติ $s วิ';
  }

  @override
  String get paceAboutUsual => 'ใกล้เคียงกับปกติ';

  @override
  String paceNeedMore(int n, String difficulty) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'เล่น$difficultyอีก $n รอบเพื่อดูความเร็วปกติของคุณ',
      one: 'เล่น$difficultyอีก 1 รอบเพื่อดูความเร็วปกติของคุณ',
    );
    return '$_temp0';
  }

  @override
  String difficultyCardEasy(int seconds) {
    return 'พิมพ์ตัวเลข · ตาละ $seconds วิ';
  }

  @override
  String difficultyCardMedium(int seconds) {
    return 'บวกและลบ · $seconds วิ';
  }

  @override
  String difficultyCardHard(int seconds) {
    return 'คูณและหาร · $seconds วิ';
  }

  @override
  String difficultyCardExtreme(int seconds) {
    return 'รวมทุกแบบ · $seconds วิ';
  }

  @override
  String get playARound => 'เล่นหนึ่งรอบ';

  @override
  String continueWith(String mode) {
    return 'เล่นต่อ · $mode';
  }

  @override
  String get connectionHelpPermissionMessage =>
      'NuCatch ต้องได้รับอนุญาตให้ใช้บลูทูธเพื่อค้นหาผู้เล่นที่อยู่ใกล้ๆ';

  @override
  String get connectionHelpCouldNotConnectMessage =>
      'เชื่อมต่อไม่สำเร็จ ลองตรวจดูว่าเปิดบลูทูธอยู่ แล้วลองอีกครั้ง';

  @override
  String get connectionHelpOpenSettings => 'เปิดการตั้งค่า';

  @override
  String get connectionHelpTryAgain => 'ลองอีกครั้ง';

  @override
  String get connectionHelpPlayPassAndPlay => 'เล่นแบบผ่านเครื่องแล้วเล่นแทน';

  @override
  String get combatHostWaitingHint =>
      'ชวนเพื่อนที่อยู่ใกล้ๆ เปิด ต่อสู้ > เข้าร่วม บนโทรศัพท์ของเขา';

  @override
  String get breatherNudgeLine =>
      'เล่นได้เยี่ยมเลย! ลองยืดเส้นยืดสายสักนาทีไหม?';

  @override
  String get breatherTakeBreak => 'พักสักหน่อย';

  @override
  String get smallWinFirstRun => 'จบรอบแรกแล้ว เริ่มต้นได้ดี!';

  @override
  String get smallWinFirstMedium => 'รอบปานกลางครั้งแรก ก้าวขึ้นอีกขั้น!';

  @override
  String get smallWinFirstHard => 'รอบยากครั้งแรก กล้ามาก!';

  @override
  String get smallWinFirstExtreme => 'รอบสุดโหดครั้งแรก น่าประทับใจ!';

  @override
  String get smallWinFirstSprint => 'จบสปรินต์ครั้งแรก มือไวมาก!';

  @override
  String get smallWinFirstCombo => 'ถูกติดกัน 5 ข้อเป็นครั้งแรก จังหวะดีมาก!';

  @override
  String get hintLampLabel => 'แสดงตัวเลขหลักแรก (ได้คะแนนครึ่งเดียว)';

  @override
  String get hintLampUsedLabel => 'ใช้คำใบ้กับตัวเลขนี้แล้ว';

  @override
  String get playerBadgeRowTitle => 'ป้ายผู้เล่น';

  @override
  String get playerBadgeRowNotSet => 'ยังไม่ได้ตั้ง';

  @override
  String get playerBadgeEditorTitle =>
      'เลือกชื่อเล่นและสัญลักษณ์ ข้อมูลจะอยู่ในเครื่องนี้เท่านั้น';

  @override
  String get playerBadgeNameHint => 'ชื่อเล่น';

  @override
  String get playerBadgeSave => 'บันทึก';

  @override
  String get playerBadgeClear => 'ล้าง';

  @override
  String playerBadgeGlyphLabel(int number) {
    return 'สัญลักษณ์ $number';
  }

  @override
  String get forfeitTapAgain => 'แตะอีกครั้งเพื่อยอมแพ้';

  @override
  String get leaveTapAgain => 'แตะอีกครั้งเพื่อออก';

  @override
  String gameOverScoreWithLevel(int level) {
    return 'คะแนน · เลเวล $level';
  }

  @override
  String numberRingSemantics(String value) {
    return 'ตัวเลข $value';
  }

  @override
  String get keyShuffleSemantics => 'สุ่ม';

  @override
  String get keyBackToMenuSemantics => 'กลับไปที่เมนู';

  @override
  String get keyPauseSemantics => 'หยุดชั่วคราว';

  @override
  String get keySubmitSemantics => 'ส่งคำตอบ';

  @override
  String get keypadSemantics => 'แป้นตัวเลข';

  @override
  String get keypadLeftSemantics => 'แป้นตัวเลขซ้าย';

  @override
  String get keypadRightSemantics => 'แป้นตัวเลขขวา';

  @override
  String get levelProgressSemantics => 'ความคืบหน้าของเลเวล';

  @override
  String livesCountSemantics(int current, int total) {
    return 'ชีวิต $current จาก $total';
  }

  @override
  String starsCountSemantics(int current, int total) {
    return 'ดาว $current จาก $total';
  }

  @override
  String seriesScore(int wins, int losses) {
    return 'ซีรีส์ $wins – $losses';
  }
}
