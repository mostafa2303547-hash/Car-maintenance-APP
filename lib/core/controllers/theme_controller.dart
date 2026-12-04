import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Appearance setting in More: dark, light, or follow the phone.
/// Same names as Flutter's ThemeMode; kept separate so this controller does
/// not import Material.
enum AppThemeMode { dark, light, system }

/// App-wide appearance. Provided above MaterialApp in main.dart, which maps
/// [mode] to its themeMode.
///
/// The choice is saved on the phone with shared_preferences (not Firestore).
/// Dark is the default: it is the app's main theme.
class ThemeController extends ChangeNotifier {
  ThemeController(this._prefs) : _mode = _initialMode(_prefs);

  static const _prefsKey = 'themeMode';

  final SharedPreferences _prefs;
  AppThemeMode _mode;

  AppThemeMode get mode => _mode;

  /// Switches the app at once, then saves the choice.
  Future<void> setMode(AppThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await _prefs.setString(_prefsKey, mode.name);
  }

  static AppThemeMode _initialMode(SharedPreferences prefs) {
    final saved = prefs.getString(_prefsKey);
    return AppThemeMode.values.asNameMap()[saved] ?? AppThemeMode.dark;
  }
}
