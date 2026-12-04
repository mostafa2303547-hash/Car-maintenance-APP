import 'package:car_maintenance/core/controllers/language_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Each test starts with fresh in-memory preferences.
  Future<SharedPreferences> prefsWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  test('first launch follows the phone language', () async {
    final prefs = await prefsWith({});
    expect(
      LanguageController(prefs, deviceLanguageCode: 'ar').languageCode,
      'ar',
    );
    expect(
      LanguageController(prefs, deviceLanguageCode: 'en').languageCode,
      'en',
    );
    // Any language the app does not support falls back to English.
    expect(
      LanguageController(prefs, deviceLanguageCode: 'fr').languageCode,
      'en',
    );
  });

  test('a saved choice wins over the phone language', () async {
    final prefs = await prefsWith({'languageCode': 'ar'});
    final controller = LanguageController(prefs, deviceLanguageCode: 'en');
    expect(controller.languageCode, 'ar');
    expect(controller.locale, const Locale('ar'));
    expect(controller.isArabic, isTrue);
  });

  test('setLanguage switches at once and notifies listeners', () async {
    final prefs = await prefsWith({});
    final controller = LanguageController(prefs, deviceLanguageCode: 'en');
    var notified = 0;
    controller.addListener(() => notified++);

    final saving = controller.setLanguage('ar');
    // Already switched before the save finishes.
    expect(controller.languageCode, 'ar');
    expect(notified, 1);
    await saving;

    // Choosing the current language again changes nothing.
    await controller.setLanguage('ar');
    expect(notified, 1);
  });

  test('the choice is remembered after a restart', () async {
    final prefs = await prefsWith({});
    await LanguageController(prefs, deviceLanguageCode: 'en')
        .setLanguage('ar');

    // A new controller with the same storage acts like reopening the app.
    final afterRestart = LanguageController(prefs, deviceLanguageCode: 'en');
    expect(afterRestart.languageCode, 'ar');
  });

  test('toggle switches between English and Arabic', () async {
    final prefs = await prefsWith({});
    final controller = LanguageController(prefs, deviceLanguageCode: 'en');
    await controller.toggle();
    expect(controller.languageCode, 'ar');
    await controller.toggle();
    expect(controller.languageCode, 'en');
  });

  test('rejects a language the app does not support', () async {
    final prefs = await prefsWith({});
    final controller = LanguageController(prefs, deviceLanguageCode: 'en');
    expect(() => controller.setLanguage('fr'), throwsArgumentError);
    expect(controller.languageCode, 'en');
  });
}
