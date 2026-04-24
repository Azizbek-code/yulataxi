import 'package:flutter/material.dart';
import 'package:yula/l10n/app_localizations.dart';
export 'package:yula/l10n/app_localizations.dart';

extension AppLocalizationsExt on BuildContext {
  L10n? get l10n => L10n.of(this);
}
