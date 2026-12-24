import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

/// The app's strings for the current locale: `context.l10n.save`.
///
/// Every screen reads its text through this, so switching the language in
/// Settings (or in the phone's own settings) changes the whole interface.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
