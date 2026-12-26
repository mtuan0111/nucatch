// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'new_flutter_template';

  @override
  String get instantStart => 'Mulai Instan';

  @override
  String get welcome => 'Selamat datang!';

  @override
  String get tagline => 'Uji memori dan kemampuan matematikamu hari ini!';

  @override
  String get start => 'Mulai';

  @override
  String get topScore => 'Skor terbaik';

  @override
  String get settings => 'Pengaturan';

  @override
  String get about => 'Tentang';

  @override
  String get exit => 'Keluar';

  @override
  String version(String version) {
    return 'Versi: $version';
  }

  @override
  String get best => 'Terbaik';

  @override
  String get bestCombo => 'Kombo terbaik';

  @override
  String get level => 'Level';

  @override
  String get catchIt => 'Tangkap!';

  @override
  String get score => 'Skor';

  @override
  String get gameOver => 'Permainan Selesai';

  @override
  String get answerWas => 'Jawabannya adalah';

  @override
  String get anonymous => 'Anonim';

  @override
  String get playAgain => 'Main Lagi';

  @override
  String get difficultySetting => 'Pengaturan Kesulitan';

  @override
  String get paused => 'Dijeda';

  @override
  String get resume => 'Lanjutkan';

  @override
  String get sound => 'Suara';

  @override
  String get settingsMusic => 'Musik';

  @override
  String get settingsSectionProfile => 'Profil';

  @override
  String get settingsSectionLook => 'Tampilan';

  @override
  String get settingsSectionSound => 'Suara & sentuhan';

  @override
  String get settingsSectionPlay => 'Main';

  @override
  String get settingsSectionLeaderboard => 'Papan peringkat';

  @override
  String get settingsSectionHelp => 'Bantuan';

  @override
  String get settingsLeaderboardRows => 'Baris papan peringkat';

  @override
  String get vibrate => 'Getaran';

  @override
  String get restart => 'Mulai Ulang';

  @override
  String get mainMenu => 'Menu utama';

  @override
  String get difficultySub => 'Pilih seberapa sulit angka-angkanya';

  @override
  String get easy => 'Mudah';

  @override
  String get medium => 'Sedang';

  @override
  String get hard => 'Sulit';

  @override
  String get extreme => 'Ekstrem';

  @override
  String get pickRightDesc => 'Pilih jawaban yang benar';

  @override
  String get noScoresYet =>
      'Belum ada skor — ronde pertama kamu akan muncul di sini.';

  @override
  String get lastPlayedLabel => 'Terakhir dimainkan';

  @override
  String get selectLevel => 'Pilih Level';

  @override
  String get selectLevelMessage =>
      'Pilih level yang ingin Anda mainkan. Semakin tinggi level, semakin sulit.';

  @override
  String get yourScoreIs => 'Skor Anda saat ini adalah';

  @override
  String get theCorrectIs => 'Jawaban yang benar adalah';

  @override
  String get whichOneIsCorrect => 'Mana yang benar?';

  @override
  String get numberOfTopScores => 'Jumlah Skor Tertinggi';

  @override
  String get onlyShowMyRecorded => 'Hanya tampilkan rekaman saya';

  @override
  String get introductionContent =>
      'NuCatch adalah permainan otak yang menyenangkan dan menarik yang dirancang untuk mempertajam ingatan dan meningkatkan fokus Anda. Tantang diri Anda untuk menangkap angka dengan cepat dalam waktu singkat, membantu Anda mengingat hal-hal seperti OTP, nomor telepon, ulang tahun, dan lainnya. Nikmati pengalamannya dan tingkatkan keterampilan ingatan Anda!';

  @override
  String messageShareIntroWIthUsername(String username, String profileUrl) {
    return 'Bergabunglah dengan #NuCatch bersama $username! Jelajahi sekarang di $profileUrl';
  }

  @override
  String messageShareIntro(String profileUrl) {
    return 'Jelajahi #NuCatch sekarang di $profileUrl';
  }

  @override
  String get messageSharePlayedLeaderSubject => 'Pengalaman dengan #NuCatch';

  @override
  String messageSharePlayedLeaderSubjectWithUsername(String username) {
    return 'Pengalaman dengan $username di #NuCatch';
  }

  @override
  String messageSharePlayedLeaderBody(
      String username, num point, String timeCreated) {
    return '$username mendapatkan skor $point pada $timeCreated. Bergabunglah dengan #NuCatch bersama $username!!';
  }

  @override
  String messageSharePlayedLeaderBodyAnonymousBody(
      num point, String timeCreated) {
    return 'Seorang pemain mendapatkan skor $point pada $timeCreated. Bergabunglah dengan #NuCatch sekarang!!';
  }

  @override
  String get restartGame => 'Ulangi Game';

  @override
  String get confirmRestart => 'Apakah Anda yakin ingin mengulang permainan?';

  @override
  String get insertedSuccess => 'Berhasil mencatat giliran Anda';

  @override
  String get insertedFailed => 'Gagal mencatat giliran Anda';

  @override
  String get scanQrToViewDetails => 'Pindai Kode QR untuk melihat detail';

  @override
  String get difficultyEasyDescription =>
      'Menghasilkan angka acak dengan level yang sedikit ditingkatkan untuk tantangan sederhana.';

  @override
  String get difficultyMediumDescription =>
      'Menghasilkan perhitungan penjumlahan/pengurangan untuk kesulitan sedang.';

  @override
  String get difficultyHardDescription =>
      'Membuat perhitungan perkalian/pembagian untuk kesulitan lanjutan.';

  @override
  String get difficultyExtremeDescription =>
      'Memilih secara acak antara menghasilkan perhitungan penjumlahan/pengurangan yang kompleks, angka acak level yang lebih tinggi, atau perhitungan perkalian/pembagian untuk pengalaman yang paling menantang.';

  @override
  String get pickRightDescription =>
      'Pilih persamaan yang benar! Permainan ketangkasan waktu 5 detik.';

  @override
  String get difficultyEasyTitle => 'Mode Mudah';

  @override
  String get difficultyMediumTitle => 'Mode Sedang';

  @override
  String get difficultyHardTitle => 'Mode Sulit';

  @override
  String get difficultyExtremeTitle => 'Mode Ekstrem';

  @override
  String get pickRightTitle => 'Pilih Benar';

  @override
  String get confirmChangeDifficulty =>
      'Giliran Anda akan direset. Apakah Anda yakin ingin mengubah kesulitan?';

  @override
  String get no_turn_yet => 'Belum ada giliran';

  @override
  String get daily => 'Dalam Sehari';

  @override
  String get dailyDescription =>
      'Peringkat berdasarkan giliran yang dicatat hari ini.';

  @override
  String get weekly => 'Dalam Seminggu';

  @override
  String get weeklyDescription =>
      'Peringkat berdasarkan giliran yang dicatat dalam 7 hari terakhir.';

  @override
  String get allTime => 'Sepanjang Waktu';

  @override
  String get allTimeDescription =>
      'Peringkat berdasarkan semua giliran yang dicatat.';

  @override
  String tapTimerTooltip(
      int totalSeconds, int halfSeconds, int quarterSeconds) {
    return 'Anda memiliki $totalSeconds detik untuk mengetuk angka. Bilah berubah warna seiring berjalannya waktu: Hijau (di atas $halfSeconds detik), Oranye ($quarterSeconds-$halfSeconds detik), Merah (di bawah $quarterSeconds detik).';
  }

  @override
  String get selectPlayMode => 'Pilih Mode Bermain';

  @override
  String get soloMode => 'Mode Solo';

  @override
  String get soloModeDescription =>
      'Mainkan sendiri dan tantang diri Anda untuk mengalahkan skor tertinggi Anda';

  @override
  String get combatMode => 'Mode Pertarungan';

  @override
  String get combatModeDescription =>
      'Bermain dengan pemain lain melalui koneksi Bluetooth dan ambil giliran';

  @override
  String get createRoom => 'Buat Ruangan';

  @override
  String get createRoomDescription =>
      'Tuan rumah permainan baru dan tunggu pemain lain bergabung';

  @override
  String get joinRoom => 'Gabung Ruangan';

  @override
  String get joinRoomDescription =>
      'Masukkan kode ruangan untuk bergabung dengan permainan yang ada';

  @override
  String get combatLocalDuel => 'Oper & Main';

  @override
  String get combatLocalDuelDescription =>
      'Dua pemain, satu perangkat — bagi layar dan bertanding berdampingan';

  @override
  String get localDuelPlayer1 => 'Pemain 1';

  @override
  String get localDuelPlayer2 => 'Pemain 2';

  @override
  String get hostRoom => 'Ruangan Tuan Rumah';

  @override
  String get roomCode => 'Kode Ruangan';

  @override
  String get shareCodeWithPlayer => 'Bagikan kode ini dengan pemain lain';

  @override
  String get enterRoomCode => 'Masukkan Kode Ruangan';

  @override
  String get connect => 'Hubungkan';

  @override
  String get searchingForPlayers => 'Mencari pemain...';

  @override
  String pairedWith(String playerName) {
    return 'Dipasangkan dengan $playerName!';
  }

  @override
  String get bluetoothPermissionRequired => 'Izin Bluetooth Diperlukan';

  @override
  String get bluetoothPermissionMessage =>
      'Mode Pertarungan memerlukan izin Bluetooth untuk terhubung dengan pemain lain. Harap berikan izin Bluetooth di pengaturan perangkat Anda.';

  @override
  String get bluetoothPermissionPermanentlyDeniedMessage =>
      'Izin Bluetooth telah ditolak secara permanen. Untuk menggunakan Mode Pertarungan, Anda perlu mengaktifkan izin Bluetooth di pengaturan perangkat Anda.\n\nSilakan buka Pengaturan > NuCatch > Izin dan aktifkan Bluetooth.';

  @override
  String get bluetoothDisabled => 'Bluetooth Dinonaktifkan';

  @override
  String get bluetoothDisabledMessage =>
      'Mode Pertarungan mengharuskan Bluetooth diaktifkan. Harap aktifkan Bluetooth di pengaturan perangkat Anda.';

  @override
  String get grantPermission => 'Berikan Izin';

  @override
  String get checkAgain => 'Periksa Lagi';

  @override
  String get openSettings => 'Buka Pengaturan';

  @override
  String get yourTurn => 'Giliran Anda';

  @override
  String get opponentTurn => 'Giliran Lawan';

  @override
  String get waitingForOpponent => 'Menunggu lawan...';

  @override
  String get watchingOpponent => 'Perhatikan lawan Anda';

  @override
  String get youWin => 'Anda Menang!';

  @override
  String get youLose => 'Anda Kalah!';

  @override
  String get opponentDisconnected => 'Lawan terputus';

  @override
  String get opponentRanOutOfLives => 'Lawan kehabisan nyawa';

  @override
  String get opponentGaveUp => 'Lawan Anda menyerah';

  @override
  String get confirmEndCombat =>
      'Apakah Anda yakin ingin mengakhiri permainan ini? Lawan Anda akan menang.';

  @override
  String get youRanOutOfLives => 'Anda kehabisan nyawa';

  @override
  String get doYouReadyForRestart => 'Apakah Anda siap untuk memulai ulang?';

  @override
  String get notReady => 'Belum Siap';

  @override
  String get you => 'Anda';

  @override
  String get opponent => 'Lawan';

  @override
  String get youWillTakeFirst => 'Anda akan mulai duluan!';

  @override
  String get opponentWillTakeFirst => 'Lawan akan mulai duluan';

  @override
  String get advertisingRoomWaiting => 'Menyiarkan ruangan! Menunggu lawan...';

  @override
  String get opponentJoinedReady =>
      'Lawan bergabung! Tekan Siap saat sudah siap.';

  @override
  String get opponentReady => 'Lawan Siap!';

  @override
  String get bothPlayersReady => 'Kedua Pemain Siap!';

  @override
  String get searchingForHosts => 'Mencari tuan rumah...';

  @override
  String connectingToHost(String hostName) {
    return 'Menghubungkan ke $hostName...';
  }

  @override
  String get hostReady => 'Tuan Rumah Siap!';

  @override
  String get theHostIsReady => '✅ Tuan rumah sudah siap!';

  @override
  String get pressReadyWhenPrepared =>
      'Tekan Siap saat Anda siap untuk memulai.';

  @override
  String get yourOpponentIsReady => '✅ Lawan Anda sudah siap!';

  @override
  String get gameIsStarting => 'Permainan dimulai...';

  @override
  String get waitingForHostToSelectDifficulty =>
      'Menunggu tuan rumah memilih kesulitan...';

  @override
  String get failedToInitializeNearby =>
      'Gagal menginisialisasi Nearby Connections. Harap berikan izin lokasi.';

  @override
  String get nearbyNotInitialized => 'Nearby Connections tidak diinisialisasi';

  @override
  String failedToStartAdvertising(String error) {
    return 'Gagal memulai siaran: $error';
  }

  @override
  String failedToSetReady(String error) {
    return 'Gagal mengatur status siap: $error';
  }

  @override
  String failedToStartGame(String error) {
    return 'Gagal memulai permainan: $error';
  }

  @override
  String get advertisingRoomStatus =>
      'Menyiarkan ruangan...\nMenunggu lawan menemukan dan terhubung.';

  @override
  String get opponentConnectedStatus =>
      'Lawan terhubung!\nTekan Siap saat kedua pemain siap.';

  @override
  String get bothPlayersReadyStatus =>
      'Kedua pemain siap! Memulai permainan...';

  @override
  String get settingUpDifficulty => 'Menyiapkan kesulitan permainan...';

  @override
  String get advertisingAs => 'Menyiarkan sebagai:';

  @override
  String get connectedViaNearby => 'Terhubung melalui Nearby';

  @override
  String get advertising => 'Menyiarkan...';

  @override
  String get selectHostToConnect => 'Pilih tuan rumah untuk terhubung';

  @override
  String availableHosts(int count) {
    return 'Tuan Rumah Tersedia ($count)';
  }

  @override
  String get tapToConnect => 'Ketuk untuk terhubung';

  @override
  String get noHostsFoundNearby => 'Tidak ada tuan rumah ditemukan di dekatnya';

  @override
  String get makeSureFriendHosting =>
      'Pastikan teman sedang menjadi tuan rumah\ndan kedua perangkat berdekatan';

  @override
  String get discovering => 'Menemukan...';

  @override
  String get notDiscovering => 'Tidak menemukan';

  @override
  String get distanceWarning =>
      'Pastikan perangkat berjarak kurang dari 10 meter';

  @override
  String get soundOn => 'Suara aktif';

  @override
  String get menuTitle => 'Menu';

  @override
  String get returnToMenu => 'Kembali ke Menu';

  @override
  String get readyPlayAgain => 'Siap – Main Lagi';

  @override
  String get readyLabel => 'Siap';

  @override
  String get waitingLabel => 'Menunggu';

  @override
  String get connectedViaBluetooth => 'Terhubung via Bluetooth';

  @override
  String connectingTo(String name) {
    return 'Menghubungkan ke $name...';
  }

  @override
  String get tourButtonLabel => 'Mulai Tur';

  @override
  String get tourWelcomeTitle => 'Selamat datang di NuCatch!';

  @override
  String get tourWelcomeDesc =>
      'Tur singkat: pertama **menu**, lalu **permainan latihan** singkat.\nKamu bisa melewatinya kapan saja.';

  @override
  String get tourStartTitle => 'Mulai';

  @override
  String get tourStartDesc => 'Ketuk **Mulai** untuk memilih cara bermain.';

  @override
  String get tourInstantStartTitle => 'Mulai Instan';

  @override
  String get tourInstantStartDesc =>
      'Langsung main **Solo** dengan tingkat kesulitan terakhir yang kamu mainkan.';

  @override
  String get tourSoloTitle => 'Dua Cara Bermain';

  @override
  String get tourSoloDesc =>
      '**Mode Solo**: bermain sendiri dan kalahkan skor terbaikmu.\n**Mode Pertarungan**: tantang teman di dekatmu lewat **Bluetooth** — satu membuat ruangan, yang lain bergabung.';

  @override
  String get tourCombatTitle => 'Mode Tempur - Multiplayer Bluetooth';

  @override
  String get tourCombatDesc =>
      '**Mode Tempur** via **Bluetooth** melawan teman! **Dua pemain** bergantian menjawab - **tanpa WiFi**, hanya harus berada dalam jarak **10 meter**.';

  @override
  String get tourCreateRoomTitle => 'Mode Tempur → Buat Ruang';

  @override
  String get tourCreateRoomDesc =>
      '**Buat Ruang** menjadikan Anda **Host**. Setelah izinkan Bluetooth, tunggu teman bergabung lalu pilih **kesulitan**. Anda main pertama.';

  @override
  String get tourJoinRoomTitle => 'Mode Tempur → Gabung Ruang';

  @override
  String get tourJoinRoomDesc =>
      '**Gabung Ruang** menjadikan Anda **Tamu**. Pindai ruang sekitar, pilih lalu ketuk **Siap**. Anda main kedua.';

  @override
  String get tourLeaderboardTitle => 'Jelajahi Lebih Banyak';

  @override
  String get tourLeaderboardDesc =>
      '**Skor Tertinggi** menampilkan peringkat.\n**Pengaturan** untuk mengubah nama, tema, suara, dan bahasa.\n**Tentang** menjelaskan aturannya.\nBerikutnya: **permainan latihan** singkat!';

  @override
  String get tourSettingsTitle => 'Pengaturan';

  @override
  String get tourSettingsDesc =>
      'Sesuaikan semuanya! Ubah **nama pengguna**, **tema**, **suara**, **bahasa**. Anda bisa ulangi tur ini kapan saja di sini.';

  @override
  String get tourAboutTitle => 'Sejarah & Peraturan';

  @override
  String get tourAboutDesc =>
      'Baca legenda di balik menara dan peraturan lengkap permainan kapan saja dari sini. Itulah menu lengkapnya! Ketuk **Lanjut** untuk mulai **latihan langsung** singkat — kamu akan mencoba mode **Reguler**, **Pilih yang Benar**, dan **Combat** dengan panduan di layar.';

  @override
  String get tourNext => 'Lanjut';

  @override
  String get tourPrevious => 'Kembali';

  @override
  String get tourSkip => 'Lewati';

  @override
  String get tourFinish => 'Selesai';

  @override
  String get tourPlay => 'Main';

  @override
  String get tourDone => 'Selesai';

  @override
  String get tourRestartFromSettings => 'Ulangi Tur';

  @override
  String get tourResetMessage =>
      'Tur diatur ulang. Kembali ke menu utama untuk mulai.';

  @override
  String get tourRuleRegularWelcomeTitle => 'Mode Klasik';

  @override
  String get tourRuleRegularWelcomeDesc =>
      'Hafalkan angkanya, lalu ketik kembali sebelum waktu habis.\nKamu punya **3 nyawa** — jika semuanya habis, permainan berakhir.';

  @override
  String get tourRuleRegularLivesTitle => 'Nyawamu';

  @override
  String get tourRuleRegularLivesDesc =>
      'Kamu mulai dengan **3 nyawa**. Kehilangan semuanya mengakhiri permainan — jadi bermainlah dengan hati-hati!';

  @override
  String get tourRuleRegularMemorizeTitle => 'Hafalkan';

  @override
  String get tourRuleRegularMemorizeDesc =>
      'Perhatikan baik-baik — angkanya berkedip di layar sesaat sebelum bersembunyi.';

  @override
  String get tourRuleRegularTypeBackTitle => 'Ketik Kembali';

  @override
  String get tourRuleRegularTypeBackDesc =>
      'Sekarang ketuk angka yang baru saja kamu lihat di papan tombol.';

  @override
  String get tourRuleRegularScoringTitle => 'Bagus!';

  @override
  String get tourRuleRegularScoringDesc =>
      'Terus jawab dengan benar untuk mendapatkan poin.';

  @override
  String get tourRuleRegularScoringResult =>
      'Kamu baru saja mendapatkan satu poin! Setiap jawaban benar menambah skormu.';

  @override
  String get tourRuleRegularTimerTitle => 'Kalahkan Waktu';

  @override
  String get tourRuleRegularTimerDesc =>
      'Perhatikan bilah waktu — jika habis sebelum kamu selesai mengetik, kamu akan kehilangan satu nyawa.';

  @override
  String get tourRuleRegularTimerResult =>
      'Waktu habis! Kehabisan waktu akan mengorbankan satu nyawa, sama seperti salah ketuk.';

  @override
  String get tourRuleRegularResetTitle => 'Butuh yang Baru?';

  @override
  String get tourRuleRegularResetDesc =>
      'Ketuk **Reset** untuk melewati tantangan sulit dan mendapatkan yang baru — tapi selalu butuh satu nyawa.';

  @override
  String get tourRuleRegularLevelUpTitle => 'Naik Level';

  @override
  String get tourRuleRegularLevelUpDesc =>
      'Jawab beberapa giliran dengan benar dan kamu akan naik level.';

  @override
  String get tourRuleRegularLevelUpResult =>
      'Naik level! Angka-angka menjadi sedikit lebih sulit dari sini.\nSelesaikan level tanpa kehilangan nyawa untuk mendapatkan **nyawa bonus**.';

  @override
  String get tourRuleRegularGameOverTitle => 'Permainan Berakhir';

  @override
  String get tourRuleRegularGameOverDesc =>
      'Dengan hanya sisa 1 nyawa, satu kesalahan lagi akan benar-benar mengakhiri permainan. Lihat apa yang terjadi.';

  @override
  String get tourRuleRegularWrapUpTitle => 'Itu Mode Klasik!';

  @override
  String get tourRuleRegularWrapUpDesc =>
      'Kamu sudah paham dasarnya.\nKetuk **Main** untuk ronde sungguhan — semoga berhasil!';

  @override
  String get tourRulePickRightWelcomeTitle => 'Mode Pilih Benar';

  @override
  String get tourRulePickRightWelcomeDesc =>
      'Di sini kamu tidak mengetik — ketuk **jawaban yang benar**.\nPilihan lainnya hanyalah jebakan.';

  @override
  String get tourRulePickRightOptionsTitle => 'Pilih dengan cermat';

  @override
  String get tourRulePickRightOptionsDesc =>
      'Salah satunya benar — yang lain hanyalah jebakan.';

  @override
  String get tourRulePickRightCorrectTitle => 'Ketuk yang Benar';

  @override
  String get tourRulePickRightCorrectDesc =>
      'Ketuk tombol yang menurutmu benar.';

  @override
  String get tourRulePickRightCorrectResult =>
      'Benar! Kamu mendapatkan satu poin.';

  @override
  String get tourRulePickRightWrongTitle => 'Ups!';

  @override
  String get tourRulePickRightWrongDesc =>
      'Kali ini, coba ketuk tombol yang berbeda.';

  @override
  String get tourRulePickRightWrongResult =>
      'Pilihan salah — jawaban yang benar disorot, dan kamu kehilangan satu nyawa.';

  @override
  String get tourRulePickRightTimerTitle => 'Waktu Lebih Cepat';

  @override
  String get tourRulePickRightTimerDesc =>
      'Waktu di mode Pilih Benar cepat habis. Lihat apa yang terjadi jika kamu terlalu lambat.';

  @override
  String get tourRulePickRightTimerResult =>
      'Waktu habis lagi — tanpa nyawa yang tersisa, Permainan Berakhir.';

  @override
  String get tourRulePickRightWrapUpTitle => 'Itu Pilih Benar!';

  @override
  String get tourRulePickRightWrapUpDesc =>
      'Ketuk **Main** untuk ronde Pilih Benar sungguhan — semoga berhasil!';

  @override
  String get tourRuleCombatWelcomeTitle => 'Selamat Datang di Pertarungan';

  @override
  String get tourRuleCombatWelcomeDesc =>
      'Kamu dan lawan bergiliran.\nLencana ini menunjukkan **giliran siapa** — sebagai host, kamu mulai duluan.';

  @override
  String get tourRuleCombatTurnOrderTitle => 'Giliran Siapa?';

  @override
  String get tourRuleCombatTurnOrderDesc =>
      'Lencana ini menunjukkan giliran siapa. Sebagai host, kamu mulai duluan.';

  @override
  String get tourRuleCombatYourTurnTitle => 'Giliran Anda';

  @override
  String get tourRuleCombatYourTurnDesc =>
      'Ketuk angka yang ditampilkan untuk menyelesaikan giliranmu.';

  @override
  String get tourRuleCombatOpponentTurnTitle => 'Giliran Lawan';

  @override
  String get tourRuleCombatOpponentTurnDesc =>
      'Sekarang perhatikan — lawanmu mengambil giliran mereka.';

  @override
  String get tourRuleCombatOpponentTurnResult =>
      'Lawanmu menjawab dengan benar! Giliran langsung kembali padamu.';

  @override
  String get tourRuleCombatOpponentLifeLostTitle => 'Satu Nyawa Hilang';

  @override
  String get tourRuleCombatOpponentLifeLostDesc =>
      'Lihat apa yang terjadi saat lawanmu salah ketuk.';

  @override
  String get tourRuleCombatOpponentLifeLostResult =>
      'Lawanmu kehilangan satu nyawa — kamu akan melihat jumlah nyawanya berkurang, sama seperti nyawamu.';

  @override
  String get tourRuleCombatTimerTitle => 'Semua Punya Timer';

  @override
  String get tourRuleCombatTimerDesc =>
      'Timermu bekerja sama di sini — lewatkan dan kamu juga kehilangan satu nyawa.';

  @override
  String get tourRuleCombatTimerResult =>
      'Waktu habis! Kehilangan nyawa di Pertarungan sama seperti di Mode Solo.';

  @override
  String get tourRuleCombatWinTitle => 'Kemenangan!';

  @override
  String get tourRuleCombatWinDesc =>
      'Lihat apa yang terjadi saat lawanmu kehabisan nyawa.';

  @override
  String get tourRuleCombatWinResult =>
      'Anda Menang! Menghabiskan nyawa lawanmu akan mengakhiri pertandingan untuk kemenanganmu.';

  @override
  String get tourRuleCombatWrapUpTitle => 'Itu Mode Pertarungan!';

  @override
  String get tourRuleCombatWrapUpDesc =>
      'Untuk duel sungguhan, satu orang mengetuk **Buat Ruangan** dan yang lain **Gabung Ruangan**. Semoga berhasil!';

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
  String get tourRuleLocalDuelWrapUpTitle => 'Itu Oper & Main!';

  @override
  String get tourRuleLocalDuelWrapUpDesc =>
      'Ajak teman dan berbagi layar. Semoga berhasil!';

  @override
  String get menuGreeting => 'Uji ingatan dan kemampuan matematikamu hari ini!';

  @override
  String get accountSectionTitle => 'Akun';

  @override
  String get signInTitle => 'Masuk';

  @override
  String get signInSubtitle =>
      'Amankan skor dan peringkatmu — masuk untuk membawanya ke perangkat baru.';

  @override
  String get signInWithGoogle => 'Lanjutkan dengan Google';

  @override
  String get signInWithApple => 'Lanjutkan dengan Apple';

  @override
  String get signOut => 'Keluar';

  @override
  String signedInAs(String account) {
    return 'Masuk sebagai $account';
  }

  @override
  String get playingAsGuest => 'Bermain sebagai tamu';

  @override
  String get signInAction => 'Masuk';

  @override
  String get linkSuccessMessage =>
      'Berhasil masuk. Skormu kini tersimpan di akunmu.';

  @override
  String get linkConflictTitle => 'Akun sudah digunakan';

  @override
  String get linkConflictMessage =>
      'Akun ini sudah ada. Beralih ke akun tersebut akan meninggalkan skor tamu saat ini.';

  @override
  String get linkConflictSwitch => 'Ganti akun';

  @override
  String get authError => 'Gagal masuk. Silakan coba lagi.';

  @override
  String get authErrorCancelled => 'Proses masuk dibatalkan.';

  @override
  String get authErrorNetwork =>
      'Tidak ada koneksi. Periksa jaringanmu lalu coba lagi.';

  @override
  String get authErrorCredentialRejected =>
      'Proses masuk ditolak. Silakan coba lagi.';

  @override
  String get authErrorProviderDisabled =>
      'Metode masuk ini belum tersedia saat ini.';

  @override
  String get authErrorAppleUnavailable =>
      'Masuk dengan Apple tidak tersedia di perangkat ini.';

  @override
  String get authErrorTooManyRequests =>
      'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';

  @override
  String get authErrorAlreadyLinked => 'Akun ini sudah tertaut.';

  @override
  String get authErrorAccountDisabled => 'Akun ini telah dinonaktifkan.';

  @override
  String get authErrorAccountExistsDifferentCredential =>
      'Email itu sudah dipakai dengan metode masuk lain.';

  @override
  String get authErrorLinkConflict => 'Akun ini sudah milik orang lain.';

  @override
  String get opponentPausedTitle => 'Lawan dijeda';

  @override
  String get opponentPausedBody =>
      'Lawan melipat atau menutup ponselnya. Ronde berlanjut saat mereka kembali.';

  @override
  String get opponentAwayTooLongBody =>
      'Lawan sudah pergi lebih dari satu menit. Klaim kemenangan, atau terus menunggu.';

  @override
  String get claimWin => 'Klaim kemenangan';

  @override
  String get opponentWasAway => 'Lawan pergi terlalu lama';

  @override
  String get youWereAway => 'Kamu pergi terlalu lama';

  @override
  String get tourChapterRegular => 'Klasik';

  @override
  String get tourRuleRegularTypeBackResult =>
      'Benar — itu adalah **satu poin**!';

  @override
  String get name => 'Nama';

  @override
  String get fontSize => 'Ukuran font';

  @override
  String get theme => 'Tema';

  @override
  String get themeTealGlow => 'Cahaya Teal';

  @override
  String get themeNeonArcade => 'Arcade Neon';

  @override
  String get themeClayToy => 'Mainan Tanah Liat';

  @override
  String get themeCosmic => 'Kosmik';

  @override
  String get themeRetroPixel => 'Piksel Retro';

  @override
  String get themeBoldSwiss => 'Swiss Tegas';

  @override
  String get themeDoodleNotebook => 'Buku Coretan';

  @override
  String get themeHoloHud => 'HUD Holografik';

  @override
  String get volume => 'Volume';

  @override
  String get language => 'Bahasa';

  @override
  String get thankYou => 'Terima kasih telah bermain';

  @override
  String get authorName => 'Penulis';

  @override
  String get appUpdates => 'Pembaruan Aplikasi';

  @override
  String get checkForUpdates => 'Periksa Pembaruan';

  @override
  String get tapToCheckUpdates =>
      'Ketuk tombol di bawah untuk memeriksa pembaruan aplikasi.';

  @override
  String get checkingForUpdates => 'Memeriksa pembaruan...';

  @override
  String get usingLatestVersion => 'Kamu menggunakan versi terbaru!';

  @override
  String newVersionAvailable(String version, String forceMessage) {
    return 'Versi baru $version tersedia! $forceMessage';
  }

  @override
  String get thisUpdateRequired => 'Pembaruan ini wajib dilakukan.';

  @override
  String unableToCheckUpdates(String error) {
    return 'Tidak dapat memeriksa pembaruan. $error';
  }

  @override
  String get tryAgainLater => 'Silakan coba lagi nanti.';

  @override
  String get updatePostponed => 'Pembaruan tersedia tetapi ditunda.';

  @override
  String get connectWithUs => 'Terhubung dengan kami';

  @override
  String get share => 'Bagikan';

  @override
  String get comboWordNotBad => 'Lumayan';

  @override
  String get comboWordGood => 'Bagus';

  @override
  String get comboWordGreat => 'Hebat';

  @override
  String get comboWordPerfect => 'Sempurna';

  @override
  String get comboWordUnreal => 'Luar Biasa';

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

    return 'Terbaik $scoreString';
  }

  @override
  String bestRunAhead(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '+$pointsString';
  }

  @override
  String get newBestLabel => 'Rekor baru';

  @override
  String bestRunSemantics(int score, int percent) {
    final intl.NumberFormat scoreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String scoreString = scoreNumberFormat.format(score);

    return 'Terbaik $scoreString, $percent persen';
  }

  @override
  String bestRunAheadSemantics(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'Unggul $pointsString dari terbaikmu';
  }

  @override
  String get themeChristmasNewYear => 'Natal & Tahun Baru';

  @override
  String get themeLunarNewYear => 'Tahun Baru Imlek';

  @override
  String get themeGalleryTitle => 'Tema';

  @override
  String get themeGallerySeasonal => 'Musiman';

  @override
  String get themeStatusInSeason => 'Sedang berlangsung';

  @override
  String get themeApply => 'Terapkan';

  @override
  String get themeGalleryBack => 'Kembali';

  @override
  String themeSeasonBanner(String season, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$season aktif hingga $dateString. Pilih tampilan apa pun; pilihanmu tetap berlaku sampai musim berikutnya.';
  }

  @override
  String themeCardSelected(String theme) {
    return 'Tema $theme, dipilih';
  }

  @override
  String themeCardNotSelected(String theme) {
    return 'Tema $theme, tidak dipilih';
  }

  @override
  String get reduceMotion => 'Kurangi gerakan';

  @override
  String get reduceMotionHint => 'Efek, latar, dan transisi yang lebih tenang';

  @override
  String get keypadLayout => 'Papan tombol';

  @override
  String get keypadLayoutPhone => 'Ponsel (1-2-3)';

  @override
  String get keypadLayoutCalculator => 'Kalkulator (7-8-9)';

  @override
  String get keypadSwapKeys => 'Tukar acak & jeda';

  @override
  String get stepNudgeReady => 'Siap untuk ini';

  @override
  String get stepNudgeWarmUp => 'Pemanasan di sini';

  @override
  String get progressTitle => 'Kemajuanmu';

  @override
  String progressNeedRuns(String count, String mode) {
    return 'Mainkan $count ronde di $mode, lalu tren kamu akan muncul di sini.';
  }

  @override
  String progressAverage(String avg) {
    return 'Rata-rata 5 terakhirmu: $avg';
  }

  @override
  String progressAverageUp(String avg, String delta) {
    return 'Rata-rata 5 terakhirmu: $avg (naik $delta dari 5 sebelumnya)';
  }

  @override
  String progressAverageDown(String avg, String delta) {
    return 'Rata-rata 5 terakhirmu: $avg (turun $delta dari 5 sebelumnya)';
  }

  @override
  String get handicapTitle => 'Handikap';

  @override
  String get handicapNone => 'Tidak ada';

  @override
  String handicapSeconds(String seconds) {
    return '+$seconds dtk';
  }

  @override
  String get sprintTitle => 'Sprint · 60 dtk';

  @override
  String get sprintDescription =>
      'Berapa banyak yang bisa kamu selesaikan dalam satu menit?';

  @override
  String sprintBestLine(String n) {
    return 'Terbaik: $n';
  }

  @override
  String get sprintTimeLabel => 'Waktu';

  @override
  String get reactNice => 'Keren!';

  @override
  String get reactWow => 'Wow';

  @override
  String get reactClose => 'Nyaris';

  @override
  String get reactGg => 'GG';

  @override
  String get reactOpen => 'Reaksi';

  @override
  String get reactMute => 'Bisukan reaksi';

  @override
  String get reactUnmute => 'Tampilkan reaksi';

  @override
  String get missKeepGoing => 'Bukan yang itu — lanjutkan';

  @override
  String missSoCloseAnswer(String answer) {
    return 'Hampir! Jawabannya $answer';
  }

  @override
  String missAnswerWas(String answer) {
    return 'Jawabannya adalah $answer';
  }

  @override
  String get colourSafe => 'Warna ramah buta warna';

  @override
  String get colourSafeHint => 'Biru untuk benar, oranye untuk salah';

  @override
  String get feedbackCorrect => 'Benar';

  @override
  String get feedbackWrong => 'Salah';

  @override
  String get pacePaceLabel => 'Kecepatan';

  @override
  String pacePerAnswer(String s) {
    return '$s dtk / jawaban';
  }

  @override
  String pacePerPick(String s) {
    return '$s dtk / pilihan';
  }

  @override
  String paceFaster(String s) {
    return '$s dtk lebih cepat dari biasanya';
  }

  @override
  String paceSlower(String s) {
    return '$s dtk lebih lambat dari biasanya';
  }

  @override
  String get paceAboutUsual => 'Seperti biasanya';

  @override
  String paceNeedMore(int n, String difficulty) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Mainkan $n ronde lagi di $difficulty untuk melihat kecepatan biasamu',
      one:
          'Mainkan 1 ronde lagi di $difficulty untuk melihat kecepatan biasamu',
    );
    return '$_temp0';
  }

  @override
  String difficultyCardEasy(int seconds) {
    return 'Ketik angkanya · $seconds dtk per giliran';
  }

  @override
  String difficultyCardMedium(int seconds) {
    return 'Tambah & kurang · $seconds dtk';
  }

  @override
  String difficultyCardHard(int seconds) {
    return 'Kali & bagi · $seconds dtk';
  }

  @override
  String difficultyCardExtreme(int seconds) {
    return 'Campuran semuanya · $seconds dtk';
  }

  @override
  String get playARound => 'Main satu ronde';

  @override
  String continueWith(String mode) {
    return 'Lanjutkan · $mode';
  }

  @override
  String get connectionHelpPermissionMessage =>
      'NuCatch perlu izin Bluetooth untuk menemukan pemain di dekatmu.';

  @override
  String get connectionHelpCouldNotConnectMessage =>
      'Belum bisa terhubung. Pastikan Bluetooth menyala, lalu coba lagi.';

  @override
  String get connectionHelpOpenSettings => 'Buka Pengaturan';

  @override
  String get connectionHelpTryAgain => 'Coba lagi';

  @override
  String get connectionHelpPlayPassAndPlay => 'Main Oper & Main saja';

  @override
  String get combatHostWaitingHint =>
      'Minta teman di dekatmu membuka Pertarungan > Gabung di ponselnya.';

  @override
  String get breatherNudgeLine =>
      'Sesi yang seru! Mungkin peregangan sebentar satu menit?';

  @override
  String get breatherTakeBreak => 'Istirahat dulu';

  @override
  String get smallWinFirstRun => 'Ronde pertamamu selesai. Awal yang bagus!';

  @override
  String get smallWinFirstMedium => 'Ronde Sedang pertama. Naik level!';

  @override
  String get smallWinFirstHard => 'Ronde Sulit pertama. Berani sekali!';

  @override
  String get smallWinFirstExtreme => 'Ronde Ekstrem pertama. Mengesankan!';

  @override
  String get smallWinFirstSprint =>
      'Sprint pertama selesai. Tangan yang cepat!';

  @override
  String get smallWinFirstCombo =>
      'Pertama kali 5 berturut-turut. Ritme yang hebat!';

  @override
  String get hintLampLabel => 'Tampilkan digit pertama (setengah poin)';

  @override
  String get hintLampUsedLabel => 'Petunjuk sudah dipakai untuk angka ini';

  @override
  String get playerBadgeRowTitle => 'Lencana pemain';

  @override
  String get playerBadgeRowNotSet => 'Belum diatur';

  @override
  String get playerBadgeEditorTitle =>
      'Pilih nama panggilan dan simbol. Keduanya hanya tersimpan di perangkat ini.';

  @override
  String get playerBadgeNameHint => 'Nama panggilan';

  @override
  String get playerBadgeSave => 'Simpan';

  @override
  String get playerBadgeClear => 'Hapus';

  @override
  String playerBadgeGlyphLabel(int number) {
    return 'Simbol $number';
  }

  @override
  String get forfeitTapAgain => 'Ketuk lagi untuk menyerah';

  @override
  String get leaveTapAgain => 'Ketuk lagi untuk keluar';

  @override
  String gameOverScoreWithLevel(int level) {
    return 'Skor · Level $level';
  }

  @override
  String numberRingSemantics(String value) {
    return 'Angka $value';
  }

  @override
  String get keyShuffleSemantics => 'Acak';

  @override
  String get keyBackToMenuSemantics => 'Kembali ke menu';

  @override
  String get keyPauseSemantics => 'Jeda';

  @override
  String get keySubmitSemantics => 'Kirim';

  @override
  String get keypadSemantics => 'Papan tombol';

  @override
  String get keypadLeftSemantics => 'Papan tombol kiri';

  @override
  String get keypadRightSemantics => 'Papan tombol kanan';

  @override
  String get levelProgressSemantics => 'Progres level';

  @override
  String livesCountSemantics(int current, int total) {
    return '$current dari $total nyawa';
  }

  @override
  String starsCountSemantics(int current, int total) {
    return '$current dari $total bintang';
  }

  @override
  String seriesScore(int wins, int losses) {
    return 'Seri $wins – $losses';
  }
}
