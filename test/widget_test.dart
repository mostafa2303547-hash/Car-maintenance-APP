import 'package:car_maintenance/core/utils/app_localizations_delegates.dart';
import 'package:car_maintenance/core/controllers/language_controller.dart';
import 'package:car_maintenance/core/controllers/selected_car_controller.dart';
import 'package:car_maintenance/core/controllers/theme_controller.dart';
import 'package:car_maintenance/core/data/repositories.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/routes/main_shell.dart';
import 'package:car_maintenance/core/services/auth_service.dart';
import 'package:car_maintenance/core/services/notification_permission.dart';
import 'package:car_maintenance/core/theme/app_scroll_behavior.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/core/widgets/category_icon.dart';
import 'package:car_maintenance/features/home/controllers/reminder_source.dart';
import 'package:car_maintenance/features/repairs/views/repairs_list_view.dart';
import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/part_status.dart';
import 'package:car_maintenance/core/widgets/status_chip.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:car_maintenance/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/fake_auth_service.dart';
import 'fakes/fake_notification_permission.dart';
import 'fakes/fake_reminder_source.dart';
import 'fakes/fake_repositories.dart';

void main() {
  /// The services and car controller the tabs read, backed by fakes and
  /// signed in, as the app is when it shows the tabs.
  Future<List<SingleChildWidget>> signedInProviders() async {
    final auth = FakeAuthService(users: {'a@b.com': 'secret12'});
    await auth.signIn(email: 'a@b.com', password: 'secret12');
    final repositories = FakeRepositories();
    return [
      Provider<AuthService>.value(value: auth),
      Provider<Repositories>.value(value: repositories),
      Provider<NotificationPermission>.value(
        value: FakeNotificationPermission(),
      ),
      Provider<ReminderSource>.value(value: FakeReminderSource()),
      ChangeNotifierProvider(
        create: (_) =>
            SelectedCarController(auth, repositories.car, repositories.user),
      ),
    ];
  }

  Future<SharedPreferences> freshPrefs() async {
    SharedPreferences.setMockInitialValues({});
    return SharedPreferences.getInstance();
  }

  /// The whole app, as main.dart starts it (without Firebase).
  Future<void> pumpApp(WidgetTester tester) async {
    final prefs = await freshPrefs();
    final providers = await signedInProviders();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => LanguageController(prefs, deviceLanguageCode: 'en'),
          ),
          ChangeNotifierProvider(create: (_) => ThemeController(prefs)),
          ...providers,
        ],
        child: const MyApp(initialRoute: AppRoutes.main),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// [screen] in English, forced right to left.
  Future<void> pumpRtl(WidgetTester tester, Widget screen) async {
    final prefs = await freshPrefs();
    final providers = await signedInProviders();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => LanguageController(prefs, deviceLanguageCode: 'en'),
          ),
          ChangeNotifierProvider(create: (_) => ThemeController(prefs)),
          ...providers,
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Directionality(textDirection: TextDirection.rtl, child: screen),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double x(WidgetTester tester, Finder finder) =>
      tester.getCenter(finder.first).dx;

  testWidgets('opens on the 4-tab bottom bar, in dark', (tester) async {
    await pumpApp(tester);

    for (final label in ['Home', 'Maintenance', 'Services', 'More']) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
    expect(
      Theme.of(tester.element(find.byType(MainShell))).brightness,
      Brightness.dark,
    );
    expect(find.text('Add your first car'), findsOneWidget);
  });

  testWidgets('starts on the initial route alone, with nothing under it', (
    tester,
  ) async {
    // A route name like '/login' must not also push '/' (the main shell)
    // under it: after the splash replaced itself, that left two main
    // screens, so Back on Home showed Home again.
    final prefs = await freshPrefs();
    final providers = await signedInProviders();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => LanguageController(prefs, deviceLanguageCode: 'en'),
          ),
          ChangeNotifierProvider(create: (_) => ThemeController(prefs)),
          ...providers,
        ],
        child: const MyApp(initialRoute: AppRoutes.login),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MainShell, skipOffstage: false), findsNothing);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    expect(navigator.canPop(), isFalse);
  });

  testWidgets('the app turns off the Android stretch on every screen', (
    tester,
  ) async {
    await pumpApp(tester);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.scrollBehavior, isA<AppScrollBehavior>());
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    expect(find.byType(GlowingOverscrollIndicator), findsNothing);
  });

  testWidgets('Services shows the Repairs and Shops tabs', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(Tab, 'Repairs'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Shops'), findsOneWidget);
    // Repairs belong to a car: with no car yet, the Repairs tab asks for one
    // (task 5.3). Shops belong to the user, so they need no car.
    expect(
      find.descendant(
        of: find.byType(RepairsListView),
        matching: find.text('Add your first car'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Shops'));
    await tester.pumpAndSettle();
    expect(find.text('No shops yet'), findsOneWidget);
  });

  testWidgets('the bottom bar mirrors right to left', (tester) async {
    await pumpRtl(tester, const MainShell());
    final home = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Home'),
    );
    final more = find.text('More');
    // Home is the first tab, so it moves to the right edge.
    expect(x(tester, home), greaterThan(x(tester, more)));
  });

  testWidgets('shared widgets mirror right to left', (tester) async {
    await pumpRtl(
      tester,
      const Scaffold(
        body: Column(
          children: [
            StatusChip(status: PartStatus.notYetDue),
            ListTile(
              leading: CategoryIcon(BuiltInCategories.oilFilter),
              title: Text('Oil & Filter'),
            ),
          ],
        ),
      ),
    );

    // The chip's icon is at its start, which is now the right.
    expect(
      x(tester, find.byIcon(Icons.check_circle_rounded)),
      greaterThan(x(tester, find.text('Not yet due'))),
    );
    // The category tile is at the start of its row.
    expect(
      x(tester, find.byType(CategoryIcon)),
      greaterThan(x(tester, find.text('Oil & Filter'))),
    );
  });
}
