// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String verifyEmailMessage(String email) {
    return 'We sent a link to $email. Open it, then come back and tap I\'ve verified.';
  }

  @override
  String get verifyEmailSpamHint => 'Can\'t find it? Check your spam folder.';

  @override
  String get verifyEmailDone => 'I\'ve verified';

  @override
  String get verifyEmailNotYet =>
      'Your email isn\'t verified yet. Open the link in the email first.';

  @override
  String get verifyEmailSent => 'Email sent again.';

  @override
  String get resendEmail => 'Resend email';

  @override
  String resendEmailIn(String time) {
    return 'Resend email in $time';
  }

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
  String get errorFieldRequired => 'This field is required.';

  @override
  String get errorEmailInvalid => 'Enter a valid email address.';

  @override
  String errorPasswordShort(int count) {
    return 'Use at least $count characters.';
  }

  @override
  String get errorPasswordsDontMatch => 'Passwords don\'t match.';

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
  String get brandName => '3addad';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Log in to see your car\'s maintenance.';

  @override
  String get fieldName => 'Username';

  @override
  String get fieldEmail => 'Email';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldConfirmPassword => 'Confirm password';

  @override
  String passwordHelper(int min, int max) {
    return '$min to $max characters: English letters, numbers, symbols like !@#\$% and spaces.';
  }

  @override
  String errorPasswordLong(int count) {
    return 'Use at most $count characters.';
  }

  @override
  String get errorPasswordCharacters =>
      'Use English letters, numbers, symbols and spaces only.';

  @override
  String get errorPasswordCommon =>
      'This password is too common. Choose another one.';

  @override
  String get errorPasswordRepeated => 'Don\'t use one character repeated.';

  @override
  String get errorPasswordSequence =>
      'Don\'t use a simple sequence like abcdefgh or 12345678.';

  @override
  String get errorPasswordHasEmail =>
      'Don\'t put your email name in the password.';

  @override
  String get passwordStrengthLabel => 'Password strength';

  @override
  String get passwordStrengthWeak => 'Weak';

  @override
  String get passwordStrengthFair => 'Fair';

  @override
  String get passwordStrengthGood => 'Good';

  @override
  String get passwordStrengthStrong => 'Strong';

  @override
  String get passwordMixTip => 'A mix makes it stronger (optional):';

  @override
  String get passwordMixUppercase => 'Uppercase A-Z';

  @override
  String get passwordMixLowercase => 'Lowercase a-z';

  @override
  String get passwordMixNumber => 'Number 0-9';

  @override
  String get passwordMixSymbol => 'Symbol !@#';

  @override
  String passwordLongerTip(int count) {
    return 'Tip: $count or more characters makes it stronger.';
  }

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginButton => 'Log in';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get noAccountPrompt => 'New to 3addad?';

  @override
  String get createAccountLink => 'Create account';

  @override
  String get signUpTitle => 'Create account';

  @override
  String get signUpSubtitle => 'Then add your first car.';

  @override
  String get signUpButton => 'Create account';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get loginLink => 'Log in';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordMessage =>
      'Enter your email and we\'ll send you a link to set a new password.';

  @override
  String get sendResetLinkButton => 'Send reset link';

  @override
  String get resetLinkSent => 'Link sent. Check your email.';

  @override
  String get resetSpamHint => 'Didn\'t get the email? Check your spam folder.';

  @override
  String resendLinkIn(String time) {
    return 'Resend link in $time';
  }

  @override
  String get resendLink => 'Resend link';

  @override
  String get carFormAddTitle => 'Add car';

  @override
  String get carFormEditTitle => 'Edit car';

  @override
  String get carFormIntro =>
      '3addad uses these to tell you when each part is due.';

  @override
  String get fieldCarName => 'Car name and model';

  @override
  String get fieldOdometer => 'Current odometer (km)';

  @override
  String get fieldWeeklyKm => 'Average km per week';

  @override
  String get weeklyKmHelper => 'Used to predict the date each part is due.';

  @override
  String get odometerReadOnlyHelper =>
      'Changes only when you save a new reading.';

  @override
  String get saveCarButton => 'Save car';

  @override
  String get saveTooltip => 'Save';

  @override
  String get carSaved => 'Car saved';

  @override
  String get errorWholeKm => 'Enter a whole number of km.';

  @override
  String get errorOdometerRange => 'Enter 0 to 999,999 km.';

  @override
  String get errorWeeklyKmRange => 'Enter 0 to 5,000 km.';

  @override
  String get myCarsTitle => 'My cars';

  @override
  String kmValue(String km) {
    return '$km km';
  }

  @override
  String get editCarTooltip => 'Edit car';

  @override
  String get deleteCarTooltip => 'Delete car';

  @override
  String deleteCarTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteCarMessage =>
      'Its parts, readings and repairs are deleted too. This can\'t be undone.';

  @override
  String get deleteButton => 'Delete';

  @override
  String get carDeleted => 'Car deleted';

  @override
  String get carDeleteFailed => 'Couldn\'t delete the car. Try again.';

  @override
  String get switchCarTooltip => 'Switch car';

  @override
  String get manageCars => 'Edit cars';

  @override
  String get selectedCar => 'Selected';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get profileSubtitle => 'Your name and email';

  @override
  String get editNameTitle => 'Your name';

  @override
  String carsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cars',
      one: '1 car',
      zero: 'No cars',
    );
    return '$_temp0';
  }

  @override
  String get weeklyKmTitle => 'Km per week';

  @override
  String get notSet => 'Not set';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameAr => 'العربية';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsSubtitle => 'Reminders before parts are due';

  @override
  String get notificationsBlocked => 'Off in your phone\'s settings';

  @override
  String get notificationsBlockedTitle => 'Notifications are off';

  @override
  String get notificationsBlockedMessage =>
      'Allow notifications for 3addad in your phone\'s settings to get reminders.';

  @override
  String get openSettingsButton => 'Open settings';

  @override
  String get notificationsDenied => 'Notifications stay off.';

  @override
  String get aboutTitle => 'About 3addad';

  @override
  String aboutMessage(String version) {
    return 'Version $version. Tracks your car\'s maintenance by kilometres and reminds you before each part is due.';
  }

  @override
  String get logoutTitle => 'Log out';

  @override
  String get logoutFailed => 'Couldn\'t log out. Try again.';

  @override
  String get saveButton => 'Save';

  @override
  String weeklyKmLine(String km) {
    return '$km km a week';
  }

  @override
  String get odometerCaption => 'ODOMETER';

  @override
  String get updatedToday => 'Updated today';

  @override
  String get updatedYesterday => 'Updated yesterday';

  @override
  String updatedOn(String date) {
    return 'Updated $date';
  }

  @override
  String get scanOdometer => 'Scan odometer';

  @override
  String get upcomingTitle => 'Upcoming';

  @override
  String get noRemindersTitle => 'No reminders yet';

  @override
  String get noRemindersMessage => 'Add the parts you track in Maintenance.';

  @override
  String get lastRepairTitle => 'Last repair';

  @override
  String repairDateKm(String date, String km) {
    return '$date · $km km';
  }

  @override
  String reminderDueInDaysKm(int days, String km) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Due in about $_temp0 ($km km left)';
  }

  @override
  String reminderKmLeft(String km) {
    return '$km km left';
  }

  @override
  String reminderDueInDaysTime(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Due in $_temp0 (time limit)';
  }

  @override
  String reminderDueNowKm(String km) {
    return 'Due now ($km km over)';
  }

  @override
  String get reminderDueNowTime => 'Due now (time limit passed)';

  @override
  String get homeLoadFailed =>
      'Couldn\'t load everything. Check your connection.';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountWarning =>
      'This deletes your account for good. It can\'t be undone.';

  @override
  String get deleteAccountWhat =>
      'Your profile, all your cars with their parts, readings and repairs, your custom categories and your shops are deleted, then your login is removed.';

  @override
  String get deleteAccountPhraseLabel => 'Type the phrase to confirm';

  @override
  String deleteAccountPhraseHelper(String phrase) {
    return 'Type: $phrase';
  }

  @override
  String get errorDeletePhrase => 'Type the phrase exactly as shown.';

  @override
  String get deleteAccountButton => 'Delete my account';

  @override
  String get deleteAccountWrongPassword =>
      'Wrong password. Nothing was deleted.';

  @override
  String get deleteAccountOffline =>
      'Couldn\'t delete your data. Check your internet and try again.';

  @override
  String get deleteAccountLoginFailed =>
      'Your data was deleted, but the login couldn\'t be removed. Try again.';

  @override
  String get deleteAccountDone => 'Your account was deleted.';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String changePasswordMessage(String email) {
    return 'We\'ll send a link to $email. Open it to set a new password.';
  }

  @override
  String get changePasswordSend => 'Send link';

  @override
  String changePasswordSent(String email) {
    return 'Link sent to $email. Check your email.';
  }

  @override
  String get changePasswordFailed =>
      'Couldn\'t send the link. Check your internet and try again.';

  @override
  String errorTooLong(int count) {
    return 'Use at most $count characters.';
  }

  @override
  String get cameraPermissionDenied =>
      'Camera permission was denied. Allow camera access in Settings to take a photo.';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get typeManually => 'Type it manually';

  @override
  String get confirmReadingTitle => 'Confirm odometer reading';

  @override
  String get odometerReadingLabel => 'Odometer reading';

  @override
  String get readingWarningTitle => 'Check this reading';

  @override
  String get readingWarningMessage =>
      'This reading is much higher than expected. Do you want to save it anyway?';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String get readingSaved => 'Odometer reading saved.';

  @override
  String get odometerNumberNotFound =>
      'We could not detect the odometer number. You can correct it or type it manually.';

  @override
  String get scanFailed =>
      'Could not read this photo. Try another photo or enter the number manually.';

  @override
  String get notificationChannelName => 'Maintenance reminders';

  @override
  String get notificationChannelDescription => 'Car maintenance notifications';

  @override
  String get maintenanceReminderTitle => 'Car maintenance reminder';

  @override
  String get maintenanceDueText => 'maintenance is due';

  @override
  String get maintenanceApproachingText => 'maintenance is approaching';

  @override
  String get scanIntro =>
      'Take a clear photo of the odometer. The photo stays on your phone; only the number is saved.';

  @override
  String get scanCurrentReading => 'Current reading';

  @override
  String get manualReadingTitle => 'Enter reading';

  @override
  String get confirmReadingIntro =>
      'Check the number we read and correct it if needed.';

  @override
  String get manualReadingIntro => 'Type the number on your odometer.';

  @override
  String get saveReadingButton => 'Save reading';

  @override
  String readingCurrentHelper(String km) {
    return 'Current: $km km';
  }

  @override
  String readingLowerThan(String km) {
    return 'Can\'t be lower than the current reading ($km km).';
  }
}
