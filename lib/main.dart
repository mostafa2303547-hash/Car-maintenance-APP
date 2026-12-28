import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/controllers/auth_controller.dart';
import 'core/controllers/language_controller.dart';
import 'core/controllers/selected_car_controller.dart';
import 'core/controllers/theme_controller.dart';
import 'core/data/car_local_store.dart';
import 'core/data/repositories.dart';
import 'core/routes/app_routes.dart';
import 'core/services/auth_service.dart';
import 'core/services/notification_permission.dart';
import 'core/services/notification_service.dart';
import 'core/services/reminder_scheduler.dart';
import 'core/theme/app_scroll_behavior.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_localizations_delegates.dart';
import 'core/widgets/adaptive/app_toast.dart';
import 'core/widgets/brand_wordmark.dart';
import 'features/home/controllers/reminder_source.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Decoded while Firebase starts, for the intro's first frame.
  final brandImages = precacheBrandImages();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Offline mode: keep a copy of the user's data on the phone so the app
  // works without internet and syncs later. Must be set before any read or
  // write.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  // Loaded before the first frame so the app opens in the saved language
  // and appearance.
  final prefs = await SharedPreferences.getInstance();
  // One for the app: the screens and the reminders share the phone's cars.
  final localCars = CarLocalStore(prefs);
  await initializeDateFormatting();
  final deviceLanguageCode =
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final languageController = LanguageController(
    prefs,
    deviceLanguageCode: deviceLanguageCode,
  );
  // One AuthService for the scheduler and the screens: the only code that
  // talks to Firebase Auth.
  final authService = AuthService(FirebaseAuth.instance);
  final notificationService = NotificationService.instance;
  final reminderScheduler = ReminderScheduler(
    auth: authService,
    firestore: FirebaseFirestore.instance,
    localCars: localCars,
    notifications: notificationService,
    permission: const NotificationPermission(),
    languageController: languageController,
    prefs: prefs,
  );
  await reminderScheduler.start();
  // Back on the screen (after the Allow prompt or the phone's settings):
  // late reminders held back while notifications were not allowed show now.
  AppLifecycleListener(onResume: reminderScheduler.refresh);
  await brandImages;

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: authService),
        Provider(
          create: (_) => Repositories(FirebaseFirestore.instance, localCars),
        ),
        Provider(create: (_) => const NotificationPermission()),
        Provider<ReminderSource>(
          create: (context) =>
              CalculatorReminderSource(context.read<Repositories>()),
        ),
        ChangeNotifierProvider(
          create: (context) => AuthController(context.read<AuthService>()),
        ),
        ChangeNotifierProvider(
          create: (context) {
            final repositories = context.read<Repositories>();
            return SelectedCarController(
              context.read<AuthService>(),
              repositories.car,
              repositories.user,
            );
          },
        ),
        ChangeNotifierProvider<LanguageController>.value(
          value: languageController,
        ),
        ChangeNotifierProvider(create: (_) => ThemeController(prefs)),
        Provider<ReminderScheduler>.value(value: reminderScheduler),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.initialRoute = AppRoutes.splash});

  /// The splash in the app; tests can start on another screen.
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageController>();
    final themeMode = switch (context.watch<ThemeController>().mode) {
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.system => ThemeMode.system,
    };
    return MaterialApp(
      // Toasts go through these, never through a screen that may be closing.
      navigatorKey: appNavigatorKey,
      scaffoldMessengerKey: appScaffoldMessengerKey,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      // No Material 3 stretch when a list is pulled past its end on Android.
      scrollBehavior: const AppScrollBehavior(),
      initialRoute: initialRoute,
      // Only the initial route. By default a name like '/splash' also pushes
      // '/' (the main shell) under it, which left a second main screen
      // behind once the splash replaced itself.
      onGenerateInitialRoutes: (name) => [
        MaterialPageRoute<void>(
          settings: RouteSettings(name: name),
          builder:
              AppRoutes.routes[name] ?? AppRoutes.routes[AppRoutes.splash]!,
        ),
      ],
      routes: AppRoutes.routes,
    );
  }
}
