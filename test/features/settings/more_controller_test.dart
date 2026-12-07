import 'package:car_maintenance/core/controllers/language_controller.dart';
import 'package:car_maintenance/core/controllers/selected_car_controller.dart';
import 'package:car_maintenance/core/controllers/theme_controller.dart';
import 'package:car_maintenance/core/models/app_user.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/services/notification_permission.dart';
import 'package:car_maintenance/features/cars/car_form_validator.dart';
import 'package:car_maintenance/features/settings/controllers/more_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_auth_service.dart';
import '../../fakes/fake_car_repository.dart';
import '../../fakes/fake_notification_permission.dart';
import '../../fakes/fake_user_repository.dart';

void main() {
  late FakeAuthService auth;
  late FakeUserRepository users;
  late FakeCarRepository cars;
  late FakeNotificationPermission permission;
  late LanguageController language;
  late ThemeController theme;
  late SelectedCarController selected;
  late MoreController controller;

  Future<void> build({
    DevicePermission device = DevicePermission.granted,
    DevicePermission answer = DevicePermission.granted,
    bool enabled = true,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    auth = FakeAuthService(users: {'a@b.com': 'secret12'});
    users = FakeUserRepository(
      user: AppUser(
        id: 'u',
        name: 'Eyad',
        email: 'a@b.com',
        notificationsEnabled: enabled,
      ),
    );
    cars = FakeCarRepository(
      cars: [
        Car(
          id: 'c1',
          name: 'Corolla',
          currentOdometer: 52340,
          lastReadingDate: DateTime(2026, 12, 1),
          weeklyKm: 400,
          createdAt: DateTime(2026, 1, 1),
        ),
      ],
    );
    permission = FakeNotificationPermission(device: device, answer: answer);
    language = LanguageController(prefs, deviceLanguageCode: 'en');
    theme = ThemeController(prefs);
    selected = SelectedCarController(auth, (_) => cars, (_) => users);
    auth.emitAuthState('u');
    controller = MoreController(
      users: users,
      cars: cars,
      authService: auth,
      language: language,
      theme: theme,
      selectedCar: selected,
      permission: permission,
    );
    await pumpEventQueue();
  }

  tearDown(() {
    controller.dispose();
    selected.dispose();
    auth.close();
  });

  test('shows the profile', () async {
    await build();
    expect(controller.name, 'Eyad');
    expect(controller.email, 'a@b.com');
    expect(controller.notificationsOn, isTrue);
  });

  test('saves a new name, but not an empty one', () async {
    await build();
    expect(controller.saveName('  '), carErrorRequired);
    expect(controller.saveName(' Eyad Ashraf '), isNull);
    expect(users.user!.name, 'Eyad Ashraf');
  });

  test('language switches the app and is saved on the profile', () async {
    await build();
    await controller.setLanguage('ar');
    expect(language.languageCode, 'ar');
    expect(users.user!.language, 'ar');
  });

  test('appearance goes to ThemeController', () async {
    await build();
    await controller.setThemeMode(AppThemeMode.light);
    expect(theme.mode, AppThemeMode.light);
  });

  test('weekly km of the selected car', () async {
    await build();
    expect(controller.saveWeeklyKm('9000'), carErrorWeeklyKmRange);
    expect(controller.saveWeeklyKm('250'), isNull);
    expect(cars.cars.single.weeklyKm, 250);
    expect(controller.saveWeeklyKm(''), isNull);
    expect(cars.cars.single.weeklyKm, isNull);
  });

  test('turning notifications off saves it', () async {
    await build();
    expect(
      await controller.setNotifications(false),
      NotificationToggleResult.done,
    );
    expect(users.user!.notificationsEnabled, isFalse);
    expect(controller.notificationsOn, isFalse);
  });

  test('turning them on asks the phone the first time', () async {
    await build(device: DevicePermission.denied, enabled: false);
    expect(controller.notificationsOn, isFalse);
    expect(
      await controller.setNotifications(true),
      NotificationToggleResult.done,
    );
    expect(permission.requests, 1);
    expect(users.user!.notificationsEnabled, isTrue);
    expect(controller.notificationsOn, isTrue);
  });

  test('saying no in the prompt keeps them off', () async {
    await build(
      device: DevicePermission.denied,
      answer: DevicePermission.denied,
      enabled: false,
    );
    expect(
      await controller.setNotifications(true),
      NotificationToggleResult.denied,
    );
    expect(users.user!.notificationsEnabled, isFalse);
    expect(controller.notificationsOn, isFalse);
  });

  test('when the phone blocks them, offer the settings', () async {
    await build(device: DevicePermission.blocked);
    // On in the profile, but shown off while the phone blocks them.
    expect(controller.notificationsOn, isFalse);
    expect(
      await controller.setNotifications(true),
      NotificationToggleResult.needsSettings,
    );
    expect(permission.requests, 0);
    await controller.openNotificationSettings();
    expect(permission.settingsOpened, 1);

    // Back from the settings with notifications allowed.
    permission.device = DevicePermission.granted;
    await controller.refreshPermission();
    expect(controller.notificationsOn, isTrue);
  });

  test('logout signs out', () async {
    await build();
    expect(await controller.logout(), isTrue);
    expect(auth.calls, contains('signOut'));
  });
}
