import 'package:flutter/widgets.dart';

/// A screen's layout branch (`design/canvas/Home.dc.html` `renderVals()`'s
/// `d[2]`: `0` phone-family portrait, `1` tablet-family landscape (wide),
/// `2` phone-family landscape (compact) — reused by any `Nu*` screen with
/// the same three-way branch, not just Home.
enum NuLayout { portrait, landWide, landCompact }

/// Resolves [NuLayout] for the current window, using the same device-family
/// split as [NuSizes.resolve] (`shortestSide < 600` → phone family).
NuLayout resolveNuLayout(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  final isLandscape = size.width > size.height;
  if (size.shortestSide < 600) {
    return isLandscape ? NuLayout.landCompact : NuLayout.portrait;
  }
  return isLandscape ? NuLayout.landWide : NuLayout.portrait;
}

/// Phone/tablet breakpoint for the redesign (`design/nucatch-component-spec.md`
/// §1: "phone < 600dp, tablet ≥ 600dp"). Layout-only (rule R5/R10) — `Nu*`
/// widgets use this to size/space themselves, never to change style.
bool nuIsTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= 600;

/// [NuKeypad]'s grid (`nu_keypad.dart`'s default `NuKeypadLayout.grid`: 12
/// keys — digits 1-9, fn, 0, action — at 3 columns, so 4 rows; row gap 16,
/// column gap 12). `NuKeypad` has no size override — it always reads
/// [NuSizes.key] itself — so this is only ever used to know its *natural*
/// height for a fit computation, never to resize it.
const int nuKeypadGridRows = 4;
const double nuKeypadGridRowGap = 16;

/// [NuLocalDuelScreen]'s own fixed gap between a half's player panel and
/// its ring/keypad block (`nu_local_duel_screen.dart`'s `--nu-space-3`).
const double nuLocalDuelHalfGap = 12;

/// Whether the current window has enough room for [NuLocalDuelScreen]'s
/// same-device split to keep its keypad at a comfortably tappable size.
/// Computed live from the real device *and* orientation (not a static
/// device-class threshold): the failure mode is about how much vertical
/// space one half gets, which depends on whether the split is left/right
/// (full height each) or top/bottom (half height each), not on phone vs
/// tablet alone. Mirrors the chrome `NuLocalDuelScreen` itself applies
/// (`SafeArea` + `sizes.gutter` padding on every edge + a 1px divider with
/// `sizes.gutter * 0.3` padding on each side of it) and the same
/// fits-without-shrinking-vs-must-shrink branch its `_playerHalf` uses
/// (using the same [NuSizes.localDuelPanelHeight]/[NuSizes.localDuelRingSize]
/// tokens that screen sizes its panel/ring with), so a `false` here means
/// that screen's own fallback scaling has already dropped below a
/// comfortable key size, not just that something must shrink a little.
bool fitsLocalDuel(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  final padding = MediaQuery.paddingOf(context);
  final sizes = NuSizes.resolve(context);
  final isLandscape = size.width > size.height;

  final verticalChrome = padding.top + padding.bottom + sizes.gutter * 2;
  final horizontalChrome = padding.left + padding.right + sizes.gutter * 2;
  final dividerChrome = 1 + sizes.gutter * 0.6;

  final availableWidth = size.width - horizontalChrome;
  final availableHeight = size.height - verticalChrome;

  final halfHeight =
      isLandscape ? availableHeight : (availableHeight - dividerChrome) / 2;
  final halfWidth =
      isLandscape ? (availableWidth - dividerChrome) / 2 : availableWidth;
  if (halfHeight <= 0 || halfWidth <= 0) return false;

  final keypadNaturalHeight = nuKeypadGridRows * sizes.key +
      (nuKeypadGridRows - 1) * nuKeypadGridRowGap;
  final naturalContentHeight = sizes.localDuelPanelHeight +
      nuLocalDuelHalfGap +
      sizes.localDuelRingSize +
      keypadNaturalHeight;

  final fitsWithoutShrinking =
      sizes.localDuelPanelHeight + nuLocalDuelHalfGap + keypadNaturalHeight <=
          halfHeight;
  final scale = fitsWithoutShrinking
      ? 1.0
      : (halfHeight / naturalContentHeight).clamp(0.0, 1.0);

  return sizes.key * scale >= sizes.touch;
}

