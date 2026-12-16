import "../l10n/app_localizations.dart";

/// Turns a Firebase error code into a translated message.
String authErrorText(AppLocalizations t, String? code) {
  switch (code) {
    case null:
      return t.genericError;
    case "invalid-email":
      return t.authInvalidEmail;
    case "user-not-found":
    case "wrong-password":
    case "invalid-credential":
      return t.authWrongCredentials;
    case "email-already-in-use":
      return t.authEmailInUse;
    case "weak-password":
      return t.authWeakPassword;
    case "network-request-failed":
      return t.authNetwork;
    case "popup-closed-by-user":
    case "cancelled-popup-request":
    case "canceled":
      return t.authCancelled;
    case "too-many-requests":
      return t.authTooMany;
    default:
      return t.authUnknown;
  }
}