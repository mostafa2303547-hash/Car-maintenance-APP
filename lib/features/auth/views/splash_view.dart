import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/data/repositories.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/splash_controller.dart';

/// The first screen: the app's name while the sign-in state and the cars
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

class _SplashBodyState extends State<_SplashBody> {
  bool _navigated = false;

  static const _logoSize = 96.0;
  static const _logoIconSize = 56.0;

  @override
  Widget build(BuildContext context) {
    final route = context.watch<SplashController>().route;
    if (route != null && !_navigated) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _goTo(route);
      });
    }

    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: AppSpace.screen,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: _logoSize,
                  height: _logoSize,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Icon(
                    Icons.directions_car_rounded,
                    size: _logoIconSize,
                    color: scheme.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpace.s6),
                Text(l10n.appTitle, style: textTheme.headlineLarge),
                const SizedBox(height: AppSpace.s2),
                Text(
                  l10n.splashTagline,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: context.colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.s8),
                const SizedBox.square(
                  dimension: AppSize.icon,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _goTo(SplashRoute route) {
    final name = switch (route) {
      SplashRoute.login => AppRoutes.login,
      // TODO(2.3): go to the car form ("Add your first car") once it exists.
      SplashRoute.addFirstCar => AppRoutes.main,
      SplashRoute.home => AppRoutes.main,
    };
    Navigator.pushReplacementNamed(context, name);
  }
}