/// `.nu-content { max-width: 600px }` in `design/canvas/nu.css` — the
/// content column's cap on every device class, most visible on the `ipad`
/// portrait class (component-spec "(content max 600)").
const double nuContentMaxWidth = 600;

/// Outer screen-width cap for tablets/iPad — stops a whole screen (header,
/// full-width rows, etc.) from stretching edge-to-edge on very wide
/// viewports. Independent of [nuContentMaxWidth]: on viewports ≥ 960 both
/// are active and nest correctly since 600 < 960; on phones (< 960) this is
/// always a no-op. Applied once, in [NuBackground]. 1280 (not 960): the
/// Cosmic screens-montage reference (10" Android tablet landscape, 1280pt
/// wide) shows landscape Row layouts — e.g. Select Play Mode's two
/// `NuChoiceCard`s — spanning near edge-to-edge; 960 left ~320pt of the
/// 1280pt screen unused. 1280 removes the cap for every device class this
/// app currently targets (max 1376pt, iPad landscape) while keeping it
/// meaningful for anything wider.
const double nuScreenMaxWidth = 1280;

/// Per-device size/type tokens (`design/HANDOFF_teal_glow.md` step 1 §4,
/// values transcribed from the six `.nu-screen--*` blocks in
/// `design/canvas/nu.css`). Device classes change **sizes only, never
/// colors** — color stays on [NuTheme]. Not yet read by any widget; widgets
/// still use [nuIsTablet] + their own literal sizes until their dedicated
/// handoff step rewires them onto this.
@immutable
class NuSizes {
  final double gutter;
  final double touch;
  final double iconButton;
  final double buttonPrimary;
  final double buttonSecondary;
  final double buttonLink;
  final double chip;
  final double key;
  final double card;
  final double cardCompact;
  final double progress;
  final double podium;
  final double row;

  final double displayLarge;
  final double displayMedium;
  final double displaySmall;
  final double headlineLarge;
  final double headlineMedium;
  final double headlineSmall;
  final double titleLarge;
  final double titleMedium;
  final double titleSmall;
  final double bodyLarge;
  final double bodyMedium;
  final double bodySmall;
  final double labelLarge;
  final double labelMedium;
  final double labelSmall;

  /// Home screen only (`design/canvas/Home.dc.html` `renderVals()`'s `D`
  /// table, columns 4/5) — not a `.nu-screen--*` token in `nu.css` itself.
  final double logo;
  final double homePadTop;

  /// Gameplay screen only (`design/canvas/Gameplay.dc.html` `renderVals()`'s
  /// `D` table, column 3: the `NuNumberRing` diameter) — not a
  /// `.nu-screen--*` token in `nu.css` itself.
  final double ringSize;

  /// Game Over screen only (`design/canvas/GameOver.dc.html` `renderVals()`'s
  /// `D` table, columns 3-7) — not `.nu-screen--*` tokens in `nu.css` itself.
  final double gameOverPanelWidth;
  final double gameOverCtaWidth;
  final double gameOverMedalWidth;
  final double gameOverPadTop;
  final double gameOverPadBottom;

  /// Top score screen only (`design/canvas/TopScore.dc.html`
  /// `renderVals()`'s `D` table, column 4: `NuLeaderRow`'s `badgeWidth`).
  final double topScoreBadgeWidth;

  /// Select Play Mode / Difficulty screens only (`design/canvas/
  /// SelectMode.dc.html` / `Difficulty.dc.html` `renderVals()`'s `D` table:
  /// the top margin above the card list) — not `.nu-screen--*` tokens in
  /// `nu.css` itself.
  final double selectModeGapTop;
  final double difficultyGapTop;

  /// Combat Mode screen only (`design/canvas/CombatMode.dc.html`
  /// `renderVals()`'s `D` table, columns 3/6: the background `NuRadar`'s
  /// size, and the top margin above its description paragraph).
  final double combatModeRadarSize;
  final double combatModeDescTop;

  /// Duel screen only (`design/canvas/Duel.dc.html` `renderVals()`'s `D`
  /// table, columns 2-6): the player-panel row's max-width cap (a large
  /// sentinel stands in for the phone classes' uncapped `100%`), each
  /// `NuPlayerPanel`'s height, `NuVsMark`'s scale factor off its 84px
  /// base, and `NuAnswerInput`'s wrapping box size.
  final double duelTopMaxWidth;
  final double duelPanelHeight;
  final double duelVsScale;
  final double duelAnswerWidth;
  final double duelAnswerHeight;

