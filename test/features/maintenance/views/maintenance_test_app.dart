import 'package:car_maintenance/core/controllers/language_controller.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The localization delegates the maintenance widget tests use. They are the
/// material_ui and cupertino_ui ones: main.dart's list lacks them for Arabic
/// (reported to the leader).
const testLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

/// Pumps [home] (or [routes] from [initialRoute]) in a MaterialApp with
/// LanguageController and [providers] above it, in [language] and [theme],
/// on a screen [width] wide and [height] tall.
Future<void> pumpMaintenanceApp(
  WidgetTester tester, {
  Widget? home,
  List<SingleChildWidget> providers = const [],
  Map<String, WidgetBuilder> routes = const {},
  String? initialRoute,
  String language = 'en',
  ThemeData? theme,
  double width = 412,
  double height = 2400,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              LanguageController(prefs, deviceLanguageCode: language),
        ),
        ...providers,
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.dark,
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: testLocalizationsDelegates,
        home: home,
        routes: routes,
        initialRoute: initialRoute,
      ),
    ),
  );
}
