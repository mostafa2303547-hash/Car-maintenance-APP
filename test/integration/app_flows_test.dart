// End-to-end flows for this round of fixes, across the three modules:
// Eyad's verify email countdown, car form (km per week optional), Home and
// More; Pola's odometer scan reached from the Home scan button; Sherif's
// Maintenance tab and reminders. Real routes, views, controllers and
// calculator over in-memory fakes (no Firebase, no camera). They run with
// `flutter test` and, on a phone or emulator, from integration_test/.
import 'package:car_maintenance/core/controllers/theme_controller.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/routes/main_shell.dart';
import 'package:car_maintenance/features/maintenance/views/maintenance_view.dart';
import 'package:car_maintenance/features/scan/views/confirm_reading_view.dart';
import 'package:car_maintenance/features/scan/views/scan_view.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_odometer_scanner.dart';
import '../helpers/pump_app.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _ar = lookupAppLocalizations(const Locale('ar'));

void main() {
  group('verify email', () {
    testWidgets('resend sends once, then counts down and blocks taps', (
      tester,
    ) async {
      final app = await pumpApp(tester, initialRoute: AppRoutes.verifyEmail);
      // No email was sent in this app run, so resend works at once.
      final resend = find.text(_en.resendEmail);
      expect(resend, findsOneWidget);

      await tester.tap(resend);
      await tester.pump();
      expect(app.auth.verificationEmails, ['a@b.com']);
      expect(find.text(_en.verifyEmailSent), findsOneWidget);
      final waiting = find.textContaining(
        _en.resendEmailIn('').trim(),
        findRichText: true,
      );
      expect(waiting, findsOneWidget);

      // Tapping the waiting button sends nothing.
      await tester.tap(waiting, warnIfMissed: false);
      await tester.pump(const Duration(seconds: 1));
      expect(app.auth.verificationEmails, ['a@b.com']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('"I have verified" goes on into the app', (tester) async {
      await pumpApp(tester, initialRoute: AppRoutes.verifyEmail);
      await tester.tap(find.text(_en.verifyEmailDone));
      await tester.pumpAndSettle();
      // The splash shows for a moment, then picks the next screen.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      // A verified user with no car lands on "Add your first car" or Home.
      expect(find.text(_en.verifyEmailTitle), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('first car without km per week, then scan from Home', () {
    for (final language in ['en', 'ar']) {
      testWidgets('works in $language', (tester) async {
        final l10n = language == 'en' ? _en : _ar;
        final scanner = FakeOdometerScanner(number: '50250');
        final app = await pumpApp(
          tester,
          initialRoute: AppRoutes.main,
          language: language,
          size: const Size(390, 844),
          extraRoutes: {AppRoutes.scan: (_) => ScanView(scanner: scanner)},
        );

        // Add the first car and leave km per week empty.
        await tester.tap(find.widgetWithText(FilledButton, l10n.addCar));
        await tester.pumpAndSettle();
        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'Corolla');
        await tester.enterText(fields.at(1), '50000');
        await tester.tap(find.text(l10n.saveCarButton));
        await tester.pumpAndSettle();
        expect(app.repositories.cars.cars.single.weeklyKm, isNull);
        expect(find.byType(MainShell), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        // The Home scan button opens Scan (the route that used to fail).
        await tester.tap(find.text(l10n.scanOdometer).first);
        await tester.pumpAndSettle();
        expect(find.byType(ScanView), findsOneWidget);

        await tester.tap(find.text(l10n.takePhoto));
        await tester.pumpAndSettle();
        expect(find.byType(ConfirmReadingView), findsOneWidget);
        await tester.tap(find.text(l10n.saveReadingButton));
        await tester.pumpAndSettle();

        // Back on Home with the new odometer and the toast.
        expect(find.byType(ScanView), findsNothing);
        expect(find.text(l10n.readingSaved), findsOneWidget);
        expect(app.repositories.cars.cars.single.currentOdometer, 50250);
        expect(tester.takeException(), isNull);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      });
    }
  });

  testWidgets('a part on a car without km per week shows "km left" only', (
    tester,
  ) async {
    final today = DateTime.now();
    await pumpApp(
      tester,
      initialRoute: AppRoutes.main,
      size: const Size(390, 844),
      cars: [
        testCar(
          'c1',
          name: 'Corolla',
          km: 52000,
          weeklyKm: null,
        ).copyWith(lastReadingDate: today),
      ],
      parts: [
        (
          'c1',
          Part(
            id: 'oil',
            name: 'Engine oil',
            category: 'oilFilter',
            intervalKm: 5000,
            lastChangeOdometer: 50000,
            lastChangeDate: today.subtract(const Duration(days: 10)),
          ),
        ),
      ],
    );
    // Home: no predicted days, only km.
    expect(find.text('Engine oil'), findsWidgets);
    expect(find.textContaining('3,000 km'), findsWidgets);
    expect(find.textContaining('days'), findsNothing);

    // Sherif's Maintenance tab opens and lists the category.
    await tester.tap(find.text(_en.navMaintenance).last);
    await tester.pumpAndSettle();
    expect(find.byType(MaintenanceView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('More: Arabic and light theme apply across the app', (
    tester,
  ) async {
    await pumpApp(
      tester,
      initialRoute: AppRoutes.main,
      size: const Size(390, 844),
      cars: [testCar('c1', name: 'Corolla')],
    );
    await tester.tap(find.text(_en.navMore).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text(_en.appearanceTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.themeLight));
    await tester.pumpAndSettle();
    expect(
      tester.element(find.byType(MainShell)).read<ThemeController>().mode,
      AppThemeMode.light,
    );

    await tester.tap(find.text(_en.languageTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية').last);
    await tester.pumpAndSettle();
    expect(find.text(_ar.navHome), findsWidgets);
    expect(
      Directionality.of(tester.element(find.byType(MainShell))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });
}
