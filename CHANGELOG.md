## Released on: 26/12/2026 (1)
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 118          | 1               | 2.8.30  |
| iOS      | 117          | 1               | 2.8.30  |

### Release note:
- Cumulative release of twenty-one approved ideas from the 2026-12-25 and 2026-12-26 batches (one commit each), including the iOS catch-up for 2.8.29.
- 2026-12-25: Personal Pace, Kind Miss, Hint Lamp, Continue caption (Pick Up Where You Left Off), Plain-Words Difficulty Cards, Not Just Color, Friendly Connection Help, Player Badge, Breather Nudge, Warm Empty States, Small Wins.
- 2026-12-26: Rematch Series, Back Means Pause, Readable Long Numbers (also fixes a crash on 10+ digit answers), Music Switch, Tidy Settings, Local Dates & Numbers, Screen Reader in Every Language, Pass & Play Pause Menu, Forfeit on Purpose, Level Reached.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.30 - 118 / 2.8.30 - 117 _ Kind Miss + Not Just Color + Personal Pace + Plain-Words Difficulty + Warm Empty States & Continue caption + Friendly Connection Help + Breather Nudge + Small Wins + Hint Lamp + Player Badge + Rematch Series + Back Means Pause + Readable Long Numbers (10+ digit crash fix) + Music Switch + Tidy Settings + Local Dates & Numbers + Screen Reader in Every Language + Pass & Play Pause Menu + Forfeit on Purpose + Level Reached `

#### Brief for Store's new update:

_ Twenty-one friendlier touches. A missed answer now says "So close! The answer was 42", right and wrong are shown by icon, motion and sound as well as color, and Game Over shows your personal pace and the level you reached.
_ Pick a nickname and avatar, see a running Series tally in rematches, read long numbers in groups of three (and very long answers no longer crash), and turn the music off on its own. Difficulty cards explain themselves, Settings is tidier, the back button pauses a round, leaving a duel takes a second tap, and the screen reader, dates and numbers speak your language.
_ Hai mươi mốt cải tiến thân thiện hơn. Trả lời sai giờ nhẹ nhàng báo "Suýt đúng rồi! Đáp án là 42", đúng/sai được thể hiện bằng biểu tượng, chuyển động và âm thanh chứ không chỉ bằng màu, và màn Game Over cho thấy tốc độ cá nhân cùng cấp độ bạn đạt được.
_ Chọn biệt danh và ảnh đại diện, xem tỉ số Series khi đấu lại, số dài được nhóm ba chữ số (đáp án rất dài không còn gây lỗi), và có thể tắt riêng nhạc nền. Thẻ Độ khó tự giải thích, Cài đặt gọn gàng hơn, nút Back sẽ tạm dừng ván chơi, thoát trận đấu cần chạm hai lần, và trình đọc màn hình, ngày tháng, số theo đúng ngôn ngữ của bạn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.30.1 --build-number=118 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.30 --build-number=117.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.30 --build-number=118 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.30 --build-number=117 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.30.1 build_number:118)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.30 build_number:117.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.30 build_number:118 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.30 build_number:117 submit:true update_screenshots:false)`

## Released on: 24/12/2026 (3)
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 117          | 1                 | 2.8.29  |
| iOS      | 116          | 1                 | 2.8.29  |

### Release note:
- Cumulative release of eight approved ideas of 2026-12-24 (one commit each on `feature_batch_2026_12_24`); two more (Second Wind, Home-Screen Widget) stay blocked on store/ad-unit setup.
- **60-Second Sprint**: a one-minute solo drill (no lives, 1 point per answer, local best only, never on the leaderboard) (`lib/blocs/objects/turn/turn_bloc.dart`, `nu_difficulty_screen.dart`). Idea 2026-12-24-02.
- **Keypad Layout & Hand Swap**: digit order and left-hand mirror (`NuKeypadPrefs`). Idea 2026-12-24-03.
- **Calm Motion**: in-app reduce-motion toggle (`nu_reduce_motion.dart`). Idea 2026-12-24-04.
- **Score Count-Up**: Game Over score counts up in place. Idea 2026-12-24-05.
- **Fair Duel**: per-player time handicap in Pass & Play (`pass_play_handicap.dart`). Idea 2026-12-24-07.
- **Your Progress**: trend card on Top Score from local run history (`run_history.dart`, `progress_trend.dart`). Idea 2026-12-24-08.
- **Quick Reactions**: four fixed reactions in Combat over the existing transport; old clients ignore them (`CombatMessageType.reaction`, `nu_reaction_bar.dart`). Idea 2026-12-24-09.
- **Step-Up Nudge**: Difficulty suggests the next level (`step_up_nudge.dart`). Idea 2026-12-24-10.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.29 - 117 / 2.8.29 - 116 _ 60-Second Sprint + keypad layout & hand swap + Calm Motion + score count-up + Fair Duel handicap + Your Progress + Quick Reactions + Step-Up Nudge `

#### Brief for Store's new update:

_ Eight small upgrades. Try the new 60-Second Sprint from the Difficulty screen, tune the keypad (digit order, left-hand mirror) and switch on Calm Motion in Settings, and watch your Game Over score count up.
_ Difficulty now suggests your next step, Top Score shows your own progress trend, Pass & Play has a fair time handicap, and Combat has four friendly quick reactions.
_ Tám nâng cấp nhỏ. Thử chế độ Chạy nước rút 60 giây ở màn hình Độ khó, tùy chỉnh bàn phím (thứ tự số, đảo trái tay) và bật Chuyển động nhẹ trong Cài đặt, rồi xem điểm Game Over tăng dần.
_ Màn hình Độ khó giờ gợi ý bước tiếp theo, Điểm cao hiển thị xu hướng tiến bộ của bạn, Pass & Play có chấp thời gian công bằng, và Combat có bốn biểu cảm nhanh thân thiện.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.29.1 --build-number=117 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.29 --build-number=116.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.29 --build-number=117 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.29 --build-number=116 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.29.1 build_number:117)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.29 build_number:116.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.29 build_number:117 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.29 build_number:116 submit:true update_screenshots:false)`

---

## Released on: 24/12/2026 (2)
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 116          | 1                 | 2.8.28  |
| iOS      | 115          | 1                 | 2.8.28  |

### Release note:
- Cumulative release of two features on `master`. Version 2.8.27 (Android 115 / iOS 114) was drafted but **never shipped to any store**; its content is folded into this block and the 2.8.27 block was removed.
- **Just-in-Time Practice**: a new player no longer walks through 27 tour steps before the first game. Regular practice follows the menu tour; Pick Right, Combat and Pass & Play practice start the first time each mode is opened (`lib/blocs/objects/tutorial/tutorial_cubit.dart`, `tutorial_arc_progress.dart`, `lib/helpers/tutorial_script.dart`, navs and wired screens). Idea 2026-12-24-01.
- **Theme Gallery**: Settings gains a visual live-preview theme picker so every look can be seen before it is chosen (`lib/design/screens/nu_theme_gallery_screen.dart`, `nu_theme_preview_card.dart`, `nu_theme_preview_pane.dart`, `nu_theme_swatch_dots.dart`, `nu_theme_cubit.dart`). Idea 2026-12-18-01.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.28 - 116 / 2.8.28 - 115 _ Just-in-Time Practice (each mode's practice runs the first time you open it) + Theme Gallery (preview every look before you pick it) `

#### Brief for Store's new update:

_ Each practice now teaches itself the first time you open that mode: Regular right after the menu tour, then Pick Right and Combat the first time you play them, instead of 27 steps up front.
_ New Theme Gallery in Settings: preview every look on a live mini screen before you pick it.
_ Mỗi phần luyện tập giờ xuất hiện đúng lần đầu bạn mở chế độ đó: Regular ngay sau phần hướng dẫn menu, rồi Pick Right và Combat ở lần chơi đầu tiên, thay vì 27 bước ngay từ đầu.
_ Thư viện giao diện mới trong Cài đặt: xem trước mọi giao diện trên một màn hình mini trực tiếp trước khi chọn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.28.1 --build-number=116 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.28 --build-number=115.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.28 --build-number=116 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.28 --build-number=115 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.28.1 build_number:116)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.28 build_number:115.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.28 build_number:116 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.28 build_number:115 submit:true update_screenshots:false)`

---

## Released on: 23/12/2026 (1)
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 114          | 1                 | 2.8.25  |
| iOS      | 113          | 1                 | 2.8.26  |

### Release note:
- iOS-only re-cut of the **Level-Up Moment** fix: the new life star animates in place on the HUD the moment it appears; the "+1" chip and the flight from the ring are gone (`lib/design/widgets/nu_level_up_beat.dart`, `lib/design/screens/nu_gameplay_screen.dart`). Android stays at 2.8.25 (114).

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.25 - 114 / 2.8.26 - 113 _ Level-Up Moment: the new life star now animates in place on the HUD the moment it appears (no +1 chip, no flight from the ring) `

#### Brief for Store's new update:

_ When you level up, your new life star now pops in right on the HUD the moment it appears, with no extra +1 chip or flying animation.
_ Khi lên cấp, ngôi sao mạng mới giờ xuất hiện ngay trên HUD đúng lúc nó được thêm, không còn chip +1 hay hiệu ứng bay từ vòng số.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.25.1 --build-number=114 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.26 --build-number=113.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.25 --build-number=114 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.26 --build-number=113 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.25.1 build_number:114)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.26 build_number:113.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.25 build_number:114 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.26 build_number:113 submit:true update_screenshots:false)`

---

## Released on: 22/12/2026 (1)
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 114          | 1                 | 2.8.25  |
| iOS      | 112          | 1                 | 2.8.25  |

### Release note:
- Fixed the **Level-Up Moment**: the new life star now animates in place on the HUD the moment it appears; the "+1" chip and the flight from the ring are gone (`lib/design/widgets/nu_level_up_beat.dart`, `lib/design/screens/nu_gameplay_screen.dart`).

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.25 - 114 / 2.8.25 - 112 _ Level-Up Moment: the new life star now animates in place on the HUD the moment it appears (no +1 chip, no flight from the ring) `

#### Brief for Store's new update:

