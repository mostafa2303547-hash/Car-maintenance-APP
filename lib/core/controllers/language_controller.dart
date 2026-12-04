import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide language: English or Arabic. Provided above MaterialApp in
/// main.dart, which uses [locale]; Arabic is laid out right to left.
///
/// The choice is saved on the phone with shared_preferences. Until the user
/// picks one, the phone's language is used (Arabic phone: Arabic, any other
/// language: English).
class LanguageController extends ChangeNotifier {
  LanguageController(this._prefs, {required String deviceLanguageCode})
      : _languageCode = _initialLanguage(_prefs, deviceLanguageCode);

  static const supportedLanguageCodes = ['en', 'ar'];
  static const _prefsKey = 'languageCode';

  final SharedPreferences _prefs;
  String _languageCode;

  /// 'en' or 'ar'. Pass it to the formatters in core/utils.
  String get languageCode => _languageCode;
  Locale get locale => Locale(_languageCode);
  bool get isArabic => _languageCode == 'ar';

  /// Switches the app at once, then saves the choice.
  /// Throws [ArgumentError] for a language the app does not support.
  Future<void> setLanguage(String languageCode) async {
    if (!supportedLanguageCodes.contains(languageCode)) {
      throw ArgumentError.value(languageCode, 'languageCode');
    }
    if (languageCode == _languageCode) return;
    _languageCode = languageCode;
    notifyListeners();
    await _prefs.setString(_prefsKey, languageCode);
  }

  /// English to Arabic and back.
  Future<void> toggle() => setLanguage(isArabic ? 'en' : 'ar');

  static String _initialLanguage(
    SharedPreferences prefs,
    String deviceLanguageCode,
  ) {
    final saved = prefs.getString(_prefsKey);
    if (saved != null && supportedLanguageCodes.contains(saved)) return saved;
    return deviceLanguageCode == 'ar' ? 'ar' : 'en';
  }
}
