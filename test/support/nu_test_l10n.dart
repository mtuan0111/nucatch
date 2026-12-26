import 'package:flutter/widgets.dart';
import 'package:nucatch/localization/app_localizations.dart';

/// The delegates a bare design-test harness (no `MaterialApp`) needs so Nu
/// widgets can resolve their localized screen-reader labels
/// (`AppLocalizations.of(context)!` in `NuKeypad`, `NuNumberRing`, `NuHud`,
/// `NuStars`, ...). Both load synchronously, so the first `pumpWidget`
/// already builds the child.
const nuTestL10nDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  DefaultWidgetsLocalizations.delegate,
];

/// Wraps [child] in a [Localizations] scope for [locale] (English by
/// default) — no visual change, it only makes `AppLocalizations` available.
Widget withNuL10n(Widget child, {Locale locale = const Locale('en')}) =>
    Localizations(
      locale: locale,
      delegates: nuTestL10nDelegates,
      child: child,
    );