_ When you level up, your new life star now pops in right on the HUD the moment it appears, with no extra +1 chip or flying animation.
_ Khi lên cấp, ngôi sao mạng mới giờ xuất hiện ngay trên HUD đúng lúc nó được thêm, không còn chip +1 hay hiệu ứng bay từ vòng số.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.25.1 --build-number=114 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.25 --build-number=112.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.25 --build-number=114 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.25 --build-number=112 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.25.1 build_number:114)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.25 build_number:112.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.25 build_number:114 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.25 build_number:112 submit:true update_screenshots:false)`

---

## Released on: 20/12/2026 (1)
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 113          | 1                 | 2.8.24  |
| iOS      | 111          | 1                 | 2.8.24  |

### Release note:
- Added **Best-Run Chase** to Solo Regular and Pick Right: the HUD now shows a live track toward your personal best for the current difficulty (`NuBestTrack`, `lib/design/widgets/nu_best_track.dart`; best resolved by `lib/helpers/best_run.dart`, wired by `nu_best_chase_wiring.dart`), a gold "+N" once you are ahead, and a one-time mid-run **NEW BEST** moment (`NuNewBestBeat`, `lib/design/widgets/nu_new_best_beat.dart`) when the score first passes the old record. `NuHud` was reworked to host the track. Scoring, lives and Combat are unchanged; the in-game tutorial skips it. Reduced motion fades only.
- Added the Best-Run Chase strings in all 10 locales (native-speaker review pending). Idea report: `docs/marketing-ideas/reports/2026-12-19-01-best-run-chase.md`.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.24 - 113 / 2.8.24 - 111 _ Add Best-Run Chase — a live personal-best track in the Solo HUD and a NEW BEST moment `

#### Brief for Store's new update:

_ While you play Solo, a gold marker now tracks your personal best so you can see how close you are to beating it, and a NEW BEST celebration plays the moment you pass it.
_ Khi chơi đơn, một dấu mốc vàng giờ theo dõi kỷ lục cá nhân để bạn biết mình sắp phá kỷ lục đến đâu, và hiệu ứng NEW BEST xuất hiện ngay khoảnh khắc bạn vượt qua nó.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.24.1 --build-number=113 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.24 --build-number=111.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.24 --build-number=113 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.24 --build-number=111 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.24.1 build_number:113)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.24 build_number:111.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.24 build_number:113 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.24 build_number:111 submit:true auto_release:true update_screenshots:false)`

---

## Released on: 16/12/2026 (1)
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 112          | 1                 | 2.8.23  |
| iOS      | 110          | 1                 | 2.8.23  |

### Release note:
- Added the **Level-Up Moment** to Solo Regular and Pick Right: finishing a level now plays a short overlay over the number ring (`NuLevelUpBeat`, `lib/design/widgets/nu_level_up_beat.dart`, wired by `nu_level_up_wiring.dart`) using the existing `NuReward` level-up look with a "LEVEL {n}" label. Regular also shows a "+1 digit" hint and a gold "+1" chip that flies onto the HUD lives row; Pick Right gets a compact version with no chip (its HUD shows no lives). Combat is unchanged; the in-game tutorial skips it.
- The pause after a level-up answer is longer (Regular 1600 ms, was 1000; Pick Right 640 ms, was 400) so the beat is seen; other answers keep their timing. Scoring, the +1 life and the correct_up sound are unchanged. New `NuMotion.levelUpBeat` (900 ms) timing value; reduced motion fades only; screen readers announce "Level {n}".
- Added `levelUpLabel` and `levelUpDigitHint` strings in all 10 locales (native-speaker review pending). Design spec: `.agents/specs/level-up-moment-ui-spec.md`.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.23 - 112 / 2.8.23 - 110 _ Add Level-Up Moment — a visible celebration beat when you rise a level in Solo play`

#### Brief for Store's new update:

_ Rising a level in Solo play is now a real moment: a LEVEL celebration plays over the number, your new extra life flies into the lives row, and you get a heads-up that numbers are getting longer.
_ Lên cấp trong chế độ chơi đơn giờ là một khoảnh khắc thực sự: hiệu ứng LEVEL xuất hiện trên con số, mạng sống mới bay vào hàng mạng và bạn được báo trước rằng các con số sẽ dài hơn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.23.1 --build-number=112 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.23 --build-number=110.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.23 --build-number=112 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.23 --build-number=110 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.23.1 build_number:112)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.23 build_number:110.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.23 build_number:112 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.23 build_number:110 submit:true update_screenshots:false)`

---

## Released on: 15/12/2026 (1)
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 111          | 1                 | 2.8.22  |
| iOS      | 109          | 1                 | 2.8.22  |

### Release note:
- Added **Combo Word Bursts** to Solo Regular play: when the Momentum Combo streak reaches a milestone — 2, 3, 4, 6, then 10 and every +5 — the number ring plays an emotion word burst (NOT BAD, GOOD, GREAT, PERFECT, UNREAL). Built as one shared data-driven renderer, `NuEmotionBurst` (`lib/design/widgets/nu_emotion_burst.dart`), with one preset per word in `nu_emotion_burst_presets.dart` (word, duration, colors, glow, spark groups/trails, shockwaves, flash, optional edge vignette — all from `NuTheme`/`NuMotion`). Milestone selection lives in `lib/helpers/combo_words.dart`; scoring, multipliers, streak rules and audio are unchanged. Reduced motion shows only the word fading in and out. Pick Right keeps the compact `NuComboBurst`.
- Milestone streaks now use a tier-scaled haptic pattern instead of the single default tap (`TurnBloc._vibrateCorrectAnswer`); non-milestone answers and the in-game tutorial keep the existing haptic. Replaced the removed combo meter (`nu_combo_meter.dart`) with a localized screen-reader announcement of the word; added `comboWord*` strings in all 10 locales.
- The solved number now explodes faster on the Regular screen (350 ms instead of 600 ms) via a new optional `NuNumberRing.explodeDuration`; other modes keep 600 ms.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.22 - 111 / 2.8.22 - 109 _ Add Combo Word Bursts — emotion words and bursts for Solo streaks, faster number explode`

#### Brief for Store's new update:

_ Hit a streak in Solo play and the number now bursts into an emotion word — Not Bad, Good, Great, Perfect, Unreal — with sparks, shockwaves and a matching vibration. The solved number also explodes away faster.
_ Đạt chuỗi trả lời đúng trong chế độ chơi đơn, con số giờ bùng nổ thành các từ cảm xúc — Not Bad, Good, Great, Perfect, Unreal — kèm tia lửa, sóng xung kích và rung tương ứng. Con số đã giải cũng biến mất nhanh hơn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.22.1 --build-number=111 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.22 --build-number=109.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.22 --build-number=111 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.22 --build-number=109 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.22.1 build_number:111)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.22 build_number:109.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.22 build_number:111 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.22 build_number:109 submit:true update_screenshots:false)`

---

## Released on: 09/12/2026 (3)
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 110          | 1                 | 2.8.21  |
| iOS      | 108          | 1                 | 2.8.21  |

### Release note:
- Fixed same-device "Pass & Play" Combat duel (`lib/screens/menu_screens/player/nu_local_duel_screen_wired.dart`) hardcoding the literal strings `'Player 1'`/`'Player 2'` for both players' live panel labels and end-of-match result-panel labels instead of reading them from `AppLocalizations` — added new `localDuelPlayer1`/`localDuelPlayer2` keys (translated into all 10 locales) and wired the screen to use them.
- Closed a pre-existing cross-locale translation gap flagged by `flutter gen-l10n`'s `untranslated_messages.txt`: 61 keys were missing from `de`/`es`/`fr`/`hi`/`id`/`th`/`zh`, 60 from `ja`, and 4 (`combatLocalDuel`, `combatLocalDuelDescription`, `tourAboutTitle`, `tourAboutDesc`) from `vi` — all genuinely-used production strings (menu/settings/difficulty/game-over/combat/update-prompt text) that were silently falling back to English in those locales. Translated and added all of them; `untranslated_messages.txt` now reports `{}`.
- Fixed `integration_test/local_duel_phone_walkthrough_test.dart`, which asserted a stale end-of-match UI (a shared `NuDialog` + literal `'Player 2 Wins!'` text) that no longer matches the current per-half inline result-panel implementation (`t.youWin`/`t.youLose`, independent `NuPrimaryButton`/`NuLinkButton` per half) — rewritten to mirror the already-correct `test/screens/local_duel_full_match_test.dart` pattern.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.21 - 110 / 2.8.21 - 108 _ Fix hardcoded Pass & Play player labels and close full cross-locale translation gap`

#### Brief for Store's new update:

_ Fixed the same-device "Pass & Play" mode showing English player labels regardless of your language setting.
_ Completed translations across all supported languages — settings, difficulty, game-over, and Combat screens now stay fully in your language.
_ Đã khắc phục lỗi chế độ "Chuyền Tay Chơi" hiển thị nhãn người chơi bằng tiếng Anh dù đã đổi ngôn ngữ.
_ Hoàn thiện bản dịch cho tất cả ngôn ngữ được hỗ trợ — màn hình cài đặt, độ khó, kết thúc trò chơi và Đối Kháng nay hiển thị đầy đủ bằng ngôn ngữ của bạn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.21.1 --build-number=110 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.21 --build-number=108.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.21 --build-number=110 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.21 --build-number=108 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.21.1 build_number:110)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.21 build_number:108.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.21 build_number:110 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.21 build_number:108 submit:true update_screenshots:false)`

---

## Released on: 09/12/2026 (2)
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 109          | 1                 | 2.8.20  |
| iOS      | 107          | 1                 | 2.8.20  |

### Release note:
- Fixed `NuHomeScreenWired.dispose()` (`lib/screens/menu_screens/nu_home_screen_wired.dart`) calling `context.read<AudioBloc>()` directly inside `dispose()`, which is unsafe once the widget tree starts unmounting (ancestors can already be deactivated) and threw "Looking up a deactivated widget's ancestor is unsafe" during a full-app teardown. Found while verifying the 2.8.19/108 hotfix via `tool/screenshots/capture.sh`'s store-screenshot walkthrough. Fix: cache the `AudioBloc` reference in `initState` and reuse it in `dispose()` instead of re-reading `context`.
- Refreshed iOS store screenshots (iPad Pro 13-inch, iPhone 16 Pro Max; English + Vietnamese) via `tool/screenshots/capture.sh`. Android store screenshots are unchanged this release — the Android leg of the same capture run hit an unrelated, pre-existing `audioplayers` teardown issue in skeleton_core's shared `AudioBloc` (a lingering `FramePositionUpdater` frame callback survives past test teardown) that stopped the Android screenshot capture before it reached the copy step; tracked as a follow-up, not blocking for this release.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.20 - 109 / 2.8.20 - 107 _ Fix unsafe context.read() in NuHomeScreenWired.dispose() and refresh iOS store screenshots`

#### Brief for Store's new update:

