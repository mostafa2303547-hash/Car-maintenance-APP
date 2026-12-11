import 'package:material_ui/material_ui.dart';

/// Which look a widget takes. The same colours, type and spacing on both;
/// only surfaces, shapes and motion change.
///
/// Read from `Theme.of(context).platform`, never from `dart:io`, so the iOS
/// look can be previewed on an Android emulator: press `o` in the
/// `flutter run` terminal (or set `debugDefaultTargetPlatformOverride`).
extension AdaptivePlatform on BuildContext {
  /// True for the iOS 26 Liquid Glass look (iOS and macOS).
  bool get isCupertino => switch (Theme.of(this).platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => true,
    _ => false,
  };

  /// High contrast is on: glass falls back to a solid surface. Flutter has
  /// no separate Reduce Transparency flag, so this is the closest signal.
  bool get prefersSolidSurfaces => MediaQuery.highContrastOf(this);

  /// Reduce Motion is on: skip or shorten animations.
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}
