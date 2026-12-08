import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../features/auth/views/forgot_password_view.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/sign_up_view.dart';
import '../../features/auth/views/splash_view.dart';
import '../../features/cars/views/car_form_view.dart';
import '../../features/cars/views/car_list_view.dart';
import '../../features/settings/views/widget_gallery_view.dart';
import '../../features/scan/views/scan_view.dart';
import '../../features/scan/testing/odometer_test_home_view.dart';
import 'main_shell.dart';

/// Route names for Navigator.pushNamed. Register a screen's builder in
/// [routes] when its task adds the screen.
abstract final class AppRoutes {
  // Auth (tasks 2.x)
  static const splash = '/splash';
  static const login = '/login';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';

  /// The 4-tab bottom bar: Home, Maintenance, Services, More.
  static const main = '/';

  // Cars
  static const carList = '/cars';
  static const carForm = '/cars/form';

  // Maintenance
  static const categoryParts = '/maintenance/category';
  static const categoryForm = '/maintenance/category-form';
  static const partForm = '/maintenance/part-form';
  static const partDetails = '/maintenance/part';
  static const reminders = '/maintenance/reminders';

  // Scan
  static const scan = '/scan';
  static const scanConfirm = '/scan/confirm';
  static const manualReading = '/scan/manual';

  // Services
  static const repairForm = '/repairs/form';
  static const spendingInsights = '/repairs/insights';
  static const shopForm = '/shops/form';

  /// Debug builds only: every shared widget in dark and light.
  static const widgetGallery = '/debug/widget-gallery';
  static const odometerTest = '/debug/odometer-test';

  static Map<String, WidgetBuilder> get routes => {
    splash: (_) => const SplashView(),
    login: (_) => const LoginView(),
    signUp: (_) => const SignUpView(),
    forgotPassword: (_) => const ForgotPasswordView(),
    main: (_) => const MainShell(),
    carList: (_) => const CarListView(),
    carForm: (_) => const CarFormView(),
    scan: (context) => ScanView(
      arguments: ModalRoute.of(context)!.settings.arguments as ScanRouteArguments,
    ),
    if (kDebugMode) widgetGallery: (_) => const WidgetGalleryView(),
    if (kDebugMode) odometerTest: (_) => const OdometerTestHomeView(),
  };
}
