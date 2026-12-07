import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// The 3addad logo assets, dark and light.
abstract final class BrandAssets {
  static const wordmarkDark = 'assets/brand/wordmark-3addad-dark.png';
  static const wordmarkLight = 'assets/brand/wordmark-3addad-light.png';
  static const splashThree = 'assets/brand/splash-3.png';
  static const splashAddadDark = 'assets/brand/splash-addad-dark.png';
  static const splashAddadLight = 'assets/brand/splash-addad-light.png';

  /// The 3addad app icon, for About. The launcher icon is set separately
  /// (assets/icon/).
  static const appIcon = 'assets/brand/app-icon.png';
}

/// The full "3addad" wordmark in the current theme's version. It is a logo,
/// so it never mirrors in Arabic.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.height = 36});

  final double height;

  /// The asset's width to height ratio (597 x 154).
  static const aspectRatio = 597 / 154;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      dark ? BrandAssets.wordmarkDark : BrandAssets.wordmarkLight,
      height: height,
      width: height * aspectRatio,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: AppLocalizations.of(context)!.brandName,
    );
  }
}
