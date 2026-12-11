// MyCar type scale, from the design system's tokens.json. One family: Cairo.
import 'package:material_ui/material_ui.dart';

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

  // Platform titles and sizes. Only the adaptive widgets in
  // core/widgets/adaptive read these; screens use those widgets.

  /// iOS 26: large title at the top of a screen.
  static const iosLargeTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 34,
    height: 44 / 34,
    fontWeight: FontWeight.w700,
  );

  /// iOS 26: centred title in a glass top bar and sheet titles.
  static const iosInlineTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w600,
  );

  /// iOS 26: list rows, field input and the subtitle under a large title.
  static const iosBody = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    height: 26 / 17,
    fontWeight: FontWeight.w400,
  );

  /// iOS 26: the label above a text field.
  static const iosFieldLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
  );

  /// iOS 26: capsule button labels.
  static const iosButton = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w600,
  );

  /// iOS 26: text buttons and links.
  static const iosLink = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
  );

  /// iOS 26: tab labels in the floating glass tab bar.
  static const iosTabLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w600,
  );

  /// Android 12+: title of a screen (large flexible top bar).
  static const m3HeadlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
  );

  /// Android 12+: main button labels.
  static const m3Button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
  );
}
