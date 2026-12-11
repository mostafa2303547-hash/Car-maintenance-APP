import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:provider/provider.dart';

import '../../../core/data/repositories.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/brand_wordmark.dart';
import '../../../l10n/app_localizations.dart';
import '../../cars/views/car_form_view.dart';
import '../controllers/splash_controller.dart';

/// The first screen (cold start only): the 3addad intro while the sign-in
/// state and the cars load, then Login, Verify email, "Add your first car"
/// or Home.
///
/// It follows the phone's light or dark setting, like the launch screen
/// before it (android/app/src/main/res, values-night), and its first frame
/// is the same picture: the "3" in its empty gauge track, so the hand-over
/// cannot be seen.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SplashController(
        context.read<AuthService>(),
        context.read<Repositories>().car,
      )..start(),
      child: const _SplashBody(),
    );
  }
}

/// The intro's timings, in ms on one 1750 ms timeline.
abstract final class SplashTimeline {
  static const total = 1750;
  static const handOff = 250;

  /// Reduce Motion: the finished lockup fades in.
  static const reducedFade = 200;
}

/// Sizes shared with the launch screen images (scripts render them from
/// the same numbers).
abstract final class SplashSizes {
  /// The empty gauge track: 160 across, a 3 wide line, open at the bottom.
  static const track = 160.0;
  static const trackLine = 3.0;

  /// The "3" at the start: 96 tall.
  static const markHeight = 96.0;

  /// The "3" in the finished lockup.
  static const lockupMarkHeight = 60.0;

  /// Space kept on each side of the lockup.
  static const sideMargin = 32.0;

  static const glow = 360.0;
}

class _SplashBody extends StatefulWidget {
  const _SplashBody();

  @override
  State<_SplashBody> createState() => _SplashBodyState();
}

