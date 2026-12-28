// On-device check that every add and edit form, sheet and dialog closes by
// itself after a successful save, over the real Firestore instead of the
// in-memory fakes:
//
//   flutter test integration_test/forms_close_firestore_test.dart -d <id>
//
// The network is switched off and the user is made up, so nothing reaches
// the server: writes stay in the phone's own copy, as when the app is used
// offline. Runs in English and Arabic, with the Android and the iPhone
// layout.
import 'package:car_maintenance/core/controllers/auth_controller.dart';
import 'package:car_maintenance/core/controllers/language_controller.dart';
import 'package:car_maintenance/core/controllers/selected_car_controller.dart';
import 'package:car_maintenance/core/controllers/theme_controller.dart';
import 'package:car_maintenance/core/data/car_local_store.dart';
import 'package:car_maintenance/core/data/repositories.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/services/auth_service.dart';
import 'package:car_maintenance/core/services/notification_permission.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/core/utils/app_localizations_delegates.dart';
import 'package:car_maintenance/features/cars/views/car_form_view.dart';
import 'package:car_maintenance/features/home/controllers/reminder_source.dart';
import 'package:car_maintenance/features/maintenance/views/part_details_view.dart';
import 'package:car_maintenance/features/maintenance/views/part_form_view.dart';
import 'package:car_maintenance/features/scan/views/confirm_reading_view.dart';
import 'package:car_maintenance/features/scan/views/scan_view.dart';
import 'package:car_maintenance/firebase_options.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/fakes/fake_auth_service.dart';
import '../test/fakes/fake_notification_permission.dart';
import '../test/fakes/fake_odometer_scanner.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
    await FirebaseFirestore.instance.disableNetwork();
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final language in ['en', 'ar']) {
      testWidgets('every form closes after saving (${platform.name}, '
          '$language)', (tester) async {
        final l10n = lookupAppLocalizations(Locale(language));
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        // A new user each run, so every run starts with no cars.
        final email =
            'forms-${DateTime.now().microsecondsSinceEpoch}@example.com';
        final auth = FakeAuthService(users: {email: 'secret12'});
        await auth.signIn(email: email, password: 'secret12');
        final uid = FakeAuthService.uidFor(email);
        final repositories = Repositories(
          FirebaseFirestore.instance,
          CarLocalStore(prefs),
        );
        final scanner = FakeOdometerScanner();

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<AuthService>.value(value: auth),
              Provider<Repositories>.value(value: repositories),
              Provider<NotificationPermission>.value(
                value: FakeNotificationPermission(),
              ),
              Provider<ReminderSource>.value(
                value: CalculatorReminderSource(repositories),
              ),
              ChangeNotifierProvider(create: (_) => AuthController(auth)),
              ChangeNotifierProvider(
                create: (_) => SelectedCarController(
                  auth,
                  repositories.car,
                  repositories.user,
                ),
              ),
              ChangeNotifierProvider(
                create: (_) =>
                    LanguageController(prefs, deviceLanguageCode: language),
              ),
              ChangeNotifierProvider(create: (_) => ThemeController(prefs)),
            ],
            child: MaterialApp(
              locale: Locale(language),
              theme: AppTheme.dark.copyWith(platform: platform),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              routes: {
                ...AppRoutes.routes,
                AppRoutes.scan: (_) => ScanView(scanner: scanner),
              },
              initialRoute: AppRoutes.main,
            ),
          ),
        );
        auth.emitAuthState(uid);
        await tester.pumpAndSettle();

        /// Firestore answers on the platform side: give it real time.
        Future<void> settle() async {
          for (var i = 0; i < 8; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 100)),
            );
            await tester.pump(const Duration(milliseconds: 100));
          }
          await tester.pumpAndSettle();
        }

        /// Scrolls [finder] into view, clear of the bottom bar, and taps it.
        Future<void> tapOn(Finder finder) async {
          if (finder.evaluate().isEmpty) {
            await tester.scrollUntilVisible(
              finder,
              200,
              scrollable: find.byType(Scrollable).first,
            );
          }
          final target = finder.first;
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          final bottom =
              tester.view.physicalSize.height / tester.view.devicePixelRatio;
          if (tester.getCenter(target).dy > bottom - 220) {
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -250),
            );
            await tester.pumpAndSettle();
          }
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        Future<void> type(int field, String text) async {
          await tester.enterText(find.byType(TextField).at(field), text);
          await tester.pump();
        }

        Future<void> goToTab(String label) async {
          await tester.tap(find.text(label).last);
          await settle();
        }

        Future<void> waitForToast() async {
          await tester.pump(const Duration(seconds: 5));
          await tester.pumpAndSettle();
        }

        // 1. Add the first car from Home.
        await tapOn(find.widgetWithText(FilledButton, l10n.addCar));
        expect(find.byType(CarFormView), findsOneWidget);
        await type(0, 'Corolla');
        await type(1, '50000');
        await type(2, '400');
        await tapOn(find.text(l10n.saveCarButton));
        await settle();
        expect(find.byType(CarFormView), findsNothing, reason: 'add car');
        await waitForToast();

        // 2. Add a custom category.
        await goToTab(l10n.navMaintenance);
        await tapOn(find.text(l10n.addCategory));
        expect(find.text(l10n.categoryDialogAddTitle), findsOneWidget);
        await type(0, 'Wipers');
        await tester.tap(find.text(l10n.partFormSave).last);
        await settle();
        expect(
          find.text(l10n.categoryDialogAddTitle),
          findsNothing,
          reason: 'add category',
        );
        expect(find.text('Wipers'), findsWidgets);
        await waitForToast();

        // 3. Rename it.
        await tapOn(find.byTooltip(l10n.categoryMenuTooltip));
        await tester.tap(find.text(l10n.renameCategory).last);
        await tester.pumpAndSettle();
        expect(find.text(l10n.categoryDialogRenameTitle), findsOneWidget);
        await type(0, 'Wiper blades');
        await tester.tap(find.text(l10n.partFormSave).last);
        await settle();
        expect(
          find.text(l10n.categoryDialogRenameTitle),
          findsNothing,
          reason: 'rename category',
        );
        expect(find.text('Wiper blades'), findsWidgets);

        // 4. Add a part to Oil & Filter.
        await tester.scrollUntilVisible(
          find.text(l10n.addPart).first,
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tapOn(find.text(l10n.addPart));
        expect(find.byType(PartFormScreen), findsOneWidget);
        await type(0, 'Engine oil');
        await type(1, '5000');
        await type(3, '49000');
        await tapOn(find.byIcon(Icons.calendar_today_rounded));
        final ok = MaterialLocalizations.of(
          tester.element(find.byType(Navigator).first),
        ).okButtonLabel;
        await tester.tap(find.text(ok).last);
        await tester.pumpAndSettle();
        await tapOn(find.text(l10n.partFormSave));
        await settle();
        expect(find.byType(PartFormScreen), findsNothing, reason: 'add part');
        expect(find.text('Engine oil', skipOffstage: false), findsWidgets);
        await waitForToast();

        // 5. Edit the part from its details.
        await tapOn(find.text('Engine oil'));
        expect(find.byType(PartDetailsScreen), findsOneWidget);
        await tapOn(find.text(l10n.editPart));
        expect(find.byType(PartFormScreen), findsOneWidget);
        await type(0, 'Engine oil 5W-30');
        await tapOn(find.text(l10n.partFormSave));
        await settle();
        expect(find.byType(PartFormScreen), findsNothing, reason: 'edit part');
        expect(find.text('Engine oil 5W-30'), findsWidgets);
        await waitForToast();
        Navigator.of(tester.element(find.byType(PartDetailsScreen))).pop();
        await settle();

        // 6. Save a reading typed by hand.
        await goToTab(l10n.navHome);
        await tapOn(find.text(l10n.scanOdometer));
        await tapOn(find.text(l10n.typeManually));
        expect(find.byType(ConfirmReadingView), findsOneWidget);
        await type(0, '50300');
        await tapOn(find.text(l10n.saveReadingButton));
        await settle();
        expect(
          find.byType(ConfirmReadingView),
          findsNothing,
          reason: 'save reading',
        );
        expect(find.byType(ScanView), findsNothing, reason: 'save reading');
        await waitForToast();

        // 7. More: the name and km per week dialogs.
        await goToTab(l10n.navMore);
        await tapOn(find.text(l10n.fieldName));
        expect(find.text(l10n.editNameTitle), findsOneWidget);
        await type(0, 'Eyad');
        await tester.tap(find.text(l10n.saveButton).last);
        await settle();
        expect(find.text(l10n.editNameTitle), findsNothing, reason: 'name');

        await tapOn(find.text(l10n.weeklyKmTitle));
        expect(find.byType(TextField), findsOneWidget);
        await type(0, '350');
        await tester.tap(find.text(l10n.saveButton).last);
        await settle();
        expect(find.byType(TextField), findsNothing, reason: 'km per week');

        // 8. My cars: edit the car, then add a second one.
        await tapOn(find.text(l10n.myCarsTitle));
        await tapOn(find.byTooltip(l10n.editCarTooltip));
        expect(find.byType(CarFormView), findsOneWidget);
        await type(0, 'Corolla 2019');
        await tapOn(find.text(l10n.saveCarButton));
        await settle();
        expect(find.byType(CarFormView), findsNothing, reason: 'edit car');
        expect(find.text('Corolla 2019'), findsWidgets);
        await waitForToast();

        await tapOn(find.byTooltip(l10n.addCar));
        expect(find.byType(CarFormView), findsOneWidget);
        await type(0, 'Elantra');
        await type(1, '20000');
        await tapOn(find.text(l10n.saveCarButton));
        await settle();
        expect(find.byType(CarFormView), findsNothing, reason: 'second car');
        expect(find.text('Elantra'), findsWidgets);

        expect(tester.takeException(), isNull);
        await waitForToast();
        await auth.close();
      });
    }
  }
}