  /// [NuLocalDuelScreen]'s own panel/ring sizing — distinct from
  /// [duelPanelHeight]/[ringSize] (shared with `nu_combat_duel_screen.dart`/
  /// `nu_gameplay_screen.dart`/`countdown_overlay.dart`, so those can't be
  /// shrunk for this screen's sake) because the same-device split halves
  /// the available height, which the shared tokens were never tuned for.
  /// Phone-portrait and phone-landscape values are hand-derived
  /// (`.plans/local-duel-orientation-split/PLAN-LOG.md` Step 6/7) to clear
  /// [fitsLocalDuel]'s floor under *real* safe-area insets, not the
  /// zero-padding widget-test environment the original tokens were
  /// validated against; tablet buckets simply copy [duelPanelHeight]/
  /// [ringSize]'s existing numbers since tablets already have headroom to
  /// spare (zero behavior change there).
  final double localDuelPanelHeight;
  final double localDuelRingSize;

  /// You Win screen only (`design/canvas/YouWin.dc.html` `renderVals()`'s
  /// `D` table, columns 3/4: `NuReward`'s width, and the rematch glass
  /// panel's width).
  final double youWinRewardWidth;
  final double youWinCardWidth;

  const NuSizes({
    required this.gutter,
    required this.touch,
    required this.iconButton,
    required this.buttonPrimary,
    required this.buttonSecondary,
    required this.buttonLink,
    required this.chip,
    required this.key,
    required this.card,
    required this.cardCompact,
    required this.progress,
    required this.podium,
    required this.row,
    required this.displayLarge,
    required this.displayMedium,
    required this.displaySmall,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
    required this.logo,
    required this.homePadTop,
    required this.ringSize,
    required this.gameOverPanelWidth,
    required this.gameOverCtaWidth,
    required this.gameOverMedalWidth,
    required this.gameOverPadTop,
    required this.gameOverPadBottom,
    required this.topScoreBadgeWidth,
    required this.selectModeGapTop,
    required this.difficultyGapTop,
    required this.combatModeRadarSize,
    required this.combatModeDescTop,
    required this.duelTopMaxWidth,
    required this.duelPanelHeight,
    required this.duelVsScale,
    required this.duelAnswerWidth,
    required this.duelAnswerHeight,
    required this.localDuelPanelHeight,
    required this.localDuelRingSize,
    required this.youWinRewardWidth,
    required this.youWinCardWidth,
  });

  /// `:root` values — also the `.nu-screen--phone` class, which overrides
  /// nothing but `--nu-gutter` (already equal to the root default).
  static const _phone = NuSizes(
    gutter: 16,
    touch: 44,
    iconButton: 36,
    buttonPrimary: 62,
    buttonSecondary: 52,
    buttonLink: 46,
    chip: 30,
    key: 76,
    card: 104,
    cardCompact: 80,
    progress: 11,
    podium: 88,
    row: 46,
    displayLarge: 84,
    displayMedium: 76,
    displaySmall: 52,
    headlineLarge: 44,
    headlineMedium: 32,
    headlineSmall: 26,
    titleLarge: 25,
    titleMedium: 21,
    titleSmall: 19,
    bodyLarge: 19,
    bodyMedium: 17,
    bodySmall: 15,
    labelLarge: 18,
    labelMedium: 16,
    labelSmall: 13,
    logo: 180,
    homePadTop: 32,
    ringSize: 180,
    gameOverPanelWidth: 300,
    gameOverCtaWidth: 250,
    gameOverMedalWidth: 84,
    gameOverPadTop: 56,
    gameOverPadBottom: 40,
    topScoreBadgeWidth: 96,
    selectModeGapTop: 96,
    difficultyGapTop: 24,
    combatModeRadarSize: 440,
    combatModeDescTop: 40,
    duelTopMaxWidth: 10000,
    duelPanelHeight: 156,
    duelVsScale: 1.0,
    duelAnswerWidth: 230,
    duelAnswerHeight: 74,
    localDuelPanelHeight: 156,
    localDuelRingSize: 180,
    youWinRewardWidth: 250,
    youWinCardWidth: 310,
  );