_ General stability improvements.
_ Updated screenshots.
_ Cải thiện độ ổn định chung.
_ Cập nhật ảnh chụp màn hình.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.20.1 --build-number=109 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.20 --build-number=107.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.20 --build-number=109 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.20 --build-number=107 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.20.1 build_number:109)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.20 build_number:107.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.20 build_number:109 update_screenshots:true)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.20 build_number:107 submit:true update_screenshots:true)`

---

## Released on: 09/12/2026 (hotfix)
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 108          | 1                 | 2.8.19  |
| iOS      | 106          | 1                 | 2.8.19  |

### Release note:
- **Emergency Android-only hotfix**: build 107 (and very likely 106, the prior live release) crashed on launch for every Android device — `FATAL EXCEPTION` in `androidx.startup.InitializationProvider` → `WorkManagerInitializer` → `WorkDatabase`. Root cause: Flutter 3.50.1's Gradle plugin turns on R8 minification by default for release builds; the project never shipped a `proguard-rules.pro`/`proguardFiles` line, so R8 stripped/renamed Room's generated `WorkDatabase_Impl` class (instantiated by name via reflection), which `androidx.work:work-runtime:2.7.0` (pulled in transitively by Google Mobile Ads' `play-services-ads-api:25.1.0`, never resolved upward by Gradle) needs at startup. Fix: forced `androidx.work:work-runtime` to `2.9.1` and added explicit `-keep` rules for Room/WorkManager generated classes in a new `android/app/proguard-rules.pro`, wired via `proguardFiles` in `android/app/build.gradle`. Verified fixed by reproducing the crash and confirming the fix on two emulators (a 16KB-page-size image and a standard image) with a real release APK before this release.
- **iOS is not part of this hotfix** — WorkManager/Room are Android-only, iOS 2.8.19 build 106 (already submitted to App Store Connect with auto-release) is unaffected and must not be redeployed from this block.

### Git note release:

#### Command for copilot

`[Hotfix] Version 2.8.19 - 108 (Android only) _ Fix universal launch crash from R8-stripped WorkManager/Room generated classes`

#### Brief for Store's new update:

_ Fixed a crash on launch affecting some Android devices.
_ Đã khắc phục lỗi gây thoát ứng dụng khi khởi động trên một số thiết bị Android.

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.19 --build-number=108 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.19 build_number:108 update_screenshots:false)`

---

## Released on: 09/12/2026
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 107          | 1                 | 2.8.19  |
| iOS      | 106          | 1                 | 2.8.19  |

### Release note:
- Added Momentum Combo Meter in Solo play — chain fast correct answers to build a multiplier for bonus points and an escalating HUD, with a new "Best combo" stat on Game Over
- Production build numbers bumped to 107 (Android) / 106 (iOS) after the original 106/105 pair collided with the staging builds (106/105.1) already live on Play internal / TestFlight for this version — each store requires production's build number to be strictly higher than any test-track build already registered for the same version string.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.19 - 107 / 2.8.19 - 106 _ Added Momentum Combo Meter for Solo play — chain correct answers for bonus points and a new best-combo stat`

#### Brief for Store's new update:

_ New: Momentum Combo Meter — chain consecutive correct answers in Solo play to build a multiplier for bonus points and a more energized screen.
_ Beat your best combo, now shown on the Game Over screen. Plus general improvements.
_ Mới: Thước đo Combo Đà — trả lời đúng liên tiếp trong chế độ Chơi đơn để tăng hệ số nhân, nhận điểm thưởng và màn hình sống động hơn.
_ Vượt qua chuỗi combo tốt nhất của bạn, nay hiển thị ở màn hình Kết thúc. Cùng các cải tiến chung.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.19.1 --build-number=106 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.19 --build-number=105.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.19 --build-number=107 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.19 --build-number=106 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.19.1 build_number:106)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.19 build_number:105.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.19 build_number:107 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.19 build_number:106 submit:true update_screenshots:false)`

---

## Released on: 30/11/2026
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 105          | 1                 | 2.8.18  |
| iOS      | 104          | 1                 | 2.8.18  |

### Release note:
- Added local duel combat mode (1-v-1 on a single device, phone and tablet layouts); general improvements and bug fixes

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.18 - 105 / 2.8.18 - 104 _ Added local duel combat mode; general improvements and bug fixes`

#### Brief for Store's new update:

_ New: Local Duel mode — challenge a friend to 1-v-1 Combat on a single device, with layouts tuned for phone and tablet.
_ General improvements and bug fixes for a smoother experience.
_ Mới: Chế độ Đấu tay đôi tại chỗ — thử tài 1 chọi 1 với bạn ngay trên một thiết bị, bố cục được tối ưu cho điện thoại và máy tính bảng.
_ Cải tiến chung và khắc phục lỗi để mang lại trải nghiệm mượt mà hơn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.18.1 --build-number=105 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.18 --build-number=104.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.18 --build-number=105 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.18 --build-number=104 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.18.1 build_number:105)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.18 build_number:104.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.18 build_number:105 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.18 build_number:104 submit:true update_screenshots:false)`

---

## Released on: 24/11/2026
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 104          | 1                 | 2.8.17  |
| iOS      | 103          | 1                 | 2.8.17  |

### Release note:
- General improvements and bug fixes

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.17 - 104 / 2.8.17 - 103 _ General improvements and bug fixes`

#### Brief for Store's new update:

_ General improvements and bug fixes for a smoother experience.
_ Cải tiến chung và khắc phục lỗi để mang lại trải nghiệm mượt mà hơn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.17.1 --build-number=104 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.17 --build-number=103.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.17 --build-number=104 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.17 --build-number=103 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.17.1 build_number:104)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.17 build_number:103.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.17 build_number:104 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.17 build_number:103 submit:true update_screenshots:false)`

---

## Released on: 20/11/2026
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 103          | 1                 | 2.8.16  |
| iOS      | 102          | 1                 | 2.8.16  |

### Release note:
- Settings: all 8 Nu themes selectable with full localization; logo artwork compliance fix across themes

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.16 - 103 / 2.8.16 - 102 _ Settings: all 8 Nu themes selectable with full localization; logo artwork compliance fix across themes`

#### Brief for Store's new update:

_ New: choose from 8 vibrant visual themes in Settings — Teal Glow, Neon Arcade, Cosmic, Retro Pixel, Bold Swiss, Clay Toy, Doodle Notebook, and Holo HUD.
_ Visual polish and bug fixes across the app.
_ Mới: chọn một trong 8 giao diện hình ảnh sống động trong Cài đặt — Teal Glow, Neon Arcade, Cosmic, Retro Pixel, Bold Swiss, Clay Toy, Doodle Notebook và Holo HUD.
_ Cải thiện hình ảnh và sửa lỗi trong toàn bộ ứng dụng.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.16.1 --build-number=103 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.16 --build-number=102.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.16 --build-number=103 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.16 --build-number=102 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.16.1 build_number:103)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.16 build_number:102.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.16 build_number:103 update_screenshots:true)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.16 build_number:102 submit:true update_screenshots:true)`

---

## Released on: 20/11/2026
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 102          | 1                 | 2.8.15  |
| iOS      | 101          | 1                 | 2.8.15  |

### Release note:
- Nu design system: all 8 visual themes implemented and registered

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.15 - 102 / 2.8.15 - 101 _ Nu design system: all 8 visual themes implemented and registered`

#### Brief for Store's new update:

_ General app updates and performance improvements.
_ Under-the-hood design system enhancements, laying groundwork for future visual theme options.
_ Cập nhật ứng dụng và cải thiện hiệu suất tổng thể.
_ Cải tiến hệ thống thiết kế nền tảng, chuẩn bị cho các tùy chọn giao diện trong tương lai.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.15.1 --build-number=102 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.15 --build-number=101.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.15 --build-number=102 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.15 --build-number=101 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.15.1 build_number:102)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.15 build_number:101.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.15 build_number:102 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.15 build_number:101 submit:true update_screenshots:false)`

---

## Released on: 14/11/2026
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 101          | 1                 | 2.8.15  |
| iOS      | 100          | 1                 | 2.8.15  |

### Release note:
- General update and improvements

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.15 - 101 / 2.8.15 - 100 _ General update and improvements`

#### Brief for Store's new update:

_ General app updates and improvements across the platform.
_ Bug fixes and performance enhancements.
_ Cập nhật và cải thiện ứng dụng chung trên nền tảng.
_ Sửa lỗi và nâng cao hiệu suất.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.15.1 --build-number=101 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.15 --build-number=100.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.15 --build-number=101 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.15 --build-number=100 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.15.1 build_number:101)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.15 build_number:100.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.15 build_number:101 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.15 build_number:100 submit:true update_screenshots:false)`

---

## Released on: 07/11/2026
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 100          | 1                 | 2.8.15  |
| iOS      | 99           | 1                 | 2.8.15  |

### Release note:
- Core theme system refactor and UI consistency improvements

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.15 - 100 / 2.8.15 - 99 _ Core theme system refactor and UI consistency improvements`

#### Brief for Store's new update:

_ Refactored core theme system with inheritance-based architecture for improved maintainability.
_ Enhanced UI consistency across all screens and components.
_ Cấu trúc lại hệ thống chủ đề cốt lõi với kiến trúc dựa trên kế thừa để cải thiện khả năng bảo trì.
_ Tăng cường tính nhất quán của giao diện người dùng trên tất cả các màn hình và thành phần.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.15.1 --build-number=100 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.15 --build-number=99.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.15 --build-number=100 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.15 --build-number=99 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.15.1 build_number:100)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.15 build_number:99.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.15 build_number:100 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.15 build_number:99 submit:true update_screenshots:false)`

---

## Released on: 07/11/2026
### Version:
| Platform | Build Number | Test Build Number | Version |
|----------|--------------|-------------------|---------|
| Android  | 99           | 1                 | 2.8.15  |
| iOS      | 98           | 1                 | 2.8.15  |

### Release note:
- General update and improvements

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.15 - 99 / 2.8.15 - 98 _ General update and improvements`

#### Brief for Store's new update:

_ General app updates and improvements across the platform.
_ Bug fixes and performance enhancements.
_ Cập nhật và cải thiện ứng dụng chung trên nền tảng.
_ Sửa lỗi và cải thiện hiệu năng.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.15.1 --build-number=99 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.15 --build-number=98.1 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.15 --build-number=99 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.15 --build-number=98 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.15.1 build_number:99)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.15 build_number:98.1)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.15 build_number:99 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.15 build_number:98 submit:true update_screenshots:false)`

---

## Released on: 07/11/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 98           | 2.8.15  |
| iOS      | 97           | 2.8.15  |

### Release note:
- Improve trophy visual quality and animation performance

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.15 - 98 / 2.8.15 - 97 _ Improve trophy visual quality and animation performance`

#### Brief for Store's new update:

