import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'nu_theme_cubit.dart';
import 'nu_theme_registry.dart';

/// Applies the [NuThemeCubit]'s active theme as a [Theme] over [child], so
/// any descendant can read `Theme.of(context).extension<NuTheme>()` /
/// `<NuMotion>()`. Rebuilds automatically when the cubit's theme changes.
class NuThemeScope extends StatelessWidget {
  final Widget child;

  const NuThemeScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final id = context.watch<NuThemeCubit>().state;
    return Theme(
      data: NuThemeRegistry.of(id).toThemeData(),
      child: child,
    );
  }
}