  /// `.nu-screen--iphone69` — only partially overrides the root; unset
  /// tokens (touch, iconButton, buttonLink, progress, podium, row,
  /// displaySmall, headlineLarge/Medium, titleMedium/Small, bodyLarge/Small,
  /// labelLarge/Medium/Small) fall back to [_phone]'s root values.
  static const _iphone69 = NuSizes(
    gutter: 20,
    touch: 44,
    iconButton: 36,
    buttonPrimary: 66,
    buttonSecondary: 54,
    buttonLink: 46,
    chip: 32,
    key: 82,
    card: 112,
    cardCompact: 86,
    progress: 11,
    podium: 92,
    row: 46,
    displayLarge: 92,
    displayMedium: 82,
    displaySmall: 52,
    headlineLarge: 44,
    headlineMedium: 32,
    headlineSmall: 28,
    titleLarge: 26,
    titleMedium: 21,
    titleSmall: 19,
    bodyLarge: 19,
    bodyMedium: 18,
    bodySmall: 15,
    labelLarge: 18,
    labelMedium: 16,
    labelSmall: 13,
    logo: 200,
    homePadTop: 40,
    ringSize: 200,
    gameOverPanelWidth: 340,
    gameOverCtaWidth: 280,
    gameOverMedalWidth: 92,
    gameOverPadTop: 72,
    gameOverPadBottom: 48,
    topScoreBadgeWidth: 100,
    selectModeGapTop: 110,
    difficultyGapTop: 40,
    combatModeRadarSize: 480,
    combatModeDescTop: 48,
    duelTopMaxWidth: 10000,
    duelPanelHeight: 170,
    duelVsScale: 1.05,
    duelAnswerWidth: 250,
    duelAnswerHeight: 80,
    localDuelPanelHeight: 95,
    localDuelRingSize: 125,
    youWinRewardWidth: 290,
    youWinCardWidth: 350,
  );

  /// `.nu-screen--ipad` (1032×1376 portrait, "content max 600" branch —
  /// combine with [nuContentMaxWidth]). Fully self-contained in `nu.css`.
  static const _ipad = NuSizes(
    gutter: 32,
    touch: 52,
    iconButton: 44,
    buttonPrimary: 72,
    buttonSecondary: 60,
    buttonLink: 54,
    chip: 36,
    key: 104,
    card: 128,
    cardCompact: 96,
    progress: 13,
    podium: 100,
    row: 56,
    displayLarge: 108,
    displayMedium: 92,
    displaySmall: 64,
    headlineLarge: 54,
    headlineMedium: 40,
    headlineSmall: 32,
    titleLarge: 30,
    titleMedium: 25,
    titleSmall: 23,
    bodyLarge: 23,
    bodyMedium: 20,
    bodySmall: 18,
    labelLarge: 22,
    labelMedium: 19,
    labelSmall: 16,
    logo: 300,
    homePadTop: 88,
    ringSize: 340,
    gameOverPanelWidth: 480,
    gameOverCtaWidth: 380,
    gameOverMedalWidth: 112,
    gameOverPadTop: 110,
    gameOverPadBottom: 96,
    topScoreBadgeWidth: 92,
    selectModeGapTop: 260,
    difficultyGapTop: 96,
    combatModeRadarSize: 760,
    combatModeDescTop: 120,
    duelTopMaxWidth: 600,
    duelPanelHeight: 210,
    duelVsScale: 1.3,
    duelAnswerWidth: 320,
    duelAnswerHeight: 100,
    localDuelPanelHeight: 210,
    localDuelRingSize: 340,
    youWinRewardWidth: 400,
    youWinCardWidth: 480,
  );

  /// `.nu-screen--tablet-land` (Android 10" landscape, 1280×800).
  static const _tabletLand = NuSizes(
    gutter: 40,
    touch: 48,
    iconButton: 40,
    buttonPrimary: 64,
    buttonSecondary: 52,
    buttonLink: 48,
    chip: 32,
    key: 72,
    card: 112,
    cardCompact: 88,
    progress: 12,
    podium: 72,
    row: 52,
    displayLarge: 100,
    displayMedium: 80,
    displaySmall: 56,
    headlineLarge: 46,
    headlineMedium: 34,
    headlineSmall: 28,
    titleLarge: 26,
    titleMedium: 22,
    titleSmall: 20,
    bodyLarge: 20,
    bodyMedium: 18,
    bodySmall: 16,
    labelLarge: 19,
    labelMedium: 17,
    labelSmall: 14,
    logo: 170,
    homePadTop: 28,
    ringSize: 300,
    gameOverPanelWidth: 420,
    gameOverCtaWidth: 300,
    gameOverMedalWidth: 84,
    gameOverPadTop: 28,
    gameOverPadBottom: 28,
    topScoreBadgeWidth: 80,
    selectModeGapTop: 64,
    difficultyGapTop: 64,
    combatModeRadarSize: 520,
    combatModeDescTop: 24,
    duelTopMaxWidth: 520,
    duelPanelHeight: 150,
    duelVsScale: 1.0,
    duelAnswerWidth: 260,
    duelAnswerHeight: 96,
    localDuelPanelHeight: 150,
    localDuelRingSize: 300,
    youWinRewardWidth: 300,
    youWinCardWidth: 420,
  );