_ Enhanced visual quality of the trophy on the win screen.
_ Improved performance and animation smoothness.
_ Nâng cao chất lượng hình ảnh cúp trên màn hình chiến thắng.
_ Cải thiện hiệu năng và độ mượt của hoạt ảnh.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.15.0 --build-number=98 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.15 --build-number=97.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.15 --build-number=98 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.15 --build-number=97 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.15.0 build_number:98)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.15 build_number:97.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.15 build_number:98 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.15 build_number:97 submit:true update_screenshots:false)`

---
## Released on: 17/04/2025
### App core:
Version: 1.0.15
[GitHub Repository](https://github.com/macromilldev/app_core.git)

### Custom version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 411          | 3.7.18  |
| iOS      | 267          | 5.6.13  |

### Release note:
- Update ErrorResponseModel to log non-fatal errors to Firebase Crashlytics

### Git note release: 
#### Command for copilot
    Generate the message using the `Git message template`, `Flutter build for Android`, `Flutter build for iOS`

    `[Builded] Version 3.7.18 - 411 / 5.6.13 - 267 _ Update ErrorResponseModel to log non-fatal errors to Firebase Crashlytics`

    Flutter build for Android
    ```flutter build appbundle --build-name=3.7.18 --build-number=411 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=5.6.13 --build-number=267 --release```

---
## Released on: 07/05/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 35           | 2.0.0  |
| iOS      | 36           | 2.0.0  |

### Release note:
- Build the latest version of the app using Flutter to ensure all updates and enhancements are included.
_ Update README and build.gradle for versioning and signing configuration; add keystore for release builds

### Git note release: 
#### Command for copilot
    Generate the message using the `Git message template`, `Flutter build for Android`, `Flutter build for iOS`

    `[Builded] Version 2.0.0 - 35 / 2.0.0 - 36 _ Build the latest version of the app using Flutter to ensure all updates and enhancements are included`

    Flutter build for Android
    ```flutter build appbundle --build-name=2.0.0 --build-number=35 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.0.0 --build-number=36 --release```
---
## Released on: 14/05/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 36           | 2.0.1  |
| iOS      | 40           | 2.0.0  |

### Release note:
Update app icons and privacy information; enhance play screen layout

- Replaced multiple app icon images in the iOS asset catalog with updated versions.
- Added PrivacyInfo.xcprivacy file for privacy settings.
- Modified main.dart to disable the debug banner.
- Enhanced play_screen.dart layout for better responsiveness on tablet devices.

### Git note release: 
#### Command for copilot
    Generate the message using the `Git message template`, `Flutter build for Android`, `Flutter build for iOS`

    `[Builded] Version 2.0.1 - 36 / 2.0.0 - 40 _ Update app icons and privacy information; enhance play screen layout`

    Flutter build for Android
    ```flutter build appbundle --build-name=2.0.1 --build-number=36 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.0.0 --build-number=40 --release```
---
## Released on: 08/06/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 37           | 2.0.2  |
| iOS      | 41           | 2.0.1  |

### Release note:
feat: Add QR code scanning functionality and localization support for scan instructions

### Git note release: 
#### Command for copilot
    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.0.2 - 37 / 2.0.1 - 41 _ Add QR code scanning functionality and localization support for scan instructions

    **Store notices / What's new / Summary:**

    - **English:**  
        - Introduced QR code scanning feature for enhanced user interaction.  
        - Added localization for scan instructions to support multiple languages.  
        - Improved user experience and accessibility.

    - **Tiếng Việt:**  
        - Đã thêm tính năng quét mã QR giúp tương tác người dùng tốt hơn.  
        - Bổ sung đa ngôn ngữ cho hướng dẫn quét mã.  
        - Nâng cao trải nghiệm và khả năng tiếp cận cho người dùng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.0.2 --build-number=37 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.0.1 --build-number=41 --release```
    [Builded] Version 2.0.2 - 37 / 2.0.1 - 41 _ Add QR code scanning functionality and localization support for scan instructions

    **Store notices / What's new / Summary:**
    - Introduced QR code scanning feature for enhanced user interaction.
    - Added localization for scan instructions to support multiple languages.
    - Improved user experience and accessibility.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.0.2 --build-number=37 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.0.1 --build-number=41 --release```
---
## Released on: 12/06/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 38           | 2.0.3   |
| iOS      | 42           | 2.0.2   |

### Release note:
feat: Replace RankBadge with RankingSortingWidget for improved ranking display; update game over and play screens

### Git note release: 
#### Command for copilot
    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.0.3 - 38 / 2.0.2 - 42 _ Replace RankBadge with RankingSortingWidget for improved ranking display; update game over and play screens

    **Store notices / What's new / Summary:**

    - **English:**  
        - Updated game over and play screens for enhanced user experience.  
        - Improved UI consistency and performance.

    - **Tiếng Việt:**  
        - Cập nhật màn hình kết thúc trò chơi và màn hình chơi để nâng cao trải nghiệm người dùng.  
        - Cải thiện sự nhất quán giao diện và hiệu năng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.0.3 --build-number=38 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.0.2 --build-number=42 --release```
---
## Released on: 15/06/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 39           | 2.0.4   |
| iOS      | 43           | 2.0.3   |

### Release note:
feat: 
_ Add save success sound and vibration settings
_ Update event handling for game over
_ Update game over and play screens
_ Modify save recorded event handling
_ Add exit confirmation prompt in English and Vietnamese
_ Update localization and UI handling

### Git note release: 
#### Command for copilot
    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't metion any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.0.4 - 39 / 2.0.3 - 43 _ Add save success sound and vibration settings; update event handling and localization

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added sound and vibration options for save success.  
        - Improved event handling and screen updates.  
        - Enhanced localization and UI prompts.

    - **Tiếng Việt:**  
        - Thêm tùy chọn âm thanh và rung khi lưu thành công.  
        - Cải thiện xử lý sự kiện và cập nhật giao diện.  
        - Nâng cao đa ngôn ngữ và thông báo giao diện.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.0.4 --build-number=39 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.0.3 --build-number=43 --release```
---
---
## Released on: 26/07/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 40           | 2.0.5   |
| iOS      | 44           | 2.0.4   |

### Release note:
feat: 
_ Add the animation for the life remaining

### Git note release: 
#### Command for copilot
    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.0.5 - 40 / 2.0.4 - 44 _ Add animation for life remaining

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added animation for remaining lives to enhance visual feedback.

    - **Tiếng Việt:**  
        - Thêm hiệu ứng động cho số mạng còn lại để tăng trải nghiệm hình ảnh.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.0.5 --build-number=40 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.0.4 --build-number=44 --release```
---
---
## Released on: 12/08/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 41           | 2.1.0   |
| iOS      | 45           | 2.1.0   |

### Release note:
feat: 
_ Add the setting the difficult level

### Git note release: 
#### Command for copilot
    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.1.0 - 41 / 2.1.0 - 45 _ Add difficulty level setting

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added option to set difficulty level for a more personalized experience.

    - **Tiếng Việt:**  
        - Thêm tùy chọn thiết lập mức độ khó để cá nhân hóa trải nghiệm người dùng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.1.0 --build-number=41 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.1.0 --build-number=45 --release```
---
---
## Released on: 08/09/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 42           | 2.1.1   |
| iOS      | 46           | 2.1.1   |

### Release note:
feat: Update environment URLs, improve layout responsiveness, and enhance button functionality

### Git note release: 
#### Command for copilot
    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.1.1 - 42 / 2.1.1 - 46 _ Update environment URLs, improve layout responsiveness, and enhance button functionality

    **Store notices / What's new / Summary:**

    - **English:**  
        - Updated environment URLs for improved connectivity.  
        - Enhanced layout responsiveness across devices.  
        - Improved button functionality for better user experience.

    - **Tiếng Việt:**  
        - Cập nhật đường dẫn môi trường để kết nối tốt hơn.  
        - Nâng cao khả năng hiển thị giao diện trên nhiều thiết bị.  
        - Cải thiện chức năng nút bấm cho trải nghiệm người dùng tốt hơn.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.1.1 --build-number=42 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.1.1 --build-number=46 --release```
---
---
## Released on: 16/09/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 43           | 2.1.2   |
| iOS      | 47           | 2.1.2   |

### Release note:
feat: Implement difficulty settings, enhance UI responsiveness, and improve user experience across various screens

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.1.2 - 43 / 2.1.2 - 47 _ Implement difficulty settings, enhance UI responsiveness, and improve user experience across various screens

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added new difficulty settings for more flexible gameplay.  
        - Improved UI responsiveness and user experience on multiple screens.

    - **Tiếng Việt:**  
        - Thêm thiết lập độ khó mới cho trải nghiệm chơi linh hoạt hơn.  
        - Nâng cao khả năng phản hồi giao diện và trải nghiệm người dùng trên nhiều màn hình.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.1.2 --build-number=43 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.1.2 --build-number=47 --release```
---
---
## Released on: 17/09/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 44           | 2.1.3   |
| iOS      | 48           | 2.1.3   |

### Release note:
Update launcher icons and refactor UI components in various screens

- Updated launcher icons for different mipmap densities.
- Refactored the About Screen to improve layout and structure.
- Enhanced the Set Difficulty Screen with better state management and UI responsiveness.
- Improved the Setting Screen by organizing form fields and enhancing user experience.
- Refined the Top Score Details and Top Score Screens for better readability and maintainability.

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.1.3 - 44 / 2.1.3 - 48 _ Update launcher icons and refactor UI components in various screens

    **Store notices / What's new / Summary:**

    - **English:**  
        - Updated launcher icons for improved appearance.  
        - Refactored and enhanced UI components across multiple screens.

    - **Tiếng Việt:**  
        - Cập nhật biểu tượng ứng dụng cho giao diện đẹp hơn.  
        - Cải tiến và sắp xếp lại các thành phần giao diện trên nhiều màn hình.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.1.3 --build-number=44 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.1.3 --build-number=48 --release```
---
---
## Released on: 18/109/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 45           | 2.2.1   |
| iOS      | 49           | 2.2.1   |

### Release note:
Update the top recorded scores to be stored online

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.2.1 - 45 / 2.2.1 - 49 _ Update the top recorded scores to be stored online

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added online score storage for top recorded scores.  
        - Enhanced leaderboard functionality for better competition experience.

    - **Tiếng Việt:**  
        - Thêm tính năng lưu trữ điểm số cao nhất trực tuyến.  
        - Nâng cao chức năng bảng xếp hạng cho trải nghiệm cạnh tranh tốt hơn.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.2.1 --build-number=45 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.2.1 --build-number=49 --release```
---
---
## Released on: 19/10/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 46           | 2.2.2   |
| iOS      | 50           | 2.2.2   |

### Release note:
Update the top recorded scores to be stored online

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.2.2 - 46 / 2.2.2 - 50 _ Update the top recorded scores to be stored online

    **Store notices / What's new / Summary:**

    - **English:**  
        - Enhanced online score storage system for improved performance.  
        - Optimized leaderboard functionality and data synchronization.

    - **Tiếng Việt:**  
        - Nâng cao hệ thống lưu trữ điểm số trực tuyến để hiệu suất tốt hơn.  
        - Tối ưu hóa chức năng bảng xếp hạng và đồng bộ hóa dữ liệu.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.2.2 --build-number=46 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.2.2 --build-number=50 --release```
