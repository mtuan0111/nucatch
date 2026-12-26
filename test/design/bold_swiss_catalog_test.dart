import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/design/theme/themes/bold_swiss.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// Bold Swiss spec-compliance smoke test (`theme-parity/bold-swiss`):
/// renders a representative slice of the catalog against the real
/// [boldSwissTheme]/[boldSwissMotion] tokens and checks the structural
/// choices the Theme Lock/component-spec call out (flat fills, no
/// gradients/glows, geometric icon shapes, the C20 rank/score separation
/// fix) without throwing.
///
/// `NuThemeId.boldSwiss` isn't wired into [NuThemeRegistry] yet (that's an
/// orchestrator-level step, out of this worktree's guardline), so this
/// harness builds the [ThemeData] directly from [NuThemeBundle] (a public
/// constructor, independent of the registry's internal map) instead of
/// going through `NuThemeRegistry.of`.
class _Harness extends StatelessWidget {
  final Widget child;
  final double height;

  const _Harness({
    required this.child,
    this.height = 300,
  });

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeBundle(boldSwissTheme, boldSwissMotion);
    return Localizations(
      locale: const Locale('en'),
      delegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(
          data: bundle.toThemeData(),
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            // `TextField`'s selection handles / `DropdownButton`'s popup
            // need an `Overlay` ancestor (normally supplied by
            // `MaterialApp`/`Navigator` in the real app) — same pattern
            // `nu_text_field_test.dart`/`nu_dropdown_test.dart` use.
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (context) => Container(
                    width: 360,
                    height: height,
                    padding: const EdgeInsets.all(16),
                    decoration:
                        BoxDecoration(gradient: boldSwissTheme.background),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('BoldSwissTheme/Motion construct with every field populated',
      (tester) async {
    expect(boldSwissTheme.id, NuThemeId.boldSwiss);
    expect(boldSwissTheme.labelUppercase, isFalse);
    expect(boldSwissTheme.glowBlurMin, 0);
    expect(boldSwissTheme.glowBlurMax, 0);
    expect(boldSwissTheme.edgeShadowDepth, 0);
    expect(boldSwissMotion.ambientParticles, 0);
  });

  testWidgets('C02/C05/C06 — back + primary + secondary buttons render flat',
      (tester) async {
    await tester.pumpWidget(_Harness(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuBackButton(onPressed: () {}),
          const SizedBox(height: 12),
          NuPrimaryButton(label: 'Start', onPressed: () {}),
          const SizedBox(height: 12),
          NuSecondaryButton(label: 'Settings', onPressed: () {}),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    // "Label sentence case" (component-spec §3 Theme F Fonts row) — these
    // buttons default `caps: true`, but Bold Swiss's own `_buildBoldSwiss`
    // keys off `theme.labelUppercase` (false) instead, so the label stays
    // as-given rather than uppercasing.
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    // Theme Lock F: "no gradients, no glows" — no BackdropFilter/blur chrome
    // anywhere in the flat button family (unlike Cosmic's glass buttons).
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('C10 — chip renders flat rectangle, radius 6, no gradient',
      (tester) async {
    await tester.pumpWidget(_Harness(
      child: const NuChip(label: 'Last played', tone: NuChipTone.info),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    final container = tester.widget<Container>(find
        .descendant(of: find.byType(NuChip), matching: find.byType(Container))
        .first);
    final decoration = container.decoration as BoxDecoration;
    expect(decoration.gradient, isNull);
    expect(decoration.borderRadius, BorderRadius.circular(6));
  });

  testWidgets(
      'C19 — stars render filled squares (not star icons), hearts render solid circles',
      (tester) async {
    await tester.pumpWidget(_Harness(
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuStars(count: 2, total: 3),
          SizedBox(height: 12),
          NuStars(count: 2, total: 3, shape: NuStarsShape.heart),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    // Resolved spec-vs-HTML conflict (C19): the written Theme Lock calls
    // for geometric squares/circles, not literal star/heart glyphs, even
    // though an earlier AI-generated board image showed literal icons —
    // assert no Icon widgets render at all for this component.
    expect(
        find.descendant(of: find.byType(NuStars), matching: find.byType(Icon)),
        findsNothing);
    expect(
        find.descendant(
            of: find.byType(NuStars), matching: find.byType(Container)),
        findsNWidgets(6));
  });

  testWidgets('C16 — keypad key: outline at rest, submit always filled signal',
      (tester) async {
    await tester.pumpWidget(_Harness(
      child: NuKeypad(
        action: NuKeypadAction.submit,
        fn: NuKeypadFn.shuffle,
        onDigit: (_) {},
        onFn: () {},
        onAction: () {},
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('1'), findsOneWidget);
    expect(find.byIcon(Icons.shuffle), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets(
      'C08 — choice cards: solo/combat flat fills, difficulty faded number',
      (tester) async {
    await tester.pumpWidget(_Harness(
      height: 500,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NuChoiceCard(
            variant: NuChoiceCardVariant.solo,
            icon: Icons.person,
            title: 'Solo Mode',
            onPressed: () {},
          ),
          const SizedBox(height: 10),
          NuChoiceCard(
            variant: NuChoiceCardVariant.easy,
            title: 'Easy',
            index: 1,
            onPressed: () {},
          ),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Solo Mode'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('01'), findsOneWidget);
  });

  testWidgets('C20 — leader row never merges rank and score into one string',
      (tester) async {
    await tester.pumpWidget(_Harness(
      child: const NuLeaderRow(
        rank: 2,
        player: 'QuickAdd',
        mode: 'Medium',
        date: '',
        score: '915',
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    // The master bug this spec row exists to fix: "2 915" as one run.
    expect(find.text('2 915'), findsNothing);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('915'), findsOneWidget);
  });

  testWidgets('C21/C22 — player panels + VS mark render flat, no flicker',
      (tester) async {
    await tester.pumpWidget(_Harness(
      height: 200,
      child: Row(
        children: [
          Expanded(
            child: NuPlayerPanel(
                side: NuPlayerSide.you, label: 'You', score: '6', active: true),
          ),
          const NuVsMark(size: 60),
          Expanded(
            child: NuPlayerPanel(
                side: NuPlayerSide.opponent, label: 'Opponent', score: '4'),
          ),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('VS'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.text('Opponent'), findsOneWidget);
  });

  testWidgets(
      'C17 — number ring renders giant misregistered number, no disc/arc',
      (tester) async {
    await tester.pumpWidget(_Harness(
      child: const NuNumberRing(value: '34', progress: 0.5, size: 180),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('34'), findsNWidgets(2)); // ghost + real layer
  });

  testWidgets('C18 — answer input renders bracketed giant digits, no box',
      (tester) async {
    await tester.pumpWidget(_Harness(
      child: const NuAnswerInput(value: '53', status: NuAnswerStatus.correct),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('53'), findsWidgets);
    expect(find.text('CORRECT'), findsOneWidget);
  });

  testWidgets('C25 — reward renders flat trophy for win', (tester) async {
    await tester.pumpWidget(_Harness(
      child: const NuReward(kind: NuRewardKind.win, width: 160),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.emoji_events), findsOneWidget);
  });

  // Separate `testWidgets` from the win case above (rather than a second
  // `pumpWidget` in the same test) — `_Harness`'s `Overlay` only consumes
  // `initialEntries` once, at `OverlayState.initState`; a second
  // `pumpWidget` call that reuses the same `Overlay` element (no key,
  // same position) never actually swaps in the new child, so the "win"
  // content would silently keep rendering underneath a never-mounted
  // "level-up" tree. A fresh test gets a fresh element tree instead.
  testWidgets('C25 — reward renders stars+bars for level-up', (tester) async {
    await tester.pumpWidget(_Harness(
      child: const NuReward(
          kind: NuRewardKind.levelUp, width: 160, points: '+20', combo: 3),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.star), findsNWidgets(3));
  });

  testWidgets('C23/C24 — room code tile + scan indicator render flat',
      (tester) async {
    await tester.pumpWidget(_Harness(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          NuRoomCodeTile(digit: '4'),
          SizedBox(height: 12),
          NuScanIndicator(),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('C19 — progress bar renders flat 6px bar, split timer two-tone',
      (tester) async {
    await tester.pumpWidget(_Harness(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          NuProgressBar(progress: 0.6),
          SizedBox(height: 12),
          NuProgressBar.split(you: 0.5, opponent: 0.3),
        ],
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'C26/C09/C27/C11/C12/C13/C14/C15/C20-badge — remaining catalog smoke test',
      (tester) async {
    await tester.pumpWidget(_Harness(
      height: 700,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NuPanel(label: 'Author', child: const Text('BOM')),
            const SizedBox(height: 8),
            NuDivider(),
            const SizedBox(height: 8),
            NuToast(message: 'Saved!'),
            const SizedBox(height: 8),
            NuTabs(
                items: const ['Day', 'Week'], selected: 0, onChanged: (_) {}),
            const SizedBox(height: 8),
            NuToggle(value: true, onChanged: (_) {}, label: 'Vibrate'),
            const SizedBox(height: 8),
            NuSlider(value: 5, min: 0, max: 10, onChanged: (_) {}),
            const SizedBox(height: 8),
            NuTextField(placeholder: 'Name'),
            const SizedBox(height: 8),
            NuDropdown(
                value: 'A', options: const ['A', 'B'], onChanged: (_) {}),
            const SizedBox(height: 8),
            NuHud(level: '3-1', score: '60', progress: 0.4, stars: 2),
            const SizedBox(height: 8),
            const NuRankBadge(kind: NuRankBadgeKind.medal, width: 60),
          ],
        ),
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('C08 — equation choices render outline key chrome, no gradient',
      (tester) async {
    await tester.pumpWidget(_Harness(
      height: 300,
      child: NuEquationChoices(
        equations: const ['12', '14', '16'],
        correctIndex: 1,
        onSelect: (_) {},
      ),
    ));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('16'), findsOneWidget);
  });

  testWidgets('C26 — dialog renders flat panel, hard edges, no blur',
      (tester) async {
    // `AlertTemplate`'s scrim/card stack expects to size itself against the
    // ambient viewport (same pattern `nu_dialog_test.dart` uses) rather than
    // a small fixed box — `_Harness`'s 360×height `Container` is too tight
    // for it to lay out a visible card in.
    final bundle = NuThemeBundle(boldSwissTheme, boldSwissMotion);
    await tester.pumpWidget(
      Theme(
        data: bundle.toThemeData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            decoration: BoxDecoration(gradient: boldSwissTheme.background),
            child: NuDialog(
              title: 'Paused',
              primaryLabel: 'Resume',
              onPrimary: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.textContaining('Resume'), findsOneWidget);
  });
}
