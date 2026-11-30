import 'package:flutter/widgets.dart';
import 'package:pokedex/app/l10n/generated/app_localizations.dart';

export 'package:pokedex/app/l10n/generated/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
