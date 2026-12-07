// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MyCar';

  @override
  String get otherLanguageName => 'العربية';

  @override
  String get navHome => 'Home';

  @override
  String get navMaintenance => 'Maintenance';

  @override
  String get navServices => 'Services';

  @override
  String get navMore => 'More';

  @override
  String get tabRepairs => 'Repairs';

  @override
  String get tabShops => 'Shops';

  @override
  String get statusNotYetDue => 'Not yet due';

  @override
  String get statusApproaching => 'Approaching';

  @override
  String get statusDue => 'Due';

  @override
  String get statusNoParts => 'No parts yet';

  @override
  String get categoryOilFilter => 'Oil & Filter';

  @override
  String get categoryTyres => 'Tyres';

  @override
  String get categoryBrakes => 'Braking System';

  @override
  String get categoryMotorService => 'Motor Service';

  @override
  String get categorySuspension => 'Suspension';

  @override
  String get categoryElectricalAc => 'Electrical & A/C';

  @override
  String get categoryOther => 'Other';

  @override
  String get emptyCarTitle => 'Add your first car';

  @override
  String get emptyCarMessage => 'Enter its name and current odometer.';

  @override
  String get addCar => 'Add car';

  @override
  String get emptyPartsTitle => 'No parts yet';

  @override
  String get emptyPartsMessage => 'Add the parts you track in each category.';

  @override
  String get addPart => 'Add part';

  @override
  String get emptyRepairsTitle => 'No repairs yet';

  @override
  String get emptyRepairsMessage =>
      'Log a repair to see what you spend on this car.';

  @override
  String get addRepair => 'Add repair';

  @override
  String get emptyShopsTitle => 'No shops yet';

  @override
  String get emptyShopsMessage =>
      'Save the workshops you use, with a Maps link.';

  @override
  String get addShop => 'Add shop';

  @override
  String get seeAll => 'See all';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get galleryTitle => 'Widget gallery';

  @override
  String get galleryStatusChips => 'Status chips';

  @override
  String get galleryCategoryIcons => 'Category icons';

  @override
  String get galleryEmptyState => 'Empty state';

  @override
  String get errorFieldRequired => 'This field is required';

  @override
  String get errorEmailInvalid => 'Enter a valid email';

  @override
  String get errorPasswordShort => 'Use at least 6 characters';

  @override
  String get errorPasswordsDontMatch => 'Passwords don\'t match';

  @override
  String get authErrorInvalidEmail => 'This email address is not valid.';

  @override
  String get authErrorWrongCredentials => 'Wrong email or password.';

  @override
  String get authErrorEmailInUse =>
      'An account with this email already exists.';

  @override
  String get authErrorWeakPassword =>
      'This password is too weak. Try a longer one.';

  @override
  String get authErrorNetwork =>
      'No internet connection. Check it and try again.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get authErrorRequiresRecentLogin =>
      'For your security, log in again and retry.';

  @override
  String get authErrorUnknown => 'Something went wrong. Try again.';

  @override
  String get splashTagline => 'Your car\'s maintenance, on time.';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Log in to follow your car\'s maintenance.';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldConfirmPassword => 'Confirm password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginButton => 'Log in';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get noAccountPrompt => 'Don\'t have an account?';

  @override
  String get createAccountLink => 'Create account';

  @override
  String get signUpTitle => 'Create your account';

  @override
  String get signUpSubtitle =>
      'Add your car and get a reminder before each part is due.';

  @override
  String get signUpButton => 'Create account';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get loginLink => 'Log in';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordMessage =>
      'Enter your email and we\'ll send you a link to set a new password.';

  @override
  String get sendResetLinkButton => 'Send reset link';

  @override
  String get resetSentTitle => 'Check your email';

  @override
  String resetSentMessage(String email) {
    return 'If an account exists for $email, we\'ve sent it a link to reset the password.';
  }

  @override
  String get backToLogin => 'Back to log in';
}
