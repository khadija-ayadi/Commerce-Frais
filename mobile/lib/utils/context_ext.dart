import "package:flutter/material.dart";
import "../l10n/app_localizations.dart";

extension ContextX on BuildContext {
  AppLocalizations get t => AppLocalizations.of(this);
  ColorScheme get cs => Theme.of(this).colorScheme;
  Color get muted => cs.onSurface.withValues(alpha: 0.6);
}