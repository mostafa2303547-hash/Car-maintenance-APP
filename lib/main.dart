import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/controllers/language_controller.dart';
import 'core/controllers/theme_controller.dart';
import 'core/routes/app_routes.dart';
import 'core/services/notification_service.dart';
import 'core/services/reminder_scheduler.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
  await initializeDateFormatting();
  final deviceLanguageCode =
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final languageController = LanguageController(
    prefs,
    deviceLanguageCode: deviceLanguageCode,
  );
  final notificationService = NotificationService.instance;
  final reminderScheduler = ReminderScheduler(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    notifications: notificationService,
    languageController: languageController,
  );
  await reminderScheduler.start();

  runApp(
    MultiProvider(
      providers: [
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
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageController>();
    final themeMode = switch (context.watch<ThemeController>().mode) {
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.system => ThemeMode.system,
    };
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      // Open the temporary odometer test screen only in debug builds.
      // Release builds continue to open the normal app home.
	initialRoute: AppRoutes.main,
      routes: AppRoutes.routes,
    );
  }
}
