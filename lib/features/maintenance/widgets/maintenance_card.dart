import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';

/// A tappable card in the module 2 look, like Home's cards:
/// - iOS 26: glass, radius 24 (content scrolls behind it).
/// - Android 12+: solid `surfaceHigh`, radius 24, no border, ripple.
class MaintenanceCard extends StatelessWidget {
  const MaintenanceCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsetsDirectional.all(AppSpace.s4),
  });

  final Widget child;

  /// Null makes the card not tappable.
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  static const _radius = BorderRadius.all(Radius.circular(AppRadius.xl));

  @override
  Widget build(BuildContext context) {
    final content = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: _radius,
        child: Padding(padding: padding, child: child),
      ),
    );
    if (context.isCupertino) {
      return GlassSurface(borderRadius: _radius, child: content);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surfaceHigh,
        borderRadius: _radius,
      ),
      child: ClipRRect(borderRadius: _radius, child: content),
    );
  }
}
