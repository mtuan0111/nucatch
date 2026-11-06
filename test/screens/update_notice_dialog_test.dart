import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucatch/design/nu_design.dart';
import 'package:nucatch/screens/dialogs/update_notice_dialog.dart';
import 'package:skeleton_core/skeleton_core.dart'
    show AppVersionModel, CoreLocalizations;

AppVersionModel _version({String? releaseMessage, bool isForceUpdate = false}) {
  final now = DateTime(2024, 1, 1);
  return AppVersionModel(
    platform: 'android',
    versionName: '2.9.0',
    buildNumber: '99',
    releaseMessage: releaseMessage,
    isForceUpdate: isForceUpdate,
    updatedAt: now,
    createdAt: now,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required bool isForceUpdate,
  String? releaseMessage,
  VoidCallback? onUpdateLater,
}) async {
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: const [CoreLocalizations.delegate],
    supportedLocales: const [Locale('en')],
    theme: NuThemeRegistry.of(NuThemeId.tealGlow).toThemeData(),
    home: Scaffold(
      body: UpdateNoticeDialog(
        versionInfo: _version(
          releaseMessage: releaseMessage,
          isForceUpdate: isForceUpdate,
        ),
        currentVersion: '2.8.14',
        isForceUpdate: isForceUpdate,
        onUpdateLater: onUpdateLater,
      ),
    ),
  ));
  await tester.pump();
}

void main() {
  testWidgets(
      'optional update: shows Later, no force banner, built on NuDialog',
      (tester) async {
    await _pump(tester, isForceUpdate: false, releaseMessage: '<en>Fixes</en>');

    expect(find.byType(NuDialog), findsOneWidget);
    expect(find.text('Update Available'), findsOneWidget);
    expect(find.text('Current Version'), findsOneWidget);
    expect(find.text('2.8.14'), findsOneWidget);
    expect(find.text('New Version'), findsOneWidget);
    expect(find.text('2.9.0'), findsOneWidget);
    expect(find.text("What's New"), findsOneWidget);
    expect(find.text('Fixes'), findsOneWidget);
    // NuPrimaryButton/NuSecondaryButton uppercase their label
    // (NuTheme.labelUppercase) — assert the rendered text, not the copy.
    expect(find.text('UPDATE'), findsOneWidget);
    expect(find.text('LATER'), findsOneWidget);
    expect(
      find.text('This update is required to continue using the app. '
          'Please update now.'),
      findsNothing,
    );
  });

  testWidgets('force update: no Later button, shows the warning banner',
      (tester) async {
    await _pump(tester, isForceUpdate: true);

    expect(find.text('Update Required'), findsOneWidget);
    expect(find.text('UPDATE NOW'), findsOneWidget);
    expect(find.text('LATER'), findsNothing);
    expect(
      find.text('This update is required to continue using the app. '
          'Please update now.'),
      findsOneWidget,
    );
  });

  testWidgets('optional update: WillPopScope allows back dismiss',
      (tester) async {
    await _pump(tester, isForceUpdate: false);
    final willPopScope = tester.widget<WillPopScope>(find.byType(WillPopScope));
    expect(await willPopScope.onWillPop!(), isTrue);
  });

  testWidgets('force update: WillPopScope blocks back dismiss', (tester) async {
    await _pump(tester, isForceUpdate: true);
    final willPopScope = tester.widget<WillPopScope>(find.byType(WillPopScope));
    expect(await willPopScope.onWillPop!(), isFalse);
  });
}
