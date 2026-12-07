import 'package:car_maintenance/core/controllers/language_controller.dart';
import 'package:car_maintenance/core/controllers/theme_controller.dart';
import 'package:car_maintenance/core/data/car_repository.dart';
import 'package:car_maintenance/core/data/repositories.dart';
import 'package:car_maintenance/core/data/user_repository.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/services/auth_service.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/features/auth/views/login_view.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fakes/fake_auth_service.dart';
import '../../../fakes/fake_car_repository.dart';
import '../../../fakes/fake_user_repository.dart';

/// [Repositories] that hand out the in-memory fakes.
class FakeRepositories implements Repositories {
  final users = FakeUserRepository();
  final cars = FakeCarRepository();

  @override
  UserRepository user(String uid) => users;

  @override
  CarRepository car(String uid) => cars;
}

void main() {
  late FakeAuthService auth;
  late FakeRepositories repositories;

  setUp(() {
    auth = FakeAuthService(users: {'a@b.com': 'secret1'});
    repositories = FakeRepositories();
  });

  tearDown(() => auth.close());

  /// The app's auth routes on a small phone, starting at [initialRoute].
  /// Home is replaced by a plain "HOME" text.
  Future<void> pumpAuth(
    WidgetTester tester, {
    String language = 'en',
    String initialRoute = AppRoutes.login,
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(360, 690);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthService>.value(value: auth),
          Provider<Repositories>.value(value: repositories),
          ChangeNotifierProvider(
            create: (_) =>
                LanguageController(prefs, deviceLanguageCode: language),
          ),
          ChangeNotifierProvider(create: (_) => ThemeController(prefs)),
        ],
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.watch<LanguageController>().locale,
            theme: theme ?? AppTheme.dark,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            initialRoute: initialRoute,
            routes: {
              ...AppRoutes.routes,
              AppRoutes.main: (_) => const Scaffold(body: Text('HOME')),
            },
          ),
        ),
      ),
    );
    // The splash spinner never settles.
    if (initialRoute == AppRoutes.splash) {
      await tester.pump();
    } else {
      await tester.pumpAndSettle();
    }
  }

  /// Signs in through the form; the splash then waits for Firebase's first
  /// auth state, which the fake sends here.
  Future<void> finishThroughSplash(WidgetTester tester, String email) async {
    await tester.pump();
    auth.emitAuthState(FakeAuthService.uidFor(email));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('Login renders in English', (tester) async {
    await pumpAuth(tester);
    expect(find.byType(LoginView), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login renders in Arabic, right to left, in light', (
    tester,
  ) async {
    await pumpAuth(tester, language: 'ar', theme: AppTheme.light);
    expect(find.text('مرحبًا بعودتك'), findsOneWidget);
    expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(LoginView))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the language button switches Login to Arabic', (tester) async {
    await pumpAuth(tester);
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('مرحبًا بعودتك'), findsOneWidget);
  });

  testWidgets('empty Login shows field errors and calls nothing', (
    tester,
  ) async {
    await pumpAuth(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsNWidgets(2));
    expect(auth.calls, isEmpty);
  });

  testWidgets('a wrong password shows the error', (tester) async {
    await pumpAuth(tester);
    await tester.enterText(find.byType(TextField).at(0), 'a@b.com');
    await tester.enterText(find.byType(TextField).at(1), 'wrong12');
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong email or password.'), findsOneWidget);
  });

  testWidgets('the eye button shows and hides the password', (tester) async {
    await pumpAuth(tester);
    TextField password() =>
        tester.widget<TextField>(find.byType(TextField).at(1));
    expect(password().obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(password().obscureText, isFalse);
  });

  testWidgets('a successful login goes through the splash to Home', (
    tester,
  ) async {
    await pumpAuth(tester);
    await tester.enterText(find.byType(TextField).at(0), 'a@b.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await finishThroughSplash(tester, 'a@b.com');
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('Sign up in Arabic creates the account and saves the user', (
    tester,
  ) async {
    await pumpAuth(tester, language: 'ar');
    await tester.tap(find.text('إنشاء حساب'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'إياد');
    await tester.enterText(fields.at(1), 'new@b.com');
    await tester.enterText(fields.at(2), 'secret1');
    await tester.enterText(fields.at(3), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'إنشاء حساب'));
    await finishThroughSplash(tester, 'new@b.com');

    final saved = repositories.users.savedUsers.single;
    expect(saved.name, 'إياد');
    expect(saved.email, 'new@b.com');
    expect(saved.language, 'ar');
    expect(find.text('HOME'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sign up shows the email-in-use error', (tester) async {
    await pumpAuth(tester);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Eyad');
    await tester.enterText(fields.at(1), 'a@b.com');
    await tester.enterText(fields.at(2), 'secret1');
    await tester.enterText(fields.at(3), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );
  });

  testWidgets('Forgot password shows the same message for any email', (
    tester,
  ) async {
    await pumpAuth(tester);
    await tester.enterText(find.byType(TextField).at(0), 'nobody@b.com');
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    // The email typed on Login is filled in.
    expect(find.text('nobody@b.com'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Send reset link'));
    await tester.pumpAndSettle();
    expect(find.text('Check your email'), findsOneWidget);
    await tester.tap(find.text('Back to log in'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('the splash sends a signed-out user to Login', (tester) async {
    await pumpAuth(tester, initialRoute: AppRoutes.splash);
    expect(find.text('MyCar'), findsOneWidget);
    auth.emitAuthState(null);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
  });
}
