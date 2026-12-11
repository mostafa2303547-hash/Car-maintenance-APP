import 'package:car_maintenance/core/utils/app_localizations_delegates.dart';
import 'package:car_maintenance/core/controllers/auth_controller.dart';
import 'package:car_maintenance/core/controllers/language_controller.dart';
import 'package:car_maintenance/core/controllers/selected_car_controller.dart';
import 'package:car_maintenance/core/controllers/theme_controller.dart';
import 'package:car_maintenance/core/data/repositories.dart';
import 'package:car_maintenance/core/models/app_user.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/services/auth_service.dart';
import 'package:car_maintenance/core/services/notification_permission.dart';
import 'package:car_maintenance/core/theme/app_scroll_behavior.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/features/home/controllers/reminder_source.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_auth_service.dart';
import '../fakes/fake_notification_permission.dart';
import '../fakes/fake_repositories.dart';

/// A car for widget tests.
Car testCar(String id, {String? name, int km = 52340, int? weeklyKm = 400}) =>
    Car(
      id: id,
      name: name ?? 'Car $id',
      currentOdometer: km,
      lastReadingDate: DateTime(2026, 12, 7),
      weeklyKm: weeklyKm,
      createdAt: DateTime(2026, 1, 1),
    );

/// The fakes and app-wide controllers behind a pumped screen.
class TestApp {
  TestApp(this.auth, this.repositories, this.prefs);

  final FakeAuthService auth;
  final FakeRepositories repositories;
  final SharedPreferences prefs;
}

/// Pumps the app's routes on a small phone, signed in as `uid-a@b.com` with
/// [cars] and their [parts] and custom [categories] (each with its car id),
/// starting at [initialRoute] with [arguments]. Home's reminders come from
/// the real ReminderCalculator over those parts unless [reminders] is set.
Future<TestApp> pumpApp(
  WidgetTester tester, {
  required String initialRoute,
  Object? arguments,
  String language = 'en',
  TargetPlatform platform = TargetPlatform.android,
  ThemeData? theme,
  List<Car> cars = const [],
  double textScale = 1,
  Size size = const Size(360, 690),
  List<SingleChildWidget> providers = const [],
  Map<String, Object> prefsValues = const {},
  FakeNotificationPermission? notificationPermission,
  ReminderSource? reminders,
  List<(String, Part)> parts = const [],
  List<(String, Category)> categories = const [],
  Map<String, WidgetBuilder> extraRoutes = const {},
}) async {
  final routes = {...AppRoutes.routes, ...extraRoutes};
  final permission = notificationPermission ?? FakeNotificationPermission();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  final auth = FakeAuthService(users: {'a@b.com': 'secret12'});
  addTearDown(auth.close);
  final repositories = FakeRepositories();
  repositories.cars.cars.addAll(cars);
  for (final (carId, part) in parts) {
    repositories.maintenance.seed(carId, parts: [part]);
  }
  for (final (carId, category) in categories) {
    repositories.maintenance.seed(carId, categories: [category]);
  }
  const uid = 'uid-a@b.com';
  repositories.users.user = AppUser(
    id: uid,
    name: 'Eyad',
    email: 'a@b.com',
    language: language,
  );
  await auth.signIn(email: 'a@b.com', password: 'secret12');

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AuthService>.value(value: auth),
        Provider<Repositories>.value(value: repositories),
        Provider<NotificationPermission>.value(value: permission),
        Provider<ReminderSource>.value(
          value: reminders ?? CalculatorReminderSource(repositories),
        ),
        ChangeNotifierProvider(create: (_) => AuthController(auth)),
        ChangeNotifierProvider(
          create: (_) =>
              SelectedCarController(auth, repositories.car, repositories.user),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              LanguageController(prefs, deviceLanguageCode: language),
        ),
        ChangeNotifierProvider(create: (_) => ThemeController(prefs)),
        ...providers,
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          locale: context.watch<LanguageController>().locale,
          theme: (theme ?? AppTheme.dark).copyWith(platform: platform),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          scrollBehavior: const AppScrollBehavior(),
          routes: routes,
          onGenerateInitialRoutes: (_) => [
            MaterialPageRoute(
              settings: RouteSettings(name: initialRoute, arguments: arguments),
              builder: routes[initialRoute]!,
            ),
          ],
        ),
      ),
    ),
  );
  auth.emitAuthState(uid);
  await tester.pumpAndSettle();
  return TestApp(auth, repositories, prefs);
}
