import 'package:flutter/widgets.dart';
import 'app_localizations.dart';
export 'app_localizations.dart';

/// Convenient extension providing type-safe localized strings from any [BuildContext].
///
/// Falls back cleanly to English if a standalone widget test wraps a screen in
/// a bare `MaterialApp` without `AppLocalizations.localizationsDelegates`.
extension L10nBuildContextX on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}
