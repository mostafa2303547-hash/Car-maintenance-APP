import 'package:material_ui/material_ui.dart';

/// The app's scrolling, set on MaterialApp.scrollBehavior.
///
/// Material 3 on Android 12+ stretches a list's content when it is pulled
/// past its end (StretchingOverscrollIndicator). That stretch distorts every
/// screen, so on Android lists simply stop at their ends (clamping, no
/// stretch and no glow). iOS keeps its usual bounce.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => switch (getPlatform(
    context,
  )) {
    TargetPlatform.iOS || TargetPlatform.macOS => const BouncingScrollPhysics(),
    _ => const ClampingScrollPhysics(),
  };
}
