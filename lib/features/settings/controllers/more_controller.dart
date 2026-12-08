import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/controllers/theme_controller.dart';
import '../../../core/data/car_repository.dart';
import '../../../core/data/user_repository.dart';
import '../../../core/models/app_user.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/notification_permission.dart';
import '../../cars/car_form_validator.dart';

/// What happened when the user turned notifications on.
enum NotificationToggleResult {
  /// On (or turned off, when asked to).
  done,

  /// The user said no in the system prompt: they stay off.
  denied,

  /// The phone blocks them: offer to open the app's notification settings.
  needsSettings,
}

/// The More tab (Settings): profile name, language, appearance,
/// notifications, the selected car's weekly km, and logout.
///
/// Language and appearance live in the app-wide controllers; the language is
/// also saved on the profile (AppUser.language). Notifications are on only
/// when the profile says so AND the phone allows them.
class MoreController extends ChangeNotifier {
  MoreController({
    required this._users,
    required this._cars,
    required this._authService,
    required this._language,
    required this._theme,
    required this._selectedCar,
    required this._permission,
  }) {
    _userSubscription = _users.watchUser().listen((user) {
      _user = user;
      notifyListeners();
    });
    refreshPermission();
  }

  final UserRepository _users;
  final CarRepository _cars;
  final AuthService _authService;
  final LanguageController _language;
  final ThemeController _theme;
  final SelectedCarController _selectedCar;
  final NotificationPermission _permission;
  late final StreamSubscription<AppUser?> _userSubscription;

  AppUser? _user;
  DevicePermission _device = DevicePermission.granted;
  bool _disposed = false;

  String get name => _user?.name ?? '';
  String get email => _user?.email ?? '';

  /// What the phone allows right now.
  DevicePermission get devicePermission => _device;

  /// The switch: shown off while the phone blocks notifications.
  bool get notificationsOn =>
      (_user?.notificationsEnabled ?? true) &&
      _device == DevicePermission.granted;

  /// Reads the phone's permission again, for example when the app comes
  /// back from the phone's settings.
  Future<void> refreshPermission() async {
    final device = await _permission.status();
    if (_disposed || device == _device) return;
    _device = device;
    notifyListeners();
  }

  /// Turns reminders on or off. Turning them on asks the phone the first
  /// time; if the phone blocks them, returns
  /// [NotificationToggleResult.needsSettings].
  Future<NotificationToggleResult> setNotifications(bool on) async {
    if (!on) {
      _saveUser((user) => user.copyWith(notificationsEnabled: false));
      return NotificationToggleResult.done;
    }
    var device = await _permission.status();
    if (device == DevicePermission.denied) {
      device = await _permission.request();
    }
    _device = device;
    if (device == DevicePermission.granted) {
      _saveUser((user) => user.copyWith(notificationsEnabled: true));
      notifyListeners();
      return NotificationToggleResult.done;
    }
    notifyListeners();
    return device == DevicePermission.blocked
        ? NotificationToggleResult.needsSettings
        : NotificationToggleResult.denied;
  }

  Future<void> openNotificationSettings() => _permission.openSettings();

  /// The longest profile name.
  static const kMaxNameLength = 40;

  /// ARB key: the name is longer than [kMaxNameLength].
  static const errorNameTooLong = 'errorTooLong';

  /// Saves the profile name, 1 to [kMaxNameLength] characters. Returns the
  /// ARB key of an error, or null.
  String? saveName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return carErrorRequired;
    if (trimmed.runes.length > kMaxNameLength) return errorNameTooLong;
    _saveUser((user) => user.copyWith(name: trimmed));
    return null;
  }

  /// The account's sign-in email (Firebase's, so it is right even before
  /// the profile loads).
  String get accountEmail => _authService.currentEmail ?? email;

  /// Change password: Firebase emails the account a link to its page where
  /// the new password is set. Returns false if it could not be sent.
  Future<bool> sendPasswordChangeEmail() async {
    final address = accountEmail;
    if (address.isEmpty) return false;
    try {
      await _authService.sendPasswordReset(address);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Switches the app's language and saves it on the profile too.
  Future<void> setLanguage(String languageCode) async {
    await _language.setLanguage(languageCode);
    _saveUser((user) => user.copyWith(language: languageCode));
  }

  Future<void> setThemeMode(AppThemeMode mode) => _theme.setMode(mode);

  /// Saves the selected car's average km per week (empty clears it).
  /// Returns the ARB key of an error, or null.
  String? saveWeeklyKm(String text) {
    final car = _selectedCar.selectedCar;
    if (car == null) return null;
    final error = validateWeeklyKm(text);
    if (error != null) return error;
    final km = parseKm(text);
    _cars.updateCar(car.copyWith(weeklyKm: () => km));
    return null;
  }

  /// Signs out. Returns false if it failed.
  Future<bool> logout() async {
    try {
      await _authService.signOut();
      return true;
    } catch (_) {
      return false;
    }
  }

  void _saveUser(AppUser Function(AppUser user) change) {
    final user = _user;
    if (user == null) return;
    final next = change(user);
    _user = next;
    _users.saveUser(next);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _userSubscription.cancel();
    super.dispose();
  }
}
