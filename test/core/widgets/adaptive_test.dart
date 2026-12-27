import 'package:car_maintenance/core/utils/app_localizations_delegates.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/core/widgets/adaptive/adaptive.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    TargetPlatform platform = TargetPlatform.android,
    bool highContrast = false,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark.copyWith(platform: platform),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(highContrast: highContrast),
          child: app!,
        ),
        home: Scaffold(body: child),
      ),
    );
  }

  final email = TextEditingController();
  tearDownAll(email.dispose);

  testWidgets('iOS field: label above, filled, no floating label', (
    tester,
  ) async {
    await pump(
      tester,
      AppTextField(controller: email, label: 'Email', errorText: 'Fix it.'),
      platform: TargetPlatform.iOS,
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.decoration!.labelText, isNull);
    expect(field.decoration!.filled, isTrue);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Fix it.'), findsOneWidget);
    expect(find.byIcon(Icons.error_rounded), findsNothing);
  });

  testWidgets('Android field: floating label, outlined, alert icon on error', (
    tester,
  ) async {
    await pump(
      tester,
      AppTextField(controller: email, label: 'Email', errorText: 'Fix it.'),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.decoration!.labelText, 'Email');
    expect(field.decoration!.filled, isFalse);
    expect(find.byIcon(Icons.error_rounded), findsOneWidget);
  });

  testWidgets('the primary button is 50 high on iOS and 56 on Android', (
    tester,
  ) async {
    for (final (platform, height) in [
      (TargetPlatform.iOS, 50.0),
      (TargetPlatform.android, 56.0),
    ]) {
      await pump(
        tester,
        AppPrimaryButton(label: 'Go', onPressed: () {}),
        platform: platform,
      );
      // The theme change animates.
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(FilledButton)).height, height);
    }
  });

  testWidgets('a loading button ignores taps and shows a spinner', (
    tester,
  ) async {
    var taps = 0;
    await pump(
      tester,
      AppPrimaryButton(label: 'Go', isLoading: true, onPressed: () => taps++),
    );
    await tester.tap(find.byType(FilledButton));
    expect(taps, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('glass blurs, and is solid with high contrast', (tester) async {
    await pump(tester, const GlassSurface(child: Text('x')));
    expect(find.byType(BackdropFilter), findsOneWidget);
    await pump(
      tester,
      const GlassSurface(child: Text('x')),
      highContrast: true,
    );
    expect(find.byType(BackdropFilter), findsNothing);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('confirm dialog returns the choice on ${platform.name}', (
      tester,
    ) async {
      bool? result;
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showAppConfirmDialog(
              context,
              title: 'Delete car?',
              message: 'Its parts go too.',
              confirmLabel: 'Delete',
              destructive: true,
            ),
            child: const Text('open'),
          ),
        ),
        platform: platform,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Delete car?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, isFalse);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });
  }

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('a toast from a closed screen shows on ${platform.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: appNavigatorKey,
          scaffoldMessengerKey: appScaffoldMessengerKey,
          theme: AppTheme.dark.copyWith(platform: platform),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Text('home')),
        ),
      );
      late BuildContext closed;
      appNavigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (context) {
            closed = context;
            return const Scaffold(body: Text('form'));
          },
        ),
      );
      await tester.pumpAndSettle();
      // The screen closes first, as it does after a save or a scan.
      appNavigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(closed.mounted, isFalse);

      showAppToast(closed, 'Reading saved.');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.text('Reading saved.'), findsOneWidget);
      // Let the toast go by itself.
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  }
}
