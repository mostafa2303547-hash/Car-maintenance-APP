import 'dart:io';
import 'dart:typed_data';

import 'package:car_maintenance/core/controllers/language_controller.dart';
import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/repair.dart';
import 'package:car_maintenance/core/theme/app_text_styles.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/core/utils/app_localizations_delegates.dart';
import 'package:car_maintenance/features/repairs/controllers/spending_insights.dart';
import 'package:car_maintenance/features/repairs/widgets/spending_insights_section.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loads the bundled Cairo font, so labels are as wide as on the phone
/// (tests otherwise draw every letter as a square).
Future<void> _loadCairo() async {
  final loader = FontLoader(AppText.fontFamily);
  for (final file in Directory('assets/fonts').listSync().whereType<File>()) {
    if (!file.path.endsWith('.ttf')) continue;
    loader.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadCairo);

  final insights = SpendingInsights.of([
    Repair(
      id: 'r1',
      title: 'Brake pads',
      category: BuiltInCategories.brakes,
      date: DateTime(2026, 9, 10),
      odometer: 50000,
      costEgp: 1500,
    ),
    Repair(
      id: 'r2',
      title: 'Oil change',
      category: BuiltInCategories.oilFilter,
      date: DateTime(2026, 12, 3),
      odometer: 52000,
      costEgp: 800,
    ),
  ], const {});

  Future<void> pumpSection(
    WidgetTester tester, {
    required String language,
    required double textScale,
  }) async {
    SharedPreferences.setMockInitialValues({'flutter.languageCode': language});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageController(prefs, deviceLanguageCode: language),
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: Locale(language),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: app!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: SpendingInsightsSection(
                insights: insights,
                customNameOf: (_) => null,
                shopNameOf: (_) => null,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(ExpansionTile));
    await tester.pumpAndSettle();
  }

  for (final (language, label, textScale) in [
    // Arabic month names wrap to two lines even at the normal text size.
    ('ar', 'ديسمبر 2026', 1.0),
    // English wraps once the phone's text is a little larger.
    ('en', 'Dec 2026', 1.3),
  ]) {
    testWidgets('the month label "$label" fits under its bar '
        '($language, text x$textScale)', (tester) async {
      await pumpSection(tester, language: language, textScale: textScale);

      final chart = find.byType(BarChart).first;
      final axisLabel = find.descendant(of: chart, matching: find.text(label));
      expect(axisLabel, findsOneWidget);
      // fl_chart gives each label a fixed box: a label taller than its
      // box is clipped, so its second line (the year) is not drawn.
      final paragraph = tester.renderObject<RenderParagraph>(axisLabel);
      final textHeight = paragraph.getMaxIntrinsicHeight(paragraph.size.width);
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(paragraph.size.height, greaterThanOrEqualTo(textHeight));
    });
  }
}
