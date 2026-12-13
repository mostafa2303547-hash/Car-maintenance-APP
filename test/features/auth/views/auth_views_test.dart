import 'package:car_maintenance/core/utils/app_localizations_delegates.dart';
import 'package:car_maintenance/core/controllers/language_controller.dart';
import 'package:car_maintenance/core/controllers/selected_car_controller.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/controllers/theme_controller.dart';
import 'package:car_maintenance/core/data/repositories.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/services/auth_service.dart';
import 'package:car_maintenance/core/theme/app_colors.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/core/widgets/adaptive/adaptive.dart';
import 'package:car_maintenance/features/auth/widgets/password_strength_meter.dart';
import 'package:car_maintenance/features/auth/views/login_view.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fakes/fake_auth_service.dart';
import '../../../fakes/fake_repositories.dart';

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
    TargetPlatform platform = TargetPlatform.android,
    double textScale = 1,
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
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.watch<LanguageController>().locale,
            theme: (theme ?? AppTheme.dark).copyWith(platform: platform),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            initialRoute: initialRoute,
            routes: {
              ...AppRoutes.routes,
              AppRoutes.main: (_) => const Scaffold(body: Text('HOME')),
            },
          ),
        ),
      ),
    );
    // The splash waits for the first auth state, which the test sends.
    if (initialRoute == AppRoutes.splash) {
      await tester.pump();
    } else {
      await tester.pumpAndSettle();
    }
  }

  /// Scrolls [finder] into view (the strength meter makes Sign up longer
  /// than a small phone), then taps it.
  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }

  /// Signs in through the form; the splash then waits for Firebase's first
  /// auth state, which the fake sends here.
  Future<void> finishThroughSplash(WidgetTester tester, String email) async {
    await tester.pump();
    auth.emitAuthState(FakeAuthService.uidFor(email));
    await tester.pump(const Duration(milliseconds: 1500));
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
    expect(find.text('This field is required.'), findsNWidgets(2));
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
    repositories.cars.cars.add(
      Car(
        id: 'c1',
        name: 'Corolla',
        currentOdometer: 52340,
        lastReadingDate: DateTime(2026, 12, 1),
        createdAt: DateTime(2026, 1, 1),
      ),
    );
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
    await tester.enterText(fields.at(2), 'Secret12!');
    await tester.enterText(fields.at(3), 'Secret12!');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'إنشاء حساب'));
    await finishThroughSplash(tester, 'new@b.com');

    final saved = repositories.users.savedUsers.single;
    expect(saved.name, 'إياد');
    expect(saved.email, 'new@b.com');
    expect(saved.language, 'ar');

    // The verification email went out; the app waits on Verify email.
    expect(auth.verificationEmails, ['new@b.com']);
    expect(find.text('أكّد بريدك الإلكتروني'), findsOneWidget);
    // Not opened yet: it stays.
    await tester.tap(find.text('تم التأكيد'));
    await tester.pumpAndSettle();
    expect(
      find.text('لم يتم تأكيد بريدك بعد. افتح الرابط في الرسالة أولًا.'),
      findsOneWidget,
    );
    // Opened: the splash goes on.
    auth.verify('new@b.com');
    await tester.tap(find.text('تم التأكيد'));
    await tester.pump();
    auth.emitAuthState(FakeAuthService.uidFor('new@b.com'));
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    // A new account has no car: "Add your first car", then Home.
    expect(find.text('أضف سيارتك الأولى'), findsOneWidget);
    expect(find.byType(AppBackButton), findsNothing);
    final carFields = find.byType(TextField);
    await tester.enterText(carFields.at(0), 'تويوتا كورولا');
    await tester.enterText(carFields.at(1), '٥٢٣٤٠');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ السيارة'));
    await tester.pumpAndSettle();
    expect(repositories.cars.cars.single.currentOdometer, 52340);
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
    await tester.enterText(fields.at(2), 'Secret12!');
    await tester.enterText(fields.at(3), 'Secret12!');
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Create account'),
    );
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Link sent. Check your email.'), findsOneWidget);
    expect(
      find.text("Didn't get the email? Check your spam folder."),
      findsOneWidget,
    );
    expect(find.text('Resend link in 1:00'), findsOneWidget);

    // Resend is enabled after 60 seconds.
    await tester.pump(const Duration(seconds: 18));
    expect(find.text('Resend link in 0:42'), findsOneWidget);
    await tester.pump(const Duration(seconds: 42));
    await tester.pumpAndSettle();
    expect(find.text('Resend link'), findsOneWidget);
    await tester.tap(find.text('Resend link'));
    await tester.pump();
    expect(find.text('Resend link in 1:00'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('the splash sends a signed-out user to Login', (tester) async {
    await pumpAuth(tester, initialRoute: AppRoutes.splash);
    expect(find.bySemanticsLabel('3addad'), findsOneWidget);
    auth.emitAuthState(null);
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    for (final language in ['en', 'ar']) {
      testWidgets('Login renders on ${platform.name} in $language', (
        tester,
      ) async {
        await pumpAuth(tester, language: language, platform: platform);
        expect(find.byType(LoginView), findsOneWidget);
        expect(
          find.text(language == 'en' ? 'Welcome back' : 'مرحبًا بعودتك'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(language == 'en' ? '3addad' : 'عدّاد'),
          findsOneWidget,
        );
        expect(
          find.byType(GlassSurface),
          platform == TargetPlatform.iOS ? findsWidgets : findsNothing,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Login fits in Arabic on iOS in light at 200% text', (
    tester,
  ) async {
    await pumpAuth(
      tester,
      language: 'ar',
      platform: TargetPlatform.iOS,
      theme: AppTheme.light,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sign up and Forgot password fit on iOS in Arabic at 200%', (
    tester,
  ) async {
    await pumpAuth(
      tester,
      language: 'ar',
      platform: TargetPlatform.iOS,
      textScale: 2,
    );
    await tester.ensureVisible(find.text('إنشاء حساب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنشاء حساب'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'من 8 إلى 64 حرفًا إنجليزيًا: حرف كبير وصغير ورقم ورمز مثل !@#\$%.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();
    expect(find.text('إعادة تعيين كلمة المرور'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving the email field shows its error; Next moves on', (
    tester,
  ) async {
    await pumpAuth(tester);
    await tester.tap(find.byType(TextField).at(0));
    await tester.enterText(find.byType(TextField).at(0), 'not-an-email');
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    final password = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(password.focusNode!.hasFocus, isTrue);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('on iOS the reset toast is glass and goes after 3 seconds', (
    tester,
  ) async {
    await pumpAuth(tester, platform: TargetPlatform.iOS);
    await tester.enterText(find.byType(TextField).at(0), 'a@b.com');
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Send reset link'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Link sent. Check your email.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Link sent. Check your email.'), findsNothing);
  });

  testWidgets('Sign up shows the 8-character helper and rejects 7', (
    tester,
  ) async {
    await pumpAuth(tester);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        '8 to 64 English characters with A-Z, a-z, 0-9 and a symbol like !@#\$%.',
      ),
      findsOneWidget,
    );
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'eyad');
    await tester.enterText(fields.at(1), 'new@b.com');
    await tester.enterText(fields.at(2), 'secret1');
    await tester.enterText(fields.at(3), 'secret1');
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Create account'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });

  testWidgets('Sign up refuses a common password from the bundled list', (
    tester,
  ) async {
    await pumpAuth(tester);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'eyad');
    await tester.enterText(fields.at(1), 'new@b.com');
    await tester.enterText(fields.at(2), 'Password1');
    await tester.enterText(fields.at(3), 'Password1');
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Create account'),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('This password is too common. Choose another one.'),
      findsOneWidget,
    );
    expect(auth.calls, isEmpty);
  });

  // Regression for "sign up let me through": every hard rule blocks the
  // account, from the button and from the keyboard's Done key, even with
  // fast repeated taps. Each of the four required kinds of character
  // blocks it too.
  for (final (rule, email, password, confirm, message) in [
    (
      '7 characters',
      'new@b.com',
      'blue7ab',
      'blue7ab',
      'Use at least 8 characters.',
    ),
    (
      '65 characters',
      'new@b.com',
      'a' * 64 + 'b',
      'a' * 64 + 'b',
      'Use at most 64 characters.',
    ),
    (
      'Arabic letters',
      'new@b.com',
      'سيارة زرقاء',
      'سيارة زرقاء',
      'Use English letters, numbers, symbols and spaces only.',
    ),
    (
      'a common password',
      'new@b.com',
      'qwerty123',
      'qwerty123',
      'This password is too common. Choose another one.',
    ),
    (
      'one repeated character',
      'new@b.com',
      'zzzzzzzzz',
      'zzzzzzzzz',
      "Don't use one character repeated.",
    ),
    (
      'a straight run',
      'new@b.com',
      'cdefghijk',
      'cdefghijk',
      "Don't use a simple sequence like abcdefgh or 12345678.",
    ),
    (
      'the email name',
      'eyadashraf@b.com',
      'my eyadashraf pass',
      'my eyadashraf pass',
      "Don't put your email name in the password.",
    ),
    (
      'a different confirmation',
      'new@b.com',
      'Blue tiger river 7',
      'Blue tiger river 77',
      "Passwords don't match.",
    ),
    ('no uppercase letter', 'new@b.com', 'blue tiger 7', 'blue tiger 7', _mix),
    ('no lowercase letter', 'new@b.com', 'BLUE TIGER 7', 'BLUE TIGER 7', _mix),
    ('no number', 'new@b.com', 'Blue tiger!', 'Blue tiger!', _mix),
    ('no symbol', 'new@b.com', 'BlueTiger7', 'BlueTiger7', _mix),
  ]) {
    for (final viaKeyboard in [false, true]) {
      testWidgets(
        'sign up is blocked by $rule (${viaKeyboard ? 'Done key' : 'button'})',
        (tester) async {
          await pumpAuth(tester);
          await tester.tap(find.text('Create account'));
          await tester.pumpAndSettle();
          final fields = find.byType(TextField);
          await tester.enterText(fields.at(0), 'Eyad');
          await tester.enterText(fields.at(1), email);
          await tester.enterText(fields.at(2), password);
          await tester.enterText(fields.at(3), confirm);
          if (viaKeyboard) {
            await tester.testTextInput.receiveAction(TextInputAction.done);
            await tester.testTextInput.receiveAction(TextInputAction.done);
          } else {
            final button = find.widgetWithText(FilledButton, 'Create account');
            await tester.ensureVisible(button);
            await tester.pumpAndSettle();
            await tester.tap(button);
            await tester.tap(button);
            await tester.tap(button);
          }
          await tester.pumpAndSettle();
          expect(find.text(message), findsOneWidget);
          expect(auth.calls, isEmpty);
          expect(repositories.users.savedUsers, isEmpty);
        },
      );
    }
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets(
      'Login does not scroll or bounce when it fits (${platform.name})',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        await pumpAuth(tester, platform: platform);
        tester.view.physicalSize = const Size(390, 844);
        await tester.pumpAndSettle();
        final scrollable = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        expect(scrollable.position.maxScrollExtent, 0);
        final field = find.byType(TextField).first;
        final before = tester.getTopLeft(field);
        final gesture = await tester.startGesture(tester.getCenter(field));
        await gesture.moveBy(const Offset(0, -200));
        await tester.pump();
        expect(tester.getTopLeft(field), before);
        await gesture.moveBy(const Offset(0, 400));
        await tester.pump();
        expect(tester.getTopLeft(field), before);
        await gesture.up();
        await tester.pumpAndSettle();
      },
    );
  }

  testWidgets('a password with all four kinds signs up', (tester) async {
    await pumpAuth(tester);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Eyad');
    await tester.enterText(fields.at(1), 'new@b.com');
    await tester.enterText(fields.at(2), 'Blue tiger 7!');
    await tester.enterText(fields.at(3), 'Blue tiger 7!');
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Create account'),
    );
    await finishThroughSplash(tester, 'new@b.com');
    expect(auth.calls, contains('signUp'));
  });

  testWidgets('the missing kinds turn red after a refused submit', (
    tester,
  ) async {
    await pumpAuth(tester);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Eyad');
    await tester.enterText(fields.at(1), 'new@b.com');
    await tester.enterText(fields.at(2), 'bluetigerriver');
    await tester.pumpAndSettle();

    Color? iconColor(IconData icon) =>
        tester.widget<Icon>(find.byIcon(icon).first).color;
    final context = tester.element(find.byType(PasswordStrengthMeter));
    final colors = context.colors;
    // While typing the missing ones are muted, not errors.
    expect(iconColor(Icons.radio_button_unchecked_rounded), colors.inkMuted);
    await tester.enterText(fields.at(3), 'bluetigerriver');

    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Create account'),
    );
    await tester.pumpAndSettle();
    expect(find.text(_mix), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsNWidgets(3));
    expect(iconColor(Icons.radio_button_unchecked_rounded), colors.danger);
    expect(iconColor(Icons.check_circle_rounded), colors.ok);
    expect(auth.calls, isEmpty);
  });

  for (final language in ['en', 'ar']) {
    testWidgets('the strength meter follows the password ($language)', (
      tester,
    ) async {
      await pumpAuth(tester, language: language);
      await tester.tap(
        find.text(language == 'en' ? 'Create account' : 'إنشاء حساب'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PasswordStrengthMeter), findsNothing);
      final password = find.byType(TextField).at(2);

      await tester.enterText(password, 'aaaaaaaa');
      await tester.pumpAndSettle();
      expect(find.byType(PasswordStrengthMeter), findsOneWidget);
      expect(find.text(language == 'en' ? 'Weak' : 'ضعيفة'), findsOneWidget);

      // Uppercase is missing: still weak, with one unticked item.
      await tester.enterText(password, 'blue tiger 2 river');
      await tester.pumpAndSettle();
      expect(find.text(language == 'en' ? 'Weak' : 'ضعيفة'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(3));
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsOneWidget);
      expect(
        find.text(language == 'en' ? 'Must include:' : 'يجب أن تحتوي على:'),
        findsOneWidget,
      );

      await tester.enterText(password, 'Blue tiger 2 river');
      await tester.pumpAndSettle();
      expect(find.text(language == 'en' ? 'Strong' : 'قوية'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(4));
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsNothing);

      await tester.enterText(password, '');
      await tester.pumpAndSettle();
      expect(find.byType(PasswordStrengthMeter), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final language in ['en', 'ar']) {
      testWidgets(
        'Forgot password? lines up with the fields (${platform.name}, $language)',
        (tester) async {
          await pumpAuth(tester, language: language, platform: platform);
          final field = tester.getRect(find.byType(TextField).first);
          final link = tester.getRect(find.byType(AppTextButton).first);
          // Android puts it on the start side, iOS on the end side.
          final onLeft =
              (platform == TargetPlatform.android) == (language == 'en');
          onLeft
              ? expect(link.left, field.left)
              : expect(link.right, field.right);
        },
      );
    }
  }

  testWidgets('Android fields keep the label on the border with a hint', (
    tester,
  ) async {
    await pumpAuth(tester);
    final email = tester.widget<TextField>(find.byType(TextField).first);
    expect(
      email.decoration!.floatingLabelBehavior,
      FloatingLabelBehavior.always,
    );
    expect(find.text('name@example.com'), findsOneWidget);
  });
}

const _mix =
    'Use at least one uppercase letter, lowercase letter, number and symbol.';
