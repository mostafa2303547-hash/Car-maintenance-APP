// MyCar type scale, from the design system's tokens.json. One family: Cairo.
import 'package:flutter/material.dart';

abstract final class AppText {
  static const String fontFamily = 'Cairo';

  /// The eight styles, mapped onto Material's TextTheme.
  /// Screens read them with `Theme.of(context).textTheme`.
  static TextTheme textTheme(Color ink) {
    return TextTheme(
      // display: the odometer number only.
      displaySmall: const TextStyle(
        fontSize: 40,
        height: 48 / 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      // headline: screen titles, empty-state titles.
      headlineSmall: const TextStyle(
        fontSize: 24,
        height: 34 / 24,
        fontWeight: FontWeight.w700,
      ),
      // title: app bar, card and dialog titles.
      titleLarge: const TextStyle(
        fontSize: 18,
        height: 28 / 18,
        fontWeight: FontWeight.w700,
      ),
      // title-sm: list item names (parts, repairs, shops).
      titleMedium: const TextStyle(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: const TextStyle(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
      ),
      // body: body text and field input.
      bodyLarge: const TextStyle(
        fontSize: 16,
        height: 26 / 16,
        fontWeight: FontWeight.w400,
      ),
      // body-sm: secondary lines, helper and error text.
      bodyMedium: const TextStyle(
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: const TextStyle(
        fontSize: 12,
        height: 18 / 12,
        fontWeight: FontWeight.w400,
      ),
      // label: buttons, chips, tabs.
      labelLarge: const TextStyle(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: const TextStyle(
        fontSize: 12,
        height: 18 / 12,
        fontWeight: FontWeight.w600,
      ),
      // caption: nav labels, status chips, metadata.
      labelSmall: const TextStyle(
        fontSize: 12,
        height: 18 / 12,
        fontWeight: FontWeight.w500,
      ),
    ).apply(fontFamily: fontFamily, bodyColor: ink, displayColor: ink);
  }
}
