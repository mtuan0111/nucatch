import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/themes/clay_toy.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Clay Toy spec-compliance smoke test (`.plans/nu-theme-8way-parity/`):
/// pumps every `Nu*` catalog widget this pass gave a `case
/// NuThemeId.clayToy:` branch under the real [ClayToyTheme]/[ClayToyMotion]
/// pair and asserts it renders with no exception. `NuThemeId.clayToy` isn't
/// registered in `NuThemeRegistry` yet (the orchestrator does that after
/// every theme reports back), so [_Harness] builds the [ThemeData] directly
/// from [NuThemeBundle] instead of going through the registry.
///
/// Pass `--dart-define=BOARD_SHOT_DIR=path` to also capture a PNG per case,
/// for side-by-side comparison against `design/refs/html/clay_registry.html`
/// rendered via headless Chrome.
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
  final bool withBackground;

  const _Harness({
    required this.child,
    required this.boundaryKey,
    required this.width,
    required this.height,
    this.withBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeBundle(clayToyTheme, clayToyMotion);
    final themeData = bundle.toThemeData();
    return Localizations(
      // `NuTextField`/`NuDropdown` wrap stock `TextField`/`DropdownButton`,
      // which assert on `MaterialLocalizations` — a lean `Localizations`
      // ancestor (no full `MaterialApp`/`Scaffold` chrome) satisfies that
      // without adding visual noise to the capture.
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
            data: themeData,
            child: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Container(
                width: width,
                height: height,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: withBackground ? null : clayToyTheme.background,
                ),
                child: withBackground
                    ? NuBackground(child: child)
                    : Center(child: child),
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

Future<void> _pump(
  WidgetTester tester,
  String name,
  Widget child, {
  double w = 320,
  double h = 160,
  bool withBackground = false,
}) async {
  final key = GlobalKey();
  await _sizeSurface(tester, w, h);
  await tester.pumpWidget(_Harness(
    boundaryKey: key,
    width: w,
    height: h,
    withBackground: withBackground,
    child: child,
  ));
  await tester.pump();
  expect(tester.takeException(), isNull, reason: '$name threw on first pump');
  await _capture(tester, key, name);
}

void main() {
  testWidgets('clay_toy theme fields are fully populated', (tester) async {
    expect(clayToyTheme.id, NuThemeId.clayToy);
    expect(clayToyTheme.labelUppercase, isFalse);
    expect(clayToyTheme.edgeShadowDepth, greaterThan(0));
    expect(clayToyTheme.innerHighlightOpacity, greaterThan(0));
    expect(clayToyTheme.outlineWidth, greaterThan(0));
    expect(clayToyMotion.enterCurve, Curves.elasticOut);
    expect(clayToyMotion.numberCurve, Curves.bounceOut);
  });

  testWidgets('C01 NuBackground renders blobs + doodles', (tester) async {
    await _pump(
      tester,
      'C01_background',
      const SizedBox(width: 40, height: 40),
      w: 240,
      h: 240,
      withBackground: true,
    );
  });

  testWidgets('C02 NuBackButton / NuIconButton render', (tester) async {
    await _pump(
      tester,
      'C02_buttons',
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuBackButton(onPressed: () {}),
          const SizedBox(width: 12),
          NuIconButton(
              icon: Icons.language, semanticLabel: 'lang', onPressed: () {}),
        ],
      ),
    );
  });

  testWidgets('C03 NuScreenTitle / NuScreenHeader render', (tester) async {
    await _pump(
      tester,
      'C03_titles',
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const NuScreenTitle('Choose your', accentText: 'arena'),
          NuScreenHeader(title: 'Settings', onBack: () {}),
        ],
      ),
    );
  });

  testWidgets('C05/C06/C07 buttons render', (tester) async {
    await _pump(
      tester,
      'C05_C06_C07_buttons',
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuPrimaryButton(label: 'Instant Start', onPressed: () {}),
          const SizedBox(height: 8),
          NuSecondaryButton(label: 'Start', onPressed: () {}),
          const SizedBox(height: 8),
          NuLinkButton(label: 'Main Menu', onPressed: () {}),
        ],
      ),
      h: 260,
    );
  });

  testWidgets('C08 NuChoiceCard renders every variant', (tester) async {
    await _pump(
      tester,
      'C08_choice_cards',
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuChoiceCard(
              variant: NuChoiceCardVariant.solo,
              title: 'Solo',
              description: 'Play alone',
              icon: Icons.person,
              onPressed: () {}),
          NuChoiceCard(
              variant: NuChoiceCardVariant.combat,
              title: 'Combat',
              icon: Icons.bolt,
              onPressed: () {}),
          NuChoiceCard(
              variant: NuChoiceCardVariant.easy,
              title: 'Easy',
              onPressed: () {}),
          NuChoiceCard(
              variant: NuChoiceCardVariant.extreme,
              layout: NuChoiceCardLayout.tile,
              title: 'Extreme',
              onPressed: () {}),
        ],
      ),
      h: 420,
    );
  });

  testWidgets('C09 NuPanel / NuGlassPanel render', (tester) async {
    await _pump(
      tester,
      'C09_panels',
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuPanel(
              icon: Icons.settings,
              label: 'Settings',
              child: const Text('body')),
          const SizedBox(height: 8),
          const NuGlassPanel(child: Text('score card')),
        ],
      ),
      h: 220,
    );
  });

  testWidgets('C10 NuChip renders every tone', (tester) async {
    await _pump(
      tester,
      'C10_chips',
      Wrap(
        spacing: 8,
        children: const [
          NuChip(label: 'Best', value: '980'),
          NuChip(label: 'Streak', value: '3', tone: NuChipTone.primary),
          NuChip(label: 'Combo', value: 'x2', tone: NuChipTone.gold),
          NuChip(value: '5', tone: NuChipTone.timer),
        ],
      ),
    );
  });

  testWidgets('C11 NuTabs renders selected mint segment', (tester) async {
    await _pump(
      tester,
      'C11_tabs',
      NuTabs(
        items: const ['Day', 'Week', 'All'],
        selected: 1,
        onChanged: (_) {},
      ),
    );
  });

  testWidgets('C12/C13/C14/C15 form controls render', (tester) async {
    await _pump(
      tester,
      'C12_C15_form_controls',
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const NuToggle(value: true, label: 'Vibrate'),
          const SizedBox(height: 8),
          NuSlider(value: 0.6, labelBuilder: (v) => '${(v * 100).round()}'),
          const SizedBox(height: 8),
          const NuTextField(placeholder: 'Player name'),
          const SizedBox(height: 8),
          NuDropdown(
              value: 'English',
              options: const ['English', 'Vietnamese'],
              onChanged: (_) {}),
        ],
      ),
      h: 300,
    );
  });

  testWidgets('C16 NuKeypad renders digits, fn and action keys',
      (tester) async {
    await _pump(
      tester,
      'C16_keypad',
      NuKeypad(onDigit: (_) {}, onFn: () {}, onAction: () {}),
      w: 360,
      h: 460,
    );
  });

  testWidgets('C16 standalone NuKey submit/pause/menu render', (tester) async {
    await _pump(
      tester,
      'C16_keys_standalone',
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuKey(kind: NuKeyKind.shuffle, onPressed: () {}),
          const SizedBox(width: 8),
          NuKey(kind: NuKeyKind.pause, onPressed: () {}),
          const SizedBox(width: 8),
          NuKey(kind: NuKeyKind.submit, onPressed: () {}),
        ],
      ),
    );
  });

  testWidgets('C17 NuNumberRing renders digits + draining arc', (tester) async {
    await _pump(
      tester,
      'C17_number_ring',
      const NuNumberRing(value: '482', progress: 0.6, size: 180),
      w: 220,
      h: 220,
    );
  });

  testWidgets('C18 NuAnswerInput renders idle/correct/wrong', (tester) async {
    await _pump(
      tester,
      'C18_answer_input_idle',
      const NuAnswerInput(value: '48'),
    );
    await _pump(
      tester,
      'C18_answer_input_correct',
      const NuAnswerInput(value: '48', status: NuAnswerStatus.correct),
    );
    await _pump(
      tester,
      'C18_answer_input_wrong',
      const NuAnswerInput(value: '48', status: NuAnswerStatus.wrong),
    );
  });

  testWidgets('C19 NuHud renders pills + progress + stars', (tester) async {
    await _pump(
      tester,
      'C19_hud',
      const NuHud(level: '3-2', score: '120', progress: 0.62, stars: 2),
      h: 180,
    );
  });

  testWidgets('C19 NuStars renders stars and hearts', (tester) async {
    await _pump(
      tester,
      'C19_stars_hearts',
      const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuStars(count: 2, total: 3),
          SizedBox(height: 12),
          NuStars(count: 2, total: 3, shape: NuStarsShape.heart),
        ],
      ),
    );
  });

  testWidgets('C20 NuRankBadge renders rank 1/2/3/medal', (tester) async {
    await _pump(
      tester,
      'C20_rank_badges',
      Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          NuRankBadge(kind: NuRankBadgeKind.one, width: 68),
          SizedBox(width: 8),
          NuRankBadge(kind: NuRankBadgeKind.two, width: 68),
          SizedBox(width: 8),
          NuRankBadge(kind: NuRankBadgeKind.three, width: 68),
          SizedBox(width: 8),
          NuRankBadge(kind: NuRankBadgeKind.medal, width: 68),
        ],
      ),
      w: 380,
    );
  });

  testWidgets('C20 NuLeaderRow renders rank 1 and rank 5', (tester) async {
    await _pump(
      tester,
      'C20_leader_row_rank1',
      const NuLeaderRow(
          rank: 1, player: 'NumNinja', mode: 'Extreme', date: '', score: '980'),
    );
    await _pump(
      tester,
      'C20_leader_row_rank5',
      const NuLeaderRow(
          rank: 5, player: 'Player', mode: 'Hard', date: '', score: '500'),
    );
  });

  testWidgets('C20 NuRankRow (unused-today fallback) renders', (tester) async {
    await _pump(
      tester,
      'C20_rank_row',
      const NuRankRow(rank: 2, name: 'Player', mode: 'Hard', score: '700'),
    );
  });

  testWidgets('C21/C22 NuPlayerPanel + NuVsMark render', (tester) async {
    await _pump(
      tester,
      'C21_C22_duel',
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const NuPlayerPanel(
                  side: NuPlayerSide.you,
                  label: 'You',
                  score: '120',
                  active: true),
              const NuVsMark(size: 58),
              const NuPlayerPanel(
                  side: NuPlayerSide.opponent, label: 'Rival', score: '90'),
            ],
          ),
        ],
      ),
      w: 480,
      h: 220,
    );
  });

  testWidgets('C23/C24 NuRoomCodeTile + NuScanIndicator + NuRadar render',
      (tester) async {
    await _pump(
      tester,
      'C23_room_code',
      Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          NuRoomCodeTile(digit: '4'),
          SizedBox(width: 8),
          NuRoomCodeTile(digit: '2'),
        ],
      ),
    );
    await _pump(
      tester,
      'C24_scan_indicator',
      const NuScanIndicator(),
      w: 260,
      h: 260,
    );
    await _pump(
      tester,
      'C24_radar',
      const NuRadar(size: 140),
      w: 160,
      h: 160,
    );
  });

  testWidgets('C25 NuReward renders win trophy with eyes', (tester) async {
    await _pump(
      tester,
      'C25_reward',
      const NuReward(kind: NuRewardKind.win, width: 220),
      w: 260,
      h: 200,
    );
  });

  testWidgets('C26 NuDialog renders cream slab + actions', (tester) async {
    await _pump(
      tester,
      'C26_dialog',
      NuDialog(
        title: 'Paused',
        message: 'Take a breather',
        primaryLabel: 'Resume',
        onPrimary: () {},
        secondaryLabel: 'Main Menu',
        onSecondary: () {},
      ),
      w: 360,
      h: 400,
    );
  });

  testWidgets('C27 NuToast renders mint pill', (tester) async {
    await _pump(
      tester,
      'C27_toast',
      const NuToast(message: 'Advertising room! Waiting for opponent…'),
    );
  });

  testWidgets('C29 NuDivider renders dotted brown rule', (tester) async {
    await _pump(
      tester,
      'C29_divider',
      const NuDivider(),
      h: 40,
    );
  });

  testWidgets('NuEquationChoices (Pick Right) renders idle/highlight',
      (tester) async {
    await _pump(
      tester,
      'equation_choices',
      SizedBox(
        height: 220,
        child: NuEquationChoices(
          equations: const ['12 + 8', '9 × 2', '30 − 5'],
          correctIndex: 1,
          onSelect: (_) {},
        ),
      ),
      h: 260,
    );
  });

  testWidgets('NuLogo renders tinted mark with glow', (tester) async {
    await _pump(
      tester,
      'logo',
      const NuLogo(size: 100),
      w: 160,
      h: 160,
    );
  });
}
