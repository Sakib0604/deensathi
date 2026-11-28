import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// `context.l10n.tabHome` instead of `AppLocalizations.of(context).tabHome`.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  bool get isBangla => Localizations.localeOf(this).languageCode == 'bn';
}
