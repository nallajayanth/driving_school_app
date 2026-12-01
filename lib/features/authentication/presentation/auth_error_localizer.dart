import '../../../l10n/app_localizations.dart';
import '../domain/auth_failure.dart';

/// Maps [AuthFailure] instances to localized user-facing error strings.
String localizeAuthError(AppLocalizations l10n, Object error) {
  if (error is InvalidCredentialsFailure) {
    return l10n.authErrInvalidCredentials;
  }
  if (error is EmailAlreadyInUseFailure) {
    return l10n.authErrEmailInUse;
  }
  if (error is WeakPasswordFailure) {
    return l10n.authErrWeakPassword;
  }
  if (error is UserDisabledFailure) {
    return l10n.authErrUserDisabled;
  }
  if (error is NetworkFailure) {
    return l10n.authErrNetwork;
  }
  if (error is GoogleSignInCancelledFailure) {
    return l10n.authErrGoogleCancelled;
  }
  if (error is GoogleSignInConfigFailure) {
    return l10n.authErrGoogleConfig;
  }
  if (error is ServerFailure) {
    return l10n.authErrGeneric;
  }
  return error.toString();
}
