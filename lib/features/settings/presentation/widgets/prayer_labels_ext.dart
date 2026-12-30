import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';

extension MethodLabel on CalculationMethodType {
  String label(AppLocalizations l10n) => switch (this) {
    CalculationMethodType.karachi => l10n.methodKarachi,
    CalculationMethodType.muslimWorldLeague => l10n.methodMwl,
    CalculationMethodType.ummAlQura => l10n.methodUmmAlQura,
    CalculationMethodType.isna => l10n.methodIsna,
  };

  /// For one-line summaries (the Karachi name is long).
  String shortLabel(AppLocalizations l10n) => switch (this) {
    CalculationMethodType.karachi => l10n.methodKarachiShort,
    _ => label(l10n),
  };

  String hint(AppLocalizations l10n) => switch (this) {
    CalculationMethodType.karachi => l10n.methodKarachiHint,
    CalculationMethodType.muslimWorldLeague => l10n.methodMwlHint,
    CalculationMethodType.ummAlQura => l10n.methodUmmAlQuraHint,
    CalculationMethodType.isna => l10n.methodIsnaHint,
  };
}

extension MadhabLabel on AsrMadhab {
  String label(AppLocalizations l10n) => switch (this) {
    AsrMadhab.hanafi => l10n.madhabHanafi,
    AsrMadhab.shafi => l10n.madhabShafi,
  };
}