---
---
## Released on: 23/10/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 48           | 2.2.4   |
| iOS      | 52           | 2.2.4   |

### Release note:
Optimize the application

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`



    [Builded] Version 2.2.4 - 48 / 2.2.4 - 52 _ Optimize the application

    **Store notices / What's new / Summary:**

    - **English:**  
        - Improved application performance and stability.  
        - Enhanced user experience with optimized functionality.

    - **Tiếng Việt:**  
        - Cải thiện hiệu suất và tính ổn định của ứng dụng.  
        - Nâng cao trải nghiệm người dùng với chức năng được tối ưu hóa.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.2.4 --build-number=48 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.2.4 --build-number=52 --release```


---
---
## Released on: 19/10/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 46           | 2.2.2   |
| iOS      | 50           | 2.2.2   |

### Release note:
Update the top recorded scores to be stored online

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.2.2 - 46 / 2.2.2 - 50 _ Update the top recorded scores to be stored online

    **Store notices / What's new / Summary:**

    - **English:**  
        - Enhanced online score storage system for improved performance.  
        - Optimized leaderboard functionality and data synchronization.

    - **Tiếng Việt:**  
        - Nâng cao hệ thống lưu trữ điểm số trực tuyến để hiệu suất tốt hơn.  
        - Tối ưu hóa chức năng bảng xếp hạng và đồng bộ hóa dữ liệu.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.2.2 --build-number=46 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.2.2 --build-number=50 --release```
---
---
## Released on: 23/11/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 49           | 2.3.1   |
| iOS      | 53           | 2.3.1   |

### Release note:
feat: Implement leaderboard filtering by daily, weekly, and all-time periods; enhance localization support

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`


    [Builded] Version 2.3.1 - 49 / 2.3.1 - 53 _ Implement leaderboard filtering by daily, weekly, and all-time periods; enhance localization support

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added leaderboard filtering options for daily, weekly, and all-time periods.  
        - Enhanced localization support for better global user experience.

    - **Tiếng Việt:**  
        - Thêm tùy chọn lọc bảng xếp hạng theo ngày, tuần và tất cả thời gian.  
        - Nâng cao hỗ trợ đa ngôn ngữ cho trải nghiệm người dùng toàn cầu tốt hơn.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.3.1 --build-number=49 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.3.1 --build-number=53 --release```


---
---
## Released on: 23/11/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 50           | 2.3.2   |
| iOS      | 54           | 2.3.2   |

### Release note:
feat: Implement cache management for Firebase data and add refresh functionality

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`


    [Builded] Version 2.3.2 - 50 / 2.3.2 - 54 _ Implement cache management for Firebase data and add refresh functionality

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added cache management for improved data loading performance.  
        - Implemented refresh functionality for updated content.

    - **Tiếng Việt:**  
        - Thêm quản lý bộ nhớ đệm để cải thiện hiệu suất tải dữ liệu.  
        - Triển khai chức năng làm mới để cập nhật nội dung.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.3.2 --build-number=50 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.3.2 --build-number=54 --release```
---
---
## Released on: 23/11/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 51           | 2.3.3   |
| iOS      | 55           | 2.3.3   |

### Release note:
 Refactor MenuAlert layout to use Column and improve RankingSortingWidget integration
 Enhance RankingSortingWidget layout with improved padding and border adjustments
 Update TurnRecordedListBloc and TurnRecordedServices to use RankingPeriod enum for period handling

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`


    [Builded] Version 2.3.3 - 51 / 2.3.3 - 55 _ Improve app layout and user interface design

    **Store notices / What's new / Summary:**

    - **English:**  
        - Enhanced menu layout and ranking widget integration for better user experience.  
        - Improved UI responsiveness and visual consistency.

    - **Tiếng Việt:**  
        - Nâng cao bố cục menu và tích hợp widget xếp hạng để trải nghiệm người dùng tốt hơn.  
        - Cải thiện khả năng phản hồi giao diện và tính nhất quán hình ảnh.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.3.3 --build-number=51 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.3.3 --build-number=55 --release```
---
---
## Released on: 25/11/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 52           | 2.3.4   |
| iOS      | 56           | 2.3.4   |

### Release note:
feat: Implement Firebase Anonymous Authentication

- Added `firebase_auth: ^6.1.1` dependency to `pubspec.yaml`
- Created `AuthServices` class for handling authentication logic
- Updated `UserModel` to include `firebaseUserId` and `isAnonymous` fields
- Enhanced `UserServices` with `initializeAuth()` method for automatic anonymous sign-in
- Integrated Firebase authentication into `UserBloc`
- Added `FIREBASE_USER_ID` constant to `PreferencesKey` for user ID storage
- Created `AuthDebugWidget` for development testing of authentication status
- Updated macOS and Windows plugin registrants to include Firebase Auth
- Comprehensive documentation added for setup and implementation

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`



    [Builded] Version 2.3.4 - 52 / 2.3.4 - 56 _ Implement Firebase Anonymous Authentication

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added seamless user authentication for enhanced app experience.  
        - Improved user data management and session persistence.  
        - Enhanced app stability and user identification features.

    - **Tiếng Việt:**  
        - Thêm xác thực người dùng liền mạch để nâng cao trải nghiệm ứng dụng.  
        - Cải thiện quản lý dữ liệu người dùng và duy trì phiên làm việc.  
        - Tăng cường tính ổn định ứng dụng và tính năng nhận dạng người dùng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.3.4 --build-number=52 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.3.4 --build-number=56 --release```

---

---
## Released on: 27/11/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 53           | 2.3.3   |
| iOS      | 55           | 2.3.3   |

### Release note:
feat: Refactor AboutScreen to use CustomElevatedButton for improved UI consistency

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`


    ```
    [Builded] Version 2.3.3 - 53 / 2.3.3 - 55 _ Refactor AboutScreen to use CustomElevatedButton for improved UI consistency

    **Store notices / What's new / Summary:**

    - **English:**  
        - Enhanced About screen with improved button design.  
        - Refined user interface for better visual consistency.

    - **Tiếng Việt:**  
        - Nâng cao màn hình Giới thiệu với thiết kế nút bấm được cải tiến.  
        - Tinh chỉnh giao diện người dùng để nhất quán hơn về mặt hình ảnh.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.3.3 --build-number=53 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.3.3 --build-number=55 --release```
    ```
---
## Released on: 29/11/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 54           | 2.4.1   |
| iOS      | 56           | 2.4.1   |

### Release note:
feat: Improved UI consistency

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`


    ```
    [Builded] Version 2.4.1 - 54 / 2.4.1 - 56 _ Improved UI consistency

    **Store notices / What's new / Summary:**

    - **English:**  
        - Enhanced user interface for better visual consistency.  
        - Improved overall app design and user experience.

    - **Tiếng Việt:**  
        - Nâng cao giao diện người dùng để nhất quán hơn về mặt hình ảnh.  
        - Cải thiện thiết kế tổng thể và trải nghiệm người dùng của ứng dụng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.4.1 --build-number=54 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.4.1 --build-number=56 --release```
    ```
    ---
---
## Released on: 23/12/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 55           | 2.4.2   |
| iOS      | 57           | 2.4.2   |

### Release note:
feat: Improved UI consistency

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`


    ```
    [Builded] Version 2.4.2 - 55 / 2.4.2 - 57 _ Improved UI consistency

    **Store notices / What's new / Summary:**

    - **English:**  
        - Enhanced user interface for better visual consistency.  
        - Improved overall app design and user experience.

    - **Tiếng Việt:**  
        - Nâng cao giao diện người dùng để nhất quán hơn về mặt hình ảnh.  
        - Cải thiện thiết kế tổng thể và trải nghiệm người dùng của ứng dụng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.4.2 --build-number=55 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.4.2 --build-number=57 --release```
    ```
    ---
---
## Released on: 23/12/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 56           | 2.4.3   |
| iOS      | 58           | 2.4.3   |

### Release note:
feat: Add the Christmas theme

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`


    ```
    [Builded] Version 2.4.3 - 56 / 2.4.3 - 58 _ Add the Christmas theme

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added festive Christmas theme for a joyful holiday experience.  
        - Enhanced visual design with seasonal decorations and colors.

    - **Tiếng Việt:**  
        - Thêm chủ đề Giáng sinh lễ hội cho trải nghiệm ngày lễ vui vẻ.  
        - Nâng cao thiết kế hình ảnh với trang trí và màu sắc theo mùa.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.4.3 --build-number=56 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.4.3 --build-number=58 --release```
    ```
    ---
---
## Released on: 25/12/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 57           | 2.4.4   |
| iOS      | 59           | 2.4.4   |

### Release note:
feat: Add the Season theme

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`


    ```
    [Builded] Version 2.4.4 - 57 / 2.4.4 - 59 _ Add the Season theme

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added seasonal theme for enhanced visual experience.  
        - Improved app design with dynamic theme options.

    - **Tiếng Việt:**  
        - Thêm chủ đề theo mùa để nâng cao trải nghiệm hình ảnh.  
        - Cải thiện thiết kế ứng dụng với các tùy chọn chủ đề linh hoạt.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.4.4 --build-number=57 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.4.4 --build-number=59 --release```
    ```
---
## Released on: 25/12/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 58           | 2.4.5   |
| iOS      | 60           | 2.4.5   |

### Release note:
feat: Add the Season theme

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`


    ```
    [Builded] Version 2.4.5 - 58 / 2.4.5 - 60 _ Add the Season theme

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added seasonal theme for enhanced visual experience.  
        - Improved app design with dynamic theme options.

    - **Tiếng Việt:**  
        - Thêm chủ đề theo mùa để nâng cao trải nghiệm hình ảnh.  
        - Cải thiện thiết kế ứng dụng với các tùy chọn chủ đề linh hoạt.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.4.5 --build-number=58 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.4.5 --build-number=60 --release```
    ```
    ---
---
## Released on: 26/12/2025
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 60           | 2.4.6   |
| iOS      | 61           | 2.4.6   |

### Release note:
feat: Improve UI UX

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`


