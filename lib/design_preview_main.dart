import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nucatch/design/nu_design.dart';

/// Standalone entry point for previewing the nuCatch redesign's `Nu*`
/// catalog widgets and screens live on a device/simulator, independent of
/// the real app's Firebase/dotenv/AdMob bootstrap in `lib/main.dart`.
///
/// Run with: flutter run -t lib/design_preview_main.dart
void main() {
  runApp(const NuDesignPreviewApp());
}

class NuDesignPreviewApp extends StatelessWidget {
  const NuDesignPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NuThemeCubit(NuThemeId.neonArcade),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: NuThemeScope(
          child: NuHomeScreen(
            onInstantStart: () {},
            onStart: () {},
            onTopScore: () {},
            onSettings: () {},
            onAbout: () {},
          ),
        ),
      ),
    );
  }
}
