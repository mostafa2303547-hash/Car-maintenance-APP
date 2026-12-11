import 'package:car_maintenance/core/utils/app_localizations_delegates.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets('$language: the app, Material and Cupertino strings load', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      // In Arabic these were missing when gen-l10n wrote the old
      // flutter_localizations delegates: every text field, back button and
      // dialog failed.
      expect(AppLocalizations.of(context)!.localeName, language);
      expect(
        MaterialLocalizations.of(context).okButtonLabel,
        language == 'en' ? 'OK' : 'حسنًا',
      );
      expect(
        Localizations.of<CupertinoLocalizations>(
          context,
          CupertinoLocalizations,
        ),
        isNotNull,
      );
      expect(
        Directionality.of(context),
        language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
    });
  }
}
