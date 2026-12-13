import 'package:material_ui/material_ui.dart'
    show GlobalMaterialLocalizations, LocalizationsDelegate;

import '../../l10n/app_localizations.dart';

/// The app's strings plus the Material, Cupertino and widgets translations
/// from material_ui and cupertino_ui, for `MaterialApp.localizationsDelegates`.
///
/// Use this list, not `AppLocalizations.localizationsDelegates`: on Flutter
/// 3.50 `flutter gen-l10n` (which also runs on every build) writes that list
/// with the old flutter_localizations delegates, which material_ui widgets
/// do not see. In Arabic every text field, back button and dialog then
/// fails with "No MaterialLocalizations found".
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];
