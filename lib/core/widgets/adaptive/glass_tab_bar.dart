import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_tokens.dart';
import 'glass.dart';
import 'platform.dart';

/// One tab of [GlassTabBar].
class GlassTabItem {
  const GlassTabItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// The iOS 26 floating Liquid Glass tab bar with its "loupe": the selected
/// tab sits on a glass platter; touching the bar lifts it into a bigger
/// lens that follows the finger, magnifies what is under it, stretches past
/// the ends and snaps to the nearest tab with a spring.
///
/// Numbers follow Apple's tab bar (and the team's v7 prototype): 62 capsule,
/// row inset 9/4, platter slot + 8.3 by 54, lifted lens 97x73 over 77x54,
/// bar swells 4.2% while held, overscroll stretch up to 12, the lens
/// flattens with speed (0.51 v / (v + 600)), springs follow 0.15 s, settle
/// 0.5 s with bounce 0.3, smooth 0.3 s; icons in the lens grow 10%.
///
/// Flutter has no refraction filter without a new package, so the lens is
/// approximated: a light blur, a tinted fill, a rim highlight and a 10%
/// magnified copy of the icons under it.
///
/// Reduce Motion: no lift or springs, the platter jumps. High contrast:
/// solid surfaces.
class GlassTabBar extends StatefulWidget {
  const GlassTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.minimized = false,
  });

  final List<GlassTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Shrinks the bar while the page scrolls down.
  final bool minimized;

  static const height = 62.0;
  static const rowInsetH = 9.0;
  static const rowInsetV = 4.0;
  static const platterExtra = 8.3;
  static const platterHeight = 54.0;
  static const liftScaleX = 97 / 77;
  static const liftScaleY = 73 / 54;
  static const swell = 0.042;
  static const maxStretch = 12.0;
  static const iconGrow = 0.10;
  static const minimizedScale = 0.86;

  @override
  State<GlassTabBar> createState() => _GlassTabBarState();
}

/// A spring from a duration and a bounce, as SwiftUI defines them.
SpringDescription _spring(double duration, double bounce) {
  final stiffness = math.pow(2 * math.pi / duration, 2).toDouble();
  final damping = 4 * math.pi * (1 - bounce) / duration;
  return SpringDescription(mass: 1, stiffness: stiffness, damping: damping);
}

final _followSpring = _spring(0.15, 0);
final _settleSpring = _spring(0.5, 0.3);
final _smoothSpring = _spring(0.3, 0);

