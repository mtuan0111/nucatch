// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'new_flutter_template';

  @override
  String get instantStart => 'インスタントスタート';

  @override
  String get welcome => 'ようこそ！';

  @override
  String get tagline => '今日はあなたの記憶力と計算力を試そう！';

  @override
  String get start => 'スタート';

  @override
  String get topScore => 'トップスコア';

  @override
  String get settings => '設定';

  @override
  String get about => 'アプリについて';

  @override
  String get exit => '終了';

  @override
  String version(String version) {
    return 'バージョン: $version';
  }

  @override
  String get best => 'ベスト';

  @override
  String get bestCombo => '最高コンボ';

  @override
  String get level => 'レベル';

  @override
  String get catchIt => 'キャッチしよう！';

  @override
  String get score => 'スコア';

  @override
  String get gameOver => 'ゲームオーバー';

  @override
  String get answerWas => '正解は';

  @override
  String get anonymous => '匿名';

  @override
  String get playAgain => 'もう一度プレイ';

  @override
  String get difficultySetting => '難易度設定';

  @override
  String get paused => '一時停止中';

  @override
  String get resume => '再開';

  @override
  String get sound => 'サウンド';

  @override
  String get settingsMusic => '音楽';

  @override
  String get settingsSectionProfile => 'プロフィール';

  @override
  String get settingsSectionLook => '見た目';

  @override
  String get settingsSectionSound => 'サウンドと触覚';

  @override
  String get settingsSectionPlay => 'プレイ';

  @override
  String get settingsSectionLeaderboard => 'ランキング';

  @override
  String get settingsSectionHelp => 'ヘルプ';

  @override
  String get settingsLeaderboardRows => 'ランキングの表示件数';

  @override
  String get vibrate => 'バイブレーション';

  @override
  String get restart => 'リスタート';

  @override
  String get mainMenu => 'メインメニュー';

  @override
  String get difficultySub => '数字の難しさを選んでください';

  @override
  String get easy => '簡単';

  @override
  String get medium => '普通';

  @override
  String get hard => '難しい';

  @override
  String get extreme => '超難問';

  @override
  String get pickRightDesc => '正しい答えを選んでください';

  @override
  String get noScoresYet => 'まだスコアがありません。最初のプレイの記録がここに表示されます。';

  @override
  String get lastPlayedLabel => '前回プレイ';

  @override
  String get selectLevel => 'レベルを選択';

  @override
  String get selectLevelMessage => 'プレイしたいレベルを選んでください。レベルが高いほど難しくなります。';

  @override
  String get yourScoreIs => '現在のスコアは';

  @override
  String get theCorrectIs => '正解は';

  @override
  String get whichOneIsCorrect => 'どちらが正しい？';

  @override
  String get numberOfTopScores => 'ハイスコア表示数';

  @override
  String get onlyShowMyRecorded => '自分の記録のみ表示';

  @override
  String get introductionContent =>
      'NuCatchは、記憶力を高め、集中力を向上させるために設計された楽しく魅力的な脳トレゲームです。短時間で数字を素早くキャッチすることに挑戦し、OTP、電話番号、誕生日などを覚えるのに役立ちます。体験を楽しんで、記憶力を向上させましょう！';

  @override
  String messageShareIntroWIthUsername(String username, String profileUrl) {
    return '$usernameと一緒に#NuCatchに参加しましょう！今すぐ $profileUrl でチェック';
  }

  @override
  String messageShareIntro(String profileUrl) {
    return '#NuCatchを $profileUrl で今すぐチェック';
  }

  @override
  String get messageSharePlayedLeaderSubject => '#NuCatch 体験';

  @override
  String messageSharePlayedLeaderSubjectWithUsername(String username) {
    return '#NuCatch での $username との体験';
  }

  @override
  String messageSharePlayedLeaderBody(
      String username, num point, String timeCreated) {
    return '$username が $timeCreated に $point 点を獲得しました。$username と一緒に #NuCatch に参加しましょう！！';
  }

  @override
  String messageSharePlayedLeaderBodyAnonymousBody(
      num point, String timeCreated) {
    return 'プレイヤーが $timeCreated に $point 点を獲得しました。今すぐ #NuCatch に参加しましょう！！';
  }

  @override
  String get restartGame => 'ゲームをリスタート';

  @override
  String get confirmRestart => '本当にゲームを再起動しますか？';

  @override
  String get insertedSuccess => 'ターンの記録に成功しました';

  @override
  String get insertedFailed => 'ターンの記録に失敗しました';

  @override
  String get scanQrToViewDetails => 'QRコードをスキャンして詳細を表示';

  @override
  String get difficultyEasyDescription => 'レベルが少し高いランダムな数字を生成する、シンプルなチャレンジです。';

  @override
  String get difficultyMediumDescription => '足し算/引き算の計算式を生成する、中程度の難易度です。';

  @override
  String get difficultyHardDescription => '掛け算/割り算の計算式を作成する、高度な難易度です。';

  @override
  String get difficultyExtremeDescription =>
      '複雑な足し算/引き算、より高いレベルのランダムな数字、または掛け算/割り算の計算式からランダムに選択する、最もやりがいのある体験です。';

  @override
  String get pickRightDescription => '正しい数式を選択してください！5秒タイマーのクイック選択ゲーム。';

  @override
  String get difficultyEasyTitle => 'かんたんモード';

  @override
  String get difficultyMediumTitle => 'ふつうモード';

  @override
  String get difficultyHardTitle => 'むずかしいモード';

  @override
  String get difficultyExtremeTitle => '究極モード';

  @override
  String get pickRightTitle => '正しい方を選べ';

  @override
  String get confirmChangeDifficulty => 'ターンはリセットされます。本当に難易度を変更しますか？';

  @override
  String get no_turn_yet => 'まだターンがありません';

  @override
  String get daily => '1日以内';

  @override
  String get dailyDescription => '今日記録されたターンに基づくランキング。';

  @override
  String get weekly => '1週間以内';

  @override
  String get weeklyDescription => '過去7日間に記録されたターンに基づくランキング。';

  @override
  String get allTime => '全期間';

  @override
  String get allTimeDescription => '記録されたすべてのターンに基づくランキング。';

  @override
  String tapTimerTooltip(
      int totalSeconds, int halfSeconds, int quarterSeconds) {
    return '数字をタップするのに $totalSeconds 秒時間が与えられます。時間が経つにつれてバーの色が変わります：緑（$halfSeconds秒以上）、オレンジ（$quarterSeconds-$halfSeconds秒）、赤（$quarterSeconds秒未満）。';
  }

  @override
  String get selectPlayMode => 'プレイモード選択';

  @override
  String get soloMode => 'ソロモード';

  @override
  String get soloModeDescription => '一人でプレイしてハイスコア更新に挑戦';

  @override
  String get combatMode => '対戦モード';

  @override
  String get combatModeDescription => 'Bluetooth接続で他のプレイヤーと交代でプレイ';

  @override
  String get createRoom => 'ルーム作成';

  @override
  String get createRoomDescription => '新しいゲームをホストして他のプレイヤーを待つ';

  @override
  String get joinRoom => 'ルーム参加';

  @override
  String get joinRoomDescription => 'ルームコードを入力して既存のゲームに参加';

  @override
  String get combatLocalDuel => 'パス＆プレイ';

  @override
  String get combatLocalDuelDescription => '2人のプレイヤーが1台の端末で — 画面を分けて横に並んで対戦しよう';

  @override
  String get localDuelPlayer1 => 'プレイヤー1';

  @override
  String get localDuelPlayer2 => 'プレイヤー2';

  @override
  String get hostRoom => 'ホストルーム';

  @override
  String get roomCode => 'ルームコード';

  @override
  String get shareCodeWithPlayer => 'このコードを他のプレイヤーと共有してください';

  @override
  String get enterRoomCode => 'ルームコード入力';

  @override
  String get connect => '接続';

  @override
  String get searchingForPlayers => 'プレイヤーを検索中...';

  @override
  String pairedWith(String playerName) {
    return '$playerNameとペアリングしました！';
  }

  @override
  String get bluetoothPermissionRequired => 'Bluetooth権限が必要です';

  @override
  String get bluetoothPermissionMessage =>
      '対戦モードでは他のプレイヤーと接続するためにBluetooth権限が必要です。デバイスの設定でBluetooth権限を許可してください。';

  @override
  String get bluetoothPermissionPermanentlyDeniedMessage =>
      'Bluetooth権限が永久に拒否されました。対戦モードを使用するには、デバイスの設定でBluetooth権限を有効にする必要があります。\n\n設定 > NuCatch > 権限 に移動してBluetoothを有効にしてください。';

  @override
  String get bluetoothDisabled => 'Bluetoothが無効です';

  @override
  String get bluetoothDisabledMessage =>
      '対戦モードではBluetoothを有効にする必要があります。デバイスの設定でBluetoothをオンにしてください。';

  @override
  String get grantPermission => '権限を許可';

  @override
  String get checkAgain => '再確認';

  @override
  String get openSettings => '設定を開く';

  @override
  String get yourTurn => 'あなたのターン';

  @override
  String get opponentTurn => '相手のターン';

  @override
  String get waitingForOpponent => '相手を待っています...';

  @override
  String get watchingOpponent => '相手を見てください';

  @override
  String get youWin => 'あなたの勝ち！';

  @override
  String get youLose => 'あなたの負け！';

  @override
  String get opponentDisconnected => '相手が切断しました';

  @override
  String get opponentRanOutOfLives => '相手のライフがなくなりました';

  @override
  String get opponentGaveUp => '相手が降参しました';

  @override
  String get confirmEndCombat => '本当にこのゲームを終了しますか？相手の勝利になります。';

  @override
  String get youRanOutOfLives => 'ライフがなくなりました';

  @override
  String get doYouReadyForRestart => '再開の準備はできましたか？';

  @override
  String get notReady => '準備不足';

  @override
  String get you => 'あなた';

  @override
  String get opponent => '相手';

  @override
  String get youWillTakeFirst => 'あなたが先攻です！';

  @override
  String get opponentWillTakeFirst => '相手が先攻です';

  @override
  String get advertisingRoomWaiting => 'ルームを公開中！相手を待っています...';

  @override
  String get opponentJoinedReady => '相手が参加しました！準備ができたら「準備完了」を押してください。';

  @override
  String get opponentReady => '相手の準備完了！';

  @override
  String get bothPlayersReady => '両プレイヤー準備完了！';

  @override
  String get searchingForHosts => 'ホストを検索中...';

  @override
  String connectingToHost(String hostName) {
    return '$hostNameに接続中...';
  }

  @override
  String get hostReady => 'ホスト準備完了！';

  @override
  String get theHostIsReady => '✅ ホストの準備が完了しました！';

  @override
  String get pressReadyWhenPrepared => '準備ができたら「準備完了」を押してください。';

  @override
  String get yourOpponentIsReady => '✅ 相手の準備が完了しました！';

  @override
  String get gameIsStarting => 'ゲームを開始します...';

  @override
  String get waitingForHostToSelectDifficulty => 'ホストが難易度を選択するのを待っています...';

  @override
  String get failedToInitializeNearby =>
      'Nearby Connectionsの初期化に失敗しました。位置情報の権限を許可してください。';

  @override
  String get nearbyNotInitialized => 'Nearby Connectionsが初期化されていません';

  @override
  String failedToStartAdvertising(String error) {
    return '公開の開始に失敗しました: $error';
  }

  @override
  String failedToSetReady(String error) {
    return '準備完了の設定に失敗しました: $error';
  }

  @override
  String failedToStartGame(String error) {
    return 'ゲームの開始に失敗しました: $error';
  }

  @override
  String get advertisingRoomStatus => 'ルームを公開中...\n相手が見つけて接続するのを待っています。';

  @override
  String get opponentConnectedStatus =>
      '相手が接続しました！\n両方のプレイヤーの準備ができたら「準備完了」を押してください。';

  @override
  String get bothPlayersReadyStatus => '両プレイヤー準備完了！ゲームを開始します...';

  @override
  String get settingUpDifficulty => 'ゲームの難易度を設定中...';

  @override
  String get advertisingAs => '公開名:';

  @override
  String get connectedViaNearby => 'Nearby経由で接続';

  @override
  String get advertising => '公開中...';

  @override
  String get selectHostToConnect => '接続するホストを選択';

  @override
  String availableHosts(int count) {
    return '利用可能なホスト ($count)';
  }

  @override
  String get tapToConnect => 'タップして接続';

  @override
  String get noHostsFoundNearby => '近くにホストが見つかりません';

  @override
  String get makeSureFriendHosting => '友達がホストしていることを確認し\n両方のデバイスを近づけてください';

  @override
  String get discovering => '検索中...';

  @override
  String get notDiscovering => '検索していません';

  @override
  String get distanceWarning => 'デバイスが10メートル以内にあることを確認してください';

  @override
  String get soundOn => 'サウンドON';

  @override
  String get menuTitle => 'メニュー';

  @override
  String get returnToMenu => 'メニューに戻る';

  @override
  String get readyPlayAgain => '準備完了 – もう一度プレイ';

  @override
  String get readyLabel => '準備完了';

  @override
  String get waitingLabel => '待機中';

  @override
  String get connectedViaBluetooth => 'Bluetoothで接続中';

  @override
  String connectingTo(String name) {
    return '$nameに接続中...';
  }

  @override
  String get tourButtonLabel => 'ツアーを開始';

  @override
  String get tourWelcomeTitle => 'NuCatchへようこそ！';

  @override
  String get tourWelcomeDesc =>
      'かんたんなツアーです。まず**メニュー**、次に短い**練習ゲーム**。\nいつでもスキップできます。';

  @override
  String get tourStartTitle => 'スタート';

  @override
  String get tourStartDesc => '**スタート**をタップして、遊び方を選びましょう。';

  @override
  String get tourInstantStartTitle => 'インスタントスタート';

  @override
  String get tourInstantStartDesc => '前回と同じ難易度で、すぐに**ソロ**ゲームを始めます。';

  @override
  String get tourSoloTitle => '2つの遊び方';

  @override
  String get tourSoloDesc =>
      '**ソロモード**：ひとりで遊んで自己ベストを更新。\n**対戦モード**：近くの友だちと**Bluetooth**で対戦 — ひとりがルームを作り、もうひとりが参加します。';

  @override
  String get tourCombatTitle => '対戦モード - Bluetooth通信';

  @override
  String get tourCombatDesc =>
      '**Bluetooth**を使って友達と**対戦モード**！**2人のプレイヤー**が交互に数式を解きます。**WiFi不要**。10メートル以内でプレイ。';

  @override
  String get tourCreateRoomTitle => '対戦モード → ルーム作成';

  @override
  String get tourCreateRoomDesc =>
      '**ルーム作成**で**ホスト**になります。Bluetoothを許可してゲストを待ち、**難易度**を選択。あなたが先攻です。';

  @override
  String get tourJoinRoomTitle => '対戦モード → ルーム参加';

  @override
  String get tourJoinRoomDesc =>
      '**ルーム参加**で**ゲスト**になります。近くのルームから選び、**準備完了**をタップ。あなたは後攻です。';

  @override
  String get tourLeaderboardTitle => 'ほかにもいろいろ';

  @override
  String get tourLeaderboardDesc =>
      '**最高スコア**でランキングを確認できます。\n**設定**で名前・テーマ・サウンド・言語を変更できます。\n**アプリについて**でルールを確認できます。\n次は短い**練習ゲーム**です！';

  @override
  String get tourSettingsTitle => '設定 - カスタマイズ';

  @override
  String get tourSettingsDesc =>
      '**ユーザー名**、**テーマ**、**サウンド**、**言語**などを変更できます。このツアーは設定からいつでも再開できます。';

  @override
  String get tourAboutTitle => '歴史とルール';

  @override
  String get tourAboutDesc =>
      '塔にまつわる伝説とゲームの全ルールは、ここからいつでも読めます。これでメニューの説明は終わりです！**次へ**をタップして短い**実践練習**を始めましょう — 画面のガイドに従って**ノーマル**、**ピックライト**、**対戦**モードを試してみます。';

  @override
  String get tourNext => '次へ';

  @override
  String get tourPrevious => '前へ';

  @override
  String get tourSkip => 'スキップ';

  @override
  String get tourFinish => '完了';

  @override
  String get tourPlay => 'プレイ';

  @override
  String get tourDone => '完了';

  @override
  String get tourRestartFromSettings => 'ツアーを再確認';

  @override
  String get tourResetMessage => 'ツアーがリセットされました。メインメニューから始めましょう。';

  @override
  String get tourRuleRegularWelcomeTitle => 'クラシックモード';

  @override
  String get tourRuleRegularWelcomeDesc =>
      '数字を覚えて、時間切れになる前に入力してください。\n**ライフは3つ**あります — すべて失うとゲームオーバーです。';

  @override
  String get tourRuleRegularLivesTitle => 'ライフについて';

  @override
  String get tourRuleRegularLivesDesc =>
      '**ライフ3つ**でスタートします。すべて失うとゲーム終了 — 慎重にプレイしましょう！';

  @override
  String get tourRuleRegularMemorizeTitle => '覚えましょう';

  @override
  String get tourRuleRegularMemorizeDesc => 'よく見てください — 数字は画面に一瞬だけ表示されてから消えます。';

  @override
  String get tourRuleRegularTypeBackTitle => '入力しましょう';

  @override
  String get tourRuleRegularTypeBackDesc => '今見た数字をキーパッドでタップしてください。';

  @override
  String get tourRuleRegularScoringTitle => 'いいですね！';

  @override
  String get tourRuleRegularScoringDesc => '正解を続けてポイントを獲得しましょう。';

  @override
  String get tourRuleRegularScoringResult => 'ポイント獲得！正解するたびにスコアが増えます。';

  @override
  String get tourRuleRegularTimerTitle => '時間に注意';

  @override
  String get tourRuleRegularTimerDesc =>
      'タイムバーを見てください — 入力が終わる前に時間切れになると、ライフを1つ失います。';

  @override
  String get tourRuleRegularTimerResult =>
      '時間切れです！時間を使い果たすと、間違えた時と同じようにライフを1つ失います。';

  @override
  String get tourRuleRegularResetTitle => 'リセットしますか？';

  @override
  String get tourRuleRegularResetDesc =>
      '**リセット**をタップすると難しい問題をスキップして新しい問題にできますが、必ずライフを1つ消費します。';

  @override
  String get tourRuleRegularLevelUpTitle => 'レベルアップ';

  @override
  String get tourRuleRegularLevelUpDesc => '正しい答えを続けるとレベルアップします。';

  @override
  String get tourRuleRegularLevelUpResult =>
      'レベルアップ！ここからは少し難しくなります。\nライフを失わずにレベルをクリアすると、**ボーナスライフ**を獲得できます。';

  @override
  String get tourRuleRegularGameOverTitle => 'ゲームオーバー';

  @override
  String get tourRuleRegularGameOverDesc =>
      'ライフが残り1つの時、もう一度間違えると本当にゲームオーバーです。何が起こるか見てみましょう。';

  @override
  String get tourRuleRegularWrapUpTitle => 'クラシックの遊び方';

  @override
  String get tourRuleRegularWrapUpDesc =>
      '基本はばっちりです。\n**プレイ**をタップして本番に挑戦しましょう。がんばって！';

  @override
  String get tourRulePickRightWelcomeTitle => '正しい方を選べ';

  @override
  String get tourRulePickRightWelcomeDesc =>
      'ここでは入力はしません — **正しい答え**をタップしてください。\n他の選択肢はダミーです。';

  @override
  String get tourRulePickRightOptionsTitle => 'よく考えて選ぼう';

  @override
  String get tourRulePickRightOptionsDesc => '1つが正解で、残りはダミーです。';

  @override
  String get tourRulePickRightCorrectTitle => '正解をタップ';

  @override
  String get tourRulePickRightCorrectDesc => '正しいと思うボタンをタップしてください。';

  @override
  String get tourRulePickRightCorrectResult => '正解です！ポイントを獲得しました。';

  @override
  String get tourRulePickRightWrongTitle => 'おっと！';

  @override
  String get tourRulePickRightWrongDesc => '今度は違うボタンをタップしてみてください。';

  @override
  String get tourRulePickRightWrongResult => '間違いです — 正解がハイライトされ、ライフを1つ失います。';

  @override
  String get tourRulePickRightTimerTitle => 'タイマーが速い';

  @override
  String get tourRulePickRightTimerDesc =>
      '正しい方を選べモードの時間はすぐに無くなります。遅すぎるとどうなるか見てみましょう。';

  @override
  String get tourRulePickRightTimerResult =>
      'また時間切れです — ライフが残っていないので、ゲームオーバーです。';

  @override
  String get tourRulePickRightWrapUpTitle => 'これが正しい方を選べ！';

  @override
  String get tourRulePickRightWrapUpDesc =>
      '**プレイ**をタップして、「正しい方を選べ」の本番に挑戦しましょう。がんばって！';

  @override
  String get tourRuleCombatWelcomeTitle => '対戦モードへ';

  @override
  String get tourRuleCombatWelcomeDesc =>
      'あなたと相手が交互にプレイします。\nこのバッジは**誰のターン**かを示します — ホストとして、あなたが先攻です。';

  @override
  String get tourRuleCombatTurnOrderTitle => '誰のターン？';

  @override
  String get tourRuleCombatTurnOrderDesc =>
      'このバッジが誰のターンかを示します。ホストとして、あなたが先攻です。';

  @override
  String get tourRuleCombatYourTurnTitle => 'あなたのターン';

  @override
  String get tourRuleCombatYourTurnDesc => '表示された数字をタップして、ターンを完了してください。';

  @override
  String get tourRuleCombatOpponentTurnTitle => '相手のターン';

  @override
  String get tourRuleCombatOpponentTurnDesc => 'さあ見てみましょう — 相手のターンになります。';

  @override
  String get tourRuleCombatOpponentTurnResult => '相手が正解しました！すぐにあなたのターンが回ってきます。';

  @override
  String get tourRuleCombatOpponentLifeLostTitle => 'ライフを失った';

  @override
  String get tourRuleCombatOpponentLifeLostDesc => '相手がタップを外したら何が起こるか見てみましょう。';

  @override
  String get tourRuleCombatOpponentLifeLostResult =>
      '相手がライフを失いました — 自分のように相手のライフカウントが下がるのが見えます。';

  @override
  String get tourRuleCombatTimerTitle => '全員にタイマーあり';

  @override
  String get tourRuleCombatTimerDesc =>
      'あなたのタイマーもここで同じように動きます — 時間切れでライフを失います。';

  @override
  String get tourRuleCombatTimerResult => '時間切れ！対戦でライフを失うのもソロモードと同じです。';

  @override
  String get tourRuleCombatWinTitle => '勝利！';

  @override
  String get tourRuleCombatWinDesc => '相手のライフがなくなるとどうなるか見てみましょう。';

  @override
  String get tourRuleCombatWinResult => 'あなたの勝ち！相手のライフをゼロにすると、あなたの勝利で試合が終わります。';

  @override
  String get tourRuleCombatWrapUpTitle => 'これが対戦モード！';

  @override
  String get tourRuleCombatWrapUpDesc =>
      '本番の対戦では、一人が**ルーム作成**、もう一人が**ルーム参加**をタップします。頑張ってください！';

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
  String get tourRuleLocalDuelWrapUpTitle => 'これがパス＆プレイ！';

  @override
  String get tourRuleLocalDuelWrapUpDesc => '友だちと一緒に画面を分け合いましょう。頑張ってください！';

  @override
  String get menuGreeting => '今日も記憶力と計算力を試してみましょう！';

  @override
  String get accountSectionTitle => 'アカウント';

  @override
  String get signInTitle => 'サインイン';

  @override
  String get signInSubtitle => 'スコアとランクを安全に保存 — サインインすると新しい端末でも引き継げます。';

  @override
  String get signInWithGoogle => 'Google で続行';

  @override
  String get signInWithApple => 'Apple で続行';

  @override
  String get signOut => 'サインアウト';

  @override
  String signedInAs(String account) {
    return '$account でサインイン中';
  }

  @override
  String get playingAsGuest => 'ゲストとしてプレイ中';

  @override
  String get signInAction => 'サインイン';

  @override
  String get linkSuccessMessage => 'サインインしました。スコアはアカウントに保存されます。';

  @override
  String get linkConflictTitle => 'このアカウントは使用中です';

  @override
  String get linkConflictMessage => 'このアカウントは既に存在します。切り替えると現在のゲストスコアは引き継がれません。';

  @override
  String get linkConflictSwitch => 'アカウントを切り替える';

  @override
  String get authError => 'サインインに失敗しました。もう一度お試しください。';

  @override
  String get authErrorCancelled => 'サインインをキャンセルしました。';

  @override
  String get authErrorNetwork => '接続がありません。ネットワークを確認してください。';

  @override
  String get authErrorCredentialRejected => 'サインインが拒否されました。もう一度お試しください。';

  @override
  String get authErrorProviderDisabled => 'このサインイン方法は現在利用できません。';

  @override
  String get authErrorAppleUnavailable => 'この端末では Apple でサインインできません。';

  @override
  String get authErrorTooManyRequests => '試行回数が多すぎます。しばらくしてからお試しください。';

  @override
  String get authErrorAlreadyLinked => 'このアカウントは既にリンクされています。';

  @override
  String get authErrorAccountDisabled => 'このアカウントは無効になっています。';

  @override
  String get authErrorAccountExistsDifferentCredential =>
      'そのメールアドレスは別のサインイン方法で使用されています。';

  @override
  String get authErrorLinkConflict => 'このアカウントは既に他のユーザーのものです。';

  @override
  String get opponentPausedTitle => '相手が一時停止中';

  @override
  String get opponentPausedBody => '相手がスマホを折りたたむか閉じました。戻るとラウンドが再開します。';

  @override
  String get opponentAwayTooLongBody => '相手が1分以上離れています。勝利を申請するか、待ち続けてください。';

  @override
  String get claimWin => '勝利を申請';

  @override
  String get opponentWasAway => '相手の離席が長すぎました';

  @override
  String get youWereAway => '離席が長すぎました';

  @override
  String get tourChapterRegular => 'クラシック';

  @override
  String get tourRuleRegularTypeBackResult => '正解 — **1ポイント**獲得です！';

  @override
  String get name => '名前';

  @override
  String get fontSize => '文字サイズ';

  @override
  String get theme => 'テーマ';

  @override
  String get themeTealGlow => 'ティールグロウ';

  @override
  String get themeNeonArcade => 'ネオンアーケード';

  @override
  String get themeClayToy => 'クレイトイ';

  @override
  String get themeCosmic => 'コズミック';

  @override
  String get themeRetroPixel => 'レトロピクセル';

  @override
  String get themeBoldSwiss => 'ボールドスイス';

  @override
  String get themeDoodleNotebook => 'ドゥードルノート';

  @override
  String get themeHoloHud => 'ホロHUD';

  @override
  String get volume => '音量';

  @override
  String get language => '言語';

  @override
  String get thankYou => 'プレイありがとうございました';

  @override
  String get authorName => '作者';

  @override
  String get appUpdates => 'アプリの更新';

  @override
  String get checkForUpdates => '更新を確認';

  @override
  String get tapToCheckUpdates => '下のボタンをタップしてアプリの更新を確認してください。';

  @override
  String get checkingForUpdates => '更新を確認中...';

  @override
  String get usingLatestVersion => '最新バージョンをご利用中です！';

  @override
  String newVersionAvailable(String version, String forceMessage) {
    return '新しいバージョン$versionが利用可能です！$forceMessage';
  }

  @override
  String get thisUpdateRequired => 'この更新は必須です。';

  @override
  String unableToCheckUpdates(String error) {
    return '更新を確認できませんでした。$error';
  }

  @override
  String get tryAgainLater => '後でもう一度お試しください。';

  @override
  String get updatePostponed => '更新がありますが延期されました。';

  @override
  String get connectWithUs => '私たちとつながる';

  @override
  String get share => 'シェア';

  @override
  String get comboWordNotBad => 'まずまず';

  @override
  String get comboWordGood => 'いいね';

  @override
  String get comboWordGreat => 'すごい';

  @override
  String get comboWordPerfect => '完璧';

  @override
  String get comboWordUnreal => '神業';

  @override
  String levelUpLabel(int level) {
    return 'レベル $level';
  }

  @override
  String get levelUpDigitHint => '+1桁';

  @override
  String bestRunLabel(int score) {
    final intl.NumberFormat scoreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String scoreString = scoreNumberFormat.format(score);

    return 'ベスト $scoreString';
  }

  @override
  String bestRunAhead(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '+$pointsString';
  }

  @override
  String get newBestLabel => 'ベスト更新';

  @override
  String bestRunSemantics(int score, int percent) {
    final intl.NumberFormat scoreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String scoreString = scoreNumberFormat.format(score);

    return 'ベスト $scoreString、$percentパーセント';
  }

  @override
  String bestRunAheadSemantics(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '自己ベストを$pointsString上回っています';
  }

  @override
  String get themeChristmasNewYear => 'クリスマス＆新年';

  @override
  String get themeLunarNewYear => '旧正月';

  @override
  String get themeGalleryTitle => 'テーマ';

  @override
  String get themeGallerySeasonal => '季節限定';

  @override
  String get themeStatusInSeason => '開催中';

  @override
  String get themeApply => '適用';

  @override
  String get themeGalleryBack => '戻る';

  @override
  String themeSeasonBanner(String season, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$seasonは$dateStringまで開催中です。好きなテーマを選べます。選んだテーマは次のシーズンまで保たれます。';
  }

  @override
  String themeCardSelected(String theme) {
    return '$themeテーマ、選択中';
  }

  @override
  String themeCardNotSelected(String theme) {
    return '$themeテーマ、未選択';
  }

  @override
  String get reduceMotion => '動きを減らす';

  @override
  String get reduceMotionHint => 'エフェクト・背景・遷移を控えめに';

  @override
  String get keypadLayout => 'キーパッド';

  @override
  String get keypadLayoutPhone => '電話 (1-2-3)';

  @override
  String get keypadLayoutCalculator => '電卓 (7-8-9)';

  @override
  String get keypadSwapKeys => 'シャッフルと一時停止を入れ替え';

  @override
  String get stepNudgeReady => '挑戦の準備OK';

  @override
  String get stepNudgeWarmUp => 'ここでウォームアップ';

  @override
  String get progressTitle => 'あなたの成長';

  @override
  String progressNeedRuns(String count, String mode) {
    return '$modeで$count回プレイすると、ここに推移が表示されます。';
  }

  @override
  String progressAverage(String avg) {
    return '直近5回の平均: $avg';
  }

  @override
  String progressAverageUp(String avg, String delta) {
    return '直近5回の平均: $avg(その前の5回より$deltaアップ)';
  }

  @override
  String progressAverageDown(String avg, String delta) {
    return '直近5回の平均: $avg(その前の5回より$deltaダウン)';
  }

  @override
  String get handicapTitle => 'ハンデ';

  @override
  String get handicapNone => 'なし';

  @override
  String handicapSeconds(String seconds) {
    return '+$seconds秒';
  }

  @override
  String get sprintTitle => 'スプリント · 60秒';

  @override
  String get sprintDescription => '1分で何問解ける?';

  @override
  String sprintBestLine(String n) {
    return 'ベスト: $n';
  }

  @override
  String get sprintTimeLabel => '時間';

  @override
  String get reactNice => 'ナイス!';

  @override
  String get reactWow => 'すごい';

  @override
  String get reactClose => '惜しい';

  @override
  String get reactGg => 'GG';

  @override
  String get reactOpen => 'リアクション';

  @override
  String get reactMute => 'リアクションをオフ';

  @override
  String get reactUnmute => 'リアクションを表示';

  @override
  String get missKeepGoing => 'それじゃないよ、そのまま続けて';

  @override
  String missSoCloseAnswer(String answer) {
    return 'おしい！答えは$answer';
  }

  @override
  String missAnswerWas(String answer) {
    return '答えは$answer';
  }

  @override
  String get colourSafe => '色覚に配慮した配色';

  @override
  String get colourSafeHint => '正解は青、不正解はオレンジ';

  @override
  String get feedbackCorrect => '正解';

  @override
  String get feedbackWrong => '不正解';

  @override
  String get pacePaceLabel => 'ペース';

  @override
  String pacePerAnswer(String s) {
    return '$s秒 / 問';
  }

  @override
  String pacePerPick(String s) {
    return '$s秒 / 選択';
  }

  @override
  String paceFaster(String s) {
    return 'いつもより$s秒速い';
  }

  @override
  String paceSlower(String s) {
    return 'いつもより$s秒遅い';
  }

  @override
  String get paceAboutUsual => 'いつもどおり';

  @override
  String paceNeedMore(int n, String difficulty) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$difficultyをあと$nラウンドプレイすると、いつものペースが表示されます',
      one: '$difficultyをあと1ラウンドプレイすると、いつものペースが表示されます',
    );
    return '$_temp0';
  }

  @override
  String difficultyCardEasy(int seconds) {
    return '数字を入力 · 1ターン$seconds秒';
  }

  @override
  String difficultyCardMedium(int seconds) {
    return 'たし算・ひき算 · $seconds秒';
  }

  @override
  String difficultyCardHard(int seconds) {
    return 'かけ算・わり算 · $seconds秒';
  }

  @override
  String difficultyCardExtreme(int seconds) {
    return 'ぜんぶミックス · $seconds秒';
  }

  @override
  String get playARound => '1回プレイする';

  @override
  String continueWith(String mode) {
    return 'つづける · $mode';
  }

  @override
  String get connectionHelpPermissionMessage =>
      '近くのプレイヤーを探すには、Bluetoothの許可が必要です。';

  @override
  String get connectionHelpCouldNotConnectMessage =>
      '接続できませんでした。Bluetoothがオンになっているか確認して、もう一度お試しください。';

  @override
  String get connectionHelpOpenSettings => '設定を開く';

  @override
  String get connectionHelpTryAgain => 'もう一度試す';

  @override
  String get connectionHelpPlayPassAndPlay => 'かわりにパス＆プレイで遊ぶ';

  @override
  String get combatHostWaitingHint => '近くの友だちに、スマホで「対戦 > 参加」を開いてもらいましょう。';

  @override
  String get breatherNudgeLine => 'いいセッションでした！1分ほどストレッチしてみては？';

  @override
  String get breatherTakeBreak => 'ひと休みする';

  @override
  String get smallWinFirstRun => '初めてのラウンド完了。いいスタート！';

  @override
  String get smallWinFirstMedium => '初めての「ふつう」ラウンド。ステップアップ！';

  @override
  String get smallWinFirstHard => '初めての「むずかしい」ラウンド。大胆！';

  @override
  String get smallWinFirstExtreme => '初めての「究極」ラウンド。おみごと！';

  @override
  String get smallWinFirstSprint => '初めてのスプリント完走。素早い手さばき！';

  @override
  String get smallWinFirstCombo => '初めての5連続正解。いいリズム！';

  @override
  String get hintLampLabel => '最初の数字を表示（得点は半分）';

  @override
  String get hintLampUsedLabel => 'この数字のヒントは使用済み';

  @override
  String get playerBadgeRowTitle => 'プレイヤーバッジ';

  @override
  String get playerBadgeRowNotSet => '未設定';

  @override
  String get playerBadgeEditorTitle => 'ニックネームとシンボルを選んでね。この端末だけに保存されます。';

  @override
  String get playerBadgeNameHint => 'ニックネーム';

  @override
  String get playerBadgeSave => '保存';

  @override
  String get playerBadgeClear => 'クリア';

  @override
  String playerBadgeGlyphLabel(int number) {
    return 'シンボル $number';
  }

  @override
  String get forfeitTapAgain => 'もう一度タップで降参';

  @override
  String get leaveTapAgain => 'もう一度タップで退出';

  @override
  String gameOverScoreWithLevel(int level) {
    return 'スコア · レベル $level';
  }

  @override
  String numberRingSemantics(String value) {
    return '数字 $value';
  }

  @override
  String get keyShuffleSemantics => 'シャッフル';

  @override
  String get keyBackToMenuSemantics => 'メニューに戻る';

  @override
  String get keyPauseSemantics => '一時停止';

  @override
  String get keySubmitSemantics => '決定';

  @override
  String get keypadSemantics => 'キーパッド';

  @override
  String get keypadLeftSemantics => '左のキーパッド';

  @override
  String get keypadRightSemantics => '右のキーパッド';

  @override
  String get levelProgressSemantics => 'レベルの進行状況';

  @override
  String livesCountSemantics(int current, int total) {
    return 'ライフ $total 個中 $current 個';
  }

  @override
  String starsCountSemantics(int current, int total) {
    return '星 $total 個中 $current 個';
  }

  @override
  String seriesScore(int wins, int losses) {
    return 'シリーズ $wins – $losses';
  }
}
