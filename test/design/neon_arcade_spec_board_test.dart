import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Neon Arcade theme-parity audit (`theme-parity/neon-arcade`): exercises
/// every catalog component's Neon Arcade arm (C01-C29, per
/// `design/nucatch-component-spec.md` §3 Theme B and the registry board
/// `design/refs/html/neon_registry.html`) to confirm it renders without
/// throwing and resolves the exact token values this audit's fixes were
/// built from. Pass `--dart-define=BOARD_SHOT_DIR=path` to capture PNGs for
/// visual comparison against the HTML reference (rendered separately via
/// headless Chrome).
const _outDir = String.fromEnvironment('BOARD_SHOT_DIR', defaultValue: '');

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (_outDir.isEmpty) return;
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2.0));
  final bytes = await tester
      .runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
  File('$_outDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

class _Harness extends StatelessWidget {
  final Widget child;
  final GlobalKey boundaryKey;
  final double width;
  final double height;

  const _Harness({
    required this.child,
    required this.boundaryKey,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.neonArcade);
    return Localizations(
      locale: const Locale('en', 'US'),
      delegates: const [
        AppLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: boundaryKey,
          child: Theme(
            data: bundle.toThemeData(),
            child: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Container(
                width: width,
                height: height,
                padding: const EdgeInsets.all(20),
                color: const Color(0xFF0B0420),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _sizeSurface(WidgetTester tester, double w, double h) async {
  await tester.binding.setSurfaceSize(Size(w, h));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

const _cyan = Color(0xFF22F0FF);
const _magenta = Color(0xFFFF2BD6);
const _gold = Color(0xFFFFD447);

void main() {
  late NuTheme theme;
  late NuMotion motion;

  setUpAll(() {
    final bundle = NuThemeRegistry.of(NuThemeId.neonArcade);
    theme = bundle.theme;
    motion = bundle.motion;
  });

  test('C01 tokens — palette matches registry :root exactly', () {
    expect(theme.primary, _cyan);
    expect(theme.energy, _magenta);
    expect(theme.gold, _gold);
    expect(theme.onSurface, const Color(0xFFF4ECFF));
    expect(theme.muted, const Color(0xFFB9A6E0));
    expect(theme.surfaceDim, const Color(0xFF0B0420));
    expect(theme.radiusButton, 14);
    expect(theme.radiusCard, 14);
    expect(theme.radiusKey, 12);
    expect(theme.outlineWidth, 2);
    expect(theme.glowBlurMin, 12);
    expect(theme.glowBlurMax, 24);
    expect(theme.display.fontFamily, 'Audiowide');
    expect(theme.body.fontFamily, 'Exo 2');
  });

  test(
      'C01 tokens — radar*/glowTertiary/glowGold are cyan/magenta, not the '
      'generic Teal-tinted defaults', () {
    // Audit finding: NuRadar fell through to nu_theme.dart's `??` fallback
    // literals (Teal Glow's own greenish/pink radar palette) before this
    // fix — confirms neon_arcade.dart now overrides every field NuRadar
    // reads.
    expect(theme.radarRingPrimary.toARGB32(),
        _cyan.withValues(alpha: 0.5).toARGB32());
    expect(theme.radarRingTertiary.toARGB32(),
        _magenta.withValues(alpha: 0.5).toARGB32());
    expect(theme.glowTertiary.toARGB32(),
        _magenta.withValues(alpha: 0.45).toARGB32());
    expect(theme.glowGold.toARGB32(), _gold.withValues(alpha: 0.55).toARGB32());
  });

  test('§3b motion table — Theme B values', () {
    expect(motion.ambient, const Duration(seconds: 2)); // O1 grid loop
    expect(motion.ctaPulse, const Duration(milliseconds: 1600)); // O3 bloom
    expect(motion.press, const Duration(milliseconds: 90));
    expect(motion.numberIn, const Duration(milliseconds: 250)); // O6 glitch
    expect(motion.feedback, const Duration(milliseconds: 300)); // O7
    expect(motion.reward, const Duration(milliseconds: 800)); // O13
    expect(motion.enter, const Duration(milliseconds: 500)); // O4
  });

  testWidgets(
      'C02/C03 — back button is a square neon tile, title has 2 glow '
      'shadows', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 360, 140);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 360,
      height: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NuBackButton(onPressed: () {}),
          const SizedBox(height: 12),
          const NuScreenTitle('Select Play Mode'),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    final backBox = tester.widget<Container>(find
        .descendant(
            of: find.byType(NuBackButton), matching: find.byType(Container))
        .first);
    final backDeco = backBox.decoration as BoxDecoration;
    expect(backDeco.shape, BoxShape.rectangle); // square, not Teal's circle
    expect((backDeco.border as Border).top.color, _cyan);

    final title = tester.widget<Text>(find.text('Select Play Mode'));
    expect(title.style!.shadows!.length, 2);
    await _capture(tester, key, 'C02_C03_back_title');
  });

  testWidgets(
      'C05 — primary button is transparent dark fill + cyan pill '
      'outline, not a solid cyan fill', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 120);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 120,
      child: Center(
        child: NuPrimaryButton(
            label: 'Instant Start', icon: Icons.play_arrow, onPressed: () {}),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    final icon = tester.widget<Icon>(find.byIcon(Icons.play_arrow));
    expect(icon.color, _cyan); // not the old dark-on-solid-fill treatment
    await _capture(tester, key, 'C05_primary_button');
  });

  testWidgets(
      'C06 — secondary button is cyan outline, cyan label (Same as '
      'C05)', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 100,
      child: Center(
        child: NuSecondaryButton(label: 'Start', onPressed: () {}),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    final label = tester.widget<Text>(find.text('START'));
    expect(label.style!.color, _cyan); // not onSurface (white)
    await _capture(tester, key, 'C06_secondary_button');
  });

  testWidgets(
      'C07/C10 — link is underlined cyan text, chips are outline '
      'pills with tone glow', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 360, 170);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 360,
      height: 170,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NuLinkButton(label: 'Difficulty Setting', onPressed: () {}),
          const SizedBox(height: 12),
          const Row(children: [
            NuChip(value: 'Best 980', tone: NuChipTone.primary),
            SizedBox(width: 8),
            NuChip(label: '5s', tone: NuChipTone.gold),
            SizedBox(width: 8),
            NuChip(label: 'Your Turn', tone: NuChipTone.tertiary),
          ]),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    // The label `Text` inherits its style from the ancestor
    // `AnimatedDefaultTextStyle` rather than carrying one of its own.
    final linkStyle = tester
        .widget<AnimatedDefaultTextStyle>(find.ancestor(
            of: find.text('Difficulty Setting'),
            matching: find.byType(AnimatedDefaultTextStyle)))
        .style;
    expect(linkStyle.decoration, TextDecoration.underline);
    expect(linkStyle.color, _cyan);
    await _capture(tester, key, 'C07_C10_link_chips');
  });

  testWidgets(
      'C08 — choice cards are dark fill + neon circle-outline icon, '
      'combat variant is magenta', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 360, 280);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 360,
      height: 280,
      child: Column(
        children: [
          NuChoiceCard(
            variant: NuChoiceCardVariant.solo,
            icon: Icons.person,
            title: 'Solo Mode',
            description: 'Play alone',
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          NuChoiceCard(
            variant: NuChoiceCardVariant.combat,
            icon: Icons.bolt,
            title: 'Combat Mode',
            description: 'Play via Bluetooth',
            onPressed: () {},
          ),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C08_choice_cards');
  });

  testWidgets('C08 — difficulty tiles use easy/medium/hard/extreme tokens',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 360, 180);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 360,
      height: 180,
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          NuChoiceCard(
              variant: NuChoiceCardVariant.easy,
              layout: NuChoiceCardLayout.tile,
              title: 'Easy',
              onPressed: () {}),
          NuChoiceCard(
              variant: NuChoiceCardVariant.medium,
              layout: NuChoiceCardLayout.tile,
              title: 'Medium',
              onPressed: () {}),
          NuChoiceCard(
              variant: NuChoiceCardVariant.hard,
              layout: NuChoiceCardLayout.tile,
              title: 'Hard',
              onPressed: () {}),
          NuChoiceCard(
              variant: NuChoiceCardVariant.extreme,
              layout: NuChoiceCardLayout.tile,
              title: 'Extreme',
              onPressed: () {}),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C08_difficulty_tiles');
  });

  testWidgets('C09 — panel is dark 70% fill + 1px muted 40% border',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 300, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 300,
      height: 160,
      child: NuPanel(
        icon: Icons.person,
        label: 'Author',
        child: const Text('BOM\nVersion 2.8.13'),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C09_panel');
  });

  testWidgets(
      'C11 — segmented tabs: solid magenta fill on selected, dark '
      'text', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 100,
      child: Center(
        child: NuTabs(
          items: const ['Day', 'Week', 'All'],
          selected: 1,
          onChanged: (_) {},
        ),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C11_tabs');
  });

  testWidgets(
      'C12-C15 — toggle/slider/text-field/dropdown use arcade '
      'bottom-border + outline language', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 420, 340);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 420,
      height: 340,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NuToggle(value: true, label: 'Vibrate', onChanged: (_) {}),
          const SizedBox(height: 12),
          NuSlider(value: 0.58, onChanged: (_) {}),
          const SizedBox(height: 12),
          NuTextField(placeholder: 'Anonymous'),
          const SizedBox(height: 12),
          NuDropdown(
              value: 'English', options: const ['English'], onChanged: (_) {}),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C12_C15_form_controls');
  });

  testWidgets(
      'C16 — keypad keys are dark-fill cyan outline tiles, submit is '
      'magenta', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 440);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 440,
      child: const NuKeypad(),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C16_keypad');
  });

  testWidgets(
      'C17 — number ring draws a segmented (dashed) sweep, not a '
      'solid round-cap arc', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 180, 180);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 180,
      height: 180,
      child: const NuNumberRing(value: '34', progress: 0.6, size: 140),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(ShaderMask), findsWidgets); // chrome-gradient digits
    await _capture(tester, key, 'C17_number_ring');
  });

  testWidgets(
      'C18 — answer input: idle cyan, correct cyan flash, wrong '
      'magenta + RGB-split shadows', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 420);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 420,
      child: const Column(
        children: [
          NuAnswerInput(value: '5|'),
          SizedBox(height: 12),
          NuAnswerInput(value: '53', status: NuAnswerStatus.correct),
          SizedBox(height: 12),
          NuAnswerInput(value: '48', status: NuAnswerStatus.wrong),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C18_answer_input');
  });

  testWidgets(
      'C19 — HUD pills stack label-over-value, stars/hearts outline '
      'when empty', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 160,
      child: const NuHud(level: '3-1', score: '60', progress: 0.62, stars: 2),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('LEVEL'), findsOneWidget); // uppercased label
    await _capture(tester, key, 'C19_hud');
  });

  testWidgets(
      'C20 — rank badges are tapered-shield outline tiles with plain '
      'ordinal text', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 260, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 260,
      height: 100,
      child: const Row(children: [
        NuRankBadge(kind: NuRankBadgeKind.one, width: 50),
        SizedBox(width: 8),
        NuRankBadge(kind: NuRankBadgeKind.two, width: 50),
        SizedBox(width: 8),
        NuRankBadge(kind: NuRankBadgeKind.three, width: 50),
      ]),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('1st'), findsOneWidget);
    expect(find.text('2nd'), findsOneWidget);
    expect(find.text('3rd'), findsOneWidget);
    await _capture(tester, key, 'C20_rank_badges');
  });

  testWidgets(
      'C20 — leader row: same plain chrome for every rank (no '
      'podium card)', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 100,
      child: const NuLeaderRow(
          rank: 1,
          player: 'SumSprinter',
          mode: 'Medium',
          date: '',
          score: '806'),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C20_leader_row');
  });

  testWidgets(
      'C21/C22 — player panels cyan/magenta outline, VS mark is a '
      'skewed magenta circle', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 180);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 180,
      child: const Row(
        children: [
          Expanded(
            child: NuPlayerPanel(
                side: NuPlayerSide.you, label: 'You', score: '6', active: true),
          ),
          NuVsMark(size: 52),
          Expanded(
            child: NuPlayerPanel(
                side: NuPlayerSide.opponent, label: 'Opponent', score: '4'),
          ),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C21_C22_duel_panels');
  });

  testWidgets(
      'C23/C24 — room tiles are chrome-digit cyan tiles, scan is a '
      'grid-pattern radar', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 160,
      child: const Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            NuRoomCodeTile(digit: '4'),
            SizedBox(width: 8),
            NuRoomCodeTile(digit: '7'),
            SizedBox(width: 8),
            NuRoomCodeTile(digit: '2'),
            SizedBox(width: 8),
            NuRoomCodeTile(digit: '9'),
          ]),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(ShaderMask), findsWidgets);
    await _capture(tester, key, 'C23_room_code');
  });

  testWidgets('C24 — scan indicator renders without throwing', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 160, 160);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 160,
      height: 160,
      child: const NuScanIndicator(),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C24_scan_indicator');
  });

  testWidgets(
      'C25 — reward trophy is a magenta-outline badge over a gold '
      'halo', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 220, 180);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 220,
      height: 180,
      child: const NuReward(width: 180),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.emoji_events), findsOneWidget);
    await _capture(tester, key, 'C25_reward_win');
  });

  testWidgets('C25 — level-up stars are cyan, combo pill is gold outline',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 220, 140);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 220,
      height: 140,
      child: const NuReward(
          width: 180, kind: NuRewardKind.levelUp, points: '+20', combo: 3),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Combo'), findsOneWidget);
    await _capture(tester, key, 'C25_reward_levelup');
  });

  testWidgets('C26 — dialog is a dark panel with a double neon outline',
      (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 320);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 320,
      child: NuDialog(
        title: 'Paused',
        primaryLabel: 'Resume',
        onPrimary: () {},
        secondaryLabel: 'Quit',
        onSecondary: () {},
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C26_dialog');
  });

  testWidgets(
      'C27/C29 — toast is a monospace terminal bar, divider is a '
      'magenta rule', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 340, 100);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 340,
      height: 100,
      child: const Column(
        children: [
          NuToast(message: 'Advertising room! Waiting for opponent…'),
          SizedBox(height: 16),
          NuDivider(),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'C27_C29_toast_divider');
  });
}
