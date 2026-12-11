import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import 'platform.dart';

/// iOS 26 Liquid Glass: a blurred, tinted surface with a 1px light edge and
/// a soft shadow. With high contrast on it becomes a solid `surface` with a
/// `line` border.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.full)),
    this.padding = EdgeInsetsDirectional.zero,
    this.strong = false,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  /// Stronger blur, for alerts and sheets.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final solid = context.prefersSolidSurfaces;
    final sigma = strong ? AppBlur.glassStrong : AppBlur.glass;
    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: solid ? c.surface : c.glassFill,
        borderRadius: borderRadius,
        border: Border.all(color: solid ? c.line : c.glassStroke),
      ),
      child: Padding(padding: padding, child: child),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: c.glassShadow,
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: solid
            ? content
            : BackdropFilter(
                filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                child: content,
              ),
      ),
    );
  }
}
