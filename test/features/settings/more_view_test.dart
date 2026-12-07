import 'package:car_maintenance/core/controllers/theme_controller.dart';
import 'package:car_maintenance/core/services/notification_permission.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/core/widgets/brand_wordmark.dart';
import 'package:car_maintenance/features/settings/views/more_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_permission.dart';
import '../../helpers/pump_app.dart';

void main() {
  /// More on its own route, as in the More tab.
  Future<TestApp> pumpMore(
    WidgetTester tester, {
    String language = 'en',
    TargetPlatform platform = TargetPlatform.android,
    ThemeData? theme,
    FakeNotificationPermission? permission,
    double textScale = 1,
  }) {
    return pumpApp(
      tester,
      initialRoute: '/more',
      extraRoutes: {'/more': (_) => const MoreView()},
      language: language,
      platform: platform,
      theme: theme,
      textScale: textScale,
      notificationPermission: permission,
      cars: [
        testCar('c1', name: 'Corolla'),
        testCar('c2', name: 'Elantra'),
      ],
    );
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final language in ['en', 'ar']) {
      testWidgets('More renders on ${platform.name} in $language', (
        tester,
      ) async {
        await pumpMore(
          tester,
          language: language,
          platform: platform,
          theme: language == 'ar' ? AppTheme.light : null,
        );
        expect(
          find.text(language == 'en' ? 'Settings' : 'الإعدادات'),
          findsWidgets,
        );
        expect(find.text('Eyad'), findsOneWidget);
        expect(
          find.text(language == 'en' ? 'Log out' : 'تسجيل الخروج'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('More fits at 200% text', (tester) async {
    await pumpMore(tester, language: 'ar', textScale: 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('changing the name', (tester) async {
    final app = await pumpMore(tester);
    await tester.tap(find.text('Eyad'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Eyad Ashraf');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(app.repositories.users.user!.name, 'Eyad Ashraf');
    expect(find.text('Eyad Ashraf'), findsOneWidget);
  });

  testWidgets('weekly km of the selected car', (tester) async {
    final app = await pumpMore(tester);
    expect(find.text('400 km'), findsOneWidget);
    await tester.tap(find.text('Km per week'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '250');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(app.repositories.cars.cars.first.weeklyKm, 250);
    expect(find.text('250 km'), findsOneWidget);
  });

  testWidgets('language switches the app to Arabic', (tester) async {
    final app = await pumpMore(tester);
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية').last);
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsWidgets);
    expect(app.repositories.users.user!.language, 'ar');
  });

  testWidgets('appearance switches to light', (tester) async {
    await pumpMore(tester);
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(MoreView));
    expect(context.read<ThemeController>().mode, AppThemeMode.light);
  });

  testWidgets('blocked notifications offer the phone settings', (tester) async {
    final permission = FakeNotificationPermission(
      device: DevicePermission.blocked,
    );
    await pumpMore(tester, permission: permission);
    expect(find.text("Off in your phone's settings"), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Notifications are off'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(permission.settingsOpened, 1);
  });

  testWidgets('log out goes to Login', (tester) async {
    final app = await pumpMore(tester);
    await tester.ensureVisible(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(app.auth.calls, contains('signOut'));
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('About shows the 3addad app icon in the row and the dialog', (
    tester,
  ) async {
    await pumpMore(tester);
    bool isAppIcon(Widget w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == BrandAssets.appIcon;
    await tester.scrollUntilVisible(find.text('Log out'), 200);
    await tester.pumpAndSettle();
    expect(find.byWidgetPredicate(isAppIcon), findsOneWidget);
    await tester.tap(find.text('About 3addad'));
    await tester.pumpAndSettle();
    expect(find.byWidgetPredicate(isAppIcon), findsNWidgets(2));
  });
}
