import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:flutter/widgets.dart';

/// `context.l10n.tabHome` instead of `AppLocalizations.of(context).tabHome`.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  bool get isBangla => Localizations.localeOf(this).languageCode == 'bn';

  /// [number] in the digits of the app language.
  String digits(int number) => '$number'.withDigits(bangla: isBangla);
}
