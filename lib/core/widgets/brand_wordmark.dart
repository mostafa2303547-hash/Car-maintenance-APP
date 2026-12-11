import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The 3addad logo (Ignition) assets, each in a light and a dark version.
/// Rendered from the design system's SVGs; the launcher icon and the
/// phone's launch screen are set separately (assets/icon/, android/).
abstract final class BrandAssets {
  /// The blue "3" alone.
  static const markLight = 'assets/brand/mark-3-light.png';
  static const markDark = 'assets/brand/mark-3-dark.png';

  /// The wordmark letters without the "3", cropped to the whole lockup:
  /// English "addad" and Arabic "داد" (the "3" turned round is its ع).
  static const lettersEnLight = 'assets/brand/letters-en-light.png';
  static const lettersEnDark = 'assets/brand/letters-en-dark.png';
  static const lettersArLight = 'assets/brand/letters-ar-light.png';
  static const lettersArDark = 'assets/brand/letters-ar-dark.png';

  /// The gauge app icon (blue in light, navy in dark).
  static const appIconLight = 'assets/brand/app-icon-light.png';
  static const appIconDark = 'assets/brand/app-icon-dark.png';

  static String mark(Brightness b) =>
      b == Brightness.dark ? markDark : markLight;

  static String appIcon(Brightness b) =>
      b == Brightness.dark ? appIconDark : appIconLight;

  static String letters(Brightness b, {required bool arabic}) => arabic
      ? (b == Brightness.dark ? lettersArDark : lettersArLight)
      : (b == Brightness.dark ? lettersEnDark : lettersEnLight);
}

/// Where the "3" sits in a lockup, as fractions of the lockup's box.
class BrandLockupGeometry {
  const BrandLockupGeometry({
    required this.aspectRatio,
    required this.mark,
    required this.mirrored,
  });

  /// Width / height of the whole lockup.
  final double aspectRatio;

  /// The "3", as fractions of the lockup's width and height.
  final Rect mark;

  /// True when the "3" is turned round (the Arabic ع).
  final bool mirrored;

  /// Measured from the SVGs when the PNGs were made.
  static const english = BrandLockupGeometry(
    aspectRatio: 5.2363,
    mark: Rect.fromLTWH(0, 0, 0.17411, 0.99284),
    mirrored: false,
  );
  static const arabic = BrandLockupGeometry(
    aspectRatio: 2.5233,
    mark: Rect.fromLTWH(0.69293, 0.15213, 0.30707, 0.84381),
    mirrored: true,
  );

  static BrandLockupGeometry of(BuildContext context) =>
      isArabic(context) ? arabic : english;

  static bool isArabic(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar';

  /// The "3"'s rectangle inside a lockup drawn in [box].
  Rect markIn(Rect box) => Rect.fromLTWH(
    box.left + mark.left * box.width,
    box.top + mark.top * box.height,
    mark.width * box.width,
    mark.height * box.height,
  );
}

/// The blue "3" in the current theme's version. [mirrored] turns it round,
/// as in the Arabic lockup.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    required this.width,
    required this.height,
    this.mirrored = false,
  });

  final double width;
  final double height;
  final bool mirrored;

  /// The "3"'s width to height ratio.
  static const aspectRatio = 129.68 / 141.58;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      BrandAssets.mark(Theme.of(context).brightness),
      width: width,
      height: height,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    return mirrored ? Transform.flip(flipX: true, child: image) : image;
  }
}

/// The full lockup: the "3" with "addad" in English, or with "داد" in
/// Arabic. The current theme picks the light or dark version. It is a logo,
/// so it is never mirrored by the text direction.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.height = 32});

  final double height;

  @override
  Widget build(BuildContext context) {
    final arabic = BrandLockupGeometry.isArabic(context);
    final geo = arabic
        ? BrandLockupGeometry.arabic
        : BrandLockupGeometry.english;
    final brightness = Theme.of(context).brightness;
    final width = height * geo.aspectRatio;
    final mark = geo.markIn(Rect.fromLTWH(0, 0, width, height));
    return Semantics(
      label: AppLocalizations.of(context)!.brandName,
      image: true,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          textDirection: TextDirection.ltr,
          children: [
            Positioned.fill(
              child: Image.asset(
                BrandAssets.letters(brightness, arabic: arabic),
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
            ),
            Positioned.fromRect(
              rect: mark,
              child: BrandMark(
                width: mark.width,
                height: mark.height,
                mirrored: geo.mirrored,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The gauge app icon in the current theme's version, rounded like an app
/// icon. Decorative: whatever is next to it says what it is.
class BrandAppIcon extends StatelessWidget {
  const BrandAppIcon({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    // Centred at its own size even where the parent stretches it (the
    // icon slot of a Material dialog).
    return ExcludeSemantics(
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: ClipRRect(
          // An app icon's corners are about 22% of its side.
          borderRadius: BorderRadius.circular(size * 0.225),
          child: Image.asset(
            BrandAssets.appIcon(Theme.of(context).brightness),
            width: size,
            height: size,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}

/// Decodes the intro's logo images into the image cache. main() awaits it
/// before runApp, so the first frame (which replaces the phone's launch
/// screen) already has the "3" and never shows a blank gap.
Future<void> precacheBrandImages() {
  return Future.wait([
    for (final asset in const [
      BrandAssets.markLight,
      BrandAssets.markDark,
      BrandAssets.lettersEnLight,
      BrandAssets.lettersEnDark,
      BrandAssets.lettersArLight,
      BrandAssets.lettersArDark,
    ])
      _decode(AssetImage(asset)),
  ]);
}

Future<void> _decode(ImageProvider provider) {
  final done = Completer<void>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (_, _) {
      stream.removeListener(listener);
      if (!done.isCompleted) done.complete();
    },
    onError: (_, _) {
      // A missing image only costs the hand-over; never block start-up.
      stream.removeListener(listener);
      if (!done.isCompleted) done.complete();
    },
  );
  stream.addListener(listener);
  return done.future;
}
