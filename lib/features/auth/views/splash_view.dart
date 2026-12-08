import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/data/repositories.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/brand_wordmark.dart';
import '../../../l10n/app_localizations.dart';
import '../../cars/views/car_form_view.dart';
import '../controllers/splash_controller.dart';

/// The first screen: the 3addad logo while the sign-in state and the cars
/// load, then Login, "Add your first car" or Home.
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

class _SplashBody extends StatefulWidget {
  const _SplashBody();

  @override
  State<_SplashBody> createState() => _SplashBodyState();
}

class _SplashBodyState extends State<_SplashBody>
    with SingleTickerProviderStateMixin {
  bool _navigated = false;
  bool _started = false;

  /// The whole logo animation; fits in the controller's minimum delay.
  late final AnimationController _logo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  // The "3" clicks like a needle hitting its mark...
  late final Animation<double> _popScale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.14), weight: 8),
    TweenSequenceItem(tween: Tween(begin: 1.14, end: 0.96), weight: 7),
    TweenSequenceItem(tween: Tween(begin: 0.96, end: 1.0), weight: 6),
  ]).animate(CurvedAnimation(parent: _logo, curve: _popInterval));
  late final Animation<double> _popTurn = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: -6.0), weight: 8),
    TweenSequenceItem(tween: Tween(begin: -6.0, end: 2.0), weight: 7),
    TweenSequenceItem(tween: Tween(begin: 2.0, end: 0.0), weight: 6),
  ]).animate(CurvedAnimation(parent: _logo, curve: _popInterval));

  // ...then "addad" slides out of it.
  late final Animation<double> _reveal = CurvedAnimation(
    parent: _logo,
    curve: const Interval(0.4, 0.9, curve: Curves.easeOutCubic),
  );

  static const _popInterval = Interval(0.1, 0.45);
  static const _height = 80.0;
  static const _threeWidth = 72.0;
  static const _addadWidth = 237.0;
  static const _gap = 6.0;
  static const _slide = 60.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Reduce Motion: show the finished logo straight away.
    if (context.reduceMotion) {
      _logo.value = 1;
    } else {
      _logo.forward();
    }
  }

  @override
  void dispose() {
    _logo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = context.watch<SplashController>().route;
    if (route != null && !_navigated) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _goTo(route);
      });
    }

    // Always the dark navy, the same as the phone's launch screen before
    // Flutter starts (android/app/src/main/res, ios LaunchScreen), so the
    // hand-over is seamless in light mode too.
    return Theme(
      data: AppTheme.dark,
      child: Scaffold(
        // Centred on the whole screen, like the launch screen's "3"; the logo
        // never comes near the edges.
        body: SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: Semantics(
              label: AppLocalizations.of(context)!.brandName,
              image: true,
              child: ExcludeSemantics(
                // A logo: never mirrored in Arabic.
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: FittedBox(
                    child: AnimatedBuilder(
                      animation: _logo,
                      builder: (context, _) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.rotate(
                            angle: _popTurn.value * math.pi / 180,
                            child: Transform.scale(
                              scale: _popScale.value,
                              child: Image.asset(
                                BrandAssets.splashThree,
                                width: _threeWidth,
                                height: _height,
                                filterQuality: FilterQuality.medium,
                              ),
                            ),
                          ),
                          ClipRect(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              widthFactor: _reveal.value,
                              child: Opacity(
                                opacity: _reveal.value,
                                child: Transform.translate(
                                  offset: Offset(
                                    -_slide * (1 - _reveal.value),
                                    0,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: _gap),
                                    child: Image.asset(
                                      BrandAssets.splashAddadDark,
                                      width: _addadWidth,
                                      height: _height,
                                      filterQuality: FilterQuality.medium,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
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
    // Fades into the first screen instead of sliding. The page comes from
    // the app's own route table (tests swap some screens there).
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
            : const Duration(milliseconds: 400),
        pageBuilder: (context, _, _) => routes[name]!(context),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }
}
