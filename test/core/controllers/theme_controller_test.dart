import 'package:car_maintenance/core/controllers/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Each test starts with fresh in-memory preferences.
  Future<SharedPreferences> prefsWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  test('dark is the default', () async {
    final prefs = await prefsWith({});
    expect(ThemeController(prefs).mode, AppThemeMode.dark);
  });

  test('a saved choice is used', () async {
    final prefs = await prefsWith({'themeMode': 'light'});
    expect(ThemeController(prefs).mode, AppThemeMode.light);
  });

  test('an unknown saved value falls back to dark', () async {
    final prefs = await prefsWith({'themeMode': 'sepia'});
    expect(ThemeController(prefs).mode, AppThemeMode.dark);
  });

  test('setMode switches at once and notifies listeners', () async {
    final prefs = await prefsWith({});
    final controller = ThemeController(prefs);
    var notified = 0;
    controller.addListener(() => notified++);

    final saving = controller.setMode(AppThemeMode.system);
    // Already switched before the save finishes.
    expect(controller.mode, AppThemeMode.system);
    expect(notified, 1);
    await saving;

    // Choosing the current mode again changes nothing.
    await controller.setMode(AppThemeMode.system);
    expect(notified, 1);
  });

  test('the choice is remembered after a restart', () async {
    final prefs = await prefsWith({});
    await ThemeController(prefs).setMode(AppThemeMode.light);

    // A new controller with the same storage acts like reopening the app.
    expect(ThemeController(prefs).mode, AppThemeMode.light);
  });
}
