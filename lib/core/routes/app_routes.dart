import 'package:material_ui/material_ui.dart';

import '../../features/auth/views/forgot_password_view.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/sign_up_view.dart';
import '../../features/auth/views/splash_view.dart';
import '../../features/auth/views/verify_email_view.dart';
import '../../features/cars/views/car_form_view.dart';
import '../../features/cars/views/car_list_view.dart';
import '../../features/maintenance/views/part_details_view.dart';
import '../../features/maintenance/views/part_form_view.dart';
import '../../features/maintenance/views/reminders_view.dart';
import '../../features/scan/views/scan_view.dart';
import '../../features/repairs/views/repair_form_view.dart';
import '../../features/settings/views/delete_account_view.dart';
import '../../features/shops/views/shop_form_view.dart';
import 'main_shell.dart';

/// Route names for Navigator.pushNamed. Register a screen's builder in
/// [routes] when its task adds the screen.
abstract final class AppRoutes {
  // Auth (tasks 2.x)
  static const splash = '/splash';
  static const login = '/login';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';

  /// The 4-tab bottom bar: Home, Maintenance, Services, More.
  static const main = '/';

  // Settings
  static const deleteAccount = '/settings/delete-account';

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

  static Map<String, WidgetBuilder> get routes => {
    splash: (_) => const SplashView(),
    login: (_) => const LoginView(),
    signUp: (_) => const SignUpView(),
    forgotPassword: (_) => const ForgotPasswordView(),
    verifyEmail: (_) => const VerifyEmailView(),
    deleteAccount: (_) => const DeleteAccountView(),
    main: (_) => const MainShell(),
    carList: (_) => const CarListView(),
    carForm: (_) => const CarFormView(),
    reminders: (_) => const RemindersView(),
    partDetails: (_) => const PartDetailsView(),
    partForm: (_) => const PartFormView(),
    scan: (_) => const ScanView(),
    repairForm: (_) => const RepairFormView(),
    shopForm: (_) => const ShopFormView(),
  };
}