[Builded] Version 2.4.6 - 60 / 2.4.6 - 61 _ Improve UI UX

**Store notices / What's new / Summary:**

- **English:**  
    - Improved user interface for a smoother experience.  
    - Enhanced overall app design and usability.

- **Tiếng Việt:**  
    - Cải thiện giao diện người dùng để mang lại trải nghiệm mượt mà hơn.  
    - Nâng cao thiết kế và khả năng sử dụng tổng thể của ứng dụng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.4.6 --build-number=60 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.4.6 --build-number=61 --release```
---
## Released on: 5/1/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 61           | 2.5.1   |
| iOS      | 62           | 2.5.1   |

### Release note:
feat: Improve UI UX, add the multiple player

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`
    ```
    [Builded] Version 2.5.1 - 61 / 2.5.1 - 62 _ Improve UI UX, add the multiple player

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added multiplayer support for more engaging gameplay.  
        - Improved user interface for better visual experience.  
        - Enhanced overall app design and usability.

    - **Tiếng Việt:**  
        - Thêm hỗ trợ chơi nhiều người để trải nghiệm chơi game hấp dẫn hơn.  
        - Cải thiện giao diện người dùng để trải nghiệm hình ảnh tốt hơn.  
        - Nâng cao thiết kế và khả năng sử dụng tổng thể của ứng dụng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.5.1 --build-number=61 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.5.1 --build-number=62 --release```
    ```
    ---
---
## Released on: 6/1/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 62           | 2.5.2   |
| iOS      | 63           | 2.5.2   |

### Release note:
feat: Improve UI UX, add the multiple player

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`
    [Builded] Version 2.5.2 - 62 / 2.5.2 - 63 _ Improve UI UX, add the multiple player

    **Store notices / What's new / Summary:**

    - **English:**  
        - Added multiplayer support for more engaging gameplay.  
        - Improved user interface for better visual experience.  
        - Enhanced overall app design and usability.

    - **Tiếng Việt:**  
        - Thêm hỗ trợ chơi nhiều người để trải nghiệm chơi game hấp dẫn hơn.  
        - Cải thiện giao diện người dùng để trải nghiệm hình ảnh tốt hơn.  
        - Nâng cao thiết kế và khả năng sử dụng tổng thể của ứng dụng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.5.2 --build-number=62 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.5.2 --build-number=63 --release```
    ```
    ---
    
---
## Released on: 6/1/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 63           | 2.5.23   |
| iOS      | 63           | 2.5.3   |

### Release note:
feat: feat: Implement opponent life updates and wrong tap animation via BLE communication.

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`
    
    [Builded] Version 2.5.23 - 63 / 2.5.3 - 63 _ Implement opponent life updates and wrong tap animation

    **Store notices / What's new / Summary:**

    - **English:**  
        - Enhanced multiplayer interaction with real-time opponent status updates.  
        - Added new visual feedback for gameplay actions.  
        - Improved overall stability and performance.

    - **Tiếng Việt:**  
        - Tăng cường tương tác trong chế độ nhiều người chơi với cập nhật trạng thái đối thủ thời gian thực.  
        - Thêm hiệu ứng hình ảnh mới cho các thao tác trong trò chơi.  
        - Cải thiện độ ổn định và hiệu suất tổng thể.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.5.23 --build-number=63 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.5.3 --build-number=63 --release```
    ```
---
## Released on: 21/01/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 64           | 2.5.24   |
| iOS      | 64           | 2.5.4   |

### Release note:
feat: Fixed timeout issue when adding items to Firestore.

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`
    
    [Builded] Version 2.5.24 - 64 / 2.5.4 - 64 _ Fixed data sync timeout issues

    **Store notices / What's new / Summary:**

    - **English:**  
        - Optimized data synchronization for better reliability.
        - General performance improvements and bug fixes.

    - **Tiếng Việt:**  
        - Tối ưu hóa đồng bộ hóa dữ liệu để tăng độ tin cậy.
        - Cải thiện hiệu suất và sửa lỗi tổng thể.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.5.24 --build-number=64 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.5.4 --build-number=64 --release```
    
---
## Released on: 22/01/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 65           | 2.5.5   |
| iOS      | 65           | 2.5.5   |

### Release note:
feat: Fixed timeout issue when adding items to Firestore.

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`
    
    [Builded] Version 2.5.5 - 65 / 2.5.5 - 65 _ Fixed data sync timeout issues

    **Store notices / What's new / Summary:**

    - **English:**  
        - Optimized data synchronization for better reliability.
        - General performance improvements and bug fixes.

    - **Tiếng Việt:**  
        - Tối ưu hóa đồng bộ hóa dữ liệu để tăng độ tin cậy.
        - Cải thiện hiệu suất và sửa lỗi tổng thể.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.5.5 --build-number=65 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.5.5 --build-number=65 --release```
---
## Released on: 26/01/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 66           | 2.5.6   |
| iOS      | 66           | 2.5.6   |

### Release note:
feat: Fixed bugs and improve UI

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`
    
    [Builded] Version 2.5.6 - 66 / 2.5.6 - 66 _ Fixed bugs and improve UI

    **Store notices / What's new / Summary:**

    - **English:**  
        - General performance improvements and bug fixes.

    - **Tiếng Việt:**  
        - Cải thiện hiệu suất và sửa lỗi tổng thể.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.5.6 --build-number=66 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.5.6 --build-number=66 --release```
---
## Released on: 26/01/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 67           | 2.5.7   |
| iOS      | 67           | 2.5.7   |

### Release note:
feat: Indicated your rank in the top score screen

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`
    
    [Builded] Version 2.5.7 - 67 / 2.5.7 - 67 _ feat: Indicated your rank in the top score screen

    **Store notices / What's new / Summary:**

    - **English:**  
        - View your current rank on the top score screen.

    - **Tiếng Việt:**  
        - Hiển thị thứ hạng của bạn trên màn hình bảng xếp hạng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.5.7 --build-number=67 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.5.7 --build-number=67 --release```
---
## Released on: 26/01/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 67           | 2.5.7   |
| iOS      | 67           | 2.5.7   |

### Release note:
feat: Indicated your rank in the top score screen

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`
    
    [Builded] Version 2.5.7 - 67 / 2.5.7 - 67 _ feat: Indicated your rank in the top score screen

    **Store notices / What's new / Summary:**

    - **English:**  
        - View your current rank on the top score screen.

    - **Tiếng Việt:**  
        - Hiển thị thứ hạng của bạn trên màn hình bảng xếp hạng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.5.7 --build-number=67 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.5.7 --build-number=67 --release```
    
---
## Released on: 26/01/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 68           | 2.5.8   |
| iOS      | 68           | 2.5.8   |

### Release note:
feat: Indicated your rank in the top score screen

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`
    
    [Builded] Version 2.5.8 - 68 / 2.5.8 - 68 _ feat: Indicated your rank in the top score screen

    **Store notices / What's new / Summary:**

    - **English:**  
        - View your current rank on the top score screen.

    - **Tiếng Việt:**  
        - Hiển thị thứ hạng của bạn trên màn hình bảng xếp hạng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.5.8 --build-number=68 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.5.8 --build-number=68 --release```
    
---
## Released on: 04/02/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 69           | 2.6.1   |
| iOS      | 69           | 2.6.1   |

### Release note:
feat: Indicated your rank, and able to set your rank in the top score screen

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.6.1 - 69 / 2.6.1 - 69 _ feat: Indicated your rank, and able to set your rank in the top score screen

    **Store notices / What's new / Summary:**

    - **English:**  
        - View and manage your rank on the top score screen.

    - **Tiếng Việt:**  
        - Xem và quản lý thứ hạng của bạn trên bảng xếp hạng.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.6.1 --build-number=69 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.6.1 --build-number=69 --release```
---
## Released on: 05/02/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 70           | 2.6.2   |
| iOS      | 70           | 2.6.2   |

### Release note:
feat: Indicated your rank, and able to set your rank in the top score screen, update UI

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.6.2 - 70 / 2.6.2 - 70 _ feat: Indicated your rank, and able to set your rank in the top score screen, update UI

    **Store notices / What's new / Summary:**

    - **English:**  
        - View and manage your rank on the top score screen with UI improvements.

    - **Tiếng Việt:**  
        - Xem và quản lý thứ hạng trên bảng xếp hạng cùng giao diện mới.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.6.2 --build-number=70 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.6.2 --build-number=70 --release```
    
---
## Released on: 06/02/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 71           | 2.7.1   |
| iOS      | 71           | 2.7.1   |

### Release note:
feat: Indicated your rank, and able to set your rank in the top score screen, update UI, update the instant score screen

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.7.1 - 71 / 2.7.1 - 71 _ feat: Indicated your rank, and able to set your rank in the top score screen, update UI, update the instant score screen

    **Store notices / What's new / Summary:**

    - **English:**  
        - View and manage your rank on the leaderboard with UI updates and an enhanced instant score screen.

    - **Tiếng Việt:**  
        - Xem và quản lý thứ hạng trên bảng xếp hạng, cập nhật giao diện và cải thiện màn hình điểm số tức thì.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.7.1 --build-number=71 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.7.1 --build-number=71 --release```
---
## Released on: 06/02/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 72           | 2.7.2   |
| iOS      | 72           | 2.7.2   |

### Release note:
feat: Indicated your rank, and able to set your rank in the top score screen, update UI, update the instant score screen

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.7.2 - 72 / 2.7.2 - 72 _ feat: Indicated your rank, and able to set your rank in the top score screen, update UI, update the instant score screen

    **Store notices / What's new / Summary:**

    - **English:**  
        - View and manage your rank on the leaderboard with UI updates and an enhanced instant score screen.

    - **Tiếng Việt:**  
        - Xem và quản lý thứ hạng trên bảng xếp hạng, cập nhật giao diện và cải thiện màn hình điểm số tức thì.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.7.2 --build-number=72 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.7.2 --build-number=72 --release```
    
---
## Released on: 01/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 73           | 2.7.3   |
| iOS      | 73           | 2.7.3   |

### Release note:
feat: Utilize the pick right mode

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

    [Builded] Version 2.7.3 - 73 / 2.7.3 - 73 _ feat: Utilize the pick right mode

    **Store notices / What's new / Summary:**

    - **English:**  
        - Experience the new "Pick Right" mode with optimized gameplay and performance.

    - **Tiếng Việt:**  
        - Trải nghiệm chế độ "Chọn Đúng" mới với lối chơi và hiệu suất được tối ưu hóa.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.7.3 --build-number=73 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.7.3 --build-number=73 --release```

    
---
## Released on: 02/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 74           | 2.7.4   |
| iOS      | 74           | 2.7.4   |

### Release note:
feat: Utilize the pick right mode

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

