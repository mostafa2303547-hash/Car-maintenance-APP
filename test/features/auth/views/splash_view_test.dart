import 'package:car_maintenance/core/utils/app_localizations_delegates.dart';
import 'package:car_maintenance/core/data/repositories.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/services/auth_service.dart';
import 'package:car_maintenance/core/theme/app_colors.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/core/widgets/brand_wordmark.dart';
import 'package:car_maintenance/features/auth/views/splash_view.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../fakes/fake_auth_service.dart';
import '../../../fakes/fake_repositories.dart';

void main() {
  const screen = Size(412, 915);

  /// The splash alone, with Login and Home as plain pages. The auth state
  /// is not sent: each test sends it when boot should finish.
  Future<FakeAuthService> pumpSplash(
    WidgetTester tester, {
    String language = 'en',
    Brightness system = Brightness.light,
    bool reduceMotion = false,
  }) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.platformBrightnessTestValue = system;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final auth = FakeAuthService(users: {'a@b.com': 'secret12'});
    addTearDown(auth.close);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthService>.value(value: auth),
          Provider<Repositories>.value(value: FakeRepositories()),
        ],
        child: MaterialApp(
          locale: Locale(language),
          // The app itself is dark: the splash must still follow the phone.
          theme: AppTheme.dark,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: reduceMotion),
            child: child!,
          ),
          routes: {
            AppRoutes.splash: (_) => const SplashView(),
            AppRoutes.login: (_) => const Scaffold(body: Text('LOGIN')),
            AppRoutes.main: (_) => const Scaffold(body: Text('HOME')),
            AppRoutes.carForm: (_) => const Scaffold(body: Text('FIRST CAR')),
            AppRoutes.verifyEmail: (_) => const Scaffold(body: Text('VERIFY')),
          },
          initialRoute: AppRoutes.splash,
        ),
      ),
    );
    return auth;
  }

  /// Lets boot finish so no timer is left when a test ends.
  Future<void> finish(WidgetTester tester, FakeAuthService auth) async {
    auth.emitAuthState(null);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  Rect markRect(WidgetTester tester) => tester.getRect(find.byType(BrandMark));

  String markAsset(WidgetTester tester) =>
      (tester
                  .widget<Image>(
                    find.descendant(
                      of: find.byType(BrandMark),
                      matching: find.byType(Image),
                    ),
                  )
                  .image
              as AssetImage)
          .assetName;

  /// The letters image of the intro.
  String lettersAsset(WidgetTester tester) => tester
      .widgetList<Image>(find.byType(Image))
      .map((w) => (w.image as AssetImage).assetName)
      .firstWhere((name) => name.contains('letters-'));

  SplashGaugePainter? gauge(WidgetTester tester) {
    final paints = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.painter)
        .whereType<SplashGaugePainter>();
    return paints.isEmpty ? null : paints.single;
  }

  Color background(WidgetTester tester) => tester
      .widget<Scaffold>(
        find.descendant(
          of: find.byType(SplashView),
          matching: find.byType(Scaffold),
        ),
      )
      .backgroundColor!;

  double taglineOpacity(WidgetTester tester, String text) => tester
      .widget<Opacity>(
        find
            .ancestor(of: find.text(text), matching: find.byType(Opacity))
            .first,
      )
      .opacity;

  testWidgets('the first frame is the launch screen: 3 in the empty track', (
    tester,
  ) async {
    final auth = await pumpSplash(tester);
    final mark = markRect(tester);
    // Centred on the whole screen, 96 tall, like the launch screen image.
    expect(mark.center.dx, closeTo(screen.width / 2, 0.01));
    expect(mark.center.dy, closeTo(screen.height / 2, 0.01));
    expect(mark.height, closeTo(SplashSizes.markHeight, 0.01));
    expect(mark.width, closeTo(96 * BrandMark.aspectRatio, 0.01));
    final g = gauge(tester)!;
    expect(g.fill, 0);
    expect(g.needle, 0);
    expect(
      tester.getSize(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is SplashGaugePainter,
        ),
      ),
      const Size.square(SplashSizes.track),
    );
    await finish(tester, auth);
  });

  testWidgets('the gauge fills, then the 3 lands in the English lockup', (
    tester,
  ) async {
    final auth = await pumpSplash(tester);
    await tester.pump(const Duration(milliseconds: 860));
    final g = gauge(tester)!;
    expect(g.fill, closeTo(1, 0.01));
    expect(g.needle, greaterThan(0));

    await tester.pump(const Duration(milliseconds: 900));
    // The ring has collapsed.
    expect(gauge(tester), isNull);
    // The 3 is where the lockup puts it, 60 tall.
    final mark = markRect(tester);
    expect(mark.height, closeTo(SplashSizes.lockupMarkHeight, 0.5));
    const geo = BrandLockupGeometry.english;
    final lockupHeight = SplashSizes.lockupMarkHeight / geo.mark.height;
    final lockup = Rect.fromCenter(
      center: screen.center(Offset.zero),
      width: lockupHeight * geo.aspectRatio,
      height: lockupHeight,
    );
    final expected = geo.markIn(lockup);
    expect(mark.left, closeTo(expected.left, 0.5));
    expect(mark.top, closeTo(expected.top, 0.5));
    expect(lettersAsset(tester), BrandAssets.lettersEnLight);
    expect(taglineOpacity(tester, 'Every kilometre, counted.'), 1);
    await finish(tester, auth);
  });

  testWidgets('holds on the lockup while boot loads, then goes to Login', (
    tester,
  ) async {
    final auth = await pumpSplash(tester);
    await tester.pump(const Duration(seconds: 3));
    // Boot is not done yet: still on the lockup.
    expect(find.text('LOGIN'), findsNothing);
    expect(find.byType(BrandMark), findsOneWidget);

    auth.emitAuthState(null);
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);
    expect(find.byType(SplashView), findsNothing);
  });

  testWidgets('a fast boot still waits for the whole intro', (tester) async {
    final auth = await pumpSplash(tester);
    auth.emitAuthState(null);
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.text('LOGIN'), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    // The hand-off: Login rises while the lockup fades.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('LOGIN'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(SplashView), findsNothing);
  });

  testWidgets('a signed-in user with a verified email goes to Home', (
    tester,
  ) async {
    final auth = await pumpSplash(tester);
    await auth.signIn(email: 'a@b.com', password: 'secret12');
    auth.emitAuthState('uid-a@b.com');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    // FakeRepositories starts with no cars.
    expect(find.text('FIRST CAR'), findsOneWidget);
    expect(find.byType(SplashView), findsNothing);
  });

  testWidgets('Reduce Motion: the finished lockup fades in, no gauge', (
    tester,
  ) async {
    final auth = await pumpSplash(tester, reduceMotion: true);
    expect(gauge(tester), isNull);
    expect(markRect(tester).height, closeTo(SplashSizes.lockupMarkHeight, .5));
    await tester.pump(const Duration(milliseconds: 250));
    expect(taglineOpacity(tester, 'Every kilometre, counted.'), 1);
    auth.emitAuthState(null);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('Arabic uses the Arabic lockup with the 3 turned round', (
    tester,
  ) async {
    final auth = await pumpSplash(tester, language: 'ar');
    await tester.pump(const Duration(milliseconds: 1760));
    expect(lettersAsset(tester), BrandAssets.lettersArLight);
    expect(find.text('عدّاد. كل كيلومتر محسوب.'), findsOneWidget);
    // The ع sits at the right end of the lockup.
    const geo = BrandLockupGeometry.arabic;
    final lockupHeight = SplashSizes.lockupMarkHeight / geo.mark.height;
    final lockup = Rect.fromCenter(
      center: screen.center(Offset.zero),
      width: lockupHeight * geo.aspectRatio,
      height: lockupHeight,
    );
    final expected = geo.markIn(lockup);
    final mark = markRect(tester);
    expect(mark.left, closeTo(expected.left, 0.5));
    expect(mark.right, closeTo(expected.right, 0.5));
    await finish(tester, auth);
  });

  for (final system in Brightness.values) {
    testWidgets('follows the phone in ${system.name} mode', (tester) async {
      final auth = await pumpSplash(tester, system: system);
      final colors = system == Brightness.dark
          ? AppColors.dark
          : AppColors.light;
      expect(background(tester), colors.bg);
      expect(markAsset(tester), BrandAssets.mark(system));
      expect(lettersAsset(tester), BrandAssets.letters(system, arabic: false));
      await finish(tester, auth);
    });
  }
}