  /// `.nu-screen--ipad-land` (iPad 13" landscape, 1376×1032).
  static const _ipadLand = NuSizes(
    gutter: 56,
    touch: 52,
    iconButton: 44,
    buttonPrimary: 72,
    buttonSecondary: 60,
    buttonLink: 54,
    chip: 36,
    key: 88,
    card: 128,
    cardCompact: 96,
    progress: 13,
    podium: 84,
    row: 56,
    displayLarge: 120,
    displayMedium: 92,
    displaySmall: 64,
    headlineLarge: 54,
    headlineMedium: 40,
    headlineSmall: 32,
    titleLarge: 30,
    titleMedium: 25,
    titleSmall: 23,
    bodyLarge: 23,
    bodyMedium: 20,
    bodySmall: 18,
    labelLarge: 22,
    labelMedium: 19,
    labelSmall: 16,
    logo: 240,
    homePadTop: 48,
    ringSize: 400,
    gameOverPanelWidth: 480,
    gameOverCtaWidth: 340,
    gameOverMedalWidth: 104,
    gameOverPadTop: 40,
    gameOverPadBottom: 40,
    topScoreBadgeWidth: 92,
    selectModeGapTop: 120,
    difficultyGapTop: 120,
    combatModeRadarSize: 640,
    combatModeDescTop: 48,
    duelTopMaxWidth: 600,
    duelPanelHeight: 190,
    duelVsScale: 1.2,
    duelAnswerWidth: 300,
    duelAnswerHeight: 110,
    localDuelPanelHeight: 190,
    localDuelRingSize: 400,
    youWinRewardWidth: 380,
    youWinCardWidth: 480,
  );

  /// `.nu-screen--phone-land` (compact phone landscape, 844×390).
  static const _phoneLand = NuSizes(
    gutter: 24,
    touch: 40,
    iconButton: 34,
    buttonPrimary: 50,
    buttonSecondary: 42,
    buttonLink: 40,
    chip: 26,
    key: 52,
    card: 84,
    cardCompact: 62,
    progress: 9,
    podium: 52,
    row: 40,
    displayLarge: 64,
    displayMedium: 56,
    displaySmall: 40,
    headlineLarge: 34,
    headlineMedium: 26,
    headlineSmall: 22,
    titleLarge: 20,
    titleMedium: 18,
    titleSmall: 16,
    bodyLarge: 16,
    bodyMedium: 15,
    bodySmall: 13,
    labelLarge: 16,
    labelMedium: 14,
    labelSmall: 12,
    logo: 130,
    homePadTop: 12,
    ringSize: 190,
    gameOverPanelWidth: 330,
    gameOverCtaWidth: 240,
    gameOverMedalWidth: 56,
    gameOverPadTop: 12,
    gameOverPadBottom: 12,
    topScoreBadgeWidth: 54,
    selectModeGapTop: 40,
    difficultyGapTop: 16,
    combatModeRadarSize: 300,
    combatModeDescTop: 4,
    duelTopMaxWidth: 420,
    duelPanelHeight: 104,
    duelVsScale: 0.75,
    duelAnswerWidth: 170,
    duelAnswerHeight: 64,
    localDuelPanelHeight: 85,
    localDuelRingSize: 95,
    youWinRewardWidth: 170,
    youWinCardWidth: 320,
  );

