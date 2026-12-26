import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/themes/doodle_notebook.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Doodle Notebook theme-parity smoke + spec-compliance tests
/// (`.plans/nu-theme-8way-parity/PLAN.md`). `NuThemeRegistry` doesn't know
/// about [NuThemeId.doodleNotebook] yet (wiring it is the orchestrator's
/// job, not this worktree's — see the task guardline), so every test here
/// builds its own [NuThemeBundle] directly from [doodleNotebookTheme] /
/// [doodleNotebookMotion] instead of going through the registry.
///
/// Pass `--dart-define=BOARD_SHOT_DIR=path` to also capture a PNG per case
/// (same mechanism `cosmic_spec_investigate_test.dart` uses).
const _outDir = String.fromEnvironment('BOARD_SHOT_DIR', defaultValue: '');

final _bundle = NuThemeBundle(doodleNotebookTheme, doodleNotebookMotion);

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
    return Localizations(
      locale: const Locale('en'),
      delegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: boundaryKey,
          child: Theme(
            data: _bundle.toThemeData(),
            child: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Container(
                width: width,
                height: height,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(gradient: _bundle.theme.background),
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

Future<void> _show(
  WidgetTester tester,
  String name,
  Widget child, {
  double w = 320,
  double h = 160,
}) async {
  final key = GlobalKey();
  await _sizeSurface(tester, w, h);
  await tester.pumpWidget(_Harness(
    boundaryKey: key,
    width: w,
    height: h,
    child: Center(child: child),
  ));
  await tester.pump();
  expect(tester.takeException(), isNull, reason: name);
  await _capture(tester, key, name);
}

void main() {
  group('theme tokens', () {
    test('doodleNotebookTheme has the registry palette', () {
      expect(doodleNotebookTheme.id, NuThemeId.doodleNotebook);
      expect(doodleNotebookTheme.primary, const Color(0xFF2F6BFF));
      expect(doodleNotebookTheme.gold, const Color(0xFFFFD43B));
      expect(doodleNotebookTheme.tertiary, const Color(0xFFFF6B6B));
      expect(doodleNotebookTheme.success, const Color(0xFF3CCB7F));
      expect(doodleNotebookTheme.surfaceDim, const Color(0xFFFBF8F0));
      // Theme Lock: never uppercase.
      expect(doodleNotebookTheme.labelUppercase, isFalse);
      // Theme Lock: hard offset shadow, no glow blur.
      expect(doodleNotebookTheme.edgeShadowDepth, greaterThan(0));
      expect(doodleNotebookTheme.glowBlurMax, 0);
      expect(doodleNotebookTheme.innerHighlightOpacity, 0);
    });

    test('doodleNotebookMotion matches rules §3b Theme G', () {
      expect(doodleNotebookMotion.enter, const Duration(milliseconds: 450));
      expect(doodleNotebookMotion.press, const Duration(milliseconds: 120));
      expect(doodleNotebookMotion.reward, const Duration(milliseconds: 600));
      expect(doodleNotebookMotion.stepped, isTrue);
    });
  });

  group('C01 background', () {
    testWidgets('renders flat paper + grid, no exception', (tester) async {
      final key = GlobalKey();
      await _sizeSurface(tester, 220, 320);
      await tester.pumpWidget(_Harness(
        boundaryKey: key,
        width: 220,
        height: 320,
        child: NuBackground(child: const SizedBox()),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await _capture(tester, key, 'C01_background');
    });
  });

  testWidgets('C02 back button', (tester) async {
    await _show(tester, 'C02_back_button', NuBackButton(onPressed: () {}),
        w: 120, h: 120);
  });

  testWidgets('C03 screen title — blue + underline, not ink', (tester) async {
    final key = GlobalKey();
    await _sizeSurface(tester, 320, 120);
    await tester.pumpWidget(_Harness(
      boundaryKey: key,
      width: 320,
      height: 120,
      child: const Align(
        alignment: Alignment.centerLeft,
        child: NuScreenTitle('Select Play Mode'),
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    final richText = tester.widgetList<RichText>(find.byType(RichText)).first;
    final span = richText.text as TextSpan;
    expect(span.style!.color, doodleNotebookTheme.primary);
    await _capture(tester, key, 'C03_screen_title');
  });

  testWidgets('C04 type scale uses Dancing Script / Charmonman',
      (tester) async {
    expect(doodleNotebookTheme.display.fontFamily, 'Dancing Script');
    expect(doodleNotebookTheme.h1.fontFamily, 'Dancing Script');
    expect(doodleNotebookTheme.body.fontFamily, 'Charmonman');
    expect(doodleNotebookTheme.label.fontFamily, 'Charmonman');
  });

  testWidgets('C05 primary button', (tester) async {
    await _show(tester, 'C05_primary_button',
        NuPrimaryButton(label: 'Instant Start', onPressed: () {}),
        w: 260, h: 100);
  });

  testWidgets('C06 secondary button, sentence case (no uppercase)',
      (tester) async {
    await _show(tester, 'C06_secondary_button',
        NuSecondaryButton(label: 'Start', onPressed: () {}),
        w: 220, h: 80);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('START'), findsNothing);
  });

  testWidgets('C07 link button', (tester) async {
    await _show(tester, 'C07_link_button',
        NuLinkButton(label: 'Difficulty Setting', onPressed: () {}),
        w: 360, h: 80);
  });

  testWidgets('C08 choice card — mode + difficulty variants', (tester) async {
    await _show(
      tester,
      'C08_choice_card_solo',
      NuChoiceCard(
        variant: NuChoiceCardVariant.solo,
        icon: Icons.person,
        title: 'Solo Mode',
        description: 'Play alone and beat your high score',
        onPressed: () {},
      ),
      w: 380,
      h: 170,
    );
    await _show(
      tester,
      'C08_choice_card_extreme',
      NuChoiceCard(
        variant: NuChoiceCardVariant.extreme,
        title: 'Extreme',
        onPressed: () {},
      ),
      w: 260,
      h: 120,
    );
  });

  testWidgets('C09 panel', (tester) async {
    await _show(
      tester,
      'C09_panel',
      const NuPanel(
        icon: Icons.info,
        label: 'Author',
        child: Text('BOM\nVersion 2.8.15'),
      ),
      w: 260,
      h: 140,
    );
  });

  testWidgets('C10 chip row, sentence case', (tester) async {
    await _show(
      tester,
      'C10_chips',
      const Wrap(
        spacing: 8,
        children: [
          NuChip(label: 'Best', value: '980', tone: NuChipTone.primary),
          NuChip(label: 'Last Played'),
          NuChip(label: 'Your Turn', tone: NuChipTone.tertiary),
        ],
      ),
      w: 320,
      h: 60,
    );
  });

  testWidgets('C11 tabs', (tester) async {
    await _show(
      tester,
      'C11_tabs',
      NuTabs(
          items: const ['Day', 'Week', 'All'], selected: 1, onChanged: (_) {}),
      w: 300,
      h: 70,
    );
  });

  testWidgets('C12 toggle', (tester) async {
    await _show(tester, 'C12_toggle', NuToggle(value: true, onChanged: (_) {}),
        w: 120, h: 60);
  });

  testWidgets('C13 slider', (tester) async {
    await _show(tester, 'C13_slider',
        NuSlider(value: 8, min: 0, max: 10, onChanged: (_) {}),
        w: 260, h: 60);
  });

  testWidgets('C14 text field', (tester) async {
    await _show(
        tester, 'C14_text_field', const NuTextField(placeholder: 'Anonymous'),
        w: 280, h: 80);
  });

  testWidgets('C15 dropdown', (tester) async {
    // `DropdownButton`'s popup menu needs an `Overlay` ancestor (normally
    // supplied by `MaterialApp`/`Navigator` in the real app) — same
    // wrapper `nu_dropdown_test.dart` uses.
    await _show(
      tester,
      'C15_dropdown',
      Overlay(
        initialEntries: [
          OverlayEntry(
            builder: (context) => Center(
              child: NuDropdown(
                  value: 'English',
                  options: const ['English', 'Spanish'],
                  onChanged: (_) {}),
            ),
          ),
        ],
      ),
      w: 280,
      h: 80,
    );
  });

  testWidgets('C16 keypad — grid + submit state', (tester) async {
    await _show(
      tester,
      'C16_keypad',
      NuKeypad(onDigit: (_) {}, onFn: () {}, onAction: () {}),
      w: 340,
      h: 420,
    );
  });

  testWidgets('C17 number ring / countdown', (tester) async {
    await _show(
      tester,
      'C17_number_ring',
      const NuNumberRing(value: '34', progress: 0.6, size: 160),
      w: 200,
      h: 200,
    );
  });

  testWidgets('C18 answer input — idle/correct/wrong', (tester) async {
    await _show(tester, 'C18_answer_idle',
        const NuAnswerInput(value: '5', status: NuAnswerStatus.idle),
        w: 220, h: 130);
    await _show(tester, 'C18_answer_correct',
        const NuAnswerInput(value: '53', status: NuAnswerStatus.correct),
        w: 220, h: 130);
    await _show(tester, 'C18_answer_wrong',
        const NuAnswerInput(value: '48', status: NuAnswerStatus.wrong),
        w: 220, h: 130);
  });

  testWidgets('C19 HUD + stars + hearts', (tester) async {
    await _show(
      tester,
      'C19_hud',
      const NuHud(level: '3-1', score: '60', progress: 0.62, stars: 2),
      w: 300,
      h: 120,
    );
    await _show(
      tester,
      'C19_hearts_crossed',
      const NuStars(count: 1, total: 3, shape: NuStarsShape.heart),
      w: 180,
      h: 60,
    );
  });

  testWidgets('C20 rank badges + leader row', (tester) async {
    await _show(
      tester,
      'C20_rank_badges',
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuRankBadge(kind: NuRankBadgeKind.one, width: 60),
          SizedBox(width: 8),
          NuRankBadge(kind: NuRankBadgeKind.two, width: 60),
          SizedBox(width: 8),
          NuRankBadge(kind: NuRankBadgeKind.three, width: 60),
        ],
      ),
      w: 280,
      h: 100,
    );
    await _show(
      tester,
      'C20_leader_row',
      const NuLeaderRow(
        rank: 4,
        player: 'SumSprinter',
        mode: 'Solo',
        date: '',
        score: '806',
        isYou: true,
      ),
      w: 320,
      h: 70,
    );
  });

  testWidgets('C21/22 player panels + VS mark', (tester) async {
    await _show(
      tester,
      'C21_player_panels',
      const Row(
        children: [
          Expanded(
            child: NuPlayerPanel(
                side: NuPlayerSide.you, label: 'You', score: '6', active: true),
          ),
          SizedBox(width: 8),
          NuVsMark(size: 60),
          SizedBox(width: 8),
          Expanded(
            child: NuPlayerPanel(
                side: NuPlayerSide.opponent, label: 'Opponent', score: '4'),
          ),
        ],
      ),
      w: 340,
      h: 170,
    );
  });

  testWidgets('C23/24 room code tile + scan indicator', (tester) async {
    await _show(
      tester,
      'C23_room_code',
      const NuRoomCode(code: '4729'),
      w: 240,
      h: 240,
    );
    await _show(tester, 'C24_scan_indicator', const NuScanIndicator(),
        w: 300, h: 300);
  });

  testWidgets('C25 reward — win sticker + level up', (tester) async {
    await _show(tester, 'C25_reward_win', const NuReward(width: 200),
        w: 240, h: 200);
    await _show(
      tester,
      'C25_reward_levelup',
      const NuReward(
          kind: NuRewardKind.levelUp, width: 200, points: '+20', combo: 3),
      w: 240,
      h: 200,
    );
  });

  testWidgets('C26 dialog', (tester) async {
    await _show(
      tester,
      'C26_dialog',
      NuDialog(
        title: 'Paused',
        primaryLabel: 'Resume',
        onPrimary: () {},
        secondaryLabel: 'Quit',
        onSecondary: () {},
      ),
      w: 320,
      h: 320,
    );
  });

  testWidgets('C27 toast', (tester) async {
    await _show(tester, 'C27_toast',
        const NuToast(message: 'Advertising room! Waiting for opponent…'),
        w: 320, h: 70);
  });

  testWidgets('C29 divider', (tester) async {
    await _show(tester, 'C29_divider', const NuDivider(), w: 260, h: 30);
  });

  testWidgets('C16 equation choices (Pick Right)', (tester) async {
    await _show(
      tester,
      'pick_right_choices',
      SizedBox(
        height: 220,
        child: NuEquationChoices(
          equations: const ['7 + 5', '6 + 6', '8 + 3'],
          correctIndex: 1,
          onSelect: (_) {},
        ),
      ),
      w: 260,
      h: 240,
    );
  });

  testWidgets('NuLogo — tinted ink-blue lockup from the shared asset',
      (tester) async {
    await _show(tester, 'logo', const NuLogo(size: 100), w: 260, h: 140);
  });

  testWidgets('NuRadar decorative compass', (tester) async {
    await _show(tester, 'radar', const NuRadar(size: 140), w: 180, h: 180);
  });

  testWidgets('NuProgressBar — split you/opponent hatch fill', (tester) async {
    await _show(
      tester,
      'progress_bar_split',
      const NuProgressBar.split(you: 0.4, opponent: 0.3),
      w: 280,
      h: 40,
    );
  });

  testWidgets('NuGlassPanel — flat paper, no blur', (tester) async {
    await _show(
      tester,
      'glass_panel',
      const NuGlassPanel(child: Text('content')),
      w: 220,
      h: 100,
    );
  });

  testWidgets('NuIconButton', (tester) async {
    await _show(
      tester,
      'icon_button',
      NuIconButton(
          icon: Icons.settings, semanticLabel: 'Settings', onPressed: () {}),
      w: 100,
      h: 100,
    );
  });
}
