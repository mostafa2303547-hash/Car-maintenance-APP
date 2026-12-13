import 'package:car_maintenance/core/utils/app_localizations_delegates.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/core/widgets/brand_wordmark.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpLogo(
    WidgetTester tester,
    Widget logo, {
    String language = 'en',
    bool dark = false,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        theme: dark ? AppTheme.dark : AppTheme.light,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: Scaffold(body: Center(child: logo)),
      ),
    );
  }

  List<String> assets(WidgetTester tester, Finder of) => [
    for (final w in tester.widgetList<Image>(
      find.descendant(of: of, matching: find.byType(Image)),
    ))
      (w.image as AssetImage).assetName,
  ];

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      final b = dark ? Brightness.dark : Brightness.light;
      testWidgets('BrandWordmark in $language ${b.name}', (tester) async {
        await pumpLogo(
          tester,
          const BrandWordmark(height: 40),
          language: language,
          dark: dark,
        );
        final arabic = language == 'ar';
        expect(assets(tester, find.byType(BrandWordmark)), [
          BrandAssets.letters(b, arabic: arabic),
          BrandAssets.mark(b),
        ]);
        final geo = arabic
            ? BrandLockupGeometry.arabic
            : BrandLockupGeometry.english;
        final size = tester.getSize(find.byType(BrandWordmark));
        expect(size.height, 40);
        expect(size.width, closeTo(40 * geo.aspectRatio, 0.01));
        // The 3 is turned round only in Arabic (the ع).
        expect(
          find.descendant(
            of: find.byType(BrandMark),
            matching: find.byWidgetPredicate(
              (w) => w is Transform && w.transform.storage[0] < 0,
            ),
          ),
          arabic ? findsOneWidget : findsNothing,
        );
        // Named once for screen readers, in the app language.
        expect(
          find.bySemanticsLabel(arabic ? 'عدّاد' : '3addad'),
          findsOneWidget,
        );
      });
    }
  }

  testWidgets('a logo is not mirrored by right-to-left text', (tester) async {
    await pumpLogo(tester, const BrandWordmark(height: 40), language: 'ar');
    final wordmark = tester.getRect(find.byType(BrandWordmark));
    final mark = tester.getRect(find.byType(BrandMark));
    // The ع stays at the right end, where the SVG puts it.
    final expected = BrandLockupGeometry.arabic.markIn(wordmark);
    expect(mark.left, closeTo(expected.left, 0.01));
    expect(mark.right, closeTo(expected.right, 0.01));
  });

  for (final dark in [false, true]) {
    testWidgets('BrandAppIcon picks the ${dark ? 'dark' : 'light'} icon and '
        'keeps its size', (tester) async {
      await pumpLogo(
        tester,
        // A stretching parent, like a dialog's icon slot.
        const SizedBox(width: 300, height: 72, child: BrandAppIcon(size: 72)),
        dark: dark,
      );
      expect(assets(tester, find.byType(BrandAppIcon)), [
        BrandAssets.appIcon(dark ? Brightness.dark : Brightness.light),
      ]);
      expect(tester.getSize(find.byType(Image)), const Size(72, 72));
    });
  }

  test('every brand asset is bundled', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final asset in [
      BrandAssets.markLight,
      BrandAssets.markDark,
      BrandAssets.lettersEnLight,
      BrandAssets.lettersEnDark,
      BrandAssets.lettersArLight,
      BrandAssets.lettersArDark,
      BrandAssets.appIconLight,
      BrandAssets.appIconDark,
    ]) {
      final data = await rootBundle.load(asset);
      expect(data.lengthInBytes, greaterThan(0), reason: asset);
    }
  });

  testWidgets('precacheBrandImages puts the intro images in the cache', (
    tester,
  ) async {
    await tester.runAsync(precacheBrandImages);
    for (final asset in [BrandAssets.markLight, BrandAssets.lettersArDark]) {
      final key = await tester.runAsync(
        () => AssetImage(asset).obtainKey(ImageConfiguration.empty),
      );
      expect(PaintingBinding.instance.imageCache.containsKey(key!), isTrue);
    }
  });
}