```markdown
    [Builded] Version 2.7.4 - 74 / 2.7.4 - 74 _ feat: Utilize the pick right mode

    **Store notices / What's new / Summary:**

    - **English:**  
        - Enhanced gameplay experience with the new Pick Right mode and performance improvements.

    - **Tiếng Việt:**  
        - Nâng cao trải nghiệm với chế độ Chọn Đúng mới và cải thiện hiệu suất.

    Flutter build for Android
    ```flutter build appbundle --build-name=2.7.4 --build-number=74 --release```

    Flutter build for iOS
    ```flutter build ios --build-name=2.7.4 --build-number=74 --release```
```
    
---
## Released on: 04/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 75           | 2.7.5   |
| iOS      | 75           | 2.7.5   |

### Release note:
feat: Update the UI of the game screen

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

```markdown
[Builded] Version 2.7.5 - 75 / 2.7.5 - 75 _ feat: Update the UI of the game screen

**Store notices / What's new / Summary:**

- **English:**  
    - Improved game screen UI for a more polished and intuitive user experience.

- **Tiếng Việt:**  
    - Cải thiện giao diện màn hình trò chơi để mang lại trải nghiệm người dùng tốt hơn.

Flutter build for Android
```flutter build appbundle --build-name=2.7.5 --build-number=75 --release```

Flutter build for iOS
```flutter build ios --build-name=2.7.5 --build-number=75 --release```
```
---
## Released on: 04/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 76           | 2.7.6   |
| iOS      | 76           | 2.7.6   |

### Release note:
feat: Update the UI of the game screen

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

```markdown
[Builded] Version 2.7.6 - 76 / 2.7.6 - 76 _ feat: Update the UI of the game screen

**Store notices / What's new / Summary:**

- **English:**  
    - Enhanced game screen UI for a more intuitive and seamless user experience.

- **Tiếng Việt:**  
    - Cập nhật giao diện màn hình trò chơi giúp trải nghiệm người dùng trực quan và mượt mà hơn.

Flutter build for Android
```flutter build appbundle --build-name=2.7.6 --build-number=76 --release```

Flutter build for iOS
```flutter build ios --build-name=2.7.6 --build-number=76 --release```
```
---
## Released on: 04/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 77           | 2.7.7   |
| iOS      | 77           | 2.7.7   |

### Release note:
feat: Update the UI of the game screen

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

```markdown
[Builded] Version 2.7.7 - 77 / 2.7.7 - 77 _ feat: Update the UI of the game screen

**Store notices / What's new / Summary:**

- **English:**  
    - Enhanced game screen UI for a more intuitive and seamless user experience.

- **Tiếng Việt:**  
    - Cập nhật giao diện màn hình trò chơi giúp trải nghiệm người dùng trực quan và mượt mà hơn.

Flutter build for Android
```flutter build appbundle --build-name=2.7.7 --build-number=77 --release```

Flutter build for iOS
```flutter build ios --build-name=2.7.7 --build-number=77 --release```
```


---
## Released on: 04/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 78           | 2.7.8   |
| iOS      | 78           | 2.7.8   |

### Release note:
feat: Fixed the error

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`


```markdown
[Builded] Version 2.7.8 - 78 / 2.7.8 - 78 _ feat: Fixed the error

**Store notices / What's new / Summary:**

- **English:**  
    - Fixed an issue where game records were occasionally saved more than once.
    - Standardized tap timer duration across all difficulty levels for a consistent experience.

- **Tiếng Việt:**  
    - Sửa lỗi khiến kết quả trò chơi đôi khi được lưu nhiều lần.
    - Đồng nhất thời gian đếm ngược giữa các cấp độ khó để trải nghiệm nhất quán hơn.

Flutter build for Android
```flutter build appbundle --build-name=2.7.8 --build-number=78 --release```

Flutter build for iOS
```flutter build ios --build-name=2.7.8 --build-number=78 --release```
```

---
## Released on: 04/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 79           | 2.7.9   |
| iOS      | 79           | 2.7.9   |

### Release note:
feat: Upgraded the UI of the game screen

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

```markdown
[Builded] Version 2.7.9 - 79 / 2.7.9 - 79 _ feat: Upgraded the UI of the game screen

**Store notices / What's new / Summary:**

- **English:**  
    - Enhanced game screen UI for a more intuitive and seamless user experience.

- **Tiếng Việt:**  
    - Cập nhật giao diện màn hình trò chơi giúp trải nghiệm người dùng trực quan và mượt mà hơn.

Flutter build for Android
```flutter build appbundle --build-name=2.7.9 --build-number=79 --release```

Flutter build for iOS
```flutter build ios --build-name=2.7.9 --build-number=79 --release```
```

---
## Released on: 11/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 80           | 2.7.10   |
| iOS      | 80           | 2.7.10   |

### Release note:
feat: Upgraded the UI of the game screen

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`
```markdown
[Builded] Version 2.7.10 - 80 / 2.7.10 - 80 _ feat: Upgraded the UI of the game screen

**Store notices / What's new / Summary:**

- **English:**  
    - Upgraded the game screen UI with an improved quick settings menu for multiplayer mode and refined visual effects for level-ups and extra lives, ensuring a more polished and engaging experience.

- **Tiếng Việt:**  
    - Nâng cấp giao diện màn hình trò chơi với menu cài đặt nhanh cho chế độ nhiều người chơi và tinh chỉnh các hiệu ứng hình ảnh khi lên cấp và nhận thêm mạng, mang lại trải nghiệm mượt mà và hấp dẫn hơn.

Flutter build for Android
```flutter build appbundle --build-name=2.7.10 --build-number=80 --release```

Flutter build for iOS
```flutter build ios --build-name=2.7.10 --build-number=80 --release```
```

---
## Released on: 11/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 81           | 2.7.11   |
| iOS      | 81           | 2.7.11   |

### Release note:
feat: Fixed the muted and vibration in quick setting during playing

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

```markdown
[Builded] Version 2.7.11 - 81 / 2.7.11 - 81 _ feat: Fixed the muted and vibration in quick setting during playing

**Store notices / What's new / Summary:**

- **English:**  
    - Fixed an issue where the quick settings menu for audio and vibration was not working properly during gameplay.

- **Tiếng Việt:**  
    - Sửa lỗi menu cài đặt nhanh cho âm thanh và rung không hoạt động đúng cách trong quá trình chơi game.

Flutter build for Android
```flutter build appbundle --build-name=2.7.11 --build-number=81 --release```

Flutter build for iOS
```flutter build ios --build-name=2.7.11 --build-number=81 --release```
```

---
## Released on: 12/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 82           | 2.8.1   |
| iOS      | 82           | 2.8.1   |

### Release note:
- feat: AI-generated greeting messages on the menu screen (Gemini AI)
- feat: Daily reminder notifications with AI-generated messages (7:30 PM)
- feat: Smarter Pick Right mode with trick mutations (Off-By-One, Ones Column, Transposition, Wrong Operator)

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

```markdown
[Builded] Version 2.8.1 - 82 / 2.8.1 - 82 _ feat: AI greeting, daily reminder & smarter Pick Right mode

**Store notices / What's new / Summary:**

- **English:**  
    - Added personalized AI-powered greeting messages on the home screen. Daily reminder notifications at 7:30 PM to keep you engaged. Upgraded Pick Right mode with smarter trick options that challenge your math skills in a more fun and competitive way.

- **Tiếng Việt:**  
    - Thêm lời chào cá nhân hoá bằng AI trên màn hình chính. Thông báo nhắc nhở hàng ngày lúc 19:30 để giữ bạn chơi đều đặn. Nâng cấp chế độ Chọn Đúng với các đáp án đánh lừa thông minh hơn, giúp thử thách kỹ năng toán học vui và hấp dẫn hơn.

Flutter build for Android
```flutter build appbundle --build-name=2.8.1 --build-number=82 --release```

Flutter build for iOS
```flutter build ios --build-name=2.8.1 --build-number=82 --release```
``` , `Flutter build for Android`, `Flutter build for iOS`


---
## Released on: 13/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 83           | 2.8.2   |
| iOS      | 83           | 2.8.2   |

### Release note:
- feat: Optimize AI-generated greeting messages.

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

```markdown
[Builded] Version 2.8.2 - 83 / 2.8.2 - 83 _ feat: Optimize AI-generated greeting messages

**Store notices / What's new / Summary:**

- **English:**  
    - Optimized AI-generated greeting messages to improve user experience.

- **Tiếng Việt:**  
    - Tối ưu hóa lời chào AI để cải thiện trải nghiệm người dùng.

Flutter build for Android
```flutter build appbundle --build-name=2.8.2 --build-number=83 --release```

Flutter build for iOS
```flutter build ios --build-name=2.8.2 --build-number=83 --release```
```

---
## Released on: 13/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 84           | 2.8.3   |
| iOS      | 83           | 2.8.2   |

### Release note:
- feat: Optimize AI-generated greeting messages.

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

```markdown
[Builded] Version 2.8.3 - 84 / 2.8.2 - 83 _ feat: Migrate to push notifications and optimize greeting messages

**Store notices / What's new / Summary:**

- **English:**  
    - Improved notification delivery for a more reliable experience.
    - Optimized greeting messages with daily caching for faster load times.

- **Tiếng Việt:**  
    - Cải thiện hệ thống thông báo để trải nghiệm ổn định hơn.
    - Tối ưu lời chào với bộ nhớ đệm hàng ngày, tải nhanh hơn.

Flutter build for Android
```flutter build appbundle --build-name=2.8.3 --build-number=84 --release```

Flutter build for iOS
```flutter build ios --build-name=2.8.2 --build-number=83 --release```
```

---
## Released on: 13/03/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 85           | 2.8.4   |
| iOS      | 84           | 2.8.3   |

### Release note:
- feat: Optimzie UI UX

### Git note release: 
#### Command for copilot

    Generate the message using the `Git message template`, `Store notices, what is news? sumarry and more general message, in vi and en, brief it short and summary, don't mention any things could make the concern by information security converning, which could be risk in Apple Store, and Play Store` , `Flutter build for Android`, `Flutter build for iOS`

```markdown
[Builded] Version 2.8.4 - 85 / 2.8.3 - 84 _ feat: Optimzie UI UX

**Store notices / What's new / Summary:**

- **English:**  
    - Enhanced the user interface and experience with improved visual design and better navigation.

- **Tiếng Việt:**  
    - Cải thiện giao diện người dùng và trải nghiệm với thiết kế đồ họa hiện đại và điều hướng dễ dàng hơn.

Flutter build for Android
```flutter build appbundle --build-name=2.8.4 --build-number=85 --release```

Flutter build for iOS
```flutter build ios --build-name=2.8.3 --build-number=84 --release```
```