class _SplashBodyState extends State<_SplashBody>
    with TickerProviderStateMixin {
  bool _navigated = false;
  bool _started = false;
  bool _buzzed = false;

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: SplashTimeline.total),
  );
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: SplashTimeline.handOff),
  );

  /// Only used with Reduce Motion.
  late final AnimationController _fadeIn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: SplashTimeline.reducedFade),
    value: 1,
  );

  static const _curve = Cubic(.2, .8, .2, 1);

  /// [from] to [to] ms on the timeline, eased, 0 to 1.
  double _beat(int from, int to) {
    final t = _intro.value * SplashTimeline.total;
    final x = ((t - from) / (to - from)).clamp(0.0, 1.0);
    return _curve.transform(x);
  }

  @override
  void initState() {
    super.initState();
    _intro.addListener(_buzzOnce);
    _intro.addStatusListener((_) => _maybeLeave());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.reduceMotion) {
      _intro.value = 1;
      _fadeIn.forward(from: 0);
    } else {
      _intro.forward();
    }
  }

  /// One light tap when the needle lights.
  void _buzzOnce() {
    if (_buzzed || _intro.value * SplashTimeline.total < 850) return;
    _buzzed = true;
    if (!context.reduceMotion) HapticFeedback.lightImpact();
  }

  @override
  void dispose() {
    _intro.dispose();
    _exit.dispose();
    _fadeIn.dispose();
    super.dispose();
  }

  /// Leaves once the intro has finished and the next screen is known; the
  /// lockup holds until then.
  void _maybeLeave() {
    if (_navigated || !mounted) return;
    final route = context.read<SplashController>().route;
    if (route == null || !_intro.isCompleted) return;
    _navigated = true;
    if (!context.reduceMotion) _exit.forward();
    _goTo(route);
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds when the next screen is known.
    final route = context.watch<SplashController>().route;
    if (route != null && !_navigated) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLeave());
    }

    // The phone's setting, not the app's: the launch screen before this
    // follows the phone too.
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Theme(
      data: dark ? AppTheme.dark : AppTheme.light,
      child: Builder(builder: _buildIntro),
    );
  }

  Widget _buildIntro(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final geo = BrandLockupGeometry.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: Semantics(
        label: l10n.brandName,
        image: true,
        child: ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, box) {
              final size = box.biggest;
              final centre = size.center(Offset.zero);
              final layout = _Layout(size, centre, geo);
              return AnimatedBuilder(
                animation: Listenable.merge([_intro, _exit, _fadeIn]),
                builder: (context, _) {
                  final exit = _curve.transform(_exit.value);
                  return Opacity(
                    opacity: (1 - exit) * _fadeIn.value,
                    child: Transform.scale(
                      scale: 1 - 0.06 * exit,
                      child: _frame(context, layout, c, dark, geo),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  /// One frame of the intro. A logo, so it is always laid out left to
  /// right; the Arabic lockup has its own shape instead.
  Widget _frame(
    BuildContext context,
    _Layout layout,
    AppColors c,
    bool dark,
    BrandLockupGeometry geo,
  ) {
    final fill = _beat(300, 850);
    final needle = _beat(850, 950);
    final pulse = _intro.value * SplashTimeline.total;
    final pulseT = ((pulse - 850) / 150).clamp(0.0, 1.0);
    final pulseScale = 1 + .07 * math.sin(math.pi * pulseT);
    final collapse = _beat(1000, 1450);
    final ring = 1 - _beat(1000, 1300);
    final letters = _beat(1000, 1750);
    final rise = _beat(1000, 1390);
    final tagline = _beat(1450, 1750);

    final mark = Rect.lerp(layout.markStart, layout.markEnd, collapse)!;
    final flip = geo.mirrored ? collapse : 0.0;
    final lockup = layout.lockup;
    final brightness = Theme.of(context).brightness;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          // Brand glow behind the gauge.
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: layout.centre,
              width: SplashSizes.glow,
              height: SplashSizes.glow,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    c.brand.withValues(alpha: (dark ? .42 : .18) * fill),
                    c.brand.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          // The gauge: track, progress, ticks and the needle dot.
          if (ring > 0)
            Positioned.fromRect(
              rect: Rect.fromCenter(
                center: layout.centre,
                width: SplashSizes.track,
                height: SplashSizes.track,
              ),
              child: Opacity(
                opacity: ring,
                child: Transform.scale(
                  scale: 0.6 + 0.4 * ring,
                  child: CustomPaint(
                    painter: SplashGaugePainter(
                      track: c.ink.withValues(alpha: dark ? .18 : .14),
                      progress: c.brandText,
                      fill: fill,
                      needle: needle,
                    ),
                  ),
                ),
              ),
            ),
          // "addad" / "داد" rolls up out of a mask, starting next to the 3.
          Positioned.fromRect(
            rect: lockup,
            child: ClipRect(
              clipper: _RevealClipper(letters, fromEnd: geo.mirrored),
              child: Transform.translate(
                offset: Offset(0, (1 - rise) * lockup.height),
                child: Image.asset(
                  BrandAssets.letters(brightness, arabic: geo.mirrored),
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          // The 3: pulses once, then shrinks and slides into the lockup
          // (turning round to become the Arabic ع).
          Positioned.fromRect(
            rect: mark,
            child: Transform.scale(
              scale: pulseScale,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.rotationY(math.pi * flip),
                child: BrandMark(width: mark.width, height: mark.height),
              ),
            ),
          ),
          // The tagline, in the app language.
          Positioned(
            left: SplashSizes.sideMargin,
            right: SplashSizes.sideMargin,
            top: lockup.bottom + 20,
            child: Opacity(
              opacity: tagline,
              child: Directionality(
                textDirection: Directionality.of(context),
                child: Text(
                  AppLocalizations.of(context)!.brandTagline,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: c.inkMuted),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _goTo(SplashRoute route) {
    final name = switch (route) {
      SplashRoute.login => AppRoutes.login,
      SplashRoute.verifyEmail => AppRoutes.verifyEmail,
      SplashRoute.addFirstCar => AppRoutes.carForm,
      SplashRoute.home => AppRoutes.main,
    };
    // The page comes from the app's own route table (tests swap some
    // screens there). It rises 24 while it fades in, as the lockup fades.
    final routes =
        context.findAncestorWidgetOfExactType<MaterialApp>()?.routes ??
        AppRoutes.routes;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder<void>(
        settings: RouteSettings(
          name: name,
          arguments: route == SplashRoute.addFirstCar
              ? const CarFormArgs(firstCar: true)
              : null,
        ),
        transitionDuration: context.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: SplashTimeline.handOff),
        pageBuilder: (context, _, _) => routes[name]!(context),
        transitionsBuilder: (_, animation, _, child) {
          final t = _curve.transform(animation.value);
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 24 * (1 - t)),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

/// Where everything sits on this screen.
class _Layout {
  _Layout(Size size, this.centre, BrandLockupGeometry geo) {
    markStart = Rect.fromCenter(
      center: centre,
      width: SplashSizes.markHeight * BrandMark.aspectRatio,
      height: SplashSizes.markHeight,
    );
    var height = SplashSizes.lockupMarkHeight / geo.mark.height;
    final maxWidth = size.width - 2 * SplashSizes.sideMargin;
    if (height * geo.aspectRatio > maxWidth) {
      height = maxWidth / geo.aspectRatio;
    }
    lockup = Rect.fromCenter(
      center: centre,
      width: height * geo.aspectRatio,
      height: height,
    );
    markEnd = geo.markIn(lockup);
  }

  final Offset centre;
  late final Rect markStart;
  late final Rect markEnd;
  late final Rect lockup;
}

/// Shows the first [fraction] of the box, from the left (English, next to
/// the 3) or from the right (Arabic, next to the ع).
class _RevealClipper extends CustomClipper<Rect> {
  _RevealClipper(this.fraction, {required this.fromEnd});

  final double fraction;
  final bool fromEnd;

  @override
  Rect getClip(Size size) {
    final w = size.width * fraction;
    return fromEnd
        ? Rect.fromLTWH(size.width - w, 0, w, size.height)
        : Rect.fromLTWH(0, 0, w, size.height);
  }

  @override
  bool shouldReclip(_RevealClipper old) =>
      old.fraction != fraction || old.fromEnd != fromEnd;
}

/// The intro's gauge: the empty track (as on the launch screen), then the
/// blue progress arc, 11 ticks and the needle dot.
class SplashGaugePainter extends CustomPainter {
  SplashGaugePainter({
    required this.track,
    required this.progress,
    required this.fill,
    required this.needle,
  });

  final Color track;
  final Color progress;

  /// 0 to 1: how far the progress arc has filled.
  final double fill;

  /// 0 to 1: the needle dot lighting.
  final double needle;

  /// Track: starts at 135 degrees and sweeps 270, open at the bottom.
  static const start = 135 * math.pi / 180;
  static const sweep = 270 * math.pi / 180;

  /// The progress arc's full sweep, the same as the app icon's.
  static const progressSweep = 223 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final r = size.width / 2 - SplashSizes.trackLine / 2;
    final rect = Rect.fromCircle(center: centre, radius: r);
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = SplashSizes.trackLine
        ..strokeCap = StrokeCap.round,
    );
    if (fill <= 0) return;
    final tick = Paint()
      ..color = track.withValues(alpha: track.a * fill)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 11; i++) {
      final a = start + sweep * i / 10;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(centre + dir * (r - 10), centre + dir * (r - 6), tick);
    }
    final end = progressSweep * fill;
    canvas.drawArc(
      rect,
      start,
      end,
      false,
      Paint()
        ..color = progress
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    if (needle > 0) {
      final a = start + end;
      canvas.drawCircle(
        centre + Offset(math.cos(a), math.sin(a)) * r,
        4 * needle,
        Paint()..color = progress,
      );
    }
  }

  @override
  bool shouldRepaint(SplashGaugePainter old) =>
      old.fill != fill ||
      old.needle != needle ||
      old.track != track ||
      old.progress != progress;
}
