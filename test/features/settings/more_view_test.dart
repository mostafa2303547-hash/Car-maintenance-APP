import 'package:car_maintenance/core/controllers/theme_controller.dart';
import 'package:car_maintenance/core/services/notification_permission.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/core/widgets/brand_wordmark.dart';
import 'package:car_maintenance/features/settings/views/more_view.dart';
import 'package:car_maintenance/features/settings/widgets/about_content.dart';
import 'package:material_ui/material_ui.dart';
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

  /// Scrolls the Settings list until [text] is on screen.
  Future<void> reveal(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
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
        await reveal(tester, language == 'en' ? 'Log out' : 'تسجيل الخروج');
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
    await reveal(tester, 'Appearance');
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
    await reveal(tester, 'Log out');
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(app.auth.calls, contains('signOut'));
    expect(find.text('Welcome back'), findsOneWidget);
  });

  /// The asset of every app icon image on screen.
  List<String> appIconAssets(WidgetTester tester) => [
    for (final w in tester.widgetList<Image>(
      find.descendant(
        of: find.byType(BrandAppIcon),
        matching: find.byType(Image),
      ),
    ))
      (w.image as AssetImage).assetName,
  ];

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';
      testWidgets('About in $language $mode: new icon, lockup and tagline', (
        tester,
      ) async {
        await pumpMore(
          tester,
          language: language,
          theme: dark ? AppTheme.dark : AppTheme.light,
        );
        final brightness = dark ? Brightness.dark : Brightness.light;
        final icon = BrandAssets.appIcon(brightness);
        final about = language == 'ar' ? 'عن عدّاد' : 'About 3addad';
        await reveal(tester, about);
        // The row uses the new app icon for this theme.
        expect(appIconAssets(tester), [icon]);

        await tester.tap(find.text(about));
        await tester.pumpAndSettle();
        // The dialog: the same icon, larger, then the lockup for the
        // language, the tagline and the version.
        expect(appIconAssets(tester), [icon, icon]);
        final big = tester.getSize(
          find
              .descendant(
                of: find.byType(BrandAppIcon).last,
                matching: find.byType(Image),
              )
              .first,
        );
        expect(big, const Size(kAboutIconSize, kAboutIconSize));
        expect(find.byType(BrandWordmark), findsOneWidget);
        final letters = tester
            .widgetList<Image>(
              find.descendant(
                of: find.byType(BrandWordmark),
                matching: find.byType(Image),
              ),
            )
            .map((w) => (w.image as AssetImage).assetName);
        expect(
          letters,
          containsAll([
            BrandAssets.letters(brightness, arabic: language == 'ar'),
            BrandAssets.mark(brightness),
          ]),
        );
        expect(
          find.text(
            language == 'ar'
                ? 'عدّاد. كل كيلومتر محسوب.'
                : 'Every kilometre, counted.',
          ),
          findsOneWidget,
        );
        expect(
          find.text(language == 'ar' ? 'الإصدار 1.0.0' : 'Version 1.0.0'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('shows the email and a name longer than 40 is refused', (
    tester,
  ) async {
    final app = await pumpMore(tester);
    expect(find.text('a@b.com'), findsWidgets);
    await tester.tap(find.text('Eyad'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'x' * 41);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Use at most 40 characters.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'x' * 40);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(app.repositories.users.user!.name, 'x' * 40);
  });

  testWidgets('change password emails the link to the account address', (
    tester,
  ) async {
    final app = await pumpMore(tester);
    await reveal(tester, 'Change password');
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    expect(
      find.text("We'll send a link to a@b.com. Open it to set a new password."),
      findsOneWidget,
    );
    await tester.tap(find.text('Send link'));
    await tester.pumpAndSettle();
    expect(app.auth.resetEmails, ['a@b.com']);
    expect(
      find.text('Link sent to a@b.com. Check your email.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  for (final language in ['en', 'ar']) {
    testWidgets(
      'delete account needs the phrase and the password ($language)',
      (tester) async {
        final app = await pumpMore(tester, language: language);
        final en = language == 'en';
        await reveal(tester, en ? 'Delete account' : 'حذف الحساب');
        await tester.tap(find.text(en ? 'Delete account' : 'حذف الحساب'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final fields = find.byType(TextField);
        final button = find.text(en ? 'Delete my account' : 'حذف حسابي');

        // Wrong phrase: nothing happens.
        await tester.enterText(fields.at(0), 'delete');
        await tester.enterText(fields.at(1), 'secret12');
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(
          find.text(
            en
                ? 'Type the phrase exactly as shown.'
                : 'اكتب العبارة كما هي تمامًا.',
          ),
          findsOneWidget,
        );
        expect(app.auth.calls, isNot(contains('reauthenticate')));

        // The phrase and the password: the account goes, then Login.
        await tester.enterText(
          fields.at(0),
          en ? 'delete my account' : 'احذف حسابي',
        );
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(
          app.auth.calls,
          containsAllInOrder(['reauthenticate', 'deleteLogin']),
        );
        expect(app.repositories.users.deletedAccountData, isTrue);
        expect(
          find.text(en ? 'Welcome back' : 'مرحبًا بعودتك'),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      },
    );
  }
}
