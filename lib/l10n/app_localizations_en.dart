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
    return '$min to $max English characters with A-Z, a-z, 0-9 and a symbol like !@#\$%.';
  }

  @override
  String errorPasswordLong(int count) {
    return 'Use at most $count characters.';
  }

  @override
  String get errorPasswordCharacters =>
      'Use English letters, numbers, symbols and spaces only.';

  @override
  String get errorPasswordMix =>
      'Use at least one uppercase letter, lowercase letter, number and symbol.';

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
  String get passwordMixTip => 'Must include:';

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
  String get fieldWeeklyKm => 'Average km per week (optional)';

  @override
  String get weeklyKmHelper =>
      'Leave it empty if you don\'t know. Reminders still work by km; with it, they also show a date.';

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
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutDescription =>
      'Tracks your car\'s maintenance by kilometres and reminds you before each part is due.';

  @override
  String get brandTagline => 'Every kilometre, counted.';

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
  String estimatedOdometer(String km) {
    return 'About $km km now (estimated)';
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
  String get maintenanceVehicleStatus => 'Vehicle status';

  @override
  String get maintenanceLoadErrorTitle => 'Couldn\'t load your parts';

  @override
  String get maintenanceLoadErrorMessage => 'Please try again later.';

  @override
  String reminderKmFirst(int days, String daysText, String km) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in about $daysText days ($km km left)',
      one: 'Due in about 1 day ($km km left)',
      zero: 'Due today ($km km left)',
    );
    return '$_temp0';
  }

  @override
  String reminderTimeFirst(int days, String daysText) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $daysText days (time limit)',
      one: 'Due in 1 day (time limit)',
      zero: 'Due today (time limit)',
    );
    return '$_temp0';
  }

  @override
  String reminderDueKm(String km) {
    return 'Due now ($km km over)';
  }

  @override
  String get reminderDueTime => 'Due now (time limit passed)';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String remindersFilterAll(String count) {
    return 'All ($count)';
  }

  @override
  String remindersFilterCategory(String name, String count) {
    return '$name ($count)';
  }

  @override
  String remindersUsedPercent(String percent) {
    return '$percent% used';
  }

  @override
  String get partDetailsTitle => 'Part details';

  @override
  String get partDetailsSection => 'Details';

  @override
  String get partDetailsNotifyAtKm => 'Reminder at';

  @override
  String get partDetailsNotifyDate => 'Reminder date';

  @override
  String get partDetailsDueDate => 'Due date';

  @override
  String get partDetailsNotSet => 'Not set';

  @override
  String get partDetailsNotFound => 'This part no longer exists';

  @override
  String get partDetailsNotFoundMessage => 'It may have been deleted.';

  @override
  String get editPart => 'Edit';

  @override
  String get partFieldCategory => 'Category';

  @override
  String get partFieldIntervalKm => 'Distance interval';

  @override
  String get partFieldIntervalMonths => 'Time interval';

  @override
  String get partFieldLastChangeOdometer => 'Last change odometer';

  @override
  String get partFieldLastChangeDate => 'Last change date';

  @override
  String get partFieldNotifyPercent => 'Remind me before';

  @override
  String valueKm(String km) {
    return '$km km';
  }

  @override
  String valueMonths(int months, String monthsText) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$monthsText months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String valuePercentOfInterval(String percent) {
    return '$percent% of the interval';
  }

  @override
  String get partFormAddTitle => 'Add part';

  @override
  String get partFormEditTitle => 'Edit part';

  @override
  String get partFieldName => 'Part name';

  @override
  String get partFormIntervalsHelper => 'Fill in one or both';

  @override
  String partFormOdometerHelper(String km) {
    return 'Current odometer: $km km';
  }

  @override
  String partFormNotifyHelper(String min, String max) {
    return 'Percent of the interval, from $min to $max';
  }

  @override
  String get partFormSave => 'Save';

  @override
  String get partFormCancel => 'Cancel';

  @override
  String get unitKm => 'km';

  @override
  String get unitMonths => 'months';

  @override
  String get unitPercent => '%';

  @override
  String get partErrorNameEmpty => 'Enter the part\'s name';

  @override
  String get partErrorCategoryMissing => 'Choose a category';

  @override
  String get partErrorIntervalMissing =>
      'Enter a distance interval, a time interval, or both';

  @override
  String get partErrorNumberInvalid => 'Enter a whole number above 0';

  @override
  String get partErrorOdometerMissing =>
      'Enter the odometer at the last change';

  @override
  String partErrorOdometerAboveCurrent(String km) {
    return 'Can\'t be above the current odometer ($km km)';
  }

  @override
  String get partErrorDateMissing => 'Choose the date of the last change';

  @override
  String get partErrorDateInFuture => 'The date can\'t be in the future';

  @override
  String partErrorNotifyPercentRange(String min, String max) {
    return 'Enter a number from $min to $max';
  }

  @override
  String get deletePartTooltip => 'Delete part';

  @override
  String deletePartTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deletePartMessage =>
      'Its reminders will stop. This can\'t be undone.';

  @override
  String get deletePartConfirm => 'Delete';

  @override
  String get partSavedMessage => 'Part saved';

  @override
  String get partDeletedMessage => 'Part deleted';

  @override
  String get markChangedButton => 'Mark as changed';

  @override
  String markChangedTitle(String name) {
    return 'Mark $name as changed?';
  }

  @override
  String markChangedMessage(String km, String date) {
    return 'The last change becomes $km km, today ($date). No repair is added.';
  }

  @override
  String get markedChangedMessage => 'Marked as changed';

  @override
  String get addCategory => 'Add category';

  @override
  String get categoryDialogAddTitle => 'New category';

  @override
  String get categoryDialogRenameTitle => 'Rename category';

  @override
  String get categoryFieldName => 'Category name';

  @override
  String get categoryErrorNameEmpty => 'Enter a name';

  @override
  String get categoryErrorNameTaken =>
      'This car already has a category with this name';

  @override
  String get categoryMenuTooltip => 'Category options';

  @override
  String get renameCategory => 'Rename';

  @override
  String deleteCategoryTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String deleteCategoryMessage(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $countText parts will be deleted too. This can\'t be undone.',
      one: 'Its part will be deleted too. This can\'t be undone.',
      zero: 'It has no parts. This can\'t be undone.',
    );
    return '$_temp0';
  }

  @override
  String get categoryAddedMessage => 'Category added';

  @override
  String get categoryDeletedMessage => 'Category deleted';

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
  String get readingReminderTitle => 'Update your odometer';

  @override
  String get readingReminderBody =>
      'It\'s been over a month since you updated your odometer. Scan it to keep your reminders accurate.';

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

  @override
  String get shopFormAddTitle => 'Add shop';

  @override
  String get shopFormEditTitle => 'Edit shop';

  @override
  String get shopFieldName => 'Shop name';

  @override
  String get shopFieldMapsUrl => 'Google Maps link (optional)';

  @override
  String get shopMapsUrlHelper =>
      'In Google Maps, tap Share, copy the link and paste it here.';

  @override
  String get shopFieldWorksOn => 'What does this shop work on?';

  @override
  String get shopWorksOnLoadError =>
      'Couldn\'t load your custom categories. You can still save the shop.';

  @override
  String get shopFormSave => 'Save shop';

  @override
  String get shopSaved => 'Shop saved';

  @override
  String get shopErrorNameEmpty => 'Enter the shop\'s name.';

  @override
  String get shopErrorMapsUrlInvalid =>
      'Enter a full link that starts with https://';

  @override
  String get deleteShopButton => 'Delete shop';

  @override
  String deleteShopTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteShopMessage =>
      'Repairs done at this shop stay saved, but won\'t show its name. This can\'t be undone.';

  @override
  String get deleteShopConfirm => 'Delete';

  @override
  String get shopDeleted => 'Shop deleted';

  @override
  String get unitEgp => 'EGP';

  @override
  String get repairFormAddTitle => 'Add repair';

  @override
  String get repairFormEditTitle => 'Edit repair';

  @override
  String get repairFieldTitle => 'What was done';

  @override
  String get repairFieldCategory => 'Category';

  @override
  String get repairFieldShop => 'Shop (optional)';

  @override
  String get repairNoShop => 'No shop';

  @override
  String get repairFieldDate => 'Date';

  @override
  String get repairFieldOdometer => 'Odometer';

  @override
  String repairOdometerHelper(String km) {
    return 'The car is at $km km now.';
  }

  @override
  String get repairFieldCost => 'Cost';

  @override
  String get repairFieldNotes => 'Notes (optional)';

  @override
  String get repairFormSave => 'Save repair';

  @override
  String get repairSaved => 'Repair saved';

  @override
  String get repairErrorTitleEmpty => 'Write what was done.';

  @override
  String get repairErrorCategoryMissing => 'Choose a category.';

  @override
  String get repairErrorDateMissing => 'Choose the date.';

  @override
  String get repairErrorOdometerMissing => 'Enter the odometer.';

  @override
  String get repairErrorOdometerInvalid =>
      'Enter whole kilometres, digits only.';

  @override
  String get repairErrorCostMissing => 'Enter the cost.';

  @override
  String get repairErrorCostInvalid => 'Enter an amount like 250 or 1250.50.';

  @override
  String get deleteRepairButton => 'Delete repair';

  @override
  String deleteRepairTitle(String title) {
    return 'Delete $title?';
  }

  @override
  String get deleteRepairMessage =>
      'This repair and its cost are removed. This can\'t be undone.';

  @override
  String get deleteRepairConfirm => 'Delete';

  @override
  String get repairDeleted => 'Repair deleted';

  @override
  String get repairsLoadErrorTitle => 'Couldn\'t load repairs';

  @override
  String get repairsLoadErrorMessage => 'Check your connection and try again.';

  @override
  String get repairsTotalTitle => 'Total repair cost';

  @override
  String get repairsThisYearTitle => 'This year';

  @override
  String repairsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repairs',
      one: '1 repair',
      zero: 'No repairs',
    );
    return '$_temp0';
  }

  @override
  String get repairsSearchLabel => 'Search by title or shop';

  @override
  String get repairsMoreFilters => 'More filters';

  @override
  String repairsMoreFiltersCount(String count) {
    return 'More filters ($count)';
  }

  @override
  String get repairsClearFilters => 'Clear filters';

  @override
  String get repairsNoMatchTitle => 'No matching repairs';

  @override
  String get repairsNoMatchMessage =>
      'Try another search or clear the filters.';

  @override
  String get repairsFilterDateRange => 'Date range';

  @override
  String repairsDateRangeValue(String from, String to) {
    return '$from – $to';
  }

  @override
  String get repairsFilterMinCost => 'Min cost';

  @override
  String get repairsFilterMaxCost => 'Max cost';

  @override
  String get repairsCostRangeInvalid => 'Min can\'t be above max.';

  @override
  String get repairsFilterShop => 'Shop';

  @override
  String get repairsFilterAnyShop => 'Any shop';

  @override
  String get repairsApplyFilters => 'Apply';

  @override
  String get repairsResetFilters => 'Reset';

  @override
  String get shopOpenMaps => 'Maps';

  @override
  String get shopMapsFailed => 'Couldn\'t open the Maps link.';

  @override
  String get shopWorksOnNothing => 'No categories chosen';

  @override
  String get shopWorksOnSeparator => ', ';

  @override
  String get shopsLoadErrorTitle => 'Couldn\'t load shops';

  @override
  String get insightsTitle => 'Spending insights';

  @override
  String insightsSubtitle(String amount) {
    return '$amount for the repairs shown';
  }

  @override
  String get insightsByMonth => 'By month';

  @override
  String get insightsByCategory => 'By category';

  @override
  String get insightsByShop => 'By shop';

  @override
  String insightsTotal(String amount) {
    return 'Total $amount';
  }
}
