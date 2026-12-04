// MyCar spacing, radius and size tokens, from the design system's tokens.json.
import 'package:flutter/widgets.dart';

/// Spacing on a 4-point scale.
abstract final class AppSpace {
  /// Icon to its label inside a chip.
  static const double s1 = 4;

  /// Between chips; between a title and its secondary line.
  static const double s2 = 8;

  /// Between cards in a list; between grid tiles.
  static const double s3 = 12;

  /// Card padding; the screen side gutter (start and end).
  static const double s4 = 16;

  /// Between sections on a screen; dialog padding.
  static const double s6 = 24;

  /// Around an empty state; above the main action at the bottom of a form.
  static const double s8 = 32;

  /// The screen gutter, start and end.
  static const EdgeInsetsDirectional screen = EdgeInsetsDirectional.symmetric(
    horizontal: s4,
  );
}

/// Corner radii.
abstract final class AppRadius {
  /// Status chips, small tags.
  static const double sm = 8;

  /// Buttons, text fields, icon tiles, filter chips.
  static const double md = 12;

  /// Every card.
  static const double lg = 16;

  /// Dialogs and the top corners of bottom sheets.
  static const double xl = 24;

  /// Pills.
  static const double full = 999;
}

/// Fixed sizes.
abstract final class AppSize {
  /// Minimum tap target; button and text field height.
  static const double touch = 48;

  /// Icons in bars and rows.
  static const double icon = 24;

  /// Icons inside chips and buttons.
  static const double iconSmall = 18;

  /// The rounded square behind a category icon.
  static const double iconTile = 44;

  /// Bottom navigation bar height, before the safe area.
  static const double nav = 72;
}