  /// Resolves the [NuSizes] for the current window, following the handoff's
  /// "Suggested selection": `shortestSide < 600` → phone family, else
  /// tablet; within a family, interpolate by width between the two frame
  /// widths `nu.css` gives for that orientation (single-reference classes —
  /// `ipad` portrait, `phone-land` landscape — are used as-is).
  factory NuSizes.resolve(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;
    if (size.shortestSide < 600) {
      if (!isLandscape) {
        final t = ((size.width - 390) / (440 - 390)).clamp(0.0, 1.0);
        return _lerp(_phone, _iphone69, t);
      }
      return _phoneLand;
    }
    if (!isLandscape) return _ipad;
    final t = ((size.width - 1280) / (1376 - 1280)).clamp(0.0, 1.0);
    return _lerp(_tabletLand, _ipadLand, t);
  }

  static NuSizes _lerp(NuSizes a, NuSizes b, double t) {
    double f(double x, double y) => x + (y - x) * t;
    return NuSizes(
      gutter: f(a.gutter, b.gutter),
      touch: f(a.touch, b.touch),
      iconButton: f(a.iconButton, b.iconButton),
      buttonPrimary: f(a.buttonPrimary, b.buttonPrimary),
      buttonSecondary: f(a.buttonSecondary, b.buttonSecondary),
      buttonLink: f(a.buttonLink, b.buttonLink),
      chip: f(a.chip, b.chip),
      key: f(a.key, b.key),
      card: f(a.card, b.card),
      cardCompact: f(a.cardCompact, b.cardCompact),
      progress: f(a.progress, b.progress),
      podium: f(a.podium, b.podium),
      row: f(a.row, b.row),
      displayLarge: f(a.displayLarge, b.displayLarge),
      displayMedium: f(a.displayMedium, b.displayMedium),
      displaySmall: f(a.displaySmall, b.displaySmall),
      headlineLarge: f(a.headlineLarge, b.headlineLarge),
      headlineMedium: f(a.headlineMedium, b.headlineMedium),
      headlineSmall: f(a.headlineSmall, b.headlineSmall),
      titleLarge: f(a.titleLarge, b.titleLarge),
      titleMedium: f(a.titleMedium, b.titleMedium),
      titleSmall: f(a.titleSmall, b.titleSmall),
      bodyLarge: f(a.bodyLarge, b.bodyLarge),
      bodyMedium: f(a.bodyMedium, b.bodyMedium),
      bodySmall: f(a.bodySmall, b.bodySmall),
      labelLarge: f(a.labelLarge, b.labelLarge),
      labelMedium: f(a.labelMedium, b.labelMedium),
      labelSmall: f(a.labelSmall, b.labelSmall),
      logo: f(a.logo, b.logo),
      homePadTop: f(a.homePadTop, b.homePadTop),
      ringSize: f(a.ringSize, b.ringSize),
      gameOverPanelWidth: f(a.gameOverPanelWidth, b.gameOverPanelWidth),
      gameOverCtaWidth: f(a.gameOverCtaWidth, b.gameOverCtaWidth),
      gameOverMedalWidth: f(a.gameOverMedalWidth, b.gameOverMedalWidth),
      gameOverPadTop: f(a.gameOverPadTop, b.gameOverPadTop),
      gameOverPadBottom: f(a.gameOverPadBottom, b.gameOverPadBottom),
      topScoreBadgeWidth: f(a.topScoreBadgeWidth, b.topScoreBadgeWidth),
      selectModeGapTop: f(a.selectModeGapTop, b.selectModeGapTop),
      difficultyGapTop: f(a.difficultyGapTop, b.difficultyGapTop),
      combatModeRadarSize: f(a.combatModeRadarSize, b.combatModeRadarSize),
      combatModeDescTop: f(a.combatModeDescTop, b.combatModeDescTop),
      duelTopMaxWidth: f(a.duelTopMaxWidth, b.duelTopMaxWidth),
      duelPanelHeight: f(a.duelPanelHeight, b.duelPanelHeight),
      duelVsScale: f(a.duelVsScale, b.duelVsScale),
      duelAnswerWidth: f(a.duelAnswerWidth, b.duelAnswerWidth),
      duelAnswerHeight: f(a.duelAnswerHeight, b.duelAnswerHeight),
      localDuelPanelHeight: f(a.localDuelPanelHeight, b.localDuelPanelHeight),
      localDuelRingSize: f(a.localDuelRingSize, b.localDuelRingSize),
      youWinRewardWidth: f(a.youWinRewardWidth, b.youWinRewardWidth),
      youWinCardWidth: f(a.youWinCardWidth, b.youWinCardWidth),
    );
  }
}
