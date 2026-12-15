import 'package:nucatch/design/widgets/nu_combo_burst.dart';
import 'package:nucatch/helpers/combo_words.dart';

/// Maps the app's milestone tier (`lib/helpers/combo_words.dart`) onto the
/// design catalog's own [NuComboBurstTier] — `lib/design/` never imports
/// helpers or BLoC types, so the Solo wired adapters translate here.
NuComboBurstTier nuComboBurstTierOf(ComboWordTier tier) {
  switch (tier) {
    case ComboWordTier.notBad:
      return NuComboBurstTier.notBad;
    case ComboWordTier.good:
      return NuComboBurstTier.good;
    case ComboWordTier.great:
      return NuComboBurstTier.great;
    case ComboWordTier.perfect:
      return NuComboBurstTier.perfect;
    case ComboWordTier.unreal:
      return NuComboBurstTier.unreal;
  }
}