class _GlassTabBarState extends State<GlassTabBar>
    with TickerProviderStateMixin {
  late final AnimationController _x = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _lift = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _stretch = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _shrink = AnimationController.unbounded(
    vsync: this,
  );

  double _width = 0;
  bool _placed = false;
  bool _held = false;
  int? _hover;

  int get _count => widget.items.length;

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  double get _slot => (_width - 2 * GlassTabBar.rowInsetH) / _count;

  int _visual(int index) => _rtl ? _count - 1 - index : index;

  double _center(int index) =>
      GlassTabBar.rowInsetH + _slot * (_visual(index) + 0.5);

  int _indexAt(double x) {
    final visual = ((x - GlassTabBar.rowInsetH) / _slot).floor().clamp(
      0,
      _count - 1,
    );
    return _rtl ? _count - 1 - visual : visual;
  }

  void _animate(
    AnimationController controller,
    SpringDescription spring,
    double target,
  ) {
    if (context.reduceMotion) {
      controller.value = target;
      return;
    }
    controller.animateWith(
      SpringSimulation(spring, controller.value, target, controller.velocity),
    );
  }

  @override
  void didUpdateWidget(GlassTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex && !_held && _placed) {
      _animate(_x, _settleSpring, _center(widget.selectedIndex));
    }
    if (oldWidget.minimized != widget.minimized) {
      _animate(_shrink, _smoothSpring, widget.minimized ? 1 : 0);
    }
  }

  void _down(PointerDownEvent event) {
    _held = true;
    _hover = _indexAt(event.localPosition.dx);
    if (!context.reduceMotion) _animate(_lift, _smoothSpring, 1);
    _follow(event.localPosition.dx);
  }

  void _move(PointerMoveEvent event) {
    if (!_held) return;
    final index = _indexAt(event.localPosition.dx);
    if (index != _hover) {
      HapticFeedback.selectionClick();
      setState(() => _hover = index);
    }
    _follow(event.localPosition.dx);
  }

  /// Moves the lens under the finger, rubber-banding past the first and
  /// last tab.
  void _follow(double fingerX) {
    if (context.reduceMotion) return;
    final first = _center(0);
    final last = _center(_count - 1);
    final low = math.min(first, last);
    final high = math.max(first, last);
    final over = fingerX < low
        ? fingerX - low
        : (fingerX > high ? fingerX - high : 0.0);
    final stretch =
        over.sign *
        GlassTabBar.maxStretch *
        (1 - math.exp(-over.abs() / (GlassTabBar.maxStretch * 3)));
    _stretch.value = stretch;
    _animate(_x, _followSpring, fingerX.clamp(low, high));
  }

  void _up(PointerUpEvent event) => _release(_indexAt(event.localPosition.dx));

  void _cancel(PointerCancelEvent event) => _release(widget.selectedIndex);

  void _release(int index) {
    if (!_held) return;
    _held = false;
    setState(() => _hover = null);
    _animate(_x, _settleSpring, _center(index));
    _animate(_stretch, _smoothSpring, 0);
    _animate(_lift, _smoothSpring, 0);
    if (index != widget.selectedIndex) widget.onSelected(index);
  }

  @override
  void dispose() {
    _x.dispose();
    _lift.dispose();
    _stretch.dispose();
    _shrink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width != _width) {
          _width = width;
          final target = _center(widget.selectedIndex);
          if (!_placed) {
            _x.value = target;
            _shrink.value = widget.minimized ? 1 : 0;
            _placed = true;
          } else {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && !_held) _x.value = _center(widget.selectedIndex);
            });
          }
        }
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: _up,
          onPointerCancel: _cancel,
          child: AnimatedBuilder(
            animation: Listenable.merge([_x, _lift, _stretch, _shrink]),
            builder: (context, _) => _paint(context),
          ),
        );
      },
    );
  }

  Widget _paint(BuildContext context) {
    final c = context.colors;
    final solid = context.prefersSolidSurfaces;
    final lift = _lift.value.clamp(0.0, 1.0);
    final shrink = _shrink.value.clamp(0.0, 1.0);
    final x = _x.value;
    final stretch = _stretch.value;
    final active = _hover ?? widget.selectedIndex;

    // The lens flattens and widens with speed.
    final speed = _x.velocity.abs();
    final flatten = 0.51 * speed / (speed + 600);

    final platterW = _slot + GlassTabBar.platterExtra;
    final lensW =
        _lerp(platterW, platterW * GlassTabBar.liftScaleX, lift) *
            (1 + flatten * 0.3) +
        stretch.abs();
    final lensH =
        _lerp(
          GlassTabBar.platterHeight,
          GlassTabBar.platterHeight * GlassTabBar.liftScaleY,
          lift,
        ) *
        (1 - flatten * 0.3);
    final lensCx = x + stretch / 2;
    const midY = GlassTabBar.height / 2;
    final lensRect = Rect.fromCenter(
      center: Offset(lensCx, midY),
      width: lensW,
      height: lensH,
    );

    Widget row({required double grow, required bool semantics}) => Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: GlassTabBar.rowInsetH,
        vertical: GlassTabBar.rowInsetV,
      ),
      child: Row(
        children: [
          for (var i = 0; i < _count; i++)
            Expanded(
              child: _TabItem(
                item: widget.items[i],
                selected: i == active,
                grow: grow,
                semantics: semantics,
                onTap: () => widget.onSelected(i),
                isCurrent: i == widget.selectedIndex,
              ),
            ),
        ],
      ),
    );

    final scale =
        (1 + GlassTabBar.swell * lift) *
        (1 - (1 - GlassTabBar.minimizedScale) * shrink);

    return Transform.scale(
      scale: scale,
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        height: GlassTabBar.height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned.fill(child: GlassSurface(child: SizedBox())),
            // The resting platter behind the selected tab.
            if (lift < 0.99)
              Positioned.fromRect(
                rect: Rect.fromCenter(
                  center: Offset(x, midY),
                  width: platterW,
                  height: GlassTabBar.platterHeight,
                ),
                child: Opacity(
                  opacity: 1 - lift,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: solid ? c.surfaceHigh : c.glassSelect,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ),
            Positioned.fill(child: row(grow: 0, semantics: true)),
            // The lifted lens.
            if (lift > 0.01)
              Positioned.fromRect(
                rect: lensRect,
                child: Opacity(
                  opacity: lift,
                  child: _Lens(
                    solid: solid,
                    child: OverflowBox(
                      alignment: Alignment.topLeft,
                      minWidth: _width,
                      maxWidth: _width,
                      minHeight: GlassTabBar.height,
                      maxHeight: GlassTabBar.height,
                      child: Transform.translate(
                        offset: -lensRect.topLeft,
                        child: Transform.scale(
                          scale: 1 + GlassTabBar.iconGrow,
                          alignment: Alignment.topLeft,
                          origin: Offset(lensCx, midY),
                          child: SizedBox(
                            width: _width,
                            height: GlassTabBar.height,
                            child: ExcludeSemantics(
                              child: row(grow: 0, semantics: false),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}

/// The lifted lens: clipped capsule with a light blur, a tint, a rim
/// highlight and a shadow.
class _Lens extends StatelessWidget {
  const _Lens({required this.solid, required this.child});

  final bool solid;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final content = DecoratedBox(
      decoration: ShapeDecoration(
        color: solid ? c.surfaceHigh : c.glassFill,
        shape: const StadiumBorder(),
      ),
      child: ClipRect(child: child),
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        shadows: [
          BoxShadow(
            color: c.glassShadow,
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: _RimPainter(
          light: solid ? c.line : c.glassStroke,
          strong: solid ? c.lineStrong : c.ink.withValues(alpha: 0.45),
        ),
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: StadiumBorder()),
          child: solid
              ? content
              : BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: content,
                ),
        ),
      ),
    );
  }
}

/// A 1px edge that is brighter on top and fades towards the bottom, so the
/// lens reads as a curved piece of glass.
class _RimPainter extends CustomPainter {
  const _RimPainter({required this.light, required this.strong});

  final Color light;
  final Color strong;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.5),
      Radius.circular(size.height / 2),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          strong,
          light,
          light.withValues(alpha: 0),
          strong.withValues(alpha: 0.4),
        ],
        stops: const [0, 0.35, 0.7, 1],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.light != light || old.strong != strong;
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.item,
    required this.selected,
    required this.isCurrent,
    required this.grow,
    required this.semantics,
    required this.onTap,
  });

  final GlassTabItem item;

  /// Coloured: the current tab, or the one under the finger.
  final bool selected;

  /// The tab that is open, for screen readers.
  final bool isCurrent;
  final double grow;
  final bool semantics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.brandText : c.ink;
    final visual = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          selected ? item.selectedIcon : item.icon,
          size: AppSize.icon * (1 + grow),
          color: color,
        ),
        const SizedBox(height: 2),
        Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
          style: AppText.iosTabLabel.copyWith(color: color),
        ),
      ],
    );
    if (!semantics) return visual;
    return Semantics(
      container: true,
      button: true,
      selected: isCurrent,
      label: item.label,
      onTap: onTap,
      child: ExcludeSemantics(child: visual),
    );
  }
}