---
## Released on: 07/05/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 86           | 2.8.5   |
| iOS      | 85           | 2.8.4   |

### Release note:
- feat: Optimzie UI UX

### Git note release:
#### Command for copilot

`[Builded] Version 2.8.5 - 86 / 2.8.4 - 85 _ feat: Optimize UI UX`

#### Brief for Store's new update:

_ Improved app interface and user experience with refined visual design and smoother navigation.
_ Cải thiện giao diện và trải nghiệm người dùng với thiết kế trực quan hơn và điều hướng mượt mà hơn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.5.0 --build-number=86 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.4 --build-number=85.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.5 --build-number=86 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.4 --build-number=85 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.5.0 build_number:86)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.4 build_number:85.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.5 build_number:86 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.4 build_number:85 submit:true update_screenshots:false)`

---
## Released on: 10/05/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 87           | 2.8.6   |
| iOS      | 86           | 2.8.5   |

### Release note:
- feat: Optimzie UI UX

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.6 - 87 / 2.8.5 - 86 _ feat: Optimzie UI UX`

#### Brief for Store's new update:

_ Optimized UI and UX for better user interaction and seamless navigation.
_ Tối ưu hoá giao diện và trải nghiệm người dùng để có sự tương tác mượt mà và điều hướng dễ dàng hơn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.6.0 --build-number=87 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.5 --build-number=86.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.6 --build-number=87 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.5 --build-number=86 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.6.0 build_number:87)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.5 build_number:86.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.6 build_number:87 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.5 build_number:86 submit:true update_screenshots:false)`

---
## Released on: 10/05/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 88           | 2.8.6   |
| iOS      | 87           | 2.8.6   |

### Release note:
- feat: Test auto deploy

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.6 - 88 / 2.8.6 - 87 _ feat: Test auto deploy`

#### Brief for Store's new update:

_ Added automated deployment testing to streamline release workflows.
_ Thử nghiệm triển khai tự động để tối ưu hóa quy trình phát hành.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.6.0 --build-number=88 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.6 --build-number=87.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.6 --build-number=88 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.6 --build-number=87 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.6.0 build_number:88)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.6 build_number:87.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.6 build_number:88 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.6 build_number:87 submit:true update_screenshots:false)`

---
## Released on: 04/08/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 90           | 2.8.7   |
| iOS      | 89           | 2.8.7   |

### Release note:
- Improve screen walkthrough.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.7 - 90 / 2.8.7 - 89 _ Improve screen walkthrough.`

#### Brief for Store's new update:

_ Improved screen walkthroughs for a better onboarding and tutorial experience.
_ Cải thiện hướng dẫn màn hình để mang lại trải nghiệm bắt đầu và làm quen tốt hơn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.7.0 --build-number=90 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.7 --build-number=89.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.7 --build-number=90 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.7 --build-number=89 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.7.0 build_number:90)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.7 build_number:89.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.7 build_number:90 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.7 build_number:89 submit:true update_screenshots:false)`

---
## Released on: 23/08/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 91           | 2.8.8   |
| iOS      | 90           | 2.8.8   |

### Release note:
- Improve screen walkthrough.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.8 - 91 / 2.8.8 - 90 _ Improve screen walkthrough.`

#### Brief for Store's new update:

_ Improved screen walkthroughs for a better onboarding and tutorial experience.
_ Cải thiện hướng dẫn màn hình để mang lại trải nghiệm bắt đầu và làm quen tốt hơn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.8.0 --build-number=91 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.8 --build-number=90.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.8 --build-number=91 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.8 --build-number=90 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.8.0 build_number:91)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.8 build_number:90.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.8 build_number:91 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.8 build_number:90 submit:true update_screenshots:false)`

---
## Released on: 05/10/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 92           | 2.8.9   |
| iOS      | 91           | 2.8.9   |

### Release note:
- Update tour process.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.9 - 92 / 2.8.9 - 91 _ Update tour process.`

#### Brief for Store's new update:

_ Redesigned the welcome tour: shorter, split into clear parts, every step highlights exactly what it explains, and going back or forward always keeps the practice game set up correctly.
_ Improved layouts for foldable phones and tablets, with a bigger, easier-to-read keypad.
_ Thiết kế lại phần hướng dẫn chào mừng: ngắn gọn hơn, chia thành các phần rõ ràng, mỗi bước đều làm nổi bật đúng nội dung đang giới thiệu, và khi quay lại hay đi tiếp, ván chơi thử luôn được thiết lập chính xác.
_ Cải thiện bố cục cho điện thoại gập và máy tính bảng, cùng bàn phím số lớn hơn, dễ đọc hơn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.9.0 --build-number=92 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.9 --build-number=91.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.9 --build-number=92 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.9 --build-number=91 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.9.0 build_number:92)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.9 build_number:91.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.9 build_number:92 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.9 build_number:91 submit:true update_screenshots:false)`

---
## Released on: 06/10/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 93           | 2.8.10  |
| iOS      | 92           | 2.8.10  |

### Release note:
- Localize the tour for all languages.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.10 - 93 / 2.8.10 - 92 _ Localize the tour for all languages.`

#### Brief for Store's new update:

_ The hands-on tutorial is now fully translated into every supported language.
_ Keypad keys now always have clear spacing between them on tablets and foldable phones.
_ Phần hướng dẫn chơi thử nay đã được dịch đầy đủ sang tất cả các ngôn ngữ được hỗ trợ.
_ Các phím trên bàn phím số nay luôn có khoảng cách rõ ràng trên máy tính bảng và điện thoại gập.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.10.0 --build-number=93 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.10 --build-number=92.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.10 --build-number=93 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.10 --build-number=92 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.10.0 build_number:93)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.10 build_number:92.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.10 build_number:93 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.10 build_number:92 submit:true update_screenshots:false)`

---
## Released on: 09/10/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 94           | 2.8.11  |
| iOS      | 93           | 2.8.11  |

### Release note:
- Improve readability and localization on every screen and device.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.11 - 94 / 2.8.11 - 93 _ Improve readability and localization on every screen and device.`

#### Brief for Store's new update:

_ Larger, easier-to-read text and bigger keypad buttons on tablets.
_ Every screen is now fully translated, and long translations no longer get cut off.
_ Chữ lớn hơn, dễ đọc hơn và các nút bàn phím số to hơn trên máy tính bảng.
_ Mọi màn hình nay đã được dịch đầy đủ, và các bản dịch dài không còn bị cắt mất chữ.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.11.0 --build-number=94 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.11 --build-number=93.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.11 --build-number=94 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.11 --build-number=93 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.11.0 build_number:94)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.11 build_number:93.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.11 build_number:94 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.11 build_number:93 submit:true update_screenshots:false)`

---
## Released on: 13/10/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 95           | 2.8.12  |
| iOS      | 94           | 2.8.12  |

### Release note:
- Clearer game screens and a better tablet layout.

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.12 - 95 / 2.8.12 - 94 _ Clearer game screens and a better tablet layout.`

#### Brief for Store's new update:

_ Clearer game screens: your score takes center stage, and Combat shows both players side by side.
_ Better on tablets: a split keypad with every number once, bigger digits, and a timer that truly pauses.
_ Màn hình chơi rõ ràng hơn: điểm số của bạn nổi bật hơn, và chế độ Đối kháng hiển thị hai người chơi cạnh nhau.
_ Tốt hơn trên máy tính bảng: bàn phím chia đôi không trùng số, chữ số lớn hơn và đồng hồ dừng hẳn khi tạm dừng.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.12.0 --build-number=95 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.12 --build-number=94.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.12 --build-number=95 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.12 --build-number=94 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.12.0 build_number:95)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.12 build_number:94.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.12 build_number:95 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.12 build_number:94 submit:true update_screenshots:false)`

---
## Released on: 14/10/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 96           | 2.8.13  |
| iOS      | 95           | 2.8.13  |

### Release note:
- Refreshed store screenshots and listing

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.13 - 96 / 2.8.13 - 95 _ Refreshed store screenshots and listing`

#### Brief for Store's new update:

_ Fresh store screenshots that show the new look: clearer game screens, side-by-side Combat panels and the improved tablet layout.
_ Ảnh chụp màn hình mới trên cửa hàng, thể hiện giao diện mới: màn hình chơi rõ ràng hơn, bảng Đối kháng hiển thị cạnh nhau và bố cục máy tính bảng được cải thiện.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.13.0 --build-number=96 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.13 --build-number=95.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.13 --build-number=96 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.13 --build-number=95 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.13.0 build_number:96)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.13 build_number:95.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.13 build_number:96 update_screenshots:true)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.13 build_number:95 submit:true update_screenshots:true)`

---
## Released on: 05/11/2026
### Version:
| Platform | Build Number | Version |
|----------|--------------|---------|
| Android  | 97           | 2.8.14  |
| iOS      | 96           | 2.8.14  |

### Release note:
- Improve the UI UX for the application

### Git note release:

#### Command for copilot

`[Builded] Version 2.8.14 - 97 / 2.8.14 - 96 _ Improve the UI UX for the application`

#### Brief for Store's new update:

_ Smoother layouts and a more polished look across every screen.
_ Small interface refinements for a better overall experience.
_ Bố cục mượt mà hơn và giao diện được chăm chút hơn trên mọi màn hình.
_ Những cải tiến nhỏ về giao diện để mang lại trải nghiệm tốt hơn.

#### Flutter build for Android for Testing (Development)

`npm run flutterfire_setup_dev && flutter build appbundle --build-name=2.8.14.0 --build-number=97 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for iOS for Testing (Development)

`npm run flutterfire_setup_dev && flutter build ios --build-name=2.8.14 --build-number=96.0 --release --dart-define=APP_ENVIRONMENT=DEVELOPMENT`

#### Flutter build for Android

`npm run flutterfire_setup && flutter build appbundle --build-name=2.8.14 --build-number=97 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Flutter build for iOS

`npm run flutterfire_setup && flutter build ios --build-name=2.8.14 --build-number=96 --release --dart-define=APP_ENVIRONMENT=PRODUCTION`

#### Fastlane deploy for Testing (Development)

`(cd android && bundle exec fastlane deploy_staging build_name:2.8.14.0 build_number:97)`

`(cd ios && bundle exec fastlane deploy_staging build_name:2.8.14 build_number:96.0)`

#### Fastlane deploy for Production

`(cd android && bundle exec fastlane deploy_production build_name:2.8.14 build_number:97 update_screenshots:false)`

`(cd ios && bundle exec fastlane deploy_production build_name:2.8.14 build_number:96 submit:true update_screenshots:false)`

---
