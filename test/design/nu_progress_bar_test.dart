import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';

class _Harness extends StatelessWidget {
  final Widget child;
  const _Harness({required this.child});

  @override
  Widget build(BuildContext context) {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    return Theme(
      data: bundle.toThemeData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          width: 390,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(gradient: bundle.theme.background),
          child: child,
        ),
      ),
    );
  }
}

void main() {
  testWidgets('throws for a theme without a C19 look yet', (tester) async {
    final bundle = NuThemeRegistry.of(NuThemeId.tealGlow);
    final data = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      extensions: [bundle.theme.copyWith(id: NuThemeId.clayToy), bundle.motion],
    );
    await tester.pumpWidget(
      Theme(
        data: data,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: NuProgressBar(progress: 0.5),
        ),
      ),
    );
    expect(tester.takeException(), isA<UnimplementedError>());
  });

  testWidgets('renders single progress bar with widthFactor', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuProgressBar(
        progress: 0.65,
        semanticsLabel: 'Level progress',
      ),
    ));

    expect(find.byType(NuProgressBar), findsOneWidget);
    expect(find.bySemanticsLabel('Level progress'), findsOneWidget);

    final fractionalBox = tester.widget<FractionallySizedBox>(
      find.descendant(
        of: find.byType(NuProgressBar),
        matching: find.byType(FractionallySizedBox),
      ),
    );
    expect(fractionalBox.widthFactor, 0.65);
  });

  testWidgets('renders split timer bar with you and opponent segments',
      (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuProgressBar.split(
        you: 0.55,
        opponent: 0.45,
      ),
    ));

    expect(find.byType(NuProgressBar), findsOneWidget);
    expect(find.bySemanticsLabel('Turn timer'), findsOneWidget);

    // Split bar renders via Row with Expanded children
    final row = tester.widget<Row>(
      find.descendant(
        of: find.byType(NuProgressBar),
        matching: find.byType(Row),
      ),
    );
    expect(row.children.length, 2); // you (550) + opponent (450)
  });

  testWidgets('renders split timer bar with you only and remaining empty space',
      (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuProgressBar.split(
        you: 0.4,
        opponent: 0.0,
      ),
    ));

    expect(find.byType(NuProgressBar), findsOneWidget);
    // When opponent is 0, renders single bar via FractionallySizedBox
    final fractionalBox = tester.widget<FractionallySizedBox>(
      find.descendant(
        of: find.byType(NuProgressBar),
        matching: find.byType(FractionallySizedBox),
      ),
    );
    expect(fractionalBox.widthFactor, 0.4);
  });

  testWidgets('respects explicit height parameter', (tester) async {
    await tester.pumpWidget(const _Harness(
      child: NuProgressBar(
        progress: 0.5,
        height: 16.0,
      ),
    ));

    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(NuProgressBar),
        matching: find.byType(Container),
      ),
    );
    expect(container.constraints?.maxHeight, 16.0);
  });
}

