// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'new_flutter_template';

  @override
  String get instantStart => '即时开始';

  @override
  String get welcome => '欢迎！';

  @override
  String get tagline => '今天就来测试你的记忆力和数学能力吧！';

  @override
  String get start => '开始';

  @override
  String get topScore => '最高分';

  @override
  String get settings => '设置';

  @override
  String get about => '关于';

  @override
  String get exit => '退出';

  @override
  String version(String version) {
    return '版本: $version';
  }

  @override
  String get best => '最佳';

  @override
  String get bestCombo => '最佳连击';

  @override
  String get level => '等级';

  @override
  String get catchIt => '抓住它！';

  @override
  String get score => '分数';

  @override
  String get gameOver => '游戏结束';

  @override
  String get answerWas => '正确答案是';

  @override
  String get anonymous => '匿名';

  @override
  String get playAgain => '再玩一次';

  @override
  String get difficultySetting => '难度设置';

  @override
  String get paused => '已暂停';

  @override
  String get resume => '继续';

  @override
  String get sound => '音效';

  @override
  String get settingsMusic => '音乐';

  @override
  String get settingsSectionProfile => '个人资料';

  @override
  String get settingsSectionLook => '外观';

  @override
  String get settingsSectionSound => '声音与触感';

  @override
  String get settingsSectionPlay => '游戏';

  @override
  String get settingsSectionLeaderboard => '排行榜';

  @override
  String get settingsSectionHelp => '帮助';

  @override
  String get settingsLeaderboardRows => '排行榜行数';

  @override
  String get vibrate => '震动';

  @override
  String get restart => '重新开始';

  @override
  String get mainMenu => '主菜单';

  @override
  String get difficultySub => '选择数字的难度';

  @override
  String get easy => '简单';

  @override
  String get medium => '中等';

  @override
  String get hard => '困难';

  @override
  String get extreme => '极限';

  @override
  String get pickRightDesc => '选择正确答案';

  @override
  String get noScoresYet => '暂无分数记录——你的第一局成绩会显示在这里。';

  @override
  String get lastPlayedLabel => '上次游玩';

  @override
  String get selectLevel => '选择等级';

  @override
  String get selectLevelMessage => '选择你想玩的等级。等级越高，难度越大。';

  @override
  String get yourScoreIs => '你当前的分数是';

  @override
  String get theCorrectIs => '正确答案是';

  @override
  String get whichOneIsCorrect => '哪个是正确的？';

  @override
  String get numberOfTopScores => '排行榜数量';

  @override
  String get onlyShowMyRecorded => '仅显示我的记录';

  @override
  String get introductionContent =>
      'NuCatch 是一款有趣且引人入胜的益智游戏，旨在提高你的记忆力和注意力。挑战自己在短时间内快速捕捉数字，帮助你记住 OTP、电话号码、生日等内容。享受体验并提升你的记忆力！';

  @override
  String messageShareIntroWIthUsername(String username, String profileUrl) {
    return '与 $username 一起加入 #NuCatch！现在在 $profileUrl 探索它';
  }

  @override
  String messageShareIntro(String profileUrl) {
    return '现在在 $profileUrl 探索 #NuCatch';
  }

  @override
  String get messageSharePlayedLeaderSubject => '#NuCatch 体验';

  @override
  String messageSharePlayedLeaderSubjectWithUsername(String username) {
    return '与 $username 在 #NuCatch 的体验';
  }

  @override
  String messageSharePlayedLeaderBody(
      String username, num point, String timeCreated) {
    return '$username 在 $timeCreated 获得了 $point 分。快来和 $username 一起加入 #NuCatch 吧！！';
  }

  @override
  String messageSharePlayedLeaderBodyAnonymousBody(
      num point, String timeCreated) {
    return '一位玩家在 $timeCreated 获得了 $point 分。现在加入 #NuCatch！！';
  }

  @override
  String get restartGame => '重新开始游戏';

  @override
  String get confirmRestart => '您确定要重新启动游戏吗？';

  @override
  String get insertedSuccess => '成功记录你的回合';

  @override
  String get insertedFailed => '记录你的回合失败';

  @override
  String get scanQrToViewDetails => '扫描二维码查看详情';

  @override
  String get difficultyEasyDescription => '生成一个随机数，难度略有增加，适合简单的挑战。';

  @override
  String get difficultyMediumDescription => '生成一个加减法计算表达式，难度适中。';

  @override
  String get difficultyHardDescription => '创建一个乘除法计算表达式，难度较高。';

  @override
  String get difficultyExtremeDescription =>
      '随机会生成复杂的加减法计算、更高等级的随机数或乘除法计算，带来最具挑战性的体验。';

  @override
  String get pickRightDescription => '选择正确的等式！ 极速反应的5秒限时游戏。';

  @override
  String get difficultyEasyTitle => '简单模式';

  @override
  String get difficultyMediumTitle => '中等模式';

  @override
  String get difficultyHardTitle => '困难模式';

  @override
  String get difficultyExtremeTitle => '极限模式';

  @override
  String get pickRightTitle => '选出正确答案';

  @override
  String get confirmChangeDifficulty => '你的回合将被重置。你确定要更改难度吗？';

  @override
  String get no_turn_yet => '暂无记录';

  @override
  String get daily => '一天内';

  @override
  String get dailyDescription => '基于今天记录的回合排名。';

  @override
  String get weekly => '一周内';

  @override
  String get weeklyDescription => '基于过去 7 天记录的回合排名。';

  @override
  String get allTime => '所有时间';

  @override
  String get allTimeDescription => '基于所有记录的回合排名。';

  @override
  String tapTimerTooltip(
      int totalSeconds, int halfSeconds, int quarterSeconds) {
    return '你有 $totalSeconds 秒的时间点击一个数字。进度条会随着时间流逝改变颜色：绿色（超过 $halfSeconds秒），橙色（$quarterSeconds-$halfSeconds秒），红色（少于 $quarterSeconds秒）。';
  }

  @override
  String get selectPlayMode => '选择游戏模式';

  @override
  String get soloMode => '单人模式';

  @override
  String get soloModeDescription => '独自游玩并挑战自己打破最高分';

  @override
  String get combatMode => '对战模式';

  @override
  String get combatModeDescription => '通过蓝牙连接与另一位玩家一起游玩并轮流操作';

  @override
  String get createRoom => '创建房间';

  @override
  String get createRoomDescription => '主持一个新游戏并等待另一位玩家加入';

  @override
  String get joinRoom => '加入房间';

  @override
  String get joinRoomDescription => '输入房间代码以加入现有游戏';

  @override
  String get combatLocalDuel => '传递对战';

  @override
  String get combatLocalDuelDescription => '两名玩家，一台设备 — 分屏并肩对战';

  @override
  String get localDuelPlayer1 => '玩家1';

  @override
  String get localDuelPlayer2 => '玩家2';

  @override
  String get hostRoom => '房主房间';

  @override
  String get roomCode => '房间代码';

  @override
  String get shareCodeWithPlayer => '与另一位玩家分享此代码';

  @override
  String get enterRoomCode => '输入房间代码';

  @override
  String get connect => '连接';

  @override
  String get searchingForPlayers => '正在搜索玩家...';

  @override
  String pairedWith(String playerName) {
    return '已与 $playerName 配对！';
  }

  @override
  String get bluetoothPermissionRequired => '需要蓝牙权限';

  @override
  String get bluetoothPermissionMessage => '对战模式需要蓝牙权限才能与其他玩家连接。请在设备设置中授予蓝牙权限。';

  @override
  String get bluetoothPermissionPermanentlyDeniedMessage =>
      '蓝牙权限已被永久拒绝。要使用对战模式，你需要在设备设置中启用蓝牙权限。\n\n请前往设置 > NuCatch > 权限并启用蓝牙。';

  @override
  String get bluetoothDisabled => '蓝牙已禁用';

  @override
  String get bluetoothDisabledMessage => '对战模式需要启用蓝牙。请在设备设置中启用蓝牙。';

  @override
  String get grantPermission => '授予权限';

  @override
  String get checkAgain => '再次检查';

  @override
  String get openSettings => '打开设置';

  @override
  String get yourTurn => '你的回合';

  @override
  String get opponentTurn => '对手的回合';

  @override
  String get waitingForOpponent => '等待对手...';

  @override
  String get watchingOpponent => '观看你的对手';

  @override
  String get youWin => '你赢了！';

  @override
  String get youLose => '你输了！';

  @override
  String get opponentDisconnected => '对手已断开连接';

  @override
  String get opponentRanOutOfLives => '对手耗尽了生命';

  @override
  String get opponentGaveUp => '你的对手放弃了';

  @override
  String get confirmEndCombat => '你确定要结束这场游戏吗？你的对手将获胜。';

  @override
  String get youRanOutOfLives => '你耗尽了生命';

  @override
  String get doYouReadyForRestart => '你准备好开始了吗？';

  @override
  String get notReady => '未准备好';

  @override
  String get you => '你';

  @override
  String get opponent => '对手';

  @override
  String get youWillTakeFirst => '你将先行！';

  @override
  String get opponentWillTakeFirst => '对手将先行';

  @override
  String get advertisingRoomWaiting => '房间广播中！等待对手...';

  @override
  String get opponentJoinedReady => '对手已加入！准备好后请按“准备”。';

  @override
  String get opponentReady => '对手已准备！';

  @override
  String get bothPlayersReady => '双方已准备！';

  @override
  String get searchingForHosts => '正在搜索房主...';

  @override
  String connectingToHost(String hostName) {
    return '正在连接到 $hostName...';
  }

  @override
  String get hostReady => '房主已准备！';

  @override
  String get theHostIsReady => '✅ 房主已准备！';

  @override
  String get pressReadyWhenPrepared => '准备好开始后请按“准备”。';

  @override
  String get yourOpponentIsReady => '✅ 你的对手已准备！';

  @override
  String get gameIsStarting => '游戏即将开始...';

  @override
  String get waitingForHostToSelectDifficulty => '等待房主选择难度...';

  @override
  String get failedToInitializeNearby => '无法初始化 Nearby Connections。请授予位置权限。';

  @override
  String get nearbyNotInitialized => 'Nearby Connections 未初始化';

  @override
  String failedToStartAdvertising(String error) {
    return '开始广播失败：$error';
  }

  @override
  String failedToSetReady(String error) {
    return '设置准备状态失败：$error';
  }

  @override
  String failedToStartGame(String error) {
    return '开始游戏失败：$error';
  }

  @override
  String get advertisingRoomStatus => '房间广播中...\n等待对手发现并连接。';

  @override
  String get opponentConnectedStatus => '对手已连接！\n双方准备好后请按“准备”。';

  @override
  String get bothPlayersReadyStatus => '双方已准备！开始游戏...';

  @override
  String get settingUpDifficulty => '正在设置游戏难度...';

  @override
  String get advertisingAs => '广播名称：';

  @override
  String get connectedViaNearby => '通过 Nearby 连接';

  @override
  String get advertising => '广播中...';

  @override
  String get selectHostToConnect => '选择房主连接';

  @override
  String availableHosts(int count) {
    return '可用房主 ($count)';
  }

  @override
  String get tapToConnect => '点击连接';

  @override
  String get noHostsFoundNearby => '附近未找到房主';

  @override
  String get makeSureFriendHosting => '确保朋友正在主持\n且两台设备距离较近';

  @override
  String get discovering => '正在发现...';

  @override
  String get notDiscovering => '未在发现';

  @override
  String get distanceWarning => '请确保设备距离在 10 米以内';

  @override
  String get soundOn => '音效开启';

  @override
  String get menuTitle => '菜单';

  @override
  String get returnToMenu => '返回菜单';

  @override
  String get readyPlayAgain => '准备就绪 – 再玩一次';

  @override
  String get readyLabel => '准备就绪';

  @override
  String get waitingLabel => '等待中';

  @override
  String get connectedViaBluetooth => '已通过蓝牙连接';

  @override
  String connectingTo(String name) {
    return '正在连接到$name...';
  }

  @override
  String get tourButtonLabel => '开始教程';

  @override
  String get tourWelcomeTitle => '欢迎来到 NuCatch！';

  @override
  String get tourWelcomeDesc => '快速导览：先看**菜单**，再来一局简短的**练习游戏**。\n你可以随时跳过。';

  @override
  String get tourStartTitle => '开始';

  @override
  String get tourStartDesc => '点击**开始**，选择你想要的玩法。';

  @override
  String get tourInstantStartTitle => '即时开始';

  @override
  String get tourInstantStartDesc => '以上次的难度直接开始一局**单人**游戏。';

  @override
  String get tourSoloTitle => '两种玩法';

  @override
  String get tourSoloDesc =>
      '**单人模式**：独自挑战，刷新你的最高分。\n**对战模式**：通过**蓝牙**挑战身边的朋友——一人创建房间，另一人加入。';

  @override
  String get tourCombatTitle => '战斗模式 - 蓝牙对战';

  @override
  String get tourCombatDesc =>
      '**战斗模式**允许您通过**蓝牙**与朋友对决！**两名玩家**轮流解算术题 - **无需WiFi**，只需保持在**10米**范围内。';

  @override
  String get tourCreateRoomTitle => '战斗模式 → 创建房间';

  @override
  String get tourCreateRoomDesc =>
      '**创建房间**让您成为**主机**。授予**蓝牙权限**后，您将等待客人加入，然后选择**难度级别**。作为主机，您先玩。';

  @override
  String get tourJoinRoomTitle => '战斗模式 → 加入房间';

  @override
  String get tourJoinRoomDesc =>
      '**加入房间**让您成为**客人**。您将扫描附近房间，选择一个并点击**准备**。主机选择难度，您后手游戏。';

  @override
  String get tourLeaderboardTitle => '更多精彩';

  @override
  String get tourLeaderboardDesc =>
      '**最高分**查看排行榜。\n**设置**可更改名字、主题、声音和语言。\n**关于**介绍游戏规则。\n接下来：一局简短的**练习游戏**！';

  @override
  String get tourSettingsTitle => '设置';

  @override
  String get tourSettingsDesc =>
      '这里可以自定义所有内容！更改您的**用户名**、选择**主题**、调节**声音**和**语言**。您随时能重启此导览。';

  @override
  String get tourAboutTitle => '历史与规则';

  @override
  String get tourAboutDesc =>
      '随时可以在这里阅读关于塔的传说和完整的游戏规则。菜单介绍到此结束！点击**下一步**开始简短的**实战练习**——你将在屏幕引导下尝试**普通**、**选择正确答案**和**对战**模式。';

  @override
  String get tourNext => '下一步';

  @override
  String get tourPrevious => '上一步';

  @override
  String get tourSkip => '跳过导览';

  @override
  String get tourFinish => '完成';

  @override
  String get tourPlay => '开始游戏';

  @override
  String get tourDone => '完成';

  @override
  String get tourRestartFromSettings => '重置导览';

  @override
  String get tourResetMessage => '导览已重置。返回主菜单查看。';

  @override
  String get tourRuleRegularWelcomeTitle => '经典模式';

  @override
  String get tourRuleRegularWelcomeDesc =>
      '记住数字，然后在时间耗尽前将其输入。\n你有 **3 条命** — 全部失去则游戏结束。';

  @override
  String get tourRuleRegularLivesTitle => '你的命';

  @override
  String get tourRuleRegularLivesDesc => '你从 **3 条命** 开始。失去所有命则游戏结束 — 小心游玩！';

  @override
  String get tourRuleRegularMemorizeTitle => '记住它';

  @override
  String get tourRuleRegularMemorizeDesc => '仔细看 — 数字会在屏幕上闪烁片刻然后隐藏。';

  @override
  String get tourRuleRegularTypeBackTitle => '把它输回去';

  @override
  String get tourRuleRegularTypeBackDesc => '现在在键盘上点击你刚刚看到的数字。';

  @override
  String get tourRuleRegularScoringTitle => '很好！';

  @override
  String get tourRuleRegularScoringDesc => '继续正确回答来赚取分数。';

  @override
  String get tourRuleRegularScoringResult => '你刚刚得了一分！每个正确答案都会增加你的分数。';

  @override
  String get tourRuleRegularTimerTitle => '与时间赛跑';

  @override
  String get tourRuleRegularTimerDesc => '注意时间条 — 如果在你完成输入前耗尽，你将失去一条命。';

  @override
  String get tourRuleRegularTimerResult => '时间到！时间耗尽会让你失去一条命，就像点错一样。';

  @override
  String get tourRuleRegularResetTitle => '需要换一个？';

  @override
  String get tourRuleRegularResetDesc =>
      '点击**重置**可以跳过棘手的挑战换一个新的 — 但这总是需要消耗一条命。';

  @override
  String get tourRuleRegularLevelUpTitle => '正在升级';

  @override
  String get tourRuleRegularLevelUpDesc => '正确回答足够多的回合，你就会升级。';

  @override
  String get tourRuleRegularLevelUpResult =>
      '升级！从这里开始数字会变得有点难。\n在不失命的情况下完成一个等级，可以获得一条**奖励命**。';

  @override
  String get tourRuleRegularGameOverTitle => '游戏结束';

  @override
  String get tourRuleRegularGameOverDesc => '当只剩 1 条命时，再失误一次游戏就真的结束了。看看会发生什么。';

  @override
  String get tourRuleRegularWrapUpTitle => '这就是经典模式！';

  @override
  String get tourRuleRegularWrapUpDesc =>
      '你已经掌握了基础。\n点击**开始游戏**，来一局真正的比赛吧，祝你好运！';

  @override
  String get tourRulePickRightWelcomeTitle => '选出正确答案';

  @override
  String get tourRulePickRightWelcomeDesc =>
      '这里不需要你输入 — 点击**正确答案**。\n其他选项都是干扰项。';

  @override
  String get tourRulePickRightOptionsTitle => '谨慎选择';

  @override
  String get tourRulePickRightOptionsDesc => '其中一个是正确的 — 其他都是干扰项。';

  @override
  String get tourRulePickRightCorrectTitle => '点击正确的那个';

  @override
  String get tourRulePickRightCorrectDesc => '点击你认为正确的按钮。';

  @override
  String get tourRulePickRightCorrectResult => '正确！你获得了一分。';

  @override
  String get tourRulePickRightWrongTitle => '哎呀！';

  @override
  String get tourRulePickRightWrongDesc => '这一次，试着点击一个不同的按钮。';

  @override
  String get tourRulePickRightWrongResult => '选错了 — 正确答案会高亮显示，你失去一条命。';

  @override
  String get tourRulePickRightTimerTitle => '倒计时更快';

  @override
  String get tourRulePickRightTimerDesc => '选出正确答案模式的倒计时很快。看看如果你太慢会发生什么。';

  @override
  String get tourRulePickRightTimerResult => '时间又到了 — 没有命了，游戏结束。';

  @override
  String get tourRulePickRightWrapUpTitle => '这就是选出正确答案！';

  @override
  String get tourRulePickRightWrapUpDesc => '点击**开始游戏**，来一局真正的选出正确答案吧，祝你好运！';

  @override
  String get tourRuleCombatWelcomeTitle => '欢迎来到对战';

  @override
  String get tourRuleCombatWelcomeDesc =>
      '你和对手轮流进行。\n这个徽章显示了**轮到谁** — 作为房主，你先开始。';

  @override
  String get tourRuleCombatTurnOrderTitle => '轮到谁了？';

  @override
  String get tourRuleCombatTurnOrderDesc => '这个徽章显示轮到谁了。作为房主，你先开始。';

  @override
  String get tourRuleCombatYourTurnTitle => '你的回合';

  @override
  String get tourRuleCombatYourTurnDesc => '点击显示的数字来完成你的回合。';

  @override
  String get tourRuleCombatOpponentTurnTitle => '对手的回合';

  @override
  String get tourRuleCombatOpponentTurnDesc => '现在看好 — 轮到你的对手行动了。';

  @override
  String get tourRuleCombatOpponentTurnResult => '你的对手回答正确！回合立刻回到了你这里。';

  @override
  String get tourRuleCombatOpponentLifeLostTitle => '失去一条命';

  @override
  String get tourRuleCombatOpponentLifeLostDesc => '看看当你的对手点错时会发生什么。';

  @override
  String get tourRuleCombatOpponentLifeLostResult =>
      '你的对手失去了一条命 — 你会看到他们的命数减少，就像你的一样。';

  @override
  String get tourRuleCombatTimerTitle => '每人都有倒计时';

  @override
  String get tourRuleCombatTimerDesc => '你的倒计时在这里以同样的方式运作 — 错过了你也会失去一条命。';

  @override
  String get tourRuleCombatTimerResult => '时间到！在对战中失去一条命和单人模式一样。';

  @override
  String get tourRuleCombatWinTitle => '胜利！';

  @override
  String get tourRuleCombatWinDesc => '看看当你的对手失去所有命时会发生什么。';

  @override
  String get tourRuleCombatWinResult => '你赢了！让你的对手耗尽所有的命，你就能赢得比赛。';

  @override
  String get tourRuleCombatWrapUpTitle => '这就是对战模式！';

  @override
  String get tourRuleCombatWrapUpDesc =>
      '想要真正对战，一人点击**创建房间**，另一人点击**加入房间**。祝你好运！';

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
  String get tourRuleLocalDuelWrapUpTitle => '这就是传递对战！';

  @override
  String get tourRuleLocalDuelWrapUpDesc => '叫上朋友，共用一块屏幕。祝你好运！';

  @override
  String get menuGreeting => '今天就来测试你的记忆力和数学能力吧！';

  @override
  String get accountSectionTitle => '账户';

  @override
  String get signInTitle => '登录';

  @override
  String get signInSubtitle => '保护你的分数和排名——登录后可在新设备上继续。';

  @override
  String get signInWithGoogle => '使用 Google 继续';

  @override
  String get signInWithApple => '使用 Apple 继续';

  @override
  String get signOut => '退出登录';

  @override
  String signedInAs(String account) {
    return '已登录：$account';
  }

  @override
  String get playingAsGuest => '以访客身份游玩';

  @override
  String get signInAction => '登录';

  @override
  String get linkSuccessMessage => '已登录。你的分数现在保存在账户中。';

  @override
  String get linkConflictTitle => '该账户已被使用';

  @override
  String get linkConflictMessage => '该账户已存在。切换过去会放弃当前访客的分数。';

  @override
  String get linkConflictSwitch => '切换账户';

  @override
  String get authError => '登录失败，请重试。';

  @override
  String get authErrorCancelled => '已取消登录。';

  @override
  String get authErrorNetwork => '没有网络连接，请检查后重试。';

  @override
  String get authErrorCredentialRejected => '登录被拒绝，请重试。';

  @override
  String get authErrorProviderDisabled => '此登录方式当前不可用。';

  @override
  String get authErrorAppleUnavailable => '此设备不支持使用 Apple 登录。';

  @override
  String get authErrorTooManyRequests => '尝试次数过多，请稍后再试。';

  @override
  String get authErrorAlreadyLinked => '该账户已关联。';

  @override
  String get authErrorAccountDisabled => '该账户已被停用。';

  @override
  String get authErrorAccountExistsDifferentCredential => '该邮箱已用于其他登录方式。';

  @override
  String get authErrorLinkConflict => '该账户已属于其他用户。';

  @override
  String get opponentPausedTitle => '对手已暂停';

  @override
  String get opponentPausedBody => '对手折叠或合上了手机。对手回来后本局继续。';

  @override
  String get opponentAwayTooLongBody => '对手已离开超过一分钟。可以宣告胜利，或继续等待。';

  @override
  String get claimWin => '宣告胜利';

  @override
  String get opponentWasAway => '对手离开太久';

  @override
  String get youWereAway => '你离开太久';

  @override
  String get tourChapterRegular => '经典';

  @override
  String get tourRuleRegularTypeBackResult => '正确 — 你得了一**分**！';

  @override
  String get name => '姓名';

  @override
  String get fontSize => '字体大小';

  @override
  String get theme => '主题';

  @override
  String get themeTealGlow => '青蓝光辉';

  @override
  String get themeNeonArcade => '霓虹游乐场';

  @override
  String get themeClayToy => '黏土玩具';

  @override
  String get themeCosmic => '宇宙';

  @override
  String get themeRetroPixel => '复古像素';

  @override
  String get themeBoldSwiss => '粗体瑞士风';

  @override
  String get themeDoodleNotebook => '涂鸦笔记本';

  @override
  String get themeHoloHud => '全息HUD';

  @override
  String get volume => '音量';

  @override
  String get language => '语言';

  @override
  String get thankYou => '感谢你的游玩';

  @override
  String get authorName => '作者';

  @override
  String get appUpdates => '应用更新';

  @override
  String get checkForUpdates => '检查更新';

  @override
  String get tapToCheckUpdates => '点击下方按钮检查应用更新。';

  @override
  String get checkingForUpdates => '正在检查更新...';

  @override
  String get usingLatestVersion => '你正在使用最新版本！';

  @override
  String newVersionAvailable(String version, String forceMessage) {
    return '新版本$version已发布！$forceMessage';
  }

  @override
  String get thisUpdateRequired => '此更新为必需更新。';

  @override
  String unableToCheckUpdates(String error) {
    return '无法检查更新。$error';
  }

  @override
  String get tryAgainLater => '请稍后再试。';

  @override
  String get updatePostponed => '有可用更新，但已推迟。';

  @override
  String get connectWithUs => '关注我们';

  @override
  String get share => '分享';

  @override
  String get comboWordNotBad => '不错';

  @override
  String get comboWordGood => '很好';

  @override
  String get comboWordGreat => '太棒';

  @override
  String get comboWordPerfect => '完美';

  @override
  String get comboWordUnreal => '不可思议';

  @override
  String levelUpLabel(int level) {
    return '等级 $level';
  }

  @override
  String get levelUpDigitHint => '+1 位';

  @override
  String bestRunLabel(int score) {
    final intl.NumberFormat scoreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String scoreString = scoreNumberFormat.format(score);

    return '最佳 $scoreString';
  }

  @override
  String bestRunAhead(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '+$pointsString';
  }

  @override
  String get newBestLabel => '新纪录';

  @override
  String bestRunSemantics(int score, int percent) {
    final intl.NumberFormat scoreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String scoreString = scoreNumberFormat.format(score);

    return '最佳 $scoreString，百分之$percent';
  }

  @override
  String bestRunAheadSemantics(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '领先你的最佳成绩 $pointsString';
  }

  @override
  String get themeChristmasNewYear => '圣诞与新年';

  @override
  String get themeLunarNewYear => '农历新年';

  @override
  String get themeGalleryTitle => '主题';

  @override
  String get themeGallerySeasonal => '季节限定';

  @override
  String get themeStatusInSeason => '进行中';

  @override
  String get themeApply => '应用';

  @override
  String get themeGalleryBack => '返回';

  @override
  String themeSeasonBanner(String season, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$season将持续到$dateString。可随意选择任意主题；你的选择会保留到下一个季节。';
  }

  @override
  String themeCardSelected(String theme) {
    return '$theme主题，已选择';
  }

  @override
  String themeCardNotSelected(String theme) {
    return '$theme主题，未选择';
  }

  @override
  String get reduceMotion => '减少动画';

  @override
  String get reduceMotionHint => '更平静的特效、背景与转场';

  @override
  String get keypadLayout => '键盘';

  @override
  String get keypadLayoutPhone => '手机 (1-2-3)';

  @override
  String get keypadLayoutCalculator => '计算器 (7-8-9)';

  @override
  String get keypadSwapKeys => '交换换题与暂停键';

  @override
  String get stepNudgeReady => '可以挑战了';

  @override
  String get stepNudgeWarmUp => '先在这里热身';

  @override
  String get progressTitle => '你的进步';

  @override
  String progressNeedRuns(String count, String mode) {
    return '在$mode玩满$count局，你的趋势就会显示在这里。';
  }

  @override
  String progressAverage(String avg) {
    return '最近5局平均:$avg';
  }

  @override
  String progressAverageUp(String avg, String delta) {
    return '最近5局平均:$avg(比之前5局高$delta)';
  }

  @override
  String progressAverageDown(String avg, String delta) {
    return '最近5局平均:$avg(比之前5局低$delta)';
  }

  @override
  String get handicapTitle => '让时';

  @override
  String get handicapNone => '无';

  @override
  String handicapSeconds(String seconds) {
    return '+$seconds秒';
  }

  @override
  String get sprintTitle => '冲刺 · 60秒';

  @override
  String get sprintDescription => '一分钟你能答对几题?';

  @override
  String sprintBestLine(String n) {
    return '最佳:$n';
  }

  @override
  String get sprintTimeLabel => '时间';

  @override
  String get reactNice => '漂亮!';

  @override
  String get reactWow => '哇';

  @override
  String get reactClose => '好险';

  @override
  String get reactGg => 'GG';

  @override
  String get reactOpen => '表情';

  @override
  String get reactMute => '关闭表情';

  @override
  String get reactUnmute => '显示表情';

  @override
  String get missKeepGoing => '不是这个，继续加油';

  @override
  String missSoCloseAnswer(String answer) {
    return '差一点！答案是 $answer';
  }

  @override
  String missAnswerWas(String answer) {
    return '答案是 $answer';
  }

  @override
  String get colourSafe => '色盲友好配色';

  @override
  String get colourSafeHint => '蓝色表示正确，橙色表示错误';

  @override
  String get feedbackCorrect => '正确';

  @override
  String get feedbackWrong => '错误';

  @override
  String get pacePaceLabel => '速度';

  @override
  String pacePerAnswer(String s) {
    return '每题 $s 秒';
  }

  @override
  String pacePerPick(String s) {
    return '每次选择 $s 秒';
  }

  @override
  String paceFaster(String s) {
    return '比平时快 $s 秒';
  }

  @override
  String paceSlower(String s) {
    return '比平时慢 $s 秒';
  }

  @override
  String get paceAboutUsual => '和平时差不多';

  @override
  String paceNeedMore(int n, String difficulty) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '再玩 $n 轮$difficulty即可查看你的平时速度',
      one: '再玩 1 轮$difficulty即可查看你的平时速度',
    );
    return '$_temp0';
  }

  @override
  String difficultyCardEasy(int seconds) {
    return '输入数字 · 每回合 $seconds 秒';
  }

  @override
  String difficultyCardMedium(int seconds) {
    return '加减法 · $seconds 秒';
  }

  @override
  String difficultyCardHard(int seconds) {
    return '乘除法 · $seconds 秒';
  }

  @override
  String difficultyCardExtreme(int seconds) {
    return '全部混合 · $seconds 秒';
  }

  @override
  String get playARound => '来一局';

  @override
  String continueWith(String mode) {
    return '继续 · $mode';
  }

  @override
  String get connectionHelpPermissionMessage => 'NuCatch 需要蓝牙权限才能找到附近的玩家。';

  @override
  String get connectionHelpCouldNotConnectMessage => '暂时没能连接。请确认蓝牙已打开，然后再试一次。';

  @override
  String get connectionHelpOpenSettings => '打开设置';

  @override
  String get connectionHelpTryAgain => '再试一次';

  @override
  String get connectionHelpPlayPassAndPlay => '改玩传递对战';

  @override
  String get combatHostWaitingHint => '请附近的朋友在手机上打开“对战 > 加入”。';

  @override
  String get breatherNudgeLine => '这段时间玩得真棒！要不要起来伸展一分钟？';

  @override
  String get breatherTakeBreak => '休息一下';

  @override
  String get smallWinFirstRun => '完成了第一轮，开局不错！';

  @override
  String get smallWinFirstMedium => '首次完成中等模式，更进一步！';

  @override
  String get smallWinFirstHard => '首次完成困难模式，好大胆！';

  @override
  String get smallWinFirstExtreme => '首次完成极限模式，太厉害了！';

  @override
  String get smallWinFirstSprint => '首次完成冲刺，手真快！';

  @override
  String get smallWinFirstCombo => '首次连对5题，节奏真棒！';

  @override
  String get hintLampLabel => '显示第一位数字（得分减半）';

  @override
  String get hintLampUsedLabel => '本题已使用提示';

  @override
  String get playerBadgeRowTitle => '玩家徽章';

  @override
  String get playerBadgeRowNotSet => '未设置';

  @override
  String get playerBadgeEditorTitle => '选择一个昵称和一个图标，仅保存在本设备上。';

  @override
  String get playerBadgeNameHint => '昵称';

  @override
  String get playerBadgeSave => '保存';

  @override
  String get playerBadgeClear => '清除';

  @override
  String playerBadgeGlyphLabel(int number) {
    return '图标 $number';
  }

  @override
  String get forfeitTapAgain => '再次点击以认输';

  @override
  String get leaveTapAgain => '再次点击以离开';

  @override
  String gameOverScoreWithLevel(int level) {
    return '分数 · 等级 $level';
  }

  @override
  String numberRingSemantics(String value) {
    return '数字 $value';
  }

  @override
  String get keyShuffleSemantics => '换题';

  @override
  String get keyBackToMenuSemantics => '返回菜单';

  @override
  String get keyPauseSemantics => '暂停';

  @override
  String get keySubmitSemantics => '提交';

  @override
  String get keypadSemantics => '键盘';

  @override
  String get keypadLeftSemantics => '左侧键盘';

  @override
  String get keypadRightSemantics => '右侧键盘';

  @override
  String get levelProgressSemantics => '等级进度';

  @override
  String livesCountSemantics(int current, int total) {
    return '共 $total 条命，剩 $current 条';
  }

  @override
  String starsCountSemantics(int current, int total) {
    return '获得 $current 颗星，共 $total 颗';
  }

  @override
  String seriesScore(int wins, int losses) {
    return '系列赛 $wins – $losses';
  }
}
